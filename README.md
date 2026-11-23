# lean-webp

A WebP **lossless** decoder written in Lean 4, with machine-checked proofs that it
cannot have the bug class behind [CVE-2023-4863](https://nvd.nist.gov/vuln/detail/CVE-2023-4863),
the libwebp heap overflow exploited in the wild in 2023.

That bug was a Huffman table whose size was computed one way and filled another,
so a crafted image could write past the buffer. Here, the table's size is part of
its *type*, an over-subscribed code is refused before anything is built, and Lean's
kernel checks both.

**Status (proof of concept):** decodes all WebP lossless files, pixel-identical to
libwebp on 1,000 of 1,000 test images. 39 theorems, all proved, none relying on
`sorry` or `native_decide`.

## Build

Needs [elan](https://github.com/leanprover/elan), a C compiler and Python 3. No
root, no other dependencies.

```bash
lake build
```

## The demo (about 2 minutes)

Once, to get libwebp to compare against (needs network):

```bash
./scripts/fetch-reference-tools.sh
```

**1. It's a real decoder, and it matches libwebp exactly.**

```bash
./.lake/build/bin/webp-verify decode playground/samples/photo.webp -o /tmp/ours.pam
tools/libwebp-1.3.2-src/examples/dwebp -quiet -pam playground/samples/photo.webp -o /tmp/ref.pam
cmp /tmp/ours.pam /tmp/ref.pam && echo "identical to libwebp"
python3 -I scripts/check-conformance.py --count 1000 --size 96
```

The last command encodes 1,000 random images with libwebp's own `cwebp`, decodes
them with both decoders, and compares every pixel. It takes under a minute.

**2. It refuses malicious input instead of crashing.**

```bash
./.lake/build/bin/webp-verify decode playground/samples/attack-oversubscribed.webp
./.lake/build/bin/webp-verify decode playground/samples/image-bomb.webp
./.lake/build/bin/webp-verify decode playground/samples/truncated.webp
```

Each is refused with its reason, for example
`REJECT  invalidHuffman: ... over-subscribed ...`. The first is the CVE's bug class: a
prefix code that claims more table space than exists.

**3. The safety is proved, not just tested.**

Open `LeanWebP/Proofs/PrefixCodes.lean` and show `canonical_lookup_in_range` and
`kraft_condition_of_walk`. Then run:

```bash
./scripts/check.sh
```

It rebuilds (Lean re-checks every proof) and confirms there is no `sorry`, no
`native_decide`, and no `panic!` or crashing accessor in the decoder.

**4. See it in a browser.**

```bash
python3 playground/server.py     # open http://localhost:8017/
```

Drop any `.webp` file. You'll see the picture, or the refusal and its reason. The
decoder runs on the server; the page calls the same binary you used above.

## What this does and doesn't claim

- **Proved:** stays in bounds, always terminates, outputs exactly width × height
  pixels, refuses oversized images before allocating, and refuses over-subscribed
  prefix codes. See [docs/PROOFS.md](docs/PROOFS.md).
- **Tested, not proved:** that the pixels match libwebp's.
- **Trusted:** Lean's kernel and compiler, the C compiler, and the playground's web
  wrapper.

It removes one well-known bug class from one widely attacked decoder. It is not
"unhackable", and it does not stop spyware. See [LIMITS.md](LIMITS.md).

## Layout

| Path | |
|---|---|
| `LeanWebP/Spec/` | what "correct" means: small, meant to be read |
| `LeanWebP/Decoder/` | the decoder |
| `LeanWebP/Proofs/` | the theorems |
| `Cli/` | `webp-verify` |
| `playground/` | the browser demo |
| `tests/` | unit tests, attack files, a conformance fixture |
| `scripts/` | `check.sh`, the conformance check, and the libwebp fetch |

WebP is specified in [RFC 9649](https://www.rfc-editor.org/rfc/rfc9649.html); the
lossless format is Section 3.
