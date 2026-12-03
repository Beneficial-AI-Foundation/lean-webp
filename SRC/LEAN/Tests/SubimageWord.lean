import CODE.LeanWebP

open LeanWebP LeanWebP.Spec

/-- Compare the output, all reader fields, and the complete structured error. -/
private def agrees {b : ByteArray} {n : Nat}
    (a c : Except ClosedError (Vector UInt32 n × BitReader b)) : Bool :=
  match a, c with
  | .ok (v,r), .ok (v',r') =>
    v == v' && r.start == r'.start && r.limit == r'.limit && r.pos == r'.pos
  | .error x, .error y => x.val == y.val
  | _, _ => false

private def check (name : String) (ok : Bool) : IO Unit :=
  unless ok do throw (IO.userError name)

private def fixture (name : String) (width height start limit pos : Nat) : IO Unit := do
  let data ← IO.FS.readBinFile ("Bench/corpus/dev-" ++ name ++ ".webp")
  if h : limit ≤ data.size ∧ start ≤ limit ∧ pos ≤ (limit-start)*8 then
    let r : BitReader data := ⟨start,limit,pos,h.1,h.2.1,h.2.2⟩
    let f := Fast.decodeSubImage width height r
    check name (agrees f (decodeSubImage width height r))
    check (name ++ " expected success") (f matches .ok _)
    for endByte in [start+(pos+7)/8, start+(pos+7)/8+1, start+(pos+7)/8+8] do
      if he : endByte ≤ limit ∧ start ≤ endByte ∧ pos ≤ (endByte-start)*8 then
        let short : BitReader data := ⟨start,endByte,pos,by omega,by omega,by omega⟩
        check (name ++ " truncated") (agrees (Fast.decodeSubImage width height short)
          (decodeSubImage width height short))
  else throw (IO.userError ("invalid test reader " ++ name))

private def checkLoop {cs : Nat} (name : String) (codes : GroupCodes cs)
    (cache : ColorCache cs) (width n pos : Nat) (expected : String)
    (limit : Nat := 16) (offset : Nat := 7) : IO Unit := do
  let data := ByteArray.mk (Array.replicate 20 255)
  if h : 1 ≤ limit ∧ limit ≤ 20 ∧ offset ≤ (limit-1)*8 then
    let r : BitReader data := ⟨1,limit,offset,by change limit ≤ 20; omega,by omega,by omega⟩
    let out := Vector.replicate n (42 : UInt32)
    let a := Fast.SubimageWord.loop width codes r out cache pos
    check name (agrees a (Pixels.decodePixels width (singleGroup codes) r out cache pos))
    let tag := match a with
      | .error e => e.val.tag
      | .ok (_,endR) => s!"ok:{endR.pos}"
    check (s!"{name}: expected {expected}, got {tag}") (tag == expected)
  else throw (IO.userError name)

private def long {n : Nat} : Except ClosedError (PrefixCode n) :=
  Fast.PrefixCode.build (Vector.ofFn fun i : Fin n =>
    if i.val < 14 then i.val+1 else if i.val < 16 then 15 else 0)

def main : IO Unit := do
  fixture "photo" 48 48 25 49055 9
  fixture "photo" 48 48 25 49055 6067
  fixture "photo" 48 48 25 49055 24351
  fixture "tiled" 128 1 25 58426 11
  fixture "narrow" 1 129 25 60 92
  let p : PrefixCode numLiteralCodes := .single ⟨0,by decide⟩
  let d : PrefixCode numDistanceCodes := .single ⟨0,by decide⟩
  let g (s : Fin (greenAlphabetSize 0)) : GroupCodes 0 := ⟨.single s,p,p,p,d⟩
  checkLoop "zero width and empty output" (g ⟨0,by decide⟩) .absent 0 0 0 "ok:7"
  checkLoop "singleton black" (g ⟨0,by decide⟩) .absent 1 256 0 "ok:7"
  checkLoop "initial invalid distance" (g ⟨256,by decide⟩) .absent 1 256 0 "invalidReference"
  checkLoop "oversized run" (g ⟨259,by decide⟩) .absent 1 256 255 "invalidReference"
  let cacheCode : GroupCodes 2 := ⟨.single ⟨280,by decide⟩,p,p,p,d⟩
  checkLoop "uninitialized cache slot" cacheCode (ColorCache.empty 1 (by decide)) 1 256 0 "ok:7"
  let .ok green := long (n := greenAlphabetSize 0) | throw (IO.userError "green code")
  let .ok channel := long (n := numLiteralCodes) | throw (IO.userError "literal code")
  let comb : GroupCodes 0 := ⟨green,channel,channel,channel,d⟩
  checkLoop "four width-15 codes, alpha outside original word" comb .absent 1 1 0 "ok:67"
  checkLoop "scalar alpha tail, physical bytes still present" comb .absent 1 1 0 "truncated" 9
  checkLoop "unaligned one-bit logical tail" comb .absent 1 1 0 "truncated" 2
  IO.println "5 subimage windows and their truncations plus 8 direct loop regressions passed"
