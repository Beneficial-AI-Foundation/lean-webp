import CODE.LeanWebP

open LeanWebP LeanWebP.Transforms

private def pixels (w h : Nat) : Stage h :=
  ⟨w, Vector.ofFn (fun i => i.val.toUInt32 * 0x81ff901d + 0x00fefffe)⟩

private def outcome {h} : Except ClosedError (Stage h) → Sum DecodeError (Nat × Array UInt32)
  | .ok a => .inr (a.width,a.pixels.toArray)
  | .error e => .inl e.val

private def check {h} (st : Stage h) (ts : List Transform) (label : String) : IO Unit := do
  let got := outcome (Fast.Transforms.applyAll ts st)
  let expected := outcome (Transforms.applyAll ts st)
  unless got == expected do throw (IO.userError s!"{label}: {repr got} vs {repr expected}")

def main : IO Unit := do
  let mut count := 0
  for w in [0,1,2,3,4,7,8,9,15,16,17,31,32,33] do
    for h in [0,1,2,5] do
      let st := pixels w h
      for bits in [0,1,2,3,6] do
        let stride := Transforms.subSampleSize w bits
        let n := stride * Transforms.subSampleSize h bits
        for mode in [:16] do
          for modeChange in [false,true] do
            let modes := (Array.range n).map fun i =>
              let m := if modeChange && i%4 == 3 then (mode+1)%16 else mode
              m.toUInt32 <<< 8
            let codes := (Array.range (w*h+1)).map fun i => i.toUInt32*0x0107fef1
            for valid in [true,false] do
              let map := if valid then modes else modes.extract 0 (n/2)
              let pr := Transform.predictor bits stride map
              check st [pr] s!"plain {w}x{h} mode {mode} bits {bits}"
              check st [.crossColor (bits+1) stride codes, pr] s!"color {w}x{h} mode {mode} bits {bits}"
              count := count+2
  -- The fused and ordinary paths must still read the reconstructed first pixel
  -- of the current row for last-column mode 3.
  let st : Stage 2 := ⟨3,#v[1,2,3,4,5,6]⟩
  let right := Transform.predictor 0 3 (Array.replicate 6 ((3 : UInt32) <<< 8))
  let predicted := outcome (Fast.Transforms.applyAll [right] st)
  unless predicted == .inr (3,#[0xff000001,0xff000003,0xff000006,0xff000005,0xff00000b,0xff00000b]) do
    throw (IO.userError s!"right edge: {repr predicted}")
  check st [.crossColor 0 3 (Array.replicate 6 0),right] "fused wrap"
  -- The final row can end in the middle of a tile for a direct predictorSpans caller.
  let v := #v[(1:UInt32),2,3,4,5,6,7,8,9,10,11]
  let modes := Array.replicate 10 ((4 : UInt32) <<< 8)
  let got := Fast.Transforms.predictorSpans 4 1 2 (by decide) modes v 0 0 0 (by decide) (by decide) (.inl rfl)
  match got with
  | .error e => throw (IO.userError (reprStr e.val))
  | .ok out =>
    unless out.toArray == #[0xff000001,0xff000003,0xff000006,0xff00000a,0xff000006,
        0xff000007,0xff00000a,0xff00000e,0xff00000f,0xff000010,0xff000012] do
      throw (IO.userError s!"partial row: {repr out.toArray}")
  -- The VP8L size field is a three-bit value plus two. Compare every pair
  -- directly to the frozen evaluator, also checking each missing-map order.
  let stage := pixels 9 5
  for colorField in [:8] do
    for predictorField in [:8] do
      let cb := colorField + 2
      let pb := predictorField + 2
      let cs := Transforms.subSampleSize stage.width cb
      let ps := Transforms.subSampleSize stage.width pb
      let codes := (Array.range (cs * Transforms.subSampleSize 5 cb)).map
        (fun i => (i.toUInt32 + 1) * 0x80ef9017)
      let modes := (Array.range (ps * Transforms.subSampleSize 5 pb)).map
        (fun i => ((3*i + pb)%14).toUInt32 <<< 8)
      for cm in [codes, #[]] do
        for pm in [modes, #[]] do
          check stage [.crossColor cb cs cm, .predictor pb ps pm] s!"wire shifts {cb}/{pb}"
  IO.println "256 representable shift-pair and map-availability comparisons with frozen passed"
  unless count == 35840 do throw (IO.userError "incomplete MachineSpan coverage")
  IO.println s!"{count} plain/fused scalar comparisons plus explicit wrap and partial-row checks passed"
