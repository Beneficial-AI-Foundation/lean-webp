import CODE.LeanWebP

open LeanWebP LeanWebP.Spec

private def check (name : String) (ok : Bool) : IO Unit := do
  unless ok do throw (IO.userError name)

private def compare {n size} (label : String) (cc : ColorCache size) (v : Vector UInt32 n)
    (start len : Nat) (h : start+len ≤ n) : IO Unit := do
  let actual := Fast.Pixels.insertRun cc v start len h
  let frozen := Pixels.insertRun cc v start len h
  check label (actual.bits == frozen.bits && actual.slots.toArray == frozen.slots.toArray)

/-- Count all chronological folds, including empty runs and arbitrary prefilled slots. -/
private def sweeps : IO Nat := do
  let mut total := 0
  for bits in [0,1,2,4,8,11] do
    if hb : bits ≤ 32 then
      let cc := ColorCache.empty bits hb
      let cc := {cc with slots := Vector.ofFn fun i => 0x3af00000+i.val.toUInt32}
      for size in [0,1,2,7,16,33] do
        let pixels : Vector UInt32 size := Vector.ofFn fun i => i.val.toUInt32*0xe753102b+9
        for start in [:size+1] do
          for len in [:size-start+1] do
            if h : start+len ≤ size then
              compare "complete slots and width" cc pixels start len h
              total := total+1
  return total

private def overlap : IO Nat := do
  let mut total := 0
  for dist in [1,2,3,4,7,8] do
    for len in [0,1,2,3,7,8,15,32] do
      let v : Vector UInt32 40 := Vector.ofFn fun i =>
        if i.val<8 then 1+17*i.val.toUInt32 else 0xff112233
      if h : 0<dist ∧ dist≤8 ∧ 8+len≤40 then
        let actual := WordCopy.copy v 8 dist h.1 h.2.1 len h.2.2
        let ref := Lz77.copyRun v 8 dist h.1 h.2.1 len h.2.2
        check "overlap output" (actual == ref)
        compare "latest colliding write after overlapping copy" (ColorCache.empty 1 (by decide))
          actual 8 len h.2.2
        total := total+1
  return total

private def boundary : IO Unit := do
  let v := #v[(1:UInt32),17,5,1,44,99,111,188]
  for bits in [0,1,12,31,32] do
    if hb : bits ≤ 32 then
      let absent : ColorCache 0 := ⟨bits,hb,.inl rfl,#v[]⟩
      compare "absent keeps width" absent v 0 8 (by decide)
  let same : ColorCache 8 := ⟨3,by decide,.inr rfl,v⟩
  let alias ← IO.mkRef v.toArray
  compare "cache slots alias output" same v 1 6 (by decide)
  check "retained output alias" ((← alias.get)==#[1,17,5,1,44,99,111,188])
  let last := Fast.Pixels.insertRun (ColorCache.empty 0 (by decide)) v 3 4 (by decide)
  check "one-slot, zero-width latest write" (last.slots.toArray == #[111])
  check "exclusive endpoint bounds" (decide (WordCopy.Fits (USize.size-2) 1) &&
      !decide (WordCopy.Fits (USize.size-2) 2) && !decide (WordCopy.Fits (2^128) 7))
  for bits in [1:33] do
    for px in [(0:UInt32),1,0x80000000,0xffffffff,0xff12345f] do
      check "native hash extremes" ((Fast.RunSlots.slotIndex px (UInt32.ofNat (32-bits))).toNat ==
        hashKey px bits)
  -- Hash widths above 32 cannot occur in ColorCache; the general hash remains total.
  check "oversized abstract hash width" (Fast.ColorCache.hashKey 0xabcd (2^128) == hashKey 0xabcd (2^128))

private def decisions : IO Nat := do
  let cc := ColorCache.empty 1 (by decide)
  let ch : PrefixCode numLiteralCodes := .single ⟨0,by decide⟩
  let dist : PrefixCode numDistanceCodes := .single ⟨0,by decide⟩
  let run (sym : Fin (greenAlphabetSize 2)) : GroupCodes 2 := ⟨.single sym,ch,ch,ch,dist⟩
  let v := #v[(42:UInt32),17,9,11]
  let data := ByteArray.mk #[0,0,0,0,0]
  let empty : BitReader data := ⟨1,2,8,by decide,by decide,by decide⟩
  let oneBit : BitReader data := ⟨1,2,7,by decide,by decide,by decide⟩
  let mut checks := 0
  let cases : List (Fin (greenAlphabetSize 2) × Nat × String) := [
    (⟨256,by decide⟩,0,"invalidReference"), (⟨256,by decide⟩,1,"ok"),
    (⟨259,by decide⟩,3,"invalidReference"), (⟨265,by decide⟩,1,"truncated"),
    (⟨280,by decide⟩,3,"ok"), (⟨256,by decide⟩,2^100,"ok")]
  for r in [empty,oneBit] do
    for (sym,pos,expect) in cases do
      let codes := run sym
      let expected := Pixels.decodePixels 1 (singleGroup codes) r v cc pos
      for out in [Fast.Pixels.decodePixels 1 (singleGroup codes) r v cc pos,
          Fast.SubimageWord.loop 1 codes r v cc pos] do
        match out, expected with
        | .error a, .error b =>
          check "full typed error and priority" (a.val == b.val && a.val.tag == expect)
        | .ok (w,s), .ok (z,t) =>
          check "slot, reader and untouched physical suffix"
            (expect == "ok" && w == z && s.pos == t.pos && s.start == t.start && s.limit == t.limit)
        | _, _ => throw (IO.userError "decision differs")
        checks := checks + 1
  return checks

def main : IO Unit := do
  let a ← sweeps
  let b ← overlap
  boundary
  let c ← decisions
  IO.println s!"{a} complete cache folds, {b} overlap cases and {c} full tagged result/cursor comparisons; ownership, hash and machine boundaries passed"
