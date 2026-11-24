# W3 color-cache hashing

**Recommend integrating `f98cafb` and keeping the PR in draft.** Compared with W2, dev-palette median batched decode time fell **76.7%** (687.6 → 160.4 µs) and dev-large fell **38.3%** (82.27 → 50.72 ms). The targets were 25% and 15%. The class-balanced public/libwebp ratio improved **17.1%**, from **13.408× to 11.120×**, with a one-sided 95% upper bound of **11.139×**. Public/frozen was **0.3952×** (upper 0.3974×). A direct 24-round comparison found smaller losses on two cache-absent inputs, **2.2% on noise and 2.6% on texture**.

The clean source was `f98cafb53c55814a3d3ff787981d593a9c3ad95b`, based on W3's initial implementation `2effbd451471a72f370117fd54e0499c2b0d3ab1` and W2 acceptance at `c5b96bb`. The prior measured implementation was `a95f43c`. Both quick sessions used manifest v1, SHA-256 `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219`, Lean 4.36.0, host `lean`, core 7, and libwebp v1.6.0. [W2 evidence](../w2/README.md) · [Final W3 build and host](run.json)

## Timings and memory

The W2 and W3 batch medians are from separate quick sessions. W3/frozen and W3/native are paired ratios within the W3 session. Times are in microseconds. The 162 retained batches each lasted at least 100.1 ms. Single-decode latency summaries use 31 separately timed calls per engine and input.

| Input | W2 batch | W3 batch | W3 single median / p95 | W3/frozen | W3/native | W3 MPix/s | W2 / W3 peak KiB |
|---|---:|---:|---:|---:|---:|---:|---:|
| dev-icon | 41.3 | 33.9 | 37.3 / 46.3 | 0.245 | 5.41 | 7.56 | 5200 / 5280 |
| dev-large | 82268.7 | 50721.5 | 50201.5 / 50961.2 | 0.352 | 21.94 | 20.67 | 13888 / 13968 |
| dev-narrow | 99.1 | 98.7 | 98.8 / 110.8 | 0.214 | 4.75 | 15.59 | 5136 / 5200 |
| dev-noise | 1896.4 | 1932.1 | 1974.7 / 2011.3 | 0.956 | 26.85 | 3.31 | 5232 / 5328 |
| dev-palette | 687.6 | 160.4 | 161.0 / 177.2 | 0.205 | 7.37 | 114.89 | 5360 / 5456 |
| dev-photo | 8246.9 | 8322.6 | 8246.7 / 8389.8 | 0.742 | 17.94 | 4.43 | 5680 / 5776 |
| dev-sprite | 121.8 | 120.3 | 127.7 / 148.5 | 0.214 | 8.09 | 76.62 | 5232 / 5328 |
| dev-texture | 122.2 | 122.7 | 134.2 / 152.1 | 0.553 | 7.46 | 166.95 | 5376 / 5424 |
| dev-tiled | 38493.8 | 29849.1 | 29763.6 / 31056.7 | 0.722 | 27.60 | 8.78 | 9520 / 9616 |

The final native ratios were 5.41× icon, 14.26× palette, 8.09× sprite, 17.94× photo, 26.85× noise, 7.46× texture, 4.75× narrow and 21.94× large. All nine development images remain slower than libwebp, with dev-tiled highest at 27.60×. Allocation calls and requested bytes at the two instrumented Lean allocator entry points matched W2 exactly on each image. Those counters exclude GMP's internal allocation work. Process RSS rose by 48–96 KiB depending on the fixture and peaked at 13,968 KiB on large. [Scores](score.json) · [Paired batches](paired.jsonl) · [Individual observations](single_ns.json) · [Profiles and allocations](profile.json)

## The cache-absent path

The initial source `2effbd4` routed every stream through a specialization of the original pixel loop with the new insertion operation. Its clean quick run reached **10.960×** native (upper 10.990×) and **0.3959×** frozen. Target medians were **149.6 µs on palette** and **49.49 ms on large**. We tested the five small regressions previously seen in the independent W0 hash trial by directly pairing the W2 and W3 public executables. Coverage records show that all five inputs declare no cache. [Initial W3 quick run with stacks](initial-quick.tar.gz) · [Frozen coverage](../../coverage.json) · [W0 hash trial](../component-trials/w0-prototypes.tar.gz)

Narrow and sprite were slower in the first direct comparison. The second source `f98cafb` routes absent caches to the existing W2 executable pixel loop. Both quick runs met the target and mixed-suite criteria. The supplemental comparisons below rotate W2 and W3 order within each image across 24 paired rounds on core 7. Entries give the geometric mean W3/W2 time ratio and 5th–95th bootstrap percentiles from 10,000 paired-round resamples for that image.

| Input | Initial W3/W2 | Final W3/W2 |
|---|---:|---:|
| dev-narrow | 1.0075 (1.0025–1.0123) | 0.9945 (0.9833–1.0066) |
| dev-noise | 1.0025 (0.9979–1.0070) | 1.0221 (1.0078–1.0351) |
| dev-photo | 1.0004 (0.9953–1.0056) | 1.0019 (0.9903–1.0139) |
| dev-sprite | 1.0144 (1.0080–1.0211) | 1.0102 (0.9945–1.0259) |
| dev-texture | 0.9468 (0.9364–0.9573) | 1.0255 (1.0099–1.0416) |

