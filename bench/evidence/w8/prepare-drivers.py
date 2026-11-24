"""Recreate the supplemental W8 timing scripts from the recorded W4 and W5 protocols."""
from pathlib import Path


def main():
    compare = Path("bench/evidence/w4/compare.py").read_text()
    compare = compare.replace("W4_RUNNER", "W8_RUNNER").replace("W3_RUNNER", "W7_RUNNER")
    compare = compare.replace('"w4"', '"w8"').replace('"w3"', '"w7"')
    targets = Path("bench/evidence/w5/targets.py").read_text()
    targets = targets.replace("w5", "w8").replace("w4", "w7")
    targets = targets.replace('"dev-icon", "dev-narrow", "dev-texture"',
                              '"dev-large", "dev-photo", "dev-tiled", "dev-noise"')
    repeat = compare.replace("SEED = 20261124", "SEED = 20261128").replace("ROUNDS = 24", "ROUNDS = 16")
    repeat = repeat.replace("    folder = Path", "    runners = dict(reversed(runners.items()))\n    folder = Path")
    out = Path("build")
    out.mkdir(exist_ok=True)
    for name, script in [("compare", compare), ("targets", targets), ("recheck", repeat)]:
        (out / f"w8-{name}.py").write_text(script)


if __name__ == "__main__":
    main()
