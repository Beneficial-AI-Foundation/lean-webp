"""Repeat the W16 noise throughput and single-call latency, and bypass comparisons in independent process pairs."""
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
bins=dict(zip(["w15","w16"],map(Path,sys.argv[1:3]),strict=True))
os.sched_setaffinity(0,{7})
seed=580163
rng=random.Random(seed)
start=datetime.datetime.now(datetime.timezone.utc).isoformat()
records=[]
results={}
names=["icon","palette","photo","large","narrow","sprite","tiled","texture","noise"]
for name in rng.sample(names,len(names)):
    singles=[]
    batches=[]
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
                count=41 if single else 4
                ns={e:[] for e in order}
                for r in range(count):
                    for p,e in enumerate(order if (r+flip)%2==0 else order[::-1]):
                        row=ws[e].batch(1) if single else ws[e].measured()
                        ns[e].append(row["ns"]/row["reps"])
                        records.append(dict(image=name,session=session,round=r,single=single,engine=e,position=p,**row))
                if single:
                    singles.append(math.log(median(ns["w16"])/median(ns["w15"])))
                else:
                    batches.append(fmean(math.log(h/b) for h,b in zip(ns["w16"],ns["w15"],strict=True)))
            for w in ws.values():
                w.p.stdin.close()
                assert w.p.wait()==0
    results[name]={}
    for k,v in [("batches",batches),("individual_medians",singles)]:
        bs=sorted(math.exp(fmean(rng.choices(v,k=len(v)))) for _ in range(10000))
        results[name][k]=dict(ratio=math.exp(fmean(v)),lower05=bs[499],upper95=bs[9499],process_ratios=list(map(math.exp,v)))
mixture=[]
for session in range(12):
    def logtime(name):
        return math.log(results[name]["batches"]["process_ratios"][session])
    mixture.append(fmean([fmean([logtime("palette"),logtime("tiled")])]+[logtime(name) for name in names if name not in ("palette","tiled")]))
bs=sorted(math.exp(fmean(rng.choices(mixture,k=12))) for _ in range(10000))
results["eight-class-mixed"]=dict(ratio=math.exp(fmean(mixture)),lower05=bs[499],upper95=bs[9499],session_ratios=list(map(math.exp,mixture)))
run.write(root/"raw.json",records)
run.write(root/"scores.json",results)
run.write(root/"metadata.json",dict(hash={k:run.sha(v) for k,v in bins.items()},seed=seed,start=start,end=datetime.datetime.now(datetime.timezone.utc).isoformat(),cpu=7))
