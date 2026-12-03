"""Compute paired class-balanced estimates and bootstrap independently started texture triplets."""
import json
import math
import random
import sys
from collections import defaultdict
from pathlib import Path
from statistics import fmean, median

sys.path.insert(0, str(Path.cwd() / 'bench'))
from score import quantile

PAIRS = [('w10b','w10'),('w10b','w9'),('w10','w9'),('route','w10'),('w10b','route')]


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
    mixed, texture, latency = map(read, ('mixed','texture','latency'))
    assert (len(mixed),len(texture),len(latency))==(24*9*4,12*6*3,60*6*3)
    assert all(r['ns']>=100000000 for r in mixed+texture)
    corpus = json.loads(Path('bench/manifest.json').read_text())['images']
    workload = {Path(i['file']).stem:i['workload'] for i in corpus if i['expected']=='decoded'}
    report = dict(mixed={}, fresh_texture={}, latency={})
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
        if 'route' not in (num,den):
            groups = logs_by_image(texture,num,den)['dev-texture']
            means = [fmean(groups[s]) for s in sorted(groups)]
            assert len(means)==12 and all(len(xs)==6 for xs in groups.values())
            report['fresh_texture'][key] = dict(**estimate(means,79302),
                                               process_ratios=[math.exp(x) for x in means])
    for r in latency:
        report['latency'].setdefault(r['image'],{}).setdefault(r['engine'],[]).append(r['ns']/1000)
    for engines in report['latency'].values():
        for engine,us in engines.items():
            assert len(us)==60
            engines[engine]=dict(median_us=median(us),p95_us=quantile(us,.95))
    return report


if __name__ == '__main__':
    print(json.dumps(summarize(Path(sys.argv[1])),indent=2,sort_keys=True))