The final narrow, sprite and photo intervals include 1.0. Noise and texture shifted from parity or faster in the initial comparison to slower in the second. Generated C confirms that final W3 invokes the original pixel-loop symbol on both files, so the extra inner-loop hash work cannot explain the difference. The measured whole-executable cost is reported here. These sessions do not isolate its cause. Recheck these two inputs on the integrated build. [Initial direct samples and conformance](initial-comparison.tar.gz) · [Final direct samples](comparison/paired.jsonl) · [Final ratios](comparison/ratios.json)

## Before and after profiles

Direct calls to `lean_nat_pow` or `lean_nat_div` under the cache hash accounted for 754/1,000 W2 samples on palette and 426/1,061 on large. W3 had zero such samples on either input (981 and 1,012 total), and zero across the suite. The class-balanced share fell from **13.0% to zero**. All color-cache work fell from **16.6% to 4.9%** of class-balanced samples. Stage shares weight the images within a class equally, then weight the eight classes equally.

| Sampled stage | W2 | W3 |
|---|---:|---:|
| symbol lookup | 22.5% | 25.0% |
| inverse transforms | 18.2% | 20.7% |
| prefix ordering | 17.2% | 18.9% |
| other pixel loop | 9.8% | 11.9% |
| copy and cache insert | 5.9% | 7.2% |
| other prefix setup | 5.2% | 6.3% |
| color cache | 16.6% | 4.9% |
| prefix histogram | 2.8% | 3.0% |
| other | 1.7% | 2.1% |

The original call stacks and per-image stage counts are available for reattribution. [W2 stacks](../w2/stacks) · [W3 stacks](stacks) · [Per-image, per-class and aggregate shares](class-profile.json)

## Correctness and resource bound

`Fast.ColorCache.hashKey_eq_ref` proves the same key for all ARGB words and all natural bit widths. Both definitions first multiply in `UInt32`, then convert the wrapped result to `Nat`. The theorem `Nat.shiftRight_eq_div_pow` establishes the final step. In particular, zero bits always selects zero, and widths greater than 32 use the full wrapped product. The public parser accepts 1–11 cache bits when a cache is present.

`Fast.ColorCache.insert_eq_ref` proves equality of the entire cache after every insertion, including an absent cache and replacement of an occupied slot. `Fast.Pixels.decodePixels_eq_ref` quantifies over every selector, cursor, pixel prefix, cache and start position. It preserves either the exact error or the output vector and final reader. The positive-size specialization uses the original group selector, symbol decoder and LZ77 copy. It inserts each completed run in increasing pixel order, so the most recently copied colliding pixel occupies each slot. `Fast.decodeSubImage_eq_ref` and `Fast.decodeTopImage_eq_ref` apply the loop theorem on both executable stream paths, and `LeanWebP.decode_eq_ref` establishes the public result. All 14 frozen graph hashes passed. [Cache and loop refinement](../../../LeanWebP/Decoder/Fast/Pixels.lean) · [Stream integration](../../../LeanWebP/Decoder/Fast/Stream.lean) · [Audit list](../../../scripts/axioms.lean)

The change adds **zero cache slots, lookup tables, or pixel buffers**. The existing direct-mapped cache still contains at most 2,048 slots on the public path. Hashing needs a constant number of scalar temporaries. On this 64-bit host the wrapped product fits in an immediate Lean Nat. Generated C uses `lean_uint32_mul` followed by `lean_nat_shiftr`. The public positive-size pixel and run loops call the specialized insertion directly. A stream with zero slots enters the W2 pixel loop once at stream entry.

## Validation

All 119 unit checks passed, including independently calculated keys across bit widths, an absent cache, and an overlapping copy of four pixels at distance two followed by a read of the colliding cache slot. That last case distinguishes forward and reverse insertion and verifies the unchanged reader position. The source audit covered 27 release modules and all 61 named axiom reports passed. The pinned libwebp 1.3.2 comparison matched **1000/1000** generated files on both revisions. The quick run also matched all 17 successful manifest PAMs byte for byte, including real and asymmetric-alpha images, and all 11 expected refusal tags and exit codes. [Checks](proofs.log) · [External conformance](conformance-1000.log) · [Manifest validation](validation.json)

Run these commands at the measured implementation for the main result.

```sh
./scripts/check.sh
./scripts/fetch-reference-tools.sh
python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1
python3 -I bench/run.py quick
```

For the supplemental paired comparison, retain the W2 and W3 runner binaries after their normal builds. From the repo root run `python3 -I bench/evidence/w3/compare.py <W2-runner> <W3-runner> <new-output-dir>`. The saved hashes identify the exact binary pair. W2's binary matches the accepted W2 integration run. [Comparison driver](compare.py) · [Binary provenance](comparison/run.json) · [W2 integration run](../w2-integration/quick.tar.gz)

## Next ranked experiment

Test a bounded eight-bit first-level prefix lookup on the W3 pixel path. Symbol lookup is the largest remaining stage at **25.0%** class-balanced and **85.6%** on dev-noise, which uses a single group. Inverse transforms are second at 20.7%, followed by prefix ordering at 18.9%. Use a table once per eligible sufficiently large single-group stream. Keep multi-group preparation gated, preserve the zero-bit singleton, and fall back from the original reader position when the lookahead is short or the table misses. Five 512-byte table payloads cap retained payload at 2,560 bytes per eligible stream.

From `f98cafb`, test at least **50% lower dev-noise latency** and a lower mixed ratio, with preparation inside the timer. Prove that each table-assisted read equals the original symbol, next reader, or exact error, then compose that result with W3 cache insertion and the public decoder theorem. For images where the lookup stays disabled, retain the existing pixel path and compare the small timing differences in paired runs.
