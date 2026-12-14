/-
`webp-verify` command line interface.

Exit codes (see README):
  0  decoded successfully
  1  usage or I/O error
  2  refused: invalid, malicious or unidentified input; do not pass it to another decoder
  3  refused: a lossy VP8 file, which may be passed to another decoder
-/
import CODE.LeanWebP

open LeanWebP

def usage : String := String.intercalate "\n"
  [ "webp-verify -- verified WebP lossless decoder"
  , ""
  , "usage:"
  , "  webp-verify decode <in.webp> [-o <out>]   decode, or explain the refusal;"
  , "                                            -o writes PNG if <out> ends in .png, else PAM"
  , "  webp-verify info   <in.webp>              report format and dimensions"
  , "  webp-verify version"
  , "  webp-verify --help"
  , ""
  , "Only WebP lossless (VP8L) files are decoded. Lossy (VP8) and extended (VP8X)"
  , "files, including any with animation, an ICC profile or EXIF, are refused."
  , ""
  , "exit codes:"
  , "  0  decoded (info: format and size reported)"
  , "  1  usage error, or the input file cannot be read"
  , "  2  refused: invalid, malicious or unsupported input; do not pass it to another decoder"
  , "  3  refused: a lossy VP8 file, which may be passed to another decoder"
  , "" ]

def version : String := "webp-verify 0.1.0 (lean-webp, WebP lossless only)"

def reportError (e : DecodeError) : IO UInt32 := do
  IO.println s!"REJECT  {e.tag}: {e.message}"
  return e.exitCode

/-- Width and height of a lossy `VP8 ` key frame that is the first chunk of a RIFF/WEBP file,
if the bytes are there: 14-bit fields after the frame tag and the 9d 01 2a start code. -/
def lossySize (b : ByteArray) : Option (Nat × Nat) :=
  let byte := fun i => (b[i]?.getD 0).toNat
  if b.size ≥ 30 && byte 23 == 0x9d && byte 24 == 0x01 && byte 25 == 0x2a then
    some ((byte 26 + byte 27 * 256) % 16384, (byte 28 + byte 29 * 256) % 16384)
  else none

/-- `info` on a lossy file: say what it is, and its size, instead of only refusing it. The
exit code is still the refusal's (3), as for `decode`. -/
def showLossyInfo (b : ByteArray) (e : DecodeError) : IO UInt32 := do
  match lossySize b with
  | some (w, h) => IO.println s!"format: VP8 lossy (not supported)  size: {w}x{h}"
  | none => IO.println "format: VP8 lossy (not supported)"
  return e.exitCode

def showInfo (hdr : Header) : IO UInt32 := do
  let alpha := if hdr.hasAlphaHint then "yes" else "no"
  IO.println s!"format: VP8L lossless  size: {hdr.width}x{hdr.height}  alpha: {alpha}"
  return 0

def main (args : List String) : IO UInt32 := do
  match args with
  | ["version"] | ["--version"] => IO.println version; return 0
  | ["help"] | ["--help"] | ["-h"] => IO.print usage; return 0
  | ["info", path] =>
      if !(← System.FilePath.pathExists path) then
        IO.eprintln s!"webp-verify: cannot read {path}"
        return 1
      let bytes ← IO.FS.readBinFile path
      match inspect bytes with
      | .ok hdr => showInfo hdr
      | .error e => if e.tag == "notLossless" then showLossyInfo bytes e else reportError e
  | ["decode", path] | ["decode", path, "-o", _] =>
      if !(← System.FilePath.pathExists path) then
        IO.eprintln s!"webp-verify: cannot read {path}"
        return 1
      match decode {} (← IO.FS.readBinFile path) with
      | .ok img =>
          match args with
          | ["decode", _, "-o", out] =>
              -- PNG for a .png name (stored, so about the size of the PAM), PAM otherwise.
              IO.FS.writeBinFile out
                (if out.toLower.endsWith ".png" then toPng img else toPam img)
          | _ => pure ()
          IO.println s!"OK      decoded {img.width}x{img.height} (lossless)"
          return 0
      | .error e => reportError e
  | _ => IO.print usage; return 1
