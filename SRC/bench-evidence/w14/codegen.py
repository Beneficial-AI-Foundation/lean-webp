"""Inspect the release IR and count real prefix-decoder events in an untimed separate link."""
import hashlib
import json
from pathlib import Path
import re
import shlex
import subprocess

root = Path.cwd()
output = root/'build/w14-inspect'
output.mkdir(exist_ok=True)
ir = root/'.lake/build/ir/LeanWebP/Decoder/Fast/LengthReservoir.c'
s = ir.read_text()
def extract(suffix):
    return re.search(r'LEAN_EXPORT lean_object\* (\w+LengthReservoir_'+suffix+r')\(lean_object\* v_[^\n]*?\)\{\n(.*?)\n\}\nLEAN_EXPORT',s,re.S)
loop = extract('wordLoop___redArg')
body = extract('body')
hot = loop[2]
gate = body[2]
assert 'uint64_t v_word_' in loop[0].splitlines()[0]
assert loop[1]+'(' not in hot and 'lean_array_fset(' in hot
assert 'Lookup8_scanKey___redArg' in hot and 'Lookup8_prepare' not in hot
assert gate.index('lean_nat_dec_le') < gate.index('lean_mk_array(') < gate.index('LengthReservoir_wordLoop___redArg')
keys = dict(literals=r'\w+ = lean_array_fset\(', repeats=r'v_last_\d+_ = lean_nat_add\(',
            refills=r'v_base_\d+_ = v_cur_',short_tail=r'\w+ = \w+LengthReservoir_slow\([^;]+v_cur_',
            canonical_miss=r'\w+ = \w+LengthReservoir_slow\([^;]+v___x_\d+_, v_v_')
for name,rule in keys.items():
    hot,n = re.subn('(?m)^('+rule+')',r'++'+name+r';\n\1',hot)
    assert n==1,(name,n)
gates=dict(reservoir_entries=r'(\w+ = lean_mk_array\()',scalar_entries=r'(\w+ = \w+LengthReservoir_originalBody\()')
for name,rule in gates.items():
    gate,n = re.subn('(?m)^'+rule,r'++'+name+r';\n\1',gate)
    assert n==(2 if name=='scalar_entries' else 1),(name,n)
names=[*keys,*gates]
helper='extern int dprintf(int,const char*,...);\n'+'static unsigned long '+','.join(names)+';\n'
helper+='__attribute__((destructor)) static void dump(void) { dprintf(2,"'+','.join(['%lu']*len(names))+'\\n",'+','.join(names)+'); }\n'
instrument=s[:loop.start(2)]+hot+s[loop.end(2):body.start(2)]+gate+s[body.end(2):]
cfile=output/'instrument.c'
cfile.write_text(helper+instrument)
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
validation=json.loads((root/'bench/evidence/w13/validation.json').read_text())
events={}
for image in manifest:
    if image['split']!='dev' or image['expected']!='decoded':
        continue
    file=image['file']
    result=subprocess.run([runner,'head','pixels',file],capture_output=True,check=True)
    assert hashlib.sha256(result.stdout).hexdigest()==validation[file]['pam_sha256']
    events[file]=dict(zip(names,map(int,result.stderr.decode().strip().split(',')),strict=True))
(output/'events.json').write_text(json.dumps(events,indent=2,sort_keys=True)+'\n')
(output/'codegen.json').write_text(json.dumps(dict(c_sha256=hashlib.sha256(ir.read_bytes()).hexdigest(),
    object_sha256=hashlib.sha256(Path(str(ir)+'.o.export').read_bytes()).hexdigest(),signature=loop[0].splitlines()[0],
    back_edges=loop[2].count('goto _start;'),direct_self_calls=loop[2].count(loop[1]+'('),in_place_literal=True,
    bounded_canonical_scan=True,table_construction=False,allocation_after_admission=True),indent=2)+'\n')
print('Verified release C shape and all nine separately instrumented public PAMs.')
