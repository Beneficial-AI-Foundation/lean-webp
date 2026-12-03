import CODE.LeanWebP.Decoder.PrefixCode

namespace LeanWebP.Fast.FusedBuilder
open LeanWebP.PrefixCode

abbrev Buckets (n : Nat) := Vector (Array (Fin n)) lengthSlots

def appendSymbol {n} (buckets : Buckets n) (len : Nat) (h : len < lengthSlots)
    (symbol : Fin n) : Buckets n :=
  -- Remove the bucket from its outer vector before growing it, preserving unique ownership.
  let (bucket, rest) := buckets.swapAt len #[] h
  rest.set len (bucket.push symbol) h

theorem appendSymbol_eq {n} (buckets : Buckets n) (len : Nat) (h : len < lengthSlots)
    (symbol : Fin n) :
    appendSymbol buckets len h symbol = buckets.set len (buckets[len].push symbol) h := by
  apply Vector.ext
  intro i hi
  by_cases e : len = i
  · subst i
    simp [appendSymbol, Vector.swapAt, Array.swapAt]
  · simp [appendSymbol, Vector.swapAt, Array.swapAt, Vector.getElem_set_ne, e]
    exact Array.getElem_set_ne (by simpa) (by simpa) e

private def collect {n} (lengths : Vector Nat n) (start : Nat) (buckets : Buckets n) : Buckets n :=
  if hs : start < n then
    let len := lengths[start]
    let buckets := if hv : 0 < len ∧ len < lengthSlots then
        appendSymbol buckets len hv.2 ⟨start, hs⟩
      else buckets
    collect lengths (start + 1) buckets
  else buckets
termination_by n - start

