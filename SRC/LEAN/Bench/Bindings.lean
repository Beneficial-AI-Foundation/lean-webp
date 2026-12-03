import CODE.LeanWebP.Decoder.Decode

open LeanWebP

@[export bench_decode_head]
def benchDecodeHead (bytes : ByteArray) := LeanWebP.decode {} bytes

@[export bench_decode_frozen]
def benchDecodeFrozen (bytes : ByteArray) := LeanWebP.decodeRef {} bytes

@[export bench_width]
def benchWidth (img : Image) := img.width.toUSize

@[export bench_height]
def benchHeight (img : Image) := img.height.toUSize

@[export bench_pixel]
def benchPixel (img : Image) (i : USize) : UInt32 := img.pixels.toArray[i.toNat]!
