"""Project the P57 setup reductions onto a new public W21 development run."""
from collections import defaultdict
import json
import math
from pathlib import Path
from statistics import fmean
import sys

quick = Path(sys.argv[1])
trial = Path(sys.argv[2])
score = json.loads((quick/'score.json').read_text())
old = json.loads((trial/'control-score.json').read_text())
fresh = json.loads((trial/'fresh-score.json').read_text())
manifest = json.loads(Path('bench/manifest.json').read_text())['images']
rows = {}
classes = defaultdict(lambda: defaultdict(list))
for image in manifest:
    file = image['file']
    if file not in score['images']: continue
    assert image['split']=='dev' and image['expected']=='decoded'
    name = Path(file).stem.removeprefix('dev-')
    ratio = fresh[name]['both/control']['ratio']
    old_us = old['images'][file]['head']['batch_median_us']
    now_us = score['images'][file]['head']['batch_median_us']
    saved_us = old_us*(1-ratio)
    fixed_us = 1-saved_us/now_us
    native = score['images'][file]['head_over_libwebp']
    factors = dict(fixed_ratio_vs_w21=ratio, fixed_saving_vs_w21=fixed_us,
                   fixed_ratio_vs_native=ratio*native, fixed_saving_vs_native=fixed_us*native)
    assert min(factors.values())>0
    for k,v in factors.items(): classes[k][image['workload']].append(math.log(v))
    rows[name] = dict(w20_us=old_us, w21_us=now_us, w20_observed_saved_us=saved_us, **factors)
assert len(rows)==9 and all(len(c)==8 for c in classes.values())
mixed = {k:math.exp(fmean(fmean(v) for v in c.values())) for k,c in classes.items()}
print(json.dumps(dict(images=rows,mixed=mixed,assumptions=[
    'The fixed-ratio projection transfers the six-group per-image ratios from W20.',
    'The fixed-saving projection transfers absolute microseconds from the same W20 ratios and W20 medians.',
    'Both include code-layout and launch effects and need checking on an actual W21-based runner.']),indent=2))
