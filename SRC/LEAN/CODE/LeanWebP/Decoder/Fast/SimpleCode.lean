import CODE.LeanWebP.Decoder.PrefixCode

namespace LeanWebP.Fast.SimpleCode
open LeanWebP.PrefixCode

/-- A simple code uses only lengths zero (uncoded symbols) and one. -/
def counts (n k : Nat) : Vector Nat lengthSlots :=
  #v[n - k, k, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

private theorem count_at (n k i : Nat) (hi : i < lengthSlots) :
    (counts n k)[i] = if i = 0 then n-k else if i = 1 then k else 0 := by
  have : i < 16 := hi
  match i with
  | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 => rfl
  | i+16 => omega

private theorem no_sum (n k len : Nat) (h : 2 ≤ len) : sumFrom (counts n k) len = 0 := by
  rw [sumFrom]
  split
  · rw [count_at, no_sum _ _ (len+1) (by omega)]
    simp [show len ≠ 0 by omega, show len ≠ 1 by omega]
  · rfl
termination_by lengthSlots - len

private theorem sum_counts (n k : Nat) : sumFrom (counts n k) 1 = k := by
  rw [sumFrom_step _ _ (by decide), no_sum _ _ _ (by decide), count_at]
  simp

private theorem kraft_tail (n k len space : Nat) (h : 2 ≤ len) :
    kraftWalk (counts n k) len space = .ok (space * 2 ^ (lengthSlots - len)) := by
  rw [kraftWalk]
  split
  next hl =>
    rw [count_at]
    simp only [show len ≠ 0 by omega, show len ≠ 1 by omega, ite_false, Nat.not_lt_zero,
      Nat.sub_zero, kraft_tail _ _ (len+1) _ (by omega)]
    rw [show lengthSlots - len = (lengthSlots - (len+1)) + 1 by omega, Nat.pow_succ]
    simp [Nat.mul_assoc, Nat.mul_comm 2]
  next hl => simp [Nat.sub_eq_zero_of_le (by omega : lengthSlots ≤ len), pure, Except.pure]
termination_by lengthSlots - len

private theorem kraft_counts (n k : Nat) (hk : k ≤ 2) :
    kraftWalk (counts n k) 1 1 = .ok ((2-k) * 2 ^ (lengthSlots - 2)) := by
  rw [kraftWalk]
  simp only [show 1 < lengthSlots by decide, dite_true, count_at]
  simp [show ¬ 2 < k by omega, kraft_tail _ _ 2 _ (by decide)]

private def Marks {n : Nat} (v : Vector Nat n) (a b : Fin n) :=
  ∀ i (hi : i < n), v[i] = if i = a.val ∨ i = b.val then 1 else 0

