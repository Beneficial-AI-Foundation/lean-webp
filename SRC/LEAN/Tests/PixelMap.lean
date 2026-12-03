import CODE.LeanWebP.Decoder.Fast.PixelMap

open LeanWebP

def main : IO Unit := do
  let mut comparisons := 0
  for n in [0,1,2,3,4,7,8,15,16,31,32,63,64,127,128,255,256,257,4097] do
    for salt in [0,1,29,255,256,65535] do
      let v : Vector UInt32 n := Vector.ofFn fun i =>
        UInt32.ofNat ((i.val + salt) * 0x01020408 + i.val * i.val + 1)
      let fs : List (UInt32 → UInt32) := [id, (fun _ => 0), (fun _ => 0xffffffff),
        (fun p => p ^^^ 0x5500aaff), (fun p => p + 1), Transforms.addGreenToBlueAndRed]
      for f in fs do
        let res := Fast.PixelMap.map f v
        unless res.toArray == (v.map f).toArray do
          throw <| IO.userError s!"pixel map mismatch for size={n}, salt={salt}"
        unless v.toArray == (Vector.ofFn (n:=n) fun i =>
            UInt32.ofNat ((i.val + salt) * 0x01020408 + i.val * i.val + 1)).toArray do
          throw <| IO.userError s!"shared input changed for size={n}, salt={salt}"
        comparisons := comparisons+1
  IO.println s!"{comparisons} shared-input and full-vector comparisons passed"
