# W11 reuses a word reservoir across prepared multi-group tokens

**Recommend integrating decoder `c399fe1`.** In the counterbalanced public comparison against W10b, W11 reduced elapsed time **29.74% on photo, 22.00% on large, 38.04% on tiled and 10.17% across classes**. All four predeclared targets passed, including at the one-sided 95% upper bounds. The independently built reservoir-only control reduced mixed time 8.75%. Adding the checked group selection reduced that control’s mixed time another 1.55% and photo time another 2.86%. [All paired estimates](comparisons.json)

| Identity | Value |
| --- | --- |
| Accepted integration base | `5368c17076fdeebcf83646cfe6d46c215ef8d453` |
| W10b decoder | `e96c6413c458ce64540e8341b51791d9c4b74d62` |
| W11 decoder, clean measurement head | `c399fe116860f1c7925ffa124fc60e8bb54bd773` |
| W10b public runner SHA-256 | `39fa2298db4a6745957df2d95bd640b04f20b33e635e3a120d6ce2603cafc930` |
| Reservoir-only public runner SHA-256 | `05681f79a7fa0feca9593e666dac34d96831877830fb68b8607507787e2ff0fe` |
| W11 public runner SHA-256 | `928e9eb7b22682099f97cc804b63d1df390528551e434a4574e1350ae9b1001c` |
| Manifest SHA-256 | `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219` |
| CPU7 release-host reservation | 2026-11-24 03:59:22–04:01:29 UTC, AArch64, Lean 4.36.0 |

## Timing

The fixed public quick measured **4.4226× libwebp 1.6.0 time** (one-sided 95% upper 4.4368×) and **0.1604× frozen time** (upper 0.1611×). The integrated W10b quick measured 4.9506× native (upper 4.9615×). Native remains faster on every development image. [Official score, single-call latencies and RSS](score.json) · [Raw official batches](paired.jsonl) · [W10b integration quick](../w10b-integration/quick.tar.gz)

The predeclared W11/W10b time limits were 0.80 on `bench/corpus/dev-photo.webp`, 0.85 each on `dev-large.webp` and `dev-tiled.webp`, and 0.96 for the eight equal-weight development classes. The primary comparison ran all three public binaries in 18 rounds on each of nine inputs. Each of the six run orders was used three times per input. Bootstrap bounds resample complete rounds, with equal image weights within each class. The dedicated latency comparison rotated all three engines through 60 individual calls per target and texture. The fresh texture repeat used 12 independently started process pairs, four alternating paired rounds each, bootstrapped by process pair. Every official, primary and repeat timing batch exceeded 100 ms. [486 primary observations](comparison/mixed.jsonl) · [720 individual calls](comparison/latency.jsonl) · [96 fresh texture batches](comparison/texture.jsonl)

| Input | W11/W10b time (5th–95th) | Reservoir alone/W10b | W11/reservoir alone | W11/native |
| --- | --- | --- | --- | --- |
| dev-icon | 0.9838 (0.9787–0.9880) | 0.9964 | 0.9873 (0.9849–0.9896) | 3.109 |
| dev-large | 0.7800 (0.7760–0.7839) | 0.8286 | 0.9413 (0.9366–0.9459) | 7.027 |
| dev-narrow | 1.0006 (0.9983–1.0029) | 1.0045 | 0.9961 (0.9925–0.9996) | 1.687 |
| dev-noise | 1.0135 (1.0119–1.0151) | 1.0123 | 1.0013 (0.9993–1.0032) | 6.110 |
| dev-palette | 1.0229 (1.0147–1.0315) | 1.0004 | 1.0225 (1.0143–1.0306) | 5.927 |
| dev-photo | 0.7026 (0.7006–0.7048) | 0.7233 | 0.9714 (0.9665–0.9764) | 5.381 |
| dev-sprite | 1.0018 (0.9974–1.0068) | 0.9874 | 1.0146 (1.0076–1.0221) | 5.371 |
| dev-texture | 0.9726 (0.9623–0.9824) | 0.9671 | 1.0056 (0.9988–1.0113) | 4.352 |
| dev-tiled | 0.6196 (0.6156–0.6230) | 0.6871 | 0.9018 (0.8988–0.9044) | 4.503 |
| **Mixed** | 0.8983 (0.8963–0.9003) | 0.9125 (0.9105–0.9145) | 0.9845 (0.9826–0.9861) |  |

