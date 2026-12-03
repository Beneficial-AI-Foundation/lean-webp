"""Count one verified public decode per development image in a separate generated-C object."""
import hashlib
import json
import re
import shlex
import subprocess
from pathlib import Path

root = Path.cwd()
output = root / 'build/w11-trace'
output.mkdir(exist_ok=True)
ir = root / '.lake/build/ir/LeanWebP/Decoder/Fast/PreparedKernel.c'
source = ir.read_text()
loop = re.search(r'LEAN_EXPORT lean_object\* (\w+PreparedKernel_go___redArg)\(lean_object\* v_[^\n]*?\)\{\n(.*?)\n\}\nLEAN_EXPORT', source, re.S)
body = loop[2]
signature = loop[0].splitlines()[0]
used = re.search(r'uint8_t (v_used_\d+_)', signature)[1]
events = {
    'literal': r'v_pixel_\d+_ = lean_uint32_lor',
    'cache': r'v_pixel_\d+_ = \w+ColorCache_lookup___redArg',
    'run': r'v_copied_\d+_ = \w+Lz77_copyRun',
    'miss': r'v___x_\d+_ = \w+Lookup8_decode___redArg\(v_b_\d+_, v_green_',
    'refill_used': r'v_base_\d+_ = v_cur_',
    'refill_miss': r'v_base_\d+_ = v_rr_',
    'scalar_tail': r'v___x_\d+_ = \w+MultiLookup_loop___redArg',
}
names = [*events, 'reuse', 'groups']
codegen = dict(c_sha256=hashlib.sha256(ir.read_bytes()).hexdigest(),
               object_sha256=hashlib.sha256(Path(str(ir)+'.o.export').read_bytes()).hexdigest(),
               loop_gotos=body.count('goto _start;'), recursive_calls=body.count(loop[1]+'('),
               borrowed_group_reads=len(re.findall(r'lean_array_fget_borrowed\(v_groups_', body)),
               signature=signature)
assert (codegen['loop_gotos'], codegen['recursive_calls'], codegen['borrowed_group_reads']) == (3, 0, 1)
(output/'codegen.json').write_text(json.dumps(codegen, indent=2)+'\n')

for name, pattern in events.items():
    body, count = re.subn('(?m)^('+pattern+')', r'++ev_'+name+r';\n\1', body)
    assert count == (2 if name=='scalar_tail' else 1), (name, count)

borrow = r'(?m)^((v___x_\d+_) = lean_array_fget_borrowed\(v_groups_\d+_, v_id_\d+_\);)'
instrument = rf'\1\nev_reuse += {used} != 0; ev_groups += prev_group != (uintptr_t)\2; prev_group=(uintptr_t)\2;'
body, count = re.subn(borrow, instrument, body)
assert count == 1
counters = '\n'.join('static unsigned long ev_'+name+';' for name in names)
spec = ','.join('%lu' for _ in names)
args = ','.join('ev_'+name for name in names)
header = f'#include <stdio.h>\n#include <stdint.h>\n{counters}\nstatic uintptr_t prev_group;\n'
header += f'__attribute__((destructor)) static void emit(void){{ fprintf(stderr,"{spec}\\n",{args});}}\n'
(output/'probe.c').write_text(header+source[:loop.start(2)]+body+source[loop.end(2):])

command = shlex.split(json.loads(Path(str(ir)+'.o.export.trace').read_text())['log'][0]['message'][3:])
include = command[command.index('-I')+1]
subprocess.run(['gcc','-O3','-std=gnu11','-Wno-attributes','-I',include,
                '-c',output/'probe.c','-o',output/'probe.o'],check=True)
tools = root/'tools/bench-build'
libs = root/'.lake/build/lib'
subprocess.run(['lake','env','leanc','-o',output/'runner',tools/'runner.o',output/'probe.o',
                libs/'liblean_x2dwebp_Bench.a',libs/'liblean_x2dwebp_LeanWebP.a',
                tools/'libwebpdecoder.a'],check=True)

expected = json.loads((root/'bench/evidence/w10b/validation.json').read_text())
result = {}
for image in json.loads((root/'bench/manifest.json').read_text())['images']:
    if image['split'] != 'dev' or image['expected'] != 'decoded':
        continue
    file = image['file']
    process = subprocess.run([output/'runner','head','pixels',file],capture_output=True,check=True)
    assert hashlib.sha256(process.stdout).hexdigest() == expected[file]['pam_sha256']
    result[file] = dict(zip(names,map(int,process.stderr.decode().strip().split(',')),strict=True))
(output/'events.json').write_text(json.dumps(result,indent=2)+'\n')
