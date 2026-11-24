"""Nine development inputs, measured present-cache copy traffic and eligible subtract-green pass."""
from collections import defaultdict
import gzip
import json
import math
from pathlib import Path
from statistics import fmean
import sys

folder=Path(sys.argv[1])
events=json.loads(Path(sys.argv[2]).read_text())
manifest=json.loads(Path('bench/manifest.json').read_text())['images']
coverage=json.loads(Path('bench/coverage.json').read_text())
prof=json.loads((folder/'profile.json').read_text())
res=defaultdict(lambda:defaultdict(list))
images={}
for row in manifest:
    key=row['file']
    if key not in prof: continue
    assert row['split']=='dev' and row['expected']=='decoded'
    name=Path(key).stem
    file=folder/'stacks'/(name+'.folded')
    lines=(file.read_bytes() if file.is_file() else gzip.decompress(file.with_suffix('.folded.gz').read_bytes())).decode().splitlines()
    slot=green=both=total=0
    for line in lines:
        stack,count=line.rsplit(' ',1)
        n=int(count);total+=n
        c=events[key]['pixels']>0 and 'insertRun' in stack
        g=name=='dev-texture' and 'Transforms_apply' in stack and ('Array_mapMUnsafe_map' in stack or 'addGreen' in stack)
        slot+=n*c;green+=n*g;both+=n*(c or g)
    assert total==prof[key]['samples']
    images[name]=dict(total=total,present_cache_copied_pixels=events[key]['pixels'],cache_fold=slot,cache_absent_green_map=green,union=both)
    for stage,count in [('slot',slot),('green',green),('union',both)]:
        res[stage][row['workload']].append(math.log1p(-count/total))
print(json.dumps(dict(images=images,ideal_mixed_speedup={s:math.exp(-fmean(fmean(v) for v in cls.values())) for s,cls in res.items()}),indent=2))
