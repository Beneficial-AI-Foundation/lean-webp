# W4 single-group symbol lookup

**Recommend integrating `422e347`.** On dev-noise the median public decode fell from **1,932.1 to 441.2 µs**, a **77.2% reduction** against a 50% target. The official class-balanced public/libwebp time ratio fell **17.0%**, from **11.120× to 9.226×** (W4 one-sided 95% upper bound **9.270×**). A direct W4/W3 comparison on the same host found a **16.7%** mixed reduction and two smaller regressions, **2.7% on texture and 1.2% on icon**. All nine development images still take longer than libwebp, led by dev-tiled at 27.33×. This quick run supports the W4 experiment decision. Release qualification remains open. [W4 score](score.json) · [W3 score](../w3/score.json) · [Direct comparison](comparison/ratios.json)

The clean measured implementation was `422e34779b62371a7f08dc60c5dd46c18eadc140`, based on accepted integration `19a6750`. The previous measured decoder was `f98cafb53c55814a3d3ff787981d593a9c3ad95b`. Its saved public runner has the same SHA-256 as the W3 quick and accepted integration binaries. Both W4 timing runs used CPU 7, manifest v1 with SHA-256 `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219`, and the production executable. The official comparators were the sealed Lean reference and libwebp 1.6.0. [W4 build and host](run.json) · [W3 build and host](../w3/run.json) · [Paired binary hashes](comparison/run.json)

## Timing and regressions

The two quick columns are median batched microseconds per decode from separate sessions. The W4/W3 column pairs two public executable invocations in each of 24 rounds, alternates invocation order and shuffles images. Parentheses give the 5th and 95th percentiles of 10,000 paired-round bootstrap resamples. All 162 official batches exceeded 101 ms and all 432 direct batches exceeded 104 ms. Lookup setup is inside the decode timer. [Official batches](paired.jsonl) · [Paired public batches](comparison/paired.jsonl) · [Comparison driver](compare.py)

| Image | W3 quick µs | W4 quick µs | Quick change | Paired W4/W3 | W3 / W4 peak KiB |
|---|---:|---:|---:|---:|---:|
| dev-icon | 33.9 | 33.7 | −0.5% | 1.0116 (1.0042–1.0201) | 5,280 / 5,360 |
| dev-large | 50,721.5 | 50,506.9 | −0.4% | 0.9939 (0.9822–1.0047) | 13,968 / 14,064 |
| dev-narrow | 98.7 | 97.8 | −1.0% | 0.9857 (0.9725–0.9979) | 5,200 / 5,296 |
| dev-noise | 1,932.1 | 441.2 | −77.2% | 0.2298 (0.2276–0.2322) | 5,328 / 5,408 |
| dev-palette | 160.4 | 154.9 | −3.5% | 0.9916 (0.9816–1.0015) | 5,456 / 5,536 |
| dev-photo | 8,322.6 | 8,185.6 | −1.6% | 0.9858 (0.9760–0.9959) | 5,776 / 5,840 |
| dev-sprite | 120.3 | 121.0 | +0.6% | 1.0101 (0.9929–1.0276) | 5,328 / 5,392 |
| dev-texture | 122.7 | 130.5 | +6.4% | 1.0268 (1.0136–1.0398) | 5,424 / 5,520 |
| dev-tiled | 29,849.1 | 29,721.1 | −0.4% | 0.9963 (0.9836–1.0094) | 9,616 / 9,664 |

The direct class-balanced time ratio was **0.8328** (0.8289–0.8369). The official W4/frozen time ratio was **0.3275** (upper 0.3287). The score includes throughput, 31 individual latency observations per engine and image, median and p95, process peak RSS, and native and frozen ratios. [Score](score.json) · [Individual observations](single_ns.json)

