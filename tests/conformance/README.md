# Conformance fixtures

`*.expected.pam` files are **libwebp's** output, produced by
`dwebp -quiet -pam`, committed so that agreement can be checked without the
reference tree present. `webp-test` compares this decoder's output against them
byte for byte.

These are the interoperability claim, and it is a test result rather than a
theorem — see `docs/PROOFS.md`. For the larger randomised comparison, run
`scripts/check-conformance.py`, which generates images, encodes them with
`cwebp -lossless` at assorted effort settings and compares every pixel.

| Fixture | Source |
|---|---|
| `lossless-64x48.expected.pam` | `dwebp` 1.3.2 decoding `tests/ffi/samples/lossless-64x48.webp` |
