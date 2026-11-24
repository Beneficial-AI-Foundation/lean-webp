"""Optimistic ceiling for accelerating entropy-group selection on tiled development inputs."""
import gzip
import json
import math
import sys
from collections import defaultdict
from pathlib import Path
from statistics import fmean


def summarize(folder):
    manifest = json.loads(Path("bench/manifest.json").read_text())["images"]
    coverage = json.loads(Path("bench/coverage.json").read_text())
    profiles = json.loads((folder / "profile.json").read_text())
    rows = {}
    logs = defaultdict(list)
    for item in manifest:
        path = item["file"]
        if path not in profiles:
            continue
        file = folder / "stacks" / (Path(path).stem + ".folded")
        data = file.read_text() if file.exists() else gzip.decompress(
            file.with_suffix(".folded.gz").read_bytes()).decode()
        total = selector = pow_div = 0
        for row in data.splitlines():
            stack, weight = row.rsplit(" ", 1)
            count = int(weight)
            total += count
            if (coverage[path]["selected_entropy_groups"] and "Fast_decodeTopImage" in stack
                    and "decodeSubImage" not in stack
                    and ("CodeSelector_codesFor" in stack or "MultiLookup_PreparedSelector_select" in stack)):
                selector += count
                if "lean_nat_pow" in stack or "lean_nat_div" in stack:
                    pow_div += count
        assert total == profiles[path]["samples"]
        remaining = 1 - selector / total
        rows[path] = dict(samples=total, selector=selector, selector_pow_div=pow_div,
                          maximum_speedup=1/remaining)
        logs[item["workload"]].append(math.log(remaining))
    log_ratio = fmean(fmean(v) for v in logs.values())
    return dict(images=rows, mixed_ceiling_speedup=math.exp(-log_ratio),
                mixed_minimum_time_ratio=math.exp(log_ratio))


if __name__ == "__main__":
    print(json.dumps(summarize(Path(sys.argv[1])), indent=2, sort_keys=True))
