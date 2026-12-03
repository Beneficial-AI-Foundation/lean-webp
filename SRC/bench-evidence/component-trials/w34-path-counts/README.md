# W34 · prepared token path counters

**Outcome: photo misses are concentrated at the green symbol; target W35 there.** W24 source remained unchanged at commit `2966972193be643eca245f0ee80f9017b71e62dd` (decoder source SHA in `counts.json`). Counters were inserted only into a generated C copy for a diagnostic runner. No instrumented object or timing was used in accepted performance measurements.

The instrumenter counts the two inlined go branches that commit a prepared token hit, the four `firstAt` cold-fallback sites by channel, prepared-span boundary refreshes, reservoir refill checks/successes and the terminal refill fallback. The four generated call sites correspond to alpha, blue, red and green misses in `go`. The diagnostic runner output sum matched the accepted W24 runner for each input at the same repetition count.

| Input | Hit tokens/decode | Green miss | Red miss | Blue miss | Alpha miss | Span ends/decode | Refill checks/decode |
|---|---:|---:|---:|---:|---:|---:|---:|
| Photo, 192×192 | 30,261 | 1,947 | 588 | 542 | 0 | 8,490 | 9,392 |
| Tiled palette, 512×512 | 130,372 | 178 | 0 | 0 | 0 | 10,097 | 15,861 |

Photo has 3,077 cold token fallbacks per decode; 63.3% start at green. Tiled has 178, all at green. These are path frequencies, not elapsed-time estimates. W33 showed that `PreparedKernel.go` is prominent for both inputs, so the different fallback mix points to a photo-specific suffix optimization opportunity.

**Decision:** W35 will resolve the green symbol with the existing `firstAt` path, then attempt prepared red/blue/alpha lookups from the resulting reader offset. On the first suffix miss, it must return to the existing `coldWith` reader at that exact stage and offset. The falsifiable expectation is a photo improvement from avoiding general channel reads after green misses, with no tiled or mixed regression. The proof must preserve pixel writes, cache state, reader position and exact errors, composing with `cold_eq`/`writes_eq`. Compare all classes and mixed against W24; reject the change on a mixed miss or a repeated class regression.

## Reproduction

Run `bench/build.sh` on W24, then:

```sh
python3 -I instrument.py --out /tmp/w34-diagnostic
python3 -I collect.py --runner /tmp/w34-diagnostic/runner \
  --out /tmp/w34-counts.json
```

`instrument.py` copies the generated `PreparedKernel.c`, adds counters to that copy, compiles a separate diagnostic object and links a separate runner. `collect.py` runs photo and tiled batches and asserts their output sums match the W24 runner. Counts include the worker's initial warm decode plus requested repetitions. Timing values in `counts.json` are recorded for traceability and intentionally not scored.

- [Instrumenter](instrument.py) · [counter collector](collect.py)
- [Instrumented generated C](PreparedKernel.instrumented.c) · [counts and binary/source hashes](counts.json)
