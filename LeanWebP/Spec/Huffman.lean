/-
WHAT a valid canonical prefix code is.

Part of the human-reviewed specification. This is the property libwebp's
`BuildHuffmanTable` failed to enforce for second-level tables (CVE-2023-4863):
a code assignment must be *exactly* subscribed, never over-subscribed.
-/

namespace LeanWebP.Spec

/-- Maximum prefix code length in the WebP lossless format (RFC 9649 §3). -/
def maxCodeLength : Nat := 15

/-- Kraft sum numerator: `Σ 2^(maxCodeLength - len)` over the non-zero lengths.
Using integer arithmetic avoids rationals; a complete code sums to exactly
`2^maxCodeLength`. -/
def kraftSum (lens : List Nat) : Nat :=
  lens.foldl (fun acc len => if len == 0 then acc else acc + 2 ^ (maxCodeLength - len)) 0

/-- Every length is representable. -/
def lengthsInRange (lens : List Nat) : Prop :=
  ∀ len ∈ lens, len ≤ maxCodeLength

/-- A complete canonical prefix code: lengths in range and Kraft sum exactly saturated.
Over-subscription (`>`) is the CVE-2023-4863 bug class; under-subscription leaves
undefined bit patterns. Both are refused. -/
def validLengths (lens : List Nat) : Prop :=
  lengthsInRange lens ∧ kraftSum lens = 2 ^ maxCodeLength

/-- The format also permits a degenerate single-symbol code, which has no length
list at all; `Decoder/HuffmanTable.lean` handles it as a separate constructor. -/
def validSingleton : Prop := True

end LeanWebP.Spec
