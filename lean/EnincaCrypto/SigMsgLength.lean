import EnincaCrypto.Composition

/- EC-CB07-SigMsgLength. ec-source-bip341-v1 L93–128,142–143.
   Key path only. Count serialized bytes inside SigMsg, excluding the epoch.
   Neither the contents of the fields nor the hash implementation are checked. -/
namespace EnincaCrypto.KeyPath.SigMsgLength

def Widths (c : Context) (t : UInt8) : Prop :=
  c.version.length = 4 ∧ c.lockTime.length = 4 ∧
  if t &&& 128 = 128 then
    let i := c.inputs.get c.index
    i.outpoint.length = 36 ∧ i.amount.length = 8 ∧
      i.script.length = 35 ∧ i.sequence.length = 4
  else c.indexLE.length = 4

def size (t : UInt8) (annex : Bool) : ℕ :=
  174 - (if t &&& 128 = 128 then 49 else 0) -
    (if t &&& 3 = 2 then 32 else 0) + (if annex then 32 else 0)

theorem length_exact (c : Context) (t : UInt8) (b : B)
    (hw : Widths c t) (hb : buildSigMsg c t = some b) :
    b.length = size t c.annexTail.isSome := by
  obtain ⟨ht, hm⟩ := (build_exact c t b).mp hb
  obtain ⟨hv, hl, hi⟩ := hw
  rcases ht with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp (config := { decide := true }) at hm hi
  all_goals
    obtain ⟨_, rfl⟩ := hm
    try obtain ⟨ho, ha, hs, hq⟩ := hi
    cases he : c.annexTail <;>
      simp (config := { decide := true }) [fields, he, List.join, c.width, hv, hl, size, *]

theorem maximum (c : Context) (t : UInt8) (b : B)
    (hw : Widths c t) (hb : buildSigMsg c t = some b) :
    b.length ≤ 206 ∧ (b.length = 206 ↔
      c.annexTail.isSome = true ∧ t &&& 128 ≠ 128 ∧ t &&& 3 ≠ 2) := by
  rw [length_exact c t b hw hb]
  unfold size
  split_ifs <;> simp_all

def sample (v : ℕ) (a : Option B) : Context where
  version := List.replicate v 0
  lockTime := List.replicate 4 0
  inputs := [⟨List.replicate 36 0, List.replicate 8 0,
    List.replicate 35 0, List.replicate 4 0⟩]
  index := ⟨0, by decide⟩
  indexLE := List.replicate 4 0
  outputs := [[]]
  annexTail := a
  compactSize := fun _ => [1]
  hash := fun _ => List.replicate 32 0
  width := fun _ => rfl

/-- Each permitted type is realized for either annex state, including SINGLE. -/
theorem realized (t : UInt8) (ht : allowed t) (a : Option B) :
    let c := sample 4 a
    Widths c t ∧ ∃ b, buildSigMsg c t = some b ∧ b.length = size t a.isSome := by
  let c := sample 4 a
  have hw : Widths c t := by
    refine ⟨rfl, rfl, ?_⟩
    split
    · exact ⟨rfl, rfl, rfl, rfl⟩
    · rfl
  refine ⟨hw, ?_⟩
  suffices ∃ b, Message c t b by
    obtain ⟨b, hm⟩ := this
    have hb := (build_exact c t b).mpr hm
    exact ⟨b, hb, length_exact c t b hw hb⟩
  by_cases h : t = 3 ∨ t = 131
  · exact ⟨fields c t ++ c.hash [], ht, by rw [if_pos h]; exact ⟨Nat.zero_lt_succ 0, rfl⟩⟩
  · exact ⟨fields c t, ht, by rw [if_neg h]⟩

theorem oversized :
    let c := sample 5 (some [])
    c.version.length = 5 ∧ c.lockTime.length = 4 ∧ c.indexLE.length = 4 ∧
    ∃ b, buildSigMsg c 0 = some b ∧ b.length = 207 := by
  exact ⟨rfl, rfl, rfl, payload (sample 5 (some [])) 0, rfl, rfl⟩

theorem single :
    let c := sample 4 none
    Widths c 3 ∧ (fields c 3).length = 142 ∧
    ∃ b, buildSigMsg c 3 = some b ∧ b.length = 174 ∧ b ≠ fields c 3 := by
  let c := sample 4 none
  have hw : Widths c 3 := ⟨rfl, rfl, by rfl⟩
  have hf : (fields c 3).length = 142 := by
    rw [← payload_exact c 3 (by decide)]
    rfl
  let b := payload c 3 ++ c.hash []
  have hb : buildSigMsg c 3 = some b := rfl
  have hl : b.length = 174 := length_exact c 3 b hw hb
  refine ⟨hw, hf, b, hb, hl, ?_⟩
  intro h
  rw [h, hf] at hl
  contradiction

end EnincaCrypto.KeyPath.SigMsgLength
