/-
Prefix code properties -- the CVE-2023-4863 area.

Two of these are free, and it is worth being precise about why, because "free"
here means the structure rules the failure out rather than that the failure was
unimportant.

The value libwebp's bug ultimately corrupted memory with was a *table index*
derived from a symbol. In this decoder a decoded symbol has type `Fin n`, so it
cannot be outside its alphabet: the thing that would go on to index a colour
cache, a distance table or a pixel buffer is in range by construction, at every
use, without a check. That is the property worth having, and it holds for every
caller rather than at the points someone remembered to validate.

What is *not* free is that the canonical decoder's internal index into its sorted
symbol array stays in range. That is currently a runtime check with an error
branch, and the theorem that the branch is unreachable for codes accepted by
`build` is stated below and not yet proved.
-/
import LeanWebP.Decoder.PrefixCode

namespace LeanWebP.Proofs

open LeanWebP

/-- A decoded symbol always lies in the alphabet. True by the return type; stated
so the property is citable and so a future change to the signature breaks here
rather than silently. -/
theorem decodeSymbol_in_alphabet {n : Nat} {b : ByteArray}
    (pc : PrefixCode n) (r : BitReader b) {s : Fin n} {r' : BitReader b}
    (_h : pc.decodeSymbol r = .ok (s, r')) :
    s.val < n := s.isLt

/-- A single-symbol code consumes no input, so callers that loop on
`bitsRemaining` must not assume every symbol costs at least one bit. Recorded
because it is a termination hazard for the LZ77 and meta-prefix loops: a loop
whose measure is only the bit position would not decrease here. -/
theorem single_consumes_nothing {n : Nat} {b : ByteArray} (s : Fin n) (r : BitReader b) :
    (PrefixCode.single s).decodeSymbol r = .ok (s, r) := rfl

/-- Canonical decoding never indexes outside its symbol array.

**Discharged by construction**, and this is the lemma that does it: the decoding
loop carries `index + sumFrom counts len ≤ symbols.size`, a match consumes fewer
than `counts[len]` of the symbols still to come, and `counts[len]` is part of
that remainder.

This replaces an earlier `decode_index_in_range`, which was a `sorry` asserting
that a runtime check in the per-symbol loop never fired. The check is gone: the
loop has no index error branch at all, and what remains is a single O(16) test at
construction time (`PrefixCode.canonical`'s `hfit` field). -/
theorem canonical_lookup_in_range {n : Nat} {counts : Vector Nat lengthSlots}
    {symbols : Array (Fin n)} {len index offset : Nat} (hlen : len < lengthSlots)
    (hinv : index + sumFrom counts len ≤ symbols.size)
    (hoff : offset < counts[len]'hlen) :
    index + offset < symbols.size := by
  have := count_le_sumFrom counts len hlen
  omega

/-!
### The two remaining obligations

Both are **true as stated and unproved**. They replace an earlier statement,
`build_rejects_oversubscribed`, which claimed that `build` refuses every
assignment failing `Spec.validLengths`. That statement was **false**: `build`
accepts an assignment naming exactly one symbol, as a zero-bit code, matching
libwebp -- and such an assignment does not saturate the Kraft sum. Lengths
`#[0,5,0]` are a counterexample, with `kraftSum = 1024` against `2^15`. A `sorry`
under a false claim is worse than no claim, and removing it mattered more than
the count going down.
-/

/-- The two computations of "how many symbols are coded" agree: the length tally
and the canonical ordering.

This is what `build`'s construction-time `hfit` check establishes by computation.
Proving it would retire that check.

Status: statement only. The approach that looks most tractable is to derive the
counts *from* the canonical order rather than tallying the lengths independently,
so the correspondence becomes a single fold invariant instead of a relation
between two separate traversals -- at the cost of one lemma about how `sumFrom`
changes when a slot is incremented. -/
theorem tally_matches_order {n : Nat} (lengths : Vector Nat n)
    (counts : Vector Nat lengthSlots) (_htally : PrefixCode.tally lengths = .ok counts) :
    sumFrom counts 1 = (PrefixCode.canonicalOrder lengths).size := by
  sorry

/-- The implementation's incremental Kraft walk agrees with the declarative Kraft
sum in `Spec/Huffman.lean`.

This is the link between the specification humans review and the code that runs,
and it is the sharpest remaining gap in the project. `kraftWalk` refuses the
moment the running total exceeds the space available, which is the CVE-2023-4863
bug class; what is unproved is that doing so is equivalent to the Kraft equality
the spec states.

Status: statement only. The invariant to prove is that
`Σ_{j=len}^{15} counts[j] * 2^(15-j) + available` is preserved by each step of the
walk, by induction on `lengthSlots - len`. -/
theorem kraftWalk_sound {n : Nat} (lengths : Vector Nat n)
    (counts : Vector Nat lengthSlots)
    (_htally : PrefixCode.tally lengths = .ok counts) :
    PrefixCode.kraftWalk counts 1 1 = .ok 0 ↔
      Spec.kraftSum lengths.toList = 2 ^ Spec.maxCodeLength := by
  sorry

end LeanWebP.Proofs
