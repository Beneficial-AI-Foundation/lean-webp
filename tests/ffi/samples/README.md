# C API samples

Small inputs covering each status the C API can return. Used by
`.github/workflows/build.yml`; not the conformance or attack corpora, which are
generated rather than committed.

| File | Expected status |
|---|---|
| `lossless-64x48.webp` | `OK` — produced by `cwebp -lossless -z 9` from random RGB |
| `lossy-vp8.webp` | `NOT_LOSSLESS` — same source, lossy; route to another decoder |
| `not-a-webp.webp` | `NOT_LOSSLESS` — 64 random bytes, no RIFF/WEBP header |
| `truncated.webp` | `REJECTED` — first 30 bytes of the lossless file |
| `declared-16384x16384.webp` | 25 hand-built bytes: a VP8L header claiming 268 MP and no payload. `GetInfo` reports the claim; `DecodeRGBA` refuses it above the pixel limit. |
