# Samples

Small inputs used by the unit tests (`Tests/Unit.lean`).

| File | Expected |
|---|---|
| `lossless-64x48.webp` | decodes; produced by `cwebp -lossless -z 9` from random RGB |
| `lossy-vp8.webp` | refused as `notLossless` (lossy, out of scope) |
| `not-a-webp.webp` | refused as `notWebP` |
| `truncated.webp` | refused as `truncated` |
| `declared-16384x16384.webp` | header claims 268 MP; refused as `tooLarge` |
