/-
Correctness · Code tables.

How the decoder builds a decoding table from the code lengths in a file agrees
with the format specification's counting.
-/
import CODE.LeanWebP.Decoder.PrefixCode
import CODE.LeanWebP.Spec.Huffman

namespace LeanWebPSpec

open LeanWebP

/--PRIMARY SPEC
For every code length, the list of symbols the decoder collects for that length is exactly as long
as the number of symbols the format's rules count for it.
-/
def symbols_match_count : Prop :=
  ∀ {n : Nat} (lengths : Vector Nat n) (len : Nat),
    (PrefixCode.symbolsOfLength lengths len).size = Spec.countOf lengths len

/--PRIMARY SPEC
Two ways the decoder counts the symbols that have a code give the same number: adding up its tally
for each code length gives the length of its sorted list of symbols.
-/
def tally_matches_order : Prop :=
  ∀ {n : Nat} (lengths : Vector Nat n),
    sumFrom (PrefixCode.countsOf lengths) 1 = (PrefixCode.canonicalOrder lengths).size

/--PRIMARY SPEC
A decoding table with only one symbol gives that symbol without reading anything from the file.
-/
def single_consumes_nothing : Prop :=
  ∀ {n : Nat} {b : ByteArray} (s : Fin n) (r : BitReader b),
    (PrefixCode.single s).decodeSymbol r = .ok (s, r)

end LeanWebPSpec
