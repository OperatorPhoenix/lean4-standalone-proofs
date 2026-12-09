import Mathlib

/-!
# IEEE-754 `binary32` Octagon Galois Closure, Monotone Policy-Lattice Synthesis & Policy Score Grid

A self-contained Lean 4 formalization uniting three exact discrete-lattice verification engines:
1. **Relational IEEE-754 `binary32` Octagon Galois Closure (`SymmetricRankGrid`):**
   - Total signed-rank embedding `b32Val : ℤ → ℝ` with dual floor/ceiling Galois adjunctions
     (`le_floorRank_iff`, `ceilRank_le_iff`).
   - Sound two-variable octagonal tightening `±x_i ± x_j ≤ bound` (`tightenLeft_sound`,
     `replayOctagon_sound`, `infeasible_of_replay_empty`,
     `b32_octagon_finiteWord_infeasible_of_replay_empty`).
   - Concrete 2-variable separation witness on `[1, 1 + 2⁻²³]²`: `2 + (1/4) ulp ≤ x₀ + x₁ ≤ 2 + (3/4) ulp`
     is strictly feasible over `ℝ` (`witness_real_strictly_feasible`), has zero `Binary32.FiniteWord`
     solutions (`binary32_octagon_finiteWord_infeasible_witness`), and is missed by outward-rounded
     `binary32` octagons (`outward_float32_octagon_misses_infeasibility`).
2. **Monotone Policy-Lattice Fixed-Point Synthesis (`MonotonePolicyLattice`):**
   - Pareto edge-domination reduction soundness (`pareto_cover_sound`).
   - Downward monotone propagation (`stepAll`, `replayTrace`) yielding the unique pointwise-greatest
     feasible vector (`greatest_solution_of_fixed_point`, `greatest_of_replay`).
   - Sound replay-based infeasibility certificates (`infeasible_of_replay_below_lo`) and strict
     potential descent (`boxPotential_lt_of_strict_step`).
3. **Integer-Grid Argmax Recovery under Bounded Rounding Cutoff (`PolicyScoreGrid`):**
   - Lowest-index tie-breaking selector `firstMax` and `HeadAtMaximum` score-collision contract.
   - Exact recovery of both the ordered maximizer (`firstMax_from_probabilities`) and the full
     maximizing-tie class (`top_comparisons`, `policyScoreGrid_score_grid`,
     `policyScoreGrid_decision`) whenever every score sits on a `2^g`-tick grid strictly finer
     than the probability-head collision cutoff.

