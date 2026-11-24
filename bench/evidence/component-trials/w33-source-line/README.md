# W33 · source-line sampling of `PreparedKernel.go`

**Outcome: the profile confirms the hotspot, but does not isolate its token branches.** W24 source at commit `6c0ef8eac2dbeddcb21d8d2cdab17628b8fea3f7` was unchanged. The accepted benchmark runner hash was `3acd03e7024c943c9f568b0656b48c6bb3620e9553d9654230400fb4ddfeaf30`, matching the W24 control hash from W32. The dev corpus manifest hash is `ac45cebc54901540c3eb581eb8de58d9c8a6e640485b97246a367e50aa4d9219`.

The normal optimized executable has symbol tables but no Lean source-line table for the generated `PreparedKernel.c`; `perf script` therefore reported `??:0`. To get line locations without changing optimized instructions, the generated `PreparedKernel.c` translation unit alone was rebuilt with the same Lean 4.36.0 Clang command and flags plus `-g`, then linked with the same accepted static libraries. The resulting debug runner is preserved here. Its `PreparedKernel.go` symbol has the same **4,451 instruction words** as the accepted runner. The source-line conversion uses sampled DSO offsets and the executable's text segment mapping, then `addr2line`; the exact generated C and both raw `perf.data` files are retained for audit.

Sampling used `cpu-clock:u`, 997 Hz, frame-pointer call graphs, one warmed public decode worker and 455 repetitions for `dev-photo.webp` and 125 for `dev-tiled.webp`. It collected 611 photo and 236 tiled stack samples. `PreparedKernel.go` was the sampled leaf in 199/611 photo samples (32.6%) and 84/236 tiled samples (35.6%). In its leaf samples, recurring costs resolved to Lean runtime constructor projections (`lean_ctor_get`: 37 photo, 35 tiled), boxed `UInt32` conversions (22 photo), and Nat comparisons (25 photo). Only a few samples resolved to specific generated C lines in the large `go` function (e.g. lines 4640 and 4745); most mapped into shared `lean.h` helpers. This does not reliably separate token hit, token miss, span boundary, or continuation work.

**Decision:** retain W24; do not choose a source rewrite from these samples alone. W34 will add counters only to a separate diagnostic build to measure `withToken` hit/miss, span end, reservoir refill, and cold fallback frequencies on photo and tiled. Those counters must not enter timed binaries. Use those path frequencies together with this profile to select one falsifiable proved optimization.

## Reproduction

1. Rebuild the accepted normal runner with `bench/build.sh` on the unchanged W24 source.
2. Run `./build-debug-runner.sh /tmp/w33-debug` from this directory. It adds DWARF data only to `PreparedKernel.c` while retaining `-O3` and all normal flags.
3. Run the preserved profiler script with a unique output directory:

   ```sh
   python3 -I profile.py --runner /tmp/w33-debug/runner \
     --image bench/corpus/dev-photo.webp --reps 455 \
     --image bench/corpus/dev-tiled.webp --reps 125 --out /tmp/w33-rerun
   ```

The profile script uses `libtinfo.so.6` as `LD_PRELOAD` because this host's `perf` otherwise fails to resolve `tgetflag` from `libslang.so.2`. `metadata.json` records the exact source, generated C, runner and manifest hashes, command, host, session and resolved line census.

- [Source-line profile script](profile.py) · [debug runner build script](build-debug-runner.sh)
- [Generated C source](PreparedKernel.c) · [debug runner](runner.debug)
- [Photo perf script output](dev-photo.perf-script.txt) · [raw perf data](dev-photo.perf.data)
- [Tiled perf script output](dev-tiled.perf-script.txt) · [raw perf data](dev-tiled.perf.data)
- [Run metadata and source-line census](metadata.json) · [W24 full check](w24-check.log)
