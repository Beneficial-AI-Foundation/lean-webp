"""Inspect the actual specialized call sites and the arithmetic in their generated C."""
import json
import re
from pathlib import Path


def definitions(file):
    source = file.read_text()
    matches = list(re.finditer(r"^LEAN_EXPORT [^\n]+? (\w+)\([^;\n]*\)\{", source, re.M))
    for index, match in enumerate(matches):
        end = matches[index + 1].start() if index + 1 < len(matches) else len(source)
        yield match[1], source[match.start():end]


def inspect():
    root = Path(".lake/build/ir/LeanWebP/Decoder/Fast")
    result = {}
    for module, suffix in [("Pixels", "Fast_Pixels_selectGroup___redArg"),
                           ("MultiLookup", "MultiLookup_PreparedSelector_select___redArg")]:
        functions = list(definitions(root / f"{module}.c"))
        [(name, body)] = [(name, body) for name, body in functions if name.endswith(suffix)]
        arithmetic = re.findall(r"= (lean_nat_(?:div|mod|shiftr|pow))\(", body)
        assert arithmetic == ["lean_nat_div", "lean_nat_shiftr", "lean_nat_mod", "lean_nat_shiftr"]
        callers = [caller for caller, code in functions if ("= " + name + "(") in code
                   and ("decodePixelsWith___at" in caller or caller.endswith("MultiLookup_loop"))]
        assert len(callers) == 1, callers
        result[module] = dict(selector=name, direct_loop_call=callers[0], arithmetic=arithmetic)
    return result


if __name__ == "__main__":
    print(json.dumps(inspect(), indent=2, sort_keys=True))
