# Changelog

## Unreleased

- Bytes that are not a RIFF/WEBP container (including a raw VP8L stream) are now refused with
  exit 2 (`notWebP`) instead of exit 3; only lossy VP8 files may be handed to another decoder.
- 20 proved guarantees (was 13): new ones for routing, the header fields, canonical prefix codes,
  and the Kraft condition in its per-symbol form; several existing ones now also cover the code the
  decoder runs. The VeriApps Challenge (`SRC/LEAN/SPEC/Challenge.lean`) lists all 20.
- Build-time termination and stack gates in `scripts/check.sh`, which the macOS release now runs
  in full, as the Linux release does.
- The downloads ship a short user README (how to run `bin/webp-verify`, what is refused, exit
  codes) in place of the developer README.
- `webp-verify --help` lists the exit codes and what is refused; `info` on a lossy file reports
  `format: VP8 lossy (not supported)` and its size instead of only refusing it.
- Playground: an empty upload is reported as `empty`, not `tooBig`; refusals name the right theorem.
- `webp-verify decode in.webp -o out.png` writes PNG (RGBA, uncompressed); any other output name
  still gets PAM.

## 0.1.0-poc.3 (2026-12-14)

- macOS download for Apple silicon (`lean-webp-macos-arm64.zip`), built by VeriLib next to the Linux one, signed with the
  Beneficial AI Foundation Apple Developer ID and notarized by Apple. A command-line program: the
  notarization is checked online by macOS (no ticket is stapled to a bare binary). No change to the code
  or its proofs.
## 0.1.0-poc.2

- The Linux release VeriApps listed before.
