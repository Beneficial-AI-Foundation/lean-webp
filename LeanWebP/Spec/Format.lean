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

/-- The short-distance map (libwebp's `kCodeToPlane`).

A short backward reference is encoded as a position relative to the current
pixel rather than as a raw distance, so that neighbours in the row above are
cheap. Each entry packs a row offset in the high nibble and a column offset in
the low nibble, read as `8 - nibble` so it can point left *or right*.

Transcribed from libwebp 1.3.2 `src/dec/vp8l_dec.c`. Checked against that source
by `scripts/check-constants.sh`, because a silent transcription error here would
produce a decoder that is correct on most images and wrong on a few. -/
def codeToPlane : Array Nat :=
  #[0x18, 0x07, 0x17, 0x19, 0x28, 0x06, 0x27, 0x29, 0x16, 0x1a,
    0x26, 0x2a, 0x38, 0x05, 0x37, 0x39, 0x15, 0x1b, 0x36, 0x3a,
    0x25, 0x2b, 0x48, 0x04, 0x47, 0x49, 0x14, 0x1c, 0x35, 0x3b,
    0x46, 0x4a, 0x24, 0x2c, 0x58, 0x45, 0x4b, 0x34, 0x3c, 0x03,
    0x57, 0x59, 0x13, 0x1d, 0x56, 0x5a, 0x23, 0x2d, 0x44, 0x4c,
    0x55, 0x5b, 0x33, 0x3d, 0x68, 0x02, 0x67, 0x69, 0x12, 0x1e,
    0x66, 0x6a, 0x22, 0x2e, 0x54, 0x5c, 0x43, 0x4d, 0x65, 0x6b,
    0x32, 0x3e, 0x78, 0x01, 0x77, 0x79, 0x53, 0x5d, 0x11, 0x1f,
    0x64, 0x6c, 0x42, 0x4e, 0x76, 0x7a, 0x21, 0x2f, 0x75, 0x7b,
    0x31, 0x3f, 0x63, 0x6d, 0x52, 0x5e, 0x00, 0x74, 0x7c, 0x41,
    0x4f, 0x10, 0x20, 0x62, 0x6e, 0x30, 0x73, 0x7d, 0x51, 0x5f,
    0x40, 0x72, 0x7e, 0x61, 0x6f, 0x50, 0x71, 0x7f, 0x60, 0x70]

/-- The map has exactly the number of entries the format defines. Guards against
a transcription that drops or duplicates a row. -/
theorem codeToPlane_size : codeToPlane.size = distanceMapSize := by decide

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
