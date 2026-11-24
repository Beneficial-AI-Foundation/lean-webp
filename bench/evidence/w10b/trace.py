"""Count each specialized post-copy branch in an untimed pixel-oracle executable."""
import hashlib
import json
import os
import re
import shlex
import subprocess
from pathlib import Path

os.sched_setaffinity(0, {2})
dest = Path('build/w10b-trace')
dest.mkdir(exist_ok=True)
modules = ['Pixels','LookupPixels','MultiLookup']
objects = []
symbols = {}
for index, name in enumerate(modules):
    orig = Path('.lake/build/ir/LeanWebP/Decoder/Fast')/(name+'.c')
    src = orig.read_text()
    pattern = (r'(?P<copy>v_copied_\d+_ = [\w]+Lz77_copyRun___redArg\([^;\n]*?, (?P<count>\w+)\);\n'
               r'lean_dec\(\w+\);\n(?P<zero>\w+) = lean_unsigned_to_nat\(0u\);\n'
               r'(?P<absent>\w+) = lean_nat_dec_eq\((?P<size>\w+), (?P=zero)\);\n)'
               r'(?P<test>if \((?P=absent) == 0\))')
    matches = list(re.finditer(pattern,src))
    assert len(matches)==1, name
    m = matches[0]
    tail = src[m.end():]
    forward, absent = tail.split('else\n{',1)
    absent = absent.split('goto _start;',1)[0]
    assert 'Pixels_insertRunWith' in forward and 'goto _start;' in forward
    assert 'insertRun' not in absent and 'v_cache_' not in absent
    symbols[name] = src[:m.start()].rsplit('LEAN_EXPORT ',1)[1].split('(',1)[0].split()[-1]
    src = src[:m.start()] + m['copy'] + f'count_run({index}, {m["absent"]}, lean_unbox({m["count"]}));\n' + m['test'] + tail
    c = dest/(name+'.c')
    c.write_text('extern void count_run(int,int,__SIZE_TYPE__);\n'+src)
    o = c.with_suffix('.o')
    args = shlex.split(json.loads(Path(str(orig)+'.o.export.trace').read_text())['log'][0]['message'])[1:]
    args[args.index('-o')+1] = str(o)
    args[args.index(str(orig.resolve()))] = str(c)
    subprocess.run(args,check=True)
    objects.append(o)
counts = dest/'counts.c'
counts.write_text('''#include <stdio.h>
#include <stddef.h>
static size_t runs[3][2], pixels[3][2];
void count_run(int path,int absent,size_t len) {
    runs[path][absent]++; pixels[path][absent]+=len;
}
__attribute__((destructor)) static void dump(void) {
    for(int p=0;p<3;p++) for(int a=0;a<2;a++)
        fprintf(stderr,"%d %d %zu %zu\\n",p,a,runs[p][a],pixels[p][a]);
}
''')
subprocess.run(['gcc','-O2','-c',counts,'-o',dest/'counts.o'],check=True)
runner = dest/'runner'
subprocess.run(['lake','env','leanc','-o',runner,'tools/bench-build/runner.o',*objects,dest/'counts.o',
                '.lake/build/lib/liblean_x2dwebp_Bench.a','.lake/build/lib/liblean_x2dwebp_LeanWebP.a',
                'tools/bench-build/libwebpdecoder.a'],check=True)
records = {}
oracle = json.loads(Path('bench/evidence/w10/validation.json').read_text())
for item in json.loads(Path('bench/manifest.json').read_text())['images']:
    if item['split']!='dev' or item['expected']!='decoded': continue
    file = item['file']
    result = subprocess.run([runner,'head','pixels',file],capture_output=True,check=True)
    assert hashlib.sha256(result.stdout).hexdigest()==oracle[file]['pam_sha256']
    record = {}
    for line in result.stderr.decode().splitlines():
        path,absent,runs,pixels = map(int,line.split())
        record.setdefault(modules[path],{})['absent' if absent else 'present']=dict(runs=runs,pixels=pixels)
    records[file] = record
(dest/'counts.json').write_text(json.dumps(dict(symbols=symbols,images=records,
                   runner_sha256=hashlib.sha256(runner.read_bytes()).hexdigest()),indent=2)+'\n')

# Dev-noise enters the prepared single-group path but has no copies. Exercise that
# path at its real setup thresholds, with a cursor exactly at the start of the run.
single = dest/'single.c'
subprocess.run(['lake','env','lean','-c',single,Path(__file__).with_name('SingleGroup.lean')],check=True)
subprocess.run(['lake','env','leanc','-o',dest/'single',single,*objects,dest/'counts.o',
                '.lake/build/lib/liblean_x2dwebp_LeanWebP.a'],check=True)
probe = subprocess.run([dest/'single'],check=True,capture_output=True,text=True)
counts = [[int(field) for field in line.split()] for line in probe.stderr.splitlines()]
assert [1,1,1,4] in counts and sum(row[2] for row in counts)==1
(dest/'single.json').write_text(json.dumps(dict(path='LookupPixels',absent_runs=1,skipped_pixels=4,
    output_suffix=[1,2,1,2],consumed_bits=0),indent=2)+'\n')
