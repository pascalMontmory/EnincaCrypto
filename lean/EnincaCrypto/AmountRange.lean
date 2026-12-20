import EnincaCrypto.AmountOrigin

/- EC-CB07-AmountOrigin, ec-source-amountrange-v1 §§A–C.
   ec-source-core28-amount-v1 L11–15,26–27 and ec-source-core28-serialize-v1
   L78–82,263. Mathematical model of the signed word and byte order only. -/
namespace EnincaCrypto.KeyPath.AmountOrigin

open ScriptPubKey CompactSize

def maxMoney : ℕ := 21000000 * 100000000

def moneyRange (z : ℤ) : Prop := 0 ≤ z ∧ z ≤ (maxMoney : ℤ)

def signed64 (u : ℕ) : ℤ := (BitVec.ofNat 64 u).toInt

theorem signed_cases {u : ℕ} (h : u < 2^64) :
    signed64 u = if u < 2^63 then (u : ℤ) else (u : ℤ) - 2^64 := by
  unfold signed64
  rw [BitVec.toInt_eq_toNat_cond, BitVec.toNat_ofNat, Nat.mod_eq_of_lt h]
  split <;> split <;> omega

theorem signed_exact {u : ℕ} (h : u < 2^64) :
    signed64 u = (u : ℤ) ↔ u < 2^63 := by
  rw [signed_cases h]
  split <;> omega

theorem monetary_iff {u : ℕ} (h : u < 2^64) :
    moneyRange (signed64 u) ↔ u ≤ maxMoney := by
  unfold moneyRange maxMoney
  rw [signed_cases h]
  split <;> omega

/-- Position zero is the least significant digit. -/
theorem digit_at (k u i : ℕ) (hi : i < k) :
    ((leBytes k u).get? i).map UInt8.toNat = some (u / 256^i % 256) := by
  induction k generalizing u i with
  | zero => omega
  | succ k ih =>
    cases i with
    | zero => simp [leBytes, InputIndex.byte]
    | succ i =>
      change ((leBytes k (u / 256)).get? i).map UInt8.toNat = _
      rw [ih _ _ (by omega), Nat.div_div_eq_div_mul, pow_succ, Nat.mul_comm 256]

/-- Cast to unsigned by reduction modulo 2^64 before little-endian output. -/
theorem wire_byte {u : ℕ} (h : u < 2^64) (i : ℕ) (hi : i < 8) :
    ((leBytes 8 u).get? i).map UInt8.toNat =
      some ((signed64 u % (2^64 : ℤ)).toNat / 256^i % 256) := by
  have e : (signed64 u % (2^64 : ℤ)).toNat = u := by
    rw [signed_cases h]
    have hu : (u : ℤ) % 2^64 = u := Int.emod_eq_of_lt (by omega) (by omega)
    split
    · rw [hu, Int.toNat_ofNat]
    · rw [← Int.add_emod_self, sub_add_cancel, hu, Int.toNat_ofNat]
  rw [e, digit_at _ _ _ hi]

theorem extract_range {c : Context} {db : Lookup} {x : Coin} {t : UInt8}
    (h : db (current c).outpoint = some x) (w : Frame c)
    (a : ACP t) {b : B} (hb : buildSigMsg (fill c x) t = some b) :
    let v := slice b (offset t) 8
    v.length = 8 ∧
    (signed64 (value v) = (x.amount : ℤ) ↔ x.amount < 2^63) ∧
    (moneyRange (signed64 (value v)) ↔ x.amount ≤ maxMoney) := by
  obtain ⟨hl, hv⟩ := (amount_exact _ x).mp (extract h w a hb).1
  dsimp only
  rw [hv]
  exact ⟨hl, signed_exact x.bound, monetary_iff x.bound⟩

theorem boundaries :
    signed64 (2^64 - 1) = -1 ∧ ¬ moneyRange (-1) ∧
    signed64 0 = 0 ∧ moneyRange 0 ∧ signed64 1 = 1 ∧ moneyRange 1 ∧
    signed64 (maxMoney - 1) = 2099999999999999 ∧ moneyRange 2099999999999999 ∧
    signed64 maxMoney = 2100000000000000 ∧ moneyRange 2100000000000000 ∧
    maxMoney + 1 < 2^64 ∧ signed64 (maxMoney + 1) = 2100000000000001 ∧
    ¬ moneyRange (signed64 (maxMoney + 1)) ∧
    signed64 (2^63 - 1) = 9223372036854775807 ∧ ¬ moneyRange 9223372036854775807 ∧
    signed64 (2^63) = -9223372036854775808 ∧
    signed64 (2^63 + 1) = -9223372036854775807 := by
  unfold moneyRange
  decide

end EnincaCrypto.KeyPath.AmountOrigin
