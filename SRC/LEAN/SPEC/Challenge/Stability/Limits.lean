import Challenge.Definitions.LeanWebPSpec.SPECS_FOR_HUMANS.Stability.Limits

namespace LeanWebPProofs

/-- An image with more pixels than the configured limit (64 million by default) is refused with a "too large" error that gives its pixel count. This holds for the size check itself and for decoding as a whole: whenever a file's header can be read and declares too many pixels, decoding returns exactly that error. -/
theorem oversized_images_refused : LeanWebPSpec.oversized_images_refused := sorry

/-- Decoding gives an answer, an image or an error, for every file and every setting. On its own this statement is trivially true; that decoding always finishes comes from Lean accepting each decoder function only after checking that it ends. -/
theorem decode_total : LeanWebPSpec.decode_total := sorry

end LeanWebPProofs
