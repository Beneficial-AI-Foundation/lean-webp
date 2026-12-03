"""Compare two already-built public runners on the texture, narrow and unpacked palette development inputs.
Run from the repository root with arguments W8_RUNNER W9_RUNNER OUTPUT_DIR.
"""
import contextlib
import datetime
import hashlib
import json
import math
import os
import random
import sys
from pathlib import Path
from statistics import fmean

sys.path.insert(0, str(Path.cwd() / "bench"))
import run
from score import quantile

ROUNDS = 24
SEED = 35129
CORE = 7


def main():
    runners = dict(zip(("w8", "w9"), map(Path, sys.argv[1:3]), strict=True))
    folder = Path(sys.argv[3])
    folder.mkdir(parents=True, exist_ok=False)
    os.sched_setaffinity(0, {CORE})
    meta = {"core": CORE, "rounds": ROUNDS, "seed": SEED,
            "runner_sha256": {k: hashlib.sha256(p.read_bytes()).hexdigest() for k, p in runners.items()},
            "start_utc": datetime.datetime.now(datetime.timezone.utc).isoformat()}
    rng = random.Random(SEED)
    images = [i for i in json.loads(run.MANIFEST.read_text())["images"]
              if Path(i["file"]).stem in {"dev-texture","dev-narrow","dev-palette"}]
    names = [Path(i["file"]).stem for i in images]
    initial = {i: rng.randrange(2) for i in names}
    samples = {i: [] for i in names}
    with contextlib.ExitStack() as stack, (folder / "paired.jsonl").open("w") as log:
        workers = {}
        for engine, binary in runners.items():
            run.RUNNER = binary
            for image in names:
                w = run.Worker(stack, "head", f"bench/corpus/{image}.webp")
                w.measured()  # Warm and discard the calibration batch.
                workers[engine, image] = w
        for r in range(ROUNDS):
            order = names.copy()
            rng.shuffle(order)
            for image in order:
                engines = list(runners)
                if (initial[image] + r) % 2:
                    engines.reverse()
                elapsed = {}
                for position, engine in enumerate(engines):
                    row = workers[engine, image].measured()
                    elapsed[engine] = row["ns"] / row["reps"]
                    log.write(json.dumps(dict(round=r, image=image, engine=engine,
                                              order=position, load1=os.getloadavg()[0], **row)) + "\n")
                samples[image].append(math.log(elapsed["w9"] / elapsed["w8"]))
            log.flush()
        for w in workers.values():
            w.p.stdin.close()
            if w.p.wait():
                raise RuntimeError(f"measurement failed: {w.p.args}")
    meta["finish_utc"] = datetime.datetime.now(datetime.timezone.utc).isoformat()
    def interval(logs):
        rng = random.Random(SEED)
        draws = [math.exp(fmean(rng.choices(logs, k=ROUNDS))) for _ in range(10000)]
        return dict(ratio=math.exp(fmean(logs)), lower_05=quantile(draws, .05),
                    upper_95=quantile(draws, .95))

    by_class = {}
    for cls in sorted({i["workload"] for i in images}):
        members = [samples[Path(i["file"]).stem] for i in images if i["workload"] == cls]
        by_class[cls] = list(map(fmean, zip(*members)))
    mixed = list(map(fmean, zip(*by_class.values())))
    report = dict(images={i: interval(logs) for i, logs in samples.items()},
                  classes={c: interval(logs) for c, logs in by_class.items()},
                  aggregate=interval(mixed))
    run.write(folder / "run.json", meta)
    run.write(folder / "ratios.json", report)


if __name__ == "__main__":
    main()
