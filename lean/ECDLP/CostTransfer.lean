import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.Linarith

/-! Upper logarithmic rates for positive real costs on a common scale.
The inequalities connecting charges to a trace are explicit hypotheses. -/
namespace CostTransfer
open Filter Topology
open scoped BigOperators

def Positive (f : ℕ → ℝ) : Prop := ∀ᶠ n in atTop, 0 < f n

def Upper (s f : ℕ → ℝ) (p : ℝ) : Prop :=
  Positive f ∧ ∀ r > p, ∀ᶠ n in atTop, Real.log (f n) / s n < r

variable {s f g m : ℕ → ℝ} {p q : ℝ}

theorem of_limit (hf : Positive f)
    (h : Tendsto (fun n => Real.log (f n) / s n) atTop (𝓝 p)) :
    Upper s f p :=
  ⟨hf, (tendsto_order.mp h).2⟩

theorem dominated (hs : Tendsto s atTop atTop) (hg : Upper s g p)
    (hf : Positive f) (h : ∀ᶠ n in atTop, f n ≤ g n) : Upper s f p := by
  refine ⟨hf, fun r hr => ?_⟩
  filter_upwards [hf, h, hg.2 r hr, hs.eventually (eventually_gt_atTop 0)] with n a b c d
  exact lt_of_le_of_lt (div_le_div_of_nonneg_right (Real.log_le_log a b) d.le) c

theorem product (hf : Upper s f p) (hg : Upper s g q) :
    Upper s (fun n => f n * g n) (p+q) := by
  constructor
  · filter_upwards [hf.1, hg.1] with n a b using mul_pos a b
  intro r hr
  filter_upwards [hf.1, hg.1, hf.2 ((r+p-q)/2) (by linarith),
    hg.2 ((r+q-p)/2) (by linarith)] with n a b c d
  rw [Real.log_mul a.ne' b.ne', add_div]
  linarith

