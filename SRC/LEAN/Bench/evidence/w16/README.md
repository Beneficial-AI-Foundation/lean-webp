# W16 decodes consecutive RGB literals with native cursors

The primary noise target passed. The mixed improvement fell 0.32 percentage points short of its 3% target. Against the exact W15 decoder, dev-noise batch time fell **25.72%** and class-balanced mixed time fell **2.68%**. The noise medians were **262.13 → 194.73 µs/decode** in the counterbalanced batches. Eight independently started process pairs per image measured noise at 0.73450 (0.73279–0.73620)× W15 and mixed at 0.96248 (0.95925–0.96597)×. The clean official quick measured **3.19900× native** (one-sided 95% upper 3.20998×) and 0.11634× frozen (upper 0.11687×). [Official score](score.json) · [Direct results](comparison.json)

| Measurement identity | Value |
| --- | --- |
| Accepted W15 integration | `db106c773b0474de3b142b65c0dd8cb1219912f6` |
| W15 source | `1fffc34030794852af1d7e1c4d3845c3e1d4e04e` |
| W16 clean source | `3c54a84d60c1c2ab11245f63ef6dd4090d17460e` |
| W15 runner SHA-256 | `6d214dbfe067bbafaea30ba2c6f8cab6caf9be4b8ee5a3fccb49c1077e54920c` |
| W16 runner SHA-256 | `9238e346dd4ae01efde0b952807e78b20847df335dd22f05d6d8b097f89299fb` |
| dev-noise SHA-256 | `b573703e1ea6fef1e5f83382e227407c861846b7fdcdec3dbbef2de12e1da968` |
| Frozen manifest SHA-256 | `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219` |
| Exclusive CPU7 start and release | 2026-11-24 05:21:36 UTC – 2026-11-24 05:24:52 UTC |

The predeclared targets were at least **20% lower dev-noise batch time** and **3% lower mixed time**. Before timing, the published W15 classifier reproduced a **1.242946× ideal mixed ceiling** for the entire single-group loop from the independent integration sweep. Dev-noise contributed 836/1014 loop samples, including 35 with a scalar table-decode frame. The W15 worker’s envelope was 1.21972×, and its independent integration quick measured 3.27628× native (upper 3.28635×). The earlier isolated P18/P11 experiment measured 0.7386× dedicated noise and 0.9583× mixed. [Predecessor stacks](../w15-integration/quick.tar.gz) · [W15 attribution](attribution-w15.json) · [Isolated P18](../component-trials/p18-literal-burst.tar.gz)

## Timing and variation

| Input | W16/W15 batch time (5th–95th) | Fresh processes (5th–95th) | W15 individual median / p95 µs | W16 individual median / p95 µs | W16/native |
| --- | --- | --- | --- | --- | --- |
| dev-icon | 1.01674 (1.00825–1.02734) | 0.99799 (0.99496–1.00107) | 18.44 / 21.50 | 18.58 / 23.00 | 1.514 |
| dev-large | 0.99704 (0.99284–1.00139) | 0.99842 (0.99085–1.00605) | 15,522.56 / 16,063.38 | 15,351.23 / 16,012.58 | 6.812 |
| dev-narrow | 1.03029 (1.02269–1.03864) | 0.99697 (0.99439–0.99985) | 27.35 / 33.92 | 27.94 / 34.83 | 0.885 |
| dev-noise | 0.74282 (0.73863–0.74707) | 0.73450 (0.73279–0.73620) | 275.46 / 304.33 | 210.04 / 233.38 | 2.844 |
| dev-palette | 1.02917 (1.02395–1.03572) | 0.98852 (0.98281–0.99429) | 131.60 / 158.38 | 134.13 / 157.33 | 5.490 |
| dev-photo | 0.99550 (0.99057–0.99994) | 1.00089 (0.99748–1.00472) | 2,433.23 / 2,526.21 | 2,416.77 / 2,662.96 | 5.143 |
| dev-sprite | 1.00161 (0.99859–1.00461) | 1.00478 (0.99820–1.01167) | 73.96 / 87.58 | 71.87 / 81.67 | 4.484 |
| dev-texture | 1.02865 (1.01764–1.03898) | 1.00958 (0.98509–1.03761) | 74.65 / 101.58 | 77.83 / 100.38 | 3.779 |
| dev-tiled | 0.99296 (0.99070–0.99520) | 0.99968 (0.99508–1.00428) | 4,572.54 / 5,031.29 | 4,540.27 / 4,800.62 | 4.280 |

