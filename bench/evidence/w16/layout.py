"""Link-time addresses/sizes of prominent texture bypass functions in both public ELFs."""
from pathlib import Path
import json
import subprocess
import sys

suffixes = ('_Lz77_copyRun___redArg', '_Array_mapMUnsafe_map___at___00LeanWebP_Transforms_apply_spec__0',
            '_Fast_Pixels_decodePixelsWith___at___00LeanWebP_Fast_Pixels_decodePixels_spec__1___redArg')
layout = {}
for name, path in zip(('w15','w16'), sys.argv[1:], strict=True):
    lines = subprocess.check_output(['nm','-S','--defined-only',Path(path)],text=True).splitlines()
    found = {}
    for suffix in suffixes:
        rows=[l.split() for l in lines if l.endswith(suffix)]
        [(address,size,kind,symbol)] = rows
        assert kind.upper() == 'T'
        found[symbol] = dict(relative_virtual_address='0x'+address.lstrip('0'), size_bytes=int(size,16))
    layout[name] = found
print(json.dumps(layout,indent=2,sort_keys=True))
