/-
Termination gate. Run by `scripts/check.sh`.

That decoding always finishes is not a theorem: Lean accepts a recursive `def`
only after checking that a measure decreases, so a checked, safe definition ends
on every input. What has to be ruled out is code that skipped that check, which
in Lean means a definition that is `partial`, `unsafe` or `opaque`, or whose
compiled code is replaced through `implemented_by` or `extern`.

This script walks every definition that `decode` and `inspect` can run (following
definition bodies, not proofs) and fails if any of the project's own definitions
is of that kind, or if any library definition reached is `partial`, `unsafe`, or
`opaque` without being a runtime primitive.

Trusted, and not checked here: the Lean runtime's own primitives (`extern`
functions such as `ByteArray.uget` and `UInt32.add`) and the library's
`implemented_by` replacements (such as `Array.foldlM`), which are part of the
Lean toolchain rather than of this decoder. The constructor-index helpers the
compiler generates for every inductive type (`ctorIdx`) carry `implemented_by` by
construction and are exempt.
-/
import Lean
import CODE.LeanWebP
open Lean

def roots : List Name := [``LeanWebP.decode, ``LeanWebP.inspect]

def gate : CoreM Unit := do
  let env ← getEnv
  let mut seen : NameSet := {}
  let mut todo := roots
  let mut ours := 0
  let mut library := 0
  let mut bad : Array String := #[]
  while !todo.isEmpty do
    let n := todo.head!
    todo := todo.tail!
    if seen.contains n then continue
    seen := seen.insert n
    let some ci := env.find? n | throwError "termination gate: {n} not found"
    let mod := match env.getModuleIdxFor? n with
      | some i => env.header.moduleNames[i.toNat]!
      | none => `_current
    let isOurs := (`CODE).isPrefixOf mod
    if isOurs then ours := ours + 1 else library := library + 1
    let ext := isExtern env n
    let mut why : Array String := #[]
    match ci with
    | .opaqueInfo _ => unless !isOurs && ext do why := why.push "opaque"
    | .defnInfo d =>
        if d.safety == .unsafe then why := why.push "unsafe"
        if d.safety == .partial then why := why.push "partial"
    | .axiomInfo _ => why := why.push "axiom"
    | _ => pure ()
    if isOurs then
      if (Compiler.getImplementedBy? env n).isSome && n.components.getLast? != some `ctorIdx then
        why := why.push "implemented_by"
      if ext then why := why.push "extern"
    unless why.isEmpty do bad := bad.push s!"{n} ({mod}): {why}"
    match ci with
    | .defnInfo d => todo := d.value.getUsedConstants.toList ++ todo
    | .opaqueInfo d => todo := d.value.getUsedConstants.toList ++ todo
    | _ => pure ()
  unless bad.isEmpty do
    throwError "termination gate failed:\n{"\n".intercalate bad.toList}"
  IO.println s!"termination gate: {ours} project and {library} library definitions reachable from decode and inspect; none partial, unsafe or opaque"

#eval gate
