# W19 continues long canonical symbols at the first unread channel

Recommend integrating W19. All three primary targets passed and the fresh-process comparison confirmed each one. In 24 paired rounds the public decoder reduced class-balanced time by **7.27%** against W18. Eight fresh process pairs per image gave a mixed ratio of **0.94152 (0.93615–0.94825)**. The official clean quick took **2.31157× native** (upper 2.32308×) and **0.08428× frozen** (upper 0.08457×). Integrated W18 took 2.49769× native (upper 2.50836×). Native parity remains open. [Clean quick](score.json) · [Direct comparison](comparison.json)

| Workload | Target ratio ≤ | Observed W19/W18 (5th–95th) | Reduction | Result |
| --- | --- | --- | --- | --- |
| dev-photo | 0.85 | 0.81698 (0.81435–0.81966) | 18.30% | pass |
| dev-noise | 0.85 | 0.76037 (0.75862–0.76206) | 23.96% | pass |
| mixed | 0.97 | 0.92733 (0.92543–0.92955) | 7.27% | pass |

Median batch cost per decode was 2,222.78 → 1,820.06 µs on photo and 193.35 → 147.09 µs on noise.

| Identity | Value |
| --- | --- |
| Accepted W18 integration | `10df774cfc1c8050093cba14c943fa5713059df5` |
| Predecessor decoder | `a7534b497618f7603e49cf058f4599f214015e72` |
| Measured W19 source | `91ddd5c10647993a37f345ebafdc45c1c44c3189` |
| Saved W18 runner SHA-256 | `987bcde833f3144390d2a9c8b9426fd06809f8e7b53d118e21ab835d29cf8c8f` |
| W18 + prepared continuation (P24b) | `091e9d379b58fb2d0ce14b233386f63bad9f89d022b6e3aac5a12d3cfe40c2cd` |
| Previous + literal burst continuation (P33) | `301011d4aa1704e20e28c94c7a8ea4bc8e96cde3164c38a3e1793392741e2ed3` |
| Previous + subimage symbols (P30), combined W19 | `24332ddde0eb7d2b734978106910116375ad9e64e739a59c4844a71adab664c3` |
| Frozen manifest SHA-256 | `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219` |
| Exclusive CPU7 window | 2026-11-24 06:25:15 UTC – 2026-11-24 06:29:33 UTC |

## Predicted opportunity on W18

The registered ceilings used the independently collected W18 integration stacks. For every image we combined the prepared scalar symbol path, canonical readers outside the literal burst, and the entire scalar pixel loop below a subimage. The subimage term is optimistic because some subimages remain below the 256-pixel threshold and some loop work implements copies, cache and output. We used the union within each image, then geometrically averaged the residual time over the equally weighted classes. This reproduced **1.125325× mixed**, against 1.12426× on the W18 worker stacks. The attainable reduction is bounded by the sampled fraction, and practical gains also depend on the replacement cost. [Inputs, targets and class-level bounds](prediction.json) · [Recount](baseline-envelope.json) · [Original stacks](../w18-integration/quick.tar.gz)

| Fixture | Prepared scalar | Burst scalar | Subimage loop | Union / samples | Image ideal speedup |
| --- | --- | --- | --- | --- | --- |
| icon | 0 | 0 | 0 | 0/996 | 1.00000 |
| large | 20 | 0 | 7 | 27/1017 | 1.02727 |
| narrow | 0 | 0 | 31 | 31/1005 | 1.03183 |
| noise | 0 | 287 | 0 | 287/1009 | 1.39751 |
| palette | 0 | 0 | 0 | 0/1037 | 1.00000 |
| photo | 166 | 0 | 212 | 378/995 | 1.61264 |
| sprite | 0 | 0 | 46 | 46/1021 | 1.04718 |
| texture | 0 | 0 | 0 | 0/870 | 1.00000 |
| tiled | 42 | 0 | 12 | 54/1003 | 1.05690 |

