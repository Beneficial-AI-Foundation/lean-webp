# W7 bounded multi-group prefix lookup

**Recommend integrating `8749b02`.** The five-group photo decoded in **4.721 ms** at the median, down from **7.628 ms** for W6 in 63 alternating pairs. The **38.1% reduction** exceeded the 25% target. Direct batched photo time fell **38.3%** and class-balanced mixed time fell **5.2%**. The official public/libwebp mixed ratio improved **5.4%**, from **6.761× to 6.396×** (W7 one-sided 95% upper bound **6.432×**). Tiled was **0.9–1.4% slower** in both paired sessions. A 4.9% texture slowdown in the first session did not reproduce. [Official score](score.json) · [W6 score](../w6/score.json) · [Direct ratios](comparison/ratios.json) · [Eight-image repeat](recheck/ratios.json)

| Identity | Revision or setting |
|---|---|
| Accepted W6 integration base | `089c6c6eeefd5e0ab922149741c2e8fb53060692` |
| W6 measured decoder | `505f604506527bb1e15b237a411f4848cbbe1033` |
| W7 clean source | `8749b02d60770cc4da38bec5ddcd23627cd7b505` |
| Manifest v1 SHA-256 | `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219` |
| Host and tools | `lean`, AArch64, CPU 7, Lean 4.36.0, timing libwebp 1.6.0, conformance libwebp 1.3.2 |

The W6 public runner was copied before rebuilding. Its hash matches the W6 quick binary. W7's clean quick and both direct comparison sessions used the same candidate binary. The P8-on-W6 trial had estimated 0.6232× photo time and 0.9332× mixed time. [Build identity and manifest](run.json) · [Exact binary hashes](comparison/run.json) · [W6 component trials](../component-trials/w6-components.tar.gz)

## Timings and outliers

The quick columns give batch medians in microseconds from separate sessions. The direct ratio compares adjacent W7 and W6 public batches over 24 shuffled rounds, alternating runner order per image. Parentheses give 5th–95th percentiles from 10,000 complete-round bootstrap resamples. A second 24-round run on the other eight images reversed process startup order and changed the shuffle seed. Its column uses the same estimator. All 162 official, 432 direct and 384 repeat batches lasted at least 100 ms. [Quick batches](paired.jsonl) · [Direct batches](comparison/paired.jsonl) · [Repeat batches](recheck/paired.jsonl)

| Image | W6 quick µs | W7 quick µs | Direct W7/W6 (5th–95th) | Eight-image repeat (5th–95th) | W7/native | W7 peak KiB (Δ) |
|---|---:|---:|---:|---:|---:|---:|
| dev-icon | 18.5 | 19.0 | 1.0036 (0.9993–1.0075) | 1.0011 (0.9940–1.0079) | 3.11× | 5,456 (+96) |
| dev-large | 36,293.4 | 36,418.7 | 0.9980 (0.9955–1.0005) | 1.0037 (0.9977–1.0101) | 16.01× | 14,128 (+32) |
| dev-narrow | 35.9 | 36.8 | 1.0050 (1.0002–1.0100) | 1.0045 (0.9973–1.0123) | 1.83× | 5,360 (+64) |
| dev-noise | 414.8 | 414.4 | 1.0019 (0.9994–1.0042) | 1.0039 (0.9971–1.0108) | 6.02× | 5,472 (+48) |
| dev-palette | 138.2 | 148.7 | 1.0016 (0.9922–1.0109) | 1.0107 (1.0007–1.0211) | 6.40× | 5,600 (+64) |
| dev-photo | 7,471.2 | 4,688.7 | 0.6170 (0.6151–0.6187) | — | 10.38× | 5,936 (+96) |
| dev-sprite | 88.1 | 88.1 | 0.9958 (0.9905–1.0008) | 0.9777 (0.9686–0.9864) | 6.21× | 5,488 (+96) |
| dev-texture | 100.5 | 101.0 | 1.0486 (1.0336–1.0635) | 0.9927 (0.9752–1.0117) | 5.99× | 5,616 (+96) |
| dev-tiled | 29,367.6 | 29,235.9 | 1.0087 (1.0042–1.0126) | 1.0135 (1.0071–1.0199) | 27.27× | 9,744 (+64) |

