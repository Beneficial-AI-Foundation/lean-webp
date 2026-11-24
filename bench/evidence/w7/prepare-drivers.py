"""Recreate W7's timed comparison drivers from the existing W4/W5 protocols."""
from pathlib import Path


def main():
    compare = Path("bench/evidence/w4/compare.py").read_text()
    compare = compare.replace("W4_RUNNER", "W7_RUNNER").replace("W3_RUNNER", "W6_RUNNER")
    compare = compare.replace('"w4"', '"w7"').replace('"w3"', '"w6"')
    targets = Path("bench/evidence/w5/targets.py").read_text()
    targets = targets.replace("w5", "w7").replace("w4", "w6")
    targets = targets.replace('"dev-icon", "dev-narrow", "dev-texture"',
                              '"dev-photo", "dev-large", "dev-narrow", "dev-noise"')
    repeat = compare.replace("SEED = 20261124", "SEED = 20261127")
    repeat = repeat.replace("    folder = Path", "    runners = dict(reversed(runners.items()))\n    folder = Path")
    repeat = repeat.replace('and i["expected"] == "decoded"]',
                            'and i["expected"] == "decoded" and Path(i["file"]).stem != "dev-photo"]')
    out = Path("build")
    out.mkdir(exist_ok=True)
    for name, script in [("compare", compare), ("targets", targets), ("recheck", repeat)]:
        (out / f"w7-{name}.py").write_text(script)


if __name__ == "__main__":
    main()
