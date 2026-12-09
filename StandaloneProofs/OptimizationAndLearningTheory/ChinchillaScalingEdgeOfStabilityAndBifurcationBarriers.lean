import Mathlib

/-!
# Chinchilla Compute-Optimal Scaling, Edge-of-Stability, Stochastic Noether Drift & Decision-Topology Bifurcation Barriers

A strictly self-contained Lean 4 formalization unifying four foundational analytical laws of
large-scale neural training, optimization dynamics, and decision-boundary phase transitions:

1. **Chinchilla Compute-Optimal Scaling & Lifecycle Inference Shift (`Section 1`):**
   - Weighted AM-GM / Young inequality with exact equality `iff` (`weighted_amgm_two`).
   - Exact closed-form compute-optimal parameter and token counts `(chinchillaOptN, chinchillaOptD)`
     under `κ N D = C`, global optimality and uniqueness `iff` (`chinchilla_reducible_ge_min_and_iff`,
     `chinchilla_optimality_iff_unique_opt`, `chinchilla_full_loss_optimality_iff`), power-law
     compute scaling (`chinchilla_power_law_scaling`), and symmetric square-root scaling
     (`chinchilla_symmetric_sqrt_scaling`).
   - Exact asymmetric over-training excess ratio (`chinchilla_general_asymmetric_excess_ratio`),
     exact symmetric excess `(r^{α/2} - r^{-α/2})² / 2`
     (`chinchilla_symmetric_overtraining_excess_exact`), strict positivity iff `r ≠ 1`, and exact
     `r ↔ r⁻¹` reciprocal symmetry (`chinchilla_overtraining_excess_reciprocal_symmetry`).
   - Inference-adjusted lifecycle compute `C_tot = κ N D + c_inf N T_inf`: exact calculus derivative
     (`inferenceLoss_hasDerivAt`), scaled-slope identity (`inferenceScaledSlope_eq_mul_slope`),
     strict monotonicity in both `N` and `T_inf`, Fermat shift corollary, and IVT existence and
     uniqueness of the global minimizer `N*(T_inf) < N*(0)`
     (`inference_exists_unique_global_min_lt_chinchillaOptN`).
2. **Exact `L`-Smooth Descent, `2 / L` Edge-of-Stability Trichotomy & Polyak–Łojasiewicz Unification (`Section 2`):**
   - Exact `L`-smooth descent lemma (`lsmooth_descent_lemma`), strict descent on `(0, 2 / L)`
     (`lsmooth_strict_descent_of_lt_two_div`), and unique optimality of `η = 1 / L`
     (`lsmooth_optimal_step_descent`).
   - Exact 3-regime Edge-of-Stability bifurcation trichotomy at `η = 2 / L`
     (`edge_of_stability_trichotomy`: geometric convergence for `0 < η < 2/L`, exact 2-period
     oscillation for `η = 2/L`, divergence to `+∞` for `η > 2/L`), instantiated to cellular sheaf
     Laplacian consensus (`sheafLaplacian_edge_of_stability_bifurcation`).
   - Polyak–Łojasiewicz (PL) 1-step contraction, automatic `μ ≤ L` compatibility (`pl_mu_le_L`),
     global geometric convergence (`pl_geometric_convergence`,
     `pl_optimal_step_geometric_convergence`), and unified PL bridges to associative-memory key
     frames (`kaczmarz_frame_pl_geometric_convergence`) and forced cellular-sheaf disagreement
     energies with nontrivial gauge kernel `H⁰` and cohomology floor `H¹`
     (`sheaf_forced_energy_pl_unification`).
3. **Exact Finite-Batch Stochastic-Noise `O(η²)` Noether Imbalance Drift (`Section 3`):**
   - Matrix bias–variance identities (`second_moment_right_bias_variance`,
     `second_moment_left_bias_variance`) and cyclic noise-covariance trace equality
     (`trace_rightNoiseCov_eq_trace_leftNoiseCov`).
   - Exact finite-batch weight-decayed SGD Gram-imbalance drift
     (`sgd_expected_gramImbalance_exact`), global-minimum pure-noise drift
     (`sgd_global_minimum_noise_noether_drift`), equal-isotropic self-balancing contraction
     (`sgd_isotropic_noise_self_balancing_contraction`), rectangular aspect-ratio symmetry breaking
     off the Frobenius-minimal balanced manifold (`sgd_rectangular_aspect_ratio_breaking`),
     exact aspect-ratio-skewed noise equilibrium `n Bᵀ B = m A Aᵀ`
     (`sgd_rectangular_noise_equilibrium_iff`), and an explicit 2-sample breaking witness
     (`sgd_noise_breaks_balanced_global_min_witness`).
4. **Decision-Topology Bifurcation Barriers, Mandatory `≥ log 2` Cross-Entropy Floor & Max-Margin Robustness (`Section 4`):**
   - Local Čech-nerve and boundary-adjacency constancy on positive-margin metric parameter basins
     via the tube lemma (`local_nerve_constancy_on_positive_margin_basin`) and explicit Lipschitz
     basin radius `ρ = η₀ / (2 L_θ)` (`lipschitz_parameter_basin_nerve_constancy`).
   - Exact top-1 minus top-2 margin `topTwoMargin` characterization of top-place ties
     (`topTwoMargin_eq_zero_iff_top_tie`), universal `≥ log 2` cross-entropy barrier at any tie
     (`ceLoss_ge_log_two_of_topTwoMargin_eq_zero`), and IVT-enforced mandatory zero-margin and
     `≥ log 2` cross-entropy crossing along any continuous parameter trajectory that flips a label,
     alters any Čech decision simplex, or changes any restricted boundary adjacency
     (`continuous_path_label_flip_hits_zero_margin_and_ce_barrier`,
     `mandatory_cech_nerve_bifurcation_barrier`,
     `mandatory_boundary_adj_bifurcation_barrier`).
   - Implicit max-margin robustness bridge: open safety-ball expansion
     (`max_margin_open_ball_strictWinner`), monotone growth of metric-cover stability radius
     (`coverStabilityRadius_strict_mono_of_margin_gain`), bounded-weight contrast-fan condition
     number ceiling `κ ≤ 2 R_w R_x / η` and flip-radius floor
     (`max_margin_bounds_cancellation_and_flipRadius`), and post-bifurcation exponential
     cross-entropy decay `ceLoss s y ≤ log(1 + (C - 1) exp(-η))`
     (`ceLoss_upper_bound_of_positive_margin`).

## Prior Art & Attribution

- **Polyak–Łojasiewicz Linear Convergence:** Boris T. Polyak (1963), *"Gradient methods for the
  minimization of functionals"*, *USSR Computational Mathematics and Mathematical Physics* 3(4),
  pp. 864–878 — Polyak–Łojasiewicz (PL) inequality and linear convergence of gradient descent.
- **Matrix Factorization Balancedness & Noether Dynamics:** Simon S. Du, Wei Hu, and Jason D. Lee
  (NeurIPS 2018), *"Algorithmic Regularization in Learning Deep Homogeneous Models: Layers are
  Automatically Balanced"* — continuous gradient-flow balancedness invariant
  `Bᵀ B - A Aᵀ = const`; Hidenori Tanaka and Daniel Kunin (NeurIPS 2021), *"Noether's Learning
  Dynamics: Role of Symmetry Breaking in Neural Networks"* — continuous Noether conservation laws
  and discrete-step kinetic symmetry breaking (`O(η²)` Noether drift).
- **Edge of Stability:** Jeremy M. Cohen, Simran Kaur, Yuanzhi Li, J. Zico Kolter, and Ameet
  Talwalkar (ICLR 2021), *"Gradient Descent on Neural Networks Typically Occurs at the Edge of
  Stability"* — `2 / η` sharpness stability boundary.
- **Cellular Sheaf Spectral Consensus:** Jakob Hansen and Robert Ghrist (2019), *"Toward a
  Spectral Theory of Cellular Sheaves"*, and (2021), *"Opinion dynamics on discourse sheaves"*,
  *SIAM Journal on Applied Mathematics* 81(5), pp. 2033–2060 — cellular sheaf Laplacians,
  cohomology `H¹` disagreement obstructions, and consensus dynamics.
- **Chinchilla & Inference-Adjusted Scaling Laws:** Jordan Hoffmann et al. (DeepMind, 2022,
  `arXiv:2203.15556`), *"Training Compute-Optimal Large Language Models"* — power-law loss
  `L(N, D) = E + A N^{-α} + B D^{-β}` under compute constraint `C = 6 N D`; Nikhil Sardana,
  Jacob Portes, Sasha Doubov, and Jonathan Frankle (ICML 2024, `arXiv:2401.00448`), *"Beyond
  Chinchilla-Optimal: Accounting for Inference in Language Model Scaling Laws"* — lifecycle
  compute allocation incorporating inference demand `T_inf`.
- **Grokking, Implicit Max-Margin Bias & Decision-Region Topology:** Alethea Power, Yuri Burda,
  Harri Edwards, Igor Babuschkin, and Vedant Misra (2022, `arXiv:2201.02177`), *"Grokking:
  Generalization Beyond Overfitting on Small Algorithmic Datasets"*; Daniel Soudry, Elad Hoffer,
  Mor Shpigel Nacson, Suriya Gunasekar, and Nathan Srebro (JMLR 2018, `arXiv:1710.10345`),
  *"The Implicit Bias of Gradient Descent on Separable Data"*; Kaifeng Lyu and Jian Li
  (ICLR 2020, `arXiv:1906.05890`), *"Gradient Descent Maximizes the Margin of Homogeneous Neural
  Networks"*; Gregory Naitzat, Andrey Zhitnikov, and Lek-Heng Lim (JMLR 2020, `arXiv:2004.06093`),
  *"Topology of Deep Neural Networks"*.

## Scope & Non-Claims

- **Chinchilla & Lifecycle Scaling:** Formalizes exact algebraic and calculus properties of the
  parametric power-law loss surface `L(N, D) = E + A N^{-α} + B D^{-β}` under exact compute
  constraints `κ N D = C` and `C_tot = κ N D + c_inf N T_inf`. Does not derive empirical power-law
  exponents `(α, β)` from neural network training dynamics or data-manifold distributions.
- **Edge of Stability, PL & Stochastic Noether Drift:** Applies to smooth finite-dimensional
  matrix factorizations `W = B A`, `L`-smooth quadratic/PL objectives, and finite mini-batch
  gradient distributions. Continuous Noether invariants hold exactly for gradient flow (`η → 0`)
  and break at exact `O(η²)` for finite-step SGD; does not model adaptive coordinatewise
  optimizers (Adam/RMSProp) or non-smooth ReLU kinks.
- **Decision-Topology Bifurcation Barriers:** Applies to continuous real-valued score maps
  `f : Θ → X → Fin C → ℝ` (`C ≥ 2`), compact evaluation domains, and Lipschitz metric ball covers.
  Certifies that any continuous parameter path crossing a decision-topology change must pass
  through a zero-margin tie with cross-entropy `≥ log 2`, and that normalized margin bounds
  input safety radii and linear-readout cancellation condition numbers; does not prove that a
  specific optimizer (such as AdamW) achieves grokking or converges to a max-margin solution.
-/

namespace StandaloneProofs.OptimizationAndLearningTheory.ChinchillaScalingEdgeOfStabilityAndBifurcationBarriers

set_option autoImplicit false

open scoped BigOperators Matrix
open Finset Metric Filter Topology

/-! ## Section 0: Self-Contained Algebraic, Sheaf, Matrix & Metric-Cover Primitives -/

section SelfContainedPrimitives

/-! ### 0.1 Directed Graphs & Finite-Dimensional Cellular Sheaves -/

/-- A finite directed graph specified by edge source and target maps. -/
structure DirGraph (V E : Type*) where
  src : E → V
  tgt : E → V

