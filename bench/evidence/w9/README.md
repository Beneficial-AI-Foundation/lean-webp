# W9 packed palette-index extraction

**Recommend accepting `350b446`.** Direct W9/W8 time fell **56.7% on tiled and 5.8% across classes**. The independent repeat measured **56.0% and 4.4%**, clearing both targets of 35% and 2%. Median individual tiled latency fell from **24.938 ms to 10.767 ms**. Texture was 2.5% faster in the first session and 4.2% slower in the repeat. [Primary ratios](comparison/ratios.json) · [Repeat ratios](recheck/ratios.json) · [Individual calls](comparison/targets.json)

| Identity | Value |
|---|---|
| Accepted integration base | `90c8c146d56889dec0f3f3a0931cfa906823c235` |
| W8 decoder | `3c2e2f3d35463c23ceadc31f532d425e1c1a9c51` |
| W9 clean decoder | `350b44648cbcd4c85ff99934428b6ec7cbc84655` |
| Saved W8 public runner SHA-256 | `4ffd79cc77348426edca5ddcb844381ce0ee3aed7fea83d8f9da9c935a65bf22` |
| Measured W9 public runner SHA-256 | `51502c61deba5c5ea1c532361d81261fea3844ad02de7bf7f890cc61da118f47` |
| Manifest SHA-256 | `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219` |
| Host | AArch64, release CPU 7, Lean 4.36.0, timed libwebp 1.6.0 |
| Exclusive timing reservation | 2026-11-24 03:07:46 through 03:10:15 UTC, including both rechecks and profiling |

## Measurements

The official six-round quick measured **5.5288× native time** (upper 95% bound 5.5491×), compared with 5.8987× on W8. W9 used **0.2014× frozen decoder time** (upper 0.2028×). All nine images remain slower than native. The primary direct mixed ratio was **0.9421** (0.9402–0.9441), and the repeat was **0.9561** (0.9522–0.9597). The original quick session and direct comparisons use different denominators. The latter always pair the two public binaries on identical inputs. [Official scores including per-engine medians, p95s and throughput](score.json) · [Official raw batches](paired.jsonl) · [W8 scores](../w8/score.json)

Both direct sessions shuffled the nine images by round and alternated engine order per image. The 24-round primary used seed 20261124. The 16-round repeat reversed process startup order and used seed 20261129. Bounds are 5th and 95th percentiles of 10,000 whole-round bootstrap resamples. All 162 official, 432 primary and 288 repeat batches exceeded 100 ms. [Primary raw pairs](comparison/paired.jsonl) · [Repeat raw pairs](recheck/paired.jsonl) · [Host and compiler fingerprints](run.json)

| Image | W8 / W9 official batch median µs | Direct W9/W8 (bounds) | Repeat W9/W8 (bounds) | W9/native | W9 peak RSS KiB (change) | Allocation calls / requested bytes |
|---|---:|---:|---:|---:|---:|---:|
| dev-icon | 18.55 / 19.34 | 0.9989 (0.9909–1.0088) | 0.9949 (0.9906–0.9987) | 3.08× | 5,360 (-80) | 1,524 / 30,192 |
| dev-large | 28,608.93 / 28,709.20 | 0.9851 (0.9815–0.9885) | 1.0041 (0.9997–1.0088) | 12.45× | 14,080 (-64) | 2,653,081 / 50,951,352 |
| dev-narrow | 35.60 / 36.50 | 0.9980 (0.9906–1.0057) | 1.0159 (1.0120–1.0200) | 1.76× | 5,312 (-48) | 894 / 18,008 |
| dev-noise | 411.27 / 413.92 | 1.0056 (1.0034–1.0079) | 0.9958 (0.9928–0.9984) | 5.89× | 5,424 (-48) | 71,065 / 1,414,376 |
| dev-palette | 135.88 / 140.89 | 1.0193 (1.0111–1.0285) | 0.9931 (0.9805–1.0071) | 6.32× | 5,536 (-64) | 6,414 / 127,112 |
| dev-photo | 3,581.67 / 3,685.29 | 0.9977 (0.9933–1.0019) | 1.0041 (1.0025–1.0055) | 8.03× | 5,856 (-80) | 508,868 / 9,988,208 |
| dev-sprite | 87.62 / 88.00 | 0.9724 (0.9666–0.9781) | 0.9991 (0.9907–1.0072) | 5.80× | 5,408 (-48) | 1,291 / 25,800 |
| dev-texture | 103.23 / 101.25 | 0.9752 (0.9647–0.9866) | 1.0416 (1.0127–1.0685) | 5.89× | 5,520 (-80) | 2,751 / 54,832 |
| dev-tiled | 24,445.06 / 11,009.23 | 0.4331 (0.4319–0.4344) | 0.4400 (0.4381–0.4418) | 10.12× | 9,696 (-80) | 1,429,977 / 27,533,664 |

