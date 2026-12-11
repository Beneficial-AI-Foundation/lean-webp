# Correctness

**Proved:**

- `ReferenceDecoder.lean`: the optimised decoder returns exactly what the reference decoder frozen
  at commit 8c58edf returns, for every input and every setting (`decode_eq_ref`).
- `CodeTables.lean`: building a decoding table, in the reference builder and in the shipped
  `Fast.FusedBuilder` scan and finisher, agrees with the specification's counting
  (`symbols_match_count`, `tally_matches_order`), and a one-symbol table reads no input,
  while every table the decoder builds or reads from a file that reads input has at least two
  symbols (`single_consumes_nothing`).

**Not proved (open obligations):**

- *Decoding follows the WebP lossless format (RFC 9649).* There is no formal decoder-level
  specification of the format; the reference decoder is the executable reference.
- *The output is pixel-identical to libwebp.* Tested (1,000 of 1,000 generated images,
  `scripts/check-conformance.py`), not proved.
- *Encoding then decoding gives back the image.* There is no encoder in this project.
- *Lossy WebP (VP8) and extended (VP8X) files.* Refused by design, not decoded.
