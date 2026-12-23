import EnincaCrypto.Simultaneous

/- EC-CB05-Dispersion, ec-source-dispersion-v1, EC-DISPERSION-01.
   All current readings in a single run, genesis included. -/
namespace EnincaCrypto.Dispersion

variable {H N : ℕ} {B Ω : Type} {X : Ω → Run H N B} {w : Ω} {r m M L k : ℕ}

/-- Attained extrema, indexed by lengths. The common prefix itself is witnessed. -/
def Stats (X : Ω → Run H N B) (w : Ω) (r m M L : ℕ) : Prop :=
  let lengths := {n | ∃ c, reading X w r c ∧ c.length = n}
  IsLeast lengths m ∧ IsGreatest lengths M ∧
    IsGreatest {n | ∃ p : List B, (∀ c, reading X w r c → p <+: c) ∧ p.length = n} L

def Ksim (X : Ω → Run H N B) (w : Ω) (r h : ℕ) : Prop :=
  IsLeast {i | SameRead X w i r} h

theorem attained (ne : ∃ c, reading X w r c) : ∃ m M L, Stats X w r m M L := by
  classical
  obtain ⟨a, ha⟩ := ne
  let s := {n | ∃ c, reading X w r c ∧ c.length = n}
  let t := {n | ∃ p : List B, (∀ c, reading X w r c → p <+: c) ∧ p.length = n}
  have fs : s.Finite := by
    apply (Set.finite_range (fun j => ((X w).chain r j).length)).subset
    rintro n ⟨c, ⟨_, _, j, _, rfl⟩, rfl⟩
    exact ⟨j, rfl⟩
  have ft : t.Finite := by
    apply (Set.finite_Iic a.length).subset
    rintro n ⟨p, hp, rfl⟩
    exact (hp a ha).length_le
  have ns : fs.toFinset.Nonempty :=
    ⟨a.length, fs.mem_toFinset.mpr ⟨a, ha, rfl⟩⟩
  have nt : ft.toFinset.Nonempty :=
    ⟨0, ft.mem_toFinset.mpr ⟨[], fun c _ => ⟨c, rfl⟩, rfl⟩⟩
  exact ⟨_, _, _,
    ⟨fs.mem_toFinset.mp (Finset.min'_mem _ ns),
      fun n h => Finset.min'_le _ n (fs.mem_toFinset.mpr h)⟩,
    ⟨fs.mem_toFinset.mp (Finset.max'_mem _ ns),
      fun n h => Finset.le_max' _ n (fs.mem_toFinset.mpr h)⟩,
    ⟨ft.mem_toFinset.mp (Finset.max'_mem _ nt),
      fun n h => Finset.le_max' _ n (ft.mem_toFinset.mpr h)⟩⟩

theorem same_iff (s : Stats X w r m M L) (h : ℕ) :
    SameRead X w h r ↔ M - h ≤ L := by
  obtain ⟨_, ⟨⟨a, ha, ea⟩, upper⟩, ⟨⟨p, hp, ep⟩, longest⟩⟩ := s
  constructor
  · intro ok
    apply longest
    refine ⟨prune h a, fun d => ok a d ha, ?_⟩
    rw [prune, List.length_take, ea, min_eq_left (Nat.sub_le _ _)]
  · intro bound c d hc hd
    have le : c.length ≤ M := upper ⟨c, hc, rfl⟩
    apply List.IsPrefix.trans _ (hp d hd)
    apply List.prefix_of_prefix_length_le (List.take_prefix _ c) (hp c hc)
    rw [List.length_take]
    omega

theorem minimum (s : Stats X w r m M L) :
    Ksim X w r (M - L) ∧ M - L = M - m + (m - L) ∧ 1 ≤ L ∧ L ≤ m ∧ m ≤ M := by
  obtain ⟨⟨⟨a, ha, ea⟩, _⟩, ⟨_, upper⟩, ⟨⟨p, hp, ep⟩, longest⟩⟩ := id s
  have pos : 1 ≤ L := longest ⟨[(X w).genesis], by
    rintro c ⟨_, _, j, _, rfl⟩
    exact ⟨(X w).tailAt r j, rfl⟩, rfl⟩
  have low := (hp a ha).length_le
  have hi : a.length ≤ M := upper ⟨a, ha, rfl⟩
  refine ⟨⟨(same_iff s _).mpr (by omega), ?_⟩, by omega, pos, by omega, by omega⟩
  intro i h
  have := (same_iff s i).mp h
  omega

theorem bounds (s : Stats X w r m M L) (strict : StrictRead X w k)
    (future : ∃ u d, r < u ∧ reading X w u d) :
    m - k ≤ L ∧ M - m ≤ M - L ∧ M - L ≤ M - m + min k m ∧
    M - m + min k m ≤ M - m + k := by
  obtain ⟨u, d, lt, hd⟩ := future
  obtain ⟨⟨⟨a, ha, ea⟩, lower⟩, _, ⟨_, longest⟩⟩ := id s
  have common : m - k ≤ L := by
    apply longest
    refine ⟨prune k a, ?_, by rw [prune, List.length_take, ea]; omega⟩
    intro c hc
    have le : m ≤ c.length := lower ⟨c, hc, rfl⟩
    apply List.IsPrefix.trans _ (List.take_prefix (c.length - k) c)
    apply List.prefix_of_prefix_length_le (strict r u a d ha hd lt) (strict r u c d hc hd lt)
    simp only [prune, List.length_take]
    omega
  obtain ⟨_, _, _, _, _⟩ := minimum s
  exact ⟨common, by omega, by omega, by omega⟩

theorem equal_lengths (s : Stats X w r m M L) (strict : StrictRead X w k)
    (future : ∃ u d, r < u ∧ reading X w u d) (zero : M - m = 0) :
    SameRead X w k r := by
  have := (bounds s strict future).2.2.1
  exact (same_iff s k).mpr (by omega)

theorem short (s : Stats X w r m M L) (big : M ≤ k) :
    (∀ c, reading X w r c → prune k c = []) ∧ SameRead X w k r := by
  have empty : ∀ c, reading X w r c → prune k c = [] :=
    fun c hc => prune_short k c (le_trans (s.2.1.2 ⟨c, hc, rfl⟩) big)
  refine ⟨empty, fun c d hc _ => ?_⟩
  rw [empty c hc]
  exact ⟨d, rfl⟩

theorem singleton {a : List B} (ha : reading X w r a)
    (only : ∀ c, reading X w r c → c = a) :
    Stats X w r a.length a.length a.length ∧ Ksim X w r 0 := by
  have allp : ∀ c, reading X w r c → a <+: c := by
    intro c hc
    rw [only c hc]
    exact ⟨[], by simp⟩
  have s : Stats X w r a.length a.length a.length := by
    refine ⟨⟨⟨a, ha, rfl⟩, ?_⟩, ⟨⟨a, ha, rfl⟩, ?_⟩, ⟨⟨a, allp, rfl⟩, ?_⟩⟩
    · rintro n ⟨c, hc, rfl⟩
      rw [only c hc]
    · rintro n ⟨c, hc, rfl⟩
      rw [only c hc]
    · rintro n ⟨p, hp, rfl⟩
      exact (hp a ha).length_le
  exact ⟨s, by simpa using (minimum s).1⟩

/-- Two honest miners. The longer horizon adds a common final reading. -/
def sample (long : Bool) (_ : Unit) : Run (if long then 2 else 1) 2 ℕ where
  genesis := 0
  honest := fun _ => True
  tailAt := fun t j =>
    if t = 1 then [] else if t = 2 ∧ j = 0 then [1] else if long then [2,3] else [2]
  adopts := fun _ _ => True
  initial := by intros; rfl
  step := by intros; exact Or.inl trivial

theorem pair_stats (b : Bool) :
    Stats (sample b) () 2 2 (if b then 3 else 2) 1 := by
  have a : reading (sample b) () 2 [0,1] :=
    ⟨by decide, by cases b <;> decide, 0, trivial, rfl⟩
  have d : reading (sample b) () 2 (0 :: 2 :: (if b then [3] else [])) :=
    ⟨by decide, by cases b <;> decide, 1, trivial, by cases b <;> rfl⟩
  refine ⟨⟨⟨_, a, rfl⟩, ?_⟩, ⟨⟨_, d, by cases b <;> rfl⟩, ?_⟩,
    ⟨⟨[0], ?_, rfl⟩, ?_⟩⟩
  · rintro n ⟨c, ⟨_, _, i, _, rfl⟩, rfl⟩
    by_cases h : i = 0 <;> cases b <;> simp [Run.chain, sample, h]
  · rintro n ⟨c, ⟨_, _, i, _, rfl⟩, rfl⟩
    by_cases h : i = 0 <;> cases b <;> simp [Run.chain, sample, h]
  · rintro c ⟨_, _, i, _, rfl⟩
    exact ⟨(sample b ()).tailAt 2 i, rfl⟩
  · rintro n ⟨p, hp, rfl⟩
    have left := hp _ a
    have right := hp _ d
    match p with
    | [] => exact Nat.zero_le _
    | [_] => exact le_rfl
    | _ :: x :: _ =>
      have u : x = 1 := (List.cons_prefix_iff.mp (List.cons_prefix_iff.mp left).2).1
      have v : x = 2 := (List.cons_prefix_iff.mp (List.cons_prefix_iff.mp right).2).1
      omega

theorem interior :
    StrictRead (sample true) () 1 ∧ reading (sample true) () 3 [0,2,3] ∧
    Stats (sample true) () 2 2 3 1 ∧ Ksim (sample true) () 2 2 ∧
    ¬ SameRead (sample true) () 1 2 ∧ ¬ Reread (sample true) () 2 := by
  have strict : StrictRead (sample true) () 1 := by
    rintro t u c d ⟨lo, _, i, _, rfl⟩ ⟨_, hi, j, _, rfl⟩ lt
    change u ≤ 2 + 1 at hi
    rcases (show t = 1 ∨ (t = 2 ∧ u = 3) by omega) with e | ⟨e, f⟩
    · subst t
      exact ⟨_, rfl⟩
    · subst t u
      by_cases h : i = 0
      · subst i
        exact ⟨[2,3], rfl⟩
      · simp only [sample, Run.chain, h, and_false, if_false]
        exact ⟨[3], rfl⟩
  have s : Stats (sample true) () 2 2 3 1 := pair_stats true
  have fail : ¬ SameRead (sample true) () 1 2 :=
    fun ok => (by decide : ¬ 3 - 1 ≤ (1 : ℕ)) ((same_iff s 1).mp ok)
  exact ⟨strict, ⟨by decide, le_rfl, 0, trivial, rfl⟩, s, (minimum s).1, fail,
    fun again => fail (same_of_reread strict again)⟩

theorem terminal :
    StrictRead (sample false) () 0 ∧ Stats (sample false) () 2 2 2 1 ∧
    Ksim (sample false) () 2 1 ∧ ¬ SameRead (sample false) () 0 2 ∧
    ¬ ∃ u d, 2 < u ∧ reading (sample false) () u d := by
  have s : Stats (sample false) () 2 2 2 1 := pair_stats false
  refine ⟨?_, s, (minimum s).1,
    fun ok => (by decide : ¬ 2 - 0 ≤ (1 : ℕ)) ((same_iff s 0).mp ok), ?_⟩
  · rintro t u c d ⟨lo, _, i, _, rfl⟩ hd lt
    have hi : u ≤ 1 + 1 := hd.2.1
    have e : t = 1 := by omega
    subst t
    exact initial_prefix (sample false) () 0 hd
  · rintro ⟨u, d, lt, _, hi, _⟩
    exact (not_lt_of_ge (show u ≤ 2 from hi)) lt

end EnincaCrypto.Dispersion