theorem sum (hs : Tendsto s atTop atTop) (hf : Upper s f p) (hg : Upper s g q) :
    Upper s (fun n => f n + g n) (max p q) := by
  constructor
  · filter_upwards [hf.1, hg.1] with n a b using add_pos a b
  intro r hr
  have he : Tendsto (fun n => Real.log 2 / s n) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop hs
  let t := (max p q + r)/2
  have ht : max p q < t := by dsimp [t]; linarith
  have ht' : 0 < r-t := by dsimp [t]; linarith
  filter_upwards [hf.1, hg.1, hf.2 t (lt_of_le_of_lt (le_max_left _ _) ht),
    hg.2 t (lt_of_le_of_lt (le_max_right _ _) ht), (tendsto_order.mp he).2 _ ht',
    hs.eventually (eventually_gt_atTop 0)] with n a b c d e k
  have h : Real.log (f n + g n) ≤ Real.log (max (f n) (g n) * 2) :=
    Real.log_le_log (add_pos a b) (by linarith [le_max_left (f n) (g n), le_max_right (f n) (g n)])
  rw [Real.log_mul (ne_of_gt (lt_of_lt_of_le a (le_max_left _ _))) (by norm_num)] at h
  apply lt_of_le_of_lt (div_le_div_of_nonneg_right h k.le)
  rw [add_div]
  rcases le_total (f n) (g n) with h' | h'
  · rw [max_eq_right h']
    linarith
  · rw [max_eq_left h']
    linarith

theorem constant (hs : Tendsto s atTop atTop) {c : ℝ} (hc : 0 < c) :
    Upper s (fun _ => c) 0 :=
  of_limit (eventually_of_forall fun _ => hc) (tendsto_const_nhds.div_atTop hs)

theorem ceil_bound (hs : Tendsto s atTop atTop) (hf : Upper s f p) :
    Upper s (fun n => (⌈f n⌉₊ : ℝ)) (max p 0) := by
  apply dominated hs (sum hs hf (constant hs zero_lt_one))
  · filter_upwards [hf.1] with n h using lt_of_lt_of_le h (Nat.le_ceil _)
  · filter_upwards [hf.1] with n h using (Nat.ceil_lt_add_one h.le).le

theorem trace_bound (hs : Tendsto s atTop atTop) (hm : Positive m)
    (length : ℕ → ℕ) (price steps : ℕ → ℕ → ℝ)
    (hf : Upper s (fun n => ∑ i ∈ Finset.range (length n), price n i) p)
    (hg : Upper s g q) (overhead : ℕ → ℝ) (b : ℝ) (hb : Upper s overhead b)
    (localBound : ∀ᶠ n in atTop, ∀ i ∈ Finset.range (length n), steps n i ≤ g n * price n i)
    (coverage : ∀ᶠ n in atTop, m n ≤ (∑ i ∈ Finset.range (length n), steps n i) + overhead n) :
    Upper s m (max (q+p) b) := by
  apply dominated hs (sum hs (product hg hf) hb) hm
  filter_upwards [localBound, coverage] with n a c
  rw [Finset.mul_sum]
  exact c.trans (add_le_add_right (Finset.sum_le_sum a) _)

theorem exp_rate (hs : Tendsto s atTop atTop) (r : ℝ) :
    Tendsto (fun n => Real.log (Real.exp (r*s n)) / s n) atTop (𝓝 r) := by
  apply Tendsto.congr' _ tendsto_const_nhds
  filter_upwards [hs.eventually (eventually_gt_atTop 0)] with n h
  rw [Real.log_exp, mul_div_cancel_right₀ _ h.ne']

theorem strict_majorant (hs : Tendsto s atTop atTop) (hp : 0 < p) :
    (∀ᶠ n in atTop, (1:ℝ) ≤ Real.exp (p*s n)) ∧
    ¬ Tendsto (fun n => Real.log 1 / s n) atTop (𝓝 p) := by
  constructor
  · filter_upwards [hs.eventually (eventually_gt_atTop 0)] with n h
    exact Real.one_le_exp (mul_pos hp h).le
  · intro h
    have hz : Tendsto (fun n => Real.log 1 / s n) atTop (𝓝 0) :=
      tendsto_const_nhds.div_atTop hs
    exact hp.ne (tendsto_nhds_unique hz h)

theorem same_rate_iff (hf : Positive f) (hm : Positive m)
    (hp : Tendsto (fun n => Real.log (f n) / s n) atTop (𝓝 p)) :
    Tendsto (fun n => Real.log (m n) / s n) atTop (𝓝 p) ↔
    Tendsto (fun n => Real.log (m n / f n) / s n) atTop (𝓝 0) := by
  constructor
  · intro h
    have hh := h.sub hp
    rw [sub_self] at hh
    apply hh.congr'
    filter_upwards [hf, hm] with n a b
    rw [Real.log_div b.ne' a.ne', sub_div]
  · intro h
    have hh := h.add hp
    rw [zero_add] at hh
    apply hh.congr'
    filter_upwards [hf, hm] with n a b
    rw [Real.log_div b.ne' a.ne', sub_div, sub_add_cancel]

theorem missing_overhead (hs : Tendsto s atTop atTop) (hp : 0 < p) :
    Upper s (fun _ => 1) 0 ∧
    ¬ Upper s (fun n => 1 + Real.exp (p*s n)) 0 := by
  refine ⟨constant hs zero_lt_one, fun h => ?_⟩
  obtain ⟨n, hn, he⟩ := ((h.2 p hp).and (hs.eventually (eventually_gt_atTop 0))).exists
  have hle := Real.log_le_log (Real.exp_pos (p*s n))
    (show Real.exp (p*s n) ≤ 1 + Real.exp (p*s n) by linarith)
  rw [Real.log_exp] at hle
  exact (not_lt_of_ge hle) ((div_lt_iff he).mp hn)

end CostTransfer
