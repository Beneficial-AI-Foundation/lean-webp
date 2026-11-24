# W10 bounded cached multi-group lookup

**Recommend accepting `2b49d0d`, with a recorded texture regression.** Against W9, primary paired time fell **28.1% on large, 28.9% on tiled and 5.45% across classes**. A second comparison measured **27.2%, 29.4% and 5.47%**. Both cleared the 12%, 10% and 2% targets. Texture bypassed the new tables yet took 3.7% and 4.1% longer in the two sessions. [Primary pairs](comparison/ratios.json) · [Independent repeat](recheck/ratios.json) · [Target latencies](comparison/targets.json)

| Identity | Value |
|---|---|
| Accepted integration base | `a36389400f23a02b37465965ba5ea7d220166676` |
| W9 measured decoder | `350b44648cbcd4c85ff99934428b6ec7cbc84655` |
| W10 clean decoder | `2b49d0d936fe505b034b8786045d9ea5678e0086` |
| Saved W9 public runner SHA-256 | `51502c61deba5c5ea1c532361d81261fea3844ad02de7bf7f890cc61da118f47` |
| Measured W10 public runner SHA-256 | `5e99cb51467ff315870aaa3f43f612d93af437680511bbbc7ad13e06766b2873` |
| Manifest SHA-256 | `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219` |
| Release host | AArch64, CPU 7, Lean 4.36.0, timed libwebp 1.6.0 |
| Start / explicit release | 2026-11-24 **03:20:51 / 03:23:17 UTC**, including the separate instrumentation run |

## Timing and regressions

The clean six-round official quick measured **5.1575× native** (one-sided 95% upper bound 5.1724×), compared with 5.5288× on the W9 quick. W10 took **0.1887× frozen decoder time** (upper 0.1894×). All nine development inputs still exceed native latency. The direct W10/W9 mixed ratios were **0.9455** (0.9419–0.9505) and **0.9453** (0.9427–0.9482). The equal-weight palette class containing tiled and unpacked palette took 0.8422× and 0.8383×. [Official score, throughput and p95](score.json) · [W9 official score](../w9/score.json) · [Official raw batches](paired.jsonl)

The two W9/W10 runs randomly shuffled fixture order within each round and counterbalanced executable order per fixture. The primary used 24 rounds and seed 20261124. The repeat used 16 rounds, seed 20261130 and reverse process startup order. Intervals below are 5th–95th percentiles of 10,000 whole-round bootstrap resamples. All 162 official, 432 primary and 288 repeat batches exceeded 100 ms. The individual-call test used 63 alternating pairs per target, with input order shuffled by round. [Primary raw pairs](comparison/paired.jsonl) · [Repeat raw pairs](recheck/paired.jsonl) · [Individual raw pairs](comparison/targets.json) · [Official singles](single_ns.json)

| Image | W9 / W10 official batch median µs | W10/W9 primary (bounds) | Repeat (bounds) | W10/native | W10 peak KiB (change) |
|---|---:|---:|---:|---:|---:|
| dev-icon | 19.34 / 18.16 | 1.0216 (1.0077–1.0447) | 1.0036 (0.9986–1.0105) | 3.05× | 5,264 (-96) |
| dev-large | 28,709.20 / 20,005.66 | 0.7190 (0.7153–0.7223) | 0.7280 (0.7243–0.7314) | 8.94× | 13,984 (-96) |
| dev-narrow | 36.50 / 35.51 | 0.9885 (0.9832–0.9933) | 1.0015 (0.9930–1.0073) | 1.76× | 5,200 (-112) |
| dev-noise | 413.92 / 403.83 | 1.0015 (0.9994–1.0040) | 1.0025 (1.0008–1.0043) | 5.92× | 5,312 (-112) |
| dev-palette | 140.89 / 136.63 | 0.9983 (0.9932–1.0032) | 0.9946 (0.9857–1.0044) | 5.84× | 5,440 (-96) |
| dev-photo | 3,685.29 / 3,532.83 | 0.9924 (0.9905–0.9944) | 0.9980 (0.9929–1.0047) | 7.69× | 5,744 (-112) |
| dev-sprite | 88.00 / 90.04 | 1.0137 (1.0091–1.0184) | 0.9976 (0.9889–1.0068) | 6.27× | 5,296 (-112) |
| dev-texture | 101.25 / 98.87 | 1.0368 (1.0211–1.0573) | 1.0412 (1.0311–1.0517) | 5.64× | 5,440 (-80) |
| dev-tiled | 11,009.23 / 7,497.53 | 0.7106 (0.7082–0.7128) | 0.7065 (0.7051–0.7080) | 7.14× | 9,616 (-80) |

