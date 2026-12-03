# W10b skips copied-run insertion for an absent color cache

**Recommend integrating `e96c641`.** W10b reduced texture time **14.1%** against W10 in the primary comparison, **0.9 percentage points short of the 15% target**. The independent fresh-process repeat measured **23.6% less time**, with all 12 triplets exceeding the target. The dedicated individual-call median fell **17.2%**. Texture beat W9 by **20.5%** in the primary and **24.1%** in the repeat. The class-balanced mixed time fell **4.82% versus W10**. Large and tiled retained W10's gains over W9. [All estimates and bootstrap bounds](comparisons.json) · [Primary batches](comparison/mixed.jsonl) · [Independent texture batches](comparison/texture.jsonl)

| Identity | Value |
|---|---|
| Accepted W10 integration base | `b66f9c31ab1120ff0f4f9da576653387f467f352` |
| W9 decoder | `350b44648cbcd4c85ff99934428b6ec7cbc84655` |
| W10 decoder | `2b49d0d936fe505b034b8786045d9ea5678e0086` |
| W10b clean decoder | `e96c6413c458ce64540e8341b51791d9c4b74d62` |
| W9 public SHA-256 | `51502c61deba5c5ea1c532361d81261fea3844ad02de7bf7f890cc61da118f47` |
| W10 public SHA-256 | `5e99cb51467ff315870aaa3f43f612d93af437680511bbbc7ad13e06766b2873` |
| W10b public SHA-256 | `39fa2298db4a6745957df2d95bd640b04f20b33e635e3a120d6ce2603cafc930` |
| Diagnostic public routing control SHA-256 | `5d2b5e8b6056c2c7ebb6170b175d69d63b761b3dc710e2f345a6e1f822ef36f7` |
| Manifest SHA-256 | `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219` |
| Timing host and window | AArch64 CPU 7, Lean 4.36.0, libwebp 1.6.0, 2026-11-24 **03:36:24–03:39:41 UTC** |

## Time across workloads

The clean official quick measured **4.8527× native time** (one-sided 95% upper bound 4.8789×) and **0.1791× frozen time** (upper 0.1799×). W10 measured 5.1575× native and 0.1887× frozen. The same-session public mixed ratios were **0.9518× W10** (0.9497–0.9541) and **0.8879× W9** (0.8858–0.8899). All nine development inputs still exceed native latency. [Official medians, p95s and throughput](score.json) · [Official raw batches](paired.jsonl) · [W10 quick](../w10/score.json)

The 24-round primary put four executables in a per-image randomized four-treatment Williams design, balancing position and immediate predecessor across rounds. The three releases also ran 60 dedicated calls each per fixture, rotating through all six orders. The texture repeat started twelve independent triplets, rotating process startup order and measuring all six run orders once per triplet. Primary intervals resample whole rounds; repeat intervals resample process triplets, with 10,000 draws and 5th–95th percentiles. All 162 official, 864 primary and 216 repeat batches exceeded 100 ms. [Order, seeds and runner identities](comparison/meta.json) · [Direct single-call observations](comparison/latency.jsonl) · [Official singles](single_ns.json)

