#!/bin/bash
# lean-webp (webp-verify) release for macOS on Apple silicon, offline and reproducible.
#   bash SRC/packaging/macos/release.sh <deps_dir> <out_dir>
# No Lake dependencies, so <deps_dir> is unused (kept for the recipe's calling convention).
set -euo pipefail
[ $# -eq 2 ] || { echo "usage: $0 <deps_dir> <out_dir>" >&2; exit 2; }
ROOT=$(cd "$(dirname "$0")/../../.." && pwd -P)
mkdir -p "$2"; OUT=$(cd "$2" && pwd -P)
TOOLCHAIN=${LEAN_TOOLCHAIN:-$HOME/.elan/toolchains/leanprover--lean4---v4.36.0}
OUTPUT=lean-webp-macos-arm64.zip
fail() { echo "release.sh: $*" >&2; exit 1; }

[ "$(uname -s)/$(uname -m)" = Darwin/arm64 ] || fail "macOS on Apple silicon required"
"$TOOLCHAIN/bin/lean" --version | grep -q 'version 4.36.0,' || fail "$TOOLCHAIN is not Lean 4.36.0"
: "${SOURCE_DATE_EPOCH:=$(git -C "$ROOT" log -1 --format=%ct)}"; export SOURCE_DATE_EPOCH

# A fixed environment: nothing from the user, the locale or Homebrew leaks in.
export TZ=UTC LC_ALL=C LANG=C PYTHONDONTWRITEBYTECODE=1
export PATH="$TOOLCHAIN/bin:/usr/bin:/bin:/usr/sbin:/sbin"
export MACOSX_DEPLOYMENT_TARGET=14.0 ZERO_AR_DATE=1
unset CFLAGS CPPFLAGS LDFLAGS CC CXX
WORK=$(mktemp -d); WORK=$(cd "$WORK" && pwd -P); trap 'rm -rf "$WORK"' EXIT

cd "$ROOT/SRC/LEAN"
lake build > "$WORK/build.log" 2>&1 || { cat "$WORK/build.log"; exit 1; }
cat "$WORK/build.log"
lake build webp-verify
if grep -q "declaration uses 'sorry'" "$WORK/build.log"; then echo "sorry in the build" >&2; exit 1; fi
# The same checks as the Linux release: the axiom audit of specs.csv, then the project's own gate
# (source policy, frozen reference hashes, its axiom audit, the termination and stack gates, the
# unit tests and the regression tests).
python3 "$ROOT/SRC/packaging/check_axioms.py" "$ROOT/specs.csv" LeanWebPProofs PROOF.LeanWebPProofs
bash scripts/check.sh

# Stage, sign ad hoc (VeriLib adds its own signature to the release), pack.
STAGE="$WORK/dist/lean-webp"; mkdir -p "$STAGE/bin"
cp .lake/build/bin/webp-verify "$STAGE/bin/"
[ -f "$ROOT/LICENSE" ] && cp "$ROOT/LICENSE" "$STAGE/"
# The download gets a user README; the repository README is for working on the source.
cp "$ROOT/SRC/packaging/README-release.md" "$STAGE/README.md"
cp "$ROOT/LIMITS.md" "$STAGE/"
strip -S "$STAGE/bin/webp-verify"
codesign --force --sign - "$STAGE/bin/webp-verify"
otool -l "$STAGE/bin/webp-verify" | grep -A3 LC_BUILD_VERSION | grep -q 'minos 14.0' || fail "does not target macOS 14.0"
python3 "$ROOT/SRC/packaging/pack_zip.py" "$STAGE" "$OUT/$OUTPUT"
shasum -a 256 "$OUT/$OUTPUT"
