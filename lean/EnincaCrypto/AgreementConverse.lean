import EnincaCrypto.Lookup

/- EC-CB07-AgreementConverse, ec-source-agreementconverse-v1 §§A–C.
   ec-source-bip341-v1 L93–95,115–119,125–126,143. Only pre-hash SigMsg. -/
namespace EnincaCrypto.KeyPath.Lookup

open ScriptPubKey AmountOrigin

variable {c : Context} {d e : AmountOrigin.Lookup} {t : UInt8}

/-- A common successful byte string determines both data fields. -/
theorem recover_coin (w : Frame c) (a : ACP t) {x y : Coin} {b : B}
    (hx : d (current c).outpoint = some x) (hy : e (current c).outpoint = some y)
    (u : buildSigMsg (fill c x) t = some b) (v : buildSigMsg (fill c y) t = some b) :
    x = y := by
  have l := extract hx w a u
  have r := extract hy w a v
  have ha := l.2.1.symm.trans r.2.1
  have hs := l.2.2.1.symm.trans r.2.2.1
  obtain ⟨q, hq, eq⟩ := x.taproot
  obtain ⟨s, hs', es⟩ := y.taproot
  rw [eq, es] at hs
  have hr := eq.trans ((congrArg raw (ScriptPubKey.unique q s hq hs' hs)).trans es.symm)
  cases x
  cases y
  cases ha
  cases hr
  rfl

theorem agreement_iff (w : Frame c) (a : ACP t) (d e : AmountOrigin.Lookup) :
    message c d t = message c e t ↔
      d (current c).outpoint = e (current c).outpoint ∨
      (t = 131 ∧ c.outputs.length ≤ c.index.val) := by
  constructor
  · intro h
    cases u : message c d t with
    | none =>
      rcases (refusal_iff c d a).mp u with hd | ⟨_, bad⟩
      · rcases (refusal_iff c e a).mp (h.symm.trans u) with he | ⟨_, bad⟩
        · exact Or.inl (hd.trans he.symm)
        · exact Or.inr bad
      · exact Or.inr bad
    | some b =>
      have v := h.symm.trans u
      unfold message at u v
      obtain ⟨x, hx, ux⟩ := Option.bind_eq_some'.mp u
      obtain ⟨y, hy, vy⟩ := Option.bind_eq_some'.mp v
      exact Or.inl (hx.trans ((congrArg some (recover_coin w a hx hy ux vy)).trans hy.symm))
  · rintro (h | ⟨ht, hi⟩)
    · exact agreement c d e t h
    · have fail (f : AmountOrigin.Lookup) : message c f t = none := by
        cases u : message c f t with
        | none => rfl
        | some b => exact (Nat.not_lt.mpr hi (((success_iff c f a).mp ⟨b, u⟩).2 ht)).elim
      exact (fail d).trans (fail e).symm

theorem masked_responses :
    let k := { SigMsgLength.sample 4 none with outputs := [] }
    let y : Coin := { unitCoin with amount := 2, bound := by decide }
    let other : AmountOrigin.Lookup := fun _ => some y
    let p := (current k).outpoint
    Frame k ∧ ACP 131 ∧ k.outputs.length ≤ k.index.val ∧
      fixed p = some unitCoin ∧ other p = some y ∧ fixed p ≠ other p ∧
      message k fixed 131 = none ∧ message k other 131 = none := by
  intro k y other p
  refine ⟨frame_example none, Or.inr (Or.inr rfl), Nat.zero_le _, rfl, rfl, ?_,
    presence_insufficient.2.2.2,
    single_refused (c := k) (db := other) (x := y) rfl (Nat.zero_le _)⟩
  intro h
  exact (by decide : (1 : ℕ) ≠ 2) (congrArg Coin.amount (Option.some.inj h))

end EnincaCrypto.KeyPath.Lookup