| Image | W10 / W10b official batch median µs | Primary W10b/W10 (bounds) | W10b/W9 (bounds) | W10/W9 | W10b/native | W10b peak KiB (change) |
|---|---:|---:|---:|---:|---:|---:|
| dev-icon | 18.16 / 18.11 | 0.9919 (0.9869–0.9974) | 0.9945 (0.9845–1.0017) | 1.0026 | 3.03× | 5,264 (+0) |
| dev-large | 20,005.66 / 20,109.98 | 0.9870 (0.9806–0.9944) | 0.7085 (0.7054–0.7117) | 0.7178 | 8.98× | 13,984 (+0) |
| dev-narrow | 35.51 / 33.50 | 0.9269 (0.9208–0.9332) | 0.9357 (0.9312–0.9404) | 1.0095 | 1.68× | 5,200 (+0) |
| dev-noise | 403.83 / 404.32 | 1.0020 (0.9991–1.0053) | 1.0016 (0.9982–1.0052) | 0.9995 | 5.83× | 5,312 (+0) |
| dev-palette | 136.63 / 141.04 | 0.9918 (0.9793–1.0035) | 1.0079 (1.0002–1.0160) | 1.0163 | 6.11× | 5,424 (-16) |
| dev-photo | 3,532.83 / 3,517.66 | 0.9948 (0.9902–0.9994) | 0.9997 (0.9964–1.0034) | 1.0049 | 7.57× | 5,744 (+0) |
| dev-sprite | 90.04 / 75.91 | 0.8728 (0.8693–0.8763) | 0.8738 (0.8686–0.8795) | 1.0011 | 5.34× | 5,280 (-16) |
| dev-texture | 98.87 / 76.15 | 0.8592 (0.8485–0.8715) | 0.7949 (0.7830–0.8073) | 0.9252 | 4.35× | 5,408 (-32) |
| dev-tiled | 7,497.53 / 7,410.94 | 0.9942 (0.9880–0.9998) | 0.7041 (0.7017–0.7062) | 0.7082 | 7.05× | 9,792 (+176) |

| Individual latency, 60 calls | W9 median / p95 µs | W10 median / p95 µs | W10b median / p95 µs | W10b median change vs W10 |
|---|---:|---:|---:|---:|
| dev-icon | 34.916 / 44.250 | 34.334 / 42.125 | 34.812 / 41.875 | +1.4% |
| dev-large | 29,929.708 / 31,413.542 | 21,425.395 / 22,732.542 | 21,256.812 / 22,725.334 | -0.8% |
| dev-narrow | 53.688 / 62.666 | 52.958 / 62.000 | 50.249 / 64.417 | -5.1% |
| dev-sprite | 109.875 / 129.208 | 111.479 / 125.250 | 98.459 / 112.584 | -11.7% |
| dev-texture | 133.875 / 159.917 | 131.917 / 156.458 | 109.292 / 127.500 | -17.2% |
| dev-tiled | 11,372.709 / 11,953.334 | 8,012.563 / 8,552.458 | 7,957.250 / 8,665.208 | -0.7% |

Large and tiled took **29.2% and 29.6% less time than W9** in the same session. Both were slightly faster than W10 in the direct batches and individual medians. The only positive (slower) primary W10b/W10 point estimate was noise at +0.2%, with an interval spanning parity. Icon's individual median rose 1.4%, although its direct batch ratio was 0.9919. Unpacked palette measured 0.8% slower than W9 and 0.8% faster than W10, with the latter interval spanning parity. The independent process repeat covered texture only. Peak tiled RSS rose 176 KiB in the official session with identical allocation counts and requested bytes. Other process peaks differed by at most 32 KiB. [All scores](comparisons.json) · [Process RSS](score.json) · [Allocation profiles](profile.json)

## Texture across independent processes

| Texture ratio | Primary (round bounds) | Fresh processes (cluster bounds) | Range of 12 fresh triplet estimates |
|---|---:|---:|---:|
| W10b / W10 | 0.8592 (0.8485–0.8715) | 0.7636 (0.7548–0.7726) | 0.7250–0.8035 |
| W10b / W9 | 0.7949 (0.7830–0.8073) | 0.7586 (0.7445–0.7725) | 0.7067–0.7986 |
| W10 / W9 | 0.9252 (0.9147–0.9356) | 0.9934 (0.9769–1.0102) | 0.9325–1.0438 |

The earlier W10 worker reported 3.7% and 4.1% slower texture; the dispatcher's single-session recheck found 13.6% faster. Its 12 independently started process pairs yielded 0.9904× (0.9687–1.0125). Our separate fresh-triplet estimate of 0.9934× likewise spans parity. Within-session intervals omit between-process variation, so an isolated W10/W9 comparison cannot establish a persistent change on texture. In contrast, W10b beat both releases in every fresh triplet. These observations quantify process variation without identifying a particular OS or code-layout cause. [Earlier W10 worker](../w10/README.md) · [Dispatcher’s process repeat](../w10-integration/texture-processes/score.json) · [W10b process-level estimates](comparisons.json)

