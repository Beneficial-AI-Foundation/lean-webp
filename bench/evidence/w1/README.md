# W1 single-pass prefix histogram

Accept W1 for integration. On the primary AArch64 host, median batched decode time fell **68.2% on icon** (131.3 → 41.8 µs) and **60.5% on narrow** (438.2 → 173.0 µs) compared with W0. The threshold was 15% on each. The class-balanced public/libwebp time ratio fell from **27.935× to 18.280×**, with a one-sided 95% upper bound of **18.367×**. Public/frozen was **0.6494×** (bootstrap 5th–95th percentiles 0.6466–0.6524). All nine development images remain slower than libwebp.

The clean measured implementation was `9b5b95142e87c47ff78f606efa788d1cd1b8fc39`, based on `69d13a6`. W0 performance data were measured at `41aa320` and recorded at `5a86b5e`. Both runs used manifest v1, SHA-256 `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219`, Lean 4.36.0, host `lean`, core 7, and libwebp v1.6.0. [W0 evidence](../w0/README.md) · [W1 run metadata](run.json)

## Timing and memory

Times are in microseconds. W0 and W1 batch medians come from separate sessions. W1/frozen and W1/native are paired time ratios within the W1 session. Single-decode median and p95 use 31 observations. The canonical score weights the two palette images equally within their class.

| Image | W0 batch | W1 batch | W1/frozen | W1/native | W1 median / p95 | W1 MPix/s | W0 / W1 peak KiB | W0 / W1 allocation calls |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| dev-icon | 131.3 | 41.8 | 0.303 | 6.60 | 49.8 / 61.2 | 6.13 | 5312 / 5200 | 1540 / 1524 |
| dev-palette | 779.6 | 709.9 | 0.891 | 33.40 | 870.3 / 912.0 | 25.97 | 5472 / 5344 | 6432 / 6414 |
| dev-sprite | 558.8 | 374.3 | 0.657 | 24.88 | 435.0 / 443.3 | 24.62 | 5328 / 5248 | 1317 / 1291 |
| dev-photo | 11062.4 | 10522.7 | 0.927 | 22.84 | 11282.4 / 12066.6 | 3.50 | 5776 / 5680 | 951276 / 951156 |
| dev-noise | 1966.6 | 1920.2 | 0.961 | 26.49 | 2028.6 / 2373.4 | 3.33 | 5360 / 5248 | 334682 / 334666 |
| dev-texture | 207.4 | 119.3 | 0.550 | 7.38 | 127.9 / 137.3 | 171.74 | 5472 / 5344 | 2769 / 2751 |
| dev-narrow | 438.2 | 173.0 | 0.368 | 8.13 | 188.1 / 237.0 | 8.90 | 5248 / 5120 | 930 / 894 |
| dev-large | 141949.2 | 143974.0 | 0.983 | 60.75 | 156719.6 / 169345.8 | 7.28 | 14064 / 13920 | 2653289 / 2653081 |
| dev-tiled | 41346.8 | 38475.4 | 0.901 | 35.53 | 39248.5 / 41541.0 | 6.81 | 9616 / 9520 | 1430427 / 1429977 |

The W1 class ratios against libwebp were 6.60× icon, 34.45× palette, 24.88× sprite, 22.84× photo, 26.49× noise, 7.38× texture, 8.13× narrow and 60.75× large. Large was 1.4% slower in absolute batch time across the W0 and W1 sessions, while its paired W1/frozen ratio was 0.9835. W0 attributed just 1.5% of large-image samples to its histogram. A second clean quick run gave 43.0 µs on icon, 176.5 µs on narrow, 18.464× against native and 0.6497× against frozen. Its large-image median was 148.6 ms, inside the range of the two W0 sessions (141.9–157.4 ms), with a paired ratio of 0.9798. [W1 repeat run](repeat-quick.tar.gz) · [W0 repeat run](../w0-integration/quick.tar.gz)

The primary six rounds yielded 162 retained batches, each at least 100.8 ms. Timings, throughput and RSS for all engines and inputs are recorded below. Allocation figures count calls visible at two linked Lean allocator entry points during one public decode. Process RSS includes the runtime and allocator. [Scores](score.json) · [Paired batches](paired.jsonl) · [Individual observations](single_ns.json) · [Allocations and sample counts](profile.json)

## Before and after profiles

Histogram samples fell from **72.0% to 5.5% on icon**, **65.2% to 4.8% on narrow**, and **30.3% to 1.9% across the mixed suite**. The W1 histogram loop appears in the public stacks on both target workloads. Shares weight images equally within classes and classes equally across the suite.

