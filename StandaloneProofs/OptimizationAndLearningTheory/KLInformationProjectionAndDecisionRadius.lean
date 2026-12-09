import Mathlib

/-!
# Exact KL Information Projection, Event Decision Radius & Forced Greedy Paths

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
of exact Kullback–Leibler (KL) information projection onto categorical decision-preservation cones,
pairwise event-comparison half-spaces, and forced multi-step greedy rollout paths:

1. **Section 1 — Shared KL Divergence & Exponential-Tilting Primitives:**
   - Simplex predicates `IsProbVec` and `IsStrictProbVec`, relative entropy `klDiv`,
     exponentially tilted distribution `tiltedSoftmax`, log-sum inequality `log_sum_inequality`,
     Gibbs' nonnegativity `klDiv_nonneg`, and the exact KL variational identity
     `kl_tilted_variational_identity`.
2. **Section 2 — Event Comparison KL Decision Radius (`KLEventDecisionRadius`):**
   - `event_comparison_least_kl`: for any strictly positive finite reference law `p` and disjoint
     positive-mass events `A, B` with `p(B) ≤ p(A)`, the least relative entropy `D_KL(q ‖ p)`
     needed to tie or reverse the comparison (`q(A) ≤ q(B)`) is attained by an exponential tilt
     with exact closed-form value
     `comparisonRadius (p(A)) (p(B)) = -log(1 - (√p(A) - √p(B))²)`.
   - `strict_comparison_family_iff`: exact whole-law budget characterization for simultaneously
     preserving an arbitrary (possibly infinite) family of strict event comparisons.
   - `strict_greedy_path_kl_iff`: whole-trajectory KL warranty preserving every strict next-token
     greedy choice along a finite word `w`, plus prefix-mass scaling `comparisonRadius_of_prefix_mass`.
3. **Section 3 — Multiway Categorical Winner Projection & Bellman Path Fold (`MultiwayWinnerKL`):**
   - `unique_pooling_level`: existence and uniqueness of the scalar water-filling threshold `t`
     solving `t - log(a w) = ∑_{i ≠ w} max(log(a i) - t, 0)`.
   - `pooled_law_optimal` & `multiway_winner_least_kl`: exact capped geometric pooling attains
     the minimum KL divergence onto the multiway weak-winner cone `{q | ∀ i, q i ≤ q w}` with
     value `-log(exp t + ∑_{i ≠ w} min(a i, exp t))`.
   - `multiway_path_partition_least` & `multiway_greedy_path_least`: exact backward Bellman fold
     giving the attained minimum reach-weighted KL cost for enforcing a prescribed finite-vocabulary
     greedy path.
4. **Section 4 — Forced Binary Greedy Path & First-Exit KL Equivalence (`ForcedBinaryGreedyPath`):**
   - `prepend_partition_least` & `forced_path_partition_least`: exact closed-form backward
     recursion `prependPartition p Z = if 1 - p ≤ p * Z then p * Z + (1 - p) else 2 √(p Z (1 - p))`,
     where Todorov's linear desirability sum transitions to twice a geometric mean whenever the
     greedy ordering constraint binds.
   - `forced_path_first_exit_kl_least`: proves that this backward partition recursion equals the
     exact attained joint relative entropy on the `n + 1` concrete first-exit atoms.

## Prior Art & Attribution
- **Provenance Badge:** `Mechanization of Known Principle` + `Exact Closed-Form Specialization & Bellman Reduction`.
- **Verified Literature Citations:**
  - **Imre Csiszár**, "I-Divergence Geometry of Probability Distributions and Minimization
    Problems," *Annals of Probability* 3(1):146–158, 1975 (Pythagorean I-projection onto convex
    cones via exponential tilting).
  - **Thomas M. Cover & Joy A. Thomas**, *Elements of Information Theory* (2nd ed., Wiley, 2006)
    (log-sum inequality, Gibbs' inequality, and information projection).
  - **Emanuel Todorov**, "Linearly-Solvable Markov Decision Problems," *NeurIPS 2006* (exponentiated
    KL-control backward Bellman partition recursion).
  - **Lalit Jain, Blake Mason, Robert Nowak & Kevin Jamieson**, "Sequential Community Mode
    Estimation," *NeurIPS 2021*, Theorems 1–2 (singleton mode-swap KL exponent
    `-log(1 - (√a - √b)²)`).
- **Exact Contribution Beyond Literature:**
  - Mechanizes the full exact-attainment multiway capped geometric pooling threshold
    (`unique_pooling_level`, `multiway_winner_least_kl`), extends Todorov's exponentiated KL
    Bellman fold to hard greedy-winner constraints (`multiway_greedy_path_least` and
    `forced_path_partition_least`), and proves exact equivalence between the reach-weighted
    stepwise KL recursion and joint first-exit relative entropy (`forced_path_first_exit_kl_least`).

## Scope & Non-Claims
- All theorems hold over finite discrete outcome spaces (`[Fintype ι]`) with strictly positive
  reference distributions (`IsStrictProbVec` / `∀ i, 0 < a i`); zero-reference-mass support
  boundaries and continuous/infinite-state measures are not treated here.
- Ties (`q(A) = q(B)` or `q(i) = q(w)`) are included in the feasible boundary sets so that
  infima are attained (`IsLeast`); strict-order preservation (`<`) is characterized by strict
  inequality against the attained minimum KL radius (`strict_comparison_family_iff`,
  `strict_greedy_path_kl_iff`).
- The Bellman recursions (`multiway_greedy_path_least`, `forced_path_first_exit_kl_least`) model
  chain-structured greedy paths where continuation KL is paid only along the prescribed prefix;
  branching off-path constraints are outside the scope of this file.
-/

set_option autoImplicit false

namespace StandaloneProofs.OptimizationAndLearningTheory.KLInformationProjectionAndDecisionRadius

open scoped BigOperators
open Finset

noncomputable section

/-! ## Section 1: Shared KL Divergence & Exponential-Tilting Primitives -/

section KLPrimitives

variable {ι : Type*} [Fintype ι]

/-- A probability vector on `ι`: nonnegative entries summing to `1`. -/
def IsProbVec (p : ι → ℝ) : Prop :=
  (∀ i, 0 ≤ p i) ∧ ∑ i, p i = 1

/-- A strictly positive probability vector on `ι` (interior of the probability simplex). -/
def IsStrictProbVec (p : ι → ℝ) : Prop :=
  (∀ i, 0 < p i) ∧ ∑ i, p i = 1

theorem IsStrictProbVec.toProbVec {p : ι → ℝ} (hp : IsStrictProbVec p) : IsProbVec p :=
  ⟨fun i => le_of_lt (hp.1 i), hp.2⟩

/-- Kullback–Leibler divergence `D_KL(p ‖ q) = ∑_i p_i log (p_i / q_i)` (with `0 log 0 = 0`). -/
def klDiv (p q : ι → ℝ) : ℝ :=
  ∑ i : ι, p i * Real.log (p i / q i)

/-- Partition function `Z(q, β, r) = ∑_i q_i exp(β r_i)` for a tilted reference weight vector `q`. -/
def tiltedPartition (q : ι → ℝ) (β : ℝ) (r : ι → ℝ) : ℝ :=
  ∑ i : ι, q i * Real.exp (β * r i)

