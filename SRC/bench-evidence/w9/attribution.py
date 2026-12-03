"""Reclassify W9 palette frames and bound isolated component opportunities from folded stacks."""
import gzip
import json
import math
import runpy
import sys
from collections import Counter, defaultdict
from pathlib import Path
from statistics import fmean

prior = runpy.run_path("bench/evidence/w7/stages.py")
stage = prior["stage_with_multi_lookup"]


def classify(stack):
    for frame in reversed(stack.split(";")):
        if "Fast_PaletteIndex" in frame:
            return "inverse transforms"
        label = stage(frame)
        if label != "other":
            return label
    return "other"


def analyze(folder):
    prior["w4"].stage_with_lookup = classify
    stages = prior["w4"].analyze(folder)
    manifest = json.loads(Path("bench/manifest.json").read_text())["images"]
    profiles = json.loads((folder / "profile.json").read_text())
    per_image = {}
    by_class = defaultdict(lambda: defaultdict(list))
    for item in manifest:
        file = item["file"]
        if file not in profiles:
            continue
        image = Path(file).stem
        with gzip.open(folder / "stacks" / (image + ".folded.gz"), "rt") as handle:
            counts = Counter()
            for row in handle:
                stack, weight = row.rsplit(" ", 1)
                n = int(weight)
                counts["total"] += n
                if "Transforms_colorIndexLoop" in stack or "PaletteIndex_colorIndexLoop" in stack:
                    counts["expansion"] += n
                    if "lean_nat_pow" in stack:
                        counts["expansion_pow"] += n
                if ("Fast_decodeTopImage" in stack and "decodeSubImage" not in stack
                        and "Pixels_decodePixelsWith" in stack and image in {"dev-tiled", "dev-large"}
                        and ("PrefixCode_step" in stack or "decodeSymbol" in stack)):
                    counts["cached_multi_symbols"] += n
                if "CodeLengths_readSimpleWith" in stack:
                    counts["simple_prefix_headers"] += n
                if "Pixels_insertRun" in stack and "Fast_Pixels_insertRunWith" not in stack:
                    counts["absent_cache_insert_run"] += n
        assert counts["total"] == profiles[file]["samples"]
        bounds = {}
        for key in ("expansion", "cached_multi_symbols", "simple_prefix_headers", "absent_cache_insert_run"):
            residual = 1 - counts[key] / counts["total"]
            bounds[key] = 1 / residual
            by_class[key][item["workload"]].append(math.log(residual))
        per_image[image] = dict(counts=dict(counts), ideal_speedup=bounds)
    mixed = {key: math.exp(-fmean(fmean(logs) for logs in workload.values()))
             for key, workload in by_class.items()}
    return dict(images=per_image, class_balanced_ceiling=mixed, stages=stages)


if __name__ == "__main__":
    print(json.dumps(analyze(Path(sys.argv[1])), indent=2, sort_keys=True))
