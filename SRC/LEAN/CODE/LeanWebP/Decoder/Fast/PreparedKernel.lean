import CODE.LeanWebP.Decoder.Fast.MultiLookup
import CODE.LeanWebP.Decoder.WideSymbol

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

/-- The low four bits carry width. The sentinel has width 15, outside every valid hit. -/
@[inline] def machineEntry (pc : PrefixCode n) (t : Option (Table pc)) (key : UInt8) : UInt32 :=
  match t with
  | some table =>
    let packed := raw table key
    if packed = 0 then 65535 else packed
  | none =>
    match pc with
    | .canonical .. => 65535
    | .single s =>
      if s.val < 2^28 then UInt32.ofNat s.val * 16 else 65535

theorem machineEntry_sound (pc : PrefixCode n) (t : Option (Table pc)) (k : UInt8)
    (ok : machineEntry pc t k ≠ 65535) : entry pc t k = (machineEntry pc t k).toNat := by
  cases t with
  | none =>
    cases pc with
    | canonical c v h => exact False.elim (ok rfl)
    | single s =>
      simp only [machineEntry] at ok ⊢
      split
      next fit =>
        simp only [entry, UInt32.toNat_mul, UInt32.toNat_ofNat', UInt32.reduceToNat]
        change s.val*16 = (s.val%4294967296*16)%4294967296
        rw [Nat.mod_eq_of_lt (show s.val < 4294967296 by omega),Nat.mod_eq_of_lt (by omega)]
      next bad => simp [bad] at ok
  | some t =>
    simp only [machineEntry] at ok ⊢
    split
    next zero => simp [zero] at ok
    next nz => exact entry_of_raw t k nz

private theorem widthNat (v : UInt32) : (v%16).toNat = v.toNat%16 := by
  rw [UInt32.toNat_mod]; rfl

private theorem symbolNat (v : UInt32) : (v/16).toNat = v.toNat/16 := by
  rw [UInt32.toNat_div]; rfl

private theorem widthOK (pc : PrefixCode n) (t : Option (Table pc)) (k : UInt8)
    (ok : machineEntry pc t k ≠ 65535) : (machineEntry pc t k % 16).toNat ≤ 8 := by
  have e := machineEntry_sound pc t k ok
  have valid : entry pc t k ≠ 65535 := fun bad => ok (UInt32.toNat_inj.mp (e.symm.trans bad))
  rw [widthNat,← e]
  exact entry_width pc t k valid

@[inline] private def wordKey (word : UInt64) (align off : UInt32) : UInt8 :=
  (word >>> (align+off).toUInt64).toUInt8

private theorem addExact (x y : UInt32) (h : x.toNat+y.toNat < 4294967296) :
    (x+y).toNat = x.toNat+y.toNat := by rw [UInt32.toNat_add,Nat.mod_eq_of_lt h]

private theorem wordKey_eq (word : UInt64) (align off : UInt32) (h : align.toNat+off.toNat<4294967296) :
    wordKey word align off = keyAt word (align.toNat+off.toNat) := by
  have e : (align+off).toUInt64 = UInt64.ofNat (align.toNat+off.toNat) := by
    apply UInt64.toNat_inj.mp
    simp [h, Nat.mod_eq_of_lt (show align.toNat+off.toNat < 2^64 by omega)]
  simp only [wordKey,keyAt,e]

@[inline] private def alignment (r : BitReader b) : UInt32 := UInt32.ofNat (r.pos%8)

private theorem alignment_eq (r : BitReader b) : (alignment r).toNat = r.pos%8 := by
  simp only [alignment,UInt32.toNat_ofNat',Nat.mod_eq_of_lt (show r.pos%8 < 2^32 by omega)]

private theorem machineSymbol {n} (pc : PrefixCode n) (t : Option (Table pc))
    (base : BitReader b) (hr : Fits base) (word : UInt64) (hw : word=gather base hr)
    (al : UInt32) (hal : al.toNat=base.pos%8)
    (off : UInt32) (ho : off.toNat≤48) (v : UInt32)
    (eq : machineEntry pc t (wordKey word al off) = v) (ok : v ≠ 65535)
    (h : (off+v%16).toNat≤56) :
    ∃ s : Fin n, s.val=(v/16).toNat ∧ pc.decodeSymbol (cursor base hr off.toNat (by omega)) =
      .ok (s,cursor base hr (off+v%16).toNat h) := by
  subst v
  have e := machineEntry_sound _ _ _ ok
  have w := widthOK _ _ _ ok
  have fit : al.toNat+off.toNat<4294967296 := by omega
  have k := wordKey_eq word al off fit
  rw [hal] at k
  have en : entry pc t (keyAt word (base.pos%8+off.toNat)) =
      (machineEntry pc t (wordKey word al off)).toNat := by rw [← k]; exact e
  have valid : (machineEntry pc t (wordKey word al off)).toNat ≠ 65535 :=
    fun bad => ok (UInt32.toNat_inj.mp bad)
  have add := addExact off (machineEntry pc t (wordKey word al off)%16) (by omega)
  rw [widthNat] at add
  obtain ⟨s,sv,se⟩ := symbolAt pc t base hr word hw off.toNat ho _ en valid (by omega)
  exact ⟨s, by simpa only [symbolNat] using sv, by simpa only [add] using se⟩

@[inline] private def withToken {cs} {α : Type} (g : PreparedGroup cs) (cache : ColorCache cs)
    (base : BitReader b) (room : Fits base) (word : UInt64) (hw : word = gather base room)
    (al : UInt32) (hal : al.toNat=base.pos%8) (off : UInt32) (hoff : off.toNat ≤ 24) (miss : (atBit : Nat) → (ha : atBit ≤ 48) → (stage : Stage) →
      Matched g.codes (cursor base room off.toNat (by omega)) (cursor base room atBit (by omega)) stage → α)
    (hit : (pixel : UInt32) → (off' : UInt32) → (h : off'.toNat ≤ 56) →
      Writes g.codes cache (cursor base room off.toNat (by omega)) (cursor base room off'.toNat h) pixel → α) : α :=
  let green := machineEntry g.codes.green g.tables.green (wordKey word al off)
  if hit0 : green ≠ 65535 then
    have w0 : (green%16).toNat ≤ 8 := widthOK _ _ _ hit0
    let o1 := off+green%16
    have ho1 : o1.toNat ≤ 32 := by
      rw [show o1.toNat = off.toNat+(green%16).toNat from addExact _ _ (by omega)]; omega
    have s0 := machineSymbol g.codes.green g.tables.green base room word hw al hal off (by omega) green rfl hit0 (by change o1.toNat ≤ 56; omega)
    if lit : green < 4096 then
      have hl : (green/16).toNat < numLiteralCodes := by
        have l : green.toNat < 4096 := lit
        rw [symbolNat]; change green.toNat/16 < 256; omega
      have gc {g : Fin (greenAlphabetSize cs)} (gv : g.val=(green/16).toNat) :
          classifyGreen g = .literal (green/16) := by simp only [classifyGreen,gv,hl,dite_true,UInt32.ofNat_toNat]
      let red := machineEntry g.codes.red g.tables.red (wordKey word al o1)
      if hit1 : red ≠ 65535 then
        have w1 : (red%16).toNat ≤ 8 := widthOK _ _ _ hit1
        let o2 := o1+red%16
        have ho2 : o2.toNat ≤ 40 := by
          rw [show o2.toNat = o1.toNat+(red%16).toNat from addExact _ _ (by omega)]; omega
        have s1 := machineSymbol g.codes.red g.tables.red base room word hw al hal o1 (by omega) red rfl hit1 (by change o2.toNat ≤ 56; omega)
        let blue := machineEntry g.codes.blue g.tables.blue (wordKey word al o2)
        if hit2 : blue ≠ 65535 then
          have w2 : (blue%16).toNat ≤ 8 := widthOK _ _ _ hit2
          let o3 := o2+blue%16
          have ho3 : o3.toNat ≤ 48 := by
            rw [show o3.toNat = o2.toNat+(blue%16).toNat from addExact _ _ (by omega)]; omega
          have s2 := machineSymbol g.codes.blue g.tables.blue base room word hw al hal o2 (by omega) blue rfl hit2 (by change o3.toNat ≤ 56; omega)
          let alpha := machineEntry g.codes.alpha g.tables.alpha (wordKey word al o3)
          if hit3 : alpha ≠ 65535 then
            have w3 : (alpha%16).toNat ≤ 8 := widthOK _ _ _ hit3
            let o4 := o3+alpha%16
            have ho4 : o4.toNat ≤ 56 := by
              rw [show o4.toNat = o3.toNat+(alpha%16).toNat from addExact _ _ (by omega)]; omega
            have s3 := machineSymbol g.codes.alpha g.tables.alpha base room word hw al hal o3 (by omega) alpha rfl hit3 (by change o4.toNat ≤ 56; omega)

            let px := (alpha/16) <<< 24 ||| (red/16) <<< 16 ||| (green/16) <<< 8 ||| (blue/16)
            hit px o4 ho4 (by
              obtain ⟨gs,gv,ge⟩ := s0
              obtain ⟨redS,redV,redE⟩ := s1
              obtain ⟨blueS,blueV,blueE⟩ := s2
              obtain ⟨alphaS,alphaV,alphaE⟩ := s3
              exact Or.inl ⟨gs,redS,blueS,alphaS,_,_,_,ge,by simpa only [gv,UInt32.ofNat_toNat] using gc gv,
                redE,blueE,alphaE,by simp only [px,gv,redV,blueV,alphaV,UInt32.ofNat_toNat]⟩)
          else miss o3.toNat ho3 (.alpha (green/16) (red/16).toNat (blue/16).toNat) (by
              obtain ⟨gs,gv,ge⟩ := s0
              obtain ⟨redS,redV,redE⟩ := s1
              obtain ⟨blueS,blueV,blueE⟩ := s2
              exact ⟨gs,redS,blueS,_,_,ge,gc gv,redE,redV,blueE,blueV⟩)
        else miss o2.toNat (by omega) (.blue (green/16) (red/16).toNat) (by
            obtain ⟨gs,gv,ge⟩ := s0
            obtain ⟨redS,redV,redE⟩ := s1
            exact ⟨gs,redS,_,ge,gc gv,redE,redV⟩)
      else miss o1.toNat (by omega) (.red (green/16)) (by
        obtain ⟨gs,gv,ge⟩ := s0
        exact ⟨gs,ge,gc gv⟩)
    else
      let sym := green/16
      have sv : sym.toNat = green.toNat/16 := symbolNat green
      have ng : ¬green.toNat < 4096 := lit
      have notLiteral : ¬sym.toNat < numLiteralCodes := by change ¬sym.toNat < 256; omega
      if cached : sym ≥ 280 then
        have lo : cacheCodeBase ≤ sym.toNat := cached
        let key := (sym-280).toNat
        have ke : key=sym.toNat-cacheCodeBase := by
          exact UInt32.toNat_sub_of_le sym 280 cached
        have hk : key < cs := by
          obtain ⟨g,gv,_⟩ := s0
          have hg := g.isLt
          simp only [greenAlphabetSize] at hg
          change g.val = sym.toNat at gv
          rw [ke]; omega
        hit (cache.lookup key hk) o1 (by omega) (by
          obtain ⟨g,gv,ge⟩ := s0
          refine Or.inr ⟨g,key,hk,ge,?_,rfl⟩
          change g.val=sym.toNat at gv
          simp [classifyGreen,gv,notLiteral,Nat.not_lt_of_ge lo,ke])
      else
        have upper : ¬280 ≤ sym.toNat := cached
        have bounds : sym.toNat - numLiteralCodes < numLengthCodes := by
          change sym.toNat - 256 < 24; omega
        miss o1.toNat (by omega) (.run _ bounds) (by
          obtain ⟨g,gv,ge⟩ := s0
          refine ⟨g,ge,?_⟩
          change g.val=sym.toNat at gv
          simp [classifyGreen,gv,notLiteral,show sym.toNat < cacheCodeBase by change sym.toNat<280; omega])
  else miss off.toNat (by omega) .green rfl

private theorem withToken_spec {cs} {α : Type} (g : PreparedGroup cs) (cache : ColorCache cs)
    (base : BitReader b) (room : Fits base) (word : UInt64) (hw : word = gather base room)
    (al : UInt32) (hal : al.toNat=base.pos%8) (off : UInt32) (hoff : off.toNat ≤ 24) (miss : (atBit : Nat) → (ha : atBit ≤ 48) → (stage : Stage) →
      Matched g.codes (cursor base room off.toNat (by omega)) (cursor base room atBit (by omega)) stage → α) (hit) (P : α → Prop)
    (hm : ∀ k hk stage ok, P (miss k hk stage ok)) (hh : ∀ px k hk sound, P (hit px k hk sound)) :
    P (withToken g cache base room word hw al hal off hoff miss hit) := by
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

@[inline] def spanStop (n width precision pos : Nat) : Nat :=
  if precision ≤ 16 then
    let x := pos % width
    let right := min width (((x >>> precision) + 1) <<< precision)
    min n (pos + (right-x))
  else pos

/-- The single preparation depends only on the selector and caps the exponent. -/
private def tileSide (precision : Nat) : Nat :=
  if precision ≤ 16 then 2^precision else 0

@[inline] private def spanWithSide (n width precision pos side : Nat) : Nat :=
  if side = 0 then pos else
    let x := pos % width
    let right := min width (((x >>> precision) + 1) * side)
    min n (pos + (right-x))

theorem spanWithSide_eq (n width precision pos : Nat) :
    spanWithSide n width precision pos (tileSide precision) = spanStop n width precision pos := by
  by_cases h : precision ≤ 16
  · simp [spanWithSide,spanStop,tileSide,h,Nat.shiftLeft_eq]
  · simp [spanWithSide,spanStop,tileSide,h]

/-- All output positions before the exclusive span end select the same group. -/
theorem span_select {cs lim} (groups : PreparedSelector cs lim) (width pos j : Nat)
    (low : pos ≤ j) (high : j < spanStop n width groups.precision pos) :
    groups.select width j = groups.select width pos := by
  unfold spanStop at high
  split at high
  next within =>
    simp only [Nat.shiftRight_eq_div_pow, Nat.shiftLeft_eq] at high
    let x := pos % width
    let i := x + (j-pos)
    let d := 2^groups.precision
    have hx : i < width := by dsimp [i,x]; omega
    have hb : i < (x/d+1)*d := by dsimp [i,x,d]; omega
    have hw : 0 < width := by omega
    have lo := Nat.div_mul_le_self x d
    have same : i / d = x / d :=
      Nat.div_eq_of_lt_le (by dsimp [i]; omega) hb
    have base := Nat.div_add_mod pos width
    have hj : j = width * (pos/width) + i := by dsimp [i,x]; omega
    have row : j / width = pos / width := by rw [hj, Nat.mul_add_div hw, Nat.div_eq_of_lt hx, Nat.add_zero]
    have col : j % width = i := by simp [hj, Nat.mod_eq_of_lt hx]
    simp only [PreparedSelector.select, Fast.Pixels.entropyTileIndex, row, col, Nat.shiftRight_eq_div_pow]
    change i / 2^groups.precision = pos % width / 2^groups.precision at same
    rw [same]
  next => omega

private abbrev Holds {cs lim} (groups : PreparedSelector cs lim) (width pos stop : Nat)
    (group : PreparedGroup cs) : Prop :=
  ∀ j, pos ≤ j → j < stop → groups.select width j = some group

/-- Pass the selected group directly to the token handler. The source-level
selector equality is consumed only in proofs. -/
@[inline] private def withSelectedGroup {cs lim} {α : Type} (groups : PreparedSelector cs lim)
    (width pos : Nat) (missing : groups.select width pos = none → α)
    (found : (g : PreparedGroup cs) → groups.select width pos = some g → α) : α :=
  let pick (id : Nat) (eq : groups.select width pos = groups.groups[id]?) : α :=
    if hg : id < groups.groups.size then
      found groups.groups[id] (by simpa only [getElem?_pos groups.groups id hg] using eq)
    else missing (by simpa only [getElem?_neg groups.groups id hg] using eq)
  if hz : groups.precision == 0 then pick 0 (by simp [PreparedSelector.select,hz])
  else
    let t := Fast.Pixels.entropyTileIndex width pos groups.precision groups.entropyWidth
    if ht : t < groups.entropy.size then
      pick groups.entropy[t] (by simp [PreparedSelector.select,hz,← show
        t = Fast.Pixels.entropyTileIndex width pos groups.precision groups.entropyWidth from rfl,
        getElem?_pos groups.entropy t ht])
    else missing (by simp [PreparedSelector.select,hz,← show
        t = Fast.Pixels.entropyTileIndex width pos groups.precision groups.entropyWidth from rfl,
        getElem?_neg groups.entropy t ht])

private theorem withSelectedGroup_spec {cs lim} {α : Type} (groups : PreparedSelector cs lim)
    (width pos : Nat) (missing : groups.select width pos = none → α)
    (found : (g : PreparedGroup cs) → groups.select width pos = some g → α) (P : α → Prop)
    (noneOK : ∀ h, P (missing h)) (someOK : ∀ g h, P (found g h)) :
    P (withSelectedGroup groups width pos missing found) := by
  unfold withSelectedGroup
  dsimp only
  split
  · split <;> first | apply someOK | apply noneOK
  · split
    · split <;> first | apply someOK | apply noneOK
    · apply noneOK

/-- Apply the handler to the borrowed group using the same checked lookup as the span worker. -/
@[inline] def withGroup {cs lim} {α : Type} (groups : PreparedSelector cs lim)
    (width pos : Nat) (missing : Unit → α) (found : PreparedGroup cs → α) : α :=
  withSelectedGroup groups width pos (fun _ => missing ()) (fun g _ => found g)

theorem withGroup_eq {cs lim} {α : Type} (groups : PreparedSelector cs lim)
    (width pos : Nat) (missing : Unit → α) (found : PreparedGroup cs → α) :
    withGroup groups width pos missing found =
      match groups.select width pos with
      | none => missing ()
      | some g => found g := by
  unfold withGroup
  apply withSelectedGroup_spec groups width pos (fun _ => missing ()) (fun g _ => found g)
    (fun value => value = match groups.select width pos with
      | none => missing ()
      | some g => found g)
  · intro h; rw [h]
  · intro g h; rw [h]

@[inline] private def withSpan {cs lim} {α : Type} (groups : PreparedSelector cs lim)
    (n width pos side : Nat) (hs : side = tileSide groups.precision)
    (cached : PreparedGroup cs) (stop : Nat) (valid : Holds groups width pos stop cached)
    (missing : Unit → α) (found : (g : PreparedGroup cs) → (bound : Nat) → Holds groups width pos bound g → α) : α :=
  if pos < stop then found cached stop valid
  else withSelectedGroup groups width pos (fun _ => missing ()) (fun g hsel =>
      found g (spanWithSide n width groups.precision pos side) (fun j lo hi => by
        rw [hs,spanWithSide_eq] at hi
        exact (span_select groups width pos j lo hi).trans hsel))

private theorem withSpan_spec {cs lim} {α : Type} (groups : PreparedSelector cs lim)
    (n width pos side : Nat) (hs : side = tileSide groups.precision)
    (cached : PreparedGroup cs) (stop : Nat) (valid : Holds groups width pos stop cached)
    (missing : Unit → α) (found : (g : PreparedGroup cs) → (bound : Nat) → Holds groups width pos bound g → α)
    (P : α → Prop) (noneOK : groups.select width pos = none → P (missing ()))
    (someOK : ∀ g bound ok, groups.select width pos = some g → P (found g bound ok)) :
    P (withSpan groups n width pos side hs cached stop valid missing found) := by
  unfold withSpan
  split
  next inside => exact someOK _ _ _ (valid pos (Nat.le_refl _) inside)
  next =>
    apply withSelectedGroup_spec
    · intro h; exact noneOK h
    · intro g h; exact someOK _ _ _ h

/-- At most 56 consumed bits in a live eight-byte reservoir. Refill after
24 bits so all four eight-bit peeks of the next literal fit. -/
private def go {n cs lim} (width : Nat) (groups : PreparedSelector cs lim)
    (base : BitReader b) (room : Fits base) (word : UInt64) (hw : word = gather base room)
    (al : UInt32) (hal : al.toNat=base.pos%8) (used : UInt32) (hu : used.toNat ≤ 56) (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat)
    (side : Nat) (hs : side = tileSide groups.precision)
    (cached : PreparedGroup cs) (stop : Nat) (valid : Holds groups width pos stop cached) :
    Except ClosedError (Vector UInt32 n × BitReader b) :=
  if done : n ≤ pos then .ok (pixels,cursor base room used.toNat hu)
  else if ready : used ≤ 24 then
    withSpan groups n width pos side hs cached stop valid
      (fun _ => .error (ClosedError.invalidHuffman
        "the entropy image names a prefix code group the stream did not supply"))
      (fun group bound good =>
      have hp : pos < n := by omega
      withToken group cache base room word hw al hal used ready
        (fun k hk stage _ => coldWith (fun pc t rr => WideSymbol.fresh pc t rr)
          (fun pc t => firstAt base room word k hk pc t) width group (cursor base room k (by omega)) stage pixels cache pos hp
          (fun rr v c j hj => if hr : Fits rr then
              go width groups rr hr (gather rr hr) rfl (alignment rr) (alignment_eq rr) 0 (by decide) v c j side hs group bound (fun k lo hi => good k (by omega) hi)
            else MultiLookup.loop width groups rr v c j))
        (fun px off bitBound _ => go width groups base room word hw al hal off bitBound
          (pixels.set pos px hp) (Fast.ColorCache.insert cache px) (pos+1) side hs group bound (fun j lo hi => good j (by omega) hi)))
  else
    let cur := cursor base room used.toNat hu
    if hr : Fits cur then go width groups cur hr (gather cur hr) rfl (alignment cur) (alignment_eq cur) 0 (by decide) pixels cache pos side hs cached stop valid
    else MultiLookup.loop width groups cur pixels cache pos
termination_by (n-pos, if used.toNat ≤ 24 then 0 else 1)
decreasing_by all_goals simp_wf <;> first | (apply Prod.Lex.left; omega) | (apply Prod.Lex.right; simp [show ¬used.toNat ≤ 24 by exact ‹¬used≤24›])

private theorem go_eq {n cs lim} (width : Nat) (groups : PreparedSelector cs lim)
    (base : BitReader b) (room : Fits base) (word : UInt64) (hw : word = gather base room)
    (al : UInt32) (hal : al.toNat=base.pos%8) (used : UInt32) (hu : used.toNat ≤ 56) (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat)
    (side : Nat) (hs : side = tileSide groups.precision)
    (cached : PreparedGroup cs) (stop : Nat) (valid : Holds groups width pos stop cached) :
    go width groups base room word hw al hal used hu pixels cache pos side hs cached stop valid =
      MultiLookup.loop width groups (cursor base room used.toNat hu) pixels cache pos := by
  rw [go]
  split
  next done => rw [MultiLookup.loop]; simp [done]
  next more =>
    split
    next ready =>
      apply withSpan_spec groups n width pos side hs cached stop valid _ _
        (fun result => result = MultiLookup.loop width groups (cursor base room used.toNat hu) pixels cache pos)
      · intro hg
        rw [MultiLookup.loop]; simp [more,hg]
      · intro group bound good hg
        dsimp only
        apply withToken_spec group cache base room word hw al hal used ready _ _ (fun result => result = MultiLookup.loop width groups (cursor base room used.toNat hu) pixels cache pos)
        · intro k hk stage ok
          subst word
          apply cold_eq _ _ _ _ _ _ _ _ _ ok _ _ _ _ hg
          intro rr v c j hj
          split
          · exact go_eq width groups rr _ _ rfl _ (alignment_eq _) 0 (by decide) v c j _ _ _ _ _
          · rfl
        · intro px k hk ok
          rw [go_eq]
          exact writes_eq width groups group _ _ pixels cache pos (by omega) hg px ok
    next spent =>
      dsimp only
      split
      · exact go_eq width groups _ _ _ rfl _ (alignment_eq _) 0 (by decide) _ _ pos _ _ _ _ _
      · rfl
termination_by (n-pos, if used.toNat ≤ 24 then 0 else 1)
decreasing_by all_goals simp_wf <;> first | (apply Prod.Lex.left; omega) | (apply Prod.Lex.right; simp [show ¬used.toNat ≤ 24 by exact ‹¬used≤24›])

def run {n cs lim} (width : Nat) (groups : PreparedSelector cs lim)
    (r : BitReader b) (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :=
  if h : Fits r ∧ 1 < groups.groups.size then
    go width groups r h.1 (gather r h.1) rfl (alignment r) (alignment_eq r) 0 (by decide) pixels cache pos
      (tileSide groups.precision) rfl (groups.groups[0]'(by have := h.2; omega)) 0 (by intro j _ hi; omega)
  else MultiLookup.loop width groups r pixels cache pos

theorem run_eq {n cs lim} (width : Nat) (groups : PreparedSelector cs lim)
    (r : BitReader b) (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :
    run width groups r pixels cache pos = MultiLookup.loop width groups r pixels cache pos := by
  unfold run
  split
  · exact go_eq width groups r _ _ rfl _ (alignment_eq _) 0 (by decide) pixels cache pos _ _ _ _ _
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
