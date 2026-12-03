import CODE.LeanWebP.Decoder.Fast.DeferredGreen
import CODE.LeanWebP.Decoder.Fast.SubimageWord
import CODE.LeanWebP.Reference
import CODE.LeanWebP.Decoder.Fast.GreenPixels
import CODE.LeanWebP.Decoder.Fast.CodeLengths
import CODE.LeanWebP.Decoder.Fast.Transforms
import CODE.LeanWebP.Decoder.Fast.CachedLookup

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
  else if h : sel.precision = 0 ∧ sel.groups.size = 1 ∧
      2048 ≤ n-pos ∧ 4*r.bitsRemaining ≤ n-pos then
    DeferredCache.loop width sel.groups[0] r pixels cache pos pos (by omega) (by omega)
  else CachedLookup.decode width sel r pixels cache pos

theorem decodeTopPixels_eq_ref {n cs : Nat} (width : Nat) (sel : CodeSelector cs)
    (r : BitReader b) (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :
    decodeTopPixels width sel r pixels cache pos = LeanWebP.Pixels.decodePixels width sel r pixels cache pos := by
  unfold decodeTopPixels
  split
  · exact PreparedKernel.decodeAbsent_eq_ref ..
  · split
    next h =>
      apply DeferredCache.loop_eq_ref
      · intro i
        simp [CodeSelector.codesFor, h.1, Array.getElem?_eq_getElem (show 0 < sel.groups.size by omega)]
      · simp [DeferredCache.pending, LeanWebP.Pixels.insertRun]
    next => exact CachedLookup.decode_eq_ref ..

private def readSelector (width height cacheSize : Nat) (useMeta : UInt32) (r : BitReader b) :
    Except ClosedError (CodeSelector cacheSize × BitReader b) :=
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

@[specialize] private def topWith (width height : Nat) (r : BitReader b)
    (run : {cs : Nat} → CodeSelector cs → BitReader b → ColorCache cs →
      Except ClosedError (Vector UInt32 (width * height) × BitReader b)) :=
  withColorCache r fun cacheSize cache r => do
    let (useMeta,r) ← r.readBits 1
    let (sel,r) ← readSelector width height cacheSize useMeta r
    run sel r cache

def decodeTopImage (width height : Nat) (r : BitReader b) :
    Except ClosedError (Vector UInt32 (width * height) × BitReader b) :=
  topWith width height r fun sel rd cache =>
    decodeTopPixels width sel rd (Vector.replicate (width*height) 0) cache 0

theorem decodeTopImage_eq_ref (width height : Nat) (r : BitReader b) :
    decodeTopImage width height r = LeanWebP.decodeTopImage width height r := by
  simp only [decodeTopImage, topWith, readSelector, LeanWebP.decodeTopImage, decodeSubImage_eq_ref, readGroups_eq_ref,
    readGroupCodes_eq_ref, decodeTopPixels_eq_ref]
  congr 1
  funext cs cache br
  congr 1
  funext pair
  rcases pair with ⟨flag, next⟩
  by_cases h : flag == 1 <;> simp [h, bind_assoc]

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

private theorem map_cache (r : BitReader b)
    (k : (cs : Nat) → ColorCache cs → BitReader b → Except ClosedError α) (f : α → β) :
    withColorCache r (fun cs cc br => (k cs cc br).map f) = (withColorCache r k).map f := by
  unfold withColorCache
  rcases h : r.readBits 1 with e|⟨u,br⟩ <;> simp only [Bind.bind, Except.bind]
  · rfl
  · split
    · rcases h2 : br.readBits 4 with e|⟨v,br2⟩ <;> simp only
      · rfl
      · split <;> rfl
    · rfl

/-- Parse the cache and selector once. Use fused writes only on the bounded single-group path. -/
private def greenTop (w h : Nat) (r : BitReader b) :=
  topWith w h r fun {cs} sel rd cache =>
    let px := Vector.replicate (w*h) (0 : UInt32)
    if hz : cs = 0 then
      if sel.precision = 0 ∧ rd.bitsRemaining < 10240 then
        GreenPixels.loop w (hz ▸ sel) rd px 0
      else (decodeTopPixels w sel rd px cache 0).map GreenPixels.greenResult
    else if admitted : sel.precision = 0 ∧ sel.groups.size = 1 ∧ 2048 ≤ w*h ∧ 4*rd.bitsRemaining ≤ w*h then
      GreenFuseCopy.deferred w sel.groups[0] rd px cache 0 0 (Nat.le_refl _) (Nat.zero_le _)
    else (decodeTopPixels w sel rd px cache 0).map GreenPixels.greenResult

private theorem greenTop_eq (w h : Nat) (r : BitReader b) :
    greenTop w h r = (decodeTopImage w h r).map GreenPixels.greenResult := by
  unfold greenTop decodeTopImage topWith
  rw [← map_cache]
  congr 1
  funext cs cc br
  cases hv : br.readBits 1 with
  | error e => rfl
  | ok v =>
    obtain ⟨flag,rr⟩ := v
    simp only [Bind.bind, Except.bind]
    cases hs : readSelector w h cs flag rr with
    | error e => rfl
    | ok sr =>
      obtain ⟨sel,rd⟩ := sr
      simp only
      split
      next hz =>
        subst cs
        split
        · have eq := GreenPixels.loop_eq w sel rd (Vector.replicate (w*h) 0) cc 0
          simpa only [Vector.map_replicate, show Transforms.addGreenToBlueAndRed 0 = 0 by decide,
            decodeTopPixels_eq_ref] using eq
        · rfl
      next hc =>
        split
        next admitted =>
          let start := Vector.replicate (w*h) (0 : UInt32)
          let group := sel.groups[0]'(by omega)
          have e := GreenFuseCopy.deferred_eq w group rd start cc 0 0 (Nat.le_refl _) (Nat.zero_le _)
          have selected : ∀ i, sel.codesFor w i = some group := by
            intro i
            simp [group,CodeSelector.codesFor,admitted.1,Array.getElem?_eq_getElem (show 0 < sel.groups.size by omega)]
          have raw := DeferredCache.loop_eq_ref w sel group selected rd start cc cc 0 0 (Nat.le_refl _) (Nat.zero_le _) (by
            simp [DeferredCache.pending, LeanWebP.Pixels.insertRun])
          rw [raw] at e
          simpa only [start, group, Vector.map_replicate, show Transforms.addGreenToBlueAndRed 0 = 0 by decide,
            decodeTopPixels_eq_ref] using e
        next => rfl

open LeanWebP.Transforms

private def checkWidth (width : Nat) (s : Stage h) : Except ClosedError (Vector UInt32 (width*h)) :=
  if e : s.width = width then .ok (cast (by rw [e]) s.pixels)
  else .error (ClosedError.invalidReference "the transform chain did not restore the declared image width")

private def normal (width h dw : Nat) (ts : List Transform) (r : BitReader b) := do
  let (px,_) ← Fast.decodeTopImage dw h r
  let final ← Fast.Transforms.applyAll ts {width := dw, pixels := px}
  checkWidth width final

private def finish (width h dw : Nat) (ts : List Transform) (r : BitReader b) :=
  match ts with
  | [.subtractGreen] =>
    if 0 < dw then do
      let (px,_) ← greenTop dw h r
      checkWidth width { width := dw, pixels := px }
    else normal width h dw ts r
  | _ => normal width h dw ts r

private theorem finish_eq (width h dw : Nat) (ts : List Transform) (r : BitReader b) :
    finish width h dw ts r = normal width h dw ts r := by
  unfold finish
  split
  next =>
    split
    next hp =>
      simp only [greenTop_eq, normal, Fast.Transforms.applyAll_eq_ref]
      cases e : Fast.decodeTopImage dw h r with
      | error err => rfl
      | ok v =>
        rcases v with ⟨px,rd⟩
        simp [Except.map, GreenPixels.greenResult, LeanWebP.Transforms.applyAll, LeanWebP.Transforms.apply, hp, Bind.bind, Except.bind, pure, Except.pure]
    next => rfl
  next => rfl

def decodeStream (width height : Nat) (_hw : 0 < width) (r : BitReader b) := do
  let (ts, dw, r) ← Fast.readTransformList width height r 4 0 []
  finish width height dw ts r

theorem decodeStream_eq_ref (width height : Nat) (hw : 0 < width) (r : BitReader b) :
    decodeStream width height hw r = LeanWebP.decodeStream width height hw r := by
  simp only [decodeStream, LeanWebP.decodeStream, finish_eq, normal, checkWidth,
    Fast.readTransformList_eq_ref, Fast.decodeTopImage_eq_ref, Fast.Transforms.applyAll_eq_ref]
  rfl'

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
