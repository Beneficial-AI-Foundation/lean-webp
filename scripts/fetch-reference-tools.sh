#!/usr/bin/env bash
# Build the libwebp reference tools this project is tested against.
#
#   tools/libwebp-1.3.2-src/examples/{cwebp,dwebp,webpinfo}
#       The behavioural reference: 1.3.2 is the release that fixed CVE-2023-4863.
#   tools/libwebp-1.3.1-src/examples/dwebp
#       The *vulnerable* release, built with AddressSanitizer, for the
#       side-by-side crash in docs/demo-script.md. Never used as a reference.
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
SHA_131="b3779627c2dfd31e3d8c4485962c2efe17785ef975e2be5c8c0c9e6cd3c4ef66"
BASE="https://storage.googleapis.com/downloads.webmproject.org/releases/webp"

mkdir -p tools/dl

fetch() {  # fetch <version> <expected-sha256>
  local v="$1" want="$2" f="tools/dl/libwebp-$v.tar.gz"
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
fetch 1.3.1 "$SHA_131"

NPROC=$(nproc 2>/dev/null || echo 2)

echo "building libwebp 1.3.2 reference tools"
make -C tools/libwebp-1.3.2-src -f makefile.unix -j"$NPROC" \
  EXTRA_FLAGS= DWEBP_LIBS= CWEBP_LIBS= \
  examples/dwebp examples/cwebp examples/webpinfo >/dev/null

echo "building libwebp 1.3.1 dwebp with AddressSanitizer (vulnerable, demo only)"
make -C tools/libwebp-1.3.1-src -f makefile.unix -j"$NPROC" \
  EXTRA_FLAGS='-fsanitize=address -fno-omit-frame-pointer -g -O1' \
  EXTRA_LIBS='-fsanitize=address' DWEBP_LIBS= CWEBP_LIBS= \
  examples/dwebp >/dev/null

echo
echo "reference tools ready:"
ls -1 tools/libwebp-1.3.2-src/examples/{cwebp,dwebp,webpinfo} \
      tools/libwebp-1.3.1-src/examples/dwebp
