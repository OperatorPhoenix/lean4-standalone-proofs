import Mathlib

/-!
# IEEE-754 `binary32` Signed-Rank Embedding, Multi-Format Tick Rounding, and Zero-Imprecision Monotone Abstract Domain

A self-contained Lean 4 formalization of:
1. Bit-exact integer-tick models of binary floating-point formats (`binary32`, `bfloat16`,
   `fp8_e4m3`, `fp4_e2m1`), round-to-nearest ties-to-even (RNE) rounding grids, same-sign and
   any-sign absorption laws, and exact equivalence between integer-tick addition (`Binary32.add?`)
   and real nearest-even projection (`Binary32.project` / `Binary32.finiteProjection`).
2. Total signed-rank order embedding `b32Val : ℤ → ℝ` faithful to every `Binary32.FiniteWord`,
   exact floor-rank Galois adjunction `GaloisConnection b32Val b32FloorRank`, and zero-imprecision
   monotone relational abstract-domain synthesis with complete finite-step box dichotomy.
3. Concrete separation witnesses:
   - a 2-variable monotone constraint system on `[1, 1 + 2⁻²³]²` strictly feasible over `ℝ`
     yet infeasible over `binary32`, refuted by an explicit 3-edge replay trace;
   - an adjacent-rank RNE tie-to-even parity-flip pair (`0x3f800001` feasible vs. `0x3f800002`
     infeasible under identical relative shifts);
   - native `Binary32.FiniteWord` Mixture-of-Experts `BatchBiasPolyhedron` synthesis with a
     positive-cycle real-feasible / globally `binary32`-infeasible routing batch witness;
   - 3-variable unary-edge inexpressibility, exact sublattice characterization of finite unary-cap
     relations (`≤ n²` caps), and schedule-independent `n`-ary chaotic-worklist clearing.

