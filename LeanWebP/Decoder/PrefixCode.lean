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

theorem sumFrom_done (counts : Vector Nat lengthSlots) (len : Nat)
    (h : ¬ len < lengthSlots) : sumFrom counts len = 0 := by
  rw [sumFrom]
  simp [h]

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

/-- The Kraft sum of a tally, counted from length `len` upward: a symbol coded at
length `j` contributes `2 ^ (maxCodeLength - j)` of the code space. -/
def weightedSum (counts : Vector Nat lengthSlots) (len : Nat) : Nat :=
  if h : len < lengthSlots then
    counts[len]'h * 2 ^ (Spec.maxCodeLength - len) + weightedSum counts (len + 1)
  else
    0
termination_by lengthSlots - len
decreasing_by omega

theorem weightedSum_step (counts : Vector Nat lengthSlots) (len : Nat)
    (h : len < lengthSlots) :
    weightedSum counts len
      = counts[len]'h * 2 ^ (Spec.maxCodeLength - len) + weightedSum counts (len + 1) := by
  rw [weightedSum]
  simp [h]

theorem weightedSum_done (counts : Vector Nat lengthSlots) (len : Nat)
    (h : ¬ len < lengthSlots) : weightedSum counts len = 0 := by
  rw [weightedSum]
  simp [h]

/-- Refuse any code length beyond the format's maximum. -/
def checkLengths {n : Nat} (lengths : Vector Nat n) : Except ClosedError Unit :=
  if lengths.toArray.any (fun len => len > Spec.maxCodeLength) then
    throw (ClosedError.invalidHuffman
      s!"a code length exceeds the maximum of {Spec.maxCodeLength}")
  else
    pure ()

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

/-- The walk computes exactly the Kraft sum.

Whatever space the walk reports as unused, plus the space the counted codes
occupy, is the space it started with. Proved by stepping the recursion with a
fuel bound, as `sumFrom_eq_orderSize` is.

