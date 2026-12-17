import Mathlib.Data.Real.Basic
import Mathlib.Algebra.Order.BigOperators.Ring.Finset

/-! EC-03. Source ec-source-quantile-v1, docs/programs/enincacrypto/EC-03.md § Q.
The tail excludes ties. Its contribution is an unnormalised weighted sum. -/

namespace EnincaCrypto

open scoped BigOperators

variable {ι : Type*} (s : Finset ι) (w c : ι → ℝ) (q : ℝ)

/-- Q.A. Zero mass on either part suffices even if that part is nonempty. -/
theorem quantile_decomposition
    (hw : ∀ i ∈ s, 0 ≤ w i) (hc : ∀ i ∈ s, 0 ≤ c i) (hn : ∑ i ∈ s, w i = 1) :
    let H := s.filter (fun i => c i ≤ q)
    let T := s.filter (fun i => ¬ c i ≤ q)
    let m := ∑ i ∈ T, w i
    let R := ∑ i ∈ T, w i * c i
    let μ := ∑ i ∈ s, w i * c i
    μ = (∑ i ∈ H, w i * c i) + R ∧
    0 ≤ μ ∧ μ ≤ (1 - m) * q + R ∧
    (m = 0 → R = 0 ∧ μ ≤ q) ∧ (m = 1 → μ = R) := by
  intro H T m R μ
  have mass : (∑ i ∈ H, w i) = 1 - m :=
    eq_sub_of_add_eq ((s.sum_filter_add_sum_filter_not (fun i => c i ≤ q) w).trans hn)
  have split : μ = (∑ i ∈ H, w i * c i) + R :=
    (s.sum_filter_add_sum_filter_not (fun i => c i ≤ q) (fun i => w i * c i)).symm
  have bound : μ ≤ (1 - m) * q + R := by
    rw [split, ← mass, Finset.sum_mul]
    refine add_le_add (Finset.sum_le_sum ?_) le_rfl
    intro i hi
    obtain ⟨his, hq⟩ := Finset.mem_filter.mp hi
    exact mul_le_mul_of_nonneg_left hq (hw i his)
  have zeroCost (A : Finset ι) (ha : ∀ i ∈ A, 0 ≤ w i) (hz : ∑ i ∈ A, w i = 0) :
      ∑ i ∈ A, w i * c i = 0 := by
    exact Finset.sum_eq_zero fun i hi => by
      rw [(Finset.sum_eq_zero_iff_of_nonneg ha).mp hz i hi, zero_mul]
  refine ⟨split, Finset.sum_nonneg (fun i hi => mul_nonneg (hw i hi) (hc i hi)),
    bound, ?_, ?_⟩
  · intro hm
    have hr : R = 0 := zeroCost T (fun i hi => hw i (Finset.mem_filter.mp hi).1) hm
    rw [hm, hr, sub_zero, one_mul, add_zero] at bound
    exact ⟨hr, bound⟩
  · intro hm
    rw [hm, sub_self] at mass
    rw [split, zeroCost H (fun i hi => hw i (Finset.mem_filter.mp hi).1) mass, zero_add]

/-- Q.B. The tail budget scales with its actual mass, which is at most δ. -/
theorem quantile_mean_bound
    (hw : ∀ i ∈ s, 0 ≤ w i) (hc : ∀ i ∈ s, 0 ≤ c i) (hn : ∑ i ∈ s, w i = 1)
    (δ B : ℝ) (hq : q ≤ B)
    (hm : (∑ i ∈ s.filter (fun i => ¬ c i ≤ q), w i) ≤ δ)
    (hr : (∑ i ∈ s.filter (fun i => ¬ c i ≤ q), w i * c i) ≤
      (∑ i ∈ s.filter (fun i => ¬ c i ≤ q), w i) * B) :
    (∑ i ∈ s, w i * c i) ≤ q + δ * (B - q) := by
  let m := ∑ i ∈ s.filter (fun i => ¬ c i ≤ q), w i
  calc
    _ ≤ (1 - m) * q + m * B :=
      (quantile_decomposition s w c q hw hc hn).2.2.1.trans (add_le_add le_rfl hr)
    _ = q + m * (B - q) := by
      rw [sub_mul, one_mul, mul_sub, sub_add_eq_add_sub, add_sub_assoc]
    _ ≤ _ := add_le_add le_rfl (mul_le_mul_of_nonneg_right hm (sub_nonneg.mpr hq))

/-- Q.C. With a fixed median threshold and tail mass, the mean can be any t > 0. -/
theorem quantile_fixed_mass_example (t : ℝ) (ht : 0 < t) :
    let s : Finset Bool := {false, true}
    let w := fun _ : Bool => (1 : ℝ) / 2
    let c := fun i : Bool => if i then t + t else 0
    let T := s.filter (fun i => ¬ c i ≤ 0)
    (∀ i ∈ s, 0 ≤ w i ∧ 0 ≤ c i) ∧ (∑ i ∈ s, w i) = 1 ∧
    (∑ i ∈ T, w i) = 1 / 2 ∧ (∑ i ∈ T, w i * c i) = t ∧
    (∑ i ∈ s, w i * c i) = t := by
  intro s w c T
  have hp := add_pos ht ht
  have tail : T = {true} := by
    ext i
    cases i <;> simp [T, s, c, ht]
  have h : (1 : ℝ) / 2 * (t + t) = t := by
    rw [mul_add, ← add_mul, add_halves, one_mul]
  refine ⟨?_, ?_, ?_⟩
  · intro i _
    exact ⟨half_pos zero_lt_one |>.le, by cases i <;> simp [c, hp.le]⟩
  · simp [s, w, add_halves]
  · simp [tail, s, w, c, h, -one_div]

end EnincaCrypto
