import CODE.LeanWebP.Reference
import CODE.LeanWebP.Decoder.Fast.Pixels
import CODE.LeanWebP.Decoder.WideSymbol

namespace LeanWebP.Fast.SubimageWord

open LeanWebP.Spec PreparedWord
variable {b : ByteArray}

/-- One token owns one word. The last seven bytes of a chunk use the scalar reader. -/
private inductive Window (r : BitReader b) where
  | short
  | full (fits : Fits r) (word : UInt64) (valid : word = gather r fits)

@[inline] private def load (r : BitReader b) : Window r :=
  if fits : Fits r then .full fits (gather r fits) rfl else .short

@[inline] private def first {m} (pc : PrefixCode m) (r : BitReader b) (w : Window r) :=
  match w with
  | .short => pc.decodeSymbol r
  | .full fits word _ => WideSymbol.resolve pc r fits word 0 (by decide)

private theorem first_eq {m} (pc : PrefixCode m) (r : BitReader b) (w : Window r) :
    first pc r w = pc.decodeSymbol r := by
  cases w with
  | short => rfl
  | full fits word ok => subst word; exact WideSymbol.resolve_eq ..

private theorem sameCursor (base cur : BitReader b) (hr : Fits base)
    (hs : cur.start = base.start) (hl : cur.limit = base.limit)
    (hp : base.pos ≤ cur.pos) (ho : cur.pos - base.pos ≤ 40) :
    WideSymbol.atPos base hr (cur.pos - base.pos) (by omega) = cur := by
  cases base
  cases cur
  simp_all [WideSymbol.atPos, Lookup8.advance]

/-- A singleton keeps the exact reader. A late channel positioned outside the
word resumes scalar decoding at that channel's cursor. -/
@[inline] private def channel {m} (pc : PrefixCode m) (base cur : BitReader b) (w : Window base) :=
  match pc with
  | .single s => Except.ok (s,cur)
  | .canonical .. =>
    match w with
    | .short => pc.decodeSymbol cur
    | .full fits word _ =>
      if h : cur.pos - base.pos ≤ 40 ∧ base.pos ≤ cur.pos ∧
          cur.start = base.start ∧ cur.limit = base.limit then
        WideSymbol.resolve pc base fits word (cur.pos-base.pos) h.1
      else pc.decodeSymbol cur

private theorem channel_eq {m} (pc : PrefixCode m) (base cur : BitReader b) (w : Window base) :
    channel pc base cur w = pc.decodeSymbol cur := by
  cases pc with
  | single => rfl
  | canonical counts syms valid =>
    cases w with
    | short => rfl
    | full fits word ok =>
      subst word
      simp only [channel]
      split
      next h => rw [WideSymbol.resolve_eq, sameCursor base cur fits h.2.2.1 h.2.2.2 h.2.1 h.1]
      next => rfl

/-- The subimage grammar supplies exactly one group. Only the four literal channel
reads change; all cache, LZ and error handling follows the ordinary loop. -/
def loop {n cacheSize : Nat} (width : Nat) (codes : GroupCodes cacheSize)
    (r : BitReader b) (pixels : Vector UInt32 n) (cache : ColorCache cacheSize)
    (pos : Nat) : Except ClosedError (Vector UInt32 n × BitReader b) :=
  if hdone : n ≤ pos then
    .ok (pixels, r)
  else
    have hpos : pos < n := by omega
    let win := load r
    match first codes.green r win with
    | .error e => .error e
    | .ok (greenSym, r₁) =>
        match classifyGreen greenSym with
        | .literal green =>
            match channel codes.red r r₁ win with
            | .error e => .error e
            | .ok (red, r₂) =>
                match channel codes.blue r r₂ win with
                | .error e => .error e
                | .ok (blue, r₃) =>
                    match channel codes.alpha r r₃ win with
                    | .error e => .error e
                    | .ok (alpha, r₄) =>
                        let argb :=
                          (UInt32.ofNat alpha.val <<< 24) |||
                          (UInt32.ofNat red.val <<< 16) |||
                          (green <<< 8) |||
                          UInt32.ofNat blue.val
                        loop width codes r₄ (pixels.set pos argb hpos)
                          (Fast.ColorCache.insert cache argb) (pos + 1)
        | .cacheRef key hkey =>
            let argb := cache.lookup key hkey
            loop width codes r₁ (pixels.set pos argb hpos)
              (Fast.ColorCache.insert cache argb) (pos + 1)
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
                            loop width codes r₄ copied
                              (Fast.Pixels.insertRun cache copied pos len.val hend) (pos + len.val)
                          else
                            .error (ClosedError.invalidReference
                              "a backward reference would copy past the end of the image")
                        else
                          .error (ClosedError.invalidReference
                            "a backward reference points before the start of the image")
