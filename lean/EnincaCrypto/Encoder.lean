import EnincaCrypto.GuardedDecode
import Mathlib.Logic.Equiv.Basic

/- EC-CB03-Encoder, ec-source-encoder-v1 §§A–B.
   BIP 340, ec-source-bip340-v1 L98–99,109–111,157,177–185. -/
namespace EnincaCrypto.Encoder
open EnincaCrypto.Order EnincaCrypto.GuardedDecode

theorem canonical_of_contract (enc : ℕ → SigBytes) (dec : SigBytes → ℕ)
    (law : ∀ t, t < p ∨ t < n → (enc t).length = 32 ∧ dec (enc t) = t)
    (guard : contract p dec) (t : ℕ) (ht : t < p ∨ t < n) :
    enc t = bytes 32 t := by
  obtain ⟨width, back⟩ := law t ht
  obtain ⟨ok, reject⟩ := (pointwise p dec (enc t)).mp (guard _ width)
  have low : dec (enc t) < p := by
    rw [back]
    exact ht.elim id (fun h => h.trans (show n < p by decide))
  have valid : decode (enc t) < p := lt_of_not_ge (mt reject (not_le.mpr low))
  have eq := (canonical (enc t)).2
  rw [width, ← ok valid, back] at eq
  exact eq.symm

theorem sigModel {A : Type} [AddCommGroup A] (C : SigModel A)
    (hp : C.p = p) (hn : C.n = n) (guard : contract p C.dec)
    (t : ℕ) (ht : t < p ∨ t < n) : C.enc t = bytes 32 t := by
  have law := C.codec
  rw [hp, hn] at law
  exact canonical_of_contract C.enc C.dec law guard t ht

/-- Only the conversion pair is quantified here. -/
theorem law_insufficient :
    ∃ (enc : ℕ → SigBytes) (dec : SigBytes → ℕ),
      (∀ t, t < p ∨ t < n → (enc t).length = 32 ∧ dec (enc t) = t) ∧
      (0 < p ∨ 0 < n) ∧ enc 0 ≠ bytes 32 0 ∧ ¬ contract p dec := by
  let σ := Equiv.swap (0 : ℕ) 1
  let enc := fun t => bytes 32 (σ t)
  let dec := fun x => σ (decode x)
  have law : ∀ t, t < p ∨ t < n → (enc t).length = 32 ∧ dec (enc t) = t := by
    intro t ht
    have low : σ t < p := by
      by_cases a : t = 0
      · rw [a, show σ 0 = 1 from Equiv.swap_apply_left _ _]
        decide
      by_cases b : t = 1
      · rw [b, show σ 1 = 0 from Equiv.swap_apply_right _ _]
        decide
      rw [show σ t = t from Equiv.swap_apply_of_ne_of_ne a b]
      exact ht.elim id (fun h => h.trans (show n < p by decide))
    obtain ⟨width, back, _⟩ := threshold 32 (σ t) (low.trans limits.1)
    refine ⟨width, ?_⟩
    change σ (decode (bytes 32 (σ t))) = t
    rw [back]
    exact Equiv.swap_apply_self _ _ _
  have bad : enc 0 ≠ bytes 32 0 := by
    intro h
    change bytes 32 (σ 0) = bytes 32 0 at h
    rw [show σ 0 = 1 from Equiv.swap_apply_left _ _] at h
    have e := congrArg decode h
    rw [(threshold 32 1 (by decide)).2.1, (threshold 32 0 (by decide)).2.1] at e
    exact Nat.one_ne_zero e
  have zero : 0 < p ∨ 0 < n := by decide
  exact ⟨enc, dec, law, zero, bad, fun h => bad (canonical_of_contract enc dec law h 0 zero)⟩

end EnincaCrypto.Encoder
