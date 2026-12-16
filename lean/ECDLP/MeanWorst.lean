import ECDLP.CostTransfer

/-! Finite weighted costs. No assumption of a particular machine or algorithm.
Normalization is needed for a probabilistic interpretation, not for every inequality. -/
namespace MeanWorst
open Filter Topology CostTransfer
open scoped BigOperators

noncomputable def mean (S : Finset ℕ) (w c : ℕ → ℝ) : ℝ :=
  ∑ i ∈ S, w i * c i

variable {S A : Finset ℕ} {w c : ℕ → ℝ} {M K : ℝ}

theorem mean_le_cap (hw : ∀ i ∈ S, 0 ≤ w i) (hn : ∑ i ∈ S, w i = 1)
    (h : ∀ i ∈ S, c i ≤ M) : mean S w c ≤ M := by
  calc
    mean S w c ≤ ∑ i ∈ S, w i * M :=
      Finset.sum_le_sum fun i hi => mul_le_mul_of_nonneg_left (h i hi) (hw i hi)
    _ = M := by rw [← Finset.sum_mul, hn, one_mul]

theorem event_bound (hw : ∀ i ∈ S, 0 ≤ w i) (hc : ∀ i ∈ S, 0 ≤ c i)
    (ha : A ⊆ S) (h : ∀ i ∈ A, M ≤ c i) :
    (∑ i ∈ A, w i) * M ≤ mean S w c := by
  rw [Finset.sum_mul]
  exact (Finset.sum_le_sum fun i hi =>
    mul_le_mul_of_nonneg_left (h i hi) (hw i (ha hi))).trans
      (Finset.sum_le_sum_of_subset_of_nonneg ha fun i hi _ => mul_nonneg (hw i hi) (hc i hi))

theorem uniform_factor_iff (hw : ∀ i ∈ S, 0 ≤ w i) (hk : 0 ≤ K) :
    (∀ f : ℕ → ℝ, (∀ i ∈ S, 0 ≤ f i) → ∀ i ∈ S, f i ≤ K * mean S w f) ↔
      ∀ i ∈ S, 1 ≤ K * w i := by
  constructor
  · intro h i hi
    have H := h (fun j => if i = j then 1 else 0)
      (fun j _ => by dsimp; split <;> norm_num) i hi
    simpa [mean, mul_ite, hi] using H
  · intro h f hf i hi
    have H : w i * f i ≤ mean S w f :=
      Finset.single_le_sum (f := fun j => w j * f j)
        (fun j hj => mul_nonneg (hw j hj) (hf j hj)) hi
    calc
      f i ≤ K * w i * f i := by
        simpa using mul_le_mul_of_nonneg_right (h i hi) (hf i hi)
      _ ≤ K * mean S w f := by rw [mul_assoc]; exact mul_le_mul_of_nonneg_left H hk

variable {s k m : ℕ → ℝ} {p q : ℝ}

theorem peak_rate (hs : Tendsto s atTop atTop)
    (sets peaks : ℕ → Finset ℕ) (weights costs : ℕ → ℕ → ℝ)
    (hw : ∀ᶠ n in atTop, ∀ i ∈ sets n, 0 ≤ weights n i)
    (hc : ∀ᶠ n in atTop, ∀ i ∈ sets n, 0 ≤ costs n i)
    (ha : ∀ᶠ n in atTop, peaks n ⊆ sets n)
    (hp : ∀ᶠ n in atTop, ∀ i ∈ peaks n, m n ≤ costs n i)
    (hm : Positive m)
    (hmass : ∀ᶠ n in atTop, 1 ≤ k n * (∑ i ∈ peaks n, weights n i))
    (hk : Upper s k q)
    (he : Upper s (fun n => mean (sets n) (weights n) (costs n)) p) :
    Upper s m (q+p) := by
  apply dominated hs (product hk he) hm
  filter_upwards [hw, hc, ha, hp, hm, hmass, hk.1] with n a b d e f g h
  have H := mul_le_mul_of_nonneg_right g f.le
  rw [one_mul, mul_assoc] at H
  exact H.trans (mul_le_mul_of_nonneg_left (event_bound a b d e) h.le)

