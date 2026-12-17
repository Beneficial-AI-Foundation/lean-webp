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
  , "  1  usage error, or a file cannot be read or written"
  , "  2  refused: invalid, malicious or unsupported input; do not pass it to another decoder"
  , "  3  refused: a lossy VP8 file, which may be passed to another decoder"
  , "" ]

/-- The release this program is part of. Set it to the release's name before the release is tagged:
it must be the version the store, the packages and the CHANGELOG heading give. -/
def version : String := "webp-verify 0.1.0-poc.5 (lean-webp, WebP lossless only)"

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

/-- One line saying what is wrong with a command line that matches no command. -/
def usageProblem : List String → String
  | [] => "no command given"
  | ["decode"] | ["info"] => "no input file given"
  | ["decode", _, "-o"] => "-o needs an output file name"
  | "decode" :: "-o" :: _ => "the input file comes first: decode <in.webp> -o <out>"
  | "decode" :: _ :: "-o" :: _ :: extra :: _ => s!"unexpected argument '{extra}'"
  | "decode" :: _ :: extra :: _ => s!"unexpected argument '{extra}'"
  | "info" :: _ :: extra :: _ => s!"unexpected argument '{extra}'"
  | cmd :: _ =>
      if ["version", "--version", "help", "--help", "-h"].contains cmd then
        s!"{cmd} takes no arguments"
      else s!"unknown command '{cmd}'"

/-- A file name as messages show it: `''` for an empty name, which would otherwise not show. -/
def shown (name : String) : String := if name.isEmpty then "''" else name

/-- The first line of an I/O error. Lean adds a second line, `  file: PATH`, naming the path the
message already gives. -/
def ioReason (e : IO.Error) : String :=
  ((toString e).splitOn "\n").headD ""

/-- The input file's bytes, or `none` after saying why they cannot be read. -/
def readInput (path : String) : IO (Option ByteArray) := do
  if !(← System.FilePath.pathExists path) then
    IO.eprintln s!"webp-verify: cannot read {shown path}"
    return none
  if (← System.FilePath.isDir path) then
    IO.eprintln s!"webp-verify: cannot read {shown path}: it is a directory"
    return none
  try
    return some (← IO.FS.readBinFile path)
  catch e =>
    IO.eprintln s!"webp-verify: cannot read {shown path}: {ioReason e}"
    return none

/-- Whether `out` is an existing file that is the input file `path`, under another spelling or
through a symbolic link. A hard link to the input is not detected. (Windows paths are compared
without regard to the case of the letters A-Z.) -/
def isInputFile (path out : String) : IO Bool := do
  if !(← System.FilePath.pathExists out) then return false
  try
    let a := (← IO.FS.realPath path).toString
    let b := (← IO.FS.realPath out).toString
    return if System.Platform.isWindows then a.toLower == b.toLower else a == b
  catch _ =>
    return false

/-- Write the decoded image to `out`; on failure say why and return `false`. The explicit flush
reports an error (such as a full disk) that `IO.FS.writeBinFile` would leave to the handle's
finaliser, which ignores it. -/
def writeOutput (out : String) (data : ByteArray) : IO Bool := do
  try
    let h ← IO.FS.Handle.mk out .write
    h.write data
    h.flush
    return true
  catch e =>
    IO.eprintln s!"webp-verify: cannot write {shown out}: {ioReason e}"
    return false

/-- Decode `path`, and write the image to `out?` if given. A refusal is reported first (exit 2 or
3, nothing written), whatever `-o` names, so the verdict never depends on the output name. -/
def runDecode (path : String) (out? : Option String) : IO UInt32 := do
  let some bytes ← readInput path | return 1
  match decode {} bytes with
  | .ok img =>
      if let some out := out? then
        if out == "-" then
          IO.eprintln "webp-verify: -o - is not supported; give the output a file name"
          return 1
        if (← isInputFile path out) then
          IO.eprintln s!"webp-verify: {out} is the input file; give the output another name"
          return 1
        -- PNG for a .png name (stored, so about the size of the PAM), PAM otherwise.
        unless (← writeOutput out (if out.toLower.endsWith ".png" then toPng img else toPam img)) do
          return 1
      IO.println s!"OK      decoded {img.width}x{img.height} (lossless)"
      return 0
  | .error e => reportError e

def main (args : List String) : IO UInt32 := do
  match args with
  | ["version"] | ["--version"] => IO.println version; return 0
  | ["help"] | ["--help"] | ["-h"] => IO.print usage; return 0
  | ["info", path] =>
      let some bytes ← readInput path | return 1
      match inspect bytes with
      | .ok hdr => showInfo hdr
      | .error e => if e.tag == "notLossless" then showLossyInfo bytes e else reportError e
  | ["decode", path] => runDecode path none
  | ["decode", path, "-o", out] => runDecode path (some out)
  | _ =>
      IO.eprintln s!"webp-verify: {usageProblem args}"
      IO.print usage
      return 1
