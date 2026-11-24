# W17 reconstructs predictor spans and adjacent inverse color in one pass

All three primary targets passed. Paired batch time fell **46.84% on sprite**, **39.72% on large** and **15.67% across the eight equally weighted classes**. Median batch time per sprite decode moved from 63.55 to 33.82 µs, and large from 15,333.10 to 9,245.79 µs. The independent fresh-process mixed estimate was 0.84235 (0.83961–0.84528)× W16. The official clean quick measured **2.71206× native** (upper 2.72243×) and 0.09714× frozen (upper 0.09745×). [Paired estimates](comparison.json) · [Official score](score.json)

| Identity | Value |
| --- | --- |
| Accepted W16 integration | `fa78a919cb2a4128882f9615212faeefd83f6743` |
| W16 decoder | `3c54a84d60c1c2ab11245f63ef6dd4090d17460e` |
| Measured W17 source | `12e22736e3af4fa1eeebdf6e9423496dd1ff5906` |
| W16 runner SHA-256 | `9238e346dd4ae01efde0b952807e78b20847df335dd22f05d6d8b097f89299fb` |
| W17 runner SHA-256 | `d7efd9ccd46274d502238fbb2dc6f0489297d90bcb7d49b760b622a65acdfc2c` |
| Frozen manifest SHA-256 | `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219` |
| Exclusive CPU7 window | 2026-11-24 05:47:04 UTC – 2026-11-24 05:50:25 UTC |

## Predictions from the accepted baseline

The targets registered before scoring were at least 25% less sprite time, 15% less large time, and 6% less mixed time. The independent W16 integration quick measured 3.22598× native (upper 3.24903×). Reclassifying its stacks before timing reproduced a **1.273621×** ideal mixed speedup for complete removal of the predictor loop, compared with 1.25951× in the W16 worker sweep. Broadening that calculation to both existing passes gave **1.43306×**. Sprite has prediction only; large, photo and narrow invert adjacent cross-color and prediction. Other fixtures have neither predictor work nor this fusion opportunity. [Original W16 stacks](../w16-integration/quick.tar.gz) · [Classifier and baseline counts](attribution-w16.json)

| Fixture | Predictor samples | Cross-color samples | Total | Predictor ideal × | Both passes ideal × |
| --- | --- | --- | --- | --- | --- |
| dev-icon | 0 | 0 | 995 | 1.000 | 1.000 |
| dev-large | 299 | 218 | 999 | 1.427 | 2.073 |
| dev-narrow | 298 | 282 | 999 | 1.425 | 2.384 |
| dev-noise | 0 | 0 | 995 | 1.000 | 1.000 |
| dev-palette | 0 | 0 | 968 | 1.000 | 1.000 |
| dev-photo | 107 | 48 | 991 | 1.121 | 1.185 |
| dev-sprite | 668 | 0 | 996 | 3.037 | 3.037 |
| dev-texture | 0 | 0 | 991 | 1.000 | 1.000 |
| dev-tiled | 0 | 0 | 989 | 1.000 | 1.000 |

P12 previously improved sprite 16.76% and mixed 3.54%. P21 separately improved large 11.26% and mixed 2.77%. P28 on the preceding combination improved sprite 27.61%, large 15.80% and mixed 6.20%. W17 compares the complete predictor family against exact W16. It cannot identify individual contributions from span selection, fusion and native indexing. [P12](../component-trials/p12-span.tar.gz) · [P21](../component-trials/p21-color-predict.tar.gz) · [P28](../component-trials/p28-predictor-spans.tar.gz)

## Same-window elapsed time

