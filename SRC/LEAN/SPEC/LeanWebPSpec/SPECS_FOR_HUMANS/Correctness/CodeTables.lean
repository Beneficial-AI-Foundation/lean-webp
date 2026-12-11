/-
Correctness · Code tables.

How the decoder builds a decoding table from the code lengths in a file agrees
with the format specification's counting.
-/
import CODE.LeanWebP.Decoder.PrefixCode
import CODE.LeanWebP.Decoder.Fast.CodeLengths
import CODE.LeanWebP.Spec.Huffman

namespace LeanWebPSpec

open LeanWebP

/--PRIMARY SPEC
For every code length, the list of symbols the decoder collects for that length is exactly as long
as the number of symbols the format's rules count for it. This holds for the reference table builder
and for the one-pass scan the decoder runs (`Fast.FusedBuilder.scan`): when the scan accepts the code
lengths, its count of unused symbols and the size of each of its per-length lists are the counts the
format's rules give.
-/
def symbols_match_count : Prop :=
  (∀ {n : Nat} (lengths : Vector Nat n) (len : Nat),
    (PrefixCode.symbolsOfLength lengths len).size = Spec.countOf lengths len) ∧
  (∀ {n : Nat} (lengths : Vector Nat n) {zeros : Nat} {buckets : Fast.FusedBuilder.Buckets n},
    Fast.FusedBuilder.scan lengths 0 0 (Vector.replicate lengthSlots #[]) = .ok (zeros, buckets) →
    zeros = Spec.countOf lengths 0 ∧
    ∀ (len : Nat) (h : len < lengthSlots), 0 < len →
      (buckets[len]'h).size = Spec.countOf lengths len)

/--PRIMARY SPEC
Two ways the decoder counts the symbols that have a code give the same number: adding up its tally
for each code length gives the length of its sorted list of symbols. This holds for the reference
table builder and for the table finisher the decoder runs (`Fast.FusedBuilder.finish`), whatever
per-length lists it is given.
-/
def tally_matches_order : Prop :=
  (∀ {n : Nat} (lengths : Vector Nat n),
    sumFrom (PrefixCode.countsOf lengths) 1 = (PrefixCode.canonicalOrder lengths).size) ∧
  (∀ {n : Nat} (zeros : Nat) (buckets : Fast.FusedBuilder.Buckets n),
    sumFrom (Fast.FusedBuilder.countsFromBuckets zeros buckets) 1 =
      (Fast.FusedBuilder.flatten buckets 1).size)

/--PRIMARY SPEC
A decoding table with only one symbol gives that symbol without reading anything from the file.
Every table the decoder builds that has only one symbol is of this one-symbol form: the table
builder, the two-symbol "simple" code, and every table the decoder reads from a file give a table
that reads bits only when it has at least two symbols.
-/
def single_consumes_nothing : Prop :=
  (∀ {n : Nat} {b : ByteArray} (s : Fin n) (r : BitReader b),
    (PrefixCode.single s).decodeSymbol r = .ok (s, r)) ∧
  (∀ {n : Nat} (zeros : Nat) (buckets : Fast.FusedBuilder.Buckets n)
      {counts : Vector Nat lengthSlots} {symbols : Array (Fin n)}
      {hfit : sumFrom counts 1 ≤ symbols.size},
    Fast.FusedBuilder.finish zeros buckets = .ok (.canonical counts symbols hfit) →
    2 ≤ symbols.size) ∧
  (∀ {n : Nat} (a b : Fin n) {counts : Vector Nat lengthSlots} {symbols : Array (Fin n)}
      {hfit : sumFrom counts 1 ≤ symbols.size},
    Fast.SimpleCode.pair a b = .canonical counts symbols hfit → 2 ≤ symbols.size) ∧
  (∀ {n : Nat} {b : ByteArray} (r : BitReader b) {counts : Vector Nat lengthSlots}
      {symbols : Array (Fin n)} {hfit : sumFrom counts 1 ≤ symbols.size} {r' : BitReader b},
    Fast.CodeLengths.readPrefixCode n r = .ok (.canonical counts symbols hfit, r') →
    2 ≤ symbols.size)

end LeanWebPSpec
