import Mathlib.Data.Real.Basic
import Mathlib.Algebra.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
Exact algebra used by the small-field/block-FFT encoding.
This file does not formalize Linnik's theorem, the whole network, the
contraction recursion, its asymptotics, or any ECDLP running time.
-/

open scoped BigOperators

namespace ECDLPArithmetic

/-- The phase identity underlying a Cooley--Tukey split. -/
theorem cooley_tukey_phase {K : Type*} [CommMonoid K]
    (w : K) (a b j₁ j₂ t₁ t₂ : ℕ) (hw : w^(a*b) = 1) :
    w^((b*j₁+j₂)*(t₁+a*t₂)) =
      (w^b)^(j₁*t₁) * w^(j₂*t₁) * (w^a)^(j₂*t₂) := by
  have hexp : (b*j₁+j₂)*(t₁+a*t₂) =
      b*(j₁*t₁) + j₂*t₁ + a*(j₂*t₂) + (a*b)*(j₁*t₂) := by ring
  rw [hexp, pow_add, pow_mul, hw, one_pow, mul_one]
  simp only [pow_add, pow_mul]

/-- The corresponding two-stage transform, with a rectangular input
indexing. The natural input index is b*j₁+j₂. -/
theorem cooley_tukey_sum {K : Type*} [CommSemiring K]
    (w : K) (a b t₁ t₂ : ℕ) (x : ℕ → ℕ → K) (hw : w^(a*b) = 1) :
    (∑ j₂ ∈ Finset.range b, ∑ j₁ ∈ Finset.range a,
      x j₁ j₂ * w^((b*j₁+j₂)*(t₁+a*t₂))) =
    ∑ j₂ ∈ Finset.range b,
      ((∑ j₁ ∈ Finset.range a, x j₁ j₂ * (w^b)^(j₁*t₁)) *
        w^(j₂*t₁)) * (w^a)^(j₂*t₂) := by
  apply Finset.sum_congr rfl
  intro j₂ _
  simp only [Finset.sum_mul]
  apply Finset.sum_congr rfl
  intro j₁ _
  rw [cooley_tukey_phase w a b j₁ j₂ t₁ t₂ hw]
  ring

/-- Exact product evaluation before carrying; no modular or floating
point approximation is involved. -/
theorem product_as_weighted_convolution {K : Type*} [CommSemiring K]
    (B : K) (n : ℕ) (a b : ℕ → K) :
    (∑ i ∈ Finset.range n, a i * B^i) *
      (∑ j ∈ Finset.range n, b j * B^j) =
    ∑ i ∈ Finset.range n, ∑ j ∈ Finset.range n,
      (a i * b j) * B^(i+j) := by
  rw [Finset.sum_mul]
  simp only [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  rw [pow_add]
  ring

/-- A residue smaller than the modulus lifts to a unique natural number. -/
theorem bounded_residue_unique (p x y : ℕ) (hx : x < p) (hy : y < p)
    (h : x % p = y % p) : x = y := by
  simpa only [Nat.mod_eq_of_lt hx, Nat.mod_eq_of_lt hy] using h

/-- Carry constraints telescope, including both boundary carries. -/
theorem carry_telescope (B : ℤ) (c z k : ℕ → ℤ) (n : ℕ)
    (h : ∀ i < n, c i + k i = z i + B*k (i+1)) :
    (∑ i ∈ Finset.range n, c i * B^i) + k 0 =
      (∑ i ∈ Finset.range n, z i * B^i) + k n * B^n := by
  induction n with
  | zero => simp
  | succ n ih =>
    have hi := ih (fun i hi => h i (Nat.lt_succ_of_lt hi))
    have hn := h n (Nat.lt_succ_self n)
    rw [Finset.sum_range_succ, Finset.sum_range_succ, pow_succ]
    calc
      _ = ((∑ i ∈ Finset.range n, c i * B^i) + k 0) + c n * B^n := by ring
      _ = ((∑ i ∈ Finset.range n, z i * B^i) + k n * B^n) + c n * B^n := by rw [hi]
      _ = (∑ i ∈ Finset.range n, z i * B^i) + (c n + k n) * B^n := by ring
      _ = (∑ i ∈ Finset.range n, z i * B^i) + (z n + B*k (n+1)) * B^n := by rw [hn]
      _ = _ := by ring

/-- These are exponent inequalities only, not finite-size packing bounds. -/
theorem proposed_parameters :
    4*(1/128 : ℝ) < 1/8 ∧
    (1/8 : ℝ) + 96*(1/128 : ℝ) < 1 ∧
    1 + 4*(1/128 : ℝ) < 4 := by norm_num

/-- Within this sufficient parameter region, epsilon is below 1/100.
This is not a lower bound for other contraction constructions. -/
theorem packing_parameter_ceiling (δ ε : ℝ)
    (hdegree : 4*ε < δ) (hpacking : δ + 96*ε < 1) : ε < 1/100 := by
  linarith

/-- Cost tradeoff for the normalized edge-bound model. Here A includes
the fixed wiring cost, with 0 <= A <= 6. This does not bound ECDLP. -/
theorem block_count_tradeoff (q A : ℝ) (hq : 2 ≤ q)
    (hA : 0 ≤ A) (hA6 : A ≤ 6) :
    2*(6+A)^2 ≤ (3*q+A)^2*q/(q-1) := by
  have hden : 0 < q-1 := by linarith
  have hq2 : 4 ≤ q^2 := by nlinarith
  have hterm : 0 ≤ 9*q^2 + (18+6*A)*q - (6+A)^2 := by
    have hprod : 0 ≤ (18+6*A)*(q-2) := mul_nonneg (by linarith) (by linarith)
    have hAsq : A^2 ≤ 36 := by nlinarith
    nlinarith
  have hprod := mul_nonneg (show 0 ≤ q-2 by linarith) hterm
  apply (le_div_iff hden).mpr
  nlinarith

end ECDLPArithmetic

#print axioms ECDLPArithmetic.cooley_tukey_phase
#print axioms ECDLPArithmetic.cooley_tukey_sum
#print axioms ECDLPArithmetic.product_as_weighted_convolution
#print axioms ECDLPArithmetic.bounded_residue_unique
#print axioms ECDLPArithmetic.carry_telescope
#print axioms ECDLPArithmetic.proposed_parameters
#print axioms ECDLPArithmetic.packing_parameter_ceiling
#print axioms ECDLPArithmetic.block_count_tradeoff
