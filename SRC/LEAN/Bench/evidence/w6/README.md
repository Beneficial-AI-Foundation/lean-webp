# W6 fixed-width inverse cross-color transform

**Recommend integrating `505f604`.** Against the accepted W5 public runner, dev-large used **25.8% less batched decode time** and dev-narrow **30.7% less**, meeting both 20% targets. Their paired individual median latencies fell **26.4%** and **22.5%**. The official class-balanced public/libwebp ratio improved **7.6%**, from **7.317× to 6.761×** (W6 one-sided 95% upper bound **6.791×**). Direct W6/W5 mixed time fell **9.7%**. Noise had a repeatable **0.7%** batched regression, and texture's individual median rose **2.6%**. [Official score](score.json) · [W5 score](../w5/score.json) · [Direct ratios](comparison/ratios.json) · [Individual pairs](comparison/targets.json)

| Identity | Revision or setting |
|---|---|
| W5 integration base | `d9390ad227e0e07aa8f309559166172faedfacfa` |
| W5 measured decoder | `5ce20fed685bb45612dea8b69844f0f48f12710b` |
| W6 clean decoder | `505f604506527bb1e15b237a411f4848cbbe1033` |
| W5 / W6 public runner SHA-256 | `3e315b695ffc27950d5ec6815b55807d4a33e4c0a0d93abe22be448871effc89` / `3a976b9deef595df507412d21e5082ff7e2a2a4be4177c7b185406715a2479fe` |
| Manifest v1 SHA-256 | `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219` |
| Host and toolchain | `lean`, AArch64, CPU 7, Lean 4.36.0, libwebp 1.6.0 timing and 1.3.2 conformance |

The W5 public runner was copied before rebuilding and its hash matched the official W5 binary. The W6 hash matches the clean official quick and both supplemental comparisons. [Build identity and commands](run.json) · [Direct binary hashes](comparison/run.json)

## Target and mixed timings

The first two timing columns are separate quick-session batch medians in microseconds. The direct ratio pairs the two public runners in each of 24 rounds, shuffles images, and reverses each image's runner order on alternate rounds. Parentheses show 5th–95th percentiles from 10,000 complete-round bootstrap resamples. All 162 official and 432 direct batches lasted at least 100 ms. Direct mixed time was **0.9031×** W5 (0.9007–0.9057). Official W6/frozen time was **0.2441×** (upper 0.2450×). [Official observations](paired.jsonl) · [Direct observations](comparison/paired.jsonl) · [Scores, single median/p95 and throughput by engine](score.json)

| Image | W5 batch µs | W6 batch µs | Direct W6/W5 (5th–95th) | W6/native | W6 MPix/s | W6 peak KiB (Δ) |
|---|---:|---:|---:|---:|---:|---:|
| dev-icon | 18.7 | 18.5 | 1.0000 (0.9977–1.0026) | 3.07× | 13.87 | 5,360 (0) |
| dev-large | 49,266.3 | 36,293.4 | 0.7421 (0.7398–0.7447) | 16.08× | 28.89 | 14,096 (+32) |
| dev-narrow | 51.8 | 35.9 | 0.6926 (0.6872–0.6979) | 1.82× | 42.86 | 5,296 (0) |
| dev-noise | 408.4 | 414.8 | 1.0075 (1.0033–1.0125) | 6.10× | 15.43 | 5,424 (+16) |
| dev-palette | 137.7 | 138.2 | 0.9887 (0.9834–0.9938) | 5.95× | 133.33 | 5,536 (+16) |
| dev-photo | 7,964.0 | 7,471.2 | 0.9280 (0.9260–0.9302) | 16.93× | 4.93 | 5,840 (+16) |
| dev-sprite | 90.7 | 88.1 | 0.9522 (0.9420–0.9617) | 6.20× | 104.60 | 5,392 (0) |
| dev-texture | 97.0 | 100.5 | 0.9768 (0.9647–0.9897) | 5.88× | 203.85 | 5,520 (0) |
| dev-tiled | 29,007.4 | 29,367.6 | 0.9914 (0.9877–0.9949) | 28.01× | 8.93 | 9,680 (−16) |

The native ratios by workload class were 3.07× icon, 12.91× palette, 6.20× sprite, 16.93× photo, 6.10× noise, 5.88× texture, 1.82× narrow and 16.08× large. The official quick still exceeds native time on all nine inputs, with tiled the slowest. The following individually timed pairs used the same binaries over 63 shuffled rounds, alternating the engine order for each fixture. [Direct individual samples](comparison/targets.json) · [Official individual samples](single_ns.json)

| Image | W5 single median / p95 µs | W6 single median / p95 µs | Median change |
|---|---:|---:|---:|
| dev-large | 49,186.001 / 50,537.084 | 36,185.167 / 36,693.333 | −26.4% |
| dev-narrow | 63.209 / 76.958 | 48.958 / 57.292 | −22.5% |
| dev-texture | 108.542 / 131.167 | 111.375 / 138.333 | +2.6% |

