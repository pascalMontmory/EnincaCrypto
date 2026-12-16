import ECDLP.CostTransfer

/-! A logarithmic rate for each fixed input need not hold uniformly in the input. -/
namespace EnincaCrypto
open Filter CostTransfer

def Uniform (s : ℕ → ℝ) (f : ℕ → ℕ → ℝ) (p : ℝ) : Prop :=
  ∀ r > p, ∀ᶠ n in atTop, ∀ i, 0 < f i n ∧ Real.log (f i n) / s n < r

theorem uniform_selection {s : ℕ → ℝ} {f : ℕ → ℕ → ℝ} {p : ℝ}
    (h : Uniform s f p) (index : ℕ → ℕ) :
    Upper s (fun n => f (index n) n) p := by
  constructor
  · filter_upwards [h (p+1) (by linarith)] with n a using (a (index n)).1
  · intro r hr
    filter_upwards [h r hr] with n a using (a (index n)).2

theorem uniform_iff_selections (s : ℕ → ℝ) (f : ℕ → ℕ → ℝ) (p : ℝ) :
    Uniform s f p ↔ ∀ index : ℕ → ℕ, Upper s (fun n => f (index n) n) p := by
  refine ⟨uniform_selection, ?_⟩
  intro h r hr
  classical
  let Good := fun n i => 0 < f i n ∧ Real.log (f i n) / s n < r
  let index := fun n => if bad : ∃ i, ¬ Good n i then Classical.choose bad else 0
  filter_upwards [(h index).1, (h index).2 r hr] with n a b
  have good : Good n (index n) := ⟨a,b⟩
  intro i
  by_contra hi
  have bad : ∃ j, ¬ Good n j := ⟨i,hi⟩
  exact (Classical.choose_spec bad) (by simpa only [index, dif_pos bad] using good)

noncomputable def spike (s : ℕ → ℝ) (p : ℝ) (i n : ℕ) : ℝ :=
  if i = n then Real.exp (p*s n) else 1

theorem fixed_input (s : ℕ → ℝ) (p : ℝ) (i : ℕ) : Upper s (spike s p i) 0 := by
  constructor
  · filter_upwards [eventually_gt_atTop i] with n a
    simp [spike, a.ne]
  · intro r hr
    filter_upwards [eventually_gt_atTop i] with n a
    simpa [spike, a.ne] using hr

theorem moving_input {s : ℕ → ℝ} (hs : Tendsto s atTop atTop)
    {p : ℝ} (hp : 0 < p) : ¬ Uniform s (spike s p) 0 := by
  intro h
  obtain ⟨n, a, b⟩ := ((h p hp).and (hs.eventually (eventually_gt_atTop 0))).exists
  have hbad := (a n).2
  simp [spike, Real.log_exp, b.ne'] at hbad

end EnincaCrypto
