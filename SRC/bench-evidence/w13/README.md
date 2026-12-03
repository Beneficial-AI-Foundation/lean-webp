# W13 builds normal prefix descriptors in one scan of the length vector

**Recommend integrating `b940601` with the noise regression recorded.** Against the exact W12 runner, icon took **0.85782×** elapsed time in counterbalanced batches (0.85437–0.86216) and **0.85791×** across independent process pairs (0.85216–0.86380). Mixed time took **0.96362×** (0.96194–0.96530), or 3.64% less. Both throughput comparisons passed their thresholds. The dedicated individual icon median fell from 27.729 to 25.750 µs, **0.92863×** (0.90171–0.95149, bootstrapped over 60 paired individual rounds). That 7.14% reduction fell **2.86 percentage points short** of the 10% icon latency target. The official individual medians from the two separate quick sessions were 22.708 and 19.084 µs; the same-session single-call comparison provides the direct test. [All estimates](comparison.json)

| Identity | Value |
| --- | --- |
| Accepted W12 integration | `605c8d781a009891718d9625389cea9cae552172` |
| W12 decoder | `c50c76791ef619ef9c7149a6694be1143ff83e07` |
| W13 clean source | `b940601d503d91408a7409f296ab30130659df03` |
| W12 public SHA-256 | `ebc478fe77e2f1d859ab5d1ed561222697ca219d762b39b59b69f2aa8adaad2a` |
| W13 public SHA-256 | `1d724e4b8373275d7b2dfd717fe5306d34f68d68e11b3e54a171c7fcd2f9275b` |
| Target dev-icon.webp SHA-256 | `206cb5a3a9307526e16776c52839c7bb74fb284dfb6bfe2b78f3391f0b3be8ad` |
| Fixed manifest SHA-256 | `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219` |
| Exclusive CPU7 time | 2026-11-24 04:27:45 UTC – 2026-11-24 04:31:00 UTC |

## Elapsed time

Before timing, the independent W12 sweep gave **282/1,007 icon** and **155/994 narrow** samples in the generic builder. Removing those frames on every development image gives an ideal **1.093593× mixed speedup**. The earlier W12 worker sweep gave 256/998, 162/1,006 and 1.097511×. P16 on W5+P9 had reduced icon individual median by 14.51% and mixed time by 3.60%. W13 targeted at least **10% lower icon latency and 2.5% lower mixed time** against the saved W12 public runner. [Integrated W12 stacks and timings](../w12-integration/quick.tar.gz) · [Independent baseline attribution](attribution-w12.json) · [Earlier trial](../component-trials/p16-fused.tar.gz)

The official clean quick took **3.95911× native** (one-sided 95% upper 3.96559×), compared with the accepted W12 quick’s 4.11986× (upper 4.12783×). W13 took **0.14259× frozen** (upper 0.14316×). The direct mixed ratio was **0.96362 (0.96194–0.96530)** and the fresh-process mixed ratio was **0.96118 (0.95834–0.96417)**. The two palette inputs have equal weights within their workload class, which took 1.00174 (0.99802–1.00537) W13/W12. [Official times and throughput](score.json) · [Raw official batches](paired.jsonl) · [Paired and fresh estimates](comparison.json)

| Image | W13/W12 paired (5th–95th) | W13/W12 fresh (5th–95th) | W12 median / p95 µs | W13 median / p95 µs | W13/native |
| --- | --- | --- | --- | --- | --- |
| dev-icon | 0.85782 (0.85437–0.86216) | 0.85791 (0.85216–0.86380) | 27.73 / 31.17 | 25.75 / 30.12 | 2.475 |
| dev-large | 0.99404 (0.99158–0.99641) | 0.98425 (0.97734–0.99199) | 15,384.54 / 16,647.38 | 15,466.10 / 16,103.04 | 6.941 |
| dev-narrow | 0.90249 (0.89664–0.90868) | 0.91934 (0.91403–0.92455) | 34.04 / 40.33 | 31.67 / 37.04 | 1.074 |
| dev-noise | 1.01585 (1.01273–1.01883) | 1.01362 (1.01055–1.01643) | 422.02 / 449.04 | 423.27 / 460.96 | 6.109 |
| dev-palette | 1.01178 (1.00465–1.01889) | 0.97570 (0.96097–0.99129) | 145.08 / 173.54 | 152.02 / 170.83 | 5.746 |
| dev-photo | 0.97904 (0.97718–0.98086) | 0.98342 (0.98130–0.98578) | 2,545.81 / 2,629.12 | 2,480.27 / 2,577.83 | 5.356 |
| dev-sprite | 0.95788 (0.95411–0.96195) | 0.97644 (0.96694–0.98844) | 81.31 / 92.54 | 78.04 / 89.92 | 4.816 |
| dev-texture | 1.01226 (1.00386–1.02064) | 0.97953 (0.96494–0.99333) | 83.67 / 97.75 | 93.21 / 109.88 | 4.149 |
| dev-tiled | 0.99179 (0.98994–0.99350) | 0.99305 (0.99013–0.99612) | 4,665.23 / 4,885.67 | 4,635.12 / 4,832.04 | 4.361 |

