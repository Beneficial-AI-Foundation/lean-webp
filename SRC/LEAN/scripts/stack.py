"""Stack gate. Run by `scripts/check.sh` after `lake build`.

A crash from exhausting the native stack would be outside every proof here, so two
checks guard against stack use that grows with the input:

1. No function in the compiled C of the project (`.lake/build/ir/CODE`) calls itself,
   directly or through other project functions. Lean compiles tail recursion to loops,
   so this says all of the decoder's recursion was compiled to loops and stack depth
   does not depend on the input. Functions of the Lean library are trusted.
2. Every corpus image and attack file decodes, or is refused, with the same result
   under a 256 KiB stack as under the default. (Measured use is about 30 KiB, from
   64x64 to 8192x8192 images.)
"""
import glob
import re
import resource
import subprocess
import sys
from pathlib import Path

STACK = 256 * 1024
CLI = ".lake/build/bin/webp-verify"


def call_graph():
    funcs = {}
    for path in glob.glob(".lake/build/ir/CODE/**/*.c", recursive=True):
        src = Path(path).read_text()
        for m in re.finditer(r"^(?:LEAN_EXPORT |static )?[A-Za-z0-9_* ]+?\b(lp_\w+)\([^)]*\)\{\n(.*?)^\}",
                             src, re.S | re.M):
            funcs[m[1]] = m[2]
    names = set(funcs)
    return {n: set(re.findall(r"\b(lp_\w+)\(", body)) & names for n, body in funcs.items()}


def recursive_groups(graph):
    # Iterative Tarjan: strongly connected components with a cycle.
    index, low, on, stack, out, counter = {}, {}, set(), [], [], [0]
    for root in graph:
        if root in index:
            continue
        work = [(root, iter(graph[root]))]
        index[root] = low[root] = counter[0]; counter[0] += 1
        stack.append(root); on.add(root)
        while work:
            v, it = work[-1]
            w = next(it, None)
            if w is not None:
                if w not in index:
                    index[w] = low[w] = counter[0]; counter[0] += 1
                    stack.append(w); on.add(w)
                    work.append((w, iter(graph[w])))
                elif w in on:
                    low[v] = min(low[v], index[w])
                continue
            work.pop()
            if work:
                low[work[-1][0]] = min(low[work[-1][0]], low[v])
            if low[v] == index[v]:
                comp = []
                while True:
                    w = stack.pop(); on.discard(w); comp.append(w)
                    if w == v:
                        break
                if len(comp) > 1 or v in graph[v]:
                    out.append(comp)
    return out


def small_stack():
    resource.setrlimit(resource.RLIMIT_STACK, (STACK, STACK))


def main():
    graph = call_graph()
    if len(graph) < 1000:
        raise SystemExit(f"stack gate: only {len(graph)} compiled functions found; is the build missing?")
    groups = recursive_groups(graph)
    if groups:
        raise SystemExit("stack gate: recursion in compiled code:\n" + "\n".join(map(str, groups)))
    files = sorted(glob.glob("Bench/corpus/*.webp") + glob.glob("Tests/attacks/*.webp"))
    for name in files:
        full = subprocess.run([CLI, "decode", name], capture_output=True, text=True)
        small = subprocess.run([CLI, "decode", name], capture_output=True, text=True,
                               preexec_fn=small_stack)
        if (small.returncode, small.stdout) != (full.returncode, full.stdout):
            raise SystemExit(f"stack gate: {name} behaves differently under a 256 KiB stack:\n{small}")
    print(f"stack gate: {len(graph)} compiled functions, none recursive; "
          f"{len(files)} files give the same result under a 256 KiB stack")


if __name__ == "__main__":
    main()
