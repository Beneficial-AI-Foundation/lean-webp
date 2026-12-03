import CODE.LeanWebP.Decoder.Fast.Pixels

namespace LeanWebP.Fast.DeferredCache
open LeanWebP.Spec

/-- Exact reference cache: committed slots followed by every pending pixel in raster order. -/
def pending {n cs} (c : ColorCache cs) (v : Vector UInt32 n) (mark pos : Nat)
    (hm : mark ≤ pos) (hp : pos ≤ n) :=
  LeanWebP.Pixels.insertRun c v mark (pos-mark) (by omega)

private theorem fold_bits {n cs} (c : ColorCache cs) (v : Vector UInt32 n) (p k : Nat)
    (he : p+k ≤ n) : (LeanWebP.Pixels.insertRun c v p k he).bits = c.bits := by
  induction k generalizing c p with
  | zero => rfl
  | succ k ih =>
    rw [LeanWebP.Pixels.insertRun, ih]
    unfold LeanWebP.ColorCache.insert
    split <;> rfl

private theorem fold_append {n cs} (c : ColorCache cs) (v : Vector UInt32 n) (s a b : Nat)
    (he : s+(a+b) ≤ n) :
    LeanWebP.Pixels.insertRun c v s (a+b) he =
    LeanWebP.Pixels.insertRun (LeanWebP.Pixels.insertRun c v s a (by omega)) v (s+a) b (by omega) := by
  induction a generalizing s c with
  | zero => simp [LeanWebP.Pixels.insertRun]
  | succ a ih =>
    simp only [Nat.succ_add, LeanWebP.Pixels.insertRun]
    simpa only [Nat.add_assoc, Nat.add_comm 1, Nat.add_right_comm] using
      ih (c.insert v[s]) (s+1) (by omega)

private theorem pending_split {n cs} (c : ColorCache cs) (v : Vector UInt32 n) (s p k : Nat)
    (hs : s ≤ p) (he : p+k ≤ n) :
    pending c v s (p+k) (by omega) he =
    LeanWebP.Pixels.insertRun (pending c v s p hs (by omega)) v p k he := by
  have h := fold_append c v s (p-s) k (by omega)
  simpa only [show s+(p-s) = p by omega, pending, show p+k-s = p-s+k by omega] using h

private theorem fold_congr {n cs} (c : ColorCache cs) (v u : Vector UInt32 n) (s k : Nat)
    (he : s+k ≤ n) (same : ∀ i (hi : i < n), s ≤ i → i < s+k → v[i] = u[i]) :
    LeanWebP.Pixels.insertRun c v s k he = LeanWebP.Pixels.insertRun c u s k he := by
  induction k generalizing s c with
  | zero => rfl
  | succ k ih =>
    simp only [LeanWebP.Pixels.insertRun, same s (by omega) (by omega) (by omega)]
    exact ih _ _ (by omega) (fun i hi lo lt => same i hi (by omega) (by omega))

private theorem pending_put {n cs} (c : ColorCache cs) (v : Vector UInt32 n) (s p : Nat)
    (hs : s ≤ p) (hp : p < n) (px : UInt32) :
    pending c (v.set p px) s (p+1) (by omega) (by omega) = (pending c v s p hs (by omega)).insert px := by
  rw [pending_split c _ s p 1 hs, LeanWebP.Pixels.insertRun, LeanWebP.Pixels.insertRun]
  simp only [Vector.getElem_set_self]
  congr 1
  apply fold_congr
  intro i hi lo lt
  simp [show p ≠ i by omega]

private theorem copy_before {n} (v : Vector UInt32 n) (p d : Nat) (hd : 0 < d) (hb : d ≤ p)
    (k : Nat) (he : p+k ≤ n) (i : Nat) (hi : i < p) :
    (Lz77.copyRun v p d hd hb k he)[i]'(by omega) = v[i] := by
  induction k generalizing p v with
  | zero => rfl
  | succ k ih =>
    rw [Lz77.copyRun, ih]
    · simp [show p ≠ i by omega]
    · omega

private theorem pending_copy {n cs} (c : ColorCache cs) (v : Vector UInt32 n) (s p d : Nat)
    (hs : s ≤ p) (hd : 0 < d) (hb : d ≤ p) (k : Nat) (he : p+k ≤ n) :
    let out := Lz77.copyRun v p d hd hb k he
    pending c out s (p+k) (by omega) he =
    LeanWebP.Pixels.insertRun (pending c v s p hs (by omega)) out p k he := by
  dsimp only
  rw [pending_split c _ s p k hs]
  congr 1
  apply fold_congr
  intro i hi lo lt
  exact copy_before v p d hd hb k he i (by omega)

