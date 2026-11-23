#!/usr/bin/env bash
# Every offline check for the PoC, in one place.
#
#   1. build            -- Lean's kernel checks every proof here
#   2. decoder core has no partial behaviour (panic!, partial def, crashing accessors)
#   3. no `sorry` anywhere
#   4. axiom audit      -- no theorem rests on sorryAx or native_decide
#   5. unit tests       -- including every attack file refused, for its intended reason
set -uo pipefail
cd "$(dirname "$0")/.."
fail() { echo "FAIL: $*" >&2; exit 1; }

echo "1. build"
BUILD=$(lake build 2>&1) || { echo "$BUILD" | tail -20; fail "lake build"; }

echo "2. no partial behaviour in the decoder core"
if grep -rnE 'panic!|partial def|unsafe |native_decide|@\[extern|\.(get!|set!|back!|front!|head!|tail!|getLast!|swap!|modify!|toNat!)' \
     LeanWebP/Decoder LeanWebP/Spec --include='*.lean'; then
  fail "forbidden construct in the decoder core"
fi

echo "3. no sorry"
if grep -E "declaration uses .sorry." <<<"$BUILD"; then
  fail "an unproved declaration"
fi

echo "4. axiom audit"
AX=$(lake env lean scripts/axioms.lean 2>&1)
if grep -qE "error\(lean\.|: error:" <<<"$AX"; then
  echo "$AX" | grep -E "error" | head -5; fail "axiom audit could not run"
fi
if grep -E "sorryAx|ofReduceBool" <<<"$AX"; then
  fail "a theorem rests on sorryAx or native_decide"
fi
echo "   $(grep -c "depend" <<<"$AX") theorems, none resting on sorry or native_decide"

echo "5. unit tests"
./.lake/build/bin/webp-test || fail "unit tests"

echo "all checks passed"
