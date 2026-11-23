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
