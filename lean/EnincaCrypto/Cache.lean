import EnincaCrypto.AgreementConverse

/- EC-CB07-Lookup, ec-source-lookup-core28-v1 §§B–D.
   ec-source-core28-interpreter-cpp-v1 L1400–1453,1465–1475,1497–1564.
   ec-source-bip341-v1 L93–95,115–119,125–126. ACP only, active assertions. -/
namespace EnincaCrypto.KeyPath.Cache

open AmountOrigin ScriptPubKey CompactSize

inductive Policy where
  | fail | assertFail

inductive Outcome where
  | ok | refused | assertion

/-- Fresh initialization. The vector is either absent or complete.
    Detection summarizes the scan, independently of forced preparation. -/
structure State (c : Context) (α : Type) where
  spent : Option (Fin c.inputs.length → α)
  forceInit : Bool
  detected : Bool

variable {α : Type} {c : Context} {t : UInt8}

def ready (s : State c α) : Bool :=
  let spentReady := s.spent.isSome
  let taprootReady := spentReady && (s.forceInit || s.detected)
  taprootReady && spentReady

/-- The current slot is read before SINGLE can refuse. -/
def readSlot (s : State c α) : Option α :=
  if ready s then s.spent.map (fun v => v c.index) else none

def guardOK (c : Context) (t : UInt8) := t = 131 → c.index.val < c.outputs.length
instance (c : Context) (t : UInt8) : Decidable (guardOK c t) := by unfold guardOK; infer_instance

def present (c : Context) (d : AmountOrigin.Lookup) :=
  ∃ x, d (current c).outpoint = some x

def core (s : State c α) (t : UInt8) (p : Policy) : Outcome :=
  if ready s then
    if guardOK c t then .ok else .refused
  else match p with
    | .fail => .refused
    | .assertFail => .assertion

def normal (c : Context) (d : AmountOrigin.Lookup) (t : UInt8) : Outcome :=
  match Lookup.message c d t with
  | some _ => .ok
  | none => .refused

variable (s : State c α) (d : AmountOrigin.Lookup)

theorem normal_form (a : ACP t) :
    normal c d t = if (d (current c).outpoint).isSome ∧ guardOK c t then
      Outcome.ok else Outcome.refused := by
  unfold normal
  cases h : d (current c).outpoint with
  | none =>
    rw [(Lookup.refusal_iff c d a).mpr (.inl h)]
    simp
  | some x =>
    by_cases g : guardOK c t
    · obtain ⟨b, hb⟩ := (Lookup.success_iff c d a).mpr ⟨⟨x, h⟩, g⟩
      rw [hb]
      simp [g]
    · have ht : t = 131 := Classical.byContradiction fun ne => g fun e => (ne e).elim
      rw [(Lookup.refusal_iff c d a).mpr
        (.inr ⟨⟨x, h⟩, ht, Nat.le_of_not_gt fun lt => g fun _ => lt⟩)]
      simp [g]

theorem fail_transfers (a : ACP t) :
    ((normal c d t = .ok → core s t .fail = .ok) ↔
      ¬ guardOK c t ∨ ¬ present c d ∨ ready s = true) ∧
    ((core s t .fail = .ok → normal c d t = .ok) ↔
      ¬ guardOK c t ∨ ready s ≠ true ∨ present c d) := by
  rw [normal_form d a]
  cases h : d (current c).outpoint <;> cases r : ready s <;>
    by_cases g : guardOK c t <;> simp [present, h, core, r, g]

theorem fail_iff (a : ACP t) :
    normal c d t = core s t .fail ↔ ¬ guardOK c t ∨ (present c d ↔ ready s = true) := by
  rw [normal_form d a]
  cases h : d (current c).outpoint <;> cases r : ready s <;>
    by_cases g : guardOK c t <;> simp [present, h, core, r, g]

theorem assert_iff (a : ACP t) :
    normal c d t = core s t .assertFail ↔ ready s = true ∧ (¬ guardOK c t ∨ present c d) := by
  rw [normal_form d a]
  cases h : d (current c).outpoint <;> cases r : ready s <;>
    by_cases g : guardOK c t <;> simp [present, h, core, r, g]

theorem assertion_iff (p : Policy) (t : UInt8) :
    core s t p = .assertion ↔ p = .assertFail ∧ ready s = false := by
  cases p <;> cases r : ready s <;> by_cases g : guardOK c t <;> simp [core, r, g]

/-- A constant provider models only the current point of this particular context. -/
def projected (s : State c α) (convert : α → Option Coin) : AmountOrigin.Lookup :=
  fun _ => (readSlot s).bind convert

/-- Only the slot actually read must be convertible. -/
theorem projection (a : ACP t) (convert : α → Option Coin)
    (valid : ∀ y, readSlot s = some y → ∃ x, convert y = some x) :
    normal c (projected s convert) t = core s t .fail ∧
    (normal c (projected s convert) t = core s t .assertFail ↔ ready s = true) := by
  have link : present c (projected s convert) ↔ ready s = true := by
    unfold present projected
    cases h : readSlot s with
    | none =>
      have hr : ready s = false := by
        cases e : ready s with
        | false => rfl
        | true =>
          rw [readSlot, if_pos e] at h
          cases v : s.spent with
          | none => simp [ready, v] at e
          | some f => simp [v] at h
      simp [hr]
    | some y =>
      have hr : ready s = true := by
        cases e : ready s with
        | true => rfl
        | false => simp [readSlot, e] at h
      exact ⟨fun _ => hr, fun _ => valid y h⟩
  rw [fail_iff s _ a, assert_iff s _ a]
  exact ⟨.inr link, And.left, fun hr => ⟨hr, .inr (link.mpr hr)⟩⟩

