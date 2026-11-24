# W12 constructs simple prefix codes directly

**Recommend integrating `c50c767`.** W12 reduced narrow time **29.04%** and eight-class mixed time **6.95%** against W11, clearing the predeclared 20% and 3% targets. The independent repeat across eight fresh process pairs per image found **29.51% less narrow time** and **6.56% less mixed time** (mixed ratio 0.9344, bounds 0.9317–0.9372). The dedicated narrow median fell from 44.08 to 33.63 µs, a 23.72% reduction. Icon time fell 5.70% in the primary comparison and 6.39% in the repeat. [Paired, individual and fresh-process results](comparison.json)

| Identity | Value |
| --- | --- |
| W11 accepted integration | `d85b76c9f49e545d8e2a599466a378b73cc74f58` |
| W11 decoder | `c399fe116860f1c7925ffa124fc60e8bb54bd773` |
| W12 clean source | `c50c76791ef619ef9c7149a6694be1143ff83e07` |
| W11 public SHA-256 | `928e9eb7b22682099f97cc804b63d1df390528551e434a4574e1350ae9b1001c` |
| W12 public SHA-256 | `ebc478fe77e2f1d859ab5d1ed561222697ca219d762b39b59b69f2aa8adaad2a` |
| Manifest SHA-256 | `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219` |
| Exclusive CPU7 window | 2026-11-24 04:13:11 UTC – 2026-11-24 04:16:25 UTC |

## Public decoder timing

The official clean quick took **4.11321× native** (one-sided 95% upper 4.12872×) and **0.14914× frozen** (upper 0.14970×). The independent integrated W11 quick took **4.35586× native** (upper 4.37096×). The same-session mixed ratio for W12/W11 was **0.9305 (0.9284–0.9326)**. Both public executables ran on the same nine hashed development inputs. The two palette inputs share a class; its equal-weight paired ratio was 0.9955 (0.9914–0.9995). [Official time, throughput and RSS](score.json) · [Official raw pairs](paired.jsonl) · [Paired and fresh-process estimates](comparison.json)

| Input | W12/W11 paired (5th–95th) | W12/W11 fresh processes (5th–95th) | W11 individual median / p95 µs | W12 individual median / p95 µs | W12/native |
| --- | --- | --- | --- | --- | --- |
| dev-icon | 0.9430 (0.9378–0.9496) | 0.9361 (0.9330–0.9391) | 29.75 / 36.29 | 27.83 / 32.00 | 2.852 |
| dev-large | 1.0081 (1.0018–1.0139) | 0.9979 (0.9910–1.0053) | 15,579.65 / 16,410.88 | 15,627.17 / 16,516.08 | 6.910 |
| dev-narrow | 0.7096 (0.7061–0.7129) | 0.7049 (0.7015–0.7082) | 44.08 / 50.12 | 33.63 / 39.00 | 1.185 |
| dev-noise | 0.9903 (0.9874–0.9927) | 0.9918 (0.9870–0.9966) | 426.90 / 450.83 | 421.42 / 461.29 | 6.066 |
| dev-palette | 1.0146 (1.0063–1.0228) | 0.9897 (0.9785–0.9992) | 150.17 / 178.08 | 152.06 / 183.33 | 5.807 |
| dev-photo | 0.9882 (0.9814–0.9940) | 0.9901 (0.9865–0.9935) | 2,536.40 / 2,652.21 | 2,518.19 / 2,621.12 | 5.360 |
| dev-sprite | 0.9189 (0.9150–0.9223) | 0.9219 (0.9180–0.9264) | 87.31 / 99.67 | 80.21 / 91.21 | 4.958 |
| dev-texture | 0.9305 (0.9218–0.9394) | 0.9893 (0.9693–1.0116) | 96.42 / 106.96 | 83.81 / 102.25 | 4.340 |
| dev-tiled | 0.9768 (0.9729–0.9805) | 0.9802 (0.9773–0.9830) | 4,772.12 / 4,992.75 | 4,655.35 / 4,861.21 | 4.333 |

Of the three prepared streams, photo and tiled were faster in both comparisons. Large was 0.81% slower in the persistent pair, then 0.21% faster with fresh processes and bounds spanning parity. Unpacked palette’s 1.46% primary slowdown also reversed: the repeat measured 1.03% less time. Texture gained 6.95% in the persistent pair, but its 0.9893× fresh estimate included parity. Sprite’s improvement reproduced at 7.80%. **No primary time regression reproduced across process starts.**

The independent W11 integration had measured noise 0.99% slower than W10b. Against that exact W11 runner, W12 reduced noise time by 0.97% in the primary and 0.82% in fresh processes. This resolves the question of an additional W12 noise slowdown. W12 and W10b were measured in separate sessions, so these figures do not establish a direct W12/W10b ratio. [Independent W11/W10b noise comparison](../w11-integration/noise/score.json)

