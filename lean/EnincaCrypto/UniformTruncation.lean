import EnincaCrypto.QuantileMean

/-! EC-04, ec-source-truncation-v1, docs/programs/enincacrypto/EC-04.md § T. -/

namespace EnincaCrypto

open scoped BigOperators

/-- T.A–T.B. Each row may index different finite laws. A single size bound
works for every member of the row and, for the tail, every larger cutoff. -/
theorem uniform_truncation_iff {ι : Type*} {F : ℕ → Type*}
    (s : ∀ n, F n → Finset ι) (w c : ∀ n, F n → ι → ℝ)
    (hw : ∀ n a, ∀ i ∈ s n a, 0 ≤ w n a i)
    (hc : ∀ n a, ∀ i ∈ s n a, 0 ≤ c n a i)
    (hn : ∀ n a, ∑ i ∈ s n a, w n a i = 1) :
    let μ := fun n a => ∑ i ∈ s n a, w n a i * c n a i
    let H := fun (K : ℝ) n a =>
      ∑ i ∈ (s n a).filter (fun i => c n a i ≤ K), w n a i * c n a i
    let R := fun (K : ℝ) n a =>
      ∑ i ∈ (s n a).filter (fun i => ¬ c n a i ≤ K), w n a i * c n a i
    let U := fun (f : ∀ n, F n → ℝ) =>
      ∀ ε : ℝ, 0 < ε → ∃ N : ℕ, ∀ n ≥ N, ∀ a : F n, f n a < ε
    U μ ↔ (∀ K : ℝ, 0 < K → U (H K)) ∧
      (∀ ε : ℝ, 0 < ε → ∃ K : ℝ, 0 < K ∧ ∃ N : ℕ,
        ∀ n ≥ N, ∀ a : F n, ∀ L : ℝ, K ≤ L → R L n a < ε) := by
  intro μ H R U
  have split (K : ℝ) (n : ℕ) (a : F n) : μ n a = H K n a + R K n a :=
    (quantile_decomposition (s n a) (w n a) (c n a) K (hw n a) (hc n a) (hn n a)).1
  constructor
  · intro hm
    have parts (K : ℝ) (n : ℕ) (a : F n) :
        H K n a ≤ μ n a ∧ R K n a ≤ μ n a := by
      rw [split K n a]
      constructor
      · apply le_add_of_nonneg_right
        exact Finset.sum_nonneg fun i hi =>
          mul_nonneg (hw n a i (Finset.mem_filter.mp hi).1) (hc n a i (Finset.mem_filter.mp hi).1)
      · apply le_add_of_nonneg_left
        exact Finset.sum_nonneg fun i hi =>
          mul_nonneg (hw n a i (Finset.mem_filter.mp hi).1) (hc n a i (Finset.mem_filter.mp hi).1)
    constructor
    · intro K _ ε hε
      obtain ⟨N, hN⟩ := hm ε hε
      exact ⟨N, fun n hn' a => lt_of_le_of_lt (parts K n a).1 (hN n hn' a)⟩
    · intro ε hε
      obtain ⟨N, hN⟩ := hm ε hε
      exact ⟨ε, hε, N, fun n hn' a L _ => lt_of_le_of_lt (parts L n a).2 (hN n hn' a)⟩
  · rintro ⟨head, tail⟩ ε hε
    obtain ⟨K, hK, N, hN⟩ := tail (ε / 2) (half_pos hε)
    obtain ⟨M, hM⟩ := head K hK (ε / 2) (half_pos hε)
    refine ⟨max M N, ?_⟩
    intro n hn' a
    obtain ⟨hm, ht⟩ := max_le_iff.mp hn'
    rw [split K n a]
    exact (add_lt_add (hM n hm a) (hN n ht a K le_rfl)).trans_eq (add_halves ε)

end EnincaCrypto
