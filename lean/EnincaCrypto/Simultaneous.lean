import EnincaCrypto.Observation

/- EC-CB05-Simultaneous, ec-source-simultaneous-v1 §A.
   Current readings in one run. No law of block production. -/
namespace EnincaCrypto

variable {H N : ℕ} {B Ω : Type}

def StrictRead (X : Ω → Run H N B) (w : Ω) (k : ℕ) : Prop :=
  ∀ r u c d, reading X w r c → reading X w u d → r < u → prune k c <+: d

def SameRead (X : Ω → Run H N B) (w : Ω) (k r : ℕ) : Prop :=
  ∀ c d, reading X w r c → reading X w r d → prune k c <+: d

def Reread (X : Ω → Run H N B) (w : Ω) (r : ℕ) : Prop :=
  ∀ d, reading X w r d → ∃ v, r < v ∧ reading X w v d

theorem same_of_reread {X : Ω → Run H N B} {w : Ω} {k r : ℕ}
    (strict : StrictRead X w k) (again : Reread X w r) : SameRead X w k r := by
  intro c d hc hd
  obtain ⟨v, h, hv⟩ := again d hd
  exact strict r v c d hc hv h

/-- The historical version keeps the original adoption and the same outcome. -/
theorem admissible_of_reread {X : Ω → Run H N B} {w : Ω} {k r : ℕ}
    (strict : ∀ t u c d, Admissible (adoption X) (reading X) w r t u c d →
      r < u → prune k c <+: d) (again : Reread X w r) :
    ∀ t u c d, Admissible (adoption X) (reading X) w r t u c d → prune k c <+: d := by
  rintro t u c d ⟨ht, hu, ha, hd⟩
  rcases hu.eq_or_lt with e | h
  · subst u
    obtain ⟨v, h, hv⟩ := again d hd
    exact strict t v c d ⟨ht, h.le, ha, hv⟩ h
  · exact strict t u c d ⟨ht, hu, ha, hd⟩ h

theorem terminal_reread_iff (X : Ω → Run H N B) (w : Ω) :
    Reread X w (H + 1) ↔ ∀ j, ¬ (X w).honest j := by
  constructor
  · intro h j hj
    obtain ⟨v, lt, _, hi, _⟩ := h _ ⟨by omega, le_rfl, j, hj, rfl⟩
    exact (not_lt_of_ge hi) lt
  · rintro h d ⟨_, _, j, hj, _⟩
    exact (h j hj).elim

theorem inclusive_iff_terminal {X : Ω → Run H N B} {w : Ω} {k : ℕ}
    (strict : StrictRead X w k)
    (again : ∀ r, 1 ≤ r → r < H + 1 → Reread X w r) :
    (∀ r u c d, reading X w r c → reading X w u d → r ≤ u → prune k c <+: d) ↔
      SameRead X w k (H + 1) := by
  constructor
  · exact fun h c d hc hd => h _ _ c d hc hd le_rfl
  · intro last r u c d hc hd h
    rcases h.eq_or_lt with e | lt
    · subst u
      rcases hc.2.1.eq_or_lt with e | lt
      · subst r
        exact last c d hc hd
      · exact same_of_reread strict (again r hc.1 lt) c d hc hd
    · exact strict r u c d hc hd lt

/-- Miner j adopts at round j.val + 1 if that round is in the horizon. -/
def staggered (h : ℕ) (_ : Unit) : Run h 2 ℕ where
  genesis := 0
  honest := fun _ => True
  tailAt := fun r j => if j.val + 1 < r then [1, 2] else []
  adopts := fun t j => t = j.val + 1
  initial := by intro j _; exact if_neg (by omega)
  step := by
    intro t _ _ j _
    by_cases e : t = j.val + 1
    · exact Or.inl e
    · right
      by_cases a : j.val + 1 < t
      · simp only [if_pos a, if_pos (show j.val + 1 < t + 1 by omega)]
      · simp only [if_neg a, if_neg (show ¬ j.val + 1 < t + 1 by omega)]

