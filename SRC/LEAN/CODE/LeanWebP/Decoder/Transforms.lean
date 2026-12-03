/-
Inverse transforms.

A lossless stream may declare up to four transforms, each at most once, applied
by the encoder in the order read and undone by the decoder in the reverse of that
order. Three of them carry a sub-resolution image or a palette; one is pure
arithmetic.
-/
import CODE.LeanWebP.Error
import CODE.LeanWebP.Spec.Format

namespace LeanWebP

/-- A transform declared in the stream, carrying whatever data it needs to be
undone. -/
inductive Transform where
  /-- Green was subtracted from red and blue. No data. -/
  | subtractGreen
  /-- Each pixel was replaced by its difference from a prediction. The
  sub-resolution image gives the predictor index per tile, in its green channel. -/
  | predictor (bits tilesPerRow : Nat) (modes : Array UInt32)
  /-- Red and blue were decorrelated from green. The sub-resolution image gives
  the three multipliers per tile, packed into one pixel. -/
  | crossColor (bits tilesPerRow : Nat) (multipliers : Array UInt32)
  /-- Pixels were replaced by palette indices, several packed per pixel when the
  palette is small. `outWidth` is the width this transform restores. -/
  | colorIndexing (bits paletteBits outWidth : Nat)
      (palette : Vector UInt32 (2 ^ paletteBits))

namespace Transforms

/-- Add green back into red and blue, per channel, modulo 256.

The reference adds green into both lanes at once and masks the result. That is
faithful on `UInt32` here for the same reason it is there: each lane holds at most
`255 + 255`, so a carry lands in the next lane's low bit and the mask removes it,
which is exactly the per-channel wrap the format specifies. Written the "safe"
way -- extracting channels, adding, taking `% 256`, reassembling -- it would
compute the same thing more slowly; written without the mask it would corrupt the
green and alpha lanes. -/
def addGreenToBlueAndRed (argb : UInt32) : UInt32 :=
  let green : UInt32 := (argb >>> 8) &&& 0xff
  let redBlue : UInt32 := (argb &&& (0x00ff00ff : UInt32)) + ((green <<< 16) ||| green)
  (argb &&& (0xff00ff00 : UInt32)) ||| (redBlue &&& (0x00ff00ff : UInt32))

/-! ### Predictor arithmetic

Every function below was read from libwebp 1.3.2 `src/dsp/lossless.c`. This is the
most arithmetic-sensitive code in the format: it mixes unsigned lane tricks with
signed per-channel arithmetic, and two of the operations differ between C and Lean
unless written deliberately. -/

/-- Clamp a signed channel value into 0..255.

The reference writes this branchlessly as `a < 256 ? a : (~a >> 24)` on a
`uint32_t` that may hold a negative value reinterpreted. Over the input range
this project uses -- sums and differences of 8-bit channels, so -255..510 -- that
expression is exactly a clamp to 0..255, which is what is written here. -/
def clip255 (v : Int) : UInt32 :=
  if v < 0 then 0
  else if v > 255 then 255
  else UInt32.ofNat v.toNat

/-- One channel of a pixel, as a signed value for arithmetic. -/
def channel (x : UInt32) (shift : UInt32) : Int := (((x >>> shift) &&& 0xff).toNat : Int)

/-- Reassemble a pixel from four clamped channels. -/
def pack (a r g b : UInt32) : UInt32 :=
  (a <<< 24) ||| (r <<< 16) ||| (g <<< 8) ||| b

/-- Per-channel average, rounding down, computed on all four lanes at once as the
reference does. -/
def average2 (a0 a1 : UInt32) : UInt32 :=
  (((a0 ^^^ a1) &&& (0xfefefefe : UInt32)) >>> 1) + (a0 &&& a1)

def average3 (a0 a1 a2 : UInt32) : UInt32 := average2 (average2 a0 a2) a1

def average4 (a0 a1 a2 a3 : UInt32) : UInt32 :=
  average2 (average2 a0 a1) (average2 a2 a3)

/-- Add two pixels channel-wise modulo 256, two lanes at a time. -/
def addPixels (a b : UInt32) : UInt32 :=
  let alphaGreen := (a &&& (0xff00ff00 : UInt32)) + (b &&& (0xff00ff00 : UInt32))
  let redBlue := (a &&& (0x00ff00ff : UInt32)) + (b &&& (0x00ff00ff : UInt32))
  (alphaGreen &&& (0xff00ff00 : UInt32)) ||| (redBlue &&& (0x00ff00ff : UInt32))

