from pathlib import Path
import sys
r=Path(sys.argv[1])
p=r/'LeanWebP/Decoder/Fast/GreenPixels.lean'
if p.exists():
    s=p.read_text().replace('namespace LeanWebP.GreenPixels', '''/-! Cache-absent pixel writes for a sole subtract-green inverse transform.
The executable worker keeps its independently measured link name. The fast
decoder uses the exported names in `LeanWebP.Fast.GreenPixels` below. -/
namespace LeanWebP.GreenPixels''',1)
    s=s.replace('def loop {n : Nat}', '/-- Emit restored literals into the output and copy already-restored words in forward order. -/\ndef loop {n : Nat}',1)
    s=s.replace('theorem loop_eq {n : Nat}', '/-- Relate the entire output and final reader to a pixelwise restoration of the reference result. -/\ntheorem loop_eq {n : Nat}',1)
    s+='\nnamespace LeanWebP.Fast.GreenPixels\n\nexport LeanWebP.GreenPixels (loop greenResult loop_eq)\n\nend LeanWebP.Fast.GreenPixels\n'
    p.write_text(s)
    p=r/'LeanWebP/Decoder/Fast/Stream.lean'
    s=p.read_text().replace('rcases h2 : br.readBits 4 with e|⟨v,br2⟩ <;> simp only [Except.bind]', 'rcases h2 : br.readBits 4 with e|⟨v,br2⟩ <;> simp only')
    s=s.replace('private def greenTop ', '/-- Parse the cache and selector once. Use fused writes only on the bounded single-group path. -/\nprivate def greenTop ')
    p.write_text(s)
    p=r/'Tests/GreenEmission.lean';p.write_text(p.read_text().replace('GreenPixels.loop','Fast.GreenPixels.loop'))
p=r/'LeanWebP/Decoder/Fast/RunSlots.lean'
if p.exists():p.write_text(p.read_text().replace('\n\n\n/-- Machine key','\n\n/-- Machine key'))
