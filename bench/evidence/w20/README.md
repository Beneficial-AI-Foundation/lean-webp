# W20 reuses prepared entropy groups and carries machine-word reservoir offsets

**Recommend integrating W20.** Large, photo, tiled and mixed met all four targets in both the primary and fresh-process comparisons. The public class-balanced time ratio was **0.94157 (0.93950–0.94365)× W19** across 24 paired rounds, and **0.94674 (0.94155–0.95211)×** across eight fresh process pairs per fixture. The clean quick took **2.21105× libwebp time** (one-sided upper 2.22385×), and 0.08024× frozen (upper 0.08069×). The independently measured W19 integration quick was 2.34751× native (upper 2.35572×). Native parity is still open. [Official release results](score.json) · [Same-window estimates](comparison.json)

| Target | Required reduction | Observed reduction | Primary W20/W19 | Fresh W20/W19 | Primary / fresh |
| --- | --- | --- | --- | --- | --- |
| large | 10% | 10.92% | 0.89076 (0.88470–0.89644) | 0.86213 (0.85120–0.87880) | pass / pass |
| photo | 8% | 16.78% | 0.83224 (0.82996–0.83450) | 0.83869 (0.82848–0.84868) | pass / pass |
| tiled | 15% | 19.39% | 0.80615 (0.80276–0.80967) | 0.81203 (0.80823–0.81568) | pass / pass |
| mixed | 4% | 5.84% | 0.94157 (0.93950–0.94365) | 0.94674 (0.94155–0.95211) | pass / pass |

| Fixture | Batch median per decode W19 → W20 µs | Paired individual median ratio | Speedup in paired batches |
| --- | --- | --- | --- |
| large | 8,375.26 → 7,499.31 | 0.88743 (0.87789–0.89393) | 1.1226× |
| photo | 1,814.59 → 1,511.34 | 0.82406 (0.81253–0.83075) | 1.2016× |
| tiled | 4,386.31 → 3,525.42 | 0.80598 (0.80197–0.81307) | 1.2405× |

| Fingerprint | Value |
| --- | --- |
| Accepted W19 integration | `d62083f721b295db2d0f0050f30706e949f9a703` |
| W19 decoder | `91ddd5c10647993a37f345ebafdc45c1c44c3189` |
| W20 source | `d28560578a0588aaf14de7d699d6d5764da1e092` |
| Saved W19 and independently relinked W19 SHA-256 | `24332ddde0eb7d2b734978106910116375ad9e64e739a59c4844a71adab664c3` |
| Spans only | `68a02a94759ca70e28cc57233b35cc01ff706b7eab91fda773c4123c43453f28` |
| Machine entries and offsets only | `b2c4f931f4fe302297ee2b627bb1ca6b765ca4d389c1cbde3f413cbf105eb3db` |
| W20 combined | `affef6589a2ee0adc9ab375bdda8e2980beead7035ca8100e3e23446ef864c3c` |
| Fixed manifest SHA-256 | `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219` |
| Exclusive host window | 2026-11-24 06:49:47 UTC – 2026-11-24 06:54:08 UTC |

## Opportunity before scoring

The W19 integration profile gave whole prepared-loop counts of 627/1,018 for large, 574/1,012 for photo and 599/1,001 for tiled. Removing every sampled frame in these loops would give an optimistic 1.324868× mixed ceiling. Counting only selector, symbol and remaining pixel-loop work within those frames gives 301/1,018, 563/1,012 and 463/1,001, respectively. This gives a 1.202261× mixed ceiling, excluding separately classified cache, copy and setup work. Removing those samples still assumes zero replacement cost. P47 measured combined ratios of 0.8104 large, 0.8459 photo, 0.7155 tiled and 0.9310 mixed on a different composition. All W20 times below use the exact W19 control. [Predeclared targets and file hashes](prediction.json) · [Recount](baseline-envelope.json) · [Integrated W19 stacks](../w19-integration/quick.tar.gz) · [P47](../component-trials/p47-cumulative.tar.gz)

## Direct public comparison

