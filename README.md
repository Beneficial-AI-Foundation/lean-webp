# lean-webp

**A WebP image decoder that is mathematically proven not to have the kind of
security bug that hit libwebp in 2023.**

## The idea

Phones and computers decode images automatically, for example when a chat app
shows a preview. If the image decoder has a bug, a booby-trapped image can take
over the device without the user clicking anything.

In 2023 this happened to **libwebp**, Google's WebP decoder used by Chrome,
Android and many apps ([CVE-2023-4863](https://nvd.nist.gov/vuln/detail/CVE-2023-4863)).
A crafted image made it write past the end of a memory buffer, and attackers used
this in real attacks.

This project rewrites the **lossless** part of WebP decoding in
[Lean 4](https://lean-lang.org/), a programming language that also checks
mathematical proofs. We proved that the decoder never reads or writes outside its
own memory. In particular, it refuses the malformed data behind the 2023 bug. We
also tested that it produces exactly the same pixels as libwebp.

**Status:** a working proof of concept. It decodes WebP lossless images
pixel-for-pixel like libwebp (1,000 out of 1,000 test images), and all 39 of its
theorems are proved.

## What is proved, tested and trusted

- **Proved** (checked by Lean, not just by testing):
  - it never reads or writes outside its memory;
  - it always finishes;
  - its output has exactly width × height pixels;
  - it refuses huge images before allocating memory for them;
  - it refuses the malformed data behind the 2023 bug.

  Details: [docs/PROOFS.md](docs/PROOFS.md).
- **Tested, not proved:** that its pixels match libwebp's.
- **Trusted, not verified:** the Lean tools, the C compiler and the small web
  server used for the browser demo.

This removes one well-known kind of bug from one widely attacked decoder. It does
not make a device unhackable. Limits are in [LIMITS.md](LIMITS.md).

## Try it

### Set up (once)

You need [elan](https://github.com/leanprover/elan) (it installs Lean), a C
compiler, and Python 3. The browser demo also needs the Python package
`pillow`. No admin rights are needed.

```bash
lake build                          # builds the decoder; Lean checks every proof here
./scripts/fetch-reference-tools.sh  # downloads and builds libwebp, used only for comparison
```

### Step 1: it gives exactly the same pixels as libwebp

```bash
./.lake/build/bin/webp-verify decode playground/samples/photo.webp -o /tmp/ours.pam
tools/libwebp-1.3.2-src/examples/dwebp -quiet -pam playground/samples/photo.webp -o /tmp/ref.pam
cmp /tmp/ours.pam /tmp/ref.pam && echo "identical to libwebp"
```

This decodes one photo with our decoder and with libwebp, saves both as raw
images (`.pam`), and compares them byte by byte. You should see
`identical to libwebp`.

```bash
python3 -I scripts/check-conformance.py --count 1000 --size 96
```

This repeats the comparison on 1,000 random images encoded by libwebp's own
encoder, and takes under a minute. You should see
`1000/1000 matched libwebp exactly`.

### Step 2: it refuses bad files instead of crashing

```bash
./.lake/build/bin/webp-verify decode playground/samples/attack-oversubscribed.webp
./.lake/build/bin/webp-verify decode playground/samples/image-bomb.webp
./.lake/build/bin/webp-verify decode playground/samples/truncated.webp
```

Each line prints `REJECT` and the reason:

| File | What's wrong with it | Refused as |
|---|---|---|
| `attack-oversubscribed.webp` | the pattern behind the 2023 bug: its decoding table claims more entries than exist | `invalidHuffman` |
| `image-bomb.webp` | claims to be 268 million pixels, to exhaust memory | `tooLarge` |
| `truncated.webp` | cut off partway through | `truncated` |

### Step 3: the safety is proved

```bash
./scripts/check.sh
```

This rebuilds the project, so Lean re-checks every proof. It also confirms that no
proof was skipped (`sorry`) or replaced by an unchecked shortcut
(`native_decide`), and it runs the unit tests. You should see
`all checks passed`.

If you want to see the key proofs, they are in
`LeanWebP/Proofs/PrefixCodes.lean`:

- `canonical_lookup_in_range`: decoding never looks outside its table.
- `kraft_condition_of_walk`: a table that claims more entries than exist is
  always refused.

### Step 4: try it in a browser

```bash
python3 playground/server.py
```

Open http://localhost:8017/ and drop in any `.webp` file, or click a sample. You
get the picture, or the reason it was refused. The decoder runs on your machine:
the page calls the same program you used above.

## Terms used above

- **WebP lossless:** the WebP format's exact-pixel mode. Lossy WebP is a separate
  format, and this project refuses it.
- **Lean 4:** a programming language with a built-in proof checker. A **proof**
  here is a machine-checked argument that the code always behaves a certain way,
  for every possible input, not just the inputs we tested.
- **`sorry`:** Lean's placeholder for "proof not written yet". This project has
  none.
- **Decoding table (Huffman / prefix code):** the lookup table WebP uses to
  compress data. The 2023 bug was a table that claimed more entries than its
  memory held.

## Files

| Path | Contents |
|---|---|
| `LeanWebP/Spec/` | what "correct" means, kept short so people can review it |
| `LeanWebP/Decoder/` | the decoder |
| `LeanWebP/Proofs/` | the proofs |
| `Cli/` | the `webp-verify` command |
| `playground/` | the browser demo |
| `tests/` | unit tests, the bad files, and a reference output |
| `scripts/` | `check.sh`, the libwebp comparison, and the libwebp download |

WebP is specified in [RFC 9649](https://www.rfc-editor.org/rfc/rfc9649.html).
