import CODE.LeanWebP

open LeanWebP
open LeanWebP.Fast

private def check {n} {b : ByteArray}
    (x y : Except ClosedError (Vector UInt32 n × BitReader b)) : Bool :=
  match x,y with
  | .error a,.error z => a.val == z.val
  | .ok (a,r),.ok (z,t) => a.toArray == z.toArray && r.start == t.start && r.limit == t.limit && r.pos == t.pos
  | _,_ => false

private def pair (n : Nat) (h : 2 ≤ n) : PrefixCode n :=
  SimpleCode.pair ⟨0,by omega⟩ ⟨1,by omega⟩

private def groupCases : IO Nat := do
  let data : ByteArray := ⟨(Array.range 64).map fun i => (i*41+83).toUInt8⟩
  let ch := pair 256 (by decide)
  let .ok long := LeanWebP.PrefixCode.build (Vector.ofFn fun (i : Fin 256) =>
    if i.val<14 then i.val+1 else if i.val<16 then 15 else 0) | throw (IO.userError "comb code")
  let mut tests := 0
  for gch in [pair (greenAlphabetSize 2) (by decide),.single ⟨3,by decide⟩,
              .single ⟨280,by decide⟩,.single ⟨259,by decide⟩] do
    for c in [:4] do
      let g : GroupCodes 2 := ⟨gch,if c=0 then long else ch,if c=1 then long else ch,
        if c=2 then long else .single ⟨255,by decide⟩,.single ⟨1,by decide⟩⟩
      let sel : CodeSelector 2 := ⟨#[g,g],#[0,1,1,0,1,0,1,0],1,2⟩
      for omitTables in [true,false] do
        let prepare := fun (g : GroupCodes 2) =>
          if omitTables then (⟨none,none,none,none,none⟩ : LookupPixels.Tables g) else LookupPixels.prepare g
        let table := MultiLookup.prepareWith (limit:=16) prepare sel (by change 2 ≤ 16; decide)
        let cc := Fast.ColorCache.insert (ColorCache.empty 1 (by decide)) 0xabbafedc
        let output : Vector UInt32 16 := Vector.ofFn fun i => UInt32.ofNat (i.val+42)
        for offset in [:8] do
          for span in [1,2,7,8,9,16,32] do
            let limit := 1+span
            if h : limit≤data.size ∧ 1≤limit ∧ offset≤(limit-1)*8 then
              let r : BitReader data := ⟨1,limit,offset,h.1,h.2.1,h.2.2⟩
              for pos in [0,1,4,16,2^65] do
                unless check (PreparedKernel.run 4 table r output cc pos)
                    (LeanWebP.Pixels.decodePixels 4 sel r output cc pos) do
                  throw (IO.userError s!"mismatch channel {c} omitted {omitTables} offset {offset} span {span} pos {pos}")
                tests := tests+1
            else throw (IO.userError "bad test window")
  return tests

@[noinline] private def ownershipInput (seed : UInt32) : Vector UInt32 16 :=
  Vector.ofFn fun i => seed + i.val.toUInt32

/-- Keeping the input array in an IO reference exercises copy-on-write on the first output store. -/
private def ownership (retain : Bool) (seed : UInt32) : IO Unit := do
  let blue : PrefixCode 256 := .single ⟨0, by decide⟩
  let group (s : Fin (greenAlphabetSize 0)) : GroupCodes 0 :=
    ⟨.single s, blue, blue, blue, .single ⟨0, by decide⟩⟩
  let sel : CodeSelector 0 := ⟨#[group ⟨17,by decide⟩, group ⟨19,by decide⟩], #[0,1,0,1], 1, 2⟩
  let prepared := MultiLookup.prepare sel (by decide)
  let buf := ownershipInput seed
  let alias ← IO.mkRef (if retain then buf.toArray else #[])
  let reader := BitReader.ofByteArray (ByteArray.mk (Array.replicate 16 0))
  match PreparedKernel.run 4 prepared reader buf ColorCache.absent 1 with
  | .error e => throw (IO.userError e.val.message)
  | .ok (pixels, after) =>
    let expected := (Array.range 16).map fun i =>
      if i = 0 then seed else if i % 4 < 2 then 17*256 else 19*256
    unless pixels.toArray == expected && after.pos == reader.pos do
      throw (IO.userError "prepared output or zero-bit reader changed across the span")
  if retain then
    unless (← alias.get) == (Array.range 16).map (fun i => seed+i.toUInt32) do
      throw (IO.userError "the decoder changed its live input alias")

def main (args : List String) : IO Unit := do
  if let [mode, seed] := args then
    ownership (mode == "aliased") (seed.toNat?.getD 29).toUInt32
    return
  ownership true 29
  ownership false 29
  let n := 2^28+2
  let representable : PrefixCode n := .single ⟨2^28-1,by decide⟩
  let oversized : PrefixCode n := .single ⟨2^28,by decide⟩
  unless PreparedKernel.machineEntry representable none 255 == 4294967280 &&
      PreparedKernel.machineEntry oversized none 0 == 65535 do
    throw (IO.userError "singleton machine representation boundary")
  let count ← groupCases
  IO.println s!"{count} complete prepared/frozen results and two singleton capacity checks passed"
