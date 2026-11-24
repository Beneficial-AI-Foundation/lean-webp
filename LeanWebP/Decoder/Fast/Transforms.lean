import LeanWebP.Decoder.Fast.CrossColor
import LeanWebP.Decoder.Fast.PaletteIndex

/-! The predictor and cross-color loops take a tile coordinate function so that
the reference divisor and the executable shift can be compared on the same loop.
The cross-color loop also specializes its per-pixel arithmetic. -/
namespace LeanWebP.Fast.Transforms

open LeanWebP.Transforms

@[specialize] private def predictorLoop {n : Nat} (width tilesPerRow : Nat)
    (tileCoord : Nat → Nat) (hw : 0 < width)
    (modes : Array UInt32) (pixels : Vector UInt32 n) (pos x row : Nat)
    (hx : x ≤ pos) (hrow : row = 0 ∨ width + x ≤ pos) :
    Except ClosedError (Vector UInt32 n) :=
  if hn : pos < n then
    let predicted : Except ClosedError UInt32 :=
      if hr : row = 0 then
        if hc : x = 0 then .ok 0xff000000                    -- opaque black
        else .ok (pixels[pos - 1]'(by omega))                -- predictor 1: left
      else if hc : x = 0 then
        .ok (pixels[pos - width]'(by omega))                 -- predictor 2: above
      else
        match modes[(tileCoord row) * tilesPerRow + (tileCoord x)]? with
        | none =>
            .error (ClosedError.invalidReference
              "predictor tile index outside the sub-resolution image")
        | some tile =>
            .ok (predict ((tile >>> 8) &&& 0xf).toNat
                   (pixels[pos - 1]'(by omega))
                   (pixels[pos - width]'(by omega))
                   (pixels[pos - width - 1]'(by omega))
                   (pixels[pos - width + 1]'(by omega)))
    match predicted with
    | .error e => .error e
    | .ok pred =>
        let updated := pixels.set pos (addPixels (pixels[pos]'hn) pred) hn
        if hnext : x + 1 < width then
          predictorLoop width tilesPerRow tileCoord hw modes updated (pos + 1) (x + 1) row
            (by omega) (by omega)
        else
          predictorLoop width tilesPerRow tileCoord hw modes updated (pos + 1) 0 (row + 1)
            (by omega) (by omega)
  else
    .ok pixels
termination_by n - pos
decreasing_by all_goals omega

/-- Undo the cross-colour transform. Unlike the predictor this is per-pixel
independent, but the tile lookup still needs the row and column. -/
@[specialize] private def crossColorLoop {n : Nat} (width tilesPerRow : Nat)
    (tileCoord : Nat → Nat) (restoreColor : UInt32 → UInt32 → UInt32) (hw : 0 < width)
    (codes : Array UInt32) (pixels : Vector UInt32 n) (pos x row : Nat) :
    Except ClosedError (Vector UInt32 n) :=
  if hn : pos < n then
    match codes[(tileCoord row) * tilesPerRow + (tileCoord x)]? with
    | none =>
        .error (ClosedError.invalidReference
          "colour transform tile index outside the sub-resolution image")
    | some code =>
        let updated := pixels.set pos (restoreColor code (pixels[pos]'hn)) hn
        if x + 1 < width then
          crossColorLoop width tilesPerRow tileCoord restoreColor hw codes updated (pos + 1) (x + 1) row
        else
          crossColorLoop width tilesPerRow tileCoord restoreColor hw codes updated (pos + 1) 0 (row + 1)
  else
    .ok pixels
termination_by n - pos
decreasing_by all_goals omega

@[specialize] private def applyWithColor (restoreColor : UInt32 → UInt32 → UInt32)
    (coord : Nat → Nat → Nat) {height : Nat}
    (t : Transform) (st : Stage height) : Except ClosedError (Stage height) :=
  if hw : 0 < st.width then
    match t with
    | .predictor bits tilesPerRow modes => do
        let px ← predictorLoop st.width tilesPerRow (coord bits) hw modes st.pixels 0 0 0
          (by omega) (.inl rfl)
        return { st with pixels := px }
    | .crossColor bits tilesPerRow codes => do
        let px ← crossColorLoop st.width tilesPerRow (coord bits) restoreColor hw codes st.pixels 0 0 0
        return { st with pixels := px }
    | .colorIndexing bits paletteBits outWidth palette => PaletteIndex.expand bits paletteBits outWidth palette st
    | _ => LeanWebP.Transforms.apply t st
  else LeanWebP.Transforms.apply t st

@[specialize] def applyWith (coord : Nat → Nat → Nat) {height : Nat}
    (t : Transform) (st : Stage height) : Except ClosedError (Stage height) :=
  applyWithColor Fast.CrossColor.inverse coord t st

theorem applyWith_div_eq_ref {h} (t : Transform) (st : Stage h) :
    applyWith (fun bits m => m / 2 ^ bits) t st = LeanWebP.Transforms.apply t st := by
  have color_eq : Fast.CrossColor.inverse = transformColorInverse := by
    funext code argb
    exact Fast.CrossColor.inverse_eq_ref code argb
  unfold applyWith
  rw [color_eq]
  by_cases hw : 0 < st.width
  · cases t <;> simp only [applyWithColor, PaletteIndex.expand_eq_ref, LeanWebP.Transforms.apply, hw, ↓reduceDIte] <;> rfl'
  · simp only [applyWithColor, LeanWebP.Transforms.apply, hw, ↓reduceDIte]

def apply {h} (t : Transform) (st : Stage h) : Except ClosedError (Stage h) :=
  applyWith (fun bits m => m >>> bits) t st

theorem apply_eq_ref {h} (t : Transform) (st : Stage h) :
    apply t st = LeanWebP.Transforms.apply t st := by
  simpa only [apply, Nat.shiftRight_eq_div_pow] using applyWith_div_eq_ref t st

def applyAll {h} (ts : List Transform) (st : Stage h) : Except ClosedError (Stage h) :=
  ts.foldlM (fun s t => apply t s) st

theorem applyAll_eq_ref {h} (ts : List Transform) (st : Stage h) :
    applyAll ts st = LeanWebP.Transforms.applyAll ts st := by
  simp only [applyAll, LeanWebP.Transforms.applyAll, apply_eq_ref]

end LeanWebP.Fast.Transforms
