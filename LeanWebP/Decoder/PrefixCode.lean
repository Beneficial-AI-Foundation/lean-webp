/-
Canonical prefix (Huffman) codes: validation and decoding.

**This is the CVE-2023-4863 area.** libwebp's bug lived in its two-level lookup
table, whose size was computed by a counting pass that diverged from the filling
pass. v1 here uses the counts/offsets canonical decoder instead -- no lookup
table at all -- so there is no second size to disagree with. It is slower per
symbol; `docs/DESIGN.md` records the trade-off. (The brief called this file
`HuffmanTable.lean`; it is named for what it contains, since it contains no
table.)

Two safety properties are structural rather than argued:

* **Decoded symbols are in the alphabet.** `symbols` holds `Fin n`, so a decode
  cannot yield a symbol index outside the alphabet -- which is the value that
  would go on to index a pixel or distance table.
* **Over-subscription is refused at construction.** `build` admits only code
  length assignments whose Kraft sum is exactly saturated, so a decoder is never
  built from lengths that describe more codes than the bit space allows.
-/
import LeanWebP.Error
import LeanWebP.Spec.Huffman
import LeanWebP.Decoder.BitReader

namespace LeanWebP

open LeanWebP.Spec

/-- Code lengths run 1..15, so counts are indexed 0..15 with slot 0 unused. -/
abbrev lengthSlots : Nat := Spec.maxCodeLength + 1

/-- How many symbols are coded at lengths `len` through `maxCodeLength`.

Used as the canonical decoder's loop invariant: the running symbol index plus the
symbols still to come never exceeds the array being indexed. -/
def sumFrom (counts : Vector Nat lengthSlots) (len : Nat) : Nat :=
  if h : len < lengthSlots then counts[len]'h + sumFrom counts (len + 1) else 0
termination_by lengthSlots - len
decreasing_by omega

theorem sumFrom_step (counts : Vector Nat lengthSlots) (len : Nat)
    (h : len < lengthSlots) :
    sumFrom counts len = counts[len]'h + sumFrom counts (len + 1) := by
  rw [sumFrom]
  simp [h]

theorem count_le_sumFrom (counts : Vector Nat lengthSlots) (len : Nat)
    (h : len < lengthSlots) : counts[len]'h ≤ sumFrom counts len := by
  rw [sumFrom_step counts len h]
  omega

/-- A decoder for one prefix code over an alphabet of `n` symbols. -/
inductive PrefixCode (n : Nat) where
  /-- A code with a single symbol consumes no bits. VP8L encodes this case
  explicitly in the bitstream (the "simple code" form), which is the only way
  this constructor is produced. -/
  | single (s : Fin n)
  /-- A complete canonical code: symbol counts per length, and the symbols in
  canonical order (by length, then by symbol).

  `hfit` ties the two together: the counts account for no more symbols than the
  array holds. It is what makes decoding's index bound structural, so a decoder
  cannot be built without it. -/
  | canonical (counts : Vector Nat lengthSlots) (symbols : Array (Fin n))
      (hfit : sumFrom counts 1 ≤ symbols.size)

namespace PrefixCode

