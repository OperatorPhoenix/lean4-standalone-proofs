import Mathlib

/-!
# Pre-Norm GLU Even-Bilinear Parity Collapse, Balanced-Gauge Optimality, `(k+, k-)` Signature & LayerNorm-vs-RMSNorm Quotient Split

A self-contained Lean 4 formalization of the exact parity algebra, balanced-gauge geometry,
spectral signature, normalized Top-`k` router convexity dichotomy, and LayerNorm-vs-RMSNorm
dynamical quotient and invertibility splits for bias-free Pre-Norm Gated Linear Unit (`SwiGLU`,
`GeGLU`, `ReGLU`) residual blocks.

## Contents

1. **Section 1 — Unit-Sum Gate Family (`SwiGLU`, `GeGLU`, `ReGLU`):**
   - `UnitSumGate ψ := ∀ z, ψ z + ψ (-z) = 1`, `unitSumGate_iff_odd_centered`,
     `unitSumGate_sigmoid` (`oddGateFactor_sigmoid_eq_tanh`), `unitSumGate_symIntegralCDF`,
     `unitSumGate_gaussianCDF` (`gelu`), and `unitSumGate_symStep` (`max z 0`).
2. **Section 2 — Even-Bilinear Parity Collapse, Polarization & Matrix Forms:**
   - `glu_even_eq_bilinear`, `glu_odd_eq`, `glu_even_odd_decomposition`,
     `swiglu_even_eq_bilinear`, `swiglu_odd_eq_tanh`, `geglu_even_eq_bilinear`,
     `reglu_even_eq_bilinear`, `reglu_odd_eq_abs`, `symBilinearTensor_antipodal_polarization`,
     `antipodal_twin_eq_bilinear`, `gluMatrix_even_eq_bilinear`, `swigluMatrix_even_eq_bilinear`.
3. **Section 3 — Per-Neuron Gauge Invariance, AM–GM Optimality & Non-Bilinearity Obstruction:**
   - `gluMLP_gauge_invariant`, `bilinearMLP_gauge_invariant`, `symBilinearTensor_gauge_invariant`,
     `gluMatrix_gauge_invariant`, `bilinearMatrix_gauge_invariant`.
   - `gaugeEditCost_eq_two_mul_add_sq`, `balanced_gauge_edit_cost_min`, `isLeast_gaugeEditCost`,
     `balanced_min_cost_gauge_invariant`, `mlp_balanced_gauge_edit_cost_min`.
   - `gluWrite_odd_eq_zero_iff`, `gluWrite_eq_half_bilinear_iff`,
     `gluMLP_odd_eq_zero_iff_of_linearIndependent`, `swigluWrite_not_pure_bilinear`,
     `regluWrite_not_pure_bilinear`, `gegluWrite_not_pure_bilinear`.
4. **Section 4 — Bias-Free Pre-Norm Residual Antipodal Collapse & Shift-Bias Obstruction:**
   - `prenorm_glu_residual_antipodal_collapse`: simultaneous cancellation of the skip connection
     `x`, the gate nonlinearity `ψ`, and the normalization square root `√(ε + ‖C x‖² / D)`.
   - `preRMSNorm_swiglu_residual_antipodal_collapse`, `preLayerNorm_swiglu_residual_antipodal_collapse`,
     `preLayerNorm_euclidean_swiglu_collapse`, `preRMSNorm_geglu_residual_antipodal_collapse`,
     `preRMSNorm_reglu_residual_antipodal_collapse`, `prenorm_antipodal_bilinear_clear`,
     `prenorm_antipodal_tensor_recovery`, `prenorm_orthogonal_four_point_bilinear`,
     `prenormGLUResidual_antipodal_ray`, `prenormGLUResidual_antipodal_ray_tendsto`.
   - Shift-bias obstruction (`β ≠ 0`): `shiftedPrenormVec_odd_iff`,
     `shifted_prenorm_antipodal_zero_eval`, `shifted_prenorm_unit_antipodal_odd_residual`,
     `shifted_prenorm_swiglu_odd_residual_ne_zero`, plus matrix forms
     `preRMSNorm_swigluMatrix_collapse` and `preLayerNorm_swigluMatrix_collapse`.
5. **Section 5 — Normalized Top-`k` MoE Router Convexity-vs-Bias Dichotomy:**
   - `normRouterScore_antipodal_sum`, `normTopKRegion_eq_topKCone_of_uniform_bias`,
     `normTopKRegion_convex_of_nonpos_bias_gap`, `normTopKRegion_eq_univ_of_large_bias`,
     `normRouter_pair_convex_iff`, `normRouter_pair_midpoint_shatters`,
     `normTop1_two_experts_convex_iff`, `normTopKRegion_not_convex_of_isolated_wall`.
6. **Section 6 — Single-Neuron `(1+, 1-)` & Orthogonal `k`-Neuron `(k+, k-)` Signatures + Mandatory `3I₂ ≻ 0` Counterexample:**
   - `bilinearOp`, `bilinearOp_isSymmetric`, `single_neuron_balanced_signature`,
     `orthogonal_k_neuron_balanced_signature`.
   - **Mandatory Counterexample (`two_noncollinear_neurons_posDef_three_id_counterexample`):**
     two non-collinear `(1+, 1-)` neurons in `ℝ²` (`(2,1)/(2,-1)` and `(1,2)/(-1,2)`) with
     unit readout sum to `H_v = 3 I₂ ≻ 0`, strictly positive definite with empty nonzero null cone.
7. **Section 7 — LayerNorm vs. RMSNorm Dynamical Quotient Split & Residual Invertibility Dichotomy:**
   - `centerProj`, `CenteredSubspace`, `layerNorm_shift_futureEquivalent`,
     `layerNorm_not_futureSeparated`, `layerNorm_active_futureEquivalent_iff`,
     `layerNorm_active_quotient_equiv_orth`, `layerNorm_vs_rmsNorm_shift_split`,
     `layerNorm_vs_rmsNorm_futureSeparated_dichotomy`, `euclidean_layerNorm_vs_rmsNorm_dimension_split`.
   - 5-zone geometry-vs-dynamics phase diagram: `zone1_saturated_low`,
     `zone2_convex_yet_full_space_rigid`, `zone3_unbiased_convex_and_1D`,
     `zone4_nonconvex_and_full_space_rigid`, `zone5_saturated_high`,
     `geometry_vs_dynamics_nonsaturated_trichotomy`, `layerNorm_strict_region_convex_iff`,
     `layerNorm_convex_yet_codim1_rigid`.
   - Triangular invertibility equivalences: `preLayerNormResBlock_injective_iff`,
     `preLayerNormResBlock_surjective_iff`, `preLayerNormResBlock_bijective_iff`,
     `preLayerNormResBlock_global_bijective_of_perp_ball_lip`,
     `preLayerNormResBlock_meanChannel_bijective` vs. `prenormResBlock_meanChannel_not_injective`,
     `preLayerNorm_exterior_shell_not_injective` vs. `preLayerNormResBlock_centered_cylinder_injective`.

## Prior Art & Attribution

