import EnincaCrypto.GuardedDecode

/- EC-CB03-KeyReadWidth, ec-source-key-read-width-v1 §§A–C.
   BIP 340, ec-source-bip340-v1 L98,109–118,177–182. -/
namespace EnincaCrypto.KeyReadWidth
open EnincaCrypto.Order EnincaCrypto.GuardedDecode

/-- An observation detecting overflow suffices, even without the reader contract. -/
theorem necessary (d : SigBytes → ℕ)
    (keep : ∀ (A : Type) (L : ℕ → Option A), (∀ u, p ≤ u → u < 256^32 → L u = none) →
      ∀ x : SigBytes, x.length = 32 → L (d x) = L (decode x)) :
    ∀ x : SigBytes, x.length = 32 → d x < 256^32 := by
  intro x hx
  have bound := (canonical x).1
  rw [hx] at bound
  have h := keep Unit (fun u => if u < 256^32 then none else some ())
    (fun _ _ hu => if_pos hu) x hx
  by_contra bad
  simp only [if_neg bad, if_pos bound] at h

/-- Only the rejection interval inside the published width is required. -/
theorem criterion (d : SigBytes → ℕ) (hd : contract p d) :
    (∀ (A : Type) (L : ℕ → Option A), (∀ u, p ≤ u → u < 256^32 → L u = none) →
      ∀ x : SigBytes, x.length = 32 → L (d x) = L (decode x)) ↔
    ∀ x : SigBytes, x.length = 32 → d x < 256^32 := by
  refine ⟨necessary d, ?_⟩
  intro width A L reject x hx
  obtain ⟨ok, high⟩ := (pointwise p d x).mp (hd x hx)
  rcases lt_or_ge (decode x) p with low | bad
  · exact congrArg L (ok low)
  · have bound := (canonical x).1
    rw [hx] at bound
    exact (reject _ (high bad) (width x hx)).trans (reject _ bad bound).symm

/-- The first out-of-width value is a reader output only. -/
theorem boundary :
    let B : ℕ := 256^32
    let d := fun x => if decode x < p then decode x else B
    let L : ℕ → Option Unit := fun u => if u < B then none else some ()
    contract p d ∧ (∀ u, p ≤ u → u < B → L u = none) ∧
    (bytes 32 (p - 1)).length = 32 ∧ d (bytes 32 (p - 1)) = p - 1 ∧
    (bytes 32 p).length = 32 ∧ decode (bytes 32 p) = p ∧ d (bytes 32 p) = B ∧
    L (d (bytes 32 p)) ≠ L (decode (bytes 32 p)) ∧
    (bytes 32 (B - 1)).length = 32 ∧ decode (bytes 32 (B - 1)) = B - 1 ∧
    d (bytes 32 (B - 1)) = B ∧ L (B - 1) = none ∧ L B = some () := by
  intro B d L
  have pb : p < B := limits.1
  have low : p - 1 < p := Nat.sub_lt (by decide) Nat.one_pos
  have last : B - 1 < B := Nat.sub_lt (Nat.zero_lt_of_lt pb) Nat.one_pos
  have high : p ≤ B - 1 := Nat.le_sub_one_of_lt pb
  obtain ⟨wl, el, _⟩ := threshold 32 (p - 1) (low.trans pb)
  obtain ⟨wp, ep, _⟩ := threshold 32 p pb
  obtain ⟨wb, eb, _⟩ := threshold 32 (B - 1) last
  refine ⟨?_, fun _ _ hu => if_pos hu, wl, ?_, wp, ep, ?_, ?_, wb, eb, ?_,
    if_pos last, if_neg (lt_irrefl B)⟩
  · intro x _
    apply (pointwise p d x).mpr
    exact ⟨fun h => if_pos h, fun h => by rw [show d x = B from if_neg (not_lt.mpr h)]; exact pb.le⟩
  · simp only [d, el, if_pos low]
  · simp [d, ep]
  · simp [L, d, ep, pb]
  · simp only [d, eb, if_neg (not_lt.mpr high)]

end EnincaCrypto.KeyReadWidth
