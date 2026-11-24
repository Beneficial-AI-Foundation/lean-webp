# W30: carry a machine output index in the prepared decoder

## Hypothesis and proof

The W24 profile attributed 259/821 samples on photo and 151/825 on large to `PreparedKernel.go`. The candidate carries a `USize` output index through `go` and uses `Array.uset` for literal/cache pixel writes, avoiding the Nat-indexed `Vector.set` on that hot path. Cold continuations retain a Nat position and initialize a checked USize index; inputs outside the representable range use `MultiLookup.loop`. `positionInc` proves the cursor step, `setPosition_eq` relates the write to `Vector.set`, and `go_eq` plus `run_eq` prove full output/reader equality. The complete static build and `./scripts/check.sh` passed (108,552 vector comparisons and the other listed checks).

Ungated patch SHA-256: `532a981bcc0e7b77e5d7441b9ce027a9593001ba5c7867d96928c66e061599bb`.

## Ungated paired comparison

Twelve counterbalanced rounds on CPU 6 against W24 control runner SHA-256 `3acd03e7024c943c9f568b0656b48c6bb3620e9553d9654230400fb4ddfeaf30`; candidate runner SHA-256 `86fbe0614faa4568a98bf1a1f100af57af4735ee94eb8d87867f7376a50d21cd`. Manifest SHA-256 `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219`.

| Workload | Candidate/control time ratio |
|---|---:|
| Mixed, class-balanced | 1.0083 (95% upper 1.0120) |
| Icon | 1.0043 |
| Large | 0.9702 |
| Narrow | 1.0080 |
| Noise | 1.0032 |
| Palette | 1.0205 |
| Photo | 0.9626 |
| Sprite | 1.0252 |
| Texture | 1.0769 |

Two six-session fresh batches (four counterbalanced rounds per image/session; seeds 861203 and 661204) combine to mixed 0.9980 (95% interval 0.9908–1.0050). Photo improved consistently to 0.9697 (0.9664–0.9730), while icon slowed consistently to 1.0077 (1.0057–1.0097). Large was 1.0076 (0.9970–1.0179); texture remained noisy at 0.9975 (0.9622–1.0349). Full session data and combined intervals are in `fresh*.jsonl`, `fresh*-score.json`, and `fresh-combined.json`.

## Size-gated variant

A second candidate enabled the USize path only for outputs of at least 32,768 pixels and used `MultiLookup.loop` below that threshold. Static build and the `run_eq` refinement passed. Twelve paired rounds measured mixed 1.0091 (upper 1.0128); large 1.0508, narrow 1.0308 and photo 0.9914. This fallback variant was also discarded. Its runner SHA-256 is `9d6fdcff694658d8aa28839c6733d0476d1d73600016349024965f4b6f142fdd`.

Both candidates are discarded. The photo improvement is real, but the ungated path consistently slows icon and the mixed result remains inconclusive; the size gate worsens mixed and several classes. Restore W24. Raw timing data, scripts, metadata, score files and build/check logs are retained in this directory. Reproduction commands from repository root are `taskset -c 6 python3 -I build/probes/w30-usize-index/compare.py`, `taskset -c 6 python3 -I build/probes/w30-usize-index/fresh.py`, `taskset -c 6 python3 -I build/probes/w30-usize-index/fresh2.py`, and `taskset -c 6 python3 -I build/probes/w30-usize-gated/compare.py` after linking the recorded candidate runners.
