import CODE.LeanWebP
open LeanWebP LeanWebP.Spec

private def present {n} {data : ByteArray}
    (v : Except ClosedError (Vector UInt32 n × BitReader data)) :
    Sum DecodeError (Array UInt32 × Nat × Nat × Nat) :=
  match v with
  | .error e => .inl e.toError
  | .ok (px,r) => .inr (px.toArray,r.start,r.limit,r.pos)

private def code (k : Nat) : GroupCodes 0 :=
  let one : PrefixCode numLiteralCodes := .single ⟨159,by decide⟩
  let pair : PrefixCode numLiteralCodes := Fast.SimpleCode.pair ⟨17,by decide⟩ ⟨229,by decide⟩
  let green : PrefixCode (greenAlphabetSize 0) :=
    match k % 4 with
    | 0 => .single ⟨208,by decide⟩
    | 1 => Fast.SimpleCode.pair ⟨17,by decide⟩ ⟨196,by decide⟩
    | 2 => .single ⟨256 + k%24,by change 256+k%24 < 280; omega⟩
    | _ => Fast.SimpleCode.pair ⟨4,by decide⟩ ⟨259,by decide⟩
  let dist : PrefixCode numDistanceCodes := .single ⟨k%40,by change k%40 < 40; omega⟩
  ⟨green, pair, if k%2=0 then one else pair, pair, dist⟩

def main : IO Unit := do
  let mut count := 0
  for k in [0:24] do
    let g := code k
    let selectors : List (CodeSelector 0) :=
      [singleGroup g, ⟨#[],#[],0,0⟩,⟨#[g],#[0,0,2,0],1,2⟩]
    for sel in selectors do
      for width in [0,1,3,8] do
        for start in [0,1,3,8,15,16,17,2^70] do
          for limit in [1,3,8] do
            let data := ByteArray.mk (Array.ofFn fun i : Fin 8 => (k*53+i.val*31).toUInt8)
            if valid : 1 ≤ limit ∧ limit ≤ data.size then
              let off := min (k%8) ((limit-1)*8)
              let r : BitReader data := ⟨1,limit,off,valid.2,valid.1, Nat.min_le_right ..⟩
              let original : Vector UInt32 16 := Vector.ofFn fun i => 0x99117003 + (k*17+i.val*7901).toUInt32
              let ref := Pixels.decodePixels width sel r original ColorCache.absent start
              let restore := Transforms.addGreenToBlueAndRed
              let px := original.map restore
              let actual := Fast.GreenPixels.loop width sel r px start
              let want := ref.map fun (v,rd) => (v.map restore,rd)
              unless present actual == present want && px == original.map restore do
                throw (IO.userError s!"green pixel loop mismatch at code {k}, width {width}, position {start}, limit {limit}")
              count := count+1
  IO.println s!"{count} transformed pixel-loop comparisons passed, including selectors, typed errors, entire mapped vectors and reader bounds"
