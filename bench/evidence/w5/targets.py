"""Compare individual decode latency with the same warmed public runners as the batch trial."""
import contextlib
import os
import random
import sys
from pathlib import Path
from statistics import median

sys.path.insert(0, str(Path.cwd() / "bench"))
import run
from score import quantile


def main():
    control, candidate, output = map(Path, sys.argv[1:])
    os.sched_setaffinity(0, {7})
    seed = run.SEED
    rng = random.Random(seed)
    images = ["dev-icon", "dev-narrow", "dev-texture"]
    initial = {name: rng.randrange(2) for name in images}
    rows = []
    with contextlib.ExitStack() as stack:
        workers = {}
        for label, runner in [("w4", control), ("w5", candidate)]:
            run.RUNNER = runner
            for name in images:
                w = run.Worker(stack, "head", f"bench/corpus/{name}.webp")
                w.measured()
                workers[label, name] = w
        for rnd in range(63):
            rng.shuffle(images)
            for name in images:
                labels = ["w4", "w5"]
                if (rnd + initial[name]) % 2:
                    labels.reverse()
                for order, label in enumerate(labels):
                    rows.append(dict(round=rnd, image=name, engine=label, order=order,
                                     **workers[label, name].batch(1)))
        for w in workers.values():
            w.p.stdin.close()
            if w.p.wait():
                raise RuntimeError(f"measurement failed: {w.p.args}")
    metrics = {}
    for name in images:
        metrics[name] = {}
        for label in ["w4", "w5"]:
            ns = [r["ns"] for r in rows if r["engine"] == label and r["image"] == name]
            metrics[name][label] = dict(median_us=median(ns)/1000, p95_us=quantile(ns, .95)/1000)
    run.write(output, dict(core=7, seed=seed, rounds=63,
                           hashes=dict(w4=run.sha(control), w5=run.sha(candidate)),
                           metrics=metrics, samples=rows))


if __name__ == "__main__":
    main()
