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

/-- A direct-mapped cache of `size` pixels.

Indexed by slot count rather than bit count so that "this stream declares no
cache" is the honest value `ColorCache 0` rather than a one-slot table that is
never read. `hsize` ties the slot count to the hash width, which is what lets
`insert` discharge its index from `hashKey_lt`. -/
structure ColorCache (size : Nat) where
  /-- Hash width. Meaningful only when `size` is non-zero. -/
  bits : Nat
  hbits : bits ≤ 32
  hsize : size = 0 ∨ size = 2 ^ bits
  slots : Vector UInt32 size

namespace ColorCache

/-- The cache of a stream that declares none. No slot exists to be read, and the
green alphabet it belongs to admits no cache reference. -/
def absent : ColorCache 0 :=
  { bits := 0, hbits := by omega, hsize := .inl rfl, slots := Vector.replicate 0 0 }

/-- An empty cache of `2^bits` slots, all black and transparent as in the
reference. -/
def empty (bits : Nat) (hbits : bits ≤ 32) : ColorCache (2 ^ bits) :=
  { bits := bits, hbits := hbits, hsize := .inr rfl,
    slots := Vector.replicate (2 ^ bits) 0 }

/-- Record a pixel. A cache with no slots records nothing; otherwise the index
comes with its proof, so there is no bounds check. -/
def insert {size : Nat} (cc : ColorCache size) (argb : UInt32) : ColorCache size :=
  if hz : size = 0 then
    cc
  else
    have hpow : size = 2 ^ cc.bits := by
      rcases cc.hsize with h0 | h2
      · exact absurd h0 hz
      · exact h2
    have hk : hashKey argb cc.bits < size := by
      -- Rewritten in the hypothesis, not the goal: `size` also appears in `cc`'s
      -- own type, so rewriting the goal leaves the motive ill-typed.
      have h := hashKey_lt argb cc.hbits
      rw [← hpow] at h
      exact h
    { cc with slots := cc.slots.set (hashKey argb cc.bits) argb hk }

/-- Read a slot, given a proof it exists. -/
def lookup {size : Nat} (cc : ColorCache size) (key : Nat) (h : key < size) : UInt32 :=
  cc.slots[key]'h

/-- A cache with no slots is unchanged by insertion, so the no-cache case needs
no special handling at the call site. -/
theorem insert_absent (argb : UInt32) : absent.insert argb = absent := rfl

end ColorCache

/-- Where cache references begin in the green alphabet: after the 256 literal
values and the 24 length codes. -/
def cacheCodeBase : Nat := Spec.numLiteralCodes + Spec.numLengthCodes

/-- Size of the green-channel alphabet for a given colour cache size. The
reference computes the same value by adding `1 << color_cache_bits` to the base
alphabet size.

Indexed by cache *size* rather than bit count so that a stream declaring no cache
gives an alphabet of exactly `cacheCodeBase`, and a cache reference is then not
merely invalid but unrepresentable -- `classifyGreen` cannot return one. -/
def greenAlphabetSize (cacheSize : Nat) : Nat := cacheCodeBase + cacheSize

/-- What a green-channel symbol means. Each case carries whatever range proof its
payload needs, so no consumer re-derives one. -/
inductive GreenSymbol (cacheSize : Nat) where
  /-- A literal green channel value, 0..255. -/
  | literal (green : UInt32)
  /-- A backward reference whose length is given by this length symbol. -/
  | lengthCode (sym : Nat) (h : sym < Spec.numLengthCodes)
  /-- A reference to a colour cache slot. -/
  | cacheRef (key : Nat) (h : key < cacheSize)

/-- Classify a green symbol. The three ranges partition the alphabet exactly, so
this is total with no error case -- the symbol's own bound supplies every proof. -/
def classifyGreen {cacheSize : Nat} (s : Fin (greenAlphabetSize cacheSize)) :
    GreenSymbol cacheSize :=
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
