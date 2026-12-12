/-
Routing: only a lossy VP8 container is refused with a routable error.

Every error raised after the container is parsed is a `ClosedError`, whose
disposition is `rejected` by its type, so only `Riff.parse` can produce a routable
error, and it does so in exactly one place: after reading the RIFF, WEBP and
`VP8 ` tags.
-/
import CODE.LeanWebP.Decoder.Decode
import SPEC.LeanWebPSpec.SPECS_FOR_HUMANS.Security.Routing

namespace LeanWebPProofs

open LeanWebP

/-- The container parser gives a routable error only after reading the RIFF, WEBP
and `VP8 ` tags. -/
theorem riff_parse_routable {b : ByteArray} {e : DecodeError}
    (h : Riff.parse b = .error e) (hd : e.disposition = .notLossless) :
    Riff.tagAt b 0 = some Spec.ccRIFF ∧ Riff.tagAt b 8 = some Spec.ccWEBP ∧
      Riff.tagAt b 12 = some Spec.ccVP8 := by
  unfold Riff.parse at h
  simp only [Riff.riffTagOffset, Riff.webpTagOffset, Riff.firstChunkOffset] at h
  cases h0 : Riff.tagAt b 0 with
  | none => simp [h0, throw, throwThe, MonadExceptOf.throw] at h; subst h; simp [DecodeError.disposition] at hd
  | some t0 =>
  by_cases e0 : t0 = Spec.ccRIFF
  case neg =>
    simp [h0, e0, bne, bind, Except.bind, throw, throwThe, MonadExceptOf.throw] at h
    subst h; simp [DecodeError.disposition] at hd
  subst e0
  cases h8 : Riff.tagAt b 8 with
  | none => simp [h0, h8, throw, throwThe, MonadExceptOf.throw] at h; subst h; simp [DecodeError.disposition] at hd
  | some t8 =>
  by_cases e8 : t8 = Spec.ccWEBP
  case neg =>
    simp [h0, h8, e8, bne, bind, Except.bind, throw, throwThe, MonadExceptOf.throw] at h
    subst h; simp [DecodeError.disposition] at hd
  subst e8
  cases h12 : Riff.tagAt b 12 with
  | none => simp [h0, h8, h12, throw, throwThe, MonadExceptOf.throw] at h; subst h; simp [DecodeError.disposition] at hd
  | some t12 =>
  by_cases e12 : t12 = Spec.ccVP8
  case pos => subst e12; exact ⟨rfl, rfl, rfl⟩
  exfalso
  simp [h0, h8, h12, e12, bne, bind, Except.bind, throw, throwThe, MonadExceptOf.throw, pure, Except.pure] at h
  by_cases ex : t12 = Spec.ccVP8X
  · simp [ex] at h; subst h; simp [DecodeError.disposition] at hd
  by_cases el : t12 = Spec.ccVP8L
  · subst el
    simp only [ex, ↓reduceIte] at h
    cases hr : Riff.readU32LE b 16 with
    | none => rw [hr] at h; cases h; simp [DecodeError.disposition] at hd
    | some raw =>
      rw [hr] at h
      by_cases hf : 20 + raw.toNat > b.size
      · simp only [hf, ↓reduceDIte] at h; cases h; simp [DecodeError.disposition] at hd
      · simp only [hf, ↓reduceDIte] at h; cases h
  · simp [ex, el] at h; subst h; simp [DecodeError.disposition] at hd

/-- An error widened from a `ClosedError` is never routable. -/
theorem closed_not_routable (x : ClosedError) :
    x.toError.disposition ≠ .notLossless := by
  rw [ClosedError.toError, x.property]; decide

/-- End to end: `decode` refuses with a routable error only for a lossy VP8 container. -/
theorem routable_only_for_lossy : LeanWebPSpec.routable_only_for_lossy := by
  intro cfg b e h hd
  unfold decode locateHeader at h
  cases hp : Riff.parse b with
  | error e' =>
      simp [hp, bind, Except.bind] at h
      subst h
      exact riff_parse_routable hp hd
  | ok c =>
  cases hh : parseHeader b c with
  | error x =>
      simp [hp, hh, bind, Except.bind, Except.mapError] at h
      subst h
      exact absurd hd (closed_not_routable x)
  | ok hdr =>
  cases hs : hdr.checkSize cfg with
  | error x =>
      simp [hp, hh, hs, bind, Except.bind, Except.mapError, pure, Except.pure] at h
      subst h
      exact absurd hd (closed_not_routable x)
  | ok hsz =>
  obtain ⟨hsize⟩ := hsz
  cases hb : Fast.decodeBody cfg hdr hsize b c with
  | error x =>
      simp [hp, hh, hs, hb, bind, Except.bind, Except.mapError, pure, Except.pure] at h
      subst h
      exact absurd hd (closed_not_routable x)
  | ok img =>
      simp [hp, hh, hs, hb, bind, Except.bind, Except.mapError, pure, Except.pure] at h

end LeanWebPProofs
