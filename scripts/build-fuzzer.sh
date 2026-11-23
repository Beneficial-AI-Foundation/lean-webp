#!/usr/bin/env bash
# Build the fuzz harness.
#
# If a libFuzzer-capable clang is found, build the coverage-guided target.
# Otherwise (the case with the Lean toolchain, which ships no libFuzzer) build
# the standalone persistent driver with the system compiler, linked through
# leanc against the decoder.
set -euo pipefail
cd "$(dirname "$0")/.."

CC=${CC:-gcc}
PREFIX=$(lean --print-prefix)
OUT=.lake/build/fuzz
mkdir -p "$OUT" tests/fuzz/findings

lake build LeanWebP:static
LIB=$(ls .lake/build/lib/lib*LeanWebP.a | head -1)

# Compile the harness with the system compiler (leanc uses -nostdinc).
"$CC" -c -O1 -g -fno-omit-frame-pointer -I "$PREFIX/include" \
  -o "$OUT/fuzz_decode.o" fuzz/fuzz_decode.c

leanc -o "$OUT/fuzz_decode" "$OUT/fuzz_decode.o" "$LIB"
echo "built $OUT/fuzz_decode (standalone persistent driver)"
echo "run: $OUT/fuzz_decode <budget_seconds> <hang_timeout_seconds> [rng_seed]"