The palette class gives equal weight to tiled and palette. Its direct geometric mean was **0.6644×** (0.6617–0.6674) and **0.6610×** (0.6568–0.6657) in the repeat. The `dev-palette` stream uses subtract-green and a color cache. It bypasses packed palette expansion and was 1.9% slower in the primary and 0.7% faster in the repeat. All nine allocation counts and requested-byte totals matched W8 exactly. Reported W9 peak RSS differed by −48 to −80 KiB. These are process peaks. [Allocation profiles](profile.json) · [W8 profiles](../w8/profile.json) · [Transform inventory](../../coverage.json)

| Individual decode, 63 alternating pairs | W8 median / p95 µs | W9 median / p95 µs |
|---|---:|---:|
| dev-tiled | 24,938.458 / 26,003.541 | 10,767.458 / 11,396.000 |
| dev-palette | 158.000 / 187.958 | 153.250 / 177.833 |
| dev-texture | 125.375 / 142.959 | 116.750 / 144.333 |
| dev-large | 28,422.875 / 29,487.208 | 28,217.667 / 29,056.583 |

Texture's repeat ratio rose from 1.0080 in the first eight rounds to 1.0764 in the final eight. Its W9-first and W9-second ratios were 1.0215 and 1.0621. The primary run showed ratios of 0.9753 and 0.9751 by order. Individual texture medians also favored W9, with p95 increasing by 1.37 µs. Texture executes subtract-green and the original cache-absent pixel loop. Both binaries give that loop 7,760 bytes of text, and the linker moved its address from 0xfe78c to 0xfea4c. The candidate's executable text grew by 7,524 bytes. These records show sensitivity to the measurement session. They cannot establish the cause of the repeat slowdown. The repeat also measured narrow 1.6% slower and photo 0.4% slower. Noise's 0.6% primary slowdown reversed in the repeat. No bypass case regressed in both paired sessions. [Individual raw samples](comparison/targets.json) · [Official single-call series](single_ns.json)

## Decoder and correctness

The public transform chain dispatches color indexing to `Fast.PaletteIndex.expand`. Its specialized loop computes the packed source offset from the row, sampled width and horizontal packing factor. A single mask, the palette vector length minus one, is passed to every iteration. The low bits come from the packed pixel’s green channel. Extraction operates on Lean naturals and admits arbitrary shifts. The proof that the result fits the palette is erased. Generated C shows one palette-length read and one subtraction before entering the loop. The index helper contains a right shift and a bitwise AND. The packing factor still requires one power calculation at setup, and the loop still divides for the source position. [Implementation](../../../LeanWebP/Decoder/Fast/PaletteIndex.lean) · [Generated call inspection](codegen.json)

- `Fast.PaletteIndex.extractIndex_eq` proves function equality for every bit width, green value and shift. It equates the resulting bounded index with division by the shift's power of two followed by modulus by the palette size. `paletteValue_eq` lifts this to equality of the actual vector reads.
- `Fast.PaletteIndex.expand_eq_ref` proves equality of the complete `Except ClosedError (Stage height)`. Substituting the arithmetic equality makes the reference and fast recursions definitionally equal. The source offset, partial-row transitions, source bounds check, row count, output width and every pixel agree. Zero-width refusal precedes width mismatch, which precedes destination allocation. A malformed packing factor can still reach the identical source bounds error.
- `Fast.Transforms.applyWith_div_eq_ref`, `apply_eq_ref` and `applyAll_eq_ref` connect the specialization to the stream proof and `LeanWebP.decode_eq_ref` for every config and input. The W8 entropy selectors, reader window and header size gate have the W8 executable definitions. The optional-table payload bounds are 2,560 bytes for a single group and 40,960 for the W7 prepared selector. Palette expansion requires the existing restored pixel vector and one shared scalar mask. [Shared transform routing](../../../LeanWebP/Decoder/Fast/Transforms.lean) · [Public proof](../../../LeanWebP/Decoder/Decode.lean) · [Table bound](../../../LeanWebP/Decoder/Fast/MultiLookup.lean)

