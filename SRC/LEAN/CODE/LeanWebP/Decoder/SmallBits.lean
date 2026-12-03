import CODE.LeanWebP.Decoder.Peek8

namespace LeanWebP.SmallBits
open Lookup8

private def collect (k : UInt8) (j : Nat) : Nat → UInt32
  | 0 => 0
  | n+1 => (((k >>> UInt8.ofNat j) &&& 1).toUInt32) ||| (collect k (j+1) n <<< 1)

private theorem read_chunk {b : ByteArray} (r : BitReader b) (h : HasPair r)
    (j n : Nat) (hl : j + n ≤ 8) :
    (advance r j (by have := room h; omega)).readBits n =
      .ok (collect (key r h) j n, advance r (j+n) (by have := room h; omega)) := by
  induction n generalizing j with
  | zero => simp [BitReader.readBits, collect]
  | succ n ih =>
    simp only [BitReader.readBits, readBit_at r h j (by omega), Except.bind, Bind.bind,
      pure, Except.pure, collect]
    rw [ih (j+1) (by omega)]
    simp [Nat.add_assoc, Nat.add_comm 1 n]

@[inline] def masked (k : UInt8) (n : Nat) : UInt32 :=
  k.toUInt32 &&& (((1 : UInt32) <<< UInt32.ofNat n) - 1)

private theorem masked_eq : ∀ (k : Fin 256) (n : Fin 9),
    masked (UInt8.ofNat k.val) n.val = collect (UInt8.ofNat k.val) 0 n.val := by
  set_option maxRecDepth 8192 in decide +kernel

theorem masked_at {b} (r : BitReader b) (h : HasPair r) (n : Nat) (hn : n ≤ 8) :
    r.readBits n = .ok (masked (key r h) n, advance r n (by have := room h; omega)) := by
  have e := masked_eq ⟨(key r h).toNat, (key r h).toNat_lt⟩ ⟨n, by omega⟩
  simp only [UInt8.ofNat_toNat] at e
  rw [e]
  simpa [advance] using read_chunk r h 0 n (by omega)

def read {b : ByteArray} (r : BitReader b) (n : Nat) :
    Except ClosedError (UInt32 × BitReader b) :=
  if hn : n ≤ 8 then
    if h : HasPair r then .ok (masked (key r h) n, advance r n (by have := room h; omega))
    else r.readBits n
  else r.readBits n

theorem read_eq {b : ByteArray} (r : BitReader b) (n : Nat) :
    read r n = r.readBits n := by
  unfold read
  split
  next hn =>
    split
    next h =>
      have e := masked_eq ⟨(key r h).toNat, (key r h).toNat_lt⟩ ⟨n, by omega⟩
      simp only [UInt8.ofNat_toNat] at e
      rw [e]
      simpa [advance] using (read_chunk r h 0 n (by omega)).symm
    next => rfl
  next => rfl

end LeanWebP.SmallBits
