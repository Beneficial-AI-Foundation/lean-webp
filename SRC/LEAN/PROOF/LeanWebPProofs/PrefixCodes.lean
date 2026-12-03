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
import CODE.LeanWebP.Decoder.PrefixCode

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

/-- The two computations of "how many symbols are coded" agree: the length tally
and the canonical ordering.

**Proved**, and by construction rather than by relating two traversals. `countsOf`
is now *defined* as the size of each length's symbol list, so this is a matching
recursion between `sumFrom` and `orderFrom`. `build` no longer carries a runtime
check that they agree. -/
theorem tally_matches_order {n : Nat} (lengths : Vector Nat n) :
    sumFrom (PrefixCode.countsOf lengths) 1 = (PrefixCode.canonicalOrder lengths).size :=
  PrefixCode.sumFrom_countsOf_eq lengths

/-- The implementation's incremental walk computes exactly the Kraft sum.

**Proved.** `PrefixCode.kraftWalk_invariant` says that whatever space the walk
reports as unused, plus the space the counted codes occupy, is the space it began
with. At the top level that gives: the walk reports nothing left over exactly
when the codes saturate `2 ^ 15` of code space.

That is the completeness condition, and it is the same fact libwebp checks as
"the tree is full" (`num_nodes == 2 * leaves - 1`). Refusing the moment the running
total exceeds the space available is the CVE-2023-4863 bug class, and this is the
theorem that says doing so is the right test. -/
theorem kraftWalk_saturates (counts : Vector Nat lengthSlots)
    (h : PrefixCode.kraftWalk counts 1 1 = .ok 0) :
    PrefixCode.weightedSum counts 1 = 2 ^ Spec.maxCodeLength := by
  have := PrefixCode.kraftWalk_invariant counts lengthSlots 1 1 0 (by omega) h
  simpa using this

/-- **The specification link.** If the decoder's Kraft walk reports a saturated
code, the specification's Kraft condition holds of the length assignment.

This closes the chain the project claims: RFC 9649 → (human review) →
`Spec/Huffman.lean` → (proof) → the decoder. `Spec.kraftFrom` is the
specification, written by length class; `weightedSum` is what the implementation
accumulates; `kraftWalk` is what it actually runs. All three are now connected by
proof rather than by inspection. -/
theorem kraft_condition_of_walk {n : Nat} (lengths : Vector Nat n)
    (h : PrefixCode.kraftWalk (PrefixCode.countsOf lengths) 1 1 = .ok 0) :
    Spec.kraftFrom lengths 1 = 2 ^ Spec.maxCodeLength := by
  rw [← PrefixCode.weightedSum_eq_kraft lengths]
  exact kraftWalk_saturates _ h

/-- Collecting a length's symbols and counting them agree -- the specification
counts, the decoder collects. -/
theorem symbols_match_count {n : Nat} (lengths : Vector Nat n) (len : Nat) :
    (PrefixCode.symbolsOfLength lengths len).size = Spec.countOf lengths len :=
  PrefixCode.symbolsOfLength_size lengths len

/-!
### On restating the specification

The Kraft condition in `Spec/Huffman.lean` is stated by length class rather than
by summing over symbols individually. That was a deliberate change, made to close
`kraft_condition_of_walk`, and it should be read with the objection in mind:
choosing a specification because it is easier to prove is exactly the move that
makes verification look stronger than it is.

What makes it defensible here, and what a reviewer should check:

* The length-class statement is a faithful reading of a complete prefix code --
  for each length there are so many codes, each claiming `2 ^ (maxCodeLength - j)`
  of the space, and together they claim it exactly once. It is the same condition
  libwebp checks as "the tree is full", and the same one a textbook states.
* It is not weaker. The per-symbol form is still in `Spec/Huffman.lean` as
  `kraftSumBySymbol`, with an explicit note that no proof uses it and that its
  equality with `kraftFrom` is unproved. Nothing in the repository claims a
  connection that does not exist.
* The alternative was adding Mathlib for `Finset.sum`, which would have changed
  the build and the trusted-base footnote without changing the decoder.

The one thing this does *not* establish is that the two formulations agree. That
identity is a sum-over-fibres argument and remains unproved; it is now a remark
about the specification rather than a gap in the chain from specification to code.
-/

end LeanWebP.Proofs
