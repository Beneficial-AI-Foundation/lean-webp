# VP8L performance contract v1

From `SRC/LEAN` on the primary release machine, run

```sh
python3 -I Bench/run.py quick
```

Linux host `lean` is the primary machine, an eight-vCPU little-endian AArch64 guest with Apple CPU implementer 0x61, part 0x000. Use vCPU 7. The guest exposes neither a retail CPU model nor a frequency governor. Each run records the machine ID hash, visible CPU, ISA, affinity, load, toolchain and linked archive. Keep other builds and benchmarks idle. The benchmark needs the pinned Lean toolchain, Python 3, Git, GNU Make, GCC, binutils and Linux perf with permission for user-space CPU-clock events. The first run fetches the two pinned libwebp source versions.

Use the same command with `qualification` in place of `quick` for 20 rounds on all 17 images. Qualification requires a clean tree, reruns the 1,000-case differential check and exits unsuccessfully if the session misses the class, aggregate or confidence gate. For release qualification, use independent clean checkouts/builds and sessions on the primary machine at the same SHA, with two passing output directories. Compare both reported machine-ID hashes and commits. Quick mode runs six rounds on nine development images in eight classes. Eight further inputs form the fixed holdout. Development profiling uses only the development images.

## Inputs and correctness

The v1 manifest fixes encoded bytes, source, dimensions, expected disposition and workload. It includes 11 existing refusal cases. Every run checks every input hash, verifies the precise CLI refusal tag and exit status and compares the entire PAM of every success across frozen Lean, public Lean, libwebp 1.6.0 and the conformance oracle dwebp 1.3.2. The first sprite pixel is RGBA (17, 83, 201, 91), which checks alpha and channel order independently. The offline tests compare complete Lean errors and pixels across both paths and exercise the limit and chunk boundary.

Synthetic images authored for this benchmark are dedicated to the public domain under CC0. The photo inputs derive from NASA's public-domain Eileen Collins astronaut portrait and Rachel Michetti's CC0 coffee photograph, supplied by scikit-image v0.22.0 at `441fe68b95a86d4ae2a351311a0c39a4232b6521`. The generation recipe uses ImageMagick for resizing and cwebp 1.3.2 for lossless encoding. The benchmark consumes the checked-in bytes. [Photograph credits and rights](https://github.com/scikit-image/scikit-image/blob/441fe68b95a86d4ae2a351311a0c39a4232b6521/skimage/data/_fetchers.py)

Reproduce the feature evidence separately with `python3 -I scripts/trace-reference.py --require-coverage Bench/corpus/*.webp`. It instruments a temporary checkout of decoder 8c58edf. Each coverage record is tied to its input SHA-256. To regenerate the inputs, run `python3 Bench/generate.py /path/to/scikit-image/skimage/data` with the scikit-image revision above and the 1.3.2 tools installed.

## Timed operation

All three workers preload the same RIFF file into two independent buffers, initialize once per image/engine, warm up and alternate buffers. The C loop calls separate compiled Lean exports for the public and frozen APIs. Each decode materializes its owned 32-bit image, consumes one varying pixel and releases the result before stopping the clock. The native worker calls the public allocating BGRA or ARGB API according to endianness. All parsing, table construction, pixels, transforms and destruction are timed. The native decoder is statically linked from a fresh optimized build of upstream v1.6.0 at 4fa21912338357f89e4fd51cf2368325b59e9bd9 with host SIMD and its default single decoding thread.

Each complete round visits every scored image. A seeded shuffle controls image order and a rotating per-image engine permutation balances engine position. Calibration and short batches are discarded. Every retained batch lasts at least 100 ms. The unit of analysis is the paired head/comparator per-decode wall-time ratio. Average log ratios over rounds, then over images in each class, then equally across classes. Exponentiate to report the aggregate. A seeded percentile bootstrap takes 10,000 samples of whole rounds and reports the one-sided 95% upper bound. The same estimator compares head with frozen. Per-image throughput uses median batch time. Standalone median and nearest-rank p95 latencies use 31 separate single decodes per engine/image. Peak RSS is the Linux process VmHWM in KiB, including runtime, encoded buffers and allocator retention.

Each run creates a fresh directory under `build/bench`. Use `--out DIR` for a different new directory. It contains the exact command, revisions, binary hashes, host and build details, copied manifest and coverage, pixel checks, paired raw batches, separate latency samples and scores. Quick mode also records warmed 997 Hz CPU-clock call stacks, attribution counts and allocation requests per image. Folded stacks use root-to-leaf order. The allocation-only executable counts externally linked calls to two Lean runtime allocation entry points and requested bytes during a public decode. These are partial allocation counts. Sampling and allocation instrumentation run outside the scored measurements.

## Reference

`CODE/LeanWebP/Reference.lean` is the source of `LeanWebP/Decoder/Decode.lean` at 8c58edf with the sole substitution `def decode` → `def decodeRef`. Its complete project-local transitive import graph is byte-locked by `scripts/reference.sha256`. One locked file differs from 8c58edf: in `CODE/LeanWebP/Error.lean`, `notWebP` has the disposition `rejected` instead of `notLossless` (fail closed; see `LeanWebPProofs.routable_only_for_lossy`). Dispositions are not part of a decode result, so this does not change what `decodeRef` returns. The public entry has its own body and can change independently. Keep the fixed definitions in place when introducing fast helpers. `LeanWebPProofs.decode_eq_ref` relates the two public results for every configuration and any input bytes.
