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

namespace LeanWebPSpec

open LeanWebP

/--PRIMARY SPEC
Whenever the decoder accepts an image's header, the width and height it reports are each between 1
and 16,384 pixels.
-/
def parseHeader_dimensions : Prop :=
  ∀ {b : ByteArray} {c : Riff.Chunk b} {hdr : Header},
    parseHeader b c = .ok hdr →
    1 ≤ hdr.width ∧ hdr.width ≤ Spec.maxDimension ∧
    1 ≤ hdr.height ∧ hdr.height ≤ Spec.maxDimension

/--PRIMARY SPEC
Every section of a file that the decoder locates lies entirely inside the file: its start plus its
length never goes past the end of the file.
-/
def chunk_in_range : Prop :=
  ∀ {b : ByteArray} (c : Riff.Chunk b), c.offset + c.length ≤ b.size

/--PRIMARY SPEC
The colour cache, a small table of recently used colours, is never asked for a slot it does not
have: in a cache of 2^bits slots (bits at most 32), the slot chosen for any colour is one of them.
-/
def hashKey_lt : Prop :=
  ∀ (argb : UInt32) {bits : Nat}, bits ≤ 32 → hashKey argb bits < 2 ^ bits

/--PRIMARY SPEC
Every image holds exactly width × height pixels. In particular, an image returned by a successful
decode has exactly width × height pixels, and the pixel count it reports is that same number.
-/
def image_buffer_size : Prop :=
  (∀ (img : Image), img.pixels.size = img.width * img.height) ∧
  (∀ {cfg : Config} {b : ByteArray} {img : Image},
    decode cfg b = .ok img →
    img.pixels.size = img.width * img.height ∧ img.pixelCount = img.pixels.size)

end LeanWebPSpec
