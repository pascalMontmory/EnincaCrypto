import EnincaCrypto.Cache
import Mathlib.Data.Set.Function

/- EC-CB07-Lookup, ec-source-retention-v1 §§A–C.
   Two snapshots in the same representation. No operational semantics for Core. -/
namespace EnincaCrypto.KeyPath.Retention

open AmountOrigin ScriptPubKey CompactSize Cache

variable {c : Context} {t : UInt8} {α : Type}

def point (c : Context) (i : Fin c.inputs.length) := (c.inputs.get i).outpoint

def aligned (c : Context) (J : Set (Fin c.inputs.length))
    (C : Fin c.inputs.length → Coin) (v : AmountOrigin.Lookup) :=
  ∀ j : J, v (point c j.val) = some (C j.val)

variable {J : Set (Fin c.inputs.length)} {C : Fin c.inputs.length → Coin}
  {u v : AmountOrigin.Lookup}

theorem criterion (h : aligned c J C u) (v : AmountOrigin.Lookup) :
    aligned c J C v ↔ Set.EqOn u v (Set.range fun j : J => point c j.val) := by
  rw [Set.eqOn_range]
  constructor
  · intro hv
    exact funext fun j => (h j).trans (hv j).symm
  · intro e j
    exact (congrFun e j).symm.trans (h j)

theorem at_current (h : aligned c J C u) (hi : c.index ∈ J) (v : AmountOrigin.Lookup) :
    aligned c {c.index} C v ↔ u (current c).outpoint = v (current c).outpoint := by
  have e : u (current c).outpoint = some (C c.index) := h ⟨_, hi⟩
  constructor
  · intro hv
    exact e.trans (hv ⟨_, rfl⟩).symm
  · intro eq j
    have hj : j.val = c.index := j.property
    rw [hj]
    exact eq.symm.trans e

variable {s : State c α} {rawVec : Fin c.inputs.length → α}
  {convert : α → Option Coin}

