/-
Correctness · Code tables.

How the decoder builds a decoding table from the code lengths in a file agrees
with the format specification's counting.
-/
import CODE.LeanWebP.Decoder.PrefixCode
import CODE.LeanWebP.Decoder.Fast.CodeLengths
import CODE.LeanWebP.Decoder.Fast.StreamBuckets
import CODE.LeanWebP.Decoder.Lookup8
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

/--PRIMARY SPEC
The decoder accepts every table whose code lengths are at most 15 and fill the code space exactly
(the Kraft condition), and builds from them the canonical code the format describes: the count of
symbols of each length, and the symbols sorted by code length, then by symbol.
-/
def complete_codes_accepted : Prop :=
  ∀ {n : Nat} (lengths : Vector Nat n),
    (∀ i (h : i < n), lengths[i] ≤ Spec.maxCodeLength) →
    Spec.kraftFrom lengths 1 = 2 ^ Spec.maxCodeLength →
    PrefixCode.kraftWalk (PrefixCode.countsOf lengths) 1 1 = .ok 0 ∧
    Fast.PrefixCode.build lengths =
      .ok (.canonical (PrefixCode.countsOf lengths) (PrefixCode.canonicalOrder lengths)
        (Nat.le_of_eq (PrefixCode.sumFrom_countsOf_eq lengths)))

/-- Symbol `a` comes before symbol `b` in canonical order: a shorter code first, and among codes of
the same length, the smaller symbol first. -/
def canonLt {n : Nat} (lengths : Vector Nat n) (a b : Fin n) : Prop :=
  lengths[a] < lengths[b] ∨ (lengths[a] = lengths[b] ∧ a.val < b.val)

/-- The states of the streamed table builder (`Fast.StreamBuckets.run`): it starts with empty lists,
and each step records `k` more code lengths equal to `x`, a single length or a repeat run, as the
decoder reads them. `out` is the code lengths read so far. -/
inductive StreamedState {n : Nat} : Array Nat → Fast.FusedBuilder.Buckets n → Prop
  | start : StreamedState #[] (Vector.replicate lengthSlots #[])
  | step {out : Array Nat} {bs : Fast.FusedBuilder.Buckets n} (k x : Nat) (hx : x < lengthSlots)
      (h : out.size + k ≤ n) :
      StreamedState out bs →
      StreamedState (out ++ Array.replicate k x) (Fast.StreamBuckets.run bs out.size k x hx h)

/--PRIMARY SPEC
The list of symbols the decoder collects for a code length holds exactly the symbols of that length,
in increasing symbol order; the one-pass scan the decoder runs (`Fast.FusedBuilder.scan`) collects
the same lists; so does the streamed builder the decoder runs while it reads the code lengths
(`Fast.StreamBuckets.run`), with any lengths not yet read counted as 0; and the decoder's full sorted
list of symbols is ordered by code length, then by symbol.
-/
def symbol_lists_are_canonical : Prop :=
  (∀ {n : Nat} (lengths : Vector Nat n) (len : Nat) (s : Fin n),
    s ∈ PrefixCode.symbolsOfLength lengths len ↔ lengths[s] = len) ∧
  (∀ {n : Nat} (lengths : Vector Nat n) (len : Nat),
    (PrefixCode.symbolsOfLength lengths len).toList.Pairwise (fun a b => a.val < b.val)) ∧
  (∀ {n : Nat} (lengths : Vector Nat n) {zeros : Nat} {buckets : Fast.FusedBuilder.Buckets n},
    Fast.FusedBuilder.scan lengths 0 0 (Vector.replicate lengthSlots #[]) = .ok (zeros, buckets) →
    ∀ (len : Nat) (h : len < lengthSlots), 0 < len →
      buckets[len] = PrefixCode.symbolsOfLength lengths len) ∧
  (∀ {n : Nat} {out : Array Nat} {bs : Fast.FusedBuilder.Buckets n},
    StreamedState out bs → ∀ (hn : out.size ≤ n) (len : Nat) (h : len < lengthSlots), 0 < len →
      bs[len] = PrefixCode.symbolsOfLength
        (⟨out ++ Array.replicate (n - out.size) 0, by simp; omega⟩ : Vector Nat n) len) ∧
  (∀ {n : Nat} (lengths : Vector Nat n),
    (PrefixCode.canonicalOrder lengths).toList.Pairwise (canonLt lengths))

/-- The first canonical code of each length: 0 at length 1, and at each next length, the first code
of the length before plus the number of codes of that length, doubled. -/
def firstCode (counts : Vector Nat lengthSlots) : Nat → Nat
  | 0 => 0
  | 1 => 0
  | len + 2 => (firstCode counts (len + 1) +
      (if h : len + 1 < lengthSlots then counts[len + 1] else 0)) * 2

/-- How many of the symbols `0 .. k-1` have code length `len`. -/
def countBelow {n : Nat} (lengths : Vector Nat n) (len : Nat) : Nat → Nat
  | 0 => 0
  | k + 1 => countBelow lengths len k + (if h : k < n then (if lengths[k] = len then 1 else 0) else 0)

/-- The canonical codeword of symbol `s`: the first code of its length plus the number of smaller
symbols with the same length. -/
def codeword {n : Nat} (lengths : Vector Nat n) (s : Fin n) : Nat :=
  firstCode (PrefixCode.countsOf lengths) lengths[s] + countBelow lengths lengths[s] s.val

/-- Read `k` bits, most significant first, appending them to `acc`. -/
def readMSB {b : ByteArray} (r : BitReader b) : Nat → Nat → Except ClosedError (Nat × BitReader b)
  | 0, acc => .ok (acc, r)
  | k + 1, acc => do
    let (bit, r₁) ← r.readBit
    readMSB r₁ k (acc * 2 + bit.toNat)

/--PRIMARY SPEC
Decoding with a table follows the format's canonical code. For a table the decoder builds from code
lengths, when the next L bits of the input, read most significant first, are the canonical codeword
of a symbol whose code length is L (the first code of that length plus the number of smaller symbols
of the same length), the decoder returns that symbol and consumes exactly those L bits. This holds
for the reference symbol reader and for the table reader the decoder runs (`Lookup8.decode`).
-/
def canonical_decoding : Prop :=
  ∀ {n : Nat} {b : ByteArray} (lengths : Vector Nat n) (counts : Vector Nat lengthSlots)
    (symbols : Array (Fin n)) (hfit : sumFrom counts 1 ≤ symbols.size)
    (s : Fin n) (r r' : BitReader b),
    Fast.PrefixCode.build lengths = .ok (.canonical counts symbols hfit) →
    1 ≤ lengths[s] →
    readMSB r lengths[s] 0 = .ok (codeword lengths s, r') →
    (PrefixCode.canonical counts symbols hfit).decodeSymbol r = .ok (s, r') ∧
    ∀ t : Option (Lookup8.Table (PrefixCode.canonical counts symbols hfit)),
      Lookup8.decode (PrefixCode.canonical counts symbols hfit) t r = .ok (s, r')

end LeanWebPSpec