## Regression recheck

The earlier isolated W5 trial measured texture at 1.0210× W5, and noise, palette, texture and tiled had higher batch medians across the two official quick sessions. We retested these four fixtures and icon using the same binaries, seed 20261125, reversed process startup order and 24 adjacent pairs per fixture. An independent CPU6 validation overlapped the final 7.5 seconds of the first supplemental run. That run is archived separately. The table gives the repeat on the reserved quiet host, 02:32:28–02:32:59 UTC. The official quick, primary 24-round suite and individual latencies finished before the overlap. [Quiet recheck pairs](recheck/paired.jsonl) · [Quiet ratios](recheck/ratios.json) · [Overlapping run](recheck-overlap/run.json) · [Overlapping pairs](recheck-overlap/paired.jsonl)

| Image | Primary W6/W5 | Quiet repeat (5th–95th) |
|---|---:|---:|
| dev-icon | 1.0000 | 0.9913 (0.9875–0.9945) |
| dev-noise | 1.0075 | 1.0070 (1.0019–1.0139) |
| dev-palette | 0.9887 | 0.9679 (0.9633–0.9726) |
| dev-texture | 0.9768 | 0.9950 (0.9822–1.0076) |
| dev-tiled | 0.9914 | 0.9834 (0.9801–0.9867) |

Noise's slowdown persisted in both clean batch sessions. Its fixture declares no transforms. The lookup loop kept its 6,884-byte machine-code size and moved from address 0x117184 to 0x117244. The complete runner's text grew by 628 bytes. These observations permit code-layout effects but do not establish the cause. Texture uses subtract-green, and its measurements depend on the protocol. Its quick median and individual-pair median rose, the full paired-batch comparison improved, and the quiet batch recheck included parity. Monitor noise and texture on the integration binary. [Fixture coverage](../../coverage.json) · [Isolated W5 cross-color trial](../component-trials/w5-color-probe.tar.gz)

## Executable, proofs and resource bounds

The fixed-width helper sign-extends the relevant byte from each word, multiplies in UInt32 and shifts right by five. A wrapped negative product and its signed mathematical value differ by a multiple of 2³². After floor division by 32 the difference is a multiple of 2²⁷, so the low eight bits agree with signed arithmetic right shift, including negative products between −31 and −1. Red is reduced to one byte before it is sign-extended for the red-to-blue correction. The final mask preserves the alpha and green bytes exactly. [Word inverse and proof](../../../LeanWebP/Decoder/Fast/CrossColor.lean)

- `Fast.CrossColor.signExtendByte_toNat` relates the machine sign extension to the frozen signed-byte conversion modulo 2³². The finite conversion lemma uses `decide +kernel` for all 256 byte values.
- `Fast.CrossColor.channelDelta_mod_byte` proves the shifted product agrees modulo 256 with the integer delta. `Fast.CrossColor.inverse_eq_ref` proves exact 32-bit output equality for every coefficient word and ARGB pixel.
- The existing cross-color loop specializes its coordinate and pixel functions. The predictor retains its original implementation. `Fast.Transforms.applyWith` retains its signature and specialization attribute. `Fast.Transforms.applyWith_div_eq_ref`, `apply_eq_ref` and `applyAll_eq_ref` link the stage to the frozen decoder, including zero width and missing tiles. `Fast.decodeStream_eq_ref` and `LeanWebP.decode_eq_ref` establish equality on the public path for every input and configuration. [Shared loop](../../../LeanWebP/Decoder/Fast/Transforms.lean) · [Stream proof](../../../LeanWebP/Decoder/Fast/Stream.lean) · [Public proof](../../../LeanWebP/Decoder/Decode.lean)

The AArch64 release binary calls the unboxed helper directly. The helper is 68 bytes, comprising 16 register instructions and a return. It uses sign extraction, three multiplies, shifts, adds and bitfield insertion, with zero memory accesses and zero calls. No additional tile array, pixel buffer or per-pixel scratch allocation is needed. The two instrumented Lean allocator entry points reported exactly the same allocation counts and requested bytes on every input. Counts on large were 2,653,081 calls / 50,951,352 bytes, on narrow 894 / 18,008 and on photo 951,156 / 18,716,464. Peak process RSS changed by −16 to +32 KiB. [Hot function disassembly](word.asm) · [Call from the specialized loop](loop-call.asm) · [W6 allocations](profile.json) · [W5 allocations](../w5/profile.json)

## Profile and next experiment

The W5 integer arithmetic took 276/1,029 CPU samples on large, 316/1,014 on narrow and 78/994 on photo. W6 counted zero legacy arithmetic samples across the suite. Its word helper took 25/1,008 on large, 16/1,025 on narrow and 4/976 on photo. W5's sampled ceiling for eliminating the old helper alone was 1.1007× speedup, or 9.15% less mixed time with every other path fixed. The direct whole-executable reduction was 9.69%. The sampling estimate and the observed variation on unaffected paths account for why the two figures need not coincide. [Before attribution](attribution-w5.json) · [After attribution](attribution-w6.json) · [W5 ceiling](../w5/color-ceiling.json)

