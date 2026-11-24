"""Recreate the supplemental W10 timing scripts from the recorded W4 and W5 protocols."""
from pathlib import Path


def main():
    compare = Path("bench/evidence/w4/compare.py").read_text()
    compare = compare.replace("W4_RUNNER", "W10_RUNNER").replace("W3_RUNNER", "W9_RUNNER")
    compare = compare.replace('"w4"', '"w10"').replace('"w3"', '"w9"')
    targets = Path("bench/evidence/w5/targets.py").read_text()
    targets = targets.replace("w5", "w10").replace("w4", "w9")
    targets = targets.replace('"dev-icon", "dev-narrow", "dev-texture"',
                              '"dev-large", "dev-tiled", "dev-photo", "dev-sprite", "dev-texture"')
    repeat = compare.replace("SEED = 20261124", "SEED = 20261130").replace("ROUNDS = 24", "ROUNDS = 16")
    repeat = repeat.replace("    folder = Path", "    runners = dict(reversed(runners.items()))\n    folder = Path")
    out = Path("build")
    out.mkdir(exist_ok=True)
    for name, script in [("compare", compare), ("targets", targets), ("recheck", repeat)]:
        (out / f"w10-{name}.py").write_text(script)


if __name__ == "__main__":
    main()
