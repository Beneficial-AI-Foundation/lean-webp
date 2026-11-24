"""Repeat the W10b/W11 bypass path comparison across independently started process pairs."""
import datetime
import hashlib
import json
import math
import os
from pathlib import Path
import random
from statistics import fmean
import sys
import contextlib

sys.path.insert(0,str(Path("bench").resolve()))
import run
os.sched_setaffinity(0,{7})
out=Path(sys.argv[3])
out.mkdir(exist_ok=False)
engines=dict(zip(("w10b","w11"),map(Path,sys.argv[1:3]),strict=True))
fixture = sys.argv[4]
assert fixture in ("texture","noise","palette")
log=[]
runs=[]
rng=random.Random(79304)
start=datetime.datetime.now(datetime.timezone.utc).isoformat()
for session in range(12):
    names=list(engines)
    if session%2: names.reverse()
    samples=[]
    first=rng.randrange(2)
    with contextlib.ExitStack() as stack:
        workers={}
        for n in names:
            run.RUNNER=engines[n]
            w=run.Worker(stack,"head",f"bench/corpus/dev-{fixture}.webp")
            w.measured()
            workers[n]=w
        for r in range(4):
            times={}
            for k,n in enumerate(names if (r+first)%2==0 else names[::-1]):
                row=workers[n].measured()
                log.append(dict(session=session,round=r,engine=n,position=k,**row))
                times[n]=row["ns"]/row["reps"]
            samples.append(math.log(times["w11"]/times["w10b"]))
        for w in workers.values():
            w.p.stdin.close()
            assert w.p.wait()==0
    runs.append(fmean(samples))
boot=sorted(math.exp(fmean(rng.choices(runs,k=len(runs)))) for _ in range(10000))
run.write(out/"score.json",dict(ratio=math.exp(fmean(runs)),lower05=boot[499],upper95=boot[9499],session_ratios=[math.exp(x) for x in runs]))
run.write(out/"batches.json",log)
run.write(out/"meta.json",dict(start_utc=start,end_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),
    runner_sha256={n:run.sha(p) for n,p in engines.items()},core=7,image=fixture,seed=79304,sessions=12,rounds=4))
