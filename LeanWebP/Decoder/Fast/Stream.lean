import LeanWebP.Decoder.Fast.SubimageWord
import LeanWebP.Reference
import LeanWebP.Decoder.Fast.CodeLengths
import LeanWebP.Decoder.Fast.Transforms
import LeanWebP.Decoder.Fast.CachedLookup

/-! Public streams use the single-pass prefix histogram, cache hash shift and
tiled inverse transform shifts. Eligible top-level streams use a bounded symbol lookup. -/
namespace LeanWebP.Fast

open LeanWebP.Spec
variable {b : ByteArray}

def readGroupCodes (cacheSize : Nat) (r : BitReader b) :
    Except ClosedError (GroupCodes cacheSize × BitReader b) := do
  let (green, r) ← CodeLengths.readPrefixCode (greenAlphabetSize cacheSize) r
  let (red,   r) ← CodeLengths.readPrefixCode numLiteralCodes r
  let (blue,  r) ← CodeLengths.readPrefixCode numLiteralCodes r
  let (alpha, r) ← CodeLengths.readPrefixCode numLiteralCodes r
  let (dist,  r) ← CodeLengths.readPrefixCode numDistanceCodes r
  return ({ green, red, blue, alpha, dist }, r)

theorem readGroupCodes_eq_ref (cacheSize : Nat) (r : BitReader b) :
    readGroupCodes cacheSize r = Pixels.readGroupCodes cacheSize r := by
  simp only [readGroupCodes, Pixels.readGroupCodes, CodeLengths.readPrefixCode_eq_ref]

def decodeSubImage (width height : Nat) (r : BitReader b) :
    Except ClosedError (Vector UInt32 (width * height) × BitReader b) :=
  withColorCache r fun cacheSize cache r => do
    let (codes, r) ← readGroupCodes cacheSize r
    SubimageWord.decode width codes r (Vector.replicate (width * height) 0) cache

theorem decodeSubImage_eq_ref (width height : Nat) (r : BitReader b) :
    decodeSubImage width height r = LeanWebP.decodeSubImage width height r := by
  simp only [decodeSubImage, LeanWebP.decodeSubImage, readGroupCodes_eq_ref, SubimageWord.decode_eq_ref]

def readGroups (cacheSize count : Nat) (r : BitReader b)
    (acc : Array (GroupCodes cacheSize)) :
    Except ClosedError (Array (GroupCodes cacheSize) × BitReader b) :=
  match count with
  | 0 => .ok (acc, r)
  | count + 1 => do
      let (g, r) ← readGroupCodes cacheSize r
      readGroups cacheSize count r (acc.push g)

theorem readGroups_eq_ref (cacheSize count : Nat) (r : BitReader b) (acc : Array (GroupCodes cacheSize)) :
    readGroups cacheSize count r acc = LeanWebP.readGroups cacheSize count r acc := by
  induction count generalizing r acc with
  | zero => rfl
  | succ count ih => simp only [readGroups, LeanWebP.readGroups, readGroupCodes_eq_ref, ih]

def decodeTopPixels {n cs : Nat} (width : Nat) (sel : CodeSelector cs)
    (r : BitReader b) (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :=
  if cs = 0 then PreparedKernel.decodeAbsent width sel r pixels cache pos
  else CachedLookup.decode width sel r pixels cache pos

theorem decodeTopPixels_eq_ref {n cs : Nat} (width : Nat) (sel : CodeSelector cs)
    (r : BitReader b) (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :
    decodeTopPixels width sel r pixels cache pos = LeanWebP.Pixels.decodePixels width sel r pixels cache pos := by
  simp [decodeTopPixels, PreparedKernel.decodeAbsent_eq_ref, CachedLookup.decode_eq_ref]

def decodeTopImage (width height : Nat) (r : BitReader b) :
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
        let (codes, r) ← readGroupCodes cacheSize r
        pure ((singleGroup codes), r)
    decodeTopPixels width sel r (Vector.replicate (width * height) 0) cache 0

theorem decodeTopImage_eq_ref (width height : Nat) (r : BitReader b) :
    decodeTopImage width height r = LeanWebP.decodeTopImage width height r := by
  simp only [decodeTopImage, LeanWebP.decodeTopImage, decodeSubImage_eq_ref, readGroups_eq_ref,
    readGroupCodes_eq_ref, decodeTopPixels_eq_ref]

def readTransformList (width height : Nat) (r : BitReader b)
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

theorem readTransformList_eq_ref (width height : Nat) (r : BitReader b) (fuel seen : Nat)
    (acc : List Transform) :
    readTransformList width height r fuel seen acc =
      LeanWebP.readTransformList width height r fuel seen acc := by
  induction fuel generalizing width r seen acc with
  | zero => rfl
  | succ fuel ih =>
      simp only [readTransformList, LeanWebP.readTransformList, decodeSubImage_eq_ref, ih]

def decodeStream (width height : Nat) (_hw : 0 < width)
    (r : BitReader b) : Except ClosedError (Vector UInt32 (width * height)) := do
  let (transforms, decodedWidth, r) ← readTransformList width height r 4 0 []
  let (pixels, _) ← decodeTopImage decodedWidth height r
  let final ← Fast.Transforms.applyAll transforms { width := decodedWidth, pixels := pixels }
  if h : final.width = width then
    return cast (by rw [h]) final.pixels
  else
    throw (ClosedError.invalidReference
      "the transform chain did not restore the declared image width")

theorem decodeStream_eq_ref (width height : Nat) (hw : 0 < width) (r : BitReader b) :
    decodeStream width height hw r = LeanWebP.decodeStream width height hw r := by
  simp only [decodeStream, LeanWebP.decodeStream, readTransformList_eq_ref, decodeTopImage_eq_ref,
    Fast.Transforms.applyAll_eq_ref]

def decodeBody (cfg : Config) (hdr : Header)
    (_hsize : hdr.pixelCount ≤ cfg.maxPixels)
    (b : ByteArray) (c : Riff.Chunk b) : Except ClosedError Image := do
  if hlen : 5 ≤ c.length then
    let pixels ← decodeStream hdr.width hdr.height hdr.hwidth.1
      (BitReader.ofChunk c 5 hlen)
    return { width := hdr.width, height := hdr.height, pixels := pixels }
  else
    throw ClosedError.truncated

theorem decodeBody_eq_ref (cfg : Config) (hdr : Header) (hsize : hdr.pixelCount ≤ cfg.maxPixels)
    (b : ByteArray) (c : Riff.Chunk b) :
    decodeBody cfg hdr hsize b c = LeanWebP.decodeBody cfg hdr hsize b c := by
  simp only [decodeBody, LeanWebP.decodeBody, decodeStream_eq_ref]

end LeanWebP.Fast
