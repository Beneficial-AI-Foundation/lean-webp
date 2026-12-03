# Conventions for changes to this repository

- Layout: SRC/LEAN is the Lake project with CODE (implementation), SPEC (statements) and PROOF
  (proofs). CODE imports neither SPEC nor PROOF; SPEC imports CODE only.
- Every guarantee is `def <name> : Prop` in SPEC with a `/--PRIMARY SPEC` or `/--SECONDARY SPEC`
  English description, and exactly one `theorem <name> : LeanWebPSpec.<name>` in PROOF.
- PRIMARY = a root of the spec dependency graph (no other spec's proof uses it; isolated specs too):
  SRC/LEAN/SPEC/LeanWebPSpec/SPECS_FOR_HUMANS/<Security|Privacy|Stability|Correctness>/<Group>.lean.
  SECONDARY = used by another spec's proof: SRC/LEAN/SPEC/LeanWebPSpec/SECONDARY_SPECS/<Group>.lean.
  Regenerate the graph (SRC/TOOLS/SpecGraph.lean) after changing proofs, and reclassify.
- Each category folder has a README saying what is proved and what is not (open obligations).
- specs.csv at the repository root lists every PRIMARY spec (Folder, Topic, plain-language
  description, Lean name), ordered Security, Privacy, Stability, Correctness. The docstrings and
  specs.csv say the same thing. Regenerate it whenever specs change.
- Never weaken a statement to make it provable; never describe a guarantee as proved without a
  checked proof; no sorry/admit; only the axioms propext, Classical.choice, Quot.sound.
- veriapps-build.toml builds offline from pinned [[source]] files only; no URLs, no downloads.

Project-specific:

- The many `*_eq_ref` lemmas next to the fast decoder in `CODE/LeanWebP/Decoder/Fast/` relate it
  to the frozen reference decoder (`CODE/LeanWebP/Reference.lean`, locked by
  `SRC/LEAN/scripts/reference.sha256`). They stay next to the code they describe; the user-facing
  guarantee built from them is `LeanWebPSpec.decode_eq_ref`.
- `SRC/LEAN/scripts/check.sh` (source policy, frozen-file hashes, axiom audit of
  `scripts/axioms.lean`, unit and regression tests) must pass; add new theorems to
  `scripts/axioms.lean`.
