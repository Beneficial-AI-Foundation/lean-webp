import CODE.LeanWebP.Decoder.Fast.BurstDecode

namespace LeanWebP.Fast.MultiLookup

open LeanWebP.Spec
variable {b : ByteArray}

/-- At most 16 groups × 5 canonical tables × 512 payload bytes. -/
abbrev maxGroups : Nat := 16

structure PreparedGroup (cs : Nat) where
  codes : GroupCodes cs
  tables : LookupPixels.Tables codes

structure PreparedSelector (cs : Nat) (limit : Nat := maxGroups) where
  groups : Array (PreparedGroup cs)
  bounded : groups.size ≤ limit
  entropy : Array Nat
  precision : Nat
  entropyWidth : Nat

/-- Map only over the already parsed, checked array. No group IDs are used as sizes. -/
@[specialize] def prepareWith {cs limit : Nat} (build : (g : GroupCodes cs) → LookupPixels.Tables g)
    (sel : CodeSelector cs) (h : sel.groups.size ≤ limit) : PreparedSelector cs limit :=
  { groups := sel.groups.map fun g => ⟨g, build g⟩
    bounded := by simpa using h
    entropy := sel.entropy
    precision := sel.precision
    entropyWidth := sel.entropyWidth }

def prepare {cs : Nat} (sel : CodeSelector cs) (h : sel.groups.size ≤ maxGroups) :
    PreparedSelector cs := prepareWith LookupPixels.prepare sel h

/-- Use the original tile arithmetic at each symbol's starting position,
including the new position after an overlapping run crosses rows or tiles. -/
def PreparedSelector.select {cs limit : Nat} (g : PreparedSelector cs limit) (width pos : Nat) :
    Option (PreparedGroup cs) :=
  if g.precision == 0 then g.groups[0]?
  else
    let tile := Fast.Pixels.entropyTileIndex width pos g.precision g.entropyWidth
    match g.entropy[tile]? with
    | none => none
    | some i => g.groups[i]?

theorem selectWith_eq_codesFor {cs limit : Nat} (build : (g : GroupCodes cs) → LookupPixels.Tables g)
    (sel : CodeSelector cs) (h : sel.groups.size ≤ limit)
    (width pos : Nat) :
    ((prepareWith build sel h).select width pos).map PreparedGroup.codes = sel.codesFor width pos := by
  simp only [prepareWith, PreparedSelector.select, CodeSelector.codesFor, Fast.Pixels.entropyTileIndex_eq]
  by_cases hp : sel.precision == 0
  · simp [hp, Array.getElem?_map, Option.map_map, Function.comp_def]
  · simp only [hp, Bool.false_eq_true, ↓reduceIte]
    cases sel.entropy[pos / width / 2 ^ sel.precision * sel.entropyWidth +
      pos % width / 2 ^ sel.precision]? <;>
      simp [Array.getElem?_map, Option.map_map, Function.comp_def]

theorem select_eq_codesFor {cs : Nat} (sel : CodeSelector cs) (h : sel.groups.size ≤ maxGroups)
    (width pos : Nat) :
    ((prepare sel h).select width pos).map PreparedGroup.codes = sel.codesFor width pos :=
  selectWith_eq_codesFor LookupPixels.prepare sel h width pos

def loop {n cacheSize limit : Nat} (width : Nat) (groups : PreparedSelector cacheSize limit)
    (r : BitReader b) (pixels : Vector UInt32 n) (cache : ColorCache cacheSize)
    (pos : Nat) : Except ClosedError (Vector UInt32 n × BitReader b) :=
  if hdone : n ≤ pos then
    .ok (pixels, r)
  else
    have hpos : pos < n := by omega
    match groups.select width pos with
    | none => .error (ClosedError.invalidHuffman
        "the entropy image names a prefix code group the stream did not supply")
    | some group =>
      match Lookup8.decode group.codes.green group.tables.green r with
      | .error e => .error e
      | .ok (greenSym, r₁) =>
          match classifyGreen greenSym with
          | .literal green =>
              match Lookup8.decode group.codes.red group.tables.red r₁ with
              | .error e => .error e
              | .ok (red, r₂) =>
                  match Lookup8.decode group.codes.blue group.tables.blue r₂ with
                  | .error e => .error e
                  | .ok (blue, r₃) =>
                      match Lookup8.decode group.codes.alpha group.tables.alpha r₃ with
                      | .error e => .error e
                      | .ok (alpha, r₄) =>
                          let argb :=
                            (UInt32.ofNat alpha.val <<< 24) |||
                            (UInt32.ofNat red.val <<< 16) |||
                            (green <<< 8) |||
                            UInt32.ofNat blue.val
                          loop width groups r₄ (pixels.set pos argb hpos)
                            (Fast.ColorCache.insert cache argb) (pos + 1)
          | .cacheRef key hkey =>
              let argb := cache.lookup key hkey
              loop width groups r₁ (pixels.set pos argb hpos)
                (Fast.ColorCache.insert cache argb) (pos + 1)
          | .lengthCode sym hsym =>
              have hdistAlphabet : sym < numDistanceCodes :=
                Nat.lt_of_lt_of_le hsym (by decide)
              match Lz77.prefixValue sym hdistAlphabet r₁ with
              | .error e => .error e
              | .ok (len, r₂) =>
                  match Lookup8.decode group.codes.dist group.tables.dist r₂ with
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
                              loop width groups r₄ copied
                                (Fast.Pixels.insertRun cache copied pos len.val hend) (pos + len.val)
                            else
                              .error (ClosedError.invalidReference
                                "a backward reference would copy past the end of the image")
                          else
                            .error (ClosedError.invalidReference
                              "a backward reference points before the start of the image")