/-- `a + b - c` per channel, clamped. -/
def clampedAddSubtractFull (c0 c1 c2 : UInt32) : UInt32 :=
  pack (clip255 (channel c0 24 + channel c1 24 - channel c2 24))
       (clip255 (channel c0 16 + channel c1 16 - channel c2 16))
       (clip255 (channel c0 8  + channel c1 8  - channel c2 8))
       (clip255 (channel c0 0  + channel c1 0  - channel c2 0))

/-- `ave + (ave - c) / 2` per channel, clamped, where `ave` is `average2 c0 c1`.

**The division must truncate toward zero.** C's `/` does; Lean's `/` on `Int` is
`Int.ediv`, which floors -- `(-3) / 2` is `-1` in C and `-2` in Lean. The two
differ for every odd negative difference, which is a real and common case here, so
`Int.tdiv` is used explicitly. Getting this wrong would produce a decoder correct
on most images and off by one on some pixels of others. -/
def clampedAddSubtractHalf (c0 c1 c2 : UInt32) : UInt32 :=
  let ave := average2 c0 c1
  let half (shift : UInt32) : UInt32 :=
    let a := channel ave shift
    let b := channel c2 shift
    clip255 (a + Int.tdiv (a - b) 2)
  pack (half 24) (half 16) (half 8) (half 0)

/-- Choose `a` or `b` by which is closer to the gradient through `c`. -/
def select (a b c : UInt32) : UInt32 :=
  let sub3 (shift : UInt32) : Int :=
    let ca := channel a shift
    let cb := channel b shift
    let cc := channel c shift
    -- Each `natAbs` is a `Nat`, and `Nat` subtraction truncates at zero, so the
    -- casts are load-bearing: without them this sum is never negative and the
    -- predictor always picks `a`.
    ((cb - cc).natAbs : Int) - ((ca - cc).natAbs : Int)
  let paMinusPb := sub3 24 + sub3 16 + sub3 8 + sub3 0
  if paMinusPb ≤ 0 then a else b

/-- The 14 predictors, by index.

Indices 14 and 15 are reachable because the mode is masked to four bits; the
reference fills those slots with predictor 0 as "padding security sentinels", and
this does the same rather than treating them as an error. -/
def predict (mode : Nat) (left top topLeft topRight : UInt32) : UInt32 :=
  match mode with
  | 0 => 0xff000000
  | 1 => left
  | 2 => top
  | 3 => topRight
  | 4 => topLeft
  | 5 => average3 left top topRight
  | 6 => average2 left topLeft
  | 7 => average2 left top
  | 8 => average2 topLeft top
  | 9 => average2 top topRight
  | 10 => average4 left topLeft top topRight
  | 11 => select top left topLeft
  | 12 => clampedAddSubtractFull left top topLeft
  | 13 => clampedAddSubtractHalf left top topLeft
  | _ => 0xff000000

/-! ### Cross-colour arithmetic -/

/-- Reinterpret the low byte as a signed 8-bit value, as the reference does by
passing a `uint8_t` into an `int8_t` parameter. -/
def asInt8 (x : UInt32) : Int :=
  let v := (x &&& 0xff).toNat
  if v ≥ 128 then (v : Int) - 256 else (v : Int)

/-- The decorrelation delta.

The reference writes `((int)color_pred * color) >> 5`. An arithmetic shift right
of a signed value **floors**, so this is floor division by 32 -- which is what
Lean's `/` on `Int` already does for a positive divisor.

Note the contrast with `clampedAddSubtractHalf` a few definitions above, which
divides by 2 and must **truncate**. The same source file uses both roundings, so
neither can be applied by habit. -/
def colorTransformDelta (pred colour : Int) : Int := (pred * colour) / 32

/-- Undo the cross-colour transform for one pixel.

Blue's second correction uses the *already corrected* red, so the order of the
two additions is load-bearing. Masking with `% 256` rather than `&&& 0xff`
because the intermediate is signed; `Int.emod` by a positive modulus is
non-negative, which is exactly what the C mask gives. -/
def transformColorInverse (code : UInt32) (argb : UInt32) : UInt32 :=
  let greenToRed := asInt8 code
  let greenToBlue := asInt8 (code >>> 8)
  let redToBlue := asInt8 (code >>> 16)
  let green := asInt8 (argb >>> 8)
  let red0 : Int := ((argb >>> 16) &&& 0xff).toNat
  let newRed := (red0 + colorTransformDelta greenToRed green) % 256
  let blue0 : Int := (argb &&& 0xff).toNat
  let newBlue :=
    (blue0 + colorTransformDelta greenToBlue green
           + colorTransformDelta redToBlue (asInt8 (UInt32.ofNat newRed.toNat))) % 256
  (argb &&& (0xff00ff00 : UInt32))
    ||| (UInt32.ofNat newRed.toNat <<< 16)
    ||| UInt32.ofNat newBlue.toNat

