"""Recreate the supplemental W9 timing scripts from the recorded W4 and W5 protocols."""
from pathlib import Path


def main():
    compare = Path("bench/evidence/w4/compare.py").read_text()
    compare = compare.replace("W4_RUNNER", "W9_RUNNER").replace("W3_RUNNER", "W8_RUNNER")
    compare = compare.replace('"w4"', '"w9"').replace('"w3"', '"w8"')
    targets = Path("bench/evidence/w5/targets.py").read_text()
    targets = targets.replace("w5", "w9").replace("w4", "w8")
    targets = targets.replace('"dev-icon", "dev-narrow", "dev-texture"',
                              '"dev-tiled", "dev-palette", "dev-texture", "dev-large"')
    repeat = compare.replace("SEED = 20261124", "SEED = 20261129").replace("ROUNDS = 24", "ROUNDS = 16")
    repeat = repeat.replace("    folder = Path", "    runners = dict(reversed(runners.items()))\n    folder = Path")
    out = Path("build")
    out.mkdir(exist_ok=True)
    for name, script in [("compare", compare), ("targets", targets), ("recheck", repeat)]:
        (out / f"w9-{name}.py").write_text(script)


if __name__ == "__main__":
    main()
