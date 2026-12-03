import CODE.LeanWebP.Decoder.Fast.PaletteIndex

open LeanWebP LeanWebP.Transforms

private def equalResult {height} : Except ClosedError (Stage height) → Except ClosedError (Stage height) → Bool
  | .ok a, .ok b => a.width == b.width && a.pixels.toArray == b.pixels.toArray
  | .error a, .error b => a.val == b.val
  | _, _ => false

private def trial (w h out bits paletteBits salt : Nat) : Bool := Id.run do
  let palette : Vector UInt32 (2 ^ paletteBits) := Vector.ofFn fun i =>
    (UInt32.ofNat (i.val + salt)) * 0x08100811
  let pixels : Vector UInt32 (w*h) := Vector.ofFn fun i =>
    let g := UInt32.ofNat ((i.val * 11 + salt) % 256)
    (g <<< 8) ||| (UInt32.ofNat (i.val+salt) * 0x01010101 &&& 0xffff00ff)
  let st : Stage h := ⟨w, pixels⟩
  return equalResult (Fast.PaletteIndex.expand bits paletteBits out palette st)
    (Transforms.apply (.colorIndexing bits paletteBits out palette) st)

def main : IO Unit := do
  let mut cases := 0
  for w in [0,1,2,7,16,257] do
    for h in [0,1,3] do
      for out in [w,w+1,w*2] do
        for bits in [0,1,2,3,4] do
          for paletteBits in [0,1,4,8,9] do
            for salt in [0,13] do
              unless trial w h out bits paletteBits salt do
                throw <| IO.userError s!"palette mismatch {w}x{h}, out={out}, bits={bits}/{paletteBits}, salt={salt}"
              cases := cases+1
  IO.println s!"{cases} palette expansion comparisons passed against frozen Lean"
