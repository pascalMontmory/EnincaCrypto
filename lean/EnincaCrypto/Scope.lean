import Init

/- EC-C01, ec-source-c01-v1 §§B–D. KMP pp.8–9,21–22 and BIP 340 L181–190.
   Common challenge and guarded reconstruction only. No hardness theorem. -/
namespace EnincaCrypto.Scope

variable {N : Nat} {M X E S R : Type}

abbrev Entry (N : Nat) (M T S : Type) := Fin N × M × T × S

structure Model (N : Nat) (M X E S R : Type) where
  challenge : Fin N → M → X → E
  recover : Fin N → E → S → R
  project : R → X
  valid : Fin N → S → R → Prop

variable (d : Model N M X E S R)

def encode (a : Entry N M X S) : Entry N M E S :=
  (a.1, a.2.1, d.challenge a.1 a.2.1 a.2.2.1, a.2.2.2)

def decode (b : Entry N M E S) : Entry N M X S :=
  (b.1, b.2.1, d.project (d.recover b.1 b.2.2.1 b.2.2.2), b.2.2.2)

def acceptX (a : Entry N M X S) : Prop :=
  let r := d.recover a.1 (d.challenge a.1 a.2.1 a.2.2.1) a.2.2.2
  d.valid a.1 a.2.2.2 r ∧ d.project r = a.2.2.1

def acceptE (b : Entry N M E S) : Prop :=
  let r := d.recover b.1 b.2.2.1 b.2.2.2
  d.valid b.1 b.2.2.2 r ∧ d.challenge b.1 b.2.1 (d.project r) = b.2.2.1

theorem forward (a : Entry N M X S) (h : acceptX d a) :
    acceptE d (encode d a) ∧ decode d (encode d a) = a := by
  rcases a with ⟨i,m,x,s⟩
  exact ⟨⟨h.1, congrArg (d.challenge i m) h.2⟩, congrArg (fun z => (i,m,z,s)) h.2⟩

theorem backward (b : Entry N M E S) (h : acceptE d b) :
    acceptX d (decode d b) ∧ encode d (decode d b) = b := by
  rcases b with ⟨i,m,e,s⟩
  refine ⟨?_, congrArg (fun z => (i,m,z,s)) h.2⟩
  have he : d.challenge i m (d.project (d.recover i e s)) = e := h.2
  change d.valid i s (d.recover i (d.challenge i m (d.project (d.recover i e s))) s) ∧
    d.project (d.recover i (d.challenge i m (d.project (d.recover i e s))) s) =
      d.project (d.recover i e s)
  rw [he]
  exact ⟨h.1, rfl⟩

def Fresh {T : Type} (log : List T) (a : T) : Prop := a ∉ log

theorem fresh_map {T U : Type} (ok : T → Prop) (f : T → U) (g : U → T)
    (inv : ∀ a, ok a → g (f a) = a) (log : List T) (hl : ∀ a ∈ log, ok a)
    (a : T) (ha : ok a) : Fresh (log.map f) (f a) ↔ Fresh log a := by
  constructor
  · exact fun hn hm => hn (List.mem_map.mpr ⟨a, hm, rfl⟩)
  · intro hn hm
    obtain ⟨b,hb,eq⟩ := List.mem_map.mp hm
    have same : b = a := (inv b (hl b hb)).symm.trans ((congrArg g eq).trans (inv a ha))
    exact hn (same ▸ hb)

theorem fresh_both :
    (∀ l : List (Entry N M X S), (∀ a ∈ l, acceptX d a) →
      ∀ a, acceptX d a → (Fresh (l.map (encode d)) (encode d a) ↔ Fresh l a)) ∧
    (∀ l : List (Entry N M E S), (∀ b ∈ l, acceptE d b) →
      ∀ b, acceptE d b → (Fresh (l.map (decode d)) (decode d b) ↔ Fresh l b)) :=
  ⟨fresh_map _ _ (decode d) (fun a h => (forward d a h).2),
   fresh_map _ _ (encode d) (fun b h => (backward d b h).2)⟩

theorem single (l : List (Entry 1 M X S)) (x : M × X × S) :
    Fresh (l.map Prod.snd) x ↔ Fresh l (0, x) := by
  constructor
  · exact fun hn hm => hn (List.mem_map.mpr ⟨(0,x), hm, rfl⟩)
  · intro hn hm
    obtain ⟨⟨i,y⟩,hi,eq⟩ := List.mem_map.mp hm
    have hz : i = 0 := Subsingleton.elim _ _
    change y = x at eq
    subst i
    subst y
    exact hn hi

theorem distinguish :
    let l : List (Entry 2 Unit Bool Unit) := [(0,(),false,())]
    Fresh l (0,(),true,()) ∧ (0,()) ∈ l.map (fun a => (a.1,a.2.1)) ∧
    Fresh l (1,(),false,()) ∧ ((),false,()) ∈ l.map Prod.snd := by
  unfold Fresh
  decide

/-- Dropping the point guard can retain the challenge equality alone. -/
theorem guard_needed :
    ∃ (d : Model 1 Unit Bool Unit Unit Bool) (b : Entry 1 Unit Unit Unit),
      encode d (decode d b) = b ∧ ¬ acceptX d (decode d b) ∧ ¬ acceptE d b := by
  refine ⟨⟨fun _ _ _ => (), fun _ _ _ => false, id, fun _ _ r => r = true⟩,
    (0,(),(),()), rfl, ?_, ?_⟩
  · exact fun h => Bool.noConfusion h.1
  · exact fun h => Bool.noConfusion h.1

/-- BIP 340 L99. Direct identification of the bit length fails. -/
theorem width :
    let n : Nat := 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141
    2^255 < n ∧ n < 2^256 ∧ ¬ (2^256 < n) := by
  decide

variable {B K : Type}

def Premises (A : B → Prop) (H : K → Prop) (f : B → K) :=
  ∀ b, A b → H (f b)

def Conclusions (A : B → Prop) (P : K → Prop) (Q : B → Prop) (f : B → K) :=
  ∀ b, A b → P (f b) → Q b

theorem transfer (A : B → Prop) (DLOG other P : K → Prop) (Q : B → Prop) (f : B → K)
    (external : ∀ k, DLOG k ∧ other k → P k)
    (hp : Premises A (fun k => DLOG k ∧ other k) f)
    (hq : Conclusions A P Q f) : ∀ b, A b → Q b :=
  fun b hb => hq b hb (external (f b) (hp b hb))

/-- EC-C01 §C. A rejected log entry can mask an accepted fresh candidate. -/
theorem history_guard_needed :
    ∃ (d : Model 1 Unit Bool Unit Unit Bool) (a b : Entry 1 Unit Bool Unit),
      acceptX d a ∧ ¬ acceptX d b ∧ Fresh [b] a ∧
        ¬ Fresh ([b].map (encode d)) (encode d a) := by
  refine ⟨⟨fun _ _ _ => (), fun _ _ _ => false, id, fun _ _ _ => True⟩,
    (0,(),false,()), (0,(),true,()), ⟨True.intro, rfl⟩, ?_, ?_, ?_⟩
  · exact fun h => Bool.noConfusion h.2
  · unfold Fresh
    decide
  · exact fun h => h (.head _)

end EnincaCrypto.Scope