| Fixture | W17/W16 batches (5th–95th) | Fresh processes (5th–95th) | W16 individual median / p95 µs | W17 individual median / p95 µs | W17/native |
| --- | --- | --- | --- | --- | --- |
| dev-icon | 1.00612 (1.00323–1.00881) | 1.00314 (0.99798–1.00847) | 17.42 / 21.42 | 18.35 / 22.17 | 1.525 |
| dev-large | 0.60278 (0.59955–0.60627) | 0.58959 (0.58504–0.59380) | 15,119.29 / 15,458.42 | 9,181.08 / 9,476.75 | 4.078 |
| dev-narrow | 0.89212 (0.88842–0.89577) | 0.88571 (0.88003–0.89216) | 26.71 / 29.92 | 24.56 / 29.67 | 0.806 |
| dev-noise | 0.99578 (0.99148–1.00014) | 1.00692 (1.00107–1.01231) | 208.04 / 231.17 | 205.96 / 222.88 | 2.851 |
| dev-palette | 1.00129 (0.99244–1.01009) | 1.00371 (0.98994–1.01806) | 135.17 / 152.08 | 138.33 / 160.96 | 5.339 |
| dev-photo | 0.95036 (0.94762–0.95308) | 0.94642 (0.94335–0.94951) | 2,422.54 / 2,498.50 | 2,317.02 / 2,377.12 | 4.938 |
| dev-sprite | 0.53161 (0.52865–0.53461) | 0.50392 (0.49912–0.50921) | 71.10 / 83.17 | 43.71 / 48.12 | 2.269 |
| dev-texture | 0.93833 (0.92593–0.95271) | 1.00909 (0.99000–1.02833) | 74.02 / 88.96 | 71.62 / 82.21 | 3.815 |
| dev-tiled | 1.00143 (0.99840–1.00481) | 0.99335 (0.99004–0.99679) | 4,567.44 / 4,698.46 | 4,553.83 / 4,711.83 | 4.293 |

Primary mixed was 0.84329 (0.84113–0.84575)×. Individual-call paired median ratios were 0.61471 (0.60585–0.62070)× for sprite and 0.60724 (0.60208–0.61039)× for large. Palette and tiled have equal weight within the palette class, which measured 1.00136 (0.99675–1.00604)×. All four predictor fixtures improved in both sessions. Among the five bypass images, icon was 0.61% slower in primary batches and 0.31% slower in fresh processes; its fresh interval included parity. Noise was 0.69% slower in fresh processes (interval 1.00107–1.01231×), while its primary point estimate was 0.42% faster and its interval included parity. Unpacked palette was slightly slower in both sessions, with both intervals spanning parity. Tiled was 0.14% slower in primary batches and 0.66% faster in fresh pairs. Texture’s 6.17% primary improvement became a 0.91% increase in the fresh repeat, whose interval included parity. No bypass image showed a slowdown with both intervals above parity. All five bypassed the new loops in the separately instrumented executable.

Each of 24 primary rounds counterbalanced W16/W17 order per image and randomized image order. Sixty paired single calls per image supplied the separate latency analysis. Eight fresh process pairs per image ran four balanced rounds each. Intervals use 10,000 paired round or process-cluster bootstrap draws, with the fifth and 95th percentiles shown. [Run seeds and engine hashes](comparison/meta.json) · [432 primary batch observations](comparison/mixed.jsonl) · [1,080 individual calls](comparison/latency.jsonl) · [576 fresh-process batch observations](comparison/repeat.jsonl) · [162 official batch observations](paired.jsonl)

## Proofs, errors and storage

`predictorSpans_eq` equates the executable span scan with W2’s scalar predictor for every reachable start, vector length and tile array. Plain spans stop at the row or logical output end and may extend across adjacent equal tiles. Borders use the RFC top/left rules, including the above-right wrap at the last column. Modes 0, 1, 2 and 4 choose specialized workers; other modes use the full predictor. Native span indices require the exclusive end to fit `USize`. Otherwise the same span runs with natural-number indices.