The paired individual noise median ratio was 0.76252 (0.75135–0.77072)×. For mixed, the primary estimate was 0.97316 (0.97081–0.97555)×. Unpacked palette and tiled have equal weight within their class, which measured 1.01090 (1.00823–1.01417)×. Four bypass fixtures were slower in the primary session, with intervals above parity: narrow (+3.03%), unpacked palette (+2.92%), texture (+2.87%) and icon (+1.67%). Fresh process pairs put narrow and unpacked palette below parity and their icon interval included parity. Fresh texture was 1.00958× W15 with a 0.98509–1.03761 interval and individual process-pair estimates from 0.9658× to 1.1073×. Sprite’s small increases included parity in both sessions; large, photo and tiled showed no reproducible regression. The primary’s 2.68% mixed saving missed the target by 0.32 percentage points, while the fresh-process saving was 3.75%. Keep both results for the integration decision. The hot texture copy, transform and scalar decoder functions have equal linked sizes in both public runners, each 928 bytes later in W16. The measurements leave the cause of the process variation unresolved. [Linked code layout](layout.json) · [Earlier texture measurements](../w15/README.md)

The official run used the frozen nine-image development corpus. The direct comparison randomized image order and alternated the first engine in each image’s 24 rounds. Both engines performed 60 separately timed single calls per image. The repeat used eight independent process pairs per image, four alternating rounds per process pair, and balanced launch order. Intervals resample full paired rounds or process clusters with 10,000 draws. Absolute allocation and profile measurements ran separately from the paired timing. [Seeds and timestamps](comparison/meta.json) · [432 paired batch observations](comparison/mixed.jsonl) · [1,080 individual calls](comparison/latency.jsonl) · [576 fresh-process batch observations](comparison/repeat.jsonl) · [162 official batch observations](paired.jsonl)

## Correctness and resource bounds

The single-group eligibility check runs after the public header allocation gate and before table setup. Once per admitted group, W16 checks for an absent cache, three prepared RGB tables, a singleton alpha, and machine-representable input and output bounds. The burst borrows the three tables and precomputes the alpha bits. Each hit advances the output cursor by one independent of bit consumption. A short logical window, nonliteral green or failed lookup returns the exact pre-token reader, output vector and index. The complete token decoder resumes from that point and can perform an overlapping copy before the next span. Other table shapes, cache states or capacities retain the preceding single-token path.

`Lookup8.entry_of_raw` identifies each native table read; `BulkWindow.gatherU_eq` identifies the machine-indexed gather with the bounded W15 word. Successful steps certify exact pixel and reader through `Step.correct` and `BulkLiteral.Hit.sound`. The type of `LiteralBurst.span` certifies `Related` for each return, including monotone pixel progress and full reference equivalence with the same absent cache. `LiteralBurst.loop_eq_ref`, `dispatch_eq_ref` and `decode_eq_ref` link through the real prepared and public paths to `LeanWebP.decode_eq_ref`. The native capacity guard requires `8 * bytes + 32 < USize.size` and `pixels < USize.size`. Tests cover both sides of the capacity thresholds without giant allocations, an unrepresentable initial position, every bit offset, misses in all three RGB channels, missing tables, absent and present cache, zero-width tails, first invalid copy and overlapping copy. The strict run passed 317 tests and 139 audited declarations across 44 release modules; all 28 manifest outcomes (17 full PAMs and 11 refusals) and 1,000/1,000 seeded libwebp comparisons matched. [Lean LSP](lsp.json) · [Dispatch link](local-link.json) · [Public theorem](public-link.json) · [Release audit](release-check.log) · [Manifest PAM hashes and refusals](validation.json) · [Independent conformance](conformance-1000.log)

The released C span takes five native indices. On a hit it performs five logical byte loads, six byte loads from three proved tables, and a single typed array store before a direct tail backedge. The proof records erase, and the exit reconstructs a reader and result. The temporary machine state is constant across image and group sizes. `Shape.payloadBytes` proves that the borrowed payloads total exactly 1,536 bytes. No extra table is built. The original single-group limit of 2,560 payload bytes and global prepared limit of 40,960 remain valid. [Emitted hot loop](LiteralBurst.c.gz) · [Generated C checks](codegen.json)

