# Independent W22 development comparison

The clean integrated evidence revision `8a9263ee5ca651f3260ec1c891a7bae6308a1a97` took **1.81410× libwebp v1.6.0 time** on the eight development classes. The one-sided upper 95% bound was 1.81822×. The source run measured 1.81978× on the identical public runner (`b36c2bae3dbedad486c29a4fa52331dd915c2ec8700a41c3c8a609f2923c2299`). The independent quick verified all 28 frozen manifest outcomes. Full holdout qualification remains pending.

Twelve independent process pairs per input measured four throughput batches per engine and 41 single calls, increased to 121 for icon and narrow. Each p95 is a nearest-rank estimate within one engine and launch. Intervals resample whole launch pairs and report the 5th and 95th percentiles. [Raw source comparison and release verification](../w22/README.md)

| Development input | Batch ratio W22/W21 | Individual median | Individual p95 |
|---|---:|---:|---:|
| icon | 0.8712 (0.8688–0.8736) | 0.8812 (0.8776–0.8851) | 0.8811 (0.8725–0.8886) |
| large | 0.9525 (0.9443–0.9604) | 0.9496 (0.9376–0.9623) | 0.9518 (0.9358–0.9671) |
| narrow | 0.9222 (0.9167–0.9273) | 0.9167 (0.9083–0.9246) | 0.9268 (0.9208–0.9333) |
| noise | 0.8497 (0.8476–0.8519) | 0.8550 (0.8520–0.8581) | 0.8416 (0.8222–0.8613) |
| palette | 1.0035 (0.9719–1.0389) | 0.9880 (0.9223–1.0568) | 1.0080 (0.9374–1.0774) |
| photo | 0.9058 (0.9032–0.9084) | 0.9093 (0.9056–0.9132) | 0.9065 (0.9024–0.9101) |
| sprite | 0.9413 (0.9329–0.9496) | 0.9547 (0.9468–0.9631) | 0.9345 (0.8953–0.9638) |
| texture | 0.9747 (0.9526–0.9978) | 0.9866 (0.9595–1.0155) | 0.9606 (0.9224–1.0027) |
| tiled | 0.8912 (0.8879–0.8948) | 0.8913 (0.8873–0.8954) | 0.8917 (0.8858–0.8975) |

On the integrated W22 profile, the singleton-alpha literal span on noise and the full-byte palette expansion on tiled jointly accounted for an ideal mixed-time reduction of 20.12%. Earlier fresh-process P51, P31 and P38c measurements on their respective controls project 0.96170× mixed time if their relative effects transfer to W22 on those two images and all other timings stay equal. These stage costs include necessary reads and writes. W23 measures the effects directly, with separate palette-only, single-write and byte-lookup executables.

## Reproduction

Use an empty output directory and the public W21 and W22 runners from the recorded source revisions.

```sh
python3 -I bench/run.py quick --out build/bench/w22-independent
python3 -I bench/evidence/w22-integration/recheck.py /path/to/w21-runner tools/bench-build/runner build/bench/w22-independent-pairs
python3 -I bench/evidence/w22-integration/palette-byte-envelope.py build/bench/w22-independent
```

[Independent profile and executable identities](quick.tar.gz) · [Per-launch summaries](comparison/scores.json) · [Full observations](comparison/raw.json.gz)
