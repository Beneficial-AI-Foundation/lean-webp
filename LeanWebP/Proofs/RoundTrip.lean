/-
Property 5: decoding the encoding of an image returns that image.

**Status: stated and tested, not proved.** The statement below carries a `sorry`,
and it is the only one in the repository. That is a deliberate change from the
previous state, where this file held no theorem at all: a property with no
statement cannot have an unproved one, and reporting "every theorem proved" while
one of the five promises had nothing to prove was flattering the result.

Writing it earlier would have been worse. Until `LeanWebP/Encoder.lean` existed the
statement would have been *false* -- a stub encoder does not round-trip -- and a
`sorry` under a false claim is the one thing this project has found worth
avoiding above all (see `docs/PROOFS.md`). Now the encoder is real and the
statement appears to be true, so stating it is the honest move.

**What it is tested by.** `scripts/check-encoder.py` encodes generated images and
checks two things: that this decoder reads back what the encoder wrote, and --
the one that matters -- that *libwebp* does. An encoder and decoder wrong in the
same way would pass the first and fail the second. 235 images across three size
ranges pass both.

**What proving it would need.** Roughly, in order:

1. `BitWriter` and `BitReader` are inverse over a byte sequence: reading `n` bits
   after writing `n` bits of a value below `2 ^ n` returns that value. Awkward
   because the writer appends while the reader indexes, so the two have to be
   related through a "what was written is a prefix of what is read" lemma.
2. The fixed length-8 code decodes to the symbol it encodes. Tractable: with
   `counts[8] = 256` and all other counts zero, the canonical loop runs eight
   times with `first` and `index` pinned at zero, then matches with
   `code < 256`, so `decodeSymbol` returns `symbols[code] = code`.
3. The code-length encoding of "all 256 literals have length 8" is read back as
   that assignment -- the 44-step run encoding, `max_symbol`, and the two-symbol
   code-length code.
4. The container and header fields round-trip.

Step 2 is the interesting one and is self-contained. Steps 1, 3 and 4 are
bookkeeping, and step 3 is the bulk of the work.
-/
import LeanWebP.Decoder.Decode
import LeanWebP.Encoder

namespace LeanWebP.Proofs

open LeanWebP

/-- Decoding inverts encoding, for images the format can represent.

The hypotheses are the encoder's domain: dimensions within `1 .. 2^14`, and a
pixel count within the decoder's configured limit. `Encoder.encode` clamps
out-of-range dimensions rather than emitting a file that lies about its size, so
outside this domain the two are not inverse and the statement does not claim they
are.

This covers only the subset `Encoder.encode` emits -- no transforms, no colour
cache, no backward references, fixed 8-bit channel codes. It is **not** the
interoperability claim: agreement with libwebp across real files is established
by `scripts/check-conformance.py`, is a test result, and is described as one
everywhere it is mentioned.

Status: statement only; see the file comment. -/
theorem decode_encode (cfg : Config) (img : Image)
    (_hwidth : 1 ≤ img.width ∧ img.width ≤ Spec.maxDimension)
    (_hheight : 1 ≤ img.height ∧ img.height ≤ Spec.maxDimension)
    (_hsize : img.pixelCount ≤ cfg.maxPixels) :
    decode cfg (Encoder.encode img) = .ok img := by
  sorry

end LeanWebP.Proofs
