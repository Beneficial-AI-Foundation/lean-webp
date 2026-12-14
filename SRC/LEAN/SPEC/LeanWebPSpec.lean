/-
The guarantees of lean-webp, as statements. Proofs are in `PROOF/LeanWebPProofs`.

PRIMARY specs (the ones users see) are in `SPECS_FOR_HUMANS/<Category>/`;
SECONDARY specs (used to prove other specs) are in `SECONDARY_SPECS/`. The
classification comes from `SRC/TOOLS/SpecGraph.lean`; see `DEPENDENCIES.md`.
-/
import SPEC.LeanWebPSpec.SPECS_FOR_HUMANS.Security.PrefixCodes
import SPEC.LeanWebPSpec.SPECS_FOR_HUMANS.Security.Routing
import SPEC.LeanWebPSpec.SPECS_FOR_HUMANS.Stability.Bounds
import SPEC.LeanWebPSpec.SPECS_FOR_HUMANS.Stability.Limits
import SPEC.LeanWebPSpec.SPECS_FOR_HUMANS.Correctness.ReferenceDecoder
import SPEC.LeanWebPSpec.SPECS_FOR_HUMANS.Correctness.CodeTables
import SPEC.LeanWebPSpec.SPECS_FOR_HUMANS.Correctness.Header
import SPEC.LeanWebPSpec.SECONDARY_SPECS.PrefixCodes