The grouped palette class, which includes tiled, had an ideal 1.02806× ceiling. Each other class contains one image. Earlier trials lowered photo time by 9.38% for P24b on P20, noise by 23.29% for P33 on P25 and photo by 12.35% for P30 on P24b. The four cumulative W18 runners below supply matched controls for the present wave. [P24b](../component-trials/p24-wide-symbols.tar.gz) · [P33](../component-trials/p33-burst-wide.tar.gz) · [P30](../component-trials/p30-subimage-reservoir.tar.gz)

## Elapsed time and variation

| Fixture | W19/W18 paired batches | Fresh process pairs | W18 individual median / p95 µs | W19 individual median / p95 µs | W19/native |
| --- | --- | --- | --- | --- | --- |
| icon | 0.99489 (0.99039–0.99953) | 1.00572 (0.99840–1.01302) | 17.58 / 20.58 | 17.67 / 21.21 | 1.502 |
| large | 0.97252 (0.96651–0.97897) | 0.98916 (0.97779–1.00073) | 8,594.06 / 8,954.75 | 8,569.46 / 8,794.96 | 3.763 |
| narrow | 0.99290 (0.98957–0.99639) | 1.01321 (1.00830–1.01779) | 23.69 / 27.12 | 23.65 / 26.83 | 0.731 |
| noise | 0.76037 (0.75862–0.76206) | 0.75903 (0.75429–0.76416) | 202.81 / 219.75 | 159.25 / 178.58 | 2.147 |
| palette | 0.98588 (0.98038–0.99142) | 0.99823 (0.97429–1.02222) | 127.08 / 139.33 | 121.69 / 141.17 | 5.023 |
| photo | 0.81698 (0.81435–0.81966) | 0.81409 (0.80668–0.82099) | 2,269.79 / 2,341.21 | 1,874.52 / 1,935.29 | 3.868 |
| sprite | 0.99915 (0.99649–1.00202) | 1.01166 (0.99214–1.03093) | 35.88 / 41.00 | 35.75 / 41.58 | 1.775 |
| texture | 0.93130 (0.92135–0.94135) | 0.98902 (0.95651–1.02715) | 61.60 / 70.38 | 60.23 / 65.75 | 2.930 |
| tiled | 0.98376 (0.97946–0.98914) | 0.98354 (0.97782–0.98868) | 4,470.44 / 4,568.88 | 4,365.77 / 4,506.79 | 4.153 |

Each bracketed range gives the 5th and 95th percentiles of 10,000 paired bootstrap draws. Primary rounds balance engine order within each fixture and randomize fixture order. The fresh comparison starts eight new process pairs per fixture, then measures four counterbalanced rounds per pair and bootstraps by process pair. Sixty individually timed calls per engine and fixture yield paired median ratios of 0.82586 (0.81969–0.83239) on photo and 0.78521 (0.77607–0.80351) on noise. Every primary batch point favored W19. The fresh-process comparison also met all three targets: photo 18.59%, noise 24.10% and mixed 5.85% lower. On five fixtures the instrumented runner entered none of the three new continuations. Among those bypass fixtures, narrow was 1.32% slower in fresh processes (1.01321×, 1.00830–1.01779) after a 0.71% faster primary estimate. Icon and sprite fresh point estimates also moved above parity, with intervals spanning it. Texture's 6.87% primary improvement shrank to 1.10% in fresh processes (0.98902×, 0.95651–1.02715). No copy or transform change accounts for that bypass variation. Icon's individual median rose 0.47%; icon, palette and sprite individual p95 rose 3.04%, 1.32% and 1.42%, respectively. Carry narrow into independent integration rechecks. [Direct, individual and fresh estimates](comparison.json) · [Raw batches](comparison/mixed.jsonl) · [Raw individual calls](comparison/latency.jsonl) · [Raw fresh batches](comparison/repeat.jsonl)

## Attribution by increment

Each of the four public runners was independently linked over W18. For every image, each engine occupied every order position three times in 12 rounds. The four-order square balances first-order carryover. Intervals resample paired rounds. The supplemental comparison uses different processes from the direct comparison. [Per-round samples](four/four.jsonl) · [Order and identities](four/meta.json) · [Derived estimates](increments.json)

