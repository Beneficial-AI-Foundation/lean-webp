# lean-webp

**A WebP lossless decoder in Lean 4, with machine-checked guarantees.**

A WebP lossless decoder written in [Lean 4](https://lean-lang.org/). Every buffer
access is either proved in range when the code is compiled or checked when it
runs, every function is accepted only
after a termination check, and the guarantees in [specs.csv](specs.csv) are
theorems proved for every possible input, not only the ones tested.

| 19 | 1,000 / 1,000 | 0 |
|---|---|---|
| guarantees proved ([specs.csv](specs.csv)) | pixel-identical to libwebp (tested) | axioms beyond Lean's standard three |

> **Why.** In 2023 a crafted image could take over a device through libwebp, the
> WebP decoder in Chrome, Android and many apps
> ([CVE-2023-4863](https://nvd.nist.gov/vuln/detail/CVE-2023-4863)): it wrote past
> the end of a buffer. Here every table's size is part of its type, so an
> out-of-range index does not compile; Lean's type checker enforces that, and
> `scripts/check.sh` bans the escape hatches (`unsafe`, `partial`, `panic!`,
> crashing accessors). That is a checked build gate, not a theorem about the whole
> decoder. A table claiming more entries than exist is never used: that one is a
> theorem (`kraft_condition_of_walk`). See [LIMITS.md](LIMITS.md) for what is and
> isn't proved.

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

- `canonical_lookup_in_range` — the position used to look a code up in a table's
  sorted symbol list is inside the list, given the lookup loop's invariant, and
  reading a symbol fails only on input running out or no code matching in 15 bits
- `kraft_condition_of_walk` — every multi-symbol decoding table the decoder reads
  from a file has code lengths of at most 15 that fill the code space exactly (the
  Kraft condition), so a table claiming more entries than exist is never used
- `routable_only_for_lossy` — only a lossy VP8 file is refused with "try another
  decoder" (exit 3); everything else it refuses fails closed (exit 2)

## Claims

| | |
|---|---|
| **Proved** | The statements in [specs.csv](specs.csv): oversized images refused with `tooLarge`, the fast decoder equal to the frozen reference decoder, header and colour-cache bounds, over-subscribed decoding tables never used, complete tables accepted and decoded as the format's canonical codes, the header read as the format defines it, fail-closed routing. See [docs/PROOFS.md](docs/PROOFS.md). |
| **By construction, no theorem** | In-bounds access (types plus the `check.sh` source policy), termination (Lean's termination checker, plus a build check that nothing `decode` runs is `partial`, `unsafe` or `opaque`), stack use independent of the input (a build check that no compiled function is recursive), the size check running before the pixel buffer is allocated. |
| **Tested** | Pixel-equivalence with libwebp; refusal of each attack file for its intended reason. Test results; no theorem claims them. |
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
