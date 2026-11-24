# W24 · deferred palette writes and restored pixels

W24 compares P60's three independent implementations on the W23 source at `06326db` (the W23 decoder commit is `e54f0c7`). The raw arm defers cache insertion; the restored arm keeps the public output in restored-pixel form and recovers encoded colors for cache operations; the combined arm does both. The control is the unmodified W23 public decoder.

## Correctness and resource checks

All three arms passed `scripts/check.sh`, all 28 frozen manifest cases and 1,000 seeded libwebp 1.3.2 comparisons. The integrated W24 decoder passed the same strict check and seeded corpus. The combined arm's cache logic matched 18,480 arbitrary-start states, three directed cache scenarios, 40 lookup keys and values, 18,377 copied pixels, and all 143 flushes. The W23 census observed 18,432 palette pixels in the raw map; the restored arms avoided that map and restored only 55 queried values. A crafted low-entropy, no-transform sibling showed the fallback preserves the existing path. The byte-level output checks include all 28 manifest files.

The full profile run collected CPU stacks and allocation counts on the nine development inputs for control, raw, restored, and combined public binaries. See `profiles/`.

## Performance

The 12-round counterbalanced run on CPU 6 measured the following ratios against W23 (lower is faster).

| Arm | Equal-class mixed ratio (one-sided 95% upper) | Palette workload class |
|---|---:|---:|
| Raw | 0.9933 (0.9956) | 0.9305 |
| Restored | 0.9809 (0.9836) | 0.7847 |
| Combined | **0.9735 (0.9762)** | **0.7955** |

Six independent process sets measured combined/W23 at **0.9638** (0.9576–0.9707) for the equal-class mixture. The individual `dev-palette.webp` ratio was 0.6418 (0.6224–0.6600); the palette workload class also includes the tiled image, which explains its higher ratio. The combined arm took 0.9960 (0.9930–0.9993) of restored-arm time in the fresh mixed comparison.

The integrated quick benchmark, `python3 -I bench/run.py quick --out build/bench/w24-deferred-cache`, measured **1.7164× libwebp v1.6.0 time** (upper 1.7181×) across the eight development classes. It remains far from parity. Photo, large, palette, texture and sprite remain slower than native, at 3.046×, 2.646×, 2.127×, 2.020× and 1.706× respectively. This quick run was captured on the source tree before the W24 commit; its runner hash and dirty-state metadata are preserved in `integrated-quick/`.

The W23 baseline quick run measured 1.7211× (upper 1.7238×) on the same host session. These two quick runs are context only; the paired and fresh P60 comparisons are the direct candidate evidence.

## Reproduction

- `paired.jsonl`, `single_ns.json`, `timing.json`: 12 paired rounds, per-image latency observations, seed, runner hashes, manifest and coverage hashes.
- `fresh.jsonl`, `fresh-score.json`, `fresh-meta.json`: six independent launches per image/arm and the resampled paired ratios.
- `census.json` and `trace-w23.log`: generated-code activation census and byte-output verification.
- `profiles/`: folded stacks, profile summaries and allocation observations for each arm.
- `*-over-setup.patch`: source variants relative to the W23 baseline.
- `build-*.log`, `integrated-strict.log`, `integrated-seeded.log`, and the three `validation-*/validation.json` files: build, proof, manifest and conformance results.
- `manifest.json`, `w23-quick-run.json`, `w23-quick-score.json`, and `integrated-quick/`: corpus and release-harness evidence.
