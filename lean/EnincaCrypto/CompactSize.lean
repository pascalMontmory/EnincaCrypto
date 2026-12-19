import EnincaCrypto.InputIndex
import EnincaCrypto.Witness

/- EC-CB07-CompactSize. ec-source-compactsize-v1 §§A–D,
   ec-source-bip341-v1 L63,99,114,122–123. Finite byte streams only. -/
namespace EnincaCrypto.KeyPath.CompactSize

def leBytes : ℕ → ℕ → B
  | 0, _ => []
  | k+1, n => n.toUInt8 :: leBytes k (n / 256)

def value : B → ℕ
  | [] => 0
  | b :: bs => b.toNat + 256 * value bs

theorem byte_bound (b : UInt8) : b.toNat < 256 := b.val.isLt

theorem byte_back (b : UInt8) : b.toNat.toUInt8 = b := by
  obtain ⟨⟨n,h⟩⟩ := b
  apply congrArg UInt8.mk
  apply Fin.ext
  exact Nat.mod_eq_of_lt h

theorem size (k n : ℕ) : (leBytes k n).length = k := by
  induction k generalizing n <;> simp [leBytes, *]

theorem recover (k n : ℕ) (h : n < 256^k) : value (leBytes k n) = n := by
  induction k generalizing n with
  | zero => simp only [pow_zero] at h; simp [leBytes, value, show n = 0 by omega]
  | succ k ih =>
    rw [pow_succ] at h
    rw [leBytes, value, ih _ (by omega), InputIndex.byte, Nat.mod_add_div]

theorem reconstruct (xs : B) :
    value xs < 256^xs.length ∧ leBytes xs.length (value xs) = xs := by
  induction xs with
  | nil => exact ⟨by decide, rfl⟩
  | cons b bs ih =>
    have hb := byte_bound b
    rw [List.length_cons, pow_succ, value, leBytes]
    constructor
    · omega
    · have h : (b.toNat + 256 * value bs).toUInt8 = b := by
        calc
          _ = b.toNat.toUInt8 := by
            apply congrArg UInt8.mk
            apply Fin.ext
            change (b.toNat + 256 * value bs) % 256 = b.toNat % 256
            omega
          _ = b := byte_back b
      rw [h, show (b.toNat + 256 * value bs) / 256 = value bs by omega, ih.2]

/-- Total extension for Context. Only n < 2^64 is specified. -/
def encode (n : ℕ) : B :=
  if n < 253 then [n.toUInt8]
  else if n < 65536 then 253 :: leBytes 2 n
  else if n < 4294967296 then 254 :: leBytes 4 n
  else 255 :: leBytes 8 n

def body (k lo : ℕ) (xs : B) : Option (ℕ × B) :=
  if k ≤ xs.length ∧ lo ≤ value (xs.take k) then
    some (value (xs.take k), xs.drop k)
  else none

def read : B → Option (ℕ × B)
  | [] => none
  | b :: xs =>
    if b.toNat < 253 then some (b.toNat, xs)
    else if b.toNat = 253 then body 2 253 xs
    else if b.toNat = 254 then body 4 65536 xs
    else body 8 4294967296 xs

def limited (xs : B) : Option (ℕ × B) :=
  (read xs).bind fun p => if p.1 ≤ 33554432 then some p else none

theorem body_exact (k lo : ℕ) (xs : B) (n : ℕ) (t : B) :
    body k lo xs = some (n,t) ↔ lo ≤ n ∧ n < 256^k ∧ xs = leBytes k n ++ t := by
  constructor
  · unfold body
    split
    · rename_i h
      intro he
      cases he
      have hr := reconstruct (xs.take k)
      rw [List.length_take, min_eq_left h.1] at hr
      exact ⟨h.2, hr.1, by rw [hr.2, List.take_append_drop]⟩
    · simp
  · rintro ⟨hl,hu,rfl⟩
    simp [body, List.take_left' (size k n), List.drop_left' (size k n), recover k n hu,
      size, hl]

theorem restore (n : ℕ) (hn : n < 2^64) (t : B) :
    read (encode n ++ t) = some (n,t) := by
  unfold encode
  split
  · change read (n.toUInt8 :: t) = _
    simp only [read, InputIndex.byte]
    simp only [Nat.mod_eq_of_lt (show n < 256 by omega), if_pos (show n < 253 by omega)]
  split
  · change body 2 253 (leBytes 2 n ++ t) = _
    exact (body_exact ..).2 ⟨by omega, by omega, rfl⟩
  split
  · change body 4 65536 (leBytes 4 n ++ t) = _
    exact (body_exact ..).2 ⟨by omega, by omega, rfl⟩
  · change body 8 4294967296 (leBytes 8 n ++ t) = _
    exact (body_exact ..).2 ⟨by omega, hn, rfl⟩