| Stage | W0 | W1 |
|---|---:|---:|
| inverse transforms | 23.6% | 33.6% |
| symbol lookup | 18.4% | 19.8% |
| color cache | 10.5% | 13.9% |
| prefix ordering | 5.2% | 12.4% |
| other pixel loop | 6.4% | 8.1% |
| copy and cache insert | 2.7% | 4.9% |
| other prefix setup | 1.9% | 4.2% |
| prefix histogram | 30.3% | 1.9% |
| other | 1.0% | 1.3% |

The profile used the same warmed public batches and 997 Hz sampling as W0. Each class and stage can be reconstructed from the raw counts and folded stacks. [Class and mixed shares](class-profile.json) · [W0 stacks](../w0/stacks) · [W1 stacks](stacks)

## Refinement and resource bound

`LeanWebP.Fast.PrefixCode.countsOfFrom_get` proves the loop invariant for every starting index, accumulator, input alphabet and valid slot. The resulting counter equals its initial value plus the reference count in the suffix. Slot zero is counted, slot 15 is counted, and any input length ≥16 contributes to no slot. `countsOf_get` specializes to a zero-initialized tally. `countsOf_eq_ref` proves equality of the entire vector to `LeanWebP.PrefixCode.countsOf`. `build_eq_ref` includes length validation before tallying, Kraft errors, empty and singleton handling and the original canonical symbol ordering. [Histogram and builder](../../../LeanWebP/Decoder/Fast/PrefixCode.lean)

`LeanWebP.Fast.CodeLengths.readPrefixCode_eq_ref` covers simple, code-length and normal code construction, including the reader returned on success. In `LeanWebP.Fast`, `readGroupCodes_eq_ref`, `decodeSubImage_eq_ref`, `readGroups_eq_ref`, `decodeTopImage_eq_ref`, `readTransformList_eq_ref`, `decodeStream_eq_ref` and `decodeBody_eq_ref` compose to `LeanWebP.decode_eq_ref` for every configuration and byte array. The compiled public decoder calls `Fast.decodeBody` after `Header.checkSize`. Compiled `decodeRef` calls the frozen `decodeBody`. The reference graph passed all 14 source hashes. [Prefix readers](../../../LeanWebP/Decoder/Fast/CodeLengths.lean) · [Stream readers](../../../LeanWebP/Decoder/Fast/Stream.lean) · [Public entry](../../../LeanWebP/Decoder/Decode.lean)

The tally uses a fixed vector of 16 Nat counters. On the public path the largest alphabet is 256 + 24 + 2¹¹ = 2,328 symbols, so each counter fits in an immediate Nat. Generated C for `countsOfFrom` uses borrowed array reads, an owned `lean_array_fset`, and a back-edge (`goto _start`). The initial all-zero array is shared across calls. Copy-on-write produces the private tally on its first increment and subsequent steps reuse it. A 16-slot array requests 152 bytes on this ABI (24-byte header and 16 eight-byte slots, before allocator rounding). Each in-flight tally needs at most one such result array beyond the shared template and constant loop state. Canonical groups retain the same count vectors as before.

## Validation and reproduction

Run these commands from the implementation commit.

```sh
./scripts/check.sh
python3 -I bench/run.py quick --out build/bench/w1-quick
./scripts/fetch-reference-tools.sh
python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1
```

The quick harness also runs the pinned tool preflight and release checks. All 25 release modules passed the source audit, all 55 named axiom reports passed the allowlist, and all 110 unit checks passed. Component regressions cover an empty alphabet and a mixture of repeated zero, 15, 16 and 2⁷⁰. The independent libwebp 1.3.2 comparison matched **1000/1000** generated files. For the manifest, all 17 successful inputs, including both photographs and both alpha sprites, matched the reference PAM byte for byte on all three engines. All 11 refusals had the expected CLI tag and exit status. [Release checks](proofs.log) · [Conformance](conformance-1000.log) · [Manifest checks](validation.json)

## Next experiment

From `9b5b951`, test changing only tile-coordinate calculations in the predictor and cross-color inverse loops from division by powers of two to right shifts. Generated C currently computes a power and divides for the row and column. W1 stacks place **719/1,039 sprite**, **439/1,046 narrow**, **449/1,058 large**, and **218/1,071 photo** samples under `lean_nat_pow` or `lean_nat_div` called directly by those loops. This accounts for **21.7%** of samples class-balanced. Eliminating that entire attributed cost would cap the mixed speedup at approximately **1.37×**, holding other costs fixed and applying the score's geometric aggregation to the per-image fractions.

Test a reduction of at least 15% on sprite and large and a lower mixed ratio. Prove the tile indices equal for every coordinate and bit width via `Nat.shiftRight_eq_div_pow`, lift equality through both loops and transform application, then re-establish `decode_eq_ref`. Retain the current implementation as the baseline for that experiment. Final qualification remains open.
