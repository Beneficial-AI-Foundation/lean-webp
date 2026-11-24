# Independent W19 development measurements

The integrated evidence revision was `8b8807bd683c85b5f7dedddbbf2c75e266a313db`. The clean public runner matched the SHA-256 of the W19 implementation at `91ddd5c10647993a37f345ebafdc45c1c44c3189`. Six paired rounds on the nine development inputs measured 2.34751× native time, with a one-sided 95% upper bound of 2.35572×. All 28 expected manifest outcomes passed. Eight of nine development inputs remained slower than native. Narrow was 0.71640× native.

The separate recheck alternated process launch order across 12 new W18/W19 pairs per image. Each pair supplied four counterbalanced batches and 41 individual calls per engine. Ranges below resample whole process pairs.

| Image | W19/W18 batch ratio | 5th–95th percentile | Individual median ratio |
|---|---:|---:|---:|
| icon | 0.9985× | 0.9954–1.0015 | 1.0041× |
| large | 0.9888× | 0.9797–0.9989 | 0.9877× |
| narrow | 1.0135× | 1.0056–1.0214 | 1.0195× |
| noise | 0.7623× | 0.7601–0.7643 | 0.7744× |
| photo | 0.8100× | 0.8029–0.8170 | 0.8141× |
| texture | 0.9937× | 0.9658–1.0224 | 0.9658× |
| tiled | 0.9843× | 0.9806–0.9880 | 0.9845× |

The preparation, symbol and selector loop work on large, photo and tiled images motivated W20. The corresponding ideal mixed speedup is 1.20226× in these stacks. The entire prepared loop has a 1.32487× ceiling. Both are upper bounds that assume the attributed time disappears.

## Reproduction

Save the W18 public runner from the exact W18 integration at `10df774cfc1c8050093cba14c943fa5713059df5`. Use a clean checkout of the W19 evidence revision for the following commands. Put this directory in `E` before switching revisions.

```sh
python3 -I bench/run.py quick --out build/bench/w19-independent-replay
python3 -I "$E/recheck.py" /path/to/w18-runner tools/bench-build/runner build/bench/w19-independent-pairs
python3 -I bench/evidence/w19/attribution.py build/bench/w19-independent-replay > build/bench/w19-independent-replay/attribution.json
python3 -I "$E/prepared-envelope.py" build/bench/w19-independent-replay
```

The archive includes the full quick-run metadata, raw batches, individual latencies, profiles and class scores. The comparison directory contains the separate process-pair measurements and both runner fingerprints.
