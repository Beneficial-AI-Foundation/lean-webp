/-
Reading a prefix code out of the bitstream.

A VP8L prefix code arrives in one of two forms (RFC 9649 §3):

* **Simple** -- one or two symbols given literally, each getting a 1-bit length.
* **Normal** -- the code's own lengths are prefix-coded by a 19-symbol
  "code-length code", which is itself given as 3-bit lengths in a fixed order.

Both forms end at `PrefixCode.build`, which is where validity is decided. The
simple form in particular does not construct a code directly: it writes 1s into a
length assignment and hands that to the same builder, exactly as libwebp does.
That matters for correctness, because the canonical order sorts by symbol within
a length -- so for two symbols the *smaller* one gets code 0 regardless of which
was read first -- and because two equal symbols collapse to a single coded
symbol, hence a zero-bit code.

**Known divergence from libwebp.** In the simple form, a symbol value may exceed
the alphabet size (it is read as 8 bits, so up to 255, against alphabets as small
as 24). libwebp tolerates this: it writes into a scratch buffer shared by all
five codes of a group and sized by the largest of them, then builds the code over
only the first `alphabet_size` entries, so the out-of-range symbol is silently
ignored. That write is in bounds only because of that non-local sizing
invariant -- nothing local to the simple-code branch establishes it.

This decoder refuses such a stream instead. No valid encoder emits an
out-of-range symbol, the stream is unambiguously malformed, and refusing is the
behaviour the project exists to provide. If a real file in libwebp's corpus ever
trips this, that is evidence to revisit, and this note says what to change.
-/
import CODE.LeanWebP.Error
import CODE.LeanWebP.Spec.Format
import CODE.LeanWebP.Decoder.BitReader
import CODE.LeanWebP.Decoder.PrefixCode

namespace LeanWebP

open LeanWebP.Spec

namespace CodeLengths

variable {b : ByteArray}

/-- Read the 3-bit lengths of the code-length code, in the format's fixed order. -/
private def readOrderedLengths (r : BitReader b) (i count : Nat)
    (acc : Vector Nat numCodeLengthCodes) :
    Except ClosedError (Vector Nat numCodeLengthCodes × BitReader b) :=
  if hi : i < count then do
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

/-- Read the 19-symbol code that encodes a prefix code's own lengths. -/
def readCodeLengthCode (r : BitReader b) :
    Except ClosedError (PrefixCode numCodeLengthCodes × BitReader b) := do
  let (rawCount, r) ← r.readBits 4
  let count := rawCount.toNat + 4
  -- 4 bits plus 4 cannot exceed 19, so this cannot fire; it is here so the bound
  -- is stated locally rather than inferred from the field width.
  if count > numCodeLengthCodes then
    throw (ClosedError.invalidHuffman "too many code-length codes")
  let (lengths, r) ← readOrderedLengths r 0 count (Vector.replicate numCodeLengthCodes 0)
  let code ← PrefixCode.build lengths
  return (code, r)

/-- Decode code lengths until the alphabet is filled or the symbol budget runs
out.

Terminates on `numSymbols - out.size`. Note that the bit position is *not* a
usable measure here: a single-symbol code-length code consumes no bits at all
(`Proofs.single_consumes_nothing`), so a loop measured in bits would not
decrease. Every iteration instead appends at least one length -- one for a
literal, at least three for a run, by `RepeatCode.offset_pos`. -/
private def lengthsLoop (clc : PrefixCode numCodeLengthCodes) (numSymbols : Nat)
    (r : BitReader b) (out : Array Nat) (budget prevLen : Nat) :
    Except ClosedError (Array Nat × BitReader b) :=
  if hroom : out.size < numSymbols then
    if budget = 0 then
      -- `max_symbol` reached: the remaining lengths stay zero.
      .ok (out, r)
    else do
      let (sym, r₁) ← clc.decodeSymbol r
      let code := sym.val
      if code < codeLengthLiterals then
        lengthsLoop clc numSymbols r₁ (out.push code) (budget - 1)
          (if code != 0 then code else prevLen)
      else
        match hrc : RepeatCode.ofSymbol code with
        | none =>
            throw (ClosedError.invalidHuffman s!"unknown code-length symbol {code}")
        | some rc => do
            let (extra, r₂) ← r₁.readBits rc.extraBits
            let runLength := extra.toNat + rc.offset
            if hfit : out.size + runLength ≤ numSymbols then
              let fill := if rc.repeatsPrevious then prevLen else 0
              have : 0 < runLength := by
                have := rc.offset_pos
                omega
              lengthsLoop clc numSymbols r₂ (out ++ Array.replicate runLength fill)
                (budget - 1) prevLen
            else
              throw (ClosedError.invalidHuffman
                "a repeat run would extend past the end of the alphabet")
  else
    .ok (out, r)
termination_by numSymbols - out.size
decreasing_by
  · simp only [Array.size_push]; omega
  · simp only [Array.size_append, Array.size_replicate]; omega

/-- Read `numSymbols` code lengths using an already-built code-length code.

The optional `max_symbol` field lets a stream say that only the first few symbols
are coded; the rest are left at zero. It is read here, after the code-length code
and before the lengths, matching the bitstream order. -/
def readLengths (clc : PrefixCode numCodeLengthCodes) (numSymbols : Nat) (r : BitReader b) :
    Except ClosedError (Vector Nat numSymbols × BitReader b) := do
  let (useMax, r) ← r.readBits 1
  let (budget, r) ←
    if useMax == 1 then do
      let (widthField, r) ← r.readBits 3
      let (rawMax, r) ← r.readBits (2 + 2 * widthField.toNat)
      let maxSymbol := 2 + rawMax.toNat
      if maxSymbol > numSymbols then
        throw (ClosedError.invalidHuffman
          s!"max_symbol {maxSymbol} exceeds the {numSymbols}-symbol alphabet")
      else
        pure ((maxSymbol, r) : Nat × BitReader b)
    else
      pure ((numSymbols, r) : Nat × BitReader b)
  let (out, r) ← lengthsLoop clc numSymbols r #[] budget defaultCodeLength
  let padded := out ++ Array.replicate (numSymbols - out.size) 0
  if h : padded.size = numSymbols then
    return (⟨padded, h⟩, r)
  else
    throw (ClosedError.invalidHuffman "code length count does not match the alphabet")

/-- Read the simple form: one or two literal symbols, each at length 1.

Both go through `PrefixCode.build`, so symbol ordering and the two-equal-symbols
case are handled by the validated builder rather than here. -/
private def readSimple (numSymbols : Nat) (r : BitReader b) :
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
    let code ← PrefixCode.build lengths
    return (code, r)
  else do
    let code ← PrefixCode.build lengths
    return (code, r)

/-- Read one prefix code over an alphabet of `numSymbols` symbols. -/
def readPrefixCode (numSymbols : Nat) (r : BitReader b) :
    Except ClosedError (PrefixCode numSymbols × BitReader b) := do
  let (simple, r) ← r.readBits 1
  if simple == 1 then
    readSimple numSymbols r
  else do
    let (clc, r) ← readCodeLengthCode r
    let (lengths, r) ← readLengths clc numSymbols r
    let code ← PrefixCode.build lengths
    return (code, r)

end CodeLengths
end LeanWebP
