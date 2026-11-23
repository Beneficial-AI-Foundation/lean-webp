/-
Property 5: decoding the encoding of an image returns that image.

**No statement yet, deliberately.** The theorem needs `LeanWebP/Encoder.lean`,
which arrives on day 8. Writing it now against a stub encoder would mean
committing a theorem that is *false* as stated and parking a `sorry` under it,
which is exactly the kind of thing this project exists not to do.

The intended statement, for review before it is written:

    theorem decode_encode (cfg : Config) (img : Image)
        (hsize : img.pixelCount ≤ cfg.maxPixels)
        (hdim  : 1 ≤ img.width ∧ img.width ≤ Spec.maxDimension ∧
                 1 ≤ img.height ∧ img.height ≤ Spec.maxDimension) :
        decode cfg (encode img) = .ok img

Two things to hold the final version to:

1. **The hypothesis must name the encoder's restriction.** `Encoder.lean` emits a
   deliberately small subset of the format: no transforms, a single prefix-code
   group, no colour cache. The theorem therefore covers decoding of *that*
   subset. If the restriction lives only in prose, the theorem reads as far
   stronger than it is. Put it in the statement.

2. **It is not the interoperability claim.** Round-tripping against our own
   encoder says the decoder inverts that encoder. It does not say the decoder
   agrees with libwebp, which is the thing users actually depend on. That
   agreement is established by the conformance and differential suites, is a test
   result, and must be described as one every single time.
-/
import LeanWebP.Decoder.Decode

namespace LeanWebP.Proofs
end LeanWebP.Proofs
