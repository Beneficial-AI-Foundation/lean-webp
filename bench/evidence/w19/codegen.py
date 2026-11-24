"""Instrument actual release callsites in separately compiled, untimed objects."""
import hashlib,json,re,shlex,subprocess
from pathlib import Path
root=Path.cwd()
out=root/'build/w19-inspect'
out.mkdir(exist_ok=True)
ir=root/'.lake/build/ir/LeanWebP/Decoder'
modules={'prepared':'Fast/PreparedKernel','burst':'Fast/LiteralBurst','subimage':'Fast/SubimageWord','wide':'WideSymbol'}
facts={}; cs=[]; labels=[]
for label,module in modules.items():
    p=ir/(module+'.c'); release=p.read_text()
    counters={}
    def entry(suffix,counter):
        global src
        search=r'(?m)^(LEAN_EXPORT lean_object\* \w+_'+suffix+r'\([^;\n]*\)\{\n)'
        src,n=re.subn(search,lambda m:m[1]+'++'+label+'_'+counter+';\n',src)
        assert n==1,(module,counter,n)
        counters[counter]=n
    def calls(suffix,counter):
        global src
        src,n=re.subn(r'(?m)^(\w+ = \w+_'+suffix+r'\()',lambda m:'++'+label+'_'+counter+';\n'+m[1],src)
        assert n,(module,counter)
        counters[counter]=n
    src=release
    if label!='wide':
        calls('WideSymbol_resolve___redArg','word_reads')
    if label=='prepared':
        entry('PreparedKernel_firstAt___redArg','first_unread')
        calls('WideSymbol_fresh___redArg','fresh_reads')
    if label=='burst':
        entry('LiteralBurst_resumeAt___redArg','first_unread')
        calls('WideSymbol_fresh___redArg','fresh_reads')
    if label=='subimage':
        entry('SubimageWord_loop','activated_subimages')
    if label=='wide':
        entry('WideSymbol_scan___redArg','depth9_entries')
        entry('WideSymbol_resolve___redArg','total_word_reads')
    names=[label+'_'+key for key in counters]
    labels+=names
    src='extern int dprintf(int,const char*,...);\nstatic unsigned long '+','.join(names)+';\n'+src
    src+='\n__attribute__((destructor)) static void print_'+label+'(void){\n'
    src+='\n'.join('dprintf(2,"'+k+' %lu\\n",'+k+');' for k in names)+'}\n'
    c=out/(label+'.c');o=out/(label+'.o');c.write_text(src)
    args=shlex.split(json.loads(Path(str(p)+'.o.export.trace').read_text())['log'][0]['message'][3:])
    args[args.index(str(p))]=str(c);args[args.index('-o')+1]=str(o);subprocess.run(args,check=True);cs.append(o)
    facts[label]=dict(module=module,sha256=hashlib.sha256(p.read_bytes()).hexdigest(),call_sites=counters,tail_backedges=release.count('goto _start;'))
    for name,suffix in {'wide':'WideSymbol_scan___redArg','subimage':'SubimageWord_loop','burst':'LiteralBurst_span','prepared':'PreparedKernel_go'}.items():
        if label==name:
            blocks=re.findall(r'(?m)^LEAN_EXPORT lean_object\* (\w*'+suffix+r'(?:___redArg)?)\(([^;\n]*)\)\{\n(.+?)\n\}\nLEAN_EXPORT',release,re.S)
            facts[label]['workers']=[dict(name=fn,signature=sig,backedges=body.count('goto _start;'),closure_calls=body.count('lean_apply_'),word_copy_calls=body.count('WordCopy_copy___redArg(')) for fn,sig,body in blocks]
lib=root/'.lake/build/lib'
tools=root/'tools/bench-build'
runner=out/'runner'
subprocess.run(['lake','env','leanc','-o',runner,tools/'runner.o',*cs,lib/'liblean_x2dwebp_Bench.a',lib/'liblean_x2dwebp_LeanWebP.a',tools/'libwebpdecoder.a'],check=True)
seen={};expected=json.loads((root/'bench/evidence/w18/validation.json').read_text())
for im in json.loads((root/'bench/manifest.json').read_text())['images']:
    if im['expected']!='decoded' or im['split']!='dev':continue
    f=im['file']
    r=subprocess.run([runner,'head','pixels',f],capture_output=True,check=True)
    assert hashlib.sha256(r.stdout).hexdigest()==expected[f]['pam_sha256']
    seen[f]={k:int(v) for k,v in (s.split() for s in r.stderr.decode().splitlines())}
    assert set(seen[f])==set(labels)
for file,data in [('events',seen),('codegen',facts)]:
    (out/(file+'.json')).write_text(json.dumps(data,sort_keys=True,indent=2)+'\n')
