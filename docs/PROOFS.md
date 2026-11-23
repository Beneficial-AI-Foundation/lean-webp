# Proofs

Each property, the theorem that actually states it, and what is still open.

Where a plain-English promise is weaker or narrower in Lean than it sounds in
English, that is said here explicitly. This file is where the project is held to
its claims; `README.md` and `LIMITS.md` must not claim more than it does.

**Status:** 24 theorems, of which **22 are proved** and 2 are open and named
below. No proved theorem depends on `sorryAx` or on `Lean.ofReduceBool`
(`native_decide`); `scripts/check-axioms.sh` enforces that.

## Check it yourself

```bash
lake build                  # Lean reports every incomplete declaration
./scripts/check-gates.sh    # forbidden constructs + exact sorry accounting
./scripts/check-axioms.sh   # what every theorem's proof actually rests on
```

The gate counts incomplete declarations from Lean's own warnings rather than by
grepping for the word `sorry`, which appears in prose in several of these files.

## Why the five promises were restated

Two of the promises in the original brief are nearly vacuous if transcribed
literally into Lean, and one is not provable as stated. These restatements are
what gets proved.

---

### Property 1 — no partial behaviour

*Promise as written: "never reads or writes outside its memory."*

Raw out-of-bounds access is impossible in **any** Lean program, so proving it
says nothing about this decoder. The claim with content is that the decoder has
no partial behaviour: no `partial def`, no `panic!`, and no accessor that can
fail at runtime. So there is no input for which it gets stuck, aborts, or reads a
value that was never written.

Three mechanisms, in `LeanWebP/Proofs/NoPanic.lean`:

1. **Types.** Buffers are `Vector α n` indexed by `Fin n`; `ByteArray` reads use
   `b[i]'h` with the obligation discharged at the call site.
2. **`scripts/check-gates.sh`**, run in CI on every push.
3. **`#print axioms`** on each top-level theorem: no `sorryAx`, no
   `Lean.ofReduceBool`.

| Theorem | State |
|---|---|
| `Proofs.chunk_in_range` | **Proved**, structurally — the range is a field of `Riff.Chunk`, not an obligation discharged after the fact. |
| `Proofs.parseHeader_dimensions` | **Proved**, structurally. `Header` carries the 14-bit bounds as fields, discharged from the mask at construction, so no `parseHeader` result can exist without them — which also let the runtime width check in `decodeBody` be deleted. |
| `Proofs.decodeSymbol_in_alphabet` | **Proved**, by the return type. A decoded symbol is a `Fin n`, so the value that goes on to index a colour cache, distance table or pixel buffer is in range by construction at every use — not at the points someone remembered to check. |
| `Proofs.single_consumes_nothing` | **Proved**. A single-symbol code reads no bits, which is a termination hazard for any loop whose measure is only the bit position. |
| `Proofs.tally_matches_order` | **Open.** The length tally and the canonical ordering count the same symbols. |
| `Proofs.kraftWalk_sound` | **Open.** The incremental Kraft walk agrees with the declarative Kraft sum in `Spec/Huffman.lean`. |
| `ColorCache.hashKey_lt` | **Proved**. A 32-bit hash shifted right by `32 - bits` always names a slot that exists, so the cache has no bounds check. In C this would be an out-of-bounds *read*, which is quieter than a write and just as wrong. |
| `classifyGreen` totality | **Proved** by construction. Cache references sit at the top of the green alphabet, whose size *is* `280 + 2^bits`, so a green symbol's own `Fin` bound already implies its cache index is in range. The classifier extracts that proof instead of re-checking. |
| `Proofs.canonical_lookup_in_range` | **Proved.** Canonical decoding's symbol lookup is in range: the loop carries `index + sumFrom counts len ≤ symbols.size` and a match consumes fewer than `counts[len]` of the remainder. The per-symbol index error branch is **gone**; what remains is one O(16) check at construction. |

