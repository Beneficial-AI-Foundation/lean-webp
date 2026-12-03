# W23 palette traversal and byte-spaced literals

Source commit `e54f0c78fa2e2592d5288c43b80069f0a591fcb7`, based on published W22 source `f4b41dc026ab4bd0acfad4f27e7cfd8e8ee3ee03`. The official W23 quick run took **1.77326× libwebp v1.6.0 time** (upper 95% bound 1.78299×) across eight development classes. It remains above parity. The quick run verified all 28 frozen manifest inputs.

The 24-round paired W23/W22 comparison measured class-balanced ratio **0.94354** (0.94218–0.94497). Eight independent process sets measured **0.94966** (0.94509–0.95419). Input ratios follow.

| Class | W23/W22 ratio (bootstrap 5th–95th percentiles) |
|---|---:|
| icon | 0.9917 (0.9882–0.9956) |
| large | 0.9818 (0.9774–0.9861) |
| narrow | 1.0017 (0.9988–1.0048) |
| noise | 0.8366 (0.8342–0.8392) |
| palette | 0.7982 (0.7937–0.8034) |
| photo | 1.0132 (1.0097–1.0165) |
| sprite | 1.0256 (1.0205–1.0311) |
| texture | 0.9282 (0.9192–0.9378) |

Photo and sprite regress in the 24-round paired results. Narrow is marginally slower. The eight launch sets include individual median and p95 records. Icon single-call p95 ratio is 1.0061 (0.9986–1.0142); narrow is 0.9848 (0.9704–0.9988).

Five-arm counterbalanced comparison separates byte-spaced literals, full-byte palette traversal and single-store traversal. The equal-class results versus W22 follow.

| Variant | Mixed ratio (bootstrap 5th–95th percentiles) |
|---|---:|
| bytes_over_w22 | 0.9747 (0.9694–0.9802) |
| palette_over_w22 | 0.9840 (0.9791–0.9890) |
| stores_over_palette | 0.9801 (0.9752–0.9850) |
| stores_over_w22 | 0.9645 (0.9600–0.9689) |
| w23_over_bytes | 0.9686 (0.9647–0.9726) |
| w23_over_stores | 0.9788 (0.9758–0.9816) |
| w23_over_w22 | 0.9441 (0.9390–0.9488) |

Profiles cover all nine development images for W22 and all four W23 comparison arms. Raw timing observations, profiles, source patches, scores, and quick validation are preserved in this directory. The W23 source strict check reports 52 modules and 171 allowlisted theorem reports. Each arm passed 28 manifest records and 1,000 seeded libwebp 1.3.2 conformance cases. Directed component checks report 2,700 palette, 684 pixel-map, and 80 byte-width/continuation cases.

Reproduce quick run with `python3 -I bench/run.py quick --out build/bench/w23-reproduction`. Rebuild variants by applying the archived patches to W22 source, then use the archived raw scripts and harness. Timed source files are in `raw/`.
