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
import LeanWebP.Decoder.Pixels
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

/-- Human name for a transform type, for the refusal message. -/
def transformName (code : UInt32) : String :=
  if code == 0 then "predictor"
  else if code == 1 then "colour"
  else if code == 2 then "subtract-green"
  else "colour-indexing"

/-- Read the transform list. v1 refuses any transform rather than skipping it:
the inverse transforms are not implemented, and decoding the pixels without them
would produce a plausible but wrong image. -/
def readTransforms {b : ByteArray} (r : BitReader b) : Except ClosedError (BitReader b) := do
  let (present, r) ← r.readBits 1
  if present == 1 then do
    let (kind, _) ← r.readBits 2
    throw (ClosedError.notImplemented s!"{transformName kind} transform")
  else
    return r

/-- Decode the image body once the colour cache size is known.

`cacheSize` is a runtime value that indexes the cache's type; that is fine, and it
is what makes a cache reference unrepresentable when the stream declares no
cache. -/
def decodeWithCache {b : ByteArray} (width height : Nat) (cacheSize : Nat)
    (cache : ColorCache cacheSize) (r : BitReader b) :
    Except ClosedError (Vector UInt32 (width * height)) := do
  let (useMeta, r) ← r.readBits 1
  if useMeta == 1 then
    throw (ClosedError.notImplemented "meta prefix codes (entropy image)")
  let (codes, r) ← Pixels.readGroupCodes cacheSize r
  let (pixels, _) ← Pixels.decodePixels width codes r
    (Vector.replicate (width * height) 0) cache 0
  return pixels

/-- Read the VP8L stream: transforms, colour cache, prefix codes, then pixels. -/
def decodeStream {b : ByteArray} (width height : Nat) (r : BitReader b) :
    Except ClosedError (Vector UInt32 (width * height)) := do
  let r ← readTransforms r
  let (useCache, r) ← r.readBits 1
  if useCache == 1 then do
    let (raw, r) ← r.readBits 4
    let bits := raw.toNat
    if hb : 1 ≤ bits ∧ bits ≤ maxCacheBits then
      decodeWithCache width height (2 ^ bits)
        (ColorCache.empty bits (Nat.le_trans hb.2 (by decide))) r
    else
      throw (ClosedError.invalidHuffman
        s!"colour cache of {bits} bits is outside the permitted 1..{maxCacheBits}")
  else
    decodeWithCache width height 0 ColorCache.absent r

/-- Decode the entropy-coded body into pixels.

Takes the size bound as an argument: this is where allocation happens, and it
cannot be called without the check having passed. -/
def decodeBody (cfg : Config) (hdr : Header)
    (_hsize : hdr.pixelCount ≤ cfg.maxPixels)
    (b : ByteArray) (c : Riff.Chunk b) : Except ClosedError Image := do
  -- The VP8L header is a signature byte plus exactly 32 bits, so the rest of the
  -- bitstream starts byte-aligned at offset 5.
  if hlen : 5 ≤ c.length then
    let pixels ← decodeStream hdr.width hdr.height (BitReader.ofChunk c 5 hlen)
    return { width := hdr.width, height := hdr.height, pixels := pixels }
  else
    throw ClosedError.truncated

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
