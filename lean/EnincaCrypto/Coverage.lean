import EnincaCrypto.Prefix

/- EC-CB05-Coverage, ec-source-coverage-v1 §A.
   Li–Guo v2, definition 11 (73). No distribution on the outcomes. -/
namespace EnincaCrypto

variable {Ω I B : Type} {a b : ℕ}

theorem intervalGood_offsets (E : ℕ → ℕ → Set Ω) (s r : ℕ) (w : Ω) :
    w ∈ intervalGood E s r ↔ ∀ m n : ℕ, m < s → w ∈ E (s - m) (r + n) := by
  constructor
  · intro h m n hm
    exact h _ _ (by omega) (Nat.sub_le _ _) (Nat.le_add_right _ _)
  · intro h u v hu hus hrv
    have e := h (s - u) (v - r) (by omega)
    rwa [show s - (s - u) = u by omega, show r + (v - r) = v by omega] at e

/-- Only the event at the specified pair is empty. -/
def omitPair (Ω : Type) (s r u v : ℕ) : Set Ω := fun _ => u ≠ s ∨ v ≠ r

theorem intervalGood_separate {s r : ℕ} (w : Ω) (hs : 1 ≤ s)
    (bad : a < s ∨ r < b) :
    w ∈ intervalGood (omitPair Ω s r) a b ∧ w ∉ intervalGood (omitPair Ω s r) s r := by
  constructor
  · intro u v _ hua hbv
    change u ≠ s ∨ v ≠ r
    omega
  · intro h
    exact Or.elim (h s r hs le_rfl le_rfl) (fun e => e rfl) (fun e => e rfl)

theorem intervalGood_cover_iff [Nonempty Ω] (s r : I → ℕ)
    (valid : 1 ≤ a ∧ a < b ∧ ∀ i, 1 ≤ s i ∧ s i < r i) :
    (∀ E : ℕ → ℕ → Set Ω, intervalGood E a b ⊆ ⋂ i, intervalGood E (s i) (r i)) ↔
      ∀ i, s i ≤ a ∧ b ≤ r i := by
  constructor
  · intro h i
    obtain ⟨w⟩ := ‹Nonempty Ω›
    by_contra bad
    obtain ⟨hw, hn⟩ := intervalGood_separate (a := a) (b := b) (r := r i)
      w (valid.2.2 i).1 (by omega)
    exact hn ((Set.subset_iInter_iff.mp (h (omitPair Ω (s i) (r i))) i) hw)
  · intro h E
    exact Set.subset_iInter_iff.mpr fun i => intervalGood_subset E (h i).1 (h i).2

theorem intervalGood_left_gap :
    () ∈ intervalGood (omitPair Unit 3 6) 2 5 ∧
    () ∉ intervalGood (omitPair Unit 3 6) 3 6 :=
  intervalGood_separate () (by decide) (Or.inl (by decide))

theorem intervalGood_right_gap :
    () ∈ intervalGood (omitPair Unit 1 4) 2 5 ∧
    () ∉ intervalGood (omitPair Unit 1 4) 1 4 :=
  intervalGood_separate () (by decide) (Or.inr (by decide))

theorem intervalGood_empty [IsEmpty I] (s r : I → ℕ) :
    (∀ E : ℕ → ℕ → Set Ω, intervalGood E a b ⊆ ⋂ i, intervalGood E (s i) (r i)) ∧
    (∀ i, s i ≤ a ∧ b ≤ r i) :=
  ⟨fun _ => Set.subset_iInter_iff.mpr fun i => isEmptyElim i, fun i => isEmptyElim i⟩

/-- Local interface for a pair of honest observations. The first time is the
    round of adoption, the second is a boundary (before the named round). -/
def Admissible (adopted readAt : Ω → ℕ → List B → Prop) (w : Ω) (r t u : ℕ)
    (c d : List B) : Prop :=
  t < r ∧ r ≤ u ∧ adopted w t c ∧ readAt w u d

/-- The individual prefix implication is an input, including its depth test.
    The same outcome and same elementary events are used for every index. -/
theorem covered_prefix (E : ℕ → ℕ → Set Ω) (s r k : I → ℕ) (q : ℝ)
    (adopted readAt : Ω → ℕ → List B → Prop)
    (valid : 1 ≤ a ∧ a < b ∧ ∀ i, 1 ≤ s i ∧ s i < r i)
    (cover : ∀ i, s i ≤ a ∧ b ≤ r i)
    (depth : ∀ i, 2 * q * ((r i : ℝ) - (s i : ℝ)) ≤ (k i : ℝ))
    (individual : ∀ i, 1 ≤ s i → s i < r i →
      2 * q * ((r i : ℝ) - (s i : ℝ)) ≤ (k i : ℝ) →
      ∀ w ∈ intervalGood E (s i) (r i), ∀ t u c d,
        Admissible adopted readAt w (r i) t u c d → prune (k i) c <+: d) :
    ∀ w ∈ intervalGood E a b, ∀ i t u c d,
      Admissible adopted readAt w (r i) t u c d → prune (k i) c <+: d := by
  intro w hw i
  haveI : Nonempty Ω := ⟨w⟩
  have h := (intervalGood_cover_iff (Ω := Ω) s r valid).mpr cover E
  exact individual i (valid.2.2 i).1 (valid.2.2 i).2 (depth i) w
    (Set.subset_iInter_iff.mp h i hw)

end EnincaCrypto
