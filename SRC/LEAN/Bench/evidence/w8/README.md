# W8 shifts for tiled entropy-group selection

**Recommend integrating `3c2e2f3`.** Against W7, paired batched time fell **22.4% on large, 21.5% on photo and 6.3% across classes**, exceeding the 15%, 10% and 3% targets. A second full-suite comparison measured reductions of 22.2%, 21.8% and 7.0%, respectively. Tiled recovered its W7 regression, using **13.8% less time** in the first comparison and **17.1% less** in the repeat. The official class-balanced public/libwebp ratio improved **7.8%**, from **6.396× to 5.899×**, with a W8 one-sided 95% upper bound of **5.929×**. Texture was 8.8% slower in the first direct comparison and 0.3% slower in the repeat, whose interval included parity. [W8 quick score](score.json) · [W7 quick score](../w7/score.json) · [Primary paired ratios](comparison/ratios.json) · [Repeat](recheck/ratios.json)

| Identity | Revision or setting |
|---|---|
| Accepted integration base | `173e50989726cfb0364f512a0e232d5c06850287` |
| W7 measured implementation | `8749b02d60770cc4da38bec5ddcd23627cd7b505` |
| W8 clean implementation | `3c2e2f3d35463c23ceadc31f532d425e1c1a9c51` |
| W7 / W8 public runner SHA-256 | `9019e28fdc09e051e5705285ca60a89f050733f985219e7bceb64c713a3b8896` / `4ffd79cc77348426edca5ddcb844381ce0ee3aed7fea83d8f9da9c935a65bf22` |
| Manifest v1 SHA-256 | `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219` |
| Machine and tools | `lean`, AArch64, CPU 7, Lean 4.36.0, libwebp 1.6.0 for timing and 1.3.2 for conformance |

Before rebuilding, the W7 public binary was saved to `build/probes/w7-runner` and verified against the recorded W7 binary hash. The official quick ran on the clean W8 code commit. Both paired sessions and the target-latency session used that same candidate executable. The earlier W6 selector prototype measured 0.7895× large, 0.8774× photo and 0.9396× mixed time. [Run, machine and compiler fingerprints](run.json) · [Direct runner hashes](comparison/run.json) · [W6 isolated trials](../component-trials/w6-components.tar.gz)

## Timing

The quick columns are batch medians in microseconds from separate sessions. The direct W8/W7 ratios compare adjacent public-executable batches for each fixture. Each round shuffled the images and alternated runner order per image. The repeat changed the seed, reversed process startup order, and collected 16 rounds following the primary 24. Parentheses show 5th–95th percentiles from 10,000 whole-round bootstrap resamples. All 162 official, 432 primary and 288 repeat batches exceeded 100 ms. [Official batches](paired.jsonl) · [Primary batches](comparison/paired.jsonl) · [Repeat batches](recheck/paired.jsonl)

| Image | W7 quick µs | W8 quick µs | Direct W8/W7 (5th–95th) | Repeat W8/W7 (5th–95th) | W8/native | W8 peak KiB (Δ) |
|---|---:|---:|---:|---:|---:|---:|
| dev-large | 36,418.7 | 28,608.9 | 0.7763 (0.7728–0.7799) | 0.7783 (0.7750–0.7809) | 12.78× | 14,144 (+16) |
| dev-photo | 4,688.7 | 3,581.7 | 0.7846 (0.7835–0.7856) | 0.7818 (0.7791–0.7851) | 7.86× | 5,936 (0) |
| dev-tiled | 29,235.9 | 24,445.1 | 0.8622 (0.8596–0.8648) | 0.8294 (0.8185–0.8384) | 23.29× | 9,776 (+32) |
| dev-icon | 19.0 | 18.5 | 1.0034 (0.9993–1.0083) | 1.0130 (1.0071–1.0183) | 3.08× | 5,440 (−16) |
| dev-narrow | 36.8 | 35.6 | 0.9608 (0.9573–0.9645) | 1.0042 (1.0002–1.0082) | 1.81× | 5,360 (0) |
| dev-noise | 414.4 | 411.3 | 0.9938 (0.9925–0.9950) | 0.9954 (0.9941–0.9967) | 6.07× | 5,472 (0) |
| dev-palette | 148.7 | 135.9 | 0.9653 (0.9587–0.9718) | 1.0016 (0.9930–1.0106) | 5.85× | 5,600 (0) |
| dev-sprite | 88.1 | 87.6 | 1.0286 (1.0211–1.0368) | 0.9919 (0.9850–0.9988) | 6.19× | 5,456 (−32) |
| dev-texture | 101.0 | 103.2 | 1.0882 (1.0786–1.0968) | 1.0032 (0.9898–1.0176) | 5.98× | 5,600 (−16) |

