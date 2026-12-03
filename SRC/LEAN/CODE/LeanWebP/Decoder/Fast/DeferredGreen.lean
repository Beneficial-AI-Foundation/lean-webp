import CODE.LeanWebP.Decoder.Fast.DeferredCache
import CODE.LeanWebP.Decoder.Fast.GreenPixels
import CODE.LeanWebP.Decoder.Fast.EncodedGreen
namespace LeanWebP.GreenFuseCopy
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

private abbrev restore := Transforms.addGreenToBlueAndRed

/-- Only a cache probe needs the encoded channels of an already restored pixel. -/
def reverseSearch {n} (v : Vector UInt32 n) (bits key : Nat) (p : Nat) (hp : p ≤ n) :
    (k : Nat) → k ≤ p → Option UInt32
  | 0, _ => none
  | k+1, hk =>
    let px := encoded (v[p-1]'(by omega))
    if Fast.ColorCache.hashKey px bits = key then some px
    else reverseSearch v bits key (p-1) (by omega) k (by omega)

theorem reverseSearch_eq {n} (v : Vector UInt32 n) (bits key p : Nat) (hp : p ≤ n)
    (k : Nat) (hk : k ≤ p) :
    reverseSearch (v.map restore) bits key p hp k hk =
      Fast.DeferredCache.search v bits key p hp k hk := by
  induction k generalizing p with
  | zero => rfl
  | succ k ih =>
    simp only [reverseSearch, Fast.DeferredCache.search, Vector.getElem_map, restore, encoded_restore]
    split
    · rfl
    · apply ih

/-- On a cache miss only the pending prefix is converted back to encoded colors. -/
def flushEncoded {n cs} (c : ColorCache cs) (v : Vector UInt32 n) (p : Nat) :
    (k : Nat) → p+k ≤ n → ColorCache cs
  | 0, _ => c
  | k+1, h =>
    flushEncoded (Fast.ColorCache.insert c (encoded (v[p]'(by omega)))) v (p+1) k (by omega)

theorem flushEncoded_eq {n cs} (c : ColorCache cs) (v : Vector UInt32 n) (p k : Nat) (h : p+k ≤ n) :
    flushEncoded c (v.map restore) p k h = Fast.RunSlots.insertRun c v p k h := by
  rw [Fast.RunSlots.insertRun_eq_ref]
  induction k generalizing c p with
  | zero => rfl
  | succ k ih =>
    simp only [flushEncoded, Vector.getElem_map, restore, encoded_restore,
      Fast.ColorCache.insert_eq_ref, LeanWebP.Pixels.insertRun]
    apply ih

def deferred {b : ByteArray} {n cacheSize : Nat} (width : Nat) (codes : GroupCodes cacheSize)
    (r : BitReader b) (pixels : Vector UInt32 n) (cache : ColorCache cacheSize)
    (mark pos : Nat) (hm : mark ≤ pos) (hn : pos ≤ n) :
    Except ClosedError (Vector UInt32 n × BitReader b) :=
  if hdone : n ≤ pos then .ok (pixels, r)
  else
    have hpos : pos < n := by omega
    match codes.green.decodeSymbol r with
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
                        deferred width codes r₄ (pixels.set pos (restore argb) hpos) cache mark (pos+1) (by omega) (by omega)
        | .cacheRef key hkey =>
            let k := min Fast.DeferredCache.limit (pos-mark)
            match reverseSearch pixels cache.bits key pos hn k (by dsimp [k]; omega) with
            | some argb =>
              deferred width codes r₁ (pixels.set pos (restore argb) hpos) cache mark (pos+1) (by omega) (by omega)
            | none =>
              let flushed := flushEncoded cache pixels mark (pos-mark) (by omega)
              let argb := flushed.lookup key hkey
              deferred width codes r₁ (pixels.set pos (restore argb) hpos) flushed pos (pos+1) (by omega) (by omega)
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
                            deferred width codes r₄ copied cache mark (pos+len.val) (by omega) hend
                          else
                            .error (ClosedError.invalidReference
                              "a backward reference would copy past the end of the image")
                        else
                          .error (ClosedError.invalidReference
                            "a backward reference points before the start of the image")
termination_by n - pos
decreasing_by all_goals omega

theorem deferred_eq {n cs} (w : Nat) (g : GroupCodes cs) (r : BitReader b) (v : Vector UInt32 n)
    (c : ColorCache cs) (mark pos : Nat) (hm : mark ≤ pos) (hn : pos ≤ n) :
    deferred w g r (v.map restore) c mark pos hm hn =
    (Fast.DeferredCache.loop w g r v c mark pos hm hn).map LeanWebP.GreenPixels.greenResult := by
  rw [deferred,Fast.DeferredCache.loop]
  by_cases done : n ≤ pos
  · simp only [done, ↓reduceDIte]; rfl
  · simp only [done, ↓reduceDIte]
    cases hg : g.green.decodeSymbol r with
    | error e => rfl
    | ok gr =>
      obtain ⟨green, rr⟩ := gr
      simp only
      cases hc : classifyGreen green with
      | literal val =>
        simp only
        cases hr : g.red.decodeSymbol rr with
        | error e => rfl
        | ok redR =>
          obtain ⟨red,r2⟩ := redR
          simp only
          cases hb : g.blue.decodeSymbol r2 with
          | error e => rfl
          | ok blueR =>
            obtain ⟨blue,r3⟩ := blueR
            simp only
            cases ha : g.alpha.decodeSymbol r3 with
            | error e => rfl
            | ok alphaR =>
              obtain ⟨alpha,r4⟩ := alphaR
              simp only [← Vector.map_set]
              apply deferred_eq
      | cacheRef key hk =>
        simp only [reverseSearch_eq]
        split
        next px found => simp only [found, ← Vector.map_set]; apply deferred_eq
        next missed => simp only [missed, flushEncoded_eq, ← Vector.map_set]; apply deferred_eq
      | lengthCode sym hs =>
        simp only
        cases hl : Lz77.prefixValue sym (Nat.lt_of_lt_of_le hs (by decide)) rr with
        | error e => rfl
        | ok lr =>
          obtain ⟨len,r2⟩ := lr
          simp only
          cases hd : g.dist.decodeSymbol r2 with
          | error e => rfl
          | ok dr =>
            obtain ⟨d,r3⟩ := dr
            simp only
            cases hv : Lz77.prefixValue d.val d.isLt r3 with
            | error e => rfl
            | ok er =>
              obtain ⟨plane,r4⟩ := er
              simp only
              repeat' first | rfl | (rw [WordCopy.copy_eq, copy_map, WordCopy.copy_eq]; apply deferred_eq) | split
termination_by n-pos
decreasing_by all_goals omega

end LeanWebP.GreenFuseCopy
