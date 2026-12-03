"""Estimate the addressable W22 full-byte palette and singleton-alpha literal time."""
import gzip
import json
import math
from pathlib import Path
from collections import defaultdict
from statistics import fmean
import sys

folder=Path(sys.argv[1])
profile=json.loads((folder/'profile.json').read_text())
manifest=json.loads(Path('bench/manifest.json').read_text())['images']
stats={'span':defaultdict(list),'palette':defaultdict(list),'union':defaultdict(list),'transfer':defaultdict(list)}
images={}
for row in manifest:
    name=row['file']
    if name not in profile:continue
    assert row['split']=='dev' and row['expected']=='decoded'
    key=Path(name).stem
    p=folder/'stacks'/(key+'.folded')
    folded=p.read_bytes() if p.exists() else gzip.decompress(p.with_suffix('.folded.gz').read_bytes())
    total=span=palette=union=0
    for line in folded.decode().splitlines():
        frames,c=line.rsplit(' ',1);count=int(c)
        literal=key=='dev-noise' and 'Fast_LiteralBurst_span' in frames
        mapped=key=='dev-tiled' and 'Fast_PaletteIndex_colorIndexLoop' in frames
        total+=count
        span+=count*literal;palette+=count*mapped;union+=count*(literal or mapped)
    assert total==profile[name]['samples'] and total>0
    factor={'dev-noise':1-.1623,'dev-tiled':(1-.1979)*(1-.0489)}.get(key,1)
    images[key]=dict(samples=total,span=span,palette=palette,union=union,transfer=factor)
    for k,c in [('span',span),('palette',palette),('union',union)]:
        stats[k][row['workload']].append(math.log1p(-c/total))
    stats['transfer'][row['workload']].append(math.log(factor))
assert len(images)==9 and all(len(c)==8 for c in stats.values())
print(json.dumps(dict(images=images,class_balanced_time_factors={k:math.exp(fmean(fmean(v) for v in c.values())) for k,c in stats.items()},
    assumptions=['Stage factors assume free replacement of every sample attributed to each eligible stage, including indispensable work.',
        'Transfer multiplies earlier fresh-process P31 and P38c effects only on tiled. P51 applies only to noise. All bypass images are held at parity.']),indent=2))
