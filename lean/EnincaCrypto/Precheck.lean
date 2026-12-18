import Mathlib.GroupTheory.OrderOfElement
import Mathlib.Data.List.Basic

/- EC-CB03-Precheck, ec-source-precheck-v1 §§A–D.
   BIP 340, ec-source-bip340-v1 L98–120,140–157,177–190.
   Abstract honest computation. No assumption about verification success. -/
namespace EnincaCrypto

abbrev SigBytes := List UInt8

structure SigModel (A : Type) [AddCommGroup A] where
  G : A
  n : ℕ
  p : ℕ
  positive : 0 < n
  order : addOrderOf G = n
  x : A → ℕ
  evenY : A → Bool
  lift : ℕ → Option A
  bound : ∀ Q, Q ≠ 0 → x Q < p
  opposite : ∀ Q, Q ≠ 0 → x (-Q) = x Q ∧ evenY (-Q) = !evenY Q
  restore : ∀ Q, Q ≠ 0 → evenY Q = true → lift (x Q) = some Q
  enc : ℕ → SigBytes
  dec : SigBytes → ℕ
  codec : ∀ t, t < p ∨ t < n → (enc t).length = 32 ∧ dec (enc t) = t
  rand : SigBytes → SigBytes → SigBytes → SigBytes → SigBytes
  challenge : SigBytes → SigBytes

variable {A : Type} [AddCommGroup A] (C : SigModel A)

def sigNorm (t : ℕ) : ℕ := if C.evenY (t • C.G) then t else C.n - t

def sigE (r : ℕ) (Q : A) (m : SigBytes) : ℕ :=
  C.dec (C.challenge (C.enc r ++ C.enc (C.x Q) ++ m)) % C.n

def sigNonce (u : ℕ) (m a : SigBytes) : ℕ :=
  C.dec (C.rand (C.enc (sigNorm C u)) a (C.enc (C.x (u • C.G))) m) % C.n

def sig157 (u v : ℕ) (m : SigBytes) : SigBytes :=
  let r := C.x (v • C.G)
  let e := sigE C r (u • C.G) m
  C.enc r ++ C.enc ((sigNorm C v + e * sigNorm C u) % C.n)

def sigChecks (r s : ℕ) (Q : A) (m : SigBytes) : Prop :=
  let W := s • C.G - sigE C r Q m • Q
  r < C.p ∧ s < C.n ∧ W ≠ 0 ∧ C.evenY W = true ∧ C.x W = r

def sigVerify (pk m sig : SigBytes) : Prop :=
  pk.length = 32 ∧ sig.length = 64 ∧
  ∃ Q, C.lift (C.dec pk) = some Q ∧
    sigChecks C (C.dec (sig.take 32)) (C.dec (sig.drop 32)) Q m

theorem sig_opposite (t : ℕ) (ht : t ≤ C.n) :
    (C.n - t) • C.G = -(t • C.G) := by
  apply eq_neg_of_add_eq_zero_left
  rw [← add_smul, Nat.sub_add_cancel ht, ← C.order, addOrderOf_nsmul_eq_zero]

theorem sig_normalized (t : ℕ) (h : t ≠ 0) (lt : t < C.n) :
    let U := sigNorm C t • C.G
    U ≠ 0 ∧ C.evenY U = true ∧ C.x U = C.x (t • C.G) ∧ C.x (t • C.G) < C.p := by
  have fin : t • C.G ≠ 0 :=
    nsmul_ne_zero_of_lt_addOrderOf' h (C.order.symm ▸ lt)
  have b := C.bound _ fin
  simp only [sigNorm]
  split
  · exact ⟨fin, by assumption, rfl, b⟩
  · rename_i ho
    obtain ⟨hx, hy⟩ := C.opposite _ fin
    rw [sig_opposite C t lt.le]
    exact ⟨neg_ne_zero.mpr fin, by simp [hy, ho], hx, b⟩

theorem sig_split (r s : ℕ) (hr : r < C.p) (hs : s < C.n) :
    let z := C.enc r ++ C.enc s
    z.length = 64 ∧ C.dec (z.take 32) = r ∧ C.dec (z.drop 32) = s := by
  obtain ⟨wr, ir⟩ := C.codec r (.inl hr)
  obtain ⟨ws, ins⟩ := C.codec s (.inr hs)
  exact ⟨by simp [wr, ws], by rw [List.take_left' wr, ir], by rw [List.drop_left' wr, ins]⟩

theorem sig_reconstruct (k e d : ℕ) :
    ((k + e * d) % C.n) • C.G - e • (d • C.G) = k • C.G := by
  rw [← C.order, mod_addOrderOf_nsmul, add_smul, mul_smul, add_sub_cancel_right]

theorem sig_lift_challenge (u r : ℕ) (m : SigBytes) (hu : u ≠ 0) (lu : u < C.n) :
    let pk := C.enc (C.x (u • C.G))
    let Q := sigNorm C u • C.G
    pk.length = 32 ∧ C.lift (C.dec pk) = some Q ∧
      C.enc r ++ C.enc (C.x Q) ++ m = C.enc r ++ pk ++ m ∧
      sigE C r Q m = sigE C r (u • C.G) m := by
  obtain ⟨fin, ev, xeq, b⟩ := sig_normalized C u hu lu
  obtain ⟨w, inv⟩ := C.codec _ (.inl b)
  refine ⟨w, ?_, ?_, ?_⟩
  · rw [inv, ← xeq, C.restore _ fin ev]
  · rw [xeq]
  · unfold sigE
    rw [xeq]

