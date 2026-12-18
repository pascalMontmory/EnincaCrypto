import Mathlib.Data.List.Infix
import Mathlib.MeasureTheory.OuterMeasure.Basic
import Mathlib.Tactic.NormNum

/- EC-B05 §B, ec-source-prefix-v1. Abstract traces, no protocol transitions. -/
namespace EnincaCrypto
open MeasureTheory
open scoped ENNReal BigOperators

variable {H N : ℕ} {B T Ω : Type}

structure Trace (H N : ℕ) (B : Type) where
  chain : Fin H → Fin N → List B
  honest : Fin H → Fin N → Prop
  reports : Fin H → Fin N → Prop

def prune (k : ℕ) (c : List B) := c.take (c.length - k)

def InRound (k : ℕ) (x : Trace H N B) (r : Fin H) : Prop :=
  ∀ i j, x.honest r i → x.honest r j →
    (prune k (x.chain r i) <+: x.chain r j) ∧ (prune k (x.chain r j) <+: x.chain r i)

def OrderedPrefix (k : ℕ) (x : Trace H N B) : Prop :=
  ∀ r s, r ≤ s → ∀ i j, x.honest r i → x.honest s j →
    prune k (x.chain r i) <+: x.chain s j

def Persists (k : ℕ) (read : B → List T) (x : Trace H N B) : Prop :=
  ∀ r s, r ≤ s → ∀ i j, x.honest r i → x.honest s j →
    x.reports r i → x.reports s j → ∀ a b t, a + k + 1 < (x.chain r i).length →
    ((x.chain r i).get? a).bind (fun z => (read z).get? b) = some t →
    ((x.chain s j).get? a).bind (fun z => (read z).get? b) = some t

theorem prune_short (k : ℕ) (c : List B) (h : c.length ≤ k) : prune k c = [] := by
  simp [prune, Nat.sub_eq_zero_of_le h]

theorem ordered_inRound {k : ℕ} {x : Trace H N B} (h : OrderedPrefix k x) :
    ∀ r, InRound k x r :=
  fun r i j hi hj => ⟨h r r le_rfl i j hi hj, h r r le_rfl j i hj hi⟩

theorem ordered_persists {k : ℕ} {x : Trace H N B} (read : B → List T)
    (h : OrderedPrefix k x) : Persists k read x := by
  intro r s hrs i j hi hj _ _ a b t ha ht
  obtain ⟨tail, he⟩ := h r s hrs i j hi hj
  have ha' : a < (x.chain r i).length - k := by omega
  have hp : a < (prune k (x.chain r i)).length := by
    rw [prune, List.length_take]
    omega
  rw [← he, List.get?_append hp, prune, List.get?_take ha']
  exact ht

theorem round_separation :
    ∃ x : Trace 2 1 (Fin 2), (∀ r, InRound 1 x r) ∧
      (∀ r i, x.honest r i ∧ x.reports r i ∧ (x.chain r i).length = 3) ∧
      Persists 1 (fun z => [z]) x ∧ ¬ OrderedPrefix 1 x := by
  let x : Trace 2 1 (Fin 2) := ⟨fun r _ => [0,r,r], fun _ _ => True, fun _ _ => True⟩
  refine ⟨x, ?_, fun _ _ => ⟨trivial, trivial, rfl⟩, ?_, ?_⟩
  · intro r i j _ _
    exact ⟨⟨[r], rfl⟩, ⟨[r], rfl⟩⟩
  · intro r s _ i j _ _ _ _ a b t ha
    change a + 1 + 1 < 3 at ha
    have hz : a = 0 := by omega
    subst a
    exact fun ht => ht
  · intro h
    have e := h 0 1 (by decide) 0 0 trivial trivial
    change ([0,0] : List (Fin 2)) <+: [0,1,1] at e
    have bad : (0 : Fin 2) = 1 := (List.cons_prefix_iff.mp (List.cons_prefix_iff.mp e).2).1
    exact (by decide : (0 : Fin 2) ≠ 1) bad

variable {F : Type} [FunLike F (Set Ω) ℝ≥0∞] [OuterMeasureClass F Ω]

theorem round_failure_bound (μ : F) (hn : μ Set.univ = 1)
    (X : Ω → Trace H N B) (k : ℕ) (ε : Fin H → ℝ≥0∞)
    (hb : ∀ r, μ {w | ¬ InRound k (X w) r} ≤ ε r) :
    μ {w | ¬ ∀ r, InRound k (X w) r} ≤ min 1 (∑ r, ε r) := by
  refine le_min ((measure_mono (Set.subset_univ _)).trans_eq hn) ?_
  let E := fun r => {w | ¬ InRound k (X w) r}
  refine le_trans (measure_mono ?_) ((measure_iUnion_fintype_le μ E).trans
    (Finset.sum_le_sum (fun r _ => hb r)))
  intro w hw
  exact Set.mem_iUnion.mpr (not_forall.mp hw)

theorem shared_event_bound (μ : F) (X : Ω → Trace H N B) (k : ℕ)
    (read : B → List T) (G : Set Ω) (hg : ∀ w ∈ G, OrderedPrefix k (X w)) :
    μ {w | ¬ ((∀ r, InRound k (X w) r) ∧ Persists k read (X w))} ≤ μ Gᶜ := by
  apply measure_mono
  intro w hw h
  exact hw ⟨ordered_inRound (hg w h), ordered_persists read (hg w h)⟩

def intervalGood (E : ℕ → ℕ → Set Ω) (s r : ℕ) : Set Ω :=
  {w | ∀ u v, 1 ≤ u → u ≤ s → r ≤ v → w ∈ E u v}

theorem intervalGood_subset (E : ℕ → ℕ → Set Ω) {s a b r : ℕ}
    (hs : s ≤ a) (hr : b ≤ r) : intervalGood E a b ⊆ intervalGood E s r :=
  fun _ h u v hu hus hrv => h u v hu (hus.trans hs) (hr.trans hrv)

def fairMass (e : Bool → Bool) : ℚ :=
  ((if e false then 1 else 0) + (if e true then 1 else 0)) / 2

theorem two_event_loss :
    fairMass (!·) = 1 / 2 ∧ fairMass id = 1 / 2 ∧
    (∀ x : Bool, (!x && x) = false) ∧ fairMass (fun x => !x || x) = 1 := by
  refine ⟨?_, ?_, by intro x; cases x <;> rfl, ?_⟩ <;> norm_num [fairMass]

end EnincaCrypto