## Scalar dispatch and copy-branch control

A fourth, proved executable used W10b's specialized scalar routing and shared run-update call sites, with W10's full forward scan re-enabled for absent caches. Its 176 tests and 28 manifest records passed. Against W10 this **routing-only control** took 1.0503× on texture (1.0403–1.0612) and 0.9996× mixed (0.9978–1.0015). Against that control, W10b took **0.8180× texture** (0.8091–0.8272) and **0.9522× mixed** (0.9505–0.9539). Thus the shortcut saved 18.2% texture time with matching routing, while the route/control contrast offset part of that gain in the primary process set. This fourth binary also changes code generation and layout; the route/control difference is a whole-binary measurement. On the same host W10b and the control each had 3,895,123 executable text bytes, with different function sizes and addresses. The control was measured in the primary session only. [Control source recipe](route-control.py) · [Control identity](route-identity.json) · [Control build](route-build.log) · [Control validation](route-validation.json)

An untimed diagnostic link recorded both arms of the generated post-copy guard and emitted byte-identical PAMs for all nine development images. Texture skipped 28 scans covering 20,468 copied pixels. Sprite skipped 10 covering 9,346. Narrow skipped three covering 1,791. Photo skipped 168 runs (3,533 pixels) in the prepared multi-group loop and 362 scalar runs (2,402 pixels). Large and tiled each retained all present-cache top-level scans: 1,104 runs / 786,156 pixels and 2,349 / 131,647 respectively. Their absent-cache sub-images still skipped 163 / 9,084 and 79 / 891. Icon and unpacked palette continued to scan every present-cache copy. Noise produced no copy in its single-group loop. A separate eligible single-group probe at the exact setup thresholds took the absent branch once, copied four overlapping pixels, preserved the unconsumed cursor and kept the expected output suffix. These are event counts from a separate executable in pixel-output mode, outside release timing. [Per-path counters and generated symbols](trace-counts.json) · [Instrumentation](trace.py) · [Single-group probe](SingleGroup.lean) · [Probe result](single-trace.json)

## Executable and equivalence

W10 delegated the cache-absent, untiled scalar path to the frozen pixel loop. Its copy branch traversed the completed pixels even though the cache could hold no entries. W10b uses the existing specialized scalar loop for those streams as well as the previous tiled/cached cases. It accepts a run-update function, so the same fast update serves the scalar, W4 single-group and W7/W10 multi-group loops. A valid copy still completes first. If the slot count is zero, the update returns the incoming cache. A positive slot count invokes W10’s forward scan and W3 hash insertion on the completed vector. The three call sites specialize to a single guard per copy. [Scalar implementation](../../../LeanWebP/Decoder/Fast/Pixels.lean) · [Single-group call site](../../../LeanWebP/Decoder/Fast/LookupPixels.lean) · [Multi-group call site](../../../LeanWebP/Decoder/Fast/MultiLookup.lean)

`Fast.Pixels.insertRun_zero_eq` proves that the complete reference update returns precisely the supplied `ColorCache 0`, for every vector, start, count and valid endpoint. The induction retains even an arbitrary admissible hash width. `Fast.Pixels.insertRun_eq_ref` proves the shared executable update equals reference insertion for every cache size. Function substitution in `Fast.Pixels.decodePixels_eq_ref` covers all initial caches, pixels, selectors, cursors and positions. The two prepared-loop equivalences use the same update proof, and the previously established `LeanWebP.decode_eq_ref` covers every configuration, file and error payload. [Proof audit list](../../../scripts/axioms.lean) · [Public entry](../../../LeanWebP/Decoder/Decode.lean)

The three new tests cover a noncanonical zero-slot cache with hash width 19, a zero-length run at the end of the vector and a partial present-cache update with colliding pixels. Existing cases exercise completed overlapping runs, bounded-reader tails, invalid copy endpoints, group reselection and errors. Lean LSP checked both modified decoder files and the test file and discharged the last scalar proof goal. The release check passed 176 unit tests, the 14 reference graph hashes, 34 release modules and 97 named axiom reports. All 28 manifest records passed (17 exact PAMs and 11 refusal records), and pinned libwebp 1.3.2 matched 1,000/1,000 independent seeded cases. [Project check](proofs.log) · [Manifest validation](validation.json) · [Seeded conformance](conformance-1000.log)

