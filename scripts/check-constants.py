#!/usr/bin/env python3
"""Check the format constants in LeanWebP/Spec/Format.lean against libwebp.

Several constants in the spec are transcribed from libwebp's source. A silent
transcription error would produce a decoder that is correct on most images and
wrong on a few -- the worst failure mode available -- so the tables are compared
against the reference tree directly rather than trusted.

Skips (exit 0) when the reference source is not checked out; run
scripts/fetch-reference-tools.sh first for the real check.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REF = ROOT / "tools" / "libwebp-1.3.2-src" / "src" / "dec" / "vp8l_dec.c"
CONSTS = ROOT / "tools" / "libwebp-1.3.2-src" / "src" / "webp" / "format_constants.h"
SPEC = ROOT / "LeanWebP" / "Spec" / "Format.lean"
CACHE_REF = ROOT / "tools" / "libwebp-1.3.2-src" / "src" / "utils" / "color_cache_utils.h"
CACHE_SPEC = ROOT / "LeanWebP" / "Decoder" / "ColorCache.lean"


def c_array(text, name):
    m = re.search(name + r"\s*\[[^\]]*\]\s*=\s*\{(.*?)\}", text, re.S)
    if not m:
        return None
    return [int(tok, 0) for tok in re.findall(r"0x[0-9a-fA-F]+|\d+", m.group(1))]


def c_define(text, name):
    m = re.search(r"#define\s+" + name + r"\s+(\d+)", text)
    return int(m.group(1)) if m else None


def lean_array(text, name):
    m = re.search(r"def " + name + r"\s*:\s*Array Nat\s*:=\s*#\[(.*?)\]", text, re.S)
    if not m:
        return None
    return [int(tok, 0) for tok in re.findall(r"0x[0-9a-fA-F]+|\d+", m.group(1))]


def lean_def(text, name):
    m = re.search(r"def " + name + r"\s*:\s*Nat\s*:=\s*(\d+)", text)
    return int(m.group(1)) if m else None


def main():
    if not REF.exists():
        print(f"reference source not present ({REF.relative_to(ROOT)}); skipping")
        print("run scripts/fetch-reference-tools.sh for the real check")
        return 0

    ref = REF.read_text()
    consts = CONSTS.read_text() if CONSTS.exists() else ""
    spec = SPEC.read_text()

    failures = []

    def compare(label, ours, theirs):
        if ours is None:
            failures.append(f"{label}: not found in Format.lean")
        elif theirs is None:
            failures.append(f"{label}: not found in the reference source")
        elif ours != theirs:
            failures.append(f"{label}:\n    ours:      {ours}\n    reference: {theirs}")
        else:
            n = len(ours) if isinstance(ours, list) else ours
            print(f"  ok  {label} ({n if isinstance(ours, list) else 'value ' + str(n)})")

    compare("codeToPlane", lean_array(spec, "codeToPlane"), c_array(ref, "kCodeToPlane"))
    compare("codeLengthCodeOrder",
            lean_array(spec, "codeLengthCodeOrder"), c_array(ref, "kCodeLengthCodeOrder"))
    compare("codeLengthLiterals", lean_def(spec, "codeLengthLiterals"),
            int(re.search(r"kCodeLengthLiterals\s*=\s*(\d+)", ref).group(1)))
    compare("numLiteralCodes", lean_def(spec, "numLiteralCodes"),
            c_define(consts, "NUM_LITERAL_CODES"))
    compare("numLengthCodes", lean_def(spec, "numLengthCodes"),
            c_define(consts, "NUM_LENGTH_CODES"))
    compare("numDistanceCodes", lean_def(spec, "numDistanceCodes"),
            c_define(consts, "NUM_DISTANCE_CODES"))
    compare("defaultCodeLength", lean_def(spec, "defaultCodeLength"),
            c_define(consts, "DEFAULT_CODE_LENGTH"))
    compare("distanceMapSize", lean_def(spec, "distanceMapSize"),
            c_define(ref, "CODE_TO_PLANE_CODES"))
    compare("numCodeLengthCodes", lean_def(spec, "numCodeLengthCodes"),
            c_define(ref, "NUM_CODE_LENGTH_CODES"))
    compare("maxCacheBits", lean_def(spec, "maxCacheBits"),
            c_define(consts, "MAX_CACHE_BITS"))

    # The repeat-code parameters are a Lean inductive, not an array, so they are
    # read out of the `offset` and `extraBits` definitions.
    extra = [int(x) for x in re.findall(
        r"def extraBits : RepeatCode → Nat\n((?:\s*\|[^\n]*\n)+)", spec)[0:1]
        for x in re.findall(r"=>\s*(\d+)", re.findall(
            r"def extraBits : RepeatCode → Nat\n((?:\s*\|[^\n]*\n)+)", spec)[0])]
    offsets = [int(x) for x in re.findall(
        r"=>\s*(\d+)", re.findall(
            r"def offset : RepeatCode → Nat\n((?:\s*\|[^\n]*\n)+)", spec)[0])]
    compare("RepeatCode.extraBits", extra, c_array(ref, "kCodeLengthExtraBits"))
    compare("RepeatCode.offset", offsets, c_array(ref, "kCodeLengthRepeatOffsets"))

    # The colour cache hash multiplier lives with the cache, not the format spec.
    if CACHE_REF.exists():
        cache_ref = CACHE_REF.read_text()
        cache_spec = CACHE_SPEC.read_text()
        theirs = re.search(r"kHashMul\s*=\s*(0x[0-9a-fA-F]+)", cache_ref)
        ours = re.search(r"def hashMul\s*:\s*UInt32\s*:=\s*(0x[0-9a-fA-F]+)", cache_spec)
        compare("hashMul",
                int(ours.group(1), 16) if ours else None,
                int(theirs.group(1), 16) if theirs else None)
    else:
        failures.append("colour cache reference header not found")

    if failures:
        print("\nCONSTANT MISMATCH", file=sys.stderr)
        for f in failures:
            print("  " + f, file=sys.stderr)
        return 1
    print("all constants match the reference")
    return 0


if __name__ == "__main__":
    sys.exit(main())
