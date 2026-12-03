import CODE.LeanWebP.Decoder.Lookup8
open LeanWebP

/-- Compare the stored 16-bit entry with a frozen symbol read on every first byte. -/
def checkAll {n} (pc : PrefixCode n) : Bool := Id.run do
  let some t := Lookup8.prepare 1 pc | return false
  for j in [:256] do
    let k := UInt8.ofNat j
    let bytes : ByteArray := ⟨#[k, 0, 0]⟩
    let expected := match pc.decodeSymbol (BitReader.ofByteArray bytes) with
      | .ok (s,r) => if 0 < r.pos ∧ r.pos ≤ 8 ∧ s.val < 4096 then 16*s.val+r.pos else 0
      | .error _ => 0
    if (Lookup8.raw t k).toNat != expected then return false
  return true

def checkLens {n} (lengths : Vector Nat n) : Bool :=
  match PrefixCode.build lengths with
  | .ok pc => checkAll pc
  | .error _ => false

def main : IO Unit := do
  let two : Vector Nat 4 := ⟨#[2,1,3,3], rfl⟩
  let wide : Vector Nat 4097 := Vector.ofFn fun i => if i.val ≥ 4095 then 1 else 0
  let mix : Vector Nat 257 := Vector.ofFn fun i => if i.val < 255 then 8 else 9
  unless checkLens two && checkLens (Vector.replicate 256 8) &&
      checkLens (Vector.replicate 512 9) && checkLens wide && checkLens mix do
    throw <| IO.userError "packed lookup differs from frozen symbol read"
  let alphabet : Array (Fin 3) := #[⟨2, by decide⟩, ⟨1, by decide⟩, ⟨0, by decide⟩]
  let over : PrefixCode 3 := .canonical ((Vector.replicate lengthSlots 0).set 1 3) alphabet (by
    iterate 15 rw [sumFrom_step _ _ (by decide)]
    rw [sumFrom_done _ _ (by decide)]
    decide)
  let holes : PrefixCode 3 := .canonical ((Vector.replicate lengthSlots 0).set 7 1) alphabet (by
    iterate 15 rw [sumFrom_step _ _ (by decide)]
    rw [sumFrom_done _ _ (by decide)]
    decide)
  let empty : PrefixCode 3 := .canonical (Vector.replicate lengthSlots 0) #[] (by
    iterate 15 rw [sumFrom_step _ _ (by decide)]
    rw [sumFrom_done _ _ (by decide)]
    decide)
  unless checkAll over && checkAll holes && checkAll empty do
    throw <| IO.userError "malformed abstract canonical descriptor differs from frozen entry"
  IO.println "2048 frozen entry comparisons passed across 8 canonical codes including oversubscription and holes"