The checked selection increment reduced time by 5.87% on large and 9.82% on tiled versus the reservoir alone. The original P20-on-P17 trial measured 2.77% less photo and 0.87% less mixed time for that increment. W11 uses W10b as its predecessor and measures that increment independently on the integrated decoder. [Earlier component trial](../component-trials/p20-reservoir.tar.gz) · [Checked-selection control](first-identity.json)

The W11/W10b primary measured **1.35% higher noise time** and **2.29% higher unpacked palette time**. Most of the noise change was already present in the reservoir-only control. The unpacked palette shift appeared with checked selection. Neither input executed a reservoir event, and both retained identical allocation counts and byte totals. The public executable text grew by 24,260 bytes, from 3,895,123 to 3,919,383. Code layout and process placement are possible explanations for these bypass differences. This session did not restart independent process pairs for noise or unpacked palette. The equal-weight palette class, comprising tiled and unpacked palette, took 0.7961× W10b time.

Texture took 0.9726× W10b in the persistent primary processes. The fresh process estimate was **1.0078×** (0.9874–1.0292), ranging from 0.9507× to 1.0828× across pairs. The uncertainty includes parity. These results support retaining the W10b texture shortcut and provide no evidence of a repeatable texture gain from W11. [Fresh-process observations](comparison/texture.jsonl) · [Process estimates](comparisons.json)

| Individual latency | W10b median / p95 µs | Reservoir alone median / p95 µs | W11 median / p95 µs |
| --- | --- | --- | --- |
| dev-large | 20,167.17 / 20,824.29 | 16,816.04 / 17,380.75 | 15,912.67 / 16,401.92 |
| dev-photo | 3,629.00 / 3,728.75 | 2,626.38 / 2,700.75 | 2,592.35 / 2,683.04 |
| dev-texture | 90.17 / 110.46 | 86.54 / 108.29 | 89.29 / 107.04 |
| dev-tiled | 7,668.25 / 7,813.42 | 5,306.90 / 5,549.71 | 4,789.29 / 5,052.46 |

## Work, allocation and dispatch

The uninstrumented generated C has a `uint64_t` word, a `uint8_t` consumption offset and three loop back-edges. The group read borrows the checked array element. The release object has 5,288 instructions in its specialized loop, a 240-byte stack frame at entry and zero direct self-call relocations. Reservoir state uses fixed storage regardless of image size or group count. Successful channel peeks return through specialized continuations. A short tail or incomplete token can still allocate through the preceding implementation. The W7/W10 actual table payload bound is **40,960 retained bytes**. The existing plan also bounds group metadata (at most 80 cached groups) and table-building scratch (6,144 temporary element bytes on this host). The reservoir adds no tables or setup arrays. [Generated C inspection](codegen.json) · [Release object check](tailcalls.txt) · [W10 bounds and proof](../w10/README.md)

| Input | Allocation calls, W10b → W11 | Requested bytes, W10b → W11 | Peak RSS KiB, W10b → W11 |
| --- | --- | --- | --- |
| dev-icon | 1,524 → 1,524 | 30,192 → 30,192 | 5,264 → 5,344 |
| dev-large | 1,175,988 → 106,892 | 21,607,480 → 2,324,984 | 14,000 → 14,080 |
| dev-narrow | 894 → 894 | 18,008 → 18,008 | 5,200 → 5,280 |
| dev-noise | 71,065 → 71,065 | 1,414,376 → 1,414,376 | 5,312 → 5,392 |
| dev-palette | 6,414 → 6,414 | 127,112 → 127,112 | 5,424 → 5,504 |
| dev-photo | 508,868 → 203,024 | 9,988,208 → 4,126,352 | 5,744 → 5,824 |
| dev-sprite | 1,291 → 1,291 | 25,800 → 25,800 | 5,312 → 5,376 |
| dev-texture | 2,751 → 2,751 | 54,832 → 54,832 | 5,440 → 5,520 |
| dev-tiled | 832,166 → 97,326 | 15,899,720 → 2,255,752 | 9,776 → 9,696 |

