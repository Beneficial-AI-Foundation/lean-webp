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
2. **`scripts/check-gates.sh`.** Rejects `partial def`, `panic!`, `unsafe`,
   `native_decide`, `@[extern]` and failing accessors anywhere in
   `LeanWebP/Decoder/` and `LeanWebP/Spec/`. Run in CI on every push.
3. **`#print axioms`.** Each top-level theorem must depend on no `sorryAx` and no
   `Lean.ofReduceBool`. Output pasted into `docs/PROOFS.md`.

What remains for this file are the facts the types do not give for free.
-/
import LeanWebP.Decoder.Decode

namespace LeanWebP.Proofs

open LeanWebP

/-- Dimensions parsed from the header are always within the format's range, so no
caller has to defend against a zero or absurd width. Both sides are 14-bit
`value - 1` fields, hence `1 .. 2^14`.

**Proved**, and structurally: `Header` carries the bounds as fields, which
`parseHeader` discharges from the 14-bit mask at construction. No `parseHeader`
result can exist without them, so there is nothing left to establish here --
which is also what let the runtime width check in `decodeBody` be deleted. -/
theorem parseHeader_dimensions {b : ByteArray} {c : Riff.Chunk b} {hdr : Header}
    (_h : parseHeader b c = .ok hdr) :
    1 ≤ hdr.width ∧ hdr.width ≤ Spec.maxDimension ∧
    1 ≤ hdr.height ∧ hdr.height ≤ Spec.maxDimension :=
  ⟨hdr.hwidth.1, hdr.hwidth.2, hdr.hheight.1, hdr.hheight.2⟩

/-- A located chunk is always inside its input. Holds by construction: the proof
is a field of `Riff.Chunk`, not an obligation discharged here. Recorded so the
property is greppable from this file. -/
theorem chunk_in_range {b : ByteArray} (c : Riff.Chunk b) :
    c.offset + c.length ≤ b.size := c.inRange

/-
Arriving with `Decoder/HuffmanTable.lean` on days 3-4, the substantive theorem
for this property:

    theorem decodeSymbol_in_alphabet (tbl : PrefixCode n) (r : BitReader) :
        (decodeSymbol tbl r).symbol < n

Note on CVE-2023-4863: libwebp's bug was a *second-level lookup table* sized by a
counting pass that disagreed with the filling pass (see docs/DESIGN.md). v1 of
this decoder uses a counts/offsets canonical decoder with no lookup table at all,
so that specific defect has no counterpart here -- not because it was proved
impossible, but because the structure it lived in does not exist. If the
two-level table is added later for speed, its size theorem becomes the direct
analogue and must land with it. Say it this way in the write-up; do not claim to
have proved libwebp's bug away.
-/

end LeanWebP.Proofs