/-- Tally how many symbols take each code length, refusing any length beyond the
format's maximum. -/
def tally {n : Nat} (lengths : Vector Nat n) :
    Except ClosedError (Vector Nat lengthSlots) :=
  lengths.foldlM (fun counts len =>
    if h : len < lengthSlots then
      pure (counts.set len (counts[len]'h + 1) h)
    else
      throw (ClosedError.invalidHuffman
        s!"code length {len} exceeds the maximum of {Spec.maxCodeLength}"))
    (Vector.replicate lengthSlots 0)

/-- Walk the Kraft sum, refusing an over-subscribed assignment the moment it
exceeds the available bit space. Returns the unused space: zero means the code is
complete, positive means incomplete.

This is the check libwebp got wrong by computing it over the first-level table
only. Here there is one computation and nothing for it to disagree with. -/
def kraftWalk (counts : Vector Nat lengthSlots) (len available : Nat) :
    Except ClosedError Nat :=
  if h : len < lengthSlots then
    let used := counts[len]'h
    let room := available * 2
    if used > room then
      throw (ClosedError.invalidHuffman
        s!"over-subscribed at length {len}: {used} codes need more space than the {room} available")
    else
      kraftWalk counts (len + 1) (room - used)
  else
    return available
termination_by lengthSlots - len
decreasing_by omega

/-- Symbols of exactly length `len`, in increasing symbol order. -/
def symbolsOfLength {n : Nat} (lengths : Vector Nat n) (len : Nat) : Array (Fin n) :=
  Fin.foldl n (fun acc i => if lengths[i] == len then acc.push i else acc) #[]

/-- All coded symbols in canonical order: by length, then by symbol. -/
def canonicalOrder {n : Nat} (lengths : Vector Nat n) : Array (Fin n) :=
  (List.range' 1 Spec.maxCodeLength).foldl
    (fun acc len => acc ++ symbolsOfLength lengths len) #[]

/-- Build a decoder from a code length assignment.

Refuses, with a reason: a length above 15, an over-subscribed assignment, an
assignment where no symbol is coded, and an incomplete assignment.

An assignment naming exactly one symbol becomes a zero-bit code, matching
libwebp: `BuildHuffmanTable` in `src/utils/huffman_utils.c` special-cases one
coded value with `code.bits = 0`. Its Kraft sum is not saturated, so the
completeness test is applied only from two symbols upward -- which also matches
libwebp, whose test is that the tree is full (`num_nodes == 2 * leaves - 1`). -/
def build {n : Nat} (lengths : Vector Nat n) : Except ClosedError (PrefixCode n) := do
  let counts ← tally lengths
  let unused ← kraftWalk counts 1 1
  let symbols := canonicalOrder lengths
  if symbols.isEmpty then
    throw (ClosedError.invalidHuffman "no symbol is assigned a code")
  else if symbols.size == 1 then
    match symbols[0]? with
    | some s => return .single s
    | none => throw (ClosedError.invalidHuffman "single-symbol code has no symbol")
  else if unused != 0 then
    throw (ClosedError.invalidHuffman
      "incomplete code: the length assignment does not saturate the code space")
  else if hfit : sumFrom counts 1 ≤ symbols.size then
    return .canonical counts symbols hfit
  else
    -- Cannot fire for a correctly tallied assignment, since both sides count the
    -- same symbols. It is checked here, once and in O(16), rather than left as a
    -- bound the per-symbol decoding loop has to defend against; see
    -- `Proofs.kraftWalk_sound` for the lemma that would retire it.
    throw (ClosedError.invalidHuffman
      "symbol count disagrees with the length tally")

/-- One step of canonical decoding, following the counts/offsets method.

Bits arrive most-significant-first within a code, as in DEFLATE, so each bit read
is appended at the bottom of the accumulating code and the whole code shifts left
between lengths.

The `first ≤ code` guard is not redundant. On `Nat`, `code - first` truncates to
zero rather than going negative, and a truncated zero would compare below `count`
and return the wrong symbol. The guard makes that impossible instead of relying
on an invariant holding.

The symbol lookup needs no bounds check. `hinv` says the running index plus the
symbols still to come fit inside the array; a match consumes fewer than `count` of
those, and `count` is part of what is still to come. -/
private def step {n : Nat} {b : ByteArray}
    (counts : Vector Nat lengthSlots) (symbols : Array (Fin n)) (r : BitReader b)
    (len code first index : Nat)
    (hinv : index + sumFrom counts len ≤ symbols.size) :
    Except ClosedError (Fin n × BitReader b) :=
  if h : len < lengthSlots then do
    let (bit, r') ← r.readBit
    let code := code ||| bit.toNat
    let count := counts[len]'h
    if hmatch : first ≤ code ∧ code - first < count then
      have hidx : index + (code - first) < symbols.size := by
        have := count_le_sumFrom counts len h
        omega
      return (symbols[index + (code - first)]'hidx, r')
    else
      step counts symbols r' (len + 1) (code * 2) ((first + count) * 2) (index + count)
        (by rw [sumFrom_step counts len h] at hinv; omega)
  else
    throw (ClosedError.invalidHuffman
      s!"no code matched within {Spec.maxCodeLength} bits")
termination_by lengthSlots - len
decreasing_by omega

/-- Decode one symbol. A single-symbol code consumes no bits. -/
def decodeSymbol {n : Nat} {b : ByteArray} (pc : PrefixCode n) (r : BitReader b) :
    Except ClosedError (Fin n × BitReader b) :=
  match pc with
  | .single s => .ok (s, r)
  | .canonical counts symbols hfit => step counts symbols r 1 0 0 0 (by omega)

end PrefixCode
end LeanWebP
