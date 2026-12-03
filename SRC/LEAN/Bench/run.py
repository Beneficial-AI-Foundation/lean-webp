#!/usr/bin/env python3
"""Build, validate and benchmark the frozen, release and pinned native decoders on Linux."""
import argparse
import contextlib
import datetime
import hashlib
import json
import math
import os
import platform
import random
import shlex
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "Bench"))
from profile import profile
from score import ENGINES, analyze

RUNNER = Path("tools/bench-build/runner")
MANIFEST = Path("Bench/manifest.json")
TARGET_NS = 125_000_000
MIN_NS = 100_000_000
SEED = 20261124


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def output(*cmd):
    return subprocess.check_output(cmd, text=True).strip()


def write(path, value):
    path.write_text(json.dumps(value, indent=2, sort_keys=True) + "\n")


def validate(corpus, folder):
    ref = Path("tools/libwebp-1.3.2-src/examples/dwebp")
    cli = Path(".lake/build/bin/webp-verify")
    trace = json.loads(Path("Bench/coverage.json").read_text())
    checked = {}
    for img in corpus:
        name = img["file"]
        if sha(name) != img["sha256"]:
            raise ValueError(f"input SHA mismatch: {name}")
        if img["expected"] != "decoded":
            result = subprocess.run([cli, "decode", name], capture_output=True, text=True)
            expected_exit = 3 if img["expected"] in ("notWebP", "notLossless") else 2
            if result.returncode != expected_exit or f' {img["expected"]}:' not in result.stdout:
                raise ValueError(f"unexpected decision: {name}: {result}")
            checked[name] = {"exit": result.returncode, "decision": result.stdout.strip()}
            continue
        if trace[name]["sha256"] != img["sha256"]:
            raise ValueError("coverage/input hash mismatch")
        with tempfile.TemporaryDirectory() as tmp:
            expected = Path(tmp) / "reference.pam"
            subprocess.run([ref, "-quiet", "-pam", name, "-o", expected], check=True)
            pam = expected.read_bytes()
        head, pixels = pam.split(b"ENDHDR\n", 1)
        w, h = img["width"], img["height"]
        if len(pixels) != 4*w*h or f"WIDTH {w}\nHEIGHT {h}\n".encode() not in head:
            raise ValueError(f"dimensions mismatch: {name}")
        if img["workload"] == "sprite" and pixels[:4] != bytes([17, 83, 201, 91]):
            raise ValueError(f"RGBA sentinel mismatch: {name}")
        for engine in ENGINES:
            if subprocess.check_output([RUNNER, engine, "pixels", name]) != pam:
                raise ValueError(f"{engine} pixel mismatch: {name}")
        checked[name] = {"dimensions": [w, h], "pam_sha256": hashlib.sha256(pam).hexdigest()}
    write(folder / "validation.json", checked)


class Worker:
    def __init__(self, stack, engine, path):
        self.p = stack.enter_context(subprocess.Popen(
            [RUNNER, engine, "time", path], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True))
        stack.callback(self.p.stdin.close)
        self.reps = 1
        self.batch(1)

    def batch(self, reps):
        self.p.stdin.write(f"{reps}\n")
        self.p.stdin.flush()
        response = self.p.stdout.readline()
        if not response:
            raise RuntimeError(f"worker stopped: {self.p.args}")
        ns, sink, peak = map(int, response.split())
        return dict(ns=ns, reps=reps, sink=sink, peak_rss_kib=peak)

    def measured(self):
        while True:
            row = self.batch(self.reps)
            if row["ns"] >= MIN_NS:
                return row
            self.reps = max(self.reps + 1, math.ceil(self.reps * TARGET_NS / max(row["ns"], 1)))


def measure(images, rounds, folder):
    rng = random.Random(SEED)
    raw, latency = [], {}
    with contextlib.ExitStack() as stack, (folder / "paired.jsonl").open("w") as log:
        workers = {(img["file"], e): Worker(stack, e, img["file"]) for img in images for e in ENGINES}
        for worker in workers.values():
            worker.measured()  # warm, calibrate and discard
        for r in range(rounds):
            order = images.copy()
            rng.shuffle(order)
            for img in order:
                path = img["file"]
                # Random initial permutation per image, rotating by round.
                engines = list(ENGINES)
                random.Random(f"{SEED}:{path}").shuffle(engines)
                for pos in range(3):
                    e = engines[(pos + r) % 3]
                    row = dict(round=r, file=path, order=pos, engine=e, load1=os.getloadavg()[0],
                               **workers[path, e].measured())
                    raw.append(row)
                    log.write(json.dumps(row) + "\n")
            log.flush()
            print(f"paired round {r+1}/{rounds}", flush=True)
        # Separate single-decode latency observations, excluded from the paired score.
        for img in images:
            path = img["file"]
            latency[path] = {e: [workers[path, e].batch(1)["ns"] for _ in range(31)]
                             for e in ENGINES}
        for worker in workers.values():
            worker.p.stdin.close()
            if worker.p.wait():
                raise RuntimeError(f"worker exited with an error: {worker.p.args}")
    write(folder / "single_ns.json", latency)
    return analyze(images, raw, latency, SEED)


