/-
Axiom audit. Run by `scripts/check-axioms.sh`.

Every theorem the project claims is listed here. The gate fails if any of them
depends on `sorryAx` (an unproved statement) or `Lean.ofReduceBool` (a
`native_decide`, which moves trust from the kernel to the compiler), apart from
the handful named as open in `docs/PROOFS.md`.

`propext`, `Classical.choice` and `Quot.sound` are the three standard axioms of
Lean's own logic and appear in essentially any development; they are not
project-specific assumptions.
-/
import LeanWebP
open LeanWebP LeanWebP.Proofs

#print axioms LeanWebP.Image.pixels_size
#print axioms LeanWebP.Proofs.decode_output_size
#print axioms LeanWebP.Proofs.decode_pixelCount
#print axioms LeanWebP.Header.checkSize_rejects_oversize
#print axioms LeanWebP.Proofs.decode_rejects_oversize
#print axioms LeanWebP.Proofs.parseHeader_dimensions
#print axioms LeanWebP.Proofs.chunk_in_range
#print axioms LeanWebP.Proofs.decodeSymbol_in_alphabet
#print axioms LeanWebP.Proofs.single_consumes_nothing
#print axioms LeanWebP.Proofs.canonical_lookup_in_range
#print axioms LeanWebP.Proofs.disposition_ne_decoded
#print axioms LeanWebP.Proofs.closed_errors_are_rejected
#print axioms LeanWebP.Proofs.routable_errors
#print axioms LeanWebP.Proofs.vp8x_is_rejected
#print axioms LeanWebP.Proofs.truncated_is_rejected
#print axioms LeanWebP.Proofs.decode_total
#print axioms LeanWebP.hashKey_lt
#print axioms LeanWebP.Lz77.planeCodeToDistance_pos
#print axioms LeanWebP.Spec.RepeatCode.offset_pos
#print axioms LeanWebP.Spec.codeToPlane_size
#print axioms LeanWebP.sumFrom_step
#print axioms LeanWebP.count_le_sumFrom
#print axioms LeanWebP.PrefixCode.weightedSum_step
#print axioms LeanWebP.PrefixCode.weightedSum_done
#print axioms LeanWebP.PrefixCode.kraftWalk_invariant
#print axioms LeanWebP.PrefixCode.countsOf_get
#print axioms LeanWebP.PrefixCode.orderFrom_step
#print axioms LeanWebP.PrefixCode.orderFrom_done
#print axioms LeanWebP.PrefixCode.sumFrom_countsOf_eq
#print axioms LeanWebP.PrefixCode.symbolsFrom_step
#print axioms LeanWebP.PrefixCode.symbolsFrom_done
#print axioms LeanWebP.PrefixCode.symbolsFrom_size
#print axioms LeanWebP.PrefixCode.symbolsOfLength_size
#print axioms LeanWebP.PrefixCode.weightedSum_eq_kraftFrom
#print axioms LeanWebP.PrefixCode.weightedSum_eq_kraft
#print axioms LeanWebP.Spec.countFrom_step
#print axioms LeanWebP.Spec.countFrom_done
#print axioms LeanWebP.Spec.kraftFrom_step
#print axioms LeanWebP.Spec.kraftFrom_done
#print axioms LeanWebP.sumFrom_done
#print axioms LeanWebP.Proofs.tally_matches_order
#print axioms LeanWebP.Proofs.kraftWalk_saturates
#print axioms LeanWebP.Proofs.symbols_match_count
-- The specification link: Spec.kraftFrom <-> what the decoder runs.
#print axioms LeanWebP.Proofs.kraft_condition_of_walk

-- Property 5: stated, tested, not proved. The only `sorry` in the repository.
#print axioms LeanWebP.Proofs.decode_encode
