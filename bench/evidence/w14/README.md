# W14 decodes prefix descriptions with a bounded word reservoir

**Recommend integrating `81da876`.** W14 reduced icon batch time **36.93%** and class-balanced mixed time **10.34%** against the saved W13 runner. Both targets passed, including the one-sided 95% upper bounds. Independent process pairs reproduced both improvements, with icon at **0.62305 (0.62137–0.62459)** and mixed at **0.88404 (0.88062–0.88722)**. The separate individual icon median fell from **26.271 to 18.000 µs**, a ratio of **0.68517 (0.65953–0.70580)**. [Paired, individual and fresh-process estimates](comparison.json)

| Identity | Value |
| --- | --- |
| Accepted W13 integration | `fed73e811922d2aad955c96108856247415c9410` |
| W13 decoder | `b940601d503d91408a7409f296ab30130659df03` |
| W14 clean source | `81da8765b353c975e7f5a7e44e6c3cf38b3b3124` |
| W13 public runner SHA-256 | `1d724e4b8373275d7b2dfd717fe5306d34f68d68e11b3e54a171c7fcd2f9275b` |
| W14 public runner SHA-256 | `4e12337b1299e8f8e09dc604739e74729e34e8581a7bbf2830053962054f0daa` |
| Icon input SHA-256 | `206cb5a3a9307526e16776c52839c7bb74fb284dfb6bfe2b78f3391f0b3be8ad` |
| Manifest SHA-256 | `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219` |
| Exclusive CPU7 window | 2026-11-24 04:44:22 UTC – 2026-11-24 04:47:40 UTC |

## Elapsed time

The predeclared targets were **20% less icon batch time and 5% less class-balanced mixed time** than the exact saved W13 runner. Before the W14 build, the independent W13 profile reproduced an ideal **1.178237×** mixed speedup ceiling for removing the prefix-description reader outside generic descriptor construction. Icon contributed 462/1009 samples and narrow 259/1001. The W13 worker sweep had 475/1,017 and 223/983, with a 1.1717× ceiling. The isolated P23 trial on the P17 projection reduced icon time 38.6% and mixed time 12.3%. [Independent W13 sweep](../w13-integration/quick.tar.gz) · [Worker sweep](../w13/attribution-w13.json) · [P23 trial](../component-trials/p23-prefix-reservoir.tar.gz)

The W14 narrow development fixture measured **0.89725× native elapsed time**. The other eight development inputs remained slower than native; this session measures development performance only. The clean fixed quick measured **3.52028× native** (one-sided 95% upper 3.53867×) and **0.12673× frozen** (upper 0.12738×). The independent W13 quick measured 3.98170× native (upper 3.99081×). Same-window mixed W14/W13 time was **0.89663 (0.89488–0.89851)**, with an independent fresh-process estimate of **0.88404 (0.88062–0.88722)**. The equal-weight palette class (unpacked palette and tiled) took 0.96182 (0.95907–0.96475). [Official score and throughput](score.json) · [Official batches](paired.jsonl) · [Bootstrap results](comparison.json)

| Input | W14/W13 batches (5th–95th) | W14/W13 fresh processes (5th–95th) | W13 median / p95 µs | W14 median / p95 µs | W14/native |
| --- | --- | --- | --- | --- | --- |
| dev-icon | 0.63068 (0.62765–0.63380) | 0.62305 (0.62137–0.62459) | 26.27 / 29.00 | 18.00 / 22.25 | 1.528 |
| dev-large | 0.99726 (0.99362–1.00088) | 0.97530 (0.96394–0.98658) | 15,324.19 / 15,640.08 | 15,562.04 / 15,999.29 | 6.890 |
| dev-narrow | 0.82638 (0.82442–0.82838) | 0.81847 (0.81464–0.82272) | 32.62 / 40.00 | 27.48 / 34.33 | 0.897 |
| dev-noise | 0.98588 (0.98214–0.99050) | 0.97556 (0.97054–0.98080) | 426.35 / 457.83 | 418.96 / 441.25 | 5.944 |
| dev-palette | 0.94443 (0.93979–0.94912) | 0.92245 (0.91112–0.93372) | 145.90 / 164.71 | 135.31 / 161.67 | 5.371 |
| dev-photo | 0.97741 (0.97493–0.98033) | 0.96999 (0.96475–0.97439) | 2,481.12 / 2,559.33 | 2,427.79 / 2,511.67 | 5.230 |
| dev-sprite | 0.93934 (0.93518–0.94419) | 0.91265 (0.90636–0.91849) | 77.10 / 87.58 | 71.48 / 86.42 | 4.474 |
| dev-texture | 0.92323 (0.91196–0.93543) | 0.91607 (0.88040–0.95261) | 83.46 / 99.75 | 75.48 / 87.04 | 3.717 |
| dev-tiled | 0.97953 (0.97711–0.98241) | 0.97448 (0.97222–0.97691) | 4,645.62 / 4,866.79 | 4,516.12 / 4,801.21 | 4.339 |

