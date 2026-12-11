# Security

**Proved** (`PrefixCodes.lean`): what the decoder guarantees about the decoding tables
("prefix codes") that an untrusted file describes, the area of the 2023 libwebp attack
(CVE-2023-4863):

- `kraft_condition_of_walk`: a table that passes the decoder's completeness check fills the
  code space exactly (the Kraft condition of the format specification).
- `decodeSymbol_in_alphabet`: a symbol read with a table is always one of its symbols.
- `canonical_lookup_in_range`: the lookup in a table's symbol list stays inside the list, given
  the lookup loop's invariant (which the decoder carries in its types).

**Proved** (`Routing.lean`): which refusals may be handed to another decoder.

- `routable_only_for_lossy`: decoding gives a "may be passed to another decoder" error (exit 3)
  only for a RIFF/WEBP container whose first chunk is lossy `VP8 `. Bytes that are not a RIFF/WEBP
  container at all fail closed, because libwebp also accepts a raw VP8L stream with no container.

**Not proved (open obligations):**

- *Untrusted input can't make the decoder read or write outside its memory*, stated as one theorem
  about `decode`. In Lean this is not expressible as a meaningful statement about a pure function;
  it rests on the types (length-indexed buffers, `Fin` indices) and on `scripts/check.sh`, which
  rejects `partial`, `panic!`, `unsafe`, `@[extern]`, `implemented_by` and crashing accessors in
  the decoder. That is a checked build gate, not a proof. See `PROOF/LeanWebPProofs/NoPanic.lean`.
- *The decoder opens no network connection and accepts none.* The library is a pure function
  from bytes to an image, and the `webp-verify` command only reads the file named on its command
  line, but no theorem states this.
- *Every over-subscribed table is refused by the decoder that ships.* `kraft_condition_of_walk`
  is about the completeness check on the reference tally; that the shipped builder
  (`Fast.FusedBuilder.finish`) refuses every table that check rejects is tested on the attack
  files, not stated by a theorem.
- *The Kraft condition by length class equals the per-symbol Kraft sum.* `Spec.kraftSumBySymbol`
  is kept for comparison; the equivalence is unproved (see `docs/PROOFS.md`).
