import EnincaCrypto.Order

/- EC-CB03-GuardedDecode, ec-source-guarded-decode-v1 §§A–C.
   BIP 340, ec-source-bip340-v1 L98–99,109–111,177–185. -/
namespace EnincaCrypto.GuardedDecode
open EnincaCrypto.Order

def readField (t : ℕ) (d : SigBytes → ℕ) (x : SigBytes) : Option ℕ :=
  if d x < t then some (d x) else none

def contract (t : ℕ) (d : SigBytes → ℕ) : Prop :=
  ∀ x : SigBytes, x.length = 32 → readField t d x = readField t decode x

theorem pointwise (t : ℕ) (d : SigBytes → ℕ) (x : SigBytes) :
    readField t d x = readField t decode x ↔
    (decode x < t → d x = decode x) ∧ (t ≤ decode x → t ≤ d x) := by
  by_cases h : decode x < t
  · simp only [readField, if_pos h, h, not_le.mpr h, true_implies, false_implies, and_true]
    split
    · simp
    · rename_i k
      simp
      exact fun e => k (e.symm ▸ h)
  · by_cases k : d x < t
    · simp [readField, h, k, le_of_not_gt h, not_le.mpr k]
    · simp [readField, h, k, le_of_not_gt k]

theorem both (d : SigBytes → ℕ) : contract p d ∧ contract n d ↔ contract p d := by
  refine ⟨And.left, fun hp => ⟨hp, ?_⟩⟩
  intro x hx
  obtain ⟨ok, no⟩ := (pointwise p d x).mp (hp x hx)
  have np : n < p := by decide
  apply (pointwise n d x).mpr
  constructor
  · exact fun h => ok (h.trans np)
  · intro hn
    by_cases h : decode x < p
    · rw [ok h]
      exact hn
    · exact np.le.trans (no (le_of_not_gt h))

/-- The conversion law alone with the specified encoder. -/
def codec (d : SigBytes → ℕ) : Prop :=
  ∀ u, u < p ∨ u < n → (bytes 32 u).length = 32 ∧ d (bytes 32 u) = u

theorem codec_iff (d : SigBytes → ℕ) :
    codec d ↔ ∀ x : SigBytes, x.length = 32 → decode x < p → d x = decode x := by
  constructor
  · intro c x hx h
    have e := (canonical x).2
    rw [hx] at e
    have a := (c (decode x) (.inl h)).2
    rwa [e] at a
  · intro ok u hu
    have h := hu.elim id (fun a => a.trans (show n < p by decide))
    obtain ⟨w, e, _⟩ := threshold 32 u (h.trans limits.1)
    exact ⟨w, (ok _ w (e.symm ▸ h)).trans e⟩

theorem criterion (d : SigBytes → ℕ) :
    contract p d ∧ contract n d ↔
    codec d ∧ ∀ x : SigBytes, x.length = 32 → p ≤ decode x → p ≤ d x := by
  rw [both, codec_iff]
  exact ⟨fun h => ⟨fun x hx => ((pointwise p d x).mp (h x hx)).1,
    fun x hx => ((pointwise p d x).mp (h x hx)).2⟩,
    fun h x hx => (pointwise p d x).mpr ⟨h.1 x hx, h.2 x hx⟩⟩

def sat (x : SigBytes) := min (decode x) p

theorem saturation :
    (contract p sat ∧ contract n sat) ∧
    ∃ x : SigBytes, x.length = 32 ∧ sat x ≠ decode x := by
  constructor
  · apply (both sat).mpr
    intro x _
    exact (pointwise p sat x).mpr ⟨fun h => min_eq_left h.le, fun h => le_min h le_rfl⟩
  · obtain ⟨w, e, _⟩ := threshold 32 (p+1) (by decide)
    refine ⟨_, w, ?_⟩
    rw [sat, e, min_eq_right (Nat.le_succ p)]
    exact Nat.ne_of_lt (Nat.lt_succ_self p)

def reset (x : SigBytes) := if decode x < p then decode x else 0

theorem codec_insufficient :
    codec reset ∧ (bytes 32 p).length = 32 ∧
    ∀ t, t = p ∨ t = n →
      readField t reset (bytes 32 p) = some 0 ∧ readField t decode (bytes 32 p) = none := by
  obtain ⟨w, e, _⟩ := threshold 32 p limits.1
  refine ⟨(codec_iff reset).mpr (fun x _ h => if_pos h), w, ?_⟩
  intro t ht
  have bounds : 0 < t ∧ t ≤ p := by rcases ht with rfl | rfl <;> decide
  simp [readField, reset, e, bounds.1, not_lt.mpr bounds.2]

theorem checks_iff {A : Type} [AddCommGroup A] (C : SigModel A)
    (hp : C.p = p) (hn : C.n = n) (d : SigBytes → ℕ) (h : contract p d)
    (x y : SigBytes) (hx : x.length = 32) (hy : y.length = 32) (Q : A) (m : SigBytes) :
    sigChecks C (d x) (d y) Q m ↔ sigChecks C (decode x) (decode y) Q m := by
  obtain ⟨rx, fx⟩ := (pointwise p d x).mp (h x hx)
  obtain ⟨sy, fy⟩ := (pointwise n d y).mp (((both d).mpr h).2 y hy)
  by_cases r : before x (bytes 32 p)
  · rw [rx ((guards x hx).1.mp r)]
    by_cases s : before y (bytes 32 n)
    · rw [sy ((guards y hy).2.mp s)]
    · have a := mt (guards y hy).2.mpr s
      simp [sigChecks, hn, a, not_lt.mpr (fy (le_of_not_gt a))]
  · have a := mt (guards x hx).1.mpr r
    simp [sigChecks, hp, a, not_lt.mpr (fx (le_of_not_gt a))]

end EnincaCrypto.GuardedDecode
