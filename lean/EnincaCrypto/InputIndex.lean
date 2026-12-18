import EnincaCrypto.Composition

/- EC-CB07-InputIndex, ec-source-inputindex-v1 §§A–D.
   ec-source-bip341-v1 L94–126. Offsets start at the type byte of SigMsg. -/
namespace EnincaCrypto.KeyPath.InputIndex

def encode (n : ℕ) : B :=
  [n.toUInt8, (n / 256).toUInt8, (n / 256 / 256).toUInt8,
    (n / 256 / 256 / 256).toUInt8]

def readLE : B → Option ℕ
  | [a, b, d, e] => some (a.toNat + 256 * (b.toNat + 256 * (d.toNat + 256 * e.toNat)))
  | _ => none

theorem byte (n : ℕ) : n.toUInt8.toNat = n % 256 := rfl

theorem width (n : ℕ) : (encode n).length = 4 := rfl

theorem restore (n : ℕ) (hn : n < 2^32) : readLE (encode n) = some n := by
  simp only [encode, readLE, byte, Option.some.injEq]
  have h : n / 256 / 256 / 256 < 256 := by omega
  rw [Nat.mod_eq_of_lt h, Nat.mod_add_div, Nat.mod_add_div, Nat.mod_add_div]

theorem boundaries :
    encode 0 = [0,0,0,0] ∧ encode 255 = [255,0,0,0] ∧
    encode 256 = [0,1,0,0] ∧ encode (2^32 - 1) = [255,255,255,255] := by
  decide

def canonical (c : Context) : Context := { c with indexLE := encode c.index.val }

def offset (t : UInt8) : ℕ := if t = 0 ∨ t = 1 then 170 else 138

def Plain (t : UInt8) : Prop := t = 0 ∨ t = 1 ∨ t = 2 ∨ t = 3

theorem field_slice (c : Context) (t : UInt8) (ht : Plain t)
    (hv : c.version.length = 4) (hl : c.lockTime.length = 4)
    (hi : c.indexLE.length = 4) (tail : B) :
    ((fields c t ++ tail).drop (offset t)).take 4 = c.indexLE := by
  have ha : ¬ (t = 129 ∨ t = 130 ∨ t = 131) := by
    rcases ht with rfl | rfl | rfl | rfl <;> decide
  have hx : t ≠ 129 := fun h => ha (.inl h)
  let pre := [t] ++ c.version ++ c.lockTime ++
    c.hash (c.inputs.map Input.outpoint).join ++ c.hash (c.inputs.map Input.amount).join ++
    c.hash (c.inputs.map Input.script).join ++ c.hash (c.inputs.map Input.sequence).join ++
    (if t = 0 ∨ t = 1 then c.hash c.outputs.join else []) ++
    [if c.annexTail.isSome then 1 else 0]
  have hp : pre.length = offset t := by
    dsimp only [pre, offset]
    split_ifs <;> simp [hv, hl, c.width]
  have decomp : ∃ rest : B, fields c t = pre ++ (c.indexLE ++ rest) := by
    dsimp only [pre, fields]
    cases c.annexTail <;> by_cases ho : t = 0 ∨ t = 1 <;>
      simp only [if_neg ha] <;> simp [hx, ho, List.join, List.append_assoc]
  obtain ⟨rest, hr⟩ := decomp
  rw [hr, List.append_assoc, List.drop_left' hp, List.append_assoc, List.take_left' hi]

theorem constructed (c : Context) (t : UInt8) (ht : Plain t)
    (hv : c.version.length = 4) (hl : c.lockTime.length = 4)
    (hi : c.indexLE.length = 4) (hs : t = 3 → c.index.val < c.outputs.length) :
    ∃ b, buildSigMsg c t = some b ∧ (b.drop (offset t)).take 4 = c.indexLE := by
  have ok : allowed t := by
    rcases ht with rfl | rfl | rfl | rfl <;> decide
  have ex : ∃ b, buildSigMsg c t = some b := by
    by_cases h : t = 3 ∨ t = 131
    · have h3 : t = 3 := by
        rcases ht with rfl | rfl | rfl | rfl <;> simp at h ⊢
      refine ⟨fields c t ++ c.hash (c.outputs.get ⟨c.index.val, hs h3⟩),
        (build_exact c t _).mpr ⟨ok, ?_⟩⟩
      rw [if_pos h]
      exact ⟨hs h3, rfl⟩
    · exact ⟨fields c t, (build_exact c t _).mpr ⟨ok, by rw [if_neg h]⟩⟩
  obtain ⟨b, hb⟩ := ex
  refine ⟨b, hb, ?_⟩
  have hm := ((build_exact c t b).mp hb).2
  split at hm
  · obtain ⟨_, rfl⟩ := hm
    exact field_slice c t ht hv hl hi _
  · subst b
    simpa using field_slice c t ht hv hl hi []

theorem canonical_message (c : Context) (t : UInt8) (ht : Plain t)
    (hv : c.version.length = 4) (hl : c.lockTime.length = 4)
    (hn : c.index.val < 2^32) (hs : t = 3 → c.index.val < c.outputs.length) :
    ∃ b, buildSigMsg (canonical c) t = some b ∧
      (b.drop (offset t)).take 4 = encode c.index.val ∧
      readLE ((b.drop (offset t)).take 4) = some c.index.val := by
  obtain ⟨b, hb, he⟩ := constructed (canonical c) t ht hv hl (width _) hs
  exact ⟨b, hb, he, by rw [he]; exact restore _ hn⟩

/-- A single abstract input, with no corresponding output required for NONE. -/
def sample (v : B) : Context where
  version := [1,0,0,0]
  lockTime := [0,0,0,0]
  inputs := [⟨[], [], [], []⟩]
  index := ⟨0, by decide⟩
  indexLE := v
  outputs := []
  annexTail := none
  compactSize := fun _ => []
  hash := fun _ => List.replicate 32 0
  width := by intro _; simp

theorem independent :
    let c := sample [0,0,0,0]
    let d := sample [1,0,0,0]
    c.index.val = 0 ∧ d.index.val = 0 ∧ c.indexLE ≠ d.indexLE ∧
    ∃ b b', buildSigMsg c 2 = some b ∧ buildSigMsg d 2 = some b' ∧
      (b.drop 138).take 4 = [0,0,0,0] ∧ (b'.drop 138).take 4 = [1,0,0,0] ∧
      readLE ((b'.drop 138).take 4) = some 1 ∧ b ≠ b' := by
  intro c d
  have ht : Plain 2 := .inr (.inr (.inl rfl))
  obtain ⟨b, hb, h⟩ := constructed c 2 ht rfl rfl rfl (by decide)
  obtain ⟨b', hb', h'⟩ := constructed d 2 ht rfl rfl rfl (by decide)
  have ne : c.indexLE ≠ d.indexLE := by decide
  refine ⟨rfl, rfl, ne, b, b', hb, hb', h, h', ?_, ?_⟩
  · change readLE ((b'.drop (offset 2)).take 4) = some 1
    rw [h']
    rfl
  · intro eq
    rw [eq, h'] at h
    exact ne h.symm

end EnincaCrypto.KeyPath.InputIndex
