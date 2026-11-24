# W31: retain the prepared Nat loop for small images

## Hypothesis and proof

W30 showed a repeatable photo gain from carrying a USize output cursor, but a size gate that fell back to `MultiLookup.loop` performed poorly. W31 keeps the original prepared Nat-index loop for outputs below 32,768 pixels and uses the USize implementation above that threshold. The two loops prove equal to `MultiLookup.loop` through `go_eq`, `goUSize_eq`, and the composed `run_eq`. The full static build and `./scripts/check.sh` passed (108,552 vector comparisons and all listed checks).

Candidate patch SHA-256: `afe341250dd4392c8746865cccea4a5c3c917d2458bae005cdf5de9c70ff928a`.

## Paired comparison

Twelve counterbalanced rounds on CPU 6 against W24 control runner SHA-256 `3acd03e7024c943c9f568b0656b48c6bb3620e9553d9654230400fb4ddfeaf30`; candidate runner SHA-256 `a38aa7a978ce864dc98658f46e10b5bcc253030ca6f55552a846688b9630c9fa`. Manifest SHA-256 `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219`.

| Workload | Candidate/control time ratio |
|---|---:|
| Mixed, class-balanced | 0.9925 (95% upper 0.9967) |
| Icon | 1.0093 |
| Large | 0.9726 |
| Narrow | 1.0135 |
| Noise | 1.0188 |
| Palette | 1.0321 |
| Photo | 1.0000 |
| Sprite | 0.9772 |
| Texture | 0.9210 |

Six fresh sessions measured equal-class mixed at **1.0085** (95% interval 1.0031–1.0139). Icon was 1.0112 (1.0058–1.0164), noise 1.0200 (1.0146–1.0255), and photo 0.9769 (0.9661–0.9872). Large measured 1.0388 (1.0167–1.0595) fresh despite a paired 0.9726; this reversal and the fresh mixed slowdown reject the candidate. Full raw observations and metadata are retained here.

Discard W31 and restore W24. The small-image fallback did not avoid slowdowns and fresh aggregate performance was worse. Reproduction command: `taskset -c 6 python3 -I build/probes/w31-prepared-gate/compare.py` and `taskset -c 6 python3 -I build/probes/w31-prepared-gate/fresh.py` from repository root after linking the candidate runner.
