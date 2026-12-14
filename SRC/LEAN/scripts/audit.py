"""Verify the frozen source graph, release code policy and each named axiom report."""
import hashlib
import re
import subprocess
from collections import Counter
from pathlib import Path

ALLOW = {"propext", "Quot.sound", "Classical.choice"}
BLOCKED = re.compile(r"\b(?:sorry|admit|sorryAx|axiom|unsafe|partial|native_decide|implemented_by|"
                     r"extern)\b|\bpanic!|\]!|"
                     r"\.(?:get|set|back|front|head|tail|getLast|swap|modify|toNat)!")


def without_comments(source):
    # Lean block comments nest. Preserve strings (including interpolation) and line numbers.
    tokens = re.compile(r'/\-|\-/|--[^\n]*|"(?:\\.|[^"\\])*"|\n|.', re.S)
    out = []
    depth = i = 0
    while i < len(source):
        if depth:
            if source.startswith("/-", i):
                depth += 1
                i += 2
            elif source.startswith("-/", i):
                depth -= 1
                i += 2
            else:
                if source[i] == "\n":
                    out.append("\n")
                i += 1
            continue
        token = tokens.match(source, i)
        word = token[0]
        i = token.end()
        if word == "/-":
            depth = 1
            out.append(" ")
        elif not word.startswith("--"):
            out.append(word)
    return "".join(out)


def main():
    # Python's hashlib rather than `sha256sum`, which not every macOS has.
    for line in Path("scripts/reference.sha256").read_text().splitlines():
        digest, name = line.split("  ", 1)
        if hashlib.sha256(Path(name).read_bytes()).hexdigest() != digest:
            raise SystemExit(f"{name}: does not match its pinned hash in scripts/reference.sha256")
    paths = [Path("CODE/LeanWebP.lean"), *Path("CODE/LeanWebP").rglob("*.lean"),
             # SPEC/Challenge.lean and SPEC/Challenge/ are the VeriApps Challenge: its claims are
             # written `:= sorry` and it is not part of the release, so it is not audited here.
             Path("SPEC/LeanWebPSpec.lean"),
             *(p for p in Path("SPEC").rglob("*.lean") if p.parts[1] not in ("Challenge", "Challenge.lean")),
             Path("PROOF/LeanWebPProofs.lean"), *Path("PROOF").rglob("*.lean"),
             # The benchmark's C bindings are not in the release, but they run the decoder.
             Path("Bench/Bindings.lean")]
    seen = set()
    while paths:
        path = paths.pop()
        if path in seen:
            continue
        seen.add(path)
        source = without_comments(path.read_text())
        for match in BLOCKED.finditer(source):
            line = source.count("\n", 0, match.start()) + 1
            raise SystemExit(f"{path}:{line}: forbidden {match[0]}")
        for line in re.findall(r"^\s*(?:public\s+)?import\s+([^\n]+)", source, re.M):
            for module in line.split():
                dep = Path(module.replace(".", "/") + ".lean")
                if dep.is_file():
                    paths.append(dep)

    script = Path("scripts/axioms.lean")
    expected = re.findall(r"^#print axioms (\S+)$", script.read_text(), re.M)
    if "LeanWebPProofs.decode_eq_ref" not in expected or len(set(expected)) != len(expected):
        raise SystemExit("missing release theorem or duplicate audit declaration")
    output = subprocess.check_output(["lake", "env", "lean", str(script)], text=True)
    reported = []
    for match in re.finditer(r"^'([^']+)' (?:does not depend on any axioms|depends on axioms: \[([^\]]*)\])$", output, re.M):
        name, axioms = match.groups()
        unexpected = set(axioms.split(", ")) - ALLOW if axioms else set()
        if unexpected:
            raise SystemExit(f"{name}: unexpected axioms {unexpected}")
        reported.append(name)
    if Counter(reported) != Counter(expected):
        raise SystemExit(f"incomplete audit:\n{output}")
    print(f"{len(seen)} release modules checked; {len(reported)} allowlisted axiom reports")


if __name__ == "__main__":
    main()
