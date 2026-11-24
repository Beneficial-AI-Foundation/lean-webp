#!/usr/bin/env bash
# Build the libwebp reference tools the demo compares against:
#
#   tools/libwebp-1.3.2-src/examples/{cwebp,dwebp,webpinfo}
#
# Everything lands in tools/, which is gitignored. Built with makefile.unix so
# no cmake, autotools or root privileges are needed. PNG/JPEG/TIFF support is
# switched off (no dev headers required): the harnesses use PPM in and PAM out,
# both of which libwebp handles natively.
set -euo pipefail
cd "$(dirname "$0")/.."

# Checksums for the official tarballs from storage.googleapis.com. The 1.3.2
# value matches the one published by multiple independent packagers (Buildroot,
# Ravenports, Ubuntu). For a stronger guarantee, check the upstream .asc.
SHA_132="2a499607df669e40258e53d0ade8035ba4ec0175244869d1025d460562aa09b4"
BASE="https://storage.googleapis.com/downloads.webmproject.org/releases/webp"

mkdir -p tools/dl

fetch() {  # fetch <version> <expected-sha256>
  # One `local` per name: bash expands every assignment word before the
  # builtin runs, so a $v on the same line is read from the outer scope,
  # which under `set -u` is an unbound-variable error rather than "".
  local v="$1"
  local want="$2"
  local f="tools/dl/libwebp-$v.tar.gz"
  if [[ ! -f "$f" ]]; then
    echo "fetching libwebp $v"
    curl -sSL --max-time 300 -o "$f" "$BASE/libwebp-$v.tar.gz"
  fi
  local got
  got=$(sha256sum "$f" | cut -d' ' -f1)
  if [[ "$got" != "$want" ]]; then
    echo "CHECKSUM MISMATCH for libwebp $v" >&2
    echo "  expected $want" >&2
    echo "  got      $got" >&2
    exit 1
  fi
  echo "libwebp $v checksum ok"
  if [[ ! -d "tools/libwebp-$v-src" ]]; then
    mkdir -p "tools/libwebp-$v-src"
    tar xzf "$f" -C "tools/libwebp-$v-src" --strip-components=1
  fi
}

fetch 1.3.2 "$SHA_132"

NPROC=$(nproc 2>/dev/null || echo 2)

echo "building libwebp 1.3.2 reference tools"
make -C tools/libwebp-1.3.2-src -f makefile.unix -j"$NPROC" \
  EXTRA_FLAGS= DWEBP_LIBS= CWEBP_LIBS= \
  examples/dwebp examples/cwebp examples/webpinfo >/dev/null


echo
echo "reference tools ready:"
ls -1 tools/libwebp-1.3.2-src/examples/{cwebp,dwebp,webpinfo}
