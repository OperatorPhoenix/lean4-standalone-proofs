import Mathlib

/-!
# Finite Donsker–Varadhan, Catoni/McAllester Quantized PAC-Bayes & Balanced-LoRA Rademacher Complexity

A self-contained Lean 4 formalization combining finite-space Donsker–Varadhan variational duality,
temperature-parameterized Catoni and optimal-`λ*` McAllester PAC-Bayes generalization ceilings,
`b`-bit quantized hypothesis bit-budget tradeoffs, and exact finite Rademacher complexity with
`GL(r)`-invariant balanced-LoRA capacity optimality:

1. **Finite KL–Entropy Foundations & Donsker–Varadhan Variational Duality:**
   - Discrete KL divergence `klDiv`, Shannon entropy `shannonEntropy`, exponentially tilted
     partition function `tiltedPartition`, and Gibbs posterior `tiltedSoftmax`.
   - Finite log-sum inequality (`log_sum_inequality`), Gibbs' inequality (`klDiv_nonneg`,
     `klDiv_eq_zero_iff`), and Shannon entropy nonnegativity (`shannonEntropy_nonneg`).
   - Exact finite Donsker–Varadhan variational identities (`donsker_varadhan_exact_identity`,
     `donsker_varadhan_inequality`, `donsker_varadhan_scaled`, `donsker_varadhan_variational_kl`).
2. **Catoni and Optimal-`λ*` McAllester PAC-Bayes Ceilings:**
   - Temperature-parameterized Catoni PAC-Bayes bounds (`pac_bayes_catoni_general`,
     `pac_bayes_catoni_hoeffding`, `pac_bayes_catoni_markov_form`).
   - Exact AM-GM temperature optimality (`am_gm_inv_linear_min`,
     `pac_bayes_catoni_optimal_lambda_attained`) and McAllester square-root generalization
     ceilings (`pac_bayes_mcallester_general`, `pac_bayes_mcallester_optimal_lambda`,
     `pac_bayes_mcallester_monotone`).
3. **`b`-Bit Quantized Hypothesis Ceilings & Uniform Lattice Tradeoff:**
   - Exact uniform-prior KL–entropy duality (`klDiv_uniformPrior_eq_log_card_sub_entropy`),
     `b log 2` KL bit-budget cap (`klDiv_le_bit_budget`), and exact point-mass sharpness
     (`klDiv_pointMass_uniformPrior_sharp`).
   - Catoni and McAllester `b`-bit PAC-Bayes ceilings (`pac_bayes_bit_budget_catoni`,
     `pac_bayes_bit_budget_mcallester`, `pac_bayes_bit_budget_single_hypothesis`), per-parameter
     grid cardinality (`uniform_grid_bit_budget_card`), and the joint lattice quantization
     approximation-vs-generalization tradeoff (`quantized_lattice_pac_bayes_tradeoff`).
4. **Rademacher Sign Orthogonality, Linear Complexity & Balanced-LoRA Capacity:**
   - Bit-flip involution proof of exact Rademacher cross-term cancellation
     (`rademacher_cross_term_zero`), sign orthogonality (`rademacher_sign_orthogonality`),
     Cauchy–Schwarz/Jensen average norm ceiling (`rademacher_cauchy_schwarz_norm_avg`), and
     Bartlett–Mendelson linear empirical Rademacher bounds (`empRademacher_linear_sup_attained`,
     `empRademacher_linear_ceiling`, `empRademacher_linear_bounded_input`).
   - Frobenius submultiplicativity (`frobSq_mul_le_mul`), `GL(r)` gauge invariance and exact
     balanced-Gram optimality (`loraCapacityProxy_min_iff_balanced_gram`,
     `loraCapacityProxy_surplus_identity`, `loraCapacityProxy_unique_orthogonal`), variational
     nuclear-norm floor and balanced-SVD attainment (`loraCapacityProxy_ge_nuclear_and_attained`),
     and the balanced-LoRA empirical Rademacher gauge-tightening ceiling
     (`empRademacher_lora_gauge_ceiling`).

## Prior Art & Attribution

- **Provenance Badge:** `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge`.
- **Verified Literature Citations:**
  - **Monroe D. Donsker and S. R. S. Varadhan (1975)**, *"Asymptotic evaluation of certain Markov
    process expectations for large time"*, *Communications on Pure and Applied Mathematics* 28 —
    variational representation of KL divergence (`𝔼_Q[f] ≤ KL(Q ‖ P) + log 𝔼_P[e^f]`).
  - **David A. McAllester (COLT 1999)**, *"Some PAC-Bayesian Theorems"*, *Machine Learning* 37(3),
    pp. 355–363.
  - **Peter L. Bartlett and Shahar Mendelson (JMLR 2002, 3)**, *"Rademacher and Gaussian
    Complexities: Risk Bounds and Structural Results"* — empirical Rademacher complexity of
    norm-bounded linear classes.
  - **Nathan Srebro (2004)**, *Learning with Matrix Factorizations*, PhD thesis, MIT — variational
    characterization of the matrix nuclear norm via `min_{B A = W} (‖B‖_F² + ‖A‖_F²) / 2`.
  - **Olivier Catoni (2007)**, *PAC-Bayesian Supervised Classification: The Thermodynamics of
    Statistical Learning*, IMS Lecture Notes–Monograph Series Vol. 56 — Catoni's
    exponential-moment PAC-Bayes bound.
  - **Sanae Lotfi, Marc Finzi, Yilun Kuang, Tim G. J. Rudner, Micah Goldblum, and Andrew Gordon
    Wilson (ICML 2024)**, *"Non-Vacuous Generalization Bounds for Large Language Models"* — `b`-bit
    quantized / SubLoRA finite-hypothesis PAC-Bayes bit-budget bounds.

## Scope & Non-Claims

- Formalizes the deterministic/finite-expectation variational inequalities (Donsker–Varadhan,
  Catoni/McAllester algebraic ceilings, finite uniform-prior bit budgets, and exact finite-sample
  Rademacher sums). High-probability concentration over random i.i.d. data draws (Markov/Hoeffding
  tail events) is parameterized as an explicit hypothesis on the empirical moment-generating
  function rather than constructed over an infinite product measure space.
- Applies to finite hypothesis spaces `ι`, finite sample rosters `Fin n`, and real finite
  matrices; does not formalize continuous-measure PAC-Bayes posteriors, infinite-dimensional RKHS
  covering numbers, or data-dependent Rademacher symmetrization tails.
-/

namespace StandaloneProofs.OptimizationAndLearningTheory.PACBayesQuantizedGeneralizationAndLoRARademacher

set_option autoImplicit false

open scoped BigOperators
open Finset Matrix

noncomputable section

/-! ## Section 1: Finite Probability Simplex, KL Divergence & Tilted Gibbs Primitives -/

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

/-- Shannon entropy `H(p) = -∑_i p_i log p_i` (with `0 log 0 = 0`). -/
def shannonEntropy (p : ι → ℝ) : ℝ :=
  -∑ i : ι, p i * Real.log (p i)

/-- Partition function `Z(q, β, r) = ∑_i q_i exp(β r_i)` for a tilted reference prior `q`. -/
def tiltedPartition (q : ι → ℝ) (β : ℝ) (r : ι → ℝ) : ℝ :=
  ∑ i : ι, q i * Real.exp (β * r i)

/-- Exponentially tilted Gibbs posterior `π*(i) = q_i exp(β r_i) / ∑_j q_j exp(β r_j)`. -/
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
For any `S : Finset ι` with `p ≥ 0` and `q > 0` on `S` and `∑_{i ∈ S} q_i > 0`:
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

/-- **Gibbs' Inequality (`D_KL(p ‖ q) ≥ 0`).** -/
theorem klDiv_nonneg {p q : ι → ℝ} (hp : IsProbVec p) (hq : IsStrictProbVec q) :
    0 ≤ klDiv p q := by
  have h := log_sum_inequality Finset.univ p q (fun i _ => hp.1 i) (fun i _ => hq.1 i) (by rw [hq.2]; norm_num)
  rwa [hp.2, hq.2, div_one, Real.log_one, mul_zero] at h

