import Mathlib.Data.ZMod.Basic
import Mathlib.Algebra.Ring.Parity

/- EC-CB01-Canonical. ec-source-bip340-v1 L79, L98–119, L182.
   The caller supplies the candidate from L117. Only affine coordinates. -/
namespace EnincaCrypto

variable {p : ℕ}

def evenRoot (r : ZMod p) : ZMod p :=
  if r.val % 2 = 0 then r else -r

theorem evenRoot_zero (p : ℕ) : evenRoot (0 : ZMod p) = 0 := by
  simp [evenRoot]

theorem evenRoot_sq (r : ZMod p) : evenRoot r ^ 2 = r ^ 2 := by
  unfold evenRoot
  split
  · rfl
  · exact neg_sq r

theorem neg_even_iff [NeZero p] (hp : Odd p) {r : ZMod p} (hr : r ≠ 0) :
    Even (-r).val ↔ ¬Even r.val := by
  letI : NeZero r := ⟨hr⟩
  rw [ZMod.val_neg_of_ne_zero, Nat.even_sub (ZMod.val_lt r).le]
  simp [Nat.odd_iff_not_even.mp hp]

theorem evenRoot_even [NeZero p] (hp : Odd p) (r : ZMod p) :
    Even (evenRoot r).val := by
  unfold evenRoot
  split
  · exact Nat.even_iff.mpr ‹_›
  · apply (neg_even_iff hp (r := r) (by
      intro h
      subst r
      simp_all)).mpr
    exact mt Nat.even_iff.mp ‹_›

theorem evenRoot_unique [Fact p.Prime] (hp : Odd p) {r y : ZMod p}
    (h : r ^ 2 = y ^ 2) : evenRoot r = evenRoot y := by
  have he := evenRoot_even hp r
  have hy := evenRoot_even hp y
  rw [← evenRoot_sq r, ← evenRoot_sq y] at h
  rcases sq_eq_sq_iff_eq_or_eq_neg.mp h with e | e
  · exact e
  rw [e] at he ⊢
  by_cases hz : evenRoot y = 0
  · rw [hz, neg_zero]
  exact ((neg_even_iff hp hz).mp he hy).elim

def checkedLift (x : ℕ) (r : ZMod p) : Option (ZMod p × ZMod p) :=
  if x < p then
    if r ^ 2 = (x : ZMod p) ^ 3 + 7 then some (x, evenRoot r) else none
  else none

theorem checkedLift_reject (x : ℕ) (r : ZMod p) :
    checkedLift x r = none ↔ p ≤ x ∨ r ^ 2 ≠ (x : ZMod p) ^ 3 + 7 := by
  by_cases hx : x < p
  · simp [checkedLift, hx, Nat.not_le.mpr hx]
  · simp [checkedLift, hx, Nat.le_of_not_lt hx]

theorem checkedLift_no_root (x : ℕ)
    (h : ¬∃ y : ZMod p, y ^ 2 = (x : ZMod p) ^ 3 + 7) (r : ZMod p) :
    checkedLift x r = none :=
  (checkedLift_reject x r).mpr (.inr fun e => h ⟨r, e⟩)

theorem checkedLift_restore [Fact p.Prime] (hp : Odd p) {x : ℕ} (hx : x < p)
    {r y : ZMod p} (hr : r ^ 2 = (x : ZMod p) ^ 3 + 7)
    (hy : y ^ 2 = (x : ZMod p) ^ 3 + 7) :
    checkedLift x r = some ((x : ZMod p), y) ↔ Even y.val := by
  simp only [checkedLift, if_pos hx, if_pos hr, Option.some.injEq, Prod.mk.injEq,
    true_and]
  constructor
  · intro h
    rw [← h]
    exact evenRoot_even hp r
  · intro h
    rw [evenRoot_unique hp (hr.trans hy.symm)]
    exact if_pos (Nat.even_iff.mp h)

def bipField : ℕ := 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEFFFFFC2F
def bipGX : ℕ := 0x79BE667EF9DCBBAC55A06295CE870B07029BFCDB2DCE28D959F2815B16F81798
def bipGY : ℕ := 0x483ADA7726A3C4655DA4FBFC0E1108A8FD17B448A68554199C47D08FFB10D4B8

theorem bip_generator :
    bipGX < bipField ∧ bipGY < bipField ∧
    (bipGY : ZMod bipField) ^ 2 = (bipGX : ZMod bipField) ^ 3 + 7 := by
  refine ⟨by decide, by decide, ?_⟩
  have h : (bipGY ^ 2) ≡ (bipGX ^ 3 + 7) [MOD bipField] := by decide
  simpa only [Nat.cast_add, Nat.cast_pow, Nat.cast_ofNat] using
    (ZMod.natCast_eq_natCast_iff _ _ _).mpr h

theorem bip_odd : Odd bipField := by
  rw [Nat.odd_iff_not_even, Nat.even_iff]
  decide

theorem bip_restore [Fact bipField.Prime] {x : ℕ} (hx : x < bipField)
    {r y : ZMod bipField} (hr : r ^ 2 = (x : ZMod bipField) ^ 3 + 7)
    (hy : y ^ 2 = (x : ZMod bipField) ^ 3 + 7) :
    checkedLift x r = some ((x : ZMod bipField), y) ↔ Even y.val :=
  checkedLift_restore bip_odd hx hr hy

theorem bip_opposites :
    let x := (bipGX : ZMod bipField)
    let y := (bipGY : ZMod bipField)
    (-y) ^ 2 = x ^ 3 + 7 ∧ Even y.val ∧ ¬Even (-y).val ∧
    (x, y) ≠ (x, -y) ∧ checkedLift bipGX y = some (x, y) ∧
    checkedLift bipGX (-y) = some (x, y) ∧ checkedLift bipGX (-y) ≠ some (x, -y) := by
  intro x y
  letI : NeZero bipField := ⟨by decide⟩
  have hx := bip_generator.1
  have hy : y ^ 2 = x ^ 3 + 7 := bip_generator.2.2
  have hn : (-y) ^ 2 = x ^ 3 + 7 := (neg_sq y).trans hy
  have hv : y.val = bipGY := ZMod.val_natCast_of_lt bip_generator.2.1
  have hz : y ≠ 0 := by
    intro h
    rw [h, ZMod.val_zero] at hv
    exact (by decide : 0 ≠ bipGY) hv
  have he : Even y.val := by rw [Nat.even_iff, hv]; decide
  have ho : ¬Even (-y).val := fun e => (neg_even_iff bip_odd hz).mp e he
  have hd : (x, y) ≠ (x, -y) := by
    intro h
    have e : y = -y := congrArg Prod.snd h
    apply ho
    rw [← e]
    exact he
  have hl : checkedLift bipGX (-y) = some (x, y) := by
    unfold checkedLift evenRoot
    rw [if_pos hx, if_pos hn, if_neg (mt Nat.even_iff.mpr ho), neg_neg]
  refine ⟨hn, he, ho, hd, ?_, hl, fun e => hd (Option.some.inj (hl.symm.trans e))⟩
  unfold checkedLift evenRoot
  rw [if_pos hx, if_pos hy, if_pos (Nat.even_iff.mp he)]

end EnincaCrypto
