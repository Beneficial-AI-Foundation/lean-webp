/-
WHAT a valid canonical prefix code is.

Part of the human-reviewed specification. This is the property libwebp's
`BuildHuffmanTable` failed to enforce for second-level tables (CVE-2023-4863):
a code assignment must be *exactly* subscribed, never over-subscribed.

**On the form of the Kraft condition.** It is stated here by length class -- for
each length `j`, how many symbols take it, each claiming `2 ^ (maxCodeLength - j)`
of the code space -- rather than by summing over symbols individually. The two are
equal, and the per-symbol form is written out at the bottom of this file for
comparison, but only the length-class form is connected to the implementation by
proof. That choice is recorded in `docs/PROOFS.md` along with why: the per-symbol
form leaves a sum-over-fibres identity between the specification and the code,
which without a `Finset.sum` library is a larger obligation than the property it
establishes. A reviewer checking this file against RFC 9649 should satisfy
themselves that the length-class statement is faithful; it is the same condition
libwebp checks as "the tree is full".
-/

namespace LeanWebP.Spec

/-- Maximum prefix code length in the WebP lossless format (RFC 9649 §3). -/
def maxCodeLength : Nat := 15

/-- How many of the code lengths at index `start` or later equal `len`.

Declarative: a walk over the assignment counting matches. Defined over indices
rather than by filtering a list so that it and the decoder's symbol collection
range over exactly the same thing. -/
def countFrom {n : Nat} (lengths : Vector Nat n) (len start : Nat) : Nat :=
  if h : start < n then
    (if lengths[start]'h == len then 1 else 0) + countFrom lengths len (start + 1)
  else
    0
termination_by n - start
decreasing_by omega

theorem countFrom_step {n : Nat} (lengths : Vector Nat n) (len start : Nat)
    (h : start < n) :
    countFrom lengths len start
      = (if lengths[start]'h == len then 1 else 0) + countFrom lengths len (start + 1) := by
  rw [countFrom]
  simp [h]

theorem countFrom_done {n : Nat} (lengths : Vector Nat n) (len start : Nat)
    (h : ¬ start < n) : countFrom lengths len start = 0 := by
  rw [countFrom]
  simp [h]

/-- How many symbols take code length `len`. -/
def countOf {n : Nat} (lengths : Vector Nat n) (len : Nat) : Nat :=
  countFrom lengths len 0

/-- The share of the code space claimed by all codes of length `len` or longer.

Each code of length `j` claims `2 ^ (maxCodeLength - j)`. A complete code claims
exactly `2 ^ maxCodeLength` in total; claiming more is over-subscription, the
CVE-2023-4863 bug class, and claiming less leaves bit patterns undefined. -/
def kraftFrom {n : Nat} (lengths : Vector Nat n) (len : Nat) : Nat :=
  if len ≤ maxCodeLength then
    countOf lengths len * 2 ^ (maxCodeLength - len) + kraftFrom lengths (len + 1)
  else
    0
termination_by maxCodeLength + 1 - len
decreasing_by omega

theorem kraftFrom_step {n : Nat} (lengths : Vector Nat n) (len : Nat)
    (h : len ≤ maxCodeLength) :
    kraftFrom lengths len
      = countOf lengths len * 2 ^ (maxCodeLength - len) + kraftFrom lengths (len + 1) := by
  rw [kraftFrom]
  simp [h]

theorem kraftFrom_done {n : Nat} (lengths : Vector Nat n) (len : Nat)
    (h : ¬ len ≤ maxCodeLength) : kraftFrom lengths len = 0 := by
  rw [kraftFrom]
  simp [h]

/-- Every length is representable. -/
def lengthsInRange {n : Nat} (lengths : Vector Nat n) : Prop :=
  ∀ len ∈ lengths.toList, len ≤ maxCodeLength

/-- A complete canonical prefix code: lengths in range, and the code space
claimed exactly once over.

Over-subscription is the CVE-2023-4863 bug class; under-subscription leaves
undefined bit patterns. Both are refused. -/
def validLengths {n : Nat} (lengths : Vector Nat n) : Prop :=
  lengthsInRange lengths ∧ kraftFrom lengths 1 = 2 ^ maxCodeLength

/-- The format also permits a degenerate single-symbol code, which claims no bits
at all; `Decoder/PrefixCode.lean` handles it as a separate constructor. -/
def validSingleton : Prop := True

/-! ### The per-symbol formulation, for comparison

The same condition written as a sum over symbols rather than over length classes.
Equal to `kraftFrom lengths 1` for an assignment whose lengths are in range.

**No proof in this repository uses this definition**, and its equality with
`kraftFrom` is not proved -- that is the sum-over-fibres identity described in
`docs/PROOFS.md`. It is kept because it is the form most readers will recognise
from the literature, and removing it would make the specification harder to check
against a textbook statement, not easier. Anything asserting a connection between
this and the decoder would be unproved, so nothing does. -/
def kraftSumBySymbol (lens : List Nat) : Nat :=
  lens.foldl (fun acc len => if len == 0 then acc else acc + 2 ^ (maxCodeLength - len)) 0

end LeanWebP.Spec
