# Correctness

**Proved:**

- `ReferenceDecoder.lean`: the optimised decoder returns exactly what the reference decoder frozen
  at commit 8c58edf returns, for every input and every setting (`decode_eq_ref`).
- `CodeTables.lean`: building a decoding table, in the reference builder and in the shipped
  `Fast.FusedBuilder` scan and finisher, agrees with the specification's counting
  (`symbols_match_count`, `tally_matches_order`), and a one-symbol table reads no input,
  while every table the decoder builds or reads from a file that reads input has at least two
  symbols (`single_consumes_nothing`). Every table whose lengths are at most 15 and fill the code
  space exactly is accepted and built as the canonical code (`complete_codes_accepted`); the
  per-length symbol lists, in the reference, the shipped scan and the streamed builder that collects
  them while the code lengths are read (`Fast.StreamBuckets.run`), hold exactly the symbols of that
  length in increasing order, and the full list is sorted by length, then symbol
  (`symbol_lists_are_canonical`); and reading a canonical codeword with a built table, by the
  reference reader or the shipped `Lookup8.decode`, returns its symbol and consumes exactly its
  bits (`canonical_decoding`).
- `Header.lean`: the width, height, alpha hint and version are the VP8L header's bit fields, after
  a 0x2F signature byte (`parseHeader_fields`); a decoded image has the width and height `inspect`
  reports and is within the pixel limit (`decode_matches_header`); and an image within the limit
  passes the size check, which then changes nothing (`size_check_transparent_within_limit`).

**Not proved (open obligations):**

- *Decoding follows the WebP lossless format (RFC 9649).* The header fields and the prefix-code
  decoding are now stated against the format (above), but transforms, backward references and the
  colour cache have no formal specification; the reference decoder is the executable reference.
- *The output is pixel-identical to libwebp.* Tested (1,000 of 1,000 generated images,
  `scripts/check-conformance.py`), not proved.
- *Encoding then decoding gives back the image.* There is no encoder in this project.
- *Lossy WebP (VP8) and extended (VP8X) files.* Refused by design, not decoded.
