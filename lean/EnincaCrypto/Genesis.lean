import EnincaCrypto.Prefix

/- EC-B05, ec-source-genesis-v1 §A. The first block belongs to the source.
   Only nonempty honest chains represent chains of Li–Guo v2, pp. 15–17. -/
namespace EnincaCrypto

variable {B : Type} {H N : ℕ}

def pruneGenesis (k : ℕ) (c : List B) : List B :=
  if c.length ≤ k then c.take 1 else prune k c

def OrderedGenesis (k : ℕ) (x : Trace H N B) : Prop :=
  ∀ r s, r ≤ s → ∀ i j, x.honest r i → x.honest s j →
    pruneGenesis k (x.chain r i) <+: x.chain s j

theorem genesis_prefix_iff (g : B) (k : ℕ) (u v : List B) :
    (prune k (g :: u) <+: g :: v) ↔ (pruneGenesis k (g :: u) <+: g :: v) := by
  unfold pruneGenesis
  split
  · rename_i h
    rw [prune_short k _ h]
    exact ⟨fun _ => ⟨v, rfl⟩, fun _ => List.nil_prefix _⟩
  · exact Iff.rfl

theorem ordered_genesis_iff (g : B) (k : ℕ) (x : Trace H N B)
    (hg : ∀ r i, x.honest r i → ∃ u, x.chain r i = g :: u) :
    OrderedPrefix k x ↔ OrderedGenesis k x := by
  have pair (r s : Fin H) (i j : Fin N) (hi : x.honest r i) (hj : x.honest s j) :
      (prune k (x.chain r i) <+: x.chain s j) ↔
      (pruneGenesis k (x.chain r i) <+: x.chain s j) := by
    obtain ⟨u, hu⟩ := hg r i hi
    obtain ⟨v, hv⟩ := hg s j hj
    rw [hu, hv]
    exact genesis_prefix_iff g k u v
  exact ⟨fun h r s hrs i j hi hj => (pair r s i j hi hj).mp (h r s hrs i j hi hj),
    fun h r s hrs i j hi hj => (pair r s i j hi hj).mpr (h r s hrs i j hi hj)⟩

theorem distinct_genesis (a b : B) (hne : a ≠ b) :
    (prune 1 [a] <+: [b]) ∧ ¬ (pruneGenesis 1 [a] <+: [b]) := by
  rw [prune_short 1 [a] le_rfl]
  refine ⟨List.nil_prefix _, ?_⟩
  change ¬ ([a] <+: [b])
  exact fun h => hne (List.cons_prefix_iff.mp h).1

theorem ordered_genesis_separation :
    ∃ x : Trace 2 1 (Fin 2), (∀ r i, x.honest r i ∧ x.chain r i = [r]) ∧
      OrderedPrefix 1 x ∧ ¬ OrderedGenesis 1 x := by
  let x : Trace 2 1 (Fin 2) := ⟨fun r _ => [r], fun _ _ => True, fun _ _ => True⟩
  refine ⟨x, fun _ _ => ⟨trivial, rfl⟩, ?_, ?_⟩
  · intro r s _ i j _ _
    rw [prune_short 1 _ (show (x.chain r i).length ≤ 1 from le_rfl)]
    exact List.nil_prefix _
  · intro h
    exact (distinct_genesis (0 : Fin 2) 1 (by decide)).2 (h 0 1 (by decide) 0 0 trivial trivial)

end EnincaCrypto