private theorem collect_get {n} (lengths : Vector Nat n) (start : Nat) (buckets : Buckets n) (j : Nat)
    (hj : 0 < j) (hj' : j < lengthSlots) :
    (collect lengths start buckets)[j] = symbolsFrom lengths j start buckets[j] := by
  rw [collect]
  split
  next hs =>
    rw [collect_get lengths (start + 1) _ j hj hj', symbolsFrom_step _ _ _ _ hs]
    by_cases e : lengths[start] = j
    · simp [e, hj, hj', appendSymbol_eq]
    · by_cases hv : 0 < lengths[start] ∧ lengths[start] < lengthSlots
      · simp [e, hv, appendSymbol_eq]
      · simp [e, hv]
  next hs => rw [symbolsFrom_done _ _ _ _ hs]
termination_by n - start

def flatten {n} (buckets : Buckets n) (j : Nat) : Array (Fin n) :=
  if h : j < lengthSlots then buckets[j] ++ flatten buckets (j + 1) else #[]
termination_by lengthSlots - j

private theorem flatten_eq {n} (lengths : Vector Nat n) (j : Nat) (hj : 0 < j) :
    flatten (collect lengths 0 (Vector.replicate lengthSlots #[])) j = orderFrom lengths j := by
  rw [flatten, orderFrom]
  split
  next h =>
    rw [collect_get _ _ _ j hj h, flatten_eq _ (j+1) (by omega)]
    simp [symbolsOfLength]
  next => rfl
termination_by lengthSlots - j

private abbrev initial (n : Nat) : Buckets n := Vector.replicate lengthSlots #[]

private def tooLong := ClosedError.invalidHuffman
  s!"a code length exceeds the maximum of {Spec.maxCodeLength}"

private def ValidFrom (v : Vector Nat n) (start : Nat) :=
  ∀ i (hi : i < n), start ≤ i → v[i] < lengthSlots

/-- Read each symbol once. Zero lengths need only a scalar tally. Positive-length
bucket sizes supply the other 15 histogram slots without a separate pass. -/
def scan (v : Vector Nat n) (i zeros : Nat) (buckets : Buckets n) :
    Except ClosedError (Nat × Buckets n) :=
  if hi : i < n then
    let len := v[i]
    if len = 0 then scan v (i+1) (zeros+1) buckets
    else if hl : len < lengthSlots then
      scan v (i+1) zeros (appendSymbol buckets len hl ⟨i,hi⟩)
    else .error tooLong
  else .ok (zeros,buckets)
termination_by n-i

private theorem scan_valid (v : Vector Nat n) (i zeros : Nat) (buckets : Buckets n)
    (valid : ValidFrom v i) :
    scan v i zeros buckets =
      .ok (zeros + Spec.countFrom v 0 i, collect v i buckets) := by
  rw [scan, collect]
  by_cases hi : i < n
  · have hv := valid i hi (Nat.le_refl _)
    have rest : ValidFrom v (i+1) := fun j hj hlo => valid j hj (by omega)
    rw [Spec.countFrom_step _ _ _ hi]
    by_cases hz : v[i] = 0
    · simp [hi, hz, scan_valid v (i+1) _ _ rest, Nat.add_assoc]
    · simp [hi, hz, hv, Nat.pos_of_ne_zero hz, scan_valid v (i+1) _ _ rest]
  · simp [hi, Spec.countFrom_done _ _ _ hi]
termination_by n-i

private theorem scan_invalid (v : Vector Nat n) (i zeros : Nat) (buckets : Buckets n)
    (bad : ¬ValidFrom v i) : scan v i zeros buckets = .error tooLong := by
  rw [scan]
  split
  next hi =>
    by_cases hr : v[i] < lengthSlots
    · have tailBad : ¬ValidFrom v (i+1) := by
        intro h
        apply bad
        intro j hj hlo
        by_cases eq : j = i
        · subst j; exact hr
        · exact h j hj (by omega)
      by_cases hz : v[i] = 0 <;> simp only [hz, hr, dite_true, ite_true, ite_false] <;>
        apply scan_invalid _ _ _ _ tailBad
    · have nz : v[i] ≠ 0 := by
        have : lengthSlots = 16 := rfl
        omega
      simp only [nz, hr, ite_false, dite_false]
  next hi => exact False.elim (bad (fun j hj hlo => by omega))
termination_by n-i

private theorem check_valid (v : Vector Nat n) (h : ValidFrom v 0) : checkLengths v = .ok () := by
  have anyFalse : v.toArray.any (fun a => a > Spec.maxCodeLength) = false := by
    apply Array.any_eq_false.mpr
    intro i hi
    have hv := h i (by simpa using hi) (Nat.zero_le i)
    change ¬decide (v[i]'(by simpa using hi) > Spec.maxCodeLength) = true
    simp only [decide_eq_true_eq]
    exact Nat.not_lt_of_ge (Nat.le_of_lt_succ hv)
  unfold checkLengths
  rw [anyFalse]
  rfl

private theorem check_invalid (v : Vector Nat n) (h : ¬ValidFrom v 0) : checkLengths v = .error tooLong := by
  have anyTrue : v.toArray.any (fun a => a > Spec.maxCodeLength) = true := by
    cases none : v.toArray.any (fun a => a > Spec.maxCodeLength) with
    | true => rfl
    | false =>
      exfalso
      apply h
      intro i hi _
      have bound := Array.any_eq_false.mp none i (by simpa using hi)
      change ¬decide (v[i] > Spec.maxCodeLength) = true at bound
      simp only [decide_eq_true_eq] at bound
      exact Nat.lt_succ_of_le (Nat.le_of_not_gt bound)
  unfold checkLengths
  rw [anyTrue]
  rfl

def countsFromBuckets (zeros : Nat) (b : Buckets n) : Vector Nat lengthSlots :=
  (b.map Array.size).set 0 zeros

/-- Every successful scan reconstructs the frozen histogram and stable symbol order. -/
theorem scan_counts_order (v : Vector Nat n) (z : Nat) (b : Buckets n)
    (hs : scan v 0 0 (initial n) = .ok (z,b)) :
    countsFromBuckets z b = LeanWebP.PrefixCode.countsOf v ∧ flatten b 1 = canonicalOrder v := by
  by_cases valid : ValidFrom v 0
  · rw [scan_valid _ _ _ _ valid] at hs
    cases hs
    constructor
    · apply Vector.ext
      intro i hi
      rw [countsOf_get]
      by_cases hz : i = 0
      · subst i
        simp [countsFromBuckets, Spec.countOf]
      · simp only [countsFromBuckets, Vector.getElem_set_ne (h := Ne.symm hz), Vector.getElem_map]
        rw [collect_get _ _ _ _ (Nat.pos_of_ne_zero hz) hi]
        simpa only [initial, Vector.getElem_replicate, symbolsOfLength] using symbolsOfLength_size v i
    · exact flatten_eq _ _ (by decide)
  · rw [scan_invalid _ _ _ _ valid] at hs
    contradiction

private theorem flatten_size_step (b : Buckets n) (j : Nat) (h : j < lengthSlots) :
    (flatten b j).size = b[j].size + (flatten b (j + 1)).size := by
  rw [flatten, dite_eq_left h, Array.size_append]

private theorem appendSymbol_size (b : Buckets n) (len : Nat) (hl : len < lengthSlots)
    (sym : Fin n) (j : Nat) :
    (flatten (appendSymbol b len hl sym) j).size =
      (flatten b j).size + (if j ≤ len then 1 else 0) := by
  by_cases h : j < lengthSlots
  · rw [flatten_size_step _ j h, flatten_size_step b j h, appendSymbol_size _ _ _ _ (j + 1)]
    rw [appendSymbol_eq]
    by_cases eq : len = j
    · subst j
      simp [Nat.add_assoc, Nat.add_comm, Nat.add_left_comm]
    · rw [Vector.getElem_set_ne hl h eq]
      by_cases le : j ≤ len <;> simp [le, show (j + 1 ≤ len) ↔ (j ≤ len) by omega, Nat.add_assoc]
  · have above : ¬j ≤ len := by omega
    simp [flatten, h, above]
termination_by lengthSlots - j

/-- Starting at any input position, the scanner adds one zero count or one bucket
entry per validated length. The caller may supply populated buckets. -/
theorem scan_size (v : Vector Nat n) (i zeros : Nat) (b : Buckets n)
    (z : Nat) (out : Buckets n) (hs : scan v i zeros b = .ok (z, out)) :
    z + (flatten out 1).size = zeros + (flatten b 1).size + (n - i) := by
  rw [scan] at hs
  split at hs
  next hi =>
    dsimp only at hs
    split at hs
    next hz =>
      have rest := scan_size _ (i + 1) _ _ _ _ hs
      omega
    next hz =>
      split at hs
      next hl =>
        have rest := scan_size _ (i + 1) _ _ _ _ hs
        rw [appendSymbol_size, ite_eq_left (by omega)] at rest
        omega
      next => contradiction
  next hi =>
    cases hs
    omega
termination_by n - i

private theorem flatten_size (z : Nat) (b : Buckets n) (j : Nat) (hj : 0 < j) :
    sumFrom (countsFromBuckets z b) j = (flatten b j).size := by
  rw [flatten]
  split
  next h =>
    rw [sumFrom_step _ _ h, flatten_size z b (j+1) (by omega),Array.size_append]
    unfold countsFromBuckets
    rw [Vector.getElem_set_ne (h := show 0 ≠ j by omega),Vector.getElem_map]
  next h => rw [sumFrom_done _ _ h]; rfl
termination_by lengthSlots-j

/-- Complete stable length buckets in the reference validation order. -/
@[inline] def finish (zeros : Nat) (buckets : Buckets n) : Except ClosedError (PrefixCode n) := do
  let counts := countsFromBuckets zeros buckets
  let unused ← kraftWalk counts 1 1
  let symbols := flatten buckets 1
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
    return .canonical counts symbols (Nat.le_of_eq (flatten_size zeros buckets 1 (by decide)))

def build (v : Vector Nat n) : Except ClosedError (PrefixCode n) :=
  match scan v 0 0 (initial n) with
  | .error e => .error e
  | .ok (zeros,buckets) => finish zeros buckets

theorem finish_of_scan (v : Vector Nat n) (z : Nat) (b : Buckets n)
    (h : scan v 0 0 (Vector.replicate lengthSlots #[]) = .ok (z,b)) :
    finish z b = build v := by simp [build,initial,h]

theorem build_eq_ref (v : Vector Nat n) : build v = LeanWebP.PrefixCode.build v := by
  unfold build
  split
  next e hs =>
    by_cases valid : ValidFrom v 0
    · rw [scan_valid _ _ _ _ valid] at hs
      contradiction
    · rw [scan_invalid _ _ _ _ valid] at hs
      cases hs
      simp only [LeanWebP.PrefixCode.build, check_invalid v valid, bind, Except.bind]
  next z b hs =>
    by_cases valid : ValidFrom v 0
    · obtain ⟨hc,ho⟩ := scan_counts_order _ _ _ hs
      simp only [finish, LeanWebP.PrefixCode.build, check_valid v valid, hc, ho, bind, Except.bind]
      rfl'
    · rw [scan_invalid _ _ _ _ valid] at hs
      contradiction

end LeanWebP.Fast.FusedBuilder
