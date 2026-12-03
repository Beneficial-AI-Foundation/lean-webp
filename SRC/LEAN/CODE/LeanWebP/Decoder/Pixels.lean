/-
The pixel loop: the point where a bitstream becomes an image.

Each iteration reads one green-channel symbol, which says what comes next:

* a **literal** -- then red, blue and alpha follow, in that order, and the pixel
  is `(alpha << 24) | (red << 16) | (green << 8) | blue`;
* a **length code** -- then a distance follows and a run is copied from earlier
  in the image;
* a **cache reference** -- the pixel is a recently seen colour, by slot.

**Termination.** The measure is pixels remaining, never bits. A single-symbol
prefix code consumes no bits at all, so a cache reference can advance the image
while reading nothing; measured in bits this loop would not terminate. Every
branch writes at least one pixel -- a literal and a cache reference write one, a
run writes at least one because `Lz77.prefixValue` returns a positive length --
so `n - pos` strictly decreases.

**Colour cache updates.** Every pixel written is inserted, in order, as it is
written. The reference defers insertion and catches up lazily before each cache
lookup; since the catch-up always completes before a read, the cache contents
seen by any lookup are the same, and doing it eagerly removes the bookkeeping.
-/
import CODE.LeanWebP.Error
import CODE.LeanWebP.Spec.Format
import CODE.LeanWebP.Spec.Image
import CODE.LeanWebP.Decoder.BitReader
import CODE.LeanWebP.Decoder.PrefixCode
import CODE.LeanWebP.Decoder.CodeLengths
import CODE.LeanWebP.Decoder.Lz77
import CODE.LeanWebP.Decoder.ColorCache

namespace LeanWebP

open LeanWebP.Spec

/-- The five prefix codes of one meta prefix code group, in bitstream order.
Only the green alphabet varies with the cache: it carries the literal values, the
length codes and one symbol per cache slot. -/
structure GroupCodes (cacheSize : Nat) where
  green : PrefixCode (greenAlphabetSize cacheSize)
  red   : PrefixCode numLiteralCodes
  blue  : PrefixCode numLiteralCodes
  alpha : PrefixCode numLiteralCodes
  dist  : PrefixCode numDistanceCodes

/-- Which prefix code group applies to which pixel.

A stream may divide the image into tiles and give each its own group of five
codes, selected through an "entropy image" at reduced resolution. With no meta
prefix codes the stream has a single group and `precision` is zero. -/
structure CodeSelector (cacheSize : Nat) where
  groups : Array (GroupCodes cacheSize)
  /-- Group index per tile. Empty when one group covers the image. -/
  entropy : Array Nat
  /-- Tile size as a bit shift. Zero means no tiling. -/
  precision : Nat
  /-- Tiles across the entropy image. -/
  entropyWidth : Nat

namespace CodeSelector

/-- The group covering pixel `pos`.

`none` means the stream named a group it did not supply, which is a malformed
stream rather than a decoder limit. The reference asserts this cannot happen;
here it is a refusal. -/
def codesFor {cacheSize : Nat} (sel : CodeSelector cacheSize) (width pos : Nat) :
    Option (GroupCodes cacheSize) :=
  if sel.precision == 0 then
    sel.groups[0]?
  else
    let tile := (pos / width / 2 ^ sel.precision) * sel.entropyWidth
                + (pos % width / 2 ^ sel.precision)
    match sel.entropy[tile]? with
    | none => none
    | some group => sel.groups[group]?

end CodeSelector

namespace Pixels

variable {b : ByteArray}

/-- Read a group's five codes, in the order the format stores them. -/
def readGroupCodes (cacheSize : Nat) (r : BitReader b) :
    Except ClosedError (GroupCodes cacheSize × BitReader b) := do
  let (green, r) ← CodeLengths.readPrefixCode (greenAlphabetSize cacheSize) r
  let (red,   r) ← CodeLengths.readPrefixCode numLiteralCodes r
  let (blue,  r) ← CodeLengths.readPrefixCode numLiteralCodes r
  let (alpha, r) ← CodeLengths.readPrefixCode numLiteralCodes r
  let (dist,  r) ← CodeLengths.readPrefixCode numDistanceCodes r
  return ({ green, red, blue, alpha, dist }, r)

