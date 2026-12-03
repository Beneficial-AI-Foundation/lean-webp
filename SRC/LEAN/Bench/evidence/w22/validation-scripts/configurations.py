"""Exercise every manifest configuration and W21's generated boundary cases on all W22 arms."""
import json
from pathlib import Path
import subprocess
import shutil
base=Path.cwd()
p=base/'build/probes/w22-arms'
out=p/'evidence'
fixture=[i['file'] for i in json.loads(Path('bench/manifest.json').read_text())['images']]
edge=sorted(str(q) for q in Path('build/w21-boundaries').glob('*.webp'))
assert len(fixture)==28 and len(edge)==87
for arm in ['direct','descriptors','both']:
    src=p/(arm+'-src')
    c=base/'build/w22-tools'/(arm+'-configs.c')
    binary=c.with_suffix('')
    local=src/'PublicConfigurations.lean'
    shutil.copyfile(base/'build/w22-tools/PublicConfigurations.lean',local)
    subprocess.run(['lake','env','lean','-c',c,local],cwd=src,check=True)
    subprocess.run(['lake','env','leanc','-O3','-o',binary,c,'.lake/build/lib/liblean_x2dwebp_LeanWebP.a'],cwd=src,check=True)
    for pool,files in [('manifest',fixture),('boundaries',edge)]:
        result=subprocess.run([binary,*files],cwd=base,check=True,capture_output=True,text=True)
        assert len(result.stdout.splitlines())==5*len(files)
        (out/(arm+'-'+pool+'-configs.log')).write_text(result.stdout)
        print(arm,pool,5*len(files),flush=True)
