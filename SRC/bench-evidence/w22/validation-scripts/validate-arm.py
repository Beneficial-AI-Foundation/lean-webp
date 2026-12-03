"""Use the public runner for pixel comparisons and the corresponding CLI for rejections."""
import importlib.util,json,os,sys
from pathlib import Path
root=Path(__file__).resolve().parent
arm,check=sys.argv[1:]
src=root/{'direct':'direct-src','descriptors':'descriptors-src','both':'both-src'}[arm]
folder=root/'tmp'/('verify-'+arm+'-'+check)
folder.mkdir(exist_ok=True)
for name in ('bench','tools','tests'):
    if not (folder/name).exists():(folder/name).symlink_to(src/name,target_is_directory=True)
bin=folder/'.lake/build/bin'
bin.mkdir(exist_ok=True,parents=True)
cli=root/'bin'/arm/'webp-verify'
if not (bin/'webp-verify').exists():(bin/'webp-verify').symlink_to(cli)
if check=='manifest':
    os.chdir(folder)
    sys.path.insert(0,str(src/'bench'))
    import run
    run.RUNNER=root/'bin'/arm/'runner'
    dest=root/'evidence'/('validation-'+arm)
    dest.mkdir(exist_ok=True)
    run.validate(json.loads(run.MANIFEST.read_text())['images'],dest)
    print(len(json.loads((dest/'validation.json').read_text())),'manifest records')
elif check=='seeded':
    script=src/'scripts/check-conformance.py'
    spec=importlib.util.spec_from_file_location('conformance',script)
    module=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    module.VERIFY=cli
    sys.argv=[str(script),'--count','1000','--size','96','--seed','1']
    sys.exit(module.main())
else:raise ValueError(check)
