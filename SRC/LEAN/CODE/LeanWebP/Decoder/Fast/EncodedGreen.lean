/- Invert the packed subtract-green restoration, for encoded-domain cache updates. -/
import CODE.LeanWebP.Decoder.Transforms
namespace LeanWebP.GreenFuseCopy
@[inline] def encoded (pixel : UInt32) : UInt32 :=
  let g : UInt32 := (pixel >>> 8) &&& 0xff
  let redBlue : UInt32 := ((pixel &&& (0x00ff00ff : UInt32)) ||| (0x01000100 : UInt32)) - ((g <<< 16) ||| g)
  (pixel &&& 0xff00ff00) ||| (redBlue &&& 0x00ff00ff)

private abbrev lane (x : UInt32) (i : Nat) := x.toBitVec.extractLsb' i 8
private abbrev pack (a r g b : BitVec 8) : BitVec 32 := a ++ r ++ g ++ b

private theorem packIndex (a r g b : BitVec 8) (i : Nat) :
    (pack a r g b).getLsbD i =
      (if i < 8 then b.getLsbD i else if i-8 < 8 then g.getLsbD (i-8)
       else if i-8-8 < 8 then r.getLsbD (i-8-8) else a.getLsbD (i-8-8-8)) := by
  unfold pack
  rw [BitVec.getLsbD_append (x := a ++ r ++ g) (y := b),
      BitVec.getLsbD_append (x := a ++ r) (y := g), BitVec.getLsbD_append (x := a) (y := r)]
local macro "prove_lanes" : tactic => `(tactic|
  (apply BitVec.eq_of_getLsbD_eq
   intro i hi
   rw [packIndex]
   have choices : i=0 ∨ i=1 ∨ i=2 ∨ i=3 ∨ i=4 ∨ i=5 ∨ i=6 ∨ i=7 ∨ i=8 ∨ i=9 ∨ i=10 ∨ i=11 ∨ i=12 ∨ i=13 ∨ i=14 ∨ i=15 ∨ i=16 ∨ i=17 ∨ i=18 ∨ i=19 ∨ i=20 ∨ i=21 ∨ i=22 ∨ i=23 ∨ i=24 ∨ i=25 ∨ i=26 ∨ i=27 ∨ i=28 ∨ i=29 ∨ i=30 ∨ i=31 := by omega
   rcases choices with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl
   all_goals subst i
   all_goals simp +decide [pack, lane, BitVec.getElem_append, BitVec.getLsbD_append, BitVec.getLsbD_extractLsb',
     BitVec.getLsbD_ushiftRight, BitVec.getLsbD_shiftLeft, BitVec.getLsbD_and, BitVec.getLsbD_or]))

private theorem lanesRB (x : UInt32) :
    (x &&& 0x00ff00ff).toBitVec = pack 0 (lane x 16) 0 (lane x 0) := by prove_lanes

private theorem lanesGuard (x : UInt32) :
    ((x &&& 0x00ff00ff) ||| 0x01000100).toBitVec = pack 1 (lane x 16) 1 (lane x 0) := by prove_lanes

private theorem lanesGreen (x : UInt32) :
    (let g := (x >>> 8) &&& 0xff; (g <<< 16 ||| g)).toBitVec =
      pack 0 (lane x 8) 0 (lane x 8) := by prove_lanes

private theorem lanesMerge (x y : UInt32) :
    ((x &&& 0xff00ff00) ||| (y &&& 0x00ff00ff)).toBitVec =
      pack (lane x 24) (lane y 16) (lane x 8) (lane y 0) := by prove_lanes

private theorem lanesAll (x : UInt32) :
    x.toBitVec = pack (lane x 24) (lane x 16) (lane x 8) (lane x 0) := by prove_lanes

private abbrev bytesValue (a r g b : Nat) := a*16777216 + r*65536 + g*256 + b

private theorem packNat (a r g b : BitVec 8) :
    (pack a r g b).toNat = bytesValue a.toNat r.toNat g.toNat b.toNat := by
  unfold pack
  rw [BitVec.toNat_append_eq_mul_add (a ++ r ++ g) b,
      BitVec.toNat_append_eq_mul_add (a ++ r) g, BitVec.toNat_append_eq_mul_add a r]
  simp [bytesValue,Nat.add_mul,Nat.mul_assoc]

local macro "lane_nats" : tactic => `(tactic|
  (simp only [packNat] at *
   simp [lane, Nat.shiftRight_eq_div_pow, bytesValue] at *))
private theorem mergeNat (x y : UInt32) :
    ((x &&& 0xff00ff00) ||| (y &&& 0x00ff00ff)).toNat =
      bytesValue (x.toNat/16777216%256) (y.toNat/65536%256) (x.toNat/256%256) (y.toNat%256) := by
  have e := congrArg BitVec.toNat (lanesMerge x y)
  lane_nats
  omega

private theorem rbNat (x : UInt32) : (x &&& 0x00ff00ff).toNat = (x.toNat/65536%256)*65536 + x.toNat%256 := by
  have e := congrArg BitVec.toNat (lanesRB x)
  lane_nats
  omega

private theorem guardNat (x : UInt32) :
    ((x &&& 0x00ff00ff) ||| 0x01000100).toNat = 16777472 + (x.toNat/65536%256)*65536 + x.toNat%256 := by
  have e := congrArg BitVec.toNat (lanesGuard x)
  lane_nats
  omega

private theorem greenNat (x : UInt32) :
    (let g := (x >>> 8) &&& 0xff; g <<< 16 ||| g).toNat = (x.toNat/256%256)*65537 := by
  have e := congrArg BitVec.toNat (lanesGreen x)
  lane_nats
  omega

private abbrev digit (v scale : Nat) := v/scale%256

