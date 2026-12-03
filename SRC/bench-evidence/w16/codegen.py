"""Count machine bursts and exclusive stores in a separate instrumented copy of the released pixel loop."""
import hashlib
import json
from pathlib import Path
import re
import shlex
import subprocess

root = Path.cwd()
output = root / 'build/w16-inspect'
output.mkdir(exist_ok=True)
ir = root / '.lake/build/ir/LeanWebP/Decoder/Fast/LiteralBurst.c'
src = ir.read_text()
m = re.search(r'^LEAN_EXPORT lean_object\* (\w+LiteralBurst_span___redArg)\(([^;\n]+?)\)\{\n(.*?)\n\}\nLEAN_EXPORT',
              src, re.M | re.S)
hot = m[3]
facts=dict(c_sha256=hashlib.sha256(ir.read_bytes()).hexdigest(),
           object_sha256=hashlib.sha256(Path(str(ir)+'.o.export').read_bytes()).hexdigest(),
           signature=m[2],machine_indices=m[2].count('size_t '), back_edges=hot.count('goto _start;'),
           direct_self_calls=hot.count(m[1]+'('),machine_byte_loads=hot.count('lean_byte_array_uget('),
           stores=hot.count('lean_array_uset('),exits=hot.count('return '))
assert (facts['machine_indices'],facts['back_edges'],facts['direct_self_calls'],facts['machine_byte_loads'],
        facts['stores'],facts['exits'])==(5,1,0,11,1,2)
# Declare counts before the backedge label so length persists across native hits.
body,n=re.subn(r'(?m)^(\w+ = lean_array_uset\((v_v_\d+_),)',r'++length; shared += !lean_is_exclusive(\2);\n\1',hot)
assert n==1
body='size_t length=0, shared=0;\n'+body.replace('return ',r'dprintf(2,"%zu %zu\n",length,shared);'+'\nreturn ')
cfile=output/'instrument.c'
cfile.write_text('extern int dprintf(int,const char*,...);\n'+src[:m.start(3)]+body+src[m.end(3):])
obj=output/'instrument.o'
command=shlex.split(json.loads(Path(str(ir)+'.o.export.trace').read_text())['log'][0]['message'][3:])
command[command.index(str(ir))]=str(cfile)
command[command.index('-o')+1]=str(obj)
subprocess.run(command,check=True)
tools=root/'tools/bench-build'
libs=root/'.lake/build/lib'
runner=output/'runner'
subprocess.run(['lake','env','leanc','-o',runner,tools/'runner.o',obj,libs/'liblean_x2dwebp_Bench.a',
                libs/'liblean_x2dwebp_LeanWebP.a',tools/'libwebpdecoder.a'],check=True)
manifest=json.loads((root/'bench/manifest.json').read_text())['images']
validation=json.loads((root/'bench/evidence/w15/validation.json').read_text())
counts={}
for image in manifest:
    if image['split']!='dev' or image['expected']!='decoded':
        continue
    file=image['file']
    result=subprocess.run([runner,'head','pixels',file],capture_output=True,check=True)
    assert hashlib.sha256(result.stdout).hexdigest()==validation[file]['pam_sha256']
    observations=[tuple(map(int,line.split())) for line in result.stderr.splitlines()]
    counts[file]=dict(lengths=[length for length,_ in observations],
                      shared_stores=sum(shared for _,shared in observations))
(output/'events.json').write_text(json.dumps(counts,indent=2,sort_keys=True)+'\n')
(output/'codegen.json').write_text(json.dumps(facts,indent=2)+'\n')
print('Verified release C shape and instrumented public PAMs for all nine development images.')
