#!/bin/sh
# Builds, checks and packs the Linux release of lean-webp (the webp-verify command), offline and
# reproducibly. No Lake dependencies: core Lean and Std only.
#   SRC/packaging/linux/build-release.sh LEAN_PREFIX OUT_ARCHIVE
set -eu
[ $# -eq 2 ] || { echo "usage: $0 LEAN_PREFIX OUT_ARCHIVE" >&2; exit 2; }
lean=$1 out=$2
: "${SOURCE_DATE_EPOCH:?SOURCE_DATE_EPOCH must be set}"
export PATH="$lean/bin:$PATH" TZ=UTC LC_ALL=C.UTF-8
root=$(cd "$(dirname "$0")/../../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# 1. Build the libraries (code, specs, proofs) and the executables. Lean reports every sorry as
#    "declaration uses 'sorry'"; fail on it (comments that mention sorry are fine).
cd "$root/SRC/LEAN"
lake build > "$work/build.log" 2>&1 || { cat "$work/build.log"; exit 1; }
cat "$work/build.log"
lake build webp-verify
if grep -q "declaration uses 'sorry'" "$work/build.log"; then echo "sorry in the build" >&2; exit 1; fi

# 2. Checks: the axiom audit of specs.csv, then the project's own gate (source policy, frozen
#    reference hashes, its axiom audit, the unit tests and the regression tests).
python3 "$root/SRC/packaging/check_axioms.py" "$root/specs.csv" LeanWebPProofs PROOF.LeanWebPProofs
bash scripts/check.sh

# 3. Stage.
dist="$work/dist/lean-webp"
mkdir -p "$dist/bin"
cp .lake/build/bin/webp-verify "$dist/bin/"
[ -f "$root/LICENSE" ] && cp "$root/LICENSE" "$dist/"
# The download gets a user README; the repository README is for working on the source.
cp "$root/SRC/packaging/README-release.md" "$dist/README.md"
cp "$root/LIMITS.md" "$dist/"
strip "$dist/bin/webp-verify"

# 4. Pack deterministically.
(cd "$work/dist" && tar --sort=name --mtime="@$SOURCE_DATE_EPOCH" --owner=0 --group=0 --numeric-owner \
  --mode=a+rX,u+w,go-w --pax-option=exthdr.name=%d/PaxHeaders/%f,delete=atime,delete=ctime \
  -cf - lean-webp) | gzip -n -9 > "$out"
echo "wrote $out"; sha256sum "$out"
