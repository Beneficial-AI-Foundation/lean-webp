"""Idealized ceiling for replacing the signed cross-color helper. Run from the repo root."""
import gzip
import json
import math
import sys
from collections import defaultdict
from pathlib import Path
from statistics import fmean


def ceiling(folder):
    profiles = json.loads((folder / "profile.json").read_text())
    manifest = json.loads(Path("bench/manifest.json").read_text())
    workloads = {i["file"]: i["workload"] for i in manifest["images"] if i["file"] in profiles}
    rows = {}
    by_class = defaultdict(list)
    for path, profile in profiles.items():
        file = folder / "stacks" / (Path(path).stem + ".folded")
        data = file.read_text() if file.exists() else gzip.decompress(
            file.with_suffix(".folded.gz").read_bytes()).decode()
        total = hits = 0
        for row in data.splitlines():
            stack, count = row.rsplit(" ", 1)
            total += int(count)
            if "Transforms_transformColorInverse" in stack or "Transforms_colorTransformDelta" in stack:
                hits += int(count)
        assert total == profile["samples"]
        fraction = hits / total
        remaining = 1 - fraction
        by_class[workloads[path]].append(math.log(remaining))
        rows[path] = dict(samples=total, cross_color_samples=hits,
                          fraction=fraction, maximum_speedup=1 / remaining)
    log_fraction = fmean(fmean(values) for values in by_class.values())
    return dict(images=rows, mixed_minimum_time_ratio=math.exp(log_fraction),
                mixed_maximum_speedup=math.exp(-log_fraction))


if __name__ == "__main__":
    print(json.dumps(ceiling(Path(sys.argv[1])), indent=2, sort_keys=True))
