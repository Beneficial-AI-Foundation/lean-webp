import LeanWebP.Decoder.PreparedWord
import LeanWebP.Decoder.SmallBits
import LeanWebP.Decoder.CodeLengths
import LeanWebP.Decoder.Lookup8

namespace LeanWebP.Fast.LengthReservoir
open LeanWebP.Spec
open LeanWebP.Lookup8
variable {b : ByteArray}

/-- Exact logical cursor represented by the base reader and consumed-bit count. -/
def cursor (r : BitReader b) (hr : PreparedWord.Fits r) (off : Nat) (ho : off ≤ 56) :=
  advance r off (by have := PreparedWord.room hr; omega)

theorem readField {r : BitReader b} (hr : PreparedWord.Fits r)
    (w : UInt64) (hw : w = PreparedWord.gather r hr)
    (off width : Nat) (ho : off ≤ 48) (hn : width ≤ 8) :
    (cursor r hr off (by omega)).readBits width =
      .ok (SmallBits.masked (PreparedWord.keyAt w (r.pos%8+off)) width,
        cursor r hr (off+width) (by omega)) := by
  subst w
  rw [PreparedWord.keyAt_eq r hr off ho]
  simpa [cursor, advance, Nat.add_assoc] using
    SmallBits.masked_at _ (PreparedWord.pairAt r hr off ho) width hn

def scalarLoop (clc : PrefixCode numCodeLengthCodes) (numSymbols : Nat)
    (r : BitReader b) (out : Array Nat) (budget prevLen : Nat) :
    Except ClosedError (Array Nat × BitReader b) :=
  if hroom : out.size < numSymbols then
    if budget = 0 then
      -- `max_symbol` reached: the remaining lengths stay zero.
      .ok (out, r)
    else do
      let (sym, r₁) ← clc.decodeSymbol r
      let code := sym.val
      if code < codeLengthLiterals then
        scalarLoop clc numSymbols r₁ (out.push code) (budget - 1)
          (if code != 0 then code else prevLen)
      else
        match hrc : RepeatCode.ofSymbol code with
        | none =>
            throw (ClosedError.invalidHuffman s!"unknown code-length symbol {code}")
        | some rc => do
            let (extra, r₂) ← r₁.readBits rc.extraBits
            let runLength := extra.toNat + rc.offset
            if hfit : out.size + runLength ≤ numSymbols then
              let fill := if rc.repeatsPrevious then prevLen else 0
              have : 0 < runLength := by
                have := rc.offset_pos
                omega
              scalarLoop clc numSymbols r₂ (out ++ Array.replicate runLength fill)
                (budget - 1) prevLen
            else
              throw (ClosedError.invalidHuffman
                "a repeat run would extend past the end of the alphabet")
  else
    .ok (out, r)
termination_by numSymbols - out.size
decreasing_by
  · simp only [Array.size_push]; omega
  · simp only [Array.size_append, Array.size_replicate]; omega

private def padded (n : Nat) (a : Array Nat) := a ++ Array.replicate (n-a.size) 0

private def finishArray {b} (n : Nat) (value : Except ClosedError (Array Nat × BitReader b)) :
    Except ClosedError (Vector Nat n × BitReader b) := do
  let (out,r) ← value
  let p := padded n out
  if h : p.size = n then return (⟨p,h⟩,r)
  else throw (ClosedError.invalidHuffman "code length count does not match the alphabet")

private theorem seal_ok {n} (v : Vector Nat n) (out : Array Nat) (r : BitReader b)
    (inv : v.toArray = padded n out) :
    finishArray n (.ok (out,r)) = .ok (v,r) := by
  simp [finishArray, bind, Except.bind, pure, Except.pure, ← inv]

private theorem write_eq {n} (v : Vector Nat n) (out : Array Nat) (x : Nat)
    (h : out.size < n) (inv : v.toArray = padded n out) :
    (v.set out.size x h).toArray = padded n (out.push x) := by
  change v.toArray.set out.size x (by simpa using h) = _
  rw [Array.set_eq_push_extract_append_extract]
  simp only [Vector.size_toArray]
  rw [inv]
  simp only [padded, Array.extract_append, Array.extract_size, Nat.sub_self,
    Array.extract_replicate, Nat.zero_sub, Array.size_push]
  rw [Array.extract_empty_of_size_le_start (by omega)]
  simp
  congr 2

private def fill {n} (v : Vector Nat n) (pos x : Nat) : (k : Nat) → pos+k ≤ n → Vector Nat n
  | 0, _ => v
  | k+1,h => fill (v.set pos x (by omega)) (pos+1) x k (by omega)

