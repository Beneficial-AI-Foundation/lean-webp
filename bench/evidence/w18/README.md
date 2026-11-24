# W18 machine-indexed forward LZ77 copy and distance-one fill

All three primary targets passed. The primary experiment measured **24.03% lower sprite time**, **21.93% lower texture time** and **8.72% lower class-balanced mixed time** against W17. Median batch time per decode moved from 33.02 to 24.96 µs on sprite and from 66.81 to 52.06 µs on texture. The eight fresh-process groups gave a mixed W18/W17 time ratio of 0.92371 (0.91946–0.92815). [Direct public comparison](comparison.json)

Accept W18 on its three primary targets and the independent mixed improvement. The texture repeat fell short of the 20% target, at 16.83% lower elapsed time. Native parity remains open.

The clean quick measured **2.44601× native**, upper 2.44989×, and 0.08965× frozen, upper 0.08982×. The earlier clean integrated W17 quick measured 2.70614× native, upper 2.71648×. For direct deltas both saved public runners decoded the same manifest in the same CPU7 session. [Official score](score.json) · [Integrated baseline](../w17-integration/quick.tar.gz)

| Identity | Value |
| --- | --- |
| Accepted W17 integration | `bcf5215928149c4eaa29dffdf70a0f81acfb08cd` |
| W17 decoder | `12e22736e3af4fa1eeebdf6e9423496dd1ff5906` |
| Measured W18 source | `a7534b497618f7603e49cf058f4599f214015e72` |
| Saved W17 public runner SHA-256 | `d7efd9ccd46274d502238fbb2dc6f0489297d90bcb7d49b760b622a65acdfc2c` |
| Clean W18 public runner SHA-256 | `987bcde833f3144390d2a9c8b9426fd06809f8e7b53d118e21ab835d29cf8c8f` |
| Benchmark manifest SHA-256 | `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219` |
| CPU7 start / explicit release | 2026-11-24 06:07:51 UTC / 2026-11-24 06:11:11 UTC |

## Copy opportunities and coverage

Before timing, the predicted targets were at least 15% lower dev-sprite time, 20% lower dev-texture time and 4% lower mixed time. Recounting the accepted W17 integration profile gave a **1.159970× ideal mixed speedup** for complete removal of LZ77 copy. Sprite supplied long distance-one fills; texture supplied overlapping and disjoint general runs. Noise supplied a bypass control. The independent P35c public trial on the P32 combination reduced sprite time 21.55% and mixed time 6.49%. P32 already had an earlier machine copy on texture. [Predeclared populations](predicted-runs.json) · [P35](../component-trials/p35-run-expansion.tar.gz) · [P35c](../component-trials/p35c-word-copy.tar.gz)

| Image | W17 copy samples | W18 copy samples | Runs | Overlapping runs | Copied pixels | Distance-one runs | Distance-one pixels |
| --- | --- | --- | --- | --- | --- | --- | --- |
| icon | 35/1009 | 22/1000 | 18 | 4 | 222 | 4 | 26 |
| large | 93/992 | 48/986 | 1267 | 606 | 795240 | 469 | 20937 |
| narrow | 119/980 | 61/994 | 3 | 3 | 1791 | 3 | 1791 |
| noise | 0/1004 | 0/998 | 0 | 0 | 0 | 0 | 0 |
| palette | 163/992 | 89/989 | 108 | 22 | 18377 | 0 | 0 |
| photo | 3/997 | 7/1002 | 530 | 194 | 5935 | 194 | 1966 |
| sprite | 318/962 | 156/1013 | 10 | 9 | 9346 | 7 | 7586 |
| texture | 342/1016 | 201/1159 | 28 | 15 | 20468 | 0 | 0 |
| tiled | 38/995 | 10/993 | 2428 | 305 | 132538 | 297 | 2042 |

Each row is one complete public decode. Separate binaries counted W17 reference calls and W18 machine calls outside timing. Both matched the predicted run and pixel totals on every image, produced identical PAM hashes and observed the same number of overlapping runs. All observed corpus writes had exclusive destinations. [W17 inputs, linked ELF and counts](control.json) · [W18 actual writes](events.json) · [Corpus hashes and refusals](validation.json)

