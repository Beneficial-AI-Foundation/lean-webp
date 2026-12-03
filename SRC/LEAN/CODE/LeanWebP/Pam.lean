/-
Binary PAM (RGBA) output, shared by the `webp-verify` command and the unit tests.
-/
import CODE.LeanWebP.Spec.Image

namespace LeanWebP

/-- Serialise an image as binary PAM (RGBA). PAM is used rather than PNG because
it needs no compression library, and `dwebp -pam` emits the same format, so
output can be compared byte for byte against the reference. -/
def toPam (img : Image) : ByteArray := Id.run do
  let header := s!"P7\nWIDTH {img.width}\nHEIGHT {img.height}\nDEPTH 4\nMAXVAL 255\nTUPLTYPE RGB_ALPHA\nENDHDR\n"
  let mut out := header.toUTF8
  for argb in img.pixels.toArray do
    out := out
      |>.push (((argb >>> 16) &&& 0xFF).toUInt8)
      |>.push (((argb >>> 8) &&& 0xFF).toUInt8)
      |>.push ((argb &&& 0xFF).toUInt8)
      |>.push (((argb >>> 24) &&& 0xFF).toUInt8)
  return out

end LeanWebP
