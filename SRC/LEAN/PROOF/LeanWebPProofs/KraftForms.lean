/-
The Kraft condition by length class (`Spec.kraftFrom`, what the decoder is proved
to check) equals the per-symbol sum (`Spec.kraftSumBySymbol`, the textbook form).

Both sides are unfolded one symbol at a time: removing the first symbol from the
by-length sum removes its share from exactly one length class.
-/
import CODE.LeanWebP.Spec.Huffman
import PROOF.LeanWebPProofs.PrefixCodes
import SPEC.LeanWebPSpec.SPECS_FOR_HUMANS.Security.PrefixCodes

namespace LeanWebPProofs

open LeanWebP

/-- One symbol's share of the code space in the per-symbol sum. -/
def symbolShare (l : Nat) : Nat := if l == 0 then 0 else 2 ^ (Spec.maxCodeLength - l)

/-- The per-symbol sum over the symbols from `start` on, by index. -/
def shareFrom {n : Nat} (lengths : Vector Nat n) (start : Nat) : Nat :=
  if h : start < n then symbolShare lengths[start] + shareFrom lengths (start + 1) else 0
termination_by n - start

/-- The by-length sum over the symbols from `start` on, for lengths `len` and up. -/
def classFrom {n : Nat} (lengths : Vector Nat n) (start len : Nat) : Nat :=
  if len ≤ Spec.maxCodeLength then
    Spec.countFrom lengths len start * 2 ^ (Spec.maxCodeLength - len) +
      classFrom lengths start (len + 1)
  else 0
termination_by Spec.maxCodeLength + 1 - len

/-- One symbol of length `l`, counted by length class from `len` up. -/
def classShare (l len : Nat) : Nat :=
  if len ≤ Spec.maxCodeLength then
    (if l == len then 2 ^ (Spec.maxCodeLength - len) else 0) + classShare l (len + 1)
  else 0
termination_by Spec.maxCodeLength + 1 - len

theorem foldl_share (lens : List Nat) (acc : Nat) :
    lens.foldl (fun acc len => if len == 0 then acc else acc + 2 ^ (Spec.maxCodeLength - len)) acc
      = acc + lens.foldl (fun acc len => if len == 0 then acc else acc + 2 ^ (Spec.maxCodeLength - len)) 0 := by
  induction lens generalizing acc with
  | nil => simp
  | cons l ls ih =>
    simp only [List.foldl_cons]
    rw [ih, ih (if l == 0 then 0 else 0 + 2 ^ (Spec.maxCodeLength - l))]
    split <;> omega

theorem bySymbol_drop {n : Nat} (lengths : Vector Nat n) :
    ∀ fuel start, n - start ≤ fuel →
      Spec.kraftSumBySymbol (lengths.toList.drop start) = shareFrom lengths start := by
  intro fuel
  induction fuel with
  | zero =>
    intro start h
    rw [List.drop_eq_nil_of_le (by simp; omega), shareFrom, dite_eq_right (by omega)]
    rfl
  | succ fuel ih =>
    intro start h
    by_cases hs : start < n
    · rw [List.drop_eq_getElem_cons (by simpa using hs), shareFrom, dite_eq_left hs]
      unfold Spec.kraftSumBySymbol
      rw [List.foldl_cons, foldl_share]
      have := ih (start + 1) (by omega)
      unfold Spec.kraftSumBySymbol at this
      rw [this, Vector.getElem_toList]
      simp only [symbolShare]
      split <;> simp
    · rw [List.drop_eq_nil_of_le (by simp; omega), shareFrom, dite_eq_right hs]
      rfl

