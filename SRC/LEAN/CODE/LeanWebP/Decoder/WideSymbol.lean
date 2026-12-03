import CODE.LeanWebP.Decoder.Lookup8
import CODE.LeanWebP.Decoder.PreparedWord

namespace LeanWebP.WideSymbol

open Lookup8 PreparedWord
variable {b : ByteArray}

def atPos (r : BitReader b) (hr : Fits r) (off : Nat) (ho : off ≤ 56) :=
  advance r off (by have := PreparedWord.room hr; omega)

private def bit (lo hi : UInt8) (j : Nat) :=
  if j < 8 then (lo >>> UInt8.ofNat j) &&& 1 else (hi >>> UInt8.ofNat (j-8)) &&& 1

private theorem bit_eq (r : BitReader b) (hr : Fits r) (off j : Nat) (ho : off ≤ 40) (hj : j < 15) :
    (atPos r hr (off+j) (by omega)).readBit =
      .ok (bit (keyAt (gather r hr) (r.pos%8+off)) (keyAt (gather r hr) (r.pos%8+(off+8))) j,
        atPos r hr (off+j+1) (by omega)) := by
  rw [PreparedWord.keyAt_eq r hr off (by omega), PreparedWord.keyAt_eq r hr (off+8) (by omega)]
  unfold bit
  split
  next h => simpa [atPos,advance,Nat.add_assoc] using
      readBit_at (atPos r hr off (by omega)) (pairAt r hr off (by omega)) j h
  next h =>
    have e : off+8+(j-8) = off+j := by omega
    have p : r.pos+(off+8)+(j-8) = r.pos+(off+j) := by omega
    have p' : r.pos+(off+8)+(j-8+1) = r.pos+(off+j+1) := by omega
    simpa only [atPos,advance,p,p'] using
      readBit_at (atPos r hr (off+8) (by omega)) (pairAt r hr (off+8) (by omega)) (j-8) (by omega)

local macro "frozenStep" : term =>
  pure (Lean.mkIdent ((Lean.Name.num `_private.CODE.LeanWebP.Decoder.PrefixCode 0) ++ `LeanWebP.PrefixCode.step))
local macro "frozenStepEq" : term =>
  pure (Lean.mkIdent ((Lean.Name.num `_private.CODE.LeanWebP.Decoder.PrefixCode 0) ++ `LeanWebP.PrefixCode.step.eq_def))

/-- The two register slices cover every canonical width, including 15. Only a
terminal result constructs a reader. Counts and symbols are borrowed. -/
private def scan {n} (counts : Vector Nat lengthSlots) (syms : Array (Fin n))
    (r : BitReader b) (hr : Fits r) (off : Nat) (ho : off ≤ 40) (lo hi : UInt8)
    (depth code first index : Nat) (hf : index+sumFrom counts (depth+1) ≤ syms.size) :
    Except ClosedError (Fin n × BitReader b) :=
  if h : depth+1 < lengthSlots then
    let k := code ||| (bit lo hi depth).toNat
    let count := counts[depth+1]'h
    if hm : first ≤ k ∧ k-first < count then
      have hs : index+(k-first) < syms.size := by have := count_le_sumFrom counts _ h; omega
      .ok (syms[index+(k-first)]'hs,atPos r hr (off+depth+1) (by change depth+1 < 16 at h; omega))
    else scan counts syms r hr off ho lo hi (depth+1) (k*2) ((first+count)*2) (index+count)
      (by rw [sumFrom_step counts _ h] at hf; omega)
  else .error (ClosedError.invalidHuffman s!"no code matched within {Spec.maxCodeLength} bits")
termination_by lengthSlots-(depth+1)

private theorem scan_eq {n} (counts : Vector Nat lengthSlots) (syms : Array (Fin n))
    (r : BitReader b) (hr : Fits r) (off : Nat) (ho : off ≤ 40)
    (depth code first index : Nat) (hd : depth ≤ 15)
    (hf : index+sumFrom counts (depth+1) ≤ syms.size) :
    scan counts syms r hr off ho (keyAt (gather r hr) (r.pos%8+off))
        (keyAt (gather r hr) (r.pos%8+(off+8))) depth code first index hf =
      frozenStep counts syms (atPos r hr (off+depth) (by omega)) (depth+1) code first index hf := by
  rw [scan,frozenStepEq]
  split
  next h =>
    simp only [bit_eq r hr off depth ho (by change depth+1 < 16 at h; omega),bind,Except.bind]
    split
    next => simp only [pure,Except.pure]
    next h' =>
      try rw [dite_neg h']
      simpa [Nat.add_assoc] using scan_eq counts syms r hr off ho (depth+1) _ _ _
        (by change depth+1 < 16 at h; omega) _
  next h => rfl
termination_by lengthSlots-(depth+1)

/-- At a known depth below eight, read the constant-position bit and bucket.
An inlined eight-step block leaves the 9–15-bit suffix in the shared loop. -/
@[inline] private def early {n} (counts : Vector Nat lengthSlots) (syms : Array (Fin n))
    (r : BitReader b) (hr : Fits r) (off : Nat) (ho : off ≤ 40) (lo : UInt8)
    (depth : Nat) (hd : depth < 8) (code first index : Nat)
    (hf : index+sumFrom counts (depth+1) ≤ syms.size)
    (next : (code first index : Nat) → index+sumFrom counts (depth+1+1) ≤ syms.size →
      Except ClosedError (Fin n × BitReader b)) :=
  have hl : depth+1 < lengthSlots := by change depth+1 < 16; omega
  let k := code ||| ((lo >>> UInt8.ofNat depth) &&& 1).toNat
  let count := counts[depth+1]'hl
  if hm : first ≤ k ∧ k-first < count then
    have hs : index+(k-first) < syms.size := by have := count_le_sumFrom counts _ hl; omega
    .ok (syms[index+(k-first)]'hs,atPos r hr (off+depth+1) (by omega))
  else next (k*2) ((first+count)*2) (index+count) (by rw [sumFrom_step counts _ hl] at hf; omega)

private theorem early_eq {n} (counts : Vector Nat lengthSlots) (syms : Array (Fin n))
    (r : BitReader b) (hr : Fits r) (off : Nat) (ho : off ≤ 40) (lo hi : UInt8)
    (depth : Nat) (hd : depth < 8) (code first index : Nat)
    (hf : index+sumFrom counts (depth+1) ≤ syms.size) (next)
    (ih : ∀ c f i h, next c f i h = scan counts syms r hr off ho lo hi (depth+1) c f i h) :
    early counts syms r hr off ho lo depth hd code first index hf next =
      scan counts syms r hr off ho lo hi depth code first index hf := by
  rw [scan]
  have hl : depth+1 < lengthSlots := by change depth+1 < 16; omega
  simp only [early,bit,ite_eq_left hd,dite_eq_left hl,ih]

private def block {n} (counts : Vector Nat lengthSlots) (syms : Array (Fin n))
    (r : BitReader b) (hr : Fits r) (off : Nat) (ho : off ≤ 40) (lo hi : UInt8)
    (hf : sumFrom counts 1 ≤ syms.size) :=
  early counts syms r hr off ho lo 0 (by decide) 0 0 0 (by simpa using hf) fun c f i h =>
    early counts syms r hr off ho lo 1 (by decide) c f i h fun c f i h =>
      early counts syms r hr off ho lo 2 (by decide) c f i h fun c f i h =>
        early counts syms r hr off ho lo 3 (by decide) c f i h fun c f i h =>
          early counts syms r hr off ho lo 4 (by decide) c f i h fun c f i h =>
            early counts syms r hr off ho lo 5 (by decide) c f i h fun c f i h =>
              early counts syms r hr off ho lo 6 (by decide) c f i h fun c f i h =>
                early counts syms r hr off ho lo 7 (by decide) c f i h fun c f i h =>
                  scan counts syms r hr off ho lo hi 8 c f i h

private theorem block_eq {n} (counts : Vector Nat lengthSlots) (syms : Array (Fin n))
    (r : BitReader b) (hr : Fits r) (off : Nat) (ho : off ≤ 40) (lo hi : UInt8)
    (hf : sumFrom counts 1 ≤ syms.size) :
    block counts syms r hr off ho lo hi hf =
      scan counts syms r hr off ho lo hi 0 0 0 0 (by simpa using hf) := by
  unfold block
  iterate 8 (apply early_eq; intro c f i h)
  rfl

/-- Resolve a symbol from an already bounded machine word. -/
def resolve {n} (pc : PrefixCode n) (r : BitReader b) (hr : Fits r) (word : UInt64)
    (off : Nat) (ho : off ≤ 40) : Except ClosedError (Fin n × BitReader b) :=
  match pc with
  | .single s => .ok (s,atPos r hr off (by omega))
  | .canonical c ss h => block c ss r hr off ho (keyAt word (r.pos%8+off))
        (keyAt word (r.pos%8+(off+8))) h

theorem resolve_eq {n} (pc : PrefixCode n) (r : BitReader b) (hr : Fits r)
    (off : Nat) (ho : off ≤ 40) :
    resolve pc r hr (gather r hr) off ho = pc.decodeSymbol (atPos r hr off (by omega)) := by
  cases pc with
  | single => rfl
  | canonical c ss h =>
    rw [resolve,block_eq]
    exact scan_eq c ss r hr off ho 0 0 0 0 (by decide) _

/-- Later channels on the cold continuation try their usual table first. -/
def fresh {n} (pc : PrefixCode n) (tbl : Option (Table pc)) (r : BitReader b) :=
  if hp : HasPair r then
    let v := entry pc tbl (key r hp)
    if hit : v ≠ 65535 then
      have h := entry_sound pc tbl r hp v rfl hit
      have hn : v/16 < n := by obtain ⟨s,_,e,_⟩ := h; rw [← e]; exact s.isLt
      have hw : v%16 ≤ 8 := entry_width _ _ _ hit
      Except.ok ((⟨v/16,hn⟩ : Fin n),advance r (v%16) (by have := Lookup8.room hp; omega))
    else if hr : Fits r then resolve pc r hr (gather r hr) 0 (by decide) else pc.decodeSymbol r
  else pc.decodeSymbol r

theorem fresh_eq {n} (pc : PrefixCode n) (tbl : Option (Table pc)) (r : BitReader b) :
    fresh pc tbl r = pc.decodeSymbol r := by
  unfold fresh
  split
  · dsimp only
    split
    next h =>
      obtain ⟨s,_,e,ok⟩ := entry_sound _ _ _ _ _ rfl h
      rw [ok]
      simp [← e]
    next h => split <;> first | exact resolve_eq .. | rfl
  · rfl

end LeanWebP.WideSymbol
