import Mathlib

/-!
# Exact Gram-Space Weight Editing, Gordan–Farkas Conflict Dichotomy, Rank-Optimal Gram Edits & Oblique Pre-LayerNorm Surgery

A self-contained Lean 4 formalization of exact Gram-space minimum-Euclidean-norm weight editing,
Gordan–Farkas null-space conflict certificates and minimum preservation-sacrifice lower bounds,
truncated-SVD sequential leakage bounds, 1-step SGD retention orthogonality and interior absorption
equilibria, whole-table least edit rank via signed quadratic factors, oblique biorthogonal
Pre-LayerNorm surgery vs. orthogonal collateral leakage, and the end-to-end 3-stage
Propose–Verify–Edit certified pipeline.

## Contents

1. **Section 1 — Rectangular Farkas Infeasibility & Exact Gram-Space KKT Optimality:**
   - `farkas_rect`, `farkas_reduced`, `farkas_needs_cancellation`.
   - `gramMatrix`, `IsFeasible`, `gramSynthesize`, `IsKKTCertificate`.
   - `kkt_value_identity`, `kkt_pythagorean_surplus`, `kkt_global_optimality`,
     `kkt_strict_uniqueness`, `kkt_gram_metric_invariance`, `kkt_linearIsometry_invariant`.
2. **Section 2 — Null-Space Zero-Leakage Feasibility vs. Farkas Conflict Dichotomy:**
   - `NullSpaceFeasible`, `nullSpace_farkas_infeasible`, `projected_nullSpace_farkas_infeasible`,
     `nullSpace_kkt_optimal`, `nullSpace_kkt_vs_farkas_exclusive`,
     `alphaEditPlus_preservation_sacrifice_lower_bound`.
3. **Section 3 — Truncated-SVD Leakage Bounds:**
   - `orthonormal_sum_norm_sq`, `orthonormal_bessel_le`, `svdOp`, `truncProj`,
     `truncated_svd_leakage_bound`, `truncated_svd_leakage_tight`,
     `truncated_svd_sequential_leakage_bound`.
4. **Section 4 — 1-Step SGD Retention, IVT Absorption Equilibrium, Gauge Sensitivity & Trajectory Stability:**
   - `sgd_one_step_margin_change`, `sgd_edit_frobenius_overlap`, `sgd_rank1_zero_overlap_iff`.
   - `absorption_equilibrium_exists`, `absorption_equilibrium_unique_and_attracting`.
   - `bare_sgd_gauge_sensitivity_vs_gram_invariance`.
   - `grafted_sgd_first_divergence_is_pure_term2`, `edited_sgd_no_basin_flip_certified`.
5. **Section 5 — Rank-Optimal Whole-Table Gram Edits:**
   - `SameGram`, `align_on_subspace`, `rank_budget_iff`, `least_rank_of_signed_factors`.
6. **Section 6 — Oblique Biorthogonal Surgery & Pre-LayerNorm Mean-Quotient Compatibility:**
   - `obliqueProj`, `obliqueAnnih`, `orthProj`, `orthAnnih`, `obliqueProj_idempotent`,
     `obliqueAnnih_annihilates_col`, `obliqueAnnih_preserves_ker_VT`,
     `obliqueProj_not_symm_of_cross_overlap`, `orthAnnih_collateral_ne_zero`,
     `rank1_orthAnnih_collateral_sq_eq_cos_sq`.
   - `meanCenterMat`, `meanCenterMat_mul_obliqueProj_eq_iff`, `obliqueAnnih_preserves_mean_iff`,
     `obliqueProj_mul_meanCenterMat_eq_iff`, `obliqueAnnih_commutes_meanCenterMat_of_centered`,
     `preLayerNormResBlock_obliqueSurgery_commutes_centerProj`.
   - Explicit 2D witnesses: `witness_oblique_annihilates_u`, `witness_oblique_preserves_z`,
     `witness_oblique_not_symm`, `witness_oblique_centered_compat`,
     `witness_orth_leaks_nonzero_collateral`.
7. **Section 7 — End-to-End 3-Stage Certified Propose–Verify–Edit Pipeline:**
   - Footprint-masked external proposer firewall: `maskedProposer`, `maskedProblem_local`,
     `maskedProblem_total`, `runStage1`, `stage1_refuted_permanent`.
   - Stage-2 null-space KKT & Farkas/monotone-replay synthesis: `NullSpaceKKTCert`,
     `FarkasNullSpaceCert`, `kkt_norm_sq_eq_dual_val`, `kkt_min_norm_and_unique`,
     `farkas_nullSpace_infeasible`, `infeasibilityCert_sound`.
   - Stage-3 stability & end-to-end pipeline: `certified_edit_preserves_basin_lipschitz`,
     `certified_edit_preserves_control_fan`, `runPipeline`, `pipeline_never_silent_violation`,
     `pipeline_closed_trichotomy`, `pipeline_outcomes_mutually_exclusive`,
     `pipeline_applied_full_stability_package`.

