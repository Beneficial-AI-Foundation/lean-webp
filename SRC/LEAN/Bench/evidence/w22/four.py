"""Counterbalance all four cumulative public executables by order and predecessor."""
from pathlib import Path
import json, os, random, sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
import compare

def main():
    names=['w21','direct','descriptors','w22']
    paths=dict(zip(names,map(Path,sys.argv[1:5]),strict=True))
    out=Path(sys.argv[5])
    out.mkdir(exist_ok=False)
    os.sched_setaffinity(0,{7})
    seed=47622
    rng=random.Random(seed)
    fixtures=compare.IMAGES
    orders={f:rng.sample(names,4) for f in fixtures}
    square=[[0,1,3,2],[1,2,0,3],[2,3,1,0],[3,0,2,1]]
    start=compare.utc()
    with compare.workers(names,fixtures,paths) as active, (out/'four.jsonl').open('w') as log:
        for rnd in range(12):
            for f in rng.sample(fixtures,len(fixtures)):
                order=[orders[f][i] for i in square[rnd%4]]
                compare.measure(log,active,order,f,rnd,0)
            log.flush()
    compare.run.write(out/'meta.json',dict(start=start,end=compare.utc(),core=7,seed=seed,rounds=12,
        fixture_orders=orders,square=square,hashes={k:compare.run.sha(v) for k,v in paths.items()}))
if __name__=='__main__': main()