All nine primary batch point estimates were below one. Large was closest to parity at **0.99726×** (0.99362–1.00088); its individual median was **1.55% slower** (15,324.19 → 15,562.04 µs) and its individual p95 rose from 15,640.08 to 15,999.29 µs. The large fresh-process **batch** ratio was **0.97530×** (0.96394–0.98658). The fresh runs measured batches and therefore do not resolve the individual-latency difference. All nine fresh batch upper bounds were below parity.

W13’s noise regression did not grow: against exact W13, W14 took **0.98588×** on noise in the primary and **0.97556×** in the repeat. Texture took **0.92323×** and **0.91607×**, respectively. Narrow’s ratios were **0.82638×** and **0.81847×**. No primary or fresh batch input regressed. The held-out cases contributed correctness checks only.

The direct comparison used 24 paired rounds per input, alternating engine order with a randomized starting order and reshuffling the images each round. Each engine also executed 60 individual calls per image. A separate eight independently started process pairs per image ran four alternating rounds each, with startup order balanced. Bootstrap intervals use 10,000 draws and resample complete rounds, or process pairs for the repeat. The icon individual median ratio specifically resamples the 60 paired single-call rounds. All 162 official, 432 direct and 576 repeat batches met the 100 ms minimum. [Order, seeds, fingerprints](comparison/meta.json) · [Raw paired batches](comparison/mixed.jsonl) · [1,080 individual calls](comparison/latency.jsonl) · [Fresh-process batches](comparison/repeat.jsonl)

## Word reader and proof

The form flag and short header fields use `SmallBits.read`. For widths up to eight and a valid logical byte pair it masks the in-window bits and advances by exactly the requested width. Otherwise it uses `BitReader.readBits`, including zero width and short valid reads. Simple headers still construct W12’s direct descriptors. In normal headers the ordered three-bit code lengths can share one word. Both normal descriptor builds still use W13’s fused builder.

The length reader validates the optional token budget before preallocating a zeroed destination. A token starts at a consumed offset no larger than 40 in an eight-byte word gathered inside the logical chunk; its canonical symbol uses at most eight bits and its repeat field at most seven more. Each successful token reduces the budget, including zero-width singletons. A literal writes one slot. Repeats use the previous nonzero length where required, skip already-zero slots for zero runs and validate the entire run before updating the destination. A long canonical miss replays at the first bit of that token. Refill uses the current logical cursor and checks its eighth byte before loading. An insufficient window transfers the completed prefix and exact cursor to the scalar loop. [Length reader](../../../LeanWebP/Decoder/Fast/LengthReservoir.lean) · [Canonical lookahead](../../../LeanWebP/Decoder/Lookup8.lean)

`SmallBits.read_eq` is unconditional on width and window. Its masked-field proof checks all 256 possible byte values and widths 0–8 by kernel reduction. `Lookup8.lengthKey_sound` and `Fast.LengthReservoir.readField` relate hits and repeat fields to the original reader. `Fast.LengthReservoir.wordLoop_eq` covers every valid reader, reservoir, prior nonzero length, token budget, output prefix and destination vector satisfying the padded-prefix invariant. It proves equality of exact failures or completed vector and cursor. `Fast.LengthReservoir.readLengths_eq` covers every abstract code, natural alphabet size and input reader. `Fast.CodeLengths.readOrdered_eq_ref` relates field order and malformed indices. `Fast.CodeLengths.readPrefixCode_eq_ref` and `LeanWebP.decode_eq_ref` transfer these results through code validation and the public entry. The sealed reference graph passed its source-hash audit. The public entry still checks image size before decoding the image data. [Axiom list](../../../scripts/axioms.lean) · [Release check](release-check.log)

Unit cases exercise a previous length carried across a word refill and 28 zero literals, long-code replay, logical tails with physical bytes still present, optional budgets, exact repeat-overrun and budget-error text, and a final flag bit followed by four zero-bit singletons. Separate finite differential checks compare successful values and all logical cursor fields or the exact error constructor and payload. The matrix covered 8,064 field reads at widths 0–17, 2,688 complete prefix headers, 16,128 length descriptions on singleton and canonical codes, and eight admission-boundary cases at alphabets 2,327, 2,328, 2,329 and 4,096. Offsets 0–7 and logical spans 1, 2, 3, 7, 8, 9, 16 and 31 bytes were tested with seven physical data patterns. This is finite regression coverage; the all-input proof also covers cases outside that matrix. [Generator](Finite.lean) · [Observed finite results](finite.log)

