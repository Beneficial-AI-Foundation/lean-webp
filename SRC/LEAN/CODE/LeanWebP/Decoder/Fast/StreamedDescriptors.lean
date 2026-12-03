import CODE.LeanWebP.Decoder.Fast.StreamBuckets
import CODE.LeanWebP.Decoder.Fast.LengthReservoir

namespace LeanWebP.Fast.StreamedDescriptors
open LeanWebP.Spec LeanWebP.Lookup8 FusedBuilder StreamBuckets
open LengthReservoir (cursor readField symbolAt)
variable {b : ByteArray}

private def emit {n} (pos z : Nat) (bs : Buckets n) (r : BitReader b) := do
  let code ← FusedBuilder.finish (z+(n-pos)) bs
  return (code,r)

private def buildRead {n} (value : Except ClosedError (Vector Nat n × BitReader b)) := do
  let (v,r) ← value
  let code ← FusedBuilder.build v
  return (code,r)

private abbrev spec {n} (value : Except ClosedError (Array Nat × BitReader b)) :=
  buildRead (LengthReservoir.finishArray n value)

private theorem emit_eq {n} (out : Array Nat) (z : Nat) (bs : Buckets n) (r : BitReader b)
    (h : out.size≤n) (inv : Agrees out z bs) :
    emit out.size z bs r = spec (n:=n) (.ok (out,r)) := by
  let v : Vector Nat n := ⟨out ++ Array.replicate (n-out.size) 0, by simp; omega⟩
  unfold spec
  rw [LengthReservoir.seal_ok v out r rfl]
  unfold emit
  rw [finish_agrees out z bs h inv]
  rfl

private def scalar {n} (pc : PrefixCode numCodeLengthCodes) (r : BitReader b)
    (bs : Buckets n) (pos z budget prev : Nat) (hv : prev<lengthSlots) :
    Except ClosedError (PrefixCode n × BitReader b) :=
  if hp : pos<n then
    if budget=0 then emit pos z bs r
    else do
      let (s,r₁) ← pc.decodeSymbol r
      if lit : s.val<codeLengthLiterals then
        let code := s.val
        let previous := if code != 0 then code else prev
        scalar pc r₁ (run bs pos 1 code lit (by omega)) (pos+1)
          (zerosAfter z 1 code) (budget-1) previous (by dsimp [previous]; split <;> assumption)
      else
        match RepeatCode.ofSymbol s.val with
        | none => throw (ClosedError.invalidHuffman s!"unknown code-length symbol {s.val}")
        | some rc => do
          let (extra,r₂) ← r₁.readBits rc.extraBits
          let k := extra.toNat+rc.offset
          if fits : pos+k≤n then
            let x := if rc.repeatsPrevious then prev else 0
            have hx : x<lengthSlots := by dsimp [x]; split <;> first | exact hv | decide
            have nz := rc.offset_pos
            scalar pc r₂ (run bs pos k x hx fits) (pos+k) (zerosAfter z k x) (budget-1) prev hv
          else throw (ClosedError.invalidHuffman "a repeat run would extend past the end of the alphabet")
  else emit pos z bs r
termination_by budget
decreasing_by all_goals omega

private theorem scalar_eq {n} (pc : PrefixCode numCodeLengthCodes) (r : BitReader b) (bs : Buckets n)
    (out : Array Nat) (z budget prev : Nat) (hv : prev<lengthSlots) (hn : out.size≤n)
    (inv : Agrees out z bs) :
    scalar pc r bs out.size z budget prev hv =
      spec (n:=n) (LengthReservoir.scalarLoop pc n r out budget prev) := by
  rw [scalar,LengthReservoir.scalarLoop]
  by_cases hp : out.size<n
  · simp only [hp,dite_true]
    by_cases hz : budget=0
    · simp only [hz,ite_true]; exact emit_eq out z bs r hn inv
    · simp only [hz,ite_false]
      cases dec : pc.decodeSymbol r with
      | error e => rfl
      | ok v =>
        obtain ⟨s,r₁⟩ := v
        simp only [bind,Except.bind]
        by_cases hl : s.val<codeLengthLiterals
        · simp only [hl,dite_true,ite_true]
          simpa only [Array.size_push] using scalar_eq pc r₁ _ (out.push s.val) _ (budget-1) _
            (by split <;> assumption) (by simp; omega) (literal out z bs s.val hl hp inv)
        · simp only [hl,dite_false,ite_false]
          cases rcEq : RepeatCode.ofSymbol s.val with
          | none => rfl
          | some rc =>
            simp only
            cases rr : r₁.readBits rc.extraBits with
            | error e => rfl
            | ok er =>
              obtain ⟨ex,r₂⟩ := er
              simp only
              split
              next fits =>
                simpa only [Array.size_append,Array.size_replicate] using scalar_eq pc r₂ _
                  (out ++ Array.replicate (ex.toNat+rc.offset) (if rc.repeatsPrevious then prev else 0))
                  _ (budget-1) prev hv (by simp; omega)
                  (extend out z bs _ _ (by split <;> first | exact hv | decide) fits inv)
              next bad => rfl
  · simp only [hp,dite_false]; exact emit_eq out z bs r hn inv