| Fixture | P24b / W18 | P33 / P24b | W19 / P33 | W19 / W18 |
| --- | --- | --- | --- | --- |
| icon | 1.01739 (1.01117–1.02535) | 0.98618 (0.97975–0.99169) | 1.00302 (0.99629–1.01098) | 1.00636 (1.00094–1.01256) |
| large | 0.97163 (0.96830–0.97505) | 1.00016 (0.99459–1.00597) | 1.02447 (1.01799–1.03133) | 0.99556 (0.99115–1.00059) |
| narrow | 1.01033 (1.00616–1.01461) | 0.99634 (0.99143–1.00107) | 1.00198 (0.99637–1.00764) | 1.00863 (1.00410–1.01365) |
| noise | 1.00539 (1.00183–1.00943) | 0.76066 (0.75734–0.76399) | 1.00148 (0.99893–1.00404) | 0.76588 (0.76404–0.76772) |
| palette | 0.96297 (0.95464–0.97146) | 0.96291 (0.95340–0.97300) | 1.04865 (1.03703–1.05945) | 0.97236 (0.96551–0.97937) |
| photo | 0.91265 (0.90858–0.91641) | 0.96292 (0.95524–0.97109) | 0.88729 (0.88055–0.89341) | 0.77976 (0.77582–0.78316) |
| sprite | 1.01880 (1.01193–1.02709) | 0.99597 (0.98835–1.00414) | 1.02162 (1.00949–1.03148) | 1.03663 (1.02827–1.04522) |
| texture | 0.95459 (0.94265–0.96568) | 1.03767 (1.02354–1.05353) | 0.98355 (0.96516–1.00154) | 0.97425 (0.95980–0.98801) |
| tiled | 0.97105 (0.96444–0.97693) | 0.99692 (0.99359–1.00039) | 1.00642 (1.00391–1.00881) | 0.97427 (0.96748–0.98034) |
| Mixed | 0.98158 (0.97914–0.98390) | 0.96124 (0.95812–0.96510) | 0.99288 (0.98823–0.99739) | 0.93681 (0.93426–0.93918) |

P24b cut photo time 8.74% and mixed time 1.84% against W18. Adding P33 cut noise 23.93% and mixed 3.88%. Adding P30 cut photo 11.27% and mixed 0.71%. In the four-runner session, the full candidate took 0.93681× W18 mixed time. Three bypass fixtures were slower there: sprite by 3.66%, narrow by 0.86%, and icon by 0.64%. Narrow's slowdown recurred across the supplemental and fresh comparisons. Sprite and icon merit a recheck because the fresh intervals span parity. The per-image counters below show why the change in bypass time cannot be attributed to a long-symbol hit on these streams.

## What ran and why it is safe

Untimed counters below come from recompiling four generated release C modules and linking a separate public runner. It produced the expected PAM for every development fixture. “Depth 9” counts entries into the shared 9–15-bit suffix. “All word resolves” includes short forms and singletons presented to the word resolver. Prepared and burst counters cover continuations at the first unread channel. Subimage reads count direct resolver calls. A new attempt at a later channel may also take an existing eight-bit table hit. [Counters](events.json) · [Counter definitions](codegen.py)

| Fixture | Prepared first unread | Burst first unread | Word subimages | Subimage word reads | All word resolves | Depth 9 entries |
| --- | --- | --- | --- | --- | --- | --- |
| icon | 0 | 0 | 0 | 0 | 0 | 0 |
| large | 1110 | 0 | 3 | 387 | 1701 | 1314 |
| narrow | 0 | 0 | 0 | 0 | 0 | 0 |
| noise | 0 | 599 | 0 | 0 | 615 | 615 |
| palette | 0 | 0 | 0 | 0 | 0 | 0 |
| photo | 3077 | 0 | 3 | 8742 | 12260 | 3739 |
| sprite | 0 | 0 | 0 | 0 | 0 | 0 |
| texture | 0 | 0 | 0 | 0 | 0 | 0 |
| tiled | 178 | 0 | 1 | 212 | 390 | 178 |

**Bounds and equivalence.** A full prepared word requires eight bytes entirely inside the logical chunk, including at unaligned bit positions. A canonical symbol consumes at most 15 bits. A starting offset of at most 40 leaves both register slices in bounds. `WideSymbol.resolve_eq` proves equality of symbol, terminal bit position and typed error; `WideSymbol.fresh_eq` covers the short-table, word and scalar tail cases. Every singleton retains its cursor. The eight inlined decisions still test the canonical width counts; the shared suffix handles 9–15 and returns the original unmatched-code error. The continuation may parse from the beginning of the first unresolved **symbol**; earlier matched channels are carried with their value and exact cursor.

