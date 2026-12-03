"""Trace actual forms and alphabet sizes in one separate, PAM-verified public decode."""
from collections import Counter, defaultdict
import hashlib
import json
from pathlib import Path
import re
import shlex
import subprocess

root = Path.cwd()
folder = root/'build/w12-header-trace'
folder.mkdir(exist_ok=True)
ir = root/'.lake/build/ir/LeanWebP/Decoder/Fast/CodeLengths.c'
simple = ir.with_name('SimpleCode.c')
source = ir.read_text()
counts = {}
for function in ('readPrefixCode','readSimple'):
    pattern = rf'(LEAN_EXPORT lean_object\* \w+_CodeLengths_{function}\(lean_object\* \w+, lean_object\* (\w+), lean_object\* \w+\)\{{)'
    source,n = re.subn(pattern, r'\1\ndprintf(2,"'+function+r' %zu\\n",lean_unbox(\2));',source)
    assert n == 1
pair = r'(?m)^(\w+ = \w+_SimpleCode_pair\((\w+), (\w+), (\w+)\);)$'
source,n = re.subn(pair,r'dprintf(2,"pair %zu %zu %zu\\n",lean_unbox(\2),lean_unbox(\3),lean_unbox(\4));\n\1',source)
assert n == 1
instrument = folder/'CodeLengths.c'
instrument.write_text('extern int dprintf(int, const char *, ...);\n'+source)
obj = folder/'CodeLengths.o'
cmd = shlex.split(json.loads(Path(str(ir)+'.o.export.trace').read_text())['log'][0]['message'][3:])
cmd[cmd.index(str(ir))] = str(instrument)
cmd[cmd.index('-o')+1] = str(obj)
subprocess.run(cmd, check=True)
tools = root/'tools/bench-build'
libs = root/'.lake/build/lib'
binary = folder/'runner'
subprocess.run(['lake','env','leanc','-o',binary,tools/'runner.o',obj,
                libs/'liblean_x2dwebp_Bench.a',libs/'liblean_x2dwebp_LeanWebP.a',
                tools/'libwebpdecoder.a'],check=True)
valid = json.loads((root/'bench/evidence/w11/validation.json').read_text())
for image in json.loads((root/'bench/manifest.json').read_text())['images']:
    if image['split']!='dev' or image['expected']!='decoded':
        continue
    file = image['file']
    result = subprocess.run([binary,'head','pixels',file],capture_output=True,check=True)
    assert hashlib.sha256(result.stdout).hexdigest() == valid[file]['pam_sha256']
    by_size = defaultdict(Counter)
    for line in result.stderr.decode().splitlines():
        label, alphabet, *names = line.split()
        n = int(alphabet)
        if label == 'readPrefixCode':
            by_size[n]['normal'] += 1
        elif label == 'readSimple':
            by_size[n]['normal'] -= 1
            by_size[n]['single'] += 1
        else:
            assert label == 'pair' and len(names)==2
            by_size[n]['single'] -= 1
            by_size[n]['duplicate' if names[0]==names[1] else 'pair'] += 1
    assert all(value>=0 for row in by_size.values() for value in row.values())
    total = sum(by_size.values(),Counter())
    avoided = sum(n*(row['single']+row['duplicate']+row['pair']) for n,row in by_size.items())
    counts[file] = dict(forms=dict(total),avoided_length_entries=avoided,
                        by_alphabet={n:dict(v) for n,v in sorted(by_size.items())})
(folder/'headers.json').write_text(json.dumps(counts,indent=2,sort_keys=True)+'\n')
print('Release CodeLengths.c SHA-256',hashlib.sha256(ir.read_bytes()).hexdigest())
print('Release SimpleCode.c SHA-256',hashlib.sha256(simple.read_bytes()).hexdigest())
print('PAMs verified',len(counts))

# Compile a small ABI check using the actual release toolchain's headers.
abi = folder/'layout.c'
abi.write_text('#include <lean/lean.h>\n#include <stdio.h>\n'
               'int main(void){printf("word=%zu array_header=%zu constructor_header=%zu\\n",'
               'sizeof(void*),sizeof(lean_array_object),sizeof(lean_ctor_object));}\n')
prefix = subprocess.check_output(['lean','--print-prefix'],text=True).strip()
subprocess.run(['cc','-I',Path(prefix)/'include',abi,'-o',folder/'layout'],check=True)
layout = subprocess.check_output([folder/'layout'],text=True).strip()
assert layout == 'word=8 array_header=24 constructor_header=8'
print(layout)
release = simple.read_text()
def function(name):
    pattern = r'LEAN_EXPORT lean_object\* \w+_SimpleCode_'+name+r'\(lean_object\* v_[^\n]+?\)\{\n(.*?)\n\}\nLEAN_EXPORT'
    return re.search(pattern,release,re.S)[1]
histogram = function('counts')
two = function('pair')
assert 'lean_unsigned_to_nat(16u)' in histogram and histogram.count('lean_array_push(') == 16
assert 'lean_unsigned_to_nat(2u)' in two and two.count('lean_array_push(') == 4
assert two.count('lean_alloc_ctor(1, 2, 0)') == 2 and two.count('lean_alloc_ctor(0, 1, 0)') == 1
print('Release C reserves 16 histogram slots and two symbol slots; singleton has one field, canonical form two.')