| Stage, ranked by W6 CPU share | W5 | W6 |
|---|---:|---:|
| Symbol lookup | 20.8% | 22.6% |
| Inverse transforms | 25.5% | 19.8% |
| Other pixel loop | 16.3% | 17.9% |
| Other prefix setup | 9.5% | 10.6% |
| Copy and cache insert | 9.0% | 9.2% |
| Color cache | 6.4% | 6.5% |
| Prefix histogram | 4.7% | 5.2% |
| Prefix ordering | 4.2% | 4.7% |
| Other | 2.4% | 2.8% |
| Lookup table setup | 1.1% | 0.8% |

Symbol lookup leads on photo (62.6%) and noise (48.2%). Inverse transforms lead on sprite (48.3%), palette class (33.4%) and narrow (27.9%). Other pixel-loop work leads on large (33.2%), just ahead of symbol lookup (30.7%). Other prefix setup leads on icon (34.2%), and copying plus cache insertion leads on texture (30.5%). Shares average each image within its class and weight all eight classes equally. Full results preserve the class and image distributions. [W6 stages](stages-w6.json) · [W5 stages](../w5/stages-w5.json) · [Raw folded stacks](stacks)

**Next, test bounded multi-group prefix lookup on cache-absent top-level streams.** On W6, 565/976 photo samples (57.9%) fall specifically in the existing top-level pixel loop's symbol decoder. Making only those lookups free gives a **2.375× photo speedup ceiling**. Photo is the only eligible development fixture in the P8 trace and represents one of eight equally weighted classes. With the others fixed, the ceiling is **1.114× mixed speedup**, or **10.25% less mixed time**. This sample-based estimate includes the original lookup calls and excludes parsing the group and entropy subimages. [Per-image counts and ceiling](attribution-w6.json) · [Calculation](attribution.py)

P8 measured 0.6566× photo and 0.9425× mixed on W3 plus the single-group decoder, including setup. From W6, test **at least 25% less photo time and 4% less mixed time**. Retain the tested cap of 2–16 groups, at least 2,048 pixels and 10,240 remaining bits per group, and at most 40,960 retained table payload bytes. Prove selection agrees at every position, including missing and out-of-range IDs, then prove exact error or output and cursor for the complete pixel loop. Keep long codes and short tails on the original reader, singleton symbols at zero bits, and cached streams on the existing W3 path. The P8 trial built 19 tables for photo and hit on 96.49% of its table attempts. [P8 implementation, proofs and measured trials](../component-trials/p8-multigroup.tar.gz)

## Validation and reproduction

Lean LSP checked the arithmetic and stage proofs. The full project check passed **134 unit checks**, **14 reference graph hashes**, **31 release modules** and all **77 named axiom reports**. New public-stage comparisons cover negative fractions, coefficients −128 and 127, restored red crossing 127 and wrapping 255 to zero, both blue corrections, ignored coefficient high bits and nontrivial preserved alpha and green channels. The quick validated **all 28 manifest records**, comprising 17 exact PAMs and 11 exact refusal tags/exits. Strict independent conformance against pinned libwebp 1.3.2 matched **1,000/1,000** generated inputs at seed 1. [Unit and proof log](proofs.log) · [Axiom declarations](../../../scripts/axioms.lean) · [Edge checks](../../../Tests/Unit.lean) · [Manifest validation](validation.json) · [Strict conformance](conformance-1000.log)

Save the W5 runner before rebuilding. At the clean W6 source head run these commands from the repo root.

```sh
./scripts/check.sh
./scripts/fetch-reference-tools.sh
python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1
python3 -I bench/run.py quick
```

With the recorded evidence scripts available and the public runner hashes verified, use fresh output directories on reserved CPU7 for the supplemental measurements. The driver generator applies the recorded labels and fixture lists to the W4 and W5 drivers. Its output reproduced all three timed script hashes byte for byte.

```sh
python3 -I bench/evidence/w6/prepare-drivers.py
python3 -I build/w6-compare.py build/w6-comparator-w5 tools/bench-build/runner build/w6-repeat
python3 -I build/w6-targets.py build/w6-comparator-w5 tools/bench-build/runner build/w6-repeat/targets.json
python3 -I build/w6-recheck.py build/w6-comparator-w5 tools/bench-build/runner build/w6-repeat-five
python3 -I bench/evidence/w4/stages.py bench/evidence/w6
python3 -I bench/evidence/w6/attribution.py bench/evidence/w6
objdump -d --disassemble=lp_lean_x2dwebp_LeanWebP_Fast_CrossColor_inverse tools/bench-build/runner
```

Resolve the evidence commit with `git log -1 --format=%H --diff-filter=A -- bench/evidence/w6/README.md`. [Official build](build.log) · [Reference tools](conformance-build.log)