termination_by budget
decreasing_by all_goals omega

private def wordLoop {n} (pc : PrefixCode numCodeLengthCodes)
    (base : BitReader b) (hr : PreparedWord.Fits base) (word : UInt64)
    (hw : word = PreparedWord.gather base hr) (used : Nat) (hu : used ≤ 56)
    (bs : Buckets n) (pos z budget prev : Nat) (hv : prev<lengthSlots) : Except ClosedError (PrefixCode n × BitReader b) :=
  if hpos : pos < n then
    if budget = 0 then emit pos z bs (cursor base hr used hu)
    else if ready : used ≤ 40 then
      let raw := lengthKey pc (PreparedWord.keyAt word (base.pos%8+used))
      if hit : raw ≠ 0 then
        have decoded := symbolAt pc base hr word hw used (by omega) raw rfl hit
        have width : raw%16 ≤ 8 := by obtain ⟨_,h,_,_⟩ := decoded; exact h
        let after := used + raw%16
        let code := raw/16-1
        if lit : code < codeLengthLiterals then
          wordLoop pc base hr word hw after
            (by dsimp [after]; omega) (run bs pos 1 code lit (by omega)) (pos+1) (zerosAfter z 1 code)
            (budget-1) (if code != 0 then code else prev) (by split <;> assumption)
        else
          match RepeatCode.ofSymbol code with
          | none => .error (ClosedError.invalidHuffman s!"unknown code-length symbol {code}")
          | some rc =>
            have ew : rc.extraBits ≤ 7 := by cases rc <;> decide
            let extra := SmallBits.masked (PreparedWord.keyAt word (base.pos%8+after)) rc.extraBits
            let k := extra.toNat + rc.offset
            if fits : pos+k ≤ n then
              have posK : 0 < k := by have := rc.offset_pos; dsimp [k]; omega
              let last := after+rc.extraBits
              let x := if rc.repeatsPrevious then prev else 0
              have hx : x<lengthSlots := by dsimp [x]; split <;> first | exact hv | decide
              wordLoop pc base hr word hw last
                (by dsimp [last,after]; omega) (run bs pos k x hx fits)
                (pos+k) (zerosAfter z k x) (budget-1) prev hv
            else .error (ClosedError.invalidHuffman "a repeat run would extend past the end of the alphabet")
      else scalar pc (cursor base hr used hu) bs pos z budget prev hv
    else
      let cur := cursor base hr used hu
      if room : PreparedWord.Fits cur then
        wordLoop pc cur room (PreparedWord.gather cur room) rfl 0 (by decide) bs pos z budget prev hv
      else scalar pc cur bs pos z budget prev hv
  else emit pos z bs (cursor base hr used hu)
termination_by (budget, if used ≤ 40 then 0 else 1)
decreasing_by all_goals simp_wf <;> first | (apply Prod.Lex.left; omega) | (apply Prod.Lex.right; simp [show ¬used ≤ 40 by omega])

