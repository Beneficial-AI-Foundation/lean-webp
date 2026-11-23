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

# `sorry` is counted from Lean's own warnings, not by grepping for the word --
# the word appears in prose in several of these files, and only the elaborator
# knows which declarations are actually incomplete.
echo "gate: sorry accounting (from the Lean build)"
BUILD_LOG=$(lake build 2>&1)
if ! grep -q "Build completed" <<<"$BUILD_LOG"; then
  report "lake build did not complete; gates cannot be trusted"
  echo "$BUILD_LOG" | tail -20 | sed 's/^/        /'
  echo "GATES FAILED"
  exit 1
fi
SORRY_DECLS=$(grep -oE "[^ ]+\.lean:[0-9]+:[0-9]+: declaration uses .sorry." <<<"$BUILD_LOG" || true)
CORE_SORRIES=$(grep -cE "LeanWebP/(Decoder|Spec)/" <<<"$SORRY_DECLS" || true)
PROOF_SORRIES=$(grep -cE "LeanWebP/Proofs/" <<<"$SORRY_DECLS" || true)
if [[ "${CORE_SORRIES:-0}" -gt 0 ]]; then
  report "sorry in the decoder core:"
  grep -E "LeanWebP/(Decoder|Spec)/" <<<"$SORRY_DECLS" | sed 's/^/        /'
fi
echo "        ${PROOF_SORRIES:-0} incomplete declarations in LeanWebP/Proofs"
if [[ $RELEASE -eq 1 && "${PROOF_SORRIES:-0}" -gt 0 ]]; then
  report "release requires zero sorry in LeanWebP/Proofs"
fi

if [[ $FAIL -eq 0 ]]; then echo "all gates passed"; else echo "GATES FAILED"; fi
exit $FAIL