The allocator sums cover the two entry points wrapped by the release harness for one public decode. RSS includes process text, runtime and output storage. Peak RSS moved between −80 and +80 KiB across the two official sessions. All six bypass images retained their counts and requested bytes exactly. [W11 allocator profile](profile.json) · [W10b integration profile](../w10b-integration/quick.tar.gz)

A separate instrumented object decoded each development input once and checked its PAM hash. Photo used the absent-cache route. Large and tiled used the admitted cached route. Every target transferred to the scalar tail once. Word reuse counts token attempts starting at nonzero offset, including an attempt later replayed. Group transitions include the first selection. All measured reservoir counters were zero on the six bypass images. [Per-input branch counts](events.json) · [Counter definitions and validation](trace.py)

| Image | Fast literals | Fast cache reads | Scalar replays | Completed scalar runs | Word reuses | Group transitions | Spent / replay refills | Short-tail exits |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| dev-photo | 30,261 | 0 | 3,234 | 168 | 20,869 | 4,036 | 9,391 / 3,234 | 1 |
| dev-large | 3,595 | 257,740 | 2,186 | 1,101 | 223,743 | 3,814 | 37,592 / 2,185 | 1 |
| dev-tiled | 35,148 | 95,224 | 2,464 | 2,348 | 114,511 | 4,913 | 15,860 / 2,464 | 1 |

## Exclusive profile and next experiment

The classifier assigns each stack sample once. The inclusive opportunities below are calculated separately by removing a measured share from each fixture and geometrically combining the remaining times within and across classes. Inlined selector and word operations without their own frames are charged to the pixel-loop remainder. [W10b attribution](attribution-w10b.json) · [W11 attribution](attribution-w11.json) · [Classifier](attribution.py)

| Exclusive sample category | W10b class-balanced share | W11 class-balanced share |
| --- | --- | --- |
| inverse transforms | 22.78% | 24.69% |
| prefix setup | 23.64% | 24.20% |
| symbol and bit operations | 20.40% | 16.46% |
| pixel loop remainder | 14.39% | 14.91% |
| LZ copy and run-cache update | 11.58% | 12.44% |
| other | 2.88% | 3.78% |
| table setup | 1.83% | 2.02% |
| cache operations | 0.82% | 1.26% |
| group selection | 1.69% | 0.23% |

On the accepted W10b integration profile the whole prepared loop accounted for 652/1,001 photo, 509/996 large and 729/994 tiled samples. Eliminating it entirely would give a **1.3550× mixed** ceiling. The narrower lookup/selection frames had a **1.0777×** ceiling. The previous W10b development sweep estimated 1.3511× and 1.0743×. W11’s corresponding loop counts were 520/1,005, 365/1,008 and 578/998, with ceilings of **1.2231×** for the whole loop and **1.0033×** for the remaining separately attributable lookup/selection frames. Complete stage removal is an upper bound; these inclusive ceilings overlap.

**Next named experiment: P9 direct construction for simple prefix headers.** Prefix setup now accounts for 24.20% of mixed samples. Simple header frames alone account for 332/999 on narrow and 74/1,025 on icon, giving a **1.0814× mixed ceiling** on W11. P9 previously reduced mixed time by 5.51% on top of sparse ordering. Test at least 20% lower narrow time and 3% lower mixed time against W11, with icon and prepared-stream latencies tracked separately. Inverse transforms are the largest broad stage at 24.69%, especially large (572/1,008) and sprite (541/1,023); replacing that entire stage would bound mixed speedup at 1.3833×. The more localized P24b long-code experiment previously cut photo time 9.38% on P20. The W11 prepared canonical-symbol frames cover 158/1,005 photo samples and have a 1.0236× mixed ceiling. [P9 measurements](../component-trials/p9-simple.tar.gz) · [W11 per-input ceilings](attribution-w11.json)

