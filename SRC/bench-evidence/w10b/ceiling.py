"""Attribute inclusive post-copy cache scans to the scalar and prepared release paths."""
import gzip
import json
import math
import sys
from collections import Counter, defaultdict
from pathlib import Path
from statistics import fmean


def analyze(folder):
    profiles = json.loads((folder/'profile.json').read_text())
    manifest = json.loads(Path('bench/manifest.json').read_text())['images']
    coverage = json.loads(Path('bench/coverage.json').read_text())
    images = {}
    logs = defaultdict(list)
    for image in manifest:
        file = image['file']
        if file not in profiles:
            continue
        name = Path(file).stem
        total = 0
        frames = Counter()
        with gzip.open(folder/'stacks'/(name+'.folded.gz'), 'rt') as stream:
            for line in stream:
                stack, weight = line.rsplit(' ', 1)
                n = int(weight)
                total += n
                if 'Pixels_insertRun' not in stack:
                    continue
                subimage = 'decodeSubImage' in stack
                if 'MultiLookup_loop' in stack:
                    path = 'multi'
                    absent = not coverage[file]['cache_bits']
                elif 'LookupPixels_loop' in stack:
                    path, absent = 'single', True
                elif 'Pixels_decodePixelsWith' in stack:
                    path = 'scalar'
                    # W10 untiled absent sub-images all called frozen decodePixels;
                    # on W10b the only sampled sub-image scans left are present.
                    absent = not subimage and not coverage[file]['cache_bits']
                else:
                    path, absent = 'scalar', True  # W10's zero-size untiled scalar delegation
                which = 'absent' if absent else 'present'
                frames[f'{which}_{path}_{"sub" if subimage else "top"}'] += n
        assert total == profiles[file]['samples']
        affected = sum(n for k,n in frames.items() if k.startswith('absent_'))
        fraction = affected / total
        images[name] = dict(samples=total, scan_samples=dict(frames), affected_samples=affected,
                            affected_fraction=fraction, speedup_ceiling=1/(1-fraction))
        logs[image['workload']].append(math.log1p(-fraction))
    return dict(images=images, mixed_speedup_ceiling=math.exp(-fmean(fmean(xs) for xs in logs.values())))


if __name__ == '__main__':
    print(json.dumps(analyze(Path(sys.argv[1])), indent=2, sort_keys=True))