private theorem wordLoop_eq {n} (pc : PrefixCode numCodeLengthCodes)
    (base : BitReader b) (hr : PreparedWord.Fits base) (word : UInt64)
    (hw : word = PreparedWord.gather base hr) (used : Nat) (hu : used ≤ 56)
    (bs : Buckets n) (out : Array Nat) (z budget prev : Nat) (hv : prev<lengthSlots) (hn : out.size≤n) (inv : Agrees out z bs) :
    wordLoop pc base hr word hw used hu bs out.size z budget prev hv =
      spec (n:=n) (LengthReservoir.scalarLoop pc n (cursor base hr used hu) out budget prev) := by
  rw [wordLoop]
  split
  next hp =>
    split
    next hz => rw [LengthReservoir.scalarLoop]; simp only [hp,dite_true,hz,ite_true,← emit_eq out z bs _ hn inv]
    next hz =>
      split
      next ready =>
        dsimp only
        split
        next hit =>
          obtain ⟨s,width,val,dec⟩ := symbolAt pc base hr word hw used (by omega) _ rfl hit
          rw [LengthReservoir.scalarLoop]
          simp only [hp,dite_true,hz,ite_false,dec,bind,Except.bind,val]
          split
          next lit =>
            simpa only [Array.size_push,cursor,advance,UInt8.toNat_ofNatLT] using
              wordLoop_eq pc base hr word hw _ _ _ (out.push _) _ (budget-1) _
                (by split <;> assumption) (by simp; omega) (literal out z bs _ lit hp inv)
          next nlit =>
            split
            next hrc =>
              have eqn : RepeatCode.ofSymbol s.val = none := by rw [val]; exact hrc
              rw [eqn]; rfl
            next rc hrc =>
              have ew : rc.extraBits ≤ 7 := by cases rc <;> decide
              have eqn : RepeatCode.ofSymbol s.val = some rc := by rw [val]; exact hrc
              rw [eqn]
              simp only [readField hr word hw (used + lengthKey pc (PreparedWord.keyAt word (base.pos%8+used))%16) rc.extraBits (by omega) (by omega)]
              split
              next fits =>
                simpa only [Array.size_append,Array.size_replicate,cursor,advance,UInt8.toNat_ofNatLT] using
                  wordLoop_eq pc base hr word hw _ _ _ (out ++ Array.replicate _ _) _ (budget-1) prev hv
                    (by simp; omega) (extend out z bs _ _ (by split <;> first | exact hv | decide) fits inv)
              next bad => rfl
        next miss => exact scalar_eq pc _ bs out z budget prev hv hn inv
      next spent =>
        dsimp only
        split
        · exact wordLoop_eq pc _ _ _ rfl 0 (by decide) bs out z budget prev hv hn inv
        · exact scalar_eq pc _ bs out z budget prev hv hn inv
  next done => rw [LengthReservoir.scalarLoop]; simp only [done,dite_false,← emit_eq out z bs _ hn inv]
termination_by (budget, if used ≤ 40 then 0 else 1)
decreasing_by all_goals simp_wf <;> first | (apply Prod.Lex.left; omega) | (apply Prod.Lex.right; simp [show ¬used ≤ 40 by omega])

/-- Use the W20 word reader's admission check before allocating width buckets.
Short starting windows and unsupported abstract alphabets retain its scalar path. -/
def body (pc : PrefixCode numCodeLengthCodes) (n : Nat) (r : BitReader b) (budget : Nat) :=
  if h : PreparedWord.Fits r ∧ n ≤ numLiteralCodes + numLengthCodes + 2 ^ maxCacheBits then
    let bs : Buckets n := Vector.replicate lengthSlots #[]
    wordLoop pc r h.1 (PreparedWord.gather r h.1) rfl 0 (by decide) bs 0 0 budget defaultCodeLength (by decide)
  else buildRead (LengthReservoir.originalBody pc n r budget)

theorem body_eq (pc : PrefixCode numCodeLengthCodes) (n : Nat) (r : BitReader b) (budget : Nat) :
    body pc n r budget = buildRead (LengthReservoir.body pc n r budget) := by
  rw [LengthReservoir.body_eq]
  unfold body
  split
  next h =>
    exact wordLoop_eq pc r h.1 _ rfl 0 (by decide) _ #[] 0 budget _ (by decide) (Nat.zero_le n) initial
  next => rfl

def read (pc : PrefixCode numCodeLengthCodes) (n : Nat) (r : BitReader b) :=
  LengthReservoir.readWith SmallBits.read body pc n r

theorem read_eq (pc : PrefixCode numCodeLengthCodes) (n : Nat) (r : BitReader b) :
    read pc n r = buildRead (LengthReservoir.readLengths pc n r) := by
  unfold read LengthReservoir.readLengths LengthReservoir.readWith
  cases h : SmallBits.read r 1 with
  | error e => rfl
  | ok pair =>
    obtain ⟨flag,r₁⟩ := pair
    simp only [bind,Except.bind]
    by_cases hm : flag == 1
    · simp only [hm,ite_true]
      cases w : SmallBits.read r₁ 3 with
      | error e => rfl
      | ok wr =>
        obtain ⟨width,r₂⟩ := wr
        simp only
        cases extra : SmallBits.read r₂ (2+2*width.toNat) with
        | error e => rfl
        | ok er =>
          obtain ⟨raw,r₃⟩ := er
          simp only
          split <;> first | rfl | apply body_eq
    · simp only [hm,ite_false, Bool.false_eq_true]
      apply body_eq

/-- Same concrete descriptor, reader and error as parsing and building the frozen lengths. -/
theorem read_eq_ref (pc : PrefixCode numCodeLengthCodes) (n : Nat) (r : BitReader b) :
    read pc n r = (do
      let (v,br) ← LeanWebP.CodeLengths.readLengths pc n r
      let code ← LeanWebP.PrefixCode.build v
      pure (code,br)) := by
  rw [read_eq, LengthReservoir.readLengths_eq]
  simp only [buildRead,FusedBuilder.build_eq_ref]

end LeanWebP.Fast.StreamedDescriptors
