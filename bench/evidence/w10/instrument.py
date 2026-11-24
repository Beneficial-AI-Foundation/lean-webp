"""Instrument copies of the generated C after compiling the proved candidate."""
import json
import os
import re
import shlex
import subprocess
from pathlib import Path

DIR = Path("build/w10-trace")
DIR.mkdir(exist_ok=True)
import shutil
import sys
source = Path(__file__).with_name("stats.c")
if source.resolve() != (DIR / "stats.c").resolve():
    shutil.copyfile(source, DIR / "stats.c")
prototypes = """#include <stdint.h>
extern void probestart(void), reject(int), cost_begin(void), full(int), cost_end(int,int);
extern void group_start(int); extern void before_setup(void), after_setup(void), register_group(__SIZE_TYPE__,void*), choose(void*), count(int);
extern uint64_t slow_start(int);
extern void slow_end(int,uint64_t);
"""

def replace_once(src, old, new):
    assert src.count(old)==1, old
    return src.replace(old,new)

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
    src = insert_in(src,"Lookup8_build___redArg","count(1);")
    for number,event in [(335,4),(346,2),(347,3),(369,5)]:
        var=f"v___x_{number}_"
        ret=f"return {var};"
        if event==5:
            marker=var+" = lp_lean_x2dwebp_LeanWebP_PrefixCode_decodeSymbol___redArg"
            src=replace_once(src,marker,"int no_table=(lean_obj_tag(v_pc_366_)==0)?5:6;\n"+marker)
            event="no_table"
        if event!=2:
            call=var+" = lp_lean_x2dwebp_LeanWebP_PrefixCode_decodeSymbol___redArg"
            src=replace_once(src,call,f"uint64_t start=slow_start({event});\n"+call)
            src=replace_once(src,ret,f"slow_end({event},start);\n"+ret)
        src=replace_once(src,ret,f"count({event});\n"+ret)
    return src

def cached(src):
    src=insert_in(src,"CachedLookup_decode","probestart();")
    for num,why in [(303,0),(306,1),(312,2),(317,3),(319,4),(323,5),(327,6)]:
        marker=f"v___x_{num}_ = lp_lean_x2dwebp_LeanWebP_Fast_Pixels_decodePixels"
        src=replace_once(src,marker,f"reject({why});\n"+marker)
    for before,call in [
        ("v___x_251_ = lp_","group_start(v_i_245_);"),
        ("v_allCost_231_ = lp_","cost_begin();"),
        ("v___x_233_ = lean_nat_dec_le","full(lean_unbox(v_allCost_231_));"),
        ("v___x_316_ = lean_nat_dec_lt","cost_end(lean_unbox(v_fst_314_),lean_unbox(v_snd_315_));"),
        ("v___x_325_ = lp_","before_setup();"),
        ("v___x_326_ = lp_","after_setup();"),
        ("lean_ctor_set(v___x_252_, 1, v___x_251_);","register_group(v_i_245_,v___x_252_);")]:
        if call.startswith("register"): src=replace_once(src,before,before+"\n"+call)
        else: src=replace_once(src,before,call+"\n"+before)
    return src

def multi(src):
    marker="v_codes_240_ = lean_ctor_get(v_val_239_, 0);"
    return replace_once(src,marker,"choose(v_val_239_);\n"+marker)

objs=[compile_copy("Lookup8",lookup),compile_copy("Fast/CachedLookup",cached),
      compile_copy("Fast/MultiLookup",multi)]
subprocess.run(["gcc","-O3","-c",DIR/"stats.c","-o",DIR/"stats.o"], check=True)
subprocess.run(["lake","env","leanc","-o",DIR/"trace-runner","tools/bench-build/runner.o",
                *objs,DIR/"stats.o",".lake/build/lib/liblean_x2dwebp_Bench.a",
                ".lake/build/lib/liblean_x2dwebp_LeanWebP.a","tools/bench-build/libwebpdecoder.a"],check=True)
if "--build-only" in sys.argv:
    sys.exit(0)
os.sched_setaffinity(0,{7})
results = {}
for img in json.loads(Path("bench/manifest.json").read_text())["images"]:
    if img["split"] != "dev": continue
    f = img["file"]
    decodes = 7 if Path(f).stem in ("dev-large","dev-tiled") else 1
    run = subprocess.run([DIR/"trace-runner","head","time",f],input=f"{decodes-1}\n",
                         text=True,capture_output=True,check=True)
    results[f] = dict(decodes=decodes,**json.loads(run.stderr))
(DIR / "hits-setup.json").write_text(json.dumps(results,indent=2)+"\n")
