# W22 prefix-code construction

Source `f4b41dc026ab4bd0acfad4f27e7cfd8e8ee3ee03` took **1.81978× libwebp v1.6.0 decode time** across eight development classes (one-sided upper 95% bound 1.82531×). The W21 comparison ran on CPU7 from 2026-11-24T07:27:26Z to 2026-11-24T07:32:13Z. The 24 paired rounds gave mixed time 0.9071 (0.9050–0.9093) relative to W21. Eight fresh process pairs per image gave 0.9215 (0.9178–0.9258). Both sets exceeded the 9% icon, 7% noise and 4% mixed reduction targets. Full-corpus qualification remains open.

One change streams admitted descriptors into stable width buckets while the parser consumes lengths. The other writes the final 512-byte primary lookup payload directly, eliminating a staging vector. The 12-round four-arm comparison measured mixed factors of 0.9666 for table writes alone, 0.9618 for descriptor streaming alone, and 0.9266 for both together. [Four-arm comparisons](factorial.json)

| Input | W22/W21 sustained | W22/W21 fresh launches | W22/libwebp | Descriptors streamed | Tables written | Requested bytes W21 → W22 |
|---|---:|---:|---:|---:|---:|---:|
| icon | 0.8669 (0.8636–0.8700) | 0.8744 (0.8721–0.8771) | 1.271 | 3/3 | 0/0 | 15,120 → 15,072 |
| large | 0.9550 (0.9493–0.9609) | 0.9624 (0.9482–0.9763) | 2.623 | 34/34 | 32/55 | 1,147,496 → 670,216 |
| narrow | 0.9174 (0.9118–0.9230) | 0.9152 (0.9100–0.9208) | 0.659 | 3/3 | 0/0 | 8,552 → 8,504 |
| noise | 0.8511 (0.8463–0.8562) | 0.8470 (0.8429–0.8507) | 1.854 | 3/3 | 3/5 | 158,896 → 139,280 |
| palette | 1.0511 (1.0357–1.0662) | 1.0117 (0.9687–1.0585) | 3.846 | 4/4 | 0/0 | 100,704 → 100,640 |
| photo | 0.8955 (0.8900–0.9001) | 0.9029 (0.9000–0.9056) | 2.951 | 20/20 | 19/25 | 1,661,640 → 1,365,496 |
| sprite | 0.9448 (0.9372–0.9528) | 0.9570 (0.9497–0.9649) | 1.674 | 3/3 | 0/0 | 13,712 → 13,664 |
| texture | 0.8671 (0.8586–0.8764) | 0.9723 (0.9473–1.0016) | 1.806 | 4/4 | 0/0 | 32,240 → 32,176 |
| tiled | 0.8896 (0.8808–0.8957) | 0.8900 (0.8883–0.8919) | 2.847 | 40/40 | 52/175 | 1,745,120 → 914,048 |

The palette input regressed in the primary comparison. Its fresh-process ratio was 1.0117 (0.9687–1.0585). It used no primary lookup tables. Earlier P57 evidence raised an icon p95 concern. On W21 versus W22, eight process pairs with 121 single calls per engine and fixture gave a p95 ratio of 0.9015 (0.8914–0.9109) for icon and 0.9227 (0.9103–0.9364) for narrow. All parenthesized intervals give the bootstrap 5th and 95th percentiles. Fresh-process and p95 intervals resample complete process pairs. [Individual-call measurements](tail.json) · [Paired raw data and metadata](comparisons.tar.gz)

The public entry point and its unconditional frozen refinement cover both changes. Table construction retains the 512-byte payload bound and the existing 40,960-byte multi-group cap. Streamed descriptors admit at most 2,328 alphabet positions and 16 stable buckets. The existing fallback handles short logical windows and ineligible lengths. The 51-module source audit returned 168 allowlisted theorem reports. The full suite included 323 unit checks, 2,048 per-key entry comparisons and 19 streamed-descriptor edge cases. Each public arm matched all 28 manifest records, 1,000 seeded libwebp v1.3.2 cases and 575 configuration/boundary results. The public manifest validation uses the CLI for refusals and the actual public runner for complete pixels. [Release checks](main-strict.log) · [Language-server diagnostics and goals](lsp.json) · [Per-arm validation](validation.tar.gz) · [Sampled profiles, allocations and linked code](profiles.tar.gz)

## Reproduction

Use the W22 production source above and the W22 evidence directory from this PR. Build the pinned tools with the repository’s benchmark harness. Run the arm rebuild script from the repository root with a new directory. It applies the archived patches to W21. The comparison scripts expect an idle CPU7 and new output directories.

```sh
python3 -I bench/run.py quick --out build/bench/w22-reproduction
E=/path/to/w22-evidence
sh "$E/rebuild.sh" build/w22-reproduction-arms
B=build/w22-reproduction-arms/bin
python3 -I "$E/compare.py" "$B/w21/runner" "$B/both/runner" build/w22-reproduction-pairs
python3 -I "$E/four.py" "$B/w21/runner" "$B/direct/runner" "$B/descriptors/runner" "$B/both/runner" build/w22-reproduction-four
python3 -I "$E/summarize.py" build/w22-reproduction-pairs
python3 -I "$E/tail.py" build/w22-reproduction-pairs/tail.jsonl
python3 -I "$E/analyze-four.py" build/w22-reproduction-four
```

[Exact build identifiers](run.json) · [Code, attribution and table counts](census.json) · [Full official quick run and stack samples](quick.tar.gz)