termination_by n - pos
decreasing_by all_goals omega

theorem loop_eq_ref {n cs : Nat} (width : Nat) (codes : GroupCodes cs)
    (r : BitReader b) (v : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :
    loop width codes r v cache pos =
      LeanWebP.Pixels.decodePixels width (singleGroup codes) r v cache pos := by
  have select : (singleGroup codes).codesFor width pos = some codes := rfl
  rw [loop, LeanWebP.Pixels.decodePixels]
  simp only [WordCopy.copy_eq]
  split
  · rfl
  · simp only [select, first_eq, channel_eq]
    cases hg : codes.green.decodeSymbol r with
    | error e => rfl
    | ok gr =>
      obtain ⟨g, rr⟩ := gr
      simp only
      cases hc : classifyGreen g with
      | literal green =>
        simp only
        cases hr : codes.red.decodeSymbol rr with
        | error e => rfl
        | ok redR =>
          obtain ⟨red,r2⟩ := redR
          simp only
          cases hb : codes.blue.decodeSymbol r2 with
          | error e => rfl
          | ok blueR =>
            obtain ⟨blue,r3⟩ := blueR
            simp only
            cases ha : codes.alpha.decodeSymbol r3 with
            | error e => rfl
            | ok alphaR =>
              obtain ⟨alpha,r4⟩ := alphaR
              simp only
              rw [Fast.ColorCache.insert_eq_ref]
              apply loop_eq_ref
      | cacheRef key hkey =>
        simp only
        rw [Fast.ColorCache.insert_eq_ref]
        apply loop_eq_ref
      | lengthCode sym hsym =>
        simp only
        cases hl : Lz77.prefixValue sym (Nat.lt_of_lt_of_le hsym (by decide)) rr with
        | error e => rfl
        | ok lenR =>
          obtain ⟨len,r2⟩ := lenR
          simp only
          cases hd : codes.dist.decodeSymbol r2 with
          | error e => rfl
          | ok distR =>
            obtain ⟨distSym,r3⟩ := distR
            simp only
            cases hv : Lz77.prefixValue distSym.val distSym.isLt r3 with
            | error e => rfl
            | ok planeR =>
              obtain ⟨plane,r4⟩ := planeR
              simp only
              repeat' first | rfl | (rw [Fast.Pixels.insertRun_eq_ref]; apply loop_eq_ref) | split
termination_by n-pos
decreasing_by all_goals first | omega | have := len.property; omega

/-- Tiny palettes and tile maps retain the ordinary loop and its setup. -/
def decode {n cs : Nat} (width : Nat) (codes : GroupCodes cs) (r : BitReader b)
    (v : Vector UInt32 n) (cache : ColorCache cs) :=
  if 256 ≤ n then loop width codes r v cache 0
  else Fast.Pixels.decodePixels width (singleGroup codes) r v cache 0

theorem decode_eq_ref {n cs : Nat} (width : Nat) (codes : GroupCodes cs) (r : BitReader b)
    (v : Vector UInt32 n) (cache : ColorCache cs) :
    decode width codes r v cache =
      LeanWebP.Pixels.decodePixels width (singleGroup codes) r v cache 0 := by
  unfold decode
  split <;> first | apply loop_eq_ref | apply Fast.Pixels.decodePixels_eq_ref

end LeanWebP.Fast.SubimageWord
