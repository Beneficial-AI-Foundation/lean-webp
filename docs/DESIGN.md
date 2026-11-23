# Design notes

Decisions, with their trade-offs. Updated as the sprint proceeds.

## No external dependencies

Core Lean plus `Std`, both shipped with the toolchain. No Mathlib, no Batteries
unless a proof genuinely needs them. Keeps `lake build` offline and fast, and
keeps the trusted base small. Pinned toolchain: `leanprover/lean4:v4.36.0`
(see `lean-toolchain`), chosen for the core `Vector` library and the `grind`
tactic, both of which the proofs lean on.

## Buffer lengths live in types

Pixel buffers are `Vector UInt32 n`, not `Array UInt32` with a side condition.
Two consequences:

- An out-of-range write is not expressible, so property 1 is structural rather
  than a lemma that could be stated too weakly.
- Property 3 (output size) becomes `rfl`.

The cost is proof obligations at every index. That is the point.

## The size limit is a function argument, not a runtime check

`Header` carries dimensions and no buffer. The body decoder takes
`(h : hdr.pixelCount ≤ cfg.maxPixels)` as an argument, so there is no code path
that allocates a buffer and checks the size afterwards — the check cannot be
reordered or forgotten, because without it the body decoder does not typecheck.
See `LeanWebP/Decoder/Limits.lean`.

## Prefix codes: canonical decoder first, lookup table second

libwebp decodes prefix codes through a two-level lookup table. Its table-size
calculation covered only the 8-bit first level and not the second-level tables
that codes up to 15 bits require, which is CVE-2023-4863.

This project implements the **counts/offsets canonical decoder first**: no lookup
table, O(code length) per symbol, and the over-subscription check
(`Spec/Huffman.validLengths`) is the whole of the correctness argument. It is
slower than a table, and the benchmark will show that.

A two-level table may be added later behind the same `Spec/Huffman` relation,
with its own size proof, keeping the canonical decoder as the reference both are
differentially tested against. Deliberately sequenced second: a provable slow
decoder beats an unproved fast one for this project's purpose.

## Performance depends on linear updates, so it is tested early

Lean updates an array in place only when its reference count is 1. A 64 MP image
is a 256 MB buffer; one stray second reference turns each per-pixel write into a
full copy and the decoder effectively hangs. The pixel-writing core is therefore
written with the buffer threaded linearly through `EStateM`, and a multi-megapixel
decode with a wall-clock ceiling goes into CI as soon as the decoder works — so a
regression to copying shows up as a failing test, not as a mystery on benchmark day.

## Errors are typed and total

`DecodeError` enumerates every refusal. The decoder returns `Except DecodeError α`
and never crashes, never returns a partial image, and never reports success on a
malformed stream. The CLI maps error constructors to exit codes.

## What CVE-2023-4863 actually was, and why the design answers it

Confirmed by diffing `src/utils/huffman_utils.c` between libwebp 1.3.1 and 1.3.2
(both trees are built locally by `scripts/fetch-reference-tools.sh`).

`BuildHuffmanTable` is called twice: once with `root_table == NULL` to *count*
how many table entries the code needs, and once to *fill* them. In 1.3.1 the
counting pass began with

```c
if (root_table == NULL) continue;
```

which skipped the body of the inner loop — and with it the `table += table_size`
advance and the `NextTableBitSize` recomputation that accumulate the
**second-level** table sizes. The counting pass therefore returned a total that
omitted second-level tables, the caller allocated that undercounted buffer, and
the filling pass wrote the second-level entries through `ReplicateValue` past the
end of it. The 1.3.2 fix deletes the early `continue` and instead guards each
individual `root_table` store, so counting and filling walk identical paths.

The bug is a *disagreement between two computations of one size*. That is exactly
the failure mode this project designs out rather than tests for: the table's
length is a type index, the builder returns a vector of that length, and there is
no second, separately-computed size for it to disagree with. A counting pass that
diverges from the filling pass is not a bug you can write here — it does not
typecheck.

This is worth stating carefully in the write-up. The claim is not "Lean would
have caught libwebp's bug"; a Lean program written with two independent size
computations could have the same logic error. The claim is that carrying the size
in the type removes the opportunity, and that the proof obligation shows up at
compile time rather than in a fuzzer.

## Playground: why it is server-backed, not WebAssembly

The sprint plan called for a time-boxed day-1 spike on compiling Lean to
WebAssembly, with a server-backed demo as the committed fallback. The spike
ended early, on evidence rather than on a failed build:

1. **The toolchain ships no runtime sources.** `leanprover/lean4:v4.36.0`
   contains `src/lean` (the stdlib in Lean) and headers, and no `src/runtime`
   C++ at all. There is nothing locally to cross-compile.
2. **The generated C genuinely needs that runtime.** This project's emitted C
   already references 57 distinct `lean_*` symbols — allocator, reference
   counting, string primitives, IO, task manager. A stub runtime is not an
   option; the decoder's semantics depend on it.
