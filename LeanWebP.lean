/-
`lean-webp`: a WebP lossless (VP8L) decoder in Lean 4 with machine-checked proofs.

Scope, and the difference between what is proved, what is tested and what is
trusted, are stated in LIMITS.md. Do not read a stronger claim into this code
than that file makes.
-/
import LeanWebP.Error
import LeanWebP.Spec.Image
import LeanWebP.Spec.Huffman
import LeanWebP.Spec.Format
import LeanWebP.Decoder.Limits
import LeanWebP.Decoder.Riff
import LeanWebP.Decoder.BitReader
import LeanWebP.Decoder.PrefixCode
import LeanWebP.Decoder.CodeLengths
import LeanWebP.Decoder.Lz77
import LeanWebP.Decoder.ColorCache
import LeanWebP.Decoder.Pixels
import LeanWebP.Decoder.Decode
import LeanWebP.Proofs
import LeanWebP.Encoder
import LeanWebP.FFI
