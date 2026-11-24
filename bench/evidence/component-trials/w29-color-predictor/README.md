# W29: dispatch the predictor once per color span

## Hypothesis and proof

The W24 profile placed `Transforms.colorMode` in 115/825 samples on large. Its general branch calls `predict mode` from each pixel of `colorSweep`, repeating the 14-way mode match. W29 constructed the selected predictor before the sweep and used `colorPredictor_eq` to prove it matches the existing `predict` for every mode. The downstream proof is `colorMode_rel`, composed through `fusedLoop_eq` and `colorPredict_eq`. `lake build LeanWebP:static Bench:static` and `./scripts/check.sh` passed; all 108,552 vector comparisons and the listed strict checks completed.

Candidate patch SHA-256: `c6ae956b5813f758d30e64b5a8b9e144696a30648b40e277c5249b88bfabf8c6`.

## Paired comparison

Twelve counterbalanced rounds on CPU 6 against W24. Control runner SHA-256 `3acd03e7024c943c9f568b0656b48c6bb3620e9553d9654230400fb4ddfeaf30`; candidate runner SHA-256 `404a9f29c61e32a6c55ce69c6277b8a7f55cbc202a7804a2207d7d3304953984`. Manifest SHA-256 `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219`.

| Workload | Candidate/control time ratio |
|---|---:|
| Mixed, class-balanced | 1.0013 (95% upper 1.0040) |
| Icon | 1.0171 |
| Large | 1.0392 |
| Narrow | 1.0036 |
| Noise | 1.0038 |
| Palette | 0.9836 |
| Photo | 0.9989 |
| Sprite | 1.0384 |
| Texture | 0.9298 |

## Fresh process recheck

Six sessions, four counterbalanced rounds per image and session, seed `861203`. Equal-class mixed ratio was **1.0040** (95% interval 0.9980–1.0095). Large was 1.0169 (1.0115–1.0228), narrow 1.0094 (1.0024–1.0164), and palette 1.0153 (1.0023–1.0297). Photo was 0.9976 (0.9896–1.0061), texture 0.9967 (0.9567–1.0386), and tiled 0.9887 (0.9763–1.0013).

Discard W29: aggregate remains inconclusive and large, narrow, palette and sprite regress. Retain W24. Raw data, commands, scores and metadata are preserved in this directory. Reproduction commands from the repository root are `taskset -c 6 python3 -I build/probes/w29-color-predictor/compare.py` and `taskset -c 6 python3 -I build/probes/w29-color-predictor/fresh.py` after linking the candidate runner.
