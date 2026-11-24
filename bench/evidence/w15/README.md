# W15 shares one word across the four VP8L literal channels

Both primary targets passed. Against the exact W14 decoder, dev-noise batch time fell **35.33%** and class-balanced mixed time fell **4.07%**. The noise medians were **405.98 → 263.41 µs/decode** in the counterbalanced batches. Eight independently started process pairs per image measured noise at 0.65102 (0.64832–0.65395)× W14 and mixed at 0.95285 (0.95003–0.95567)×. The clean official quick measured **3.30422× native** (one-sided 95% upper 3.30971×) and 0.11969× frozen (upper 0.12020×). [Official score](score.json) · [Direct results](comparison.json)

| Measurement identity | Value |
| --- | --- |
| Accepted W14 integration | `ba103c970666e3d0b36b8ba6f19ff4faa84c850a` |
| W14 source | `81da8765b353c975e7f5a7e44e6c3cf38b3b3124` |
| W15 clean source | `1fffc34030794852af1d7e1c4d3845c3e1d4e04e` |
| W14 runner SHA-256 | `4e12337b1299e8f8e09dc604739e74729e34e8581a7bbf2830053962054f0daa` |
| W15 runner SHA-256 | `6d214dbfe067bbafaea30ba2c6f8cab6caf9be4b8ee5a3fccb49c1077e54920c` |
| dev-noise SHA-256 | `b573703e1ea6fef1e5f83382e227407c861846b7fdcdec3dbbef2de12e1da968` |
| Frozen manifest SHA-256 | `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219` |
| Exclusive CPU7 start and release | 2026-11-24 05:04:43 UTC – 2026-11-24 05:08:01 UTC |

The predeclared targets were at least **20% lower dev-noise batch time** and **3% lower mixed time**. Before timing, the published W14 classifier reproduced a **1.297980× ideal mixed ceiling** for the entire single-group loop from the independent integration sweep. Dev-noise contributed 875/999 loop samples, including 300 with a scalar table-decode frame. The W14 worker’s envelope was 1.2973×. The earlier isolated P11 trial saved 31.23% noise and 4.13% mixed time. [Predecessor stacks](../w14-integration/quick.tar.gz) · [W14 attribution](attribution-w14.json) · [Isolated P11](../component-trials/p11-bulk.tar.gz)

## Timing and variation

| Input | W15/W14 batch time (5th–95th) | Fresh processes (5th–95th) | W14 individual median / p95 µs | W15 individual median / p95 µs | W15/native |
| --- | --- | --- | --- | --- | --- |
| dev-icon | 0.99238 (0.98881–0.99559) | 0.99765 (0.99167–1.00368) | 19.19 / 22.54 | 19.04 / 22.88 | 1.519 |
| dev-large | 1.00265 (0.99537–1.01059) | 0.99600 (0.98806–1.00347) | 15,334.31 / 15,953.08 | 15,584.31 / 16,089.54 | 6.839 |
| dev-narrow | 1.00251 (0.99809–1.00692) | 1.00346 (0.99683–1.01048) | 27.58 / 33.62 | 28.21 / 34.38 | 0.907 |
| dev-noise | 0.64668 (0.64338–0.64995) | 0.65102 (0.64832–0.65395) | 414.48 / 438.04 | 280.94 / 306.71 | 3.804 |
| dev-palette | 1.00236 (0.99723–1.00804) | 0.99987 (0.98798–1.01136) | 135.25 / 168.67 | 135.65 / 160.04 | 5.160 |
| dev-photo | 0.99709 (0.99319–1.00140) | 1.00345 (1.00083–1.00592) | 2,442.88 / 2,533.75 | 2,434.29 / 2,520.38 | 5.105 |
| dev-sprite | 0.99721 (0.99469–0.99964) | 1.00004 (0.99679–1.00363) | 72.35 / 91.67 | 72.77 / 86.62 | 4.445 |
| dev-texture | 1.11680 (1.10137–1.13349) | 1.03879 (1.01666–1.06060) | 76.12 / 98.29 | 88.98 / 100.58 | 3.707 |
| dev-tiled | 1.00056 (0.99716–1.00470) | 1.00856 (1.00343–1.01466) | 4,600.92 / 4,804.83 | 4,594.56 / 4,790.62 | 4.297 |

