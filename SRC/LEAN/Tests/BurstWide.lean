import CODE.LeanWebP

open LeanWebP LeanWebP.Spec
private def check (name : String) (ok : Bool) : IO Unit :=
  unless ok do throw (IO.userError name)

private def comb {n} (w : Nat) : Except ClosedError (PrefixCode n) :=
  Fast.PrefixCode.build (Vector.ofFn fun i : Fin n =>
    if i.val+1<w then i.val+1 else if i.val<w+1 then w else 0)

private def absentCode : PrefixCode numLiteralCodes :=
  .canonical (Vector.replicate lengthSlots 0) #[] (by
    iterate 15 rw [sumFrom_step _ _ (by decide)]
    rw [sumFrom_done _ _ (by decide)]
    decide)

/-- Compare the entire error, vector and logical reader; check the burst result
separately so valid long fields cannot pass simply by always taking fallback. -/
private def test (label : String) (gw rw bw offset limit : Nat) (expected : String)
    (hitBits : Option Nat) (badRed := false) : IO Unit := do
  let .ok green := comb (n := greenAlphabetSize 0) gw | throw (IO.userError "green fixture")
  let .ok goodRed := comb (n := numLiteralCodes) rw | throw (IO.userError "red fixture")
  let red := if badRed then absentCode else goodRed
  let .ok blue := comb (n := numLiteralCodes) bw | throw (IO.userError "blue fixture")
  let a : Fin numLiteralCodes := ⟨255,by decide⟩
  let g : GroupCodes 0 := ⟨green,red,blue,.single a,.single ⟨0,by decide⟩⟩
  let ts := Fast.LookupPixels.prepare g
  let some gt := ts.green | throw (IO.userError "green table")
  let some rt := ts.red | throw (IO.userError "red table")
  let some bt := ts.blue | throw (IO.userError "blue table")
  let shape : Fast.LiteralBurst.Shape g := ⟨gt,rt,bt,0xff000000,⟨a,rfl,by decide⟩⟩
  let data := ByteArray.mk (Array.replicate 20 255)
  if h : 1 ≤ limit ∧ limit ≤ 20 ∧ offset ≤ (limit-1)*8 then
    let r : BitReader data := ⟨1,limit,offset,by change limit ≤ 20; omega,by omega,by omega⟩
    let v : Vector UInt32 2 := #v[42,95]
    let result := Fast.LiteralBurst.dispatch 1 g ts r v ColorCache.absent 1
    let ref := Pixels.decodePixels 1 (singleGroup g) r v ColorCache.absent 1
    let same := match result,ref with
      | .ok (x,e), .ok (y,f) => x==y && e.pos==f.pos && e.start==f.start && e.limit==f.limit
      | .error x, .error y => x.val==y.val
      | _,_ => false
    check (label++" result mismatch") same
    let tag := match result with
      | .ok (x,e) => s!"{x[0]}/{e.pos}"
      | .error e => e.val.tag
    check (s!"{label}: expected {expected}, got {tag}") (tag==expected)
    if hf : BulkWindow.Fits r then
      let align := UInt32.ofNat (r.pos%8)
      have alignEq : align.toNat = r.pos%8 := by
        simp only [align,UInt32.toNat_ofNat',Nat.mod_eq_of_lt (show r.pos%8<2^32 by omega)]
      let short := Fast.LiteralBurst.step shape r hf (BulkWindow.gather r hf) rfl align alignEq
      let shortBits := if gw ≤ 8 && rw ≤ 8 && bw ≤ 8 then hitBits else none
      check (label++" short-only contract") (short.map (fun s => s.bits.toNat) == shortBits)
      let hit := Fast.LiteralBurst.stepWide shape r hf (BulkWindow.gather r hf) rfl align alignEq
      check (label++" fast-path cursor") (hit.map (fun s => s.bits.toNat) == hitBits)
  else throw (IO.userError "test window")

private def nonliteral : IO Unit := do
  let .ok original := comb (n := greenAlphabetSize 0) 9 | throw (IO.userError "length fixture")
  let green : PrefixCode (greenAlphabetSize 0) := match original with
    | .single _ => .single ⟨259,by decide⟩
    | .canonical counts syms valid => .canonical counts (syms.map (fun _ => ⟨259,by decide⟩)) (by simpa using valid)
  let channel : PrefixCode numLiteralCodes := Fast.SimpleCode.pair ⟨0,by decide⟩ ⟨1,by decide⟩
  let a : Fin numLiteralCodes := ⟨255,by decide⟩
  let codes : GroupCodes 0 := ⟨green,channel,channel,.single a,.single ⟨1,by decide⟩⟩
  let ts := Fast.LookupPixels.prepare codes
  let r := BitReader.ofByteArray (ByteArray.mk (Array.replicate 16 255))
  let v : Vector UInt32 5 := #v[42,0,0,0,0]
  let some gt := ts.green | throw (IO.userError "green table")
  let some rt := ts.red | throw (IO.userError "red table")
  let some bt := ts.blue | throw (IO.userError "blue table")
  let shape : Fast.LiteralBurst.Shape codes := ⟨gt,rt,bt,0xff000000,⟨a,rfl,by decide⟩⟩
  let hf : BulkWindow.Fits r := by decide
  let attempted := Fast.LiteralBurst.stepWide shape r hf (BulkWindow.gather r hf) rfl 0 rfl
  check "long nonliteral leaves token untouched" attempted.isNone
  let run := Fast.LiteralBurst.dispatch 1 codes ts r v ColorCache.absent 1
  check "nine-bit length and original overlapping copy" (match run with
    | .ok (p,rr) => p.toArray == #[42,42,42,42,42] && rr.pos==9
    | _ => false)
  let malformed := Fast.LiteralBurst.dispatch 1 codes ts r v ColorCache.absent 0
  check "nine-bit invalid distance" (match malformed with
    | .error e => e.val.tag=="invalidReference"
    | _ => false)
  let singles : GroupCodes 0 := ⟨.single ⟨0,by decide⟩,.single a,.single a,.single a,.single ⟨0,by decide⟩⟩
  let empty := BitReader.ofByteArray ByteArray.empty
  let z := Fast.LiteralBurst.dispatch 1 singles (Fast.LookupPixels.prepare singles) empty v ColorCache.absent 4
  check "all-singleton channels on zero-bit window" (match z with
    | .ok (p,rr) => p[4]==0xffff00ff && rr.pos==0
    | _ => false)

def main : IO Unit := do
  nonliteral
  for offset in [0:8] do
    test "all short" 8 8 8 offset 20 s!"42/{offset+24}" (some 24)
    test "late green" 9 8 8 offset 20 s!"42/{offset+25}" (some 25)
    test "late red" 8 9 8 offset 20 s!"42/{offset+25}" (some 25)
    test "late blue" 8 8 9 offset 20 s!"42/{offset+25}" (some 25)
  test "three 15-bit symbols" 15 15 15 7 20 "42/52" (some 45)
  test "five-byte window, three nine-bit symbols" 9 9 9 7 6 "42/34" (some 27)
  test "truncation in the last channel" 15 15 15 7 6 "truncated" none
  test "short tail, physically backed" 9 9 9 7 3 "truncated" none
  test "unmatched red after valid green" 8 8 8 7 20 "invalidHuffman" none true
  IO.println "41 burst cases matched frozen output, error and cursor, including short-only and extended contracts"
