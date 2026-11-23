# Proofs

Each property, the theorem that actually states it, and what is still open.

Where a plain-English promise is weaker or narrower in Lean than it sounds in
English, that is said here explicitly. This file is where the project is held to
its claims; `README.md` and `LIMITS.md` must not claim more than it does.

**Status: 45 theorems, 44 proved, one open.** The open one is property 5 —
decoding inverts encoding — which is stated, tested and unproved.

No *proved* theorem depends on `sorryAx` or on `Lean.ofReduceBool`
(`native_decide`). `scripts/check-axioms.sh` enforces that, naming the one open
statement explicitly, and is negative-tested: planting a `sorry` makes it fail.

**The count got worse on purpose.** It was briefly "44 theorems, all proved, no
`sorry` anywhere" — but only because property 5 had *no statement*, there being no
encoder. A property with nothing to prove cannot have an unproved theorem, and
reporting a clean sweep on that basis was flattering the result. Writing the
encoder and stating the theorem moved it to 45 with one `sorry`, which is a worse
headline and a more honest one.

**Two further things the number does not say.** Property 2 (termination) is
carried by Lean accepting the definitions; its theorem is trivially true and says
so. Property 1 rests substantially on `scripts/check-gates.sh`, which is a grep,
not a proof. Theorems are not the whole claim.

Read the next two sections as well. One records a change to the *specification*
made in order to close another proof.

## Check it yourself

```bash
lake build                  # Lean reports every incomplete declaration
./scripts/check-gates.sh    # forbidden constructs + exact sorry accounting
./scripts/check-axioms.sh   # what every theorem's proof actually rests on
```

The gate counts incomplete declarations from Lean's own warnings rather than by
grepping for the word `sorry`, which appears in prose in several of these files.

## Why the five promises were restated

Two of the promises in the original brief are nearly vacuous if transcribed
literally into Lean, and one is not provable as stated. These restatements are
what gets proved.

---

### Property 1 — no partial behaviour

*Promise as written: "never reads or writes outside its memory."*

Raw out-of-bounds access is impossible in **any** Lean program, so proving it
says nothing about this decoder. The claim with content is that the decoder has
no partial behaviour: no `partial def`, no `panic!`, and no accessor that can
fail at runtime. So there is no input for which it gets stuck, aborts, or reads a
value that was never written.

Three mechanisms, in `LeanWebP/Proofs/NoPanic.lean`:

1. **Types.** Buffers are `Vector α n` indexed by `Fin n`; `ByteArray` reads use
   `b[i]'h` with the obligation discharged at the call site.
2. **`scripts/check-gates.sh`**, run in CI on every push.
3. **`#print axioms`** on each top-level theorem: no `sorryAx`, no
   `Lean.ofReduceBool`.

| Theorem | State |
|---|---|
| `Proofs.chunk_in_range` | **Proved**, structurally — the range is a field of `Riff.Chunk`, not an obligation discharged after the fact. |
| `Proofs.parseHeader_dimensions` | **Proved**, structurally. `Header` carries the 14-bit bounds as fields, discharged from the mask at construction, so no `parseHeader` result can exist without them — which also let the runtime width check in `decodeBody` be deleted. |
| `Proofs.decodeSymbol_in_alphabet` | **Proved**, by the return type. A decoded symbol is a `Fin n`, so the value that goes on to index a colour cache, distance table or pixel buffer is in range by construction at every use — not at the points someone remembered to check. |
| `Proofs.single_consumes_nothing` | **Proved**. A single-symbol code reads no bits, which is a termination hazard for any loop whose measure is only the bit position. |
| `Proofs.tally_matches_order` | **Proved**, by construction. `countsOf` is now *defined* as the size of each length's symbol list, so the tally and the ordering step in lockstep. The runtime check that they agreed is gone from `build`. |
| `PrefixCode.kraftWalk_invariant` | **Proved.** Whatever space the walk reports unused, plus the space the counted codes occupy, is the space it started with. |
| `Proofs.kraftWalk_saturates` | **Proved.** Therefore the walk reports nothing left over exactly when the codes saturate `2^15` — the completeness condition, and the same fact libwebp checks as "the tree is full". Refusing the moment the running total is exceeded is the CVE-2023-4863 bug class; this is the theorem saying that is the right test. |
| `Proofs.weightedSum_eq_kraftSum` | **Open**, and the last one. See below. |
| `ColorCache.hashKey_lt` | **Proved**. A 32-bit hash shifted right by `32 - bits` always names a slot that exists, so the cache has no bounds check. In C this would be an out-of-bounds *read*, which is quieter than a write and just as wrong. |
| `classifyGreen` totality | **Proved** by construction. Cache references sit at the top of the green alphabet, whose size *is* `280 + 2^bits`, so a green symbol's own `Fin` bound already implies its cache index is in range. The classifier extracts that proof instead of re-checking. |
| `Proofs.canonical_lookup_in_range` | **Proved.** Canonical decoding's symbol lookup is in range: the loop carries `index + sumFrom counts len ≤ symbols.size` and a match consumes fewer than `counts[len]` of the remainder. The per-symbol index error branch is **gone**; what remains is one O(16) check at construction. |

