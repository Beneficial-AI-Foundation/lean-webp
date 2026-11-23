/-
Unit checks for the decoder core.

Deliberately hand-computed rather than generated: each expected value below was
worked out from RFC 9649 §3 by hand, so these tests can disagree with the
implementation. Generated round-trip tests cannot catch a decoder and an encoder
that are wrong in the same direction; the conformance and differential suites
against libwebp cover large-scale agreement separately.

Every check renders its subject to a string and compares against a literal, so a
failure prints what was expected and what happened.
-/
import LeanWebP

open LeanWebP

/-- `none` means the check passed. -/
abbrev Check := Option String

def expectEq (name got expected : String) : Check :=
  if got == expected then none else some s!"{name}\n        expected: {expected}\n        got:      {got}"

def bytes (bs : List UInt8) : ByteArray := ⟨bs.toArray⟩

def vec {n : Nat} (xs : Array Nat) (h : xs.size = n := by rfl) : Vector Nat n := ⟨xs, h⟩

/-- Read `n` bits from a fresh reader, rendering value and bits left. -/
def readBitsOf (bs : List UInt8) (n : Nat) : String :=
  match (BitReader.ofByteArray (bytes bs)).readBits n with
  | .ok (v, r) => s!"{v} remaining {r.bitsRemaining}"
  | .error e => s!"error {e.val.tag}"

