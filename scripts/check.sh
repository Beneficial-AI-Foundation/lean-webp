#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
lake build
python3 -I scripts/audit.py
./.lake/build/bin/webp-test
