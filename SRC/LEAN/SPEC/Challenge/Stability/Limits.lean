import Challenge.Definitions.LeanWebPSpec.SPECS_FOR_HUMANS.Stability.Limits

namespace LeanWebPProofs

/-- An image with more pixels than the configured limit (by default 64 × 1024 × 1024 = 67,108,864 pixels) is refused with a "too large" error that gives its pixel count. This holds for the size check itself and for decoding as a whole: whenever a file's header can be read and declares too many pixels, decoding returns exactly that error. -/
theorem oversized_images_refused : LeanWebPSpec.oversized_images_refused := sorry

end LeanWebPProofs
