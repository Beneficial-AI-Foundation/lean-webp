/-
Canonical codes: complete tables are accepted, the symbol lists are the canonical
ones, and decoding a canonical codeword returns its symbol.
-/
import CODE.LeanWebP.Decoder.PrefixCode
import CODE.LeanWebP.Decoder.Lookup8
import CODE.LeanWebP.Decoder.Fast.PrefixCode
import CODE.LeanWebP.Decoder.Fast.FusedBuilder
import PROOF.LeanWebPProofs.PrefixCodes
import SPEC.LeanWebPSpec.SPECS_FOR_HUMANS.Correctness.CodeTables

namespace LeanWebPProofs

open LeanWebP LeanWebP.PrefixCode

/-! The frozen reference's decoding loop `step` is `private`; its name is built
here as in `PrefixCodes.lean`. -/

local macro "frozenStep" : term =>
  pure (Lean.mkIdent ((Lean.Name.num `_private.CODE.LeanWebP.Decoder.PrefixCode 0) ++
    `LeanWebP.PrefixCode.step))

local macro "frozenStepEq" : term =>
  pure (Lean.mkIdent ((Lean.Name.num `_private.CODE.LeanWebP.Decoder.PrefixCode 0) ++
    `LeanWebP.PrefixCode.step.eq_def))

/-! ## Complete codes are accepted -/
theorem weightedSum_le (counts : Vector Nat lengthSlots) (len : Nat) :
    weightedSum counts len ≤ sumFrom counts len * 2 ^ (Spec.maxCodeLength - len) := by
  by_cases hlen : len < lengthSlots
  · rw [weightedSum_step counts len hlen, sumFrom_step counts len hlen, Nat.add_mul]
    have ih := weightedSum_le counts (len + 1)
    have hm : 2 ^ (Spec.maxCodeLength - (len + 1)) ≤ 2 ^ (Spec.maxCodeLength - len) :=
      Nat.pow_le_pow_right (by decide) (by omega)
    have := Nat.mul_le_mul_left (sumFrom counts (len + 1)) hm
    omega
  · rw [weightedSum_done _ _ hlen]; exact Nat.zero_le _
termination_by lengthSlots - len


theorem checkLengths_of_le {n : Nat} (lengths : Vector Nat n)
    (h : ∀ i (hi : i < n), lengths[i] ≤ Spec.maxCodeLength) :
    PrefixCode.checkLengths lengths = .ok () := by
  have anyFalse : lengths.toArray.any (fun a => a > Spec.maxCodeLength) = false := by
    apply Array.any_eq_false.mpr
    intro i hi
    have hv := h i (by simpa using hi)
    change ¬decide (lengths[i]'(by simpa using hi) > Spec.maxCodeLength) = true
    simp only [decide_eq_true_eq]
    omega
  unfold PrefixCode.checkLengths
  rw [anyFalse]
  rfl

theorem complete_codes_accepted_of {n : Nat} (lengths : Vector Nat n)
    (hle : ∀ i (h : i < n), lengths[i] ≤ Spec.maxCodeLength)
    (hkraft : Spec.kraftFrom lengths 1 = 2 ^ Spec.maxCodeLength) :
    PrefixCode.kraftWalk (PrefixCode.countsOf lengths) 1 1 = .ok 0 ∧
    Fast.PrefixCode.build lengths =
      .ok (.canonical (PrefixCode.countsOf lengths) (PrefixCode.canonicalOrder lengths)
        (Nat.le_of_eq (PrefixCode.sumFrom_countsOf_eq lengths))) := by
  have hk : weightedSum (countsOf lengths) 1 = 2 ^ Spec.maxCodeLength := by
    rw [weightedSum_eq_kraft]; exact hkraft
  obtain ⟨r, hr⟩ := kraftWalk_ok (countsOf lengths) 1 1 (by rw [hk]; decide)
  have hinv := kraftWalk_invariant (countsOf lengths) lengthSlots 1 1 r (by decide) hr
  have hr0 : r = 0 := by
    rw [hk] at hinv
    have h2 : (1 : Nat) * 2 ^ (lengthSlots - 1) = 2 ^ Spec.maxCodeLength := by decide
    omega
  subst hr0
  have hsize : 2 ≤ (canonicalOrder lengths).size := by
    rw [← sumFrom_countsOf_eq]
    have := weightedSum_le (countsOf lengths) 1
    rw [hk] at this
    have h15 : (2 : Nat) ^ Spec.maxCodeLength = 2 * 2 ^ (Spec.maxCodeLength - 1) := by decide
    rw [h15] at this
    exact Nat.le_of_mul_le_mul_right this (Nat.two_pow_pos _)
  refine ⟨hr, ?_⟩
  rw [Fast.PrefixCode.build_eq_ref]
  unfold PrefixCode.build
  have hne : (canonicalOrder lengths).isEmpty = false := by
    apply Bool.eq_false_iff.mpr
    intro h
    have := Array.isEmpty_iff_size_eq_zero.mp h
    omega
  have hn1 : ((canonicalOrder lengths).size == 1) = false := by simp; omega
  simp [checkLengths_of_le lengths hle, hr, hne, hn1, bind, Except.bind, pure, Except.pure]

theorem complete_codes_accepted : LeanWebPSpec.complete_codes_accepted := by
  intro _n lengths hle hkraft
  exact complete_codes_accepted_of lengths hle hkraft

/-! ## The symbol lists are canonical -/

theorem symbolsFrom_mem {n : Nat} (lengths : Vector Nat n) (len start : Nat)
    (acc : Array (Fin n)) (s : Fin n) :
    s ∈ symbolsFrom lengths len start acc ↔ s ∈ acc ∨ (start ≤ s.val ∧ lengths[s] = len) := by
  by_cases hs : start < n
  · rw [symbolsFrom_step _ _ _ _ hs, symbolsFrom_mem lengths len (start + 1)]
    by_cases hm : lengths[start] = len
    · simp only [hm, beq_self_eq_true, ite_true, Array.mem_push]
      constructor
      · rintro ((h | h) | ⟨h1, h2⟩)
        · exact Or.inl h
        · subst h; exact Or.inr ⟨Nat.le_refl _, hm⟩
        · exact Or.inr ⟨by omega, h2⟩
      · rintro (h | ⟨h1, h2⟩)
        · exact Or.inl (Or.inl h)
        · by_cases e : s.val = start
          · left; right; exact Fin.ext e
          · right; exact ⟨by omega, h2⟩
    · have hm' : (lengths[start] == len) = false := by simpa using hm
      simp only [hm', Bool.false_eq_true, ite_false]
      constructor
      · rintro (h | ⟨h1, h2⟩)
        · exact Or.inl h
        · exact Or.inr ⟨by omega, h2⟩
      · rintro (h | ⟨h1, h2⟩)
        · exact Or.inl h
        · by_cases e : s.val = start
          · exfalso; apply hm
            have : s = ⟨start, hs⟩ := Fin.ext e
            subst this; exact h2
          · right; exact ⟨by omega, h2⟩
  · rw [symbolsFrom_done _ _ _ _ hs]
    constructor
    · exact Or.inl
    · rintro (h | ⟨h1, _⟩)
      · exact h
      · exact absurd s.isLt (by omega)
termination_by n - start

theorem symbolsFrom_sorted {n : Nat} (lengths : Vector Nat n) (len start : Nat)
    (acc : Array (Fin n)) (hp : acc.toList.Pairwise (fun a b => a.val < b.val))
    (hlt : ∀ a ∈ acc, a.val < start) :
    (symbolsFrom lengths len start acc).toList.Pairwise (fun a b => a.val < b.val) := by
  by_cases hs : start < n
  · rw [symbolsFrom_step _ _ _ _ hs]
    apply symbolsFrom_sorted
    · split
      · simp only [Array.toList_push, List.pairwise_append, List.pairwise_singleton,
          List.mem_singleton, forall_eq, true_and]
        exact ⟨hp, fun a ha => hlt a (by simpa using ha)⟩
      · exact hp
    · intro a ha
      split at ha
      · rcases Array.mem_push.mp ha with h | h
        · have := hlt a h; omega
        · subst h; simp
      · have := hlt a ha; omega
  · rw [symbolsFrom_done _ _ _ _ hs]; exact hp
termination_by n - start

theorem symbolsOfLength_mem {n : Nat} (lengths : Vector Nat n) (len : Nat) (s : Fin n) :
    s ∈ symbolsOfLength lengths len ↔ lengths[s] = len := by
  simp [symbolsOfLength, symbolsFrom_mem]

theorem symbolsOfLength_sorted {n : Nat} (lengths : Vector Nat n) (len : Nat) :
    (symbolsOfLength lengths len).toList.Pairwise (fun a b => a.val < b.val) :=
  symbolsFrom_sorted lengths len 0 #[] (by simp) (by simp)

theorem orderFrom_mem {n : Nat} (lengths : Vector Nat n) (len : Nat) (s : Fin n) :
    s ∈ orderFrom lengths len → len ≤ lengths[s] := by
  intro h
  by_cases hl : len < lengthSlots
  · rw [orderFrom_step _ _ hl, Array.mem_append] at h
    rcases h with h | h
    · rw [symbolsOfLength_mem] at h; omega
    · have := orderFrom_mem lengths (len + 1) s h; omega
  · rw [orderFrom_done _ _ hl] at h; simp at h
termination_by lengthSlots - len

theorem orderFrom_sorted {n : Nat} (lengths : Vector Nat n) (len : Nat) :
    (orderFrom lengths len).toList.Pairwise (LeanWebPSpec.canonLt lengths) := by
  by_cases hl : len < lengthSlots
  · rw [orderFrom_step _ _ hl, Array.toList_append, List.pairwise_append]
    refine ⟨?_, orderFrom_sorted lengths (len + 1), ?_⟩
    · apply List.Pairwise.imp_of_mem _ (symbolsOfLength_sorted lengths len)
      intro a b ha hb hab
      have ha' := (symbolsOfLength_mem lengths len a).mp (by simpa using ha)
      have hb' := (symbolsOfLength_mem lengths len b).mp (by simpa using hb)
      exact Or.inr ⟨by rw [ha', hb'], hab⟩
    · intro a ha b hb
      have ha' := (symbolsOfLength_mem lengths len a).mp (by simpa using ha)
      have hb' := orderFrom_mem lengths (len + 1) b (by simpa using hb)
      exact Or.inl (by omega)
  · rw [orderFrom_done _ _ hl]; simp
termination_by lengthSlots - len

theorem scan_buckets {n : Nat} (v : Vector Nat n) (i z : Nat) (b : Fast.FusedBuilder.Buckets n)
    {z' : Nat} {b' : Fast.FusedBuilder.Buckets n}
    (h : Fast.FusedBuilder.scan v i z b = .ok (z', b')) :
    ∀ (j : Nat) (hj : j < lengthSlots), 0 < j → b'[j] = symbolsFrom v j i b[j] := by
  intro j hj hpos
  rw [Fast.FusedBuilder.scan] at h
  split at h
  next hi =>
    dsimp only at h
    split at h
    next hz =>
      rw [scan_buckets v (i + 1) _ _ h j hj hpos, symbolsFrom_step _ _ _ _ hi]
      have : (v[i] == j) = false := by simp; omega
      simp [this]
    next hz =>
      split at h
      next hl =>
        rw [scan_buckets v (i + 1) _ _ h j hj hpos, symbolsFrom_step _ _ _ _ hi,
          Fast.FusedBuilder.appendSymbol_eq]
        by_cases e : v[i] = j
        · subst e; simp
        · have : (v[i] == j) = false := by simpa using e
          simp [this, Vector.getElem_set_ne hl hj e]
      next => cases h
  next hi =>
    cases h
    rw [symbolsFrom_done _ _ _ _ hi]
termination_by n - i

/-- Every state the streamed builder reaches keeps its invariant: resuming the
one-pass scan from it gives the same result as scanning from the start. -/
theorem streamed_agrees {n : Nat} {out : Array Nat} {bs : Fast.FusedBuilder.Buckets n}
    (h : LeanWebPSpec.StreamedState out bs) : ∃ z, Fast.StreamBuckets.Agrees out z bs := by
  induction h with
  | start => exact ⟨0, Fast.StreamBuckets.initial⟩
  | step k x hx h _ ih =>
    obtain ⟨z, hz⟩ := ih
    exact ⟨_, Fast.StreamBuckets.extend _ z _ k x hx h hz⟩

/-- The streamed builder's lists, with the lengths not yet read taken as 0, are the
lists the one-pass scan collects. -/
theorem streamed_scan {n : Nat} {out : Array Nat} {bs : Fast.FusedBuilder.Buckets n}
    (h : LeanWebPSpec.StreamedState out bs) (hn : out.size ≤ n) :
    ∃ z, Fast.FusedBuilder.scan
      (⟨out ++ Array.replicate (n - out.size) 0, by simp; omega⟩ : Vector Nat n) 0 0
      (Vector.replicate lengthSlots #[]) = .ok (z, bs) := by
  obtain ⟨z, hz⟩ := streamed_agrees h
  have full := Fast.StreamBuckets.extend out z bs (n - out.size) 0 (by decide) (by omega) hz
  have hrun : Fast.StreamBuckets.run bs out.size (n - out.size) 0 (by decide) (by omega) = bs := by
    simp [Fast.StreamBuckets.run]
  rw [hrun] at full
  refine ⟨Fast.StreamBuckets.zerosAfter z (n - out.size) 0, ?_⟩
  rw [full _ (fun i hi hv => rfl)]
  rw [Fast.FusedBuilder.scan, dite_eq_right (by simp; omega)]

theorem symbol_lists_are_canonical : LeanWebPSpec.symbol_lists_are_canonical := by
  have scanned : ∀ {n : Nat} (lengths : Vector Nat n) {zeros : Nat}
      {buckets : Fast.FusedBuilder.Buckets n},
      Fast.FusedBuilder.scan lengths 0 0 (Vector.replicate lengthSlots #[]) = .ok (zeros, buckets) →
      ∀ (len : Nat) (h : len < lengthSlots), 0 < len →
        buckets[len] = PrefixCode.symbolsOfLength lengths len := by
    intro _n lengths zeros buckets h len hl hpos
    rw [scan_buckets lengths 0 0 _ h len hl hpos]
    simp [symbolsOfLength]
  refine ⟨symbolsOfLength_mem, symbolsOfLength_sorted, scanned, ?_,
    fun lengths => orderFrom_sorted lengths 1⟩
  intro n out bs h hn len hl hpos
  obtain ⟨z, hz⟩ := streamed_scan h hn
  exact scanned _ hz len hl hpos

/-! ## Decoding follows the canonical code -/

theorem or_bit (a c : Nat) (hc : c < 2) : a * 2 ||| c = a * 2 + c := by
  apply Nat.eq_of_testBit_eq; intro i
  rw [Nat.testBit_or]
  cases i with
  | zero =>
    rcases (show c = 0 ∨ c = 1 by omega) with h | h <;> subst h <;> simp [Nat.testBit_zero] <;> omega
  | succ i =>
    simp only [Nat.testBit_succ]
    have h1 : a * 2 / 2 = a := by omega
    have h2 : c / 2 = 0 := by omega
    have h3 : (a * 2 + c) / 2 = a := by omega
    simp [h1, h2, h3]

theorem readBit_lt {b : ByteArray} {r r₁ : BitReader b} {bit : UInt8}
    (h : r.readBit = .ok (bit, r₁)) : bit.toNat < 2 := by
  unfold BitReader.readBit at h
  split at h
  · cases h
    simp only [UInt8.toNat_and]
    exact Nat.lt_of_le_of_lt Nat.and_le_right (by decide)
  · cases h

theorem readMSB_bounds {b : ByteArray} :
    ∀ (k : Nat) (r : BitReader b) (acc w : Nat) (r' : BitReader b),
      LeanWebPSpec.readMSB r k acc = .ok (w, r') →
      acc * 2 ^ k ≤ w ∧ w < (acc + 1) * 2 ^ k := by
  intro k
  induction k with
  | zero =>
    intro r acc w r' h
    simp only [LeanWebPSpec.readMSB, Except.ok.injEq, Prod.mk.injEq] at h
    obtain ⟨rfl, rfl⟩ := h
    simp
  | succ k ih =>
    intro r acc w r' h
    simp only [LeanWebPSpec.readMSB, bind, Except.bind] at h
    cases hb : r.readBit with
    | error e => rw [hb] at h; cases h
    | ok p =>
      obtain ⟨bit, r₁⟩ := p
      rw [hb] at h
      have hbit := readBit_lt hb
      obtain ⟨h1, h2⟩ := ih r₁ _ w r' h
      rw [Nat.pow_succ]
      constructor
      · calc acc * (2 ^ k * 2) = (acc * 2) * 2 ^ k := by
              rw [Nat.mul_comm (2 ^ k) 2, Nat.mul_assoc]
          _ ≤ (acc * 2 + bit.toNat) * 2 ^ k := Nat.mul_le_mul_right _ (by omega)
          _ ≤ w := h1
      · calc w < (acc * 2 + bit.toNat + 1) * 2 ^ k := h2
          _ ≤ (acc * 2 + 2) * 2 ^ k := Nat.mul_le_mul_right _ (by omega)
          _ = (acc + 1) * (2 ^ k * 2) := by
              rw [Nat.mul_comm (2 ^ k) 2, ← Nat.mul_assoc, Nat.add_mul, Nat.add_mul, Nat.add_mul]

theorem firstCode_succ (counts : Vector Nat lengthSlots) (m : Nat) (h1 : 1 ≤ m)
    (h : m < lengthSlots) :
    LeanWebPSpec.firstCode counts (m + 1) = (LeanWebPSpec.firstCode counts m + counts[m]) * 2 := by
  obtain ⟨k, rfl⟩ : ∃ k, m = k + 1 := ⟨m - 1, by omega⟩
  simp [LeanWebPSpec.firstCode, h]

/-- Later lengths start beyond every code of an earlier length. -/
theorem firstCode_grows (counts : Vector Nat lengthSlots) (len : Nat) (h1 : 1 ≤ len)
    (hlen : len < lengthSlots) :
    ∀ L, len < L → L < lengthSlots →
      (LeanWebPSpec.firstCode counts len + counts[len]) * 2 ^ (L - len)
        ≤ LeanWebPSpec.firstCode counts L := by
  intro L
  induction L with
  | zero => intro h; omega
  | succ m ih =>
    intro hm hL
    rw [firstCode_succ counts m (by omega) (by omega)]
    by_cases e : m = len
    · subst e; simp
    · have := ih (by omega) (by omega)
      rw [show m + 1 - len = (m - len) + 1 by omega, Nat.pow_succ, ← Nat.mul_assoc]
      exact Nat.mul_le_mul_right _ (Nat.le_trans this (Nat.le_add_right _ _))

theorem countBelow_mono {n : Nat} (lengths : Vector Nat n) (len a : Nat) :
    ∀ c, a ≤ c → LeanWebPSpec.countBelow lengths len a ≤ LeanWebPSpec.countBelow lengths len c := by
  intro c
  induction c with
  | zero => intro h; have : a = 0 := by omega
            subst this; exact Nat.le_refl _
  | succ c ih =>
    intro h
    by_cases e : a = c + 1
    · subst e; exact Nat.le_refl _
    · have := ih (by omega)
      simp only [LeanWebPSpec.countBelow]
      omega

theorem symbolsFrom_prefix {n : Nat} (lengths : Vector Nat n) (len start : Nat)
    (acc : Array (Fin n)) (i : Nat) (hi : i < acc.size) :
    (symbolsFrom lengths len start acc)[i]? = acc[i]? := by
  by_cases hs : start < n
  · rw [symbolsFrom_step _ _ _ _ hs]
    split
    · rw [symbolsFrom_prefix lengths len (start + 1) _ i (by simp; omega)]
      simp [Array.getElem?_push, show i ≠ acc.size by omega]
    · exact symbolsFrom_prefix lengths len (start + 1) _ i hi
  · rw [symbolsFrom_done _ _ _ _ hs]
termination_by n - start

theorem symbolsFrom_get {n : Nat} (lengths : Vector Nat n) (s : Fin n) (start : Nat)
    (acc : Array (Fin n)) (hstart : start ≤ s.val) :
    (symbolsFrom lengths lengths[s] start acc)[acc.size +
      (LeanWebPSpec.countBelow lengths lengths[s] s.val
        - LeanWebPSpec.countBelow lengths lengths[s] start)]? = some s := by
  have hs : start < n := by have := s.isLt; omega
  rw [symbolsFrom_step _ _ _ _ hs]
  by_cases e : start = s.val
  · simp only [e, Nat.sub_self, Nat.add_zero]
    rw [symbolsFrom_prefix _ _ _ _ _ (by simp)]
    simp
  · have hmono := countBelow_mono lengths lengths[s] (start + 1) s.val (by omega)
    have hstep : LeanWebPSpec.countBelow lengths lengths[s] (start + 1)
        = LeanWebPSpec.countBelow lengths lengths[s] start
          + (if lengths[start] = lengths[s] then 1 else 0) := by
      simp [LeanWebPSpec.countBelow, hs]
    have ih := symbolsFrom_get lengths s (start + 1)
      (if lengths[start] == lengths[s] then acc.push ⟨start, hs⟩ else acc) (by omega)
    by_cases m : lengths[start] = lengths[s]
    · have hm : (lengths[start] == lengths[s]) = true := by simpa using m
      simp only [hm, ite_true, Array.size_push] at ih
      simp only [m, ite_true] at hstep
      rw [hm]; simp only [ite_true]
      rw [show acc.size + (LeanWebPSpec.countBelow lengths lengths[s] s.val
            - LeanWebPSpec.countBelow lengths lengths[s] start)
          = acc.size + 1 + (LeanWebPSpec.countBelow lengths lengths[s] s.val
            - LeanWebPSpec.countBelow lengths lengths[s] (start + 1)) by omega]
      exact ih
    · have hm : (lengths[start] == lengths[s]) = false := by simpa using m
      simp only [hm, Bool.false_eq_true, ite_false] at ih
      simp only [m, ite_false, Nat.add_zero] at hstep
      rw [hm]; simp only [Bool.false_eq_true, ite_false]
      rw [hstep] at ih
      exact ih
termination_by n - start

theorem symbolsOfLength_get {n : Nat} (lengths : Vector Nat n) (s : Fin n) :
    (symbolsOfLength lengths lengths[s])[LeanWebPSpec.countBelow lengths lengths[s] s.val]?
      = some s := by
  have := symbolsFrom_get lengths s 0 #[] (Nat.zero_le _)
  simpa [symbolsOfLength, LeanWebPSpec.countBelow] using this

/-- The position of `s` in the full sorted list, from a split of it at length `len`. -/
theorem canonicalOrder_get {n : Nat} (lengths : Vector Nat n) (s : Fin n)
    (hL : lengths[s] < lengthSlots) (P : Array (Fin n))
    (hP : canonicalOrder lengths = P ++ orderFrom lengths lengths[s]) :
    (canonicalOrder lengths)[P.size + LeanWebPSpec.countBelow lengths lengths[s] s.val]?
      = some s := by
  have hget := symbolsOfLength_get lengths s
  have hlt : LeanWebPSpec.countBelow lengths lengths[s] s.val
      < (symbolsOfLength lengths lengths[s]).size := by
    rcases h : (symbolsOfLength lengths lengths[s])[LeanWebPSpec.countBelow lengths lengths[s]
        s.val]? with _ | x
    · rw [h] at hget; cases hget
    · exact (Array.getElem?_eq_some_iff.mp h).1
  rw [hP, orderFrom_step _ _ hL, Array.getElem?_append_right (by omega), Nat.add_sub_cancel_left,
    Array.getElem?_append_left hlt]
  exact hget

/-- Decoding follows a canonical codeword bit by bit: at each shorter length the code read
so far lies beyond every code of that length, and at the codeword's own length it names
the codeword's symbol. -/
theorem step_canonical {n : Nat} {b : ByteArray} (lengths : Vector Nat n) (s : Fin n)
    (hL : lengths[s] < lengthSlots) (r' : BitReader b) :
    ∀ (k len acc : Nat) (r : BitReader b) (P : Array (Fin n)) (code first index : Nat)
      (hinv : index + sumFrom (countsOf lengths) len ≤ (canonicalOrder lengths).size),
      1 ≤ len → len ≤ lengths[s] → len + k = lengths[s] + 1 →
      canonicalOrder lengths = P ++ orderFrom lengths len →
      code = acc * 2 → first = LeanWebPSpec.firstCode (countsOf lengths) len →
      index = P.size →
      LeanWebPSpec.readMSB r k acc = .ok (LeanWebPSpec.codeword lengths s, r') →
      frozenStep (countsOf lengths) (canonicalOrder lengths) r len code first index hinv
        = .ok (s, r') := by
  intro k
  induction k with
  | zero => intro len _ _ _ _ _ _ _ _ h1 h2 h3; omega
  | succ k ih =>
    intro len acc r P code first index hinv h1 h2 h3 hP hcode hfirst hindex hread
    subst hcode hfirst hindex
    have hlen : len < lengthSlots := by omega
    simp only [LeanWebPSpec.readMSB, bind, Except.bind] at hread
    cases hb : r.readBit with
    | error e => rw [hb] at hread; cases hread
    | ok p =>
    obtain ⟨bit, r₁⟩ := p
    rw [hb] at hread
    have hbit := readBit_lt hb
    have hor := or_bit acc bit.toNat hbit
    have hbounds := readMSB_bounds k r₁ _ _ r' hread
    simp only at hread hbounds
    rw [frozenStepEq, dite_eq_left_of_eq_true (eq_true hlen)]
    simp only [bind, Except.bind, hb]
    have hw : LeanWebPSpec.codeword lengths s
        = LeanWebPSpec.firstCode (countsOf lengths) lengths[s]
          + LeanWebPSpec.countBelow lengths lengths[s] s.val := rfl
    have hcount : (countsOf lengths)[lengths[s]]'hL = (symbolsOfLength lengths lengths[s]).size := by
      rw [countsOf_get, symbolsOfLength_size]
    have hrank : LeanWebPSpec.countBelow lengths lengths[s] s.val
        < (symbolsOfLength lengths lengths[s]).size := by
      have hget := symbolsOfLength_get lengths s
      rcases h : (symbolsOfLength lengths lengths[s])[LeanWebPSpec.countBelow lengths lengths[s]
          s.val]? with _ | x
      · rw [h] at hget; cases hget
      · exact (Array.getElem?_eq_some_iff.mp h).1
    by_cases hk : k = 0
    · -- The codeword's own length: the code read is the codeword, and it matches.
      subst hk
      have heq : len = lengths[s] := by omega
      simp only [LeanWebPSpec.readMSB, Except.ok.injEq, Prod.mk.injEq] at hread
      obtain ⟨hval, hr⟩ := hread
      subst hr
      have hcode : (acc * 2 ||| bit.toNat) = LeanWebPSpec.codeword lengths s := by omega
      have hf : LeanWebPSpec.firstCode (countsOf lengths) len
          = LeanWebPSpec.firstCode (countsOf lengths) lengths[s] := by rw [heq]
      have hc : (countsOf lengths)[len]'hlen = (countsOf lengths)[lengths[s]]'hL := by
        simp only [countsOf_get, heq]
      rw [heq] at hP
      split
      · rename_i hm
        simp only [pure, Except.pure, Except.ok.injEq, Prod.mk.injEq, and_true]
        have hP' := canonicalOrder_get lengths s hL P hP
        have key : ∀ i (hi : i < (canonicalOrder lengths).size),
            i = P.size + LeanWebPSpec.countBelow lengths lengths[s] s.val →
            (canonicalOrder lengths)[i] = s := by
          intro i hi e
          obtain ⟨_, hj⟩ := Array.getElem?_eq_some_iff.mp hP'
          simp only [e]
          exact hj
        apply key
        rw [hcode, hw, hf]
        omega
      · rename_i hm
        exfalso
        apply hm
        rw [hcode, hw, hf, hc]
        refine ⟨by omega, ?_⟩
        rw [hcount]
        omega
    · -- A shorter length: the code read so far is past every code of this length.
      have hgrow := firstCode_grows (countsOf lengths) len h1 hlen lengths[s] (by omega) hL
      have hkexp : lengths[s] - len = k := by omega
      rw [hkexp] at hgrow
      have hge : LeanWebPSpec.firstCode (countsOf lengths) len + (countsOf lengths)[len]
          ≤ acc * 2 + bit.toNat := by
        have hlt : (LeanWebPSpec.firstCode (countsOf lengths) len + (countsOf lengths)[len])
            * 2 ^ k < (acc * 2 + bit.toNat + 1) * 2 ^ k := by
          rw [hw] at hbounds; omega
        have := Nat.lt_of_mul_lt_mul_right hlt
        omega
      split
      · rename_i hm
        exfalso
        rw [hor] at hm
        omega
      · rename_i hm
        apply ih (len + 1) (acc * 2 + bit.toNat) r₁ (P ++ symbolsOfLength lengths len)
        · omega
        · omega
        · omega
        · rw [hP, orderFrom_step _ _ hlen, Array.append_assoc]
        · rw [hor]
        · rw [firstCode_succ _ _ h1 hlen]
        · rw [Array.size_append, countsOf_get _ _ hlen, symbolsOfLength_size]
        · exact hread

theorem canonical_decoding : LeanWebPSpec.canonical_decoding := by
  intro n b lengths counts symbols hfit s r r' hbuild hL1 hread
  rw [Fast.PrefixCode.build_eq_ref] at hbuild
  obtain ⟨hle, hcounts, hsymbols, _⟩ := build_canonical hbuild
  subst hcounts hsymbols
  have hL : lengths[s] < lengthSlots := by
    have := hle s.val s.isLt
    have : Spec.maxCodeLength = 15 := rfl
    have : lengthSlots = 16 := rfl
    simp only [Fin.getElem_fin] at *
    omega
  have hdec : (PrefixCode.canonical (countsOf lengths) (canonicalOrder lengths) hfit).decodeSymbol r
      = .ok (s, r') := by
    simp only [PrefixCode.decodeSymbol]
    apply step_canonical lengths s hL r' lengths[s] 1 0 r #[]
    · omega
    · exact hL1
    · omega
    · simp [canonicalOrder]
    · rfl
    · rfl
    · rfl
    · exact hread
  refine ⟨hdec, fun t => ?_⟩
  rw [Lookup8.decode_eq_decodeSymbol]
  exact hdec

end LeanWebPProofs
