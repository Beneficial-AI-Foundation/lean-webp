"""Paired round estimator. All logarithms use per-decode batch times."""
import math
import random
from collections import defaultdict
from statistics import fmean, median

ENGINES = ("frozen", "head", "libwebp")


def quantile(values, q):
    ordered = sorted(values)
    return ordered[math.ceil(q * len(ordered)) - 1]


def analyze(images, raw, latency, seed):
    rounds = sorted({r["round"] for r in raw})
    by_key = {(r["file"], r["engine"], r["round"]): r for r in raw}
    if len(raw) != len(by_key) or len(raw) != len(images) * len(rounds) * 3:
        raise ValueError("incomplete pairing")
    metrics = {}
    for image in images:
        path = image["file"]
        metrics[path] = {}
        for engine in ENGINES:
            samples = [by_key[path, engine, r] for r in rounds]
            elapsed = [s["ns"] / s["reps"] for s in samples]
            individual = latency[path][engine]
            metrics[path][engine] = dict(
                median_us=median(individual) / 1000, p95_us=quantile(individual, .95) / 1000,
                batch_median_us=median(elapsed) / 1000,
                mpixels_s=image["width"] * image["height"] * 1000 / median(elapsed),
                peak_rss_kib=max(s["peak_rss_kib"] for s in samples))
    scores = {}
    for base in ("libwebp", "frozen"):
        classes = defaultdict(list)
        slower = {}
        for image in images:
            path = image["file"]
            ratios = []
            for r in rounds:
                h, b = (by_key[path, engine, r] for engine in ("head", base))
                ratios.append(math.log((h["ns"] / h["reps"]) / (b["ns"] / b["reps"])))
            classes[image["workload"]].append(ratios)
            ratio = math.exp(fmean(ratios))
            metrics[path]["head_over_" + base] = ratio
            if ratio > 1:
                slower[path] = ratio
        class_logs = {c: list(map(fmean, zip(*rows))) for c, rows in classes.items()}
        round_logs = list(map(fmean, zip(*class_logs.values())))
        rng = random.Random(seed)
        bootstrap = [math.exp(fmean(rng.choices(round_logs, k=len(rounds)))) for _ in range(10000)]
        scores[base] = dict(aggregate=math.exp(fmean(round_logs)),
                            lower_05=quantile(bootstrap, .05), upper_95=quantile(bootstrap, .95),
                            classes={k: math.exp(fmean(v)) for k, v in class_logs.items()},
                            slower_images=dict(sorted(slower.items(), key=lambda row: -row[1])))
    return {"score": scores, "images": metrics}