The prepared loop preserves the cache, prefix and token state through `Fast.PreparedKernel.run_eq`. A late start beyond offset 40 uses a fresh checked reader. The singleton-alpha burst keeps the original `Step.bounded` (24 bits) and supplies a separate `WideStep.bounded` (45 bits), `inWindow` and `correct`. A nonliteral green or failed attempt leaves the original token for the full decoder, including its error priority. `Fast.SubimageWord.loop_eq_ref` handles arbitrary output and cache state, uses W18's `WordCopy.copy_eq` for overlapping copies, and preserves every error and terminal reader in the frozen loop. `Fast.SubimageWord.decode_eq_ref` covers the size threshold and scalar fallback. These paths compose through `Fast.decodeBody_eq_ref` and `LeanWebP.decode_eq_ref` for all public configurations and input bytes. `Header.checkSize` still precedes body decoding and setup allocation. [Lean LSP proof states and diagnostics](lsp.json) · [Strict audit](release-check.log)

New retained state is bounded independently of pixels, groups and alphabet size: one checked 64-bit word with register slices, channel values, cursors and canonical indices into existing counts/symbols. The 1,536-byte burst payload is borrowed from existing tables. The 40,960-byte prepared-group payload cap still holds. No secondary table is allocated. Each emitted hot worker has a direct backedge and zero indirect closure calls; the burst span retains machine cursors. The release C and callsite inspection are archived. [Code generation](codegen.json) · [Wide resolver](WideSymbol.c.gz) · [Prepared loop](PreparedKernel.c.gz) · [Burst loop](LiteralBurst.c.gz) · [Subimage loop](SubimageWord.c.gz)

| Fixture | Wrapped allocations W18 → W19 | Requested bytes W18 → W19 | Peak RSS KiB W18 → W19 |
| --- | --- | --- | --- |
| icon | 760 → 760 | 15,056 → 15,056 | 5,344 → 5,248 |
| large | 81,586 → 47,518 | 1,819,936 → 1,147,432 | 14,064 → 13,984 |
| narrow | 400 → 400 | 8,512 → 8,512 | 5,344 → 5,232 |
| noise | 17,462 → 6,416 | 372,744 → 158,856 | 5,488 → 5,424 |
| palette | 5,093 → 5,093 | 100,672 → 100,672 | 5,536 → 5,456 |
| photo | 190,717 → 74,236 | 3,881,264 → 1,661,600 | 5,840 → 5,744 |
| sprite | 653 → 653 | 13,672 → 13,672 | 5,424 → 5,312 |
| texture | 1,622 → 1,622 | 32,232 → 32,232 | 5,552 → 5,472 |
| tiled | 83,015 → 71,033 | 1,973,040 → 1,745,056 | 9,712 → 9,616 |

Photo saved 116,481 wrapped allocations per decode and noise saved 11,046. Large saved 34,068 and tiled saved 11,982; counts and requested bytes matched W18 on all five bypass fixtures. Allocation counts cover the two wrapped Lean allocator entry points in a separate decode. RSS is a high-water mark for the release processes. [W19 allocation profiles and samples](profile.json) · [W18 baseline](../w18-integration/quick.tar.gz)

## Verification

The full strict check passed 47 release modules, 150 named axiom audits, 323 unit tests, the existing 29,824 transform comparisons, 256 guarded-transform cases, 35,840 machine spans and 108,552 forward-copy vectors. The new direct suites checked 41 burst cases at all eight alignments, first misses in green/red/blue, 24- and 45-bit cursor contracts, singleton and nonliteral green, malformed/truncated symbols, plus five real subimage windows with shortened logical limits and eight direct subimage regressions. Existing prepared multi-group tests exercise tile changes across copies and cache state. The candidate matched all 28 manifest outcomes (17 full PAM hashes and 11 refusals), all 112 public default, zero, exact and immediately-below-size comparisons against the frozen result, and 1,000/1,000 independently encoded seeded images. Both intermediate public binaries passed their own 28-record manifest runs. [Strict suites](release-check.log) · [Public configurations](configs.log) · [Complete public outputs](validation.json) · [Seeded comparison](seeded.log) · [P24b](p24b-validation.json) · [P33](p33-validation.json)

