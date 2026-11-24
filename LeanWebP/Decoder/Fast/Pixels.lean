import LeanWebP.Decoder.Pixels
import LeanWebP.Decoder.Fast.WordCopy

namespace LeanWebP.Fast.ColorCache

/-- Multiply with UInt32 wraparound before taking the high hash bits. -/
def hashKey (argb : UInt32) (bits : Nat) : Nat :=
  (argb * hashMul).toNat >>> (32 - bits)

theorem hashKey_eq_ref (argb : UInt32) (bits : Nat) :
    hashKey argb bits = LeanWebP.hashKey argb bits :=
  Nat.shiftRight_eq_div_pow _ _

def insert {size : Nat} (cache : ColorCache size) (argb : UInt32) : ColorCache size :=
  if hz : size = 0 then cache
  else
    have hsize := cache.hsize.resolve_left hz
    have hk : hashKey argb cache.bits < size := by
      simpa only [hashKey_eq_ref, ← hsize] using hashKey_lt argb cache.hbits
    { cache with slots := cache.slots.set (hashKey argb cache.bits) argb hk }

theorem insert_eq_ref {size : Nat} (cache : ColorCache size) (argb : UInt32) :
    insert cache argb = cache.insert argb := by
  unfold insert LeanWebP.ColorCache.insert
  split <;> simp only [hashKey_eq_ref]

end LeanWebP.Fast.ColorCache

namespace LeanWebP.Fast.Pixels

open LeanWebP.Spec

/-- Entropy tiles are squares of side `2 ^ precision` in row-major pixel order. -/
@[inline] def entropyTileIndex (width pos precision entropyWidth : Nat) : Nat :=
  ((pos / width) >>> precision) * entropyWidth + ((pos % width) >>> precision)

theorem entropyTileIndex_eq (width pos precision entropyWidth : Nat) :
    entropyTileIndex width pos precision entropyWidth =
      (pos / width / 2 ^ precision) * entropyWidth + (pos % width / 2 ^ precision) := by
  simp only [entropyTileIndex, Nat.shiftRight_eq_div_pow]

def selectGroup {size : Nat} (sel : CodeSelector size) (width pos : Nat) : Option (GroupCodes size) :=
  if sel.precision == 0 then sel.groups[0]?
  else
    let tile := entropyTileIndex width pos sel.precision sel.entropyWidth
    match sel.entropy[tile]? with
    | none => none
    | some group => sel.groups[group]?

theorem selectGroup_eq {size : Nat} (sel : CodeSelector size) (width : Nat) :
    selectGroup sel width = sel.codesFor width := by
  funext pos
  simp only [selectGroup, CodeSelector.codesFor, entropyTileIndex_eq]
  rfl'

