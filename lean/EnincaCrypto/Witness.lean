import EnincaCrypto.Composition

/- EC-CB07-Witness, ec-source-witness-v1 §§A–D.
   ec-source-bip341-v1 L58–66,114,122–123,139–144. The program q is supplied. -/
namespace EnincaCrypto.KeyPath.Witness

/-- Inspect only the last item of a nonempty suffix. Never recurse on the result. -/
def strip (W : List B) : List B × Option B :=
  match W with
  | w :: x :: xs =>
    match (x :: xs).getLast? with
    | some (b :: r) => if b = 80 then (w :: (x :: xs).dropLast, some r) else (W, none)
    | _ => (W, none)
  | _ => (W, none)

/-- Failure includes script path selection. -/
def selectKey (W : List B) : Option (B × Option B) :=
  match strip W with
  | ([w], a) => some (w, a)
  | _ => none

theorem many (w x y : B) (xs : List B) : selectKey (w :: x :: y :: xs) = none := by
  simp only [selectKey, strip]
  cases (x :: y :: xs).getLast? with
  | none => rfl
  | some z =>
    cases z with
    | nil => rfl
    | cons b r =>
      by_cases h : b = 80 <;> simp only [h, ↓reduceIte]
      rfl

theorem select_exact (W : List B) (w : B) (a : Option B) :
    selectKey W = some (w, a) ↔
      (W = [w] ∧ a = none) ∨ ∃ r, W = [w, 80 :: r] ∧ a = some r := by
  rcases W with _ | ⟨v, _ | ⟨x, _ | ⟨y, xs⟩⟩⟩
  · simp [selectKey, strip]
  · simp [selectKey, strip, eq_comm]
  · cases x with
    | nil => simp [selectKey, strip]
    | cons b r =>
      by_cases h : b = 80
      · subst b
        simp [selectKey, strip, List.dropLast, and_assoc, eq_comm]
      · simp [selectKey, strip, h]
  · simp [many]

def updated (c : Context) (a : Option B) : Context := { c with annexTail := a }

variable (c : Context) (V : B → B → B → Prop) (q : B)

def AcceptStack (W : List B) : Prop :=
  ∃ w a, selectKey W = some (w, a) ∧ Accept (updated c a) V q w

theorem stack_exact (W : List B) :
    AcceptStack c V q W ↔ ∃ w a,
      ((W = [w] ∧ a = none) ∨ ∃ r, W = [w, 80 :: r] ∧ a = some r) ∧
      ∃ t s b, Form w t s ∧ Message (updated c a) t b ∧ V q (prescribed c b) s := by
  simp only [AcceptStack, select_exact, accept_exact, prescribed, explicitInput, updated]

theorem boundaries (w : B) :
    selectKey [] = none ∧ selectKey [[80]] = some ([80], none) ∧
    selectKey [w, []] = none ∧ selectKey [w, [80]] = some (w, some []) ∧
    strip [w, [80], [80]] = ([w, [80]], some []) ∧
    selectKey [w, [80], [80]] = none := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

theorem empty_signature :
    selectKey [[]] = some ([], none) ∧ ¬ AcceptStack c V q [[]] := by
  refine ⟨rfl, ?_⟩
  rintro ⟨w, a, h, ha⟩
  change some (([] : B), (none : Option B)) = some (w, a) at h
  cases h
  exact bad_length _ V q [] (by decide) (by decide) ha

/-- The two field tables share both sides of spend_type, before any SINGLE suffix. -/
theorem annex_bytes (t : UInt8) (r : B) :
    ∃ p i : B,
      fields (updated c (some r)) t =
        p ++ [1] ++ i ++ c.hash (c.compactSize (80 :: r).length ++ (80 :: r)) ∧
      fields (updated c none) t = p ++ [0] ++ i := by
  let j := c.inputs.get c.index
  let p := ([ [t], c.version, c.lockTime ] ++
    (if t = 129 ∨ t = 130 ∨ t = 131 then [] else
      [c.hash (c.inputs.map Input.outpoint).join, c.hash (c.inputs.map Input.amount).join,
       c.hash (c.inputs.map Input.script).join, c.hash (c.inputs.map Input.sequence).join]) ++
    (if t = 0 ∨ t = 1 ∨ t = 129 then [c.hash c.outputs.join] else [])).join
  let i := (if t = 129 ∨ t = 130 ∨ t = 131 then
    [j.outpoint, j.amount, j.script, j.sequence] else [c.indexLE]).join
  refine ⟨p, i, ?_⟩
  simp [fields, updated, p, i, j, List.join, List.append_assoc]

theorem stale (w r : B) :
    selectKey [w] = some (w, none) ∧
    let old := updated c (some r)
    ∃ b b', buildSigMsg (updated old none) 2 = some b ∧ buildSigMsg old 2 = some b' ∧
      b'.length = b.length + 32 ∧ b ≠ b' := by
  refine ⟨rfl, ?_⟩
  intro old
  have ok (d : Context) : buildSigMsg d 2 = some (fields d 2) := by
    apply (build_exact ..).mpr
    exact ⟨by decide, by simp⟩
  refine ⟨_, _, ok (updated c none), ok (updated c (some r)), ?_⟩
  obtain ⟨p, i, present, absent⟩ := annex_bytes c 2 r
  rw [present, absent]
  constructor
  · simp only [List.length_append, c.width, List.length_cons, List.length_nil]
  · intro h
    have e := congrArg List.length h
    simp only [List.length_append, c.width, List.length_cons, List.length_nil] at e
    omega

end EnincaCrypto.KeyPath.Witness
