# Limits

## Scope

**WebP lossless (`VP8L`) only.** Lossy WebP, animation, metadata and every other
format are refused, never decoded. Extended `VP8X` containers are refused even when
they hold a lossless image, because they may wrap a lossless stream this version
doesn't look inside. That costs some compatibility; it never misreads a file.

## Proved, tested, trusted

- **Proved** (checked by Lean's kernel): the statements in `specs.csv`, among them
  oversized images refused, over-subscribed decoding tables never used, the fast
  decoder equal to the reference decoder, canonical prefix-code decoding, and fail-closed
  routing. See `docs/PROOFS.md`.
- **By construction, not a theorem:** in-bounds access (types and the `check.sh`
  source policy), termination (Lean's termination checker, plus a build check that
  nothing `decode` runs is `partial`, `unsafe` or `opaque`), stack use independent of the
  input (a build check that no compiled function is recursive), and the size check
  running before any pixel buffer is allocated.
- **Tested, not proved:** pixel-identical output to libwebp (1,000/1,000 generated
  images), and refusal of each attack file for its intended reason.
- **Trusted, unverified:** Lean's kernel and compiler, the C compiler, the OS, and
  the playground's web wrapper (`SRC/playground/server.py`).

## Measured

| | This decoder | libwebp `dwebp` |
|---|---|---|
| 512×512 noise | 355 ms | 13 ms |
| 180×180 gradient | 29 ms | 3.5 ms |

It is roughly 10–25× slower and scales linearly. Speed is measured, never proved.

## Where it deliberately differs from libwebp

Both differences are refusals where libwebp would accept:

- A "simple" prefix code naming a symbol outside its alphabet. libwebp silently
  ignores the symbol; this decoder refuses the file.
- `VP8X` containers, as above.

## What it doesn't do

It doesn't protect code that uses the decoded pixels. It removes one well-known bug
class from one widely attacked decoder. It is not "unhackable", and it does not stop
spyware.
