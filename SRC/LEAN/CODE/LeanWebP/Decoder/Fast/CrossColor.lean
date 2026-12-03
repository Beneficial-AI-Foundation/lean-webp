import CODE.LeanWebP.Decoder.Transforms

namespace LeanWebP.Fast.CrossColor
open LeanWebP.Transforms

private abbrev wordModulus : Int := 4294967296

private def encodeWord (x : Int) : UInt32 := UInt32.ofNat (x % wordModulus).toNat

private theorem encodeWord_toNat (x : Int) : ((encodeWord x).toNat : Int) = x % wordModulus := by
  change (((x % 4294967296).toNat % 4294967296 : Nat) : Int) = x % 4294967296
  omega

private theorem mul_toInt (a b : UInt32) :
    (((a * b).toNat : Nat) : Int) = ((a.toNat : Int) * b.toNat) % wordModulus := by
  simp [UInt32.toNat_mul, wordModulus]

private theorem encodeWord_mul (a b : Int) : encodeWord a * encodeWord b = encodeWord (a * b) := by
  apply UInt32.toNat_inj.mp
  apply Int.ofNat_inj.mp
  rw [mul_toInt, encodeWord_toNat, encodeWord_toNat, encodeWord_toNat, ← Int.mul_emod]

private def lowByte (w : UInt32) : UInt32 := w.toUInt8.toUInt32

private theorem lowByte_toNat (x : UInt32) : (lowByte x).toNat = x.toNat % 256 := by
  simp [lowByte]

private theorem lowByte_eq_mask (x : UInt32) : lowByte x = x &&& 0xff := by
  apply UInt32.toNat_inj.mp
  rw [lowByte_toNat, UInt32.toNat_and]
  exact (Nat.and_two_pow_sub_one_eq_mod _ 8).symm

private def signExtensionModel (x : UInt32) : UInt32 :=
  let v := lowByte x
  if v >= 128 then v - 256 else v

private theorem signExtensionModel_eq (x : UInt32) : signExtensionModel x = encodeWord (asInt8 x) := by
  simp only [signExtensionModel, asInt8, ← lowByte_eq_mask]
  have h := UInt32.toNat_lt (lowByte x)
  by_cases e : lowByte x >= 128
  · have he : (lowByte x).toNat >= 128 := e
    simp only [e, he, ↓reduceIte]
    apply UInt32.toNat_inj.mp
    apply Int.ofNat_inj.mp
    rw [encodeWord_toNat, UInt32.toNat_sub]
    simp only [Nat.reducePow, UInt32.reduceToNat, wordModulus] at *
    omega
  · have he : ¬(lowByte x).toNat >= 128 := e
    simp only [e, he, ↓reduceIte]
    apply UInt32.toNat_inj.mp
    apply Int.ofNat_inj.mp
    rw [encodeWord_toNat]
    simp only [Nat.reducePow, wordModulus] at *
    omega

/-- Sign-extend the low byte to its 32-bit two's-complement representation. -/
def signExtendByte (x : UInt32) : UInt32 := x.toUInt8.toInt8.toInt32.toUInt32

private theorem signExtendByte_eq_model (x : UInt32) : signExtendByte x = signExtensionModel x := by
  unfold signExtendByte signExtensionModel lowByte
  suffices ∀ b : Fin 256, (UInt8.ofNat b.val).toInt8.toInt32.toUInt32 =
      (if (UInt8.ofNat b.val).toUInt32 ≥ 128 then (UInt8.ofNat b.val).toUInt32 - 256
       else (UInt8.ofNat b.val).toUInt32) by
    simpa only [UInt8.ofNat_toNat] using this ⟨x.toUInt8.toNat, x.toUInt8.toNat_lt⟩
  decide +kernel

theorem signExtendByte_toNat (x : UInt32) :
    ((signExtendByte x).toNat : Int) = asInt8 x % 4294967296 := by
  rw [signExtendByte_eq_model, signExtensionModel_eq, encodeWord_toNat]

