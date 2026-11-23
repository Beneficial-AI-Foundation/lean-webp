/-
Typed decode errors, and the routing disposition each one implies.

This decoder is designed to sit *beside* another WebP decoder, not to replace
one: it handles lossless (VP8L) and hands everything else back. That makes the
classification below safety-critical, and it is the reason the disposition is
computed here in Lean rather than re-derived by the C glue from an error string.

The hazard is specific. An integrator who writes

    if (status != OK) { fall back to libwebp; }

has built something strictly *worse* than plain libwebp: a crafted lossless file
that this decoder refuses would be handed straight to the decoder it was meant to
protect. The refusal is the product. So every error is classified as either

  * `notLossless` -- decided before any VP8L payload byte was examined, so the
    caller's other decoders may have it; or
  * `rejected` -- fail closed. The caller must not route this onward.

When in doubt the answer is `rejected`. A truncated file that ends before we can
tell what it is counts as doubt.
-/

namespace LeanWebP

/-- What a caller may do with a result. -/
inductive Disposition where
  /-- Pixels were produced. -/
  | decoded
  /-- Not a lossless WebP. Safe to pass to another decoder: no VP8L payload byte
  was examined in reaching this conclusion. -/
  | notLossless
  /-- Refused. Passing these bytes to another decoder defeats the purpose of
  using this one. -/
  | rejected
  deriving Repr, DecidableEq, Inhabited

/-- Why a byte string was not decoded. -/
inductive DecodeError where
  /-- Not a RIFF/WEBP container at all. -/
  | notWebP
  /-- A WebP, but carrying something other than a lossless bitstream. -/
  | notLossless (what : String)
  /-- A container this version cannot look inside, which may itself hold lossless
  data. Fail closed: see `Riff.parse`. -/
  | unverifiableContainer (what : String)
  /-- Input ended before a required field. -/
  | truncated
  /-- A VP8L chunk whose signature byte is wrong. -/
  | badVp8lSignature
  /-- A VP8L version other than 0, which is the only one defined. -/
  | unsupportedVersion (version : Nat)
  /-- Declared dimensions exceed `maxPixels`, reported before any buffer exists. -/
  | tooLarge (pixels : Nat)
  /-- Prefix code table is malformed: oversubscribed, incomplete, or over-long. -/
  | invalidHuffman (why : String)
  /-- A transform or backward reference points outside the image. -/
  | invalidReference (why : String)
  /-- Scaffolding while the decoder is built. Must not exist at release;
  `scripts/check-gates.sh --release` fails if it is still reachable. -/
  | notImplemented (what : String)
  deriving Repr, DecidableEq, Inhabited

namespace DecodeError

/-- The routing decision. Total, and never `decoded`. -/
def disposition : DecodeError → Disposition
  | notWebP                => .notLossless
  | notLossless _          => .notLossless
  | unverifiableContainer _ => .rejected
  | truncated              => .rejected
  | badVp8lSignature       => .rejected
  | unsupportedVersion _   => .rejected
  | tooLarge _             => .rejected
  | invalidHuffman _       => .rejected
  | invalidReference _     => .rejected
  | notImplemented _       => .rejected

/-- Short machine-readable tag. -/
def tag : DecodeError → String
  | notWebP                 => "notWebP"
  | notLossless _           => "notLossless"
  | unverifiableContainer _ => "unverifiableContainer"
  | truncated               => "truncated"
  | badVp8lSignature        => "badVp8lSignature"
  | unsupportedVersion _    => "unsupportedVersion"
  | tooLarge _              => "tooLarge"
  | invalidHuffman _        => "invalidHuffman"
  | invalidReference _      => "invalidReference"
  | notImplemented _        => "notImplemented"

/-- Human-readable explanation. -/
def message : DecodeError → String
  | notWebP                  => "not a RIFF/WEBP container"
  | notLossless what         => s!"not a lossless bitstream: {what}"
  | unverifiableContainer what =>
      s!"{what}: may contain lossless data this version cannot verify, so it is refused rather than passed on"
  | truncated                => "input ended before the format's required fields"
  | badVp8lSignature         => "VP8L chunk has the wrong signature byte"
  | unsupportedVersion v     => s!"VP8L version {v}, only version 0 is defined"
  | tooLarge n               => s!"declared image is {n} pixels, above the configured limit"
  | invalidHuffman why       => s!"invalid prefix code: {why}"
  | invalidReference why     => s!"invalid backward reference: {why}"
  | notImplemented what      => s!"not implemented yet: {what}"

/-- Process exit code: 3 when another decoder should be tried, 2 when the bytes
are refused outright. -/
def exitCode (e : DecodeError) : UInt32 :=
  match e.disposition with
  | .notLossless => 3
  | _            => 2

end DecodeError

/-- An error that must not be routed to another decoder.

Used as the error type of every function that runs *after* a VP8L chunk has been
located. `notWebP` and `notLossless` cannot be built at this type, so the body
decoder is structurally incapable of emitting an error a caller might fall
through on. That invariant is the whole safety argument of the routing API, and
making it a type rather than a theorem means it cannot regress as the decoder
grows. -/
abbrev ClosedError := { e : DecodeError // e.disposition = .rejected }

namespace ClosedError

def truncated          : ClosedError := ⟨.truncated, rfl⟩
def badVp8lSignature   : ClosedError := ⟨.badVp8lSignature, rfl⟩
def unsupportedVersion (v : Nat)    : ClosedError := ⟨.unsupportedVersion v, rfl⟩
def tooLarge (pixels : Nat)         : ClosedError := ⟨.tooLarge pixels, rfl⟩
def invalidHuffman (why : String)   : ClosedError := ⟨.invalidHuffman why, rfl⟩
def invalidReference (why : String) : ClosedError := ⟨.invalidReference why, rfl⟩
def notImplemented (what : String)  : ClosedError := ⟨.notImplemented what, rfl⟩

/-- Widen to a plain error at the top level, where routable errors are also
possible. -/
def toError (e : ClosedError) : DecodeError := e.val

end ClosedError
end LeanWebP
