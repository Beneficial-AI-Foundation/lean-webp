import CODE.LeanWebP.Decoder.Fast.CrossColor
import CODE.LeanWebP.Decoder.Fast.PaletteIndex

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

/-- Write one interior pixel. At the right edge, above-right is the first
reconstructed pixel of the current row, exactly as in the scalar loop. -/
@[inline] private def putInterior {n : Nat} (width : Nat)
    (pred : UInt32 → UInt32 → UInt32 → UInt32 → UInt32)
    (v : Vector UInt32 n) (p : Nat) (hw : 0 < width) (hp : width < p) (hn : p < n) :=
  v.set p (addPixels v[p] (pred v[p-1] v[p-width] v[p-width-1] v[p-width+1])) hn

/-- Reconstruct a span in raster order in the original vector. -/
@[specialize] private def sweep {n : Nat} (width : Nat)
    (pred : UInt32 → UInt32 → UInt32 → UInt32 → UInt32) (v : Vector UInt32 n)
    (p : Nat) (hw : 0 < width) (hp : width < p) :
    (count : Nat) → p + count ≤ n → Vector UInt32 n
  | 0, _ => v
  | k+1, he =>
    sweep width pred (putInterior width pred v p hw hp (by omega)) (p+1) hw
      (by omega) k (by omega)

/-- A reduced neighborhood used only for the four fixed predictors. -/
private inductive Neighbor | black | left | top | corner

private def Neighbor.distance (k : Neighbor) (w : Nat) : Nat :=
  match k with | .top => w | .corner => w+1 | _ => 0

private def Neighbor.pred (k : Neighbor) (l t tl _tr : UInt32) :=
  match k with | .black => 0xff000000 | .left => l | .top => t | .corner => tl

/-- Inline the two independent byte-pair additions in the span worker. -/
@[inline] private def addChannels (a b : UInt32) : UInt32 :=
  (((a &&& 0xff00ff00) + (b &&& 0xff00ff00)) &&& 0xff00ff00) |||
  (((a &&& 0x00ff00ff) + (b &&& 0x00ff00ff)) &&& 0x00ff00ff)

@[inline] private def Neighbor.mix (k : Neighbor) (restore : UInt32 → UInt32)
    (residual left above : UInt32) :=
  match k with
  | .black => addChannels (restore residual) 0xff000000
  | .left => addChannels (restore residual) left
  | .top | .corner => addChannels (restore residual) above

@[inline] private def spanPut {n} (v : Vector UInt32 n) (i : USize)
    (px : UInt32) (hi : i.toNat < n) : Vector UInt32 n :=
  ⟨v.toArray.uset i px (by simpa using hi), by simp⟩

private theorem spanInc (i stop : USize) (h : i < stop) :
    (i+1).toNat = i.toNat+1 := by
  have := USize.lt_iff_toNat_lt.mp h
  have := stop.toNat_lt_size
  rw [USize.toNat_add, USize.toNat_one, Nat.mod_eq_of_lt (by change i.toNat+1 < USize.size; omega)]

/-- The compiler specializes mix for each neighbor and residual function. The
left predictor consumes the carried value. Only above/above-left consume lag. -/
@[specialize] private def wordSweep {n} (mix : UInt32 → UInt32 → UInt32 → UInt32)
    (v : Vector UInt32 n) (p lag stop : USize) (left : UInt32)
    (hd : lag ≤ p) (hn : stop.toNat ≤ n) : Vector UInt32 n :=
  if h : p < stop then
    have hlt := USize.lt_iff_toNat_lt.mp h
    have hb := USize.le_iff_toNat_le.mp hd
    have hs := USize.toNat_sub_of_le p lag hd
    have hi := spanInc p stop h
    let px := mix (v.uget p (by omega)) left (v.uget (p-lag) (by omega))
    wordSweep mix (spanPut v p px (by omega)) (p+1) lag stop px
      (USize.le_iff_toNat_le.mpr (by omega)) hn
  else v
termination_by stop.toNat-p.toNat
decreasing_by omega

@[specialize] private def natSweep {n} (mix : UInt32 → UInt32 → UInt32 → UInt32)
    (v : Vector UInt32 n) (p lag : Nat) (left : UInt32) :
    (len : Nat) → p+len ≤ n → Vector UInt32 n
  | 0, _ => v
  | k+1, hn =>
    let px := mix v[p] left v[p-lag]
    natSweep mix (v.set p px) (p+1) lag px k (by omega)

private theorem spanGet {n} (v : Vector UInt32 n) (p : USize) (hp : p.toNat < n) :
    v.uget p hp = v[p.toNat] := rfl

private theorem wordSweep_eq {n} (mix : UInt32 → UInt32 → UInt32 → UInt32)
    (v : Vector UInt32 n) (p lag stop : USize) (left : UInt32)
    (hd : lag ≤ p) (hn : stop.toNat ≤ n) (k : Nat) (hk : stop.toNat = p.toNat+k) :
    wordSweep mix v p lag stop left hd hn =
      natSweep mix v p.toNat lag.toNat left k (by omega) := by
  cases k with
  | zero =>
    have h : ¬p < stop := by intro h; have := USize.lt_iff_toNat_lt.mp h; omega
    rw [wordSweep, dite_eq_right h, natSweep]
  | succ k =>
    have h := USize.lt_iff_toNat_lt.mpr (show p.toNat < stop.toNat by omega)
    have hi := spanInc p stop h
    rw [wordSweep, dite_eq_left h, natSweep, wordSweep_eq _ _ _ _ _ _ _ hn k (by omega)]
    simp only [spanGet, USize.toNat_sub_of_le _ _ hd, hi]
    rfl
termination_by k

