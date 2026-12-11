# Security

**Proved** (`PrefixCodes.lean`): what the decoder guarantees about the decoding tables
("prefix codes") that an untrusted file describes, the area of the 2023 libwebp attack
(CVE-2023-4863):

- `kraft_condition_of_walk`: every multi-symbol table the decoder reads from a file
  (`Fast.CodeLengths.readPrefixCode`) or builds (`Fast.PrefixCode.build`) has code lengths of at
  most 15 that fill the code space exactly (the Kraft condition of the format specification), so
  an over-subscribed table is never used.
- `decodeSymbol_in_alphabet`: a symbol read with a table is always one the table gives a code,
  for the reference reader and for the shipped `Lookup8.decode`.
- `canonical_lookup_in_range`: the lookup in a table's symbol list stays inside the list, given
  the lookup loop's invariant (which the decoder carries in its types); and reading a symbol, by
  the reference reader or the shipped `Lookup8.decode`, fails only with `truncated` or with
  "no code matched within 15 bits".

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
- *Complete tables are accepted.* `kraft_condition_of_walk` says what the decoder accepts, not
  that it accepts every valid table; a builder that refused everything would still satisfy it.
- *The Kraft condition by length class equals the per-symbol Kraft sum.* `Spec.kraftSumBySymbol`
  is kept for comparison; the equivalence is unproved (see `docs/PROOFS.md`).
