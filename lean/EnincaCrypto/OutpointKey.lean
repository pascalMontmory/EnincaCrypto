import EnincaCrypto.AmountOrigin

/- EC-CB07-OutpointKey, ec-source-outpoint-key-v1 §§A–C.
   BIP 341 L99,115–121 and Core v28.0 transaction.h L27–52.
   h is already in wire order. i indexes vout, not the current input. -/
namespace EnincaCrypto.KeyPath.OutpointKey

open AmountOrigin InputIndex

def key (h : B) (i : ℕ) : B := h ++ encode i

theorem width {h : B} (hh : h.length = 32) (i : ℕ) : (key h i).length = 36 := by
  rw [key, List.length_append, hh, InputIndex.width]

theorem fields {h g : B} {i j : ℕ} (hh : h.length = 32) (hg : g.length = 32)
    (hi : i < 2^32) (hj : j < 2^32) :
    key h i = key g j ↔ h = g ∧ i = j := by
  constructor
  · intro e
    unfold key at e
    have a := congrArg (List.take 32) e
    have b := congrArg (List.drop 32) e
    rw [List.take_left' hh, List.take_left' hg] at a
    rw [List.drop_left' hh, List.drop_left' hg] at b
    have c := congrArg readLE b
    rw [restore i hi, restore j hj] at c
    exact ⟨a, Option.some.inj c⟩
  · rintro ⟨rfl, rfl⟩
    rfl

def point (x : B) : AmountOrigin.Lookup :=
  fun y => if y = x then some unitCoin else none

theorem observations (x y : B) :
    (∀ d : AmountOrigin.Lookup, d x = d y) ↔ x = y := by
  constructor
  · intro all
    by_contra ne
    have e := all (point x)
    simp [point, Ne.symm ne] at e
  · intro e d
    exact congrArg d e

theorem criterion {h g : B} {i j : ℕ} (hh : h.length = 32) (hg : g.length = 32)
    (hi : i < 2^32) (hj : j < 2^32) :
    (∀ d : AmountOrigin.Lookup, d (key h i) = d (key g j)) ↔ h = g ∧ i = j :=
  (observations _ _).trans (fields hh hg hi hj)

theorem outputs {h : B} (hh : h.length = 32) :
    key h 1 ≠ key h 256 ∧ point (key h 1) (key h 1) = some unitCoin ∧
    point (key h 1) (key h 256) = none ∧ fixed (key h 1) = fixed (key h 256) := by
  have ne : key h 1 ≠ key h 256 :=
    fun e => (by decide : 1 ≠ (256 : ℕ)) ((fields hh hh (by decide) (by decide)).mp e).2
  exact ⟨ne, if_pos rfl, if_neg (Ne.symm ne), rfl⟩

theorem identifiers {h g : B} (hh : h.length = 32) (hg : g.length = 32)
    (ne : h ≠ g) (i : ℕ) :
    point (key h i) (key h i) = some unitCoin ∧ point (key h i) (key g i) = none := by
  refine ⟨if_pos rfl, if_neg ?_⟩
  intro e
  have a := congrArg (List.take 32) e
  unfold key at a
  rw [List.take_left' hg, List.take_left' hh] at a
  exact ne a.symm

def swap : B → B
  | a :: b :: xs => b :: a :: xs
  | xs => xs

theorem exchanged :
    encode 1 = [1,0,0,0] ∧ encode 256 = [0,1,0,0] ∧
    swap (encode 1) = encode 256 ∧ swap (encode 256) = encode 1 ∧
    readLE (swap (encode 1)) = some 256 ∧ readLE (swap (encode 256)) = some 1 := by
  decide

theorem boundary (h : B) :
    readLE (encode (2^32 - 1)) = some (2^32 - 1) ∧
    readLE (encode (2^32)) = some 0 ∧ readLE (encode (2^32)) ≠ some (2^32) ∧
    key h (2^32) = key h 0 ∧
    (∀ d : AmountOrigin.Lookup, d (key h (2^32)) = d (key h 0)) := by
  have eq : key h (2^32) = key h 0 :=
    congrArg (fun s => h ++ s) (by decide : encode (2^32) = encode 0)
  exact ⟨restore _ (by decide), rfl, by decide, eq, (observations _ _).mpr eq⟩

end EnincaCrypto.KeyPath.OutpointKey
