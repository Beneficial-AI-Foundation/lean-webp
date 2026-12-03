import CODE.LeanWebP.Decoder.Peek8

namespace LeanWebP.BulkWindow

def Fits {b : ByteArray} (r : BitReader b) : Prop :=
  r.start + r.pos / 8 + 4 < r.limit

instance {b : ByteArray} (r : BitReader b) : Decidable (Fits r) :=
  inferInstanceAs (Decidable (_ < _))

theorem room {b : ByteArray} {r : BitReader b} (h : Fits r) :
    r.pos + 32 ≤ (r.limit - r.start) * 8 := by
  unfold Fits at h
  omega

@[inline] private def pack (a b c d e : UInt8) : UInt64 :=
  a.toUInt64 ||| (b.toUInt64 <<< 8) ||| (c.toUInt64 <<< 16) |||
    (d.toUInt64 <<< 24) ||| (e.toUInt64 <<< 32)

/-- Five bounded byte loads cover four possibly unaligned eight-bit keys. -/
@[inline] def gather {b : ByteArray} (r : BitReader b) (h : Fits r) : UInt64 :=
  let i := r.start + r.pos / 8
  have lim := r.hwin
  have hi : i + 4 < r.limit := h
  pack (b[i]'(by omega)) (b[i+1]'(by omega)) (b[i+2]'(by omega))
    (b[i+3]'(by omega)) (b[i+4]'(by omega))

@[inline] def keyAt (word : UInt64) (off : Nat) : UInt8 :=
  (word >>> UInt64.ofNat off).toUInt8

private def two (lo hi : UInt8) (j : Nat) : UInt8 :=
  ((lo.toUInt16 ||| (hi.toUInt16 <<< 8)) >>> (UInt8.ofNat j).toUInt16).toUInt8

private theorem lanes (a b c d e : UInt8) (off : Nat) (h : off < 32) :
    keyAt (pack a b c d e) off =
      if off < 8 then two a b (off%8) else if off < 16 then two b c (off%8)
      else if off < 24 then two c d (off%8) else two d e (off%8) := by
  apply UInt8.toBitVec_inj.mp
  apply BitVec.eq_of_getLsbD_eq
  intro i hi
  have indices : i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 ∨ i = 4 ∨ i = 5 ∨ i = 6 ∨ i = 7 := by omega
  -- Exhaust the 32 word offsets, then check each of the eight output bits.
  cases off
  iterate 31 (case' succ off => cases off)
  all_goals try omega
  all_goals rcases indices with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl
  all_goals simp +decide [keyAt, pack, two, BitVec.getLsbD_of_ge]

theorem pairAt {b : ByteArray} (r : BitReader b) (h : Fits r) (n : Nat) (hn : n ≤ 24) :
    Lookup8.HasPair (Lookup8.advance r n (by have := room h; omega)) := by
  unfold Fits at h
  simp only [Lookup8.HasPair, Lookup8.advance]
  omega

/-- Each of the four possible slices equals a fresh reference peek at that cursor. -/
theorem keyAt_eq {b : ByteArray} (r : BitReader b) (h : Fits r) (n : Nat) (hn : n ≤ 24) :
    keyAt (gather r h) (r.pos % 8 + n) =
      Lookup8.key (Lookup8.advance r n (by have := room h; omega)) (pairAt r h n hn) := by
  let i := r.start + r.pos / 8
  have bound : i + 4 < b.size := by have := r.hwin; have : i+4 < r.limit := h; omega
  let off := r.pos % 8 + n
  have ho : off < 32 := by dsimp [off]; omega
  have rem : (r.pos+n)%8 = off%8 := by dsimp [off]; omega
  have idx : r.start+(r.pos+n)/8 = i + off/8 := by dsimp [i,off]; omega
  change keyAt (pack (b[i]'(by omega)) (b[i+1]'(by omega)) (b[i+2]'(by omega))
    (b[i+3]'(by omega)) (b[i+4]'(by omega))) off =
    two (b[r.start+(r.pos+n)/8]'(by omega)) (b[r.start+(r.pos+n)/8+1]'(by omega)) ((r.pos+n)%8)
  rw [lanes _ _ _ _ _ _ ho]
  simp only [idx, rem]
  split <;> (try split) <;> (try split)
  all_goals first
    | simp [show off/8 = 0 by omega]
    | simp [show off/8 = 1 by omega]
    | simp [show off/8 = 2 by omega]
    | simp [show off/8 = 3 by omega]

theorem toNat_add (x y : USize) (h : x.toNat+y.toNat < USize.size) :
    (x+y).toNat = x.toNat+y.toNat := by
  rw [USize.toNat_add, Nat.mod_eq_of_lt h]

theorem ofNat_small {n : Nat} (h : n ≤ 65536) : (USize.ofNat n).toNat = n := by
  rw [USize.toNat_ofNat', Nat.mod_eq_of_lt]
  change n < USize.size
  rcases USize.size_eq with eq|eq <;> omega

private theorem offset (i : USize) (d : Nat) (hd : d ≤ 4) (hi : i.toNat+4 < USize.size) :
    (i+USize.ofNat d).toNat = i.toNat+d := by
  have hx := ofNat_small (n := d) (by omega)
  rw [toNat_add, hx]
  omega

@[inline] def gatherU (b : ByteArray) (i : USize) (h : i.toNat+4 < b.size)
    (hw : i.toNat+4 < USize.size) : UInt64 :=
  pack (b.uget i (by omega))
    (b.uget (i+USize.ofNat 1) (by rw [offset i 1 (by decide) hw]; omega))
    (b.uget (i+USize.ofNat 2) (by rw [offset i 2 (by decide) hw]; omega))
    (b.uget (i+USize.ofNat 3) (by rw [offset i 3 (by decide) hw]; omega))
    (b.uget (i+USize.ofNat 4) (by rw [offset i 4 (by decide) hw]; omega))

theorem gatherU_eq {b : ByteArray} (r : BitReader b) (i : USize)
    (ix : i.toNat = r.start+r.pos/8) (hf : Fits r) (hw : i.toNat+4 < USize.size) :
    gatherU b i (by have lim := r.hwin; unfold Fits at hf; omega) hw = gather r hf := by
  unfold gatherU gather
  have get (j : USize) (hj : j.toNat < b.size) : b.uget j hj = b[j.toNat]'hj := rfl
  simp only [get, offset i 1 (by decide) hw, offset i 2 (by decide) hw,
    offset i 3 (by decide) hw, offset i 4 (by decide) hw, ix]

end LeanWebP.BulkWindow
