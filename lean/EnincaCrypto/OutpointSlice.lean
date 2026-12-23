import EnincaCrypto.Lookup
import EnincaCrypto.OutpointKey

/- EC-CB07-OutpointSlice, ec-source-outpoint-slice-v1 §§A–C.
   ec-source-bip341-v1 L93–95,99–126,143. Zero-based within SigMsg alone. -/
namespace EnincaCrypto.KeyPath.OutpointSlice

open AmountOrigin ScriptPubKey

variable {c : Context} {d : AmountOrigin.Lookup} {t : UInt8} {b : B}

theorem consulted (w : Frame c) (a : ACP t) (ok : Lookup.message c d t = some b) :
    let k := slice b (if t = 129 then 42 else 10) 36
    k = (current c).outpoint ∧
      ∃ x, d k = some x ∧ buildSigMsg (fill c x) t = some b := by
  unfold Lookup.message at ok
  obtain ⟨x, hx, hb⟩ := Option.bind_eq_some'.mp ok
  have ht := (build (origin hx) a b).mp hb
  have hz : ∃ z, b = table (fill c x) t (x.script.drop 2) ++ z := by
    unfold Result at ht
    split at ht
    · obtain ⟨_, e⟩ := ht
      exact ⟨_, e⟩
    · exact ⟨[], by rw [List.append_nil, ht]⟩
  obtain ⟨z, he⟩ := hz
  obtain ⟨tail, hs⟩ := split_table (fill c x) t (x.script.drop 2) z
  let p : B := [t] ++ c.version ++ c.lockTime ++
    (if t = 129 then c.hash c.outputs.join else []) ++
    [if c.annexTail.isSome then 1 else 0]
  have hp : p.length = if t = 129 then 42 else 10 := by
    by_cases e : t = 129 <;> simp [p, e, w.1, w.2.1, c.width]
  have pre : before (fill c x) t = p ++ (current c).outpoint := by
    rw [before, filled]
    rfl
  have eq : slice b (if t = 129 then 42 else 10) 36 = (current c).outpoint := by
    rw [slice, he, hs, pre, List.append_assoc p, List.drop_left' hp,
      List.take_left' w.2.2.1]
  exact ⟨eq, x, eq.symm ▸ hx, hb⟩

theorem decoded (w : Frame c) (a : ACP t) (ok : Lookup.message c d t = some b)
    {h : B} {i : ℕ} (idKey : (current c).outpoint = OutpointKey.key h i)
    (hh : h.length = 32) (hi : i < 2^32) :
    let k := slice b (if t = 129 then 42 else 10) 36
    k.take 32 = h ∧ InputIndex.readLE (k.drop 32) = some i ∧
      ∀ (g : B) (j : ℕ), g.length = 32 → j < 2^32 →
        (k = OutpointKey.key g j ↔ h = g ∧ i = j) := by
  dsimp only
  rw [(consulted w a ok).1, idKey]
  refine ⟨List.take_left' hh, ?_, fun _ _ hg hj => OutpointKey.fields hh hg hi hj⟩
  rw [OutpointKey.key, List.drop_left' hh, InputIndex.restore i hi]

theorem shifted :
    let s := SigMsgLength.sample 4 none
    Frame s ∧ ACP 130 ∧ ∃ b, Lookup.message s fixed 130 = some b ∧
      slice b 10 36 = (current s).outpoint ∧ slice b 11 36 ≠ (current s).outpoint := by
  intro s
  have w : Frame s := ⟨rfl, rfl, rfl, rfl⟩
  have a : ACP 130 := Or.inr (Or.inl rfl)
  obtain ⟨b, hb⟩ := (Lookup.success_iff s fixed a).mpr
    ⟨⟨unitCoin, rfl⟩, fun _ => by decide⟩
  refine ⟨w, a, b, hb, (consulted w a hb).1, ?_⟩
  have hm := (extract (c := s) (db := fixed) (x := unitCoin) rfl w a hb).1
  intro bad
  have last : (slice b 11 36).drop 35 = (slice b 46 8).take 1 := by
    simp [slice, List.drop_take, List.drop_drop, List.take_take]
  change slice b 46 8 = _ at hm
  rw [bad, hm] at last
  exact (by decide : ([0] : B) ≠ [1]) last

end EnincaCrypto.KeyPath.OutpointSlice