**Noise regressed reproducibly:** +1.59% in primary batches and +1.36% across fresh process pairs. The isolated P16 trial had also reported +2.35%. W13’s six noise builder calls include three alphabets with 256 coded symbols each. Those dense descriptors reach an output capacity of 510 slots, whereas icon’s largest output capacity is 14. Noise’s sampled generic-builder share rose from 14/992 on W12 to 27/991 on W13. Staging and flattening dense buckets is a plausible cost; the samples do not separate it from executable layout. The single-group pixel loop still dominates noise. Unpacked palette and texture slowed 1.18% and 1.23% in the primary batches but sped up 2.43% and 2.05% in fresh processes. Their individual medians were also slower in the primary session, especially texture (+11.40%). Large, photo and tiled retained improvements in both batch comparisons. Narrow’s reductions were 9.75% primary and 8.07% fresh.

Each image ran in both orders equally often across 24 direct rounds, with per-round fixture shuffling. Both engines executed 60 individual decodes per image. The repeat started eight independent process pairs per image, balanced process startup order, and ran four alternating rounds per process pair. Intervals use the 5th and 95th percentiles of 10,000 bootstrap draws, resampling rounds for primary and process pairs for repeat. All 162 official, 432 direct and 576 repeat batches met the 100 ms minimum. [Configuration](comparison/meta.json) · [Direct](comparison/mixed.jsonl) · [1,080 individual latencies](comparison/latency.jsonl) · [72 independent process pairs](comparison/repeat.jsonl)

## Correctness and memory

The scanner reads the validated alphabet in symbol-index order. A zero length increments a scalar; lengths 1–15 append the symbol to the corresponding bucket. A longer length returns the frozen invalid-length error immediately. Bucket sizes reconstruct the 15 positive counts. The existing Kraft calculation precedes flattening in ascending length order, preserving both overfull payloads and precedence even when an invalid length follows an overfull prefix. Empty, single and incomplete checks and the canonical descriptor follow the frozen builder.

`Fast.FusedBuilder.scan_counts_order` proves that every successful scan from empty buckets yields the complete frozen histogram, including slot zero, and exact stable canonical order. `Fast.FusedBuilder.scan_size` proves conservation for arbitrary starting position, zero count and populated buckets. Each remaining validated input adds exactly one zero or one symbol entry. Starting empty, the number of positive entries is **k = n − zeros ≤ n**. `Fast.FusedBuilder.build_eq_ref` proves the entire constructor or error payload for every length vector and every alphabet. The public path composes through `Fast.PrefixCode.build_eq_ref`, `Fast.CodeLengths.readPrefixCode_eq_ref` and `LeanWebP.decode_eq_ref`. Lean LSP checked the three modified Lean modules and the final constructor equality. [Implementation and proofs](../../../LeanWebP/Decoder/Fast/FusedBuilder.lean) · [Axiom list](../../../scripts/axioms.lean)

The release C contains one scan call and two tail back-edges. Its loop has no recursive call and reaches neither the proof-only collection function nor a second length-vector pass. The append helper swaps a bucket out before pushing, then puts it back. The emitted code computes the 16 counts, checks Kraft and flattens the positive buckets by at most 15 array appends. The length vector produced by the parser is the original input allocation. W12 simple headers bypass this builder; W11’s prepared tables, logical reader window and preallocation checks retain their existing paths. [Actual release C](FusedBuilder.c.gz) · [Object and control-flow checks](codegen.json)

