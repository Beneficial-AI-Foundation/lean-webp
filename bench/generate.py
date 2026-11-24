"""Regenerate v1 inputs with cwebp 1.3.2 and scikit-image v0.22.0's data directory."""
import hashlib
import json
import random
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "bench/corpus"
ENC = ROOT / "tools/libwebp-1.3.2-src/examples/cwebp"
CLASSES = {"icon": (16, 16), "palette": (192, 96), "sprite": (96, 96),
           "photo": (192, 192), "noise": (80, 80), "texture": (160, 128),
           "narrow": (3, 513), "large": (1024, 1024)}


def pixels(kind, w, h, seed):
    rng = random.Random(seed)
    palette = [tuple(rng.randrange(256) for _ in range(3)) for _ in range(11)]
    out = bytearray()
    for y in range(h):
        for x in range(w):
            alpha = 255
            if kind == "icon":
                rgb = palette[(x == y) + 2 * (x < w // 2) + (y < h // 2)]
            elif kind == "palette":
                rgb = palette[(x // 13 + y // 9 + (x + y) % 3) % len(palette)]
            elif kind == "sprite":
                rgb = (17, 83, 201)
                alpha = 91 if (x, y) == (0, 0) else min(255, max(0, w - abs(x-y)*3) * 5)
            elif kind == "noise":
                rgb = tuple(rng.randrange(256) for _ in range(3))
            elif kind == "texture":
                rgb = palette[(x % 17 + y % 13) % len(palette)]
            elif kind == "narrow":
                rgb = (x, y % 256, (x + y) % 256)
            elif kind == "large":
                # Spatially different alphabets encourage multiple entropy groups.
                if x < w // 2 and y < h // 2:
                    rgb = palette[rng.randrange(len(palette))]
                elif x >= w // 2 and y < h // 2:
                    rgb = (x % 256, y % 256, (x + y) % 256)
                else:
                    rgb = palette[(x // 64 + y // 32) % len(palette)]
            out.extend((*rgb, alpha))
    return out


def main():
    source = Path(sys.argv[1])
    assert subprocess.check_output([ENC, "-version"], text=True).splitlines()[0] == "1.3.2"
    rows = []
    with tempfile.TemporaryDirectory() as tmp:
        raw = Path(tmp) / "input.pam"
        for split, offset in [("dev", 0), ("holdout", 1)]:
            for index, (kind, (w, h)) in enumerate(CLASSES.items()):
                seed = 9649 + offset * 100 + index
                w, h = w + offset, h + offset
                if kind == "photo":
                    original = ["astronaut.png", "coffee.png"][offset]
                    subprocess.run(["convert", str(source / original), "-resize", f"{w}x{h}!",
                                    "-depth", "8", "ppm:" + str(raw)], check=True)
                else:
                    original = f"synthetic seed {seed}"
                    data = pixels(kind, w, h, seed)
                    raw.write_bytes(f"P7\nWIDTH {w}\nHEIGHT {h}\nDEPTH 4\nMAXVAL 255\nTUPLTYPE RGB_ALPHA\nENDHDR\n".encode() + data)
                name = f"{split}-{kind}.webp"
                path = OUT / name
                subprocess.run([ENC, "-quiet", "-lossless", "-m", "6", "-q", "100",
                                "-exact", str(raw), "-o", path], check=True)
                rows.append(dict(file="bench/corpus/" + name, split=split, workload=kind,
                                 width=w, height=h, expected="decoded", source=original,
                                 sha256=hashlib.sha256(path.read_bytes()).hexdigest()))
        rng = random.Random(11)
        palettes = [[rng.randbytes(3) for _ in range(8)] for _ in range(16)]
        tiled = bytearray()
        for y in range(512):
            for x in range(512):
                palette = palettes[4 * (y // 128) + x // 128]
                tiled.extend(rng.choice(palette) if (x // 64 + y // 64) % 2 else palette[(x // 8) % 8])
        raw.write_bytes(b"P6\n512 512\n255\n" + tiled)
        path = OUT / "dev-tiled.webp"
        subprocess.run([ENC, "-quiet", "-lossless", "-z", "9", str(raw), "-o", path], check=True)
        rows.append(dict(file=str(path.relative_to(ROOT)), split="dev", workload="palette",
                         width=512, height=512, expected="decoded", source="synthetic seed 11",
                         sha256=hashlib.sha256(path.read_bytes()).hexdigest()))
    for p in sorted((ROOT / "tests/attacks").glob("*.webp")):
        tags = dict(line.split() for line in (p.parent / "expected.txt").read_text().splitlines())
        rows.append(dict(file=str(p.relative_to(ROOT)), split="checks", expected=tags[p.name],
                         sha256=hashlib.sha256(p.read_bytes()).hexdigest()))
    (OUT.parent / "manifest.json").write_text(json.dumps({"version": 1, "images": rows}, indent=2) + "\n")


if __name__ == "__main__":
    main()
