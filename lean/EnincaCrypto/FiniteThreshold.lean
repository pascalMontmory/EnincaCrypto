import Mathlib.Order.Filter.AtTopBot
import Mathlib.Data.Real.Basic

/-! EC-01. Source ec-source-finite-v1, docs/programs/enincacrypto/EC-01.md, § F.
The family is fixed before the common threshold is chosen. -/

namespace EnincaCrypto

variable {ι : Type*}

/-- On the empty family, zero works for every predicate. -/
theorem empty_threshold_zero (P : ι → ℕ → Prop) :
    ∀ n : ℕ, n ≥ 0 → ∀ i ∈ (∅ : Finset ι), P i n := by
  intro n _ i hi
  exact (Finset.not_mem_empty i hi).elim

/-- Individual eventual truth gives one threshold for a fixed finite family. -/
theorem finite_common_threshold (S : Finset ι) (P : ι → ℕ → Prop)
    (h : ∀ i ∈ S, ∃ N, ∀ n ≥ N, P i n) :
    ∃ N, ∀ n ≥ N, ∀ i ∈ S, P i n := by
  apply Filter.eventually_atTop.mp
  apply (Filter.eventually_all_finset S (p := P)).mpr
  exact fun i hi => Filter.eventually_atTop.mpr (h i hi)

/-- Strict real bounds, with no sign or monotonicity assumption. -/
theorem finite_cost_lt (S : Finset ι) (C : ι → ℕ → ℝ) (B : ℕ → ℝ)
    (h : ∀ i ∈ S, ∃ N, ∀ n ≥ N, C i n < B n) :
    ∃ N, ∀ n ≥ N, ∀ i ∈ S, C i n < B n :=
  finite_common_threshold S (fun i n => C i n < B n) h

end EnincaCrypto
