import EnincaCrypto.Precheck

/- EC-CB03-Split, ec-source-split-v1 §§A–C.
   ec-source-bip340-v1 L107–111,157,176–185. Byte slices before int. -/
namespace EnincaCrypto.Split

/-- At width 64 the suffix ends at the exclusive upper bound 64. -/
theorem slices (z : SigBytes) (hz : z.length = 64) :
    ((z.drop 0).take 32, (z.drop 32).take 32) = (z.take 32, z.drop 32) := by
  have h : (z.drop 32).length ≤ 32 := by rw [List.length_drop, hz]
  rw [List.drop_zero, List.take_length_le h]

/-- Recover both original fields exactly at the prescribed boundary. -/
theorem recover_iff (a b : SigBytes) (hz : (a ++ b).length = 64) :
    ((a ++ b).take 32, (a ++ b).drop 32) = (a, b) ↔
      a.length = 32 ∧ b.length = 32 := by
  constructor
  · intro h
    obtain ⟨hl, hr⟩ := Prod.mk.inj h
    constructor
    · rw [← hl, List.length_take, hz]
      decide
    · rw [← hr, List.length_drop, hz]
  · rintro ⟨ha, _⟩
    rw [List.take_left' ha, List.drop_left' ha]

/-- Both projections differ for either adjacent misplaced boundary. -/
theorem misplaced (a b : SigBytes)
    (h : (a.length = 31 ∧ b.length = 33) ∨ (a.length = 33 ∧ b.length = 31)) :
    (a ++ b).length = 64 ∧ (a ++ b).take 32 ≠ a ∧ (a ++ b).drop 32 ≠ b := by
  have hz : (a ++ b).length = 64 := by rw [List.length_append]; omega
  refine ⟨hz, ?_, ?_⟩
  · intro e
    have bad := congrArg List.length e
    rw [List.length_take, hz] at bad
    omega
  · intro e
    have bad := congrArg List.length e
    rw [List.length_drop, hz] at bad
    omega

/-- Defensive guard on the total input, independent of its partition. -/
theorem reject {A : Type} [AddCommGroup A] (C : SigModel A) (pk m a b : SigBytes)
    (bad : a.length + b.length ≠ 64) : ¬ sigVerify C pk m (a ++ b) :=
  sig_bad_width C pk m _ (Or.inr (by rw [List.length_append]; exact bad))

end EnincaCrypto.Split