The primary mixed ratio was **0.9373** (0.9356–0.9391) and the repeat was **0.9298** (0.9274–0.9322). Official W8/frozen time was **0.2128×** (upper 0.2137×). The W7 ideal ceiling for eliminating selection was 7.06% less mixed time if all other work held fixed. Both direct measurements are within that sample-based estimate. The official comparison normalizes each session against its native comparator. All nine development images still take longer than libwebp. [Mixed and per-class scores, per-engine throughput and p95s](score.json) · [W7 selector ceiling](../w7/selector-ceiling.json)

| Individual decode, 63 alternating pairs | W7 median / p95 µs | W8 median / p95 µs | Median change |
|---|---:|---:|---:|
| dev-large | 35,840.541 / 36,589.000 | 28,369.625 / 28,675.833 | −20.8% |
| dev-photo | 4,669.792 / 4,759.083 | 3,638.042 / 3,719.250 | −22.1% |
| dev-tiled | 29,082.458 / 29,611.042 | 24,373.250 / 24,660.166 | −16.2% |
| dev-noise | 429.458 / 460.125 | 429.584 / 452.542 | +0.03% |

Large and photo met both latency targets on individual calls as well. Noise's median was within 0.126 µs of W7. Sprite's 2.9% primary regression reversed in the repeat. Icon was 0.3% and 1.3% slower, with only the repeat interval excluding parity. Narrow and palette also switched sides between sessions. Texture and sprite have no cache or tiled selector and enter the same frozen pixel loop. That loop kept its 7,760-byte size and moved by 64 bytes in the executable, whose text grew by 1,300 bytes. Timing includes surrounding dispatch, process placement and code layout. These comparisons do not isolate the cause of the variation. Recheck texture, sprite and icon at integration. [All individual pairs](comparison/targets.json) · [Official individual latencies](single_ns.json) · [Coverage](../../coverage.json)

## Executable and proofs

The shared inline `Fast.Pixels.entropyTileIndex` obtains the row and column from the pixel position and image width, right-shifts each coordinate by the selector precision, and uses the entropy width to form a row-major tile index. Both the fallback selector and W7 prepared selector check precision zero first and return group zero directly. Positive-precision selectors keep both checked reads for the entropy tile and group. The cache-absent untiled fallback retains the frozen pixel loop. The specialized fallback handles cached or tiled streams, including cache-absent tiled streams that fail W7's setup gate. [Coordinate and fallback selector](../../../LeanWebP/Decoder/Fast/Pixels.lean) · [Prepared selector](../../../LeanWebP/Decoder/Fast/MultiLookup.lean)

- `Fast.Pixels.entropyTileIndex_eq` proves equality to the two reference divisions for **all** widths, positions, precisions and entropy widths, via `Nat.shiftRight_eq_div_pow`. Width zero retains Lean's total division and modulus semantics. An arbitrarily large precision never requires the executable to materialize its power of two.
- `Fast.Pixels.selectGroup_eq` proves equality of the entire selection function, covering every logical position, missing tile and out-of-range ID. `Fast.Pixels.decodePixels_eq_ref` substitutes the selector and cache-insertion equalities into the specialized loop. Every recursive literal, cache or LZ77 branch selects from its advanced position.
- `Fast.MultiLookup.select_eq_codesFor` projects the selected prepared group's codes and proves the exact original result. This feeds `Fast.MultiLookup.loop_eq_ref`, `Fast.MultiLookup.decode_eq_ref`, and the existing stream and public `LeanWebP.decode_eq_ref` proofs, including errors and the final reader. [Prepared-loop and payload proofs](../../../LeanWebP/Decoder/Fast/MultiLookup.lean) · [Public proof](../../../LeanWebP/Decoder/Decode.lean) · [Axiom declarations](../../../scripts/axioms.lean)

Generated C confirms that both hot selectors inline the coordinate helper and perform one width division, one width modulus and two shifts. Each specialized loop calls its selector directly. Neither selector contains a power operation. W7 sampled power calls under the top-level selector on all three tiled fixtures. W8 recorded zero on every fixture. [Generated-code check and call sites](codegen.json) · [Inspection script](codegen.py)

| Top-level selector | W7 samples / total | W7 in power | W8 samples / total | W8 in power |
|---|---:|---:|---:|---:|
| dev-large | 236 / 1,045 | 216 | 40 / 983 | 0 |
| dev-photo | 228 / 1,005 | 199 | 39 / 1,007 | 0 |
| dev-tiled | 140 / 1,037 | 121 | 21 / 1,011 | 0 |

The change introduces no tables, temporary arrays or pixel buffers. The W7 proof still bounds total retained prepared payload at **40,960 bytes** over at most 16 groups. The single-group bound remains 2,560 bytes. W8 calls the same preparation code under the same guards and leaves the per-table scratch bound at 6,144 bytes of temporary element storage on this host. Both instrumented Lean allocation counts and requested bytes matched W7 on all nine fixtures. Large used 2,653,081 calls / 50,951,352 bytes, photo 508,868 / 9,988,208, and tiled 1,429,977 / 27,533,664. The counters measure two allocator entry points. Peak process RSS varied from −32 to +32 KiB relative to W7. [W8 allocations](profile.json) · [W7 allocations](../w7/profile.json) · [W7 bounds and gates](../w7/README.md)