With `len = 1` and `available = 1` this says `weightedSum counts 1 + r = 2 ^ 15`,
so the walk returns zero exactly when the code saturates its space -- which is the
completeness condition, and the thing libwebp expresses as "the tree is full". -/
theorem kraftWalk_invariant (counts : Vector Nat lengthSlots) :
    ∀ fuel len available r, lengthSlots - len ≤ fuel →
      kraftWalk counts len available = .ok r →
      weightedSum counts len + r = available * 2 ^ (lengthSlots - len) := by
  -- `omega` treats `lengthSlots` as an atom, so its value is supplied as a fact
  -- rather than by unfolding, which would disturb `counts`'s type.
  have hls : lengthSlots = 16 := rfl
  have hmc : Spec.maxCodeLength = 15 := rfl
  intro fuel
  induction fuel with
  | zero =>
      intro len available r hfuel hwalk
      have hdone : ¬ len < lengthSlots := by omega
      rw [weightedSum_done _ _ hdone, kraftWalk] at *
      simp only [hdone, dif_neg, not_false_eq_true, pure, Except.pure,
        Except.ok.injEq] at hwalk
      have hzero : lengthSlots - len = 0 := by omega
      simp [hzero, ← hwalk]
  | succ fuel ih =>
      intro len available r hfuel hwalk
      by_cases hlen : len < lengthSlots
      · rw [kraftWalk] at hwalk
        simp only [hlen, dite_true, reduceDIte] at hwalk
        by_cases hover : counts[len]'hlen > available * 2
        · simp only [hover, if_true, reduceIte] at hwalk
          exact absurd hwalk (by simp)
        · simp only [hover, if_false, reduceIte] at hwalk
          have hstep := ih (len + 1) (available * 2 - counts[len]'hlen) r (by omega) hwalk
          have hexp : lengthSlots - len = (Spec.maxCodeLength - len) + 1 := by omega
          have hexp2 : lengthSlots - (len + 1) = Spec.maxCodeLength - len := by omega
          rw [hexp2] at hstep
          rw [weightedSum_step counts len hlen, hexp, Nat.pow_succ]
          calc counts[len]'hlen * 2 ^ (Spec.maxCodeLength - len)
                 + weightedSum counts (len + 1) + r
              = counts[len]'hlen * 2 ^ (Spec.maxCodeLength - len)
                 + (weightedSum counts (len + 1) + r) := by omega
            _ = counts[len]'hlen * 2 ^ (Spec.maxCodeLength - len)
                 + (available * 2 - counts[len]'hlen)
                     * 2 ^ (Spec.maxCodeLength - len) := by rw [hstep]
            _ = (counts[len]'hlen + (available * 2 - counts[len]'hlen))
                     * 2 ^ (Spec.maxCodeLength - len) := by rw [Nat.add_mul]
            _ = available * 2 * 2 ^ (Spec.maxCodeLength - len) := by
                  congr 1
                  omega
            _ = available * (2 ^ (Spec.maxCodeLength - len) * 2) := by
                  rw [Nat.mul_assoc,
                    Nat.mul_comm 2 (2 ^ (Spec.maxCodeLength - len))]
      · rw [weightedSum_done _ _ hlen, kraftWalk] at *
        simp only [hlen, dif_neg, not_false_eq_true, pure, Except.pure,
          Except.ok.injEq] at hwalk
        have hzero : lengthSlots - len = 0 := by omega
        simp [hzero, ← hwalk]

/-- Symbols of exactly length `len` at index `start` or later, appended to `acc`.

Written as an accumulating walk over indices, mirroring `Spec.countFrom`, so that
"how many symbols take this length" and "which symbols take this length" step
together and their relationship is a matching recursion rather than an identity
between two different shapes of traversal. Accumulating with `push` keeps it
linear; prepending would make collecting a large alphabet quadratic. -/
def symbolsFrom {n : Nat} (lengths : Vector Nat n) (len start : Nat)
    (acc : Array (Fin n)) : Array (Fin n) :=
  if h : start < n then
    symbolsFrom lengths len (start + 1)
      (if lengths[start]'h == len then acc.push ⟨start, h⟩ else acc)
  else
    acc
termination_by n - start
decreasing_by omega

theorem symbolsFrom_step {n : Nat} (lengths : Vector Nat n) (len start : Nat)
    (acc : Array (Fin n)) (h : start < n) :
    symbolsFrom lengths len start acc
      = symbolsFrom lengths len (start + 1)
          (if lengths[start]'h == len then acc.push ⟨start, h⟩ else acc) := by
  rw [symbolsFrom]
  simp [h]

theorem symbolsFrom_done {n : Nat} (lengths : Vector Nat n) (len start : Nat)
    (acc : Array (Fin n)) (h : ¬ start < n) :
    symbolsFrom lengths len start acc = acc := by
  rw [symbolsFrom]
  simp [h]

/-- Collecting the symbols of a length and counting them agree.

The specification counts; the decoder collects. Proved by stepping both walks
together, with the accumulator generalised. -/
theorem symbolsFrom_size {n : Nat} (lengths : Vector Nat n) (len : Nat) :
    ∀ fuel start (acc : Array (Fin n)), n - start ≤ fuel →
      (symbolsFrom lengths len start acc).size
        = acc.size + Spec.countFrom lengths len start := by
  intro fuel
  induction fuel with
  | zero =>
      intro start acc h
      have hdone : ¬ start < n := by omega
      rw [symbolsFrom_done _ _ _ _ hdone, Spec.countFrom_done _ _ _ hdone]
      omega
  | succ fuel ih =>
      intro start acc h
      by_cases hstart : start < n
      · rw [symbolsFrom_step _ _ _ _ hstart, ih (start + 1) _ (by omega),
            Spec.countFrom_step _ _ _ hstart]
        by_cases hmatch : lengths[start]'hstart == len
        · simp [hmatch, Array.size_push]
          omega
        · simp [hmatch]
      · rw [symbolsFrom_done _ _ _ _ hstart, Spec.countFrom_done _ _ _ hstart]
        omega

/-- Symbols of exactly length `len`, in increasing symbol order. -/
def symbolsOfLength {n : Nat} (lengths : Vector Nat n) (len : Nat) : Array (Fin n) :=
  symbolsFrom lengths len 0 #[]

theorem symbolsOfLength_size {n : Nat} (lengths : Vector Nat n) (len : Nat) :
    (symbolsOfLength lengths len).size = Spec.countOf lengths len := by
  have := symbolsFrom_size lengths len n 0 #[] (by omega)
  simpa [symbolsOfLength, Spec.countOf] using this

/-- How many symbols take each code length.

**Defined as** the size of each length's symbol list rather than tallied by a
separate pass. An earlier version counted the lengths independently, which left
`sumFrom counts 1 = (canonicalOrder lengths).size` as a relation between two
traversals -- provable, but only by induction over both. Defining one from the
other makes it a matching recursion instead, and `build` no longer needs a
runtime check that the two agree. -/
def countsOf {n : Nat} (lengths : Vector Nat n) : Vector Nat lengthSlots :=
  Vector.ofFn (fun j => Spec.countOf lengths j.val)

theorem countsOf_get {n : Nat} (lengths : Vector Nat n) (j : Nat) (h : j < lengthSlots) :
    (countsOf lengths)[j]'h = Spec.countOf lengths j := by
  simp [countsOf]

/-- Coded symbols at lengths `len .. maxCodeLength`, in canonical order.

Recursive rather than a fold so that it steps in lockstep with `sumFrom`. -/
def orderFrom {n : Nat} (lengths : Vector Nat n) (len : Nat) : Array (Fin n) :=
  if h : len < lengthSlots then
    symbolsOfLength lengths len ++ orderFrom lengths (len + 1)
  else
    #[]
termination_by lengthSlots - len
decreasing_by omega

theorem orderFrom_step {n : Nat} (lengths : Vector Nat n) (len : Nat)
    (h : len < lengthSlots) :
    orderFrom lengths len = symbolsOfLength lengths len ++ orderFrom lengths (len + 1) := by
  rw [orderFrom]
  simp [h]

theorem orderFrom_done {n : Nat} (lengths : Vector Nat n) (len : Nat)
    (h : ¬ len < lengthSlots) : orderFrom lengths len = #[] := by
  rw [orderFrom]
  simp [h]

/-- All coded symbols in canonical order: by length, then by symbol. -/
def canonicalOrder {n : Nat} (lengths : Vector Nat n) : Array (Fin n) :=
  orderFrom lengths 1

/-- The tally accounts for exactly the symbols the ordering collects.

Proved by stepping both recursions together. This is what `build` needs to
construct a `PrefixCode.canonical`, and what used to be a runtime check. -/
theorem sumFrom_eq_orderSize {n : Nat} (lengths : Vector Nat n) :
    ∀ fuel len, lengthSlots - len ≤ fuel →
      sumFrom (countsOf lengths) len = (orderFrom lengths len).size := by
  intro fuel
  induction fuel with
  | zero =>
      intro len h
      have hdone : ¬ len < lengthSlots := by omega
      rw [sumFrom_done _ _ hdone, orderFrom_done _ _ hdone]
      simp
  | succ fuel ih =>
      intro len h
      by_cases hlen : len < lengthSlots
      · rw [sumFrom_step _ len hlen, orderFrom_step _ len hlen,
            ih (len + 1) (by omega), countsOf_get lengths len hlen,
            ← symbolsOfLength_size lengths len]
        simp
      · rw [sumFrom_done _ _ hlen, orderFrom_done _ _ hlen]
        simp

/-- The form `build` uses. -/
theorem sumFrom_countsOf_eq {n : Nat} (lengths : Vector Nat n) :
    sumFrom (countsOf lengths) 1 = (canonicalOrder lengths).size :=
  sumFrom_eq_orderSize lengths lengthSlots 1 (by omega)

/-- The decoder's running Kraft total is the specification's.

Both walk the lengths 1 through `maxCodeLength`, weighting each class by
`2 ^ (maxCodeLength - len)`; `countsOf` is defined from `Spec.countOf`, so the
two step together. This is the link between `Spec/Huffman.lean` and the code that
runs. -/
theorem weightedSum_eq_kraftFrom {n : Nat} (lengths : Vector Nat n) :
    ∀ fuel len, lengthSlots - len ≤ fuel →
      weightedSum (countsOf lengths) len = Spec.kraftFrom lengths len := by
  have hls : lengthSlots = 16 := rfl
  have hmc : Spec.maxCodeLength = 15 := rfl
  intro fuel
  induction fuel with
  | zero =>
      intro len h
      have h1 : ¬ len < lengthSlots := by omega
      have h2 : ¬ len ≤ Spec.maxCodeLength := by omega
      rw [weightedSum_done _ _ h1, Spec.kraftFrom_done _ _ h2]
  | succ fuel ih =>
      intro len h
      by_cases hlen : len < lengthSlots
      · have hle : len ≤ Spec.maxCodeLength := by omega
        rw [weightedSum_step _ len hlen, Spec.kraftFrom_step _ len hle,
            ih (len + 1) (by omega), countsOf_get lengths len hlen]
      · have h2 : ¬ len ≤ Spec.maxCodeLength := by omega
        rw [weightedSum_done _ _ hlen, Spec.kraftFrom_done _ _ h2]

/-- The form the top-level theorem uses. -/
theorem weightedSum_eq_kraft {n : Nat} (lengths : Vector Nat n) :
    weightedSum (countsOf lengths) 1 = Spec.kraftFrom lengths 1 :=
  weightedSum_eq_kraftFrom lengths lengthSlots 1 (by omega)

/-- Build a decoder from a code length assignment.

Refuses, with a reason: a length above 15, an over-subscribed assignment, an
assignment where no symbol is coded, and an incomplete assignment.

An assignment naming exactly one symbol becomes a zero-bit code, matching
libwebp: `BuildHuffmanTable` in `src/utils/huffman_utils.c` special-cases one
coded value with `code.bits = 0`. Its Kraft sum is not saturated, so the
completeness test is applied only from two symbols upward -- which also matches
libwebp, whose test is that the tree is full (`num_nodes == 2 * leaves - 1`). -/
def build {n : Nat} (lengths : Vector Nat n) : Except ClosedError (PrefixCode n) := do
  checkLengths lengths
  let counts := countsOf lengths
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
  else
    -- No runtime check: the counts are defined from the ordering, so they
    -- provably account for exactly its symbols.
    return .canonical counts symbols
      (Nat.le_of_eq (sumFrom_countsOf_eq lengths))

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