theorem slot (hs : s.spent = some rawVec) (hr : ready s = true)
    (hc : convert (rawVec c.index) = some (C c.index))
    (h : aligned c J C u) (hi : c.index ∈ J) :
    readSlot s = some (rawVec c.index) ∧
    projected s convert (current c).outpoint = u (current c).outpoint := by
  have r : readSlot s = some (rawVec c.index) := by simp [readSlot, hr, hs]
  refine ⟨r, ?_⟩
  rw [projected, r, Option.some_bind', hc]
  exact (h ⟨_, hi⟩).symm

theorem messages (hs : s.spent = some rawVec) (hr : ready s = true)
    (hc : convert (rawVec c.index) = some (C c.index))
    (h : aligned c J C u) (hi : c.index ∈ J) (w : Frame c) (a : ACP t)
    (v : AmountOrigin.Lookup) :
    Lookup.message c (projected s convert) t = Lookup.message c v t ↔
      aligned c {c.index} C v ∨ (t = 131 ∧ c.outputs.length ≤ c.index.val) := by
  rw [Lookup.agreement_iff w a, (slot hs hr hc h hi).2, at_current h hi]

theorem retained_fields (hs : s.spent = some rawVec) (hr : ready s = true)
    (hc : convert (rawVec c.index) = some (C c.index))
    (h : aligned c J C u) (hi : c.index ∈ J) (w : Frame c) (a : ACP t)
    (g : guardOK c t) (hv : Set.EqOn u v (Set.range fun j : J => point c j.val)) :
    ∃ b, Lookup.message c v t = some b ∧
      Lookup.message c (projected s convert) t = some b ∧
      slice b (offset t) 8 = leBytes 8 (C c.index).amount ∧
      slice b (offset t + 8) 35 = serialize (C c.index).script := by
  have e : v (current c).outpoint = some (C c.index) := (criterion h v).mpr hv ⟨_, hi⟩
  obtain ⟨b, hb⟩ := (Lookup.success_iff c v a).mpr ⟨⟨_, e⟩, g⟩
  have eq := (messages hs hr hc h hi w a v).mpr
    (.inl ((at_current h hi v).mpr ((h ⟨_, hi⟩).trans e.symm)))
  exact ⟨b, hb, eq.trans hb,
    ((Cache.fields s v w a convert (slot hs hr hc h hi).1 hc hb).mp eq.symm).2⟩

theorem disappearance (h : aligned c J C u) (hi : c.index ∈ J)
    (gone : v (current c).outpoint = none) (a : ACP t) :
    ¬ aligned c J C v ∧ Lookup.message c v t = none ∧
    u (current c).outpoint ≠ v (current c).outpoint := by
  have e : u (current c).outpoint = some (C c.index) := h ⟨_, hi⟩
  refine ⟨fun hv => ?_, (Lookup.refusal_iff c v a).mpr (.inl gone), by simp [e, gone]⟩
  exact Option.noConfusion (gone.symm.trans (hv ⟨_, hi⟩))

theorem outside (h : aligned c J C u) {p : B}
    (off : p ∉ Set.range fun j : J => point c j.val) (x : Option Coin) :
    aligned c J C (fun q => if q = p then x else u q) := by
  apply (criterion h _).mpr
  intro q hq
  exact (if_neg (show q ≠ p from fun e => off (e ▸ hq))).symm

/-- Only the later lookup changes. The same vector supplies both observations. -/
theorem replacement :
    let k := pair 0 1
    let C : Fin k.inputs.length → Coin := fun i => if i.val = 0 then unitCoin else second
    let s := forced unitCoin second
    let v : AmountOrigin.Lookup := fun _ => some second
    let p := (current k).outpoint
    Frame k ∧ ACP 129 ∧ s.spent = some C ∧ ready s = true ∧
    readSlot s = some unitCoin ∧ aligned k {k.index} C fixed ∧
    fixed p = some unitCoin ∧ v p = some second ∧ unitCoin.script = second.script ∧
    unitCoin.amount = 1 ∧ second.amount = 2 ∧ ¬ aligned k {k.index} C v ∧
    (∃ b, Lookup.message k (projected s some) 129 = some b) ∧
    (∃ b, Lookup.message k v 129 = some b) ∧
    Lookup.message k (projected s some) 129 ≠ Lookup.message k v 129 := by
  intro k C s v p
  have w : Frame k := ⟨rfl, rfl, rfl, rfl⟩
  have a : ACP 129 := .inl rfl
  have h : aligned k {k.index} C fixed := by
    intro j
    rw [show j.val = k.index from j.property]
    rfl
  have bad : ¬ aligned k {k.index} C v := by
    intro hv
    have e := (at_current h rfl v).mp hv
    exact (by decide : (1 : ℕ) ≠ 2) (congrArg Coin.amount (Option.some.inj e))
  refine ⟨w, a, rfl, rfl, rfl, h, rfl, rfl, rfl, rfl, rfl, bad,
    (Lookup.success_iff k _ a).mpr ⟨⟨unitCoin, rfl⟩, by decide⟩,
    (Lookup.success_iff k _ a).mpr ⟨⟨second, rfl⟩, by decide⟩, ?_⟩
  intro eq
  rcases (messages (s := s) (rawVec := C) (convert := some) rfl rfl rfl h rfl w a v).mp eq
    with hv | ⟨ht, _⟩
  · exact bad hv
  · exact (by decide : (129 : UInt8) ≠ 131) ht

theorem masked :
    let k := { SigMsgLength.sample 4 none with outputs := [] }
    let C : Fin k.inputs.length → Coin := fun _ => unitCoin
    let s : State k Coin := ⟨some C, true, false⟩
    let v : AmountOrigin.Lookup := fun _ => some second
    Frame k ∧ ACP 131 ∧ k.outputs.length ≤ k.index.val ∧ ready s = true ∧
    readSlot s = some unitCoin ∧ aligned k {k.index} C fixed ∧
    v (current k).outpoint = some second ∧ ¬ aligned k {k.index} C v ∧
    Lookup.message k (projected s some) 131 = none ∧ Lookup.message k v 131 = none := by
  intro k C s v
  obtain ⟨w, a, le, _, _, ne, l, r⟩ := Lookup.masked_responses
  have h : aligned k {k.index} C fixed := fun _ => rfl
  exact ⟨w, a, le, rfl, rfl, h, rfl, fun hv => ne ((at_current h rfl v).mp hv), l, r⟩

theorem boundary :
    let k := pair 1 1
    let s : State k Coin := ⟨some (fun i => if i.val = 0 then unitCoin else second),
      false, true⟩
    readSlot s = some second ∧ core s 131 .assertFail = .refused ∧
      ¬ guardOK (pair 1 0) 131 ∧ ¬ guardOK k 131 ∧ guardOK (pair 1 2) 131 := by
  obtain ⟨_, _, _, _, _, r, _, f⟩ := read_before_refusal
  exact ⟨r, f, by decide, by decide, by decide⟩

end EnincaCrypto.KeyPath.Retention