The paired individual noise median ratio was 0.67781 (0.66778–0.68464)×. For mixed, the primary estimate was 0.95933 (0.95697–0.96172)×. Unpacked palette and tiled have equal weight within their class, which measured 1.00146 (0.99801–1.00519)×. Texture was reproducibly slower, with an 11.68% primary increase and a 3.88% fresh-process increase. Its eight process-pair ratios ranged from 0.9846× to 1.0879×. Photo and tiled showed smaller increases only in the fresh repeat, 0.35% and 0.86% respectively; their primary intervals included parity. Large, narrow and unpacked palette also had primary point estimates above one, with both intervals including parity for each. The counters confirm every one of these fixtures bypassed the new literal path. In the two linked executables, the texture copy, transform and scalar pixel-loop functions retained the same sizes and moved by 128 bytes. Code placement and the previously observed texture process variation are possible contributors; this experiment identifies neither as causal. Carry texture forward as a separate acceptance check. [Linked function sizes and addresses](layout.json) · [Prior texture process results](../w10b/README.md)

The official run used the frozen nine-image development corpus. The direct comparison randomized image order and alternated the first engine in each image’s 24 rounds. Both engines performed 60 separately timed single calls per image. The repeat used eight independent process pairs per image, four alternating rounds per process pair, and balanced launch order. Intervals resample full paired rounds or process clusters with 10,000 draws. Absolute allocation and profile measurements ran separately from the paired timing. [Seeds and timestamps](comparison/meta.json) · [432 paired batch observations](comparison/mixed.jsonl) · [1,080 individual calls](comparison/latency.jsonl) · [576 fresh-process batch observations](comparison/repeat.jsonl) · [162 official batch observations](paired.jsonl)

## Correctness and resource bounds

The single-group prepared loop tries a five-byte logical window at each token start. The five bytes cover four successive eight-bit keys at any bit alignment. Each successful entry contributes its true width, including zero for a singleton. Four literal hits commit one packed pixel and advance the original reader once. A short window, unresolved or absent table, or nonliteral green restarts the complete decoder at the original cursor. The resumed path handles every prior error, cache insertion and overlapping copy. The five-byte admission is conservative at the very end of a chunk.

`BulkWindow.keyAt_eq` and `BulkLiteral.channel_sound` identify the reference symbol and exact reader after each successful entry. `BulkLiteral.Hit.sound` links all four symbols to the exact final cursor and ARGB value. `Fast.LookupPixels.loop_eq_ref` covers every initial cache, output prefix, position and reader and connects through `LeanWebP.decode_eq_ref`. The public gate still checks `Header.checkSize` before calling the stream decoder. The release audit checked 42 modules and 123 declarations; all 295 unit checks, 28 manifest outcomes (17 full PAMs, 11 refusals) and 1,000/1,000 seeded independent libwebp comparisons passed. The focused cases cover eight alignments, 16 singleton masks, all four first-miss positions at widths 9–15, omitted tables, distinct bits across a byte boundary, complete and truncated tails, cache references and both successful and invalid copies. [Proof diagnostics](lsp.json) · [Loop link](local-link.json) · [Public theorem](public-link.json) · [Release checks](release-check.log) · [Manifest outcomes](validation.json) · [Seeded results](conformance-1000.log)

Release C inlines the transaction with five bounded byte loads, four word shifts and one cursor advance on success. Its five failure edges share the scalar green decode at the original reader. All five recursive loop edges compile to jumps. The transient state is one 64-bit word and a fixed number of scalar entries and offsets; each width is at most eight and the cumulative width is at most 32. There is no additional retained table or image-sized scratch. The single-group tables retain at most 2,560 bytes and the multi-group budget remains 40,960 bytes. [Emitted C](LookupPixels.c.gz) · [Release C inspection](codegen.json)

A separate instrumented copy of the released loop reproduced all nine original PAM hashes. On dev-noise it committed 5,800 of 6,400 literal attempts (90.625%). The remaining tokens replayed at green (276), red (181), blue (142), or the logical tail (1). Alpha was a zero-bit singleton on this image. The other eight development inputs recorded zero attempts. [Untimed counters](events.json) · [Counter build and PAM checks](codegen.py)

