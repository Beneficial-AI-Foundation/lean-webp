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
import LeanWebP.Error
import LeanWebP.Spec.Format
import LeanWebP.Spec.Image
import LeanWebP.Decoder.BitReader
import LeanWebP.Decoder.PrefixCode
import LeanWebP.Decoder.CodeLengths
import LeanWebP.Decoder.Lz77
import LeanWebP.Decoder.ColorCache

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
def decodePixels {n cacheSize : Nat} (width : Nat) (codes : GroupCodes cacheSize)
    (r : BitReader b) (pixels : Vector UInt32 n) (cache : ColorCache cacheSize)
    (pos : Nat) : Except ClosedError (Vector UInt32 n × BitReader b) :=
  if hdone : n ≤ pos then
    .ok (pixels, r)
  else
    have hpos : pos < n := by omega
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
                        decodePixels width codes r₄ (pixels.set pos argb hpos)
                          (cache.insert argb) (pos + 1)
        | .cacheRef key hkey =>
            let argb := cache.lookup key hkey
            decodePixels width codes r₁ (pixels.set pos argb hpos)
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
                            decodePixels width codes r₄ copied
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
