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
  , "  webp-verify decode <in.webp> [-o <out.pam>]   decode, or explain the refusal"
  , "  webp-verify info   <in.webp>                  report format and dimensions"
  , "  webp-verify version"
  , "" ]

def version : String := "webp-verify 0.1.0 (lean-webp, WebP lossless only)"

def reportError (e : DecodeError) : IO UInt32 := do
  IO.println s!"REJECT  {e.tag}: {e.message}"
  IO.println "        no memory was written outside the decoder's buffers"
  return e.exitCode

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
  | _ => IO.print usage; return 1
