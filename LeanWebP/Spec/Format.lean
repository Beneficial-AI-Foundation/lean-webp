/-
WHAT the WebP lossless format is, as rules.

Part of the human-reviewed specification (RFC 9649 Section 3). This file states
structure and constants; it deliberately contains no decoding code. Reviewers
should be able to check these against the RFC without reading the decoder.
-/

namespace LeanWebP.Spec

/-- The four-character code of a RIFF chunk, as raw bytes. -/
abbrev FourCC := UInt8 × UInt8 × UInt8 × UInt8

def fourCC (s : String) : FourCC :=
  match s.toUTF8.toList with
  | [a, b, c, d] => (a, b, c, d)
  | _            => (0, 0, 0, 0)   -- only ever applied to 4-character literals below

def ccRIFF : FourCC := fourCC "RIFF"
def ccWEBP : FourCC := fourCC "WEBP"
def ccVP8L : FourCC := fourCC "VP8L"
def ccVP8  : FourCC := fourCC "VP8 "
def ccVP8X : FourCC := fourCC "VP8X"

/-- Byte that opens every VP8L bitstream (RFC 9649 §3). -/
def vp8lSignature : UInt8 := 0x2F

/-- Dimensions are stored as 14-bit `value - 1` fields, so each side is 1 .. 2^14. -/
def dimensionBits : Nat := 14
def maxDimension : Nat := 2 ^ dimensionBits   -- 16384

/-- Only version 0 is defined. Anything else must be refused. -/
def supportedVersion : Nat := 0

/-- The four transforms, each permitted at most once per stream, applied in the
reverse of the order they are read. -/
inductive Transform where
  | predictor
  | colorTransform
  | subtractGreen
  | colorIndexing
  deriving Repr, DecidableEq, Inhabited

/-- Wire encoding of the transform type field (2 bits). -/
def Transform.code : Transform → Nat
  | predictor      => 0
  | colorTransform => 1
  | subtractGreen  => 2
  | colorIndexing  => 3

/-- A transform list is well-formed when no transform repeats. -/
def validTransforms (ts : List Transform) : Prop := ts.Nodup

/-- Number of prefix codes in one meta prefix code group: green+length+cache,
red, blue, alpha, distance. -/
def codesPerGroup : Nat := 5

/-- Literal, length and distance alphabet sizes (RFC 9649 §3). -/
def numLiteralCodes  : Nat := 256
def numLengthCodes   : Nat := 24
def numDistanceCodes : Nat := 40

/-- The colour cache is 1..11 bits when present. -/
def minCacheBits : Nat := 1
def maxCacheBits : Nat := 11

/-- Backward-reference distances below this are remapped through the 120-entry
short-distance table rather than taken literally. -/
def distanceMapSize : Nat := 120

/-- Shortest and longest backward-reference copy lengths. -/
def minCopyLength : Nat := 1

end LeanWebP.Spec
