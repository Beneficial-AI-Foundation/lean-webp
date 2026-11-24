"""Record W13 builder occupancy in a separate release object and check every profiled PAM."""
from pathlib import Path
import re, hashlib, json, shlex, subprocess
root = Path.cwd()
folder = root/'build/w13-stage'
folder.mkdir(exist_ok=True)
ir = root/'.lake/build/ir/LeanWebP/Decoder/Fast/FusedBuilder.c'
source = ir.read_text()
# The census borrows the live arrays. It never increments a Lean reference count.
helper = '''
extern int dprintf(int, const char *, ...);
static void stage(lean_object *zeros, lean_object *buckets) {
    size_t used = 0, cap = 0, active = 0;
    for (size_t j = 0; j < lean_array_size(buckets); ++j) {
        lean_object *bucket = lean_array_get_core(buckets, j);
        used += lean_array_size(bucket);
        cap += lean_array_capacity(bucket);
        active += lean_array_size(bucket) != 0;
    }
    dprintf(2, "scan %zu %zu %zu %zu %zu\\n", lean_unbox(zeros), used, cap, active, lean_array_capacity(buckets));
}
'''
instrument = source.replace('#include <lean/lean.h>', '#include <lean/lean.h>\n'+helper)
before_count = r'(?m)^(v_counts_\d+_ = \w+FusedBuilder_countsFromBuckets___redArg\((\w+), (\w+)\);)$'
instrument,n = re.subn(before_count,r'stage(\2, \3);\n\1',instrument)
assert n == 1
after_flatten = r'(?m)^((\w+) = \w+FusedBuilder_flatten___redArg\(v_snd_\w+, \w+\);)$'
instrument,n = re.subn(after_flatten,r'\1\ndprintf(2,"flat %zu %zu\\n",lean_array_size(\2),lean_array_capacity(\2));',instrument)
assert n == 1
cfile, obj = folder/'instrument.c', folder/'instrument.o'
cfile.write_text(instrument)
cmd = shlex.split(json.loads(Path(str(ir)+'.o.export.trace').read_text())['log'][0]['message'][3:])
cmd[cmd.index(str(ir))] = str(cfile)
cmd[cmd.index('-o')+1] = str(obj)
subprocess.run(cmd,check=True)
tools,libs = root/'tools/bench-build',root/'.lake/build/lib'
binary=folder/'runner'
subprocess.run(['lake','env','leanc','-o',binary,tools/'runner.o',obj,libs/'liblean_x2dwebp_Bench.a',
                libs/'liblean_x2dwebp_LeanWebP.a',tools/'libwebpdecoder.a'],check=True)
valid = json.loads((root/'bench/evidence/w12/validation.json').read_text())
rows={}
for image in json.loads((root/'bench/manifest.json').read_text())['images']:
    if image['split']!='dev' or image['expected']!='decoded':
        continue
    path=image['file']
    result=subprocess.run([binary,'head','pixels',path],check=True,capture_output=True)
    assert hashlib.sha256(result.stdout).hexdigest()==valid[path]['pam_sha256']
    calls=[]
    for line in result.stderr.decode().splitlines():
        kind,*values=line.split()
        if kind=='scan':
            z,k,cap,active,outer=map(int,values)
            assert outer==16
            calls.append(dict(alphabet=z+k,zero=z,used=k,bucket_capacity=cap,active=active,outer_capacity=outer))
        else:
            assert kind=='flat'
            k,cap=map(int,values)
            assert k==calls[-1]['used']
            calls[-1]['output_capacity']=cap
    assert all('output_capacity' in c for c in calls)
    rows[path]=calls
(folder/'staging.json').write_text(json.dumps(rows,indent=2,sort_keys=True)+'\n')
print('Nine development PAMs verified. Release C SHA256',hashlib.sha256(ir.read_bytes()).hexdigest())
