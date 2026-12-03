"""Recreate the three supplemental drivers from the previously recorded W4/W5 protocols."""
from pathlib import Path


def main():
    compare = Path("bench/evidence/w4/compare.py").read_text()
    compare = compare.replace("W4_RUNNER", "W6_RUNNER").replace("W3_RUNNER", "W5_RUNNER")
    compare = compare.replace('"w4"', '"w6"').replace('"w3"', '"w5"')
    targets = Path("bench/evidence/w5/targets.py").read_text()
    targets = targets.replace("w5", "w6").replace("w4", "w5").replace("dev-icon", "dev-large")
    repeat = compare.replace("SEED = 20261124", "SEED = 20261125")
    repeat = repeat.replace("    folder = Path", "    runners = dict(reversed(runners.items()))\n    folder = Path")
    repeat = repeat.replace('and i["expected"] == "decoded"]',
                            'and i["expected"] == "decoded" and Path(i["file"]).stem in '
                            '{"dev-icon", "dev-noise", "dev-texture", "dev-palette", "dev-tiled"}]')
    out = Path("build")
    out.mkdir(exist_ok=True)
    for name, script in [("compare", compare), ("targets", targets), ("recheck", repeat)]:
        (out / f"w6-{name}.py").write_text(script)


if __name__ == "__main__":
    main()
