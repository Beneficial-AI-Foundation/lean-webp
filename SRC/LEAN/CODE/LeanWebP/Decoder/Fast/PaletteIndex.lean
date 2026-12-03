import CODE.LeanWebP.Decoder.Fast.PixelMap
import CODE.LeanWebP.Decoder.Transforms

namespace LeanWebP.Fast.PaletteIndex
open LeanWebP.Transforms

private def indexModel (bits green shift : Nat) : Fin (2 ^ bits) :=
  ⟨green / 2 ^ shift % 2 ^ bits, Nat.mod_lt _ (Nat.two_pow_pos bits)⟩

/-- The proof ties the runtime mask to the length of the palette vector. -/
def extractIndex (bits mask : Nat) (hmask : mask = 2 ^ bits - 1)
    (green shift : Nat) : Fin (2 ^ bits) :=
  ⟨(green >>> shift) &&& mask, by
    rw [hmask, Nat.and_two_pow_sub_one_eq_mod]
    exact Nat.mod_lt _ (Nat.two_pow_pos _)⟩

theorem extractIndex_eq (bits mask : Nat) (hmask : mask = 2 ^ bits - 1) :
    extractIndex bits mask hmask = fun green shift =>
      ⟨green / 2 ^ shift % 2 ^ bits, Nat.mod_lt _ (Nat.two_pow_pos bits)⟩ := by
  funext green shift
  apply Fin.ext
  simp [extractIndex, hmask, Nat.and_two_pow_sub_one_eq_mod, Nat.shiftRight_eq_div_pow]

theorem paletteValue_eq {bits mask : Nat} (hmask : mask = 2 ^ bits - 1)
    (palette : Vector UInt32 (2 ^ bits)) (green shift : Nat) :
    palette[(extractIndex bits mask hmask green shift).val] =
      palette[green / 2 ^ shift % 2 ^ bits]'(Nat.mod_lt _ (Nat.two_pow_pos bits)) := by
  exact congrArg (fun i : Fin (2 ^ bits) => palette[i.val])
    (congrFun (congrFun (extractIndex_eq bits mask hmask) green) shift)

private theorem index_eq (bits mask : Nat) (hm : mask = 2 ^ bits - 1) :
    extractIndex bits mask hm = indexModel bits := extractIndex_eq bits mask hm

@[specialize] private def colorIndexLoop {height : Nat} (outWidth srcWidth bitsPerPixel paletteBits : Nat)
    (unpack : Nat → Nat → Fin (2 ^ paletteBits)) (palette : Vector UInt32 (2 ^ paletteBits))
    (src : Vector UInt32 (srcWidth * height)) (dst : Vector UInt32 (outWidth * height))
    (pos x row : Nat) : Except ClosedError (Vector UInt32 (outWidth * height)) :=
  if hn : pos < outWidth * height then
    let perSource := if bitsPerPixel == 0 then 1 else 8 / bitsPerPixel
    let srcIndex := row * srcWidth + x / perSource
    match src[srcIndex]? with
    | none =>
        .error (ClosedError.invalidReference
          "palette index reads past the end of the indexed image")
    | some packed =>
        let green := ((packed >>> 8) &&& 0xff).toNat
        let index := unpack green (bitsPerPixel * (x % perSource))
        let colour := palette[index.val]
        let updated := dst.set pos colour hn
        if x + 1 < outWidth then
          colorIndexLoop outWidth srcWidth bitsPerPixel paletteBits unpack palette src
            updated (pos + 1) (x + 1) row
        else
          colorIndexLoop outWidth srcWidth bitsPerPixel paletteBits unpack palette src
            updated (pos + 1) 0 (row + 1)
  else
    .ok dst
termination_by outWidth * height - pos
decreasing_by all_goals omega

private def expandGeneral {height} (bits paletteBits outWidth : Nat)
    (palette : Vector UInt32 (2 ^ paletteBits)) (st : Stage height) : Except ClosedError (Stage height) :=
  if 0 < st.width then
    if hsrc : subSampleSize outWidth bits = st.width then
      let bitsPerPixel := 8 / 2 ^ bits
      let dst : Vector UInt32 (outWidth * height) :=
        Vector.replicate (outWidth * height) 0
      let src : Vector UInt32 (st.width * height) := st.pixels
      match colorIndexLoop outWidth st.width bitsPerPixel paletteBits
              (extractIndex paletteBits (palette.toArray.size - 1) (by simp)) palette src dst 0 0 0 with
      | .error e => .error e
      | .ok px => .ok { width := outWidth, pixels := px }
    else
      .error (ClosedError.invalidReference
        "indexed image width does not match the declared palette sampling")
  else .error (ClosedError.invalidReference "image width is zero")