@[inline] private def enterSweep {n} (mix : UInt32 → UInt32 → UInt32 → UInt32)
    (v : Vector UInt32 n) (p lag len : Nat) (left : UInt32) (hd : lag ≤ p)
    (hn : p+len ≤ n) : Vector UInt32 n :=
  if hs : p+len < USize.size then
    have hp := USize.toNat_ofNat_of_lt' (show p < USize.size by omega)
    have hb := USize.toNat_ofNat_of_lt' (show lag < USize.size by omega)
    have he := USize.toNat_ofNat_of_lt' hs
    wordSweep mix v (.ofNat p) (.ofNat lag) (.ofNat (p+len)) left
      (USize.le_iff_toNat_le.mpr (by omega)) (by omega)
  else natSweep mix v p lag left len hn

private theorem enterSweep_eq {n} (mix : UInt32 → UInt32 → UInt32 → UInt32)
    (v : Vector UInt32 n) (p lag len : Nat) (left : UInt32) (hd : lag ≤ p) (hn : p+len ≤ n) :
    enterSweep mix v p lag len left hd hn = natSweep mix v p lag left len hn := by
  unfold enterSweep
  split
  next hs =>
    have hp := USize.toNat_ofNat_of_lt' (show p < USize.size by omega)
    have hb := USize.toNat_ofNat_of_lt' (show lag < USize.size by omega)
    have he := USize.toNat_ofNat_of_lt' hs
    rw [wordSweep_eq _ _ _ _ _ _ _ _ len (by omega)]
    simp only [hp, hb]
  next => rfl

@[inline] private def fixedSpan {n} (k : Neighbor) (restore : UInt32 → UInt32)
    (w : Nat) (v : Vector UInt32 n) (p len : Nat) (hw : 0 < w) (hp : w < p) (hn : p+len ≤ n) :=
  enterSweep (k.mix restore) v p (k.distance w) len v[p-1] (by cases k <;> simp [Neighbor.distance] <;> omega) hn

/-- Shared specification of the ordinary and the color-restoring interior sweep. -/
private def restoredSweep {n} (restore : UInt32 → UInt32) (w : Nat)
    (pred : UInt32 → UInt32 → UInt32 → UInt32 → UInt32) (v : Vector UInt32 n)
    (p : Nat) (hw : 0 < w) (hp : w < p) : (len : Nat) → p+len ≤ n → Vector UInt32 n
  | 0, _ => v
  | k+1, hn =>
    let px := addPixels (restore v[p]) (pred v[p-1] v[p-w] v[p-w-1] v[p-w+1])
    restoredSweep restore w pred (v.set p px) (p+1) hw (by omega) k (by omega)

private theorem fixedSpan_eq {n} (k : Neighbor) (restore : UInt32 → UInt32)
    (w : Nat) (v : Vector UInt32 n) (p len : Nat) (hw : 0 < w) (hp : w < p) (hn : p+len ≤ n) :
    fixedSpan k restore w v p len hw hp hn =
      restoredSweep restore w k.pred v p hw hp len hn := by
  unfold fixedSpan
  rw [enterSweep_eq]
  induction len generalizing v p with
  | zero => rfl
  | succ len ih =>
    simp only [natSweep, restoredSweep]
    have hx : k.mix restore v[p] v[p-1] v[p-k.distance w] =
        addPixels (restore v[p]) (k.pred v[p-1] v[p-w] v[p-w-1] v[p-w+1]) := by
      cases k <;> simp only [Neighbor.mix, Neighbor.pred, Neighbor.distance, Nat.sub_add_eq] <;> rfl
    rw [hx]
    have step := ih (v.set p (addPixels (restore v[p]) (k.pred v[p-1] v[p-w] v[p-w-1] v[p-w+1])))
      (p+1) (by omega) (by omega)
    simpa only [Nat.add_one_sub_one, Vector.getElem_set_self] using step

private theorem restored_id {n} (w : Nat) (pred : UInt32 → UInt32 → UInt32 → UInt32 → UInt32)
    (v : Vector UInt32 n) (p len : Nat) (hw : 0 < w) (hp : w < p) (hn : p+len ≤ n) :
    restoredSweep id w pred v p hw hp len hn = sweep w pred v p hw hp len hn := by
  induction len generalizing v p with
  | zero => rfl
  | succ len ih => simp only [restoredSweep, sweep]; apply ih

/-- Bind the fixed-neighbor predictors once per span. The general predictor
handles modes that use more than one neighbor. -/
private def modeSpan {n : Nat} (width mode : Nat) (v : Vector UInt32 n)
    (p count : Nat) (hw : 0 < width) (hp : width < p) (he : p + count ≤ n) :=
  if mode = 4 then fixedSpan .corner id width v p count hw hp he
  else if mode = 1 then fixedSpan .left id width v p count hw hp he
  else if mode = 0 then fixedSpan .black id width v p count hw hp he
  else if mode = 2 then fixedSpan .top id width v p count hw hp he
  else sweep width (predict mode) v p hw hp count he

private theorem modeSpan_eq {n} (width mode : Nat) (v : Vector UInt32 n)
    (p count : Nat) (hw : 0 < width) (hp : width < p) (he : p + count ≤ n) :
    modeSpan width mode v p count hw hp he = sweep width (predict mode) v p hw hp count he := by
  unfold modeSpan
  repeat' first | split | subst mode | rw [fixedSpan_eq, restored_id] | rfl

/-- A single tile may cover the whole row. In that case the row width is
enough, including when a direct caller supplies a very large shift. -/
private def spanWidth (width bits : Nat) :=
  if (width-1) >>> bits = 0 then width else 2 ^ bits

@[inline] private def tileEnd (width bits side x : Nat) :=
  min width (((x >>> bits) + 1) * side)