/-- Check at most eight pending pixels, newest first. -/
abbrev limit : Nat := 8

def search {n} (v : Vector UInt32 n) (bits key : Nat) (p : Nat) (hp : p ≤ n) :
    (k : Nat) → k ≤ p → Option UInt32
  | 0, _ => none
  | k+1, hk =>
    let px := v[p-1]'(by omega)
    if Fast.ColorCache.hashKey px bits = key then some px
    else search v bits key (p-1) (by omega) k (by omega)

private theorem lookup_insert {cs} (c : ColorCache cs) (px : UInt32) (key : Nat) (hk : key < cs) :
    (c.insert px).lookup key hk =
    if Fast.ColorCache.hashKey px c.bits = key then px else c.lookup key hk := by
  have hz : cs ≠ 0 := by omega
  simp only [LeanWebP.ColorCache.insert, LeanWebP.ColorCache.lookup, hz, dite_false,
    Fast.ColorCache.hashKey_eq_ref, Vector.getElem_set]

theorem search_sound {n cs} (c : ColorCache cs) (v : Vector UInt32 n) (key : Nat) (hk : key < cs)
    (s p k : Nat) (hs : s ≤ p) (hp : p ≤ n) (hbound : k ≤ p-s) (px : UInt32)
    (hit : search v c.bits key p hp k (by omega) = some px) :
    (pending c v s p hs hp).lookup key hk = px := by
  induction k generalizing p with
  | zero => simp [search] at hit
  | succ k ih =>
    have prev : p-1+1 = p := by omega
    have parts := pending_split c v s (p-1) 1 (by omega) (by omega)
    simp only [prev] at parts
    rw [parts, LeanWebP.Pixels.insertRun, LeanWebP.Pixels.insertRun, lookup_insert]
    simp only [pending, fold_bits]
    rw [search] at hit
    split at hit <;> rename_i found
    · simpa [found] using hit
    · simp only [found, ite_false]
      exact ih (p-1) (by omega) (by omega) (by omega) hit

/-- The marker and committed cache are the only extra state retained across tokens.
A cache reference that misses the small search commits all older pending pixels. -/
def loop {b : ByteArray} {n cacheSize : Nat} (width : Nat) (codes : GroupCodes cacheSize)
    (r : BitReader b) (pixels : Vector UInt32 n) (cache : ColorCache cacheSize)
    (mark pos : Nat) (hm : mark ≤ pos) (hn : pos ≤ n) :
    Except ClosedError (Vector UInt32 n × BitReader b) :=
  if hdone : n ≤ pos then .ok (pixels, r)
  else
    have hpos : pos < n := by omega
    match codes.green.decodeSymbol r with
    | .error e => .error e
    | .ok (greenSym, r₁) =>
        match classifyGreen greenSym with
        | .literal green =>
            match codes.red.decodeSymbol r₁ with
            | .error e => .error e
            | .ok (red, r₂) =>
                match codes.blue.decodeSymbol r₂ with
                | .error e => .error e
                | .ok (blue, r₃) =>
                    match codes.alpha.decodeSymbol r₃ with
                    | .error e => .error e
                    | .ok (alpha, r₄) =>
                        let argb :=
                          (UInt32.ofNat alpha.val <<< 24) |||
                          (UInt32.ofNat red.val <<< 16) |||
                          (green <<< 8) |||
                          UInt32.ofNat blue.val
                        loop width codes r₄ (pixels.set pos argb hpos) cache mark (pos+1) (by omega) (by omega)
        | .cacheRef key hkey =>
            let k := min limit (pos-mark)
            match search pixels cache.bits key pos hn k (by dsimp [k]; omega) with
            | some argb =>
              loop width codes r₁ (pixels.set pos argb hpos) cache mark (pos+1) (by omega) (by omega)
            | none =>
              let flushed := RunSlots.insertRun cache pixels mark (pos-mark) (by omega)
              let argb := flushed.lookup key hkey
              loop width codes r₁ (pixels.set pos argb hpos) flushed pos (pos+1) (by omega) (by omega)
        | .lengthCode sym hsym =>
            have hdistAlphabet : sym < numDistanceCodes :=
              Nat.lt_of_lt_of_le hsym (by decide)
            match Lz77.prefixValue sym hdistAlphabet r₁ with
            | .error e => .error e
            | .ok (len, r₂) =>
                match codes.dist.decodeSymbol r₂ with
                | .error e => .error e
                | .ok (distSym, r₃) =>
                    match Lz77.prefixValue distSym.val distSym.isLt r₃ with
                    | .error e => .error e
                    | .ok (planeCode, r₄) =>
                        let dist :=
                          Lz77.planeCodeToDistance width planeCode.val planeCode.property
                        if hback : dist ≤ pos then
                          if hend : pos + len.val ≤ n then
                            have hd : 0 < dist :=
                              Lz77.planeCodeToDistance_pos width planeCode.val planeCode.property
                            let copied := WordCopy.copy pixels pos dist hd hback len.val hend
                            have hlen : 0 < len.val := len.property
                            loop width codes r₄ copied cache mark (pos+len.val) (by omega) hend
                          else
                            .error (ClosedError.invalidReference
                              "a backward reference would copy past the end of the image")
                        else
                          .error (ClosedError.invalidReference
                            "a backward reference points before the start of the image")
