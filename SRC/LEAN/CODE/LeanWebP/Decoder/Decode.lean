import CODE.LeanWebP.Decoder.Fast.Stream

namespace LeanWebP

/-- Decode a WebP lossless file. -/
def decode (cfg : Config) (b : ByteArray) : Except DecodeError Image := do
  let (c, hdr) ← locateHeader b
  let ⟨hsize⟩ ← (hdr.checkSize cfg).mapError ClosedError.toError
  (Fast.decodeBody cfg hdr hsize b c).mapError ClosedError.toError

/-- Public decoding preserves every result of the decoder frozen at 8c58edf. -/
theorem decode_eq_ref (cfg : Config) (bytes : ByteArray) :
    LeanWebP.decode cfg bytes = decodeRef cfg bytes := by
  simp only [decode, decodeRef, Fast.decodeBody_eq_ref]

end LeanWebP
