import EnincaCrypto.AmountOrigin

/- EC-CB07-Lookup. ec-source-lookup-v1 §§A–C.
   ec-source-bip341-v1 L93–95,115–126,143. Missing data policy is local. -/
namespace EnincaCrypto.KeyPath.Lookup

open ScriptPubKey AmountOrigin

def message (c : Context) (db : AmountOrigin.Lookup) (t : UInt8) : Option B :=
  (db (current c).outpoint).bind fun x => buildSigMsg (fill c x) t

variable (c : Context) (db : AmountOrigin.Lookup) {t : UInt8}

theorem success_iff (a : ACP t) :
    (∃ b, message c db t = some b) ↔
      (∃ x, db (current c).outpoint = some x) ∧
      (t = 131 → c.index.val < c.outputs.length) := by
  constructor
  · rintro ⟨b, hb⟩
    obtain ⟨x, hx, h⟩ := Option.bind_eq_some'.mp (show
      (db (current c).outpoint).bind (fun x => buildSigMsg (fill c x) t) = some b from hb)
    exact ⟨⟨x, hx⟩, (success hx a).mp ⟨b, h⟩⟩
  · rintro ⟨⟨x, hx⟩, g⟩
    rw [message, hx, Option.some_bind']
    exact (success hx a).mpr g

theorem refusal_iff (a : ACP t) :
    message c db t = none ↔
      db (current c).outpoint = none ∨
      (∃ x, db (current c).outpoint = some x) ∧
        t = 131 ∧ c.outputs.length ≤ c.index.val := by
  constructor
  · intro hm
    cases hx : db (current c).outpoint with
    | none => exact Or.inl rfl
    | some x =>
      have bad : ¬ (t = 131 → c.index.val < c.outputs.length) := by
        intro g
        obtain ⟨b, hb⟩ := (success_iff c db a).mpr ⟨⟨x, hx⟩, g⟩
        rw [hm] at hb
        contradiction
      exact Or.inr ⟨⟨x, rfl⟩, Classical.byContradiction fun h => bad fun e => (h e).elim,
        Nat.le_of_not_gt fun lt => bad fun _ => lt⟩
  · rintro (h | ⟨⟨x, hx⟩, rfl, hi⟩)
    · rw [message, h, Option.none_bind']
    · rw [message, hx, Option.some_bind']
      exact single_refused hx hi

theorem disjoint (h : db (current c).outpoint = none) :
    ¬ ∃ x, db (current c).outpoint = some x := by
  rintro ⟨x, hx⟩
  rw [h] at hx
  contradiction

theorem agreement (otherDB : AmountOrigin.Lookup) (t : UInt8)
    (h : db (current c).outpoint = otherDB (current c).outpoint) :
    message c db t = message c otherDB t := by
  unfold message
  exact Option.bind_congr' h fun _ _ => rfl

theorem guard_insufficient :
    let d := SigMsgLength.sample 4 none
    let absent : AmountOrigin.Lookup := fun _ => none
    ACP 131 ∧ d.index.val < d.outputs.length ∧
      absent (current d).outpoint = none ∧ message d absent 131 = none :=
  ⟨Or.inr (Or.inr rfl), by decide, rfl, rfl⟩

theorem presence_insufficient :
    let d := { SigMsgLength.sample 4 none with outputs := [] }
    ACP 131 ∧ fixed (current d).outpoint = some unitCoin ∧
      d.outputs.length ≤ d.index.val ∧ message d fixed 131 = none := by
  intro d
  exact ⟨Or.inr (Or.inr rfl), rfl, Nat.zero_le _,
    single_refused (c := d) (db := fixed) (x := unitCoin) rfl (Nat.zero_le _)⟩

end EnincaCrypto.KeyPath.Lookup