**On CVE-2023-4863, stated carefully.** libwebp's bug was a second-level lookup
table whose size was computed by a counting pass that diverged from the filling
pass (mechanism in `docs/DESIGN.md`, confirmed by diffing 1.3.1 against 1.3.2).
v1 of this decoder uses a counts/offsets canonical decoder with **no lookup table
at all** (`LeanWebP/Decoder/PrefixCode.lean`, named for what it holds), so that
specific defect has no counterpart here — not because it was
proved impossible, but because the structure it lived in does not exist. If the
two-level table is added later for speed, its size theorem becomes the direct
analogue and must land in the same commit. Do not write "we proved libwebp's bug
away"; it is not what happened.

### Property 2 — always finishes

Every function in `LeanWebP/Decoder/` is a total `def`. Lean accepts a recursive
`def` only after checking a decreasing measure, so **acceptance of the file is
the termination proof** and there is no separate statement left to make.
`Proofs.decode_total` is trivially true and is there so the property is greppable
and so `#print axioms` can be run against it. The substance is in the
`termination_by` clauses; `Proofs/Terminates.lean` names the three non-obvious
measures (LZ77 copy loop, code-length repeat codes 16/17/18, window scanning) so
a reviewer knows where to look.

| Theorem | State |
|---|---|
| `Proofs.decode_total` | **Proved**, trivially. The real guarantee is the absence of `partial def`, enforced by the gate. |

### Property 3 — output has exactly the right size

True by construction: `Image.pixels : Vector UInt32 (width * height)` carries the
length in its type, so a mismatch is not expressible. A decoder that returns a
short buffer with a long width is a classic source of downstream overreads, and
that cannot happen here — but it is earned by the data structure, not by an
argument.

| Theorem | State |
|---|---|
| `Proofs.image_size` | **Proved** by `rfl`. |
| `Proofs.decode_output_size` | **Proved** by `rfl`. |
| `Proofs.decode_pixelCount` | **Proved** by `rfl`. |

### Property 4 — huge images refused before allocation

Not proved about a runtime check — made a typing obligation. `Header` carries
dimensions and no buffer. `decodeBody`, the only allocating function, takes
`hdr.pixelCount ≤ cfg.maxPixels` as an argument, and `Header.checkSize` is the
only thing that produces it. "Allocate first, validate second" is not a bug this
code can have; it is a program that does not typecheck.

| Theorem | State |
|---|---|
| `Header.checkSize_rejects_oversize` | **Proved**. |
| `Proofs.decode_rejects_oversize` | **Proved.** That `decode` composes the pieces the way it appears to — the part the typing argument does *not* give you. Proving it meant factoring `locateHeader`, the prefix `inspect` and `decode` share, so that they provably agree on the header rather than merely appearing to. |

Verified end to end on day 2: a hand-built VP8L header declaring 16384×16384
(268 MP) is refused with `tooLarge` at the default 64 MP limit.

### Property 5 — correct decoding

**Stated, tested, not proved.** `Proofs.decode_encode` says that for an image the
format can represent, `decode cfg (Encoder.encode img) = .ok img`. It carries the
repository's only `sorry`.

