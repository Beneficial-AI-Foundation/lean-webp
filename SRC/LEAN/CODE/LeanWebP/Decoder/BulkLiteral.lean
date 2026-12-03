import CODE.LeanWebP.Decoder.BulkWindow
import CODE.LeanWebP.Decoder.Lookup8
import CODE.LeanWebP.Decoder.Pixels

namespace LeanWebP.BulkLiteral

open BulkWindow Lookup8

@[inline] private def channel {n : Nat} (pc : PrefixCode n) (t : Option (Table pc))
    (word : UInt64) (align used : Nat) : Nat :=
  entry pc t (keyAt word (align + used))

theorem channel_sound {n : Nat} {b : ByteArray} (pc : PrefixCode n) (t : Option (Table pc))
    (r : BitReader b) (hf : Fits r) (used v : Nat) (hu : used ≤ 24)
    (eq : channel pc t (gather r hf) (r.pos % 8) used = v) (valid : v ≠ 65535)
    (endOK : used + v % 16 ≤ 32) :
    ∃ s : Fin n, s.val = v / 16 ∧
      pc.decodeSymbol (advance r used (by have := BulkWindow.room hf; omega)) =
        .ok (s, advance r (used + v % 16) (by have := BulkWindow.room hf; omega)) := by
  unfold channel at eq
  rw [keyAt_eq r hf used hu] at eq
  obtain ⟨s, _, val, hs⟩ := entry_sound pc t _ (pairAt r hf used hu) v eq valid
  exact ⟨s, val, by simpa [advance, Nat.add_assoc] using hs⟩

/-- A successful attempt certifies all four symbols and the exact final window. -/
structure Hit {b : ByteArray} {cs : Nat} (codes : GroupCodes cs) (r : BitReader b) where
  argb : UInt32
  after : BitReader b
  sound : ∃ g red blue alpha r1 r2 r3,
    codes.green.decodeSymbol r = .ok (g, r1) ∧
    classifyGreen g = .literal (UInt32.ofNat g.val) ∧
    codes.red.decodeSymbol r1 = .ok (red, r2) ∧
    codes.blue.decodeSymbol r2 = .ok (blue, r3) ∧
    codes.alpha.decodeSymbol r3 = .ok (alpha, after) ∧
    argb = (UInt32.ofNat alpha.val <<< 24 ||| UInt32.ofNat red.val <<< 16 |||
      UInt32.ofNat g.val <<< 8 ||| UInt32.ofNat blue.val)

/-- Read at most five chunk bytes, then slice one shared word. Failure has no cursor. -/
@[inline] def attempt {b : ByteArray} {cs : Nat} (codes : GroupCodes cs)
    (greenTable : Option (Table codes.green)) (redTable : Option (Table codes.red))
    (blueTable : Option (Table codes.blue)) (alphaTable : Option (Table codes.alpha))
    (r : BitReader b) : Option (Hit codes r) :=
  if hf : Fits r then
    let word := gather r hf
    let align := r.pos % 8
    let g := channel codes.green greenTable word align 0
    -- Entries pack the symbol above the four width bits. Only symbols below 256 are literals.
    if hg : g < 256 * 16 then
      have gn : g ≠ 65535 := by omega
      have gw : g % 16 ≤ 8 := entry_width _ _ _ gn
      let afterGreen := g % 16
      let red := channel codes.red redTable word align afterGreen
      if hr : red ≠ 65535 then
        have rwid : red % 16 ≤ 8 := entry_width _ _ _ hr
        let afterRed := afterGreen + red % 16
        let blue := channel codes.blue blueTable word align afterRed
        if hb : blue ≠ 65535 then
          have bw : blue % 16 ≤ 8 := entry_width _ _ _ hb
          let afterBlue := afterRed + blue % 16
          let alpha := channel codes.alpha alphaTable word align afterBlue
          if ha : alpha ≠ 65535 then
            have aw : alpha % 16 ≤ 8 := entry_width _ _ _ ha
            let width := afterBlue + alpha % 16
            have total : width ≤ 32 := by dsimp [width, afterBlue, afterRed, afterGreen]; omega
            let argb := UInt32.ofNat (alpha / 16) <<< 24 ||| UInt32.ofNat (red / 16) <<< 16 |||
              UInt32.ofNat (g / 16) <<< 8 ||| UInt32.ofNat (blue / 16)
            some ⟨argb, advance r width (by have := BulkWindow.room hf; omega), by
              obtain ⟨gs, gv, ge⟩ := channel_sound codes.green greenTable r hf 0 g (by decide) rfl gn (by omega)
              obtain ⟨rs, rv, re⟩ := channel_sound codes.red redTable r hf afterGreen red (by dsimp [afterGreen]; omega)
                rfl hr (by dsimp [afterGreen]; omega)
              obtain ⟨bs, bv, be⟩ := channel_sound codes.blue blueTable r hf afterRed blue
                (by dsimp [afterRed, afterGreen]; omega) rfl hb (by dsimp [afterRed, afterGreen]; omega)
              obtain ⟨asym, av, ae⟩ := channel_sound codes.alpha alphaTable r hf afterBlue alpha
                (by dsimp [afterBlue, afterRed, afterGreen]; omega) rfl ha total
              refine ⟨gs, rs, bs, asym, _, _, _, ?_, ?_, re, be, ae, ?_⟩
              · simpa [advance] using ge
              · simp [classifyGreen, show gs.val < Spec.numLiteralCodes by
                  change gs.val < 256; omega]
              · simp [argb, gv, rv, bv, av]⟩
          else none
        else none
      else none
    else none
  else none

end LeanWebP.BulkLiteral
