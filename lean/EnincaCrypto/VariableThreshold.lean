import Mathlib.Data.Finset.Lattice
import Mathlib.Data.Nat.Lattice

/-! EC-02, ec-source-variable-v1, docs/programs/enincacrypto/EC-02.md § V.
The individual thresholds are supplied and need not be minimal. -/

namespace EnincaCrypto

/-- A. The witness for the supremum bound works even for changing families. -/
theorem variable_threshold {ι : Type*} (S : ℕ → Finset ι)
    (P : ι → ℕ → Prop) (t : ι → ℕ)
    (h₁ : ∀ i, ∀ m ≥ t i, P i m)
    (h₂ : ∃ N, ∀ n ≥ N, (S n).sup t ≤ n) :
    ∃ N, ∀ n ≥ N, ∀ i ∈ S n, P i n := by
  obtain ⟨N, hN⟩ := h₂
  refine ⟨N, ?_⟩
  intro n hn i hi
  exact h₁ i n (Nat.le_trans (Finset.le_sup (f := t) hi) (hN n hn))

/-- B. On moving singletons the supplied thresholds can overshoot at every rank. -/
theorem variable_threshold_not_necessary :
    ∃ (S : ℕ → Finset ℕ) (P : ℕ → ℕ → Prop) (t : ℕ → ℕ),
      (∀ i, ∀ m ≥ t i, P i m) ∧
      (∃ N, ∀ n ≥ N, ∀ i ∈ S n, P i n) ∧
      ¬ (∃ N, ∀ n ≥ N, (S n).sup t ≤ n) := by
  refine ⟨fun n => {n}, fun i m => i ≤ m, Nat.succ, ?_, ⟨0, ?_⟩, ?_⟩
  · intro i m hm
    exact Nat.le_trans (Nat.le_succ i) hm
  · intro n _ i hi
    exact Nat.le_of_eq (Finset.eq_of_mem_singleton hi)
  · rintro ⟨N, hN⟩
    have h : ({N} : Finset ℕ).sup Nat.succ ≤ N := hN N (Nat.le_refl N)
    rw [Finset.sup_singleton] at h
    exact Nat.not_succ_le_self N h

end EnincaCrypto
