"""Paired image, class and mixed time ratios across cumulative decoder increments."""
import json,math,sys
from collections import defaultdict
from pathlib import Path
from statistics import fmean
sys.path.insert(0,str(Path(__file__).resolve().parent))
from summarize import estimate
rows=[json.loads(s) for s in (Path(sys.argv[1])/'four.jsonl').read_text().splitlines()]
assert len(rows)==432 and all(v['ns']>=100_000_000 for v in rows)
times={(r['image'],r['round'],r['engine']):r['ns']/r['reps'] for r in rows}
assert len(times)==len(rows)
imgs={Path(i['file']).stem:i['workload'] for i in json.loads(Path('bench/manifest.json').read_text())['images'] if i['split']=='dev' and i['expected']=='decoded'}
results={}
for num,den in [('direct','w21'),('descriptors','w21'),('w22','direct'),('w22','descriptors'),('w22','w21')]:
    members=defaultdict(list)
    per={}
    for im,cls in imgs.items():
        logs=[math.log(times[im,r,num]/times[im,r,den]) for r in range(12)]
        per[im]=estimate(logs,1904)
        members[cls].append(logs)
    classes={cls:list(map(fmean,zip(*data))) for cls,data in members.items()}
    results[num+'_over_'+den]=dict(images=per,classes={k:estimate(v,1904) for k,v in classes.items()},aggregate=estimate(list(map(fmean,zip(*classes.values()))),1904))
print(json.dumps(results,indent=2,sort_keys=True))
