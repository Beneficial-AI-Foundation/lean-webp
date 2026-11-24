#!/usr/bin/env python3
"""Capture source-line perf samples from the accepted public decoder runner."""
import argparse, collections, datetime, json, os, pathlib, re, shutil, signal, subprocess, tempfile

ROOT = pathlib.Path(__file__).resolve().parents[4]

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--runner', type=pathlib.Path, default=ROOT/'tools/bench-build/runner')
    ap.add_argument('--image', action='append', required=True)
    ap.add_argument('--reps', action='append', type=int, required=True)
    ap.add_argument('--out', type=pathlib.Path, required=True)
    args = ap.parse_args()
    if len(args.image) != len(args.reps): ap.error('one --reps is required per --image')
    out = args.out.resolve(); out.mkdir(parents=True, exist_ok=False)
    env = os.environ.copy()
    if subprocess.run(['perf','--version'], env=env, capture_output=True).returncode:
        env['LD_PRELOAD'] = 'libtinfo.so.6'
    meta = {'utc': datetime.datetime.now(datetime.timezone.utc).isoformat(),
            'runner': str(args.runner.resolve()), 'runner_sha256': __import__('hashlib').sha256(args.runner.read_bytes()).hexdigest(),
            'git_head': subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip(),
            'git_status': subprocess.check_output(['git','status','--porcelain'],cwd=ROOT,text=True).strip(),
            'uname': subprocess.check_output(['uname','-a'],text=True).strip(), 'perf': subprocess.check_output(['perf','--version'],env=env,text=True).strip(),
            'perf_env_preload': env.get('LD_PRELOAD',''), 'images': {}}
    for image, reps in zip(args.image,args.reps):
        img = (ROOT/image).resolve(); stem=img.stem
        with tempfile.TemporaryDirectory() as tmp:
            ctl_r,ctl_w=os.pipe(); ack_r,ack_w=os.pipe(); data=pathlib.Path(tmp)/'perf.data'
            worker=subprocess.Popen([str(args.runner.resolve()),'head','time',str(img)],stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True)
            if not worker.stdin or not worker.stdout: raise RuntimeError('worker pipes unavailable')
            worker.stdin.write('1\n'); worker.stdin.flush(); warm=worker.stdout.readline()
            if not warm: raise RuntimeError('warmup failed')
            cmd=['perf','record','-q','-D','-1',f'--control=fd:{ctl_r},{ack_w}','-e','cpu-clock:u','-F','997','--call-graph','fp','-o',str(data),'-p',str(worker.pid)]
            with subprocess.Popen(cmd,env=env,pass_fds=(ctl_r,ack_w)) as perf:
                os.close(ctl_r); os.close(ack_w)
                with os.fdopen(ctl_w,'wb',buffering=0) as ctl, os.fdopen(ack_r,'rb',buffering=0) as ack:
                    ctl.write(b'enable\n')
                    if b'ack' not in ack.readline(): raise RuntimeError('perf enable failed')
                    worker.stdin.write(f'{reps}\n'); worker.stdin.flush(); timing=worker.stdout.readline()
                    ctl.write(b'disable\n')
                    if b'ack' not in ack.readline() or not timing: raise RuntimeError('sample batch failed')
                    perf.send_signal(signal.SIGINT)
                    if perf.wait() not in (0,-signal.SIGINT): raise RuntimeError('perf record failed')
            worker.stdin.close()
            if worker.wait(): raise RuntimeError('runner failed')
            raw=subprocess.check_output(['perf','script','-i',str(data),'-F','ip,dsoff,sym,dso,callindent'],env=env,text=True,stderr=subprocess.PIPE)
            (out/f'{stem}.perf-script.txt').write_text(raw)
            shutil.copyfile(data,out/f'{stem}.perf.data')
            offsets=[]
            for block in raw.split('\n\n'):
                for line in block.splitlines():
                    m=re.match(r'\s*([0-9a-f]+) (.+?) \((.+?)\+0x([0-9a-f]+)\)$',line)
                    if not m: continue
                    if 'PreparedKernel_go___redArg' in m[2]: offsets.append(int(m[4],16)+0x10000)
                    break
            resolved=subprocess.check_output(['addr2line','-e',str(args.runner.resolve()),'-f','-C',*[hex(x) for x in offsets]],text=True).splitlines() if offsets else []
            counts=collections.Counter()
            for function,loc in zip(resolved[::2],resolved[1::2]): counts[f'{function} | {loc}']+=1
            meta['images'][image]={'reps':reps,'timing_line':timing.strip(),'prepared_go_leaf_samples':len(offsets),'source_lines':dict(counts.most_common())}
    meta['command']=['python3','-I',str(pathlib.Path(__file__).resolve()),'--runner',str(args.runner.resolve()), *sum((['--image',i,'--reps',str(r)] for i,r in zip(args.image,args.reps)),[]),'--out',str(out)]
    (out/'metadata.json').write_text(json.dumps(meta,indent=2,sort_keys=True)+'\n')
    print(json.dumps({i:v['source_lines'] for i,v in meta['images'].items()},indent=2))

if __name__=='__main__': main()
