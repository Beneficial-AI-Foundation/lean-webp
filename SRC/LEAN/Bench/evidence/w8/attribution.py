"""Count entropy-selector and palette-expansion samples. Run from the repository root."""
import gzip
import json
import math
import sys
from collections import defaultdict
from pathlib import Path
from statistics import fmean


def analyze(folder):
    manifest = json.loads(Path("bench/manifest.json").read_text())["images"]
    coverage = json.loads(Path("bench/coverage.json").read_text())
    profiles = json.loads((folder / "profile.json").read_text())
    class_logs = defaultdict(list)
    images = {}
    for item in manifest:
        path = item["file"]
        if path not in profiles:
            continue
        file = folder / "stacks" / (Path(path).stem + ".folded")
        data = file.read_text() if file.exists() else gzip.decompress(
            file.with_suffix(".folded.gz").read_bytes()).decode()
        total = selector = powers = division = shifts = expansion = expansion_pow = 0
        for line in data.splitlines():
            stack, weight = line.rsplit(" ", 1)
            count = int(weight)
            total += count
            if ("Fast_decodeTopImage" in stack and "decodeSubImage" not in stack
                    and coverage[path]["selected_entropy_groups"]
                    and any(name in stack for name in ("CodeSelector_codesFor", "Pixels_selectGroup",
                                                       "MultiLookup_PreparedSelector_select"))):
                selector += count
                powers += count if "lean_nat_pow" in stack else 0
                division += count if "lean_nat_div" in stack else 0
                shifts += count if "lean_nat_shiftr" in stack else 0
            if "Transforms_colorIndexLoop" in stack:
                expansion += count
                expansion_pow += count if "lean_nat_pow" in stack else 0
        assert profiles[path]["samples"] == total
        remaining = 1 - expansion / total
        class_logs[item["workload"]].append(math.log(remaining))
        images[path] = dict(samples=total, selector=selector, selector_pow=powers,
                            selector_div=division, selector_shiftr=shifts,
                            palette_expansion=expansion, palette_pow=expansion_pow,
                            palette_expansion_ceiling=1/remaining)
    average = fmean(fmean(xs) for xs in class_logs.values())
    return dict(images=images, palette_mixed_ceiling=math.exp(-average),
                palette_mixed_minimum_time_ratio=math.exp(average))


if __name__ == "__main__":
    print(json.dumps(analyze(Path(sys.argv[1])), indent=2, sort_keys=True))
