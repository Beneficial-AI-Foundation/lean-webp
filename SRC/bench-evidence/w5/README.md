# W5 sparse canonical symbol ordering

**Recommend integrating `5ce20fe`.** In 63 alternating single-decode pairs against the saved W4 runner, median latency fell **38.6% on icon** and **44.4% on narrow**, exceeding the 25% target on each. The official class-balanced public/libwebp time ratio improved **20.7%**, from **9.226× to 7.317×** (W5 one-sided 95% upper bound **7.329×**). A separate 24-round paired comparison of the public executables measured **19.2% less mixed time** with W5. Every development image improved in that comparison. [Target samples](comparison/targets.json) · [Paired ratios](comparison/ratios.json) · [W5 score](score.json) · [W4 score](../w4/score.json)

| Identity | Revision or setting |
|---|---|
| Accepted integration base | `8514f1ac28cc7fbcb5d21186ace3af81573529d9` |
| W4 measured implementation | `422e34779b62371a7f08dc60c5dd46c18eadc140` |
| W5 clean source | `5ce20fed685bb45612dea8b69844f0f48f12710b` |
| Manifest v1 SHA-256 | `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219` |
| Host and toolchain | `lean`, AArch64, core 7, Lean 4.36.0, libwebp 1.6.0 for timing and 1.3.2 for conformance |

The W4 control was copied from the accepted checkout before any rebuild. Its SHA-256 matches both the W4 official run and the direct-comparison metadata. The W5 runner hash matches its own clean quick run. [Host, build identity and commands](run.json) · [Binary hashes](comparison/run.json) · [W4 host and binary](../w4/run.json)

## Target latency and regressions

The same pair of warmed public executables alternated order across 63 observations per image. Both target p95s also fell. Texture was included because it and icon had regressed at W4. [All single-decode pairs and summaries](comparison/targets.json) · [Latency driver](targets.py)

| Image | W4 median / p95 µs | W5 median / p95 µs | Median change |
|---|---:|---:|---:|
| dev-icon | 35.875 / 40.958 | 22.041 / 28.291 | −38.6% |
| dev-narrow | 100.042 / 109.833 | 55.583 / 63.208 | −44.4% |
| dev-texture | 122.583 / 133.459 | 101.834 / 111.500 | −16.9% |

The table gives batch medians from the official W4 and W5 quicks, followed by the W5/W4 ratio from 24 adjacent public-executable pairs per image. Each round shuffled images and alternated the initial engine. Intervals are 5th–95th bootstrap percentiles from 10,000 whole-round resamples. The first two columns come from separate sessions and can vary with host conditions. All 162 official batches took at least 104.7 ms. All 432 direct batches took at least 105.3 ms. [Official raw batches](paired.jsonl) · [Direct raw batches](comparison/paired.jsonl) · [Run metadata](comparison/run.json)

| Image | W4 batch µs | W5 batch µs | Direct W5/W4 (5th–95th) | W5/native | W5 MPix/s | W5 peak KiB (Δ) |
|---|---:|---:|---:|---:|---:|---:|
| dev-icon | 33.7 | 18.7 | 0.5793 (0.5771–0.5815) | 3.10× | 13.68 | 5,360 (0) |
| dev-large | 50,506.9 | 49,266.3 | 0.9913 (0.9874–0.9950) | 21.69× | 21.28 | 14,064 (0) |
| dev-narrow | 97.8 | 51.8 | 0.5514 (0.5488–0.5537) | 2.61× | 29.69 | 5,296 (0) |
| dev-noise | 441.2 | 408.4 | 0.9518 (0.9483–0.9550) | 5.97× | 15.67 | 5,408 (0) |
| dev-palette | 154.9 | 137.7 | 0.9603 (0.9540–0.9668) | 5.91× | 133.85 | 5,520 (−16) |
| dev-photo | 8,185.6 | 7,964.0 | 0.9760 (0.9728–0.9794) | 17.07× | 4.63 | 5,824 (−16) |
| dev-sprite | 121.0 | 90.7 | 0.7492 (0.7440–0.7543) | 6.37× | 101.63 | 5,392 (0) |
| dev-texture | 130.5 | 97.0 | 0.8510 (0.8449–0.8572) | 5.62× | 211.10 | 5,520 (0) |
| dev-tiled | 29,721.1 | 29,007.4 | 0.9710 (0.9664–0.9762) | 27.77× | 9.04 | 9,696 (+32) |

