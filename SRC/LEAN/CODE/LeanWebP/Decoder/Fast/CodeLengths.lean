import CODE.LeanWebP.Decoder.CodeLengths
import CODE.LeanWebP.Decoder.Fast.PrefixCode
import CODE.LeanWebP.Decoder.Fast.SimpleCode
import CODE.LeanWebP.Decoder.Fast.StreamedDescriptors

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

/-- Ordered three-bit fields share one bounded word. At most nineteen
slots are possible; the scalar path handles any final fields outside the word. -/
private def orderedWord (base : BitReader b) (hr : PreparedWord.Fits base)
    (word : UInt64) (hw : word = PreparedWord.gather base hr) (off : Nat) (ho : off ≤ 56)
    (i count : Nat) (acc : Vector Nat numCodeLengthCodes) :
    Except ClosedError (Vector Nat numCodeLengthCodes × BitReader b) :=
  if hi : i < count then
    if ready : off ≤ 48 then
      let v := SmallBits.masked (PreparedWord.keyAt word (base.pos%8+off)) 3
      match codeLengthCodeOrder[i]? with
      | none => .error (ClosedError.invalidHuffman "code-length order index out of range")
      | some slot =>
        if hs : slot < numCodeLengthCodes then
          orderedWord base hr word hw (off+3) (by omega) (i+1) count (acc.set slot v.toNat hs)
        else .error (ClosedError.invalidHuffman "code-length order names an unknown slot")
    else readOrderedLengths (LengthReservoir.cursor base hr off ho) i count acc
  else .ok (acc,LengthReservoir.cursor base hr off ho)
termination_by count-i

private theorem orderedWord_eq (base : BitReader b) (hr : PreparedWord.Fits base)
    (word : UInt64) (hw : word = PreparedWord.gather base hr) (off : Nat) (ho : off ≤ 56)
    (i count : Nat) (acc : Vector Nat numCodeLengthCodes) :
    orderedWord base hr word hw off ho i count acc =
      readOrderedLengths (LengthReservoir.cursor base hr off ho) i count acc := by
  rw [orderedWord]
  split
  next hi =>
    split
    next ready =>
      rw [readOrderedLengths]
      simp only [hi,dite_true,LengthReservoir.readField hr word hw off 3 ready (by decide),bind,Except.bind]
      cases hslot : codeLengthCodeOrder[i]? with
      | none => rfl
      | some slot =>
        dsimp only
        split <;> first | rfl | apply orderedWord_eq
    next => rfl
  next h => rw [readOrderedLengths]; simp [h]
termination_by count-i

private def ordered (r : BitReader b) (i count : Nat) (acc : Vector Nat numCodeLengthCodes) :=
  if h : PreparedWord.Fits r then orderedWord r h (PreparedWord.gather r h) rfl 0 (by decide) i count acc
  else readOrderedLengths r i count acc

theorem readOrdered_eq_ref : @ordered b = @readOrderedLengths b := by
  funext r i count acc
  unfold ordered
  split
  · exact orderedWord_eq r _ _ rfl 0 (by decide) i count acc
  · rfl

@[specialize] private def readCodeLengthCodeWith (bits : BitReader b → Nat → Except ClosedError (UInt32 × BitReader b))
    (orderedReader : BitReader b → Nat → Nat → Vector Nat numCodeLengthCodes →
      Except ClosedError (Vector Nat numCodeLengthCodes × BitReader b)) (build : Builder) (r : BitReader b) :
    Except ClosedError (PrefixCode numCodeLengthCodes × BitReader b) := do
  let (rawCount, r) ← bits r 4
  let count := rawCount.toNat + 4
  if count > numCodeLengthCodes then
    throw (ClosedError.invalidHuffman "too many code-length codes")
  let (lengths, r) ← orderedReader r 0 count (Vector.replicate numCodeLengthCodes 0)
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
  let (twoSymbols, r) ← SmallBits.read r 1
  let (wideFirst, r) ← SmallBits.read r 1
  let (first, r) ← SmallBits.read r (if wideFirst == 1 then 8 else 1)
  let a ← simpleSymbol numSymbols first.toNat
  if twoSymbols == 1 then do
    let (second, r) ← SmallBits.read r 8
    let b ← simpleSymbol numSymbols second.toNat
    return (SimpleCode.pair a b, r)
  else return (.single a, r)

theorem readSimple_eq (numSymbols : Nat) (r : BitReader b) :
    readSimple numSymbols r = readSimpleWith (@LeanWebP.PrefixCode.build) numSymbols r := by
  unfold readSimple readSimpleWith simpleSymbol
  simp only [SmallBits.read_eq]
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

@[inline] private def readPrefixCodeWith (bits : BitReader b → Nat → Except ClosedError (UInt32 × BitReader b))
    (orderedReader : BitReader b → Nat → Nat → Vector Nat numCodeLengthCodes →
      Except ClosedError (Vector Nat numCodeLengthCodes × BitReader b))
    (descriptorReader : PrefixCode numCodeLengthCodes → (n : Nat) → BitReader b →
      Except ClosedError (PrefixCode n × BitReader b))
    (build : Builder)
    (simpleReader : (n : Nat) → BitReader b → Except ClosedError (PrefixCode n × BitReader b))
    (numSymbols : Nat) (r : BitReader b) :
    Except ClosedError (PrefixCode numSymbols × BitReader b) := do
  let (simple, r) ← bits r 1
  if simple == 1 then
    simpleReader numSymbols r
  else do
    let (clc, r) ← readCodeLengthCodeWith bits orderedReader build r
    descriptorReader clc numSymbols r

def readPrefixCode (numSymbols : Nat) (r : BitReader b) :
    Except ClosedError (PrefixCode numSymbols × BitReader b) :=
  readPrefixCodeWith SmallBits.read ordered StreamedDescriptors.read (@Fast.PrefixCode.build) readSimple numSymbols r

theorem readPrefixCode_eq_ref (numSymbols : Nat) (r : BitReader b) :
    readPrefixCode numSymbols r = LeanWebP.CodeLengths.readPrefixCode numSymbols r := by
  have h : @Fast.PrefixCode.build = @LeanWebP.PrefixCode.build := by
    funext n lengths
    exact Fast.PrefixCode.build_eq_ref lengths
  unfold readPrefixCode
  have hs : @readSimple b = readSimpleWith (@LeanWebP.PrefixCode.build) := by
    funext n r
    exact readSimple_eq n r
  have bits : @SmallBits.read b = BitReader.readBits := funext fun r => funext (SmallBits.read_eq r)
  have desc : @StreamedDescriptors.read b = (fun pc n r => do
      let (v,br) ← LeanWebP.CodeLengths.readLengths pc n r
      let code ← LeanWebP.PrefixCode.build v
      pure (code,br)) := by
    funext pc n r
    exact StreamedDescriptors.read_eq_ref pc n r
  rw [h, hs, bits, readOrdered_eq_ref, desc]
  rfl'

end LeanWebP.Fast.CodeLengths
