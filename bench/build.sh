#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
src=tools/libwebp-v1.6.0
pin=4fa21912338357f89e4fd51cf2368325b59e9bd9
if [[ ! -d "$src" ]]; then
  git clone --depth 1 --branch v1.6.0 https://github.com/webmproject/libwebp.git "$src"
fi
[[ $(git -C "$src" rev-parse HEAD) == "$pin" ]]
[[ -z $(git -C "$src" status --porcelain --untracked-files=no) ]]
# Build in a fresh exported tree. Stale objects or local CFLAGS cannot change SIMD.
dir=tools/bench-build
mkdir -p "$dir"
tree=$(mktemp -d "$dir/src.XXXXXX")
trap 'rm -rf "$tree"' EXIT
git -C "$src" archive "$pin" | tar -x -C "$tree"
gccflags='-O3 -DNDEBUG -march=native -DWEBP_USE_THREAD'
make -C "$tree" -f makefile.unix -j4 CC=gcc CFLAGS="$gccflags" src/libwebpdecoder.a
cp "$tree/src/libwebpdecoder.a" "$dir/"
gcc $gccflags -I"$tree" -dM -E -include src/dsp/cpu.h - </dev/null | awk '/^#define WEBP_USE_(NEON|SSE|AVX|MIPS|MSA)/ {print $2}' | sort > "$dir/isa.txt"
lake build webp-verify webp-test LeanWebP:static Bench:static
gcc -O3 -DNDEBUG -I"$(lean --print-prefix)/include" -I"$tree/src" -c bench/runner.c -o "$dir/runner.o"
lake env leanc -o "$dir/runner" "$dir/runner.o" .lake/build/lib/liblean_x2dwebp_{Bench,LeanWebP}.a "$dir/libwebpdecoder.a"
gcc -O3 -DNDEBUG -I"$(lean --print-prefix)/include" -c bench/allocations.c -o "$dir/allocations.o"
lake env leanc -o "$dir/alloc-runner" "$dir/"{runner,allocations}.o \
  -Wl,--wrap=bench_decode_head,--wrap=lean_alloc_small_object_core,--wrap=lean_alloc_object \
  .lake/build/lib/liblean_x2dwebp_{Bench,LeanWebP}.a "$dir/libwebpdecoder.a"
