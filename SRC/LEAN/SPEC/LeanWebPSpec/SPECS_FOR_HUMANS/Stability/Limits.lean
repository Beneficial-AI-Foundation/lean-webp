/-
Stability · Limits.

What stops a file from making the decoder use unbounded memory or run forever.
-/
import CODE.LeanWebP.Reference
import CODE.LeanWebP.Decoder.Decode

namespace LeanWebPSpec

open LeanWebP

/--PRIMARY SPEC
An image with more pixels than the configured limit (by default 64 × 1024 × 1024 = 67,108,864
pixels) is refused with a "too large" error that gives its pixel count. This holds for the size
check itself and for decoding as a whole: whenever a file's header can be read and declares too
many pixels, decoding returns exactly that error.
-/
def oversized_images_refused : Prop :=
  ({} : Config).maxPixels = 64 * 1024 * 1024 ∧
  (∀ (hdr : Header) (cfg : Config),
    cfg.maxPixels < hdr.pixelCount →
    hdr.checkSize cfg = .error (ClosedError.tooLarge hdr.pixelCount)) ∧
  (∀ {cfg : Config} {b : ByteArray} {hdr : Header},
    LeanWebP.inspect b = .ok hdr →
    cfg.maxPixels < hdr.pixelCount →
    decode cfg b = .error (.tooLarge hdr.pixelCount))

/--PRIMARY SPEC
Decoding gives an answer, an image or an error, for every file and every setting. On its own this
statement is trivially true; that decoding always finishes comes from Lean accepting each decoder
function only after checking that it ends.
-/
def decode_total : Prop :=
  ∀ (cfg : Config) (b : ByteArray), ∃ r, decode cfg b = r

end LeanWebPSpec