private theorem fill_eq {n} (v : Vector Nat n) (out : Array Nat) (x k : Nat)
    (h : out.size+k ≤ n) (inv : v.toArray = padded n out) :
    (fill v out.size x k h).toArray = padded n (out ++ Array.replicate k x) := by
  induction k generalizing v out with
  | zero => simpa [fill] using inv
  | succ k ih =>
    rw [fill]
    have recStep := ih (v.set out.size x (by omega)) (out.push x)
      (by simp; omega) (write_eq v out x (by omega) inv)
    simpa only [Array.size_push, Array.replicate_succ', ← Array.append_assoc,
      Array.append_singleton] using recStep

private def put {n} (v : Vector Nat n) (pos k x : Nat) (h : pos+k ≤ n) :=
  if x = 0 then v else fill v pos x k h

private theorem put_eq {n} (v : Vector Nat n) (out : Array Nat) (k x : Nat)
    (h : out.size+k ≤ n) (inv : v.toArray = padded n out) :
    (put v out.size k x h).toArray = padded n (out ++ Array.replicate k x) := by
  unfold put
  split
  · subst x
    simp only [inv,padded,Array.size_append,Array.size_replicate,Array.append_assoc,
      Array.replicate_append_replicate]
    congr 2
    omega
  · exact fill_eq v out x k h inv

private theorem symbolAt (pc : PrefixCode numCodeLengthCodes) (base : BitReader b)
    (hr : PreparedWord.Fits base) (word : UInt64) (hw : word = PreparedWord.gather base hr)
    (off : Nat) (ho : off ≤ 48) (v : Nat)
    (eq : lengthKey pc (PreparedWord.keyAt word (base.pos%8+off)) = v) (hit : v ≠ 0) :
    ∃ (s : Fin numCodeLengthCodes) (hw : v%16 ≤ 8), s.val = v/16-1 ∧
      pc.decodeSymbol (cursor base hr off (by omega)) =
        .ok (s,cursor base hr (off+v%16) (by omega)) := by
  subst word
  rw [PreparedWord.keyAt_eq base hr off ho] at eq
  obtain ⟨s,w,e,d⟩ := lengthKey_sound pc _ (PreparedWord.pairAt base hr off ho) v eq hit
  exact ⟨s,w,e,by simpa [cursor,advance,Nat.add_assoc] using d⟩

private def slow {n} (pc : PrefixCode numCodeLengthCodes) (r : BitReader b)
    (v : Vector Nat n) (pos budget prev : Nat) :=
  finishArray n (scalarLoop pc n r (v.toArray.extract 0 pos) budget prev)

private theorem slow_eq {n} (pc : PrefixCode numCodeLengthCodes) (r : BitReader b)
    (v : Vector Nat n) (out : Array Nat) (budget prev : Nat) (inv : v.toArray = padded n out) :
    slow pc r v out.size budget prev = finishArray n (scalarLoop pc n r out budget prev) := by
  unfold slow
  rw [inv]
  simp [padded]

/-- Read literal and repeat fields out of a shared machine word. A zero repeat
advances through already-zero slots. An abstract long symbol or a short window
returns to the scalar parser at the original unconsumed token. -/
private def wordLoop {n} (pc : PrefixCode numCodeLengthCodes)
    (base : BitReader b) (hr : PreparedWord.Fits base) (word : UInt64)
    (hw : word = PreparedWord.gather base hr) (used : Nat) (hu : used ≤ 56)
    (v : Vector Nat n) (pos budget prev : Nat) : Except ClosedError (Vector Nat n × BitReader b) :=
  if hpos : pos < n then
    if budget = 0 then .ok (v,cursor base hr used hu)
    else if ready : used ≤ 40 then
      let raw := lengthKey pc (PreparedWord.keyAt word (base.pos%8+used))
      if hit : raw ≠ 0 then
        have decoded := symbolAt pc base hr word hw used (by omega) raw rfl hit
        have width : raw%16 ≤ 8 := by obtain ⟨_,h,_,_⟩ := decoded; exact h
        let after := used + raw%16
        let code := raw/16-1
        if code < codeLengthLiterals then
          wordLoop pc base hr word hw after
            (by dsimp [after]; omega) (v.set pos code hpos) (pos+1) (budget-1) (if code != 0 then code else prev)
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
              wordLoop pc base hr word hw last
                (by dsimp [last,after]; omega) (put v pos k (if rc.repeatsPrevious then prev else 0) fits)
                (pos+k) (budget-1) prev
            else .error (ClosedError.invalidHuffman "a repeat run would extend past the end of the alphabet")
      else slow pc (cursor base hr used hu) v pos budget prev
    else
      let cur := cursor base hr used hu
      if room : PreparedWord.Fits cur then
        wordLoop pc cur room (PreparedWord.gather cur room) rfl 0 (by decide) v pos budget prev
      else slow pc cur v pos budget prev
  else .ok (v,cursor base hr used hu)
termination_by (budget, if used ≤ 40 then 0 else 1)
decreasing_by all_goals simp_wf <;> first | (apply Prod.Lex.left; omega) | (apply Prod.Lex.right; simp [show ¬used ≤ 40 by omega])

