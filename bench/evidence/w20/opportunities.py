"""Count disjoint frames for follow-up experiments, once per sampled stack."""
import gzip,json,math,sys
from collections import Counter,defaultdict
from pathlib import Path
from statistics import fmean
p=Path(sys.argv[1])
profiles=json.loads((p/'profile.json').read_text());imgs={}
members=defaultdict(lambda:defaultdict(list))
for item in json.loads(Path('bench/manifest.json').read_text())['images']:
    f=item['file']
    if f not in profiles:continue
    im=Path(f).stem;t=p/'stacks'/(im+'.folded')
    lines=(t.read_text() if t.exists() else gzip.decompress(t.with_suffix('.folded.gz').read_bytes()).decode()).splitlines()
    counts=Counter();tot=0
    for l in lines:
        s,n=l.rsplit(' ',1);v=int(n);tot+=v
        cache='insertRun' in s
        prefix=any(k in s for k in ('Fast_PrefixCode_build','Fast_FusedBuilder_build','LengthReservoir_'))
        texture=im=='dev-texture' and any(k in s for k in ('Transforms_apply','Fast_Transforms','PaletteIndex_expand'))
        assert sum([cache,prefix,texture])<=1
        for name,ok in [('post_copy_cache',cache),('normal_prefix',prefix),('texture_green',texture)]:
            counts[name]+=v*ok
    assert tot==profiles[f]['samples']
    for k,v in counts.items():members[k][item['workload']].append(math.log1p(-v/tot))
    imgs[im]=dict(samples=tot,**counts)
print(json.dumps(dict(images=imgs,ideal_mixed_speedups={k:math.exp(-fmean(fmean(v) for v in d.values())) for k,d in members.items()}),indent=2))
