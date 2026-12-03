/-
Property 2: the decoder always finishes.

This property is discharged by construction rather than by a theorem, and it is
worth being blunt about what that means.

Every function in `LeanWebP/Decoder/` is a total `def`. Lean accepts a recursive
`def` only after it has checked a decreasing measure, so acceptance of the file
*is* the termination proof -- there is no separate statement left to make. The
`theorem` below is therefore trivially true and proves nothing; it exists so that
`#print axioms` can be run against this property and so the claim is greppable.

The real work is in the decoder, in the `termination_by` clauses, and the
non-obvious cases are named here so a reviewer knows where to look:

- **LZ77 copy loop** (`Decoder/Lz77.lean`): the measure is remaining *output*
  pixels, not input position. A backward reference consumes no input while
  emitting many pixels, so an input-based measure does not decrease.
- **Code-length repeat codes 16/17/18** (`Decoder/HuffmanTable.lean`): these
  expand to runs of lengths. The measure is remaining symbols to assign.
- **Chunk/transform scanning**: remaining bytes in the window.

If any of these is later written as a `partial def` to get it past the elaborator,
this property is void, `scripts/check.sh` fails, and `docs/PROOFS.md` must
say so.
-/
import CODE.LeanWebP.Decoder.Decode
import SPEC.LeanWebPSpec.SPECS_FOR_HUMANS.Stability.Limits

namespace LeanWebPProofs

open LeanWebP

/-- `decode` is a function, so it returns on every input. Trivially true: it
records the property rather than establishing it. See the comment above. -/
theorem decode_total : LeanWebPSpec.decode_total := by
  intro cfg b
  exact ⟨_, rfl⟩

end LeanWebPProofs
