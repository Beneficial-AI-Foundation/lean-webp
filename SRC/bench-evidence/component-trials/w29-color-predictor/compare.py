import contextlib, datetime, hashlib, json, math, os, random, sys, time
from pathlib import Path
from statistics import fmean, median
sys.path.insert(0,str(Path('bench').resolve()))
import run
root=Path.cwd()
out=root/'build/probes/w29-color-predictor'
images=[x for x in json.loads(run.MANIFEST.read_text())['images'] if x['split']=='dev' and x['expected']=='decoded']
assert len(images)==9 and os.sched_getaffinity(0)=={6}
bins={e:(out/('control-runner' if e=='control' else 'candidate-runner')) for e in ['control','candidate']}
start=time.time_ns(); rng=random.Random(run.SEED); raw=[]; single={}
with contextlib.ExitStack() as pool, (out/'paired.jsonl').open('x') as log:
 workers={}
 for img in images:
  for e in bins:
   run.RUNNER=bins[e]
   workers[img['file'],e]=run.Worker(pool,'head',img['file'])
   workers[img['file'],e].measured()
 for r in range(12):
  for img in rng.sample(images,len(images)):
   f=img['file']; order=['control','candidate']; rng.shuffle(order)
   for pos,e in enumerate(order):
    t=time.time_ns(); row=dict(round=r,file=f,engine=e,order=pos,start_ns=t,**workers[f,e].measured(),end_ns=time.time_ns())
    raw.append(row); log.write(json.dumps(row)+'\n')
  log.flush(); print(f'round {r+1}/12',flush=True)
 for img in images:
  f=img['file']; single[f]={e:[workers[f,e].batch(1)['ns'] for _ in range(31)] for e in bins}
 for w in workers.values():
  w.p.stdin.close(); assert w.p.wait()==0
run.write(out/'single_ns.json',single)
classes={}
for image in images: classes.setdefault(image['workload'],[]).append(image['file'])
by={(x['file'],x['engine'],x['round']):x for x in raw}
logs={c:[] for c in classes}; per={}
for f in [x['file'] for x in images]:
 vals=[math.log((by[f,'candidate',r]['ns']/by[f,'candidate',r]['reps'])/(by[f,'control',r]['ns']/by[f,'control',r]['reps'])) for r in range(12)]
 per[f]=dict(ratio=math.exp(fmean(vals)),samples=[math.exp(x) for x in vals],control_median_us=median(single[f]['control'])/1000,candidate_median_us=median(single[f]['candidate'])/1000,control_p95_us=sorted(single[f]['control'])[29]/1000,candidate_p95_us=sorted(single[f]['candidate'])[29]/1000,control_peak_rss_kib=max(x['peak_rss_kib'] for x in raw if x['file']==f and x['engine']=='control'),candidate_peak_rss_kib=max(x['peak_rss_kib'] for x in raw if x['file']==f and x['engine']=='candidate'))
for c,files in classes.items(): logs[c]=list(map(fmean,zip(*( [math.log((by[f,'candidate',r]['ns']/by[f,'candidate',r]['reps'])/(by[f,'control',r]['ns']/by[f,'control',r]['reps'])) for r in range(12)] for f in files))))
round_logs=list(map(fmean,zip(*logs.values())))
boot_rng=random.Random(run.SEED); draws=sorted(math.exp(fmean(boot_rng.choices(round_logs,k=12))) for _ in range(10000))
score=dict(aggregate=math.exp(fmean(round_logs)),lower_05=draws[499],upper_95=draws[9499],classes={c:math.exp(fmean(v)) for c,v in logs.items()},images=per,rounds=12,seed=run.SEED)
run.write(out/'score.json',score)
meta=dict(start_ns=start,end_ns=time.time_ns(),core=6,affinity=list(os.sched_getaffinity(0)),rounds=12,seed=run.SEED,baseline_commit=run.output('git','rev-parse','HEAD'),dirty=run.output('git','status','--porcelain'),manifest_sha256=run.sha(run.MANIFEST),coverage_sha256=run.sha('bench/coverage.json'),runners={k:run.sha(v) for k,v in bins.items()},host=run.output('uname','-a'),lean=run.output('lean','--version'),gcc=run.output('gcc','--version').splitlines()[0],libwebp_commit=run.output('git','-C','tools/libwebp-v1.6.0','rev-parse','HEAD'))
run.write(out/'timing.json',meta)
print(json.dumps({'aggregate':score['aggregate'],'upper95':score['upper_95'],'classes':score['classes']},sort_keys=True),flush=True)
