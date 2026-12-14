/-
The fast decoder agrees with the reference decoder frozen at 8c58edf.

`CODE/LeanWebP/Reference.lean` is the decoder at 8c58edf with `decode` renamed
to `decodeRef`; `scripts/reference.sha256` locks its import graph. (The one later
change in that graph, the disposition of `notWebP` in `Error.lean`, does not
affect any decode result.) The fast
path is related to it module by module by the `*_eq_ref` lemmas next to the
code in `CODE/LeanWebP/Decoder/Fast/`; `Fast.decodeBody_eq_ref` is the last
link, and this theorem lifts it to the public entry point.
-/
import CODE.LeanWebP.Decoder.Decode
import SPEC.LeanWebPSpec.SPECS_FOR_HUMANS.Correctness.ReferenceDecoder

namespace LeanWebPProofs

open LeanWebP

/-- Public decoding preserves every result of the decoder frozen at 8c58edf. -/
theorem decode_eq_ref : LeanWebPSpec.decode_eq_ref := by
  intro cfg bytes
  simp only [decode, decodeRef, Fast.decodeBody_eq_ref]

end LeanWebPProofs
