#!/usr/bin/env python3
"""Build a diagnostic-only W24 runner with PreparedKernel branch counters."""
import argparse, pathlib, shutil, subprocess
ROOT=pathlib.Path(__file__).resolve().parents[4]
SRC=ROOT/'.lake/build/ir/LeanWebP/Decoder/Fast/PreparedKernel.c'

def main():
    ap=argparse.ArgumentParser();ap.add_argument('--out',type=pathlib.Path,required=True);a=ap.parse_args()
    out=a.out.resolve();out.mkdir(parents=True,exist_ok=False)
    original=SRC.read_text()
    prefix='#include <lean/lean.h>\n'
    assert original.count(prefix)==1
    counters='''#include <stdio.h>\n#include <stdlib.h>\nstatic unsigned long long w34_hit, w34_miss_alpha, w34_miss_blue, w34_miss_red, w34_miss_green, w34_span_end, w34_refill, w34_refill_success, w34_refill_fallback;\nstatic void w34_report(void) { fprintf(stderr, "W34_COUNTS hit=%llu miss_alpha=%llu miss_blue=%llu miss_red=%llu miss_green=%llu span_end=%llu refill_checks=%llu refill_success=%llu refill_fallback=%llu\\n", w34_hit, w34_miss_alpha, w34_miss_blue, w34_miss_red, w34_miss_green, w34_span_end, w34_refill, w34_refill_success, w34_refill_fallback); }\n__attribute__((constructor)) static void w34_register(void) { atexit(w34_report); }\n'''
    source=original.replace(prefix,prefix+counters,1)
    import re
    definition=re.search(r'^LEAN_EXPORT lean_object\* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_withToken___redArg\(.*?\)\{',source,re.M)
    assert definition
    lo=definition.start()
    hi=source.index('\nLEAN_EXPORT ',lo+1)
    import re
    go_match=re.search(r'^LEAN_EXPORT lean_object\* lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_go___redArg\(.*?\)\{',source,re.M)
    assert go_match
    go_lo=go_match.start()
    go_hi=source.index('\nLEAN_EXPORT ',go_lo+1)
    go=source[go_lo:go_hi]
    hits=go.count('goto v___jp_1749_;')
    misses=go.count('lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_firstAt___redArg(')
    assert hits==2 and misses==4,(hits,misses)
    go=go.replace('goto v___jp_1749_;','w34_hit++; goto v___jp_1749_;')
    miss_names=['w34_miss_alpha','w34_miss_blue','w34_miss_red','w34_miss_green']
    seen=[]
    def mark_miss(m):
        seen.append(miss_names[len(seen)])
        return m.group(1)+seen[-1]+'++;\n'+m.group(0)
    go=re.sub(r'(?m)^(\s*)v_\w+ = lp_lean_x2dwebp___private_LeanWebP_Decoder_Fast_PreparedKernel_0__LeanWebP_Fast_PreparedKernel_firstAt___redArg\(',mark_miss,go)
    assert len(seen)==misses and go.count('w34_hit++;')==hits
    source=source[:go_lo]+go+source[go_hi:]
    # Count selector refresh when the current span has ended.
    anchor='v___x_2269_ = lean_nat_dec_lt(v_pos_1743_, v_stop_1746_);\nif (v___x_2269_ == 0)'
    assert source.count(anchor)==1
    source=source.replace(anchor,'v___x_2269_ = lean_nat_dec_lt(v_pos_1743_, v_stop_1746_);\nif (v___x_2269_ == 0)\n{ w34_span_end++; }\nif (v___x_2269_ == 0)',1)
    # Count reservoir refill attempts after the buffered prefix is exhausted.
    anchor='v___x_2202_ = lean_uint32_dec_le(v_used_1740_, v___x_2201_);\nif (v___x_2202_ == 0)'
    assert source.count(anchor)==1
    source=source.replace(anchor,'v___x_2202_ = lean_uint32_dec_le(v_used_1740_, v___x_2201_);\nif (v___x_2202_ == 0)\n{ w34_refill++; }\nif (v___x_2202_ == 0)',1)
    anchor='v_base_1737_ = v_cur_2204_;'
    assert source.count(anchor)==1
    source=source.replace(anchor,'w34_refill_success++;\n'+anchor,1)
    # The refill arm is the unique cursor reset; split successful refresh from fallback.
    fallback='v___x_2216_ = lp_lean_x2dwebp_LeanWebP_Fast_MultiLookup_loop___redArg('
    assert source.count(fallback)==1
    source=source.replace(fallback,'w34_refill_fallback++;\n'+fallback,1)
    patched=out/'PreparedKernel.instrumented.c';patched.write_text(source)
    # Compile the instrumented generated unit with the same native optimizing compiler path.
    prefix_lean=subprocess.check_output(['lean','--print-prefix'],text=True).strip()
    unit=out/'PreparedKernel.c.o.export'
    subprocess.run(['gcc','-c','-o',str(unit),str(patched),'-I',prefix_lean+'/include','-fstack-clash-protection','-ffp-contract=off','-fdata-sections','-ffunction-sections','-fPIC','-fvisibility=hidden','-O3','-DNDEBUG','-DLEAN_EXPORTING'],check=True)
    shutil.copyfile(ROOT/'.lake/build/lib/liblean_x2dwebp_LeanWebP.a',out/'LeanWebP.a')
    subprocess.run(['ar','r',str(out/'LeanWebP.a'),str(unit)],check=True)
    subprocess.run(['lake','env','leanc','-o',str(out/'runner'),str(ROOT/'tools/bench-build/runner.o'),str(ROOT/'.lake/build/lib/liblean_x2dwebp_Bench.a'),str(out/'LeanWebP.a'),str(ROOT/'tools/bench-build/libwebpdecoder.a')],cwd=ROOT,check=True)
    print(f'instrumented {hits} hit and {misses} stage-specific cold-fallback sites; output={out}')
if __name__=='__main__':main()
