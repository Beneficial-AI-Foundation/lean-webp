# Fuzzing

`fuzz/fuzz_decode.c` drives the whole decoder (`lean_webp_fuzz_decode`, which runs
`decode` and discards the pixels) on mutated and random input.

- `scripts/build-fuzzer.sh` builds it. On a toolchain with libFuzzer it would be a
  coverage-guided target; the Lean toolchain ships none, so it builds the
  standalone persistent driver, which mutates a seed corpus and catches crashes
  (SIGSEGV/SIGABRT/...) and hangs (a per-input `alarm`), saving the offending
  input to `findings/`.
- `scripts/run-fuzz.sh [seconds] [hang_timeout] [seed]` runs it. The deliverable
  is a 24-hour run (`scripts/run-fuzz.sh 86400 15`); CI runs a 60-second smoke
  that must find nothing.

**Seeds** are the attack corpus, the sample files, and anything in `corpus/`.

**Limitation, stated plainly.** This is coverage-*blind* fuzzing, because the
available toolchain has no libFuzzer. It still exercises the real decoder on
hundreds of millions of inputs and catches crashes, hangs and (via the OS) memory
faults, but it reaches deep code paths only by luck, where a coverage-guided
fuzzer would steer toward them. The `LLVMFuzzerTestOneInput` entry point is kept
so the same target builds under OSS-Fuzz, which is where the coverage-guided run
belongs. The decoder being proved memory-safe and terminating is why the realistic
findings are in the trusted parts — the FFI glue and the Lean runtime — plus hangs
and memory blow-ups that a termination proof does not bound in constant factors.

**Fault detection is self-tested.** Building with `-DFUZZ_SELFTEST` makes the
inputs `CRSH` and `HANG` trip a crash and a hang; both are confirmed to be caught
and saved. That hook is not compiled into the real fuzzer.