Each primary image ran in 24 paired rounds with a randomized starting order and alternating order thereafter. Fixture order was shuffled in each round. Sixty individual calls per engine and image followed, with both orders represented equally. The separate repeat then started eight new W11/W12 process pairs per image, balanced their startup order, and measured four alternating rounds per pair. The displayed intervals are the 5th and 95th percentiles of 10,000 bootstrap draws. Primary estimates resample whole rounds and fresh-process estimates resample process pairs. All 162 official, 432 direct and 576 fresh-process batches met the 100 ms minimum. [Order, seeds and fingerprints](comparison/meta.json) · [Direct batches](comparison/mixed.jsonl) · [1,080 individual latencies](comparison/latency.jsonl) · [Fresh-process batches](comparison/repeat.jsonl)

## Header construction and resources

The public parser validates the first symbol before reading the optional second one. It returns an existing zero-bit `PrefixCode.single` for a single name or two identical names. For distinct names it constructs the existing canonical representation with one 16-slot histogram and two ascending symbols. Slot zero is the number of uncoded symbols, slot one is two, and the other counts are zero. The normal-format branch calls the same normal-code and code-length-code builders. The sealed reference graph, image size gate, logical reader limits, prepared-table admission and 40,960-byte retained table bound are preserved.

**Descriptor allocation bound.** On this 64-bit release ABI a distinct pair allocates at most three descriptor objects: the 16-word histogram, the two-word symbol array, and the two-field canonical constructor. The generated C preallocates the exact array capacities and all pushes use unique arrays. Two 24-byte array headers, 18 eight-byte slots and a 24-byte constructor occupy **216 bytes** before allocator rounding. A singleton or duplicate uses at most a 16-byte one-field constructor. These bounds cover successful descriptor construction after reading and validating the fields; they omit reader/result objects and allocator metadata. Public alphabets have at most 2,328 symbols, so both names and counts fit immediate Nats. For the theorem’s arbitrary natural alphabet, an arbitrarily large zero-slot count can also require a bigint proportional to the bit length of the alphabet. The number of vector slots remains fixed. [ABI and generated code checks](headers.log) · [Constructor source](../../../LeanWebP/Decoder/Fast/SimpleCode.lean)

| Image | Single / pair / duplicate / normal | Length slots avoided | W11 → W12 allocation calls | W11 → W12 requested bytes | W11 → W12 peak RSS KiB |
| --- | --- | --- | --- | --- | --- |
| dev-icon | 1 / 1 / 0 / 3 | 296 | 1,524 → 1,523 | 30,192 → 30,336 | 5,328 → 5,360 |
| dev-large | 29 / 7 / 0 / 34 | 6,624 | 106,892 → 106,841 | 2,324,984 → 2,325,288 | 14,064 → 14,064 |
| dev-narrow | 10 / 2 / 0 / 3 | 2,424 | 894 → 876 | 18,008 → 18,040 | 5,280 → 5,248 |
| dev-noise | 2 / 0 / 0 / 3 | 296 | 71,065 → 71,061 | 1,414,376 → 1,414,312 | 5,376 → 5,376 |
| dev-palette | 1 / 0 / 0 / 4 | 256 | 6,414 → 6,412 | 127,112 → 127,080 | 5,520 → 5,504 |
| dev-photo | 13 / 7 / 0 / 20 | 3,392 | 203,024 → 203,005 | 4,126,352 → 4,127,168 | 5,840 → 5,840 |
| dev-sprite | 3 / 4 / 0 / 3 | 1,360 | 1,291 → 1,289 | 25,800 → 26,408 | 5,376 → 5,376 |
| dev-texture | 1 / 0 / 0 / 4 | 256 | 2,751 → 2,749 | 54,832 → 54,800 | 5,504 → 5,504 |
| dev-tiled | 127 / 18 / 0 / 40 | 29,344 | 97,326 → 97,090 | 2,255,752 → 2,254,856 | 9,696 → 9,680 |

Across the nine files there were 187 single-name, 39 distinct-pair and 114 normal headers. The 12 simple headers on narrow avoided 2,424 length entries. The two on icon avoided 296. Wrapped allocation calls fell by 335 over one decode of each image, while requested bytes rose by 880. Peak RSS differences ranged from −32 to +32 KiB. The form counts come from an independently linked, untimed tracing runner that checked all nine PAM hashes. Avoided length slots sum the original alphabet lengths over simple headers; this does not count every traversal of those arrays. The official allocation runner observes two external entry points and excludes allocator-internal activity. The byte sum is the amount requested over a complete decode, whereas RSS includes code and other process memory. [Observed forms and alphabets](headers.json) · [Trace recipe](headers.py) · [W12 allocator profile](profile.json) · [Integrated W11 baseline](../w11-integration/quick.tar.gz)

## Proof and release checks

