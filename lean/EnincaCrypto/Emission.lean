import EnincaCrypto.Encoder

/- EC-CB03-Emission, ec-source-emission-v1 §§A–C.
   BIP 340, ec-source-bip340-v1 L109–111,154–157,179,183–184. -/
namespace EnincaCrypto.Emission
open EnincaCrypto.Order

variable {A : Type} [AddCommGroup A] (C : SigModel A)

/-- Only the outer serialization changes. The domain matches sig_guards. -/
theorem canonical_output (hp : C.p = p) (hn : C.n = n)
    (guard : GuardedDecode.contract p C.dec) (u v : ℕ) (m : SigBytes)
    (_hu : u ≠ 0) (_lu : u < C.n) (hv : v ≠ 0) (lv : v < C.n) :
    let r := C.x (v • C.G)
    let e := sigE C r (u • C.G) m
    let s := (sigNorm C v + e * sigNorm C u) % C.n
    let z := sig157 C u v m
    z = bytes 32 r ++ bytes 32 s ∧ z.length = 64 ∧
      z.take 32 = bytes 32 r ∧ z.drop 32 = bytes 32 s := by
  intro r e s z
  have hr : r < p := lt_of_lt_of_eq (sig_normalized C v hv lv).2.2.2 hp
  have hs : s < n := lt_of_lt_of_eq (Nat.mod_lt _ C.positive) hn
  have out : z = bytes 32 r ++ bytes 32 s :=
    congrArg₂ (fun a b : SigBytes => a ++ b)
      (Encoder.sigModel C hp hn guard r (.inl hr))
      (Encoder.sigModel C hp hn guard s (.inr hs))
  have wr := (threshold 32 r (hr.trans limits.1)).1
  have ws := (threshold 32 s (hs.trans limits.2)).1
  refine ⟨out, ?_⟩
  rw [out, List.length_append, wr, ws, List.take_left' wr, List.drop_left' wr]
  exact ⟨rfl, rfl, rfl⟩

/-- Conditional only. No existence of a challenge with this response is claimed. -/
theorem zero_response (hp : C.p = p) (hn : C.n = n)
    (guard : GuardedDecode.contract p C.dec) (u v : ℕ) (m : SigBytes)
    (hu : u ≠ 0) (lu : u < C.n) (hv : v ≠ 0) (lv : v < C.n) :
    let r := C.x (v • C.G)
    let e := sigE C r (u • C.G) m
    (sigNorm C v + e * sigNorm C u) % C.n = 0 →
      sig157 C u v m = bytes 32 r ++ bytes 32 0 ∧
      (sig157 C u v m).drop 32 = bytes 32 0 := by
  intro r e h
  obtain ⟨out, _, _, last⟩ := canonical_output C hp hn guard u v m hu lu hv lv
  exact ⟨out.trans (congrArg (fun t => bytes 32 r ++ bytes 32 t) h),
    last.trans (congrArg (bytes 32) h)⟩

end EnincaCrypto.Emission