/-- Insert a freshly written run into the colour cache, oldest first. -/
def insertRun {n size : Nat} (cache : ColorCache size) (pixels : Vector UInt32 n)
    (start : Nat) : (count : Nat) → (h : start + count ≤ n) → ColorCache size
  | 0, _ => cache
  | k + 1, h =>
      have hs : start < n := by omega
      insertRun (cache.insert (pixels[start]'hs)) pixels (start + 1) k (by omega)

/-- Decode pixels from `pos` to the end of the image. -/
def decodePixels {n cacheSize : Nat} (width : Nat) (sel : CodeSelector cacheSize)
    (r : BitReader b) (pixels : Vector UInt32 n) (cache : ColorCache cacheSize)
    (pos : Nat) : Except ClosedError (Vector UInt32 n × BitReader b) :=
  if hdone : n ≤ pos then
    .ok (pixels, r)
  else
    have hpos : pos < n := by omega
    match sel.codesFor width pos with
    | none =>
        .error (ClosedError.invalidHuffman
          "the entropy image names a prefix code group the stream did not supply")
    | some codes =>
    match hgreen : codes.green.decodeSymbol r with
    | .error e => .error e
    | .ok (greenSym, r₁) =>
        match classifyGreen greenSym with
        | .literal green =>
            match codes.red.decodeSymbol r₁ with
            | .error e => .error e
            | .ok (red, r₂) =>
                match codes.blue.decodeSymbol r₂ with
                | .error e => .error e
                | .ok (blue, r₃) =>
                    match codes.alpha.decodeSymbol r₃ with
                    | .error e => .error e
                    | .ok (alpha, r₄) =>
                        let argb :=
                          (UInt32.ofNat alpha.val <<< 24) |||
                          (UInt32.ofNat red.val <<< 16) |||
                          (green <<< 8) |||
                          UInt32.ofNat blue.val
                        decodePixels width sel r₄ (pixels.set pos argb hpos)
                          (cache.insert argb) (pos + 1)
        | .cacheRef key hkey =>
            let argb := cache.lookup key hkey
            decodePixels width sel r₁ (pixels.set pos argb hpos)
              (cache.insert argb) (pos + 1)
        | .lengthCode sym hsym =>
            have hdistAlphabet : sym < numDistanceCodes :=
              Nat.lt_of_lt_of_le hsym (by decide)
            match Lz77.prefixValue sym hdistAlphabet r₁ with
            | .error e => .error e
            | .ok (len, r₂) =>
                match codes.dist.decodeSymbol r₂ with
                | .error e => .error e
                | .ok (distSym, r₃) =>
                    match Lz77.prefixValue distSym.val distSym.isLt r₃ with
                    | .error e => .error e
                    | .ok (planeCode, r₄) =>
                        let dist :=
                          Lz77.planeCodeToDistance width planeCode.val planeCode.property
                        if hback : dist ≤ pos then
                          if hend : pos + len.val ≤ n then
                            have hd : 0 < dist :=
                              Lz77.planeCodeToDistance_pos width planeCode.val planeCode.property
                            let copied := Lz77.copyRun pixels pos dist hd hback len.val hend
                            have hlen : 0 < len.val := len.property
                            decodePixels width sel r₄ copied
                              (insertRun cache copied pos len.val hend) (pos + len.val)
                          else
                            .error (ClosedError.invalidReference
                              "a backward reference would copy past the end of the image")
                        else
                          .error (ClosedError.invalidReference
                            "a backward reference points before the start of the image")
termination_by n - pos
decreasing_by all_goals omega

end Pixels
end LeanWebP