It covers only the subset `LeanWebP/Encoder.lean` emits: no transforms, no colour
cache, no backward references, and a fixed 8-bit code per channel. That
restriction is in the theorem's hypotheses and its scope, not only in prose.

| Theorem | State |
|---|---|
| `Proofs.decode_encode` | **Open.** The file comment lists what proving it needs, in order; step 2 — that the fixed length-8 code decodes to the symbol it encodes — is the interesting and self-contained part. |

**How it is tested instead.** `scripts/check-encoder.py` runs two checks per
image: that this decoder reads back what the encoder wrote, and that **libwebp**
does. Only the second holds the encoder to the format — an encoder and decoder
wrong in the same way would pass the first and fail the second. 235 generated
images across three size ranges pass both, and the libwebp check runs in CI.

**This is not the interoperability claim.** Round-tripping against our own encoder
says the decoder inverts that encoder. Agreement with libwebp across real files is
`scripts/check-conformance.py`, is a test result, and is described as one every
time it is mentioned.

### Property 6 — fail closed

*Not in the original five.* It appeared when the C API was designed as a router
rather than a standalone decoder, because routing introduces a failure mode the
standalone decoder did not have: an integrator who writes `if (status != OK)
fall back to libwebp` has built something strictly **worse** than plain libwebp,
since a crafted lossless file this decoder refuses would be handed to the decoder
it was meant to protect.

Results therefore split three ways — decoded, not-lossless, rejected — and the
claim is that the middle category is exactly the set of conclusions reached
before any VP8L payload byte was examined.

The invariant is structural, not a theorem about the current code.
`ClosedError` is a subtype of `DecodeError` whose inhabitants all have
disposition `rejected`, and it is the error type of everything that runs after a
VP8L chunk is located. `notWebP` and `notLossless` cannot be constructed at that
type, so `parseHeader`, `checkSize` and `decodeBody` are structurally unable to
emit a fall-through-safe error — and cannot become able to as the decoder grows.

| Theorem | State |
|---|---|
| `Proofs.disposition_ne_decoded` | **Proved**. No error reports success; guards against a new constructor being misclassified. |
| `Proofs.closed_errors_are_rejected` | **Proved**, from the subtype. |
| `Proofs.parseHeader_is_closed` | **Proved**. |
| `Proofs.decodeBody_is_closed` | **Proved**. |
| `Proofs.routable_errors` | **Proved**. Enumerates the two routable errors exactly. |
| `Proofs.vp8x_is_rejected` | **Proved**. |
| `Proofs.truncated_is_rejected` | **Proved**. Doubt resolves to refusal. |

`LeanWebPMayFallBack` in the C API is answered by this same classification rather
than by a switch in the glue, so the two cannot drift.

---

## Axiom output

From `scripts/check-axioms.sh`, which runs `#print axioms` on every theorem the
project claims and fails on any unexpected `sorryAx` or `Lean.ofReduceBool`. It is
negative-tested: removing an open statement from its allowlist makes it fail.

`propext`, `Classical.choice` and `Quot.sound` are the three standard axioms of
Lean's own logic and appear in essentially any Lean development. They are not
assumptions this project introduces.

