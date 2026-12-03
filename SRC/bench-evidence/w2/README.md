# W2 inverse transform tile coordinates

**Accept W2 for integration.** On the AArch64 release host, changing tile lookup in the predictor and cross-color transforms reduced median batched sprite latency by **67.5%** (374.3 → 121.8 µs) and large-image latency by **42.9%** (144.0 → 82.3 ms) against W1. Both exceed the predeclared 20% target. The class-balanced public/libwebp time ratio fell **26.7%**, from **18.280× to 13.408×**, with a one-sided 95% upper bound of **13.466×**. Public/frozen was **0.4756×**, with a one-sided upper bound of 0.4781×. All nine development images remain slower than libwebp. The largest ratio is 35.20× on dev-tiled.

The clean measured implementation was `a95f43c00d3936d3ad07876e8ed9d865d5673a2b`, based on `04ecef6`. The W1 comparator was the primary clean run at `9b5b951`. Both used host `lean`, core 7, Lean 4.36.0, libwebp v1.6.0 and manifest v1, SHA-256 `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219`. The independent W0 prototype had reduced aggregate time by 17.1% versus frozen Lean. [W1 measurements](../w1/README.md) · [W0 component trials](../component-trials/w0-prototypes.tar.gz) · [W2 build and host](run.json)

## Latency and throughput

Batch and single-decode times are in microseconds. Each W1/W2 batch-median comparison spans separate sessions. W2/frozen and W2/native are paired ratios within the W2 session. All 162 retained batches took at least 101.6 ms. The harness collected 31 separate single-decode observations per engine and image.

| Input | W1 batch | W2 batch | W2 single median / p95 | W2/frozen | W2/native | W2 MPix/s | W1 / W2 peak KiB |
|---|---:|---:|---:|---:|---:|---:|---:|
| dev-icon | 41.8 | 41.3 | 42.2 / 45.5 | 0.297 | 6.55 | 6.20 | 5200 / 5200 |
| dev-large | 143974.0 | 82268.7 | 81996.9 / 84047.5 | 0.564 | 34.68 | 12.75 | 13920 / 13888 |
| dev-narrow | 173.0 | 99.1 | 98.0 / 101.0 | 0.211 | 4.72 | 15.53 | 5120 / 5136 |
| dev-noise | 1920.2 | 1896.4 | 1894.7 / 2034.0 | 0.965 | 26.55 | 3.37 | 5248 / 5232 |
| dev-palette | 709.9 | 687.6 | 701.0 / 752.6 | 0.864 | 31.52 | 26.81 | 5344 / 5360 |
| dev-photo | 10522.7 | 8246.9 | 8238.5 / 8460.5 | 0.734 | 18.13 | 4.47 | 5680 / 5680 |
| dev-sprite | 374.3 | 121.8 | 127.1 / 133.1 | 0.213 | 8.12 | 75.69 | 5248 / 5232 |
| dev-texture | 119.3 | 122.2 | 114.4 / 123.0 | 0.549 | 7.48 | 167.58 | 5344 / 5376 |
| dev-tiled | 38475.4 | 38493.8 | 38707.2 / 40766.5 | 0.926 | 35.20 | 6.81 | 9520 / 9520 |

The W2 native ratios are 6.55× icon, 33.31× palette, 8.12× sprite, 18.13× photo, 26.55× noise, 7.48× texture, 4.72× narrow and 34.68× large. Dividing the W2 and W1 paired public/frozen scores gives 0.7324×. Texture took 2.5% longer and tiled 0.05% longer than in the primary W1 session. Both W2 medians fell inside the ranges of the three W1 runs (119.3–124.2 µs on texture and 37.3–39.9 ms on tiled). These development runs provide no qualification result. [W2 scores](score.json) · [Paired batches](paired.jsonl) · [Single observations](single_ns.json) · [W1 integration rerun](../w1-integration/quick.tar.gz)

## Profile

At W1, direct calls to `lean_nat_pow` or `lean_nat_div` from the predictor or cross-color loop accounted for **719/1,039** sprite samples, **449/1,058** large samples and **21.7%** of class-balanced samples. W2 had **0/980** on sprite, **0/1,061** on large and zero across the mixed suite. Generated C confirms that the two specialized hot loops call `lean_nat_shiftr` for row and column directly. Both retain their tail jumps. The public stream calls the fast transform fold and the frozen stream calls the original fold.

