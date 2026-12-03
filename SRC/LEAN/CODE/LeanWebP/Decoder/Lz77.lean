/-
Backward references: copy lengths, distances, and the copy itself.

Three pieces, none of which touches the bitstream beyond reading extra bits.

**Prefix-coded values.** Lengths and distances share one encoding (libwebp
defines `GetCopyLength` as a call to `GetCopyDistance`). Symbols below 4 are
literal; above that, the symbol selects a base and a number of extra bits. The
result is returned as a positive number *with its proof*, so callers never have
to re-establish that a distance is non-zero.

**The short-distance map.** A small distance is encoded as a position relative to
the current pixel rather than a raw distance, so that neighbours in the row above
are cheap to name. See the note on `Nat` arithmetic in `planeCodeToDistance`;
this is the one place where a naive translation from C silently changes results.

**The copy.** `copyRun` copies one pixel at a time so that a run shorter than its
own distance repeats, which is what makes LZ77 able to extend a pattern. Its two
bounds -- that the source is at or after the buffer start and the destination
ends within the buffer -- are arguments, not checks, so the copy cannot be
invoked without them. `copyRunChecked` is the one place they are established.
-/
import CODE.LeanWebP.Error
import CODE.LeanWebP.Spec.Format
import CODE.LeanWebP.Decoder.BitReader

namespace LeanWebP

open LeanWebP.Spec

namespace Lz77

variable {b : ByteArray}

/-- A length or distance decoded from its prefix symbol, carrying the proof that
it is at least 1 so callers need not re-derive it. -/
abbrev Positive := { v : Nat // 0 < v }

/-- Decode a length or distance from its prefix symbol plus extra bits.

`_hsym` is required rather than used: it bounds the extra-bit count (see
`prefixValue_extraBits_le`), without which both the shift and the bit read would
be unbounded in the symbol. Callers hold a `Fin` over a bounded alphabet, so the
proof is free at the call site. -/
def prefixValue (sym : Nat) (_hsym : sym < numDistanceCodes) (r : BitReader b) :
    Except ClosedError (Positive × BitReader b) :=
  if hsmall : sym < 4 then
    .ok (⟨sym + 1, by omega⟩, r)
  else
    let extra := (sym - 2) / 2
    let base := (2 + sym % 2) * 2 ^ extra
    do
      let (v, r') ← r.readBits extra
      return (⟨base + v.toNat + 1, by omega⟩, r')

/-- The extra-bit count never exceeds 18, so neither the shift nor the bit read
is unbounded. This is what `prefixValue`'s hypothesis buys. -/
theorem prefixValue_extraBits_le (sym : Nat) (hsym : sym < numDistanceCodes) :
    (sym - 2) / 2 ≤ 18 := by
  have : sym ≤ 39 := by
    have : numDistanceCodes = 40 := rfl
    omega
  omega

/-- Turn a plane code into a pixel distance.

Codes above the map size are literal distances offset past it. Codes within the
map name a position relative to the current pixel: a row offset in the high
nibble and a column offset of `8 - nibble` in the low one.

**On the arithmetic.** That column offset is *negative* in the reference whenever
the nibble exceeds 8, and the expression below is deliberately written
`rowOffset * xsize + 8 - colNibble` rather than `rowOffset * xsize + (8 - colNibble)`.
On `Nat` the second form truncates the inner term to zero and yields a different
distance. Adding before subtracting keeps it faithful: where the true value is at
least 1 this computes it exactly, and where it is zero or negative this gives 0
while the reference gives a negative, and both then clamp to 1. -/
def planeCodeToDistance (xsize planeCode : Nat) (hpos : 0 < planeCode) : Nat :=
  if hbig : planeCode > distanceMapSize then
    planeCode - distanceMapSize
  else
    have hidx : planeCode - 1 < codeToPlane.size := by
      rw [codeToPlane_size]
      omega
    let packed := codeToPlane[planeCode - 1]'hidx
    let rowOffset := packed / 16
    let colNibble := packed % 16
    max (rowOffset * xsize + 8 - colNibble) 1

/-- A distance is always at least 1, so a backward reference never names the
pixel being written. -/
theorem planeCodeToDistance_pos (xsize planeCode : Nat) (hpos : 0 < planeCode) :
    0 < planeCodeToDistance xsize planeCode hpos := by
  unfold planeCodeToDistance
  split
  · omega
  · exact Nat.lt_of_lt_of_le Nat.zero_lt_one (Nat.le_max_right _ _)

/-- Copy `len` entries from `pos - dist` to `pos`, one at a time.

One at a time is the point, not an inefficiency: when `dist < len` the run reads
entries it has itself just written, which is how LZ77 extends a repeating
pattern. A block move would read stale data.

Both bounds are arguments. The source index `pos - dist` is below `pos`, and the
destination runs to `pos + len ≤ n`, so every access is in range by
construction and the function contains no index check. -/
def copyRun {α : Type} {n : Nat} (buf : Vector α n) (pos dist : Nat)
    (hdist : 0 < dist) (hpos : dist ≤ pos) :
    (len : Nat) → (hend : pos + len ≤ n) → Vector α n
  | 0, _ => buf
  | len + 1, hend =>
      have hdest : pos < n := by omega
      have hsrc : pos - dist < n := by omega
      copyRun (buf.set pos (buf[pos - dist]'hsrc) hdest) (pos + 1) dist hdist
        (by omega) len (by omega)

/-- Establish the copy's two bounds, or refuse with a reason. The only place a
backward reference is validated. -/
def copyRunChecked {α : Type} {n : Nat} (buf : Vector α n) (pos dist len : Nat) :
    Except ClosedError (Vector α n) :=
  if hdist : 0 < dist then
    if hpos : dist ≤ pos then
      if hend : pos + len ≤ n then
        .ok (copyRun buf pos dist hdist hpos len hend)
      else
        .error (ClosedError.invalidReference
          "a backward reference would copy past the end of the image")
    else
      .error (ClosedError.invalidReference
        "a backward reference points before the start of the image")
  else
    .error (ClosedError.invalidReference "a backward reference distance is zero")

end Lz77
end LeanWebP
