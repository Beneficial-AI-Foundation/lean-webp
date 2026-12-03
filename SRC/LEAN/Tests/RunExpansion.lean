import CODE.LeanWebP.Decoder.Fast.Pixels

open LeanWebP

private def trial (n pos dist len salt : Nat) : Bool :=
  let buf : Vector UInt32 n := Vector.ofFn fun i =>
    UInt32.ofNat ((i.val + salt) * 0x01020408 + i.val * i.val + 1)
  if hd : 0 < dist then
    if hb : dist ≤ pos then
      if he : pos + len ≤ n then
        (WordCopy.copy buf pos dist hd hb len he).toArray ==
          (Lz77.copyRun buf pos dist hd hb len he).toArray
      else true
    else true
  else true

@[noinline] private def input (salt : UInt32) : Vector UInt32 8 :=
  Vector.ofFn fun i => salt + i.val.toUInt32

/-- The optional IO reference keeps the original array genuinely live across
the write. The other arm gives the new array directly to the copy worker. -/
private def ownership (retain distanceOne : Bool) (salt : UInt32) : IO Unit := do
  let buf := input salt
  let alias ← IO.mkRef (if retain then buf.toArray else #[])
  let actual := if distanceOne then WordCopy.copy buf 2 1 (by decide) (by decide) 4 (by decide)
                else WordCopy.copy buf 2 2 (by decide) (by decide) 4 (by decide)
  let expected : Array UInt32 :=
    if distanceOne then #[0,1,1,1,1,1,6,7] else #[0,1,0,1,0,1,6,7]
  unless actual.toArray == expected.map (· + salt) do throw (IO.userError "incorrect overlapping output")
  let saved ← alias.get
  if retain then
    unless saved == (Array.range 8).map (fun i => salt + i.toUInt32) do
      throw (IO.userError "modified live alias")

private def boundaries : IO Unit := do
  let buf := input 11
  unless (WordCopy.copy buf 8 1 (by decide) (by decide) 0 (by decide)).toArray == buf.toArray do
    throw (IO.userError "empty distance-one run at end")
  unless (WordCopy.copy buf 8 8 (by decide) (by decide) 0 (by decide)).toArray == buf.toArray do
    throw (IO.userError "empty general run at end")
  unless decide (WordCopy.Fits (USize.size - 2) 1) &&
      !decide (WordCopy.Fits (USize.size - 2) 2) && !decide (WordCopy.Fits (2^128) (2^128)) do
    throw (IO.userError "native endpoint boundary")
  -- With no output positions, the decoder completes before code selection.
  let r := BitReader.ofByteArray ByteArray.empty
  let sel : CodeSelector 0 := ⟨#[], #[], 0, 0⟩
  for pos in [0, 2^128] do
    match Fast.Pixels.decodePixels 0 sel r (Vector.replicate 0 0) ColorCache.absent pos with
    | .ok (v,after) =>
      unless v.toArray.isEmpty && after.pos == r.pos && after.limit == r.limit do
        throw (IO.userError "empty image changed the result or consumed bits")
    | .error e => throw (IO.userError e.val.message)

def main (args : List String) : IO Unit := do
  -- Running one case separately lets the untimed C probe observe ownership.
  if let [mode, distance, salt] := args then
    ownership (mode == "aliased") (distance == "fill") ((salt.toNat?.getD 37).toUInt32)
    return
  for retain in [false,true] do
    for one in [false,true] do ownership retain one 37
  boundaries
  let mut checked := 0
  for n in [1,2,3,7,16,31,65] do
    for pos in [1:n+1] do
      for dist in [1:pos+1] do
        for len in [0:n-pos+1] do
          for salt in [0,31] do
            unless trial n pos dist len salt do
              throw <| IO.userError s!"run mismatch for n={n}, pos={pos}, distance={dist}, len={len}"
            checked := checked+1
  unless checked == 108552 do throw (IO.userError "incomplete directed vector coverage")
  IO.println s!"{checked} complete-vector comparisons passed"