3. **Upstream's own WebAssembly build is broken.** The lean4 RFC to re-enable
   the WebAssembly CI job reports that the runtime does not compile and that
   Lake builds Leanc, whose CMake does not generate for Emscripten. The one
   working third-party example relies on a prebuilt single-threaded wasm64 Lean
   runtime rather than producing one.

So a browser build means cloning lean4 and building its runtime and stdlib under
Emscripten — a research task with an uncertain outcome, not a day-1 spike. The
partial emsdk download was removed rather than carried as dead weight.

**Decision:** the playground is a static page that posts the uploaded file to the
real `webp-verify` binary and renders the decoded image or the refusal reason.
The verified decoder does the decoding. It runs on a server, and the page says so
in plain words — a simulated decoder in the browser would be worse than an honest
server-side one.

The HTTP wrapper is deliberately thin and is *not* part of the trusted base
claim: it shells out to the same binary a reviewer can run locally, and it is
labelled as untrusted infrastructure alongside `ffi/`.

To revisit after the sprint: build the Lean runtime and stdlib for wasm32 under
Emscripten, then link this project's generated C against them. Track the upstream
RFC first — doing it before upstream's own CI job is green means maintaining a
fork of the runtime build.

## The C API is a router, and that added a sixth property

The library handles lossless WebP only, which means an adopter still needs
another decoder for lossy VP8. The API is therefore shaped to say "not mine"
explicitly rather than to impersonate a full WebP decoder: an API that mimics
`WebPDecodeRGBA` and then fails on most real WebP files looks like a drop-in and
is not one.

Routing introduces a hazard the standalone decoder did not have. The natural C
idiom --

```c
if (status != OK) { fall back to libwebp; }
```

-- produces something strictly worse than plain libwebp, because the files this
decoder refuses are precisely the ones that should not reach libwebp. The
refusal is the product; discarding it on failure discards the whole value.

Three consequences, all of them structural rather than documented:

1. **Three outcomes, not two.** `OK`, `NOT_LOSSLESS` (reached without reading any
   lossless payload byte, so another decoder may have it) and `REJECTED` (nobody
   may have it).
2. **`ClosedError`.** Every function that runs after a VP8L chunk is located has
   error type `{ e : DecodeError // e.disposition = .rejected }`. The two routable
   constructors cannot be built at that type, so the body decoder is structurally
   incapable of emitting a fall-through-safe error, now or after it grows.
   `Proofs/FailClosed.lean` is property 6.
3. **`VP8X` is refused, not routed.** An extended container may wrap a `VP8L`
   chunk, so claiming "not mine" about one would hand a possibly-crafted lossless
   stream onward. This turns the `VP8X` gap from a conformance nuisance into
   something worth closing properly.

`LeanWebPMayFallBack` is answered by the Lean core from the same classification
the proofs reason about, not by a switch in the C glue, so the two cannot drift.