## Workspace, generated code and allocation

The generated C has four back-edges and zero direct self-calls. The eight-byte word and bounded offset are carried by the loop, independent of image size and group count. On entry a fast output vector is allocated only if eight logical bytes fit and the alphabet is at most `256 + 24 + 2^11 = 2,328`. It has at most **18,624 bytes of element payload** on this AArch64 host (18,648 bytes including its array header). It becomes the descriptor builder’s ordinary length vector. The 19 ordered fields occupy at most 152 element bytes in their separate parsing phase. The fast canonical walk uses zero new lookup tables. Its result packs a width of 0–8 and an alphabet-19 symbol into an immediate natural. Hot-path repeat filling reuses the existing destination and has no run-sized temporary. The already-proved W13 builder workspace and the 40,960-byte pixel table bound apply to their respective later phases.

A scalar fallback from the reservoir can temporarily extract its completed prefix, append a repeat of up to 138 slots and pad the result; the prefix and padded result each have length at most n on this guarded path. Live array storage including growth is O(n + 138), with n ≤ 2,328 for mid-reservoir fallback. Abstract callers above the cap take the original scalar path before speculative vector allocation. They retain the original alphabet-dependent output costs. Whole-process RSS and the wrapped allocation counts below measure different properties from these live logical bounds.

The release C carries the word as `uint64_t`, loops back on successful tokens and refills, and calls the canonical scan directly. It writes literal lengths using a checked array update compiled to `lean_array_fset`. The numerical admission check precedes allocation. A separately instrumented release object records dispatch and token events during one public decode per development image and verifies the resulting PAM hashes. [Control-flow and object fingerprints](codegen.json) · [Generated reservoir C](LengthReservoir.c.gz) · [Generated public prefix parser](CodeLengths.c.gz) · [Untimed counters](events.json)

| Image | Word entries | Scalar entries | Word literals | Word repeats | Word refills | Short-tail transfers | Long-code misses |
| --- | --- | --- | --- | --- | --- | --- | --- |
| dev-icon | 3 | 0 | 20 | 19 | 4 | 0 | 0 |
| dev-large | 34 | 0 | 902 | 1,004 | 201 | 0 | 0 |
| dev-narrow | 3 | 0 | 9 | 9 | 0 | 0 | 0 |
| dev-noise | 3 | 0 | 141 | 114 | 15 | 0 | 0 |
| dev-palette | 4 | 0 | 54 | 40 | 8 | 0 | 0 |
| dev-photo | 20 | 0 | 677 | 275 | 89 | 0 | 0 |
| dev-sprite | 3 | 0 | 14 | 14 | 2 | 0 | 0 |
| dev-texture | 4 | 0 | 30 | 38 | 6 | 0 | 0 |
| dev-tiled | 40 | 0 | 449 | 364 | 64 | 0 | 0 |

| Image | W13 → W14 allocation calls | W13 → W14 requested bytes | W13 → W14 peak RSS KiB |
| --- | --- | --- | --- |
| dev-icon | 1,529 → 759 | 30,432 → 15,032 | 5,424 → 5,360 |
| dev-large | 106,910 → 81,584 | 2,326,400 → 1,819,880 | 14,128 → 14,096 |
| dev-narrow | 882 → 398 | 18,136 → 8,456 | 5,328 → 5,344 |
| dev-noise | 71,067 → 69,059 | 1,414,408 → 1,374,248 | 5,440 → 5,504 |
| dev-palette | 6,420 → 5,092 | 127,208 → 100,648 | 5,568 → 5,552 |
| dev-photo | 203,045 → 190,715 | 4,127,808 → 3,881,208 | 5,888 → 5,856 |
| dev-sprite | 1,295 → 651 | 26,504 → 13,624 | 5,456 → 5,424 |
| dev-texture | 2,757 → 1,621 | 54,928 → 32,208 | 5,568 → 5,568 |
| dev-tiled | 97,170 → 83,014 | 2,256,136 → 1,973,016 | 9,744 → 9,728 |

The tracing object saw 114 normal length descriptions across the nine development inputs. All 114 entered the reservoir, which decoded 2,296 literal lengths and 1,877 repeat tokens and refilled 389 times. No development description needed scalar replay or a short-tail transfer. The directed and finite cases exercise those fallbacks independently. All nine measured PAMs were byte-identical to the saved validation hashes. Lean LSP checked all five touched decoder and test modules and closed the final public parser equality. The pinned release passed 230 unit checks and all 117 axiom reports across 40 modules. All 28 manifest cases passed (17 exact PAMs and 11 refusal records), and pinned libwebp 1.3.2 matched all 1,000 seeded cases. [LSP diagnostics](lsp.json) · [Completed public parser proof](public-link.json) · [Strict checks](release-check.log) · [Conformance](conformance-1000.log)