The direct mixed ratio was **0.9482** (0.9463–0.9500). Official W7/frozen time was **0.2301×** (upper 0.2306×). The native ratios by class were 3.11× icon, 13.21× palette, 6.21× sprite, 10.38× photo, 6.02× noise, 5.99× texture, 1.83× narrow and 16.01× large. Every dev image still takes longer than libwebp. [Per-engine throughput, medians, p95s, RSS and scores](score.json) · [Official single-decode observations](single_ns.json)

| Paired individual latency | W6 median / p95 µs | W7 median / p95 µs | Median change |
|---|---:|---:|---:|
| dev-photo | 7,628.000 / 7,773.875 | 4,721.000 / 4,870.959 | −38.1% |
| dev-large | 37,551.792 / 38,536.125 | 37,037.333 / 38,223.459 | −1.4% |
| dev-narrow | 52.125 / 60.375 | 52.917 / 59.250 | +1.5% |
| dev-noise | 444.292 / 467.708 | 442.041 / 462.584 | −0.5% |

Both batch intervals for large and noise include parity. Narrow's batch estimate was about 0.5% slower twice, with only the primary interval excluding parity. Its single median was 0.792 µs slower and p95 was 1.125 µs faster. Palette's 7.6% separate-quick increase shrank to 0.2% and 1.1% in the two direct comparisons. Tiled was the only fixture with a slowdown whose interval excluded parity in both sessions. [All 504 individual measurements](comparison/targets.json) · [Repeat metadata](recheck/run.json)

Tracing confirmed that these eight fixtures bypass multi-group preparation. Allocation calls and requested bytes matched W6 exactly on each. The release binary calls the existing W4 entry on a failed gate, and its cached fallback still calls W3. Both the W4 loop and W3 dispatch symbol retained their instruction sizes, though they moved within a runner whose text grew 13,236 bytes. The observed small differences include dispatch and layout costs. Their individual contributions remain unresolved. Recheck tiled, narrow and texture on the integration build. [Trace](hits-setup.json) · [W7 profile and allocations](profile.json) · [W6 profile and allocations](../w6/profile.json)

## Selection, correctness and retained storage

After the top-level group parser succeeds, the new gate checks that the cache is absent, selector precision is positive, there are 2–16 groups, and the image and logical window have at least 2,048 pixels and 10,240 remaining bits per group. The counts are checked before allocating the prepared array or any table. Preparation maps over the already-bounded array and retains the entropy image. An entropy ID is used only for a checked lookup. Subimages keep their existing decoder. The W4 single-group loop keeps its constant group specialization. The additional loop reselects at each symbol start, so it can advance directly over an overlapping run and then select using the new row and tile. Combining these loops would put an optional group-selection operation into W4’s constant-group loop. Both loops share the five-channel table constructor, symbol decoder, run decoding and copying, and cache operations. [Prepared selector and loop](../../../LeanWebP/Decoder/Fast/MultiLookup.lean) · [Stream entry](../../../LeanWebP/Decoder/Fast/Stream.lean)

- `Fast.MultiLookup.select_eq_codesFor` proves that projecting the original codes from a prepared selection gives the exact frozen result for all widths and positions, including missing entropy tiles or invalid IDs.
- `Fast.MultiLookup.loop_eq_ref` proves equality of the complete pixel vector and reader, or the exact error, for every residual pixel state under the selector hypothesis. The next selection is at the new position after a literal or a whole run. Symbol matching uses `Lookup8.decode_eq_decodeSymbol`, including short-window and unresolved-key fallback at the original cursor and zero-bit singletons.
- `Fast.MultiLookup.decode_eq_ref` discharges the selector hypothesis on the eligible branch and uses the W4 equality on the other branch. `Fast.decodeTopImage_eq_ref` and `LeanWebP.decode_eq_ref` connect this dispatch to the public executable. [Local proofs](../../../LeanWebP/Decoder/Fast/MultiLookup.lean) · [Window and table proofs](../../../LeanWebP/Decoder/Lookup8.lean) · [Public theorem](../../../LeanWebP/Decoder/Decode.lean)