private theorem tileEnd_bounds (width bits side x : Nat) (hs : side = spanWidth width bits)
    (hx : x < width) :
    x < tileEnd width bits side x ∧ tileEnd width bits side x ≤ width ∧
    ∀ i, x ≤ i → i < tileEnd width bits side x → i >>> bits = x >>> bits := by
  subst side
  simp only [tileEnd, spanWidth, Nat.shiftRight_eq_div_pow]
  generalize hpow : 2 ^ bits = d
  have hd : 0 < d := hpow ▸ Nat.two_pow_pos _
  have next : x < (x/d+1)*d := (Nat.div_lt_iff_lt_mul hd).mp (Nat.lt_succ_self _)
  have lo := Nat.div_mul_le_self x d
  split
  next whole =>
    have lt : width-1 < d := Nat.lt_of_div_eq_zero (by omega) whole
    have xlt : x < d := by omega
    simp only [Nat.div_eq_of_lt xlt, Nat.zero_add, Nat.one_mul, Nat.min_self]
    exact ⟨hx, Nat.le_refl _, fun _ _ hhi => Nat.div_eq_of_lt (by omega)⟩
  next =>
    exact ⟨by omega, by omega, fun i hlo hhi => Nat.div_eq_of_lt_le (by omega) (by omega)⟩

/-- Resume on the next row exactly when the completed span reached the row end. -/
private def resume {n} (w bits stride : Nat) (hw : 0 < w) (modes : Array UInt32)
    (v : Vector UInt32 n) (p x y : Nat) (hx : x ≤ p) (hy : y = 0 ∨ w+x ≤ p) :=
  if _h : x < w then predictorLoop w stride (· >>> bits) hw modes v p x y hx hy
  else predictorLoop w stride (· >>> bits) hw modes v p 0 (y+1) (by omega) (by omega)

/-- A span whose every coordinate names the given tile can replace exactly
that many scalar iterations, preserving all pixels and the remaining result. -/
private theorem sweep_eq {n} (w bits stride : Nat) (hw : 0 < w) (modes : Array UInt32)
    (v : Vector UInt32 n) (p x y count : Nat) (tile : UInt32)
    (hy : y ≠ 0) (hx : 0 < x) (hp : w+x ≤ p) (hn : p+count ≤ n) (hr : x+count ≤ w)
    (same : ∀ i, x ≤ i → i < x+count → modes[(y >>> bits)*stride+(i >>> bits)]? = some tile) :
    resume w bits stride hw modes v p x y (by omega) (.inr hp) =
    resume w bits stride hw modes
      (sweep w (predict ((tile >>> 8) &&& 15).toNat) v p hw (by omega) count hn)
      (p+count) (x+count) y (by omega) (.inr (by omega)) := by
  induction count generalizing v p x with
  | zero => rfl
  | succ k ih =>
    have xw : x < w := by omega
    have pn : p < n := by omega
    have matchTile := same x (Nat.le_refl _) (by omega)
    conv => lhs; unfold resume; simp only [xw, dite_true]; rw [predictorLoop]
    simp only [pn, dite_true, hy, dite_false, Nat.ne_of_gt hx, matchTile, sweep]
    have rest := ih (putInterior w (predict ((tile >>> 8) &&& 15).toNat) v p hw (by omega) pn)
      (p+1) (x+1) (by omega) (by omega) (by omega) (by omega)
      (fun i hlo hhi => same i (by omega) (by omega))
    simpa only [resume, putInterior, Nat.add_right_comm, Nat.add_assoc] using rest
@[inline] private def matchesTile (modes : Array UInt32) (i : Nat) (tile : UInt32) : Bool :=
  if h : i < modes.size then modes[i] == tile else false

private theorem matchesTile_spec (modes : Array UInt32) (i : Nat) (tile : UInt32) :
    matchesTile modes i tile = true ↔ modes[i]? = some tile := by
  unfold matchesTile
  split
  next h => simp [Array.getElem?_eq_getElem h]
  next h => simp [Array.getElem?_eq_none (by omega : modes.size ≤ i)]

/-- Scan subsequent equal predictor tiles, stopping at the first missing or
different entry. The row/image limit also bounds lookahead on a partial row. -/
private def extendTiles (w bits side base lim : Nat) (hs : side = spanWidth w bits)
    (hl : lim ≤ w) (modes : Array UInt32) (tile : UInt32) (x : Nat) : Nat :=
  if h : x < lim then
    if matchesTile modes (base+(x >>> bits)) tile then
      have bounds := tileEnd_bounds w bits side x hs (by omega)
      extendTiles w bits side base lim hs hl modes tile (min lim (tileEnd w bits side x))
    else x
  else x
termination_by lim-x
decreasing_by omega

private theorem extendTiles_bounds (w bits side base lim : Nat) (hs : side = spanWidth w bits)
    (hl : lim ≤ w) (modes : Array UInt32) (tile : UInt32) (x : Nat) (hx : x ≤ lim) :
    let z := extendTiles w bits side base lim hs hl modes tile x
    x ≤ z ∧ z ≤ lim ∧ ∀ i, x ≤ i → i < z → modes[base+(i >>> bits)]? = some tile := by
  dsimp only
  rw [extendTiles]
  split
  next h =>
    split
    next found =>
      have bounds := tileEnd_bounds w bits side x hs (by omega)
      let next := min lim (tileEnd w bits side x)
      have progress : x < next := by dsimp [next]; omega
      have rest := extendTiles_bounds w bits side base lim hs hl modes tile next (by dsimp [next]; omega)
      refine ⟨Nat.le_trans (Nat.le_of_lt progress) rest.1, rest.2.1, ?_⟩
      intro i lo hi
      by_cases early : i < next
      · rw [bounds.2.2 i lo (by dsimp [next] at early; omega), (matchesTile_spec _ _ _).mp found]
      · exact rest.2.2 i (by omega) hi
    next => exact ⟨by omega, hx, by omega⟩
  next => exact ⟨by omega, hx, by omega⟩