`Fast.SimpleCode.build_pair` proves that the frozen builder on a vector marked at two valid indices returns exactly the direct descriptor, including when those indices coincide or arrive in reverse order. `Fast.SimpleCode.build_single` specializes that result to one mark. `Fast.CodeLengths.readSimple_eq` relates the complete result to the reference simple-form reader with the frozen builder, for every natural alphabet and bounded reader. Each branch preserves the first error, full payload and, on success, the resulting cursor. `Fast.CodeLengths.readPrefixCode_eq_ref` includes the form flag and normal branch. The existing `LeanWebP.decode_eq_ref` carries this equality to the public entry for all inputs and configurations.

Lean LSP checked both component modules and the unit cases. It discharged the final equality linking the specialized parser to the frozen public reader. The new tests cover narrow and wide first fields, reversed and duplicate names, empty alphabets, exact range errors and every short ending of a wide two-name header (0–18 available bits) with physically present trailing bytes. Exact-end singletons are decoded again to verify zero consumption. The release check passed **211 unit cases, 37 release modules and 108 audited declarations**. All **28 manifest cases** passed, including 17 exact public PAMs and 11 refusal records, and pinned libwebp 1.3.2 matched **1,000/1,000** independent seeded cases. [Release and axiom checks](release-check.log) · [Manifest validation](validation.json) · [Seeded conformance](conformance-1000.log)

## Independent profile and next experiment

The integrated W11 profile contained **309/1,015 narrow** and **88/984 icon** samples inside simple header parsing. Removing the corresponding observed fractions from each image’s time and geometrically combining within and across eight classes gives an ideal speedup of **1.0768×**. The earlier worker sweep found **332/999** and **74/1,025**, giving **1.0814×**. The P9 trial added to sparse ordering reduced mixed time by 5.51% on W3. [Independent baseline attribution](attribution-w11.json) · [W11 worker attribution](../w11/attribution-w11.json) · [Isolated component trial](../component-trials/p9-simple.tar.gz)

On W12 the same inclusive test recognizes the new reader as well as its predecessor. Before/after simple-header samples were 309/1015, 42/1006 for narrow and 88/984, 11/998 for icon. Removing all remaining simple-header cost now has a **1.0091× mixed ceiling**. The exclusive table assigns every sample to exactly one category. Inclusive ceilings overlap and should be considered individually. [Post-change counts and ceilings](attribution-w12.json) · [Classifier](attribution.py)

| Exclusive stage | W11 class-balanced share | W12 class-balanced share |
| --- | --- | --- |
| inverse transforms | 25.72% | 27.46% |
| prefix setup | 23.86% | 21.43% |
| symbol and bit operations | 15.72% | 16.36% |
| pixel loop remainder | 14.99% | 15.49% |
| LZ copy and run-cache update | 12.43% | 12.22% |
| other | 3.63% | 3.53% |
| table setup | 2.32% | 2.07% |
| cache operations | 1.10% | 1.19% |
| group selection | 0.23% | 0.25% |

**Next measured experiment: P16’s fused builder for normal headers.** Its immediate predecessor in the archived trial already included P9. There it lowered icon median latency 14.51% and mixed time 3.60%, with noise 2.35% slower. On W12 the generic fast builder accounts for 256/998 icon and 162/1,006 narrow samples, giving a 1.0975× ideal mixed ceiling for eliminating that builder entirely. Test for at least 10% lower icon latency and 2.5% lower mixed time, with an independent process comparison on noise. Predictor work is the larger separate opportunity: the whole predictor loop has a 1.2177× mixed ceiling, with 595/1,026 sprite and 290/1,005 large samples. The revised P28 predictor trial reduced mixed time 6.20% on the later P25 projection, which contains other transform changes; its incremental result against this exact W12 implementation is unmeasured. [P16 component evidence](../component-trials/p16-fused.tar.gz) · [W12 counts and inclusive ceilings](attribution-w12.json)

## Reproduction

Save the W11 runner from the accepted integration checkout before rebuilding and verify its SHA-256 above. From clean W12 source use a separate checkout to supply the evidence directory in `$W12_EVIDENCE`. Use fresh output directories. The official quick builds the public/frozen/native executable and validates all 28 inputs again. The untimed trace and profile aggregation can run after the timing reservation. [Official build](build.log) · [Release and input fingerprints](run.json)

```sh
./scripts/check.sh
./scripts/fetch-reference-tools.sh
python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1
python3 -I bench/run.py quick
python3 -I "$W12_EVIDENCE/compare.py" build/probes/w11-runner tools/bench-build/runner build/w12-comparison
python3 -I "$W12_EVIDENCE/summarize.py" build/w12-comparison
python3 -I "$W12_EVIDENCE/headers.py"
python3 -I "$W12_EVIDENCE/attribution.py" "$W12_EVIDENCE"
```

The integrated baseline sweep is archived in `bench/evidence/w11-integration/quick.tar.gz`. Unpack the archive and apply the same attribution script to its root. Resolve the evidence revision with `git log -1 --diff-filter=A --format=%H -- bench/evidence/w12/README.md`.
