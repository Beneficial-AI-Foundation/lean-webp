# Independent W20 development measurements

The clean integrated evidence revision was `b9b7288c91c09d321eda79c7cecb9661336c074f`. Its public runner matched the worker’s W20 implementation at `d28560578a0588aaf14de7d699d6d5764da1e092`. Across the eight development classes, W20 took **2.21647× native time** (one-sided upper 2.22155×). The worker measured 2.21105×. All 28 manifest records matched their expected dispositions and output. The qualifying holdout benchmark remains pending.

Twelve new W19/W20 process pairs per development input repeated four counterbalanced batches and 41 individual calls per engine. Intervals in this table resample whole process pairs.

| Input | W20/W19 batch time (5th–95th percentile) | Individual median ratio |
|---|---:|---:|
| icon | 0.9972× (0.9934–1.0012) | 1.0095× |
| large | 0.8645× (0.8576–0.8715) | 0.8661× |
| narrow | 0.9952× (0.9903–1.0000) | 1.0092× |
| noise | 0.9994× (0.9927–1.0060) | 0.9989× |
| palette | 0.9926× (0.9794–1.0066) | 1.0067× |
| photo | 0.8313× (0.8268–0.8365) | 0.8288× |
| sprite | 1.0122× (1.0051–1.0198) | 1.0074× |
| texture | 0.9921× (0.9703–1.0134) | 0.9828× |
| tiled | 0.8114× (0.8077–0.8152) | 0.8124× |

The ideal mixed speedup from eliminating all measured post-copy cache insertion and the eligible texture restoration pass was 1.13847×. Applying only the separately measured fresh-process P52/P53 effects to the eligible W20 inputs projects 0.90095× W20 mixed time. This projection depends on transfer between builds.

## Reproduction

Use the W19 public runner from integration `d62083f`, a clean checkout at the W20 evidence revision above and the pinned tools. Set `E` to this evidence directory. The two model scripts read the associated private-trial evidence. Restore those experiment archives under `build/probes/run-cache-port` and `build/probes/green-stream-port` for the transfer model.

```sh
python3 -I bench/run.py quick --out build/bench/w20-independent
python3 -I "$E/recheck.py" /path/to/w19-runner tools/bench-build/runner build/bench/w20-independent-pairs
python3 -I bench/evidence/w19/attribution.py build/bench/w20-independent > build/bench/w20-independent/attribution.json
python3 -I "$E/pixel-write-envelope.py" build/bench/w20-independent build/probes/run-cache-port/evidence/candidate-events.json
python3 -I "$E/transfer-model.py" build/bench/w20-independent
```

The quick archive contains six counterbalanced rounds, single-call observations, allocation and CPU profiles on all nine development inputs, class scores, runner identities and public validation.
