#!/usr/bin/env bash
# Build the C API and its test program.
#
# Two compilers on purpose. `leanc` (the toolchain's clang wrapper) compiles with
# -nostdinc and supplies no libc headers -- Lean's own generated C needs none --
# so our glue, which uses <string.h> and friends, is compiled by the system
# compiler instead. Linking goes through leanc, which knows how to pull in the
# Lean runtime, GMP, libuv and the rest.
set -euo pipefail
cd "$(dirname "$0")/.."

CC=${CC:-gcc}
PREFIX=$(lean --print-prefix)
OUT=.lake/build/capi

lake build LeanWebP:static
LIB=$(ls .lake/build/lib/lib*LeanWebP.a | head -1)
mkdir -p "$OUT"

for src in ffi/lean_webp.c tests/ffi/ctest.c; do
  obj="$OUT/$(basename "${src%.c}").o"
  "$CC" -c -O2 -fPIC -Wall -Wextra -I ffi -I "$PREFIX/include" -o "$obj" "$src"
done

leanc -o "$OUT/ctest" "$OUT/lean_webp.o" "$OUT/ctest.o" "$LIB"

echo "built $OUT/ctest against $LIB"