**Live storage bound.** The scan owns a 16-slot outer vector, at most 15 nonempty symbol buckets storing k logical entries, and its scalar index and zero count. A malformed vector may accumulate buckets before a later invalid length, still within n. The final counts have 16 slots; flatten assembles at most k output symbols. At a flatten append, the buckets, an already flattened suffix, the destination and a transient growth copy each hold at most k symbols. On the pinned AArch64 runtime a unique full buffer grows to twice its old capacity plus two. Shared pushes expand only when capacity is at most twice the old size. Starting empty, capacity is therefore at most four times logical size after a push, even for a shared bucket. This gives a conservative **16k + O(16) pointer slots** for live additional array payload, including growth copies and output; the existing input has n more logical slots. Recursion over buckets has depth at most 16. Public alphabets are bounded by 2,328, so the variable part is at most 37,248 eight-byte slots (297,984 bytes) and indices fit immediate Nats. The bound is on live objects, not cumulative allocation or RSS. On arbitrary mathematical alphabets, boxed large naturals can additionally require space proportional to their bit lengths. [Linked array growth and append disassembly](array-runtime.txt)

| Image | Builder calls | Max n | Max k | Max bucket capacity sum | Max output capacity | Allocation calls W12 → W13 | Requested bytes W12 → W13 | Peak RSS KiB W12 → W13 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| dev-icon | 6 | 284 | 14 | 18 | 14 | 1,523 → 1,529 | 30,336 → 30,432 | 5,328 → 5,408 |
| dev-large | 68 | 1304 | 375 | 632 | 510 | 106,841 → 106,910 | 2,325,288 → 2,326,400 | 14,064 → 14,128 |
| dev-narrow | 6 | 280 | 4 | 6 | 6 | 876 → 882 | 18,040 → 18,136 | 5,264 → 5,312 |
| dev-noise | 6 | 280 | 256 | 298 | 510 | 71,061 → 71,067 | 1,414,312 → 1,414,408 | 5,360 → 5,440 |
| dev-palette | 8 | 296 | 39 | 52 | 62 | 6,412 → 6,420 | 127,080 → 127,208 | 5,504 → 5,568 |
| dev-photo | 40 | 280 | 251 | 352 | 254 | 203,005 → 203,045 | 4,127,168 → 4,127,808 | 5,840 → 5,872 |
| dev-sprite | 6 | 280 | 11 | 14 | 14 | 1,289 → 1,295 | 26,408 → 26,504 | 5,376 → 5,424 |
| dev-texture | 8 | 280 | 31 | 46 | 62 | 2,749 → 2,757 | 54,800 → 54,928 | 5,504 → 5,568 |
| dev-tiled | 80 | 288 | 222 | 316 | 254 | 97,090 → 97,170 | 2,254,856 → 2,256,136 | 9,712 → 9,776 |

The separate instrumentation linked one modified generated object, verified all nine public PAMs, and observed **228 builder invocations**. Each normal header builds its 19-symbol code-length descriptor and its requested alphabet descriptor. Capacities are measured in pointer slots at completion of the scan or flatten step. Maxima in a row can occur in different invocations. The largest observed sum of bucket capacities was 632 slots on large, and the largest completed output capacity was 510 slots on large and noise. The allocator numbers cover one complete public decode at two externally wrapped Lean allocation entry points, and omit allocator-internal traffic. [Per-build staging](staging.json) · [Instrumentation](staging.py) · [Allocation and sample profiles](profile.json)

The wrapped allocator counted 229 extra calls and 3,672 additional requested bytes for one pass over the nine inputs. Eight images added exactly one wrapped call and 16 requested bytes per normal builder invocation. Large added 69 calls and 1,112 bytes across 68 invocations. That pattern associates the change with descriptor building; wrapper counts alone do not identify the allocation site. Official process peaks moved up 32–80 KiB across the two sessions.

