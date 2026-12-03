"""Inspect release C and count span invocations and writes in a separate public link."""
import hashlib
import json
from pathlib import Path
import re
import shlex
import subprocess

root=Path.cwd()
out=root/'build/w17-inspect'
out.mkdir(exist_ok=True)
ir=root/'.lake/build/ir/LeanWebP/Decoder/Fast/Transforms.c'
src=ir.read_text()
functions=[]
pieces=[]
last=0
for f in re.finditer(r'(?ms)^LEAN_EXPORT [^\n]*? (?P<name>\w+)\((?P<args>[^;\n]*)\)\{\n(?P<body>.*?)^\}\n(?=LEAN_EXPORT |static |$)',src):
    name, args, body = f['name'], f['args'], f['body']
    if 'goto _start;' not in body: continue
    kind=next((k for k in ('wordSweep','colorSweep','fusedLoop','spansLoop','sweep','extendTiles')
               if 'Transforms_'+k in name),None)
    if not kind: continue
    ident=len(functions)
    # Count at C function entry, before the native tail backedge label.
    edit=f'++calls[{ident}];\n'+body
    store=r'(?m)^(\w+ = lean_array_(?:u|f)set\((\w+),)'
    edit,n=re.subn(store,lambda m:f'++writes[{ident}]; shared[{ident}] += !lean_is_exclusive({m[2]});\n'+m[1],edit)
    functions.append(dict(id=ident,name=name,kind=kind,args=args,stores=n,
                        array_reads=len(re.findall(r'lean_array_[uf]get(?:_borrowed)?\(',body)),
                        usize_indices=args.count('size_t '),back_edges=body.count('goto _start;'),
                        closure_calls=len(re.findall(r'lean_apply_\d+\(',body)),
                        direct_self_calls=body.count(name+'(')))
    pieces.extend((src[last:f.start('body')],edit))
    last=f.end('body')
pieces.append(src[last:])
assert any(f['kind']=='fusedLoop' for f in functions)
assert any(f['kind']=='spansLoop' for f in functions)
assert any(f['kind']=='wordSweep' and f['closure_calls']==0 and f['stores']==1 for f in functions)
count=len(functions)
prefix=f'extern int dprintf(int,const char*,...);\nstatic unsigned long calls[{count}], writes[{count}],shared[{count}];\n'
prefix+='__attribute__((destructor)) static void dump(void) { for (int i=0;i<'+str(count)+';i++) if(calls[i]) dprintf(2,"%d %lu %lu %lu\\n",i,calls[i],writes[i],shared[i]); }\n'
cfile=out/'instrument.c'
cfile.write_text(prefix+''.join(pieces))
obj=out/'instrument.o'
args=shlex.split(json.loads(Path(str(ir)+'.o.export.trace').read_text())['log'][0]['message'][3:])
args[args.index(str(ir))]=str(cfile);args[args.index('-o')+1]=str(obj)
subprocess.run(args,check=True)
tools=root/'tools/bench-build'; libs=root/'.lake/build/lib'; runner=out/'runner'
subprocess.run(['lake','env','leanc','-o',runner,tools/'runner.o',obj,libs/'liblean_x2dwebp_Bench.a',
                libs/'liblean_x2dwebp_LeanWebP.a',tools/'libwebpdecoder.a'],check=True)
manifest=json.loads((root/'bench/manifest.json').read_text())['images']
validation=json.loads((root/'bench/evidence/w16/validation.json').read_text())
events={}
for image in manifest:
    if image['split']!='dev' or image['expected']!='decoded':continue
    file=image['file']
    r=subprocess.run([runner,'head','pixels',file],capture_output=True,check=True)
    assert hashlib.sha256(r.stdout).hexdigest()==validation[file]['pam_sha256']
    rows=[]
    for line in r.stderr.splitlines():
        i,c,w,sh=map(int,line.split());rows.append(dict(id=i,kind=functions[i]['kind'],calls=c,stores=w,shared_stores=sh))
    events[file]=rows
def write(name,data): (out/name).write_text(json.dumps(data,indent=2,sort_keys=True)+'\n')
write('events.json',events)
write('codegen.json',dict(c_sha256=hashlib.sha256(ir.read_bytes()).hexdigest(),
                          object_sha256=hashlib.sha256(Path(str(ir)+'.o.export').read_bytes()).hexdigest(),
                          functions=functions))
print('Verified specialized span loops and all nine independently instrumented PAMs.')
