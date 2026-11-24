import LeanWebP.Decoder.Fast.MultiLookup
import LeanWebP.Decoder.WideSymbol

/-! A prepared token can commit a literal or a cache reference without building
intermediate readers. A miss resumes at the first undecoded channel.
Only a completed token changes the output, cache and logical bit offset. -/
namespace LeanWebP.Fast.PreparedKernel

open LeanWebP.Spec LeanWebP.Lookup8 LeanWebP.PreparedWord LeanWebP.Fast.MultiLookup
variable {b : ByteArray}

private def cursor (r : BitReader b) (hr : Fits r) (off : Nat) (ho : off ≤ 56) :=
  advance r off (by have := PreparedWord.room hr; omega)

private theorem symbolAt {n} (pc : PrefixCode n) (table : Option (Table pc))
    (base : BitReader b) (room : Fits base) (word : UInt64) (hw : word = gather base room)
    (off : Nat) (ho : off ≤ 48)
    (v : Nat) (eq : entry pc table (keyAt word (base.pos%8 + off)) = v) (valid : v ≠ 65535)
    (bound : off + v%16 ≤ 56) :
    ∃ s : Fin n, s.val = v/16 ∧
      pc.decodeSymbol (cursor base room off (by omega)) =
        .ok (s, cursor base room (off + v%16) bound) := by
  subst word
  rw [PreparedWord.keyAt_eq base room off ho] at eq
  obtain ⟨s, _, hv, hs⟩ := entry_sound pc table _ (pairAt base room off ho) v eq valid
  exact ⟨s,hv,by simpa [cursor, advance, Nat.add_assoc] using hs⟩

/-- The witness is erased. Both successful token kinds write one pixel and perform
the same chronological cache insertion. -/
private def Writes {cs} (g : GroupCodes cs) (cache : ColorCache cs)
    (before after : BitReader b) (pixel : UInt32) : Prop :=
  (∃ green red blue alpha r1 r2 r3,
    g.green.decodeSymbol before = .ok (green,r1) ∧
    classifyGreen green = .literal (UInt32.ofNat green.val) ∧
    g.red.decodeSymbol r1 = .ok (red,r2) ∧
    g.blue.decodeSymbol r2 = .ok (blue,r3) ∧
    g.alpha.decodeSymbol r3 = .ok (alpha,after) ∧
    pixel = (UInt32.ofNat alpha.val <<< 24 ||| UInt32.ofNat red.val <<< 16 |||
      UInt32.ofNat green.val <<< 8 ||| UInt32.ofNat blue.val)) ∨
  (∃ green key, ∃ (hk : key < cs), g.green.decodeSymbol before = .ok (green,after) ∧
    classifyGreen green = .cacheRef key hk ∧ pixel = cache.lookup key hk)

/-- The first undecoded channel and literal components already consumed. -/
private inductive Stage where
  | green
  | red (g : UInt32)
  | blue (g : UInt32) (r : Nat)
  | alpha (g : UInt32) (r b : Nat)
  | run (sym : Nat) (hs : sym < numLengthCodes)

private def Matched {cs} (g : GroupCodes cs) (start cur : BitReader b) : Stage → Prop
  | .green => cur = start
  | .red v => ∃ s, g.green.decodeSymbol start = .ok (s,cur) ∧ classifyGreen s = .literal v
  | .blue v r => ∃ s a rr, g.green.decodeSymbol start = .ok (s,rr) ∧
      classifyGreen s = .literal v ∧ g.red.decodeSymbol rr = .ok (a,cur) ∧ a.val = r
  | .alpha v r b => ∃ s a z rr rb, g.green.decodeSymbol start = .ok (s,rr) ∧
      classifyGreen s = .literal v ∧ g.red.decodeSymbol rr = .ok (a,rb) ∧ a.val = r ∧
      g.blue.decodeSymbol rb = .ok (z,cur) ∧ z.val = b
  | .run sym hs => ∃ s, g.green.decodeSymbol start = .ok (s,cur) ∧ classifyGreen s = .lengthCode sym hs

