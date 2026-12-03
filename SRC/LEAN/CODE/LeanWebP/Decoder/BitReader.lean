/-
A bit reader that cannot read past the end of its window.

VP8L packs bits least-significant-first within each byte, bytes in stream order
(RFC 9649 §3).

Two decisions worth noting.

**No zero-fill past the end.** libwebp lets reads run past the end, returning
zeros and setting an end-of-stream flag that the caller checks later. That
design makes "did this decode succeed" a question you answer after the fact. Here
a read that cannot be satisfied returns `truncated` immediately, so a truncated
file can never be decoded as though it were complete.

**The window is a type index.** The reader is indexed by the `ByteArray` it reads
and carries proofs that its window lies inside that array and that its position
lies inside the window. Every byte access discharges its bound from those fields,
so there is no unchecked index anywhere in the reader.
-/
import CODE.LeanWebP.Error
import CODE.LeanWebP.Decoder.Riff

namespace LeanWebP

/-- A position within a byte window of `b`, measured in bits from `start`. -/
structure BitReader (b : ByteArray) where
  /-- First byte of the window. -/
  start : Nat
  /-- One past the last byte of the window. -/
  limit : Nat
  /-- Bits consumed since `start`. -/
  pos : Nat
  /-- The window lies inside the array. -/
  hwin : limit ≤ b.size
  /-- The window is well-formed. -/
  hstart : start ≤ limit
  /-- The position lies inside the window, so `bitsRemaining` never truncates. -/
  hpos : pos ≤ (limit - start) * 8

namespace BitReader

variable {b : ByteArray}

/-- Bits left to read. Exact, because `hpos` rules out `Nat` subtraction
truncating. -/
def bitsRemaining (r : BitReader b) : Nat := (r.limit - r.start) * 8 - r.pos

/-- A reader over a located chunk, skipping `skip` leading bytes. The VP8L
bitstream begins after the one-byte signature, so callers pass `skip = 1`. -/
def ofChunk (c : Riff.Chunk b) (skip : Nat) (hskip : skip ≤ c.length) : BitReader b :=
  { start  := c.offset + skip
    limit  := c.offset + c.length
    pos    := 0
    hwin   := c.inRange
    hstart := by omega
    hpos   := by omega }

/-- A reader over an entire array. -/
def ofByteArray (b : ByteArray) : BitReader b :=
  { start  := 0
    limit  := b.size
    pos    := 0
    hwin   := Nat.le_refl _
    hstart := Nat.zero_le _
    hpos   := Nat.zero_le _ }

/-- Index of the byte holding the next bit, proved in range. -/
private theorem byte_index_lt (r : BitReader b) (h : r.pos < (r.limit - r.start) * 8) :
    r.start + r.pos / 8 < b.size := by
  have hdiv : r.pos / 8 < r.limit - r.start := by
    apply Nat.div_lt_of_lt_mul
    omega
  have := r.hwin
  have := r.hstart
  omega

/-- Read one bit. Fails rather than zero-filling at the end of the window. -/
def readBit (r : BitReader b) : Except ClosedError (UInt8 × BitReader b) :=
  if h : r.pos < (r.limit - r.start) * 8 then
    let byte := b[r.start + r.pos / 8]'(byte_index_lt r h)
    let bit := (byte >>> (UInt8.ofNat (r.pos % 8))) &&& 1
    .ok (bit, { r with pos := r.pos + 1, hpos := by omega })
  else
    .error ClosedError.truncated

/-- Read `n` bits, least significant first, as VP8L stores them.

Structural recursion on `n`, so termination needs no measure. Callers that loop
until the stream is exhausted use `bitsRemaining` together with the lemmas
below. -/
def readBits (r : BitReader b) : (n : Nat) → Except ClosedError (UInt32 × BitReader b)
  | 0 => .ok (0, r)
  | n + 1 => do
      let (bit, r₁) ← r.readBit
      let (rest, r₂) ← r₁.readBits n
      return (bit.toUInt32 ||| (rest <<< 1), r₂)

end BitReader
end LeanWebP