theorem sig_guards (u v : ℕ) (m : SigBytes)
    (hu : u ≠ 0) (lu : u < C.n) (hv : v ≠ 0) (lv : v < C.n) :
    sigVerify C (C.enc (C.x (u • C.G))) m (sig157 C u v m) := by
  let r := C.x (v • C.G)
  let e := sigE C r (u • C.G) m
  let s := (sigNorm C v + e * sigNorm C u) % C.n
  obtain ⟨w, lift, _, he⟩ := sig_lift_challenge C u r m hu lu
  obtain ⟨finiteR, evenR, xR, hr⟩ := sig_normalized C v hv lv
  have hs : s < C.n := Nat.mod_lt _ C.positive
  obtain ⟨width, first, last⟩ := sig_split C r s hr hs
  refine ⟨w, width, _, lift, ?_⟩
  change sigChecks C (C.dec ((C.enc r ++ C.enc s).take 32))
    (C.dec ((C.enc r ++ C.enc s).drop 32)) (sigNorm C u • C.G) m
  rw [first, last]
  have point : s • C.G - sigE C r (sigNorm C u • C.G) m • (sigNorm C u • C.G) =
      sigNorm C v • C.G := by
    rw [he]
    exact sig_reconstruct C _ e _
  simp only [sigChecks, point]
  exact ⟨hr, hs, finiteR, evenR, xR⟩

theorem sig_before_selfcheck (sk m a : SigBytes)
    (_sk32 : sk.length = 32) (_a32 : a.length = 32)
    (valid : C.dec sk ≠ 0) (small : C.dec sk < C.n)
    (nonce : sigNonce C (C.dec sk) m a ≠ 0) :
    sigVerify C (C.enc (C.x (C.dec sk • C.G))) m
      (sig157 C (C.dec sk) (sigNonce C (C.dec sk) m a) m) :=
  sig_guards C _ _ m valid small nonce (Nat.mod_lt _ C.positive)

/-- Removing L155 alone leaves the original odd point, whatever the challenge. -/
theorem sig_raw_nonce (v e d : ℕ) (odd : C.evenY (v • C.G) = false) :
    C.evenY (((v + e * d) % C.n) • C.G - e • (d • C.G)) = false := by
  rw [sig_reconstruct, odd]

/-- Removing L149 alone, for the same reduced nonce and challenge. -/
theorem sig_raw_key (k e u : ℕ) (lu : u < C.n) (odd : C.evenY (u • C.G) = false) :
    ((k + e * u) % C.n) • C.G - e • (sigNorm C u • C.G) =
      k • C.G + e • (u • C.G) + e • (u • C.G) := by
  simp only [sigNorm, odd, Bool.false_eq_true, if_false]
  rw [sig_opposite C u lu.le, ← C.order, mod_addOrderOf_nsmul, add_smul, mul_smul,
    smul_neg, sub_neg_eq_add]

/-- P = -G, R = G, e = 1. The raw-key variant gives s = 0 and fails parity. -/
theorem sig_raw_key_witness (large : 1 < C.n) (evenG : C.evenY C.G = true) :
    let u := C.n - 1
    let s := (1 + 1 * u) % C.n
    u ≠ 0 ∧ u < C.n ∧ C.evenY (u • C.G) = false ∧ s = 0 ∧
      C.evenY (s • C.G - (1 : ℕ) • (sigNorm C u • C.G)) = false := by
  have fin : (1 : ℕ) • C.G ≠ 0 :=
    nsmul_ne_zero_of_lt_addOrderOf' one_ne_zero (C.order.symm ▸ large)
  rw [one_smul] at fin
  have neg := sig_opposite C 1 large.le
  rw [one_smul] at neg
  have odd : C.evenY ((C.n - 1) • C.G) = false := by
    rw [neg, (C.opposite _ fin).2, evenG]
    rfl
  have lt : C.n - 1 < C.n := by omega
  refine ⟨by omega, lt, odd, ?_, ?_⟩
  · rw [one_mul, Nat.add_sub_of_le large.le, Nat.mod_self]
  · rw [sig_raw_key C 1 1 _ lt odd, neg]
    simpa using (show C.evenY (-C.G) = false from neg ▸ odd)

theorem sig_zero_challenge (k u : ℕ) :
    ((k + 0 * u) % C.n) • C.G - (0 : ℕ) • (sigNorm C u • C.G) = k • C.G := by
  simpa only [zero_smul] using sig_reconstruct C k 0 u

theorem sig_zero_response (large : 1 < C.n) (evenG : C.evenY C.G = true)
    (m : SigBytes) (challenge : sigE C (C.x C.G) C.G m = C.n - 1) :
    sigVerify C (C.enc (C.x C.G)) m (C.enc (C.x C.G) ++ C.enc 0) := by
  have ok := sig_guards C 1 1 m one_ne_zero large one_ne_zero large
  simpa only [sig157, sigNorm, one_smul, evenG, if_true, challenge, mul_one,
    Nat.add_sub_of_le large.le, Nat.mod_self] using ok

theorem sig_bad_width (pk m z : SigBytes) (bad : pk.length ≠ 32 ∨ z.length ≠ 64) :
    ¬ sigVerify C pk m z := by
  rintro ⟨hp, hz, _⟩
  exact bad.elim (fun h => h hp) (fun h => h hz)

end EnincaCrypto