/-- Insert the completed run in forward order so the latest colliding pixel wins. -/
@[specialize] private def insertRunWith {n size : Nat}
    (put : ColorCache size → UInt32 → ColorCache size) (cache : ColorCache size)
    (pixels : Vector UInt32 n) (start : Nat) :
    (count : Nat) → (h : start + count ≤ n) → ColorCache size
  | 0, _ => cache
  | k + 1, h =>
      have hs : start < n := by omega
      insertRunWith put (put cache (pixels[start]'hs)) pixels (start + 1) k (by omega)

/-- Forward insertion preserves every zero-slot cache, including its stored hash width. -/
theorem insertRun_zero_eq {n : Nat} (cache : ColorCache 0) (pixels : Vector UInt32 n)
    (start count : Nat) (h : start + count ≤ n) :
    LeanWebP.Pixels.insertRun cache pixels start count h = cache := by
  induction count generalizing start with
  | zero => rfl
  | succ k ih =>
    simpa only [LeanWebP.Pixels.insertRun, LeanWebP.ColorCache.insert, dite_true] using
      ih (start + 1) (by omega)

/-- A copied run needs a forward scan only when the stream has cache slots. -/
@[inline] def insertRun {n size : Nat} (cache : ColorCache size) (pixels : Vector UInt32 n)
    (start count : Nat) (h : start + count ≤ n) : ColorCache size :=
  if size = 0 then cache else insertRunWith Fast.ColorCache.insert cache pixels start count h

theorem insertRun_eq_ref {n size : Nat} (cache : ColorCache size) (pixels : Vector UInt32 n)
    (start count : Nat) (h : start + count ≤ n) :
    insertRun cache pixels start count h = LeanWebP.Pixels.insertRun cache pixels start count h := by
  unfold insertRun
  split
  · rename_i hz
    subst size
    exact (insertRun_zero_eq ..).symm
  · have same : @Fast.ColorCache.insert size = @LeanWebP.ColorCache.insert size :=
      funext fun cc => funext (Fast.ColorCache.insert_eq_ref cc)
    rw [same]
    rfl'

/-- Decode pixels from `pos` to the end of the image. -/
@[specialize] private def decodePixelsWith {b : ByteArray} {n cacheSize : Nat}
    (copy : (v : Vector UInt32 n) → (pos dist : Nat) → 0 < dist → dist ≤ pos →
      (len : Nat) → pos + len ≤ n → Vector UInt32 n)
    (put : ColorCache cacheSize → UInt32 → ColorCache cacheSize)
    (updateRun : (cache : ColorCache cacheSize) → (v : Vector UInt32 n) → (start count : Nat) →
      start + count ≤ n → ColorCache cacheSize)
    (width : Nat) (groupAt : Nat → Option (GroupCodes cacheSize)) (r : BitReader b)
    (pixels : Vector UInt32 n) (cache : ColorCache cacheSize) (pos : Nat) :
    Except ClosedError (Vector UInt32 n × BitReader b) :=
  if hdone : n ≤ pos then
    .ok (pixels, r)
  else
    have hpos : pos < n := by omega
    match groupAt pos with
    | none =>
        .error (ClosedError.invalidHuffman
          "the entropy image names a prefix code group the stream did not supply")
    | some codes =>
    match hgreen : codes.green.decodeSymbol r with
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
                        decodePixelsWith copy put updateRun width groupAt r₄ (pixels.set pos argb hpos)
                          (put cache argb) (pos + 1)
        | .cacheRef key hkey =>
            let argb := cache.lookup key hkey
            decodePixelsWith copy put updateRun width groupAt r₁ (pixels.set pos argb hpos)
              (put cache argb) (pos + 1)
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
                            let copied := copy pixels pos dist hd hback len.val hend
                            have hlen : 0 < len.val := len.property
                            decodePixelsWith copy put updateRun width groupAt r₄ copied
                              (updateRun cache copied pos len.val hend) (pos + len.val)
                          else
                            .error (ClosedError.invalidReference
                              "a backward reference would copy past the end of the image")
                        else
                          .error (ClosedError.invalidReference
                            "a backward reference points before the start of the image")
termination_by n - pos
decreasing_by all_goals omega

def decodePixels {b : ByteArray} {n size : Nat} (width : Nat) (sel : CodeSelector size)
    (r : BitReader b) (pixels : Vector UInt32 n) (cache : ColorCache size) (pos : Nat) :
    Except ClosedError (Vector UInt32 n × BitReader b) :=
  decodePixelsWith WordCopy.copy Fast.ColorCache.insert insertRun width (selectGroup sel width) r pixels cache pos

theorem decodePixels_eq_ref {b : ByteArray} {n size : Nat} (width : Nat) (sel : CodeSelector size)
    (r : BitReader b) (pixels : Vector UInt32 n) (cache : ColorCache size) (pos : Nat) :
    decodePixels width sel r pixels cache pos =
      LeanWebP.Pixels.decodePixels width sel r pixels cache pos := by
  have hinsert : @Fast.ColorCache.insert size = @LeanWebP.ColorCache.insert size :=
    funext fun cc => funext (Fast.ColorCache.insert_eq_ref cc)
  have hrun : @insertRun n size = @LeanWebP.Pixels.insertRun n size := by
    funext c v start count h
    exact insertRun_eq_ref ..
  have hcopy : @WordCopy.copy n = @Lz77.copyRun UInt32 n := by
    funext v pos dist hd hb len he
    exact WordCopy.copy_eq ..
  unfold decodePixels
  rw [hcopy, hinsert, hrun, selectGroup_eq]
  rfl'

end LeanWebP.Fast.Pixels
