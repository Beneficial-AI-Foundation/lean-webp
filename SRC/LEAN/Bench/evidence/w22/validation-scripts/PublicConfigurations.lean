import LeanWebP

open LeanWebP

private def agrees (x y : Except DecodeError Image) : Bool :=
  match x, y with
  | .error a, .error b => a == b
  | .ok a, .ok b => a.width == b.width && a.height == b.height && a.pixels.toArray == b.pixels.toArray
  | _, _ => false

def main (paths : List String) : IO Unit := do
  for path in paths do
    let bytes ← IO.FS.readBinFile path
    let area := match inspect bytes with
      | .ok hdr => hdr.width * hdr.height
      | .error _ => 1
    for (name,cfg) in ([("default", {}), ("zero", {maxPixels := 0}),
                        ("below", {maxPixels := area - 1}), ("exact", {maxPixels := area}), ("above", {maxPixels := area + 1})] : List (String × Config)) do
      let actual := decode cfg bytes
      unless agrees actual (decodeRef cfg bytes) do throw (IO.userError s!"{path} {name}")
      if path.contains "single-" && cfg.maxPixels ≥ 6 then
        match actual with
        | .ok image => unless image.width == 3 && image.height == 2 do throw (IO.userError path)
        | .error e => throw (IO.userError s!"known singleton image failed {path}: {e.tag}")
      let outcome := match actual with
        | .ok img => s!"ok:{img.width}x{img.height}"
        | .error e => s!"{e.tag}"
      IO.println s!"{path} {name} {cfg.maxPixels} {outcome}"
