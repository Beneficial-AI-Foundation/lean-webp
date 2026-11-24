"""Estimate the W22/W21 p95 single-call ratio from paired independent launches."""
from collections import defaultdict
import json
import math
from pathlib import Path
from statistics import fmean
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from summarize import estimate
p=Path(sys.argv[1]);d=defaultdict(lambda:defaultdict(lambda:defaultdict(list)))
for l in p.read_text().splitlines():
    row=json.loads(l);assert row['reps']==1
    d[row['image']][row['session']][row['engine']].append(row['ns'])
out={}
assert set(d)=={'dev-icon','dev-narrow'}
for name,sessions in d.items():
    assert len(sessions)==8
    groups={}
    for ix,t in sessions.items():
        assert set(t)=={'w21','w22'} and all(len(x)==121 for x in t.values())
        groups[ix]={e:sorted(xs)[math.ceil(.95*len(xs))-1]/1000 for e,xs in t.items()}
    ratio=estimate([math.log(x['w22']/x['w21']) for x in groups.values()],220121)
    out[name]=dict(**ratio,session_p95_us=groups)
print(json.dumps(out,indent=2))
