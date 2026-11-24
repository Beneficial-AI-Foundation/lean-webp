"""Retain emitted C, linked-symbol sizes and selected machine-code kernels."""
import gzip,json,subprocess,hashlib
from pathlib import Path
r=Path(__file__).resolve().parent;e=r/'evidence/generated';e.mkdir(exist_ok=True)
out={}
for arm,folder in [('control','../w21-arms/combined-src'),('direct','direct-src'),('descriptors','descriptors-src'),('both','both-src')]:
 runner=(r.parent/'w21-runner') if arm=='control' else r/'bin'/arm/'runner'
 names=subprocess.check_output(['nm','-S','--defined-only',runner],text=True)
 selected={z[3]:int(z[1],16) for row in names.splitlines() if len(z:=row.split())==4 and z[2] in ['t','T'] and any(s in z[3] for s in ['Lookup8_emitCode','Lookup8_makeTree','Lookup8_emitTree','Lookup8_build___','StreamBuckets_appendRange','StreamBuckets_run___','Fast_FusedBuilder_scan','StreamedDescriptors_wordLoop','StreamedDescriptors_body','LengthReservoir_wordLoop'])}
 out[arm]={'runner':hashlib.sha256(runner.read_bytes()).hexdigest(),'text_symbols':selected}
 ir=r/folder/'.lake/build/ir/LeanWebP/Decoder'
 for rel in ['Lookup8','Fast/FusedBuilder','Fast/LengthReservoir','Fast/StreamedDescriptors','Fast/StreamBuckets']:
  c=ir/(rel+'.c')
  if c.exists():(e/(arm+'-'+rel.split('/')[-1]+'.c.gz')).write_bytes(gzip.compress(c.read_bytes(),mtime=0))
 for name,size in selected.items():
  if size>=160 and ('Lookup8_emitCode' in name or 'StreamedDescriptors_body' in name or 'Fast_FusedBuilder_scan' in name):
   s=subprocess.check_output(['objdump','-d','--disassemble='+name,runner])
   (e/(arm+'-'+name+'.asm.gz')).write_bytes(gzip.compress(s,mtime=0))
 assert not any('Lookup8_makeTree' in name or 'Lookup8_emitTree' in name for name in names.splitlines())
(e/'symbols.json').write_text(json.dumps(out,indent=2)+'\n')
