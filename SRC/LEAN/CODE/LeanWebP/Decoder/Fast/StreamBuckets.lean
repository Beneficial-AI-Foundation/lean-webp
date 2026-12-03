import CODE.LeanWebP.Decoder.Fast.FusedBuilder

namespace LeanWebP.Fast.StreamBuckets
open FusedBuilder

/-- Append symbol positions in their original order. Only an occupied bucket grows. -/
private def positiveRun (bs : Buckets n) (p x : Nat) (hx : x < lengthSlots) :
    (k : Nat) → p+k ≤ n → Buckets n
  | 0, _ => bs
  | k+1,h => positiveRun (appendSymbol bs x hx ⟨p,by omega⟩) (p+1) x hx k (by omega)

private def appendRange (a : Array (Fin n)) (p : Nat) :
    (k : Nat) → p+k≤n → Array (Fin n)
  | 0,_ => a
  | k+1,h => appendRange (a.push ⟨p,by omega⟩) (p+1) k (by omega)

private theorem positiveRun_eq (bs : Buckets n) (p x : Nat) (hx : x<lengthSlots)
    (k : Nat) (h : p+k≤n) :
    positiveRun bs p x hx k h = bs.set x (appendRange bs[x] p k h) hx := by
  induction k generalizing p bs with
  | zero => simp [positiveRun,appendRange]
  | succ k ih =>
    rw [positiveRun,ih]
    simp [appendSymbol_eq,appendRange]

/-- Detach the selected bucket for the whole positive repeat. Zero runs only advance the cursor. -/
@[inline] def run (bs : Buckets n) (p k x : Nat) (hx : x < lengthSlots) (h : p+k ≤ n) :=
  if x = 0 then bs else
    let (a,rest) := bs.swapAt x #[] hx
    rest.set x (appendRange a p k h) hx

theorem run_eq (bs : Buckets n) (p k x : Nat) (hx : x<lengthSlots) (h : p+k≤n) :
    run bs p k x hx h = if x=0 then bs else positiveRun bs p x hx k h := by
  unfold run
  split
  · rfl
  · rw [positiveRun_eq]
    apply Vector.ext
    intro i hi
    by_cases e : x=i
    · subst i; simp [Vector.swapAt,Array.swapAt]
    · simp [Vector.swapAt,Array.swapAt,Vector.getElem_set_ne,e]
      exact Array.getElem_set_ne (by simpa) (by simpa) e

@[inline] def zerosAfter (z k x : Nat) := if x = 0 then z+k else z

/-- For every completion of the decoded prefix, scanning from the start or
resuming from the accumulated buckets gives the same descriptor state. -/
def Agrees (out : Array Nat) (z : Nat) (bs : Buckets n) : Prop :=
  ∀ (v : Vector Nat n), (∀ i (hi : i<out.size) (hv : i<n), v[i] = out[i]) →
    scan v 0 0 (Vector.replicate lengthSlots #[]) = scan v out.size z bs

theorem initial : Agrees (#[] : Array Nat) 0 (Vector.replicate lengthSlots (#[] : Array (Fin n))) := by
  intro v _; rfl

private theorem scan_run (v : Vector Nat n) (p k x z : Nat) (bs : Buckets n)
    (hx : x<lengthSlots) (h : p+k≤n)
    (same : ∀ i (hi : i<n), p≤i → i<p+k → v[i]=x) :
    scan v p z bs = scan v (p+k) (zerosAfter z k x) (run bs p k x hx h) := by
  induction k generalizing p z bs with
  | zero => simp [run_eq,positiveRun,zerosAfter]
  | succ k ih =>
    have hp : p<n := by omega
    rw [scan, dite_eq_left hp, same p hp (by omega) (by omega)]
    have tail : ∀ i (hi : i<n), p+1≤i → i<p+1+k → v[i]=x :=
      fun i hi lo up => same i hi (by omega) (by omega)
    by_cases hz : x=0
    · subst x
      have tt := ih (p+1) (z+1) bs (by omega) tail
      rw [run_eq] at tt
      rw [run_eq]
      simpa [zerosAfter,Nat.add_assoc,Nat.add_comm,Nat.add_left_comm] using tt
    · have tt := ih (p+1) z (appendSymbol bs x hx ⟨p,hp⟩) (by omega) tail
      rw [run_eq] at tt
      rw [run_eq]
      simpa [hz,hx,zerosAfter,positiveRun,Nat.add_assoc,Nat.add_comm,Nat.add_left_comm] using tt

theorem extend (out : Array Nat) (z : Nat) (bs : Buckets n) (k x : Nat)
    (hx : x<lengthSlots) (h : out.size+k≤n) (inv : Agrees out z bs) :
    Agrees (out ++ Array.replicate k x) (zerosAfter z k x) (run bs out.size k x hx h) := by
  intro v matchesPrefix
  have old : ∀ i (hi : i<out.size) (hv : i<n), v[i]=out[i] := by
    intro i hi hv
    have e := matchesPrefix i (by simp; omega) hv
    simpa [Array.getElem_append_left hi] using e
  rw [inv v old]
  simp only [Array.size_append,Array.size_replicate]
  apply scan_run
  intro i hi lo up
  have e := matchesPrefix i (by simp; omega) hi
  simpa only [Array.getElem_append_right lo,Array.getElem_replicate] using e

theorem literal (out : Array Nat) (z : Nat) (bs : Buckets n) (x : Nat)
    (hx : x<lengthSlots) (h : out.size<n) (inv : Agrees out z bs) :
    Agrees (out.push x) (zerosAfter z 1 x) (run bs out.size 1 x hx (by omega)) := by
  simpa using extend out z bs 1 x hx (by omega) inv

theorem finish_agrees (out : Array Nat) (z : Nat) (bs : Buckets n) (h : out.size≤n)
    (inv : Agrees out z bs) :
    finish (z+(n-out.size)) bs =
      FusedBuilder.build (⟨out ++ Array.replicate (n-out.size) 0,by simp; omega⟩ : Vector Nat n) := by
  apply finish_of_scan
  let v : Vector Nat n := ⟨out ++ Array.replicate (n-out.size) 0,by simp; omega⟩
  have old : ∀ i (hi : i<out.size) (hv : i<n), v[i]=out[i] := by
    intro i hi hv
    change (out ++ _)[i]'_ = out[i]
    rw [Array.getElem_append_left hi]
  change scan v 0 0 _ = _
  rw [inv v old]
  have same : ∀ i (hi : i<n), out.size≤i → i<out.size+(n-out.size) → v[i]=0 := by
    intro i hi lo _
    change (out ++ _)[i]'_ = 0
    rw [Array.getElem_append_right lo,Array.getElem_replicate]
  rw [scan_run v out.size (n-out.size) 0 z bs (by decide) (by omega) same]
  simp only [zerosAfter,run_eq,ite_true,Nat.add_sub_of_le h]
  rw [scan]; simp

end LeanWebP.Fast.StreamBuckets