A separate instrumented link reproduced the nine development PAM hashes. Noise entered 600 bursts and wrote 5,800 of 6,400 pixels on the machine path. Of these bursts, 56 produced zero pixels; median length was 6, p95 was 29, and the longest wrote 81. All 5,800 stores saw an exclusive backing array. No other development image entered a burst. [Lengths and shared stores](events.json) · [Counter source](codegen.py)

| Image | W15 → W16 wrapped allocation calls | W15 → W16 requested bytes | W15 → W16 peak RSS KiB |
| --- | --- | --- | --- |
| dev-icon | 759 → 759 | 15,032 → 15,032 | 5,360 → 5,104 |
| dev-large | 81,584 → 81,584 | 1,819,880 → 1,819,880 | 14,080 → 13,824 |
| dev-narrow | 398 → 398 | 8,456 → 8,456 | 5,360 → 5,104 |
| dev-noise | 16,859 → 17,462 | 353,448 → 372,744 | 5,520 → 5,248 |
| dev-palette | 5,092 → 5,092 | 100,648 → 100,648 | 5,568 → 5,312 |
| dev-photo | 190,715 → 190,715 | 3,881,208 → 3,881,208 | 5,856 → 5,584 |
| dev-sprite | 651 → 651 | 13,624 → 13,624 | 5,424 → 5,184 |
| dev-texture | 1,621 → 1,621 | 32,208 → 32,208 | 5,568 → 5,328 |
| dev-tiled | 83,014 → 83,014 | 1,973,016 → 1,973,016 | 9,712 → 9,472 |

Wrapped Lean allocator counters report requested storage per decode; process RSS includes linked code and allocator state. Dev-noise used +603 wrapped calls (+3.58%) and +19,296 requested bytes per decode (+5.46%). Across the eight bypass images the wrapped allocation counts and requested bytes matched exactly. An exit materializes the boundary state; the aggregate counters do not identify individual allocation sites. [Profiles and counters](profile.json)

## Remaining cost and next experiment

| Exclusive stage | W15 | W16 |
| --- | --- | --- |
| inverse transforms | 31.15% | 30.95% |
| symbol and bit operations | 16.62% | 17.10% |
| pixel loop remainder | 18.82% | 16.26% |
| LZ copy and run-cache update | 14.38% | 15.57% |
| prefix setup | 10.15% | 11.33% |
| other | 4.44% | 4.37% |
| table setup | 2.97% | 3.07% |
| cache operations | 1.25% | 1.10% |
| group selection | 0.22% | 0.24% |

Test **P33’s wide-code continuation** as the next independent change to this path. Noise recorded 320/1006 samples in the machine span and 412 in the enclosing decoder outside that span, including 267 with canonical stepping or bit reads. Eliminating the canonical-step or bit-read samples alone gives a **1.03931×** ideal mixed ceiling. Removing visible scalar table-decode frames in that fallback gives an ideal class-balanced 1.00719× speedup; removing everything outside the span in the enclosing decoder gives a broader 1.06807× envelope. The whole single-group loop ceiling is 1.17654× on W16 versus 1.24295× on W15. P33 measured 0.7671× noise and 0.9720× mixed versus its P25 control. Target at least 15% lower noise and 1.5% lower mixed time on W16, with fresh process comparisons for texture and all bypass images. Predictor spans are a separate candidate with a 1.25951× whole-predictor ceiling. These ceilings remove an inclusive sample share per image and take equal-class geometric means; the stage table assigns each sample once. [Post-profile attribution](attribution-w16.json) · [P33 source and measurements](../component-trials/p33-burst-wide.tar.gz)

## Reproduction

Save the W15 runner from the accepted integration checkout. On the clean W16 source revision, point `W16_EVIDENCE` to an external checkout of this evidence directory; direct comparisons require a fresh output directory. For the independent pre-profile, unpack the W15 integration archive and pass its root to the same attribution script. [Run identity, tools and hashes](run.json) · [Comparison driver](compare.py) · [Attribution script](attribution.py)

```sh
./scripts/check.sh
./scripts/fetch-reference-tools.sh
python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1
python3 -I bench/run.py quick
python3 -I "$W16_EVIDENCE/compare.py" build/probes/w15-runner tools/bench-build/runner build/w16-comparison
python3 -I "$W16_EVIDENCE/summarize.py" build/w16-comparison
python3 -I "$W16_EVIDENCE/codegen.py"
python3 -I "$W16_EVIDENCE/attribution.py" "$W16_EVIDENCE"
```

Resolve the evidence commit with `git log -1 --diff-filter=A --format=%H -- bench/evidence/w16/README.md`.
