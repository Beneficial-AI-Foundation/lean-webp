#!/usr/bin/env bash
# Planted-bug (mutation) check.
#
# For each deliberate defect: apply it, and find out what catches it.
#
#   proof  -- `lake build` fails: the defect broke a theorem or a typing
#             obligation. The kernel caught it.
#   gate   -- scripts/check-gates.sh fails: a forbidden construct (panic!, get!...)
#   tests  -- the build succeeds but a check fails: unit, attack, or conformance.
#   ESCAPED -- nothing caught it. A real gap, and the whole point of running this.
#
# A defect caught by `tests` but not by `proof` is a finding worth recording, not
# hiding: it marks a property that rests on testing rather than on a theorem.
#
# Every mutation is reverted with `git checkout` before the next, and the tree is
# checked clean at the end. Run only on a clean tree.
set -uo pipefail
cd "$(dirname "$0")/.."

if [[ -n "$(git diff --name-only; git diff --cached --name-only)" ]]; then
  echo "tracked files have uncommitted changes; refusing to run mutation testing" >&2
  exit 1
fi

# bug|file|sed-script|what it breaks
BUGS=(
  "skip the over-subscription check|LeanWebP/Decoder/PrefixCode.lean|s/if used > room then/if false \&\& used > room then/|Kraft walk no longer refuses over-subscription"
  "weaken the size limit by a millionfold|LeanWebP/Decoder/Limits.lean|s/hdr.pixelCount ≤ cfg.maxPixels/hdr.pixelCount ≤ cfg.maxPixels * 1000000/g|size gate effectively disabled"
  "floor instead of truncate in predictor 13|LeanWebP/Decoder/Transforms.lean|s/clip255 (a + Int.tdiv (a - b) 2)/clip255 (a + (a - b) \/ 2)/|wrong rounding in clampedAddSubtractHalf"
  "swap red and blue on decode|LeanWebP/Decoder/Pixels.lean|s/(UInt32.ofNat red.val <<< 16)/(UInt32.ofNat blue.val <<< 16)/|literal pixel channels transposed"
  "off-by-one in the colour-cache hash shift|LeanWebP/Decoder/ColorCache.lean|s/2 ^ (32 - bits)/2 ^ (31 - bits)/|hash lands in the wrong half of the table"
  "wrong distance-map column base|LeanWebP/Decoder/Lz77.lean|s/rowOffset \* xsize + 8 - colNibble/rowOffset * xsize + 7 - colNibble/|short distances off by one"
  "drop the above-right neighbour invariant use|LeanWebP/Decoder/Transforms.lean|s/(pixels\[pos - width + 1\]'(by omega))/(pixels[pos - width]'(by omega))/|predictor reads the wrong neighbour"
)

declare -a RESULTS
FAIL_HARNESS=0

classify() {
  local file="$1"
  if ! lake build >/tmp/mut_build.log 2>&1; then
    echo "proof"; return
  fi
  if ! ./scripts/check-gates.sh >/tmp/mut_gate.log 2>&1; then
    echo "gate"; return
  fi
  if ! ./.lake/build/bin/webp-test >/tmp/mut_test.log 2>&1; then
    echo "tests:unit"; return
  fi
  if ! python3 -I scripts/check-attacks.py >/tmp/mut_attack.log 2>&1; then
    echo "tests:attack"; return
  fi
  if ! python3 -I scripts/check-conformance.py --count 200 --size 96 --seed 1 >/tmp/mut_conf.log 2>&1; then
    echo "tests:conformance"; return
  fi
  echo "ESCAPED"
}

echo "building the clean baseline..."
lake build >/dev/null 2>&1 || { echo "baseline build failed" >&2; exit 1; }

n=0
for entry in "${BUGS[@]}"; do
  IFS='|' read -r desc file sedscript breaks <<<"$entry"
  n=$((n+1))
  printf '[%d/%d] %s\n' "$n" "${#BUGS[@]}" "$desc"
  before=$(sha1sum "$file")
  sed -i "$sedscript" "$file"
  after=$(sha1sum "$file")
  if [[ "$before" == "$after" ]]; then
    echo "        HARNESS ERROR: mutation did not change $file (sed matched nothing)"
    RESULTS+=("$desc|HARNESS-ERROR|$breaks")
    FAIL_HARNESS=1
    git checkout -- "$file" 2>/dev/null
    continue
  fi
  caught=$(classify "$file")
  printf '        caught by: %s\n' "$caught"
  RESULTS+=("$desc|$caught|$breaks")
  git checkout -- "$file" 2>/dev/null
done

echo "restoring baseline build..."
lake build >/dev/null 2>&1

echo
echo "=== planted-bug results ==="
ESCAPES=0
for r in "${RESULTS[@]}"; do
  IFS='|' read -r desc caught breaks <<<"$r"
  printf '  %-48s %s\n' "$desc" "$caught"
  [[ "$caught" == "ESCAPED" ]] && ESCAPES=$((ESCAPES+1))
  [[ "$caught" == "HARNESS-ERROR" ]] && FAIL_HARNESS=1
done

if [[ -n "$(git diff --name-only)" ]]; then
  echo "WARNING: tracked files changed after mutation run; check git status" >&2
  FAIL_HARNESS=1
fi

echo
if [[ $ESCAPES -gt 0 ]]; then
  echo "$ESCAPES planted bug(s) ESCAPED -- a real gap"
elif [[ $FAIL_HARNESS -ne 0 ]]; then
  echo "harness problem; results above may be incomplete"
else
  echo "every planted bug was caught"
fi
exit $(( ESCAPES > 0 || FAIL_HARNESS ? 1 : 0 ))