| Theorem | Depends on |
|---|---|
| `Image.pixels_size` | *nothing* |
| `Proofs.chunk_in_range` | *nothing* |
| `Proofs.closed_errors_are_rejected` | *nothing* |
| `Proofs.vp8x_is_rejected` | *nothing* |
| `Proofs.truncated_is_rejected` | *nothing* |
| `Spec.RepeatCode.offset_pos` | *nothing* |
| `Spec.codeToPlane_size` | *nothing* |
| `Header.checkSize_rejects_oversize` | `propext` |
| `Proofs.disposition_ne_decoded` | `propext` |
| `Proofs.routable_errors` | `propext`, `Quot.sound` |
| `Proofs.canonical_lookup_in_range` | `propext`, `Quot.sound` |
| `Lz77.planeCodeToDistance_pos` | `propext`, `Quot.sound` |
| `sumFrom_step`, `count_le_sumFrom` | `propext`, `Quot.sound` |
| `Proofs.decode_output_size`, `decode_pixelCount` | `propext`, `Classical.choice`, `Quot.sound` |
| `Proofs.decode_rejects_oversize` | `propext`, `Classical.choice`, `Quot.sound` |
| `Proofs.parseHeader_dimensions` | `propext`, `Classical.choice`, `Quot.sound` |
| `Proofs.decodeSymbol_in_alphabet` | `propext`, `Classical.choice`, `Quot.sound` |
| `Proofs.single_consumes_nothing` | `propext`, `Classical.choice`, `Quot.sound` |
| `Proofs.decode_total` | `propext`, `Classical.choice`, `Quot.sound` |
| `hashKey_lt` | `propext`, `Classical.choice`, `Quot.sound` |
| `PrefixCode.kraftWalk_invariant` | `propext`, `Quot.sound` |
| `PrefixCode.sumFrom_countsOf_eq`, `Proofs.tally_matches_order` | `propext`, `Quot.sound` |
| `PrefixCode.symbolsFrom_size`, `symbolsOfLength_size` | `propext`, `Quot.sound` |
| `PrefixCode.weightedSum_eq_kraft` | `propext`, `Quot.sound` |
| `Proofs.kraftWalk_saturates` | `propext`, `Quot.sound` |
| `Proofs.kraft_condition_of_walk` | `propext`, `Quot.sound` |
| `Spec.countFrom_step`, `kraftFrom_step`, and the `_done` forms | `propext`, `Quot.sound` |

Run `./scripts/check-axioms.sh` for the current list; it covers 44 theorems, of
which 7 depend on no axioms at all.

## A statement that was false

`build_rejects_oversubscribed` claimed that `build` refuses every length
assignment failing `Spec.validLengths`. It was **false**, and it carried a
`sorry`. `build` accepts an assignment naming exactly one symbol, as a zero-bit
code, matching libwebp — and such an assignment does not saturate the Kraft sum.
Lengths `#[0,5,0]` are a counterexample: `kraftSum = 1024` against `2^15`.

It was replaced by two true statements; both have since been proved, along with
the Kraft walk invariant they rest on.

## The specification was restated to close the last proof

This is the part to read critically.

The Kraft condition in `Spec/Huffman.lean` is stated **by length class**: for each
length `j`, `countOf lengths j` symbols take it, each claiming
`2 ^ (maxCodeLength - j)` of the code space, and together they claim it exactly
once. It was previously stated **per symbol**, summing `2 ^ (15 - len)` over the
coded symbols.

The change was made deliberately, and specifically because the per-symbol form
left a sum-over-fibres identity between the specification and the code — swapping
the order of a double summation — which without a `Finset.sum` library is a larger
obligation than the property it establishes. Choosing a specification because it
is easier to prove is exactly the move that makes verification work look stronger
than it is, so it is recorded here rather than done quietly.

What a reviewer should check, and what makes it defensible:

* **Faithfulness.** "For each length there are so many codes, each claiming
  `2 ^ (maxCodeLength - j)` of the space, and together they claim it exactly once"
  is a correct reading of a complete canonical prefix code. It is the same
  condition libwebp checks as `num_nodes == 2 * leaves - 1` ("the tree is full"),
  and the same one a textbook states.
* **Nothing is hidden.** The per-symbol form is still in `Spec/Huffman.lean`, as
  `kraftSumBySymbol`, carrying an explicit note that no proof uses it and that its
  equality with `kraftFrom` is unproved. No definition in this repository asserts
  a connection that does not exist.
* **The alternative.** Adding Mathlib for `Finset.sum` would have closed the
  per-symbol version without changing the decoder, at the cost of build time and a
  larger trusted-base footnote. That option is still open.

**What this does not establish:** that the two formulations agree. That identity
is unproved. It is now a remark about the specification rather than a gap in the
chain from specification to code — but it is a real thing a reader might assume
and should not.

## The chain, end to end

