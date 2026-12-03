"""Upper timing envelope for the three next long-symbol paths on sampled W17 stacks."""
import gzip
import json
import math
import sys
from collections import Counter, defaultdict
from pathlib import Path
from statistics import fmean

def analyze(folder):
    classes=defaultdict(list)
    rows={}
    samples=json.loads((folder/"profile.json").read_text())
    for im in json.loads(Path("bench/manifest.json").read_text())["images"]:
        f=im["file"]
        if f not in samples: continue
        p=folder/"stacks"/(Path(f).stem+".folded")
        raw=p.read_text() if p.exists() else gzip.decompress(p.with_suffix(".folded.gz").read_bytes()).decode()
        counts=Counter()
        for row in raw.splitlines():
            stack,w=row.rsplit(" ",1)
            n=int(w)
            counts["total"]+=n
            prepared="PreparedKernel_go" in stack and any(x in stack for x in ("PrefixCode_step","Lookup8_decode","BitReader_readBit"))
            burst="LiteralBurst_loop" in stack and "LiteralBurst_span" not in stack and any(x in stack for x in ("PrefixCode_step","BitReader_readBit"))
            sub="decodeSubImage" in stack and "Pixels_decodePixels" in stack
            for name,hit in (("prepared_scalar",prepared),("single_burst_scalar",burst),("subimage_loop",sub),("union",prepared or burst or sub)):
                if hit: counts[name]+=n
        assert counts["total"]==samples[f]["samples"] and counts["union"]<counts["total"]
        rows[f]=dict(counts)
        classes[im["workload"]].append(math.log1p(-counts["union"]/counts["total"]))
    return dict(images=rows,ideal_mixed_speedup=math.exp(-fmean(fmean(v) for v in classes.values())))
print(json.dumps(analyze(Path(sys.argv[1])),indent=2))