theorem read_exact (xs : B) (n : ℕ) (t : B) :
    read xs = some (n,t) ↔ n < 2^64 ∧ xs = encode n ++ t := by
  refine ⟨?_, fun ⟨hn,h⟩ => h.symm ▸ restore n hn t⟩
  cases xs with
  | nil => simp [read]
  | cons b ys =>
    have hb := byte_bound b
    have back := byte_back b
    simp only [read]
    split
    · intro h
      cases h
      exact ⟨by omega, by rw [encode, if_pos (by omega), back]; rfl⟩
    split
    · rename_i h
      rw [h] at back
      rintro he
      obtain ⟨hl,hu,rfl⟩ := (body_exact ..).1 he
      rw [← back, encode, if_neg (by omega), if_pos (by omega)]
      exact ⟨by omega, rfl⟩
    split
    · rename_i h
      rw [h] at back
      intro he
      obtain ⟨hl,hu,rfl⟩ := (body_exact ..).1 he
      rw [← back, encode, if_neg (by omega), if_neg (by omega), if_pos (by omega)]
      exact ⟨by omega, rfl⟩
    · rw [show b.toNat = 255 by omega] at back
      intro he
      obtain ⟨hl,hu,rfl⟩ := (body_exact ..).1 he
      rw [← back, encode, if_neg (by omega), if_neg (by omega), if_neg (by omega)]
      exact ⟨hu, rfl⟩

theorem limited_exact (xs : B) (n : ℕ) (t : B) :
    limited xs = some (n,t) ↔ n ≤ 33554432 ∧ xs = encode n ++ t := by
  constructor
  · unfold limited
    cases h : read xs with
    | none => simp
    | some p =>
      change (if p.1 ≤ 33554432 then some p else none) = _ → _
      split
      · intro he
        cases he
        exact ⟨by assumption, ((read_exact ..).1 h).2⟩
      · simp
  · rintro ⟨h,rfl⟩
    simp [limited, restore n (by omega) t, h]

theorem fe_body (n : ℕ) (hl : 65536 ≤ n) (hu : n < 2^32) (t : B) :
    encode n = 254 :: InputIndex.encode n ∧
    InputIndex.readLE (((encode n ++ t).drop 1).take 4) = some n := by
  have he : encode n = 254 :: InputIndex.encode n := by
    rw [encode, if_neg (by omega), if_neg (by omega), if_pos (by omega)]
    rfl
  refine ⟨he, ?_⟩
  rw [he]
  change InputIndex.readLE ((InputIndex.encode n ++ t).take 4) = _
  rw [List.take_left' (InputIndex.width n), InputIndex.restore n hu]

theorem width (n : ℕ) : (encode n).length =
    if n < 253 then 1 else if n < 65536 then 3 else if n < 4294967296 then 5 else 9 := by
  unfold encode
  split_ifs <;> simp [size]

theorem jumps (s : ℕ) (hp : 1 ≤ s) (hu : s < 2^64) :
    encode s ≠ encode (s-1) ∧ (encode s).length = (encode (s-1)).length +
      (if s = 253 ∨ s = 65536 then 2 else if s = 4294967296 then 4 else 0) := by
  constructor
  · intro h
    have he := restore s hu []
    rw [h, restore (s-1) (by omega), Option.some.injEq, Prod.mk.injEq] at he
    omega
  · rw [width, width]
    split_ifs <;> omega

theorem bit_domain (n : ℕ) :
    8 * (n + (encode n).length) < 2^64 ↔ n ≤ 2^61 - 10 := by
  rw [width]
  split_ifs <;> omega

def message (r : B) : B := encode (r.length + 1) ++ (80 :: r)

theorem marked (r : B) (h : r.length + 1 < 2^64) :
    read (message r) = some (r.length + 1, 80 :: r) ∧
    (8 * (message r).length < 2^64 ↔ r.length + 1 ≤ 2^61 - 10) := by
  refine ⟨restore _ h _, ?_⟩
  rw [message, List.length_append, List.length_cons, Nat.add_comm, bit_domain]

def context (c : Context) (a : Option B) : Context :=
  Witness.updated { c with compactSize := encode } a

/-- Both tables up to (but excluding) the optional SINGLE output.
    The hash remains an arbitrary function of width 32. -/
theorem tables (c : Context) (t : UInt8) (ht : allowed t) (r : B) :
    ∃ p i : B,
      fields (context c (some r)) t = p ++ [1] ++ i ++ c.hash (message r) ∧
      payload (context c (some r)) t = p ++ [1] ++ i ++ c.hash (message r) ∧
      fields (context c none) t = p ++ [0] ++ i ∧
      payload (context c none) t = p ++ [0] ++ i := by
  obtain ⟨p,i,hp,ha⟩ := Witness.annex_bytes { c with compactSize := encode } t r
  rw [payload_exact _ t ht, payload_exact _ t ht]
  exact ⟨p,i,hp,hp,ha,ha⟩

theorem boundaries :
    read [253,252,0] = none ∧ read [254,255,255,0,0] = none ∧
    read [255,255,255,255,255,0,0,0,0] = none ∧
    read [253,1,0] = none ∧ read [253,253] = none ∧
    limited (encode 33554432) = some (33554432,[]) ∧
    limited (encode 33554433) = none ∧
    message [] = [1,80] ∧ read (message []) = some (1,[80]) ∧
    read [0,80] = some (0,[80]) ∧ message [] ≠ [0,80] ∧ message [] ≠ [80] := by
  decide

end EnincaCrypto.KeyPath.CompactSize
