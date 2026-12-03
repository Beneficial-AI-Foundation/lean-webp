import CODE.LeanWebP.Decoder.Fast.LookupPixels
import CODE.LeanWebP.Decoder.WideSymbol

namespace LeanWebP.Fast.LiteralBurst

open Lookup8 BulkWindow
variable {b : ByteArray}

structure Shape {cs : Nat} (codes : GroupCodes cs) where
  green : Table codes.green
  red : Table codes.red
  blue : Table codes.blue
  alphaBits : UInt32
  alphaSpec : ∃ a, codes.alpha = .single a ∧ alphaBits = UInt32.ofNat a.val <<< 24

/-- The burst borrows exactly three existing 512-byte table payloads. -/
theorem Shape.payloadBytes {cs : Nat} {codes : GroupCodes cs} (shape : Shape codes) :
    shape.green.payload.size + shape.red.payload.size + shape.blue.payload.size = 1536 := by
  rw [shape.green.size_eq, shape.red.size_eq, shape.blue.size_eq]

@[inline] private def readKey (word : UInt64) (off : UInt32) : UInt8 :=
  (word >>> off.toUInt64).toUInt8

private theorem key_eq (word : UInt64) (off : UInt32) :
    readKey word off = keyAt word off.toNat := by
  have h : UInt64.ofNat off.toNat = off.toUInt64 := by
    apply UInt64.toNat_inj.mp
    simp
  simp only [readKey,keyAt,h]

private theorem width_toNat (v : UInt32) : (v%16).toNat = v.toNat%16 := by
  rw [UInt32.toNat_mod]; rfl

private theorem toNat_add32 (a z : UInt32) (h : a.toNat+z.toNat < 2^32) :
    (a+z).toNat = a.toNat+z.toNat := by rw [UInt32.toNat_add, Nat.mod_eq_of_lt h]

