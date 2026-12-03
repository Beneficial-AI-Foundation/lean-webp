import CODE.LeanWebP

open LeanWebP LeanWebP.Spec LeanWebP.Fast

private def check (p : Bool) (s : String) : IO Unit :=
  unless p do throw (IO.userError s)

private def code {n : Nat} (w : Nat) : IO (PrefixCode n) := do
  match Fast.PrefixCode.build (Vector.ofFn fun i : Fin n =>
    if i.val+1 < w then i.val+1 else if i.val<w+1 then w else 0) with
  | .ok c => return c
  | .error _ => throw (IO.userError "comb construction")

private def flat {n : Nat} : IO (PrefixCode n) := do
  match Fast.PrefixCode.build (Vector.ofFn fun i : Fin n => if i.val<256 then 8 else 0) with
  | .ok c => return c
  | .error _ => throw (IO.userError "flat construction")

private def forceSymbol {n} (s : Fin n) : PrefixCode n → PrefixCode n
  | .single _ => .single s
  | .canonical c ss h => .canonical c (ss.map fun _ => s) (by simpa using h)

private def same {n b} (x y : Except ClosedError (Vector UInt32 n × BitReader b)) : Bool :=
  match x,y with
  | .error a,.error z => a.val==z.val
  | .ok (a,r),.ok (z,t) => a==z && r.start==t.start && r.limit==t.limit && r.pos==t.pos
  | _,_ => false

private def trial (g : GroupCodes 0) (data : ByteArray) (offset limit : Nat)
    (expected : Option (UInt32 × Nat)) (err : Option String := none) : IO Unit := do
  let t := LookupPixels.prepare g
  if h : 1 ≤ limit ∧ limit ≤ data.size ∧ offset ≤ (limit-1)*8 then
    let r : BitReader data := ⟨1,limit,offset,h.2.1,h.1,h.2.2⟩
    let v : Vector UInt32 1 := #v[0x7aff7788]
    let run := LiteralBurst.dispatch 1 g t r v ColorCache.absent 0
    check (same run (LeanWebP.Pixels.decodePixels 1 (singleGroup g) r v ColorCache.absent 0)) "full output/error/cursor"
    if let some tag := err then
      check (match run with | .error e => e.val.tag==tag | _ => false) s!"expected {tag}"
    if let some (px,used) := expected then
      check (match run with
        | .ok (a,t) => a[0]==px && t.pos==offset+used && t.start==1 && t.limit==limit
        | _ => false) s!"expected pixel {px} and width {used}"
    if hf : BulkWindow.Fits r then
      let some gt := t.green | throw (IO.userError "green table")
      let some rt := t.red | throw (IO.userError "red table")
      let some bt := t.blue | throw (IO.userError "blue table")
      match ha : g.alpha with
      | .canonical .. => pure ()
      | .single a =>
        let shape : LiteralBurst.Shape g := ⟨gt,rt,bt,UInt32.ofNat a.val <<< 24,⟨a,ha,rfl⟩⟩
        let al := UInt32.ofNat (offset%8)
        have hal : al.toNat=r.pos%8 := by
          simp [al,r,UInt32.toNat_ofNat',Nat.mod_eq_of_lt (show offset%8<2^32 by omega)]
        let st := LiteralBurst.stepWide shape r hf (BulkWindow.gather r hf) rfl al hal
        check (st.map (fun x => (x.argb,x.bits.toNat)) == expected) "step transaction"
  else throw (IO.userError "bad bounds in fixture")

private def rev8 (x : Nat) : Nat :=
  (List.range 8).foldl (fun a j => 2*a+((x >>> j)%2)) 0

def main : IO Unit := do
  let alpha255 : Fin 256 := ⟨255,by decide⟩
  let alpha : Fin 256 := ⟨19,by decide⟩
  let fg ← flat (n:=greenAlphabetSize 0)
  let fc ← flat (n:=256)
  let constant := GroupCodes.mk fg fc fc (.single alpha) (.single ⟨0,by decide⟩)
  let mut cases := 0
  for al in [:8] do
    let word := (0x368be1 : Nat) <<< al
    let bytes := ByteArray.mk (Array.ofFn fun i : Fin 14 =>
      if i.val=0 then 0xa7 else UInt8.ofNat (word >>> (8*(i.val-1))))
    let pixel := UInt32.ofNat ((19 <<< 24) + (rev8 0x8b <<< 16) + (rev8 0xe1 <<< 8) + rev8 0x36)
    trial constant bytes al 8 (some (pixel,24))
    trial constant bytes al 3 none (some "truncated")
    let ones := ByteArray.mk (Array.replicate 14 255)
    for (gw,rw,bw) in [(8,8,8),(7,8,5),(8,7,6),(8,8,9),(9,8,8),(8,9,8)] do
      let g := forceSymbol (⟨42,by decide⟩ : Fin (greenAlphabetSize 0)) (← code gw)
      let r := forceSymbol (⟨77,by decide⟩ : Fin 256) (← code rw)
      let b := forceSymbol (⟨203,by decide⟩ : Fin 256) (← code bw)
      trial ⟨g,r,b,.single alpha255,.single ⟨0,by decide⟩⟩ ones al 12 (some (0xff4d2acb,gw+rw+bw))
      cases := cases+1
    let nonlit := forceSymbol (⟨259,by decide⟩ : Fin (greenAlphabetSize 0)) fg
    trial ⟨nonlit,fc,fc,.single alpha,.single ⟨1,by decide⟩⟩ ones al 12 none (some "invalidReference")
    trial ⟨fg,fc,fc,fc,.single ⟨0,by decide⟩⟩ ones al 12 (some (0xffffffff,32))
    cases := cases+4
  IO.println s!"{cases} byte-width, continuation, alpha and bounded-reader cases passed"