termination_by lim-x
decreasing_by omega

private def spanStop (w bits side base lim : Nat) (hs : side = spanWidth w bits)
    (hl : lim ≤ w) (modes : Array UInt32) (tile : UInt32) (x : Nat) (hx : x < lim)
    (found : modes[base+(x >>> bits)]? = some tile) :
    {z : Nat // x < z ∧ z ≤ lim ∧
        ∀ i, x ≤ i → i < z → modes[base+(i >>> bits)]? = some tile} :=
  let next := min lim (tileEnd w bits side x)
  have bounds := tileEnd_bounds w bits side x hs (by omega)
  have progress : x < next := by dsimp [next]; omega
  have prop := extendTiles_bounds w bits side base lim hs hl modes tile next (by dsimp [next]; omega)
  ⟨extendTiles w bits side base lim hs hl modes tile next, Nat.lt_of_lt_of_le progress prop.1, prop.2.1, by
    intro i lo hi
    by_cases early : i < next
    · rw [bounds.2.2 i lo (by dsimp [next] at early; omega), found]
    · exact prop.2.2 i (by omega) hi⟩

/-- Traverse border pixels without looking up a tile. In the interior, clip
each span to the next tile boundary, row end and available input vector. -/
private def spansLoop {n : Nat} (w bits stride side : Nat) (hs : side = spanWidth w bits) (hw : 0 < w) (modes : Array UInt32)
    (v : Vector UInt32 n) (p x y : Nat) (hxw : x < w) (hx : x ≤ p)
    (hy : y = 0 ∨ w+x ≤ p) : Except ClosedError (Vector UInt32 n) :=
  if hn : p < n then
    if hb : y = 0 ∨ x = 0 then
      let pred := if y = 0 then
          if x = 0 then 0xff000000 else v[p-1]
        else v[p-w]
      let out := v.set p (addPixels v[p] pred) hn
      if nx : x+1 < w then
        spansLoop w bits stride side hs hw modes out (p+1) (x+1) y nx (by omega) (by omega)
      else
        spansLoop w bits stride side hs hw modes out (p+1) 0 (y+1) hw (by omega) (by omega)
    else
      match found : modes[(y >>> bits)*stride+(x >>> bits)]? with
      | none => .error (ClosedError.invalidReference
            "predictor tile index outside the sub-resolution image")
      | some tile =>
        let stop := spanStop w bits side ((y >>> bits)*stride) (min w (x+(n-p))) hs
          (by omega) modes tile x (by omega) found
        have bounds := stop.property
        let count := stop.val-x
        have progress : 0 < count := by dsimp [count]; omega
        let out := modeSpan w ((tile >>> 8) &&& 15).toNat v p count hw
          (by omega) (by dsimp [count]; omega)
        if nx : x+count < w then
          spansLoop w bits stride side hs hw modes out (p+count) (x+count) y nx
            (by omega) (by omega)
        else
          spansLoop w bits stride side hs hw modes out (p+count) 0 (y+1) hw (by omega) (by omega)
  else .ok v
termination_by n-p
decreasing_by
  all_goals first | omega | (
    have hb := (spanStop w bits side ((y >>> bits)*stride) (min w (x+(n-p))) hs
      (by omega) modes _ x (by omega) (by assumption)).property
    omega)

/-- The new loop agrees at every valid reachable raster coordinate, including
arbitrary final partial rows and malformed mode arrays. -/
private theorem spansLoop_eq {n : Nat} (w bits stride side : Nat) (hs : side = spanWidth w bits) (hw : 0 < w) (modes : Array UInt32)
    (v : Vector UInt32 n) (p x y : Nat) (hxw : x < w) (hx : x ≤ p)
    (hy : y = 0 ∨ w+x ≤ p) :
    spansLoop w bits stride side hs hw modes v p x y hxw hx hy =
      predictorLoop w stride (· >>> bits) hw modes v p x y hx hy := by
  rw [spansLoop]
  split
  next hn =>
    split
    next hb =>
      rw [predictorLoop]
      simp only [hn, dite_true]
      rcases hb with first | column
      · subst y
        by_cases col : x = 0 <;>
          simp only [col, dite_true, dite_false, ite_true, ite_false] <;>
          split <;> apply spansLoop_eq
      · subst x
        by_cases first : y = 0 <;> by_cases nx : 0+1 < w <;>
          simp only [first, nx, dite_true, dite_false, ite_true, ite_false] <;>
          apply spansLoop_eq
    next interior =>
      have yne : y ≠ 0 := fun h => interior (.inl h)
      have xne : x ≠ 0 := fun h => interior (.inr h)
      split
      next missing =>
        rw [predictorLoop]
        simp only [hn, yne, xne, dite_true, dite_false, missing]
      next tile found =>
        let stop := spanStop w bits side ((y >>> bits)*stride) (min w (x+(n-p))) hs
          (by omega) modes tile x (by omega) found
        have bounds := stop.property
        let count := stop.val-x
        have progress : 0 < count := by dsimp [count]; omega
        have fit : x+count ≤ w := by dsimp [count]; omega
        have endPos : p+count ≤ n := by dsimp [count]; omega
        have same : ∀ i, x ≤ i → i < x+count →
            modes[(y >>> bits)*stride+(i >>> bits)]? = some tile :=
          fun i lo hi => bounds.2.2 i lo (by dsimp [count] at hi; omega)
        have run := sweep_eq w bits stride hw modes v p x y count tile yne (by omega)
          (by omega) endPos fit same
        simp only [resume, hxw, dite_true] at run
        dsimp only
        rw [run, modeSpan_eq]
        split <;> apply spansLoop_eq
  next hn => rw [predictorLoop]; simp only [hn, dite_false]
