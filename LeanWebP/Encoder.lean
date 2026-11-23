/-
A deliberately minimal WebP lossless encoder.

Its purpose is property 5 -- that decoding inverts encoding -- and testing. It is
not a competitive encoder and does not try to be: it compresses nothing, emitting
a fixed 8-bit code per channel per pixel, so its output is larger than the input.

The subset it emits, which is exactly what the round-trip property covers:

* no transforms, no colour cache, no meta prefix codes;
* the green, red, blue and alpha codes assign length 8 to all 256 literal values,
  which is a complete code (`256 * 2^(15-8) = 2^15`) under which symbol `s` has
  code value `s`;
* the distance code is the degenerate single-symbol form, since no backward
  reference is ever emitted.

Output is checked against `dwebp` as well as against this decoder, so the encoder
is held to the format rather than merely to agreement with its own reader.
-/
import LeanWebP.Spec.Image
import LeanWebP.Spec.Format

namespace LeanWebP

/-- Accumulates bits least-significant-first within each byte, matching
`BitReader`. -/
structure BitWriter where
  /-- Completed bytes, in order. -/
  bytes : ByteArray
  /-- The byte being filled. -/
  pending : UInt8
  /-- How many bits of `pending` are used, always 0..7. -/
  used : Nat

namespace BitWriter

def empty : BitWriter := { bytes := ByteArray.empty, pending := 0, used := 0 }

/-- Append one bit. -/
def writeBit (w : BitWriter) (bit : Bool) : BitWriter :=
  let pending := if bit then w.pending ||| (1 <<< UInt8.ofNat w.used) else w.pending
  if w.used + 1 == 8 then
    { bytes := w.bytes.push pending, pending := 0, used := 0 }
  else
    { w with pending := pending, used := w.used + 1 }

/-- Append `count` bits of `value`, least significant first. This is the order
`BitReader.readBits` consumes them in. -/
def writeBits (w : BitWriter) (value : Nat) : (count : Nat) → BitWriter
  | 0 => w
  | n + 1 => (w.writeBit (value % 2 == 1)).writeBits (value / 2) n

/-- Append `count` bits of `value`, **most significant first**.

Prefix codes are read most-significant-bit first -- the decoder shifts the
accumulated code left and adds each new bit at the bottom -- so a code value must
be emitted in this order, not `writeBits`'s. -/
def writeCode (w : BitWriter) (value : Nat) : (count : Nat) → BitWriter
  | 0 => w
  | n + 1 => (w.writeBit ((value / 2 ^ n) % 2 == 1)).writeCode value n

/-- Flush any partial byte. -/
def finish (w : BitWriter) : ByteArray :=
  if w.used == 0 then w.bytes else w.bytes.push w.pending

end BitWriter

namespace Encoder

open LeanWebP.Spec

/-- The code-length code used for every channel: length 1 for symbols 8 and 16,
nothing else. Canonically that gives symbol 8 the code `0` and symbol 16 the code
`1`, both one bit.

Symbol 8 sets a literal code length of 8; symbol 16 repeats the previous length.
Together they describe "all 256 literals have length 8" in 44 steps. -/
def writeCodeLengthCode (w : BitWriter) : BitWriter :=
  -- Twelve entries, so the prescribed order reaches slot 8 (index 11); slot 16 is
  -- at index 8. Everything else is zero.
  let w := w.writeBits 0 1          -- normal form, not simple
  let w := w.writeBits 8 4          -- 12 code lengths = 8 + 4
  let order : List Nat := [0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1]
  order.foldl (fun w len => w.writeBits len 3) w

/-- Describe "the 256 literal values all have length 8" using that code.

One literal length, then 43 repeat runs covering symbols 1..255: forty-two runs
of six and one of three. That is 44 steps in total, which is what `max_symbol`
is set to, so the decoder stops there and leaves the remaining alphabet at zero. -/
def writeLiteralLengths (w : BitWriter) : BitWriter :=
  let w := w.writeBits 1 1          -- max_symbol is given
  let w := w.writeBits 2 3          -- field width 2 + 2*2 = 6 bits
  let w := w.writeBits 42 6         -- max_symbol = 2 + 42 = 44 steps
  -- symbol 0: a literal length of 8, written as code-length symbol 8 (code `0`)
  let w := w.writeCode 0 1
  -- 42 runs of 6, then one run of 3, via code-length symbol 16 (code `1`)
  let w := (List.replicate 42 ()).foldl
    (fun w _ => ((w.writeCode 1 1).writeBits 3 2)) w
  ((w.writeCode 1 1).writeBits 0 2)

/-- A channel's prefix code: all 256 literals at length 8. -/
def writeLiteralCode (w : BitWriter) : BitWriter :=
  writeLiteralLengths (writeCodeLengthCode w)

/-- The distance code: the simple one-symbol form, since no backward reference is
ever emitted. Four bits. -/
def writeDistanceCode (w : BitWriter) : BitWriter :=
  let w := w.writeBits 1 1          -- simple form
  let w := w.writeBits 0 1          -- one symbol
  let w := w.writeBits 0 1          -- given in one bit
  w.writeBits 0 1                   -- symbol 0

/-- One pixel: green, red, blue, alpha, each as an 8-bit code. The channel order
matches the decoder's, which matches the reference's. -/
def writePixel (w : BitWriter) (argb : UInt32) : BitWriter :=
  let w := w.writeCode ((argb >>> 8) &&& 0xff).toNat 8
  let w := w.writeCode ((argb >>> 16) &&& 0xff).toNat 8
  let w := w.writeCode (argb &&& 0xff).toNat 8
  w.writeCode ((argb >>> 24) &&& 0xff).toNat 8

/-- The VP8L bitstream, after the 5-byte header. -/
def writeStream (img : Image) : ByteArray :=
  let w := BitWriter.empty
  let w := w.writeBits 0 1          -- no transforms
  let w := w.writeBits 0 1          -- no colour cache
  let w := w.writeBits 0 1          -- no meta prefix codes
  let w := writeLiteralCode w       -- green
  let w := writeLiteralCode w       -- red
  let w := writeLiteralCode w       -- blue
  let w := writeLiteralCode w       -- alpha
  let w := writeDistanceCode w
  let w := img.pixels.toArray.foldl (fun w px => writePixel w px) w
  w.finish

/-- Little-endian 32-bit field. -/
private def u32 (v : Nat) : ByteArray :=
  ByteArray.empty
    |>.push (UInt8.ofNat (v % 256))
    |>.push (UInt8.ofNat (v / 256 % 256))
    |>.push (UInt8.ofNat (v / 65536 % 256))
    |>.push (UInt8.ofNat (v / 16777216 % 256))

/-- Encode an image as a WebP lossless file.

Dimensions outside 1 .. 2^14 cannot be represented by the format; they are
clamped into range rather than producing a file that claims a size it does not
have. The round-trip property is stated only for images already in range. -/
def encode (img : Image) : ByteArray :=
  let w := min (max img.width 1) maxDimension
  let h := min (max img.height 1) maxDimension
  let header := (w - 1) + (h - 1) * 2 ^ 14          -- alpha hint 0, version 0
  let payload :=
    (ByteArray.empty.push vp8lSignature ++ u32 header) ++ writeStream img
  let padded := if payload.size % 2 == 1 then payload.push 0 else payload
  let chunk := "VP8L".toUTF8 ++ u32 payload.size ++ padded
  "RIFF".toUTF8 ++ u32 (4 + chunk.size) ++ "WEBP".toUTF8 ++ chunk

end Encoder
end LeanWebP
