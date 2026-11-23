/-
RIFF container parsing: locate the VP8L payload, or explain the refusal.

Every read is bounded by the actual buffer length, never by a length field from
the file. The RIFF `file size` field is therefore advisory here: a file that lies
about its own size cannot make this code read past the end of the bytes it was
given, because no read consults that field. Lengths taken from the file are only
ever used to *narrow* a window, never to widen one.
-/
import LeanWebP.Error
import LeanWebP.Spec.Format

namespace LeanWebP.Riff

open LeanWebP.Spec

/-- Little-endian 32-bit read. Total: `none` when the window is out of range. -/
def readU32LE (b : ByteArray) (off : Nat) : Option UInt32 :=
  if h : off + 4 ≤ b.size then
    let b0 := (b[off]'(by omega)).toUInt32
    let b1 := (b[off + 1]'(by omega)).toUInt32
    let b2 := (b[off + 2]'(by omega)).toUInt32
    let b3 := (b[off + 3]'(by omega)).toUInt32
    some (b0 ||| (b1 <<< 8) ||| (b2 <<< 16) ||| (b3 <<< 24))
  else
    none

/-- Four-character code at `off`. Total: `none` when out of range. -/
def tagAt (b : ByteArray) (off : Nat) : Option FourCC :=
  if h : off + 4 ≤ b.size then
    some (b[off]'(by omega), b[off + 1]'(by omega),
          b[off + 2]'(by omega), b[off + 3]'(by omega))
  else
    none

/-- A located chunk payload: a window into the input, *carrying* the proof that
it lies inside that input.

The range fact is a field rather than a theorem about `parse`, for the same
reason the size limit in `Limits.lean` is a function argument rather than a
checked condition: a consumer cannot use the window without the proof in hand,
so there is no code path that trusts an unvalidated offset. It also means the
fact survives refactoring of `parse` without a proof needing repair. -/
structure Chunk (b : ByteArray) where
  offset : Nat
  length : Nat
  inRange : offset + length ≤ b.size

/-- Byte offsets of the fixed container fields (RFC 9649, container section). -/
def riffTagOffset  : Nat := 0
def riffSizeOffset : Nat := 4
def webpTagOffset  : Nat := 8
def firstChunkOffset : Nat := 12

/-- Find the VP8L payload in a simple-format WebP file.

v1 handles the simple lossless layout: `RIFF....WEBPVP8L`. Lossy `VP8 ` and the
extended `VP8X` container are recognised and refused with a reason rather than
misparsed. Extended containers holding a still lossless image are a known v1 gap;
see LIMITS.md. -/
def parse (b : ByteArray) : Except DecodeError (Chunk b) := do
  let some riffTag := tagAt b riffTagOffset | throw .truncated
  if riffTag != ccRIFF then throw .notWebP
  let some webpTag := tagAt b webpTagOffset | throw .truncated
  if webpTag != ccWEBP then throw .notWebP
  let some chunkTag := tagAt b firstChunkOffset | throw .truncated
  if chunkTag == ccVP8 then
    -- Decided without reading a single VP8L payload byte, so the caller's other
    -- decoders may safely have this.
    throw (.notLossless "lossy VP8 bitstream")
  if chunkTag == ccVP8X then
    -- An extended container may itself wrap a VP8L chunk. Routing it onward
    -- would hand a possibly-crafted lossless stream to the decoder we are
    -- standing in front of, so it is refused instead. See LIMITS.md: this is why
    -- VP8X parsing is a safety concern here and not merely a conformance gap.
    throw (.unverifiableContainer "extended container (VP8X)")
  if chunkTag != ccVP8L then
    throw .notWebP
  let some rawLen := readU32LE b (firstChunkOffset + 4) | throw .truncated
  let payloadOffset := firstChunkOffset + 8
  let payloadLength := rawLen.toNat
  -- The declared length may exceed the file. Refuse rather than clamp: a short
  -- read would silently decode a truncated image as if it were complete.
  if hfit : payloadOffset + payloadLength > b.size then
    throw .truncated
  else
    return { offset := payloadOffset, length := payloadLength, inRange := by omega }

end LeanWebP.Riff
