# What is proved

40 theorems, all proved. No theorem depends on `sorry` or on `native_decide`
(`SRC/LEAN/scripts/check.sh` checks both). The ones that matter:

| Claim | How it holds | Theorems |
|---|---|---|
| **Never reads or writes out of bounds** | Buffers are length-indexed (`Vector α n`); an out-of-range access does not typecheck. `check.sh` also bans `panic!`, `partial def` and crashing accessors in the decoder. | `chunk_in_range`, `parseHeader_dimensions`, `decodeSymbol_in_alphabet`, `canonical_lookup_in_range`, `hashKey_lt` |
| **Refuses over-subscribed prefix codes** (the CVE-2023-4863 bug class) | The Kraft walk refuses the moment a code claims more space than exists, and is proved equal to the specification's completeness condition. | `kraftWalk_saturates`, `kraft_condition_of_walk`, `tally_matches_order` |
| **Always terminates** | Every function is total. Lean only accepts a recursive definition once it has checked a decreasing measure. | `decode_total` (this one is trivial; the real guarantee is that the definitions are accepted at all) |
| **Output is exactly width × height** | The pixel buffer's length is in its type. | `image_size`, `decode_output_size` (both by `rfl`) |
| **Huge images refused before allocation** | The function that allocates takes the size bound as an argument, so it cannot be called before the check. | `checkSize_rejects_oversize`, `decode_rejects_oversize` |

## Read these before quoting the above

- **Matching libwebp is tested, not proved.** `SRC/LEAN/scripts/check-conformance.py` shows
  1,000 of 1,000 images pixel-identical. That is a test result; no theorem claims it.
- **The specification was restated to finish one proof.** The Kraft condition in
  `Spec/Huffman.lean` is written per length class ("so many codes of each length,
  filling the space exactly"), not as the more familiar sum over symbols. The two are
  equivalent, but that equivalence is not proved here. A reviewer should check that
  the length-class statement faithfully describes a complete prefix code. The
  per-symbol form is kept in the same file for comparison, and nothing depends on it.
- **The attack files don't reproduce libwebp's crash.** They over-subscribe at length
  1, which libwebp 1.3.1 also rejects. The real exploit needed a subtler file. What
  is shown is that *this* decoder refuses the bug class, and the proofs above are why
  no file can get past that refusal. See `tests/attacks/README.md`.
- **There is no lookup table here.** libwebp's bug was in its second-level Huffman
  lookup table. This decoder uses a counts/offsets canonical decoder, so that table
  doesn't exist. The claim is that the structure the bug lived in is absent, not that
  libwebp's design was proved unsafe.
- **Round-trip (decode ∘ encode = id) is not claimed.** An earlier version had an
  encoder for it. The encoder was removed from this proof of concept and the property
  with it.

## Axioms

Apart from Lean's three standard axioms (`propext`, `Classical.choice`,
`Quot.sound`), which appear in almost any Lean development, the theorems depend on
nothing. Seven depend on no axioms at all. The full list is in `scripts/axioms.lean`.