The direct mixed ratio was **0.8077** (0.8062–0.8092). All nine individual upper bounds were below 1.0. Icon, narrow and texture gained 42.1%, 44.9% and 14.9% in paired batched time. Across the two official sessions, large and tiled moved from 21.42× and 27.33× native to 21.69× and 27.77×, despite improvements in their direct public comparisons. Official single-decode p95 also rose on palette (158.1 to 159.5 µs) and photo (8,299 to 8,466 µs). The 31 unpaired individual observations per engine and session give limited precision for those tails. W5/frozen was **0.2657×** (upper 0.2668×). All nine development inputs still take longer than libwebp. [All engine medians, p95s, peaks and class ratios](score.json) · [Individual observations](single_ns.json) · [W4 regressions](../w4/README.md)

## Implementation, proof and space

The public fast builder checks the length vector, computes its existing 16-slot histogram and runs the original Kraft validation. It then visits lengths 1 through 15. A zero count skips the alphabet scan and append. An occupied length calls the original `symbolsOfLength`, preserving increasing symbol index within that length. For an alphabet of size `n` with `k` occupied positive lengths, the ordering step scans `k × n` alphabet entries in place of `15 × n`. Dense assignments still pay the small per-class histogram read. [Fast builder and local refinement](../../../LeanWebP/Decoder/Fast/PrefixCode.lean) · [Measured P5 precursor](../component-trials/w1-symbol-order.tar.gz)

`Fast.PrefixCode.orderFromCounts_eq_ref` proves array equality with the frozen `orderFrom` for **every length vector and every starting class**, including zero and out-of-range starts. `countsOf_get` identifies a zero bucket with a zero-length reference symbol array. The occupied case uses the identical scan and append. `Fast.PrefixCode.canonicalOrder_eq_ref` specializes the proof to the executable start of one. Length zero remains counted in the histogram and excluded from the code. `Fast.PrefixCode.build_eq_ref` preserves the whole result, including the first exact error on malformed vectors and the zero-bit singleton. The fast code-length parser calls this builder for both header forms, and the existing public `LeanWebP.decode_eq_ref` composes its result through the stream decoder. [Parser link](../../../LeanWebP/Decoder/Fast/CodeLengths.lean) · [Public theorem](../../../LeanWebP/Decoder/Decode.lean) · [Axiom list](../../../scripts/axioms.lean)

W5 adds **zero lookup payload bytes and zero temporary arrays**. The loop reads the already-live histogram, has at most 15 positive-length iterations and reuses the symbol arrays already produced for occupied classes. W4's 2,560-byte bound on optional lookup payload still applies. On each of the nine fixtures, both measured allocation calls and requested bytes matched W4 exactly. Icon recorded 1,524 calls and 30,192 bytes in both revisions, and narrow recorded 894 and 18,008. These counters cover the benchmark's two instrumented Lean allocator entry points. Process RSS includes code, runtime and allocator overhead. [W5 allocations](profile.json) · [W4 allocations](../w4/profile.json)

## Integrated CPU profile and next hypothesis

Ordering fell from **19.5% to 4.2%** of class-balanced CPU samples. Its share on icon fell from **50.4% to 15.0%**, on narrow from **49.1% to 7.2%**, and on texture from **14.4% to 2.9%**. The same folded-stack attribution was used on both heads. It recognizes `orderFromCounts` as ordering and retains W4's separate lookup-table setup category. Shares weight each class equally and images equally within their class. [W4 class and image profiles](../w4/stages-w4.json) · [W5 class and image profiles](stages-w5.json) · [Raw W5 stacks](stacks) · [Attribution script](../w4/stages.py)

