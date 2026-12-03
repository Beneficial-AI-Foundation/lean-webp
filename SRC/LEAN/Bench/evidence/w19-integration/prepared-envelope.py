"""Estimate the optimistic prepared-loop ceiling from the integrated W19 call stacks."""
import json
import math
from pathlib import Path
import sys
from collections import defaultdict
from statistics import fmean

folder=Path(sys.argv[1])
data=json.loads((folder/'attribution.json').read_text())
manifest=json.loads(Path('bench/manifest.json').read_text())['images']
residual=defaultdict(list)
report={}
for row in manifest:
    name=Path(row['file']).stem
    if name not in data['images']:
        continue
    image=data['images'][name]
    inside=image['inside_prepared']
    scope=sum(inside.get(s,0) for s in ['pixel loop remainder','symbol and bit operations','group selection'])
    total=image['samples']
    share=scope/total
    residual[row['workload']].append(math.log1p(-share))
    report[name]=dict(targeted_samples=scope,total_samples=total,whole_loop=image['inclusive'].get('whole_prepared_loop',0),upper_image_speedup=1/(1-share))
print(json.dumps(dict(images=report,ideal_mixed_speedup=math.exp(-fmean(fmean(v) for v in residual.values())),whole_loop_ceiling=data['inclusive_mixed_ceilings']['whole_prepared_loop']),indent=2))
