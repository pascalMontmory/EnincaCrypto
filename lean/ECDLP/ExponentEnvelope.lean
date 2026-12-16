import Mathlib.Data.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp

/-! Independent real-variable analysis of the expression following (10.5)
in K. Zhang's proof guide, revision 90fe9f2. No algorithm is assumed here. -/
namespace ExponentEnvelope

noncomputable def cost (a b x : ℝ) : ℝ := max (a / x) (b / x + x / 2)

theorem gap (a b x t : ℝ) (hx : 0 < x) (ht : t^2 = 2*b) :
    t + (x-t)^2 / (2*x) ≤ cost a b x := by
  apply le_trans _ (le_max_right _ _)
  field_simp
  rw [mul_comm x 2]
  apply div_le_div_of_nonneg_right _ (by positivity)
  nlinarith

theorem unique_min (a b t : ℝ) (ht : 0 < t) (hs : t^2 = 2*b)
    (ha : a ≤ 2*b) (x : ℝ) (hx : 0 < x) :
    cost a b x ≤ t ↔ x = t := by
  constructor
  · intro h
    have h' := (gap a b x t hx hs).trans h
    have h0 : (x-t)^2 / (2*x) ≤ 0 := by linarith
    have h1 := (div_le_iff (by positivity : 0 < 2*x)).mp h0
    nlinarith [sq_nonneg (x-t)]
  · rintro rfl
    unfold cost
    apply max_le
    · exact (div_le_iff ht).mpr (by nlinarith)
    · field_simp
      apply (div_le_iff (by positivity)).mpr
      nlinarith

theorem sqrt12_min (x : ℝ) (hx : 0 < x) :
    cost 10 6 x ≤ Real.sqrt 12 ↔ x = Real.sqrt 12 := by
  apply unique_min _ _ _ (by positivity) _ (by norm_num) _ hx
  rw [Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 12)]
  norm_num

