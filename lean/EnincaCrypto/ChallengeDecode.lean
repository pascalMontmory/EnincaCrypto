import EnincaCrypto.GuardedDecode
import Mathlib.Data.Nat.ModEq

/- EC-CB03-ChallengeDecode, ec-source-challenge-decode-v1 §§A–C.
   BIP 340, ec-source-bip340-v1 L98–99,109–111,120,177–185. -/
namespace EnincaCrypto.ChallengeDecode
open Order GuardedDecode

theorem criterion (d : SigBytes → ℕ) :
    ((contract p d ∧ contract n d) ∧
      ∀ x : SigBytes, x.length = 32 → d x % n = decode x % n) ↔
    (contract p d ∧
      ∀ x : SigBytes, x.length = 32 → p ≤ decode x → d x ≡ decode x [MOD n]) := by
  rw [both]
  constructor
  · exact fun h => ⟨h.1, fun x hx _ => h.2 x hx⟩
  · refine fun h => ⟨h.1, ?_⟩
    intro x hx
    by_cases small : decode x < p
    · rw [((pointwise p d x).mp (h.1 x hx)).1 small]
    · exact h.2 x hx (le_of_not_gt small)

theorem upper_iff (d : SigBytes → ℕ) :
    (∀ x : SigBytes, x.length = 32 → p ≤ decode x → d x ≡ decode x [MOD n]) ↔
    (∀ u : ℕ, p ≤ u → u < 256^32 → d (bytes 32 u) ≡ u [MOD n]) := by
  constructor
  · intro h u lo hi
    obtain ⟨w, e, _⟩ := threshold 32 u hi
    have a := h _ w
    rw [e] at a
    exact a lo
  · intro h x hx lo
    have c := canonical x
    rw [hx] at c
    have a := h _ lo c.1
    rwa [c.2] at a

theorem witness :
    (contract p sat ∧ contract n sat) ∧
    let x := bytes 32 (p+1)
    x.length = 32 ∧ decode x = p+1 ∧ sat x = p ∧ sat x % n ≠ decode x % n := by
  obtain ⟨w, e, _⟩ := threshold 32 (p+1) (by decide)
  have s : sat (bytes 32 (p+1)) = p := by rw [sat, e, min_eq_right (Nat.le_succ p)]
  refine ⟨saturation.1, w, e, s, ?_⟩
  rw [s, e]
  intro eq
  have div : n ∣ p+1-p := (Nat.modEq_iff_dvd' (Nat.le_succ p)).mp eq
  rw [Nat.add_sub_cancel_left] at div
  exact (show ¬ n ∣ 1 by decide) div

theorem sigE_eq {A : Type} [AddCommGroup A] (C : SigModel A) (hn : C.n = n)
    (hp : contract p C.dec)
    (hu : ∀ x : SigBytes, x.length = 32 → p ≤ decode x → C.dec x ≡ decode x [MOD n])
    (r : ℕ) (Q : A) (m : SigBytes)
    (hw : (C.challenge (C.enc r ++ C.enc (C.x Q) ++ m)).length = 32) :
    sigE C r Q m = decode (C.challenge (C.enc r ++ C.enc (C.x Q) ++ m)) % n := by
  rw [sigE, hn]
  exact ((criterion C.dec).mpr ⟨hp, hu⟩).2 _ hw

end EnincaCrypto.ChallengeDecode