`colorPredict_eq` equates fused reconstruction with sequential cross-color then prediction. The coefficient-coverage check proves every address lies in the table before predictor errors can be observed. Incomplete maps or zero width use the sequential operations, preserving the first error and payload. A fused span ends at the finer of the two tile grids and at the current row end. The proof relates the reconstructed prefix and the pending residuals of the original vector. The allocation of an ideal intermediate vector occurs only inside the proof. `applyAll_eq_ref` covers every transform ordering by induction and links through `LeanWebP.decode_eq_ref`. `Header.checkSize` still runs before pixel allocation. [Composition proof](local-link.json) · [Public theorem](public-link.json) · [LSP diagnostics](lsp.json)

The strict release check covers all 317 existing unit tests, exact maxPixels boundary tests, 141 allowlisted declarations, and both new focused suites. ColorPredict compares 29,824 complete values/errors including all 65 subset permutations and synthetic shifts up to 2^84. MachineSpan compares 35,840 cases directly with the frozen implementation and adds hand-computed wrap/partial-row assertions. An additional 256 direct frozen comparisons cover all 64 pairs of wire-representable shifts (2–9) with both maps complete, either map missing and both missing. All 28 manifest outcomes and 1,000/1,000 independent seeded libwebp comparisons matched. [Strict results](release-check.log) · [Manifest output hashes](validation.json) · [Seeded conformance](conformance-1000.log)

The first validation attempt exposed a runtime limit in the **test oracle**. Calling frozen `Transforms.applyAll` on synthetic exponents computes `2 ^ bits` in the frozen cross-color loop. Lean raised `Nat.pow exponent is too big`. The retained suite uses the proved sequential shift-based per-transform implementation as its oracle at arbitrary exponents; MachineSpan still uses the frozen implementation at representable exponents. With a one-pixel stage, coefficient shift 2^80 and predictor shift 2^84, the isolated frozen process aborted (exit 134), while sequential and fused execution both returned 0xff000000. Strict checks now abort on Lean runtime panics. [Oracle isolation](oracle.log) · [Reproducer](OracleProbe.lean)

Native workers update the same vector with one typed store per pixel. The left predictor carries the previously reconstructed pixel. Top and upper-left read the necessary lagged neighbor; black needs no neighbor. A fixed number of indices, coefficients and values is live across iterations. Lookup requires only bounded row/tile state and the existing metadata vectors. Fusion introduces no auxiliary image buffer. The released native specializations have one typed write, one or two array reads per iteration, no closure application and a direct backedge. The general `Array` store retains Lean’s copy-on-write semantics if a caller holds an alias. Separately instrumented release C reproduced all nine PAM hashes and recorded the following public paths. [Emitted transform C](Transforms.c.gz) · [Worker signatures, loads and tail backedges](codegen.json) · [Untimed public counters](events.json)

| Fixture | Plain scan calls | Fused scan calls | Native spans | Native pixel writes | Shared native stores |
| --- | --- | --- | --- | --- | --- |
| dev-large | 0 | 1 | 65472 | 1046529 | 0 |
| dev-narrow | 0 | 1 | 512 | 1024 | 0 |
| dev-photo | 0 | 1 | 4821 | 19184 | 0 |
| dev-sprite | 1 | 0 | 254 | 9025 | 0 |

| Fixture | W16 → W17 wrapped alloc calls | W16 → W17 requested bytes | W16 → W17 peak RSS KiB |
| --- | --- | --- | --- |
| dev-icon | 759 → 759 | 15,032 → 15,032 | 4,656 → 5,344 |
| dev-large | 81,584 → 81,585 | 1,819,880 → 1,819,912 | 13,376 → 14,048 |
| dev-narrow | 398 → 399 | 8,456 → 8,488 | 4,672 → 5,328 |
| dev-noise | 17,462 → 17,462 | 372,744 → 372,744 | 4,672 → 5,504 |
| dev-palette | 5,092 → 5,092 | 100,648 → 100,648 | 4,720 → 5,552 |
| dev-photo | 190,715 → 190,716 | 3,881,208 → 3,881,240 | 5,168 → 5,824 |
| dev-sprite | 651 → 652 | 13,624 → 13,648 | 4,704 → 5,424 |
| dev-texture | 1,621 → 1,621 | 32,208 → 32,208 | 4,656 → 5,552 |
| dev-tiled | 83,014 → 83,014 | 1,973,016 → 1,973,016 | 8,816 → 9,728 |

