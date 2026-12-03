#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../../../"
out=${1:?usage: build-debug-runner.sh OUTPUT_DIR}
mkdir -p "$out"
cp .lake/build/lib/liblean_x2dwebp_LeanWebP.a "$out/LeanWebP.a"
"$(lean --print-prefix)/bin/clang" -g -c -o "$out/PreparedKernel.c.o.export" \
  .lake/build/ir/LeanWebP/Decoder/Fast/PreparedKernel.c \
  -I "$(lean --print-prefix)/include" -fstack-clash-protection \
  -ffp-contract=off -fdata-sections -ffunction-sections -fPIC -fvisibility=hidden \
  -Wno-unused-command-line-argument --sysroot "$(lean --print-prefix)" \
  -nostdinc -isystem "$(lean --print-prefix)/include/clang" -O3 -DNDEBUG -DLEAN_EXPORTING
ar r "$out/LeanWebP.a" "$out/PreparedKernel.c.o.export"
lake env leanc -o "$out/runner" tools/bench-build/runner.o \
  .lake/build/lib/liblean_x2dwebp_Bench.a "$out/LeanWebP.a" \
  tools/bench-build/libwebpdecoder.a
