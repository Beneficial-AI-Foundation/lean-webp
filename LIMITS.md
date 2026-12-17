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

Memory use is measured, not proved, and the pixel limit does not bound all of it: the
whole file is read into memory before it is checked. Decoding a one-colour image at the
limit (8192 × 8192 = 67,108,864 pixels) took about 0.6 GiB, 1.1 GiB with `-o out.pam`
and 1.3 GiB with `-o out.png` (peak, Linux x86_64). Random noise of the same size, a
268 MB file, took about 0.8 GiB, 1.1 GiB and 1.5 GiB. Across the 4096 × 4096 and
8192 × 8192 images measured, that is 9 to 13 bytes per pixel, 17 to 19 with
`-o out.pam` and 20 to 29 with `-o out.png`. When decoding untrusted files, limit the
size of the files you accept and the memory of the process, for example with a container
or cgroup memory limit.

## Where it differs from libwebp

Refusals where libwebp would decode:

- A "simple" prefix code naming a symbol outside its alphabet. libwebp silently
  ignores the symbol; this decoder refuses the file.
- `VP8X` containers, as above.
- Images of more than 67,108,864 pixels (8192 × 8192), refused as `tooLarge`;
  libwebp (`dwebp` 1.3.2) decoded an 8193 × 8192 image.
- A `VP8L` chunk whose size field is smaller than its image data. This decoder
  reads only the bytes the size field declares and refuses the file as `truncated`;
  libwebp (`dwebp` 1.3.2) decoded a valid file whose `VP8L` chunk size was changed
  to 4 or 5.

An acceptance where libwebp would refuse:

- The RIFF size field (bytes 4–7 of the file) is not checked. libwebp (`dwebp` 1.3.2)
  refuses a file whose RIFF size is larger than the file, or too small to hold its
  `VP8L` chunk; this decoder decodes such a file when its `VP8L` chunk is complete.
  Both ignore bytes after the image data.

## What it doesn't do

It doesn't protect code that uses the decoded pixels. It removes one well-known bug
class from one widely attacked decoder. It is not "unhackable", and it does not stop
spyware.
