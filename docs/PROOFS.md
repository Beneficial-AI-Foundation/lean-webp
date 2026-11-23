# Proofs

Each property, the theorem that actually states it, and the axioms it depends on.

Where a plain-English promise is weaker or narrower in Lean than it sounds in
English, that is said here explicitly. This file is the place where the project
is held to its claims; `README.md` and `LIMITS.md` must not claim more than it does.

> **Status:** statements are being drafted (sprint day 2). No property is proved
> yet. `#print axioms` output is added as each top-level theorem closes.

## Why the brief's five promises were restated

Two of the original five are nearly vacuous if transcribed literally into Lean,
and one is not provable as stated. The restatements below are what gets proved.

### 1. "Never reads or writes outside its memory"

Raw out-of-bounds access is impossible in Lean for any program, so proving it
says nothing about this decoder. The property with content is **absence of
partial behaviour**: the decoder core contains no `partial def`, no `panic!`, and
no failing accessor (`get!`, `set!`, and friends). Buffers are `Vector α n`
indexed by `Fin n`, or `ByteArray` read through `uget` with its proof obligation
discharged at the call site.

Enforced three ways: by the types, by `scripts/check-gates.sh` in CI, and by
`#print axioms` on each top-level theorem showing no `sorryAx` and no
`Lean.ofReduceBool` (which would indicate `native_decide`).

The CVE-specific theorem is the most important one in the project:

```lean
theorem buildTable_fits (lens : Vector Nat numSymbols) (h : Spec.validLengths lens.toList) :
    totalTableSize lens ≤ maxTableEntries
```

together with the structural fact that the table builder returns a vector whose
length is `totalTableSize lens`. libwebp's bug was computing this size for the
first-level table only; here the size is in the type, so the computation cannot
disagree with the allocation.

- Theorem: *pending*
- `#print axioms`: *pending*

### 2. "Always finishes"

As stated. Total `def` only, with `termination_by` on a measure of bits remaining
and pixels remaining. The non-obvious cases are the LZ77 copy loop and the
code-length repeat codes (16/17/18), where the decreasing measure is remaining
*output*, not input position.

- Theorem: *pending*
- `#print axioms`: *pending*

### 3. "Output has exactly the right size"

True by construction: `Image.pixels : Vector UInt32 (width * height)`. The theorem
is `rfl` (`LeanWebP.Image.pixels_size`). Stated for the record rather than earned.

- Theorem: `LeanWebP.Image.pixels_size` — proved, by `rfl`
- `#print axioms`: *pending (trivial)*

### 4. "Huge images refused before allocation"

Not proved about a runtime check — made a typing obligation. `Header` carries no
buffer, and the body decoder takes `(h : hdr.pixelCount ≤ cfg.maxPixels)` as an
argument, so no code path can allocate first and check second. See
`LeanWebP/Decoder/Limits.lean`.

- Theorem: `LeanWebP.Header.checkSize_rejects_oversize` — proved
- `#print axioms`: *pending*

### 5. "Correct decoding"

`∀ img, valid img → decode (encode img) = .ok img` is honest only over the subset
the reference encoder emits: no transforms, a single prefix-code group, no colour
cache. That restriction belongs in the theorem's hypothesis, not in prose.

Pixel-identical agreement with libwebp across the corpus is **tested, not proved**,
and must be described that way every time it is mentioned.

- Theorem: *pending*
- `#print axioms`: *pending*

## Planted-bug results

Deliberate defects introduced to check that the proofs and tests actually bite.
Table added on day 9. A bug caught only by tests and not by a proof is a finding
worth publishing, not something to hide.

| Planted bug | Caught by | Notes |
|---|---|---|
| *pending* | | |
