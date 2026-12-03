import CODE.LeanWebP.Decoder.Pixels
import CODE.LeanWebP.Decoder.Fast.WordCopy

namespace LeanWebP.Fast.RunSlots

/-- Forward insertion preserves every zero-slot cache, including its stored hash width. -/
theorem absent_eq {n : Nat} (cache : ColorCache 0) (pixels : Vector UInt32 n)
    (start count : Nat) (h : start + count ≤ n) :
    LeanWebP.Pixels.insertRun cache pixels start count h = cache := by
  induction count generalizing start with
  | zero => rfl
  | succ k ih =>
    simpa only [LeanWebP.Pixels.insertRun, LeanWebP.ColorCache.insert, dite_true] using
      ih (start + 1) (by omega)

/-- Machine key for a positive-width cache. The caller precomputes its shift once per run. -/
@[inline] def slotIndex (argb shift : UInt32) : USize := ((argb * hashMul) >>> shift).toUSize

theorem slotIndex_eq_ref (argb shift : UInt32) (bits : Nat) (hb : 0 < bits) (hle : bits ≤ 32)
    (hs : shift.toNat = 32 - bits) :
    (slotIndex argb shift).toNat = LeanWebP.hashKey argb bits := by
  simp only [slotIndex, UInt32.toNat_toUSize, UInt32.toNat_shiftRight, hs,
    Nat.mod_eq_of_lt (show 32 - bits < 32 by omega), Nat.shiftRight_eq_div_pow, LeanWebP.hashKey]

private theorem inc_nat (p stop : USize) (h : p < stop) : (p + 1).toNat = p.toNat + 1 := by
  have hlt := USize.lt_iff_toNat_lt.mp h
  have hh := stop.toNat_lt_size
  rw [USize.toNat_add]
  simp only [USize.toNat_one]
  exact Nat.mod_eq_of_lt (by change p.toNat + 1 < USize.size; omega)

/-- Visit copied pixels in increasing index order, retaining the most recent
write to each slot even when overlapping LZ copies created those pixels. -/
private def loop {n size : Nat} (pixels : Vector UInt32 n) (bits : Nat) (hb : 0 < bits)
    (hle : bits ≤ 32) (sz : size = 2^bits) (shift : UInt32) (hs : shift.toNat = 32-bits)
    (slots : Vector UInt32 size) (p stop : USize) (hn : stop.toNat ≤ n) : Vector UInt32 size :=
  if hp : p < stop then
    have hlt := USize.lt_iff_toNat_lt.mp hp
    let argb := pixels.uget p (by omega)
    let slot := slotIndex argb shift
    have hk : slot.toNat < size := by rw [sz, slotIndex_eq_ref _ _ _ hb hle hs]; exact hashKey_lt _ hle
    let updated : Vector UInt32 size := ⟨slots.toArray.uset slot argb (by simpa using hk), by simp⟩
    loop pixels bits hb hle sz shift hs updated (p+1) stop hn
  else slots
termination_by stop.toNat - p.toNat
decreasing_by have := inc_nat p stop hp; omega

private theorem loop_eq {n size : Nat} (pixels : Vector UInt32 n) (cc : ColorCache size)
    (hb : 0 < cc.bits) (sz : size = 2^cc.bits) (shift : UInt32) (hs : shift.toNat = 32-cc.bits)
    (p stop : USize) (hn : stop.toNat ≤ n) (len : Nat) (hend : stop.toNat = p.toNat+len) :
    { cc with slots := loop pixels cc.bits hb cc.hbits sz shift hs cc.slots p stop hn } =
      LeanWebP.Pixels.insertRun cc pixels p.toNat len (by omega) := by
  cases len with
  | zero =>
    have h : ¬p < stop := by intro e; have := USize.lt_iff_toNat_lt.mp e; omega
    rw [loop, dite_eq_right h, LeanWebP.Pixels.insertRun]
  | succ k =>
    have h := USize.lt_iff_toNat_lt.mpr (show p.toNat < stop.toNat by omega)
    have hi := inc_nat p stop h
    have nz : size ≠ 0 := by rw [sz]; exact Nat.ne_of_gt (Nat.pow_pos (by decide))
    rw [loop, dite_eq_left h, LeanWebP.Pixels.insertRun]
    let v := pixels.uget p (by omega)
    let key := slotIndex v shift
    let slots : Vector UInt32 size := ⟨cc.slots.toArray.uset key v (by
      rw [cc.slots.size_toArray, sz, slotIndex_eq_ref _ _ _ hb cc.hbits hs]
      exact hashKey_lt _ cc.hbits), by simp⟩
    let next := { cc with slots }
    have heq : next = cc.insert v := by
      unfold LeanWebP.ColorCache.insert
      simp only [nz, dite_false]
      unfold next
      congr 1
      have hk : LeanWebP.hashKey v cc.bits < size := by have := hashKey_lt v cc.hbits; omega
      change cc.slots.set key.toNat v (by simpa only [key, slotIndex_eq_ref _ _ _ hb cc.hbits hs] using hk) = cc.slots.set (LeanWebP.hashKey v cc.bits) v hk
      simp only [key, slotIndex_eq_ref _ _ _ hb cc.hbits hs]
    have ih := loop_eq pixels next hb sz shift hs (p+1) stop hn k (by omega)
    calc
      _ = LeanWebP.Pixels.insertRun next pixels (p+1).toNat k _ := ih
      _ = _ := by simp only [hi, heq]; rfl
termination_by len

/-- Absent caches need no scan. A zero-width present cache or an endpoint
outside the machine range uses the frozen chronological fold. -/
def insertRun {size n : Nat} (cc : ColorCache size) (pixels : Vector UInt32 n)
    (start count : Nat) (h : start+count ≤ n) : ColorCache size :=
  if hz : size = 0 then cc
  else if hb : 0 < cc.bits ∧ WordCopy.Fits start count then
    have sz := cc.hsize.resolve_left hz
    let shift := UInt32.ofNat (32-cc.bits)
    have hs : shift.toNat = 32-cc.bits := UInt32.toNat_ofNat_of_lt' (by change 32-cc.bits < 4294967296; omega)
    let stop := USize.ofNat (start+count)
    have hh : stop.toNat = start+count := USize.toNat_ofNat_of_lt' hb.2
    { cc with slots := loop pixels cc.bits hb.1 cc.hbits sz shift hs cc.slots (.ofNat start) stop (by omega) }
  else LeanWebP.Pixels.insertRun cc pixels start count h

theorem insertRun_eq_ref {size n : Nat} (cc : ColorCache size) (pixels : Vector UInt32 n)
    (start count : Nat) (h : start+count ≤ n) :
    insertRun cc pixels start count h = LeanWebP.Pixels.insertRun cc pixels start count h := by
  unfold insertRun
  split
  next hz => subst size; exact (absent_eq ..).symm
  next hz =>
    split
    next hb =>
      have hp := USize.toNat_ofNat_of_lt' (show start < USize.size by omega)
      have he := USize.toNat_ofNat_of_lt' hb.2
      have hs := UInt32.toNat_ofNat_of_lt' (show 32-cc.bits < 4294967296 by omega)
      simpa only [hp] using loop_eq pixels cc hb.1 (cc.hsize.resolve_left hz) _ hs
        (.ofNat start) (.ofNat (start+count)) (by omega) count (by omega)
    next => rfl

end LeanWebP.Fast.RunSlots
