import contextlib, json, math, os, random, sys, time
from pathlib import Path
from statistics import fmean
sys.path.insert(0,str(Path('bench').resolve()))
import run
root=Path.cwd();out=root/'build/probes/w29-color-predictor'
images=[x for x in json.loads(run.MANIFEST.read_text())['images'] if x['split']=='dev' and x['expected']=='decoded']
assert len(images)==9 and os.sched_getaffinity(0)=={6}
bins={'control':out/'control-runner','threshold':out/'candidate-runner'}
rng=random.Random(861203);names=['icon','large','narrow','noise','palette','photo','sprite','texture','tiled']
process={n:[] for n in names};mix=[]
with (out/'fresh.jsonl').open('x') as log:
 for session in range(6):
  sessionRatios={}
  for img in rng.sample(images,len(images)):
   f=img['file']; times={e:[] for e in bins}; launch=list(bins);rng.shuffle(launch)
   with contextlib.ExitStack() as stack:
    workers={}
    for e in launch:
     run.RUNNER=bins[e];workers[e]=run.Worker(stack,'head',f);workers[e].measured()
    for r in range(4):
     order=list(bins);rng.shuffle(order)
     for pos,e in enumerate(order):
      t=time.time_ns();row=dict(session=session,image=f,round=r,order=pos,engine=e,**workers[e].measured(),start_ns=t,end_ns=time.time_ns())
      times[e].append(row['ns']/row['reps']);log.write(json.dumps(row)+'\n')
    for w in workers.values():w.p.stdin.close();assert w.p.wait()==0
   ratio=math.exp(fmean(math.log(a/b) for a,b in zip(times['threshold'],times['control'],strict=True)))
   name=Path(f).stem.removeprefix('dev-');sessionRatios[name]=ratio;process[name].append(math.log(ratio))
  byClass={}
  for im in images:byClass.setdefault(im['workload'],[]).append(Path(im['file']).stem.removeprefix('dev-'))
  mix.append(fmean(fmean(math.log(sessionRatios[n]) for n in fs) for fs in byClass.values()))
  log.flush();print('session',session+1,'mixed',math.exp(mix[-1]),flush=True)
def estimate(vals,seed):
 r=random.Random(seed);d=sorted(math.exp(fmean(r.choices(vals,k=len(vals)))) for _ in range(10000))
 return dict(ratio=math.exp(fmean(vals)),lower05=d[499],upper95=d[9499],sessions=[math.exp(v) for v in vals])
result={n:estimate(v,861203+i) for i,(n,v) in enumerate(process.items())}
result['equal-class-mixed']=estimate(mix,861203+len(process))
run.write(out/'fresh-score.json',result)
run.write(out/'fresh-meta.json',dict(start_ns=0,end_ns=time.time_ns(),core=6,sessions=6,rounds=4,seed=861203,runners={e:run.sha(p) for e,p in bins.items()}))
print(json.dumps({k:v for k,v in result.items()},sort_keys=True),flush=True)