`LookupPixels.Tables.payloadBytes` sums the actual packed byte-array lengths of a group's optional channel tables. `Tables.payloadBytes_le` proves this is at most 2,560 bytes. `Fast.MultiLookup.payloadBudget` proves the **sum of these actual payload lengths across every prepared group is at most 40,960 bytes**. Its induction bounds the sum by 2,560 times the array length, then applies the 16-group bound stored in the selector. The group bound also limits metadata to 16 records and their slots. During construction only one table at a time needs the 256-word and 512 byte-valued working arrays, at most 6,144 bytes of element storage on this host. Group descriptors, array headers, options and allocator rounding are additional to packed payload. The original entropy array and pixel buffer are shared. [Single-group payload definition and proof](../../../LeanWebP/Decoder/Fast/LookupPixels.lean) · [Aggregate payload proof](../../../LeanWebP/Decoder/Fast/MultiLookup.lean)

## Setup, hits and allocations

Only dev-photo enabled the W7 loop. Each photo decode built **19 tables in five groups**, retaining **9,728 payload bytes**. Total selector preparation took a median **145.917 µs** over 11 instrumented full decodes, roughly 3.1% of the official W7 photo latency. The median sum of the five individual group preparation times was 145.625 µs. Of 100,328 table attempts, **96,807 hit (96.49%)**, 3,519 keys fell back and two reads took the short-window path. Another 33,332 singleton reads used zero bits. The setup clock and counters used a separate executable linked from annotated copies of release C. Setup also ran inside each ordinary timed decode. [Trace samples and counts](hits-setup.json) · [Instrumentation](instrument.py) · [Counters](stats.c)

| Group | Starting symbols per decode | Hits | Unresolved keys | Short windows | Singleton reads |
|---|---:|---:|---:|---:|---:|
| 0 | 11,424 | 31,749 | 2,519 | 2 | 11,422 |
| 1 | 8,626 | 25,328 | 547 | 0 | 8,623 |
| 2 | 7,236 | 21,585 | 118 | 0 | 7,231 |
| 3 | 4,240 | 12,653 | 65 | 0 | 4,240 |
| 4 | 1,973 | 5,492 | 270 | 0 | 1,816 |

Photo allocation calls at the two instrumented Lean allocator entry points fell from 951,156 to 508,868 (**−46.5%**) and requested bytes fell from 18,716,464 to 9,988,208 (**−46.6%**). Noise still built the same three single-group tables, with 18,585 hits, 615 unresolved keys and 6,400 singleton reads per decode. Peak process RSS rose 32–96 KiB across fixtures, including those with zero tables, and reached 14,128 KiB on large. [W7 allocation counts](profile.json) · [W6 allocation counts](../w6/profile.json) · [Trace](hits-setup.json)

## Profile and next hypothesis

On photo the symbol-lookup share fell from **62.6% to 35.5%** of a shorter decode. Other pixel-loop work now takes 48.2% and table setup 3.0%. The stage attribution below recognizes the new multi-group setup and loop frames, and reproduces W6's published class profile from its raw stacks. Shares weight the eight classes equally. [W7 classes and per-image counts](stages-w7.json) · [W6 classes and per-image counts](../w6/stages-w6.json) · [Folded stacks](stacks) · [Attribution](stages.py)

| Stage ranked by W7 CPU share | W6 | W7 |
|---|---:|---:|
| Inverse transforms | 19.8% | 20.7% |
| Other pixel loop | 17.9% | 19.8% |
| Symbol lookup | 22.6% | 19.7% |
| Other prefix setup | 10.6% | 10.9% |
| Copy and cache insert | 9.2% | 8.6% |
| Color cache | 6.5% | 6.6% |
| Prefix histogram | 5.2% | 5.5% |
| Prefix ordering | 4.7% | 4.0% |
| Other | 2.8% | 2.9% |
| Lookup table setup | 0.8% | 1.4% |

