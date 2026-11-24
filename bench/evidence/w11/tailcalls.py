"""Inspect the relocation records of the uninstrumented AArch64 reservoir loop."""
from pathlib import Path
import re
import subprocess

ir = Path('.lake/build/ir/LeanWebP/Decoder/Fast/PreparedKernel.c')
obj = Path(str(ir)+'.o.export')
symbol = re.search(r'LEAN_EXPORT lean_object\* (\w+PreparedKernel_go___redArg)\(lean_object\* v_[^\n]*?\)\{',ir.read_text())[1]
args = ['objdump','-dr','--disassemble='+symbol,str(obj)]
listing = subprocess.check_output(args,text=True)
start = listing.index('<'+symbol+'>:')
end = listing.index('Disassembly of section',start)
section = listing[start:end]
instructions = len(re.findall(r'(?m)^\s*[0-9a-f]+:\s+[0-9a-f]{8}\s',section))
calls = [line.strip() for line in section.splitlines()
         if re.search(r'R_AARCH64_(CALL26|JUMP26)',line) and symbol in line]
assert instructions > 100 and not calls
print(' '.join(args))
print(subprocess.check_output(['objdump','--version'],text=True).splitlines()[0])
print(f'{instructions} instructions in {symbol}')
print(f'{len(calls)} direct self-call or self-jump relocations')