termination_by n-p
decreasing_by
  all_goals first | omega | (
    have hb := (spanStop w bits side ((y >>> bits)*stride) (min w (x+(n-p))) hs
      (by omega) modes _ x (by omega) (by assumption)).property
    omega)
/-- Undo prediction in spans, computing tile width once per transform. -/
def predictorSpans {n : Nat} (w bits stride : Nat) (hw : 0 < w) (modes : Array UInt32)
    (v : Vector UInt32 n) (p x y : Nat) (hxw : x < w) (hx : x ≤ p)
    (hy : y = 0 ∨ w+x ≤ p) : Except ClosedError (Vector UInt32 n) :=
  spansLoop w bits stride (spanWidth w bits) rfl hw modes v p x y hxw hx hy

theorem predictorSpans_eq {n : Nat} (w bits stride : Nat) (hw : 0 < w) (modes : Array UInt32)
    (v : Vector UInt32 n) (p x y : Nat) (hxw : x < w) (hx : x ≤ p)
    (hy : y = 0 ∨ w+x ≤ p) :
    predictorSpans w bits stride hw modes v p x y hxw hx hy =
      predictorLoop w stride (· >>> bits) hw modes v p x y hx hy :=
  spansLoop_eq _ _ _ _ rfl _ _ _ _ _ _ _ _ _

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
  match t with
  | .predictor bits stride modes =>
    if hw : 0 < st.width then do
      let out ← predictorSpans st.width bits stride hw modes st.pixels 0 0 0 hw
        (by omega) (.inl rfl)
      return {st with pixels := out}
    else LeanWebP.Transforms.apply t st
  | _ => applyWith (fun bits m => m >>> bits) t st

theorem apply_eq_ref {h} (t : Transform) (st : Stage h) :
    apply t st = LeanWebP.Transforms.apply t st := by
  have base : applyWith (fun bits m => m >>> bits) t st = LeanWebP.Transforms.apply t st := by
    simpa only [Nat.shiftRight_eq_div_pow] using applyWith_div_eq_ref t st
  rw [← base]
  cases t <;> try rfl
  by_cases hw : 0 < st.width <;> simp only [apply, applyWith, applyWithColor, hw, dite_true, dite_false, predictorSpans_eq]

/-- Before the cursor both vectors contain reconstructed pixels. At and after it the
left vector contains raw residuals and the right contains color-restored residuals. -/
private structure Frontier {n} (restore : Nat → UInt32 → UInt32) (p : Nat)
    (raw ready : Vector UInt32 n) : Prop where
  earlier : ∀ i (hi : i < n), i < p → raw[i] = ready[i]
  pending : ∀ i (hi : i < n), p ≤ i → restore i raw[i] = ready[i]

private theorem Frontier.finish {n p f} {a b : Vector UInt32 n}
    (h : Frontier f p a b) (done : n ≤ p) : a = b :=
  Vector.ext fun i hi => h.earlier i hi (by omega)

private theorem Frontier.put {n p f} {a b : Vector UInt32 n} (h : Frontier f p a b)
    (hn : p < n) (v : UInt32) : Frontier f (p+1) (a.set p v) (b.set p v) := by
  constructor
  · intro i hi lt
    by_cases eq : p = i
    · subst i; simp
    · simpa [Vector.getElem_set, eq] using h.earlier i hi (by omega)
  · intro i hi ge
    have ne : p ≠ i := by omega
    simpa [Vector.getElem_set, ne] using h.pending i hi (by omega)

private def tileIx (bits stride y x : Nat) := (y >>> bits) * stride + (x >>> bits)

private def covers (w h bits stride : Nat) (codes : Array UInt32) :=
  tileIx bits stride (h-1) (w-1) < codes.size
deriving instance Decidable for covers

private theorem covered {w h bits stride y x : Nat} {codes : Array UInt32}
    (hc : covers w h bits stride codes) (hx : x < w) (hy : y < h) :
    tileIx bits stride y x < codes.size := by
  unfold covers tileIx at *
  simp only [Nat.shiftRight_eq_div_pow] at *
  exact Nat.lt_of_le_of_lt (Nat.add_le_add (Nat.mul_le_mul_right _ (Nat.div_le_div_right (by omega)))
    (Nat.div_le_div_right (by omega))) hc

private def atPos (w bits stride : Nat) (codes : Array UInt32) (i : Nat) (px : UInt32) :=
  Fast.CrossColor.inverse (codes[tileIx bits stride (i/w) (i%w)]?.getD 0) px

private theorem pos_restore {w bits stride y x : Nat} {codes : Array UInt32}
    (hx : x < w) (ix : tileIx bits stride y x < codes.size) (px : UInt32) :
    atPos w bits stride codes (w*y+x) px = Fast.CrossColor.inverse codes[tileIx bits stride y x] px := by
  simp [atPos, Nat.mul_add_div (by omega : 0 < w), Nat.div_eq_of_lt hx,
    Nat.mod_eq_of_lt hx, Array.getElem?_eq_getElem ix]

private theorem y_lt_height {w h p x y : Nat} (hn : p < w*h) (hp : p = w*y+x) : y < h := by
  by_cases hh : h ≤ y
  · have := Nat.mul_le_mul_left w hh
    omega
  · omega