The nine new checks exercise all four packing factors, green extraction with unrelated channel bits, partial final bytes on two rows, restored width at zero height, both width errors, a read past the packed input and a shift of 2⁸⁰. Lean LSP reported no diagnostics for the new component and its caller and closed both branches of the stage equality. Release checks passed 160 tests, 14 frozen source hashes, 33 release modules and 88 named allowlisted axiom reports. All 28 manifest records passed (17 exact images and 11 refusals), and the independent pinned libwebp 1.3.2 generator matched 1,000 of 1,000 seeded images. [Tests](../../../Tests/Unit.lean) · [Proof audit](proofs.log) · [Manifest validation](validation.json) · [Conformance](conformance-1000.log)

## Profile and next experiment

Only `dev-tiled` uses the color-indexing transform. W8 had 615 of 1,011 samples in palette expansion, including 579 in power operations. W9 has 96 of 973 samples there and zero in power operations. Eliminating *all remaining* expansion would yield at most 1.1095× tiled and 1.0065× mixed in this sample. The W8 estimate was 2.553× tiled and 1.0603× mixed. The two direct measurements include variation on every workload. [W8 attribution](../w8/attribution-w8.json) · [W9 attributed counts and ceilings](attribution-w9.json)

The leading W9 stages by class-balanced sample share are symbol lookup (23.44%), inverse transforms (19.01%), remaining pixel-loop work (16.68%), other prefix setup (10.21%) and copies with cache insertion (9.37%). The W8 shares were 21.51%, 21.90%, 15.59%, 11.07% and 9.47%. An ideal component ceiling uses the residual fraction for each image, its within-class geometric mean and then the geometric mean over eight classes. It assumes the identified samples can be completely eliminated at zero setup cost. [W8 stage attribution](../w8/stages-w8.json) · [W9 per-class and per-image attribution](attribution-w9.json)

1. **P14, bounded lookups for cached multi-group streams.** The top-level fallback pixel path accounts for 380/984 large and 518/973 tiled samples specifically beneath canonical symbol lookup. Removing those samples would yield at most 1.629× large, 2.138× tiled and **1.1146× mixed**. P14 previously used 32 and 52 tables respectively and hit 99.52% and 99.87% of attempted lookups. It reduced dedicated large latency by 17.86%, tiled by 11.63% and mixed time by 3.25% on the P8 control. Test at least 15% lower large, 10% lower tiled and 2% lower mixed time against W9. Measure lookup admission, setup and peak memory under the 40,960-byte table-payload limit, with sprite and photo as bypass controls. [Measured P14 trial](../component-trials/p14-cached.tar.gz)
2. **P9, construct simple prefix codes directly.** Simple header frames account for 320/982 narrow and 84/983 icon samples. Dropping their entire inclusive cost gives a 1.0793× mixed ceiling. Parsing the header still costs time. The isolated sparse-order comparison measured 5.51% less mixed time. [P9 trial](../component-trials/p9-simple.tar.gz)
3. **P10a, skip absent-cache insertion after LZ77 copies.** The reference insertion loop reached from uncached or prepared paths accounts for 195/968 texture and 126/1,001 sprite samples. The ideal mixed ceiling is 1.0545×. The experiment against W3 measured 5.32% less mixed time. [Separated LZ77 trials](../component-trials/w3-lz-independent.tar.gz)

## Reproduction

From W8, save `tools/bench-build/runner` to `build/probes/w8-runner` and verify its digest. On the clean W9 source commit run the commands below. The direct tools come from this evidence commit. Each comparison directory must be fresh.

```sh
./scripts/check.sh
./scripts/fetch-reference-tools.sh
python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1
python3 -I bench/run.py quick
python3 -I bench/evidence/w9/prepare-drivers.py
python3 -I build/w9-compare.py build/probes/w8-runner tools/bench-build/runner build/w9-comparison
python3 -I build/w9-targets.py build/probes/w8-runner tools/bench-build/runner build/w9-comparison/targets.json
python3 -I build/w9-recheck.py build/probes/w8-runner tools/bench-build/runner build/w9-recheck
python3 -I bench/evidence/w9/codegen.py
python3 -I bench/evidence/w9/attribution.py bench/evidence/w9
```

The evidence commit can be resolved with `git log -1 --format=%H --diff-filter=A -- bench/evidence/w9/README.md`. [Build record](build.log) · [Conformance tools](conformance-build.log)
