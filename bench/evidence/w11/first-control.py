"""Build the first-stage control for the W11 reservoir without checked group borrowing."""
import hashlib
import io
import json
from pathlib import Path
import subprocess
import tarfile
import tempfile

head = 'c399fe116860f1c7925ffa124fc60e8bb54bd773'
root = Path.cwd()
output = root / 'build/w11-first'
output.mkdir(exist_ok=True)
files = ['lean-toolchain', 'lakefile.toml', 'lake-manifest.json', 'LeanWebP.lean',
         'LeanWebP', 'Bench', 'Cli', 'Tests']
with tempfile.TemporaryDirectory(dir=root / 'build') as temporary:
    trial = Path(temporary)
    archive = subprocess.check_output(['git', 'archive', head, *files])
    with tarfile.open(fileobj=io.BytesIO(archive)) as tar:
        tar.extractall(trial, filter='data')
    path = trial / 'LeanWebP/Decoder/Fast/PreparedKernel.lean'
    patch = Path(__file__).resolve().with_name('checked-selection.patch')
    subprocess.run(['git', 'apply', '-R', patch], cwd=trial, check=True)
    src = path.read_text()
    # Reuse already-built dependencies, including the bit-slice proofs.
    subprocess.run(['cp', '-a', '--reflink=auto', root/'.lake', trial/'.lake'], check=True)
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
            expected = json.loads(Path('bench/evidence/w10b/validation.json').read_text())[file]['pam_sha256']
            assert hashlib.sha256(pam).hexdigest() == expected
            valid[file] = expected
        else:
            out = subprocess.run([trial/'.lake/build/bin/webp-verify','decode',file],capture_output=True,text=True)
            baseline = json.loads(Path('bench/evidence/w10b/validation.json').read_text())[file]
            assert out.returncode == baseline['exit'] and out.stdout.strip()==baseline['decision']
            valid[file] = baseline
    (output/'validation.json').write_text(json.dumps(valid,indent=2,sort_keys=True)+'\n')
    (output/'identity.json').write_text(json.dumps(dict(source=head,prepared_kernel_sha256=hashlib.sha256(src.encode()).hexdigest(),
        runner_sha256=hashlib.sha256(runner.read_bytes()).hexdigest()),indent=2)+'\n')
