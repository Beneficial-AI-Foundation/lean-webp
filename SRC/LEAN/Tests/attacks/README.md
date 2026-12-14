# Attack files

Malformed files that must be refused. `expected.txt` pairs each with the reason it
should be refused for, and the unit tests (`Tests/Unit.lean`) check the reason as
well as the refusal. Checking the reason matters: a file meant to test
over-subscription that got refused for truncation instead would prove nothing.

| File | Refused as | Tests |
|---|---|---|
| `oversubscribed-code-length-code.webp` | `invalidHuffman` | the code-length code claims more space than exists |
| `oversubscribed-main-code.webp` | `invalidHuffman` | the main code's lengths over-subscribe |
| `empty-main-code.webp` | `invalidHuffman` | a code that assigns no symbol |
| `oversized-declaration.webp` | `tooLarge` | 16384×16384, above the 64 MP limit |
| `truncated-in-header.webp` | `truncated` | ends inside the header |
| `truncated-mid-stream.webp` | `truncated` | ends before the pixels |
| `bad-vp8l-signature.webp` | `badVp8lSignature` | wrong signature byte |
| `bad-version.webp` | `unsupportedVersion` | version other than 0 |
| `repeated-transform.webp` | `invalidReference` | a transform declared twice |
| `not-a-webp.webp` | `notWebP` | no RIFF/WEBP header |
| `raw-vp8l-stream.webp` | `notWebP` | the lossless stream of `oversubscribed-main-code.webp` with its RIFF header and padding removed; libwebp accepts raw VP8L streams, so this must fail closed (exit 2), not be routed onward (exit 3) |
| `vp8x-container.webp` | `unverifiableContainer` | extended container |

**These don't reproduce the CVE-2023-4863 crash.** They over-subscribe at length 1,
which libwebp 1.3.1 catches with its own first-level check (it returns
`BITSTREAM_ERROR`; it doesn't crash). The real exploit needed a code that passes that
check and then overflows a second-level table. That file was found by fuzzing, and
it isn't included here.

What these files do show is that this decoder refuses the bug class. The proofs in
`docs/PROOFS.md` are why no crafted file can get past that refusal.
