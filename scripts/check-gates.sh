#!/usr/bin/env bash
# Source gates for lean-webp.
#
# These are cheap syntactic checks that back up property 1 ("no partial
# behaviour") -- see docs/PROOFS.md. They are not a substitute for the proofs;
# they catch the ways a proof can be silently bypassed.
#
#   ./scripts/check-gates.sh            sprint mode: `sorry` allowed in Proofs/, counted
#   ./scripts/check-gates.sh --release  release mode: zero `sorry` anywhere
set -uo pipefail
cd "$(dirname "$0")/.."

RELEASE=0
[[ "${1:-}" == "--release" ]] && RELEASE=1
FAIL=0
CORE=(LeanWebP/Decoder LeanWebP/Spec)

# Unsafe accessors: every one of these can fail at runtime on a bad index.
# The decoder must use Vector/Fin indexing or `uget` with a discharged proof.
PARTIAL_ACCESSORS='\.(get!|set!|back!|front!|head!|tail!|getLast!|swap!|modify!|toNat!)'

report() { echo "  FAIL  $1"; FAIL=1; }

echo "gate: no partial behaviour in ${CORE[*]}"
for pat in 'panic!' 'partial def' 'unsafe ' 'native_decide' '@\[extern' 'Array\.get!' 'Option\.get!'; do
  if hits=$(grep -rnE "$pat" "${CORE[@]}" --include='*.lean' 2>/dev/null); then
    report "forbidden '$pat':"; echo "$hits" | sed 's/^/        /'
  fi
done
if hits=$(grep -rnE "$PARTIAL_ACCESSORS" "${CORE[@]}" --include='*.lean' 2>/dev/null); then
  report "partial accessor (use Vector/Fin indexing or uget with a proof):"
  echo "$hits" | sed 's/^/        /'
fi

echo "gate: no sorry in the decoder core"
if hits=$(grep -rn 'sorry' "${CORE[@]}" --include='*.lean' 2>/dev/null); then
  report "sorry in decoder core:"; echo "$hits" | sed 's/^/        /'
fi

echo "gate: sorry budget in LeanWebP/Proofs"
PROOF_SORRIES=0
if [[ -d LeanWebP/Proofs ]]; then
  PROOF_SORRIES=$(grep -rc 'sorry' LeanWebP/Proofs --include='*.lean' 2>/dev/null | awk -F: '{s+=$2} END {print s+0}')
fi
echo "        $PROOF_SORRIES remaining"
if [[ $RELEASE -eq 1 && $PROOF_SORRIES -gt 0 ]]; then
  report "release requires zero sorry in LeanWebP/Proofs"
fi

if [[ $FAIL -eq 0 ]]; then echo "all gates passed"; else echo "GATES FAILED"; fi
exit $FAIL
