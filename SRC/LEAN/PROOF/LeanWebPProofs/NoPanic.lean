/-
Property 1: no partial behaviour.

Read `docs/PROOFS.md` first. The plain-English promise is "never reads or writes
outside its memory"; stated literally in Lean that is true of every program and
says nothing about this decoder. What is claimed and checked here is narrower and
actually meaningful: the decoder contains no `partial def`, no `panic!`, and no
accessor that can fail at runtime, so there is no input for which it gets stuck,
aborts, or reads a value that was never written.

Three mechanisms, none of which is a theorem in this file:

1. **Types.** Buffers are `Vector α n` indexed by `Fin n`; `ByteArray` reads go
   through `uget`/`b[i]'h` with the obligation discharged at the call site. An
   out-of-range access is not expressible, so there is nothing to prove.
2. **`scripts/check.sh`.** Rejects `partial def`, `panic!`, `unsafe`,
   `native_decide`, `@[extern]` and failing accessors anywhere in
   `LeanWebP/Decoder/` and `LeanWebP/Spec/`. Run in CI on every push.
3. **`#print axioms`.** Each top-level theorem must depend on no `sorryAx` and no
   `Lean.ofReduceBool`. Output pasted into `docs/PROOFS.md`.

What remains for this file are the facts the types do not give for free.
-/
import CODE.LeanWebP.Decoder.Decode
import SPEC.LeanWebPSpec.SPECS_FOR_HUMANS.Stability.Bounds

namespace LeanWebPProofs

open LeanWebP

/-- A successfully decoded image has the width and height of the header `inspect`
reports for the same bytes. -/
theorem decode_dims {cfg : Config} {b : ByteArray} {img : Image}
    (h : decode cfg b = .ok img) :
    ∃ hdr : Header, inspect b = .ok hdr ∧ img.width = hdr.width ∧ img.height = hdr.height := by
  unfold decode at h
  cases hl : locateHeader b with
  | error e => simp [hl, bind, Except.bind] at h
  | ok ch =>
  obtain ⟨c, hdr⟩ := ch
  cases hs : hdr.checkSize cfg with
  | error x => simp [hl, hs, bind, Except.bind, Except.mapError] at h
  | ok hsz =>
  obtain ⟨hsize⟩ := hsz
  cases hb : Fast.decodeBody cfg hdr hsize b c with
  | error x =>
      simp [hl, hs, hb, bind, Except.bind, Except.mapError] at h
  | ok img' =>
      simp [hl, hs, hb, bind, Except.bind, Except.mapError] at h
      subst h
      refine ⟨hdr, by simp [inspect, hl, Except.map], ?_⟩
      unfold Fast.decodeBody at hb
      split at hb
      · simp only [bind, Except.bind] at hb
        split at hb
        · cases hb
        · simp only [pure, Except.pure, Except.ok.injEq] at hb
          subst hb
          exact ⟨rfl, rfl⟩
      · cases hb

/-- Dimensions parsed from the header are always within the format's range, so no
caller has to defend against a zero or absurd width. Both sides are 14-bit
`value - 1` fields, hence `1 .. 2^14`.

**Proved**, and structurally: `Header` carries the bounds as fields, which
`parseHeader` discharges from the 14-bit mask at construction. No `parseHeader`
result can exist without them, so there is nothing left to establish here --
which is also what let the runtime width check in `decodeBody` be deleted. -/
theorem parseHeader_dimensions : LeanWebPSpec.parseHeader_dimensions := by
  refine ⟨?_, ?_, ?_⟩
  · intro _b _c hdr _h
    exact ⟨hdr.hwidth.1, hdr.hwidth.2, hdr.hheight.1, hdr.hheight.2⟩
  · intro _b hdr _h
    exact ⟨hdr.hwidth.1, hdr.hwidth.2, hdr.hheight.1, hdr.hheight.2⟩
  · intro _cfg _b img h
    obtain ⟨hdr, _, hw, hh⟩ := decode_dims h
    rw [hw, hh]
    exact ⟨hdr.hwidth.1, hdr.hwidth.2, hdr.hheight.1, hdr.hheight.2⟩

/-- A located chunk is always inside its input. Holds by construction: the proof
is a field of `Riff.Chunk`, not an obligation discharged here. Recorded so the
property is greppable from this file. -/
theorem chunk_in_range : LeanWebPSpec.chunk_in_range := by
  intro _b c
  exact c.inRange

/-- The colour cache's hash always names a slot that exists. The lemma itself is
`LeanWebP.hashKey_lt` in `CODE/LeanWebP/Decoder/ColorCache.lean`, where the cache
uses it to index without a runtime check; this is its spec-typed form. -/
theorem hashKey_lt : LeanWebPSpec.hashKey_lt := by
  refine ⟨?_, ?_, ?_⟩
  · intro argb _bits h
    exact LeanWebP.hashKey_lt argb h
  · intro argb bits h
    rw [Fast.ColorCache.hashKey_eq_ref]
    exact LeanWebP.hashKey_lt argb h
  · intro argb shift bits hb h hs
    rw [Fast.RunSlots.slotIndex_eq_ref argb shift bits hb h hs]
    exact LeanWebP.hashKey_lt argb h

/-
`decodeSymbol_in_alphabet` is proved in `PrefixCodes.lean`.

Note on CVE-2023-4863: libwebp's bug was a *second-level lookup table* sized by a
counting pass that disagreed with the filling pass (see docs/PROOFS.md). The fast
decoder here has a first-level table only (`Decoder/Lookup8.lean`): 256 entries,
fixed by its type, with the counts/offsets canonical decoder beyond 8 bits. That
specific defect therefore has no counterpart here -- not because it was proved
impossible, but because the structure it lived in does not exist. Do not claim to
have proved libwebp's bug away.
-/

end LeanWebPProofs
