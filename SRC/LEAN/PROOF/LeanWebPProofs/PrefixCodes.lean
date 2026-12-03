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
import SPEC.LeanWebPSpec.SPECS_FOR_HUMANS.Security.PrefixCodes
import SPEC.LeanWebPSpec.SPECS_FOR_HUMANS.Correctness.CodeTables
import SPEC.LeanWebPSpec.SECONDARY_SPECS.PrefixCodes

namespace LeanWebPProofs

open LeanWebP

/-- A decoded symbol always lies in the alphabet. True by the return type; stated
so the property is citable and so a future change to the signature breaks here
rather than silently. -/
theorem decodeSymbol_in_alphabet : LeanWebPSpec.decodeSymbol_in_alphabet := by
  intro _n _b _pc _r s _r' _h
  exact s.isLt

/-- A single-symbol code consumes no input, so callers that loop on
`bitsRemaining` must not assume every symbol costs at least one bit. Recorded
because it is a termination hazard for the LZ77 and meta-prefix loops: a loop
whose measure is only the bit position would not decrease here. -/
theorem single_consumes_nothing : LeanWebPSpec.single_consumes_nothing := by
  intro _n _b _s _r
  rfl

/-- Canonical decoding never indexes outside its symbol array.

**Discharged by construction**, and this is the lemma that does it: the decoding
loop carries `index + sumFrom counts len ≤ symbols.size`, a match consumes fewer
than `counts[len]` of the symbols still to come, and `counts[len]` is part of
that remainder.

This replaces an earlier `decode_index_in_range`, which was a `sorry` asserting
that a runtime check in the per-symbol loop never fired. The check is gone: the
loop has no index error branch at all, and what remains is a single O(16) test at
construction time (`PrefixCode.canonical`'s `hfit` field). -/
theorem canonical_lookup_in_range : LeanWebPSpec.canonical_lookup_in_range := by
  intro n counts symbols len index offset hlen hinv hoff
  have := count_le_sumFrom counts len hlen
  omega

/-- The two computations of "how many symbols are coded" agree: the length tally
and the canonical ordering.

**Proved**, and by construction rather than by relating two traversals. `countsOf`
is now *defined* as the size of each length's symbol list, so this is a matching
recursion between `sumFrom` and `orderFrom`. `build` no longer carries a runtime
check that they agree. -/
theorem tally_matches_order : LeanWebPSpec.tally_matches_order := by
  intro _n lengths
  exact PrefixCode.sumFrom_countsOf_eq lengths

/-- The implementation's incremental walk computes exactly the Kraft sum.

**Proved.** `PrefixCode.kraftWalk_invariant` says that whatever space the walk
reports as unused, plus the space the counted codes occupy, is the space it began
with. At the top level that gives: the walk reports nothing left over exactly
when the codes saturate `2 ^ 15` of code space.

That is the completeness condition, and it is the same fact libwebp checks as
"the tree is full" (`num_nodes == 2 * leaves - 1`). Refusing the moment the running
total exceeds the space available is the CVE-2023-4863 bug class, and this is the
theorem that says doing so is the right test. -/
theorem kraftWalk_saturates : LeanWebPSpec.kraftWalk_saturates := by
  intro counts h
  have := PrefixCode.kraftWalk_invariant counts lengthSlots 1 1 0 (by omega) h
  simpa using this

/-- **The specification link.** If the decoder's Kraft walk reports a saturated
code, the specification's Kraft condition holds of the length assignment.

This closes the chain the project claims: RFC 9649 → (human review) →
`Spec/Huffman.lean` → (proof) → the decoder. `Spec.kraftFrom` is the
specification, written by length class; `weightedSum` is what the implementation
accumulates; `kraftWalk` is what it actually runs. All three are now connected by
proof rather than by inspection. -/
theorem kraft_condition_of_walk : LeanWebPSpec.kraft_condition_of_walk := by
  intro n lengths h
  rw [← PrefixCode.weightedSum_eq_kraft lengths]
  exact kraftWalk_saturates _ h

/-- Collecting a length's symbols and counting them agree -- the specification
counts, the decoder collects. -/
theorem symbols_match_count : LeanWebPSpec.symbols_match_count := by
  intro _n lengths len
  exact PrefixCode.symbolsOfLength_size lengths len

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

end LeanWebPProofs
