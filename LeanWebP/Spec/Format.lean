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

/-! ### The code-length code

A prefix code's own code lengths are themselves prefix-coded. All constants below
were read from libwebp 1.3.2 (`src/dec/vp8l_dec.c`, `src/webp/format_constants.h`)
rather than recalled, since a single wrong entry would produce a decoder that
fails only on some inputs. -/

/-- Alphabet of the code-length code: lengths 0..15 plus three repeat codes. -/
def numCodeLengthCodes : Nat := 19

/-- Order in which the code-length code's own lengths appear in the bitstream.
The common lengths come first so a short stream can omit the rest. -/
def codeLengthCodeOrder : Array Nat :=
  #[17, 18, 0, 1, 2, 3, 4, 5, 16, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15]

/-- Symbols below this are literal code lengths; 16, 17 and 18 are repeat codes. -/
def codeLengthLiterals : Nat := 16

/-- Length assumed by "repeat the previous length" before any non-zero length has
been seen. -/
def defaultCodeLength : Nat := 8

/-- The three repeat codes, named for what they do. Modelled as a type rather
than as a pair of lookup tables so that the offsets' positivity -- which the
decoding loop's termination depends on -- is a proved fact rather than an
assumption about array contents. -/
inductive RepeatCode where
  /-- Symbol 16: repeat the previous non-zero length, 3 + read(2) times. -/
  | previous
  /-- Symbol 17: repeat zero, 3 + read(3) times. -/
  | shortZero
  /-- Symbol 18: repeat zero, 11 + read(7) times. -/
  | longZero
  deriving Repr, DecidableEq

namespace RepeatCode

def ofSymbol (code : Nat) : Option RepeatCode :=
  if code == 16 then some .previous
  else if code == 17 then some .shortZero
  else if code == 18 then some .longZero
  else none

/-- Extra bits read after the symbol (libwebp's `kCodeLengthExtraBits`). -/
def extraBits : RepeatCode → Nat
  | previous => 2
  | shortZero => 3
  | longZero => 7

/-- Base repeat count (libwebp's `kCodeLengthRepeatOffsets`). -/
def offset : RepeatCode → Nat
  | previous => 3
  | shortZero => 3
  | longZero => 11

/-- Whether the run repeats the previous length or zero. -/
def repeatsPrevious : RepeatCode → Bool
  | previous => true
  | shortZero => false
  | longZero => false

/-- Every run is at least three long. The code-length loop's measure depends on
this: a zero-length run would not advance the output and the loop would not
terminate. -/
theorem offset_pos (c : RepeatCode) : 0 < c.offset := by cases c <;> decide

end RepeatCode
end LeanWebP.Spec
