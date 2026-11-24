"""Compute paired class-balanced estimates and bootstrap independently started process pairs."""
import json
import math
import random
import sys
from collections import defaultdict
from pathlib import Path
from statistics import fmean, median

sys.path.insert(0, str(Path.cwd() / 'bench'))
from score import quantile

PAIRS = [('w21','w20')]


def estimate(logs, seed):
    rng = random.Random(seed)
    ratios = sorted(math.exp(fmean(rng.choices(logs, k=len(logs)))) for _ in range(10000))
    return dict(ratio=math.exp(fmean(logs)), lower05=ratios[499], upper95=ratios[9499])


def logs_by_image(rows, numerator, denominator):
    elapsed = {(r['image'], r['session'], r['round'], r['engine']): r['ns']/r['reps'] for r in rows}
    assert len(elapsed)==len(rows)
    groups = defaultdict(dict)
    for (name, session, rnd, engine), ns in elapsed.items():
        if engine == numerator:
            groups[name].setdefault(session, []).append(math.log(ns/elapsed[name, session, rnd, denominator]))
    return groups


def summarize(folder):
    def read(name):
        return [json.loads(line) for line in (folder/(name+'.jsonl')).read_text().splitlines()]
    mixed, repeat, latency = map(read, ('mixed','repeat','latency'))
    assert (len(mixed),len(repeat),len(latency))==(24*9*2,8*9*4*2,60*9*2)
    assert all(r['ns']>=100000000 for r in mixed+repeat)
    corpus = json.loads(Path('bench/manifest.json').read_text())['images']
    workload = {Path(i['file']).stem:i['workload'] for i in corpus if i['expected']=='decoded'}
    report = dict(mixed={}, fresh_process={}, latency={})
    for num, den in PAIRS:
        key = num+'_over_'+den
        samples = {im:groups[0] for im,groups in logs_by_image(mixed,num,den).items()}
        classes = defaultdict(list)
        for im,xs in samples.items():
            assert len(xs)==24
            classes[workload[im]].append(xs)
        class_logs = {cls:list(map(fmean,zip(*members))) for cls,members in classes.items()}
        report['mixed'][key] = dict(images={im:estimate(xs, 20261124) for im,xs in samples.items()},
            classes={cls:estimate(xs, 20261124) for cls,xs in class_logs.items()},
            aggregate=estimate(list(map(fmean,zip(*class_logs.values()))),20261124))
        repeat_classes = defaultdict(list)
        for image, groups in logs_by_image(repeat,num,den).items():
            means = [fmean(groups[s]) for s in sorted(groups)]
            assert len(means)==8 and all(len(xs)==4 for xs in groups.values())
            repeat_classes[workload[image]].append(means)
            report['fresh_process'][image] = dict(**estimate(means,13921),
                                                  process_ratios=[math.exp(x) for x in means])
        by_class = [list(map(fmean,zip(*images))) for images in repeat_classes.values()]
        report['fresh_mixed'] = estimate(list(map(fmean,zip(*by_class))),13921)
    for r in latency:
        report['latency'].setdefault(r['image'],{}).setdefault(r['engine'],[]).append(r['ns']/1000)
    for engines in report['latency'].values():
        for engine,us in engines.items():
            assert len(us)==60
            engines[engine]=dict(median_us=median(us),p95_us=quantile(us,.95))
    # Resample the paired single calls, preserving order and fixture.
    for fixture in ('dev-palette','dev-texture','dev-large'):
        by_round = {}
        for r in latency:
            if r['image'] == fixture:
                by_round.setdefault(r['round'], {})[r['engine']] = r['ns']
        pairs = [(x['w21'],x['w20']) for x in by_round.values()]
        def ratio(rows):
            left,right = zip(*rows)
            return median(left)/median(right)
        rng = random.Random(5917)
        draws = sorted(ratio(rng.choices(pairs,k=len(pairs))) for _ in range(10000))
        report.setdefault('target_individual_medians',{})[fixture] = dict(
            ratio=ratio(pairs),lower05=draws[499],upper95=draws[9499])
    return report


if __name__ == '__main__':
    print(json.dumps(summarize(Path(sys.argv[1])),indent=2,sort_keys=True))
