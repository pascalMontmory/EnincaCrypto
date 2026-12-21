import EnincaCrypto.Retention

/- EC-CB07-Lookup, ec-source-checked-view-v1 §§A–B.
   Raw outputs, not the metadata of the UTXO entries. -/
namespace EnincaCrypto.KeyPath.Retention

open AmountOrigin ScriptPubKey CompactSize Cache

theorem checked_fields {c : Context} {t : UInt8} {α : Type}
    {J : Set (Fin c.inputs.length)} {changed : Set B}
    {initial live reference : B → Option α}
    {old now : Fin c.inputs.length → α} {s : State c α}
    {convert : α → Option Coin} {x : Coin}
    (copied : ∀ j : J, initial (point c j.val) = some (old j.val))
    (cover : ∀ p, initial p ≠ live p → p ∈ changed)
    (away : ∀ j : J, point c j.val ∉ changed)
    (checked : ∀ j : J, live (point c j.val) = reference (point c j.val))
    (hi : c.index ∈ J) (hs : s.spent = some now) (hr : ready s = true)
    (kept : now c.index = old c.index) (hc : convert (old c.index) = some x)
    (w : Frame c) (a : ACP t) (g : guardOK c t) :
    (∀ j : J, reference (point c j.val) = some (old j.val)) ∧
    ∃ b, Lookup.message c (fun p => (reference p).bind convert) t = some b ∧
      Lookup.message c (projected s convert) t = some b ∧
      slice b (offset t) 8 = leBytes 8 x.amount ∧
      slice b (offset t + 8) 35 = serialize x.script := by
  have stable (j : J) : initial (point c j.val) = reference (point c j.val) :=
    by
      apply Eq.trans _ (checked j)
      exact Classical.byContradiction fun h => away j (cover _ h)
  refine ⟨fun j => (stable j).symm.trans (copied j), ?_⟩
  have h : aligned c {c.index} (fun _ => x) (fun p => (initial p).bind convert) := by
    intro j
    rw [show j.val = c.index from j.property]
    have e : initial (point c c.index) = some (old c.index) := copied ⟨_, hi⟩
    change (initial (point c c.index)).bind convert = some x
    rw [e, Option.some_bind']
    exact hc
  apply retained_fields hs hr (show convert (now c.index) = some x by rw [kept, hc]) h rfl w a g
  rintro _ ⟨j, rfl⟩
  exact congrArg (fun z : Option α => z.bind convert)
    (stable ⟨j.val, (show j.val = c.index from j.property).symm ▸ hi⟩)

end EnincaCrypto.KeyPath.Retention