## Remaining stages and next experiment

| CPU stage ranked by W8 class-balanced share | W7 | W8 |
|---|---:|---:|
| Inverse transforms | 20.7% | 21.9% |
| Symbol lookup | 19.7% | 21.5% |
| Other pixel loop | 19.8% | 15.6% |
| Other prefix setup | 10.9% | 11.1% |
| Copy and cache insert | 8.6% | 9.5% |
| Color cache | 6.6% | 6.2% |
| Prefix histogram | 5.5% | 5.1% |
| Prefix ordering | 4.0% | 4.7% |
| Other | 2.9% | 3.0% |
| Lookup table setup | 1.4% | 1.5% |

The same attribution script read the W7 and W8 stacks. Photo now spends 44.3% in symbol lookup, large 37.4% and noise 49.2%. Inverse transforms lead on sprite (49.0%), palette class (37.5%) and narrow (27.5%). Other prefix setup leads on icon (36.7%), and copy/cache insertion leads on texture (34.9%). [W8 per-class and per-image profiles](stages-w8.json) · [W7 profiles](../w7/stages-w7.json) · [W8 stacks](stacks)

**Next, replace packed palette-index extraction with shifts and a hoisted mask.** Tiled remains the slowest relative to native at 23.29×. Of its 1,011 W8 samples, 615 (60.8%) descend from the palette expansion loop and 579 (57.3%) from a power operation within it. Eliminating the entire loop is an optimistic ceiling of **2.553× tiled speedup**. With its 1/16 log weight (one of two palette-class images in eight classes) and every other input fixed, the maximum mixed speedup is **1.0603×**, or **5.69% less mixed time**. The real transform must still read packed pixels, check bounds, look up colors and write the complete image. [W8 sample counts and ceiling](attribution-w8.json) · [W7 sample counts](attribution-w7.json) · [Calculation](attribution.py)

The isolated W6 palette experiment measured 0.5064× tiled and 0.9588× mixed time (upper mixed bound 0.9649×). From W8, test for **at least 35% lower tiled time and 2% lower mixed time**. Prove the shifted and masked result equals the reference palette index for every byte, offset and supported bits-per-pixel value. Preserve the source bounds check, destination extent, exact failures and public refinement. Compare large and icon too, since their isolated W6 times rose 0.9% and 1.5%. [Independent candidate, proof, runner hashes and raw measurements](../component-trials/w6-components.tar.gz)

## Checks and reproduction

Lean LSP checked the coordinate proof, both selector modules, and the new tests. The full project check passed **151 unit checks**, all **14 locked reference hashes**, the policy audit on **32 release modules** and **85 named axiom reports**. The tests compare both selectors for precision zero, width zero, non-power-of-two widths, width 2⁸⁰, precision 2⁸⁰, missing tiles and out-of-range IDs. Both loops now execute the row-crossing overlapping-copy example and verify the output vector, cursor and exact invalid-group failure. All **28 manifest records** passed, comprising 17 exact PAMs and 11 refusal tags/exits. Pinned libwebp 1.3.2 matched **1,000/1,000** seeded independent conformance cases. [Checks](proofs.log) · [Tests](../../../Tests/Unit.lean) · [Manifest records](validation.json) · [Strict conformance](conformance-1000.log)

Preserve the W7 public executable before rebuilding. Run the following from the repository root on the clean W8 implementation.

```sh
./scripts/check.sh
./scripts/fetch-reference-tools.sh
python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1
python3 -I bench/run.py quick
```

With the evidence scripts available and both runner hashes verified, these commands recreate the supplemental measurements on reserved CPU 7 in fresh output directories. The primary driver uses seed 20261124 and the repeat uses 20261128. The paired driver templates are recorded with W4 and W5. W8's generator reproduces each timed script byte for byte.

```sh
python3 -I bench/evidence/w8/prepare-drivers.py
python3 -I build/w8-compare.py build/probes/w7-runner tools/bench-build/runner build/w8-repeat
python3 -I build/w8-targets.py build/probes/w7-runner tools/bench-build/runner build/w8-repeat/targets.json
python3 -I build/w8-recheck.py build/probes/w7-runner tools/bench-build/runner build/w8-repeat-suite
python3 -I bench/evidence/w8/codegen.py
python3 -I bench/evidence/w7/stages.py bench/evidence/w8
python3 -I bench/evidence/w8/attribution.py bench/evidence/w8
```

Resolve the evidence commit with `git log -1 --format=%H --diff-filter=A -- bench/evidence/w8/README.md`. [Build log](build.log) · [Pinned reference tools](conformance-build.log)
