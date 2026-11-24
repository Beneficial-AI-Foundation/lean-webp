"""Project the two independently measured increments onto W20, holding bypass inputs at parity."""
import json
import math
from collections import defaultdict
from pathlib import Path
from statistics import fmean
import sys
quick=Path(sys.argv[1])
p=Path('build/probes')
slots=json.loads((p/'run-cache-port/evidence/fresh-score.json').read_text())
green=json.loads((p/'green-stream-port/evidence/fresh-score.json').read_text())
events=json.loads((p/'run-cache-port/evidence/candidate-events.json').read_text())
manifest=json.loads(Path('bench/manifest.json').read_text())['images']
scores=json.loads((quick/'score.json').read_text())
ratios=defaultdict(list)
native=defaultdict(list)
images={}
for row in manifest:
    file=row['file']
    if file not in scores['images']:continue
    n=Path(file).stem.removeprefix('dev-')
    a=slots[n]['candidate/control']['ratio'] if events[file]['pixels'] else 1
    b=green[n]['shared/control']['ratio'] if n=='texture' else 1
    m=a*b
    c=row['workload']
    observed=scores['images'][file]['head_over_libwebp']
    ratios[c].append(math.log(m))
    native[c].append(math.log(m*observed))
    images[n]=dict(slot_factor=a,green_factor=b,combined_factor=m,w20_over_native=observed,projected_over_native=m*observed)
def avg(classes):
    return math.exp(fmean(fmean(x) for x in classes.values()))
print(json.dumps(dict(images=images,projected_ratio_vs_control=avg(ratios),projected_ratio_vs_native=avg(native)),indent=2))