/-! ### Applying the tiled transforms -/

/-- Tiles across (or down) for a given sampling, matching `VP8LSubSampleSize`. -/
def subSampleSize (size bits : Nat) : Nat := (size + 2 ^ bits - 1) / 2 ^ bits

/-- Undo the predictor transform, pixel by pixel in raster order.

Each pixel's prediction reads neighbours that have already been reconstructed, so
this cannot be a `map`; the buffer is updated in place as it goes.

On index safety: three of the four neighbours are at `pos - 1`, `pos - width` and
`pos - width - 1`, which on `Nat` are all at most `pos` and so in range from
`pos < n` alone. The fourth, above-right at `pos - width + 1`, is not: if `pos`
were below `width` that expression would be 1, which need not be in range. It is
only read in the interior, where `width + x ≤ pos` and `x ≥ 1`, so the two
invariants below carry exactly what that bound needs.

Which *branch* is taken -- first pixel, first row, first column, interior -- still
depends on the row and column being tracked correctly. That is a correctness
property, tested against libwebp, not a safety one. -/
private def predictorLoop {n : Nat} (width bits tilesPerRow : Nat) (hw : 0 < width)
    (modes : Array UInt32) (pixels : Vector UInt32 n) (pos x row : Nat)
    (hx : x ≤ pos) (hrow : row = 0 ∨ width + x ≤ pos) :
    Except ClosedError (Vector UInt32 n) :=
  if hn : pos < n then
    let predicted : Except ClosedError UInt32 :=
      if hr : row = 0 then
        if hc : x = 0 then .ok 0xff000000                    -- opaque black
        else .ok (pixels[pos - 1]'(by omega))                -- predictor 1: left
      else if hc : x = 0 then
        .ok (pixels[pos - width]'(by omega))                 -- predictor 2: above
      else
        match modes[(row / 2 ^ bits) * tilesPerRow + (x / 2 ^ bits)]? with
        | none =>
            .error (ClosedError.invalidReference
              "predictor tile index outside the sub-resolution image")
        | some tile =>
            .ok (predict ((tile >>> 8) &&& 0xf).toNat
                   (pixels[pos - 1]'(by omega))
                   (pixels[pos - width]'(by omega))
                   (pixels[pos - width - 1]'(by omega))
                   (pixels[pos - width + 1]'(by omega)))
    match predicted with
    | .error e => .error e
    | .ok pred =>
        let updated := pixels.set pos (addPixels (pixels[pos]'hn) pred) hn
        if hnext : x + 1 < width then
          predictorLoop width bits tilesPerRow hw modes updated (pos + 1) (x + 1) row
            (by omega) (by omega)
        else
          predictorLoop width bits tilesPerRow hw modes updated (pos + 1) 0 (row + 1)
            (by omega) (by omega)
  else
    .ok pixels
termination_by n - pos
decreasing_by all_goals omega

/-- Undo the cross-colour transform. Unlike the predictor this is per-pixel
independent, but the tile lookup still needs the row and column. -/
private def crossColorLoop {n : Nat} (width bits tilesPerRow : Nat) (hw : 0 < width)
    (codes : Array UInt32) (pixels : Vector UInt32 n) (pos x row : Nat) :
    Except ClosedError (Vector UInt32 n) :=
  if hn : pos < n then
    match codes[(row / 2 ^ bits) * tilesPerRow + (x / 2 ^ bits)]? with
    | none =>
        .error (ClosedError.invalidReference
          "colour transform tile index outside the sub-resolution image")
    | some code =>
        let updated := pixels.set pos (transformColorInverse code (pixels[pos]'hn)) hn
        if x + 1 < width then
          crossColorLoop width bits tilesPerRow hw codes updated (pos + 1) (x + 1) row
        else
          crossColorLoop width bits tilesPerRow hw codes updated (pos + 1) 0 (row + 1)
  else
    .ok pixels
termination_by n - pos
decreasing_by all_goals omega

/-! ### Colour indexing -/

/-- Expand the stored palette.

Entries are stored as per-channel differences from the previous entry, so the
real palette is their running sum. Entries beyond the stored count stay zero,
which is the black tail the reference pads with -- not a fallback. -/
private def expandPalette {k : Nat} (raw : Array UInt32) (out : Vector UInt32 k)
    (i : Nat) (prev : UInt32) : Vector UInt32 k :=
  if h : i < k then
    match raw[i]? with
    | none => out
    | some v =>
        let cur := if i == 0 then v else addPixels v prev
        expandPalette raw (out.set i cur h) (i + 1) cur
  else
    out
termination_by k - i
decreasing_by omega

/-- Build the real palette from the stored differences. -/
def buildPalette (paletteBits : Nat) (raw : Array UInt32) : Vector UInt32 (2 ^ paletteBits) :=
  expandPalette raw (Vector.replicate (2 ^ paletteBits) 0) 0 0

/-- Undo the colour indexing transform, expanding packed indices back to pixels.

The palette index is taken modulo the palette size, which is exactly the mask the
reference applies, and makes the lookup in range **by construction**: the palette
is a `Vector` of `2 ^ paletteBits` entries and `Nat.mod_lt` supplies the bound. The
source pixel's index is bounds-checked instead, since relating it to the
subsampled width would need the subsample arithmetic. -/
private def colorIndexLoop {height : Nat} (outWidth srcWidth bitsPerPixel paletteBits : Nat)
    (hp : 0 < 2 ^ paletteBits) (palette : Vector UInt32 (2 ^ paletteBits))
    (src : Vector UInt32 (srcWidth * height)) (dst : Vector UInt32 (outWidth * height))
    (pos x row : Nat) : Except ClosedError (Vector UInt32 (outWidth * height)) :=
  if hn : pos < outWidth * height then
    let perSource := if bitsPerPixel == 0 then 1 else 8 / bitsPerPixel
    let srcIndex := row * srcWidth + x / perSource
    match src[srcIndex]? with
    | none =>
        .error (ClosedError.invalidReference
          "palette index reads past the end of the indexed image")
    | some packed =>
        let green := ((packed >>> 8) &&& 0xff).toNat
        let shifted := green / 2 ^ (bitsPerPixel * (x % perSource))
        let index := shifted % 2 ^ paletteBits
        let colour := palette[index]'(Nat.mod_lt _ hp)
        let updated := dst.set pos colour hn
        if x + 1 < outWidth then
          colorIndexLoop outWidth srcWidth bitsPerPixel paletteBits hp palette src
            updated (pos + 1) (x + 1) row
        else
          colorIndexLoop outWidth srcWidth bitsPerPixel paletteBits hp palette src
            updated (pos + 1) 0 (row + 1)
  else
    .ok dst
termination_by outWidth * height - pos
decreasing_by all_goals omega

/-- One step of the transform chain.

Colour indexing changes the image width, so the chain cannot be a map over a
single size; each stage carries its own width with the height fixed. -/
structure Stage (height : Nat) where
  width : Nat
  pixels : Vector UInt32 (width * height)

/-- Undo one transform. -/
def apply {height : Nat} (t : Transform) (st : Stage height) :
    Except ClosedError (Stage height) :=
  if hw : 0 < st.width then
    match t with
    | .subtractGreen =>
        .ok { st with pixels := st.pixels.map addGreenToBlueAndRed }
    | .predictor bits tilesPerRow modes => do
        let px ← predictorLoop st.width bits tilesPerRow hw modes st.pixels 0 0 0
          (by omega) (.inl rfl)
        return { st with pixels := px }
    | .crossColor bits tilesPerRow codes => do
        let px ← crossColorLoop st.width bits tilesPerRow hw codes st.pixels 0 0 0
        return { st with pixels := px }
    | .colorIndexing bits paletteBits outWidth palette =>
        if hsrc : subSampleSize outWidth bits = st.width then
          let bitsPerPixel := 8 / 2 ^ bits
          let dst : Vector UInt32 (outWidth * height) :=
            Vector.replicate (outWidth * height) 0
          let src : Vector UInt32 (st.width * height) := st.pixels
          match colorIndexLoop outWidth st.width bitsPerPixel paletteBits
                  (Nat.two_pow_pos paletteBits) palette src dst 0 0 0 with
          | .error e => .error e
          | .ok px => .ok { width := outWidth, pixels := px }
        else
          .error (ClosedError.invalidReference
            "indexed image width does not match the declared palette sampling")
  else
    .error (ClosedError.invalidReference "image width is zero")

/-- Undo a list of transforms. The list is built in reverse reading order while
parsing, which is the order they must be undone in, so this is a plain fold. -/
def applyAll {height : Nat} (ts : List Transform) (st : Stage height) :
    Except ClosedError (Stage height) :=
  ts.foldlM (fun s t => apply t s) st

end Transforms
end LeanWebP