Naming note: the entry points echo libwebp's, but `LeanWebPGetInfo` returns 0 on
success (following libwebp's own `VP8StatusCode`, where `VP8_STATUS_OK` is 0),
whereas `WebPGetInfo` returns 1. Truthiness is inverted; the header says so
loudly, because a mechanical substitution would compile and misbehave.

## Building the C API takes two compilers

`leanc` compiles with `-nostdinc` and supplies no libc headers -- Lean's own
generated C needs none -- so glue using `<string.h>` cannot be compiled with it.
`scripts/build-c-api.sh` compiles the glue with the system compiler and links
through `leanc`, which knows how to pull in the Lean runtime, GMP, libuv and the
rest. The Lean side keeps the boundary narrow: `getInfo` packs its result into
one integer, so the glue needs no `lean_ctor_get` calls and no knowledge of field
layout.

## Settled: a code naming exactly one symbol

Initially `PrefixCode.build` refused a length assignment naming exactly one
symbol, on the grounds that its Kraft sum is not saturated. That was wrong, and
the reference source settles it rather than conformance testing having to:

`BuildHuffmanTable` in `src/utils/huffman_utils.c` carries an explicit branch,
"Special case code with only one value", which emits `code.bits = 0` -- a
**zero-bit** code -- whenever exactly one symbol is coded, whatever length that
symbol was declared with. Refusing it would have rejected real files.

The same function shows where completeness *is* required: after walking the
tree it checks `num_nodes != 2 * offset[MAX_ALLOWED_CODE_LENGTH] - 1`, i.e. that
the binary tree is full. That is the Kraft equality in another form, and it is
applied only once there are at least two leaves. `build` now matches: empty is
refused, exactly one symbol becomes `.single`, two or more must be complete.

Worth noting as method. The question was answerable in two minutes by reading a
reference implementation already checked out for conformance testing. Deferring
it to "we will find out when tests run" would have been slower and would have
produced a decoder that was wrong in the meantime.

## Arithmetic that would be a bug in C

`PrefixCode.step` guards its comparison with `first ≤ code` before computing
`code - first`. On `Nat` the subtraction truncates to zero rather than going
negative, and a truncated zero compares below `count` and would return the wrong
symbol. The guard makes that unrepresentable rather than relying on an invariant
holding at every call.

The same class of mistake in C is a signed/unsigned comparison that silently
wraps. The difference is not that Lean prevents it -- it does not -- but that the
wrong behaviour is a wrong *symbol* rather than a wrong *address*: the decoded
value is a `Fin n` either way, so a logic error here corrupts the image, not the
heap. That distinction is the point of the whole design, and it is worth stating
plainly rather than claiming the arithmetic cannot be wrong.

The sharper instance is `Lz77.planeCodeToDistance`. The reference computes a
column offset as `8 - (dist_code & 0xf)`, which is **negative** whenever that
nibble exceeds 8 -- that is how a backward reference names a pixel above and to
the *right*. Translated naively as `rowOffset * xsize + (8 - colNibble)`, `Nat`
truncates the inner term to zero and the distance comes out wrong for a third of
the map. Written as `rowOffset * xsize + 8 - colNibble` it is faithful: where the
true value is at least 1 it computes it exactly, and where the true value is zero
or negative it gives 0 while the reference gives a negative, after which both
clamp to 1. The two agree everywhere, but only because of the clamp, and only in
that associativity. Both branches are covered by unit checks.

## Format constants are checked against the reference, not trusted

Several constants -- the 120-entry short-distance map, the code-length order, the
repeat parameters, the alphabet sizes -- are transcribed from libwebp. A silent
transcription error in any of them yields a decoder that is correct on most
images and wrong on a few, which is the worst failure mode available: conformance
testing might not sample the affected case, and the bug looks like a corrupt
file rather than a corrupt decoder.

`scripts/check-constants.py` parses both the reference source and
`LeanWebP/Spec/Format.lean` and compares twelve constant groups. It runs in CI
and is negative-tested: changing one byte of the 120-entry table makes it fail
and print both sequences.

## The in-place update question, answered

The plan flagged one performance risk above all others: Lean updates an array in
place only when its reference count is 1, and a pixel loop that accidentally
retains a second reference turns each per-pixel write into a full buffer copy. At
image scale that is not "slower", it is quadratic — a 512×512 decode would make
roughly 34 billion element copies and never finish. Everything above the pixel
loop depends on it, so the plan put a timed decode in CI as soon as anything
decoded rather than waiting for benchmark day.

It holds. Measured decode times scale linearly: 16,384 pixels in 29.5 ms, 65,536
in 80.0 ms, 262,144 in 269.5 ms — four times the pixels for about four times the
time, where copying would have shown sixteen. `Vector.set` threaded through
`decodePixels` is updating in place, so the risk is closed and the design above it
stands.

The cost that remains is the honest one: about 24× slower than libwebp, from
reading bits one at a time and decoding symbols through a canonical walk rather
than a lookup table. Both are deliberate and both are reversible later without
touching the proofs, since the table decoder would sit behind the same
`Spec/Huffman` relation.

## First conformance result

A 64×48 lossless image produced by `cwebp -lossless -z 9` decodes **byte for byte
identically to `dwebp`**, all 12,355 bytes of PAM output. That file is committed
as `tests/conformance/lossless-64x48.expected.pam`, so the comparison runs in
`webp-test` without the reference tree present, and `scripts/check-conformance.py`
does the larger randomised version.

Worth being precise about what this is: the strongest claim users care about —
that this decoder agrees with libwebp — is a **test result**, and the first one
arrived here. No theorem in this repository asserts it.

## Where "no Mathlib" costs something

The project deliberately depends only on core Lean and `Std`, so that `lake build`
works offline and the trusted base stays small. That has held up well: every proof
in the decoder, including the Kraft walk invariant and the canonical decoder's
index bound, needed nothing beyond `omega`, `simp` and hand-written induction.

The exception is `Proofs.weightedSum_eq_kraftSum`, the last open statement. It is
a sum-over-fibres identity — swapping the order of a double summation — and that is
exactly what `Finset.sum` and its regrouping lemmas are for. Without them the
argument has to be rebuilt from `List.foldl` induction, and worse, the two halves
of the proof want `countsOf` defined two different ways: one from the symbol
ordering (which `tally_matches_order` needs) and one as a fold over the lengths
(which the regrouping needs). Proving those agree is the same fibre argument.

`docs/PROOFS.md` lists the options, and the one taken was to restate the
specification's Kraft condition by length class, which made the last link a
matching recursion like all the others. The dependency decision therefore held,
but not for free: it cost a change to the specification, and that change is
documented as a change rather than presented as though the specification had
always said that.

The pattern across the whole project is worth naming, because it held four times
out of four. Every proof that resisted was closed by restructuring the code or the
definitions so the proof became easy -- `Riff.Chunk` carrying its range, `Header`
carrying its bounds, `locateHeader` factoring the shared parsing prefix,
`countsOf` defined from the ordering rather than tallied separately. Not one was
closed by finding a cleverer tactic.
