#!/usr/bin/env python3
"""Report VP8L feature coverage by decoding with an instrumented original CLI.

Usage: python3 scripts/trace-reference.py image.webp [more.webp ...]
Only successful images belong in this report. Output is JSON on stdout.
"""
import argparse
import hashlib
import json
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REFERENCE = "8c58edf5ee716d93cd3b06d6256b97807c8514ae"
TRANSFORMS = ["predictor", "cross-color", "subtract-green", "color-indexing"]


def insert_before(path, anchor, lines):
    source = path.read_text()
    if source.count(anchor) != 1:
        raise RuntimeError(f"expected exactly one {anchor!r} in {path}")
    indent = anchor[:len(anchor) - len(anchor.lstrip())]
    insertion = "".join(indent + line + "\n" for line in lines)
    path.write_text(source.replace(anchor, insertion + anchor))


def build_probe(directory):
    # Build in isolation. Both the timed decoder and its Lake cache stay clean.
    archive = directory / "reference.tar"
    # REFERENCE predates the SRC/LEAN layout: its files sit at the repository root.
    top = subprocess.run(["git", "rev-parse", "--show-toplevel"], cwd=ROOT, check=True,
                         capture_output=True, text=True).stdout.strip()
    subprocess.run(["git", "archive", "-o", archive, REFERENCE, "LeanWebP",
                    "LeanWebP.lean", "Cli", "lakefile.toml", "lake-manifest.json",
                    "lean-toolchain"], cwd=top, check=True)
    subprocess.run(["tar", "-xf", archive], cwd=directory, check=True)
    decoder = directory / "LeanWebP" / "Decoder"
    insert_before(decoder / "Decode.lean", "        let kind := kindBits.toNat",
                  ['dbg_trace s!"vp8l transform {kindBits.toNat}"'])
    insert_before(decoder / "Decode.lean", "    if hb : 1 ≤ bits ∧ bits ≤ maxCacheBits then",
                  ['dbg_trace s!"vp8l cache-bits {bits}"'])
    insert_before(decoder / "Decode.lean", "        let (groups, r) ← readGroups",
                  ['dbg_trace s!"vp8l groups {groupCount}"'])
    insert_before(decoder / "Pixels.lean", "            let argb := cache.lookup key hkey",
                  ['dbg_trace "vp8l cache-hit"'])
    insert_before(decoder / "Pixels.lean", "                            let copied := Lz77.copyRun",
                  ['dbg_trace s!"vp8l copy {len.val} {dist}"'])
    for file, pattern, body, event in [
        ("PrefixCode.lean", "  | .single s", ".ok (s, r)", '"vp8l singleton"'),
        ("Pixels.lean", "    | some group", "sel.groups[group]?", 's!"vp8l entropy-group {group}"'),
    ]:
        path = decoder / file
        source = path.read_text()
        branch = f"{pattern} => {body}"
        if source.count(branch) != 1:
            raise RuntimeError(f"expected exactly one {branch!r} in {path}")
        indent = " " * (len(pattern) - len(pattern.lstrip()) + 2)
        path.write_text(source.replace(branch,
                        f"{pattern} =>\n{indent}dbg_trace {event}\n{indent}{body}"))
    subprocess.run(["lake", "build", "webp-verify"], cwd=directory,
                   stdout=sys.stderr, check=True)
    return directory / ".lake" / "build" / "bin" / "webp-verify"


def trace(binary, path):
    features = dict(sha256=hashlib.sha256(path.read_bytes()).hexdigest(),
                    transforms=[], cache_bits=[], cache_hits=0, groups=1,
                    singleton_symbols=0, overlapping_copies=0, longest_overlap=0)
    selected_groups = set()
    with subprocess.Popen([binary, "decode", path], stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT, text=True) as process:
        for line in process.stdout:
            if not line.startswith("vp8l "):
                print(line.rstrip(), file=sys.stderr)
                continue
            _, event, *values = line.split()
            if event == "transform":
                features["transforms"].append(TRANSFORMS[int(values[0])])
            elif event == "cache-bits":
                features["cache_bits"].append(int(values[0]))
            elif event == "cache-hit":
                features["cache_hits"] += 1
            elif event == "groups":
                features["groups"] = int(values[0])
            elif event == "entropy-group":
                selected_groups.add(int(values[0]))
            elif event == "singleton":
                features["singleton_symbols"] += 1
            elif event == "copy":
                length, distance = map(int, values)
                if distance < length:
                    features["overlapping_copies"] += 1
                    features["longest_overlap"] = max(features["longest_overlap"], length)
            else:
                raise ValueError(f"unknown instrumentation event {event}")
        if process.wait():
            raise RuntimeError(f"reference refused {path}")
    features["selected_entropy_groups"] = sorted(selected_groups)
    return features


def check_coverage(images):
    seen = {name for image in images for name in image["transforms"]}
    missing = sorted(set(TRANSFORMS) - seen)
    for name, present in [
        ("multiple transforms on one image", any(len(i["transforms"]) >= 2 for i in images)),
        ("color cache lookup", any(i["cache_hits"] for i in images)),
        ("overlapping copy of at least 64 pixels", any(i["longest_overlap"] >= 64 for i in images)),
        ("singleton decode", any(i["singleton_symbols"] for i in images)),
        ("multiple entropy groups used", any(len(i["selected_entropy_groups"]) >= 2 for i in images)),
    ]:
        if not present:
            missing.append(name)
    if missing:
        raise SystemExit("Missing corpus coverage: " + ", ".join(missing))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--require-coverage", action="store_true",
                        help="fail unless the inputs together cover the W0 decoder features")
    parser.add_argument("images", nargs="+", type=Path)
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as directory:
        binary = build_probe(Path(directory))
        report = {str(path): trace(binary, path) for path in args.images}
    print(json.dumps(report, indent=2, sort_keys=True))
    if args.require_coverage:
        check_coverage(report.values())


if __name__ == "__main__":
    main()
