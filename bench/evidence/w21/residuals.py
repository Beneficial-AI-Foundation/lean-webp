"""Recount candidate-specific W21 ceilings over the nine unmodified dev profiles."""
import gzip,json,math,sys
from collections import defaultdict,Counter
from pathlib import Path
from statistics import fmean

folder=Path(sys.argv[1])
rows={}; residuals=defaultdict(lambda:defaultdict(list))
for i in json.loads(Path('bench/manifest.json').read_text())['images']:
    if i['split']!='dev' or i['expected']!='decoded':continue
    name=Path(i['file']).stem
    p=folder/'stacks'/(name+'.folded')
    data=p.read_text() if p.exists() else gzip.decompress(Path(str(p)+'.gz').read_bytes()).decode()
    total=0;seen=Counter()
    for line in data.splitlines():
        stack,size=line.rsplit(' ',1);n=int(size);total+=n
        desc='Fast_CodeLengths_readPrefixCode' in stack
        lookup=any(k in stack for k in ('Lookup8_prepare','Lookup8_build___','Lookup8_bytesOf'))
        tight=desc and 'readCodeLengthCodeWith' not in stack and any(k in stack for k in ('Fast_FusedBuilder_scan','Fast_LengthReservoir_body','Fast_LengthReservoir_wordLoop'))
        for k,hit in [('P57 descriptor scope',desc),('P57 table setup',lookup),('P57 union',desc or lookup),('P57 scan or length body',tight),('P51 noise span inclusive',name=='dev-noise' and 'LiteralBurst_span' in stack),('post-copy machine cache fold','RunSlots_' in stack)]:
            seen[k]+=hit*n
    rows[name]=dict(samples=total,counts=seen)
    for k,n in seen.items():residuals[k][i['workload']].append(math.log1p(-n/total))
ceilings={k:math.exp(-fmean(fmean(x) for x in groups.values())) for k,groups in residuals.items()}
print(json.dumps(dict(images=rows,ideal_mixed_speedup=ceilings),indent=2,sort_keys=True))
