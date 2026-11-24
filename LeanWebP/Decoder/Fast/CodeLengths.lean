import LeanWebP.Decoder.CodeLengths
import LeanWebP.Decoder.Fast.PrefixCode

namespace LeanWebP.Fast.CodeLengths

open LeanWebP.Spec
variable {b : ByteArray}

/- The frozen reader keeps its ordered-length loop and simple reader private.
The parser below has one replaceable operation, the validated builder.
Instantiating the original builder is definitionally the frozen parser. -/
private abbrev Builder := {n : Nat} → Vector Nat n → Except ClosedError (PrefixCode n)

private def readOrderedLengths (r : BitReader b) (i count : Nat)
    (acc : Vector Nat numCodeLengthCodes) :
    Except ClosedError (Vector Nat numCodeLengthCodes × BitReader b) :=
  if _hi : i < count then do
    let (v, r₁) ← r.readBits 3
    match hslot : codeLengthCodeOrder[i]? with
    | none =>
        throw (ClosedError.invalidHuffman "code-length order index out of range")
    | some slot =>
        if hs : slot < numCodeLengthCodes then
          readOrderedLengths r₁ (i + 1) count (acc.set slot v.toNat hs)
        else
          throw (ClosedError.invalidHuffman "code-length order names an unknown slot")
  else
    .ok (acc, r)
termination_by count - i
decreasing_by omega

private def readCodeLengthCodeWith (build : Builder) (r : BitReader b) :
    Except ClosedError (PrefixCode numCodeLengthCodes × BitReader b) := do
  let (rawCount, r) ← r.readBits 4
  let count := rawCount.toNat + 4
  if count > numCodeLengthCodes then
    throw (ClosedError.invalidHuffman "too many code-length codes")
  let (lengths, r) ← readOrderedLengths r 0 count (Vector.replicate numCodeLengthCodes 0)
  let code ← build lengths
  return (code, r)

private def readSimpleWith (build : Builder) (numSymbols : Nat) (r : BitReader b) :
    Except ClosedError (PrefixCode numSymbols × BitReader b) := do
  let (twoSymbols, r) ← r.readBits 1
  let (wideFirst, r) ← r.readBits 1
  let (first, r) ← r.readBits (if wideFirst == 1 then 8 else 1)
  let mark (lengths : Vector Nat numSymbols) (v : Nat) :
      Except ClosedError (Vector Nat numSymbols) :=
    if h : v < numSymbols then
      .ok (lengths.set v 1 h)
    else
      throw (ClosedError.invalidHuffman
        s!"simple code names symbol {v}, outside the {numSymbols}-symbol alphabet")
  let lengths ← mark (Vector.replicate numSymbols 0) first.toNat
  if twoSymbols == 1 then do
    let (second, r) ← r.readBits 8
    let lengths ← mark lengths second.toNat
    let code ← build lengths
    return (code, r)
  else do
    let code ← build lengths
    return (code, r)

private def readPrefixCodeWith (build : Builder) (numSymbols : Nat) (r : BitReader b) :
    Except ClosedError (PrefixCode numSymbols × BitReader b) := do
  let (simple, r) ← r.readBits 1
  if simple == 1 then
    readSimpleWith build numSymbols r
  else do
    let (clc, r) ← readCodeLengthCodeWith build r
    let (lengths, r) ← LeanWebP.CodeLengths.readLengths clc numSymbols r
    let code ← build lengths
    return (code, r)

def readPrefixCode (numSymbols : Nat) (r : BitReader b) :
    Except ClosedError (PrefixCode numSymbols × BitReader b) :=
  readPrefixCodeWith (@Fast.PrefixCode.build) numSymbols r

theorem readPrefixCode_eq_ref (numSymbols : Nat) (r : BitReader b) :
    readPrefixCode numSymbols r = LeanWebP.CodeLengths.readPrefixCode numSymbols r := by
  have h : @Fast.PrefixCode.build = @LeanWebP.PrefixCode.build := by
    funext n lengths
    exact Fast.PrefixCode.build_eq_ref lengths
  unfold readPrefixCode
  rw [h]
  rfl'

end LeanWebP.Fast.CodeLengths