## Scope and proof

An admitted multi-group stream can now decode successive literals and cache references from one little-endian eight-byte word. Admission still passes through the W7 absent-cache gate or the W10 cached plan after the existing header size check. The one-group prepared path and scalar fallback retain their existing token implementations. The checked selector tests both the entropy index and group identifier at each token's actual output position. A completed copy advances directly to its final position, so tiles traversed inside overlapping copies do not trigger extra lookups. [Checked selection as a separate patch](checked-selection.patch)

The kernel starts a token with at most 24 bits consumed and can finish with at most 56. It uses the logical reader window when gathering eight bytes, including for an unaligned base cursor. A zero-bit singleton can complete without consuming bits because it advances the output position. A missing entry in any channel, or a length token, replays one complete token from its saved cursor. Scalar replay uses the existing overlapping copy, forward cache updates and absent-cache shortcut. Short logical tails transfer to the preceding prepared loop. The fast literal/cache path writes only after a complete verified token.

The local lemmas `Lookup8.entry_sound`, `Lookup8.entry_width`, `PreparedWord.room`, `PreparedWord.pairAt` and `PreparedWord.keyAt_eq` connect word peeks to the original bounded reader. `Fast.PreparedKernel.withGroup_eq` covers both missing entropy and missing group IDs, including zero precision. `Fast.PreparedKernel.run_eq` proves equality of the entire result for arbitrary starting reader, position, output prefix, cache and prepared selector. Its continuation carries the exact updated cache through the remainder of each successful decode. `Fast.PreparedKernel.decodeAbsent_eq_ref`, the cached release theorem and `decode_eq_ref` lift this proof to the public entry. No new kernel assumptions were admitted.

Lean LSP checked the reservoir integration and focused cases. The final release check passed 186 unit checks, verified the sealed source graph and audited 105 declarations across 36 release modules. The new cases include unaligned refills, a logical tail shorter than physical storage, widths 9–15 that fail a later fast channel after a successful first peek, and missing entropy or group selection after a crossing copy. Public validation passed 17 byte-exact PAMs and 11 refusal records. Strict differential conformance matched pinned libwebp 1.3.2 on all 1,000 independently generated cases. The independently built reservoir-only control also passed the 186 checks and all 28 manifest cases. [Release check](release-check.log) · [Public validation](validation.json) · [Seeded conformance](conformance-1000.log) · [Control build](first-build.log) · [Control validation](first-validation.json)

## Reproduction

Save the public predecessor runner before switching from the accepted W10b checkout. Work on clean W11 source `c399fe116860f1c7925ffa124fc60e8bb54bd773`. Supply the evidence scripts from a separate checkout in `$W11_EVIDENCE`. All benchmark and comparison outputs use fresh directories. Replay the tested intermediate version by reversing only the checked-selector patch on that exact source. The release build, toolchain and libwebp fingerprints are recorded with the results. [Official run](run.json) · [Control identity](first-identity.json) · [Pairing configuration](comparison/meta.json)

```sh
./scripts/check.sh
./scripts/fetch-reference-tools.sh
python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1
lake build LeanWebP:static Bench:static
python3 -I bench/run.py quick
python3 -I "$W11_EVIDENCE/first-control.py"
python3 -I "$W11_EVIDENCE/compare.py" build/probes/w10b-runner build/w11-first/runner tools/bench-build/runner build/w11-comparison
python3 -I "$W11_EVIDENCE/summarize.py" build/w11-comparison
python3 -I "$W11_EVIDENCE/trace.py"
python3 -I "$W11_EVIDENCE/attribution.py" "$W11_EVIDENCE"
```

The predecessor sweep is in `bench/evidence/w10b-integration/quick.tar.gz`. Unpack it and pass its profile directory to the same attribution script. Resolve this evidence commit with `git log -1 --diff-filter=A --format=%H -- bench/evidence/w11/README.md`.