No buffer, table or scratch space is added. The W8 selector, W9 transform chain, W10 allocation gate and logical reader bounds remain in the same source graph. Actual packed table payload remains bounded at 40,960 bytes for a prepared multi-group image. The cached plan retains at most 80 groups and builds one table at a time, with a 6,144-byte peak of temporary element storage on this host. The sole prepared group has a 2,560-byte payload ceiling. [W10 memory proof and setup](../w10/README.md)

## Profiled opportunity

Before timing the candidate, attribution of W10 stacks found 236/975 texture samples under the affected post-copy insertion, all in the untiled scalar path. Sprite had 112/974 (108 top level, four sub-image), narrow had 75/1,033 (65 top level, ten sub-image), and photo had one absent sub-image sample. Neither prepared path had an absent insertion sample in these profiles. The 93 large and 38 tiled insertion samples in W10 were in the **present** multi-group path. Icon and unpacked palette also had present-cache scans. The estimated ideal speedup on W10 was **1.3194× texture, 1.1299× sprite, 1.0783× narrow and 1.0613× mixed**. The estimate removes the observed inclusive costs, geometrically combining images within each class and the eight classes. W3’s isolated prototype gave 0.7407× texture and 0.9468× mixed. [W10 counts and ceilings](ceiling-w10.json) · [W3 trial](../component-trials/w3-lz-independent.tar.gz)

W10b found zero samples in absent-cache run insertion on all nine images. Present-cache scans remained observable on icon, large, unpacked palette and tiled. All per-image allocation counts and requested-byte totals matched W10 exactly at the two wrapped allocator entry points. [W10b scan samples](ceiling-w10b.json) · [W10b allocation counts](profile.json) · [W10 allocation counts](../w10/profile.json)

## Next experiment

P20 remains actionable on the shared prepared multi-group loop. The W10b profile gives **1.3511× mixed** as the ideal speedup if the whole prepared loop disappeared. The narrower lookup-and-selection subset has a **1.0743× mixed** ceiling. On the P17 projection, reusing a word reservoir across prepared tokens and borrowing the selected group reduced photo time by 30.5%, large by 26.1%, tiled by 37.7% and mixed by 9.7%. Test at least 20% lower photo latency, 15% lower large and tiled latency and 4% lower mixed time against W10b. Include fresh texture processes as a bypass control. [Current stage shares and ceilings](attribution-w10b.json) · [P20 trial](../component-trials/p20-reservoir.tar.gz)

## Reproduction

Save the public W9 and W10 runners before rebuilding. From the W10b source commit, run the release checks and the official quick. The evidence scripts can be invoked from an external checkout of this evidence commit to retain a clean source worktree for the quick. The route-only control builds from the exact W10b Git object; its code replaces the guarded helper with W10’s unguarded insertion and substitutes the corresponding proof. All timing directories must be fresh.

```sh
./scripts/check.sh
./scripts/fetch-reference-tools.sh
python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1
python3 -I bench/run.py quick
python3 -I bench/evidence/w10b/route-control.py
python3 -I bench/evidence/w10b/compare.py build/probes/w9-runner build/probes/w10-runner tools/bench-build/runner build/w10b-route/runner build/w10b-comparison
python3 -I bench/evidence/w10b/summarize.py build/w10b-comparison
python3 -I bench/evidence/w10b/trace.py
python3 -I bench/evidence/w10b/ceiling.py bench/evidence/w10
python3 -I bench/evidence/w10b/ceiling.py bench/evidence/w10b
python3 -I bench/evidence/w10/attribution.py bench/evidence/w10b
```

Resolve the evidence revision with `git log -1 --format=%H --diff-filter=A -- bench/evidence/w10b/README.md`. [Release build](build.log) · [Pinned conformance tools](conformance-build.log)
