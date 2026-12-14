/-
WHAT a valid canonical prefix code is.

Part of the human-reviewed specification. This is the property libwebp's
`BuildHuffmanTable` failed to enforce for second-level tables (CVE-2023-4863):
a code assignment must be *exactly* subscribed, never over-subscribed.

**On the form of the Kraft condition.** It is stated here by length class -- for
each length `j`, how many symbols take it, each claiming `2 ^ (maxCodeLength - j)`
of the code space -- rather than by summing over symbols individually. The
per-symbol form is written out at the bottom of this file, and the two are proved
equal for lengths of at most 15 (`LeanWebPSpec.kraft_forms_agree`), so a reviewer
can check either against RFC 9649. The length-class form is the one the decoder's
check is proved against; it is the same condition libwebp checks as "the tree is
full".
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

/-! ### The per-symbol formulation, for comparison

The same condition written as a sum over symbols rather than over length classes,
the form most readers will recognise from the literature. Equal to
`kraftFrom lengths 1` for an assignment whose lengths are at most 15: proved as
`LeanWebPSpec.kraft_forms_agree`, which also shows that every multi-symbol table
the decoder reads satisfies this form. -/
def kraftSumBySymbol (lens : List Nat) : Nat :=
  lens.foldl (fun acc len => if len == 0 then acc else acc + 2 ^ (maxCodeLength - len)) 0

end LeanWebP.Spec