| Image | W14 → W15 wrapped allocation calls | W14 → W15 requested bytes | W14 → W15 peak RSS KiB |
| --- | --- | --- | --- |
| dev-icon | 759 → 759 | 15,032 → 15,032 | 5,360 → 5,376 |
| dev-large | 81,584 → 81,584 | 1,819,880 → 1,819,880 | 14,064 → 14,096 |
| dev-narrow | 398 → 398 | 8,456 → 8,456 | 5,360 → 5,360 |
| dev-noise | 69,059 → 16,859 | 1,374,248 → 353,448 | 5,520 → 5,520 |
| dev-palette | 5,092 → 5,092 | 100,648 → 100,648 | 5,568 → 5,552 |
| dev-photo | 190,715 → 190,715 | 3,881,208 → 3,881,208 | 5,856 → 5,872 |
| dev-sprite | 651 → 651 | 13,624 → 13,624 | 5,424 → 5,408 |
| dev-texture | 1,621 → 1,621 | 32,208 → 32,208 | 5,568 → 5,568 |
| dev-tiled | 83,014 → 83,014 | 1,973,016 → 1,973,016 | 9,728 → 9,744 |

Wrapped Lean allocator counters report requested storage per decode; process RSS includes linked code and allocator state. Dev-noise calls dropped 75.59%, and requested bytes dropped 74.28%. Dividing the observed savings by 5,800 commits gives nine wrapped allocations and 176 requested bytes per committed literal on this fixture. All eight bypass inputs had identical allocation counts and requested bytes. [Profiles and counters](profile.json)

## Remaining cost and next experiment

| Exclusive stage | W14 | W15 |
| --- | --- | --- |
| inverse transforms | 30.53% | 31.03% |
| pixel loop remainder | 16.49% | 18.13% |
| symbol and bit operations | 18.63% | 16.77% |
| LZ copy and run-cache update | 15.23% | 15.00% |
| prefix setup | 10.97% | 10.30% |
| other | 4.11% | 4.07% |
| table setup | 2.47% | 2.97% |
| cache operations | 1.32% | 1.39% |
| group selection | 0.25% | 0.34% |

Test **P18’s multi-pixel literal burst** independently on W15. Dev-noise retained 807/1014 samples within the whole single-group loop, including 35 in scalar lookups. Removing the whole loop gives an ideal mixed ceiling of **1.21972×**. P18 previously measured 0.7386× noise and 0.9583× mixed versus P11; rerun against W15 targeting at least 20% lower noise and 3% lower mixed, checking unpacked palette, narrow and tiled in separate fresh processes. The predictor loop’s 1.28263× ceiling makes predictor spans a separate competing hypothesis. Inclusive ceilings remove a stage’s fraction within each image before taking class-balanced geometric means; the exclusive table assigns each sample once. [W15 attribution](attribution-w15.json) · [Independent P18 trial](../component-trials/p18-literal-burst.tar.gz) · [Predictor trial](../component-trials/p28-predictor-spans.tar.gz)

## Reproduction

Save the W14 runner from the accepted integration checkout. On the clean W15 source revision, point `W15_EVIDENCE` to an external checkout of this evidence directory; direct comparisons require a fresh output directory. For the independent pre-profile, unpack the W14 integration archive and pass its root to the same attribution script. [Run identity, tools and hashes](run.json) · [Comparison driver](compare.py) · [Attribution script](attribution.py)

```sh
./scripts/check.sh
./scripts/fetch-reference-tools.sh
python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1
python3 -I bench/run.py quick
python3 -I "$W15_EVIDENCE/compare.py" build/probes/w14-runner tools/bench-build/runner build/w15-comparison
python3 -I "$W15_EVIDENCE/summarize.py" build/w15-comparison
python3 -I "$W15_EVIDENCE/codegen.py"
python3 -I "$W15_EVIDENCE/attribution.py" "$W15_EVIDENCE"
```

Resolve the evidence commit with `git log -1 --diff-filter=A --format=%H -- bench/evidence/w15/README.md`.
