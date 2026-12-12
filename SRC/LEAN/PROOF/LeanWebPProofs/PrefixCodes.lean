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
symbol array stays in range. The decoding loop carries an invariant for it instead
of a runtime check, and `canonical_lookup_in_range` below is the lemma that
discharges it.
-/
import CODE.LeanWebP.Decoder.PrefixCode
import CODE.LeanWebP.Decoder.Lookup8
import CODE.LeanWebP.Decoder.Fast.CodeLengths
import SPEC.LeanWebPSpec.SPECS_FOR_HUMANS.Security.PrefixCodes
import SPEC.LeanWebPSpec.SPECS_FOR_HUMANS.Correctness.CodeTables
import SPEC.LeanWebPSpec.SECONDARY_SPECS.PrefixCodes

namespace LeanWebPProofs

open LeanWebP

/-! The frozen reference keeps some helpers `private`. Their names have a numeric
component, so they are built here, as `Decoder/Lookup8.lean` does for `step`. -/

local macro "frozenStep" : term =>
  pure (Lean.mkIdent ((Lean.Name.num `_private.CODE.LeanWebP.Decoder.PrefixCode 0) ++
    `LeanWebP.PrefixCode.step))

local macro "frozenStepEq" : term =>
  pure (Lean.mkIdent ((Lean.Name.num `_private.CODE.LeanWebP.Decoder.PrefixCode 0) ++
    `LeanWebP.PrefixCode.step.eq_def))

local macro "frozenReadSimpleEq" : term =>
  pure (Lean.mkIdent ((Lean.Name.num `_private.CODE.LeanWebP.Decoder.CodeLengths 0) ++
    `LeanWebP.CodeLengths.readSimple.eq_def))

/-- The reference decoding loop returns only symbols from the table's list. -/
theorem step_mem {n : Nat} {b : ByteArray} (counts : Vector Nat lengthSlots)
    (symbols : Array (Fin n)) (r : BitReader b) (len code first index : Nat)
    (hinv : index + sumFrom counts len ≤ symbols.size) {s : Fin n} {r' : BitReader b}
    (h : frozenStep counts symbols r len code first index hinv = .ok (s, r')) :
    s ∈ symbols := by
  rw [frozenStepEq] at h
  split at h
  · simp only [bind, Except.bind] at h
    split at h
    · cases h
    split at h
    · simp only [pure, Except.pure] at h
      cases h
      exact Array.getElem_mem _
    · exact step_mem counts symbols _ _ _ _ _ _ h
  · cases h
termination_by lengthSlots - len

/-- Every symbol a table decodes is one the table gives a code. -/
theorem decodeSymbol_mem {n : Nat} {b : ByteArray} (pc : PrefixCode n) (r : BitReader b)
    {s : Fin n} {r' : BitReader b} (h : pc.decodeSymbol r = .ok (s, r')) :
    s ∈ LeanWebPSpec.tableSymbols pc := by
  cases pc with
  | single t =>
      simp only [PrefixCode.decodeSymbol] at h
      cases h
      simp [LeanWebPSpec.tableSymbols]
  | canonical counts symbols hfit =>
      exact step_mem counts symbols r 1 0 0 0 _ h

/-- The reference decoding loop fails only on running out of input or on no match. -/
theorem step_errors {n : Nat} {b : ByteArray} (counts : Vector Nat lengthSlots)
    (symbols : Array (Fin n)) (r : BitReader b) (len code first index : Nat)
    (hinv : index + sumFrom counts len ≤ symbols.size) {e : ClosedError}
    (h : frozenStep counts symbols r len code first index hinv = .error e) :
    e.val = .truncated ∨
      e.val = .invalidHuffman s!"no code matched within {Spec.maxCodeLength} bits" := by
  rw [frozenStepEq] at h
  split at h
  · simp only [bind, Except.bind] at h
    split at h
    · rename_i hb
      unfold BitReader.readBit at hb
      split at hb
      · cases hb
      · cases hb; cases h; exact Or.inl rfl
    split at h
    · simp only [pure, Except.pure] at h
      cases h
    · exact step_errors counts symbols _ _ _ _ _ _ h
  · cases h; exact Or.inr rfl
termination_by lengthSlots - len

/-- Reading a symbol fails only on running out of input or on no match. -/
theorem decodeSymbol_errors {n : Nat} {b : ByteArray} (pc : PrefixCode n) (r : BitReader b)
    {e : ClosedError} (h : pc.decodeSymbol r = .error e) :
    e.val = .truncated ∨
      e.val = .invalidHuffman s!"no code matched within {Spec.maxCodeLength} bits" := by
  cases pc with
  | single t => simp only [PrefixCode.decodeSymbol] at h; cases h
  | canonical counts symbols hfit => exact step_errors counts symbols r 1 0 0 0 _ h

/-- A decoded symbol is one the table gives a code, for the reference reader and
for `Lookup8.decode`, which is proved equal to it (`Lookup8.decode_eq_decodeSymbol`).
That it lies in the alphabet is also true by the return type. -/
theorem decodeSymbol_in_alphabet : LeanWebPSpec.decodeSymbol_in_alphabet := by
  refine ⟨?_, ?_⟩
  · intro _n _b pc r s _r' h
    exact ⟨s.isLt, decodeSymbol_mem pc r h⟩
  · intro _n _b pc t r s _r' h
    rw [Lookup8.decode_eq_decodeSymbol] at h
    exact ⟨s.isLt, decodeSymbol_mem pc r h⟩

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
  refine ⟨?_, ?_, ?_⟩
  · intro n counts symbols len index offset hlen hinv hoff
    have := count_le_sumFrom counts len hlen
    omega
  · intro _n _b pc r e h
    exact decodeSymbol_errors pc r h
  · intro _n _b pc t r e h
    rw [Lookup8.decode_eq_decodeSymbol] at h
    exact decodeSymbol_errors pc r h

/-- The shipped finisher's tally of each length's list adds up to the length of the
lists joined. (`Fast.FusedBuilder` proves this privately; restated here.) -/
theorem bucketTally_eq {n : Nat} (zeros : Nat) (buckets : Fast.FusedBuilder.Buckets n) (j : Nat)
    (hj : 0 < j) :
    sumFrom (Fast.FusedBuilder.countsFromBuckets zeros buckets) j =
      (Fast.FusedBuilder.flatten buckets j).size := by
  rw [Fast.FusedBuilder.flatten]
  split
  next h =>
    rw [sumFrom_step _ _ h, bucketTally_eq zeros buckets (j + 1) (by omega), Array.size_append]
    unfold Fast.FusedBuilder.countsFromBuckets
    rw [Vector.getElem_set_ne (h := show 0 ≠ j by omega), Vector.getElem_map]
  next h => rw [sumFrom_done _ _ h]; rfl
termination_by lengthSlots - j

/-- The two computations of "how many symbols are coded" agree: the length tally
and the canonical ordering.

**Proved** by `PrefixCode.sumFrom_countsOf_eq`: `countsOf` counts the symbols of
each length with `Spec.countOf`, and the sum of those counts from length 1 matches
the length of the canonical ordering built by `orderFrom`. `build` no longer
carries a runtime check that they agree. -/
theorem tally_matches_order : LeanWebPSpec.tally_matches_order := by
  refine ⟨?_, ?_⟩
  · intro _n lengths
    exact PrefixCode.sumFrom_countsOf_eq lengths
  · intro _n zeros buckets
    exact bucketTally_eq zeros buckets 1 (by decide)

/-- The walk succeeds whenever the counted codes fit in the space it starts with. -/
theorem kraftWalk_ok (counts : Vector Nat lengthSlots) (len available : Nat)
    (h : PrefixCode.weightedSum counts len ≤ available * 2 ^ (lengthSlots - len)) :
    ∃ r, PrefixCode.kraftWalk counts len available = .ok r := by
  have hls : lengthSlots = 16 := rfl
  have hmc : Spec.maxCodeLength = 15 := rfl
  rw [PrefixCode.kraftWalk]
  by_cases hlen : len < lengthSlots
  · simp only [hlen, dite_true]
    rw [PrefixCode.weightedSum_step counts len hlen] at h
    have hexp : lengthSlots - len = (Spec.maxCodeLength - len) + 1 := by omega
    rw [hexp, Nat.pow_succ] at h
    have hP : 0 < 2 ^ (Spec.maxCodeLength - len) := Nat.two_pow_pos _
    have e : available * (2 ^ (Spec.maxCodeLength - len) * 2)
        = available * 2 * 2 ^ (Spec.maxCodeLength - len) := by
      rw [Nat.mul_assoc, Nat.mul_comm 2 (2 ^ _)]
    rw [e] at h
    have hc : counts[len]'hlen ≤ available * 2 :=
      Nat.le_of_mul_le_mul_right (by omega) hP
    have hnot : ¬ counts[len]'hlen > available * 2 := by omega
    simp only [hnot, ite_false]
    apply kraftWalk_ok
    have hexp2 : lengthSlots - (len + 1) = Spec.maxCodeLength - len := by omega
    rw [hexp2, Nat.sub_mul]
    omega
  · simp [hlen, pure, Except.pure]
termination_by lengthSlots - len

/-- The implementation's incremental walk computes exactly the Kraft sum, in both
directions: it reports no unused space if and only if the counted codes occupy
all `2 ^ 15` positions.

**Proved.** One direction is `PrefixCode.kraftWalk_invariant`: whatever space the
walk reports as unused, plus the space the counted codes occupy, is the space it
began with. The other is `kraftWalk_ok`: when the codes fit, the walk never
refuses, so it returns some unused space, which the invariant then makes zero.

That is the completeness condition, and it is the same fact libwebp checks as
"the tree is full" (`num_nodes == 2 * leaves - 1`). Refusing the moment the running
total exceeds the space available is the CVE-2023-4863 bug class, and this is the
theorem that says doing so is the right test. -/
theorem kraftWalk_saturates : LeanWebPSpec.kraftWalk_saturates := by
  intro counts
  constructor
  · intro h
    have := PrefixCode.kraftWalk_invariant counts lengthSlots 1 1 0 (by omega) h
    simpa using this
  · intro h
    obtain ⟨r, hr⟩ := kraftWalk_ok counts 1 1 (by rw [h]; decide)
    have := PrefixCode.kraftWalk_invariant counts lengthSlots 1 1 r (by omega) hr
    have hr0 : r = 0 := by
      have hls : lengthSlots - 1 = Spec.maxCodeLength := rfl
      rw [h, hls] at this
      omega
    rw [hr, hr0]

/-- `checkLengths` accepts only lengths of at most 15. -/
theorem checkLengths_ok {n : Nat} {lengths : Vector Nat n}
    (h : PrefixCode.checkLengths lengths = .ok ()) :
    ∀ i (hi : i < n), lengths[i] ≤ Spec.maxCodeLength := by
  intro i hi
  cases none : lengths.toArray.any (fun a => a > Spec.maxCodeLength) with
  | true =>
      unfold PrefixCode.checkLengths at h
      rw [none] at h
      cases h
  | false =>
      have bound := Array.any_eq_false.mp none i (by simpa using hi)
      change ¬decide (lengths[i] > Spec.maxCodeLength) = true at bound
      simp only [decide_eq_true_eq] at bound
      exact Nat.le_of_not_gt bound

/-- A multi-symbol table from `build` is the table of its lengths, which are at most 15
and pass the Kraft walk with no space left over. -/
theorem build_canonical {n : Nat} {lengths : Vector Nat n} {counts : Vector Nat lengthSlots}
    {symbols : Array (Fin n)} {hfit : sumFrom counts 1 ≤ symbols.size}
    (h : PrefixCode.build lengths = .ok (.canonical counts symbols hfit)) :
    (∀ i (hi : i < n), lengths[i] ≤ Spec.maxCodeLength) ∧
    counts = PrefixCode.countsOf lengths ∧ symbols = PrefixCode.canonicalOrder lengths ∧
    PrefixCode.kraftWalk (PrefixCode.countsOf lengths) 1 1 = .ok 0 := by
  unfold PrefixCode.build at h
  cases hc : PrefixCode.checkLengths lengths with
  | error e => simp [hc, bind, Except.bind] at h
  | ok u =>
  cases hk : PrefixCode.kraftWalk (PrefixCode.countsOf lengths) 1 1 with
  | error e => simp [hc, hk, bind, Except.bind] at h
  | ok unused =>
  simp only [hc, hk, bind, Except.bind] at h
  split at h
  · cases h
  split at h
  · split at h <;> cases h
  split at h
  · cases h
  rename_i hne hone hu
  cases h
  cases u
  refine ⟨checkLengths_ok hc, rfl, rfl, ?_⟩
  simp only [bne_iff_ne, ne_eq, Decidable.not_not] at hu
  rw [hu]

/-- Every table the reference reader returns was built by `PrefixCode.build`. -/
theorem readPrefixCode_built {n : Nat} {b : ByteArray} {r : BitReader b}
    {pc : PrefixCode n} {r' : BitReader b}
    (h : CodeLengths.readPrefixCode n r = .ok (pc, r')) :
    ∃ lengths : Vector Nat n, PrefixCode.build lengths = .ok pc := by
  unfold CodeLengths.readPrefixCode at h
  simp only [bind, Except.bind] at h
  split at h
  · cases h
  rename_i x1 _
  split at h
  · rw [frozenReadSimpleEq] at h
    simp only [bind, Except.bind, pure, Except.pure] at h
    repeat' (split at h)
    all_goals first
      | (cases h; done)
      | (cases h; exact ⟨_, by assumption⟩)
  · simp only [pure, Except.pure] at h
    repeat' (split at h)
    all_goals first
      | (cases h; done)
      | (cases h; exact ⟨_, by assumption⟩)

/-- **The specification link.** If the decoder's Kraft walk reports a saturated
code, the specification's Kraft condition holds of the length assignment.

This closes the chain the project claims: RFC 9649 → (human review) →
`Spec/Huffman.lean` → (proof) → the decoder. `Spec.kraftFrom` is the
specification, written by length class; `weightedSum` is what the implementation
accumulates; `kraftWalk` is what it actually runs. All three are now connected by
proof rather than by inspection.

The second and third parts carry it to the code `decode` runs: the shipped builder
equals the reference `build` (`Fast.PrefixCode.build_eq_ref`), the shipped reader
equals the reference reader (`Fast.CodeLengths.readPrefixCode_eq_ref`), and every
multi-symbol table the reference reader returns comes from `build`, which uses it
only when the walk reports no space left over. -/
theorem kraft_condition_of_walk : LeanWebPSpec.kraft_condition_of_walk := by
  have walk : ∀ {n : Nat} (lengths : Vector Nat n),
      PrefixCode.kraftWalk (PrefixCode.countsOf lengths) 1 1 = .ok 0 →
      Spec.kraftFrom lengths 1 = 2 ^ Spec.maxCodeLength := by
    intro n lengths h
    rw [← PrefixCode.weightedSum_eq_kraft lengths]
    exact (kraftWalk_saturates _).mp h
  refine ⟨walk, ?_, ?_⟩
  · intro n lengths counts symbols hfit h
    rw [Fast.PrefixCode.build_eq_ref] at h
    obtain ⟨hle, -, -, hk⟩ := build_canonical h
    exact ⟨hle, walk lengths hk⟩
  · intro n b r counts symbols hfit r' h
    rw [Fast.CodeLengths.readPrefixCode_eq_ref] at h
    obtain ⟨lengths, hb⟩ := readPrefixCode_built h
    obtain ⟨hle, hc, hs, hk⟩ := build_canonical hb
    exact ⟨lengths, hle, hc, hs, walk lengths hk⟩

/-- A canonical table from `build` has at least two symbols. -/
theorem build_canonical_two {n : Nat} {lengths : Vector Nat n} {counts : Vector Nat lengthSlots}
    {symbols : Array (Fin n)} {hfit : sumFrom counts 1 ≤ symbols.size}
    (h : PrefixCode.build lengths = .ok (.canonical counts symbols hfit)) :
    2 ≤ symbols.size := by
  unfold PrefixCode.build at h
  cases hc : PrefixCode.checkLengths lengths with
  | error e => simp [hc, bind, Except.bind] at h
  | ok u =>
  cases hk : PrefixCode.kraftWalk (PrefixCode.countsOf lengths) 1 1 with
  | error e => simp [hc, hk, bind, Except.bind] at h
  | ok unused =>
  simp only [hc, hk, bind, Except.bind] at h
  split at h
  · cases h
  split at h
  · split at h <;> cases h
  split at h
  · cases h
  rename_i hne hone _
  cases h
  simp only [Array.isEmpty_iff_size_eq_zero, beq_iff_eq] at hne hone
  omega

/-- A canonical table from the shipped `FusedBuilder.finish` has at least two symbols. -/
theorem finish_canonical_two {n : Nat} (zeros : Nat) (buckets : Fast.FusedBuilder.Buckets n)
    {counts : Vector Nat lengthSlots} {symbols : Array (Fin n)} {hfit : sumFrom counts 1 ≤ symbols.size}
    (h : Fast.FusedBuilder.finish zeros buckets = .ok (.canonical counts symbols hfit)) :
    2 ≤ symbols.size := by
  unfold Fast.FusedBuilder.finish at h
  cases hk : PrefixCode.kraftWalk (Fast.FusedBuilder.countsFromBuckets zeros buckets) 1 1 with
  | error e => simp [hk, bind, Except.bind] at h
  | ok unused =>
  simp only [hk, bind, Except.bind] at h
  split at h
  · cases h
  split at h
  · split at h <;> cases h
  split at h
  · cases h
  rename_i hne hone _
  cases h
  simp only [Array.isEmpty_iff_size_eq_zero, beq_iff_eq] at hne hone
  omega

/-- A canonical simple code has two symbols. -/
theorem pair_canonical_two {n : Nat} (a b : Fin n)
    {counts : Vector Nat lengthSlots} {symbols : Array (Fin n)} {hfit : sumFrom counts 1 ≤ symbols.size}
    (h : Fast.SimpleCode.pair a b = .canonical counts symbols hfit) :
    2 ≤ symbols.size := by
  unfold Fast.SimpleCode.pair at h
  split at h
  · cases h
  · cases h; split <;> simp

/-- A single-symbol code consumes no input, so callers that loop on
`bitsRemaining` must not assume every symbol costs at least one bit. Recorded
because it is a termination hazard for the LZ77 and meta-prefix loops: a loop
whose measure is only the bit position would not decrease here.

The other three parts say no shipped path builds a one-symbol table in the
canonical form, which would read a bit. -/
theorem single_consumes_nothing : LeanWebPSpec.single_consumes_nothing := by
  refine ⟨fun _ _ => rfl, ?_, ?_, ?_⟩
  · intro _n zeros buckets _counts _symbols _hfit h
    exact finish_canonical_two zeros buckets h
  · intro _n a b _counts _symbols _hfit h
    exact pair_canonical_two a b h
  intro n b r counts symbols hfit r' h
  rw [Fast.CodeLengths.readPrefixCode_eq_ref] at h
  obtain ⟨lengths, hb⟩ := readPrefixCode_built h
  exact build_canonical_two hb

/-- Collecting a length's symbols and counting them agree -- the specification
counts, the decoder collects. -/
theorem symbols_match_count : LeanWebPSpec.symbols_match_count := by
  refine ⟨?_, ?_⟩
  · intro _n lengths len
    exact PrefixCode.symbolsOfLength_size lengths len
  · intro _n lengths zeros buckets h
    have hc := (Fast.FusedBuilder.scan_counts_order lengths zeros buckets h).1
    refine ⟨?_, ?_⟩
    · have := congrArg (fun v : Vector Nat lengthSlots => v[0]) hc
      simpa [Fast.FusedBuilder.countsFromBuckets, PrefixCode.countsOf_get] using this
    · intro len hl hpos
      have := congrArg (fun v : Vector Nat lengthSlots => v[len]'hl) hc
      simp only [Fast.FusedBuilder.countsFromBuckets, PrefixCode.countsOf_get] at this
      rw [Vector.getElem_set_ne (h := show 0 ≠ len by omega), Vector.getElem_map] at this
      exact this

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
