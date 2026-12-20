import EnincaCrypto.ScriptPubKey

/- EC-CB07-AmountOrigin, ec-source-amountorigin-v1 §§A–C.
   ec-source-bip341-v1 L93–95,99,102–126,143. Offsets inside SigMsg.
   The lookup is supplied externally. No monetary validity predicate. -/
namespace EnincaCrypto.KeyPath.AmountOrigin

open ScriptPubKey CompactSize

structure Coin where
  amount : ℕ
  bound : amount < 256^8
  script : B
  taproot : ∃ q : B, q.length = 32 ∧ script = raw q

abbrev Lookup := B → Option Coin

def scripts (db : Lookup) (p : B) := (db p).map Coin.script

def fill (c : Context) (x : Coin) : Context :=
  { c with
    inputs := c.inputs.set c.index.val
      { current c with amount := leBytes 8 x.amount, script := serialize x.script }
    index := ⟨c.index.val, by rw [List.length_set]; exact c.index.isLt⟩ }

def Frame (c : Context) : Prop :=
  c.version.length = 4 ∧ c.lockTime.length = 4 ∧
  (current c).outpoint.length = 36 ∧ (current c).sequence.length = 4

variable {c : Context} {db : Lookup} {x : Coin} {t : UInt8}

theorem filled (c : Context) (x : Coin) :
    current (fill c x) =
      { current c with amount := leBytes 8 x.amount, script := serialize x.script } := by
  simp [current, fill, List.get_set]

theorem origin (h : db (current c).outpoint = some x) :
    Origin (fill c x) (scripts db) x.script (x.script.drop 2) := by
  constructor
  · rw [filled]
    simp [scripts, h]
  · exact x.taproot
  · rfl
  · rw [filled]

theorem other (w : Frame c) (x : Coin) : Other (fill c x) := by
  unfold Other
  rw [filled]
  exact ⟨w.1, w.2.1, w.2.2.1, size 8 _, w.2.2.2⟩

theorem amount_exact (v : B) (x : Coin) :
    v = leBytes 8 x.amount ↔ v.length = 8 ∧ value v = x.amount := by
  refine ⟨fun e => e.symm ▸ And.intro (size 8 _) (recover 8 _ x.bound), ?_⟩
  rintro ⟨hv, he⟩
  have hr := (reconstruct v).2
  rw [hv, he] at hr
  exact hr.symm

def offset (t : UInt8) : ℕ := if t = 129 then 78 else 46

def before (c : Context) (t : UInt8) : B :=
  [t] ++ c.version ++ c.lockTime ++
    (if t = 129 then c.hash c.outputs.join else []) ++
    [if c.annexTail.isSome then 1 else 0] ++ (current c).outpoint

theorem split_table (c : Context) (t : UInt8) (q z : B) :
    ∃ tail : B, table c t q ++ z =
      before c t ++ ((current c).amount ++ (field q ++ tail)) := by
  refine ⟨(current c).sequence ++ (match c.annexTail with
    | none => []
    | some u => c.hash (c.compactSize (80 :: u).length ++ (80 :: u))) ++ z, ?_⟩
  cases e : c.annexTail <;> by_cases ht : t = 129 <;>
    simp [table, before, e, ht, List.join, List.append_assoc]

def slice (b : B) (start width : ℕ) := (b.drop start).take width

theorem slices {p m s z : B} {n : ℕ} (hp : p.length = n)
    (hm : m.length = 8) (hs : s.length = 35) :
    slice (p ++ (m ++ (s ++ z))) n 8 = m ∧
    slice (p ++ (m ++ (s ++ z))) (n + 8) 35 = s := by
  unfold slice
  rw [Nat.add_comm n 8, ← List.drop_drop, List.drop_left' hp, List.drop_left' hm,
    List.take_left' hm, List.take_left' hs]
  exact ⟨rfl, rfl⟩

