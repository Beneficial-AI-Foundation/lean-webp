"""Trace mask construction, the specialized loop and index extraction in generated C."""
import json
import re
import runpy
from pathlib import Path

definitions = runpy.run_path("bench/evidence/w8/codegen.py")["definitions"]
root = Path(".lake/build/ir/LeanWebP/Decoder")
fast = dict(definitions(root / "Fast/PaletteIndex.c"))
ref = dict(definitions(root / "Transforms.c"))


def find(functions, suffix):
    [pair] = [(name, body) for name, body in functions.items() if name.endswith(suffix)]
    return pair


def calls(body):
    return re.findall(r"= (lean_nat_\w+|lean_array_get_size)\(", body)


expand, setup = find(fast, "Fast_PaletteIndex_expand")
extract, index_body = find(fast, "Fast_PaletteIndex_extractIndex___redArg")
loop, loop_body = find(fast, "PaletteIndex_expand_spec__0___redArg")
reference, ref_body = find(ref, "Transforms_colorIndexLoop___redArg")
assert setup.index("= lean_array_get_size(") < setup.index("= lean_nat_sub(") < setup.index("= " + loop + "(")
assert "= " + extract + "(" in loop_body
assert calls(index_body) == ["lean_nat_shiftr", "lean_nat_land"]
assert "lean_nat_pow" not in calls(loop_body) and "lean_nat_pow" in calls(ref_body)
print(json.dumps({name: calls(body) for name, body in
                  [(expand, setup), (loop, loop_body), (extract, index_body), (reference, ref_body)]}, indent=2))
