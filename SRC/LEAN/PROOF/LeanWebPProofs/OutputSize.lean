/-
Property 3: the decoded buffer has exactly `width * height` pixels.

True by construction: `Image.pixels : Vector UInt32 (width * height)` carries the
length in its type, so a mismatch is not expressible and the theorem closes by
`rfl`. Stated for the record, and so that the claim can be cited from one place.

This is a genuine guarantee -- a decoder that returned a short buffer and a long
width is a classic source of downstream overreads, and that cannot happen here --
but it is earned by the data structure, not by an argument. `docs/PROOFS.md` says
so, and the write-up should too.
-/
import CODE.LeanWebP.Decoder.Decode
import SPEC.LeanWebPSpec.SPECS_FOR_HUMANS.Stability.Bounds

namespace LeanWebPProofs

open LeanWebP

/-- Any `Image` at all has a buffer of exactly `width * height`. -/
theorem image_size (img : Image) : img.pixels.toArray.size = img.width * img.height :=
  img.pixels.size_toArray

/-- In particular, a successfully decoded image does. -/
theorem decode_output_size {cfg : Config} {b : ByteArray} {img : Image}
    (_h : decode cfg b = .ok img) :
    img.pixels.toArray.size = img.width * img.height := image_size img

/-- And its buffer length agrees with the pixel count reported to callers. -/
theorem decode_pixelCount {cfg : Config} {b : ByteArray} {img : Image}
    (_h : decode cfg b = .ok img) :
    img.pixelCount = img.pixels.toArray.size := (image_size img).symm

/-- The spec: the three facts above, together. -/
theorem image_buffer_size : LeanWebPSpec.image_buffer_size := by
  unfold LeanWebPSpec.image_buffer_size
  refine ⟨image_size, ?_⟩
  intro _cfg _b _img h
  exact ⟨decode_output_size h, decode_pixelCount h⟩

end LeanWebPProofs