## Next experiment

| Exclusive stage | W18 share | W19 share |
| --- | --- | --- |
| inverse transforms | 25.01% | 25.60% |
| pixel loop remainder | 18.67% | 20.66% |
| symbol and bit operations | 19.76% | 15.80% |
| prefix setup | 12.42% | 13.24% |
| LZ copy and run-cache update | 12.19% | 12.59% |
| other | 6.30% | 6.08% |
| table setup | 3.88% | 4.39% |
| cache operations | 1.33% | 1.42% |
| group selection | 0.45% | 0.23% |

**Inverse transforms remain the largest exclusive stage** at 25.60% of class-balanced samples. Their ideal all-transform ceiling is 1.39356×. P19b targets this stage by restoring subtract-green while writing cache-absent literals on texture and preserving that representation through the W18 forward-copy path. On W19, 386/1,078 texture samples fall in inverse transforms, and this input applies only subtract-green. Eliminating that pass alone has an ideal ceiling of **1.55780× texture and 1.05697× mixed** at unchanged timings elsewhere. On the older P17 trial, P19b took 0.7101× texture and 0.9493× mixed. Test for at least 15% lower texture and 2% lower mixed time versus W19 with fresh process pairs and unchanged W19 photo/noise performance. [P19 arms](../component-trials/p19-green.tar.gz) · [Current sampled stages](attribution-w19.json)

The P43 streamed prefix builder/reader covers a wider 1.12038× mixed envelope, including 317/1,000 icon and 133/1,001 narrow samples. It reduced mixed time by 3.93% and icon time by 12.34% on P39a; large, palette and tiled were slower there. Keep this as a separate parser experiment. The entire prepared loop has a 1.31469× upper envelope and includes selection, cache and pixel production, much broader than symbol continuation alone. [P43](../component-trials/p43-streamed-descriptors.tar.gz) · [Integrated baseline stages](attribution-w18.json)

## Reproduction

Save the W18 public runner on the accepted integration, then build the first two incremental runners from that same source. The patch archive includes the incremental and combined diffs, per-stage source hashes and the build script. Point `E` at this evidence directory in a separate checkout; all builds and timings run from the repository root. The original working tree was clean throughout the official and supplemental timings. [Patch series](increments.tar.gz) · [Increment build log](increment-build.log) · [Release environment and fingerprints](run.json)

```sh
git switch --detach 10df774cfc1c8050093cba14c943fa5713059df5
./scripts/fetch-reference-tools.sh
bash bench/build.sh
mkdir -p build/probes/long-symbol-word-copy build/w19-increments/src build/w19-base
tar xzf bench/evidence/w18-integration/quick.tar.gz -C build/w19-base
cp tools/bench-build/runner build/probes/w18-runner
tar xzf "$E/increments.tar.gz" -C build/probes/long-symbol-word-copy
git archive HEAD LeanWebP Bench Cli LeanWebP.lean Tests scripts lakefile.toml lean-toolchain lake-manifest.json | tar -x -C build/w19-increments/src
sh build/probes/long-symbol-word-copy/build-arms.sh
git switch --detach 91ddd5c10647993a37f345ebafdc45c1c44c3189
./scripts/check.sh
python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1
python3 -I bench/run.py quick
python3 -I "$E/compare.py" build/probes/w18-runner tools/bench-build/runner build/w19-paired-replay
python3 -I "$E/four.py" build/probes/w18-runner build/w19-increments/p24b/runner build/w19-increments/p33/runner tools/bench-build/runner build/w19-four-replay
python3 -I "$E/summarize.py" build/w19-paired-replay
python3 -I "$E/analyze-four.py" build/w19-four-replay
python3 -I "$E/codegen.py"
```

The release evidence revision is available from `git log -1 --diff-filter=A --format=%H -- bench/evidence/w19/README.md`.
