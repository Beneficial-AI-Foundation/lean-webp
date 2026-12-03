"""Inspect linked hot workers; observe each new span, reuse decision and destination store."""
import gzip,hashlib,json,re,shlex,subprocess
from collections import Counter
from pathlib import Path
root=Path.cwd()
out=root/'build/w20-inspect';out.mkdir(exist_ok=True)
ir=root/'.lake/build/ir/LeanWebP/Decoder/Fast/PreparedKernel.c'
libs=root/'.lake/build/lib';bench=root/'tools/bench-build'
facts={}
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def save(name,data):(out/(name+'.json')).write_text(json.dumps(data,indent=2,sort_keys=True)+'\n')
def call(args,**kw):return subprocess.run(args,check=True,**kw)
for arm in ['w19','spans','machine-only','w20']:
    inc=root/'build/w20-increments'/arm
    cfile,runner=(ir,bench/'runner') if arm=='w20' else (inc/'PreparedKernel.c',inc/'runner')
    source=cfile.read_text()
    m=re.search(r'^LEAN_EXPORT lean_object\* (\w+PreparedKernel_go___redArg)\(([^;\n]*)\)\{\n',source,re.M)
    assert m
    fn=m[1];body=source[m.end():source.index('\nLEAN_EXPORT',m.end())]
    arch=call(['objdump','-d','--disassemble='+fn,runner],capture_output=True,text=True).stdout
    symbols=call(['nm','-S',runner],capture_output=True,text=True).stdout
    asm_size=int(next(l.split()[1] for l in symbols.splitlines() if l.endswith(' '+fn)),16)
    assert asm_size>100
    (out/(arm+'-go.asm.gz')).write_bytes(gzip.compress(arch.encode(),mtime=0))
    (out/(arm+'-go.c.gz')).write_bytes(gzip.compress((m[0]+body).encode(),mtime=0))
    ops=Counter(re.findall(r'\b(lean_\w+|\w+WordCopy_copy___redArg|\w+Lookup8_wordAt___redArg)\(',body))
    facts[arm]=dict(kernel_sha256=sha(cfile),runner_sha256=sha(runner),name=fn,signature=m[2],assembly_bytes=asm_size,
                    backedges=body.count('goto _start;'),indirect_closure_calls=body.count('lean_apply_'),C_calls=ops,
                    assembly_calls=Counter(re.findall(r'\bbl\s+\w+ <([^>]+)>',arch)))
save('codegen',facts)
args={k:v for v,k in re.findall(r'\b(v_(pos|n|width|side|pixels|stop)_\d+_)\b',m[2])}
hit=re.search(r'(?m)^(\w+) = lean_nat_dec_lt\('+args['pos']+', '+args['stop']+r'\);',body)
assert hit and body.count('lean_nat_dec_lt('+args['pos']+', '+args['stop']+')')==1
extra='\nobserve('+hit[1]+', '+', '.join('lean_unbox('+args[k]+')' for k in ('n','width','side','pos'))+');'
body=body[:hit.end()]+extra+body[hit.end():]
body,n=re.subn(r'(?m)^(\w+ = lean_array_fset\('+args['pixels']+', '+args['pos']+',)',lambda x:'++stores; shared += !lean_is_exclusive('+args['pixels']+');\n'+x[1],body)
assert n>=1
pre=r"""
extern int dprintf(int,const char*,...);
static unsigned long refresh,reuse,stores,shared,seqmax,pixmax,current,spans[65537],tokens[65537];
static void close_span(void) {
    if(current){++tokens[current];if(current>seqmax)seqmax=current;current=0;}
}
static void observe(unsigned int hit,unsigned long n,unsigned long w,unsigned long side,unsigned long pos) {
    if(hit){++reuse;++current;return;}
    close_span();current=1;++refresh;
    unsigned long x=w?pos%w:pos, len=side?side-x%side:0;
    if(w-x<len)len=w-x;
    if(n-pos<len)len=n-pos;
    ++spans[len];if(len>pixmax)pixmax=len;
}
__attribute__((destructor)) static void emit_w20(void){
    close_span(); dprintf(2,"TOTAL %lu %lu %lu %lu\n",refresh,reuse,stores,shared);
    for(unsigned long i=0;i<=pixmax;i++)if(spans[i])dprintf(2,"PIXELS %lu %lu\n",i,spans[i]);
    for(unsigned long i=1;i<=seqmax;i++)if(tokens[i])dprintf(2,"TOKENS %lu %lu\n",i,tokens[i]);
}
"""
end=source.index('\nLEAN_EXPORT',m.end())
instrumented=out/'observed.c';instrumented.write_text(pre+source[:m.end()]+body+source[end:])
obj=out/'observed.o'
argv=shlex.split(json.loads(Path(str(ir)+'.o.export.trace').read_text())['log'][0]['message'][3:])
argv[argv.index(str(ir))]=str(instrumented);argv[argv.index('-o')+1]=str(obj)
call(argv)
runner=out/'observed'
call(['lake','env','leanc','-o',runner,bench/'runner.o',obj,libs/'liblean_x2dwebp_Bench.a',libs/'liblean_x2dwebp_LeanWebP.a',bench/'libwebpdecoder.a'])
def observe(argv):
    r=call(argv,capture_output=True)
    vals={};bins={'PIXELS':{},'TOKENS':{}}
    for l in r.stderr.decode().splitlines():
        kind,*nums=l.split()
        if kind=='TOTAL': vals.update(zip(['refresh','reuse','stores','shared'],map(int,nums),strict=True))
        else: bins[kind][int(nums[0])]=int(nums[1])
    vals.update(pixel_lengths=bins['PIXELS'],tokens_per_span=bins['TOKENS'])
    assert sum(bins['PIXELS'].values())==sum(bins['TOKENS'].values())==vals['refresh']
    assert sum(k*v for k,v in bins['TOKENS'].items())==vals['refresh']+vals['reuse']
    return vals,r.stdout
events={};validation=json.loads((root/'bench/evidence/w19/validation.json').read_text())
for im in json.loads((root/'bench/manifest.json').read_text())['images']:
    if im['split']!='dev' or im['expected']!='decoded':continue
    f=im['file'];ev,pam=observe([runner,'head','pixels',f])
    assert hashlib.sha256(pam).hexdigest()==validation[f]['pam_sha256']
    events[f]=ev
save('events',events)
ctest=out/'test.c';test=out/'test'
call(['lake','env','lean','-c',ctest,'Tests/MachinePrepared.lean'])
call(['lake','env','leanc','-O3','-o',test,ctest,obj,libs/'liblean_x2dwebp_LeanWebP.a'])
ownership={mode:observe([test,mode,'29'])[0] for mode in ['unique','aliased']}
save('ownership',ownership)
assert ownership['unique']['stores']==ownership['aliased']['stores']==15
assert ownership['aliased']['shared']==1 and ownership['unique']['shared']==0,ownership
