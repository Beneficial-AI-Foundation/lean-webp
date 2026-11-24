import LeanWebP.Decoder.Fast.LookupPixels

open LeanWebP

/-- Enter the normal single-group setup gate exactly on both inclusive thresholds,
with one overlapping four-pixel copy left. Singleton codes consume no bits. -/
def main : IO UInt32 := do
  let codes : GroupCodes 0 := {
    green := .single ⟨259, by decide⟩, red := .single ⟨0, by decide⟩,
    blue := .single ⟨0, by decide⟩, alpha := .single ⟨0, by decide⟩, dist := .single ⟨0, by decide⟩ }
  let pixels : Vector UInt32 2048 := Vector.ofFn fun i =>
    if i.val = 2042 then 1 else if i.val = 2043 then 2 else 0
  let reader := BitReader.ofByteArray (ByteArray.mk (Array.replicate 1280 0))
  let cache : ColorCache 0 := { ColorCache.absent with bits := 19, hbits := by decide, hsize := .inl rfl }
  match Fast.LookupPixels.decode 2 ⟨#[codes], #[], 0, 0⟩ reader pixels cache 2044 with
  | .ok (out, after) =>
    return if (out.toArray.extract 2044 2048 == #[1, 2, 1, 2]) && after.pos == reader.pos then 0 else 1
  | .error _ => return 1
