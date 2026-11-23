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
import LeanWebP.Decoder.Transforms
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

/-- Read the image body: optional meta prefix codes, then one prefix code group,
then the pixels.

Meta prefix codes may only be declared at the top level; a sub-resolution image
does not read that bit at all, which is why `allowMeta` exists rather than the
bit simply being refused. -/
def decodeBodyWithCache {b : ByteArray} (width height : Nat) (allowMeta : Bool)
    (cacheSize : Nat) (cache : ColorCache cacheSize) (r : BitReader b) :
    Except ClosedError (Vector UInt32 (width * height) × BitReader b) := do
  let r ←
    if allowMeta then do
      let (useMeta, r) ← r.readBits 1
      if useMeta == 1 then
        throw (ClosedError.notImplemented "meta prefix codes (entropy image)")
      else
        pure r
    else
      pure r
  let (codes, r) ← Pixels.readGroupCodes cacheSize r
  Pixels.decodePixels width codes r (Vector.replicate (width * height) 0) cache 0

/-- Read an image stream: the colour cache declaration, then the body.

Used both for the image itself and for the sub-resolution images that the
predictor and colour transforms carry. Transforms are read by the caller, since
only the top level may declare any. -/
def decodeImageStream {b : ByteArray} (width height : Nat) (allowMeta : Bool)
    (r : BitReader b) :
    Except ClosedError (Vector UInt32 (width * height) × BitReader b) := do
  let (useCache, r) ← r.readBits 1
  if useCache == 1 then do
    let (raw, r) ← r.readBits 4
    let bits := raw.toNat
    if hb : 1 ≤ bits ∧ bits ≤ maxCacheBits then
      decodeBodyWithCache width height allowMeta (2 ^ bits)
        (ColorCache.empty bits (Nat.le_trans hb.2 (by decide))) r
    else
      throw (ClosedError.invalidHuffman
        s!"colour cache of {bits} bits is outside the permitted 1..{maxCacheBits}")
  else
    decodeBodyWithCache width height allowMeta 0 ColorCache.absent r

/-- Read the transform list.

At most four transforms may appear and each type at most once, so the loop is
bounded by four with a seen-set rather than needing a measure over the bitstream.
Transforms whose inverse is not implemented are refused by name rather than
skipped: decoding the pixels without undoing a transform would produce a
plausible but wrong image, which is worse than a refusal.

The list is accumulated in reverse reading order, which is the order the
transforms must be undone in. -/
def readTransformList {b : ByteArray} (width height : Nat) (r : BitReader b)
    (fuel seen : Nat) (acc : List Transform) :
    Except ClosedError (List Transform × Nat × BitReader b) :=
  match fuel with
  | 0 => throw (ClosedError.invalidReference "more than four transforms declared")
  | fuel + 1 => do
      let (present, r) ← r.readBits 1
      if present != 1 then
        return (acc, width, r)
      else do
        let (kindBits, r) ← r.readBits 2
        let kind := kindBits.toNat
        if (seen >>> kind) &&& 1 == 1 then
          throw (ClosedError.invalidReference
            s!"{transformName kindBits} transform declared twice")
        else
          let seen := seen ||| (1 <<< kind)
          if kind == 2 then
            readTransformList width height r fuel seen (.subtractGreen :: acc)
          else if kind == 0 || kind == 1 then do
            -- Predictor and colour transforms both carry a sub-resolution image,
            -- one entry per tile, read as a nested image stream.
            let (sizeBits, r) ← r.readBits 3
            let bits := sizeBits.toNat + 2
            let tilesAcross := Transforms.subSampleSize width bits
            let tilesDown := Transforms.subSampleSize height bits
            let (tiles, r) ← decodeImageStream tilesAcross tilesDown false r
            let transform :=
              if kind == 0 then Transform.predictor bits tilesAcross tiles.toArray
              else Transform.crossColor bits tilesAcross tiles.toArray
            readTransformList width height r fuel seen (transform :: acc)
          else do
            -- Colour indexing. Fewer colours means more indices packed per
            -- pixel, which narrows the stored image; this transform restores the
            -- declared width, and any transform read after it works on the
            -- narrowed one.
            let (countBits, r) ← r.readBits 8
            let numColors := countBits.toNat + 1
            let bits :=
              if numColors > 16 then 0
              else if numColors > 4 then 1
              else if numColors > 2 then 2
              else 3
            let paletteBits := 8 / 2 ^ bits
            let (stored, r) ← decodeImageStream numColors 1 false r
            let palette := Transforms.buildPalette paletteBits stored.toArray
            readTransformList (Transforms.subSampleSize width bits) height r fuel seen
              (Transform.colorIndexing bits paletteBits width palette :: acc)

/-- Read the VP8L stream: transforms, then the image, then undo the transforms. -/
def decodeStream {b : ByteArray} (width height : Nat) (hw : 0 < width)
    (r : BitReader b) : Except ClosedError (Vector UInt32 (width * height)) := do
  let (transforms, decodedWidth, r) ← readTransformList width height r 4 0 []
  let (pixels, _) ← decodeImageStream decodedWidth height true r
  let final ← Transforms.applyAll transforms { width := decodedWidth, pixels := pixels }
  if h : final.width = width then
    return cast (by rw [h]) final.pixels
  else
    throw (ClosedError.invalidReference
      "the transform chain did not restore the declared image width")

/-- Decode the entropy-coded body into pixels.

Takes the size bound as an argument: this is where allocation happens, and it
cannot be called without the check having passed. -/
def decodeBody (cfg : Config) (hdr : Header)
    (_hsize : hdr.pixelCount ≤ cfg.maxPixels)
    (b : ByteArray) (c : Riff.Chunk b) : Except ClosedError Image := do
  -- The VP8L header is a signature byte plus exactly 32 bits, so the rest of the
  -- bitstream starts byte-aligned at offset 5.
  if hlen : 5 ≤ c.length then
    -- The width is `value + 1` by construction in `parseHeader`, so this check
    -- cannot fail; it stands in for `Proofs.parseHeader_dimensions`, which is
    -- stated but not yet proved. When that closes, the proof replaces the check.
    if hw : 0 < hdr.width then
      let pixels ← decodeStream hdr.width hdr.height hw (BitReader.ofChunk c 5 hlen)
      return { width := hdr.width, height := hdr.height, pixels := pixels }
    else
      throw (ClosedError.invalidReference "image width is zero")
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