theorem fields (w : Frame c) (a : ACP t) (convert : α → Option Coin)
    {y : α} {x : Coin} {b : B} (hy : readSlot s = some y) (hx : convert y = some x)
    (hb : Lookup.message c d t = some b) :
    Lookup.message c d t = Lookup.message c (projected s convert) t ↔
      d (current c).outpoint = some x ∧
      slice b (offset t) 8 = leBytes 8 x.amount ∧
      slice b (offset t + 8) 35 = serialize x.script := by
  have hp : projected s convert (current c).outpoint = some x := by
    rw [projected, hy, Option.some_bind']
    exact hx
  have g := ((Lookup.success_iff c d a).mp ⟨b, hb⟩).2
  rw [Lookup.agreement_iff w a, hp]
  constructor
  · rintro (hd | ⟨ht, hi⟩)
    · rw [Lookup.message, hd, Option.some_bind'] at hb
      have e := extract hd w a hb
      exact ⟨hd, e.1, e.2.2.1⟩
    · exact (Nat.not_lt.mpr hi (g ht)).elim
  · exact fun h => .inl h.1

/- Section D. Distinct 36-byte outpoints, two inputs and n output placeholders. -/
def pair (i : Fin 2) (n : ℕ) : Context :=
  let base := SigMsgLength.sample 4 none
  let first := current base
  { base with
    inputs := [first, { first with outpoint := List.replicate 36 1 }]
    index := i
    indexLE := leBytes 4 i.val
    outputs := List.replicate n [] }

def empty (c : Context) : State c Coin := ⟨none, false, false⟩

def second : Coin := { unitCoin with amount := 2, bound := by decide }

def forced (x y : Coin) : State (pair 0 1) Coin :=
  ⟨some (fun i => if i.val = 0 then x else y), true, false⟩

theorem availability :
    let k := pair 0 1
    let u := empty k
    let v := forced unitCoin second
    let absent : AmountOrigin.Lookup := fun _ => none
    present k fixed ∧ guardOK k 129 ∧ ready u = false ∧
    normal k fixed 129 = .ok ∧ core u 129 .fail = .refused ∧
    core u 129 .assertFail = .assertion ∧
    ¬ present k absent ∧ ready v = true ∧ normal k absent 129 = .refused ∧
    core v 129 .fail = .ok ∧ core v 129 .assertFail = .ok := by
  intro k u v absent
  exact ⟨⟨unitCoin, rfl⟩, by decide, rfl, rfl, rfl, rfl,
    Lookup.disjoint k absent rfl, rfl, rfl, rfl, rfl⟩

theorem single_boundary :
    let k := pair 1 1
    let l := pair 1 2
    present k fixed ∧ ¬ guardOK k 131 ∧ ready (empty k) = false ∧
    normal k fixed 131 = .refused ∧ core (empty k) 131 .fail = .refused ∧
    core (empty k) 131 .assertFail = .assertion ∧
    guardOK l 131 ∧ normal l fixed 131 = .ok ∧ core (empty l) 131 .fail = .refused ∧
    core (empty l) 131 .assertFail = .assertion := by
  intro k l
  exact ⟨⟨unitCoin, rfl⟩, by decide, rfl, rfl, rfl, rfl, by decide, rfl, rfl, rfl⟩

theorem read_before_refusal :
    let k := pair 1 1
    let v : State k Coin := ⟨some (fun i => if i.val = 0 then unitCoin else second),
      false, true⟩
    let cold := { v with detected := false }
    cold.spent = v.spent ∧ ready cold = false ∧ readSlot cold = none ∧
    core cold 131 .assertFail = .assertion ∧ ready v = true ∧
    readSlot v = some second ∧ core v 131 .fail = .refused ∧
    core v 131 .assertFail = .refused :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

theorem permutation :
    let k := pair 0 1
    let u := forced unitCoin second
    let v := forced second unitCoin
    let f := projected u some
    let g := projected v some
    Frame k ∧ ACP 129 ∧ ready u = true ∧ ready v = true ∧
    readSlot u = some unitCoin ∧ readSlot v = some second ∧
    unitCoin.script = second.script ∧ unitCoin.amount = 1 ∧ second.amount = 2 ∧
    (∀ p, core u 129 p = .ok ∧ core v 129 p = .ok) ∧
    normal k f 129 = .ok ∧ normal k g 129 = .ok ∧
    Lookup.message k f 129 ≠ Lookup.message k g 129 := by
  intro k u v f g
  have w : Frame k := ⟨rfl, rfl, rfl, rfl⟩
  have a : ACP 129 := .inl rfl
  refine ⟨w, a, rfl, rfl, rfl, rfl, rfl, rfl, rfl, fun _ => ⟨rfl, rfl⟩, rfl, rfl, ?_⟩
  intro h
  rcases (Lookup.agreement_iff w a f g).mp h with he | ⟨ht, _⟩
  · have eq : unitCoin = second := Option.some.inj he
    exact (by decide : unitCoin.amount ≠ second.amount) (congrArg Coin.amount eq)
  · exact (by decide : (129 : UInt8) ≠ 131) ht

end EnincaCrypto.KeyPath.Cache
