import EnincaCrypto.CompactSize
import Mathlib.Data.Nat.Digits
import Mathlib.Data.List.Lex

/- EC-CB03-Order. ec-source-order-v1 §§A–C.
   ec-source-bip340-v1 L98–99,109–111,177–185. -/
namespace EnincaCrypto.Order
open KeyPath.CompactSize

def decode (xs : SigBytes) : ℕ := Nat.ofDigits 256 (xs.reverse.map UInt8.toNat)
def bytes (k t : ℕ) : SigBytes := (leBytes k t).reverse
abbrev before (xs ys : SigBytes) := List.Lex (fun a b : UInt8 => a.toNat < b.toNat) xs ys

theorem digits (xs : SigBytes) : Nat.ofDigits 256 (xs.map UInt8.toNat) = value xs := by
  induction xs with
  | nil => rfl
  | cons a xs ih => rw [List.map_cons, Nat.ofDigits_cons, ih, value]

theorem canonical (xs : SigBytes) :
    decode xs < 256^xs.length ∧ bytes xs.length (decode xs) = xs := by
  have h := reconstruct xs.reverse
  rw [List.length_reverse] at h
  unfold decode bytes
  rw [digits, h.2, List.reverse_reverse]
  exact ⟨h.1, rfl⟩

theorem head_value (a : UInt8) (xs : SigBytes) :
    decode (a :: xs) = decode xs + 256^xs.length * a.toNat := by
  simp [decode, List.reverse_cons, Nat.ofDigits_append, Nat.ofDigits_cons, Nat.ofDigits_nil]

theorem head_lt {a b : UInt8} {xs ys : SigBytes} (len : xs.length = ys.length)
    (h : a.toNat < b.toNat) : decode (a :: xs) < decode (b :: ys) := by
  rw [head_value, head_value, ← len]
  have step := Nat.mul_le_mul_left (256^xs.length) (Nat.succ_le_of_lt h)
  rw [Nat.mul_succ] at step
  have bound := (canonical xs).1
  omega

theorem lex_iff (xs ys : SigBytes) (len : xs.length = ys.length) :
    before xs ys ↔ decode xs < decode ys := by
  induction xs generalizing ys with
  | nil =>
    cases ys with
    | nil => exact ⟨fun h => (by cases h), fun h => (lt_irrefl _ h).elim⟩
    | cons => simp at len
  | cons a xs ih =>
    cases ys with
    | nil => simp at len
    | cons b ys =>
      have e := Nat.succ.inj len
      rcases lt_trichotomy a.toNat b.toNat with h | h | h
      · exact ⟨fun _ => head_lt e h, fun _ => List.Lex.rel h⟩
      · have ab : a = b := by rw [← byte_back a, ← byte_back b, h]
        subst b
        letI : IsIrrefl UInt8 (fun u v => u.toNat < v.toNat) := ⟨fun _ => lt_irrefl _⟩
        unfold before
        rw [List.Lex.cons_iff, head_value, head_value, e, add_lt_add_iff_right]
        exact ih ys e
      · constructor
        · intro l
          cases l with
          | cons => exact (lt_irrefl _ h).elim
          | rel k => exact (not_lt_of_ge h.le k).elim
        · exact fun k => (not_lt_of_ge (head_lt e.symm h).le k).elim

theorem different_widths :
    decode [1] = 1 ∧ decode [0,2] = 2 ∧ decode [1] < decode [0,2] ∧
    ¬ before [1] [0,2] := by
  refine ⟨rfl, rfl, show (1 : ℕ) < 2 by decide, ?_⟩
  intro h
  cases h with
  | rel h => exact (show ¬ (1 : UInt8).toNat < (0 : UInt8).toNat by decide) h

def p : ℕ := 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEFFFFFC2F
def n : ℕ := 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141

theorem threshold (k t : ℕ) (ht : t < 256^k) :
    (bytes k t).length = k ∧ decode (bytes k t) = t ∧
    ∀ x : SigBytes, x.length = k → (before x (bytes k t) ↔ decode x < t) := by
  have len : (bytes k t).length = k := by rw [bytes, List.length_reverse, size]
  have val : decode (bytes k t) = t := by
    rw [decode, bytes, List.reverse_reverse, digits, recover k t ht]
  refine ⟨len, val, fun x hx => ?_⟩
  rw [lex_iff x _ (hx.trans len.symm), val]

theorem limits : p < 256^32 ∧ n < 256^32 := by decide

theorem guards (x : SigBytes) (hx : x.length = 32) :
    (before x (bytes 32 p) ↔ decode x < p) ∧ (before x (bytes 32 n) ↔ decode x < n) :=
  ⟨(threshold 32 p limits.1).2.2 x hx, (threshold 32 n limits.2).2.2 x hx⟩

theorem equality_refused :
    ¬ before (bytes 32 p) (bytes 32 p) ∧ ¬ before (bytes 32 n) (bytes 32 n) := by
  constructor <;> rw [lex_iff _ _ rfl] <;> exact lt_irrefl _

variable {A : Type} [AddCommGroup A] (C : SigModel A)

/-- Explicit additional interface for arbitrary raw words. -/
def agrees : Prop :=
  C.p = p ∧ C.n = n ∧ ∀ x : SigBytes, x.length = 32 → C.dec x = decode x

def remaining (r s : ℕ) (Q : A) (m : SigBytes) : Prop :=
  let W := s • C.G - sigE C r Q m • Q
  W ≠ 0 ∧ C.evenY W = true ∧ C.x W = r

theorem checks_iff (h : agrees C) (x y : SigBytes)
    (hx : x.length = 32) (hy : y.length = 32) (Q : A) (m : SigBytes) :
    sigChecks C (C.dec x) (C.dec y) Q m ↔
      before x (bytes 32 p) ∧ before y (bytes 32 n) ∧
      remaining C (decode x) (decode y) Q m := by
  rw [h.2.2 x hx, h.2.2 y hy, (guards x hx).1, (guards y hy).2]
  unfold sigChecks
  dsimp only
  rw [h.1, h.2.1]
  rfl

theorem verify_iff (h : agrees C) (pk m sig : SigBytes) :
    sigVerify C pk m sig ↔
      pk.length = 32 ∧ sig.length = 64 ∧
      ∃ Q, C.lift (decode pk) = some Q ∧
        before (sig.take 32) (bytes 32 p) ∧ before (sig.drop 32) (bytes 32 n) ∧
        remaining C (decode (sig.take 32)) (decode (sig.drop 32)) Q m := by
  unfold sigVerify
  refine and_congr_right fun hp => and_congr_right fun hs => ?_
  have hx : (sig.take 32).length = 32 := by rw [List.length_take, hs]; decide
  have hy : (sig.drop 32).length = 32 := by rw [List.length_drop, hs]
  rw [h.2.2 pk hp]
  exact exists_congr fun Q => and_congr_right fun _ => checks_iff C h _ _ hx hy Q m

theorem verify_refuses (h : agrees C) (pk m sig : SigBytes)
    (eq : sig.take 32 = bytes 32 p ∨ sig.drop 32 = bytes 32 n) :
    ¬ sigVerify C pk m sig := by
  intro ok
  obtain ⟨_, _, Q, _, hr, hs, _⟩ := (verify_iff C h pk m sig).mp ok
  rcases eq with e | e
  · rw [e] at hr
    exact equality_refused.1 hr
  · rw [e] at hs
    exact equality_refused.2 hs

end EnincaCrypto.Order
