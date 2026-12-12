/-
Header facts: the fields read from the VP8L header, the decoded image's agreement
with it, and the size check passing everything within the limit.
-/
import CODE.LeanWebP.Decoder.Decode
import SPEC.LeanWebPSpec.SPECS_FOR_HUMANS.Correctness.Header

namespace LeanWebPProofs

open LeanWebP

theorem parseHeader_fields : LeanWebPSpec.parseHeader_fields := by
  intro b c hdr h
  unfold parseHeader at h
  split at h
  · cases h
  rename_i hlen
  simp only [bind, Except.bind] at h
  split at h
  · cases h
  rename_i hsig
  cases hb : Riff.readU32LE b (c.offset + 1) with
  | none => simp [hb, throw, throwThe, MonadExceptOf.throw] at h
  | some bits =>
  simp only [hb] at h
  by_cases hv : ((bits >>> 29) &&& 7).toNat = Spec.supportedVersion
  · simp [hv, pure, Except.pure] at h
    subst h
    refine ⟨by omega, ?_, bits, rfl, rfl, rfl, rfl, hv⟩
    have hsig' : c.offset < b.size := by have := c.inRange; omega
    rw [getElem?_pos b c.offset hsig']
    simpa using hsig
  · have hv' : ¬(bits.toNat >>> 29 &&& 7 = Spec.supportedVersion) := by simpa using hv
    simp [hv', throw, throwThe, MonadExceptOf.throw] at h

/-- What a successful decode went through: the located header, the size check
passing, and the image data decoder. -/
theorem decode_ok {cfg : Config} {b : ByteArray} {img : Image}
    (h : decode cfg b = .ok img) :
    ∃ (c : Riff.Chunk b) (hdr : Header) (hsize : hdr.pixelCount ≤ cfg.maxPixels),
      locateHeader b = .ok (c, hdr) ∧ Fast.decodeBody cfg hdr hsize b c = .ok img := by
  unfold decode at h
  cases hl : locateHeader b with
  | error e => simp [hl, bind, Except.bind] at h
  | ok ch =>
  obtain ⟨c, hdr⟩ := ch
  cases hs : hdr.checkSize cfg with
  | error x => simp [hl, hs, bind, Except.bind, Except.mapError] at h
  | ok hsz =>
  obtain ⟨hsize⟩ := hsz
  cases hb : Fast.decodeBody cfg hdr hsize b c with
  | error x => simp [hl, hs, hb, bind, Except.bind, Except.mapError] at h
  | ok img' =>
      simp [hl, hs, hb, bind, Except.bind, Except.mapError] at h
      subst h
      exact ⟨c, hdr, hsize, rfl, hb⟩

theorem decode_matches_header : LeanWebPSpec.decode_matches_header := by
  intro cfg b img h
  obtain ⟨c, hdr, hsize, hl, hb⟩ := decode_ok h
  have hwh : img.width = hdr.width ∧ img.height = hdr.height := by
    unfold Fast.decodeBody at hb
    split at hb
    · simp only [bind, Except.bind] at hb
      split at hb
      · cases hb
      · simp only [pure, Except.pure, Except.ok.injEq] at hb
        subst hb
        exact ⟨rfl, rfl⟩
    · cases hb
  refine ⟨hdr, by simp [inspect, hl, Except.map], hwh.1, hwh.2, ?_⟩
  simp only [Image.pixelCount, hwh.1, hwh.2]
  exact hsize

theorem size_check_transparent_within_limit :
    LeanWebPSpec.size_check_transparent_within_limit := by
  refine ⟨?_, ?_⟩
  · intro hdr cfg h
    simp [Header.checkSize, h]
  · intro cfg b c hdr hl h
    have hs : hdr.checkSize cfg = .ok ⟨h⟩ := by simp [Header.checkSize, h]
    simp [decode, hl, hs, bind, Except.bind, Except.mapError]

end LeanWebPProofs
