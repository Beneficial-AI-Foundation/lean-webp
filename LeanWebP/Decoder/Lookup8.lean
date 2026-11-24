import LeanWebP.Decoder.Peek8
import LeanWebP.Decoder.PrefixCode

namespace LeanWebP.Lookup8

/-- Simulate at most eight canonical decisions on a known key, starting from
the same counts and offsets as the frozen decoder. A miss delegates to the
original code at the original cursor. This is used only while building a table. -/
private def walk {n : Nat} (counts : Vector Nat lengthSlots) (symbols : Array (Fin n))
    (k : UInt8) : (fuel depth code first index : Nat) → depth + fuel ≤ 8 →
    index + sumFrom counts (depth+1) ≤ symbols.size → Option (Fin n × Nat)
  | 0, _, _, _, _, _, _ => none
  | fuel+1, depth, code, first, index, hdepth, hfit =>
    have hlen : depth+1 < lengthSlots := by change _ < 16; omega
    let next := code ||| ((k >>> UInt8.ofNat depth) &&& 1).toNat
    let count := counts[depth+1]'hlen
    if hm : first ≤ next ∧ next - first < count then
      have hi : index + (next-first) < symbols.size := by
        have := count_le_sumFrom counts _ hlen
        dsimp [count] at hm
        omega
      some (symbols[index + (next-first)]'hi, depth+1)
    else
      walk counts symbols k fuel (depth+1) (next*2) ((first+count)*2) (index+count)
        (by omega) (by rw [sumFrom_step counts _ hlen] at hfit; dsimp [count]; omega)

/- Proof-only spelling of the W0 private declaration, which is preserved in
the frozen module. The reference runs the very same constant in decodeSymbol. -/
local macro "frozenStep" : term =>
  pure (Lean.mkIdent ((Lean.Name.num `_private.LeanWebP.Decoder.PrefixCode 0) ++
    `LeanWebP.PrefixCode.step))

local macro "frozenStepEq" : term =>
  pure (Lean.mkIdent ((Lean.Name.num `_private.LeanWebP.Decoder.PrefixCode 0) ++
    `LeanWebP.PrefixCode.step.eq_def))

private theorem walk_sound {n : Nat} {b : ByteArray} (counts : Vector Nat lengthSlots)
    (symbols : Array (Fin n)) (r : BitReader b) (hp : HasPair r) (sym : Fin n)
    (width : Nat) (hw : width ≤ 8) (fuel depth code first index : Nat)
    (hd : depth + fuel ≤ 8) (hf : index + sumFrom counts (depth+1) ≤ symbols.size)
    (hit : walk counts symbols (key r hp) fuel depth code first index hd hf = some (sym, width)) :
    frozenStep counts symbols (advance r depth (by have := room hp; omega))
      (depth+1) code first index hf =
      .ok (sym, advance r width (by have := room hp; omega)) := by
  induction fuel generalizing depth code first index with
  | zero => simp [walk] at hit
  | succ fuel ih =>
    have hlen : depth+1 < lengthSlots := by change _ < 16; omega
    have hdepth : depth < 8 := by omega
    rw [frozenStepEq]
    simp only [dite_eq_left hlen, readBit_at r hp depth hdepth, bind, Except.bind]
    rw [walk] at hit
    split at hit
    · rename_i hm
      simp only [dite_eq_left hm, pure, Except.pure]
      cases hit
      rfl
    · rename_i hm
      simp only [dite_eq_right hm]
      exact ih _ _ _ _ _ _ hit

private def candidate {n : Nat} (pc : PrefixCode n) (k : UInt8) : Option (Fin n × Nat) :=
  match pc with
  | .single _ => none
  | .canonical counts symbols hfit =>
    walk counts symbols k 8 0 0 0 0 (by decide) (by simpa using hfit)

private theorem candidate_sound {n : Nat} {b : ByteArray} (pc : PrefixCode n)
    (r : BitReader b) (hp : HasPair r) (sym : Fin n) (w : Nat) (hw : w ≤ 8)
    (hit : candidate pc (key r hp) = some (sym, w)) :
    pc.decodeSymbol r = .ok (sym, advance r w (by have := room hp; omega)) := by
  cases pc with
  | single s => simp [candidate] at hit
  | canonical counts symbols hf =>
    exact walk_sound counts symbols r hp sym w hw 8 0 0 0 0 (by decide) (by simpa using hf) hit

/-- On-demand canonical decoding for small descriptions. The low nibble is the
consumed width, and the remaining bits encode one plus the symbol. Zero is a miss. -/
private def scanKey {n} (counts : Vector Nat lengthSlots) (symbols : Array (Fin n))
    (k : UInt8) : (fuel depth code first index : Nat) → depth + fuel ≤ 8 →
    index + sumFrom counts (depth+1) ≤ symbols.size → Nat
  | 0, _, _, _, _, _, _ => 0
  | fuel+1, depth, code, first, index, hd, hf =>
    have hl : depth+1 < lengthSlots := by change _ < 16; omega
    let next := code ||| ((k >>> UInt8.ofNat depth) &&& 1).toNat
    let count := counts[depth+1]'hl
    if hm : first ≤ next ∧ next-first < count then
      have hi : index+(next-first) < symbols.size := by have := count_le_sumFrom counts _ hl; omega
      (symbols[index+(next-first)]'hi).val * 16 + 16 + (depth+1)
    else scanKey counts symbols k fuel (depth+1) (next*2) ((first+count)*2) (index+count)
      (by omega) (by rw [sumFrom_step counts _ hl] at hf; omega)

private theorem scanKey_hit {n} (counts : Vector Nat lengthSlots) (symbols : Array (Fin n))
    (k : UInt8) (fuel depth code first index : Nat) (hd : depth+fuel ≤ 8)
    (hf : index+sumFrom counts (depth+1) ≤ symbols.size) (v : Nat)
    (eq : scanKey counts symbols k fuel depth code first index hd hf = v) (hit : v ≠ 0) :
    ∃ s, walk counts symbols k fuel depth code first index hd hf = some (s,v%16) ∧
      s.val = v/16-1 ∧ v%16 ≤ 8 := by
  induction fuel generalizing depth code first index with
  | zero => simp [scanKey] at eq; omega
  | succ fuel ih =>
    rw [scanKey] at eq
    rw [walk]
    split at eq <;> rename_i hm
    · rw [dite_eq_left hm]
      dsimp only at eq
      have w : v%16 = depth+1 := by omega
      rw [w]
      exact ⟨_,rfl,by omega,by omega⟩
    · rw [dite_eq_right hm]
      exact ih _ _ _ _ _ _ eq

@[inline] def lengthKey {n} (pc : PrefixCode n) (k : UInt8) : Nat :=
  match pc with
  | .single s => s.val*16+16
  | .canonical counts syms hf => scanKey counts syms k 8 0 0 0 0 (by decide) (by simpa using hf)

theorem lengthKey_sound {n b} (pc : PrefixCode n) (r : BitReader b) (hr : HasPair r) (v : Nat)
    (eq : lengthKey pc (key r hr) = v) (hit : v ≠ 0) :
    ∃ (s : Fin n) (hw : v%16 ≤ 8), s.val = v/16-1 ∧
      pc.decodeSymbol r = .ok (s, advance r (v%16) (by have := room hr; omega)) := by
  cases pc with
  | single s =>
    simp only [lengthKey] at eq
    have w : v%16 = 0 := by omega
    exact ⟨s,by omega,by omega,by simp [PrefixCode.decodeSymbol,advance,w]⟩
  | canonical counts syms hf =>
    obtain ⟨s,hwalk,hval,hw⟩ := scanKey_hit counts syms (key r hr) 8 0 0 0 0 (by decide) (by simpa using hf) v eq hit
    exact ⟨s,hw,hval,candidate_sound (.canonical counts syms hf) r hr s _ hw hwalk⟩

/-- Zero marks a miss. The low nibble contains the number of bits consumed,
and the other twelve bits contain the symbol. Larger abstract symbols fall back. -/
private def pack {n : Nat} : Option (Fin n × Nat) → Nat
  | none => 0
  | some (s, w) =>
    if 0 < w ∧ w ≤ 8 ∧ s.val < 4096 then 16*s.val+w else 0

private theorem pack_lt {n : Nat} (c : Option (Fin n × Nat)) : pack c < 65536 := by
  cases c with
  | none => simp [pack]
  | some c => rcases c with ⟨s,w⟩; simp only [pack]; split <;> omega

private theorem unpack {n : Nat} {c : Option (Fin n × Nat)} {v : Nat}
    (eq : v = pack c) (nz : v ≠ 0) :
    ∃ s : Fin n, c = some (s, v%16) ∧ s.val = v/16 ∧ v%16 ≤ 8 := by
  cases c with
  | none => simp [pack] at eq; contradiction
  | some c =>
    rcases c with ⟨s,w⟩
    simp only [pack] at eq
    split at eq
    · refine ⟨s, ?_, ?_, ?_⟩
      · have : w = v % 16 := by omega
        rw [this]
      · omega
      · omega
    · contradiction

private def bytesOf (words : Vector Nat 256) : ByteArray :=
  ⟨Array.ofFn fun i : Fin 512 =>
    let v := words[i.val / 2]'(by have := i.isLt; omega)
    UInt8.ofNat (if i.val % 2 = 0 then v else v / 256)⟩

private theorem bytesOf_size (words : Vector Nat 256) : (bytesOf words).size = 512 := by
  simp [bytesOf, ByteArray.size]

private def wordAt (payload : ByteArray) (size : payload.size = 512) (k : UInt8) : Nat :=
  let i := 2*k.toNat
  have hk : k.toNat < 256 := k.toNat_lt
  (payload[i]'(by dsimp [i]; omega)).toNat +
    256 * (payload[i+1]'(by dsimp [i]; omega)).toNat

private theorem wordAt_bytesOf (words : Vector Nat 256) (k : UInt8)
    (hv : words[k.toNat]'k.toNat_lt < 65536) :
    wordAt (bytesOf words) (bytesOf_size words) k = words[k.toNat]'k.toNat_lt := by
  have hk : k.toNat < 256 := k.toNat_lt
  simp [wordAt, bytesOf, ByteArray.getElem_eq_getElem_data, UInt8.toNat_ofNat',
    show (2*k.toNat + 1)/2 = k.toNat by omega,
    show (2*k.toNat + 1)%2 = 1 by omega]
  omega

/-- The equality and size fields are erased. A table retains one 512-byte
packed payload and has no dependency on the size of the alphabet. -/
structure Table {n : Nat} (pc : PrefixCode n) where
  private mk ::
  payload : ByteArray
  size_eq : payload.size = 512
  private correct : ∀ k, wordAt payload size_eq k = pack (candidate pc k)

private def build {n : Nat} (pc : PrefixCode n) : Table pc :=
  let words := Vector.ofFn fun i : Fin 256 => pack (candidate pc (UInt8.ofNat i.val))
  let bytes := bytesOf words
  ⟨bytes, bytesOf_size words, fun k => by
    have hw : words[k.toNat]'k.toNat_lt = pack (candidate pc k) := by simp [words]
    exact (wordAt_bytesOf words k (hw ▸ pack_lt _)).trans hw⟩

/-- Call after all group codes have been read. Only a canonical code in a
single-group selector can allocate. The caller may also leave a cold code unprepared. -/
def prepare {n : Nat} (groupCount : Nat) (pc : PrefixCode n) : Option (Table pc) :=
  if groupCount = 1 then
    match pc with
    | .single _ => none
    | .canonical counts syms h => some (build (.canonical counts syms h))
  else none

theorem prepare_multi {n : Nat} (groupCount : Nat) (h : groupCount ≠ 1) (pc : PrefixCode n) :
    prepare groupCount pc = none := by simp [prepare, h]

private def decodeTable {n : Nat} {b : ByteArray} (pc : PrefixCode n) (t : Table pc)
    (r : BitReader b) : Except ClosedError (Fin n × BitReader b) :=
  if hp : HasPair r then
    let k := key r hp
    let v := wordAt t.payload t.size_eq k
    if nz : v ≠ 0 then
      have hu := unpack (t.correct k) nz
      have hs : v/16 < n := by obtain ⟨s, _, hs, _⟩ := hu; rw [← hs]; exact s.isLt
      have hw : v%16 ≤ 8 := by obtain ⟨_, _, _, hw⟩ := hu; exact hw
      .ok (⟨v/16, hs⟩, advance r (v%16) (by have := room hp; omega))
    else pc.decodeSymbol r
  else pc.decodeSymbol r

/-- A short tail or unresolved key starts the original decoder at its original
cursor. A hit performs two input-byte loads and advances by the stored length. -/
def decode {n : Nat} {b : ByteArray} (pc : PrefixCode n) (t : Option (Table pc))
    (r : BitReader b) : Except ClosedError (Fin n × BitReader b) :=
  match t with
  | none => pc.decodeSymbol r
  | some tbl => decodeTable pc tbl r

private theorem decodeTable_eq {n : Nat} {b : ByteArray} (pc : PrefixCode n)
    (t : Table pc) (r : BitReader b) : decodeTable pc t r = pc.decodeSymbol r := by
  unfold decodeTable
  split
  · rename_i hp
    dsimp only
    split
    · rename_i nz
      obtain ⟨s, hit, val, hw⟩ := unpack (t.correct (key r hp)) nz
      rw [candidate_sound pc r hp s _ hw hit]
      rcases s with ⟨s, hs⟩
      dsimp at val
      subst s
      rfl
    · rfl
  · rfl

/-- Exact result for any abstract prefix code and any valid reader window. -/
theorem decode_eq_decodeSymbol {n : Nat} {b : ByteArray} (pc : PrefixCode n)
    (t : Option (Table pc)) (r : BitReader b) : decode pc t r = pc.decodeSymbol r := by
  cases t with
  | none => rfl
  | some tbl => exact decodeTable_eq pc tbl r

theorem prepare_single {n : Nat} (groups : Nat) (s : Fin n) :
    prepare groups (.single s) = none := by simp [prepare]

theorem decode_prepared {n : Nat} {b : ByteArray} (groups : Nat) (pc : PrefixCode n)
    (r : BitReader b) : decode pc (prepare groups pc) r = pc.decodeSymbol r :=
  decode_eq_decodeSymbol ..

/-- 65535 cannot encode a hit, since the low nibble of a hit is at most 8.
Singletons carry their symbol and zero width, including symbol zero. -/
@[inline] def entry {n : Nat} (pc : PrefixCode n) (tbl : Option (Table pc)) (k : UInt8) : Nat :=
  match tbl with
  | none =>
    match pc with
    | .single s => s.val * 16
    | .canonical .. => 65535
  | some t =>
    let v := wordAt t.payload t.size_eq k
    if v = 0 then 65535 else v

theorem entry_sound {n : Nat} {b : ByteArray} (pc : PrefixCode n) (tbl : Option (Table pc))
    (r : BitReader b) (hp : HasPair r) (v : Nat)
    (he : entry pc tbl (key r hp) = v) (valid : v ≠ 65535) :
    ∃ (s : Fin n) (hw : v % 16 ≤ 8), s.val = v / 16 ∧
      pc.decodeSymbol r = .ok (s, advance r (v % 16) (by have := room hp; omega)) := by
  subst v
  cases tbl with
  | none =>
    cases pc with
    | single s =>
      refine ⟨s, by simp [entry], by simp [entry], ?_⟩
      simp [entry, PrefixCode.decodeSymbol, advance]
    | canonical counts syms h => exact False.elim (valid rfl)
  | some t =>
    simp only [entry] at valid ⊢
    split
    · rename_i hz
      simp [hz] at valid
    · rename_i hn
      obtain ⟨s, hs, hv, hw⟩ := unpack (t.correct (key r hp)) hn
      exact ⟨s, hw, hv, candidate_sound pc r hp s _ hw hs⟩

theorem entry_width {n : Nat} (pc : PrefixCode n) (tbl : Option (Table pc))
    (k : UInt8) (h : entry pc tbl k ≠ 65535) : entry pc tbl k % 16 ≤ 8 := by
  cases tbl with
  | none =>
    cases pc with
    | single s => simp [entry]
    | canonical counts syms fit => exact False.elim (h rfl)
  | some t =>
    simp only [entry] at h ⊢
    split
    · rename_i hz; simp [hz] at h
    · rename_i hn
      obtain ⟨_, _, _, hw⟩ := unpack (t.correct k) hn
      exact hw

end LeanWebP.Lookup8