private theorem cross_total {w h cb cs} {codes : Array UInt32} (hw : 0 < w)
    (hc : covers w h cb cs codes) (v ready : Vector UInt32 (w*h)) (p x y : Nat)
    (hx : x < w) (hp : p = w*y+x) (rel : Frontier (atPos w cb cs codes) p v ready) :
    crossColorLoop w cs (· >>> cb) Fast.CrossColor.inverse hw codes v p x y = .ok ready := by
  rw [crossColorLoop]
  split
  next hn =>
    have ix := covered hc hx (y_lt_height hn hp)
    have found := Array.getElem?_eq_getElem ix
    unfold tileIx at found
    rw [found]
    simp only
    have val := rel.pending p hn (Nat.le_refl _)
    rw [show atPos w cb cs codes p v[p] = _ from hp ▸ pos_restore hx ix _] at val
    let updated := v.set p (Fast.CrossColor.inverse codes[tileIx cb cs y x] v[p])
    have next : Frontier (atPos w cb cs codes) (p+1) updated ready := by
      constructor
      · intro i hi lt
        by_cases eq : p = i
        · subst i; simpa [updated] using val
        · simpa [updated, Vector.getElem_set, eq] using rel.earlier i hi (by omega)
      · intro i hi ge
        have ne : p ≠ i := by omega
        simpa [updated, Vector.getElem_set, ne] using rel.pending i hi (by omega)
    split
    · apply cross_total hw hc _ _ _ _ _ (by omega) (by omega) next
    · apply cross_total hw hc _ _ _ _ _ hw (by rw [Nat.mul_succ]; omega) next
  next hn => rw [rel.finish (by omega)]
termination_by w*h-p
decreasing_by all_goals omega

/-- Signed tile coefficients are constant over the span. -/
@[inline] private def restoreCoeffs (gr gb rb px : UInt32) :=
  let signed := fun (x : UInt32) => x.toUInt8.toInt8.toInt32.toUInt32
  let g := signed (px >>> 8)
  let r := ((px >>> 16) + ((gr*g) >>> 5)).toUInt8.toUInt32
  let b := (px + ((gb*g) >>> 5) + ((rb*signed r) >>> 5)).toUInt8.toUInt32
  (px &&& (0xff00ff00 : UInt32)) ||| (r <<< 16) ||| b

@[specialize] private def colorSweep {n : Nat} (w : Nat)
    (pred : UInt32 → UInt32 → UInt32 → UInt32 → UInt32)
    (gr gb rb : UInt32) (v : Vector UInt32 n)
    (p : Nat) (hw : 0 < w) (hp : w < p) :
    (count : Nat) → p + count ≤ n → Vector UInt32 n
  | 0, _ => v
  | k+1, he =>
    let out := v.set p (addPixels (restoreCoeffs gr gb rb v[p])
      (pred v[p-1] v[p-w] v[p-w-1] v[p-w+1])) (by omega)
    colorSweep w pred gr gb rb out (p+1) hw (by omega) k (by omega)

private def colorMode {n} (w mode : Nat) (code : UInt32) (v : Vector UInt32 n)
    (p count : Nat) (hw : 0 < w) (hp : w < p) (he : p+count ≤ n) :=
  let gr := Fast.CrossColor.signExtendByte code
  let gb := Fast.CrossColor.signExtendByte (code >>> 8)
  let rb := Fast.CrossColor.signExtendByte (code >>> 16)
  if mode = 4 then fixedSpan .corner (restoreCoeffs gr gb rb) w v p count hw hp he
  else if mode = 1 then fixedSpan .left (restoreCoeffs gr gb rb) w v p count hw hp he
  else if mode = 0 then fixedSpan .black (restoreCoeffs gr gb rb) w v p count hw hp he
  else if mode = 2 then fixedSpan .top (restoreCoeffs gr gb rb) w v p count hw hp he
  else colorSweep w (predict mode) gr gb rb v p hw hp count he

private theorem colorSweep_rel {n f} {a b : Vector UInt32 n} (w : Nat)
    (pred : UInt32 → UInt32 → UInt32 → UInt32 → UInt32)
    (code : UInt32) (p count : Nat) (hw : 1 < w) (hp : w < p) (he : p+count ≤ n)
    (rel : Frontier f p a b)
    (same : ∀ i, p ≤ i → i < p+count → ∀ px, f i px = Fast.CrossColor.inverse code px) :
    Frontier f (p+count)
      (colorSweep w pred (Fast.CrossColor.signExtendByte code)
        (Fast.CrossColor.signExtendByte (code >>> 8)) (Fast.CrossColor.signExtendByte (code >>> 16))
        a p (by omega) hp count he)
      (sweep w pred b p (by omega) hp count he) := by
  induction count generalizing p a b with
  | zero => exact rel
  | succ k ih =>
    simp only [colorSweep, sweep]
    have pn : p < n := by omega
    have cur := rel.pending p pn (Nat.le_refl _)
    rw [same p (by omega) (by omega)] at cur
    change restoreCoeffs _ _ _ a[p] = b[p] at cur
    unfold putInterior
    rw [cur, rel.earlier (p-1) (by omega) (by omega), rel.earlier (p-w) (by omega) (by omega),
      rel.earlier (p-w-1) (by omega) (by omega), rel.earlier (p-w+1) (by omega) (by omega)]
    simpa only [Nat.add_right_comm, Nat.add_assoc] using
      ih (p:=p+1) (hp:=by omega) (he:=by omega) (rel.put pn _)
        (fun i lo hi => same i (by omega) (by omega))

