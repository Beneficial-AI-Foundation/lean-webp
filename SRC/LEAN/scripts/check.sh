#!/usr/bin/env bash
set -euo pipefail
export LEAN_ABORT_ON_PANIC=1
cd "$(dirname "$0")/.."
lake build
python3 -I scripts/audit.py
lake env lean scripts/termination.lean
python3 -I scripts/stack.py
lake build webp-test
./.lake/build/bin/webp-test
lake env lean --run Tests/ColorPredict.lean
lake env lean --run Tests/MachineSpan.lean
lake build webp-run-expansion-test
./.lake/build/bin/webp-run-expansion-test
lake env lean --run Tests/BurstWide.lean
lake env lean --run Tests/SubimageWord.lean
lake env lean --run Tests/GroupSpan.lean
lake env lean --run Tests/MachinePrepared.lean
lake env lean --run Tests/RunSlots.lean
lake env lean --run Tests/GreenEmission.lean
lake env lean --run Tests/DirectTable.lean
lake env lean --run Tests/StreamedDescriptors.lean
lake env lean --run Tests/PaletteMap.lean
lake env lean --run Tests/PixelMap.lean
lake env lean --run Tests/SpeculativeLiteral.lean
lake env lean --run Tests/DeferredCache.lean
lake env lean --run Tests/DeferredGreen.lean
