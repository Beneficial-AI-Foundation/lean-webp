import Challenge.Definitions.LeanWebPSpec.SPECS_FOR_HUMANS.Correctness.Header

namespace LeanWebPProofs

/-- The decoder accepts a VP8L header only when its chunk is at least 5 bytes long and starts with the signature byte 0x2F. The width and height it reports are 1 plus the 14-bit fields at bits 0-13 and 14-27 of the little-endian 32-bit word that follows, its alpha hint is bit 28, and the version in bits 29-31 is 0. -/
theorem parseHeader_fields : LeanWebPSpec.parseHeader_fields := sorry

/-- A successfully decoded image has exactly the width and height its file's header declares (what `webp-verify info` reports), and no more pixels than the configured limit. -/
theorem decode_matches_header : LeanWebPSpec.decode_matches_header := sorry

/-- The size limit refuses only images over the limit: an image within the limit passes the size check, and decoding it returns exactly what decoding the image data returns. -/
theorem size_check_transparent_within_limit : LeanWebPSpec.size_check_transparent_within_limit := sorry

end LeanWebPProofs