| Individual decode, 63 pairs | W9 median / p95 µs | W10 median / p95 µs | Median change |
|---|---:|---:|---:|
| dev-large | 27,984.583 / 28,720.916 | 20,263.416 / 21,047.792 | -27.59% |
| dev-tiled | 10,875.958 / 11,285.875 | 7,530.667 / 7,713.042 | -30.76% |
| dev-sprite | 97.334 / 112.125 | 96.584 / 108.083 | -0.77% |
| dev-photo | 3,632.500 / 3,745.917 | 3,617.583 / 3,751.958 | -0.41% |
| dev-texture | 112.292 / 129.500 | 118.583 / 138.125 | +5.60% |

Sprite's 1.4% primary slowdown reversed in the repeat. Photo retained W7's cache-absent multi-group loop and showed small improvements in both sessions. Icon's primary 2.2% slowdown reduced to 0.4% with a repeat interval spanning parity. Noise was about 0.2% slower in both. Texture's **3.7% and 4.1%** paired regressions persisted in both engine orders. Its ratios for W10-first and W9-first were 1.0460/1.0277 in the primary and 1.0343/1.0482 in the repeat. Individual texture latency rose **5.6%**, with p95 increasing from 129.5 to 138.1 µs. The two separate official quick sessions put W10 texture 2.4% faster; the adjacent pairs and individual-call comparison are the stronger evidence for the regression. Texture traverses the original cache-absent pixel loop, with exactly the same allocations. Its 7,760-byte pixel-loop symbol moved from 0xfea4c to 0xfec6c and executable text grew by 4,648 bytes. The measurements do not identify a causal instruction change. Track texture in the next candidate. [Release route inventory](../../coverage.json) · [W10 allocations and stacks](profile.json)

## Eligible streams, setup cost and memory

The separately linked trace counted seven full public decodes each for large and tiled, and one for each bypass control. Both targets admitted **all canonical channels**. The local green-only fallback was also exercised by a focused unit test. Icon and unpacked palette both exited on the single-group guard before any weight scan. The remaining five fixtures had absent caches and never entered cached preparation. The table below counts one complete target decode, and the setup timings are medians over seven traced decodes. No trace calls are linked into the timed release binary. [Raw group counts and setup samples](hits-setup.json) · [Generated-C instrumentation](instrument.py) · [Counters](stats.c)

| Per decode | Large | Tiled |
|---|---:|---:|
| Selected groups | 11 | 35 |
| Canonical tables / retained bytes | 32 / 16,384 | 52 / 26,624 |
| Weighted scan / group setup, µs | 0.167 / 248.083 | 0.167 / 372.458 |
| Starting symbols selected | 263,524 | 132,846 |
| Table hits | 270,540 | 133,440 |
| Unresolved keys / short logical windows | 1,314 / 1 | 178 / 0 |
| Singleton reads / unprepared canonical reads | 4,758 / 0 | 107,372 / 0 |
| Hit rate among attempted table lookups | 99.52% | 99.87% |
| Allocation calls W9 → W10 | 2,653,081 → 1,175,988 | 1,429,977 → 832,166 |
| Requested bytes W9 → W10 | 50,951,352 → 21,607,480 | 27,533,664 → 15,899,720 |

Setup was about 1.2% of individual large latency and 4.9% of tiled latency. Timing hooks add overhead to that diagnostic. Per-decode calls to the two wrapped allocator entry points fell 55.7% on large and 41.8% on tiled, with requested bytes down 57.6% and 42.3%. All seven other fixtures had identical allocation counts and byte totals. W10 peak process RSS was 80–112 KiB lower across fixtures, including those that bypassed table setup. The retained-payload limit is proved independently of process RSS. [W9 allocation counts](../w9/profile.json) · [W10 allocation counts](profile.json) · [Peak RSS](score.json)