private theorem restored_color {n} (w : Nat) (pred : UInt32 → UInt32 → UInt32 → UInt32 → UInt32)
    (gr gb rb : UInt32) (v : Vector UInt32 n) (p len : Nat) (hw : 0 < w) (hp : w < p) (hn : p+len ≤ n) :
    restoredSweep (restoreCoeffs gr gb rb) w pred v p hw hp len hn =
      colorSweep w pred gr gb rb v p hw hp len hn := by
  induction len generalizing v p with
  | zero => rfl
  | succ len ih => simp only [restoredSweep, colorSweep]; apply ih

private theorem colorMode_rel {n f} {a b : Vector UInt32 n} (w mode : Nat)
    (code : UInt32) (p count : Nat) (hw : 1 < w) (hp : w < p) (he : p+count ≤ n)
    (rel : Frontier f p a b)
    (same : ∀ i, p ≤ i → i < p+count → ∀ px, f i px = Fast.CrossColor.inverse code px) :
    Frontier f (p+count) (colorMode w mode code a p count (by omega) hp he)
      (sweep w (predict mode) b p (by omega) hp count he) := by
  unfold colorMode
  repeat' first | split | subst mode | rw [fixedSpan_eq, restored_color] | exact colorSweep_rel _ _ _ _ _ hw hp he rel same

private theorem gridHy {w p x y : Nat} (hp : p = w*y+x) : y = 0 ∨ w+x ≤ p := by
  cases y with
  | zero => exact .inl rfl
  | succ y => rw [Nat.mul_succ] at hp; exact .inr (by omega)

@[inline] private def border {n} (w : Nat) (v : Vector UInt32 n)
    (p x y : Nat) (hn : p < n) : UInt32 :=
  if y = 0 then (if x = 0 then 0xff000000 else v[p-1]) else v[p-w]

private theorem border_eq {w p x y n f} {a b : Vector UInt32 n} (hw : 0 < w)
    (hp : p = w*y+x) (hn : p < n) (rel : Frontier f p a b) :
    border w a p x y hn = border w b p x y hn := by
  have hy := gridHy hp
  unfold border
  split
  · split
    · rfl
    · exact rel.earlier _ _ (by omega)
  · exact rel.earlier _ _ (by omega)

private theorem coarser {i x fine bits : Nat} (h : i >>> fine = x >>> fine) (hb : fine ≤ bits) :
    i >>> bits = x >>> bits := by
  simpa only [← Nat.shiftRight_add, Nat.add_sub_of_le hb] using
    congrArg (· >>> (bits-fine)) h

/-- The smaller tile side divides the larger. A shared span is therefore constant
for both transforms and can use the predictor's specialized neighborhood reads. -/
private def fusedLoop {w h} (cb cs pb ps fine side : Nat)
    (hs : side = spanWidth w fine) (hf : fine = min cb pb)
    (codes modes : Array UInt32) (hw : 0 < w) (hc : covers w h cb cs codes)
    (v : Vector UInt32 (w*h)) (p x y : Nat) (hx : x < w) (hp : p = w*y+x) :
    Except ClosedError (Vector UInt32 (w*h)) :=
  if hn : p < w*h then
    let code := codes[tileIx cb cs y x]'(covered hc hx (y_lt_height hn hp))
    if hb : y = 0 ∨ x = 0 then
      let out := v.set p (addPixels (Fast.CrossColor.inverse code v[p]) (border w v p x y hn)) hn
      if nx : x+1 < w then
        fusedLoop cb cs pb ps fine side hs hf codes modes hw hc out (p+1) (x+1) y nx (by omega)
      else
        fusedLoop cb cs pb ps fine side hs hf codes modes hw hc out (p+1) 0 (y+1) hw
          (by rw [Nat.mul_succ]; omega)
    else
      have bounds := tileEnd_bounds w fine side x hs hx
      let count := min (w*h-p) (tileEnd w fine side x - x)
      have progress : 0 < count := by dsimp [count]; omega
      match modes[tileIx pb ps y x]? with
      | none => .error (ClosedError.invalidReference "predictor tile index outside the sub-resolution image")
      | some tile =>
        have hy := gridHy hp
        let out := colorMode w ((tile >>> 8) &&& 15).toNat code v p count hw
          (by omega) (by dsimp [count]; omega)
        if nx : x+count < w then
          fusedLoop cb cs pb ps fine side hs hf codes modes hw hc out (p+count) (x+count) y nx (by omega)
        else
          fusedLoop cb cs pb ps fine side hs hf codes modes hw hc out (p+count) 0 (y+1) hw
            (by rw [Nat.mul_succ]; dsimp [count] at *; omega)
  else .ok v
termination_by w*h-p
decreasing_by all_goals omega

