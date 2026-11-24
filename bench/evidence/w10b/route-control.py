"""Build the dispatch-only control using the W10b code with W10's forward scan."""
import hashlib
import io
import json
from pathlib import Path
import subprocess
import tarfile
import tempfile

head = 'e96c6413c458ce64540e8341b51791d9c4b74d62'
root = Path.cwd()
output = root / 'build/w10b-route'
output.mkdir(exist_ok=True)
files = ['lean-toolchain', 'lakefile.toml', 'lake-manifest.json', 'LeanWebP.lean',
         'LeanWebP', 'Bench', 'Cli', 'Tests']
with tempfile.TemporaryDirectory(dir=root / 'build') as temporary:
    trial = Path(temporary)
    archive = subprocess.check_output(['git', 'archive', head, *files])
    with tarfile.open(fileobj=io.BytesIO(archive)) as tar:
        tar.extractall(trial, filter='data')
    path = trial / 'LeanWebP/Decoder/Fast/Pixels.lean'
    src = path.read_text()
    guard = 'if size = 0 then cache else insertRunWith Fast.ColorCache.insert'
    assert src.count(guard) == 1
    src = src.replace(guard, 'insertRunWith Fast.ColorCache.insert')
    original = subprocess.check_output(['git', 'show', '2b49d0d:LeanWebP/Decoder/Fast/Pixels.lean'], text=True)
    start = 'theorem insertRun_eq_ref'
    end = '/-- Decode pixels'
    src = src[:src.index(start)] + original[original.index(start):original.index(end)] + src[src.index(end):]
    path.write_text(src)
    subprocess.run(['lake','build','LeanWebP:static','Bench:static','webp-test','webp-verify'], cwd=trial, check=True)
    subprocess.run([trial/'.lake/build/bin/webp-test'], check=True)
    libs = trial/'.lake/build/lib'
    runner = output/'runner'
    subprocess.run(['lake','env','leanc','-o',runner,root/'tools/bench-build/runner.o',
                    libs/'liblean_x2dwebp_Bench.a',libs/'liblean_x2dwebp_LeanWebP.a',
                    root/'tools/bench-build/libwebpdecoder.a'],cwd=trial,check=True)
    valid = {}
    for entry in json.loads(Path('bench/manifest.json').read_text())['images']:
        file = entry['file']
        if entry['expected'] == 'decoded':
            pam = subprocess.check_output([runner,'head','pixels',file])
            expected = json.loads(Path('bench/evidence/w10/validation.json').read_text())[file]['pam_sha256']
            assert hashlib.sha256(pam).hexdigest() == expected
            valid[file] = expected
        else:
            out = subprocess.run([trial/'.lake/build/bin/webp-verify','decode',file],capture_output=True,text=True)
            baseline = json.loads(Path('bench/evidence/w10/validation.json').read_text())[file]
            assert out.returncode == baseline['exit'] and out.stdout.strip()==baseline['decision']
            valid[file] = baseline
    (output/'validation.json').write_text(json.dumps(valid,indent=2,sort_keys=True)+'\n')
    (output/'identity.json').write_text(json.dumps(dict(source=head,pixels_sha256=hashlib.sha256(src.encode()).hexdigest(),
        runner_sha256=hashlib.sha256(runner.read_bytes()).hexdigest()),indent=2)+'\n')