/-- Decode `count` symbols with `pc`, rendering the symbol list. -/
def decodeMany {n : Nat} (pc : PrefixCode n) (bs : List UInt8) (count : Nat) : String :=
  let b := bytes bs
  let rec go (r : BitReader b) (k : Nat) (acc : List Nat) : String :=
    match k with
    | 0 => toString acc.reverse
    | k + 1 =>
        match pc.decodeSymbol r with
        | .ok (s, r') => go r' k (s.val :: acc)
        | .error e => s!"error {e.val.tag}"
  go (BitReader.ofByteArray b) count []

/-- Render what `build` did with a length assignment. -/
def buildOf {n : Nat} (lengths : Vector Nat n) : String :=
  match PrefixCode.build lengths with
  | .ok (.single _) => "built single"
  | .ok (.canonical _ syms) => s!"built canonical over {syms.size} symbols"
  | .error e => s!"error {e.val.tag}"

/- The bit reader takes the least significant bit of each byte first and bytes in
stream order, so a 16-bit read is little-endian. 0xB1 = 0b10110001. -/
def bitReaderChecks : List Check :=
  [ expectEq "readBits 8 of 0xB1" (readBitsOf [0xB1] 8) "177 remaining 0"
  , expectEq "readBits 3 of 0xB1" (readBitsOf [0xB1] 3) "1 remaining 5"
  , expectEq "readBits 16 spans two bytes, little-endian"
      (readBitsOf [0x34, 0x12] 16) "4660 remaining 0"
  , expectEq "readBits 0 consumes nothing" (readBitsOf [0xB1] 0) "0 remaining 8"
  , expectEq "9 bits from 1 byte is refused" (readBitsOf [0xFF] 9) "error truncated"
  , expectEq "reading from empty input is refused" (readBitsOf [] 1) "error truncated"
  ]

/- Lengths [2,1,3,3] give canonical codes: symbol 1 -> "0", symbol 0 -> "10",
symbol 2 -> "110", symbol 3 -> "111". Decoding 1,0,2,3 needs the bit sequence
0 | 1,0 | 1,1,0 | 1,1,1, which packs least-significant-first into 0xDA 0x01. -/
def prefixCodeChecks : List Check :=
  let lens : Vector Nat 4 := vec #[2,1,3,3]
  let decoded :=
    match PrefixCode.build lens with
    | .ok pc => decodeMany pc [0xDA, 0x01] 4
    | .error e => s!"error {e.val.tag}"
  [ expectEq "canonical decode of a hand-built code" decoded "[1, 0, 2, 3]"
  , expectEq "complete lengths build" (buildOf lens) "built canonical over 4 symbols"
  , expectEq "over-subscribed lengths are refused"
      (buildOf (vec (n := 3) #[1,1,1])) "error invalidHuffman"
  , expectEq "incomplete lengths are refused"
      (buildOf (vec (n := 2) #[1,2])) "error invalidHuffman"
  , expectEq "one coded symbol is a zero-bit code, as in libwebp"
      (buildOf (vec (n := 3) #[0,5,0])) "built single"
  , expectEq "a length above 15 is refused"
      (buildOf (vec (n := 2) #[16,1])) "error invalidHuffman"
  , expectEq "an assignment coding nothing is refused"
      (buildOf (vec (n := 3) #[0,0,0])) "error invalidHuffman"
  ]

/-- Render what `readPrefixCode` produced, and how many bits it consumed. -/
def readPrefixCodeOf (numSymbols : Nat) (bs : List UInt8) : String :=
  let b := bytes bs
  match CodeLengths.readPrefixCode numSymbols (BitReader.ofByteArray b) with
  | .ok (.single s, r) => s!"single {s.val}, {r.pos} bits"
  | .ok (.canonical _ syms, r) =>
      s!"canonical {syms.map Fin.val |>.toList}, {r.pos} bits"
  | .error e => s!"error {e.val.tag}"

/-- Read a prefix code, then decode `count` symbols with it. -/
def readThenDecode (numSymbols : Nat) (bs : List UInt8) (count : Nat) : String :=
  let b := bytes bs
  match CodeLengths.readPrefixCode numSymbols (BitReader.ofByteArray b) with
  | .error e => s!"error {e.val.tag}"
  | .ok (pc, r) =>
      let rec go (r : BitReader b) (k : Nat) (acc : List Nat) : String :=
        match k with
        | 0 => toString acc.reverse
        | k + 1 =>
            match pc.decodeSymbol r with
            | .ok (s, r') => go r' k (s.val :: acc)
            | .error e => s!"error {e.val.tag}"
      go r count []

/- Hand-built bitstreams, least-significant-bit first within each byte.

  simple, two symbols, 1-bit first symbol = 1, 8-bit second symbol = 0
    bits  1 | 1 | 0 | 1 | 00000000                     -> 0x0B 0x00
  Canonical order sorts by symbol within a length, so symbol 0 takes code 0 and
  symbol 1 takes code 1 -- the opposite of the order they were read in.

  simple, one symbol, 1-bit symbol = 1
    bits  1 | 0 | 0 | 1                                -> 0x09

  simple, one symbol, 8-bit symbol = 200, against a 4-symbol alphabet
    bits  1 | 0 | 1 | 00010011                         -> 0x45 0x06

  normal, 4 code-length codes, lengths 0,0,1,1 for slots 17,18,0,1, no
  max_symbol, then two length-1 symbols
    bits  0 | 0000 | 000 000 100 100 | 0 | 1 1         -> 0x00 0x48 0x0C
-/
def prefixCodeReadChecks : List Check :=
  [ expectEq "simple form, two symbols, canonical order by symbol"
      (readPrefixCodeOf 4 [0x0B, 0x00]) "canonical [0, 1], 12 bits"
  , expectEq "a code read from the stream then decodes from the same reader"
      -- The four bits left in byte 0 after the 12-bit code are zeros, and
      -- symbol 0 holds code 0, so both decoded symbols are 0.
      (readThenDecode 4 [0x0B, 0x00] 2) "[0, 0]"
  , expectEq "simple form, one symbol, is a zero-bit code"
      (readPrefixCodeOf 4 [0x09]) "single 1, 4 bits"
  , expectEq "simple form refuses a symbol outside the alphabet"
      (readPrefixCodeOf 4 [0x45, 0x06]) "error invalidHuffman"
  , expectEq "normal form reads code lengths through the code-length code"
      (readPrefixCodeOf 2 [0x00, 0x48, 0x0C]) "canonical [0, 1], 20 bits"
  ]

/-- Render a header inspection. -/
def inspectOf (b : ByteArray) : String :=
  match inspect b with
  | .ok hdr => s!"{hdr.width}x{hdr.height}"
  | .error e => s!"{e.tag} ({reprStr e.disposition})"

/-- Render a full decode. -/
def decodeOf (b : ByteArray) : String :=
  match decode {} b with
  | .ok img => s!"decoded {img.width}x{img.height}"
  | .error e => s!"{e.tag} ({reprStr e.disposition})"

def fileChecks : IO (List Check) := do
  let dir : System.FilePath := "tests/ffi/samples"
  let lossless  ← IO.FS.readBinFile (dir / "lossless-64x48.webp")
  let bomb      ← IO.FS.readBinFile (dir / "declared-16384x16384.webp")
  let lossy     ← IO.FS.readBinFile (dir / "lossy-vp8.webp")
  let notWebP   ← IO.FS.readBinFile (dir / "not-a-webp.webp")
  let truncated ← IO.FS.readBinFile (dir / "truncated.webp")
  return [
      expectEq "libwebp's lossless sample reports its dimensions"
        (inspectOf lossless) "64x48"
    , expectEq "an oversized declaration is refused before allocation"
        (decodeOf bomb) "tooLarge (LeanWebP.Disposition.rejected)"
    , expectEq "a lossy file may be routed to another decoder"
        (inspectOf lossy) "notLossless (LeanWebP.Disposition.notLossless)"
    , expectEq "a non-WebP file may be routed to another decoder"
        (inspectOf notWebP) "notWebP (LeanWebP.Disposition.notLossless)"
    , expectEq "a truncated file fails closed"
        (inspectOf truncated) "truncated (LeanWebP.Disposition.rejected)"
    ]

def main : IO UInt32 := do
  let checks := bitReaderChecks ++ prefixCodeChecks ++ prefixCodeReadChecks ++ (← fileChecks)
  let failures := checks.filterMap id
  for f in failures do
    IO.eprintln s!"FAIL  {f}"
  if failures.isEmpty then
    IO.println s!"all {checks.length} unit checks passed"
    return 0
  else
    IO.eprintln s!"\n{failures.length} of {checks.length} checks failed"
    return 1
