/-
Top level: bytes in, `Image` or `DecodeError` out.

The shape of this file is the proof of property 4. `decode` can only reach
`decodeBody` by way of `Header.checkSize`, which hands back the bound as a
proof; `decodeBody` takes that proof as an argument. There is no path that
allocates a pixel buffer and checks the size afterwards, because such a path
would not typecheck.
-/
import CODE.LeanWebP.Decoder.Limits
import CODE.LeanWebP.Decoder.Riff
import CODE.LeanWebP.Decoder.Pixels
import CODE.LeanWebP.Decoder.Transforms
import CODE.LeanWebP.Spec.Image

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
    -- Masking to 14 bits bounds each field at 16383, so each dimension is
    -- 1 .. 16384 by construction. `maxDimension` is 2^14.
    have mask_le : ∀ x : UInt32, (x &&& 0x3FFF).toNat ≤ 16383 := by
      intro x
      calc (x &&& 0x3FFF).toNat
          = x.toNat &&& (0x3FFF : UInt32).toNat := by simp
        _ ≤ (0x3FFF : UInt32).toNat := Nat.and_le_right
        _ = 16383 := by decide
    return {
      width  := (bits &&& 0x3FFF).toNat + 1
      height := ((bits >>> 14) &&& 0x3FFF).toNat + 1
      hasAlphaHint := ((bits >>> 28) &&& 1) == 1
      hwidth := by
        have := mask_le bits
        simp only [maxDimension, dimensionBits]
        omega
      hheight := by
        have := mask_le (bits >>> 14)
        simp only [maxDimension, dimensionBits]
        omega
    }

/-- Human name for a transform type, for the refusal message. -/
def transformName (code : UInt32) : String :=
  if code == 0 then "predictor"
  else if code == 1 then "colour"
  else if code == 2 then "subtract-green"
  else "colour-indexing"

/-- Read the colour cache declaration and hand its size and storage to `k`.

A continuation rather than a return value because the cache size is a runtime
number that indexes the cache's type; returning it would need a dependent pair,
and every caller immediately uses it anyway. -/
def withColorCache {b : ByteArray} {α : Type} (r : BitReader b)
    (k : (cacheSize : Nat) → ColorCache cacheSize → BitReader b → Except ClosedError α) :
    Except ClosedError α := do
  let (useCache, r) ← r.readBits 1
  if useCache == 1 then do
    let (raw, r) ← r.readBits 4
    let bits := raw.toNat
    if hb : 1 ≤ bits ∧ bits ≤ maxCacheBits then
      k (2 ^ bits) (ColorCache.empty bits (Nat.le_trans hb.2 (by decide))) r
    else
      throw (ClosedError.invalidHuffman
        s!"colour cache of {bits} bits is outside the permitted 1..{maxCacheBits}")
  else
    k 0 ColorCache.absent r