noncomputable def weight (R : ℝ) (i : ℕ) := if i = 0 then R⁻¹ else 1 - R⁻¹
noncomputable def charge (R : ℝ) (i : ℕ) := if i = 0 then R else 0

theorem rare_pair (R : ℝ) (hr : 1 < R) :
    (∀ i ∈ Finset.range 2, 0 < weight R i) ∧
    (∑ i ∈ Finset.range 2, weight R i) = 1 ∧
    (∀ i ∈ Finset.range 2, 0 ≤ charge R i ∧ charge R i ≤ R) ∧
    charge R 0 = R ∧ mean (Finset.range 2) (weight R) (charge R) = 1 := by
  have hr0 : 0 < R := by linarith
  refine ⟨?_, ?_, ?_, rfl, ?_⟩
  · intro i _
    unfold weight
    split
    · exact inv_pos.mpr hr0
    · rw [inv_eq_one_div]
      exact sub_pos.mpr ((div_lt_iff hr0).mpr (by simpa using hr))
  · simp [Finset.sum_range_succ, weight]
  · intro i _
    unfold charge
    split <;> constructor <;> linarith
  · simp [mean, Finset.sum_range_succ, weight, charge, hr0.ne']

theorem separation (hs : Tendsto s atTop atTop) (hp : 0 < p) :
    Upper s (fun n => mean (Finset.range 2) (weight (Real.exp (p*s n)))
      (charge (Real.exp (p*s n)))) 0 ∧
    Tendsto (fun n => Real.log (charge (Real.exp (p*s n)) 0) / s n) atTop (𝓝 p) ∧
    ¬ Upper s (fun n => charge (Real.exp (p*s n)) 0) 0 := by
  have h : ∀ᶠ n in atTop, mean (Finset.range 2) (weight (Real.exp (p*s n)))
      (charge (Real.exp (p*s n))) = 1 := by
    filter_upwards [hs.eventually (eventually_gt_atTop 0)] with n a
    exact (rare_pair _ (Real.one_lt_exp_iff.mpr (mul_pos hp a))).2.2.2.2
  refine ⟨?_, exp_rate hs p, ?_⟩
  · apply dominated hs (constant hs zero_lt_one)
    · filter_upwards [h] with n a using a.symm ▸ zero_lt_one
    · filter_upwards [h] with n a using a.le
  · intro hu
    obtain ⟨n, a, b⟩ := ((hu.2 p hp).and (hs.eventually (eventually_gt_atTop 0))).exists
    simp [charge, Real.log_exp, b.ne'] at a

theorem tail_decay (hs : Tendsto s atTop atTop)
    (sets tails : ℕ → Finset ℕ) (weights costs : ℕ → ℕ → ℝ)
    (hw : ∀ᶠ n in atTop, ∀ i ∈ sets n, 0 ≤ weights n i)
    (hc : ∀ᶠ n in atTop, ∀ i ∈ sets n, 0 ≤ costs n i)
    (ha : ∀ᶠ n in atTop, tails n ⊆ sets n)
    (ht : ∀ᶠ n in atTop, ∀ i ∈ tails n, Real.exp (q*s n) ≤ costs n i)
    (he : Upper s (fun n => mean (sets n) (weights n) (costs n)) p)
    (d : ℝ) (hd : 0 < d) (hgap : p+d < q) :
    ∀ᶠ n in atTop, (∑ i ∈ tails n, weights n i) < Real.exp (-d*s n) ∧ Real.exp (-d*s n) < 1 := by
  filter_upwards [hw, hc, ha, ht, he.1, he.2 (q-d) (by linarith),
    hs.eventually (eventually_gt_atTop 0)] with n a b c e f g h
  refine ⟨?_, Real.exp_lt_one_iff.mpr (mul_neg_of_neg_of_pos (neg_neg_of_pos hd) h)⟩
  have H := (Real.log_lt_iff_lt_exp f).mp ((div_lt_iff h).mp g)
  apply lt_of_mul_lt_mul_right _ (Real.exp_pos (q*s n)).le
  rw [← Real.exp_add, show -d*s n + q*s n = (q-d)*s n by ring]
  exact lt_of_le_of_lt (event_bound a b c e) H

end MeanWorst
