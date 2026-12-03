import CODE.LeanWebP.Reference
import CODE.LeanWebP.Decoder.Fast.WordCopy

/-! Cache-absent pixel writes for a sole subtract-green inverse transform.
The executable worker keeps its independently measured link name. The fast
decoder uses the exported names in `LeanWebP.Fast.GreenPixels` below. -/
namespace LeanWebP.GreenPixels
open LeanWebP.Spec
variable {b : ByteArray}

private theorem copy_map (f : α → β) (buf : Vector α n) (pos d : Nat) (hd : 0 < d)
    (hb : d ≤ pos) (k : Nat) (he : pos+k ≤ n) :
    Lz77.copyRun (buf.map f) pos d hd hb k he = (Lz77.copyRun buf pos d hd hb k he).map f := by
  induction k generalizing buf pos with
  | zero => rfl
  | succ k ih =>
    simp only [Lz77.copyRun, Vector.getElem_map, ← Vector.map_set]
    apply ih

/-- Emit restored literals into the output and copy already-restored words in forward order. -/
def loop {n : Nat} (width : Nat) (sel : CodeSelector 0)
    (r : BitReader b) (pixels : Vector UInt32 n)
    (pos : Nat) : Except ClosedError (Vector UInt32 n × BitReader b) :=
  if hdone : n ≤ pos then
    .ok (pixels, r)
  else
    have hpos : pos < n := by omega
    match sel.codesFor width pos with
    | none =>
        .error (ClosedError.invalidHuffman
          "the entropy image names a prefix code group the stream did not supply")
    | some codes =>
    match hgreen : codes.green.decodeSymbol r with
    | .error e => .error e
    | .ok (greenSym, r₁) =>
        match classifyGreen greenSym with
        | .literal green =>
            match codes.red.decodeSymbol r₁ with
            | .error e => .error e
            | .ok (red, r₂) =>
                match codes.blue.decodeSymbol r₂ with
                | .error e => .error e
                | .ok (blue, r₃) =>
                    match codes.alpha.decodeSymbol r₃ with
                    | .error e => .error e
                    | .ok (alpha, r₄) =>
                        let argb :=
                          (UInt32.ofNat alpha.val <<< 24) |||
                          (UInt32.ofNat red.val <<< 16) |||
                          (green <<< 8) |||
                          UInt32.ofNat blue.val
                        loop width sel r₄ (pixels.set pos (Transforms.addGreenToBlueAndRed argb) hpos) (pos + 1)
        | .cacheRef key hkey => False.elim (Nat.not_lt_zero key hkey)
        | .lengthCode sym hsym =>
            have hdistAlphabet : sym < numDistanceCodes :=
              Nat.lt_of_lt_of_le hsym (by decide)
            match Lz77.prefixValue sym hdistAlphabet r₁ with
            | .error e => .error e
            | .ok (len, r₂) =>
                match codes.dist.decodeSymbol r₂ with
                | .error e => .error e
                | .ok (distSym, r₃) =>
                    match Lz77.prefixValue distSym.val distSym.isLt r₃ with
                    | .error e => .error e
                    | .ok (planeCode, r₄) =>
                        let dist :=
                          Lz77.planeCodeToDistance width planeCode.val planeCode.property
                        if hback : dist ≤ pos then
                          if hend : pos + len.val ≤ n then
                            have hd : 0 < dist :=
                              Lz77.planeCodeToDistance_pos width planeCode.val planeCode.property
                            let copied := WordCopy.copy pixels pos dist hd hback len.val hend
                            have hlen : 0 < len.val := len.property
                            loop width sel r₄ copied (pos + len.val)
                          else
                            .error (ClosedError.invalidReference
                              "a backward reference would copy past the end of the image")
                        else
                          .error (ClosedError.invalidReference
                            "a backward reference points before the start of the image")
termination_by n - pos
decreasing_by all_goals omega

def greenResult {n : Nat} (x : Vector UInt32 n × BitReader b) :=
  (x.1.map Transforms.addGreenToBlueAndRed, x.2)

/-- Relate the entire output and final reader to a pixelwise restoration of the reference result. -/
theorem loop_eq {n : Nat} (width : Nat) (sel : CodeSelector 0) (r : BitReader b)
    (px : Vector UInt32 n) (cc : ColorCache 0) (pos : Nat) :
    loop width sel r (px.map Transforms.addGreenToBlueAndRed) pos =
      (Pixels.decodePixels width sel r px cc pos).map greenResult := by
  rw [loop, Pixels.decodePixels]
  by_cases done : n ≤ pos
  · simp only [done, ↓reduceDIte]; rfl
  · simp only [done, ↓reduceDIte]
    cases hs : sel.codesFor width pos with
    | none => rfl
    | some codes =>
      simp only
      cases hg : codes.green.decodeSymbol r with
      | error e => rfl
      | ok gr =>
        obtain ⟨gs,r1⟩ := gr
        simp only
        cases hc : classifyGreen gs with
        | cacheRef key hkey => omega
        | literal green =>
          try simp only
          cases hr : codes.red.decodeSymbol r1 with
          | error e => rfl
          | ok rr =>
            obtain ⟨red,r2⟩ := rr
            try simp only
            cases hb : codes.blue.decodeSymbol r2 with
            | error e => rfl
            | ok br =>
              obtain ⟨blue,r3⟩ := br
              try simp only
              cases ha : codes.alpha.decodeSymbol r3 with
              | error e => rfl
              | ok ar =>
                obtain ⟨alpha,r4⟩ := ar
                simp only [← Vector.map_set]
                apply loop_eq
        | lengthCode sym hsym =>
          try simp only
          cases hl : Lz77.prefixValue sym (Nat.lt_of_lt_of_le hsym (by decide)) r1 with
          | error e => rfl
          | ok lr =>
            obtain ⟨len,r2⟩ := lr
            try simp only
            cases hd : codes.dist.decodeSymbol r2 with
            | error e => rfl
            | ok dr =>
              obtain ⟨dist,r3⟩ := dr
              try simp only
              cases he : Lz77.prefixValue dist.val dist.isLt r3 with
              | error e => rfl
              | ok er =>
                obtain ⟨plane,r4⟩ := er
                try simp only
                repeat' first | rfl | (rw [WordCopy.copy_eq, copy_map]; apply loop_eq) | split
termination_by n-pos
decreasing_by all_goals omega

end LeanWebP.GreenPixels

namespace LeanWebP.Fast.GreenPixels

export LeanWebP.GreenPixels (loop greenResult loop_eq)

end LeanWebP.Fast.GreenPixels
