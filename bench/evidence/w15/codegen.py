"""Count P11 outcomes in a separate instrumented copy of the released pixel loop."""
import hashlib
import json
from pathlib import Path
import re
import shlex
import subprocess

root = Path.cwd()
output = root / 'build/w15-inspect'
output.mkdir(exist_ok=True)
ir = root / '.lake/build/ir/LeanWebP/Decoder/Fast/LookupPixels.c'
src = ir.read_text()
m = re.search(r'^LEAN_EXPORT lean_object\* (\w+LookupPixels_loop)\([^;\n]+?\)\{\n(.*?)\n\}\nLEAN_EXPORT',
              src, re.M | re.S)
hot = m[2]
# All misses in the inlined transaction jump to one label. Its first action
# decodes green with v_r, the loop's original reader. Inspect the five edges
# in emitted order: window check, then alpha, blue, red and green.
slow = re.search(r'(?m)^(v___jp_\d+_):\n\{\n[^\n]*v_green_[^\n]*\n', hot)[1]
fast, replay = hot.split(slow + ':', 1)
assert re.search(r'Lookup8_decode___redArg\([^;]+v_green_\d+_, v_r_\d+_\)', replay)
edges = ['short_window','alpha_miss','blue_miss','red_miss','green_miss_or_nonliteral']
names = ['literal_hit', *edges]
assert fast.count('goto '+slow+';') == len(edges)
events = iter(edges)
instrumented = re.sub('goto '+slow+';', lambda m: '++'+next(events)+';\n'+m[0], fast)
instrumented, n = re.subn(r'(?m)^(v_argb_\d+_ = lean_uint32_lor\()',r'++literal_hit;\n\1',instrumented)
assert n == 1
facts = dict(c_sha256=hashlib.sha256(ir.read_bytes()).hexdigest(),
             object_sha256=hashlib.sha256(Path(str(ir)+'.o.export').read_bytes()).hexdigest(),
             byte_loads=fast.count('lean_byte_array_fget('), word_shifts=fast.count('lean_uint64_shift_right('),
             cursor_advances=fast.count('Lookup8_advance___redArg('),
             loop_back_edges=hot.count('goto _start;'), direct_self_calls=hot.count(m[1]+'('),
             replay_edges=len(edges), slow_green_starts_at_original_cursor=True)
assert facts['byte_loads']==5 and facts['cursor_advances']==1 and facts['direct_self_calls']==0
helper='extern int dprintf(int,const char*,...);\nstatic unsigned long '+','.join(names)+';\n'
helper+='__attribute__((destructor)) static void dump(void) { dprintf(2,"'+','.join(['%lu']*len(names))+'\\n",'+','.join(names)+'); }\n'
cfile=output/'instrument.c'
cfile.write_text(helper+src[:m.start(2)]+instrumented+slow+':'+replay+src[m.end(2):])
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
validation=json.loads((root/'bench/evidence/w14/validation.json').read_text())
counts={}
for image in manifest:
    if image['split']!='dev' or image['expected']!='decoded':
        continue
    file=image['file']
    result=subprocess.run([runner,'head','pixels',file],capture_output=True,check=True)
    assert hashlib.sha256(result.stdout).hexdigest()==validation[file]['pam_sha256']
    counts[file]=dict(zip(names,map(int,result.stderr.decode().strip().split(',')),strict=True))
(output/'events.json').write_text(json.dumps(counts,indent=2,sort_keys=True)+'\n')
(output/'codegen.json').write_text(json.dumps(facts,indent=2)+'\n')
print('Verified release C shape and instrumented public PAMs for all nine development images.')