/-- A finite-dimensional real linear-restriction cellular sheaf on a directed graph `G`. -/
structure CellularSheaf {V E : Type*} (G : DirGraph V E) where
  vDim : V → ℕ
  eDim : E → ℕ
  resSrc : ∀ e : E, (Fin (vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (eDim e) → ℝ)
  resTgt : ∀ e : E, (Fin (vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (eDim e) → ℝ)

section SheafCore

variable {V E : Type*} {G : DirGraph V E}

/-- Total vertex-stalk 0-cochain Hilbert space `C⁰(G; F) = ⨁_v ℝ^{vDim v}`. -/
abbrev C0 (F : CellularSheaf G) := EuclideanSpace ℝ (Σ v : V, Fin (F.vDim v))

/-- Total edge-stalk 1-cochain Hilbert space `C¹(G; F) = ⨁_e ℝ^{eDim e}`. -/
abbrev C1 (F : CellularSheaf G) := EuclideanSpace ℝ (Σ e : E, Fin (F.eDim e))

/-- Extract the local vertex stalk vector of a 0-cochain `φ` at vertex `v`. -/
def stalkAt (F : CellularSheaf G) (φ : C0 F) (v : V) : Fin (F.vDim v) → ℝ :=
  fun i => φ ⟨v, i⟩

/-- Sheaf coboundary operator `δ₀ : C⁰(G; F) →ₗ[ℝ] C¹(G; F)`:
`(δ₀ φ)_e = ρ_{tgt(e) ◁ e}(φ_{tgt(e)}) - ρ_{src(e) ◁ e}(φ_{src(e)})`. -/
noncomputable def δ0 (F : CellularSheaf G) : C0 F →ₗ[ℝ] C1 F where
  toFun φ :=
    (EuclideanSpace.equiv (Σ e : E, Fin (F.eDim e)) ℝ).symm (fun p =>
      F.resTgt p.1 (stalkAt F φ (G.tgt p.1)) p.2 -
        F.resSrc p.1 (stalkAt F φ (G.src p.1)) p.2)
  map_add' φ ψ := by
    ext ⟨e, i⟩
    have hadd_t : stalkAt F (φ + ψ) (G.tgt e) = stalkAt F φ (G.tgt e) + stalkAt F ψ (G.tgt e) := rfl
    have hadd_s : stalkAt F (φ + ψ) (G.src e) = stalkAt F φ (G.src e) + stalkAt F ψ (G.src e) := rfl
    change F.resTgt e (stalkAt F (φ + ψ) (G.tgt e)) i -
        F.resSrc e (stalkAt F (φ + ψ) (G.src e)) i =
      (F.resTgt e (stalkAt F φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i) +
      (F.resTgt e (stalkAt F ψ (G.tgt e)) i - F.resSrc e (stalkAt F ψ (G.src e)) i)
    rw [hadd_t, hadd_s, map_add, map_add]
    simp only [Pi.add_apply]
    ring
  map_smul' c φ := by
    ext ⟨e, i⟩
    have hsmul_t : stalkAt F (c • φ) (G.tgt e) = c • stalkAt F φ (G.tgt e) := rfl
    have hsmul_s : stalkAt F (c • φ) (G.src e) = c • stalkAt F φ (G.src e) := rfl
    change F.resTgt e (stalkAt F (c • φ) (G.tgt e)) i -
        F.resSrc e (stalkAt F (c • φ) (G.src e)) i =
      c * (F.resTgt e (stalkAt F φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i)
    rw [hsmul_t, hsmul_s, map_smul, map_smul]
    simp only [Pi.smul_apply, smul_eq_mul]
    ring

/-- Global sections `H⁰(G; F) = ker δ₀`. -/
noncomputable def H0 (F : CellularSheaf G) : Submodule ℝ (C0 F) :=
  LinearMap.ker (δ0 F)

variable [Fintype V] [Fintype E]

/-- Adjoint codifferential `δ₀ᵀ : C¹(G; F) →ₗ[ℝ] C⁰(G; F)`. -/
noncomputable def δ0Adjoint (F : CellularSheaf G) : C1 F →ₗ[ℝ] C0 F :=
  LinearMap.adjoint (δ0 F)

/-- Sheaf Laplacian `L_F = δ₀ᵀ ∘ δ₀ : C⁰(G; F) →ₗ[ℝ] C⁰(G; F)`. -/
noncomputable def sheafLaplacian (F : CellularSheaf G) : C0 F →ₗ[ℝ] C0 F :=
  (δ0Adjoint F).comp (δ0 F)

/-- Harmonic 1-cochains `Harmonic1 F = ker δ₀ᵀ` (orthogonal to all coboundaries). -/
noncomputable def Harmonic1 (F : CellularSheaf G) : Submodule ℝ (C1 F) :=
  LinearMap.ker (δ0Adjoint F)

theorem harmonic1_eq_range_ortho (F : CellularSheaf G) :
    Harmonic1 F = (LinearMap.range (δ0 F))ᗮ := by
  ext ω
  rw [Harmonic1, LinearMap.mem_ker, Submodule.mem_orthogonal]
  constructor
  · intro hker y hy
    rcases hy with ⟨φ, rfl⟩
    rw [← LinearMap.adjoint_inner_right, show LinearMap.adjoint (δ0 F) ω = 0 from hker,
      inner_zero_right]
  · intro hortho
    apply ext_inner_left ℝ
    intro φ
    unfold δ0Adjoint
    rw [inner_zero_right, LinearMap.adjoint_inner_right]
    exact hortho (δ0 F φ) ⟨φ, rfl⟩

theorem inner_sheafLaplacian (F : CellularSheaf G) (φ ψ : C0 F) :
    inner ℝ φ (sheafLaplacian F ψ) = inner ℝ (δ0 F φ) (δ0 F ψ) := by
  change inner ℝ φ (LinearMap.adjoint (δ0 F) (δ0 F ψ)) = inner ℝ (δ0 F φ) (δ0 F ψ)
  exact LinearMap.adjoint_inner_right (δ0 F) φ (δ0 F ψ)

theorem sheafLaplacian_psd (F : CellularSheaf G) (φ : C0 F) :
    inner ℝ φ (sheafLaplacian F φ) = ‖δ0 F φ‖ ^ 2 ∧ 0 ≤ inner ℝ φ (sheafLaplacian F φ) := by
  rw [inner_sheafLaplacian, real_inner_self_eq_norm_sq]
  exact ⟨rfl, sq_nonneg _⟩

theorem ker_sheafLaplacian_eq_H0 (F : CellularSheaf G) :
    LinearMap.ker (sheafLaplacian F) = H0 F := by
  ext φ
  rw [LinearMap.mem_ker, H0, LinearMap.mem_ker]
  constructor
  · intro hL
    have h0 : ‖δ0 F φ‖ ^ 2 = 0 := by
      have hpsd := (sheafLaplacian_psd F φ).1
      rw [hL, inner_zero_right] at hpsd
      exact hpsd.symm
    exact norm_eq_zero.mp (sq_eq_zero_iff.mp h0)
  · intro hδ
    simp [sheafLaplacian, hδ]

theorem sheaf_hodge_min_l2 (F : CellularSheaf G) {ω : C1 F} {φ : C0 F} {h : C1 F}
    (hdecomp : ω = δ0 F φ + h) (hh : h ∈ Harmonic1 F) (ψ : C0 F) :
    ‖ω - δ0 F ψ‖ ^ 2 = ‖h‖ ^ 2 + ‖δ0 F (φ - ψ)‖ ^ 2 ∧
    ‖h‖ ^ 2 ≤ ‖ω - δ0 F ψ‖ ^ 2 ∧
    (‖ω - δ0 F ψ‖ ^ 2 = ‖h‖ ^ 2 ↔ δ0 F ψ = δ0 F φ) := by
  have hrew : ω - δ0 F ψ = δ0 F (φ - ψ) + h := by
    rw [hdecomp, map_sub]
    abel
  have hortho : inner ℝ (δ0 F (φ - ψ)) h = 0 := by
    rw [harmonic1_eq_range_ortho] at hh
    exact (Submodule.mem_orthogonal _ h).mp hh (δ0 F (φ - ψ)) ⟨φ - ψ, rfl⟩
  have hsplit : ‖ω - δ0 F ψ‖ ^ 2 = ‖δ0 F (φ - ψ)‖ ^ 2 + ‖h‖ ^ 2 := by
    rw [hrew, norm_add_sq_real, hortho]
    ring
  refine ⟨by linarith, by nlinarith [sq_nonneg ‖δ0 F (φ - ψ)‖], ?_⟩
  constructor
  · intro heq
    have h0 : ‖δ0 F (φ - ψ)‖ = 0 := sq_eq_zero_iff.mp (by linarith)
    have hsub0 : δ0 F φ - δ0 F ψ = 0 := by
      rw [← map_sub]
      exact norm_eq_zero.mp h0
    exact (sub_eq_zero.mp hsub0).symm
  · intro heq
    have hsub0 : δ0 F (φ - ψ) = 0 := by rw [map_sub, heq, sub_self]
    rw [hsplit, hsub0, norm_zero]
    ring

theorem sheafLaplacian_isSymmetric (F : CellularSheaf G) :
    (sheafLaplacian F).IsSymmetric := by
  intro φ ψ
  rw [real_inner_comm ψ (sheafLaplacian F φ), inner_sheafLaplacian, inner_sheafLaplacian,
    real_inner_comm]

theorem sheafLaplacian_eq_zero_of_mem_H0 (F : CellularSheaf G) {φ : C0 F} (hφ : φ ∈ H0 F) :
    sheafLaplacian F φ = 0 := by
  rw [← ker_sheafLaplacian_eq_H0 F] at hφ
  exact LinearMap.mem_ker.mp hφ

theorem sheafLaplacian_mem_H0_ortho (F : CellularSheaf G) (φ : C0 F) :
    sheafLaplacian F φ ∈ (H0 F)ᗮ := by
  rw [Submodule.mem_orthogonal]
  intro ψ hψ
  rw [← sheafLaplacian_isSymmetric F ψ φ, sheafLaplacian_eq_zero_of_mem_H0 F hψ, inner_zero_left]

/-- Orthonormal eigenbasis of the symmetric cellular sheaf Laplacian `L_F`. -/
noncomputable def sheafEigenbasis (F : CellularSheaf G) :
    OrthonormalBasis (Fin (Module.finrank ℝ (C0 F))) ℝ (C0 F) :=
  (sheafLaplacian_isSymmetric F).eigenvectorBasis rfl

/-- Real eigenvalues `μ_i` of the cellular sheaf Laplacian `L_F`. -/
noncomputable def sheafEigenvalues (F : CellularSheaf G) :
    Fin (Module.finrank ℝ (C0 F)) → ℝ :=
  (sheafLaplacian_isSymmetric F).eigenvalues rfl

theorem sheafLaplacian_apply_eigenbasis (F : CellularSheaf G)
    (i : Fin (Module.finrank ℝ (C0 F))) :
    sheafLaplacian F (sheafEigenbasis F i) = sheafEigenvalues F i • sheafEigenbasis F i :=
  (sheafLaplacian_isSymmetric F).apply_eigenvectorBasis rfl i

theorem sheafEigenvalues_nonneg (F : CellularSheaf G)
    (i : Fin (Module.finrank ℝ (C0 F))) :
    0 ≤ sheafEigenvalues F i := by
  have hnorm : ‖sheafEigenbasis F i‖ = 1 := (sheafEigenbasis F).orthonormal.1 i
  have hinner : inner ℝ (sheafEigenbasis F i) (sheafLaplacian F (sheafEigenbasis F i)) =
      sheafEigenvalues F i := by
    rw [sheafLaplacian_apply_eigenbasis, real_inner_smul_right, real_inner_self_eq_norm_sq, hnorm]
    ring
  rw [← hinner]
  exact (sheafLaplacian_psd F (sheafEigenbasis F i)).2

theorem sheafEigenbasis_mem_H0_ortho_of_ne_zero (F : CellularSheaf G)
    {i : Fin (Module.finrank ℝ (C0 F))} (hμ : sheafEigenvalues F i ≠ 0) :
    sheafEigenbasis F i ∈ (H0 F)ᗮ := by
  have heq : sheafEigenbasis F i =
      (sheafEigenvalues F i)⁻¹ • sheafLaplacian F (sheafEigenbasis F i) := by
    rw [sheafLaplacian_apply_eigenbasis, smul_smul, inv_mul_cancel₀ hμ, one_smul]
  rw [heq]
  exact Submodule.smul_mem _ _ (sheafLaplacian_mem_H0_ortho F (sheafEigenbasis F i))

theorem sheafLaplacian_repr_eigenbasis (F : CellularSheaf G) (φ : C0 F)
    (i : Fin (Module.finrank ℝ (C0 F))) :
    (sheafEigenbasis F).repr (sheafLaplacian F φ) i =
      sheafEigenvalues F i * (sheafEigenbasis F).repr φ i := by
  rw [OrthonormalBasis.repr_apply_apply, OrthonormalBasis.repr_apply_apply,
    ← sheafLaplacian_isSymmetric F (sheafEigenbasis F i) φ,
    sheafLaplacian_apply_eigenbasis, real_inner_smul_left]

theorem norm_sq_eq_sum_eigenbasis (F : CellularSheaf G) (φ : C0 F) :
    ‖φ‖ ^ 2 = ∑ i : Fin (Module.finrank ℝ (C0 F)), ((sheafEigenbasis F).repr φ i) ^ 2 := by
  rw [← (sheafEigenbasis F).repr.norm_map φ, EuclideanSpace.norm_sq_eq]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Real.norm_eq_abs, sq_abs]

theorem inner_sheafLaplacian_eq_sum_eigenbasis (F : CellularSheaf G) (φ : C0 F) :
    inner ℝ φ (sheafLaplacian F φ) =
      ∑ i : Fin (Module.finrank ℝ (C0 F)),
        sheafEigenvalues F i * ((sheafEigenbasis F).repr φ i) ^ 2 := by
  rw [← (sheafEigenbasis F).repr.inner_map_map φ (sheafLaplacian F φ),
    EuclideanSpace.inner_eq_star_dotProduct]
  simp only [dotProduct, star_trivial]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [sheafLaplacian_repr_eigenbasis]
  ring

theorem sheafEigenvalues_bounds_of_spectral_gap (F : CellularSheaf G) {lmin lmax : ℝ}
    (hgap : ∀ φ ∈ (H0 F)ᗮ,
      lmin * ‖φ‖ ^ 2 ≤ inner ℝ φ (sheafLaplacian F φ) ∧
      inner ℝ φ (sheafLaplacian F φ) ≤ lmax * ‖φ‖ ^ 2)
    {i : Fin (Module.finrank ℝ (C0 F))} (hμ : sheafEigenvalues F i ≠ 0) :
    lmin ≤ sheafEigenvalues F i ∧ sheafEigenvalues F i ≤ lmax := by
  have hmem := sheafEigenbasis_mem_H0_ortho_of_ne_zero F hμ
  have hnorm : ‖sheafEigenbasis F i‖ = 1 := (sheafEigenbasis F).orthonormal.1 i
  have hinner : inner ℝ (sheafEigenbasis F i) (sheafLaplacian F (sheafEigenbasis F i)) =
      sheafEigenvalues F i := by
    rw [sheafLaplacian_apply_eigenbasis, real_inner_smul_right, real_inner_self_eq_norm_sq, hnorm]
    ring
  have hb := hgap (sheafEigenbasis F i) hmem
  simp only [hnorm, one_pow, mul_one, hinner] at hb
  exact hb

/-- One discrete sheaf-diffusion consensus step `φ ↦ (I - η L_F) φ`. -/
noncomputable def sheafStep (F : CellularSheaf G) (η : ℝ) : C0 F →ₗ[ℝ] C0 F :=
  LinearMap.id - η • sheafLaplacian F

/-- One step of inhomogeneous gradient descent on `E_ω(φ) = (1/2) ‖δ₀ φ - ω‖²`:
`φ_{t+1} = φ_t - η (L_F φ_t - δ₀ᵀ ω)`. -/
noncomputable def forcedSheafStep (F : CellularSheaf G) (ω : C1 F) (η : ℝ) (φ : C0 F) : C0 F :=
  φ - η • (sheafLaplacian F φ - δ0Adjoint F ω)

end SheafCore

/-! ### 0.2 Matrix Factorization Frobenius Cost & Discrete Noether Defect Primitives -/

section MatrixFactorizationPrimitives

/-- Squared Frobenius norm of a real finite matrix: `‖M‖_F² = ∑ i, ∑ j, (M i j)²`. -/
def frobSq {p q : ℕ} (M : Matrix (Fin p) (Fin q) ℝ) : ℝ :=
  ∑ i : Fin p, ∑ j : Fin q, (M i j) ^ 2

/-- Combined low-rank Frobenius factor penalty `‖B‖_F² + ‖A‖_F²`. -/
def loraCost {m r n : ℕ} (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) : ℝ :=
  frobSq B + frobSq A

theorem frobSq_nonneg {p q : ℕ} (M : Matrix (Fin p) (Fin q) ℝ) : 0 ≤ frobSq M :=
  Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => sq_nonneg _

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

private theorem frobSq_mul_right_trace {m r : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (M : Matrix (Fin r) (Fin r) ℝ) :
    frobSq (B * M) = ((B.transpose * B) * (M * M.transpose)).trace := by
  rw [frobSq_eq_trace_transpose_mul, Matrix.transpose_mul, Matrix.mul_assoc,
    Matrix.trace_mul_comm M.transpose]
  simp only [Matrix.mul_assoc]

/-- Exact balanced-Gram quadratic surplus identity over `GL(r, ℝ)`. -/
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

/-- Every balanced factorization `Bᵀ B = A Aᵀ` globally minimizes `‖B G‖_F² + ‖G⁻¹ A‖_F²` over `GL(r, ℝ)`. -/
theorem balanced_gram_global_min {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (hbal : B.transpose * B = A * A.transpose)
    (G : (Matrix (Fin r) (Fin r) ℝ)ˣ) :
    loraCost B A ≤ loraCost (B * G.val) (G.inv * A) := by
  rw [balanced_gram_surplus_identity B A hbal G]
  linarith [frobSq_nonneg (B * (G.val - G.inv.transpose))]

/-- Gram imbalance tensor `I(B, A) = Bᵀ B - A Aᵀ` measuring departure from the balanced manifold. -/
def gramImbalance {m r n : ℕ} (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    Matrix (Fin r) (Fin r) ℝ :=
  Bᵀ * B - A * Aᵀ

/-- One-step weight-decayed factorized gradient descent update on `B`. -/
def gdWeightDecayStepB {m r n : ℕ} (η lam : ℝ) (G : Matrix (Fin m) (Fin n) ℝ)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    Matrix (Fin m) (Fin r) ℝ :=
  (1 - η * lam) • B - η • (G * Aᵀ)

/-- One-step weight-decayed factorized gradient descent update on `A`. -/
def gdWeightDecayStepA {m r n : ℕ} (η lam : ℝ) (G : Matrix (Fin m) (Fin n) ℝ)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    Matrix (Fin r) (Fin n) ℝ :=
  (1 - η * lam) • A - η • (Bᵀ * G)

/-- Exact discrete-step weight-decayed `O(η²)` Noether defect identity. -/
theorem discrete_gd_weightDecay_noether_defect_exact {m r n : ℕ} (η lam : ℝ)
    (G : Matrix (Fin m) (Fin n) ℝ)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    gramImbalance (gdWeightDecayStepB η lam G B A) (gdWeightDecayStepA η lam G B A) =
      ((1 - η * lam) ^ 2) • gramImbalance B A +
        (η ^ 2) • (A * Gᵀ * G * Aᵀ - Bᵀ * G * Gᵀ * B) := by
  unfold gramImbalance gdWeightDecayStepB gdWeightDecayStepA
  ext i j
  simp only [Matrix.transpose_sub, Matrix.transpose_smul, Matrix.transpose_mul,
    Matrix.transpose_transpose, Matrix.sub_mul, Matrix.mul_sub, Matrix.smul_mul, Matrix.mul_smul,
    Matrix.mul_assoc, Matrix.sub_apply, Matrix.add_apply, Matrix.smul_apply, smul_eq_mul]
  ring

end MatrixFactorizationPrimitives

/-! ### 0.3 Multi-Class Margins, Metric Ball Covers & Signed Contrast-Fan Condition Numbers -/

section MarginAndFanPrimitives

/-- Multi-class strict winner predicate: `s y x` strictly beats every rival `j ≠ y`. -/
def IsStrictWinner {E Y : Type*} (s : Y → E → ℝ) (y : Y) (x : E) : Prop :=
  ∀ j : Y, j ≠ y → s j x < s y x

/-- Multi-class winner margin `min_{j ≠ y} (s_y(x) - s_j(x))` on a finite class set `Y`. -/
noncomputable def winnerMargin {E Y : Type*} [Fintype Y] [DecidableEq Y]
    (s : Y → E → ℝ) (y : Y) (hy : (Finset.univ.erase y).Nonempty) (x : E) : ℝ :=
  (Finset.univ.erase y).inf' hy (fun j => s y x - s j x)

theorem multiclass_winnerMargin_pos_iff {E Y : Type*} [Fintype Y] [DecidableEq Y]
    (s : Y → E → ℝ) (y : Y) (hy : (Finset.univ.erase y).Nonempty) (x : E) :
    0 < winnerMargin s y hy x ↔ IsStrictWinner s y x := by
  unfold winnerMargin IsStrictWinner; rw [Finset.lt_inf'_iff]
  exact ⟨fun h j hj => by linarith [h j (Finset.mem_erase.mpr ⟨hj, Finset.mem_univ j⟩)],
    fun h j hj => by linarith [h j (Finset.mem_erase.mp hj).1]⟩

theorem multiclass_winnerMargin_lipschitz {E Y : Type*} [NormedAddCommGroup E]
    [Fintype Y] [DecidableEq Y]
    (s : Y → E → ℝ) (y : Y) (hy : (Finset.univ.erase y).Nonempty) {L_s : ℝ}
    (hLip : ∀ c : Y, ∀ x₁ x₂ : E, |s c x₁ - s c x₂| ≤ L_s * ‖x₁ - x₂‖) :
    ∀ x₁ x₂ : E, |winnerMargin s y hy x₁ - winnerMargin s y hy x₂| ≤ (2 * L_s) * ‖x₁ - x₂‖ := by
  have hone : ∀ a b : E, winnerMargin s y hy a - winnerMargin s y hy b ≤ (2 * L_s) * ‖a - b‖ := fun a b => by
    obtain ⟨j₀, hj₀, hmin⟩ := Finset.exists_mem_eq_inf' hy (fun j => s y b - s j b)
    have hle_a : winnerMargin s y hy a ≤ s y a - s j₀ a :=
      Finset.inf'_le (fun j => s y a - s j a) hj₀
    have hwb : winnerMargin s y hy b = s y b - s j₀ b := hmin
    linarith [(abs_le.mp (hLip y a b)).2, (abs_le.mp (hLip j₀ a b)).1]
  intro x₁ x₂; rw [abs_le]
  have h2 := hone x₂ x₁; rw [norm_sub_rev] at h2
  exact ⟨by linarith, hone x₁ x₂⟩

/-- A labeled family of closed metric balls indexed by `I`. -/
structure BallCover (E : Type*) [NormedAddCommGroup E] (Y I : Type*) where
  center : I → E
  radius : I → ℝ
  label : I → Y

/-- Per-ball certified Lipschitz margin slack `M_i(c_i) - L r_i`. -/
def ballSlack {E Y I : Type*} [NormedAddCommGroup E]
    (M : I → E → ℝ) (L : ℝ) (C : BallCover E Y I) (i : I) : ℝ :=
  M i (C.center i) - L * C.radius i

/-- Topological perturbation stability radius `min_{i ∈ S} (M_i(c_i) - L r_i)`. -/
noncomputable def coverStabilityRadius {E Y I : Type*} [NormedAddCommGroup E]
    (M : I → E → ℝ) (L : ℝ) (C : BallCover E Y I) (S : Finset I) (hS : S.Nonempty) : ℝ :=
  S.inf' hS (ballSlack M L C)

theorem coverStabilityRadius_le_ballSlack {E Y I : Type*} [NormedAddCommGroup E]
    (M : I → E → ℝ) (L : ℝ) (C : BallCover E Y I) (S : Finset I) (hS : S.Nonempty)
    {i : I} (hi : i ∈ S) :
    coverStabilityRadius M L C S hS ≤ ballSlack M L C i :=
  Finset.inf'_le (ballSlack M L C) hi

/-- Net margin `M = ∑_{i ∈ s} f_i` of a signed contribution fan on `s`. -/
def fanMargin {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, f i

/-- Gross fan mass `G = ∑_{i ∈ s} |f_i|`. -/
def grossMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, |f i|

/-- Gross-to-net cancellation condition number `κ = G / M`. -/
noncomputable def kappa {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  grossMass s f / fanMargin s f

/-- Sharp coordinatewise-relative no-flip radius `r* = κ⁻¹ = M / G`. -/
noncomputable def flipRadius {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  (kappa s f)⁻¹

/-- Bounded-weight contrast-fan condition number ceiling: `G ≤ 2 R_w R_x` and `κ ≤ 2 R_w R_x / M`. -/
theorem tied_lmhead_kappa_bound {n V : ℕ}
    (W_E : Fin V → (Fin n → ℝ)) (x : Fin n → ℝ) {R_E R_x : ℝ}
    (hRE_nn : 0 ≤ R_E) (hRx_nn : 0 ≤ R_x)
    (hWE : ∀ v : Fin V, ∑ i : Fin n, (W_E v i) ^ 2 ≤ R_E ^ 2)
    (hx : ∑ i : Fin n, (x i) ^ 2 ≤ R_x ^ 2)
    (a b : Fin V)
    (hM : 0 < fanMargin Finset.univ (fun i => (W_E a i - W_E b i) * x i)) :
    grossMass Finset.univ (fun i => (W_E a i - W_E b i) * x i) ≤ 2 * R_E * R_x ∧
      kappa Finset.univ (fun i => (W_E a i - W_E b i) * x i) ≤
        (2 * R_E * R_x) / fanMargin Finset.univ (fun i => (W_E a i - W_E b i) * x i) := by
  have hdiff_sq : ∑ i : Fin n, (W_E a i - W_E b i) ^ 2 ≤ (2 * R_E) ^ 2 := by
    have hna : ‖WithLp.toLp 2 (W_E a)‖ ≤ R_E := by
      have hsq : ‖WithLp.toLp 2 (W_E a)‖ ^ 2 ≤ R_E ^ 2 := by
        simpa [EuclideanSpace.norm_sq_eq, Real.norm_eq_abs, sq_abs] using hWE a
      nlinarith [norm_nonneg (WithLp.toLp 2 (W_E a))]
    have hnb : ‖WithLp.toLp 2 (W_E b)‖ ≤ R_E := by
      have hsq : ‖WithLp.toLp 2 (W_E b)‖ ^ 2 ≤ R_E ^ 2 := by
        simpa [EuclideanSpace.norm_sq_eq, Real.norm_eq_abs, sq_abs] using hWE b
      nlinarith [norm_nonneg (WithLp.toLp 2 (W_E b))]
    have htri : ‖WithLp.toLp 2 (W_E a) - WithLp.toLp 2 (W_E b)‖ ≤ 2 * R_E :=
      le_trans (norm_sub_le _ _) (by linarith)
    have hsq : ‖WithLp.toLp 2 (W_E a) - WithLp.toLp 2 (W_E b)‖ ^ 2 ≤ (2 * R_E) ^ 2 := by
      nlinarith [norm_nonneg (WithLp.toLp 2 (W_E a) - WithLp.toLp 2 (W_E b))]
    simpa [EuclideanSpace.norm_sq_eq, Real.norm_eq_abs, sq_abs] using hsq
  have hgross_sq :
      (grossMass Finset.univ (fun i => (W_E a i - W_E b i) * x i)) ^ 2 ≤ (2 * R_E * R_x) ^ 2 := by
    unfold grossMass
    have habs_eq :
        ∑ i : Fin n, |(W_E a i - W_E b i) * x i| =
          ∑ i : Fin n, |W_E a i - W_E b i| * |x i| :=
      Finset.sum_congr rfl (fun i _ => abs_mul _ _)
    rw [habs_eq]
    have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (Fin n))
      (fun i => |W_E a i - W_E b i|) (fun i => |x i|)
    simp_rw [sq_abs] at hcs
    have hprod : (∑ i : Fin n, (W_E a i - W_E b i) ^ 2) * (∑ i : Fin n, (x i) ^ 2) ≤
        (2 * R_E) ^ 2 * R_x ^ 2 :=
      mul_le_mul hdiff_sq hx (Finset.sum_nonneg (fun _ _ => sq_nonneg _)) (sq_nonneg _)
    have halg : (2 * R_E) ^ 2 * R_x ^ 2 = (2 * R_E * R_x) ^ 2 := by ring
    exact le_trans hcs (halg ▸ hprod)
  have hgross_le : grossMass Finset.univ (fun i => (W_E a i - W_E b i) * x i) ≤ 2 * R_E * R_x := by
    have hgnn : 0 ≤ grossMass Finset.univ (fun i => (W_E a i - W_E b i) * x i) :=
      Finset.sum_nonneg (fun _ _ => abs_nonneg _)
    nlinarith [mul_nonneg (mul_nonneg (by norm_num : (0 : ℝ) ≤ 2) hRE_nn) hRx_nn]
  have hkappa_le :
      kappa Finset.univ (fun i => (W_E a i - W_E b i) * x i) ≤
        (2 * R_E * R_x) / fanMargin Finset.univ (fun i => (W_E a i - W_E b i) * x i) := by
    unfold kappa
    exact div_le_div_of_nonneg_right hgross_le hM.le
  exact ⟨hgross_le, hkappa_le⟩

/-- Certified flip-radius lower floor for bounded-weight linear contrasts. -/
theorem tied_lmhead_flipRadius_floor {n V : ℕ}
    (W_E : Fin V → (Fin n → ℝ)) (x : Fin n → ℝ) {R_E R_x : ℝ}
    (hRE_nn : 0 ≤ R_E) (hRx_nn : 0 ≤ R_x)
    (hWE : ∀ v : Fin V, ∑ i : Fin n, (W_E v i) ^ 2 ≤ R_E ^ 2)
    (hx : ∑ i : Fin n, (x i) ^ 2 ≤ R_x ^ 2)
    (a b : Fin V)
    (hM : 0 < fanMargin Finset.univ (fun i => (W_E a i - W_E b i) * x i)) :
    fanMargin Finset.univ (fun i => (W_E a i - W_E b i) * x i) / (2 * R_E * R_x) ≤
      flipRadius Finset.univ (fun i => (W_E a i - W_E b i) * x i) := by
  have hk := (tied_lmhead_kappa_bound W_E x hRE_nn hRx_nn hWE hx a b hM).2
  have hk_pos : 0 < kappa Finset.univ (fun i => (W_E a i - W_E b i) * x i) := by
    unfold kappa
    have hg_ge : fanMargin Finset.univ (fun i => (W_E a i - W_E b i) * x i) ≤
        grossMass Finset.univ (fun i => (W_E a i - W_E b i) * x i) := by
      unfold fanMargin grossMass
      exact le_trans (le_abs_self _) (Finset.abs_sum_le_sum_abs _ _)
    exact div_pos (lt_of_lt_of_le hM hg_ge) hM
  unfold flipRadius
  have hinv := inv_anti₀ hk_pos hk
  rwa [inv_div] at hinv

end MarginAndFanPrimitives

end SelfContainedPrimitives

/-! ## Section 1: Chinchilla Compute-Optimal Scaling, Over-Training Excess & Inference Shift -/

noncomputable section ChinchillaSection

section WeightedAMGM

/-- **Weighted AM-GM / Young Inequality with Exact Equality `iff`:**
For all `x, y, p, q > 0` with `p + q = 1`, `x ^ p * y ^ q ≤ p * x + q * y`, with equality
**if and only if** `x = y`. -/
theorem weighted_amgm_two {x y p q : ℝ} (hx : 0 < x) (hy : 0 < y) (hp : 0 < p) (hq : 0 < q)
    (hpq : p + q = 1) :
    x ^ p * y ^ q ≤ p * x + q * y ∧ (x ^ p * y ^ q = p * x + q * y ↔ x = y) := by
  set s : ℝ := p * x + q * y
  have hs : 0 < s := by positivity
  have hxs : 0 < x / s := div_pos hx hs
  have hys : 0 < y / s := div_pos hy hs
  have hprod : 0 < x ^ p * y ^ q := mul_pos (Real.rpow_pos_of_pos hx p) (Real.rpow_pos_of_pos hy q)
  have hlog : Real.log (x ^ p * y ^ q / s) = p * Real.log (x / s) + q * Real.log (y / s) := by
    rw [Real.log_div hprod.ne' hs.ne', Real.log_mul (Real.rpow_pos_of_pos hx p).ne'
      (Real.rpow_pos_of_pos hy q).ne', Real.log_rpow hx, Real.log_rpow hy,
      Real.log_div hx.ne' hs.ne', Real.log_div hy.ne' hs.ne']
    have : (p + q) * Real.log s = Real.log s := by rw [hpq, one_mul]
    linarith
  have hlin : p * (x / s - 1) + q * (y / s - 1) = 0 := by
    have : p * (x / s) + q * (y / s) = s / s := by dsimp [s]; ring
    rw [div_self hs.ne'] at this; linarith
  have h1 := mul_le_mul_of_nonneg_left (Real.log_le_sub_one_of_pos hxs) hp.le
  have h2 := mul_le_mul_of_nonneg_left (Real.log_le_sub_one_of_pos hys) hq.le
  have hle : x ^ p * y ^ q ≤ s := (div_le_one hs).mp <| by
    have hexp := Real.exp_le_exp.mpr (show Real.log (x ^ p * y ^ q / s) ≤ 0 by linarith)
    rwa [Real.exp_log (div_pos hprod hs), Real.exp_zero] at hexp
  refine ⟨hle, fun heq => by_contra fun hne => ?_, fun h => by
    subst h; rw [← Real.rpow_add hx, hpq, Real.rpow_one]; dsimp [s]; rw [← add_mul, hpq, one_mul]⟩
  have hxs_ne : x / s ≠ 1 := fun h1 => hne <| by
    have hxs_eq : x = s := (div_eq_one_iff_eq hs.ne').mp h1
    dsimp [s] at hxs_eq
    exact sub_eq_zero.mp ((mul_eq_zero.mp (show q * (x - y) = 0 by nlinarith)).resolve_left hq.ne')
  have hlt1 := mul_lt_mul_of_pos_left (Real.log_lt_sub_one_of_pos hxs hxs_ne) hp
  have hlt_log : Real.log (x ^ p * y ^ q / s) < 0 := by linarith
  rw [heq, div_self hs.ne', Real.log_one] at hlt_log
  exact lt_irrefl 0 hlt_log

end WeightedAMGM

section ChinchillaScaling

/-- Reducible neural scaling loss `L_red(N, D) = A N^{-α} + B D^{-β}`. -/
def chinchillaReducibleLoss (A B α β N D : ℝ) : ℝ :=
  A * N ^ (-α) + B * D ^ (-β)

/-- Full Chinchilla parametric loss `L(N, D) = E + A N^{-α} + B D^{-β}`. -/
def chinchillaLoss (E A B α β N D : ℝ) : ℝ :=
  E + chinchillaReducibleLoss A B α β N D

/-- Exact minimum achievable reducible loss under compute budget `κ N D = C`. -/
def chinchillaMinReducible (A B α β κ C : ℝ) : ℝ :=
  ((α + β) / (α ^ (α / (α + β)) * β ^ (β / (α + β)))) *
    (A ^ β * B ^ α * (κ / C) ^ (α * β)) ^ (1 / (α + β))

/-- Closed-form Chinchilla compute-optimal parameter count `N*(C)`. -/
def chinchillaOptN (A B α β κ C : ℝ) : ℝ :=
  ((α * A) / (β * B)) ^ (1 / (α + β)) * (C / κ) ^ (β / (α + β))

/-- Closed-form Chinchilla compute-optimal training token count `D*(C)`. -/
def chinchillaOptD (A B α β κ C : ℝ) : ℝ :=
  ((β * B) / (α * A)) ^ (1 / (α + β)) * (C / κ) ^ (α / (α + β))

theorem chinchillaOptN_pos {A B α β κ C : ℝ} (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hβ : 0 < β)
    (hκ : 0 < κ) (hC : 0 < C) : 0 < chinchillaOptN A B α β κ C :=
  mul_pos (Real.rpow_pos_of_pos (div_pos (mul_pos hα hA) (mul_pos hβ hB)) _)
    (Real.rpow_pos_of_pos (div_pos hC hκ) _)

theorem chinchillaOptD_pos {A B α β κ C : ℝ} (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hβ : 0 < β)
    (hκ : 0 < κ) (hC : 0 < C) : 0 < chinchillaOptD A B α β κ C :=
  mul_pos (Real.rpow_pos_of_pos (div_pos (mul_pos hβ hB) (mul_pos hα hA)) _)
    (Real.rpow_pos_of_pos (div_pos hC hκ) _)

theorem chinchillaMinReducible_pos {A B α β κ C : ℝ} (hA : 0 < A) (hB : 0 < B) (hα : 0 < α)
    (hβ : 0 < β) (hκ : 0 < κ) (hC : 0 < C) : 0 < chinchillaMinReducible A B α β κ C :=
  mul_pos (div_pos (by linarith) (mul_pos (Real.rpow_pos_of_pos hα _) (Real.rpow_pos_of_pos hβ _)))
    (Real.rpow_pos_of_pos (mul_pos (mul_pos (Real.rpow_pos_of_pos hA _) (Real.rpow_pos_of_pos hB _))
      (Real.rpow_pos_of_pos (div_pos hκ hC) _)) _)

private lemma log_chinchillaOptN {A B α β κ C : ℝ} (hA : 0 < A) (hB : 0 < B) (hα : 0 < α)
    (hβ : 0 < β) (hκ : 0 < κ) (hC : 0 < C) :
    Real.log (chinchillaOptN A B α β κ C) =
      (1 / (α + β)) * (Real.log α + Real.log A - (Real.log β + Real.log B)) +
      (β / (α + β)) * (Real.log C - Real.log κ) := by
  have h1 : 0 < α * A := mul_pos hα hA
  have h2 : 0 < β * B := mul_pos hβ hB
  have hCk : 0 < C / κ := div_pos hC hκ
  unfold chinchillaOptN
  rw [Real.log_mul (Real.rpow_pos_of_pos (div_pos h1 h2) _).ne' (Real.rpow_pos_of_pos hCk _).ne',
    Real.log_rpow (div_pos h1 h2), Real.log_rpow hCk,
    Real.log_div h1.ne' h2.ne', Real.log_mul hα.ne' hA.ne', Real.log_mul hβ.ne' hB.ne',
    Real.log_div hC.ne' hκ.ne']

private lemma log_chinchillaOptD {A B α β κ C : ℝ} (hA : 0 < A) (hB : 0 < B) (hα : 0 < α)
    (hβ : 0 < β) (hκ : 0 < κ) (hC : 0 < C) :
    Real.log (chinchillaOptD A B α β κ C) =
      (1 / (α + β)) * (Real.log β + Real.log B - (Real.log α + Real.log A)) +
      (α / (α + β)) * (Real.log C - Real.log κ) := by
  have h1 : 0 < α * A := mul_pos hα hA
  have h2 : 0 < β * B := mul_pos hβ hB
  have hCk : 0 < C / κ := div_pos hC hκ
  unfold chinchillaOptD
  rw [Real.log_mul (Real.rpow_pos_of_pos (div_pos h2 h1) _).ne' (Real.rpow_pos_of_pos hCk _).ne',
    Real.log_rpow (div_pos h2 h1), Real.log_rpow hCk,
    Real.log_div h2.ne' h1.ne', Real.log_mul hα.ne' hA.ne', Real.log_mul hβ.ne' hB.ne',
    Real.log_div hC.ne' hκ.ne']

private lemma log_chinchillaMinReducible {A B α β κ C : ℝ} (hA : 0 < A) (hB : 0 < B) (hα : 0 < α)
    (hβ : 0 < β) (hκ : 0 < κ) (hC : 0 < C) :
    Real.log (chinchillaMinReducible A B α β κ C) =
      Real.log (α + β) - (α / (α + β)) * Real.log α - (β / (α + β)) * Real.log β +
      (1 / (α + β)) * (β * Real.log A + α * Real.log B + α * β * (Real.log κ - Real.log C)) := by
  have hαβ : 0 < α + β := by linarith
  have hden : 0 < α ^ (α / (α + β)) * β ^ (β / (α + β)) :=
    mul_pos (Real.rpow_pos_of_pos hα _) (Real.rpow_pos_of_pos hβ _)
  have hAB : 0 < A ^ β * B ^ α := mul_pos (Real.rpow_pos_of_pos hA _) (Real.rpow_pos_of_pos hB _)
  have h3 : 0 < A ^ β * B ^ α * (κ / C) ^ (α * β) :=
    mul_pos hAB (Real.rpow_pos_of_pos (div_pos hκ hC) _)
  unfold chinchillaMinReducible
  rw [Real.log_mul (div_pos hαβ hden).ne' (Real.rpow_pos_of_pos h3 _).ne',
    Real.log_div hαβ.ne' hden.ne',
    Real.log_mul (Real.rpow_pos_of_pos hα _).ne' (Real.rpow_pos_of_pos hβ _).ne',
    Real.log_rpow hα, Real.log_rpow hβ, Real.log_rpow h3,
    Real.log_mul hAB.ne' (Real.rpow_pos_of_pos (div_pos hκ hC) _).ne',
    Real.log_mul (Real.rpow_pos_of_pos hA _).ne' (Real.rpow_pos_of_pos hB _).ne',
    Real.log_rpow hA, Real.log_rpow hB, Real.log_rpow (div_pos hκ hC), Real.log_div hκ.ne' hC.ne']
  ring

/-- `(chinchillaOptN, chinchillaOptD)` satisfies the exact compute budget `κ N* D* = C`. -/
theorem chinchillaOpt_budget {A B α β κ C : ℝ} (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hβ : 0 < β)
    (hκ : 0 < κ) (hC : 0 < C) :
    κ * chinchillaOptN A B α β κ C * chinchillaOptD A B α β κ C = C := by
  have hN := chinchillaOptN_pos hA hB hα hβ hκ hC
  have hD := chinchillaOptD_pos hA hB hα hβ hκ hC
  apply Real.log_injOn_pos (mul_pos (mul_pos hκ hN) hD) hC
  rw [Real.log_mul (mul_pos hκ hN).ne' hD.ne', Real.log_mul hκ.ne' hN.ne',
    log_chinchillaOptN hA hB hα hβ hκ hC, log_chinchillaOptD hA hB hα hβ hκ hC]
  have hαβ : α + β ≠ 0 := by linarith
  field_simp [hαβ]; ring

/-- `(chinchillaOptN, chinchillaOptD)` satisfies exact Chinchilla marginal balance
`α A (N*)^{-α} = β B (D*)^{-β}`. -/
theorem chinchillaOpt_balance {A B α β κ C : ℝ} (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hβ : 0 < β)
    (hκ : 0 < κ) (hC : 0 < C) :
    α * A * (chinchillaOptN A B α β κ C) ^ (-α) =
      β * B * (chinchillaOptD A B α β κ C) ^ (-β) := by
  have hN := chinchillaOptN_pos hA hB hα hβ hκ hC
  have hD := chinchillaOptD_pos hA hB hα hβ hκ hC
  apply Real.log_injOn_pos (mul_pos (mul_pos hα hA) (Real.rpow_pos_of_pos hN _))
    (mul_pos (mul_pos hβ hB) (Real.rpow_pos_of_pos hD _))
  rw [Real.log_mul (mul_pos hα hA).ne' (Real.rpow_pos_of_pos hN _).ne',
    Real.log_mul (mul_pos hβ hB).ne' (Real.rpow_pos_of_pos hD _).ne',
    Real.log_mul hα.ne' hA.ne', Real.log_mul hβ.ne' hB.ne',
    Real.log_rpow hN, Real.log_rpow hD,
    log_chinchillaOptN hA hB hα hβ hκ hC, log_chinchillaOptD hA hB hα hβ hκ hC]
  have hαβ : α + β ≠ 0 := by linarith
  field_simp [hαβ]; ring

/-- **Weighted AM-GM Chinchilla Global Lower Bound & Balance `iff`:**
Under compute budget `κ N D = C`, `chinchillaMinReducible ≤ A N^{-α} + B D^{-β}`, with equality
**if and only if** `α A N^{-α} = β B D^{-β}`. -/
theorem chinchilla_reducible_ge_min_and_iff {A B α β κ C N D : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hβ : 0 < β) (hκ : 0 < κ) (hC : 0 < C)
    (hN : 0 < N) (hD : 0 < D) (hbud : κ * N * D = C) :
    chinchillaMinReducible A B α β κ C ≤ chinchillaReducibleLoss A B α β N D ∧
      (chinchillaReducibleLoss A B α β N D = chinchillaMinReducible A B α β κ C ↔
        α * A * N ^ (-α) = β * B * D ^ (-β)) := by
  have hαβ : 0 < α + β := by linarith
  let p : ℝ := β / (α + β)
  let q : ℝ := α / (α + β)
  have hp : 0 < p := div_pos hβ hαβ
  have hq : 0 < q := div_pos hα hαβ
  have hpq : p + q = 1 := by dsimp [p, q]; field_simp [hαβ.ne']; ring
  let x : ℝ := A * N ^ (-α) / p
  let y : ℝ := B * D ^ (-β) / q
  have hx : 0 < x := div_pos (mul_pos hA (Real.rpow_pos_of_pos hN _)) hp
  have hy : 0 < y := div_pos (mul_pos hB (Real.rpow_pos_of_pos hD _)) hq
  have ham := weighted_amgm_two hx hy hp hq hpq
  have hrhs : p * x + q * y = chinchillaReducibleLoss A B α β N D := by
    unfold chinchillaReducibleLoss; dsimp [x, y]
    rw [mul_div_cancel₀ _ hp.ne', mul_div_cancel₀ _ hq.ne']
  have hlhs : x ^ p * y ^ q = chinchillaMinReducible A B α β κ C := by
    apply Real.log_injOn_pos (mul_pos (Real.rpow_pos_of_pos hx p) (Real.rpow_pos_of_pos hy q))
      (chinchillaMinReducible_pos hA hB hα hβ hκ hC)
    have hlogC : Real.log C = Real.log κ + Real.log N + Real.log D := by
      rw [← hbud, Real.log_mul (mul_pos hκ hN).ne' hD.ne', Real.log_mul hκ.ne' hN.ne']
    rw [Real.log_mul (Real.rpow_pos_of_pos hx p).ne' (Real.rpow_pos_of_pos hy q).ne',
      Real.log_rpow hx, Real.log_rpow hy, log_chinchillaMinReducible hA hB hα hβ hκ hC, hlogC]
    dsimp [x, y, p, q]
    rw [Real.log_div (mul_pos hA (Real.rpow_pos_of_pos hN _)).ne' hp.ne',
      Real.log_div (mul_pos hB (Real.rpow_pos_of_pos hD _)).ne' hq.ne',
      Real.log_mul hA.ne' (Real.rpow_pos_of_pos hN _).ne',
      Real.log_mul hB.ne' (Real.rpow_pos_of_pos hD _).ne',
      Real.log_rpow hN, Real.log_rpow hD,
      Real.log_div hβ.ne' hαβ.ne', Real.log_div hα.ne' hαβ.ne']
    field_simp [hαβ.ne']; ring
  rw [hlhs, hrhs] at ham
  refine ⟨ham.1, ?_⟩
  rw [eq_comm, ham.2]
  dsimp [x, y, p, q]
  rw [div_div_eq_mul_div, div_div_eq_mul_div, div_eq_div_iff hβ.ne' hα.ne']
  exact ⟨fun h => by nlinarith, fun h => by nlinarith⟩

theorem chinchilla_reducible_ge_min {A B α β κ C N D : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hβ : 0 < β) (hκ : 0 < κ) (hC : 0 < C)
    (hN : 0 < N) (hD : 0 < D) (hbud : κ * N * D = C) :
    chinchillaMinReducible A B α β κ C ≤ chinchillaReducibleLoss A B α β N D :=
  (chinchilla_reducible_ge_min_and_iff hA hB hα hβ hκ hC hN hD hbud).1

theorem chinchillaOpt_attains_min {A B α β κ C : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hβ : 0 < β) (hκ : 0 < κ) (hC : 0 < C) :
    chinchillaReducibleLoss A B α β (chinchillaOptN A B α β κ C) (chinchillaOptD A B α β κ C) =
      chinchillaMinReducible A B α β κ C :=
  (chinchilla_reducible_ge_min_and_iff hA hB hα hβ hκ hC
    (chinchillaOptN_pos hA hB hα hβ hκ hC) (chinchillaOptD_pos hA hB hα hβ hκ hC)
    (chinchillaOpt_budget hA hB hα hβ hκ hC)).2.mpr (chinchillaOpt_balance hA hB hα hβ hκ hC)

/-- **Uniqueness of the Chinchilla Global Minimizer `(N*, D*)`.** -/
theorem chinchilla_optimality_iff_unique_opt {A B α β κ C N D : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hβ : 0 < β) (hκ : 0 < κ) (hC : 0 < C)
    (hN : 0 < N) (hD : 0 < D) (hbud : κ * N * D = C) :
    chinchillaReducibleLoss A B α β N D = chinchillaMinReducible A B α β κ C ↔
      N = chinchillaOptN A B α β κ C ∧ D = chinchillaOptD A B α β κ C := by
  rw [(chinchilla_reducible_ge_min_and_iff hA hB hα hβ hκ hC hN hD hbud).2]
  refine ⟨fun hbal => ?_, fun ⟨h1, h2⟩ => h1 ▸ h2 ▸ chinchillaOpt_balance hA hB hα hβ hκ hC⟩
  have hNopt := chinchillaOptN_pos hA hB hα hβ hκ hC
  have hDopt := chinchillaOptD_pos hA hB hα hβ hκ hC
  have hbud_opt := chinchillaOpt_budget hA hB hα hβ hκ hC
  have hN_eq : N = chinchillaOptN A B α β κ C := by
    apply Real.log_injOn_pos hN hNopt
    have h1 := congrArg Real.log hbal
    have h2 := congrArg Real.log (chinchillaOpt_balance hA hB hα hβ hκ hC)
    have hlog_ND : Real.log N + Real.log D =
        Real.log (chinchillaOptN A B α β κ C) + Real.log (chinchillaOptD A B α β κ C) := by
      rw [← Real.log_mul hN.ne' hD.ne', ← Real.log_mul hNopt.ne' hDopt.ne']
      exact congrArg Real.log (mul_left_cancel₀ hκ.ne' (by linarith))
    rw [Real.log_mul (mul_pos hα hA).ne' (Real.rpow_pos_of_pos hN _).ne',
      Real.log_mul (mul_pos hβ hB).ne' (Real.rpow_pos_of_pos hD _).ne',
      Real.log_rpow hN, Real.log_rpow hD] at h1
    rw [Real.log_mul (mul_pos hα hA).ne' (Real.rpow_pos_of_pos hNopt _).ne',
      Real.log_mul (mul_pos hβ hB).ne' (Real.rpow_pos_of_pos hDopt _).ne',
      Real.log_rpow hNopt, Real.log_rpow hDopt] at h2
    have hαβ : 0 < α + β := by linarith
    nlinarith
  exact ⟨hN_eq, mul_left_cancel₀ (mul_pos hκ hNopt).ne' (by rw [hN_eq] at hbud; linarith)⟩

/-- Full parametric loss optimality including irreducible entropy floor `E`. -/
theorem chinchilla_full_loss_optimality_iff {E A B α β κ C N D : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hβ : 0 < β) (hκ : 0 < κ) (hC : 0 < C)
    (hN : 0 < N) (hD : 0 < D) (hbud : κ * N * D = C) :
    E + chinchillaMinReducible A B α β κ C ≤ chinchillaLoss E A B α β N D ∧
      (chinchillaLoss E A B α β N D = E + chinchillaMinReducible A B α β κ C ↔
        N = chinchillaOptN A B α β κ C ∧ D = chinchillaOptD A B α β κ C) := by
  have h := chinchilla_reducible_ge_min hA hB hα hβ hκ hC hN hD hbud
  have hiff := chinchilla_optimality_iff_unique_opt hA hB hα hβ hκ hC hN hD hbud
  unfold chinchillaLoss
  exact ⟨by linarith, ⟨fun heq => hiff.mp (by linarith), fun hopt => by rw [hiff.mpr hopt]⟩⟩

/-- **Exact Chinchilla Power-Law Compute Scaling:**
Multiplying compute budget `C ↦ s * C` (`s > 0`) scales `N*` by `s^{β/(α+β)}`, `D*` by
`s^{α/(α+β)}`, and minimum reducible loss by `s^{-(αβ)/(α+β)}`. -/
theorem chinchilla_power_law_scaling {A B α β κ C s : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hβ : 0 < β) (hκ : 0 < κ) (hC : 0 < C) (hs : 0 < s) :
    chinchillaOptN A B α β κ (s * C) = s ^ (β / (α + β)) * chinchillaOptN A B α β κ C ∧
      chinchillaOptD A B α β κ (s * C) = s ^ (α / (α + β)) * chinchillaOptD A B α β κ C ∧
      chinchillaMinReducible A B α β κ (s * C) =
        s ^ (-(α * β) / (α + β)) * chinchillaMinReducible A B α β κ C := by
  have hαβ : α + β ≠ 0 := by linarith
  have hSC : 0 < s * C := mul_pos hs hC
  refine ⟨?_, ?_, ?_⟩
  · apply Real.log_injOn_pos (chinchillaOptN_pos hA hB hα hβ hκ hSC)
      (mul_pos (Real.rpow_pos_of_pos hs _) (chinchillaOptN_pos hA hB hα hβ hκ hC))
    rw [Real.log_mul (Real.rpow_pos_of_pos hs _).ne' (chinchillaOptN_pos hA hB hα hβ hκ hC).ne',
      Real.log_rpow hs, log_chinchillaOptN hA hB hα hβ hκ hSC,
      log_chinchillaOptN hA hB hα hβ hκ hC, Real.log_mul hs.ne' hC.ne']; ring
  · apply Real.log_injOn_pos (chinchillaOptD_pos hA hB hα hβ hκ hSC)
      (mul_pos (Real.rpow_pos_of_pos hs _) (chinchillaOptD_pos hA hB hα hβ hκ hC))
    rw [Real.log_mul (Real.rpow_pos_of_pos hs _).ne' (chinchillaOptD_pos hA hB hα hβ hκ hC).ne',
      Real.log_rpow hs, log_chinchillaOptD hA hB hα hβ hκ hSC,
      log_chinchillaOptD hA hB hα hβ hκ hC, Real.log_mul hs.ne' hC.ne']; ring
  · apply Real.log_injOn_pos (chinchillaMinReducible_pos hA hB hα hβ hκ hSC)
      (mul_pos (Real.rpow_pos_of_pos hs _) (chinchillaMinReducible_pos hA hB hα hβ hκ hC))
    rw [Real.log_mul (Real.rpow_pos_of_pos hs _).ne'
        (chinchillaMinReducible_pos hA hB hα hβ hκ hC).ne',
      Real.log_rpow hs, log_chinchillaMinReducible hA hB hα hβ hκ hSC,
      log_chinchillaMinReducible hA hB hα hβ hκ hC, Real.log_mul hs.ne' hC.ne']
    field_simp [hαβ]; ring

/-- **Symmetric Square-Root Scaling (`α = β`):** Both `N*` and `D*` scale as `√s`, and the
optimal token-to-parameter ratio equals `(B / A)^{1 / α}` independently of `C`. -/
theorem chinchilla_symmetric_sqrt_scaling {A B α κ C s : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hκ : 0 < κ) (hC : 0 < C) (hs : 0 < s) :
    chinchillaOptN A B α α κ (s * C) = Real.sqrt s * chinchillaOptN A B α α κ C ∧
      chinchillaOptD A B α α κ (s * C) = Real.sqrt s * chinchillaOptD A B α α κ C ∧
      chinchillaOptD A B α α κ C / chinchillaOptN A B α α κ C = (B / A) ^ (1 / α) := by
  have hsc := chinchilla_power_law_scaling hA hB hα hα hκ hC hs
  have hhalf : α / (α + α) = (1 : ℝ) / 2 := by field_simp [hα.ne']; ring
  refine ⟨by rw [hsc.1, hhalf, ← Real.sqrt_eq_rpow], by rw [hsc.2.1, hhalf, ← Real.sqrt_eq_rpow], ?_⟩
  have hN := chinchillaOptN_pos hA hB hα hα hκ hC
  have hD := chinchillaOptD_pos hA hB hα hα hκ hC
  apply Real.log_injOn_pos (div_pos hD hN) (Real.rpow_pos_of_pos (div_pos hB hA) _)
  rw [Real.log_div hD.ne' hN.ne', log_chinchillaOptD hA hB hα hα hκ hC,
    log_chinchillaOptN hA hB hα hα hκ hC, Real.log_rpow (div_pos hB hA), Real.log_div hB.ne' hA.ne']
  field_simp [hα.ne']; ring

end ChinchillaScaling

section OverTrainingExcess

/-- Shifting compute allocation `(N*, D*) ↦ (r N*, D* / r)` (`r > 0`) preserves `κ N D = C`. -/
theorem chinchilla_overtraining_budget_preserved {A B α β κ C r : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hβ : 0 < β) (hκ : 0 < κ) (hC : 0 < C) (hr : 0 < r) :
    κ * (r * chinchillaOptN A B α β κ C) * (chinchillaOptD A B α β κ C / r) = C := by
  have hbud := chinchillaOpt_budget hA hB hα hβ hκ hC
  field_simp [hr.ne']; linarith

/-- **General Asymmetric Over-Training Excess Ratio:**
For ANY exponents `α, β > 0` and allocation ratio `r > 0` (`N = r N*, D = D* / r`),
`L_red(r N*, D* / r) / L_red* = (β / (α + β)) r^{-α} + (α / (α + β)) r^{β} ≥ 1`, with equality
**if and only if** `r = 1`. -/
theorem chinchilla_general_asymmetric_excess_ratio {A B α β κ C r : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hβ : 0 < β) (hκ : 0 < κ) (hC : 0 < C) (hr : 0 < r) :
    let Nopt := chinchillaOptN A B α β κ C
    let Dopt := chinchillaOptD A B α β κ C
    let Lopt := chinchillaMinReducible A B α β κ C
    chinchillaReducibleLoss A B α β (r * Nopt) (Dopt / r) / Lopt =
        (β / (α + β)) * r ^ (-α) + (α / (α + β)) * r ^ β ∧
      1 ≤ chinchillaReducibleLoss A B α β (r * Nopt) (Dopt / r) / Lopt ∧
      (chinchillaReducibleLoss A B α β (r * Nopt) (Dopt / r) / Lopt = 1 ↔ r = 1) := by
  intro Nopt Dopt Lopt
  have hN := chinchillaOptN_pos hA hB hα hβ hκ hC
  have hD := chinchillaOptD_pos hA hB hα hβ hκ hC
  have hL := chinchillaMinReducible_pos hA hB hα hβ hκ hC
  have hαβ : 0 < α + β := by linarith
  have hbal := chinchillaOpt_balance hA hB hα hβ hκ hC
  have hatt : A * Nopt ^ (-α) + B * Dopt ^ (-β) = Lopt :=
    chinchillaOpt_attains_min hA hB hα hβ hκ hC
  have htermA : A * Nopt ^ (-α) = (β / (α + β)) * Lopt := by
    field_simp [hαβ.ne']; nlinarith
  have htermB : B * Dopt ^ (-β) = (α / (α + β)) * Lopt := by
    field_simp [hαβ.ne']; nlinarith
  have hratio :
      chinchillaReducibleLoss A B α β (r * Nopt) (Dopt / r) / Lopt =
        (β / (α + β)) * r ^ (-α) + (α / (α + β)) * r ^ β := by
    rw [div_eq_iff hL.ne']
    unfold chinchillaReducibleLoss
    rw [Real.mul_rpow hr.le hN.le, Real.div_rpow hD.le hr.le, Real.rpow_neg hr.le,
      Real.rpow_neg hr.le, div_inv_eq_mul]
    calc A * ((r ^ α)⁻¹ * Nopt ^ (-α)) + B * (Dopt ^ (-β) * r ^ β)
        = (A * Nopt ^ (-α)) * (r ^ α)⁻¹ + (B * Dopt ^ (-β)) * r ^ β := by ring
      _ = ((β / (α + β)) * (r ^ α)⁻¹ + (α / (α + β)) * r ^ β) * Lopt := by
          rw [htermA, htermB]; ring
  have hbud := chinchilla_overtraining_budget_preserved hA hB hα hβ hκ hC hr
  have hge := chinchilla_reducible_ge_min hA hB hα hβ hκ hC (mul_pos hr hN) (div_pos hD hr) hbud
  refine ⟨hratio, (one_le_div hL).mpr hge, ?_⟩
  rw [div_eq_one_iff_eq hL.ne',
    chinchilla_optimality_iff_unique_opt hA hB hα hβ hκ hC (mul_pos hr hN) (div_pos hD hr) hbud]
  exact ⟨fun ⟨h1, _⟩ => mul_right_cancel₀ hN.ne' (by simpa using h1), fun h => by subst h; simp⟩

/-- **Exact Symmetric Over-Training Excess Formula:**
For symmetric exponents `α = β > 0` and allocation ratio `r = N / N* > 0` (`D = D* / r`),
`(L_red(r N*, D* / r) - L_red*) / L_red* = (r^{α / 2} - r^{-α / 2})² / 2`. -/
theorem chinchilla_symmetric_overtraining_excess_exact {A B α κ C r : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hκ : 0 < κ) (hC : 0 < C) (hr : 0 < r) :
    let Nopt := chinchillaOptN A B α α κ C
    let Dopt := chinchillaOptD A B α α κ C
    let Lopt := chinchillaMinReducible A B α α κ C
    (chinchillaReducibleLoss A B α α (r * Nopt) (Dopt / r) - Lopt) / Lopt =
      (r ^ (α / 2) - r ^ (-(α / 2))) ^ 2 / 2 := by
  intro Nopt Dopt Lopt
  have hL := chinchillaMinReducible_pos hA hB hα hα hκ hC
  have hgen := (chinchilla_general_asymmetric_excess_ratio hA hB hα hα hκ hC hr).1
  have hhalf : α / (α + α) = (1 : ℝ) / 2 := by field_simp [hα.ne']; ring
  rw [sub_div, div_self hL.ne', hgen, hhalf]
  have hp1 : (r ^ (α / 2)) ^ 2 = r ^ α := by
    rw [← Real.rpow_natCast, ← Real.rpow_mul hr.le]; congr 1; norm_num
  have hp2 : (r ^ (-(α / 2))) ^ 2 = r ^ (-α) := by
    rw [← Real.rpow_natCast, ← Real.rpow_mul hr.le]; congr 1; norm_num
  have hmul : r ^ (α / 2) * r ^ (-(α / 2)) = 1 := by
    rw [← Real.rpow_add hr, add_neg_cancel, Real.rpow_zero]
  linarith [show (r ^ (α / 2) - r ^ (-(α / 2))) ^ 2 =
    (r ^ (α / 2)) ^ 2 - 2 * (r ^ (α / 2) * r ^ (-(α / 2))) + (r ^ (-(α / 2))) ^ 2 by ring]

/-- The symmetric over-training excess is strictly positive **if and only if** `r ≠ 1`. -/
theorem chinchilla_overtraining_excess_pos_iff {A B α κ C r : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hκ : 0 < κ) (hC : 0 < C) (hr : 0 < r) :
    let Nopt := chinchillaOptN A B α α κ C
    let Dopt := chinchillaOptD A B α α κ C
    let Lopt := chinchillaMinReducible A B α α κ C
    0 < (chinchillaReducibleLoss A B α α (r * Nopt) (Dopt / r) - Lopt) / Lopt ↔ r ≠ 1 := by
  intro Nopt Dopt Lopt
  have hgen := chinchilla_general_asymmetric_excess_ratio hA hB hα hα hκ hC hr
  have hL := chinchillaMinReducible_pos hA hB hα hα hκ hC
  rw [sub_div, div_self hL.ne']
  exact ⟨fun hpos heq => by linarith [hgen.2.2.mpr heq],
    fun hne => by linarith [lt_of_le_of_ne hgen.2.1 (fun h => hne (hgen.2.2.mp h.symm))]⟩

/-- **Exact Reciprocal Symmetry (`r ↔ r⁻¹`):** Over-training and under-training by the same
factor `r` incur identical symmetric reducible-loss excess. -/
theorem chinchilla_overtraining_excess_reciprocal_symmetry {A B α κ C r : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hκ : 0 < κ) (hC : 0 < C) (hr : 0 < r) :
    let Nopt := chinchillaOptN A B α α κ C
    let Dopt := chinchillaOptD A B α α κ C
    let Lopt := chinchillaMinReducible A B α α κ C
    (chinchillaReducibleLoss A B α α (r⁻¹ * Nopt) (Dopt / r⁻¹) - Lopt) / Lopt =
      (chinchillaReducibleLoss A B α α (r * Nopt) (Dopt / r) - Lopt) / Lopt := by
  intro Nopt Dopt Lopt
  rw [chinchilla_symmetric_overtraining_excess_exact hA hB hα hκ hC (inv_pos.mpr hr),
    chinchilla_symmetric_overtraining_excess_exact hA hB hα hκ hC hr,
    Real.inv_rpow hr.le, Real.inv_rpow hr.le, Real.rpow_neg hr.le, inv_inv]
  ring

end OverTrainingExcess

section InferenceAdjustedShift

/-- Available training tokens `D(N)` under fixed total lifecycle compute
`C_tot = κ N D + c_inf N T_inf`. -/
def inferenceTokens (κ Ctot cinf Tinf N : ℝ) : ℝ :=
  (Ctot - cinf * N * Tinf) / (κ * N)

/-- Reducible loss as a function of model size `N` under fixed lifecycle compute `C_tot` and
inference token demand `T_inf`. -/
def inferenceLoss (A B α β κ Ctot cinf Tinf N : ℝ) : ℝ :=
  A * N ^ (-α) + B * (inferenceTokens κ Ctot cinf Tinf N) ^ (-β)

/-- Exact derivative `d/dN inferenceLoss` on the feasible domain `0 < N`, `c_inf N T_inf < C_tot`. -/
def inferenceSlope (A B α β κ Ctot cinf Tinf N : ℝ) : ℝ :=
  -α * A * N ^ (-α - 1) +
    β * B * (Ctot / κ) * N ^ (-(2 : ℝ)) * (inferenceTokens κ Ctot cinf Tinf N) ^ (-β - 1)

/-- Scaled first-order stationarity function `N * L'_inf(N)`, strictly increasing in both `N` and
`T_inf` on the entire feasible domain. -/
def inferenceScaledSlope (A B α β κ Ctot cinf Tinf N : ℝ) : ℝ :=
  -α * A * N ^ (-α) +
    β * B * (inferenceTokens κ Ctot cinf Tinf N) ^ (-β) +
    β * B * (cinf * Tinf / κ) * (inferenceTokens κ Ctot cinf Tinf N) ^ (-(β + 1))

private lemma rpow_neg_strictAnti {a b γ : ℝ} (ha : 0 < a) (hab : a < b) (hγ : 0 < γ) :
    b ^ (-γ) < a ^ (-γ) := by
  rw [Real.rpow_neg ha.le, Real.rpow_neg (lt_trans ha hab).le]
  exact inv_strictAnti₀ (Real.rpow_pos_of_pos ha γ) (Real.rpow_lt_rpow ha.le hab hγ)

private lemma mul_rpow_sub_one {x p : ℝ} (hx : 0 < x) : x * x ^ (p - 1) = x ^ p := by
  calc x * x ^ (p - 1) = x ^ (1 : ℝ) * x ^ (p - 1) := by rw [Real.rpow_one]
    _ = x ^ ((1 : ℝ) + (p - 1)) := (Real.rpow_add hx _ _).symm
    _ = x ^ p := by congr 1; ring

private lemma feasible_of_le {Ctot cinf Tinf x y : ℝ} (hc : 0 < cinf) (hT : 0 ≤ Tinf)
    (hxy : x ≤ y) (hfeas : cinf * y * Tinf < Ctot) : cinf * x * Tinf < Ctot :=
  lt_of_le_of_lt (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hxy hc.le) hT) hfeas

theorem inferenceTokens_eq_sub {κ Ctot cinf Tinf N : ℝ} (hκ : κ ≠ 0) (hN : N ≠ 0) :
    inferenceTokens κ Ctot cinf Tinf N = Ctot / (κ * N) - cinf * Tinf / κ := by
  unfold inferenceTokens; field_simp [hκ, hN]

theorem inferenceTokens_pos {κ Ctot cinf Tinf N : ℝ} (hκ : 0 < κ) (hN : 0 < N)
    (hfeas : cinf * N * Tinf < Ctot) :
    0 < inferenceTokens κ Ctot cinf Tinf N :=
  div_pos (sub_pos.mpr hfeas) (mul_pos hκ hN)

/-- Training tokens `D(N)` strictly decrease as inference demand `T_inf` increases. -/
theorem inferenceTokens_strictAnti_Tinf {κ Ctot cinf N T₁ T₂ : ℝ}
    (hκ : 0 < κ) (hc : 0 < cinf) (hN : 0 < N) (hT : T₁ < T₂) :
    inferenceTokens κ Ctot cinf T₂ N < inferenceTokens κ Ctot cinf T₁ N :=
  div_lt_div_of_pos_right (by nlinarith [mul_pos hc hN]) (mul_pos hκ hN)

/-- Training tokens `D(N)` strictly decrease as model size `N` increases. -/
theorem inferenceTokens_strictAnti_N {κ Ctot cinf Tinf N₁ N₂ : ℝ}
    (hκ : 0 < κ) (hC : 0 < Ctot) (hN₁ : 0 < N₁) (hlt : N₁ < N₂) :
    inferenceTokens κ Ctot cinf Tinf N₂ < inferenceTokens κ Ctot cinf Tinf N₁ := by
  rw [inferenceTokens_eq_sub hκ.ne' hN₁.ne', inferenceTokens_eq_sub hκ.ne' (lt_trans hN₁ hlt).ne']
  linarith [div_lt_div_of_pos_left hC (mul_pos hκ hN₁) (mul_lt_mul_of_pos_left hlt hκ)]

/-- Exact calculus derivative of `inferenceLoss` on the feasible domain. -/
theorem inferenceLoss_hasDerivAt {A B α β κ Ctot cinf Tinf N : ℝ}
    (hκ : 0 < κ) (hN : 0 < N) (hfeas : cinf * N * Tinf < Ctot) :
    HasDerivAt (inferenceLoss A B α β κ Ctot cinf Tinf)
      (inferenceSlope A B α β κ Ctot cinf Tinf N) N := by
  have hD : 0 < inferenceTokens κ Ctot cinf Tinf N := inferenceTokens_pos hκ hN hfeas
  have hterm1 : HasDerivAt (fun x : ℝ => A * x ^ (-α)) (-α * A * N ^ (-α - 1)) N := by
    simpa [mul_comm, mul_left_comm, mul_assoc] using
      ((hasDerivAt_id N).rpow_const (p := -α) (Or.inl hN.ne')).const_mul A
  have hD_deriv : HasDerivAt (inferenceTokens κ Ctot cinf Tinf)
      (-(Ctot / κ) * N ^ (-(2 : ℝ))) N := by
    have hev : inferenceTokens κ Ctot cinf Tinf =ᶠ[nhds N]
        fun x => (Ctot / κ) * x ^ (-(1 : ℝ)) - cinf * Tinf / κ := by
      filter_upwards [eventually_gt_nhds hN] with x hx
      rw [inferenceTokens_eq_sub hκ.ne' hx.ne', Real.rpow_neg_one]; ring
    have hpow := ((hasDerivAt_id N).rpow_const (p := -(1 : ℝ)) (Or.inl hN.ne')).const_mul (Ctot / κ)
    exact (hpow.sub_const (cinf * Tinf / κ)).congr_deriv
      (by dsimp only [id]; rw [show (-(1 : ℝ) - 1) = -(2 : ℝ) by norm_num]; ring) |>.congr_of_eventuallyEq hev
  have hterm2 := ((hD_deriv.rpow_const (p := -β) (Or.inl hD.ne')).const_mul B).congr_deriv
    (by ring : _ = β * B * (Ctot / κ) * N ^ (-(2 : ℝ)) * (inferenceTokens κ Ctot cinf Tinf N) ^ (-β - 1))
  exact hterm1.add hterm2

/-- **Exact Scaled-Slope Identity:**
`N * inferenceSlope(N) = -α A N^{-α} + β B D(N)^{-β} + β B (c_inf T_inf / κ) D(N)^{-(β + 1)}`. -/
theorem inferenceScaledSlope_eq_mul_slope {A B α β κ Ctot cinf Tinf N : ℝ}
    (hκ : 0 < κ) (hN : 0 < N) (hfeas : cinf * N * Tinf < Ctot) :
    N * inferenceSlope A B α β κ Ctot cinf Tinf N =
      inferenceScaledSlope A B α β κ Ctot cinf Tinf N := by
  unfold inferenceSlope inferenceScaledSlope
  have hD := inferenceTokens_pos hκ hN hfeas
  have hN1 : N * N ^ (-α - 1) = N ^ (-α) := mul_rpow_sub_one hN
  have hN2 : N * N ^ (-(2 : ℝ)) = N⁻¹ := by
    rw [show -(2 : ℝ) = -(1 : ℝ) - 1 by norm_num, mul_rpow_sub_one hN, Real.rpow_neg_one]
  have hD1 := mul_rpow_sub_one (p := -β) hD
  have hCsplit : (Ctot / κ) * N⁻¹ = inferenceTokens κ Ctot cinf Tinf N + cinf * Tinf / κ := by
    rw [inferenceTokens_eq_sub hκ.ne' hN.ne']; field_simp [hκ.ne', hN.ne']; ring
  have hexp : -β - 1 = -(β + 1) := by ring
  calc N * (-α * A * N ^ (-α - 1) +
        β * B * (Ctot / κ) * N ^ (-(2 : ℝ)) * (inferenceTokens κ Ctot cinf Tinf N) ^ (-β - 1))
      = -α * A * (N * N ^ (-α - 1)) +
        β * B * ((Ctot / κ) * (N * N ^ (-(2 : ℝ)))) *
          (inferenceTokens κ Ctot cinf Tinf N) ^ (-β - 1) := by ring
    _ = -α * A * N ^ (-α) +
        β * B * (inferenceTokens κ Ctot cinf Tinf N *
          (inferenceTokens κ Ctot cinf Tinf N) ^ (-β - 1)) +
        β * B * (cinf * Tinf / κ) * (inferenceTokens κ Ctot cinf Tinf N) ^ (-(β + 1)) := by
          rw [hN1, hN2, hCsplit, ← hexp]; ring
    _ = _ := by rw [hD1]

/-- `N ↦ inferenceScaledSlope(N)` is strictly increasing on the entire feasible domain (`T_inf ≥ 0`). -/
theorem inferenceScaledSlope_strictMono_N {A B α β κ Ctot cinf Tinf N₁ N₂ : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hβ : 0 < β) (hκ : 0 < κ) (hC : 0 < Ctot)
    (hc : 0 < cinf) (hT : 0 ≤ Tinf) (hN₁ : 0 < N₁) (hlt : N₁ < N₂)
    (hfeas₂ : cinf * N₂ * Tinf < Ctot) :
    inferenceScaledSlope A B α β κ Ctot cinf Tinf N₁ <
      inferenceScaledSlope A B α β κ Ctot cinf Tinf N₂ := by
  have hD₂ := inferenceTokens_pos hκ (lt_trans hN₁ hlt) hfeas₂
  have hDlt := inferenceTokens_strictAnti_N (cinf := cinf) (Tinf := Tinf) hκ hC hN₁ hlt
  have hm1 := mul_lt_mul_of_pos_left (rpow_neg_strictAnti hN₁ hlt hα) (mul_pos hα hA)
  have hm2 := mul_lt_mul_of_pos_left (rpow_neg_strictAnti hD₂ hDlt hβ) (mul_pos hβ hB)
  have hm3 : β * B * (cinf * Tinf / κ) * (inferenceTokens κ Ctot cinf Tinf N₁) ^ (-(β + 1)) ≤
      β * B * (cinf * Tinf / κ) * (inferenceTokens κ Ctot cinf Tinf N₂) ^ (-(β + 1)) :=
    mul_le_mul_of_nonneg_left (rpow_neg_strictAnti hD₂ hDlt (by linarith)).le (by positivity)
  unfold inferenceScaledSlope; linarith

/-- For fixed feasible `N > 0`, `T_inf ↦ inferenceScaledSlope(T_inf, N)` is strictly increasing. -/
theorem inferenceScaledSlope_strictMono_Tinf {A B α β κ Ctot cinf N T₁ T₂ : ℝ}
    (hB : 0 < B) (hβ : 0 < β) (hκ : 0 < κ) (hc : 0 < cinf) (hN : 0 < N)
    (hT₁ : 0 ≤ T₁) (hTlt : T₁ < T₂) (hfeas₂ : cinf * N * T₂ < Ctot) :
    inferenceScaledSlope A B α β κ Ctot cinf T₁ N <
      inferenceScaledSlope A B α β κ Ctot cinf T₂ N := by
  have hfeas₁ : cinf * N * T₁ < Ctot := by nlinarith [mul_pos hc hN]
  have hD₁ := inferenceTokens_pos hκ hN hfeas₁
  have hD₂ := inferenceTokens_pos hκ hN hfeas₂
  have hDlt := inferenceTokens_strictAnti_Tinf (Ctot := Ctot) hκ hc hN hTlt
  have hm2 := mul_lt_mul_of_pos_left (rpow_neg_strictAnti hD₂ hDlt hβ) (mul_pos hβ hB)
  have hcoef : cinf * T₁ / κ < cinf * T₂ / κ :=
    div_lt_div_of_pos_right (mul_lt_mul_of_pos_left hTlt hc) hκ
  have ha : (cinf * T₁ / κ) * (inferenceTokens κ Ctot cinf T₁ N) ^ (-(β + 1)) <
      (cinf * T₂ / κ) * (inferenceTokens κ Ctot cinf T₂ N) ^ (-(β + 1)) :=
    lt_trans (mul_lt_mul_of_pos_right hcoef (Real.rpow_pos_of_pos hD₁ _))
      (mul_lt_mul_of_pos_left (rpow_neg_strictAnti hD₂ hDlt (by linarith))
        (div_pos (mul_pos hc (lt_of_le_of_lt hT₁ hTlt)) hκ))
  have hm3 := mul_lt_mul_of_pos_left ha (mul_pos hβ hB)
  unfold inferenceScaledSlope; linarith

/-- At `T_inf = 0`, `inferenceScaledSlope = 0` holds iff `N = chinchillaOptN`. -/
theorem inferenceScaledSlope_zero_iff_chinchillaOptN {A B α β κ Ctot cinf N : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hβ : 0 < β) (hκ : 0 < κ) (hC : 0 < Ctot) (hN : 0 < N) :
    inferenceScaledSlope A B α β κ Ctot cinf 0 N = 0 ↔
      N = chinchillaOptN A B α β κ Ctot := by
  have hD_eq : inferenceTokens κ Ctot cinf 0 N = Ctot / (κ * N) := by unfold inferenceTokens; ring
  have hD_pos : 0 < Ctot / (κ * N) := div_pos hC (mul_pos hκ hN)
  have hbud : κ * N * (Ctot / (κ * N)) = Ctot := by field_simp [hκ.ne', hN.ne']
  unfold inferenceScaledSlope
  rw [hD_eq]; simp only [mul_zero, zero_div, zero_mul, add_zero]
  rw [show (-α * A * N ^ (-α) + β * B * (Ctot / (κ * N)) ^ (-β) = 0 ↔
      α * A * N ^ (-α) = β * B * (Ctot / (κ * N)) ^ (-β)) from ⟨fun h => by linarith, fun h => by linarith⟩,
    ← (chinchilla_reducible_ge_min_and_iff hA hB hα hβ hκ hC hN hD_pos hbud).2,
    chinchilla_optimality_iff_unique_opt hA hB hα hβ hκ hC hN hD_pos hbud]
  refine ⟨And.left, fun hNeq => ⟨hNeq, ?_⟩⟩
  subst hNeq
  have hbud_opt := chinchillaOpt_budget hA hB hα hβ hκ hC
  field_simp [hκ.ne', (chinchillaOptN_pos hA hB hα hβ hκ hC).ne']; linarith

/-- **First-Order Inference-Adjusted Optimality Shift:**
Every feasible stationary point at `T_inf > 0` satisfies `N < chinchillaOptN`. -/
theorem inference_stationary_strictly_lt_chinchillaOptN {A B α β κ Ctot cinf Tinf N : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hβ : 0 < β) (hκ : 0 < κ) (hC : 0 < Ctot)
    (hc : 0 < cinf) (hT : 0 < Tinf) (hN : 0 < N) (hfeas : cinf * N * Tinf < Ctot)
    (hstat : inferenceScaledSlope A B α β κ Ctot cinf Tinf N = 0) :
    N < chinchillaOptN A B α β κ Ctot := by
  have hlt0 := inferenceScaledSlope_strictMono_Tinf (A := A) (α := α) hB hβ hκ hc hN le_rfl hT hfeas
  have hNopt := chinchillaOptN_pos hA hB hα hβ hκ hC
  have hzero := (inferenceScaledSlope_zero_iff_chinchillaOptN (cinf := cinf) hA hB hα hβ hκ hC hNopt).mpr rfl
  by_contra hnot
  rcases eq_or_lt_of_le (not_lt.mp hnot) with hEq | hgt
  · rw [hEq] at hzero; linarith
  · linarith [inferenceScaledSlope_strictMono_N hA hB hα hβ hκ hC hc le_rfl hNopt hgt (by simp [hC])]

/-- **Strict Monotonicity in Inference Demand:** `0 ≤ T₁ < T₂` forces `N₂ < N₁`. -/
theorem inference_stationary_strictly_decreasing_in_Tinf
    {A B α β κ Ctot cinf T₁ T₂ N₁ N₂ : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hβ : 0 < β) (hκ : 0 < κ) (hC : 0 < Ctot)
    (hc : 0 < cinf) (hT₁ : 0 ≤ T₁) (hTlt : T₁ < T₂)
    (hN₁ : 0 < N₁) (hN₂ : 0 < N₂) (hfeas₂ : cinf * N₂ * T₂ < Ctot)
    (hstat₁ : inferenceScaledSlope A B α β κ Ctot cinf T₁ N₁ = 0)
    (hstat₂ : inferenceScaledSlope A B α β κ Ctot cinf T₂ N₂ = 0) :
    N₂ < N₁ := by
  by_contra hnot
  rcases eq_or_lt_of_le (not_lt.mp hnot) with rfl | hgt
  · linarith [inferenceScaledSlope_strictMono_Tinf (A := A) (α := α) hB hβ hκ hc hN₁ hT₁ hTlt hfeas₂]
  · have hstep1 := inferenceScaledSlope_strictMono_N hA hB hα hβ hκ hC hc hT₁ hN₁ hgt
      (by nlinarith [mul_pos hc hN₂])
    have hstep2 := inferenceScaledSlope_strictMono_Tinf (A := A) (α := α) hB hβ hκ hc hN₂ hT₁ hTlt hfeas₂
    linarith

/-- **Unique Strict Global Minimality of Any Feasible Stationary Point.** -/
theorem inference_stationary_is_unique_global_min {A B α β κ Ctot cinf Tinf Nstar N : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hβ : 0 < β) (hκ : 0 < κ) (hC : 0 < Ctot)
    (hc : 0 < cinf) (hT : 0 ≤ Tinf)
    (hNstar : 0 < Nstar) (hfeasStar : cinf * Nstar * Tinf < Ctot)
    (hstat : inferenceScaledSlope A B α β κ Ctot cinf Tinf Nstar = 0)
    (hN : 0 < N) (hfeas : cinf * N * Tinf < Ctot) (hne : N ≠ Nstar) :
    inferenceLoss A B α β κ Ctot cinf Tinf Nstar < inferenceLoss A B α β κ Ctot cinf Tinf N := by
  have hcont_seg : ∀ {a b : ℝ}, 0 < a → cinf * b * Tinf < Ctot →
      ContinuousOn (inferenceLoss A B α β κ Ctot cinf Tinf) (Set.Icc a b) := fun ha hb x hx =>
    (inferenceLoss_hasDerivAt hκ (lt_of_lt_of_le ha hx.1) (feasible_of_le hc hT hx.2 hb)).continuousAt.continuousWithinAt
  rcases lt_or_gt_of_ne hne with hlt | hgt
  · refine strictAntiOn_of_deriv_neg (convex_Icc N Nstar) (hcont_seg hN hfeasStar) (fun x hx => ?_)
      (Set.left_mem_Icc.mpr hlt.le) (Set.right_mem_Icc.mpr hlt.le) hlt
    rw [interior_Icc] at hx
    have hxpos : 0 < x := lt_trans hN hx.1
    have hxfeas := feasible_of_le hc hT hx.2.le hfeasStar
    rw [(inferenceLoss_hasDerivAt hκ hxpos hxfeas).deriv]
    have hsc := inferenceScaledSlope_strictMono_N hA hB hα hβ hκ hC hc hT hxpos hx.2 hfeasStar
    rw [hstat, ← inferenceScaledSlope_eq_mul_slope hκ hxpos hxfeas] at hsc
    exact (mul_neg_iff.mp hsc).resolve_right (fun h => not_lt_of_ge h.1.le hxpos) |>.2
  · refine strictMonoOn_of_deriv_pos (convex_Icc Nstar N) (hcont_seg hNstar hfeas) (fun x hx => ?_)
      (Set.left_mem_Icc.mpr hgt.le) (Set.right_mem_Icc.mpr hgt.le) hgt
    rw [interior_Icc] at hx
    have hxpos : 0 < x := lt_trans hNstar hx.1
    have hxfeas := feasible_of_le hc hT hx.2.le hfeas
    rw [(inferenceLoss_hasDerivAt hκ hxpos hxfeas).deriv]
    have hsc := inferenceScaledSlope_strictMono_N hA hB hα hβ hκ hC hc hT hNstar hx.1 hxfeas
    rw [hstat, ← inferenceScaledSlope_eq_mul_slope hκ hxpos hxfeas] at hsc
    exact (mul_pos_iff.mp hsc).resolve_right (fun h => not_lt_of_ge h.1.le hxpos) |>.2

/-- **Direct Fermat Shift Corollary:** Any feasible global minimizer at `T_inf > 0` satisfies
`N < chinchillaOptN`. -/
theorem inference_min_strictly_lt_chinchillaOptN {A B α β κ Ctot cinf Tinf N : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hβ : 0 < β) (hκ : 0 < κ) (hC : 0 < Ctot)
    (hc : 0 < cinf) (hT : 0 < Tinf) (hN : 0 < N) (hfeas : cinf * N * Tinf < Ctot)
    (hmin : ∀ M : ℝ, 0 < M → cinf * M * Tinf < Ctot →
      inferenceLoss A B α β κ Ctot cinf Tinf N ≤ inferenceLoss A B α β κ Ctot cinf Tinf M) :
    N < chinchillaOptN A B α β κ Ctot := by
  have hopen : IsOpen {M : ℝ | 0 < M ∧ cinf * M * Tinf < Ctot} :=
    (isOpen_lt continuous_const continuous_id).inter
      (isOpen_lt ((continuous_const.mul continuous_id).mul continuous_const) continuous_const)
  have hloc : IsLocalMin (inferenceLoss A B α β κ Ctot cinf Tinf) N := by
    rw [IsLocalMin]; filter_upwards [hopen.mem_nhds ⟨hN, hfeas⟩] with M hM; exact hmin M hM.1 hM.2
  have hstat : inferenceScaledSlope A B α β κ Ctot cinf Tinf N = 0 := by
    rw [← inferenceScaledSlope_eq_mul_slope hκ hN hfeas,
      hloc.hasDerivAt_eq_zero (inferenceLoss_hasDerivAt hκ hN hfeas), mul_zero]
  exact inference_stationary_strictly_lt_chinchillaOptN hA hB hα hβ hκ hC hc hT hN hfeas hstat

private lemma exists_inferenceScaledSlope_bracket {A B α β κ Ctot cinf Tinf : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hβ : 0 < β) (hκ : 0 < κ) (hC : 0 < Ctot)
    (hc : 0 < cinf) (hT : 0 < Tinf) :
    ∃ Nlo Nhi : ℝ, 0 < Nlo ∧ Nlo < Nhi ∧ cinf * Nhi * Tinf < Ctot ∧
      inferenceScaledSlope A B α β κ Ctot cinf Tinf Nlo < 0 ∧
      0 < inferenceScaledSlope A B α β κ Ctot cinf Tinf Nhi := by
  let U : ℝ := Ctot / (cinf * Tinf)
  have hD_half_pos : 0 < cinf * Tinf / κ := div_pos (mul_pos hc hT) hκ
  let M : ℝ := β * B * (cinf * Tinf / κ) ^ (-β) +
    β * B * (cinf * Tinf / κ) * (cinf * Tinf / κ) ^ (-(β + 1))
  have hM : 0 < M := add_pos (mul_pos (mul_pos hβ hB) (Real.rpow_pos_of_pos hD_half_pos _))
    (mul_pos (mul_pos (mul_pos hβ hB) hD_half_pos) (Real.rpow_pos_of_pos hD_half_pos _))
  let Nlo : ℝ := min (U / 2) ((α * A / (2 * M)) ^ (1 / α))
  have hNlo_pos : 0 < Nlo := lt_min (half_pos (div_pos hC (mul_pos hc hT)))
    (Real.rpow_pos_of_pos (div_pos (mul_pos hα hA) (mul_pos two_pos hM)) _)
  have hNlo_feas : cinf * Nlo * Tinf < Ctot :=
    feasible_of_le hc hT.le (min_le_left _ _) (by dsimp [U]; field_simp [hc.ne', hT.ne']; linarith)
  have hD_Nlo_ge : cinf * Tinf / κ ≤ inferenceTokens κ Ctot cinf Tinf Nlo := by
    have hD_half : inferenceTokens κ Ctot cinf Tinf (U / 2) = cinf * Tinf / κ := by
      unfold inferenceTokens; dsimp [U]; field_simp [hκ.ne', hc.ne', hT.ne']; ring
    rw [← hD_half]
    rcases eq_or_lt_of_le (show Nlo ≤ U / 2 from min_le_left _ _) with hEq | hlt
    · rw [hEq]
    · exact (inferenceTokens_strictAnti_N hκ hC hNlo_pos hlt).le
  have hslope_lo : inferenceScaledSlope A B α β κ Ctot cinf Tinf Nlo < 0 := by
    have hD_Nlo_pos := inferenceTokens_pos hκ hNlo_pos hNlo_feas
    have hpow_le : ∀ {γ : ℝ}, 0 < γ → (inferenceTokens κ Ctot cinf Tinf Nlo) ^ (-γ) ≤
        (cinf * Tinf / κ) ^ (-γ) := fun hγ => by
      rw [Real.rpow_neg hD_Nlo_pos.le, Real.rpow_neg hD_half_pos.le]
      exact inv_anti₀ (Real.rpow_pos_of_pos hD_half_pos _) (Real.rpow_le_rpow hD_half_pos.le hD_Nlo_ge hγ.le)
    have hNlo_pow : Nlo ^ α ≤ α * A / (2 * M) := by
      have h1 := Real.rpow_le_rpow hNlo_pos.le (min_le_right _ _) hα.le
      rwa [← Real.rpow_mul (by positivity), one_div_mul_cancel hα.ne', Real.rpow_one] at h1
    have hneg_term : 2 * M ≤ α * A * Nlo ^ (-α) := by
      rw [Real.rpow_neg hNlo_pos.le, ← div_eq_mul_inv, le_div_iff₀ (Real.rpow_pos_of_pos hNlo_pos α)]
      linarith [(le_div_iff₀ (mul_pos two_pos hM)).mp hNlo_pow]
    have hpos_sum :
        β * B * (inferenceTokens κ Ctot cinf Tinf Nlo) ^ (-β) +
          β * B * (cinf * Tinf / κ) * (inferenceTokens κ Ctot cinf Tinf Nlo) ^ (-(β + 1)) ≤ M :=
      add_le_add (mul_le_mul_of_nonneg_left (hpow_le hβ) (by positivity))
        (mul_le_mul_of_nonneg_left (hpow_le (by linarith)) (by positivity))
    unfold inferenceScaledSlope; linarith
  let R : ℝ := α * A * Nlo ^ (-α)
  have hR : 0 < R := mul_pos (mul_pos hα hA) (Real.rpow_pos_of_pos hNlo_pos _)
  let dhi : ℝ := min (inferenceTokens κ Ctot cinf Tinf Nlo / 2) ((β * B / (2 * R)) ^ (1 / β))
  have hdhi_pos : 0 < dhi := lt_min (half_pos (inferenceTokens_pos hκ hNlo_pos hNlo_feas))
    (Real.rpow_pos_of_pos (div_pos (mul_pos hβ hB) (mul_pos two_pos hR)) _)
  let Nhi : ℝ := Ctot / (κ * dhi + cinf * Tinf)
  have hden : 0 < κ * dhi + cinf * Tinf := add_pos (mul_pos hκ hdhi_pos) (mul_pos hc hT)
  have hNhi_pos : 0 < Nhi := div_pos hC hden
  have hNhi_feas : cinf * Nhi * Tinf < Ctot := by
    have hfrac : (cinf * Tinf) / (κ * dhi + cinf * Tinf) < 1 :=
      (div_lt_one hden).mpr (by linarith [mul_pos hκ hdhi_pos])
    have : cinf * Nhi * Tinf = Ctot * ((cinf * Tinf) / (κ * dhi + cinf * Tinf)) := by dsimp [Nhi]; ring
    nlinarith
  have hD_Nhi : inferenceTokens κ Ctot cinf Tinf Nhi = dhi := by
    rw [inferenceTokens_eq_sub hκ.ne' hNhi_pos.ne']; dsimp [Nhi]; field_simp [hκ.ne', hC.ne', hden.ne']; ring
  have hNlo_lt_Nhi : Nlo < Nhi := by
    have hDlt : inferenceTokens κ Ctot cinf Tinf Nhi < inferenceTokens κ Ctot cinf Tinf Nlo := by
      rw [hD_Nhi]; exact lt_of_le_of_lt (min_le_left _ _) (half_lt_self (inferenceTokens_pos hκ hNlo_pos hNlo_feas))
    by_contra hnot
    rcases eq_or_lt_of_le (not_lt.mp hnot) with hEq | hgt
    · rw [hEq] at hDlt; exact lt_irrefl _ hDlt
    · exact not_lt_of_gt hDlt (inferenceTokens_strictAnti_N hκ hC hNhi_pos hgt)
  have hslope_hi : 0 < inferenceScaledSlope A B α β κ Ctot cinf Tinf Nhi := by
    have hdhi_pow : dhi ^ β ≤ β * B / (2 * R) := by
      have h1 := Real.rpow_le_rpow hdhi_pos.le (min_le_right _ _) hβ.le
      rwa [← Real.rpow_mul (by positivity), one_div_mul_cancel hβ.ne', Real.rpow_one] at h1
    have hpos_term : 2 * R ≤ β * B * dhi ^ (-β) := by
      rw [Real.rpow_neg hdhi_pos.le, ← div_eq_mul_inv, le_div_iff₀ (Real.rpow_pos_of_pos hdhi_pos β)]
      linarith [(le_div_iff₀ (mul_pos two_pos hR)).mp hdhi_pow]
    have hneg_lt : α * A * Nhi ^ (-α) < R :=
      mul_lt_mul_of_pos_left (rpow_neg_strictAnti hNlo_pos hNlo_lt_Nhi hα) (mul_pos hα hA)
    have h3_nn : 0 ≤ β * B * (cinf * Tinf / κ) * dhi ^ (-(β + 1)) :=
      mul_nonneg (by positivity) (Real.rpow_pos_of_pos hdhi_pos _).le
    unfold inferenceScaledSlope; rw [hD_Nhi]; linarith
  exact ⟨Nlo, Nhi, hNlo_pos, hNlo_lt_Nhi, hNhi_feas, hslope_lo, hslope_hi⟩

/-- **Existence & Uniqueness of the Inference-Adjusted Global Minimizer (via IVT):**
For ALL `A, B, α, β, κ, C_tot, c_inf, T_inf > 0`, there exists a unique feasible model size
`N* ∈ (0, C_tot / (c_inf T_inf))` minimizing `inferenceLoss` globally, and `N* < chinchillaOptN`. -/
theorem inference_exists_unique_global_min_lt_chinchillaOptN {A B α β κ Ctot cinf Tinf : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hα : 0 < α) (hβ : 0 < β) (hκ : 0 < κ) (hC : 0 < Ctot)
    (hc : 0 < cinf) (hT : 0 < Tinf) :
    ∃! Nstar : ℝ,
      0 < Nstar ∧ cinf * Nstar * Tinf < Ctot ∧
      Nstar < chinchillaOptN A B α β κ Ctot ∧
      ∀ N : ℝ, 0 < N → cinf * N * Tinf < Ctot → N ≠ Nstar →
        inferenceLoss A B α β κ Ctot cinf Tinf Nstar < inferenceLoss A B α β κ Ctot cinf Tinf N := by
  obtain ⟨Nlo, Nhi, hNlo_pos, hlt, hNhi_feas, hslope_lo, hslope_hi⟩ :=
    exists_inferenceScaledSlope_bracket hA hB hα hβ hκ hC hc hT
  have hcont : ContinuousOn (inferenceScaledSlope A B α β κ Ctot cinf Tinf) (Set.Icc Nlo Nhi) := fun x hx => by
    have hxpos : 0 < x := lt_of_lt_of_le hNlo_pos hx.1
    have hDx := inferenceTokens_pos hκ hxpos (feasible_of_le hc hT.le hx.2 hNhi_feas)
    have hD_cont : ContinuousAt (inferenceTokens κ Ctot cinf Tinf) x :=
      (ContinuousAt.sub continuousAt_const ((continuousAt_const.mul continuousAt_id).mul continuousAt_const)).div
        (continuousAt_const.mul continuousAt_id) (mul_pos hκ hxpos).ne'
    exact (((continuousAt_const.mul (continuousAt_id.rpow_const (Or.inl hxpos.ne'))).add
      (continuousAt_const.mul (hD_cont.rpow_const (Or.inl hDx.ne')))).add
      (continuousAt_const.mul (hD_cont.rpow_const (Or.inl hDx.ne')))).continuousWithinAt
  obtain ⟨Nstar, hmem, hstat⟩ := intermediate_value_Icc hlt.le hcont ⟨hslope_lo.le, hslope_hi.le⟩
  have hNstar_pos : 0 < Nstar := lt_of_lt_of_le hNlo_pos hmem.1
  have hNstar_feas := feasible_of_le hc hT.le hmem.2 hNhi_feas
  refine ⟨Nstar, ⟨hNstar_pos, hNstar_feas,
    inference_stationary_strictly_lt_chinchillaOptN hA hB hα hβ hκ hC hc hT hNstar_pos hNstar_feas hstat,
    fun N hN hfeas hne => inference_stationary_is_unique_global_min hA hB hα hβ hκ hC hc hT.le
      hNstar_pos hNstar_feas hstat hN hfeas hne⟩, fun N' ⟨hN'pos, hN'feas, _, hN'min⟩ => by_contra fun hne => ?_⟩
  linarith [inference_stationary_is_unique_global_min hA hB hα hβ hκ hC hc hT.le
      hNstar_pos hNstar_feas hstat hN'pos hN'feas hne,
    hN'min Nstar hNstar_pos hNstar_feas (Ne.symm hne)]

end InferenceAdjustedShift

end ChinchillaSection

/-! ## Section 2: `L`-Smooth Descent, `2 / L` Edge-of-Stability Trichotomy & PL Unification -/

section EdgeOfStabilityAndPL

section EdgeOfStability

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- `L`-smoothness quadratic upper bound:
`f(y) ≤ f(x) + ⟨g(x), y - x⟩ + (L / 2) ‖y - x‖²` for all `x, y : E`. -/
def IsLSmooth (f : E → ℝ) (g : E → E) (L : ℝ) : Prop :=
  ∀ x y : E, f y ≤ f x + inner ℝ (g x) (y - x) + (L / 2) * ‖y - x‖ ^ 2

/-- One step of gradient descent with step size `η` along gradient field `g`. -/
def gdStep (g : E → E) (η : ℝ) (w : E) : E :=
  w - η • g w

/-- Homogeneous quadratic form `f(w) = (1 / 2) ⟨w, H w⟩` of a linear operator `H`. -/
noncomputable def quadForm (H : E →ₗ[ℝ] E) (w : E) : ℝ :=
  (1 / 2 : ℝ) * inner ℝ w (H w)

/-- One step of gradient descent on the quadratic form `quadForm H`: `w ↦ w - η H w`. -/
def quadStep (H : E →ₗ[ℝ] E) (η : ℝ) (w : E) : E :=
  w - η • H w

/-- **Exact `L`-Smooth Descent Lemma:**
For any `L`-smooth pair `(f, g)` and ANY step size `η : ℝ`,
`f(w - η g(w)) ≤ f(w) - η (1 - η L / 2) ‖g(w)‖²`. -/
theorem lsmooth_descent_lemma {f : E → ℝ} {g : E → E} {L : ℝ}
    (hsmooth : IsLSmooth f g L) (η : ℝ) (w : E) :
    f (gdStep g η w) ≤ f w - η * (1 - η * L / 2) * ‖g w‖ ^ 2 := by
  have h := hsmooth w (gdStep g η w)
  have hdiff : gdStep g η w - w = -(η • g w) := by unfold gdStep; abel
  rw [hdiff, inner_neg_right, real_inner_smul_right, real_inner_self_eq_norm_sq, norm_neg,
    norm_smul, Real.norm_eq_abs, mul_pow, sq_abs] at h
  linarith

/-- **Strict Descent Below the `2 / L` Edge-of-Stability Threshold:**
Whenever `0 < L`, `0 < η < 2 / L`, and `g w ≠ 0`, one GD step strictly decreases `f`. -/
theorem lsmooth_strict_descent_of_lt_two_div {f : E → ℝ} {g : E → E} {L η : ℝ}
    (hsmooth : IsLSmooth f g L) (hL : 0 < L) (hη0 : 0 < η) (hη2 : η < 2 / L)
    {w : E} (hg : g w ≠ 0) :
    f (gdStep g η w) < f w := by
  have hdesc := lsmooth_descent_lemma hsmooth η w
  have hηL : η * L < 2 := (lt_div_iff₀ hL).mp hη2
  have hdrop : 0 < η * (1 - η * L / 2) * ‖g w‖ ^ 2 :=
    mul_pos (mul_pos hη0 (by linarith)) (pow_pos (norm_pos_iff.mpr hg) 2)
  linarith

/-- **Optimal `L`-Smooth Step Size (`η = 1 / L`):**
`η = 1 / L` uniquely maximizes the guaranteed descent coefficient `η (1 - η L / 2)` over `ℝ`,
achieving `f(w - (1/L) g(w)) ≤ f(w) - (1 / (2 L)) ‖g(w)‖²`. -/
theorem lsmooth_optimal_step_descent {f : E → ℝ} {g : E → E} {L : ℝ}
    (hsmooth : IsLSmooth f g L) (hL : 0 < L) (w : E) :
    f (gdStep g (1 / L) w) ≤ f w - (1 / (2 * L)) * ‖g w‖ ^ 2 ∧
    (∀ η : ℝ, η * (1 - η * L / 2) ≤ (1 / L) * (1 - (1 / L) * L / 2)) ∧
    (∀ η : ℝ, η * (1 - η * L / 2) = (1 / L) * (1 - (1 / L) * L / 2) ↔ η = 1 / L) := by
  have hcoef_eq : (1 / L) * (1 - (1 / L) * L / 2) = 1 / (2 * L) := by field_simp [hL.ne']; ring
  have hident : ∀ η : ℝ, (1 / (2 * L)) - η * (1 - η * L / 2) = (L / 2) * (η - 1 / L) ^ 2 := fun η => by
    field_simp [hL.ne']; ring
  refine ⟨by simpa only [hcoef_eq] using lsmooth_descent_lemma hsmooth (1 / L) w, fun η => ?_, fun η => ?_⟩
  · rw [hcoef_eq]; linarith [hident η, mul_nonneg (show (0 : ℝ) ≤ L / 2 by linarith) (sq_nonneg (η - 1 / L))]
  · rw [hcoef_eq]
    refine ⟨fun heq => ?_, fun h => by rw [h, hcoef_eq]⟩
    have h0 : (L / 2) * (η - 1 / L) ^ 2 = 0 := by linarith [hident η]
    exact sub_eq_zero.mp (sq_eq_zero_iff.mp ((mul_eq_zero.mp h0).resolve_left (by linarith)))

/-- **Exact Quadratic Taylor Identity:**
For any symmetric operator `H`, `quadForm H y = quadForm H x + ⟨H x, y - x⟩ + quadForm H (y - x)`. -/
theorem quadForm_taylor_exact {H : E →ₗ[ℝ] E} (hH : H.IsSymmetric) (x y : E) :
    quadForm H y = quadForm H x + inner ℝ (H x) (y - x) + quadForm H (y - x) := by
  unfold quadForm
  conv_lhs => rw [show y = x + (y - x) by abel]
  rw [map_add, inner_add_left, inner_add_right, inner_add_right]
  have h1 : inner ℝ (y - x) (H x) = inner ℝ x (H (y - x)) :=
    (real_inner_comm (y - x) (H x)).symm.trans (hH x (y - x))
  linarith [hH x (y - x)]

/-- Any symmetric operator `H` with quadratic upper bound `⟨v, H v⟩ ≤ L ‖v‖²` makes
`(quadForm H, H)` strictly `L`-smooth. -/
theorem quadForm_isLSmooth {H : E →ₗ[ℝ] E} (hH : H.IsSymmetric) {L : ℝ}
    (hub : ∀ v : E, inner ℝ v (H v) ≤ L * ‖v‖ ^ 2) :
    IsLSmooth (quadForm H) H L := fun x y => by
  rw [quadForm_taylor_exact hH x y]; unfold quadForm; linarith [hub (y - x)]

/-- **Exact Eigenmode Trajectory of Quadratic Gradient Descent:**
Along any eigenmode `H v = L • v`, `(I - η H)^t v = (1 - η L)^t • v`, with exact norm
`|1 - η L|^t ‖v‖` and exact quadratic energy `(1 - η L)^{2t} quadForm H v`. -/
theorem quadStep_eigen_iter (H : E →ₗ[ℝ] E) {v : E} {L : ℝ}
    (heig : H v = L • v) (η : ℝ) (t : ℕ) :
    (quadStep H η)^[t] v = (1 - η * L) ^ t • v ∧
    ‖(quadStep H η)^[t] v‖ = |1 - η * L| ^ t * ‖v‖ ∧
    quadForm H ((quadStep H η)^[t] v) = (1 - η * L) ^ (2 * t) * quadForm H v := by
  have hvec : (quadStep H η)^[t] v = (1 - η * L) ^ t • v := by
    induction t with
    | zero => simp
    | succ t ih =>
      rw [Function.iterate_succ_apply', ih, quadStep, map_smul, heig, smul_smul, smul_smul, ← sub_smul]
      congr 1; rw [pow_succ']; ring
  refine ⟨hvec, by rw [hvec, norm_smul, Real.norm_eq_abs, abs_pow], ?_⟩
  rw [hvec]; unfold quadForm; rw [map_smul, real_inner_smul_left, real_inner_smul_right]
  rw [show (1 - η * L) ^ (2 * t) = (1 - η * L) ^ t * (1 - η * L) ^ t by rw [← pow_add, show t + t = 2 * t by omega]]
  ring

/-- **Exact 3-Regime Edge-of-Stability Bifurcation Trichotomy (`η = 2 / L`):**
For ANY linear operator `H`, nonzero eigenvector `v` with positive eigenvalue `L > 0`
(`H v = L • v`), and positive step size `η > 0`, letting `w_t = (quadStep H η)^[t] v`:
1. **Stable Convergence (`0 < η < 2 / L`):** `|1 - η L| < 1`, monotone norm & energy decay, and
   `‖w_t‖ → 0` and `quadForm H w_t → 0` as `t → ∞`;
2. **Exact Edge of Stability (`η = 2 / L`):** exact 2-period non-decaying oscillation
   `w_{t+1} = -w_t`, `w_t = (-1)^t • v`, `w_{t+2} = w_t`, `‖w_t‖ = ‖v‖`, and
   `quadForm H w_t = quadForm H v` for all `t`;
3. **Instability / Escape (`η > 2 / L`):** strict monotone growth `‖w_t‖ < ‖w_{t+1}‖` and
   `quadForm H w_t < quadForm H w_{t+1}`, with `‖w_t‖ → +∞` and `quadForm H w_t → +∞`. -/
theorem edge_of_stability_trichotomy (H : E →ₗ[ℝ] E) {v : E} {L η : ℝ}
    (hL : 0 < L) (hv : v ≠ 0) (heig : H v = L • v) (hη : 0 < η) :
    let w : ℕ → E := fun t => (quadStep H η)^[t] v
    (η < 2 / L →
      |1 - η * L| < 1 ∧
      (∀ t, ‖w (t + 1)‖ ≤ ‖w t‖ ∧ quadForm H (w (t + 1)) ≤ quadForm H (w t)) ∧
      Tendsto (fun t => ‖w t‖) atTop (nhds 0) ∧
      Tendsto (fun t => quadForm H (w t)) atTop (nhds 0)) ∧
    (η = 2 / L →
      ∀ t, w t = (-1 : ℝ) ^ t • v ∧ w (t + 1) = -w t ∧ w (t + 2) = w t ∧
        ‖w t‖ = ‖v‖ ∧ quadForm H (w t) = quadForm H v) ∧
    (2 / L < η →
      (∀ t, ‖w t‖ < ‖w (t + 1)‖ ∧ quadForm H (w t) < quadForm H (w (t + 1))) ∧
      Tendsto (fun t => ‖w t‖) atTop atTop ∧
      Tendsto (fun t => quadForm H (w t)) atTop atTop) := by
  intro w
  have hv_pos : 0 < ‖v‖ := norm_pos_iff.mpr hv
  have hfv_pos : 0 < quadForm H v := by
    rw [show quadForm H v = (1 / 2 : ℝ) * L * ‖v‖ ^ 2 by
      unfold quadForm; rw [heig, real_inner_smul_right, real_inner_self_eq_norm_sq]; ring]
    positivity
  have hiter := fun t => quadStep_eigen_iter H heig η t
  refine ⟨?_, ?_, ?_⟩
  · intro hlt
    have hηL_lt2 : η * L < 2 := (lt_div_iff₀ hL).mp hlt
    have habs_lt : |1 - η * L| < 1 := abs_lt.mpr ⟨by linarith, by linarith [mul_pos hη hL]⟩
    have hsq_lt : (1 - η * L) ^ 2 < 1 := by rw [← sq_abs]; nlinarith [abs_nonneg (1 - η * L)]
    refine ⟨habs_lt, fun t => ?_, ?_, ?_⟩
    · constructor
      · change ‖(quadStep H η)^[t + 1] v‖ ≤ ‖(quadStep H η)^[t] v‖
        rw [(hiter (t + 1)).2.1, (hiter t).2.1, pow_succ]
        nlinarith [mul_nonneg (pow_nonneg (abs_nonneg (1 - η * L)) t) hv_pos.le]
      · change quadForm H ((quadStep H η)^[t + 1] v) ≤ quadForm H ((quadStep H η)^[t] v)
        rw [(hiter (t + 1)).2.2, (hiter t).2.2, pow_mul, pow_mul, pow_succ]
        nlinarith [mul_nonneg (pow_nonneg (sq_nonneg (1 - η * L)) t) hfv_pos.le]
    · rw [show (fun t => ‖w t‖) = fun t => |1 - η * L| ^ t * ‖v‖ from funext fun t => (hiter t).2.1]
      simpa only [zero_mul] using (tendsto_pow_atTop_nhds_zero_of_lt_one (abs_nonneg _) habs_lt).mul_const ‖v‖
    · rw [show (fun t => quadForm H (w t)) = fun t => ((1 - η * L) ^ 2) ^ t * quadForm H v from
        funext fun t => by rw [(hiter t).2.2, pow_mul]]
      simpa only [zero_mul] using (tendsto_pow_atTop_nhds_zero_of_lt_one (sq_nonneg _) hsq_lt).mul_const (quadForm H v)
  · intro heq t
    have hmul : 1 - η * L = -1 := by rw [heq, div_mul_cancel₀ _ hL.ne']; norm_num
    have hwt : w t = (-1 : ℝ) ^ t • v := by simpa [w, hmul] using (hiter t).1
    have hwt1 : w (t + 1) = -w t := by
      rw [show w (t + 1) = (-1 : ℝ) ^ (t + 1) • v by simpa [w, hmul] using (hiter (t + 1)).1,
        hwt, pow_succ, mul_neg_one, neg_smul]
    have hwt2 : w (t + 2) = w t := by
      rw [show w (t + 2) = (-1 : ℝ) ^ (t + 2) • v by simpa [w, hmul] using (hiter (t + 2)).1,
        hwt, pow_add, show (-1 : ℝ) ^ 2 = 1 by norm_num, mul_one]
    exact ⟨hwt, hwt1, hwt2, by simpa [w, hmul] using (hiter t).2.1,
      by have := (hiter t).2.2; rw [hmul, pow_mul] at this; simpa [w] using this⟩
  · intro hgt
    have hηL_gt2 : 2 < η * L := (div_lt_iff₀ hL).mp hgt
    have hrate_gt1 : 1 < η * L - 1 := by linarith
    have habs_eq : |1 - η * L| = η * L - 1 := by rw [abs_of_neg (by linarith)]; ring
    have hsq_gt1 : 1 < (η * L - 1) ^ 2 := by nlinarith
    have hsq_eq : (1 - η * L) ^ 2 = (η * L - 1) ^ 2 := by ring
    refine ⟨fun t => ?_, ?_, ?_⟩
    · constructor
      · change ‖(quadStep H η)^[t] v‖ < ‖(quadStep H η)^[t + 1] v‖
        rw [(hiter t).2.1, (hiter (t + 1)).2.1, habs_eq, pow_succ]
        nlinarith [mul_pos (pow_pos (by linarith : 0 < η * L - 1) t) hv_pos]
      · change quadForm H ((quadStep H η)^[t] v) < quadForm H ((quadStep H η)^[t + 1] v)
        rw [(hiter t).2.2, (hiter (t + 1)).2.2, pow_mul, pow_mul, hsq_eq, pow_succ ((η * L - 1) ^ 2) t]
        nlinarith [mul_pos (pow_pos (by linarith : 0 < (η * L - 1) ^ 2) t) hfv_pos]
    · rw [show (fun t => ‖w t‖) = fun t => (η * L - 1) ^ t * ‖v‖ from
        funext fun t => by rw [(hiter t).2.1, habs_eq]]
      exact (tendsto_pow_atTop_atTop_of_one_lt hrate_gt1).atTop_mul_const hv_pos
    · rw [show (fun t => quadForm H (w t)) = fun t => ((η * L - 1) ^ 2) ^ t * quadForm H v from
        funext fun t => by rw [(hiter t).2.2, pow_mul, hsq_eq]]
      exact (tendsto_pow_atTop_atTop_of_one_lt hsq_gt1).atTop_mul_const hfv_pos

/-- **Sharpness of the `2 / λ_max` Sheaf Consensus Threshold:**
Along any nonzero-eigenvalue eigenmode `e_i = sheafEigenbasis F i` (`μ_i > 0`) of the cellular
sheaf Laplacian `L_F`, `sheafStep F η` undergoes the exact 3-regime Edge-of-Stability bifurcation
at `η = 2 / μ_i`. -/
theorem sheafLaplacian_edge_of_stability_bifurcation {V E_g : Type*} [Fintype V] [Fintype E_g]
    {G : DirGraph V E_g} (F : CellularSheaf G)
    (i : Fin (Module.finrank ℝ (C0 F))) {η : ℝ}
    (hμ : 0 < sheafEigenvalues F i) (hη : 0 < η) :
    let e := sheafEigenbasis F i
    let μ := sheafEigenvalues F i
    (η < 2 / μ → Tendsto (fun t => ‖(sheafStep F η)^[t] e‖) atTop (nhds 0)) ∧
    (η = 2 / μ → ∀ t, (sheafStep F η)^[t] e = (-1 : ℝ) ^ t • e ∧
      ‖(sheafStep F η)^[t] e‖ = 1) ∧
    (2 / μ < η → Tendsto (fun t => ‖(sheafStep F η)^[t] e‖) atTop atTop) := by
  intro e μ
  have he_norm : ‖e‖ = 1 := (sheafEigenbasis F).orthonormal.1 i
  have he_ne : e ≠ 0 := fun h0 => by rw [h0, norm_zero] at he_norm; norm_num at he_norm
  have hstep_eq : (sheafStep F η : C0 F → C0 F) = quadStep (sheafLaplacian F) η :=
    funext fun φ => by simp [sheafStep, quadStep]
  have htri := edge_of_stability_trichotomy (sheafLaplacian F) hμ he_ne
    (sheafLaplacian_apply_eigenbasis F i) hη
  rw [hstep_eq]
  exact ⟨fun hlt => (htri.1 hlt).2.2.1,
    fun heq t => ⟨(htri.2.1 heq t).1, (htri.2.1 heq t).2.2.2.1.trans he_norm⟩,
    fun hgt => (htri.2.2 hgt).2.1⟩

end EdgeOfStability

section PolyakLojasiewicz

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Polyak–Łojasiewicz (PL) gradient-dominance inequality with floor `fStar` and constant `μ`:
`μ * (f x - fStar) ≤ (1 / 2) * ‖g x‖²` for all `x : E`. -/
def SatisfiesPL (f : E → ℝ) (g : E → E) (fStar μ : ℝ) : Prop :=
  ∀ x : E, μ * (f x - fStar) ≤ (1 / 2 : ℝ) * ‖g x‖ ^ 2

/-- **Exact PL 1-Step Contraction (Full `(0, 2 / L]` Step Range):**
Under `IsLSmooth f g L` and `SatisfiesPL f g fStar μ`, for ANY `η` with `0 ≤ η * (1 - η * L / 2)`:
`f(w - η g(w)) - f* ≤ (1 - 2 μ η (1 - η L / 2)) * (f(w) - f*)`. -/
theorem pl_one_step_contraction_exact {f : E → ℝ} {g : E → E} {fStar μ L η : ℝ}
    (hsmooth : IsLSmooth f g L) (hpl : SatisfiesPL f g fStar μ)
    (hcoef : 0 ≤ η * (1 - η * L / 2)) (w : E) :
    f (gdStep g η w) - fStar ≤
      (1 - 2 * μ * η * (1 - η * L / 2)) * (f w - fStar) := by
  have hdesc := lsmooth_descent_lemma hsmooth η w
  have hmul := mul_le_mul_of_nonneg_left (show 2 * μ * (f w - fStar) ≤ ‖g w‖ ^ 2 by linarith [hpl w]) hcoef
  nlinarith

/-- **Standard PL 1-Step Contraction (`0 ≤ η ≤ 1 / L`):**
For `0 < L`, `0 ≤ η ≤ 1 / L`, and `fStar ≤ f w`, `f(w - η g(w)) - f* ≤ (1 - μ η) * (f(w) - f*)`. -/
theorem pl_one_step_contraction_standard {f : E → ℝ} {g : E → E} {fStar μ L η : ℝ}
    (hsmooth : IsLSmooth f g L) (hpl : SatisfiesPL f g fStar μ)
    (hμ0 : 0 ≤ μ) (hL : 0 < L) (hη0 : 0 ≤ η) (hηL : η ≤ 1 / L)
    {w : E} (hw : fStar ≤ f w) :
    f (gdStep g η w) - fStar ≤ (1 - μ * η) * (f w - fStar) := by
  have hηL_le1 : η * L ≤ 1 := (le_div_iff₀ hL).mp hηL
  have hex := pl_one_step_contraction_exact hsmooth hpl (mul_nonneg hη0 (by linarith)) w
  have h1 : μ * η ≤ 2 * μ * η * (1 - η * L / 2) := by nlinarith [mul_nonneg hμ0 hη0]
  nlinarith

/-- **Automatic PL–Smoothness Compatibility (`μ ≤ L`):**
Whenever `f` is `L`-smooth (`L > 0`), `μ`-PL with lower bound `fStar ≤ f`, and non-constant
(`∃ x, fStar < f x`), necessarily `μ ≤ L`. -/
theorem pl_mu_le_L {f : E → ℝ} {g : E → E} {fStar μ L : ℝ}
    (hsmooth : IsLSmooth f g L) (hpl : SatisfiesPL f g fStar μ)
    (hmin : ∀ x, fStar ≤ f x) (hL : 0 < L)
    (hnonconst : ∃ x, fStar < f x) :
    μ ≤ L := by
  rcases hnonconst with ⟨x, hx⟩
  have h1 : (1 / (2 * L)) * ‖g x‖ ^ 2 ≤ f x - fStar := by
    linarith [(lsmooth_optimal_step_descent hsmooth hL x).1, hmin (gdStep g (1 / L) x)]
  have h2 : (1 / L) * (μ * (f x - fStar)) ≤ (1 / (2 * L)) * ‖g x‖ ^ 2 := by
    rw [show (1 / (2 * L)) * ‖g x‖ ^ 2 = (1 / L) * ((1 / 2 : ℝ) * ‖g x‖ ^ 2) by ring]
    exact mul_le_mul_of_nonneg_left (hpl x) (div_pos one_pos hL).le
  have h3 : μ / L * (f x - fStar) ≤ f x - fStar := by
    have : (1 / L) * (μ * (f x - fStar)) = μ / L * (f x - fStar) := by ring
    linarith
  exact (div_le_one hL).mp (by nlinarith [sub_pos.mpr hx])

/-- **Polyak–Łojasiewicz Global Geometric Convergence (`0 < η ≤ 1 / L`):**
Under `IsLSmooth f g L` (`L > 0`), `SatisfiesPL f g fStar μ` (`μ > 0`), and `∀ x, fStar ≤ f x`:
1. for EVERY `t : ℕ`, `f(w_t) - f* ≤ (1 - μ η)^t * (f(w_0) - f*)`;
2. for `0 < η`, `f(w_t) → f*` as `t → ∞`. -/
theorem pl_geometric_convergence {f : E → ℝ} {g : E → E} {fStar μ L η : ℝ}
    (hsmooth : IsLSmooth f g L) (hpl : SatisfiesPL f g fStar μ)
    (hmin : ∀ x, fStar ≤ f x)
    (hμ : 0 < μ) (hL : 0 < L) (hη0 : 0 ≤ η) (hηL : η ≤ 1 / L) (w₀ : E) :
    (∀ t : ℕ, f ((gdStep g η)^[t] w₀) - fStar ≤ (1 - μ * η) ^ t * (f w₀ - fStar)) ∧
    (0 < η → Tendsto (fun t => f ((gdStep g η)^[t] w₀)) atTop (nhds fStar)) := by
  by_cases hconst : ∀ x, f x = fStar
  · exact ⟨fun t => by rw [hconst, hconst, sub_self, mul_zero],
      fun _ => by rw [show (fun t => f ((gdStep g η)^[t] w₀)) = fun _ => fStar from funext fun _ => hconst _]; exact tendsto_const_nhds⟩
  · push Not at hconst
    rcases hconst with ⟨x0, hx0⟩
    have hμL : μ ≤ L := pl_mu_le_L hsmooth hpl hmin hL ⟨x0, lt_of_le_of_ne (hmin x0) (Ne.symm hx0)⟩
    have hηL_le1 : η * L ≤ 1 := (le_div_iff₀ hL).mp hηL
    have hrate_nn : 0 ≤ 1 - μ * η := by nlinarith
    have hdecay : ∀ t : ℕ, f ((gdStep g η)^[t] w₀) - fStar ≤ (1 - μ * η) ^ t * (f w₀ - fStar) := fun t => by
      induction t with
      | zero => simp
      | succ t ih =>
        rw [Function.iterate_succ_apply']
        calc f (gdStep g η ((gdStep g η)^[t] w₀)) - fStar
            ≤ (1 - μ * η) * (f ((gdStep g η)^[t] w₀) - fStar) :=
              pl_one_step_contraction_standard hsmooth hpl hμ.le hL hη0 hηL (hmin _)
          _ ≤ (1 - μ * η) * ((1 - μ * η) ^ t * (f w₀ - fStar)) := mul_le_mul_of_nonneg_left ih hrate_nn
          _ = (1 - μ * η) ^ (t + 1) * (f w₀ - fStar) := by rw [pow_succ']; ring
    refine ⟨hdecay, fun hηpos => ?_⟩
    have hpow : Tendsto (fun t : ℕ => (1 - μ * η) ^ t * (f w₀ - fStar)) atTop (nhds 0) := by
      simpa only [zero_mul] using
        (tendsto_pow_atTop_nhds_zero_of_lt_one hrate_nn (by nlinarith [mul_pos hμ hηpos])).mul_const (f w₀ - fStar)
    simpa [sub_add_cancel] using (squeeze_zero (fun t => sub_nonneg.mpr (hmin _)) hdecay hpow).add_const fStar

/-- **Optimal-Step PL Condition-Number Rate (`η = 1 / L`):**
At `η = 1 / L`, `f(w_t) - f* ≤ (1 - μ / L)^t * (f(w_0) - f*)` and `f(w_t) → f*`. -/
theorem pl_optimal_step_geometric_convergence {f : E → ℝ} {g : E → E} {fStar μ L : ℝ}
    (hsmooth : IsLSmooth f g L) (hpl : SatisfiesPL f g fStar μ)
    (hmin : ∀ x, fStar ≤ f x) (hμ : 0 < μ) (hL : 0 < L) (w₀ : E) :
    (∀ t : ℕ, f ((gdStep g (1 / L))^[t] w₀) - fStar ≤ (1 - μ / L) ^ t * (f w₀ - fStar)) ∧
    Tendsto (fun t => f ((gdStep g (1 / L))^[t] w₀)) atTop (nhds fStar) := by
  have h := pl_geometric_convergence hsmooth hpl hmin hμ hL (div_nonneg zero_le_one hL.le) le_rfl w₀
  rw [show μ * (1 / L) = μ / L by ring] at h
  exact ⟨h.1, h.2 (div_pos one_pos hL)⟩

/-- Least-squares associative-memory loss `F(w) = (1/2) ∑_j (⟨k_j, w⟩ - y_j)²`. -/
noncomputable def kaczmarzLoss {dk m : ℕ} (k : Fin m → EuclideanSpace ℝ (Fin dk)) (y : Fin m → ℝ)
    (w : EuclideanSpace ℝ (Fin dk)) : ℝ :=
  (1 / 2 : ℝ) * ∑ j : Fin m, (inner ℝ (k j) w - y j) ^ 2

/-- Exact Euclidean gradient `∇F(w) = ∑_j (⟨k_j, w⟩ - y_j) • k_j` of `kaczmarzLoss`. -/
noncomputable def kaczmarzGrad {dk m : ℕ} (k : Fin m → EuclideanSpace ℝ (Fin dk)) (y : Fin m → ℝ)
    (w : EuclideanSpace ℝ (Fin dk)) : EuclideanSpace ℝ (Fin dk) :=
  ∑ j : Fin m, (inner ℝ (k j) w - y j) • k j

/-- Exact equivalence between the `Fin dk → ℝ` lower frame condition and the
`EuclideanSpace ℝ (Fin dk)` lower frame condition. -/
theorem kaczmarz_frame_iff_euclidean {dk m : ℕ} (k : Fin m → Fin dk → ℝ) (cmin : ℝ) :
    (∀ u : Fin dk → ℝ, cmin * (u ⬝ᵥ u) ≤ ∑ j : Fin m, (k j ⬝ᵥ u) ^ 2) ↔
    (∀ u : EuclideanSpace ℝ (Fin dk),
      cmin * ‖u‖ ^ 2 ≤ ∑ j : Fin m, (inner ℝ (WithLp.toLp 2 (k j)) u) ^ 2) := by
  have hnorm : ∀ u : EuclideanSpace ℝ (Fin dk), ‖u‖ ^ 2 = u.ofLp ⬝ᵥ u.ofLp := fun u => by
    rw [EuclideanSpace.norm_sq_eq]; simp only [Real.norm_eq_abs, sq_abs]; simp only [dotProduct, sq]
  have hinner : ∀ (j : Fin m) (u : EuclideanSpace ℝ (Fin dk)),
      inner ℝ (WithLp.toLp 2 (k j)) u = k j ⬝ᵥ u.ofLp := fun j u => by
    rw [PiLp.inner_apply]; simp only [RCLike.inner_apply, conj_trivial, dotProduct]
    exact Finset.sum_congr rfl fun _ _ => mul_comm _ _
  exact ⟨fun h u => by rw [hnorm u]; simpa only [hinner] using h u.ofLp,
    fun h u => by have hu := h (WithLp.toLp 2 u); rw [hnorm] at hu; simpa only [hinner] using hu⟩

/-- **Exact Quadratic Taylor Identity for Associative-Memory Least-Squares Loss:**
`F(z) = F(w) + ⟨∇F(w), z - w⟩ + (1/2) ∑_j ⟨k_j, z - w⟩²`. -/
theorem kaczmarzLoss_taylor_exact {dk m : ℕ} (k : Fin m → EuclideanSpace ℝ (Fin dk))
    (y : Fin m → ℝ) (w z : EuclideanSpace ℝ (Fin dk)) :
    kaczmarzLoss k y z = kaczmarzLoss k y w + inner ℝ (kaczmarzGrad k y w) (z - w) +
      (1 / 2 : ℝ) * ∑ j : Fin m, (inner ℝ (k j) (z - w)) ^ 2 := by
  unfold kaczmarzLoss kaczmarzGrad
  rw [sum_inner, Finset.sum_congr rfl fun j _ => real_inner_smul_left _ _ _]
  have hterm : ∀ j : Fin m, (inner ℝ (k j) z - y j) ^ 2 =
      (inner ℝ (k j) w - y j) ^ 2 + 2 * ((inner ℝ (k j) w - y j) * inner ℝ (k j) (z - w)) +
        (inner ℝ (k j) (z - w)) ^ 2 := fun j => by
    rw [show inner ℝ (k j) z - y j = (inner ℝ (k j) w - y j) + inner ℝ (k j) (z - w) by rw [inner_sub_right]; ring]
    ring
  rw [Finset.sum_congr rfl fun j _ => hterm j, Finset.sum_add_distrib, Finset.sum_add_distrib,
    ← Finset.mul_sum]
  ring

/-- **Full-Rank Key Frame Implies Exact Polyak–Łojasiewicz Inequality:**
For any consistent targets `y_j = ⟨k_j, w*⟩`, a lower frame bound `c_min ‖u‖² ≤ ∑_j ⟨k_j, u⟩²`
implies exact `SatisfiesPL (kaczmarzLoss k y) (kaczmarzGrad k y) 0 c_min`. -/
theorem kaczmarz_frame_satisfies_pl {dk m : ℕ} (k : Fin m → EuclideanSpace ℝ (Fin dk))
    (wStar : EuclideanSpace ℝ (Fin dk)) {cmin : ℝ}
    (hframe : ∀ u : EuclideanSpace ℝ (Fin dk),
      cmin * ‖u‖ ^ 2 ≤ ∑ j : Fin m, (inner ℝ (k j) u) ^ 2) :
    SatisfiesPL (kaczmarzLoss k (fun j => inner ℝ (k j) wStar))
      (kaczmarzGrad k (fun j => inner ℝ (k j) wStar)) 0 cmin := fun w => by
  let y : Fin m → ℝ := fun j => inner ℝ (k j) wStar
  let S : ℝ := ∑ j : Fin m, (inner ℝ (k j) w - y j) ^ 2
  have hS_nn : 0 ≤ S := Finset.sum_nonneg fun _ _ => sq_nonneg _
  change cmin * ((1 / 2 : ℝ) * S - 0) ≤ (1 / 2 : ℝ) * ‖kaczmarzGrad k y w‖ ^ 2
  rw [sub_zero]
  by_cases hc : cmin ≤ 0
  · nlinarith [sq_nonneg ‖kaczmarzGrad k y w‖]
  · push Not at hc
    have hinner_grad : inner ℝ (kaczmarzGrad k y w) (w - wStar) = S := by
      unfold kaczmarzGrad; rw [sum_inner]
      exact Finset.sum_congr rfl fun j _ => by rw [real_inner_smul_left, inner_sub_right]; dsimp only [y]; ring
    have hcs_sq : S ^ 2 ≤ ‖kaczmarzGrad k y w‖ ^ 2 * ‖w - wStar‖ ^ 2 := by
      have := mul_self_le_mul_self hS_nn (hinner_grad ▸ real_inner_le_norm (kaczmarzGrad k y w) (w - wStar))
      linarith
    have hfr : cmin * ‖w - wStar‖ ^ 2 ≤ S := by
      rw [show S = ∑ j : Fin m, (inner ℝ (k j) (w - wStar)) ^ 2 from
        Finset.sum_congr rfl fun j _ => by rw [inner_sub_right]]
      exact hframe (w - wStar)
    have hprod : cmin * S ^ 2 ≤ ‖kaczmarzGrad k y w‖ ^ 2 * S := calc
      cmin * S ^ 2 ≤ cmin * (‖kaczmarzGrad k y w‖ ^ 2 * ‖w - wStar‖ ^ 2) := mul_le_mul_of_nonneg_left hcs_sq hc.le
      _ = ‖kaczmarzGrad k y w‖ ^ 2 * (cmin * ‖w - wStar‖ ^ 2) := by ring
      _ ≤ ‖kaczmarzGrad k y w‖ ^ 2 * S := mul_le_mul_of_nonneg_left hfr (sq_nonneg _)
    by_cases hS0 : S = 0
    · rw [hS0]; nlinarith [sq_nonneg ‖kaczmarzGrad k y w‖]
    · have hS_pos : 0 < S := lt_of_le_of_ne hS_nn (Ne.symm hS0)
      nlinarith

/-- **Frame–Kaczmarz Global PL Geometric Convergence:**
For ANY consistent associative-memory key frame with frame bounds `0 < c_min` and `0 < c_max`:
optimal batch GD (`η = 1 / c_max`) converges globally at exact condition-number rate
`(1 - c_min / c_max)^t * F(w_0)` → `0`. -/
theorem kaczmarz_frame_pl_geometric_convergence {dk m : ℕ}
    (k : Fin m → EuclideanSpace ℝ (Fin dk)) (wStar : EuclideanSpace ℝ (Fin dk))
    {cmin cmax : ℝ} (hcmin : 0 < cmin) (hcmax : 0 < cmax)
    (hlo : ∀ u : EuclideanSpace ℝ (Fin dk), cmin * ‖u‖ ^ 2 ≤ ∑ j : Fin m, (inner ℝ (k j) u) ^ 2)
    (hhi : ∀ u : EuclideanSpace ℝ (Fin dk), ∑ j : Fin m, (inner ℝ (k j) u) ^ 2 ≤ cmax * ‖u‖ ^ 2)
    (w₀ : EuclideanSpace ℝ (Fin dk)) :
    let y : Fin m → ℝ := fun j => inner ℝ (k j) wStar
    IsLSmooth (kaczmarzLoss k y) (kaczmarzGrad k y) cmax ∧
    SatisfiesPL (kaczmarzLoss k y) (kaczmarzGrad k y) 0 cmin ∧
    (∀ t : ℕ, kaczmarzLoss k y ((gdStep (kaczmarzGrad k y) (1 / cmax))^[t] w₀) ≤
      (1 - cmin / cmax) ^ t * kaczmarzLoss k y w₀) ∧
    Tendsto (fun t => kaczmarzLoss k y ((gdStep (kaczmarzGrad k y) (1 / cmax))^[t] w₀))
      atTop (nhds 0) := by
  intro y
  have hsmooth : IsLSmooth (kaczmarzLoss k y) (kaczmarzGrad k y) cmax := fun w z => by
    rw [kaczmarzLoss_taylor_exact k y w z]; linarith [hhi (z - w)]
  have hpl := kaczmarz_frame_satisfies_pl k wStar hlo
  have hmin : ∀ w, (0 : ℝ) ≤ kaczmarzLoss k y w := fun _ =>
    mul_nonneg (by norm_num) (Finset.sum_nonneg fun _ _ => sq_nonneg _)
  have hconv := pl_optimal_step_geometric_convergence hsmooth hpl hmin hcmin hcmax w₀
  exact ⟨hsmooth, hpl, fun t => by simpa only [sub_zero] using hconv.1 t, hconv.2⟩

/-- Forced cellular-sheaf disagreement energy `E_ω(φ) = (1/2) ‖δ₀ φ - ω‖²`. -/
noncomputable def sheafForcedEnergy {V E_g : Type*} [Fintype V] [Fintype E_g] {G : DirGraph V E_g}
    (F : CellularSheaf G) (ω : C1 F) (φ : C0 F) : ℝ :=
  (1 / 2 : ℝ) * ‖δ0 F φ - ω‖ ^ 2

/-- Exact gradient `∇E_ω(φ) = L_F φ - δ₀ᵀ ω` of the forced sheaf disagreement energy. -/
noncomputable def sheafForcedGrad {V E_g : Type*} [Fintype V] [Fintype E_g] {G : DirGraph V E_g}
    (F : CellularSheaf G) (ω : C1 F) (φ : C0 F) : C0 F :=
  sheafLaplacian F φ - δ0Adjoint F ω

/-- **Forced Sheaf Energy Satisfies Exact Smoothness & Polyak–Łojasiewicz Globally (Even with
Nonzero Gauge Kernel `H⁰ ≠ 0` and Nonzero Cohomology Floor `H¹ ≠ 0`):**
For ANY cellular sheaf `F` with spectral gap `0 < λ₁ ≤ λ_max` on `(H⁰ F)ᗮ` and ANY Hodge-decomposed
target `ω = δ₀ φ* + h` (`h ∈ Harmonic1 F`):
1. `IsLSmooth (sheafForcedEnergy F ω) (sheafForcedGrad F ω) lmax`;
2. `SatisfiesPL (sheafForcedEnergy F ω) (sheafForcedGrad F ω) ((1 / 2) * ‖h‖ ^ 2) lmin`;
3. `forcedSheafStep F ω (1 / lmax)` converges geometrically at PL rate `(1 - lmin / lmax)^t`
   directly to the harmonic cohomology floor `(1/2) ‖h‖²`. -/
theorem sheaf_forced_energy_pl_unification {V E_g : Type*} [Fintype V] [Fintype E_g]
    {G : DirGraph V E_g} (F : CellularSheaf G) {lmin lmax : ℝ}
    (hl1 : 0 < lmin) (hle : lmin ≤ lmax)
    (hgap : ∀ ψ ∈ (H0 F)ᗮ,
      lmin * ‖ψ‖ ^ 2 ≤ inner ℝ ψ (sheafLaplacian F ψ) ∧
      inner ℝ ψ (sheafLaplacian F ψ) ≤ lmax * ‖ψ‖ ^ 2)
    {ω : C1 F} {φstar : C0 F} {h : C1 F}
    (hdecomp : ω = δ0 F φstar + h) (hh : h ∈ Harmonic1 F) (φ₀ : C0 F) :
    IsLSmooth (sheafForcedEnergy F ω) (sheafForcedGrad F ω) lmax ∧
    SatisfiesPL (sheafForcedEnergy F ω) (sheafForcedGrad F ω) ((1 / 2 : ℝ) * ‖h‖ ^ 2) lmin ∧
    (∀ t : ℕ, sheafForcedEnergy F ω ((forcedSheafStep F ω (1 / lmax))^[t] φ₀) -
        (1 / 2 : ℝ) * ‖h‖ ^ 2 ≤
      (1 - lmin / lmax) ^ t * (sheafForcedEnergy F ω φ₀ - (1 / 2 : ℝ) * ‖h‖ ^ 2)) ∧
    Tendsto (fun t => sheafForcedEnergy F ω ((forcedSheafStep F ω (1 / lmax))^[t] φ₀))
      atTop (nhds ((1 / 2 : ℝ) * ‖h‖ ^ 2)) := by
  have hlmax : 0 < lmax := lt_of_lt_of_le hl1 hle
  have hgrad_sub : ∀ φ : C0 F, sheafForcedGrad F ω φ = sheafLaplacian F (φ - φstar) := fun φ => by
    have hadj : δ0Adjoint F ω = sheafLaplacian F φstar := by
      rw [hdecomp, map_add, LinearMap.mem_ker.mp hh, add_zero]; rfl
    unfold sheafForcedGrad; rw [hadj, map_sub]
  have hsmooth : IsLSmooth (sheafForcedEnergy F ω) (sheafForcedGrad F ω) lmax := fun φ ψ => by
    unfold sheafForcedEnergy
    rw [show δ0 F ψ - ω = (δ0 F φ - ω) + δ0 F (ψ - φ) by rw [map_sub]; abel, norm_add_sq_real]
    have hinner : inner ℝ (δ0 F φ - ω) (δ0 F (ψ - φ)) = inner ℝ (sheafForcedGrad F ω φ) (ψ - φ) := by
      unfold sheafForcedGrad
      rw [real_inner_comm, ← LinearMap.adjoint_inner_right (δ0 F) (ψ - φ) (δ0 F φ - ω), real_inner_comm]
      change inner ℝ (δ0Adjoint F (δ0 F φ - ω)) (ψ - φ) = _; rw [map_sub]; rfl
    have hub : ‖δ0 F (ψ - φ)‖ ^ 2 ≤ lmax * ‖ψ - φ‖ ^ 2 := by
      rw [← (sheafLaplacian_psd F (ψ - φ)).1, inner_sheafLaplacian_eq_sum_eigenbasis,
        norm_sq_eq_sum_eigenbasis F (ψ - φ), Finset.mul_sum]
      refine Finset.sum_le_sum fun i _ => ?_
      by_cases hμ : sheafEigenvalues F i = 0
      · rw [hμ, zero_mul]; exact mul_nonneg hlmax.le (sq_nonneg _)
      · exact mul_le_mul_of_nonneg_right (sheafEigenvalues_bounds_of_spectral_gap F hgap hμ).2 (sq_nonneg _)
    linarith
  have hpl : SatisfiesPL (sheafForcedEnergy F ω) (sheafForcedGrad F ω) ((1 / 2 : ℝ) * ‖h‖ ^ 2) lmin := fun φ => by
    unfold sheafForcedEnergy
    have hdiff_e : (1 / 2 : ℝ) * ‖δ0 F φ - ω‖ ^ 2 - (1 / 2 : ℝ) * ‖h‖ ^ 2 = (1 / 2 : ℝ) * ‖δ0 F (φ - φstar)‖ ^ 2 := by
      rw [norm_sub_rev (δ0 F φ) ω, (sheaf_hodge_min_l2 F hdecomp hh φ).1,
        show ‖δ0 F (φstar - φ)‖ = ‖δ0 F (φ - φstar)‖ by rw [show φstar - φ = -(φ - φstar) by abel, map_neg, norm_neg]]
      ring
    rw [hdiff_e, hgrad_sub φ, ← (sheafLaplacian_psd F (φ - φstar)).1, inner_sheafLaplacian_eq_sum_eigenbasis,
      norm_sq_eq_sum_eigenbasis F (sheafLaplacian F (φ - φstar))]
    have hsum_le : lmin * (∑ i : Fin (Module.finrank ℝ (C0 F)),
          sheafEigenvalues F i * ((sheafEigenbasis F).repr (φ - φstar) i) ^ 2) ≤
        ∑ i : Fin (Module.finrank ℝ (C0 F)), ((sheafEigenbasis F).repr (sheafLaplacian F (φ - φstar)) i) ^ 2 := by
      rw [Finset.mul_sum]
      refine Finset.sum_le_sum fun i _ => ?_
      rw [sheafLaplacian_repr_eigenbasis, mul_pow]
      by_cases hμ : sheafEigenvalues F i = 0
      · simp [hμ]
      · have hb := sheafEigenvalues_bounds_of_spectral_gap F hgap hμ
        have hsq : lmin * sheafEigenvalues F i ≤ (sheafEigenvalues F i) ^ 2 := by
          nlinarith [sheafEigenvalues_nonneg F i]
        linarith [mul_le_mul_of_nonneg_right hsq (sq_nonneg ((sheafEigenbasis F).repr (φ - φstar) i))]
    linarith
  have hmin : ∀ φ : C0 F, (1 / 2 : ℝ) * ‖h‖ ^ 2 ≤ sheafForcedEnergy F ω φ := fun φ => by
    unfold sheafForcedEnergy; rw [norm_sub_rev, (sheaf_hodge_min_l2 F hdecomp hh φ).1]
    linarith [sq_nonneg ‖δ0 F (φstar - φ)‖]
  have hconv := pl_optimal_step_geometric_convergence hsmooth hpl hmin hl1 hlmax φ₀
  exact ⟨hsmooth, hpl, hconv.1, hconv.2⟩

end PolyakLojasiewicz

end EdgeOfStabilityAndPL

/-! ## Section 3: Exact Finite-Batch Stochastic-Noise `O(η²)` Noether Imbalance Drift -/

section StochasticNoetherDrift

/-- Weighted mean matrix `Ḡ = ∑_{i ∈ s} p_i G_i` of a finite mini-batch gradient distribution. -/
def weightedMean {ι : Type*} {m n : ℕ} (s : Finset ι) (p : ι → ℝ)
    (G : ι → Matrix (Fin m) (Fin n) ℝ) : Matrix (Fin m) (Fin n) ℝ :=
  ∑ i ∈ s, p i • G i

/-- Right gradient-noise covariance `Cov_R = ∑_{i ∈ s} p_i (G_i - Ḡ)ᵀ (G_i - Ḡ)`. -/
def rightNoiseCov {ι : Type*} {m n : ℕ} (s : Finset ι) (p : ι → ℝ)
    (G : ι → Matrix (Fin m) (Fin n) ℝ) : Matrix (Fin n) (Fin n) ℝ :=
  let Gbar := weightedMean s p G
  ∑ i ∈ s, p i • ((G i - Gbar)ᵀ * (G i - Gbar))

/-- Left gradient-noise covariance `Cov_L = ∑_{i ∈ s} p_i (G_i - Ḡ) (G_i - Ḡ)ᵀ`. -/
def leftNoiseCov {ι : Type*} {m n : ℕ} (s : Finset ι) (p : ι → ℝ)
    (G : ι → Matrix (Fin m) (Fin n) ℝ) : Matrix (Fin m) (Fin m) ℝ :=
  let Gbar := weightedMean s p G
  ∑ i ∈ s, p i • ((G i - Gbar) * (G i - Gbar)ᵀ)

private theorem sum_smul_mul_right {ι : Type*} {a b c : ℕ} (s : Finset ι) (p : ι → ℝ)
    (X : ι → Matrix (Fin a) (Fin b) ℝ) (Y : Matrix (Fin b) (Fin c) ℝ) :
    ∑ i ∈ s, p i • (X i * Y) = (∑ i ∈ s, p i • X i) * Y := by
  rw [Matrix.sum_mul]; exact Finset.sum_congr rfl fun _ _ => (Matrix.smul_mul _ _ _).symm

private theorem sum_smul_mul_left {ι : Type*} {a b c : ℕ} (s : Finset ι) (p : ι → ℝ)
    (X : Matrix (Fin a) (Fin b) ℝ) (Y : ι → Matrix (Fin b) (Fin c) ℝ) :
    ∑ i ∈ s, p i • (X * Y i) = X * (∑ i ∈ s, p i • Y i) := by
  rw [Matrix.mul_sum]; exact Finset.sum_congr rfl fun _ _ => (Matrix.mul_smul _ _ _).symm

private theorem transpose_sum_smul {ι : Type*} {a b : ℕ} (s : Finset ι) (p : ι → ℝ)
    (X : ι → Matrix (Fin a) (Fin b) ℝ) :
    (∑ i ∈ s, p i • X i)ᵀ = ∑ i ∈ s, p i • (X i)ᵀ := by
  ext r c; simp only [Matrix.transpose_apply, Matrix.sum_apply, Matrix.smul_apply, smul_eq_mul]

/-- Zero-mean centered mini-batch perturbations: `∑_{i ∈ s} p_i (G_i - Ḡ) = 0`. -/
theorem weighted_perturbation_mean_zero {ι : Type*} {m n : ℕ} (s : Finset ι) (p : ι → ℝ)
    (hp : ∑ i ∈ s, p i = 1) (G : ι → Matrix (Fin m) (Fin n) ℝ) :
    ∑ i ∈ s, p i • (G i - weightedMean s p G) = 0 := by
  simp_rw [smul_sub]
  rw [Finset.sum_sub_distrib, ← Finset.sum_smul, hp, one_smul]
  exact sub_self (weightedMean s p G)

/-- **Exact Right Matrix Bias–Variance Identity:**
`∑ p_i (G_iᵀ G_i) = Ḡᵀ Ḡ + Cov_R`. -/
theorem second_moment_right_bias_variance {ι : Type*} {m n : ℕ} (s : Finset ι) (p : ι → ℝ)
    (hp : ∑ i ∈ s, p i = 1) (G : ι → Matrix (Fin m) (Fin n) ℝ) :
    ∑ i ∈ s, p i • ((G i)ᵀ * G i) =
      (weightedMean s p G)ᵀ * (weightedMean s p G) + rightNoiseCov s p G := by
  let Gbar := weightedMean s p G
  let ξ : ι → Matrix (Fin m) (Fin n) ℝ := fun i => G i - Gbar
  have hξ0 : ∑ i ∈ s, p i • ξ i = 0 := weighted_perturbation_mean_zero s p hp G
  have hexpand : ∀ i : ι, p i • ((G i)ᵀ * G i) =
      p i • (Gbarᵀ * Gbar) + p i • ((ξ i)ᵀ * Gbar) + p i • (Gbarᵀ * ξ i) + p i • ((ξ i)ᵀ * ξ i) := fun i => by
    rw [show G i = ξ i + Gbar by simp [ξ], Matrix.transpose_add, Matrix.add_mul, Matrix.mul_add,
      Matrix.mul_add]
    simp only [smul_add]; abel
  calc ∑ i ∈ s, p i • ((G i)ᵀ * G i)
      = ∑ i ∈ s, (p i • (Gbarᵀ * Gbar) + p i • ((ξ i)ᵀ * Gbar) + p i • (Gbarᵀ * ξ i) + p i • ((ξ i)ᵀ * ξ i)) :=
        Finset.sum_congr rfl fun i _ => hexpand i
    _ = ((∑ i ∈ s, p i) • (Gbarᵀ * Gbar)) + ((∑ i ∈ s, p i • ξ i)ᵀ * Gbar) +
          (Gbarᵀ * (∑ i ∈ s, p i • ξ i)) + rightNoiseCov s p G := by
        rw [Finset.sum_add_distrib, Finset.sum_add_distrib, Finset.sum_add_distrib, ← Finset.sum_smul,
          sum_smul_mul_right, ← transpose_sum_smul, sum_smul_mul_left]; rfl
    _ = Gbarᵀ * Gbar + rightNoiseCov s p G := by
        rw [hp, one_smul, hξ0, Matrix.transpose_zero, Matrix.zero_mul, Matrix.mul_zero, add_zero, add_zero]

/-- **Exact Left Matrix Bias–Variance Identity:**
`∑ p_i (G_i G_iᵀ) = Ḡ Ḡᵀ + Cov_L`. -/
theorem second_moment_left_bias_variance {ι : Type*} {m n : ℕ} (s : Finset ι) (p : ι → ℝ)
    (hp : ∑ i ∈ s, p i = 1) (G : ι → Matrix (Fin m) (Fin n) ℝ) :
    ∑ i ∈ s, p i • (G i * (G i)ᵀ) =
      (weightedMean s p G) * (weightedMean s p G)ᵀ + leftNoiseCov s p G := by
  have h := second_moment_right_bias_variance s p hp (fun i => (G i)ᵀ)
  have hmean : weightedMean s p (fun i => (G i)ᵀ) = (weightedMean s p G)ᵀ :=
    (transpose_sum_smul s p G).symm
  have hcov : rightNoiseCov s p (fun i => (G i)ᵀ) = leftNoiseCov s p G := by
    unfold rightNoiseCov leftNoiseCov
    dsimp only; rw [hmean]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [← Matrix.transpose_sub, Matrix.transpose_transpose]
  simpa only [Matrix.transpose_transpose, hmean, hcov] using h

/-- **Cyclic Trace Identity for Gradient-Noise Covariances:**
`tr(Cov_R) = tr(Cov_L)` for EVERY finite mini-batch distribution `(s, p, G)`. -/
theorem trace_rightNoiseCov_eq_trace_leftNoiseCov {ι : Type*} {m n : ℕ} (s : Finset ι) (p : ι → ℝ)
    (G : ι → Matrix (Fin m) (Fin n) ℝ) :
    Matrix.trace (rightNoiseCov s p G) = Matrix.trace (leftNoiseCov s p G) := by
  unfold rightNoiseCov leftNoiseCov; dsimp only
  rw [Matrix.trace_sum, Matrix.trace_sum]
  exact Finset.sum_congr rfl fun _ _ => by rw [Matrix.trace_smul, Matrix.trace_smul, Matrix.trace_mul_comm]

/-- **Exact Finite-Batch Stochastic-Noise `O(η²)` Noether Imbalance Law:**
For ANY finite mini-batch distribution `(s, p, G)` (`∑_{i ∈ s} p_i = 1`), step size `η`, weight
decay `lam`, and factors `(B, A)`:
`𝔼[I(B₁, A₁)] = (1 - η λ)² • I(B, A) + η² • (A (Ḡᵀ Ḡ + Cov_R) Aᵀ - Bᵀ (Ḡ Ḡᵀ + Cov_L) B)`. -/
theorem sgd_expected_gramImbalance_exact {ι : Type*} {m r n : ℕ} (s : Finset ι) (p : ι → ℝ)
    (hp : ∑ i ∈ s, p i = 1) (G : ι → Matrix (Fin m) (Fin n) ℝ) (η lam : ℝ)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    let Gbar := weightedMean s p G
    ∑ i ∈ s, p i • gramImbalance (gdWeightDecayStepB η lam (G i) B A)
        (gdWeightDecayStepA η lam (G i) B A) =
      ((1 - η * lam) ^ 2) • gramImbalance B A +
        (η ^ 2) • (A * (Gbarᵀ * Gbar + rightNoiseCov s p G) * Aᵀ -
          Bᵀ * (Gbar * Gbarᵀ + leftNoiseCov s p G) * B) := by
  intro Gbar
  have hstep : ∀ i : ι,
      p i • gramImbalance (gdWeightDecayStepB η lam (G i) B A) (gdWeightDecayStepA η lam (G i) B A) =
        p i • (((1 - η * lam) ^ 2) • gramImbalance B A) +
          (η ^ 2) • (p i • (A * ((G i)ᵀ * G i) * Aᵀ) - p i • (Bᵀ * (G i * (G i)ᵀ) * B)) := fun i => by
    rw [discrete_gd_weightDecay_noether_defect_exact η lam (G i) B A, smul_add]
    congr 1; rw [smul_comm, smul_sub]; simp only [Matrix.mul_assoc]
  rw [Finset.sum_congr rfl fun i _ => hstep i, Finset.sum_add_distrib, ← Finset.sum_smul, hp, one_smul,
    ← Finset.smul_sum, Finset.sum_sub_distrib, sum_smul_mul_right, sum_smul_mul_left,
    second_moment_right_bias_variance s p hp G, sum_smul_mul_right, sum_smul_mul_left,
    second_moment_left_bias_variance s p hp G]

/-- **Global-Minimum Pure-Noise Noether Drift (`Ḡ = 0`, Balanced Init):**
Even at an exact global minimum where the full-batch gradient vanishes (`Ḡ = 0`) and initial
factors are strictly balanced (`Bᵀ B = A Aᵀ`), finite-batch SGD noise drives an exact pure
`O(η²)` drift `η² (A Cov_R Aᵀ - Bᵀ Cov_L B)` which vanishes (for `η ≠ 0`) **if and only if**
`A Cov_R Aᵀ = Bᵀ Cov_L B`. -/
theorem sgd_global_minimum_noise_noether_drift {ι : Type*} {m r n : ℕ} (s : Finset ι) (p : ι → ℝ)
    (hp : ∑ i ∈ s, p i = 1) (G : ι → Matrix (Fin m) (Fin n) ℝ) (η lam : ℝ)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (hmean : weightedMean s p G = 0) (hbal : gramImbalance B A = 0) :
    (∑ i ∈ s, p i • gramImbalance (gdWeightDecayStepB η lam (G i) B A)
        (gdWeightDecayStepA η lam (G i) B A) =
      (η ^ 2) • (A * rightNoiseCov s p G * Aᵀ - Bᵀ * leftNoiseCov s p G * B)) ∧
    (∑ i ∈ s, p i • gramImbalance (gdWeightDecayStepB η lam (G i) B A)
        (gdWeightDecayStepA η lam (G i) B A) = 0 ↔
      η = 0 ∨ A * rightNoiseCov s p G * Aᵀ = Bᵀ * leftNoiseCov s p G * B) := by
  have hexact := sgd_expected_gramImbalance_exact s p hp G η lam B A
  dsimp only at hexact
  simp only [hmean, hbal, smul_zero, zero_add, Matrix.transpose_zero, Matrix.zero_mul] at hexact
  exact ⟨hexact, by rw [hexact, smul_eq_zero, sq_eq_zero_iff, sub_eq_zero]⟩

/-- **Equal-Isotropic Noise Self-Balancing Contraction:**
When `Ḡ = 0` and left/right noise covariances are equal isotropic (`Cov_R = σ² I_n`,
`Cov_L = σ² I_m`), SGD noise contracts Gram imbalance at exact scalar rate
`(1 - η λ)² - η² σ²`. -/
theorem sgd_isotropic_noise_self_balancing_contraction {ι : Type*} {m r n : ℕ} (s : Finset ι)
    (p : ι → ℝ) (hp : ∑ i ∈ s, p i = 1) (G : ι → Matrix (Fin m) (Fin n) ℝ) (η lam σsq : ℝ)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (hmean : weightedMean s p G = 0)
    (hCovR : rightNoiseCov s p G = σsq • (1 : Matrix (Fin n) (Fin n) ℝ))
    (hCovL : leftNoiseCov s p G = σsq • (1 : Matrix (Fin m) (Fin m) ℝ)) :
    ∑ i ∈ s, p i • gramImbalance (gdWeightDecayStepB η lam (G i) B A)
        (gdWeightDecayStepA η lam (G i) B A) =
      ((1 - η * lam) ^ 2 - η ^ 2 * σsq) • gramImbalance B A := by
  have hexact := sgd_expected_gramImbalance_exact s p hp G η lam B A
  dsimp only at hexact
  simp only [hmean, Matrix.transpose_zero, Matrix.zero_mul, zero_add, hCovR, hCovL] at hexact
  have hterm : A * (σsq • (1 : Matrix (Fin n) (Fin n) ℝ)) * Aᵀ -
      Bᵀ * (σsq • (1 : Matrix (Fin m) (Fin m) ℝ)) * B = (-σsq) • gramImbalance B A := by
    unfold gramImbalance; ext i j
    simp only [Matrix.mul_smul, Matrix.smul_mul, Matrix.mul_one, Matrix.sub_apply,
      Matrix.smul_apply, smul_eq_mul]; ring
  rw [hexact, hterm, smul_smul, ← add_smul]; congr 1; ring

/-- **Rectangular Aspect-Ratio Symmetry Breaking of Entrywise i.i.d. SGD Noise:**
For entrywise i.i.d. zero-mean gradient noise of variance `v` on an `m × n` matrix
(`Cov_R = (m v) I_n`, `Cov_L = (n v) I_m`) at a balanced global minimum (`Ḡ = 0`,
`Bᵀ B = A Aᵀ`, which attains the global Frobenius minimum over `GL(r)`):
1. `𝔼[I(B₁, A₁)] = (η² (m - n) v) • (Bᵀ B)`;
2. for ANY nonzero adapter (`Bᵀ B ≠ 0`), `η ≠ 0`, and `v ≠ 0`, expected balance survives
   **if and only if** the weight matrix is square (`m = n`). -/
theorem sgd_rectangular_aspect_ratio_breaking {ι : Type*} {m r n : ℕ} (s : Finset ι) (p : ι → ℝ)
    (hp : ∑ i ∈ s, p i = 1) (G : ι → Matrix (Fin m) (Fin n) ℝ) (η lam v : ℝ)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (hmean : weightedMean s p G = 0)
    (hbal : gramImbalance B A = 0)
    (hCovR : rightNoiseCov s p G = ((m : ℝ) * v) • (1 : Matrix (Fin n) (Fin n) ℝ))
    (hCovL : leftNoiseCov s p G = ((n : ℝ) * v) • (1 : Matrix (Fin m) (Fin m) ℝ)) :
    (∀ U : (Matrix (Fin r) (Fin r) ℝ)ˣ, loraCost B A ≤ loraCost (B * U.val) (U.inv * A)) ∧
    (∑ i ∈ s, p i • gramImbalance (gdWeightDecayStepB η lam (G i) B A)
        (gdWeightDecayStepA η lam (G i) B A) =
      (η ^ 2 * ((m : ℝ) - (n : ℝ)) * v) • (Bᵀ * B)) ∧
    (η ≠ 0 → v ≠ 0 → Bᵀ * B ≠ 0 →
      (∑ i ∈ s, p i • gramImbalance (gdWeightDecayStepB η lam (G i) B A)
          (gdWeightDecayStepA η lam (G i) B A) = 0 ↔ m = n)) := by
  have hgram_eq : Bᵀ * B = A * Aᵀ := sub_eq_zero.mp hbal
  have hdrift := (sgd_global_minimum_noise_noether_drift s p hp G η lam B A hmean hbal).1
  rw [hCovR, hCovL] at hdrift
  have hsimp : (η ^ 2) • (A * (((m : ℝ) * v) • (1 : Matrix (Fin n) (Fin n) ℝ)) * Aᵀ -
        Bᵀ * (((n : ℝ) * v) • (1 : Matrix (Fin m) (Fin m) ℝ)) * B) =
      (η ^ 2 * ((m : ℝ) - (n : ℝ)) * v) • (Bᵀ * B) := by
    simp only [Matrix.mul_smul, Matrix.smul_mul, Matrix.mul_one, ← hgram_eq, ← sub_smul, smul_smul]
    congr 1; ring
  rw [hsimp] at hdrift
  refine ⟨balanced_gram_global_min B A hgram_eq, hdrift, fun hη hv hBne => ?_⟩
  rw [hdrift, smul_eq_zero]
  refine ⟨fun h => ?_, fun hmn => Or.inl (by rw [hmn]; ring)⟩
  have hcoef : η ^ 2 * ((m : ℝ) - (n : ℝ)) * v = 0 := h.resolve_right hBne
  have h2 : (m : ℝ) - (n : ℝ) = 0 :=
    (mul_eq_zero.mp ((mul_eq_zero.mp hcoef).resolve_right hv)).resolve_left (pow_ne_zero 2 hη)
  exact Nat.cast_injective (sub_eq_zero.mp h2)

/-- **Exact Aspect-Ratio-Skewed Noise Equilibrium (`n Bᵀ B = m A Aᵀ`):**
Under entrywise i.i.d. noise (`Cov_R = (m v) I_n`, `Cov_L = (n v) I_m`) at a global minimum
(`Ḡ = 0`) with `lam = 0`, `η ≠ 0`, `v ≠ 0`, expected Gram imbalance is stationary
(`𝔼[I(B₁, A₁)] = I(B, A)`) **if and only if** `(n : ℝ) • (Bᵀ * B) = (m : ℝ) • (A * Aᵀ)`. -/
theorem sgd_rectangular_noise_equilibrium_iff {ι : Type*} {m r n : ℕ} (s : Finset ι) (p : ι → ℝ)
    (hp : ∑ i ∈ s, p i = 1) (G : ι → Matrix (Fin m) (Fin n) ℝ) {η v : ℝ}
    (hη : η ≠ 0) (hv : v ≠ 0)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (hmean : weightedMean s p G = 0)
    (hCovR : rightNoiseCov s p G = ((m : ℝ) * v) • (1 : Matrix (Fin n) (Fin n) ℝ))
    (hCovL : leftNoiseCov s p G = ((n : ℝ) * v) • (1 : Matrix (Fin m) (Fin m) ℝ)) :
    ∑ i ∈ s, p i • gramImbalance (gdWeightDecayStepB η 0 (G i) B A)
        (gdWeightDecayStepA η 0 (G i) B A) = gramImbalance B A ↔
      (n : ℝ) • (Bᵀ * B) = (m : ℝ) • (A * Aᵀ) := by
  have hexact := sgd_expected_gramImbalance_exact s p hp G η 0 B A
  dsimp only at hexact
  simp only [mul_zero, sub_zero, one_pow, one_smul, hmean, Matrix.transpose_zero, Matrix.zero_mul,
    zero_add, hCovR, hCovL] at hexact
  have hfactor : A * (((m : ℝ) * v) • (1 : Matrix (Fin n) (Fin n) ℝ)) * Aᵀ -
      Bᵀ * (((n : ℝ) * v) • (1 : Matrix (Fin m) (Fin m) ℝ)) * B =
      v • ((m : ℝ) • (A * Aᵀ) - (n : ℝ) • (Bᵀ * B)) := by
    simp only [Matrix.mul_smul, Matrix.smul_mul, Matrix.mul_one, smul_sub, smul_smul]
    congr 1 <;> congr 1 <;> ring
  rw [hexact, add_eq_left, smul_eq_zero, or_iff_right (pow_ne_zero 2 hη), hfactor, smul_eq_zero,
    or_iff_right hv, sub_eq_zero, eq_comm]

/-- **Explicit 2-Sample Zero-Mean Mini-Batch Symmetry-Breaking Witness:**
On a strictly balanced factor pair (`Bᵀ B = A Aᵀ`) at an exact global minimum (`Ḡ = 0`, uniform
2-sample mini-batch `G₀ = E₀₁`, `G₁ = -E₀₁`), SGD with ANY `η ≠ 0` drives exact nonzero expected
Gram imbalance `-η² ≠ 0`. -/
theorem sgd_noise_breaks_balanced_global_min_witness {η lam : ℝ} (hη : η ≠ 0) :
    let B : Matrix (Fin 2) (Fin 1) ℝ := Matrix.of fun i _ => if i = 0 then 1 else 0
    let A : Matrix (Fin 1) (Fin 2) ℝ := Matrix.of fun _ j => if j = 0 then 1 else 0
    let E01 : Matrix (Fin 2) (Fin 2) ℝ := Matrix.of fun i j => if i = 0 ∧ j = 1 then 1 else 0
    let G : Fin 2 → Matrix (Fin 2) (Fin 2) ℝ := fun k => if k = 0 then E01 else -E01
    let p : Fin 2 → ℝ := fun _ => (1 / 2 : ℝ)
    weightedMean Finset.univ p G = 0 ∧
    gramImbalance B A = 0 ∧
    (∑ k : Fin 2, p k • gramImbalance (gdWeightDecayStepB η lam (G k) B A)
        (gdWeightDecayStepA η lam (G k) B A)) 0 0 = -(η ^ 2) ∧
    (∑ k : Fin 2, p k • gramImbalance (gdWeightDecayStepB η lam (G k) B A)
        (gdWeightDecayStepA η lam (G k) B A)) ≠ 0 := by
  intro B A E01 G p
  have hp : ∑ k : Fin 2, p k = 1 := by simp [p]
  have hmean : weightedMean Finset.univ p G = 0 := by ext i j; simp [weightedMean, p, G, Fin.sum_univ_two]
  have hbal : gramImbalance B A = 0 := by ext i j; fin_cases i; fin_cases j; simp [gramImbalance, B, A, Matrix.mul_apply]
  have hdrift := (sgd_global_minimum_noise_noether_drift Finset.univ p hp G η lam B A hmean hbal).1
  have hval : (∑ k : Fin 2, p k • gramImbalance (gdWeightDecayStepB η lam (G k) B A)
      (gdWeightDecayStepA η lam (G k) B A)) 0 0 = -(η ^ 2) := by
    rw [hdrift]
    simp only [rightNoiseCov, leftNoiseCov, hmean, sub_zero, p, G, E01, B, A,
      Fin.sum_univ_two, Fin.isValue, ↓reduceIte, Fin.one_eq_zero_iff, OfNat.ofNat_ne_one,
      Matrix.transpose_neg, Matrix.neg_mul, Matrix.mul_neg, neg_neg, Matrix.smul_apply,
      Matrix.sub_apply, Matrix.add_apply, Matrix.mul_apply, Matrix.transpose_apply,
      Matrix.of_apply, smul_eq_mul]
    norm_num
  refine ⟨hmean, hbal, hval, fun h0 => ?_⟩
  have h00 := congrFun (congrFun h0 0) 0
  rw [hval, Matrix.zero_apply] at h00
  exact hη (sq_eq_zero_iff.mp (neg_eq_zero.mp h00))

end StochasticNoetherDrift

/-! ## Section 4: Decision-Topology Bifurcation Barriers, Mandatory `≥ log 2` Cross-Entropy Floor & Max-Margin Robustness -/

section DecisionTopologyBifurcationBarriers

section LocalNerveConstancy

/-- Strict winner cell of class `c : Fin C` for parameterized scores `f : Θ → X → Fin C → ℝ`. -/
def strictWinnerSet {Θ X : Type*} {C : ℕ} (f : Θ → X → Fin C → ℝ) (θ : Θ) (c : Fin C) : Set X :=
  {x : X | ∀ j : Fin C, j ≠ c → f θ x j < f θ x c}

/-- Uniform positive margin `η` on a domain `K ⊆ X` at parameter `θ`: every `x ∈ K` has a class
`c` beating all rivals by at least `η`. -/
def HasUniformMarginOn {Θ X : Type*} {C : ℕ} (f : Θ → X → Fin C → ℝ) (θ : Θ) (K : Set X)
    (η : ℝ) : Prop :=
  ∀ x ∈ K, ∃ c : Fin C, ∀ j : Fin C, j ≠ c → η ≤ f θ x c - f θ x j

/-- Finite simplicial Čech decision nerve on `K` for cover `U : I → Set X`: simplex `σ : Finset I`
is realized in class `c` at parameter `θ` iff `K ∩ strictWinnerSet f θ c ∩ ⋂_{i ∈ σ} U i` is
nonempty. -/
def CechDecisionSimplex {Θ X I : Type*} {C : ℕ} (f : Θ → X → Fin C → ℝ) (θ : Θ) (K : Set X)
    (U : I → Set X) (c : Fin C) (σ : Finset I) : Prop :=
  (K ∩ strictWinnerSet f θ c ∩ ⋂ i ∈ σ, U i).Nonempty

/-- Restricted boundary adjacency nerve edge on `K` between classes `c₁` and `c₂` at parameter `θ`. -/
def RestrictedBoundaryAdj {Θ X : Type*} [TopologicalSpace X] {C : ℕ}
    (f : Θ → X → Fin C → ℝ) (θ : Θ) (K : Set X) (c₁ c₂ : Fin C) : Prop :=
  (closure (K ∩ strictWinnerSet f θ c₁) ∩ closure (K ∩ strictWinnerSet f θ c₂)).Nonempty

/-- `x ∈ strictWinnerSet f θ c` is definitionally `IsStrictWinner (fun j y => f θ y j) c x`. -/
theorem mem_strictWinnerSet_iff_isStrictWinner {Θ X : Type*} {C : ℕ}
    (f : Θ → X → Fin C → ℝ) (θ : Θ) (c : Fin C) (x : X) :
    x ∈ strictWinnerSet f θ c ↔ IsStrictWinner (fun j y => f θ y j) c x :=
  Iff.rfl

/-- Strict winners are unique: a point cannot belong to two distinct strict winner cells. -/
theorem strictWinnerSet_unique {Θ X : Type*} {C : ℕ}
    {f : Θ → X → Fin C → ℝ} {θ : Θ} {c₁ c₂ : Fin C} {x : X}
    (h1 : x ∈ strictWinnerSet f θ c₁) (h2 : x ∈ strictWinnerSet f θ c₂) :
    c₁ = c₂ := by
  by_contra hne
  have hlt1 := h1 c₂ (Ne.symm hne)
  have hlt2 := h2 c₁ hne
  linarith

/-- Uniform score drift strictly below `η₀ / 2` preserves every strict winner, every restricted
strict cell, every finite Čech decision simplex, and every restricted boundary adjacency on `K`. -/
theorem nerve_constancy_of_uniform_score_drift {Θ X I : Type*} [TopologicalSpace X] {C : ℕ}
    (f : Θ → X → Fin C → ℝ) {K : Set X} {θ₀ θ : Θ} {η₀ : ℝ}
    (hη : 0 < η₀) (hm : HasUniformMarginOn f θ₀ K η₀)
    (hdrift : ∀ x ∈ K, ∀ c : Fin C, |f θ x c - f θ₀ x c| < η₀ / 2) :
    (∀ x ∈ K, ∀ c : Fin C, x ∈ strictWinnerSet f θ c ↔ x ∈ strictWinnerSet f θ₀ c) ∧
      (∀ c : Fin C, K ∩ strictWinnerSet f θ c = K ∩ strictWinnerSet f θ₀ c) ∧
      (∀ (U : I → Set X) (c : Fin C) (σ : Finset I),
        CechDecisionSimplex f θ K U c σ ↔ CechDecisionSimplex f θ₀ K U c σ) ∧
      (∀ c₁ c₂ : Fin C,
        RestrictedBoundaryAdj f θ K c₁ c₂ ↔ RestrictedBoundaryAdj f θ₀ K c₁ c₂) := by
  have hwin : ∀ x ∈ K, ∀ c : Fin C, x ∈ strictWinnerSet f θ c ↔ x ∈ strictWinnerSet f θ₀ c := by
    intro x hx c
    obtain ⟨c₀, hc₀⟩ := hm x hx
    have h0 : x ∈ strictWinnerSet f θ₀ c₀ := fun j hj => by linarith [hc₀ j hj]
    have h1 : x ∈ strictWinnerSet f θ c₀ := by
      intro j hj
      have hgap := hc₀ j hj
      have hd_c := abs_lt.mp (hdrift x hx c₀)
      have hd_j := abs_lt.mp (hdrift x hx j)
      linarith
    constructor
    · intro hc
      have heq : c = c₀ := strictWinnerSet_unique hc h1
      rwa [heq]
    · intro hc
      have heq : c = c₀ := strictWinnerSet_unique hc h0
      rwa [heq]
  have hcells : ∀ c : Fin C, K ∩ strictWinnerSet f θ c = K ∩ strictWinnerSet f θ₀ c := by
    intro c
    ext x
    simp only [Set.mem_inter_iff]
    exact and_congr_right (fun hx => hwin x hx c)
  refine ⟨hwin, hcells, ?_, ?_⟩
  · intro U c σ
    unfold CechDecisionSimplex
    rw [hcells c]
  · intro c₁ c₂
    unfold RestrictedBoundaryAdj
    rw [hcells c₁, hcells c₂]

/-- Tube-lemma uniform score continuity on a compact domain `K`: for any jointly continuous
`f : Θ → X → Fin C → ℝ`, parameter `θ₀`, and `ε > 0`, there is an open metric ball `ball θ₀ ρ`
(`ρ > 0`) on which `|f θ x c - f θ₀ x c| < ε` uniformly across all `x ∈ K` and `c : Fin C`. -/
theorem exists_ball_uniform_score_drift_on_compact {Θ X : Type*}
    [PseudoMetricSpace Θ] [TopologicalSpace X] {C : ℕ}
    (f : Θ → X → Fin C → ℝ)
    (hf : ∀ c : Fin C, Continuous (fun p : Θ × X => f p.1 p.2 c))
    {K : Set X} (hK : IsCompact K) (θ₀ : Θ) {ε : ℝ} (hε : 0 < ε) :
    ∃ ρ : ℝ, 0 < ρ ∧
      ∀ θ ∈ Metric.ball θ₀ ρ, ∀ x ∈ K, ∀ c : Fin C, |f θ x c - f θ₀ x c| < ε := by
  by_cases hC0 : C = 0
  · subst hC0
    exact ⟨1, zero_lt_one, fun _ _ _ _ c => Fin.elim0 c⟩
  have hC_pos : 0 < C := Nat.pos_of_ne_zero hC0
  have hC_ne : (Finset.univ : Finset (Fin C)).Nonempty :=
    Finset.univ_nonempty_iff.mpr (Fin.pos_iff_nonempty.mp hC_pos)
  have hpt : ∀ x : X, ∃ r : ℝ, ∃ V : Set X,
      0 < r ∧ IsOpen V ∧ x ∈ V ∧
        ∀ θ ∈ Metric.ball θ₀ r, ∀ y ∈ V, ∀ c : Fin C, |f θ y c - f θ₀ x c| < ε / 2 := by
    intro x
    have hper : ∀ c : Fin C, ∃ r : ℝ, ∃ V : Set X,
        0 < r ∧ IsOpen V ∧ x ∈ V ∧
          ∀ θ ∈ Metric.ball θ₀ r, ∀ y ∈ V, |f θ y c - f θ₀ x c| < ε / 2 := by
      intro c
      have hcont : ContinuousAt (fun p : Θ × X => f p.1 p.2 c) (θ₀, x) := (hf c).continuousAt
      have hmem : (fun p : Θ × X => f p.1 p.2 c) ⁻¹' Metric.ball (f θ₀ x c) (ε / 2) ∈
          nhds (θ₀, x) :=
        hcont.preimage_mem_nhds (Metric.ball_mem_nhds _ (half_pos hε))
      rw [nhds_prod_eq] at hmem
      have hbasis := (Metric.nhds_basis_ball (x := θ₀)).prod (nhds_basis_opens x)
      rcases hbasis.mem_iff.mp hmem with ⟨⟨r, V⟩, ⟨hr, hxV, hVopen⟩, hsub⟩
      refine ⟨r, V, hr, hVopen, hxV, fun θ hθ y hy => ?_⟩
      have hpair : (θ, y) ∈ Metric.ball θ₀ r ×ˢ V := ⟨hθ, hy⟩
      have hball := hsub hpair
      simpa [Set.mem_preimage, Metric.mem_ball, Real.dist_eq] using hball
    choose rc Vc hrc hVopen hxV hbound using hper
    let r : ℝ := Finset.univ.inf' hC_ne rc
    let V : Set X := ⋂ c : Fin C, Vc c
    have hr_pos : 0 < r := (Finset.lt_inf'_iff hC_ne).mpr (fun c _ => hrc c)
    have hV_open : IsOpen V := isOpen_iInter_of_finite hVopen
    have hx_mem : x ∈ V := Set.mem_iInter.mpr hxV
    refine ⟨r, V, hr_pos, hV_open, hx_mem, fun θ hθ y hy c => ?_⟩
    have hθc : θ ∈ Metric.ball θ₀ (rc c) :=
      Metric.ball_subset_ball (Finset.inf'_le rc (Finset.mem_univ c)) hθ
    have hyc : y ∈ Vc c := Set.mem_iInter.mp hy c
    exact hbound c θ hθc y hyc
  choose r V hr_pos hV_open hx_mem hbound using hpt
  have hcov : K ⊆ ⋃ x : X, V x := fun x _ => Set.mem_iUnion.mpr ⟨x, hx_mem x⟩
  rcases hK.elim_finite_subcover V hV_open hcov with ⟨s, hs⟩
  by_cases hs_empty : s = ∅
  · subst hs_empty
    refine ⟨1, zero_lt_one, fun _ _ y hy _ => ?_⟩
    have hmem := hs hy
    simp at hmem
  have hs_ne : s.Nonempty := Finset.nonempty_iff_ne_empty.mpr hs_empty
  let ρ : ℝ := s.inf' hs_ne r
  have hρ_pos : 0 < ρ := (Finset.lt_inf'_iff hs_ne).mpr (fun x _ => hr_pos x)
  refine ⟨ρ, hρ_pos, fun θ hθ y hy c => ?_⟩
  rcases Set.mem_iUnion₂.mp (hs hy) with ⟨x, hxs, hyV⟩
  have hρ_le : ρ ≤ r x := Finset.inf'_le r hxs
  have hθx : θ ∈ Metric.ball θ₀ (r x) := Metric.ball_subset_ball hρ_le hθ
  have hθ0x : θ₀ ∈ Metric.ball θ₀ (r x) := Metric.mem_ball_self (hr_pos x)
  have h1 := hbound x θ hθx y hyV c
  have h2 := hbound x θ₀ hθ0x y hyV c
  have htri : |f θ y c - f θ₀ y c| ≤ |f θ y c - f θ₀ x c| + |f θ₀ y c - f θ₀ x c| := by
    have heq : f θ y c - f θ₀ y c = (f θ y c - f θ₀ x c) + -(f θ₀ y c - f θ₀ x c) := by ring
    rw [heq]
    calc |(f θ y c - f θ₀ x c) + -(f θ₀ y c - f θ₀ x c)|
        ≤ |f θ y c - f θ₀ x c| + |-(f θ₀ y c - f θ₀ x c)| := abs_add_le _ _
      _ = |f θ y c - f θ₀ x c| + |f θ₀ y c - f θ₀ x c| := by rw [abs_neg]
  linarith

/-- **Local Čech-Nerve Constancy on Positive-Margin Parameter Basins:**
For jointly continuous scores `f : Θ → X → Fin C → ℝ` on compact `K`, any parameter `θ₀` with
uniform positive margin `η₀ > 0` lies inside an open metric ball `ball θ₀ ρ` (`ρ > 0`) on which
every strict decision cell on `K` and the entire finite simplicial Čech decision nerve are
identically constant. -/
theorem local_nerve_constancy_on_positive_margin_basin {Θ X I : Type*}
    [PseudoMetricSpace Θ] [TopologicalSpace X] {C : ℕ}
    (f : Θ → X → Fin C → ℝ)
    (hf : ∀ c : Fin C, Continuous (fun p : Θ × X => f p.1 p.2 c))
    {K : Set X} (hK : IsCompact K) (θ₀ : Θ) {η₀ : ℝ}
    (hη : 0 < η₀) (hm : HasUniformMarginOn f θ₀ K η₀) :
    ∃ ρ : ℝ, 0 < ρ ∧
      ∀ θ ∈ Metric.ball θ₀ ρ,
        (∀ c : Fin C, K ∩ strictWinnerSet f θ c = K ∩ strictWinnerSet f θ₀ c) ∧
        (∀ (U : I → Set X) (c : Fin C) (σ : Finset I),
          CechDecisionSimplex f θ K U c σ ↔ CechDecisionSimplex f θ₀ K U c σ) := by
  obtain ⟨ρ, hρ_pos, hdrift⟩ :=
    exists_ball_uniform_score_drift_on_compact f hf hK θ₀ (half_pos hη)
  refine ⟨ρ, hρ_pos, fun θ hθ => ?_⟩
  have hconst := nerve_constancy_of_uniform_score_drift (I := I) f hη hm (hdrift θ hθ)
  exact ⟨hconst.2.1, hconst.2.2.1⟩

/-- **Quantitative Lipschitz Parameter-Basin Nerve Constancy (`ρ = η₀ / (2 L_θ)`):**
When `f` is `L_θ`-Lipschitz in `θ` uniformly on `K` (`0 < L_θ`), every `θ` in the explicit open
ball `Metric.ball θ₀ (η₀ / (2 L_θ))` preserves all strict cells and the entire finite Čech
decision nerve identically (without requiring compactness of `K`). -/
theorem lipschitz_parameter_basin_nerve_constancy {Θ X I : Type*}
    [PseudoMetricSpace Θ] {C : ℕ}
    (f : Θ → X → Fin C → ℝ) {K : Set X} (θ₀ : Θ) {η₀ L_θ : ℝ}
    (hη : 0 < η₀) (hL : 0 < L_θ) (hm : HasUniformMarginOn f θ₀ K η₀)
    (hLip : ∀ θ : Θ, ∀ x ∈ K, ∀ c : Fin C, |f θ x c - f θ₀ x c| ≤ L_θ * dist θ θ₀) :
    ∀ θ ∈ Metric.ball θ₀ (η₀ / (2 * L_θ)),
      (∀ c : Fin C, K ∩ strictWinnerSet f θ c = K ∩ strictWinnerSet f θ₀ c) ∧
      (∀ (U : I → Set X) (c : Fin C) (σ : Finset I),
        CechDecisionSimplex f θ K U c σ ↔ CechDecisionSimplex f θ₀ K U c σ) := by
  intro θ hθ
  rw [Metric.mem_ball] at hθ
  have hdrift : ∀ x ∈ K, ∀ c : Fin C, |f θ x c - f θ₀ x c| < η₀ / 2 := by
    intro x hx c
    have h1 := hLip θ x hx c
    have h2 : L_θ * dist θ θ₀ < L_θ * (η₀ / (2 * L_θ)) := mul_lt_mul_of_pos_left hθ hL
    have h3 : L_θ * (η₀ / (2 * L_θ)) = η₀ / 2 := by
      field_simp [hL.ne']
    linarith
  letI : TopologicalSpace X := ⊥
  have hconst := nerve_constancy_of_uniform_score_drift (I := I) f hη hm hdrift
  exact ⟨hconst.2.1, hconst.2.2.1⟩

end LocalNerveConstancy

section BifurcationGrokkingBarrier

private theorem fin_univ_nonempty_of_two_le {C : ℕ} (hC : 2 ≤ C) :
    (Finset.univ : Finset (Fin C)).Nonempty :=
  Finset.univ_nonempty_iff.mpr (Fin.pos_iff_nonempty.mp (by omega))

private theorem fin_erase_nonempty_of_two_le {C : ℕ} (hC : 2 ≤ C) (c : Fin C) :
    (Finset.univ.erase c : Finset (Fin C)).Nonempty := by
  rw [← Finset.card_pos, Finset.card_erase_of_mem (Finset.mem_univ c),
    Finset.card_univ, Fintype.card_fin]
  omega

/-- Signed margin of class `c` against its strongest rival: `s c - max_{j ≠ c} s j`. -/
noncomputable def classSignedMargin {C : ℕ} (s : Fin C → ℝ) (c : Fin C) (hC : 2 ≤ C) : ℝ :=
  s c - (Finset.univ.erase c).sup' (fin_erase_nonempty_of_two_le hC c) s

/-- Exact top-1 minus top-2 score margin `max_c (s c - max_{j ≠ c} s j)`: always nonnegative,
strictly positive iff a unique strict winner exists, and `0` iff there is a top-place tie. -/
noncomputable def topTwoMargin {C : ℕ} (s : Fin C → ℝ) (hC : 2 ≤ C) : ℝ :=
  Finset.univ.sup' (fin_univ_nonempty_of_two_le hC) (fun c => classSignedMargin s c hC)

/-- Multi-class cross-entropy (log-sum-exp minus target logit) loss for score vector `s` and
target class `y`. -/
noncomputable def ceLoss {C : ℕ} (s : Fin C → ℝ) (y : Fin C) : ℝ :=
  Real.log (∑ j : Fin C, Real.exp (s j)) - s y

/-- Binary cross-entropy loss `log(1 + exp(-m))` at signed margin `m`. -/
noncomputable def bceLoss (m : ℝ) : ℝ :=
  Real.log (1 + Real.exp (-m))

theorem bceLoss_zero : bceLoss 0 = Real.log 2 := by
  unfold bceLoss
  norm_num

theorem bceLoss_ge_log_two_of_nonpos {m : ℝ} (hm : m ≤ 0) : Real.log 2 ≤ bceLoss m := by
  unfold bceLoss
  have h1 : (1 : ℝ) ≤ Real.exp (-m) := Real.one_le_exp (by linarith)
  exact Real.log_le_log (by norm_num) (by linarith)

/-- `topTwoMargin s hC` is always nonnegative. -/
theorem topTwoMargin_nonneg {C : ℕ} (hC : 2 ≤ C) (s : Fin C → ℝ) :
    0 ≤ topTwoMargin s hC := by
  obtain ⟨c_max, _, hc_max⟩ :=
    Finset.exists_max_image Finset.univ s (fin_univ_nonempty_of_two_le hC)
  have hsup_le :
      (Finset.univ.erase c_max).sup' (fin_erase_nonempty_of_two_le hC c_max) s ≤ s c_max :=
    Finset.sup'_le _ _ (fun j _ => hc_max j (Finset.mem_univ j))
  have hcm_nn : 0 ≤ classSignedMargin s c_max hC := by
    unfold classSignedMargin
    linarith
  exact le_trans hcm_nn
    (Finset.le_sup' (fun c => classSignedMargin s c hC) (Finset.mem_univ c_max))

/-- `classSignedMargin s c hC > 0` iff `c` strictly beats every rival `j ≠ c`. -/
theorem classSignedMargin_pos_iff {C : ℕ} (hC : 2 ≤ C) (s : Fin C → ℝ) (c : Fin C) :
    0 < classSignedMargin s c hC ↔ ∀ j : Fin C, j ≠ c → s j < s c := by
  unfold classSignedMargin
  rw [sub_pos, Finset.sup'_lt_iff]
  constructor
  · intro h j hj
    exact h j (Finset.mem_erase.mpr ⟨hj, Finset.mem_univ j⟩)
  · intro h j hj
    exact h j (Finset.mem_erase.mp hj).1

/-- Exact characterization of a top-place tie: `topTwoMargin s hC = 0` iff two distinct classes
both attain the global maximum score. -/
theorem topTwoMargin_eq_zero_iff_top_tie {C : ℕ} (hC : 2 ≤ C) (s : Fin C → ℝ) :
    topTwoMargin s hC = 0 ↔
      ∃ c₁ c₂ : Fin C, c₁ ≠ c₂ ∧ (∀ j : Fin C, s j ≤ s c₁) ∧ s c₁ = s c₂ := by
  constructor
  · intro hzero
    obtain ⟨c₁, _, hc₁_max⟩ :=
      Finset.exists_max_image Finset.univ s (fin_univ_nonempty_of_two_le hC)
    have hcm_le : classSignedMargin s c₁ hC ≤ 0 := by
      rw [← hzero]
      exact Finset.le_sup' (fun c => classSignedMargin s c hC) (Finset.mem_univ c₁)
    have hsup_le :
        (Finset.univ.erase c₁).sup' (fin_erase_nonempty_of_two_le hC c₁) s ≤ s c₁ :=
      Finset.sup'_le _ _ (fun j _ => hc₁_max j (Finset.mem_univ j))
    have hsup_eq :
        (Finset.univ.erase c₁).sup' (fin_erase_nonempty_of_two_le hC c₁) s = s c₁ := by
      unfold classSignedMargin at hcm_le
      linarith
    obtain ⟨c₂, hc₂_mem, hc₂_eq⟩ :=
      Finset.exists_mem_eq_sup' (fin_erase_nonempty_of_two_le hC c₁) s
    have hne : c₁ ≠ c₂ := (Finset.mem_erase.mp hc₂_mem).1.symm
    exact ⟨c₁, c₂, hne, fun j => hc₁_max j (Finset.mem_univ j), by linarith⟩
  · rintro ⟨c₁, c₂, hne, hmax, heq⟩
    apply le_antisymm _ (topTwoMargin_nonneg hC s)
    unfold topTwoMargin
    rw [Finset.sup'_le_iff]
    intro c _
    unfold classSignedMargin
    by_cases hc : c = c₁
    · subst hc
      have hge : s c₂ ≤ (Finset.univ.erase c).sup' (fin_erase_nonempty_of_two_le hC c) s :=
        Finset.le_sup' s (Finset.mem_erase.mpr ⟨hne.symm, Finset.mem_univ c₂⟩)
      linarith
    · have hge : s c₁ ≤ (Finset.univ.erase c).sup' (fin_erase_nonempty_of_two_le hC c) s :=
        Finset.le_sup' s (Finset.mem_erase.mpr ⟨Ne.symm hc, Finset.mem_univ c₁⟩)
      have hle := hmax c
      linarith

/-- If a class `c₀` satisfies `classSignedMargin s c₀ hC = 0`, then `c₀` is tied for first place
and hence `topTwoMargin s hC = 0`. -/
theorem topTwoMargin_eq_zero_of_classSignedMargin_eq_zero {C : ℕ} (hC : 2 ≤ C)
    (s : Fin C → ℝ) {c₀ : Fin C} (hzero : classSignedMargin s c₀ hC = 0) :
    topTwoMargin s hC = 0 := by
  rw [topTwoMargin_eq_zero_iff_top_tie hC s]
  have hsup_eq :
      (Finset.univ.erase c₀).sup' (fin_erase_nonempty_of_two_le hC c₀) s = s c₀ := by
    unfold classSignedMargin at hzero
    linarith
  obtain ⟨c₂, hc₂_mem, hc₂_eq⟩ :=
    Finset.exists_mem_eq_sup' (fin_erase_nonempty_of_two_le hC c₀) s
  have hne : c₀ ≠ c₂ := (Finset.mem_erase.mp hc₂_mem).1.symm
  refine ⟨c₀, c₂, hne, fun j => ?_, by linarith⟩
  by_cases hj : j = c₀
  · rw [hj]
  · have hle : s j ≤ (Finset.univ.erase c₀).sup' (fin_erase_nonempty_of_two_le hC c₀) s :=
      Finset.le_sup' s (Finset.mem_erase.mpr ⟨hj, Finset.mem_univ j⟩)
    linarith

/-- **Universal `≥ log 2` Cross-Entropy Barrier at Any Top-Place Tie:**
Whenever `topTwoMargin s hC = 0`, EVERY target label `y : Fin C` incurs at least `Real.log 2`
cross-entropy loss. -/
theorem ceLoss_ge_log_two_of_topTwoMargin_eq_zero {C : ℕ} (hC : 2 ≤ C) (s : Fin C → ℝ)
    (hzero : topTwoMargin s hC = 0) (y : Fin C) :
    Real.log 2 ≤ ceLoss s y := by
  obtain ⟨c₁, c₂, hne, hmax, heq⟩ := (topTwoMargin_eq_zero_iff_top_tie hC s).mp hzero
  have hsum_ge : 2 * Real.exp (s y) ≤ ∑ j : Fin C, Real.exp (s j) := by
    have hpair : Real.exp (s c₁) + Real.exp (s c₂) ≤ ∑ j : Fin C, Real.exp (s j) := by
      have hsub : ({c₁, c₂} : Finset (Fin C)) ⊆ Finset.univ := Finset.subset_univ _
      have hle := Finset.sum_le_sum_of_subset_of_nonneg hsub
        (fun j _ _ => (Real.exp_pos (s j)).le)
      rwa [Finset.sum_pair hne] at hle
    have hexp_ge : Real.exp (s y) ≤ Real.exp (s c₁) := Real.exp_le_exp.mpr (hmax y)
    rw [← heq] at hpair
    linarith
  have hpos_lhs : 0 < 2 * Real.exp (s y) := mul_pos two_pos (Real.exp_pos (s y))
  have hlog_le := Real.log_le_log hpos_lhs hsum_ge
  rw [Real.log_mul (by norm_num) (Real.exp_pos (s y)).ne', Real.log_exp] at hlog_le
  unfold ceLoss
  linarith

private theorem continuousOn_finset_sup' {ι : Type*} [DecidableEq ι] {s : Finset ι}
    (hs : s.Nonempty) {g : ι → ℝ → ℝ} {S : Set ℝ}
    (hg : ∀ i ∈ s, ContinuousOn (g i) S) :
    ContinuousOn (fun t => s.sup' hs (fun i => g i t)) S := by
  induction s using Finset.induction_on with
  | empty => exact (Finset.not_nonempty_empty hs).elim
  | @insert a u ha ih =>
    by_cases hu : u.Nonempty
    · have heq : (fun t => (insert a u).sup' hs (fun i => g i t)) =
          (fun t => max (g a t) (u.sup' hu (fun i => g i t))) := by
        funext t
        exact Finset.sup'_insert hu (fun i => g i t)
      rw [heq]
      exact ContinuousOn.sup (hg a (Finset.mem_insert_self a u))
        (ih hu (fun i hi => hg i (Finset.mem_insert_of_mem hi)))
    · have hu_empty : u = ∅ := Finset.not_nonempty_iff_eq_empty.mp hu
      subst hu_empty
      have heq : (fun t => (insert a (∅ : Finset ι)).sup' hs (fun i => g i t)) = g a := by
        funext t
        exact Finset.sup'_singleton (b := a) (f := fun i => g i t)
      rw [heq]
      exact hg a (Finset.mem_insert_self a ∅)

/-- **Pointwise Label-Flip Zero-Margin & `≥ log 2` Grokking Barrier:**
Along ANY continuous trajectory `γ : [0, 1] → Θ`, if `x` flips strict winner from `c₀` at `t = 0`
to `c₁ ≠ c₀` at `t = 1`, there exists an exact critical time `t* ∈ [0, 1]` where
`topTwoMargin (f (γ t*) x) = 0` AND `Real.log 2 ≤ ceLoss (f (γ t*) x) y` for every label `y`. -/
theorem continuous_path_label_flip_hits_zero_margin_and_ce_barrier {Θ X : Type*}
    {C : ℕ} (hC : 2 ≤ C) (f : Θ → X → Fin C → ℝ) (γ : ℝ → Θ) (x : X)
    (hcont : ∀ c : Fin C, ContinuousOn (fun t => f (γ t) x c) (Set.Icc 0 1))
    {c₀ c₁ : Fin C} (hne : c₀ ≠ c₁)
    (h0 : x ∈ strictWinnerSet f (γ 0) c₀) (h1 : x ∈ strictWinnerSet f (γ 1) c₁) :
    ∃ t ∈ Set.Icc (0 : ℝ) 1,
      topTwoMargin (f (γ t) x) hC = 0 ∧
      ∀ y : Fin C, Real.log 2 ≤ ceLoss (f (γ t) x) y := by
  let g : ℝ → ℝ := fun t => classSignedMargin (f (γ t) x) c₀ hC
  have hg_cont : ContinuousOn g (Set.Icc 0 1) := by
    unfold g classSignedMargin
    exact (hcont c₀).sub
      (continuousOn_finset_sup' (fin_erase_nonempty_of_two_le hC c₀) (fun j _ => hcont j))
  have hg0_pos : 0 < g 0 := (classSignedMargin_pos_iff hC (f (γ 0) x) c₀).mpr h0
  have hg1_neg : g 1 < 0 := by
    unfold g classSignedMargin
    have hlt : f (γ 1) x c₀ < f (γ 1) x c₁ := h1 c₀ hne
    have hle : f (γ 1) x c₁ ≤
        (Finset.univ.erase c₀).sup' (fin_erase_nonempty_of_two_le hC c₀) (f (γ 1) x) :=
      Finset.le_sup' (f (γ 1) x) (Finset.mem_erase.mpr ⟨hne.symm, Finset.mem_univ c₁⟩)
    linarith
  have hmem0 : (0 : ℝ) ∈ Set.Icc (g 1) (g 0) := ⟨hg1_neg.le, hg0_pos.le⟩
  obtain ⟨t, ht, hgt⟩ := intermediate_value_Icc' (by norm_num : (0 : ℝ) ≤ 1) hg_cont hmem0
  have htop0 : topTwoMargin (f (γ t) x) hC = 0 :=
    topTwoMargin_eq_zero_of_classSignedMargin_eq_zero hC (f (γ t) x) hgt
  exact ⟨t, ht, htop0, fun y => ceLoss_ge_log_two_of_topTwoMargin_eq_zero hC (f (γ t) x) htop0 y⟩

/-- **Mandatory Čech-Nerve Bifurcation Hypersurface & Grokking Barrier:**
Along ANY continuous training trajectory `γ : [0, 1] → Θ` between nondegenerate endpoints on `K`,
if ANY finite Čech decision simplex `CechDecisionSimplex f (γ t) K U c σ` changes between `t = 0`
and `t = 1`, then there exists `(t*, x*) ∈ [0, 1] × K` with exact zero margin
`topTwoMargin (f (γ t*) x*) = 0` and `Real.log 2 ≤ ceLoss (f (γ t*) x*) y` for all `y`. -/
theorem mandatory_cech_nerve_bifurcation_barrier {Θ X I : Type*}
    {C : ℕ} (hC : 2 ≤ C) (f : Θ → X → Fin C → ℝ) (γ : ℝ → Θ) (K : Set X) (U : I → Set X)
    (hcont : ∀ x ∈ K, ∀ c : Fin C, ContinuousOn (fun t => f (γ t) x c) (Set.Icc 0 1))
    (h0_all : ∀ x ∈ K, ∃ c : Fin C, x ∈ strictWinnerSet f (γ 0) c)
    (h1_all : ∀ x ∈ K, ∃ c : Fin C, x ∈ strictWinnerSet f (γ 1) c)
    (hdiff : ∃ (c : Fin C) (σ : Finset I),
      ¬ (CechDecisionSimplex f (γ 0) K U c σ ↔ CechDecisionSimplex f (γ 1) K U c σ)) :
    ∃ t ∈ Set.Icc (0 : ℝ) 1, ∃ x ∈ K,
      topTwoMargin (f (γ t) x) hC = 0 ∧
      ∀ y : Fin C, Real.log 2 ≤ ceLoss (f (γ t) x) y := by
  obtain ⟨c, σ, hnotiff⟩ := hdiff
  have hcell_ne : K ∩ strictWinnerSet f (γ 0) c ≠ K ∩ strictWinnerSet f (γ 1) c := by
    intro heq
    apply hnotiff
    unfold CechDecisionSimplex
    rw [heq]
  have hex_flip : ∃ x ∈ K, ∃ c₀ c₁ : Fin C,
      c₀ ≠ c₁ ∧ x ∈ strictWinnerSet f (γ 0) c₀ ∧ x ∈ strictWinnerSet f (γ 1) c₁ := by
    by_contra hnone
    push Not at hnone
    apply hcell_ne
    ext x
    simp only [Set.mem_inter_iff]
    refine and_congr_right (fun hx => ?_)
    obtain ⟨c₀, hc₀⟩ := h0_all x hx
    obtain ⟨c₁, hc₁⟩ := h1_all x hx
    have heq01 : c₀ = c₁ := by
      by_contra hne
      exact hnone x hx c₀ c₁ hne hc₀ hc₁
    subst heq01
    constructor
    · intro h0; rwa [strictWinnerSet_unique h0 hc₀]
    · intro h1; rwa [strictWinnerSet_unique h1 hc₁]
  obtain ⟨x, hx, c₀, c₁, hne, h0, h1⟩ := hex_flip
  obtain ⟨t, ht, htop0, hce⟩ :=
    continuous_path_label_flip_hits_zero_margin_and_ce_barrier hC f γ x (hcont x hx) hne h0 h1
  exact ⟨t, ht, x, hx, htop0, hce⟩

/-- **Mandatory Boundary-Adjacency Bifurcation Hypersurface & Grokking Barrier:**
Same exact zero-margin + `≥ log 2` cross-entropy barrier whenever ANY restricted boundary
adjacency `RestrictedBoundaryAdj f (γ t) K c₁ c₂` changes along `γ : [0, 1] → Θ`. -/
theorem mandatory_boundary_adj_bifurcation_barrier {Θ X : Type*} [TopologicalSpace X]
    {C : ℕ} (hC : 2 ≤ C) (f : Θ → X → Fin C → ℝ) (γ : ℝ → Θ) (K : Set X)
    (hcont : ∀ x ∈ K, ∀ c : Fin C, ContinuousOn (fun t => f (γ t) x c) (Set.Icc 0 1))
    (h0_all : ∀ x ∈ K, ∃ c : Fin C, x ∈ strictWinnerSet f (γ 0) c)
    (h1_all : ∀ x ∈ K, ∃ c : Fin C, x ∈ strictWinnerSet f (γ 1) c)
    (hdiff : ∃ c₁ c₂ : Fin C,
      ¬ (RestrictedBoundaryAdj f (γ 0) K c₁ c₂ ↔ RestrictedBoundaryAdj f (γ 1) K c₁ c₂)) :
    ∃ t ∈ Set.Icc (0 : ℝ) 1, ∃ x ∈ K,
      topTwoMargin (f (γ t) x) hC = 0 ∧
      ∀ y : Fin C, Real.log 2 ≤ ceLoss (f (γ t) x) y := by
  obtain ⟨c₁, c₂, hnotiff⟩ := hdiff
  have hex_cell_ne : ∃ c : Fin C, K ∩ strictWinnerSet f (γ 0) c ≠ K ∩ strictWinnerSet f (γ 1) c := by
    by_contra hall
    push Not at hall
    apply hnotiff
    unfold RestrictedBoundaryAdj
    rw [hall c₁, hall c₂]
  obtain ⟨c, hcell_ne⟩ := hex_cell_ne
  have hex_flip : ∃ x ∈ K, ∃ a b : Fin C,
      a ≠ b ∧ x ∈ strictWinnerSet f (γ 0) a ∧ x ∈ strictWinnerSet f (γ 1) b := by
    by_contra hnone
    push Not at hnone
    apply hcell_ne
    ext x
    simp only [Set.mem_inter_iff]
    refine and_congr_right (fun hx => ?_)
    obtain ⟨a, ha⟩ := h0_all x hx
    obtain ⟨b, hb⟩ := h1_all x hx
    have heq : a = b := by
      by_contra hne
      exact hnone x hx a b hne ha hb
    subst heq
    constructor
    · intro h0; rwa [strictWinnerSet_unique h0 ha]
    · intro h1; rwa [strictWinnerSet_unique h1 hb]
  obtain ⟨x, hx, a, b, hne, h0, h1⟩ := hex_flip
  obtain ⟨t, ht, htop0, hce⟩ :=
    continuous_path_label_flip_hits_zero_margin_and_ce_barrier hC f γ x (hcont x hx) hne h0 h1
  exact ⟨t, ht, x, hx, htop0, hce⟩

end BifurcationGrokkingBarrier

section ImplicitMaxMarginBridge

/-- **Certified Safety-Ball Expansion Under Normalized Max-Margin:**
For `L`-Lipschitz multi-class scores (`0 < L`) with `winnerMargin s c hy x₀ = η > 0`, the entire
open ball `Metric.ball x₀ (η / (2 L))` stays strictly inside `{x | IsStrictWinner s c x}`. -/
theorem max_margin_open_ball_strictWinner {E : Type*} [NormedAddCommGroup E]
    {C : ℕ} (s : Fin C → E → ℝ) (c : Fin C) (hy : (Finset.univ.erase c).Nonempty)
    {L : ℝ} (hL : 0 < L)
    (hLip : ∀ j : Fin C, ∀ x y : E, |s j x - s j y| ≤ L * ‖x - y‖)
    (x₀ : E) :
    Metric.ball x₀ (winnerMargin s c hy x₀ / (2 * L)) ⊆ {x : E | IsStrictWinner s c x} := by
  intro x hx
  rw [Metric.mem_ball, dist_eq_norm] at hx
  have hlip_m := multiclass_winnerMargin_lipschitz s c hy hLip
  have hdev := hlip_m x x₀
  have h2L_pos : 0 < 2 * L := mul_pos two_pos hL
  have hmul : 2 * L * ‖x - x₀‖ < winnerMargin s c hy x₀ := (lt_div_iff₀' h2L_pos).mp hx
  have hpos : 0 < winnerMargin s c hy x := by
    have hlo := (abs_le.mp hdev).1
    linarith
  exact (multiclass_winnerMargin_pos_iff s c hy x).mp hpos

/-- Monotone expansion of `coverStabilityRadius` under uniform margin gain:
adding `Δ > 0` to every ball-center margin strictly increases `coverStabilityRadius` by `Δ`. -/
theorem coverStabilityRadius_strict_mono_of_margin_gain {E Y I : Type*} [NormedAddCommGroup E]
    (M₁ M₂ : I → E → ℝ) (L : ℝ) (C : BallCover E Y I) (S : Finset I) (hS : S.Nonempty)
    {Δ : ℝ} (hΔ : 0 < Δ)
    (hgain : ∀ i ∈ S, M₁ i (C.center i) + Δ ≤ M₂ i (C.center i)) :
    coverStabilityRadius M₁ L C S hS + Δ ≤ coverStabilityRadius M₂ L C S hS ∧
      coverStabilityRadius M₁ L C S hS < coverStabilityRadius M₂ L C S hS := by
  have hle : coverStabilityRadius M₁ L C S hS + Δ ≤ coverStabilityRadius M₂ L C S hS := by
    change coverStabilityRadius M₁ L C S hS + Δ ≤ S.inf' hS (ballSlack M₂ L C)
    rw [Finset.le_inf'_iff]
    intro i hi
    have h1 : coverStabilityRadius M₁ L C S hS ≤ ballSlack M₁ L C i :=
      coverStabilityRadius_le_ballSlack M₁ L C S hS hi
    unfold ballSlack at h1 ⊢
    linarith [hgain i hi]
  exact ⟨hle, by linarith⟩

/-- **Implicit Max-Margin Bounds Worst-Case Cancellation Fragility `κ` & Expands `flipRadius`:**
On bounded weights `‖W_c‖₂ ≤ R_w` and features `‖x‖₂ ≤ R_x`, every positive contrast margin
`η ≤ fanMargin` certifies `kappa ≤ (2 * R_w * R_x) / η` and `η / (2 * R_w * R_x) ≤ flipRadius`. -/
theorem max_margin_bounds_cancellation_and_flipRadius {n C : ℕ}
    (W : Fin C → (Fin n → ℝ)) (x : Fin n → ℝ) {R_w R_x η : ℝ}
    (hRw : 0 ≤ R_w) (hRx : 0 ≤ R_x) (hη : 0 < η)
    (hW : ∀ c : Fin C, ∑ i : Fin n, (W c i) ^ 2 ≤ R_w ^ 2)
    (hx : ∑ i : Fin n, (x i) ^ 2 ≤ R_x ^ 2)
    (a b : Fin C)
    (hm : η ≤ fanMargin Finset.univ (fun i => (W a i - W b i) * x i)) :
    kappa Finset.univ (fun i => (W a i - W b i) * x i) ≤ (2 * R_w * R_x) / η ∧
      η / (2 * R_w * R_x) ≤ flipRadius Finset.univ (fun i => (W a i - W b i) * x i) := by
  have hM : 0 < fanMargin Finset.univ (fun i => (W a i - W b i) * x i) := lt_of_lt_of_le hη hm
  have hk_bd := (tied_lmhead_kappa_bound W x hRw hRx hW hx a b hM).2
  have hr_bd := tied_lmhead_flipRadius_floor W x hRw hRx hW hx a b hM
  have hnum_nn : 0 ≤ 2 * R_w * R_x := by positivity
  have hk_mono :
      (2 * R_w * R_x) / fanMargin Finset.univ (fun i => (W a i - W b i) * x i) ≤
        (2 * R_w * R_x) / η :=
    div_le_div_of_nonneg_left hnum_nn hη hm
  have hr_mono :
      η / (2 * R_w * R_x) ≤
        fanMargin Finset.univ (fun i => (W a i - W b i) * x i) / (2 * R_w * R_x) :=
    div_le_div_of_nonneg_right hm hnum_nn
  exact ⟨le_trans hk_bd hk_mono, le_trans hr_mono hr_bd⟩

/-- Unit-bounded specialization (`R_w = 1, R_x = 1`): `kappa ≤ 2 / η` and `η / 2 ≤ flipRadius`. -/
theorem unit_max_margin_bounds_cancellation {n C : ℕ}
    (W : Fin C → (Fin n → ℝ)) (x : Fin n → ℝ) {η : ℝ} (hη : 0 < η)
    (hW : ∀ c : Fin C, ∑ i : Fin n, (W c i) ^ 2 ≤ 1)
    (hx : ∑ i : Fin n, (x i) ^ 2 ≤ 1)
    (a b : Fin C)
    (hm : η ≤ fanMargin Finset.univ (fun i => (W a i - W b i) * x i)) :
    kappa Finset.univ (fun i => (W a i - W b i) * x i) ≤ 2 / η ∧
      η / 2 ≤ flipRadius Finset.univ (fun i => (W a i - W b i) * x i) := by
  have h := max_margin_bounds_cancellation_and_flipRadius W x zero_le_one zero_le_one hη
    (by simpa using hW) (by simpa using hx) a b hm
  simpa using h

/-- **Post-Bifurcation Exponential Cross-Entropy Decay With Margin:**
Whenever class `y` beats all rivals by at least `η` (`η ≤ classSignedMargin s y hC`),
`ceLoss s y ≤ log(1 + (C - 1) exp(-η))` — pairing cleanly with the `≥ log 2` barrier at `η = 0`. -/
theorem ceLoss_upper_bound_of_positive_margin {C : ℕ} (hC : 2 ≤ C) (s : Fin C → ℝ) (y : Fin C)
    {η : ℝ} (hm : η ≤ classSignedMargin s y hC) :
    ceLoss s y ≤ Real.log (1 + ((C : ℝ) - 1) * Real.exp (-η)) := by
  have hsum_le :
      ∑ j : Fin C, Real.exp (s j) ≤
        Real.exp (s y) * (1 + ((C : ℝ) - 1) * Real.exp (-η)) := by
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ y)]
    have hrest :
        ∑ j ∈ Finset.univ.erase y, Real.exp (s j) ≤
          ((C : ℝ) - 1) * (Real.exp (s y) * Real.exp (-η)) := by
      calc ∑ j ∈ Finset.univ.erase y, Real.exp (s j)
          ≤ ∑ _j ∈ Finset.univ.erase y, Real.exp (s y) * Real.exp (-η) := by
            refine Finset.sum_le_sum (fun j hj => ?_)
            have hj_le : s j ≤
                (Finset.univ.erase y).sup' (fin_erase_nonempty_of_two_le hC y) s :=
              Finset.le_sup' s hj
            have hdiff : s j ≤ s y - η := by
              unfold classSignedMargin at hm
              linarith
            calc Real.exp (s j) ≤ Real.exp (s y - η) := Real.exp_le_exp.mpr hdiff
              _ = Real.exp (s y) * Real.exp (-η) := by
                  rw [sub_eq_add_neg, Real.exp_add]
        _ = ((Finset.univ.erase y).card : ℝ) * (Real.exp (s y) * Real.exp (-η)) := by simp
        _ = ((C : ℝ) - 1) * (Real.exp (s y) * Real.exp (-η)) := by
            rw [Finset.card_erase_of_mem (Finset.mem_univ y), Finset.card_univ, Fintype.card_fin,
              Nat.cast_sub (by omega : 1 ≤ C), Nat.cast_one]
    linarith
  have hsum_pos : 0 < ∑ j : Fin C, Real.exp (s j) :=
    Finset.sum_pos (fun j _ => Real.exp_pos (s j)) (fin_univ_nonempty_of_two_le hC)
  have hfac_pos : 0 < 1 + ((C : ℝ) - 1) * Real.exp (-η) := by
    have hC1 : (0 : ℝ) ≤ (C : ℝ) - 1 := by
      have : (2 : ℝ) ≤ (C : ℝ) := by exact_mod_cast hC
      linarith
    have hexp_pos : 0 < Real.exp (-η) := Real.exp_pos (-η)
    nlinarith
  have hlog := Real.log_le_log hsum_pos hsum_le
  rw [Real.log_mul (Real.exp_pos (s y)).ne' hfac_pos.ne', Real.log_exp] at hlog
  unfold ceLoss
  linarith

end ImplicitMaxMarginBridge

end DecisionTopologyBifurcationBarriers

end StandaloneProofs.OptimizationAndLearningTheory.ChinchillaScalingEdgeOfStabilityAndBifurcationBarriers
