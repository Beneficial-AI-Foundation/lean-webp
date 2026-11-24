#!/bin/sh
set -eu
base=$(pwd)
p="$base/build/probes/w22-arms"
t="$base/build/w22-tools"
export LEAN_NUM_THREADS=1 LEAN_ABORT_ON_PANIC=1
for arm in direct descriptors both; do
  python3 -I "$p/validate-arm.py" "$arm" manifest > "$p/evidence/$arm-manifest.log"
  python3 -I "$p/validate-arm.py" "$arm" seeded > "$p/evidence/$arm-seeded.log"
done
sh "$p/strict.sh" > "$p/evidence/strict.log" 2>&1
python3 -I "$t/configurations.py" > "$p/evidence/configurations.log" 2>&1
python3 -I "$p/census.py" > "$p/evidence/census.log" 2>&1
python3 -I "$p/codegen.py"
lsp_python=$(head -1 "$(command -v lean-lsp-mcp)" | cut -c3-)
"$lsp_python" "$p/lsp-replay.py" > "$p/evidence/lsp.log" 2>&1
