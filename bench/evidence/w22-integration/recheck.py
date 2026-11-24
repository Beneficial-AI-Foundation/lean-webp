"""Repeat the W22 prefix setup and bypass throughput and individual latency in independent process pairs."""
import contextlib
import datetime
import math
import os
from pathlib import Path
import random
from statistics import fmean,median
import sys

sys.path.insert(0,str(Path("bench").resolve()))
import run
root=Path(sys.argv[3])
root.mkdir(exist_ok=False,parents=True)
bins=dict(zip(["w21","w22"],map(Path,sys.argv[1:3]),strict=True))
os.sched_setaffinity(0,{7})
seed=600224
rng=random.Random(seed)
start=datetime.datetime.now(datetime.timezone.utc).isoformat()
records=[]
results={}
for name in rng.sample(["photo","noise","large","tiled","texture","icon","narrow","palette","sprite"],9):
    singles=[]
    batches=[]
    p95s=[]
    for session in range(12):
        order=list(bins) if session%2==0 else list(bins)[::-1]
        with contextlib.ExitStack() as pool:
            ws={}
            for e in order:
                run.RUNNER=bins[e]
                w=run.Worker(pool,"head",f"bench/corpus/dev-{name}.webp")
                w.measured()
                ws[e]=w
            flip=rng.randrange(2)
            for single in [False,True]:
                count=(121 if name in ["icon","narrow"] else 41) if single else 4
                ns={e:[] for e in order}
                for r in range(count):
                    for p,e in enumerate(order if (r+flip)%2==0 else order[::-1]):
                        row=ws[e].batch(1) if single else ws[e].measured()
                        ns[e].append(row["ns"]/row["reps"])
                        records.append(dict(image=name,session=session,round=r,single=single,engine=e,position=p,**row))
                if single:
                    p95s.append(math.log(sorted(ns["w22"])[math.ceil(.95*count)-1]/sorted(ns["w21"])[math.ceil(.95*count)-1]))
                    singles.append(math.log(median(ns["w22"])/median(ns["w21"])))
                else:
                    batches.append(fmean(math.log(h/b) for h,b in zip(ns["w22"],ns["w21"],strict=True)))
            for w in ws.values():
                w.p.stdin.close()
                assert w.p.wait()==0
    results[name]={}
    for k,v in [("batches",batches),("individual_medians",singles),("individual_p95s",p95s)]:
        bs=sorted(math.exp(fmean(rng.choices(v,k=len(v)))) for _ in range(10000))
        results[name][k]=dict(ratio=math.exp(fmean(v)),lower05=bs[499],upper95=bs[9499],process_ratios=list(map(math.exp,v)))
run.write(root/"raw.json",records)
run.write(root/"scores.json",results)
run.write(root/"metadata.json",dict(hash={k:run.sha(v) for k,v in bins.items()},seed=seed,start=start,end=datetime.datetime.now(datetime.timezone.utc).isoformat(),cpu=7))
