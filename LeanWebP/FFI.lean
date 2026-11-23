/-
The Lean side of the C boundary.

Kept deliberately narrow. The public C API in `ffi/lean_webp.h` exposes ordinary
out-parameters; this module exposes the smallest thing that can cross the
boundary without the C glue needing to understand Lean data structures. Keeping
the glue thin matters because the glue is unproved trusted code: see LIMITS.md.

`getInfo` packs its result into a single integer rather than returning a
structure, so `ffi/lean_webp.c` needs no `lean_ctor_get` calls and no knowledge
of field layout. Both dimensions are at most 2^14 (RFC 9649 §3), so they fit:

    bits  0.. 7   status  (0 = ok, 1 = not lossless, 2 = rejected)
    bits  8..23   width
    bits 24..39   height
-/
import LeanWebP.Decoder.Decode

namespace LeanWebP.FFI

/-- Status values, mirrored by `LeanWebPStatus` in `ffi/lean_webp.h`.
Changing either without the other is a bug; `tests/ffi/` checks they agree. -/
def statusOf : Disposition → UInt64
  | .decoded     => 0
  | .notLossless => 1
  | .rejected    => 2

/-- Header inspection across the C boundary. See the packing note above. -/
@[export lean_webp_get_info]
def getInfo (bytes : ByteArray) : UInt64 :=
  match inspect bytes with
  | .ok hdr =>
      let w := (UInt64.ofNat hdr.width) &&& 0xFFFF
      let h := (UInt64.ofNat hdr.height) &&& 0xFFFF
      statusOf .decoded ||| (w <<< 8) ||| (h <<< 24)
  | .error e => statusOf e.disposition

/-- Whether a status permits trying another decoder.

This is the fail-closed rule, and it lives here rather than in C so that the
answer comes from `DecodeError.disposition` -- the same function `Proofs/
FailClosed.lean` reasons about -- instead of from a hand-written switch that
could drift. -/
@[export lean_webp_may_fall_back]
def mayFallBack (status : UInt64) : UInt8 :=
  if status == statusOf .notLossless then 1 else 0

/-- Run the whole decoder on arbitrary bytes and discard the result.

For the fuzz harness only (`fuzz/fuzz_decode.c`). It exercises the entire
pipeline -- container, header, transforms, prefix codes, pixels -- at the default
limit, and returns 0 on a successful decode and 1 on a refusal. Both are normal;
the fuzzer is looking for neither, but for a crash, a hang, or runaway memory,
none of which a return value can express. -/
@[export lean_webp_fuzz_decode]
def fuzzDecode (bytes : ByteArray) : UInt8 :=
  match decode {} bytes with
  | .ok _ => 0
  | .error _ => 1

end LeanWebP.FFI