def main():
    os.chdir(ROOT)
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("mode", choices=["quick", "qualification"])
    ap.add_argument("--out", type=Path)
    ap.add_argument("--core", type=int)
    args = ap.parse_args()
    stamp = datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    folder = args.out or Path(f"build/bench/{args.mode}-{stamp}")
    folder.mkdir(exist_ok=False, parents=True)
    commands = []
    def run(cmd, log):
        commands.append(shlex.join(cmd))
        with (folder / log).open("w") as f:
            subprocess.run(cmd, stdout=f, stderr=subprocess.STDOUT, check=True)
    head = output("git", "rev-parse", "HEAD")
    dirty = output("git", "status", "--porcelain", "--untracked-files=normal")
    if args.mode == "qualification" and dirty:
        raise RuntimeError(f"qualification requires a clean checkout: {dirty}")
    run(["./scripts/fetch-reference-tools.sh"], "conformance-build.log")
    run(["Bench/build.sh"], "build.log")
    run(["./scripts/check.sh"], "proofs.log")
    if args.mode == "qualification":
        run(["python3", "-I", "scripts/check-conformance.py", "--count", "1000",
             "--size", "96", "--seed", "1"], "conformance.log")
    core = args.core if args.core is not None else max(os.sched_getaffinity(0))
    os.sched_setaffinity(0, {core})
    corpus = json.loads(MANIFEST.read_text())["images"]
    images = [img for img in corpus if img["expected"] == "decoded" and
              (img["split"] == "dev" or args.mode == "qualification")]
    rounds = 6 if args.mode == "quick" else 20
    policy = Path(f"/sys/devices/system/cpu/cpu{core}/cpufreq/scaling_governor")
    source_trace = Path(".lake/build/ir/CODE/LeanWebP/Decoder/Decode.c.o.export.trace")
    meta = dict(head=head, dirty=dirty, frozen="8c58edf5ee716d93cd3b06d6256b97807c8514ae",
                mode=args.mode, rounds=rounds, seed=SEED, command=shlex.join(["python3", "-I", *sys.argv]),
                commands=commands, manifest_sha256=sha(MANIFEST), coverage_sha256=sha("Bench/coverage.json"),
                started_utc=stamp, uname=platform.uname()._asdict(), cpu=output("lscpu"),
                machine_id_sha256=sha("/etc/machine-id"),
                cpuinfo=Path("/proc/cpuinfo").read_text().split("\n\n")[0],
                core=core, affinity=sorted(os.sched_getaffinity(0)), initial_load=os.getloadavg(),
                governor=policy.read_text().strip() if policy.exists() else "unavailable in guest",
                lean=output("lean", "--version"), target=output("gcc", "-dumpmachine"),
                lean_compiler=output("lake", "env", "leanc", "--version"),
                lean_compile=json.loads(source_trace.read_text())["log"][0]["message"],
                gcc=output("gcc", "--version").splitlines()[0], libwebp_flags="-O3 -DNDEBUG -march=native -DWEBP_USE_THREAD",
                isa=Path("tools/bench-build/isa.txt").read_text().splitlines(),
                libwebp_commit=output("git", "-C", "tools/libwebp-v1.6.0", "rev-parse", "HEAD"),
                libwebp_version="1.6.0 (runtime assertion)", conformance_version="1.3.2",
                git_branch=output("git", "branch", "--show-current"),
                runner_sha256=sha(RUNNER), libwebp_archive_sha256=sha("tools/bench-build/libwebpdecoder.a"),
                linked=output("ldd", str(RUNNER)), min_batch_ns=MIN_NS, bootstrap_draws=10000)
    write(folder / "run.json", meta)
    shutil.copyfile(MANIFEST, folder / "manifest.json")
    shutil.copyfile("Bench/coverage.json", folder / "coverage.json")
    validate(corpus, folder)
    result = measure(images, rounds, folder)
    native = result["score"]["libwebp"]
    result["session_pass"] = (args.mode == "qualification" and native["aggregate"] <= 1
                              and native["upper_95"] <= 1 and max(native["classes"].values()) <= 1)
    write(folder / "score.json", result)
    if args.mode == "quick":
        profiles = {}
        stacks = folder / "stacks"
        stacks.mkdir()
        for img in images:
            us = result["images"][img["file"]]["head"]["batch_median_us"]
            profiles[img["file"]] = profile(img, math.ceil(1_000_000 / us), RUNNER, stacks)
        write(folder / "profile.json", profiles)
    meta.update(finished_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),
                final_load=os.getloadavg())
    write(folder / "run.json", meta)
    print(f"{folder}: {json.dumps(result['score'])}")
    if args.mode == "qualification" and not result["session_pass"]:
        sys.exit("Qualification performance gate missed; measurements saved.")


if __name__ == "__main__":
    main()
