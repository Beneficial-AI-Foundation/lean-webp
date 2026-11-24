import LeanWebP

open LeanWebP

private def sameReader (a b : BitReader data) : Bool :=
  a.start == b.start && a.limit == b.limit && a.pos == b.pos

private def sameResult {α : Type} (same : α → α → Bool)
    (fast ref : Except ClosedError (α × BitReader data)) : Bool :=
  match fast, ref with
  | .error a, .error b => a.val == b.val
  | .ok (aa, ar), .ok (ba, br) => same aa ba && sameReader ar br
  | _, _ => false

private def sameCode {n : Nat} (a b : PrefixCode n) : Bool :=
  match a, b with
  | .single x, .single y => x == y
  | .canonical xc xs _, .canonical yc ys _ => xc.toArray == yc.toArray && xs == ys
  | _, _ => false

private def lengthCase (pc : PrefixCode Spec.numCodeLengthCodes) (n : Nat) (r : BitReader data) :=
  sameResult (fun a b => a.toArray == b.toArray)
    (Fast.LengthReservoir.readLengths pc n r) (CodeLengths.readLengths pc n r)

private def headerCase (n : Nat) (r : BitReader data) :=
  sameResult sameCode (Fast.CodeLengths.readPrefixCode n r) (CodeLengths.readPrefixCode n r)

private def mixedLengths : Vector Nat Spec.numCodeLengthCodes := Vector.ofFn fun i =>
  if [0,5,16,18].contains i.val then 2 else 0

def main : IO Unit := do
  let .ok mixed := PrefixCode.build mixedLengths | throw (IO.userError "bad canonical fixture")
  let mut lengthCases := 0
  let mut headerCases := 0
  let mut fieldCases := 0
  let mut boundaryCases := 0
  for seed in [0,1,42,85,170,254,255] do
    let data := ByteArray.mk ((Array.range 40).map fun i =>
      (if seed % 2 == 0 then seed else seed + (i/3) * seed).toUInt8)
    for offset in [:8] do
      for span in [1,2,3,7,8,9,16,31] do
        let endByte := 1 + span
        if h : endByte ≤ data.size ∧ 1 ≤ endByte ∧ offset ≤ (endByte - 1)*8 then
          let r : BitReader data := ⟨1, endByte, offset, h.1, h.2.1, h.2.2⟩
          for width in [:18] do
            unless sameResult (· == ·) (SmallBits.read r width) (r.readBits width) do
              throw (IO.userError s!"field mismatch {seed} {offset} {span} {width}")
            fieldCases := fieldCases + 1
          for n in [0,1,2,7,19,40] do
            unless headerCase n r do
              throw (IO.userError s!"header mismatch {seed} {offset} {span} {n}")
            headerCases := headerCases + 1
            for pc in [mixed,.single ⟨0,by decide⟩,.single ⟨5,by decide⟩,.single ⟨16,by decide⟩,
                       .single ⟨17,by decide⟩,.single ⟨18,by decide⟩] do
              unless lengthCase pc n r do
                throw (IO.userError s!"length mismatch {seed} {offset} {span} {n}")
              lengthCases := lengthCases + 1
        else throw (IO.userError "invalid test window")
  -- A two-token budget keeps the vectors small enough to compare at both admission boundaries.
  let data := ByteArray.mk ((Array.replicate 24 0).set! 0 1)
  for n in [2327,2328,2329,4096] do
    for pc in [mixed,.single ⟨5,by decide⟩] do
      unless lengthCase pc n (BitReader.ofByteArray data) do
        throw (IO.userError s!"alphabet threshold mismatch {n}")
      boundaryCases := boundaryCases + 1
  IO.println s!"Matched small fields {fieldCases}, complete prefix headers {headerCases}, length descriptions {lengthCases}, alphabet boundary cases {boundaryCases}."
