/-
WHAT a decoded picture is.

This file is part of the human-reviewed specification. Keep it small.

Design note: the pixel buffer's length is carried in its *type*
(`Vector UInt32 (width * height)`), not asserted by a side condition. Property 3
("output has exactly the right size") is therefore true by construction rather
than by proof, and no code path can build an `Image` whose buffer disagrees with
its dimensions. See docs/PROOFS.md.
-/

namespace LeanWebP

/-- A decoded picture: `width * height` pixels in row-major order, each 0xAARRGGBB. -/
structure Image where
  width  : Nat
  height : Nat
  pixels : Vector UInt32 (width * height)

namespace Image

/-- Number of pixels. Equal to `pixels.size` definitionally. -/
def pixelCount (img : Image) : Nat := img.width * img.height

@[simp] theorem pixels_size (img : Image) : img.pixels.size = img.width * img.height := rfl

@[simp] theorem pixelCount_eq (img : Image) : img.pixelCount = img.pixels.size := rfl

/-- Row-major index of `(x, y)` is in range. The argument is spelled out rather
than left to automation because `omega` does not do nonlinear arithmetic. -/
theorem index_lt (img : Image) {x y : Nat} (hx : x < img.width) (hy : y < img.height) :
    y * img.width + x < img.width * img.height := by
  have hstep : y * img.width + x < (y + 1) * img.width := by
    rw [Nat.add_mul]
    omega
  have hrow : (y + 1) * img.width ≤ img.height * img.width :=
    Nat.mul_le_mul_right _ hy
  rw [Nat.mul_comm img.width img.height]
  exact Nat.lt_of_lt_of_le hstep hrow

/-- Read the pixel at `(x, y)`, given proofs the coordinates are in range. -/
def get (img : Image) (x y : Nat) (hx : x < img.width) (hy : y < img.height) : UInt32 :=
  img.pixels[y * img.width + x]'(img.index_lt hx hy)

end Image
end LeanWebP
