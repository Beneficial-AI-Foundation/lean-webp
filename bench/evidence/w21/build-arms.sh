#!/bin/sh
set -eu
base=$(pwd)
export LEAN_ABORT_ON_PANIC=1 LEAN_NUM_THREADS=1
for arm in w20 slots green; do
 out="$base/build/w21-increments/$arm"; src="$out/src"
 mkdir -p "$src"
 if test ! -e "$src/lakefile.toml"; then
   git archive dd1be13d9a9672d84d29cf34008a0844337b0ca7 LeanWebP Bench Cli LeanWebP.lean Tests scripts lakefile.toml lean-toolchain lake-manifest.json | tar -x -C "$src"
   if test "$arm" != w20; then
     (cd "$src" && patch -s -p1 <"$base/build/probes/w21-arms/$arm-over-w20.patch")
     python3 -I "$base/build/w21-tools/polish.py" "$src"
   fi
   for r in bench tools tests; do ln -s "$base/$r" "$src/$r"; done
   cp -a --reflink=auto "$base/.lake" "$src/.lake"
 fi
 cd "$src"
 lake build LeanWebP:static Bench:static webp-verify
 lake env leanc -o "$out/runner" tools/bench-build/runner.o .lake/build/lib/liblean_x2dwebp_Bench.a .lake/build/lib/liblean_x2dwebp_LeanWebP.a tools/bench-build/libwebpdecoder.a
 lake env leanc -o "$out/alloc-runner" tools/bench-build/runner.o tools/bench-build/allocations.o -Wl,--wrap=bench_decode_head,--wrap=lean_alloc_small_object_core,--wrap=lean_alloc_object .lake/build/lib/liblean_x2dwebp_Bench.a .lake/build/lib/liblean_x2dwebp_LeanWebP.a tools/bench-build/libwebpdecoder.a
 sha256sum "$out/runner"
 if test "$arm" = w20; then cmp "$out/runner" "$base/build/probes/w20-runner"; else cmp "$out/runner" "$base/build/probes/w21-arms/bin/$arm/runner"; fi
 if test "$arm" = green; then lake env lean --run Tests/GreenEmission.lean; elif test "$arm" = slots; then lake env lean --run Tests/RunSlots.lean; fi
 python3 -I - "$base" "$out" <<'PY'
import json,sys
from pathlib import Path
base,out=map(Path,sys.argv[1:]);sys.path.insert(0,str(base/'bench'))
import run
run.RUNNER=out/'runner'
run.validate(json.loads(run.MANIFEST.read_text())['images'],out)
assert (base/'build/w21-base/validation.json').read_bytes()==(out/'validation.json').read_bytes()
PY
 cd "$base"
done
