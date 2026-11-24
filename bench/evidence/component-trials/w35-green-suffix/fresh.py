import contextlib, json, math, os, random, sys, time
from pathlib import Path
from statistics import fmean

sys.path.insert(0, str(Path("bench").resolve()))
import run

root = Path.cwd()
out = root / "build/probes/w35-green-suffix"
images = [x for x in json.loads(run.MANIFEST.read_text())[
    "images"] if x["split"] == "dev" and x["expected"] == "decoded"]
bins = {
    "control": out / "control-runner",
    "candidate": out / "candidate-runner",
}
bins["control"].symlink_to(root / "build/probes/w32-two-token/control-runner")
bins["candidate"].symlink_to(root / "tools/bench-build/runner")
core = 7
os.sched_setaffinity(0, {core})
assert len(images) == 9 and os.sched_getaffinity(0) == {core}
seed = 20261135
rng = random.Random(seed)
per_class = {}
mixed = []
session_logs = []
with (out / "fresh.jsonl").open("x") as log:
    for session in range(6):
        ratios = {}
        for image in rng.sample(images, len(images)):
            name = image["file"]
            times = {engine: [] for engine in bins}
            launch = list(bins)
            rng.shuffle(launch)
            with contextlib.ExitStack() as pool:
                workers = {}
                for engine in launch:
                    run.RUNNER = bins[engine]
                    workers[engine] = run.Worker(pool, "head", name)
                    workers[engine].measured()
                for round_id in range(4):
                    order = list(bins)
                    rng.shuffle(order)
                    for position, engine in enumerate(order):
                        start = time.time_ns()
                        row = dict(session=session, file=name, round=round_id, order=position,
                                   engine=engine, start_ns=start,
                                   **workers[engine].measured(), end_ns=time.time_ns())
                        times[engine].append(row["ns"] / row["reps"])
                        log.write(json.dumps(row) + "\n")
                for worker in workers.values():
                    worker.p.stdin.close()
                    assert worker.p.wait() == 0
            ratios[name] = math.exp(fmean(math.log(a / b) for a, b in
                                           zip(times["candidate"], times["control"], strict=True)))
        grouped = {}
        for image in images:
            grouped.setdefault(image["workload"], []).append(image["file"])
        session_logs.append({workload: fmean(math.log(ratios[name]) for name in names)
                             for workload, names in grouped.items()})
        mixed.append(fmean(session_logs[-1].values()))
        log.flush()
        print(f"session {session + 1}/6 mixed={math.exp(mixed[-1]):.6f}", flush=True)

def estimate(values, salt):
    randomizer = random.Random(seed + salt)
    draws = sorted(math.exp(fmean(randomizer.choices(values, k=len(values))))
                   for _ in range(10000))
    return dict(ratio=math.exp(fmean(values)), lower_05=draws[499], upper_95=draws[9499],
                sessions=[math.exp(value) for value in values])

for index, workload in enumerate(session_logs[0]):
    per_class[workload] = estimate([session[workload] for session in session_logs], index)
result = dict(classes=per_class, equal_class_mixed=estimate(mixed, len(per_class)), sessions=6,
              rounds_per_image=4, seed=seed)
run.write(out / "fresh-score.json", result)
run.write(out / "fresh-meta.json", dict(start_ns=0, end_ns=time.time_ns(), core=core,
          affinity=list(os.sched_getaffinity(0)), sessions=6, rounds_per_image=4, seed=seed,
          runners={key: run.sha(path) for key, path in bins.items()}))
print(json.dumps(result, sort_keys=True), flush=True)
