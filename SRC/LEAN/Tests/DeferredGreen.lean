import CODE.LeanWebP
open LeanWebP LeanWebP.Spec LeanWebP.Fast.DeferredCache

private def group (green : PrefixCode (greenAlphabetSize 4)) : GroupCodes 4 :=
  ⟨green, .single ⟨0, by decide⟩, .single ⟨0, by decide⟩, .single ⟨255, by decide⟩,
    .single ⟨0, by decide⟩⟩

private def two (a b : Nat) : IO (GroupCodes 4) := do
  let lens : Vector Nat (greenAlphabetSize 4) := Vector.ofFn (fun i => if i.val == a || i.val == b then 1 else 0)
  match PrefixCode.build lens with
  | .ok code => return group code
  | .error e => throw (IO.userError (reprStr e.val))

private def obs {b n} : Except ClosedError (Vector UInt32 n × BitReader b) →
    Sum DecodeError (Array UInt32 × Nat)
  | .error e => .inl e.val
  | .ok (v,r) => .inr (v.toArray,r.pos)

private def check {b : ByteArray} {n : Nat} (g : GroupCodes 4) (r : BitReader b)
    (v : Vector UInt32 n) (c : ColorCache 4) (m p : Nat) (hm : m ≤ p) (hp : p ≤ n)
    (w : Nat) (name : String) (want : Option (Array UInt32 × Nat) := none) : IO Unit := do
  let got := obs (loop w g r v c m p hm hp)
  let expected := obs (Pixels.decodePixels w (singleGroup g) r v (pending c v m p hm hp) p)
  let saved := v
  let mapped := v.map Transforms.addGreenToBlueAndRed
  let restored := GreenFuseCopy.deferred w g r mapped c m p hm hp
  let spec := Pixels.decodePixels w (singleGroup g) r v (pending c v m p hm hp) p
  match restored,spec with
  | .ok (x,r1), .ok (y,r2) =>
    unless x == y.map Transforms.addGreenToBlueAndRed && r1.start == r2.start && r1.limit == r2.limit && r1.pos == r2.pos do
      throw (IO.userError s!"{name} restored vector or cursor differs")
  | .error a, .error b =>
    unless a.toError == b.toError do throw (IO.userError s!"{name} restored error payload differs")
  | _, _ => throw (IO.userError s!"{name} restored disposition differs")
  unless mapped == saved.map Transforms.addGreenToBlueAndRed do throw (IO.userError s!"{name} mutated alias")
  unless got == expected do throw (IO.userError s!"{name}: {repr got} vs {repr expected}")
  if let some fields := want then
    unless got == .inr fields do throw (IO.userError s!"{name}: {repr got} vs {repr fields}")

def main : IO Unit := do
  let c : ColorCache 4 := {ColorCache.empty 2 (by decide) with slots := #v[77,0,53,99]}
  let copyHit ← two 259 281
  let twoKeys ← two 280 281
  let raw := BitReader.ofByteArray (ByteArray.mk #[2])
  check copyHit raw #v[3,4,79,79,79,79,79] c 2 2 (by decide) (by decide) 2
    "distance two, four-pixel overlap; newest collision wins" (some (#[3,4,3,4,3,4,4],2))
  let v := #v[(3:UInt32),5,5,5,5,5,5,5,5,5,44]
  let key := group (.single ⟨281,by decide⟩)
  unless search v 2 1 10 (by decide) 8 (by decide) == none do
    throw (IO.userError "search exceeded eight-pixel limit")
  check key raw v c 0 10 (by decide) (by decide) 2
    "ninth or older collision forces complete prefix flush" (some (#[3,5,5,5,5,5,5,5,5,5,3],0))
  check twoKeys (BitReader.ofByteArray (ByteArray.mk #[1])) #v[96,97] c 0 0 (by decide) (by decide) 1
    "untouched slot one resolves to zero; that returned pixel overwrites slot zero" (some (#[0,0],2))
  let shared := #v[(3 : UInt32),4,79,79,79,79,79]
  let alias := shared.toArray
  check copyHit raw shared c 2 2 (by decide) (by decide) 2 "shared overlapping output"
  unless alias == #[3,4,79,79,79,79,79] && c.slots == #v[77,0,53,99] do
    throw (IO.userError "live vector or cache alias changed")
  let bytes := ByteArray.mk #[0x42,0x00,0xab]
  for offset in [:9] do
    if h : offset ≤ 8 then
      let tail : BitReader bytes := ⟨1,2,offset,by decide,by decide,by omega⟩
      check copyHit tail shared c 2 2 (by decide) (by decide) 2 "short logical window"
  for argb in [0,0xffffffff,0xff01ff00,0x807ffffe,0x100ff01,0x800000ff] do
    unless GreenFuseCopy.encoded (Transforms.addGreenToBlueAndRed argb) == argb do
      throw (IO.userError "green inversion across channel carry")
  let empty := ColorCache.empty 2 (by decide)
  check twoKeys raw #v[0,0] empty 0 0 (by decide) (by decide) 1 "initial empty slots"
  let startPast := obs (Fast.decodeTopPixels 1 (singleGroup copyHit) raw shared c 12)
  unless startPast == obs (Pixels.decodePixels 1 (singleGroup copyHit) raw shared c 12) do
    throw (IO.userError "out-of-bounds starting cursor changed the fallback")
  let multi ← two 259 281
  let literal ← two 37 281
  let mut count := 0
  for n in [:20] do
    let v : Vector UInt32 n := Vector.ofFn (fun i => i.val.toUInt32*0x12345679)
    for p in [:n+1] do
      for m in [:p+1] do
        if hs : m ≤ p then
          if he : p ≤ n then
            for b in [ByteArray.empty,ByteArray.mk #[0x55],ByteArray.mk #[0xde,0xa2]] do
              for g in [multi,literal,twoKeys,key] do
                check g (BitReader.ofByteArray b) v c m p hs he (1+p%5) "arbitrary-start differential"
                count := count+1
  IO.println s!"{count} raw and restored arbitrary-start output/cursor/error comparisons and three directed cache scenarios passed"