/-- A selector holding a single group, for streams without meta prefix codes. -/
def singleGroup {cacheSize : Nat} (g : GroupCodes cacheSize) : CodeSelector cacheSize :=
  { groups := #[g], entropy := #[], precision := 0, entropyWidth := 0 }

/-- Decode a sub-resolution image stream.

Used for the predictor and colour transform tile images, the colour indexing
palette, and the entropy image itself. Such a stream may declare a colour cache
but never transforms or meta prefix codes, which is why this is a separate
function from the top-level decoder rather than a flag on it -- it also keeps the
two from being mutually recursive. -/
def decodeSubImage {b : ByteArray} (width height : Nat) (r : BitReader b) :
    Except ClosedError (Vector UInt32 (width * height) × BitReader b) :=
  withColorCache r fun cacheSize cache r => do
    let (codes, r) ← Pixels.readGroupCodes cacheSize r
    Pixels.decodePixels width (singleGroup codes) r
      (Vector.replicate (width * height) 0) cache 0

/-- Read `count` prefix code groups, in stream order. -/
def readGroups {b : ByteArray} (cacheSize count : Nat) (r : BitReader b)
    (acc : Array (GroupCodes cacheSize)) :
    Except ClosedError (Array (GroupCodes cacheSize) × BitReader b) :=
  match count with
  | 0 => .ok (acc, r)
  | count + 1 => do
      let (g, r) ← Pixels.readGroupCodes cacheSize r
      readGroups cacheSize count r (acc.push g)

/-- Read the top-level image: colour cache, prefix codes, pixels.

When the stream declares meta prefix codes, the image is divided into tiles and an
entropy image at reduced resolution names a code group per tile. The group index
is stored in each entropy pixel's red and green bytes.

Unlike the reference this does not compact sparse group indices. libwebp remaps
them to save memory when they are sparse, and reads and discards the codes of
unused groups; since every group's codes are read from the stream either way, the
bits consumed are identical and only storage differs. -/
def decodeTopImage {b : ByteArray} (width height : Nat) (r : BitReader b) :
    Except ClosedError (Vector UInt32 (width * height) × BitReader b) :=
  withColorCache r fun cacheSize cache r => do
    let (useMeta, r) ← r.readBits 1
    let (sel, r) ←
      if useMeta == 1 then do
        let (precisionBits, r) ← r.readBits 3
        let precision := precisionBits.toNat + 2
        let tilesAcross := Transforms.subSampleSize width precision
        let tilesDown := Transforms.subSampleSize height precision
        let (image, r) ← decodeSubImage tilesAcross tilesDown r
        let entropy := image.toArray.map (fun px : UInt32 => ((px >>> 8) &&& (0xffff : UInt32)).toNat)
        let groupCount := entropy.foldl (fun m g => max m (g + 1)) 0
        let (groups, r) ← readGroups cacheSize groupCount r #[]
        pure (({ groups, entropy, precision, entropyWidth := tilesAcross } :
          CodeSelector cacheSize), r)
      else do
        let (codes, r) ← Pixels.readGroupCodes cacheSize r
        pure ((singleGroup codes), r)
    Pixels.decodePixels width sel r (Vector.replicate (width * height) 0) cache 0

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
            let (tiles, r) ← decodeSubImage tilesAcross tilesDown r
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
            let (stored, r) ← decodeSubImage numColors 1 r
            let palette := Transforms.buildPalette paletteBits stored.toArray
            readTransformList (Transforms.subSampleSize width bits) height r fuel seen
              (Transform.colorIndexing bits paletteBits width palette :: acc)

/-- Read the VP8L stream: transforms, then the image, then undo the transforms. -/
def decodeStream {b : ByteArray} (width height : Nat) (hw : 0 < width)
    (r : BitReader b) : Except ClosedError (Vector UInt32 (width * height)) := do
  let (transforms, decodedWidth, r) ← readTransformList width height r 4 0 []
  let (pixels, _) ← decodeTopImage decodedWidth height r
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
    -- The width is positive by the header's own invariant: no runtime check.
    let pixels ← decodeStream hdr.width hdr.height hdr.hwidth.1
      (BitReader.ofChunk c 5 hlen)
    return { width := hdr.width, height := hdr.height, pixels := pixels }
  else
    throw ClosedError.truncated

/-- Locate the VP8L chunk and parse its header.

This is the prefix `inspect` and `decode` share, factored out so that they
provably agree on the header rather than merely appearing to. Writing it twice
made `Proofs.decode_rejects_oversize` a case analysis over two nested
do-blocks; written once it is a single case split.

`Riff.parse` is also the only step here that may produce a routable error;
everything after it is `ClosedError` by type and is widened as it passes. -/
def locateHeader (b : ByteArray) : Except DecodeError (Riff.Chunk b × Header) := do
  let c ← Riff.parse b
  let hdr ← (parseHeader b c).mapError ClosedError.toError
  return (c, hdr)

/-- Read the header only. Used by `webp-verify info`, and by callers that want
dimensions before deciding whether to decode. -/
def inspect (b : ByteArray) : Except DecodeError Header :=
  (locateHeader b).map Prod.snd

/-- Decode a WebP lossless file. -/
def decodeRef (cfg : Config) (b : ByteArray) : Except DecodeError Image := do
  let (c, hdr) ← locateHeader b
  let ⟨hsize⟩ ← (hdr.checkSize cfg).mapError ClosedError.toError
  (decodeBody cfg hdr hsize b c).mapError ClosedError.toError

end LeanWebP
