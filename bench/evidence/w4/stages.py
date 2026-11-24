"""Reattribute new W4 function names in the original folded stacks.
Run from the repo root with a quick-run or evidence directory as the argument.
"""
import gzip
import json
import sys
from collections import Counter
from pathlib import Path
from statistics import fmean

sys.path.insert(0, str(Path.cwd() / "bench"))
from profile import stage


def stage_with_lookup(stack):
    for frame in reversed(stack.split(";")):
        existing = stage([frame])
        if existing != "other":
            return existing
        if "LookupPixels_prepare" in frame or any(
            "Lookup8_" + fn in frame for fn in ("prepare", "build", "walk", "pack", "bytesOf", "candidate")
        ):
            return "lookup table setup"
        if "Lookup8_" in frame:
            return "symbol lookup"
        if "LookupPixels_loop" in frame:
            return "other pixel loop"
    return "other"


def analyze(folder):
    manifest = json.loads(Path("bench/manifest.json").read_text())["images"]
    raw = json.loads((folder / "profile.json").read_text())
    counts = {}
    for file, profile in raw.items():
        path = folder / "stacks" / (Path(file).stem + ".folded")
        folded = path.read_text() if path.exists() else gzip.decompress(
            path.with_suffix(".folded.gz").read_bytes()).decode()
        stages = Counter()
        for row in folded.splitlines():
            stack, n = row.rsplit(" ", 1)
            stages[stage_with_lookup(stack)] += int(n)
        assert stages.total() == profile["samples"]
        counts[file] = stages
    class_names = sorted({i["workload"] for i in manifest if i["file"] in raw})
    stage_names = sorted(set().union(*counts.values()))
    shares = {}
    for cls in class_names:
        files = [i["file"] for i in manifest if i["file"] in raw and i["workload"] == cls]
        shares[cls] = {s: fmean(counts[f][s] / counts[f].total() for f in files) for s in stage_names}
    mixed = {s: fmean(v[s] for v in shares.values()) for s in stage_names}
    return dict(counts=counts, classes=shares, class_balanced=mixed)


if __name__ == "__main__":
    print(json.dumps(analyze(Path(sys.argv[1])), indent=2, sort_keys=True))
