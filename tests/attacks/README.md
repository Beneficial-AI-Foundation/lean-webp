# Attack corpus

Malformed WebP lossless files that must be **refused**, each paired in
`expected.txt` with the refusal tag it is built to provoke. `scripts/check-attacks.py`
asserts both that the file is refused and that the reason is the intended one — a
file refused for an incidental reason (truncation, say) when it was meant to test
over-subscription would test nothing, so the reason is checked, not just the exit
code. Regenerate with `scripts/make-attacks.py`.

| File | Refused as | Probes |
|---|---|---|
| `oversubscribed-code-length-code.webp` | `invalidHuffman` | the code-length code claims more than the code space holds |
| `oversubscribed-main-code.webp` | `invalidHuffman` | the main code's lengths over-subscribe |
| `empty-main-code.webp` | `invalidHuffman` | a code that assigns no symbol |
| `oversized-declaration.webp` | `tooLarge` | 16384×16384, above the 64 MP default |
| `truncated-in-header.webp` | `truncated` | ends inside the 5-byte VP8L header |
| `truncated-mid-stream.webp` | `truncated` | ends before the pixels |
| `bad-vp8l-signature.webp` | `badVp8lSignature` | VP8L signature byte wrong |
| `bad-version.webp` | `unsupportedVersion` | VP8L version ≠ 0 |
| `repeated-transform.webp` | `invalidReference` | a transform declared twice |
| `not-a-webp.webp` | `notWebP` | no RIFF/WEBP header |
| `vp8x-container.webp` | `unverifiableContainer` | extended container, refused not routed |

## What these files do NOT do

**They do not reproduce the CVE-2023-4863 crash in libwebp.** This is worth
stating plainly, because the over-subscription files test the same *bug class* and
it would be easy to imply more.

The over-subscription here is at length 1, which libwebp 1.3.1 catches with its
own first-level guard (`count[len] > (1 << len)`, `huffman_utils.c:114`) before the
vulnerable code runs — it returns `BITSTREAM_ERROR`, it does not crash. Verified
against the AddressSanitizer build these scripts produce.

The actual CVE needed a code that *passes* that first-level guard and then
overflows a **second-level** lookup table, where libwebp's size-counting pass
diverged from its filling pass (see `docs/DESIGN.md`). That construction was
originally found by fuzzing, and this project does not commit a copy of it:

- Public proof-of-concept: referenced by its upstream location and SHA-256, to be
  filled in and checked before any public claim. **[verify: obtain the PoC hash
  from a primary source before citing it]**

## Why the corpus is still the point

This decoder's defence against the bug class does **not** depend on reproducing
the crash. The reason an over-subscribed or mis-sized code cannot drive an
out-of-bounds write here is structural and proved, not tested:

- `PrefixCode.kraftWalk` refuses the moment a running Kraft total exceeds the
  space available, and `Proofs.kraftWalk_saturates` ties that to the
  specification's completeness condition.
- The canonical decoder carries no second, separately-computed table size for a
  counting pass to get wrong — the array it indexes is sized by the same counts
  it decodes against, and `Proofs.canonical_lookup_in_range` proves the index is
  always in range.

So these files confirm the refusal path end to end, and the proofs are why the
path cannot be bypassed. The crash reproduction belongs to the demo, with the
public PoC, not to this committed corpus.
