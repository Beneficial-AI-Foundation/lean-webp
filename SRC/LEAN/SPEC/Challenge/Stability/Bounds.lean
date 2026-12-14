import Challenge.Definitions.LeanWebPSpec.SPECS_FOR_HUMANS.Stability.Bounds

namespace LeanWebPProofs

/-- Every image holds exactly width × height pixels. In particular, an image returned by a successful decode has exactly width × height pixels, and the pixel count it reports is that same number. -/
theorem image_buffer_size : LeanWebPSpec.image_buffer_size := sorry

/-- Whenever the decoder accepts an image's header, the width and height it reports are each between 1 and 16,384 pixels. -/
theorem parseHeader_dimensions : LeanWebPSpec.parseHeader_dimensions := sorry

/-- Every section of a file that the decoder locates lies entirely inside the file: its start plus its length never goes past the end of the file. -/
theorem chunk_in_range : LeanWebPSpec.chunk_in_range := sorry

/-- The colour cache, a small table of recently used colours, is never asked for a slot it does not have: in a cache of 2^bits slots (bits at most 32), the slot chosen for any colour is one of them. -/
theorem hashKey_lt : LeanWebPSpec.hashKey_lt := sorry

end LeanWebPProofs
