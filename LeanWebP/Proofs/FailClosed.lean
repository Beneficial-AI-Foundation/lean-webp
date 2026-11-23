/-
Property 6: fail closed.

This property was not in the original five. It appeared when the C API was
designed as a *router* -- a decoder that handles lossless WebP and hands
everything else to libwebp -- because routing introduces a failure mode the
standalone decoder did not have.

The hazard: an integrator who writes `if (status != OK) fall back to libwebp`
has built something strictly worse than plain libwebp. A crafted lossless file
that this decoder refuses would be passed straight to the decoder it was meant to
protect, and the refusal -- the entire product -- would be discarded.

So results split three ways, not two: decoded, not-lossless (another decoder may
have it), and rejected (nobody may have it). The claim here is that the second
category is exactly the set of conclusions reached *before* any VP8L payload byte
was examined.
-/
import LeanWebP.Decoder.Decode

namespace LeanWebP.Proofs

open LeanWebP

/-- No error ever reports success. Guards against a future constructor being
added to `DecodeError` and silently classified as `decoded`. -/
theorem disposition_ne_decoded (e : DecodeError) : e.disposition ≠ .decoded := by
  cases e <;> simp [DecodeError.disposition]

/-- Everything after a VP8L chunk has been located is fail-closed, by type.
`ClosedError` is a subtype whose inhabitants all have disposition `rejected`, and
`notWebP` / `notLossless` cannot be constructed at that type -- so `parseHeader`,
`checkSize` and `decodeBody` are structurally unable to emit an error a caller
might fall through on. -/
theorem closed_errors_are_rejected (e : ClosedError) :
    e.toError.disposition = .rejected := e.property

/-- `Riff.parse` is the only step that can produce a routable error. Immediate
from the types: every other step in `decode` has error type `ClosedError`, and is
widened only at the end. Recorded so the property is greppable from one place. -/
theorem parseHeader_is_closed {b : ByteArray} {c : Riff.Chunk b} {e : ClosedError}
    (_h : parseHeader b c = .error e) : e.toError.disposition = .rejected :=
  closed_errors_are_rejected e

theorem decodeBody_is_closed {cfg : Config} {hdr : Header}
    {hs : hdr.pixelCount ≤ cfg.maxPixels} {b : ByteArray} {c : Riff.Chunk b}
    {e : ClosedError} (_h : decodeBody cfg hdr hs b c = .error e) :
    e.toError.disposition = .rejected :=
  closed_errors_are_rejected e

/-- The two routable errors, enumerated. A caller may try another decoder on
exactly these, and `Riff.parse` reaches both without reading a payload byte:
`notWebP` from the container tags, `notLossless` from the chunk tag. -/
theorem routable_errors (e : DecodeError) :
    e.disposition = .notLossless ↔ (e = .notWebP ∨ ∃ w, e = .notLossless w) := by
  cases e <;> simp [DecodeError.disposition]

/-- An extended container is *not* routable, deliberately. A `VP8X` file may wrap
a VP8L chunk, so passing it on would hand a possibly-crafted lossless stream to
the decoder this one stands in front of. Refusing it costs conformance on files
that merely carry metadata; see LIMITS.md. -/
theorem vp8x_is_rejected (what : String) :
    (DecodeError.unverifiableContainer what).disposition = .rejected := rfl

/-- Truncation is refused rather than routed, even when the input ends before we
could tell what it was. Doubt resolves to `rejected`. -/
theorem truncated_is_rejected :
    (DecodeError.truncated).disposition = .rejected := rfl

end LeanWebP.Proofs
