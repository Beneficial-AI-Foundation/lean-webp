"""Build deterministic chunk-limit tests for the sole subtract-green path, including its bit gate."""
from pathlib import Path
import struct
root = Path(__file__).resolve().parent
dst = Path('build/w21-boundaries')
dst.mkdir(exist_ok=True)
def le(value):
    return struct.pack('<I', value)
def wrap(payload, tail=b''):
    chunk = b'VP8L' + le(len(payload)) + payload + bytes(len(payload)%2)
    return b'RIFF' + le(4+len(chunk)) + b'WEBP' + chunk + tail
def put(name, payload, tail=b''):
    (dst/(name+'.webp')).write_bytes(wrap(payload, tail))
for wide in [1,2,3]:
    bits=[]
    def emit(value, size):
        bits.extend((value>>i)&1 for i in range(size))
    emit(1,1)
    emit(2,2)
    emit(0,1)
    emit(0,1)
    emit(0,1)
    for channel in range(5):
        emit(1,1)
        emit(0,1)
        emit(int(channel<wide),1)
        emit(9+channel if channel<wide else 1,8 if channel<wide else 1)
    used=len(bits)
    n=(used+7)//8
    encoded=bytes(sum(bit<<k for k,bit in enumerate(bits[j:j+8])) for j in range(0,used,8))
    for size in range(1279+n-1,1280+n+2):
        remaining=size*8-used
        body=b'\x2f'+le((3-1)|((2-1)<<14))+encoded+bytes(size-n)
        for extra in [0,17]:
            put(f'single-{remaining}-{extra}',body,b'\xff'*extra)
    for size in range(n+1):
        put(f'metadata-{wide}-{size}', b'\x2f'+le(2|(1<<14))+encoded[:size], bytes(1500))
for name in ['texture','palette']:
    b=(Path('bench/corpus')/('dev-'+name+'.webp')).read_bytes()
    assert b[12:16]==b'VP8L'
    length=int.from_bytes(b[16:20],'little')
    original=b[20:20+length]
    for size in sorted({4,5,6,7,length-1,length,length+1,1280,1300,1340,1500}):
        payload=(original+bytes(1500))[:size]
        for extra in [0,1500]:
            put(f'{name}-{size}-{extra}',payload,b'\xf1'*extra)
