import CODE.LeanWebP.Decoder.Fast.LiteralBurst

namespace LeanWebP.Fast.LiteralBurst

open LeanWebP.Spec
variable {b : ByteArray}

private theorem ofNat_eq (i : Nat) (bound : i < USize.size) : (USize.ofNat i).toNat = i := by
  rw [USize.toNat_ofNat', Nat.mod_eq_of_lt bound]

private def start {n cs : Nat} {codes : GroupCodes cs} (shape : Shape codes)
    (cap : b.size*8+32 < USize.size) (output : n < USize.size)
    (r : BitReader b) (v : Vector UInt32 n) (p : Nat) :
    {s : State b n // Related codes r v p s} :=
  if hp : p < n then
    have hs := ofNat_eq r.start (by have := r.hwin; have := r.hstart; omega)
    have he := ofNat_eq r.limit (by have := r.hwin; omega)
    have hn := ofNat_eq n output
    have hc := ofNat_eq r.pos (by have := r.hwin; have := r.hpos; omega)
    have hi := ofNat_eq p (by omega)
    let st := span shape r (USize.ofNat r.start) (USize.ofNat r.limit) (USize.ofNat n)
      (USize.ofNat r.pos) (USize.ofNat p) hs he hn cap (by rw [hc]; exact r.hpos) v
    ⟨st.val,by simpa only [hi,hc,reader] using st.property⟩
  else ⟨⟨r,v,p⟩,Nat.le_refl _,fun _ _ _ _ _ => rfl⟩

/-- A span stops at the first incomplete token or at the output bound. Decode
one complete token at that exact cursor before starting another span. -/
def loop {n cs : Nat} (width : Nat) (codes : GroupCodes cs) (tables : LookupPixels.Tables codes)
    (shape : Shape codes) (cap : b.size*8+32 < USize.size) (output : n < USize.size)
    (initial : BitReader b) (buffer : Vector UInt32 n) (cache : ColorCache cs) (index : Nat) :
    Except ClosedError (Vector UInt32 n × BitReader b) :=
  let st := start shape cap output initial buffer index
  let r := st.val.r
  let pixels := st.val.pixels
  let pos := st.val.pos
  have progress : index ≤ pos := st.property.1
  if hdone : n ≤ pos then .ok (pixels,r)
  else
    have hpos : pos<n := by omega
    match Lookup8.decode codes.green tables.green r with
    | .error e => .error e
    | .ok (greenSym, r₁) =>
        match classifyGreen greenSym with
        | .literal green =>
            match Lookup8.decode codes.red tables.red r₁ with
            | .error e => .error e
            | .ok (red, r₂) =>
                match Lookup8.decode codes.blue tables.blue r₂ with
                | .error e => .error e
                | .ok (blue, r₃) =>
                    match Lookup8.decode codes.alpha tables.alpha r₃ with
                    | .error e => .error e
                    | .ok (alpha, r₄) =>
                        let argb :=
                          (UInt32.ofNat alpha.val <<< 24) |||
                          (UInt32.ofNat red.val <<< 16) |||
                          (green <<< 8) |||
                          UInt32.ofNat blue.val
                        loop width codes tables shape cap output r₄ (pixels.set pos argb hpos)
                          (cache.insert argb) (pos + 1)
        | .cacheRef key hkey =>
            let argb := cache.lookup key hkey
            loop width codes tables shape cap output r₁ (pixels.set pos argb hpos)
              (cache.insert argb) (pos + 1)
        | .lengthCode sym hsym =>
            have hdistAlphabet : sym < numDistanceCodes :=
              Nat.lt_of_lt_of_le hsym (by decide)
            match Lz77.prefixValue sym hdistAlphabet r₁ with
            | .error e => .error e
            | .ok (len, r₂) =>
                match Lookup8.decode codes.dist tables.dist r₂ with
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
                            loop width codes tables shape cap output r₄ copied
                              (Fast.Pixels.insertRun cache copied pos len.val hend) (pos + len.val)
                          else
                            .error (ClosedError.invalidReference
                              "a backward reference would copy past the end of the image")
                        else
                          .error (ClosedError.invalidReference
                            "a backward reference points before the start of the image")
termination_by n-index
decreasing_by all_goals simp_all (config := {zetaDelta := true}) only; omega

theorem loop_eq_ref {n cs : Nat} (width : Nat) (sel : CodeSelector cs)
    (codes : GroupCodes cs) (tables : LookupPixels.Tables codes) (shape : Shape codes)
    (cap : b.size*8+32 < USize.size) (output : n < USize.size) (zero : cs=0)
    (selected : ∀ i, sel.codesFor width i=some codes)
    (initial : BitReader b) (buffer : Vector UInt32 n) (cache : ColorCache cs) (index : Nat) :
    loop width codes tables shape cap output initial buffer cache index =
      LeanWebP.Pixels.decodePixels width sel initial buffer cache index := by
  let st := start shape cap output initial buffer index
  have relation := st.property.2 width sel cache zero selected
  have progress := st.property.1
  rw [relation,loop,LeanWebP.Pixels.decodePixels]
  change (if _ : n≤st.val.pos then _ else _) = _
  split
  · rfl
  · simp only [selected, Lookup8.decode_eq_decodeSymbol]
    cases hg : codes.green.decodeSymbol st.val.r with
    | error e => rfl
    | ok p =>
      obtain ⟨g, rr⟩ := p
      simp only
      cases hc : classifyGreen g with
      | literal green =>
        simp only
        cases hred : codes.red.decodeSymbol rr with
        | error e => rfl
        | ok redR =>
          obtain ⟨red, r2⟩ := redR
          simp only
          cases hblue : codes.blue.decodeSymbol r2 with
          | error e => rfl
          | ok blueR =>
            obtain ⟨blue, r3⟩ := blueR
            simp only
            cases ha : codes.alpha.decodeSymbol r3 with
            | error e => rfl
            | ok alphaR =>
              obtain ⟨alpha, r4⟩ := alphaR
              simp only
              apply loop_eq_ref width sel codes tables shape cap output zero selected
      | cacheRef key hkey => apply loop_eq_ref width sel codes tables shape cap output zero selected
      | lengthCode sym hsym =>
        simp only
        cases hl : Lz77.prefixValue sym (Nat.lt_of_lt_of_le hsym (by decide)) rr with
        | error e => rfl
        | ok lenR =>
          obtain ⟨len, r2⟩ := lenR
          simp only
          cases hd : codes.dist.decodeSymbol r2 with
          | error e => rfl
          | ok distR =>
            obtain ⟨distSym, r3⟩ := distR
            simp only
            cases hd2 : Lz77.prefixValue distSym.val distSym.isLt r3 with
            | error e => rfl
            | ok planeR =>
              obtain ⟨planeCode, r4⟩ := planeR
              simp only
              repeat' first | rfl | rw [WordCopy.copy_eq] | rw [Fast.Pixels.insertRun_eq_ref] | apply loop_eq_ref width sel codes tables shape cap output zero selected | split
termination_by n-index
decreasing_by all_goals simp_all (config := {zetaDelta := true}) only; omega

/-- Enough headroom for all byte indices and a full lookahead, and an output
extent representable by the native pixel cursor. -/
abbrev Capacity (bytes pixels : Nat) : Prop :=
  bytes * 8 + 32 < USize.size ∧ pixels < USize.size

/-- Bind the RGB tables and constant alpha once per group. Other code shapes and machine-size
limits use the single-token decoder with its original tables and reader. -/
def dispatch {n cs : Nat} (width : Nat) (codes : GroupCodes cs) (tables : LookupPixels.Tables codes)
    (r : BitReader b) (v : Vector UInt32 n) (cache : ColorCache cs) (p : Nat) :=
  if h : cs = 0 ∧ Capacity b.size n then
    match tables.green, tables.red, tables.blue, ha : codes.alpha with
    | some g, some red, some blue, .single a =>
      loop width codes tables ⟨g,red,blue,UInt32.ofNat a.val <<< 24,⟨a,ha,rfl⟩⟩
        h.2.1 h.2.2 r v cache p
    | _,_,_,_ => LookupPixels.loop width codes tables r v cache p
  else LookupPixels.loop width codes tables r v cache p

theorem dispatch_eq_ref {n cs : Nat} (width : Nat) (sel : CodeSelector cs)
    (codes : GroupCodes cs) (tables : LookupPixels.Tables codes)
    (selected : ∀ i, sel.codesFor width i=some codes)
    (r : BitReader b) (v : Vector UInt32 n) (cache : ColorCache cs) (p : Nat) :
    dispatch width codes tables r v cache p = LeanWebP.Pixels.decodePixels width sel r v cache p := by
  unfold dispatch
  split
  · rename_i h
    split
    · apply loop_eq_ref width sel codes tables _ _ _ h.1 selected
    · exact LookupPixels.loop_eq_ref width sel codes tables selected ..
  · exact LookupPixels.loop_eq_ref width sel codes tables selected ..

def decode {n cs : Nat} (width : Nat) (sel : CodeSelector cs) (r : BitReader b)
    (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :=
  LookupPixels.decodeWith dispatch width sel r pixels cache pos

theorem decode_eq_ref {n cs : Nat} (width : Nat) (sel : CodeSelector cs) (r : BitReader b)
    (pixels : Vector UInt32 n) (cache : ColorCache cs) (pos : Nat) :
    decode width sel r pixels cache pos = LeanWebP.Pixels.decodePixels width sel r pixels cache pos :=
  LookupPixels.decodeWith_eq_ref dispatch dispatch_eq_ref ..

end LeanWebP.Fast.LiteralBurst
