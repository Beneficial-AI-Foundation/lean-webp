import CODE.LeanWebP.Decoder.BulkLiteral
import CODE.LeanWebP.Decoder.Fast.Pixels

namespace LeanWebP.Fast.LookupPixels

open LeanWebP.Spec
variable {b : ByteArray}

/-- The type of each table identifies the original code it refines. -/
structure Tables {cs : Nat} (g : GroupCodes cs) where
  green : Option (Lookup8.Table g.green)
  red   : Option (Lookup8.Table g.red)
  blue  : Option (Lookup8.Table g.blue)
  alpha : Option (Lookup8.Table g.alpha)
  dist  : Option (Lookup8.Table g.dist)

def tablePayloadBytes {n : Nat} {pc : PrefixCode n} (table : Option (Lookup8.Table pc)) : Nat :=
  match table with
  | none => 0
  | some t => t.payload.size

private theorem bytes_le {n : Nat} {pc : PrefixCode n} (t : Option (Lookup8.Table pc)) :
    tablePayloadBytes t ≤ 512 := by
  cases t with
  | none => simp [tablePayloadBytes]
  | some tbl => simp [tablePayloadBytes, tbl.size_eq]

/-- Sum the actual packed payload lengths of the five optional channel tables. -/
def Tables.payloadBytes {cs : Nat} {g : GroupCodes cs} (ts : Tables g) : Nat :=
  tablePayloadBytes ts.green + tablePayloadBytes ts.red + tablePayloadBytes ts.blue +
    tablePayloadBytes ts.alpha + tablePayloadBytes ts.dist

theorem Tables.payloadBytes_le {cs : Nat} {g : GroupCodes cs} (ts : Tables g) :
    ts.payloadBytes ≤ 2560 := by
  unfold Tables.payloadBytes
  have := bytes_le ts.green
  have := bytes_le ts.red
  have := bytes_le ts.blue
  have := bytes_le ts.alpha
  have := bytes_le ts.dist
  omega

def prepare {cs : Nat} (g : GroupCodes cs) : Tables g :=
  ⟨Lookup8.prepare 1 g.green, Lookup8.prepare 1 g.red, Lookup8.prepare 1 g.blue,
   Lookup8.prepare 1 g.alpha, Lookup8.prepare 1 g.dist⟩

/-- Try all four literal channels from one word. A miss leaves the original
reader available for the complete symbol decoder, including copies and cache references. -/
def loop {n cacheSize : Nat} (width : Nat) (codes : GroupCodes cacheSize) (tables : Tables codes)
    (r : BitReader b) (pixels : Vector UInt32 n) (cache : ColorCache cacheSize)
    (pos : Nat) : Except ClosedError (Vector UInt32 n × BitReader b) :=
  if hdone : n ≤ pos then
    .ok (pixels, r)
  else
    have hpos : pos < n := by omega
    match BulkLiteral.attempt codes tables.green tables.red tables.blue tables.alpha r with
    | some hit =>
      loop width codes tables hit.after (pixels.set pos hit.argb hpos) (cache.insert hit.argb) (pos + 1)
    | none =>
      match Lookup8.decode codes.green tables.green r with
      | .error e => .error e
      | .ok (greenSym, r₁) =>
          match classifyGreen greenSym with
          | .literal green =>
              match Lookup8.decode codes.red tables.red r₁ with
              | .error e => .error e
              | .ok (red, r₂) =>
                  match Lookup8.decode codes.blue tables.blue r₂ with
                  | .error e => .error e
                  | .ok (blue, r₃) =>
                      match Lookup8.decode codes.alpha tables.alpha r₃ with
                      | .error e => .error e
                      | .ok (alpha, r₄) =>
                          let argb :=
                            (UInt32.ofNat alpha.val <<< 24) |||
                            (UInt32.ofNat red.val <<< 16) |||
                            (green <<< 8) |||
                            UInt32.ofNat blue.val
                          loop width codes tables r₄ (pixels.set pos argb hpos)
                            (cache.insert argb) (pos + 1)
          | .cacheRef key hkey =>
              let argb := cache.lookup key hkey
              loop width codes tables r₁ (pixels.set pos argb hpos)
                (cache.insert argb) (pos + 1)
          | .lengthCode sym hsym =>
              have hdistAlphabet : sym < numDistanceCodes :=
                Nat.lt_of_lt_of_le hsym (by decide)
              match Lz77.prefixValue sym hdistAlphabet r₁ with
              | .error e => .error e
              | .ok (len, r₂) =>
                  match Lookup8.decode codes.dist tables.dist r₂ with
                  | .error e => .error e
                  | .ok (distSym, r₃) =>
                      match Lz77.prefixValue distSym.val distSym.isLt r₃ with
                      | .error e => .error e
                      | .ok (planeCode, r₄) =>
                          let dist :=
                            Lz77.planeCodeToDistance width planeCode.val planeCode.property
                          if hback : dist ≤ pos then
                            if hend : pos + len.val ≤ n then
                              have hd : 0 < dist :=
                                Lz77.planeCodeToDistance_pos width planeCode.val planeCode.property
                              let copied := WordCopy.copy pixels pos dist hd hback len.val hend
                              have hlen : 0 < len.val := len.property
                              loop width codes tables r₄ copied
                                (Fast.Pixels.insertRun cache copied pos len.val hend) (pos + len.val)
                            else
                              .error (ClosedError.invalidReference
                                "a backward reference would copy past the end of the image")
                          else
                            .error (ClosedError.invalidReference
                              "a backward reference points before the start of the image")
termination_by n - pos
decreasing_by all_goals omega

