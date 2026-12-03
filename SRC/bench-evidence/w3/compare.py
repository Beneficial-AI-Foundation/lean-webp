"""Compare two already-built public runners on the five previously slower inputs.
Run from the repository root with arguments W2_RUNNER W3_RUNNER OUTPUT_DIR.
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

IMAGES = ["dev-noise", "dev-texture", "dev-narrow", "dev-photo", "dev-sprite"]
ROUNDS = 24
SEED = 20261124
CORE = 7


def main():
    runners = dict(zip(("w2", "w3"), map(Path, sys.argv[1:3]), strict=True))
    folder = Path(sys.argv[3])
    folder.mkdir(parents=True, exist_ok=False)
    os.sched_setaffinity(0, {CORE})
    meta = {"core": CORE, "rounds": ROUNDS, "seed": SEED,
            "runner_sha256": {k: hashlib.sha256(p.read_bytes()).hexdigest() for k, p in runners.items()},
            "start_utc": datetime.datetime.now(datetime.timezone.utc).isoformat()}
    rng = random.Random(SEED)
    initial = {i: rng.randrange(2) for i in IMAGES}
    samples = {i: [] for i in IMAGES}
    with contextlib.ExitStack() as stack, (folder / "paired.jsonl").open("w") as log:
        workers = {}
        for engine, binary in runners.items():
            run.RUNNER = binary
            for image in IMAGES:
                w = run.Worker(stack, "head", f"bench/corpus/{image}.webp")
                w.measured()  # Warm and discard the calibration batch.
                workers[engine, image] = w
        for r in range(ROUNDS):
            images = IMAGES.copy()
            rng.shuffle(images)
            for image in images:
                engines = list(runners)
                if (initial[image] + r) % 2:
                    engines.reverse()
                elapsed = {}
                for position, engine in enumerate(engines):
                    row = workers[engine, image].measured()
                    elapsed[engine] = row["ns"] / row["reps"]
                    log.write(json.dumps(dict(round=r, image=image, engine=engine,
                                              order=position, load1=os.getloadavg()[0], **row)) + "\n")
                samples[image].append(math.log(elapsed["w3"] / elapsed["w2"]))
            log.flush()
        for w in workers.values():
            w.p.stdin.close()
            if w.p.wait():
                raise RuntimeError(f"measurement failed: {w.p.args}")
    meta["finish_utc"] = datetime.datetime.now(datetime.timezone.utc).isoformat()
    report = {}
    for image, logs in samples.items():
        rng = random.Random(SEED)
        draws = [math.exp(fmean(rng.choices(logs, k=ROUNDS))) for _ in range(10000)]
        report[image] = dict(ratio=math.exp(fmean(logs)), lower_05=quantile(draws, .05),
                             upper_95=quantile(draws, .95))
    run.write(folder / "run.json", meta)
    run.write(folder / "ratios.json", report)


if __name__ == "__main__":
    main()
