/-
Security · Routing.

This decoder sits beside another WebP decoder (libwebp) and hands back what it
does not handle. A refusal marked "may be passed to another decoder" is the one
outcome that sends untrusted bytes onward, so it must never be given for a file
that could carry a lossless stream: that would hand a crafted lossless file to the
decoder this one protects.
-/
import CODE.LeanWebP.Decoder.Decode

namespace LeanWebPSpec

open LeanWebP

/--PRIMARY SPEC
Decoding refuses a file with an error that may be passed to another decoder (exit status 3 of
`webp-verify`) only when the file is a RIFF/WEBP container whose first chunk is a lossy VP8 chunk.
Every other refusal, including one of bytes that are not a RIFF/WEBP container at all, must not be
routed onward.
-/
def routable_only_for_lossy : Prop :=
  ∀ (cfg : Config) (b : ByteArray) (e : DecodeError),
    decode cfg b = .error e → e.disposition = .notLossless →
    Riff.tagAt b 0 = some Spec.ccRIFF ∧ Riff.tagAt b 8 = some Spec.ccWEBP ∧
      Riff.tagAt b 12 = some Spec.ccVP8

end LeanWebPSpec