- **Provenance Badge:** `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Noam Shazeer**, "GLU Variants Improve Transformer," arXiv:2002.05202, 2020 (SwiGLU,
    GeGLU, ReGLU gated MLP architectures).
  - **Michael T. Pearce, Thomas Dooms, Alice Rigg, Jose M. Oramas & Lee Sharkey**, "Bilinear
    MLPs enable weight-based mechanistic interpretability," *ICLR 2025* (weight-based spectral
    analysis of bilinear MLPs via symmetric interaction matrices `H_v`).
  - **James Joseph Sylvester**, "A demonstration of the theorem that every homogeneous
    quadratic polynomial is reducible by real orthogonal substitutions to the form of a sum of
    positive and negative squares," *Philosophical Magazine* 4(23):138–142, 1852 (Law of Inertia).
  - **Jimmy Lei Ba, Jamie Ryan Kiros & Geoffrey E. Hinton**, "Layer Normalization,"
    arXiv:1607.06450, 2016; **Biao Zhang & Rico Sennrich**, "Root Mean Square Layer
    Normalization," *NeurIPS 2019*; **Ruibin Xiong et al.**, "On Layer Normalization in the
    Transformer Architecture," *ICML 2020*; **Hyunjik Kim, George Papamakarios & Andriy Mnih**,
    "The Lipschitz Constant of Self-Attention," *ICML 2021*.
  - **Jens Behrmann, Will Grathwohl, Ricky T. Q. Chen, David Duvenaud & Jörn-Henrik Jacobsen**,
    "Invertible Residual Networks," *ICML 2019* (Banach contraction invertibility of residual blocks).

## Scope & Non-Claims

- **Zero additive bias required for exact antipodal collapse:** Exact cancellation of the skip
  connection, gate nonlinearity, and normalization square root requires zero additive bias in
  both the normalization layer and the MLP linear projections (`shiftedPrenormVec_odd_iff` and
  `shifted_prenorm_swiglu_odd_residual_ne_zero` formally prove `β ≠ 0` leaves a non-canceling
  odd-gate residual).
- **Unit-sum gate family:** Antipodal parity collapse applies to gates satisfying
  `ψ(z) + ψ(-z) = 1` (`SwiGLU`, `GeGLU`, `ReGLU`); non-unit-sum un-gated MLPs (e.g., standard
  ReLU MLPs) do not satisfy this identity.
- **Mandatory Counterexample 1 — Multi-neuron SwiGLU layers are *not* deterministically
  indefinite (`3 I₂ ≻ 0`):** Each single non-collinear SwiGLU neuron has exact `(1+, 1-)`
  hyperbolic signature (`single_neuron_balanced_signature`), and `k` neurons spanning
  pairwise-orthogonal 2-planes (`horth`) yield `(k+, k-)`
  (`orthogonal_k_neuron_balanced_signature`). Dropping `horth` breaks indefiniteness: in `ℝ²`,
  two non-collinear `(1+, 1-)` neurons `(w₁, u₁) = ((2, 1), (2, -1))` and
  `(w₂, u₂) = ((1, 2), (-1, 2))` with `⟨v, d_j⟩ = 1` sum to
  `H_v = diag(4, -1) + diag(-1, 4) = 3 I₂ ≻ 0`, which is strictly positive definite with an
  empty nonzero null cone (`two_noncollinear_neurons_posDef_three_id_counterexample`).
- **Dimension requirements for convexity shattering:** `normRouter_pair_convex_iff` and
  `geometry_vs_dynamics_nonsaturated_trichotomy` require an orthogonal unit direction `u ⊥ e`
  (`dim E ≥ 2`); `layerNorm_strict_region_convex_iff` requires an orthonormal triple `h, e, u`
  (`dim E ≥ 3`).
- **Exact algebraic and deterministic Lipschitz scope:** Global bijectivity theorems
  (`preLayerNormResBlock_global_bijective_of_perp_ball_lip`) require `CompleteSpace E` and an
  explicit caller-supplied Lipschitz constant `M_perp < √ε` on the centered image ball.
-/

set_option autoImplicit false

namespace StandaloneProofs.MechanisticInterpretability.PreNormGLUBilinearParityAndBalancedSignature

open scoped BigOperators
open Finset Matrix

noncomputable section

/-! ## Section 1: Unit-Sum Gate Family (`SwiGLU`, `GeGLU`, `ReGLU`) -/

section UnitSumGates

/-- A gate function `ψ : ℝ → ℝ` satisfies the unit-sum parity law `ψ z + ψ (-z) = 1`. -/
def UnitSumGate (ψ : ℝ → ℝ) : Prop :=
  ∀ z : ℝ, ψ z + ψ (-z) = 1

/-- The gated activation `z ↦ z * ψ z` induced by a gate `ψ : ℝ → ℝ`. -/
def gatedAct (ψ : ℝ → ℝ) (z : ℝ) : ℝ :=
  z * ψ z

/-- The odd-part gate factor `2 ψ z - 1`. -/
def oddGateFactor (ψ : ℝ → ℝ) (z : ℝ) : ℝ :=
  2 * ψ z - 1

/-- The SiLU activation `t ↦ t / (1 + exp (-t))`. -/
def silu (t : ℝ) : ℝ := t / (1 + Real.exp (-t))

theorem unitSumGate_zero {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) : ψ 0 = 1 / 2 := by
  have h := hψ 0
  rw [neg_zero] at h
  linarith

theorem unitSumGate_neg {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (z : ℝ) : ψ (-z) = 1 - ψ z := by
  have h := hψ z
  linarith

theorem unitSumGate_sub_neg {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (z : ℝ) :
    ψ z - ψ (-z) = oddGateFactor ψ z := by
  unfold oddGateFactor
  rw [unitSumGate_neg hψ z]
  ring

/-- A gate satisfies `ψ z + ψ (-z) = 1` iff its centered shift `z ↦ ψ z - 1 / 2` is odd. -/
theorem unitSumGate_iff_odd_centered (ψ : ℝ → ℝ) :
    UnitSumGate ψ ↔ Function.Odd (fun z => ψ z - 1 / 2) := by
  constructor
  · intro hψ z
    have h := hψ z
    linarith
  · intro hodd z
    have h := hodd z
    dsimp only at h
    linarith

theorem oddGateFactor_odd {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) : Function.Odd (oddGateFactor ψ) := by
  intro z
  unfold oddGateFactor
  rw [unitSumGate_neg hψ z]
  ring

theorem oddGateFactor_zero {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) : oddGateFactor ψ 0 = 0 := by
  unfold oddGateFactor
  rw [unitSumGate_zero hψ]
  ring

/-- The logistic sigmoid gate `σ(z) = (1 + exp (-z))⁻¹`. -/
def sigmoid (z : ℝ) : ℝ :=
  (1 + Real.exp (-z))⁻¹

theorem unitSumGate_sigmoid : UnitSumGate sigmoid := by
  intro z
  unfold sigmoid
  rw [neg_neg, Real.exp_neg]
  have he : Real.exp z ≠ 0 := Real.exp_ne_zero z
  have h1 : 1 + Real.exp z ≠ 0 := by positivity
  have h2 : 1 + (Real.exp z)⁻¹ ≠ 0 := by positivity
  field_simp
  ring

theorem gatedAct_sigmoid_eq_silu : gatedAct sigmoid = silu := by
  funext z
  simp [gatedAct, sigmoid, silu, div_eq_mul_inv]

/-- Exact SwiGLU odd-part gate identity: `2 σ(z) - 1 = tanh (z / 2)`. -/
theorem oddGateFactor_sigmoid_eq_tanh (z : ℝ) : oddGateFactor sigmoid z = Real.tanh (z / 2) := by
  unfold oddGateFactor sigmoid
  rw [Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq]
  have hden1 : 1 + Real.exp (-z) ≠ 0 := by positivity
  have hden2 : Real.exp (z / 2) + Real.exp (-(z / 2)) ≠ 0 := by positivity
  have hmul : Real.exp (-z) * Real.exp (z / 2) = Real.exp (-(z / 2)) := by
    rw [← Real.exp_add]
    congr 1
    ring
  field_simp
  linear_combination -2 * hmul

/-- Any odd-centered gate `z ↦ 1/2 + η z`. -/
def oddHalfGate (η : ℝ → ℝ) (z : ℝ) : ℝ :=
  1 / 2 + η z

theorem unitSumGate_oddHalfGate {η : ℝ → ℝ} (hodd : Function.Odd η) :
    UnitSumGate (oddHalfGate η) := by
  intro z
  unfold oddHalfGate
  rw [hodd z]
  ring

theorem oddGateFactor_oddHalfGate (η : ℝ → ℝ) (z : ℝ) :
    oddGateFactor (oddHalfGate η) z = 2 * η z := by
  unfold oddGateFactor oddHalfGate
  ring

/-- Cumulative integral `1/2 + ∫_0^z ρ(t) dt` of any density `ρ : ℝ → ℝ`. -/
def symIntegralCDF (ρ : ℝ → ℝ) (z : ℝ) : ℝ :=
  1 / 2 + ∫ t in (0 : ℝ)..z, ρ t

/-- Every even density `ρ` induces a unit-sum cumulative gate `symIntegralCDF ρ`. -/
theorem unitSumGate_symIntegralCDF {ρ : ℝ → ℝ} (heven : Function.Even ρ) :
    UnitSumGate (symIntegralCDF ρ) := by
  intro z
  unfold symIntegralCDF
  have hint : ∫ t in (0 : ℝ)..(-z), ρ t = -(∫ t in (0 : ℝ)..z, ρ t) := by
    have hcomp : ∫ t in (0 : ℝ)..z, ρ (-t) = ∫ t in (-z)..(-(0 : ℝ)), ρ t :=
      intervalIntegral.integral_comp_neg (a := (0 : ℝ)) (b := z) ρ
    have hev : (fun t => ρ (-t)) = ρ := funext fun t => heven t
    rw [hev, neg_zero, intervalIntegral.integral_symm (0 : ℝ) (-z)] at hcomp
    linarith
  rw [hint]
  ring

/-- The standard normal density `φ(t) = (√(2π))⁻¹ exp(-t² / 2)`. -/
def gaussianDensity (t : ℝ) : ℝ :=
  (Real.sqrt (2 * Real.pi))⁻¹ * Real.exp (-(t ^ 2) / 2)

theorem gaussianDensity_even : Function.Even gaussianDensity := by
  intro t
  unfold gaussianDensity
  simp only [neg_sq]

/-- The standard normal cumulative distribution function `Φ(z) = 1/2 + ∫_0^z φ(t) dt`. -/
def gaussianCDF (z : ℝ) : ℝ :=
  symIntegralCDF gaussianDensity z

theorem unitSumGate_gaussianCDF : UnitSumGate gaussianCDF :=
  unitSumGate_symIntegralCDF gaussianDensity_even

/-- The exact GELU activation `z ↦ z * Φ(z)`. -/
def gelu (z : ℝ) : ℝ :=
  gatedAct gaussianCDF z

/-- Symmetric Heaviside step gate taking `1/2` at `0`, `1` on `(0, ∞)`, and `0` on `(-∞, 0)`. -/
def symStep (z : ℝ) : ℝ :=
  if 0 < z then 1 else if z < 0 then 0 else 1 / 2

theorem unitSumGate_symStep : UnitSumGate symStep := by
  intro z
  unfold symStep
  rcases lt_trichotomy z 0 with hlt | rfl | hgt
  · have h1 : ¬ (0 < z) := not_lt.mpr (le_of_lt hlt)
    have h2 : 0 < -z := neg_pos.mpr hlt
    simp [h1, hlt, h2]
  · simp
    norm_num
  · have h1 : ¬ (0 < -z) := not_lt.mpr (le_of_lt (neg_neg_of_pos hgt))
    have h2 : -z < 0 := neg_neg_of_pos hgt
    simp [hgt, h1, h2]

theorem gatedAct_symStep_eq_relu (z : ℝ) : gatedAct symStep z = max z 0 := by
  unfold gatedAct symStep
  rcases lt_trichotomy z 0 with hlt | rfl | hgt
  · have h1 : ¬ (0 < z) := not_lt.mpr (le_of_lt hlt)
    simp [h1, hlt, max_eq_right (le_of_lt hlt)]
  · simp
  · simp [hgt, max_eq_left (le_of_lt hgt)]

theorem mul_oddGateFactor_symStep_eq_abs (z : ℝ) : z * oddGateFactor symStep z = |z| := by
  unfold oddGateFactor symStep
  rcases lt_trichotomy z 0 with hlt | rfl | hgt
  · have h1 : ¬ (0 < z) := not_lt.mpr (le_of_lt hlt)
    simp [h1, hlt, abs_of_neg hlt]
  · simp
  · simp [hgt, abs_of_pos hgt]
    ring

end UnitSumGates

/-! ## Section 2: Even-Bilinear Parity Collapse, Polarization & Matrix Forms -/

section ParityCollapse

variable {J U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
  [NormedAddCommGroup D] [NormedSpace ℝ D]

/-- A single bias-free gated unit write `x ↦ (act ⟨w, x⟩ * ⟨u, x⟩) • d`. -/
def gluWrite (act : ℝ → ℝ) (w u : U) (d : D) (x : U) : D :=
  (act (inner ℝ w x) * inner ℝ u x) • d

/-- A single bias-free SwiGLU unit write. -/
def swigluWrite (w u : U) (d : D) (x : U) : D :=
  gluWrite silu w u d x

/-- A single pure bilinear neuron `x ↦ (⟨w, x⟩ * ⟨u, x⟩) • d`. -/
def bilinearUnit (w u : U) (d : D) (x : U) : D :=
  (inner ℝ w x * inner ℝ u x) • d

theorem bilinearUnit_eq_gluWrite_id (w u : U) (d : D) (x : U) :
    bilinearUnit w u d x = gluWrite id w u d x := rfl

/-- Multi-neuron gated linear unit MLP over a finite index set `s`. -/
def gluMLP (s : Finset J) (act : ℝ → ℝ) (w u : J → U) (d : J → D) (x : U) : D :=
  ∑ j ∈ s, gluWrite act (w j) (u j) (d j) x

/-- Multi-neuron pure bilinear MLP over a finite index set `s`. -/
def bilinearMLP (s : Finset J) (w u : J → U) (d : J → D) (x : U) : D :=
  ∑ j ∈ s, bilinearUnit (w j) (u j) (d j) x

/-- Exact odd-part write of a single unit-sum GLU neuron. -/
def gluOddWrite (ψ : ℝ → ℝ) (w u : U) (d : D) (x : U) : D :=
  ((inner ℝ w x * inner ℝ u x) * oddGateFactor ψ (inner ℝ w x)) • d

/-- Exact odd-part write of a multi-neuron unit-sum GLU MLP. -/
def gluOddMLP (s : Finset J) (ψ : ℝ → ℝ) (w u : J → U) (d : J → D) (x : U) : D :=
  ∑ j ∈ s, gluOddWrite ψ (w j) (u j) (d j) x

/-- The symmetric bilinear tensor `(x, y) ↦ ∑_j ((⟨w_j, x⟩⟨u_j, y⟩ + ⟨w_j, y⟩⟨u_j, x⟩) / 2) • d_j`. -/
def symBilinearTensor (s : Finset J) (w u : J → U) (d : J → D) (x y : U) : D :=
  ∑ j ∈ s, (((inner ℝ (w j) x * inner ℝ (u j) y) +
    (inner ℝ (w j) y * inner ℝ (u j) x)) / 2) • d j

/-- **Single-unit even-bilinear parity collapse:** `gluWrite(x) + gluWrite(-x) = bilinearUnit(x)`. -/
theorem gluWrite_even_eq_bilinear {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (w u : U) (d : D) (x : U) :
    gluWrite (gatedAct ψ) w u d x + gluWrite (gatedAct ψ) w u d (-x) =
      bilinearUnit w u d x := by
  unfold gluWrite gatedAct bilinearUnit
  rw [inner_neg_right, inner_neg_right, ← add_smul]
  congr 1
  linear_combination (inner ℝ w x * inner ℝ u x) * hψ (inner ℝ w x)

/-- **Even-bilinear parity collapse (`glu_even_eq_bilinear`):** for any unit-sum gate `ψ`,
`GLU(x) + GLU(-x) = bilinearMLP s w u d x`. -/
theorem glu_even_eq_bilinear (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u : J → U) (d : J → D) (x : U) :
    gluMLP s (gatedAct ψ) w u d x + gluMLP s (gatedAct ψ) w u d (-x) =
      bilinearMLP s w u d x := by
  unfold gluMLP bilinearMLP
  rw [← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun j _ => gluWrite_even_eq_bilinear hψ (w j) (u j) (d j) x

/-- **Single-unit odd-part identity.** -/
theorem gluWrite_odd_eq {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (w u : U) (d : D) (x : U) :
    gluWrite (gatedAct ψ) w u d x - gluWrite (gatedAct ψ) w u d (-x) =
      gluOddWrite ψ w u d x := by
  unfold gluWrite gatedAct gluOddWrite
  rw [inner_neg_right, inner_neg_right, ← sub_smul]
  congr 1
  linear_combination (inner ℝ w x * inner ℝ u x) * unitSumGate_sub_neg hψ (inner ℝ w x)

/-- **Multi-neuron odd-part identity.** -/
theorem glu_odd_eq (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u : J → U) (d : J → D) (x : U) :
    gluMLP s (gatedAct ψ) w u d x - gluMLP s (gatedAct ψ) w u d (-x) =
      gluOddMLP s ψ w u d x := by
  unfold gluMLP gluOddMLP
  rw [← Finset.sum_sub_distrib]
  exact Finset.sum_congr rfl fun j _ => gluWrite_odd_eq hψ (w j) (u j) (d j) x

/-- **Exact even-odd decomposition of every unit-sum GLU block.** -/
theorem glu_even_odd_decomposition (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u : J → U) (d : J → D) (x : U) :
    gluMLP s (gatedAct ψ) w u d x =
      (1 / 2 : ℝ) • bilinearMLP s w u d x + (1 / 2 : ℝ) • gluOddMLP s ψ w u d x := by
  rw [← glu_even_eq_bilinear s hψ w u d x, ← glu_odd_eq s hψ w u d x, ← smul_add]
  have hsum :
      (gluMLP s (gatedAct ψ) w u d x + gluMLP s (gatedAct ψ) w u d (-x)) +
        (gluMLP s (gatedAct ψ) w u d x - gluMLP s (gatedAct ψ) w u d (-x)) =
      (2 : ℝ) • gluMLP s (gatedAct ψ) w u d x := by
    rw [two_smul]
    abel
  rw [hsum, smul_smul]
  norm_num

/-- **SwiGLU Even-Bilinear Collapse:** `SwiGLU(x) + SwiGLU(-x) = bilinearMLP(x)`. -/
theorem swiglu_even_eq_bilinear (s : Finset J) (w u : J → U) (d : J → D) (x : U) :
    (∑ j ∈ s, swigluWrite (w j) (u j) (d j) x) +
      (∑ j ∈ s, swigluWrite (w j) (u j) (d j) (-x)) =
      bilinearMLP s w u d x := by
  have h := glu_even_eq_bilinear s unitSumGate_sigmoid w u d x
  simpa only [gluMLP, gatedAct_sigmoid_eq_silu, swigluWrite] using h

/-- **SwiGLU Odd-Part `tanh(z / 2)` Identity.** -/
theorem swiglu_odd_eq_tanh (s : Finset J) (w u : J → U) (d : J → D) (x : U) :
    (∑ j ∈ s, swigluWrite (w j) (u j) (d j) x) -
      (∑ j ∈ s, swigluWrite (w j) (u j) (d j) (-x)) =
      ∑ j ∈ s, ((inner ℝ (w j) x * inner ℝ (u j) x) * Real.tanh (inner ℝ (w j) x / 2)) • d j := by
  have h := glu_odd_eq s unitSumGate_sigmoid w u d x
  simp only [gluMLP, gluOddMLP, gluOddWrite, gatedAct_sigmoid_eq_silu,
    oddGateFactor_sigmoid_eq_tanh] at h
  exact h

/-- **GeGLU Even-Bilinear Collapse (Exact Gaussian CDF).** -/
theorem geglu_even_eq_bilinear (s : Finset J) (w u : J → U) (d : J → D) (x : U) :
    gluMLP s gelu w u d x + gluMLP s gelu w u d (-x) = bilinearMLP s w u d x :=
  glu_even_eq_bilinear s unitSumGate_gaussianCDF w u d x

/-- **Odd-Centered Gate Even-Bilinear Collapse.** -/
theorem oddHalfGate_even_eq_bilinear (s : Finset J) {η : ℝ → ℝ} (hodd : Function.Odd η)
    (w u : J → U) (d : J → D) (x : U) :
    gluMLP s (gatedAct (oddHalfGate η)) w u d x +
      gluMLP s (gatedAct (oddHalfGate η)) w u d (-x) =
      bilinearMLP s w u d x :=
  glu_even_eq_bilinear s (unitSumGate_oddHalfGate hodd) w u d x

/-- **ReGLU Even-Bilinear Collapse.** -/
theorem reglu_even_eq_bilinear (s : Finset J) (w u : J → U) (d : J → D) (x : U) :
    gluMLP s (fun z => max z 0) w u d x + gluMLP s (fun z => max z 0) w u d (-x) =
      bilinearMLP s w u d x := by
  have hact : gatedAct symStep = fun z => max z 0 := funext gatedAct_symStep_eq_relu
  simpa only [hact] using glu_even_eq_bilinear s unitSumGate_symStep w u d x

/-- **ReGLU Odd-Part Identity.** -/
theorem reglu_odd_eq_abs (s : Finset J) (w u : J → U) (d : J → D) (x : U) :
    gluMLP s (fun z => max z 0) w u d x - gluMLP s (fun z => max z 0) w u d (-x) =
      ∑ j ∈ s, (|inner ℝ (w j) x| * inner ℝ (u j) x) • d j := by
  have hact : gatedAct symStep = fun z => max z 0 := funext gatedAct_symStep_eq_relu
  have h := glu_odd_eq s unitSumGate_symStep w u d x
  rw [hact] at h
  rw [h]
  unfold gluOddMLP gluOddWrite
  refine Finset.sum_congr rfl fun j _ => ?_
  congr 1
  have habs := mul_oddGateFactor_symStep_eq_abs (inner ℝ (w j) x)
  calc
    inner ℝ (w j) x * inner ℝ (u j) x * oddGateFactor symStep (inner ℝ (w j) x)
      = (inner ℝ (w j) x * oddGateFactor symStep (inner ℝ (w j) x)) * inner ℝ (u j) x := by ring
    _ = |inner ℝ (w j) x| * inner ℝ (u j) x := by rw [habs]

theorem bilinearMLP_zero (s : Finset J) (w u : J → U) (d : J → D) :
    bilinearMLP s w u d 0 = 0 := by
  simp [bilinearMLP, bilinearUnit]

/-- `bilinearMLP` is strictly homogeneous of degree 2. -/
theorem bilinearMLP_smul (s : Finset J) (w u : J → U) (d : J → D) (t : ℝ) (x : U) :
    bilinearMLP s w u d (t • x) = (t ^ 2) • bilinearMLP s w u d x := by
  unfold bilinearMLP bilinearUnit
  rw [Finset.smul_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_right, real_inner_smul_right, smul_smul]
  congr 1
  ring

theorem bilinearMLP_even (s : Finset J) (w u : J → U) (d : J → D) (x : U) :
    bilinearMLP s w u d (-x) = bilinearMLP s w u d x := by
  have h := bilinearMLP_smul s w u d (-1) x
  simpa using h

theorem gluOddMLP_odd (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u : J → U) (d : J → D) (x : U) :
    gluOddMLP s ψ w u d (-x) = -gluOddMLP s ψ w u d x := by
  unfold gluOddMLP gluOddWrite
  rw [← Finset.sum_neg_distrib]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [inner_neg_right, inner_neg_right, oddGateFactor_odd hψ, ← neg_smul]
  congr 1
  ring

theorem symBilinearTensor_symm (s : Finset J) (w u : J → U) (d : J → D) (x y : U) :
    symBilinearTensor s w u d x y = symBilinearTensor s w u d y x := by
  unfold symBilinearTensor
  refine Finset.sum_congr rfl fun j _ => ?_
  congr 1
  ring

theorem symBilinearTensor_diag (s : Finset J) (w u : J → U) (d : J → D) (x : U) :
    symBilinearTensor s w u d x x = bilinearMLP s w u d x := by
  unfold symBilinearTensor bilinearMLP bilinearUnit
  refine Finset.sum_congr rfl fun j _ => ?_
  congr 1
  ring

/-- **Exact Antipodal Polarization:** recovers `symBilinearTensor` identically from paired queries. -/
theorem symBilinearTensor_antipodal_polarization (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u : J → U) (d : J → D) (x y : U) :
    (2 : ℝ) • symBilinearTensor s w u d x y =
      (gluMLP s (gatedAct ψ) w u d (x + y) + gluMLP s (gatedAct ψ) w u d (-(x + y))) -
        (gluMLP s (gatedAct ψ) w u d x + gluMLP s (gatedAct ψ) w u d (-x)) -
        (gluMLP s (gatedAct ψ) w u d y + gluMLP s (gatedAct ψ) w u d (-y)) := by
  rw [glu_even_eq_bilinear s hψ, glu_even_eq_bilinear s hψ, glu_even_eq_bilinear s hψ]
  unfold symBilinearTensor bilinearMLP bilinearUnit
  rw [Finset.smul_sum, ← Finset.sum_sub_distrib, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [inner_add_right, inner_add_right, smul_smul, ← sub_smul, ← sub_smul]
  congr 1
  ring

/-- **Antipodal-Twin Exact Bilinear Realization:** pairing `(w, u, d)` with `(-w, -u, d)` cancels
the odd part identically. -/
theorem antipodal_twin_eq_bilinear {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (w u : U) (d : D) (x : U) :
    gluWrite (gatedAct ψ) w u d x + gluWrite (gatedAct ψ) (-w) (-u) d x =
      bilinearUnit w u d x := by
  have htwin : gluWrite (gatedAct ψ) (-w) (-u) d x = gluWrite (gatedAct ψ) w u d (-x) := by
    unfold gluWrite
    rw [inner_neg_left, inner_neg_left, inner_neg_right, inner_neg_right]
  rw [htwin]
  exact gluWrite_even_eq_bilinear hψ w u d x

end ParityCollapse

section MatrixForm

/-- Bias-free matrix GLU block `x ↦ W_d ((W_g x) ⊙ ψ(W_g x) ⊙ (W_u x))`. -/
def gluMatrix {m n p : ℕ} (ψ : ℝ → ℝ) (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) : Fin p → ℝ :=
  Wd.mulVec fun i => gatedAct ψ (Wg.mulVec x i) * Wu.mulVec x i

/-- Bias-free matrix bilinear block `x ↦ W_d ((W_g x) ⊙ (W_u x))`. -/
def bilinearMatrix {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) : Fin p → ℝ :=
  Wd.mulVec (Wg.mulVec x * Wu.mulVec x)

/-- **Matrix-form even-bilinear collapse:** `GLU(x) + GLU(-x) = W_d ((W_g x) ⊙ (W_u x))`. -/
theorem gluMatrix_even_eq_bilinear {m n p : ℕ} {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) :
    gluMatrix ψ Wg Wu Wd x + gluMatrix ψ Wg Wu Wd (-x) = bilinearMatrix Wg Wu Wd x := by
  unfold gluMatrix bilinearMatrix
  rw [← Matrix.mulVec_add]
  congr 1; funext i
  simp only [Pi.add_apply, Pi.mul_apply, Matrix.mulVec_neg, Pi.neg_apply, gatedAct]
  linear_combination (Wg.mulVec x i * Wu.mulVec x i) * hψ (Wg.mulVec x i)

/-- **Matrix-form Exact Odd-Part Identity.** -/
theorem gluMatrix_odd_eq {m n p : ℕ} {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) :
    gluMatrix ψ Wg Wu Wd x - gluMatrix ψ Wg Wu Wd (-x) =
      Wd.mulVec fun i =>
        (Wg.mulVec x i * Wu.mulVec x i) * oddGateFactor ψ (Wg.mulVec x i) := by
  unfold gluMatrix
  rw [← Matrix.mulVec_sub]
  congr 1; funext i
  simp only [Pi.sub_apply, Matrix.mulVec_neg, Pi.neg_apply, gatedAct]
  linear_combination (Wg.mulVec x i * Wu.mulVec x i) * unitSumGate_sub_neg hψ (Wg.mulVec x i)

theorem swigluMatrix_even_eq_bilinear {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) :
    gluMatrix sigmoid Wg Wu Wd x + gluMatrix sigmoid Wg Wu Wd (-x) =
      bilinearMatrix Wg Wu Wd x :=
  gluMatrix_even_eq_bilinear unitSumGate_sigmoid Wg Wu Wd x

theorem swigluMatrix_odd_eq_tanh {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) :
    gluMatrix sigmoid Wg Wu Wd x - gluMatrix sigmoid Wg Wu Wd (-x) =
      Wd.mulVec fun i =>
        (Wg.mulVec x i * Wu.mulVec x i) * Real.tanh (Wg.mulVec x i / 2) := by
  simpa only [oddGateFactor_sigmoid_eq_tanh] using
    gluMatrix_odd_eq unitSumGate_sigmoid Wg Wu Wd x

end MatrixForm

/-! ## Section 3: Gauge Invariance, AM–GM Balanced Edit-Cost Optimality & Non-Bilinearity Obstruction -/

section GaugeAndObstruction

variable {J U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
  [NormedAddCommGroup D] [NormedSpace ℝ D]

theorem gluWrite_gauge_invariant (act : ℝ → ℝ) (w u : U) (c : ℝ) (hc : c ≠ 0) (v : D) (x : U) :
    gluWrite act w (c • u) (c⁻¹ • v) x = gluWrite act w u v x := by
  unfold gluWrite
  rw [real_inner_smul_left, smul_smul]
  congr 1
  field_simp

theorem gluMLP_gauge_invariant (s : Finset J) (act : ℝ → ℝ) (w u : J → U) (d : J → D)
    (α : J → ℝ) (hα : ∀ j ∈ s, α j ≠ 0) (x : U) :
    gluMLP s act w (fun j => α j • u j) (fun j => (α j)⁻¹ • d j) x =
      gluMLP s act w u d x :=
  Finset.sum_congr rfl fun j hj => gluWrite_gauge_invariant act (w j) (u j) (α j) (hα j hj) (d j) x

theorem bilinearUnit_gauge_invariant (w u : U) (d : D) (α : ℝ) (hα : α ≠ 0) (x : U) :
    bilinearUnit w (α • u) (α⁻¹ • d) x = bilinearUnit w u d x :=
  gluWrite_gauge_invariant id w u α hα d x

theorem bilinearMLP_gauge_invariant (s : Finset J) (w u : J → U) (d : J → D)
    (α : J → ℝ) (hα : ∀ j ∈ s, α j ≠ 0) (x : U) :
    bilinearMLP s w (fun j => α j • u j) (fun j => (α j)⁻¹ • d j) x =
      bilinearMLP s w u d x :=
  gluMLP_gauge_invariant s id w u d α hα x

theorem symBilinearTensor_gauge_invariant (s : Finset J) (w u : J → U) (d : J → D)
    (α : J → ℝ) (hα : ∀ j ∈ s, α j ≠ 0) (x y : U) :
    symBilinearTensor s w (fun j => α j • u j) (fun j => (α j)⁻¹ • d j) x y =
      symBilinearTensor s w u d x y := by
  unfold symBilinearTensor
  refine Finset.sum_congr rfl fun j hj => ?_
  have hne : α j ≠ 0 := hα j hj
  rw [real_inner_smul_left, real_inner_smul_left, smul_smul]
  congr 1
  field_simp

theorem gluMatrix_gauge_invariant {m n p : ℕ} (ψ : ℝ → ℝ)
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (α : Fin m → ℝ) (hα : ∀ i, α i ≠ 0) (x : Fin n → ℝ) :
    gluMatrix ψ Wg (Matrix.of fun i k => α i * Wu i k)
        (Matrix.of fun r i => (α i)⁻¹ * Wd r i) x =
      gluMatrix ψ Wg Wu Wd x := by
  funext r
  simp only [gluMatrix, Matrix.mulVec, dotProduct, Matrix.of_apply]
  refine Finset.sum_congr rfl fun i _ => ?_
  have hne : α i ≠ 0 := hα i
  have hrow : (∑ k : Fin n, α i * Wu i k * x k) = α i * ∑ k : Fin n, Wu i k * x k := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun k _ => by ring
  rw [hrow]
  field_simp

theorem bilinearMatrix_gauge_invariant {m n p : ℕ}
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (α : Fin m → ℝ) (hα : ∀ i, α i ≠ 0) (x : Fin n → ℝ) :
    bilinearMatrix Wg (Matrix.of fun i k => α i * Wu i k)
        (Matrix.of fun r i => (α i)⁻¹ * Wd r i) x =
      bilinearMatrix Wg Wu Wd x := by
  have h1 := gluMatrix_even_eq_bilinear unitSumGate_sigmoid Wg
    (Matrix.of fun i k => α i * Wu i k) (Matrix.of fun r i => (α i)⁻¹ * Wd r i) x
  have h2 := gluMatrix_even_eq_bilinear unitSumGate_sigmoid Wg Wu Wd x
  rw [← h1, ← h2, gluMatrix_gauge_invariant sigmoid Wg Wu Wd α hα x,
    gluMatrix_gauge_invariant sigmoid Wg Wu Wd α hα (-x)]

end GaugeAndObstruction

section BalancedGaugeCost

variable {J U D : Type*} [NormedAddCommGroup U] [NormedSpace ℝ U]
  [NormedAddCommGroup D] [NormedSpace ℝ D]

private theorem norm_prod_gauge_invariant {α : ℝ} (hα : α ≠ 0) (Δu : U) (Δd : D) :
    ‖α • Δu‖ * ‖α⁻¹ • Δd‖ = ‖Δu‖ * ‖Δd‖ := by
  have hα' : ‖α‖ ≠ 0 := norm_ne_zero_iff.mpr hα
  rw [norm_smul, norm_smul, norm_inv, mul_mul_mul_comm, mul_inv_cancel₀ hα', one_mul]

/-- Squared Euclidean edit cost of a coupled `(Δu, Δd)` edit in gauge `α`:
`‖α • Δu‖² + ‖α⁻¹ • Δd‖²`. -/
def gaugeEditCost (α : ℝ) (Δu : U) (Δd : D) : ℝ :=
  ‖α • Δu‖ ^ 2 + ‖α⁻¹ • Δd‖ ^ 2

/-- **AM–GM excess identity:** `‖α • Δu‖² + ‖α⁻¹ • Δd‖² = 2 ‖Δu‖ ‖Δd‖ + (‖α • Δu‖ - ‖α⁻¹ • Δd‖)²`. -/
theorem gaugeEditCost_eq_two_mul_add_sq {α : ℝ} (hα : α ≠ 0) (Δu : U) (Δd : D) :
    gaugeEditCost α Δu Δd = 2 * (‖Δu‖ * ‖Δd‖) + (‖α • Δu‖ - ‖α⁻¹ • Δd‖) ^ 2 := by
  have hprod := norm_prod_gauge_invariant hα Δu Δd
  unfold gaugeEditCost
  linarith [sq_sub_sq ‖α • Δu‖ ‖α⁻¹ • Δd‖, hprod]

theorem gaugeEditCost_ge_two_mul {α : ℝ} (hα : α ≠ 0) (Δu : U) (Δd : D) :
    2 * (‖Δu‖ * ‖Δd‖) ≤ gaugeEditCost α Δu Δd := by
  rw [gaugeEditCost_eq_two_mul_add_sq hα Δu Δd]
  linarith [sq_nonneg (‖α • Δu‖ - ‖α⁻¹ • Δd‖)]

theorem gaugeEditCost_eq_min_iff_balanced {α : ℝ} (hα : α ≠ 0) (Δu : U) (Δd : D) :
    gaugeEditCost α Δu Δd = 2 * (‖Δu‖ * ‖Δd‖) ↔ ‖α • Δu‖ = ‖α⁻¹ • Δd‖ := by
  rw [gaugeEditCost_eq_two_mul_add_sq hα Δu Δd]
  exact ⟨fun h => sub_eq_zero.mp (sq_eq_zero_iff.mp (by linarith)),
    fun h => by rw [h, sub_self, zero_pow two_ne_zero, add_zero]⟩

theorem gaugeEditCost_eq_min_iff_sq {α : ℝ} (hα : 0 < α) {Δu : U} {Δd : D} (hu : Δu ≠ 0) :
    gaugeEditCost α Δu Δd = 2 * (‖Δu‖ * ‖Δd‖) ↔ α ^ 2 = ‖Δd‖ / ‖Δu‖ := by
  have hnu : 0 < ‖Δu‖ := norm_pos_iff.mpr hu
  have hαne : α ≠ 0 := hα.ne'
  have hnu_ne : ‖Δu‖ ≠ 0 := hnu.ne'
  rw [gaugeEditCost_eq_min_iff_balanced hαne Δu Δd, norm_smul, norm_smul,
    Real.norm_of_nonneg hα.le, Real.norm_of_nonneg (inv_pos.mpr hα).le]
  constructor
  · intro h
    refine eq_div_of_mul_eq hnu_ne ?_
    calc α ^ 2 * ‖Δu‖ = α * (α * ‖Δu‖) := by ring
      _ = α * (α⁻¹ * ‖Δd‖) := congrArg (α * ·) h
      _ = ‖Δd‖ := by field_simp
  · intro h
    calc α * ‖Δu‖ = α⁻¹ * (α ^ 2 * ‖Δu‖) := by field_simp
      _ = α⁻¹ * ‖Δd‖ := by rw [h, div_mul_cancel₀ _ hnu_ne]

/-- **AM–GM Balanced-Gauge Edit-Cost Optimality:** `min_{α > 0} (‖α • Δu‖² + ‖α⁻¹ • Δd‖²) = 2‖Δu‖‖Δd‖`,
attained uniquely at `α* = √(‖Δd‖ / ‖Δu‖)`. -/
theorem balanced_gauge_edit_cost_min {Δu : U} {Δd : D} (hu : Δu ≠ 0) (hd : Δd ≠ 0) :
    let αstar := Real.sqrt (‖Δd‖ / ‖Δu‖)
    0 < αstar ∧
    αstar ^ 2 = ‖Δd‖ / ‖Δu‖ ∧
    gaugeEditCost αstar Δu Δd = 2 * (‖Δu‖ * ‖Δd‖) ∧
    (∀ α : ℝ, 0 < α → 2 * (‖Δu‖ * ‖Δd‖) ≤ gaugeEditCost α Δu Δd) ∧
    (∀ α : ℝ, 0 < α → gaugeEditCost α Δu Δd = 2 * (‖Δu‖ * ‖Δd‖) → α = αstar) := by
  intro αstar
  have hratio : 0 < ‖Δd‖ / ‖Δu‖ := div_pos (norm_pos_iff.mpr hd) (norm_pos_iff.mpr hu)
  have hpos : 0 < αstar := Real.sqrt_pos.mpr hratio
  have hsq : αstar ^ 2 = ‖Δd‖ / ‖Δu‖ := Real.sq_sqrt hratio.le
  refine ⟨hpos, hsq, (gaugeEditCost_eq_min_iff_sq hpos hu).mpr hsq,
    fun α hα => gaugeEditCost_ge_two_mul hα.ne' Δu Δd, fun α hα heq => ?_⟩
  rw [← Real.sqrt_sq hα.le, (gaugeEditCost_eq_min_iff_sq hα hu).mp heq]

theorem isLeast_gaugeEditCost {Δu : U} {Δd : D} (hu : Δu ≠ 0) (hd : Δd ≠ 0) :
    IsLeast {c : ℝ | ∃ α : ℝ, 0 < α ∧ c = gaugeEditCost α Δu Δd} (2 * (‖Δu‖ * ‖Δd‖)) := by
  obtain ⟨hpos, _, hatt, hmin, _⟩ := balanced_gauge_edit_cost_min hu hd
  exact ⟨⟨Real.sqrt (‖Δd‖ / ‖Δu‖), hpos, hatt.symm⟩, by rintro _ ⟨α, hα, rfl⟩; exact hmin α hα⟩

theorem balanced_min_cost_gauge_invariant {c : ℝ} (hc : c ≠ 0) (Δu : U) (Δd : D) :
    2 * (‖c • Δu‖ * ‖c⁻¹ • Δd‖) = 2 * (‖Δu‖ * ‖Δd‖) := by
  rw [norm_prod_gauge_invariant hc Δu Δd]

/-- **Multi-Neuron Balanced-Gauge Edit-Cost Optimality.** -/
theorem mlp_balanced_gauge_edit_cost_min (s : Finset J)
    (Δu : J → U) (Δd : J → D) (hact : ∀ j ∈ s, Δu j ≠ 0 ∧ Δd j ≠ 0) :
    let αstar : J → ℝ := fun j => Real.sqrt (‖Δd j‖ / ‖Δu j‖)
    (∀ j ∈ s, 0 < αstar j) ∧
    (∑ j ∈ s, gaugeEditCost (αstar j) (Δu j) (Δd j) = 2 * ∑ j ∈ s, ‖Δu j‖ * ‖Δd j‖) ∧
    (∀ α : J → ℝ, (∀ j ∈ s, 0 < α j) →
      2 * ∑ j ∈ s, ‖Δu j‖ * ‖Δd j‖ ≤ ∑ j ∈ s, gaugeEditCost (α j) (Δu j) (Δd j)) ∧
    (∀ α : J → ℝ, (∀ j ∈ s, 0 < α j) →
      (∑ j ∈ s, gaugeEditCost (α j) (Δu j) (Δd j) = 2 * ∑ j ∈ s, ‖Δu j‖ * ‖Δd j‖) →
      ∀ j ∈ s, α j = αstar j) := by
  intro αstar
  refine ⟨fun j hj => (balanced_gauge_edit_cost_min (hact j hj).1 (hact j hj).2).1,
    by rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun j hj =>
      (balanced_gauge_edit_cost_min (hact j hj).1 (hact j hj).2).2.2.1,
    fun α hα => by rw [Finset.mul_sum]; exact Finset.sum_le_sum fun j hj =>
      gaugeEditCost_ge_two_mul (hα j hj).ne' (Δu j) (Δd j),
    fun α hα heq j hj => ?_⟩
  rw [Finset.mul_sum] at heq
  have hle : ∀ i ∈ s, 2 * (‖Δu i‖ * ‖Δd i‖) ≤ gaugeEditCost (α i) (Δu i) (Δd i) :=
    fun i hi => gaugeEditCost_ge_two_mul (hα i hi).ne' (Δu i) (Δd i)
  have hpt : gaugeEditCost (α j) (Δu j) (Δd j) = 2 * (‖Δu j‖ * ‖Δd j‖) := by
    by_contra hne
    linarith [Finset.sum_lt_sum hle ⟨j, hj, lt_of_le_of_ne (hle j hj) (Ne.symm hne)⟩]
  exact (balanced_gauge_edit_cost_min (hact j hj).1 (hact j hj).2).2.2.2.2 (α j) (hα j hj) hpt

end BalancedGaugeCost

section NonBilinearityObstruction

variable {J U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
  [NormedAddCommGroup D] [NormedSpace ℝ D]

theorem oddGateFactor_eq_zero_iff (ψ : ℝ → ℝ) (z : ℝ) :
    oddGateFactor ψ z = 0 ↔ ψ z = 1 / 2 := by
  unfold oddGateFactor
  constructor <;> intro h <;> linarith

theorem exists_inner_eq_and_ne_zero {w u : U} (hw : w ≠ 0) (hu : u ≠ 0) {z : ℝ} (hz : z ≠ 0) :
    ∃ x : U, inner ℝ w x = z ∧ inner ℝ u x ≠ 0 := by
  have hwn : ‖w‖ ^ 2 ≠ 0 := pow_ne_zero 2 (norm_ne_zero_iff.mpr hw)
  by_cases huw : inner ℝ u w = 0
  · refine ⟨(z / ‖w‖ ^ 2) • w + u, ?_, ?_⟩
    · rw [inner_add_right, real_inner_smul_right, real_inner_self_eq_norm_sq,
        real_inner_comm u w, huw, add_zero, div_mul_cancel₀ _ hwn]
    · rw [inner_add_right, real_inner_smul_right, huw, mul_zero, zero_add,
        real_inner_self_eq_norm_sq]
      exact pow_ne_zero 2 (norm_ne_zero_iff.mpr hu)
  · refine ⟨(z / ‖w‖ ^ 2) • w, ?_, ?_⟩
    · rw [real_inner_smul_right, real_inner_self_eq_norm_sq, div_mul_cancel₀ _ hwn]
    · rw [real_inner_smul_right]
      exact mul_ne_zero (div_ne_zero hz hwn) huw

/-- **Sharp Odd-Part Obstruction:** a nondegenerate unit-sum GLU neuron has zero odd part iff `ψ ≡ 1/2`. -/
theorem gluWrite_odd_eq_zero_iff {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    {w u : U} {d : D} (hw : w ≠ 0) (hu : u ≠ 0) (hd : d ≠ 0) :
    (∀ x : U, gluWrite (gatedAct ψ) w u d x - gluWrite (gatedAct ψ) w u d (-x) = 0) ↔
      (∀ z : ℝ, ψ z = 1 / 2) := by
  constructor
  · intro h z
    by_cases hz : z = 0
    · rw [hz]; exact unitSumGate_zero hψ
    · obtain ⟨x, hwx, hux⟩ := exists_inner_eq_and_ne_zero hw hu hz
      have hx := h x
      rw [gluWrite_odd_eq hψ] at hx
      unfold gluOddWrite at hx
      have hsc : (inner ℝ w x * inner ℝ u x) * oddGateFactor ψ (inner ℝ w x) = 0 :=
        (smul_eq_zero.mp hx).resolve_right hd
      rw [hwx] at hsc
      exact (oddGateFactor_eq_zero_iff ψ z).mp
        ((mul_eq_zero.mp hsc).resolve_left (mul_ne_zero hz hux))
  · intro h x
    rw [gluWrite_odd_eq hψ]
    unfold gluOddWrite
    rw [(oddGateFactor_eq_zero_iff ψ (inner ℝ w x)).mpr (h (inner ℝ w x)), mul_zero, zero_smul]

/-- **Sharp Non-Bilinearity Equivalence:** `gluWrite = (1/2) • bilinearUnit` iff `ψ ≡ 1/2`. -/
theorem gluWrite_eq_half_bilinear_iff {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    {w u : U} {d : D} (hw : w ≠ 0) (hu : u ≠ 0) (hd : d ≠ 0) :
    (∀ x : U, gluWrite (gatedAct ψ) w u d x = (1 / 2 : ℝ) • bilinearUnit w u d x) ↔
      (∀ z : ℝ, ψ z = 1 / 2) := by
  rw [← gluWrite_odd_eq_zero_iff hψ hw hu hd]
  constructor
  · intro h x
    have h1 := h x
    have h2 := h (-x)
    have heven : bilinearUnit w u d (-x) = bilinearUnit w u d x := by
      unfold bilinearUnit; rw [inner_neg_right, inner_neg_right, neg_mul_neg]
    rw [h1, h2, heven, sub_self]
  · intro h x
    have hsub := sub_eq_zero.mp (h x)
    have hadd := gluWrite_even_eq_bilinear hψ w u d x
    rw [← hsub] at hadd
    have htwo : (2 : ℝ) • gluWrite (gatedAct ψ) w u d x = bilinearUnit w u d x := by
      rw [two_smul]; exact hadd
    have hhalf := congrArg (fun v : D => (1 / 2 : ℝ) • v) htwo
    rw [smul_smul] at hhalf; norm_num at hhalf; exact hhalf

/-- **Multi-neuron odd-part obstruction** under linear independence of write directions. -/
theorem gluMLP_odd_eq_zero_iff_of_linearIndependent (s : Finset J) {ψ : ℝ → ℝ}
    (hψ : UnitSumGate ψ) (w u : J → U) (d : J → D)
    (hli : LinearIndependent ℝ (fun j : s => d j))
    (hact : ∃ j ∈ s, w j ≠ 0 ∧ u j ≠ 0) :
    (∀ x : U, gluMLP s (gatedAct ψ) w u d x - gluMLP s (gatedAct ψ) w u d (-x) = 0) ↔
      (∀ z : ℝ, ψ z = 1 / 2) := by
  constructor
  · intro h
    obtain ⟨j₀, hj₀, hw₀, hu₀⟩ := hact
    have hd₀ : d j₀ ≠ 0 := hli.ne_zero ⟨j₀, hj₀⟩
    refine (gluWrite_odd_eq_zero_iff hψ hw₀ hu₀ hd₀).mp fun x => ?_
    have hx := h x
    rw [glu_odd_eq s hψ] at hx
    unfold gluOddMLP gluOddWrite at hx
    have hsum :
        ∑ j : s, ((inner ℝ (w j) x * inner ℝ (u j) x) *
          oddGateFactor ψ (inner ℝ (w j) x)) • d j = 0 := by
      rw [Finset.sum_coe_sort s (fun j =>
        ((inner ℝ (w j) x * inner ℝ (u j) x) *
          oddGateFactor ψ (inner ℝ (w j) x)) • d j)]
      exact hx
    have hcoeff := Fintype.linearIndependent_iff.mp hli
      (fun j : s => (inner ℝ (w j) x * inner ℝ (u j) x) * oddGateFactor ψ (inner ℝ (w j) x))
      hsum ⟨j₀, hj₀⟩
    rw [gluWrite_odd_eq hψ]
    unfold gluOddWrite
    rw [hcoeff, zero_smul]
  · intro h x
    rw [glu_odd_eq s hψ]
    unfold gluOddMLP gluOddWrite
    refine Finset.sum_eq_zero fun j _ => ?_
    rw [(oddGateFactor_eq_zero_iff ψ (inner ℝ (w j) x)).mpr (h (inner ℝ (w j) x)),
      mul_zero, zero_smul]

theorem sigmoid_one_ne_half : sigmoid 1 ≠ 1 / 2 := by
  unfold sigmoid
  intro h
  have h1 : 1 + Real.exp (-1) ≠ 0 := by positivity
  have heq : Real.exp (-1) = 1 := by
    have hmul := congrArg (fun t => t * (1 + Real.exp (-1))) h
    rw [inv_mul_cancel₀ h1] at hmul; linarith
  have hzero : (-1 : ℝ) = 0 := Real.exp_injective (heq.trans Real.exp_zero.symm)
  norm_num at hzero

theorem swigluWrite_not_pure_bilinear {w u : U} {d : D} (hw : w ≠ 0) (hu : u ≠ 0) (hd : d ≠ 0) :
    ¬ ∀ x : U, swigluWrite w u d x = (1 / 2 : ℝ) • bilinearUnit w u d x := by
  intro h
  have h' : ∀ x : U, gluWrite (gatedAct sigmoid) w u d x = (1 / 2 : ℝ) • bilinearUnit w u d x := by
    simpa only [gatedAct_sigmoid_eq_silu, swigluWrite] using h
  exact sigmoid_one_ne_half ((gluWrite_eq_half_bilinear_iff unitSumGate_sigmoid hw hu hd).mp h' 1)

theorem regluWrite_not_pure_bilinear {w u : U} {d : D} (hw : w ≠ 0) (hu : u ≠ 0) (hd : d ≠ 0) :
    ¬ ∀ x : U, gluWrite (fun z => max z 0) w u d x = (1 / 2 : ℝ) • bilinearUnit w u d x := by
  intro h
  have hact : gatedAct symStep = fun z => max z 0 := funext gatedAct_symStep_eq_relu
  have h' : ∀ x : U, gluWrite (gatedAct symStep) w u d x = (1 / 2 : ℝ) • bilinearUnit w u d x := by
    simpa only [hact] using h
  have h1 := (gluWrite_eq_half_bilinear_iff unitSumGate_symStep hw hu hd).mp h' 1
  unfold symStep at h1; norm_num at h1

theorem gaussianCDF_one_gt_half : 1 / 2 < gaussianCDF 1 := by
  unfold gaussianCDF symIntegralCDF
  have hcont : Continuous gaussianDensity := by unfold gaussianDensity; fun_prop
  have hpos : ∀ t : ℝ, 0 < gaussianDensity t := fun t => by
    unfold gaussianDensity
    have hpi : 0 < 2 * Real.pi := by positivity
    exact mul_pos (inv_pos.mpr (Real.sqrt_pos.mpr hpi)) (Real.exp_pos _)
  have hint : 0 < ∫ t in (0 : ℝ)..1, gaussianDensity t :=
    intervalIntegral.integral_pos (by norm_num) hcont.continuousOn
      (fun t _ => le_of_lt (hpos t)) ⟨0, ⟨le_rfl, by norm_num⟩, hpos 0⟩
  linarith

theorem gegluWrite_not_pure_bilinear {w u : U} {d : D} (hw : w ≠ 0) (hu : u ≠ 0) (hd : d ≠ 0) :
    ¬ ∀ x : U, gluWrite gelu w u d x = (1 / 2 : ℝ) • bilinearUnit w u d x := by
  intro h
  have hhalf := (gluWrite_eq_half_bilinear_iff unitSumGate_gaussianCDF hw hu hd).mp h 1
  linarith [gaussianCDF_one_gt_half]

end NonBilinearityObstruction

/-! ## Section 4: Bias-Free Pre-Norm Residual Antipodal Collapse & Shift-Bias Obstruction -/

section PreNormNormalizationBase

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- RMSNorm / LayerNorm denominator `σ(z) = √(ε + ‖z‖² / D)`. -/
def normScale (D eps : ℝ) (z : E) : ℝ :=
  Real.sqrt (eps + ‖z‖ ^ 2 / D)

/-- Normalized activation vector `ν(z) = σ(z)⁻¹ • z`. -/
def normVec (D eps : ℝ) (z : E) : E :=
  (normScale D eps z)⁻¹ • z

/-- Biased normalized linear readout `b + A ⟨e, x⟩ / √(ε + ‖x‖² / D)`. -/
def normRead (D eps A b : ℝ) (e x : E) : ℝ :=
  b + A * inner ℝ e x / normScale D eps x

omit [InnerProductSpace ℝ E] in
theorem normScale_pos {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (z : E) :
    0 < normScale D eps z :=
  Real.sqrt_pos.mpr (by positivity)

omit [InnerProductSpace ℝ E] in
theorem normScale_sq {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps) (z : E) :
    (normScale D eps z) ^ 2 = eps + ‖z‖ ^ 2 / D :=
  Real.sq_sqrt (by positivity)

omit [InnerProductSpace ℝ E] in
theorem normScale_neg (D eps : ℝ) (z : E) :
    normScale D eps (-z) = normScale D eps z := by
  unfold normScale; rw [norm_neg]

theorem normVec_neg (D eps : ℝ) (z : E) :
    normVec D eps (-z) = -normVec D eps z := by
  unfold normVec; rw [normScale_neg, smul_neg]

theorem normRead_eq_logit_normVec (D eps A b : ℝ) (e x : E) :
    normRead D eps A b e x = b + inner ℝ (A • e) (normVec D eps x) := by
  unfold normRead normVec normScale
  rw [real_inner_smul_left, real_inner_smul_right, div_eq_mul_inv]; ring

theorem normScale_convex {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps) :
    ConvexOn ℝ Set.univ (normScale (E := E) D eps) := by
  refine ⟨convex_univ, fun x _ y _ α β hα hβ hαβ => ?_⟩
  change normScale D eps (α • x + β • y) ≤ α * normScale D eps x + β * normScale D eps y
  set sx := normScale D eps x
  set sy := normScale D eps y
  have hsx0 : 0 ≤ sx := Real.sqrt_nonneg _
  have hsy0 : 0 ≤ sy := Real.sqrt_nonneg _
  have hsx2 : sx ^ 2 = eps + ‖x‖ ^ 2 / D := normScale_sq hD heps x
  have hsy2 : sy ^ 2 = eps + ‖y‖ ^ 2 / D := normScale_sq hD heps y
  have hcs : eps + ‖x‖ * ‖y‖ / D ≤ sx * sy := by
    have hdiff : (sx * sy) ^ 2 - (eps + ‖x‖ * ‖y‖ / D) ^ 2 = (eps / D) * (‖x‖ - ‖y‖) ^ 2 := by
      rw [mul_pow, hsx2, hsy2]; field_simp [hD.ne']; ring
    nlinarith [div_nonneg heps hD.le, sq_nonneg (‖x‖ - ‖y‖),
      show 0 ≤ eps + ‖x‖ * ‖y‖ / D by positivity, mul_nonneg hsx0 hsy0,
      sq_nonneg (sx * sy - (eps + ‖x‖ * ‖y‖ / D))]
  have htri : ‖α • x + β • y‖ ≤ α * ‖x‖ + β * ‖y‖ := by
    simpa [norm_smul, Real.norm_eq_abs, abs_of_nonneg hα, abs_of_nonneg hβ] using
      norm_add_le (α • x) (β • y)
  have hdiv : ‖α • x + β • y‖ ^ 2 / D ≤ (α * ‖x‖ + β * ‖y‖) ^ 2 / D :=
    div_le_div_of_nonneg_right (pow_le_pow_left₀ (norm_nonneg _) htri 2) hD.le
  have hexpand : eps + (α * ‖x‖ + β * ‖y‖) ^ 2 / D =
      α ^ 2 * sx ^ 2 + β ^ 2 * sy ^ 2 + 2 * α * β * (eps + ‖x‖ * ‖y‖ / D) := by
    have he1 : eps = (α + β) ^ 2 * eps := by rw [hαβ]; ring
    rw [hsx2, hsy2]
    calc eps + (α * ‖x‖ + β * ‖y‖) ^ 2 / D
        = (α + β) ^ 2 * eps + (α * ‖x‖ + β * ‖y‖) ^ 2 / D := by rw [← he1]
      _ = α ^ 2 * (eps + ‖x‖ ^ 2 / D) + β ^ 2 * (eps + ‖y‖ ^ 2 / D) +
          2 * α * β * (eps + ‖x‖ * ‖y‖ / D) := by field_simp [hD.ne']; ring
  unfold normScale; rw [Real.sqrt_le_iff]
  exact ⟨add_nonneg (mul_nonneg hα hsx0) (mul_nonneg hβ hsy0), by nlinarith [mul_nonneg hα hβ]⟩

theorem prenorm_strict_region_convex_of_nonpos_bias {D eps A b : ℝ} {e : E}
    (hD : 0 < D) (heps : 0 < eps) (hb : b ≤ 0) :
    Convex ℝ {x : E | 0 < normRead D eps A b e x} := by
  have hmul : ∀ z : E, 0 < normRead D eps A b e z ↔
      (-b) * normScale D eps z < A * inner ℝ e z := fun z => by
    have hsz := normScale_pos hD heps z
    unfold normRead normScale at *
    constructor
    · intro h
      have h1 := mul_pos h hsz
      rw [add_mul, div_mul_cancel₀ _ hsz.ne'] at h1; linarith
    · intro h
      have h1 : 0 < (b * Real.sqrt (eps + ‖z‖ ^ 2 / D) + A * inner ℝ e z) /
          Real.sqrt (eps + ‖z‖ ^ 2 / D) := div_pos (by linarith) hsz
      rwa [add_div, mul_div_cancel_right₀ _ hsz.ne'] at h1
  intro x hx y hy α β hα hβ hαβ
  change 0 < normRead D eps A b e (α • x + β • y)
  change 0 < normRead D eps A b e x at hx
  change 0 < normRead D eps A b e y at hy
  rw [hmul] at hx hy ⊢
  have hconv : normScale D eps (α • x + β • y) ≤ α * normScale D eps x + β * normScale D eps y :=
    (normScale_convex hD heps.le).2 (Set.mem_univ x) (Set.mem_univ y) hα hβ hαβ
  have hle : (-b) * normScale D eps (α • x + β • y) ≤
      α * ((-b) * normScale D eps x) + β * ((-b) * normScale D eps y) := by
    nlinarith [mul_le_mul_of_nonneg_left hconv (neg_nonneg.mpr hb)]
  have hlin : A * inner ℝ e (α • x + β • y) = α * (A * inner ℝ e x) + β * (A * inner ℝ e y) := by
    rw [inner_add_right, real_inner_smul_right, real_inner_smul_right]; ring
  rw [hlin]
  rcases eq_or_lt_of_le hα with rfl | hαpos
  · have hβ1 : β = 1 := by linarith
    subst hβ1; linarith
  · linarith [add_lt_add_of_lt_of_le (mul_lt_mul_of_pos_left hx hαpos)
      (mul_le_mul_of_nonneg_left hy.le hβ)]

theorem prenorm_strict_region_univ_of_large_bias {D eps A b : ℝ} {e : E}
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A) (he : ‖e‖ = 1) (hb : A * Real.sqrt D ≤ b) :
    ∀ x : E, 0 < normRead D eps A b e x := fun x => by
  have hs := normScale_pos hD heps x
  have hcs : |inner ℝ e x| ≤ ‖x‖ := by simpa [he] using abs_real_inner_le_norm e x
  have hnorm_lt : ‖x‖ < Real.sqrt D * normScale D eps x := by
    have hsq : ‖x‖ ^ 2 < (Real.sqrt D * normScale D eps x) ^ 2 := by
      rw [mul_pow, Real.sq_sqrt hD.le, normScale_sq hD heps.le x]; field_simp [hD.ne']; nlinarith
    nlinarith [norm_nonneg x, show 0 ≤ Real.sqrt D * normScale D eps x by positivity,
      sq_nonneg (Real.sqrt D * normScale D eps x - ‖x‖)]
  have hinner : -(Real.sqrt D * normScale D eps x) < inner ℝ e x := by
    linarith [neg_abs_le (inner ℝ e x)]
  have hmul : -(b * normScale D eps x) < A * inner ℝ e x := by
    nlinarith [mul_lt_mul_of_pos_left hinner hA, mul_le_mul_of_nonneg_right hb hs.le]
  unfold normRead normScale at *
  have hdiv : 0 < (b * Real.sqrt (eps + ‖x‖ ^ 2 / D) + A * inner ℝ e x) /
      Real.sqrt (eps + ‖x‖ ^ 2 / D) := div_pos (by linarith) hs
  rwa [add_div, mul_div_cancel_right₀ _ hs.ne'] at hdiv

theorem prenorm_midpoint_flips_of_pos_bias {D eps A b : ℝ} {e u : E}
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A) (hb0 : 0 < b) (hb : b < A * Real.sqrt D)
    (he : ‖e‖ = 1) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0) :
    ∃ x₁ x₂ : E,
      0 < normRead D eps A b e x₁ ∧
      0 < normRead D eps A b e x₂ ∧
      normRead D eps A b e ((1 / 2 : ℝ) • x₁ + (1 / 2 : ℝ) • x₂) < 0 := by
  have hgap : 0 < A ^ 2 - b ^ 2 / D := by
    have hsq : b ^ 2 < (A * Real.sqrt D) ^ 2 := by nlinarith
    rw [mul_pow, Real.sq_sqrt hD.le] at hsq
    rwa [sub_pos, div_lt_iff₀ hD]
  let t : ℝ := Real.sqrt (b ^ 2 * eps / (A ^ 2 - b ^ 2 / D) + 1)
  have ht_pos : 0 < t := Real.sqrt_pos.mpr (by positivity)
  have ht_sq : t ^ 2 = b ^ 2 * eps / (A ^ 2 - b ^ 2 / D) + 1 := Real.sq_sqrt (by positivity)
  let s : ℝ := A * t * Real.sqrt D / b + 1
  have hs_pos : 0 < s := by positivity
  let x₁ : E := (-t) • e + s • u
  let x₂ : E := (-t) • e + (-s) • u
  have hmid : (1 / 2 : ℝ) • x₁ + (1 / 2 : ℝ) • x₂ = (-t) • e := by
    dsimp [x₁, x₂]; simp only [smul_add, smul_smul]
    calc ((1 / 2 : ℝ) * -t) • e + ((1 / 2 : ℝ) * s) • u +
          (((1 / 2 : ℝ) * -t) • e + ((1 / 2 : ℝ) * -s) • u)
        = (((1 / 2 : ℝ) * -t) + ((1 / 2 : ℝ) * -t)) • e +
          (((1 / 2 : ℝ) * s) + ((1 / 2 : ℝ) * -s)) • u := by rw [add_smul, add_smul]; abel
      _ = (-t) • e := by
          rw [show (1 / 2 : ℝ) * -t + (1 / 2 : ℝ) * -t = -t by ring,
              show (1 / 2 : ℝ) * s + (1 / 2 : ℝ) * -s = 0 by ring, zero_smul, add_zero]
  have hnorm_orth : ∀ c : ℝ, ‖(-t) • e + c • u‖ ^ 2 = t ^ 2 + c ^ 2 := fun c => by
    rw [norm_add_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
      he, hu, mul_one, mul_one, sq_abs, sq_abs, real_inner_smul_left, real_inner_smul_right, heu]; ring
  have hinner_orth : ∀ c : ℝ, inner ℝ e ((-t) • e + c • u) = -t := fun c => by
    rw [inner_add_right, real_inner_smul_right, real_inner_smul_right,
      real_inner_self_eq_norm_sq, he, heu]; ring
  have hpos_end : ∀ c : ℝ, c ^ 2 = s ^ 2 →
      0 < normRead D eps A b e ((-t) • e + c • u) := fun c hc2 => by
    unfold normRead normScale; rw [hinner_orth c, hnorm_orth c, hc2]
    have hrad : 0 < eps + (t ^ 2 + s ^ 2) / D := by positivity
    have hden : 0 < Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) := Real.sqrt_pos.mpr hrad
    have hbs_gt : A * t * Real.sqrt D < b * s := by
      have := (div_lt_iff₀ hb0).mp (show A * t * Real.sqrt D / b < s by dsimp [s]; linarith); linarith
    have hsq_lt : (A * t) ^ 2 < (b * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D)) ^ 2 := by
      have h1 : (A * t * Real.sqrt D) ^ 2 < (b * s) ^ 2 := by
        nlinarith [mul_pos (mul_pos hA ht_pos) (Real.sqrt_pos.mpr hD), mul_pos hb0 hs_pos]
      rw [mul_pow, Real.sq_sqrt hD.le] at h1
      have h2 : (A * t) ^ 2 < b ^ 2 * (s ^ 2 / D) := by rw [mul_div_assoc', lt_div_iff₀ hD]; nlinarith
      rw [mul_pow b, Real.sq_sqrt hrad.le]
      nlinarith [show 0 < b ^ 2 * (eps + t ^ 2 / D) by positivity,
        show b ^ 2 * (eps + (t ^ 2 + s ^ 2) / D) = b ^ 2 * (eps + t ^ 2 / D) + b ^ 2 * (s ^ 2 / D) by ring]
    have hlt_b : A * t < b * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) := by
      nlinarith [mul_pos hA ht_pos, mul_pos hb0 hden]
    have hdiv := (div_lt_iff₀ hden).mpr hlt_b
    rw [show A * -t / Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) =
      -(A * t / Real.sqrt (eps + (t ^ 2 + s ^ 2) / D)) by ring]; linarith
  have hneg_mid : normRead D eps A b e ((-t) • e) < 0 := by
    unfold normRead normScale
    rw [real_inner_smul_right, real_inner_self_eq_norm_sq, he,
      norm_smul, Real.norm_eq_abs, he, mul_one, sq_abs]
    have hrad : 0 < eps + (-t) ^ 2 / D := by positivity
    have hden : 0 < Real.sqrt (eps + (-t) ^ 2 / D) := Real.sqrt_pos.mpr hrad
    have hsq_gt : (b * Real.sqrt (eps + (-t) ^ 2 / D)) ^ 2 < (A * t) ^ 2 := by
      have h1 : b ^ 2 * eps < (A ^ 2 - b ^ 2 / D) * t ^ 2 := by
        rw [ht_sq, mul_add, mul_div_cancel₀ _ hgap.ne', mul_one]; linarith
      rw [mul_pow, Real.sq_sqrt hrad.le, show (-t) ^ 2 = t ^ 2 by ring]
      nlinarith [show (A ^ 2 - b ^ 2 / D) * t ^ 2 = (A * t) ^ 2 - b ^ 2 * (t ^ 2 / D) by ring]
    have hgt_b : b * Real.sqrt (eps + (-t) ^ 2 / D) < A * t := by
      nlinarith [mul_pos hA ht_pos, mul_pos hb0 hden]
    have hdiv := (lt_div_iff₀ hden).mpr hgt_b
    rw [show A * (-t * 1 ^ 2) / Real.sqrt (eps + (-t) ^ 2 / D) =
      -(A * t / Real.sqrt (eps + (-t) ^ 2 / D)) by ring]; linarith
  exact ⟨x₁, x₂, hpos_end s rfl, hpos_end (-s) (by ring), hmid ▸ hneg_mid⟩

/-- Exact pre-norm readout convexity dichotomy (`dim E ≥ 2`). -/
theorem prenorm_strict_region_convex_iff {D eps A b : ℝ} {e u : E}
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A)
    (he : ‖e‖ = 1) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0) :
    Convex ℝ {x : E | 0 < normRead D eps A b e x} ↔ (b ≤ 0 ∨ A * Real.sqrt D ≤ b) := by
  constructor
  · intro hconv
    by_contra hnot
    push Not at hnot
    obtain ⟨x₁, x₂, h1, h2, hmid⟩ :=
      prenorm_midpoint_flips_of_pos_bias hD heps hA hnot.1 hnot.2 he hu heu
    have hmem := hconv h1 h2 (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num : (0 : ℝ) ≤ 1 / 2)
      (by norm_num : (1 / 2 : ℝ) + 1 / 2 = 1)
    change 0 < normRead D eps A b e ((1 / 2 : ℝ) • x₁ + (1 / 2 : ℝ) • x₂) at hmem
    linarith
  · rintro (hle | hge)
    · exact prenorm_strict_region_convex_of_nonpos_bias hD heps hle
    · have huniv : {x : E | 0 < normRead D eps A b e x} = Set.univ := by
        ext x; simp [prenorm_strict_region_univ_of_large_bias hD heps hA he hge x]
      rw [huniv]; exact convex_univ

end PreNormNormalizationBase

section PreNormParity

variable {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Bias-free pre-norm normalized activation `x ↦ Γ (C x / σ(C x))`. -/
def prenormVec (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (x : E) : E :=
  Γ (normVec D eps (C x))

theorem prenormVec_eq_inv_scale_smul (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (x : E) :
    prenormVec D eps C Γ x = (normScale D eps (C x))⁻¹ • Γ (C x) := by
  unfold prenormVec normVec; rw [map_smul]

theorem prenormVec_neg (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (x : E) :
    prenormVec D eps C Γ (-x) = -prenormVec D eps C Γ x := by
  unfold prenormVec; rw [map_neg, normVec_neg, map_neg]

/-- Orthogonal centering operator `x ↦ x - (⟨v, x⟩ / ‖v‖²) • v`. -/
def orthCenter (v : E) : E →ₗ[ℝ] E where
  toFun x := x - (inner ℝ v x / ‖v‖ ^ 2) • v
  map_add' x y := by rw [inner_add_right, add_div, add_smul]; abel
  map_smul' c x := by
    simp only [RingHom.id_apply, real_inner_smul_right, mul_div_assoc, mul_smul, smul_sub]

theorem orthCenter_smul_self {v : E} (hv : v ≠ 0) (c : ℝ) :
    orthCenter v (c • v) = 0 := by
  change c • v - (inner ℝ v (c • v) / ‖v‖ ^ 2) • v = 0
  have hvn : ‖v‖ ^ 2 ≠ 0 := pow_ne_zero 2 (norm_ne_zero_iff.mpr hv)
  rw [real_inner_smul_right, real_inner_self_eq_norm_sq, mul_div_cancel_right₀ c hvn, sub_self]

/-- The uniform ones vector `(1, …, 1)` in `EuclideanSpace ℝ (Fin d)`. -/
def euclideanOnes (d : ℕ) : EuclideanSpace ℝ (Fin d) :=
  WithLp.toLp 2 (fun _ : Fin d => (1 : ℝ))

/-- Concrete mean-centering LayerNorm operator on `EuclideanSpace ℝ (Fin d)`. -/
def meanCenterEuclidean (d : ℕ) : EuclideanSpace ℝ (Fin d) →ₗ[ℝ] EuclideanSpace ℝ (Fin d) :=
  orthCenter (euclideanOnes d)

/-- Pre-norm GLU residual block `B(x) = x + GLU(Γ (C x / σ(C x)))`. -/
def prenormGLUResidual (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (s : Finset J)
    (act : ℝ → ℝ) (w u d : J → E) (x : E) : E :=
  x + gluMLP s act w u d (prenormVec D eps C Γ x)

/-- **Triple-cancellation identity (`prenorm_glu_residual_antipodal_collapse`):**
antipodal probing `B(x) + B(-x)` cancels the skip `x`, the gate nonlinearity `ψ`, and the
`Real.sqrt` normalization radical simultaneously. -/
theorem prenorm_glu_residual_antipodal_collapse {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps)
    (C Γ : E →ₗ[ℝ] E) (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → E) (x : E) :
    prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d x +
        prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (-x) =
      (eps + ‖C x‖ ^ 2 / D)⁻¹ • bilinearMLP s w u d (Γ (C x)) := by
  unfold prenormGLUResidual
  have hskip :
      (x + gluMLP s (gatedAct ψ) w u d (prenormVec D eps C Γ x)) +
        (-x + gluMLP s (gatedAct ψ) w u d (prenormVec D eps C Γ (-x))) =
      gluMLP s (gatedAct ψ) w u d (prenormVec D eps C Γ x) +
        gluMLP s (gatedAct ψ) w u d (-(prenormVec D eps C Γ x)) := by
    rw [prenormVec_neg]; abel
  rw [hskip, glu_even_eq_bilinear s hψ, prenormVec_eq_inv_scale_smul, bilinearMLP_smul,
    inv_pow, normScale_sq hD heps (C x)]

theorem prenorm_glu_residual_antipodal_diff (D eps : ℝ) (C Γ : E →ₗ[ℝ] E)
    (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (w u d : J → E) (x : E) :
    prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d x -
        prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (-x) =
      (2 : ℝ) • x + gluOddMLP s ψ w u d (prenormVec D eps C Γ x) := by
  unfold prenormGLUResidual
  have hre :
      (x + gluMLP s (gatedAct ψ) w u d (prenormVec D eps C Γ x)) -
        (-x + gluMLP s (gatedAct ψ) w u d (prenormVec D eps C Γ (-x))) =
      (2 : ℝ) • x +
        (gluMLP s (gatedAct ψ) w u d (prenormVec D eps C Γ x) -
          gluMLP s (gatedAct ψ) w u d (-(prenormVec D eps C Γ x))) := by
    rw [prenormVec_neg, two_smul]; abel
  rw [hre, glu_odd_eq s hψ]

theorem preRMSNorm_swiglu_residual_antipodal_collapse {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps)
    (Γ : E →ₗ[ℝ] E) (s : Finset J) (w u d : J → E) (x : E) :
    prenormGLUResidual D eps LinearMap.id Γ s silu w u d x +
        prenormGLUResidual D eps LinearMap.id Γ s silu w u d (-x) =
      (eps + ‖x‖ ^ 2 / D)⁻¹ • bilinearMLP s w u d (Γ x) := by
  simpa only [gatedAct_sigmoid_eq_silu, LinearMap.id_apply] using
    prenorm_glu_residual_antipodal_collapse hD heps LinearMap.id Γ s unitSumGate_sigmoid w u d x

theorem preLayerNorm_swiglu_residual_antipodal_collapse {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps)
    (v : E) (Γ : E →ₗ[ℝ] E) (s : Finset J) (w u d : J → E) (x : E) :
    prenormGLUResidual D eps (orthCenter v) Γ s silu w u d x +
        prenormGLUResidual D eps (orthCenter v) Γ s silu w u d (-x) =
      (eps + ‖orthCenter v x‖ ^ 2 / D)⁻¹ • bilinearMLP s w u d (Γ (orthCenter v x)) := by
  simpa only [gatedAct_sigmoid_eq_silu] using
    prenorm_glu_residual_antipodal_collapse hD heps (orthCenter v) Γ s unitSumGate_sigmoid w u d x

theorem preLayerNorm_euclidean_swiglu_collapse {dim : ℕ} {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps)
    (Γ : EuclideanSpace ℝ (Fin dim) →ₗ[ℝ] EuclideanSpace ℝ (Fin dim))
    (s : Finset J) (w u d : J → EuclideanSpace ℝ (Fin dim)) (x : EuclideanSpace ℝ (Fin dim)) :
    prenormGLUResidual D eps (meanCenterEuclidean dim) Γ s silu w u d x +
        prenormGLUResidual D eps (meanCenterEuclidean dim) Γ s silu w u d (-x) =
      (eps + ‖meanCenterEuclidean dim x‖ ^ 2 / D)⁻¹ •
        bilinearMLP s w u d (Γ (meanCenterEuclidean dim x)) :=
  preLayerNorm_swiglu_residual_antipodal_collapse hD heps (euclideanOnes dim) Γ s w u d x

theorem preRMSNorm_geglu_residual_antipodal_collapse {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps)
    (Γ : E →ₗ[ℝ] E) (s : Finset J) (w u d : J → E) (x : E) :
    prenormGLUResidual D eps LinearMap.id Γ s gelu w u d x +
        prenormGLUResidual D eps LinearMap.id Γ s gelu w u d (-x) =
      (eps + ‖x‖ ^ 2 / D)⁻¹ • bilinearMLP s w u d (Γ x) := by
  have hact : gelu = gatedAct gaussianCDF := rfl
  simpa only [hact, LinearMap.id_apply] using
    prenorm_glu_residual_antipodal_collapse hD heps LinearMap.id Γ s
      unitSumGate_gaussianCDF w u d x

theorem preRMSNorm_reglu_residual_antipodal_collapse {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps)
    (Γ : E →ₗ[ℝ] E) (s : Finset J) (w u d : J → E) (x : E) :
    prenormGLUResidual D eps LinearMap.id Γ s (fun z => max z 0) w u d x +
        prenormGLUResidual D eps LinearMap.id Γ s (fun z => max z 0) w u d (-x) =
      (eps + ‖x‖ ^ 2 / D)⁻¹ • bilinearMLP s w u d (Γ x) := by
  have hact : gatedAct symStep = fun z => max z 0 := funext gatedAct_symStep_eq_relu
  simpa only [hact, LinearMap.id_apply] using
    prenorm_glu_residual_antipodal_collapse hD heps LinearMap.id Γ s unitSumGate_symStep w u d x

theorem prenorm_antipodal_bilinear_clear {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (C Γ : E →ₗ[ℝ] E) (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → E) (x : E) :
    (eps + ‖C x‖ ^ 2 / D) •
        (prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d x +
          prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (-x)) =
      bilinearMLP s w u d (Γ (C x)) := by
  rw [prenorm_glu_residual_antipodal_collapse hD heps.le C Γ s hψ w u d x, smul_smul]
  have hpos : eps + ‖C x‖ ^ 2 / D ≠ 0 := ne_of_gt (by positivity)
  rw [mul_inv_cancel₀ hpos, one_smul]

theorem prenorm_antipodal_tensor_recovery {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (C Γ : E →ₗ[ℝ] E) (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → E) (x y : E) :
    (2 : ℝ) • symBilinearTensor s w u d (Γ (C x)) (Γ (C y)) =
      (eps + ‖C (x + y)‖ ^ 2 / D) •
          (prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (x + y) +
            prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (-(x + y))) -
        (eps + ‖C x‖ ^ 2 / D) •
          (prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d x +
            prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (-x)) -
        (eps + ‖C y‖ ^ 2 / D) •
          (prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d y +
            prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (-y)) := by
  rw [prenorm_antipodal_bilinear_clear hD heps C Γ s hψ w u d (x + y),
    prenorm_antipodal_bilinear_clear hD heps C Γ s hψ w u d x,
    prenorm_antipodal_bilinear_clear hD heps C Γ s hψ w u d y,
    map_add, map_add]
  have hpol := symBilinearTensor_antipodal_polarization s hψ w u d (Γ (C x)) (Γ (C y))
  rw [glu_even_eq_bilinear s hψ, glu_even_eq_bilinear s hψ, glu_even_eq_bilinear s hψ] at hpol
  exact hpol

theorem prenorm_orthogonal_four_point_bilinear {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps)
    (C Γ : E →ₗ[ℝ] E) (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → E) {x y : E} (horth : inner ℝ (C x) (C y) = 0) :
    (prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (x + y) +
        prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (-(x + y))) -
      (prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (x - y) +
        prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (-(x - y))) =
      (4 * (eps + (‖C x‖ ^ 2 + ‖C y‖ ^ 2) / D)⁻¹) •
        symBilinearTensor s w u d (Γ (C x)) (Γ (C y)) := by
  rw [prenorm_glu_residual_antipodal_collapse hD heps C Γ s hψ w u d (x + y),
    prenorm_glu_residual_antipodal_collapse hD heps C Γ s hψ w u d (x - y)]
  have hnorm_add : ‖C (x + y)‖ ^ 2 = ‖C x‖ ^ 2 + ‖C y‖ ^ 2 := by
    rw [map_add, norm_add_sq_real, horth]; ring
  have hnorm_sub : ‖C (x - y)‖ ^ 2 = ‖C x‖ ^ 2 + ‖C y‖ ^ 2 := by
    rw [map_sub, norm_sub_sq_real, horth]; ring
  rw [hnorm_add, hnorm_sub, ← smul_sub, map_add, map_add, map_sub, map_sub]
  have hfour :
      bilinearMLP s w u d (Γ (C x) + Γ (C y)) - bilinearMLP s w u d (Γ (C x) - Γ (C y)) =
        (4 : ℝ) • symBilinearTensor s w u d (Γ (C x)) (Γ (C y)) := by
    unfold bilinearMLP bilinearUnit symBilinearTensor
    rw [← Finset.sum_sub_distrib, Finset.smul_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [inner_add_right, inner_add_right, inner_sub_right, inner_sub_right, ← sub_smul, smul_smul]
    congr 1; ring
  rw [hfour, smul_smul, mul_comm]

theorem prenormGLUResidual_antipodal_ray {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps)
    (C Γ : E →ₗ[ℝ] E) (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → E) (x : E) {t : ℝ} (ht : t ≠ 0) :
    prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (t • x) +
        prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (-(t • x)) =
      (eps / t ^ 2 + ‖C x‖ ^ 2 / D)⁻¹ • bilinearMLP s w u d (Γ (C x)) := by
  rw [prenorm_glu_residual_antipodal_collapse hD heps C Γ s hψ w u d (t • x),
    map_smul, map_smul, bilinearMLP_smul, smul_smul, norm_smul, Real.norm_eq_abs, mul_pow, sq_abs]
  congr 1
  have ht2 : t ^ 2 ≠ 0 := pow_ne_zero 2 ht
  have hDne : D ≠ 0 := ne_of_gt hD
  field_simp

theorem prenormGLUResidual_antipodal_ray_tendsto {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps)
    (C Γ : E →ₗ[ℝ] E) (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → E) {x : E} (hCx : C x ≠ 0) :
    Filter.Tendsto
      (fun t : ℝ =>
        prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (t • x) +
          prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (-(t • x)))
      Filter.atTop
      (nhds ((D / ‖C x‖ ^ 2) • bilinearMLP s w u d (Γ (C x)))) := by
  have hCx_pos : 0 < ‖C x‖ ^ 2 / D := div_pos (pow_pos (norm_pos_iff.mpr hCx) 2) hD
  have hsum : Filter.Tendsto (fun t : ℝ => eps / t ^ 2 + ‖C x‖ ^ 2 / D) Filter.atTop
      (nhds (‖C x‖ ^ 2 / D)) := by
    have hdiv0 : Filter.Tendsto (fun t : ℝ => eps / t ^ 2) Filter.atTop (nhds 0) :=
      tendsto_const_nhds.div_atTop (Filter.tendsto_pow_atTop (by norm_num : 2 ≠ 0))
    simpa only [zero_add] using hdiv0.add tendsto_const_nhds
  have hinv : Filter.Tendsto (fun t : ℝ => (eps / t ^ 2 + ‖C x‖ ^ 2 / D)⁻¹) Filter.atTop
      (nhds (D / ‖C x‖ ^ 2)) := by
    simpa only [inv_div] using hsum.inv₀ hCx_pos.ne'
  refine (hinv.smul_const (bilinearMLP s w u d (Γ (C x)))).congr' ?_
  filter_upwards [Filter.eventually_gt_atTop (0 : ℝ)] with t ht
  exact (prenormGLUResidual_antipodal_ray hD heps C Γ s hψ w u d x ht.ne').symm

/-! ### Shift-Bias Obstruction (`β ≠ 0`) and Matrix-Coordinate Pre-Norm Collapse -/

/-- Shifted pre-norm activation `n_β(x) = Γ (C x / σ(C x)) + β`. -/
def shiftedPrenormVec (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (β x : E) : E :=
  prenormVec D eps C Γ x + β

/-- Shifted pre-norm GLU residual block `B_β(x) = x + GLU(n_β(x))`. -/
def shiftedPrenormGLUResidual (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (β : E)
    (s : Finset J) (act : ℝ → ℝ) (w u d : J → E) (x : E) : E :=
  x + gluMLP s act w u d (shiftedPrenormVec D eps C Γ β x)

theorem shiftedPrenormVec_antipodal_sum (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (β x : E) :
    shiftedPrenormVec D eps C Γ β x + shiftedPrenormVec D eps C Γ β (-x) = (2 : ℝ) • β := by
  unfold shiftedPrenormVec; rw [prenormVec_neg, two_smul]; abel

theorem shiftedPrenormVec_odd_iff (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (β x : E) :
    shiftedPrenormVec D eps C Γ β (-x) = -shiftedPrenormVec D eps C Γ β x ↔ β = 0 := by
  constructor
  · intro h
    have hsum := shiftedPrenormVec_antipodal_sum D eps C Γ β x
    rw [h, add_neg_cancel] at hsum
    exact (smul_eq_zero.mp hsum.symm).resolve_left (by norm_num : (2 : ℝ) ≠ 0)
  · rintro rfl
    unfold shiftedPrenormVec; rw [add_zero, add_zero, prenormVec_neg]

theorem shifted_prenorm_antipodal_zero_eval (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (β : E)
    (s : Finset J) (act : ℝ → ℝ) (w u d : J → E) :
    shiftedPrenormGLUResidual D eps C Γ β s act w u d 0 +
        shiftedPrenormGLUResidual D eps C Γ β s act w u d (-0) =
      (2 : ℝ) • gluMLP s act w u d β := by
  unfold shiftedPrenormGLUResidual shiftedPrenormVec prenormVec normVec
  rw [neg_zero, map_zero, smul_zero, map_zero, zero_add, zero_add, two_smul]

theorem shifted_prenorm_unit_antipodal_odd_residual {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps)
    (C Γ : E →ₗ[ℝ] E) (β w u d : E) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (hwβ : inner ℝ w β = 0) (x : E) :
    (x + gluWrite (gatedAct ψ) w u d (shiftedPrenormVec D eps C Γ β x)) +
        ((-x) + gluWrite (gatedAct ψ) w u d (shiftedPrenormVec D eps C Γ β (-x))) =
      (eps + ‖C x‖ ^ 2 / D)⁻¹ • bilinearUnit w u d (Γ (C x)) +
        ((inner ℝ w (prenormVec D eps C Γ x) * inner ℝ u β) *
          oddGateFactor ψ (inner ℝ w (prenormVec D eps C Γ x))) • d := by
  set v := prenormVec D eps C Γ x
  have hneg : shiftedPrenormVec D eps C Γ β (-x) = -v + β := by
    unfold shiftedPrenormVec; rw [prenormVec_neg]
  have hbil : bilinearUnit w u d v = (eps + ‖C x‖ ^ 2 / D)⁻¹ • bilinearUnit w u d (Γ (C x)) := by
    change bilinearUnit w u d (prenormVec D eps C Γ x) = _
    rw [prenormVec_eq_inv_scale_smul]; unfold bilinearUnit
    rw [real_inner_smul_right, real_inner_smul_right, smul_smul]
    congr 1; rw [← normScale_sq hD heps (C x)]; ring
  rw [hneg, ← hbil]
  have hskip : (x + gluWrite (gatedAct ψ) w u d (shiftedPrenormVec D eps C Γ β x)) +
      ((-x) + gluWrite (gatedAct ψ) w u d (-v + β)) =
      gluWrite (gatedAct ψ) w u d (v + β) + gluWrite (gatedAct ψ) w u d (-v + β) := by
    unfold shiftedPrenormVec; abel
  rw [hskip]; unfold gluWrite gatedAct bilinearUnit
  rw [inner_add_right, inner_add_right, inner_add_right, inner_add_right,
    inner_neg_right, inner_neg_right, hwβ, add_zero, add_zero, ← add_smul, ← add_smul]
  congr 1
  have hsum := hψ (inner ℝ w v)
  have hsub := unitSumGate_sub_neg hψ (inner ℝ w v)
  linear_combination (inner ℝ w v * inner ℝ u v) * hsum + (inner ℝ w v * inner ℝ u β) * hsub

theorem shifted_prenorm_swiglu_odd_residual_ne_zero {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    {β w u d : E} (hw : w ≠ 0) (hd : d ≠ 0) (huβ : inner ℝ u β ≠ 0) :
    ∃ x : E,
      ((inner ℝ w (prenormVec D eps LinearMap.id LinearMap.id x) * inner ℝ u β) *
        oddGateFactor sigmoid (inner ℝ w (prenormVec D eps LinearMap.id LinearMap.id x))) • d ≠ 0 := by
  refine ⟨w, ?_⟩
  have hwn_pos : 0 < ‖w‖ := norm_pos_iff.mpr hw
  have hrad_pos : 0 < Real.sqrt (eps + ‖w‖ ^ 2 / D) := Real.sqrt_pos.mpr (by positivity)
  have hval : inner ℝ w (prenormVec D eps LinearMap.id LinearMap.id w) =
      ‖w‖ ^ 2 / Real.sqrt (eps + ‖w‖ ^ 2 / D) := by
    unfold prenormVec normVec normScale
    simp only [LinearMap.id_apply]
    rw [real_inner_smul_right, real_inner_self_eq_norm_sq, div_eq_mul_inv]; ring
  rw [hval]
  have hz_pos : 0 < ‖w‖ ^ 2 / Real.sqrt (eps + ‖w‖ ^ 2 / D) := by positivity
  have hsig_ne : sigmoid (‖w‖ ^ 2 / Real.sqrt (eps + ‖w‖ ^ 2 / D)) ≠ 1 / 2 := by
    intro h
    unfold sigmoid at h
    have hden : 1 + Real.exp (-(‖w‖ ^ 2 / Real.sqrt (eps + ‖w‖ ^ 2 / D))) ≠ 0 := by positivity
    have heq : Real.exp (-(‖w‖ ^ 2 / Real.sqrt (eps + ‖w‖ ^ 2 / D))) = 1 := by
      have := congrArg (· * (1 + Real.exp (-(‖w‖ ^ 2 / Real.sqrt (eps + ‖w‖ ^ 2 / D))))) h
      rw [inv_mul_cancel₀ hden] at this; linarith
    linarith [Real.exp_injective (heq.trans Real.exp_zero.symm)]
  exact smul_ne_zero (mul_ne_zero (mul_ne_zero hz_pos.ne' huβ)
    (mt (oddGateFactor_eq_zero_iff sigmoid _).mp hsig_ne)) hd

end PreNormParity

section MatrixPreNorm

/-- Coordinatewise RMSNorm scale `√(ε + (∑ i, r_i²) / n)`. -/
def rmsScale {n : ℕ} (eps : ℝ) (r : Fin n → ℝ) : ℝ :=
  Real.sqrt (eps + (∑ i : Fin n, r i ^ 2) / n)

/-- Mean-centering linear map on `Fin n → ℝ`. -/
def meanCenterFin (n : ℕ) : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ) where
  toFun x i := x i - (∑ k : Fin n, x k) / (n : ℝ)
  map_add' x y := by ext i; simp only [Pi.add_apply, Finset.sum_add_distrib]; ring
  map_smul' c x := by
    ext i; simp only [Pi.smul_apply, smul_eq_mul, ← Finset.mul_sum, RingHom.id_apply]; ring

theorem rmsScale_neg {n : ℕ} (eps : ℝ) (r : Fin n → ℝ) : rmsScale eps (-r) = rmsScale eps r := by
  unfold rmsScale
  have hsum : (∑ i : Fin n, (-r) i ^ 2) = ∑ i : Fin n, r i ^ 2 :=
    Finset.sum_congr rfl fun i _ => by simp only [Pi.neg_apply, neg_sq]
  rw [hsum]

theorem rmsScale_sq {n : ℕ} {eps : ℝ} (heps : 0 ≤ eps) (r : Fin n → ℝ) :
    (rmsScale eps r) ^ 2 = eps + (∑ i : Fin n, r i ^ 2) / n :=
  Real.sq_sqrt (add_nonneg heps
    (div_nonneg (Finset.sum_nonneg fun i _ => sq_nonneg (r i)) (Nat.cast_nonneg n)))

def prenormMatrixVec {n : ℕ} (eps : ℝ) (C : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ))
    (γ x : Fin n → ℝ) : Fin n → ℝ :=
  (rmsScale eps (C x))⁻¹ • (γ * C x)

theorem prenormMatrixVec_neg {n : ℕ} (eps : ℝ) (C : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ))
    (γ x : Fin n → ℝ) :
    prenormMatrixVec eps C γ (-x) = -prenormMatrixVec eps C γ x := by
  unfold prenormMatrixVec; rw [map_neg, rmsScale_neg, mul_neg, smul_neg]

def prenormMatrixResidual {m n : ℕ} (eps : ℝ) (C : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ))
    (γ : Fin n → ℝ) (ψ : ℝ → ℝ) (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin n) (Fin m) ℝ) (x : Fin n → ℝ) : Fin n → ℝ :=
  x + gluMatrix ψ Wg Wu Wd (prenormMatrixVec eps C γ x)

theorem prenormMatrix_glu_residual_antipodal_collapse {m n : ℕ} {eps : ℝ} (heps : 0 ≤ eps)
    (C : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (γ : Fin n → ℝ)
    {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin n) (Fin m) ℝ) (x : Fin n → ℝ) :
    prenormMatrixResidual eps C γ ψ Wg Wu Wd x +
        prenormMatrixResidual eps C γ ψ Wg Wu Wd (-x) =
      (eps + (∑ i : Fin n, C x i ^ 2) / n)⁻¹ • bilinearMatrix Wg Wu Wd (γ * C x) := by
  unfold prenormMatrixResidual
  have hskip :
      (x + gluMatrix ψ Wg Wu Wd (prenormMatrixVec eps C γ x)) +
        (-x + gluMatrix ψ Wg Wu Wd (prenormMatrixVec eps C γ (-x))) =
      gluMatrix ψ Wg Wu Wd (prenormMatrixVec eps C γ x) +
        gluMatrix ψ Wg Wu Wd (-(prenormMatrixVec eps C γ x)) := by
    rw [prenormMatrixVec_neg]; abel
  rw [hskip, gluMatrix_even_eq_bilinear hψ]
  unfold bilinearMatrix prenormMatrixVec
  rw [Matrix.mulVec_smul, Matrix.mulVec_smul]
  have hmul :
      ((rmsScale eps (C x))⁻¹ • Wg.mulVec (γ * C x)) *
          ((rmsScale eps (C x))⁻¹ • Wu.mulVec (γ * C x)) =
        ((rmsScale eps (C x)) ^ 2)⁻¹ • (Wg.mulVec (γ * C x) * Wu.mulVec (γ * C x)) := by
    funext i; simp only [Pi.mul_apply, Pi.smul_apply, smul_eq_mul]; rw [← inv_pow]; ring
  rw [hmul, Matrix.mulVec_smul, rmsScale_sq heps (C x)]

theorem preRMSNorm_swigluMatrix_collapse {m n : ℕ} {eps : ℝ} (heps : 0 ≤ eps)
    (γ : Fin n → ℝ) (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin n) (Fin m) ℝ)
    (x : Fin n → ℝ) :
    prenormMatrixResidual eps LinearMap.id γ sigmoid Wg Wu Wd x +
        prenormMatrixResidual eps LinearMap.id γ sigmoid Wg Wu Wd (-x) =
      (eps + (∑ i : Fin n, x i ^ 2) / n)⁻¹ • bilinearMatrix Wg Wu Wd (γ * x) := by
  simpa only [LinearMap.id_apply] using
    prenormMatrix_glu_residual_antipodal_collapse heps LinearMap.id γ unitSumGate_sigmoid Wg Wu Wd x

theorem preLayerNorm_swigluMatrix_collapse {m n : ℕ} {eps : ℝ} (heps : 0 ≤ eps)
    (γ : Fin n → ℝ) (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin n) (Fin m) ℝ)
    (x : Fin n → ℝ) :
    prenormMatrixResidual eps (meanCenterFin n) γ sigmoid Wg Wu Wd x +
        prenormMatrixResidual eps (meanCenterFin n) γ sigmoid Wg Wu Wd (-x) =
      (eps + (∑ i : Fin n, meanCenterFin n x i ^ 2) / n)⁻¹ •
        bilinearMatrix Wg Wu Wd (γ * meanCenterFin n x) :=
  prenormMatrix_glu_residual_antipodal_collapse heps (meanCenterFin n) γ unitSumGate_sigmoid
    Wg Wu Wd x

end MatrixPreNorm

/-! ## Section 5: Normalized Top-`k` MoE Router Convexity-vs-Bias Dichotomy -/

section NormalizedMoERouter

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
variable {ι : Type*}

/-- Strict linear Top-`k` hypersimplex normal-fan cone. -/
def TopKCone (W : ι → E) (S : Finset ι) : Set E :=
  {x : E | ∀ i ∈ S, ∀ j ∉ S, inner ℝ (W j) x < inner ℝ (W i) x}

theorem topKCone_convex (W : ι → E) (S : Finset ι) : Convex ℝ (TopKCone W S) := by
  intro x hx y hy a b ha hb hab i hi j hj
  rw [inner_add_right, inner_add_right, real_inner_smul_right, real_inner_smul_right,
    real_inner_smul_right, real_inner_smul_right]
  have hxij := hx i hi j hj; have hyij := hy i hi j hj
  rcases eq_or_lt_of_le ha with rfl | ha_pos
  · rw [show b = 1 by linarith]; linarith
  · linarith [mul_lt_mul_of_pos_left hxij ha_pos, mul_le_mul_of_nonneg_left hyij.le hb]

/-- Pre-norm MoE router score for expert `i`: `r_i(x) = b_i + ⟨W_i, x / σ(x)⟩`. -/
def normRouterScore (D eps : ℝ) (W : ι → E) (b : ι → ℝ) (i : ι) (x : E) : ℝ :=
  b i + inner ℝ (W i) (normVec D eps x)

theorem normRouterScore_eq_div (D eps : ℝ) (W : ι → E) (b : ι → ℝ) (i : ι) (x : E) :
    normRouterScore D eps W b i x = b i + inner ℝ (W i) x / normScale D eps x := by
  unfold normRouterScore normVec
  rw [real_inner_smul_right, div_eq_mul_inv, mul_comm]

def NormTopKRegion (D eps : ℝ) (W : ι → E) (b : ι → ℝ) (S : Finset ι) : Set E :=
  {x : E | ∀ i ∈ S, ∀ j ∉ S, normRouterScore D eps W b j x < normRouterScore D eps W b i x}

def NormPairRegion (D eps : ℝ) (W : ι → E) (b : ι → ℝ) (i j : ι) : Set E :=
  {x : E | normRouterScore D eps W b j x < normRouterScore D eps W b i x}

/-- Antipodal probing isolates `2 b_i`. -/
theorem normRouterScore_antipodal_sum (D eps : ℝ) (W : ι → E) (b : ι → ℝ) (i : ι) (x : E) :
    normRouterScore D eps W b i x + normRouterScore D eps W b i (-x) = 2 * b i := by
  unfold normRouterScore; rw [normVec_neg, inner_neg_right]; ring

theorem normRouterScore_antipodal_diff (D eps : ℝ) (W : ι → E) (b : ι → ℝ) (i : ι) (x : E) :
    normRouterScore D eps W b i x - normRouterScore D eps W b i (-x) =
      2 * inner ℝ (W i) (normVec D eps x) := by
  unfold normRouterScore; rw [normVec_neg, inner_neg_right]; ring

theorem normRouterScore_sub_eq_read (D eps : ℝ) (W : ι → E) (b : ι → ℝ) {i j : ι}
    (hw : W i ≠ W j) (x : E) :
    normRouterScore D eps W b i x - normRouterScore D eps W b j x =
      normRead D eps ‖W i - W j‖ (b i - b j) (‖W i - W j‖⁻¹ • (W i - W j)) x := by
  have hnorm : ‖W i - W j‖ ≠ 0 := norm_ne_zero_iff.mpr (sub_ne_zero.mpr hw)
  rw [normRead_eq_logit_normVec, smul_smul, mul_inv_cancel₀ hnorm, one_smul]
  unfold normRouterScore; rw [inner_sub_left]; ring

theorem normPairRegion_eq_read_pos (D eps : ℝ) (W : ι → E) (b : ι → ℝ) {i j : ι}
    (hw : W i ≠ W j) :
    NormPairRegion D eps W b i j =
      {x : E | 0 < normRead D eps ‖W i - W j‖ (b i - b j) (‖W i - W j‖⁻¹ • (W i - W j)) x} := by
  ext x
  simp only [NormPairRegion, Set.mem_setOf_eq, ← normRouterScore_sub_eq_read D eps W b hw x, sub_pos]

theorem normTopKRegion_eq_topKCone_of_uniform_bias {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (W : ι → E) (b : ι → ℝ) (S : Finset ι)
    (hunif : ∀ i ∈ S, ∀ j ∉ S, b i = b j) :
    NormTopKRegion D eps W b S = TopKCone W S := by
  ext x
  have hσ : 0 < normScale D eps x := normScale_pos hD heps x
  simp only [NormTopKRegion, TopKCone, Set.mem_setOf_eq, normRouterScore_eq_div]
  constructor <;> intro h i hi j hj
  · have hlt := h i hi j hj
    rw [hunif i hi j hj] at hlt
    exact (div_lt_div_iff_of_pos_right hσ).mp (by linarith)
  · rw [hunif i hi j hj]
    have hdiv := (div_lt_div_iff_of_pos_right hσ).mpr (h i hi j hj)
    linarith

theorem normPairRegion_convex_of_le {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (W : ι → E) (b : ι → ℝ) {i j : ι} (hb : b i ≤ b j) :
    Convex ℝ (NormPairRegion D eps W b i j) := by
  by_cases hw : W i = W j
  · have hempty : NormPairRegion D eps W b i j = ∅ := by
      ext x; simp only [NormPairRegion, Set.mem_setOf_eq, Set.mem_empty_iff_false, iff_false,
        normRouterScore, hw]; linarith
    rw [hempty]; exact convex_empty
  · rw [normPairRegion_eq_read_pos D eps W b hw]
    exact prenorm_strict_region_convex_of_nonpos_bias hD heps (sub_nonpos.mpr hb)

theorem normTopKRegion_convex_of_nonpos_bias_gap {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (W : ι → E) (b : ι → ℝ) (S : Finset ι)
    (hb : ∀ i ∈ S, ∀ j ∉ S, b i ≤ b j) :
    Convex ℝ (NormTopKRegion D eps W b S) := fun _ hx _ hy _ _ hα hβ hαβ i hi j hj =>
  normPairRegion_convex_of_le hD heps W b (hb i hi j hj) (hx i hi j hj) (hy i hi j hj) hα hβ hαβ

theorem normPairRegion_eq_univ_of_large_bias {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (W : ι → E) (b : ι → ℝ) {i j : ι}
    (hb : ‖W i - W j‖ * Real.sqrt D ≤ b i - b j) (hstrict : W i = W j → b j < b i) :
    NormPairRegion D eps W b i j = Set.univ := by
  ext x
  simp only [NormPairRegion, Set.mem_setOf_eq, Set.mem_univ, iff_true]
  by_cases hw : W i = W j
  · unfold normRouterScore; rw [hw]; linarith [hstrict hw]
  · have hA : 0 < ‖W i - W j‖ := norm_pos_iff.mpr (sub_ne_zero.mpr hw)
    have he : ‖‖W i - W j‖⁻¹ • (W i - W j)‖ = 1 := by
      rw [norm_smul, Real.norm_of_nonneg (inv_nonneg.mpr hA.le), inv_mul_cancel₀ hA.ne']
    have hpos := prenorm_strict_region_univ_of_large_bias hD heps hA he hb x
    rw [← normRouterScore_sub_eq_read D eps W b hw x] at hpos; linarith

theorem normTopKRegion_eq_univ_of_large_bias {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (W : ι → E) (b : ι → ℝ) (S : Finset ι)
    (hb : ∀ i ∈ S, ∀ j ∉ S, ‖W i - W j‖ * Real.sqrt D ≤ b i - b j)
    (hstrict : ∀ i ∈ S, ∀ j ∉ S, W i = W j → b j < b i) :
    NormTopKRegion D eps W b S = Set.univ := by
  ext x; simp only [NormTopKRegion, Set.mem_setOf_eq, Set.mem_univ, iff_true]
  intro i hi j hj
  have huniv := normPairRegion_eq_univ_of_large_bias hD heps W b (hb i hi j hj) (hstrict i hi j hj)
  have hmem : x ∈ NormPairRegion D eps W b i j := by rw [huniv]; trivial
  exact hmem

theorem normRouter_pair_convex_iff {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (W : ι → E) (b : ι → ℝ) {i j : ι} (hw : W i ≠ W j)
    {u : E} (hu : ‖u‖ = 1) (horth : inner ℝ (W i - W j) u = 0) :
    Convex ℝ (NormPairRegion D eps W b i j) ↔
      (b i - b j ≤ 0 ∨ ‖W i - W j‖ * Real.sqrt D ≤ b i - b j) := by
  have hA : 0 < ‖W i - W j‖ := norm_pos_iff.mpr (sub_ne_zero.mpr hw)
  have he : ‖‖W i - W j‖⁻¹ • (W i - W j)‖ = 1 := by
    rw [norm_smul, Real.norm_of_nonneg (inv_nonneg.mpr hA.le), inv_mul_cancel₀ hA.ne']
  have heu : inner ℝ (‖W i - W j‖⁻¹ • (W i - W j)) u = 0 := by
    rw [real_inner_smul_left, horth, mul_zero]
  rw [normPairRegion_eq_read_pos D eps W b hw]
  exact prenorm_strict_region_convex_iff hD heps hA he hu heu

theorem normRouter_pair_midpoint_shatters {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (W : ι → E) (b : ι → ℝ) {i j : ι} (hw : W i ≠ W j)
    (hb0 : 0 < b i - b j) (hblt : b i - b j < ‖W i - W j‖ * Real.sqrt D)
    {u : E} (hu : ‖u‖ = 1) (horth : inner ℝ (W i - W j) u = 0) :
    ∃ x₁ x₂ : E,
      normRouterScore D eps W b j x₁ < normRouterScore D eps W b i x₁ ∧
      normRouterScore D eps W b j x₂ < normRouterScore D eps W b i x₂ ∧
      normRouterScore D eps W b i ((1 / 2 : ℝ) • x₁ + (1 / 2 : ℝ) • x₂) <
        normRouterScore D eps W b j ((1 / 2 : ℝ) • x₁ + (1 / 2 : ℝ) • x₂) := by
  have hA : 0 < ‖W i - W j‖ := norm_pos_iff.mpr (sub_ne_zero.mpr hw)
  have he : ‖‖W i - W j‖⁻¹ • (W i - W j)‖ = 1 := by
    rw [norm_smul, Real.norm_of_nonneg (inv_nonneg.mpr hA.le), inv_mul_cancel₀ hA.ne']
  have heu : inner ℝ (‖W i - W j‖⁻¹ • (W i - W j)) u = 0 := by
    rw [real_inner_smul_left, horth, mul_zero]
  obtain ⟨x₁, x₂, h1, h2, hmid⟩ :=
    prenorm_midpoint_flips_of_pos_bias hD heps hA hb0 hblt he hu heu
  rw [← normRouterScore_sub_eq_read D eps W b hw] at h1 h2 hmid
  exact ⟨x₁, x₂, by linarith, by linarith, by linarith⟩

theorem normTop1_two_experts_convex_iff {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (W : Fin 2 → E) (b : Fin 2 → ℝ) (hw : W 0 ≠ W 1)
    {u : E} (hu : ‖u‖ = 1) (horth : inner ℝ (W 0 - W 1) u = 0) :
    Convex ℝ (NormTopKRegion D eps W b ({0} : Finset (Fin 2))) ↔
      (b 0 - b 1 ≤ 0 ∨ ‖W 0 - W 1‖ * Real.sqrt D ≤ b 0 - b 1) := by
  have heq : NormTopKRegion D eps W b ({0} : Finset (Fin 2)) = NormPairRegion D eps W b 0 1 := by
    ext x; simp only [NormTopKRegion, NormPairRegion, Set.mem_setOf_eq, Finset.mem_singleton]
    constructor
    · intro h; exact h 0 rfl 1 (by decide)
    · intro h i hi j hj; subst hi; fin_cases j
      · exact absurd rfl hj
      · exact h
  rw [heq]; exact normRouter_pair_convex_iff hD heps W b hw hu horth

theorem normTopKRegion_not_convex_of_isolated_wall {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (W : ι → E) (b : ι → ℝ) (S : Finset ι)
    {i₀ j₀ : ι} (hi₀ : i₀ ∈ S) (hj₀ : j₀ ∉ S) (hw : W i₀ ≠ W j₀)
    (hb0 : 0 < b i₀ - b j₀) (hblt : b i₀ - b j₀ < ‖W i₀ - W j₀‖ * Real.sqrt D)
    {u : E} (hu : ‖u‖ = 1) (horth : inner ℝ (W i₀ - W j₀) u = 0)
    (hother : ∀ i ∈ S, ∀ j ∉ S, (i ≠ i₀ ∨ j ≠ j₀) →
      ‖W i - W j‖ * Real.sqrt D ≤ b i - b j ∧ (W i = W j → b j < b i)) :
    NormTopKRegion D eps W b S = NormPairRegion D eps W b i₀ j₀ ∧
      ¬ Convex ℝ (NormTopKRegion D eps W b S) := by
  have heq : NormTopKRegion D eps W b S = NormPairRegion D eps W b i₀ j₀ := by
    ext x; simp only [NormTopKRegion, NormPairRegion, Set.mem_setOf_eq]
    constructor
    · intro h; exact h i₀ hi₀ j₀ hj₀
    · intro h i hi j hj
      by_cases hpair : i = i₀ ∧ j = j₀
      · rcases hpair with ⟨rfl, rfl⟩; exact h
      · have hne : i ≠ i₀ ∨ j ≠ j₀ := by by_contra hcon; push Not at hcon; exact hpair hcon
        obtain ⟨hbig, hstr⟩ := hother i hi j hj hne
        have huniv := normPairRegion_eq_univ_of_large_bias hD heps W b hbig hstr
        have hmem : x ∈ NormPairRegion D eps W b i j := by rw [huniv]; trivial
        exact hmem
  refine ⟨heq, ?_⟩
  rw [heq, normRouter_pair_convex_iff hD heps W b hw hu horth]
  push Not; exact ⟨hb0, hblt⟩

end NormalizedMoERouter

/-! ## Section 6: Balanced Signature `(1+, 1-)` / `(k+, k-)` & Mandatory 2D `3 I₂ ≻ 0` Counterexample -/

section BalancedSignatureLaw

variable {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Symmetric even-bilinear operator `H_v(x) = (1/2) ∑ ⟨v, d_j⟩ (⟨w_j, x⟩ u_j + ⟨u_j, x⟩ w_j)`. -/
def bilinearOp (s : Finset J) (w u d : J → E) (v : E) : E →ₗ[ℝ] E :=
  ∑ j ∈ s, (inner ℝ v (d j) / 2) •
    ((innerSL ℝ (w j)).toLinearMap.smulRight (u j) +
      (innerSL ℝ (u j)).toLinearMap.smulRight (w j))

theorem bilinearOp_apply (s : Finset J) (w u d : J → E) (v x : E) :
    bilinearOp s w u d v x =
      ∑ j ∈ s, (inner ℝ v (d j) / 2) • (inner ℝ (w j) x • u j + inner ℝ (u j) x • w j) := by
  simp [bilinearOp, LinearMap.sum_apply, LinearMap.smul_apply, LinearMap.add_apply,
    LinearMap.smulRight_apply]

theorem bilinearOp_isSymmetric (s : Finset J) (w u d : J → E) (v : E) :
    (bilinearOp s w u d v).IsSymmetric := fun x y => by
  rw [bilinearOp_apply, bilinearOp_apply, sum_inner, inner_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_left, real_inner_smul_right, inner_add_left, inner_add_right,
    real_inner_smul_left, real_inner_smul_left, real_inner_smul_right, real_inner_smul_right,
    real_inner_comm (u j) x, real_inner_comm (w j) x]; ring

/-- Quadratic-form definiteness predicates on a subspace `W`. -/
def IsPosDefOn (H : E →ₗ[ℝ] E) (W : Submodule ℝ E) : Prop :=
  ∀ z ∈ W, z ≠ 0 → 0 < inner ℝ z (H z)

def IsNegDefOn (H : E →ₗ[ℝ] E) (W : Submodule ℝ E) : Prop :=
  ∀ z ∈ W, z ≠ 0 → inner ℝ z (H z) < 0

def IsIndefiniteOn (H : E →ₗ[ℝ] E) (W : Submodule ℝ E) : Prop :=
  (∃ z ∈ W, 0 < inner ℝ z (H z)) ∧ (∃ z ∈ W, inner ℝ z (H z) < 0)

/-- **Single-neuron `(1+, 1-)` balanced-signature law.** -/
theorem single_neuron_balanced_signature {w u d v : E}
    (hc : inner ℝ v d ≠ 0) (hnc : |inner ℝ w u| < ‖w‖ * ‖u‖) :
    let H := bilinearOp ({()} : Finset Unit) (fun _ => w) (fun _ => u) (fun _ => d) v
    let bp := ‖u‖ • w + ‖w‖ • u
    let bm := ‖u‖ • w - ‖w‖ • u
    let lp := (inner ℝ v d / 2) * (inner ℝ w u + ‖w‖ * ‖u‖)
    let lm := (inner ℝ v d / 2) * (inner ℝ w u - ‖w‖ * ‖u‖)
    bp ≠ 0 ∧ bm ≠ 0 ∧ inner ℝ bp bm = 0 ∧
      H bp = lp • bp ∧ H bm = lm • bm ∧ lp * lm < 0 ∧
      (∀ z : E, inner ℝ w z = 0 → inner ℝ u z = 0 → H z = 0) ∧
      IsIndefiniteOn H ⊤ := by
  intro H bp bm lp lm
  have hprod_pos : 0 < ‖w‖ * ‖u‖ := lt_of_le_of_lt (abs_nonneg _) hnc
  have hlt_plus : 0 < ‖w‖ * ‖u‖ + inner ℝ w u := by linarith [(abs_lt.mp hnc).1]
  have hlt_minus : 0 < ‖w‖ * ‖u‖ - inner ℝ w u := by linarith [(abs_lt.mp hnc).2]
  have hbp_sq : ‖bp‖ ^ 2 = 2 * (‖w‖ * ‖u‖) * (‖w‖ * ‖u‖ + inner ℝ w u) := by
    rw [← real_inner_self_eq_norm_sq]
    simp only [bp, inner_add_left, inner_add_right, real_inner_smul_left, real_inner_smul_right,
      real_inner_self_eq_norm_sq, real_inner_comm u w, norm_smul, Real.norm_eq_abs, mul_pow,
      sq_abs]; ring
  have hbm_sq : ‖bm‖ ^ 2 = 2 * (‖w‖ * ‖u‖) * (‖w‖ * ‖u‖ - inner ℝ w u) := by
    rw [← real_inner_self_eq_norm_sq]
    simp only [bm, inner_sub_left, inner_sub_right, real_inner_smul_left, real_inner_smul_right,
      real_inner_self_eq_norm_sq, real_inner_comm u w, norm_smul, Real.norm_eq_abs, mul_pow,
      sq_abs]; ring
  have hbp_ne : bp ≠ 0 := fun h0 => by
    rw [h0, norm_zero] at hbp_sq; nlinarith [mul_pos hprod_pos hlt_plus]
  have hbm_ne : bm ≠ 0 := fun h0 => by
    rw [h0, norm_zero] at hbm_sq; nlinarith [mul_pos hprod_pos hlt_minus]
  have horth : inner ℝ bp bm = 0 := by
    dsimp only [bp, bm]
    rw [inner_add_left, inner_sub_right, inner_sub_right]
    simp only [real_inner_smul_left, real_inner_smul_right, real_inner_self_eq_norm_sq,
      real_inner_comm u w, norm_smul, Real.norm_eq_abs, mul_pow, sq_abs]; ring
  have hH_apply : ∀ x : E, H x = (inner ℝ v d / 2) • (inner ℝ w x • u + inner ℝ u x • w) :=
    fun x => by simp [H, bilinearOp_apply]
  have hH_bp : H bp = lp • bp := by
    have hwbp : inner ℝ w bp = ‖w‖ * (inner ℝ w u + ‖w‖ * ‖u‖) := by
      simp only [bp, inner_add_right, real_inner_smul_right, real_inner_self_eq_norm_sq]; ring
    have hubp : inner ℝ u bp = ‖u‖ * (inner ℝ w u + ‖w‖ * ‖u‖) := by
      simp only [bp, inner_add_right, real_inner_smul_right, real_inner_comm u w,
        real_inner_self_eq_norm_sq]; ring
    rw [hH_apply, hwbp, hubp]; dsimp only [lp, bp]; module
  have hH_bm : H bm = lm • bm := by
    have hwbm : inner ℝ w bm = ‖w‖ * (‖w‖ * ‖u‖ - inner ℝ w u) := by
      simp only [bm, inner_sub_right, real_inner_smul_right, real_inner_self_eq_norm_sq]; ring
    have hubm : inner ℝ u bm = -(‖u‖ * (‖w‖ * ‖u‖ - inner ℝ w u)) := by
      simp only [bm, inner_sub_right, real_inner_smul_right, real_inner_comm u w,
        real_inner_self_eq_norm_sq]; ring
    rw [hH_apply, hwbm, hubm]; dsimp only [lm, bm]; module
  have hprod_neg : lp * lm < 0 := by
    have hsq : 0 < (inner ℝ v d / 2) ^ 2 := sq_pos_of_ne_zero (div_ne_zero hc two_ne_zero)
    have hdiff : (inner ℝ w u + ‖w‖ * ‖u‖) * (inner ℝ w u - ‖w‖ * ‖u‖) < 0 := by nlinarith
    have heq : lp * lm = (inner ℝ v d / 2) ^ 2 *
        ((inner ℝ w u + ‖w‖ * ‖u‖) * (inner ℝ w u - ‖w‖ * ‖u‖)) := by dsimp only [lp, lm]; ring
    rw [heq]; exact mul_neg_of_pos_of_neg hsq hdiff
  have hker : ∀ z : E, inner ℝ w z = 0 → inner ℝ u z = 0 → H z = 0 := fun z hzw hzu => by
    rw [hH_apply, hzw, hzu]; simp
  have hind : IsIndefiniteOn H ⊤ := by
    have hq_bp : inner ℝ bp (H bp) = lp * ‖bp‖ ^ 2 := by
      rw [hH_bp, real_inner_smul_right, real_inner_self_eq_norm_sq]
    have hq_bm : inner ℝ bm (H bm) = lm * ‖bm‖ ^ 2 := by
      rw [hH_bm, real_inner_smul_right, real_inner_self_eq_norm_sq]
    have hbp_pos : 0 < ‖bp‖ ^ 2 := sq_pos_of_pos (norm_pos_iff.mpr hbp_ne)
    have hbm_pos : 0 < ‖bm‖ ^ 2 := sq_pos_of_pos (norm_pos_iff.mpr hbm_ne)
    rcases lt_or_gt_of_ne hc with hc_neg | hc_pos
    · exact ⟨⟨bm, Submodule.mem_top, by
        rw [hq_bm]; exact mul_pos (mul_pos_of_neg_of_neg (by linarith) (by linarith)) hbm_pos⟩,
        ⟨bp, Submodule.mem_top, by
        rw [hq_bp]; exact mul_neg_of_neg_of_pos (mul_neg_of_neg_of_pos (by linarith) (by linarith)) hbp_pos⟩⟩
    · exact ⟨⟨bp, Submodule.mem_top, by
        rw [hq_bp]; exact mul_pos (mul_pos (by linarith) (by linarith)) hbp_pos⟩,
        ⟨bm, Submodule.mem_top, by
        rw [hq_bm]; exact mul_neg_of_neg_of_pos (mul_neg_of_pos_of_neg (by linarith) (by linarith)) hbm_pos⟩⟩
  exact ⟨hbp_ne, hbm_ne, horth, hH_bp, hH_bm, hprod_neg, hker, hind⟩

private lemma quad_diag_on_orth_eig_span {k : ℕ} (H : E →ₗ[ℝ] E) (b : Fin k → E) (μ : Fin k → ℝ)
    (hb_orth : ∀ i j, i ≠ j → inner ℝ (b i) (b j) = 0)
    (hb_eig : ∀ i, H (b i) = μ i • b i)
    {z : E} (hz : z ∈ Submodule.span ℝ (Set.range b)) :
    ∃ α : Fin k → ℝ, z = ∑ i : Fin k, α i • b i ∧
      inner ℝ z (H z) = ∑ i : Fin k, μ i * (α i) ^ 2 * ‖b i‖ ^ 2 := by
  rw [Submodule.mem_span_range_iff_exists_fun] at hz
  obtain ⟨α, rfl⟩ := hz
  refine ⟨α, rfl, ?_⟩
  rw [map_sum, sum_inner]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [real_inner_smul_left, inner_sum, Finset.sum_eq_single i]
  · rw [map_smul, hb_eig i, smul_comm, real_inner_smul_right, real_inner_smul_right,
      real_inner_self_eq_norm_sq]; ring
  · intro j _ hji
    rw [map_smul, hb_eig j, smul_comm, real_inner_smul_right, real_inner_smul_right,
      hb_orth i j hji.symm, mul_zero, mul_zero]
  · intro hi; exact absurd (Finset.mem_univ i) hi

/-- **Orthogonal `k`-neuron `(k+, k-)` balanced-signature law.** -/
theorem orthogonal_k_neuron_balanced_signature {k : ℕ}
    (w u d : Fin k → E) (v : E)
    (hc : ∀ i : Fin k, inner ℝ v (d i) ≠ 0)
    (hnc : ∀ i : Fin k, |inner ℝ (w i) (u i)| < ‖w i‖ * ‖u i‖)
    (horth : ∀ i j : Fin k, i ≠ j →
      inner ℝ (w i) (w j) = 0 ∧ inner ℝ (w i) (u j) = 0 ∧
      inner ℝ (u i) (w j) = 0 ∧ inner ℝ (u i) (u j) = 0) :
    let H := bilinearOp (Finset.univ : Finset (Fin k)) w u d v
    ∃ (p q : Fin k → E) (μp μq : Fin k → ℝ),
      (∀ i, p i ≠ 0 ∧ q i ≠ 0) ∧
      (∀ i j, i ≠ j → inner ℝ (p i) (p j) = 0 ∧ inner ℝ (q i) (q j) = 0) ∧
      (∀ i j, inner ℝ (p i) (q j) = 0) ∧
      (∀ i, 0 < μp i ∧ H (p i) = μp i • p i ∧ 0 < inner ℝ (p i) (H (p i))) ∧
      (∀ i, μq i < 0 ∧ H (q i) = μq i • q i ∧ inner ℝ (q i) (H (q i)) < 0) ∧
      LinearIndependent ℝ p ∧ LinearIndependent ℝ q ∧
      Module.finrank ℝ (Submodule.span ℝ (Set.range p)) = k ∧
      Module.finrank ℝ (Submodule.span ℝ (Set.range q)) = k ∧
      IsPosDefOn H (Submodule.span ℝ (Set.range p)) ∧
      IsNegDefOn H (Submodule.span ℝ (Set.range q)) := by
  intro H
  let bp : Fin k → E := fun i => ‖u i‖ • w i + ‖w i‖ • u i
  let bm : Fin k → E := fun i => ‖u i‖ • w i - ‖w i‖ • u i
  let lp : Fin k → ℝ := fun i => (inner ℝ v (d i) / 2) * (inner ℝ (w i) (u i) + ‖w i‖ * ‖u i‖)
  let lm : Fin k → ℝ := fun i => (inner ℝ v (d i) / 2) * (inner ℝ (w i) (u i) - ‖w i‖ * ‖u i‖)
  let p : Fin k → E := fun i => if 0 < inner ℝ v (d i) then bp i else bm i
  let q : Fin k → E := fun i => if 0 < inner ℝ v (d i) then bm i else bp i
  let μp : Fin k → ℝ := fun i => if 0 < inner ℝ v (d i) then lp i else lm i
  let μq : Fin k → ℝ := fun i => if 0 < inner ℝ v (d i) then lm i else lp i
  have hsingle := fun i => single_neuron_balanced_signature (hc i) (hnc i)
  have hcross_zero : ∀ i j : Fin k, i ≠ j →
      inner ℝ (w j) (bp i) = 0 ∧ inner ℝ (u j) (bp i) = 0 ∧
      inner ℝ (w j) (bm i) = 0 ∧ inner ℝ (u j) (bm i) = 0 := fun i j hij => by
    have ho := horth j i hij.symm
    refine ⟨?_, ?_, ?_, ?_⟩ <;> simp only [bp, bm, inner_add_right, inner_sub_right,
      real_inner_smul_right, ho.1, ho.2.1, ho.2.2.1, ho.2.2.2, mul_zero, add_zero, sub_zero]
  have hH_bp : ∀ i : Fin k, H (bp i) = lp i • bp i := fun i => by
    rw [show H = bilinearOp Finset.univ w u d v from rfl, bilinearOp_apply, Finset.sum_eq_single i]
    · simpa [bp, lp, bilinearOp_apply] using (hsingle i).2.2.2.1
    · intro j _ hji; have hcr := hcross_zero i j hji.symm; rw [hcr.1, hcr.2.1]; simp
    · intro hi; exact absurd (Finset.mem_univ i) hi
  have hH_bm : ∀ i : Fin k, H (bm i) = lm i • bm i := fun i => by
    rw [show H = bilinearOp Finset.univ w u d v from rfl, bilinearOp_apply, Finset.sum_eq_single i]
    · simpa [bm, lm, bilinearOp_apply] using (hsingle i).2.2.2.2.1
    · intro j _ hji; have hcr := hcross_zero i j hji.symm; rw [hcr.2.2.1, hcr.2.2.2]; simp
    · intro hi; exact absurd (Finset.mem_univ i) hi
  have hne_pq : ∀ i, p i ≠ 0 ∧ q i ≠ 0 := fun i => by
    dsimp only [p, q]; split_ifs
    · exact ⟨(hsingle i).1, (hsingle i).2.1⟩
    · exact ⟨(hsingle i).2.1, (hsingle i).1⟩
  have hplane_orth : ∀ i j : Fin k, i ≠ j →
      inner ℝ (bp i) (bp j) = 0 ∧ inner ℝ (bp i) (bm j) = 0 ∧
      inner ℝ (bm i) (bp j) = 0 ∧ inner ℝ (bm i) (bm j) = 0 := fun i j hij => by
    have ho := horth i j hij
    refine ⟨?_, ?_, ?_, ?_⟩ <;> simp only [bp, bm, inner_add_left, inner_sub_left, inner_add_right,
      inner_sub_right, real_inner_smul_left, real_inner_smul_right, ho.1, ho.2.1, ho.2.2.1,
      ho.2.2.2, mul_zero, add_zero, sub_zero]
  have horth_pq_same : ∀ i j, i ≠ j → inner ℝ (p i) (p j) = 0 ∧ inner ℝ (q i) (q j) = 0 :=
    fun i j hij => by
      have hp := hplane_orth i j hij; dsimp only [p, q]; split_ifs <;> exact ⟨by tauto, by tauto⟩
  have horth_p_q : ∀ i j, inner ℝ (p i) (q j) = 0 := fun i j => by
    by_cases hij : i = j
    · subst hij; dsimp only [p, q]; split_ifs
      · exact (hsingle i).2.2.1
      · rw [real_inner_comm]; exact (hsingle i).2.2.1
    · have hp := hplane_orth i j hij; dsimp only [p, q]; split_ifs <;> tauto
  have heig_p : ∀ i, 0 < μp i ∧ H (p i) = μp i • p i ∧ 0 < inner ℝ (p i) (H (p i)) := fun i => by
    have ⟨hlo, hhi⟩ := abs_lt.mp (hnc i)
    have hmu : 0 < μp i := by
      dsimp only [μp, lp, lm]; split_ifs with hpos
      · nlinarith
      · have hneg : inner ℝ v (d i) < 0 := lt_of_le_of_ne (not_lt.mp hpos) (hc i); nlinarith
    have hHp : H (p i) = μp i • p i := by dsimp only [p, μp]; split_ifs <;> [exact hH_bp i; exact hH_bm i]
    refine ⟨hmu, hHp, ?_⟩
    rw [hHp, real_inner_smul_right, real_inner_self_eq_norm_sq]
    exact mul_pos hmu (sq_pos_of_pos (norm_pos_iff.mpr (hne_pq i).1))
  have heig_q : ∀ i, μq i < 0 ∧ H (q i) = μq i • q i ∧ inner ℝ (q i) (H (q i)) < 0 := fun i => by
    have ⟨hlo, hhi⟩ := abs_lt.mp (hnc i)
    have hmu : μq i < 0 := by
      dsimp only [μq, lp, lm]; split_ifs with hpos
      · nlinarith
      · have hneg : inner ℝ v (d i) < 0 := lt_of_le_of_ne (not_lt.mp hpos) (hc i); nlinarith
    have hHq : H (q i) = μq i • q i := by dsimp only [q, μq]; split_ifs <;> [exact hH_bm i; exact hH_bp i]
    refine ⟨hmu, hHq, ?_⟩
    rw [hHq, real_inner_smul_right, real_inner_self_eq_norm_sq]
    exact mul_neg_of_neg_of_pos hmu (sq_pos_of_pos (norm_pos_iff.mpr (hne_pq i).2))
  have hposdef : IsPosDefOn H (Submodule.span ℝ (Set.range p)) := fun z hz hzne => by
    obtain ⟨α, rfl, hq⟩ := quad_diag_on_orth_eig_span H p μp
      (fun i j hij => (horth_pq_same i j hij).1) (fun i => (heig_p i).2.1) hz
    rw [hq]
    obtain ⟨i₀, hi₀⟩ : ∃ i, α i ≠ 0 := by
      by_contra h; push Not at h
      exact hzne (Finset.sum_eq_zero fun i _ => by rw [h i, zero_smul])
    exact Finset.sum_pos'
      (fun i _ => mul_nonneg (mul_nonneg (heig_p i).1.le (sq_nonneg _)) (sq_nonneg _))
      ⟨i₀, Finset.mem_univ i₀, mul_pos (mul_pos (heig_p i₀).1 (sq_pos_of_ne_zero hi₀))
        (sq_pos_of_pos (norm_pos_iff.mpr (hne_pq i₀).1))⟩
  have hnegdef : IsNegDefOn H (Submodule.span ℝ (Set.range q)) := fun z hz hzne => by
    obtain ⟨α, rfl, hq⟩ := quad_diag_on_orth_eig_span H q μq
      (fun i j hij => (horth_pq_same i j hij).2) (fun i => (heig_q i).2.1) hz
    rw [hq]
    obtain ⟨i₀, hi₀⟩ : ∃ i, α i ≠ 0 := by
      by_contra h; push Not at h
      exact hzne (Finset.sum_eq_zero fun i _ => by rw [h i, zero_smul])
    have hneg : 0 < ∑ i : Fin k, -(μq i * (α i) ^ 2 * ‖q i‖ ^ 2) :=
      Finset.sum_pos'
        (fun i _ => neg_nonneg.mpr <|
          mul_nonpos_of_nonpos_of_nonneg (mul_nonpos_of_nonpos_of_nonneg (heig_q i).1.le (sq_nonneg _))
            (sq_nonneg _))
        ⟨i₀, Finset.mem_univ i₀, neg_pos.mpr <|
          mul_neg_of_neg_of_pos (mul_neg_of_neg_of_pos (heig_q i₀).1 (sq_pos_of_ne_zero hi₀))
            (sq_pos_of_pos (norm_pos_iff.mpr (hne_pq i₀).2))⟩
    rw [Finset.sum_neg_distrib] at hneg; linarith
  have hli_p : LinearIndependent ℝ p :=
    linearIndependent_of_ne_zero_of_inner_eq_zero (fun i => (hne_pq i).1)
      (fun i j hij => (horth_pq_same i j hij).1)
  have hli_q : LinearIndependent ℝ q :=
    linearIndependent_of_ne_zero_of_inner_eq_zero (fun i => (hne_pq i).2)
      (fun i j hij => (horth_pq_same i j hij).2)
  exact ⟨p, q, μp, μq, hne_pq, horth_pq_same, horth_p_q, heig_p, heig_q,
    hli_p, hli_q, by rw [finrank_span_eq_card hli_p, Fintype.card_fin],
    by rw [finrank_span_eq_card hli_q, Fintype.card_fin], hposdef, hnegdef⟩

/-- **Mandatory Counterexample (`3 I₂ ≻ 0`):** Dropping pairwise 2-plane orthogonality (`horth`)
destroys indefiniteness! In `ℝ²`, the two non-collinear `(1+, 1-)` neurons
`(w₀, u₀) = ((2, 1), (2, -1))` and `(w₁, u₁) = ((1, 2), (-1, 2))` with `⟨v, d_j⟩ = 1` each have
strict Cauchy–Schwarz gap `3 < 5` (hence individual `(1+, 1-)` signature), yet their sum equals
`H_v = 3 • LinearMap.id` (`3 I₂ ≻ 0`), which is strictly positive definite with an empty nonzero
null cone. -/
theorem two_noncollinear_neurons_posDef_three_id_counterexample :
    ∃ (w u d : Fin 2 → EuclideanSpace ℝ (Fin 2)) (v : EuclideanSpace ℝ (Fin 2)),
      (∀ i : Fin 2, inner ℝ v (d i) = 1) ∧
      (∀ i : Fin 2, |inner ℝ (w i) (u i)| < ‖w i‖ * ‖u i‖) ∧
      bilinearOp (Finset.univ : Finset (Fin 2)) w u d v = (3 : ℝ) • LinearMap.id ∧
      (∀ x : EuclideanSpace ℝ (Fin 2),
        inner ℝ x (bilinearOp (Finset.univ : Finset (Fin 2)) w u d v x) = 3 * ‖x‖ ^ 2) ∧
      IsPosDefOn (bilinearOp (Finset.univ : Finset (Fin 2)) w u d v) ⊤ ∧
      ¬ IsIndefiniteOn (bilinearOp (Finset.univ : Finset (Fin 2)) w u d v) ⊤ ∧
      (∀ x : EuclideanSpace ℝ (Fin 2), x ≠ 0 →
        inner ℝ x (bilinearOp (Finset.univ : Finset (Fin 2)) w u d v x) ≠ 0) := by
  let w : Fin 2 → EuclideanSpace ℝ (Fin 2) :=
    ![WithLp.toLp 2 ![2, 1], WithLp.toLp 2 ![1, 2]]
  let u : Fin 2 → EuclideanSpace ℝ (Fin 2) :=
    ![WithLp.toLp 2 ![2, -1], WithLp.toLp 2 ![-1, 2]]
  let v : EuclideanSpace ℝ (Fin 2) := WithLp.toLp 2 ![1, 0]
  let d : Fin 2 → EuclideanSpace ℝ (Fin 2) := fun _ => v
  have hvd : ∀ i : Fin 2, inner ℝ v (d i) = 1 := fun _ => by
    rw [EuclideanSpace.inner_eq_star_dotProduct]
    simp [v, d, dotProduct, Fin.sum_univ_two]
  have hnc : ∀ i : Fin 2, |inner ℝ (w i) (u i)| < ‖w i‖ * ‖u i‖ := fun i => by
    have h5 : ∀ a b : ℝ, a ^ 2 + b ^ 2 = 5 → ‖(WithLp.toLp 2 ![a, b] : EuclideanSpace ℝ (Fin 2))‖ = Real.sqrt 5 :=
      fun a b hab => by
        have hsq : ‖(WithLp.toLp 2 ![a, b] : EuclideanSpace ℝ (Fin 2))‖ ^ 2 = 5 := by
          rw [EuclideanSpace.norm_sq_eq]; simp [Fin.sum_univ_two]; linarith
        rw [← Real.sqrt_sq (norm_nonneg _), hsq]
    fin_cases i
    · change |inner ℝ (w 0) (u 0)| < ‖w 0‖ * ‖u 0‖
      have hin : inner ℝ (w 0) (u 0) = 3 := by
        simp [w, u, EuclideanSpace.inner_eq_star_dotProduct, dotProduct, Fin.sum_univ_two]; norm_num
      have hnw : ‖w 0‖ = Real.sqrt 5 := h5 2 1 (by norm_num)
      have hnu : ‖u 0‖ = Real.sqrt 5 := h5 2 (-1) (by norm_num)
      rw [hin, hnw, hnu, Real.mul_self_sqrt (by norm_num)]; norm_num
    · change |inner ℝ (w 1) (u 1)| < ‖w 1‖ * ‖u 1‖
      have hin : inner ℝ (w 1) (u 1) = 3 := by
        simp [w, u, EuclideanSpace.inner_eq_star_dotProduct, dotProduct, Fin.sum_univ_two]; norm_num
      have hnw : ‖w 1‖ = Real.sqrt 5 := h5 1 2 (by norm_num)
      have hnu : ‖u 1‖ = Real.sqrt 5 := h5 (-1) 2 (by norm_num)
      rw [hin, hnw, hnu, Real.mul_self_sqrt (by norm_num)]; norm_num
  have hOp : bilinearOp (Finset.univ : Finset (Fin 2)) w u d v = (3 : ℝ) • LinearMap.id := by
    ext x k
    rw [bilinearOp_apply]
    simp only [Fin.sum_univ_two, hvd, LinearMap.smul_apply, LinearMap.id_apply,
      EuclideanSpace.inner_eq_star_dotProduct, dotProduct, star_trivial, PiLp.add_apply,
      PiLp.smul_apply, smul_eq_mul]
    fin_cases k <;> simp [w, u] <;> ring
  have hquad : ∀ x : EuclideanSpace ℝ (Fin 2),
      inner ℝ x (bilinearOp (Finset.univ : Finset (Fin 2)) w u d v x) = 3 * ‖x‖ ^ 2 := fun x => by
    rw [hOp, LinearMap.smul_apply, LinearMap.id_apply, real_inner_smul_right,
      real_inner_self_eq_norm_sq]
  have hposdef : IsPosDefOn (bilinearOp (Finset.univ : Finset (Fin 2)) w u d v) ⊤ := fun x _ hx => by
    rw [hquad x]; exact mul_pos (by norm_num) (sq_pos_of_pos (norm_pos_iff.mpr hx))
  have hnotind : ¬ IsIndefiniteOn (bilinearOp (Finset.univ : Finset (Fin 2)) w u d v) ⊤ := by
    rintro ⟨_, ⟨x, _, hneg⟩⟩
    rw [hquad x] at hneg
    nlinarith [sq_nonneg ‖x‖]
  have hnonull : ∀ x : EuclideanSpace ℝ (Fin 2), x ≠ 0 →
      inner ℝ x (bilinearOp (Finset.univ : Finset (Fin 2)) w u d v x) ≠ 0 := fun x hx =>
    (hposdef x Submodule.mem_top hx).ne'
  exact ⟨w, u, d, v, hvd, hnc, hOp, hquad, hposdef, hnotind, hnonull⟩

end BalancedSignatureLaw

/-! ## Section 7: LayerNorm vs. RMSNorm Dynamical Quotient Split & Residual Invertibility Dichotomy -/

section LayerNormVsRMSNormQuotientSplit

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Orthogonal centering projection `C_h(v) = v - ⟪h, v⟫ • h` off unit mean direction `h`. -/
def centerProj (h : E) : E →ₗ[ℝ] E where
  toFun v := v - (inner ℝ h v) • h
  map_add' x y := by rw [inner_add_right, add_smul]; abel
  map_smul' r x := by simp only [RingHom.id_apply, real_inner_smul_right, smul_sub, mul_smul]

@[simp] theorem centerProj_apply (h v : E) :
    centerProj h v = v - (inner ℝ h v) • h := rfl

theorem centerProj_inner_self_zero (h v : E) (hh : ‖h‖ = 1) :
    inner ℝ h (centerProj h v) = 0 := by
  simp only [centerProj_apply, inner_sub_right, real_inner_smul_right, real_inner_self_eq_norm_sq,
    hh, one_pow, mul_one, sub_self]

theorem centerProj_add_mean_eq (h v : E) : (inner ℝ h v) • h + centerProj h v = v := by
  simp only [centerProj_apply]; abel

theorem centerProj_self (h : E) (hh : ‖h‖ = 1) : centerProj h h = 0 := by
  simp only [centerProj_apply, real_inner_self_eq_norm_sq, hh, one_pow, one_smul, sub_self]

theorem centerProj_smul_self (h : E) (hh : ‖h‖ = 1) (α : ℝ) : centerProj h (α • h) = 0 := by
  rw [map_smul, centerProj_self h hh, smul_zero]

theorem centerProj_add_smul_self (h x : E) (hh : ‖h‖ = 1) (α : ℝ) :
    centerProj h (x + α • h) = centerProj h x := by
  rw [map_add, centerProj_smul_self h hh α, add_zero]

theorem centerProj_eq_self_of_inner_zero (h v : E) (hv : inner ℝ h v = 0) :
    centerProj h v = v := by
  simp [centerProj_apply, hv]

theorem centerProj_idempotent (h : E) (hh : ‖h‖ = 1) :
    (centerProj h).comp (centerProj h) = centerProj h := by
  ext v; simp only [LinearMap.comp_apply]
  exact centerProj_eq_self_of_inner_zero h (centerProj h v) (centerProj_inner_self_zero h v hh)

theorem centerProj_eq_iff_exists_shift (h x y : E) (hh : ‖h‖ = 1) :
    centerProj h x = centerProj h y ↔ ∃ α : ℝ, y = x + α • h := by
  constructor
  · intro hxy
    have hsub : centerProj h (y - x) = 0 := by rw [map_sub, hxy, sub_self]
    exact ⟨inner ℝ h (y - x), eq_add_of_sub_eq' (sub_eq_zero.mp hsub)⟩
  · rintro ⟨α, rfl⟩; exact (centerProj_add_smul_self h x hh α).symm

/-- Centered hyperplane `h⊥ = (span{h})ᗮ`. -/
abbrev CenteredSubspace (h : E) : Submodule ℝ E :=
  (Submodule.span ℝ ({h} : Set E))ᗮ

theorem mem_centeredSubspace_iff (h v : E) : v ∈ CenteredSubspace h ↔ inner ℝ h v = 0 := by
  rw [Submodule.mem_orthogonal]
  constructor
  · intro hv; exact hv h (Submodule.subset_span (Set.mem_singleton h))
  · intro hv u hu; rcases Submodule.mem_span_singleton.mp hu with ⟨r, rfl⟩
    rw [real_inner_smul_left, hv, mul_zero]

theorem centerProj_mem_centeredSubspace (h v : E) (hh : ‖h‖ = 1) :
    centerProj h v ∈ CenteredSubspace h :=
  (mem_centeredSubspace_iff h (centerProj h v)).mpr (centerProj_inner_self_zero h v hh)

def centerProjToSubspace (h : E) (hh : ‖h‖ = 1) : E →ₗ[ℝ] CenteredSubspace h where
  toFun v := ⟨centerProj h v, centerProj_mem_centeredSubspace h v hh⟩
  map_add' x y := Subtype.ext (map_add (centerProj h) x y)
  map_smul' r x := Subtype.ext (map_smul (centerProj h) r x)

/-- Mean-centered LayerNorm normalized read. -/
def layerNormRead (D eps A b : ℝ) (h e x : E) : ℝ :=
  normRead D eps A b e (centerProj h x)

/-- Additive-write future equivalence (Nerode congruence) for a threshold readout `obs : E → Prop`:
two residual states `x, y` are future-equivalent iff every future additive write `δ : E` produces
the exact same observation `obs (x + δ) ↔ obs (y + δ)`. -/
def FutureEquivalent (obs : E → Prop) (x y : E) : Prop :=
  ∀ δ : E, obs (x + δ) ↔ obs (y + δ)

def FutureSeparated (obs : E → Prop) : Prop :=
  ∀ x y : E, FutureEquivalent obs x y → x = y

def futureSetoid (obs : E → Prop) : Setoid E where
  r := FutureEquivalent obs
  iseqv :=
    ⟨fun _ _ => Iff.rfl, fun h δ => (h δ).symm, fun h1 h2 δ => (h1 δ).trans (h2 δ)⟩

/-- Minimal realized quotient (crystal state space) of an additive-write readout system. -/
abbrev StateQuotient (obs : E → Prop) := Quotient (futureSetoid obs)

/-- RMSNorm threshold observation predicate `c < normRead D eps A b e x`. -/
def rmsObs (D eps A b c : ℝ) (e : E) (x : E) : Prop :=
  c < normRead D eps A b e x

/-- LayerNorm threshold observation predicate `c < layerNormRead D eps A b h e x`. -/
def layerNormObs (D eps A b c : ℝ) (h e : E) (x : E) : Prop :=
  c < layerNormRead D eps A b h e x

/-! ### Hyperboloid Boundary Algebra & Exact 1-Step Separation -/

private def hypKappa (D A b c : ℝ) : ℝ := A ^ 2 * D / (c - b) ^ 2 - 1

private def critRadius (D eps A b c s : ℝ) : ℝ :=
  Real.sqrt ((D * eps + s ^ 2) / hypKappa D A b c)

private def critThreshold (D eps A b c s : ℝ) : ℝ :=
  if b < c then critRadius D eps A b c s else -critRadius D eps A b c s

private theorem hypKappa_pos {D A b c : ℝ} (hD : 0 < D)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D) : 0 < hypKappa D A b c := by
  have hsq_pos : 0 < (c - b) ^ 2 := sq_pos_of_ne_zero (abs_pos.mp hgap)
  have hsq_lt : (c - b) ^ 2 < A ^ 2 * D := by
    have h1 : |c - b| ^ 2 < (A * Real.sqrt D) ^ 2 :=
      sq_lt_sq' (by linarith [abs_nonneg (c - b)]) hact
    rwa [sq_abs, mul_pow, Real.sq_sqrt hD.le] at h1
  unfold hypKappa; rwa [sub_pos, one_lt_div hsq_pos]

private theorem critThreshold_inj_nonneg {D eps A b c s₁ s₂ : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D)
    (hs₁ : 0 ≤ s₁) (hs₂ : 0 ≤ s₂)
    (heq : critThreshold D eps A b c s₁ = critThreshold D eps A b c s₂) : s₁ = s₂ := by
  have hk := hypKappa_pos hD hgap hact
  have hrad : critRadius D eps A b c s₁ = critRadius D eps A b c s₂ := by
    unfold critThreshold at heq; split_ifs at heq <;> linarith
  have hmono : ∀ u v : ℝ, 0 ≤ u → u < v → critRadius D eps A b c u < critRadius D eps A b c v :=
    fun u v hu huv => Real.sqrt_lt_sqrt (div_nonneg (by nlinarith [mul_pos hD heps, sq_nonneg u]) hk.le)
      (div_lt_div_of_pos_right (by nlinarith) hk)
  by_contra hne
  rcases lt_or_gt_of_ne hne with hlt | hgt
  · exact (hmono s₁ s₂ hs₁ hlt).ne hrad
  · exact (hmono s₂ s₁ hs₂ hgt).ne' hrad

private theorem normRead_gt_iff_critThreshold {D eps A b c : ℝ} {e x : E}
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A) (he : ‖e‖ = 1)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D) :
    c < normRead D eps A b e x ↔
      critThreshold D eps A b c ‖x - (inner ℝ e x) • e‖ < inner ℝ e x := by
  set t := inner ℝ e x
  set s := ‖x - t • e‖
  have hnorm_sq : ‖x‖ ^ 2 = t ^ 2 + s ^ 2 := by
    have horth : inner ℝ e (x - t • e) = 0 := centerProj_inner_self_zero e x he
    have hsplit : x = t • e + (x - t • e) := by abel
    conv_lhs => rw [hsplit]
    rw [norm_add_sq_real, norm_smul, Real.norm_eq_abs, he, mul_one, sq_abs,
      real_inner_smul_left, horth]; ring
  have hscale_pos : 0 < Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) := Real.sqrt_pos.mpr (by positivity)
  have hscale_sq : (Real.sqrt (eps + (t ^ 2 + s ^ 2) / D)) ^ 2 = eps + (t ^ 2 + s ^ 2) / D :=
    Real.sq_sqrt (by positivity)
  have hk := hypKappa_pos hD hgap hact
  have hcr_pos : 0 < critRadius D eps A b c s := Real.sqrt_pos.mpr (div_pos (by positivity) hk)
  have hcr_sq : (critRadius D eps A b c s) ^ 2 = (D * eps + s ^ 2) / hypKappa D A b c :=
    Real.sq_sqrt (div_nonneg (by positivity) hk.le)
  have hcb_ne : c - b ≠ 0 := abs_pos.mp hgap
  have hfac_pos : 0 < (c - b) ^ 2 / D := div_pos (sq_pos_of_ne_zero hcb_ne) hD
  have hident : (A * t) ^ 2 - (c - b) ^ 2 * (eps + (t ^ 2 + s ^ 2) / D) =
      ((c - b) ^ 2 / D) * (hypKappa D A b c * t ^ 2 - (D * eps + s ^ 2)) := by
    have hD_ne : D ≠ 0 := hD.ne'; unfold hypKappa; field_simp; ring
  have hquad_equiv : (c - b) ^ 2 * (eps + (t ^ 2 + s ^ 2) / D) < (A * t) ^ 2 ↔
      (D * eps + s ^ 2) / hypKappa D A b c < t ^ 2 := by
    rw [div_lt_iff₀ hk]; constructor <;> intro h <;> nlinarith only [hident, hfac_pos, h]
  have hquad_rev : (A * t) ^ 2 < (c - b) ^ 2 * (eps + (t ^ 2 + s ^ 2) / D) ↔
      t ^ 2 < (D * eps + s ^ 2) / hypKappa D A b c := by
    rw [lt_div_iff₀ hk]; constructor <;> intro h <;> nlinarith only [hident, hfac_pos, h]
  have hstep : c < normRead D eps A b e x ↔
      (c - b) * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) < A * t := by
    unfold normRead normScale; rw [hnorm_sq, ← sub_lt_iff_lt_add', lt_div_iff₀ hscale_pos]
  rw [hstep]; unfold critThreshold
  by_cases hbc : b < c
  · rw [if_pos hbc]
    have hL_pos : 0 < (c - b) * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) :=
      mul_pos (sub_pos.mpr hbc) hscale_pos
    constructor
    · intro hlt
      have ht_pos : 0 < t := (mul_pos_iff_of_pos_left hA).mp (lt_trans hL_pos hlt)
      have hsq : ((c - b) * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D)) ^ 2 < (A * t) ^ 2 :=
        sq_lt_sq' (by linarith) hlt
      rw [mul_pow, hscale_sq] at hsq
      have ht2 : (critRadius D eps A b c s) ^ 2 < t ^ 2 := hcr_sq ▸ hquad_equiv.mp hsq
      nlinarith only [ht2, ht_pos, hcr_pos, sq_nonneg (t - critRadius D eps A b c s)]
    · intro hlt
      have ht_pos : 0 < t := lt_trans hcr_pos hlt
      have hsq := hquad_equiv.mpr (hcr_sq ▸ sq_lt_sq' (by linarith) hlt)
      rw [← hscale_sq, ← mul_pow] at hsq
      have hAt_pos : 0 < A * t := mul_pos hA ht_pos
      nlinarith only [hsq, hAt_pos, hL_pos,
        sq_nonneg (A * t - (c - b) * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D))]
  · rw [if_neg hbc]
    have hcb : c < b := lt_of_le_of_ne (not_lt.mp hbc) fun h => hcb_ne (sub_eq_zero.mpr h)
    have hR_pos : 0 < (b - c) * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) :=
      mul_pos (sub_pos.mpr hcb) hscale_pos
    have hrew : (c - b) * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) < A * t ↔
        -(A * t) < (b - c) * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) := by
      constructor <;> intro h <;> linarith
    rw [hrew]
    by_cases ht : 0 ≤ t
    · exact ⟨fun _ => by linarith, fun _ => by nlinarith only [hR_pos, mul_nonneg hA.le ht]⟩
    · push Not at ht
      have hAu_pos : 0 < -(A * t) := by nlinarith only [hA, ht]
      have hRsq : ((b - c) * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D)) ^ 2 =
          (c - b) ^ 2 * (eps + (t ^ 2 + s ^ 2) / D) := by rw [mul_pow, hscale_sq]; ring
      constructor
      · intro hlt
        have hsq : (-(A * t)) ^ 2 < ((b - c) * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D)) ^ 2 :=
          sq_lt_sq' (by linarith) hlt
        rw [neg_sq, hRsq] at hsq
        have ht2 : t ^ 2 < (critRadius D eps A b c s) ^ 2 := hcr_sq ▸ hquad_rev.mp hsq
        nlinarith only [ht2, ht, hcr_pos, sq_nonneg (t + critRadius D eps A b c s)]
      · intro hlt
        have ht2 : t ^ 2 < (D * eps + s ^ 2) / hypKappa D A b c := by
          rw [← hcr_sq]
          simpa using sq_lt_sq' (by linarith : -(critRadius D eps A b c s) < -t) (by linarith)
        have hsq' : (-(A * t)) ^ 2 < ((b - c) * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D)) ^ 2 := by
          rw [neg_sq, hRsq]; exact hquad_rev.mpr ht2
        nlinarith only [hsq', hR_pos, hAu_pos,
          sq_nonneg ((b - c) * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) - -(A * t))]

private theorem abs_normRead_sub_bias_lt {D eps A b : ℝ} {e x : E}
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A) (he : ‖e‖ = 1) :
    |normRead D eps A b e x - b| < A * Real.sqrt D := by
  have hrad_pos : 0 < eps + ‖x‖ ^ 2 / D := by positivity
  have hscale_pos : 0 < Real.sqrt (eps + ‖x‖ ^ 2 / D) := Real.sqrt_pos.mpr hrad_pos
  have hcs : |inner ℝ e x| ≤ ‖x‖ := by simpa [he] using abs_real_inner_le_norm e x
  have hsq : (inner ℝ e x) ^ 2 < D * (eps + ‖x‖ ^ 2 / D) := by
    have hcs2 : (inner ℝ e x) ^ 2 ≤ ‖x‖ ^ 2 := by
      rw [← sq_abs]; exact sq_le_sq' (by linarith [abs_nonneg (inner ℝ e x), norm_nonneg x]) hcs
    have hD_ne : D ≠ 0 := hD.ne'
    have hmul : D * (eps + ‖x‖ ^ 2 / D) = D * eps + ‖x‖ ^ 2 := by field_simp
    linarith [mul_pos hD heps]
  have habs_lt : |inner ℝ e x| < Real.sqrt D * Real.sqrt (eps + ‖x‖ ^ 2 / D) := by
    have hprod : (Real.sqrt D * Real.sqrt (eps + ‖x‖ ^ 2 / D)) ^ 2 = D * (eps + ‖x‖ ^ 2 / D) := by
      rw [mul_pow, Real.sq_sqrt hD.le, Real.sq_sqrt hrad_pos.le]
    nlinarith [sq_nonneg (Real.sqrt D * Real.sqrt (eps + ‖x‖ ^ 2 / D) - |inner ℝ e x|),
      abs_nonneg (inner ℝ e x), mul_pos (Real.sqrt_pos.mpr hD) hscale_pos,
      show |inner ℝ e x| ^ 2 < (Real.sqrt D * Real.sqrt (eps + ‖x‖ ^ 2 / D)) ^ 2 by
        rw [sq_abs, hprod]; exact hsq]
  unfold normRead normScale
  rw [add_sub_cancel_left, abs_div, abs_mul, abs_of_pos hA, abs_of_pos hscale_pos,
    div_lt_iff₀ hscale_pos]
  linarith [mul_lt_mul_of_pos_left habs_lt hA]

private theorem active_rms_exists_separating_write {D eps A b c : ℝ} {e x y : E}
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A) (he : ‖e‖ = 1)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D) (hne : x ≠ y) :
    ∃ δ : E, ¬ (rmsObs D eps A b c e (x + δ) ↔ rmsObs D eps A b c e (y + δ)) := by
  have hsep_left : ∀ u v : E,
      critThreshold D eps A b c 0 ≠
        critThreshold D eps A b c ‖(v - u) - (inner ℝ e (v - u)) • e‖ - inner ℝ e (v - u) →
      ∃ δ : E, ¬ (rmsObs D eps A b c e (u + δ) ↔ rmsObs D eps A b c e (v + δ)) := fun u v hne_c => by
    let w := v - u
    let a := inner ℝ e w
    let wp := w - a • e
    let t := (critThreshold D eps A b c 0 + (critThreshold D eps A b c ‖wp‖ - a)) / 2
    refine ⟨t • e - u, fun hiff => ?_⟩
    unfold rmsObs at hiff
    rw [normRead_gt_iff_critThreshold hD heps hA he hgap hact,
      normRead_gt_iff_critThreshold hD heps hA he hgap hact] at hiff
    have hu_eq : u + (t • e - u) = t • e := by abel
    have hv_eq : v + (t • e - u) = (t + a) • e + wp := by
      have h1 : v + (t • e - u) = t • e + w := by dsimp [w]; abel
      have h2 : a • e + wp = w := centerProj_add_mean_eq e w
      rw [h1, ← h2, add_smul]; abel
    have hdot_u : inner ℝ e (t • e) = t := by
      rw [real_inner_smul_right, real_inner_self_eq_norm_sq, he]; ring
    have hperp_u : t • e - (inner ℝ e (t • e)) • e = 0 := by rw [hdot_u, sub_self]
    have hwp_orth : inner ℝ e wp = 0 := centerProj_inner_self_zero e w he
    have hdot_v : inner ℝ e ((t + a) • e + wp) = t + a := by
      rw [inner_add_right, real_inner_smul_right, real_inner_self_eq_norm_sq, he, hwp_orth]; ring
    have hperp_v : ((t + a) • e + wp) - (inner ℝ e ((t + a) • e + wp)) • e = wp := by
      rw [hdot_v]; abel
    rw [hu_eq, hv_eq, hperp_u, hdot_u, norm_zero, hperp_v, hdot_v] at hiff
    rcases lt_or_gt_of_ne hne_c with hlt | hgt
    · exact (show ¬ (critThreshold D eps A b c ‖wp‖ < t + a) by dsimp [t]; linarith)
        (hiff.mp (by dsimp [t]; linarith))
    · exact (show ¬ (critThreshold D eps A b c 0 < t) by dsimp [t]; linarith)
        (hiff.mpr (by dsimp [t]; linarith))
  let w := y - x
  let a := inner ℝ e w
  let wp := w - a • e
  by_cases h1 : critThreshold D eps A b c 0 ≠ critThreshold D eps A b c ‖wp‖ - a
  · exact hsep_left x y h1
  · push Not at h1
    have h2 : critThreshold D eps A b c 0 ≠
        critThreshold D eps A b c ‖(x - y) - (inner ℝ e (x - y)) • e‖ - inner ℝ e (x - y) := by
      have hneg_w : x - y = -w := by dsimp [w]; abel
      have hneg_a : inner ℝ e (x - y) = -a := by rw [hneg_w, inner_neg_right]
      have hneg_wp : (x - y) - (inner ℝ e (x - y)) • e = -wp := by
        rw [hneg_a, hneg_w, neg_smul]; dsimp [wp]; abel
      rw [hneg_wp, norm_neg, hneg_a]
      intro h2eq
      have ha0 : a = 0 := by linarith
      have hwp0 : ‖wp‖ = 0 := critThreshold_inj_nonneg hD heps hgap hact (norm_nonneg _) le_rfl
        (by linarith)
      have hwp_eq : wp = 0 := norm_eq_zero.mp hwp0
      have hw0 : w = 0 := by
        calc w = a • e + wp := (centerProj_add_mean_eq e w).symm
          _ = 0 := by rw [ha0, zero_smul, hwp_eq, add_zero]
      exact hne (sub_eq_zero.mp hw0).symm
    obtain ⟨δ, hδ⟩ := hsep_left y x h2
    exact ⟨δ, fun hiff => hδ hiff.symm⟩

theorem active_rms_futureEquivalent_iff {D eps A b c : ℝ} {e x y : E}
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A) (he : ‖e‖ = 1)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D) :
    FutureEquivalent (rmsObs D eps A b c e) x y ↔ x = y := by
  constructor
  · intro hfe
    by_contra hne
    obtain ⟨δ, hδ⟩ := active_rms_exists_separating_write hD heps hA he hgap hact hne
    exact hδ (hfe δ)
  · rintro rfl _; exact Iff.rfl

theorem active_rms_futureSeparated {D eps A b c : ℝ} {e : E}
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A) (he : ‖e‖ = 1)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D) :
    FutureSeparated (rmsObs D eps A b c e) := fun _ _ hfe =>
  (active_rms_futureEquivalent_iff hD heps hA he hgap hact).mp hfe

def active_rms_quotient_equiv_state {D eps A b c : ℝ} {e : E}
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A) (he : ‖e‖ = 1)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D) :
    StateQuotient (rmsObs D eps A b c e) ≃ E where
  toFun := Quotient.lift id (fun _ _ hfe =>
    (active_rms_futureEquivalent_iff hD heps hA he hgap hact).mp hfe)
  invFun := Quotient.mk (futureSetoid (rmsObs D eps A b c e))
  left_inv := fun q => Quotient.inductionOn q fun _ => rfl
  right_inv := fun _ => rfl

/-- **Universal LayerNorm Kernel Survival:** shifting by `α • h` preserves complete future
equivalence under LayerNorm in ALL parameter regimes. -/
theorem layerNorm_shift_futureEquivalent (D eps A b c α : ℝ) (h e x : E) (hh : ‖h‖ = 1) :
    FutureEquivalent (layerNormObs D eps A b c h e) x (x + α • h) := fun δ => by
  unfold layerNormObs layerNormRead
  rw [show x + α • h + δ = (x + δ) + α • h by abel, centerProj_add_smul_self h (x + δ) hh α]

theorem layerNorm_not_futureSeparated (D eps A b c : ℝ) (h e : E) (hh : ‖h‖ = 1) :
    ¬ FutureSeparated (layerNormObs D eps A b c h e) := by
  intro hsep
  have heq := hsep 0 (0 + (1 : ℝ) • h) (layerNorm_shift_futureEquivalent D eps A b c 1 h e 0 hh)
  have hh0 : h = 0 := by simpa using heq.symm
  rw [hh0, norm_zero] at hh; norm_num at hh

/-- **Exact Active LayerNorm Quotient Theorem (`↔`):**
in the active biased regime with `e ⊥ h`, `FutureEquivalent x y ↔ centerProj h x = centerProj h y`. -/
theorem layerNorm_active_futureEquivalent_iff {D eps A b c : ℝ} {h e x y : E}
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A)
    (hh : ‖h‖ = 1) (he : ‖e‖ = 1) (hhe : inner ℝ h e = 0)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D) :
    FutureEquivalent (layerNormObs D eps A b c h e) x y ↔ centerProj h x = centerProj h y := by
  constructor
  · intro hfe
    by_contra hne
    let eH : CenteredSubspace h := ⟨e, (mem_centeredSubspace_iff h e).mpr hhe⟩
    let xH : CenteredSubspace h := centerProjToSubspace h hh x
    let yH : CenteredSubspace h := centerProjToSubspace h hh y
    have heH : ‖eH‖ = 1 := by simpa [eH] using he
    have hxy_ne : xH ≠ yH := fun heq => hne (congrArg Subtype.val heq)
    obtain ⟨δH, hδH⟩ := active_rms_exists_separating_write (E := CenteredSubspace h)
      hD heps hA heH hgap hact hxy_ne
    apply hδH
    have hobs := hfe (δH : E)
    have hcx : centerProj h (x + (δH : E)) = ((xH + δH : CenteredSubspace h) : E) := by
      rw [map_add, centerProj_eq_self_of_inner_zero h (δH : E)
        ((mem_centeredSubspace_iff h (δH : E)).mp δH.2)]; rfl
    have hcy : centerProj h (y + (δH : E)) = ((yH + δH : CenteredSubspace h) : E) := by
      rw [map_add, centerProj_eq_self_of_inner_zero h (δH : E)
        ((mem_centeredSubspace_iff h (δH : E)).mp δH.2)]; rfl
    have hread : ∀ z : CenteredSubspace h, normRead D eps A b eH z = normRead D eps A b e (z : E) :=
      fun _ => rfl
    simpa only [layerNormObs, layerNormRead, rmsObs, hcx, hcy, hread] using hobs
  · intro hxy δ
    unfold layerNormObs layerNormRead
    rw [map_add, map_add, hxy]

def layerNorm_active_quotient_equiv_orth {D eps A b c : ℝ} {h e : E}
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A)
    (hh : ‖h‖ = 1) (he : ‖e‖ = 1) (hhe : inner ℝ h e = 0)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D) :
    StateQuotient (layerNormObs D eps A b c h e) ≃ CenteredSubspace h where
  toFun := Quotient.lift (fun x => centerProjToSubspace h hh x) (fun _ _ hfe =>
    Subtype.ext ((layerNorm_active_futureEquivalent_iff hD heps hA hh he hhe hgap hact).mp hfe))
  invFun := fun y => Quotient.mk (futureSetoid (layerNormObs D eps A b c h e)) (y : E)
  left_inv := fun q => Quotient.inductionOn q fun x =>
    Quotient.sound ((layerNorm_active_futureEquivalent_iff hD heps hA hh he hhe hgap hact).mpr
      (centerProj_eq_self_of_inner_zero h (centerProj h x) (centerProj_inner_self_zero h x hh)))
  right_inv := fun y => Subtype.ext (centerProj_eq_self_of_inner_zero h (y : E)
    ((mem_centeredSubspace_iff h (y : E)).mp y.2))

/-- **Dynamical Kernel Separation — LayerNorm vs. RMSNorm.** -/
theorem layerNorm_vs_rmsNorm_shift_split {D eps A b c α : ℝ} {h e x : E}
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A)
    (hh : ‖h‖ = 1) (he : ‖e‖ = 1)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D) (hα : α ≠ 0) :
    FutureEquivalent (layerNormObs D eps A b c h e) x (x + α • h) ∧
      ¬ FutureEquivalent (rmsObs D eps A b c e) x (x + α • h) := by
  refine ⟨layerNorm_shift_futureEquivalent D eps A b c α h e x hh, fun hfe => ?_⟩
  have heq := (active_rms_futureEquivalent_iff hD heps hA he hgap hact).mp hfe
  have hzero : α • h = 0 := by have := congrArg (· - x) heq; simpa using this.symm
  rcases smul_eq_zero.mp hzero with hα0 | hh0
  · exact hα hα0
  · rw [hh0, norm_zero] at hh; norm_num at hh

theorem layerNorm_vs_rmsNorm_futureSeparated_dichotomy {D eps A b c : ℝ} {h e : E}
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A)
    (hh : ‖h‖ = 1) (he : ‖e‖ = 1)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D) :
    ¬ FutureSeparated (layerNormObs D eps A b c h e) ∧
      FutureSeparated (rmsObs D eps A b c e) :=
  ⟨layerNorm_not_futureSeparated D eps A b c h e hh,
    active_rms_futureSeparated hD heps hA he hgap hact⟩

/-- Unit uniform vector `1 / √d` in `EuclideanSpace ℝ (Fin d)`. -/
def unitOnes (d : ℕ) : EuclideanSpace ℝ (Fin d) :=
  WithLp.toLp 2 (fun _ : Fin d => (Real.sqrt (d : ℝ))⁻¹)

theorem unitOnes_norm {d : ℕ} (hd : 1 ≤ d) : ‖unitOnes d‖ = 1 := by
  have hd_pos : (0 : ℝ) < d := Nat.cast_pos.mpr (by omega)
  have hsq : ‖unitOnes d‖ ^ 2 = 1 := by
    rw [EuclideanSpace.norm_sq_eq]
    simp only [unitOnes, Real.norm_eq_abs, sq_abs, inv_pow, Real.sq_sqrt hd_pos.le,
      Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    exact mul_inv_cancel₀ hd_pos.ne'
  nlinarith [norm_nonneg (unitOnes d), sq_nonneg (‖unitOnes d‖ - 1)]

theorem finrank_centeredSubspace {d : ℕ} (h : EuclideanSpace ℝ (Fin d)) (hh : ‖h‖ = 1) :
    Module.finrank ℝ (CenteredSubspace h) = d - 1 ∧
      Module.finrank ℝ (EuclideanSpace ℝ (Fin d)) = d := by
  have hdimE : Module.finrank ℝ (EuclideanSpace ℝ (Fin d)) = d := by simp [finrank_euclideanSpace]
  have hh_ne : h ≠ 0 := by intro h0; rw [h0, norm_zero] at hh; norm_num at hh
  have hspan : Module.finrank ℝ (Submodule.span ℝ ({h} : Set (EuclideanSpace ℝ (Fin d)))) = 1 :=
    finrank_span_singleton hh_ne
  have hsum := Submodule.finrank_add_finrank_orthogonal
    (Submodule.span ℝ ({h} : Set (EuclideanSpace ℝ (Fin d))))
  rw [hspan, hdimE] at hsum
  change 1 + Module.finrank ℝ (CenteredSubspace h) = d at hsum
  exact ⟨by omega, hdimE⟩

/-- **Strict Dimension Separation Theorem (`d - 1` vs. `d` on `EuclideanSpace ℝ (Fin d)`):**
LayerNorm crystallizes to dimension `d - 1` while RMSNorm stays full `d`-dimensional rigid. -/
theorem euclidean_layerNorm_vs_rmsNorm_dimension_split {d : ℕ} (hd : 2 ≤ d)
    (D eps A b c : ℝ) (e : EuclideanSpace ℝ (Fin d))
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A)
    (he : ‖e‖ = 1) (hhe : inner ℝ (unitOnes d) e = 0)
    (hgap : 0 < |c - b|) (hact : |c - b| < A * Real.sqrt D) :
    Nonempty (StateQuotient (layerNormObs D eps A b c (unitOnes d) e) ≃
        CenteredSubspace (unitOnes d)) ∧
      Nonempty (StateQuotient (rmsObs D eps A b c e) ≃ EuclideanSpace ℝ (Fin d)) ∧
      Module.finrank ℝ (CenteredSubspace (unitOnes d)) = d - 1 ∧
      Module.finrank ℝ (EuclideanSpace ℝ (Fin d)) = d ∧
      Module.finrank ℝ (CenteredSubspace (unitOnes d)) <
        Module.finrank ℝ (EuclideanSpace ℝ (Fin d)) := by
  have hh : ‖unitOnes d‖ = 1 := unitOnes_norm (by omega)
  obtain ⟨hdimLN, hdimRMS⟩ := finrank_centeredSubspace (unitOnes d) hh
  exact ⟨⟨layerNorm_active_quotient_equiv_orth hD heps hA hh he hhe hgap hact⟩,
    ⟨active_rms_quotient_equiv_state hD heps hA he hgap hact⟩,
    hdimLN, hdimRMS, by omega⟩

/-! ### 5-Zone Geometry-vs-Dynamics Phase Diagram -/

def strictWinnerRegion (D eps A b : ℝ) (e : E) : Set E :=
  {x : E | 0 < normRead D eps A b e x}

theorem zone2_convex_yet_full_space_rigid (D eps A b : ℝ) (e : E)
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A) (he : ‖e‖ = 1)
    (hb_lo : -(A * Real.sqrt D) < b) (hb_hi : b < 0) :
    Convex ℝ (strictWinnerRegion D eps A b e) ∧
      FutureSeparated (rmsObs D eps A b 0 e) ∧
      Nonempty (StateQuotient (rmsObs D eps A b 0 e) ≃ E) := by
  have hgap : 0 < |(0 : ℝ) - b| := by rw [zero_sub, abs_neg, abs_of_neg hb_hi]; linarith
  have hact : |(0 : ℝ) - b| < A * Real.sqrt D := by rw [zero_sub, abs_neg, abs_of_neg hb_hi]; linarith
  exact ⟨prenorm_strict_region_convex_of_nonpos_bias hD heps hb_hi.le,
    active_rms_futureSeparated hD heps hA he hgap hact,
    ⟨active_rms_quotient_equiv_state hD heps hA he hgap hact⟩⟩

theorem geometry_vs_dynamics_nonsaturated_trichotomy (D eps A b : ℝ) (e u : E)
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A)
    (he : ‖e‖ = 1) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0)
    (hband : |b| < A * Real.sqrt D) :
    (Convex ℝ (strictWinnerRegion D eps A b e) ↔ b ≤ 0) ∧
      (FutureSeparated (rmsObs D eps A b 0 e) ↔ b ≠ 0) ∧
      (¬ FutureSeparated (rmsObs D eps A b 0 e) ↔ b = 0) ∧
      ((Convex ℝ (strictWinnerRegion D eps A b e) ∧
        FutureSeparated (rmsObs D eps A b 0 e)) ↔ b < 0) := by
  have hb_lt : b < A * Real.sqrt D := (abs_lt.mp hband).2
  have hconv_iff : Convex ℝ (strictWinnerRegion D eps A b e) ↔ b ≤ 0 := by
    rw [strictWinnerRegion, prenorm_strict_region_convex_iff hD heps hA he hu heu]
    exact ⟨by rintro (hle | hge); exact hle; linarith, Or.inl⟩
  have hsep_iff : FutureSeparated (rmsObs D eps A b 0 e) ↔ b ≠ 0 := by
    constructor
    · intro hsep hb0; subst hb0
      have hfe : FutureEquivalent (rmsObs D eps A 0 0 e) 0 u := fun δ => by
        unfold rmsObs normRead
        have hpos0 := normScale_pos hD heps δ
        have hposu := normScale_pos hD heps (u + δ)
        simp only [zero_add]
        rw [div_pos_iff_of_pos_right hpos0, div_pos_iff_of_pos_right hposu,
          mul_pos_iff_of_pos_left hA, mul_pos_iff_of_pos_left hA, inner_add_right, heu, zero_add]
      have h0u : (0 : E) = u := hsep 0 u hfe
      rw [← h0u, norm_zero] at hu; norm_num at hu
    · intro hne
      have hgap : 0 < |(0 : ℝ) - b| := by rw [zero_sub, abs_neg]; exact abs_pos.mpr hne
      have hact : |(0 : ℝ) - b| < A * Real.sqrt D := by rwa [zero_sub, abs_neg]
      exact active_rms_futureSeparated hD heps hA he hgap hact
  refine ⟨hconv_iff, hsep_iff, by rw [hsep_iff, not_not], ?_⟩
  rw [hconv_iff, hsep_iff]
  exact ⟨fun ⟨hle, hne⟩ => lt_of_le_of_ne hle hne, fun hlt => ⟨hlt.le, hlt.ne⟩⟩

theorem layerNorm_strict_region_convex_iff (D eps A b : ℝ) (h e u : E)
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A)
    (he : ‖e‖ = 1) (hu : ‖u‖ = 1)
    (hhe : inner ℝ h e = 0) (hhu : inner ℝ h u = 0) (heu : inner ℝ e u = 0) :
    Convex ℝ {x : E | 0 < layerNormRead D eps A b h e x} ↔
      (b ≤ 0 ∨ A * Real.sqrt D ≤ b) := by
  have hpre : {x : E | 0 < layerNormRead D eps A b h e x} =
      (centerProj h) ⁻¹' {y : E | 0 < normRead D eps A b e y} := rfl
  rw [hpre]
  constructor
  · intro hconv
    by_contra hnot; push Not at hnot
    obtain ⟨x₁, x₂, hx₁, hx₂, hmid⟩ := prenorm_midpoint_flips_of_pos_bias
      (E := CenteredSubspace h) hD heps hA hnot.1 hnot.2
      (e := ⟨e, (mem_centeredSubspace_iff h e).mpr hhe⟩)
      (u := ⟨u, (mem_centeredSubspace_iff h u).mpr hhu⟩)
      (by simpa using he) (by simpa using hu) (by simpa using heu)
    have hmem₁ : (x₁ : E) ∈ (centerProj h) ⁻¹' {y : E | 0 < normRead D eps A b e y} := by
      change 0 < normRead D eps A b e (centerProj h (x₁ : E))
      rw [centerProj_eq_self_of_inner_zero h (x₁ : E) ((mem_centeredSubspace_iff h (x₁ : E)).mp x₁.2)]
      exact hx₁
    have hmem₂ : (x₂ : E) ∈ (centerProj h) ⁻¹' {y : E | 0 < normRead D eps A b e y} := by
      change 0 < normRead D eps A b e (centerProj h (x₂ : E))
      rw [centerProj_eq_self_of_inner_zero h (x₂ : E) ((mem_centeredSubspace_iff h (x₂ : E)).mp x₂.2)]
      exact hx₂
    have hmem_mid := hconv hmem₁ hmem₂ (by norm_num : (0 : ℝ) ≤ 1 / 2)
      (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num : (1 / 2 : ℝ) + 1 / 2 = 1)
    change 0 < normRead D eps A b e (centerProj h ((1 / 2 : ℝ) • (x₁ : E) + (1 / 2 : ℝ) • (x₂ : E)))
      at hmem_mid
    have hmid_orth : inner ℝ h ((1 / 2 : ℝ) • (x₁ : E) + (1 / 2 : ℝ) • (x₂ : E)) = 0 := by
      rw [inner_add_right, real_inner_smul_right, real_inner_smul_right,
        (mem_centeredSubspace_iff h (x₁ : E)).mp x₁.2,
        (mem_centeredSubspace_iff h (x₂ : E)).mp x₂.2]; ring
    rw [centerProj_eq_self_of_inner_zero h _ hmid_orth] at hmem_mid
    have hmid_val : normRead D eps A b e ((1 / 2 : ℝ) • (x₁ : E) + (1 / 2 : ℝ) • (x₂ : E)) < 0 :=
      hmid
    linarith
  · intro hcond
    exact ((prenorm_strict_region_convex_iff hD heps hA he hu heu).mpr hcond).linear_preimage
      (centerProj h)

/-! ### Pre-LayerNorm vs. Pre-RMSNorm Residual Invertibility Dichotomy -/

/-- Residual block `x ↦ x + f x`. -/
def resBlock (f : E → E) (x : E) : E := x + f x

/-- Pre-RMSNorm residual block `x ↦ x + g (normVec D eps x)`. -/
def prenormResBlock (D eps : ℝ) (g : E → E) (x : E) : E :=
  resBlock (fun z => g (normVec D eps z)) x

/-- Pre-LayerNorm residual block `x ↦ x + g (normVec D eps (centerProj h x))`. -/
def preLayerNormResBlock (D eps : ℝ) (h : E) (g : E → E) (x : E) : E :=
  x + g (normVec D eps (centerProj h x))

/-- Autonomous centered block induced on `CenteredSubspace h`. -/
def centeredResBlock (D eps : ℝ) (h : E) (hh : ‖h‖ = 1) (g : E → E)
    (u : CenteredSubspace h) : CenteredSubspace h :=
  u + centerProjToSubspace h hh (g (normVec D eps (u : E)))

private theorem normVec_norm_le_sqrt {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (z : E) :
    ‖normVec D eps z‖ ≤ Real.sqrt D := by
  have hs := normScale_pos hD heps z
  have hlt : ‖normVec D eps z‖ ^ 2 < D := by
    unfold normVec
    rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (inv_nonneg.mpr hs.le), mul_pow, inv_pow,
      normScale_sq hD heps.le z, inv_mul_eq_div, div_lt_iff₀ (by positivity)]
    field_simp [hD.ne']; nlinarith
  have hsq : ‖normVec D eps z‖ ^ 2 ≤ (Real.sqrt D) ^ 2 := by rw [Real.sq_sqrt hD.le]; exact hlt.le
  nlinarith [norm_nonneg (normVec D eps z), Real.sqrt_nonneg D]

private theorem normVec_two_point_lipschitz {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x y : E) :
    ‖normVec D eps x - normVec D eps y‖ ≤ ‖x - y‖ / min (normScale D eps x) (normScale D eps y) := by
  have hle_case : ∀ a b : E, ‖b‖ ≤ ‖a‖ →
      ‖normVec D eps a - normVec D eps b‖ ≤ ‖a - b‖ / normScale D eps b := fun a b hab => by
    set sa := normScale D eps a; set sb := normScale D eps b
    have hsa := normScale_pos hD heps a; have hsb := normScale_pos hD heps b
    have hsb_le_sa : sb ≤ sa :=
      Real.sqrt_le_sqrt (add_le_add_right
        (div_le_div_of_nonneg_right (pow_le_pow_left₀ (norm_nonneg b) hab 2) hD.le) eps)
    have hvec_sq : ‖sb • a - sa • b‖ ^ 2 ≤ sa ^ 2 * ‖a - b‖ ^ 2 := by
      have hexp1 : ‖sb • a - sa • b‖ ^ 2 = sb ^ 2 * ‖a‖ ^ 2 - 2 * sa * sb * inner ℝ a b + sa ^ 2 * ‖b‖ ^ 2 := by
        rw [norm_sub_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
          abs_of_pos hsa, abs_of_pos hsb, real_inner_smul_left, real_inner_smul_right]; ring
      have hexp2 : sa ^ 2 * ‖a - b‖ ^ 2 = sa ^ 2 * ‖a‖ ^ 2 - 2 * sa ^ 2 * inner ℝ a b + sa ^ 2 * ‖b‖ ^ 2 := by
        rw [norm_sub_sq_real]; ring
      have hfact : sa ^ 2 * ‖a - b‖ ^ 2 - ‖sb • a - sa • b‖ ^ 2 =
          (sa - sb) * ((sa + sb) * ‖a‖ ^ 2 - 2 * sa * inner ℝ a b) := by rw [hexp1, hexp2]; ring
      have hbrack : 0 ≤ (sa + sb) * ‖a‖ ^ 2 - 2 * sa * inner ℝ a b := by
        have hcross_sq : (sa * ‖b‖) ^ 2 ≤ (sb * ‖a‖) ^ 2 := by
          rw [mul_pow, mul_pow, normScale_sq hD heps.le a, normScale_sq hD heps.le b]
          have hnorm_sq : ‖b‖ ^ 2 ≤ ‖a‖ ^ 2 := pow_le_pow_left₀ (norm_nonneg b) hab 2
          have hdiff : (eps + ‖b‖ ^ 2 / D) * ‖a‖ ^ 2 - (eps + ‖a‖ ^ 2 / D) * ‖b‖ ^ 2 =
              eps * (‖a‖ ^ 2 - ‖b‖ ^ 2) := by ring
          nlinarith
        have hcross : sa * ‖b‖ ≤ sb * ‖a‖ := by
          nlinarith [mul_nonneg hsa.le (norm_nonneg b), mul_nonneg hsb.le (norm_nonneg a)]
        have h1 : 2 * sa * ‖b‖ ≤ (sa + sb) * ‖a‖ := by
          nlinarith [mul_le_mul_of_nonneg_left hab hsa.le]
        nlinarith [mul_le_mul_of_nonneg_right h1 (norm_nonneg a),
          mul_le_mul_of_nonneg_left (real_inner_le_norm a b) (by positivity : 0 ≤ 2 * sa)]
      nlinarith [sub_nonneg.mpr hsb_le_sa]
    have hsa_ne : sa ≠ 0 := hsa.ne'
    have hsb_ne : sb ≠ 0 := hsb.ne'
    have hrew : normVec D eps a - normVec D eps b = (sa * sb)⁻¹ • (sb • a - sa • b) := by
      unfold normVec; rw [smul_sub, smul_smul, smul_smul,
        show (sa * sb)⁻¹ * sb = sa⁻¹ by field_simp [hsa_ne, hsb_ne],
        show (sa * sb)⁻¹ * sa = sb⁻¹ by field_simp [hsa_ne, hsb_ne]]
    rw [hrew, norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr (mul_pos hsa hsb)),
      inv_mul_le_iff₀ (mul_pos hsa hsb)]
    have hgoal_sq : ‖sb • a - sa • b‖ ^ 2 ≤ (sa * sb * (‖a - b‖ / sb)) ^ 2 := by
      rw [show sa * sb * (‖a - b‖ / sb) = sa * ‖a - b‖ by field_simp [hsb_ne], mul_pow]; exact hvec_sq
    nlinarith [norm_nonneg (sb • a - sa • b), show 0 ≤ sa * sb * (‖a - b‖ / sb) by positivity,
      sq_nonneg (sa * sb * (‖a - b‖ / sb) - ‖sb • a - sa • b‖)]
  have hmono : ∀ a b : E, ‖a‖ ≤ ‖b‖ → normScale D eps a ≤ normScale D eps b := fun a b hab =>
    Real.sqrt_le_sqrt (add_le_add_right
      (div_le_div_of_nonneg_right (pow_le_pow_left₀ (norm_nonneg a) hab 2) hD.le) eps)
  rcases le_total ‖y‖ ‖x‖ with hle | hle
  · rw [min_eq_right (hmono y x hle)]; exact hle_case x y hle
  · rw [min_eq_left (hmono x y hle), norm_sub_rev (normVec D eps x), norm_sub_rev x]
    exact hle_case y x hle

theorem centerProjToSubspace_preLayerNormResBlock (D eps : ℝ) (h : E) (hh : ‖h‖ = 1)
    (g : E → E) (x : E) :
    centerProjToSubspace h hh (preLayerNormResBlock D eps h g x) =
      centeredResBlock D eps h hh g (centerProjToSubspace h hh x) := by
  unfold preLayerNormResBlock centeredResBlock; rw [map_add]; rfl

theorem inner_mean_preLayerNormResBlock (D eps : ℝ) (h : E) (g : E → E) (x : E) :
    inner ℝ h (preLayerNormResBlock D eps h g x) =
      inner ℝ h x + inner ℝ h (g (normVec D eps (centerProj h x))) := by
  unfold preLayerNormResBlock; rw [inner_add_right]

theorem preLayerNormResBlock_mean_shift_equivariant (D eps : ℝ) (h : E) (hh : ‖h‖ = 1)
    (g : E → E) (x : E) (α : ℝ) :
    preLayerNormResBlock D eps h g (x + α • h) = preLayerNormResBlock D eps h g x + α • h := by
  unfold preLayerNormResBlock; rw [centerProj_add_smul_self h x hh α]; abel

/-- **Triangular Injectivity Equivalence (`↔`).** -/
theorem preLayerNormResBlock_injective_iff (D eps : ℝ) (h : E) (hh : ‖h‖ = 1) (g : E → E) :
    Function.Injective (preLayerNormResBlock D eps h g) ↔
      Function.Injective (centeredResBlock D eps h hh g) := by
  constructor
  · intro hinj u₁ u₂ hu
    let m₁ : ℝ := inner ℝ h (g (normVec D eps (u₁ : E)))
    let m₂ : ℝ := inner ℝ h (g (normVec D eps (u₂ : E)))
    let x₁ : E := (u₁ : E)
    let x₂ : E := (u₂ : E) + (m₁ - m₂) • h
    have hu₁ : centerProj h (u₁ : E) = (u₁ : E) :=
      centerProj_eq_self_of_inner_zero h (u₁ : E) ((mem_centeredSubspace_iff h (u₁ : E)).mp u₁.2)
    have hu₂ : centerProj h (u₂ : E) = (u₂ : E) :=
      centerProj_eq_self_of_inner_zero h (u₂ : E) ((mem_centeredSubspace_iff h (u₂ : E)).mp u₂.2)
    have hcx₂ : centerProj h x₂ = (u₂ : E) := by
      dsimp only [x₂]; rw [centerProj_add_smul_self h (u₂ : E) hh (m₁ - m₂), hu₂]
    have hcp_eq : centerProj h (preLayerNormResBlock D eps h g x₁) =
        centerProj h (preLayerNormResBlock D eps h g x₂) := by
      have h1 := congrArg Subtype.val (centerProjToSubspace_preLayerNormResBlock D eps h hh g x₁)
      have h2 := congrArg Subtype.val (centerProjToSubspace_preLayerNormResBlock D eps h hh g x₂)
      rw [show centerProjToSubspace h hh x₁ = u₁ from Subtype.ext hu₁] at h1
      rw [show centerProjToSubspace h hh x₂ = u₂ from Subtype.ext hcx₂] at h2
      exact h1.trans ((congrArg Subtype.val hu).trans h2.symm)
    have hmean_eq : inner ℝ h (preLayerNormResBlock D eps h g x₁) =
        inner ℝ h (preLayerNormResBlock D eps h g x₂) := by
      rw [inner_mean_preLayerNormResBlock, inner_mean_preLayerNormResBlock, hu₁, hcx₂]
      have hi1 : inner ℝ h x₁ = 0 := (mem_centeredSubspace_iff h (u₁ : E)).mp u₁.2
      have hi2 : inner ℝ h x₂ = m₁ - m₂ := by
        dsimp only [x₂]
        rw [inner_add_right, (mem_centeredSubspace_iff h (u₂ : E)).mp u₂.2, zero_add,
          real_inner_smul_right, real_inner_self_eq_norm_sq, hh, one_pow, mul_one]
      rw [hi1, hi2]; dsimp only [m₁, m₂]; ring
    have hFx_eq : preLayerNormResBlock D eps h g x₁ = preLayerNormResBlock D eps h g x₂ := by
      rw [← centerProj_add_mean_eq h (preLayerNormResBlock D eps h g x₁),
        ← centerProj_add_mean_eq h (preLayerNormResBlock D eps h g x₂), hmean_eq, hcp_eq]
    apply Subtype.ext
    calc (u₁ : E) = centerProj h x₁ := hu₁.symm
      _ = centerProj h x₂ := congrArg (centerProj h) (hinj hFx_eq)
      _ = (u₂ : E) := hcx₂
  · intro hinj x y hxy
    have hperp : centeredResBlock D eps h hh g (centerProjToSubspace h hh x) =
        centeredResBlock D eps h hh g (centerProjToSubspace h hh y) := by
      rw [← centerProjToSubspace_preLayerNormResBlock, ← centerProjToSubspace_preLayerNormResBlock,
        hxy]
    have hcx : centerProj h x = centerProj h y := congrArg Subtype.val (hinj hperp)
    unfold preLayerNormResBlock at hxy; rw [hcx] at hxy; exact add_right_cancel hxy

/-- **Triangular Surjectivity Equivalence (`↔`).** -/
theorem preLayerNormResBlock_surjective_iff (D eps : ℝ) (h : E) (hh : ‖h‖ = 1) (g : E → E) :
    Function.Surjective (preLayerNormResBlock D eps h g) ↔
      Function.Surjective (centeredResBlock D eps h hh g) := by
  constructor
  · intro hsurj v
    obtain ⟨x, hx⟩ := hsurj (v : E)
    refine ⟨centerProjToSubspace h hh x, ?_⟩
    rw [← centerProjToSubspace_preLayerNormResBlock, hx]
    exact Subtype.ext (centerProj_eq_self_of_inner_zero h (v : E)
      ((mem_centeredSubspace_iff h (v : E)).mp v.2))
  · intro hsurj y
    obtain ⟨u, hu⟩ := hsurj (centerProjToSubspace h hh y)
    let m : ℝ := inner ℝ h y - inner ℝ h (g (normVec D eps (u : E)))
    let x : E := (u : E) + m • h
    have hcx : centerProj h x = (u : E) := by
      dsimp only [x]; rw [centerProj_add_smul_self h (u : E) hh m]
      exact centerProj_eq_self_of_inner_zero h (u : E) ((mem_centeredSubspace_iff h (u : E)).mp u.2)
    refine ⟨x, ?_⟩
    have hcp : centerProj h (preLayerNormResBlock D eps h g x) = centerProj h y := by
      have h1 := congrArg Subtype.val (centerProjToSubspace_preLayerNormResBlock D eps h hh g x)
      rw [show centerProjToSubspace h hh x = u from Subtype.ext hcx, hu] at h1; exact h1
    have hmean : inner ℝ h (preLayerNormResBlock D eps h g x) = inner ℝ h y := by
      rw [inner_mean_preLayerNormResBlock, hcx]
      have hi : inner ℝ h x = m := by
        dsimp only [x]
        rw [inner_add_right, (mem_centeredSubspace_iff h (u : E)).mp u.2, zero_add,
          real_inner_smul_right, real_inner_self_eq_norm_sq, hh, one_pow, mul_one]
      rw [hi]; dsimp only [m]; ring
    rw [← centerProj_add_mean_eq h (preLayerNormResBlock D eps h g x),
      ← centerProj_add_mean_eq h y, hmean, hcp]

/-- **Triangular Bijectivity Equivalence (`↔`).** -/
theorem preLayerNormResBlock_bijective_iff (D eps : ℝ) (h : E) (hh : ‖h‖ = 1) (g : E → E) :
    Function.Bijective (preLayerNormResBlock D eps h g) ↔
      Function.Bijective (centeredResBlock D eps h hh g) :=
  and_congr (preLayerNormResBlock_injective_iff D eps h hh g)
    (preLayerNormResBlock_surjective_iff D eps h hh g)

/-- **Unbounded Mean-Gain Global Bijectivity (`M_perp < √ε`, complete Hilbert space).** -/
theorem preLayerNormResBlock_global_bijective_of_perp_ball_lip [CompleteSpace E]
    {D eps M_perp : ℝ} (hD : 0 < D) (heps : 0 < eps) (hM0 : 0 ≤ M_perp)
    (hM_lt : M_perp < Real.sqrt eps) (h : E) (hh : ‖h‖ = 1) (g : E → E)
    (hLip_perp : ∀ a b : CenteredSubspace h, ‖(a : E)‖ ≤ Real.sqrt D → ‖(b : E)‖ ≤ Real.sqrt D →
      ‖centerProj h (g (a : E)) - centerProj h (g (b : E))‖ ≤ M_perp * ‖a - b‖) :
    Function.Bijective (preLayerNormResBlock D eps h g) := by
  rw [preLayerNormResBlock_bijective_iff D eps h hh g]
  haveI : CompleteSpace (CenteredSubspace h) :=
    (Submodule.isClosed_orthogonal (Submodule.span ℝ ({h} : Set E))).completeSpace_coe
  let f : CenteredSubspace h → CenteredSubspace h :=
    fun u => centerProjToSubspace h hh (g (normVec D eps (u : E)))
  have hLip : ∀ u v : CenteredSubspace h, ‖f u - f v‖ ≤ (M_perp / Real.sqrt eps) * ‖u - v‖ := by
    intro u v
    have hu_b : ‖(normVec D eps u : E)‖ ≤ Real.sqrt D := normVec_norm_le_sqrt hD heps u
    have hv_b : ‖(normVec D eps v : E)‖ ≤ Real.sqrt D := normVec_norm_le_sqrt hD heps v
    have hnv : ‖normVec D eps u - normVec D eps v‖ ≤ ‖u - v‖ / Real.sqrt eps :=
      le_trans (normVec_two_point_lipschitz hD heps u v)
        (div_le_div_of_nonneg_left (norm_nonneg _) (Real.sqrt_pos.mpr heps)
          (le_min (Real.sqrt_le_sqrt (le_add_of_nonneg_right (by positivity)))
            (Real.sqrt_le_sqrt (le_add_of_nonneg_right (by positivity)))))
    calc ‖f u - f v‖ = ‖centerProj h (g (normVec D eps (u : E))) -
            centerProj h (g (normVec D eps (v : E)))‖ := rfl
      _ ≤ M_perp * ‖normVec D eps u - normVec D eps v‖ := hLip_perp (normVec D eps u) (normVec D eps v) hu_b hv_b
      _ ≤ M_perp * (‖u - v‖ / Real.sqrt eps) := mul_le_mul_of_nonneg_left hnv hM0
      _ = (M_perp / Real.sqrt eps) * ‖u - v‖ := by ring
  have hL0 : 0 ≤ M_perp / Real.sqrt eps := div_nonneg hM0 (Real.sqrt_nonneg eps)
  have hL1 : M_perp / Real.sqrt eps < 1 := (div_lt_one (Real.sqrt_pos.mpr heps)).mpr hM_lt
  refine ⟨fun u v huv => ?_, fun y => ?_⟩
  · have htri : (1 - M_perp / Real.sqrt eps) * ‖u - v‖ ≤ ‖(u - v) + (f u - f v)‖ := by
      have h1 := norm_sub_norm_le (u - v) (-(f u - f v))
      rw [sub_neg_eq_add, norm_neg] at h1; linarith [hLip u v]
    have hzero : (u - v) + (f u - f v) = 0 := by
      have : (u + f u) - (v + f v) = 0 := sub_eq_zero.mpr huv
      simpa [sub_eq_add_neg, add_assoc, add_comm, add_left_comm] using this
    rw [hzero, norm_zero] at htri
    exact sub_eq_zero.mp (norm_eq_zero.mp (le_antisymm
      (nonpos_of_mul_nonpos_right htri (sub_pos.mpr hL1)) (norm_nonneg _)))
  · let T : CenteredSubspace h → CenteredSubspace h := fun x => y - f x
    have hContr : ContractingWith ⟨M_perp / Real.sqrt eps, hL0⟩ T :=
      ⟨hL1, LipschitzWith.of_dist_le_mul fun a b => by
        rw [dist_eq_norm, dist_eq_norm]
        show ‖(y - f a) - (y - f b)‖ ≤ (M_perp / Real.sqrt eps) * ‖a - b‖
        rw [show (y - f a) - (y - f b) = -(f a - f b) by abel, norm_neg]
        exact hLip a b⟩
    obtain ⟨x, hx, _, _⟩ := hContr.exists_fixedPoint y (edist_ne_top y (T y))
    exact ⟨x, (sub_eq_iff_eq_add.mp hx).symm⟩

theorem preLayerNormResBlock_arbitrary_mean_write_bijective (D eps : ℝ) (h : E) (hh : ‖h‖ = 1)
    (φ : E → ℝ) :
    Function.Bijective (preLayerNormResBlock D eps h (fun z => φ z • h)) := by
  rw [preLayerNormResBlock_bijective_iff D eps h hh]
  have hid : centeredResBlock D eps h hh (fun z => φ z • h) = id := by
    funext u; apply Subtype.ext
    change (u : E) + centerProj h (φ (normVec D eps (u : E)) • h) = (u : E)
    rw [centerProj_smul_self h hh, add_zero]
  rw [hid]; exact Function.bijective_id

theorem preLayerNormResBlock_meanChannel_bijective (D eps M_par : ℝ) (h : E) (hh : ‖h‖ = 1) :
    Function.Bijective (preLayerNormResBlock D eps h (fun z => -(M_par * inner ℝ h z) • h)) :=
  preLayerNormResBlock_arbitrary_mean_write_bijective D eps h hh (fun z => -(M_par * inner ℝ h z))

private theorem collapseRadius_pos {D eps M : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (hM_gt : Real.sqrt eps < M) : 0 < Real.sqrt (D * (M ^ 2 - eps)) := by
  have hsq : eps < M ^ 2 := by nlinarith [Real.sq_sqrt heps.le, Real.sqrt_nonneg eps]
  exact Real.sqrt_pos.mpr (mul_pos hD (sub_pos.mpr hsq))

private theorem normScale_smul_unit_of_sq_eq {D eps M s : ℝ} {v : E}
    (hD : 0 < D) (hM_gt : Real.sqrt eps < M) (hv : ‖v‖ = 1)
    (hs : s ^ 2 = D * (M ^ 2 - eps)) : normScale D eps (s • v) = M := by
  have hM_pos : 0 < M := lt_of_le_of_lt (Real.sqrt_nonneg eps) hM_gt
  have hnorm_sq : ‖s • v‖ ^ 2 = D * (M ^ 2 - eps) := by
    rw [norm_smul, Real.norm_eq_abs, hv, mul_one, sq_abs, hs]
  unfold normScale
  rw [hnorm_sq, mul_div_cancel_left₀ _ hD.ne', show eps + (M ^ 2 - eps) = M ^ 2 by ring,
    Real.sqrt_sq hM_pos.le]

/-- **Pre-RMSNorm 3-to-1 Collapse on Rank-1 Mean Channel (`M_par > √ε`).** -/
theorem prenormResBlock_meanChannel_not_injective {D eps M_par : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (hM_gt : Real.sqrt eps < M_par) (h : E) (hh : ‖h‖ = 1) :
    ¬ Function.Injective (prenormResBlock D eps (fun z => -(M_par * inner ℝ h z) • h)) := by
  intro hinj
  set δ := Real.sqrt (D * (M_par ^ 2 - eps))
  have hM_pos : 0 < M_par := lt_of_le_of_lt (Real.sqrt_nonneg eps) hM_gt
  have hsq : eps < M_par ^ 2 := by nlinarith [Real.sq_sqrt heps.le, Real.sqrt_nonneg eps]
  have hδ2 : δ ^ 2 = D * (M_par ^ 2 - eps) := Real.sq_sqrt (mul_pos hD (sub_pos.mpr hsq)).le
  have hsc : normScale D eps (δ • h) = M_par := normScale_smul_unit_of_sq_eq hD hM_gt hh hδ2
  have hpos : prenormResBlock D eps (fun z => -(M_par * inner ℝ h z) • h) (δ • h) = 0 := by
    unfold prenormResBlock resBlock normVec; dsimp only
    rw [hsc, smul_smul, real_inner_smul_right, real_inner_self_eq_norm_sq, hh, one_pow, mul_one,
      show M_par * (M_par⁻¹ * δ) = δ by field_simp [hM_pos.ne'], neg_smul, add_neg_cancel]
  have hzero : prenormResBlock D eps (fun z => -(M_par * inner ℝ h z) • h) 0 = 0 := by
    unfold prenormResBlock resBlock normVec; simp
  have heq : δ • h = 0 := hinj (hpos.trans hzero.symm)
  rcases smul_eq_zero.mp heq with hδ0 | hh0
  · exact (collapseRadius_pos hD heps hM_gt).ne' hδ0
  · rw [hh0, norm_zero] at hh; norm_num at hh

/-- **Pre-LayerNorm Exterior-Shell Injectivity Failure (all `R ≥ 0`, `M > √ε`).** -/
theorem preLayerNorm_exterior_shell_not_injective {D eps M R : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (hM_gt : Real.sqrt eps < M) (hR : 0 ≤ R)
    (h e : E) (hh : ‖h‖ = 1) (he : ‖e‖ = 1) (hhe : inner ℝ h e = 0) :
    ¬ Set.InjOn (preLayerNormResBlock D eps h (fun z => -(M • z))) {x : E | R < ‖x‖} := by
  intro hinj
  set δ := Real.sqrt (D * (M ^ 2 - eps))
  have hδ : 0 < δ := collapseRadius_pos hD heps hM_gt
  have hM_pos : 0 < M := lt_of_le_of_lt (Real.sqrt_nonneg eps) hM_gt
  have hsq : eps < M ^ 2 := by nlinarith [Real.sq_sqrt heps.le, Real.sqrt_nonneg eps]
  have hδ2 : δ ^ 2 = D * (M ^ 2 - eps) := Real.sq_sqrt (mul_pos hD (sub_pos.mpr hsq)).le
  have hnorm_pos : R < ‖R • h + δ • e‖ := by
    have h1 : ‖R • h + δ • e‖ ^ 2 = R ^ 2 + δ ^ 2 := by
      rw [norm_add_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
        hh, he, mul_one, mul_one, sq_abs, sq_abs, real_inner_smul_left, real_inner_smul_right, hhe]
      ring
    nlinarith [norm_nonneg (R • h + δ • e), sq_pos_of_pos hδ]
  have hnorm_neg : R < ‖R • h - δ • e‖ := by
    have h1 : ‖R • h - δ • e‖ ^ 2 = R ^ 2 + δ ^ 2 := by
      rw [norm_sub_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
        hh, he, mul_one, mul_one, sq_abs, sq_abs, real_inner_smul_left, real_inner_smul_right, hhe]
      ring
    nlinarith [norm_nonneg (R • h - δ • e), sq_pos_of_pos hδ]
  have hcol_pos : preLayerNormResBlock D eps h (fun z => -(M • z)) (R • h + δ • e) = R • h := by
    have hcp : centerProj h (R • h + δ • e) = δ • e := by
      rw [map_add, centerProj_smul_self h hh R, zero_add,
        centerProj_eq_self_of_inner_zero h (δ • e) (by rw [real_inner_smul_right, hhe, mul_zero])]
    have hsc : normScale D eps (δ • e) = M := normScale_smul_unit_of_sq_eq hD hM_gt he hδ2
    unfold preLayerNormResBlock normVec; dsimp only
    rw [hcp, hsc, smul_smul, smul_smul, show M * M⁻¹ * δ = δ by field_simp [hM_pos.ne']]; abel
  have hcol_neg : preLayerNormResBlock D eps h (fun z => -(M • z)) (R • h - δ • e) = R • h := by
    have hcp : centerProj h (R • h - δ • e) = (-δ) • e := by
      rw [sub_eq_add_neg, ← neg_smul, map_add, centerProj_smul_self h hh R, zero_add,
        centerProj_eq_self_of_inner_zero h ((-δ) • e) (by rw [real_inner_smul_right, hhe, mul_zero])]
    have hsc : normScale D eps ((-δ) • e) = M :=
      normScale_smul_unit_of_sq_eq hD hM_gt he (by rw [neg_sq]; exact hδ2)
    unfold preLayerNormResBlock normVec; dsimp only
    rw [hcp, hsc, smul_smul, smul_smul, show M * M⁻¹ * -δ = -δ by field_simp [hM_pos.ne'],
      neg_smul, neg_neg]; abel
  have heq : R • h + δ • e = R • h - δ • e := hinj hnorm_pos hnorm_neg (hcol_pos.trans hcol_neg.symm)
  have h2 : (2 * δ) • e = 0 := by
    have hsub : (R • h + δ • e) - (R • h - δ • e) = 0 := sub_eq_zero.mpr heq
    have hrew : (R • h + δ • e) - (R • h - δ • e) = (2 * δ) • e := by rw [two_mul, add_smul]; abel
    rwa [hrew] at hsub
  rcases smul_eq_zero.mp h2 with hδ0 | he0
  · linarith
  · rw [he0, norm_zero] at he; norm_num at he

/-- **Centered-Cylinder Injectivity Rescue (`M_perp < √(ε + R_perp² / D)`).** -/
theorem preLayerNormResBlock_centered_cylinder_injective {D eps R_perp M_perp : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (hRp : 0 ≤ R_perp) (hMp0 : 0 ≤ M_perp)
    (hMp_lt : M_perp < Real.sqrt (eps + R_perp ^ 2 / D))
    (h : E) (g : E → E)
    (hLip_perp : ∀ a b : E, ‖centerProj h (g a) - centerProj h (g b)‖ ≤ M_perp * ‖a - b‖)
    {x y : E} (hx : R_perp ≤ ‖centerProj h x‖) (hy : R_perp ≤ ‖centerProj h y‖)
    (heq : preLayerNormResBlock D eps h g x = preLayerNormResBlock D eps h g y) :
    x = y := by
  have hrad : 0 < eps + R_perp ^ 2 / D := by positivity
  have hsqrt_pos : 0 < Real.sqrt (eps + R_perp ^ 2 / D) := Real.sqrt_pos.mpr hrad
  set ux := centerProj h x; set uy := centerProj h y
  have hmin : Real.sqrt (eps + R_perp ^ 2 / D) ≤ min (normScale D eps ux) (normScale D eps uy) := by
    apply le_min <;> unfold normScale <;>
      exact Real.sqrt_le_sqrt (add_le_add_right
        (div_le_div_of_nonneg_right (pow_le_pow_left₀ hRp (by assumption) 2) hD.le) eps)
  have hnv : ‖normVec D eps ux - normVec D eps uy‖ ≤ ‖ux - uy‖ / Real.sqrt (eps + R_perp ^ 2 / D) :=
    le_trans (normVec_two_point_lipschitz hD heps ux uy)
      (div_le_div_of_nonneg_left (norm_nonneg _) hsqrt_pos hmin)
  have hbr : ‖centerProj h (g (normVec D eps ux)) - centerProj h (g (normVec D eps uy))‖ ≤
      (M_perp / Real.sqrt (eps + R_perp ^ 2 / D)) * ‖ux - uy‖ := by
    calc _ ≤ M_perp * ‖normVec D eps ux - normVec D eps uy‖ := hLip_perp _ _
      _ ≤ M_perp * (‖ux - uy‖ / Real.sqrt (eps + R_perp ^ 2 / D)) := mul_le_mul_of_nonneg_left hnv hMp0
      _ = (M_perp / Real.sqrt (eps + R_perp ^ 2 / D)) * ‖ux - uy‖ := by ring
  have hperp_eq : ux + centerProj h (g (normVec D eps ux)) =
      uy + centerProj h (g (normVec D eps uy)) := by
    have h1 := congrArg (centerProj h) heq
    unfold preLayerNormResBlock at h1; rwa [map_add, map_add] at h1
  have hdiff0 : (ux - uy) + (centerProj h (g (normVec D eps ux)) - centerProj h (g (normVec D eps uy))) = 0 := by
    have hsub := sub_eq_zero.mpr hperp_eq
    simpa [sub_eq_add_neg, add_assoc, add_comm, add_left_comm] using hsub
  have htri : (1 - M_perp / Real.sqrt (eps + R_perp ^ 2 / D)) * ‖ux - uy‖ ≤ 0 := by
    have h1 := norm_sub_norm_le (ux - uy)
      (-(centerProj h (g (normVec D eps ux)) - centerProj h (g (normVec D eps uy))))
    rw [sub_neg_eq_add, hdiff0, norm_zero, norm_neg] at h1; linarith
  have hpos : 0 < 1 - M_perp / Real.sqrt (eps + R_perp ^ 2 / D) :=
    sub_pos.mpr ((div_lt_one hsqrt_pos).mpr hMp_lt)
  have hcx : ux = uy := sub_eq_zero.mp (norm_eq_zero.mp
    (le_antisymm (nonpos_of_mul_nonpos_right htri hpos) (norm_nonneg _)))
  unfold preLayerNormResBlock at heq
  change centerProj h x = centerProj h y at hcx
  rw [hcx] at heq; exact add_right_cancel heq

end LayerNormVsRMSNormQuotientSplit

end

end StandaloneProofs.MechanisticInterpretability.PreNormGLUBilinearParityAndBalancedSignature