Across the four eligible fixtures, each decode added one wrapped allocation: 24 requested bytes on sprite and 32 on each fused image. Bypass fixtures matched their original counts and bytes. Allocation counts cover the two wrapped Lean allocation entry points. RSS is a process high-water mark. [Allocator counters and sampled PCs](profile.json)

## Remaining cost

| Exclusive stage | W16 share | W17 share |
| --- | --- | --- |
| inverse transforms | 31.39% | 22.55% |
| pixel loop remainder | 17.16% | 18.88% |
| symbol and bit operations | 16.69% | 18.33% |
| LZ copy and run-cache update | 14.85% | 17.96% |
| prefix setup | 10.82% | 11.16% |
| other | 4.56% | 5.63% |
| table setup | 3.18% | 3.73% |
| cache operations | 1.04% | 1.34% |
| group selection | 0.30% | 0.42% |

The remaining inverse transforms account for 22.55% of class-balanced samples. Their combined removal ceiling is 1.32877×, and the whole prepared multi-group pixel loop has a separate 1.31720× ceiling. Those totals span multiple operations. Removing just the named backward-copy function gives a **1.16284× mixed ceiling**, with 315/968 sprite and 341/991 texture samples. Test the **P35 distance-one fill and concrete UInt32 copy family** next on W17, targeting at least 12% less sprite time and 3% less mixed time while checking texture with fresh processes. P35c versus P32 measured 0.7885× sprite and 0.9351× mixed. Its final type-specialization step alone measured 0.9962× mixed versus P35b, with the interval spanning parity. The proposed family comparison and that isolated last step answer different questions. [P35 copy/fill](../component-trials/p35-run-expansion.tar.gz) · [P35c measurements](../component-trials/p35c-word-copy.tar.gz)

Two narrower experiments remain independently testable. P43’s streamed prefix descriptors previously measured 0.8766× icon and 0.9607× mixed. Its broad W17 builder-or-length-reader ceiling is **1.10430×**, with 291/988 icon samples. P33’s wide literal continuation previously measured 0.7671× noise and 0.9720× mixed; 247/1,022 W17 noise samples passed through canonical stepping or bit reading in the burst fallback, a **1.03519×** ideal mixed ceiling for that narrower work. [P43 measurements](../component-trials/p43-streamed-descriptors.tar.gz) · [P33 measurements](../component-trials/p33-burst-wide.tar.gz)

Inclusive ceilings remove the relevant frame’s fraction within each image, then take an equal-class geometric mean. Fused color and prediction occupy a single reconstruction frame on W17. The exclusive table counts each sample once. [W17 attribution](attribution-w17.json) · [Classification code](attribution.py)

## Reproduction

Save the W16 runner before switching sources. From clean W17, set `W17_EVIDENCE` to an external checkout of this evidence folder. The official and paired runs used CPU7 exclusively. Rebuild concurrency was capped at two; the native build flags and benchmark contract were retained. For the predecessor attribution, unpack the independent W16 quick archive and invoke the same classifier on its root. [Environment, source and fingerprints](run.json) · [Comparison driver](compare.py)

```sh
./scripts/check.sh
./scripts/fetch-reference-tools.sh
python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1
python3 -I bench/run.py quick
python3 -I "$W17_EVIDENCE/compare.py" build/probes/w16-runner tools/bench-build/runner build/w17-comparison
python3 -I "$W17_EVIDENCE/summarize.py" build/w17-comparison
python3 -I "$W17_EVIDENCE/codegen.py"
python3 -I "$W17_EVIDENCE/attribution.py" "$W17_EVIDENCE"
```

Resolve the evidence revision with `git log -1 --diff-filter=A --format=%H -- bench/evidence/w17/README.md`.
