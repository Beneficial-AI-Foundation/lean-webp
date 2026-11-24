#!/bin/sh
# Run at the repository root after bench/run.py has built the pinned benchmark tools.
set -eu
repo=$(pwd)
e="$repo/bench/evidence/w22"
dest=${1:?provide a new build directory}
mkdir "$dest"
dest=$(cd "$dest" && pwd)
tar xf "$e/arms.tar.gz" -C "$dest"
baseline=db85855507b0672bb0bc8f56ae462161b4a26e08
export LEAN_NUM_THREADS=1 LEAN_ABORT_ON_PANIC=1
for arm in w21 direct descriptors both; do
  tree="$dest/$arm-src"
  output="$dest/bin/$arm"
  mkdir -p "$tree" "$output"
  git archive "$baseline" LeanWebP LeanWebP.lean Tests Cli Bench scripts lakefile.toml lake-manifest.json lean-toolchain | tar xf - -C "$tree"
  if test "$arm" != w21; then patch -s --batch --fuzz=0 -d "$tree" -p1 < "$dest/$arm-over-w21.patch"; fi
  for asset in bench tests tools; do ln -s "$repo/$asset" "$tree/$asset"; done
  (cd "$tree" && lake build LeanWebP:static Bench:static webp-verify && lake env leanc -o "$output/runner" tools/bench-build/runner.o .lake/build/lib/liblean_x2dwebp_Bench.a .lake/build/lib/liblean_x2dwebp_LeanWebP.a tools/bench-build/libwebpdecoder.a && lake env leanc -o "$output/alloc-runner" tools/bench-build/runner.o tools/bench-build/allocations.o -Wl,--wrap=bench_decode_head,--wrap=lean_alloc_small_object_core,--wrap=lean_alloc_object .lake/build/lib/liblean_x2dwebp_Bench.a .lake/build/lib/liblean_x2dwebp_LeanWebP.a tools/bench-build/libwebpdecoder.a)
  cp "$tree/.lake/build/bin/webp-verify" "$output/webp-verify"
  sha256sum "$output/runner"
done