Texture and sprite have 168 and 84 bytes respectively in their entire files, below the 10,240-bit setup threshold even before parsing. Icon declares a color cache. Generated C for both fallback branches calls the original W3 `Fast.Pixels.decodePixels`. Runtime tracing found zero table builds and zero calls to prepared symbols on all eight non-noise images. Their measured allocation counts and requested bytes matched W3 exactly. Texture's copy/cache-insert share moved from 26.4% to 29.1%, and icon's prefix ordering remained at 50.4%. The W3 fallback symbol occupies the same 232 bytes in both binaries. Its address moved from 0x116094 to 0x1169e8, and the runner's text grew by 17,132 bytes. The timings include dispatch and code-layout effects. Their individual contributions to the texture and icon regressions remain unresolved. The sprite interval includes parity. W3's 2.2% noise regression was more than recovered, while texture's earlier 2.6% regression warrants another paired check on the next integrated build. [Trace counts](hits-setup.json) · [W3 regressions](../w3/README.md) · [Frozen fixture coverage](../../coverage.json)

## Routing and equivalence

Only the top-level pixel stream can allocate lookup tables, after all group codes parse. It must have an absent cache, zero selector precision, exactly one group, at least 2,048 pixels and at least 10,240 bits left in the logical reader window. The two size gates are inclusive. The existing subimage decoder and every ineligible top-level stream enter W3's pixel code. The prepared loop uses the original green classification, LZ77 length/distance decoding, copy operation, cache operations and overlap/error checks in their original order. [Routing](../../../LeanWebP/Decoder/Fast/Stream.lean) · [Prepared pixel loop](../../../LeanWebP/Decoder/Fast/LookupPixels.lean)

- `Lookup8.readBit_at` proves that the unaligned eight-bit key matches the frozen reader bit by bit. Both addressed bytes must fall inside the logical window. If the second byte lies outside, the frozen reader receives the original cursor and can still decode a short symbol.
- `Lookup8.decode_eq_decodeSymbol` and `Lookup8.decode_prepared` prove equality of symbol and next reader or the exact refusal on every input. Unresolved keys and long codes restart the frozen reader at the original position. `Lookup8.prepare_single` preserves the zero-bit singleton, including at end of input. `Lookup8.prepare_multi` proves the component's group guard.
- `Fast.LookupPixels.loop_eq_ref` covers every residual pixel state with a constant group selection. `Fast.LookupPixels.decode_eq_ref` establishes the selector condition on the eligible branch and uses `Fast.Pixels.decodePixels_eq_ref` on both fallback branches. `Fast.decodeTopImage_eq_ref` and `LeanWebP.decode_eq_ref` compose the executable call through to the public result for every input and configuration. The proof of the canonical walk names a private frozen step and its equation. The reference graph lock protects that dependency. [Window proof](../../../LeanWebP/Decoder/Peek8.lean) · [Table proof](../../../LeanWebP/Decoder/Lookup8.lean) · [Axiom audit list](../../../scripts/axioms.lean)

## Setup and memory

`Table.size_eq` establishes 512 packed payload bytes per prepared code for its 256 two-byte entries. `Fast.LookupPixels.Tables.payloadBytes_le` bounds the sum of the actual optional payload lengths across the five channels at **2,560 bytes per stream**. Singletons allocate zero table bytes. The builder works on one code at a time using 256 word slots and 512 byte-valued slots. On this 64-bit host their element storage totals at most **6,144 temporary bytes**, alongside the packed output and preceding channel payloads. Headers, options, closures and allocator rounding add overhead. Each code needs at most 2,048 simulated decisions. The setup threshold is a work estimate and cannot guarantee profitable amortization on every compressed stream. [Table construction](../../../LeanWebP/Decoder/Lookup8.lean) · [Integrated storage bound](../../../LeanWebP/Decoder/Fast/LookupPixels.lean)

The instrumented executable built exactly three tables (**1,536 payload bytes**) per noise decode. Of 19,200 lookups, 18,585 hit (96.80%) and 615 missed. The two-byte guard rejected zero attempts on this input. Another 6,400 symbols decoded without a table. The median setup was **30.25 µs** over 31 decodes. Noise allocation calls fell from 334,666 to 71,065 and requested bytes from 6,642,240 to 1,414,376. Process peak RSS rose 48–96 KiB across the nine inputs, including those bypassing lookup, with largest W4 RSS 14,064 KiB. The counters measure Lean allocator entry points and the RSS includes the entire runner. The trace used copies of generated C in a separate binary after the scored runs. [Setup samples](hits-setup.json) · [W4 allocation profile](profile.json) · [W3 allocation profile](../w3/profile.json) · [Original P6 instrumentation and component tests](../component-trials/w2-prefix-lookup.tar.gz)

