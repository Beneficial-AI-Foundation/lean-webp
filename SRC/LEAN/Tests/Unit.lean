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
import CODE.LeanWebP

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
  match Fast.PrefixCode.build lengths with
  | .ok (.single _) => "built single"
  | .ok (.canonical _ syms _) => s!"built canonical over {syms.size} symbols"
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
    match Fast.PrefixCode.build lens with
    | .ok pc => decodeMany pc [0xDA, 0x01] 4
    | .error e => s!"error {e.val.tag}"
  let sparse := Fast.PrefixCode.build (vec (n := 7) #[3,0,3,1,0,3,3])
  let conflicting := Fast.PrefixCode.build (vec (n := 4) #[1,1,1,16])
  let singleton := Fast.PrefixCode.build (vec (n := 3) #[0,15,0])
  [ expectEq "canonical decode of a hand-built code" decoded "[1, 0, 2, 3]"
  , expectEq "sparse canonical lengths skip empty classes and keep symbol order within a class"
      (match sparse with
       | .ok (.canonical _ symbols _) => toString (symbols.map Fin.val).toList
       | _ => "expected a canonical code") "[3, 0, 2, 5, 6]"
  , expectEq "over-length refusal takes precedence over an over-subscribed first class"
      (match conflicting with
       | .error e => e.val.message
       | .ok _ => "unexpected code") "invalid prefix code: a code length exceeds the maximum of 15"
  , expectEq "a singleton in the last class repeatedly decodes from an empty window"
      (match singleton with
       | .ok pc => decodeMany pc [] 3
       | .error e => e.val.message) "[1, 1, 1]"
  , expectEq "empty alphabet has sixteen zero counters"
      (toString (Fast.PrefixCode.countsOf (vec (n := 0) #[])).toArray.toList)
      "[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]"
  , expectEq "histogram counts zero and fifteen and skips all out-of-range lengths"
      (toString (Fast.PrefixCode.countsOf
        (vec (n := 8) #[0, 16, 15, 1, 0, 2^70, 15, 0])).toArray.toList)
      "[3, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2]"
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

/-- Observe the exact error text and descriptor from the public normal-code builder. -/
private def normalCodeOf (lengths : Array Nat) : String :=
  match Fast.PrefixCode.build lengths.toVector with
  | .ok (.single s) => s!"single {s.val}"
  | .ok (.canonical counts syms _) => s!"{counts.toArray.toList} {syms.map Fin.val |>.toList}"
  | .error e =>
    match e.val with
    | .invalidHuffman reason => reason
    | other => other.tag

private def normalBuilderChecks : List Check :=
  [expectEq "late invalid length wins over an earlier overfull class"
     (normalCodeOf #[1, 1, 1, 0, 2^70]) "a code length exceeds the maximum of 15",
   expectEq "overfull second class reports exact counts"
     (normalCodeOf #[1, 2, 2, 0, 2]) "over-subscribed at length 2: 3 codes need more space than the 2 available",
   expectEq "incomplete nonempty code preserves its refusal"
     (normalCodeOf #[3, 0, 3]) "incomplete code: the length assignment does not saturate the code space",
   expectEq "empty alphabet has no coded symbol" (normalCodeOf #[]) "no symbol is assigned a code",
   expectEq "single length-fifteen symbol after zeros" (normalCodeOf #[0, 0, 15, 0]) "single 2",
   expectEq "mixed lengths retain stable ties and the uncoded slot"
     (normalCodeOf #[3, 1, 0, 3, 2]) "[1, 1, 1, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] [1, 4, 0, 3]"]

/-- Render what `readPrefixCode` produced, and how many bits it consumed. -/
def readPrefixCodeOf (numSymbols : Nat) (bs : List UInt8) : String :=
  let b := bytes bs
  match Fast.CodeLengths.readPrefixCode numSymbols (BitReader.ofByteArray b) with
  | .ok (.single s, r) => s!"single {s.val}, {r.pos} bits"
  | .ok (.canonical _ syms _, r) =>
      s!"canonical {syms.map Fin.val |>.toList}, {r.pos} bits"
  | .error e => s!"error {e.val.tag}"

/-- Place the low `available` bits of a simple prefix header at the exact end
of a logical byte window. The backing array always contains trailing bytes. -/
private def simpleWindow (alphabet header available : Nat) : String := Id.run do
  let offset := (8 - available % 8) % 8
  let word := header <<< offset
  let data := bytes [0xff, word.toUInt8, (word >>> 8).toUInt8, (word >>> 16).toUInt8,
                     (word >>> 24).toUInt8, 0xff]
  let limit := 1 + (offset + available) / 8
  if h : limit ≤ data.size ∧ 1 ≤ limit ∧ offset ≤ (limit - 1) * 8 then
    let reader : BitReader data := ⟨1, limit, offset, h.1, h.2.1, h.2.2⟩
    match Fast.CodeLengths.readPrefixCode alphabet reader with
    | .error e =>
      match e.val with
      | .invalidHuffman reason => return reason
      | other => return other.tag
    | .ok (.single symbol, after) =>
      match (PrefixCode.single symbol).decodeSymbol after with
      | .ok (value, next) => return s!"single {value.val}, consumed {after.pos - offset}+{next.pos - after.pos}"
      | .error e => return e.val.tag
    | .ok (.canonical counts order _, after) =>
      return s!"{order.map Fin.val |>.toList}, uncoded {counts[0]}, consumed {after.pos - offset}"
  return "invalid test window"

private def simpleHeaderChecks : List Check :=
  -- Low bits 111 select the simple, two-symbol, wide-first form.
  let pair := 7 + (255 <<< 3) + (42 <<< 11)
  [expectEq "wide pair reverses header order" (simpleWindow 280 pair 19)
      "[42, 255], uncoded 278, consumed 19",
   expectEq "wide second matches first at end of window" (simpleWindow 256 (7 + (255 <<< 3) + (255 <<< 11)) 19)
      "single 255, consumed 19+0",
   expectEq "wide singleton at maximum byte value" (simpleWindow 256 (5 + (255 <<< 3)) 11)
      "single 255, consumed 11+0",
   expectEq "zero symbol in empty alphabet" (simpleWindow 0 1 4)
      "simple code names symbol 0, outside the 0-symbol alphabet",
   expectEq "first symbol error precedes missing second field" (simpleWindow 255 pair 11)
      "simple code names symbol 255, outside the 255-symbol alphabet",
   expectEq "second symbol error retains exact payload" (simpleWindow 42 (3 + (42 <<< 4)) 12)
      "simple code names symbol 42, outside the 42-symbol alphabet"] ++
  (List.range 19).map fun available =>
    expectEq s!"truncated wide pair with {available} remaining bits" (simpleWindow 256 pair available) "truncated"

/-- Read a prefix code, then decode `count` symbols with it. -/
def readThenDecode (numSymbols : Nat) (bs : List UInt8) (count : Nat) : String :=
  let b := bytes bs
  match Fast.CodeLengths.readPrefixCode numSymbols (BitReader.ofByteArray b) with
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

/-- Render a prefix-coded length or distance read from `bs`. -/
def prefixValueOf (sym : Nat) (bs : List UInt8) : String :=
  if h : sym < Spec.numDistanceCodes then
    match Lz77.prefixValue sym h (BitReader.ofByteArray (bytes bs)) with
    | .ok (v, _) => toString v.val
    | .error e => s!"error {e.val.tag}"
  else "symbol out of range"

/-- Render a plane code resolved against a row width. -/
def distanceOf (xsize planeCode : Nat) : String :=
  if h : 0 < planeCode then toString (Lz77.planeCodeToDistance xsize planeCode h)
  else "zero plane code"

/-- Render a backward-reference copy over a small buffer. -/
def copyOf (initial : List Nat) (pos dist len : Nat) : String :=
  let v : Vector Nat initial.length := ⟨initial.toArray, by simp⟩
  match Lz77.copyRunChecked v pos dist len with
  | .ok out => toString out.toArray.toList
  | .error e => s!"error {e.val.tag}"

/- Length and distance share one encoding: symbols under 4 are literal, above
that the symbol picks a base and an extra-bit count. The published VP8L length
table is 1, 2, 3, 4, 5-6, 7-8, 9-12, 13-16, ... -/
def prefixValueChecks : List Check :=
  [ expectEq "symbol 0 is a literal 1" (prefixValueOf 0 []) "1"
  , expectEq "symbol 3 is a literal 4" (prefixValueOf 3 []) "4"
  , expectEq "symbol 4 with a zero extra bit is 5" (prefixValueOf 4 [0x00]) "5"
  , expectEq "symbol 4 with a one extra bit is 6" (prefixValueOf 4 [0x01]) "6"
  , expectEq "symbol 5 with a zero extra bit is 7" (prefixValueOf 5 [0x00]) "7"
  , expectEq "symbol 6 with zero extra bits is 9" (prefixValueOf 6 [0x00]) "9"
  , expectEq "symbol 7 with zero extra bits is 13" (prefixValueOf 7 [0x00]) "13"
  , expectEq "a symbol needing bits that are not there is refused"
      (prefixValueOf 7 []) "error truncated"
  ]

/- The short-distance map names a pixel relative to the current one. Plane code 1
is the pixel directly above (distance = row width); code 2 is the pixel to the
left; code 4 is above-and-to-the-right, which is the case where the reference's
column offset goes negative. -/
def distanceChecks : List Check :=
  [ expectEq "codes past the map are literal distances" (distanceOf 16 121) "1"
  , expectEq "plane code 1 is the pixel directly above" (distanceOf 16 1) "16"
  , expectEq "plane code 2 is the pixel to the left" (distanceOf 16 2) "1"
  , expectEq "plane code 4 reaches above and to the right" (distanceOf 16 4) "15"
  , expectEq "a negative column offset still resolves" (distanceOf 16 80) "9"
  , expectEq "a narrow image clamps to at least 1" (distanceOf 4 80) "1"
  , expectEq "a one-pixel-wide image clamps to at least 1" (distanceOf 1 4) "1"
  ]

/- A run shorter than its own distance repeats, which is how LZ77 extends a
pattern. A block move would read stale data instead. -/
def copyChecks : List Check :=
  [ expectEq "a run repeats its own output"
      (copyOf [1,2,3,0,0,0,0] 3 3 4) "[1, 2, 3, 1, 2, 3, 1]"
  , expectEq "distance 1 extends a single value"
      (copyOf [5,0,0,0] 1 1 3) "[5, 5, 5, 5]"
  , expectEq "a non-overlapping run copies plainly"
      (copyOf [7,8,0,0] 2 2 2) "[7, 8, 7, 8]"
  , expectEq "a zero distance is refused"
      (copyOf [1,2,0,0] 2 0 2) "error invalidReference"
  , expectEq "a reference before the start is refused"
      (copyOf [1,2,0,0] 1 2 2) "error invalidReference"
  , expectEq "a run past the end is refused"
      (copyOf [1,2,0,0] 2 1 3) "error invalidReference"
  ]

/-- Render a classified green symbol over a 16-slot cache (alphabet 280 + 16). -/
def classifyOf (v : Nat) : String :=
  if h : v < greenAlphabetSize 16 then
    match classifyGreen (cacheSize := 16) ⟨v, h⟩ with
    | .literal g => s!"literal {g}"
    | .lengthCode s _ => s!"length {s}"
    | .cacheRef k _ => s!"cache {k}"
  else "outside the alphabet"

/-- Start at offset two, copy four pixels from distance two, then read slot zero.
The copied pixels 1 and 2 both hash to zero in a one-bit cache. -/
private def overlappingCacheRead : String :=
  let group (green : Fin (greenAlphabetSize 2)) : GroupCodes 2 :=
    { green := .single green, red := .single ⟨0, by decide⟩, blue := .single ⟨0, by decide⟩,
      alpha := .single ⟨0, by decide⟩, dist := .single ⟨0, by decide⟩ }
  let sel : CodeSelector 2 :=
    { groups := #[group ⟨259, by decide⟩, group ⟨280, by decide⟩],
      entropy := #[0, 1], precision := 1, entropyWidth := 1 }
  let pixels : Vector UInt32 7 := ⟨#[1, 2, 0, 0, 0, 0, 0], rfl⟩
  match Fast.Pixels.decodePixels 2 sel (BitReader.ofByteArray (bytes [])) pixels
      (ColorCache.empty 1 (by decide)) 2 with
  | .ok (out, r) => s!"{out.toArray.toList} at bit {r.pos}"
  | .error e => e.val.message

/- The hash is a wrapping 32-bit multiply by kHashMul, shifted right by
32 - bits. Expected values computed independently from the same definition, not
read off this implementation. -/
def colorCacheChecks : List Check :=
  let absent : ColorCache 0 := { ColorCache.absent with bits := 19, hbits := by decide, hsize := .inl rfl }
  let pixels : Vector UInt32 4 := ⟨#[2, 1, 2, 1], rfl⟩
  [ expectEq "a zero-slot run retains its original hash width and slots"
      (let out := Fast.Pixels.insertRun absent pixels 1 3 (by decide)
       s!"{out.bits} {out.slots.toArray.toList}") "19 []"
  , expectEq "an empty run at the end of the vector retains the zero-slot cache"
      (toString (Fast.Pixels.insertRun absent pixels 4 0 (by decide)).bits) "19"
  , expectEq "present-cache run inserts exactly its range in forward order"
      (let out := Fast.Pixels.insertRun (ColorCache.empty 1 (by decide)) pixels 1 2 (by decide)
       toString out.slots.toArray.toList) "[2, 0]"
  , expectEq "hash of 0x11223344 at 8 bits" (toString (Fast.ColorCache.hashKey 0x11223344 8)) "138"
  , expectEq "hash of 0xFF000000 at 8 bits" (toString (Fast.ColorCache.hashKey 0xFF000000 8)) "67"
  , expectEq "hash of zero is zero" (toString (Fast.ColorCache.hashKey 0x00000000 8)) "0"
  , expectEq "hash of 0xFFFFFFFF at 11 bits" (toString (Fast.ColorCache.hashKey 0xFFFFFFFF 11)) "1806"
  , expectEq "hash of 0x12345678 at 11 bits" (toString (Fast.ColorCache.hashKey 0x12345678 11)) "1119"
  , expectEq "a one-bit cache still hashes" (toString (Fast.ColorCache.hashKey 0x000000FF 1)) "0"
  , expectEq "zero, 31, 32 and oversized hash widths preserve Nat subtraction"
      (toString ([0, 31, 32, 33].map (Fast.ColorCache.hashKey 0xffffffff)))
      "[0, 1894067233, 3788134467, 3788134467]"
  , expectEq "an overlapping run leaves its newest colliding pixel in the cache"
      overlappingCacheRead "[1, 2, 1, 2, 1, 2, 2] at bit 0"
  , expectEq "an inserted pixel is found at its own key"
      (let cc := Fast.ColorCache.insert (ColorCache.empty 8 (by omega)) 0x11223344
       toString (cc.lookup 138 (by decide)))
      "287454020"
  , expectEq "a cache with no slots records nothing"
      (toString (Fast.ColorCache.insert ColorCache.absent 0x11223344).slots.toArray.toList) "[]"
  , expectEq "an untouched slot reads as zero"
      (toString ((ColorCache.empty 8 (by omega)).lookup 7 (by omega))) "0"
  ]

/- Green symbols partition into literals, length codes and cache references. The
alphabet size is exactly 280 + 2^bits, which is why a cache reference is in range
by construction rather than by a check. -/
def greenSymbolChecks : List Check :=
  [ expectEq "0 is a literal" (classifyOf 0) "literal 0"
  , expectEq "255 is the last literal" (classifyOf 255) "literal 255"
  , expectEq "256 is the first length code" (classifyOf 256) "length 0"
  , expectEq "279 is the last length code" (classifyOf 279) "length 23"
  , expectEq "280 is the first cache slot" (classifyOf 280) "cache 0"
  , expectEq "295 is the last cache slot of 16" (classifyOf 295) "cache 15"
  , expectEq "296 is outside a 16-slot alphabet" (classifyOf 296) "outside the alphabet"
  ]

/- Predictor arithmetic. Every expected value below was computed from a model of
the reference's exact C semantics -- including truncating division and signed
absolute differences -- not read off this implementation. -/
def predictorChecks : List Check :=
  [ expectEq "average2 works lane-wise"
      (toString (Transforms.average2 0xFF102030 0x01203040)) "2149066808"
  , expectEq "addPixels wraps each channel independently"
      (toString (Transforms.addPixels 0xFFFFFFFF 0x01010101)) "0"
  , expectEq "clampedAddSubtractFull clamps"
      (toString (Transforms.clampedAddSubtractFull 0xFF102030 0xFF203040 0xFF805060))
      "4278190096"
    -- The halving division must truncate toward zero. With Lean's own `/` on
    -- Int, which floors, this value would be 134744072 instead.
  , expectEq "clampedAddSubtractHalf truncates toward zero"
      (toString (Transforms.clampedAddSubtractHalf 0x0A0A0A0A 0x0A0A0A0A 0x0D0D0D0D))
      "151587081"
  , expectEq "select takes the second when the gradient favours it"
      (toString (Transforms.select 0x10101010 0x20202020 0x10101010)) "538976288"
  , expectEq "select takes the first when the gradient favours it"
      (toString (Transforms.select 0x80808080 0x20202020 0x21212121)) "2155905152"
    -- One channel favours b by 10 and another favours a by 50, so the signed sum
    -- is negative and `a` wins. If the per-channel differences were computed in
    -- Nat, each would truncate at zero, the sum would be 10, and `b` would win.
  , expectEq "select sums signed differences, not truncated ones"
      (toString (Transforms.select 6553600 171048960 3276800)) "6553600"
  , expectEq "predictor 0 is opaque black" (toString (Transforms.predict 0 1 2 3 4)) "4278190080"
  , expectEq "predictor 1 is the pixel to the left" (toString (Transforms.predict 1 11 22 33 44)) "11"
  , expectEq "predictor 2 is the pixel above" (toString (Transforms.predict 2 11 22 33 44)) "22"
  , expectEq "predictor 3 is above-right" (toString (Transforms.predict 3 11 22 33 44)) "44"
  , expectEq "predictor 4 is above-left" (toString (Transforms.predict 4 11 22 33 44)) "33"
  , expectEq "the sentinel modes fall back to black"
      (toString (Transforms.predict 15 11 22 33 44)) "4278190080"
  ]

private def checkTileTransform (name : String) (t : Transform) (width height : Nat)
    (pixels : Vector UInt32 (width * height)) (expected : Except DecodeError (List UInt32)) : Check :=
  let result := Fast.Transforms.apply t ({ width, pixels } : Transforms.Stage height)
  let actual := (result.map (fun st => st.pixels.toArray.toList)).mapError ClosedError.toError
  expectEq name (reprStr actual) (reprStr expected)

def tileTransformChecks : List Check :=
  -- Four tiles cover a 3×3 image with a one-pixel final tile row and column.
  let residuals : Vector UInt32 9 := ⟨#[1, 2, 3, 4, 5, 6, 7, 8, 9], rfl⟩
  let green := Vector.replicate 9 (0x2000 : UInt32)
  [ checkTileTransform "predictor selects the mode at both tile boundaries"
      (.predictor 1 2 #[0x100, 0x200, 0, 0x100]) 3 3 residuals
      (.ok [0xff000001, 0xff000003, 0xff000006, 0xff000005, 0xff00000a,
            0xff00000c, 0xff00000c, 0xff000008, 0xff000011])
  , checkTileTransform "cross-color selects all four green-to-red multipliers"
      (.crossColor 1 2 #[0, 1, 2, 3]) 3 3 green
      (.ok [0x2000, 0x2000, 0x12000, 0x2000, 0x2000, 0x12000, 0x22000, 0x22000, 0x32000])
  , checkTileTransform "predictor refuses a missing final tile"
      (.predictor 1 2 #[0, 0, 0]) 3 3 residuals
      (.error (.invalidReference "predictor tile index outside the sub-resolution image"))
  , checkTileTransform "cross-color floors negative fractions and adds both blue corrections"
      (.crossColor 0 1 #[0x0020ffff]) 1 1 ⟨#[0x73000101], rfl⟩ (.ok [0x73ff01ff])
  , checkTileTransform "cross-color handles signed extrema and two negative blue products"
      (.crossColor 0 1 #[0x00807f80]) 1 1 ⟨#[0xcf7f8000], rfl⟩ (.ok [0xcf7f8008])
  , checkTileTransform "cross-color uses the restored signed red when crossing 127"
      (.crossColor 0 1 #[0x00200020]) 1 1 ⟨#[0x427f0101], rfl⟩ (.ok [0x42800181])
  , checkTileTransform "cross-color wraps restored red from 255 to zero before blue"
      (.crossColor 0 1 #[0xab7f0020]) 1 1 ⟨#[0x53ff017e], rfl⟩ (.ok [0x5300017e])
  , checkTileTransform "cross-color refuses a missing final tile"
      (.crossColor 1 2 #[0, 0, 0]) 3 3 green
      (.error (.invalidReference "colour transform tile index outside the sub-resolution image"))
  , checkTileTransform "single predictor pixel needs no mode"
      (.predictor 0 1 #[]) 1 1 (Vector.replicate 1 7) (.ok [0xff000007])
  , checkTileTransform "zero-width stage fails before looking up a tile"
      (.crossColor 0 0 #[]) 0 1 (Vector.replicate 0 0)
      (.error (.invalidReference "image width is zero"))
  , checkTileTransform "empty pixel vector ends a positive-width cross-color stage"
      (.crossColor 0 1 #[]) 1 0 (Vector.replicate 0 0) (.ok [])
  ]

private def paletteStageCheck {paletteBits srcWidth height : Nat} (name : String)
    (bits outWidth : Nat) (palette : Vector UInt32 (2 ^ paletteBits))
    (src : Vector UInt32 (srcWidth * height)) (expected : Except DecodeError (Nat × List UInt32)) :
    Check :=
  let t := Transform.colorIndexing bits paletteBits outWidth palette
  let result := Fast.Transforms.apply t ({ width := srcWidth, pixels := src } : Transforms.Stage height)
  let actual := result.map fun st => (st.width, st.pixels.toArray.toList)
  expectEq name (reprStr (actual.mapError ClosedError.toError)) (reprStr expected)

def paletteStageChecks : List Check :=
  let palette : Vector UInt32 (2 ^ 2) := ⟨#[11, 22, 33, 44], rfl⟩
  [ paletteStageCheck (srcWidth := 2) (height := 1) "one byte per index masks high bits"
      0 2 palette ⟨#[0xfffffaab, 0xcd01], rfl⟩ (.ok (2, [33, 22]))
  , paletteStageCheck (srcWidth := 2) (height := 2) "two indices per byte restart on partial rows"
      1 3 palette ⟨#[0x2100, 0xf300, 0x1200, 0xf000], rfl⟩ (.ok (3, [22, 33, 44, 33, 22, 11]))
  , paletteStageCheck (srcWidth := 2) (height := 1) "four indices per byte in low-bit-first order"
      2 5 palette ⟨#[0xe400, 0xff00], rfl⟩ (.ok (5, [11, 22, 33, 44, 44]))
  , paletteStageCheck (srcWidth := 1) (height := 1) "eight one-bit indices per byte"
      3 8 (paletteBits := 1) ⟨#[11, 22], rfl⟩ ⟨#[0x8100], rfl⟩
      (.ok (8, [22, 11, 11, 11, 11, 11, 11, 22]))
  , paletteStageCheck (srcWidth := 1) (height := 0) "empty rows still restore declared output width"
      3 7 palette (Vector.replicate 0 0) (.ok (7, []))
  , paletteStageCheck (srcWidth := 0) (height := 1) "zero width precedes sampling mismatch"
      0 1 palette (Vector.replicate 0 0) (.error (.invalidReference "image width is zero"))
  , paletteStageCheck (srcWidth := 1) (height := 1) "inconsistent sampling fails before expansion"
      3 9 palette ⟨#[0], rfl⟩
      (.error (.invalidReference "indexed image width does not match the declared palette sampling"))
  , paletteStageCheck (srcWidth := 1) (height := 1) "oversized packing preserves source bounds error"
      4 2 palette ⟨#[0], rfl⟩
      (.error (.invalidReference "palette index reads past the end of the indexed image"))
  , expectEq "palette extraction accepts shifts larger than a machine word"
      (toString (Fast.PaletteIndex.extractIndex 2 3 rfl 255 (2 ^ 80)).val) "0"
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

/-- Compare a decode against libwebp's committed output. -/
def conformanceCheck (webp expected : ByteArray) : String :=
  match decode {} webp with
  | .error e => s!"refused: {e.tag}"
  | .ok img =>
      let ours := toPam img
      if ours == expected then "identical to libwebp"
      else
        let n := min ours.size expected.size
        let firstDiff := (List.range n).find? (fun i => ours[i]! != expected[i]!)
        match firstDiff with
        | some i => s!"differs at byte {i}: ours {ours[i]!}, libwebp {expected[i]!}"
        | none => s!"length differs: ours {ours.size}, libwebp {expected.size}"

def fileChecks : IO (List Check) := do
  let dir : System.FilePath := "Tests/samples"
  let lossless  ← IO.FS.readBinFile (dir / "lossless-64x48.webp")
  let bomb      ← IO.FS.readBinFile (dir / "declared-16384x16384.webp")
  let lossy     ← IO.FS.readBinFile (dir / "lossy-vp8.webp")
  let notWebP   ← IO.FS.readBinFile (dir / "not-a-webp.webp")
  let rawVp8l   ← IO.FS.readBinFile ("Tests/attacks" / "raw-vp8l-stream.webp")
  let truncated ← IO.FS.readBinFile (dir / "truncated.webp")
  let expected ← IO.FS.readBinFile ("Tests/conformance" / "lossless-64x48.expected.pam")
  return [
      expectEq "a real lossless file decodes exactly as libwebp does"
        (conformanceCheck lossless expected) "identical to libwebp"
    ,
      expectEq "libwebp's lossless sample reports its dimensions"
        (inspectOf lossless) "64x48"
    , expectEq "an oversized declaration is refused before allocation"
        (decodeOf bomb) "tooLarge (LeanWebP.Disposition.rejected)"
    , expectEq "a lossy file may be routed to another decoder"
        (inspectOf lossy) "notLossless (LeanWebP.Disposition.notLossless)"
    , expectEq "a non-WebP file fails closed"
        (inspectOf notWebP) "notWebP (LeanWebP.Disposition.rejected)"
    , expectEq "a raw VP8L stream with no RIFF header fails closed"
        (decodeOf rawVp8l) "notWebP (LeanWebP.Disposition.rejected)"
    , expectEq "a truncated file fails closed"
        (inspectOf truncated) "truncated (LeanWebP.Disposition.rejected)"
    ]

/-- Every attack file must be refused by the core decoder, not merely by the CLI.
Reads tests/attacks/expected.txt and checks the tag the decoder reports. -/
def attackChecks : IO (List Check) := do
  let dir : System.FilePath := "Tests/attacks"
  let manifest ← IO.FS.readFile (dir / "expected.txt")
  let mut results : List Check := []
  for line in manifest.splitOn "\n" do
    let parts := line.splitOn "\t"
    match parts with
    | [name, expected] =>
        let data ← IO.FS.readBinFile (dir / name)
        let got :=
          match decode {} data with
          | .ok _ => "DECODED"
          | .error e => e.tag
        results := results ++ [expectEq s!"attack {name} refused as {expected}" got expected]
    | _ => pure ()
  return results

/-- Compare the full observable result, including error payloads, on frozen fixtures. -/
def agrees (cfg : Config) (b : ByteArray) : Bool :=
  match decode cfg b, decodeRef cfg b with
  | .ok a, .ok z => a.width == z.width && a.height == z.height && a.pixels.toArray == z.pixels.toArray
  | .error a, .error z => a == z
  | _, _ => false

def referenceChecks : IO (List Check) := do
  let mut checks := []
  for dir in ["Tests/samples", "Tests/attacks"] do
    for entry in ← (System.FilePath.mk dir).readDir do
      if entry.path.extension == some "webp" then
        let data ← IO.FS.readBinFile entry.path
        checks := expectEq s!"reference {entry.path}" (toString (agrees {} data)) "true" :: checks
  let data ← IO.FS.readBinFile "Tests/samples/lossless-64x48.webp"
  for limit in [3071, 3072, 3073] do
    let cfg := { maxPixels := limit : Config }
    checks := expectEq s!"reference maxPixels={limit}" (toString (agrees cfg data)) "true" :: checks
    let observed := match decode cfg data with
      | .ok _ => "decoded"
      | .error e => e.tag
    checks := expectEq s!"limit boundary {limit}" observed (if limit < 3072 then "tooLarge" else "decoded") :: checks
  -- Declare only the five header bytes in VP8L and leave the original entropy bytes behind it.
  let cut := (((data.set! 16 5).set! 17 0).set! 18 0).set! 19 0
  let cutResult := match decode {} cut with
    | .error .truncated => agrees {} cut
    | _ => false
  return expectEq "chunk boundary with trailing bytes" (toString cutResult) "true" :: checks

def lookupIntegrationChecks : IO (List Check) := do
  let data ← IO.FS.readBinFile "Bench/corpus/dev-noise.webp"
  let samePixels := match decode {} data, decodeRef {} data with
    | .ok a, .ok b => a.width == b.width && a.height == b.height && a.pixels.toArray == b.pixels.toArray
    | _, _ => false
  -- The shortened VP8L still has enough encoded bits to prepare tables. Its
  -- trailing physical bytes must remain inaccessible during a long-code fallback.
  let cut := (((data.set! 16 0).set! 17 32).set! 18 0).set! 19 0
  let short := match decode {} cut with
    | .error .truncated => agrees {} cut
    | _ => false
  let small := BitReader.ofByteArray (ByteArray.mk (Array.replicate 1279 0))
  let full := BitReader.ofByteArray (ByteArray.mk (Array.replicate 1280 0))
  return [
    expectEq "prepared public noise pixels" (toString samePixels) "true",
    expectEq "prepared public truncated payload" (toString short) "true",
    expectEq "setup pixel threshold" (toString (Fast.LookupPixels.worthPreparing 0 0 1 2047 full)) "false",
    expectEq "setup bit threshold" (toString (Fast.LookupPixels.worthPreparing 0 0 1 2048 small)) "false",
    expectEq "present cache bypasses lookup" (toString (Fast.LookupPixels.worthPreparing 2 0 1 2048 full)) "false",
    expectEq "multi-group bypasses lookup" (toString (Fast.LookupPixels.worthPreparing 0 0 2 2048 full)) "false",
    expectEq "tiled selector bypasses lookup" (toString (Fast.LookupPixels.worthPreparing 0 2 1 2048 full)) "false",
    expectEq "setup inclusive boundary" (toString (Fast.LookupPixels.worthPreparing 0 0 1 2048 full)) "true"
  ]

-- A literal at 0, then an overlapping length-four copy at 1. On a width-three
-- image the next symbol starts at 5, in a different tile and on a new row.
private def crossingGroups : Array (GroupCodes 0) :=
  let lens : Vector Nat (greenAlphabetSize 0) :=
    Vector.ofFn fun i => if i.val = 0 || i.val = 259 then 1 else 0
  let green := match Fast.PrefixCode.build lens with
    | .ok code => code
    | .error _ => .single ⟨0, by decide⟩
  #[⟨green, .single ⟨0, by decide⟩, .single ⟨0, by decide⟩, .single ⟨0, by decide⟩, .single ⟨1, by decide⟩⟩,
    ⟨.single ⟨0, by decide⟩, .single ⟨7, by decide⟩, .single ⟨0, by decide⟩, .single ⟨0, by decide⟩, .single ⟨0, by decide⟩⟩]

private def crossingResult (entropy : Array Nat) (usePrepared : Bool := true) : String :=
  let sel : CodeSelector 0 := ⟨crossingGroups, entropy, 1, 2⟩
  let r := BitReader.ofByteArray (bytes [2, 0])
  let pixels := Vector.replicate 6 (0 : UInt32)
  let result := if usePrepared then
      let prepared := Fast.MultiLookup.prepare sel (by change crossingGroups.size ≤ 16; decide)
      Fast.MultiLookup.loop 3 prepared r pixels ColorCache.absent 0
    else Fast.Pixels.decodePixels 3 sel r pixels ColorCache.absent 0
  match result with
  | .ok (out, tail) => s!"{out.toArray.toList} remaining {tail.bitsRemaining}"
  | .error e => e.val.message

/-- Compare the actual chosen red singleton in the fallback and prepared selectors. -/
private def selectedReds (entropy : Array Nat) (precision width pos : Nat) : String :=
  let sel : CodeSelector 0 := ⟨crossingGroups, entropy, precision, 2⟩
  let prepared := Fast.MultiLookup.prepare sel (by change crossingGroups.size ≤ 16; decide)
  let red (group : Option (GroupCodes 0)) := match group with
    | none => "missing"
    | some g => match g.red with
      | .single sym => toString sym.val
      | .canonical .. => "canonical"
  let fallback := Fast.Pixels.selectGroup sel width pos
  let lookup := (prepared.select width pos).map Fast.MultiLookup.PreparedGroup.codes
  s!"{red fallback} / {red lookup}"

private def entropySelectorChecks : List Check :=
  [ expectEq "zero precision selects group zero without an entropy entry"
      (selectedReds #[] 0 0 (2^80)) "0 / 0"
  , expectEq "zero width gives row zero and leaves the position as the column"
      (selectedReds #[0, 1] 1 0 2) "7 / 7"
  , expectEq "both selectors cross a tile row at non-power-of-two width"
      (selectedReds #[0, 0, 1] 1 3 6) "7 / 7"
  , expectEq "both selectors retain full precision for very wide images"
      (selectedReds #[0, 0, 0, 1] 1 (2^80) (2^81 + 2)) "7 / 7"
  , expectEq "very large precision selects the first entropy tile"
      (selectedReds #[1] (2^80) 7 (2^100)) "7 / 7"
  , expectEq "missing entropy tile yields no group" (selectedReds #[0] 1 3 6) "missing / missing"
  , expectEq "out-of-range entropy ID yields no group" (selectedReds #[65535] 1 3 0) "missing / missing" ]

private def multiLookupChecks : IO (List Check) := do
  let data ← IO.FS.readBinFile "Bench/corpus/dev-photo.webp"
  -- Keep a full backing file and declare a shorter VP8L window of 24576 bytes.
  let cut := (((data.set! 16 0).set! 17 96).set! 18 0).set! 19 0
  let cutOK := match decode {} cut with
    | .error .truncated => agrees {} cut
    | _ => false
  let eligible (cs prec groups pixels bits : Nat) :=
    decide (Fast.MultiLookup.Eligible cs prec groups pixels bits)
  let missingGroup := "invalid prefix code: the entropy image names a prefix code group the stream did not supply"
  return [
    expectEq "run crosses tile and row, then singleton consumes zero bits"
      (crossingResult #[0, 1]) "[0, 0, 0, 0, 0, 458752] remaining 14",
    expectEq "fallback reselects after an overlapping run crosses a row and tile"
      (crossingResult #[0, 1] false) "[0, 0, 0, 0, 0, 458752] remaining 14",
    expectEq "fallback reports the exact missing group error after a crossing run"
      (crossingResult #[0, 65535] false) missingGroup,
    expectEq "invalid group after crossing run" (crossingResult #[0, 65535]) missingGroup,
    expectEq "missing entropy tile after crossing run" (crossingResult #[0]) missingGroup,
    expectEq "accept the inclusive group and setup limits"
      (toString [eligible 0 2 2 4096 20480, eligible 0 2 16 32768 163840]) "[true, true]",
    expectEq "reject an untiled selector, a present cache and out-of-range group counts"
      (toString [eligible 0 0 2 65536 327680, eligible 4 2 2 65536 327680,
        eligible 0 2 1 65536 327680, eligible 0 2 17 65536 327680]) "[false, false, false, false]",
    expectEq "check each per-group setup threshold before preparing tables"
      (toString [eligible 0 2 2 4095 20480, eligible 0 2 2 4096 20479]) "[false, false]",
    expectEq "five-group corpus image equals reference" (toString (agrees {} data)) "true",
    expectEq "five-group chunk ends inside entropy data" (toString cutOK) "true"]

private def cachedCode (g : Fin (greenAlphabetSize 2)) (blue : Fin Spec.numLiteralCodes) : GroupCodes 2 :=
  ⟨.single g, .single ⟨0, by decide⟩, .single blue, .single ⟨0, by decide⟩, .single ⟨0, by decide⟩⟩

/-- The previous row holds alternating colliding values. The run copies at distance four
and ends in a different row/tile. The immediately following cache reference must see
the last copied value. Every interior skipped tile deliberately names a missing group. -/
private def cachedRun (long : Bool) (lastGroup : Option Nat) : String :=
  let len := if long then 33 else 5
  let lengthSymbol : Fin (greenAlphabetSize 2) := if long then ⟨266, by decide⟩ else ⟨260, by decide⟩
  let groups := #[cachedCode lengthSymbol ⟨0, by decide⟩, cachedCode ⟨280, by decide⟩ ⟨0, by decide⟩]
  let tile := (4 + len) / 4 / 2 * 2 + (4 + len) % 4 / 2
  let skipped := (Array.replicate tile 65535).set! 0 0
  let entropy := match lastGroup with | some id => skipped.push id | none => skipped
  let sel : CodeSelector 2 := ⟨groups,entropy,1,2⟩
  let prepared := Fast.MultiLookup.prepareWith (Fast.CachedLookup.Channels.build .all) sel
    (limit := 80) (by change 2 ≤ 80; decide)
  let src : Vector UInt32 (4 + len + 1) :=
    Vector.ofFn fun i => if i.val < 4 then (if i.val % 2 = 0 then 1 else 2) else 0
  let cache := Fast.ColorCache.insert (Fast.ColorCache.insert (ColorCache.empty 1 (by decide)) 1) 2
  let reader := BitReader.ofByteArray (bytes (List.replicate 16 0))
  match Fast.PreparedKernel.run 4 prepared reader src cache 4 with
  | .error e => e.val.tag
  | .ok (out,r) =>
    let expected := (List.range (4 + len)).map (fun i => if i % 2 = 0 then (1:UInt32) else 2) ++ [1]
    s!"{out.toArray.toList == expected} {r.pos}"

/-- Seventeen groups with five canonical channels would cost 85 tables. The green-only
plan has 17 tables, and its unresolved nine-bit green restarts at the unaligned cursor.
The other literal channels then decode correctly without prepared tables. -/
private def greenOnlyFallback : String := Id.run do
  let lengths (n : Nat) : Vector Nat n :=
    Vector.ofFn fun i => if i.val < 8 then i.val + 1 else if i.val < 10 then 9 else 0
  let .ok green := Fast.PrefixCode.build (lengths (greenAlphabetSize 2)) | return "green fixture"
  let .ok literal := Fast.PrefixCode.build (lengths Spec.numLiteralCodes) | return "literal fixture"
  let .ok dist := Fast.PrefixCode.build (lengths Spec.numDistanceCodes) | return "distance fixture"
  let g : GroupCodes 2 := ⟨green,literal,literal,literal,dist⟩
  let sel : CodeSelector 2 := ⟨Array.replicate 17 g, #[65535,16],15,2⟩
  let data := ByteArray.mk (Array.replicate 5000 255)
  let r : BitReader data := ⟨0,5000,7,by simp [data, ByteArray.size], by decide, by decide⟩
  let result := Fast.CachedLookup.decode 34816 sel r (Vector.replicate 34816 0)
    (ColorCache.empty 1 (by decide)) 34815
  match result with
  | .error e => return e.val.tag
  | .ok (out, after) =>
    return s!"{Fast.CachedLookup.weight .all sel}/{Fast.CachedLookup.weight .green sel} {out[34815]} at {after.pos}"

private def cachedLookupChecks : IO (List Check) := do
  let groups := #[cachedCode ⟨0, by decide⟩ ⟨1, by decide⟩, cachedCode ⟨280, by decide⟩ ⟨0, by decide⟩]
  let selector : CodeSelector 2 := ⟨groups,#[0,1],1,2⟩
  let prepared := Fast.MultiLookup.prepareWith (Fast.CachedLookup.Channels.build .green) selector
    (limit := 80) (by change 2 ≤ 80; decide)
  let direct := match Fast.MultiLookup.loop 4 prepared (BitReader.ofByteArray (bytes []))
      (Vector.replicate 4 0) (ColorCache.empty 1 (by decide)) 0 with
    | .error e => e.val.tag
    | .ok (out, r) => s!"{out.toArray.toList} at {r.pos}"
  let groupsFit (groups precision pixels : Nat) :=
    decide (Fast.CachedLookup.EligibleGroups groups precision pixels)
  let tablesFit (count bits : Nat) := decide (Fast.CachedLookup.EligibleTables count bits)
  let mut tests := [
    expectEq "cached metadata requires multiple tiled groups and inclusive pixel budget"
      (toString [groupsFit 1 2 4096, groupsFit 2 0 4096, groupsFit 2 2 4095,
        groupsFit 2 2 4096, groupsFit 80 2 163840, groupsFit 81 2 165888])
      "[false, false, false, true, true, false]",
    expectEq "cached payload needs positive count, capped tables and sufficient logical bits"
      (toString [tablesFit 0 163840, tablesFit 80 163839, tablesFit 80 163840, tablesFit 81 165888])
      "[false, false, true, false]",
    expectEq "weighted green-only mode and long-code original-cursor fallback" greenOnlyFallback "85/17 151587081 at 43",
    expectEq "cached singleton literals then direct references" direct "[1, 1, 1, 1] at 0",
    expectEq "short overlap preserves latest colliding slot" (cachedRun false (some 1)) "true 1",
    expectEq "long overlap skips malformed tiles and keeps forward cache order" (cachedRun true (some 1)) "true 4",
    expectEq "bad group immediately after a cached overlap" (cachedRun true (some 65535)) "invalidHuffman",
    expectEq "missing entropy tile after a cached overlap" (cachedRun true none) "invalidHuffman"]
  for name in ["large","tiled"] do
    let data ← IO.FS.readBinFile s!"Bench/corpus/dev-{name}.webp"
    let small : Config := { maxPixels := 64 }
    let sizeGate := match decode small data with
      | .error e => e.tag == "tooLarge" && agrees small data
      | .ok _ => false
    tests := expectEq s!"cached {name} rejects before preparing groups" (toString sizeGate) "true" :: tests
    tests := expectEq s!"cached {name} equals frozen" (toString (agrees {} data)) "true" :: tests
    -- Leave trailing physical bytes beyond the declared 32 KiB VP8L boundary.
    let cut := (((data.set! 16 0).set! 17 128).set! 18 0).set! 19 0
    let same := match decode {} cut with
      | .error .truncated => agrees {} cut
      | _ => false
    tests := expectEq s!"cached {name} logical tail falls back at original cursor" (toString same) "true" :: tests
  return tests

/-- Read four one-bit channels per literal, starting at bit seven. -/
private def reservoirLiterals (limit : Nat) : String := Id.run do
  let data := bytes (List.replicate 64 255)
  if hw : 1 ≤ limit ∧ limit ≤ 64 then
    let r : BitReader data := ⟨0, limit, 7, by change limit ≤ 64; omega, by omega, by omega⟩
    let pair (n : Nat) := Fast.PrefixCode.build (Vector.ofFn (n := n) fun i => if i.val < 2 then 1 else 0)
    let .ok green := pair (greenAlphabetSize 0) | return "green fixture"
    let .ok literal := pair Spec.numLiteralCodes | return "literal fixture"
    let group : GroupCodes 0 := ⟨green, literal, literal, literal, .single ⟨0, by decide⟩⟩
    let sel : CodeSelector 0 := ⟨#[group, group], #[0, 1, 0, 1, 0], 2, 1⟩
    let prepared := Fast.MultiLookup.prepare sel (by change 2 ≤ 16; decide)
    match Fast.PreparedKernel.run 8 prepared r (Vector.replicate 40 0) ColorCache.absent 0 with
    | .error e => return e.val.tag
    | .ok (out, after) => return s!"{out.toArray.all (· == 0x01010101)} {after.pos}"
  else return "invalid fixture"

/-- Green succeeds on the word, then a long red code forces replay from the
start of this token. Each canonical width beyond the lookup table is exercised. -/
private def longRedReplay (width : Nat) : String := Id.run do
  let .ok green := Fast.PrefixCode.build (Vector.ofFn (n := greenAlphabetSize 0) fun i =>
      if i.val < 2 then 1 else 0) | return "green fixture"
  let .ok red := Fast.PrefixCode.build (Vector.ofFn (n := Spec.numLiteralCodes) fun i =>
      if i.val + 1 < width then i.val + 1 else if i.val ≤ width then width else 0) | return "red fixture"
  let group : GroupCodes 0 :=
    ⟨green, red, .single ⟨0, by decide⟩, .single ⟨0, by decide⟩, .single ⟨0, by decide⟩⟩
  let sel : CodeSelector 0 := ⟨#[group, group], #[1], 1, 1⟩
  let r := BitReader.ofByteArray (bytes (List.replicate 8 255))
  match Fast.PreparedKernel.run 1 (Fast.MultiLookup.prepare sel (by change 2 ≤ 16; decide)) r
      (Vector.replicate 1 0) ColorCache.absent 0 with
  | .error e => return e.val.tag
  | .ok (out, after) => return s!"{out[0].toNat} at {after.pos}"

/-- A full comb has one code per width through fourteen and two of width
fifteen. All-one input selects its last symbol. -/
private def wideLiteral (channel limit : Nat) : String := Id.run do
  let lens : Vector Nat Spec.numLiteralCodes := Vector.ofFn fun i =>
    if i.val < 14 then i.val+1 else if i.val < 16 then 15 else 0
  let .ok long := Fast.PrefixCode.build lens | return "fixture"
  let small : PrefixCode Spec.numLiteralCodes := Fast.SimpleCode.pair ⟨0,by decide⟩ ⟨1,by decide⟩
  let g : GroupCodes 0 := ⟨.single ⟨3,by decide⟩,
    (if channel == 0 then long else small), (if channel == 1 then long else small),
    (if channel == 2 then long else small), .single ⟨0,by decide⟩⟩
  let sel : CodeSelector 0 := ⟨#[g,g],#[],0,0⟩
  let prepared := Fast.MultiLookup.prepare sel (by change 2 ≤ 16; decide)
  let data := bytes (List.replicate 16 255)
  if h : 1 ≤ limit ∧ limit ≤ 16 then
    let r : BitReader data := ⟨0,limit,7,by change limit ≤ 16; omega,by omega,by omega⟩
    match Fast.PreparedKernel.run 1 prepared r (Vector.replicate 1 0) ColorCache.absent 0 with
    | .error e => return e.val.tag
    | .ok (v,rr) => return s!"{v[0]} at {rr.pos}"
  else return "fixture"

private def missingWide (lim : Nat) : String := Id.run do
  let data := bytes (List.replicate 16 255)
  if h : 0 < lim ∧ lim ≤ 16 then
    let r : BitReader data := ⟨0,lim,7,by change lim ≤ 16; omega,by omega,by omega⟩
    let pc : PrefixCode 1 := .canonical (Vector.replicate lengthSlots 0) #[] (by
      iterate 15 rw [sumFrom_step _ _ (by decide)]
      rw [sumFrom_done _ _ (by decide)]
      decide)
    match WideSymbol.fresh pc none r with
    | .error e => return e.val.tag
    | .ok _ => return "unexpected match"
  else return "fixture"

private def wideChecks : List Check :=
  [expectEq "fifteen-bit red then two short fields" (wideLiteral 0 16) "17761025 at 24",
   expectEq "fifteen-bit blue after successful red" (wideLiteral 1 16) "16843535 at 24",
   expectEq "fifteen-bit alpha after successful red and blue" (wideLiteral 2 16) "251724545 at 24",
   expectEq "late channel truncated at logical boundary" (wideLiteral 2 2) "truncated",
   expectEq "no canonical match in fifteen available bits" (missingWide 16) "invalidHuffman",
   expectEq "short-tail truncation precedes missing code" (missingWide 1) "truncated"]

private def reservoirChecks : List Check :=
  [expectEq "multiple reservoir refills from an unaligned position" (reservoirLiterals 64) "true 167",
   expectEq "reservoir stops at the logical tail before physical trailing bytes"
     (reservoirLiterals 8) "truncated"] ++
  (List.range 7).map fun i =>
    let width := i + 9
    expectEq s!"red width {width} replays the entire partially decoded literal"
      (longRedReplay width) s!"{width * 65536 + 256} at {width + 1}"

private def describeLengths (sym : Fin Spec.numCodeLengthCodes) (n start limit : Nat) (byte : UInt8) : String := Id.run do
  let data := ByteArray.mk (Array.replicate 64 byte)
  if h : limit ≤ 64 ∧ start ≤ limit*8 then
    let r : BitReader data := ⟨0,limit,start,h.1,by omega,by simpa using h.2⟩
    match Fast.LengthReservoir.readLengths (.single sym) n r with
    | .error e =>
      match e.val with
      | .invalidHuffman text => return text
      | other => return other.tag
    | .ok (v,after) => return s!"{v.toArray.toList} at {after.pos}"
  else return "invalid fixture"

/-- Abstract callers can supply a code-length code wider than the 3-bit
description format permits. Its miss must replay at the same cursor. -/
private def longLengthKey (cut : Bool) : String := Id.run do
  let lengths : Vector Nat Spec.numCodeLengthCodes := Vector.ofFn fun i =>
    if i.val < 8 then i.val+1 else if i.val < 10 then 9 else 0
  let .ok pc := Fast.PrefixCode.build lengths | return "invalid fixture"
  let data := ByteArray.mk ((Array.replicate 64 255).set! 0 254)
  let limit := if cut then 1 else 64
  let r : BitReader data := ⟨0,limit,0,by cases cut <;> decide,by omega,by omega⟩
  match Fast.LengthReservoir.readLengths pc 1 r with
  | .error e => return e.val.tag
  | .ok (v,after) => return s!"{v.toArray.toList} at {after.pos}"

/-- A nonzero length, 28 zero literals, then a repeat of the last nonzero
length. The repeat begins in the next word and must still use length five. -/
private def repeatedLengthAcrossRefill : Bool := Id.run do
  let lens : Vector Nat Spec.numCodeLengthCodes := Vector.ofFn fun i =>
    if [0, 5, 16, 17].contains i.val then 2 else 0
  let .ok pc := Fast.PrefixCode.build lens | return false
  let bytes := ByteArray.mk (((Array.replicate 16 0).set! 0 4).set! 7 8)
  let .ok (out, after) := Fast.LengthReservoir.readLengths pc 32 (BitReader.ofByteArray bytes) | return false
  return after.pos == 63 && out.toArray == #[5] ++ Array.replicate 28 0 ++ #[5, 5, 5]

private def prefixReservoirChecks : List Check :=
  [expectEq "repeat after a word refill remembers the last nonzero length"
      (toString repeatedLengthAcrossRefill) "true",
   expectEq "wide canonical miss replays its first bit" (longLengthKey false) "[9] at 10",
   expectEq "wide canonical miss at a logical tail" (longLengthKey true) "truncated",
   expectEq "zero-width singleton lengths advance symbols" (describeLengths ⟨5,by decide⟩ 4 0 32 0) "[5, 5, 5, 5] at 1",
   expectEq "final flag bit suffices for four zero-width symbols"
     (describeLengths ⟨5,by decide⟩ 4 7 1 0) "[5, 5, 5, 5] at 8",
   expectEq "empty alphabet accepts a complete budget flag" (describeLengths ⟨0,by decide⟩ 0 0 1 0) "[] at 1",
   expectEq "initial previous length eight, two repeats" (describeLengths ⟨16,by decide⟩ 6 0 32 0) "[8, 8, 8, 8, 8, 8] at 5",
   expectEq "skip three zero slots" (describeLengths ⟨17,by decide⟩ 3 0 32 0) "[0, 0, 0] at 4",
   expectEq "repeat overshoot on a full window" (describeLengths ⟨18,by decide⟩ 1 0 32 0)
     "a repeat run would extend past the end of the alphabet",
   expectEq "truncated extra precedes overshoot despite trailing bytes" (describeLengths ⟨18,by decide⟩ 1 7 1 0) "truncated",
   expectEq "zero alphabet still reads budget flag" (describeLengths ⟨0,by decide⟩ 0 0 0 0) "truncated",
   expectEq "two-token max budget pads remaining slots" (describeLengths ⟨5,by decide⟩ 5 0 32 1) "[5, 5, 0, 0, 0] at 6",
   expectEq "max budget checked before decoding lengths" (describeLengths ⟨18,by decide⟩ 1 0 32 1)
     "max_symbol 2 exceeds the 1-symbol alphabet"]

/-- Two one-bit channels and two zero-bit singleton channels, with a nonzero
window start and an unaligned initial bit. The chosen bits cross a byte. -/
private def bulkChecks : List Check := Id.run do
  let greenLengths : Vector Nat (greenAlphabetSize 0) :=
    Vector.ofFn fun i => if i.val = 3 || i.val = 4 then 1 else 0
  let blueLengths : Vector Nat Spec.numLiteralCodes :=
    Vector.ofFn fun i => if i.val = 12 || i.val = 13 then 1 else 0
  let .ok green := Fast.PrefixCode.build greenLengths | return [some "green fixture"]
  let .ok blue := Fast.PrefixCode.build blueLengths | return [some "blue fixture"]
  let codes : GroupCodes 0 := ⟨green, .single ⟨11,by decide⟩, blue,
    .single ⟨255,by decide⟩, .single ⟨0,by decide⟩⟩
  let tables := Fast.LookupPixels.prepare codes
  let data := bytes [255,128,0,0,0,0,255,255]
  let r : BitReader data := ⟨1,6,7,by decide,by decide,by decide⟩
  let short : BitReader data := ⟨1,5,7,by decide,by decide,by decide⟩
  let test (r : BitReader data) :=
    match BulkLiteral.attempt codes tables.green tables.red tables.blue tables.alpha r with
    | some h => s!"{h.argb} at {h.after.pos} within {h.after.start}..{h.after.limit}"
    | none => "fallback"
  let missing := BulkLiteral.attempt codes tables.green tables.red none tables.alpha r
  let nonliteral : GroupCodes 0 := { codes with green := .single ⟨256,by decide⟩ }
  let nonliteralTables := Fast.LookupPixels.prepare nonliteral
  let nr := BulkLiteral.attempt nonliteral nonliteralTables.green nonliteralTables.red
    nonliteralTables.blue nonliteralTables.alpha r
  -- A copied canonical code in alpha is presented without a table, after two
  -- earlier one-bit channels succeeded. Public fallback restarts at bit seven.
  let late : GroupCodes 0 := { codes with alpha := blue }
  let lateTables := Fast.LookupPixels.prepare late
  let miss := BulkLiteral.attempt late lateTables.green lateTables.red lateTables.blue none r
  let actual := match Fast.LookupPixels.loop 1 late {lateTables with alpha := none} r
      (Vector.replicate 1 0) ColorCache.absent 0 with
    | .ok (out, after) => s!"{out.toArray.toList} at {after.pos}"
    | .error e => e.val.tag
  return [
    expectEq "unaligned literal gathers distinct bits on either side of a byte boundary"
      (test r) "4278912012 at 9 within 1..6",
    expectEq "short logical window takes the symbol path" (test short) "fallback",
    expectEq "absent canonical blue table" (toString missing.isNone) "true",
    expectEq "nonliteral green precedes channel lookup" (toString nr.isNone) "true",
    expectEq "absent canonical alpha table" (toString miss.isNone) "true",
    expectEq "late missing table replays previously read channels" actual "[202048524] at 10"]

/-- On an all-ones stream the last canonical symbol has value and width
`width`. With width zero the alphabet is a singleton. -/
private def literalTestCode {n : Nat} (nonempty : 0 < n) (width : Nat) :=
  if width = 0 then Except.ok (.single ⟨0, nonempty⟩ : PrefixCode n)
  else Fast.PrefixCode.build (Vector.ofFn (n := n) fun i =>
    if i.val + 1 < width then i.val + 1 else if i.val ≤ width then width else 0)

/-- Check both whether the speculative transaction committed and how the
complete loop handled the same token, including the logical cursor. -/
private def sharedLiteralCase (widths : Nat × Nat × Nat × Nat) (offset limit : Nat) :
    String := Id.run do
  let (wg, wr, wb, wa) := widths
  let .ok green := literalTestCode (n := greenAlphabetSize 0) (by decide) wg | return "green fixture"
  let .ok red := literalTestCode (n := Spec.numLiteralCodes) (by decide) wr | return "red fixture"
  let .ok blue := literalTestCode (n := Spec.numLiteralCodes) (by decide) wb | return "blue fixture"
  let .ok alpha := literalTestCode (n := Spec.numLiteralCodes) (by decide) wa | return "alpha fixture"
  let codes : GroupCodes 0 := ⟨green, red, blue, alpha, .single ⟨0, by decide⟩⟩
  let tables := Fast.LookupPixels.prepare codes
  let data := ByteArray.mk (Array.replicate 8 255)
  if h : 1 ≤ limit ∧ limit ≤ 8 ∧ offset ≤ (limit - 1) * 8 then
    let r : BitReader data := ⟨1,limit,offset,h.2.1,h.1,h.2.2⟩
    let hit := (BulkLiteral.attempt codes tables.green tables.red tables.blue tables.alpha r).isSome
    match Fast.LookupPixels.loop 1 codes tables r (Vector.replicate 1 0) ColorCache.absent 0 with
    | .ok (out, after) => return s!"{hit} {out[0].toNat} at {after.pos} within {after.start}..{after.limit}"
    | .error e => return s!"{hit} {e.val.tag}"
  return "invalid test window"

private def sharedNonliteral (green : Fin (greenAlphabetSize 1)) (pos : Fin 2) : String :=
  let codes : GroupCodes 1 := ⟨.single green, .single ⟨0, by decide⟩, .single ⟨0, by decide⟩,
    .single ⟨0, by decide⟩, .single ⟨1, by decide⟩⟩
  let tables := Fast.LookupPixels.prepare codes
  let r := BitReader.ofByteArray (bytes [1,2,3,4,5])
  let hit := (BulkLiteral.attempt codes tables.green tables.red tables.blue tables.alpha r).isSome
  let cache : ColorCache 1 := {ColorCache.empty 0 (by decide) with slots := #v[42]}
  match Fast.LiteralBurst.dispatch 1 codes tables r #v[91,0] cache pos.val with
  | .ok (out, after) => s!"{hit} {out.toArray.toList} at {after.pos}"
  | .error e => s!"{hit} {e.val.message}"

private def sharedLiteralChecks : List Check :=
  let alignments := (List.range 8).map fun i =>
    expectEq s!"four eight-bit keys at alignment {i}" (sharedLiteralCase (8,8,8,8) i 6)
      s!"true 134744072 at {i + 32} within 1..6"
  let misses := (List.range 4).flatMap fun channel => (List.range 7).map fun k =>
    let w := 9+k
    let g := if channel == 0 then w else 1
    let r := if channel == 1 then w else 1
    let b := if channel == 2 then w else 1
    let a := if channel == 3 then w else 1
    expectEq s!"width {w} miss in channel {channel} replays the original cursor"
      (sharedLiteralCase (g,r,b,a) 7 6)
      s!"false {a*16777216 + r*65536 + g*256 + b} at {10+w} within 1..6"
  let singletons := (List.range 16).map fun mask =>
    let g := mask % 2
    let r := mask / 2 % 2
    let b := mask / 4 % 2
    let a := mask / 8 % 2
    expectEq s!"zero-width and one-bit channel mask {mask}"
      (sharedLiteralCase (g,r,b,a) 7 6)
      s!"true {a*16777216 + r*65536 + g*256 + b} at {7+g+r+b+a} within 1..6"
  alignments ++ misses ++ singletons ++ [
    expectEq "zero-width entries for all four channels" (sharedLiteralCase (0,0,0,0) 5 6)
      "true 0 at 5 within 1..6",
    expectEq "zero-width literal at the logical end" (sharedLiteralCase (0,0,0,0) 0 1)
      "false 0 at 0 within 1..1",
    expectEq "logical tail contains the whole four-channel token" (sharedLiteralCase (1,1,1,1) 4 2)
      "false 16843009 at 8 within 1..2",
    expectEq "logical tail truncates the final channel with physical bytes remaining"
      (sharedLiteralCase (1,1,1,1) 5 2) "false truncated",
    expectEq "cache-reference green replays and reads the populated slot"
      (sharedNonliteral ⟨280, by decide⟩ ⟨1, by decide⟩) "false [91, 42] at 0",
    expectEq "copy green replays and reads the previous output"
      (sharedNonliteral ⟨256, by decide⟩ ⟨1, by decide⟩) "false [91, 91] at 0",
    expectEq "nonliteral copy at start preserves the original error"
      (sharedNonliteral ⟨256, by decide⟩ ⟨0, by decide⟩)
      "false invalid backward reference: a backward reference points before the start of the image"]

/-- Run a whole burst on an all-ones stream. Canonical symbols of width
nine force a miss; zero selects an unprepared zero-width singleton. -/
private def burstRGB (g r b : Nat) (align limit : Nat) (absentRed := false) : String := Id.run do
  let .ok green := literalTestCode (n := greenAlphabetSize 0) (by decide) g | return "green fixture"
  let .ok red := literalTestCode (n := Spec.numLiteralCodes) (by decide) r | return "red fixture"
  let .ok blue := literalTestCode (n := Spec.numLiteralCodes) (by decide) b | return "blue fixture"
  let codes : GroupCodes 0 :=
    ⟨green, red, blue, .single ⟨255, by decide⟩, .single ⟨0, by decide⟩⟩
  let prepared := Fast.LookupPixels.prepare codes
  let tables := if absentRed then {prepared with red := none} else prepared
  let data := ByteArray.mk (Array.replicate 32 255)
  if h : 1 ≤ limit ∧ limit ≤ 32 ∧ align ≤ (limit - 1) * 8 then
    let reader : BitReader data := ⟨1,limit,align,h.2.1,h.1,h.2.2⟩
    match Fast.LiteralBurst.dispatch 3 codes tables reader (Vector.replicate 3 0) ColorCache.absent 0 with
    | .error e => return e.val.message
    | .ok (out, after) => return s!"{out.toArray.toList} at {after.start}/{after.limit}/{after.pos}"
  return "invalid fixture"

private def burstBoundaryChecks : List Check :=
  let alignments := (List.range 8).map fun align =>
    expectEq s!"three machine RGB writes from bit offset {align}" (burstRGB 1 1 1 align 16)
      s!"[4278255873, 4278255873, 4278255873] at 1/16/{align+9}"
  let missCases := [(9,1,1),(1,9,1),(1,1,9)].map fun (g,r,b) =>
    let pixel := 255*16777216 + r*65536 + g*256 + b
    expectEq s!"late table miss at widths {g}/{r}/{b}" (burstRGB g r b 3 16)
      s!"[{pixel}, {pixel}, {pixel}] at 1/16/36"
  alignments ++ missCases ++ [
    expectEq "missing red table replays with the same data" (burstRGB 1 1 1 1 16 true)
      "[4278255873, 4278255873, 4278255873] at 1/16/10",
    expectEq "three zero-width pixels terminate at logical end" (burstRGB 0 0 0 0 1)
      "[4278190080, 4278190080, 4278190080] at 1/1/0",
    expectEq "failed wide blue at a bounded logical tail" (burstRGB 1 1 9 3 2)
      "input ended before the format's required fields",
    expectEq "last native input length with headroom" (toString (decide
      (Fast.LiteralBurst.Capacity (USize.size / 8 - 5) (USize.size - 1)))) "true",
    expectEq "first native input length without headroom" (toString (decide
      (Fast.LiteralBurst.Capacity (USize.size / 8 - 4) 0))) "false",
    expectEq "native output extent may not wrap" (toString (decide
      (Fast.LiteralBurst.Capacity 0 USize.size))) "false"]

private def burstChecks : List Check := Id.run do
  let lengths (n a z : Nat) : Vector Nat n :=
    Vector.ofFn fun i => if i.val=a || i.val=z then 1 else 0
  let .ok green := Fast.PrefixCode.build (lengths (greenAlphabetSize 0) 3 4) | return [some "green code"]
  let .ok red := Fast.PrefixCode.build (lengths Spec.numLiteralCodes 11 12) | return [some "red code"]
  let .ok blue := Fast.PrefixCode.build (lengths Spec.numLiteralCodes 12 13) | return [some "blue code"]
  let a : Fin Spec.numLiteralCodes := ⟨255,by decide⟩
  let codes : GroupCodes 0 := ⟨green,red,blue,.single a,.single ⟨0,by decide⟩⟩
  let tables := Fast.LookupPixels.prepare codes
  let some gt := tables.green | return [some "green table"]
  let some rt := tables.red | return [some "red table"]
  let some bt := tables.blue | return [some "blue table"]
  let shape : Fast.LiteralBurst.Shape codes := ⟨gt,rt,bt,0xff000000,⟨a,rfl,by decide⟩⟩
  let data := bytes [170,0,0,0,0,0,255,255,255]
  let r : BitReader data := ⟨1,6,1,by decide,by decide,by decide⟩
  let buffer : Vector UInt32 7 := Vector.replicate 7 0
  let st := (Fast.LiteralBurst.span shape r (USize.ofNat 1) (USize.ofNat 6) (USize.ofNat 7)
    (USize.ofNat 1) (USize.ofNat 0) (BulkWindow.ofNat_small (by decide)) (BulkWindow.ofNat_small (by decide))
    (BulkWindow.ofNat_small (by decide)) (by change 9*8+32 < USize.size; rcases USize.size_eq with h|h <;> omega)
    (by rw [BulkWindow.ofNat_small (by decide)]; decide) buffer).val
  let observed := s!"{st.pos}/{st.r.start}/{st.r.limit}/{st.r.pos}/{st.pixels.toArray.toList}"
  let render (v : Except ClosedError (Vector UInt32 7 × BitReader data)) :=
    match v with
    | .error e => e.val.tag
    | .ok (p,endR) => s!"{p.toArray.toList} at {endR.pos}"
  let decodeAt (p : Nat) := Fast.LiteralBurst.dispatch 7 codes tables r buffer ColorCache.absent p
  let refAt (p : Nat) := Fast.LookupPixels.loop 7 codes tables r buffer ColorCache.absent p
  let .ok copyGreen := Fast.PrefixCode.build (lengths (greenAlphabetSize 0) 0 259)
    | return [some "copy green"]
  let copyCodes : GroupCodes 0 := {codes with green:=copyGreen, dist:=.single ⟨1,by decide⟩}
  let copyTables := Fast.LookupPixels.prepare copyCodes
  let stream := bytes [8,0,0,0,0,0,0]
  let copyAt (p : Nat) (hp : p≤56) :=
    let cursor : BitReader stream := ⟨0,7,p,by decide,by decide,hp⟩
    match Fast.LiteralBurst.dispatch 7 copyCodes copyTables cursor buffer ColorCache.absent 0 with
    | .error e => e.val.tag
    | .ok (out,after) => s!"{out.toArray.toList} at {after.pos}"
  return [
    expectEq "burst stops before a copy, then resumes after its four pixels" (copyAt 0 (by decide))
      "[4278910988, 4278910988, 4278910988, 4278910988, 4278910988, 4278910988, 4278910988] at 10",
    expectEq "a nonliteral before any output returns the original reference error" (copyAt 3 (by decide)) "invalidReference",
    expectEq "three native hits and original short-window fallback cursor" observed
      "3/1/6/10/[4278911756, 4278911756, 4278911756, 0, 0, 0, 0]",
    expectEq "short window resumes the original token path" (render (decodeAt 0)) (render (refAt 0)),
    expectEq "unrepresentable initial output position is already finished"
      (render (decodeAt (2^65))) (render (refAt (2^65)))]

/-- Lower-case hex of a byte array. -/
def hexOf (b : ByteArray) : String :=
  String.join (b.toList.map fun x =>
    let d := "0123456789abcdef".toList
    String.mk [d.getD (x.toNat / 16) '0', d.getD (x.toNat % 16) '0'])

/-- PNG output. The checksums are the published values for these inputs; the 1×1 file was
assembled independently (Python's `zlib` and `struct`) and is checked byte for byte. -/
def pngChecks : List Check :=
  let red : Image := ⟨1, 1, ⟨#[0x80FF0000], rfl⟩⟩
  [ expectEq "PNG chunk CRC-32 of IEND" (toString (Png.crc32 "IEND".toUTF8).toNat) (toString 0xAE426082)
  , expectEq "Adler-32 of Wikipedia" (toString (Png.adler32 "Wikipedia".toUTF8).toNat) (toString 0x11E60398)
  , expectEq "1x1 half-transparent red as PNG" (hexOf (toPng red))
      "89504e470d0a1a0a0000000d49484452000000010000000108060000001f15c48900000010494441547801010500faff00ff00008004810180192f85b00000000049454e44ae426082" ]

/-- Run every unit check; the `webp-test` executable (`Tests/UnitMain.lean`) calls this. -/
def runUnitTests : IO UInt32 := do
  let checks := pngChecks ++ wideChecks ++ burstBoundaryChecks ++ burstChecks ++ bulkChecks ++ sharedLiteralChecks ++ prefixReservoirChecks ++ normalBuilderChecks ++ simpleHeaderChecks ++ reservoirChecks ++ bitReaderChecks ++ prefixCodeChecks ++ prefixCodeReadChecks
                ++ prefixValueChecks ++ distanceChecks ++ copyChecks
                ++ colorCacheChecks ++ greenSymbolChecks ++ predictorChecks ++ tileTransformChecks ++ paletteStageChecks ++ entropySelectorChecks
                ++ (← cachedLookupChecks) ++ (← multiLookupChecks) ++ (← fileChecks) ++ (← attackChecks) ++ (← referenceChecks) ++ (← lookupIntegrationChecks)
  let failures := checks.filterMap id
  for f in failures do
    IO.eprintln s!"FAIL  {f}"
  if failures.isEmpty then
    IO.println s!"all {checks.length} unit checks passed"
    return 0
  else
    IO.eprintln s!"\n{failures.length} of {checks.length} checks failed"
    return 1
