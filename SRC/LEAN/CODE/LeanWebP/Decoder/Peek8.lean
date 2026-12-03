import CODE.LeanWebP.Decoder.BitReader

namespace LeanWebP.Lookup8

/-- Only use the wide path when both addressed bytes belong to this window. -/
def HasPair {b : ByteArray} (r : BitReader b) : Prop :=
  r.start + r.pos / 8 + 1 < r.limit

instance {b : ByteArray} (r : BitReader b) : Decidable (HasPair r) :=
  inferInstanceAs (Decidable (_ < _))

theorem room {b : ByteArray} {r : BitReader b} (h : HasPair r) :
    r.pos + 8 ≤ (r.limit - r.start) * 8 := by
  unfold HasPair at h
  omega

def advance {b : ByteArray} (r : BitReader b) (n : Nat)
    (h : r.pos + n ≤ (r.limit-r.start)*8) : BitReader b :=
  { r with pos := r.pos + n, hpos := h }

private def combine (lo hi off : UInt8) : UInt8 :=
  ((lo.toUInt16 ||| (hi.toUInt16 <<< 8)) >>> off.toUInt16).toUInt8

def key {b : ByteArray} (r : BitReader b) (h : HasPair r) : UInt8 :=
  have hlim := r.hwin
  have hp : r.start + r.pos / 8 + 1 < r.limit := h
  let i := r.start + r.pos / 8
  combine (b[i]'(by dsimp [i]; omega)) (b[i+1]'(by dsimp [i]; omega))
    (UInt8.ofNat (r.pos % 8))

private theorem bit_combine (lo hi off j : UInt8) (ho : off < 8) (hj : j < 8) :
    (combine lo hi off >>> j) &&& 1 =
      if off + j < 8 then (lo >>> (off + j)) &&& 1
      else (hi >>> (off + j - 8)) &&& 1 := by
  unfold combine
  have o : off.toNat < 8 := ho
  have k : j.toNat < 8 := hj
  have sum : off.toNat + j.toNat < 16 := by omega
  split <;> rename_i h <;> apply UInt8.toBitVec_inj.mp <;> apply BitVec.eq_of_getLsbD_eq <;>
    intro i _ <;> cases i with
    | succ i => simp
    | zero =>
      simp only [UInt8.lt_iff_toNat_lt, UInt8.toNat_add, show (8 : UInt8).toNat = 8 by rfl] at h
      simp [Nat.mod_eq_of_lt k, Nat.mod_eq_of_lt (show off.toNat < 16 by omega),
        sum, k]
      first
      | have low : off.toNat + j.toNat < 8 := by omega
        simp [low, Nat.mod_eq_of_lt low]
      | have high : 8 ≤ off.toNat + j.toNat := by omega
        have idx : (248 + (off.toNat+j.toNat)) % 8 = off.toNat+j.toNat-8 := by omega
        simp [Nat.not_lt_of_ge high, BitVec.getLsbD_of_ge _ _ high, idx]

/-- Every bit used to build a table entry is exactly the next bit returned by
the historical reader, including the crossover to the second byte. -/
theorem readBit_at {b : ByteArray} (r : BitReader b) (h : HasPair r) (j : Nat) (hj : j < 8) :
    (advance r j (by have := room h; omega)).readBit =
      .ok (((key r h >>> UInt8.ofNat j) &&& 1),
        advance r (j+1) (by have := room h; omega)) := by
  have hr := room h
  have hpos : r.pos + j < (r.limit-r.start)*8 := by omega
  have hoff : r.pos % 8 < 8 := Nat.mod_lt _ (by decide)
  have h8 : ∀ i : Nat, i < 8 → UInt8.ofNat i < 8 := by
    intro i hi
    rw [UInt8.lt_iff_toNat_lt]
    change i % 256 < 8
    omega
  simp only [advance, BitReader.readBit, key, bit_combine _ _ _ _ (h8 _ hoff) (h8 _ hj)]
  have hadd : UInt8.ofNat (r.pos % 8) + UInt8.ofNat j = UInt8.ofNat (r.pos % 8 + j) := (UInt8.ofNat_add _ _).symm
  rw [hadd]
  by_cases hl : r.pos % 8 + j < 8
  · rw [ite_eq_left (h8 _ hl)]
    have hidx : (r.pos+j)/8 = r.pos/8 := by omega
    have hbit : (r.pos+j)%8 = r.pos%8+j := by omega
    simp [hpos, hidx, hbit, Nat.add_assoc]
  · have hi : ¬ UInt8.ofNat (r.pos%8+j) < 8 := by
      rw [UInt8.lt_iff_toNat_lt]
      change ¬ (r.pos % 8 + j) % 256 < 8
      omega
    rw [ite_eq_right hi]
    have hidx : (r.pos+j)/8 = r.pos/8+1 := by omega
    have hbit : (r.pos+j)%8 = r.pos%8+j-8 := by omega
    have hsub : UInt8.ofNat (r.pos%8+j-8) = UInt8.ofNat (r.pos%8+j) - 8 := by
      exact UInt8.ofNat_sub (by omega)
    simp [hpos, hidx, hbit, hsub, Nat.add_assoc]

end LeanWebP.Lookup8
