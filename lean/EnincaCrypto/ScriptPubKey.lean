import EnincaCrypto.CompactSize
import EnincaCrypto.SigMsgLength

/- EC-CB07-ScriptPubKey, ec-source-scriptpubkey-v1 §§A–C.
   ec-source-bip341-v1 L58,61,93–95,115–119,143,231. Whole field only. -/
namespace EnincaCrypto.KeyPath.ScriptPubKey

def raw (q : B) : B := 0x51 :: 0x20 :: q

def serialize (r : B) : B := CompactSize.encode r.length ++ r

def field (q : B) : B := serialize (raw q)

theorem layout (q : B) (h : q.length = 32) :
    (raw q).length = 34 ∧ field q = 0x22 :: raw q ∧ (field q).length = 35 := by
  have hr : (raw q).length = 34 := by simp [raw, h]
  have hf : field q = 0x22 :: raw q := by
    unfold field serialize
    rw [hr]
    rfl
  exact ⟨hr, hf, by rw [hf, List.length_cons, hr]⟩

/-- Check the entire remainder after reading CompactSize, including both opcodes. -/
def parse (x : B) : Option B :=
  let q := x.drop 3
  if q.length = 32 ∧ CompactSize.read x = some (34, raw q) then some q else none

theorem restore (q : B) (h : q.length = 32) : parse (field q) = some q := by
  obtain ⟨hr, hf, _⟩ := layout q h
  have hd : (field q).drop 3 = q := by rw [hf]; rfl
  have he : CompactSize.read (field q) = some (34, raw q) := by
    unfold field serialize
    rw [hr]
    exact CompactSize.restore 34 (by decide) _
  simp [parse, hd, h, he]

theorem parse_exact (x q : B) :
    parse x = some q ↔ q.length = 32 ∧ x = field q := by
  refine ⟨?_, fun ⟨h, e⟩ => e.symm ▸ restore q h⟩
  unfold parse
  dsimp only
  split
  · rename_i h
    intro e
    cases e
    refine ⟨h.1, ?_⟩
    unfold field serialize
    rw [(layout _ h.1).1]
    exact ((CompactSize.read_exact ..).mp h.2).2
  · simp

theorem unique (q r : B) (hq : q.length = 32) (hr : r.length = 32)
    (e : field q = field r) : q = r := by
  rw [(layout q hq).2.1, (layout r hr).2.1] at e
  exact List.append_right_injective ([0x51, 0x20] : B) (List.cons_injective e)

def current (c : Context) := c.inputs.get c.index

/-- External lookup of the spent raw script by the current outpoint.
    The verifier key is the witness program of that same script. -/
structure Origin (c : Context) (lookup : B → Option B) (r q : B) : Prop where
  spent : lookup (current c).outpoint = some r
  native : ∃ p : B, p.length = 32 ∧ r = raw p
  key : q = r.drop 2
  encoded : (current c).script = serialize r

theorem binding {c : Context} {lookup : B → Option B} {r q : B}
    (o : Origin c lookup r q) :
    lookup (current c).outpoint = some (raw q) ∧ (current c).script = field q ∧
    parse (current c).script = some q ∧ (current c).script.length = 35 := by
  obtain ⟨hs, ⟨p, hp, rfl⟩, rfl, he⟩ := o
  rw [he]
  exact ⟨hs, rfl, restore _ hp, (layout _ hp).2.2⟩

def Other (c : Context) : Prop :=
  c.version.length = 4 ∧ c.lockTime.length = 4 ∧
  (current c).outpoint.length = 36 ∧ (current c).amount.length = 8 ∧
  (current c).sequence.length = 4

def ACP (t : UInt8) : Prop := t = 129 ∨ t = 130 ∨ t = 131

variable {c : Context} {lookup : B → Option B} {r q : B} {t : UInt8}

theorem widths (o : Origin c lookup r q) (w : Other c) (a : ACP t) :
    SigMsgLength.Widths c t := by
  have ha : allowed t := Or.inr (Or.inr (Or.inr (Or.inr a)))
  obtain ⟨hv, hl, ho, hm, hs⟩ := w
  refine ⟨hv, hl, ?_⟩
  rw [if_pos ((modes t ha).1.mpr a)]
  exact ⟨ho, hm, (binding o).2.2.2, hs⟩

def table (c : Context) (t : UInt8) (q : B) : B :=
  let i := current c
  let (spend, extra) : B × B := match c.annexTail with
    | none => ([0], [])
    | some u => ([1], c.hash (c.compactSize (80 :: u).length ++ (80 :: u)))
  ([[t], c.version, c.lockTime] ++
    (if t = 129 then [c.hash c.outputs.join] else []) ++
    [spend, i.outpoint, i.amount, field q, i.sequence, extra]).join

def Result (c : Context) (t : UInt8) (q b : B) : Prop :=
  if t = 131 then ∃ h : c.index.val < c.outputs.length,
    b = table c t q ++ c.hash (c.outputs.get ⟨c.index.val, h⟩)
  else b = table c t q

theorem build (o : Origin c lookup r q) (a : ACP t) (b : B) :
    buildSigMsg c t = some b ↔ Result c t q b := by
  have he : (c.inputs.get c.index).script = field q := (binding o).2.1
  rw [build_exact]
  rcases a with rfl | rfl | rfl <;>
    simp (config := { decide := true }) [Message, allowed, Result, fields, table, current, he] <;> rfl

theorem verify (o : Origin c lookup r q) (w : Other c) (a : ACP t)
    (V : B → B → B → Prop) (s : B) (hs : s.length = 64) :
    Accept c V q (s ++ [t]) ↔
      ∃ b, Result c t q b ∧ b.length = SigMsgLength.size t c.annexTail.isSome ∧
        parse (current c).script = some q ∧ V q (prescribed c b) s := by
  have hn : t ≠ 0 := by rcases a with rfl | rfl | rfl <;> decide
  rw [long c V q s hs, and_iff_right hn]
  constructor
  · rintro ⟨b, hm, hv⟩
    have hb := (build_exact ..).mpr hm
    exact ⟨b, (build o a b).mp hb, SigMsgLength.length_exact c t b (widths o w a) hb,
      (binding o).2.2.1, hv⟩
  · rintro ⟨b, hr, _, _, hv⟩
    exact ⟨b, (build_exact ..).mp ((build o a b).mpr hr), hv⟩

def zeros : B := List.replicate 32 0

theorem different :
    let alt : B := 1 :: List.replicate 31 0
    zeros ≠ alt ∧ (field zeros).length = (field alt).length ∧ field zeros ≠ field alt ∧
    parse (field zeros) = some zeros ∧ parse (field alt) = some alt := by
  exact ⟨by decide, rfl, by decide, restore _ rfl, restore _ rfl⟩

theorem wrong_prefix : parse (0x21 :: raw zeros) = none := by decide

theorem truncated : parse ((field zeros).take 34) = none := by decide

end EnincaCrypto.KeyPath.ScriptPubKey