/-- At every live word offset, the output equals the scalar prefix padded with zeros. -/
theorem wordLoop_eq {n} (pc : PrefixCode numCodeLengthCodes)
    (base : BitReader b) (hr : PreparedWord.Fits base) (word : UInt64)
    (hw : word = PreparedWord.gather base hr) (used : Nat) (hu : used ≤ 56)
    (v : Vector Nat n) (out : Array Nat) (budget prev : Nat) (inv : v.toArray = padded n out) :
    wordLoop pc base hr word hw used hu v out.size budget prev =
      finishArray n (scalarLoop pc n (cursor base hr used hu) out budget prev) := by
  rw [wordLoop]
  split
  next hp =>
    split
    next hz => rw [scalarLoop]; simp only [hp,dite_true,hz,ite_true,seal_ok v out _ inv]
    next hz =>
      split
      next ready =>
        dsimp only
        split
        next hit =>
          obtain ⟨s,width,val,dec⟩ := symbolAt pc base hr word hw used (by omega) _ rfl hit
          rw [scalarLoop]
          simp only [hp,dite_true,hz,ite_false,dec,bind,Except.bind,val]
          split
          next lit =>
            simpa only [Array.size_push,cursor,advance,UInt8.toNat_ofNatLT] using
              wordLoop_eq pc base hr word hw _ _ _ (out.push _) (budget-1) _
                (write_eq v out _ hp inv)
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
                  wordLoop_eq pc base hr word hw _ _ _ (out ++ Array.replicate _ _) (budget-1) prev
                    (put_eq v out _ _ fits inv)
              next bad => rfl
        next miss => exact slow_eq pc _ v out budget prev inv
      next spent =>
        dsimp only
        split
        · exact wordLoop_eq pc _ _ _ rfl 0 (by decide) v out budget prev inv
        · exact slow_eq pc _ v out budget prev inv
  next done => rw [scalarLoop]; simp only [done,dite_false,seal_ok v out _ inv]
termination_by (budget, if used ≤ 40 then 0 else 1)
decreasing_by all_goals simp_wf <;> first | (apply Prod.Lex.left; omega) | (apply Prod.Lex.right; simp [show ¬used ≤ 40 by omega])

private def originalBody (pc : PrefixCode numCodeLengthCodes) (n : Nat)
    (r : BitReader b) (budget : Nat) :=
  finishArray n (scalarLoop pc n r #[] budget defaultCodeLength)

/-- The public VP8L alphabet fits in 2328 entries. Larger abstract callers use
the reference-compatible scalar path without a speculative output allocation. -/
private def body (pc : PrefixCode numCodeLengthCodes) (n : Nat) (r : BitReader b) (budget : Nat) :=
  if h : PreparedWord.Fits r ∧ n ≤ numLiteralCodes + numLengthCodes + 2 ^ maxCacheBits then
    wordLoop pc r h.1 (PreparedWord.gather r h.1) rfl 0 (by decide)
      (Vector.replicate n 0) 0 budget defaultCodeLength
  else originalBody pc n r budget

private theorem body_eq : @body b = @originalBody b := by
  funext pc n r budget
  unfold body
  split
  · exact wordLoop_eq pc r _ _ rfl 0 (by decide) (Vector.replicate n 0) #[] budget defaultCodeLength (by simp [padded])
  · rfl

@[specialize] private def readWith
    (bits : BitReader b → Nat → Except ClosedError (UInt32 × BitReader b))
    (body : PrefixCode numCodeLengthCodes → (n : Nat) → BitReader b → Nat →
      Except ClosedError (Vector Nat n × BitReader b)) (clc : PrefixCode numCodeLengthCodes) (numSymbols : Nat) (r : BitReader b) :
    Except ClosedError (Vector Nat numSymbols × BitReader b) := do
  let (useMax, r) ← bits r 1
  let (budget, r) ←
    if useMax == 1 then do
      let (widthField, r) ← bits r 3
      let (rawMax, r) ← bits r (2 + 2 * widthField.toNat)
      let maxSymbol := 2 + rawMax.toNat
      if maxSymbol > numSymbols then
        throw (ClosedError.invalidHuffman
          s!"max_symbol {maxSymbol} exceeds the {numSymbols}-symbol alphabet")
      else
        pure ((maxSymbol, r) : Nat × BitReader b)
    else
      pure ((numSymbols, r) : Nat × BitReader b)
  body clc numSymbols r budget

def readLengths (pc : PrefixCode numCodeLengthCodes) (n : Nat) (r : BitReader b) :=
  readWith SmallBits.read body pc n r

theorem readLengths_eq (pc : PrefixCode numCodeLengthCodes) (n : Nat) (r : BitReader b) :
    readLengths pc n r = LeanWebP.CodeLengths.readLengths pc n r := by
  have bits : @SmallBits.read b = BitReader.readBits := funext fun r => funext (SmallBits.read_eq r)
  unfold readLengths
  rw [body_eq,bits]
  rfl'

end LeanWebP.Fast.LengthReservoir
