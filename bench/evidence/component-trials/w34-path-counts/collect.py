#!/usr/bin/env python3
"""Collect W34 counters and compare diagnostic output sums with W24."""
import hashlib, json, pathlib, re, subprocess
ROOT=pathlib.Path(__file__).resolve().parents[4]
IMAGES=[('bench/corpus/dev-photo.webp',455),('bench/corpus/dev-tiled.webp',125)]
COUNTERS=['hit','miss_alpha','miss_blue','miss_red','miss_green','span_end','refill_checks','refill_success','refill_fallback']
PATTERN=re.compile(r'W34_COUNTS hit=(\d+) miss_alpha=(\d+) miss_blue=(\d+) miss_red=(\d+) miss_green=(\d+) span_end=(\d+) refill_checks=(\d+) refill_success=(\d+) refill_fallback=(\d+)')
def sha(p): return hashlib.sha256(pathlib.Path(p).read_bytes()).hexdigest()
def run(runner,image,reps):
 p=subprocess.run([str(runner),'head','time',image],cwd=ROOT,input=f'{reps}\n',text=True,capture_output=True,check=True)
 fields=p.stdout.split(); return p, int(fields[1])
def main():
 import argparse
 ap=argparse.ArgumentParser();ap.add_argument('--runner',type=pathlib.Path,required=True);ap.add_argument('--out',type=pathlib.Path,required=True);a=ap.parse_args()
 rows={}
 for image,reps in IMAGES:
  diag,diag_sum=run(a.runner.resolve(),image,reps)
  control,control_sum=run(ROOT/'tools/bench-build/runner',image,reps)
  assert diag_sum==control_sum,(image,diag_sum,control_sum)
  m=PATTERN.search(diag.stderr)
  assert m,diag.stderr
  counts=dict(zip(COUNTERS,map(int,m.groups())))
  rows[image]={'repetitions':reps,'decodes_including_warmup':reps+1,'counts':counts,
    'per_decode':{k:round(v/(reps+1),2) for k,v in counts.items()},
    'output_sum_matches_w24':True,'checksum_sum':diag_sum,'diagnostic_timing_line':diag.stdout.strip()}
 meta={'baseline_commit':subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip(),
  'decoder_source_sha256':sha(ROOT/'LeanWebP/Decoder/Fast/PreparedKernel.lean'),
  'manifest_sha256':sha(ROOT/'bench/manifest.json'),'diagnostic_runner_sha256':sha(a.runner),
  'instrumented_c_sha256':sha(a.runner.parent/'PreparedKernel.instrumented.c'),
  'gcc':subprocess.check_output(['gcc','--version'],text=True).splitlines()[0],
  'measurement':'Diagnostic counter totals; timing is intentionally not scored.', 'images':rows}
 a.out.parent.mkdir(parents=True,exist_ok=True);a.out.write_text(json.dumps(meta,indent=2,sort_keys=True)+'\n')
 print(json.dumps(rows,indent=2))
if __name__=='__main__':main()
