import EnincaCrypto.Retention
import Mathlib.Data.Option.Basic

/- EC-CB07-Lookup, ec-source-two-calls-v1 §§A–C.
   Core v28.0 validation.cpp L1241,1282–1283,1467–1469,2154–2170.
   Two reached lookups, same non-coinbase context and no intervening write.
   Only the spent vector is threaded. No model of script-cache contents. -/
namespace EnincaCrypto.KeyPath.TwoCalls

variable {c : Context} {α : Type}

/-- A successful collection, in input order. The context supplies a valid index. -/
abbrev Batch (c : Context) (α : Type) := Fin c.inputs.length → α

variable (s : Option (Batch c α)) (a b : Batch c α) (h k : Bool)

/-- A hit returns true immediately. On a miss, tailOK abstracts the later checks.
    The fallback describes successful collection only if needed. -/
def call (old : Option (Batch c α)) (fresh : Batch c α) (hit tailOK : Bool) :
    Bool × Option (Batch c α) :=
  if hit then (true, old) else (tailOK, old <|> some fresh)

/-- Projection on the shared field for a trace reaching both calls.
    The first call succeeded. The second return does not affect the field. -/
def finalSpent (tailOK : Bool) :=
  (call (call s a h true).2 b k tailOK).2

variable (r : Bool)

theorem branches :
    finalSpent s a b true true r = s ∧
    finalSpent s a b true false r = (s <|> some b) ∧
    finalSpent s a b false true r = (s <|> some a) ∧
    finalSpent s a b false false r = (s <|> some a) := by
  refine ⟨rfl, rfl, rfl, ?_⟩
  cases s <;> rfl

theorem origin (x : Batch c α) :
    finalSpent s a b h k r = some x ↔
      s = some x ∨ s = none ∧
        ((h = false ∧ a = x) ∨ (h = true ∧ k = false ∧ b = x)) := by
  obtain ⟨tt, tf, ft, ff⟩ := branches s a b r
  cases h <;> cases k
  · rw [ff, Option.orElse_eq_some]
    simp
  · rw [ft, Option.orElse_eq_some]
    simp
  · rw [tf, Option.orElse_eq_some]
    simp
  · simp [tt]

theorem absent :
    finalSpent s a b h k r = none ↔ s = none ∧ h = true ∧ k = true := by
  obtain ⟨tt, tf, ft, ff⟩ := branches s a b r
  cases h <;> cases k
  · rw [ff, Option.orElse_eq_none]
    simp
  · rw [ft, Option.orElse_eq_none]
    simp
  · rw [tf, Option.orElse_eq_none]
    simp
  · simp [tt]

theorem presence :
    finalSpent s a b h k r ≠ none ↔ s ≠ none ∨ h = false ∨ k = false := by
  rw [ne_eq, absent]
  cases h <;> cases k <;> simp

/-- Neither early return needs a successful tail or initializes the vector. -/
theorem skipped (p q : Bool) :
    let first := call none a true p
    let last := call first.2 b true q
    first = (true, none) ∧ last = (true, none) ∧
    Cache.ready (⟨last.2, true, true⟩ : Cache.State c α) = false := by
  exact ⟨rfl, rfl, rfl⟩

/-- interpreter.cpp L1400–1416,1442–1446,1497–1500. -/
theorem unprepared :
    let out := finalSpent none a b false k r
    let state : Cache.State c α := ⟨out, false, false⟩
    out = some a ∧ Cache.ready state = false ∧ Cache.readSlot state = none := by
  cases k <;> exact ⟨rfl, rfl, rfl⟩

/-- Even a complete, forced vector need not agree with the later view. -/
theorem disagreement (ctx : Context) :
    let u : Batch ctx AmountOrigin.Coin := fun _ => AmountOrigin.unitCoin
    let w : Batch ctx AmountOrigin.Coin := fun _ => Cache.second
    let v : AmountOrigin.Lookup := fun _ => some Cache.second
    let out := finalSpent none u w false false r
    let state : Cache.State ctx AmountOrigin.Coin := ⟨out, true, false⟩
    out = some u ∧ Cache.ready state = true ∧
      Cache.readSlot state = some AmountOrigin.unitCoin ∧
      Retention.aligned ctx {ctx.index} w v ∧
      ¬ Retention.aligned ctx {ctx.index} u v := by
  intro u w v out state
  refine ⟨rfl, rfl, rfl, fun _ => rfl, fun ok => ?_⟩
  have eq : Cache.second = AmountOrigin.unitCoin :=
    Option.some.inj (ok ⟨ctx.index, rfl⟩)
  exact (by decide : (2 : ℕ) ≠ 1) (congrArg AmountOrigin.Coin.amount eq)

end EnincaCrypto.KeyPath.TwoCalls