theorem staggered_strict (h : ℕ) : StrictRead (staggered h) () 1 := by
  rintro r u c d ⟨lo, _, i, _, rfl⟩ hd lt
  by_cases a : i.val + 1 < r
  · obtain ⟨_, _, j, _, rfl⟩ := hd
    have b : j.val + 1 < u := by omega
    simp only [Run.chain, staggered, if_pos a, if_pos b]
    exact ⟨[2], rfl⟩
  · have e : (staggered h ()).chain r i = [(staggered h ()).genesis] :=
      congrArg (List.cons 0) (if_neg a)
    rw [e]
    exact initial_prefix (staggered h) () 1 hd

theorem staggered_gap (h : ℕ) (hh : 1 ≤ h) :
    reading (staggered h) () 2 [0,1,2] ∧ reading (staggered h) () 2 [0] ∧
    ¬ SameRead (staggered h) () 1 2 := by
  have a : reading (staggered h) () 2 [0,1,2] := ⟨by decide, by omega, 0, trivial, rfl⟩
  have b : reading (staggered h) () 2 [0] := ⟨by decide, by omega, 1, trivial, rfl⟩
  refine ⟨a, b, fun p => ?_⟩
  have bad : 2 ≤ 1 := (p _ _ a b).length_le
  omega

theorem interior_separation :
    StrictRead (staggered 2) () 1 ∧
    (∀ j, (staggered 2 ()).honest j ∧ (staggered 2 ()).chain 3 j = [0,1,2]) ∧
    reading (staggered 2) () 3 [0,1,2] ∧
    (∃ t, Admissible (adoption (staggered 2)) (reading (staggered 2)) () 2 t 2 [0,1,2] [0]) ∧
    ¬ SameRead (staggered 2) () 1 2 ∧ ¬ Reread (staggered 2) () 2 := by
  obtain ⟨a, b, gap⟩ := staggered_gap 2 (by decide)
  refine ⟨staggered_strict 2, ?_, ⟨by decide, le_rfl, 0, trivial, rfl⟩,
    simultaneous_admissible _ _ a b (by decide), gap,
    fun h => gap (same_of_reread (staggered_strict 2) h)⟩
  intro j
  exact ⟨trivial, congrArg (List.cons 0) (if_pos (show j.val + 1 < 3 by omega))⟩

theorem terminal_separation :
    StrictRead (staggered 1) () 1 ∧
    (∀ r, 1 ≤ r → r < 1 + 1 → Reread (staggered 1) () r) ∧
    ¬ SameRead (staggered 1) () 1 (1 + 1) := by
  refine ⟨staggered_strict 1, ?_, (staggered_gap 1 le_rfl).2.2⟩
  rintro r lo hi d ⟨_, _, j, hj, rfl⟩
  have e : r = 1 := by omega
  subst r
  refine ⟨2, by decide, by decide, le_rfl, 1, trivial, ?_⟩
  rw [Run.chain, Run.chain, (staggered 1 ()).initial j hj]
  rfl

/-- Strict comparison at every source boundary includes the post-adoption state. -/
theorem strict_adoption {X : Ω → Run H N B} {w : Ω} {k : ℕ}
    (strict : StrictRead X w k) {r t u : ℕ} {c d : List B}
    (a : Admissible (adoption X) (reading X) w r t u c d) (lt : r < u) :
    prune k c <+: d := by
  obtain ⟨ht, _, ⟨_, hi, miner⟩, hd⟩ := a
  obtain ⟨j, hj, _, e⟩ := miner
  exact strict (t + 1) u c d ⟨by omega, by omega, j, hj, e⟩ hd (by omega)

theorem historical_separation :
    (∀ t u c d, Admissible (adoption (staggered 2)) (reading (staggered 2)) () 2 t u c d →
      2 < u → prune 1 c <+: d) ∧
    ¬ (∀ t u c d, Admissible (adoption (staggered 2)) (reading (staggered 2)) () 2 t u c d →
      prune 1 c <+: d) := by
  refine ⟨fun _ _ _ _ => strict_adoption (staggered_strict 2), ?_⟩
  intro p
  obtain ⟨t, ht⟩ := interior_separation.2.2.2.1
  have bad : 2 ≤ 1 := (p t _ _ _ ht).length_le
  omega

end EnincaCrypto
