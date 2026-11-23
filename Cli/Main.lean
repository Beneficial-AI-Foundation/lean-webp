/-
`webp-verify` command line interface.

Exit codes (see README):
  0  decoded successfully
  1  usage or I/O error
  2  refused: invalid or malicious bitstream
  3  refused: valid but unsupported (lossy VP8, animation, ...)
-/
import LeanWebP

open LeanWebP

def usage : String := String.intercalate "\n"
  [ "webp-verify -- verified WebP lossless decoder"
  , ""
  , "usage:"
  , "  webp-verify decode <in.webp> [-o <out.pam>]   decode, or explain the refusal"
  , "  webp-verify info   <in.webp>                  report format and dimensions"
  , "  webp-verify encode <in.pam> -o <out.webp>     encode (minimal subset; see LIMITS)"
  , "  webp-verify version"
  , "" ]

def version : String := "webp-verify 0.1.0 (lean-webp, WebP lossless only)"

def reportError (e : DecodeError) : IO UInt32 := do
  IO.println s!"REJECT  {e.tag}: {e.message}"
  IO.println "        no memory was written outside the decoder's buffers"
  return e.exitCode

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

/-- Parse a binary PAM image (the format `dwebp -pam` writes and `toPam` emits).

Only what is needed to read back a 4-channel 8-bit image; anything else is
refused rather than guessed at. -/
def fromPam (data : ByteArray) : Except String Image := do
  let marker := "ENDHDR\n".toUTF8
  let size := data.size
  let findEnd : Option Nat :=
    (List.range size).find? fun i =>
      i + marker.size ≤ size &&
        (List.range marker.size).all fun k => data[i + k]! == marker[k]!
  let some headerEnd := findEnd
    | throw "not a PAM file: no ENDHDR"
  let header := String.fromUTF8! (data.extract 0 headerEnd)
  let fields := header.splitOn "\n" |>.filterMap fun line =>
    match line.splitOn " " with
    | [key, value] => (value.toNat?).map (fun v => (key, v))
    | _ => none
  let lookup (key : String) : Except String Nat :=
    match fields.find? (fun kv => kv.1 == key) with
    | some kv => .ok kv.2
    | none => throw s!"PAM header has no {key}"
  let w ← lookup "WIDTH"
  let h ← lookup "HEIGHT"
  let depth ← lookup "DEPTH"
  if depth != 4 then
    throw s!"only 4-channel PAM is supported, got DEPTH {depth}"
  let start := headerEnd + marker.size
  if start + w * h * 4 > size then
    throw "PAM pixel data is shorter than its header declares"
  let pixels : Vector UInt32 (w * h) := Vector.ofFn fun i =>
    let o := start + i.val * 4
    let r := (data[o]!).toUInt32
    let g := (data[o + 1]!).toUInt32
    let b := (data[o + 2]!).toUInt32
    let a := (data[o + 3]!).toUInt32
    (a <<< 24) ||| (r <<< 16) ||| (g <<< 8) ||| b
  return { width := w, height := h, pixels := pixels }

def showInfo (hdr : Header) : IO UInt32 := do
  let alpha := if hdr.hasAlphaHint then "yes" else "no"
  IO.println s!"format: VP8L lossless  size: {hdr.width}x{hdr.height}  alpha: {alpha}"
  return 0

def main (args : List String) : IO UInt32 := do
  match args with
  | ["version"] | ["--version"] => IO.println version; return 0
  | ["info", path] =>
      if !(← System.FilePath.pathExists path) then
        IO.eprintln s!"webp-verify: cannot read {path}"
        return 1
      match inspect (← IO.FS.readBinFile path) with
      | .ok hdr => showInfo hdr
      | .error e => reportError e
  | ["decode", path] | ["decode", path, "-o", _] =>
      if !(← System.FilePath.pathExists path) then
        IO.eprintln s!"webp-verify: cannot read {path}"
        return 1
      match decode {} (← IO.FS.readBinFile path) with
      | .ok img =>
          match args with
          | ["decode", _, "-o", out] => IO.FS.writeBinFile out (toPam img)
          | _ => pure ()
          IO.println s!"OK      decoded {img.width}x{img.height} (lossless)"
          return 0
      | .error e => reportError e
  | ["encode", path, "-o", out] =>
      if !(← System.FilePath.pathExists path) then
        IO.eprintln s!"webp-verify: cannot read {path}"
        return 1
      match fromPam (← IO.FS.readBinFile path) with
      | .error e => IO.eprintln s!"webp-verify: {e}"; return 1
      | .ok img =>
          IO.FS.writeBinFile out (Encoder.encode img)
          IO.println s!"OK      encoded {img.width}x{img.height} (lossless, uncompressed subset)"
          return 0
  | _ => IO.print usage; return 1
