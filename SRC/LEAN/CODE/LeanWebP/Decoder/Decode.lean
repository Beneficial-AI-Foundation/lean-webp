import CODE.LeanWebP.Decoder.Fast.Stream

namespace LeanWebP

/-- Decode a WebP lossless file. -/
def decode (cfg : Config) (b : ByteArray) : Except DecodeError Image := do
  let (c, hdr) ← locateHeader b
  let ⟨hsize⟩ ← (hdr.checkSize cfg).mapError ClosedError.toError
  (Fast.decodeBody cfg hdr hsize b c).mapError ClosedError.toError

-- That `decode` agrees with the frozen reference `decodeRef` on every input is
-- `LeanWebPProofs.decode_eq_ref` (PROOF/LeanWebPProofs/ReferenceDecoder.lean).

end LeanWebP
