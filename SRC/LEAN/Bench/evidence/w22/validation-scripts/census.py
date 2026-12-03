"""Unscored actual admission counts at the generated functions in a separate public link."""
import hashlib,json,re,subprocess
from pathlib import Path
r=Path(__file__).resolve().parent;src=r/'both-src';ir=src/'.lake/build/ir/LeanWebP/Decoder';tmp=r/'tmp/census';tmp.mkdir(exist_ok=True)
libs=src/'.lake/build/lib';tool=src/'tools/bench-build';objs=[]
prefix=subprocess.check_output(['lean','--print-prefix'],cwd=src,text=True).strip()
for name,suffix,k in [('Lookup8','Lookup8_prepare___redArg','tables'),('Fast/StreamedDescriptors','Fast_StreamedDescriptors_body','desc')]:
 c=(ir/(name+'.c')).read_text()
 m=re.search(r'(?m)^LEAN_EXPORT lean_object\* \w+'+suffix+r'\(([^\n]+?)\)\{\n',c)
 assert m,(name,suffix)
 ids=dict(re.findall(r'\b(v_(\w+?)_\d+_)\b',m[1]));ids={b:a for a,b in ids.items()}
 if k=='tables':
  step=f"all++; chosen+=({ids['groupCount']}==lean_box(1) && lean_obj_tag({ids['pc']})==1);"
 else:
  br=ids['r'];n=ids['n'];step=f"size_t pos=lean_unbox(lean_ctor_get({br},2)),start=lean_unbox(lean_ctor_get({br},0)),end=lean_unbox(lean_ctor_get({br},1)); all++; chosen+=(start+pos/8+7<end && lean_unbox({n})<=2328);"
 c=c[:m.end()]+'{'+step+'}\n'+c[m.end():]
 pre='#include <stdio.h>\nstatic unsigned all,chosen;\n__attribute__((destructor)) static void emit_counts(void){fprintf(stderr,"'+k+' %u %u\\n",all,chosen);}\n'
 f=tmp/(k+'.c');f.write_text(pre+c);o=tmp/(k+'.o')
 subprocess.run(['gcc','-O2','-std=gnu11','-Wno-attributes','-I',prefix+'/include','-c',f,'-o',o],check=True);objs.append(o)
subprocess.run(['lake','env','leanc','-o',tmp/'profile',tool/'runner.o',*objs,libs/'liblean_x2dwebp_Bench.a',libs/'liblean_x2dwebp_LeanWebP.a',tool/'libwebpdecoder.a'],cwd=src,check=True)
checks=json.load(open(r/'evidence/validation-both/validation.json'))
out={}
for img in json.load(open(src/'bench/manifest.json'))['images']:
 if img['expected']!='decoded' or img['split']!='dev':continue
 f=img['file'];a=subprocess.run([tmp/'profile','head','pixels',f],cwd=src,capture_output=True,check=True)
 assert hashlib.sha256(a.stdout).hexdigest()==checks[f]['pam_sha256']
 z={k:{'calls':int(c),'admitted':int(h)} for k,c,h in re.findall(r'^(tables|desc) (\d+) (\d+)$',a.stderr.decode(),re.M)};assert len(z)==2
 out[f]=z
(r/'evidence/census.json').write_text(json.dumps(out,indent=2)+'\n')
print(out)
