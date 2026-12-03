import CODE.LeanWebP.Decoder.Fast.PreparedKernel

namespace LeanWebP.Fast.CachedLookup

open MultiLookup
variable {b : ByteArray}

/-- Retain at most 80 packed 512-byte tables, and scan at most 80 group records. -/
abbrev tableLimit : Nat := 80

inductive Channels where
  | all
  | green

def Channels.build {cs : Nat} : (mode : Channels) → (g : GroupCodes cs) → LookupPixels.Tables g
  | .all, g => LookupPixels.prepare g
  | .green, g => ⟨Lookup8.prepare 1 g.green, none, none, none, none⟩

private def canonical {n : Nat} : PrefixCode n → Nat
  | .single _ => 0
  | .canonical .. => 1

private def channelCount {cs : Nat} (mode : Channels) (g : GroupCodes cs) : Nat :=
  match mode with
  | .all => canonical g.green + canonical g.red + canonical g.blue + canonical g.alpha + canonical g.dist
  | .green => canonical g.green

/-- A bounded prepass counts tables that will allocate. A singleton costs zero. -/
def weight {cs : Nat} (mode : Channels) (sel : CodeSelector cs) : Nat :=
  sel.groups.foldl (fun acc g => acc + channelCount mode g) 0

private theorem bytes_prepare {n : Nat} (pc : PrefixCode n) :
    LookupPixels.tablePayloadBytes (Lookup8.prepare 1 pc) = canonical pc * 512 := by
  cases pc <;> simp [Lookup8.prepare, LookupPixels.tablePayloadBytes, canonical, Lookup8.Table.size_eq]

private theorem groupBytes_build {cs : Nat} (mode : Channels) (g : GroupCodes cs) :
    (mode.build g).payloadBytes = channelCount mode g * 512 := by
  cases mode with
  | all =>
    simp only [Channels.build, LookupPixels.prepare, LookupPixels.Tables.payloadBytes,
      bytes_prepare, channelCount, Nat.add_mul]
  | green =>
    change LookupPixels.tablePayloadBytes (Lookup8.prepare 1 g.green) = canonical g.green * 512
    exact bytes_prepare _

def payload {cs limit : Nat} (s : PreparedSelector cs limit) : Nat :=
  s.groups.foldl (fun acc g => acc + g.tables.payloadBytes) 0

theorem payload_eq {cs : Nat} (mode : Channels) (sel : CodeSelector cs)
    (hg : sel.groups.size ≤ tableLimit) :
    payload (prepareWith mode.build sel hg) = weight mode sel * 512 := by
  simp only [payload, prepareWith, Array.foldl_map, groupBytes_build, weight]
  rw [← Array.foldl_toList, ← Array.foldl_toList]
  generalize sel.groups.toList = gs
  suffices ∀ acc : Nat,
      gs.foldl (fun a g => a + channelCount mode g * 512) (acc * 512) =
        gs.foldl (fun a g => a + channelCount mode g) acc * 512 by exact this 0
  induction gs with
  | nil => simp
  | cons g rest ih =>
    intro acc
    simp only [List.foldl_cons, ← Nat.add_mul]
    exact ih _

theorem payload_le {cs : Nat} (mode : Channels) (sel : CodeSelector cs)
    (hg : sel.groups.size ≤ tableLimit) (cost : weight mode sel ≤ tableLimit) :
    payload (prepareWith mode.build sel hg) ≤ 40960 := by
  rw [payload_eq]
  change weight mode sel ≤ 80 at cost
  omega

/-- Prefer all channels when their tables fit, then try just the green code. -/
def choosePlan {cs : Nat} (sel : CodeSelector cs) : Channels × Nat :=
  let allCost := weight .all sel
  if allCost ≤ tableLimit then (.all, allCost) else (.green, weight .green sel)

theorem admitted_payload_le {cs : Nat} (sel : CodeSelector cs) (hg : sel.groups.size ≤ tableLimit)
    (admitted : (choosePlan sel).2 ≤ tableLimit) :
    payload (prepareWith (choosePlan sel).1.build sel hg) ≤ 40960 := by
  by_cases h : weight .all sel ≤ tableLimit
  · simpa only [choosePlan, h, ↓reduceIte] using payload_le .all sel hg h
  · simp only [choosePlan, h, ↓reduceIte] at admitted ⊢
    exact payload_le .green sel hg admitted

/-- Reject unbounded metadata and small or untiled streams before inspecting any code. -/
abbrev EligibleGroups (groups precision pixels : Nat) : Prop :=
  2 ≤ groups ∧ groups ≤ tableLimit ∧ precision ≠ 0 ∧ 2048 * groups ≤ pixels

abbrev EligibleTables (tables remainingBits : Nat) : Prop :=
  0 < tables ∧ tables ≤ tableLimit ∧ 2048 * tables ≤ remainingBits

/-- The per-group pixel threshold precedes the prepass. Each actual table requires
2,048 remaining bits, the worst-case number of eight-bit construction decisions. -/
def decode {n cs : Nat} (width : Nat) (sel : CodeSelector cs) (r : BitReader b)
    (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :=
  if hg : EligibleGroups sel.groups.size sel.precision n then
    let plan := choosePlan sel
    if EligibleTables plan.2 r.bitsRemaining then
      PreparedKernel.run width (prepareWith plan.1.build sel hg.2.1) r pixels cache pos
    else Fast.Pixels.decodePixels width sel r pixels cache pos
  else Fast.Pixels.decodePixels width sel r pixels cache pos

theorem decode_eq_ref {n cs : Nat} (width : Nat) (sel : CodeSelector cs) (r : BitReader b)
    (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :
    decode width sel r pixels cache pos = LeanWebP.Pixels.decodePixels width sel r pixels cache pos := by
  unfold decode
  split
  · dsimp only
    split
    · rw [PreparedKernel.run_eq]
      exact loop_eq_ref width sel _ (selectWith_eq_codesFor _ sel _ width) ..
    · exact Fast.Pixels.decodePixels_eq_ref ..
  · exact Fast.Pixels.decodePixels_eq_ref ..

end LeanWebP.Fast.CachedLookup
