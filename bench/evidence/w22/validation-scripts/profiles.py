"""Collect same-window development samples and allocated bytes for the three comparison controls."""
import json,math,sys
from pathlib import Path
from statistics import median
sys.path.insert(0,str(Path('bench').resolve()))
import run
from profile import profile
scores=list(map(json.loads,Path('build/w22-four/four.jsonl').read_text().splitlines()))
for arm in ['w21','direct','descriptors']:
    out=Path('build/w22-aux-profiles')/arm
    out.mkdir(exist_ok=True,parents=True)
    (out/'stacks').mkdir(exist_ok=True)
    engine=Path('build/w22-tools/bin')/arm/'runner'
    data={}
    for im in json.loads(run.MANIFEST.read_text())['images']:
        if im['split']!='dev' or im['expected']!='decoded': continue
        f=im['file'];name=Path(f).stem
        per=median(r['ns']/r['reps'] for r in scores if r['engine']==arm and r['image']==name)
        data[f]=profile(im,math.ceil(1e9/per),engine,out/'stacks')
    run.write(out/'profile.json',data)
