import EnincaCrypto.Coverage
import EnincaCrypto.Genesis

/- EC-CB05-Observation, ec-source-observation-v1 §A.
   Boundaries 1..H+1, fixed honest miners. Outside values are never observed. -/
namespace EnincaCrypto

structure Run (H N : ℕ) (B : Type) where
  genesis : B
  honest : Fin N → Prop
  tailAt : ℕ → Fin N → List B
  adopts : ℕ → Fin N → Prop
  initial : ∀ j, honest j → tailAt 1 j = []
  step : ∀ t, 1 ≤ t → t ≤ H → ∀ j, honest j →
    adopts t j ∨ tailAt (t + 1) j = tailAt t j

variable {H N : ℕ} {B Ω I : Type}

def Run.chain (x : Run H N B) (r : ℕ) (j : Fin N) := x.genesis :: x.tailAt r j

def adoption (X : Ω → Run H N B) (w : Ω) (t : ℕ) (c : List B) : Prop :=
  1 ≤ t ∧ t ≤ H ∧ ∃ j, (X w).honest j ∧ (X w).adopts t j ∧ (X w).chain (t + 1) j = c

def reading (X : Ω → Run H N B) (w : Ω) (u : ℕ) (d : List B) : Prop :=
  1 ≤ u ∧ u ≤ H + 1 ∧ ∃ j, (X w).honest j ∧ (X w).chain u j = d

/-- Last source boundary f, with uninterrupted retention through r. -/
theorem state_origin (x : Run H N B) (j : Fin N) (hj : x.honest j)
    (r : ℕ) (lo : 1 ≤ r) (hi : r ≤ H + 1) :
    ∃ f, 1 ≤ f ∧ f ≤ r ∧
      ((f = 1 ∧ x.chain r j = [x.genesis]) ∨
        ∃ t, 1 ≤ t ∧ t < r ∧ f = t + 1 ∧ x.adopts t j) ∧
      (∀ v, f ≤ v → v ≤ r → x.chain v j = x.chain r j) ∧
      (∀ v, f ≤ v → v < r → ¬ x.adopts v j) := by
  induction r, lo using Nat.le_induction with
  | base =>
    refine ⟨1, le_rfl, le_rfl, Or.inl ⟨rfl, ?_⟩, ?_, ?_⟩
    · simp [Run.chain, x.initial j hj]
    · intro v h l
      rw [le_antisymm l h]
    · intro v h l
      omega
  | succ r hr ih =>
    by_cases ha : x.adopts r j
    · refine ⟨r + 1, by omega, le_rfl, Or.inr ⟨r, hr, by omega, rfl, ha⟩, ?_, ?_⟩
      · intro v h l
        rw [le_antisymm l h]
      · intro v h l
        omega
    · have eq : x.chain (r + 1) j = x.chain r j :=
        congrArg (List.cons x.genesis) ((x.step r hr (by omega) j hj).resolve_left ha)
      obtain ⟨f, hf, hfr, src, keep, quiet⟩ := ih (by omega)
      refine ⟨f, hf, by omega, ?_, ?_, ?_⟩
      · rcases src with h | ⟨t, ht, lt, e, a⟩
        · exact Or.inl ⟨h.1, eq.trans h.2⟩
        · exact Or.inr ⟨t, ht, Nat.lt_succ_of_lt lt, e, a⟩
      · intro v h l
        by_cases e : v = r + 1
        · rw [e]
        · exact (keep v h (by omega)).trans eq.symm
      · intro v h l
        by_cases e : v = r
        · exact e.symm ▸ ha
        · exact quiet v h (by omega)

/-- Includes an explicit re-adoption of the genesis chain. -/
theorem history_admissible (X : Ω → Run H N B) (w : Ω) {r u : ℕ} {c d : List B}
    (hd : reading X w u d) (order : r ≤ u) :
    (∃ t, Admissible (adoption X) (reading X) w r t u c d) ↔
      ∃ t, t < r ∧ adoption X w t c := by
  constructor
  · rintro ⟨t, lt, _, ha, _⟩
    exact ⟨t, lt, ha⟩
  · rintro ⟨t, lt, ha⟩
    exact ⟨t, lt, order, ha, hd⟩

theorem observed_admissible (X : Ω → Run H N B) (w : Ω) {r u : ℕ} {c d : List B}
    (hc : reading X w r c) (hd : reading X w u d) (order : r ≤ u) :
    c = [(X w).genesis] ∨ ∃ t, Admissible (adoption X) (reading X) w r t u c d := by
  obtain ⟨lo, hi, j, hj, rfl⟩ := hc
  obtain ⟨f, _, le, src, keep, _⟩ := state_origin (X w) j hj r lo hi
  rcases src with h | ⟨t, ht, lt, rfl, a⟩
  · exact Or.inl h.2
  · apply Or.inr
    apply (history_admissible X w hd order).mpr
    exact ⟨t, lt, ht, by omega, j, hj, a, keep _ le_rfl le⟩

theorem simultaneous_admissible (X : Ω → Run H N B) (w : Ω) {r : ℕ} {c d : List B}
    (hc : reading X w r c) (hd : reading X w r d) (h : c ≠ [(X w).genesis]) :
    ∃ t, Admissible (adoption X) (reading X) w r t r c d :=
  (observed_admissible X w hc hd le_rfl).resolve_left h

