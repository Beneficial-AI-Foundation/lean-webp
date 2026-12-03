# lean-webp

**WebP decoding with proved memory safety.**

A WebP lossless decoder written in [Lean 4](https://lean-lang.org/). Bounds,
termination and malformed-input handling are machine-checked — for every possible
input, not only the ones tested.

| 40 | 1,000 / 1,000 | 0 |
|---|---|---|
| theorems proved | pixel-identical to libwebp | unproved assumptions |

> **Why.** In 2023 a crafted image could take over a device through libwebp, the
> WebP decoder in Chrome, Android and many apps
> ([CVE-2023-4863](https://nvd.nist.gov/vuln/detail/CVE-2023-4863)): it wrote past
> the end of a buffer. Here, the decoding table's size is part of its type, and a
> table claiming more entries than exist is refused before anything is built.
> Lean's kernel checks both.

## Quick start

Requires [elan](https://github.com/leanprover/elan), a C compiler and Python 3.
No admin rights.

The Lake project is `SRC/LEAN`; run the commands below from there.

```bash
cd SRC/LEAN
lake build                          # builds, and checks every proof
./scripts/check.sh                  # proofs, gates, axiom audit, unit tests
python3 ../playground/server.py     # http://localhost:8000 — drop in a file
```

## Demo

Build libwebp once, to compare against (from `SRC/LEAN`):

```bash
./scripts/fetch-reference-tools.sh
```

**Identical output.** Decode with both, compare byte for byte:

```bash
./.lake/build/bin/webp-verify decode ../playground/samples/photo.webp -o /tmp/ours.pam
tools/libwebp-1.3.2-src/examples/dwebp -quiet -pam ../playground/samples/photo.webp -o /tmp/ref.pam
cmp /tmp/ours.pam /tmp/ref.pam && echo "identical to libwebp"

python3 -I scripts/check-conformance.py --count 1000 --size 96
```

The second command repeats it on 1,000 images encoded by libwebp's own encoder.
Expect `1000/1000 matched libwebp exactly`.

**Malformed input is refused, not crashed on.**

```bash
./.lake/build/bin/webp-verify decode ../playground/samples/attack-oversubscribed.webp
./.lake/build/bin/webp-verify decode ../playground/samples/image-bomb.webp
./.lake/build/bin/webp-verify decode ../playground/samples/truncated.webp
```

| File | Problem | Refused as |
|---|---|---|
| `attack-oversubscribed.webp` | decoding table claims more entries than exist — the 2023 bug's shape | `invalidHuffman` |
| `image-bomb.webp` | 26 bytes claiming 268 million pixels | `tooLarge` |
| `truncated.webp` | cut off mid-stream | `truncated` |

**The proofs.** `./scripts/check.sh` rebuilds, so Lean re-checks everything, then
confirms there is no skipped proof (`sorry`) and no unchecked shortcut
(`native_decide`). The two central theorems are in
`SRC/LEAN/PROOF/LeanWebPProofs/PrefixCodes.lean`; their statements are in
`SRC/LEAN/SPEC/LeanWebPSpec/`, and [specs.csv](specs.csv) lists every user-facing
guarantee in plain English:

- `canonical_lookup_in_range` — decoding never looks outside its table
- `kraft_condition_of_walk` — a table claiming more entries than exist is always refused

## Claims

| | |
|---|---|
| **Proved** | In-bounds access, termination, output of exactly width × height, size limits applied before allocation, refusal of malformed decoding tables. See [docs/PROOFS.md](docs/PROOFS.md). |
| **Tested** | Pixel-equivalence with libwebp. A test result; no theorem claims it. |
| **Trusted** | The Lean tools, the C compiler, and the playground's web server. |

This removes one well-known class of bug from one widely attacked decoder. It does
not make a device unhackable.

## Status

- ✓ WebP lossless decoder, complete — all four transforms, colour cache, backward
  references, meta prefix codes
- ✓ Machine-checked proofs, no `sorry`
- ✓ Conformance against libwebp
- ○ Performance — roughly 10–25× slower than libwebp. Measured, never proved
- ○ Extended containers — files wrapping metadata are refused, not decoded
- ○ Lossy WebP — a separate format, out of scope by design

Full detail in [LIMITS.md](LIMITS.md).

## Layout

| Path | |
|---|---|
| `SRC/LEAN/` | the Lake project (`lakefile.toml`, `lean-toolchain`) |
| `SRC/LEAN/CODE/LeanWebP/Spec/` | the format's constants and the prefix-code counting the decoder is checked against |
| `SRC/LEAN/CODE/LeanWebP/Decoder/` | the decoder (`Reference.lean` is the frozen reference decoder) |
| `SRC/LEAN/CODE/WebpVerify.lean` | the `webp-verify` command |
| `SRC/LEAN/SPEC/LeanWebPSpec/` | the guarantees, as statements with plain-English descriptions |
| `SRC/LEAN/PROOF/LeanWebPProofs/` | their proofs |
| `SRC/LEAN/Tests/`, `SRC/LEAN/scripts/` | unit tests, malformed files, and the check scripts |
| `SRC/LEAN/Bench/`, `SRC/bench-evidence/` | the benchmark and its recorded runs |
| `SRC/playground/` | the browser demo |
| `SRC/TOOLS/SpecGraph.lean` | regenerates the spec dependency graph |

Format: [RFC 9649](https://www.rfc-editor.org/rfc/rfc9649.html) §3.
A **proof** here means a machine-checked argument covering every possible input —
not a test over selected ones.