## Public elapsed time

| Fixture | W18/W17 batches (5th–95th) | Fresh process pairs (5th–95th) | W17 individual median / p95 µs | W18 individual median / p95 µs | W18/native batch |
| --- | --- | --- | --- | --- | --- |
| icon | 0.97871 (0.97671–0.98082) | 0.98479 (0.98241–0.98734) | 17.25 / 20.12 | 16.98 / 21.00 | 1.503 |
| large | 0.93614 (0.93261–0.94023) | 0.95461 (0.94943–0.96099) | 9,030.46 / 9,309.96 | 8,351.52 / 8,556.25 | 3.745 |
| narrow | 0.92131 (0.91819–0.92435) | 0.90896 (0.90237–0.91541) | 24.10 / 29.46 | 22.96 / 26.08 | 0.731 |
| noise | 1.00406 (1.00003–1.00748) | 0.99908 (0.99434–1.00362) | 202.96 / 221.12 | 206.69 / 225.71 | 2.817 |
| palette | 0.94219 (0.93698–0.94751) | 0.92547 (0.91165–0.94170) | 139.42 / 155.54 | 134.73 / 154.50 | 4.816 |
| photo | 0.99282 (0.98616–0.99965) | 0.99616 (0.99242–0.99945) | 2,277.50 / 2,335.83 | 2,247.94 / 2,345.04 | 4.852 |
| sprite | 0.75968 (0.75514–0.76435) | 0.78734 (0.77711–0.79805) | 43.21 / 50.71 | 33.94 / 38.88 | 1.753 |
| texture | 0.78072 (0.77230–0.78917) | 0.83174 (0.81136–0.85702) | 76.12 / 89.83 | 58.98 / 75.96 | 2.884 |
| tiled | 0.98988 (0.98738–0.99241) | 0.97869 (0.96977–0.98647) | 4,519.62 / 4,680.54 | 4,490.69 / 4,647.58 | 4.228 |

Primary mixed was 0.91280 (0.91090–0.91454)×. The paired individual-call median ratios were 0.78546 (0.77457–0.79765)× for sprite and 0.77477 (0.75887–0.78997)× for texture. Palette and tiled share one equally weighted class, which measured 0.96574 (0.96295–0.96855)×. Noise was the only slower primary batch (1.00406×, 1.00003–1.00748) and the only slower individual median (+1.84%). It executed zero copies. Its fresh-process ratio of 0.99908× (0.99434–1.00362) spans parity, consistent with a small session or binary-layout effect. Individual p95 increased on icon (4.35%), noise (2.07%) and photo (0.39%). Sprite and mixed also passed their targets in fresh processes. Texture was faster in every fresh process pair, but its mean of 0.83174× (0.81136–0.85702) missed the 0.80 target. Its process-pair means ranged from 0.79358× to 0.92580×. The 20% texture magnitude is supported by the primary batch and individual median, with a smaller 16.83% reduction in fresh processes. All eight eligible primary batch estimates and their fresh-process estimates favored W18.

Ordering was counterbalanced within each image over 24 primary rounds, with randomized fixture order. Sixty paired individual calls per image supplied median and p95. Eight fresh process pairs per image each completed four counterbalanced rounds. Intervals are the fifth and 95th percentiles of 10,000 paired round or process-cluster bootstrap estimates. [Order, seeds and hashes](comparison/meta.json) · [Primary batches](comparison/mixed.jsonl) · [Individual calls](comparison/latency.jsonl) · [Fresh processes](comparison/repeat.jsonl) · [Official three-engine observations](paired.jsonl)

## Equality, emitted code and live memory

