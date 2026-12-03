import CODE.LeanWebP.Decoder.Fast.PreparedKernel

open LeanWebP

def main : IO Unit := do
  let mut checks := 0
  for w in [0,1,2,3,7,8,9,15,16,17,63,65,257] do
    for bits in [0,1,2,3,4,7,9,16,17,80] do
      for n in [0,w,w*3-1,w*3,w*3+1] do
        for p in [0:n+3] do
          let stop := Fast.PreparedKernel.spanStop n w bits p
          if p < n && w > 0 && bits ≤ 16 then
            unless p < stop && stop ≤ n && stop ≤ p + (w - p%w) do
              throw <| IO.userError s!"bad progress n={n} w={w} pos={p} stop={stop}"
          for j in [p:stop] do
            unless (p/w == j/w) && (((p%w) >>> bits) == ((j%w) >>> bits)) do
              throw <| IO.userError s!"escaped tile n={n} w={w} bits={bits} p={p} j={j}"
            checks := checks+1
  IO.println s!"{checks} same-group positions checked including tails, tile ends and row transitions"
