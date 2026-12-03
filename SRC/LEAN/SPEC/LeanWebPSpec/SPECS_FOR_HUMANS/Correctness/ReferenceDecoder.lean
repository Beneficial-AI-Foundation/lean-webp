/-
Correctness · Reference decoder.

The decoder that ships is optimised for speed. Next to it the repository keeps
a simple reference decoder, frozen at commit 8c58edf. This group says the two
always agree. It does not say that either one matches the WebP standard or
libwebp; that is tested (1,000 of 1,000 images identical), not proved.
-/
import CODE.LeanWebP.Decoder.Decode

namespace LeanWebPSpec

open LeanWebP

/--PRIMARY SPEC
For every file and every setting, the fast decoder gives exactly the same result as the simpler
reference decoder kept in the project: the same image, or the same error.
-/
def decode_eq_ref : Prop :=
  ∀ (cfg : Config) (bytes : ByteArray), LeanWebP.decode cfg bytes = decodeRef cfg bytes

end LeanWebPSpec
