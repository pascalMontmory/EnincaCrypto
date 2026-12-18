import EnincaCrypto.Precheck
import EnincaCrypto.TaggedInput
import Mathlib.Data.Option.Basic

/- EC-CB07-Composition, ec-source-composition-v1 §§A–D.
   ec-source-bip341-v1 L54,61–65,91–126,139–144. Serialized fields are inputs.
   ec-source-bip340-v1 L177–190 via the abstract predicate of Precheck. -/
namespace EnincaCrypto.KeyPath

abbrev B := SigBytes

structure Input where
  outpoint : B
  amount : B
  script : B
  sequence : B

structure Context where
  version : B
  lockTime : B
  inputs : List Input
  index : Fin inputs.length
  indexLE : B
  outputs : List B
  annexTail : Option B
  compactSize : ℕ → B
  hash : B → B
  width : ∀ x, (hash x).length = 32

def decode (w : B) : Option (UInt8 × B) :=
  if w.length = 64 then some (0, w)
  else match w.drop 64 with
    | [t] => if t = 0 then none else some (t, w.take 64)
    | _ => none

def Form (w : B) (t : UInt8) (s : B) : Prop :=
  s.length = 64 ∧ ((t = 0 ∧ w = s) ∨ (t ≠ 0 ∧ w = s ++ [t]))

theorem decode_exact (w : B) (t : UInt8) (s : B) :
    decode w = some (t, s) ↔ Form w t s := by
  constructor
  · unfold decode
    split
    · rename_i h
      rintro h'
      cases h'
      exact ⟨h, Or.inl ⟨rfl, rfl⟩⟩
    · split
      · rename_i u hu
        split
        · simp
        · rename_i hn
          intro h
          cases h
          have hlen := congrArg List.length hu
          rw [List.length_drop] at hlen
          change w.length - 64 = 1 at hlen
          refine ⟨by rw [List.length_take]; omega, Or.inr ⟨hn, ?_⟩⟩
          rw [← hu, List.take_append_drop]
      · simp
  · rintro ⟨hs, (⟨rfl, rfl⟩ | ⟨ht, rfl⟩)⟩
    · simp [decode, hs]
    · simp [decode, List.drop_left' hs, List.take_left' hs, hs, ht]

def allowed (t : UInt8) : Prop :=
  t = 0 ∨ t = 1 ∨ t = 2 ∨ t = 3 ∨ t = 129 ∨ t = 130 ∨ t = 131

instance (t : UInt8) : Decidable (allowed t) := by unfold allowed; infer_instance

variable (c : Context)

def payload (t : UInt8) : B :=
  let mode := t &&& 3
  let acp := t &&& 128 = 128
  let i := c.inputs.get c.index
  let H := fun f : Input → B => c.hash ((c.inputs.map f).join)
  let aggregates := if acp then [] else
    H Input.outpoint ++ H Input.amount ++ H Input.script ++ H Input.sequence
  let outs := if mode = 2 ∨ mode = 3 then [] else c.hash c.outputs.join
  let current := if acp then i.outpoint ++ i.amount ++ i.script ++ i.sequence else c.indexLE
  let annex := match c.annexTail with
    | none => []
    | some a => c.hash (c.compactSize (a.length + 1) ++ (80 :: a))
  [t] ++ c.version ++ c.lockTime ++ aggregates ++ outs ++
    [if c.annexTail.isSome then 1 else 0] ++ current ++ annex

def buildSigMsg (t : UInt8) : Option B :=
  (guard (t ∈ [0, 1, 2, 3, 129, 130, 131]) : Option Unit).bind fun _ =>
    if (t &&& 3) = 3 then
      (c.outputs.get? c.index.val).bind fun o => some (payload c t ++ c.hash o)
    else some (payload c t)

/- Independent field table indexed by the seven encodings, without bit tests. -/
def fields (t : UInt8) : B :=
  let i := c.inputs.get c.index
  let allInputs := [c.hash (c.inputs.map Input.outpoint).join,
    c.hash (c.inputs.map Input.amount).join, c.hash (c.inputs.map Input.script).join,
    c.hash (c.inputs.map Input.sequence).join]
  let (spend, extra) : B × B := match c.annexTail with
    | none => ([0], [])
    | some a => ([1], c.hash (c.compactSize (80 :: a).length ++ (80 :: a)))
  ([ [t], c.version, c.lockTime ] ++
    (if t = 129 ∨ t = 130 ∨ t = 131 then [] else allInputs) ++
    (if t = 0 ∨ t = 1 ∨ t = 129 then [c.hash c.outputs.join] else []) ++
    [spend] ++ (if t = 129 ∨ t = 130 ∨ t = 131 then
      [i.outpoint, i.amount, i.script, i.sequence] else [c.indexLE]) ++ [extra]).join

def Message (t : UInt8) (b : B) : Prop :=
  allowed t ∧ (if t = 3 ∨ t = 131 then
    ∃ h : c.index.val < c.outputs.length,
      b = fields c t ++ c.hash (c.outputs.get ⟨c.index.val, h⟩)
    else b = fields c t)