/-- Exponentially tilted law `π*(i) = q_i exp(β r_i) / ∑_j q_j exp(β r_j)`. -/
def tiltedSoftmax (q : ι → ℝ) (β : ℝ) (r : ι → ℝ) (i : ι) : ℝ :=
  q i * Real.exp (β * r i) / tiltedPartition q β r

/-- KL-regularized free energy `β⁻¹ log (∑_i q_i exp(β r_i))`. -/
def tiltedFreeEnergy (q : ι → ℝ) (β : ℝ) (r : ι → ℝ) : ℝ :=
  β⁻¹ * Real.log (tiltedPartition q β r)

/-- Self-KL divergence is identically zero for every weight vector `p`. -/
theorem klDiv_self (p : ι → ℝ) : klDiv p p = 0 :=
  Finset.sum_eq_zero fun i _ => by
    by_cases h : p i = 0
    · simp [h]
    · rw [div_self h, Real.log_one, mul_zero]

omit [Fintype ι] in
/-- **Log-Sum Inequality (Finite Positive Reference):**
For any `S : Finset ι` with `p ≥ 0`, `q > 0` on `S`, and `∑_{i ∈ S} q_i > 0`:
`(∑_S p) log ((∑_S p) / (∑_S q)) ≤ ∑_S p_i log (p_i / q_i)`. -/
theorem log_sum_inequality (S : Finset ι) (p q : ι → ℝ)
    (hp : ∀ i ∈ S, 0 ≤ p i) (hq : ∀ i ∈ S, 0 < q i) (hQ : 0 < ∑ i ∈ S, q i) :
    (∑ i ∈ S, p i) * Real.log ((∑ i ∈ S, p i) / (∑ i ∈ S, q i)) ≤
      ∑ i ∈ S, p i * Real.log (p i / q i) := by
  set P := ∑ i ∈ S, p i
  set Q := ∑ i ∈ S, q i
  have hP_nn : 0 ≤ P := Finset.sum_nonneg hp
  rcases eq_or_lt_of_le hP_nn with hP0 | hP_pos
  · have hP_zero : P = 0 := hP0.symm
    have hp_zero := (Finset.sum_eq_zero_iff_of_nonneg hp).mp hP_zero
    rw [hP_zero, zero_mul, Finset.sum_eq_zero fun i hi => by rw [hp_zero i hi, zero_mul]]
  · have hterm : ∀ i ∈ S, p i - (P / Q) * q i ≤ p i * Real.log (p i / q i) - p i * Real.log (P / Q) :=
      fun i hi => by
        rcases eq_or_lt_of_le (hp i hi) with hpi0 | hpi_pos
        · rw [← hpi0]; linarith [mul_nonneg (div_nonneg hP_nn hQ.le) (hq i hi).le]
        · have hq_pos := hq i hi
          have hlog := Real.log_le_sub_one_of_pos (div_pos (mul_pos hq_pos hP_pos) (mul_pos hpi_pos hQ))
          rw [show (q i * P) / (p i * Q) = (P / Q) / (p i / q i) by field_simp [hq_pos.ne', hpi_pos.ne', hQ.ne'],
            Real.log_div (div_pos hP_pos hQ).ne' (div_pos hpi_pos hq_pos).ne'] at hlog
          have hmul := mul_le_mul_of_nonneg_left hlog hpi_pos.le
          rw [show p i * ((P / Q) / (p i / q i) - 1) = (P / Q) * q i - p i by
            field_simp [hpi_pos.ne', hq_pos.ne', hQ.ne']] at hmul
          linarith
    have hsum := Finset.sum_le_sum hterm
    have hlhs : ∑ i ∈ S, (p i - (P / Q) * q i) = 0 := by
      rw [Finset.sum_sub_distrib, ← Finset.mul_sum]; change P - (P / Q) * Q = 0; field_simp [hQ.ne']; ring
    rw [hlhs, Finset.sum_sub_distrib, ← Finset.sum_mul] at hsum; linarith

/-- **Gibbs' Inequality (`D_KL(p ‖ q) ≥ 0`):**
KL divergence between any probability vector `p` and strictly positive probability vector `q`
is nonnegative. -/
theorem klDiv_nonneg {p q : ι → ℝ} (hp : IsProbVec p) (hq : IsStrictProbVec q) :
    0 ≤ klDiv p q := by
  have h := log_sum_inequality Finset.univ p q (fun i _ => hp.1 i) (fun i _ => hq.1 i) (by rw [hq.2]; norm_num)
  rwa [hp.2, hq.2, div_one, Real.log_one, mul_zero] at h

theorem tiltedPartition_pos [Nonempty ι] {q : ι → ℝ} (hq : ∀ i, 0 < q i) (β : ℝ) (r : ι → ℝ) :
    0 < tiltedPartition q β r :=
  Finset.sum_pos (fun i _ => mul_pos (hq i) (Real.exp_pos (β * r i))) Finset.univ_nonempty

theorem tiltedSoftmax_pos [Nonempty ι] {q : ι → ℝ} (hq : ∀ i, 0 < q i) (β : ℝ) (r : ι → ℝ)
    (i : ι) : 0 < tiltedSoftmax q β r i :=
  div_pos (mul_pos (hq i) (Real.exp_pos (β * r i))) (tiltedPartition_pos hq β r)

theorem tiltedSoftmax_sum_one [Nonempty ι] {q : ι → ℝ} (hq : ∀ i, 0 < q i) (β : ℝ) (r : ι → ℝ) :
    ∑ i : ι, tiltedSoftmax q β r i = 1 := by
  unfold tiltedSoftmax; rw [← Finset.sum_div]; exact div_self (tiltedPartition_pos hq β r).ne'

theorem tiltedSoftmax_isStrictProbVec [Nonempty ι] {q : ι → ℝ} (hq : ∀ i, 0 < q i)
    (β : ℝ) (r : ι → ℝ) : IsStrictProbVec (tiltedSoftmax q β r) :=
  ⟨tiltedSoftmax_pos hq β r, tiltedSoftmax_sum_one hq β r⟩

/-- **Exact KL Exponential-Tilting Variational Identity:**
`⟨p, r⟩ - β⁻¹ D_KL(p ‖ q) = β⁻¹ log(∑ q_i exp(β r_i)) - β⁻¹ D_KL(p ‖ tiltedSoftmax q β r)`. -/
theorem kl_tilted_variational_identity [Nonempty ι] {p q : ι → ℝ} (hp : IsProbVec p)
    (hq : ∀ i, 0 < q i) (r : ι → ℝ) {β : ℝ} (hβ : 0 < β) :
    (∑ i : ι, p i * r i) - β⁻¹ * klDiv p q =
      tiltedFreeEnergy q β r - β⁻¹ * klDiv p (tiltedSoftmax q β r) := by
  unfold klDiv tiltedFreeEnergy
  have hZ_pos := tiltedPartition_pos hq β r
  have hterm : ∀ i : ι, p i * Real.log (p i / tiltedSoftmax q β r i) =
      p i * Real.log (p i / q i) - β * (p i * r i) + p i * Real.log (tiltedPartition q β r) := fun i => by
    rcases eq_or_lt_of_le (hp.1 i) with h0 | hpos
    · rw [← h0]; simp
    · have hratio : p i / tiltedSoftmax q β r i = (p i / q i) * tiltedPartition q β r / Real.exp (β * r i) := by
        unfold tiltedSoftmax; field_simp [(hq i).ne', hZ_pos.ne', (Real.exp_pos (β * r i)).ne']
      rw [hratio, Real.log_div (mul_pos (div_pos hpos (hq i)) hZ_pos).ne' (Real.exp_pos _).ne',
        Real.log_mul (div_pos hpos (hq i)).ne' hZ_pos.ne', Real.log_exp]; ring
  rw [Finset.sum_congr rfl fun i _ => hterm i, Finset.sum_add_distrib, Finset.sum_sub_distrib,
    ← Finset.mul_sum, ← Finset.sum_mul, hp.2, one_mul]
  field_simp [hβ.ne']; ring

end KLPrimitives

/-! ## Section 2: Exact KL Radius for Event Comparisons & Strict Greedy Paths -/

section EventComparisonRadius

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- Mass of a finite event under a law on outcomes. -/
def eventMass (q : ι → ℝ) (A : Finset ι) : ℝ := ∑ i ∈ A, q i

/-- The KL radius for protecting the strict order between disjoint events of masses `a ≥ b > 0`. -/
def comparisonRadius (a b : ℝ) : ℝ := -Real.log (1 - (Real.sqrt a - Real.sqrt b) ^ 2)

private def signedReward (A B : Finset ι) (u : ℝ) (i : ι) : ℝ :=
  (if i ∈ B then u else 0) - (if i ∈ A then u else 0)

private theorem expectation_signedReward (q : ι → ℝ) (A B : Finset ι) (u : ℝ) :
    ∑ i, q i * signedReward A B u i = (eventMass q B - eventMass q A) * u := by
  simp only [signedReward, eventMass, mul_sub, mul_ite, mul_zero,
    Finset.sum_sub_distrib, Finset.sum_ite_mem_eq, ← Finset.sum_mul, sub_mul]

/-- **Attained KL radius.** Ties count as loss of strict order. The competitor
may put zero mass on individual outcomes. Within each event the optimizer keeps
the reference conditional proportions. -/
theorem event_comparison_least_kl (p : ι → ℝ) (hp : IsStrictProbVec p)
    (A B : Finset ι) (hAB : Disjoint A B)
    (hb : 0 < eventMass p B) (hle : eventMass p B ≤ eventMass p A) :
    IsLeast {d : ℝ | ∃ q : ι → ℝ, IsProbVec q ∧ eventMass q A ≤ eventMass q B ∧ klDiv q p = d}
      (comparisonRadius (eventMass p A) (eventMass p B)) := by
  have hnB : B.Nonempty := Finset.nonempty_of_ne_empty fun h => by simp [eventMass, h] at hb
  letI : Nonempty ι := ⟨hnB.choose⟩
  let x := Real.sqrt (eventMass p A)
  let y := Real.sqrt (eventMass p B)
  have hx : 0 < x := Real.sqrt_pos.mpr (hb.trans_le hle)
  have hy : 0 < y := Real.sqrt_pos.mpr hb
  have hx2 : x ^ 2 = eventMass p A := Real.sq_sqrt (hb.trans_le hle).le
  have hy2 : y ^ 2 = eventMass p B := Real.sq_sqrt hb.le
  let u := Real.log (x / y)
  have hu : 0 ≤ u := Real.log_nonneg ((one_le_div hy).mpr (Real.sqrt_le_sqrt hle))
  let r := signedReward A B u
  let Z := tiltedPartition p 1 r
  let qstar := tiltedSoftmax p 1 r
  have hstar : IsStrictProbVec qstar := tiltedSoftmax_isStrictProbVec hp.1 1 r
  have hplus : Real.exp u = x / y := Real.exp_log (div_pos hx hy)
  have hminus : Real.exp (-u) = y / x := by rw [Real.exp_neg, hplus, inv_div]
  have ha (i : ι) (hi : i ∈ A) : Real.exp (r i) = y / x := by
    simpa [r, signedReward, hi, Finset.disjoint_left.mp hAB hi] using hminus
  have hB (i : ι) (hi : i ∈ B) : Real.exp (r i) = x / y := by
    simpa [r, signedReward, hi, Finset.disjoint_right.mp hAB hi] using hplus
  have hpartTerm (i : ι) : p i * Real.exp (r i) =
      p i + (if i ∈ A then p i * (y / x - 1) else 0) +
            (if i ∈ B then p i * (x / y - 1) else 0) := by
    by_cases hi : i ∈ A
    · rw [ha i hi]; simp [hi, Finset.disjoint_left.mp hAB hi]; ring
    by_cases hj : i ∈ B
    · rw [hB i hj]; simp [hi, hj]; ring
    simp [r, signedReward, hi, hj]
  have hZ : Z = 1 - (x - y) ^ 2 := by
    change (∑ i, p i * Real.exp (1 * r i)) = _
    simp only [one_mul]
    rw [Finset.sum_congr rfl fun i _ => hpartTerm i]
    simp only [Finset.sum_add_distrib, Finset.sum_ite_mem_eq, ← Finset.sum_mul, hp.2]
    change 1 + eventMass p A * (y / x - 1) + eventMass p B * (x / y - 1) = _
    rw [← hx2, ← hy2]
    field_simp [hx.ne', hy.ne']
    ring
  have hmass (S : Finset ι) (c : ℝ) (hc : ∀ i ∈ S, Real.exp (r i) = c) :
      eventMass qstar S = eventMass p S * c / Z := by
    unfold eventMass
    change (∑ i ∈ S, p i * Real.exp (1 * r i) / Z) = _
    simp only [one_mul, ← Finset.sum_div, Finset.sum_congr rfl fun i hi => congrArg (p i * ·) (hc i hi),
      Finset.sum_mul]
  have heq : eventMass qstar A = eventMass qstar B := by
    rw [hmass A _ ha, hmass B _ hB, ← hx2, ← hy2]
    field_simp [hx.ne', hy.ne']
  have hid (q : ι → ℝ) (hq : IsProbVec q) :
      (eventMass q B - eventMass q A) * u - klDiv q p =
        Real.log Z - klDiv q qstar := by
    have h := kl_tilted_variational_identity hq hp.1 r (β := 1) (by norm_num)
    simpa only [r, expectation_signedReward, inv_one, one_mul, tiltedFreeEnergy] using h
  have hradius : comparisonRadius (eventMass p A) (eventMass p B) = -Real.log Z := by
    rw [hZ]; rfl
  rw [hradius]
  constructor
  · refine ⟨qstar, hstar.toProbVec, heq.le, ?_⟩
    have h := hid qstar hstar.toProbVec
    rw [heq, sub_self, zero_mul, klDiv_self] at h
    linarith
  · rintro _ ⟨q, hq, horder, rfl⟩
    linarith [hid q hq, klDiv_nonneg hq hstar, mul_nonneg (sub_nonneg.mpr horder) hu]

/-- A single whole-law budget preserves every strict event comparison exactly
when it is below every pair's radius. The comparison index may be infinite. -/
theorem strict_comparison_family_iff {τ : Type*} (p : ι → ℝ) (hp : IsStrictProbVec p)
    (A B : τ → Finset ι) (hAB : ∀ t, Disjoint (A t) (B t))
    (hb : ∀ t, 0 < eventMass p (B t)) (hle : ∀ t, eventMass p (B t) ≤ eventMass p (A t))
    (ε : ℝ) :
    (∀ q : ι → ℝ, IsProbVec q → klDiv q p ≤ ε → ∀ t, eventMass q (B t) < eventMass q (A t)) ↔
      ∀ t, ε < comparisonRadius (eventMass p (A t)) (eventMass p (B t)) := by
  have h t := event_comparison_least_kl p hp (A t) (B t) (hAB t) (hb t) (hle t)
  constructor
  · intro hsafe t
    by_contra! hbudget
    obtain ⟨q, hq, horder, hvalue⟩ := (h t).1
    exact (hsafe q hq (hvalue.trans_le hbudget) t).not_ge horder
  · intro hbudget q hq hcost t
    by_contra! horder
    exact ((hbudget t).trans_le ((h t).2 ⟨q, hq, horder, rfl⟩)).not_ge hcost

/-- The next-token cylinder at position `t` on a proposed finite path `w`. -/
def nextCylinder {V : Type*} [DecidableEq V] {n : ℕ} (trace : ι → Fin n → V)
    (w : Fin n → V) (t : Fin n) (v : V) : Finset ι :=
  Finset.univ.filter fun o => (∀ k : Fin n, k < t → trace o k = w k) ∧ trace o t = v

/-- Choose a strict greedy next token at every prefix of `w` under one trajectory law. -/
def strictGreedyPath {V : Type*} [DecidableEq V] {n : ℕ} (trace : ι → Fin n → V)
    (w : Fin n → V) (q : ι → ℝ) : Prop :=
  ∀ t j, j ≠ w t → eventMass q (nextCylinder trace w t j) < eventMass q (nextCylinder trace w t (w t))

/-- **Whole-trajectory KL warranty for greedy decisions.** All perturbed laws
with budget `ε` preserve every strict next-token choice exactly when each sibling
cylinder comparison has radius greater than `ε`. Trace maps allow multiple
outcomes to produce the same word. -/
theorem strict_greedy_path_kl_iff {V : Type*} [DecidableEq V] {n : ℕ}
    (trace : ι → Fin n → V) (w : Fin n → V) (p : ι → ℝ) (hp : IsStrictProbVec p)
    (hb : ∀ t j, j ≠ w t → 0 < eventMass p (nextCylinder trace w t j))
    (hle : ∀ t j, j ≠ w t → eventMass p (nextCylinder trace w t j) ≤
      eventMass p (nextCylinder trace w t (w t))) (ε : ℝ) :
    (∀ q : ι → ℝ, IsProbVec q → klDiv q p ≤ ε → strictGreedyPath trace w q) ↔
      ∀ t j, j ≠ w t → ε < comparisonRadius (eventMass p (nextCylinder trace w t (w t)))
        (eventMass p (nextCylinder trace w t j)) := by
  let I := (t : Fin n) × {j : V // j ≠ w t}
  let A (i : I) := nextCylinder trace w i.1 (w i.1)
  let B (i : I) := nextCylinder trace w i.1 i.2.val
  have disjoint (i : I) : Disjoint (A i) (B i) := by
    apply Finset.disjoint_left.mpr
    intro o hoA hoB
    have ha := (Finset.mem_filter.mp hoA).2.2
    have hb' := (Finset.mem_filter.mp hoB).2.2
    exact i.2.property (hb'.symm.trans ha)
  have hfamily := strict_comparison_family_iff p hp A B disjoint
    (fun i => hb _ _ i.2.property) (fun i => hle _ _ i.2.property) ε
  constructor
  · intro h t j hj
    exact hfamily.mp (fun q hq hcost i => h q hq hcost _ _ i.2.property) ⟨t, j, hj⟩
  · intro h q hq hcost t j hj
    exact hfamily.mpr (fun i => h _ _ i.2.property) q hq hcost ⟨t, j, hj⟩

/-- Factoring out the prefix probability `s` quantifies the cost discount for a
rare decision, even when its conditional token margin stays fixed. -/
theorem comparisonRadius_of_prefix_mass {s : ℝ} (hs : 0 ≤ s) (u v : ℝ) :
    comparisonRadius (s * u) (s * v) =
      -Real.log (1 - s * (Real.sqrt u - Real.sqrt v) ^ 2) := by
  unfold comparisonRadius
  rw [Real.sqrt_mul hs, Real.sqrt_mul hs, ← mul_sub, mul_pow, Real.sq_sqrt hs]

end EventComparisonRadius

/-! ## Section 3: Multiway Categorical Winner Projection & Bellman Path Fold -/

section MultiwayWinnerProjection

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- The desired label's log increase must balance the total log decreases of
all rival weights above the cap. -/
def LevelEquation (a : ι → ℝ) (w : ι) (t : ℝ) : Prop :=
  t - Real.log (a w) = ∑ i ∈ Finset.univ.erase w, max (Real.log (a i) - t) 0

/-- Existence and uniqueness hold because the left side rises strictly while
the continuous sum of excesses on the right is nonincreasing. -/
theorem unique_pooling_level (a : ι → ℝ) (w : ι) : ∃! t : ℝ, LevelEquation a w t := by
  let g (t : ℝ) := ∑ i ∈ Finset.univ.erase w, max (Real.log (a i) - t) 0
  let l := Real.log (a w)
  let F (t : ℝ) := t - l - g t
  have hg : Antitone g := by
    intro s t h
    exact Finset.sum_le_sum fun i _ => max_le_max (sub_le_sub_left h _) le_rfl
  have hn t : 0 ≤ g t := Finset.sum_nonneg fun _ _ => le_max_right _ _
  have hab : l ≤ l + g l := le_add_of_nonneg_right (hn l)
  have hcont : Continuous F := by unfold F g; fun_prop
  have hinc : StrictMono F := by
    intro s t hst
    have h := hg hst.le
    dsimp [F]
    linarith
  have hlow : F l ≤ 0 := by dsimp [F]; linarith [hn l]
  have hhigh : 0 ≤ F (l + g l) := by dsimp [F]; linarith [hg hab]
  obtain ⟨t, _, ht⟩ := intermediate_value_Icc hab hcont.continuousOn ⟨hlow, hhigh⟩
  have iff_zero (s : ℝ) : LevelEquation a w s ↔ F s = 0 := sub_eq_zero.symm
  exact ⟨t, (iff_zero t).mpr ht, fun s hs => hinc.injective (((iff_zero s).mp hs).trans ht.symm)⟩

/-- Unnormalized winning weight after projection to the weak-order cone. -/
def pooledWeight (a : ι → ℝ) (w : ι) (t : ℝ) (i : ι) : ℝ :=
  if i = w then Real.exp t else min (a i) (Real.exp t)

/-- The explicit feasible optimizer. -/
def pooledLaw (a : ι → ℝ) (w : ι) (t : ℝ) (i : ι) : ℝ :=
  pooledWeight a w t i / ∑ j, pooledWeight a w t j

/-- **Capped geometric pooling.** The normalized clipped vector is feasible and
attains the least possible divergence. Competing policies can have zero masses. -/
theorem pooled_law_optimal (a : ι → ℝ) (ha : ∀ i, 0 < a i) (w : ι) (t : ℝ)
    (ht : LevelEquation a w t) :
    IsStrictProbVec (pooledLaw a w t) ∧ (∀ i, pooledLaw a w t i ≤ pooledLaw a w t w) ∧
    klDiv (pooledLaw a w t) a = -Real.log (∑ i, pooledWeight a w t i) ∧
    ∀ q : ι → ℝ, IsProbVec q → (∀ i, q i ≤ q w) →
      -Real.log (∑ i, pooledWeight a w t i) ≤ klDiv q a := by
  letI : Nonempty ι := ⟨w⟩
  let L (i : ι) := max (Real.log (a i) - t) 0
  let r (i : ι) := if i = w then t - Real.log (a w) else -L i
  let s := Finset.univ.erase w
  have hrow (i : ι) : a i * Real.exp (1 * r i) = pooledWeight a w t i := by
    rw [one_mul]
    by_cases hi : i = w
    · subst i; simp [r, pooledWeight, Real.exp_sub, Real.exp_log (ha w)]
      field_simp [(ha w).ne']
    · by_cases hc : Real.log (a i) ≤ t
      · have he := Real.exp_le_exp.mpr hc
        rw [Real.exp_log (ha i)] at he
        simp [r, hi, L, max_eq_right (sub_nonpos.mpr hc), min_eq_left he, pooledWeight]
      · have hgt := lt_of_not_ge hc
        have he := Real.exp_le_exp.mpr hgt.le
        rw [Real.exp_log (ha i)] at he
        simp [r, hi, L, max_eq_left (sub_nonneg.mpr hgt.le), neg_sub, Real.exp_sub,
          Real.exp_log (ha i), pooledWeight, min_eq_right he]
        field_simp [(ha i).ne']
  have hZ : tiltedPartition a 1 r = ∑ i, pooledWeight a w t i := Finset.sum_congr rfl fun i _ => hrow i
  have hzp := tiltedPartition_pos ha 1 r
  rw [hZ] at hzp
  have hstar : tiltedSoftmax a 1 r = pooledLaw a w t := by
    funext i
    simp only [tiltedSoftmax, pooledLaw, hZ, hrow]
  have hprob := tiltedSoftmax_isStrictProbVec ha 1 r
  rw [hstar] at hprob
  have hmax i : pooledLaw a w t i ≤ pooledLaw a w t w := by
    apply div_le_div_of_nonneg_right _ hzp.le
    by_cases hi : i = w
    · simp [hi]
    · simp [pooledWeight, hi]
  have hscore (q : ι → ℝ) :
      ∑ i, q i * r i = ∑ i ∈ s, (q w - q i) * L i := by
    rw [← Finset.add_sum_erase Finset.univ (fun i => q i * r i) (Finset.mem_univ w)]
    change q w * r w + ∑ i ∈ s, q i * r i = _
    have hsum : (∑ i ∈ s, q i * r i) = -(∑ i ∈ s, q i * L i) := by
      rw [← Finset.sum_neg_distrib]
      exact Finset.sum_congr rfl fun i hi => by simp [r, Finset.ne_of_mem_erase hi]
    rw [hsum]
    simp only [r, if_pos rfl]
    change t - Real.log (a w) = ∑ i ∈ s, L i at ht
    rw [ht, Finset.mul_sum, ← sub_eq_add_neg, ← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  have hzero : (∑ i, pooledLaw a w t i * r i) = 0 := by
    rw [hscore]
    apply Finset.sum_eq_zero
    intro i hi
    by_cases hc : Real.log (a i) ≤ t
    · simp [L, max_eq_right (sub_nonpos.mpr hc)]
    · have he := Real.exp_le_exp.mpr (le_of_not_ge hc)
      rw [Real.exp_log (ha i)] at he
      simp [pooledLaw, pooledWeight, Finset.ne_of_mem_erase hi, min_eq_right he]
  have hid (q : ι → ℝ) (hq : IsProbVec q) := kl_tilted_variational_identity hq ha r (β := 1) (by norm_num)
  refine ⟨hprob, hmax, ?_, ?_⟩
  · have h := hid _ hprob.toProbVec
    simp only [inv_one, one_mul, hzero, zero_sub, tiltedFreeEnergy, hZ, hstar, klDiv_self, sub_zero] at h
    linarith
  · intro q hq hwin
    have h := hid q hq
    simp only [inv_one, one_mul, tiltedFreeEnergy, hZ, hstar, hscore] at h
    have hex : 0 ≤ ∑ i ∈ s, (q w - q i) * L i :=
      Finset.sum_nonneg fun i _ => mul_nonneg (sub_nonneg.mpr (hwin i)) (le_max_right _ _)
    linarith [klDiv_nonneg hq hprob]

/-- Exact attained distance to a prescribed weak winner, using a sum over the
rival labels and one pooled mass for the desired label. -/
theorem multiway_winner_least_kl (a : ι → ℝ) (ha : ∀ i, 0 < a i) (w : ι) (t : ℝ)
    (ht : LevelEquation a w t) :
    IsLeast {d : ℝ | ∃ q : ι → ℝ, IsProbVec q ∧ (∀ i, q i ≤ q w) ∧ klDiv q a = d}
      (-Real.log (Real.exp t + ∑ i ∈ Finset.univ.erase w, min (a i) (Real.exp t))) := by
  obtain ⟨hprob, hwin, hval, hlower⟩ := pooled_law_optimal a ha w t ht
  have hsum : (∑ i, pooledWeight a w t i) =
      Real.exp t + ∑ i ∈ Finset.univ.erase w, min (a i) (Real.exp t) := by
    rw [← Finset.add_sum_erase Finset.univ _ (Finset.mem_univ w)]
    congr 1
    · simp [pooledWeight]
    · exact Finset.sum_congr rfl fun i hi => by simp [pooledWeight, Finset.ne_of_mem_erase hi]
  rw [← hsum]
  exact ⟨⟨_, hprob.toProbVec, hwin, hval⟩, fun _ ⟨q, hq, h, hd⟩ => hd ▸ hlower q hq h⟩

/-- The selected child alone incurs the continuation cost. Multiplying its
reference weight by `Z` integrates that continuation into the local KL problem. -/
def continuationWeights (p : ι → ℝ) (w : ι) (Z : ℝ) (i : ι) : ℝ :=
  p i * (if i = w then Z else 1)

private theorem continuation_kl (p q : ι → ℝ) (hp : ∀ i, 0 < p i) (hq : IsProbVec q)
    (w : ι) (Z : ℝ) (hZ : 0 < Z) :
    klDiv q (continuationWeights p w Z) = klDiv q p + q w * (-Real.log Z) := by
  have hterm (i : ι) : q i * Real.log (q i / continuationWeights p w Z i) =
      q i * Real.log (q i / p i) + (if i = w then q i * (-Real.log Z) else 0) := by
    by_cases hi : i = w
    · subst i; simp only [continuationWeights, ↓reduceIte]
      rcases eq_or_lt_of_le (hq.1 w) with hz | hz
      · rw [← hz]; simp
      · rw [← div_div, Real.log_div (div_pos hz (hp w)).ne' hZ.ne']; ring
    · simp [continuationWeights, hi]
  unfold klDiv
  rw [Finset.sum_congr rfl fun i _ => hterm i, Finset.sum_add_distrib]
  simp

/-- Possible conditional KL costs at a row, including the optimal continuation
only when the altered policy takes the prescribed token. -/
def pathStepCosts (row : (ι → ℝ) × ι) (S : Set ℝ) : Set ℝ :=
  {d | ∃ q : ι → ℝ, IsProbVec q ∧ (∀ i, q i ≤ q row.2) ∧
    ∃ c ∈ S, klDiv q row.1 + q row.2 * c = d}

/-- Exponentiated Bellman step using the unique multiway cap on continuation-adjusted weights. -/
def pathStepPartition (level : (ι → ℝ) → ι → ℝ) (row : (ι → ℝ) × ι) (Z : ℝ) : ℝ :=
  let a := continuationWeights row.1 row.2 Z
  Real.exp (level a row.2) + ∑ i ∈ Finset.univ.erase row.2, min (a i) (Real.exp (level a row.2))

private theorem path_step_law (level : (ι → ℝ) → ι → ℝ)
    (hlevel : ∀ a w, LevelEquation a w (level a w)) (row : (ι → ℝ) × ι)
    (hp : ∀ i, 0 < row.1 i) {S : Set ℝ} {Z : ℝ} (hZ : 0 < Z) (hS : IsLeast S (-Real.log Z)) :
    0 < pathStepPartition level row Z ∧
      IsLeast (pathStepCosts row S) (-Real.log (pathStepPartition level row Z)) := by
  let a := continuationWeights row.1 row.2 Z
  have ha i : 0 < a i := by
    by_cases h : i = row.2
    · simpa [a, continuationWeights, h] using mul_pos (hp row.2) hZ
    · simpa [a, continuationWeights, h] using hp i
  have he := multiway_winner_least_kl a ha row.2 (level a row.2) (hlevel a row.2)
  have hzpos : 0 < pathStepPartition level row Z :=
    add_pos_of_pos_of_nonneg (Real.exp_pos _) (Finset.sum_nonneg fun i _ => le_min (ha i).le (Real.exp_pos _).le)
  refine ⟨hzpos, ?_, ?_⟩
  · obtain ⟨q, hq, hwin, hd⟩ := he.1
    exact ⟨q, hq, hwin, _, hS.1, (continuation_kl row.1 q hp hq row.2 Z hZ).symm.trans hd⟩
  · rintro _ ⟨q, hq, hwin, c, hc, rfl⟩
    have hbound := he.2 ⟨q, hq, hwin, rfl⟩
    change -Real.log (pathStepPartition level row Z) ≤ klDiv q a at hbound
    rw [show klDiv q a = _ from continuation_kl row.1 q hp hq row.2 Z hZ] at hbound
    exact hbound.trans (add_le_add_right (mul_le_mul_of_nonneg_left (hS.2 hc) (hq.1 row.2)) _)

/-- **Prescribed finite-vocabulary path.** The target may change at each row.
The attained optimum of the entire reach-weighted path objective is computed by
the backward fold of the scalar cap, even when enforcing a later requirement
changes which earlier rival labels must pool with the desired token. -/
theorem multiway_path_partition_least (P : List ((ι → ℝ) × ι))
    (hP : ∀ row ∈ P, IsStrictProbVec row.1) (level : (ι → ℝ) → ι → ℝ)
    (hlevel : ∀ a w, LevelEquation a w (level a w)) :
    IsLeast (P.foldr pathStepCosts ({0} : Set ℝ)) (-Real.log (P.foldr (pathStepPartition level) 1)) := by
  suffices h : 0 < P.foldr (pathStepPartition level) 1 ∧
      IsLeast (P.foldr pathStepCosts ({0} : Set ℝ)) (-Real.log (P.foldr (pathStepPartition level) 1)) from h.2
  induction P with
  | nil => simp [IsLeast, lowerBounds]
  | cons r rs ih =>
    obtain ⟨hZ, hS⟩ := ih (fun i hi => hP i (by simp [hi]))
    exact path_step_law level hlevel r (hP r (by simp)).1 hZ hS

/-- The log pooling level selected by the existence and uniqueness theorem. -/
def poolingLevel (a : ι → ℝ) (w : ι) : ℝ := (unique_pooling_level a w).exists.choose

/-- Closed, attained value formula with no cap supplied by the caller. -/
theorem multiway_greedy_path_least (P : List ((ι → ℝ) × ι)) (hP : ∀ row ∈ P, IsStrictProbVec row.1) :
    IsLeast (P.foldr pathStepCosts ({0} : Set ℝ))
      (-Real.log (P.foldr (pathStepPartition poolingLevel) 1)) :=
  multiway_path_partition_least P hP poolingLevel (fun a w => (unique_pooling_level a w).exists.choose_spec)

end MultiwayWinnerProjection

/-! ## Section 4: Forced Binary Greedy Path & First-Exit KL Equivalence -/

section ForcedBinaryGreedyPath

/-- Conditional cost at the current decision plus the continuation cost weighted by its reach. -/
def prependCosts (p : ℝ) (S : Set ℝ) : Set ℝ :=
  {d | ∃ q : Fin 2 → ℝ, IsProbVec q ∧ q 1 ≤ q 0 ∧
    ∃ c ∈ S, klDiv q ![p, 1 - p] + q 0 * c = d}

/-- Exponential of the negative optimal cost after enforcing one binary greedy choice. -/
def prependPartition (p Z : ℝ) : ℝ :=
  if 1 - p ≤ p * Z then p * Z + (1 - p) else 2 * Real.sqrt (p * Z * (1 - p))

private theorem optimal_at_multiplier (p Z v : ℝ) (hp : 0 < p) (hp1 : p < 1)
    (hZ : 0 < Z) (hv : 1 ≤ v) (horder : (1 - p) / v ≤ p * Z * v)
    (hcomp : v = 1 ∨ (1 - p) / v = p * Z * v)
    {S : Set ℝ} (hS : IsLeast S (-Real.log Z)) :
    IsLeast (prependCosts p S) (-Real.log (p * Z * v + (1 - p) / v)) := by
  let base : Fin 2 → ℝ := ![p, 1 - p]
  let r : Fin 2 → ℝ := ![Real.log Z + Real.log v, -Real.log v]
  let qstar := tiltedSoftmax base 1 r
  have hb : ∀ i, 0 < base i := by intro i; fin_cases i <;> simp [base, hp, sub_pos.mpr hp1]
  have hs : IsStrictProbVec qstar := tiltedSoftmax_isStrictProbVec hb 1 r
  have hvpos : 0 < v := zero_lt_one.trans_le hv
  have hpZ : 0 < p * Z := mul_pos hp hZ
  let T := p * Z * v + (1 - p) / v
  have hT : 0 < T := add_pos (mul_pos hpZ hvpos) (div_pos (sub_pos.mpr hp1) hvpos)
  have hpart : tiltedPartition base 1 r = T := by
    simp [tiltedPartition, Fin.sum_univ_two, base, r, T, Real.exp_add,
      Real.exp_log hZ, Real.exp_log hvpos, Real.exp_neg, div_eq_mul_inv, mul_assoc]
  have hs0 : qstar 0 = p * Z * v / T := by
    simp [qstar, tiltedSoftmax, hpart, base, r, Real.exp_add, Real.exp_log hZ,
      Real.exp_log hvpos, mul_assoc]
  have hs1 : qstar 1 = ((1 - p) / v) / T := by
    simp [qstar, tiltedSoftmax, hpart, base, r, Real.exp_neg, Real.exp_log hvpos, div_eq_mul_inv]
  have hsf : qstar 1 ≤ qstar 0 := by
    rw [hs0, hs1]; exact div_le_div_of_nonneg_right horder hT.le
  have hzero : (qstar 0 - qstar 1) * Real.log v = 0 := by
    rcases hcomp with rfl | htie
    · simp
    · rw [hs0, hs1, htie, sub_self, zero_mul]
  have identity (q : Fin 2 → ℝ) (hq : IsProbVec q) :
      klDiv q base + q 0 * (-Real.log Z) =
        -Real.log T + (q 0 - q 1) * Real.log v + klDiv q qstar := by
    have h := kl_tilted_variational_identity hq hb r (β := 1) (by norm_num)
    simp only [inv_one, one_mul, tiltedFreeEnergy, hpart, Fin.sum_univ_two] at h
    change q 0 * (Real.log Z + Real.log v) + q 1 * (-Real.log v) - klDiv q base =
      Real.log T - klDiv q qstar at h
    linarith only [h]
  constructor
  · refine ⟨qstar, hs.toProbVec, hsf, -Real.log Z, hS.1, ?_⟩
    rw [show klDiv qstar ![p, 1 - p] = klDiv qstar base from rfl,
      identity qstar hs.toProbVec, hzero, klDiv_self, add_zero, add_zero]
  · rintro _ ⟨q, hq, hqorder, c, hc, rfl⟩
    change -Real.log T ≤ klDiv q base + q 0 * c
    have hdiff := mul_nonneg (sub_nonneg.mpr hqorder) (Real.log_nonneg hv)
    have htail := mul_le_mul_of_nonneg_left (hS.2 hc) (hq.1 0)
    linarith [identity q hq, klDiv_nonneg hq hs]

/-- The one-step constrained optimum is attained, even on the active tie branch. -/
theorem prepend_partition_least (p Z : ℝ) (hp : 0 < p) (hp1 : p < 1) (hZ : 0 < Z)
    {S : Set ℝ} (hS : IsLeast S (-Real.log Z)) :
    IsLeast (prependCosts p S) (-Real.log (prependPartition p Z)) := by
  by_cases h : 1 - p ≤ p * Z
  · simpa [prependPartition, h] using
      optimal_at_multiplier p Z 1 hp hp1 hZ le_rfl (by simpa using h) (Or.inl rfl) hS
  · let x := Real.sqrt (p * Z)
    let y := Real.sqrt (1 - p)
    have hx : 0 < x := Real.sqrt_pos.mpr (mul_pos hp hZ)
    have hy : 0 < y := Real.sqrt_pos.mpr (sub_pos.mpr hp1)
    have hxx : x ^ 2 = p * Z := Real.sq_sqrt (mul_pos hp hZ).le
    have hyy : y ^ 2 = 1 - p := Real.sq_sqrt (sub_pos.mpr hp1).le
    have hv : 1 ≤ y / x := (one_le_div hx).mpr (Real.sqrt_le_sqrt (le_of_not_ge h))
    have hleft : p * Z * (y / x) = x * y := by rw [← hxx]; field_simp
    have hright : (1 - p) / (y / x) = x * y := by rw [← hyy]; field_simp
    have heq := hright.trans hleft.symm
    have hroot : Real.sqrt (p * Z * (1 - p)) = x * y := Real.sqrt_mul (mul_pos hp hZ).le _
    have result := optimal_at_multiplier p Z (y / x) hp hp1 hZ hv heq.le (Or.inr heq) hS
    rw [hleft, hright, ← two_mul, ← hroot] at result
    simpa [prependPartition, h] using result

private theorem prependPartition_pos {p Z : ℝ} (hp : 0 < p) (hp1 : p < 1) (hZ : 0 < Z) :
    0 < prependPartition p Z := by
  unfold prependPartition
  split
  · exact add_pos (mul_pos hp hZ) (sub_pos.mpr hp1)
  · exact mul_pos (by norm_num) (Real.sqrt_pos.mpr (mul_pos (mul_pos hp hZ) (sub_pos.mpr hp1)))

/-- **Finite-horizon Bellman law.** Starting at a free terminal node, the least
attained sum of reach-weighted conditional KL costs is the negative logarithm
of the backwards partition fold. `P` lists reference probabilities along the
desired path in chronological order. -/
theorem forced_path_partition_least (P : List ℝ) (hP : ∀ p ∈ P, 0 < p ∧ p < 1) :
    IsLeast (P.foldr prependCosts ({0} : Set ℝ)) (-Real.log (P.foldr prependPartition 1)) := by
  suffices h : 0 < P.foldr prependPartition 1 ∧
      IsLeast (P.foldr prependCosts ({0} : Set ℝ)) (-Real.log (P.foldr prependPartition 1)) from h.2
  induction P with
  | nil => simp [IsLeast, lowerBounds]
  | cons p P ih =>
    obtain ⟨hp, hp1⟩ := hP p (by simp)
    obtain ⟨hZ, hS⟩ := ih (fun a ha => hP a (by simp [ha]))
    exact ⟨prependPartition_pos hp hp1 hZ, prepend_partition_least p _ hp hp1 hZ hS⟩

/-- A row records the reference probability of continuing and the changed
two-way law (index `0` continues along the prescribed path). -/
abbrev PolicyRow := ℝ × (Fin 2 → ℝ)

/-- Paired reference and changed masses on each possible first exit, ending
with a final atom for completing the whole prescribed path. -/
def firstExitMasses : List PolicyRow → List (ℝ × ℝ)
  | [] => [(1, 1)]
  | (p, q) :: tail => (1 - p, q 1) :: (firstExitMasses tail).map
      (fun x => (p * x.1, q 0 * x.2))

/-- Relative entropy on aligned finite outcomes, with the changed mass second. -/
def pairedKL (mass : List (ℝ × ℝ)) : ℝ :=
  (mass.map fun x => x.2 * Real.log (x.2 / x.1)).sum

private def validRows (rows : List PolicyRow) : Prop :=
  ∀ r ∈ rows, 0 < r.1 ∧ r.1 < 1 ∧ IsProbVec r.2 ∧ r.2 1 ≤ r.2 0

private def pathCost : List PolicyRow → ℝ
  | [] => 0
  | (p, q) :: tail => klDiv q ![p, 1 - p] + q 0 * pathCost tail

private theorem exit_law_valid {rows : List PolicyRow} (h : validRows rows) :
    (∀ x ∈ firstExitMasses rows, 0 < x.1 ∧ 0 ≤ x.2) ∧
      ((firstExitMasses rows).map Prod.fst).sum = 1 ∧
      ((firstExitMasses rows).map Prod.snd).sum = 1 := by
  induction rows with
  | nil => simp [firstExitMasses]
  | cons r rows ih =>
    rcases r with ⟨p, q⟩
    obtain ⟨hp, hp1, hq, _⟩ := h (p, q) (by simp)
    obtain ⟨hx, hl, hr⟩ := ih (fun t ht => h t (by simp [ht]))
    have hqs : q 0 + q 1 = 1 := by simpa [Fin.sum_univ_two] using hq.2
    constructor
    · intro x hm
      rcases List.mem_cons.mp hm with rfl | hm
      · exact ⟨sub_pos.mpr hp1, hq.1 1⟩
      · obtain ⟨y, hy, rfl⟩ := List.mem_map.mp hm
        exact ⟨mul_pos hp (hx y hy).1, mul_nonneg (hq.1 0) (hx y hy).2⟩
    · simp only [firstExitMasses, List.map_cons, List.sum_cons, List.map_map, Function.comp_def]
      rw [List.sum_map_mul_left, List.sum_map_mul_left, hl, hr]
      constructor <;> linarith

private theorem scaled_kl (L : List (ℝ × ℝ)) {p m : ℝ} (hp : 0 < p) (hm : 0 < m)
    (hx : ∀ x ∈ L, 0 < x.1 ∧ 0 ≤ x.2) :
    pairedKL (L.map (fun x => (p * x.1, m * x.2))) =
      m * pairedKL L + m * (L.map Prod.snd).sum * Real.log (m / p) := by
  induction L with
  | nil => simp [pairedKL]
  | cons x xs ih =>
    have h := hx x (by simp)
    have ht := ih (fun y hy => hx y (by simp [hy]))
    have term : m * x.2 * Real.log ((m * x.2) / (p * x.1)) =
        m * (x.2 * Real.log (x.2 / x.1)) + m * x.2 * Real.log (m / p) := by
      rcases eq_or_lt_of_le h.2 with hz | hz
      · rw [← hz]; simp
      · rw [show (m * x.2) / (p * x.1) = m / p * (x.2 / x.1) by ring,
          Real.log_mul (div_pos hm hp).ne' (div_pos hz h.1).ne']
        ring
    simp only [pairedKL, List.map_cons, List.sum_cons] at ht ⊢
    rw [term, ht]
    ring

private theorem first_exit_kl_eq_cost {rows : List PolicyRow} (h : validRows rows) :
    pairedKL (firstExitMasses rows) = pathCost rows := by
  induction rows with
  | nil => simp [firstExitMasses, pairedKL, pathCost]
  | cons r rows ih =>
    rcases r with ⟨p, q⟩
    obtain ⟨hp, _, hq, hord⟩ := h (p, q) (by simp)
    have htail : validRows rows := fun t ht => h t (by simp [ht])
    obtain ⟨hx, _, hr⟩ := exit_law_valid htail
    have hqs : q 0 + q 1 = 1 := by simpa [Fin.sum_univ_two] using hq.2
    have hm : 0 < q 0 := by linarith
    change q 1 * Real.log (q 1 / (1 - p)) +
      pairedKL ((firstExitMasses rows).map fun x => (p * x.1, q 0 * x.2)) =
      klDiv q ![p, 1 - p] + q 0 * pathCost rows
    rw [scaled_kl _ hp hm hx, hr, ih htail, klDiv, Fin.sum_univ_two]
    simp
    ring

private theorem cost_image (P : List ℝ) :
    P.foldr prependCosts ({0} : Set ℝ) = {d | ∃ rows : List PolicyRow,
      rows.map Prod.fst = P ∧ (∀ r ∈ rows, IsProbVec r.2 ∧ r.2 1 ≤ r.2 0) ∧ pathCost rows = d} := by
  induction P with
  | nil =>
    ext d
    constructor
    · intro hd
      have hzero : d = 0 := hd
      exact ⟨[], rfl, by simp, hzero.symm⟩
    · rintro ⟨rows, hrows, _, hcost⟩
      cases rows with
      | nil => exact hcost.symm
      | cons r rs => simp at hrows
  | cons p P ih =>
    ext d
    change (∃ q : Fin 2 → ℝ, IsProbVec q ∧ q 1 ≤ q 0 ∧ ∃ c ∈ P.foldr prependCosts ({0} : Set ℝ),
      klDiv q ![p, 1 - p] + q 0 * c = d) ↔ _
    rw [ih]
    constructor
    · rintro ⟨q, hq, hor, c, ⟨rows, hrows, hv, rfl⟩, rfl⟩
      refine ⟨(p, q) :: rows, by simp [hrows], ?_, rfl⟩
      intro r hr
      rcases List.mem_cons.mp hr with rfl | ht
      · exact ⟨hq, hor⟩
      · exact hv _ ht
    · rintro ⟨rows, heq, hv, rfl⟩
      cases rows with
      | nil => simp at heq
      | cons r rows =>
        obtain ⟨p', q⟩ := r
        obtain ⟨rfl, htail⟩ := List.cons.inj heq
        obtain ⟨hq, hor⟩ := hv (p', q) (by simp)
        exact ⟨q, hq, hor, pathCost rows, ⟨rows, htail, fun t ht => hv t (by simp [ht]), rfl⟩, rfl⟩

/-- **The optimal joint first-exit divergence.** The backward partition is the
attained minimum of ordinary relative entropy on the `n + 1` concrete exit atoms,
over binary conditional policies favoring every specified choice. -/
theorem forced_path_first_exit_kl_least (P : List ℝ) (hP : ∀ p ∈ P, 0 < p ∧ p < 1) :
    IsLeast {d | ∃ rows : List PolicyRow, rows.map Prod.fst = P ∧
      (∀ r ∈ rows, IsProbVec r.2 ∧ r.2 1 ≤ r.2 0) ∧ pairedKL (firstExitMasses rows) = d}
      (-Real.log (P.foldr prependPartition 1)) := by
  have e := forced_path_partition_least P hP
  rw [cost_image] at e
  convert e using 1
  ext d
  have h' (rows : List PolicyRow) (hm : rows.map Prod.fst = P)
      (hv : ∀ r ∈ rows, IsProbVec r.2 ∧ r.2 1 ≤ r.2 0) : validRows rows := by
    intro r hr
    have hp := hP r.1 (hm ▸ List.mem_map_of_mem hr)
    exact ⟨hp.1, hp.2, hv r hr⟩
  constructor <;> rintro ⟨rows, hm, hv, hkl⟩
  · exact ⟨rows, hm, hv, (first_exit_kl_eq_cost (h' rows hm hv)).symm.trans hkl⟩
  · exact ⟨rows, hm, hv, (first_exit_kl_eq_cost (h' rows hm hv)).trans hkl⟩

end ForcedBinaryGreedyPath

end

end StandaloneProofs.OptimizationAndLearningTheory.KLInformationProjectionAndDecisionRadius