termination_by n - pos
decreasing_by all_goals omega

/-- Bisimulation holds for every starting vector, committed cache, marker and cursor,
including stale slots whose contents hash to a different key. -/
theorem loop_eq_ref {b : ByteArray} {n cs : Nat} (width : Nat) (sel : CodeSelector cs)
    (codes : GroupCodes cs) (selected : ∀ i, sel.codesFor width i = some codes)
    (r : BitReader b) (v : Vector UInt32 n) (base eager : ColorCache cs)
    (mark pos : Nat) (hm : mark ≤ pos) (hn : pos ≤ n)
    (inv : pending base v mark pos hm hn = eager) :
    loop width codes r v base mark pos hm hn =
    LeanWebP.Pixels.decodePixels width sel r v eager pos := by
  subst eager
  rw [loop, LeanWebP.Pixels.decodePixels]
  split
  · rfl
  · simp only [selected]
    cases hg : codes.green.decodeSymbol r with
    | error e => rfl
    | ok gr =>
      obtain ⟨g, rr⟩ := gr
      simp only
      cases hc : classifyGreen g with
      | literal green =>
        simp only
        cases hr : codes.red.decodeSymbol rr with
        | error e => rfl
        | ok redR =>
          obtain ⟨red,r2⟩ := redR
          simp only
          cases hb : codes.blue.decodeSymbol r2 with
          | error e => rfl
          | ok blueR =>
            obtain ⟨blue,r3⟩ := blueR
            simp only
            cases ha : codes.alpha.decodeSymbol r3 with
            | error e => rfl
            | ok alphaR =>
              obtain ⟨alpha,r4⟩ := alphaR
              simp only
              apply loop_eq_ref width sel codes selected
              exact pending_put .. 
      | cacheRef key hkey =>
        simp only
        split
        next px found =>
          have val := search_sound base v key hkey mark pos (min limit (pos-mark))
            hm hn (Nat.min_le_right ..) px found
          rw [← val]
          apply loop_eq_ref width sel codes selected
          exact pending_put ..
        next =>
          rw [RunSlots.insertRun_eq_ref]
          change loop _ _ _ (v.set pos ((pending base v mark pos hm hn).lookup key hkey))
              (pending base v mark pos hm hn) pos (pos+1) _ _ = _
          apply loop_eq_ref width sel codes selected
          simpa only [pending, Nat.sub_self, LeanWebP.Pixels.insertRun] using
            pending_put (pending base v mark pos hm hn) v pos pos (Nat.le_refl _) (by omega)
              ((pending base v mark pos hm hn).lookup key hkey)
      | lengthCode sym hsym =>
        simp only
        cases hl : Lz77.prefixValue sym (Nat.lt_of_lt_of_le hsym (by decide)) rr with
        | error e => rfl
        | ok lenR =>
          obtain ⟨len,r2⟩ := lenR
          simp only
          cases hd : codes.dist.decodeSymbol r2 with
          | error e => rfl
          | ok distR =>
            obtain ⟨distSym,r3⟩ := distR
            simp only
            cases hv : Lz77.prefixValue distSym.val distSym.isLt r3 with
            | error e => rfl
            | ok planeR =>
              obtain ⟨plane,r4⟩ := planeR
              simp only
              repeat' first | rfl | (rw [WordCopy.copy_eq]; apply loop_eq_ref width sel codes selected; exact pending_copy ..) | split
termination_by n-pos
decreasing_by all_goals omega

end LeanWebP.Fast.DeferredCache