private theorem expandGeneral_eq_ref {height} (bits paletteBits outWidth : Nat)
    (palette : Vector UInt32 (2 ^ paletteBits)) (st : Stage height) :
    expandGeneral bits paletteBits outWidth palette st =
      LeanWebP.Transforms.apply (.colorIndexing bits paletteBits outWidth palette) st := by
  by_cases hw : 0 < st.width <;> simp only [expandGeneral, index_eq, LeanWebP.Transforms.apply, hw, ↓reduceIte, ↓reduceDIte] <;> rfl'

private theorem byteSlot (a : UInt8) : a.toUSize.toNat = a.toNat := by
  exact UInt8.toNat_toUSize a

@[inline] private def directColor (palette : Vector UInt32 (2^8)) (p : UInt32) : UInt32 :=
  let g := (p >>> 8).toUInt8
  palette.uget g.toUSize (by rw [byteSlot]; exact g.toNat_lt)

private theorem directColor_eq (palette : Vector UInt32 (2^8)) (p : UInt32) :
    directColor palette p = palette[(indexModel 8 ((p >>> 8) &&& 255).toNat 0).val] := by
  unfold directColor
  change palette[((p >>> 8).toUInt8.toUSize).toNat]'(by rw [byteSlot]; exact UInt8.toNat_lt _) = _
  congr 1
  simp only [indexModel, byteSlot, UInt32.toNat_and, UInt32.toNat_toUInt8, UInt32.reduceToNat,
    Nat.pow_zero, Nat.div_one]
  change _ % 256 = (_ &&& (2^8-1)) % 256
  rw [Nat.and_two_pow_sub_one_eq_mod]
  simp

theorem mappedLoop {w h : Nat} (hw : 0 < w) (pal : Vector UInt32 (2^8))
    (src dst : Vector UInt32 (w*h)) (pos x row : Nat) (hx : x < w) (hp : row*w+x=pos)
    (written : ∀ i (hi : i < w*h), i < pos → dst[i] = directColor pal src[i]) :
    colorIndexLoop w w 8 8 (indexModel 8) pal src dst pos x row = .ok (src.map (directColor pal)) := by
  rw [colorIndexLoop]
  split
  next hn =>
    have hget : src[pos]? = some src[pos] := getElem?_pos src pos hn
    simp only [show (if (8 : Nat) == 0 then 1 else 8 / 8) = 1 by decide,
      Nat.div_one, hp, hget,Nat.mod_one,Nat.mul_zero, ← directColor_eq]
    have pre : ∀ i (hi : i < w*h), i < pos+1 →
        (dst.set pos (directColor pal src[pos]) hn)[i] = directColor pal src[i] := by
      intro i hi hp'
      by_cases eq : pos = i
      · subst i; simp
      · rw [Vector.getElem_set_ne hn hi eq]; exact written i hi (by omega)
    split
    · apply mappedLoop hw _ _ _ _ _ _ (by omega) (by omega) pre
    · apply mappedLoop hw _ _ _ _ _ _ hw (by rw [Nat.add_mul]; simp; omega) pre
  next hn =>
    congr 1
    apply Vector.ext
    intro i hi
    simpa using written i hi (by omega)
termination_by w*h-pos
decreasing_by all_goals omega

/-- A full-byte palette index occupies exactly one source pixel. -/
def expand {height} (bits paletteBits outWidth : Nat)
    (palette : Vector UInt32 (2^paletteBits)) (st : Stage height) : Except ClosedError (Stage height) :=
  if fast : bits=0 ∧ paletteBits=8 ∧ 0<st.width ∧ outWidth=st.width then
    let pal := palette.cast (by rw [fast.2.1])
    .ok { st with pixels := PixelMap.map (directColor pal) st.pixels }
  else expandGeneral bits paletteBits outWidth palette st

theorem expand_eq_ref {height} (bits paletteBits outWidth : Nat)
    (palette : Vector UInt32 (2^paletteBits)) (st : Stage height) :
    expand bits paletteBits outWidth palette st =
      LeanWebP.Transforms.apply (.colorIndexing bits paletteBits outWidth palette) st := by
  rw [← expandGeneral_eq_ref]
  unfold expand
  split
  next hf =>
    rcases hf with ⟨rfl,rfl,hw,rfl⟩
    simp only [expandGeneral,hw,↓reduceIte, subSampleSize, Nat.pow_zero, Nat.add_sub_cancel,
      Nat.div_one,↓reduceDIte, index_eq]
    rw [mappedLoop hw _ _ _ _ _ _ hw (by simp) (by simp), PixelMap.map_eq]
    rfl
  next => rfl

end LeanWebP.Fast.PaletteIndex