| Stage | W4 | W5 |
|---|---:|---:|
| Inverse transforms | 21.4% | 25.5% |
| Symbol lookup | 19.7% | 20.8% |
| Other pixel loop | 14.7% | 16.3% |
| Other prefix setup | 6.1% | 9.5% |
| Copy and cache insert | 7.4% | 9.0% |
| Color cache | 5.1% | 6.4% |
| Prefix histogram | 3.1% | 4.7% |
| Prefix ordering | 19.5% | 4.2% |
| Other | 2.1% | 2.4% |
| Lookup table setup | 1.0% | 1.1% |

**Test word arithmetic in the inverse cross-color transform next.** The W5 stacks put 276/1,029 large samples (26.8%), 316/1,014 narrow samples (31.2%) and 78/994 photo samples (7.8%) in `transformColorInverse` or its delta helper. Treating that work as free gives estimated maximum speedups of **1.367× on large, 1.453× on narrow and 1.085× on photo**. For the mixed ceiling, multiply each input's time by its remaining fraction, then take the same class-balanced geometric mean as the benchmark. That gives a **minimum W5-relative mixed time of 0.9085×**, or **at most 9.15% less mixed time (1.101× speedup)** under that model. This ceiling assumes the sampled fractions represent time and all other work keeps its W5 cost. [Sample counts and ceiling](color-ceiling.json) · [Calculation](color-ceiling.py)

The isolated word-arithmetic trial on W3 took 0.7332× time on large, 0.8468× on narrow and 0.9328× mixed. From W5, test for **at least 18% lower large latency, 12% lower narrow latency and 4% less mixed time**. Prove equality of all output bits for every coefficient word and pixel, including negative products and signed right shifts, and compose through the existing inverse transform and public decoder. Keep the other transforms on their accepted paths and recheck texture, which rose 2.2% in that W3 trial. Direct construction of simple code headers remains an independent candidate with a measured 5.5% incremental mixed gain on the sparse W3 prototype. [Cross-color trial](../component-trials/w3-transform-selector.tar.gz) · [Simple-header trial](../component-trials/p9-simple.tar.gz)

## Validation and reproduction

Lean LSP checked the recursive empty-class proof, complete builder equality and regression declarations. The full project check passed **130 unit checks**, the **14 frozen graph hashes**, the source audit of **30 release modules**, and all **74 axiom reports**. The new tests check exact order with interleaved equal-length symbols and empty classes, exact refusal when an over-long length coexists with an over-subscribed class, and repeated singleton decoding from an empty window. All **28 manifest records** passed, covering 17 pixel-exact images and 11 refusal tags and exits. Strict seeded conformance matched pinned libwebp on **1,000/1,000** generated cases. [Proof and unit log](proofs.log) · [Regression tests](../../../Tests/Unit.lean) · [Manifest results](validation.json) · [Strict conformance](conformance-1000.log)

Preserve the W4 runner before building W5. At the clean W5 source head, run the following from the repo root.

```sh
./scripts/check.sh
./scripts/fetch-reference-tools.sh
python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1
python3 -I bench/run.py quick
```

The direct comparison reuses the W4 driver with the two output labels advanced one wave. With the evidence tree available and both public runner hashes verified, these commands reproduce the supplemental comparisons and profile calculations.

```sh
sed -e 's/W4_RUNNER/W5_RUNNER/g' -e 's/W3_RUNNER/W4_RUNNER/g' \
    -e 's/"w4"/"w5"/g' -e 's/"w3"/"w4"/g' \
    bench/evidence/w4/compare.py >build/w5-compare.py
python3 -I build/w5-compare.py build/w5-comparator-w4 tools/bench-build/runner build/w5-repeat
python3 -I bench/evidence/w5/targets.py build/w5-comparator-w4 tools/bench-build/runner build/w5-repeat/targets.json
python3 -I bench/evidence/w4/stages.py bench/evidence/w5
python3 -I bench/evidence/w5/color-ceiling.py bench/evidence/w5
```

The evidence commit can be resolved with `git log -1 --format=%H --diff-filter=A -- bench/evidence/w5/README.md`. [Official build log](build.log) · [Reference-tools log](conformance-build.log)
