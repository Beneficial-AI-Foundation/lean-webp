#!/usr/bin/env python3
"""Encoder conformance: this encoder's output must be a valid WebP lossless file.

Two checks per image, and the second is the one that matters:

  1. round trip -- this decoder reads back what this encoder wrote;
  2. **libwebp reads back what this encoder wrote**.

Only the second holds the encoder to the format. An encoder and decoder that are
wrong in the same way would pass the first and fail the second.

Usage: check-encoder.py [--count N] [--size N] [--seed N]
"""
import argparse
import random
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REF = ROOT / "tools" / "libwebp-1.3.2-src" / "examples"
VERIFY = ROOT / ".lake" / "build" / "bin" / "webp-verify"


def pam(w, h, px):
    head = (f"P7\nWIDTH {w}\nHEIGHT {h}\nDEPTH 4\nMAXVAL 255\n"
            f"TUPLTYPE RGB_ALPHA\nENDHDR\n").encode()
    return head + px


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--count", type=int, default=40)
    ap.add_argument("--size", type=int, default=40)
    ap.add_argument("--seed", type=int, default=1)
    args = ap.parse_args()

    dwebp = REF / "dwebp"
    for tool in (dwebp, VERIFY):
        if not tool.exists():
            print(f"missing {tool.relative_to(ROOT)}; run scripts/fetch-reference-tools.sh"
                  " and lake build")
            return 0

    rng = random.Random(args.seed)
    ok_ref = ok_self = 0
    failures = []

    with tempfile.TemporaryDirectory() as tmp:
        tmp = Path(tmp)
        for i in range(args.count):
            w = rng.randint(1, args.size)
            h = rng.randint(1, args.size)
            px = bytes(rng.randrange(256) for _ in range(w * h * 4))
            src = tmp / f"src{i}.pam"
            src.write_bytes(pam(w, h, px))

            webp = tmp / f"out{i}.webp"
            enc = subprocess.run([VERIFY, "encode", str(src), "-o", str(webp)],
                                 capture_output=True, text=True)
            if enc.returncode != 0:
                failures.append(f"image {i} ({w}x{h}): encode failed: {enc.stderr.strip()}")
                continue

            # 1. libwebp must accept it.
            ref = tmp / f"ref{i}.pam"
            res = subprocess.run([dwebp, "-quiet", "-pam", str(webp), "-o", str(ref)],
                                 capture_output=True, text=True)
            if res.returncode != 0:
                failures.append(f"image {i} ({w}x{h}): libwebp refused our output")
            elif ref.read_bytes() != src.read_bytes():
                failures.append(f"image {i} ({w}x{h}): libwebp decoded it differently")
            else:
                ok_ref += 1

            # 2. and so must this decoder.
            back = tmp / f"back{i}.pam"
            res = subprocess.run([VERIFY, "decode", str(webp), "-o", str(back)],
                                 capture_output=True, text=True)
            if res.returncode != 0:
                failures.append(f"image {i} ({w}x{h}): our decoder refused our output")
            elif back.read_bytes() != src.read_bytes():
                failures.append(f"image {i} ({w}x{h}): our decoder read it back differently")
            else:
                ok_self += 1

    print(f"{ok_ref}/{args.count} decoded by libwebp back to the original")
    print(f"{ok_self}/{args.count} round-tripped through this decoder")
    if failures:
        print(f"\n{len(failures)} FAILURES", file=sys.stderr)
        for f in failures[:20]:
            print("  " + f, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
