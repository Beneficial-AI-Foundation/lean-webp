import LeanWebP.Decoder.Transforms

/-! Unpack each green channel with a palette-size mask shared by the whole image. -/
namespace LeanWebP.Fast.PaletteIndex
open LeanWebP.Transforms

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

def expand {height} (bits paletteBits outWidth : Nat)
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

theorem expand_eq_ref {height} (bits paletteBits outWidth : Nat)
    (palette : Vector UInt32 (2 ^ paletteBits)) (st : Stage height) :
    expand bits paletteBits outWidth palette st =
      LeanWebP.Transforms.apply (.colorIndexing bits paletteBits outWidth palette) st := by
  by_cases hw : 0 < st.width <;>
    simp only [expand, extractIndex_eq, LeanWebP.Transforms.apply, hw, ↓reduceIte, ↓reduceDIte] <;> rfl'

end LeanWebP.Fast.PaletteIndex