private theorem valid {a b : Fin n} {v : Vector Nat n} (hv : Marks v a b) :
    checkLengths v = .ok () := by
  have empty : v.toArray.any (fun x => x > Spec.maxCodeLength) = false := by
    apply Array.any_eq_false.mpr
    intro i hi
    have h := hv i (by simpa using hi)
    change ¬decide (Spec.maxCodeLength < v[i]'(by simpa using hi)) = true
    rw [h]
    split <;> decide
  unfold checkLengths
  rw [empty]
  rfl

private theorem symbols_one {a b : Fin n} {v : Vector Nat n} (hab : a ≤ b)
    (hv : Marks v a b) (start : Nat) (acc : Array (Fin n)) :
    symbolsFrom v 1 start acc =
      let xs := if start ≤ a.val then acc.push a else acc
      if a < b ∧ start ≤ b.val then xs.push b else xs := by
  dsimp only
  by_cases hs : start < n
  · rw [symbolsFrom_step _ _ _ _ hs, hv, symbols_one hab hv (start+1)]
    by_cases ea : start = a.val
    · subst start
      by_cases eb : a = b
      · subst b
        simp
      · have lt : a < b := Nat.lt_of_le_of_ne hab (fun h => eb (Fin.ext h))
        have lt' : a.val < b.val := lt
        simp [lt, show a.val + 1 ≤ b.val by omega, show ¬ a.val+1 ≤ a.val by omega, show a.val ≤ b.val by omega]
    · by_cases eb : start = b.val
      · subst start
        have lt : a < b := Nat.lt_of_le_of_ne hab (Ne.symm ea)
        have lt' : a.val < b.val := lt
        simp [lt, show ¬b.val ≤ a.val by omega, show ¬b.val + 1 ≤ a.val by omega]
      · have ha : (start+1 ≤ a.val) = (start ≤ a.val) := propext (by omega)
        have hb : (start+1 ≤ b.val) = (start ≤ b.val) := propext (by omega)
        simp [ea, eb, ha, hb]
  · rw [symbolsFrom_done _ _ _ _ hs]
    have := a.isLt
    have := b.isLt
    simp [show ¬ start ≤ a.val by omega, show ¬ start ≤ b.val by omega]
termination_by n - start

private theorem symbols_above {a b : Fin n} {v : Vector Nat n} (hv : Marks v a b)
    (len start : Nat) (hl : 2 ≤ len) (acc : Array (Fin n)) :
    symbolsFrom v len start acc = acc := by
  by_cases hs : start < n
  · rw [symbolsFrom_step _ _ _ _ hs, hv, symbols_above hv len (start+1) hl]
    split <;> simp [show 1 ≠ len by omega, show 0 ≠ len by omega]
  · exact symbolsFrom_done _ _ _ _ hs
termination_by n - start

private theorem order_above {a b : Fin n} {v : Vector Nat n} (hv : Marks v a b)
    (len : Nat) (hl : 2 ≤ len) : orderFrom v len = #[] := by
  rw [orderFrom]
  split
  · rw [symbolsOfLength, symbols_above hv len 0 hl, order_above hv (len+1) (by omega)]
    rfl
  · rfl
termination_by lengthSlots - len

private def symbols (a b : Fin n) := if a < b then #[a,b] else #[a]

private theorem order_marks {a b : Fin n} {v : Vector Nat n} (hab : a ≤ b) (hv : Marks v a b) :
    canonicalOrder v = symbols a b := by
  rw [canonicalOrder, orderFrom_step _ _ (by decide), order_above hv 2 (by decide),
    symbolsOfLength, symbols_one hab hv]
  simp [symbols]

private theorem zero_add_one {a b : Fin n} {v : Vector Nat n} (hv : Marks v a b) (i : Nat) :
    Spec.countFrom v 0 i + Spec.countFrom v 1 i = n - i := by
  by_cases hi : i < n
  · rw [Spec.countFrom_step _ _ _ hi, Spec.countFrom_step _ _ _ hi, hv]
    have ih := zero_add_one hv (i+1)
    split <;> simp <;> omega
  · rw [Spec.countFrom_done _ _ _ hi, Spec.countFrom_done _ _ _ hi]
    omega
termination_by n - i

private theorem counts_marks {a b : Fin n} {v : Vector Nat n} (hab : a ≤ b) (hv : Marks v a b) :
    countsOf v = counts n (symbols a b).size := by
  have one : Spec.countOf v 1 = (symbols a b).size := by
    rw [← symbolsOfLength_size, symbolsOfLength, symbols_one hab hv]
    simp [symbols]
  apply Vector.ext
  intro i hi
  rw [countsOf_get, count_at]
  match i with
  | 0 =>
    simp only [ite_true]
    have hz := zero_add_one hv 0
    unfold Spec.countOf at *
    omega
  | 1 => simpa using one
  | i+2 =>
    rw [← symbolsOfLength_size, symbolsOfLength, symbols_above hv _ 0 (by omega)]
    simp

/-- Equal names give a zero-bit singleton; distinct names take one bit in ascending order. -/
def pair (a b : Fin n) : PrefixCode n :=
  if a = b then .single a
  else
    .canonical (counts n 2) (if a < b then #[a, b] else #[b, a])
      (by rw [sum_counts]; split <;> simp)

private theorem build_sorted {a b : Fin n} {v : Vector Nat n} (hab : a ≤ b) (hv : Marks v a b) :
    LeanWebP.PrefixCode.build v = .ok (pair a b) := by
  have hc := counts_marks hab hv
  have ho := order_marks hab hv
  unfold LeanWebP.PrefixCode.build
  simp only [valid hv, hc, ho]
  by_cases eq : a = b
  · subst b
    simp [symbols, pair, kraft_counts _ 1 (by decide), pure, Except.pure, bind, Except.bind]
  · have lt : a < b := Nat.lt_of_le_of_ne hab (fun h => eq (Fin.ext h))
    simp [symbols, pair, lt, eq, kraft_counts _ 2 (by decide), pure, Except.pure, bind, Except.bind]

theorem build_pair (a b : Fin n) :
    LeanWebP.PrefixCode.build (((Vector.replicate n 0).set a.val 1).set b.val 1) = .ok (pair a b) := by
  let v := ((Vector.replicate n 0).set a.val 1).set b.val 1
  have marks : Marks v a b := by
    intro i hi
    simp only [v, Vector.getElem_set, Vector.getElem_replicate]
    split <;> split <;> simp_all [eq_comm]
  by_cases le : a ≤ b
  · exact build_sorted le marks
  · have rev : Marks v b a := fun i hi => by simpa only [or_comm] using marks i hi
    have lt : b < a := Nat.lt_of_not_ge le
    have alt := build_sorted (a := b) (b := a) (Nat.le_of_lt lt) rev
    have ne : a ≠ b := by intro h; subst b; exact le (Nat.le_refl _)
    simpa [pair, ne, Ne.symm ne, lt, show ¬ a < b by omega] using alt

theorem build_single (a : Fin n) :
    LeanWebP.PrefixCode.build ((Vector.replicate n 0).set a.val 1) = .ok (.single a) := by
  have eq := build_pair a a
  simpa [pair] using eq

end LeanWebP.Fast.SimpleCode