/-- **Exact Zero Characterization of KL Divergence (`D_KL(p ‖ q) = 0 ↔ p = q`).** -/
theorem klDiv_eq_zero_iff {p q : ι → ℝ} (hp : IsProbVec p) (hq : IsStrictProbVec q) :
    klDiv p q = 0 ↔ p = q := by
  refine ⟨fun hkl => ?_, fun h => h ▸ klDiv_self p⟩
  have hterm_ge : ∀ i : ι, 0 ≤ p i * Real.log (p i / q i) - (p i - q i) := fun i => by
    rcases eq_or_lt_of_le (hp.1 i) with hpi0 | hpi_pos
    · rw [← hpi0]; linarith [hq.1 i]
    · have hlog := Real.log_le_sub_one_of_pos (div_pos (hq.1 i) hpi_pos)
      rw [show Real.log (q i / p i) = -Real.log (p i / q i) by
        rw [Real.log_div (hq.1 i).ne' hpi_pos.ne', Real.log_div hpi_pos.ne' (hq.1 i).ne']; ring] at hlog
      have hmul := mul_le_mul_of_nonneg_left hlog hpi_pos.le
      rw [show p i * (q i / p i - 1) = q i - p i by field_simp [hpi_pos.ne']] at hmul; linarith
  have hsum_zero : ∑ i : ι, (p i * Real.log (p i / q i) - (p i - q i)) = 0 := by
    rw [Finset.sum_sub_distrib, Finset.sum_sub_distrib, hp.2, hq.2, sub_self, sub_zero]; exact hkl
  have heach := (Finset.sum_eq_zero_iff_of_nonneg fun j _ => hterm_ge j).mp hsum_zero
  funext i; have hi := heach i (Finset.mem_univ i)
  rcases eq_or_lt_of_le (hp.1 i) with hpi0 | hpi_pos
  · exfalso; rw [← hpi0] at hi; linarith [hq.1 i]
  · by_contra hne
    have hstrict := Real.log_lt_sub_one_of_pos (div_pos (hq.1 i) hpi_pos)
      (fun h1 => hne ((div_eq_one_iff_eq hpi_pos.ne').mp h1).symm)
    rw [show Real.log (q i / p i) = -Real.log (p i / q i) by
      rw [Real.log_div (hq.1 i).ne' hpi_pos.ne', Real.log_div hpi_pos.ne' (hq.1 i).ne']; ring] at hstrict
    have hmul := mul_lt_mul_of_pos_left hstrict hpi_pos
    rw [show p i * (q i / p i - 1) = q i - p i by field_simp [hpi_pos.ne']] at hmul; linarith

/-- Shannon entropy of any probability vector is nonnegative (`0 ≤ H(p)`). -/
theorem shannonEntropy_nonneg {p : ι → ℝ} (hp : IsProbVec p) : 0 ≤ shannonEntropy p := by
  unfold shannonEntropy
  have hle : ∑ i : ι, p i * Real.log (p i) ≤ 0 := Finset.sum_nonpos fun i _ => by
    rcases eq_or_lt_of_le (hp.1 i) with h0 | hpos
    · rw [← h0, zero_mul]
    · have hle1 : p i ≤ 1 := (Finset.single_le_sum (fun j _ => hp.1 j) (Finset.mem_univ i)).trans_eq hp.2
      exact mul_nonpos_of_nonneg_of_nonpos hpos.le (Real.log_nonpos hpos.le hle1)
  linarith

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

/-- Exact KL-regularized Gibbs variational identity:
`⟨p, r⟩ - β⁻¹ D_KL(p ‖ q) = β⁻¹ log(∑ q_i exp(β r_i)) - β⁻¹ D_KL(p ‖ tiltedSoftmax q β r)`. -/
theorem gibbs_kl_variational_identity [Nonempty ι] {p q : ι → ℝ} (hp : IsProbVec p)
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

/-- Unique Gibbs maximizer of the KL-regularized linear objective:
`⟨p, r⟩ - β⁻¹ D_KL(p ‖ q) ≤ tiltedFreeEnergy q β r`, with equality iff `p = tiltedSoftmax q β r`. -/
theorem gibbs_kl_optimal_posterior [Nonempty ι] {p q : ι → ℝ} (hp : IsProbVec p)
    (hq : ∀ i, 0 < q i) (r : ι → ℝ) {β : ℝ} (hβ : 0 < β) :
    (∑ i : ι, p i * r i) - β⁻¹ * klDiv p q ≤ tiltedFreeEnergy q β r ∧
      ((∑ i : ι, p i * r i) - β⁻¹ * klDiv p q = tiltedFreeEnergy q β r ↔
        p = tiltedSoftmax q β r) := by
  have hπ := tiltedSoftmax_isStrictProbVec hq β r
  have hid := gibbs_kl_variational_identity hp hq r hβ
  have hkl_nn := klDiv_nonneg hp hπ
  have hβinv_pos := inv_pos.mpr hβ
  refine ⟨by nlinarith, ⟨fun heq => (klDiv_eq_zero_iff hp hπ).mp (by nlinarith),
    fun hp_eq => by subst hp_eq; rw [klDiv_self] at hid; linarith⟩⟩

end KLPrimitives

/-! ## Section 2: Finite Donsker–Varadhan, Catoni & Optimal-`λ*` McAllester PAC-Bayes Ceilings -/

section DonskerVaradhan

variable {ι : Type*} [Fintype ι]

/-- Finite expectation `𝔼_p[f] = ∑_i p_i f_i`. -/
def expectedVal (p f : ι → ℝ) : ℝ :=
  ∑ i : ι, p i * f i

/-- **Finite Donsker–Varadhan Exact Variational Identity:**
`𝔼_Q[f] - D_KL(Q ‖ P) = log(∑_i P_i exp(f_i)) - D_KL(Q ‖ tiltedSoftmax P 1 f)`. -/
theorem donsker_varadhan_exact_identity [Nonempty ι] {Q P : ι → ℝ} (hQ : IsProbVec Q)
    (hP : ∀ i, 0 < P i) (f : ι → ℝ) :
    expectedVal Q f - klDiv Q P =
      Real.log (tiltedPartition P 1 f) - klDiv Q (tiltedSoftmax P 1 f) := by
  simpa [expectedVal, tiltedFreeEnergy] using
    gibbs_kl_variational_identity hQ hP f (by norm_num : (0 : ℝ) < 1)

/-- **Finite Donsker–Varadhan Variational Inequality and Unique Gibbs Posterior Attainment:**
`𝔼_Q[f] - D_KL(Q ‖ P) ≤ log(∑_i P_i exp(f_i))`, with equality iff `Q = tiltedSoftmax P 1 f`. -/
theorem donsker_varadhan_inequality [Nonempty ι] {Q P : ι → ℝ} (hQ : IsProbVec Q)
    (hP : ∀ i, 0 < P i) (f : ι → ℝ) :
    expectedVal Q f - klDiv Q P ≤ Real.log (tiltedPartition P 1 f) ∧
      (expectedVal Q f - klDiv Q P = Real.log (tiltedPartition P 1 f) ↔
        Q = tiltedSoftmax P 1 f) := by
  simpa [expectedVal, tiltedFreeEnergy] using
    gibbs_kl_optimal_posterior hQ hP f (by norm_num : (0 : ℝ) < 1)

/-- **Temperature-Scaled Donsker–Varadhan Identity and Change-of-Measure Inequality (`λ > 0`).** -/
theorem donsker_varadhan_scaled [Nonempty ι] {Q P : ι → ℝ} (hQ : IsProbVec Q)
    (hP : ∀ i, 0 < P i) (f : ι → ℝ) {lam : ℝ} (hlam : 0 < lam) :
    (lam * expectedVal Q f - klDiv Q P =
        Real.log (tiltedPartition P lam f) - klDiv Q (tiltedSoftmax P lam f)) ∧
      (expectedVal Q f ≤ (klDiv Q P + Real.log (tiltedPartition P lam f)) / lam) ∧
      (expectedVal Q f = (klDiv Q P + Real.log (tiltedPartition P lam f)) / lam ↔
        Q = tiltedSoftmax P lam f) := by
  have hid := gibbs_kl_variational_identity hQ hP f hlam
  have hopt := gibbs_kl_optimal_posterior hQ hP f hlam
  have hdiv : (klDiv Q P + Real.log (tiltedPartition P lam f)) / lam =
      lam⁻¹ * klDiv Q P + lam⁻¹ * Real.log (tiltedPartition P lam f) := by field_simp [hlam.ne']
  refine ⟨?_, ?_, (show expectedVal Q f = (klDiv Q P + Real.log (tiltedPartition P lam f)) / lam ↔
      (∑ i : ι, Q i * f i) - lam⁻¹ * klDiv Q P = tiltedFreeEnergy P lam f from by
      dsimp only [expectedVal, tiltedFreeEnergy]; rw [hdiv]; exact ⟨fun h => by linarith, fun h => by linarith⟩).trans hopt.2⟩
  · have hmul := congrArg (fun x => lam * x) hid
    dsimp only [expectedVal, tiltedFreeEnergy] at hmul ⊢
    calc lam * (∑ i : ι, Q i * f i) - klDiv Q P
        = lam * ((∑ i : ι, Q i * f i) - lam⁻¹ * klDiv Q P) := by field_simp [hlam.ne']
      _ = lam * (lam⁻¹ * Real.log (tiltedPartition P lam f) - lam⁻¹ * klDiv Q (tiltedSoftmax P lam f)) := hmul
      _ = Real.log (tiltedPartition P lam f) - klDiv Q (tiltedSoftmax P lam f) := by field_simp [hlam.ne']
  · have h1 := hopt.1; dsimp only [expectedVal, tiltedFreeEnergy] at h1 ⊢; linarith

/-- **Exact Donsker–Varadhan Dual Representation of KL Divergence:**
`D_KL(Q ‖ P) = sup_f (𝔼_Q[f] - log 𝔼_P[exp(f)])`, attained at `f*(i) = log(Q_i / P_i)`. -/
theorem donsker_varadhan_variational_kl [Nonempty ι] {Q P : ι → ℝ} (hQ : IsStrictProbVec Q)
    (hP : IsStrictProbVec P) :
    (∀ f : ι → ℝ, expectedVal Q f - Real.log (tiltedPartition P 1 f) ≤ klDiv Q P) ∧
      ∃ f : ι → ℝ, expectedVal Q f - Real.log (tiltedPartition P 1 f) = klDiv Q P := by
  refine ⟨fun f => by linarith [(donsker_varadhan_inequality hQ.toProbVec hP.1 f).1],
    ⟨fun i => Real.log (Q i / P i), ?_⟩⟩
  have hZ : tiltedPartition P 1 (fun i => Real.log (Q i / P i)) = 1 := by
    unfold tiltedPartition
    have hterm : ∀ i : ι, P i * Real.exp (1 * Real.log (Q i / P i)) = Q i := fun i => by
      rw [one_mul, Real.exp_log (div_pos (hQ.1 i) (hP.1 i))]; field_simp [(hP.1 i).ne']
    rw [Finset.sum_congr rfl fun i _ => hterm i, hQ.2]
  rw [hZ, Real.log_one, sub_zero]; rfl

end DonskerVaradhan

section CatoniMcAllester

variable {ι : Type*} [Fintype ι]

/-- **General Temperature-Parameterized Catoni PAC-Bayes Bound (`Catoni 2007`).** -/
theorem pac_bayes_catoni_general [Nonempty ι] {Q P : ι → ℝ} (hQ : IsProbVec Q)
    (hP : ∀ i, 0 < P i) (Δ : ι → ℝ) {c s lam : ℝ} (hlam : 0 < lam)
    (hmgf : Real.log (tiltedPartition P lam Δ) ≤ c * lam ^ 2 + s) :
    expectedVal Q Δ ≤ (klDiv Q P + s) / lam + c * lam := by
  have hdv := (donsker_varadhan_scaled hQ hP Δ hlam).2.1
  have hstep := div_le_div_of_nonneg_right (show klDiv Q P + Real.log (tiltedPartition P lam Δ) ≤
    klDiv Q P + (c * lam ^ 2 + s) by linarith) hlam.le
  have hrew : (klDiv Q P + (c * lam ^ 2 + s)) / lam = (klDiv Q P + s) / lam + c * lam := by
    field_simp [hlam.ne']; ring
  linarith

/-- **Hoeffding-Sub-Gaussian Catoni PAC-Bayes Bound (`v = 1 / (4 n)`).** -/
theorem pac_bayes_catoni_hoeffding [Nonempty ι] {Q P : ι → ℝ} (hQ : IsProbVec Q)
    (hP : ∀ i, 0 < P i) (Δ : ι → ℝ) {n δ lam : ℝ} (hlam : 0 < lam)
    (hmgf : Real.log (tiltedPartition P lam Δ) ≤ lam ^ 2 / (8 * n) + Real.log (1 / δ)) :
    expectedVal Q Δ ≤ (klDiv Q P + Real.log (1 / δ)) / lam + lam / (8 * n) := by
  have h := pac_bayes_catoni_general hQ hP Δ (c := 1 / (8 * n)) (s := Real.log (1 / δ)) hlam
    (by linarith [show (1 / (8 * n)) * lam ^ 2 = lam ^ 2 / (8 * n) by ring])
  linarith [show (1 / (8 * n)) * lam = lam / (8 * n) by ring]

/-- **Markov High-Probability Event Form of Catoni's PAC-Bayes Bound.** -/
theorem pac_bayes_catoni_markov_form [Nonempty ι] {Q P : ι → ℝ} (hQ : IsProbVec Q)
    (hP : ∀ i, 0 < P i) (Δ : ι → ℝ) {n δ lam : ℝ} (hδ : 0 < δ) (hlam : 0 < lam)
    (hmarkov : tiltedPartition P lam Δ ≤ Real.exp (lam ^ 2 / (8 * n)) / δ) :
    expectedVal Q Δ ≤ (klDiv Q P + Real.log (1 / δ)) / lam + lam / (8 * n) := by
  have hlog := Real.log_le_log (tiltedPartition_pos hP lam Δ) hmarkov
  rw [Real.log_div (Real.exp_pos _).ne' hδ.ne', Real.log_exp] at hlog
  have hlogδ : Real.log (1 / δ) = -Real.log δ := by
    rw [Real.log_div one_ne_zero hδ.ne', Real.log_one, zero_sub]
  exact pac_bayes_catoni_hoeffding hQ hP Δ hlam (by linarith)

/-- **Exact AM-GM Optimization Identity (`A / λ + B λ ≥ 2 √(A B)` with Exact `↔`).** -/
theorem am_gm_inv_linear_min {A B lam : ℝ} (hA : 0 ≤ A) (hB : 0 < B) (hlam : 0 < lam) :
    (A / lam + B * lam - 2 * Real.sqrt (A * B) =
        (Real.sqrt A / Real.sqrt lam - Real.sqrt B * Real.sqrt lam) ^ 2) ∧
      (2 * Real.sqrt (A * B) ≤ A / lam + B * lam) ∧
      (A / lam + B * lam = 2 * Real.sqrt (A * B) ↔ lam = Real.sqrt (A / B)) := by
  have hsqrt_lam_pos : 0 < Real.sqrt lam := Real.sqrt_pos.mpr hlam
  have hsqrt_B_pos : 0 < Real.sqrt B := Real.sqrt_pos.mpr hB
  have hsq_id : A / lam + B * lam - 2 * Real.sqrt (A * B) =
      (Real.sqrt A / Real.sqrt lam - Real.sqrt B * Real.sqrt lam) ^ 2 := by
    rw [Real.sqrt_mul hA B, sub_sq, div_pow, mul_pow, Real.sq_sqrt hA, Real.sq_sqrt hB.le,
      Real.sq_sqrt hlam.le]; field_simp [hsqrt_lam_pos.ne']; ring
  refine ⟨hsq_id, by linarith [sq_nonneg (Real.sqrt A / Real.sqrt lam - Real.sqrt B * Real.sqrt lam)], ?_⟩
  refine ⟨fun heq => ?_, fun hlam_eq => ?_⟩
  · have h1 : Real.sqrt A / Real.sqrt lam = Real.sqrt B * Real.sqrt lam :=
      sub_eq_zero.mp (sq_eq_zero_iff.mp (by linarith))
    have h2 := congrArg (· * Real.sqrt lam) h1
    rw [div_mul_cancel₀ _ hsqrt_lam_pos.ne', mul_assoc, Real.mul_self_sqrt hlam.le] at h2
    rw [Real.sqrt_div hA B]; exact (eq_div_iff hsqrt_B_pos.ne').mpr (by linarith)
  · rw [Real.sqrt_div hA B] at hlam_eq
    have h1 : Real.sqrt B * (Real.sqrt lam * Real.sqrt lam) = Real.sqrt A := by
      rw [Real.mul_self_sqrt hlam.le, hlam_eq]; field_simp [hsqrt_B_pos.ne']
    have hdiff0 : Real.sqrt A / Real.sqrt lam - Real.sqrt B * Real.sqrt lam = 0 := by
      rw [sub_eq_zero, div_eq_iff hsqrt_lam_pos.ne']; linarith
    rw [hdiff0, zero_pow two_ne_zero] at hsq_id; linarith

/-- **Exact Attainment of McAllester's Ceiling as the Unique Optimal Catoni Temperature `λ*`.** -/
theorem pac_bayes_catoni_optimal_lambda_attained {A n lam : ℝ} (hA : 0 ≤ A) (hn : 0 < n)
    (hlam : 0 < lam) :
    Real.sqrt (A / (2 * n)) ≤ A / lam + lam / (8 * n) ∧
      (A / lam + lam / (8 * n) = Real.sqrt (A / (2 * n)) ↔
        lam = Real.sqrt (8 * n * A)) := by
  have h := am_gm_inv_linear_min hA (by positivity : (0 : ℝ) < 1 / (8 * n)) hlam
  have hval : 2 * Real.sqrt (A * (1 / (8 * n))) = Real.sqrt (A / (2 * n)) := by
    rw [show (2 : ℝ) = Real.sqrt 4 by norm_num, ← Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 4)]
    congr 1; field_simp [hn.ne']; ring
  rw [hval, show A / (1 / (8 * n)) = 8 * n * A by field_simp [hn.ne'],
    show (1 / (8 * n)) * lam = lam / (8 * n) by ring] at h
  exact ⟨h.2.1, h.2.2⟩

/-- **General Optimal-`λ*` McAllester PAC-Bayes Ceiling (`c > 0`, `s ≥ 0`).** -/
theorem pac_bayes_mcallester_general [Nonempty ι] {Q P : ι → ℝ} (hQ : IsProbVec Q)
    (hP : IsStrictProbVec P) (Δ : ι → ℝ) {c s : ℝ} (hc : 0 < c) (hs : 0 ≤ s)
    (hmgf : ∀ lam : ℝ, 0 < lam → Real.log (tiltedPartition P lam Δ) ≤ c * lam ^ 2 + s) :
    expectedVal Q Δ ≤ 2 * Real.sqrt (c * (klDiv Q P + s)) := by
  set A : ℝ := klDiv Q P + s
  have hA_nn : 0 ≤ A := add_nonneg (klDiv_nonneg hQ hP) hs
  rcases eq_or_lt_of_le hA_nn with hA0 | hA_pos
  · have hA_eq : A = 0 := hA0.symm
    rw [hA_eq, mul_zero, Real.sqrt_zero, mul_zero]
    by_contra hgt; push Not at hgt
    have hlam : 0 < expectedVal Q Δ / (2 * c) := div_pos hgt (by linarith)
    have hcat := pac_bayes_catoni_general hQ hP.1 Δ hlam (hmgf _ hlam)
    rw [show klDiv Q P + s = 0 from hA_eq, zero_div, zero_add,
      show c * (expectedVal Q Δ / (2 * c)) = expectedVal Q Δ / 2 by field_simp [hc.ne']] at hcat
    linarith
  · set lamStar : ℝ := Real.sqrt (A / c)
    have hlam_pos : 0 < lamStar := Real.sqrt_pos.mpr (div_pos hA_pos hc)
    have hcat : expectedVal Q Δ ≤ A / lamStar + c * lamStar :=
      pac_bayes_catoni_general hQ hP.1 Δ hlam_pos (hmgf lamStar hlam_pos)
    have hopt := (am_gm_inv_linear_min hA_nn hc hlam_pos).2.2.mpr rfl
    rw [mul_comm A c] at hopt; linarith

/-- **McAllester's Optimal-`λ*` Square-Root PAC-Bayes Ceiling (`McAllester 1999`).** -/
theorem pac_bayes_mcallester_optimal_lambda [Nonempty ι] {Q P : ι → ℝ} (hQ : IsProbVec Q)
    (hP : IsStrictProbVec P) (Δ : ι → ℝ) {n δ : ℝ} (hn : 0 < n) (hδ0 : 0 < δ) (hδ1 : δ ≤ 1)
    (hmgf : ∀ lam : ℝ, 0 < lam →
      Real.log (tiltedPartition P lam Δ) ≤ lam ^ 2 / (8 * n) + Real.log (1 / δ)) :
    expectedVal Q Δ ≤ Real.sqrt ((klDiv Q P + Real.log (1 / δ)) / (2 * n)) := by
  have hgen := pac_bayes_mcallester_general hQ hP Δ (by positivity : (0 : ℝ) < 1 / (8 * n))
    (Real.log_nonneg ((one_le_div hδ0).mpr hδ1)) fun lam hlam => by
      linarith [hmgf lam hlam, show (1 / (8 * n)) * lam ^ 2 = lam ^ 2 / (8 * n) by ring]
  have hrew : 2 * Real.sqrt ((1 / (8 * n)) * (klDiv Q P + Real.log (1 / δ))) =
      Real.sqrt ((klDiv Q P + Real.log (1 / δ)) / (2 * n)) := by
    rw [show (2 : ℝ) = Real.sqrt 4 by norm_num, ← Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 4)]
    congr 1; field_simp [hn.ne']; ring
  linarith

/-- **Monotonicity of McAllester's PAC-Bayes Ceiling.** -/
theorem pac_bayes_mcallester_monotone {K₁ K₂ n₁ n₂ δ₁ δ₂ : ℝ}
    (hK : K₁ ≤ K₂) (hK1 : 0 ≤ K₁) (hn2 : 0 < n₂) (hn : n₂ ≤ n₁)
    (hδ2 : 0 < δ₂) (hδ : δ₂ ≤ δ₁) (hδ1 : δ₁ ≤ 1) :
    Real.sqrt ((K₁ + Real.log (1 / δ₁)) / (2 * n₁)) ≤
      Real.sqrt ((K₂ + Real.log (1 / δ₂)) / (2 * n₂)) := by
  have hδ1_pos := lt_of_lt_of_le hδ2 hδ
  have hlog_le := Real.log_le_log (one_div_pos.mpr hδ1_pos) (one_div_le_one_div_of_le hδ2 hδ)
  have hnum_nn := add_nonneg hK1 (Real.log_nonneg ((one_le_div hδ1_pos).mpr hδ1))
  exact Real.sqrt_le_sqrt (le_trans (div_le_div_of_nonneg_left hnum_nn (by linarith) (by linarith))
    (div_le_div_of_nonneg_right (by linarith) (by linarith)))

end CatoniMcAllester

/-! ## Section 3: `b`-Bit Quantized Hypothesis Ceilings & Uniform Lattice Tradeoff -/

section QuantizedPACBayes

/-- Dot product restricted to finite support `s : Finset α`. -/
def dotOn {α : Type*} (s : Finset α) (w x : α → ℝ) : ℝ :=
  ∑ i ∈ s, w i * x i

/-- `ℓ₁` norm restricted to finite support `s : Finset α`. -/
def l1Norm {α : Type*} (s : Finset α) (w : α → ℝ) : ℝ :=
  ∑ i ∈ s, |w i|

/-- Uniform coordinatewise quantization error bound: `|qx i - x i| ≤ Δ / 2` on `s`. -/
def UniformQuantError {α : Type*} (s : Finset α) (Δ : ℝ) (x qx : α → ℝ) : Prop :=
  ∀ i ∈ s, |qx i - x i| ≤ Δ / 2

/-- Exact `ℓ₁`/`ℓ∞` Hölder quantization error bound:
`UniformQuantError s Δ x qx → |⟨w, qx⟩ - ⟨w, x⟩| ≤ (Δ / 2) * ‖w‖₁`. -/
theorem quant_dot_error_bound {α : Type*} (s : Finset α) (w x qx : α → ℝ) (Δ : ℝ)
    (herr : UniformQuantError s Δ x qx) :
    |dotOn s w qx - dotOn s w x| ≤ (Δ / 2) * l1Norm s w := by
  have hdiff : dotOn s w qx - dotOn s w x = ∑ i ∈ s, w i * (qx i - x i) := by
    unfold dotOn
    rw [← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  rw [hdiff]
  calc
    |∑ i ∈ s, w i * (qx i - x i)|
      ≤ ∑ i ∈ s, |w i * (qx i - x i)| := Finset.abs_sum_le_sum_abs _ _
    _ = ∑ i ∈ s, |w i| * |qx i - x i| := Finset.sum_congr rfl fun i _ => abs_mul _ _
    _ ≤ ∑ i ∈ s, |w i| * (Δ / 2) :=
        Finset.sum_le_sum fun i hi => mul_le_mul_of_nonneg_left (herr i hi) (abs_nonneg _)
    _ = (Δ / 2) * l1Norm s w := by
        unfold l1Norm
        rw [← Finset.sum_mul, mul_comm]

/-- Cube-to-sphere embedding (`ℓ∞ → ℓ₂`):
if every coordinate of `qx - x` in `EuclideanSpace ℝ (Fin d)` lies within `Δ / 2` (`Δ ≥ 0`),
then `‖qx - x‖ ≤ Δ * √d / 2`. -/
theorem euclidean_norm_le_sqrt_dim_mul_half_step {d : ℕ}
    (x qx : EuclideanSpace ℝ (Fin d)) {Δ : ℝ} (hΔ : 0 ≤ Δ)
    (herr : ∀ j : Fin d, |qx j - x j| ≤ Δ / 2) :
    ‖qx - x‖ ≤ Δ * Real.sqrt (d : ℝ) / 2 := by
  have hsq : ‖qx - x‖ ^ 2 ≤ (Δ * Real.sqrt (d : ℝ) / 2) ^ 2 := by
    rw [EuclideanSpace.norm_sq_eq]
    calc
      ∑ j : Fin d, ‖(qx - x) j‖ ^ 2
        ≤ ∑ _j : Fin d, (Δ / 2) ^ 2 := by
          refine Finset.sum_le_sum fun j _ => ?_
          have hcoord : ‖(qx - x) j‖ = |qx j - x j| := by simp [Real.norm_eq_abs]
          rw [hcoord]
          exact pow_le_pow_left₀ (abs_nonneg _) (herr j) 2
      _ = (d : ℝ) * (Δ / 2) ^ 2 := by simp
      _ = (Δ * Real.sqrt (d : ℝ) / 2) ^ 2 := by
          rw [div_pow, div_pow, mul_pow, Real.sq_sqrt (Nat.cast_nonneg d)]
          ring
  have hrhs_nn : 0 ≤ Δ * Real.sqrt (d : ℝ) / 2 := by positivity
  nlinarith [norm_nonneg (qx - x), sq_nonneg (Δ * Real.sqrt (d : ℝ) / 2 - ‖qx - x‖)]

variable {ι : Type*} [Fintype ι]

/-- Uniform prior `P(h) = 1 / |ι|` over a finite hypothesis space `ι`. -/
def uniformPrior (ι : Type*) [Fintype ι] : ι → ℝ :=
  fun _ => ((Fintype.card ι : ℝ))⁻¹

theorem uniformPrior_isStrictProbVec [Nonempty ι] : IsStrictProbVec (uniformPrior ι) := by
  have hN_pos : (0 : ℝ) < (Fintype.card ι : ℝ) := Nat.cast_pos.mpr Fintype.card_pos
  exact ⟨fun _ => inv_pos.mpr hN_pos, by simp [uniformPrior, hN_pos.ne']⟩

/-- **Exact Uniform-Prior KL–Entropy Identity:**
`D_KL(Q ‖ uniformPrior ι) = log |ι| - H(Q)`. -/
theorem klDiv_uniformPrior_eq_log_card_sub_entropy [Nonempty ι] {Q : ι → ℝ} (hQ : IsProbVec Q) :
    klDiv Q (uniformPrior ι) = Real.log (Fintype.card ι : ℝ) - shannonEntropy Q := by
  have hN_pos : (0 : ℝ) < (Fintype.card ι : ℝ) := Nat.cast_pos.mpr Fintype.card_pos
  unfold klDiv shannonEntropy uniformPrior
  have hterm : ∀ i : ι, Q i * Real.log (Q i / ((Fintype.card ι : ℝ))⁻¹) =
      Q i * Real.log (Q i) + Q i * Real.log (Fintype.card ι : ℝ) := fun i => by
    rcases eq_or_lt_of_le (hQ.1 i) with h0 | hpos
    · rw [← h0]; simp
    · rw [div_inv_eq_mul, Real.log_mul hpos.ne' hN_pos.ne']; ring
  rw [Finset.sum_congr rfl fun i _ => hterm i, Finset.sum_add_distrib, ← Finset.sum_mul, hQ.2, one_mul]; ring

/-- **`b`-Bit Hypothesis KL Budget Cap (`D_KL(Q ‖ P_unif) ≤ b log 2`).** -/
theorem klDiv_le_bit_budget [Nonempty ι] {b : ℕ} (hcard : Fintype.card ι ≤ 2 ^ b)
    {Q : ι → ℝ} (hQ : IsProbVec Q) :
    klDiv Q (uniformPrior ι) ≤ (b : ℝ) * Real.log 2 := by
  have hN_pos : (0 : ℝ) < (Fintype.card ι : ℝ) := Nat.cast_pos.mpr Fintype.card_pos
  have hlog : Real.log (Fintype.card ι : ℝ) ≤ (b : ℝ) * Real.log 2 :=
    (Real.log_le_log hN_pos (by exact_mod_cast hcard)).trans_eq (Real.log_pow 2 b)
  rw [klDiv_uniformPrior_eq_log_card_sub_entropy hQ]; linarith [shannonEntropy_nonneg hQ]

/-- **Sharpness of the `b log 2` KL Cap at a Single Deterministic Hypothesis.** -/
theorem klDiv_pointMass_uniformPrior_sharp [Nonempty ι] [DecidableEq ι] (h₀ : ι) :
    let Q : ι → ℝ := fun i => if i = h₀ then 1 else 0
    IsProbVec Q ∧ klDiv Q (uniformPrior ι) = Real.log (Fintype.card ι : ℝ) := by
  intro Q
  have hQ : IsProbVec Q := ⟨fun i => by dsimp only [Q]; split_ifs <;> norm_num, by simp [Q]⟩
  have hH0 : shannonEntropy Q = 0 := by
    unfold shannonEntropy
    have hsum : ∑ i : ι, Q i * Real.log (Q i) = 0 :=
      Finset.sum_eq_zero fun i _ => by dsimp only [Q]; split_ifs <;> simp
    linarith
  exact ⟨hQ, by rw [klDiv_uniformPrior_eq_log_card_sub_entropy hQ, hH0, sub_zero]⟩

/-- **Catoni `b`-Bit Quantized PAC-Bayes Ceiling (`Lotfi et al. ICML 2024`).** -/
theorem pac_bayes_bit_budget_catoni [Nonempty ι] {b : ℕ} (hcard : Fintype.card ι ≤ 2 ^ b)
    {Q : ι → ℝ} (hQ : IsProbVec Q) (Δ : ι → ℝ) {n δ lam : ℝ} (hlam : 0 < lam)
    (hmgf : Real.log (tiltedPartition (uniformPrior ι) lam Δ) ≤
      lam ^ 2 / (8 * n) + Real.log (1 / δ)) :
    expectedVal Q Δ ≤ ((b : ℝ) * Real.log 2 + Real.log (1 / δ)) / lam + lam / (8 * n) := by
  have hcat := pac_bayes_catoni_hoeffding hQ (uniformPrior_isStrictProbVec (ι := ι)).1 Δ hlam hmgf
  have hdiv := div_le_div_of_nonneg_right (show klDiv Q (uniformPrior ι) + Real.log (1 / δ) ≤
    (b : ℝ) * Real.log 2 + Real.log (1 / δ) by linarith [klDiv_le_bit_budget hcard hQ]) hlam.le
  linarith

/-- **McAllester `b`-Bit Quantized PAC-Bayes Generalization Ceiling (`Lotfi et al. ICML 2024`).** -/
theorem pac_bayes_bit_budget_mcallester [Nonempty ι] {b : ℕ} (hcard : Fintype.card ι ≤ 2 ^ b)
    {Q : ι → ℝ} (hQ : IsProbVec Q) (Δ : ι → ℝ) {n δ : ℝ} (hn : 0 < n) (hδ0 : 0 < δ)
    (hδ1 : δ ≤ 1)
    (hmgf : ∀ lam : ℝ, 0 < lam →
      Real.log (tiltedPartition (uniformPrior ι) lam Δ) ≤
        lam ^ 2 / (8 * n) + Real.log (1 / δ)) :
    expectedVal Q Δ ≤ Real.sqrt (((b : ℝ) * Real.log 2 + Real.log (1 / δ)) / (2 * n)) :=
  (pac_bayes_mcallester_optimal_lambda hQ (uniformPrior_isStrictProbVec (ι := ι)) Δ hn hδ0 hδ1 hmgf).trans
    (Real.sqrt_le_sqrt (div_le_div_of_nonneg_right (by linarith [klDiv_le_bit_budget hcard hQ]) (by linarith)))

/-- **Deterministic Single Quantized Hypothesis Corollary.** -/
theorem pac_bayes_bit_budget_single_hypothesis [Nonempty ι] [DecidableEq ι] {b : ℕ}
    (hcard : Fintype.card ι ≤ 2 ^ b) (h₀ : ι) (Δ : ι → ℝ) {n δ : ℝ} (hn : 0 < n) (hδ0 : 0 < δ)
    (hδ1 : δ ≤ 1)
    (hmgf : ∀ lam : ℝ, 0 < lam →
      Real.log (tiltedPartition (uniformPrior ι) lam Δ) ≤
        lam ^ 2 / (8 * n) + Real.log (1 / δ)) :
    Δ h₀ ≤ Real.sqrt (((b : ℝ) * Real.log 2 + Real.log (1 / δ)) / (2 * n)) := by
  let Q : ι → ℝ := fun i => if i = h₀ then 1 else 0
  have hbound := pac_bayes_bit_budget_mcallester hcard (klDiv_pointMass_uniformPrior_sharp h₀).1 Δ hn hδ0 hδ1 hmgf
  rwa [show expectedVal Q Δ = Δ h₀ by unfold expectedVal; simp [Q]] at hbound

/-- **Per-Parameter `b_coord`-Bit Uniform Grid Encoding Cardinality:**
A `d`-parameter model quantized to `2^{b_coord}` uniform levels per coordinate has cardinality
`2^{d * b_coord}`. -/
theorem uniform_grid_bit_budget_card (d b_coord : ℕ) :
    Fintype.card (Fin d → Fin (2 ^ b_coord)) = 2 ^ (d * b_coord) := by
  simp [← pow_mul, mul_comm]

/-- **Joint Approximation-vs-Generalization Tradeoff for `b_coord`-Bit Uniform Lattice Quantization.** -/
theorem quantized_lattice_pac_bayes_tradeoff {d b_coord : ℕ} {R : ℝ} (hR : 0 ≤ R)
    (w qw : EuclideanSpace ℝ (Fin d)) (x : Fin d → ℝ)
    (hquant : UniformQuantError Finset.univ (2 * R / (2 : ℝ) ^ b_coord)
      (fun j => w j) (fun j => qw j))
    {Q : (Fin d → Fin (2 ^ b_coord)) → ℝ} (hQ : IsProbVec Q)
    (Δ_loss : (Fin d → Fin (2 ^ b_coord)) → ℝ) {n δ : ℝ} (hn : 0 < n) (hδ0 : 0 < δ)
    (hδ1 : δ ≤ 1)
    (hmgf : ∀ lam : ℝ, 0 < lam →
      Real.log (tiltedPartition (uniformPrior (Fin d → Fin (2 ^ b_coord))) lam Δ_loss) ≤
        lam ^ 2 / (8 * n) + Real.log (1 / δ)) :
    (|dotOn Finset.univ x (fun j => qw j) - dotOn Finset.univ x (fun j => w j)| ≤
        (R / (2 : ℝ) ^ b_coord) * l1Norm Finset.univ x) ∧
      (‖qw - w‖ ≤ R * Real.sqrt (d : ℝ) / (2 : ℝ) ^ b_coord) ∧
      (expectedVal Q Δ_loss ≤
        Real.sqrt ((((d * b_coord : ℕ) : ℝ) * Real.log 2 + Real.log (1 / δ)) / (2 * n))) := by
  have h2b_pos : (0 : ℝ) < (2 : ℝ) ^ b_coord := by positivity
  have hdot := quant_dot_error_bound Finset.univ x (fun j => w j) (fun j => qw j)
    (2 * R / (2 : ℝ) ^ b_coord) hquant
  rw [show (2 * R / (2 : ℝ) ^ b_coord) / 2 = R / (2 : ℝ) ^ b_coord by field_simp [h2b_pos.ne']] at hdot
  have hnorm := euclidean_norm_le_sqrt_dim_mul_half_step w qw (by positivity : 0 ≤ 2 * R / (2 : ℝ) ^ b_coord)
    (fun j => hquant j (mem_univ j))
  rw [show (2 * R / (2 : ℝ) ^ b_coord) * Real.sqrt (d : ℝ) / 2 = R * Real.sqrt (d : ℝ) / (2 : ℝ) ^ b_coord by
    field_simp [h2b_pos.ne']] at hnorm
  haveI : Nonempty (Fin d → Fin (2 ^ b_coord)) := ⟨fun _ => ⟨0, by positivity⟩⟩
  exact ⟨hdot, hnorm, pac_bayes_bit_budget_mcallester (ι := Fin d → Fin (2 ^ b_coord))
    (uniform_grid_bit_budget_card d b_coord).le hQ Δ_loss hn hδ0 hδ1 hmgf⟩

end QuantizedPACBayes

/-! ## Section 4: Frobenius Geometry, Balanced-Gram LoRA Optimality & Nuclear-Norm Floor -/

section LoRAGaugePrimitives

/-- Squared Frobenius norm of a real finite matrix: `‖M‖_F² = ∑ i, ∑ j, (M i j)²`. -/
def frobSq {p q : ℕ} (M : Matrix (Fin p) (Fin q) ℝ) : ℝ :=
  ∑ i : Fin p, ∑ j : Fin q, (M i j) ^ 2

/-- Combined LoRA Frobenius factor penalty `‖B‖_F² + ‖A‖_F²`. -/
def loraCost {m r n : ℕ} (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) : ℝ :=
  frobSq B + frobSq A

theorem frobSq_nonneg {p q : ℕ} (M : Matrix (Fin p) (Fin q) ℝ) : 0 ≤ frobSq M :=
  Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => sq_nonneg _

theorem frobSq_eq_zero_iff {p q : ℕ} (M : Matrix (Fin p) (Fin q) ℝ) :
    frobSq M = 0 ↔ M = 0 := by
  unfold frobSq
  constructor
  · intro hz
    have h1 := (Finset.sum_eq_zero_iff_of_nonneg fun i _ =>
      Finset.sum_nonneg fun j _ => sq_nonneg (M i j)).mp hz
    ext i j
    exact sq_eq_zero_iff.mp <| (Finset.sum_eq_zero_iff_of_nonneg fun k _ =>
      sq_nonneg (M i k)).mp (h1 i (Finset.mem_univ i)) j (Finset.mem_univ j)
  · rintro rfl; simp

theorem frobSq_transpose {p q : ℕ} (M : Matrix (Fin p) (Fin q) ℝ) :
    frobSq M.transpose = frobSq M := by
  unfold frobSq; rw [Finset.sum_comm]; rfl

theorem frobSq_eq_trace_mul_transpose {p q : ℕ} (M : Matrix (Fin p) (Fin q) ℝ) :
    frobSq M = (M * M.transpose).trace := by
  unfold frobSq
  simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, Matrix.transpose_apply]
  exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring

theorem frobSq_eq_trace_transpose_mul {p q : ℕ} (M : Matrix (Fin p) (Fin q) ℝ) :
    frobSq M = (M.transpose * M).trace := by
  rw [frobSq_eq_trace_mul_transpose, Matrix.trace_mul_comm]

/-- `GL(r)` LoRA gauge invariance: `(B * G) * (G⁻¹ * A) = B * A`. -/
theorem lora_gl_gauge_invariant {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (G : (Matrix (Fin r) (Fin r) ℝ)ˣ) :
    (B * G.val) * (G.inv * A) = B * A := by
  calc (B * G.val) * (G.inv * A) = B * ((G.val * G.inv) * A) := by simp only [Matrix.mul_assoc]
    _ = B * A := by rw [G.val_inv, Matrix.one_mul]

private theorem frobSq_mul_right_trace {m r : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (M : Matrix (Fin r) (Fin r) ℝ) :
    frobSq (B * M) = ((B.transpose * B) * (M * M.transpose)).trace := by
  rw [frobSq_eq_trace_transpose_mul, Matrix.transpose_mul, Matrix.mul_assoc,
    Matrix.trace_mul_comm M.transpose]
  simp only [Matrix.mul_assoc]

/-- Exact balanced-Gram quadratic surplus identity:
when `Bᵀ * B = A * Aᵀ`, `loraCost (B * G) (G⁻¹ * A) = loraCost B A + frobSq (B * (G - (G⁻¹)ᵀ))`. -/
theorem balanced_gram_surplus_identity {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (hbal : B.transpose * B = A * A.transpose)
    (G : (Matrix (Fin r) (Fin r) ℝ)ˣ) :
    loraCost (B * G.val) (G.inv * A) =
      loraCost B A + frobSq (B * (G.val - G.inv.transpose)) := by
  have h1 := frobSq_mul_right_trace B G.val
  have h3 := frobSq_mul_right_trace B (G.val - G.inv.transpose)
  have h2 : frobSq (G.inv * A) = ((B.transpose * B) * (G.inv.transpose * G.inv)).trace := by
    rw [← frobSq_transpose (G.inv * A), Matrix.transpose_mul, frobSq_mul_right_trace,
      Matrix.transpose_transpose, Matrix.transpose_transpose, ← hbal]
  have hfac : (G.val - G.inv.transpose) * (G.val - G.inv.transpose).transpose =
      G.val * G.val.transpose + G.inv.transpose * G.inv - (1 + 1) := by
    have hgt : G.inv.transpose * G.val.transpose = 1 := by
      rw [← Matrix.transpose_mul, G.val_inv, Matrix.transpose_one]
    rw [Matrix.transpose_sub, Matrix.transpose_transpose, Matrix.sub_mul, Matrix.mul_sub,
      Matrix.mul_sub, G.val_inv, hgt]
    abel
  have htr : ((B.transpose * B) * (G.val * G.val.transpose + G.inv.transpose * G.inv - (1 + 1))).trace =
      ((B.transpose * B) * (G.val * G.val.transpose)).trace +
      ((B.transpose * B) * (G.inv.transpose * G.inv)).trace -
      ((B.transpose * B).trace + (B.transpose * B).trace) := by
    rw [Matrix.mul_sub, Matrix.mul_add, Matrix.mul_add, Matrix.mul_one,
      Matrix.trace_sub, Matrix.trace_add, Matrix.trace_add]
  have hcost : loraCost B A = (B.transpose * B).trace + (B.transpose * B).trace := by
    unfold loraCost; rw [frobSq_eq_trace_transpose_mul B, frobSq_eq_trace_mul_transpose A, ← hbal]
  unfold loraCost at hcost ⊢; rw [h1, h2, h3, hfac, htr]; linarith

theorem balanced_gram_global_min {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (hbal : B.transpose * B = A * A.transpose)
    (G : (Matrix (Fin r) (Fin r) ℝ)ˣ) :
    loraCost B A ≤ loraCost (B * G.val) (G.inv * A) := by
  rw [balanced_gram_surplus_identity B A hbal G]
  linarith [frobSq_nonneg (B * (G.val - G.inv.transpose))]

theorem balanced_gram_eq_iff {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (hbal : B.transpose * B = A * A.transpose)
    (G : (Matrix (Fin r) (Fin r) ℝ)ˣ) :
    loraCost (B * G.val) (G.inv * A) = loraCost B A ↔ B * (G.val - G.inv.transpose) = 0 := by
  rw [balanced_gram_surplus_identity B A hbal G, add_eq_left, frobSq_eq_zero_iff]

theorem balanced_gram_unique_orthogonal_of_fullColRank {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (hbal : B.transpose * B = A * A.transpose)
    (hinj : ∀ v : Fin r → ℝ, B.mulVec v = 0 → v = 0)
    (G : (Matrix (Fin r) (Fin r) ℝ)ˣ) :
    loraCost (B * G.val) (G.inv * A) = loraCost B A ↔ G.val * G.val.transpose = 1 := by
  rw [balanced_gram_eq_iff B A hbal G]
  constructor
  · intro hzero
    have hdiff : G.val - G.inv.transpose = 0 := by
      ext i j
      have hcol : B.mulVec (fun k => (G.val - G.inv.transpose) k j) = 0 := by
        ext l; simpa [Matrix.mulVec, dotProduct, Matrix.mul_apply] using congrFun (congrFun hzero l) j
      exact congrFun (hinj _ hcol) i
    have hgeq : G.val = G.inv.transpose := sub_eq_zero.mp hdiff
    calc G.val * G.val.transpose = G.val * G.inv.transpose.transpose := by rw [← hgeq]
      _ = G.val * G.inv := by rw [Matrix.transpose_transpose]
      _ = 1 := G.val_inv
  · intro horth
    have h1 : G.val.transpose = G.inv := by
      calc G.val.transpose = (G.inv * G.val) * G.val.transpose := by rw [G.inv_val, Matrix.one_mul]
        _ = G.inv * (G.val * G.val.transpose) := by rw [Matrix.mul_assoc]
        _ = G.inv := by rw [horth, Matrix.mul_one]
    rw [show G.val = G.inv.transpose by rw [← h1, Matrix.transpose_transpose], sub_self, Matrix.mul_zero]

private theorem single_mul_single_eq_zero {r : ℕ} {i j : Fin r} (hij : i ≠ j) :
    Matrix.single i j (1 : ℝ) * Matrix.single i j (1 : ℝ) = 0 := by
  ext a b
  simp only [Matrix.mul_apply, Matrix.single, Matrix.of_apply, Matrix.zero_apply]
  refine Finset.sum_eq_zero fun k _ => ?_
  by_cases h1 : i = a ∧ j = k
  · have hk : i ≠ k := h1.2 ▸ hij
    simp [hk]
  · simp [h1]

private def shearUnit {r : ℕ} {i j : Fin r} (hij : i ≠ j) (t : ℝ) :
    (Matrix (Fin r) (Fin r) ℝ)ˣ where
  val := 1 + t • Matrix.single i j (1 : ℝ)
  inv := 1 - t • Matrix.single i j (1 : ℝ)
  val_inv := by
    let E : Matrix (Fin r) (Fin r) ℝ := Matrix.single i j (1 : ℝ)
    have hsq : E * E = 0 := single_mul_single_eq_zero hij
    change (1 + t • E) * (1 - t • E) = 1
    simp only [Matrix.mul_sub, Matrix.add_mul, Matrix.one_mul, Matrix.mul_one,
      Matrix.smul_mul, Matrix.mul_smul, hsq, smul_zero, add_zero, add_sub_cancel_right]
  inv_val := by
    let E : Matrix (Fin r) (Fin r) ℝ := Matrix.single i j (1 : ℝ)
    have hsq : E * E = 0 := single_mul_single_eq_zero hij
    change (1 - t • E) * (1 + t • E) = 1
    simp only [Matrix.mul_add, Matrix.sub_mul, Matrix.one_mul, Matrix.mul_one,
      Matrix.smul_mul, Matrix.mul_smul, hsq, smul_zero, sub_zero, sub_add_cancel]

private def diagScaleUnit {r : ℕ} (i : Fin r) (c : ℝ) (hc : c ≠ 0) :
    (Matrix (Fin r) (Fin r) ℝ)ˣ where
  val := Matrix.diagonal (fun k => if k = i then c else 1)
  inv := Matrix.diagonal (fun k => if k = i then c⁻¹ else 1)
  val_inv := by
    rw [Matrix.diagonal_mul_diagonal]
    have hfun : (fun k : Fin r => (if k = i then c else 1) * (if k = i then c⁻¹ else 1)) = fun _ => 1 :=
      funext fun k => by by_cases hk : k = i <;> simp [hk, mul_inv_cancel₀ hc]
    rw [hfun, Matrix.diagonal_one]
  inv_val := by
    rw [Matrix.diagonal_mul_diagonal]
    have hfun : (fun k : Fin r => (if k = i then c⁻¹ else 1) * (if k = i then c else 1)) = fun _ => 1 :=
      funext fun k => by by_cases hk : k = i <;> simp [hk, inv_mul_cancel₀ hc]
    rw [hfun, Matrix.diagonal_one]

private theorem linear_term_zero_of_quad_nonneg {α β : ℝ}
    (h : ∀ t : ℝ, 0 ≤ α * t ^ 2 + β * t) : β = 0 := by
  by_contra hne
  have hpos : 0 < |α| + 1 := by positivity
  have h1 := h (-(β / (2 * (|α| + 1))))
  have hbound : α * (-(β / (2 * (|α| + 1)))) ^ 2 ≤ (|α| + 1) * (β / (2 * (|α| + 1))) ^ 2 := by
    rw [show (-(β / (2 * (|α| + 1)))) ^ 2 = (β / (2 * (|α| + 1))) ^ 2 by ring]
    exact mul_le_mul_of_nonneg_right (by linarith [le_abs_self α]) (sq_nonneg _)
  have hcalc : (|α| + 1) * (β / (2 * (|α| + 1))) ^ 2 + β * -(β / (2 * (|α| + 1))) =
      -(β ^ 2) / (4 * (|α| + 1)) := by field_simp [hpos.ne']; ring
  have hlt : -(β ^ 2) / (4 * (|α| + 1)) < 0 :=
    div_neg_of_neg_of_pos (neg_lt_zero.mpr (sq_pos_of_ne_zero hne)) (by positivity)
  exact lt_irrefl 0 (lt_of_le_of_lt h1 (lt_of_le_of_lt (add_le_add hbound le_rfl) (hcalc ▸ hlt)))

private theorem frobSq_mul_diagScale_sub {m r : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (i : Fin r) (c : ℝ) :
    frobSq (B * Matrix.diagonal (fun k => if k = i then c else 1)) - frobSq B =
      (c ^ 2 - 1) * (B.transpose * B) i i := by
  rw [frobSq_mul_right_trace, frobSq_eq_trace_transpose_mul, Matrix.diagonal_transpose,
    Matrix.diagonal_mul_diagonal, ← Matrix.trace_sub]
  have hsub : (B.transpose * B) * Matrix.diagonal (fun k => (if k = i then c else 1) * (if k = i then c else 1)) -
      B.transpose * B = (B.transpose * B) * Matrix.diagonal (fun k => if k = i then c ^ 2 - 1 else 0) := by
    rw [show (B.transpose * B) * Matrix.diagonal (fun k => (if k = i then c else 1) * (if k = i then c else 1)) -
        B.transpose * B = (B.transpose * B) * (Matrix.diagonal (fun k => (if k = i then c else 1) * (if k = i then c else 1)) - 1) by
      rw [Matrix.mul_sub, Matrix.mul_one]]
    congr 1; ext a b
    by_cases hab : a = b
    · subst hab; by_cases hi : a = i <;> simp [hi, sq]
    · simp [hab]
  rw [hsub]
  simp only [Matrix.trace, Matrix.diag]
  rw [Finset.sum_eq_single i]
  · simp [Matrix.mul_diagonal, mul_comm]
  · intro k _ hki; simp [Matrix.mul_diagonal, hki]
  · intro hi; exact absurd (Finset.mem_univ i) hi

private theorem le_of_diag_probe {a b : ℝ} (ha : 0 ≤ a)
    (h : ∀ c : ℝ, c ≠ 0 → 0 ≤ (c ^ 2 - 1) * b + ((c⁻¹) ^ 2 - 1) * a) : b ≤ a := by
  by_contra hlt
  push Not at hlt
  have hb_pos : 0 < b := lt_of_le_of_lt ha hlt
  set u : ℝ := (b + a) / (2 * b)
  have hu_pos : 0 < u := div_pos (by linarith) (by linarith)
  have hu_lt1 : u < 1 := (div_lt_one (by linarith)).mpr (by linarith)
  let c : ℝ := Real.sqrt u
  have hc_pos : 0 < c := Real.sqrt_pos.mpr hu_pos
  have hc_sq : c ^ 2 = u := Real.sq_sqrt hu_pos.le
  have hmul : 0 ≤ c ^ 2 * ((c ^ 2 - 1) * b + ((c⁻¹) ^ 2 - 1) * a) :=
    mul_nonneg (sq_nonneg c) (h c hc_pos.ne')
  have hrew : c ^ 2 * ((c ^ 2 - 1) * b + ((c⁻¹) ^ 2 - 1) * a) = (c ^ 2 - 1) * (c ^ 2 * b - a) := by
    have hcsq_ne : c ^ 2 ≠ 0 := (sq_pos_of_pos hc_pos).ne'
    rw [inv_pow]; field_simp [hcsq_ne]; ring
  have hpos : 0 < u * b - a := by
    rw [show u * b - a = (b - a) / 2 by dsimp only [u]; field_simp [hb_pos.ne']; ring]
    linarith
  rw [hrew, hc_sq] at hmul; nlinarith only [hmul, hu_lt1, hpos]

private theorem frobSq_mul_shear_sub {m r : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (i j : Fin r) (t : ℝ) :
    frobSq (B * (1 + t • Matrix.single i j (1 : ℝ))) - frobSq B =
      (B.transpose * B) i i * t ^ 2 + 2 * (B.transpose * B) i j * t := by
  let E : Matrix (Fin r) (Fin r) ℝ := Matrix.single i j (1 : ℝ)
  have hEEt : E * E.transpose = Matrix.single i i (1 : ℝ) := by
    ext a b
    simp only [E, Matrix.mul_apply, Matrix.transpose_apply, Matrix.single, Matrix.of_apply]
    rw [Finset.sum_eq_single j]
    · by_cases hia : i = a <;> by_cases hib : i = b <;> simp [hia, hib]
    · intro k _ hkj; simp [Ne.symm hkj]
    · intro hj; exact absurd (Finset.mem_univ j) hj
  have htr_single : ∀ (M : Matrix (Fin r) (Fin r) ℝ) (p q : Fin r),
      (M * Matrix.single p q (1 : ℝ)).trace = M q p := fun M p q => by
    simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, Matrix.single, Matrix.of_apply]
    rw [Finset.sum_eq_single q]
    · rw [Finset.sum_eq_single p]
      · simp
      · intro k _ hkp; simp [Ne.symm hkp]
      · intro hp; exact absurd (Finset.mem_univ p) hp
    · intro k _ hkq; exact Finset.sum_eq_zero fun _ _ => by simp [Ne.symm hkq]
    · intro hq; exact absurd (Finset.mem_univ q) hq
  have hsym : (B.transpose * B) j i = (B.transpose * B) i j := by
    simp only [Matrix.mul_apply, Matrix.transpose_apply]
    exact Finset.sum_congr rfl fun _ _ => mul_comm _ _
  have hEt : E.transpose = Matrix.single j i (1 : ℝ) := by
    ext a b; simp only [E, Matrix.transpose_apply, Matrix.single, Matrix.of_apply]
    by_cases h1 : i = b ∧ j = a <;> simp [h1, and_comm]
  rw [frobSq_mul_right_trace, frobSq_eq_trace_transpose_mul]
  have hexp : (1 + t • E) * (1 + t • E).transpose =
      1 + t • E + t • E.transpose + (t ^ 2) • (E * E.transpose) := by
    rw [Matrix.transpose_add, Matrix.transpose_one, Matrix.transpose_smul, Matrix.add_mul,
      Matrix.mul_add, Matrix.mul_add, Matrix.one_mul, Matrix.mul_one, Matrix.smul_mul,
      Matrix.mul_smul, Matrix.one_mul, Matrix.mul_smul, smul_smul, ← sq]
    abel
  rw [hexp, Matrix.mul_add, Matrix.mul_add, Matrix.mul_add, Matrix.mul_one,
    Matrix.mul_smul, Matrix.mul_smul, Matrix.mul_smul, Matrix.trace_add, Matrix.trace_add,
    Matrix.trace_add, Matrix.trace_smul, Matrix.trace_smul, Matrix.trace_smul, smul_eq_mul,
    smul_eq_mul, smul_eq_mul, hEEt, hEt, htr_single, htr_single, htr_single, hsym]
  ring

/-- Full `iff` characterization of LoRA Frobenius optimality:
`Bᵀ * B = A * Aᵀ` iff `(B, A)` globally minimizes `‖B G‖_F² + ‖G⁻¹ A‖_F²` over all `G ∈ GL(r, ℝ)`. -/
theorem lora_optimal_iff_balanced_gram {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    B.transpose * B = A * A.transpose ↔
      ∀ G : (Matrix (Fin r) (Fin r) ℝ)ˣ, loraCost B A ≤ loraCost (B * G.val) (G.inv * A) := by
  refine ⟨fun hbal G => balanced_gram_global_min B A hbal G, fun hmin => ?_⟩
  ext i j
  by_cases hij : i = j
  · subst hij
    have hprobe : ∀ c : ℝ, c ≠ 0 →
        0 ≤ (c ^ 2 - 1) * (B.transpose * B) i i + ((c⁻¹) ^ 2 - 1) * (A * A.transpose) i i := fun c hc => by
      have hm := hmin (diagScaleUnit i c hc)
      have hB := frobSq_mul_diagScale_sub B i c
      have hA : frobSq ((diagScaleUnit i c hc).inv * A) - frobSq A =
          ((c⁻¹) ^ 2 - 1) * (A * A.transpose) i i := by
        rw [← frobSq_transpose ((diagScaleUnit i c hc).inv * A), ← frobSq_transpose A]
        dsimp only [diagScaleUnit]
        rw [Matrix.transpose_mul, Matrix.diagonal_transpose]
        simpa only [Matrix.transpose_transpose] using frobSq_mul_diagScale_sub A.transpose i c⁻¹
      have hdiff : loraCost (B * (diagScaleUnit i c hc).val) ((diagScaleUnit i c hc).inv * A) - loraCost B A =
          (c ^ 2 - 1) * (B.transpose * B) i i + ((c⁻¹) ^ 2 - 1) * (A * A.transpose) i i := by
        rw [← hB, ← hA]; unfold loraCost diagScaleUnit; ring
      exact hdiff ▸ sub_nonneg.mpr hm
    have hb_nn : 0 ≤ (B.transpose * B) i i := by
      simp only [Matrix.mul_apply, Matrix.transpose_apply]; exact Finset.sum_nonneg fun _ _ => mul_self_nonneg _
    have ha_nn : 0 ≤ (A * A.transpose) i i := by
      simp only [Matrix.mul_apply, Matrix.transpose_apply]; exact Finset.sum_nonneg fun _ _ => mul_self_nonneg _
    have hle1 := le_of_diag_probe ha_nn hprobe
    have hle2 := le_of_diag_probe hb_nn fun c hc => by
      have hp := hprobe c⁻¹ (inv_ne_zero hc); rwa [inv_inv, add_comm] at hp
    exact le_antisymm hle1 hle2
  · have hquad : ∀ t : ℝ,
        0 ≤ ((B.transpose * B) i i + (A * A.transpose) j j) * t ^ 2 +
          (2 * ((B.transpose * B) i j - (A * A.transpose) i j)) * t := fun t => by
      have hm := hmin (shearUnit hij t)
      have hB := frobSq_mul_shear_sub B i j t
      have hEt : (Matrix.single i j (1 : ℝ)).transpose = Matrix.single j i (1 : ℝ) := by
        ext a b; simp only [Matrix.transpose_apply, Matrix.single, Matrix.of_apply]
        by_cases h1 : i = b ∧ j = a <;> simp [h1, and_comm]
      have hA : frobSq ((shearUnit hij t).inv * A) - frobSq A =
          (A * A.transpose) j j * t ^ 2 - 2 * (A * A.transpose) i j * t := by
        have hstep := frobSq_mul_shear_sub A.transpose j i (-t)
        have hsymA : (A * A.transpose) j i = (A * A.transpose) i j := by
          simp only [Matrix.mul_apply, Matrix.transpose_apply]
          exact Finset.sum_congr rfl fun _ _ => mul_comm _ _
        have hrew : ((shearUnit hij t).inv * A).transpose =
            A.transpose * (1 + (-t) • Matrix.single j i (1 : ℝ)) := by
          dsimp only [shearUnit]
          rw [Matrix.transpose_mul, Matrix.transpose_sub, Matrix.transpose_one,
            Matrix.transpose_smul, hEt, sub_eq_add_neg, neg_smul]
        rw [← frobSq_transpose ((shearUnit hij t).inv * A), ← frobSq_transpose A, hrew, hstep,
          Matrix.transpose_transpose, hsymA]
        ring
      unfold loraCost at hm; dsimp only [shearUnit] at hm hA; linarith
    linarith [linear_term_zero_of_quad_nonneg hquad]

private theorem frobSq_eq_proj_add_perp {m r k : ℕ}
    (U : Matrix (Fin m) (Fin k) ℝ) (B : Matrix (Fin m) (Fin r) ℝ)
    (hU : U.transpose * U = 1) :
    frobSq B = frobSq (U.transpose * B) + frobSq (B - U * (U.transpose * B)) := by
  have h1 : frobSq (B - U * (U.transpose * B)) = frobSq B - frobSq (U.transpose * B) := by
    rw [frobSq_eq_trace_transpose_mul (B - U * (U.transpose * B)),
      frobSq_eq_trace_transpose_mul B, frobSq_eq_trace_transpose_mul (U.transpose * B),
      ← Matrix.trace_sub]
    congr 1
    rw [Matrix.transpose_sub, Matrix.sub_mul, Matrix.mul_sub, Matrix.mul_sub,
      Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose]
    have hmid : B.transpose * U * U.transpose * (U * (U.transpose * B)) =
        B.transpose * U * (U.transpose * B) := by
      calc B.transpose * U * U.transpose * (U * (U.transpose * B))
          = B.transpose * U * ((U.transpose * U) * (U.transpose * B)) := by simp only [Matrix.mul_assoc]
        _ = B.transpose * U * (U.transpose * B) := by rw [hU, Matrix.one_mul]
    rw [hmid]; simp only [Matrix.mul_assoc]; abel
  linarith

theorem lora_nuclear_norm_variational_bound {m r n k : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (U : Matrix (Fin m) (Fin k) ℝ) (V : Matrix (Fin n) (Fin k) ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1) :
    2 * (U.transpose * (B * A) * V).trace ≤ loraCost B A := by
  have hB := frobSq_eq_proj_add_perp U B hU
  have hA := frobSq_eq_proj_add_perp V A.transpose hV
  rw [frobSq_transpose] at hA
  have hsq : frobSq (U.transpose * B - V.transpose * A.transpose) =
      frobSq (U.transpose * B) + frobSq (V.transpose * A.transpose) -
        2 * (U.transpose * (B * A) * V).trace := by
    rw [frobSq_eq_trace_mul_transpose (U.transpose * B - V.transpose * A.transpose),
      frobSq_eq_trace_mul_transpose (U.transpose * B),
      frobSq_eq_trace_mul_transpose (V.transpose * A.transpose),
      Matrix.transpose_sub, Matrix.sub_mul, Matrix.mul_sub, Matrix.mul_sub,
      Matrix.trace_sub, Matrix.trace_sub, Matrix.trace_sub]
    have hcross1 : ((U.transpose * B) * (V.transpose * A.transpose).transpose).trace =
        (U.transpose * (B * A) * V).trace := by
      rw [Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.transpose_transpose]
      simp only [Matrix.mul_assoc]
    have hcross2 : ((V.transpose * A.transpose) * (U.transpose * B).transpose).trace =
        (U.transpose * (B * A) * V).trace := by
      rw [← Matrix.trace_transpose, Matrix.transpose_mul, Matrix.transpose_transpose]; exact hcross1
    rw [hcross1, hcross2]; ring
  unfold loraCost
  linarith [frobSq_nonneg (U.transpose * B - V.transpose * A.transpose),
    frobSq_nonneg (B - U * (U.transpose * B)),
    frobSq_nonneg (A.transpose - V * (V.transpose * A.transpose))]

theorem lora_nuclear_norm_attained {m r n : ℕ}
    (U : Matrix (Fin m) (Fin r) ℝ) (V : Matrix (Fin n) (Fin r) ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1)
    (σ : Fin r → ℝ) (hσ : ∀ i, 0 ≤ σ i) :
    let B := U * Matrix.diagonal (fun i => Real.sqrt (σ i))
    let A := Matrix.diagonal (fun i => Real.sqrt (σ i)) * V.transpose
    B * A = U * Matrix.diagonal σ * V.transpose ∧
    B.transpose * B = Matrix.diagonal σ ∧
    A * A.transpose = Matrix.diagonal σ ∧
    B.transpose * B = A * A.transpose ∧
    loraCost B A = 2 * ∑ i : Fin r, σ i := by
  intro B A
  let D : Matrix (Fin r) (Fin r) ℝ := Matrix.diagonal (fun i => Real.sqrt (σ i))
  have hsq : D * D = Matrix.diagonal σ := by
    rw [Matrix.diagonal_mul_diagonal]; congr 1; exact funext fun i => Real.mul_self_sqrt (hσ i)
  have hprod : B * A = U * Matrix.diagonal σ * V.transpose := by
    change (U * D) * (D * V.transpose) = _; rw [Matrix.mul_assoc, ← Matrix.mul_assoc D D, hsq, ← Matrix.mul_assoc]
  have hBtB : B.transpose * B = Matrix.diagonal σ := by
    change (U * D).transpose * (U * D) = _
    rw [Matrix.transpose_mul, Matrix.diagonal_transpose, Matrix.mul_assoc, ← Matrix.mul_assoc U.transpose U,
      hU, Matrix.one_mul, hsq]
  have hAAt : A * A.transpose = Matrix.diagonal σ := by
    change (D * V.transpose) * (D * V.transpose).transpose = _
    rw [Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.diagonal_transpose,
      Matrix.mul_assoc, ← Matrix.mul_assoc V.transpose V, hV, Matrix.one_mul, hsq]
  have hcost : loraCost B A = 2 * ∑ i : Fin r, σ i := by
    unfold loraCost; rw [frobSq_eq_trace_transpose_mul B, frobSq_eq_trace_mul_transpose A,
      hBtB, hAAt, Matrix.trace_diagonal]; ring
  exact ⟨hprod, hBtB, hAAt, hBtB.trans hAAt.symm, hcost⟩

end LoRAGaugePrimitives

/-! ## Section 5: Rademacher Sign Orthogonality, Linear Complexity & Balanced-LoRA Capacity -/

section RademacherAndLoRA

/-- Rademacher sign `{false, true} → {-1, +1}`. -/
def rademacherSign (b : Bool) : ℝ :=
  if b then 1 else -1

/-- Signed Rademacher sum `∑_i σ_i x_i` in `EuclideanSpace ℝ (Fin d)`. -/
def rademacherSignedSum {n d : ℕ} (x : Fin n → EuclideanSpace ℝ (Fin d))
    (σ : Fin n → Bool) : EuclideanSpace ℝ (Fin d) :=
  ∑ i : Fin n, rademacherSign (σ i) • x i

/-- Empirical Rademacher complexity of the norm-`B` linear class `w ↦ ⟨w, x⟩` (`‖w‖ ≤ B`):
`R̂_n(B; x) = (n · 2^n)⁻¹ ∑_{σ ∈ {±1}^n} B ‖∑_i σ_i x_i‖`. -/
def empRademacherLinear {n d : ℕ} (B : ℝ) (x : Fin n → EuclideanSpace ℝ (Fin d)) : ℝ :=
  ((n : ℝ) * (2 : ℝ) ^ n)⁻¹ * ∑ σ : Fin n → Bool, B * ‖rademacherSignedSum x σ‖

/-- LoRA Frobenius-sum capacity proxy `(‖B‖_F² + ‖A‖_F²) / 2 = loraCost B A / 2`. -/
def loraCapacityProxy {m r n : ℕ} (B : Matrix (Fin m) (Fin r) ℝ)
    (A : Matrix (Fin r) (Fin n) ℝ) : ℝ :=
  loraCost B A / 2

theorem rademacherSign_sq (b : Bool) : rademacherSign b ^ 2 = 1 := by
  cases b <;> norm_num [rademacherSign]

theorem rademacherSign_mul_self (b : Bool) : rademacherSign b * rademacherSign b = 1 := by
  cases b <;> norm_num [rademacherSign]

theorem rademacherSign_not (b : Bool) : rademacherSign (!b) = -rademacherSign b := by
  cases b <;> norm_num [rademacherSign]

/-- **Exact Rademacher Cross-Term Cancellation (`i ≠ j`):**
`∑_{σ : Fin n → Bool} σ_i σ_j = 0`, proved via bit-flip involution on coordinate `i`. -/
theorem rademacher_cross_term_zero {n : ℕ} {i j : Fin n} (hij : i ≠ j) :
    ∑ σ : Fin n → Bool, rademacherSign (σ i) * rademacherSign (σ j) = 0 := by
  let flip : (Fin n → Bool) → (Fin n → Bool) := fun σ => Function.update σ i (!(σ i))
  have hinv : Function.Involutive flip := fun σ => funext fun k => by
    by_cases hk : k = i
    · subst hk; simp [flip]
    · simp [flip, hk]
  let e : (Fin n → Bool) ≃ (Fin n → Bool) := hinv.toPerm
  let f : (Fin n → Bool) → ℝ := fun σ => rademacherSign (σ i) * rademacherSign (σ j)
  have hreidx : ∑ σ : Fin n → Bool, f (e σ) = ∑ σ : Fin n → Bool, f σ := Equiv.sum_comp e f
  have hneg : ∀ σ : Fin n → Bool, f (e σ) = -f σ := fun σ => by
    dsimp only [f]; rw [show (e σ) i = !(σ i) by simp [e, flip],
      show (e σ) j = σ j by simp [e, flip, hij.symm], rademacherSign_not]; ring
  rw [Finset.sum_congr rfl fun σ _ => hneg σ, Finset.sum_neg_distrib] at hreidx; linarith

/-- **Exact Rademacher Sign Orthogonality (`𝔼_σ[‖∑ σ_i x_i‖²] = ∑ ‖x_i‖²`).** -/
theorem rademacher_sign_orthogonality {n d : ℕ} (x : Fin n → EuclideanSpace ℝ (Fin d)) :
    ((2 : ℝ) ^ n)⁻¹ * ∑ σ : Fin n → Bool, ‖rademacherSignedSum x σ‖ ^ 2 =
      ∑ i : Fin n, ‖x i‖ ^ 2 := by
  have h2n_pos : (0 : ℝ) < (2 : ℝ) ^ n := by positivity
  have hcoord : ∀ σ : Fin n → Bool, ‖rademacherSignedSum x σ‖ ^ 2 =
      ∑ k : Fin d, ∑ i : Fin n, ∑ j : Fin n,
        (rademacherSign (σ i) * rademacherSign (σ j)) * (x i k * x j k) := fun σ => by
    rw [EuclideanSpace.norm_sq_eq]
    refine Finset.sum_congr rfl fun k _ => ?_
    have hval : (rademacherSignedSum x σ) k = ∑ i : Fin n, rademacherSign (σ i) * x i k := by
      unfold rademacherSignedSum; simp [Finset.sum_apply, smul_eq_mul]
    rw [Real.norm_eq_abs, sq_abs, hval, sq, Finset.sum_mul]
    exact Finset.sum_congr rfl fun i _ => by rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun _ _ => by ring
  have hsum : ∑ σ : Fin n → Bool, ‖rademacherSignedSum x σ‖ ^ 2 = (2 : ℝ) ^ n * ∑ i : Fin n, ‖x i‖ ^ 2 := by
    rw [Finset.sum_congr rfl fun σ _ => hcoord σ, Finset.sum_comm]
    have hinner : ∀ k : Fin d, ∑ σ : Fin n → Bool, ∑ i : Fin n, ∑ j : Fin n,
        (rademacherSign (σ i) * rademacherSign (σ j)) * (x i k * x j k) = (2 : ℝ) ^ n * ∑ i : Fin n, (x i k) ^ 2 :=
      fun k => by
        rw [Finset.sum_comm]
        have hterm : ∀ i : Fin n, ∑ σ : Fin n → Bool, ∑ j : Fin n,
            (rademacherSign (σ i) * rademacherSign (σ j)) * (x i k * x j k) = (2 : ℝ) ^ n * (x i k) ^ 2 := fun i => by
          rw [Finset.sum_comm, Finset.sum_eq_single i]
          · rw [← Finset.sum_mul, show ∑ σ : Fin n → Bool, rademacherSign (σ i) * rademacherSign (σ i) =
              (2 : ℝ) ^ n by simp [rademacherSign_mul_self]]; ring
          · intro j _ hji; rw [← Finset.sum_mul, rademacher_cross_term_zero hji.symm, zero_mul]
          · intro hi; exact absurd (Finset.mem_univ i) hi
        rw [Finset.sum_congr rfl fun i _ => hterm i, ← Finset.mul_sum]
    rw [Finset.sum_congr rfl fun k _ => hinner k, ← Finset.mul_sum, Finset.sum_comm]
    exact congrArg _ (Finset.sum_congr rfl fun i _ => by
      rw [EuclideanSpace.norm_sq_eq]; exact Finset.sum_congr rfl fun _ _ => by rw [Real.norm_eq_abs, sq_abs])
  rw [hsum, inv_mul_cancel_left₀ h2n_pos.ne']

/-- **Discrete Cauchy–Schwarz / Jensen Bound on Average Signed-Sum Norm:**
`𝔼_σ[‖∑ σ_i x_i‖] ≤ √(∑ ‖x_i‖²)`. -/
theorem rademacher_cauchy_schwarz_norm_avg {n d : ℕ} (x : Fin n → EuclideanSpace ℝ (Fin d)) :
    ((2 : ℝ) ^ n)⁻¹ * ∑ σ : Fin n → Bool, ‖rademacherSignedSum x σ‖ ≤
      Real.sqrt (∑ i : Fin n, ‖x i‖ ^ 2) := by
  set N : ℝ := (2 : ℝ) ^ n
  have hN_pos : 0 < N := by positivity
  set μ : ℝ := N⁻¹ * ∑ σ : Fin n → Bool, ‖rademacherSignedSum x σ‖
  have hμ_nn : 0 ≤ μ := mul_nonneg (inv_nonneg.mpr hN_pos.le) (Finset.sum_nonneg fun _ _ => norm_nonneg _)
  have hvar : 0 ≤ ∑ σ : Fin n → Bool, (‖rademacherSignedSum x σ‖ - μ) ^ 2 :=
    Finset.sum_nonneg fun _ _ => sq_nonneg _
  have hexpand : ∑ σ : Fin n → Bool, (‖rademacherSignedSum x σ‖ - μ) ^ 2 =
      (∑ σ : Fin n → Bool, ‖rademacherSignedSum x σ‖ ^ 2) - N * μ ^ 2 := by
    have hterm : ∀ σ : Fin n → Bool, (‖rademacherSignedSum x σ‖ - μ) ^ 2 =
        ‖rademacherSignedSum x σ‖ ^ 2 - 2 * μ * ‖rademacherSignedSum x σ‖ + μ ^ 2 := fun _ => by ring
    rw [Finset.sum_congr rfl fun σ _ => hterm σ, Finset.sum_add_distrib, Finset.sum_sub_distrib,
      ← Finset.mul_sum, show ∑ _σ : Fin n → Bool, μ ^ 2 = N * μ ^ 2 by simp [N],
      show ∑ σ : Fin n → Bool, ‖rademacherSignedSum x σ‖ = N * μ by dsimp only [μ]; field_simp [hN_pos.ne']]; ring
  have hμ_sq : μ ^ 2 ≤ N⁻¹ * ∑ σ : Fin n → Bool, ‖rademacherSignedSum x σ‖ ^ 2 := by
    calc μ ^ 2 = N⁻¹ * (N * μ ^ 2) := by field_simp [hN_pos.ne']
      _ ≤ N⁻¹ * ∑ σ : Fin n → Bool, ‖rademacherSignedSum x σ‖ ^ 2 :=
          mul_le_mul_of_nonneg_left (by linarith) (inv_nonneg.mpr hN_pos.le)
  rw [rademacher_sign_orthogonality] at hμ_sq
  have hsqrt := Real.sqrt_le_sqrt hμ_sq; rwa [Real.sqrt_sq hμ_nn] at hsqrt

/-- **Combined Rademacher Sign Orthogonality and Cauchy–Schwarz Norm Ceiling.** -/
theorem rademacher_sign_orthogonality_and_linear_ceiling {n d : ℕ}
    (x : Fin n → EuclideanSpace ℝ (Fin d)) :
    (((2 : ℝ) ^ n)⁻¹ * ∑ σ : Fin n → Bool, ‖rademacherSignedSum x σ‖ ^ 2 =
        ∑ i : Fin n, ‖x i‖ ^ 2) ∧
      (((2 : ℝ) ^ n)⁻¹ * ∑ σ : Fin n → Bool, ‖rademacherSignedSum x σ‖ ≤
        Real.sqrt (∑ i : Fin n, ‖x i‖ ^ 2)) :=
  ⟨rademacher_sign_orthogonality x, rademacher_cauchy_schwarz_norm_avg x⟩

/-- **Exact Linear-Ball Supremum Attainment (`sup_{‖w‖ ≤ B} ∑ σ_i ⟨w, x_i⟩ = B ‖∑ σ_i x_i‖`).** -/
theorem empRademacher_linear_sup_attained {n d : ℕ}
    (x : Fin n → EuclideanSpace ℝ (Fin d)) (σ : Fin n → Bool) {B : ℝ} (hB : 0 ≤ B) :
    (∀ w : EuclideanSpace ℝ (Fin d), ‖w‖ ≤ B →
        ∑ i : Fin n, rademacherSign (σ i) * inner ℝ w (x i) ≤
          B * ‖rademacherSignedSum x σ‖) ∧
      ∃ w : EuclideanSpace ℝ (Fin d), ‖w‖ ≤ B ∧
        ∑ i : Fin n, rademacherSign (σ i) * inner ℝ w (x i) =
          B * ‖rademacherSignedSum x σ‖ := by
  have hlin : ∀ w : EuclideanSpace ℝ (Fin d),
      ∑ i : Fin n, rademacherSign (σ i) * inner ℝ w (x i) = inner ℝ w (rademacherSignedSum x σ) := fun w => by
    unfold rademacherSignedSum; rw [inner_sum]; exact Finset.sum_congr rfl fun _ _ => (real_inner_smul_right _ _ _).symm
  refine ⟨fun w hw => (hlin w) ▸ (real_inner_le_norm _ _).trans (mul_le_mul_of_nonneg_right hw (norm_nonneg _)), ?_⟩
  set s := rademacherSignedSum x σ
  by_cases hs : s = 0
  · exact ⟨0, by simpa using hB, by rw [hlin, hs, inner_zero_right, norm_zero, mul_zero]⟩
  · have hs_pos : 0 < ‖s‖ := norm_pos_iff.mpr hs
    exact ⟨(B / ‖s‖) • s, by rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (div_nonneg hB hs_pos.le),
        div_mul_cancel₀ _ hs_pos.ne'], by rw [hlin, real_inner_smul_left, real_inner_self_eq_norm_sq]; field_simp [hs_pos.ne']⟩

/-- **Bartlett–Mendelson Linear Empirical Rademacher Ceiling (`Bartlett & Mendelson 2002`).** -/
theorem empRademacher_linear_ceiling {n d : ℕ} (hn : 0 < n) {B : ℝ} (hB : 0 ≤ B)
    (x : Fin n → EuclideanSpace ℝ (Fin d)) :
    empRademacherLinear B x ≤ (B / (n : ℝ)) * Real.sqrt (∑ i : Fin n, ‖x i‖ ^ 2) := by
  unfold empRademacherLinear
  have hn_pos : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.mpr hn
  have h2n_pos : (0 : ℝ) < (2 : ℝ) ^ n := by positivity
  rw [← Finset.mul_sum, show ((n : ℝ) * (2 : ℝ) ^ n)⁻¹ * (B * ∑ σ : Fin n → Bool, ‖rademacherSignedSum x σ‖) =
      (B / (n : ℝ)) * (((2 : ℝ) ^ n)⁻¹ * ∑ σ : Fin n → Bool, ‖rademacherSignedSum x σ‖) by
    field_simp [hn_pos.ne', h2n_pos.ne']]
  exact mul_le_mul_of_nonneg_left (rademacher_cauchy_schwarz_norm_avg x) (div_nonneg hB hn_pos.le)

/-- **Bounded-Input `O(B R / √n)` Linear Rademacher Corollary.** -/
theorem empRademacher_linear_bounded_input {n d : ℕ} (hn : 0 < n) {B R : ℝ} (hB : 0 ≤ B)
    (hR : 0 ≤ R) (x : Fin n → EuclideanSpace ℝ (Fin d)) (hx : ∀ i : Fin n, ‖x i‖ ≤ R) :
    empRademacherLinear B x ≤ B * R / Real.sqrt (n : ℝ) := by
  have hn_pos : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.mpr hn
  have hsum : ∑ i : Fin n, ‖x i‖ ^ 2 ≤ (n : ℝ) * R ^ 2 :=
    (Finset.sum_le_sum fun i _ => pow_le_pow_left₀ (norm_nonneg _) (hx i) 2).trans_eq (by simp)
  have hsqrt : Real.sqrt (∑ i : Fin n, ‖x i‖ ^ 2) ≤ Real.sqrt (n : ℝ) * R :=
    (Real.sqrt_le_sqrt hsum).trans_eq (by rw [Real.sqrt_mul hn_pos.le, Real.sqrt_sq hR])
  have hmul := mul_le_mul_of_nonneg_left hsqrt (div_nonneg hB hn_pos.le)
  have hsimp : (B / (n : ℝ)) * (Real.sqrt (n : ℝ) * R) = B * R / Real.sqrt (n : ℝ) := by
    field_simp [hn_pos.ne', (Real.sqrt_pos.mpr hn_pos).ne']; rw [Real.sq_sqrt hn_pos.le]
  linarith [empRademacher_linear_ceiling hn hB x]

/-- **Frobenius Submultiplicativity (`‖B A‖_F² ≤ ‖B‖_F² ‖A‖_F²`).** -/
theorem frobSq_mul_le_mul {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    frobSq (B * A) ≤ frobSq B * frobSq A := by
  unfold frobSq
  calc ∑ i : Fin m, ∑ j : Fin n, ((B * A) i j) ^ 2
      ≤ ∑ i : Fin m, ∑ j : Fin n, (∑ k : Fin r, (B i k) ^ 2) * (∑ k : Fin r, (A k j) ^ 2) :=
        Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => by
          simpa [Matrix.mul_apply] using Finset.sum_mul_sq_le_sq_mul_sq Finset.univ (fun k => B i k) (fun k => A k j)
    _ = (∑ i : Fin m, ∑ k : Fin r, (B i k) ^ 2) * (∑ j : Fin n, ∑ k : Fin r, (A k j) ^ 2) := by
        rw [Finset.sum_mul]
        exact Finset.sum_congr rfl fun _ _ => (Finset.mul_sum _ _ _).symm
    _ = (∑ i : Fin m, ∑ k : Fin r, (B i k) ^ 2) * (∑ k : Fin r, ∑ j : Fin n, (A k j) ^ 2) := by
        congr 1; exact Finset.sum_comm

/-- **LoRA Frobenius Norm Dominated by Capacity Proxy (`‖B A‖_F ≤ (‖B‖_F² + ‖A‖_F²) / 2`).** -/
theorem lora_frob_le_capacityProxy {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    Real.sqrt (frobSq (B * A)) ≤ loraCapacityProxy B A := by
  unfold loraCapacityProxy loraCost
  have hsq : frobSq (B * A) ≤ ((frobSq B + frobSq A) / 2) ^ 2 :=
    (frobSq_mul_le_mul B A).trans (by nlinarith [sq_nonneg (frobSq B - frobSq A)])
  exact (Real.sqrt_le_sqrt hsq).trans_eq (Real.sqrt_sq (by linarith [frobSq_nonneg B, frobSq_nonneg A]))

/-- **`GL(r)`-Invariant Balanced-Gram Minimality of LoRA Capacity Proxy.** -/
theorem loraCapacityProxy_min_iff_balanced_gram {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    B.transpose * B = A * A.transpose ↔
      ∀ G : (Matrix (Fin r) (Fin r) ℝ)ˣ,
        loraCapacityProxy B A ≤ loraCapacityProxy (B * G.val) (G.inv * A) := by
  rw [lora_optimal_iff_balanced_gram B A]; unfold loraCapacityProxy
  exact ⟨fun h G => by linarith [h G], fun h G => by linarith [h G]⟩

/-- **Combined LoRA Frobenius-Floor and Balanced-Gram Capacity Optimality Theorem.** -/
theorem lora_balanced_gram_capacity_and_frob_floor {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    (Real.sqrt (frobSq (B * A)) ≤ loraCapacityProxy B A) ∧
      (B.transpose * B = A * A.transpose ↔
        ∀ G : (Matrix (Fin r) (Fin r) ℝ)ˣ,
          loraCapacityProxy B A ≤ loraCapacityProxy (B * G.val) (G.inv * A)) :=
  ⟨lora_frob_le_capacityProxy B A, loraCapacityProxy_min_iff_balanced_gram B A⟩

/-- **Exact `GL(r)` Capacity Surplus Identity at Balanced Gram.** -/
theorem loraCapacityProxy_surplus_identity {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (hbal : B.transpose * B = A * A.transpose)
    (G : (Matrix (Fin r) (Fin r) ℝ)ˣ) :
    loraCapacityProxy (B * G.val) (G.inv * A) =
      loraCapacityProxy B A + frobSq (B * (G.val - G.inv.transpose)) / 2 := by
  unfold loraCapacityProxy; rw [balanced_gram_surplus_identity B A hbal G]; ring

/-- **Strict Uniqueness of Minimum-Capacity LoRA Gauge Up to `O(r)`.** -/
theorem loraCapacityProxy_unique_orthogonal {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (hbal : B.transpose * B = A * A.transpose)
    (hinj : ∀ v : Fin r → ℝ, B.mulVec v = 0 → v = 0)
    (G : (Matrix (Fin r) (Fin r) ℝ)ˣ) :
    loraCapacityProxy (B * G.val) (G.inv * A) = loraCapacityProxy B A ↔
      G.val * G.val.transpose = 1 := by
  rw [← balanced_gram_unique_orthogonal_of_fullColRank B A hbal hinj G]; unfold loraCapacityProxy
  exact ⟨fun h => by linarith, fun h => by linarith⟩

/-- **Variational Nuclear-Norm Floor and Exact Attainment at Balanced SVD Factors.** -/
theorem loraCapacityProxy_ge_nuclear_and_attained {m r n : ℕ}
    (U : Matrix (Fin m) (Fin r) ℝ) (V : Matrix (Fin n) (Fin r) ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1)
    (σ : Fin r → ℝ) (hσ : ∀ i, 0 ≤ σ i) :
    (∀ (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ),
        (U.transpose * (B * A) * V).trace ≤ loraCapacityProxy B A) ∧
      let B₀ := U * Matrix.diagonal (fun i => Real.sqrt (σ i))
      let A₀ := Matrix.diagonal (fun i => Real.sqrt (σ i)) * V.transpose
      B₀ * A₀ = U * Matrix.diagonal σ * V.transpose ∧
      B₀.transpose * B₀ = A₀ * A₀.transpose ∧
      loraCapacityProxy B₀ A₀ = ∑ i : Fin r, σ i := by
  have hatt := lora_nuclear_norm_attained U V hU hV σ hσ
  dsimp only at hatt ⊢
  exact ⟨fun B A => by unfold loraCapacityProxy; linarith [lora_nuclear_norm_variational_bound B A U V hU hV],
    hatt.1, hatt.2.2.2.1, by unfold loraCapacityProxy; linarith [hatt.2.2.2.2]⟩

/-- **Balanced-LoRA Empirical Rademacher Ceiling (`GL(r)` Gauge Tightening).** -/
theorem empRademacher_lora_gauge_ceiling {m r d n : ℕ} (hn : 0 < n)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin d) ℝ)
    (hbal : B.transpose * B = A * A.transpose)
    (G : (Matrix (Fin r) (Fin r) ℝ)ˣ)
    (x : Fin n → EuclideanSpace ℝ (Fin d)) :
    (B * G.val) * (G.inv * A) = B * A ∧
      empRademacherLinear (Real.sqrt (frobSq (B * A))) x ≤
        (loraCapacityProxy B A / (n : ℝ)) * Real.sqrt (∑ i : Fin n, ‖x i‖ ^ 2) ∧
      (loraCapacityProxy B A / (n : ℝ)) * Real.sqrt (∑ i : Fin n, ‖x i‖ ^ 2) ≤
        (loraCapacityProxy (B * G.val) (G.inv * A) / (n : ℝ)) *
          Real.sqrt (∑ i : Fin n, ‖x i‖ ^ 2) := by
  have hn_pos : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.mpr hn
  have hsqrt_nn : 0 ≤ Real.sqrt (∑ i : Fin n, ‖x i‖ ^ 2) := Real.sqrt_nonneg _
  exact ⟨lora_gl_gauge_invariant B A G,
    (empRademacher_linear_ceiling hn (Real.sqrt_nonneg (frobSq (B * A))) x).trans
      (mul_le_mul_of_nonneg_right (div_le_div_of_nonneg_right (lora_frob_le_capacityProxy B A) hn_pos.le) hsqrt_nn),
    mul_le_mul_of_nonneg_right (div_le_div_of_nonneg_right
      ((loraCapacityProxy_min_iff_balanced_gram B A).mp hbal G) hn_pos.le) hsqrt_nn⟩

end RademacherAndLoRA

end

end StandaloneProofs.OptimizationAndLearningTheory.PACBayesQuantizedGeneralizationAndLoRARademacher
