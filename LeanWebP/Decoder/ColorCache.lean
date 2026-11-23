/-
The colour cache: a small hash table of recently seen pixels.

A lossless stream may refer to a recent colour by cache slot instead of spelling
out its channels. The cache is a direct-mapped table of `2^bits` entries, keyed
by a hash of the pixel.

Two range facts are structural here, and both correspond to an out-of-bounds
*read* in a C implementation rather than a write -- quieter, but just as wrong.

* **The hash lands in the table.** The key is a 32-bit value shifted right by
  `32 - bits`, so it has at most `bits` significant bits. `hashKey_lt` proves
  that, and `insert` uses the proof directly, so the cache has no bounds check.
* **A cache reference names a real slot.** Cache references live at the top of
  the green alphabet, whose size *is* `280 + 2^bits` when a cache is in use. So a
  green symbol's own `Fin` bound already implies its cache index is in range --
  `classify` extracts that rather than re-checking it.
-/
import LeanWebP.Error
import LeanWebP.Spec.Format

namespace LeanWebP

/-- libwebp's `kHashMul`.

The multiplication deliberately wraps: the reference marks `VP8LHashPix` with
`WEBP_UBSAN_IGNORE_UNSIGNED_OVERFLOW`, and `UInt32` multiplication in Lean wraps
identically, so no special handling is needed to match it. -/
def hashMul : UInt32 := 0x1e35a7bd

/-- Hash a pixel to a cache slot: `(argb * kHashMul) >> (32 - bits)`. -/
def hashKey (argb : UInt32) (bits : Nat) : Nat :=
  (argb * hashMul).toNat / 2 ^ (32 - bits)

/-- Any 32-bit value shifted right by `32 - bits` fits in `bits` bits, so the
hash always names a slot that exists. -/
theorem hashKey_lt (argb : UInt32) {bits : Nat} (h : bits ≤ 32) :
    hashKey argb bits < 2 ^ bits := by
  have hv : (argb * hashMul).toNat < 2 ^ 32 := by
    have h' := UInt32.toNat_lt_size (argb * hashMul)
    simp only [UInt32.size] at h'
    omega
  have hsplit : (2 : Nat) ^ 32 = 2 ^ (32 - bits) * 2 ^ bits := by
    rw [← Nat.pow_add]
    congr 1
    omega
  apply Nat.div_lt_of_lt_mul
  rw [← hsplit]
  exact hv

/-- A direct-mapped cache of `2^bits` pixels. -/
structure ColorCache (bits : Nat) where
  colors : Vector UInt32 (2 ^ bits)

namespace ColorCache

/-- All slots start black and transparent, as in the reference. -/
def empty (bits : Nat) : ColorCache bits := ⟨Vector.replicate (2 ^ bits) 0⟩

/-- Record a pixel. No bounds check: the index comes with its proof. -/
def insert {bits : Nat} (cc : ColorCache bits) (hb : bits ≤ 32) (argb : UInt32) :
    ColorCache bits :=
  ⟨cc.colors.set (hashKey argb bits) argb (hashKey_lt argb hb)⟩

/-- Read a slot, given a proof it exists. -/
def lookup {bits : Nat} (cc : ColorCache bits) (key : Nat) (h : key < 2 ^ bits) : UInt32 :=
  cc.colors[key]'h

/-- A pixel just inserted is the one found at its own key. -/
theorem lookup_insert {bits : Nat} (cc : ColorCache bits) (hb : bits ≤ 32) (argb : UInt32) :
    (cc.insert hb argb).lookup (hashKey argb bits) (hashKey_lt argb hb) = argb := by
  simp [insert, lookup]

end ColorCache

/-- Where cache references begin in the green alphabet: after the 256 literal
values and the 24 length codes. -/
def cacheCodeBase : Nat := Spec.numLiteralCodes + Spec.numLengthCodes

/-- Size of the green-channel alphabet when a cache of `bits` is in use. The
reference computes the same value by adding `1 << color_cache_bits` to the base
alphabet size. -/
def greenAlphabetSize (bits : Nat) : Nat := cacheCodeBase + 2 ^ bits

/-- What a green-channel symbol means. Each case carries whatever range proof its
payload needs, so no consumer re-derives one. -/
inductive GreenSymbol (bits : Nat) where
  /-- A literal green channel value, 0..255. -/
  | literal (green : UInt32)
  /-- A backward reference whose length is given by this length symbol. -/
  | lengthCode (sym : Nat) (h : sym < Spec.numLengthCodes)
  /-- A reference to a colour cache slot. -/
  | cacheRef (key : Nat) (h : key < 2 ^ bits)

/-- Classify a green symbol. The three ranges partition the alphabet exactly, so
this is total with no error case -- the symbol's own bound supplies every proof. -/
def classifyGreen {bits : Nat} (s : Fin (greenAlphabetSize bits)) : GreenSymbol bits :=
  if hlit : s.val < Spec.numLiteralCodes then
    .literal (UInt32.ofNat s.val)
  else if hlen : s.val < cacheCodeBase then
    .lengthCode (s.val - Spec.numLiteralCodes) (by
      simp only [cacheCodeBase, Spec.numLiteralCodes, Spec.numLengthCodes] at *
      omega)
  else
    .cacheRef (s.val - cacheCodeBase) (by
      have hs := s.isLt
      simp only [greenAlphabetSize] at hs
      omega)

end LeanWebP
