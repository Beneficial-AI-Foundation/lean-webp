import LeanWebP.Decoder.CodeLengths
import LeanWebP.Decoder.Fast.PrefixCode
import LeanWebP.Decoder.Fast.SimpleCode

namespace LeanWebP.Fast.CodeLengths

open LeanWebP.Spec
variable {b : ByteArray}

/- The frozen reader keeps its ordered-length loop and simple reader private.
The parser takes its simple reader and normal-code builder as arguments.
Instantiating both reference operations recovers the frozen parser. -/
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

/-- Validate the first symbol before reading a possible second symbol. -/
private def simpleSymbol (n v : Nat) : Except ClosedError (Fin n) :=
  if h : v < n then .ok ⟨v,h⟩
  else throw (ClosedError.invalidHuffman
    s!"simple code names symbol {v}, outside the {n}-symbol alphabet")

/-- Read a simple header directly into its canonical descriptor. -/
def readSimple (numSymbols : Nat) (r : BitReader b) :
    Except ClosedError (PrefixCode numSymbols × BitReader b) := do
  let (twoSymbols, r) ← r.readBits 1
  let (wideFirst, r) ← r.readBits 1
  let (first, r) ← r.readBits (if wideFirst == 1 then 8 else 1)
  let a ← simpleSymbol numSymbols first.toNat
  if twoSymbols == 1 then do
    let (second, r) ← r.readBits 8
    let b ← simpleSymbol numSymbols second.toNat
    return (SimpleCode.pair a b, r)
  else return (.single a, r)

theorem readSimple_eq (numSymbols : Nat) (r : BitReader b) :
    readSimple numSymbols r = readSimpleWith (@LeanWebP.PrefixCode.build) numSymbols r := by
  unfold readSimple readSimpleWith simpleSymbol
  simp only [bind, Except.bind, pure, Except.pure]
  split <;> try rfl
  split <;> try rfl
  split <;> try rfl
  rename_i first _
  by_cases ha : first.1.toNat < numSymbols
  · simp only [ha, dite_true]
    split
    · split <;> try rfl
      rename_i second _
      by_cases hb : second.1.toNat < numSymbols
      · simp only [hb, dite_true, SimpleCode.build_pair
            (⟨first.1.toNat, ha⟩ : Fin numSymbols) ⟨second.1.toNat, hb⟩]
      · simp only [hb, dite_false]; rfl
    · simp only [SimpleCode.build_single (⟨first.1.toNat, ha⟩ : Fin numSymbols)]
  · simp only [ha, dite_false]; rfl

@[inline] private def readPrefixCodeWith (build : Builder)
    (simpleReader : (n : Nat) → BitReader b → Except ClosedError (PrefixCode n × BitReader b))
    (numSymbols : Nat) (r : BitReader b) :
    Except ClosedError (PrefixCode numSymbols × BitReader b) := do
  let (simple, r) ← r.readBits 1
  if simple == 1 then
    simpleReader numSymbols r
  else do
    let (clc, r) ← readCodeLengthCodeWith build r
    let (lengths, r) ← LeanWebP.CodeLengths.readLengths clc numSymbols r
    let code ← build lengths
    return (code, r)

def readPrefixCode (numSymbols : Nat) (r : BitReader b) :
    Except ClosedError (PrefixCode numSymbols × BitReader b) :=
  readPrefixCodeWith (@Fast.PrefixCode.build) readSimple numSymbols r

theorem readPrefixCode_eq_ref (numSymbols : Nat) (r : BitReader b) :
    readPrefixCode numSymbols r = LeanWebP.CodeLengths.readPrefixCode numSymbols r := by
  have h : @Fast.PrefixCode.build = @LeanWebP.PrefixCode.build := by
    funext n lengths
    exact Fast.PrefixCode.build_eq_ref lengths
  unfold readPrefixCode
  have hs : @readSimple b = readSimpleWith (@LeanWebP.PrefixCode.build) := by
    funext n r
    exact readSimple_eq n r
  rw [h, hs]
  rfl'

end LeanWebP.Fast.CodeLengths
