/-
Stability · Bounds.

Facts that keep every read and write of the decoder inside the data it was given
or the memory it set aside: the image size read from a file is within the
format's limits, every located piece of the file lies inside the file, every
colour-cache slot exists, and every decoded image has exactly as many pixels as
its width times its height.
-/
import CODE.LeanWebP.Reference
import CODE.LeanWebP.Decoder.Decode
import CODE.LeanWebP.Decoder.ColorCache
import CODE.LeanWebP.Decoder.Fast.Pixels

namespace LeanWebPSpec

open LeanWebP

/--PRIMARY SPEC
Whenever the decoder accepts an image's header, the width and height it reports are each between 1
and 16,384 pixels. This holds for the header reader, for the header-only report (`inspect`), and for
every image a successful decode returns.
-/
def parseHeader_dimensions : Prop :=
  (∀ {b : ByteArray} {c : Riff.Chunk b} {hdr : Header},
    parseHeader b c = .ok hdr →
    1 ≤ hdr.width ∧ hdr.width ≤ Spec.maxDimension ∧
    1 ≤ hdr.height ∧ hdr.height ≤ Spec.maxDimension) ∧
  (∀ {b : ByteArray} {hdr : Header},
    inspect b = .ok hdr →
    1 ≤ hdr.width ∧ hdr.width ≤ Spec.maxDimension ∧
    1 ≤ hdr.height ∧ hdr.height ≤ Spec.maxDimension) ∧
  (∀ {cfg : Config} {b : ByteArray} {img : Image},
    decode cfg b = .ok img →
    1 ≤ img.width ∧ img.width ≤ Spec.maxDimension ∧
    1 ≤ img.height ∧ img.height ≤ Spec.maxDimension)

/--PRIMARY SPEC
Every section of a file that the decoder locates lies entirely inside the file: its start plus its
length never goes past the end of the file.
-/
def chunk_in_range : Prop :=
  ∀ {b : ByteArray} (c : Riff.Chunk b), c.offset + c.length ≤ b.size

/--PRIMARY SPEC
The colour cache, a small table of recently used colours, never stores a colour in a slot it does
not have: in a cache of 2^bits slots, the slot chosen for any colour is one of them. This holds for
the reference slot function and for the two the decoder runs. (Cache lookups are kept in range by
the type of the symbol that names them.)
-/
def hashKey_lt : Prop :=
  (∀ (argb : UInt32) {bits : Nat}, bits ≤ 32 → hashKey argb bits < 2 ^ bits) ∧
  (∀ (argb : UInt32) {bits : Nat}, bits ≤ 32 → Fast.ColorCache.hashKey argb bits < 2 ^ bits) ∧
  (∀ (argb shift : UInt32) {bits : Nat}, 0 < bits → bits ≤ 32 → shift.toNat = 32 - bits →
    (Fast.RunSlots.slotIndex argb shift).toNat < 2 ^ bits)

/--PRIMARY SPEC
Every image's pixel array holds exactly width × height pixels. In particular, the pixel array of an
image returned by a successful decode has exactly width × height entries, and the pixel count it
reports is that same number.
-/
def image_buffer_size : Prop :=
  (∀ (img : Image), img.pixels.toArray.size = img.width * img.height) ∧
  (∀ {cfg : Config} {b : ByteArray} {img : Image},
    decode cfg b = .ok img →
    img.pixels.toArray.size = img.width * img.height ∧
      img.pixelCount = img.pixels.toArray.size)

end LeanWebPSpec