theorem improvement_iff (a b t : ℝ) (ht : 0 < t) (ha : a < t^2) :
    (∃ x : ℝ, 0 < x ∧ cost a b x < t) ↔ 2*b < t^2 := by
  constructor
  · rintro ⟨x, hx, h⟩
    have h' := (max_lt_iff.mp h).2
    have h1 := (div_lt_iff hx).mp (lt_sub_iff_add_lt.mpr h')
    nlinarith [sq_nonneg (x-t)]
  · intro hb
    refine ⟨t, ht, max_lt_iff.mpr ⟨(div_lt_iff ht).mpr (by nlinarith), ?_⟩⟩
    exact lt_sub_iff_add_lt.mp ((div_lt_iff ht).mpr (by nlinarith))

open Filter

theorem eventually_below_linear (c r : ℝ) (hc : 0 < c) (hr : 0 < r) :
    ∀ᶠ n : ℝ in atTop, c * Real.sqrt (n * Real.log n) < r * n := by
  filter_upwards [Real.isLittleO_log_id_atTop.bound (show 0 < (r/(2*c))^2 by positivity),
    eventually_gt_atTop (1:ℝ)] with n h hn
  have hn0 : 0 < n := by linarith
  simp only [id_eq, Real.norm_eq_abs, abs_of_pos hn0, abs_of_pos (Real.log_pos hn)] at h
  have hl := mul_le_mul_of_nonneg_left h hn0.le
  rw [mul_comm c, ← lt_div_iff hc]
  apply Real.sqrt_lt' (by positivity) |>.mpr
  apply lt_of_le_of_lt hl
  rw [show n * ((r / (2*c))^2 * n) = (r*n/c)^2 / 4 by field_simp; ring]
  linarith [sq_pos_of_pos (show 0 < r*n/c by positivity)]

theorem crossing_min (a b t : ℝ) (ht : 0 < t) (hs : t^2 = 2*(a-b))
    (ha0 : 0 < a) (ha : 2*b ≤ a) (x : ℝ) (hx : 0 < x) :
    cost a b x ≤ a/t ↔ x = t := by
  constructor
  · intro h
    obtain ⟨hl, hr⟩ := max_le_iff.mp h
    have htx := le_of_mul_le_mul_left ((div_le_div_iff hx ht).mp hl) ha0
    by_contra hne
    have hd : 0 < x-t := sub_pos.mpr (lt_of_le_of_ne htx (Ne.symm hne))
    have hp : 0 < x*t-2*b := by nlinarith [mul_pos hd ht]
    have h1 := (div_le_iff hx).mp (le_sub_iff_add_le.mpr hr)
    have h2 := mul_le_mul_of_nonneg_right h1 ht.le
    rw [mul_right_comm (a/t - x/2) x t, sub_mul, div_mul_cancel₀ _ ht.ne'] at h2
    nlinarith only [h2, mul_pos hd hp, congrArg (fun y : ℝ => y*x) hs]
  · rintro rfl
    refine max_le le_rfl ((le_div_iff ht).mpr ?_)
    rw [add_mul, div_mul_cancel₀ _ ht.ne']
    nlinarith

theorem eventual_exp_comparison (c r : ℝ) (hc : 0 < c) (hr : 0 < r) :
    ∀ᶠ n : ℝ in atTop, Real.exp (c * Real.sqrt (n * Real.log n)) < Real.exp (r*n) :=
  (eventually_below_linear c r hc hr).mono fun _ h => Real.exp_lt_exp.mpr h

theorem zero_counterexample :
    (1:ℝ) ≠ 2 ∧ cost 0 (-2) 1 = 0 ∧ cost 0 (-2) 2 = 0 := by
  norm_num [cost, max_def]

open Topology

theorem log_sum_rate (u v d s : ℕ → ℝ) (p q : ℝ)
    (hu : ∀ᶠ n in atTop, 0 < u n) (hv : ∀ᶠ n in atTop, 0 < v n)
    (hd : ∀ᶠ n in atTop, 0 < d n) (hs : Tendsto s atTop atTop)
    (hp : Tendsto (fun n => Real.log (u n) / s n) atTop (𝓝 p))
    (hq : Tendsto (fun n => Real.log (v n) / s n) atTop (𝓝 q))
    (hz : Tendsto (fun n => Real.log (d n) / s n) atTop (𝓝 0)) :
    Tendsto (fun n => Real.log (d n * (u n + v n)) / s n) atTop (𝓝 (max p q)) := by
  have he : Tendsto (fun n => Real.log 2 / s n) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop hs
  have hm := hz.add (hp.max hq)
  rw [zero_add] at hm
  have htop := hm.add he
  rw [add_zero] at htop
  apply tendsto_of_tendsto_of_tendsto_of_le_of_le' hm htop
  · filter_upwards [hu, hv, hd, hs.eventually (eventually_gt_atTop 0)] with n a b c e
    rw [Real.log_mul c.ne' (add_pos a b).ne', add_div]
    exact add_le_add_left (max_le
      (div_le_div_of_nonneg_right (Real.log_le_log a (le_add_of_nonneg_right b.le)) e.le)
      (div_le_div_of_nonneg_right (Real.log_le_log b (le_add_of_nonneg_left a.le)) e.le)) _
  · filter_upwards [hu, hv, hd, hs.eventually (eventually_gt_atTop 0)] with n a b c e
    rw [Real.log_mul c.ne' (add_pos a b).ne', add_div, add_assoc]
    apply add_le_add_left
    have h : Real.log (u n + v n) ≤ Real.log (max (u n) (v n) * 2) :=
      Real.log_le_log (add_pos a b) (by linarith [le_max_left (u n) (v n), le_max_right (u n) (v n)])
    rw [Real.log_mul (ne_of_gt (lt_of_lt_of_le a (le_max_left _ _))) (by norm_num)] at h
    apply le_trans (div_le_div_of_nonneg_right h e.le)
    rw [add_div]
    apply add_le_add_right
    rcases le_total (u n) (v n) with h' | h'
    · rw [max_eq_right h']
      exact le_max_right _ _
    · rw [max_eq_left h']
      exact le_max_left _ _

end ExponentEnvelope
