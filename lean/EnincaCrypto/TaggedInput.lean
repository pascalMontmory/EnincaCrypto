import Mathlib.Logic.Function.Basic

/- EC-CB04-TaggedInput, ec-source-taggedinput-v1 §A.
   BIP 340, Tagged Hashes and Specification. BIP 341, key path validation.
   Only the bytes supplied to the outer hash are modelled. -/
namespace EnincaCrypto

variable {T : Type*}

def taggedInput (D : T → List UInt8) (p : T × List UInt8) : List UInt8 :=
  (D p.1 ++ D p.1) ++ p.2

theorem tagged_input_eq_iff (D : T → List UInt8) (width : ∀ t, (D t).length = 32)
    (t u : T) (m n : List UInt8) :
    taggedInput D (t, m) = taggedInput D (u, n) ↔ D t = D u ∧ m = n := by
  change (D t ++ D t) ++ m = (D u ++ D u) ++ n ↔ _
  constructor
  · intro h
    have size := (width t).trans (width u).symm
    have dup : (D t ++ D t).length = (D u ++ D u).length := by
      rw [List.length_append, List.length_append, size]
    obtain ⟨prefixEq, suffixEq⟩ := List.append_inj h dup
    exact ⟨(List.append_inj prefixEq size).1, suffixEq⟩
  · rintro ⟨hd, hm⟩
    rw [hd, hm]

theorem tagged_input_injective_iff (D : T → List UInt8) (width : ∀ t, (D t).length = 32) :
    Function.Injective (taggedInput D) ↔ Function.Injective D := by
  constructor
  · intro h t u he
    exact congrArg Prod.fst (h ((tagged_input_eq_iff D width t u [] []).2 ⟨he, rfl⟩))
  · rintro h ⟨t, m⟩ ⟨u, n⟩ he
    obtain ⟨hd, hm⟩ := (tagged_input_eq_iff D width t u m n).1 he
    exact Prod.ext (h hd) hm

theorem tagged_constant_empty :
    let D : Bool → List UInt8 := fun _ => List.replicate 32 0
    (∀ t, (D t).length = 32) ∧ false ≠ true ∧
      taggedInput D (false, []) = taggedInput D (true, []) ∧
      ¬ Function.Injective (taggedInput D) := by
  intro D
  refine ⟨fun _ => rfl, by decide, rfl, ?_⟩
  intro h
  have he : (false, ([] : List UInt8)) = (true, []) := h rfl
  cases he

theorem tagged_variable_width :
    let D : Bool → List UInt8 := fun b => if b then [0, 0] else [0]
    Function.Injective D ∧ D false ≠ D true ∧ ([0, 0] : List UInt8) ≠ [] ∧
      taggedInput D (false, [0, 0]) = taggedInput D (true, []) ∧
      ¬ Function.Injective (taggedInput D) := by
  intro D
  refine ⟨?_, ?_, by decide, rfl, ?_⟩
  · intro a b h
    cases a <;> cases b <;> first | rfl | cases h
  · intro he
    cases he
  · intro h
    have he : (false, ([0, 0] : List UInt8)) = (true, []) := h rfl
    cases he

end EnincaCrypto