| Fixture | W20/W19 batches | Fresh process pairs | W19 individual median / p95 µs | W20 individual median / p95 µs | W20/native |
| --- | --- | --- | --- | --- | --- |
| icon | 1.00702 (1.00505–1.00900) | 1.00555 (1.00070–1.01008) | 17.73 / 20.92 | 18.12 / 21.75 | 1.507 |
| large | 0.89076 (0.88470–0.89644) | 0.86213 (0.85120–0.87880) | 8,368.42 / 8,936.50 | 7,426.40 / 7,878.71 | 3.344 |
| narrow | 1.01436 (1.00905–1.01929) | 0.99868 (0.98867–1.00852) | 24.06 / 29.54 | 23.77 / 29.00 | 0.716 |
| noise | 0.99569 (0.99165–0.99869) | 1.00131 (0.99930–1.00342) | 160.69 / 176.21 | 159.90 / 178.29 | 2.122 |
| palette | 0.99639 (0.98816–1.00389) | 0.97503 (0.94893–1.00181) | 121.67 / 143.33 | 120.75 / 144.75 | 4.906 |
| photo | 0.83224 (0.82996–0.83450) | 0.83869 (0.82848–0.84868) | 1,885.96 / 1,993.54 | 1,554.15 / 1,662.21 | 3.291 |
| sprite | 1.04185 (1.03695–1.04660) | 1.00355 (0.98954–1.01792) | 35.52 / 41.29 | 36.19 / 42.71 | 1.765 |
| texture | 0.87749 (0.86574–0.88967) | 0.99413 (0.95843–1.03436) | 72.85 / 82.71 | 61.58 / 71.88 | 3.166 |
| tiled | 0.80615 (0.80276–0.80967) | 0.81203 (0.80823–0.81568) | 4,377.06 / 4,658.50 | 3,527.81 / 3,737.75 | 3.353 |

Icon, sprite and narrow bypassed the prepared loop and were 0.70%, 4.18% and 1.44% slower in the primary batches. Only icon's slowdown also appeared in the fresh-process interval (0.56% slower, 1.0007–1.0101×). Fresh sprite and narrow intervals spanned parity. Texture's apparent 12.25% primary improvement also shrank to 0.59% with a fresh interval spanning parity. The zero-hit counters and identical allocator totals rule out attributing these bypass differences to span reuse. Process placement and code layout are plausible explanations, though this experiment does not distinguish them. Icon's individual median rose 2.23% and sprite's rose 1.88%. Carry icon and sprite into independent integration measurements.

The nine development files represent eight equally weighted classes. The two palette fixtures receive equal weight within their class. The primary comparison used 24 counterbalanced paired rounds with randomized image order and 60 paired individual calls per fixture. Eight fresh process pairs per fixture ran four balanced rounds each. Paired estimates are geometric means of elapsed-time ratios; intervals use the 5th and 95th percentiles of 10,000 paired round or process-cluster bootstrap draws. [Primary batches](comparison/mixed.jsonl) · [Individual calls](comparison/latency.jsonl) · [Fresh processes](comparison/repeat.jsonl) · [Seeds and runner hashes](comparison/meta.json)

## Separating the two changes

The W19 baseline was independently rebuilt and compared byte-for-byte with its saved public runner. Both single-change arms were rebuilt over exact W19, checked directly in Lean and passed their respective native manifest comparisons. Each of the four engines occupied every order position three times per image across 12 rounds, with balanced first-order carryover. The two middle contrasts measure the incremental benefit of one change when the other is present. [All four public runners and orders](four/meta.json) · [Four-arm raw observations](four/four.jsonl) · [All image, class and mixed intervals](factorial.json)

