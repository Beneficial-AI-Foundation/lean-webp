/-
`lean-webp`: a WebP lossless (VP8L) decoder in Lean 4 with machine-checked proofs.

Scope, and the difference between what is proved, what is tested and what is
trusted, are stated in LIMITS.md. Do not read a stronger claim into this code
than that file makes.
-/
import CODE.LeanWebP.Error
import CODE.LeanWebP.Spec.Image
import CODE.LeanWebP.Spec.Huffman
import CODE.LeanWebP.Spec.Format
import CODE.LeanWebP.Decoder.Limits
import CODE.LeanWebP.Decoder.Riff
import CODE.LeanWebP.Decoder.BitReader
import CODE.LeanWebP.Decoder.PrefixCode
import CODE.LeanWebP.Decoder.CodeLengths
import CODE.LeanWebP.Decoder.Lz77
import CODE.LeanWebP.Decoder.ColorCache
import CODE.LeanWebP.Decoder.Pixels
import CODE.LeanWebP.Decoder.Decode
import CODE.LeanWebP.Pam
import CODE.LeanWebP.Png
