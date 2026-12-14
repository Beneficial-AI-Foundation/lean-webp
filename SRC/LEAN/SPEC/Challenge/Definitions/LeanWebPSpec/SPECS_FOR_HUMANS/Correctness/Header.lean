/-
Correctness · Header.

What the decoder reads from the VP8L header, and how the image it returns relates
to that header and to the size limit.
-/
import CODE.LeanWebP.Reference
import CODE.LeanWebP.Decoder.Decode

namespace LeanWebPSpec

open LeanWebP

/--PRIMARY SPEC
The decoder accepts a VP8L header only when its chunk is at least 5 bytes long and starts with the
signature byte 0x2F. The width and height it reports are 1 plus the 14-bit fields at bits 0-13 and
14-27 of the little-endian 32-bit word that follows, its alpha hint is bit 28, and the version in
bits 29-31 is 0.
-/
def parseHeader_fields : Prop :=
  ∀ {b : ByteArray} {c : Riff.Chunk b} {hdr : Header}, parseHeader b c = .ok hdr →
    5 ≤ c.length ∧ b[c.offset]? = some Spec.vp8lSignature ∧
    ∃ bits, Riff.readU32LE b (c.offset + 1) = some bits ∧
      hdr.width = (bits &&& 0x3FFF).toNat + 1 ∧
      hdr.height = ((bits >>> 14) &&& 0x3FFF).toNat + 1 ∧
      hdr.hasAlphaHint = (((bits >>> 28) &&& 1) == 1) ∧
      ((bits >>> 29) &&& 7).toNat = Spec.supportedVersion

/--PRIMARY SPEC
A successfully decoded image has exactly the width and height its file's header declares (what
`webp-verify info` reports), and no more pixels than the configured limit.
-/
def decode_matches_header : Prop :=
  ∀ {cfg : Config} {b : ByteArray} {img : Image}, decode cfg b = .ok img →
    ∃ hdr, inspect b = .ok hdr ∧ img.width = hdr.width ∧ img.height = hdr.height ∧
      img.pixelCount ≤ cfg.maxPixels

/--PRIMARY SPEC
The size limit refuses only images over the limit: an image within the limit passes the size check,
and decoding it returns exactly what decoding the image data returns.
-/
def size_check_transparent_within_limit : Prop :=
  (∀ (hdr : Header) (cfg : Config) (h : hdr.pixelCount ≤ cfg.maxPixels),
    hdr.checkSize cfg = .ok ⟨h⟩) ∧
  (∀ (cfg : Config) (b : ByteArray) (c : Riff.Chunk b) (hdr : Header),
    locateHeader b = .ok (c, hdr) → (h : hdr.pixelCount ≤ cfg.maxPixels) →
    decode cfg b = (Fast.decodeBody cfg hdr h b c).mapError ClosedError.toError)

end LeanWebPSpec
