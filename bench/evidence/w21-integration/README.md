# W21 independent development comparison

The clean integration at `3c8fd986c64ec6135469239e39b187a12c55cc55` took **1.99498× libwebp v1.6.0 time** on the eight development classes (one-sided upper 95% bound 2.00118×). The worker measured 1.97582× on source `eeb015e4bd18b63375ede82097a2e1a56c25dc0d`. Both links produced the same executable, SHA-256 `5bf3f0af5414a776e7f9af44857a6efcd6647e675c81a992754ae7f46213d214`. All 28 manifest outcomes and pixel checks passed in the independent run. The frozen holdout qualification remains pending.

Twelve new W20/W21 process pairs per image measured four counterbalanced throughput batches and 41 individual calls per engine per launch. The p95 in each launch is the nearest-rank 39th ordered observation. Parentheses give the 5th and 95th bootstrap percentiles. The independent and worker fresh intervals resample launch pairs. Each row reports the time ratio relative to W20.

| Image | Primary W21/W20 | Eight fresh process pairs | Independent batch W21/W20 | Independent single median | Independent single p95 |
|---|---:|---:|---:|---:|---:|
| icon | 0.9764 (0.9744–0.9784) | 0.9763 (0.9735–0.9790) | 0.9681 (0.9629–0.9731) | 0.9724 (0.9649–0.9799) | 0.9300 (0.8609–0.9823) |
| large | 0.8141 (0.8108–0.8174) | 0.8183 (0.8089–0.8280) | 0.8123 (0.8021–0.8221) | 0.8135 (0.8019–0.8246) | 0.8209 (0.8036–0.8364) |
| narrow | 0.9999 (0.9975–1.0022) | 1.0049 (0.9978–1.0120) | 1.0158 (1.0114–1.0199) | 1.0345 (1.0191–1.0504) | 1.0213 (1.0114–1.0315) |
| noise | 1.0100 (1.0080–1.0123) | 1.0141 (1.0103–1.0175) | 1.0105 (1.0071–1.0138) | 1.0089 (1.0067–1.0110) | 1.0009 (0.9876–1.0137) |
| palette | 0.7575 (0.7480–0.7674) | 0.8140 (0.7886–0.8386) | 0.7757 (0.7577–0.7970) | 0.7934 (0.7708–0.8191) | 0.8283 (0.7782–0.8815) |
| photo | 1.0068 (1.0035–1.0101) | 1.0058 (1.0000–1.0107) | 1.0065 (1.0028–1.0102) | 1.0022 (0.9987–1.0054) | 1.0044 (1.0008–1.0077) |
| sprite | 0.9996 (0.9922–1.0067) | 1.0064 (0.9933–1.0191) | 1.0007 (0.9912–1.0088) | 0.9977 (0.9903–1.0046) | 1.0203 (0.9969–1.0511) |
| texture | 0.6154 (0.6089–0.6215) | 0.6198 (0.5972–0.6440) | 0.6309 (0.6146–0.6477) | 0.6738 (0.6522–0.6956) | 0.6526 (0.6320–0.6727) |
| tiled | 0.9282 (0.9243–0.9320) | 0.9374 (0.9341–0.9410) | 0.9303 (0.9244–0.9353) | 0.9343 (0.9302–0.9382) | 0.9334 (0.9259–0.9407) |

The full prefix-description reader and primary table setup jointly accounted for at most **18.85%** of class-balanced time under the sampled stage model. Transferring the fresh P57 per-image ratios from W20 projects 0.93050× W21 time. Transferring the absolute microseconds saved projects 0.92857×. These projections include build and measurement effects. The W22 comparison tests them on the integrated source.

## Reproduction

Use the W20 and W21 public runners built from their respective source revisions. The quick archive includes build metadata, the manifest, six mixed rounds, allocation profiles, folded stacks, full result checks, model inputs summaries and scores. The recheck writes to a new directory. For the projection, extract the P57 archive and pass its evidence directory.

```sh
python3 -I bench/run.py quick --out build/bench/w21-independent
python3 -I bench/evidence/w21-integration/recheck.py /path/to/w20-runner tools/bench-build/runner build/bench/w21-process-pairs
python3 -I bench/evidence/w21-integration/setup-envelope.py build/bench/w21-independent
python3 -I bench/evidence/w21-integration/setup-projection.py build/bench/w21-independent /path/to/p57/evidence
```