## Prior Art & Attribution

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`
  + `Conditional Reduction / Cross-Domain Bridge`.
- **Verified Literature Citations:**
  - **Patrick Cousot & Radhia Cousot**, "Abstract interpretation: a unified lattice model for
    static analysis of programs by construction or approximation of fixpoints," *Proceedings of the
    4th ACM SIGACT-SIGPLAN Symposium on Principles of Programming Languages (POPL 1977)*,
    pp. 238–252, 1977 (Galois-connection abstract interpretation).
  - **Antoine Miné**, "The Octagon Abstract Domain," *Higher-Order and Symbolic Computation*
    19(1):31–100, 2006; and "Relational Abstract Domains for the Detection of Floating-Point
    Run-Time Errors," *ESOP 2004* (outward-rounded floating-point DBMs and octagonal constraints
    `±x_i ± x_j ≤ c`).
  - **Marco Campion, Mila Dalla Preda, Roberto Giacobazzi & Caterina Urban**, "A Logic for the
    Imprecision of Abstract Interpretations," *Proceedings of the ACM on Programming Languages
    (POPL 2026)* (imprecision characterization for abstract domains).
  - **Alfred Tarski**, "A lattice-theoretical fixpoint theorem and its applications," *Pacific
    Journal of Mathematics* 5(2):285–309, 1955 (unique greatest/least fixed points on lattices).
  - **Danny Chazan & Willard Miranker**, "Chaotic relaxation," *Linear Algebra and its
    Applications* 2(2):199–222, 1969 (asynchronous / trace-replayed monotone relaxation).
  - **IEEE Std 754-2019**, *IEEE Standard for Floating-Point Arithmetic* (`binary32` tick grid,
    subnormal seam, and round-to-nearest ties-to-even).

## Scope & Non-Claims

- The relational octagon engine covers two-variable octagonal constraints `±x_i ± x_j ≤ c` with
  exact real bounds (not arbitrary multi-variable rounded floating-point expressions).
- `+0.0` and `-0.0` share rank `0`; `b32Val` extends linearly past `±maxFiniteRank`, while
  `B32OctagonFiniteWordFeasible` restricts solutions to genuine finite `Binary32.FiniteWord`s.
  Special encodings (`NaN`, `±Inf`), non-RNE rounding modes, and IEEE exception flags are not
  modeled.
- The monotone policy-lattice theorems apply to finite lists of unary monotone upper-bound edges
  `r dst ≤ cap (r src)` on finite integer boxes `[lo, hi]`.
- `PolicyScoreGrid` guarantees exact argmax and tie-class recovery under the explicit
  `HeadAtMaximum` collision-cutoff premise and grid-separation hypothesis `cutoff < 2^g`; it does
  not rule out probability collisions among strictly suboptimal scores.
-/

set_option autoImplicit false

open scoped BigOperators

namespace StandaloneProofs.FloatingPointVerification.Binary32OctagonGaloisAndMonotoneLatticeSynthesis

/-! ## Section 1: Self-Contained IEEE-754 `binary32` Tick Grid & Signed-Rank Galois Embedding -/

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

theorem rounded_gap_ge {g : ℕ} {a b : ℤ} (ha : ((2 ^ g : ℕ) : ℤ) ∣ a)
    (hb : ((2 ^ g : ℕ) : ℤ) ∣ b) (hlt : a < b) : 2 ^ g ≤ roundMag (b - a).natAbs := by
  have hd := Int.ofNat_dvd_left.mp (dvd_sub hb ha)
  have hp : 0 < (b - a).natAbs := Int.natAbs_pos.mpr (by omega)
  exact Nat.le_of_dvd (roundMag_pos hp) (roundMag_preserves_grid hd)

abbrev FiniteWord := Bool × Fin 0x7f800000

def wordTicks (w : FiniteWord) : ℤ := signedMagnitude w.1 (magnitude w.2.val)
noncomputable def realValue (w : FiniteWord) : ℝ := (wordTicks w : ℝ) / 2 ^ 149
def zeroWord : FiniteWord := (false, ⟨0, by decide⟩)

@[simp] theorem realValue_zeroWord : realValue zeroWord = 0 := by
  have h : wordTicks zeroWord = 0 := by decide
  simp [realValue, h]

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

end Binary32

section SignedBinary32Embedding

open Binary32

def maxFiniteRank : ℕ := 0x7f7fffff
def finiteRankCount : ℕ := 0x7f800000

theorem maxFiniteRank_lt_count : maxFiniteRank < finiteRankCount := by decide

def signedRank (w : FiniteWord) : ℤ :=
  if w.1 then -(w.2.val : ℤ) else (w.2.val : ℤ)

noncomputable def b32PosVal (n : ℕ) : ℝ :=
  if h : n < 0x7f800000 then
    Binary32.realValue (false, ⟨n, h⟩)
  else
    Binary32.realValue (false, ⟨maxFiniteRank, maxFiniteRank_lt_count⟩) +
      ((n - maxFiniteRank : ℕ) : ℝ)

theorem b32PosVal_eq_realValue {n : ℕ} (h : n < 0x7f800000) :
    b32PosVal n = Binary32.realValue (false, ⟨n, h⟩) := by simp [b32PosVal, h]

theorem b32PosVal_zero : b32PosVal 0 = 0 := by
  rw [b32PosVal_eq_realValue (by decide)]
  exact Binary32.realValue_zeroWord

theorem b32PosVal_nonneg (n : ℕ) : 0 ≤ b32PosVal n := by
  unfold b32PosVal
  split_ifs with h
  · exact Binary32.positive_value_nonneg ⟨n, h⟩
  · exact add_nonneg (Binary32.positive_value_nonneg _) (Nat.cast_nonneg _)

theorem b32PosVal_strictMono : StrictMono b32PosVal := by
  intro m n hmn
  unfold b32PosVal
  split_ifs with hm hn hn
  · exact Binary32.positive_value_strict (show (⟨m, hm⟩ : Fin 0x7f800000) < ⟨n, hn⟩ from hmn)
  · have hm_le : (⟨m, hm⟩ : Fin 0x7f800000) ≤ ⟨maxFiniteRank, maxFiniteRank_lt_count⟩ := by
      change m ≤ 0x7f7fffff; omega
    have hval_le := Binary32.positive_value_strict.monotone hm_le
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
  rw [← b32PosVal_zero]; exact b32PosVal_strictMono hn

noncomputable def b32Val (z : ℤ) : ℝ :=
  if 0 ≤ z then b32PosVal z.toNat else -b32PosVal (-z).toNat

@[simp] theorem b32Val_zero : b32Val 0 = 0 := by simp [b32Val, b32PosVal_zero]

theorem b32Val_of_nonneg {z : ℤ} (hz : 0 ≤ z) : b32Val z = b32PosVal z.toNat := by
  simp [b32Val, hz]

theorem b32Val_of_neg {z : ℤ} (hz : z < 0) : b32Val z = -b32PosVal (-z).toNat := by
  simp [b32Val, not_le.mpr hz]

theorem b32Val_neg (z : ℤ) : b32Val (-z) = -b32Val z := by
  rcases lt_trichotomy z 0 with hlt | rfl | hgt
  · rw [b32Val_of_nonneg (by omega), b32Val_of_neg hlt, neg_neg]
  · simp [b32Val_zero]
  · rw [b32Val_of_neg (by omega), b32Val_of_nonneg (by omega), neg_neg]

theorem b32Val_eq_realValue_pos {z : ℤ} (hz0 : 0 ≤ z) (hzm : z ≤ (maxFiniteRank : ℤ)) :
    b32Val z = Binary32.realValue (false, ⟨z.toNat, by
      have h1 : z ≤ (0x7f7fffff : ℕ) := hzm; omega⟩) := by
  rw [b32Val_of_nonneg hz0, b32PosVal_eq_realValue]

theorem b32Val_eq_realValue_neg {z : ℤ} (hzm : -(maxFiniteRank : ℤ) ≤ z) (hz0 : z ≤ 0) :
    b32Val z = Binary32.realValue (true, ⟨(-z).toNat, by
      have h1 : -((0x7f7fffff : ℕ) : ℤ) ≤ z := hzm; omega⟩) := by
  rcases eq_or_lt_of_le hz0 with rfl | hlt
  · rw [b32Val_zero, Binary32.negative_value]
    have h0 : Binary32.realValue (false, ⟨(-0 : ℤ).toNat, by decide⟩) = 0 :=
      Binary32.realValue_zeroWord
    linarith
  · rw [b32Val_of_neg hlt, b32PosVal_eq_realValue, Binary32.negative_value]

theorem b32Val_signedRank_eq_realValue (w : FiniteWord) :
    b32Val (signedRank w) = Binary32.realValue w := by
  obtain ⟨sign, i⟩ := w
  have hi : i.val ≤ maxFiniteRank := by unfold maxFiniteRank; have := i.isLt; omega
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

theorem b32Val_strictMono : StrictMono b32Val := by
  intro a b hab
  rcases le_or_gt 0 a with ha | ha
  · rw [b32Val_of_nonneg ha, b32Val_of_nonneg (by omega)]
    exact b32PosVal_strictMono (by omega)
  · rcases le_or_gt 0 b with hb | hb
    · rw [b32Val_of_neg ha, b32Val_of_nonneg hb]
      linarith [b32PosVal_pos_of_pos (n := (-a).toNat) (by omega), b32PosVal_nonneg b.toNat]
    · rw [b32Val_of_neg ha, b32Val_of_neg hb]
      linarith [b32PosVal_strictMono (show (-b).toNat < (-a).toNat by omega)]

private theorem b32Val_unbounded_above (y : ℝ) : ∃ z : ℤ, y < b32Val z := by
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
    dsimp [k]; push_cast; exact Nat.lt_floor_add_one (max 0 y)
  have hdiff : k ≤ n - maxFiniteRank := by dsimp [n]; unfold maxFiniteRank; omega
  have hdiff_r : (k : ℝ) ≤ ((n - maxFiniteRank : ℕ) : ℝ) := by exact_mod_cast hdiff
  linarith [le_max_right (0 : ℝ) y]

private theorem b32Val_unbounded_below (y : ℝ) : ∃ z : ℤ, b32Val z ≤ y := by
  obtain ⟨u, hu⟩ := b32Val_unbounded_above (-y)
  refine ⟨-u, ?_⟩
  rw [b32Val_neg]; linarith

private theorem exists_greatest_rank_le (y : ℝ) :
    ∃ r : ℤ, b32Val r ≤ y ∧ ∀ z : ℤ, b32Val z ≤ y → z ≤ r := by
  obtain ⟨l, hl⟩ := b32Val_unbounded_below y
  obtain ⟨u, hu⟩ := b32Val_unbounded_above y
  have hbdd : ∃ ub : ℤ, ∀ z : ℤ, b32Val z ≤ y → z ≤ ub := by
    refine ⟨u, fun z hz => ?_⟩
    by_contra hgt
    linarith [b32Val_strictMono (not_le.mp hgt)]
  exact Int.exists_greatest_of_bdd hbdd ⟨l, hl⟩

noncomputable def b32FloorRank (y : ℝ) : ℤ :=
  Classical.choose (exists_greatest_rank_le y)

theorem b32FloorRank_spec (y : ℝ) :
    b32Val (b32FloorRank y) ≤ y ∧ ∀ z : ℤ, b32Val z ≤ y → z ≤ b32FloorRank y :=
  Classical.choose_spec (exists_greatest_rank_le y)

theorem b32_galoisConnection : GaloisConnection b32Val b32FloorRank := by
  intro z y
  constructor
  · exact (b32FloorRank_spec y).2 z
  · intro h
    exact le_trans (b32Val_strictMono.monotone h) (b32FloorRank_spec y).1

def oneRank : ℤ := (0x3f800000 : ℕ)
def oneNextRank : ℤ := (0x3f800001 : ℕ)
def oneFiniteWord : FiniteWord := (false, ⟨0x3f800000, by decide⟩)
def oneNextFiniteWord : FiniteWord := (false, ⟨0x3f800001, by decide⟩)

theorem oneNextRank_eq_succ : oneNextRank = oneRank + 1 := by
  unfold oneNextRank oneRank; norm_num

theorem b32Val_oneRank : b32Val oneRank = 1 := by
  have h1 : b32Val oneRank = Binary32.realValue oneFiniteWord := by
    simpa [oneRank, oneFiniteWord, signedRank] using b32Val_signedRank_eq_realValue oneFiniteWord
  rw [h1]
  have ht : Binary32.wordTicks oneFiniteWord = (2 ^ 149 : ℤ) := by decide
  rw [Binary32.realValue, ht]; norm_num

theorem b32Val_oneNextRank : b32Val oneNextRank = 1 + (2 : ℝ) ^ (-23 : ℤ) := by
  have h1 : b32Val oneNextRank = Binary32.realValue oneNextFiniteWord := by
    simpa [oneNextRank, oneNextFiniteWord, signedRank] using
      b32Val_signedRank_eq_realValue oneNextFiniteWord
  rw [h1]
  have ht : Binary32.wordTicks oneNextFiniteWord = ((2 ^ 23 + 1 : ℕ) * 2 ^ 126 : ℤ) := by decide
  rw [Binary32.realValue, ht]; norm_num

end SignedBinary32Embedding

/-! ## Section 2: Relational IEEE-754 `binary32` Octagon Galois Closure & Witness -/

section Binary32OctagonGalois

open Binary32

noncomputable section

/-- Abstract signed-rank floating-point grid with an exact floor-rank Galois adjunction. -/
structure SymmetricRankGrid where
  val : ℤ → ℝ
  floorRank : ℝ → ℤ
  galois_floor : GaloisConnection val floorRank
  val_neg : ∀ r : ℤ, val (-r) = -(val r)
  val_strictMono : StrictMono val

/-- Dual ceiling-rank adjoint: least grid rank `r` with `x ≤ val r`. -/
def SymmetricRankGrid.ceilRank (G : SymmetricRankGrid) (x : ℝ) : ℤ :=
  -(G.floorRank (-x))

/-- Exact dual ceiling Galois adjunction: `ceilRank x ≤ r ↔ x ≤ val r`. -/
theorem SymmetricRankGrid.ceilRank_le_iff (G : SymmetricRankGrid) (x : ℝ) (r : ℤ) :
    G.ceilRank x ≤ r ↔ x ≤ G.val r := by
  unfold SymmetricRankGrid.ceilRank
  constructor
  · intro h
    have h1 : -r ≤ G.floorRank (-x) := neg_le.mp h
    have h2 : G.val (-r) ≤ -x := (G.galois_floor (-r) (-x)).mpr h1
    rw [G.val_neg] at h2
    linarith
  · intro h
    have h1 : G.val (-r) ≤ -x := by
      rw [G.val_neg]
      linarith
    have h2 : -r ≤ G.floorRank (-x) := (G.galois_floor (-r) (-x)).mp h1
    exact neg_le.mp h2

/-- Exact floor Galois adjunction: `r ≤ floorRank x ↔ val r ≤ x`. -/
theorem SymmetricRankGrid.le_floorRank_iff (G : SymmetricRankGrid) (r : ℤ) (x : ℝ) :
    r ≤ G.floorRank x ↔ G.val r ≤ x :=
  (G.galois_floor r x).symm

/-- Canonical IEEE-754 `binary32` instantiation of `SymmetricRankGrid`. -/
def b32SymmetricRankGrid : SymmetricRankGrid where
  val := b32Val
  floorRank := b32FloorRank
  galois_floor := b32_galoisConnection
  val_neg := b32Val_neg
  val_strictMono := b32Val_strictMono

/-- Sign coefficient in `{-1, +1}` for octagonal constraints `s_i * x_i + s_j * x_j ≤ bound`. -/
inductive OctSign
  | pos
  | neg
  deriving DecidableEq, Repr

def OctSign.toReal : OctSign → ℝ
  | .pos => 1
  | .neg => -1

/-- A two-variable octagonal constraint `si * x_i + sj * x_j ≤ bound`. -/
structure OctagonConstraint (n : ℕ) where
  i : Fin n
  j : Fin n
  si : OctSign
  sj : OctSign
  bound : ℝ

/-- Real satisfaction of an octagonal constraint. -/
def OctagonConstraint.Satisfies {n : ℕ} (c : OctagonConstraint n) (x : Fin n → ℝ) : Prop :=
  c.si.toReal * x c.i + c.sj.toReal * x c.j ≤ c.bound

/-- Rank box `[lo k, hi k]` over the signed-rank lattice `ℤ^n`. -/
structure RankBox (n : ℕ) where
  lo : Fin n → ℤ
  hi : Fin n → ℤ

def RankBox.Mem {n : ℕ} (B : RankBox n) (r : Fin n → ℤ) : Prop :=
  ∀ k : Fin n, B.lo k ≤ r k ∧ r k ≤ B.hi k

def RankBox.Empty {n : ℕ} (B : RankBox n) : Prop :=
  ∃ k : Fin n, B.hi k < B.lo k

/-- Exact Galois tightening of variable `i` from `si * val(r_i) + sj * val(r_j) ≤ bound`. -/
def tightenLeft (G : SymmetricRankGrid) {n : ℕ}
    (c : OctagonConstraint n) (B : RankBox n) : RankBox n :=
  match c.si, c.sj with
  | .pos, .pos =>
      let newHi := min (B.hi c.i) (G.floorRank (c.bound - G.val (B.lo c.j)))
      { lo := B.lo, hi := Function.update B.hi c.i newHi }
  | .pos, .neg =>
      let newHi := min (B.hi c.i) (G.floorRank (c.bound + G.val (B.hi c.j)))
      { lo := B.lo, hi := Function.update B.hi c.i newHi }
  | .neg, .pos =>
      let newLo := max (B.lo c.i) (G.ceilRank (G.val (B.lo c.j) - c.bound))
      { lo := Function.update B.lo c.i newLo, hi := B.hi }
  | .neg, .neg =>
      let newLo := max (B.lo c.i) (G.ceilRank (-c.bound - G.val (B.hi c.j)))
      { lo := Function.update B.lo c.i newLo, hi := B.hi }

/-- Soundness of exact Galois octagon tightening. -/
theorem tightenLeft_sound (G : SymmetricRankGrid) {n : ℕ}
    (c : OctagonConstraint n) (B : RankBox n) (r : Fin n → ℤ)
    (hB : B.Mem r) (hc : c.Satisfies (fun k => G.val (r k))) :
    (tightenLeft G c B).Mem r := by
  have hj := hB c.j
  have hj_lo : G.val (B.lo c.j) ≤ G.val (r c.j) := G.val_strictMono.monotone hj.1
  have hj_hi : G.val (r c.j) ≤ G.val (B.hi c.j) := G.val_strictMono.monotone hj.2
  cases hsi : c.si <;> cases hsj : c.sj
  · intro k
    simp only [tightenLeft, hsi, hsj]
    refine ⟨(hB k).1, ?_⟩
    by_cases hk : k = c.i
    · rw [hk, Function.update_self]
      refine le_min (hB c.i).2 ?_
      rw [G.le_floorRank_iff]
      simp only [OctagonConstraint.Satisfies, hsi, hsj, OctSign.toReal, one_mul] at hc
      linarith
    · rw [Function.update_of_ne hk]
      exact (hB k).2
  · intro k
    simp only [tightenLeft, hsi, hsj]
    refine ⟨(hB k).1, ?_⟩
    by_cases hk : k = c.i
    · rw [hk, Function.update_self]
      refine le_min (hB c.i).2 ?_
      rw [G.le_floorRank_iff]
      simp only [OctagonConstraint.Satisfies, hsi, hsj, OctSign.toReal, one_mul, neg_mul] at hc
      linarith
    · rw [Function.update_of_ne hk]
      exact (hB k).2
  · intro k
    simp only [tightenLeft, hsi, hsj]
    refine ⟨?_, (hB k).2⟩
    by_cases hk : k = c.i
    · rw [hk, Function.update_self]
      refine max_le (hB c.i).1 ?_
      rw [G.ceilRank_le_iff]
      simp only [OctagonConstraint.Satisfies, hsi, hsj, OctSign.toReal, one_mul, neg_mul] at hc
      linarith
    · rw [Function.update_of_ne hk]
      exact (hB k).1
  · intro k
    simp only [tightenLeft, hsi, hsj]
    refine ⟨?_, (hB k).2⟩
    by_cases hk : k = c.i
    · rw [hk, Function.update_self]
      refine max_le (hB c.i).1 ?_
      rw [G.ceilRank_le_iff]
      simp only [OctagonConstraint.Satisfies, hsi, hsj, OctSign.toReal, neg_mul, one_mul] at hc
      linarith
    · rw [Function.update_of_ne hk]
      exact (hB k).1

/-- Iterated replay of a finite list of octagonal tightening steps. -/
def replayOctagon (G : SymmetricRankGrid) {n : ℕ}
    (steps : List (OctagonConstraint n)) (B : RankBox n) : RankBox n :=
  steps.foldl (fun acc c => tightenLeft G c acc) B

/-- Soundness of finite octagon replay. -/
theorem replayOctagon_sound (G : SymmetricRankGrid) {n : ℕ}
    (sys : List (OctagonConstraint n)) (B : RankBox n) (r : Fin n → ℤ)
    (hB : B.Mem r) (hsys : ∀ c ∈ sys, c.Satisfies (fun k => G.val (r k))) :
    (replayOctagon G sys B).Mem r := by
  induction sys generalizing B with
  | nil => exact hB
  | cons c cs ih =>
      simp only [replayOctagon, List.foldl_cons]
      apply ih
      · exact tightenLeft_sound G c B r hB (hsys c List.mem_cons_self)
      · intro c' hc'
        exact hsys c' (List.mem_cons_of_mem _ hc')

/-- Infeasibility certificate: an empty replayed box rules out all grid solutions in `B`. -/
theorem infeasible_of_replay_empty (G : SymmetricRankGrid) {n : ℕ}
    (sys : List (OctagonConstraint n)) (B : RankBox n)
    (hempty : (replayOctagon G sys B).Empty) :
    ¬ ∃ r : Fin n → ℤ, B.Mem r ∧ ∀ c ∈ sys, c.Satisfies (fun k => G.val (r k)) := by
  rintro ⟨r, hB, hsys⟩
  have hmem := replayOctagon_sound G sys B r hB hsys
  rcases hempty with ⟨k, hk⟩
  have ⟨hlo, hhi⟩ := hmem k
  omega

/-- Native IEEE-754 `Binary32.FiniteWord` feasibility of an octagonal system inside `[loW, hiW]`. -/
def B32OctagonFiniteWordFeasible {n : ℕ}
    (sys : List (OctagonConstraint n)) (loW hiW : Fin n → FiniteWord)
    (w : Fin n → FiniteWord) : Prop :=
  (∀ k : Fin n, Binary32.realValue (loW k) ≤ Binary32.realValue (w k) ∧
    Binary32.realValue (w k) ≤ Binary32.realValue (hiW k)) ∧
  (∀ c ∈ sys, c.Satisfies (fun k => Binary32.realValue (w k)))

/-- Native `Binary32.FiniteWord` octagon infeasibility certificate from rank-box replay. -/
theorem b32_octagon_finiteWord_infeasible_of_replay_empty {n : ℕ}
    (sys : List (OctagonConstraint n)) (loW hiW : Fin n → FiniteWord)
    (hempty : (replayOctagon b32SymmetricRankGrid sys
      { lo := fun k => signedRank (loW k), hi := fun k => signedRank (hiW k) }).Empty) :
    ¬ ∃ w : Fin n → FiniteWord, B32OctagonFiniteWordFeasible sys loW hiW w := by
  rintro ⟨w, hbox, hsys⟩
  apply infeasible_of_replay_empty b32SymmetricRankGrid sys
    { lo := fun k => signedRank (loW k), hi := fun k => signedRank (hiW k) } hempty
  refine ⟨fun k => signedRank (w k), ?_, ?_⟩
  · intro k
    have hlo : b32Val (signedRank (loW k)) ≤ b32Val (signedRank (w k)) := by
      rw [b32Val_signedRank_eq_realValue, b32Val_signedRank_eq_realValue]
      exact (hbox k).1
    have hhi : b32Val (signedRank (w k)) ≤ b32Val (signedRank (hiW k)) := by
      rw [b32Val_signedRank_eq_realValue, b32Val_signedRank_eq_realValue]
      exact (hbox k).2
    exact ⟨b32Val_strictMono.le_iff_le.mp hlo, b32Val_strictMono.le_iff_le.mp hhi⟩
  · intro c hc
    have heq : (fun k => b32SymmetricRankGrid.val (signedRank (w k))) =
        (fun k => Binary32.realValue (w k)) := by
      funext k
      exact b32Val_signedRank_eq_realValue (w k)
    rw [heq]
    exact hsys c hc

def ulp23 : ℝ := (2 : ℝ) ^ (-23 : ℤ)

def witnessOctHi : OctagonConstraint 2 :=
  { i := 0, j := 1, si := .pos, sj := .pos, bound := 2 + (3 / 4 : ℝ) * ulp23 }

def witnessOctLo : OctagonConstraint 2 :=
  { i := 0, j := 1, si := .neg, sj := .neg, bound := -(2 + (1 / 4 : ℝ) * ulp23) }

def witnessOctHiSwap : OctagonConstraint 2 :=
  { i := 1, j := 0, si := .pos, sj := .pos, bound := 2 + (3 / 4 : ℝ) * ulp23 }

/-- Strictly feasible over `ℝ` inside `[1, 1 + ulp23]²`. -/
theorem witness_real_strictly_feasible :
    ∃ x : Fin 2 → ℝ,
      (∀ k, 1 ≤ x k ∧ x k ≤ 1 + ulp23) ∧
      witnessOctHi.Satisfies x ∧
      witnessOctLo.Satisfies x := by
  refine ⟨fun _ => 1 + (1 / 4 : ℝ) * ulp23, ?_, ?_, ?_⟩
  · intro k
    have hulp : (0 : ℝ) < ulp23 := by unfold ulp23; positivity
    constructor <;> linarith
  · simp only [witnessOctHi, OctagonConstraint.Satisfies, OctSign.toReal, one_mul]
    have hulp : (0 : ℝ) < ulp23 := by unfold ulp23; positivity
    linarith
  · simp only [witnessOctLo, OctagonConstraint.Satisfies, OctSign.toReal, neg_mul, one_mul]
    have hulp : (0 : ℝ) < ulp23 := by unfold ulp23; positivity
    linarith

/-- Grid infeasibility via 3-step exact Galois octagon replay for any `SymmetricRankGrid`
with consecutive ticks `r1 ↦ 1` and `r1 + 1 ↦ 1 + ulp23`. -/
theorem witness_grid_infeasible_via_galois
    (G : SymmetricRankGrid) (r1 : ℤ)
    (h1 : G.val r1 = 1)
    (h2 : G.val (r1 + 1) = 1 + ulp23) :
    let B : RankBox 2 := { lo := fun _ => r1, hi := fun _ => r1 + 1 }
    (replayOctagon G [witnessOctHi, witnessOctHiSwap, witnessOctLo] B).Empty := by
  intro B
  have hulp : (0 : ℝ) < ulp23 := by unfold ulp23; positivity
  have hfloor : G.floorRank (1 + (3 / 4 : ℝ) * ulp23) = r1 := by
    apply le_antisymm
    · by_contra hgt
      push Not at hgt
      have hge : r1 + 1 ≤ G.floorRank (1 + (3 / 4 : ℝ) * ulp23) := by omega
      have hv : G.val (r1 + 1) ≤ 1 + (3 / 4 : ℝ) * ulp23 := (G.le_floorRank_iff _ _).mp hge
      rw [h2] at hv
      linarith
    · rw [G.le_floorRank_iff, h1]
      linarith
  have hceil : G.ceilRank (1 + (1 / 4 : ℝ) * ulp23) = r1 + 1 := by
    apply le_antisymm
    · rw [G.ceilRank_le_iff, h2]
      linarith
    · by_contra hlt
      push Not at hlt
      have hle : G.ceilRank (1 + (1 / 4 : ℝ) * ulp23) ≤ r1 := by omega
      have hv : 1 + (1 / 4 : ℝ) * ulp23 ≤ G.val r1 := (G.ceilRank_le_iff _ _).mp hle
      rw [h1] at hv
      linarith
  refine ⟨0, ?_⟩
  simp only [replayOctagon, List.foldl_cons, List.foldl_nil, tightenLeft,
    witnessOctHi, witnessOctHiSwap, witnessOctLo, B, Function.update_self,
    Function.update_of_ne (by decide : (1 : Fin 2) ≠ 0),
    Function.update_of_ne (by decide : (0 : Fin 2) ≠ 1), h1]
  have heq1 : (2 : ℝ) + (3 / 4 : ℝ) * ulp23 - 1 = 1 + (3 / 4 : ℝ) * ulp23 := by ring
  rw [heq1, hfloor, min_eq_right (by omega : r1 ≤ r1 + 1), h1]
  have heq2 : -(-(2 + (1 / 4 : ℝ) * ulp23)) - 1 = 1 + (1 / 4 : ℝ) * ulp23 := by ring
  rw [heq2, hceil, max_eq_right (by omega : r1 ≤ r1 + 1)]
  omega

/-- Concrete native IEEE-754 `Binary32.FiniteWord` witness: zero `FiniteWord` solutions exist
in `[1.0, 1.0 + 2⁻²³]²` for `2 + (1/4) ulp ≤ x₀ + x₁ ≤ 2 + (3/4) ulp`. -/
theorem binary32_octagon_finiteWord_infeasible_witness :
    ¬ ∃ w : Fin 2 → FiniteWord,
      B32OctagonFiniteWordFeasible [witnessOctHi, witnessOctHiSwap, witnessOctLo]
        (fun _ => oneFiniteWord) (fun _ => oneNextFiniteWord) w := by
  apply b32_octagon_finiteWord_infeasible_of_replay_empty
  have hsr1 : (fun _ : Fin 2 => signedRank oneFiniteWord) = (fun _ => oneRank) := by
    funext _; rfl
  have hsr2 : (fun _ : Fin 2 => signedRank oneNextFiniteWord) = (fun _ => oneRank + 1) := by
    funext _
    rw [← oneNextRank_eq_succ]
    rfl
  rw [hsr1, hsr2]
  have hv2 : b32SymmetricRankGrid.val (oneRank + 1) = 1 + ulp23 := by
    change b32Val (oneRank + 1) = 1 + (2 : ℝ) ^ (-23 : ℤ)
    rw [← oneNextRank_eq_succ]
    exact b32Val_oneNextRank
  exact witness_grid_infeasible_via_galois b32SymmetricRankGrid oneRank b32Val_oneRank hv2

/-- Outward-rounded `binary32` octagons miss infeasibility because `ulp(2) = 2 * ulp(1)`,
widening `2 + (3/4) ulp23` to `2 + 2 * ulp23`, which admits `(1, 1 + ulp23)`. -/
theorem outward_float32_octagon_misses_infeasibility :
    let outLo : ℝ := 2
    let outHi : ℝ := 2 + 2 * ulp23
    outLo ≤ 1 + (1 + ulp23) ∧ 1 + (1 + ulp23) ≤ outHi := by
  have hulp : (0 : ℝ) < ulp23 := by unfold ulp23; positivity
  constructor <;> linarith

end

end Binary32OctagonGalois

/-! ## Section 3: Monotone Policy-Lattice Synthesis & Chaotic Replay Certificates -/

section MonotonePolicyLattice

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

/-- Edge `a` Pareto-dominates edge `b`: same `(src, dst)` and everywhere tighter cap. -/
def Dominates {n : ℕ} (a b : MonotoneEdge n) : Prop :=
  a.src = b.src ∧ a.dst = b.dst ∧ ∀ z : ℤ, a.cap z ≤ b.cap z

theorem satisfies_of_dominates {n : ℕ} {a b : MonotoneEdge n} (hd : Dominates a b)
    {r : Fin n → ℤ} (ha : Satisfies a r) : Satisfies b r := by
  rcases hd with ⟨hsrc, hdst, hcap⟩
  unfold Satisfies at ha ⊢
  rw [← hdst, ← hsrc]
  exact le_trans ha (hcap (r a.src))

/-- Pareto reduction soundness: replacing `E` by any Pareto-covering subset `K ⊆ E` preserves
the exact solution set. -/
theorem pareto_cover_sound {n : ℕ} (E K : List (MonotoneEdge n))
    (hsub : ∀ e ∈ K, e ∈ E)
    (hcov : ∀ e ∈ E, ∃ e' ∈ K, Dominates e' e)
    (r : Fin n → ℤ) :
    SatisfiesAll E r ↔ SatisfiesAll K r := by
  constructor
  · intro hE e heK
    exact hE e (hsub e heK)
  · intro hK e heE
    rcases hcov e heE with ⟨e', he'K, hdom⟩
    exact satisfies_of_dominates hdom (hK e' he'K)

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

theorem relaxEdge_monotone {n : ℕ} (e : MonotoneEdge n) {a b : Fin n → ℤ} (hab : LeVec a b) :
    LeVec (relaxEdge e a) (relaxEdge e b) := by
  intro i
  unfold relaxEdge
  by_cases hi : i = e.dst
  · subst hi
    simp only [Function.update_self]
    exact min_le_min (hab e.dst) (e.mono (hab e.src))
  · simp only [Function.update_of_ne hi]
    exact hab i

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

theorem stepAll_monotone {n : ℕ} : ∀ (E : List (MonotoneEdge n)) {a b : Fin n → ℤ},
    LeVec a b → LeVec (stepAll E a) (stepAll E b)
  | [], _, _, hab => hab
  | e :: es, _, _, hab => stepAll_monotone es (relaxEdge_monotone e hab)

theorem feasible_le_stepAll {n : ℕ} : ∀ (E : List (MonotoneEdge n)) {x r : Fin n → ℤ},
    SatisfiesAll E x → LeVec x r → LeVec x (stepAll E r)
  | [], _, _, _, hle => hle
  | e :: es, _, _, hsat, hle =>
      feasible_le_stepAll es
        (fun e' he' => hsat e' (List.mem_cons_of_mem e he'))
        (feasible_le_relaxEdge e (hsat e (List.mem_cons_self ..)) hle)

/-- Fixed-point characterization: `stepAll E r = r` iff `r` satisfies every edge in `E`. -/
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

/-- Unique greatest feasible solution theorem from any fixed point `r = (stepAll E)^[k] hi ≥ lo`. -/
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

/-- Arbitrary finite worklist relaxation trace. -/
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

/-- Replay-based infeasibility certificate. -/
theorem infeasible_of_replay_below_lo {n : ℕ} (E : List (MonotoneEdge n)) (lo hi : Fin n → ℤ)
    (trace : List (MonotoneEdge n)) (hsub : ∀ e ∈ trace, e ∈ E)
    (j : Fin n) (hviol : replayTrace trace hi j < lo j) :
    ¬ ∃ x : Fin n → ℤ, Feasible E lo hi x := by
  rintro ⟨x, hx⟩
  have hle := feasible_le_replay E lo hi x hx trace hsub hi hx.2.1 j
  have hlo := hx.1 j
  linarith

/-- Replay-based greatest-solution certificate. -/
theorem greatest_of_replay {n : ℕ} (E : List (MonotoneEdge n)) (lo hi : Fin n → ℤ)
    (trace : List (MonotoneEdge n)) (hsub : ∀ e ∈ trace, e ∈ E)
    (hlo : LeVec lo (replayTrace trace hi))
    (hsat : SatisfiesAll E (replayTrace trace hi)) :
    Feasible E lo hi (replayTrace trace hi) ∧
      ∀ x : Fin n → ℤ, Feasible E lo hi x → LeVec x (replayTrace trace hi) := by
  have hle_hi : ∀ (tr : List (MonotoneEdge n)) (r : Fin n → ℤ), LeVec (replayTrace tr r) r := by
    intro tr
    induction tr with
    | nil => intro r _; exact le_rfl
    | cons e tl ih =>
      intro r i
      exact le_trans (ih (relaxEdge e r) i) (relaxEdge_le e r i)
  refine ⟨⟨hlo, hle_hi trace hi, hsat⟩, ?_⟩
  intro x hx
  exact feasible_le_replay E lo hi x hx trace hsub hi hx.2.1

/-- Total nonnegative slack of `r` above `lo`: `∑ i, (r i - lo i).toNat`. -/
def boxPotential {n : ℕ} (lo r : Fin n → ℤ) : ℕ :=
  ∑ i : Fin n, (r i - lo i).toNat

/-- Any strictly descending relaxation step staying `≥ lo` strictly decreases `boxPotential`. -/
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

end MonotonePolicyLattice

/-! ## Section 4: Policy Score Grid & Ordered Argmax Recovery under Bounded Rounding Cutoff -/

section PolicyScoreGrid

open Binary32 Finset

section FirstMaxSelector

variable {ι K : Type*} [LinearOrder ι] [LinearOrder K]

omit [LinearOrder ι] in
theorem maxTies_nonempty (σ : ι → K) {L : Finset ι} (h : L.Nonempty) :
    (L.filter fun i => σ i = L.sup' h σ).Nonempty := by
  obtain ⟨i, hi, he⟩ := L.exists_mem_eq_sup' h σ
  exact ⟨i, mem_filter.2 ⟨hi, he.symm⟩⟩

/-- Lowest-index tie-breaking maximizer on a finite roster `L`; `none` iff `L = ∅`. -/
def firstMax (σ : ι → K) (L : Finset ι) : Option ι :=
  if h : L.Nonempty then
    some ((L.filter fun i => σ i = L.sup' h σ).min' (maxTies_nonempty σ h))
  else none

@[simp] theorem firstMax_empty (σ : ι → K) : firstMax σ (∅ : Finset ι) = none := by
  simp [firstMax]

@[simp] theorem firstMax_singleton (σ : ι → K) (a : ι) : firstMax σ {a} = some a := by
  simp only [firstMax, singleton_nonempty, dif_pos, Option.some.injEq]
  exact mem_singleton.1 (mem_filter.1 (min'_mem _ _)).1

theorem firstMax_spec {σ : ι → K} {L : Finset ι} {a : ι} (h : firstMax σ L = some a) :
    a ∈ L ∧ (∀ b ∈ L, σ b ≤ σ a) ∧ ∀ b ∈ L, σ b = σ a → a ≤ b := by
  unfold firstMax at h
  split_ifs at h with hne
  have ha := Option.some.inj h
  have hmem := ha ▸ min'_mem _ (maxTies_nonempty σ hne)
  obtain ⟨haL, hσa⟩ := mem_filter.1 hmem
  refine ⟨haL, fun b hb => hσa ▸ L.le_sup' σ hb, fun b hb hσ => ?_⟩
  exact ha ▸ min'_le _ b (mem_filter.2 ⟨hb, hσ.trans hσa⟩)

theorem firstMax_eq_none_iff {σ : ι → K} {L : Finset ι} : firstMax σ L = none ↔ L = ∅ := by
  unfold firstMax
  split_ifs with hne
  · simpa using hne.ne_empty
  · simpa using not_nonempty_iff_eq_empty.1 hne

theorem firstMax_eq_some_iff {σ : ι → K} {L : Finset ι} {a : ι} :
    firstMax σ L = some a ↔
      a ∈ L ∧ (∀ b ∈ L, σ b ≤ σ a) ∧ ∀ b ∈ L, σ b = σ a → a ≤ b := by
  constructor
  · exact firstMax_spec
  · rintro ⟨ha, hmax, htie⟩
    cases h : firstMax σ L with
    | none =>
        have hempty := firstMax_eq_none_iff.mp h
        simp [hempty] at ha
    | some b =>
        obtain ⟨hb, hmaxb, htieb⟩ := firstMax_spec h
        have hσeq : σ b = σ a := le_antisymm (hmax b hb) (hmaxb a ha)
        have hba : b = a := le_antisymm (htieb a ha hσeq.symm) (htie b hb hσeq)
        rw [hba]

end FirstMaxSelector

variable {ι β : Type*} [LinearOrder β]

/-- Probability-head collision contract at the score maximum: equal maximal scores map to equal
probabilities, and any strictly suboptimal score that collides with the maximum must have rounded
deficit at most `cutoff` ticks. -/
structure HeadAtMaximum (L : Finset ι) (s : ι → ℤ) (p : ι → β) (cutoff : ℕ) : Prop where
  equal_top : ∀ a ∈ L, (∀ j ∈ L, s j ≤ s a) → ∀ i ∈ L, s i = s a → p i = p a
  collision : ∀ a ∈ L, (∀ j ∈ L, s j ≤ s a) → ∀ i ∈ L, s i < s a → p a ≤ p i →
    roundMag (s a - s i).natAbs ≤ cutoff

/-- On a `2^g`-tick score grid with `cutoff < 2^g`, every maximizer induces the exact same
tie class and strict-suboptimality ordering in the probability observation. -/
theorem top_comparisons {L : Finset ι} {s : ι → ℤ} {p : ι → β} {g cutoff : ℕ}
    (grid : ∀ i ∈ L, ((2 ^ g : ℕ) : ℤ) ∣ s i) (head : HeadAtMaximum L s p cutoff)
    (sep : cutoff < 2 ^ g) {a : ι} (ha : a ∈ L) (hmax : ∀ j ∈ L, s j ≤ s a) :
    ∀ i ∈ L, (s i = s a ↔ p i = p a) ∧ (s i < s a ↔ p i < p a) := by
  intro i hi
  rcases (hmax i hi).lt_or_eq with h | h
  · have hp : p i < p a := by
      by_contra! hrev
      exact (not_le_of_gt sep) ((rounded_gap_ge (grid i hi) (grid a ha) h).trans
        (head.collision a ha hmax i hi h hrev))
    simp [h, hp, h.ne, hp.ne]
  · have hp := head.equal_top a ha hmax i hi h
    simp [h, hp]

variable [LinearOrder ι]

/-- Ordered argmax recovery from probabilities under grid separation `cutoff < 2^g`. -/
theorem firstMax_from_probabilities {L : Finset ι} {s : ι → ℤ} {p : ι → β} {g cutoff : ℕ}
    (grid : ∀ i ∈ L, ((2 ^ g : ℕ) : ℤ) ∣ s i) (head : HeadAtMaximum L s p cutoff)
    (sep : cutoff < 2 ^ g) : firstMax p L = firstMax s L := by
  cases hs : firstMax s L with
  | none => exact firstMax_eq_none_iff.mpr (firstMax_eq_none_iff.mp hs)
  | some a =>
    obtain ⟨ha, hmax, htie⟩ := firstMax_spec hs
    have hp := top_comparisons grid head sep ha hmax
    apply firstMax_eq_some_iff.mpr
    refine ⟨ha, ?_, ?_⟩
    · intro i hi
      rcases (hmax i hi).lt_or_eq with h | h
      · exact ((hp i hi).2.mp h).le
      · exact ((hp i hi).1.mp h).le
    · intro i hi heq
      exact htie i hi ((hp i hi).1.mpr heq)

/-- General score-grid divisibility law: any `binary32` sum whose bias operand satisfies
`2^(g + 24) ≤ magnitude b` lands on the `2^g`-tick grid. -/
theorem policyScoreGrid_score_grid {g a b : ℕ} {s : ℤ}
    (hb : 2 ^ (g + 24) ≤ magnitude b) (hs : add? a b = some s) :
    ((2 ^ g : ℕ) : ℤ) ∣ s :=
  add_grid hb hs

/-- General decision-recovery theorem: when every roster score is produced by a `binary32`
addition with bias magnitude `≥ 2^(g + 24)` and the probability head's collision cutoff satisfies
`cutoff < 2^g`, probabilities recover both `firstMax s L` and the full maximizing tie class. -/
theorem policyScoreGrid_decision {L : Finset ι} {s : ι → ℤ} {p : ι → β} {g cutoff : ℕ}
    (writer : ∀ i ∈ L, ∃ a b, 2 ^ (g + 24) ≤ magnitude b ∧ add? a b = some (s i))
    (head : HeadAtMaximum L s p cutoff)
    (sep : cutoff < 2 ^ g) :
    firstMax p L = firstMax s L ∧
    ∀ a ∈ L, (∀ j ∈ L, s j ≤ s a) → ∀ i ∈ L, (s i = s a ↔ p i = p a) := by
  have grid : ∀ i ∈ L, ((2 ^ g : ℕ) : ℤ) ∣ s i := by
    intro i hi
    obtain ⟨a, b, hb, he⟩ := writer i hi
    exact policyScoreGrid_score_grid hb he
  exact ⟨firstMax_from_probabilities grid head sep,
    fun _ ha hm i hi => (top_comparisons grid head sep ha hm i hi).1⟩

end PolicyScoreGrid

end StandaloneProofs.FloatingPointVerification.Binary32OctagonGaloisAndMonotoneLatticeSynthesis
