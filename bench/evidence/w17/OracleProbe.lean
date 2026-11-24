import LeanWebP
open LeanWebP LeanWebP.Transforms

/-- A synthetic shift outside the VP8L field. The two modes isolate whether
the runtime's power limit is reached by the oracle or by the executable port. -/
def main (args : List String) : IO Unit := do
  let st : Stage 1 := ⟨1,#v[0]⟩
  let ts := [Transform.crossColor (2^80) 1 #[0], .predictor (2^84) 1 #[0]]
  let res := match args with
    | ["frozen"] => Transforms.applyAll ts st
    | ["sequential"] => ts.foldlM (fun s t => Fast.Transforms.apply t s) st
    | _ => Fast.Transforms.applyAll ts st
  match res with
  | .ok z => IO.println s!"{z.width}: {z.pixels.toArray.toList}"
  | .error e => IO.println e.val.message