theorem initial_prefix (X : Ω → Run H N B) (w : Ω) (k : ℕ) {u : ℕ} {d : List B}
    (hd : reading X w u d) : prune k [(X w).genesis] <+: d := by
  obtain ⟨_, _, j, _, rfl⟩ := hd
  apply (genesis_prefix_iff (X w).genesis k [] ((X w).tailAt u j)).mpr
  cases k with
  | zero => exact ⟨(X w).tailAt u j, rfl⟩
  | succ n =>
    rw [pruneGenesis, if_pos (show [(X w).genesis].length ≤ n + 1 from Nat.succ_le_succ (Nat.zero_le n))]
    exact ⟨(X w).tailAt u j, rfl⟩

theorem observed_prefix {a b : ℕ} (X : Ω → Run H N B)
    (E : ℕ → ℕ → Set Ω) (s r k : I → ℕ) (q : ℝ)
    (valid : 1 ≤ a ∧ a < b ∧ ∀ i, 1 ≤ s i ∧ s i < r i)
    (cover : ∀ i, s i ≤ a ∧ b ≤ r i)
    (depth : ∀ i, 2 * q * ((r i : ℝ) - (s i : ℝ)) ≤ (k i : ℝ))
    (individual : ∀ i, 1 ≤ s i → s i < r i →
      2 * q * ((r i : ℝ) - (s i : ℝ)) ≤ (k i : ℝ) →
      ∀ w ∈ intervalGood E (s i) (r i), ∀ t u c d,
        Admissible (adoption X) (reading X) w (r i) t u c d → prune (k i) c <+: d) :
    ∀ w ∈ intervalGood E a b, ∀ i u c d, reading X w (r i) c → reading X w u d →
      r i ≤ u → prune (k i) c <+: d := by
  intro w hw i u c d hc hd ord
  rcases observed_admissible X w hc hd ord with e | ⟨t, h⟩
  · rw [e]
    exact initial_prefix X w (k i) hd
  · exact covered_prefix E s r k q (adoption X) (reading X) valid cover depth individual
      w hw i t u c d h

/-- No adoption even when the horizon contains transitions. -/
def idleRun (h : ℕ) (_ : Unit) : Run h 1 ℕ where
  genesis := 0
  honest := fun _ => True
  tailAt := fun _ _ => []
  adopts := fun _ _ => False
  initial := fun _ _ => rfl
  step := fun _ _ _ _ _ => Or.inr rfl

theorem initial_without_adoption (h : ℕ) :
    reading (idleRun h) () (h + 1) [0] ∧
    ¬ ∃ t, t < h + 1 ∧ adoption (idleRun h) () t [0] := by
  refine ⟨⟨by omega, le_rfl, 0, trivial, rfl⟩, ?_⟩
  rintro ⟨_, _, _, _, _, _, ha, _⟩
  exact ha

/-- A new adoption every represented round. Only horizons one and two are used. -/
def sampleRun (h : ℕ) (_ : Unit) : Run h 1 ℕ where
  genesis := 0
  honest := fun _ => True
  tailAt := fun r _ => [1, 2].take (r - 1)
  adopts := fun _ _ => True
  initial := fun _ _ => rfl
  step := fun _ _ _ _ _ => Or.inl trivial

theorem single_round_shift :
    reading (sampleRun 1) () 1 [0] ∧
    (¬ reading (sampleRun 1) () 1 [0, 1]) ∧
    (¬ ∃ t, t < 1 ∧ adoption (sampleRun 1) () t [0, 1]) ∧
    Admissible (adoption (sampleRun 1)) (reading (sampleRun 1)) () 2 1 2 [0, 1] [0, 1] ∧
    (∀ t c, adoption (sampleRun 1) () t c → t = 1) := by
  refine ⟨⟨le_rfl, by decide, 0, trivial, rfl⟩, ?_, ?_,
    ⟨by decide, le_rfl, ⟨le_rfl, le_rfl, 0, trivial, trivial, rfl⟩,
      by decide, le_rfl, 0, trivial, rfl⟩, ?_⟩
  · rintro ⟨_, _, _, _, e⟩
    change [0] = [0, 1] at e
    contradiction
  · rintro ⟨_, lt, lo, _⟩
    exact (Nat.not_lt_of_le lo) lt
  · exact fun _ _ h => le_antisymm h.2.1 h.1

theorem replaced_chain :
    reading (sampleRun 2) () 2 [0, 1] ∧
    adoption (sampleRun 2) () 2 [0, 1, 2] ∧
    Admissible (adoption (sampleRun 2)) (reading (sampleRun 2)) () 3 1 3 [0, 1] [0, 1, 2] ∧
    ¬ reading (sampleRun 2) () 3 [0, 1] := by
  refine ⟨⟨by decide, by decide, 0, trivial, rfl⟩,
    ⟨by decide, le_rfl, 0, trivial, trivial, rfl⟩,
    ⟨by decide, le_rfl, ⟨le_rfl, by decide, 0, trivial, trivial, rfl⟩,
      by decide, le_rfl, 0, trivial, rfl⟩, ?_⟩
  rintro ⟨_, _, _, _, e⟩
  change [0, 1, 2] = [0, 1] at e
  contradiction

end EnincaCrypto
