#!/usr/bin/env bash
# Run the decoder fuzzer.
#
#   scripts/run-fuzz.sh [budget_seconds] [hang_timeout_seconds] [rng_seed]
#
# Default is a 60-second smoke run. For the deliverable, pass 86400 (24h):
#   scripts/run-fuzz.sh 86400 15
#
# Exit status: 0 = clean, 134/139 = crash (input saved under tests/fuzz/findings),
# 2 = hang (input saved). A non-zero exit means a finding to investigate.
set -euo pipefail
cd "$(dirname "$0")/.."

BUDGET=${1:-60}
HANG=${2:-15}
SEED=${3:-}

./scripts/build-fuzzer.sh >/dev/null
echo "fuzzing for ${BUDGET}s..."
.lake/build/fuzz/fuzz_decode "$BUDGET" "$HANG" ${SEED:+$SEED}