theorem loop_eq_ref {n cs : Nat} (width : Nat) (sel : CodeSelector cs)
    (codes : GroupCodes cs) (tables : Tables codes)
    (selected : ∀ pos, sel.codesFor width pos = some codes)
    (r : BitReader b) (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :
    loop width codes tables r pixels cache pos =
      LeanWebP.Pixels.decodePixels width sel r pixels cache pos := by
  rw [loop, LeanWebP.Pixels.decodePixels]
  split
  · rfl
  · simp only [selected, Lookup8.decode_eq_decodeSymbol]
    cases trial : BulkLiteral.attempt codes tables.green tables.red tables.blue tables.alpha r with
    | some hit =>
      obtain ⟨g, red, blue, alpha, r1, r2, r3, hg, hc, hr, hb, ha, hx⟩ := hit.sound
      simp only
      split
      · rename_i _ he
        rw [hg] at he
        contradiction
      · rename_i gs rr he
        rw [hg] at he
        cases he
        simp only [hc, hr, hb, ha, hx]
        apply loop_eq_ref width sel codes tables selected
    | none =>
      cases hg : codes.green.decodeSymbol r with
      | error e => rfl
      | ok p =>
        obtain ⟨g, rr⟩ := p
        simp only
        cases hc : classifyGreen g with
        | literal green =>
          simp only
          cases hred : codes.red.decodeSymbol rr with
          | error e => rfl
          | ok redR =>
            obtain ⟨red, r2⟩ := redR
            simp only
            cases hblue : codes.blue.decodeSymbol r2 with
            | error e => rfl
            | ok blueR =>
              obtain ⟨blue, r3⟩ := blueR
              simp only
              cases ha : codes.alpha.decodeSymbol r3 with
              | error e => rfl
              | ok alphaR =>
                obtain ⟨alpha, r4⟩ := alphaR
                simp only
                apply loop_eq_ref width sel codes tables selected
        | cacheRef key hkey => apply loop_eq_ref width sel codes tables selected
        | lengthCode sym hsym =>
          simp only
          cases hl : Lz77.prefixValue sym (Nat.lt_of_lt_of_le hsym (by decide)) rr with
          | error e => rfl
          | ok lenR =>
            obtain ⟨len, r2⟩ := lenR
            simp only
            cases hd : codes.dist.decodeSymbol r2 with
            | error e => rfl
            | ok distR =>
              obtain ⟨distSym, r3⟩ := distR
              simp only
              cases hd2 : Lz77.prefixValue distSym.val distSym.isLt r3 with
              | error e => rfl
              | ok planeR =>
                obtain ⟨planeCode, r4⟩ := planeR
                simp only
                repeat' first | rfl | rw [WordCopy.copy_eq] | rw [Fast.Pixels.insertRun_eq_ref] | apply loop_eq_ref width sel codes tables selected | split
termination_by n - pos
decreasing_by all_goals omega

/-- One table needs at most 256 × 8 simulated decisions and five tables at most
10,240. Require this many remaining encoded bits and at least 2,048 pixels so
large images compressed into tiny streams also bypass the build. -/
def worthPreparing (cacheSize precision groups pixels : Nat) (r : BitReader b) : Bool :=
  cacheSize == 0 && precision == 0 && groups == 1 &&
    pixels ≥ 256 * 8 && r.bitsRemaining ≥ 5 * 256 * 8

@[specialize] def decodeWith {n cs : Nat}
    (runGroup : Nat → (g : GroupCodes cs) → Tables g → BitReader b → Vector UInt32 n →
      ColorCache cs → Nat → Except ClosedError (Vector UInt32 n × BitReader b))
    (width : Nat) (sel : CodeSelector cs) (r : BitReader b)
    (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :=
  if worthPreparing cs sel.precision sel.groups.size n r then
    match sel.groups[0]? with
    | some codes => runGroup width codes (prepare codes) r pixels cache pos
    | none => Fast.Pixels.decodePixels width sel r pixels cache pos
  else Fast.Pixels.decodePixels width sel r pixels cache pos

theorem decodeWith_eq_ref {n cs : Nat}
    (runGroup : Nat → (g : GroupCodes cs) → Tables g → BitReader b → Vector UInt32 n →
      ColorCache cs → Nat → Except ClosedError (Vector UInt32 n × BitReader b))
    (correct : ∀ width (sel : CodeSelector cs) codes tables,
      (∀ i, sel.codesFor width i = some codes) → ∀ r pixels cache pos,
      runGroup width codes tables r pixels cache pos = LeanWebP.Pixels.decodePixels width sel r pixels cache pos)
    (width : Nat) (sel : CodeSelector cs) (r : BitReader b)
    (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :
    decodeWith runGroup width sel r pixels cache pos = LeanWebP.Pixels.decodePixels width sel r pixels cache pos := by
  unfold decodeWith
  split
  · rename_i h
    simp only [worthPreparing, Bool.and_eq_true, beq_iff_eq, and_assoc] at h
    split
    · rename_i codes hcodes
      apply correct
      intro i
      simpa [CodeSelector.codesFor, h.2.1] using hcodes
    · exact Fast.Pixels.decodePixels_eq_ref ..
  · exact Fast.Pixels.decodePixels_eq_ref ..

def decode {n cs : Nat} (width : Nat) (sel : CodeSelector cs) (r : BitReader b)
    (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :=
  decodeWith loop width sel r pixels cache pos

theorem decode_eq_ref {n cs : Nat} (width : Nat) (sel : CodeSelector cs) (r : BitReader b)
    (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :
    decode width sel r pixels cache pos = LeanWebP.Pixels.decodePixels width sel r pixels cache pos :=
  decodeWith_eq_ref loop loop_eq_ref ..

end LeanWebP.Fast.LookupPixels