theorem modes (t : UInt8) (ht : allowed t) :
    ((t &&& 128) = 128 ↔ t = 129 ∨ t = 130 ∨ t = 131) ∧
    ((t &&& 3) = 3 ↔ t = 3 ∨ t = 131) ∧
    (¬ ((t &&& 3) = 2 ∨ (t &&& 3) = 3) ↔ t = 0 ∨ t = 1 ∨ t = 129) := by
  rcases ht with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide

theorem payload_exact (t : UInt8) (ht : allowed t) : payload c t = fields c t := by
  obtain ⟨ha, _, ho⟩ := modes t ht
  unfold payload fields
  simp only [← ha, ← ho, ite_not]
  cases c.annexTail <;> simp only [Option.isSome] <;> split_ifs <;>
    simp [List.join, List.append_assoc] <;> contradiction

theorem build_exact (t : UInt8) (b : B) :
    buildSigMsg c t = some b ↔ Message c t b := by
  unfold buildSigMsg Message
  simp only [Option.bind_eq_some', Option.guard_eq_some']
  have table : t ∈ [0, 1, 2, 3, 129, 130, 131] ↔ allowed t := by simp [allowed]
  simp only [table]
  by_cases ht : allowed t
  · simp only [ht, true_and, exists_const, (modes t ht).2.1, payload_exact c t ht]
    split
    · rw [Option.bind_eq_some']
      constructor
      · rintro ⟨o, ho, he⟩
        obtain ⟨h, rfl⟩ := List.get?_eq_some.mp ho
        exact ⟨h, (Option.some.inj he).symm⟩
      · rintro ⟨h, rfl⟩
        exact ⟨_, List.get?_eq_get h, rfl⟩
    · simp [eq_comm]
  · simp [ht]

def preimage (b : B) : B :=
  taggedInput c.hash ("TapSighash".toUTF8.data.toList, 0 :: b)

def explicitInput (b : B) : B :=
  let d := c.hash [84, 97, 112, 83, 105, 103, 104, 97, 115, 104]
  d ++ d ++ [0] ++ b

theorem input_exact (b : B) : preimage c b = explicitInput c b := by
  simp only [explicitInput]
  rw [List.append_assoc _ [(0 : UInt8)] b]
  rfl

def digest (b : B) : B := c.hash (preimage c b)

def prescribed (b : B) : B := c.hash (explicitInput c b)

theorem digest_exact (b : B) : digest c b = prescribed c b :=
  congrArg c.hash (input_exact c b)

def prepare (w : B) : Option (B × B) :=
  (decode w).bind fun p =>
    (buildSigMsg c p.1).bind fun b => some (digest c b, p.2)

variable (V : B → B → B → Prop) (q w : B)

def Accept : Prop := ∃ m s, prepare c w = some (m, s) ∧ V q m s

theorem accept_exact :
    Accept c V q w ↔ ∃ t s b, Form w t s ∧ Message c t b ∧ V q (prescribed c b) s := by
  constructor
  · rintro ⟨m, s, h, hv⟩
    obtain ⟨⟨t, u⟩, hd, hb⟩ := Option.bind_eq_some'.mp h
    obtain ⟨b, he, hp⟩ := Option.bind_eq_some'.mp hb
    change some (digest c b, u) = some (m, s) at hp
    cases hp
    exact ⟨t, s, b, (decode_exact ..).mp hd, (build_exact ..).mp he,
      by rw [← digest_exact]; exact hv⟩
  · rintro ⟨t, s, b, hd, hb, hv⟩
    refine ⟨_, _, ?_, hv⟩
    simp [prepare, (decode_exact ..).mpr hd, (build_exact ..).mpr hb, digest_exact]

theorem composition {A : Type} [AddCommGroup A] (C : SigModel A)
    (h : Accept c (sigVerify C) q w) :
    ∃ t s b m, decode w = some (t, s) ∧ Form w t s ∧
      buildSigMsg c t = some b ∧ Message c t b ∧ m = prescribed c b ∧
      m.length = 32 ∧ prepare c w = some (m, s) ∧ sigVerify C q m s := by
  obtain ⟨t, s, b, hd, hb, hv⟩ := (accept_exact ..).mp h
  have d := (decode_exact ..).mpr hd
  have e := (build_exact ..).mpr hb
  exact ⟨t, s, b, _, d, hd, e, hb, rfl, c.width _, by simp [prepare, d, e, digest_exact], hv⟩

theorem bad_length (h64 : w.length ≠ 64) (h65 : w.length ≠ 65) : ¬ Accept c V q w := by
  intro h
  obtain ⟨t, s, _, ⟨hs, (⟨_, rfl⟩ | ⟨_, rfl⟩)⟩, _⟩ := (accept_exact ..).mp h
  · exact h64 hs
  · exact h65 (by simp [hs])

theorem short (hs : w.length = 64) :
    Accept c V q w ↔ V q (prescribed c (fields c 0)) w := by
  have hm : Message c 0 (fields c 0) := by
    exact ⟨Or.inl rfl, by rw [if_neg (by decide)]⟩
  simp [Accept, prepare, decode, hs, (build_exact ..).mpr hm, digest_exact]
  constructor
  · rintro ⟨_, _, ⟨rfl, rfl⟩, hv⟩
    exact hv
  · exact fun hv => ⟨_, _, ⟨rfl, rfl⟩, hv⟩

theorem long (hs : w.length = 64) (t : UInt8) :
    Accept c V q (w ++ [t]) ↔ t ≠ 0 ∧ ∃ b, Message c t b ∧ V q (prescribed c b) w := by
  rw [accept_exact]
  constructor
  · rintro ⟨u, s, b, hf, hm, hv⟩
    have hd := (decode_exact ..).mpr hf
    simp [decode, List.drop_left' hs, List.take_left' hs, hs] at hd
    split at hd
    · contradiction
    · cases hd
      exact ⟨by assumption, b, hm, hv⟩
  · rintro ⟨ht, b, hm, hv⟩
    exact ⟨t, w, b, ⟨hs, Or.inr ⟨ht, rfl⟩⟩, hm, hv⟩

theorem length65 (hw : w.length = 65) :
    ∃ t, w.drop 64 = [t] ∧ (w.take 64).length = 64 ∧
      (Accept c V q w ↔ t ≠ 0 ∧ ∃ b, Message c t b ∧ V q (prescribed c b) (w.take 64)) := by
  have h : (w.drop 64).length = 1 := by simp [hw]
  obtain ⟨t, ht⟩ := List.length_eq_one.mp h
  have hs : (w.take 64).length = 64 := by simp [hw]
  refine ⟨t, ht, hs, ?_⟩
  have e := long c V q (w.take 64) hs t
  have hw' : w.take 64 ++ [t] = w := by rw [← ht, List.take_append_drop]
  rw [hw'] at e
  exact e

theorem zero_suffix (hs : w.length = 64) : ¬ Accept c V q (w ++ [0]) := by
  simp [long c V q w hs]

theorem undefined_type (hs : w.length = 64) (t : UInt8) (ht : ¬ allowed t) :
    ¬ Accept c V q (w ++ [t]) := by
  intro h
  obtain ⟨_, _, hm, _⟩ := (long c V q w hs t).mp h
  exact ht hm.1

theorem single (hs : w.length = 64) (t : UInt8) (ht : t = 3 ∨ t = 131) :
    Accept c V q (w ++ [t]) ↔ ∃ h : c.index.val < c.outputs.length,
      V q (prescribed c (fields c t ++ c.hash (c.outputs.get ⟨c.index.val, h⟩))) w := by
  have ha : allowed t := by rcases ht with rfl | rfl <;> decide
  have hn : t ≠ 0 := by rcases ht with rfl | rfl <;> decide
  rw [long c V q w hs, and_iff_right hn]
  simp only [Message, ha, true_and, if_pos ht]
  constructor
  · rintro ⟨_, ⟨h, rfl⟩, hv⟩
    exact ⟨h, hv⟩
  · rintro ⟨h, hv⟩
    exact ⟨_, ⟨h, rfl⟩, hv⟩

theorem always_true (hs : w.length = 64) (t : UInt8) (ht : t = 3 ∨ t = 131) :
    ¬ Accept c (fun _ _ _ => True) q (w ++ [0]) ∧
    (Accept c (fun _ _ _ => True) q (w ++ [t]) ↔ c.index.val < c.outputs.length) := by
  exact ⟨zero_suffix c _ q w hs, by simp [single c _ q w hs t ht]⟩

theorem long_domain (hs : w.length = 64) (t : UInt8) :
    Accept c (fun _ _ _ => True) q (w ++ [t]) ↔
      (t = 1 ∨ t = 2 ∨ t = 3 ∨ t = 129 ∨ t = 130 ∨ t = 131) ∧
      ((t = 3 ∨ t = 131) → c.index.val < c.outputs.length) := by
  rw [long c _ q w hs]
  constructor
  · rintro ⟨hn, b, ⟨ha, hm⟩, _⟩
    refine ⟨Or.resolve_left ha hn, fun ht => ?_⟩
    rw [if_pos ht] at hm
    exact hm.choose
  · rintro ⟨ht, h⟩
    have hn : t ≠ 0 := by rcases ht with rfl | rfl | rfl | rfl | rfl | rfl <;> decide
    refine ⟨hn, ?_⟩
    by_cases hs' : t = 3 ∨ t = 131
    · exact ⟨_, ⟨Or.inr ht, by rw [if_pos hs']; exact ⟨h hs', rfl⟩⟩, trivial⟩
    · exact ⟨fields c t, ⟨Or.inr ht, by rw [if_neg hs']⟩, trivial⟩

end EnincaCrypto.KeyPath
