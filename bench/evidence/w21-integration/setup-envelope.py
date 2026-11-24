"""Estimate sampled setup ceilings on the current public development runner."""
from collections import defaultdict
import gzip
import json
import math
from pathlib import Path
from statistics import fmean
import sys

folder = Path(sys.argv[1])
prof = json.loads((folder/'profile.json').read_text())
rows = json.loads(Path('bench/manifest.json').read_text())['images']
stages = ['prefix','primary_table','union','lengths_or_scan']
classes = {stage:defaultdict(list) for stage in stages}
images = {}
for row in rows:
    if row['file'] not in prof: continue
    assert row['split']=='dev' and row['expected']=='decoded'
    name = Path(row['file']).stem
    path = folder/'stacks'/(name+'.folded')
    data = path.read_bytes() if path.exists() else gzip.decompress(path.with_suffix('.folded.gz').read_bytes())
    counts = dict.fromkeys(stages,0)
    total = 0
    for line in data.decode().splitlines():
        stack,weight = line.rsplit(' ',1)
        weight = int(weight)
        prefix = 'Fast_CodeLengths_readPrefixCode' in stack
        primary = any(s in stack for s in ['Lookup8_prepare','Lookup8_build___','Lookup8_bytesOf'])
        narrow = prefix and 'readCodeLengthCodeWith' not in stack and any(s in stack for s in ['Fast_FusedBuilder_scan','Fast_LengthReservoir_body','Fast_LengthReservoir_wordLoop'])
        for k,present in zip(stages,[prefix,primary,prefix or primary,narrow],strict=True):
            counts[k]+=weight*present
        total+=weight
    assert total==prof[row['file']]['samples']
    images[name]=dict(total=total,**counts)
    for k in stages:classes[k][row['workload']].append(math.log1p(-counts[k]/total))
assert len(images)==9 and all(len(c)==8 for c in classes.values())
print(json.dumps(dict(images=images,mixed_ideal_time_reduction={
    k:1-math.exp(fmean(fmean(v) for v in c.values())) for k,c in classes.items()}),indent=2))
