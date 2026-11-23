/-
Prefix code properties -- the CVE-2023-4863 area.

Two of these are free, and it is worth being precise about why, because "free"
here means the structure rules the failure out rather than that the failure was
unimportant.

The value libwebp's bug ultimately corrupted memory with was a *table index*
derived from a symbol. In this decoder a decoded symbol has type `Fin n`, so it
cannot be outside its alphabet: the thing that would go on to index a colour
cache, a distance table or a pixel buffer is in range by construction, at every
use, without a check. That is the property worth having, and it holds for every
caller rather than at the points someone remembered to validate.

What is *not* free is that the canonical decoder's internal index into its sorted
symbol array stays in range. That is currently a runtime check with an error
branch, and the theorem that the branch is unreachable for codes accepted by
`build` is stated below and not yet proved.
-/
import LeanWebP.Decoder.PrefixCode

namespace LeanWebP.Proofs

open LeanWebP

/-- A decoded symbol always lies in the alphabet. True by the return type; stated
so the property is citable and so a future change to the signature breaks here
rather than silently. -/
theorem decodeSymbol_in_alphabet {n : Nat} {b : ByteArray}
    (pc : PrefixCode n) (r : BitReader b) {s : Fin n} {r' : BitReader b}
    (_h : pc.decodeSymbol r = .ok (s, r')) :
    s.val < n := s.isLt

/-- A single-symbol code consumes no input, so callers that loop on
`bitsRemaining` must not assume every symbol costs at least one bit. Recorded
because it is a termination hazard for the LZ77 and meta-prefix loops: a loop
whose measure is only the bit position would not decrease here. -/
theorem single_consumes_nothing {n : Nat} {b : ByteArray} (s : Fin n) (r : BitReader b) :
    (PrefixCode.single s).decodeSymbol r = .ok (s, r) := rfl

/-- Over-subscribed length assignments are refused by `build`, which is the exact
class of input libwebp mis-sized its tables for.

Status: statement only. The computational content is `kraftWalk`, which refuses
the moment the running total exceeds the available space. -/
theorem build_rejects_oversubscribed {n : Nat} (lengths : Vector Nat n)
    (_h : ¬ Spec.validLengths lengths.toList) :
    ∃ why, PrefixCode.build lengths = .error (ClosedError.invalidHuffman why) := by
  sorry

/-- For a code `build` accepted, canonical decoding never reaches its
index-out-of-range branch: the running `index + (code - first)` stays inside the
sorted symbol array.

Status: statement only. This is the direct analogue of the libwebp table-size
property. Until it is proved the branch is a live runtime check that returns
`invalidHuffman`, so a failure is a refusal rather than a memory error -- but the
decoder would be refusing a file it should have decoded, which conformance
testing would catch. -/
theorem decode_index_in_range {n : Nat} {b : ByteArray} (lengths : Vector Nat n)
    (pc : PrefixCode n) (_hbuild : PrefixCode.build lengths = .ok pc)
    (r : BitReader b) (_hbits : Spec.maxCodeLength ≤ r.bitsRemaining) :
    ∃ s r', pc.decodeSymbol r = .ok (s, r') := by
  sorry

end LeanWebP.Proofs
