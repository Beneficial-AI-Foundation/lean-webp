# Limits

What this decoder does and does not give you. Read this before quoting any claim
from the README.

## Status

**Not yet functional.** As of the current commit this repository is a verified
skeleton: the specification, error model, size-limit gate and CI gates are in
place, but the bitstream decoder is not implemented. `webp-verify decode` refuses
every input with `unsupported`. Nothing below is a claim about working software
yet; it is the scope the finished v1 is being held to.

## Scope

Covered in v1: **WebP lossless (`VP8L`) only.**

Not covered: lossy WebP (VP8), animation, metadata (EXIF/XMP/ICC), and every
other format — PNG, GIF, JPEG, JBIG2, PDF,
fonts, video. Files outside the scope are refused with `unsupported`, not decoded.

**Known v1 gap: extended containers.** Only the simple lossless layout
(`RIFF....WEBPVP8L`) is parsed. A `VP8X` container is **refused, not routed
onward**, even when it holds a still lossless image.

That refusal is deliberate and it is a safety decision, not just a scope one.
Because this library is designed to sit in front of another decoder, saying
"not mine" about a `VP8X` file would hand a possibly-crafted lossless stream
straight to the decoder this one exists to protect — a `VP8X` container can wrap
a `VP8L` chunk. So the gap costs conformance on files that merely carry metadata,
and closing it properly (parsing `VP8X` and locating an inner `VP8L` chunk) is
worth more than it first appeared. Any conformance figure in this repository
states whether `VP8X` inputs were excluded.

## Proved, tested, trusted

**Proved** (machine-checked by Lean's kernel; see `docs/PROOFS.md` for the exact
theorem statements, which are narrower than their plain-English summaries):

0. The Kraft condition that a prefix code must satisfy — the property libwebp got
   wrong in CVE-2023-4863 — holds of every length assignment the decoder accepts
   as a canonical code. The specification states it by length class; see
   `docs/PROOFS.md` for what that choice does and does not establish.
1. No partial behaviour in the decoder core — no `partial def`, no `panic!`, no
   failing accessors. Buffers are length-indexed types, so an out-of-range write
   is not expressible.
2. Termination on every input.
3. The decoded buffer's length equals `width * height`, by construction.
4. Oversized images are refused before any pixel buffer is allocated, because the
   allocating function takes the bound as an argument.
5. Round-trip against the reference encoder in `LeanWebP/Encoder.lean` — **stated
   and tested, not proved**; this is the repository's only `sorry`.
6. Fail closed: results split three ways, and the "safe to try another decoder"
   category is structurally limited to conclusions reached before any lossless
   payload byte was read. This matters because the library is meant to run
   *beside* libwebp, and an integrator who falls back on every failure would
   reintroduce exactly the vulnerability it avoids.

**Tested, not proved:**

- Pixel-identical agreement with libwebp across the conformance corpus and
  differential testing. This is the claim most people care about, and it is a
  test result, not a theorem.
- Refusal of the attack corpus.
- Absence of crashes under fuzzing.
- The planted-bug check (`scripts/check-mutations.sh`): seven deliberate defects,
  each caught. Three fail the build (the safety-relevant ones — over-subscription,
  size limit, cache-hash bound); four are caught by tests (output-correctness
  defects). See `docs/PROOFS.md` for the table and a note on how sample size
  affects what the conformance suite catches.

**Trusted** (not verified; a bug here defeats the proofs):

- Lean's kernel and standard library.
- The Lean compiler and the C compiler it emits through.
- The thin C FFI layer in `ffi/`, which is deliberately minimal and unproved.
- `ffi/lean_webp.c`, the C glue. It marshals bytes and unpacks an integer and
  does no decoding logic; policy decisions such as which statuses permit falling
  back to another decoder are deferred to the verified core rather than
  duplicated there. It is still unproved code on the boundary.
- The playground's HTTP wrapper, which shells out to the same `webp-verify`
  binary a reviewer can run locally. The decoder it calls is the verified one;
  the wrapper around it is not verified.
- The operating system and allocator.

## Measured, as of the current commit

Agreement, from `scripts/check-conformance.py` over generated images encoded with
`cwebp -lossless` at effort settings 0–9:

| Run | Matched libwebp exactly | Refused | Wrong pixels |
|---|---|---|---|
| 1,000 images, up to 96×96 | 1,000 | 0 | **0** |
| 400 images, up to 32×32 | 400 | 0 | **0** |
| 250 images, up to 120×120 | 250 | 0 | **0** |
| 80 images, up to 300×300 | 80 | 0 | **0** |

Every VP8L feature is now implemented: all four inverse transforms, the colour
cache, backward references, and meta prefix codes. No image has ever decoded to
wrong pixels at any point in the project's history; everything the decoder could
not handle was refused with the reason named.

What is still refused is a container question, not a decoding one: extended
`VP8X` containers, described below.

Speed, 20 runs each, process start included:

| Image | Pixels | Transforms | This decoder | `dwebp` | Ratio |
|---|---|---|---|---|---|
| Random noise 512×512 | 262,144 | none | 355 ms | 13.0 ms | 27× |
| Gradient 180×180 | 32,400 | predictor, cross-colour | 29 ms | 3.5 ms | 8× |

Roughly an order of magnitude slower than libwebp, scaling linearly. Published
unedited; it is a measurement, never a proof.

## Resource characteristics

An entropy image may name up to 65,536 prefix code groups, each needing five
codes read from the stream. This decoder reads and stores all of them; libwebp
compacts sparse indices to save memory but reads the same bits. A stream can
therefore make the decoder allocate in proportion to the groups it declares —
bounded by what the stream pays for in bits, and the same property the reference
has, but worth stating.

## The encoder

`LeanWebP/Encoder.lean` exists for property 5 and for testing. It is **not a
competitive encoder and does not try to be**: it compresses nothing, emitting a
fixed 8-bit code per channel per pixel, so its output is larger than the raw
pixels. It uses no transforms, no colour cache and no backward references.

Its output is held to the format rather than to agreement with this decoder:
`scripts/check-encoder.py` checks that **libwebp** reads back what it wrote, which
an encoder and decoder wrong in the same way would fail. 235 generated images pass.

## Known divergences from libwebp

Places where this decoder deliberately behaves differently from the reference.
Each is a refusal where libwebp accepts, never the other way round.

- **An out-of-range symbol in a simple prefix code.** The symbol is read as 8
  bits, so up to 255, against alphabets as small as 24. libwebp tolerates it: the
  value is written into a scratch buffer shared by all five codes of a group and
  sized by the largest, then the code is built over only the current alphabet, so
  the symbol is silently dropped. That write stays in bounds only because of that
  non-local sizing invariant. This decoder refuses the stream instead. No valid
  encoder emits such a symbol.
- **Extended containers (`VP8X`)**, as described above.

If a file in libwebp's conformance corpus ever trips one of these, that is
evidence to revisit the decision, and the note in the relevant source file says
what to change.

## What it does not do

- It does not protect code that consumes the decoded pixels.
- It does not make a system safe against image-borne attacks generally. It removes
  one well-known bug class from one widely attacked decoder. That is the whole claim.
- Speed is measured and published, never proved, and may be slower than libwebp.
