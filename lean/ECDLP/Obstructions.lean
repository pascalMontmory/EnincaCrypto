import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Real.Basic
import Mathlib.Algebra.BigOperators.Group.Finset
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp

/-!
Exact obstructions to two proposed compression steps. This file does not
formalize an elliptic curve, the ETH algorithm, or a cryptanalytic speedup.
-/

open scoped BigOperators

namespace ECDLPCompression

/-- The two-term exponent envelope is minimized at m=t. This is a bound
on this expression, not a lower bound on the true cost of ECDLP. -/
theorem exponent_balance_bound (b m t : ℝ) (hb : 0 ≤ b)
    (hm : 0 < m) (ht : 0 < t) :
    2*b/t ≤ b/m + m*b/t^2 := by
  have hid : b/m + m*b/t^2 - 2*b/t = b*(m-t)^2/(m*t^2) := by
    field_simp [ne_of_gt hm, ne_of_gt ht]
    ring
  have hnonneg : 0 ≤ b*(m-t)^2/(m*t^2) :=
    div_nonneg (mul_nonneg hb (sq_nonneg _))
      (le_of_lt (mul_pos hm (sq_pos_of_pos ht)))
  linarith

theorem exponent_balance_attained (b t : ℝ) (ht : 0 < t) :
    b/t + t*b/t^2 = 2*b/t := by
  have ht0 : t ≠ 0 := ne_of_gt ht
  field_simp
  ring

/-- The third summation polynomial for y^2 = x^3 + 7. -/
def semaev3 {K : Type*} [CommRing K] (x y z : K) : K :=
  x^2*y^2 + x^2*z^2 + y^2*z^2 - 2*x*y*z*(x+y+z) - 28*(x+y+z)

/-- Compression into elementary symmetric functions is exact. It does not
solve the factor-base membership constraints. -/
theorem semaev3_symmetric {K : Type*} [CommRing K] (x y z : K) :
    semaev3 x y z = (x*y + x*z + y*z)^2 - 4*(x+y+z)*(x*y*z+7) := by
  unfold semaev3
  ring

/-- A CM orbit gives an automatic zero of S3, independent of its scalar.
This certificate carries no constraint on the unknown scalar. -/
theorem cm_orbit_automatic_zero {K : Type*} [CommRing K]
    (beta x : K) (hb : beta^2 + beta + 1 = 0) :
    semaev3 x (beta*x) (beta^2*x) = 0 := by
  have he1 : x + beta*x + beta^2*x = 0 := by
    calc
      _ = (beta^2 + beta + 1)*x := by ring
      _ = 0 := by rw [hb]; simp
  have he2 : x*(beta*x) + x*(beta^2*x) + (beta*x)*(beta^2*x) = 0 := by
    calc
      _ = beta*(beta^2 + beta + 1)*x^2 := by ring
      _ = 0 := by rw [hb]; simp
  rw [semaev3_symmetric, he1, he2]
  ring

/-- A missing coordinate can always be chosen to make the parity even. -/
theorem even_completion {I : Type*} [Fintype I] [DecidableEq I]
    (S : Finset I) (a : I → ZMod 2) (j : I) (hj : j ∉ S) :
    ∃ b : I → ZMod 2, (∀ i ∈ S, b i = a i) ∧ (∑ i, b i) = 0 := by
  classical
  refine ⟨Function.update a j (-∑ i ∈ Finset.univ \ {j}, a i), ?_, ?_⟩
  · intro i hi
    have hij : i ≠ j := by
      intro h
      subst i
      exact hj hi
    simp [Function.update, hij]
  · rw [Finset.sum_update_of_mem (Finset.mem_univ j)]
    simp

/-- A constraint that ignores one coordinate and accepts every even-parity
assignment must accept every assignment. It cannot filter odd parity. -/
theorem local_constraint_is_trivial {I : Type*} [Fintype I] [DecidableEq I]
    (S : Finset I) (accept : (I → ZMod 2) → Prop)
    (hlocal : ∀ a b, (∀ i ∈ S, a i = b i) → (accept a ↔ accept b))
    (heven : ∀ a, (∑ i, a i) = 0 → accept a)
    (j : I) (hj : j ∉ S) : ∀ a, accept a := by
  intro a
  obtain ⟨b, hab, hb⟩ := even_completion S a j hj
  exact (hlocal b a hab).mp (heven b hb)

/-- A CNF clause excludes exactly the assignments agreeing with `pattern`
on its support. This includes every normalized non-tautological clause. -/
def clause {I : Type*} (S : Finset I) (pattern a : I → ZMod 2) : Prop :=
  ∃ i ∈ S, a i ≠ pattern i

/-- No non-tautological clause omitting a bit is implied by even parity. -/
theorem short_clause_not_implied {I : Type*} [Fintype I] [DecidableEq I]
    (S : Finset I) (pattern : I → ZMod 2) (j : I) (hj : j ∉ S) :
    ∃ a : I → ZMod 2, (∑ i, a i) = 0 ∧ ¬ clause S pattern a := by
  obtain ⟨a, ha, heven⟩ := even_completion S pattern j hj
  refine ⟨a, heven, ?_⟩
  rintro ⟨i, hi, hne⟩
  exact hne (ha i hi)

/-- Complementary nonzero scalar representatives modulo an odd order have
opposite parity. The range condition is needed for natural subtraction. -/
theorem negation_flips_parity (n d : ℕ) (hn : n % 2 = 1) (hd : d ≤ n) :
    (n - d) % 2 ≠ d % 2 := by
  omega

/-- The same binary prediction cannot identify both opposite labels. -/
theorem invariant_predictor_pair (u v prediction : Bool) (huv : u ≠ v) :
    (prediction = u ∨ prediction = v) ∧ ¬ (prediction = u ∧ prediction = v) := by
  cases u <;> cases v <;> cases prediction <;> simp_all

end ECDLPCompression

#print axioms ECDLPCompression.semaev3_symmetric
#print axioms ECDLPCompression.exponent_balance_bound
#print axioms ECDLPCompression.exponent_balance_attained
#print axioms ECDLPCompression.cm_orbit_automatic_zero
#print axioms ECDLPCompression.even_completion
#print axioms ECDLPCompression.local_constraint_is_trivial
#print axioms ECDLPCompression.short_clause_not_implied
#print axioms ECDLPCompression.negation_flips_parity
#print axioms ECDLPCompression.invariant_predictor_pair
