/-
Top level: bytes in, `Image` or `DecodeError` out.

The shape of this file is the proof of property 4. `decode` can only reach
`decodeBody` by way of `Header.checkSize`, which hands back the bound as a
proof; `decodeBody` takes that proof as an argument. There is no path that
allocates a pixel buffer and checks the size afterwards, because such a path
would not typecheck.
-/
import LeanWebP.Decoder.Limits
import LeanWebP.Decoder.Riff
import LeanWebP.Spec.Image

namespace LeanWebP

open LeanWebP.Spec

/-- Parse the VP8L header out of a located chunk.

The header is exactly 8 + 32 bits: a signature byte, then 14-bit `width - 1`,
14-bit `height - 1`, a 1-bit alpha hint and a 3-bit version, LSB first
(RFC 9649 §3). Because those 32 bits are byte-aligned and fixed-width, no general
bit reader is needed here. -/
def parseHeader (b : ByteArray) (c : Riff.Chunk b) : Except ClosedError Header := do
  if hlen : c.length < 5 then
    throw ClosedError.truncated
  else
    have hsig : c.offset < b.size := by have := c.inRange; omega
    let sig := b[c.offset]'hsig
    if sig != vp8lSignature then
      throw ClosedError.badVp8lSignature
    let some bits := Riff.readU32LE b (c.offset + 1) | throw ClosedError.truncated
    let version := ((bits >>> 29) &&& 7).toNat
    if version != supportedVersion then
      throw (ClosedError.unsupportedVersion version)
    return {
      width  := (bits &&& 0x3FFF).toNat + 1
      height := ((bits >>> 14) &&& 0x3FFF).toNat + 1
      hasAlphaHint := ((bits >>> 28) &&& 1) == 1
    }

/-- Decode the entropy-coded body into pixels.

Takes the size bound as an argument: this is where allocation happens, and it
cannot be called without the check having passed.

Days 3-6: bit reader, prefix codes, LZ77, colour cache, transforms. -/
def decodeBody (cfg : Config) (hdr : Header)
    (_hsize : hdr.pixelCount ≤ cfg.maxPixels)
    (b : ByteArray) (_c : Riff.Chunk b) : Except ClosedError Image :=
  .error (ClosedError.notImplemented "VP8L entropy decoding")

/-- Read the header only. Used by `webp-verify info`, and by callers that want
dimensions before deciding whether to decode. -/
def inspect (b : ByteArray) : Except DecodeError Header := do
  let c ← Riff.parse b
  (parseHeader b c).mapError ClosedError.toError

/-- Decode a WebP lossless file. -/
def decode (cfg : Config) (b : ByteArray) : Except DecodeError Image := do
  -- `Riff.parse` is the only step that may produce a routable error; everything
  -- after it is `ClosedError` by type, and is widened here.
  let c ← Riff.parse b
  let hdr ← (parseHeader b c).mapError ClosedError.toError
  let ⟨hsize⟩ ← (hdr.checkSize cfg).mapError ClosedError.toError
  (decodeBody cfg hdr hsize b c).mapError ClosedError.toError

end LeanWebP
