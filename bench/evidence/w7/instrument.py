"""Instrument copies of the generated C after compiling the proved candidate."""
import json
import os
import re
import shlex
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
os.chdir(ROOT)
DIR = Path("build/w7-trace")
prototypes = "extern void selector_begin(void), selector_end(void); extern void probe_register(__SIZE_TYPE__,void*), probe_select(void*); extern void probe_count(int); extern void probe_begin(void), probe_end(void);\n"

def insert_in(src, fun, before, after=None):
    pattern = r"^LEAN_EXPORT [^\n]+_" + fun + r"\([^\n]*\)\{\n_start:\n\{\n"
    m = re.search(pattern, src, re.M)
    assert m, fun
    end = src.index("\nLEAN_EXPORT ", m.end())
    segment = src[m.end():end]
    if after is not None:
        assert segment.count("return ") == 1
        segment = segment.replace("return ", after + "\nreturn ")
    return src[:m.end()] + before + "\n" + segment + src[end:]

def compile_copy(rel, edit):
    orig = Path(".lake/build/ir/LeanWebP/Decoder") / (rel + ".c")
    c = DIR / orig.name
    obj = c.with_suffix(".o")
    src = edit(orig.read_text())
    c.write_text(prototypes + src)
    trace = json.loads(Path(str(orig) + ".o.export.trace").read_text())["log"][0]["message"]
    args = shlex.split(trace)[1:]
    args[args.index("-o")+1] = str(obj)
    args[args.index(str(orig.resolve()))] = str(c)
    subprocess.run(args, check=True)
    return obj

def lookup(src):
    src = insert_in(src, "Lookup8_build___redArg", "probe_count(1);")
    for expr, event in [("return v___x_335_;",4), ("return v___x_346_;",2),
                        ("return v___x_347_;",3), ("return v___x_369_;",5)]:
        assert src.count(expr) == 1, expr
        src = src.replace(expr, f"probe_count({event});\n" + expr)
    return src

def pixels(src):
    src = insert_in(src, "LookupPixels_prepare___redArg", "probe_begin();", "probe_end();")
    return src

def multigroup(src):
    src = insert_in(src, "MultiLookup_prepare___redArg", "selector_begin();", "selector_end();")
    src = insert_in(src, "MultiLookup_decode", "probe_count(0);")
    for marker, call in [
        ("lean_ctor_set(v___x_10_, 1, v___x_9_);", "probe_register(v_i_3_, v___x_10_);"),
        ("v_val_164_ = lean_ctor_get(v___x_162_, 0);", "probe_select(v_val_164_);")
    ]:
        assert src.count(marker) == 1, marker
        src = src.replace(marker, marker+"\n"+call)
    return src

objs = [compile_copy("Lookup8", lookup), compile_copy("Fast/LookupPixels", pixels),
        compile_copy("Fast/MultiLookup",multigroup)]
subprocess.run(["gcc","-O3","-c",DIR/"stats.c","-o",DIR/"stats.o"], check=True)
subprocess.run(["lake","env","leanc","-o",DIR/"trace-runner","tools/bench-build/runner.o",
                *objs,DIR/"stats.o",".lake/build/lib/liblean_x2dwebp_Bench.a",
                ".lake/build/lib/liblean_x2dwebp_LeanWebP.a","tools/bench-build/libwebpdecoder.a"],check=True)
os.sched_setaffinity(0,{7})
results = {}
for img in json.loads(Path("bench/manifest.json").read_text())["images"]:
    if img["split"] != "dev": continue
    f = img["file"]
    decodes = 11 if img["workload"] in {"photo","noise"} else 1
    run = subprocess.run([DIR/"trace-runner","head","time",f],input=f"{decodes-1}\n",
                         text=True,capture_output=True,check=True)
    results[f] = dict(decodes=decodes,**json.loads(run.stderr))
DIR.joinpath("hits-setup.json").write_text(json.dumps(results,indent=2)+"\n")
