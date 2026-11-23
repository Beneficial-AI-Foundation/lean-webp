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
(`RIFF....WEBPVP8L`) is parsed. A `VP8X` container is refused with `unsupported`
even when it holds a still lossless image, because such files also carry the
metadata and animation chunks this version does not parse. That is a real
conformance gap, not a safety one: these files are refused, never misread. Any
conformance figure in this repository states whether `VP8X` inputs were excluded.

## Proved, tested, trusted

**Proved** (machine-checked by Lean's kernel; see `docs/PROOFS.md` for the exact
theorem statements, which are narrower than their plain-English summaries):

1. No partial behaviour in the decoder core — no `partial def`, no `panic!`, no
   failing accessors. Buffers are length-indexed types, so an out-of-range write
   is not expressible.
2. Termination on every input.
3. The decoded buffer's length equals `width * height`, by construction.
4. Oversized images are refused before any pixel buffer is allocated, because the
   allocating function takes the bound as an argument.
5. Round-trip against the restricted reference encoder in `LeanWebP/Encoder.lean`.

**Tested, not proved:**

- Pixel-identical agreement with libwebp across the conformance corpus and
  differential testing. This is the claim most people care about, and it is a
  test result, not a theorem.
- Refusal of the attack corpus.
- Absence of crashes under fuzzing.

**Trusted** (not verified; a bug here defeats the proofs):

- Lean's kernel and standard library.
- The Lean compiler and the C compiler it emits through.
- The thin C FFI layer in `ffi/`, which is deliberately minimal and unproved.
- The playground's HTTP wrapper, which shells out to the same `webp-verify`
  binary a reviewer can run locally. The decoder it calls is the verified one;
  the wrapper around it is not verified.
- The operating system and allocator.

## What it does not do

- It does not protect code that consumes the decoded pixels.
- It does not make a system safe against image-borne attacks generally. It removes
  one well-known bug class from one widely attacked decoder. That is the whole claim.
- Speed is measured and published, never proved, and may be slower than libwebp.
