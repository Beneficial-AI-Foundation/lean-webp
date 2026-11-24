import hashlib, json, re, subprocess, sys
from pathlib import Path

root = Path.cwd()
diag = root / "build/probes/w36-path-counts/runner"
control = root / "tools/bench-build/runner"
pattern = re.compile(r"W34_COUNTS hit=(\d+) miss_alpha=(\d+) miss_blue=(\d+) miss_red=(\d+) miss_green=(\d+) span_end=(\d+) refill_checks=(\d+) refill_success=(\d+) refill_fallback=(\d+)")
keys = ["hit", "miss_alpha", "miss_blue", "miss_red", "miss_green", "span_end", "refill_checks", "refill_success", "refill_fallback"]
images = [("bench/corpus/dev-large.webp", 180),
          ("bench/corpus/dev-photo.webp", 750),
          ("bench/corpus/dev-tiled.webp", 125)]
rows = {}
for image, reps in images:
    run = lambda exe: subprocess.run([str(exe), "head", "time", image], cwd=root,
             input=f"{reps}\n", text=True, capture_output=True, check=True)
    a, b = run(diag), run(control)
    checksum_a, checksum_b = int(a.stdout.split()[1]), int(b.stdout.split()[1])
    assert checksum_a == checksum_b, (image, checksum_a, checksum_b)
    match = pattern.search(a.stderr)
    assert match, a.stderr
    counts = dict(zip(keys, map(int, match.groups())))
    rows[image] = {"repetitions": reps, "decodes_including_warmup": reps + 1,
                   "counts": counts,
                   "per_decode": {k: round(v / (reps + 1), 2) for k, v in counts.items()},
                   "output_sum_matches_w24": True}
metadata = {"source_head": subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=root, text=True).strip(),
            "source_sha256": hashlib.sha256((root / "LeanWebP/Decoder/Fast/PreparedKernel.lean").read_bytes()).hexdigest(),
            "manifest_sha256": hashlib.sha256((root / "bench/manifest.json").read_bytes()).hexdigest(),
            "diagnostic_runner_sha256": hashlib.sha256(diag.read_bytes()).hexdigest(),
            "images": rows}
out = root / "build/probes/w36-path-counts/counts.json"
out.write_text(json.dumps(metadata, indent=2) + "\n")
print(json.dumps(metadata, indent=2))
