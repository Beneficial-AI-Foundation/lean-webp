"""Count actual writes and ownership in a separate public link; capture release assembly."""
import gzip,hashlib,json,re,shlex,subprocess
from pathlib import Path
root=Path.cwd();out=root/'build/w21-inspect';out.mkdir(exist_ok=True)
bench=root/'tools/bench-build';lib=root/'.lake/build/lib';ir=root/'.lake/build/ir/LeanWebP/Decoder/Fast'
def run(args,**kw):return subprocess.run(args,check=True,**kw)
def save(f,x):(out/(f+'.json')).write_text(json.dumps(x,indent=2,sort_keys=True)+'\n')
def ziptext(f,data):(out/(f+'.gz')).write_bytes(gzip.compress(data.encode(),mtime=0))
objects=[];facts={}
for module,fn in [('RunSlots','RunSlots_loop___redArg'),('GreenPixels','GreenPixels_loop')]:
    path=ir/(module+'.c');source=path.read_text();m=re.search(r'^LEAN_EXPORT lean_object\* (\w+'+fn+r')\(([^;\n]*)\)\{\n',source,re.M);assert m
    end=source.index('\nLEAN_EXPORT',m.end());body=source[m.end():end]
    linked=m[1] if module=='GreenPixels' else 'lp_lean_x2dwebp_LeanWebP_Fast_RunSlots_insertRun___redArg'
    asm=run(['objdump','-d','--disassemble='+linked,bench/'runner'],capture_output=True,text=True).stdout
    size=int(next(l.split()[1] for l in run(['nm','-S',bench/'runner'],capture_output=True,text=True).stdout.splitlines() if l.endswith(' '+linked)),16)
    facts[module]=dict(symbol=linked,emitted_worker=m[1],signature=m[2],linked_bytes=size,backedges=body.count('goto _start;'),closure_calls=body.count('lean_apply_'),release_c_sha256=hashlib.sha256(source.encode()).hexdigest())
    assert facts[module]['backedges'] and not facts[module]['closure_calls']
    ziptext(module+'.asm',asm);ziptext(module+'.c',source)
    arg={k:v for v,k in re.findall(r'\b(v_(pixels|slots|p|stop|shift|pos)_\d+_)\b',m[2])}
    pre='extern int dprintf(int,const char*,...);\n'
    if module=='RunSlots':
        pre+='static unsigned long runs,pixels,input_unique,slots_unique,alias,stores,shared,width[33],shifts[33];\n'
        pre+='__attribute__((destructor)) static void emit(void){dprintf(2,"S %lu %lu %lu %lu %lu %lu %lu\\n",runs,pixels,input_unique,slots_unique,alias,stores,shared);for(int i=0;i<33;i++)if(shifts[i])dprintf(2,"H %i %lu %lu\\n",i,shifts[i],width[i]);}\n'
        ins='{{unsigned long len={stop}-{p};++runs;pixels+=len;++shifts[{shift}];width[{shift}]+=len;input_unique+=lean_is_exclusive({pixels});slots_unique+=lean_is_exclusive({slots});alias+=({slots}=={pixels});}}\n'.format(**arg)
        body,n=re.subn(r'(?m)^(\w+ = lean_array_uset\('+arg['slots']+',)',lambda x:'++stores;shared+=!lean_is_exclusive('+arg['slots']+');\n'+x[1],body)
        assert n==1
    else:
        pre+='static unsigned long images,literals,literal_shared,runs,pixels,overlap,copy_shared;\n'
        pre+='__attribute__((destructor)) static void emit(void){dprintf(2,"G %lu %lu %lu %lu %lu %lu %lu\\n",images,literals,literal_shared,runs,pixels,overlap,copy_shared);}\n'
        ins='++images;\n'
        body,n=re.subn(r'(?m)^(\w+ = lean_array_fset\('+arg['pixels']+',)',lambda x:'++literals;literal_shared+=!lean_is_exclusive('+arg['pixels']+');\n'+x[1],body)
        assert n==1
        pat=r'(?m)^(\w+ = \w+WordCopy_copy___redArg\((\w+), \w+, (\w+), (\w+)\);)'
        body,n=re.subn(pat,lambda x:f'++runs;pixels+=lean_unbox({x[4]});overlap+=lean_unbox({x[4]})>lean_unbox({x[3]});copy_shared+=!lean_is_exclusive({x[2]});\n'+x[1],body)
        assert n==1
    c=out/(module+'-observed.c');c.write_text(pre+source[:m.end()]+ins+body+source[end:]);o=out/(module+'.o')
    argv=shlex.split(json.loads(Path(str(path)+'.o.export.trace').read_text())['log'][0]['message'][3:])
    argv[argv.index(str(path))]=str(c);argv[argv.index('-o')+1]=str(o);run(argv);objects.append(o)
runner=out/'runner'
run(['lake','env','leanc','-o',runner,bench/'runner.o',*objects,lib/'liblean_x2dwebp_Bench.a',lib/'liblean_x2dwebp_LeanWebP.a',bench/'libwebpdecoder.a'])
def observed(f):
    r=run([runner,'head','pixels',f],capture_output=True)
    res={'slot_shifts':{}}
    for l in r.stderr.decode().splitlines():
        tag,*counts=l.split();counts=list(map(int,counts))
        if tag=='H':i,c,n=counts;res['slot_shifts'][i]=[c,n]
        else:
            keys={'G':'images literals literal_shared runs pixels overlap_runs copy_shared','S':'runs pixels input_unique slots_unique input_aliases_slots stores shared_stores'}[tag]
            res['green' if tag=='G' else 'slots']=dict(zip(keys.split(),counts,strict=True))
    assert res['slots']['pixels']==res['slots']['stores']==sum(a[1] for a in res['slot_shifts'].values())
    res['pam_sha256']=hashlib.sha256(r.stdout).hexdigest();return res
seen={};va=json.loads((root/'bench/evidence/w20/validation.json').read_text())
for im in json.loads((root/'bench/manifest.json').read_text())['images']:
    if im['split']!='dev' or im['expected']!='decoded':continue
    f=im['file'];seen[f]=observed(f)
    assert seen[f]['pam_sha256']==va[f]['pam_sha256']
edge={}
for k in (10239,10240,10241):
    for tail in (0,17):
        f=f'single-{k}-{tail}.webp';edge[f]=observed(root/'build/w21-boundaries'/f)
        assert edge[f]['green']['images']==int(k<10240),(k,edge[f])
save('events',seen);save('edge-events',edge);save('codegen',facts)
# The directed fold holds an external reference to the same array as both source and slots.
test_c=out/'directed-slots-test.c'
run(['lake','env','lean','-c',test_c,'Tests/RunSlots.lean'])
test_exe=out/'directed-slots'
run(['lake','env','leanc','-O3','-o',test_exe,test_c,objects[0],lib/'liblean_x2dwebp_LeanWebP.a'])
directed=run([test_exe],capture_output=True,text=True)
slotline=next(s for s in directed.stderr.splitlines() if s.startswith('S ')).split()
assert int(slotline[5])>0 and int(slotline[7])>0
save('directed-ownership',dict(counts=dict(zip('runs pixels input_unique slots_unique input_aliases_slots stores shared_stores'.split(),map(int,slotline[1:]),strict=True)),suite=directed.stdout.strip()))
