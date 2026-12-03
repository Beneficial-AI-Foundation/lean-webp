#!/usr/bin/env python3
"""Differential test: decode lossless WebP with this decoder and with libwebp,
compare pixel for pixel.

Agreement with libwebp is the claim users actually depend on, and it is a TEST
result, not a theorem. This script is what produces it. Every generated image is in scope and must match.

Usage: check-conformance.py [--count N] [--size N] [--seed N]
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


def read_pam(path):
    data = path.read_bytes()
    end = data.index(b"ENDHDR\n") + 7
    hdr = {}
    for line in data[:end].split(b"\n")[1:]:
        parts = line.split()
        if len(parts) == 2 and parts[1].isdigit():
            hdr[parts[0].decode()] = int(parts[1])
    return hdr, data[end:]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--count", type=int, default=20)
    ap.add_argument("--size", type=int, default=48)
    ap.add_argument("--seed", type=int, default=1)
    args = ap.parse_args()

    if args.count < 1 or args.size < 1:
        ap.error("count and size must be positive")

    cwebp, dwebp = REF / "cwebp", REF / "dwebp"
    for tool in (cwebp, dwebp, VERIFY):
        if not tool.exists():
            print(f"missing {tool.relative_to(ROOT)}; run scripts/fetch-reference-tools.sh"
                  " and lake build")
            return 1
    for tool in (cwebp, dwebp):
        version = subprocess.check_output([tool, "-version"], text=True).splitlines()[0]
        if version != "1.3.2":
            sys.exit(f"expected {tool.name} 1.3.2, found {version}")

    rng = random.Random(args.seed)
    matched = 0
    failures = []

    with tempfile.TemporaryDirectory() as tmp:
        tmp = Path(tmp)
        for i in range(args.count):
            w = rng.randint(1, args.size)
            h = rng.randint(1, args.size)
            # A mix of noise and flat runs: noise defeats the predictor transform,
            # flat regions exercise backward references and the colour cache.
            flat = rng.random() < 0.4
            palette = [bytes(rng.randrange(256) for _ in range(3)) for _ in range(rng.randint(1, 8))]
            rows = []
            for _ in range(h):
                if flat:
                    rows.append(b"".join(rng.choice(palette) for _ in range(w)))
                else:
                    rows.append(bytes(rng.randrange(256) for _ in range(w * 3)))
            ppm = tmp / f"in{i}.ppm"
            ppm.write_bytes(b"P6\n%d %d\n255\n" % (w, h) + b"".join(rows))

            webp = tmp / f"in{i}.webp"
            z = rng.randint(0, 9)
            enc = subprocess.run([cwebp, "-quiet", "-lossless", "-z", str(z),
                                  str(ppm), "-o", str(webp)], capture_output=True)
            if enc.returncode != 0 or not webp.exists():
                failures.append(f"image {i}: cwebp failed")
                continue

            ours = tmp / f"ours{i}.pam"
            res = subprocess.run([VERIFY, "decode", str(webp), "-o", str(ours)],
                                 capture_output=True, text=True)
            if res.returncode != 0:
                # The decoder is complete, so refusing a file libwebp itself wrote
                # is a failure, whatever the reason.
                failures.append(f"image {i} ({w}x{h}, -z {z}): refused: "
                                f"{res.stdout.strip().splitlines()[0] if res.stdout.strip() else res.returncode}")
                continue

            theirs = tmp / f"theirs{i}.pam"
            subprocess.run([dwebp, "-quiet", "-pam", str(webp), "-o", str(theirs)],
                           capture_output=True, check=True)

            ho, po = read_pam(ours)
            ht, pt = read_pam(theirs)
            if (ho["WIDTH"], ho["HEIGHT"]) != (ht["WIDTH"], ht["HEIGHT"]):
                failures.append(f"image {i}: size {ho['WIDTH']}x{ho['HEIGHT']}"
                                f" vs {ht['WIDTH']}x{ht['HEIGHT']}")
            elif po != pt:
                if len(po) != len(pt):
                    failures.append(f"image {i}: output length {len(po)} vs {len(pt)}")
                    continue
                bad = next(k for k in range(len(po)) if po[k] != pt[k])
                failures.append(f"image {i} ({w}x{h}, -z {z}): first difference at byte {bad}"
                                f" (ours {po[bad]}, libwebp {pt[bad]})")
            else:
                matched += 1

    total = args.count
    print(f"{matched}/{total} matched libwebp exactly")
    if failures:
        print(f"\n{len(failures)} FAILURES", file=sys.stderr)
        for f in failures[:20]:
            print("  " + f, file=sys.stderr)
        return 1
    return int(matched != total)


if __name__ == "__main__":
    sys.exit(main())
