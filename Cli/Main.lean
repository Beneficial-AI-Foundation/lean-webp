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
  , "  webp-verify decode <in.webp> [-o <out.png>]   decode, or explain the refusal"
  , "  webp-verify info   <in.webp>                  report format and dimensions"
  , "  webp-verify version"
  , "" ]

def version : String := "webp-verify 0.1.0 (lean-webp, WebP lossless only)"

/-- Decoding is not wired up yet: the bitstream reader lands on days 2-6.
Returning `.unsupported` keeps the CLI honest in the meantime rather than
pretending to decode. -/
def notYetImplemented : DecodeError :=
  .unsupported "decoder core not implemented yet (sprint day 1 skeleton)"

def reportError (e : DecodeError) : IO UInt32 := do
  IO.println s!"REJECT  {e.tag}: {e.message}"
  IO.println "        no memory was written outside the decoder's buffers"
  return e.exitCode

def main (args : List String) : IO UInt32 := do
  match args with
  | ["version"] | ["--version"] => IO.println version; return 0
  | ["info", path] | ["decode", path] =>
      if !(← System.FilePath.pathExists path) then
        IO.eprintln s!"webp-verify: cannot read {path}"
        return 1
      let _bytes ← IO.FS.readBinFile path
      reportError notYetImplemented
  | _ => IO.print usage; return 1