private theorem fusedLoop_eq {w h} (cb cs pb ps fine side : Nat)
    (hs : side = spanWidth w fine) (hf : fine = min cb pb)
    (codes modes : Array UInt32) (hw : 0 < w) (hc : covers w h cb cs codes)
    (a b : Vector UInt32 (w*h)) (p x y : Nat) (hx : x < w) (hp : p = w*y+x)
    (rel : Frontier (atPos w cb cs codes) p a b) :
    fusedLoop cb cs pb ps fine side hs hf codes modes hw hc a p x y hx hp =
      predictorLoop w ps (· >>> pb) hw modes b p x y (by omega) (gridHy hp) := by
  rw [fusedLoop]
  split
  next hn =>
    have ix := covered hc hx (y_lt_height hn hp)
    have cur := rel.pending p hn (Nat.le_refl _)
    rw [show atPos w cb cs codes p a[p] = _ from hp ▸ pos_restore hx ix _] at cur
    split
    next hb =>
      rw [predictorLoop]
      simp only [hn, dite_true, cur, border_eq hw hp hn rel]
      have step := rel.put hn (addPixels b[p] (border w b p x y hn))
      rcases hb with first | column
      · subst y
        by_cases col : x = 0 <;> simp only [col, border, dite_true, dite_false, ite_true, ite_false] at step ⊢ <;>
          split <;> apply fusedLoop_eq <;> exact step
      · subst x
        by_cases first : y = 0 <;> by_cases nx : 0+1 < w <;>
          simp only [first, nx, border, dite_true, dite_false, ite_true, ite_false] at step ⊢ <;>
          apply fusedLoop_eq <;> exact step
    next interior =>
      let count := min (w*h-p) (tileEnd w fine side x - x)
      have bounds := tileEnd_bounds w fine side x hs hx
      have progress : 0 < count := by dsimp [count]; omega
      have fit : x+count ≤ w := by dsimp [count]; omega
      have endPos : p+count ≤ w*h := by dsimp [count]; omega
      have clip (i : Nat) (lo : x ≤ i) (hi : i < x+count) : i >>> fine = x >>> fine :=
        bounds.2.2 i lo (by dsimp [count] at hi; omega)
      have yne : y ≠ 0 := fun e => interior (.inl e)
      have xne : x ≠ 0 := fun e => interior (.inr e)
      have hy := gridHy hp
      split
      next missing =>
        rw [predictorLoop]
        simp only [tileIx] at missing
        simp only [hn, yne, xne, dite_true, dite_false, missing]
      next tile found =>
        have modesSame : ∀ i, x ≤ i → i < x+count →
            modes[(y >>> pb)*ps+(i >>> pb)]? = some tile := by
          intro i lo hi
          rw [coarser (clip i lo hi) (show fine ≤ pb by omega)]
          exact found
        have colorSame : ∀ i, p ≤ i → i < p+count → ∀ px,
            atPos w cb cs codes i px = Fast.CrossColor.inverse codes[tileIx cb cs y x] px := by
          intro i lo hi px
          let col := x+(i-p)
          have colw : col < w := by dsimp [col]; omega
          have sameIx : tileIx cb cs y col = tileIx cb cs y x := by
            unfold tileIx
            rw [coarser (clip col (by dsimp [col]; omega) (by dsimp [col]; omega))
              (show fine ≤ cb by omega)]
          have q := pos_restore (codes:=codes) colw (bits:=cb) (stride:=cs) (y:=y)
            (by rw [sameIx]; exact ix) px
          simpa only [show w*y+col = i by dsimp [col]; omega, sameIx] using q
        have run := sweep_eq w pb ps hw modes b p x y count tile yne (by omega) (by omega)
          endPos fit modesSame
        have next := colorMode_rel w ((tile >>> 8) &&& 15).toNat codes[tileIx cb cs y x]
          p count (by omega) (by omega) endPos rel colorSame
        simp only [resume, hx, dite_true] at run
        dsimp only
        rw [run]
        split <;> apply fusedLoop_eq <;> exact next
  next hn =>
    rw [predictorLoop]
    simp only [hn, dite_false, rel.finish (by omega)]
termination_by w*h-p
decreasing_by all_goals omega

private def sequentialPair {h} (cb cs pb ps : Nat) (codes modes : Array UInt32)
    (st : Stage h) : Except ClosedError (Stage h) := do
  let colored ← apply (.crossColor cb cs codes) st
  apply (.predictor pb ps modes) colored

def colorPredict {h} (cb cs pb ps : Nat) (codes modes : Array UInt32)
    (st : Stage h) : Except ClosedError (Stage h) :=
  if hw : 0 < st.width then
    if hc : covers st.width h cb cs codes then do
      let fine := min cb pb
      let out ← fusedLoop cb cs pb ps fine (spanWidth st.width fine) rfl rfl codes modes hw hc
        st.pixels 0 0 0 hw (by simp)
      return {st with pixels := out}
    else sequentialPair cb cs pb ps codes modes st
  else sequentialPair cb cs pb ps codes modes st

theorem colorPredict_eq {h} (cb cs pb ps : Nat) (codes modes : Array UInt32) (st : Stage h) :
    colorPredict cb cs pb ps codes modes st = sequentialPair cb cs pb ps codes modes st := by
  unfold colorPredict
  split
  next hw =>
    split
    next hc =>
      let ready := Vector.ofFn (fun i : Fin (st.width*h) => atPos st.width cb cs codes i.val st.pixels[i])
      have rel : Frontier (atPos st.width cb cs codes) 0 st.pixels ready := by
        constructor
        · omega
        · intro i hi _; simp [ready]
      have colored := cross_total hw hc st.pixels ready 0 0 0 hw (by simp) rel
      have scan := fusedLoop_eq cb cs pb ps (min cb pb) _ rfl rfl codes modes hw hc
        st.pixels ready 0 0 0 hw (by simp) rel
      simp only [sequentialPair, apply, applyWith, applyWithColor, hw, dite_true, colored,
        bind, Except.bind, pure, Except.pure, predictorSpans_eq, scan]
    next => rfl
  next => rfl

def applyAll {h} : List Transform → Stage h → Except ClosedError (Stage h)
  | [], st => .ok st
  | .crossColor cb cs codes :: .predictor pb ps modes :: ts, st => do
    let next ← colorPredict cb cs pb ps codes modes st
    applyAll ts next
  | t :: ts, st => do
    let next ← apply t st
    applyAll ts next

theorem applyAll_eq_ref {h} (ts : List Transform) (st : Stage h) :
    applyAll ts st = LeanWebP.Transforms.applyAll ts st := by
  fun_induction applyAll ts st <;>
    simp_all only [colorPredict_eq, sequentialPair, apply_eq_ref,
      LeanWebP.Transforms.applyAll, List.foldlM_cons, List.foldlM_nil, bind_assoc] <;> rfl
end LeanWebP.Fast.Transforms
