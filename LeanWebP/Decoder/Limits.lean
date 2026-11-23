/-
Size limits, enforced before any pixel buffer can exist.

Property 4 is a *typing* obligation, not a runtime check we prove things about:
`Header` carries no buffer, and the body decoder (to be added in Decode.lean)
takes `(h : hdr.pixelCount ≤ cfg.maxPixels)` as an argument. There is therefore
no code path that allocates first and checks later. See docs/PROOFS.md.
-/
import LeanWebP.Error

namespace LeanWebP

/-- Decoder configuration. -/
structure Config where
  /-- Refuse images with more pixels than this. Default 64 MP. -/
  maxPixels : Nat := 64 * 1024 * 1024
  deriving Repr

/-- Parsed VP8L header. Carries dimensions only -- never a buffer. -/
structure Header where
  /-- 1 .. 2^14, stored on the wire as width-1 in 14 bits (RFC 9649 §3). -/
  width  : Nat
  height : Nat
  hasAlphaHint : Bool
  deriving Repr, DecidableEq

namespace Header

def pixelCount (hdr : Header) : Nat := hdr.width * hdr.height

/-- The gate. Returns the bound as a proof when it passes, so the caller can
hand it to the allocating decoder. -/
def checkSize (hdr : Header) (cfg : Config) :
    Except ClosedError (PLift (hdr.pixelCount ≤ cfg.maxPixels)) :=
  if h : hdr.pixelCount ≤ cfg.maxPixels then
    .ok ⟨h⟩
  else
    .error (ClosedError.tooLarge hdr.pixelCount)

theorem checkSize_rejects_oversize (hdr : Header) (cfg : Config)
    (h : cfg.maxPixels < hdr.pixelCount) :
    hdr.checkSize cfg = .error (ClosedError.tooLarge hdr.pixelCount) := by
  simp [checkSize, Nat.not_le.mpr h]

end Header
end LeanWebP
