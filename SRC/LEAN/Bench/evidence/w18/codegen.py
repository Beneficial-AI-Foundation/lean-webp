"""Check native copy/fill loops, count ownership at real stores, and trace both public ELFs."""
from pathlib import Path
import hashlib
import json
import re
import shlex
import subprocess

root = Path.cwd()
out = root/'build/w18-inspect'
out.mkdir(exist_ok=True)
control = root/'build/w18-tools/control'
ir = root/'.lake/build/ir/LeanWebP/Decoder/Fast/WordCopy.c'
src = ir.read_text()
def digest(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def write(name, data): (out/name).write_text(json.dumps(data,indent=2,sort_keys=True)+'\n')

functions={}
for m in re.finditer(r'^LEAN_EXPORT lean_object\* (\w+WordCopy_(write|loop|fill|copy)___redArg)\(([^;\n]*)\)\{\n(.*?)\n\}\nLEAN_EXPORT',src,re.M|re.S):
    functions[m[2]]=m
assert set(functions)=={'write','loop','fill','copy'}
facts={}
for name,m in functions.items():
    body=m[4]
    facts[name]=dict(signature=m[3], backedges=body.count('goto _start;'), recursive_calls=body.count(m[1]+'('),
                     array_reads=len(re.findall(r'lean_array_[uf]get(?:_borrowed)?\(',body)),
                     array_writes=body.count('lean_array_uset('), closure_calls=body.count('lean_apply_'),
                     usize_indices=m[3].count('size_t '))
assert facts['loop']['backedges']==facts['fill']['backedges']==1
assert facts['loop']['recursive_calls']==facts['fill']['recursive_calls']==0
assert facts['write']['array_reads']==facts['write']['array_writes']==1
assert 'uint32_t v_value' in functions['fill'][3] and facts['fill']['array_reads']==0
assert facts['fill']['array_writes']==facts['copy']['array_reads']==1
assert functions['write'][1]+'(' in functions['loop'][4]
assert 'Lz77_copyRun___redArg(' in functions['copy'][4]

# Record whether the actual destination is exclusive immediately before each
# array update. Calls and pixel totals are separately observed at loop entry.
counters=['runs','pixels','overlap_runs','fill_runs','fill_pixels','general_shared','fill_shared','general_writes','fill_writes']
helper='extern int dprintf(int,const char*,...);\nstatic unsigned long '+','.join(counters)+';\n'
helper+='__attribute__((destructor)) static void dump(void) { dprintf(2,"'+','.join(['%lu']*len(counters))+'\\n",'+','.join(counters)+'); }\n'
inst=src
for name,m in sorted(functions.items(),key=lambda item:-item[1].start()):
    body=m[4]
    args={k:v for v,k in re.findall(r'\b(v_(buf|dst|stop|dist|value)_\d+_)\b',m[3])}
    if name in ('loop','fill'):
        length='('+args['stop']+'-'+args['dst']+')'
        dist=args.get('dist','1')
        top='++runs; pixels += '+length+'; overlap_runs += '+length+' > '+dist+';'
        if name=='fill':top+=' ++fill_runs; fill_pixels += '+length+';'
        body=top+'\n'+body
    if name in ('write','fill'):
        mode='fill' if name=='fill' else 'general'
        body,n=re.subn(r'(?m)^(\w+ = lean_array_uset\((\w+),)',lambda x:
            '++'+mode+'_writes; '+mode+'_shared += !lean_is_exclusive('+x[2]+');\n'+x[1],body)
        assert n==1
    inst=inst[:m.start(4)]+body+inst[m.end(4):]
c=out/'instrument.c';c.write_text(helper+inst)
obj=out/'instrument.o'
args=shlex.split(json.loads(Path(str(ir)+'.o.export.trace').read_text())['log'][0]['message'][3:])
args[args.index(str(ir))]=str(c);args[args.index('-o')+1]=str(obj);subprocess.run(args,check=True)
libs=root/'.lake/build/lib';tools=root/'tools/bench-build';runner=out/'runner';test=out/'test'
subprocess.run(['lake','env','leanc','-o',runner,tools/'runner.o',obj,libs/'liblean_x2dwebp_Bench.a',
                libs/'liblean_x2dwebp_LeanWebP.a',tools/'libwebpdecoder.a'],check=True)
subprocess.run(['lake','env','leanc','-o',test,root/'.lake/build/ir/Tests/RunExpansion.c.o.export',obj,
                libs/'liblean_x2dwebp_LeanWebP.a'],check=True)
def observe(argv):
    r=subprocess.run(argv,check=True,capture_output=True)
    return r.stdout,dict(zip(counters,map(int,r.stderr.strip().split(b',')),strict=True))
ownership={}
for mode in ('unique','aliased'):
    for path in ('fill','general'):
        _,cs=observe([test,mode,path,'37'])
        assert cs[path+'_writes']==4 and cs[path+'_shared']==(1 if mode=='aliased' else 0),(mode,path,cs)
        ownership[mode+'_'+path]=cs
write('ownership.json',ownership)

# Re-link the exact pre-build W17 objects, verifying the original binary hash
# before wrapping just the frozen copy symbol in a new unscored executable.
prior=out/'w17-plain'
def link_control(exe,opts):
    subprocess.run(['lake','env','leanc','-o',exe,control/'runner.o',*opts,
                    control/'liblean_x2dwebp_Bench.a',control/'liblean_x2dwebp_LeanWebP.a',control/'libwebpdecoder.a'],check=True)
link_control(prior,[])
assert digest(prior)==digest(root/'build/probes/w17-runner')
symbol='lp_lean_x2dwebp_LeanWebP_Lz77_copyRun___redArg'
wrap=out/'w17-wrap.c'
wrap.write_text('#include <lean/lean.h>\n'+helper+'extern lean_object *__real_'+symbol+'(lean_object*,lean_object*,lean_object*,lean_object*);\n'
    +'lean_object *__wrap_'+symbol+'(lean_object*b,lean_object*p,lean_object*d,lean_object*n){'
    +'size_t len=lean_unbox(n),dist=lean_unbox(d);++runs;pixels+=len;overlap_runs+=(len>dist);'
    +'if(dist==1){++fill_runs;fill_pixels+=len;}return __real_'+symbol+'(b,p,d,n);}\n')
wrap_obj=out/'w17-wrap.o'
inc=Path(subprocess.check_output(['lean','--print-prefix'],text=True).strip())/'include'
subprocess.run(['cc','-O2','-I'+str(inc),'-c',wrap,'-o',wrap_obj],check=True)
prior_trace=out/'w17-trace';link_control(prior_trace,[wrap_obj,'-Wl,--wrap='+symbol])
validation=json.loads((root/'bench/evidence/w17/validation.json').read_text())
manifest=json.loads((root/'bench/manifest.json').read_text())['images']
ev={};before={}
for im in manifest:
    if im['expected']!='decoded' or im['split']!='dev':continue
    f=im['file']
    pam,ev[f]=observe([runner,'head','pixels',f]);prev,before[f]=observe([prior_trace,'head','pixels',f])
    assert pam==prev and hashlib.sha256(pam).hexdigest()==validation[f]['pam_sha256']
    assert all(ev[f][k]==before[f][k] for k in counters[:5]),f
    assert ev[f]['general_writes']+ev[f]['fill_writes']==ev[f]['pixels']
write('events.json',ev);write('control.json',dict(binary_sha256=digest(prior),saved_objects={p.name:digest(p) for p in control.iterdir() if p.suffix in ('.o','.a')},images=before))
write('codegen.json',dict(c_sha256=digest(ir),object_sha256=digest(Path(str(ir)+'.o.export')),functions=facts))
print('Matched W17 and W18 PAMs, runs, overlap and pixel counts; observed copy-on-write for both paired ownership fixtures.')