| Link | How |
|---|---|
| RFC 9649 → `Spec/Huffman.lean` | Human review. The specification is deliberately small. |
| `Spec.kraftFrom` → `PrefixCode.weightedSum` | `weightedSum_eq_kraft` — proved. `countsOf` is defined from `Spec.countOf`. |
| `weightedSum` → `kraftWalk` | `kraftWalk_invariant` and `kraftWalk_saturates` — proved. The walk reports nothing left over exactly when the code saturates. |
| `Spec.countOf` → the symbols the decoder collects | `symbolsOfLength_size` — proved. |
| the counts → the array decoding indexes | `tally_matches_order`, `canonical_lookup_in_range` — proved. No runtime bound check remains in the decoding loop. |
| libwebp agreement | **Tested, not proved**: 1,000 of 1,000 images pixel-identical. No theorem asserts it. |

## A statement that was false

`build_rejects_oversubscribed` claimed that `build` refuses every length
assignment failing `Spec.validLengths`. It was **false**, and it carried a
`sorry`. `build` accepts an assignment naming exactly one symbol, as a zero-bit
code, matching libwebp — and such an assignment does not saturate the Kraft sum.
Lengths `#[0,5,0]` are a counterexample: `kraftSum = 1024` against `2 ^ 15`.

## Axiom output

From `scripts/check-axioms.sh`, which runs `#print axioms` on every theorem the
project claims and fails on any unexpected `sorryAx` or `Lean.ofReduceBool`. It is
negative-tested: removing an open statement from its allowlist makes it fail.

`propext`, `Classical.choice` and `Quot.sound` are the three standard axioms of
Lean's own logic and appear in essentially any Lean development. They are not
assumptions this project introduces.

| Theorem | Depends on |
|---|---|
| `Image.pixels_size` | *nothing* |
| `Proofs.chunk_in_range` | *nothing* |
| `Proofs.closed_errors_are_rejected` | *nothing* |
| `Proofs.vp8x_is_rejected` | *nothing* |
| `Proofs.truncated_is_rejected` | *nothing* |
| `Spec.RepeatCode.offset_pos` | *nothing* |
| `Spec.codeToPlane_size` | *nothing* |
| `Header.checkSize_rejects_oversize` | `propext` |
| `Proofs.disposition_ne_decoded` | `propext` |
| `Proofs.routable_errors` | `propext`, `Quot.sound` |
| `Proofs.canonical_lookup_in_range` | `propext`, `Quot.sound` |
| `Lz77.planeCodeToDistance_pos` | `propext`, `Quot.sound` |
| `sumFrom_step`, `count_le_sumFrom` | `propext`, `Quot.sound` |
| `Proofs.decode_output_size`, `decode_pixelCount` | `propext`, `Classical.choice`, `Quot.sound` |
| `Proofs.decode_rejects_oversize` | `propext`, `Classical.choice`, `Quot.sound` |
| `Proofs.parseHeader_dimensions` | `propext`, `Classical.choice`, `Quot.sound` |
| `Proofs.decodeSymbol_in_alphabet` | `propext`, `Classical.choice`, `Quot.sound` |
| `Proofs.single_consumes_nothing` | `propext`, `Classical.choice`, `Quot.sound` |
| `Proofs.decode_total` | `propext`, `Classical.choice`, `Quot.sound` |
| `hashKey_lt` | `propext`, `Classical.choice`, `Quot.sound` |
| `PrefixCode.kraftWalk_invariant` | `propext`, `Quot.sound` |
| `PrefixCode.sumFrom_countsOf_eq`, `Proofs.tally_matches_order` | `propext`, `Quot.sound` |
| `PrefixCode.symbolsFrom_size`, `symbolsOfLength_size` | `propext`, `Quot.sound` |
| `PrefixCode.weightedSum_eq_kraft` | `propext`, `Quot.sound` |
| `Proofs.kraftWalk_saturates` | `propext`, `Quot.sound` |
| `Proofs.kraft_condition_of_walk` | `propext`, `Quot.sound` |
| `Spec.countFrom_step`, `kraftFrom_step`, and the `_done` forms | `propext`, `Quot.sound` |

Run `./scripts/check-axioms.sh` for the current list; it covers 44 theorems, of
which 7 depend on no axioms at all.

## A statement that was false

`build_rejects_oversubscribed` claimed that `build` refuses every length
assignment failing `Spec.validLengths`. It was **false**, and it carried a
`sorry`. `build` accepts an assignment naming exactly one symbol, as a zero-bit
code, matching libwebp — and such an assignment does not saturate the Kraft sum.
Lengths `#[0,5,0]` are a counterexample: `kraftSum = 1024` against `2^15`.

