/-
Entry point of the `webp-test` executable. Kept apart from `Tests.Unit` so no module of the
Lake project other than the CLI (`CODE.WebpVerify`) declares `main`.
-/
import Tests.Unit

def main : IO UInt32 := runUnitTests
