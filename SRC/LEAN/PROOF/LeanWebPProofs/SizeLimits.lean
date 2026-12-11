/-
Property 4: oversized images are refused before any pixel buffer is allocated.

The ordering half of this property holds by construction, and no theorem states
it. `Header` carries dimensions and no buffer. `decodeBody` -- the function that
allocates the image -- takes `hdr.pixelCount ≤ cfg.maxPixels` as an argument, and
`Header.checkSize` is what produces that argument, so `decodeBody` cannot run
before the check. Nothing stops other code from allocating before the check, and
no statement about `decode`'s results could tell such a program apart.

What is left to prove is that `decode` actually composes those pieces the way it
appears to, and reports the right error when the check fails.
-/
import CODE.LeanWebP.Decoder.Decode
import SPEC.LeanWebPSpec.SPECS_FOR_HUMANS.Stability.Limits

namespace LeanWebPProofs

open LeanWebP

/-- End to end: if the header parses and declares more pixels than the limit,
`decode` returns `tooLarge` and nothing else.

**Proved.** `inspect` and `decode` run the same two parsing steps on the same
input, so they agree on the header; `decode` then reaches `checkSize`, which
refuses. This is the part that was *not* structural -- the typing argument shows
no path allocates before checking, but it does not by itself show that `decode`
composes the pieces the way it appears to. -/
theorem decode_rejects_oversize {cfg : Config} {b : ByteArray} {hdr : Header}
    (hparse : inspect b = .ok hdr)
    (hsize : cfg.maxPixels < hdr.pixelCount) :
    decode cfg b = .error (.tooLarge hdr.pixelCount) := by
  unfold inspect at hparse
  unfold decode
  cases hl : locateHeader b with
  | error e =>
      rw [hl] at hparse
      simp [Except.map] at hparse
  | ok located =>
      obtain ⟨c, parsed⟩ := located
      rw [hl] at hparse
      simp only [Except.map, Except.ok.injEq] at hparse
      subst hparse
      simp only [bind, Except.bind, Header.checkSize, Nat.not_le.mpr hsize,
        ClosedError.tooLarge]
      rfl

/-- The spec: the size check refuses an oversized header
(`LeanWebP.Header.checkSize_rejects_oversize`, proved next to `checkSize` in
`CODE/LeanWebP/Decoder/Limits.lean`), and so does `decode` end to end
(`decode_rejects_oversize` above). -/
theorem oversized_images_refused : LeanWebPSpec.oversized_images_refused := by
  unfold LeanWebPSpec.oversized_images_refused
  refine ⟨rfl, LeanWebP.Header.checkSize_rejects_oversize, ?_⟩
  intro _cfg _b _hdr hparse hsize
  exact decode_rejects_oversize hparse hsize

/-- The limit is a bound on pixels, and the default is 64 MP. The pixels are a
`Vector UInt32`, which takes an 8-byte slot per pixel, so a buffer at the limit is
about 512 MiB, which is the number the configuration is really choosing. Callers decoding untrusted uploads may well want it lower. -/
example : ({} : Config).maxPixels = 64 * 1024 * 1024 := rfl

end LeanWebPProofs
