import contextlib, datetime, hashlib, json, math, os, random, sys, time
from pathlib import Path
from statistics import fmean, median

sys.path.insert(0, str(Path("bench").resolve()))
import run

root = Path.cwd()
out = root / "build/probes/w35-green-suffix"
out.mkdir(parents=True, exist_ok=True)
images = [x for x in json.loads(run.MANIFEST.read_text())[
    "images"] if x["split"] == "dev" and x["expected"] == "decoded"]
assert len(images) == 9
core = 7
os.sched_setaffinity(0, {core})
assert os.sched_getaffinity(0) == {core}
bins = {
    "control": root / "build/probes/w32-two-token/control-runner",
    "candidate": root / "tools/bench-build/runner",
}
start = time.time_ns()
rng = random.Random(run.SEED)
raw = []
single = {}
with contextlib.ExitStack() as pool, (out / "paired.jsonl").open("x") as log:
    workers = {}
    for img in images:
        for engine in bins:
            run.RUNNER = bins[engine]
            workers[img["file"], engine] = run.Worker(pool, "head", img["file"])
            workers[img["file"], engine].measured()
    for round_id in range(12):
        for img in rng.sample(images, len(images)):
            name = img["file"]
            order = list(bins)
            rng.shuffle(order)
            for position, engine in enumerate(order):
                t = time.time_ns()
                row = dict(round=round_id, file=name, engine=engine, order=position,
                           start_ns=t, **workers[name, engine].measured(), end_ns=time.time_ns())
                raw.append(row)
                log.write(json.dumps(row) + "\n")
        log.flush()
        print(f"round {round_id + 1}/12", flush=True)
    for img in images:
        name = img["file"]
        single[name] = {engine: [workers[name, engine].batch(1)["ns"] for _ in range(31)]
                        for engine in bins}
    for worker in workers.values():
        worker.p.stdin.close()
        assert worker.p.wait() == 0
run.write(out / "single_ns.json", single)
by = {(x["file"], x["engine"], x["round"]): x for x in raw}
classes = {}
for image in images:
    classes.setdefault(image["workload"], []).append(image["file"])
logs = {workload: [] for workload in classes}
per_image = {}
for img in images:
    name = img["file"]
    values = [math.log((by[name, "candidate", r]["ns"] / by[name, "candidate", r]["reps"]) /
                       (by[name, "control", r]["ns"] / by[name, "control", r]["reps"]))
              for r in range(12)]
    per_image[name] = dict(
        ratio=math.exp(fmean(values)), samples=[math.exp(x) for x in values],
        control_median_us=median(single[name]["control"]) / 1000,
        candidate_median_us=median(single[name]["candidate"]) / 1000,
        control_p95_us=sorted(single[name]["control"])[29] / 1000,
        candidate_p95_us=sorted(single[name]["candidate"])[29] / 1000,
        control_peak_rss_kib=max(x["peak_rss_kib"] for x in raw
                                 if x["file"] == name and x["engine"] == "control"),
        candidate_peak_rss_kib=max(x["peak_rss_kib"] for x in raw
                                   if x["file"] == name and x["engine"] == "candidate"))
for workload, names in classes.items():
    logs[workload] = list(map(fmean, zip(*[
        [math.log((by[name, "candidate", r]["ns"] / by[name, "candidate", r]["reps"]) /
                  (by[name, "control", r]["ns"] / by[name, "control", r]["reps"]))
         for r in range(12)] for name in names])))
round_logs = list(map(fmean, zip(*logs.values())))
bootstrap = random.Random(run.SEED)
draws = sorted(math.exp(fmean(bootstrap.choices(round_logs, k=12))) for _ in range(10000))
score = dict(aggregate=math.exp(fmean(round_logs)), lower_05=draws[499], upper_95=draws[9499],
             classes={workload: math.exp(fmean(values)) for workload, values in logs.items()},
             images=per_image, rounds=12, seed=run.SEED)
run.write(out / "score.json", score)
meta = dict(start_ns=start, end_ns=time.time_ns(), core=core,
            affinity=list(os.sched_getaffinity(0)), rounds=12, seed=run.SEED,
            baseline_commit=run.output("git", "rev-parse", "HEAD"),
            dirty=run.output("git", "status", "--porcelain"),
            manifest_sha256=run.sha(run.MANIFEST), coverage_sha256=run.sha("bench/coverage.json"),
            runners={key: run.sha(path) for key, path in bins.items()},
            control_commit="6c0ef8eac2dbeddcb21d8d2cdab17628b8fea3f7",
            host=run.output("uname", "-a"), lean=run.output("lean", "--version"),
            gcc=run.output("gcc", "--version").splitlines()[0],
            libwebp_commit=run.output("git", "-C", "tools/libwebp-v1.6.0", "rev-parse", "HEAD"))
run.write(out / "timing.json", meta)
print(json.dumps({"aggregate": score["aggregate"], "upper95": score["upper_95"],
                  "classes": score["classes"]}, sort_keys=True), flush=True)
