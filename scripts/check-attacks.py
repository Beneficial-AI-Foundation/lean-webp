#!/usr/bin/env python3
"""Assert every attack file is refused, and for the reason it was built to test.

Checking only the exit code is not enough: a file meant to probe oversubscription
but refused for truncation would pass a code-only check while testing nothing. So
the decoder's reported tag is compared against tests/attacks/expected.txt.
"""
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ATTACKS = ROOT / "tests" / "attacks"
VERIFY = ROOT / ".lake" / "build" / "bin" / "webp-verify"


def reported_tag(path):
    """Run `webp-verify decode` and return (exit_code, tag)."""
    res = subprocess.run([VERIFY, "decode", str(path)], capture_output=True, text=True)
    tag = None
    for line in res.stdout.splitlines():
        line = line.strip()
        if line.startswith("REJECT"):
            # "REJECT  <tag>: <message>"
            rest = line[len("REJECT"):].strip()
            tag = rest.split(":", 1)[0].strip()
            break
    return res.returncode, tag


def main():
    if not VERIFY.exists():
        print(f"missing {VERIFY.relative_to(ROOT)}; run lake build")
        return 0
    manifest = ATTACKS / "expected.txt"
    if not manifest.exists():
        print("no expected.txt; run scripts/make-attacks.py")
        return 1

    failures = []
    passed = 0
    for line in manifest.read_text().splitlines():
        if not line.strip():
            continue
        name, expected = line.split("\t")
        path = ATTACKS / name
        if not path.exists():
            failures.append(f"{name}: file missing")
            continue
        code, tag = reported_tag(path)
        if code == 0:
            failures.append(f"{name}: DECODED (exit 0) — an attack file was accepted")
        elif tag != expected:
            failures.append(f"{name}: refused as '{tag}', expected '{expected}'")
        else:
            passed += 1
            print(f"  ok  {name:44s} refused: {tag}")

    print(f"\n{passed} attack files refused for the intended reason")
    if failures:
        print(f"\n{len(failures)} FAILURES", file=sys.stderr)
        for f in failures:
            print("  " + f, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
