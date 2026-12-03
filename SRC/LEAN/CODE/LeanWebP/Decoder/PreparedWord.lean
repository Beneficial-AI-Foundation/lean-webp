import CODE.LeanWebP.Decoder.Peek8

set_option maxHeartbeats 1200000

namespace LeanWebP.PreparedWord

def Fits {b : ByteArray} (r : BitReader b) : Prop :=
  r.start + r.pos / 8 + 7 < r.limit

instance {b : ByteArray} (r : BitReader b) : Decidable (Fits r) :=
  inferInstanceAs (Decidable (_ < _))

theorem room {b : ByteArray} {r : BitReader b} (h : Fits r) :
    r.pos + 56 ≤ (r.limit - r.start) * 8 := by
  unfold Fits at h
  omega

@[inline] private def pack (a b c d e f g h : UInt8) : UInt64 :=
  a.toUInt64 ||| (b.toUInt64 <<< 8) ||| (c.toUInt64 <<< 16) |||
    (d.toUInt64 <<< 24) ||| (e.toUInt64 <<< 32) ||| (f.toUInt64 <<< 40) ||| (g.toUInt64 <<< 48) ||| (h.toUInt64 <<< 56)

/-- Load eight bytes within the logical chunk; all token peeks use this word. -/
@[inline] def gather {b : ByteArray} (r : BitReader b) (h : Fits r) : UInt64 :=
  let i := r.start + r.pos / 8
  have lim := r.hwin
  have hi : i + 7 < r.limit := h
  pack (b[i]'(by omega)) (b[i+1]'(by omega)) (b[i+2]'(by omega))
    (b[i+3]'(by omega)) (b[i+4]'(by omega)) (b[i+5]'(by omega)) (b[i+6]'(by omega)) (b[i+7]'(by omega))

@[inline] def keyAt (word : UInt64) (off : Nat) : UInt8 :=
  (word >>> UInt64.ofNat off).toUInt8

private def two (lo hi : UInt8) (j : Nat) : UInt8 :=
  ((lo.toUInt16 ||| (hi.toUInt16 <<< 8)) >>> (UInt8.ofNat j).toUInt16).toUInt8

private theorem lanes (a b c d e f g h : UInt8) (off : Nat) (bound : off < 56) :
    keyAt (pack a b c d e f g h) off =
      if off < 8 then two a b (off%8) else if off < 16 then two b c (off%8)
      else if off < 24 then two c d (off%8) else if off < 32 then two d e (off%8) else if off < 40 then two e f (off%8)
      else if off < 48 then two f g (off%8) else two g h (off%8) := by
  apply UInt8.toBitVec_inj.mp
  apply BitVec.eq_of_getLsbD_eq
  intro i hi
  have indices : i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 ∨ i = 4 ∨ i = 5 ∨ i = 6 ∨ i = 7 := by omega
  -- Exhaust the 56 word offsets, then check each of the eight output bits.
  cases off
  iterate 55 (case' succ off => cases off)
  all_goals try omega
  all_goals rcases indices with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl
  all_goals simp +decide [keyAt, pack, two, BitVec.getLsbD_of_ge]

theorem pairAt {b : ByteArray} (r : BitReader b) (h : Fits r) (n : Nat) (hn : n ≤ 48) :
    Lookup8.HasPair (Lookup8.advance r n (by have := room h; omega)) := by
  unfold Fits at h
  simp only [Lookup8.HasPair, Lookup8.advance]
  omega

/-- Every admissible slice equals a fresh reference peek at its logical cursor. -/
theorem keyAt_eq {b : ByteArray} (r : BitReader b) (h : Fits r) (n : Nat) (hn : n ≤ 48) :
    keyAt (gather r h) (r.pos % 8 + n) =
      Lookup8.key (Lookup8.advance r n (by have := room h; omega)) (pairAt r h n hn) := by
  let i := r.start + r.pos / 8
  have bound : i + 7 < b.size := by have := r.hwin; have : i+7 < r.limit := h; omega
  let off := r.pos % 8 + n
  have ho : off < 56 := by dsimp [off]; omega
  have rem : (r.pos+n)%8 = off%8 := by dsimp [off]; omega
  have idx : r.start+(r.pos+n)/8 = i + off/8 := by dsimp [i,off]; omega
  change keyAt (pack (b[i]'(by omega)) (b[i+1]'(by omega)) (b[i+2]'(by omega))
    (b[i+3]'(by omega)) (b[i+4]'(by omega)) (b[i+5]'(by omega)) (b[i+6]'(by omega)) (b[i+7]'(by omega))) off =
    two (b[r.start+(r.pos+n)/8]'(by omega)) (b[r.start+(r.pos+n)/8+1]'(by omega)) ((r.pos+n)%8)
  rw [lanes _ _ _ _ _ _ _ _ _ ho]
  simp only [idx, rem]
  repeat' split
  all_goals first
    | simp [show off/8 = 0 by omega]
    | simp [show off/8 = 1 by omega]
    | simp [show off/8 = 2 by omega]
    | simp [show off/8 = 3 by omega]
    | simp [show off/8 = 4 by omega]
    | simp [show off/8 = 5 by omega]
    | simp [show off/8 = 6 by omega]

end LeanWebP.PreparedWord
