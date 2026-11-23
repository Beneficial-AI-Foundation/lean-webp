#!/usr/bin/env bash
# Audit which axioms the project's theorems depend on.
#
# Fails if any theorem depends on `sorryAx` (unproved) or `Lean.ofReduceBool`
# (`native_decide`, which shifts trust from the kernel to the compiler), except
# for the statements listed below as deliberately open.
#
# `propext`, `Classical.choice` and `Quot.sound` are the standard axioms of
# Lean's logic and are expected everywhere.
set -uo pipefail
cd "$(dirname "$0")/.."

# Statements documented as open in docs/PROOFS.md. Currently none: every theorem
# the project claims is proved.
KNOWN_OPEN=()

OUT=$(lake env lean scripts/axioms.lean 2>&1)
# Match Lean's own diagnostic format, not the word "error" -- several theorem
# names contain it (`routable_errors`, `closed_errors_are_rejected`).
if grep -qE "error\(lean\.|: error:" <<<"$OUT"; then
  echo "axiom audit could not run:" >&2
  grep -E "error\(lean\.|: error:" <<<"$OUT" | head -5 >&2
  exit 1
fi

FAIL=0
while IFS= read -r line; do
  [[ "$line" == *"sorryAx"* || "$line" == *"ofReduceBool"* ]] || continue
  name=$(sed "s/^'\([^']*\)'.*/\1/" <<<"$line")
  allowed=0
  if [[ ${#KNOWN_OPEN[@]} -gt 0 ]]; then
    for k in "${KNOWN_OPEN[@]}"; do [[ "$name" == "$k" ]] && allowed=1; done
  fi
  if [[ $allowed -eq 1 ]]; then
    echo "  open    $name"
  else
    echo "  FAIL    $name depends on an unproved or compiler-trusted axiom" >&2
    echo "          $line" >&2
    FAIL=1
  fi
done <<<"$OUT"

TOTAL=$(grep -c "depend" <<<"$OUT")
CLEAN=$(grep -c "does not depend on any axioms" <<<"$OUT")
echo "  $TOTAL theorems audited, $CLEAN of them axiom-free"

if [[ $FAIL -eq 0 ]]; then
  echo "axiom audit passed"
else
  echo "AXIOM AUDIT FAILED" >&2
fi
exit $FAIL