theorem classShare_eq (l : Nat) :
    ∀ fuel len, Spec.maxCodeLength + 1 - len ≤ fuel →
      classShare l len =
        if len ≤ l ∧ l ≤ Spec.maxCodeLength then 2 ^ (Spec.maxCodeLength - l) else 0 := by
  have hmc : Spec.maxCodeLength = 15 := rfl
  intro fuel
  induction fuel with
  | zero =>
    intro len h
    rw [classShare, ite_eq_right (by omega), ite_eq_right (by omega)]
  | succ fuel ih =>
    intro len h
    by_cases hl : len ≤ Spec.maxCodeLength
    · rw [classShare, ite_eq_left hl, ih (len + 1) (by omega)]
      by_cases e : l = len
      · subst e; simp [hl]
      · have : (l == len) = false := by simpa using e
        rw [this]
        by_cases c : len + 1 ≤ l ∧ l ≤ Spec.maxCodeLength
        · rw [ite_eq_left c, ite_eq_left (show len ≤ l ∧ l ≤ Spec.maxCodeLength from ⟨by omega, c.2⟩)]
          simp
        · have c' : ¬ (len ≤ l ∧ l ≤ Spec.maxCodeLength) := fun ⟨a, b⟩ => c ⟨by omega, b⟩
          rw [ite_eq_right c, ite_eq_right c']
          simp
    · rw [classShare, ite_eq_right hl, ite_eq_right (by omega)]

theorem classFrom_step {n : Nat} (lengths : Vector Nat n) (start : Nat) (hs : start < n) :
    ∀ fuel len, Spec.maxCodeLength + 1 - len ≤ fuel →
      classFrom lengths start len =
        classShare lengths[start] len + classFrom lengths (start + 1) len := by
  intro fuel
  induction fuel with
  | zero =>
    intro len h
    rw [classFrom, ite_eq_right (by omega), classShare, ite_eq_right (by omega), classFrom, ite_eq_right (by omega)]
  | succ fuel ih =>
    intro len h
    by_cases hl : len ≤ Spec.maxCodeLength
    · rw [classFrom.eq_def lengths start len, ite_eq_left hl, classShare.eq_def _ len, ite_eq_left hl,
        classFrom.eq_def lengths (start + 1) len, ite_eq_left hl,
        ih (len + 1) (by omega), Spec.countFrom_step _ _ _ hs, Nat.add_mul]
      split <;> simp <;> omega
    · rw [classFrom, ite_eq_right hl, classShare, ite_eq_right hl, classFrom, ite_eq_right hl]

theorem classFrom_done {n : Nat} (lengths : Vector Nat n) (start : Nat) (hs : ¬ start < n) :
    ∀ fuel len, Spec.maxCodeLength + 1 - len ≤ fuel → classFrom lengths start len = 0 := by
  intro fuel
  induction fuel with
  | zero => intro len h; rw [classFrom, ite_eq_right (by omega)]
  | succ fuel ih =>
    intro len h
    by_cases hl : len ≤ Spec.maxCodeLength
    · rw [classFrom, ite_eq_left hl, ih (len + 1) (by omega), Spec.countFrom_done _ _ _ hs]; simp
    · rw [classFrom, ite_eq_right hl]

theorem classFrom_eq_shareFrom {n : Nat} (lengths : Vector Nat n)
    (hle : ∀ i (h : i < n), lengths[i] ≤ Spec.maxCodeLength) :
    ∀ fuel start, n - start ≤ fuel → classFrom lengths start 1 = shareFrom lengths start := by
  intro fuel
  induction fuel with
  | zero =>
    intro start h
    rw [classFrom_done lengths start (by omega) _ 1 (Nat.le_refl _), shareFrom, dite_eq_right (by omega)]
  | succ fuel ih =>
    intro start h
    by_cases hs : start < n
    · rw [classFrom_step lengths start hs _ 1 (Nat.le_refl _), ih (start + 1) (by omega),
        shareFrom.eq_def lengths start, dite_eq_left hs, classShare_eq _ _ 1 (Nat.le_refl _)]
      have := hle start hs
      simp only [symbolShare]
      by_cases z : lengths[start] = 0
      · simp [z]
      · have : (lengths[start] == 0) = false := by simpa using z
        rw [this, ite_eq_left (by omega)]; rfl
    · rw [classFrom_done lengths start hs _ 1 (Nat.le_refl _), shareFrom, dite_eq_right hs]

theorem kraftFrom_eq_classFrom {n : Nat} (lengths : Vector Nat n) :
    ∀ fuel len, Spec.maxCodeLength + 1 - len ≤ fuel →
      Spec.kraftFrom lengths len = classFrom lengths 0 len := by
  intro fuel
  induction fuel with
  | zero =>
    intro len h
    rw [Spec.kraftFrom_done _ _ (by omega), classFrom, ite_eq_right (by omega)]
  | succ fuel ih =>
    intro len h
    by_cases hl : len ≤ Spec.maxCodeLength
    · rw [Spec.kraftFrom_step _ _ hl, classFrom, ite_eq_left hl, ih (len + 1) (by omega)]
      rfl
    · rw [Spec.kraftFrom_done _ _ hl, classFrom, ite_eq_right hl]

/-- The per-symbol Kraft sum equals the by-length one when every length is at most 15. -/
theorem bySymbol_eq_kraftFrom {n : Nat} (lengths : Vector Nat n)
    (hle : ∀ i (h : i < n), lengths[i] ≤ Spec.maxCodeLength) :
    Spec.kraftSumBySymbol lengths.toList = Spec.kraftFrom lengths 1 := by
  have := bySymbol_drop lengths n 0 (by omega)
  rw [List.drop_zero] at this
  rw [this, kraftFrom_eq_classFrom lengths _ 1 (Nat.le_refl _),
    classFrom_eq_shareFrom lengths hle n 0 (by omega)]

/-- The two forms of the Kraft condition agree, and every multi-symbol table the
shipped reader returns satisfies the per-symbol form.

**Proved.** The first part unfolds both sums one symbol at a time
(`bySymbol_eq_kraftFrom`). The second follows the shipped reader to the reference
`build` (`Fast.CodeLengths.readPrefixCode_eq_ref`, `readPrefixCode_built`), whose
lengths are at most 15 and pass the Kraft walk with nothing left over
(`build_canonical`, `kraftWalk_saturates`). -/
theorem kraft_forms_agree : LeanWebPSpec.kraft_forms_agree := by
  refine ⟨fun lengths hle => bySymbol_eq_kraftFrom lengths hle, ?_⟩
  intro n b r counts symbols hfit r' h
  rw [Fast.CodeLengths.readPrefixCode_eq_ref] at h
  obtain ⟨lengths, hb⟩ := readPrefixCode_built h
  obtain ⟨hle, hc, hs, hk⟩ := build_canonical hb
  refine ⟨lengths, hc, hs, ?_⟩
  rw [bySymbol_eq_kraftFrom lengths hle, ← PrefixCode.weightedSum_eq_kraft lengths]
  exact (kraftWalk_saturates _).mp hk

end LeanWebPProofs
