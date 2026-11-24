# W0 baseline

On the primary AArch64 host `lean`, public Lean took **27.935×** the time of optimized libwebp v1.6.0. The one-sided 95% upper bound was **28.036×**. Public/frozen Lean was **1.0014×**, with bootstrap 5th and 95th percentiles of **0.9971×** and **1.0052×**. All nine development images were slower than libwebp. The 1024×1024 mixed image had the largest ratio at **62.01×** and the highest peak RSS at **14,064 KiB** for both Lean paths and **11,360 KiB** for libwebp.

The measured clean source commit was `41aa32067d88953255e9f194eb575adf0b050fad`. Reproduce with `python3 -I bench/run.py quick`. The manifest SHA-256 was `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219`. Each of six paired rounds includes all three engines on every development input. The shortest of the 162 retained batches took 104.17 ms. The frozen and public benchmark bindings call separate compiled entry symbols which agree by the audited theorem `LeanWebP.decode_eq_ref`.

## Class and image results

The class ratios head/libwebp were **21.90× icon, 36.80× palette, 39.37× sprite, 23.68× photo, 30.09× noise, 12.02× texture, 22.01× narrow and 62.01× large**. The two palette images have equal weight within that class. Median and p95 below use the 31 single-decode observations. Throughput uses median batched per-decode time. Allocation calls were counted on a separate build.

| Input | Class | Head / native | Head / frozen | Head median / p95 (ms) | Head MPix/s | Head peak KiB | Largest sampled stage | Allocation calls |
|---|---|---:|---:|---:|---:|---:|---|---:|
| dev-icon | icon | 21.90 | 0.992 | 0.135 / 0.142 | 1.95 | 5,312 | prefix histogram 72.0% | 1,540 |
| dev-palette | palette | 34.93 | 0.998 | 0.778 / 0.825 | 23.64 | 5,472 | color cache 68.5% | 6,432 |
| dev-sprite | sprite | 39.37 | 0.989 | 0.550 / 0.589 | 16.49 | 5,328 | inverse transforms 52.6% | 1,317 |
| dev-photo | photo | 23.68 | 1.010 | 10.982 / 11.255 | 3.33 | 5,776 | symbol lookup 43.0% | 951,276 |
| dev-noise | noise | 30.09 | 1.010 | 1.966 / 2.126 | 3.25 | 5,360 | symbol lookup 82.9% | 334,682 |
| dev-texture | texture | 12.02 | 0.997 | 0.211 / 0.247 | 98.73 | 5,472 | prefix histogram 44.4% | 2,769 |
| dev-narrow | narrow | 22.01 | 1.002 | 0.442 / 0.466 | 3.51 | 5,248 | prefix histogram 65.2% | 930 |
| dev-large | large | 62.01 | 1.002 | 171.421 / 186.474 | 7.39 | 14,064 | inverse transforms 57.6% | 2,653,289 |
| dev-tiled | palette | 38.77 | 1.019 | 48.157 / 51.537 | 6.34 | 9,616 | inverse transforms 37.5% | 1,430,427 |

The stage shares below average sample fractions across images within each class. Other includes prefix ordering, remaining setup, copy, pixel-loop and unclassified samples. The [full class breakdown](class-profile.json) gives each category separately.

| Class | Histogram | Symbol lookup | Color cache | Inverse transforms | Other |
|---|---:|---:|---:|---:|---:|
| icon | 72.0% | 2.4% | 6.4% | 0.0% | 19.2% |
| palette | 11.7% | 8.2% | 44.6% | 20.1% | 15.4% |
| sprite | 34.3% | 0.3% | 1.7% | 52.6% | 11.1% |
| photo | 6.7% | 43.0% | 0.2% | 28.6% | 21.6% |
| noise | 6.2% | 82.9% | 0.0% | 0.0% | 10.9% |
| texture | 44.4% | 1.6% | 8.0% | 9.5% | 36.5% |
| narrow | 65.2% | 0.5% | 0.5% | 20.6% | 13.3% |
| large | 1.5% | 8.3% | 23.0% | 57.6% | 9.6% |

## W1 recommendation

Replace the construction of `PrefixCode.countsOf` on the public path with a single pass over the alphabet. Profile attribution gives histogram construction 30.3% of user CPU samples when averaging images within classes and weighting classes equally. In the same calculation inverse transforms account for 23.6% and symbol lookup for 18.4%. The histogram accounts for 72.0% of icon samples, 65.2% of narrow, 44.4% of texture and 34.3% of sprite. Removing its entire measured cost would cap the aggregate speedup at approximately 1.57× under fixed costs elsewhere. The large image spends most samples in inverse transforms, and noise spends 82.9% in symbol lookup.

The generated C for `Spec.countFrom` recurses over the alphabet and adds after the recursive call. Baseline `countsOf` invokes it for each of 16 possible lengths. Test a total tail-recursive pass maintaining a fixed 16-counter vector, including length zero, and ignoring out-of-range lengths when forming the histogram. Prove pointwise equality to `Spec.countOf lengths j` for every slot, derive vector equality to `PrefixCode.countsOf`, then compose through prefix construction and the public entry point. Preserve the order of length validation, Kraft walk and symbol checks, including the empty and single-symbol cases. Keep symbol ordering on the frozen algorithm for this experiment. A falsifiable target is at least 15% lower icon and narrow time and an improved mixed score against this head.

## Checks and measurement limits

`./scripts/check.sh` built the release, checked the source policy for 22 modules and the frozen graph hashes, audited 43 declarations against the allowlist, and passed 108 unit checks. Frozen/public fixture checks include complete errors, the size limit below/at/above the valid image size and a short declared chunk followed by available trailing bytes. The pinned 1.3.2 tools matched all 1,000 generated files using `python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1`. Full PAM checks passed for all 17 success inputs, including both real photographs and both asymmetric alpha sprites. Eleven refusal fixtures matched their expected tag and exit code. Instrumentation of the historical decoder observed every transform, a three-transform chain, cache hits and no-cache streams, 4,095-pixel overlapping runs, zero-bit singleton symbols and multiple selected entropy groups.

These are baseline development measurements. Six rounds give a coarse bootstrap interval. The guest hides physical frequency and the retail CPU model. Process RSS includes runtime and allocator retention. The allocation counts measure calls visible to the linker at two Lean allocation entry points. The raw stacks preserve sample attribution for inspection. Final parity requires two passing clean qualification sessions on the release head.

The per-engine per-image summary includes all latency, throughput, RSS and ratio results. The paired samples retain timing, repetitions, rotation position, load and sink values. [Scores](score.json) · [Paired batches](paired.jsonl) · [Single-decode observations](single_ns.json) · [Build and machine identity](run.json)

The per-image profile includes allocation calls and requested bytes. The folded stacks are gzip-compressed copies of the profiler output. The conformance log records the strict command run against the same decoder and checker, before the source commit. [Profiles](profile.json) · [Folded stacks](stacks) · [Feature coverage](coverage.json) · [Fixture decisions and pixels](validation.json) · [Proof and unit checks](proofs.log) · [Conformance](conformance-1000.log)
