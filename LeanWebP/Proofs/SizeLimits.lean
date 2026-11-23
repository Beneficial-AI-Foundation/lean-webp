/-
Property 4: oversized images are refused before any pixel buffer is allocated.

The structural half of this property is already done, and it is the half that
matters. `Header` carries dimensions and no buffer. `decodeBody` -- the only
function that allocates -- takes `hdr.pixelCount ≤ cfg.maxPixels` as an
argument. `Header.checkSize` is the only thing that produces that argument. So a
"allocate first, validate second" ordering is not a bug this code can have; it is
a program that does not typecheck.

What is left to prove is that `decode` actually composes those pieces the way it
appears to, and reports the right error when the check fails.
-/
import LeanWebP.Decoder.Decode

namespace LeanWebP.Proofs

open LeanWebP

/-- The gate itself: an over-limit header is refused with the right error.
Already proved in `Decoder/Limits.lean`; re-exported here so property 4 can be
read in one place. -/
theorem checkSize_rejects (hdr : Header) (cfg : Config)
    (h : cfg.maxPixels < hdr.pixelCount) :
    hdr.checkSize cfg = .error (.tooLarge hdr.pixelCount) :=
  Header.checkSize_rejects_oversize hdr cfg h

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

/-- The limit is a bound on pixels, and the default is 64 MP. A buffer of that
many 32-bit pixels is 256 MB, which is the number the configuration is really
choosing; `docs/DESIGN.md` explains why callers processing untrusted uploads
should set it far lower. -/
example : ({} : Config).maxPixels = 64 * 1024 * 1024 := rfl

end LeanWebP.Proofs
