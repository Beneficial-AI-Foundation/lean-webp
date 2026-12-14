import Challenge.Definitions.LeanWebPSpec.SPECS_FOR_HUMANS.Correctness.ReferenceDecoder

namespace LeanWebPProofs

/-- For every file and every setting, the fast decoder gives exactly the same result as the simpler reference decoder kept in the project: the same image, or the same error. -/
theorem decode_eq_ref : LeanWebPSpec.decode_eq_ref := sorry

end LeanWebPProofs