theorem extract (h : db (current c).outpoint = some x) (w : Frame c)
    (a : ACP t) {b : B} (hb : buildSigMsg (fill c x) t = some b) :
    slice b (offset t) 8 = leBytes 8 x.amount ∧
    value (slice b (offset t) 8) = x.amount ∧
    slice b (offset t + 8) 35 = serialize x.script ∧
    parse (slice b (offset t + 8) 35) = some (x.script.drop 2) ∧
    b.length = SigMsgLength.size t c.annexTail.isSome := by
  have o := origin h
  have u := other w x
  have len := SigMsgLength.length_exact _ _ _ (widths o u a) hb
  obtain ⟨_, hf, hr, hs⟩ := binding o
  have ht := (build o a b).mp hb
  have hz : ∃ z, b = table (fill c x) t (x.script.drop 2) ++ z := by
    unfold Result at ht
    split at ht
    · obtain ⟨_, e⟩ := ht
      exact ⟨_, e⟩
    · exact ⟨[], by rw [List.append_nil, ht]⟩
  obtain ⟨z, he⟩ := hz
  obtain ⟨tail, ht'⟩ := split_table (fill c x) t (x.script.drop 2) z
  rw [← hf] at ht'
  have hp : (before (fill c x) t).length = offset t := by
    obtain ⟨hv, hl, ho, _, _⟩ := u
    by_cases e : t = 129 <;>
      simp [before, offset, e, hv, hl, ho, (fill c x).width]
  have parts := slices (z := tail) hp u.2.2.2.1 hs
  rw [← ht', ← he] at parts
  rw [parts.1, parts.2, hr, filled]
  exact ⟨rfl, recover 8 _ x.bound, rfl, rfl, len⟩

theorem success (h : db (current c).outpoint = some x) (a : ACP t) :
    (∃ b, buildSigMsg (fill c x) t = some b) ↔
      (t = 131 → c.index.val < c.outputs.length) := by
  simp only [build (origin h) a, Result]
  by_cases e : t = 131
  · simp only [e, if_true, true_implies]
    constructor
    · rintro ⟨_, hi, _⟩
      exact hi
    · intro hi
      exact ⟨_, hi, rfl⟩
  · simp [e]

theorem single_refused (h : db (current c).outpoint = some x)
    (hi : c.outputs.length ≤ c.index.val) :
    buildSigMsg (fill c x) 131 = none := by
  cases e : buildSigMsg (fill c x) 131 with
  | none => rfl
  | some b =>
    exact False.elim (Nat.not_lt.mpr hi
      ((success h (t := 131) (Or.inr (Or.inr rfl))).mp ⟨b, e⟩ rfl))

def unitCoin : Coin :=
  ⟨1, by decide, raw (List.replicate 32 0), List.replicate 32 0, rfl, rfl⟩

def fixed : Lookup := fun _ => some unitCoin

/-- Both contexts use the very same script projection of the fixed lookup. -/
theorem insufficient (c : Context) (w : Frame c) :
    let d := fill c unitCoin
    let e := fill c { unitCoin with amount := 2, bound := by decide }
    fixed (current d).outpoint = some unitCoin ∧
    (current d).outpoint = (current e).outpoint ∧
    Origin d (scripts fixed) unitCoin.script (unitCoin.script.drop 2) ∧ Other d ∧
    Origin e (scripts fixed) unitCoin.script (unitCoin.script.drop 2) ∧ Other e ∧
    (current d).script = (current e).script ∧
    (current d).amount = [1,0,0,0,0,0,0,0] ∧ (current e).amount = [2,0,0,0,0,0,0,0] ∧
    value (current d).amount = unitCoin.amount ∧
    value (current e).amount ≠ unitCoin.amount := by
  dsimp only
  refine ⟨rfl, ?_, origin (db := fixed) rfl, other w _, ?_, other w _, ?_, ?_, ?_, ?_, ?_⟩
  · rw [filled, filled]
  · constructor
    · rfl
    · exact unitCoin.taproot
    · rfl
    · rw [filled]
  · rw [filled, filled]
  · rw [filled]; rfl
  · rw [filled]; rfl
  · rw [filled]; exact recover 8 _ unitCoin.bound
  · rw [filled]
    change value (leBytes 8 2) ≠ 1
    decide

/-- Concrete nonempty domain for the two contexts in insufficient. -/
theorem frame_example (a : Option B) : Frame (SigMsgLength.sample 4 a) :=
  ⟨rfl, rfl, rfl, rfl⟩

/-- All six rows, with optional annex of arbitrary tail. -/
theorem rows (h : db (current c).outpoint = some x) (w : Frame c)
    (a : ACP t) {b : B} (hb : buildSigMsg (fill c x) t = some b) :
    (offset t, offset t + 8, b.length) =
      (if t = 129 then 78 else 46, if t = 129 then 86 else 54,
       (if t = 130 then 93 else 125) + (if c.annexTail.isSome then 32 else 0)) := by
  rw [(extract h w a hb).2.2.2.2]
  rcases a with rfl | rfl | rfl <;> cases c.annexTail <;> rfl

end EnincaCrypto.KeyPath.AmountOrigin