| Fixture | Spans / W19 | Machine / W19 | Combined / spans | Combined / machine | Combined / W19 |
| --- | --- | --- | --- | --- | --- |
| icon | 0.99378 (0.99079–0.99706) | 1.01000 (1.00640–1.01356) | 1.00752 (1.00199–1.01543) | 0.99133 (0.98494–0.99894) | 1.00125 (0.99562–1.00779) |
| large | 0.93980 (0.93178–0.94683) | 0.93599 (0.92865–0.94441) | 0.91501 (0.90829–0.92164) | 0.91873 (0.91186–0.92525) | 0.85992 (0.85437–0.86579) |
| narrow | 1.00663 (1.00161–1.01121) | 0.99524 (0.99081–0.99919) | 1.00028 (0.99689–1.00360) | 1.01173 (1.00791–1.01547) | 1.00691 (1.00224–1.01116) |
| noise | 1.00801 (1.00219–1.01503) | 0.99695 (0.99149–1.00200) | 0.98765 (0.98170–0.99333) | 0.99862 (0.99382–1.00270) | 0.99557 (0.98927–1.00135) |
| palette | 0.93972 (0.93067–0.94845) | 0.96572 (0.95519–0.97589) | 1.04968 (1.03818–1.06160) | 1.02142 (1.00911–1.03375) | 0.98640 (0.97735–0.99550) |
| photo | 0.98275 (0.97829–0.98706) | 0.87995 (0.87462–0.88542) | 0.86571 (0.86332–0.86820) | 0.96684 (0.96127–0.97250) | 0.85077 (0.84641–0.85493) |
| sprite | 1.05300 (1.04793–1.05899) | 1.01655 (1.00932–1.02396) | 0.98576 (0.97911–0.99237) | 1.02111 (1.01137–1.03037) | 1.03800 (1.03241–1.04347) |
| texture | 0.99906 (0.98555–1.01351) | 1.00842 (0.99181–1.02736) | 0.98839 (0.97005–1.00711) | 0.97922 (0.96661–0.99277) | 0.98746 (0.97176–1.00299) |
| tiled | 0.88042 (0.87689–0.88391) | 0.92119 (0.91790–0.92434) | 0.92661 (0.92160–0.93177) | 0.88560 (0.88092–0.89052) | 0.81581 (0.81108–0.82099) |
| Mixed | 0.98570 (0.98265–0.98868) | 0.97219 (0.96958–0.97499) | 0.96590 (0.96306–0.96863) | 0.97932 (0.97566–0.98275) | 0.95209 (0.94893–0.95517) |

Spans alone reduced mixed time 1.43%, machine entries and offsets alone reduced it 2.78%, and both together reduced it 4.79% in the four-arm session. Machine offsets contributed more on photo (12.01% lower alone); spans contributed more on tiled (11.96% lower alone). Each change further improved the other on all three targeted fixtures. The supplemental sprite result was 3.80% slower (1.03241–1.04347×), repeating the primary direction on a zero-hit fixture; the fresh-process interval for sprite spanned parity.

## Span lengths, correctness and resource costs

The decoder tracks a borrowed group and the exclusive output position where either the row or current entropy tile ends. `span_select` proves every position in the interval selects the same group. `spanWithSide_eq` justifies computing the tile side once, with precision capped at 16. At larger precisions or zero width the span is empty and selection repeats. Refills preserve the group's proof. After an overlapping copy the next token checks its new output position against the old end; it refreshes only if required. The public `withGroup` wrapper and the span worker now share `withSelectedGroup`, which uses `Fast.Pixels.entropyTileIndex` and checked direct array access. Its proof argument erases, retaining the hot loop's direct lookup. Both missing entropy tiles and unavailable group IDs return the original error. `withGroup_eq` remains public.

The offset change reads packed table entries directly as UInt32. A zero payload or an unrepresentable singleton returns the 65535 miss sentinel. A singleton below 2^28 can encode its symbol and zero-bit width without overflow. `machineEntry_sound` proves every accepted word agrees with its natural-number table entry and width. The 64-bit reservoir, 32-bit alignment and 32-bit consumed count are synchronized with the logical reader. At most 56 consumed bits are represented and the next four lookups begin only at an offset of at most 24. The first unread miss uses the W19 long canonical continuation. Short input falls back at the same logical cursor. `run_eq` links every configuration of the pixel loop to `MultiLookup.loop`, then through the existing stream proof to `LeanWebP.decode_eq_ref`. The cache update, W18 forward copy, W19 subimage and single-group code remain in place. The header size gate precedes pixel/table allocation.

A separately linked unscored candidate counted actual refreshes, reuse decisions, available pixel lengths at acquisition, and consecutive tokens served by each group. The six bypass files recorded zero such calls. The benchmark PAM hash for each counter run matched its expected output. [Full histogram by image](events.json) · [Counter and code-generation script](codegen.py)

| Fixture | Refreshes | Reused selections | Reuse rate | Mean available pixels | Mean tokens per acquisition | Prepared pixel stores | Shared stores |
| --- | --- | --- | --- | --- | --- | --- | --- |
| large | 9,118 | 254,403 | 96.54% | 31.74 | 28.90 | 262,420 | 0 |
| photo | 8,490 | 25,005 | 74.65% | 3.98 | 3.95 | 33,327 | 0 |
| tiled | 10,097 | 122,739 | 92.40% | 15.96 | 13.16 | 130,488 | 0 |

