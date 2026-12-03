import CODE.LeanWebP.Decoder.Fast.StreamedDescriptors

open LeanWebP LeanWebP.Spec

namespace DescriptorTests

private def alphabet := #[0,1,2,3,8,16,17,18]

private def bits (value width : Nat) :=
  (List.range width).map fun i => (value >>> i) % 2

private def token (s extra : Nat) :=
  (bits (alphabet.idxOf s) 3).reverse ++
    bits extra (if s=16 then 2 else if s=17 then 3 else if s=18 then 7 else 0)

private def pack (stream : List Nat) : ByteArray := Id.run do
  let a := stream.toArray
  let mut out := ByteArray.empty
  for i in [:(a.size+7)/8] do
    let mut v := 0
    for j in [:8] do
      v := v + ((a[i*8+j]?.getD 0) <<< j)
    out := out.push v.toUInt8
  return out

private def view {n : Nat} {b : ByteArray} :
    Except ClosedError (PrefixCode n × BitReader b) → String
  | .error e => s!"error {repr e.val}"
  | .ok (.single s,r) => s!"single {s.val} at {r.start}/{r.limit}/{r.pos}"
  | .ok (.canonical counts syms _,r) =>
    s!"canonical {syms.map Fin.val} at {r.start}/{r.limit}/{r.pos} counts {counts.toArray}"

private def check (name : String) (pc : PrefixCode numCodeLengthCodes)
    (n budget : Nat) (tokens : List (Nat × Nat)) (limit : Option Nat)
    (alignment : Nat) (wanted : String) : IO Unit := do
  let payload := pack (List.replicate alignment 0 ++ tokens.flatMap (fun (s,e) => token s e))
  let data := ByteArray.mk (#[255] ++ payload.data ++ Array.replicate 16 0)
  let stop := min data.size (limit.getD data.size)
  if h : 1≤stop ∧ alignment≤(stop-1)*8 then
    let r : BitReader data := ⟨1,stop,alignment,Nat.min_le_left ..,h.1,h.2⟩
    let expected := view (do
      let (v,br) ← Fast.LengthReservoir.originalBody pc n r budget
      let c ← LeanWebP.PrefixCode.build v
      return (c,br))
    let got := view (Fast.StreamedDescriptors.body pc n r budget)
    if got != expected || !(got.contains wanted) then
      throw (IO.userError s!"{name} expected {expected} with {wanted}, got {got}")
  else throw (IO.userError s!"ill-formed test {name}")

def cases : IO Unit := do
  let lengths : Vector Nat numCodeLengthCodes := Vector.ofFn fun i =>
    if alphabet.contains i.val then 3 else 0
  let .ok pc := PrefixCode.build lengths | throw (IO.userError "invalid test code")
  check "repeat previous ties" pc 4 2 [(2,0),(16,0)] none 5 "#[0, 1, 2, 3] at"
  check "both zero repeats" pc 16 4 [(17,0),(1,0),(18,0),(1,0)] none 0 "#[3, 15] at"
  check "explicit maximum alphabet" pc 2328 19
    (List.replicate 16 (18,127) ++ [(18,107),(1,0),(1,0)]) none 3 "#[2326, 2327] at"
  check "implicit maximum tail" pc 2328 2 [(1,0),(1,0)] none 2 "#[0, 1] at"
  check "outside public limit" pc 2329 2 [(1,0),(1,0)] none 2 "#[0, 1] at"
  check "zero budget" pc 0 0 [] none 0 "invalidHuffman"
  check "initial previous width eight" pc 3 1 [(16,0)] none 0 "incomplete"
  check "over-subscribed" pc 3 3 [(1,0),(1,0),(1,0)] none 0 "over-subscribed"
  check "repeat overrun before Kraft" pc 4 4 [(1,0),(1,0),(1,0),(18,0)] none 0 "repeat"
  check "truncated extra before overrun" pc 4 4 [(1,0),(1,0),(1,0),(18,0)] (some 3) 4 "truncated"
  check "zero bit singleton" (.single ⟨1,by decide⟩) 1 1 [] (some 1) 0 "single 0 at 1/1/0"
  for i in [:8] do
    check "unaligned short window" pc 4 2 [(2,0),(16,0)] (some 3) i "#[0, 1, 2, 3] at"
  IO.println "19 streamed descriptor edge cases passed"

end DescriptorTests

def main := DescriptorTests.cases