Across the other classes, inverse transforms lead on sprite (49.4%), palette class (34.0%) and narrow (27.3%). Symbol lookup leads on noise (47.6%) and large (32.8%). Other prefix setup leads on icon (35.7%) and copy/cache insertion leads on texture (29.0%). [Per-class ranking](stages-w7.json)

**Next, replace power-of-two divisions with shifts during tiled entropy-group selection.** This is independent of table preparation and applies to both the cached W3 loop and W7's prepared selector. On W7, top-level selector calls account for 236/1,045 samples on large, 228/1,005 on photo and 140/1,037 on tiled. Of these samples, 216, 199 and 121 respectively descend from Nat power or division. Eliminating the entire selector would give optimistic per-image ceilings of **1.292×, 1.293× and 1.156×**. Applied with the benchmark's class-balanced geometric weights, this gives **1.076× mixed speedup**, or **at most 7.06% less mixed time** under the fixed-other-work model. Shifts still require row/column calculation, tile indexing and the two checked lookups. [Selector counts and ceiling](selector-ceiling.json) · [Calculation](selector-ceiling.py)

The isolated W6 selector trial took 0.9396× mixed time (upper 0.9447×), 0.7895× large and 0.8774× photo. The isolated palette extraction alternative took 0.9588× mixed time, and the cached-table extension measured 0.9675× on the P8 control. From W7, test **at least 15% less time on large, 10% less on photo, and 3% less mixed time**. First prove that selecting a group via shifts yields exactly the same `Option` for every selector, width and position. Apply it at every symbol start, including after crossing copies, and preserve both cache modes and the current payload bound. [W6 selector and palette trials](../component-trials/w6-components.tar.gz) · [Cached-table extension](../component-trials/p14-cached.tar.gz)

## Validation and reproduction

Lean LSP checked the aggregate payload induction, loop refinement, stream link and tests. The complete project check passed **142 unit checks**, **14 reference graph hashes**, the source audit on **32 release modules** and **83 named axiom reports**. The new tests check exact pixels and remaining bits after a literal and an overlapping four-pixel run cross a row and a tile, followed by a zero-bit singleton in the new group. Missing and out-of-range IDs at that position produce the exact original refusal message. The full photo and the same backing bytes with a shorter declared chunk also match the frozen result. Boundary tests cover 2 and 16 groups, rejected cache and selector modes, and the inclusive scaled setup thresholds. All **28 manifest records** passed (17 exact PAMs and 11 refusals), and strict seeded conformance matched pinned libwebp on **1,000/1,000** generated cases. [Unit and proof log](proofs.log) · [Test cases](../../../Tests/Unit.lean) · [Axiom audit list](../../../scripts/axioms.lean) · [Manifest validation](validation.json) · [Strict conformance](conformance-1000.log)

Save the W6 runner before rebuilding. At the clean W7 source revision run the following from the repository root.

```sh
./scripts/check.sh
./scripts/fetch-reference-tools.sh
python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1
python3 -I bench/run.py quick
```

With the evidence scripts available and the two runner hashes verified, the following commands reproduce the supplemental protocols on reserved CPU 7. The trace instruments copies of generated C from the quick build and uses the same runner main and decoder archives.

```sh
python3 -I bench/evidence/w7/prepare-drivers.py
python3 -I build/w7-compare.py build/w7-comparator-w6 tools/bench-build/runner build/w7-repeat
python3 -I build/w7-targets.py build/w7-comparator-w6 tools/bench-build/runner build/w7-repeat/targets.json
python3 -I build/w7-recheck.py build/w7-comparator-w6 tools/bench-build/runner build/w7-repeat-eight
mkdir -p build/w7-trace
cp bench/evidence/w7/stats.c build/w7-trace/stats.c
cp bench/evidence/w7/instrument.py build/w7-instrument.py
python3 -I build/w7-instrument.py
python3 -I bench/evidence/w7/stages.py bench/evidence/w7
python3 -I bench/evidence/w7/selector-ceiling.py bench/evidence/w7
```

Resolve the evidence commit with `git log -1 --format=%H --diff-filter=A -- bench/evidence/w7/README.md`. [Official build](build.log) · [Reference tools](conformance-build.log)
