/-
Typed decode errors.

Every refusal the decoder can produce is one of these constructors. The decoder
never crashes and never returns a partial image: see `docs/PROOFS.md` property 1.
-/

namespace LeanWebP

/-- Why a byte string was refused. -/
inductive DecodeError where
  /-- Input ended in the middle of a field the format requires. -/
  | truncated
  /-- Not a RIFF/WEBP container, or the VP8L signature byte is wrong. -/
  | badSignature
  /-- Well-formed, but outside this decoder's scope (lossy VP8, animation, ...). -/
  | unsupported (what : String)
  /-- Declared dimensions exceed `maxPixels`. Reported before any pixel buffer exists. -/
  | tooLarge (pixels : Nat)
  /-- Prefix code table is malformed: oversubscribed, incomplete, or over-long. -/
  | invalidHuffman (why : String)
  /-- A transform or backward reference points outside the image. -/
  | invalidReference (why : String)
  deriving Repr, DecidableEq, Inhabited

namespace DecodeError

/-- Short machine-readable tag, used as the first field of CLI output. -/
def tag : DecodeError → String
  | truncated          => "truncated"
  | badSignature       => "badSignature"
  | unsupported _      => "unsupported"
  | tooLarge _         => "tooLarge"
  | invalidHuffman _   => "invalidHuffman"
  | invalidReference _ => "invalidReference"

/-- Human-readable explanation. -/
def message : DecodeError → String
  | truncated          => "input ended before the format's required fields"
  | badSignature       => "not a WebP lossless (VP8L) bitstream"
  | unsupported what   => s!"unsupported feature: {what}"
  | tooLarge n         => s!"declared image is {n} pixels, above the configured limit"
  | invalidHuffman why => s!"invalid prefix code: {why}"
  | invalidReference why => s!"invalid backward reference: {why}"

/-- Process exit code. 2 = refused as invalid or malicious, 3 = out of scope. -/
def exitCode : DecodeError → UInt32
  | unsupported _ => 3
  | _             => 2

end DecodeError
end LeanWebP