The diagnostic executable SHA-256 was `5734fb9d57a56138c716353fceb015ba9ec04f7a3b7cdc75a95da0ef9b397723`. The separate allocator link was `fdf0890d09cef224ec7ab738c1b91d2aaef425d3b3658515f15065cee6048dec`. In the trace JSON, event indices 1–6 are table builds, hits, unresolved keys, short windows, singleton calls and unprepared canonical calls. Bypass indices 0–6 are fewer than two groups, too many groups, insufficient pixels, zero tables, too many tables, insufficient bits and untiled precision. The per-group event counts are cumulative across the recorded decodes. [Release build and toolchain fingerprints](run.json) · [Runner pair fingerprints](comparison/run.json)

## Implementation and proof

After reading all top-image prefix codes, `Fast.decodeTopPixels` sends an absent cache through the existing W7 dispatcher. That dispatcher retains W4's single-group fast path. A present cache can use the new tables only if the entropy selector is tiled, it contains 2–80 already parsed group records, and the image has at least 2,048 pixels per group. Cached single-group images bypass the table prepass. Sub-images continue through `Fast.Pixels.decodePixels`. The public pixel-size check precedes the allocating body. [Top-image dispatch](../../../LeanWebP/Decoder/Fast/Stream.lean) · [Eligibility and preparation](../../../LeanWebP/Decoder/Fast/CachedLookup.lean)

The prepass counts canonical channels. A singleton needs zero table bytes. The decoder tries all channels, then green alone if the first count exceeds 80. A plan must have 1–80 tables and at least 2,048 **logical remaining bits** per table before the call to prepare. Any failed gate returns to W9’s fallback. Unresolved keys, unprepared channels and short windows decode at the original symbol cursor. The W8 shift-based selector checks the entropy and group arrays at each symbol start, including the first symbol after a copy spanning rows or tiles. [Shared multi-group loop](../../../LeanWebP/Decoder/Fast/MultiLookup.lean) · [Table decoder](../../../LeanWebP/Decoder/Lookup8.lean)

- `Fast.MultiLookup.selectWith_eq_codesFor` gives equality of checked group selection for every position and preparation policy. `Fast.MultiLookup.loop_eq_ref` proves equality of the entire result, including errors, pixel vector and reader, for any initial cache. Each recursive call receives the same subsequent cache: literal and cache-hit writes use `Fast.ColorCache.insert_eq_ref`, while `Fast.Pixels.insertRun_eq_ref` proves full cache equality for a forward update from the completed copy. This preserves the last write to a colliding slot after an overlapping copy.
- `Fast.CachedLookup.decode_eq_ref` covers admission and both fallback branches. `Fast.decodeTopPixels_eq_ref` and `Fast.decodeTopImage_eq_ref` lift the simulation through the public `LeanWebP.decode_eq_ref` for arbitrary input and configuration. [Stream](../../../LeanWebP/Decoder/Fast/Stream.lean) · [Release theorem](../../../LeanWebP/Decoder/Decode.lean)
- `Fast.CachedLookup.payload_eq` sums W7's actual `LookupPixels.Tables.payloadBytes` over the prepared array and proves it equals 512 times the prepass count. `admitted_payload_le` applies this to the executable `choosePlan`, establishing **40,960 bytes** for either mode. Metadata is separately bounded by 80 group slots, 80 prepared group records, five optional channel slots per group and at most 80 present tables. Each group shares its parsed codes, and the selector shares the parsed entropy array. At most 400 channel tags are inspected in the all-channel count and another 80 for a green-only count. One table is built at a time, using 256 words and 512 byte-valued intermediate elements, at most **6,144 bytes of temporary element storage** on this 64-bit host. Object headers, allocator rounding and ordinary decoder storage are additional. The absent-cache W7 cap remains 16 groups and 40,960 table bytes. [Payload proof](../../../LeanWebP/Decoder/Fast/CachedLookup.lean) · [Byte-array construction](../../../LeanWebP/Decoder/Lookup8.lean)

