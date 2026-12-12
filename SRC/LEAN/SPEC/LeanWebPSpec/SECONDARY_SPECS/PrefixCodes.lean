/-
Secondary specs about prefix codes: facts used to prove the user-facing ones.
-/
import CODE.LeanWebP.Decoder.PrefixCode

namespace LeanWebPSpec

open LeanWebP

/--SECONDARY SPEC
The decoder's step-by-step table check (the "Kraft walk") reports no unused space if and only if
the counted codes together occupy the whole code space of 2^15 positions.
-/
def kraftWalk_saturates : Prop :=
  ∀ (counts : Vector Nat lengthSlots),
    PrefixCode.kraftWalk counts 1 1 = .ok 0 ↔
    PrefixCode.weightedSum counts 1 = 2 ^ Spec.maxCodeLength

end LeanWebPSpec
