"""Prepare validation commands for each W22 public arm and the compiled W22 source."""
from pathlib import Path
import shutil

repo=Path.cwd()
p=repo/'build/probes'
out=repo/'build/w22-tools'
arms=p/'w22-arms'
old=p/'prepared-setup'
for name in ['validate-arm.py','census.py','codegen.py','strict.sh','lsp-replay.py']:
    s=(old/name).read_text()
    if name=='census.py':s=s.replace("tool=r/'tools/bench-build'","tool=src/'tools/bench-build'").replace("r/'bench/manifest.json'","src/'bench/manifest.json'")
    if name=='codegen.py':
        s=s.replace("('control','base')","('control','../w21-arms/combined-src')").replace("runner=r/'bin'/arm/'runner'","runner=(r.parent/'w21-runner') if arm=='control' else r/'bin'/arm/'runner'")
        s=s.replace("for name in selected)","for name in names.splitlines())")
    if name=='lsp-replay.py':
        s=s.replace("src=r/'both-src'","src=r.parents[2]")
        s=s.replace("[(0,482),(3,209),(6,14)]","[(0,482),(3,209),(6,14)]")
    (arms/name).write_text(s)
(arms/'tmp').mkdir(exist_ok=True)
(arms/'evidence').mkdir(exist_ok=True)
orig=repo/'build/w21-tools/GreenBoundaries.lean'
shutil.copy2(orig,out/'PublicConfigurations.lean')