@[inline] private def withToken {cs} {α : Type} (g : PreparedGroup cs) (cache : ColorCache cs)
    (base : BitReader b) (room : Fits base) (word : UInt64) (hw : word = gather base room)
    (off : Nat) (hoff : off ≤ 24) (miss : (atBit : Nat) → (ha : atBit ≤ 48) → (stage : Stage) →
      Matched g.codes (cursor base room off (by omega)) (cursor base room atBit (by omega)) stage → α)
    (hit : (pixel : UInt32) → (off' : Nat) → (h : off' ≤ 56) →
      Writes g.codes cache (cursor base room off (by omega)) (cursor base room off' h) pixel → α) : α :=
  let align := base.pos%8
  let green := entry g.codes.green g.tables.green (keyAt word (align+off))
  if valid : green ≠ 65535 then
    have wg : green%16 ≤ 8 := entry_width _ _ _ valid
    let o1 := off+green%16
    have h1 : o1 ≤ 32 := by dsimp [o1]; omega
    if lit : green < 4096 then
      let red := entry g.codes.red g.tables.red (keyAt word (align+o1))
      if vr : red ≠ 65535 then
        have wr : red%16 ≤ 8 := entry_width _ _ _ vr
        let o2 := o1+red%16
        have h2 : o2 ≤ 40 := by dsimp [o2]; omega
        let blue := entry g.codes.blue g.tables.blue (keyAt word (align+o2))
        if vb : blue ≠ 65535 then
          have wb : blue%16 ≤ 8 := entry_width _ _ _ vb
          let o3 := o2+blue%16
          have h3 : o3 ≤ 48 := by dsimp [o3]; omega
          let alpha := entry g.codes.alpha g.tables.alpha (keyAt word (align+o3))
          if va : alpha ≠ 65535 then
            have wa : alpha%16 ≤ 8 := entry_width _ _ _ va
            let o4 := o3+alpha%16
            have h4 : o4 ≤ 56 := by dsimp [o4]; omega
            let pixel := UInt32.ofNat (alpha/16) <<< 24 ||| UInt32.ofNat (red/16) <<< 16 |||
              UInt32.ofNat (green/16) <<< 8 ||| UInt32.ofNat (blue/16)
            hit pixel o4 h4 (by
              obtain ⟨gs,gv,ge⟩ := symbolAt g.codes.green g.tables.green base room word hw off (by omega) green rfl valid (by omega)
              obtain ⟨rs,rv,re⟩ := symbolAt g.codes.red g.tables.red base room word hw o1 (by omega) red rfl vr (by omega)
              obtain ⟨bs,bv,be⟩ := symbolAt g.codes.blue g.tables.blue base room word hw o2 (by omega) blue rfl vb (by omega)
              obtain ⟨asym,av,ae⟩ := symbolAt g.codes.alpha g.tables.alpha base room word hw o3 h3 alpha rfl va h4
              exact Or.inl ⟨gs,rs,bs,asym,_,_,_,ge,by simp [classifyGreen,show gs.val < numLiteralCodes by change gs.val < 256; omega],re,be,ae,by simp [pixel,gv,rv,bv,av]⟩)
          else miss o3 h3 (.alpha (UInt32.ofNat (green/16)) (red/16) (blue/16)) (by
            obtain ⟨gs,gv,ge⟩ := symbolAt g.codes.green g.tables.green base room word hw off (by omega) green rfl valid (by omega)
            obtain ⟨rs,rv,re⟩ := symbolAt g.codes.red g.tables.red base room word hw o1 (by omega) red rfl vr (by omega)
            obtain ⟨bs,bv,be⟩ := symbolAt g.codes.blue g.tables.blue base room word hw o2 (by omega) blue rfl vb (by omega)
            exact ⟨gs,rs,bs,_,_,ge,by simp [classifyGreen,gv,show green/16 < numLiteralCodes by change green/16 < 256; omega],re,rv,be,bv⟩)
        else miss o2 (by omega) (.blue (UInt32.ofNat (green/16)) (red/16)) (by
          obtain ⟨gs,gv,ge⟩ := symbolAt g.codes.green g.tables.green base room word hw off (by omega) green rfl valid (by omega)
          obtain ⟨rs,rv,re⟩ := symbolAt g.codes.red g.tables.red base room word hw o1 (by omega) red rfl vr (by omega)
          exact ⟨gs,rs,_,ge,by simp [classifyGreen,gv,show green/16 < numLiteralCodes by change green/16 < 256; omega],re,rv⟩)
      else miss o1 (by omega) (.red (UInt32.ofNat (green/16))) (by
        obtain ⟨gs,gv,ge⟩ := symbolAt g.codes.green g.tables.green base room word hw off (by omega) green rfl valid (by omega)
        exact ⟨gs,ge,by simp [classifyGreen,gv,show green/16 < numLiteralCodes by change green/16 < 256; omega]⟩)
    else if code : cacheCodeBase ≤ green/16 then
      have proof := symbolAt g.codes.green g.tables.green base room word hw off (by omega) green rfl valid (by omega)
      have keyBound : green/16-cacheCodeBase < cs := by
        obtain ⟨s,hs,_⟩ := proof
        have h := s.isLt
        simp only [greenAlphabetSize] at h
        omega
      let pixel := cache.lookup (green/16-cacheCodeBase) keyBound
      hit pixel o1 (by omega) (by
        obtain ⟨s,hs,he⟩ := proof
        have h0 : ¬s.val < numLiteralCodes := by change ¬s.val < 256; omega
        exact Or.inr ⟨s,_,keyBound,he,by simp [classifyGreen,hs,show ¬green/16 < numLiteralCodes by simpa [hs] using h0,Nat.not_lt_of_ge code],rfl⟩)
    else
      have bounds : green/16 - numLiteralCodes < numLengthCodes := by
        simp only [cacheCodeBase,numLiteralCodes,numLengthCodes] at *; omega
      miss o1 (by omega) (.run _ bounds) (by
        obtain ⟨gs,gv,ge⟩ := symbolAt g.codes.green g.tables.green base room word hw off (by omega) green rfl valid (by omega)
        have hl : ¬ gs.val < numLiteralCodes := by change ¬gs.val < 256; omega
        exact ⟨gs,ge,by simp [classifyGreen,gv,show ¬ green / 16 < numLiteralCodes by change ¬ green / 16 < 256; omega,Nat.lt_of_not_ge code]⟩)
  else miss off (by omega) .green rfl

private theorem withToken_spec {cs} {α : Type} (g : PreparedGroup cs) (cache : ColorCache cs)
    (base : BitReader b) (room : Fits base) (word : UInt64) (hw : word = gather base room)
    (off : Nat) (hoff : off ≤ 24) (miss : (atBit : Nat) → (ha : atBit ≤ 48) → (stage : Stage) →
      Matched g.codes (cursor base room off (by omega)) (cursor base room atBit (by omega)) stage → α) (hit) (P : α → Prop)
    (hm : ∀ k hk stage ok, P (miss k hk stage ok)) (hh : ∀ px k hk sound, P (hit px k hk sound)) :
    P (withToken g cache base room word hw off hoff miss hit) := by
  unfold withToken
  dsimp only
  repeat' split
  all_goals first | apply hh | apply hm

private abbrev Reader (b : ByteArray) := {n : Nat} → (pc : PrefixCode n) → Option (Table pc) →
  BitReader b → Except ClosedError (Fin n × BitReader b)

@[inline] private def coldWith {n cs} (read : Reader b)
    (first : {m : Nat} → (pc : PrefixCode m) → Option (Table pc) → Except ClosedError (Fin m × BitReader b))
    (width : Nat) (group : PreparedGroup cs) (cur : BitReader b) (stage : Stage)
    (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) (hp : pos < n)
    (next : BitReader b → Vector UInt32 n → ColorCache cs → (j : Nat) → pos < j →
      Except ClosedError (Vector UInt32 n × BitReader b)) : Except ClosedError (Vector UInt32 n × BitReader b) :=
  let alpha (g : UInt32) (red blue : Nat) (result : Except ClosedError (Fin numLiteralCodes × BitReader b)) : Except ClosedError (Vector UInt32 n × BitReader b) :=
    match result with
    | .error e => .error e
    | .ok (a,rr) =>
      let px := UInt32.ofNat a.val <<< 24 ||| UInt32.ofNat red <<< 16 ||| g <<< 8 ||| UInt32.ofNat blue
      next rr (pixels.set pos px hp) (Fast.ColorCache.insert cache px) (pos+1) (by omega)
  let blue (g : UInt32) (red : Nat) (result : Except ClosedError (Fin numLiteralCodes × BitReader b)) : Except ClosedError (Vector UInt32 n × BitReader b) :=
    match result with
    | .error e => .error e
    | .ok (v,rr) => alpha g red v.val (read group.codes.alpha group.tables.alpha rr)
  let red (g : UInt32) (result : Except ClosedError (Fin numLiteralCodes × BitReader b)) : Except ClosedError (Vector UInt32 n × BitReader b) :=
    match result with
    | .error e => .error e
    | .ok (v,rr) => blue g v.val (read group.codes.blue group.tables.blue rr)
  let run (sym : Nat) (hsym : sym < numLengthCodes) (r₁ : BitReader b) : Except ClosedError (Vector UInt32 n × BitReader b) :=
    have hdistAlphabet : sym < numDistanceCodes :=
      Nat.lt_of_lt_of_le hsym (by decide)
    match Lz77.prefixValue sym hdistAlphabet r₁ with
    | .error e => .error e
    | .ok (len, r₂) =>
        match read group.codes.dist group.tables.dist r₂ with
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
                    next r₄ copied
                      (Fast.Pixels.insertRun cache copied pos len.val hend) (pos + len.val) (by omega)
                  else
                    .error (ClosedError.invalidReference
                      "a backward reference would copy past the end of the image")
                else
                  .error (ClosedError.invalidReference
                    "a backward reference points before the start of the image")
  match stage with
  | .green =>
    match first group.codes.green group.tables.green with
    | .error e => .error e
    | .ok (v,rr) =>
      match classifyGreen v with
      | .literal g => red g (read group.codes.red group.tables.red rr)
      | .cacheRef k hk =>
        let px := cache.lookup k hk
        next rr (pixels.set pos px hp) (Fast.ColorCache.insert cache px) (pos+1) (by omega)
      | .lengthCode sym hs => run sym hs rr
  | .red g => red g (first group.codes.red group.tables.red)
  | .blue g r => blue g r (first group.codes.blue group.tables.blue)
  | .alpha g r b => alpha g r b (first group.codes.alpha group.tables.alpha)
  | .run sym hs => run sym hs cur

private def firstAt {m} (base : BitReader b) (hr : Fits base) (word : UInt64) (off : Nat)
    (ho : off ≤ 48) (pc : PrefixCode m) (t : Option (Table pc)) :=
  if h : off ≤ 40 then WideSymbol.resolve pc base hr word off h
  else WideSymbol.fresh pc t (cursor base hr off (by omega))

private theorem firstAt_eq {m} (base : BitReader b) (hr : Fits base) (off : Nat) (ho : off ≤ 48)
    (pc : PrefixCode m) (t : Option (Table pc)) :
    firstAt base hr (gather base hr) off ho pc t = pc.decodeSymbol (cursor base hr off (by omega)) := by
  unfold firstAt
  split <;> first | apply WideSymbol.resolve_eq | apply WideSymbol.fresh_eq

private theorem cold_eq {n cs lim} (width : Nat) (groups : PreparedSelector cs lim)
    (group : PreparedGroup cs) (r base : BitReader b) (hr : Fits base) (off : Nat) (ho : off ≤ 48)
    (stage : Stage) (ok : Matched group.codes r (cursor base hr off (by omega)) stage)
    (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) (hp : pos < n)
    (hg : groups.select width pos = some group) (next)
    (after : ∀ rr v c j h, next rr v c j h = MultiLookup.loop width groups rr v c j) :
    coldWith (fun pc t rr => WideSymbol.fresh pc t rr) (fun pc t => firstAt base hr (gather base hr) off ho pc t)
      width group (cursor base hr off (by omega)) stage pixels cache pos hp next =
      MultiLookup.loop width groups r pixels cache pos := by
  have eq : next = (fun rr v c j _ => MultiLookup.loop width groups rr v c j) := by
    funext rr v c j h
    exact after rr v c j h
  subst next
  rw [MultiLookup.loop]
  simp only [Nat.not_le_of_lt hp,dite_false,hg,Lookup8.decode_eq_decodeSymbol]
  cases stage with
  | green => obtain rfl := ok; simp only [coldWith,firstAt_eq,WideSymbol.fresh_eq]; rfl
  | red g => obtain ⟨_,e,h⟩ := ok; simp only [coldWith,firstAt_eq,WideSymbol.fresh_eq,e,h]; rfl
  | blue g r => obtain ⟨_,_,_,e,h,e2,rfl⟩ := ok; simp only [coldWith,firstAt_eq,WideSymbol.fresh_eq,e,h,e2]; rfl
  | alpha g r b => obtain ⟨_,_,_,_,_,e,h,e2,rfl,e3,rfl⟩ := ok; simp only [coldWith,firstAt_eq,e,h,e2,e3]; rfl
  | run sym hs => obtain ⟨_,e,h⟩ := ok; simp only [coldWith,WideSymbol.fresh_eq,e,h]; rfl

private theorem writes_eq {n cs lim} (width : Nat) (groups : PreparedSelector cs lim)
    (group : PreparedGroup cs) (r after : BitReader b) (pixels : Vector UInt32 n)
    (cache : ColorCache cs) (pos : Nat) (hp : pos < n) (hg : groups.select width pos = some group)
    (px : UInt32) (ok : Writes group.codes cache r after px) :
    MultiLookup.loop width groups after (pixels.set pos px hp) (Fast.ColorCache.insert cache px) (pos+1) =
      MultiLookup.loop width groups r pixels cache pos := by
  conv => rhs; rw [MultiLookup.loop]
  simp only [Nat.not_le_of_lt hp, dite_false, hg, Lookup8.decode_eq_decodeSymbol]
  rcases ok with ⟨g,red,blue,alpha,r1,r2,r3,ge,hg,re,be,ae,rfl⟩ | ⟨g,k,hk,ge,hg,rfl⟩
  · simp only [ge,hg,re,be,ae]
  · simp only [ge,hg]

/-- Apply the token handler with the borrowed prepared group. On the common
path neither the entropy lookup nor the group lookup needs an Option object. -/
@[inline] def withGroup {cs lim} {α : Type} (groups : PreparedSelector cs lim)
    (width pos : Nat) (missing : Unit → α) (found : PreparedGroup cs → α) : α :=
  let get (id : Nat) :=
    if h : id < groups.groups.size then found groups.groups[id] else missing ()
  if groups.precision == 0 then get 0
  else
    let tile := Fast.Pixels.entropyTileIndex width pos groups.precision groups.entropyWidth
    if h : tile < groups.entropy.size then get groups.entropy[tile] else missing ()

theorem withGroup_eq {cs lim} {α : Type} (groups : PreparedSelector cs lim)
    (width pos : Nat) (missing : Unit → α) (found : PreparedGroup cs → α) :
    withGroup groups width pos missing found =
      match groups.select width pos with
      | none => missing ()
      | some g => found g := by
  simp only [withGroup, PreparedSelector.select]
  split
  · split <;> simp_all
  · split <;> simp_all [getElem?_def]
    split <;> rfl

/-- At most 56 consumed bits in a live eight-byte reservoir. Refill after
24 bits so all four eight-bit peeks of the next literal fit. -/
private def go {n cs lim} (width : Nat) (groups : PreparedSelector cs lim)
    (base : BitReader b) (room : Fits base) (word : UInt64) (hw : word = gather base room)
    (used : UInt8) (hu : used.toNat ≤ 56) (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :
    Except ClosedError (Vector UInt32 n × BitReader b) :=
  if done : n ≤ pos then .ok (pixels,cursor base room used.toNat hu)
  else if ready : used.toNat ≤ 24 then
    withGroup groups width pos
      (fun _ => .error (ClosedError.invalidHuffman
        "the entropy image names a prefix code group the stream did not supply"))
      (fun group =>
      have hp : pos < n := by omega
      withToken group cache base room word hw used.toNat ready
        (fun k hk stage _ => coldWith (fun pc t rr => WideSymbol.fresh pc t rr)
          (fun pc t => firstAt base room word k hk pc t) width group (cursor base room k (by omega)) stage pixels cache pos hp
          (fun rr v c j hj => if hr : Fits rr then
              go width groups rr hr (gather rr hr) rfl 0 (by decide) v c j
            else MultiLookup.loop width groups rr v c j))
        (fun px off bound _ => go width groups base room word hw (UInt8.ofNatLT off (by change off < 256; omega)) (by simpa using bound)
          (pixels.set pos px hp) (Fast.ColorCache.insert cache px) (pos+1)))
  else
    let cur := cursor base room used.toNat hu
    if hr : Fits cur then go width groups cur hr (gather cur hr) rfl 0 (by decide) pixels cache pos
    else MultiLookup.loop width groups cur pixels cache pos
termination_by (n-pos, if used.toNat ≤ 24 then 0 else 1)
decreasing_by all_goals simp_wf <;> first | (apply Prod.Lex.left; omega) | (apply Prod.Lex.right; simp [show ¬used.toNat ≤ 24 by omega])

private theorem go_eq {n cs lim} (width : Nat) (groups : PreparedSelector cs lim)
    (base : BitReader b) (room : Fits base) (word : UInt64) (hw : word = gather base room)
    (used : UInt8) (hu : used.toNat ≤ 56) (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :
    go width groups base room word hw used hu pixels cache pos =
      MultiLookup.loop width groups (cursor base room used.toNat hu) pixels cache pos := by
  rw [go]
  split
  next done => rw [MultiLookup.loop]; simp [done]
  next more =>
    split
    next ready =>
      rw [withGroup_eq]
      cases hg : groups.select width pos with
      | none => rw [MultiLookup.loop]; simp [more,hg]
      | some group =>
        dsimp only
        apply withToken_spec group cache base room word hw used.toNat ready _ _ (fun result => result = MultiLookup.loop width groups (cursor base room used.toNat hu) pixels cache pos)
        · intro k hk stage ok
          subst word
          apply cold_eq _ _ _ _ _ _ _ _ _ ok _ _ _ _ hg
          intro rr v c j hj
          split
          · exact go_eq width groups rr _ _ rfl 0 (by decide) v c j
          · rfl
        · intro px k hk ok
          rw [go_eq]
          simpa only [UInt8.toNat_ofNatLT] using writes_eq width groups group _ _ pixels cache pos (by omega) hg px ok
    next spent =>
      dsimp only
      split
      · exact go_eq width groups _ _ _ rfl 0 (by decide) _ _ pos
      · rfl
termination_by (n-pos, if used.toNat ≤ 24 then 0 else 1)
decreasing_by all_goals simp_wf <;> first | (apply Prod.Lex.left; omega) | (apply Prod.Lex.right; simp [show ¬used.toNat ≤ 24 by omega])

def run {n cs lim} (width : Nat) (groups : PreparedSelector cs lim)
    (r : BitReader b) (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :=
  if h : Fits r ∧ 1 < groups.groups.size then go width groups r h.1 (gather r h.1) rfl 0 (by decide) pixels cache pos
  else MultiLookup.loop width groups r pixels cache pos

theorem run_eq {n cs lim} (width : Nat) (groups : PreparedSelector cs lim)
    (r : BitReader b) (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :
    run width groups r pixels cache pos = MultiLookup.loop width groups r pixels cache pos := by
  unfold run
  split
  · exact go_eq width groups r _ _ rfl 0 (by decide) pixels cache pos
  · rfl

/-- Use the W7 admission gate and fallback, substituting the prepared reservoir loop. -/
def decodeAbsent {n cs : Nat} (width : Nat) (sel : CodeSelector cs) (r : BitReader b)
    (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :=
  MultiLookup.decodeWith run width sel r pixels cache pos

theorem decodeAbsent_eq_ref {n cs : Nat} (width : Nat) (sel : CodeSelector cs) (r : BitReader b)
    (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :
    decodeAbsent width sel r pixels cache pos = LeanWebP.Pixels.decodePixels width sel r pixels cache pos := by
  have same : @run b n cs maxGroups = @MultiLookup.loop b n cs maxGroups := by
    funext width groups reader pixels cache pos
    exact run_eq ..
  simpa only [decodeAbsent, MultiLookup.decode, same] using MultiLookup.decode_eq_ref width sel r pixels cache pos

end LeanWebP.Fast.PreparedKernel
