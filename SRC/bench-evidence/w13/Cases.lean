import LeanWebP
import LeanWebP.Decoder.Fast.FusedBuilder
open LeanWebP

#print axioms Fast.FusedBuilder.build_eq_ref
#print axioms Fast.PrefixCode.build_eq_ref
#print axioms Fast.CodeLengths.readPrefixCode_eq_ref
#print axioms LeanWebP.decode_eq_ref

private inductive Seen where
  | invalid (e : DecodeError)
  | single (sym : Nat)
  | canonical (counts symbols : Array Nat)
  deriving DecidableEq, Repr

private def observe {n} (r : Except ClosedError (PrefixCode n)) : Seen :=
  match r with
  | .error e => .invalid e.val
  | .ok (.single s) => .single s.val
  | .ok (.canonical c sy _) => .canonical c.toArray (sy.map Fin.val)

private def direct (xs : Array Nat) := observe (Fast.PrefixCode.build xs.toVector)
private def agrees (xs : Array Nat) := direct xs == observe (PrefixCode.build xs.toVector)
private def invalid (why : String) := Seen.invalid (.invalidHuffman why)

#guard direct #[] == invalid "no symbol is assigned a code"
#guard direct #[0,0] == invalid "no symbol is assigned a code"
#guard direct #[1,1,1,16] == invalid "a code length exceeds the maximum of 15"
#guard direct #[16,1,1,1,99] == invalid "a code length exceeds the maximum of 15"
#guard direct #[1,1,1] == invalid "over-subscribed at length 1: 3 codes need more space than the 2 available"
#guard direct #[1,2,2,0,2] == invalid "over-subscribed at length 2: 3 codes need more space than the 2 available"
#guard direct #[3,0,3] == invalid "incomplete code: the length assignment does not saturate the code space"
#guard direct #[0,15,0] == .single 1
#guard direct #[3,1,0,3,2] == .canonical #[1,1,1,2,0,0,0,0,0,0,0,0,0,0,0,0] #[1,4,0,3]
#guard direct ((Array.replicate 2326 0) ++ #[1,1]) ==
  .canonical #[2326,2,0,0,0,0,0,0,0,0,0,0,0,0,0,0] #[2326,2327]
#guard agrees (Array.replicate 256 8)

-- Enumerate all 9,331 vectors of lengths 0..5 over {0,1,2,3,15,16}.
private def allShort (left : Nat) (v : Array Nat) : Bool :=
  match left with
  | 0 => agrees v
  | k+1 => agrees v && [0,1,2,3,15,16].all (fun x => allShort k (v.push x))
#guard allShort 5 #[]