The candidate adds a bounded number of words for the borrowed group, side length, span endpoint and live reservoir fields. The 40,960-byte cap on retained tables is unchanged. A shared destination may trigger ordinary Lean copy-on-write. The native ownership test retained the input across 15 writes, observed one shared first write, and verified that the alias retained all original pixels. The unique-input test observed 15 exclusive writes. [Native ownership observations](ownership.json)

| Arm | Hot linked code bytes | C backedges | Closure calls | C Nat mod | C Nat add | C Nat shift-right | C UInt32 add |
| --- | --- | --- | --- | --- | --- | --- | --- |
| w19 | 20528 | 3 | 0 | 6 | 31 | 15 | 0 |
| spans | 24720 | 3 | 0 | 7 | 33 | 16 | 0 |
| machine-only | 15644 | 3 | 0 | 3 | 23 | 4 | 12 |
| w20 | 17948 | 3 | 0 | 4 | 25 | 5 | 12 |

The operation counts are static call sites, not dynamic frequencies. Each release ELF was disassembled at its actual prepared-loop symbol. [All symbols, signatures and calls](codegen.json) · [W19 C](w19-go.c.gz) · [W19 assembly](w19-go.asm.gz) · [Spans assembly](spans-go.asm.gz) · [Machine-only assembly](machine-only-go.asm.gz) · [W20 C](w20-go.c.gz) · [W20 assembly](w20-go.asm.gz)

| Fixture | Wrapped allocations W19 → W20 | Requested bytes W19 → W20 | Peak RSS KiB W19 → W20 |
| --- | --- | --- | --- |
| icon | 760 → 760 | 15,056 → 15,056 | 5,232 → 5,248 |
| large | 47,518 → 47,518 | 1,147,432 → 1,147,432 | 13,968 → 13,968 |
| narrow | 400 → 400 | 8,512 → 8,512 | 5,264 → 5,264 |
| noise | 6,416 → 6,416 | 158,856 → 158,856 | 5,408 → 5,392 |
| palette | 5,093 → 5,093 | 100,672 → 100,672 | 5,456 → 5,440 |
| photo | 74,236 → 74,236 | 1,661,600 → 1,661,600 | 5,744 → 5,744 |
| sprite | 653 → 653 | 13,672 → 13,672 | 5,312 → 5,312 |
| texture | 1,622 → 1,622 | 32,232 → 32,232 | 5,440 → 5,456 |
| tiled | 71,033 → 71,033 | 1,745,056 → 1,745,056 | 9,616 → 9,600 |

Allocation calls and requested bytes matched W19 exactly on every fixture, including the three that reused groups. Allocation counts and requested bytes come from the two standard wrapped Lean allocators in separate unscored decodes. Peak RSS is a process high-water mark. [Allocation profiles](profile.json) · [Release environment and source fingerprints](run.json)

## Verification

Strict checks passed 47 release modules, 153 allowlisted theorem reports, 323 unit checks, 1,048,633 span positions and 8,960 complete prepared/frozen results plus two singleton representation boundary checks. The two full/near-end suites exercise all eight alignments, missing/omitted tables, zero-bit literals, cache references, 15-bit codes, starts at 2^65, and logical ends independent of physical backing. Existing row-crossing and long overlapping-run tests skip interior invalid groups, then check the group (or error) at the actual landing position. The complete 108,552-vector W18 copy suite, W19 continuation suites, prior transform suites, and the alias/unique assertions also passed. Each public arm matched all 28 manifest outcomes; the final candidate matched 112 public configuration comparisons, including exact and below-limit settings, and 1,000/1,000 independently encoded seeded PAM results. LSP reported no diagnostics for the changed kernel and focused suites. [Strict build, proof and tests](release-check.log) · [LSP](lsp.json) · [Manifest PAM hashes/refusals](validation.json) · [Public configuration results](configs.log) · [Seeded run](seeded.log)

## Remaining work