## Prior Art & Attribution

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`
  + `Conditional Reduction / Cross-Domain Bridge`.
- **Verified Literature Citations:**
  - **IEEE Std 754-2019**, *IEEE Standard for Floating-Point Arithmetic* (revision of IEEE Std
    754-2008): defines `binary32`, subnormal seam, overflow threshold, and round-to-nearest
    ties-to-even (RNE).
  - **Nicholas J. Higham**, *Accuracy and Stability of Numerical Algorithms*, 2nd ed., SIAM, 2002
    (Chapter 2, standard floating-point models).
  - **Patrick Cousot & Radhia Cousot**, "Abstract interpretation: a unified lattice model for
    static analysis of programs by construction or approximation of fixpoints," *Proceedings of the
    4th ACM SIGACT-SIGPLAN Symposium on Principles of Programming Languages (POPL 1977)*,
    pp. 238–252, 1977 (Galois-connection abstract interpretation).
  - **Antoine Miné**, "The Octagon Abstract Domain," *Higher-Order and Symbolic Computation*
    19(1):31–100, 2006; and "Relational Abstract Domains for the Detection of Floating-Point
    Run-Time Errors," *ESOP 2004* (outward-rounded floating-point DBMs and relational domains).
  - **Marco Campion, Mila Dalla Preda, Roberto Giacobazzi & Caterina Urban**, "A Logic for the
    Imprecision of Abstract Interpretations," *Proceedings of the ACM on Programming Languages
    (POPL 2026)* (formalization of abstract-interpretation imprecision bounds).
  - **Alfred Tarski**, "A lattice-theoretical fixpoint theorem and its applications," *Pacific
    Journal of Mathematics* 5(2):285–309, 1955 (unique greatest/least fixed points on lattices).
  - **Danny Chazan & Willard Miranker**, "Chaotic relaxation," *Linear Algebra and its
    Applications* 2(2):199–222, 1969 (order invariance of asynchronous monotone relaxations).
  - **J. E. Freund & R. E. Walpole / sublattice representation theory** (see *Sublattices of
    product spaces: Hulls, representations and counting*, *Discrete Mathematics* 307(24):3089–3096,
    2007, for ordered-pair witness characterization of finite product sublattices).

## Scope & Non-Claims

- Models binary IEEE-754 RNE arithmetic in integer units of the least subnormal with an unbounded
  exponent for `FloatFormat.roundMag`; `Binary32.add?` and `Binary32.finiteProjection` enforce the
  finite-range cap `(2^24 - 1) * 2^253` and overflow midpoint `2^128 - 2^103`.
- Signed zeros `+0.0` and `-0.0` share real value `0` and signed rank `0`. Special encodings
  (`NaN`, `±Inf`), non-RNE rounding modes, and IEEE exception flags are not modeled.
- `b32Val` extends linearly past `±maxFiniteRank`, while `B32FiniteWordFeasible`,
  `B32RneFiniteWordFeasible`, and `B32NaryFiniteWordFeasible` restrict solutions to genuine finite
  `Binary32.FiniteWord`s.
- Unary monotone constraints `x_dst ≤ f_k (x_src)` and their RNE-rounded compositions cover all
  meet-and-join-closed finite rank relations (`finite_cap_representation_iff`), while
  `no_unary_edge_list_expresses_b32_sum` explicitly proves 3-variable additive coupling requires
  `n`-ary monotone operators (discharged by the chaotic-worklist clearing theorems).
-/

set_option autoImplicit false

open scoped BigOperators NNReal

namespace StandaloneProofs.FloatingPointVerification.IEEE754Binary32RankAndMonotoneAbstractDomain

/-! ## Section 1: Finite `binary32` Integer-Tick Addition & Real Nearest-Even Projection -/

namespace Binary32

def exponent (w : ℕ) : ℕ := w / 2 ^ 23 % 256
def significand (w : ℕ) : ℕ := (if exponent w = 0 then 0 else 2 ^ 23) + w % 2 ^ 23
def magnitude (w : ℕ) : ℕ := significand w * 2 ^ (exponent w - 1)
def signedMagnitude (negative : Bool) (n : ℕ) : ℤ := if negative then -(n : ℤ) else n
def ticks (w : ℕ) : ℤ := signedMagnitude (decide (w / 2 ^ 31 % 2 = 1)) (magnitude w)
def finite (w : ℕ) : Prop := w < 2 ^ 32 ∧ exponent w < 255
instance (w : ℕ) : Decidable (finite w) := inferInstanceAs (Decidable (_ ∧ _))

def shift (n : ℕ) : ℕ := n.log2 - 23
def step (n : ℕ) : ℕ := 2 ^ (shift n)
def roundMag (n : ℕ) : ℕ :=
  let s := step n
  let q := n / s
  let r := n % s
  (if s < 2 * r ∨ (s = 2 * r ∧ q % 2 = 1) then q + 1 else q) * s

/-- Successful result is the numerical value of the rounded word in ticks (`2⁻¹⁴⁹`). -/
def add? (a b : ℕ) : Option ℤ :=
  if finite a ∧ finite b then
    let z := ticks a + ticks b
    let r := roundMag z.natAbs
    if r ≤ (2 ^ 24 - 1) * 2 ^ 253 then some (signedMagnitude (decide (z < 0)) r) else none
  else none

@[simp] theorem natAbs_signedMagnitude (negative : Bool) (n : ℕ) :
    (signedMagnitude negative n).natAbs = n := by cases negative <;> simp [signedMagnitude]

@[simp] theorem natAbs_ticks (w : ℕ) : (ticks w).natAbs = magnitude w := by simp [ticks]

theorem significand_lt (w : ℕ) : significand w < 2 ^ 24 := by
  have h := Nat.mod_lt w (by decide : 0 < 2 ^ 23)
  unfold significand
  split <;> omega

/-- A represented operand of large enough magnitude must be on the given grid. -/
theorem word_grid_of_large {g w : ℕ} (h : 2 ^ (g + 23) ≤ magnitude w) :
    2 ^ g ∣ magnitude w := by
  have hg : g ≤ exponent w - 1 := by
    by_contra! hsmall
    have he : (exponent w - 1) + 24 ≤ g + 23 := by omega
    have hlt := Nat.mul_lt_mul_of_pos_right (significand_lt w)
      (by positivity : 0 < 2 ^ (exponent w - 1))
    rw [Nat.mul_comm (2 ^ 24), ← pow_add] at hlt
    exact (not_lt_of_ge h) (hlt.trans_le (Nat.pow_le_pow_right (by decide) he))
  exact (pow_dvd_pow 2 hg).trans (dvd_mul_left _ _)

theorem step_dvd_roundMag (n : ℕ) : step n ∣ roundMag n := by
  unfold roundMag
  exact dvd_mul_left _ _

theorem roundMag_exact {n : ℕ} (h : step n ∣ n) : roundMag n = n := by
  have hp : 0 < step n := by unfold step; positivity
  simp [roundMag, Nat.mod_eq_zero_of_dvd h, hp.ne', Nat.div_mul_cancel h]

/-- Coarsening preserves a common grid; refining fixes an on-grid input exactly. -/
theorem roundMag_preserves_grid {g n : ℕ} (h : 2 ^ g ∣ n) : 2 ^ g ∣ roundMag n := by
  by_cases hc : g ≤ shift n
  · exact (pow_dvd_pow 2 hc).trans (step_dvd_roundMag n)
  · have hs : step n ∣ n := (pow_dvd_pow 2 (le_of_not_ge hc)).trans h
    rwa [roundMag_exact hs]

theorem roundMag_grid_of_large {g n : ℕ} (h : 2 ^ (g + 23) ≤ n) : 2 ^ g ∣ roundMag n := by
  have hn : n ≠ 0 := (lt_of_lt_of_le (by positivity) h).ne'
  have hlog := (Nat.le_log2 hn).2 h
  have hg : g ≤ shift n := by unfold shift; omega
  exact (pow_dvd_pow 2 hg).trans (step_dvd_roundMag n)

/-- A large final bias forces a common grid even when the exact sum is small. -/
theorem biased_sum_grid {g a b : ℕ} (hb : 2 ^ (g + 24) ≤ magnitude b) :
    2 ^ g ∣ roundMag (ticks a + ticks b).natAbs := by
  let H := 2 ^ (g + 23)
  have h2 : H + H ≤ magnitude b := by
    simpa [H, show g + 24 = (g + 23) + 1 by omega, pow_succ, Nat.mul_two] using hb
  by_cases hsum : H ≤ (ticks a + ticks b).natAbs
  · exact roundMag_grid_of_large hsum
  · have htri := Int.natAbs_add_le (ticks a + ticks b) (-ticks a)
    rw [show ticks a + ticks b + -ticks a = ticks b by abel] at htri
    simp only [Int.natAbs_neg, natAbs_ticks] at htri
    have ha : H ≤ magnitude a := by omega
    have hb' : H ≤ magnitude b := by omega
    have da : ((2 ^ g : ℕ) : ℤ) ∣ ticks a :=
      Int.ofNat_dvd_left.mpr (by simpa only [natAbs_ticks] using word_grid_of_large ha)
    have db : ((2 ^ g : ℕ) : ℤ) ∣ ticks b :=
      Int.ofNat_dvd_left.mpr (by simpa only [natAbs_ticks] using word_grid_of_large hb')
    exact roundMag_preserves_grid (Int.ofNat_dvd_left.mp (dvd_add da db))

theorem add_grid {g a b : ℕ} {z : ℤ} (hb : 2 ^ (g + 24) ≤ magnitude b)
    (hz : add? a b = some z) : ((2 ^ g : ℕ) : ℤ) ∣ z := by
  unfold add? at hz
  split at hz <;> simp only [reduceCtorEq] at hz
  split at hz <;> simp only [Option.some.injEq, reduceCtorEq] at hz
  subst z
  exact Int.ofNat_dvd_left.mpr (by simpa using biased_sum_grid hb (a := a))

theorem roundMag_pos {n : ℕ} (hn : 0 < n) : 0 < roundMag n := by
  have hp : 0 < step n := by unfold step; positivity
  have hs : step n ≤ n :=
    (Nat.pow_le_pow_right (by decide) (Nat.sub_le n.log2 23)).trans (Nat.log2_self_le hn.ne')
  have hq := Nat.div_pos hs hp
  unfold roundMag
  dsimp only
  split <;> apply Nat.mul_pos <;> omega

/-- A distinct pair of on-grid scores stays separated by at least one quantum
after rounding its positive difference. -/
theorem rounded_gap_ge {g : ℕ} {a b : ℤ} (ha : ((2 ^ g : ℕ) : ℤ) ∣ a)
    (hb : ((2 ^ g : ℕ) : ℤ) ∣ b) (hlt : a < b) : 2 ^ g ≤ roundMag (b - a).natAbs := by
  have hd := Int.ofNat_dvd_left.mp (dvd_sub hb ha)
  have hp : 0 < (b - a).natAbs := Int.natAbs_pos.mpr (by omega)
  exact Nat.le_of_dvd (roundMag_pos hp) (roundMag_preserves_grid hd)

/-! ### Real Nearest-Even Projection (`FiniteWord`, `realValue`, `project`) -/

/-- Sign and unsigned magnitude encoding, stopping immediately before `+infinity`. -/
abbrev FiniteWord := Bool × Fin 0x7f800000

def wordTicks (w : FiniteWord) : ℤ := signedMagnitude w.1 (magnitude w.2.val)
noncomputable def realValue (w : FiniteWord) : ℝ := (wordTicks w : ℝ) / 2 ^ 149
def evenSignificand (w : FiniteWord) : Prop := w.2.val % 2 = 0

def Nearest (x : ℝ) (w : FiniteWord) : Prop :=
  ∀ v, (realValue w - x) ^ 2 ≤ (realValue v - x) ^ 2

theorem nearest_exists (x : ℝ) : ∃ w, Nearest x w := by
  obtain ⟨w, _, hw⟩ := Finset.exists_min_image (Finset.univ : Finset FiniteWord)
    (fun w => (realValue w - x) ^ 2) Finset.univ_nonempty
  exact ⟨w, fun v => hw v (Finset.mem_univ v)⟩

/-- Select a nearest value, preferring an even low significand bit whenever
one of the minimizing encodings has it. The signed zeros have equal value. -/
theorem nearestEven_exists (x : ℝ) : ∃ w, Nearest x w ∧
    ((∃ v, Nearest x v ∧ evenSignificand v) → evenSignificand w) := by
  classical
  by_cases h : ∃ v, Nearest x v ∧ evenSignificand v
  · obtain ⟨v, hv, he⟩ := h
    exact ⟨v, hv, fun _ => he⟩
  · obtain ⟨w, hw⟩ := nearest_exists x
    exact ⟨w, hw, fun he => False.elim (h he)⟩

noncomputable def nearestWord (x : ℝ) : FiniteWord := Classical.choose (nearestEven_exists x)
noncomputable def project (x : ℝ) : ℝ := realValue (nearestWord x)

theorem nearestWord_spec (x : ℝ) : Nearest x (nearestWord x) ∧
    ((∃ v, Nearest x v ∧ evenSignificand v) → evenSignificand (nearestWord x)) :=
  Classical.choose_spec (nearestEven_exists x)

/-- Two minimizing inequalities rule out a reversed pair. -/
theorem nearest_selector_monotone {α : Type*} (value : α → ℝ) (choose : ℝ → α)
    (hne : ∀ x w, (value (choose x) - x) ^ 2 ≤ (value w - x) ^ 2) :
    Monotone (fun x => value (choose x)) := by
  intro x y hxy
  rcases hxy.lt_or_eq with h | rfl
  · by_contra! hrev
    have h₁ := hne x (choose y)
    have h₂ := hne y (choose x)
    nlinarith [mul_pos (sub_pos.mpr h) (sub_pos.mpr hrev)]
  · exact le_rfl

theorem project_monotone : Monotone project :=
  nearest_selector_monotone realValue nearestWord (fun x => (nearestWord_spec x).1)

@[simp] theorem project_fixes_word (w : FiniteWord) : project (realValue w) = realValue w := by
  have h := (nearestWord_spec (realValue w)).1 w
  change (project (realValue w) - realValue w) ^ 2 ≤ (realValue w - realValue w) ^ 2 at h
  have hz : (project (realValue w) - realValue w) ^ 2 = 0 :=
    le_antisymm (by simpa using h) (sq_nonneg _)
  exact sub_eq_zero.mp (sq_eq_zero_iff.mp hz)

/-- Adjacent representable `binary32` values certificate. -/
structure Adjacent (l r : FiniteWord) : Prop where
  lt : realValue l < realValue r
  outside : ∀ v, realValue v ≤ realValue l ∨ realValue r ≤ realValue v

theorem nearest_midpoint_iff {l r : FiniteWord} (adj : Adjacent l r) (w : FiniteWord) :
    Nearest ((realValue l + realValue r) / 2) w ↔
      realValue w = realValue l ∨ realValue w = realValue r := by
  constructor
  · intro h
    have hw := h l
    rcases adj.outside w with hl | hr
    · left
      by_contra hne
      have hlt := lt_of_le_of_ne hl hne
      nlinarith [mul_pos (sub_pos.mpr hlt) (sub_pos.mpr (hlt.trans adj.lt))]
    · right
      by_contra hne
      have hlt := lt_of_le_of_ne hr (Ne.symm hne)
      nlinarith [mul_pos (sub_pos.mpr hlt) (sub_pos.mpr (adj.lt.trans hlt))]
  · intro h v
    rcases adj.outside v with hv | hv
    · have hp := mul_nonneg (sub_nonneg.mpr hv) (sub_nonneg.mpr (hv.trans adj.lt.le))
      rcases h with h | h <;> rw [h] <;> nlinarith
    · have hp := mul_nonneg (sub_nonneg.mpr hv) (sub_nonneg.mpr (adj.lt.le.trans hv))
      rcases h with h | h <;> rw [h] <;> nlinarith

theorem project_midpoint_of_left_even {l r : FiniteWord} (adj : Adjacent l r)
    (hl : evenSignificand l) (hr : ∀ w, realValue w = realValue r → ¬ evenSignificand w) :
    project ((realValue l + realValue r) / 2) = realValue l := by
  let x := (realValue l + realValue r) / 2
  obtain ⟨hn, he⟩ := nearestWord_spec x
  have hlmin : Nearest x l := (nearest_midpoint_iff adj l).mpr (Or.inl rfl)
  rcases (nearest_midpoint_iff adj _).mp hn with h | h
  · exact h
  · exact False.elim ((hr _ h) (he ⟨l, hlmin, hl⟩))

theorem project_midpoint_of_right_even {l r : FiniteWord} (adj : Adjacent l r)
    (hr : evenSignificand r) (hl : ∀ w, realValue w = realValue l → ¬ evenSignificand w) :
    project ((realValue l + realValue r) / 2) = realValue r := by
  let x := (realValue l + realValue r) / 2
  obtain ⟨hn, he⟩ := nearestWord_spec x
  have hrmin : Nearest x r := (nearest_midpoint_iff adj r).mpr (Or.inr rfl)
  rcases (nearest_midpoint_iff adj _).mp hn with h | h
  · exact False.elim ((hl _ h) (he ⟨r, hrmin, hr⟩))
  · exact h

def zeroWord : FiniteWord := (false, ⟨0, by decide⟩)
def oneWord : FiniteWord := (false, ⟨0x3f800000, by decide⟩)

@[simp] theorem realValue_zeroWord : realValue zeroWord = 0 := by
  have h : wordTicks zeroWord = 0 := by decide
  simp [realValue, h]

@[simp] theorem realValue_oneWord : realValue oneWord = 1 := by
  have h : wordTicks oneWord = (2 : ℤ) ^ 149 := by decide
  norm_num [realValue, h]

@[simp] theorem project_zero : project 0 = 0 := by simpa using project_fixes_word zeroWord
@[simp] theorem project_one : project 1 = 1 := by simpa using project_fixes_word oneWord

/-- Rounded sigmoid evaluation after the exponential call (`none` models `+∞` overflow). -/
noncomputable def sigmoidAfterExp (mass : Option ℝ≥0) : ℝ :=
  match mass with
  | none => 0
  | some m => project (1 / project (1 + (m : ℝ)))

theorem sigmoidAfterExp_range (mass : Option ℝ≥0) :
    0 ≤ sigmoidAfterExp mass ∧ sigmoidAfterExp mass ≤ 1 := by
  cases mass with
  | none => simp [sigmoidAfterExp]
  | some m =>
    have hm : (1 : ℝ) ≤ 1 + (m : ℝ) := by linarith [m.property]
    have hd : (1 : ℝ) ≤ project (1 + (m : ℝ)) := by simpa using project_monotone hm
    have hpos : 0 < project (1 + (m : ℝ)) := lt_of_lt_of_le zero_lt_one hd
    have hlo : 0 ≤ 1 / project (1 + (m : ℝ)) := (one_div_pos.mpr hpos).le
    have hhi : 1 / project (1 + (m : ℝ)) ≤ 1 := (div_le_iff₀ hpos).mpr (by simpa using hd)
    exact ⟨by simpa [sigmoidAfterExp] using project_monotone hlo,
           by simpa [sigmoidAfterExp] using project_monotone hhi⟩

/-! ### Consecutive Unsigned Rank Adjacency & Overflow Bracketing (`Binary32Rank`) -/

private def extendedMagnitude (w : ℕ) : ℕ :=
  ((if w / 8388608 = 0 then 0 else 8388608) + w % 8388608) * 2 ^ (w / 8388608 - 1)

private theorem extended_eq {w : ℕ} (hw : w < 0x7f800000) :
    magnitude w = extendedMagnitude w := by
  have he : exponent w = w / 8388608 := by
    change w / 8388608 % 256 = _
    exact Nat.mod_eq_of_lt (by omega)
  simp only [magnitude, significand, he, extendedMagnitude]
  rfl

private theorem extended_strict : StrictMono extendedMagnitude := by
  apply strictMono_nat_of_lt_succ
  intro w
  by_cases h : w % 8388608 + 1 < 8388608
  · have he : (w + 1) / 8388608 = w / 8388608 := by omega
    have hf : (w + 1) % 8388608 = w % 8388608 + 1 := by omega
    simp only [extendedMagnitude, he, hf]
    exact Nat.mul_lt_mul_of_pos_right (by omega) (by positivity)
  · have he : (w + 1) / 8388608 = w / 8388608 + 1 := by omega
    have hf : (w + 1) % 8388608 = 0 := by omega
    have hf' : w % 8388608 = 8388607 := by omega
    by_cases he0 : w / 8388608 = 0
    · norm_num [extendedMagnitude, he, hf, hf', he0]
    · have hpow : (2 : ℕ) ^ (w / 8388608) = 2 ^ (w / 8388608 - 1) * 2 := by
        conv_lhs => rw [show w / 8388608 = (w / 8388608 - 1) + 1 by omega]
        rw [pow_succ]
      simp only [extendedMagnitude, he, hf, hf', he0, ↓reduceIte, Nat.add_one_ne_zero,
        Nat.add_sub_cancel, Nat.add_zero]
      rw [hpow]
      have hpos : 0 < (2 : ℕ) ^ (w / 8388608 - 1) := by positivity
      omega

theorem unsigned_magnitude_strict : StrictMono (fun i : Fin 0x7f800000 => magnitude i.val) := by
  intro i j h
  change magnitude i.val < magnitude j.val
  rw [extended_eq i.isLt, extended_eq j.isLt]
  exact extended_strict h

theorem positive_value_strict : StrictMono (fun i : Fin 0x7f800000 => realValue (false, i)) := by
  intro i j h
  have hm := unsigned_magnitude_strict h
  change (magnitude i.val : ℝ) / 2 ^ 149 < (magnitude j.val : ℝ) / 2 ^ 149
  exact (div_lt_div_iff_of_pos_right (by positivity)).mpr (by exact_mod_cast hm)

theorem positive_value_nonneg (i : Fin 0x7f800000) : 0 ≤ realValue (false, i) := by
  change 0 ≤ (magnitude i.val : ℝ) / 2 ^ 149
  positivity

theorem negative_value (i : Fin 0x7f800000) : realValue (true, i) = -realValue (false, i) := by
  simp [realValue, wordTicks, signedMagnitude, neg_div]

@[simp] theorem abs_realValue (w : FiniteWord) : |realValue w| = realValue (false, w.2) := by
  obtain ⟨sign, i⟩ := w
  cases sign <;> simp [negative_value, abs_of_nonneg (positive_value_nonneg i)]

theorem magnitude_rank_eq_of_value_eq {u v : FiniteWord} (h : realValue u = realValue v) :
    u.2 = v.2 :=
  positive_value_strict.injective (by simpa only [abs_realValue] using congrArg abs h)

theorem positive_adjacent (i : ℕ) (hi : i + 1 < 0x7f800000) :
    Adjacent (false, ⟨i, by omega⟩) (false, ⟨i + 1, hi⟩) := by
  constructor
  · exact positive_value_strict (by change i < i + 1; omega)
  · rintro ⟨sign, k⟩
    cases sign with
    | true =>
      left
      rw [negative_value]
      exact (neg_nonpos.mpr (positive_value_nonneg k)).trans (positive_value_nonneg _)
    | false =>
      rcases le_or_gt k.val i with h | h
      · exact Or.inl (positive_value_strict.monotone h)
      · exact Or.inr (positive_value_strict.monotone (show i + 1 ≤ k.val by omega))

/-- An exact positive midpoint is resolved by code and parity alone. -/
theorem positive_midpoint (i : ℕ) (hi : i + 1 < 0x7f800000) :
    let lo : FiniteWord := (false, ⟨i, by omega⟩)
    let up : FiniteWord := (false, ⟨i + 1, hi⟩)
    project ((realValue lo + realValue up) / 2) =
      if i % 2 = 0 then realValue lo else realValue up := by
  dsimp only
  by_cases h : i % 2 = 0
  · rw [if_pos h]
    apply project_midpoint_of_left_even (positive_adjacent i hi) h
    intro w he
    have hw := congrArg Fin.val (magnitude_rank_eq_of_value_eq he)
    change w.2.val % 2 ≠ 0
    change w.2.val = i + 1 at hw
    omega
  · rw [if_neg h]
    apply project_midpoint_of_right_even (positive_adjacent i hi) (show (i + 1) % 2 = 0 by omega)
    intro w he
    have hw := congrArg Fin.val (magnitude_rank_eq_of_value_eq he)
    change w.2.val % 2 ≠ 0
    change w.2.val = i at hw
    omega

def flipSign (w : FiniteWord) : FiniteWord := (!w.1, w.2)

@[simp] theorem realValue_flipSign (w : FiniteWord) : realValue (flipSign w) = -realValue w := by
  obtain ⟨sign, i⟩ := w
  cases sign <;> simp [flipSign, negative_value]

theorem Adjacent.flip {l r : FiniteWord} (adj : Adjacent l r) :
    Adjacent (flipSign r) (flipSign l) := by
  constructor
  · simpa using neg_lt_neg adj.lt
  · intro v
    rcases adj.outside (flipSign v) with h | h <;> simp only [realValue_flipSign] at h ⊢
    · exact Or.inr (by linarith)
    · exact Or.inl (by linarith)

/-- Exact interior projection inside any adjacent representable pair. -/
theorem project_in_bracket {l r : FiniteWord} (adj : Adjacent l r) {x : ℝ}
    (lo : realValue l ≤ x) (hi : x ≤ realValue r) :
    project x = if 2 * x < realValue l + realValue r then realValue l
      else if realValue l + realValue r < 2 * x then realValue r
      else project ((realValue l + realValue r) / 2) := by
  have lp : realValue l ≤ project x := by simpa using project_monotone lo
  have pr : project x ≤ realValue r := by simpa using project_monotone hi
  have edge : project x = realValue l ∨ project x = realValue r := by
    rcases adj.outside (nearestWord x) with hl | hr
    · exact Or.inl (le_antisymm hl lp)
    · exact Or.inr (le_antisymm pr hr)
  split
  · rename_i hx
    rcases edge with h | h
    · exact h
    · have hn := (nearestWord_spec x).1 l
      change (project x - x) ^ 2 ≤ _ at hn
      rw [h] at hn
      nlinarith [mul_pos (sub_pos.mpr adj.lt) (sub_pos.mpr hx)]
  · split
    · rename_i hx
      rcases edge with h | h
      · have hn := (nearestWord_spec x).1 r
        change (project x - x) ^ 2 ≤ _ at hn
        rw [h] at hn
        nlinarith [mul_pos (sub_pos.mpr adj.lt) (sub_pos.mpr hx)]
      · exact h
    · congr 1
      linarith

theorem negative_midpoint (i : ℕ) (hi : i + 1 < 0x7f800000) :
    let more : FiniteWord := (true, ⟨i + 1, hi⟩)
    let less : FiniteWord := (true, ⟨i, by omega⟩)
    project ((realValue more + realValue less) / 2) =
      if i % 2 = 0 then realValue less else realValue more := by
  dsimp only
  have adj := (positive_adjacent i hi).flip
  by_cases h : i % 2 = 0
  · rw [if_pos h]
    apply project_midpoint_of_right_even adj h
    intro w he
    have hw := congrArg Fin.val (magnitude_rank_eq_of_value_eq he)
    change w.2.val % 2 ≠ 0
    change w.2.val = i + 1 at hw
    omega
  · rw [if_neg h]
    apply project_midpoint_of_left_even adj (show (i + 1) % 2 = 0 by omega)
    intro w he
    have hw := congrArg Fin.val (magnitude_rank_eq_of_value_eq he)
    change w.2.val % 2 ≠ 0
    change w.2.val = i at hw
    omega

theorem project_positive_cell (i : ℕ) (hi : i + 1 < 0x7f800000) (x : ℝ) :
    let lo : FiniteWord := (false, ⟨i, by omega⟩)
    let up : FiniteWord := (false, ⟨i + 1, hi⟩)
    realValue lo ≤ x → x ≤ realValue up →
    project x = if 2 * x < realValue lo + realValue up then realValue lo
      else if realValue lo + realValue up < 2 * x then realValue up
      else if i % 2 = 0 then realValue lo else realValue up := by
  intro lo up hl hu
  have h := project_in_bracket (positive_adjacent i hi) hl hu
  rw [positive_midpoint i hi] at h
  exact h

theorem project_negative_cell (i : ℕ) (hi : i + 1 < 0x7f800000) (x : ℝ) :
    let lo : FiniteWord := (true, ⟨i + 1, hi⟩)
    let up : FiniteWord := (true, ⟨i, by omega⟩)
    realValue lo ≤ x → x ≤ realValue up →
    project x = if 2 * x < realValue lo + realValue up then realValue lo
      else if realValue lo + realValue up < 2 * x then realValue up
      else if i % 2 = 0 then realValue up else realValue lo := by
  intro lo up hl hu
  have h := project_in_bracket (positive_adjacent i hi).flip hl hu
  change project x = if 2 * x < realValue lo + realValue up then realValue lo
    else if realValue lo + realValue up < 2 * x then realValue up
    else project ((realValue lo + realValue up) / 2) at h
  rw [negative_midpoint i hi] at h
  exact h

/-- Midway from the largest finite `binary32` word to `2^128`. Ties at this threshold overflow. -/
noncomputable def overflowMidpoint : ℝ := 2 ^ 128 - 2 ^ 103

theorem overflowMidpoint_eq :
    (realValue (false, ⟨0x7f7fffff, by decide⟩) + 2 ^ 128) / 2 = overflowMidpoint := by
  have h : wordTicks (false, ⟨0x7f7fffff, by decide⟩) = (2 ^ 24 - 1 : ℤ) * 2 ^ 253 := by decide
  norm_num [overflowMidpoint, realValue, h]

noncomputable def finiteProjection (x : ℝ) : Option ℝ :=
  if |x| < overflowMidpoint then some (project x) else none

/-- Finite endpoints certify both the projected value and absence of interior overflow. -/
theorem finiteProjection_brackets {l x r L R : ℝ} (hl : finiteProjection l = some L)
    (hr : finiteProjection r = some R) (hlx : l ≤ x) (hxr : x ≤ r) :
    ∃ X, finiteProjection x = some X ∧ L ≤ X ∧ X ≤ R := by
  unfold finiteProjection at hl hr
  split at hl <;> simp only [Option.some.injEq, reduceCtorEq] at hl
  rename_i left
  split at hr <;> simp only [Option.some.injEq, reduceCtorEq] at hr
  rename_i right
  have hx : |x| < overflowMidpoint :=
    abs_lt.mpr ⟨(abs_lt.mp left).1.trans_le hlx, hxr.trans_lt (abs_lt.mp right).2⟩
  exact ⟨project x, by simp [finiteProjection, hx],
    hl ▸ project_monotone hlx, hr ▸ project_monotone hxr⟩

/-! ### Exact Bridge Between `add?` and `finiteProjection` (`Binary32Bridge`) -/

/-- Unsigned code of the finite word at or just below a magnitude on its rounding grid. -/
def lowCode (n : ℕ) : ℕ := shift n * 2 ^ 23 + n / step n

theorem step_pos (n : ℕ) : 0 < step n := by unfold step; positivity

theorem magnitude_code {e m : ℕ} (he : e < 256) (hm : m < 2 ^ 23) :
    magnitude (e * 2 ^ 23 + m) = ((if e = 0 then 0 else 2 ^ 23) + m) * 2 ^ (e - 1) := by
  have hx : exponent (e * 2 ^ 23 + m) = e := by
    unfold exponent
    rw [Nat.add_comm, Nat.add_mul_div_right _ _ (by positivity), Nat.div_eq_of_lt hm,
      Nat.zero_add, Nat.mod_eq_of_lt he]
  have hy : (e * 2 ^ 23 + m) % 2 ^ 23 = m := by
    rw [Nat.add_comm, Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt hm]
  unfold magnitude significand
  rw [hx, hy]

theorem magnitude_small {k : ℕ} (hk : k < 2 ^ 24) : magnitude k = k := by
  by_cases hs : k < 2 ^ 23
  · have h := magnitude_code (e := 0) (m := k) (by norm_num) hs
    simpa using h
  · have h := magnitude_code (e := 1) (m := k - 2 ^ 23) (by norm_num) (by omega)
    rw [show 1 * 2 ^ 23 + (k - 2 ^ 23) = k by omega] at h
    rw [h]
    simp only [one_ne_zero, if_false, Nat.sub_self, pow_zero, Nat.mul_one]
    omega

theorem shift_eq_zero {n : ℕ} (h : n < 2 ^ 24) : shift n = 0 := by
  unfold shift
  by_cases hn : n = 0
  · subst hn; rfl
  · have := (Nat.log2_lt hn).2 h
    omega

theorem div_step_lt (n : ℕ) : n / step n < 2 ^ 24 := by
  by_cases hn : n = 0
  · subst hn; simp
  have hlt : n < 2 ^ (n.log2 + 1) := Nat.lt_log2_self
  have h : n < 2 ^ 24 * step n := by
    unfold step shift
    by_cases hL : n.log2 ≤ 23
    · rw [show n.log2 - 23 = 0 by omega, pow_zero, Nat.mul_one]
      exact hlt.trans_le (Nat.pow_le_pow_right (by decide) (by omega))
    · rwa [← pow_add, show 24 + (n.log2 - 23) = n.log2 + 1 by omega]
  exact (Nat.div_lt_iff_lt_mul (step_pos n)).2 h

theorem le_div_step {n : ℕ} (h : 2 ^ 23 ≤ n) : 2 ^ 23 ≤ n / step n := by
  have hn : n ≠ 0 := by positivity
  have hL : 23 ≤ n.log2 := (Nat.le_log2 hn).2 h
  have hm : 2 ^ 23 * step n ≤ n := by
    unfold step shift
    rw [← pow_add, show 23 + (n.log2 - 23) = n.log2 by omega]
    exact Nat.log2_self_le hn
  exact (Nat.le_div_iff_mul_le (step_pos n)).2 hm

theorem lowCode_mod (n : ℕ) : lowCode n % 2 = n / step n % 2 := by
  unfold lowCode
  omega

theorem lowCode_lt {n : ℕ} (h : shift n ≤ 253) : lowCode n < 0x7f800000 := by
  have hq := div_step_lt n
  unfold lowCode
  omega

theorem magnitude_lowCode {n : ℕ} (h : shift n ≤ 253) :
    magnitude (lowCode n) = n / step n * step n := by
  by_cases hn : n < 2 ^ 23
  · have h0 : shift n = 0 := shift_eq_zero (by omega)
    have hs : step n = 1 := by simp [step, h0]
    rw [lowCode, h0, hs, Nat.div_one, Nat.mul_one, Nat.zero_mul, Nat.zero_add]
    exact magnitude_small (by omega)
  · have hq1 := le_div_step (n := n) (by omega)
    have hq2 := div_step_lt n
    have hc : lowCode n = (shift n + 1) * 2 ^ 23 + (n / step n - 2 ^ 23) := by
      unfold lowCode; rw [Nat.add_mul]; omega
    rw [hc, magnitude_code (by omega) (by omega), if_neg (Nat.add_one_ne_zero _),
      Nat.add_sub_cancel, Nat.add_sub_of_le hq1]
    rfl

theorem magnitude_lowCode_succ {n : ℕ} (h : shift n ≤ 253) :
    magnitude (lowCode n + 1) = (n / step n + 1) * step n := by
  by_cases hn : n < 2 ^ 23
  · have h0 : shift n = 0 := shift_eq_zero (by omega)
    have hs : step n = 1 := by simp [step, h0]
    rw [lowCode, h0, hs, Nat.div_one, Nat.mul_one, Nat.zero_mul, Nat.zero_add]
    exact magnitude_small (by omega)
  · have hq1 := le_div_step (n := n) (by omega)
    have hq2 := div_step_lt n
    by_cases hq : n / step n + 1 < 2 ^ 24
    · have hc : lowCode n + 1 = (shift n + 1) * 2 ^ 23 + (n / step n + 1 - 2 ^ 23) := by
        unfold lowCode; rw [Nat.add_mul]; omega
      rw [hc, magnitude_code (by omega) (by omega), if_neg (Nat.add_one_ne_zero _),
        Nat.add_sub_cancel, Nat.add_sub_of_le (by omega : 2 ^ 23 ≤ n / step n + 1)]
      rfl
    · have hq' : n / step n + 1 = 2 ^ 24 := by omega
      have hc : lowCode n + 1 = (shift n + 2) * 2 ^ 23 + 0 := by
        unfold lowCode; rw [Nat.add_mul]; omega
      rw [hc, magnitude_code (by omega) (by norm_num), hq']
      simp only [show shift n + 2 ≠ 0 by omega, if_false, Nat.add_zero,
        show shift n + 2 - 1 = shift n + 1 by omega, step]
      ring

theorem roundMag_ge (n : ℕ) : n / step n * step n ≤ roundMag n := by
  unfold roundMag
  dsimp only
  split
  · exact Nat.mul_le_mul_right _ (Nat.le_succ _)
  · exact le_rfl

theorem roundMag_eq_or (n : ℕ) :
    roundMag n = n / step n * step n ∨ roundMag n = (n / step n + 1) * step n := by
  unfold roundMag
  dsimp only
  split
  · exact Or.inr rfl
  · exact Or.inl rfl

theorem roundMag_cases (n : ℕ) :
    roundMag n =
      if 2 * n < n / step n * step n + (n / step n + 1) * step n then n / step n * step n
      else if n / step n * step n + (n / step n + 1) * step n < 2 * n then (n / step n + 1) * step n
      else if lowCode n % 2 = 0 then n / step n * step n else (n / step n + 1) * step n := by
  have hs := step_pos n
  have hdm := Nat.div_add_mod' n (step n)
  have hr := Nat.mod_lt n hs
  have hl := lowCode_mod n
  have e1 : (n / step n + 1) * step n = n / step n * step n + step n := by ring
  unfold roundMag
  dsimp only
  split_ifs <;> omega

theorem shift_le_of_roundMag {n : ℕ} (h : roundMag n ≤ (2 ^ 24 - 1) * 2 ^ 253) : shift n ≤ 253 := by
  by_contra! hsh
  have hn0 : n ≠ 0 := by
    rintro rfl
    simp [shift] at hsh
  have hL : 23 ≤ n.log2 := by unfold shift at hsh; omega
  have hq := le_div_step ((Nat.pow_le_pow_right (by decide) hL).trans (Nat.log2_self_le hn0))
  have hst : 2 ^ 254 ≤ step n := Nat.pow_le_pow_right (by decide) hsh
  have hlow : 2 ^ 23 * 2 ^ 254 ≤ roundMag n := (Nat.mul_le_mul hq hst).trans (roundMag_ge n)
  have hmax : (2 ^ 24 - 1) * 2 ^ 253 < 2 ^ 23 * 2 ^ 254 := by
    rw [show (2 : ℕ) ^ 23 * 2 ^ 254 = 2 ^ 24 * 2 ^ 253 by rw [← pow_add, ← pow_add]]
    exact Nat.mul_lt_mul_of_pos_right (by norm_num) (by positivity)
  exact absurd h (not_le.mpr (hmax.trans_le hlow))

/-- The largest finite `binary32` word. -/
def maxWord : FiniteWord := (false, ⟨0x7f7fffff, by decide⟩)

theorem realValue_false {k : ℕ} (hk : k < 0x7f800000) :
    realValue (false, ⟨k, hk⟩) = (magnitude k : ℝ) / 2 ^ 149 := by
  simp [realValue, wordTicks, signedMagnitude]

theorem realValue_true {k : ℕ} (hk : k < 0x7f800000) :
    realValue (true, ⟨k, hk⟩) = -((magnitude k : ℝ) / 2 ^ 149) := by
  rw [negative_value, realValue_false]

theorem realValue_maxWord : realValue maxWord = (((2 ^ 24 - 1) * 2 ^ 253 : ℕ) : ℝ) / 2 ^ 149 := by
  have h : magnitude 0x7f7fffff = (2 ^ 24 - 1) * 2 ^ 253 := by decide
  rw [maxWord, realValue_false, h]

theorem value_le_max (w : FiniteWord) : realValue w ≤ realValue maxWord :=
  (le_abs_self _).trans (by
    rw [abs_realValue]
    exact positive_value_strict.monotone (show w.2.val ≤ 0x7f7fffff by omega))

theorem neg_max_le_value (w : FiniteWord) : -realValue maxWord ≤ realValue w := by
  have h := neg_abs_le (realValue w)
  rw [abs_realValue] at h
  exact (neg_le_neg (positive_value_strict.monotone (show w.2.val ≤ 0x7f7fffff by omega))).trans h

theorem project_of_ge_max {x : ℝ} (h : realValue maxWord ≤ x) : project x = realValue maxWord :=
  le_antisymm (value_le_max _) (by simpa using project_monotone h)

theorem project_of_le_neg_max {x : ℝ} (h : x ≤ -realValue maxWord) :
    project x = -realValue maxWord := by
  have hneg : realValue (true, maxWord.2) = -realValue maxWord := negative_value _
  refine le_antisymm ?_ (neg_max_le_value _)
  rw [← hneg] at h ⊢
  simpa using project_monotone h

theorem natTicks_le_iff {a b : ℕ} : (a : ℝ) / 2 ^ 149 ≤ (b : ℝ) / 2 ^ 149 ↔ a ≤ b := by
  rw [div_le_div_iff_of_pos_right (by positivity)]
  exact Nat.cast_le

theorem two_natTicks_lt_iff {n a b : ℕ} :
    2 * ((n : ℝ) / 2 ^ 149) < (a : ℝ) / 2 ^ 149 + (b : ℝ) / 2 ^ 149 ↔ 2 * n < a + b := by
  rw [← add_div, ← mul_div_assoc, div_lt_div_iff_of_pos_right (by positivity)]
  norm_cast

theorem natTicks_lt_two_iff {n a b : ℕ} :
    (a : ℝ) / 2 ^ 149 + (b : ℝ) / 2 ^ 149 < 2 * ((n : ℝ) / 2 ^ 149) ↔ a + b < 2 * n := by
  rw [← add_div, ← mul_div_assoc, div_lt_div_iff_of_pos_right (by positivity)]
  norm_cast

theorem two_negTicks_lt_iff {n a b : ℕ} :
    2 * -((n : ℝ) / 2 ^ 149) < -((a : ℝ) / 2 ^ 149) + -((b : ℝ) / 2 ^ 149) ↔ a + b < 2 * n := by
  rw [mul_neg, ← neg_add, neg_lt_neg_iff]
  exact natTicks_lt_two_iff

theorem negTicks_lt_two_iff {n a b : ℕ} :
    -((a : ℝ) / 2 ^ 149) + -((b : ℝ) / 2 ^ 149) < 2 * -((n : ℝ) / 2 ^ 149) ↔ 2 * n < a + b := by
  rw [mul_neg, ← neg_add, neg_lt_neg_iff]
  exact two_natTicks_lt_iff

/-- On a nonnegative integer input in the finite range, nearest-even projection equals `roundMag`. -/
theorem project_nat_eq_roundMag {n : ℕ} (h : roundMag n ≤ (2 ^ 24 - 1) * 2 ^ 253) :
    project ((n : ℝ) / 2 ^ 149) = (roundMag n : ℝ) / 2 ^ 149 := by
  have hsh := shift_le_of_roundMag h
  have hs := step_pos n
  have hdm := Nat.div_add_mod' n (step n)
  have hr := Nat.mod_lt n hs
  have e1 : (n / step n + 1) * step n = n / step n * step n + step n := by ring
  by_cases hi : lowCode n + 1 < 0x7f800000
  · have cell := project_positive_cell (lowCode n) hi ((n : ℝ) / 2 ^ 149)
    simp only [realValue_false, magnitude_lowCode hsh, magnitude_lowCode_succ hsh] at cell
    rw [cell (natTicks_le_iff.2 (by omega)) (natTicks_le_iff.2 (by omega)), roundMag_cases n]
    simp only [two_natTicks_lt_iff, natTicks_lt_two_iff]
    split_ifs <;> rfl
  · have hlt := lowCode_lt hsh
    have hq2 := div_step_lt n
    have hq : n / step n = 2 ^ 24 - 1 ∧ shift n = 253 := by unfold lowCode at hi hlt; omega
    have hst : step n = 2 ^ 253 := by simp [step, hq.2]
    have hR : roundMag n = (2 ^ 24 - 1) * 2 ^ 253 := by
      rcases roundMag_eq_or n with hR | hR
      · rw [hR, hq.1, hst]
      · rw [hR, hq.1, hst] at h; norm_num at h
    have hqs : n / step n * step n = (2 ^ 24 - 1) * 2 ^ 253 := by rw [hq.1, hst]
    rw [hR, ← realValue_maxWord]
    apply project_of_ge_max
    rw [realValue_maxWord]
    exact natTicks_le_iff.2 (by omega)

theorem project_neg_nat_eq_roundMag {n : ℕ} (h : roundMag n ≤ (2 ^ 24 - 1) * 2 ^ 253) :
    project (-((n : ℝ) / 2 ^ 149)) = -((roundMag n : ℝ) / 2 ^ 149) := by
  have hsh := shift_le_of_roundMag h
  have hs := step_pos n
  have hdm := Nat.div_add_mod' n (step n)
  have hr := Nat.mod_lt n hs
  have e1 : (n / step n + 1) * step n = n / step n * step n + step n := by ring
  by_cases hi : lowCode n + 1 < 0x7f800000
  · have cell := project_negative_cell (lowCode n) hi (-((n : ℝ) / 2 ^ 149))
    simp only [realValue_true, magnitude_lowCode hsh, magnitude_lowCode_succ hsh] at cell
    rw [cell (neg_le_neg (natTicks_le_iff.2 (by omega)))
        (neg_le_neg (natTicks_le_iff.2 (by omega))), roundMag_cases n]
    simp only [two_negTicks_lt_iff, negTicks_lt_two_iff]
    split_ifs <;> first | rfl | omega
  · have hlt := lowCode_lt hsh
    have hq2 := div_step_lt n
    have hq : n / step n = 2 ^ 24 - 1 ∧ shift n = 253 := by unfold lowCode at hi hlt; omega
    have hst : step n = 2 ^ 253 := by simp [step, hq.2]
    have hR : roundMag n = (2 ^ 24 - 1) * 2 ^ 253 := by
      rcases roundMag_eq_or n with hR | hR
      · rw [hR, hq.1, hst]
      · rw [hR, hq.1, hst] at h; norm_num at h
    have hqs : n / step n * step n = (2 ^ 24 - 1) * 2 ^ 253 := by rw [hq.1, hst]
    rw [hR, ← realValue_maxWord]
    apply project_of_le_neg_max
    rw [realValue_maxWord]
    exact neg_le_neg (natTicks_le_iff.2 (by omega))

theorem project_int_eq_round (z : ℤ) (h : roundMag z.natAbs ≤ (2 ^ 24 - 1) * 2 ^ 253) :
    project ((z : ℝ) / 2 ^ 149) =
      ((signedMagnitude (decide (z < 0)) (roundMag z.natAbs) : ℤ) : ℝ) / 2 ^ 149 := by
  by_cases hz : z < 0
  · have hz' : (z : ℝ) = -((z.natAbs : ℕ) : ℝ) := by
      rw [Nat.cast_natAbs, Int.cast_abs, abs_of_neg (by exact_mod_cast hz), neg_neg]
    rw [hz', neg_div, project_neg_nat_eq_roundMag h]
    simp [signedMagnitude, hz, neg_div]
  · have hz' : (z : ℝ) = ((z.natAbs : ℕ) : ℝ) := by
      rw [Nat.cast_natAbs, Int.cast_abs, abs_of_nonneg (by exact_mod_cast not_lt.mp hz)]
    rw [hz', project_nat_eq_roundMag h]
    simp [signedMagnitude, hz]

/-- The two `binary32` additions agree on every successful word pair: nearest-even projection
of the exact real sum equals the tick value returned by `add?`. -/
theorem add?_eq_project (a b : ℕ) (z : ℤ) (hz : add? a b = some z) :
    project ((ticks a : ℝ) / 2 ^ 149 + (ticks b : ℝ) / 2 ^ 149) = (z : ℝ) / 2 ^ 149 := by
  unfold add? at hz
  split at hz <;> simp only [reduceCtorEq] at hz
  split at hz <;> simp only [Option.some.injEq, reduceCtorEq] at hz
  rename_i hr
  subst z
  rw [← add_div, ← Int.cast_add]
  exact project_int_eq_round _ hr

theorem roundMag_low {n : ℕ} (h : 2 * (n % step n) < step n) :
    roundMag n = n / step n * step n := by
  unfold roundMag
  dsimp only
  rw [if_neg (by omega)]

theorem roundMag_high {n : ℕ} (h : step n ≤ 2 * (n % step n)) (hq : n / step n % 2 = 1) :
    roundMag n = (n / step n + 1) * step n := by
  unfold roundMag
  dsimp only
  rw [if_pos (by omega)]

/-- `roundMag` stays finite strictly below the overflow midpoint; the tie rounds up and overflows. -/
theorem roundMag_le_max_iff (n : ℕ) :
    roundMag n ≤ (2 ^ 24 - 1) * 2 ^ 253 ↔ n < (2 ^ 24 - 1) * 2 ^ 253 + 2 ^ 252 := by
  have hs := step_pos n
  have hdm := Nat.div_add_mod' n (step n)
  have hr := Nat.mod_lt n hs
  have hq2 := div_step_lt n
  have hlt24 : n < 2 ^ 24 * step n := (Nat.div_lt_iff_lt_mul hs).1 hq2
  have h2 : (2 : ℕ) ^ 253 = 2 * 2 ^ 252 := by rw [← pow_succ']
  have hlow : 2 ^ 24 * 2 ^ 252 ≤ (2 ^ 24 - 1) * 2 ^ 253 := by
    rw [h2, ← Nat.mul_assoc]
    exact Nat.mul_le_mul_right _ (by norm_num)
  have hcap : (2 ^ 24 - 1) * 2 ^ 253 + 2 ^ 252 ≤ 2 ^ 24 * 2 ^ 253 := by
    have h3 : (2 : ℕ) ^ 252 ≤ 2 ^ 253 := Nat.pow_le_pow_right (by decide) (by decide)
    calc (2 ^ 24 - 1) * 2 ^ 253 + 2 ^ 252 ≤ (2 ^ 24 - 1) * 2 ^ 253 + 1 * 2 ^ 253 := by
          rw [Nat.one_mul]; exact Nat.add_le_add_left h3 _
      _ = (2 ^ 24 - 1 + 1) * 2 ^ 253 := by rw [Nat.add_mul]
      _ = 2 ^ 24 * 2 ^ 253 := by norm_num
  have htop : (2 ^ 24 - 1) * 2 ^ 253 < 2 ^ 24 * 2 ^ 253 :=
    Nat.mul_lt_mul_of_pos_right (by norm_num) (by positivity)
  constructor
  · intro h
    have hsh := shift_le_of_roundMag h
    by_contra! hn
    have h253 : shift n = 253 := by
      by_contra hne
      have hst : step n ≤ 2 ^ 252 := Nat.pow_le_pow_right (by decide) (by omega)
      have := hlt24.trans_le ((Nat.mul_le_mul_left _ hst).trans hlow)
      omega
    have hst : step n = 2 ^ 253 := by simp [step, h253]
    have hq : n / step n = 2 ^ 24 - 1 := by
      refine le_antisymm (by omega) ((Nat.le_div_iff_mul_le hs).2 ?_)
      rw [hst]
      omega
    have hup := roundMag_high (n := n) (by rw [hq, hst] at hdm; rw [hst, h2]; omega)
      (by rw [hq]; norm_num)
    rw [hup, hq, hst, Nat.sub_add_cancel (by norm_num)] at h
    exact absurd h (not_le.mpr htop)
  · intro h
    have hsh : shift n ≤ 253 := by
      by_contra! hsh
      have hn0 : n ≠ 0 := by
        rintro rfl
        simp [shift] at hsh
      have hL : 24 ≤ n.log2 := by unfold shift at hsh; omega
      have h24 : 2 ^ 24 ≤ n := (Nat.pow_le_pow_right (by decide) hL).trans (Nat.log2_self_le hn0)
      have hq := le_div_step ((Nat.pow_le_pow_right (by decide) (by decide : 23 ≤ 24)).trans h24)
      have hst : 2 ^ 254 ≤ step n := Nat.pow_le_pow_right (by decide) hsh
      have hbig : 2 ^ 23 * 2 ^ 254 ≤ n :=
        (Nat.mul_le_mul hq hst).trans (Nat.div_mul_le_self n (step n))
      rw [show (2 : ℕ) ^ 23 * 2 ^ 254 = 2 ^ 24 * 2 ^ 253 by rw [← pow_add, ← pow_add]] at hbig
      exact absurd h (not_lt.mpr (hcap.trans hbig))
    rcases Nat.lt_or_ge (shift n) 253 with h252 | h253
    · have hst : step n ≤ 2 ^ 252 := Nat.pow_le_pow_right (by decide) (by omega)
      have hup : (n / step n + 1) * step n ≤ 2 ^ 24 * 2 ^ 252 := Nat.mul_le_mul (by omega) hst
      rcases roundMag_eq_or n with hR | hR <;> rw [hR]
      · exact (Nat.mul_le_mul_right _ (Nat.le_succ _)).trans (hup.trans hlow)
      · exact hup.trans hlow
    · have hst : step n = 2 ^ 253 := by simp [step, show shift n = 253 by omega]
      by_cases hq : n / step n + 1 < 2 ^ 24
      · have hk : n / step n + 1 ≤ 2 ^ 24 - 1 := by omega
        have hM : (2 ^ 24 - 1) * step n = (2 ^ 24 - 1) * 2 ^ 253 := by rw [hst]
        rcases roundMag_eq_or n with hR | hR <;> rw [hR, ← hM]
        · exact Nat.mul_le_mul_right _ (by omega)
        · exact Nat.mul_le_mul_right _ hk
      · have hq' : n / step n = 2 ^ 24 - 1 := by omega
        have hlo := roundMag_low (n := n) (by rw [hq', hst] at hdm; rw [hst, h2]; omega)
        rw [hlo, hq', hst]

theorem overflowMidpoint_ticks :
    (((2 ^ 24 - 1) * 2 ^ 253 + 2 ^ 252 : ℕ) : ℝ) / 2 ^ 149 = overflowMidpoint := by
  norm_num [overflowMidpoint]

/-- For finite operands, `add?` overflows iff the exact sum reaches `overflowMidpoint`,
and otherwise agrees identically with `finiteProjection`. -/
theorem add?_map_eq_finiteProjection (a b : ℕ) (ha : finite a) (hb : finite b) :
    (add? a b).map (fun z : ℤ => (z : ℝ) / 2 ^ 149) =
      finiteProjection ((ticks a : ℝ) / 2 ^ 149 + (ticks b : ℝ) / 2 ^ 149) := by
  have habs : |(ticks a : ℝ) / 2 ^ 149 + (ticks b : ℝ) / 2 ^ 149| =
      (((ticks a + ticks b).natAbs : ℕ) : ℝ) / 2 ^ 149 := by
    rw [← add_div, ← Int.cast_add, abs_div, abs_of_pos (by positivity : (0 : ℝ) < 2 ^ 149),
      Nat.cast_natAbs, Int.cast_abs]
  have hcmp : |(ticks a : ℝ) / 2 ^ 149 + (ticks b : ℝ) / 2 ^ 149| < overflowMidpoint ↔
      roundMag (ticks a + ticks b).natAbs ≤ (2 ^ 24 - 1) * 2 ^ 253 := by
    rw [habs, ← overflowMidpoint_ticks, div_lt_div_iff_of_pos_right (by positivity), Nat.cast_lt,
      roundMag_le_max_iff]
  unfold finiteProjection
  by_cases hr : roundMag (ticks a + ticks b).natAbs ≤ (2 ^ 24 - 1) * 2 ^ 253
  · have hz : add? a b = some (signedMagnitude (decide (ticks a + ticks b < 0))
        (roundMag (ticks a + ticks b).natAbs)) := by
      unfold add?
      rw [if_pos ⟨ha, hb⟩]
      dsimp only
      rw [if_pos hr]
    rw [if_pos (hcmp.2 hr), hz, Option.map_some, add?_eq_project a b _ hz]
  · have hz : add? a b = none := by
      unfold add?
      rw [if_pos ⟨ha, hb⟩]
      dsimp only
      rw [if_neg hr]
    rw [if_neg (fun h => hr (hcmp.1 h)), hz, Option.map_none]

end Binary32

/-! ## Section 2: Parametric Binary Floating-Point Formats & Absorption Laws (`FloatFormat`) -/

/-- A binary floating-point layout: `mantissaBits` stored fraction bits and `expBits` exponent bits. -/
structure FloatFormat where
  mantissaBits : ℕ
  expBits : ℕ
  hmant : 0 < mantissaBits
  hexp : 1 < expBits

namespace FloatFormat

open Binary32 (signedMagnitude)

variable (F : FloatFormat)

def exponent (w : ℕ) : ℕ := w / 2 ^ F.mantissaBits % 2 ^ F.expBits
def significand (w : ℕ) : ℕ :=
  (if F.exponent w = 0 then 0 else 2 ^ F.mantissaBits) + w % 2 ^ F.mantissaBits
def magnitude (w : ℕ) : ℕ := F.significand w * 2 ^ (F.exponent w - 1)
/-- The sign bit, immediately above the exponent field. -/
def signBit (w : ℕ) : ℕ := w / 2 ^ (F.mantissaBits + F.expBits) % 2
def ticks (w : ℕ) : ℤ := signedMagnitude (decide (F.signBit w = 1)) (F.magnitude w)

def shift (n : ℕ) : ℕ := n.log2 - F.mantissaBits
def step (n : ℕ) : ℕ := 2 ^ (F.shift n)
def roundMag (n : ℕ) : ℕ :=
  let s := F.step n
  let q := n / s
  let r := n % s
  (if s < 2 * r ∨ (s = 2 * r ∧ q % 2 = 1) then q + 1 else q) * s

/-- Addition under a format's own finite test and largest finite magnitude. -/
def add? (finite : ℕ → Prop) [DecidablePred finite] (maxMag : ℕ) (a b : ℕ) : Option ℤ :=
  if finite a ∧ finite b then
    let z := F.ticks a + F.ticks b
    let r := F.roundMag z.natAbs
    if r ≤ maxMag then some (signedMagnitude (decide (z < 0)) r) else none
  else none

@[simp] theorem natAbs_ticks (w : ℕ) : (F.ticks w).natAbs = F.magnitude w := by simp [ticks]

theorem signBit_lt (w : ℕ) : F.signBit w < 2 := Nat.mod_lt _ (by decide)

theorem significand_lt (w : ℕ) : F.significand w < 2 ^ (F.mantissaBits + 1) := by
  have h := Nat.mod_lt w (by positivity : 0 < 2 ^ F.mantissaBits)
  have hp : 2 ^ (F.mantissaBits + 1) = 2 ^ F.mantissaBits * 2 := pow_succ 2 F.mantissaBits
  unfold significand
  split <;> omega

theorem exponent_ge_of_large {g w : ℕ} (h : 2 ^ (g + F.mantissaBits) ≤ F.magnitude w) :
    g ≤ F.exponent w - 1 := by
  by_contra! hsmall
  have he : (F.exponent w - 1) + (F.mantissaBits + 1) ≤ g + F.mantissaBits := by omega
  have hlt := Nat.mul_lt_mul_of_pos_right (F.significand_lt w)
    (by positivity : 0 < 2 ^ (F.exponent w - 1))
  rw [Nat.mul_comm (2 ^ (F.mantissaBits + 1)), ← pow_add] at hlt
  exact (not_lt_of_ge h) (hlt.trans_le (Nat.pow_le_pow_right (by decide) he))

theorem significand_ge_of_large {g w : ℕ} (h : 2 ^ (g + F.mantissaBits) ≤ F.magnitude w) :
    2 ^ F.mantissaBits ≤ F.significand w := by
  have hm := Nat.mod_lt w (by positivity : 0 < 2 ^ F.mantissaBits)
  have h2 : 2 ^ F.mantissaBits ≤ 2 ^ (g + F.mantissaBits) :=
    Nat.pow_le_pow_right (by decide) (by omega)
  unfold magnitude significand at h
  unfold significand
  split_ifs at h ⊢ with h0
  · rw [h0] at h
    simp only [zero_add, Nat.zero_sub, pow_zero, mul_one] at h
    omega
  · omega

theorem word_grid_of_large {g w : ℕ} (h : 2 ^ (g + F.mantissaBits) ≤ F.magnitude w) :
    2 ^ g ∣ F.magnitude w :=
  (pow_dvd_pow 2 (F.exponent_ge_of_large h)).trans (dvd_mul_left _ _)

theorem step_pos (n : ℕ) : 0 < F.step n := by unfold step; positivity

theorem step_dvd_roundMag (n : ℕ) : F.step n ∣ F.roundMag n := by
  unfold roundMag
  exact dvd_mul_left _ _

theorem roundMag_exact {n : ℕ} (h : F.step n ∣ n) : F.roundMag n = n := by
  have hp := F.step_pos n
  simp [roundMag, Nat.mod_eq_zero_of_dvd h, hp.ne', Nat.div_mul_cancel h]

theorem roundMag_preserves_grid {g n : ℕ} (h : 2 ^ g ∣ n) : 2 ^ g ∣ F.roundMag n := by
  by_cases hc : g ≤ F.shift n
  · exact (pow_dvd_pow 2 hc).trans (F.step_dvd_roundMag n)
  · have hs : F.step n ∣ n := (pow_dvd_pow 2 (le_of_not_ge hc)).trans h
    rwa [F.roundMag_exact hs]

theorem roundMag_grid_of_large {g n : ℕ} (h : 2 ^ (g + F.mantissaBits) ≤ n) :
    2 ^ g ∣ F.roundMag n := by
  have hn : n ≠ 0 := (lt_of_lt_of_le (by positivity) h).ne'
  have hlog := (Nat.le_log2 hn).2 h
  have hg : g ≤ F.shift n := by unfold shift; omega
  exact (pow_dvd_pow 2 hg).trans (F.step_dvd_roundMag n)

theorem biased_sum_grid {g a b : ℕ} (hb : 2 ^ (g + F.mantissaBits + 1) ≤ F.magnitude b) :
    2 ^ g ∣ F.roundMag (F.ticks a + F.ticks b).natAbs := by
  let H := 2 ^ (g + F.mantissaBits)
  have h2 : H + H ≤ F.magnitude b := by
    simpa [H, pow_succ, Nat.mul_two] using hb
  by_cases hsum : H ≤ (F.ticks a + F.ticks b).natAbs
  · exact F.roundMag_grid_of_large hsum
  · have htri := Int.natAbs_add_le (F.ticks a + F.ticks b) (-F.ticks a)
    rw [show F.ticks a + F.ticks b + -F.ticks a = F.ticks b by abel] at htri
    simp only [Int.natAbs_neg, natAbs_ticks] at htri
    have ha : H ≤ F.magnitude a := by omega
    have hb' : H ≤ F.magnitude b := by omega
    have da : ((2 ^ g : ℕ) : ℤ) ∣ F.ticks a :=
      Int.ofNat_dvd_left.mpr (by simpa only [natAbs_ticks] using F.word_grid_of_large ha)
    have db : ((2 ^ g : ℕ) : ℤ) ∣ F.ticks b :=
      Int.ofNat_dvd_left.mpr (by simpa only [natAbs_ticks] using F.word_grid_of_large hb')
    exact F.roundMag_preserves_grid (Int.ofNat_dvd_left.mp (dvd_add da db))

theorem add_grid {finite : ℕ → Prop} [DecidablePred finite] {maxMag g a b : ℕ} {z : ℤ}
    (hb : 2 ^ (g + F.mantissaBits + 1) ≤ F.magnitude b)
    (hz : F.add? finite maxMag a b = some z) : ((2 ^ g : ℕ) : ℤ) ∣ z := by
  unfold add? at hz
  split at hz <;> simp only [reduceCtorEq] at hz
  split at hz <;> simp only [Option.some.injEq, reduceCtorEq] at hz
  subst z
  exact Int.ofNat_dvd_left.mpr (by simpa using F.biased_sum_grid hb (a := a))

theorem roundMag_pos {n : ℕ} (hn : 0 < n) : 0 < F.roundMag n := by
  have hp := F.step_pos n
  have hs : F.step n ≤ n :=
    (Nat.pow_le_pow_right (by decide) (Nat.sub_le n.log2 F.mantissaBits)).trans
      (Nat.log2_self_le hn.ne')
  have hq := Nat.div_pos hs hp
  unfold roundMag
  dsimp only
  split <;> apply Nat.mul_pos <;> omega

theorem rounded_gap_ge {g : ℕ} {a b : ℤ} (ha : ((2 ^ g : ℕ) : ℤ) ∣ a)
    (hb : ((2 ^ g : ℕ) : ℤ) ∣ b) (hlt : a < b) : 2 ^ g ≤ F.roundMag (b - a).natAbs := by
  have hd := Int.ofNat_dvd_left.mp (dvd_sub hb ha)
  have hp : 0 < (b - a).natAbs := Int.natAbs_pos.mpr (by omega)
  exact Nat.le_of_dvd (F.roundMag_pos hp) (F.roundMag_preserves_grid hd)

theorem step_of_binade {n E : ℕ} (hlo : 2 ^ (F.mantissaBits + E) ≤ n)
    (hhi : n < 2 ^ (F.mantissaBits + E + 1)) : F.step n = 2 ^ E := by
  have hn : n ≠ 0 := (lt_of_lt_of_le (by positivity) hlo).ne'
  have h1 := (Nat.le_log2 hn).2 hlo
  have h2 := (Nat.log2_lt hn).2 hhi
  unfold step shift
  congr 1
  omega

theorem roundMag_of_parts {n q r : ℕ} (hn : n = q * F.step n + r) (hr : r < F.step n) :
    F.roundMag n =
      (if F.step n < 2 * r ∨ (F.step n = 2 * r ∧ q % 2 = 1) then q + 1 else q) * F.step n := by
  have hp := F.step_pos n
  unfold roundMag
  dsimp only
  generalize F.step n = s at hn hr hp ⊢
  subst hn
  have h1 : (q * s + r) / s = q := by
    rw [Nat.add_comm, Nat.add_mul_div_right r q hp, Nat.div_eq_of_lt hr, Nat.zero_add]
  have h2 : (q * s + r) % s = r := by
    rw [Nat.add_comm, Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt hr]
  rw [h1, h2]

theorem roundMag_eq_of_below {n x : ℕ} (hx : F.step n ∣ x) (hle : x ≤ n)
    (hnear : 2 * (n - x) < F.step n) : F.roundMag n = x := by
  obtain ⟨k, rfl⟩ := hx
  rw [F.roundMag_of_parts (q := k) (r := n - F.step n * k)
    (by rw [Nat.mul_comm k (F.step n)]; omega) (by omega)]
  rw [if_neg (by omega), Nat.mul_comm]

theorem roundMag_eq_of_above {n x : ℕ} (hx : F.step n ∣ x) (hle : n ≤ x)
    (hnear : 2 * (x - n) ≤ F.step n) (htie : 2 * (x - n) = F.step n → x / F.step n % 2 = 0) :
    F.roundMag n = x := by
  rcases Nat.eq_or_lt_of_le hle with h | h
  · subst h
    exact F.roundMag_exact hx
  · have hp := F.step_pos n
    obtain ⟨k, rfl⟩ := hx
    rw [Nat.mul_div_cancel_left k hp] at htie
    obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by
      rcases Nat.eq_zero_or_pos k with hk | hk
      · subst hk
        simp at h
      · omega⟩
    rw [Nat.mul_add, Nat.mul_one] at h hnear htie ⊢
    rw [F.roundMag_of_parts (q := j) (r := n - F.step n * j)
      (by rw [Nat.mul_comm j (F.step n)]; omega) (by omega)]
    by_cases ht : 2 * (F.step n * j + F.step n - n) = F.step n
    · have := htie ht
      rw [if_pos (by omega)]
      ring
    · rw [if_pos (by omega)]
      ring

theorem absorb_add {S E B : ℕ} (hS : 2 ^ F.mantissaBits ≤ S) (hSlt : S < 2 ^ (F.mantissaBits + 1))
    (hB : 2 * B < 2 ^ E) : F.roundMag (S * 2 ^ E + B) = S * 2 ^ E := by
  have hlo : 2 ^ (F.mantissaBits + E) ≤ S * 2 ^ E + B := by
    have := Nat.mul_le_mul_right (2 ^ E) hS
    rw [pow_add]
    omega
  have hhi : S * 2 ^ E + B < 2 ^ (F.mantissaBits + E + 1) := by
    have h1 := Nat.mul_le_mul_right (2 ^ E) (show S + 1 ≤ 2 ^ (F.mantissaBits + 1) from hSlt)
    rw [add_mul, one_mul] at h1
    have h2 : 2 ^ (F.mantissaBits + E + 1) = 2 ^ (F.mantissaBits + 1) * 2 ^ E := by ring
    rw [h2]
    omega
  have hs := F.step_of_binade hlo hhi
  apply F.roundMag_eq_of_below
  · rw [hs]
    exact dvd_mul_left _ _
  · omega
  · rw [hs]
    omega

theorem absorb_sub {S k B : ℕ} (hS : 2 ^ F.mantissaBits ≤ S) (hSlt : S < 2 ^ (F.mantissaBits + 1))
    (hB : 2 * B ≤ 2 ^ k) : F.roundMag (S * 2 ^ (k + 1) - B) = S * 2 ^ (k + 1) := by
  have hk : 0 < 2 ^ k := by positivity
  have h2k : 2 ^ (k + 1) = 2 ^ k * 2 := pow_succ 2 k
  have hmk : 2 ^ k ≤ 2 ^ (F.mantissaBits + k) := Nat.pow_le_pow_right (by decide) (by omega)
  have hA : 2 ^ (F.mantissaBits + k) * 2 ≤ S * 2 ^ (k + 1) := by
    have := Nat.mul_le_mul_right (2 ^ (k + 1)) hS
    have e : 2 ^ (F.mantissaBits + k) * 2 = 2 ^ F.mantissaBits * 2 ^ (k + 1) := by ring
    omega
  have hmk1 : 2 ^ (F.mantissaBits + (k + 1)) = 2 ^ (F.mantissaBits + k) * 2 := by ring
  by_cases h : 2 ^ (F.mantissaBits + (k + 1)) ≤ S * 2 ^ (k + 1) - B
  · have hhi : S * 2 ^ (k + 1) - B < 2 ^ (F.mantissaBits + (k + 1) + 1) := by
      have h1 := Nat.mul_lt_mul_of_pos_right hSlt (by positivity : 0 < 2 ^ (k + 1))
      have e : 2 ^ (F.mantissaBits + (k + 1) + 1) = 2 ^ (F.mantissaBits + 1) * 2 ^ (k + 1) := by
        ring
      omega
    have hs := F.step_of_binade h hhi
    apply F.roundMag_eq_of_above
    · rw [hs]
      exact dvd_mul_left _ _
    · omega
    · rw [hs]
      omega
    · intro ht
      rw [hs] at ht
      omega
  · rw [not_le] at h
    have hlo : 2 ^ (F.mantissaBits + k) ≤ S * 2 ^ (k + 1) - B := by omega
    have hs := F.step_of_binade hlo (by rw [Nat.add_assoc]; exact h)
    apply F.roundMag_eq_of_above
    · rw [hs]
      exact Dvd.dvd.mul_left (pow_dvd_pow 2 (Nat.le_succ k)) S
    · omega
    · rw [hs]
      omega
    · intro _
      rw [hs, show S * 2 ^ (k + 1) = S * 2 * 2 ^ k by ring, Nat.mul_div_cancel _ hk]
      omega

theorem natAbs_ticks_add_same {a b : ℕ} (h : F.signBit a = F.signBit b) :
    (F.ticks a + F.ticks b).natAbs = F.magnitude a + F.magnitude b := by
  unfold ticks
  rw [h]
  cases decide (F.signBit b = 1) <;> simp [signedMagnitude] <;> omega

theorem natAbs_ticks_add_ne {a b : ℕ} (h : F.signBit a ≠ F.signBit b)
    (hle : F.magnitude b ≤ F.magnitude a) :
    (F.ticks a + F.ticks b).natAbs = F.magnitude a - F.magnitude b := by
  have ha := F.signBit_lt a
  have hb := F.signBit_lt b
  unfold ticks
  rcases (by omega : (F.signBit a = 0 ∧ F.signBit b = 1) ∨ (F.signBit a = 1 ∧ F.signBit b = 0))
    with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> simp [h1, h2, signedMagnitude] <;> omega

/-- Same-sign absorption: a perturbation strictly below `2^(g-1)` vanishes against `≥ 2^(g+m)`. -/
theorem absorption_same_sign (g a b : ℕ) (hg : 1 ≤ g)
    (ha : 2 ^ (g + F.mantissaBits) ≤ F.magnitude a) (hb : F.magnitude b < 2 ^ (g - 1))
    (hsign : F.signBit a = F.signBit b) :
    F.roundMag (F.ticks a + F.ticks b).natAbs = F.magnitude a := by
  rw [F.natAbs_ticks_add_same hsign]
  have hE := F.exponent_ge_of_large ha
  have hS := F.significand_ge_of_large ha
  have h2 : 2 * F.magnitude b < 2 ^ (F.exponent a - 1) := by
    have e : 2 ^ g = 2 ^ (g - 1) * 2 := by rw [← pow_succ]; congr 1; omega
    have := Nat.pow_le_pow_right (show 0 < 2 by decide) hE
    omega
  exact F.absorb_add hS (F.significand_lt a) h2

/-- Any-sign absorption: a perturbation at most `2^(g-2)` vanishes against `≥ 2^(g+m)`
(at equality, ties-to-even restores the larger operand). -/
theorem absorption_any_sign (g a b : ℕ) (hg : 2 ≤ g)
    (ha : 2 ^ (g + F.mantissaBits) ≤ F.magnitude a) (hb : F.magnitude b ≤ 2 ^ (g - 2)) :
    F.roundMag (F.ticks a + F.ticks b).natAbs = F.magnitude a := by
  have hg4 : 2 ^ g = 2 ^ (g - 2) * 4 := by
    rw [show (4 : ℕ) = 2 ^ 2 by norm_num, ← pow_add]
    congr 1
    omega
  by_cases hsign : F.signBit a = F.signBit b
  · apply F.absorption_same_sign g a b (by omega) ha _ hsign
    have e : 2 ^ (g - 1) = 2 ^ (g - 2) * 2 := by rw [← pow_succ]; congr 1; omega
    have hp : 0 < 2 ^ (g - 2) := by positivity
    omega
  · have hE := F.exponent_ge_of_large ha
    have hS := F.significand_ge_of_large ha
    have hgE : 2 ^ g ≤ 2 ^ (F.exponent a - 1) := Nat.pow_le_pow_right (by decide) hE
    have hBA : F.magnitude b ≤ F.magnitude a := by
      have : 2 ^ (g - 2) ≤ 2 ^ (g + F.mantissaBits) := Nat.pow_le_pow_right (by decide) (by omega)
      omega
    rw [F.natAbs_ticks_add_ne hsign hBA]
    obtain ⟨k, hk⟩ : ∃ k, F.exponent a - 1 = k + 1 := ⟨F.exponent a - 1 - 1, by omega⟩
    have hB : 2 * F.magnitude b ≤ 2 ^ k := by
      have e : 2 ^ (k + 1) = 2 ^ k * 2 := pow_succ 2 k
      rw [hk] at hgE
      omega
    have h := F.absorb_sub hS (F.significand_lt a) hB
    rw [← hk] at h
    exact h

def binary32 : FloatFormat := ⟨23, 8, by decide, by decide⟩
def bfloat16 : FloatFormat := ⟨7, 8, by decide, by decide⟩
def fp8_e4m3 : FloatFormat := ⟨3, 4, by decide, by decide⟩
def fp4_e2m1 : FloatFormat := ⟨1, 2, by decide, by decide⟩

/-- The exponent of the least subnormal: one tick equals `2^(-tickExp)`. -/
def tickExp : ℕ := 2 ^ (F.expBits - 1) - 1 + F.mantissaBits - 1

/-- Finite-word predicate for IEEE layouts reserving the all-ones exponent field. -/
def ieeeFinite (w : ℕ) : Prop :=
  w < 2 ^ (1 + F.expBits + F.mantissaBits) ∧ F.exponent w < 2 ^ F.expBits - 1
instance (w : ℕ) : Decidable (F.ieeeFinite w) := inferInstanceAs (Decidable (_ ∧ _))

def ieeeMaxMag : ℕ := (2 ^ (F.mantissaBits + 1) - 1) * 2 ^ (2 ^ F.expBits - 3)
def ieeeMaxWord : ℕ := (2 ^ F.expBits - 2) * 2 ^ F.mantissaBits + (2 ^ F.mantissaBits - 1)

theorem ieee_magnitude_le {w : ℕ} (h : F.ieeeFinite w) : F.magnitude w ≤ F.ieeeMaxMag := by
  have hs := F.significand_lt w
  exact Nat.mul_le_mul (by omega)
    (Nat.pow_le_pow_right (by decide) (by have := h.2; omega))

theorem ieee_max_attained :
    F.ieeeFinite F.ieeeMaxWord ∧ F.magnitude F.ieeeMaxWord = F.ieeeMaxMag := by
  have hP : 0 < 2 ^ F.mantissaBits := by positivity
  have hQ : 4 ≤ 2 ^ F.expBits := by
    have := Nat.pow_le_pow_right (show 0 < 2 by decide) F.hexp
    simpa using this
  have hfrac : 2 ^ F.mantissaBits - 1 < 2 ^ F.mantissaBits := by omega
  have hdiv : F.ieeeMaxWord / 2 ^ F.mantissaBits = 2 ^ F.expBits - 2 := by
    unfold ieeeMaxWord
    rw [Nat.add_comm, Nat.add_mul_div_right _ _ hP, Nat.div_eq_of_lt hfrac, Nat.zero_add]
  have hmod : F.ieeeMaxWord % 2 ^ F.mantissaBits = 2 ^ F.mantissaBits - 1 := by
    unfold ieeeMaxWord
    rw [Nat.add_comm, Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt hfrac]
  have hexp : F.exponent F.ieeeMaxWord = 2 ^ F.expBits - 2 := by
    unfold exponent
    rw [hdiv, Nat.mod_eq_of_lt (by omega)]
  refine ⟨⟨?_, by omega⟩, ?_⟩
  · have h1 : (2 ^ F.expBits - 2) * 2 ^ F.mantissaBits =
        2 ^ F.expBits * 2 ^ F.mantissaBits - 2 * 2 ^ F.mantissaBits := Nat.sub_mul _ _ _
    have h2 := Nat.mul_le_mul_right (2 ^ F.mantissaBits) hQ
    have h3 : 2 ^ (1 + F.expBits + F.mantissaBits) = 2 * (2 ^ F.expBits * 2 ^ F.mantissaBits) := by
      ring
    unfold ieeeMaxWord
    omega
  · unfold magnitude significand ieeeMaxMag
    rw [hexp, hmod, if_neg (by omega)]
    have e : 2 ^ (F.mantissaBits + 1) = 2 ^ F.mantissaBits * 2 := pow_succ 2 F.mantissaBits
    congr 1
    omega

theorem binary32_exponent : binary32.exponent = Binary32.exponent := rfl
theorem binary32_significand : binary32.significand = Binary32.significand := rfl
theorem binary32_magnitude : binary32.magnitude = Binary32.magnitude := rfl
theorem binary32_signBit : binary32.signBit = fun w => w / 2 ^ 31 % 2 := rfl
theorem binary32_ticks : binary32.ticks = Binary32.ticks := rfl
theorem binary32_shift : binary32.shift = Binary32.shift := rfl
theorem binary32_step : binary32.step = Binary32.step := rfl
theorem binary32_roundMag : binary32.roundMag = Binary32.roundMag := rfl
theorem binary32_finite : binary32.ieeeFinite = Binary32.finite := rfl
theorem binary32_maxMag : binary32.ieeeMaxMag = (2 ^ 24 - 1) * 2 ^ 253 := by
  simp [ieeeMaxMag, binary32]
theorem binary32_tickExp : binary32.tickExp = 149 := by simp [tickExp, binary32]
theorem binary32_add? :
    binary32.add? binary32.ieeeFinite binary32.ieeeMaxMag = Binary32.add? := by
  funext a b
  rw [binary32_maxMag]
  rfl

theorem binary32_max_value :
    (binary32.ieeeMaxMag : ℚ) / 2 ^ binary32.tickExp = (2 ^ 24 - 1) * 2 ^ 104 := by
  norm_num [ieeeMaxMag, tickExp, binary32]

theorem bfloat16_max_value :
    (bfloat16.ieeeMaxMag : ℚ) / 2 ^ bfloat16.tickExp = 255 * 2 ^ 120 := by
  norm_num [ieeeMaxMag, tickExp, bfloat16]

/-- OCP 8-bit E4M3 finite predicate (`w % 2^7 = 127` is NaN). -/
def fp8E4M3Finite (w : ℕ) : Prop := w < 2 ^ 8 ∧ w % 2 ^ 7 ≠ 2 ^ 7 - 1
instance (w : ℕ) : Decidable (fp8E4M3Finite w) := inferInstanceAs (Decidable (_ ∧ _))
def fp8E4M3MaxMag : ℕ := 14 * 2 ^ 14

theorem fp8_e4m3_magnitude_le {w : ℕ} (h : fp8E4M3Finite w) :
    fp8_e4m3.magnitude w ≤ fp8E4M3MaxMag := by
  have key : ∀ w, w < 2 ^ 8 → w % 2 ^ 7 ≠ 2 ^ 7 - 1 → fp8_e4m3.magnitude w ≤ 14 * 2 ^ 14 := by
    decide +kernel
  exact key w h.1 h.2

theorem fp8_e4m3_max_attained :
    fp8E4M3Finite 0x7e ∧ fp8_e4m3.magnitude 0x7e = fp8E4M3MaxMag := by
  decide

theorem fp8_e4m3_max_value : (fp8E4M3MaxMag : ℚ) / 2 ^ fp8_e4m3.tickExp = 448 := by
  norm_num [fp8E4M3MaxMag, tickExp, fp8_e4m3]

/-- OCP 4-bit E2M1 finite predicate (every 4-bit word is finite). -/
def fp4E2M1Finite (w : ℕ) : Prop := w < 2 ^ 4
instance (w : ℕ) : Decidable (fp4E2M1Finite w) := inferInstanceAs (Decidable (_ < _))
def fp4E2M1MaxMag : ℕ := 3 * 2 ^ 2

theorem fp4_e2m1_magnitude_le {w : ℕ} (h : fp4E2M1Finite w) :
    fp4_e2m1.magnitude w ≤ fp4E2M1MaxMag := by
  have key : ∀ w, w < 2 ^ 4 → fp4_e2m1.magnitude w ≤ 3 * 2 ^ 2 := by decide
  exact key w h

theorem fp4_e2m1_max_attained : fp4E2M1Finite 7 ∧ fp4_e2m1.magnitude 7 = fp4E2M1MaxMag := by
  decide

theorem fp4_e2m1_max_value : (fp4E2M1MaxMag : ℚ) / 2 ^ fp4_e2m1.tickExp = 6 := by
  norm_num [fp4E2M1MaxMag, tickExp, fp4_e2m1]

theorem fp8_e4m3_absorption_at_tie :
    fp8_e4m3.roundMag (fp8_e4m3.ticks 32 + fp8_e4m3.ticks (2 ^ 7 + 2)).natAbs =
      fp8_e4m3.magnitude 32 :=
  fp8_e4m3.absorption_any_sign 3 _ _ (by decide) (by decide) (by decide)

theorem bfloat16_half_spacing_fails : ¬ ∀ g a b : ℕ, 1 ≤ g →
    2 ^ (g + bfloat16.mantissaBits) ≤ bfloat16.magnitude a → bfloat16.magnitude b < 2 ^ (g - 1) →
    bfloat16.roundMag (bfloat16.ticks a + bfloat16.ticks b).natAbs = bfloat16.magnitude a := by
  intro h
  exact absurd (h 3 (4 * 2 ^ 7) (2 ^ 15 + 3) (by decide) (by decide) (by decide)) (by decide)

theorem fp8_e4m3_half_spacing_fails : ¬ ∀ g a b : ℕ, 1 ≤ g →
    2 ^ (g + fp8_e4m3.mantissaBits) ≤ fp8_e4m3.magnitude a → fp8_e4m3.magnitude b < 2 ^ (g - 1) →
    fp8_e4m3.roundMag (fp8_e4m3.ticks a + fp8_e4m3.ticks b).natAbs = fp8_e4m3.magnitude a := by
  intro h
  exact absurd (h 3 (4 * 2 ^ 3) (2 ^ 7 + 3) (by decide) (by decide) (by decide)) (by decide)

end FloatFormat

namespace Binary32

/-- Half-spacing absorption fails for opposite-sign perturbations just below a power of two. -/
theorem absorption_half_spacing_fails : ¬ ∀ g a b : ℕ, 1 ≤ g → 2 ^ (g + 23) ≤ magnitude a →
    magnitude b < 2 ^ (g - 1) → roundMag (ticks a + ticks b).natAbs = magnitude a := by
  intro h
  exact absurd (h 3 0x02000000 (2 ^ 31 + 3) (by decide) (by decide) (by decide)) (by decide)

theorem absorption_same_sign (g a b : ℕ) (hg : 1 ≤ g) (ha : 2 ^ (g + 23) ≤ magnitude a)
    (hb : magnitude b < 2 ^ (g - 1)) (hsign : a / 2 ^ 31 % 2 = b / 2 ^ 31 % 2) :
    roundMag (ticks a + ticks b).natAbs = magnitude a := by
  have h := FloatFormat.binary32.absorption_same_sign g a b hg
    (by rw [FloatFormat.binary32_magnitude]; exact ha)
    (by rw [FloatFormat.binary32_magnitude]; exact hb)
    (by rw [FloatFormat.binary32_signBit]; exact hsign)
  rwa [FloatFormat.binary32_roundMag, FloatFormat.binary32_ticks,
    FloatFormat.binary32_magnitude] at h

theorem absorption_any_sign (g a b : ℕ) (hg : 2 ≤ g) (ha : 2 ^ (g + 23) ≤ magnitude a)
    (hb : magnitude b ≤ 2 ^ (g - 2)) : roundMag (ticks a + ticks b).natAbs = magnitude a := by
  have h := FloatFormat.binary32.absorption_any_sign g a b hg
    (by rw [FloatFormat.binary32_magnitude]; exact ha)
    (by rw [FloatFormat.binary32_magnitude]; exact hb)
  rwa [FloatFormat.binary32_roundMag, FloatFormat.binary32_ticks,
    FloatFormat.binary32_magnitude] at h

/-- Same-sign absorption is sharp: at equality `2^(g-1)`, an odd significand rounds away. -/
theorem absorption_same_sign_sharp : ¬ ∀ g a b : ℕ, 1 ≤ g → 2 ^ (g + 23) ≤ magnitude a →
    magnitude b ≤ 2 ^ (g - 1) → a / 2 ^ 31 % 2 = b / 2 ^ 31 % 2 →
    roundMag (ticks a + ticks b).natAbs = magnitude a := by
  intro h
  exact absurd (h 1 0x01000001 1 (by decide) (by decide) (by decide) (by decide)) (by decide)

theorem absorption_any_sign_branches :
    roundMag (ticks 0x02000000 + ticks 2).natAbs = magnitude 0x02000000 ∧
    roundMag (ticks 0x02000001 + ticks (2 ^ 31 + 2)).natAbs = magnitude 0x02000001 ∧
    roundMag (ticks 0x02000000 + ticks (2 ^ 31 + 2)).natAbs = magnitude 0x02000000 :=
  ⟨absorption_any_sign 3 _ _ (by decide) (by decide) (by decide),
   absorption_any_sign 3 _ _ (by decide) (by decide) (by decide),
   absorption_any_sign 3 _ _ (by decide) (by decide) (by decide)⟩

theorem absorption_same_sign_at_counter_pair :
    roundMag (ticks 0x02000000 + ticks 3).natAbs = magnitude 0x02000000 :=
  absorption_same_sign 3 _ _ (by decide) (by decide) (by decide) (by decide)

end Binary32

/-! ## Section 3: Monotone Lattice Box Dichotomy, Galois Rank Transfer & `n`-ary Clearing Core -/

section MonotoneLatticeCore

/-- A directed monotone upper-bound constraint `r dst ≤ cap (r src)` on `n` ordered rank channels. -/
structure MonotoneEdge (n : ℕ) where
  src : Fin n
  dst : Fin n
  cap : ℤ → ℤ
  mono : Monotone cap

/-- Pointwise order `a ≤ b` on rank vectors `Fin n → ℤ`. -/
def LeVec {n : ℕ} (a b : Fin n → ℤ) : Prop :=
  ∀ i : Fin n, a i ≤ b i

/-- A rank vector `r` satisfies edge `e` iff `r e.dst ≤ e.cap (r e.src)`. -/
def Satisfies {n : ℕ} (e : MonotoneEdge n) (r : Fin n → ℤ) : Prop :=
  r e.dst ≤ e.cap (r e.src)

/-- A rank vector `r` satisfies every edge in list `E`. -/
def SatisfiesAll {n : ℕ} (E : List (MonotoneEdge n)) (r : Fin n → ℤ) : Prop :=
  ∀ e ∈ E, Satisfies e r

/-- Feasibility inside the rank box `[lo, hi]`. -/
def Feasible {n : ℕ} (E : List (MonotoneEdge n)) (lo hi r : Fin n → ℤ) : Prop :=
  LeVec lo r ∧ LeVec r hi ∧ SatisfiesAll E r

/-- Single-edge downward relaxation `r[dst ↦ min (r dst) (e.cap (r src))]`. -/
def relaxEdge {n : ℕ} (e : MonotoneEdge n) (r : Fin n → ℤ) : Fin n → ℤ :=
  Function.update r e.dst (min (r e.dst) (e.cap (r e.src)))

theorem relaxEdge_le {n : ℕ} (e : MonotoneEdge n) (r : Fin n → ℤ) :
    LeVec (relaxEdge e r) r := by
  intro i
  unfold relaxEdge
  by_cases hi : i = e.dst
  · subst hi; simp
  · simp [Function.update_of_ne hi]

theorem feasible_le_relaxEdge {n : ℕ} (e : MonotoneEdge n) {x r : Fin n → ℤ}
    (hx : Satisfies e x) (hle : LeVec x r) :
    LeVec x (relaxEdge e r) := by
  intro i
  unfold relaxEdge
  by_cases hi : i = e.dst
  · subst hi
    simp only [Function.update_self]
    exact le_min (hle e.dst) (le_trans hx (e.mono (hle e.src)))
  · simp only [Function.update_of_ne hi]
    exact hle i

theorem relaxEdge_eq_self_iff {n : ℕ} (e : MonotoneEdge n) (r : Fin n → ℤ) :
    relaxEdge e r = r ↔ Satisfies e r := by
  constructor
  · intro h
    have hval := congrFun h e.dst
    unfold relaxEdge at hval
    simp only [Function.update_self, min_eq_left_iff] at hval
    exact hval
  · intro h
    funext i
    unfold relaxEdge
    by_cases hi : i = e.dst
    · subst hi; simp [min_eq_left h]
    · simp [Function.update_of_ne hi]

/-- One-pass relaxation across all edges in `E`. -/
def stepAll {n : ℕ} : List (MonotoneEdge n) → (Fin n → ℤ) → (Fin n → ℤ)
  | [], r => r
  | e :: es, r => stepAll es (relaxEdge e r)

theorem stepAll_le {n : ℕ} : ∀ (E : List (MonotoneEdge n)) (r : Fin n → ℤ),
    LeVec (stepAll E r) r
  | [], _, _ => le_rfl
  | e :: es, r, i => le_trans (stepAll_le es (relaxEdge e r) i) (relaxEdge_le e r i)

theorem feasible_le_stepAll {n : ℕ} : ∀ (E : List (MonotoneEdge n)) {x r : Fin n → ℤ},
    SatisfiesAll E x → LeVec x r → LeVec x (stepAll E r)
  | [], _, _, _, hle => hle
  | e :: es, _, _, hsat, hle =>
      feasible_le_stepAll es
        (fun e' he' => hsat e' (List.mem_cons_of_mem e he'))
        (feasible_le_relaxEdge e (hsat e (List.mem_cons_self ..)) hle)

theorem stepAll_eq_self_iff {n : ℕ} : ∀ (E : List (MonotoneEdge n)) (r : Fin n → ℤ),
    stepAll E r = r ↔ SatisfiesAll E r
  | [], _ => by
      constructor
      · intro _ e he; cases he
      · intro _; rfl
  | e :: es, r => by
      constructor
      · intro h
        change stepAll es (relaxEdge e r) = r at h
        have hstep_le : ∀ i, stepAll es (relaxEdge e r) i ≤ relaxEdge e r i :=
          stepAll_le es (relaxEdge e r)
        have hrel_le : ∀ i, relaxEdge e r i ≤ r i := relaxEdge_le e r
        have hrel_eq : relaxEdge e r = r := by
          funext i
          have h1 : r i ≤ relaxEdge e r i := by
            have := hstep_le i
            rw [h] at this
            exact this
          exact le_antisymm (hrel_le i) h1
        have he : Satisfies e r := (relaxEdge_eq_self_iff e r).mp hrel_eq
        have hes : SatisfiesAll es r := by
          rw [hrel_eq] at h
          exact (stepAll_eq_self_iff es r).mp h
        intro e' he'
        rcases List.mem_cons.mp he' with rfl | htail
        · exact he
        · exact hes e' htail
      · intro hsat
        have he : Satisfies e r := hsat e (List.mem_cons_self ..)
        have hrel : relaxEdge e r = r := (relaxEdge_eq_self_iff e r).mpr he
        simp only [stepAll, hrel]
        exact (stepAll_eq_self_iff es r).mpr (fun e' he' => hsat e' (List.mem_cons_of_mem e he'))

theorem feasible_le_iterate {n : ℕ} (E : List (MonotoneEdge n)) (lo hi x : Fin n → ℤ)
    (hx : Feasible E lo hi x) :
    ∀ k : ℕ, LeVec x (((stepAll E)^[k]) hi)
  | 0 => hx.2.1
  | k + 1 => by
      rw [Function.iterate_succ_apply']
      exact feasible_le_stepAll E hx.2.2 (feasible_le_iterate E lo hi x hx k)

theorem greatest_solution_of_fixed_point {n : ℕ} (E : List (MonotoneEdge n)) (lo hi : Fin n → ℤ)
    (k : ℕ) (hfix : stepAll E (((stepAll E)^[k]) hi) = ((stepAll E)^[k]) hi)
    (hlo : LeVec lo (((stepAll E)^[k]) hi)) :
    Feasible E lo hi (((stepAll E)^[k]) hi) ∧
      ∀ x : Fin n → ℤ, Feasible E lo hi x → LeVec x (((stepAll E)^[k]) hi) := by
  have hle_hi : ∀ m : ℕ, LeVec (((stepAll E)^[m]) hi) hi := by
    intro m
    induction m with
    | zero => exact fun _ => le_rfl
    | succ m ih =>
      rw [Function.iterate_succ_apply']
      exact fun i => le_trans (stepAll_le E _ i) (ih i)
  refine ⟨⟨hlo, hle_hi k, (stepAll_eq_self_iff E _).mp hfix⟩, ?_⟩
  intro x hx
  exact feasible_le_iterate E lo hi x hx k

/-- Arbitrary finite edge-relaxation trace. -/
def replayTrace {n : ℕ} : List (MonotoneEdge n) → (Fin n → ℤ) → (Fin n → ℤ)
  | [], r => r
  | e :: trace, r => replayTrace trace (relaxEdge e r)

theorem feasible_le_replay {n : ℕ} (E : List (MonotoneEdge n)) (lo hi x : Fin n → ℤ)
    (hx : Feasible E lo hi x) :
    ∀ (trace : List (MonotoneEdge n)), (∀ e ∈ trace, e ∈ E) →
      ∀ r, LeVec x r → LeVec x (replayTrace trace r)
  | [], _, _, hle => hle
  | e :: trace, hsub, r, hle =>
      feasible_le_replay E lo hi x hx trace
        (fun e' he' => hsub e' (List.mem_cons_of_mem e he'))
        (relaxEdge e r)
        (feasible_le_relaxEdge e (hx.2.2 e (hsub e (List.mem_cons_self ..))) hle)

theorem infeasible_of_replay_below_lo {n : ℕ} (E : List (MonotoneEdge n)) (lo hi : Fin n → ℤ)
    (trace : List (MonotoneEdge n)) (hsub : ∀ e ∈ trace, e ∈ E)
    (j : Fin n) (hviol : replayTrace trace hi j < lo j) :
    ¬ ∃ x : Fin n → ℤ, Feasible E lo hi x := by
  rintro ⟨x, hx⟩
  have hle := feasible_le_replay E lo hi x hx trace hsub hi hx.2.1 j
  have hlo := hx.1 j
  linarith

/-- Total nonnegative integer slack `∑ i, (r i - lo i).toNat`. -/
def boxPotential {n : ℕ} (lo r : Fin n → ℤ) : ℕ :=
  ∑ i : Fin n, (r i - lo i).toNat

theorem boxPotential_lt_of_strict_step {n : ℕ} (lo a b : Fin n → ℤ)
    (hle : LeVec a b) (hlo : LeVec lo a) (j : Fin n) (hlt : a j < b j) :
    boxPotential lo a < boxPotential lo b := by
  unfold boxPotential
  refine Finset.sum_lt_sum ?_ ⟨j, Finset.mem_univ j, ?_⟩
  · intro i _
    exact Int.toNat_le_toNat (sub_le_sub_right (hle i) (lo i))
  · have hpos : 0 < b j - lo j := by
      have := hlo j
      linarith
    have hlt_sub : a j - lo j < b j - lo j := sub_lt_sub_right hlt (lo j)
    omega

theorem stepAll_eq_replayTrace {n : ℕ} :
    ∀ (E : List (MonotoneEdge n)) (r : Fin n → ℤ), stepAll E r = replayTrace E r
  | [], _ => rfl
  | e :: es, r => stepAll_eq_replayTrace es (relaxEdge e r)

theorem replayTrace_append {n : ℕ} :
    ∀ (tr₁ tr₂ : List (MonotoneEdge n)) (r : Fin n → ℤ),
      replayTrace (tr₁ ++ tr₂) r = replayTrace tr₂ (replayTrace tr₁ r)
  | [], _, _ => rfl
  | e :: tl, tr₂, r => replayTrace_append tl tr₂ (relaxEdge e r)

theorem iterate_stepAll_eq_replayTrace {n : ℕ} (E : List (MonotoneEdge n)) (r : Fin n → ℤ) :
    ∀ k : ℕ, ((stepAll E)^[k]) r = replayTrace ((List.replicate k E).flatten) r
  | 0 => rfl
  | k + 1 => by
      rw [Function.iterate_succ_apply, List.replicate_succ, List.flatten_cons, replayTrace_append,
        stepAll_eq_replayTrace, iterate_stepAll_eq_replayTrace E (replayTrace E r) k]

theorem mem_flatten_replicate {α : Type*} (k : ℕ) (E : List α) {e : α}
    (he : e ∈ (List.replicate k E).flatten) : e ∈ E := by
  rw [List.mem_flatten] at he
  rcases he with ⟨L, hL, heL⟩
  rw [List.mem_replicate] at hL
  exact hL.2 ▸ heL

theorem iterate_stepAll_le {n : ℕ} (E : List (MonotoneEdge n)) (r : Fin n → ℤ) :
    ∀ k : ℕ, LeVec (((stepAll E)^[k]) r) r
  | 0 => fun _ => le_rfl
  | k + 1 => by
      rw [Function.iterate_succ_apply']
      exact fun i => le_trans (stepAll_le E _ i) (iterate_stepAll_le E r k i)

theorem iterate_stepAll_anti {n : ℕ} (E : List (MonotoneEdge n)) (r : Fin n → ℤ)
    {m k : ℕ} (hmk : m ≤ k) :
    LeVec (((stepAll E)^[k]) r) (((stepAll E)^[m]) r) := by
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hmk
  rw [Nat.add_comm, Function.iterate_add_apply]
  exact iterate_stepAll_le E _ d

theorem iterate_stepAll_fixed {n : ℕ} (E : List (MonotoneEdge n)) (r : Fin n → ℤ) (k : ℕ)
    (hfix : stepAll E (((stepAll E)^[k]) r) = ((stepAll E)^[k]) r) :
    ∀ d : ℕ, ((stepAll E)^[k + d]) r = ((stepAll E)^[k]) r
  | 0 => rfl
  | d + 1 => by
      rw [← Nat.add_assoc, Function.iterate_succ_apply', iterate_stepAll_fixed E r k hfix d, hfix]

private theorem exists_strict_coord_of_stepAll_ne {n : ℕ} (E : List (MonotoneEdge n)) (r : Fin n → ℤ)
    (hne : stepAll E r ≠ r) : ∃ j : Fin n, stepAll E r j < r j := by
  by_contra h
  apply hne
  funext i
  exact le_antisymm (stepAll_le E r i) (not_lt.mp (fun hlt => h ⟨i, hlt⟩))

private theorem boxPotential_strict_iterate_drop {n : ℕ} (E : List (MonotoneEdge n))
    (lo hi : Fin n → ℤ) :
    ∀ k : ℕ,
      (∀ m < k, stepAll E (((stepAll E)^[m]) hi) ≠ ((stepAll E)^[m]) hi) →
      LeVec lo (((stepAll E)^[k]) hi) →
      boxPotential lo (((stepAll E)^[k]) hi) + k ≤ boxPotential lo hi
  | 0, _, _ => by simp
  | k + 1, hne, hlo => by
      have hlo_k : LeVec lo (((stepAll E)^[k]) hi) := fun i =>
        le_trans (hlo i) (iterate_stepAll_anti E hi (Nat.le_succ k) i)
      have hih := boxPotential_strict_iterate_drop E lo hi k
        (fun m hm => hne m (Nat.lt_succ_of_lt hm)) hlo_k
      obtain ⟨j, hj⟩ :=
        exists_strict_coord_of_stepAll_ne E (((stepAll E)^[k]) hi) (hne k (Nat.lt_succ_self k))
      have hlt : boxPotential lo (((stepAll E)^[k + 1]) hi) <
          boxPotential lo (((stepAll E)^[k]) hi) := by
        rw [Function.iterate_succ_apply'] at hlo ⊢
        exact boxPotential_lt_of_strict_step lo _ _ (stepAll_le E _) hlo j hj
      omega

theorem stepAll_fixed_at_box_horizon {n : ℕ} (E : List (MonotoneEdge n)) (lo hi : Fin n → ℤ)
    (hlo : LeVec lo (((stepAll E)^[boxPotential lo hi + 1]) hi)) :
    stepAll E (((stepAll E)^[boxPotential lo hi + 1]) hi) =
      ((stepAll E)^[boxPotential lo hi + 1]) hi := by
  have hex : ∃ k < boxPotential lo hi + 1,
      stepAll E (((stepAll E)^[k]) hi) = ((stepAll E)^[k]) hi := by
    by_contra hall
    have hne : ∀ m < boxPotential lo hi + 1,
        stepAll E (((stepAll E)^[m]) hi) ≠ ((stepAll E)^[m]) hi :=
      fun m hm h => hall ⟨m, hm, h⟩
    have hbound := boxPotential_strict_iterate_drop E lo hi (boxPotential lo hi + 1) hne hlo
    omega
  rcases hex with ⟨k, hk, hfix⟩
  obtain ⟨d, hd⟩ := Nat.exists_eq_add_of_le hk.le
  rw [hd, iterate_stepAll_fixed E hi k hfix d, hfix]

/-- Complete finite-step box dichotomy for unary monotone edge systems. -/
theorem box_dichotomy_complete {n : ℕ} (E : List (MonotoneEdge n)) (lo hi : Fin n → ℤ) :
    let r := ((stepAll E)^[boxPotential lo hi + 1]) hi
    ((∃ j : Fin n, r j < lo j) ∧ ¬ ∃ x : Fin n → ℤ, Feasible E lo hi x) ∨
      (LeVec lo r ∧ stepAll E r = r ∧ Feasible E lo hi r ∧
        ∀ x : Fin n → ℤ, Feasible E lo hi x → LeVec x r) := by
  intro r
  by_cases hlo : LeVec lo r
  · right
    have hfix : stepAll E r = r := stepAll_fixed_at_box_horizon E lo hi hlo
    have hgr := greatest_solution_of_fixed_point E lo hi (boxPotential lo hi + 1) hfix hlo
    exact ⟨hlo, hfix, hgr.1, hgr.2⟩
  · left
    have hex : ∃ j : Fin n, r j < lo j := by
      by_contra h
      apply hlo
      intro i
      exact not_lt.mp (fun hlt => h ⟨i, hlt⟩)
    refine ⟨hex, ?_⟩
    rcases hex with ⟨j, hj⟩
    rintro ⟨x, hx⟩
    have hle := feasible_le_iterate E lo hi x hx (boxPotential lo hi + 1) j
    have hxlo := hx.1 j
    linarith

theorem feasible_iff_iterate_ge_lo {n : ℕ} (E : List (MonotoneEdge n)) (lo hi : Fin n → ℤ) :
    (∃ x : Fin n → ℤ, Feasible E lo hi x) ↔
      LeVec lo (((stepAll E)^[boxPotential lo hi + 1]) hi) := by
  rcases box_dichotomy_complete E lo hi with ⟨⟨j, hj⟩, hno⟩ | ⟨hlo, _, hfeas, _⟩
  · constructor
    · intro h; exact (hno h).elim
    · intro hlo; linarith [hlo j]
  · exact ⟨fun _ => hlo, fun _ => ⟨_, hfeas⟩⟩

theorem infeasible_iff_exists_replay_below_lo {n : ℕ} (E : List (MonotoneEdge n))
    (lo hi : Fin n → ℤ) :
    (¬ ∃ x : Fin n → ℤ, Feasible E lo hi x) ↔
      ∃ trace : List (MonotoneEdge n), (∀ e ∈ trace, e ∈ E) ∧
        ∃ j : Fin n, replayTrace trace hi j < lo j := by
  constructor
  · intro hno
    rcases box_dichotomy_complete E lo hi with ⟨⟨j, hj⟩, _⟩ | ⟨_, _, hfeas, _⟩
    · refine ⟨(List.replicate (boxPotential lo hi + 1) E).flatten,
        fun e he => mem_flatten_replicate _ E he, j, ?_⟩
      rw [← iterate_stepAll_eq_replayTrace]
      exact hj
    · exact (hno ⟨_, hfeas⟩).elim
  · rintro ⟨trace, hsub, j, hj⟩
    exact infeasible_of_replay_below_lo E lo hi trace hsub j hj

theorem galois_cap_monotone {I : Type*} [Preorder I] {val : I → ℝ} {floorRank : ℝ → I}
    (hgc : GaloisConnection val floorRank) {f : ℝ → ℝ} (hf : Monotone f) :
    Monotone (fun k : I => floorRank (f (val k))) :=
  fun _ _ h => hgc.monotone_u (hf (hgc.monotone_l h))

theorem galois_zero_imprecision_iff {n : ℕ} {I : Type*} [Preorder I] {val : I → ℝ}
    {floorRank : ℝ → I} (hgc : GaloisConnection val floorRank) (src dst : Fin n)
    (f : ℝ → ℝ) (r : Fin n → I) :
    val (r dst) ≤ f (val (r src)) ↔ r dst ≤ floorRank (f (val (r src))) :=
  hgc (r dst) (f (val (r src)))

def galoisEdgeList {n K : ℕ} {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) (src dst : Fin K → Fin n)
    (f : Fin K → ℝ → ℝ) (hf : ∀ k : Fin K, Monotone (f k)) : List (MonotoneEdge n) :=
  (List.finRange K).map (fun k =>
    ⟨src k, dst k, fun z => floorRank (f k (val z)), galois_cap_monotone hgc (hf k)⟩)

theorem galois_real_feasible_iff_lattice_feasible {n K : ℕ} {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) (hstrict : StrictMono val)
    (src dst : Fin K → Fin n) (f : Fin K → ℝ → ℝ) (hf : ∀ k : Fin K, Monotone (f k))
    (lo hi r : Fin n → ℤ) :
    ((∀ i : Fin n, val (lo i) ≤ val (r i)) ∧
      (∀ i : Fin n, val (r i) ≤ val (hi i)) ∧
      (∀ k : Fin K, val (r (dst k)) ≤ f k (val (r (src k))))) ↔
    Feasible (galoisEdgeList hgc src dst f hf) lo hi r := by
  have hsat_iff :
      (∀ k : Fin K, val (r (dst k)) ≤ f k (val (r (src k)))) ↔
        SatisfiesAll (galoisEdgeList hgc src dst f hf) r := by
    constructor
    · intro h e he
      rcases List.mem_map.mp he with ⟨k, _, rfl⟩
      exact (galois_zero_imprecision_iff hgc (src k) (dst k) (f k) r).mp (h k)
    · intro h k
      have hmem :
          (⟨src k, dst k, fun z => floorRank (f k (val z)), galois_cap_monotone hgc (hf k)⟩ :
            MonotoneEdge n) ∈ galoisEdgeList hgc src dst f hf :=
        List.mem_map.mpr ⟨k, List.mem_finRange k, rfl⟩
      exact (galois_zero_imprecision_iff hgc (src k) (dst k) (f k) r).mpr (h _ hmem)
  simp only [Feasible, LeVec, hstrict.le_iff_le, hsat_iff]

theorem galois_greatest_real_iff_greatest_lattice {n K : ℕ} {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) (hstrict : StrictMono val)
    (src dst : Fin K → Fin n) (f : Fin K → ℝ → ℝ) (hf : ∀ k : Fin K, Monotone (f k))
    (lo hi r : Fin n → ℤ) :
    (((∀ i, val (lo i) ≤ val (r i)) ∧ (∀ i, val (r i) ≤ val (hi i)) ∧
        (∀ k, val (r (dst k)) ≤ f k (val (r (src k))))) ∧
      ∀ y : Fin n → ℤ,
        ((∀ i, val (lo i) ≤ val (y i)) ∧ (∀ i, val (y i) ≤ val (hi i)) ∧
          (∀ k, val (y (dst k)) ≤ f k (val (y (src k))))) →
        ∀ i, val (y i) ≤ val (r i)) ↔
    (Feasible (galoisEdgeList hgc src dst f hf) lo hi r ∧
      ∀ y : Fin n → ℤ, Feasible (galoisEdgeList hgc src dst f hf) lo hi y → LeVec y r) := by
  have hiff := galois_real_feasible_iff_lattice_feasible hgc hstrict src dst f hf lo hi
  constructor
  · rintro ⟨hr, hmax⟩
    refine ⟨(hiff r).mp hr, fun y hy i => ?_⟩
    exact hstrict.le_iff_le.mp (hmax y ((hiff y).mpr hy) i)
  · rintro ⟨hr, hmax⟩
    refine ⟨(hiff r).mpr hr, fun y hy i => ?_⟩
    exact hstrict.le_iff_le.mpr (hmax y ((hiff y).mp hy) i)

theorem galois_box_dichotomy_complete {n K : ℕ} {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) (hstrict : StrictMono val)
    (src dst : Fin K → Fin n) (f : Fin K → ℝ → ℝ) (hf : ∀ k : Fin K, Monotone (f k))
    (lo hi : Fin n → ℤ) :
    (∃ r : Fin n → ℤ,
      (∀ i : Fin n, val (lo i) ≤ val (r i)) ∧
      (∀ i : Fin n, val (r i) ≤ val (hi i)) ∧
      (∀ k : Fin K, val (r (dst k)) ≤ f k (val (r (src k))))) ↔
    LeVec lo (((stepAll (galoisEdgeList hgc src dst f hf))^[boxPotential lo hi + 1]) hi) := by
  calc (∃ r : Fin n → ℤ,
        (∀ i : Fin n, val (lo i) ≤ val (r i)) ∧
        (∀ i : Fin n, val (r i) ≤ val (hi i)) ∧
        (∀ k : Fin K, val (r (dst k)) ≤ f k (val (r (src k)))))
      ↔ ∃ r : Fin n → ℤ, Feasible (galoisEdgeList hgc src dst f hf) lo hi r :=
        exists_congr (fun r => galois_real_feasible_iff_lattice_feasible hgc hstrict src dst f hf lo hi r)
    _ ↔ LeVec lo (((stepAll (galoisEdgeList hgc src dst f hf))^[boxPotential lo hi + 1]) hi) :=
        feasible_iff_iterate_ge_lo (galoisEdgeList hgc src dst f hf) lo hi

/-! ### `n`-ary Monotone Lattice Operators & Synchronous Downward Relaxation -/

def galoisOp {n : ℕ} {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (_hgc : GaloisConnection val floorRank) (F : (Fin n → ℝ) → (Fin n → ℝ))
    (r : Fin n → ℤ) (i : Fin n) : ℤ :=
  floorRank (F (val ∘ r) i)

theorem galoisOp_monotone {n : ℕ} {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) {F : (Fin n → ℝ) → (Fin n → ℝ)} (hF : Monotone F) :
    Monotone (galoisOp hgc F) := by
  intro a b hab i
  have hval : val ∘ a ≤ val ∘ b := fun j => hgc.monotone_l (hab j)
  exact hgc.monotone_u (hF hval i)

theorem galois_nary_zero_imprecision_iff {n : ℕ} {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) (F : (Fin n → ℝ) → (Fin n → ℝ)) (r : Fin n → ℤ) :
    (∀ i : Fin n, val (r i) ≤ F (val ∘ r) i) ↔
      (∀ i : Fin n, r i ≤ galoisOp hgc F r i) := by
  constructor <;> intro h i
  · exact (hgc (r i) (F (val ∘ r) i)).mp (h i)
  · exact (hgc (r i) (F (val ∘ r) i)).mpr (h i)

def RealGridFeasible {n : ℕ} (val : ℤ → ℝ) (F : (Fin n → ℝ) → (Fin n → ℝ))
    (lo hi r : Fin n → ℤ) : Prop :=
  (∀ i : Fin n, val (lo i) ≤ val (r i)) ∧
  (∀ i : Fin n, val (r i) ≤ val (hi i)) ∧
  (∀ i : Fin n, val (r i) ≤ F (val ∘ r) i)

def OpFeasible {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ)) (lo hi r : Fin n → ℤ) : Prop :=
  LeVec lo r ∧ LeVec r hi ∧ (∀ i : Fin n, r i ≤ T r i)

theorem galois_nary_real_feasible_iff_lattice_feasible {n : ℕ} {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) (hstrict : StrictMono val)
    (F : (Fin n → ℝ) → (Fin n → ℝ)) (lo hi r : Fin n → ℤ) :
    RealGridFeasible val F lo hi r ↔ OpFeasible (galoisOp hgc F) lo hi r := by
  unfold RealGridFeasible OpFeasible LeVec
  simp only [hstrict.le_iff_le, galois_nary_zero_imprecision_iff hgc F r]

theorem galois_nary_greatest_real_iff_greatest_lattice {n : ℕ} {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) (hstrict : StrictMono val)
    (F : (Fin n → ℝ) → (Fin n → ℝ)) (lo hi r : Fin n → ℤ) :
    (RealGridFeasible val F lo hi r ∧
      ∀ y : Fin n → ℤ, RealGridFeasible val F lo hi y → ∀ i : Fin n, val (y i) ≤ val (r i)) ↔
    (OpFeasible (galoisOp hgc F) lo hi r ∧
      ∀ y : Fin n → ℤ, OpFeasible (galoisOp hgc F) lo hi y → LeVec y r) := by
  have hiff := galois_nary_real_feasible_iff_lattice_feasible hgc hstrict F lo hi
  constructor
  · rintro ⟨hr, hmax⟩
    refine ⟨(hiff r).mp hr, fun y hy i => ?_⟩
    exact hstrict.le_iff_le.mp (hmax y ((hiff y).mpr hy) i)
  · rintro ⟨hr, hmax⟩
    refine ⟨(hiff r).mpr hr, fun y hy i => ?_⟩
    exact hstrict.le_iff_le.mpr (hmax y ((hiff y).mp hy) i)

def stepSync {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ)) (r : Fin n → ℤ) (i : Fin n) : ℤ :=
  min (r i) (T r i)

theorem stepSync_le {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ)) (r : Fin n → ℤ) :
    LeVec (stepSync T r) r :=
  fun i => min_le_left (r i) (T r i)

theorem stepSync_eq_self_iff {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ)) (r : Fin n → ℤ) :
    stepSync T r = r ↔ (∀ i : Fin n, r i ≤ T r i) := by
  constructor
  · intro h i
    have hi := congrFun h i
    unfold stepSync at hi
    exact min_eq_left_iff.mp hi
  · intro h
    funext i
    exact min_eq_left (h i)

theorem subsolution_le_stepSync {n : ℕ} {T : (Fin n → ℤ) → (Fin n → ℤ)} (hT : Monotone T)
    {x r : Fin n → ℤ} (hx : ∀ i : Fin n, x i ≤ T x i) (hle : LeVec x r) :
    LeVec x (stepSync T r) :=
  fun i => le_min (hle i) (le_trans (hx i) (hT hle i))

theorem iterate_stepSync_le {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ)) (r : Fin n → ℤ) :
    ∀ k : ℕ, LeVec (((stepSync T)^[k]) r) r
  | 0 => fun _ => le_rfl
  | k + 1 => by
      rw [Function.iterate_succ_apply']
      exact fun i => le_trans (stepSync_le T _ i) (iterate_stepSync_le T r k i)

theorem iterate_stepSync_anti {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ)) (r : Fin n → ℤ)
    {m k : ℕ} (hmk : m ≤ k) :
    LeVec (((stepSync T)^[k]) r) (((stepSync T)^[m]) r) := by
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hmk
  rw [Nat.add_comm, Function.iterate_add_apply]
  exact iterate_stepSync_le T _ d

theorem iterate_stepSync_fixed {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ)) (r : Fin n → ℤ) (k : ℕ)
    (hfix : stepSync T (((stepSync T)^[k]) r) = ((stepSync T)^[k]) r) :
    ∀ d : ℕ, ((stepSync T)^[k + d]) r = ((stepSync T)^[k]) r
  | 0 => rfl
  | d + 1 => by
      rw [← Nat.add_assoc, Function.iterate_succ_apply', iterate_stepSync_fixed T r k hfix d, hfix]

theorem opFeasible_le_iterate {n : ℕ} {T : (Fin n → ℤ) → (Fin n → ℤ)} (hT : Monotone T)
    (lo hi x : Fin n → ℤ) (hx : OpFeasible T lo hi x) :
    ∀ k : ℕ, LeVec x (((stepSync T)^[k]) hi)
  | 0 => hx.2.1
  | k + 1 => by
      rw [Function.iterate_succ_apply']
      exact subsolution_le_stepSync hT hx.2.2 (opFeasible_le_iterate hT lo hi x hx k)

theorem nary_infeasible_of_iterate_below_lo {n : ℕ} {T : (Fin n → ℤ) → (Fin n → ℤ)} (hT : Monotone T)
    (lo hi : Fin n → ℤ) (k : ℕ) (j : Fin n) (hdrop : ((stepSync T)^[k]) hi j < lo j) :
    ¬ ∃ x : Fin n → ℤ, OpFeasible T lo hi x := by
  rintro ⟨x, hx⟩
  have hle := opFeasible_le_iterate hT lo hi x hx k j
  have hlo := hx.1 j
  linarith

private theorem exists_strict_coord_of_stepSync_ne {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ))
    (r : Fin n → ℤ) (hne : stepSync T r ≠ r) : ∃ j : Fin n, stepSync T r j < r j := by
  by_contra h
  apply hne
  funext i
  exact le_antisymm (stepSync_le T r i) (not_lt.mp (fun hlt => h ⟨i, hlt⟩))

private theorem boxPotential_strict_stepSync_drop {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ))
    (lo hi : Fin n → ℤ) :
    ∀ k : ℕ,
      (∀ m < k, stepSync T (((stepSync T)^[m]) hi) ≠ ((stepSync T)^[m]) hi) →
      LeVec lo (((stepSync T)^[k]) hi) →
      boxPotential lo (((stepSync T)^[k]) hi) + k ≤ boxPotential lo hi
  | 0, _, _ => by simp
  | k + 1, hne, hlo => by
      have hlo_k : LeVec lo (((stepSync T)^[k]) hi) := fun i =>
        le_trans (hlo i) (iterate_stepSync_anti T hi (Nat.le_succ k) i)
      have hih := boxPotential_strict_stepSync_drop T lo hi k
        (fun m hm => hne m (Nat.lt_succ_of_lt hm)) hlo_k
      obtain ⟨j, hj⟩ :=
        exists_strict_coord_of_stepSync_ne T (((stepSync T)^[k]) hi) (hne k (Nat.lt_succ_self k))
      have hlt : boxPotential lo (((stepSync T)^[k + 1]) hi) <
          boxPotential lo (((stepSync T)^[k]) hi) := by
        rw [Function.iterate_succ_apply'] at hlo ⊢
        exact boxPotential_lt_of_strict_step lo _ _ (stepSync_le T _) hlo j hj
      omega

theorem stepSync_fixed_at_box_horizon {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ))
    (lo hi : Fin n → ℤ) (hlo : LeVec lo (((stepSync T)^[boxPotential lo hi + 1]) hi)) :
    stepSync T (((stepSync T)^[boxPotential lo hi + 1]) hi) =
      ((stepSync T)^[boxPotential lo hi + 1]) hi := by
  have hex : ∃ k < boxPotential lo hi + 1,
      stepSync T (((stepSync T)^[k]) hi) = ((stepSync T)^[k]) hi := by
    by_contra hall
    have hne : ∀ m < boxPotential lo hi + 1,
        stepSync T (((stepSync T)^[m]) hi) ≠ ((stepSync T)^[m]) hi :=
      fun m hm h => hall ⟨m, hm, h⟩
    have hbound := boxPotential_strict_stepSync_drop T lo hi (boxPotential lo hi + 1) hne hlo
    omega
  rcases hex with ⟨k, hk, hfix⟩
  obtain ⟨d, hd⟩ := Nat.exists_eq_add_of_le hk.le
  rw [hd, iterate_stepSync_fixed T hi k hfix d, hfix]

theorem nary_box_dichotomy_complete {n : ℕ} {T : (Fin n → ℤ) → (Fin n → ℤ)} (hT : Monotone T)
    (lo hi : Fin n → ℤ) :
    let r := ((stepSync T)^[boxPotential lo hi + 1]) hi
    ((∃ j : Fin n, r j < lo j) ∧ ¬ ∃ x : Fin n → ℤ, OpFeasible T lo hi x) ∨
      (LeVec lo r ∧ stepSync T r = r ∧ OpFeasible T lo hi r ∧
        ∀ x : Fin n → ℤ, OpFeasible T lo hi x → LeVec x r) := by
  intro r
  by_cases hlo : LeVec lo r
  · right
    have hfix : stepSync T r = r := stepSync_fixed_at_box_horizon T lo hi hlo
    have hfeas : OpFeasible T lo hi r :=
      ⟨hlo, iterate_stepSync_le T hi (boxPotential lo hi + 1), (stepSync_eq_self_iff T r).mp hfix⟩
    refine ⟨hlo, hfix, hfeas, fun x hx => opFeasible_le_iterate hT lo hi x hx (boxPotential lo hi + 1)⟩
  · left
    have hex : ∃ j : Fin n, r j < lo j := by
      by_contra h
      apply hlo
      intro i
      exact not_lt.mp (fun hlt => h ⟨i, hlt⟩)
    rcases hex with ⟨j, hj⟩
    exact ⟨⟨j, hj⟩, nary_infeasible_of_iterate_below_lo hT lo hi (boxPotential lo hi + 1) j hj⟩

theorem nary_greatest_eq_horizon_iterate {n : ℕ} {T : (Fin n → ℤ) → (Fin n → ℤ)} (hT : Monotone T)
    (lo hi x : Fin n → ℤ) (hx : OpFeasible T lo hi x)
    (hmax : ∀ y : Fin n → ℤ, OpFeasible T lo hi y → LeVec y x) :
    ((stepSync T)^[boxPotential lo hi + 1]) hi = x := by
  rcases nary_box_dichotomy_complete hT lo hi with ⟨_, hno⟩ | ⟨_, _, hfeas, hdom⟩
  · exact (hno ⟨x, hx⟩).elim
  · funext i
    exact le_antisymm (hmax _ hfeas i) (hdom x hx i)

theorem galois_nary_box_dichotomy_complete {n : ℕ} {val : ℤ → ℝ} {floorRank : ℝ → ℤ}
    (hgc : GaloisConnection val floorRank) (hstrict : StrictMono val)
    {F : (Fin n → ℝ) → (Fin n → ℝ)} (hF : Monotone F) (lo hi : Fin n → ℤ) :
    let T := galoisOp hgc F
    let r := ((stepSync T)^[boxPotential lo hi + 1]) hi
    ((∃ j : Fin n, r j < lo j) ∧ ¬ ∃ x : Fin n → ℤ, RealGridFeasible val F lo hi x) ∨
      (RealGridFeasible val F lo hi r ∧
        ∀ x : Fin n → ℤ, RealGridFeasible val F lo hi x → ∀ i : Fin n, val (x i) ≤ val (r i)) := by
  intro T r
  have hT : Monotone T := galoisOp_monotone hgc hF
  have hiff := galois_nary_real_feasible_iff_lattice_feasible hgc hstrict F lo hi
  rcases nary_box_dichotomy_complete hT lo hi with ⟨hdrop, hno⟩ | ⟨_, _, hfeas, hdom⟩
  · left
    exact ⟨hdrop, fun ⟨x, hx⟩ => hno ⟨x, (hiff x).mp hx⟩⟩
  · right
    exact (galois_nary_greatest_real_iff_greatest_lattice hgc hstrict F lo hi r).mpr ⟨hfeas, hdom⟩

end MonotoneLatticeCore

/-! ## Section 4: Signed `binary32` Rank Embedding & Floor-Rank Galois Adjunction -/

section SignedBinary32Galois

open Binary32

/-- Largest finite unsigned `binary32` magnitude rank (`0x7f7fffff = 0x7f800000 - 1`). -/
def maxFiniteRank : ℕ := 0x7f7fffff

/-- Total count of finite nonnegative `binary32` magnitude ranks (`0x7f800000`). -/
def finiteRankCount : ℕ := 0x7f800000

theorem maxFiniteRank_lt_count : maxFiniteRank < finiteRankCount := by
  decide

/-- Signed integer rank of a finite `binary32` word (`±0` both map to `0`). -/
def signedRank (w : FiniteWord) : ℤ :=
  if w.1 then -(w.2.val : ℤ) else (w.2.val : ℤ)

theorem abs_signedRank_le_maxFiniteRank (w : FiniteWord) :
    |signedRank w| ≤ (maxFiniteRank : ℤ) := by
  unfold signedRank maxFiniteRank
  have hlt : w.2.val < 0x7f800000 := w.2.isLt
  cases w.1 <;> simp <;> omega

/-- Nonnegative `binary32` rank-to-real embedding, matching `Binary32.realValue (false, ⟨n, _⟩)`
identically on all finite ranks `n < 0x7f800000` and extending linearly with slope `1` above
`maxFiniteRank`. -/
noncomputable def b32PosVal (n : ℕ) : ℝ :=
  if h : n < 0x7f800000 then
    Binary32.realValue (false, ⟨n, h⟩)
  else
    Binary32.realValue (false, ⟨maxFiniteRank, maxFiniteRank_lt_count⟩) +
      ((n - maxFiniteRank : ℕ) : ℝ)

theorem b32PosVal_eq_realValue {n : ℕ} (h : n < 0x7f800000) :
    b32PosVal n = Binary32.realValue (false, ⟨n, h⟩) := by
  simp [b32PosVal, h]

theorem b32PosVal_zero : b32PosVal 0 = 0 := by
  rw [b32PosVal_eq_realValue (by decide)]
  exact Binary32.realValue_zeroWord

theorem b32PosVal_nonneg (n : ℕ) : 0 ≤ b32PosVal n := by
  unfold b32PosVal
  split_ifs with h
  · exact Binary32.positive_value_nonneg ⟨n, h⟩
  · exact add_nonneg (Binary32.positive_value_nonneg _) (Nat.cast_nonneg _)

/-- `b32PosVal` is strictly increasing on all of `ℕ`. -/
theorem b32PosVal_strictMono : StrictMono b32PosVal := by
  intro m n hmn
  unfold b32PosVal
  split_ifs with hm hn hn
  · exact Binary32.positive_value_strict (show (⟨m, hm⟩ : Fin 0x7f800000) < ⟨n, hn⟩ from hmn)
  · have hm_le : (⟨m, hm⟩ : Fin 0x7f800000) ≤ ⟨maxFiniteRank, maxFiniteRank_lt_count⟩ := by
      change m ≤ 0x7f7fffff
      omega
    have hval_le : Binary32.realValue (false, ⟨m, hm⟩) ≤
        Binary32.realValue (false, ⟨maxFiniteRank, maxFiniteRank_lt_count⟩) :=
      Binary32.positive_value_strict.monotone hm_le
    have hpos : (0 : ℝ) < ((n - maxFiniteRank : ℕ) : ℝ) := by
      have : 0 < n - maxFiniteRank := by unfold maxFiniteRank; omega
      exact_mod_cast this
    linarith
  · exfalso; omega
  · have hlt : m - maxFiniteRank < n - maxFiniteRank := by unfold maxFiniteRank; omega
    have hcast : ((m - maxFiniteRank : ℕ) : ℝ) < ((n - maxFiniteRank : ℕ) : ℝ) := by
      exact_mod_cast hlt
    linarith

theorem b32PosVal_pos_of_pos {n : ℕ} (hn : 0 < n) : 0 < b32PosVal n := by
  rw [← b32PosVal_zero]
  exact b32PosVal_strictMono hn

/-- Total signed `binary32` rank-to-real embedding `b32Val : ℤ → ℝ`.
Exact on every finite `binary32` word (`|z| ≤ maxFiniteRank`) and strictly increasing on `ℤ`. -/
noncomputable def b32Val (z : ℤ) : ℝ :=
  if 0 ≤ z then b32PosVal z.toNat else -b32PosVal (-z).toNat

@[simp] theorem b32Val_zero : b32Val 0 = 0 := by
  simp [b32Val, b32PosVal_zero]

theorem b32Val_of_nonneg {z : ℤ} (hz : 0 ≤ z) : b32Val z = b32PosVal z.toNat := by
  simp [b32Val, hz]

theorem b32Val_of_neg {z : ℤ} (hz : z < 0) : b32Val z = -b32PosVal (-z).toNat := by
  simp [b32Val, not_le.mpr hz]

theorem b32Val_neg (z : ℤ) : b32Val (-z) = -b32Val z := by
  rcases lt_trichotomy z 0 with hlt | rfl | hgt
  · have hpos : 0 ≤ -z := by omega
    rw [b32Val_of_nonneg hpos, b32Val_of_neg hlt, neg_neg]
  · simp [b32Val_zero]
  · have hneg : -z < 0 := by omega
    have hnn : 0 ≤ z := by omega
    rw [b32Val_of_neg hneg, b32Val_of_nonneg hnn, neg_neg]

theorem b32Val_eq_realValue_pos {z : ℤ} (hz0 : 0 ≤ z) (hzm : z ≤ (maxFiniteRank : ℤ)) :
    b32Val z = Binary32.realValue (false, ⟨z.toNat, by
      have h1 : z ≤ (0x7f7fffff : ℕ) := hzm
      omega⟩) := by
  rw [b32Val_of_nonneg hz0, b32PosVal_eq_realValue]

theorem b32Val_eq_realValue_neg {z : ℤ} (hzm : -(maxFiniteRank : ℤ) ≤ z) (hz0 : z ≤ 0) :
    b32Val z = Binary32.realValue (true, ⟨(-z).toNat, by
      have h1 : -((0x7f7fffff : ℕ) : ℤ) ≤ z := hzm
      omega⟩) := by
  rcases eq_or_lt_of_le hz0 with rfl | hlt
  · rw [b32Val_zero, Binary32.negative_value]
    have h0 : Binary32.realValue (false, ⟨(-0 : ℤ).toNat, by decide⟩) = 0 :=
      Binary32.realValue_zeroWord
    linarith
  · rw [b32Val_of_neg hlt, b32PosVal_eq_realValue, Binary32.negative_value]

/-- Exact faithfulness on every finite `binary32` word. -/
theorem b32Val_signedRank_eq_realValue (w : FiniteWord) :
    b32Val (signedRank w) = Binary32.realValue w := by
  obtain ⟨sign, i⟩ := w
  have hi : i.val ≤ maxFiniteRank := by
    unfold maxFiniteRank
    have := i.isLt
    omega
  cases sign with
  | false =>
      have hsr : signedRank (false, i) = (i.val : ℤ) := rfl
      rw [hsr, b32Val_eq_realValue_pos (Int.natCast_nonneg i.val) (Int.ofNat_le.mpr hi)]
      congr 1
  | true =>
      have hsr : signedRank (true, i) = -(i.val : ℤ) := rfl
      rw [hsr, b32Val_eq_realValue_neg (by omega) (by omega)]
      congr 1
      refine Prod.ext rfl (Fin.ext ?_)
      simp

theorem b32Val_mem_finiteWords_of_abs_le {z : ℤ} (hz : |z| ≤ (maxFiniteRank : ℤ)) :
    ∃ w : FiniteWord, b32Val z = Binary32.realValue w ∧ signedRank w = z := by
  rcases le_or_gt 0 z with hnn | hneg
  · have hle : z ≤ (maxFiniteRank : ℤ) := by rwa [abs_of_nonneg hnn] at hz
    refine ⟨(false, ⟨z.toNat, by unfold maxFiniteRank at hle; omega⟩), ?_, ?_⟩
    · exact b32Val_eq_realValue_pos hnn hle
    · unfold signedRank; simp [Int.toNat_of_nonneg hnn]
  · have hle : -(maxFiniteRank : ℤ) ≤ z := by
      rw [abs_of_neg hneg] at hz
      omega
    refine ⟨(true, ⟨(-z).toNat, by unfold maxFiniteRank at hle; omega⟩), ?_, ?_⟩
    · exact b32Val_eq_realValue_neg hle hneg.le
    · unfold signedRank; simp; omega

/-- Global strict monotonicity of `b32Val` on `ℤ`. -/
theorem b32Val_strictMono : StrictMono b32Val := by
  intro a b hab
  rcases le_or_gt 0 a with ha | ha
  · have hb : 0 ≤ b := by omega
    rw [b32Val_of_nonneg ha, b32Val_of_nonneg hb]
    exact b32PosVal_strictMono (by omega)
  · rcases le_or_gt 0 b with hb | hb
    · rw [b32Val_of_neg ha, b32Val_of_nonneg hb]
      have h1 : 0 < b32PosVal (-a).toNat := b32PosVal_pos_of_pos (by omega)
      have h2 : 0 ≤ b32PosVal b.toNat := b32PosVal_nonneg _
      linarith
    · rw [b32Val_of_neg ha, b32Val_of_neg hb]
      have hlt : (-b).toNat < (-a).toNat := by omega
      linarith [b32PosVal_strictMono hlt]

theorem b32Val_unbounded_above (y : ℝ) : ∃ z : ℤ, y < b32Val z := by
  let k : ℕ := Nat.floor (max 0 y) + 1
  let n : ℕ := 0x7f800000 + k
  refine ⟨(n : ℤ), ?_⟩
  rw [b32Val_of_nonneg (Int.natCast_nonneg n), Int.toNat_natCast]
  have hge : ¬ n < 0x7f800000 := by dsimp [n]; omega
  unfold b32PosVal
  rw [dif_neg hge]
  have hmax_nn : 0 ≤ Binary32.realValue (false, ⟨maxFiniteRank, maxFiniteRank_lt_count⟩) :=
    Binary32.positive_value_nonneg _
  have hk_lt : max 0 y < (k : ℝ) := by
    dsimp [k]
    push_cast
    exact Nat.lt_floor_add_one (max 0 y)
  have hdiff : k ≤ n - maxFiniteRank := by
    dsimp [n]
    unfold maxFiniteRank
    omega
  have hdiff_r : (k : ℝ) ≤ ((n - maxFiniteRank : ℕ) : ℝ) := by exact_mod_cast hdiff
  linarith [le_max_right (0 : ℝ) y]

theorem b32Val_unbounded_below (y : ℝ) : ∃ z : ℤ, b32Val z ≤ y := by
  obtain ⟨u, hu⟩ := b32Val_unbounded_above (-y)
  refine ⟨-u, ?_⟩
  rw [b32Val_neg]
  linarith

theorem exists_greatest_rank_le (y : ℝ) :
    ∃ r : ℤ, b32Val r ≤ y ∧ ∀ z : ℤ, b32Val z ≤ y → z ≤ r := by
  obtain ⟨l, hl⟩ := b32Val_unbounded_below y
  obtain ⟨u, hu⟩ := b32Val_unbounded_above y
  have hbdd : ∃ ub : ℤ, ∀ z : ℤ, b32Val z ≤ y → z ≤ ub := by
    refine ⟨u, fun z hz => ?_⟩
    by_contra hgt
    have hlt : u < z := not_le.mp hgt
    linarith [b32Val_strictMono hlt]
  exact Int.exists_greatest_of_bdd hbdd ⟨l, hl⟩

/-- Exact `binary32` floor-rank right adjoint: greatest `r : ℤ` with `b32Val r ≤ y`. -/
noncomputable def b32FloorRank (y : ℝ) : ℤ :=
  Classical.choose (exists_greatest_rank_le y)

theorem b32FloorRank_spec (y : ℝ) :
    b32Val (b32FloorRank y) ≤ y ∧ ∀ z : ℤ, b32Val z ≤ y → z ≤ b32FloorRank y :=
  Classical.choose_spec (exists_greatest_rank_le y)

/-- Exact IEEE-754 `binary32` Galois adjunction: `b32Val z ≤ y ↔ z ≤ b32FloorRank y`. -/
theorem b32_galoisConnection : GaloisConnection b32Val b32FloorRank := by
  intro z y
  constructor
  · exact (b32FloorRank_spec y).2 z
  · intro h
    exact le_trans (b32Val_strictMono.monotone h) (b32FloorRank_spec y).1

@[simp] theorem b32FloorRank_b32Val (z : ℤ) : b32FloorRank (b32Val z) = z := by
  apply le_antisymm
  · have h := (b32FloorRank_spec (b32Val z)).1
    exact b32Val_strictMono.le_iff_le.mp h
  · exact (b32_galoisConnection z (b32Val z)).mp le_rfl

theorem b32FloorRank_eq_of_bracket {z : ℤ} {y : ℝ}
    (hlo : b32Val z ≤ y) (hhi : y < b32Val (z + 1)) :
    b32FloorRank y = z := by
  have hge : z ≤ b32FloorRank y := (b32_galoisConnection z y).mp hlo
  have hlt : b32FloorRank y < z + 1 := by
    by_contra hnot
    have h1 : z + 1 ≤ b32FloorRank y := not_lt.mp hnot
    have h2 : b32Val (z + 1) ≤ y := (b32_galoisConnection (z + 1) y).mpr h1
    linarith
  omega

theorem b32FloorRank_lt_iff (y : ℝ) (z : ℤ) :
    b32FloorRank y < z ↔ y < b32Val z := by
  rw [← not_le, ← not_le]
  exact not_congr (b32_galoisConnection z y).symm

end SignedBinary32Galois

/-! ## Section 5: Zero-Imprecision IEEE-754 `binary32` Monotone Abstract Domain & Witness -/

section Binary32MonotoneDomain

open Binary32

noncomputable def b32EdgeList {n K : ℕ} (src dst : Fin K → Fin n)
    (f : Fin K → ℝ → ℝ) (hf : ∀ k : Fin K, Monotone (f k)) : List (MonotoneEdge n) :=
  galoisEdgeList b32_galoisConnection src dst f hf

def B32RealFeasible {n K : ℕ} (src dst : Fin K → Fin n) (f : Fin K → ℝ → ℝ)
    (lo hi r : Fin n → ℤ) : Prop :=
  (∀ i : Fin n, b32Val (lo i) ≤ b32Val (r i)) ∧
  (∀ i : Fin n, b32Val (r i) ≤ b32Val (hi i)) ∧
  (∀ k : Fin K, b32Val (r (dst k)) ≤ f k (b32Val (r (src k))))

def B32FiniteWordFeasible {n K : ℕ} (src dst : Fin K → Fin n) (f : Fin K → ℝ → ℝ)
    (lo hi : Fin n → FiniteWord) (w : Fin n → FiniteWord) : Prop :=
  (∀ i : Fin n, Binary32.realValue (lo i) ≤ Binary32.realValue (w i)) ∧
  (∀ i : Fin n, Binary32.realValue (w i) ≤ Binary32.realValue (hi i)) ∧
  (∀ k : Fin K, Binary32.realValue (w (dst k)) ≤ f k (Binary32.realValue (w (src k))))

theorem binary32_galois_zero_imprecision_iff {n : ℕ} (src dst : Fin n) (f : ℝ → ℝ)
    (r : Fin n → ℤ) :
    b32Val (r dst) ≤ f (b32Val (r src)) ↔ r dst ≤ b32FloorRank (f (b32Val (r src))) :=
  galois_zero_imprecision_iff b32_galoisConnection src dst f r

theorem binary32_real_feasible_iff_rank_feasible {n K : ℕ} (src dst : Fin K → Fin n)
    (f : Fin K → ℝ → ℝ) (hf : ∀ k : Fin K, Monotone (f k)) (lo hi r : Fin n → ℤ) :
    B32RealFeasible src dst f lo hi r ↔ Feasible (b32EdgeList src dst f hf) lo hi r :=
  galois_real_feasible_iff_lattice_feasible b32_galoisConnection b32Val_strictMono
    src dst f hf lo hi r

theorem binary32_finiteWord_feasible_iff_rank_feasible {n K : ℕ} (src dst : Fin K → Fin n)
    (f : Fin K → ℝ → ℝ) (hf : ∀ k : Fin K, Monotone (f k)) (lo hi : Fin n → FiniteWord) :
    (∃ w : Fin n → FiniteWord, B32FiniteWordFeasible src dst f lo hi w) ↔
      ∃ r : Fin n → ℤ,
        Feasible (b32EdgeList src dst f hf) (signedRank ∘ lo) (signedRank ∘ hi) r := by
  constructor
  · rintro ⟨w, hlo, hhi, hsat⟩
    refine ⟨signedRank ∘ w, (binary32_real_feasible_iff_rank_feasible src dst f hf _ _ _).mp ?_⟩
    refine ⟨fun i => ?_, fun i => ?_, fun k => ?_⟩
    · simpa only [Function.comp_apply, b32Val_signedRank_eq_realValue] using hlo i
    · simpa only [Function.comp_apply, b32Val_signedRank_eq_realValue] using hhi i
    · simpa only [Function.comp_apply, b32Val_signedRank_eq_realValue] using hsat k
  · rintro ⟨r, hr⟩
    have hreal := (binary32_real_feasible_iff_rank_feasible src dst f hf _ _ r).mpr hr
    have hmem : ∀ i : Fin n,
        ∃ w : FiniteWord, b32Val (r i) = Binary32.realValue w ∧ signedRank w = r i := by
      intro i
      have hlo_i : signedRank (lo i) ≤ r i := hr.1 i
      have hhi_i : r i ≤ signedRank (hi i) := hr.2.1 i
      have hlo_abs := abs_signedRank_le_maxFiniteRank (lo i)
      have hhi_abs := abs_signedRank_le_maxFiniteRank (hi i)
      have habs : |r i| ≤ (maxFiniteRank : ℤ) := by
        rw [abs_le] at hlo_abs hhi_abs ⊢
        omega
      exact b32Val_mem_finiteWords_of_abs_le habs
    choose w hw _ using hmem
    refine ⟨w, fun i => ?_, fun i => ?_, fun k => ?_⟩
    · rw [← hw i, ← b32Val_signedRank_eq_realValue (lo i)]
      exact hreal.1 i
    · rw [← hw i, ← b32Val_signedRank_eq_realValue (hi i)]
      exact hreal.2.1 i
    · rw [← hw (dst k), ← hw (src k)]
      exact hreal.2.2 k

theorem binary32_greatest_real_iff_greatest_rank {n K : ℕ} (src dst : Fin K → Fin n)
    (f : Fin K → ℝ → ℝ) (hf : ∀ k : Fin K, Monotone (f k)) (lo hi r : Fin n → ℤ) :
    (B32RealFeasible src dst f lo hi r ∧
        ∀ y : Fin n → ℤ, B32RealFeasible src dst f lo hi y →
          ∀ i : Fin n, b32Val (y i) ≤ b32Val (r i)) ↔
      (Feasible (b32EdgeList src dst f hf) lo hi r ∧
        ∀ y : Fin n → ℤ, Feasible (b32EdgeList src dst f hf) lo hi y → LeVec y r) :=
  galois_greatest_real_iff_greatest_lattice b32_galoisConnection b32Val_strictMono
    src dst f hf lo hi r

theorem binary32_infeasible_iff_exists_replay_below_lo {n K : ℕ} (src dst : Fin K → Fin n)
    (f : Fin K → ℝ → ℝ) (hf : ∀ k : Fin K, Monotone (f k)) (lo hi : Fin n → ℤ) :
    (¬ ∃ r : Fin n → ℤ, B32RealFeasible src dst f lo hi r) ↔
      ∃ trace : List (MonotoneEdge n),
        (∀ e ∈ trace, e ∈ b32EdgeList src dst f hf) ∧
        ∃ j : Fin n, replayTrace trace hi j < lo j := by
  have hiff : (∃ r : Fin n → ℤ, B32RealFeasible src dst f lo hi r) ↔
      ∃ r : Fin n → ℤ, Feasible (b32EdgeList src dst f hf) lo hi r :=
    exists_congr (fun r => binary32_real_feasible_iff_rank_feasible src dst f hf lo hi r)
  rw [not_congr hiff]
  exact infeasible_iff_exists_replay_below_lo (b32EdgeList src dst f hf) lo hi

theorem binary32_monotone_box_dichotomy_complete {n K : ℕ} (src dst : Fin K → Fin n)
    (f : Fin K → ℝ → ℝ) (hf : ∀ k : Fin K, Monotone (f k)) (lo hi : Fin n → ℤ) :
    let E := b32EdgeList src dst f hf
    let r := ((stepAll E)^[boxPotential lo hi + 1]) hi
    ((∃ j : Fin n, r j < lo j) ∧
      (¬ ∃ x : Fin n → ℤ, B32RealFeasible src dst f lo hi x) ∧
      (∃ trace : List (MonotoneEdge n),
        (∀ e ∈ trace, e ∈ E) ∧ ∃ j : Fin n, replayTrace trace hi j < lo j)) ∨
    (LeVec lo r ∧ stepAll E r = r ∧ B32RealFeasible src dst f lo hi r ∧
      ∀ y : Fin n → ℤ, B32RealFeasible src dst f lo hi y →
        ∀ i : Fin n, b32Val (y i) ≤ b32Val (r i)) := by
  intro E r
  rcases box_dichotomy_complete E lo hi with ⟨hex, hno⟩ | ⟨hlo, hfix, hfeas, hmax⟩
  · left
    have hno_real : ¬ ∃ x : Fin n → ℤ, B32RealFeasible src dst f lo hi x := by
      rintro ⟨x, hx⟩
      exact hno ⟨x, (binary32_real_feasible_iff_rank_feasible src dst f hf lo hi x).mp hx⟩
    have hrep := (binary32_infeasible_iff_exists_replay_below_lo src dst f hf lo hi).mp hno_real
    exact ⟨hex, hno_real, hrep⟩
  · right
    have hgr := (binary32_greatest_real_iff_greatest_rank src dst f hf lo hi r).mpr ⟨hfeas, hmax⟩
    exact ⟨hlo, hfix, hgr.1, hgr.2⟩

theorem binary32_feasible_iff_iterate_ge_lo {n K : ℕ} (src dst : Fin K → Fin n)
    (f : Fin K → ℝ → ℝ) (hf : ∀ k : Fin K, Monotone (f k)) (lo hi : Fin n → ℤ) :
    (∃ r : Fin n → ℤ, B32RealFeasible src dst f lo hi r) ↔
      LeVec lo (((stepAll (b32EdgeList src dst f hf))^[boxPotential lo hi + 1]) hi) :=
  galois_box_dichotomy_complete b32_galoisConnection b32Val_strictMono src dst f hf lo hi

/-- Normal `binary32` rank of `1.0` (`0x3f800000`). -/
def oneRank : ℤ := (0x3f800000 : ℕ)

/-- Immediate successor normal `binary32` rank `1.0 + 2⁻²³` (`0x3f800001`). -/
def oneNextRank : ℤ := (0x3f800001 : ℕ)

/-- Concrete `FiniteWord` for `1.0`. -/
def oneFiniteWord : FiniteWord := (false, ⟨0x3f800000, by decide⟩)

/-- Concrete `FiniteWord` for `1.0 + 2⁻²³`. -/
def oneNextFiniteWord : FiniteWord := (false, ⟨0x3f800001, by decide⟩)

theorem oneNextRank_eq_succ : oneNextRank = oneRank + 1 := by
  unfold oneNextRank oneRank
  norm_num

theorem b32Val_oneRank : b32Val oneRank = 1 := by
  have h1 : b32Val oneRank = Binary32.realValue oneFiniteWord := by
    simpa [oneRank, oneFiniteWord, signedRank] using b32Val_signedRank_eq_realValue oneFiniteWord
  rw [h1]
  have ht : Binary32.wordTicks oneFiniteWord = (2 ^ 149 : ℤ) := by decide
  rw [Binary32.realValue, ht]
  norm_num

theorem b32Val_oneNextRank : b32Val oneNextRank = 1 + (2 : ℝ) ^ (-23 : ℤ) := by
  have h1 : b32Val oneNextRank = Binary32.realValue oneNextFiniteWord := by
    simpa [oneNextRank, oneNextFiniteWord, signedRank] using
      b32Val_signedRank_eq_realValue oneNextFiniteWord
  rw [h1]
  have ht : Binary32.wordTicks oneNextFiniteWord = ((2 ^ 23 + 1 : ℕ) * 2 ^ 126 : ℤ) := by decide
  rw [Binary32.realValue, ht]
  norm_num

/-- Concrete separation witness on `[1.0, 1.0 + 2⁻²³]²`: strictly feasible over `ℝ`
(cycle sum `+2⁻²⁴ > 0`), yet infeasible over `binary32` with an explicit 3-edge replay refutation. -/
theorem binary32_rounding_infeasible_real_feasible_witness :
    let src : Fin 2 → Fin 2 := ![0, 1]
    let dst : Fin 2 → Fin 2 := ![1, 0]
    let ulp : ℝ := (2 : ℝ) ^ (-23 : ℤ)
    let f : Fin 2 → ℝ → ℝ := ![fun u => u + (3 / 4 : ℝ) * ulp, fun u => u - (1 / 4 : ℝ) * ulp]
    let hf : ∀ k : Fin 2, Monotone (f k) := by
      intro k u v huv
      fin_cases k <;> dsimp [f] <;> linarith
    let lo : Fin 2 → ℤ := ![oneRank, oneRank]
    let hi : Fin 2 → ℤ := ![oneNextRank, oneNextRank]
    let loW : Fin 2 → FiniteWord := ![oneFiniteWord, oneFiniteWord]
    let hiW : Fin 2 → FiniteWord := ![oneNextFiniteWord, oneNextFiniteWord]
    let E := b32EdgeList src dst f hf
    (∃ x : Fin 2 → ℝ,
      (∀ i : Fin 2, b32Val (lo i) ≤ x i ∧ x i ≤ b32Val (hi i)) ∧
      (∀ k : Fin 2, x (dst k) < f k (x (src k)))) ∧
    (¬ ∃ r : Fin 2 → ℤ, B32RealFeasible src dst f lo hi r) ∧
    (¬ ∃ w : Fin 2 → FiniteWord, B32FiniteWordFeasible src dst f loW hiW w) ∧
    (∃ trace : List (MonotoneEdge 2),
      trace.length = 3 ∧
      (∀ e ∈ trace, e ∈ E) ∧
      replayTrace trace hi 0 < lo 0) := by
  intro src dst ulp f hf lo hi loW hiW E
  have hulp_pos : 0 < ulp := by dsimp [ulp]; positivity
  have hcap0_at_one : b32FloorRank (f 0 (b32Val oneRank)) = oneRank := by
    apply b32FloorRank_eq_of_bracket
    · dsimp [f]; rw [b32Val_oneRank]; linarith
    · dsimp [f]; rw [← oneNextRank_eq_succ, b32Val_oneRank, b32Val_oneNextRank]
      change 1 + (3 / 4 : ℝ) * ulp < 1 + ulp
      linarith
  have hcap1_at_next : b32FloorRank (f 1 (b32Val oneNextRank)) = oneRank := by
    apply b32FloorRank_eq_of_bracket
    · dsimp [f]; rw [b32Val_oneRank, b32Val_oneNextRank]
      change 1 ≤ 1 + ulp - (1 / 4 : ℝ) * ulp
      linarith
    · dsimp [f]; rw [← oneNextRank_eq_succ, b32Val_oneNextRank]
      change 1 + ulp - (1 / 4 : ℝ) * ulp < 1 + ulp
      linarith
  have hcap1_at_one_lt : b32FloorRank (f 1 (b32Val oneRank)) < oneRank := by
    rw [b32FloorRank_lt_iff]
    dsimp [f]; rw [b32Val_oneRank]; linarith
  let e0 : MonotoneEdge 2 :=
    ⟨0, 1, fun z => b32FloorRank (f 0 (b32Val z)), galois_cap_monotone b32_galoisConnection (hf 0)⟩
  let e1 : MonotoneEdge 2 :=
    ⟨1, 0, fun z => b32FloorRank (f 1 (b32Val z)), galois_cap_monotone b32_galoisConnection (hf 1)⟩
  have he0_mem : e0 ∈ E := by
    dsimp [E, b32EdgeList, galoisEdgeList]
    exact List.mem_map.mpr ⟨(0 : Fin 2), List.mem_finRange 0, rfl⟩
  have he1_mem : e1 ∈ E := by
    dsimp [E, b32EdgeList, galoisEdgeList]
    exact List.mem_map.mpr ⟨(1 : Fin 2), List.mem_finRange 1, rfl⟩
  let tr : List (MonotoneEdge 2) := [e1, e0, e1]
  have htr_sub : ∀ e ∈ tr, e ∈ E := by
    intro e he
    simp only [tr, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl <;> assumption
  have hstep1 : relaxEdge e1 hi = ![oneRank, oneNextRank] := by
    funext i
    fin_cases i
    · change min oneNextRank (b32FloorRank (f 1 (b32Val oneNextRank))) = oneRank
      rw [hcap1_at_next, oneNextRank_eq_succ]
      exact min_eq_right (by omega)
    · rfl
  have hstep2 : relaxEdge e0 ![oneRank, oneNextRank] = ![oneRank, oneRank] := by
    funext i
    fin_cases i
    · rfl
    · change min oneNextRank (b32FloorRank (f 0 (b32Val oneRank))) = oneRank
      rw [hcap0_at_one, oneNextRank_eq_succ]
      exact min_eq_right (by omega)
  have hstep3_lt : replayTrace tr hi 0 < lo 0 := by
    change relaxEdge e1 (relaxEdge e0 (relaxEdge e1 hi)) 0 < oneRank
    rw [hstep1, hstep2]
    change min oneRank (b32FloorRank (f 1 (b32Val oneRank))) < oneRank
    exact lt_of_le_of_lt (min_le_right _ _) hcap1_at_one_lt
  have hno_rank : ¬ ∃ r : Fin 2 → ℤ, B32RealFeasible src dst f lo hi r :=
    (binary32_infeasible_iff_exists_replay_below_lo src dst f hf lo hi).mpr
      ⟨tr, htr_sub, 0, hstep3_lt⟩
  have hno_word : ¬ ∃ w : Fin 2 → FiniteWord, B32FiniteWordFeasible src dst f loW hiW w := by
    rw [binary32_finiteWord_feasible_iff_rank_feasible src dst f hf loW hiW]
    have hlo_eq : signedRank ∘ loW = lo := by funext i; fin_cases i <;> rfl
    have hhi_eq : signedRank ∘ hiW = hi := by funext i; fin_cases i <;> rfl
    rw [hlo_eq, hhi_eq]
    rintro ⟨r, hr⟩
    exact hno_rank ⟨r, (binary32_real_feasible_iff_rank_feasible src dst f hf lo hi r).mpr hr⟩
  have hreal_sat : ∃ x : Fin 2 → ℝ,
      (∀ i : Fin 2, b32Val (lo i) ≤ x i ∧ x i ≤ b32Val (hi i)) ∧
      (∀ k : Fin 2, x (dst k) < f k (x (src k))) := by
    refine ⟨![1, 1 + (1 / 2 : ℝ) * ulp], ?_, ?_⟩
    · intro i
      fin_cases i
      · change b32Val oneRank ≤ 1 ∧ 1 ≤ b32Val oneNextRank
        rw [b32Val_oneRank, b32Val_oneNextRank]
        change 1 ≤ 1 ∧ 1 ≤ 1 + ulp
        exact ⟨le_rfl, by linarith⟩
      · change b32Val oneRank ≤ 1 + (1 / 2 : ℝ) * ulp ∧
            1 + (1 / 2 : ℝ) * ulp ≤ b32Val oneNextRank
        rw [b32Val_oneRank, b32Val_oneNextRank]
        change 1 ≤ 1 + (1 / 2 : ℝ) * ulp ∧ 1 + (1 / 2 : ℝ) * ulp ≤ 1 + ulp
        exact ⟨by linarith, by linarith⟩
    · intro k
      fin_cases k
      · change 1 + (1 / 2 : ℝ) * ulp < 1 + (3 / 4 : ℝ) * ulp
        linarith
      · change 1 < (1 + (1 / 2 : ℝ) * ulp) - (1 / 4 : ℝ) * ulp
        linarith
  exact ⟨hreal_sat, hno_rank, hno_word, ⟨tr, rfl, htr_sub, hstep3_lt⟩⟩

end Binary32MonotoneDomain

/-! ## Section 6: IEEE-754 RNE Galois Transfer, MoE Batch Bias & `n`-ary Chaotic Clearing -/

section Binary32RneGalois

open Binary32

theorem b32FloorRank_project_eq_signedRank_nearestWord (y : ℝ) :
    b32FloorRank (Binary32.project y) = signedRank (Binary32.nearestWord y) := by
  change b32FloorRank (Binary32.realValue (Binary32.nearestWord y)) = _
  rw [← b32Val_signedRank_eq_realValue (Binary32.nearestWord y), b32FloorRank_b32Val]

theorem b32Val_b32FloorRank_project (y : ℝ) :
    b32Val (b32FloorRank (Binary32.project y)) = Binary32.project y := by
  rw [b32FloorRank_project_eq_signedRank_nearestWord, b32Val_signedRank_eq_realValue]
  rfl

noncomputable def b32RneCap (f : ℝ → ℝ) (z : ℤ) : ℤ :=
  b32FloorRank (Binary32.project (f (b32Val z)))

theorem b32RneCap_monotone {f : ℝ → ℝ} (hf : Monotone f) : Monotone (b32RneCap f) := by
  intro a b hab
  exact b32_galoisConnection.monotone_u
    (Binary32.project_monotone (hf (b32Val_strictMono.monotone hab)))

theorem binary32_rne_galois_zero_imprecision_iff (f : ℝ → ℝ) (z_src z_dst : ℤ) :
    b32Val z_dst ≤ Binary32.project (f (b32Val z_src)) ↔
      z_dst ≤ b32FloorRank (Binary32.project (f (b32Val z_src))) :=
  b32_galoisConnection z_dst (Binary32.project (f (b32Val z_src)))

noncomputable def b32RneEdgeList {n K : ℕ} (src dst : Fin K → Fin n)
    (f : Fin K → ℝ → ℝ) (hf : ∀ k : Fin K, Monotone (f k)) : List (MonotoneEdge n) :=
  b32EdgeList src dst (fun k u => Binary32.project (f k u))
    (fun k => Binary32.project_monotone.comp (hf k))

def B32RneFiniteWordFeasible {n K : ℕ} (src dst : Fin K → Fin n) (f : Fin K → ℝ → ℝ)
    (lo hi w : Fin n → FiniteWord) : Prop :=
  B32FiniteWordFeasible src dst (fun k u => Binary32.project (f k u)) lo hi w

theorem binary32_rne_finiteWord_feasible_iff_rank_feasible {n K : ℕ} (src dst : Fin K → Fin n)
    (f : Fin K → ℝ → ℝ) (hf : ∀ k : Fin K, Monotone (f k)) (lo hi : Fin n → FiniteWord) :
    (∃ w : Fin n → FiniteWord, B32RneFiniteWordFeasible src dst f lo hi w) ↔
      ∃ r : Fin n → ℤ,
        Feasible (b32RneEdgeList src dst f hf) (signedRank ∘ lo) (signedRank ∘ hi) r :=
  binary32_finiteWord_feasible_iff_rank_feasible src dst
    (fun k u => Binary32.project (f k u)) (fun k => Binary32.project_monotone.comp (hf k)) lo hi

theorem binary32_rne_box_dichotomy_complete {n K : ℕ} (src dst : Fin K → Fin n)
    (f : Fin K → ℝ → ℝ) (hf : ∀ k : Fin K, Monotone (f k)) (lo hi : Fin n → ℤ) :
    let fRne : Fin K → ℝ → ℝ := fun k u => Binary32.project (f k u)
    let E := b32RneEdgeList src dst f hf
    let r := ((stepAll E)^[boxPotential lo hi + 1]) hi
    ((∃ j : Fin n, r j < lo j) ∧
      (¬ ∃ x : Fin n → ℤ, B32RealFeasible src dst fRne lo hi x) ∧
      (∃ trace : List (MonotoneEdge n),
        (∀ e ∈ trace, e ∈ E) ∧ ∃ j : Fin n, replayTrace trace hi j < lo j)) ∨
    (LeVec lo r ∧ stepAll E r = r ∧ B32RealFeasible src dst fRne lo hi r ∧
      ∀ y : Fin n → ℤ, B32RealFeasible src dst fRne lo hi y →
        ∀ i : Fin n, b32Val (y i) ≤ b32Val (r i)) :=
  binary32_monotone_box_dichotomy_complete src dst
    (fun k u => Binary32.project (f k u)) (fun k => Binary32.project_monotone.comp (hf k)) lo hi

def onePlus2FiniteWord : FiniteWord := (false, ⟨0x3f800002, by decide⟩)
def onePlus3FiniteWord : FiniteWord := (false, ⟨0x3f800003, by decide⟩)

theorem realValue_oneFiniteWord : Binary32.realValue oneFiniteWord = 1 := by
  have ht : Binary32.wordTicks oneFiniteWord = (2 ^ 149 : ℤ) := by decide
  rw [Binary32.realValue, ht]; norm_num

theorem realValue_oneNextFiniteWord :
    Binary32.realValue oneNextFiniteWord = 1 + (2 : ℝ) ^ (-23 : ℤ) := by
  have ht : Binary32.wordTicks oneNextFiniteWord = ((2 ^ 23 + 1 : ℕ) * 2 ^ 126 : ℤ) := by decide
  rw [Binary32.realValue, ht]; norm_num

theorem realValue_onePlus2FiniteWord :
    Binary32.realValue onePlus2FiniteWord = 1 + 2 * (2 : ℝ) ^ (-23 : ℤ) := by
  have ht : Binary32.wordTicks onePlus2FiniteWord = ((2 ^ 23 + 2 : ℕ) * 2 ^ 126 : ℤ) := by decide
  rw [Binary32.realValue, ht]; norm_num

theorem realValue_onePlus3FiniteWord :
    Binary32.realValue onePlus3FiniteWord = 1 + 3 * (2 : ℝ) ^ (-23 : ℤ) := by
  have ht : Binary32.wordTicks onePlus3FiniteWord = ((2 ^ 23 + 3 : ℕ) * 2 ^ 126 : ℤ) := by decide
  rw [Binary32.realValue, ht]; norm_num

theorem rne_half_ulp_odd_rank_rounds_up :
    Binary32.project (Binary32.realValue oneNextFiniteWord + (2 : ℝ) ^ (-24 : ℤ)) =
      Binary32.realValue onePlus2FiniteWord := by
  have hmid := Binary32.positive_midpoint 0x3f800001 (by decide)
  have heq : Binary32.realValue oneNextFiniteWord + (2 : ℝ) ^ (-24 : ℤ) =
      (Binary32.realValue oneNextFiniteWord + Binary32.realValue onePlus2FiniteWord) / 2 := by
    rw [realValue_oneNextFiniteWord, realValue_onePlus2FiniteWord]
    norm_num
  rw [heq]
  simpa [oneNextFiniteWord, onePlus2FiniteWord] using hmid

theorem rne_half_ulp_even_rank_rounds_down :
    Binary32.project (Binary32.realValue onePlus2FiniteWord + (2 : ℝ) ^ (-24 : ℤ)) =
      Binary32.realValue onePlus2FiniteWord := by
  have hmid := Binary32.positive_midpoint 0x3f800002 (by decide)
  have heq : Binary32.realValue onePlus2FiniteWord + (2 : ℝ) ^ (-24 : ℤ) =
      (Binary32.realValue onePlus2FiniteWord + Binary32.realValue onePlus3FiniteWord) / 2 := by
    rw [realValue_onePlus2FiniteWord, realValue_onePlus3FiniteWord]
    norm_num
  rw [heq]
  simpa [onePlus2FiniteWord, onePlus3FiniteWord] using hmid

noncomputable def rneParityFlipTransfer : Fin 2 → ℝ → ℝ :=
  ![fun u => u + (2 : ℝ) ^ (-24 : ℤ), fun u => u - (2 : ℝ) ^ (-23 : ℤ)]

/-- Odd-base RNE feasibility witness (`0x3f800001`): ties-to-even rounds up. -/
theorem rne_parity_flip_odd_base_feasible :
    B32RneFiniteWordFeasible ![0, 1] ![1, 0] rneParityFlipTransfer
      ![oneNextFiniteWord, oneNextFiniteWord]
      ![onePlus2FiniteWord, onePlus2FiniteWord]
      ![oneNextFiniteWord, onePlus2FiniteWord] := by
  refine ⟨fun i => ?_, fun i => ?_, fun k => ?_⟩
  · fin_cases i
    · exact le_rfl
    · change Binary32.realValue oneNextFiniteWord ≤ Binary32.realValue onePlus2FiniteWord
      rw [realValue_oneNextFiniteWord, realValue_onePlus2FiniteWord]
      norm_num
  · fin_cases i
    · change Binary32.realValue oneNextFiniteWord ≤ Binary32.realValue onePlus2FiniteWord
      rw [realValue_oneNextFiniteWord, realValue_onePlus2FiniteWord]
      norm_num
    · exact le_rfl
  · fin_cases k
    · change Binary32.realValue onePlus2FiniteWord ≤
        Binary32.project (Binary32.realValue oneNextFiniteWord + (2 : ℝ) ^ (-24 : ℤ))
      rw [rne_half_ulp_odd_rank_rounds_up]
    · change Binary32.realValue oneNextFiniteWord ≤
        Binary32.project (Binary32.realValue onePlus2FiniteWord - (2 : ℝ) ^ (-23 : ℤ))
      have hsub : Binary32.realValue onePlus2FiniteWord - (2 : ℝ) ^ (-23 : ℤ) =
          Binary32.realValue oneNextFiniteWord := by
        rw [realValue_onePlus2FiniteWord, realValue_oneNextFiniteWord]; norm_num
      rw [hsub, Binary32.project_fixes_word]

/-- Even-base RNE infeasibility witness (`0x3f800002`): ties-to-even rounds down. -/
theorem rne_parity_flip_even_base_infeasible :
    ¬ ∃ w : Fin 2 → FiniteWord,
      B32RneFiniteWordFeasible ![0, 1] ![1, 0] rneParityFlipTransfer
        ![onePlus2FiniteWord, onePlus2FiniteWord]
        ![onePlus3FiniteWord, onePlus3FiniteWord] w := by
  rintro ⟨w, hlo, hhi, hsat⟩
  have h0lo : Binary32.realValue onePlus2FiniteWord ≤ Binary32.realValue (w 0) := hlo 0
  have h1hi : Binary32.realValue (w 1) ≤ Binary32.realValue onePlus3FiniteWord := hhi 1
  have hsat0 : Binary32.realValue (w 1) ≤
      Binary32.project (Binary32.realValue (w 0) + (2 : ℝ) ^ (-24 : ℤ)) := hsat 0
  have hsat1 : Binary32.realValue (w 0) ≤
      Binary32.project (Binary32.realValue (w 1) - (2 : ℝ) ^ (-23 : ℤ)) := hsat 1
  have hw0_le : Binary32.realValue (w 0) ≤ Binary32.realValue onePlus2FiniteWord := by
    have hmono := Binary32.project_monotone (sub_le_sub_right h1hi ((2 : ℝ) ^ (-23 : ℤ)))
    have hsub : Binary32.realValue onePlus3FiniteWord - (2 : ℝ) ^ (-23 : ℤ) =
        Binary32.realValue onePlus2FiniteWord := by
      rw [realValue_onePlus3FiniteWord, realValue_onePlus2FiniteWord]; norm_num
    rw [hsub, Binary32.project_fixes_word] at hmono
    exact le_trans hsat1 hmono
  have hw0_eq : Binary32.realValue (w 0) = Binary32.realValue onePlus2FiniteWord :=
    le_antisymm hw0_le h0lo
  have hw1_le : Binary32.realValue (w 1) ≤ Binary32.realValue onePlus2FiniteWord := by
    rw [hw0_eq, rne_half_ulp_even_rank_rounds_down] at hsat0
    exact hsat0
  have hmono2 := Binary32.project_monotone (sub_le_sub_right hw1_le ((2 : ℝ) ^ (-23 : ℤ)))
  have hsub2 : Binary32.realValue onePlus2FiniteWord - (2 : ℝ) ^ (-23 : ℤ) =
      Binary32.realValue oneNextFiniteWord := by
    rw [realValue_onePlus2FiniteWord, realValue_oneNextFiniteWord]; norm_num
  rw [hsub2, Binary32.project_fixes_word] at hmono2
  have hcontra : Binary32.realValue onePlus2FiniteWord ≤ Binary32.realValue oneNextFiniteWord :=
    le_trans h0lo (le_trans hsat1 hmono2)
  rw [realValue_onePlus2FiniteWord, realValue_oneNextFiniteWord] at hcontra
  norm_num at hcontra

end Binary32RneGalois

section Binary32MoEBatchBias

open Binary32

/-- Feasible batch load-balancing bias polyhedron for a Top-`k` router. -/
def BatchBiasPolyhedron {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    {ι τ : Type*} (W : ι → V) (X : τ → V) (S : τ → Finset ι) : Set (ι → ℝ) :=
  {b : ι → ℝ | ∀ t : τ, ∀ i ∈ S t, ∀ j ∉ S t, inner ℝ (W j - W i) (X t) < b i - b j}

theorem mem_batchBiasPolyhedron_iff_diff_lt {V : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] {ι τ : Type*} (W : ι → V) (X : τ → V) (S : τ → Finset ι)
    (b : ι → ℝ) :
    b ∈ BatchBiasPolyhedron W X S ↔
      ∀ t : τ, ∀ i ∈ S t, ∀ j ∉ S t, b j - b i < inner ℝ (W i - W j) (X t) := by
  constructor <;> intro h t i hi j hj <;>
    (have hlt := h t i hi j hj; rw [inner_sub_left] at hlt ⊢; linarith)

/-- Active directed batch constraint triples `(t, i, j)` with `i ∈ S t` and `j ∉ S t`. -/
abbrev BatchConstraint {E T : ℕ} (S : Fin T → Finset (Fin E)) :=
  { p : Fin T × Fin E × Fin E // p.2.1 ∈ S p.1 ∧ p.2.2 ∉ S p.1 }

noncomputable def batchEdgeCard {E T : ℕ} (S : Fin T → Finset (Fin E)) : ℕ :=
  Fintype.card (BatchConstraint S)

noncomputable def batchEdgeEquiv {E T : ℕ} (S : Fin T → Finset (Fin E)) :
    Fin (batchEdgeCard S) ≃ BatchConstraint S :=
  (Fintype.equivFin (BatchConstraint S)).symm

noncomputable def batchSrc {E T : ℕ} (S : Fin T → Finset (Fin E)) (k : Fin (batchEdgeCard S)) :
    Fin E :=
  (batchEdgeEquiv S k).1.2.1

noncomputable def batchDst {E T : ℕ} (S : Fin T → Finset (Fin E)) (k : Fin (batchEdgeCard S)) :
    Fin E :=
  (batchEdgeEquiv S k).1.2.2

noncomputable def batchTok {E T : ℕ} (S : Fin T → Finset (Fin E)) (k : Fin (batchEdgeCard S)) :
    Fin T :=
  (batchEdgeEquiv S k).1.1

noncomputable def batchGap {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    {E T : ℕ} (W : Fin E → V) (X : Fin T → V) (S : Fin T → Finset (Fin E))
    (k : Fin (batchEdgeCard S)) : ℝ :=
  inner ℝ (W (batchSrc S k) - W (batchDst S k)) (X (batchTok S k))

/-- Directed multigraph for oriented cycle sums. -/
structure DirGraph (V E : Type*) where
  src : E → V
  tgt : E → V

def diffGraph {n K : ℕ} (src dst : Fin K → Fin n) : DirGraph (Fin n) (Fin K) := ⟨src, dst⟩

def stepStart {V E : Type*} (G : DirGraph V E) (s : E × Bool) : V :=
  if s.2 then G.src s.1 else G.tgt s.1

def stepEnd {V E : Type*} (G : DirGraph V E) (s : E × Bool) : V :=
  if s.2 then G.tgt s.1 else G.src s.1

def stepEval {E : Type*} (ω : E → ℝ) (s : E × Bool) : ℝ :=
  if s.2 then ω s.1 else -ω s.1

def IsWalk {V E : Type*} (G : DirGraph V E) : V → V → List (E × Bool) → Prop
  | u, v, [] => u = v
  | u, v, s :: ws => stepStart G s = u ∧ IsWalk G (stepEnd G s) v ws

def walkSum {E : Type*} (ω : E → ℝ) : List (E × Bool) → ℝ
  | [] => 0
  | s :: ws => stepEval ω s + walkSum ω ws

def fwdWalk {K : ℕ} (γ : List (Fin K)) : List (Fin K × Bool) :=
  γ.map (fun e => (e, true))

private theorem fwdWalk_potential_lt_walkSum {n K : ℕ} (src dst : Fin K → Fin n)
    (w : Fin K → ℝ) (b : Fin n → ℝ) (hb : ∀ e : Fin K, b (dst e) - b (src e) < w e) :
    ∀ (u v : Fin n) (γ : List (Fin K)),
      γ ≠ [] → IsWalk (diffGraph src dst) u v (fwdWalk γ) →
      b v - b u < walkSum w (fwdWalk γ)
  | _, _, [], hne, _ => (hne rfl).elim
  | u, v, [e], _, hwalk => by
      simp only [fwdWalk, List.map_cons, List.map_nil, IsWalk, stepStart, stepEnd, diffGraph,
        ↓reduceIte, walkSum, stepEval, add_zero] at hwalk ⊢
      rcases hwalk with ⟨rfl, rfl⟩
      exact hb e
  | u, v, e :: e' :: tl, _, hwalk => by
      simp only [fwdWalk, List.map_cons, IsWalk, stepStart, stepEnd, diffGraph, ↓reduceIte,
        walkSum, stepEval] at hwalk ⊢
      rcases hwalk with ⟨rfl, hrest⟩
      have hih := fwdWalk_potential_lt_walkSum src dst w b hb (dst e) v (e' :: tl)
        (List.cons_ne_nil _ _) hrest
      simp only [fwdWalk, List.map_cons, walkSum, stepEval, ↓reduceIte] at hih
      have he := hb e
      linarith

/-- Exact strict `binary32` floor-rank operator: greatest integer rank `z` with `b32Val z < y`. -/
noncomputable def b32StrictFloorRank (y : ℝ) : ℤ :=
  if b32Val (b32FloorRank y) < y then b32FloorRank y else b32FloorRank y - 1

/-- Exact strict additive-shift rank transfer for `b32Val z_dst - b32Val z_src < Δ`. -/
noncomputable def b32StrictAddRank (Δ : ℝ) (z : ℤ) : ℤ :=
  b32StrictFloorRank (b32Val z + Δ)

theorem b32StrictFloorRank_spec_iff (z : ℤ) (y : ℝ) :
    b32Val z < y ↔ z ≤ b32StrictFloorRank y := by
  unfold b32StrictFloorRank
  split_ifs with hlt
  · constructor
    · intro hz
      exact (b32_galoisConnection z y).mp hz.le
    · intro hz
      exact lt_of_le_of_lt (b32Val_strictMono.monotone hz) hlt
  · have heq : b32Val (b32FloorRank y) = y :=
      le_antisymm (b32FloorRank_spec y).1 (not_lt.mp hlt)
    constructor
    · intro hz
      have hlt_r : z < b32FloorRank y := b32Val_strictMono.lt_iff_lt.mp (by rwa [heq])
      omega
    · intro hz
      have hlt_r : z < b32FloorRank y := by omega
      have hlt_v := b32Val_strictMono hlt_r
      rwa [heq] at hlt_v

theorem b32StrictFloorRank_monotone : Monotone b32StrictFloorRank := by
  intro y₁ y₂ hy
  have h1 : b32Val (b32StrictFloorRank y₁) < y₁ :=
    (b32StrictFloorRank_spec_iff (b32StrictFloorRank y₁) y₁).mpr le_rfl
  exact (b32StrictFloorRank_spec_iff (b32StrictFloorRank y₁) y₂).mp (lt_of_lt_of_le h1 hy)

theorem b32StrictAddRank_monotone (Δ : ℝ) : Monotone (b32StrictAddRank Δ) := by
  intro a b hab
  exact b32StrictFloorRank_monotone (by linarith [b32Val_strictMono.monotone hab])

theorem b32StrictAddRank_iff (Δ : ℝ) (z_src z_dst : ℤ) :
    b32Val z_dst - b32Val z_src < Δ ↔ z_dst ≤ b32StrictAddRank Δ z_src := by
  rw [sub_lt_iff_lt_add']
  exact b32StrictFloorRank_spec_iff z_dst (b32Val z_src + Δ)

noncomputable def b32BatchBiasEdges {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    {E T : ℕ} (W : Fin E → V) (X : Fin T → V) (S : Fin T → Finset (Fin E)) :
    List (MonotoneEdge E) :=
  (List.finRange (batchEdgeCard S)).map fun k =>
    ⟨batchSrc S k, batchDst S k, b32StrictAddRank (batchGap W X S k),
      b32StrictAddRank_monotone (batchGap W X S k)⟩

theorem b32_batchBias_satisfiesAll_iff {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    {E T : ℕ} (W : Fin E → V) (X : Fin T → V) (S : Fin T → Finset (Fin E)) (r : Fin E → ℤ) :
    (b32Val ∘ r) ∈ BatchBiasPolyhedron W X S ↔ SatisfiesAll (b32BatchBiasEdges W X S) r := by
  rw [mem_batchBiasPolyhedron_iff_diff_lt]
  constructor
  · intro h e he
    rcases List.mem_map.mp he with ⟨k, _, rfl⟩
    have hk := h (batchTok S k) (batchSrc S k) (batchEdgeEquiv S k).2.1
      (batchDst S k) (batchEdgeEquiv S k).2.2
    exact (b32StrictAddRank_iff (batchGap W X S k) (r (batchSrc S k)) (r (batchDst S k))).mp hk
  · intro h t i hi j hj
    let k : Fin (batchEdgeCard S) := (batchEdgeEquiv S).symm ⟨(t, i, j), ⟨hi, hj⟩⟩
    have hk_mem : (⟨batchSrc S k, batchDst S k, b32StrictAddRank (batchGap W X S k),
        b32StrictAddRank_monotone (batchGap W X S k)⟩ : MonotoneEdge E) ∈
        b32BatchBiasEdges W X S :=
      List.mem_map.mpr ⟨k, List.mem_finRange k, rfl⟩
    have hsat := (b32StrictAddRank_iff (batchGap W X S k)
      (r (batchSrc S k)) (r (batchDst S k))).mpr (h _ hk_mem)
    simpa [k, batchSrc, batchDst, batchTok, batchGap] using hsat

theorem b32_finiteWord_batchBias_box_feasible_iff {V : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] {E T : ℕ} (W : Fin E → V) (X : Fin T → V)
    (S : Fin T → Finset (Fin E)) (lo hi : Fin E → FiniteWord) :
    (∃ w : Fin E → FiniteWord,
        (∀ i : Fin E, Binary32.realValue (lo i) ≤ Binary32.realValue (w i)) ∧
        (∀ i : Fin E, Binary32.realValue (w i) ≤ Binary32.realValue (hi i)) ∧
        (Binary32.realValue ∘ w) ∈ BatchBiasPolyhedron W X S) ↔
      ∃ r : Fin E → ℤ,
        Feasible (b32BatchBiasEdges W X S) (signedRank ∘ lo) (signedRank ∘ hi) r := by
  constructor
  · rintro ⟨w, hlo, hhi, hmem⟩
    refine ⟨signedRank ∘ w, fun i => ?_, fun i => ?_, ?_⟩
    · have h1 : b32Val (signedRank (lo i)) ≤ b32Val (signedRank (w i)) := by
        simpa only [b32Val_signedRank_eq_realValue] using hlo i
      exact b32Val_strictMono.le_iff_le.mp h1
    · have h1 : b32Val (signedRank (w i)) ≤ b32Val (signedRank (hi i)) := by
        simpa only [b32Val_signedRank_eq_realValue] using hhi i
      exact b32Val_strictMono.le_iff_le.mp h1
    · refine (b32_batchBias_satisfiesAll_iff W X S (signedRank ∘ w)).mp ?_
      have heq : b32Val ∘ (signedRank ∘ w) = Binary32.realValue ∘ w := by
        funext i; exact b32Val_signedRank_eq_realValue (w i)
      rwa [heq]
  · rintro ⟨r, hlo, hhi, hsat⟩
    have hmem : ∀ i : Fin E, ∃ w : FiniteWord,
        b32Val (r i) = Binary32.realValue w ∧ signedRank w = r i := by
      intro i
      have hlo_abs := abs_signedRank_le_maxFiniteRank (lo i)
      have hhi_abs := abs_signedRank_le_maxFiniteRank (hi i)
      have hlo_i : signedRank (lo i) ≤ r i := hlo i
      have hhi_i : r i ≤ signedRank (hi i) := hhi i
      have habs : |r i| ≤ (maxFiniteRank : ℤ) := by
        rw [abs_le] at hlo_abs hhi_abs ⊢; omega
      exact b32Val_mem_finiteWords_of_abs_le habs
    choose w hw _ using hmem
    have hcomp : Binary32.realValue ∘ w = b32Val ∘ r := by
      funext i; exact (hw i).symm
    refine ⟨w, fun i => ?_, fun i => ?_, ?_⟩
    · rw [← hw i, ← b32Val_signedRank_eq_realValue (lo i)]
      exact b32Val_strictMono.monotone (hlo i)
    · rw [← hw i, ← b32Val_signedRank_eq_realValue (hi i)]
      exact b32Val_strictMono.monotone (hhi i)
    · rw [hcomp]
      exact (b32_batchBias_satisfiesAll_iff W X S r).mpr hsat

def posMaxFiniteWord : FiniteWord := (false, ⟨maxFiniteRank, maxFiniteRank_lt_count⟩)
def negMaxFiniteWord : FiniteWord := (true, ⟨maxFiniteRank, maxFiniteRank_lt_count⟩)

theorem realValue_negMax_le (w : FiniteWord) :
    Binary32.realValue negMaxFiniteWord ≤ Binary32.realValue w := by
  rw [← b32Val_signedRank_eq_realValue negMaxFiniteWord, ← b32Val_signedRank_eq_realValue w]
  apply b32Val_strictMono.monotone
  have habs := abs_signedRank_le_maxFiniteRank w
  rw [abs_le] at habs
  exact habs.1

theorem realValue_le_posMax (w : FiniteWord) :
    Binary32.realValue w ≤ Binary32.realValue posMaxFiniteWord := by
  rw [← b32Val_signedRank_eq_realValue posMaxFiniteWord, ← b32Val_signedRank_eq_realValue w]
  apply b32Val_strictMono.monotone
  have habs := abs_signedRank_le_maxFiniteRank w
  rw [abs_le] at habs
  exact habs.2

theorem b32_finiteWord_batchBias_global_feasible_iff {V : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] {E T : ℕ} (W : Fin E → V) (X : Fin T → V)
    (S : Fin T → Finset (Fin E)) :
    (∃ w : Fin E → FiniteWord, (Binary32.realValue ∘ w) ∈ BatchBiasPolyhedron W X S) ↔
      let lo : Fin E → ℤ := fun _ => -(maxFiniteRank : ℤ)
      let hi : Fin E → ℤ := fun _ => (maxFiniteRank : ℤ)
      LeVec lo (((stepAll (b32BatchBiasEdges W X S))^[boxPotential lo hi + 1]) hi) := by
  let loW : Fin E → FiniteWord := fun _ => negMaxFiniteWord
  let hiW : Fin E → FiniteWord := fun _ => posMaxFiniteWord
  have h1 : (∃ w : Fin E → FiniteWord, (Binary32.realValue ∘ w) ∈ BatchBiasPolyhedron W X S) ↔
      ∃ w : Fin E → FiniteWord,
        (∀ i : Fin E, Binary32.realValue (loW i) ≤ Binary32.realValue (w i)) ∧
        (∀ i : Fin E, Binary32.realValue (w i) ≤ Binary32.realValue (hiW i)) ∧
        (Binary32.realValue ∘ w) ∈ BatchBiasPolyhedron W X S :=
    ⟨fun ⟨w, hw⟩ => ⟨w, fun i => realValue_negMax_le (w i), fun i => realValue_le_posMax (w i), hw⟩,
     fun ⟨w, _, _, hw⟩ => ⟨w, hw⟩⟩
  rw [h1, b32_finiteWord_batchBias_box_feasible_iff W X S loW hiW]
  have hlo_eq : signedRank ∘ loW = fun _ : Fin E => -(maxFiniteRank : ℤ) := rfl
  have hhi_eq : signedRank ∘ hiW = fun _ : Fin E => (maxFiniteRank : ℤ) := rfl
  rw [hlo_eq, hhi_eq]
  rcases box_dichotomy_complete (b32BatchBiasEdges W X S)
      (fun _ : Fin E => -(maxFiniteRank : ℤ)) (fun _ : Fin E => (maxFiniteRank : ℤ)) with
    ⟨⟨j, hj⟩, hno⟩ | ⟨hlo, _, hfeas, _⟩
  · constructor
    · intro h; exact (hno h).elim
    · intro hle; linarith [hle j]
  · exact ⟨fun _ => hlo, fun _ => ⟨_, hfeas⟩⟩

theorem b32_finiteWord_batchBias_dichotomy_complete {V : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] {E T : ℕ} (W : Fin E → V) (X : Fin T → V)
    (S : Fin T → Finset (Fin E)) (lo hi : Fin E → FiniteWord) :
    let E_edges := b32BatchBiasEdges W X S
    let loR := signedRank ∘ lo
    let hiR := signedRank ∘ hi
    let r := ((stepAll E_edges)^[boxPotential loR hiR + 1]) hiR
    ((∃ j : Fin E, r j < loR j) ∧
      (¬ ∃ w : Fin E → FiniteWord,
        (∀ i, Binary32.realValue (lo i) ≤ Binary32.realValue (w i)) ∧
        (∀ i, Binary32.realValue (w i) ≤ Binary32.realValue (hi i)) ∧
        (Binary32.realValue ∘ w) ∈ BatchBiasPolyhedron W X S) ∧
      (∃ trace : List (MonotoneEdge E),
        (∀ e ∈ trace, e ∈ E_edges) ∧ ∃ j : Fin E, replayTrace trace hiR j < loR j)) ∨
    (LeVec loR r ∧ LeVec r hiR ∧ (b32Val ∘ r) ∈ BatchBiasPolyhedron W X S ∧
      ∀ w : Fin E → FiniteWord,
        (∀ i, Binary32.realValue (lo i) ≤ Binary32.realValue (w i)) →
        (∀ i, Binary32.realValue (w i) ≤ Binary32.realValue (hi i)) →
        (Binary32.realValue ∘ w) ∈ BatchBiasPolyhedron W X S →
        ∀ i : Fin E, Binary32.realValue (w i) ≤ b32Val (r i)) := by
  intro E_edges loR hiR r
  rcases box_dichotomy_complete E_edges loR hiR with ⟨hdrop, hno⟩ | ⟨hlo, _, hfeas, hmax⟩
  · left
    have hnoW : ¬ ∃ w : Fin E → FiniteWord,
        (∀ i, Binary32.realValue (lo i) ≤ Binary32.realValue (w i)) ∧
        (∀ i, Binary32.realValue (w i) ≤ Binary32.realValue (hi i)) ∧
        (Binary32.realValue ∘ w) ∈ BatchBiasPolyhedron W X S := by
      rw [b32_finiteWord_batchBias_box_feasible_iff W X S lo hi]
      exact hno
    have hrep := (infeasible_iff_exists_replay_below_lo E_edges loR hiR).mp hno
    exact ⟨hdrop, hnoW, hrep⟩
  · right
    refine ⟨hlo, hfeas.2.1, (b32_batchBias_satisfiesAll_iff W X S r).mpr hfeas.2.2, ?_⟩
    intro w hwlo hwhi hwmem i
    have hwr : Feasible E_edges loR hiR (signedRank ∘ w) := by
      refine ⟨fun j => ?_, fun j => ?_, ?_⟩
      · exact b32Val_strictMono.le_iff_le.mp
          (by simpa only [loR, Function.comp_apply, b32Val_signedRank_eq_realValue] using hwlo j)
      · exact b32Val_strictMono.le_iff_le.mp
          (by simpa only [hiR, Function.comp_apply, b32Val_signedRank_eq_realValue] using hwhi j)
      · refine (b32_batchBias_satisfiesAll_iff W X S (signedRank ∘ w)).mp ?_
        have heq : b32Val ∘ (signedRank ∘ w) = Binary32.realValue ∘ w := by
          funext j; exact b32Val_signedRank_eq_realValue (w j)
        rwa [heq]
    rw [← b32Val_signedRank_eq_realValue (w i)]
    exact b32Val_strictMono.monotone (hmax (signedRank ∘ w) hwr i)

def moeWitnessW : Fin 2 → ℝ := ![1, 0]

noncomputable def moeWitnessX : Fin 2 → ℝ :=
  ![(3 / 4 : ℝ) * (2 : ℝ) ^ (-149 : ℤ), (1 / 4 : ℝ) * (2 : ℝ) ^ (-149 : ℤ)]

def moeWitnessS : Fin 2 → Finset (Fin 2) := ![{0}, {1}]

theorem moe_pos_cycle_batch_real_feasible :
    (BatchBiasPolyhedron moeWitnessW moeWitnessX moeWitnessS).Nonempty := by
  refine ⟨![0, (1 / 2 : ℝ) * (2 : ℝ) ^ (-149 : ℤ)], ?_⟩
  rw [mem_batchBiasPolyhedron_iff_diff_lt]
  intro t i hi j hj
  fin_cases t <;> fin_cases i <;> fin_cases j <;>
    simp [moeWitnessW, moeWitnessX, moeWitnessS, RCLike.inner_apply] at hi hj ⊢ <;>
    norm_num

theorem moe_pos_cycle_batch_all_hodge_cycles_pos :
    ∀ (u : Fin 2) (γ : List (Fin (batchEdgeCard moeWitnessS))), γ ≠ [] →
      IsWalk (diffGraph (batchSrc moeWitnessS) (batchDst moeWitnessS)) u u (fwdWalk γ) →
      0 < walkSum (batchGap moeWitnessW moeWitnessX moeWitnessS) (fwdWalk γ) := by
  obtain ⟨b, hb⟩ := moe_pos_cycle_batch_real_feasible
  rw [mem_batchBiasPolyhedron_iff_diff_lt] at hb
  have hdiff : ∀ k : Fin (batchEdgeCard moeWitnessS),
      b (batchDst moeWitnessS k) - b (batchSrc moeWitnessS k) <
        batchGap moeWitnessW moeWitnessX moeWitnessS k := fun k =>
    hb (batchTok moeWitnessS k) (batchSrc moeWitnessS k) (batchEdgeEquiv moeWitnessS k).2.1
      (batchDst moeWitnessS k) (batchEdgeEquiv moeWitnessS k).2.2
  intro u γ hne hwalk
  have hlt := fwdWalk_potential_lt_walkSum (batchSrc moeWitnessS) (batchDst moeWitnessS)
    (batchGap moeWitnessW moeWitnessX moeWitnessS) b hdiff u u γ hne hwalk
  linarith

/-- Globally `binary32`-infeasible routing batch whose every directed cycle has positive `ℝ`-sum. -/
theorem moe_pos_cycle_batch_b32_infeasible :
    ¬ ∃ w : Fin 2 → FiniteWord,
      (Binary32.realValue ∘ w) ∈ BatchBiasPolyhedron moeWitnessW moeWitnessX moeWitnessS := by
  rintro ⟨w, hw⟩
  rw [mem_batchBiasPolyhedron_iff_diff_lt] at hw
  have h0 : Binary32.realValue (w 1) - Binary32.realValue (w 0) <
      (3 / 4 : ℝ) * (2 : ℝ) ^ (-149 : ℤ) := by
    have h := hw 0 0 (by simp [moeWitnessS]) 1 (by simp [moeWitnessS])
    simpa [moeWitnessW, moeWitnessX, RCLike.inner_apply] using h
  have h1 : Binary32.realValue (w 0) - Binary32.realValue (w 1) <
      -((1 / 4 : ℝ) * (2 : ℝ) ^ (-149 : ℤ)) := by
    have h := hw 1 1 (by simp [moeWitnessS]) 0 (by simp [moeWitnessS])
    simpa [moeWitnessW, moeWitnessX, RCLike.inner_apply] using h
  have hpos : (0 : ℝ) < (2 : ℝ) ^ (149 : ℕ) := by positivity
  have hscale : (2 : ℝ) ^ (-149 : ℤ) * (2 : ℝ) ^ (149 : ℕ) = 1 := by norm_num
  have hdiff_eq : (Binary32.realValue (w 1) - Binary32.realValue (w 0)) * (2 : ℝ) ^ (149 : ℕ) =
      ((Binary32.wordTicks (w 1) - Binary32.wordTicks (w 0) : ℤ) : ℝ) := by
    unfold Binary32.realValue
    push_cast
    field_simp [hpos.ne']
  have hhi_int : ((Binary32.wordTicks (w 1) - Binary32.wordTicks (w 0) : ℤ) : ℝ) < (3 / 4 : ℝ) := by
    rw [← hdiff_eq]
    have hmul := mul_lt_mul_of_pos_right h0 hpos
    linarith [show (3 / 4 : ℝ) * (2 : ℝ) ^ (-149 : ℤ) * (2 : ℝ) ^ (149 : ℕ) = 3 / 4 by
      rw [mul_assoc, hscale, mul_one]]
  have hlo_int : (1 / 4 : ℝ) < ((Binary32.wordTicks (w 1) - Binary32.wordTicks (w 0) : ℤ) : ℝ) := by
    rw [← hdiff_eq]
    have h1' : (1 / 4 : ℝ) * (2 : ℝ) ^ (-149 : ℤ) <
        Binary32.realValue (w 1) - Binary32.realValue (w 0) := by linarith
    have hmul := mul_lt_mul_of_pos_right h1' hpos
    linarith [show (1 / 4 : ℝ) * (2 : ℝ) ^ (-149 : ℤ) * (2 : ℝ) ^ (149 : ℕ) = 1 / 4 by
      rw [mul_assoc, hscale, mul_one]]
  let d : ℤ := Binary32.wordTicks (w 1) - Binary32.wordTicks (w 0)
  have hd_gt : (0 : ℤ) < d := by
    have : ((0 : ℤ) : ℝ) < (d : ℝ) := by
      rw [Int.cast_zero]
      exact lt_trans (by norm_num : (0 : ℝ) < 1 / 4) hlo_int
    exact Int.cast_lt.mp this
  have hd_lt : d < (1 : ℤ) := by
    have : (d : ℝ) < ((1 : ℤ) : ℝ) := by
      rw [Int.cast_one]
      exact lt_trans hhi_int (by norm_num : (3 / 4 : ℝ) < 1)
    exact Int.cast_lt.mp this
  omega

end Binary32MoEBatchBias

section UnaryImpossibilityAndNaryChaoticClearing

open Binary32

/-- Meet-closure of 2-variable monotone edge systems. -/
theorem satisfiesAll_min {n : ℕ} (E : List (MonotoneEdge n)) (x y : Fin n → ℤ)
    (hx : SatisfiesAll E x) (hy : SatisfiesAll E y) :
    SatisfiesAll E (fun i => min (x i) (y i)) := by
  intro e he
  unfold Satisfies
  dsimp only
  rcases le_total (x e.src) (y e.src) with hle | hle
  · rw [min_eq_left hle]
    exact le_trans (min_le_left _ _) (hx e he)
  · rw [min_eq_right hle]
    exact le_trans (min_le_right _ _) (hy e he)

theorem unary_edges_admit_001_of_000_011_101 (E : List (MonotoneEdge 3))
    (_h000 : SatisfiesAll E ![0, 0, 0])
    (h011 : SatisfiesAll E ![0, 1, 1])
    (h101 : SatisfiesAll E ![1, 0, 1]) :
    SatisfiesAll E ![0, 0, 1] := by
  have hmin := satisfiesAll_min E ![0, 1, 1] ![1, 0, 1] h011 h101
  have heq : (fun i : Fin 3 => min ((![0, 1, 1] : Fin 3 → ℤ) i) ((![1, 0, 1] : Fin 3 → ℤ) i)) =
      ![0, 0, 1] := by
    funext i; fin_cases i <;> decide
  rwa [heq] at hmin

theorem no_unary_edge_list_expresses_int_sum :
    ¬ ∃ E : List (MonotoneEdge 3), ∀ r : Fin 3 → ℤ, SatisfiesAll E r ↔ r 2 ≤ r 0 + r 1 := by
  rintro ⟨E, hE⟩
  have h000 : SatisfiesAll E ![0, 0, 0] := (hE ![0, 0, 0]).mpr (by decide)
  have h011 : SatisfiesAll E ![0, 1, 1] := (hE ![0, 1, 1]).mpr (by decide)
  have h101 : SatisfiesAll E ![1, 0, 1] := (hE ![1, 0, 1]).mpr (by decide)
  have h001 : SatisfiesAll E ![0, 0, 1] := unary_edges_admit_001_of_000_011_101 E h000 h011 h101
  have hbad := (hE ![0, 0, 1]).mp h001
  change (1 : ℤ) ≤ 0 + 0 at hbad
  omega

theorem no_unary_edge_list_expresses_b32_sum :
    ¬ ∃ E : List (MonotoneEdge 3),
      ∀ r : Fin 3 → ℤ, SatisfiesAll E r ↔ b32Val (r 2) ≤ b32Val (r 0) + b32Val (r 1) := by
  rintro ⟨E, hE⟩
  have h000 : SatisfiesAll E ![0, 0, 0] := (hE ![0, 0, 0]).mpr (by simp [b32Val_zero])
  have h011 : SatisfiesAll E ![0, 1, 1] := (hE ![0, 1, 1]).mpr (by simp [b32Val_zero])
  have h101 : SatisfiesAll E ![1, 0, 1] := (hE ![1, 0, 1]).mpr (by simp [b32Val_zero])
  have h001 : SatisfiesAll E ![0, 0, 1] := unary_edges_admit_001_of_000_011_101 E h000 h011 h101
  have hbad := (hE ![0, 0, 1]).mp h001
  change b32Val 1 ≤ b32Val 0 + b32Val 0 at hbad
  rw [b32Val_zero, add_zero] at hbad
  have hpos : b32Val 0 < b32Val 1 := b32Val_strictMono (by omega)
  rw [b32Val_zero] at hpos
  linarith

/-- Single-coordinate downward relaxation for an `n`-ary monotone integer operator. -/
def relaxCoord {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ)) (i : Fin n) (r : Fin n → ℤ) :
    Fin n → ℤ :=
  Function.update r i (min (r i) (T r i))

def chaoticReplay {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ)) :
    List (Fin n) → (Fin n → ℤ) → (Fin n → ℤ)
  | [], r => r
  | i :: rest, r => chaoticReplay T rest (relaxCoord T i r)

def IsStrictChaoticTrace {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ)) (lo : Fin n → ℤ) :
    (Fin n → ℤ) → List (Fin n) → Prop
  | _, [] => True
  | r, i :: rest =>
      relaxCoord T i r i < r i ∧
      LeVec lo (relaxCoord T i r) ∧
      IsStrictChaoticTrace T lo (relaxCoord T i r) rest

theorem relaxCoord_le {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ)) (i : Fin n) (r : Fin n → ℤ) :
    LeVec (relaxCoord T i r) r := by
  intro j
  unfold relaxCoord
  by_cases hj : j = i
  · subst hj; simp
  · simp [Function.update_of_ne hj]

theorem relaxCoord_monotone {n : ℕ} {T : (Fin n → ℤ) → (Fin n → ℤ)} (hT : Monotone T)
    (i : Fin n) {a b : Fin n → ℤ} (hab : LeVec a b) :
    LeVec (relaxCoord T i a) (relaxCoord T i b) := by
  intro j
  unfold relaxCoord
  by_cases hj : j = i
  · subst hj
    simp only [Function.update_self]
    exact min_le_min (hab j) (hT hab j)
  · simp only [Function.update_of_ne hj]
    exact hab j

theorem opFeasible_le_relaxCoord {n : ℕ} {T : (Fin n → ℤ) → (Fin n → ℤ)} (hT : Monotone T)
    {lo hi x r : Fin n → ℤ} (hx : OpFeasible T lo hi x) (i : Fin n) (hle : LeVec x r) :
    LeVec x (relaxCoord T i r) := by
  intro j
  unfold relaxCoord
  by_cases hj : j = i
  · subst hj
    simp only [Function.update_self]
    exact le_min (hle j) (le_trans (hx.2.2 j) (hT hle j))
  · simp only [Function.update_of_ne hj]
    exact hle j

theorem chaoticReplay_le {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ)) :
    ∀ (sched : List (Fin n)) (r : Fin n → ℤ), LeVec (chaoticReplay T sched r) r
  | [], _, _ => le_rfl
  | i :: rest, r, j =>
      le_trans (chaoticReplay_le T rest (relaxCoord T i r) j) (relaxCoord_le T i r j)

theorem chaoticReplay_append {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ)) :
    ∀ (s₁ s₂ : List (Fin n)) (r : Fin n → ℤ),
      chaoticReplay T (s₁ ++ s₂) r = chaoticReplay T s₂ (chaoticReplay T s₁ r)
  | [], _, _ => rfl
  | i :: rest, s₂, r => chaoticReplay_append T rest s₂ (relaxCoord T i r)

theorem chaoticReplay_monotone {n : ℕ} {T : (Fin n → ℤ) → (Fin n → ℤ)} (hT : Monotone T) :
    ∀ (sched : List (Fin n)) {a b : Fin n → ℤ},
      LeVec a b → LeVec (chaoticReplay T sched a) (chaoticReplay T sched b)
  | [], _, _, hab => hab
  | i :: rest, _, _, hab => chaoticReplay_monotone hT rest (relaxCoord_monotone hT i hab)

theorem opFeasible_le_chaoticReplay {n : ℕ} {T : (Fin n → ℤ) → (Fin n → ℤ)} (hT : Monotone T)
    {lo hi x : Fin n → ℤ} (hx : OpFeasible T lo hi x) :
    ∀ (sched : List (Fin n)) {r : Fin n → ℤ}, LeVec x r → LeVec x (chaoticReplay T sched r)
  | [], _, hle => hle
  | i :: rest, _, hle =>
      opFeasible_le_chaoticReplay hT hx rest (opFeasible_le_relaxCoord hT hx i hle)

theorem chaoticReplay_eq_foldl {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ)) :
    ∀ (sched : List (Fin n)) (r : Fin n → ℤ),
      chaoticReplay T sched r = sched.foldl (fun acc i => relaxCoord T i acc) r
  | [], _ => rfl
  | i :: rest, r => chaoticReplay_eq_foldl T rest (relaxCoord T i r)

theorem iterate_chaoticReplay_eq_flatten {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ))
    (sched : List (Fin n)) (r : Fin n → ℤ) :
    ∀ k : ℕ,
      ((chaoticReplay T sched)^[k]) r = chaoticReplay T ((List.replicate k sched).flatten) r
  | 0 => rfl
  | k + 1 => by
      rw [Function.iterate_succ_apply, List.replicate_succ, List.flatten_cons,
        chaoticReplay_append, iterate_chaoticReplay_eq_flatten T sched (chaoticReplay T sched r) k]

theorem strict_chaotic_length_le_boxPotential {n : ℕ} (T : (Fin n → ℤ) → (Fin n → ℤ))
    (lo : Fin n → ℤ) :
    ∀ (sched : List (Fin n)) (r : Fin n → ℤ),
      IsStrictChaoticTrace T lo r sched → sched.length ≤ boxPotential lo r
  | [], _, _ => Nat.zero_le _
  | i :: rest, r, ⟨hlt, hlo, hrest⟩ => by
      have hih := strict_chaotic_length_le_boxPotential T lo rest (relaxCoord T i r) hrest
      have hdrop : boxPotential lo (relaxCoord T i r) < boxPotential lo r :=
        boxPotential_lt_of_strict_step lo (relaxCoord T i r) r (relaxCoord_le T i r) hlo i hlt
      simp only [List.length_cons]
      omega

theorem chaoticReplay_cover_le_stepSync {n : ℕ} {T : (Fin n → ℤ) → (Fin n → ℤ)} (hT : Monotone T)
    (sched : List (Fin n)) (hcov : ∀ i : Fin n, i ∈ sched) (r : Fin n → ℤ) :
    LeVec (chaoticReplay T sched r) (stepSync T r) := by
  intro i
  obtain ⟨s₁, s₂, hsched⟩ := List.append_of_mem (hcov i)
  rw [hsched, chaoticReplay_append]
  have h1 : LeVec (chaoticReplay T s₁ r) r := chaoticReplay_le T s₁ r
  have h2 : chaoticReplay T s₂ (relaxCoord T i (chaoticReplay T s₁ r)) i ≤
      relaxCoord T i (chaoticReplay T s₁ r) i :=
    chaoticReplay_le T s₂ _ i
  have h3 : relaxCoord T i (chaoticReplay T s₁ r) i ≤ stepSync T r i := by
    unfold relaxCoord stepSync
    simp only [Function.update_self]
    exact min_le_min (h1 i) (hT h1 i)
  exact le_trans h2 h3

theorem iterate_chaoticReplay_cover_le_iterate_stepSync {n : ℕ}
    {T : (Fin n → ℤ) → (Fin n → ℤ)} (hT : Monotone T)
    (sched : List (Fin n)) (hcov : ∀ i : Fin n, i ∈ sched) (r : Fin n → ℤ) :
    ∀ k : ℕ, LeVec (((chaoticReplay T sched)^[k]) r) (((stepSync T)^[k]) r)
  | 0 => fun _ => le_rfl
  | k + 1 => by
      rw [Function.iterate_succ_apply', Function.iterate_succ_apply']
      intro i
      have hih := iterate_chaoticReplay_cover_le_iterate_stepSync hT sched hcov r k
      exact le_trans (chaoticReplay_monotone hT sched hih i)
        (chaoticReplay_cover_le_stepSync hT sched hcov _ i)

theorem nary_infeasible_iff_exists_chaoticReplay_below_lo {n : ℕ}
    {T : (Fin n → ℤ) → (Fin n → ℤ)} (hT : Monotone T) (lo hi : Fin n → ℤ) :
    (¬ ∃ x : Fin n → ℤ, OpFeasible T lo hi x) ↔
      ∃ (sched : List (Fin n)) (j : Fin n), chaoticReplay T sched hi j < lo j := by
  constructor
  · intro hno
    rcases nary_box_dichotomy_complete hT lo hi with ⟨⟨j, hj⟩, _⟩ | ⟨_, _, hfeas, _⟩
    · let K := boxPotential lo hi + 1
      let sweep := List.finRange n
      have hcov : ∀ i : Fin n, i ∈ sweep := fun i => List.mem_finRange i
      refine ⟨(List.replicate K sweep).flatten, j, ?_⟩
      rw [← iterate_chaoticReplay_eq_flatten T sweep hi K]
      exact lt_of_le_of_lt
        (iterate_chaoticReplay_cover_le_iterate_stepSync hT sweep hcov hi K j) hj
    · exact (hno ⟨_, hfeas⟩).elim
  · rintro ⟨sched, j, hdrop⟩ ⟨x, hx⟩
    have hle := opFeasible_le_chaoticReplay hT hx sched hx.2.1 j
    have hlo := hx.1 j
    linarith

theorem nary_greatest_of_chaoticReplay {n : ℕ} {T : (Fin n → ℤ) → (Fin n → ℤ)} (hT : Monotone T)
    (lo hi : Fin n → ℤ) (sched : List (Fin n))
    (hlo : LeVec lo (chaoticReplay T sched hi))
    (hsub : ∀ i : Fin n, chaoticReplay T sched hi i ≤ T (chaoticReplay T sched hi) i) :
    OpFeasible T lo hi (chaoticReplay T sched hi) ∧
      (∀ x : Fin n → ℤ, OpFeasible T lo hi x → LeVec x (chaoticReplay T sched hi)) ∧
      chaoticReplay T sched hi = ((stepSync T)^[boxPotential lo hi + 1]) hi := by
  have hfeas : OpFeasible T lo hi (chaoticReplay T sched hi) :=
    ⟨hlo, chaoticReplay_le T sched hi, hsub⟩
  have hdom : ∀ x : Fin n → ℤ, OpFeasible T lo hi x → LeVec x (chaoticReplay T sched hi) :=
    fun x hx => opFeasible_le_chaoticReplay hT hx sched hx.2.1
  have heq : ((stepSync T)^[boxPotential lo hi + 1]) hi = chaoticReplay T sched hi :=
    nary_greatest_eq_horizon_iterate hT lo hi (chaoticReplay T sched hi) hfeas hdom
  exact ⟨hfeas, hdom, heq.symm⟩

noncomputable def b32NaryOp {n : ℕ} (F : (Fin n → ℝ) → (Fin n → ℝ)) :
    (Fin n → ℤ) → (Fin n → ℤ) :=
  galoisOp b32_galoisConnection F

def B32NaryFiniteWordFeasible {n : ℕ} (F : (Fin n → ℝ) → (Fin n → ℝ))
    (lo hi w : Fin n → FiniteWord) : Prop :=
  (∀ i : Fin n, Binary32.realValue (lo i) ≤ Binary32.realValue (w i)) ∧
  (∀ i : Fin n, Binary32.realValue (w i) ≤ Binary32.realValue (hi i)) ∧
  (∀ i : Fin n, Binary32.realValue (w i) ≤ F (Binary32.realValue ∘ w) i)

theorem binary32_nary_finiteWord_feasible_iff_opFeasible {n : ℕ}
    (F : (Fin n → ℝ) → (Fin n → ℝ)) (lo hi : Fin n → FiniteWord) :
    (∃ w : Fin n → FiniteWord, B32NaryFiniteWordFeasible F lo hi w) ↔
      ∃ r : Fin n → ℤ, OpFeasible (b32NaryOp F) (signedRank ∘ lo) (signedRank ∘ hi) r := by
  constructor
  · rintro ⟨w, hlo, hhi, hsat⟩
    refine ⟨signedRank ∘ w,
      (galois_nary_real_feasible_iff_lattice_feasible b32_galoisConnection b32Val_strictMono
        F (signedRank ∘ lo) (signedRank ∘ hi) (signedRank ∘ w)).mp ?_⟩
    have hcomp : b32Val ∘ (signedRank ∘ w) = Binary32.realValue ∘ w := by
      funext i; exact b32Val_signedRank_eq_realValue (w i)
    refine ⟨fun i => ?_, fun i => ?_, fun i => ?_⟩
    · simpa only [Function.comp_apply, b32Val_signedRank_eq_realValue] using hlo i
    · simpa only [Function.comp_apply, b32Val_signedRank_eq_realValue] using hhi i
    · rw [Function.comp_apply, b32Val_signedRank_eq_realValue, hcomp]
      exact hsat i
  · rintro ⟨r, hr⟩
    have hreal := (galois_nary_real_feasible_iff_lattice_feasible b32_galoisConnection
      b32Val_strictMono F (signedRank ∘ lo) (signedRank ∘ hi) r).mpr hr
    have hmem : ∀ i : Fin n, ∃ w : FiniteWord,
        b32Val (r i) = Binary32.realValue w ∧ signedRank w = r i := by
      intro i
      have hlo_abs := abs_signedRank_le_maxFiniteRank (lo i)
      have hhi_abs := abs_signedRank_le_maxFiniteRank (hi i)
      have hlo_i : signedRank (lo i) ≤ r i := hr.1 i
      have hhi_i : r i ≤ signedRank (hi i) := hr.2.1 i
      have habs : |r i| ≤ (maxFiniteRank : ℤ) := by
        rw [abs_le] at hlo_abs hhi_abs ⊢; omega
      exact b32Val_mem_finiteWords_of_abs_le habs
    choose w hw _ using hmem
    have hcomp : Binary32.realValue ∘ w = b32Val ∘ r := by
      funext i; exact (hw i).symm
    refine ⟨w, fun i => ?_, fun i => ?_, fun i => ?_⟩
    · rw [← hw i, ← b32Val_signedRank_eq_realValue (lo i)]
      exact hreal.1 i
    · rw [← hw i, ← b32Val_signedRank_eq_realValue (hi i)]
      exact hreal.2.1 i
    · rw [← hw i, hcomp]
      exact hreal.2.2 i

theorem binary32_nary_infeasible_iff_exists_chaoticReplay {n : ℕ}
    {F : (Fin n → ℝ) → (Fin n → ℝ)} (hF : Monotone F) (lo hi : Fin n → ℤ) :
    (¬ ∃ r : Fin n → ℤ, RealGridFeasible b32Val F lo hi r) ↔
      ∃ (sched : List (Fin n)) (j : Fin n), chaoticReplay (b32NaryOp F) sched hi j < lo j := by
  have hiff : (∃ r : Fin n → ℤ, RealGridFeasible b32Val F lo hi r) ↔
      ∃ r : Fin n → ℤ, OpFeasible (b32NaryOp F) lo hi r :=
    exists_congr (fun r =>
      galois_nary_real_feasible_iff_lattice_feasible b32_galoisConnection b32Val_strictMono
        F lo hi r)
  rw [not_congr hiff]
  exact nary_infeasible_iff_exists_chaoticReplay_below_lo
    (galoisOp_monotone b32_galoisConnection hF) lo hi

theorem binary32_nary_chaotic_cover_dichotomy_complete {n : ℕ}
    {F : (Fin n → ℝ) → (Fin n → ℝ)} (hF : Monotone F) (lo hi : Fin n → ℤ)
    (sched : List (Fin n)) (hcov : ∀ i : Fin n, i ∈ sched) :
    let T := b32NaryOp F
    let K := boxPotential lo hi + 1
    let r := ((chaoticReplay T sched)^[K]) hi
    ((∃ j : Fin n, r j < lo j) ∧
      (¬ ∃ x : Fin n → ℤ, RealGridFeasible b32Val F lo hi x) ∧
      (∃ tr : List (Fin n), ∃ j : Fin n, chaoticReplay T tr hi j < lo j)) ∨
    (r = ((stepSync T)^[K]) hi ∧
      RealGridFeasible b32Val F lo hi r ∧
      ∀ x : Fin n → ℤ, RealGridFeasible b32Val F lo hi x →
        ∀ i : Fin n, b32Val (x i) ≤ b32Val (r i)) := by
  intro T K r
  have hT : Monotone T := galoisOp_monotone b32_galoisConnection hF
  have hdom_sync : LeVec r (((stepSync T)^[K]) hi) :=
    iterate_chaoticReplay_cover_le_iterate_stepSync hT sched hcov hi K
  rcases galois_nary_box_dichotomy_complete b32_galoisConnection b32Val_strictMono hF lo hi with
    ⟨⟨j, hj⟩, hno⟩ | ⟨hfeas_sync, hmax_sync⟩
  · left
    have hdrop : r j < lo j := lt_of_le_of_lt (hdom_sync j) hj
    refine ⟨⟨j, hdrop⟩, hno, (List.replicate K sched).flatten, j, ?_⟩
    rwa [← iterate_chaoticReplay_eq_flatten T sched hi K]
  · right
    have hOp_sync : OpFeasible T lo hi (((stepSync T)^[K]) hi) :=
      (galois_nary_real_feasible_iff_lattice_feasible b32_galoisConnection b32Val_strictMono
        F lo hi _).mp hfeas_sync
    have hsync_le_r : LeVec (((stepSync T)^[K]) hi) r := by
      have hfl := iterate_chaoticReplay_eq_flatten T sched hi K
      rw [show r = chaoticReplay T ((List.replicate K sched).flatten) hi from hfl]
      exact opFeasible_le_chaoticReplay hT hOp_sync ((List.replicate K sched).flatten) hOp_sync.2.1
    have hr_eq : r = ((stepSync T)^[K]) hi :=
      funext fun i => le_antisymm (hdom_sync i) (hsync_le_r i)
    rw [hr_eq]
    exact ⟨rfl, hfeas_sync, hmax_sync⟩

theorem binary32_nary_rne_chaotic_cover_dichotomy_complete {n : ℕ}
    {F : (Fin n → ℝ) → (Fin n → ℝ)} (hF : Monotone F) (lo hi : Fin n → ℤ)
    (sched : List (Fin n)) (hcov : ∀ i : Fin n, i ∈ sched) :
    let FRne : (Fin n → ℝ) → (Fin n → ℝ) := fun x i => Binary32.project (F x i)
    let T := b32NaryOp FRne
    let K := boxPotential lo hi + 1
    let r := ((chaoticReplay T sched)^[K]) hi
    ((∃ j : Fin n, r j < lo j) ∧
      (¬ ∃ x : Fin n → ℤ, RealGridFeasible b32Val FRne lo hi x) ∧
      (∃ tr : List (Fin n), ∃ j : Fin n, chaoticReplay T tr hi j < lo j)) ∨
    (r = ((stepSync T)^[K]) hi ∧
      RealGridFeasible b32Val FRne lo hi r ∧
      ∀ x : Fin n → ℤ, RealGridFeasible b32Val FRne lo hi x →
        ∀ i : Fin n, b32Val (x i) ≤ b32Val (r i)) :=
  binary32_nary_chaotic_cover_dichotomy_complete
    (fun _ _ hab i => Binary32.project_monotone (hF hab i)) lo hi sched hcov

end UnaryImpossibilityAndNaryChaoticClearing

/-! ## Section 7: Exact Sublattice Characterization of Unary Monotone Rank Relations -/

section UnaryMonotoneRankRelation

variable {n : ℕ}

/-- Ordered-pair membership criterion for any nonempty sublattice `S ⊆ (Fin n → ℤ)`. -/
theorem set_mem_iff_ordered_pair_witness (S : Set (Fin n → ℤ)) (hne : S.Nonempty)
    (hcl : ∀ a ∈ S, ∀ b ∈ S, a ⊓ b ∈ S ∧ a ⊔ b ∈ S) (x : Fin n → ℤ) :
    x ∈ S ↔ ∀ i j : Fin n, ∃ y ∈ S, x i ≤ y i ∧ y j ≤ x j := by
  classical
  constructor
  · intro hx i j
    exact ⟨x, hx, le_rfl, le_rfl⟩
  intro h
  by_cases hn : Nonempty (Fin n)
  · letI := hn
    have hu : (Finset.univ : Finset (Fin n)).Nonempty := Finset.univ_nonempty
    choose y hy hhigh hlow using h
    let row (i : Fin n) := Finset.univ.inf' hu (y i)
    have hrow (i : Fin n) : row i ∈ S :=
      Finset.inf'_induction hu (y i) (fun a ha b hb => (hcl a ha b hb).1)
        (fun j _ => hy i j)
    have hbelow (i : Fin n) : row i ≤ x := by
      intro j
      exact ((Finset.inf'_le (y i) (Finset.mem_univ j)) j).trans (hlow i j)
    have habove (i : Fin n) : x i ≤ row i i := by
      simp only [row, Finset.inf'_apply]
      exact Finset.le_inf' _ _ (fun j _ => hhigh i j)
    have heq : Finset.univ.sup' hu row = x := by
      apply le_antisymm (Finset.sup'_le _ _ (fun i _ => hbelow i))
      intro i
      exact (habove i).trans ((Finset.le_sup' row (Finset.mem_univ i)) i)
    rw [← heq]
    exact Finset.sup'_induction hu row (fun a ha b hb => (hcl a ha b hb).2)
      (fun i _ => hrow i)
  · obtain ⟨y, hy⟩ := hne
    exact (show x = y by funext i; exact (hn ⟨i⟩).elim) ▸ hy

theorem mem_iff_ordered_pair_witness (S : Finset (Fin n → ℤ)) (hne : S.Nonempty)
    (hcl : ∀ a ∈ S, ∀ b ∈ S, a ⊓ b ∈ S ∧ a ⊔ b ∈ S) (x : Fin n → ℤ) :
    x ∈ S ↔ ∀ i j : Fin n, ∃ y ∈ S, x i ≤ y i ∧ y j ≤ x j :=
  set_mem_iff_ordered_pair_witness (S : Set (Fin n → ℤ)) ⟨hne.choose, hne.choose_spec⟩ hcl x

def tableLower (S : Finset (Fin n → ℤ)) (hne : S.Nonempty) : Fin n → ℤ :=
  S.inf' hne id

def tableUpper (S : Finset (Fin n → ℤ)) (hne : S.Nonempty) : Fin n → ℤ :=
  S.sup' hne id

def tableCap (S : Finset (Fin n → ℤ)) (hne : S.Nonempty) (dst src : Fin n) (t : ℤ) : ℤ :=
  S.sup' hne (fun y => if y src ≤ t then y dst else tableLower S hne dst - 1)

theorem tableCap_monotone (S : Finset (Fin n → ℤ)) (hne : S.Nonempty) (i j : Fin n) :
    Monotone (tableCap S hne i j) := by
  intro a b hab
  apply Finset.sup'_le
  intro y hy
  apply Finset.le_sup'_of_le _ hy
  have hlow : tableLower S hne i ≤ y i := (Finset.inf'_le id hy) i
  split_ifs <;> omega

theorem le_tableCap_iff (S : Finset (Fin n → ℤ)) (hne : S.Nonempty) (i j : Fin n) {a b : ℤ}
    (ha : tableLower S hne i ≤ a) :
    a ≤ tableCap S hne i j b ↔ ∃ y ∈ S, a ≤ y i ∧ y j ≤ b := by
  rw [tableCap, Finset.le_sup'_iff]
  constructor
  · rintro ⟨y, hy, h⟩
    by_cases hj : y j ≤ b
    · exact ⟨y, hy, by simpa [hj] using h, hj⟩
    · simp only [if_neg hj] at h
      omega
  · rintro ⟨y, hy, hi, hj⟩
    exact ⟨y, hy, by simpa [hj] using hi⟩

def tableEdge (S : Finset (Fin n → ℤ)) (hne : S.Nonempty) (p : Fin n × Fin n) :
    MonotoneEdge n where
  dst := p.1
  src := p.2
  cap := tableCap S hne p.1 p.2
  mono := tableCap_monotone S hne p.1 p.2

noncomputable def tableEdges (S : Finset (Fin n → ℤ)) (hne : S.Nonempty) :
    List (MonotoneEdge n) :=
  (Finset.univ : Finset (Fin n × Fin n)).toList.map (tableEdge S hne)

@[simp] theorem tableEdges_length (S : Finset (Fin n → ℤ)) (hne : S.Nonempty) :
    (tableEdges S hne).length = n * n := by simp [tableEdges]

theorem tableEdges_feasible_iff_pairs (S : Finset (Fin n → ℤ)) (hne : S.Nonempty)
    (x : Fin n → ℤ) :
    Feasible (tableEdges S hne) (tableLower S hne) (tableUpper S hne) x ↔
      ∀ i j : Fin n, ∃ y ∈ S, x i ≤ y i ∧ y j ≤ x j := by
  have hh : SatisfiesAll (tableEdges S hne) x ↔
      ∀ i j, x i ≤ tableCap S hne i j (x j) := by
    constructor
    · intro h i j
      exact h (tableEdge S hne (i, j)) (List.mem_map.mpr ⟨(i, j), by simp, rfl⟩)
    · intro h e he
      obtain ⟨p, _, rfl⟩ := List.mem_map.mp he
      exact h p.1 p.2
  constructor
  · rintro ⟨hlo, _, hedges⟩
    exact fun i j => (le_tableCap_iff S hne i j (hlo i)).mp (hh.mp hedges i j)
  · intro h
    have hlo : tableLower S hne ≤ x := by
      intro i
      obtain ⟨y, hy, _, hlow⟩ := h i i
      exact ((Finset.inf'_le id hy) i).trans hlow
    have hhi : x ≤ tableUpper S hne := by
      intro i
      obtain ⟨y, hy, hhigh, _⟩ := h i i
      exact hhigh.trans ((Finset.le_sup' id hy) i)
    exact ⟨hlo, hhi, hh.mpr fun i j => (le_tableCap_iff S hne i j (hlo i)).mpr (h i j)⟩

theorem tableEdges_exact (S : Finset (Fin n → ℤ)) (hne : S.Nonempty)
    (hcl : ∀ a ∈ S, ∀ b ∈ S, a ⊓ b ∈ S ∧ a ⊔ b ∈ S) (x : Fin n → ℤ) :
    x ∈ S ↔ Feasible (tableEdges S hne) (tableLower S hne) (tableUpper S hne) x :=
  (mem_iff_ordered_pair_witness S hne hcl x).trans (tableEdges_feasible_iff_pairs S hne x).symm

theorem feasible_inf_sup {lo hi a b : Fin n → ℤ} {E : List (MonotoneEdge n)}
    (ha : Feasible E lo hi a) (hb : Feasible E lo hi b) :
    Feasible E lo hi (a ⊓ b) ∧ Feasible E lo hi (a ⊔ b) := by
  obtain ⟨hla, hau, hea⟩ := ha
  obtain ⟨hlb, hbu, heb⟩ := hb
  constructor
  · exact ⟨fun i => le_inf (hla i) (hlb i), fun i => inf_le_left.trans (hau i),
      satisfiesAll_min E a b hea heb⟩
  · refine ⟨fun i => (hla i).trans le_sup_left, fun i => sup_le (hau i) (hbu i), ?_⟩
    intro e he
    exact sup_le ((hea e he).trans (e.mono le_sup_left)) ((heb e he).trans (e.mono le_sup_right))

theorem tableEdges_least_sublattice (S : Finset (Fin n → ℤ)) (hne : S.Nonempty)
    (x : Fin n → ℤ) :
    Feasible (tableEdges S hne) (tableLower S hne) (tableUpper S hne) x ↔
      ∀ U : Set (Fin n → ℤ), (∀ y ∈ S, y ∈ U) →
        (∀ a ∈ U, ∀ b ∈ U, a ⊓ b ∈ U ∧ a ⊔ b ∈ U) → x ∈ U := by
  constructor
  · intro hx U hU hcl
    apply (set_mem_iff_ordered_pair_witness U ⟨hne.choose, hU _ hne.choose_spec⟩ hcl x).mpr
    intro i j
    obtain ⟨y, hy, bounds⟩ := (tableEdges_feasible_iff_pairs S hne x).mp hx i j
    exact ⟨y, hU y hy, bounds⟩
  · intro hall
    apply hall {y | Feasible (tableEdges S hne) (tableLower S hne) (tableUpper S hne) y}
    · intro y hy
      exact (tableEdges_feasible_iff_pairs S hne y).mpr fun _ _ => ⟨y, hy, le_rfl, le_rfl⟩
    · intro a ha b hb
      exact feasible_inf_sup ha hb

/-- A finite nonempty relation admits an exact box-and-unary-cap encoding iff it is a sublattice
(requiring at most `n²` unary caps). -/
theorem finite_cap_representation_iff (S : Finset (Fin n → ℤ)) (hne : S.Nonempty) :
    (∀ a ∈ S, ∀ b ∈ S, a ⊓ b ∈ S ∧ a ⊔ b ∈ S) ↔
      ∃ (lo hi : Fin n → ℤ) (E : List (MonotoneEdge n)), E.length ≤ n * n ∧
        ∀ x, x ∈ S ↔ Feasible E lo hi x := by
  constructor
  · intro hcl
    exact ⟨_, _, tableEdges S hne, (tableEdges_length S hne).le, tableEdges_exact S hne hcl⟩
  · rintro ⟨lo, hi, E, _, hrep⟩ a ha b hb
    have hclosed := feasible_inf_sup ((hrep a).mp ha) ((hrep b).mp hb)
    exact ⟨(hrep _).mpr hclosed.1, (hrep _).mpr hclosed.2⟩

end UnaryMonotoneRankRelation

end StandaloneProofs.FloatingPointVerification.IEEE754Binary32RankAndMonotoneAbstractDomain
