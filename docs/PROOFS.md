# What is proved

The guarantees are the 20 PRIMARY specs listed in `specs.csv`, each a `def … : Prop` in
`SRC/LEAN/SPEC/LeanWebPSpec/` with one theorem in `SRC/LEAN/PROOF/LeanWebPProofs/`. No theorem
depends on `sorry` or on `native_decide` (`SRC/LEAN/scripts/check.sh` checks both). Behind them
are the many `*_eq_ref` lemmas next to the fast decoder in `CODE/LeanWebP/Decoder/Fast/`.

Each row says whether the claim is a theorem or holds by construction. Only the first kind is a
proof about this decoder.

| Claim | How it holds | Theorems |
|---|---|---|
| **The fast decoder returns exactly what the frozen reference decoder returns** | Proved, for every input and setting. | `decode_eq_ref` |
| **Huge images are refused** with `tooLarge` | Proved, for the size check and for `decode` end to end. | `oversized_images_refused` |
| **Only lossy VP8 files are routed to another decoder** (exit 3) | Proved; every other refusal fails closed. | `routable_only_for_lossy` |
| **Bounds facts the decoder relies on** | Proved: header dimensions in 1..16,384 (as read, from `inspect`, and of every decoded image), located chunks inside the file, colour-cache slots exist, one-symbol tables read nothing. Several hold because the bound is a field of the structure. | `parseHeader_dimensions`, `chunk_in_range`, `hashKey_lt`, `single_consumes_nothing` |
| **Over-subscribed prefix codes are never used** (the CVE-2023-4863 bug class) | Proved: every multi-symbol table the shipped reader returns has lengths of at most 15 that satisfy the Kraft condition exactly, so an over-full one cannot be among them. The decoder's check reports a full code if and only if the code space is filled. | `kraft_condition_of_walk`, `kraftWalk_saturates` |
| **The Kraft condition the decoder checks is the textbook one** | Proved: the by-length sum the decoder checks equals the per-symbol sum (2^(15 − length) for every coded symbol) when lengths are at most 15, and every multi-symbol table the shipped reader returns fills the code space in the per-symbol form too. | `kraft_forms_agree` |
| **Never reads or writes out of bounds** | By construction, no theorem: buffers are length-indexed (`Vector α n`) and indexed with proofs, or read with checked accessors; `check.sh` bans `panic!`, `partial`, `unsafe` and crashing accessors in the decoder. `decodeSymbol_in_alphabet` and `canonical_lookup_in_range` are supporting facts, not a whole-decoder statement. | — |
| **Always terminates** | By construction, checked at build time, no theorem: Lean accepts a recursive definition only after checking a decreasing measure, and `scripts/termination.lean` (run by `check.sh`) fails if anything `decode` or `inspect` can run is `partial`, `unsafe` or `opaque`. The Lean runtime's primitives are trusted. | `scripts/termination.lean` |
| **Prefix codes are the format's canonical codes** | Proved: every complete table is accepted and built canonically, the symbol lists are the canonical ones (also in the shipped scan and the streamed builder), and reading a canonical codeword returns its symbol and consumes exactly its bits, for the reference reader and the shipped `Lookup8.decode`. | `complete_codes_accepted`, `symbol_lists_are_canonical`, `canonical_decoding` |
| **The header is read as the format defines it** | Proved: width, height, alpha hint and version are the VP8L header's bit fields; a decoded image has the header's dimensions and is within the pixel limit; an image within the limit passes the size check unchanged. | `parseHeader_fields`, `decode_matches_header`, `size_check_transparent_within_limit` |
| **No stack overflow on large or crafted input** | Checked at build time, no theorem: `scripts/stack.py` (run by `check.sh`) fails if any compiled project function is recursive, so stack depth does not depend on the input, and decodes every test file under a 256 KiB stack. The Lean library is trusted. | `scripts/stack.py` |
| **Output is exactly width × height** | By construction: the pixel buffer's length is in its type. | `image_buffer_size` |
| **Size check runs before the pixel buffer is allocated** | By construction, no theorem: the function that allocates takes the check's result as an argument. No statement about `decode`'s results can express the order. | — |

## Read these before quoting the above

- **Matching libwebp is tested, not proved.** `SRC/LEAN/scripts/check-conformance.py` shows
  1,000 of 1,000 images pixel-identical. That is a test result; no theorem claims it.
- **The Kraft condition is checked per length class.** `Spec/Huffman.lean` writes it
  as "so many codes of each length, filling the space exactly", and the decoder is
  proved against that form. The more familiar sum over symbols, in the same file, is
  proved equal to it for lengths of at most 15 (`kraft_forms_agree`), so a reviewer
  can check either form against the format.
- **The attack files don't reproduce libwebp's crash.** They over-subscribe at length
  1, which libwebp 1.3.1 also rejects. The real exploit needed a subtler file. What
  is shown is that *this* decoder refuses them, and `kraft_condition_of_walk` is why
  no over-subscribed table can be used. See `SRC/LEAN/Tests/attacks/README.md`.
- **The lookup tables are not libwebp's.** libwebp's bug was in its second-level
  Huffman lookup table, sized by a counting pass that disagreed with the filling pass.
  The fast decoder here uses a fixed 256-entry first-level table (`Decoder/Lookup8.lean`)
  whose size is in its type, and falls back to the counts/offsets canonical decoder
  beyond 8 bits. No theorem says libwebp's design is unsafe, or that this one is safe
  as a whole; the claim is that every access is index-checked and the result equals
  the reference decoder's (`decode_eq_ref`).
- **Round-trip (decode ∘ encode = id) is not claimed.** An earlier version had an
  encoder for it. The encoder was removed from this proof of concept and the property
  with it.

## Axioms

Apart from Lean's three standard axioms (`propext`, `Classical.choice`,
`Quot.sound`), which appear in almost any Lean development, the theorems depend on
nothing; several depend on no axioms at all. The full list is in `SRC/LEAN/scripts/axioms.lean`.