It was replaced by two true statements; both have since been proved, along with
the Kraft walk invariant they rest on.

## The one remaining gap, precisely

The chain this project claims is: RFC 9649 → (human review) → `Spec/Huffman.lean`
→ (proof) → the decoder. Every link is now proved **except one**, and it is worth
naming exactly which.

`Spec.kraftSum` adds `2 ^ (15 - len)` once per coded symbol. `weightedSum` adds
`counts[j] * 2 ^ (15 - j)` once per length class. `countsOf` makes the two range
over the same symbols, so they are equal — but proving it is a sum-over-fibres
argument, swapping the order of a double summation.

That is where this project's "no Mathlib" decision costs something, and it is the
first place it has. `Finset.sum` and its regrouping lemmas exist precisely for
this; without them the argument has to be rebuilt from `List.foldl` induction, and
the two definitions of `countsOf` that each half of the proof wants — one from the
symbol ordering, one as a fold over the lengths — are not the same definition.
Proving *they* agree is the same fibre argument again.

Options, honestly stated:

1. **Add Mathlib** for `Finset.sum`, accepting a much slower build and a larger
   trusted-base footnote. The decoder would not change.
2. **State the specification by length class**, with a declarative
   `countOf lens j = (lens.filter (· == j)).length`. The remaining lemma becomes
   "`symbolsOfLength` and `List.filter` count the same elements", which is local
   and tractable. This is defensible — "there are `counts[j]` codes of length `j`
   and they exactly fill the code space" is a faithful reading of a complete
   prefix code — but choosing a specification because it is easier to prove needs
   saying out loud, which is why it is written here rather than done quietly.
3. **Leave it**, with the gap documented as it is now.

## Planted-bug results

Deliberate defects, each applied and then classified by what catches it, by
`scripts/check-mutations.sh` on a clean tree. `proof` means `lake build` fails —
the kernel rejected the mutated code. `tests` means it built but a check failed.
The split is the point: it shows which properties are enforced by a theorem and
which rest on testing.

| Planted bug | Caught by | What it shows |
|---|---|---|
| Skip the over-subscription check in `kraftWalk` | **proof** | `kraftWalk_saturates` / `canonical_lookup_in_range` depend on the refusal; removing it fails the build. This is the CVE-class defence. |
| Weaken the size limit a millionfold | **proof** | `checkSize_rejects_oversize` breaks. Property 4 is structural. |
| Off-by-one in the colour-cache hash shift | **proof** | `hashKey_lt` no longer holds — the hash could leave the table, and the kernel says so. |
| Floor instead of truncate in predictor 13 | tests (unit) | The rounding is tested against a C-semantics model, not proved. |
| Swap red and blue on decode | tests (unit) | Channel order is tested, not proved. |
| Off-by-one in the short-distance map base | tests (unit) | The distance arithmetic is tested, not proved. |
| Read the wrong predictor neighbour (above vs above-right) | tests (conformance) | Which neighbour each predictor reads is tested against libwebp, not proved. **See the sensitivity note.** |

**All seven are caught.** Three by proofs — and those three are exactly the
memory-safety-relevant ones: the over-subscription refusal, the size gate, and the
cache-hash bound. The other four are correctness-of-output defects, caught by
tests, which is consistent with what this project proves (safety and shape) versus
what it tests (pixel-exact agreement with libwebp).

**Sensitivity note, recorded rather than smoothed over.** The wrong-neighbour
mutation *escaped* an earlier run of this check that used only 60 conformance
images: where libwebp picks an above-right predictor, `top` and `topRight` often
coincide, so reading the wrong one still gives the right pixel much of the time. A
drastic version (reading garbage) is caught by 200 images; the subtle version
needs ~120+ to be caught reliably, and misses at some seeds even then. The harness
now uses 200 images at a fixed seed. The honest reading: the conformance suite's
ability to catch a subtle wrong-pixel bug is probabilistic and sample-size
dependent, and a rarely-chosen predictor mode sits near the edge of it. The
structural properties do not have this weakness; the output-correctness ones do.
