import CODE.LeanWebP

open LeanWebP LeanWebP.Transforms

private def sample (w h : Nat) : Stage h :=
  ⟨w, Vector.ofFn (fun i => (i.val.toUInt32 + 149) * 0x98765431)⟩

/-- The per-transform reference equations justify this sequential oracle even at
shift counts too large to materialize the frozen implementation’s power of two. -/
private def agrees {h} (ts : List Transform) (st : Stage h) : Bool :=
  match Fast.Transforms.applyAll ts st, ts.foldlM (fun s t => Fast.Transforms.apply t s) st with
  | .ok a, .ok b => a.width == b.width && a.pixels.toArray == b.pixels.toArray
  | .error a, .error b => a.val == b.val
  | _, _ => false

/-- Every permutation of every subset of the four transform tags. -/
private def orders : Nat → List Nat → List (List Nat)
  | 0, _ => [[]]
  | n+1, remaining => [] :: remaining.flatMap (fun i =>
      (orders n (remaining.erase i)).map (i :: ·))

def main : IO Unit := do
  let perms := orders 4 [0,1,2,3]
  unless perms.length == 65 do throw (IO.userError "transform order coverage")
  let mut checked := 0
  for (w,h) in [(0,0),(0,3),(3,0),(1,1),(1,7),(2,7),(3,9),(9,5)] do
    let st := sample w h
    for mode in [:16] do
      let modes := (Array.range (w*h+1)).map fun i => ((mode+i)%16).toUInt32 <<< 8
      let codes := (Array.range (w*h+1)).map fun i => (i.toUInt32+1)*0x80ff0131
      let palette : Vector UInt32 (2^8) := Vector.ofFn (fun i => i.val.toUInt32*0x80554433)
      let ts : Array Transform := #[.crossColor 2 w codes, .predictor 1 w modes,
        .subtractGreen, .colorIndexing 0 8 w palette]
      for order in perms do
        unless agrees (order.map (fun i => (ts[i]?.getD .subtractGreen))) st do
          throw (IO.userError s!"w={w} h={h} mode={mode} order={order}")
        checked := checked+1
      for (cb,pb) in [(0,0),(1,3),(4,0),(0,127),(128,2),(2^80,2^84)] do
        for (cs,ps) in [(0,0),(w,w),(w+1,w-1),(2^68,2^70)] do
          for (nc,nm) in [(0,0),(1,0),(0,1),(3,2),(w*h,1),(1,w*h),(w*h,w*h)] do
            let ts := [Transform.crossColor cb cs (codes.extract 0 nc),
              Transform.predictor pb ps (modes.extract 0 nm)]
            unless agrees ts st do
              throw (IO.userError s!"w={w} h={h} mode={mode} cb={cb} pb={pb} cs={cs} ps={ps} nc={nc} nm={nm}")
            checked := checked+1
  -- First predictor error occurs before the last missing color tile in raster order.
  -- Original ordering completes cross-color before attempting any predictor tile.
  let malformed := [Transform.crossColor 0 3 #[0,0,0,0,0,0,0,0], Transform.predictor 0 3 #[]]
  match Fast.Transforms.applyAll malformed (sample 3 3) with
  | .error e =>
    unless e.val == .invalidReference "colour transform tile index outside the sub-resolution image" do
      throw (IO.userError "cross-color error priority")
  | .ok _ => throw (IO.userError "malformed cross-color accepted")
  unless checked == 29824 do throw (IO.userError "incomplete ColorPredict coverage")
  IO.println s!"{checked} complete output/error comparisons, 65 transform sequences, error priority passed"