Lean LSP checked the cached component, generalized selector/loop, public stream and tests. The project check passed 173 unit checks, the 14 frozen graph hashes, the release policy scan over 34 modules and 96 named axiom reports. The 13 new checks cover the inclusive 80-group, 80-table, pixel and remaining-bit thresholds, the one-group and untiled bypass, green-only admission of 17 tables instead of 85, unaligned nine-bit fallback, singleton and cache-hit cursors, overlapping copies with deliberate cache collisions, missing group errors and public truncation/size refusal on both targets. The unchanged manifest verified 17 exact PAMs and all 11 refusal records, and the pinned libwebp 1.3.2 seeded comparison matched 1,000/1,000. [Unit tests](../../../Tests/Unit.lean) · [Audit declarations](../../../scripts/axioms.lean) · [Checks](proofs.log) · [Manifest records](validation.json) · [Conformance](conformance-1000.log)

## Remaining opportunities

W10 class-balanced samples put inverse transforms at 20.47%, other pixel-loop operations at 18.87%, symbol lookup at 18.02%, other prefix setup at 10.42% and copy/cache insertion at 9.86%. W9 respectively measured 19.01%, 16.68%, 23.44%, 10.21% and 9.37%. The prepared loop appeared only on large, tiled and photo. W9's top-level cached fallback symbol work accounted for 380/984 large and 518/973 tiled samples. W10 recorded 10/1,011 and 39/997 under original symbol decoding inside the prepared loop. These include unprepared singleton decodes. [W9 baseline](../w9/attribution-w9.json) · [W10 counts, class shares and ceilings](attribution-w10.json)

**Next experiment — P20, reuse a bounded word reservoir across prepared multi-group tokens and borrow the selected group.** It targets the shared W7/W10 loop. The inclusive loop occupies 513/1,011 large, 733/997 tiled and 652/1,000 photo samples. Eliminating it entirely with all other work fixed gives ceilings of 2.030× large, 3.777× tiled, 2.874× photo and **1.3546× mixed**. Much of that cost must remain. The narrower lookup-and-selection subset gives a **1.0780× mixed** ceiling by itself. Ceilings use each workload's within-class log mean before averaging the eight classes. On the P17 projection, P20 reduced photo time 30.5%, large 26.1%, tiled 37.7% and mixed 9.7%, while bypassed texture was 9.4% slower. Test at least 20% lower photo, 15% lower large and tiled, and 4% lower mixed time on W10. Check original-cursor fallback, cache ordering and unchanged payload bounds, and repeat texture. As an independent smaller change, P9 direct construction of simple prefix headers has a 1.0738× mixed ceiling, with 322/1,033 narrow samples under simple header parsing. [P20 trial and source](../component-trials/p20-reservoir.tar.gz) · [P9 trial](../component-trials/p9-simple.tar.gz)

## Reproduction

Preserve the W9 runner at `build/probes/w9-runner` before rebuilding and verify its digest. On the clean W10 source, run the following on the reserved release host. Use the supplemental scripts from this evidence commit and fresh comparison directories. The last instrumented executable is a separate link of modified compiler-output copies. The release binary and the release allocation-counter link are built by the official quick.

```sh
./scripts/check.sh
./scripts/fetch-reference-tools.sh
python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1
python3 -I bench/run.py quick
python3 -I bench/evidence/w10/prepare-drivers.py
python3 -I build/w10-compare.py build/probes/w9-runner tools/bench-build/runner build/w10-comparison
python3 -I build/w10-targets.py build/probes/w9-runner tools/bench-build/runner build/w10-comparison/targets.json
python3 -I build/w10-recheck.py build/probes/w9-runner tools/bench-build/runner build/w10-recheck
python3 -I bench/evidence/w10/instrument.py
python3 -I bench/evidence/w10/attribution.py bench/evidence/w10
```

Find the evidence commit with `git log -1 --format=%H --diff-filter=A -- bench/evidence/w10/README.md`. [Build](build.log) · [Pinned conformance tools](conformance-build.log)
