/-
PNG (RGBA, 8 bits per channel) output for the `webp-verify` command.

Written without a compression library: the image data is a zlib stream of
*stored* (uncompressed) deflate blocks, which every PNG reader accepts. The file
is therefore about as large as the PAM output. Pixels are not premultiplied, as
in PAM and in libwebp's output.

Not part of the decoder: nothing `decode` or `inspect` runs depends on it.
-/
import CODE.LeanWebP.Spec.Image

namespace LeanWebP.Png

/-- The CRC-32 table (polynomial 0xEDB88320) PNG uses for its chunk checksums. -/
def crcTable : Array UInt32 := Id.run do
  let mut table := Array.mkEmpty 256
  for n in [0:256] do
    let mut c := n.toUInt32
    for _ in [0:8] do
      c := if c &&& 1 == 1 then (0xEDB88320 : UInt32) ^^^ (c >>> 1) else c >>> 1
    table := table.push c
  return table

/-- CRC-32 of `bytes`, as PNG computes it over a chunk's type and data. -/
def crc32 (bytes : ByteArray) : UInt32 := Id.run do
  let table := crcTable
  let mut c : UInt32 := 0xFFFFFFFF
  for b in bytes do
    c := (table[((c ^^^ b.toUInt32) &&& 0xFF).toNat]?.getD 0) ^^^ (c >>> 8)
  return c ^^^ 0xFFFFFFFF

/-- Adler-32 of `bytes`, the checksum that ends a zlib stream. -/
def adler32 (bytes : ByteArray) : UInt32 := Id.run do
  let mut a : UInt32 := 1
  let mut b : UInt32 := 0
  for x in bytes do
    a := (a + x.toUInt32) % 65521
    b := (b + a) % 65521
  return (b <<< 16) ||| a

/-- Append `v` as four bytes, most significant first. -/
def pushU32BE (out : ByteArray) (v : UInt32) : ByteArray :=
  out |>.push (v >>> 24).toUInt8 |>.push (v >>> 16).toUInt8 |>.push (v >>> 8).toUInt8
    |>.push v.toUInt8

/-- Append a chunk: data length, type, data, then the CRC of type and data. -/
def pushChunk (out : ByteArray) (type : String) (data : ByteArray) : ByteArray :=
  let body := type.toUTF8 ++ data
  pushU32BE (pushU32BE out data.size.toUInt32 ++ body) (crc32 body)

/-- Largest payload of one stored deflate block. -/
def storedMax : Nat := 65535

/-- A zlib stream holding `raw` in stored deflate blocks. -/
def zlibStored (raw : ByteArray) : ByteArray := Id.run do
  -- 0x78 0x01: deflate, 32 KiB window, no preset dictionary; (0x78 * 256 + 0x01) % 31 = 0.
  let mut out := ByteArray.emptyWithCapacity (raw.size + raw.size / storedMax * 5 + 16)
  out := out.push 0x78 |>.push 0x01
  let blocks := max 1 ((raw.size + storedMax - 1) / storedMax)
  for k in [0:blocks] do
    let start := k * storedMax
    let stop := min raw.size (start + storedMax)
    let len := (stop - start).toUInt16
    let final : UInt8 := if k + 1 == blocks then 1 else 0
    out := out.push final
      |>.push len.toUInt8 |>.push (len >>> 8).toUInt8
      |>.push (~~~len).toUInt8 |>.push ((~~~len) >>> 8).toUInt8
    out := out ++ raw.extract start stop
  return pushU32BE out (adler32 raw)

/-- The image as PNG scanlines: each row is filter type 0 (none) and then its RGBA bytes. -/
def scanlines (img : Image) : ByteArray := Id.run do
  let mut out := ByteArray.emptyWithCapacity ((img.width * 4 + 1) * img.height)
  let mut column := 0
  for argb in img.pixels.toArray do
    if column == 0 then out := out.push 0
    out := out
      |>.push (((argb >>> 16) &&& 0xFF).toUInt8)
      |>.push (((argb >>> 8) &&& 0xFF).toUInt8)
      |>.push ((argb &&& 0xFF).toUInt8)
      |>.push (((argb >>> 24) &&& 0xFF).toUInt8)
    column := if column + 1 == img.width then 0 else column + 1
  return out

end LeanWebP.Png

namespace LeanWebP

/-- Serialise an image as PNG: 8-bit RGBA (colour type 6), not interlaced, stored deflate. -/
def toPng (img : Image) : ByteArray :=
  let signature := ByteArray.mk #[0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]
  -- IHDR: width, height, bit depth 8, colour type 6 (RGBA), compression 0, filter 0, interlace 0.
  let ihdr := (Png.pushU32BE (Png.pushU32BE .empty img.width.toUInt32) img.height.toUInt32)
    |>.push 8 |>.push 6 |>.push 0 |>.push 0 |>.push 0
  let out := Png.pushChunk signature "IHDR" ihdr
  let out := Png.pushChunk out "IDAT" (Png.zlibStored (Png.scanlines img))
  Png.pushChunk out "IEND" .empty

end LeanWebP
