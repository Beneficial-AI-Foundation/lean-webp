import LeanWebP.Decoder.PrefixCode

namespace LeanWebP.Fast.PrefixCode

open LeanWebP.PrefixCode

/-- Tally the suffix starting at `start` into the 16 length slots.
Lengths outside the histogram leave every slot unchanged. -/
def countsOfFrom {n : Nat} (lengths : Vector Nat n) (start : Nat)
    (counts : Vector Nat lengthSlots) : Vector Nat lengthSlots :=
  if hi : start < n then
    let len := lengths[start]'hi
    let counts := if h : len < lengthSlots then counts.set len (counts[len] + 1) h else counts
    countsOfFrom lengths (start + 1) counts
  else counts
termination_by n - start

theorem countsOfFrom_get {n : Nat} (lengths : Vector Nat n) (start : Nat)
    (counts : Vector Nat lengthSlots) (j : Nat) (hj : j < lengthSlots) :
    (countsOfFrom lengths start counts)[j] = counts[j] + Spec.countFrom lengths j start := by
  rw [countsOfFrom]
  split
  next hi =>
    rw [countsOfFrom_get lengths (start + 1) _ j hj, Spec.countFrom_step _ _ _ hi]
    by_cases h : lengths[start] < lengthSlots
    · by_cases heq : lengths[start] = j
      · simp [heq, hj, Nat.add_assoc]
      · simp [h, heq]
    · have hne : lengths[start] ≠ j := by omega
      simp [h, hne]
  next hi => simp [Spec.countFrom_done lengths j start hi]
termination_by n - start

def countsOf {n : Nat} (lengths : Vector Nat n) : Vector Nat lengthSlots :=
  countsOfFrom lengths 0 (Vector.replicate lengthSlots 0)

theorem countsOf_get {n : Nat} (lengths : Vector Nat n) (j : Nat) (hj : j < lengthSlots) :
    (countsOf lengths)[j] = Spec.countOf lengths j := by
  simp [countsOf, countsOfFrom_get, Spec.countOf]

theorem countsOf_eq_ref {n : Nat} (lengths : Vector Nat n) :
    countsOf lengths = LeanWebP.PrefixCode.countsOf lengths := by
  ext j hj
  rw [countsOf_get, LeanWebP.PrefixCode.countsOf_get]

/-- Collect symbols by increasing length, scanning the alphabet only for
occupied classes in the builder's histogram. -/
def orderFromCounts {n : Nat} (lengths : Vector Nat n) (counts : Vector Nat lengthSlots)
    (len : Nat) : Array (Fin n) :=
  if h : len < lengthSlots then
    if counts[len] == 0 then orderFromCounts lengths counts (len + 1)
    else symbolsOfLength lengths len ++ orderFromCounts lengths counts (len + 1)
  else #[]
termination_by lengthSlots - len

theorem orderFromCounts_eq_ref {n : Nat} (lengths : Vector Nat n) (len : Nat) :
    orderFromCounts lengths (countsOf lengths) len = orderFrom lengths len := by
  rw [orderFromCounts, orderFrom]
  split
  next h =>
    rw [orderFromCounts_eq_ref lengths (len + 1), countsOf_get]
    split
    next empty =>
      have size : (symbolsOfLength lengths len).size = 0 := by
        simpa only [symbolsOfLength_size, beq_iff_eq] using empty
      simp only [Array.eq_empty_of_size_eq_zero size, Array.empty_append]
    next => rfl
  next => rfl
termination_by lengthSlots - len

theorem canonicalOrder_eq_ref {n : Nat} (lengths : Vector Nat n) :
    orderFromCounts lengths (countsOf lengths) 1 = canonicalOrder lengths :=
  orderFromCounts_eq_ref lengths 1

def build {n : Nat} (lengths : Vector Nat n) : Except ClosedError (PrefixCode n) := do
  checkLengths lengths
  let counts := countsOf lengths
  let unused ← kraftWalk counts 1 1
  let symbols := orderFromCounts lengths counts 1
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
    return .canonical counts symbols
      (Nat.le_of_eq (by simpa only [symbols, counts, canonicalOrder_eq_ref,
        countsOf_eq_ref] using sumFrom_countsOf_eq lengths))

theorem build_eq_ref {n : Nat} (lengths : Vector Nat n) :
    build lengths = LeanWebP.PrefixCode.build lengths := by
  simp only [build, LeanWebP.PrefixCode.build, canonicalOrder_eq_ref]
  simp only [countsOf_eq_ref]
  rfl'

end LeanWebP.Fast.PrefixCode