**On CVE-2023-4863, stated carefully.** libwebp's bug was a second-level lookup
table whose size was computed by a counting pass that diverged from the filling
pass (mechanism in `docs/DESIGN.md`, confirmed by diffing 1.3.1 against 1.3.2).
v1 of this decoder uses a counts/offsets canonical decoder with **no lookup table
at all** (`LeanWebP/Decoder/PrefixCode.lean`, named for what it holds), so that
specific defect has no counterpart here — not because it was
proved impossible, but because the structure it lived in does not exist. If the
two-level table is added later for speed, its size theorem becomes the direct
analogue and must land in the same commit. Do not write "we proved libwebp's bug
away"; it is not what happened.

### Property 2 — always finishes

Every function in `LeanWebP/Decoder/` is a total `def`. Lean accepts a recursive
`def` only after checking a decreasing measure, so **acceptance of the file is
the termination proof** and there is no separate statement left to make.
`Proofs.decode_total` is trivially true and is there so the property is greppable
and so `#print axioms` can be run against it. The substance is in the
`termination_by` clauses; `Proofs/Terminates.lean` names the three non-obvious
measures (LZ77 copy loop, code-length repeat codes 16/17/18, window scanning) so
a reviewer knows where to look.

| Theorem | State |
|---|---|
| `Proofs.decode_total` | **Proved**, trivially. The real guarantee is the absence of `partial def`, enforced by the gate. |

### Property 3 — output has exactly the right size

True by construction: `Image.pixels : Vector UInt32 (width * height)` carries the
length in its type, so a mismatch is not expressible. A decoder that returns a
short buffer with a long width is a classic source of downstream overreads, and
that cannot happen here — but it is earned by the data structure, not by an
argument.

| Theorem | State |
|---|---|
| `Proofs.image_size` | **Proved** by `rfl`. |
| `Proofs.decode_output_size` | **Proved** by `rfl`. |
| `Proofs.decode_pixelCount` | **Proved** by `rfl`. |

### Property 4 — huge images refused before allocation

Not proved about a runtime check — made a typing obligation. `Header` carries
dimensions and no buffer. `decodeBody`, the only allocating function, takes
`hdr.pixelCount ≤ cfg.maxPixels` as an argument, and `Header.checkSize` is the
only thing that produces it. "Allocate first, validate second" is not a bug this
code can have; it is a program that does not typecheck.

| Theorem | State |
|---|---|
| `Header.checkSize_rejects_oversize` | **Proved**. |
| `Proofs.decode_rejects_oversize` | **Proved.** That `decode` composes the pieces the way it appears to — the part the typing argument does *not* give you. Proving it meant factoring `locateHeader`, the prefix `inspect` and `decode` share, so that they provably agree on the header rather than merely appearing to. |

Verified end to end on day 2: a hand-built VP8L header declaring 16384×16384
(268 MP) is refused with `tooLarge` at the default 64 MP limit.

### Property 5 — correct decoding

**No statement yet, deliberately.** The theorem needs `LeanWebP/Encoder.lean`,
which arrives on day 8. Writing it now against a stub encoder would mean
committing a theorem that is false as stated with a `sorry` parked under it.
The intended statement is recorded in `LeanWebP/Proofs/RoundTrip.lean`, with two
conditions on its final form: the encoder's restriction (no transforms, single
prefix-code group, no colour cache) must appear in the hypothesis rather than in
prose, and the theorem must never be presented as the interoperability claim.

Agreement with libwebp is established by the conformance and differential suites.
It is a **test result** and must be described as one every time.

### Property 6 — fail closed

*Not in the original five.* It appeared when the C API was designed as a router
rather than a standalone decoder, because routing introduces a failure mode the
standalone decoder did not have: an integrator who writes `if (status != OK)
fall back to libwebp` has built something strictly **worse** than plain libwebp,
since a crafted lossless file this decoder refuses would be handed to the decoder
it was meant to protect.

Results therefore split three ways — decoded, not-lossless, rejected — and the
claim is that the middle category is exactly the set of conclusions reached
before any VP8L payload byte was examined.

The invariant is structural, not a theorem about the current code.
`ClosedError` is a subtype of `DecodeError` whose inhabitants all have
disposition `rejected`, and it is the error type of everything that runs after a
VP8L chunk is located. `notWebP` and `notLossless` cannot be constructed at that
type, so `parseHeader`, `checkSize` and `decodeBody` are structurally unable to
emit a fall-through-safe error — and cannot become able to as the decoder grows.