private theorem originalDigits (x : UInt32) :
    x.toNat = bytesValue (digit x.toNat 16777216) (digit x.toNat 65536) (digit x.toNat 256) (x.toNat%256) := by
  have e := congrArg BitVec.toNat (lanesAll x)
  unfold digit
  lane_nats
  exact e

private theorem twoDigits (hi lo : Nat) (h : lo < 65536) :
    digit (hi*65536+lo) 65536 = hi%256 ∧ (hi*65536+lo)%256 = lo%256 := by
  constructor
  · unfold digit
    rw [Nat.add_comm, Nat.add_mul_div_right _ _ (by decide), Nat.div_eq_of_lt h, Nat.zero_add]
  · rw [show hi*65536 = (hi*256)*256 by simp [Nat.mul_assoc], Nat.mul_add_mod_self_right]

private theorem packedDigits (a r g b : Nat) (ha : a<256) (hr : r<256)
    (hg : g<256) (hb : b<256) :
    digit (bytesValue a r g b) 16777216 = a ∧ digit (bytesValue a r g b) 65536 = r ∧
      digit (bytesValue a r g b) 256 = g ∧ (bytesValue a r g b)%256 = b := by
  unfold digit bytesValue
  have H (hi lo d : Nat) (hd : 0<d) (hlt : lo<d) : (hi*d+lo)/d=hi := by
    rw [Nat.add_comm,Nat.add_mul_div_right _ _ hd,Nat.div_eq_of_lt hlt,Nat.zero_add]
  have A : a*16777216+r*65536+g*256+b = a*16777216+(r*65536+g*256+b) := by omega
  have R : a*16777216+r*65536+g*256+b = (a*256+r)*65536+(g*256+b) := by simp [Nat.add_mul,Nat.mul_assoc,Nat.add_assoc]
  have G : a*16777216+r*65536+g*256+b = ((a*256+r)*256+g)*256+b := by simp [Nat.add_mul,Nat.mul_assoc,Nat.add_assoc]
  refine ⟨?_,?_,?_,?_⟩
  · rw [A,H _ _ _ (by decide) (by omega),Nat.mod_eq_of_lt ha]
  · rw [R,H _ _ _ (by decide) (by omega),Nat.mul_add_mod_self_right,Nat.mod_eq_of_lt hr]
  · rw [G,H _ _ _ (by decide) hb,Nat.mul_add_mod_self_right,Nat.mod_eq_of_lt hg]
  · rw [G,Nat.mul_add_mod_self_right,Nat.mod_eq_of_lt hb]

private theorem plusParts (r g b : Nat) (hr : r<256) (hg : g<256) (hb : b<256) :
    let v := (r*65536+b+g*65537)%4294967296
    digit v 65536 = (r+g)%256 ∧ v%256=(b+g)%256 := by
  dsimp only
  rw [Nat.mod_eq_of_lt (by omega),show r*65536+b+g*65537=(r+g)*65536+(b+g) by omega]
  exact twoDigits _ _ (by omega)

private theorem minusParts (r g b : Nat) (hr : r<256) (hg : g<256) (hb : b<256) :
    let v := (4294967296-g*65537+(16777472+r*65536+b))%4294967296
    digit v 65536=(r+256-g)%256 ∧ v%256=(b+256-g)%256 := by
  dsimp only
  have E : 4294967296-g*65537+(16777472+r*65536+b) =
      ((r+256-g)*65536+(b+256-g))+4294967296 := by omega
  rw [E,Nat.add_mod_right,Nat.mod_eq_of_lt (by omega)]
  exact twoDigits _ _ (by omega)

/-- Recover each encoded red/blue byte modulo 256, leaving alpha and green intact. -/
theorem encoded_restore (x : UInt32) : encoded (Transforms.addGreenToBlueAndRed x) = x := by
  let a := digit x.toNat 16777216
  let r := digit x.toNat 65536
  let g := digit x.toNat 256
  let b := x.toNat%256
  have ha : a<256 := Nat.mod_lt _ (by decide)
  have hr : r<256 := Nat.mod_lt _ (by decide)
  have hg : g<256 := Nat.mod_lt _ (by decide)
  have hb : b<256 := Nat.mod_lt _ (by decide)
  let y := Transforms.addGreenToBlueAndRed x
  have fwd : y.toNat = bytesValue a ((r+g)%256) g ((b+g)%256) := by
    simp only [y,Transforms.addGreenToBlueAndRed,mergeNat,UInt32.toNat_add,rbNat,greenNat]
    obtain ⟨hi,lo⟩ := plusParts r g b hr hg hb
    unfold digit at hi
    rw [hi,lo]
  obtain ⟨ya,yr,yg,yb⟩ := packedDigits a ((r+g)%256) g ((b+g)%256) ha
    (Nat.mod_lt _ (by decide)) hg (Nat.mod_lt _ (by decide))
  rw [←fwd] at ya yr yg yb
  obtain ⟨mr,mb⟩ := minusParts ((r+g)%256) g ((b+g)%256)
    (Nat.mod_lt _ (by decide)) hg (Nat.mod_lt _ (by decide))
  have cancel (u : Nat) (hu : u<256) : ((u+g)%256+256-g)%256=u := by omega
  apply UInt32.toNat_inj.mp
  change (encoded y).toNat = x.toNat
  simp only [encoded,mergeNat,UInt32.toNat_sub,guardNat,greenNat]
  change bytesValue (digit y.toNat 16777216) _ (digit y.toNat 256) _ = _
  simp only [digit] at ya yr yg yb mr mb
  unfold digit
  rw [ya,yr,yg,yb,mr,mb,cancel r hr,cancel b hb]
  exact (originalDigits x).symm

end LeanWebP.GreenFuseCopy
