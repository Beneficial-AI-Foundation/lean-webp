import CODE.LeanWebP.Decoder.Transforms

namespace LeanWebP.Fast.PixelMap

private theorem inc_nat (i stop : USize) (h : i < stop) : (i + 1).toNat = i.toNat + 1 := by
  have hlt := USize.lt_iff_toNat_lt.mp h
  have bound := stop.toNat_lt_size
  rw [USize.toNat_add]
  simp only [USize.toNat_one]
  exact Nat.mod_eq_of_lt (by change i.toNat + 1 < USize.size; omega)

/-- Each iteration reads a concrete pixel and replaces its own slot once. -/
@[specialize] private def loop (f : UInt32 → UInt32) (v : Vector UInt32 n) (i stop : USize)
    (hn : stop.toNat = n) : Vector UInt32 n :=
  if h : i < stop then
    have hi : i.toNat < n := by have := USize.lt_iff_toNat_lt.mp h; omega
    let next : Vector UInt32 n :=
      ⟨v.toArray.uset i (f (v.uget i hi)) (by simpa using hi), by simp⟩
    have step := inc_nat i stop h
    loop f next (i+1) stop hn
  else v
termination_by n-i.toNat
decreasing_by omega

private theorem loop_eq (f : UInt32 → UInt32) (src v : Vector UInt32 n) (i stop : USize)
    (hn : stop.toNat = n)
    (done : ∀ j (hj : j < n), j < i.toNat → v[j] = f src[j])
    (pending : ∀ j (hj : j < n), i.toNat ≤ j → v[j] = src[j]) :
    loop f v i stop hn = src.map f := by
  rw [loop]
  split
  next h =>
    have hi : i.toNat < n := by have := USize.lt_iff_toNat_lt.mp h; omega
    have step := inc_nat i stop h
    change loop f (v.set i.toNat (f v[i.toNat]) hi) (i+1) stop hn = _
    apply loop_eq
    · intro j hj early
      by_cases eq : i.toNat = j
      · subst j
        simp [pending i.toNat hi (Nat.le_refl _)]
      · simpa [Vector.getElem_set, eq] using done j hj (by omega)
    · intro j hj late
      have ne : i.toNat ≠ j := by omega
      simpa [Vector.getElem_set, ne] using pending j hj (by omega)
  next h =>
    have lim : n ≤ i.toNat := by
      apply Nat.le_of_not_gt
      intro bad
      exact h (USize.lt_iff_toNat_lt.mpr (by omega))
    apply Vector.ext
    intro j hj
    simp only [Vector.getElem_map]
    exact done j hj (by omega)
termination_by n-i.toNat
decreasing_by omega

@[inline] def map (f : UInt32 → UInt32) (v : Vector UInt32 n) : Vector UInt32 n :=
  if h : n < USize.size then
    loop f v 0 (.ofNat n) (USize.toNat_ofNat_of_lt' h)
  else v.map f

theorem map_eq (f : UInt32 → UInt32) (v : Vector UInt32 n) : map f v = v.map f := by
  unfold map
  split
  · apply loop_eq
    · simp
    · simp
  · rfl

end LeanWebP.Fast.PixelMap
