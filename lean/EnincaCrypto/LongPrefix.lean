import EnincaCrypto.Prefix

/- EC-CB05-LongPrefix, ec-source-longprefix-v1 §A.
   Source positions start at genesis. No assumptions on block equality. -/
namespace EnincaCrypto

variable {B : Type} {g : B} {xs p : List B} {k : ℕ}

theorem long_split_iff (h : k < (g :: xs).length) :
    (∃ s, (g :: xs) = p ++ s ∧ s.length = k) ↔ p = prune k (g :: xs) := by
  constructor
  · rintro ⟨s, e, hs⟩
    have len := congrArg List.length e
    rw [List.length_append, hs] at len
    unfold prune
    rw [len, Nat.add_sub_cancel, e, List.take_left]
  · intro hp
    refine ⟨(g :: xs).drop ((g :: xs).length - k), ?_, ?_⟩
    · rw [hp]
      exact (List.take_append_drop _ _).symm
    · rw [List.length_drop]
      omega

theorem long_length (h : k < (g :: xs).length) :
    (prune k (g :: xs)).length = (g :: xs).length - k ∧
    0 < (prune k (g :: xs)).length := by
  have len : (prune k (g :: xs)).length = (g :: xs).length - k :=
    List.length_take_of_le (Nat.sub_le _ _)
  exact ⟨len, len.symm ▸ Nat.sub_pos_of_lt h⟩

theorem long_position (h : k < (g :: xs).length) (i : ℕ) :
    (prune k (g :: xs)).get? i =
      if hi : i < (g :: xs).length - k then
        some ((g :: xs).get ⟨i, by omega⟩) else none := by
  unfold prune
  rw [List.get?_take_eq_if]
  split
  · exact List.get?_eq_get (by omega)
  · rfl

theorem long_last (h : k < (g :: xs).length) :
    let j := (g :: xs).length - k - 1
    j + 1 = (prune k (g :: xs)).length ∧ j + k + 1 = (g :: xs).length ∧
      ∃ b, (prune k (g :: xs)).get? j = some b ∧ (g :: xs).get? j = some b ∧
        (prune k (g :: xs)).get? (j + 1) = none := by
  dsimp only
  rw [(long_length h).1, long_position h, dif_pos (by omega), long_position h,
    dif_neg (by omega)]
  exact ⟨by omega, by omega, _, rfl, List.get?_eq_get (by omega), rfl⟩

theorem long_target_iff (h : k < (g :: xs).length) {s : List B}
    (e : (g :: xs) = p ++ s) (hs : s.length = k) (d : List B) :
    (p <+: d) ↔ (prune k (g :: xs) <+: d) := by
  rw [(long_split_iff h).mp ⟨s, e, hs⟩]

end EnincaCrypto