## Remaining integrated hotspots

Each image contributes its sample fractions to its class, and the eight class averages have equal weight. The following reattribution reads the original folded stacks and recognizes W4's lookup/build/loop frames. Raw results from the frozen profiler are also available. Percentages describe the distribution of each revision's CPU samples. [Attribution script](stages.py) · [W3 stages](stages-w3.json) · [W4 stages](stages-w4.json) · [W3 stacks](../w3/stacks) · [W4 stacks](stacks)

| Stage | W3 share | W4 share |
|---|---:|---:|
| Inverse transforms | 20.7% | 21.4% |
| Symbol lookup | 25.0% | 19.7% |
| Prefix ordering | 18.9% | 19.5% |
| Other pixel loop | 11.9% | 14.7% |
| Copy and cache insert | 7.2% | 7.4% |
| Other prefix setup | 6.3% | 6.1% |
| Color cache | 4.9% | 5.1% |
| Prefix histogram | 3.0% | 3.1% |
| Other | 2.1% | 2.1% |
| Lookup table setup | 0.0% | 1.0% |

**Test skipping empty code-length classes during canonical symbol ordering next.** Ordering accounts for 50.4% of icon, 49.1% of narrow and 26.6% of sprite. The verified P5 prototype used the existing histogram and took 0.8897× mixed W1 time, with icon at 0.645×. On W4 test for at least 20% lower icon latency and 5% lower mixed time, preserve exact stable symbol order, and recheck texture. The sampled inverse-transform lead spans multiple transforms, with 44.5% on large and 36.8% on sprite. Cross-color arithmetic is a separate candidate for that stage. For the remaining 58.4% lookup share on five-group photo, the independent P8 bounded multi-group trial on W3 plus single-group lookup measured 0.6566× target and 0.9425× mixed time. It merits a separate wave and group-scaled resource bound. Noise lookup fell from 85.6% to 46.2% of a much shorter decode, followed by 35.2% in other pixel-loop work and 8.0% in setup. [P5 verified ordering alternatives and samples](../component-trials/w1-symbol-order.tar.gz) · [W4 stage counts](stages-w4.json)

## Validation and reproduction

All **127 unit checks** passed. They include the public eligible success and truncated stream as well as both setup thresholds, a present cache, multiple groups and a tiled selector. Additional component checks covered all 256 populated cells, nine explicit outcomes and 2,107 reader-window comparisons. The source audit verified all 14 frozen graph hashes, 30 release modules and 72 named axiom reports. Strict conformance against pinned libwebp 1.3.2 matched **1000/1000** generated inputs. The quick run validated all 17 decoded manifest PAMs and all 11 refusal tags and exit codes. [Proof and unit log](proofs.log) · [Window checks](window-checks.log) · [Conformance](conformance-1000.log) · [Manifest validation](validation.json)

```sh
./scripts/check.sh
./scripts/fetch-reference-tools.sh
python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1
python3 -I bench/run.py quick
```

For the direct comparison, preserve each clean implementation's runner after its regular build and run `python3 -I bench/evidence/w4/compare.py <W3-runner> <W4-runner> <new-directory>` from the repository root. To reproduce the CPU-stage attribution, run `python3 -I bench/evidence/w4/stages.py bench/evidence/w4` and repeat with the W3 evidence directory. To reproduce the trace, extract P6's `experiment/stats.c` and `experiment/instrument.py` under `build/w4-trace/`. Save a copy of the script at `build/w4-trace.py` with the experiment directory and JSON output rooted at `build/w4-trace/` and CPU affinity set to 7, then run it from the root after a regular quick build. [P6 archive](../component-trials/w2-prefix-lookup.tar.gz) · [Build log](build.log)