termination_by n - pos
decreasing_by all_goals omega

theorem loop_eq_ref {n cs limit : Nat} (width : Nat) (sel : CodeSelector cs)
    (groups : PreparedSelector cs limit)
    (selected : ∀ pos, (groups.select width pos).map PreparedGroup.codes = sel.codesFor width pos)
    (r : BitReader b) (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :
    loop width groups r pixels cache pos =
      LeanWebP.Pixels.decodePixels width sel r pixels cache pos := by
  rw [loop, LeanWebP.Pixels.decodePixels]
  split
  · rfl
  · rw [← selected pos]
    cases chosen : groups.select width pos with
    | none => rfl
    | some group =>
      simp only [Option.map_some, Lookup8.decode_eq_decodeSymbol]
      cases hg : group.codes.green.decodeSymbol r with
      | error e => rfl
      | ok p =>
        obtain ⟨g, rr⟩ := p
        simp only
        cases hc : classifyGreen g with
        | literal green =>
          simp only
          cases hred : group.codes.red.decodeSymbol rr with
          | error e => rfl
          | ok redR =>
            obtain ⟨red, r2⟩ := redR
            simp only
            cases hblue : group.codes.blue.decodeSymbol r2 with
            | error e => rfl
            | ok blueR =>
              obtain ⟨blue, r3⟩ := blueR
              simp only
              cases ha : group.codes.alpha.decodeSymbol r3 with
              | error e => rfl
              | ok alphaR =>
                obtain ⟨alpha, r4⟩ := alphaR
                simp only
                rw [Fast.ColorCache.insert_eq_ref]
                apply loop_eq_ref width sel groups selected
        | cacheRef key hkey =>
          simp only
          rw [Fast.ColorCache.insert_eq_ref]
          apply loop_eq_ref width sel groups selected
        | lengthCode sym hsym =>
          simp only
          cases hl : Lz77.prefixValue sym (Nat.lt_of_lt_of_le hsym (by decide)) rr with
          | error e => rfl
          | ok lenR =>
            obtain ⟨len, r2⟩ := lenR
            simp only
            cases hd : group.codes.dist.decodeSymbol r2 with
            | error e => rfl
            | ok distR =>
              obtain ⟨distSym, r3⟩ := distR
              simp only
              cases hd2 : Lz77.prefixValue distSym.val distSym.isLt r3 with
              | error e => rfl
              | ok planeR =>
                obtain ⟨planeCode, r4⟩ := planeR
                simp only
                repeat' first | rfl | rw [WordCopy.copy_eq] | rw [Fast.Pixels.insertRun_eq_ref] | apply loop_eq_ref width sel groups selected | split
termination_by n - pos
decreasing_by all_goals omega

/-- Only cache-absent tiled streams may opt into this additional path. The
minimum pixels and remaining bits grow linearly with group setup work. -/
abbrev Eligible (cacheSize precision groups pixels remainingBits : Nat) : Prop :=
  cacheSize = 0 ∧ precision ≠ 0 ∧ 2 ≤ groups ∧ groups ≤ maxGroups ∧
    2048 * groups ≤ pixels ∧ 10240 * groups ≤ remainingBits

@[specialize] def decodeWith {n cs : Nat}
    (preparedLoop : Nat → PreparedSelector cs → BitReader b → Vector UInt32 n → ColorCache cs →
      Nat → Except ClosedError (Vector UInt32 n × BitReader b))
    (width : Nat) (sel : CodeSelector cs) (r : BitReader b)
    (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :=
  if h : Eligible cs sel.precision sel.groups.size n r.bitsRemaining then
    preparedLoop width (prepare sel h.2.2.2.1) r pixels cache pos
  else LiteralBurst.decode width sel r pixels cache pos

def decode {n cs : Nat} (width : Nat) (sel : CodeSelector cs) (r : BitReader b)
    (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :=
  decodeWith loop width sel r pixels cache pos

theorem decode_eq_ref {n cs : Nat} (width : Nat) (sel : CodeSelector cs) (r : BitReader b)
    (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :
    decode width sel r pixels cache pos = LeanWebP.Pixels.decodePixels width sel r pixels cache pos := by
  unfold decode decodeWith
  split
  · apply loop_eq_ref
    exact select_eq_codesFor sel _ width
  · exact LiteralBurst.decode_eq_ref ..

private theorem sumPayloadBytes_le {cs : Nat} (groups : List (PreparedGroup cs)) :
    (groups.map fun g => g.tables.payloadBytes).sum ≤ groups.length * 2560 := by
  induction groups with
  | nil => simp
  | cons group rest ih =>
    simp only [List.map_cons, List.sum_cons, List.length_cons, Nat.add_mul]
    have := group.tables.payloadBytes_le
    omega

/-- Sum of the actual retained payload lengths across all five channels of every prepared group. -/
theorem payloadBudget {cs : Nat} (prepared : PreparedSelector cs) :
    (prepared.groups.toList.map fun g => g.tables.payloadBytes).sum ≤ 40960 := by
  have total := sumPayloadBytes_le prepared.groups.toList
  have bound : prepared.groups.size ≤ 16 := prepared.bounded
  simp only [Array.length_toList] at total
  omega

end LeanWebP.Fast.MultiLookup
