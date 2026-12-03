"""Sample warmed public decode batches and count allocation calls in a separate link."""
import collections
import ctypes.util
import os
import re
import signal
import subprocess
import tempfile
from pathlib import Path


def perf_env():
    env = os.environ.copy()
    if subprocess.run(["perf", "--version"], env=env, capture_output=True).returncode:
        lib = ctypes.util.find_library("tinfo")
        if not lib:
            raise RuntimeError("perf failed to start and libtinfo is unavailable")
        env["LD_PRELOAD"] = lib
    return env


def stage(frames):
    for symbol in frames:
        if any(x in symbol for x in ("countFrom", "countsOf", "countOf")):
            return "prefix histogram"
        if any(x in symbol for x in ("symbolsFrom", "orderFrom", "symbolsOfLength")):
            return "prefix ordering"
        if "PrefixCode_step" in symbol or "decodeSymbol" in symbol:
            return "symbol lookup"
        if "CodeLengths" in symbol or "PrefixCode_build" in symbol or "readGroup" in symbol:
            return "other prefix setup"
        if "BitReader" in symbol:
            # A caller distinguishes pixel symbols from header/length reads.
            continue
        if "Transforms" in symbol:
            return "inverse transforms"
        if "ColorCache" in symbol or "hashKey" in symbol:
            return "color cache"
        if "copyRun" in symbol or "insertRun" in symbol:
            return "copy and cache insert"
        if "decodePixels" in symbol:
            return "other pixel loop"
    return "other"


def profile(image, reps, runner, folder):
    path = image["file"]
    calls, size = map(int, subprocess.check_output(
        [runner.parent / "alloc-runner", "head", "time", path], input=b"").split())
    env = perf_env()
    with tempfile.TemporaryDirectory() as tmp, subprocess.Popen(
            [runner, "head", "time", path], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True) as worker:
        def batch(n):
            worker.stdin.write(f"{n}\n")
            worker.stdin.flush()
            return worker.stdout.readline()
        if not batch(1):
            raise RuntimeError("profile warmup failed")
        # Enable explicitly after attach, then acknowledge before sending the batch.
        ctl_r, ctl_w = os.pipe()
        ack_r, ack_w = os.pipe()
        data = Path(tmp) / "perf.data"
        cmd = ["perf", "record", "-q", "-D", "-1", f"--control=fd:{ctl_r},{ack_w}",
               "-e", "cpu-clock:u", "-F", "997", "--call-graph", "fp", "-o", data,
               "-p", str(worker.pid)]
        with subprocess.Popen(cmd, env=env, pass_fds=(ctl_r, ack_w)) as perf:
            os.close(ctl_r)
            os.close(ack_w)
            with os.fdopen(ctl_w, "wb", buffering=0) as ctl, os.fdopen(ack_r, "rb", buffering=0) as ack:
                ctl.write(b"enable\n")
                if b"ack" not in ack.readline():
                    raise RuntimeError("perf attach failed")
                timing = batch(reps)
                ctl.write(b"disable\n")
                if b"ack" not in ack.readline() or not timing:
                    raise RuntimeError("profile batch failed")
                perf.send_signal(signal.SIGINT)
                if perf.wait() not in (0, -signal.SIGINT):
                    raise RuntimeError("perf record failed")
        worker.stdin.close()
        if worker.wait():
            raise RuntimeError("profile worker failed")
        output = subprocess.check_output(["perf", "script", "-i", data, "-F", "ip,sym,dso"],
                                         env=env, text=True, stderr=subprocess.DEVNULL)
    stacks = collections.Counter()
    for block in re.split(r"\n\s*\n", output.strip()):
        frames = []
        for line in block.splitlines():
            m = re.match(r"\s*[0-9a-f]+ (.+) \(.+\)$", line)
            if m:
                frames.append(m[1].removeprefix("lp_lean_x2dwebp_LeanWebP_"))
        if frames:
            stacks[tuple(frames)] += 1
    if not stacks:
        raise RuntimeError("no profile samples")
    stages, leaves = collections.Counter(), collections.Counter()
    for frames, n in stacks.items():
        stages[stage(frames)] += n
        leaves[frames[0]] += n
    # Folded stack counts retain enough evidence to recompute any attribution.
    (folder / (Path(path).stem + ".folded")).write_text("".join(
        f"{';'.join(reversed(stack))} {n}\n" for stack, n in stacks.most_common()))
    return dict(reps=reps, batch_ns=int(timing.split()[0]), samples=sum(stacks.values()),
                stages=dict(stages.most_common()), top_self=dict(leaves.most_common(15)),
                allocation_calls=calls, requested_bytes=size)