| Exclusive sampled stage | W19 class-balanced share | W20 share |
| --- | --- | --- |
| inverse transforms | 25.33% | 27.21% |
| pixel loop remainder | 20.64% | 16.51% |
| symbol and bit operations | 15.46% | 15.96% |
| LZ copy and run-cache update | 13.24% | 13.36% |
| prefix setup | 12.96% | 13.09% |
| other | 6.50% | 6.39% |
| table setup | 4.25% | 4.83% |
| cache operations | 1.46% | 2.30% |
| group selection | 0.16% | 0.34% |

The largest exclusive stage was inverse transforms at 27.21%. **Test P52’s post-copy cache update next.** Moving the forward cache update to machine indices and computing its shift once per run reduced palette time 30.52%, large 14.69% and mixed 6.22% in a separately built W19 control comparison. The W20 stacks still show 326/971 palette, 233/1,001 large, 85/998 tiled and 67/1,000 icon samples in post-copy cache updates. Complete removal has a **1.07564× ideal mixed ceiling**. Preserve W18's separate overlap-safe copy and compare only the subsequent cache update, including collision order; test for at least 12% lower palette, 4% lower large and 2% lower mixed time over W20. The P52 replay is identified by the SHA-256 of its private trial archive, `de777256d032466119a3812c90ab31917972bbb97c224109158669c44ff2a89e`. [P22a trial](../component-trials/p22a-run-slots.tar.gz) · [W20 disjoint sample counts](opportunities.json)

The largest of the three separately actionable envelopes belongs to streamed prefix setup (P43): **1.12165× ideal mixed**, including 319/1,000 icon and 146/1,017 narrow samples. P43B historically reduced mixed time 3.93%. Cache-absent subtract-green fusion on texture (P19b) covers 356/977 samples and has a **1.05828×** class-balanced ceiling with all other images unchanged. These three queries had disjoint sample sets in this capture. Whole-loop and whole-transform ceilings would overlap other work and are broader scopes. [P43](../component-trials/p43-streamed-descriptors.tar.gz) · [P19b](../component-trials/p19-green.tar.gz) · [Frame definitions](opportunities.py)

## Reproduction

Use a separate checkout for this evidence directory, referred to as `E` below. The arms archive includes the original three replayable patches, shared selector refactor and binary reproduction script. Standalone recompilation of the kernel for the two isolated arms used warnings-as-errors. The increment build log retains an initial elaboration error in the adapter proof and the corrected successful builds. [Sources for isolated arms](arms.tar.gz) · [Increment build log](increment-build.log) · [Spans manifest](spans-validation.json) · [Machine-only manifest](machine-only-validation.json)

```sh
git switch --detach d62083f721b295db2d0f0050f30706e949f9a703
./scripts/fetch-reference-tools.sh
bash bench/build.sh
mkdir -p build/w20-tools build/w20-increments/src build/w20-base build/probes/prepared-spans-port
cp tools/bench-build/runner build/probes/w19-runner
tar xzf bench/evidence/w19-integration/quick.tar.gz -C build/w20-base
tar xzf "$E/arms.tar.gz" -C build/w20-tools
cp build/w20-tools/patches/*.patch build/probes/prepared-spans-port/
cp build/w20-tools/scripts/polish.py build/w20-tools/
cp LeanWebP/Decoder/Fast/PreparedKernel.lean build/w20-tools/base-kernel.lean
cp scripts/axioms.lean build/w20-tools/base-axioms.lean
git archive HEAD LeanWebP Bench Cli LeanWebP.lean Tests scripts lakefile.toml lean-toolchain lake-manifest.json | tar -x -C build/w20-increments/src
sh build/w20-tools/scripts/build-arms.sh
git switch --detach d28560578a0588aaf14de7d699d6d5764da1e092
./scripts/check.sh
python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1
python3 -I bench/run.py quick
python3 -I "$E/compare.py" build/w20-increments/w19/runner tools/bench-build/runner build/w20-direct-replay
python3 -I "$E/four.py" build/w20-increments/w19/runner build/w20-increments/spans/runner build/w20-increments/machine-only/runner tools/bench-build/runner build/w20-factorial-replay
python3 -I "$E/summarize.py" build/w20-direct-replay
python3 -I "$E/analyze-four.py" build/w20-factorial-replay
python3 -I "$E/codegen.py"
python3 -I "$E/opportunities.py" "$E"
```

The evidence commit can be resolved with `git log -1 --diff-filter=A --format=%H -- bench/evidence/w20/README.md`.
