# Stability

**Proved:**

- `Bounds.lean`: header dimensions, as read, as reported by `inspect`, and of every decoded image, are within
  1..16,384 (`parseHeader_dimensions`), every located
  chunk lies inside the file (`chunk_in_range`), every colour stored in the colour cache goes to a slot that
  exists, for the reference and both shipped slot functions (`hashKey_lt`),
  and every image, including every decoded one, has a pixel array of exactly
  width × height entries (`image_buffer_size`).
- `Limits.lean`: images over the pixel limit are refused with `tooLarge`, by the size check and
  by `decode` end to end (`oversized_images_refused`).

**Checked at build time, not a theorem:** decoding always finishes. Lean accepts a recursive
definition only after checking that it ends; `scripts/termination.lean`, run by `check.sh`, walks
every definition `decode` and `inspect` can run and fails if any is `partial`, `unsafe` or `opaque`
(or, in this project's code, replaced through `implemented_by` or `extern`). The Lean runtime's own
primitives are trusted.

**Not proved (open obligations):**

- *The decoder never crashes.* Rests on the types and the `scripts/check.sh` source policy (no
  `panic!`, no `partial def`, no crashing accessors), not on a theorem.
- *The size check runs before any pixel buffer is allocated.* Holds by construction (the
  allocating function takes the check's result as an argument), but no theorem states the order.
- *Memory use is bounded by a function of the configured limit.* Not stated. The default limit
  of 64 million pixels means pixel buffers of up to about 512 MiB (an 8-byte slot per pixel).
- *Decoding time.* Measured (roughly 10-25× slower than libwebp before the fast path, about 1.7×
  after), never proved.
