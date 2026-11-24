"""Attribute release stacks and bound the P20 loop and its lookup/selection portion."""
import gzip
import json
import math
import runpy
import sys
from collections import Counter, defaultdict
from pathlib import Path
from statistics import fmean

w9 = runpy.run_path("bench/evidence/w9/attribution.py")


def classify(stack):
    for frame in reversed(stack.split(";")):
        if any(key in frame for key in ("CachedLookup_choosePlan", "CachedLookup_weight",
                                        "CachedLookup_Channels_build")):
            return "lookup table setup"
        label = w9["classify"](frame)
        if label != "other":
            return label
    return "other"


def analyze(folder):
    w4 = w9["prior"]["w4"]
    w4.stage_with_lookup = classify
    stages = w4.analyze(folder)
    manifest = json.loads(Path("bench/manifest.json").read_text())["images"]
    profiles = json.loads((folder / "profile.json").read_text())
    images = {}
    by_class = defaultdict(lambda: defaultdict(list))
    for item in manifest:
        file = item["file"]
        if file not in profiles:
            continue
        image = Path(file).stem
        counts = Counter()
        with gzip.open(folder / "stacks" / (image + ".folded.gz"), "rt") as handle:
            for row in handle:
                stack, weight = row.rsplit(" ", 1)
                n = int(weight)
                counts["total"] += n
                if "MultiLookup_loop" in stack:
                    counts["prepared_loop"] += n
                    if "Lookup8_decode" in stack or "MultiLookup_PreparedSelector_select" in stack:
                        counts["prepared_lookup_or_select"] += n
                    if "PrefixCode_decodeSymbol" in stack or "PrefixCode_step" in stack:
                        counts["prepared_original_symbol"] += n
                if "CodeLengths_readSimpleWith" in stack:
                    counts["simple_prefix_headers"] += n
        assert counts["total"] == profiles[file]["samples"]
        bounds = {}
        for key in ("prepared_loop", "prepared_lookup_or_select", "simple_prefix_headers"):
            residual = 1 - counts[key] / counts["total"]
            bounds[key] = 1 / residual
            by_class[key][item["workload"]].append(math.log(residual))
        images[image] = dict(counts=dict(counts), ideal_speedup=bounds)
    ceilings = {key: math.exp(-fmean(fmean(logs) for logs in workloads.values()))
                for key, workloads in by_class.items()}
    return dict(images=images, mixed_ideal_speedup=ceilings, stages=stages)


if __name__ == "__main__":
    print(json.dumps(analyze(Path(sys.argv[1])), indent=2, sort_keys=True))