Wrapped allocation calls and requested bytes fell on every measured image. Icon dropped from 1,529 to 759 calls and narrow from 882 to 398. In total, one decode of each image used 58,182 fewer calls and 1,163,640 fewer requested bytes across the two wrapped allocator entry points. Per-image peak RSS shifted between −64 and +64 KiB. RSS includes executable pages, runtime state and decoded image storage. [Allocator profiles](profile.json) · [Integrated baseline](../w13-integration/quick.tar.gz)

## Remaining profile and next experiment

| Exclusive sample category | W13 class-balanced share | W14 class-balanced share |
| --- | --- | --- |
| inverse transforms | 28.27% | 30.75% |
| symbol and bit operations | 16.76% | 19.86% |
| pixel loop remainder | 16.11% | 16.05% |
| LZ copy and run-cache update | 12.91% | 14.89% |
| prefix setup | 18.35% | 10.88% |
| other | 4.08% | 4.00% |
| table setup | 2.38% | 2.33% |
| cache operations | 0.94% | 1.04% |
| group selection | 0.19% | 0.21% |

**Next measured candidate: P11’s shared literal lookahead on the single-group pixel loop.** W14 spent **878/1,003 dev-noise samples** in that loop, giving an ideal mixed speedup of **1.2973×** for the entire loop. Of these, **369 samples** had a separate lookup-decoder frame, giving a narrower **1.0590×** mixed ceiling. P11 previously reduced noise time to 0.6877× and mixed time to 0.9587×. Test that change against the exact W14 predecessor, targeting at least 20% lower noise batch time and 3% lower mixed time. Include independent noise, photo and narrow rechecks: the latter two slowed in the isolated P11 run. P18’s single-group literal bursts and P33’s continuation on a long channel are measured follow-ups with further prerequisites. [P11](../component-trials/p11-bulk.tar.gz) · [P18](../component-trials/p18-literal-burst.tar.gz) · [P33](../component-trials/p33-burst-wide.tar.gz)

The competing predictor loop accounts for **681/999 sprite**, **310/1,016 narrow** and **298/1,035 large** samples, with a **1.2792×** ideal mixed ceiling. P28 cut mixed time by 6.20% on the P25 projection; revalidating its interaction with other predictor changes is a separate experiment. Prefix reading outside the generic builder has fallen to **155/997 icon** and **93/1,016 narrow** samples, with a **1.0444×** mixed ceiling. The generic builder’s ceiling is 1.0747×. The 1.5592× ceiling for all inverse transforms spans several different operations. These ceilings assume removal of all included work, a stronger intervention than any of the candidate patches. [Predictor spans](../component-trials/p28-predictor-spans.tar.gz) · [W14 attribution](attribution-w14.json)

Each inclusive ceiling removes that frame’s inclusive sample fraction from each development image, geometrically averages images within class and equally weights the eight classes. The inclusive scopes overlap. The stage table assigns each sample once. [Predecessor attribution](attribution-w13.json) · [Candidate attribution](attribution-w14.json) · [Classifier](attribution.py)

## Reproduction

Save the W13 public runner from the accepted integration checkout. On clean W14 source, provide an external evidence checkout via `$W14_EVIDENCE`. The official quick rebuilds the native/frozen/public harness and checks the corpus. Use fresh output directories. To reproduce the independent W13 ceiling, unpack its integration quick archive and pass its root to `bench/evidence/w13/attribution.py`. The W14 classifier additionally recognizes the newly compiled reservoir functions. [Release checks](release-check.log) · [Manifest validation](validation.json) · [Seeded conformance](conformance-1000.log) · [Compiler, inputs and run identity](run.json)

```sh
./scripts/check.sh
lake env lean --run "$W14_EVIDENCE/Finite.lean"
./scripts/fetch-reference-tools.sh
python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1
python3 -I bench/run.py quick
python3 -I "$W14_EVIDENCE/compare.py" build/probes/w13-runner tools/bench-build/runner build/w14-comparison
python3 -I "$W14_EVIDENCE/summarize.py" build/w14-comparison
python3 -I "$W14_EVIDENCE/codegen.py"
python3 -I "$W14_EVIDENCE/attribution.py" "$W14_EVIDENCE"
```

Resolve the evidence revision with `git log -1 --diff-filter=A --format=%H -- bench/evidence/w14/README.md`.
