import EnincaCrypto.ChallengeDecode

/- EC-CB03-ReaderExact, ec-source-reader-exact-v1 §§A–C.
   BIP 340, ec-source-bip340-v1 L98–99,109–111,120,177–185.
   Only the unsigned integer conversion on words of length 32. -/
namespace EnincaCrypto.ReaderExact
open Order GuardedDecode

theorem gap : 256^32 - p < n := by decide

theorem criterion (d : SigBytes → ℕ) :
    (∀ x : SigBytes, x.length = 32 → d x = decode x) ↔
    contract p d ∧
    (∀ x : SigBytes, x.length = 32 → d x < 256^32) ∧
    (∀ x : SigBytes, x.length = 32 → p ≤ decode x → d x ≡ decode x [MOD n]) := by
  constructor
  · intro h
    refine ⟨?_, ?_, fun x hx _ => by rw [h x hx]⟩
    · intro x hx
      simp only [readField, h x hx]
    · intro x hx
      rw [h x hx, ← hx]
      exact (canonical x).1
  · rintro ⟨guard, width, upper⟩ x hx
    obtain ⟨low, high⟩ := (pointwise p d x).mp (guard x hx)
    by_cases small : decode x < p
    · exact low small
    have lo := le_of_not_gt small
    have dl := high lo
    have du := width x hx
    have bound := (canonical x).1
    rw [hx] at bound
    apply (upper x hx lo).eq_of_abs_lt
    have short := gap
    rw [abs_lt]
    omega

theorem without_congruence :
    contract p sat ∧
    (∀ x : SigBytes, x.length = 32 → sat x < 256^32) ∧
    let x := bytes 32 (p+1)
    x.length = 32 ∧ decode x = p+1 ∧ sat x = p ∧
      sat x ≠ decode x ∧ ¬ (sat x ≡ decode x [MOD n]) := by
  obtain ⟨_, w, e, s, diff⟩ := ChallengeDecode.witness
  exact ⟨saturation.1.1, fun x _ => lt_of_le_of_lt (min_le_right (decode x) p) limits.1,
    w, e, s, fun h => diff (congrArg (fun u => u % n) h), diff⟩

theorem without_width :
    let d := fun x : SigBytes => if decode x < p then decode x else decode x + n
    contract p d ∧
    (∀ x : SigBytes, x.length = 32 → p ≤ decode x → d x ≡ decode x [MOD n]) ∧
    let x := bytes 32 p
    x.length = 32 ∧ decode x = p ∧ d x = p+n ∧
      256^32 < d x ∧ d x ≠ decode x := by
  intro d
  refine ⟨?_, ?_, ?_⟩
  · intro x _
    apply (pointwise p d x).mpr
    refine ⟨fun h => if_pos h, fun h => ?_⟩
    rw [show d x = decode x + n from if_neg (not_lt.mpr h)]
    exact h.trans (Nat.le_add_right _ _)
  · intro x _ h
    rw [show d x = decode x + n from if_neg (not_lt.mpr h)]
    exact Nat.add_mod_right _ _
  · obtain ⟨w, e, _⟩ := threshold 32 p limits.1
    have s : d (bytes 32 p) = p+n := by simp [d, e]
    have big : 256^32 < p+n := by
      have short := gap
      omega
    refine ⟨w, e, s, s.symm ▸ big, ?_⟩
    rw [s, e]
    exact (limits.1.trans big).ne'

end EnincaCrypto.ReaderExact
