/-
Security · Prefix codes.

A WebP lossless file describes its own decoding tables ("prefix codes", also
called Huffman codes). A crafted file that describes an impossible table is how
the 2023 libwebp attack (CVE-2023-4863) worked. These specs say what this
decoder guarantees about tables taken from an untrusted file.
-/
import CODE.LeanWebP.Decoder.PrefixCode
import CODE.LeanWebP.Decoder.Fast.CodeLengths
import CODE.LeanWebP.Decoder.Lookup8
import CODE.LeanWebP.Spec.Huffman

namespace LeanWebPSpec

open LeanWebP

/--PRIMARY SPEC
A WebP file carries its own decoding tables. Every table with two or more symbols that the decoder
reads from a file and uses is built from code lengths of at most 15 bits that add up to exactly the
space available (the "Kraft condition" in the format's rules), so it is complete and not over-full;
an over-full table is never used. This holds for the decoder's table check, for the table builder
the decoder runs, and for every table the decoder reads from a file.
-/
def kraft_condition_of_walk : Prop :=
  (∀ {n : Nat} (lengths : Vector Nat n),
    PrefixCode.kraftWalk (PrefixCode.countsOf lengths) 1 1 = .ok 0 →
    Spec.kraftFrom lengths 1 = 2 ^ Spec.maxCodeLength) ∧
  (∀ {n : Nat} (lengths : Vector Nat n) {counts : Vector Nat lengthSlots}
      {symbols : Array (Fin n)} {hfit : sumFrom counts 1 ≤ symbols.size},
    Fast.PrefixCode.build lengths = .ok (.canonical counts symbols hfit) →
    (∀ i (h : i < n), lengths[i] ≤ Spec.maxCodeLength) ∧
    Spec.kraftFrom lengths 1 = 2 ^ Spec.maxCodeLength) ∧
  (∀ {n : Nat} {b : ByteArray} (r : BitReader b) {counts : Vector Nat lengthSlots}
      {symbols : Array (Fin n)} {hfit : sumFrom counts 1 ≤ symbols.size} {r' : BitReader b},
    Fast.CodeLengths.readPrefixCode n r = .ok (.canonical counts symbols hfit, r') →
    ∃ lengths : Vector Nat n,
      (∀ i (h : i < n), lengths[i] ≤ Spec.maxCodeLength) ∧
      counts = PrefixCode.countsOf lengths ∧ symbols = PrefixCode.canonicalOrder lengths ∧
      Spec.kraftFrom lengths 1 = 2 ^ Spec.maxCodeLength)

/--PRIMARY SPEC
The Kraft condition the decoder checks, counted by code length, equals the textbook form, which adds
2^(15 - length) for every symbol that has a code. So every table with two or more symbols that the
decoder reads from a file and uses also fills the code space exactly in the textbook form.
-/
def kraft_forms_agree : Prop :=
  (∀ {n : Nat} (lengths : Vector Nat n),
    (∀ i (h : i < n), lengths[i] ≤ Spec.maxCodeLength) →
    Spec.kraftSumBySymbol lengths.toList = Spec.kraftFrom lengths 1) ∧
  (∀ {n : Nat} {b : ByteArray} (r : BitReader b) {counts : Vector Nat lengthSlots}
      {symbols : Array (Fin n)} {hfit : sumFrom counts 1 ≤ symbols.size} {r' : BitReader b},
    Fast.CodeLengths.readPrefixCode n r = .ok (.canonical counts symbols hfit, r') →
    ∃ lengths : Vector Nat n,
      counts = PrefixCode.countsOf lengths ∧ symbols = PrefixCode.canonicalOrder lengths ∧
      Spec.kraftSumBySymbol lengths.toList = 2 ^ Spec.maxCodeLength)

/-- The symbols a decoding table gives a code: its one symbol, or its sorted symbol list. -/
def tableSymbols {n : Nat} : PrefixCode n → Array (Fin n)
  | .single s => #[s]
  | .canonical _ symbols _ => symbols

/--PRIMARY SPEC
Whenever the decoder reads a symbol with a decoding table, the symbol it gets is one of the symbols
that table gives a code, never a number outside the table's range. This holds for the reference
symbol reader and for the table reader the decoder runs (`Lookup8.decode`).
-/
def decodeSymbol_in_alphabet : Prop :=
  (∀ {n : Nat} {b : ByteArray} (pc : PrefixCode n) (r : BitReader b) {s : Fin n}
      {r' : BitReader b},
    pc.decodeSymbol r = .ok (s, r') → s.val < n ∧ s ∈ tableSymbols pc) ∧
  (∀ {n : Nat} {b : ByteArray} (pc : PrefixCode n) (t : Option (Lookup8.Table pc))
      (r : BitReader b) {s : Fin n} {r' : BitReader b},
    Lookup8.decode pc t r = .ok (s, r') → s.val < n ∧ s ∈ tableSymbols pc)

/--PRIMARY SPEC
When the decoder looks a code up in a table's sorted list of symbols, it reads a position inside the
list, provided its running count is consistent: the symbols still to come fit in the list, and the
code is one of those of the current length. Reading a symbol with a table, by the reference reader or
by the table reader the decoder runs (`Lookup8.decode`), fails only because the input ran out or
because no code matched within 15 bits; there is no other failure, such as an index out of range.
-/
def canonical_lookup_in_range : Prop :=
  (∀ {n : Nat} {counts : Vector Nat lengthSlots} {symbols : Array (Fin n)}
    {len index offset : Nat} (hlen : len < lengthSlots),
    index + sumFrom counts len ≤ symbols.size →
    offset < counts[len]'hlen →
    index + offset < symbols.size) ∧
  (∀ {n : Nat} {b : ByteArray} (pc : PrefixCode n) (r : BitReader b) {e : ClosedError},
    pc.decodeSymbol r = .error e →
    e.val = .truncated ∨
      e.val = .invalidHuffman s!"no code matched within {Spec.maxCodeLength} bits") ∧
  (∀ {n : Nat} {b : ByteArray} (pc : PrefixCode n) (t : Option (Lookup8.Table pc))
      (r : BitReader b) {e : ClosedError},
    Lookup8.decode pc t r = .error e →
    e.val = .truncated ∨
      e.val = .invalidHuffman s!"no code matched within {Spec.maxCodeLength} bits")

end LeanWebPSpec
