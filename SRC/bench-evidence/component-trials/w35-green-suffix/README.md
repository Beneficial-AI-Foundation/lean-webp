# W35 · green miss suffix lookup

**Decision: reject and restore W24.** The prepared red/blue/alpha suffix lookup was integrated into the green cold-fallback path and proved, but it regressed the large workload in repeated measurements and its mixed fresh-process interval includes parity. W24 remains the accepted decoder. The performance goal remains open.

## Candidate and proof

- Base: W24 commit `505dd0190b58880ab8df3f57c3d5cd37f3d1b98e`.
- Candidate source is preserved as [`candidate.patch`](candidate.patch); current `PreparedKernel.lean` is restored to W24.
- `literalSuffix` probes red, blue and alpha prepared tables from the reader position after the proven green literal. It stops at the first miss, retaining the exact stage and bit offset for the cold continuation. `literalSuffix_spec`, `literalSuffix_loop_eq`, `coldGreen`, `coldGreen_eq`, and the green branch of `go_eq` compose the suffix and the normal fallback with `Matched`/`Writes` witnesses.
- The first candidate build stack-overflowed on `holdout-large.webp` with an 8 MiB stack. Marking `coldGreen` `@[inline]` fixed that failure; the large holdout then decoded successfully. The fix is included in `candidate.patch`.
- `lake build LeanWebP.Decoder.Fast.PreparedKernel` and `lake build LeanWebP:static Bench:static` passed. `./scripts/check.sh` passed after integration: 175 targets built, 55 release modules and 177 allowlisted axiom reports checked, 323 unit checks, 29,824 complete output/error comparisons, transform checks, and 18,480 arbitrary-start output/cursor/error comparisons. A complete static runner was rebuilt.

## Performance evidence

- Canonical development command: `python3 -I bench/run.py quick --out build/bench/w35-quick-2 --core 7`. It completed with 9/9 development inputs and a candidate/libwebp geometric mean of **1.65065×**, one-sided 95% upper **1.65586×**. The quick run remains far from parity. Its class ratios were icon 1.2632, large 2.5423, narrow 0.6530, noise 1.5288, palette 2.0591, photo 2.8452, sprite 1.6553, and texture 1.7729.
- Paired command: `python3 -I bench/evidence/component-trials/w35-green-suffix/compare.py`. Twelve rounds against W24 control runner `3acd03e7024c943c9f568b0656b48c6bb3620e9553d9654230400fb4ddfeaf30`, on CPU 7 and development manifest SHA `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219`, gave aggregate **0.99417×** (one-sided 95% upper **0.99696×**). Classes: icon 0.99275, large **1.02443**, narrow **1.02260**, noise 1.00667, palette 0.98943, photo 0.98226, sprite 0.95464, texture 0.98244. Large and narrow regressed.
- Fresh-process command: `python3 -I bench/evidence/component-trials/w35-green-suffix/fresh.py`. Six sessions gave equal-class mixed **0.99728×**, 95% interval **0.99337–1.00149** (inconclusive). Large repeated a significant regression at **1.02272×** (interval **1.01125–1.03261**). Palette also measured 1.00732× (1.00112–1.01342); photo improved to 0.95965× (0.95416–0.96643).
- Raw paired, single-call, fresh-session, quick-run, profile, manifest, validation, proof and build outputs are in [`raw/`](raw/). The prior exploratory quick run's stack-overflow failure is described above; its successful rerun is archived.

## Next step

Re-profile the restored W24 on the large and photo workloads with source/allocation attribution, then dispatch one measured component with a falsifiable speed hypothesis and a named refinement relation. W33 showed that `PreparedKernel.go` was a leaf in roughly one third of sampled photo and tiled stacks but did not attribute the shared helper cost; W34's path counts motivated W35 but did not predict the measured large regression. Do not carry W35 into the accepted path. W24's clean integrated quick result remains 1.668× libwebp (upper 1.671×), so the qualification gate is still unmet.