## Prior Art & Attribution

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Paul Gordan**, "Ueber die Auflösung linearer Gleichungen mit reellen Coefficienten,"
    *Mathematische Annalen* 6:23–28, 1873 (Gordan's Theorem of the Alternative).
  - **Gyula (Julius) Farkas**, "Theorie der einfachen Ungleichungen," *Journal für die reine und
    angewandte Mathematik (Crelle)* 124:1–27, 1902 (Farkas's Lemma).
  - **Donald Goldfarb & Ashok Idnani**, "A numerically stable dual method for solving strictly
    convex quadratic programs," *Mathematical Programming* 27(1):1–33, 1983 (dual active-set QP
    optimality via KKT Gram structure).
  - **Kevin Meng, David Bau, Alex Andonian & Yonatan Belinkov**, "Locating and Editing Factual
    Associations in GPT," *NeurIPS 2022* (ROME); and **Kevin Meng, Arnab Sen Sharma, Alex
    Andonian, Yonatan Belinkov & David Bau**, "Mass-Editing Memory in a Transformer," *ICLR 2023*
    (MEMIT).
  - **Junfeng Fang, Houcheng Jiang, Kun Wang, Yunshan Ma, Jie Shi, Xiang Wang, Xiangnan He &
    Tat-Seng Chua**, "AlphaEdit: Null-Space Constrained Knowledge Editing for Language Models,"
    *ICLR 2025* (null-space projection `K₀ ΔW = 0` for preservation-constrained editing).
- **Exact Contribution Beyond Literature:**
  - Proves exact Pythagorean KKT surplus
    `‖u‖² - ‖u*‖² = ‖u - u*‖² + 2 ∑_k λ_k (⟨r_k, u⟩ - h_k)` in arbitrary real inner-product spaces
    with Gram-metric invariance (`kkt_gram_metric_invariance`).
  - Pairs null-space KKT optimality with exact Farkas conflict rays (`nullSpace_kkt_vs_farkas_exclusive`)
    and proves a sharp quantitative minimum-leakage lower bound
    (`alphaEditPlus_preservation_sacrifice_lower_bound`): on any Farkas-conflicting batch, every
    relaxed edit satisfying `A w ≥ τ` must incur preservation leakage `‖K₀ w‖₂ ≥ (λ · τ) / ‖μ‖₂`.
  - Proves exact least-rank characterization of whole-table Gram edits via signed quadratic factors
    (`rank_budget_iff`, `least_rank_of_signed_factors`), exact Pre-LayerNorm mean-centering
    commutation for oblique biorthogonal surgery (`obliqueAnnih_commutes_meanCenterMat_of_centered`,
    `rank1_orthAnnih_collateral_sq_eq_cos_sq`), and an end-to-end 3-stage Propose–Verify–Edit
    pipeline with footprint-masked locality preservation (`maskedProblem_local`,
    `pipeline_applied_full_stability_package`).

## Scope & Non-Claims

- Certifies linear/affine weight-update subproblems (`A Δw ≥ τ`, `K₀ Δw = 0`); nonlinear downstream
  effects of weight edits require composing with post-edit stability envelopes
  (`certified_edit_preserves_basin_lipschitz`, `certified_edit_preserves_control_fan`) or nonlinear
  firewalls.
- `farkas_rect` certifies infeasibility given an explicit dual ray `λ ≥ 0`; computing `λ` is
  performed by an external QP/LP solver.
- `least_rank_of_signed_factors` characterizes the exact minimum rank of linear weight updates
  preserving a prescribed target Gram form `SameGram W B` on finite-dimensional real spaces.
-/

set_option autoImplicit false

namespace StandaloneProofs.ModelEditingAndSafety.ExactGramWeightEditingAndFarkasDichotomy

open scoped BigOperators Matrix
open Finset Matrix Module

/-! ## Section 1: Rectangular Farkas Infeasibility & Exact Gram-Space KKT Optimality -/

section FarkasAndGramKKT

/-- **Rectangular Farkas Infeasibility Certificate:**
Nonnegative weights `lam` on the `K` rows of `G z + b ≥ 0` that cancel every variable
(`lam G = 0`) and leave a negative constant (`lam · b < 0`) exclude every `z : Fin n → ℝ`. -/
theorem farkas_rect (K n : ℕ) (G : Matrix (Fin K) (Fin n) ℝ) (b lam : Fin K → ℝ)
    (hpos : ∀ k, 0 ≤ lam k) (hker : Matrix.vecMul lam G = 0) (hneg : lam ⬝ᵥ b < 0) :
    ¬ ∃ z : Fin n → ℝ, ∀ k, 0 ≤ G.mulVec z k + b k := by
  rintro ⟨z, hz⟩
  have hsum_nn : 0 ≤ ∑ k : Fin K, lam k * (G.mulVec z k + b k) :=
    Finset.sum_nonneg fun k _ => mul_nonneg (hpos k) (hz k)
  have hsum_eq : (∑ k : Fin K, lam k * (G.mulVec z k + b k)) = lam ⬝ᵥ b := by
    have hsplit : (∑ k : Fin K, lam k * (G.mulVec z k + b k)) =
        lam ⬝ᵥ G.mulVec z + lam ⬝ᵥ b := by
      simp only [dotProduct, mul_add, Finset.sum_add_distrib]
    rw [hsplit, Matrix.dotProduct_mulVec, hker, zero_dotProduct, zero_add]
  linarith

/-- Square specialization of `farkas_rect` (`n = K`). -/
theorem farkas_reduced (K : ℕ) (G : Matrix (Fin K) (Fin K) ℝ) (b lam : Fin K → ℝ)
    (hpos : ∀ k, 0 ≤ lam k) (hker : Matrix.vecMul lam G = 0) (hneg : lam ⬝ᵥ b < 0) :
    ¬ ∃ z : Fin K → ℝ, ∀ k, 0 ≤ G.mulVec z k + b k :=
  farkas_rect K K G b lam hpos hker hneg

/-- Boundary witness: without `lam G = 0`, nonnegative weights with `lam · b < 0` do not certify
infeasibility. -/
theorem farkas_needs_cancellation :
    (∃ z : Fin 1 → ℝ, ∀ k, 0 ≤ (1 : Matrix (Fin 1) (Fin 1) ℝ).mulVec z k + (0 : Fin 1 → ℝ) k) ∧
    (∃ z : Fin 1 → ℝ, ∀ k, 0 ≤ (1 : Matrix (Fin 1) (Fin 1) ℝ).mulVec z k + (fun _ => (-1 : ℝ)) k) ∧
    (fun _ => (1 : ℝ)) ⬝ᵥ (fun _ => (-1 : ℝ) : Fin 1 → ℝ) < 0 ∧
    Matrix.vecMul (fun _ => (1 : ℝ)) (1 : Matrix (Fin 1) (Fin 1) ℝ) ≠ 0 := by
  refine ⟨⟨0, fun k => by simp⟩,
    ⟨fun _ => 1, fun k => by fin_cases k; simp [Matrix.mulVec, dotProduct, Matrix.one_apply]⟩,
    by simp [dotProduct], ?_⟩
  intro h
  have := congrFun h 0
  simp [Matrix.vecMul, dotProduct] at this

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Gram matrix `G_{ij} = ⟨r_i, r_j⟩` of a finite family of constraint rows `r : Fin K → E`. -/
noncomputable def gramMatrix {K : ℕ} (r : Fin K → E) : Matrix (Fin K) (Fin K) ℝ :=
  fun i j => inner ℝ (r i) (r j)

/-- Primal feasibility: `⟨r_k, u⟩ ≥ h_k` for every constraint row `k`. -/
def IsFeasible {K : ℕ} (r : Fin K → E) (h : Fin K → ℝ) (u : E) : Prop :=
  ∀ k : Fin K, h k ≤ inner ℝ (r k) u

/-- Dual synthesis `u* = ∑_k λ_k r_k`. -/
def gramSynthesize {K : ℕ} (r : Fin K → E) (lam : Fin K → ℝ) : E :=
  ∑ k : Fin K, lam k • r k

/-- Exact Gram-only KKT certificate: dual nonnegativity `λ ≥ 0`, primal feasibility `(G λ)_k ≥ h_k`,
and complementary slackness `λ_k ((G λ)_k - h_k) = 0`. -/
structure IsKKTCertificate {K : ℕ} (r : Fin K → E) (h : Fin K → ℝ) (lam : Fin K → ℝ) : Prop where
  dualNonneg : ∀ k : Fin K, 0 ≤ lam k
  primalFeasible : ∀ k : Fin K, h k ≤ (gramMatrix r).mulVec lam k
  compSlack : ∀ k : Fin K, lam k * ((gramMatrix r).mulVec lam k - h k) = 0

/-- The Gram matrix is symmetric. -/
theorem gramMatrix_transpose {K : ℕ} (r : Fin K → E) :
    (gramMatrix r).transpose = gramMatrix r := by
  ext i j
  exact real_inner_comm (r i) (r j)

/-- Inner product of row `r k` with `u* = ∑_j λ_j r_j` equals `(G λ)_k`. -/
theorem inner_row_gramSynthesize {K : ℕ} (r : Fin K → E) (lam : Fin K → ℝ) (k : Fin K) :
    inner ℝ (r k) (gramSynthesize r lam) = (gramMatrix r).mulVec lam k := by
  unfold gramSynthesize gramMatrix
  rw [inner_sum]
  simp only [Matrix.mulVec, dotProduct, real_inner_smul_right]
  refine Finset.sum_congr rfl fun j _ => by ring

/-- Primal feasibility of `u* = ∑_j λ_j r_j` is determined by the Gram alone. -/
theorem gramSynthesize_feasible_iff {K : ℕ} (r : Fin K → E) (h lam : Fin K → ℝ) :
    IsFeasible r h (gramSynthesize r lam) ↔ ∀ k : Fin K, h k ≤ (gramMatrix r).mulVec lam k := by
  unfold IsFeasible
  simp_rw [inner_row_gramSynthesize]

/-- Squared norm of `u* = ∑_k λ_k r_k` equals the Gram quadratic form `λᵀ G λ`. -/
theorem norm_sq_gramSynthesize_eq_quad {K : ℕ} (r : Fin K → E) (lam : Fin K → ℝ) :
    ‖gramSynthesize r lam‖ ^ 2 = lam ⬝ᵥ (gramMatrix r).mulVec lam := by
  rw [← real_inner_self_eq_norm_sq]
  have h : inner ℝ (gramSynthesize r lam) (gramSynthesize r lam) =
      ∑ k : Fin K, lam k * inner ℝ (r k) (gramSynthesize r lam) := by
    conv_lhs => rw [gramSynthesize]
    rw [sum_inner]
    refine Finset.sum_congr rfl fun k _ => real_inner_smul_left (r k) (gramSynthesize r lam) (lam k)
  rw [h]
  simp only [dotProduct, inner_row_gramSynthesize]

/-- **Gram-Only Value Identity:**
Under complementary slackness `λ_k ((G λ)_k - h_k) = 0`, `‖u*‖² = λᵀ G λ = ∑_k λ_k h_k`. -/
theorem kkt_value_identity {K : ℕ} (r : Fin K → E) (h lam : Fin K → ℝ)
    (hcs : ∀ k : Fin K, lam k * ((gramMatrix r).mulVec lam k - h k) = 0) :
    ‖gramSynthesize r lam‖ ^ 2 = lam ⬝ᵥ h ∧
      lam ⬝ᵥ (gramMatrix r).mulVec lam = lam ⬝ᵥ h := by
  have hquad : lam ⬝ᵥ (gramMatrix r).mulVec lam = lam ⬝ᵥ h := by
    simp only [dotProduct]
    refine Finset.sum_congr rfl fun k _ => by linarith [hcs k]
  exact ⟨(norm_sq_gramSynthesize_eq_quad r lam).trans hquad, hquad⟩

/-- **Exact Pythagorean KKT Surplus Identity:**
For any `u : E`, letting `u* = ∑_k λ_k r_k`, complementary slackness yields
`‖u‖² - ‖u*‖² = ‖u - u*‖² + 2 ∑_k λ_k (⟨r_k, u⟩ - h_k)`. -/
theorem kkt_pythagorean_surplus {K : ℕ} (r : Fin K → E) (h lam : Fin K → ℝ) (u : E)
    (hcs : ∀ k : Fin K, lam k * ((gramMatrix r).mulVec lam k - h k) = 0) :
    ‖u‖ ^ 2 - ‖gramSynthesize r lam‖ ^ 2 =
      ‖u - gramSynthesize r lam‖ ^ 2 +
        2 * ∑ k : Fin K, lam k * (inner ℝ (r k) u - h k) := by
  have hval : ‖gramSynthesize r lam‖ ^ 2 = ∑ k : Fin K, lam k * h k :=
    (kkt_value_identity r h lam hcs).1
  have hinner : inner ℝ (gramSynthesize r lam) u = ∑ k : Fin K, lam k * inner ℝ (r k) u := by
    unfold gramSynthesize
    rw [sum_inner]
    refine Finset.sum_congr rfl fun k _ => real_inner_smul_left (r k) u (lam k)
  have hsq : ‖u - gramSynthesize r lam‖ ^ 2 =
      ‖u‖ ^ 2 - 2 * inner ℝ (gramSynthesize r lam) u + ‖gramSynthesize r lam‖ ^ 2 := by
    rw [norm_sub_sq_real, real_inner_comm]
  have hsum : (∑ k : Fin K, lam k * (inner ℝ (r k) u - h k)) =
      (∑ k : Fin K, lam k * inner ℝ (r k) u) - ∑ k : Fin K, lam k * h k := by
    rw [← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun k _ => by ring
  rw [hsq, hsum, ← hinner, ← hval]
  ring

/-- **Global Optimality:**
Every KKT-certified `u* = ∑_k λ_k r_k` is primal-feasible and minimizes `‖u‖²` and `‖u‖` globally
over `{u | ∀ k, h k ≤ ⟨r k, u⟩}`. -/
theorem kkt_global_optimality {K : ℕ} {r : Fin K → E} {h lam : Fin K → ℝ}
    (hcert : IsKKTCertificate r h lam) :
    IsFeasible r h (gramSynthesize r lam) ∧
      ∀ u : E, IsFeasible r h u →
        ‖gramSynthesize r lam‖ ^ 2 ≤ ‖u‖ ^ 2 ∧ ‖gramSynthesize r lam‖ ≤ ‖u‖ := by
  refine ⟨(gramSynthesize_feasible_iff r h lam).mpr hcert.primalFeasible, ?_⟩
  intro u hu
  have hsurp := kkt_pythagorean_surplus r h lam u hcert.compSlack
  have hsum_nonneg : 0 ≤ ∑ k : Fin K, lam k * (inner ℝ (r k) u - h k) :=
    Finset.sum_nonneg fun k _ => mul_nonneg (hcert.dualNonneg k) (sub_nonneg.mpr (hu k))
  have hsq_le : ‖gramSynthesize r lam‖ ^ 2 ≤ ‖u‖ ^ 2 := by
    have hdiff_sq : 0 ≤ ‖u - gramSynthesize r lam‖ ^ 2 := sq_nonneg _
    linarith
  have hnorm_le : ‖gramSynthesize r lam‖ ≤ ‖u‖ := by
    nlinarith [norm_nonneg (gramSynthesize r lam), norm_nonneg u]
  exact ⟨hsq_le, hnorm_le⟩

/-- **Strict Uniqueness of the Least-Euclidean Edit:**
If a feasible `u` achieves the same squared norm as a KKT-certified `u*`, then `u = u*`. -/
theorem kkt_strict_uniqueness {K : ℕ} {r : Fin K → E} {h lam : Fin K → ℝ}
    (hcert : IsKKTCertificate r h lam) {u : E} (hu : IsFeasible r h u)
    (heq : ‖u‖ ^ 2 = ‖gramSynthesize r lam‖ ^ 2) :
    u = gramSynthesize r lam := by
  have hsurp := kkt_pythagorean_surplus r h lam u hcert.compSlack
  have hsum_nonneg : 0 ≤ ∑ k : Fin K, lam k * (inner ℝ (r k) u - h k) :=
    Finset.sum_nonneg fun k _ => mul_nonneg (hcert.dualNonneg k) (sub_nonneg.mpr (hu k))
  have hdiff_sq_zero : ‖u - gramSynthesize r lam‖ ^ 2 = 0 := by
    nlinarith [sq_nonneg ‖u - gramSynthesize r lam‖]
  have hnorm_zero : ‖u - gramSynthesize r lam‖ = 0 := by
    nlinarith [norm_nonneg (u - gramSynthesize r lam)]
  exact sub_eq_zero.mp (norm_eq_zero.mp hnorm_zero)

/-- **Gram-Metric Invariance:**
Two row families `r : Fin K → E` and `r' : Fin K → E'` with identical Gram matrices share the exact
same KKT certificates and optimal squared norms. -/
theorem kkt_gram_metric_invariance {E' : Type*} [NormedAddCommGroup E'] [InnerProductSpace ℝ E']
    {K : ℕ} (r : Fin K → E) (r' : Fin K → E') (h lam : Fin K → ℝ)
    (hG : gramMatrix r = gramMatrix r') :
    (IsKKTCertificate r h lam ↔ IsKKTCertificate r' h lam) ∧
      ‖gramSynthesize r lam‖ ^ 2 = ‖gramSynthesize r' lam‖ ^ 2 := by
  constructor
  · constructor <;> intro hc
    · exact ⟨hc.dualNonneg, hG ▸ hc.primalFeasible, hG ▸ hc.compSlack⟩
    · exact ⟨hc.dualNonneg, hG.symm ▸ hc.primalFeasible, hG.symm ▸ hc.compSlack⟩
  · rw [norm_sq_gramSynthesize_eq_quad, norm_sq_gramSynthesize_eq_quad, hG]

/-- Any linear isometry `U : E →ₗᵢ[ℝ] E'` preserves Gram matrices, KKT certificates, and optimal
edit norms. -/
theorem kkt_linearIsometry_invariant {E' : Type*} [NormedAddCommGroup E'] [InnerProductSpace ℝ E']
    {K : ℕ} (U : E →ₗᵢ[ℝ] E') (r : Fin K → E) (h lam : Fin K → ℝ) :
    gramMatrix (fun k => U (r k)) = gramMatrix r ∧
      (IsKKTCertificate (fun k => U (r k)) h lam ↔ IsKKTCertificate r h lam) ∧
      ‖gramSynthesize (fun k => U (r k)) lam‖ ^ 2 = ‖gramSynthesize r lam‖ ^ 2 := by
  have hG : gramMatrix (fun k => U (r k)) = gramMatrix r := by
    ext i j
    exact U.inner_map_map (r i) (r j)
  exact ⟨hG, kkt_gram_metric_invariance (fun k => U (r k)) r h lam hG⟩

end FarkasAndGramKKT

/-! ## Section 2: Null-Space Zero-Leakage Feasibility vs. Farkas Conflict Dichotomy -/

section NullSpaceDichotomy

/-- Zero-leakage null-space edit feasibility: an edit `w ∈ ker(K₀)` satisfying `A w ≥ τ`. -/
def NullSpaceFeasible {m p d : ℕ}
    (K₀ : Matrix (Fin m) (Fin d) ℝ) (A : Matrix (Fin p) (Fin d) ℝ) (τ : Fin p → ℝ) : Prop :=
  ∃ w : Fin d → ℝ, K₀.mulVec w = 0 ∧ ∀ j : Fin p, τ j ≤ A.mulVec w j

/-- **Exact Null-Space Farkas Infeasibility Certificate:**
If `lam ≥ 0` and `mu` satisfy `lamᵀ A + muᵀ K₀ = 0` and `lam · τ > 0`, then no zero-leakage edit
`w ∈ ker(K₀)` satisfies `A w ≥ τ`. -/
theorem nullSpace_farkas_infeasible {m p d : ℕ}
    (K₀ : Matrix (Fin m) (Fin d) ℝ) (A : Matrix (Fin p) (Fin d) ℝ) (τ lam : Fin p → ℝ)
    (mu : Fin m → ℝ)
    (hpos : ∀ j : Fin p, 0 ≤ lam j)
    (hker : Matrix.vecMul lam A + Matrix.vecMul mu K₀ = 0)
    (hstrict : 0 < lam ⬝ᵥ τ) :
    ¬ NullSpaceFeasible K₀ A τ := by
  let muPos : Fin m → ℝ := fun i => max (mu i) 0
  let muNeg : Fin m → ℝ := fun i => max (-mu i) 0
  have hmu_split : ∀ i : Fin m, muPos i - muNeg i = mu i := by
    intro i
    dsimp only [muPos, muNeg]
    rcases le_total (mu i) 0 with hle | hge
    · rw [max_eq_right hle, max_eq_left (by linarith)]; ring
    · rw [max_eq_left hge, max_eq_right (by linarith)]; ring
  let G₁ : Matrix (Fin (p + m)) (Fin d) ℝ := Fin.addCases A K₀
  let G : Matrix (Fin (p + m + m)) (Fin d) ℝ := Fin.addCases G₁ (-K₀)
  let b : Fin (p + m + m) → ℝ := Fin.addCases (Fin.addCases (-τ) (0 : Fin m → ℝ)) (0 : Fin m → ℝ)
  let lamFull : Fin (p + m + m) → ℝ := Fin.addCases (Fin.addCases lam muPos) muNeg
  have hlamPos : ∀ i : Fin (p + m + m), 0 ≤ lamFull i := by
    intro i
    refine Fin.addCases ?_ ?_ i
    · intro i₁
      refine Fin.addCases ?_ ?_ i₁
      · intro j; simpa [lamFull] using hpos j
      · intro k; simp [lamFull, muPos]
    · intro k; simp [lamFull, muNeg]
  have hlamKer : Matrix.vecMul lamFull G = 0 := by
    ext j
    simp only [Matrix.vecMul, dotProduct, Pi.zero_apply]
    rw [Fin.sum_univ_add, Fin.sum_univ_add]
    have h1 : (∑ i : Fin p, lamFull (Fin.castAdd m (Fin.castAdd m i)) *
        G (Fin.castAdd m (Fin.castAdd m i)) j) = Matrix.vecMul lam A j := by
      simp [lamFull, G, G₁, Matrix.vecMul, dotProduct]
    have h2 : (∑ i : Fin m, lamFull (Fin.castAdd m (Fin.natAdd p i)) *
        G (Fin.castAdd m (Fin.natAdd p i)) j) = Matrix.vecMul muPos K₀ j := by
      simp [lamFull, G, G₁, Matrix.vecMul, dotProduct]
    have h3 : (∑ i : Fin m, lamFull (Fin.natAdd (p + m) i) *
        G (Fin.natAdd (p + m) i) j) = -(Matrix.vecMul muNeg K₀ j) := by
      simp [lamFull, G, Matrix.vecMul, dotProduct, Finset.sum_neg_distrib]
    rw [h1, h2, h3]
    have hmu : Matrix.vecMul muPos K₀ j + -(Matrix.vecMul muNeg K₀ j) = Matrix.vecMul mu K₀ j := by
      simp only [Matrix.vecMul, dotProduct]
      rw [← sub_eq_add_neg, ← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl fun i _ => by rw [← sub_mul, hmu_split i]
    have hker_j := congrFun hker j
    simp only [Pi.add_apply, Pi.zero_apply] at hker_j
    linarith
  have hlamNeg : lamFull ⬝ᵥ b < 0 := by
    simp only [dotProduct]
    rw [Fin.sum_univ_add, Fin.sum_univ_add]
    have h1 : (∑ i : Fin p, lamFull (Fin.castAdd m (Fin.castAdd m i)) *
        b (Fin.castAdd m (Fin.castAdd m i))) = -(lam ⬝ᵥ τ) := by
      simp [lamFull, b, dotProduct, Finset.sum_neg_distrib]
    have h2 : (∑ i : Fin m, lamFull (Fin.castAdd m (Fin.natAdd p i)) *
        b (Fin.castAdd m (Fin.natAdd p i))) = 0 := by simp [b]
    have h3 : (∑ i : Fin m, lamFull (Fin.natAdd (p + m) i) *
        b (Fin.natAdd (p + m) i)) = 0 := by simp [b]
    rw [h1, h2, h3]
    linarith
  have hno := farkas_rect (p + m + m) d G b lamFull hlamPos hlamKer hlamNeg
  rintro ⟨w, hKw, hAw⟩
  apply hno
  refine ⟨w, fun i => ?_⟩
  refine Fin.addCases ?_ ?_ i
  · intro i₁
    refine Fin.addCases ?_ ?_ i₁
    · intro j
      have hj := hAw j
      have heq : G.mulVec w (Fin.castAdd m (Fin.castAdd m j)) = A.mulVec w j := by
        simp [G, G₁, Matrix.mulVec, dotProduct]
      have hb : b (Fin.castAdd m (Fin.castAdd m j)) = -τ j := by simp [b]
      rw [heq, hb]
      linarith
    · intro k
      have hk := congrFun hKw k
      have heq : G.mulVec w (Fin.castAdd m (Fin.natAdd p k)) = K₀.mulVec w k := by
        simp [G, G₁, Matrix.mulVec, dotProduct]
      have hb : b (Fin.castAdd m (Fin.natAdd p k)) = 0 := by simp [b]
      rw [heq, hb, hk]
      simp
  · intro k
    have hk := congrFun hKw k
    have heq : G.mulVec w (Fin.natAdd (p + m) k) = -(K₀.mulVec w k) := by
      simp [G, Matrix.mulVec, dotProduct, Finset.sum_neg_distrib]
    have hb : b (Fin.natAdd (p + m) k) = 0 := by simp [b]
    rw [heq, hb, hk]
    simp

/-- **Projected Null-Space Farkas Conflict Certificate:**
Given a projector `P` fixing `ker K₀` (`K₀ w = 0 → P w = w`), any nonnegative `lam` satisfying
`lamᵀ (A P) = 0` and `lam · τ > 0` certifies `¬ NullSpaceFeasible K₀ A τ`. -/
theorem projected_nullSpace_farkas_infeasible {m p d : ℕ}
    (K₀ : Matrix (Fin m) (Fin d) ℝ) (A : Matrix (Fin p) (Fin d) ℝ)
    (P : Matrix (Fin d) (Fin d) ℝ) (τ lam : Fin p → ℝ)
    (hPfix : ∀ w : Fin d → ℝ, K₀.mulVec w = 0 → P.mulVec w = w)
    (hpos : ∀ j : Fin p, 0 ≤ lam j)
    (hker : Matrix.vecMul lam (A * P) = 0)
    (hstrict : 0 < lam ⬝ᵥ τ) :
    ¬ NullSpaceFeasible K₀ A τ := by
  have hneg : lam ⬝ᵥ (-τ) < 0 := by
    rw [dotProduct_neg]
    linarith
  have hno := farkas_rect p d (A * P) (-τ) lam hpos hker hneg
  rintro ⟨w, hKw, hAw⟩
  apply hno
  refine ⟨w, fun j => ?_⟩
  rw [← Matrix.mulVec_mulVec, hPfix w hKw, Pi.neg_apply]
  linarith [hAw j]

/-- Convert a coordinate vector `v : Fin d → ℝ` to `EuclideanSpace ℝ (Fin d)`. -/
abbrev toEuclid {d : ℕ} (v : Fin d → ℝ) : EuclideanSpace ℝ (Fin d) :=
  WithLp.toLp 2 v

theorem inner_toEuclid {d : ℕ} (u v : Fin d → ℝ) :
    inner ℝ (toEuclid u) (toEuclid v) = u ⬝ᵥ v := by
  rw [PiLp.inner_apply]
  simp only [RCLike.inner_apply, conj_trivial, dotProduct]
  refine Finset.sum_congr rfl fun i _ => by
    change v i * u i = u i * v i
    ring

/-- **Null-Space KKT Optimal Zero-Leakage Edit:**
Given an orthogonal projector `P` onto `ker K₀` and a KKT certificate `lam` for the projected rows
`r_j = toEuclid ((A * P) j)`, `w* = (A * P)ᵀ *ᵥ lam` lies in `ker K₀`, satisfies `A w* ≥ τ`,
has squared norm `lam ⬝ᵥ τ`, and is the unique minimum-Euclidean-norm zero-leakage edit. -/
theorem nullSpace_kkt_optimal {m p d : ℕ}
    (K₀ : Matrix (Fin m) (Fin d) ℝ) (A : Matrix (Fin p) (Fin d) ℝ)
    (P : Matrix (Fin d) (Fin d) ℝ) (τ lam : Fin p → ℝ)
    (hPsym : P.transpose = P)
    (hK₀P : K₀ * P = 0)
    (hPfix : ∀ w : Fin d → ℝ, K₀.mulVec w = 0 → P.mulVec w = w)
    (hcert : IsKKTCertificate (fun j : Fin p => toEuclid ((A * P) j)) τ lam) :
    let wStar : Fin d → ℝ := Matrix.vecMul lam (A * P)
    K₀.mulVec wStar = 0 ∧
      (∀ j : Fin p, τ j ≤ A.mulVec wStar j) ∧
      ‖toEuclid wStar‖ ^ 2 = lam ⬝ᵥ τ ∧
      (∀ w : Fin d → ℝ, K₀.mulVec w = 0 → (∀ j : Fin p, τ j ≤ A.mulVec w j) →
        ‖toEuclid wStar‖ ^ 2 ≤ ‖toEuclid w‖ ^ 2 ∧
          (‖toEuclid w‖ ^ 2 = ‖toEuclid wStar‖ ^ 2 → w = wStar)) := by
  intro wStar
  let r : Fin p → EuclideanSpace ℝ (Fin d) := fun j => toEuclid ((A * P) j)
  have hw_eq : toEuclid wStar = gramSynthesize r lam := by
    ext i
    simp only [toEuclid, gramSynthesize, r, wStar, WithLp.ofLp_sum, WithLp.ofLp_smul,
      Finset.sum_apply, Pi.smul_apply, smul_eq_mul, Matrix.vecMul, dotProduct]
  have hw_mul : wStar = P.mulVec (Matrix.vecMul lam A) := by
    ext i
    simp only [wStar, Matrix.vecMul, Matrix.mulVec, dotProduct, Matrix.mul_apply]
    have hPsym_i : ∀ k : Fin d, P i k = P k i := fun k => by
      have := congrFun (congrFun hPsym k) i
      simpa [Matrix.transpose_apply] using this
    calc
      ∑ j : Fin p, lam j * ∑ k : Fin d, A j k * P k i
        = ∑ j : Fin p, ∑ k : Fin d, lam j * (A j k * P k i) := by
          refine Finset.sum_congr rfl fun j _ => Finset.mul_sum _ _ _
      _ = ∑ k : Fin d, ∑ j : Fin p, lam j * (A j k * P k i) := Finset.sum_comm
      _ = ∑ k : Fin d, P i k * ∑ j : Fin p, lam j * A j k := by
          refine Finset.sum_congr rfl fun k _ => ?_
          rw [Finset.mul_sum]
          refine Finset.sum_congr rfl fun j _ => by rw [hPsym_i k]; ring
  have hK₀wStar : K₀.mulVec wStar = 0 := by
    rw [hw_mul, Matrix.mulVec_mulVec, hK₀P, Matrix.zero_mulVec]
  have hopt := kkt_global_optimality hcert
  have hAwStar : ∀ j : Fin p, τ j ≤ A.mulVec wStar j := by
    intro j
    have hj := hopt.1 j
    rw [← hw_eq, inner_toEuclid] at hj
    have hrow : (A * P) j ⬝ᵥ wStar = A.mulVec wStar j := by
      have h1 : (A * P).mulVec wStar j = (A * P) j ⬝ᵥ wStar := rfl
      rw [← h1, ← Matrix.mulVec_mulVec, hPfix wStar hK₀wStar]
    rwa [hrow] at hj
  have hval : ‖toEuclid wStar‖ ^ 2 = lam ⬝ᵥ τ := by
    rw [hw_eq]
    exact (kkt_value_identity r τ lam hcert.compSlack).1
  refine ⟨hK₀wStar, hAwStar, hval, ?_⟩
  intro w hKw hAw
  have hfeas_w : IsFeasible r τ (toEuclid w) := by
    intro j
    rw [inner_toEuclid]
    have h1 : (A * P) j ⬝ᵥ w = (A * P).mulVec w j := rfl
    rw [h1, ← Matrix.mulVec_mulVec, hPfix w hKw]
    exact hAw j
  have hle : ‖toEuclid wStar‖ ^ 2 ≤ ‖toEuclid w‖ ^ 2 := by
    rw [hw_eq]
    exact (hopt.2 (toEuclid w) hfeas_w).1
  refine ⟨hle, ?_⟩
  intro heq
  have heuclid : toEuclid w = gramSynthesize r lam :=
    kkt_strict_uniqueness hcert hfeas_w (hw_eq ▸ heq)
  rw [← hw_eq] at heuclid
  exact WithLp.toLp_injective 2 heuclid

/-- **Mutual Exclusivity of Projected KKT Certificates and Farkas Conflict Rays:**
A projected-null-space KKT certificate and a Farkas conflict ray can never coexist. -/
theorem nullSpace_kkt_vs_farkas_exclusive {m p d : ℕ}
    (K₀ : Matrix (Fin m) (Fin d) ℝ) (A : Matrix (Fin p) (Fin d) ℝ)
    (P : Matrix (Fin d) (Fin d) ℝ) (τ lam_kkt lam_farkas : Fin p → ℝ)
    (hPsym : P.transpose = P)
    (hK₀P : K₀ * P = 0)
    (hPfix : ∀ w : Fin d → ℝ, K₀.mulVec w = 0 → P.mulVec w = w)
    (hcert : IsKKTCertificate (fun j : Fin p => toEuclid ((A * P) j)) τ lam_kkt)
    (hpos : ∀ j : Fin p, 0 ≤ lam_farkas j)
    (hker : Matrix.vecMul lam_farkas (A * P) = 0)
    (hstrict : 0 < lam_farkas ⬝ᵥ τ) :
    False := by
  have hopt := nullSpace_kkt_optimal K₀ A P τ lam_kkt hPsym hK₀P hPfix hcert
  have hfeas : NullSpaceFeasible K₀ A τ := ⟨Matrix.vecMul lam_kkt (A * P), hopt.1, hopt.2.1⟩
  exact projected_nullSpace_farkas_infeasible K₀ A P τ lam_farkas hPfix hpos hker hstrict hfeas

/-- **Quantitative Minimum Preservation-Sacrifice Lower Bound:**
Whenever `(lam, mu)` is a Farkas conflict certificate (`lam ≥ 0`, `lamᵀ A + muᵀ K₀ = 0`), any
relaxed edit `w` meeting all target margins (`∀ j, τ j ≤ A.mulVec w j`) must incur preservation
leakage `‖K₀ w‖₂ ≥ (lam ⬝ᵥ τ) / ‖mu‖₂`. -/
theorem alphaEditPlus_preservation_sacrifice_lower_bound {m p d : ℕ}
    (K₀ : Matrix (Fin m) (Fin d) ℝ) (A : Matrix (Fin p) (Fin d) ℝ)
    (τ lam : Fin p → ℝ) (mu : Fin m → ℝ) (w : Fin d → ℝ)
    (hpos : ∀ j : Fin p, 0 ≤ lam j)
    (hker : Matrix.vecMul lam A + Matrix.vecMul mu K₀ = 0)
    (hfeas : ∀ j : Fin p, τ j ≤ A.mulVec w j) :
    lam ⬝ᵥ τ ≤ -(mu ⬝ᵥ K₀.mulVec w) ∧
      lam ⬝ᵥ τ ≤
        Real.sqrt (∑ i : Fin m, (mu i) ^ 2) * Real.sqrt (∑ i : Fin m, (K₀.mulVec w i) ^ 2) ∧
      (0 < lam ⬝ᵥ τ →
        0 < Real.sqrt (∑ i : Fin m, (mu i) ^ 2) ∧
          (lam ⬝ᵥ τ) / Real.sqrt (∑ i : Fin m, (mu i) ^ 2) ≤
            Real.sqrt (∑ i : Fin m, (K₀.mulVec w i) ^ 2)) := by
  have h1 : lam ⬝ᵥ τ ≤ lam ⬝ᵥ A.mulVec w := by
    simp only [dotProduct]
    exact Finset.sum_le_sum fun j _ => mul_le_mul_of_nonneg_left (hfeas j) (hpos j)
  have h2 : lam ⬝ᵥ A.mulVec w + mu ⬝ᵥ K₀.mulVec w = 0 := by
    rw [Matrix.dotProduct_mulVec, Matrix.dotProduct_mulVec, ← add_dotProduct, hker, zero_dotProduct]
  have hneg_le : lam ⬝ᵥ τ ≤ -(mu ⬝ᵥ K₀.mulVec w) := by linarith
  have hcs_sq : (mu ⬝ᵥ K₀.mulVec w) ^ 2 ≤
      (∑ i : Fin m, (mu i) ^ 2) * (∑ i : Fin m, (K₀.mulVec w i) ^ 2) := by
    simpa [dotProduct] using
      Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (Fin m)) mu (K₀.mulVec w)
  have hcs : |mu ⬝ᵥ K₀.mulVec w| ≤
      Real.sqrt (∑ i : Fin m, (mu i) ^ 2) * Real.sqrt (∑ i : Fin m, (K₀.mulVec w i) ^ 2) := by
    rw [← Real.sqrt_mul (Finset.sum_nonneg fun _ _ => sq_nonneg _)]
    rw [← Real.sqrt_sq_eq_abs]
    exact Real.sqrt_le_sqrt hcs_sq
  have hL2 : lam ⬝ᵥ τ ≤
      Real.sqrt (∑ i : Fin m, (mu i) ^ 2) * Real.sqrt (∑ i : Fin m, (K₀.mulVec w i) ^ 2) :=
    le_trans hneg_le (le_trans (neg_le_abs _) hcs)
  refine ⟨hneg_le, hL2, ?_⟩
  intro hstrict
  have hmu_pos : 0 < Real.sqrt (∑ i : Fin m, (mu i) ^ 2) := by
    by_contra hnot
    have hzero : Real.sqrt (∑ i : Fin m, (mu i) ^ 2) = 0 :=
      le_antisymm (le_of_not_gt hnot) (Real.sqrt_nonneg _)
    rw [hzero, zero_mul] at hL2
    linarith
  refine ⟨hmu_pos, ?_⟩
  rw [div_le_iff₀ hmu_pos]
  linarith

end NullSpaceDichotomy

/-! ## Section 3: Truncated-SVD Leakage Bounds -/

section TruncatedSVDLeakage

variable {E F : Type*}
  [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [NormedAddCommGroup F] [InnerProductSpace ℝ F]

/-- Squared norm of a linear combination of orthonormal vectors equals the sum of squared
coefficients. -/
theorem orthonormal_sum_norm_sq {ι : Type*} {u : ι → F} (hu : Orthonormal ℝ u)
    (S : Finset ι) (c : ι → ℝ) :
    ‖∑ i ∈ S, c i • u i‖ ^ 2 = ∑ i ∈ S, (c i) ^ 2 := by
  classical
  rw [← real_inner_self_eq_norm_sq, sum_inner]
  refine Finset.sum_congr rfl fun i hi => ?_
  rw [inner_sum]
  have hterm : ∀ j ∈ S, inner ℝ (c i • u i) (c j • u j) = if i = j then (c i) ^ 2 else 0 := by
    intro j _
    rw [real_inner_smul_left, real_inner_smul_right, orthonormal_iff_ite.mp hu i j]
    split_ifs with hij
    · subst hij; ring
    · simp
  rw [Finset.sum_congr rfl hterm, Finset.sum_ite_eq S i]
  simp [hi]

/-- Bessel's inequality for any finite subset of an orthonormal family. -/
theorem orthonormal_bessel_le {ι : Type*} {v : ι → E} (hv : Orthonormal ℝ v)
    (S : Finset ι) (w : E) :
    ∑ i ∈ S, (inner ℝ (v i) w) ^ 2 ≤ ‖w‖ ^ 2 := by
  let p : E := ∑ i ∈ S, (inner ℝ (v i) w) • v i
  have hp_sq : ‖p‖ ^ 2 = ∑ i ∈ S, (inner ℝ (v i) w) ^ 2 :=
    orthonormal_sum_norm_sq hv S (fun i => inner ℝ (v i) w)
  have hinner_wp : inner ℝ w p = ∑ i ∈ S, (inner ℝ (v i) w) ^ 2 := by
    unfold p
    rw [inner_sum]
    refine Finset.sum_congr rfl fun i _ => by
      rw [real_inner_smul_right, real_inner_comm]
      ring
  have hsub : 0 ≤ ‖w - p‖ ^ 2 := sq_nonneg _
  rw [norm_sub_sq_real, hinner_wp, hp_sq] at hsub
  linarith

/-- SVD linear operator `K₀ᵀ w = ∑ i, (σ_i ⟨v_i, w⟩) u_i`. -/
noncomputable def svdOp {r : ℕ} (v : Fin r → E) (u : Fin r → F) (σ : Fin r → ℝ) (w : E) : F :=
  ∑ i : Fin r, (σ i * inner ℝ (v i) w) • u i

/-- Orthogonal projection `P̃_S w = ∑_{i ∈ S} ⟨v_i, w⟩ v_i` onto the truncated-SVD subspace `S`. -/
noncomputable def truncProj {r : ℕ} (v : Fin r → E) (S : Finset (Fin r)) (w : E) : E :=
  ∑ i ∈ S, (inner ℝ (v i) w) • v i

/-- Exact action of `svdOp` after `truncProj S`: only singular modes `i ∈ S` survive. -/
theorem svdOp_truncProj_eq {r : ℕ} {v : Fin r → E} (hv : Orthonormal ℝ v)
    (u : Fin r → F) (σ : Fin r → ℝ) (S : Finset (Fin r)) (w : E) :
    svdOp v u σ (truncProj v S w) = ∑ i ∈ S, (σ i * inner ℝ (v i) w) • u i := by
  unfold svdOp truncProj
  have hcoeff : ∀ i : Fin r,
      inner ℝ (v i) (∑ j ∈ S, (inner ℝ (v j) w) • v j) = if i ∈ S then inner ℝ (v i) w else 0 := by
    intro i
    rw [inner_sum]
    have hterm : ∀ j ∈ S,
        inner ℝ (v i) ((inner ℝ (v j) w) • v j) = if i = j then inner ℝ (v i) w else 0 := by
      intro j _
      rw [real_inner_smul_right, orthonormal_iff_ite.mp hv i j]
      split_ifs with hij
      · subst hij; simp
      · simp
    rw [Finset.sum_congr rfl hterm, Finset.sum_ite_eq S i]
  calc
    ∑ i : Fin r, (σ i * inner ℝ (v i) (∑ j ∈ S, (inner ℝ (v j) w) • v j)) • u i
      = ∑ i : Fin r, (if i ∈ S then (σ i * inner ℝ (v i) w) • u i else 0) := by
          refine Finset.sum_congr rfl fun i _ => ?_
          rw [hcoeff i]
          split_ifs <;> simp
    _ = ∑ i ∈ S, (σ i * inner ℝ (v i) w) • u i := by
          rw [Finset.sum_ite_mem, Finset.univ_inter]

/-- **Sharp Truncated-SVD Leakage Bound:**
If `S` keeps singular modes with `0 ≤ σ i ≤ σ_cut`, then `‖K₀ᵀ (P̃_S Δw)‖ ≤ σ_cut ‖Δw‖`. -/
theorem truncated_svd_leakage_bound {r : ℕ}
    (v : Fin r → E) (u : Fin r → F) (σ : Fin r → ℝ) (σ_cut : ℝ)
    (hv : Orthonormal ℝ v) (hu : Orthonormal ℝ u)
    (hσ : ∀ i : Fin r, 0 ≤ σ i) (hcut : 0 ≤ σ_cut)
    (S : Finset (Fin r)) (hS : ∀ i ∈ S, σ i ≤ σ_cut) (w : E) :
    ‖svdOp v u σ (truncProj v S w)‖ ≤ σ_cut * ‖w‖ := by
  rw [svdOp_truncProj_eq hv u σ S w]
  have hsq : ‖∑ i ∈ S, (σ i * inner ℝ (v i) w) • u i‖ ^ 2 ≤ (σ_cut * ‖w‖) ^ 2 := by
    rw [orthonormal_sum_norm_sq hu S (fun i => σ i * inner ℝ (v i) w)]
    calc
      ∑ i ∈ S, (σ i * inner ℝ (v i) w) ^ 2
        ≤ ∑ i ∈ S, σ_cut ^ 2 * (inner ℝ (v i) w) ^ 2 := by
          refine Finset.sum_le_sum fun i hi => ?_
          rw [mul_pow]
          have hσsq : (σ i) ^ 2 ≤ σ_cut ^ 2 := by nlinarith [hσ i, hS i hi, hcut]
          exact mul_le_mul_of_nonneg_right hσsq (sq_nonneg _)
      _ = σ_cut ^ 2 * ∑ i ∈ S, (inner ℝ (v i) w) ^ 2 := by rw [← Finset.mul_sum]
      _ ≤ σ_cut ^ 2 * ‖w‖ ^ 2 :=
          mul_le_mul_of_nonneg_left (orthonormal_bessel_le hv S w) (sq_nonneg _)
      _ = (σ_cut * ‖w‖) ^ 2 := by ring
  nlinarith [norm_nonneg (∑ i ∈ S, (σ i * inner ℝ (v i) w) • u i),
    mul_nonneg hcut (norm_nonneg w)]

/-- **Tightness of the Truncated-SVD Leakage Bound:**
Whenever a retained mode `i₀ ∈ S` attains `σ i₀ = σ_cut`, the unit singular vector `w = v i₀`
attains exact equality `‖K₀ᵀ (P̃_S (v i₀))‖ = σ_cut * ‖v i₀‖ = σ_cut`. -/
theorem truncated_svd_leakage_tight {r : ℕ}
    (v : Fin r → E) (u : Fin r → F) (σ : Fin r → ℝ) (σ_cut : ℝ)
    (hv : Orthonormal ℝ v) (hu : Orthonormal ℝ u) (hcut : 0 ≤ σ_cut)
    (S : Finset (Fin r)) {i₀ : Fin r} (hi₀ : i₀ ∈ S) (hσ₀ : σ i₀ = σ_cut) :
    ‖svdOp v u σ (truncProj v S (v i₀))‖ = σ_cut * ‖v i₀‖ ∧
      ‖svdOp v u σ (truncProj v S (v i₀))‖ = σ_cut := by
  have hval : ‖svdOp v u σ (truncProj v S (v i₀))‖ = σ_cut := by
    rw [svdOp_truncProj_eq hv u σ S (v i₀)]
    have hterm : ∀ i ∈ S, (σ i * inner ℝ (v i) (v i₀)) • u i = if i = i₀ then σ_cut • u i₀ else 0 := by
      intro i _
      rw [orthonormal_iff_ite.mp hv i i₀]
      split_ifs with h
      · subst h; simp [hσ₀]
      · simp
    rw [Finset.sum_congr rfl hterm, Finset.sum_ite_eq' S i₀]
    simp only [hi₀, ↓reduceIte, norm_smul, Real.norm_of_nonneg hcut, hu.1 i₀, mul_one]
  exact ⟨by rw [hval, hv.1 i₀, mul_one], hval⟩

/-- **Sequential `T`-Edit Cumulative Leakage Bound:**
Over `T` sequential truncated-SVD edits `Δw : Fin T → E`, cumulative leakage is bounded by
`σ_cut * ∑_t ‖Δw t‖`. -/
theorem truncated_svd_sequential_leakage_bound {r T : ℕ}
    (v : Fin r → E) (u : Fin r → F) (σ : Fin r → ℝ) (σ_cut : ℝ)
    (hv : Orthonormal ℝ v) (hu : Orthonormal ℝ u)
    (hσ : ∀ i : Fin r, 0 ≤ σ i) (hcut : 0 ≤ σ_cut)
    (S : Finset (Fin r)) (hS : ∀ i ∈ S, σ i ≤ σ_cut)
    (Δw : Fin T → E) :
    ‖∑ t : Fin T, svdOp v u σ (truncProj v S (Δw t))‖ ≤ σ_cut * ∑ t : Fin T, ‖Δw t‖ := by
  calc
    ‖∑ t : Fin T, svdOp v u σ (truncProj v S (Δw t))‖
      ≤ ∑ t : Fin T, ‖svdOp v u σ (truncProj v S (Δw t))‖ := norm_sum_le _ _
    _ ≤ ∑ t : Fin T, σ_cut * ‖Δw t‖ :=
        Finset.sum_le_sum fun t _ => truncated_svd_leakage_bound v u σ σ_cut hv hu hσ hcut S hS (Δw t)
    _ = σ_cut * ∑ t : Fin T, ‖Δw t‖ := by rw [← Finset.mul_sum]

end TruncatedSVDLeakage

/-! ## Section 4: 1-Step SGD Retention, IVT Absorption, Gauge Sensitivity & Trajectory Stability -/

section SGDRetentionAndKinematics

/-- Gated unit write `(act ⟨w, x⟩ * ⟨u, x⟩) • d`. -/
noncomputable def gluWrite {U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    (act : ℝ → ℝ) (w u : U) (d : D) (x : U) : D :=
  (act (inner ℝ w x) * inner ℝ u x) • d

/-- Discrete configuration-change event value `F_t(b'_t, z'_t) - F_t(b_t, z'_t)`. -/
def term2 {Z B : Type*} [AddCommGroup Z] (F : ℕ → B → Z → Z) (b b' : ℕ → B) (z' : ℕ → Z)
    (t : ℕ) : Z :=
  F t (b' t) (z' t) - F t (b t) (z' t)

/-- Smooth state propagation within the base configuration `F_t(b_t, z'_t) - F_t(b_t, z_t)`. -/
def term3 {Z B : Type*} [AddCommGroup Z] (F : ℕ → B → Z → Z) (b : ℕ → B) (z z' : ℕ → Z)
    (t : ℕ) : Z :=
  F t (b t) (z' t) - F t (b t) (z t)

/-- Binary threshold label `decide (θ ≤ exc t)`. -/
noncomputable def b2Label (exc : ℕ → ℝ) (θ : ℝ) (t : ℕ) : Bool :=
  letI := Classical.propDecidable (θ ≤ exc t)
  decide (θ ≤ exc t)

/-- Constancy of binary threshold label on the half-open window `[lo, hi)`. -/
def NoEventOnWindow (exc : ℕ → ℝ) (θ : ℝ) (lo hi : ℕ) : Prop :=
  ∀ i j, lo ≤ i → i < hi → lo ≤ j → j < hi → b2Label exc θ i = b2Label exc θ j

theorem norm_sub_le_pow_of_constant_config {Z B : Type*} [SeminormedAddCommGroup Z]
    (F : ℕ → B → Z → Z) (b b' : ℕ → B) (z z' : ℕ → Z) (L : ℝ) (T : ℕ)
    (hL : 0 ≤ L)
    (hz : ∀ t < T, z (t + 1) = F t (b t) (z t))
    (hz' : ∀ t < T, z' (t + 1) = F t (b' t) (z' t))
    (hcfg : ∀ t < T, b' t = b t)
    (hFlip : ∀ t < T, ∀ u v : Z, ‖F t (b t) u - F t (b t) v‖ ≤ L * ‖u - v‖) :
    ∀ t ≤ T, ‖z' t - z t‖ ≤ L ^ t * ‖z' 0 - z 0‖ := by
  intro t
  induction t with
  | zero => intro _; simp
  | succ t ih =>
    intro ht
    have hlt : t < T := Nat.lt_of_succ_le ht
    rw [hz' t hlt, hz t hlt, hcfg t hlt]
    calc
      ‖F t (b t) (z' t) - F t (b t) (z t)‖
        ≤ L * ‖z' t - z t‖ := hFlip t hlt (z' t) (z t)
      _ ≤ L * (L ^ t * ‖z' 0 - z 0‖) := mul_le_mul_of_nonneg_left (ih (Nat.le_of_lt hlt)) hL
      _ = L ^ (t + 1) * ‖z' 0 - z 0‖ := by rw [pow_succ']; ring

theorem no_basin_flip_of_lipschitz_clearance {Z B : Type*} [SeminormedAddCommGroup Z]
    (F : ℕ → B → Z → Z) (b b' : ℕ → B) (z z' : ℕ → Z)
    (m : Z → ℝ) (L K θ : ℝ) (T : ℕ)
    (hL : 0 ≤ L) (hK : 0 ≤ K)
    (hz : ∀ t < T, z (t + 1) = F t (b t) (z t))
    (hz' : ∀ t < T, z' (t + 1) = F t (b' t) (z' t))
    (hcfg : ∀ t < T, b' t = b t)
    (hFlip : ∀ t < T, ∀ u v : Z, ‖F t (b t) u - F t (b t) v‖ ≤ L * ‖u - v‖)
    (hmlip : ∀ u v : Z, |m u - m v| ≤ K * ‖u - v‖)
    (hclear : ∀ t ≤ T, K * L ^ t * ‖z' 0 - z 0‖ < |m (z t) - θ|) :
    ∀ t ≤ T, (θ ≤ m (z' t) ↔ θ ≤ m (z t)) := by
  intro t ht
  have hnorm := norm_sub_le_pow_of_constant_config F b b' z z' L T hL hz hz' hcfg hFlip t ht
  have hmdiff : |m (z' t) - m (z t)| < |m (z t) - θ| := by
    calc
      |m (z' t) - m (z t)| ≤ K * ‖z' t - z t‖ := hmlip (z' t) (z t)
      _ ≤ K * (L ^ t * ‖z' 0 - z 0‖) := mul_le_mul_of_nonneg_left hnorm hK
      _ = K * L ^ t * ‖z' 0 - z 0‖ := by ring
      _ < |m (z t) - θ| := hclear t ht
  rcases le_or_gt θ (m (z t)) with hge | hlt
  · have habs : |m (z t) - θ| = m (z t) - θ := abs_of_nonneg (by linarith)
    rw [habs, abs_lt] at hmdiff
    exact ⟨fun _ => hge, fun _ => by linarith⟩
  · have habs : |m (z t) - θ| = θ - m (z t) := by rw [abs_of_neg (by linarith)]; ring
    rw [habs, abs_lt] at hmdiff
    have hlt' : m (z' t) < θ := by linarith
    exact ⟨fun h => absurd h (not_le_of_gt hlt'), fun h => absurd h (not_le_of_gt hlt)⟩

theorem no_event_window_of_lipschitz_clearance {Z B : Type*} [SeminormedAddCommGroup Z]
    (F : ℕ → B → Z → Z) (b b' : ℕ → B) (z z' : ℕ → Z)
    (m : Z → ℝ) (L K θ : ℝ) (T : ℕ)
    (hL : 0 ≤ L) (hK : 0 ≤ K)
    (hz : ∀ t < T, z (t + 1) = F t (b t) (z t))
    (hz' : ∀ t < T, z' (t + 1) = F t (b' t) (z' t))
    (hcfg : ∀ t < T, b' t = b t)
    (hFlip : ∀ t < T, ∀ u v : Z, ‖F t (b t) u - F t (b t) v‖ ≤ L * ‖u - v‖)
    (hmlip : ∀ u v : Z, |m u - m v| ≤ K * ‖u - v‖)
    (hclear : ∀ t ≤ T, K * L ^ t * ‖z' 0 - z 0‖ < |m (z t) - θ|)
    (hbase : NoEventOnWindow (fun t => m (z t)) θ 0 (T + 1)) :
    NoEventOnWindow (fun t => m (z' t)) θ 0 (T + 1) := by
  have hiff := no_basin_flip_of_lipschitz_clearance F b b' z z' m L K θ T hL hK hz hz' hcfg hFlip
    hmlip hclear
  intro i j _ hi _ hj
  classical
  have hi' : i ≤ T := by omega
  have hj' : j ≤ T := by omega
  have hbase_ij := hbase i j (Nat.zero_le i) hi (Nat.zero_le j) hj
  unfold b2Label at hbase_ij ⊢
  simp only [decide_eq_decide] at hbase_ij ⊢
  exact (hiff i hi').trans (hbase_ij.trans (hiff j hj').symm)

/-- **1-Step Rank-1 SGD Output-Margin Change:**
Under `W' = W - η (g xᵀ)`, the margin change along `(v_out, k_target)` equals
`-η (v_out · g) (x · k_target)`. -/
theorem sgd_one_step_margin_change {d_out d_in : ℕ}
    (W : Matrix (Fin d_out) (Fin d_in) ℝ)
    (g v_out : Fin d_out → ℝ) (x k_target : Fin d_in → ℝ) (η : ℝ) :
    v_out ⬝ᵥ ((W - η • Matrix.vecMulVec g x).mulVec k_target) - v_out ⬝ᵥ (W.mulVec k_target) =
      -(η * (v_out ⬝ᵥ g) * (x ⬝ᵥ k_target)) := by
  rw [Matrix.sub_mulVec, Matrix.smul_mulVec, dotProduct_sub, dotProduct_smul, smul_eq_mul]
  have houter : v_out ⬝ᵥ (Matrix.vecMulVec g x).mulVec k_target =
      (v_out ⬝ᵥ g) * (x ⬝ᵥ k_target) := by
    simp only [Matrix.mulVec, Matrix.vecMulVec_apply, dotProduct]
    calc
      ∑ i : Fin d_out, v_out i * ∑ j : Fin d_in, g i * x j * k_target j
        = ∑ i : Fin d_out, (v_out i * g i) * ∑ j : Fin d_in, x j * k_target j := by
          refine Finset.sum_congr rfl fun i _ => ?_
          rw [Finset.mul_sum, Finset.mul_sum]
          refine Finset.sum_congr rfl fun j _ => by ring
      _ = (∑ i : Fin d_out, v_out i * g i) * ∑ j : Fin d_in, x j * k_target j := by
          rw [← Finset.sum_mul]
  rw [houter]
  ring

/-- **1-Step SGD Frobenius Edit-Overlap Identity:**
`tr(ΔWᵀ (-η g xᵀ)) = -η (g · (ΔW x))`. -/
theorem sgd_edit_frobenius_overlap {d_out d_in : ℕ}
    (ΔW : Matrix (Fin d_out) (Fin d_in) ℝ)
    (g : Fin d_out → ℝ) (x : Fin d_in → ℝ) (η : ℝ) :
    (ΔW.transpose * (-(η • Matrix.vecMulVec g x))).trace = -(η * (g ⬝ᵥ ΔW.mulVec x)) := by
  simp only [Matrix.trace, Matrix.diag_apply, Matrix.mul_apply, Matrix.transpose_apply,
    Matrix.neg_apply, Matrix.smul_apply, Matrix.vecMulVec_apply, smul_eq_mul,
    Matrix.mulVec, dotProduct]
  calc
    ∑ j : Fin d_in, ∑ i : Fin d_out, ΔW i j * -(η * (g i * x j))
      = ∑ i : Fin d_out, ∑ j : Fin d_in, -(η * (g i * (ΔW i j * x j))) := by
        rw [Finset.sum_comm]
        refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring
    _ = -(η * ∑ i : Fin d_out, g i * ∑ j : Fin d_in, ΔW i j * x j) := by
        rw [Finset.mul_sum, ← Finset.sum_neg_distrib]
        refine Finset.sum_congr rfl fun i _ => ?_
        rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_neg_distrib]

/-- **Exact Gram-Orthogonality Retention Characterization (Rank-1 Edit):**
For `ΔW = d_edit k_editᵀ` and `η ≠ 0`, Frobenius overlap with `-η g xᵀ` vanishes iff
`d_edit · g = 0 ∨ k_edit · x = 0`. -/
theorem sgd_rank1_zero_overlap_iff {d_out d_in : ℕ}
    (d_edit g : Fin d_out → ℝ) (k_edit x : Fin d_in → ℝ) {η : ℝ} (hη : η ≠ 0) :
    ((Matrix.vecMulVec d_edit k_edit).transpose * (-(η • Matrix.vecMulVec g x))).trace = 0 ↔
      d_edit ⬝ᵥ g = 0 ∨ k_edit ⬝ᵥ x = 0 := by
  rw [sgd_edit_frobenius_overlap]
  have hprod : g ⬝ᵥ (Matrix.vecMulVec d_edit k_edit).mulVec x =
      (d_edit ⬝ᵥ g) * (k_edit ⬝ᵥ x) := by
    simp only [Matrix.mulVec, Matrix.vecMulVec_apply, dotProduct]
    calc
      ∑ i : Fin d_out, g i * ∑ j : Fin d_in, d_edit i * k_edit j * x j
        = ∑ i : Fin d_out, (d_edit i * g i) * ∑ j : Fin d_in, k_edit j * x j := by
          refine Finset.sum_congr rfl fun i _ => ?_
          rw [Finset.mul_sum, Finset.mul_sum]
          refine Finset.sum_congr rfl fun j _ => by ring
      _ = (∑ i : Fin d_out, d_edit i * g i) * ∑ j : Fin d_in, k_edit j * x j := by
          rw [← Finset.sum_mul]
  rw [hprod, neg_eq_zero, mul_eq_zero, mul_eq_zero]
  simp [hη]

/-- **IVT Interior Absorption Equilibrium:**
If continuous `D` satisfies `D 0 > 0` and `D g_edit < 0`, then `∃ g* ∈ (0, g_edit), D g* = 0`. -/
theorem absorption_equilibrium_exists (D : ℝ → ℝ) (g_edit : ℝ)
    (hg : 0 < g_edit)
    (hcont : ContinuousOn D (Set.Icc 0 g_edit))
    (h0 : 0 < D 0) (h1 : D g_edit < 0) :
    ∃ g_star ∈ Set.Ioo 0 g_edit, D g_star = 0 := by
  have hmem : (0 : ℝ) ∈ Set.Icc (D g_edit) (D 0) := ⟨le_of_lt h1, le_of_lt h0⟩
  have hivt := intermediate_value_Icc' (le_of_lt hg) hcont hmem
  rcases hivt with ⟨g_star, hg_icc, hDg⟩
  have hpos : 0 < g_star := by
    rcases eq_or_lt_of_le hg_icc.1 with hzero | hlt
    · rw [← hzero] at hDg; linarith
    · exact hlt
  have hlt_edit : g_star < g_edit := by
    rcases eq_or_lt_of_le hg_icc.2 with heq | hlt
    · rw [heq] at hDg; linarith
    · exact hlt
  exact ⟨g_star, ⟨hpos, hlt_edit⟩, hDg⟩

/-- **Uniqueness & Strict Monotone Contraction of Small-Step Projected SGD to `g*`:** -/
theorem absorption_equilibrium_unique_and_attracting (D : ℝ → ℝ) (g_edit L_D η : ℝ)
    (hg : 0 < g_edit) (hη : 0 < η) (hstep : η * L_D < 1)
    (hcont : ContinuousOn D (Set.Icc 0 g_edit))
    (hanti : StrictAntiOn D (Set.Icc 0 g_edit))
    (hlip : ∀ a ∈ Set.Icc 0 g_edit, ∀ b ∈ Set.Icc 0 g_edit, |D a - D b| ≤ L_D * |a - b|)
    (h0 : 0 < D 0) (h1 : D g_edit < 0) :
    ∃ g_star ∈ Set.Ioo 0 g_edit,
      D g_star = 0 ∧
      (∀ g ∈ Set.Icc 0 g_edit, D g = 0 → g = g_star) ∧
      (∀ g ∈ Set.Icc 0 g_edit,
        g + η * D g ∈ Set.Icc 0 g_edit ∧
          (g ≠ g_star → |g + η * D g - g_star| < |g - g_star|)) := by
  rcases absorption_equilibrium_exists D g_edit hg hcont h0 h1 with ⟨g_star, hg_ioo, hDg⟩
  have hg_icc : g_star ∈ Set.Icc 0 g_edit := ⟨le_of_lt hg_ioo.1, le_of_lt hg_ioo.2⟩
  refine ⟨g_star, hg_ioo, hDg, ?_, ?_⟩
  · intro g hg_mem hD0
    rcases lt_trichotomy g g_star with hlt | heq | hgt
    · have := hanti hg_mem hg_icc hlt; linarith
    · exact heq
    · have := hanti hg_icc hg_mem hgt; linarith
  · intro g hg_mem
    rcases lt_trichotomy g g_star with hlt | rfl | hgt
    · have hDpos : 0 < D g := by
        have := hanti hg_mem hg_icc hlt; linarith
      have hlip_g := hlip g hg_mem g_star hg_icc
      rw [hDg, sub_zero, abs_of_pos hDpos, abs_of_neg (sub_neg.mpr hlt)] at hlip_g
      have hS_gt : g < g + η * D g := by nlinarith
      have hS_lt : g + η * D g < g_star := by nlinarith
      refine ⟨⟨by linarith [hg_mem.1], by linarith [hg_ioo.2]⟩, fun _ => ?_⟩
      rw [abs_of_neg (by linarith), abs_of_neg (by linarith)]
      linarith
    · refine ⟨by simpa [hDg] using hg_icc, fun hne => absurd rfl hne⟩
    · have hDneg : D g < 0 := by
        have := hanti hg_icc hg_mem hgt; linarith
      have hlip_g := hlip g hg_mem g_star hg_icc
      rw [hDg, sub_zero, abs_of_neg hDneg, abs_of_pos (sub_pos.mpr hgt)] at hlip_g
      have hS_lt : g + η * D g < g := by nlinarith
      have hS_gt : g_star < g + η * D g := by nlinarith
      refine ⟨⟨by linarith [hg_ioo.1], by linarith [hg_mem.2]⟩, fun _ => ?_⟩
      rw [abs_of_pos (by linarith), abs_of_pos (by linarith)]
      linarith

/-- **Bare-SGD `c²` / `c⁻²` Gauge Sensitivity vs. Gated-Unit Gauge Invariance:** -/
theorem bare_sgd_gauge_sensitivity_vs_gram_invariance
    {U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    (act : ℝ → ℝ) (w u x : U) (d Δd g_out : D) (c η ax ax' r_val : ℝ) (hc : c ≠ 0) :
    gluWrite act w (c • u) (c⁻¹ • d) x = gluWrite act w u d x ∧
      (c * ax) * ((c⁻¹ * ax') * r_val) = ax * (ax' * r_val) ∧
      ‖c • u‖ * ‖c⁻¹ • Δd‖ = ‖u‖ * ‖Δd‖ ∧
      ‖c⁻¹ • Δd‖ ^ 2 = (c ^ 2)⁻¹ * ‖Δd‖ ^ 2 ∧
      (c * ax') • (-η • ((c * ax) • g_out)) = (c ^ 2) • (ax' • (-η • (ax • g_out))) := by
  have hc' : ‖c‖ ≠ 0 := norm_ne_zero_iff.mpr hc
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · unfold gluWrite
    rw [real_inner_smul_left, smul_smul]
    congr 1
    field_simp
  · field_simp
  · rw [norm_smul, norm_smul, norm_inv, mul_mul_mul_comm, mul_inv_cancel₀ hc', one_mul]
  · rw [norm_smul, Real.norm_eq_abs, abs_inv, mul_pow, inv_pow, sq_abs]
  · simp only [smul_smul]
    congr 1
    ring

/-- **Earliest Trajectory Divergence Is Pure `term2`:**
Under a shared update rule `F` and shared initialization `z' 0 = z 0`, any divergence `z' T ≠ z T`
localizes to an earliest step `t < T` with `term3 = 0`, `b' t ≠ b t`, and
`z' (t + 1) - z (t + 1) = term2 ≠ 0`. -/
theorem grafted_sgd_first_divergence_is_pure_term2
    {Z B : Type*} [AddCommGroup Z]
    (F : ℕ → B → Z → Z) (b b' : ℕ → B) (z z' : ℕ → Z) (T : ℕ)
    (hz : ∀ t < T, z (t + 1) = F t (b t) (z t))
    (hz' : ∀ t < T, z' (t + 1) = F t (b' t) (z' t))
    (h0 : z' 0 = z 0) (hne : z' T ≠ z T) :
    ∃ t < T,
      (∀ s ≤ t, z' s = z s) ∧
      b' t ≠ b t ∧
      term3 F b z z' t = 0 ∧
      z' (t + 1) - z (t + 1) = term2 F b b' z' t ∧
      term2 F b b' z' t ≠ 0 := by
  classical
  have hex : ∃ s, s ≤ T ∧ z' s ≠ z s := ⟨T, le_rfl, hne⟩
  let s₀ := Nat.find hex
  have hs₀ : s₀ ≤ T ∧ z' s₀ ≠ z s₀ := Nat.find_spec hex
  have hs₀_pos : 0 < s₀ := by
    by_contra hzero
    have : s₀ = 0 := Nat.eq_zero_of_not_pos hzero
    rw [this] at hs₀
    exact hs₀.2 h0
  let t := s₀ - 1
  have ht_succ : t + 1 = s₀ := Nat.sub_add_cancel hs₀_pos
  have ht_lt : t < T := by omega
  have hagree : ∀ s ≤ t, z' s = z s := by
    intro s hs
    have hslt : s < s₀ := by omega
    by_contra hdiff
    exact Nat.find_min hex hslt ⟨by omega, hdiff⟩
  have hzt : z' t = z t := hagree t le_rfl
  have ht3 : term3 F b z z' t = 0 := by unfold term3; rw [hzt, sub_self]
  have hdecomp : z' (t + 1) - z (t + 1) = term2 F b b' z' t := by
    rw [hz' t ht_lt, hz t ht_lt, ← hzt]
    unfold term2
    rfl
  have ht2_ne : term2 F b b' z' t ≠ 0 := by
    rw [← hdecomp, ht_succ]
    exact sub_ne_zero.mpr hs₀.2
  have hb_ne : b' t ≠ b t := by
    intro hbeq
    apply ht2_ne
    unfold term2
    rw [hbeq, sub_self]
  exact ⟨t, ht_lt, hagree, hb_ne, ht3, hdecomp, ht2_ne⟩

/-- **Gram-KKT Certified Post-Edit Basin Invariance:**
When `z' 0 - z 0 = gramSynthesize r lam`, Gram-computed clearance
`K * L^t * √(lam · h) < |m (z t) - θ|` certifies zero basin flips across `[0, T]`. -/
theorem edited_sgd_no_basin_flip_certified
    {E B : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] {K_rows : ℕ}
    (r : Fin K_rows → E) (h lam : Fin K_rows → ℝ)
    (hcert : IsKKTCertificate r h lam)
    (F : ℕ → B → E → E) (b b' : ℕ → B) (z z' : ℕ → E)
    (m : E → ℝ) (L K θ : ℝ) (T : ℕ)
    (hL : 0 ≤ L) (hK : 0 ≤ K)
    (hinit : z' 0 - z 0 = gramSynthesize r lam)
    (hz : ∀ t < T, z (t + 1) = F t (b t) (z t))
    (hz' : ∀ t < T, z' (t + 1) = F t (b' t) (z' t))
    (hcfg : ∀ t < T, b' t = b t)
    (hFlip : ∀ t < T, ∀ u v : E, ‖F t (b t) u - F t (b t) v‖ ≤ L * ‖u - v‖)
    (hmlip : ∀ u v : E, |m u - m v| ≤ K * ‖u - v‖)
    (hclear : ∀ t ≤ T, K * L ^ t * Real.sqrt (lam ⬝ᵥ h) < |m (z t) - θ|) :
    (∀ t ≤ T, (θ ≤ m (z' t) ↔ θ ≤ m (z t))) ∧
      (NoEventOnWindow (fun t => m (z t)) θ 0 (T + 1) →
        NoEventOnWindow (fun t => m (z' t)) θ 0 (T + 1)) := by
  have hnorm0 : ‖z' 0 - z 0‖ = Real.sqrt (lam ⬝ᵥ h) := by
    rw [hinit, ← (kkt_value_identity r h lam hcert.compSlack).1, Real.sqrt_sq (norm_nonneg _)]
  have hclear' : ∀ t ≤ T, K * L ^ t * ‖z' 0 - z 0‖ < |m (z t) - θ| := fun t ht => by
    rw [hnorm0]; exact hclear t ht
  exact ⟨no_basin_flip_of_lipschitz_clearance F b b' z z' m L K θ T hL hK hz hz' hcfg hFlip
      hmlip hclear',
    no_event_window_of_lipschitz_clearance F b b' z z' m L K θ T hL hK hz hz' hcfg hFlip
      hmlip hclear'⟩

end SGDRetentionAndKinematics

/-! ## Section 5: Rank-Optimal Whole-Table Gram Edits -/

section GramTableEditRank

noncomputable section

variable {E F : Type*} [AddCommGroup E] [Module ℝ E] [FiniteDimensional ℝ E]
  [NormedAddCommGroup F] [InnerProductSpace ℝ F] [FiniteDimensional ℝ F]

/-- Target Gram data fix all pairwise inner products of images. -/
def SameGram (W B : E →ₗ[ℝ] F) : Prop := ∀ x y, inner ℝ (W x) (W y) = inner ℝ (B x) (B y)

omit [FiniteDimensional ℝ E] [FiniteDimensional ℝ F] in
theorem SameGram.norm_eq {W B : E →ₗ[ℝ] F} (h : SameGram W B) (x : E) : ‖W x‖ = ‖B x‖ := by
  have he := h x x
  rw [real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq] at he
  exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp he

/-- Matching lengths on a subspace suffices to align the two maps there while preserving the
complete target Gram table. -/
theorem align_on_subspace (A B : E →ₗ[ℝ] F) (S : Submodule ℝ E)
    (hS : ∀ x ∈ S, ‖A x‖ = ‖B x‖) :
    ∃ W : E →ₗ[ℝ] F, SameGram W B ∧ ∀ x ∈ S, W x = A x := by
  let f := B.comp S.subtype
  let g := A.comp S.subtype
  obtain ⟨j, hj⟩ := f.rangeRestrict.exists_rightInverse_of_surjective f.range_rangeRestrict
  have section_eq (y : LinearMap.range f) : f (j y) = (y : F) :=
    congrArg Subtype.val (LinearMap.congr_fun hj y)
  let iso : (LinearMap.range f) →ₗᵢ[ℝ] F :=
    { g.comp j with
      norm_map' := fun y => (hS (j y) (j y).property).trans (congrArg norm (section_eq y)) }
  let U := iso.extend
  refine ⟨U.toLinearMap.comp B, fun x y => U.inner_map_map _ _, ?_⟩
  intro x hx
  let s : S := ⟨x, hx⟩
  let y := f.rangeRestrict s
  have hy : f (j y) = f s := section_eq y
  have hzero : f (j y - s) = 0 := by rw [map_sub, hy, sub_self]
  have hz : ‖g (j y - s)‖ = 0 := (hS (j y - s) (j y - s).property).trans (by
    change ‖f (j y - s)‖ = 0
    rw [hzero, norm_zero])
  have hg := norm_eq_zero.mp hz
  rw [map_sub, sub_eq_zero] at hg
  change iso.extend (y : F) = g s
  rw [LinearIsometry.extend_apply]
  exact hg

/-- A rank budget reaches the whole Gram table precisely when the two maps induce equal lengths
on a subspace of the corresponding codimension. -/
theorem rank_budget_iff (A B : E →ₗ[ℝ] F) (k : ℕ) :
    (∃ W : E →ₗ[ℝ] F, SameGram W B ∧ finrank ℝ (LinearMap.range (W - A)) ≤ k) ↔
      ∃ S : Submodule ℝ E, finrank ℝ E ≤ finrank ℝ S + k ∧ ∀ x ∈ S, ‖A x‖ = ‖B x‖ := by
  constructor
  · rintro ⟨W, hgram, hbudget⟩
    refine ⟨LinearMap.ker (W - A), ?_, ?_⟩
    · have h := (W - A).finrank_range_add_finrank_ker
      omega
    · intro x hx
      have he : W x - A x = 0 := hx
      rw [← sub_eq_zero.mp he]
      exact hgram.norm_eq x
  · rintro ⟨S, hsize, hS⟩
    obtain ⟨W, hgram, hW⟩ := align_on_subspace A B S hS
    have hsub : S ≤ LinearMap.ker (W - A) := fun x hx => sub_eq_zero.mpr (hW x hx)
    have hdim := Submodule.finrank_mono hsub
    have hr := (W - A).finrank_range_add_finrank_ker
    exact ⟨W, hgram, by omega⟩

private theorem embedding_of_dim {P N : Type*} [NormedAddCommGroup P] [InnerProductSpace ℝ P]
    [FiniteDimensional ℝ P] [NormedAddCommGroup N] [InnerProductSpace ℝ N] [FiniteDimensional ℝ N]
    (hd : finrank ℝ P ≤ finrank ℝ N) : Nonempty (P →ₗᵢ[ℝ] N) := by
  let b := stdOrthonormalBasis ℝ P
  let c := stdOrthonormalBasis ℝ N
  let e : Fin (finrank ℝ P) ↪ Fin (finrank ℝ N) := Fin.castLEEmb hd
  let f := b.toBasis.constr ℝ (fun i => c (e i))
  have hf : f ∘ b.toBasis = fun i => c (e i) := by funext i; exact b.toBasis.constr_basis _ _ _
  refine ⟨f.isometryOfOrthonormal (v := b.toBasis) b.orthonormal ?_⟩
  rw [hf]
  exact c.orthonormal.comp e e.injective

variable {P N : Type*} [NormedAddCommGroup P] [InnerProductSpace ℝ P] [FiniteDimensional ℝ P]
  [NormedAddCommGroup N] [InnerProductSpace ℝ N] [FiniteDimensional ℝ N]

omit [FiniteDimensional ℝ F] in
private theorem signed_lower (A B W : E →ₗ[ℝ] F) (p : E →ₗ[ℝ] P) (n : E →ₗ[ℝ] N)
    (hs : Function.Surjective (p.prod n))
    (hd : ∀ x, ‖B x‖ ^ 2 - ‖A x‖ ^ 2 = ‖p x‖ ^ 2 - ‖n x‖ ^ 2) (hW : SameGram W B) :
    finrank ℝ P ≤ finrank ℝ (LinearMap.range (W - A)) := by
  obtain ⟨j, hj⟩ := (p.prod n).exists_rightInverse_of_surjective (LinearMap.range_eq_top.mpr hs)
  let f := j.comp (LinearMap.inl ℝ P N)
  have hf (x : P) : (p (f x), n (f x)) = (x, 0) := LinearMap.congr_fun hj (x, 0)
  let L := (W - A).rangeRestrict.comp f
  have inj : Function.Injective L := by
    rw [injective_iff_map_eq_zero]
    intro x hx
    have hwa : W (f x) - A (f x) = 0 := congrArg Subtype.val hx
    have hnorm := hW.norm_eq (f x)
    rw [sub_eq_zero.mp hwa] at hnorm
    have hsign := hd (f x)
    have hpx := congrArg Prod.fst (hf x)
    have hnx := congrArg Prod.snd (hf x)
    change p (f x) = x at hpx
    change n (f x) = 0 at hnx
    rw [← hnorm, hpx, hnx, norm_zero] at hsign
    exact norm_eq_zero.mp (by nlinarith only [hsign])
  exact LinearMap.finrank_le_finrank_of_injective inj

omit [FiniteDimensional ℝ F] in
private theorem signed_upper (A B : E →ₗ[ℝ] F) (p : E →ₗ[ℝ] P) (n : E →ₗ[ℝ] N)
    (d : finrank ℝ P ≤ finrank ℝ N)
    (hd : ∀ x, ‖B x‖ ^ 2 - ‖A x‖ ^ 2 = ‖p x‖ ^ 2 - ‖n x‖ ^ 2) :
    ∃ S : Submodule ℝ E, finrank ℝ E ≤ finrank ℝ S + finrank ℝ N ∧ ∀ x ∈ S, ‖A x‖ = ‖B x‖ := by
  obtain ⟨U⟩ := embedding_of_dim d
  let g := n - U.toLinearMap.comp p
  refine ⟨LinearMap.ker g, ?_, ?_⟩
  · have hr := g.finrank_range_add_finrank_ker
    have hdim := g.range.finrank_le
    omega
  · intro x hx
    have he : n x - U (p x) = 0 := hx
    have hh := hd x
    rw [sub_eq_zero.mp he, U.norm_map, sub_self] at hh
    exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp (by linarith)

/-- **Least Edit Rank from Signed Quadratic Factors:**
A surjective decomposition `‖B x‖² - ‖A x‖² = ‖p x‖² - ‖n x‖²` determines the exact least edit
rank `max (finrank P) (finrank N)`. -/
theorem least_rank_of_signed_factors (A B : E →ₗ[ℝ] F) (p : E →ₗ[ℝ] P) (n : E →ₗ[ℝ] N)
    (hs : Function.Surjective (p.prod n))
    (hd : ∀ x, ‖B x‖ ^ 2 - ‖A x‖ ^ 2 = ‖p x‖ ^ 2 - ‖n x‖ ^ 2) :
    IsLeast {k : ℕ | ∃ W : E →ₗ[ℝ] F, SameGram W B ∧ finrank ℝ (LinearMap.range (W - A)) = k}
      (max (finrank ℝ P) (finrank ℝ N)) := by
  have rev : Function.Surjective (n.prod p) := by
    rintro ⟨z, y⟩
    obtain ⟨x, hx⟩ := hs (y, z)
    exact ⟨x, congrArg Prod.swap hx⟩
  have lower (W : E →ₗ[ℝ] F) (hw : SameGram W B) :
      max (finrank ℝ P) (finrank ℝ N) ≤ finrank ℝ (LinearMap.range (W - A)) := by
    have same (x : E) : ‖W x‖ ^ 2 - ‖A x‖ ^ 2 = ‖p x‖ ^ 2 - ‖n x‖ ^ 2 := by rw [hw.norm_eq, hd]
    have rel (x : E) : ‖A x‖ ^ 2 - ‖W x‖ ^ 2 = ‖n x‖ ^ 2 - ‖p x‖ ^ 2 := by linarith [same x]
    have hi := signed_lower W A A n p rev rel (fun _ _ => rfl)
    have heq : LinearMap.range (A - W) = LinearMap.range (W - A) := by
      rw [← neg_sub W A, LinearMap.range_neg]
    rw [heq] at hi
    exact max_le (signed_lower A B W p n hs hd hw) hi
  have sub : ∃ S : Submodule ℝ E, finrank ℝ E ≤ finrank ℝ S + max (finrank ℝ P) (finrank ℝ N) ∧
      ∀ x ∈ S, ‖A x‖ = ‖B x‖ := by
    rcases le_total (finrank ℝ P) (finrank ℝ N) with d | d
    · rw [max_eq_right d]
      exact signed_upper A B p n d hd
    · rw [max_eq_left d]
      obtain ⟨S, hm, he⟩ := signed_upper B A n p d (fun x => by linarith [hd x])
      exact ⟨S, hm, fun x hx => (he x hx).symm⟩
  obtain ⟨W, hw, hk⟩ := (rank_budget_iff A B _).mpr sub
  exact ⟨⟨W, hw, le_antisymm hk (lower W hw)⟩, fun _ ⟨Z, hz, he⟩ => he ▸ lower Z hz⟩

end

end GramTableEditRank

/-! ## Section 6: Oblique Biorthogonal Surgery & Pre-LayerNorm Mean-Quotient Compatibility -/

section ObliqueBiorthogonalSurgery

section ObliqueVsOrthogonal

variable {n r : Type*} [Fintype n] [Fintype r]

/-- Oblique biorthogonal projector `P = U M Vᵀ` where `M = (Vᵀ U)⁻¹`. -/
def obliqueProj (U V : Matrix n r ℝ) (M : Matrix r r ℝ) : Matrix n n ℝ := U * M * Vᵀ

/-- Oblique feature-annihilating surgery operator `I - P = I - U M Vᵀ`. -/
def obliqueAnnih [DecidableEq n] (U V : Matrix n r ℝ) (M : Matrix r r ℝ) : Matrix n n ℝ :=
  1 - obliqueProj U V M

/-- Orthogonal projector `P_orth = U G⁻¹ Uᵀ` where `G = Uᵀ U`. -/
def orthProj (U : Matrix n r ℝ) (Ginv : Matrix r r ℝ) : Matrix n n ℝ := U * Ginv * Uᵀ

/-- Orthogonal feature-annihilating projector `I - U G⁻¹ Uᵀ`. -/
def orthAnnih [DecidableEq n] (U : Matrix n r ℝ) (Ginv : Matrix r r ℝ) : Matrix n n ℝ :=
  1 - orthProj U Ginv

theorem obliqueProj_idempotent [DecidableEq r] (U V : Matrix n r ℝ) (M : Matrix r r ℝ)
    (hL : M * (Vᵀ * U) = 1) : obliqueProj U V M * obliqueProj U V M = obliqueProj U V M := by
  unfold obliqueProj
  calc (U * M * Vᵀ) * (U * M * Vᵀ) = U * (M * (Vᵀ * U)) * M * Vᵀ := by simp only [Matrix.mul_assoc]
    _ = U * (1 : Matrix r r ℝ) * M * Vᵀ := by rw [hL]
    _ = U * M * Vᵀ := by rw [Matrix.mul_one]

theorem obliqueAnnih_idempotent [DecidableEq n] [DecidableEq r]
    (U V : Matrix n r ℝ) (M : Matrix r r ℝ) (hL : M * (Vᵀ * U) = 1) :
    obliqueAnnih U V M * obliqueAnnih U V M = obliqueAnnih U V M := by
  unfold obliqueAnnih
  simp only [Matrix.sub_mul, Matrix.mul_sub, Matrix.one_mul, Matrix.mul_one,
    obliqueProj_idempotent U V M hL]
  abel

theorem obliqueAnnih_mul_U_zero [DecidableEq n] [DecidableEq r]
    (U V : Matrix n r ℝ) (M : Matrix r r ℝ) (hL : M * (Vᵀ * U) = 1) :
    obliqueAnnih U V M * U = 0 := by
  unfold obliqueAnnih obliqueProj
  rw [Matrix.sub_mul, Matrix.one_mul]
  have hPU : U * M * Vᵀ * U = U := by
    calc U * M * Vᵀ * U = U * (M * (Vᵀ * U)) := by simp only [Matrix.mul_assoc]
      _ = U * (1 : Matrix r r ℝ) := by rw [hL]
      _ = U := Matrix.mul_one U
  rw [hPU, sub_self]

/-- **Exact Feature Annihilation on `col(U)`:** `(I - P) (U α) = 0` for all `α`. -/
theorem obliqueAnnih_annihilates_col [DecidableEq n] [DecidableEq r]
    (U V : Matrix n r ℝ) (M : Matrix r r ℝ) (hL : M * (Vᵀ * U) = 1) (α : r → ℝ) :
    obliqueAnnih U V M *ᵥ (U *ᵥ α) = 0 := by
  rw [Matrix.mulVec_mulVec, obliqueAnnih_mul_U_zero U V M hL, Matrix.zero_mulVec]

/-- **Exact Zero-Interference Preservation of `ker(Vᵀ)`:** `(I - P) z = z` when `Vᵀ z = 0`. -/
theorem obliqueAnnih_preserves_ker_VT [DecidableEq n]
    (U V : Matrix n r ℝ) (M : Matrix r r ℝ) {z : n → ℝ} (hz : Vᵀ *ᵥ z = 0) :
    obliqueAnnih U V M *ᵥ z = z := by
  unfold obliqueAnnih obliqueProj
  rw [Matrix.sub_mulVec, Matrix.one_mulVec, ← Matrix.mulVec_mulVec, hz, Matrix.mulVec_zero, sub_zero]

/-- **Non-Symmetry Forced by Non-Orthogonal Protected Feature (`Pᵀ ≠ P`):** -/
theorem obliqueProj_not_symm_of_cross_overlap [DecidableEq r]
    (U V : Matrix n r ℝ) (M : Matrix r r ℝ) (hL : M * (Vᵀ * U) = 1)
    {z : n → ℝ} (hzV : Vᵀ *ᵥ z = 0) (hzU : Uᵀ *ᵥ z ≠ 0) :
    (obliqueProj U V M)ᵀ ≠ obliqueProj U V M := by
  intro hsym
  have hPz : obliqueProj U V M *ᵥ z = 0 := by
    unfold obliqueProj; rw [← Matrix.mulVec_mulVec, hzV, Matrix.mulVec_zero]
  have hPU : obliqueProj U V M * U = U := by
    unfold obliqueProj
    calc U * M * Vᵀ * U = U * (M * (Vᵀ * U)) := by simp only [Matrix.mul_assoc]
      _ = U * (1 : Matrix r r ℝ) := by rw [hL]
      _ = U := Matrix.mul_one U
  set α : r → ℝ := Uᵀ *ᵥ z
  have hdot0 : dotProduct α α = 0 := by
    calc dotProduct α α = dotProduct (Uᵀ *ᵥ z) α := rfl
      _ = dotProduct z (U *ᵥ α) :=
            (by rw [Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose] :
              dotProduct z (U *ᵥ α) = dotProduct (Uᵀ *ᵥ z) α).symm
      _ = dotProduct z ((obliqueProj U V M * U) *ᵥ α) := by rw [hPU]
      _ = dotProduct z (obliqueProj U V M *ᵥ (U *ᵥ α)) := by rw [← Matrix.mulVec_mulVec]
      _ = dotProduct ((obliqueProj U V M)ᵀ *ᵥ z) (U *ᵥ α) := by
            rw [Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose]
      _ = dotProduct (obliqueProj U V M *ᵥ z) (U *ᵥ α) := by rw [hsym]
      _ = 0 := by rw [hPz, zero_dotProduct]
  apply hzU; funext j
  have hsq : ∀ i ∈ (Finset.univ : Finset r), 0 ≤ α i * α i := fun i _ => mul_self_nonneg (α i)
  exact mul_self_eq_zero.mp ((Finset.sum_eq_zero_iff_of_nonneg hsq).mp hdot0 j (Finset.mem_univ j))

theorem orthProj_symm [DecidableEq r] (U : Matrix n r ℝ) (Ginv : Matrix r r ℝ)
    (hR : (Uᵀ * U) * Ginv = 1) : (orthProj U Ginv)ᵀ = orthProj U Ginv := by
  have hGsym : Ginvᵀ = Ginv := by
    calc Ginvᵀ = Ginvᵀ * (1 : Matrix r r ℝ) := (Matrix.mul_one _).symm
      _ = Ginvᵀ * ((Uᵀ * U) * Ginv) := by rw [hR]
      _ = (Ginvᵀ * (Uᵀ * U)ᵀ) * Ginv := by
            simp only [Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.mul_assoc]
      _ = ((Uᵀ * U) * Ginv)ᵀ * Ginv := by rw [← Matrix.transpose_mul]
      _ = Ginv := by rw [hR, Matrix.transpose_one, Matrix.one_mul]
  unfold orthProj
  rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose, hGsym, Matrix.mul_assoc]

theorem orthAnnih_collateral_eq [DecidableEq n] (U : Matrix n r ℝ) (Ginv : Matrix r r ℝ)
    (z : n → ℝ) : orthAnnih U Ginv *ᵥ z - z = -(orthProj U Ginv *ᵥ z) := by
  unfold orthAnnih; rw [Matrix.sub_mulVec, Matrix.one_mulVec]; abel

/-- **Strict Non-Zero Collateral Leakage of Orthogonal Projection (`Uᵀ z ≠ 0`):** -/
theorem orthAnnih_collateral_ne_zero [DecidableEq n] [DecidableEq r]
    (U : Matrix n r ℝ) (Ginv : Matrix r r ℝ) (hR : (Uᵀ * U) * Ginv = 1)
    {z : n → ℝ} (hzU : Uᵀ *ᵥ z ≠ 0) : orthAnnih U Ginv *ᵥ z - z ≠ 0 := by
  rw [orthAnnih_collateral_eq]; intro hneg
  have hzero : orthProj U Ginv *ᵥ z = 0 := neg_eq_zero.mp hneg
  apply hzU
  calc Uᵀ *ᵥ z = (1 : Matrix r r ℝ) *ᵥ (Uᵀ *ᵥ z) := (Matrix.one_mulVec _).symm
    _ = ((Uᵀ * U) * Ginv) *ᵥ (Uᵀ *ᵥ z) := by rw [hR]
    _ = Uᵀ *ᵥ ((U * Ginv * Uᵀ) *ᵥ z) := by simp only [Matrix.mulVec_mulVec, Matrix.mul_assoc]
    _ = Uᵀ *ᵥ (orthProj U Ginv *ᵥ z) := rfl
    _ = 0 := by rw [hzero, Matrix.mulVec_zero]

/-- **Rank-1 Cosine-Squared Collateral Norm (`‖-(u · z) u‖² = (u · z)²`):** -/
theorem rank1_orthAnnih_collateral_sq_eq_cos_sq (u z : n → ℝ) (hu : dotProduct u u = 1) :
    let c : n → ℝ := -((dotProduct u z) • u)
    dotProduct c c = (dotProduct u z) ^ 2 := by
  intro c; dsimp only [c]
  rw [neg_dotProduct, dotProduct_neg, neg_neg, smul_dotProduct, dotProduct_smul, smul_eq_mul,
    smul_eq_mul, hu, mul_one, sq]

end ObliqueVsOrthogonal

section PreLayerNormCompatibility

def onesVec (n : ℕ) : Fin n → ℝ := fun _ => 1
def onesMat (n : ℕ) : Matrix (Fin n) (Fin n) ℝ := fun _ _ => 1

/-- Pre-LayerNorm mean-subtraction matrix `C_n = I_n - (1/n) 1 1ᵀ`. -/
noncomputable def meanCenterMat (n : ℕ) : Matrix (Fin n) (Fin n) ℝ :=
  1 - (1 / (n : ℝ)) • onesMat n

theorem meanCenterMat_symm (n : ℕ) : (meanCenterMat n)ᵀ = meanCenterMat n := by
  unfold meanCenterMat onesMat; ext i j
  simp [Matrix.transpose_apply, Matrix.one_apply, eq_comm]

theorem meanCenterMat_mulVec_apply (n : ℕ) (x : Fin n → ℝ) (i : Fin n) :
    (meanCenterMat n *ᵥ x) i = x i - (∑ j : Fin n, x j) / (n : ℝ) := by
  unfold meanCenterMat onesMat
  rw [Matrix.sub_mulVec, Matrix.one_mulVec, Matrix.smul_mulVec]
  simp only [Pi.sub_apply, Pi.smul_apply, smul_eq_mul, Matrix.mulVec, dotProduct, one_mul]; ring

theorem meanCenterMat_mulVec_ones_zero {n : ℕ} (hn : n ≠ 0) :
    meanCenterMat n *ᵥ onesVec n = 0 := by
  ext i; rw [meanCenterMat_mulVec_apply]
  simp only [onesVec, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, mul_one,
    Pi.zero_apply]
  rw [div_self (Nat.cast_ne_zero.mpr hn), sub_self]

theorem meanCenterMat_idempotent {n : ℕ} (hn : n ≠ 0) :
    meanCenterMat n * meanCenterMat n = meanCenterMat n := by
  have hn_pos : (n : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr hn
  have h1sq : onesMat n * onesMat n = (n : ℝ) • onesMat n := by
    ext i j
    simp [onesMat, Matrix.mul_apply, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
      nsmul_eq_mul]
  unfold meanCenterMat
  rw [Matrix.sub_mul, Matrix.mul_sub, Matrix.mul_sub, Matrix.one_mul, Matrix.mul_one,
    Matrix.smul_mul, Matrix.mul_smul, Matrix.one_mul, Matrix.mul_smul, h1sq, smul_smul, smul_smul,
    show 1 / (n : ℝ) * (1 / (n : ℝ)) * (n : ℝ) = 1 / (n : ℝ) by field_simp [hn_pos]]; abel

private lemma onesMat_mul_eq_zero_iff {n r : ℕ} (A : Matrix (Fin n) (Fin r) ℝ) (hn : n ≠ 0) :
    onesMat n * A = 0 ↔ Aᵀ *ᵥ onesVec n = 0 := by
  constructor
  · intro h; ext j
    have hij := congrFun (congrFun h ⟨0, Nat.pos_of_ne_zero hn⟩) j
    simpa [onesMat, onesVec, Matrix.mul_apply, Matrix.mulVec, dotProduct] using hij
  · intro h; ext i j
    simpa [onesMat, onesVec, Matrix.mul_apply, Matrix.mulVec, dotProduct] using congrFun h j

/-- **Exact Centered-Output Compatibility (`C * P = P ↔ 1ᵀ U = 0`):** -/
theorem meanCenterMat_mul_obliqueProj_eq_iff {n r : ℕ} (hn : n ≠ 0)
    (U V : Matrix (Fin n) (Fin r) ℝ) (M : Matrix (Fin r) (Fin r) ℝ)
    (hL : M * (Vᵀ * U) = 1) :
    meanCenterMat n * obliqueProj U V M = obliqueProj U V M ↔ Uᵀ *ᵥ onesVec n = 0 := by
  constructor
  · intro hCP
    have hPT1 : (obliqueProj U V M)ᵀ *ᵥ onesVec n = 0 := by
      calc (obliqueProj U V M)ᵀ *ᵥ onesVec n
          = (meanCenterMat n * obliqueProj U V M)ᵀ *ᵥ onesVec n := by rw [hCP]
        _ = (obliqueProj U V M)ᵀ *ᵥ (meanCenterMat n *ᵥ onesVec n) := by
              rw [Matrix.transpose_mul, meanCenterMat_symm, Matrix.mulVec_mulVec]
        _ = 0 := by rw [meanCenterMat_mulVec_ones_zero hn, Matrix.mulVec_zero]
    have hV_pull : Uᵀ * (obliqueProj U V M)ᵀ = Uᵀ := by
      unfold obliqueProj
      calc Uᵀ * (U * M * Vᵀ)ᵀ
          = (M * (Vᵀ * U))ᵀ * Uᵀ := by
              rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose,
                Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose]
              simp only [Matrix.mul_assoc]
        _ = Uᵀ := by rw [hL, Matrix.transpose_one, Matrix.one_mul]
    calc Uᵀ *ᵥ onesVec n = (Uᵀ * (obliqueProj U V M)ᵀ) *ᵥ onesVec n := by rw [hV_pull]
      _ = Uᵀ *ᵥ ((obliqueProj U V M)ᵀ *ᵥ onesVec n) := by rw [Matrix.mulVec_mulVec]
      _ = 0 := by rw [hPT1, Matrix.mulVec_zero]
  · intro hU1
    have hCU : meanCenterMat n * U = U := by
      unfold meanCenterMat
      rw [Matrix.sub_mul, Matrix.one_mul, Matrix.smul_mul, (onesMat_mul_eq_zero_iff U hn).mpr hU1,
        smul_zero, sub_zero]
    unfold obliqueProj
    calc meanCenterMat n * (U * M * Vᵀ) = (meanCenterMat n * U) * M * Vᵀ := by simp only [Matrix.mul_assoc]
      _ = U * M * Vᵀ := by rw [hCU]

/-- **Mean Preservation Equivalence (`∀ x, 1ᵀ ((I - P) x) = 1ᵀ x ↔ 1ᵀ U = 0`):** -/
theorem obliqueAnnih_preserves_mean_iff {n r : ℕ} (hn : n ≠ 0)
    (U V : Matrix (Fin n) (Fin r) ℝ) (M : Matrix (Fin r) (Fin r) ℝ)
    (hL : M * (Vᵀ * U) = 1) :
    (∀ x : Fin n → ℝ, dotProduct (onesVec n) (obliqueAnnih U V M *ᵥ x) =
        dotProduct (onesVec n) x) ↔ Uᵀ *ᵥ onesVec n = 0 := by
  rw [← meanCenterMat_mul_obliqueProj_eq_iff hn U V M hL]
  constructor
  · intro hpres
    have hP0 : ∀ x : Fin n → ℝ, dotProduct (onesVec n) (obliqueProj U V M *ᵥ x) = 0 := fun x => by
      have hx := hpres x; unfold obliqueAnnih at hx
      rw [Matrix.sub_mulVec, Matrix.one_mulVec, dotProduct_sub] at hx; linarith
    have h1P : onesMat n * obliqueProj U V M = 0 := by
      ext i j
      have hj := hP0 (Pi.single j 1)
      have hmv : obliqueProj U V M *ᵥ Pi.single j (1 : ℝ) = fun k => obliqueProj U V M k j := by
        ext k
        simp [Matrix.mulVec, dotProduct, Pi.single_apply]
      rw [hmv] at hj
      simpa [onesMat, onesVec, Matrix.mul_apply, dotProduct] using hj
    unfold meanCenterMat; rw [Matrix.sub_mul, Matrix.one_mul, Matrix.smul_mul, h1P, smul_zero, sub_zero]
  · intro hCP x
    have hPT1 : (obliqueProj U V M)ᵀ *ᵥ onesVec n = 0 := by
      calc (obliqueProj U V M)ᵀ *ᵥ onesVec n
          = (meanCenterMat n * obliqueProj U V M)ᵀ *ᵥ onesVec n := by rw [hCP]
        _ = (obliqueProj U V M)ᵀ *ᵥ (meanCenterMat n *ᵥ onesVec n) := by
              rw [Matrix.transpose_mul, meanCenterMat_symm, Matrix.mulVec_mulVec]
        _ = 0 := by rw [meanCenterMat_mulVec_ones_zero hn, Matrix.mulVec_zero]
    have hP0 : dotProduct (onesVec n) (obliqueProj U V M *ᵥ x) = 0 := by
      rw [Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose, hPT1, zero_dotProduct]
    unfold obliqueAnnih; rw [Matrix.sub_mulVec, Matrix.one_mulVec, dotProduct_sub, hP0, sub_zero]

/-- **Quotient-Descent Equivalence (`P * C = P ↔ 1ᵀ V = 0`):** -/
theorem obliqueProj_mul_meanCenterMat_eq_iff {n r : ℕ} (hn : n ≠ 0)
    (U V : Matrix (Fin n) (Fin r) ℝ) (M : Matrix (Fin r) (Fin r) ℝ)
    (hR : (Vᵀ * U) * M = 1) :
    obliqueProj U V M * meanCenterMat n = obliqueProj U V M ↔ Vᵀ *ᵥ onesVec n = 0 := by
  have hP : (obliqueProj U V M)ᵀ = obliqueProj V U Mᵀ := by
    unfold obliqueProj
    rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.mul_assoc]
  have htr : (obliqueProj U V M * meanCenterMat n = obliqueProj U V M) ↔
      (meanCenterMat n * obliqueProj V U Mᵀ = obliqueProj V U Mᵀ) := by
    constructor
    · intro h; have ht := congrArg Matrix.transpose h
      rwa [Matrix.transpose_mul, meanCenterMat_symm, hP] at ht
    · intro h; have ht := congrArg Matrix.transpose h
      rw [Matrix.transpose_mul, meanCenterMat_symm, ← hP, Matrix.transpose_transpose] at ht; exact ht
  have hL' : Mᵀ * (Uᵀ * V) = 1 := by
    calc Mᵀ * (Uᵀ * V) = ((Vᵀ * U) * M)ᵀ := by
            rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose]
      _ = 1 := by rw [hR, Matrix.transpose_one]
  rw [htr, meanCenterMat_mul_obliqueProj_eq_iff hn V U Mᵀ hL']

/-- **Exact Commutation of Centered Oblique Surgery with `meanCenterMat n`:** -/
theorem obliqueAnnih_commutes_meanCenterMat_of_centered {n r : ℕ} (hn : n ≠ 0)
    (U V : Matrix (Fin n) (Fin r) ℝ) (M : Matrix (Fin r) (Fin r) ℝ)
    (hL : M * (Vᵀ * U) = 1) (hR : (Vᵀ * U) * M = 1)
    (hU : Uᵀ *ᵥ onesVec n = 0) (hV : Vᵀ *ᵥ onesVec n = 0) :
    meanCenterMat n * obliqueAnnih U V M = obliqueAnnih U V M * meanCenterMat n := by
  have hCP := (meanCenterMat_mul_obliqueProj_eq_iff hn U V M hL).mpr hU
  have hPC := (obliqueProj_mul_meanCenterMat_eq_iff hn U V M hR).mpr hV
  unfold obliqueAnnih; rw [Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_one, Matrix.one_mul, hCP, hPC]

/-- For symmetric orthogonal surgery (`V = U`), `1ᵀ U = 0` alone gives full commutation. -/
theorem orthAnnih_commutes_meanCenterMat_of_centered {n r : ℕ} (hn : n ≠ 0)
    (U : Matrix (Fin n) (Fin r) ℝ) (Ginv : Matrix (Fin r) (Fin r) ℝ)
    (hL : Ginv * (Uᵀ * U) = 1) (hR : (Uᵀ * U) * Ginv = 1) (hU : Uᵀ *ᵥ onesVec n = 0) :
    meanCenterMat n * orthAnnih U Ginv = orthAnnih U Ginv * meanCenterMat n :=
  obliqueAnnih_commutes_meanCenterMat_of_centered hn U U Ginv hL hR hU hU

/-- Orthogonal centering projection `C_h(v) = v - ⟪h, v⟫ • h` off unit direction `h`. -/
noncomputable def centerProj {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (h : E) : E →ₗ[ℝ] E where
  toFun v := v - (inner ℝ h v) • h
  map_add' x y := by rw [inner_add_right, add_smul]; abel
  map_smul' r x := by simp only [RingHom.id_apply, real_inner_smul_right, smul_sub, mul_smul]

/-- Unit all-ones vector `(√n)⁻¹ • 1` in `EuclideanSpace ℝ (Fin n)`. -/
noncomputable def unitOnes (n : ℕ) : EuclideanSpace ℝ (Fin n) :=
  (Real.sqrt (n : ℝ))⁻¹ • WithLp.toLp 2 (onesVec n)

theorem centerProj_unitOnes_eq_meanCenterMat {n : ℕ} (hn : 1 ≤ n)
    (x : EuclideanSpace ℝ (Fin n)) (i : Fin n) :
    (centerProj (unitOnes n) x) i = (meanCenterMat n *ᵥ (fun j => x j)) i := by
  rw [meanCenterMat_mulVec_apply]
  have hn_pos : (0 : ℝ) < (n : ℝ) := by exact_mod_cast (by omega : 0 < n)
  have hsq : (Real.sqrt (n : ℝ))⁻¹ * (Real.sqrt (n : ℝ))⁻¹ = (n : ℝ)⁻¹ := by
    rw [← mul_inv, Real.mul_self_sqrt hn_pos.le]
  have hinner : inner ℝ (unitOnes n) x = (Real.sqrt (n : ℝ))⁻¹ * ∑ j : Fin n, x j := by
    unfold unitOnes
    rw [real_inner_smul_left, PiLp.inner_apply]
    simp only [RCLike.inner_apply, conj_trivial, onesVec, mul_one]
  change x i - inner ℝ (unitOnes n) x * (unitOnes n) i = x i - (∑ j : Fin n, x j) / (n : ℝ)
  rw [hinner]
  have hu : (unitOnes n) i = (Real.sqrt (n : ℝ))⁻¹ := by
    simp [unitOnes, onesVec]
  rw [hu, div_eq_mul_inv]
  calc
    x i - (Real.sqrt (n : ℝ))⁻¹ * (∑ j : Fin n, x j) * (Real.sqrt (n : ℝ))⁻¹
      = x i - (∑ j : Fin n, x j) * ((Real.sqrt (n : ℝ))⁻¹ * (Real.sqrt (n : ℝ))⁻¹) := by ring
    _ = x i - (∑ j : Fin n, x j) * (n : ℝ)⁻¹ := by rw [hsq]

theorem preLayerNormResBlock_obliqueSurgery_commutes_centerProj {n r : ℕ} (hn : 1 ≤ n)
    (U V : Matrix (Fin n) (Fin r) ℝ) (M : Matrix (Fin r) (Fin r) ℝ)
    (hL : M * (Vᵀ * U) = 1) (hR : (Vᵀ * U) * M = 1)
    (hU : Uᵀ *ᵥ onesVec n = 0) (hV : Vᵀ *ᵥ onesVec n = 0)
    (x : EuclideanSpace ℝ (Fin n)) :
    let S : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n) :=
      fun y => WithLp.toLp 2 (obliqueAnnih U V M *ᵥ fun j => y j)
    centerProj (unitOnes n) (S x) = S (centerProj (unitOnes n) x) := by
  intro S
  have hcomm := obliqueAnnih_commutes_meanCenterMat_of_centered (by omega) U V M hL hR hU hV
  ext i
  rw [centerProj_unitOnes_eq_meanCenterMat hn (S x) i]
  have hC : (fun j => (centerProj (unitOnes n) x) j) = meanCenterMat n *ᵥ (fun j => x j) :=
    funext fun j => centerProj_unitOnes_eq_meanCenterMat hn x j
  change (meanCenterMat n *ᵥ (obliqueAnnih U V M *ᵥ fun j => x j)) i =
    (obliqueAnnih U V M *ᵥ fun j => (centerProj (unitOnes n) x) j) i
  rw [hC, Matrix.mulVec_mulVec, Matrix.mulVec_mulVec, hcomm]

end PreLayerNormCompatibility

section ExplicitWitness

def witU : Matrix (Fin 2) (Fin 1) ℝ := ![![1], ![-1]]
def witV : Matrix (Fin 2) (Fin 1) ℝ := ![![1], ![0]]
def witZ : Fin 2 → ℝ := ![0, 1]

theorem witness_VT_U_eq_one : witVᵀ * witU = (1 : Matrix (Fin 1) (Fin 1) ℝ) := by
  ext i j; fin_cases i; fin_cases j; simp [witU, witV, Matrix.mul_apply, Fin.sum_univ_two]

theorem witness_U_centered : witUᵀ *ᵥ onesVec 2 = 0 := by
  ext j; fin_cases j; simp [witU, onesVec, Matrix.mulVec, dotProduct, Fin.sum_univ_two]

theorem witness_oblique_annihilates_u : obliqueAnnih witU witV 1 *ᵥ (witU *ᵥ ![1]) = 0 :=
  obliqueAnnih_annihilates_col witU witV 1 (by rw [Matrix.one_mul, witness_VT_U_eq_one]) ![1]

theorem witness_oblique_preserves_z : obliqueAnnih witU witV 1 *ᵥ witZ = witZ :=
  obliqueAnnih_preserves_ker_VT witU witV 1 (by
    ext j; fin_cases j; simp [witV, witZ, Matrix.mulVec, dotProduct, Fin.sum_univ_two])

theorem witness_oblique_not_symm : (obliqueProj witU witV 1)ᵀ ≠ obliqueProj witU witV 1 := by
  have hzV : witVᵀ *ᵥ witZ = 0 := by
    ext j; fin_cases j; simp [witV, witZ, Matrix.mulVec, dotProduct, Fin.sum_univ_two]
  have hzU : witUᵀ *ᵥ witZ ≠ 0 := by
    intro h0; have h := congrFun h0 0
    simp [witU, witZ, Matrix.mulVec, dotProduct, Fin.sum_univ_two] at h
  exact obliqueProj_not_symm_of_cross_overlap witU witV 1
    (by rw [Matrix.one_mul, witness_VT_U_eq_one]) hzV hzU

theorem witness_oblique_centered_compat :
    meanCenterMat 2 * obliqueProj witU witV 1 = obliqueProj witU witV 1 :=
  (meanCenterMat_mul_obliqueProj_eq_iff (by norm_num) witU witV 1
    (by rw [Matrix.one_mul, witness_VT_U_eq_one])).mpr witness_U_centered

theorem witness_orth_leaks_nonzero_collateral :
    orthAnnih witU ((1 / 2 : ℝ) • 1) *ᵥ witZ - witZ ≠ 0 := by
  have hR : (witUᵀ * witU) * ((1 / 2 : ℝ) • (1 : Matrix (Fin 1) (Fin 1) ℝ)) = 1 := by
    ext i j; fin_cases i; fin_cases j; simp [witU, Matrix.mul_apply, Fin.sum_univ_two]; norm_num
  refine orthAnnih_collateral_ne_zero witU ((1 / 2 : ℝ) • 1) hR ?_
  intro h0; have h := congrFun h0 0
  simp [witU, witZ, Matrix.mulVec, dotProduct, Fin.sum_univ_two] at h

end ExplicitWitness

end ObliqueBiorthogonalSurgery

/-! ## Section 7: End-to-End 3-Stage Certified Propose–Verify–Edit Pipeline -/

section ProposeVerifyEditPipeline

universe u v w

/-! ### Stage 1: Worklist Cover, Honest-Refusal Loop & Footprint-Masked External Proposer Firewall -/

inductive RefusalTy
  | lostObserver | infeasibleLift | unsupportedAlgebra | weakSupport | normalizationSlack
  | nativeWidth | missingSuccessor
  deriving DecidableEq

inductive RefusalCause
  | ty (t : RefusalTy)
  | variation
  deriving DecidableEq

section WorklistCore

variable {O : Type u} {F : Type v} {X : Type w} [DecidableEq F] [Fintype F]

def qw (size : O → ℕ) (q : List O) : ℕ := (q.map fun o => 2 * size o + 1).sum

private theorem qw_cons (size : O → ℕ) (o : O) (q : List O) :
    qw size (o :: q) = 2 * size o + 1 + qw size q := by simp [qw]

private theorem qw_append (size : O → ℕ) (p q : List O) :
    qw size (p ++ q) = qw size p + qw size q := by simp [qw, List.sum_append]

private theorem sum_two_mul_add_one (size : O → ℕ) (cs : List O) :
    (cs.map fun c => 2 * size c + 1).sum = 2 * (cs.map size).sum + cs.length := by
  induction cs with
  | nil => simp
  | cons c cs ih => simp only [List.map_cons, List.sum_cons, List.length_cons, ih]; ring

private theorem sum_add_one (size : O → ℕ) (cs : List O) :
    (cs.map fun c => size c + 1).sum = (cs.map size).sum + cs.length := by
  induction cs with
  | nil => simp
  | cons c cs ih => simp only [List.map_cons, List.sum_cons, List.length_cons, ih]; ring

private theorem split_lowers (size : O → ℕ) (o : O) (cs : List O) (h2 : 2 ≤ cs.length)
    (hsz : (cs.map fun c => size c + 1).sum ≤ size o + 1) :
    qw size cs < 2 * size o + 1 := by
  unfold qw
  rw [sum_two_mul_add_one]
  rw [sum_add_one] at hsz
  omega

inductive LOutcome (region : O → Finset X) (size : O → ℕ) (R : ℕ) (Claim : O → X → Prop)
    (Fails : Finset RefusalCause → O → Finset F → Prop) (K : Finset F) (o : O) :
    Type (max u v w)
  | discharge (law : ℕ) (hc : ∀ x ∈ region o, Claim o x)
  | refute (x : X) (hx : x ∈ region o) (hn : ¬ Claim o x)
  | refuse (cs : Finset RefusalCause) (hne : cs.Nonempty) (w : Fails cs o K)
  | split (ch : List O) (h2 : 2 ≤ ch.length)
      (hsz : (ch.map fun c => size c + 1).sum ≤ size o + 1)
      (hcover : ∀ x ∈ region o, ∃ c ∈ ch, x ∈ region c ∧ (Claim c x → Claim o x))
  | learn (f : F) (hf : f ∉ K) (requeue : List O) (hmem : o ∈ requeue) (hR : qw size requeue ≤ R)
  | exhaust

inductive LResult (region : O → Finset X) (Claim : O → X → Prop) (o : O) : Type w
  | discharged (law : ℕ) (hc : ∀ x ∈ region o, Claim o x)
  | refuted (x : X) (hx : x ∈ region o) (hn : ¬ Claim o x)
  | exhausted

structure LProblem (O : Type u) (F : Type v) (X : Type w) [DecidableEq F] [Fintype F] where
  region : O → Finset X
  size : O → ℕ
  hsize : ∀ o, size o + 1 ≤ (region o).card
  Claim : O → X → Prop
  Fails : Finset RefusalCause → O → Finset F → Prop
  cert : Finset F → O → Prop
  cert_sound : ∀ K o, cert K o → ∀ x ∈ region o, Claim o x
  honest : ∀ cs o K, Fails cs o K → ¬ cert K o
  fp : O → Finset F
  R : ℕ
  attempt : (K : Finset F) → (o : O) → LOutcome region size R Claim Fails K o

def IsRefuse {region : O → Finset X} {size : O → ℕ} {R : ℕ} {Claim : O → X → Prop}
    {Fails : Finset RefusalCause → O → Finset F → Prop} {K : Finset F} {o : O} :
    LOutcome region size R Claim Fails K o → Prop
  | .refuse _ _ _ => True
  | _ => False

def IsExhaust {region : O → Finset X} {size : O → ℕ} {R : ℕ} {Claim : O → X → Prop}
    {Fails : Finset RefusalCause → O → Finset F → Prop} {K : Finset F} {o : O} :
    LOutcome region size R Claim Fails K o → Prop
  | .exhaust => True
  | _ => False

def IsExhausted {region : O → Finset X} {Claim : O → X → Prop} {o : O} :
    LResult region Claim o → Prop
  | .exhausted => True
  | _ => False

omit [DecidableEq F] [Fintype F] in
private theorem isRefuse_witness {region : O → Finset X} {size : O → ℕ} {R : ℕ}
    {Claim : O → X → Prop} {Fails : Finset RefusalCause → O → Finset F → Prop}
    {K : Finset F} {o : O} (a : LOutcome region size R Claim Fails K o) (h : IsRefuse a) :
    ∃ cs, cs.Nonempty ∧ Fails cs o K := by
  cases a with
  | refuse cs hne w => exact ⟨cs, hne, w⟩
  | discharge => exact absurd h (by simp [IsRefuse])
  | refute => exact absurd h (by simp [IsRefuse])
  | split => exact absurd h (by simp [IsRefuse])
  | learn => exact absurd h (by simp [IsRefuse])
  | exhaust => exact absurd h (by simp [IsRefuse])

def aff (P : LProblem O F X) (f : F) (o : O) : Bool := decide (f ∈ P.fp o)
def keepAff (P : LProblem O F X) (f : F) (l : List O) : List O := l.filter (aff P f)
def dropAff (P : LProblem O F X) (f : F) (l : List O) : List O := l.filter (fun o' => !aff P f o')

def Local (P : LProblem O F X) : Prop :=
  ∀ (K : Finset F) (o : O) (f : F), f ∉ P.fp o → IsRefuse (P.attempt K o) →
    IsRefuse (P.attempt (insert f K) o)

def lrun (P : LProblem O F X) : (K : Finset F) → (q : List O) → (pend : List O) →
    Finset F × List (Σ o : O, LResult P.region P.Claim o) × List O × ℕ
  | K, [], pend => (K, [], pend, 0)
  | K, o :: rest, pend =>
    match P.attempt K o with
    | .discharge l hc =>
        let r := lrun P K rest pend
        (r.1, ⟨o, .discharged l hc⟩ :: r.2.1, r.2.2.1, r.2.2.2 + 1)
    | .refute x hx hn =>
        let r := lrun P K rest pend
        (r.1, ⟨o, .refuted x hx hn⟩ :: r.2.1, r.2.2.1, r.2.2.2 + 1)
    | .refuse _ _ _ =>
        let r := lrun P K rest (o :: pend)
        (r.1, r.2.1, r.2.2.1, r.2.2.2 + 1)
    | .split ch h2 hsz _ =>
        let r := lrun P K (ch ++ rest) pend
        (r.1, r.2.1, r.2.2.1, r.2.2.2 + 1)
    | .learn f hf req _ _ =>
        let r := lrun P (insert f K) (req ++ keepAff P f pend ++ rest) (dropAff P f pend)
        (r.1, r.2.1, r.2.2.1, r.2.2.2 + 1)
    | .exhaust =>
        let r := lrun P K rest pend
        (r.1, ⟨o, .exhausted⟩ :: r.2.1, r.2.2.1, r.2.2.2 + 1)
termination_by K q _ => (Fintype.card F - K.card, qw P.size q)
decreasing_by
  all_goals first
    | exact Prod.Lex.right _ (by rw [qw_cons]; omega)
    | exact Prod.Lex.right _ (by
        rw [qw_cons, qw_append]
        have := split_lowers P.size o ch h2 hsz
        omega)
    | exact Prod.Lex.left _ _ (by
        have h1 := Finset.card_lt_univ_of_notMem hf
        rw [Finset.card_insert_of_notMem hf]
        omega)

private theorem lrun_covers (P : LProblem O F X) (K : Finset F) (q pend : List O) :
    ∀ o, (o ∈ q ∨ o ∈ pend) → ∀ x ∈ P.region o,
      (∃ e ∈ (lrun P K q pend).2.1, x ∈ P.region e.1 ∧ (P.Claim e.1 x → P.Claim o x)) ∨
      (∃ o' ∈ (lrun P K q pend).2.2.1, x ∈ P.region o' ∧ (P.Claim o' x → P.Claim o x)) := by
  fun_induction lrun P K q pend with
  | case1 K pend =>
    intro o ho x hx
    rcases ho with h | h
    · simp at h
    · exact Or.inr ⟨o, h, hx, id⟩
  | case2 K o rest pend l hc hA r ih =>
    intro o' ho' x hx
    have lift : ∀ o₀, (o₀ ∈ rest ∨ o₀ ∈ pend) → x ∈ P.region o₀ →
        (∃ e ∈ (⟨o, .discharged l hc⟩ :: r.2.1 : List (Σ o : O, LResult P.region P.Claim o)),
          x ∈ P.region e.1 ∧ (P.Claim e.1 x → P.Claim o₀ x)) ∨
        (∃ o'' ∈ r.2.2.1, x ∈ P.region o'' ∧ (P.Claim o'' x → P.Claim o₀ x)) := by
      intro o₀ h₀ hx₀
      rcases ih o₀ h₀ x hx₀ with ⟨e, he, h1, h2⟩ | ⟨o'', he, h1, h2⟩
      · exact Or.inl ⟨e, List.mem_cons_of_mem _ he, h1, h2⟩
      · exact Or.inr ⟨o'', he, h1, h2⟩
    rcases ho' with h | h
    · rcases List.mem_cons.mp h with h | h
      · subst h; exact Or.inl ⟨⟨_, .discharged l hc⟩, List.mem_cons_self .., hx, id⟩
      · exact lift o' (Or.inl h) hx
    · exact lift o' (Or.inr h) hx
  | case3 K o rest pend y hy hn hA r ih =>
    intro o' ho' x hx
    have lift : ∀ o₀, (o₀ ∈ rest ∨ o₀ ∈ pend) → x ∈ P.region o₀ →
        (∃ e ∈ (⟨o, .refuted y hy hn⟩ :: r.2.1 : List (Σ o : O, LResult P.region P.Claim o)),
          x ∈ P.region e.1 ∧ (P.Claim e.1 x → P.Claim o₀ x)) ∨
        (∃ o'' ∈ r.2.2.1, x ∈ P.region o'' ∧ (P.Claim o'' x → P.Claim o₀ x)) := by
      intro o₀ h₀ hx₀
      rcases ih o₀ h₀ x hx₀ with ⟨e, he, h1, h2⟩ | ⟨o'', he, h1, h2⟩
      · exact Or.inl ⟨e, List.mem_cons_of_mem _ he, h1, h2⟩
      · exact Or.inr ⟨o'', he, h1, h2⟩
    rcases ho' with h | h
    · rcases List.mem_cons.mp h with h | h
      · subst h; exact Or.inl ⟨⟨_, .refuted y hy hn⟩, List.mem_cons_self .., hx, id⟩
      · exact lift o' (Or.inl h) hx
    · exact lift o' (Or.inr h) hx
  | case4 K o rest pend cs hne wf hA r ih =>
    intro o' ho' x hx
    rcases ho' with h | h
    · rcases List.mem_cons.mp h with h | h
      · subst h; exact ih _ (Or.inr (List.mem_cons_self ..)) x hx
      · exact ih o' (Or.inl h) x hx
    · exact ih o' (Or.inr (List.mem_cons_of_mem _ h)) x hx
  | case5 K o rest pend ch h2 hsz hcover hA r ih =>
    intro o' ho' x hx
    rcases ho' with h | h
    · rcases List.mem_cons.mp h with h | h
      · subst h
        obtain ⟨c, hc, hxc, hcl⟩ := hcover x hx
        rcases ih c (Or.inl (List.mem_append_left _ hc)) x hxc with ⟨e, he, h1, h2⟩ | ⟨o'', he, h1, h2⟩
        · exact Or.inl ⟨e, he, h1, fun h => hcl (h2 h)⟩
        · exact Or.inr ⟨o'', he, h1, fun h => hcl (h2 h)⟩
      · exact ih o' (Or.inl (List.mem_append_right _ h)) x hx
    · exact ih o' (Or.inr h) x hx
  | case6 K o rest pend f hf req hmem hR hA r ih =>
    intro o' ho' x hx
    rcases ho' with h | h
    · rcases List.mem_cons.mp h with h | h
      · subst h; exact ih _ (Or.inl (List.mem_append_left _ (List.mem_append_left _ hmem))) x hx
      · exact ih o' (Or.inl (List.mem_append_right _ h)) x hx
    · by_cases ha : aff P f o' = true
      · have hk : o' ∈ keepAff P f pend := List.mem_filter.mpr ⟨h, ha⟩
        exact ih o' (Or.inl (List.mem_append_left _ (List.mem_append_right _ hk))) x hx
      · have ha' : (!aff P f o') = true := by simpa using ha
        have hd : o' ∈ dropAff P f pend := List.mem_filter.mpr ⟨h, ha'⟩
        exact ih o' (Or.inr hd) x hx
  | case7 K o rest pend hA r ih =>
    intro o' ho' x hx
    have lift : ∀ o₀, (o₀ ∈ rest ∨ o₀ ∈ pend) → x ∈ P.region o₀ →
        (∃ e ∈ (⟨o, .exhausted⟩ :: r.2.1 : List (Σ o : O, LResult P.region P.Claim o)),
          x ∈ P.region e.1 ∧ (P.Claim e.1 x → P.Claim o₀ x)) ∨
        (∃ o'' ∈ r.2.2.1, x ∈ P.region o'' ∧ (P.Claim o'' x → P.Claim o₀ x)) := by
      intro o₀ h₀ hx₀
      rcases ih o₀ h₀ x hx₀ with ⟨e, he, h1, h2⟩ | ⟨o'', he, h1, h2⟩
      · exact Or.inl ⟨e, List.mem_cons_of_mem _ he, h1, h2⟩
      · exact Or.inr ⟨o'', he, h1, h2⟩
    rcases ho' with h | h
    · rcases List.mem_cons.mp h with h | h
      · subst h; exact Or.inl ⟨⟨_, .exhausted⟩, List.mem_cons_self .., hx, id⟩
      · exact lift o' (Or.inl h) hx
    · exact lift o' (Or.inr h) hx

private theorem lrun_closed (P : LProblem O F X) (hloc : Local P) (K : Finset F) (q pend : List O)
    (hp : ∀ o ∈ pend, IsRefuse (P.attempt K o)) :
    ∀ o ∈ (lrun P K q pend).2.2.1, IsRefuse (P.attempt (lrun P K q pend).1 o) := by
  fun_induction lrun P K q pend with
  | case1 K pend => exact hp
  | case2 K o rest pend l hc hA r ih => exact ih hp
  | case3 K o rest pend y hy hn hA r ih => exact ih hp
  | case4 K o rest pend cs hne wf hA r ih =>
    apply ih
    intro o' ho'
    rcases List.mem_cons.mp ho' with h | h
    · subst h; rw [hA]; trivial
    · exact hp o' h
  | case5 K o rest pend ch h2 hsz hcover hA r ih => exact ih hp
  | case6 K o rest pend f hf req hmem hR hA r ih =>
    apply ih
    intro o' ho'
    have ho'' : o' ∈ pend.filter (fun o' => !aff P f o') := ho'
    obtain ⟨hin, hna⟩ := List.mem_filter.mp ho''
    have hnot : f ∉ P.fp o' := by simpa [aff] using hna
    exact hloc K o' f hnot (hp o' hin)
  | case7 K o rest pend hA r ih => exact ih hp

private theorem lrun_no_exhaust (P : LProblem O F X) (htot : ∀ K o, ¬ IsExhaust (P.attempt K o))
    (K : Finset F) (q pend : List O) : ∀ e ∈ (lrun P K q pend).2.1, ¬ IsExhausted e.2 := by
  fun_induction lrun P K q pend with
  | case1 K pend => simp
  | case2 K o rest pend l hc hA r ih =>
    intro e he
    rcases List.mem_cons.mp he with h | h
    · subst h; simp [IsExhausted]
    · exact ih e h
  | case3 K o rest pend y hy hn hA r ih =>
    intro e he
    rcases List.mem_cons.mp he with h | h
    · subst h; simp [IsExhausted]
    · exact ih e h
  | case4 K o rest pend cs hne wf hA r ih => exact ih
  | case5 K o rest pend ch h2 hsz hcover hA r ih => exact ih
  | case6 K o rest pend f hf req hmem hR hA r ih => exact ih
  | case7 K o rest pend hA r ih => exact absurd (by rw [hA]; trivial) (htot K o)

theorem typed_closure (P : LProblem O F X) (hloc : Local P)
    (htot : ∀ K o, ¬ IsExhaust (P.attempt K o)) (K : Finset F) (q : List O) :
    ∀ o ∈ q, ∀ x ∈ P.region o,
      (∃ e ∈ (lrun P K q []).2.1, x ∈ P.region e.1 ∧ (P.Claim e.1 x → P.Claim o x) ∧
          ∃ l hc, e.2 = LResult.discharged l hc) ∨
      (∃ e ∈ (lrun P K q []).2.1, x ∈ P.region e.1 ∧ ∃ y hy hn, e.2 = LResult.refuted y hy hn) ∨
      (∃ o' ∈ (lrun P K q []).2.2.1, x ∈ P.region o' ∧ IsRefuse (P.attempt (lrun P K q []).1 o') ∧
        (∃ cs, cs.Nonempty ∧ P.Fails cs o' (lrun P K q []).1) ∧ ¬ P.cert (lrun P K q []).1 o') := by
  intro o ho x hx
  rcases lrun_covers P K q [] o (Or.inl ho) x hx with ⟨⟨o₁, r⟩, he, hxe, hcl⟩ | ⟨o', hp, hxo, _⟩
  · cases r with
    | discharged l hc => exact Or.inl ⟨⟨o₁, .discharged l hc⟩, he, hxe, hcl, l, hc, rfl⟩
    | refuted y hy hn => exact Or.inr (Or.inl ⟨⟨o₁, .refuted y hy hn⟩, he, hxe, y, hy, hn, rfl⟩)
    | exhausted =>
        exact absurd (show IsExhausted (LResult.exhausted : LResult P.region P.Claim o₁) from trivial)
          (lrun_no_exhaust P htot K q [] ⟨o₁, .exhausted⟩ he)
  · have hcur := lrun_closed P hloc K q [] (by simp) o' hp
    obtain ⟨cs, hne, w⟩ := isRefuse_witness _ hcur
    exact Or.inr (Or.inr ⟨o', hp, hxo, hcur, ⟨cs, hne, w⟩, P.honest cs o' _ w⟩)

abbrev ExternalProposer (O : Type u) (F : Type v) := Finset F → O → Option (List O)

def AdmissibleSplit {O : Type u} {X : Type w}
    (region : O → Finset X) (size : O → ℕ) (Claim : O → X → Prop)
    (o : O) (ch : List O) : Prop :=
  2 ≤ ch.length ∧
  (ch.map fun c => size c + 1).sum ≤ size o + 1 ∧
  (∀ x ∈ region o, ∃ c ∈ ch, x ∈ region c ∧ (Claim c x → Claim o x))

structure NativeVerifier (O : Type u) (F : Type v) (X : Type w) [DecidableEq F] [Fintype F] where
  region : O → Finset X
  size : O → ℕ
  hsize : ∀ o, size o + 1 ≤ (region o).card
  Claim : O → X → Prop
  Fails : Finset RefusalCause → O → Finset F → Prop
  cert : Finset F → O → Prop
  cert_sound : ∀ K o, cert K o → ∀ x ∈ region o, Claim o x
  honest : ∀ cs o K, Fails cs o K → ¬ cert K o
  fp : O → Finset F
  R : ℕ
  nativeAttempt : ∀ K o, LOutcome region size R Claim Fails K o

noncomputable def guidedAttempt (V : NativeVerifier O F X) (proposer : ExternalProposer O F)
    (K : Finset F) (o : O) :
    LOutcome V.region V.size V.R V.Claim V.Fails K o :=
  match proposer K o with
  | some ch =>
      letI := Classical.propDecidable (AdmissibleSplit V.region V.size V.Claim o ch)
      if h : AdmissibleSplit V.region V.size V.Claim o ch then
        LOutcome.split ch h.1 h.2.1 h.2.2
      else
        V.nativeAttempt K o
  | none => V.nativeAttempt K o

noncomputable def guidedProblem (V : NativeVerifier O F X) (proposer : ExternalProposer O F) :
    LProblem O F X where
  region := V.region
  size := V.size
  hsize := V.hsize
  Claim := V.Claim
  Fails := V.Fails
  cert := V.cert
  cert_sound := V.cert_sound
  honest := V.honest
  fp := V.fp
  R := V.R
  attempt := guidedAttempt V proposer

def nativeProblem (V : NativeVerifier O F X) : LProblem O F X where
  region := V.region
  size := V.size
  hsize := V.hsize
  Claim := V.Claim
  Fails := V.Fails
  cert := V.cert
  cert_sound := V.cert_sound
  honest := V.honest
  fp := V.fp
  R := V.R
  attempt := V.nativeAttempt

/-- Footprint-masked external proposer firewall. -/
def maskedProposer (V : NativeVerifier O F X) (proposer : ExternalProposer O F) :
    ExternalProposer O F :=
  fun K o => proposer (K ∩ V.fp o) o

noncomputable def maskedAttempt (V : NativeVerifier O F X) (proposer : ExternalProposer O F) :
    ∀ K o, LOutcome V.region V.size V.R V.Claim V.Fails K o :=
  guidedAttempt V (maskedProposer V proposer)

noncomputable def maskedProblem (V : NativeVerifier O F X) (proposer : ExternalProposer O F) :
    LProblem O F X :=
  guidedProblem V (maskedProposer V proposer)

theorem insert_inter_fp_eq (V : NativeVerifier O F X) (K : Finset F) (o : O) (f : F)
    (hf : f ∉ V.fp o) :
    insert f K ∩ V.fp o = K ∩ V.fp o := by
  ext x
  simp only [Finset.mem_inter, Finset.mem_insert]
  constructor
  · rintro ⟨rfl | hxK, hxfp⟩
    · exact absurd hxfp hf
    · exact ⟨hxK, hxfp⟩
  · rintro ⟨hxK, hxfp⟩
    exact ⟨Or.inr hxK, hxfp⟩

/-- **Unconditional Locality Preservation:**
If the native verifier is `Local`, then `maskedProblem V proposer` is `Local` for every external
proposer `proposer`. -/
theorem maskedProblem_local (V : NativeVerifier O F X) (proposer : ExternalProposer O F)
    (hloc : Local (nativeProblem V)) :
    Local (maskedProblem V proposer) := by
  intro K o f hf href
  have hfp : insert f K ∩ V.fp o = K ∩ V.fp o := insert_inter_fp_eq V K o f hf
  have hmp : maskedProposer V proposer (insert f K) o = maskedProposer V proposer K o := by
    unfold maskedProposer
    rw [hfp]
  change IsRefuse (guidedAttempt V (maskedProposer V proposer) K o) at href
  change IsRefuse (guidedAttempt V (maskedProposer V proposer) (insert f K) o)
  unfold guidedAttempt at href ⊢
  rw [hmp]
  cases hprop : maskedProposer V proposer K o with
  | none =>
    rw [hprop] at href
    exact hloc K o f hf href
  | some ch =>
    rw [hprop] at href
    dsimp only at href ⊢
    by_cases hadm : AdmissibleSplit V.region V.size V.Claim o ch
    · simp only [dif_pos hadm] at href
      exact absurd href (by simp [IsRefuse])
    · simp only [dif_neg hadm] at href ⊢
      exact hloc K o f hf href

/-- **Unconditional Totality Preservation:**
If `V.nativeAttempt` never exhausts, then `maskedAttempt V proposer` never exhausts for any
external proposer `proposer`. -/
theorem maskedProblem_total (V : NativeVerifier O F X) (proposer : ExternalProposer O F)
    (htot : ∀ K o, ¬ IsExhaust (V.nativeAttempt K o)) :
    ∀ K o, ¬ IsExhaust (maskedAttempt V proposer K o) := by
  intro K o
  unfold maskedAttempt guidedAttempt
  cases maskedProposer V proposer K o with
  | none => exact htot K o
  | some ch =>
    dsimp only
    split_ifs
    · simp [IsExhaust]
    · exact htot K o

inductive Stage1Outcome (V : NativeVerifier O F X) (o : O) where
  | certified (hclaim : ∀ x ∈ V.region o, V.Claim o x)
  | refuted (e : Σ o' : O, LResult V.region V.Claim o')
      (y : X) (hy : y ∈ V.region e.1) (hn : ¬ V.Claim e.1 y)
  | refused (o' : O) (K_final : Finset F) (hnotcert : ¬ V.cert K_final o')

noncomputable def runStage1 (V : NativeVerifier O F X) (proposer : ExternalProposer O F)
    (hloc : Local (nativeProblem V)) (htot : ∀ K o, ¬ IsExhaust (V.nativeAttempt K o))
    (K : Finset F) (o : O) : Stage1Outcome V o := by
  classical
  let P := maskedProblem V proposer
  let res := lrun P K [o] []
  by_cases href : ∃ e ∈ res.2.1, ∃ y hy hn, e.2 = LResult.refuted y hy hn
  · let e := Classical.choose href
    have he := Classical.choose_spec href
    let y := Classical.choose he.2
    have hy_ex := Classical.choose_spec he.2
    let hy := Classical.choose hy_ex
    have hn_ex := Classical.choose_spec hy_ex
    let hn := Classical.choose hn_ex
    exact Stage1Outcome.refuted e y hy hn
  · by_cases hpend : ∃ o' ∈ res.2.2.1, ¬ V.cert res.1 o'
    · let o' := Classical.choose hpend
      have ho' := Classical.choose_spec hpend
      exact Stage1Outcome.refused o' res.1 ho'.2
    · refine Stage1Outcome.certified ?_
      intro x hx
      have hclo := typed_closure P (maskedProblem_local V proposer hloc)
        (maskedProblem_total V proposer htot) K [o] o (List.mem_cons_self ..) x hx
      rcases hclo with ⟨e, he, hxe, htr, l, hc, hdis⟩ | ⟨e, he, _, y, hy, hn, hre⟩ |
          ⟨o', ho', _, _, _, hnc⟩
      · exact htr (hc x hxe)
      · exact absurd ⟨e, he, y, hy, hn, hre⟩ href
      · exact absurd ⟨o', ho', hnc⟩ hpend

theorem stage1_refuted_permanent (V : NativeVerifier O F X)
    (e : Σ o' : O, LResult V.region V.Claim o') (y : X) (hy : y ∈ V.region e.1)
    (hn : ¬ V.Claim e.1 y) (K' : Finset F) :
    ¬ V.cert K' e.1 := fun hcert => hn (V.cert_sound K' e.1 hcert y hy)

theorem runStage1_no_refusal_of_empty_pending (V : NativeVerifier O F X)
    (proposer : ExternalProposer O F)
    (hloc : Local (nativeProblem V)) (htot : ∀ K o, ¬ IsExhaust (V.nativeAttempt K o))
    (K : Finset F) (o : O)
    (hnp : (lrun (maskedProblem V proposer) K [o] []).2.2.1 = []) :
    (∃ hclaim, runStage1 V proposer hloc htot K o = Stage1Outcome.certified hclaim) ∨
      (∃ e y hy hn, runStage1 V proposer hloc htot K o = Stage1Outcome.refuted e y hy hn) := by
  cases h : runStage1 V proposer hloc htot K o with
  | certified hclaim => exact Or.inl ⟨hclaim, rfl⟩
  | refuted e y hy hn => exact Or.inr ⟨e, y, hy, hn, rfl⟩
  | refused o' K_final hnc =>
    exfalso
    classical
    unfold runStage1 at h
    dsimp only at h
    split_ifs at h with href hpend
    rcases hpend with ⟨o'', ho'', _⟩
    rw [hnp] at ho''
    cases ho''

end WorklistCore

/-! ### Stage 2 & Stage 3: Monotone Lattice Replay, Null-Space KKT Synthesis & Fixed-Fan Control -/

structure MonotoneEdge (n : ℕ) where
  src : Fin n
  dst : Fin n
  cap : ℤ → ℤ
  mono : Monotone cap

def LeVec {n : ℕ} (a b : Fin n → ℤ) : Prop := ∀ i : Fin n, a i ≤ b i
def Satisfies {n : ℕ} (e : MonotoneEdge n) (r : Fin n → ℤ) : Prop := r e.dst ≤ e.cap (r e.src)
def SatisfiesAll {n : ℕ} (E : List (MonotoneEdge n)) (r : Fin n → ℤ) : Prop := ∀ e ∈ E, Satisfies e r
def Feasible {n : ℕ} (E : List (MonotoneEdge n)) (lo hi r : Fin n → ℤ) : Prop :=
  LeVec lo r ∧ LeVec r hi ∧ SatisfiesAll E r

def relaxEdge {n : ℕ} (e : MonotoneEdge n) (r : Fin n → ℤ) : Fin n → ℤ :=
  Function.update r e.dst (min (r e.dst) (e.cap (r e.src)))

def replayTrace {n : ℕ} : List (MonotoneEdge n) → (Fin n → ℤ) → (Fin n → ℤ)
  | [], r => r
  | e :: trace, r => replayTrace trace (relaxEdge e r)

private theorem feasible_le_relaxEdge {n : ℕ} (e : MonotoneEdge n) {x r : Fin n → ℤ}
    (hx : Satisfies e x) (hle : LeVec x r) : LeVec x (relaxEdge e r) := by
  intro i
  unfold relaxEdge
  by_cases hi : i = e.dst
  · subst hi; simp only [Function.update_self]; exact le_min (hle e.dst) (le_trans hx (e.mono (hle e.src)))
  · simp only [Function.update_of_ne hi]; exact hle i

private theorem feasible_le_replay {n : ℕ} (E : List (MonotoneEdge n)) (lo hi x : Fin n → ℤ)
    (hx : Feasible E lo hi x) :
    ∀ (trace : List (MonotoneEdge n)), (∀ e ∈ trace, e ∈ E) →
      ∀ r, LeVec x r → LeVec x (replayTrace trace r)
  | [], _, _, hle => hle
  | e :: trace, hsub, r, hle =>
      feasible_le_replay E lo hi x hx trace (fun e' he' => hsub e' (List.mem_cons_of_mem e he'))
        (relaxEdge e r) (feasible_le_relaxEdge e (hx.2.2 e (hsub e (List.mem_cons_self ..))) hle)

theorem infeasible_of_replay_below_lo {n : ℕ} (E : List (MonotoneEdge n)) (lo hi : Fin n → ℤ)
    (trace : List (MonotoneEdge n)) (hsub : ∀ e ∈ trace, e ∈ E)
    (j : Fin n) (hviol : replayTrace trace hi j < lo j) :
    ¬ ∃ x : Fin n → ℤ, Feasible E lo hi x := by
  rintro ⟨x, hx⟩
  have hle := feasible_le_replay E lo hi x hx trace hsub hi hx.2.1 j
  have hlo := hx.1 j
  omega

/-- Valid zero-leakage target edit: `A w ≥ τ` and `K0 w = 0`. -/
def ValidEdit {p m d : ℕ} (A : Matrix (Fin p) (Fin d) ℝ) (τ : Fin p → ℝ)
    (K0 : Matrix (Fin m) (Fin d) ℝ) (w : Fin d → ℝ) : Prop :=
  (∀ j : Fin p, τ j ≤ A.mulVec w j) ∧ K0.mulVec w = 0

structure NullSpaceKKTCert {p m d : ℕ} (A : Matrix (Fin p) (Fin d) ℝ) (τ : Fin p → ℝ)
    (K0 : Matrix (Fin m) (Fin d) ℝ) (w : Fin d → ℝ) (lam : Fin p → ℝ) (μ : Fin m → ℝ) : Prop where
  feas : ValidEdit A τ K0 w
  lam_nonneg : ∀ j : Fin p, 0 ≤ lam j
  stationarity : w = Matrix.vecMul lam A + Matrix.vecMul μ K0
  comp_slack : ∀ j : Fin p, lam j * (A.mulVec w j - τ j) = 0

structure FarkasNullSpaceCert {p m d : ℕ} (A : Matrix (Fin p) (Fin d) ℝ) (τ : Fin p → ℝ)
    (K0 : Matrix (Fin m) (Fin d) ℝ) (lam : Fin p → ℝ) (μ : Fin m → ℝ) : Prop where
  lam_nonneg : ∀ j : Fin p, 0 ≤ lam j
  dual_zero : Matrix.vecMul lam A + Matrix.vecMul μ K0 = 0
  dual_pos : 0 < lam ⬝ᵥ τ

structure MonotoneReplayInfeasibleCert {q : ℕ} (E : List (MonotoneEdge q))
    (lo hi : Fin q → ℤ) where
  trace : List (MonotoneEdge q)
  trace_sub : ∀ e ∈ trace, e ∈ E
  viol_idx : Fin q
  viol : replayTrace trace hi viol_idx < lo viol_idx

inductive InfeasibilityCert {p m d q : ℕ} (A : Matrix (Fin p) (Fin d) ℝ) (τ : Fin p → ℝ)
    (K0 : Matrix (Fin m) (Fin d) ℝ) (E : List (MonotoneEdge q)) (lo hi : Fin q → ℤ) where
  | farkas (lam : Fin p → ℝ) (μ : Fin m → ℝ) (cert : FarkasNullSpaceCert A τ K0 lam μ)
  | monotoneReplay (cert : MonotoneReplayInfeasibleCert E lo hi)

theorem stationary_dot_zero_leakage {p m d : ℕ} (A : Matrix (Fin p) (Fin d) ℝ)
    (K0 : Matrix (Fin m) (Fin d) ℝ) (w u : Fin d → ℝ) (lam : Fin p → ℝ) (μ : Fin m → ℝ)
    (hstat : w = Matrix.vecMul lam A + Matrix.vecMul μ K0) (hK0 : K0.mulVec u = 0) :
    w ⬝ᵥ u = lam ⬝ᵥ A.mulVec u := by
  rw [hstat, add_dotProduct, ← Matrix.dotProduct_mulVec, ← Matrix.dotProduct_mulVec, hK0,
    dotProduct_zero, add_zero]

theorem kkt_norm_sq_eq_dual_val {p m d : ℕ} {A : Matrix (Fin p) (Fin d) ℝ} {τ : Fin p → ℝ}
    {K0 : Matrix (Fin m) (Fin d) ℝ} {w : Fin d → ℝ} {lam : Fin p → ℝ} {μ : Fin m → ℝ}
    (hcert : NullSpaceKKTCert A τ K0 w lam μ) :
    w ⬝ᵥ w = lam ⬝ᵥ τ := by
  rw [stationary_dot_zero_leakage A K0 w w lam μ hcert.stationarity hcert.feas.2]
  unfold dotProduct
  refine Finset.sum_congr rfl fun j _ => by linarith [hcert.comp_slack j]

theorem nullSpace_kkt_pythagorean_surplus {p m d : ℕ} {A : Matrix (Fin p) (Fin d) ℝ} {τ : Fin p → ℝ}
    {K0 : Matrix (Fin m) (Fin d) ℝ} {w u : Fin d → ℝ} {lam : Fin p → ℝ} {μ : Fin m → ℝ}
    (hcert : NullSpaceKKTCert A τ K0 w lam μ) (hu : ValidEdit A τ K0 u) :
    u ⬝ᵥ u = w ⬝ᵥ w + (u - w) ⬝ᵥ (u - w) + 2 * (lam ⬝ᵥ (A.mulVec u - τ)) := by
  have hwu : w ⬝ᵥ u = lam ⬝ᵥ A.mulVec u :=
    stationary_dot_zero_leakage A K0 w u lam μ hcert.stationarity hu.2
  have hww : w ⬝ᵥ w = lam ⬝ᵥ τ := kkt_norm_sq_eq_dual_val hcert
  have hdiff : (u - w) ⬝ᵥ (u - w) = u ⬝ᵥ u - 2 * (w ⬝ᵥ u) + w ⬝ᵥ w := by
    unfold dotProduct
    have hterm : ∀ i : Fin d, (u i - w i) * (u i - w i) =
        u i * u i - 2 * (w i * u i) + w i * w i := fun i => by ring
    simp_rw [Pi.sub_apply, hterm, Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum]
  have hdual : lam ⬝ᵥ (A.mulVec u - τ) = lam ⬝ᵥ A.mulVec u - lam ⬝ᵥ τ := dotProduct_sub lam _ _
  linarith

theorem kkt_min_norm_and_unique {p m d : ℕ} {A : Matrix (Fin p) (Fin d) ℝ} {τ : Fin p → ℝ}
    {K0 : Matrix (Fin m) (Fin d) ℝ} {w u : Fin d → ℝ} {lam : Fin p → ℝ} {μ : Fin m → ℝ}
    (hcert : NullSpaceKKTCert A τ K0 w lam μ) (hu : ValidEdit A τ K0 u) :
    w ⬝ᵥ w ≤ u ⬝ᵥ u ∧ (u ⬝ᵥ u = w ⬝ᵥ w → u = w) := by
  have hpyth := nullSpace_kkt_pythagorean_surplus hcert hu
  have hsq_nonneg : 0 ≤ (u - w) ⬝ᵥ (u - w) := by
    unfold dotProduct
    exact Finset.sum_nonneg fun i _ => mul_self_nonneg (u i - w i)
  have hdual_nonneg : 0 ≤ lam ⬝ᵥ (A.mulVec u - τ) := by
    unfold dotProduct
    exact Finset.sum_nonneg fun j _ =>
      mul_nonneg (hcert.lam_nonneg j) (sub_nonneg.mpr (hu.1 j))
  refine ⟨by linarith, fun heq => ?_⟩
  have hzero : (u - w) ⬝ᵥ (u - w) = 0 := by linarith
  have hcoord : ∀ i : Fin d, (u i - w i) * (u i - w i) = 0 := fun i =>
    (Finset.sum_eq_zero_iff_of_nonneg (fun k _ => mul_self_nonneg (u k - w k))).mp hzero i
      (Finset.mem_univ i)
  funext i
  exact sub_eq_zero.mp (mul_self_eq_zero.mp (hcoord i))

theorem farkas_nullSpace_infeasible {p m d : ℕ} {A : Matrix (Fin p) (Fin d) ℝ} {τ : Fin p → ℝ}
    {K0 : Matrix (Fin m) (Fin d) ℝ} {lam : Fin p → ℝ} {μ : Fin m → ℝ}
    (hcert : FarkasNullSpaceCert A τ K0 lam μ) :
    ¬ ∃ w : Fin d → ℝ, ValidEdit A τ K0 w := by
  rintro ⟨w, htarget, hpres⟩
  exact nullSpace_farkas_infeasible K0 A τ lam μ hcert.lam_nonneg hcert.dual_zero hcert.dual_pos
    ⟨w, hpres, htarget⟩

theorem infeasibilityCert_sound {p m d q : ℕ} {A : Matrix (Fin p) (Fin d) ℝ} {τ : Fin p → ℝ}
    {K0 : Matrix (Fin m) (Fin d) ℝ} {E : List (MonotoneEdge q)} {lo hi : Fin q → ℤ}
    (cert : InfeasibilityCert A τ K0 E lo hi) :
    (¬ ∃ w : Fin d → ℝ, ValidEdit A τ K0 w) ∨ (¬ ∃ r : Fin q → ℤ, Feasible E lo hi r) := by
  cases cert with
  | farkas _ _ hfc => exact Or.inl (farkas_nullSpace_infeasible hfc)
  | monotoneReplay hmc =>
    exact Or.inr (infeasible_of_replay_below_lo E lo hi hmc.trace hmc.trace_sub hmc.viol_idx hmc.viol)

theorem validEdit_and_infeasibilityCert_exclusive {p m d q : ℕ}
    {A : Matrix (Fin p) (Fin d) ℝ} {τ : Fin p → ℝ} {K0 : Matrix (Fin m) (Fin d) ℝ}
    {E : List (MonotoneEdge q)} {lo hi : Fin q → ℤ}
    (w : Fin d → ℝ) (hw : ValidEdit A τ K0 w) (r : Fin q → ℤ) (hr : Feasible E lo hi r)
    (cert : InfeasibilityCert A τ K0 E lo hi) : False := by
  rcases infeasibilityCert_sound cert with hnoW | hnoR
  · exact hnoW ⟨w, hw⟩
  · exact hnoR ⟨r, hr⟩

theorem kkt_euclidean_norm_eq_sqrt_dual {p m d : ℕ} {A : Matrix (Fin p) (Fin d) ℝ} {τ : Fin p → ℝ}
    {K0 : Matrix (Fin m) (Fin d) ℝ} {w : Fin d → ℝ} {lam : Fin p → ℝ} {μ : Fin m → ℝ}
    (hcert : NullSpaceKKTCert A τ K0 w lam μ) :
    ‖WithLp.toLp 2 w‖ = Real.sqrt (lam ⬝ᵥ τ) := by
  have hsq : ‖WithLp.toLp 2 w‖ ^ 2 = lam ⬝ᵥ τ := by
    rw [EuclideanSpace.norm_sq_eq, ← kkt_norm_sq_eq_dual_val hcert]
    unfold dotProduct
    refine Finset.sum_congr rfl fun i _ => by simp [Real.norm_eq_abs, sq]
  rw [← hsq, Real.sqrt_sq (norm_nonneg _)]

theorem certified_edit_preserves_basin_lipschitz {p m d : ℕ} {B : Type*}
    {A : Matrix (Fin p) (Fin d) ℝ} {τ : Fin p → ℝ} {K0 : Matrix (Fin m) (Fin d) ℝ}
    {w : Fin d → ℝ} {lam : Fin p → ℝ} {μ : Fin m → ℝ}
    (hcert : NullSpaceKKTCert A τ K0 w lam μ)
    (F : ℕ → B → EuclideanSpace ℝ (Fin d) → EuclideanSpace ℝ (Fin d))
    (b b' : ℕ → B) (z z' : ℕ → EuclideanSpace ℝ (Fin d))
    (obs : EuclideanSpace ℝ (Fin d) → ℝ) (L K θ : ℝ) (T : ℕ)
    (hL : 0 ≤ L) (hK : 0 ≤ K)
    (hinit : z' 0 - z 0 = WithLp.toLp 2 w)
    (hz : ∀ t < T, z (t + 1) = F t (b t) (z t))
    (hz' : ∀ t < T, z' (t + 1) = F t (b' t) (z' t))
    (hcfg : ∀ t < T, b' t = b t)
    (hFlip : ∀ t < T, ∀ u v, ‖F t (b t) u - F t (b t) v‖ ≤ L * ‖u - v‖)
    (hmlip : ∀ u v, |obs u - obs v| ≤ K * ‖u - v‖)
    (hclear : ∀ t ≤ T, K * L ^ t * Real.sqrt (lam ⬝ᵥ τ) < |obs (z t) - θ|) :
    (∀ t ≤ T, (θ ≤ obs (z' t) ↔ θ ≤ obs (z t))) ∧
      (NoEventOnWindow (fun t => obs (z t)) θ 0 (T + 1) →
        NoEventOnWindow (fun t => obs (z' t)) θ 0 (T + 1)) := by
  have hclear' : ∀ t ≤ T, K * L ^ t * ‖z' 0 - z 0‖ < |obs (z t) - θ| := fun t ht => by
    rw [hinit, kkt_euclidean_norm_eq_sqrt_dual hcert]; exact hclear t ht
  exact ⟨no_basin_flip_of_lipschitz_clearance F b b' z z' obs L K θ T hL hK hz hz' hcfg hFlip
      hmlip hclear',
    no_event_window_of_lipschitz_clearance F b b' z z' obs L K θ T hL hK hz hz' hcfg hFlip
      hmlip hclear'⟩

/-- Fixed-fan net margin `∑_{i ∈ s} f i`. -/
def fanMargin {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ := ∑ i ∈ s, f i

/-- Fixed-fan gross mass `∑_{i ∈ s} |f i|`. -/
def grossMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ := ∑ i ∈ s, |f i|

/-- Fixed-fan condition number `κ = G / M`. -/
noncomputable def kappa {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ := grossMass s f / fanMargin s f

/-- Fixed-fan sharp flip radius `r* = κ⁻¹ = M / G`. -/
noncomputable def flipRadius {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ := (kappa s f)⁻¹

/-- Coordinatewise-relative admissible perturbation `|δ i| ≤ ε * |f i|` on `s`. -/
def AdmissibleRel {ι : Type*} (s : Finset ι) (f : ι → ℝ) (ε : ℝ) (δ : ι → ℝ) : Prop :=
  ∀ i ∈ s, |δ i| ≤ ε * |f i|

theorem certified_edit_preserves_control_fan {ι : Type*} {p m d : ℕ}
    {A : Matrix (Fin p) (Fin d) ℝ} {τ : Fin p → ℝ} {K0 : Matrix (Fin m) (Fin d) ℝ}
    {w : Fin d → ℝ} (hw : ValidEdit A τ K0 w)
    (j : Fin p) (hτ : 0 < τ j)
    (s : Finset ι) (f_post : ι → ℝ) (hfan : A.mulVec w j ≤ fanMargin s f_post)
    {ε : ℝ} (hε : ε < flipRadius s f_post) :
    ∀ δ : ι → ℝ, AdmissibleRel s f_post ε δ →
      0 < fanMargin s (fun i => f_post i + δ i) := by
  have hM : 0 < fanMargin s f_post := lt_of_lt_of_le (lt_of_lt_of_le hτ (hw.1 j)) hfan
  have hG : 0 < grossMass s f_post :=
    lt_of_lt_of_le hM (Finset.sum_le_sum fun i _ => le_abs_self (f_post i))
  have hr : flipRadius s f_post = fanMargin s f_post / grossMass s f_post := by
    unfold flipRadius kappa
    rw [inv_div]
  rw [hr, lt_div_iff₀ hG] at hε
  intro δ hadm
  have hlow : fanMargin s f_post - ε * grossMass s f_post ≤
      fanMargin s (fun i => f_post i + δ i) := by
    unfold fanMargin grossMass
    rw [Finset.sum_add_distrib, Finset.mul_sum, sub_eq_add_neg, ← Finset.sum_neg_distrib]
    exact add_le_add_right (Finset.sum_le_sum fun i hi => by linarith [(abs_le.mp (hadm i hi)).1]) _
  linarith

inductive SynthesisOutcome {p m d q : ℕ} (A : Matrix (Fin p) (Fin d) ℝ) (τ : Fin p → ℝ)
    (K0 : Matrix (Fin m) (Fin d) ℝ) (E : List (MonotoneEdge q)) (lo hi : Fin q → ℤ) where
  | infeasible (cert : InfeasibilityCert A τ K0 E lo hi)
  | certifiedEdit (Δw : Fin d → ℝ) (lam : Fin p → ℝ) (μ : Fin m → ℝ)
      (kkt : NullSpaceKKTCert A τ K0 Δw lam μ)
      (r : Fin q → ℤ) (hmon : Feasible E lo hi r)

inductive PipelineOutcome {O : Type u} {F : Type v} {X : Type w} [DecidableEq F] [Fintype F]
    {p m d q : ℕ} (V : NativeVerifier O F X) (o : O)
    (A : Matrix (Fin p) (Fin d) ℝ) (τ : Fin p → ℝ) (K0 : Matrix (Fin m) (Fin d) ℝ)
    (E : List (MonotoneEdge q)) (lo hi : Fin q → ℤ) where
  | refuted (e : Σ o' : O, LResult V.region V.Claim o')
      (y : X) (hy : y ∈ V.region e.1) (hn : ¬ V.Claim e.1 y)
  | refused (o' : O) (K_final : Finset F) (hnotcert : ¬ V.cert K_final o')
  | infeasibleWithCertificate
      (hclaim : ∀ x ∈ V.region o, V.Claim o x)
      (cert : InfeasibilityCert A τ K0 E lo hi)
  | appliedWithCertifiedMarginAndBasin
      (hclaim : ∀ x ∈ V.region o, V.Claim o x)
      (Δw : Fin d → ℝ) (lam : Fin p → ℝ) (μ : Fin m → ℝ)
      (kkt : NullSpaceKKTCert A τ K0 Δw lam μ)
      (r : Fin q → ℤ) (hmon : Feasible E lo hi r)

noncomputable def runPipeline {O : Type u} {F : Type v} {X : Type w} [DecidableEq F] [Fintype F]
    {p m d q : ℕ}
    (V : NativeVerifier O F X) (proposer : ExternalProposer O F)
    (hloc : Local (nativeProblem V)) (htot : ∀ K o, ¬ IsExhaust (V.nativeAttempt K o))
    (K : Finset F) (o : O)
    (A : Matrix (Fin p) (Fin d) ℝ) (τ : Fin p → ℝ) (K0 : Matrix (Fin m) (Fin d) ℝ)
    (E : List (MonotoneEdge q)) (lo hi : Fin q → ℤ)
    (syn : SynthesisOutcome A τ K0 E lo hi) :
    PipelineOutcome V o A τ K0 E lo hi :=
  match runStage1 V proposer hloc htot K o with
  | .refuted e y hy hn => PipelineOutcome.refuted e y hy hn
  | .refused o' K_final hnc => PipelineOutcome.refused o' K_final hnc
  | .certified hclaim =>
    match syn with
    | .infeasible cert => PipelineOutcome.infeasibleWithCertificate hclaim cert
    | .certifiedEdit Δw lam μ kkt r hmon =>
      PipelineOutcome.appliedWithCertifiedMarginAndBasin hclaim Δw lam μ kkt r hmon

/-- **End-to-End Soundness Invariant (No Silent Violation under Arbitrary External Proposers):** -/
theorem pipeline_never_silent_violation
    {O : Type u} {F : Type v} {X : Type w} [DecidableEq F] [Fintype F] {p m d q : ℕ}
    (V : NativeVerifier O F X) (proposer : ExternalProposer O F)
    (hloc : Local (nativeProblem V)) (htot : ∀ K o, ¬ IsExhaust (V.nativeAttempt K o))
    (K : Finset F) (o : O)
    (A : Matrix (Fin p) (Fin d) ℝ) (τ : Fin p → ℝ) (K0 : Matrix (Fin m) (Fin d) ℝ)
    (E : List (MonotoneEdge q)) (lo hi : Fin q → ℤ)
    (syn : SynthesisOutcome A τ K0 E lo hi) :
    match runPipeline V proposer hloc htot K o A τ K0 E lo hi syn with
    | .refuted e _ _ _ => ∀ K' : Finset F, ¬ V.cert K' e.1
    | .refused o' K_final _ => ¬ V.cert K_final o'
    | .infeasibleWithCertificate _ _ =>
        (∀ x ∈ V.region o, V.Claim o x) ∧
        ((¬ ∃ w : Fin d → ℝ, ValidEdit A τ K0 w) ∨ (¬ ∃ r : Fin q → ℤ, Feasible E lo hi r))
    | .appliedWithCertifiedMarginAndBasin _ Δw lam _ _ r _ =>
        (∀ x ∈ V.region o, V.Claim o x) ∧
        ValidEdit A τ K0 Δw ∧
        Δw ⬝ᵥ Δw = lam ⬝ᵥ τ ∧
        (∀ w : Fin d → ℝ, ValidEdit A τ K0 w → Δw ⬝ᵥ Δw ≤ w ⬝ᵥ w ∧ (w ⬝ᵥ w = Δw ⬝ᵥ Δw → w = Δw)) ∧
        Feasible E lo hi r := by
  unfold runPipeline
  cases runStage1 V proposer hloc htot K o with
  | refuted e y hy hn => exact stage1_refuted_permanent V e y hy hn
  | refused o' K_final hnc => exact hnc
  | certified hclaim =>
    cases syn with
    | infeasible cert => exact ⟨hclaim, infeasibilityCert_sound cert⟩
    | certifiedEdit Δw lam μ kkt r hmon =>
      exact ⟨hclaim, kkt.feas, kkt_norm_sq_eq_dual_val kkt,
        fun w hw => kkt_min_norm_and_unique kkt hw, hmon⟩

/-- **Exact 3-Way Closed Trichotomy:** -/
theorem pipeline_closed_trichotomy
    {O : Type u} {F : Type v} {X : Type w} [DecidableEq F] [Fintype F] {p m d q : ℕ}
    (V : NativeVerifier O F X) (proposer : ExternalProposer O F)
    (hloc : Local (nativeProblem V)) (htot : ∀ K o, ¬ IsExhaust (V.nativeAttempt K o))
    (K : Finset F) (o : O)
    (hnp : (lrun (maskedProblem V proposer) K [o] []).2.2.1 = [])
    (A : Matrix (Fin p) (Fin d) ℝ) (τ : Fin p → ℝ) (K0 : Matrix (Fin m) (Fin d) ℝ)
    (E : List (MonotoneEdge q)) (lo hi : Fin q → ℤ)
    (syn : SynthesisOutcome A τ K0 E lo hi) :
    (∃ e y hy hn, runPipeline V proposer hloc htot K o A τ K0 E lo hi syn =
        PipelineOutcome.refuted e y hy hn) ∨
      (∃ hclaim cert, runPipeline V proposer hloc htot K o A τ K0 E lo hi syn =
        PipelineOutcome.infeasibleWithCertificate hclaim cert) ∨
      (∃ hclaim Δw lam μ kkt r hmon, runPipeline V proposer hloc htot K o A τ K0 E lo hi syn =
        PipelineOutcome.appliedWithCertifiedMarginAndBasin hclaim Δw lam μ kkt r hmon) := by
  unfold runPipeline
  rcases runStage1_no_refusal_of_empty_pending V proposer hloc htot K o hnp with
      ⟨hclaim, hcert⟩ | ⟨e, y, hy, hn, href⟩
  · rw [hcert]
    cases syn with
    | infeasible cert => exact Or.inr (Or.inl ⟨hclaim, cert, rfl⟩)
    | certifiedEdit Δw lam μ kkt r hmon =>
      exact Or.inr (Or.inr ⟨hclaim, Δw, lam, μ, kkt, r, hmon, rfl⟩)
  · rw [href]
    exact Or.inl ⟨e, y, hy, hn, rfl⟩

/-- **Mutual Exclusivity of Certified Outcomes:** -/
theorem pipeline_outcomes_mutually_exclusive
    {O : Type u} {F : Type v} {X : Type w} [DecidableEq F] [Fintype F] {p m d q : ℕ}
    (V : NativeVerifier O F X) (o : O)
    (A : Matrix (Fin p) (Fin d) ℝ) (τ : Fin p → ℝ) (K0 : Matrix (Fin m) (Fin d) ℝ)
    (E : List (MonotoneEdge q)) (lo hi : Fin q → ℤ) :
    (¬ ((∀ x ∈ V.region o, V.Claim o x) ∧ ∃ y ∈ V.region o, ¬ V.Claim o y)) ∧
      (¬ ((∃ w : Fin d → ℝ, ValidEdit A τ K0 w) ∧ (∃ r : Fin q → ℤ, Feasible E lo hi r) ∧
        Nonempty (InfeasibilityCert A τ K0 E lo hi))) := by
  refine ⟨?_, ?_⟩
  · rintro ⟨hall, y, hy, hny⟩; exact hny (hall y hy)
  · rintro ⟨⟨w, hw⟩, ⟨r, hr⟩, ⟨cert⟩⟩
    exact validEdit_and_infeasibilityCert_exclusive w hw r hr cert

/-- **Full Post-Edit Stability Package for an Applied Pipeline Run:** -/
theorem pipeline_applied_full_stability_package
    {O : Type u} {F : Type v} {X : Type w} [DecidableEq F] [Fintype F]
    {p m d q : ℕ} {B ι : Type*}
    (V : NativeVerifier O F X) (proposer : ExternalProposer O F)
    (hloc : Local (nativeProblem V)) (htot : ∀ K o, ¬ IsExhaust (V.nativeAttempt K o))
    (K : Finset F) (o : O)
    (A : Matrix (Fin p) (Fin d) ℝ) (τ : Fin p → ℝ) (K0 : Matrix (Fin m) (Fin d) ℝ)
    (E : List (MonotoneEdge q)) (lo hi : Fin q → ℤ)
    (syn : SynthesisOutcome A τ K0 E lo hi)
    (hclaim : ∀ x ∈ V.region o, V.Claim o x)
    (Δw : Fin d → ℝ) (lam : Fin p → ℝ) (μ : Fin m → ℝ)
    (kkt : NullSpaceKKTCert A τ K0 Δw lam μ)
    (r : Fin q → ℤ) (hmon : Feasible E lo hi r)
    (hrun : runPipeline V proposer hloc htot K o A τ K0 E lo hi syn =
      PipelineOutcome.appliedWithCertifiedMarginAndBasin hclaim Δw lam μ kkt r hmon)
    (F_dyn : ℕ → B → EuclideanSpace ℝ (Fin d) → EuclideanSpace ℝ (Fin d))
    (b b' : ℕ → B) (z z' : ℕ → EuclideanSpace ℝ (Fin d))
    (obs : EuclideanSpace ℝ (Fin d) → ℝ) (L K_m θ : ℝ) (T : ℕ)
    (hL : 0 ≤ L) (hK : 0 ≤ K_m)
    (hinit : z' 0 - z 0 = WithLp.toLp 2 Δw)
    (hz : ∀ t < T, z (t + 1) = F_dyn t (b t) (z t))
    (hz' : ∀ t < T, z' (t + 1) = F_dyn t (b' t) (z' t))
    (hcfg : ∀ t < T, b' t = b t)
    (hFlip : ∀ t < T, ∀ u v, ‖F_dyn t (b t) u - F_dyn t (b t) v‖ ≤ L * ‖u - v‖)
    (hmlip : ∀ u v, |obs u - obs v| ≤ K_m * ‖u - v‖)
    (hclear : ∀ t ≤ T, K_m * L ^ t * Real.sqrt (lam ⬝ᵥ τ) < |obs (z t) - θ|)
    (j : Fin p) (hτ : 0 < τ j)
    (s : Finset ι) (f_post : ι → ℝ) (hfan : A.mulVec Δw j ≤ fanMargin s f_post)
    {ε : ℝ} (hε : ε < flipRadius s f_post) :
    (∀ x ∈ V.region o, V.Claim o x) ∧
      ValidEdit A τ K0 Δw ∧
      Δw ⬝ᵥ Δw = lam ⬝ᵥ τ ∧
      (∀ w : Fin d → ℝ, ValidEdit A τ K0 w → Δw ⬝ᵥ Δw ≤ w ⬝ᵥ w ∧ (w ⬝ᵥ w = Δw ⬝ᵥ Δw → w = Δw)) ∧
      Feasible E lo hi r ∧
      (∀ t ≤ T, (θ ≤ obs (z' t) ↔ θ ≤ obs (z t))) ∧
      (NoEventOnWindow (fun t => obs (z t)) θ 0 (T + 1) →
        NoEventOnWindow (fun t => obs (z' t)) θ 0 (T + 1)) ∧
      (∀ δ : ι → ℝ, AdmissibleRel s f_post ε δ →
        0 < fanMargin s (fun i => f_post i + δ i)) := by
  have hnv := pipeline_never_silent_violation V proposer hloc htot K o A τ K0 E lo hi syn
  rw [hrun] at hnv
  rcases hnv with ⟨hcl, hval, hnorm, hmin, hfe⟩
  have hbas := certified_edit_preserves_basin_lipschitz kkt F_dyn b b' z z' obs L K_m θ T hL hK
    hinit hz hz' hcfg hFlip hmlip hclear
  exact ⟨hcl, hval, hnorm, hmin, hfe, hbas.1, hbas.2,
    certified_edit_preserves_control_fan hval j hτ s f_post hfan hε⟩

end ProposeVerifyEditPipeline

end StandaloneProofs.ModelEditingAndSafety.ExactGramWeightEditingAndFarkasDichotomy
