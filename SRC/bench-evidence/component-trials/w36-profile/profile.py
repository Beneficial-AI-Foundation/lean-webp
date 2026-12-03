import hashlib, json, math, sys
from pathlib import Path

sys.path.insert(0, str(Path("bench").resolve()))
from profile import profile

out = Path("build/probes/w36-profile")
out.mkdir(parents=True, exist_ok=False)
stacks = out / "stacks"
stacks.mkdir()
runner = Path("tools/bench-build/runner").resolve()
records = {}
for name, reps in (("bench/corpus/dev-large.webp", 180),
                   ("bench/corpus/dev-photo.webp", 750)):
    records[name] = profile({"file": name}, reps, runner, stacks)
(out / "profile.json").write_text(json.dumps(records, indent=2) + "\n")
metadata = {
    "command": "python3 -I bench/evidence/component-trials/w36-profile/profile.py",
    "source_head": "505dd0190b58880ab8df3f57c3d5cd37f3d1b98e",
    "manifest_sha256": hashlib.sha256(Path("bench/manifest.json").read_bytes()).hexdigest(),
    "runner_sha256": hashlib.sha256(runner.read_bytes()).hexdigest(),
    "allocation_runner_sha256": hashlib.sha256(runner.parent.joinpath("alloc-runner").read_bytes()).hexdigest(),
    "inputs": records,
}
(out / "metadata.json").write_text(json.dumps(metadata, indent=2) + "\n")
print(json.dumps(metadata, indent=2))