`LeanWebP.WordCopy.copy_eq` gives complete vector equality with `Lz77.copyRun` for every vector, positive distance, available history and in-bounds output. The general loop reads each source from the updated destination, preserving forward overlap. For distance one the fill proof carries equality of the preceding value after each write. The exclusive endpoint must be strictly below `USize.size`; an unrepresentable natural endpoint uses the original natural-number loop. Both loops permit a zero-length run at the exact array end. Invalid distances, lengths, and reader errors are decided by the five existing callers before copy. The copy receives no reader or cache. Cache insertion and cursor advancement still follow the existing decode sequence.

The scalar `Fast.Pixels.decodePixelsWith` specializes its copy function, allowing its refinement proof to rewrite the entire function to the frozen operation. `LookupPixels`, `BurstDecode`, `MultiLookup` and `PreparedKernel` use the same proved primitive. Their existing equalities compose through `LeanWebP.decode_eq_ref` for every configuration and input. The public header size check still precedes allocation. The sealed source hash and the 40,960-byte retained lookup payload bound pass the release audit. [Local linking goal](local-link.json) · [Public refinement](public-link.json) · [LSP diagnostics](lsp.json) · [Release source and axiom audit](release-check.log)

The release C has one native backedge each in the general loop and fill. The general worker takes three machine indices and reads and writes one array slot per pixel. Fill takes two machine indices and a 32-bit constant. It reads the preceding pixel once on entry and only writes in the loop. Both use constant cursor workspace without a second explicitly allocated output or per-run scratch array. Lean copy-on-write may clone a shared destination on its first mutation. A strict native IO reference kept the original array live through that mutation; both ownership tests observed one shared first write and three exclusive subsequent writes. The unique tests observed four exclusive writes each. The actual corpus counts above show which ownership case occurred. [Generated C](WordCopy.c.gz) · [Code generation counts](codegen.json) · [Aliased/unique counts](ownership.json) · [Instrumentation](codegen.py)

| Fixture | Allocation calls W17 → W18 | Requested bytes W17 → W18 | Peak RSS KiB W17 → W18 |
| --- | --- | --- | --- |
| icon | 759 → 760 | 15,032 → 15,056 | 5,360 → 5,344 |
| large | 81,585 → 81,586 | 1,819,912 → 1,819,936 | 14,064 → 14,064 |
| narrow | 399 → 400 | 8,488 → 8,512 | 5,344 → 5,344 |
| noise | 17,462 → 17,462 | 372,744 → 372,744 | 5,520 → 5,504 |
| palette | 5,092 → 5,093 | 100,648 → 100,672 | 5,552 → 5,552 |
| photo | 190,716 → 190,717 | 3,881,240 → 3,881,264 | 5,840 → 5,824 |
| sprite | 652 → 653 | 13,648 → 13,672 | 5,408 → 5,392 |
| texture | 1,621 → 1,622 | 32,208 → 32,232 | 5,536 → 5,552 |
| tiled | 83,014 → 83,015 | 1,973,016 → 1,973,040 | 9,728 → 9,712 |

Allocation calls and requested bytes count the two wrapped Lean allocation entry points in a separate decode. Each of the eight fixtures that executed a copy requested one additional 24-byte allocation regardless of run count; noise had identical counts and bytes. This is consistent with the generated process-once initialization of the natural-number machine endpoint bound. RSS is a process high-water mark. The 108,552 directed full-vector comparisons cover seven sizes, every available positive distance, every in-bounds length including zero, and two pixel patterns. Separate native assertions cover alias preservation, untouched prefix/suffix, zero-output decode at position zero and 2^128, and the representable endpoint boundary. The full project check passed 45 release modules, 142 allowlisted theorem reports, 317 unit checks, 29,824 transform cases, 256 guarded transform cases and 35,840 spans. All 28 manifest records matched, including 17 complete PAM hashes and 11 expected errors; the seeded differential suite matched libwebp 1.3.2 on 1,000/1,000 inputs. [Release check](release-check.log) · [Independent seeded results](conformance-1000.log) · [Manifest verification](validation.json)

## Remaining opportunities

The W18 inclusive copy envelope is **1.071490×**. Sample counts use independently collected stacks and capture helpers below each frame. The release stacks charge native copy and fill to the enclosing WordCopy.copy symbol. The independent counters distinguish the two workers. Exclusive rows assign one stage per sample; inclusive ceilings overlap and cannot be multiplied.