Total inverse-transform share fell from **80.7% to 37.3%** on sprite, **58.9% to 27.3%** on large and **33.6% to 18.2%** class-balanced. The following shares first average image fractions within each class, then average the eight classes. The original and new raw stacks retain caller and callee names for attribution.

| Sampled stage | W1 | W2 |
|---|---:|---:|
| symbol lookup | 19.8% | 22.5% |
| inverse transforms | 33.6% | 18.2% |
| prefix ordering | 12.4% | 17.2% |
| color cache | 13.9% | 16.6% |
| other pixel loop | 8.1% | 9.8% |
| copy and cache insert | 4.9% | 5.9% |
| other prefix setup | 4.2% | 5.2% |
| prefix histogram | 1.9% | 2.8% |
| other | 1.3% | 1.7% |

The class profile includes per-image counts for direct tile-loop power/division calls and for power/division called directly by `hashKey`. In a folded stack the caller is immediately to the left of the callee. [W1 stacks](../w1/stacks) · [W2 stacks](stacks) · [Per-image, class and mixed profile](class-profile.json) · [Raw sampling and allocation totals](profile.json)

## Proof and scratch

`Nat.shiftRight_eq_div_pow` establishes the coordinate identity for every natural coordinate and shift width. `LeanWebP.Fast.Transforms.applyWith_div_eq_ref` identifies the parameterized loops at the original divisor with the sealed implementation using definitional equality of the private recursions. `apply_eq_ref` then proves equality of actual transformed stages and errors. `applyAll_eq_ref` lifts it through the ordered transform fold. Subtract-green, palette expansion and zero-width handling call the existing `Transforms.apply`. `LeanWebP.Fast.decodeStream_eq_ref` uses the fold lemma, and `LeanWebP.decode_eq_ref` covers all public configurations and inputs. [Specialized operations and proofs](../../../LeanWebP/Decoder/Fast/Transforms.lean) · [Stream integration](../../../LeanWebP/Decoder/Fast/Stream.lean)

Additional per-image, per-tile and per-group storage is **zero**. The loops borrow the same tile array, update the same pixel vector and carry a constant number of scalar coordinates. Base dimensions are at most 16,384 and stream tile widths use 2–9 shift bits, so public-path coordinates and shifted values fit in immediate Nats on this host. Across all nine images, the linker's two instrumented Lean allocation entry points reported identical call counts and requested bytes to W1. They omit GMP-internal work visible in W1's power stacks. Peak process RSS on large changed from 13,920 to 13,888 KiB.

## Validation and reproduction

```sh
./scripts/check.sh
./scripts/fetch-reference-tools.sh
python3 -I scripts/check-conformance.py --count 1000 --size 96 --seed 1
python3 -I bench/run.py quick
```

All **117** unit checks, **58** named axiom reports and **14** sealed reference file hashes passed. Seven new component fixtures check both tile boundaries in each transform, missing final tiles with exact errors, a single predictor pixel without a mode, a zero-width stage and an empty positive-width stage. The strict external conformance run on the source committed as `a95f43c` matched **1000/1000** generated inputs with libwebp 1.3.2. The quick run matched the PAM bytes on all 17 successful manifest inputs, including photographs and asymmetric alpha, and matched all 11 expected refusal tags and exit codes. [Release checks](proofs.log) · [Strict conformance](conformance-1000.log) · [Manifest decisions and PAM digests](validation.json)

## Next experiment

From `a95f43c`, test the verified cache-hash shift on the public pixel path. W2 puts **754/1,000** dev-palette samples and **426/1,061** dev-large samples in power or division called directly by `hashKey`. Across classes this is **13.0%** of samples. Removing all of that cost would cap the mixed speedup at **1.207×**, assuming fixed costs elsewhere and applying the benchmark's geometric weighting per image and class. The W0 proof and six-round prototype already measured a **10.1%** mixed time reduction on CPU 6. Symbol lookup now leads at 22.5%, including 87.3% on noise, but a lookup redesign still needs a reader-position and short-tail refinement. The cache experiment has a measured mechanism and an existing proof. [W0 cache probe](../component-trials/w0-prototypes.tar.gz)

Test for at least **25% lower dev-palette latency**, **15% lower dev-large latency** and a lower mixed ratio against W2. Prove `fastKey argb bits = hashKey argb bits` and full cache equality for insertion, including the absent cache. Compose through literal, cache-hit and forward LZ77 run insertion, keeping collision order and overlapping copy behavior. Recheck the five W0 probe images that ran 0.4–2.6% longer, including noise and texture. Qualification against libwebp remains open.
