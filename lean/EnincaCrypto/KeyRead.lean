import EnincaCrypto.GuardedDecode

/- EC-CB03-KeyRead, ec-source-key-read-v1 §§A–C.
   BIP 340, ec-source-bip340-v1 L98,109–118,177–182. -/
namespace EnincaCrypto.KeyRead
open EnincaCrypto.Order EnincaCrypto.GuardedDecode

/-- Only the observation is constrained above the threshold, not the reader. -/
theorem criterion (d : SigBytes → ℕ) :
    contract p d ↔
      ∀ (A : Type) (L : ℕ → Option A), (∀ u, p ≤ u → L u = none) →
        ∀ x : SigBytes, x.length = 32 → L (d x) = L (decode x) := by
  constructor
  · intro h A L reject x hx
    obtain ⟨ok, high⟩ := (pointwise p d x).mp (h x hx)
    rcases lt_or_ge (decode x) p with low | bad
    · exact congrArg L (ok low)
    · exact (reject _ (high bad)).trans (reject _ bad).symm
  · intro preserve
    exact preserve ℕ (fun u => if u < p then some u else none)
      (fun _ hu => if_neg (not_lt.mpr hu))

/-- Even with the codec law, a constant refusal loses the converse. -/
theorem constant_insufficient :
    let L : ℕ → Option ℕ := fun _ => none
    (∀ u, p ≤ u → L u = none) ∧
    (∀ x : SigBytes, x.length = 32 → L (reset x) = L (decode x)) ∧
    codec reset ∧ ¬ contract p reset := by
  obtain ⟨law, width, fail⟩ := codec_insufficient
  refine ⟨fun _ _ => rfl, fun _ _ => rfl, law, ?_⟩
  intro h
  obtain ⟨a, b⟩ := fail p (.inl rfl)
  have impossible := h _ width
  rw [a, b] at impossible
  contradiction

/-- The natural witness checks the range only, not existence of a point. -/
theorem boundary :
    (bytes 32 (p - 1)).length = 32 ∧ (bytes 32 p).length = 32 ∧
    readField p decode (bytes 32 (p - 1)) = some (p - 1) ∧
    readField p decode (bytes 32 p) = none := by
  have low : p - 1 < p := Nat.sub_lt (by decide) Nat.one_pos
  obtain ⟨wl, el, _⟩ := threshold 32 (p - 1) (low.trans limits.1)
  obtain ⟨wh, eh, _⟩ := threshold 32 p limits.1
  exact ⟨wl, wh, by simp [readField, el, low], by simp [readField, eh]⟩

end EnincaCrypto.KeyRead