| Exclusive sampled stage | W17 share | W18 share |
| --- | --- | --- |
| inverse transforms | 22.62% | 24.99% |
| symbol and bit operations | 18.42% | 19.67% |
| pixel loop remainder | 17.52% | 18.65% |
| prefix setup | 12.63% | 13.05% |
| LZ copy and run-cache update | 18.18% | 12.25% |
| other | 5.38% | 5.98% |
| table setup | 3.56% | 3.64% |
| cache operations | 1.41% | 1.38% |
| group selection | 0.28% | 0.38% |

Inverse transforms were the largest exclusive stage at 24.99%. That family spans several different operations; removing the entire family would have an ideal 1.38064× mixed ceiling. For the next reproducible increment, test **long canonical symbols on the prepared, literal-burst and subimage paths** (P24b, P33, P30). The same stack query used on integrated W17 gives a joint **1.12426×** W18 mixed ceiling, compared with 1.12411× on W17. It covers 401/1,002 photo samples (184 prepared scalar and 217 subimage) and 251/998 noise samples. Counting the full subimage pixel loop is optimistic. The three earlier isolated trials reduced photo by 9.38%, noise by 23.29% and photo by 12.35% on different controls, respectively. Measure each increment, then the combined public runner against W18. Target at least 15% lower photo and noise time and 3% lower mixed, with fresh processes on texture and sprite. [Current union counts](long-code-envelope.json) · [P24b](../component-trials/p24-wide-symbols.tar.gz) · [P33](../component-trials/p33-burst-wide.tar.gz) · [P30](../component-trials/p30-subimage-reservoir.tar.gz)

The P43 streamed prefix builder/reader envelope is nearly tied at **1.12397×** (322/1,000 icon and 154/994 narrow samples); P43B previously lowered icon 12.34% and mixed 3.93%. P19b remains a separate candidate for texture, where subtract-green accounts for the only inverse transform and all transforms together occupy 446/1,159 samples. These fixture-specific opportunities remain available after the copy change. [P43](../component-trials/p43-streamed-descriptors.tar.gz) · [P19b](../component-trials/p19-green.tar.gz)

## Reproduction

Use the accepted W17 checkout to build and save the public runner before switching to the measured source. The binaries, native library, compiler and manifest are fingerprinted in the run record. Profile, PAM and paired input fingerprints are archived alongside the official score. [Release provenance](run.json) · [Manifest](manifest.json) · [Profile and allocations](profile.json) · [Baseline attribution](attribution-w17.json) · [Candidate attribution](attribution-w18.json)

```sh
git switch --detach bcf5215928149c4eaa29dffdf70a0f81acfb08cd
./scripts/fetch-reference-tools.sh
bash bench/build.sh
mkdir -p build/probes build/w18-tools/control
cp tools/bench-build/runner build/probes/w17-runner
cp tools/bench-build/runner.o tools/bench-build/libwebpdecoder.a .lake/build/lib/liblean_x2dwebp_Bench.a .lake/build/lib/liblean_x2dwebp_LeanWebP.a build/w18-tools/control/
git switch --detach a7534b497618f7603e49cf058f4599f214015e72
./scripts/check.sh
./scripts/fetch-reference-tools.sh
python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1
python3 -I bench/run.py quick
python3 -I "$evidence/compare.py" build/probes/w17-runner tools/bench-build/runner build/w18-repeat
python3 -I "$evidence/summarize.py" build/w18-repeat
python3 -I "$evidence/codegen.py"
python3 -I "$evidence/attribution.py" "$evidence"
python3 -I bench/evidence/w17-integration/long-code-envelope.py "$evidence"
```

Set `evidence` to the absolute path to this evidence directory in a checkout of the evidence commit. The original code checkout stays clean throughout timing. The evidence commit can be identified with `git log -1 --diff-filter=A --format=%H -- bench/evidence/w18/README.md`.
