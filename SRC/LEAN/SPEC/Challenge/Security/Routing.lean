import Challenge.Definitions.LeanWebPSpec.SPECS_FOR_HUMANS.Security.Routing

namespace LeanWebPProofs

/-- Decoding refuses a file with an error that may be passed to another decoder (exit status 3 of `webp-verify`) only when the file is a RIFF/WEBP container whose first chunk is a lossy VP8 chunk. Every other refusal, including one of bytes that are not a RIFF/WEBP container at all, must not be routed onward. -/
theorem routable_only_for_lossy : LeanWebPSpec.routable_only_for_lossy := sorry

end LeanWebPProofs
