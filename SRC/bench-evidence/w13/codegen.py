from pathlib import Path
import hashlib, json, subprocess, re
folder = Path('build/w13-stage')
folder.mkdir(exist_ok=True)
ir = Path('.lake/build/ir/LeanWebP/Decoder/Fast/FusedBuilder.c')
s=ir.read_text()
def body(name):
    pattern=r'LEAN_EXPORT lean_object\* (\w+FusedBuilder_'+name+r')\(lean_object\* v_[^\n]+?\)\{\n(.*?)\n\}\nLEAN_EXPORT'
    return re.search(pattern,s,re.S)[2]
scan=body('scan'); flatten=body('flatten___redArg'); build=body('build')
assert scan.count('goto _start;')==2
assert 'FusedBuilder_scan(' not in scan and 'lean_array_fget_borrowed' in scan
assert build.count('FusedBuilder_scan(')==1 and build.index('PrefixCode_kraftWalk')<build.index('FusedBuilder_flatten___redArg')
assert 'FusedBuilder_collect' not in scan+build and 'FusedBuilder_flatten___redArg' in flatten
assert 'l_Array_append___redArg' in flatten
(folder/'codegen.json').write_text(json.dumps(dict(
    release_c_sha256=hashlib.sha256(ir.read_bytes()).hexdigest(),
    object_sha256=hashlib.sha256(Path(str(ir)+'.o.export').read_bytes()).hexdigest(),
    tail_back_edges=scan.count('goto _start;'),self_calls=scan.count('FusedBuilder_scan('),
    top_level_scan_calls=build.count('FusedBuilder_scan('),kraft_before_flatten=True,
    proof_collection_called=False),indent=2)+'\n')
runner='tools/bench-build/runner'
with (folder/'array-runtime.txt').open('w') as out:
    for name in ['lean_array_push','lean_copy_expand_array','l_Array_append___redArg']:
        args=['objdump','-d','--disassemble='+name,runner]
        print(' '.join(args),file=out,flush=True)
        subprocess.run(args,stdout=out,check=True)