private theorem symbolValue_eq (v : UInt32) : v / 16 = UInt32.ofNat (v.toNat/16) := by
  apply UInt32.toNat_inj.mp
  have hv := v.toNat_lt
  simp [UInt32.toNat_ofNat', UInt32.toNat_div, Nat.mod_eq_of_lt (show v.toNat/16 < 2^32 by omega)]

private theorem symbol {n : Nat} {pc : PrefixCode n} (t : Table pc) (r : BitReader b)
    (hf : Fits r) (used : Nat) (hu : used ≤ 24) (word : UInt64) (wEq : word=gather r hf)
    (off : UInt32) (offset : off.toNat = r.pos%8+used) (v : UInt32)
    (eq : raw t (readKey word off) = v) (nz : v ≠ 0) (hw : (v%16).toNat ≤ 8) :
    ∃ s : Fin n, s.val = v.toNat/16 ∧
      pc.decodeSymbol (advance r used (by have := BulkWindow.room hf; omega)) =
        .ok (s, advance r (used+(v%16).toNat) (by have := BulkWindow.room hf; omega)) := by
  subst word
  rw [key_eq,offset,keyAt_eq r hf used hu] at eq
  have h := entry_of_raw t _ (eq ▸ nz)
  rw [eq] at h
  have ne : v.toNat ≠ 65535 := by rw [width_toNat] at hw; omega
  obtain ⟨s,_,hs,decoded⟩ := entry_sound pc (some t) _ (pairAt r hf used hu) v.toNat h ne
  exact ⟨s,hs,by simpa [advance,Nat.add_assoc,width_toNat] using decoded⟩

structure Step {cs : Nat} (codes : GroupCodes cs) (r : BitReader b) where
  argb : UInt32
  bits : UInt32
  bounded : bits.toNat ≤ 24
  inWindow : r.pos + bits.toNat ≤ (r.limit-r.start)*8
  correct : ∃ hit : BulkLiteral.Hit codes r,
    hit.argb = argb ∧ hit.after = advance r bits.toNat inWindow

/-- A literal including resolved long channels consumes at most three 15-bit codes. -/
structure WideStep {cs : Nat} (codes : GroupCodes cs) (r : BitReader b) where
  argb : UInt32
  bits : UInt32
  bounded : bits.toNat ≤ 45
  inWindow : r.pos + bits.toNat ≤ (r.limit-r.start)*8
  correct : ∃ hit : BulkLiteral.Hit codes r,
    hit.argb = argb ∧ hit.after = advance r bits.toNat inWindow

/-- The uncommitted prefix of one literal. A miss carries the exact cursor of the
first unread channel and the already resolved literal values. -/
private inductive Stage where
  | green
  | red (green : Nat)
  | blue (green red : Nat)

private def Matched {cs} (codes : GroupCodes cs) (r cur : BitReader b) : Stage → Prop
  | .green => r = cur
  | .red g => ∃ s, codes.green.decodeSymbol r = .ok (s,cur) ∧
      classifyGreen s = .literal (UInt32.ofNat s.val) ∧ s.val = g
  | .blue g red => ∃ s t rr, codes.green.decodeSymbol r = .ok (s,rr) ∧
      classifyGreen s = .literal (UInt32.ofNat s.val) ∧ s.val = g ∧
      codes.red.decodeSymbol rr = .ok (t,cur) ∧ t.val = red

/-- An unresolved table key is already known; decode at the first unread bit. -/
private def unread {m} (pc : PrefixCode m) (r : BitReader b) :=
  if hr : PreparedWord.Fits r then
    WideSymbol.resolve pc r hr (PreparedWord.gather r hr) 0 (by decide)
  else pc.decodeSymbol r

private theorem unread_eq {m} (pc : PrefixCode m) (r : BitReader b) :
    unread pc r = pc.decodeSymbol r := by
  unfold unread
  split <;> first | apply WideSymbol.resolve_eq | rfl

private def finish {cs} {codes : GroupCodes cs} (shape : Shape codes)
    (r cur : BitReader b) (g red : Nat) (before : Matched codes r cur (.blue g red))
    (result : Except ClosedError (Fin Spec.numLiteralCodes × BitReader b))
    (sound : result = codes.blue.decodeSymbol cur) : Option (WideStep codes r) :=
  match result with
  | .error _ => none
  | .ok (blue,after) =>
    let width := after.pos-r.pos
    if h : after.start = r.start ∧ after.limit = r.limit ∧ r.pos ≤ after.pos ∧ width ≤ 45 then
      let bits := UInt32.ofNat width
      have hb : bits.toNat = width := by
        simp only [bits,UInt32.toNat_ofNat',Nat.mod_eq_of_lt (show width < 2^32 by omega)]
      have atEnd : r.pos+width=after.pos := by dsimp [width]; omega
      have inWindow : r.pos+bits.toNat ≤ (r.limit-r.start)*8 := by
        rw [hb,atEnd,← h.1,← h.2.1]; exact after.hpos
      have cursor : after = advance r bits.toNat inWindow := by
        cases r; cases after; simp_all [advance]
      let pixel := shape.alphaBits ||| UInt32.ofNat red <<< 16 ||| UInt32.ofNat g <<< 8 ||| UInt32.ofNat blue.val
      some ⟨pixel,bits,by omega,inWindow,by
        obtain ⟨gs,rs,r1,ge,lit,gv,re,rv⟩ := before
        obtain ⟨alpha,ae,av⟩ := shape.alphaSpec
        refine ⟨⟨pixel,after,gs,rs,blue,alpha,r1,cur,after,ge,lit,re,?_,?_,?_⟩,rfl,cursor⟩
        · exact sound.symm
        · simp [ae,PrefixCode.decodeSymbol]
        · simp [pixel,av,gv,rv]⟩
    else none

private def redSuffix {cs} {codes : GroupCodes cs} (shape : Shape codes)
    (r cur : BitReader b) (g : Nat) (before : Matched codes r cur (.red g))
    (result : Except ClosedError (Fin Spec.numLiteralCodes × BitReader b))
    (sound : result = codes.red.decodeSymbol cur) : Option (WideStep codes r) :=
  match result with
  | .error _ => none
  | .ok (red,after) =>
    finish shape r after g red.val (by
      obtain ⟨gs,ge,kind,val⟩ := before
      exact ⟨gs,red,cur,ge,kind,val,sound.symm,rfl⟩)
      (WideSymbol.fresh codes.blue (some shape.blue) after) (WideSymbol.fresh_eq ..)

/-- Cold continuation for a long green, red or blue. A nonliteral green or a
failed channel returns to the complete original token at its untouched cursor. -/
private def cold {cs} {codes : GroupCodes cs} (shape : Shape codes)
    (r cur : BitReader b) (stage : Stage) (before : Matched codes r cur stage) : Option (WideStep codes r) :=
  match stage with
  | .blue g red => finish shape r cur g red before (unread codes.blue cur) (unread_eq ..)
  | .red g => redSuffix shape r cur g before (unread codes.red cur) (unread_eq ..)
  | .green =>
    match e : unread codes.green cur with
    | .error _ => none
    | .ok (gs,after) =>
      if h : gs.val < Spec.numLiteralCodes then
        redSuffix shape r after gs.val (by
          obtain rfl := before
          exact ⟨gs,by rwa [unread_eq] at e,by simp [classifyGreen,h],rfl⟩)
          (WideSymbol.fresh codes.red (some shape.red) after) (WideSymbol.fresh_eq ..)
      else none

/-- The runtime arguments are three prepared payloads, constants and native words.
The reader is used only by erased proofs. -/
@[inline] private def orderedStep {α : Type} {cs : Nat} {codes : GroupCodes cs} (shape : Shape codes)
    (r : BitReader b) (hf : Fits r) (word : UInt64) (wEq : word=gather r hf)
    (align : UInt32) (alignEq : align.toNat=r.pos%8)
    (short : Step codes r → Option α)
    (miss : (off : UInt32) → (hin : r.pos + off.toNat ≤ (r.limit-r.start)*8) → (stage : Stage) →
      Matched codes r (advance r off.toNat hin) stage → Option α) : Option α :=
  let g := raw shape.green (readKey word align)
  if hg : g ≠ 0 ∧ g < 4096 then
    let k1 := g%16
    have gw : k1.toNat≤8 := raw_width _ _ hg.1
    let o2 := align+k1
    have off2 : o2.toNat=r.pos%8+k1.toNat := by rw [toNat_add32,alignEq]; omega
    let red := raw shape.red (readKey word o2)
    if hr : red ≠ 0 then
      let k2 := k1+red%16
      have rwid : (red%16).toNat ≤ 8 := raw_width _ _ hr
      have used2 : k2.toNat=k1.toNat+(red%16).toNat := toNat_add32 _ _ (by omega)
      let o3 := align+k2
      have off3 : o3.toNat=r.pos%8+k2.toNat := by rw [toNat_add32,alignEq]; omega
      let blue := raw shape.blue (readKey word o3)
      if hb : blue ≠ 0 then
        have bw : (blue%16).toNat ≤ 8 := raw_width _ _ hb
        let k3 := k2+blue%16
        have used3 : k3.toNat=k2.toNat+(blue%16).toNat := toNat_add32 _ _ (by omega)
        have total : k3.toNat≤24 := by omega
        let argb := shape.alphaBits ||| ((red/16) <<< 16) ||| ((g/16) <<< 8) ||| (blue/16)
        short ⟨argb,k3,total,by have := BulkWindow.room hf; omega, by
          obtain ⟨gs,gv,ge⟩ := symbol shape.green r hf 0 (by decide) word wEq align
            (by simpa using alignEq) g rfl hg.1 gw
          obtain ⟨rs,rv,re⟩ := symbol shape.red r hf k1.toNat (by omega) word wEq o2 off2 red rfl hr rwid
          obtain ⟨bs,bv,be⟩ := symbol shape.blue r hf k2.toNat (by omega) word wEq o3 off3 blue rfl hb bw
          obtain ⟨a,ha,av⟩ := shape.alphaSpec
          refine ⟨⟨argb,advance r k3.toNat (by have := BulkWindow.room hf; omega), ?_⟩,rfl,rfl⟩
          refine ⟨gs,rs,bs,a,advance r k1.toNat (by have := BulkWindow.room hf; omega),
            advance r k2.toNat (by have := BulkWindow.room hf; omega),
            advance r k3.toNat (by have := BulkWindow.room hf; omega),?_,?_,?_,?_,?_,?_⟩
          · simpa [advance,k1] using ge
          · have small : gs.val < Spec.numLiteralCodes := by
              have hglt : g.toNat < 4096 := hg.2
              change gs.val < 256; omega
            simp [classifyGreen,small]
          · simpa only [used2] using re
          · simpa only [used3] using be
          · simp [ha,PrefixCode.decodeSymbol,used3,used2]
          · simp only [argb,av,rv,gv,bv,symbolValue_eq]⟩
      else
        miss k2 (by have := BulkWindow.room hf; omega)
          (.blue (g.toNat/16) (red.toNat/16)) (by
            obtain ⟨gs,gv,ge⟩ := symbol shape.green r hf 0 (by decide) word wEq align
              (by simpa using alignEq) g rfl hg.1 gw
            obtain ⟨rs,rv,re⟩ := symbol shape.red r hf k1.toNat (by omega) word wEq o2 off2 red rfl hr rwid
            have small : gs.val < Spec.numLiteralCodes := by
              have h : g.toNat < 4096 := hg.2
              change gs.val < 256; omega
            exact ⟨gs,rs,advance r k1.toNat (by have := BulkWindow.room hf; omega),
              by simpa [advance,k1] using ge,by simp [classifyGreen,small],gv,by simpa [used2] using re,rv⟩)
    else
      miss k1 (by have := BulkWindow.room hf; omega)
        (.red (g.toNat/16)) (by
          obtain ⟨gs,gv,ge⟩ := symbol shape.green r hf 0 (by decide) word wEq align
            (by simpa using alignEq) g rfl hg.1 gw
          have small : gs.val < Spec.numLiteralCodes := by
            have h : g.toNat < 4096 := hg.2
            change gs.val < 256; omega
          exact ⟨gs,by simpa [advance,k1] using ge,by simp [classifyGreen,small],gv⟩)
  else if g = 0 then miss 0 (by simpa using r.hpos) .green (by cases r; rfl) else none

/-- Combine the validation of all three independently addressed loads in one word. -/
@[inline] private def byteReject (g red blue : UInt32) : UInt32 :=
  ((g%16) ^^^ 8) ||| ((red%16) ^^^ 8) |||
    (if blue = 0 then 1 else 0) ||| (if g < 4096 then 0 else 1)

private theorem byteReject_eq (g red blue : UInt32) :
    byteReject g red blue = 0 ↔ g%16 = 8 ∧ red%16 = 8 ∧ blue ≠ 0 ∧ g < 4096 := by
  by_cases hb : blue=0 <;> by_cases hg : g<4096 <;>
    simp [byteReject, hb, hg]

/-- Probe three byte-spaced channel keys from the same word. The two width checks
certify the offsets of the speculative red and blue reads before any bits commit. -/
@[inline] private def byteLiteral {cs : Nat} {codes : GroupCodes cs} (shape : Shape codes)
    (r : BitReader b) (hf : Fits r) (word : UInt64) (wEq : word=gather r hf)
    (align : UInt32) (alignEq : align.toNat=r.pos%8) : Option (Step codes r) :=
  let g := raw shape.green (readKey word align)
  let red := raw shape.red (readKey word (align+8))
  let blue := raw shape.blue (readKey word (align+16))
  if ok : byteReject g red blue = 0 then
    have hit := (byteReject_eq g red blue).mp ok
    let bits := 16 + blue%16
    let px := shape.alphaBits ||| ((red/16) <<< 16) ||| ((g/16) <<< 8) ||| (blue/16)
    have eight : (8 : UInt32).toNat = 8 := rfl
    have sixteen : (16 : UInt32).toNat = 16 := rfl
    have a8 : (align+8).toNat = r.pos%8+8 := by rw [toNat_add32,alignEq] <;> omega
    have a16 : (align+16).toNat = r.pos%8+16 := by rw [toNat_add32,alignEq] <;> omega
    have bw : (blue%16).toNat ≤ 8 := raw_width _ _ hit.2.2.1
    have len : bits.toNat = 16+(blue%16).toNat := toNat_add32 _ _ (by omega)
    have total : bits.toNat ≤ 24 := by omega
    some ⟨px,bits,by omega,by have := BulkWindow.room hf; omega,by
      have gn : g ≠ 0 := by intro h; simpa [h] using hit.1
      have rn : red ≠ 0 := by intro h; simpa [h] using hit.2.1
      obtain ⟨gs,gv,ge⟩ := symbol shape.green r hf 0 (by decide) word wEq align
        (by simpa using alignEq) g rfl gn (by rw [hit.1]; decide)
      obtain ⟨rs,rv,re⟩ := symbol shape.red r hf 8 (by decide) word wEq (align+8)
        a8 red rfl rn (by rw [hit.2.1]; decide)
      obtain ⟨bs,bv,be⟩ := symbol shape.blue r hf 16 (by decide) word wEq (align+16)
        a16 blue rfl hit.2.2.1 bw
      obtain ⟨alpha,ha,av⟩ := shape.alphaSpec
      refine ⟨⟨px,advance r bits.toNat (by have := BulkWindow.room hf; omega),?_⟩,rfl,rfl⟩
      refine ⟨gs,rs,bs,alpha,advance r 8 (by have := BulkWindow.room hf; omega),
        advance r 16 (by have := BulkWindow.room hf; omega),
        advance r bits.toNat (by have := BulkWindow.room hf; omega),?_,?_,?_,?_,?_,?_⟩
      · simpa [advance,hit.1] using ge
      · have small : gs.val < Spec.numLiteralCodes := by
          have h : g.toNat < 4096 := hit.2.2.2
          change gs.val < 256
          omega
        simp [classifyGreen,small]
      · simpa [hit.2.1] using re
      · simpa only [len] using be
      · simp [ha,PrefixCode.decodeSymbol]
      · simp only [px,av,rv,gv,bv,symbolValue_eq]⟩
  else none

@[inline] private def stepWith {α : Type} {cs : Nat} {codes : GroupCodes cs} (shape : Shape codes)
    (r : BitReader b) (hf : Fits r) (word : UInt64) (wEq : word=gather r hf)
    (align : UInt32) (alignEq : align.toNat=r.pos%8)
    (short : Step codes r → Option α)
    (miss : (off : UInt32) → (hin : r.pos + off.toNat ≤ (r.limit-r.start)*8) → (stage : Stage) →
      Matched codes r (advance r off.toNat hin) stage → Option α) : Option α :=
  match byteLiteral shape r hf word wEq align alignEq with
  | some hit => short hit
  | none => orderedStep shape r hf word wEq align alignEq short miss

/-- A confirmed byte-spaced hit produces the same call to the short continuation.
A miss retains the ordered first-unread continuation for any result type. -/
theorem stepWith_eq_ordered {α : Type} {cs : Nat} {codes : GroupCodes cs} (shape : Shape codes)
    (r : BitReader b) (hf : Fits r) (word : UInt64) (wEq : word=gather r hf)
    (align : UInt32) (alignEq : align.toNat=r.pos%8)
    (short : Step codes r → Option α)
    (miss : (off : UInt32) → (hin : r.pos + off.toNat ≤ (r.limit-r.start)*8) → (stage : Stage) →
      Matched codes r (advance r off.toNat hin) stage → Option α) :
    stepWith shape r hf word wEq align alignEq short miss =
      orderedStep shape r hf word wEq align alignEq short miss := by
  unfold stepWith byteLiteral
  dsimp only
  simp only [byteReject_eq]
  by_cases h : raw shape.green (readKey word align)%16 = 8 ∧
      raw shape.red (readKey word (align+8))%16 = 8 ∧
      raw shape.blue (readKey word (align+16)) ≠ 0 ∧ raw shape.green (readKey word align) < 4096
  · simp only [dite_eq_left h]
    obtain ⟨gw,rw,bw,lit⟩ := h
    have gn : raw shape.green (readKey word align) ≠ 0 := by
      intro z
      simp [z] at gw
    have rn : raw shape.red (readKey word (align+8)) ≠ 0 := by
      intro z
      simp [z] at rw
    simp [orderedStep,gn,lit,gw,rn,rw,bw]
  · simp only [dite_eq_right h]

/-- Retain the original short-table contract, including its 24-bit bound. -/
@[inline] def step {cs : Nat} {codes : GroupCodes cs} (shape : Shape codes)
    (r : BitReader b) (hf : Fits r) (word : UInt64) (wEq : word=gather r hf)
    (align : UInt32) (alignEq : align.toNat=r.pos%8) : Option (Step codes r) :=
  stepWith shape r hf word wEq align alignEq some fun _ _ _ _ => none

@[inline] private def widen {cs : Nat} {codes : GroupCodes cs} {r : BitReader b}
    (hit : Step codes r) : Option (WideStep codes r) :=
  some ⟨hit.argb, hit.bits, Nat.le_trans hit.bounded (by decide), hit.inWindow, hit.correct⟩

/-- One literal transaction from a materialized reader. -/
@[inline] def stepWide {cs : Nat} {codes : GroupCodes cs} (shape : Shape codes)
    (r : BitReader b) (hf : Fits r) (word : UInt64) (wEq : word=gather r hf)
    (align : UInt32) (alignEq : align.toNat=r.pos%8) : Option (WideStep codes r) :=
  stepWith shape r hf word wEq align alignEq widen fun off hin stage known =>
    cold shape r (advance r off.toNat hin) stage known

@[inline] private def put {n : Nat} (v : Vector UInt32 n) (i : USize) (x : UInt32)
    (h : i.toNat<n) : Vector UInt32 n :=
  ⟨v.toArray.uset i x (by simpa using h), by simp⟩

private theorem put_eq {n : Nat} (v : Vector UInt32 n) (i : USize) (x : UInt32)
    (h : i.toNat<n) : put v i x h = v.set i.toNat x h := by rfl

theorem consumed {n cs : Nat} (width : Nat) (sel : CodeSelector cs)
    (codes : GroupCodes cs) (chosen : ∀ i, sel.codesFor width i = some codes)
    (cc : ColorCache cs) (zero : cs=0) (r : BitReader b)
    (v : Vector UInt32 n) (p : Nat) (hp : p<n) (h : BulkLiteral.Hit codes r) :
    LeanWebP.Pixels.decodePixels width sel r v cc p =
      LeanWebP.Pixels.decodePixels width sel h.after (v.set p h.argb hp) cc (p+1) := by
  obtain ⟨g,red,blue,alpha,r1,r2,r3,hg,hc,hr,hb,ha,hx⟩ := h.sound
  rw [LeanWebP.Pixels.decodePixels]
  simp only [show ¬ n≤p by omega, dite_false,chosen]
  split
  · rename_i _ he; rw [hg] at he; contradiction
  · rename_i gs rr he; rw [hg] at he; cases he
    simp [hc,hr,hb,ha,hx,LeanWebP.ColorCache.insert,zero]

@[inline] def reader (base : BitReader b) (cur : USize)
    (h : cur.toNat ≤ (base.limit-base.start)*8) : BitReader b :=
  {base with pos:=cur.toNat,hpos:=h}

/-- Materialize the reader only at the first unresolved channel. Ordinary
short-table hits carry just the machine cursor through the span. -/
@[noinline] private def resumeAt {cs} {codes : GroupCodes cs} (shape : Shape codes)
    (base : BitReader b) (cur : USize) (window : cur.toNat ≤ (base.limit-base.start)*8)
    (off : UInt32) (hin : cur.toNat + off.toNat ≤ (base.limit-base.start)*8) (stage : Stage)
    (known : Matched codes (reader base cur window) (advance (reader base cur window) off.toNat hin) stage) :=
  cold shape (reader base cur window) (advance (reader base cur window) off.toNat hin) stage known

structure State (b : ByteArray) (n : Nat) where
  r : BitReader b
  pixels : Vector UInt32 n
  pos : Nat

/-- Equal full decoding from either end of the burst, with the same cache. -/
def Related {n cs : Nat} (codes : GroupCodes cs) (r : BitReader b) (v : Vector UInt32 n)
    (p : Nat) (s : State b n) : Prop :=
  p ≤ s.pos ∧ ∀ width (sel : CodeSelector cs) (cc : ColorCache cs), cs=0 →
    (∀ i, sel.codesFor width i = some codes) →
    LeanWebP.Pixels.decodePixels width sel r v cc p = LeanWebP.Pixels.decodePixels width sel s.r s.pixels cc s.pos

@[inline] private def stop {cs n : Nat} (codes : GroupCodes cs) (r : BitReader b)
    (v : Vector UInt32 n) (p : Nat) : {s : State b n // Related codes r v p s} :=
  ⟨⟨r,v,p⟩,Nat.le_refl _,fun _ _ _ _ _ => rfl⟩

structure Next {cs : Nat} (codes : GroupCodes cs) (base : BitReader b)
    (cur : USize) (window : cur.toNat ≤ (base.limit-base.start)*8) where
  argb : UInt32
  next : USize
  inWindow : next.toNat ≤ (base.limit-base.start)*8
  correct : ∃ hit : BulkLiteral.Hit codes (reader base cur window),
    hit.argb = argb ∧ hit.after = reader base next inWindow

@[inline] private def one {cs : Nat} {codes : GroupCodes cs} (shape : Shape codes) (base : BitReader b)
    (sb eb cur : USize) (hs : sb.toNat=base.start) (he : eb.toNat=base.limit)
    (capacity : b.size*8+32 < USize.size) (window : cur.toNat ≤ (base.limit-base.start)*8) :
    Option (Next codes base cur window) :=
  let r := reader base cur window
  let ix := sb+cur/USize.ofNat 8
  have il : ix.toNat=base.start+cur.toNat/8 := by
    have hl := base.hwin
    have hs0 := base.hstart
    rw [toNat_add, USize.toNat_div,ofNat_small (by decide),hs]
    rw [USize.toNat_div,ofNat_small (by decide),hs]; omega
  have hw : ix.toNat+4 < USize.size := by have := base.hwin; have := base.hstart; omega
  have endIx : (ix+USize.ofNat 4).toNat=ix.toNat+4 := by
    rw [toNat_add,ofNat_small (by decide)]
    rw [ofNat_small (by decide)]; omega
  if fits : ix+USize.ofNat 4 < eb then
    have hf : Fits r := by
      have := USize.lt_iff_toNat_lt.mp fits
      change base.start+cur.toNat/8+4<base.limit; omega
    have hb : ix.toNat+4<b.size := by
      have := USize.lt_iff_toNat_lt.mp fits; have := base.hwin; omega
    let word := gatherU b ix hb hw
    have wordEq : word=gather r hf := gatherU_eq r ix il hf hw
    let align := (cur%USize.ofNat 8).toUInt32
    have alignEq : align.toNat=r.pos%8 := by
      simp only [align,USize.toNat_toUInt32,USize.toNat_mod,ofNat_small (n:=8) (by decide)]
      change cur.toNat%8%4294967296=cur.toNat%8
      omega
    match stepWith shape r hf word wordEq align alignEq widen (resumeAt shape base cur window) with
    | none => none
    | some hit =>
      let next := cur + hit.bits.toUSize
      have nbit : next.toNat=cur.toNat+hit.bits.toNat := by
        have l := base.hwin; have bd := hit.bounded
        have room := hit.inWindow
        change cur.toNat + hit.bits.toNat ≤ (base.limit-base.start)*8 at room
        rw [toNat_add, UInt32.toNat_toUSize]
        rw [UInt32.toNat_toUSize]; omega
      have nextWin : next.toNat ≤ (base.limit-base.start)*8 := by
        rw [nbit]; exact hit.inWindow
      some ⟨hit.argb,next,nextWin,by
        obtain ⟨cert,col,tail⟩ := hit.correct
        exact ⟨cert,col,by rw [tail]; simp [reader,r,advance,nbit]⟩⟩
  else none

theorem nextIndex (p endPx : USize) (hp : p<endPx) :
    (p+USize.ofNat 1).toNat=p.toNat+1 := by
  have := USize.lt_iff_toNat_lt.mp hp
  have := endPx.toNat_lt_size
  rw [toNat_add,ofNat_small (by decide)]
  rw [ofNat_small (by decide)]; omega

@[inline] private def prepend {n cs : Nat} {codes : GroupCodes cs} {base : BitReader b}
    {cur px : USize} {hcur} (v : Vector UInt32 n) (pl : px.toNat<n)
    (hit : Next codes base cur hcur) (np : (px+USize.ofNat 1).toNat=px.toNat+1)
    (rest : {s : State b n // Related codes (reader base hit.next hit.inWindow)
       (put v px hit.argb pl) (px+USize.ofNat 1).toNat s}) :
    {s : State b n // Related codes (reader base cur hcur) v px.toNat s} :=
  ⟨rest.val, by
    obtain ⟨lo,eq⟩ := rest.property
    refine ⟨by omega,fun width sel cc zero chosen => ?_⟩
    obtain ⟨cert,color,tail⟩ := hit.correct
    have orig := consumed width sel codes chosen cc zero (reader base cur hcur) v px.toNat pl cert
    rw [tail,color] at orig
    exact orig.trans (by simpa only [np,put_eq] using eq width sel cc zero chosen)⟩

/-- A burst carries unboxed bit and pixel positions. A miss returns the exact reader
and buffer before that token, and the proof field establishes full decoder equality. -/
def span {n cs : Nat} {codes : GroupCodes cs} (shape : Shape codes) (base : BitReader b)
    (sb eb endPx cur px : USize)
    (hs : sb.toNat=base.start) (he : eb.toNat=base.limit) (hen : endPx.toNat=n)
    (capacity : b.size*8+32 < USize.size)
    (window : cur.toNat ≤ (base.limit-base.start)*8) (v : Vector UInt32 n) :
    {s : State b n // Related codes (reader base cur window) v px.toNat s} :=
  if hp : px < endPx then
    have pl : px.toNat<n := by have := USize.lt_iff_toNat_lt.mp hp; omega
    match one shape base sb eb cur hs he capacity window with
    | none => stop codes (reader base cur window) v px.toNat
    | some hit =>
      have np := nextIndex px endPx hp
      prepend v pl hit np (span shape base sb eb endPx hit.next (px+USize.ofNat 1)
        hs he hen capacity hit.inWindow (put v px hit.argb pl))
  else stop codes (reader base cur window) v px.toNat
termination_by n-px.toNat
decreasing_by omega

end LeanWebP.Fast.LiteralBurst
