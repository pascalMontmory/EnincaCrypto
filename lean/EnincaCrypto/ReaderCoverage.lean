import EnincaCrypto.ReaderExact

/- EC-CB03-ReaderCoverage, ec-source-reader-coverage-v1 §§A–C.
   BIP 340, ec-source-bip340-v1 L98–99,109–111,120,177–185.
   S describes observations, with no assumption on a concrete hash. -/
namespace EnincaCrypto.ReaderCoverage
open Order GuardedDecode

def Sufficient (S : SigBytes → Prop) : Prop :=
  ∀ d : SigBytes → ℕ, contract p d →
    (∀ x : SigBytes, x.length = 32 → d x < 256^32) →
    (∀ x : SigBytes, x.length = 32 → S x → d x ≡ decode x [MOD n]) →
    ∀ x : SigBytes, x.length = 32 → d x = decode x

theorem omitted (S : SigBytes → Prop) (a : SigBytes)
    (high : p ≤ decode a) (miss : ¬ S a) :
    ∃ d : SigBytes → ℕ, contract p d ∧
      (∀ x : SigBytes, x.length = 32 → d x < 256^32) ∧
      (∀ x : SigBytes, x.length = 32 → S x → d x ≡ decode x [MOD n]) ∧
      (∀ x, x ≠ a → d x = decode x) ∧
      d a = (if decode a = p then p+1 else p) ∧ d a ≠ decode a := by
  let v := if decode a = p then p+1 else p
  have bounds : p ≤ v ∧ v < 256^32 ∧ v ≠ decode a := by
    have room : p+1 < 256^32 := by decide
    dsimp only [v]
    split <;> omega
  let d := fun x => if x = a then v else decode x
  have at_a : d a = v := if_pos rfl
  have away : ∀ x, x ≠ a → d x = decode x := fun _ h => if_neg h
  refine ⟨d, ?_, ?_, ?_, away, at_a, by rw [at_a]; exact bounds.2.2⟩
  · intro x _
    apply (pointwise p d x).mpr
    by_cases h : x = a
    · subst x
      rw [at_a]
      exact ⟨fun lt => False.elim ((not_lt.mpr high) lt), fun _ => bounds.1⟩
    · rw [away x h]
      exact ⟨fun _ => rfl, fun ge => ge⟩
  · intro x hx
    by_cases h : x = a
    · subst x
      rw [at_a]
      exact bounds.2.1
    · rw [away x h, ← hx]
      exact (canonical x).1
  · intro x _ sx
    rw [away x (fun e => miss (e ▸ sx))]

theorem criterion (S : SigBytes → Prop) :
    Sufficient S ↔ ∀ x : SigBytes, x.length = 32 → p ≤ decode x → S x := by
  constructor
  · intro all a ha high
    by_contra miss
    obtain ⟨d, g, w, obs, _, _, diff⟩ := omitted S a high miss
    exact diff (all d g w obs a ha)
  · intro cover d g w obs
    exact (ReaderExact.criterion d).mpr ⟨g, w, fun x hx h => obs x hx (cover x hx h)⟩

theorem boundary (S : SigBytes → Prop) (h : Sufficient S) :
    S (bytes 32 p) ∧ p+1 < 256^32 := by
  obtain ⟨len, val, _⟩ := threshold 32 p limits.1
  exact ⟨(criterion S).mp h _ len val.ge, by decide⟩

theorem empty : ¬ Sufficient (fun _ => False) :=
  fun h => (boundary _ h).1

theorem universal : Sufficient (fun _ => True) :=
  (criterion _).mpr (fun _ _ _ => trivial)

end EnincaCrypto.ReaderCoverage
