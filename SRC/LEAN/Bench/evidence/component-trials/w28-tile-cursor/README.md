# W28: carry tile boundary forward

## Hypothesis and proof

The W24 sprite profile attributed 148/1,000 samples to `extendTiles`. The candidate carried the next tile boundary forward as `min w (boundary + side)`, avoiding recomputation of `tileEnd` on each matched tile. `tileEnd_next_boundary` proves the cursor step; `extendTilesAux_bounds` and `extendTiles_bounds` prove the covered interval remains inside the same tile and the endpoint stays within the row/image limit. Lean module build and the full static `LeanWebP:static Bench:static` build passed.

Candidate patch SHA-256: `56869f7c643a2f90b289a3168e50534b0a3be5fa31cd1929601d7970829ccc7e`.

## Paired measurements

Compared with W24 control runner SHA-256 `3acd03e7024c943c9f568b0656b48c6bb3620e9553d9654230400fb4ddfeaf30`, candidate runner SHA-256 `db5737c2458572554e1de9720dcb18fcda2cbca3d1ba213a8c5bc05fcb834596`. Twelve counterbalanced rounds across the nine development images, pinned to CPU 6, seed `20261124`, manifest SHA-256 `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219`.

| Workload | Candidate/control time ratio |
|---|---:|
| Mixed, class-balanced | 1.0167 (95% upper 1.0191) |
| Icon | 0.9951 |
| Large | 1.0585 |
| Narrow | 1.0267 |
| Noise | 0.9901 |
| Palette | 1.0246 |
| Photo | 0.9828 |
| Sprite | 1.0179 |
| Texture | 1.0404 |
| Tiled | 1.0065 |

Large, narrow, palette, sprite, texture and tiled regressed. The optimization is discarded; retain W24. Detailed image timings, paired observations and machine metadata are in `score.json`, `paired.jsonl`, and `timing.json`. Reproduction command: `taskset -c 6 python3 -I build/probes/w28-tiles/compare.py` from the repository root after building/linking the candidate runner.