| Theorem | State |
|---|---|
| `Proofs.disposition_ne_decoded` | **Proved**. No error reports success; guards against a new constructor being misclassified. |
| `Proofs.closed_errors_are_rejected` | **Proved**, from the subtype. |
| `Proofs.parseHeader_is_closed` | **Proved**. |
| `Proofs.decodeBody_is_closed` | **Proved**. |
| `Proofs.routable_errors` | **Proved**. Enumerates the two routable errors exactly. |
| `Proofs.vp8x_is_rejected` | **Proved**. |
| `Proofs.truncated_is_rejected` | **Proved**. Doubt resolves to refusal. |

`LeanWebPMayFallBack` in the C API is answered by this same classification rather
than by a switch in the glue, so the two cannot drift.

---

## Axiom output

From `scripts/check-axioms.sh`, which runs `#print axioms` on every theorem the
project claims and fails on any unexpected `sorryAx` or `Lean.ofReduceBool`. It is
negative-tested: removing an open statement from its allowlist makes it fail.

`propext`, `Classical.choice` and `Quot.sound` are the three standard axioms of
Lean's own logic and appear in essentially any Lean development. They are not
assumptions this project introduces.

| Theorem | Depends on |
|---|---|
| `Image.pixels_size` | *nothing* |
| `Proofs.chunk_in_range` | *nothing* |
| `Proofs.closed_errors_are_rejected` | *nothing* |
| `Proofs.vp8x_is_rejected` | *nothing* |
| `Proofs.truncated_is_rejected` | *nothing* |
| `Spec.RepeatCode.offset_pos` | *nothing* |
| `Spec.codeToPlane_size` | *nothing* |
| `Header.checkSize_rejects_oversize` | `propext` |
| `Proofs.disposition_ne_decoded` | `propext` |
| `Proofs.routable_errors` | `propext`, `Quot.sound` |
| `Proofs.canonical_lookup_in_range` | `propext`, `Quot.sound` |
| `Lz77.planeCodeToDistance_pos` | `propext`, `Quot.sound` |
| `sumFrom_step`, `count_le_sumFrom` | `propext`, `Quot.sound` |
| `Proofs.decode_output_size`, `decode_pixelCount` | `propext`, `Classical.choice`, `Quot.sound` |
| `Proofs.decode_rejects_oversize` | `propext`, `Classical.choice`, `Quot.sound` |
| `Proofs.parseHeader_dimensions` | `propext`, `Classical.choice`, `Quot.sound` |
| `Proofs.decodeSymbol_in_alphabet` | `propext`, `Classical.choice`, `Quot.sound` |
| `Proofs.single_consumes_nothing` | `propext`, `Classical.choice`, `Quot.sound` |
| `Proofs.decode_total` | `propext`, `Classical.choice`, `Quot.sound` |
| `hashKey_lt` | `propext`, `Classical.choice`, `Quot.sound` |
| `Proofs.tally_matches_order` | **`sorryAx`** — open |
| `Proofs.kraftWalk_sound` | **`sorryAx`** — open |

## A statement that was false

`build_rejects_oversubscribed` claimed that `build` refuses every length
assignment failing `Spec.validLengths`. It was **false**, and it carried a
`sorry`. `build` accepts an assignment naming exactly one symbol, as a zero-bit
code, matching libwebp — and such an assignment does not saturate the Kraft sum.
Lengths `#[0,5,0]` are a counterexample: `kraftSum = 1024` against `2^15`.

It has been replaced by the two open statements above, which are true. Removing a
`sorry` from under a false claim mattered more than the count going down — and the
count did not go down, which is the honest way to report it.

## Planted-bug results

Deliberate defects introduced to check that the proofs and tests actually bite.
Table filled on day 9. A bug caught only by tests and not by a proof is a finding
worth publishing, not something to hide.

| Planted bug | Caught by | Notes |
|---|---|---|
| *pending* | | |