/-- Only the low byte of the shifted product contributes to the channel.
A logical shift of the two's-complement word has the same low byte as floor division by 32. -/
def channelDelta (coefficient channel : UInt32) : UInt32 :=
  (signExtendByte coefficient * signExtendByte channel) >>> 5

theorem channelDelta_mod_byte (pred colour : UInt32) :
    ((channelDelta pred colour).toNat : Int) % 256 =
      (colorTransformDelta (asInt8 pred) (asInt8 colour)) % 256 := by
  simp only [channelDelta, signExtendByte_eq_model, signExtensionModel_eq, encodeWord_mul,
    UInt32.toNat_shiftRight, UInt32.reduceToNat, Nat.reduceMod, Nat.shiftRight_eq_div_pow,
    Nat.reducePow, colorTransformDelta]
  have h := encodeWord_toNat (asInt8 pred * asInt8 colour)
  unfold wordModulus at h
  omega

private theorem lowByte_add (a b : UInt32) : ((lowByte (a + b)).toNat : Int) =
    ((a.toNat : Int) + b.toNat) % 256 := by
  rw [lowByte_toNat, UInt32.toNat_add]
  simp only [Nat.reducePow]
  omega

private theorem eq_of_lowByte_toNat {w : UInt32} {v : Int} (hw : (w.toNat : Int) = v % 256) :
    w = UInt32.ofNat (v % 256).toNat := by
  apply UInt32.toNat_inj.mp
  change w.toNat = (v % 256).toNat % 4294967296
  omega

private def restoredRed (code argb : UInt32) : UInt32 :=
  lowByte ((argb >>> 16) + channelDelta code (argb >>> 8))

private def referenceRedSum (code argb : UInt32) : Int :=
  (((argb >>> 16) &&& 0xff).toNat : Int) +
    colorTransformDelta (asInt8 code) (asInt8 (argb >>> 8))

private theorem restoredRed_eq (code argb : UInt32) :
    restoredRed code argb = UInt32.ofNat ((referenceRedSum code argb) % 256).toNat := by
  apply eq_of_lowByte_toNat
  rw [restoredRed, lowByte_add, referenceRedSum, ← lowByte_eq_mask, lowByte_toNat]
  have h := channelDelta_mod_byte code (argb >>> 8)
  omega

/-- Restore red first so the red-to-blue correction uses its wrapped, signed byte. -/
def inverse (code argb : UInt32) : UInt32 :=
  let red := restoredRed code argb
  let blue := lowByte (argb + channelDelta (code >>> 8) (argb >>> 8) + channelDelta (code >>> 16) red)
  (argb &&& (0xff00ff00 : UInt32)) ||| (red <<< (16 : UInt32)) ||| blue

theorem inverse_eq_ref (code argb : UInt32) :
    inverse code argb = transformColorInverse code argb := by
  let r := UInt32.ofNat ((referenceRedSum code argb) % 256).toNat
  have hred : restoredRed code argb = r := restoredRed_eq code argb
  have hblue : lowByte (argb + channelDelta (code >>> 8) (argb >>> 8) + channelDelta (code >>> 16) r) =
      UInt32.ofNat (((argb &&& 0xff).toNat
        + colorTransformDelta (asInt8 (code >>> 8)) (asInt8 (argb >>> 8))
        + colorTransformDelta (asInt8 (code >>> 16)) (asInt8 r)) % 256).toNat := by
    apply eq_of_lowByte_toNat
    rw [lowByte_add, UInt32.toNat_add, ← lowByte_eq_mask, lowByte_toNat]
    have h₁ := channelDelta_mod_byte (code >>> 8) (argb >>> 8)
    have h₂ := channelDelta_mod_byte (code >>> 16) r
    simp only [Nat.reducePow]
    omega
  dsimp only [inverse]
  rw [hred, hblue]
  rfl

end LeanWebP.Fast.CrossColor
