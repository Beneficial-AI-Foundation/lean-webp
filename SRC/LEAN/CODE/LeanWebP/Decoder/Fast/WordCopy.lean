import CODE.LeanWebP.Decoder.Lz77

namespace LeanWebP.WordCopy

private theorem inc_nat (p stop : USize) (h : p < stop) : (p + 1).toNat = p.toNat + 1 := by
  have hlt := USize.lt_iff_toNat_lt.mp h
  have hh := stop.toNat_lt_size
  rw [USize.toNat_add]
  simp only [USize.toNat_one]
  exact Nat.mod_eq_of_lt (by change p.toNat + 1 < USize.size; omega)

private def write (buf : Vector UInt32 n) (dst src : USize) (hd : dst.toNat < n) (hs : src.toNat < n) :
    Vector UInt32 n :=
  ⟨buf.toArray.uset dst (buf.uget src hs) (by simpa using hd), by simp⟩

private theorem write_eq (buf : Vector UInt32 n) (dst src : USize) (hd : dst.toNat < n) (hs : src.toNat < n) :
    write buf dst src hd hs = buf.set dst.toNat buf[src.toNat] hd := by rfl

/-- Copy in forward order so an overlapping run reads the most recent write. -/
private def loop (buf : Vector UInt32 n) (dst dist stop : USize) (hb : dist ≤ dst) (hn : stop.toNat ≤ n) :
    Vector UInt32 n :=
  if h : dst < stop then
    have hd := USize.lt_iff_toNat_lt.mp h
    have hs := USize.toNat_sub_of_le dst dist hb
    have hinc := inc_nat dst stop h
    loop (write buf dst (dst - dist) (by omega) (by omega)) (dst + 1) dist stop
      (USize.le_iff_toNat_le.mpr (by have := USize.le_iff_toNat_le.mp hb; omega)) hn
  else buf
termination_by stop.toNat - dst.toNat
decreasing_by omega

private theorem loop_eq (buf : Vector UInt32 n) (dst dist stop : USize) (hb : dist ≤ dst) (hn : stop.toNat ≤ n)
    (hd : 0 < dist.toNat) (k : Nat) (hk : stop.toNat = dst.toNat + k) :
    loop buf dst dist stop hb hn = Lz77.copyRun buf dst.toNat dist.toNat hd
      (USize.le_iff_toNat_le.mp hb) k (by omega) := by
  cases k with
  | zero =>
    have h : ¬dst < stop := by intro e; have := USize.lt_iff_toNat_lt.mp e; omega
    rw [loop, dite_eq_right h, Lz77.copyRun]
  | succ k =>
    have h := USize.lt_iff_toNat_lt.mpr (show dst.toNat < stop.toNat by omega)
    rw [loop, dite_eq_left h, Lz77.copyRun]
    have hi := inc_nat dst stop h
    rw [loop_eq _ _ _ _ _ hn hd k (by omega)]
    simp only [write_eq, USize.toNat_sub_of_le _ _ hb, hi]
termination_by k

/-- Distance one repeats the preceding word, which is read once at entry. -/
private def fill (buf : Vector UInt32 n) (dst stop : USize) (value : UInt32) (hn : stop.toNat ≤ n) :
    Vector UInt32 n :=
  if h : dst < stop then
    have hi := inc_nat dst stop h
    have hd := USize.lt_iff_toNat_lt.mp h
    let updated : Vector UInt32 n :=
      ⟨buf.toArray.uset dst value (by simpa using (show dst.toNat < n by omega)), by simp⟩
    fill updated (dst + 1) stop value hn
  else buf
termination_by stop.toNat - dst.toNat
decreasing_by omega

private theorem fill_eq (buf : Vector UInt32 n) (dst stop : USize) (value : UInt32) (hn : stop.toNat ≤ n)
    (k : Nat) (hk : stop.toNat = dst.toNat + k) (hp : 1 ≤ dst.toNat)
    (previous : buf[dst.toNat - 1]'(by omega) = value) :
    fill buf dst stop value hn = Lz77.copyRun buf dst.toNat 1 (by decide) hp k (by omega) := by
  cases k with
  | zero =>
    have h : ¬dst < stop := by intro e; have := USize.lt_iff_toNat_lt.mp e; omega
    rw [fill, dite_eq_right h, Lz77.copyRun]
  | succ k =>
    have h := USize.lt_iff_toNat_lt.mpr (show dst.toNat < stop.toNat by omega)
    have hi := inc_nat dst stop h
    have hd : dst.toNat < n := by omega
    rw [fill, dite_eq_left h, Lz77.copyRun, previous]
    change fill (buf.set dst.toNat value hd) (dst + 1) stop value hn = _
    rw [fill_eq _ _ _ _ hn k (by omega) (by omega) (by simp [hi])]
    simp only [hi]
termination_by k

/-- Both cursors, including the exclusive end after the last write, must fit. -/
abbrev Fits (pos len : Nat) : Prop := pos + len < USize.size

/-- Use native cursors when the endpoint is representable, and preserve the
natural-number implementation for larger logical endpoints. -/
def copy (buf : Vector UInt32 n) (pos dist : Nat) (hd : 0 < dist) (hb : dist ≤ pos)
    (len : Nat) (hn : pos + len ≤ n) : Vector UInt32 n :=
  if h : Fits pos len then
    have hp := USize.toNat_ofNat_of_lt' (show pos < USize.size by omega)
    have hd' := USize.toNat_ofNat_of_lt' (show dist < USize.size by omega)
    have he := USize.toNat_ofNat_of_lt' h
    if h₁ : dist = 1 then
      fill buf (.ofNat pos) (.ofNat (pos + len)) (buf[pos - 1]'(by omega)) (by omega)
    else loop buf (.ofNat pos) (.ofNat dist) (.ofNat (pos + len))
      (USize.le_iff_toNat_le.mpr (by omega)) (by omega)
  else Lz77.copyRun buf pos dist hd hb len hn

theorem copy_eq (buf : Vector UInt32 n) (pos dist : Nat) (hd : 0 < dist) (hb : dist ≤ pos)
    (len : Nat) (hn : pos + len ≤ n) :
    copy buf pos dist hd hb len hn = Lz77.copyRun buf pos dist hd hb len hn := by
  unfold copy
  split
  next h =>
    have hp := USize.toNat_ofNat_of_lt' (show pos < USize.size by omega)
    have hd' := USize.toNat_ofNat_of_lt' (show dist < USize.size by omega)
    have he := USize.toNat_ofNat_of_lt' h
    split
    next h₁ =>
      subst dist
      rw [fill_eq _ _ _ _ _ len (by omega) (by omega) (by simp only [hp])]
      simp only [hp]
    next =>
      rw [loop_eq _ _ _ _ _ _ (by omega) len (by omega)]
      simp only [hp, hd']
  next => rfl

end LeanWebP.WordCopy