Release checks passed **217 unit checks, 38 release modules and 111 axiom reports**. The directed cases test exact refusal payloads, a huge invalid length after an overfull prefix, a length-15 singleton, the empty alphabet, and stable tied symbols mixed with zeros. The original P16 finite suite checked **all 9,331 vectors** of sizes 0–5 with entries from {0,1,2,3,15,16}, in addition to directed cases including the 2,328-symbol maximum public alphabet. All **28 manifest cases** passed (17 exact PAMs and 11 refusal records) and pinned libwebp 1.3.2 matched **1,000/1,000** seeded cases. [Strict check](release-check.log) · [Finite suite](Cases.lean) · [Lean finite run](finite.log) · [Manifest](validation.json) · [Conformance](conformance-1000.log)

## Remaining profile and next measurement

| Exclusive category | W12 class-balanced share | W13 class-balanced share |
| --- | --- | --- |
| inverse transforms | 27.60% | 28.56% |
| prefix setup | 20.01% | 18.06% |
| symbol and bit operations | 16.82% | 17.08% |
| pixel loop remainder | 14.97% | 15.23% |
| LZ copy and run-cache update | 13.12% | 13.58% |
| other | 3.73% | 3.71% |
| table setup | 2.30% | 2.52% |
| cache operations | 1.21% | 1.08% |
| group selection | 0.24% | 0.19% |

**Recommend P23 as the next separately measured parser change.** W13 has a **1.1717× ideal mixed ceiling** for the entire prefix-description reader outside generic descriptor building. This includes 475/1,017 icon and 223/983 narrow samples. It is an envelope for P23’s bounded header and length reader, which still has to produce the same lengths. On the separate P17 projection, P23 lowered icon time 38.6%, narrow time 16.9% and mixed time 12.3%. Test at least 20% lower paired icon time and 5% lower mixed time against W13. Also report individual-call latency on icon and repeat any noise or texture regressions. [P23 proof and comparison](../component-trials/p23-prefix-reservoir.tar.gz)

The **whole single-group prepared pixel loop has a larger 1.2560× mixed ceiling**, concentrated on noise (831/991 samples). P11’s shared literal reader measured 31.23% lower noise time and 4.13% lower mixed time on its isolated baseline. The **whole predictor loop has a 1.2286× mixed ceiling**, including 592/986 sprite, 283/993 large and 240/983 narrow samples. P28 measured 6.20% lower mixed time on the cumulative P25 source. These whole-loop ceilings include work each proposed optimization still performs. P23 has the largest measured mixed reduction of these separate trials and directly follows the normal descriptor construction change; its incremental result on W13 remains to be measured. The generic builder still accounts for 141/1,017 icon and 85/983 narrow samples, with a 1.0506× mixed ceiling for eliminating it completely. [Single-group component](../component-trials/p11-bulk.tar.gz) · [Predictor component](../component-trials/p28-predictor-spans.tar.gz)

The inclusive ceilings remove observed sample fractions per fixture, take geometric means within class (two images for palette), then geometrically combine the eight classes. Scopes overlap. The exclusive stage table assigns each sample once. [W12 attribution](attribution-w12.json) · [W13 attribution](attribution-w13.json) · [Classifier](attribution.py)

## Reproduction

Save the accepted W12 runner before rebuilding. On the clean W13 source commit provide an external checkout of this evidence directory via `$W13_EVIDENCE` and fresh output directories. Compare the runner and manifest hashes above. Unpack `bench/evidence/w12-integration/quick.tar.gz` and run the same attribution script on its root to reproduce the independent baseline. [Build record](build.log) · [Official fingerprints](run.json)

```sh
./scripts/check.sh
lake env lean "$W13_EVIDENCE/Cases.lean"
./scripts/fetch-reference-tools.sh
python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1
python3 -I bench/run.py quick
python3 -I "$W13_EVIDENCE/compare.py" build/probes/w12-runner tools/bench-build/runner build/w13-comparison
python3 -I "$W13_EVIDENCE/summarize.py" build/w13-comparison
python3 -I "$W13_EVIDENCE/staging.py"
python3 -I "$W13_EVIDENCE/codegen.py"
python3 -I "$W13_EVIDENCE/attribution.py" "$W13_EVIDENCE"
```

Resolve this evidence revision with `git log -1 --diff-filter=A --format=%H -- bench/evidence/w13/README.md`.
