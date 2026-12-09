import Mathlib

/-!
# Radial Normalization Collapse, Visible Quadratic Tomography, and Sharp Fixed-Line Probe Design

This standalone module formalizes three interconnected algebraic and tomographic results for
radially normalized linear maps and bias-free gated linear unit (`GLU`) blocks:

## Contents

1. **Section 1 — Radial Normalization & Unit-Sum GLU Primitives:**
   - Self-contained definitions of positive-offset RMS-style normalization (`normScale`, `normVec`),
     unit-sum gates (`UnitSumGate ψ := ∀ z, ψ z + ψ (-z) = 1`), bias-free vector/matrix GLU blocks
     (`gluMLP`, `bilinearMLP`, `gluMatrix`, `bilinearMatrix`), pre-norm residual antipodal collapse
     (`prenorm_glu_residual_antipodal_collapse`), and the symmetric bilinear interaction operator
     `bilinearOp` with polarization uniqueness (`symmetric_operator_unique_of_quadratic_eq`,
     `symmetric_matrix_unique_of_quadratic_eq`).
2. **Section 2 — Multi-Stage Radial Normalization Collapse & All-Input Identifiability:**
   - Interleaving positive-offset radial normalizations with arbitrary linear maps collapses to a
     single linear numerator divided by the square root of a single positive-offset quadratic
     denominator (`two_normalized_linear_stages`, `RadialForm.eval_comp`, `RadialForm.eval_stack`,
     `normLinear_eval`).
   - Fixing the constant term to `1`, all-input agreement uniquely identifies both the linear
     numerator `A` and—whenever `A ≠ 0`—the quadratic form `Q`, even on `ker A` via the
     parallelogram law (`radial_realization_unique`).
3. **Section 3 — Finite Antipodal & Visible-Range Quadratic Tomography:**
   - Unordered basis-pair probes `pairProbe` reconstruct any symmetric `n × n` matrix in
     `choose (n + 1) 2` exact scalar reads (`symmetric_matrix_eq_iff_pair_reads`), whereas any
     strictly smaller probe list leaves a nonzero symmetric matrix invisible
     (`exists_invisible_symmetric_matrix`).
   - For the actual scalar antipodal oracle of a bias-free unit-sum GLU layer
     (`scalar_glu_even_eq_quadratic`), any deterministic adaptive query policy using fewer than
     `choose (n + 1) 2` queries produces an all-zero transcript on some nonzero model
     (`adaptive_scalar_glu_lower_bound`).
   - Through a known, possibly singular normalization map `T` (or `Γ ∘ C`), finite pair sums
     spanning `range T` recover precisely the visible bilinear pullback
     (`finite_visible_pullback_iff`, `finite_prenorm_reads_iff_visible_quadratic`). Any nonzero
     orthogonal hidden direction creates a rank-one ambiguity invisible on all inputs
     (`orthogonal_direction_invisible`), and in finite dimension full ambient identifiability holds
     if and only if `T` is surjective (`ambient_identifiability_iff_surjective`).
4. **Section 4 — Two-Radius Inversion, Hyperplane Erasure & Sharp Sidon-Power Fixed-Line Design:**
   - On any visible ray (`A v ≠ 0`), measuring `read A Q` at two radii `v` and `2 • v` algebraically
     recovers both `Q v` and `A v` with a strict denominator-positivity certificate
     (`two_radius_reconstruction`). Consequently, finite-roster recovery reduces to recovering `Q`
     after arbitrary linear hyperplane erasure (`hyperplane_erasure_recovery`).
   - In `ℝ^d`, fixed-roster identifiability of unit-offset positive-semidefinite radial models
     (`Identifies`) is equivalent to the mixed linear–quadratic complement criterion
     (`MixedComplement`, `mixed_complement_iff_identifies`).
   - The exact fixed-line threshold is `m ≥ choose (d + 1) 2 + d - 1`
     (`exists_identifying_design_iff`): below this threshold an explicit PSD pair `(H, K)` with
     a shared nonzero scalar numerator agrees at *every* radius along every chosen line
     (`undersized_fixed_lines_psd_ambiguity`), while at or above it distinct positive Sidon-power
     directions `t ↦ (t ^ (2 ^ j))_j` separate every `d`-subset linearly and every
     `choose (d + 1) 2`-subset quadratically via Descartes' rule of signs
     (`positive_sidon_direction_design`, `sidon_identifies`).

## Prior Art & Attribution

- **Provenance:** `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **René Descartes**, *La Géométrie*, 1637 (Descartes' rule of signs for real polynomials,
    applied via Mathlib's `Polynomial.roots_countP_pos_le_signVariations` to prove sparse
    monomial separation on positive Sidon-power nodes).
  - **Simon Sidon**, "Ein Satz über trigonometrische Polynome und seine Anwendung in der Theorie
    der Fourier-Reihen," *Mathematische Annalen* 106:536–539, 1932 (distinct pairwise sums of
    lacunary exponent sets `2^i + 2^j`).
  - **Radu Balan, Pete Casazza & Dan Edidin**, "On signal reconstruction without phase,"
    *Applied and Computational Harmonic Analysis* 20(3):345–356, 2006 (complement property for
    masked quadratic measurement injectivity, generalized here to the mixed linear–quadratic
    complement property).
  - **Biao Zhang & Rico Sennrich**, "Root Mean Square Layer Normalization," *NeurIPS 2019*;
    **Noam Shazeer**, "GLU Variants Improve Transformer," arXiv:2002.05202, 2020 (Pre-RMSNorm
    and unit-sum gated linear unit architectures).
  - **Michael T. Pearce, Thomas Dooms, Alice Rigg, Jose M. Oramas & Lee Sharkey**, "Bilinear MLPs
    enable weight-based mechanistic interpretability," *ICLR 2025* (symmetric bilinear interaction
    operators and matrices for gated/bilinear MLP analysis).
- **Exact Contributions Beyond Prior Art:**
  - Establishes exact closure of stacked positive-offset normalized linear maps under a single
    `RadialForm` composition algebra (`RadialForm.eval_stack`), proves all-input uniqueness even on
    `ker A` (`radial_realization_unique`), characterizes visible-range finite quadratic tomography
    and surjectivity boundaries for singular normalization maps (`finite_visible_pullback_iff`,
    `finite_prenorm_reads_iff_visible_quadratic`, `ambient_identifiability_iff_surjective`) with an
    adaptive `< choose (n + 1) 2` query lower bound for scalar GLU antipodal oracles
    (`adaptive_scalar_glu_lower_bound`), and proves the exact fixed-line identifiability threshold
    `m ≥ choose (d + 1) 2 + d - 1` for unit-offset PSD radial realizations via the mixed complement
    equivalence (`mixed_complement_iff_identifies`), an all-radius PSD obstruction below the bound
    (`undersized_fixed_lines_psd_ambiguity`), and a deterministic positive Sidon-power design above
    it (`sidon_identifies`, `exists_identifying_design_iff`).

## Scope & Non-Claims

- **Positive offset & bias-free normalization:** Radial collapse (`RadialForm.eval_comp`,
  `two_normalized_linear_stages`) requires strictly positive denominator offsets (`0 < constant`,
  `0 < e₁, e₂`) and zero additive bias between stages. Exact antipodal GLU tomography
  (`prenorm_glu_residual_antipodal_collapse`, `finite_prenorm_reads_iff_visible_quadratic`)
  requires zero additive shift bias and a unit-sum gate `ψ z + ψ (-z) = 1`.
- **Unit-offset gauge fixing:** Multiplying `(A, c, Q)` by `(√λ • A, λ * c, λ • Q)` for `λ > 0`
  leaves `eval` unchanged; identifiability (`radial_realization_unique`, `two_radius_reconstruction`,
  `exists_identifying_design_iff`) fixes the gauge `constant = 1` and assumes `A ≠ 0` (since
  `A = 0` identically hides `Q`).
- **Fixed-line vs. adaptive radial probing:** The sharp threshold `choose (d + 1) 2 + d - 1`
  (`exists_identifying_design_iff`) governs non-adaptive fixed-line designs where the probe lines
  `v : Fin m → ℝ^d` are fixed in advance (with `t ∈ {1, 2}` sufficient above the bound and all
  radii `t ∈ ℝ` insufficient below it). Adaptive line selection or vector-valued outputs of rank
  `> 1` can reduce the required line count and are not ruled out by
  `undersized_fixed_lines_psd_ambiguity`.
- **Exact noiseless reads:** All algebraic inversion and tomography theorems assume exact
  real-valued evaluations; finite-precision conditioning of high-degree Sidon powers `t ^ (2 ^ j)`
  and noisy estimation rates are outside the scope of this formalization.
-/

set_option autoImplicit false

namespace StandaloneProofs.MechanisticInterpretability.RadialNormalizationCollapseAndVisibleQuadraticTomography

open scoped BigOperators
open Matrix

noncomputable section

/-! ## Section 1: Radial Normalization & Unit-Sum GLU Primitives -/

section NormalizationPrimitives

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- Positive-offset radial normalization denominator `σ(x) = √(ε + ‖x‖² / D)`. -/
def normScale (D eps : ℝ) (x : E) : ℝ :=
  Real.sqrt (eps + ‖x‖ ^ 2 / D)

/-- Radially normalized vector `ν(x) = σ(x)⁻¹ • x`. -/
def normVec (D eps : ℝ) (x : E) : E :=
  (normScale D eps x)⁻¹ • x

omit [NormedSpace ℝ E] in
theorem normScale_pos {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x : E) :
    0 < normScale D eps x :=
  Real.sqrt_pos.mpr (by positivity)

omit [NormedSpace ℝ E] in
theorem normScale_sq {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps) (x : E) :
    (normScale D eps x) ^ 2 = eps + ‖x‖ ^ 2 / D :=
  Real.sq_sqrt (by positivity)

omit [NormedSpace ℝ E] in
theorem normScale_neg (D eps : ℝ) (z : E) :
    normScale D eps (-z) = normScale D eps z := by
  unfold normScale
  rw [norm_neg]

theorem normVec_neg (D eps : ℝ) (z : E) :
    normVec D eps (-z) = -normVec D eps z := by
  unfold normVec
  rw [normScale_neg, smul_neg]

end NormalizationPrimitives

section GLUPrimitives

/-- A gate function `ψ : ℝ → ℝ` satisfies the unit-sum parity law `ψ z + ψ (-z) = 1`. -/
def UnitSumGate (ψ : ℝ → ℝ) : Prop :=
  ∀ z : ℝ, ψ z + ψ (-z) = 1

/-- The gated activation `z ↦ z * ψ z` induced by a gate `ψ : ℝ → ℝ`. -/
def gatedAct (ψ : ℝ → ℝ) (z : ℝ) : ℝ :=
  z * ψ z

section InnerProductGLU

variable {U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
  [NormedAddCommGroup D] [NormedSpace ℝ D]

/-- Single gated linear unit write `x ↦ (act ⟨w, x⟩ * ⟨u, x⟩) • d`. -/
def gluWrite (act : ℝ → ℝ) (w u : U) (d : D) (x : U) : D :=
  (act (inner ℝ w x) * inner ℝ u x) • d

/-- Single pure bilinear unit `x ↦ (⟨w, x⟩ * ⟨u, x⟩) • d`. -/
def bilinearUnit (w u : U) (d : D) (x : U) : D :=
  (inner ℝ w x * inner ℝ u x) • d

/-- Multi-neuron gated linear unit MLP over a finite index set `s`. -/
def gluMLP {J : Type*} (s : Finset J) (act : ℝ → ℝ) (w u : J → U) (d : J → D) (x : U) : D :=
  ∑ j ∈ s, gluWrite act (w j) (u j) (d j) x

/-- Multi-neuron pure bilinear MLP over a finite index set `s`. -/
def bilinearMLP {J : Type*} (s : Finset J) (w u : J → U) (d : J → D) (x : U) : D :=
  ∑ j ∈ s, bilinearUnit (w j) (u j) (d j) x

/-- Single-unit even-bilinear parity collapse for any unit-sum gate `ψ`. -/
theorem gluWrite_even_eq_bilinear {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (w u : U) (d : D) (x : U) :
    gluWrite (gatedAct ψ) w u d x + gluWrite (gatedAct ψ) w u d (-x) =
      bilinearUnit w u d x := by
  unfold gluWrite gatedAct bilinearUnit
  rw [inner_neg_right, inner_neg_right, ← add_smul]
  congr 1
  linear_combination (inner ℝ w x * inner ℝ u x) * hψ (inner ℝ w x)

/-- Multi-neuron even-bilinear parity collapse for any unit-sum gate `ψ`. -/
theorem glu_even_eq_bilinear {J : Type*} (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u : J → U) (d : J → D) (x : U) :
    gluMLP s (gatedAct ψ) w u d x + gluMLP s (gatedAct ψ) w u d (-x) =
      bilinearMLP s w u d x := by
  unfold gluMLP bilinearMLP
  rw [← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun j _ => gluWrite_even_eq_bilinear hψ (w j) (u j) (d j) x

/-- `bilinearMLP` is homogeneous of degree 2. -/
theorem bilinearMLP_smul {J : Type*} (s : Finset J) (w u : J → U) (d : J → D) (t : ℝ) (x : U) :
    bilinearMLP s w u d (t • x) = (t ^ 2) • bilinearMLP s w u d x := by
  unfold bilinearMLP bilinearUnit
  rw [Finset.smul_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_right, real_inner_smul_right, smul_smul]
  congr 1
  ring

end InnerProductGLU

section MatrixGLU

/-- Bias-free matrix GLU block `x ↦ W_d ((W_g x) ⊙ ψ(W_g x) ⊙ (W_u x))`. -/
def gluMatrix {m n p : ℕ} (ψ : ℝ → ℝ) (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) : Fin p → ℝ :=
  Wd.mulVec fun i => gatedAct ψ (Wg.mulVec x i) * Wu.mulVec x i

/-- Bias-free matrix bilinear block `x ↦ W_d ((W_g x) ⊙ (W_u x))`. -/
def bilinearMatrix {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) : Fin p → ℝ :=
  Wd.mulVec (Wg.mulVec x * Wu.mulVec x)

/-- Matrix-form even-bilinear collapse for every unit-sum gate `ψ`. -/
theorem gluMatrix_even_eq_bilinear {m n p : ℕ} {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) :
    gluMatrix ψ Wg Wu Wd x + gluMatrix ψ Wg Wu Wd (-x) = bilinearMatrix Wg Wu Wd x := by
  unfold gluMatrix bilinearMatrix
  rw [← Matrix.mulVec_add]
  congr 1; funext i
  simp only [Pi.add_apply, Pi.mul_apply, Matrix.mulVec_neg, Pi.neg_apply, gatedAct]
  linear_combination (Wg.mulVec x i * Wu.mulVec x i) * hψ (Wg.mulVec x i)

/-- Matrix polarization uniqueness: symmetric matrices with identical quadratic forms agree. -/
theorem symmetric_matrix_unique_of_quadratic_eq {n : ℕ} {H₁ H₂ : Matrix (Fin n) (Fin n) ℝ}
    (h₁ : H₁.IsSymm) (h₂ : H₂.IsSymm)
    (hquad : ∀ x : Fin n → ℝ, dotProduct x (H₁.mulVec x) = dotProduct x (H₂.mulVec x)) :
    H₁ = H₂ := by
  have hdiag : ∀ a : Fin n, H₁ a a = H₂ a a := fun a => by
    simpa [dotProduct, Matrix.mulVec, Pi.single_apply] using hquad (Pi.single a (1 : ℝ))
  ext a b
  have hexp : ∀ (H : Matrix (Fin n) (Fin n) ℝ), H.IsSymm →
      dotProduct (Pi.single a (1 : ℝ) + Pi.single b (1 : ℝ))
        (H.mulVec (Pi.single a (1 : ℝ) + Pi.single b (1 : ℝ))) =
      H a a + 2 * H a b + H b b := fun H hH => by
    rw [Matrix.mulVec_add, add_dotProduct, dotProduct_add, dotProduct_add]
    have hba : H b a = H a b := by
      simpa [Matrix.transpose_apply] using congrFun (congrFun hH a) b
    simp [dotProduct, Matrix.mulVec, Pi.single_apply, hba]; ring
  have hsum := hquad (Pi.single a (1 : ℝ) + Pi.single b (1 : ℝ))
  rw [hexp H₁ h₁, hexp H₂ h₂, hdiag a, hdiag b] at hsum; linarith

end MatrixGLU

section PreNormAndBilinearOperator

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Bias-free pre-norm normalized activation `x ↦ Γ (C x / σ(C x))`. -/
def prenormVec (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (x : E) : E :=
  Γ (normVec D eps (C x))

theorem prenormVec_eq_inv_scale_smul (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (x : E) :
    prenormVec D eps C Γ x = (normScale D eps (C x))⁻¹ • Γ (C x) := by
  unfold prenormVec normVec
  rw [map_smul]

theorem prenormVec_neg (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (x : E) :
    prenormVec D eps C Γ (-x) = -prenormVec D eps C Γ x := by
  unfold prenormVec
  rw [map_neg, normVec_neg, map_neg]

/-- Pre-norm GLU residual block `B(x) = x + GLU(Γ (C x / σ(C x)))`. -/
def prenormGLUResidual {J : Type*} (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (s : Finset J)
    (act : ℝ → ℝ) (w u d : J → E) (x : E) : E :=
  x + gluMLP s act w u d (prenormVec D eps C Γ x)

/-- Triple-cancellation identity: for bias-free pre-norm unit-sum GLU residual blocks,
`B(x) + B(-x)` cancels the skip connection, the gate nonlinearity `ψ`, and the normalization
square root simultaneously. -/
theorem prenorm_glu_residual_antipodal_collapse {J : Type*} {D eps : ℝ} (hD : 0 < D)
    (heps : 0 ≤ eps) (C Γ : E →ₗ[ℝ] E) (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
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
    rw [prenormVec_neg]
    abel
  rw [hskip, glu_even_eq_bilinear s hψ, prenormVec_eq_inv_scale_smul, bilinearMLP_smul,
    inv_pow, normScale_sq hD heps (C x)]

/-- Symmetric bilinear interaction operator `H_v : E →ₗ[ℝ] E` associated to readout direction `v`:
`H_v(x) = (1/2) ∑_{j ∈ s} ⟨v, d_j⟩ (⟨w_j, x⟩ u_j + ⟨u_j, x⟩ w_j)`. -/
def bilinearOp {J : Type*} (s : Finset J) (w u d : J → E) (v : E) : E →ₗ[ℝ] E :=
  ∑ j ∈ s, (inner ℝ v (d j) / 2) •
    ((innerSL ℝ (w j)).toLinearMap.smulRight (u j) +
      (innerSL ℝ (u j)).toLinearMap.smulRight (w j))

theorem bilinearOp_apply {J : Type*} (s : Finset J) (w u d : J → E) (v x : E) :
    bilinearOp s w u d v x =
      ∑ j ∈ s, (inner ℝ v (d j) / 2) •
        (inner ℝ (w j) x • u j + inner ℝ (u j) x • w j) := by
  simp [bilinearOp, LinearMap.sum_apply, LinearMap.smul_apply, LinearMap.add_apply,
    LinearMap.smulRight_apply]

/-- Exact symmetry of the bilinear interaction operator: `⟨H_v x, y⟩ = ⟨x, H_v y⟩`. -/
theorem bilinearOp_isSymmetric {J : Type*} (s : Finset J) (w u d : J → E) (v : E) :
    (bilinearOp s w u d v).IsSymmetric := fun x y => by
  rw [bilinearOp_apply, bilinearOp_apply, sum_inner, inner_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_left, real_inner_smul_right, inner_add_left, inner_add_right,
    real_inner_smul_left, real_inner_smul_left, real_inner_smul_right, real_inner_smul_right,
    real_inner_comm (u j) x, real_inner_comm (w j) x]
  ring

/-- Quadratic-form bridge: `⟨v, bilinearMLP s w u d x⟩ = ⟨x, bilinearOp s w u d v x⟩`. -/
theorem inner_bilinearMLP_eq_bilinearOp {J : Type*} (s : Finset J) (w u d : J → E) (v x : E) :
    inner ℝ v (bilinearMLP s w u d x) = inner ℝ x (bilinearOp s w u d v x) := by
  unfold bilinearMLP bilinearUnit
  rw [bilinearOp_apply, inner_sum, inner_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_right, real_inner_smul_right, inner_add_right,
    real_inner_smul_right, real_inner_smul_right,
    real_inner_comm x (u j), real_inner_comm x (w j)]
  ring

/-- Pre-norm residual block antipodal readout equals the scaled quadratic form of `bilinearOp`. -/
theorem inner_prenorm_antipodal_eq_bilinearOp {J : Type*} {D eps : ℝ} (hD : 0 < D)
    (heps : 0 ≤ eps) (C Γ : E →ₗ[ℝ] E) (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → E) (v x : E) :
    inner ℝ v (prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d x +
        prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (-x)) =
      (eps + ‖C x‖ ^ 2 / D)⁻¹ * inner ℝ (Γ (C x)) (bilinearOp s w u d v (Γ (C x))) := by
  rw [prenorm_glu_residual_antipodal_collapse hD heps C Γ s hψ,
    real_inner_smul_right, inner_bilinearMLP_eq_bilinearOp]

/-- Polarization uniqueness of symmetric operators from identical quadratic forms. -/
theorem symmetric_operator_unique_of_quadratic_eq {H₁ H₂ : E →ₗ[ℝ] E}
    (h₁ : H₁.IsSymmetric) (h₂ : H₂.IsSymmetric)
    (hquad : ∀ x : E, inner ℝ x (H₁ x) = inner ℝ x (H₂ x)) :
    H₁ = H₂ := by
  ext y
  have hbilin : ∀ x : E, inner ℝ x (H₁ y) = inner ℝ x (H₂ y) := fun x => by
    have hexp : ∀ (H : E →ₗ[ℝ] E), H.IsSymmetric →
        inner ℝ (x + y) (H (x + y)) = inner ℝ x (H x) + 2 * inner ℝ x (H y) + inner ℝ y (H y) :=
      fun H hH => by
        rw [map_add, inner_add_left, inner_add_right, inner_add_right,
          show inner ℝ y (H x) = inner ℝ x (H y) by rw [real_inner_comm (H x) y, hH x y]]
        ring
    have hxy := hquad (x + y)
    rw [hexp H₁ h₁, hexp H₂ h₂, hquad x, hquad y] at hxy
    linarith
  exact sub_eq_zero.mp ((inner_self_eq_zero (𝕜 := ℝ)).mp
    (by rw [inner_sub_right, hbilin (H₁ y - H₂ y), sub_self]))

end PreNormAndBilinearOperator

end GLUPrimitives

/-! ## Section 2: Multi-Stage Radial Normalization Collapse & All-Input Identifiability -/

section RadialCollapse

private theorem sqrt_comp_scale (a b r : ℝ) (ha : 0 < a) (hb : 0 < b) (hr : 0 ≤ r) :
    Real.sqrt (b + (Real.sqrt a)⁻¹ ^ 2 * r) * Real.sqrt a = Real.sqrt (b * a + r) := by
  rw [← Real.sqrt_mul (by positivity), inv_pow, Real.sq_sqrt ha.le]
  congr 1
  field_simp

/-- Two linear stages with positive-offset `normVec` collapse to a single radial denominator. -/
theorem two_normalized_linear_stages {E F H : Type*}
    [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]
    [NormedAddCommGroup H] [NormedSpace ℝ H]
    (A : E →ₗ[ℝ] F) (B : F →ₗ[ℝ] H)
    (D₁ D₂ e₁ e₂ : ℝ) (hD₁ : 0 < D₁) (hD₂ : 0 < D₂) (he₁ : 0 < e₁) (he₂ : 0 < e₂) (x : E) :
    B (normVec D₂ e₂ (A (normVec D₁ e₁ x))) =
    (Real.sqrt (e₂ * e₁ + e₂ * ‖x‖ ^ 2 / D₁ + ‖A x‖ ^ 2 / D₂))⁻¹ • B (A x) := by
  let a := e₁ + ‖x‖ ^ 2 / D₁
  have ha : 0 < a := by dsimp [a]; positivity
  let r := ‖A x‖ ^ 2 / D₂
  have hr : 0 ≤ r := by dsimp [r]; positivity
  have hc := sqrt_comp_scale a e₂ r ha he₂ hr
  simp only [normVec, normScale, map_smul, norm_smul, Real.norm_eq_abs, abs_inv,
    abs_of_nonneg (Real.sqrt_nonneg _), mul_pow, smul_smul]
  congr 1
  rw [← mul_inv]
  congr 1
  change Real.sqrt (e₂ + (Real.sqrt a)⁻¹ ^ 2 * ‖A x‖ ^ 2 / D₂) * Real.sqrt a = _
  rw [mul_div_assoc]
  exact hc.trans (by dsimp [a, r]; ring_nf)

/-- Coefficients of a positive-offset quadratic denominator and a linear numerator. -/
structure RadialForm (E F : Type*) [AddCommGroup E] [Module ℝ E] [AddCommGroup F] [Module ℝ F] where
  linear : E →ₗ[ℝ] F
  constant : ℝ
  quadratic : QuadraticForm ℝ E
  constant_pos : 0 < constant
  quadratic_nonneg : ∀ x, 0 ≤ quadratic x

namespace RadialForm

variable {E F H : Type*} [AddCommGroup E] [Module ℝ E] [AddCommGroup F] [Module ℝ F]
  [AddCommGroup H] [Module ℝ H]

/-- Evaluation `x ↦ (√(c + Q(x)))⁻¹ • A(x)` of a `RadialForm`. -/
def eval (f : RadialForm E F) (x : E) : F :=
  (Real.sqrt (f.constant + f.quadratic x))⁻¹ • f.linear x

/-- Exact composition of two `RadialForm`s: composes the linear numerators, multiplies the
positive offsets, and pulls back the outer quadratic form through the inner numerator. -/
def comp (g : RadialForm F H) (f : RadialForm E F) : RadialForm E H where
  linear := g.linear.comp f.linear
  constant := g.constant * f.constant
  quadratic := g.constant • f.quadratic + g.quadratic.comp f.linear
  constant_pos := mul_pos g.constant_pos f.constant_pos
  quadratic_nonneg x := add_nonneg (mul_nonneg g.constant_pos.le (f.quadratic_nonneg x))
    (g.quadratic_nonneg _)

/-- Composition keeps precisely the inner quadratic scaled by the outer constant plus the outer
quadratic pulled back by the inner numerator. -/
theorem eval_comp (g : RadialForm F H) (f : RadialForm E F) (x : E) :
    (g.comp f).eval x = g.eval (f.eval x) := by
  let a := f.constant + f.quadratic x
  have ha : 0 < a := add_pos_of_pos_of_nonneg f.constant_pos (f.quadratic_nonneg x)
  have hc := sqrt_comp_scale a g.constant (g.quadratic (f.linear x)) ha g.constant_pos
    (g.quadratic_nonneg _)
  simp only [eval, comp, LinearMap.comp_apply, QuadraticMap.add_apply, QuadraticMap.smul_apply,
    QuadraticMap.comp_apply, QuadraticMap.map_smul, map_smul, smul_eq_mul, smul_smul, ← sq]
  congr 1
  rw [← mul_inv]
  congr 1
  dsimp [a] at hc
  convert hc.symm using 2
  ring

/-- The identity `RadialForm` with `linear = id`, `constant = 1`, `quadratic = 0`. -/
def identity : RadialForm E E where
  linear := LinearMap.id
  constant := 1
  quadratic := 0
  constant_pos := zero_lt_one
  quadratic_nonneg _ := le_rfl

/-- Collapse a finite execution-order list of `RadialForm` stages into one `RadialForm`. -/
def stack : List (RadialForm E E) → RadialForm E E
  | [] => identity
  | f :: rest => (stack rest).comp f

/-- The effective numerator and quadratic recurrence exactly evaluate every finite stack.
Stages are listed in execution order. -/
theorem eval_stack (stages : List (RadialForm E E)) (x : E) :
    (stack stages).eval x = stages.foldl (fun y f => f.eval y) x := by
  induction stages generalizing x with
  | nil => simp [stack, identity, eval]
  | cons f rest ih => simpa only [stack, eval_comp, List.foldl_cons] using ih (f.eval x)

end RadialForm

/-- A `normVec` followed by a linear map is a `RadialForm` with quadratic cost `‖x‖² / D`. -/
def normLinear {E F : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    [AddCommGroup F] [Module ℝ F] (A : E →ₗ[ℝ] F) (D e : ℝ) (hD : 0 < D) (he : 0 < e) :
    RadialForm E F where
  linear := A
  constant := e
  quadratic := D⁻¹ • LinearMap.BilinMap.toQuadraticMap (innerₗ E)
  constant_pos := he
  quadratic_nonneg x := by
    change 0 ≤ D⁻¹ * inner ℝ x x
    rw [real_inner_self_eq_norm_sq]
    positivity

theorem normLinear_eval {E F : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    [AddCommGroup F] [Module ℝ F] (A : E →ₗ[ℝ] F) (D e : ℝ) (hD : 0 < D) (he : 0 < e) (x : E) :
    (normLinear A D e hD he).eval x = A (normVec D e x) := by
  simp only [normLinear, RadialForm.eval, normVec, normScale, map_smul, QuadraticMap.smul_apply,
    LinearMap.BilinMap.toQuadraticMap_apply, innerₗ_apply_apply, real_inner_self_eq_norm_sq,
    smul_eq_mul, div_eq_inv_mul]

section Uniqueness

variable {E F : Type*} [AddCommGroup E] [Module ℝ E] [NormedAddCommGroup F] [NormedSpace ℝ F]

private theorem squared_norm_cross {u v : ℝ} (hu : 0 < u) (hv : 0 < v) {a b : F}
    (h : (Real.sqrt u)⁻¹ • a = (Real.sqrt v)⁻¹ • b) :
    ‖a‖ ^ 2 * v = ‖b‖ ^ 2 * u := by
  have hn := congrArg (fun z : F => ‖z‖ ^ 2) h
  simp only [norm_smul, Real.norm_eq_abs, abs_inv, abs_of_nonneg (Real.sqrt_nonneg _),
    mul_pow, inv_pow, Real.sq_sqrt hu.le, Real.sq_sqrt hv.le] at hn
  field_simp at hn
  nlinarith

private theorem quadratic_parallelogram (Q : QuadraticForm ℝ E) (x y : E) :
    Q (x + y) + Q (x - y) = 2 * Q x + 2 * Q y := by
  obtain ⟨B, hB⟩ := Q.exists_companion
  rw [sub_eq_add_neg, hB, hB, Q.map_neg, map_neg]
  ring

/-- A nonzero linear numerator identifies the quadratic form even on its kernel.
The argument uses the two scales `x` and `2 • x` on every ray together with the parallelogram
identity to bridge across `ker A`. -/
theorem radial_realization_unique (A B : E →ₗ[ℝ] F) (Q R : QuadraticForm ℝ E)
    (hQ : ∀ x, 0 ≤ Q x) (hR : ∀ x, 0 ≤ R x)
    (h : ∀ x, (Real.sqrt (1 + Q x))⁻¹ • A x = (Real.sqrt (1 + R x))⁻¹ • B x) :
    A = B ∧ (A ≠ 0 → Q = R) := by
  have cross (x : E) : ‖A x‖ ^ 2 * (1 + R x) = ‖B x‖ ^ 2 * (1 + Q x) :=
    squared_norm_cross (by linarith [hQ x]) (by linarith [hR x]) (h x)
  have local_eq (x : E) : ‖A x‖ ^ 2 = ‖B x‖ ^ 2 ∧ (A x ≠ 0 → Q x = R x) := by
    have h₁ := cross x
    have h₂ := cross ((2 : ℝ) • x)
    simp only [map_smul, norm_smul, Real.norm_eq_abs, Q.map_smul, R.map_smul, smul_eq_mul,
      abs_of_pos (by norm_num : (0 : ℝ) < 2)] at h₂
    have hn : ‖A x‖ ^ 2 = ‖B x‖ ^ 2 := by linarith only [h₁, h₂]
    refine ⟨hn, fun hx => ?_⟩
    rw [← hn] at h₁
    have hp : 0 < ‖A x‖ ^ 2 := pow_pos (norm_pos_iff.mpr hx) _
    linarith only [mul_left_cancel₀ hp.ne' h₁]
  have hab : A = B := by
    ext x
    by_cases hx : A x = 0
    · have hn := (local_eq x).1
      rw [hx, norm_zero, zero_pow (by decide)] at hn
      have hz : ‖B x‖ = 0 := by nlinarith
      rw [hx, norm_eq_zero.mp hz]
    · have heq := h x
      rw [(local_eq x).2 hx] at heq
      have hr : 0 < 1 + R x := by linarith [hR x]
      exact (smul_right_inj (inv_ne_zero (Real.sqrt_pos.mpr hr).ne')).mp heq
  refine ⟨hab, fun ha => ?_⟩
  obtain ⟨y, hy⟩ : ∃ y, A y ≠ 0 := by
    by_contra! hn
    exact ha (LinearMap.ext hn)
  ext x
  by_cases hx : A x = 0
  · have hplus := (local_eq (x + y)).2 (by simpa [hx] using hy)
    have hminus := (local_eq (x - y)).2 (by simpa [hx] using hy)
    linarith only [quadratic_parallelogram Q x y, quadratic_parallelogram R x y,
      hplus, hminus, (local_eq y).2 hy]
  · exact (local_eq x).2 hx

end Uniqueness

end RadialCollapse

/-! ## Section 3: Finite Antipodal & Visible-Range Quadratic Tomography -/

section VisibleQuadraticTomography

/-- The probe indexed by an unordered pair; a repeated index gives twice its basis vector. -/
def pairProbe {n : ℕ} : Sym2 (Fin n) → (Fin n → ℝ) :=
  Sym2.lift ⟨fun i j => Pi.single i 1 + Pi.single j 1, fun _ _ => add_comm _ _⟩

private theorem basisPair_read {n : ℕ} (H : Matrix (Fin n) (Fin n) ℝ) (hH : H.IsSymm)
    (i j : Fin n) :
    dotProduct (pairProbe s(i, j)) (H.mulVec (pairProbe s(i, j))) =
      H i i + 2 * H i j + H j j := by
  simp only [pairProbe, Sym2.lift_mk, Matrix.mulVec_add, add_dotProduct, dotProduct_add]
  have hji : H j i = H i j := congrFun (congrFun hH i) j
  simp [dotProduct, Matrix.mulVec, Pi.single_apply, hji]
  ring

/-- Exact reconstruction on a fixed collection of `choose (n + 1) 2` scalar antipodal reads. -/
theorem symmetric_matrix_eq_iff_pair_reads {n : ℕ} {H K : Matrix (Fin n) (Fin n) ℝ}
    (hH : H.IsSymm) (hK : K.IsSymm) :
    (∀ a : Sym2 (Fin n), dotProduct (pairProbe a) (H.mulVec (pairProbe a)) =
      dotProduct (pairProbe a) (K.mulVec (pairProbe a))) ↔ H = K := by
  constructor
  · intro heq
    have pair (i j : Fin n) := heq s(i, j)
    simp only [basisPair_read H hH, basisPair_read K hK] at pair
    ext i j
    linarith [pair i i, pair j j, pair i j]
  · rintro rfl _
    rfl

/-- Linear observation map on the independent coefficients of a symmetric matrix. -/
private def sampleMap {n k : ℕ} (points : Fin k → Fin n → ℝ) :
    (Sym2 (Fin n) → ℝ) →ₗ[ℝ] (Fin k → ℝ) :=
  LinearMap.pi fun t => ∑ i : Fin n, ∑ j : Fin n,
    (points t i * points t j) • LinearMap.proj (R := ℝ) (φ := fun _ : Sym2 (Fin n) => ℝ) s(i, j)

private def coeffMatrix {n : ℕ} (a : Sym2 (Fin n) → ℝ) : Matrix (Fin n) (Fin n) ℝ :=
  Matrix.of fun i j => a s(i, j)

private theorem coeffMatrix_symm {n : ℕ} (a : Sym2 (Fin n) → ℝ) : (coeffMatrix a).IsSymm := by
  ext i j
  exact congrArg a Sym2.eq_swap

private theorem sampleMap_eq {n k : ℕ} (points : Fin k → Fin n → ℝ) (a : Sym2 (Fin n) → ℝ)
    (t : Fin k) :
    sampleMap points a t = dotProduct (points t) ((coeffMatrix a).mulVec (points t)) := by
  simp only [sampleMap, LinearMap.pi_apply, LinearMap.sum_apply, LinearMap.smul_apply,
    LinearMap.proj_apply, smul_eq_mul, dotProduct, Matrix.mulVec, coeffMatrix, Matrix.of_apply,
    Finset.mul_sum]
  exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring

/-- A nonzero symmetric matrix can evade any strictly undersized fixed list of scalar reads. -/
theorem exists_invisible_symmetric_matrix {n k : ℕ} (hk : k < (n + 1).choose 2)
    (points : Fin k → Fin n → ℝ) :
    ∃ H : Matrix (Fin n) (Fin n) ℝ, H.IsSymm ∧ H ≠ 0 ∧
      ∀ t, dotProduct (points t) (H.mulVec (points t)) = 0 := by
  have hnot : ¬ Function.Injective (sampleMap points) := by
    intro hinj
    have hd := LinearMap.finrank_le_finrank_of_injective hinj
    simp only [Module.finrank_fintype_fun_eq_card, Sym2.card, Fintype.card_fin] at hd
    omega
  classical
  rw [Function.Injective] at hnot
  push Not at hnot
  obtain ⟨a, b, hab, hne⟩ := hnot
  refine ⟨coeffMatrix (a - b), coeffMatrix_symm _, ?_, fun t => ?_⟩
  · intro hzero
    apply hne
    funext z
    induction z using Sym2.inductionOn with
    | _ i j =>
      exact sub_eq_zero.mp (congrFun (congrFun hzero i) j)
  · rw [← sampleMap_eq, map_sub, hab, sub_self]
    rfl

/-- One output and identity gate weights realize the quadratic read of any up matrix. -/
theorem scalar_glu_even_eq_quadratic {n : ℕ} {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (W : Matrix (Fin n) (Fin n) ℝ) (x : Fin n → ℝ) :
    dotProduct (fun _ : Fin 1 => (1 : ℝ))
      (gluMatrix ψ 1 W (fun _ _ => 1) x + gluMatrix ψ 1 W (fun _ _ => 1) (-x)) =
      dotProduct x (W.mulVec x) := by
  rw [gluMatrix_even_eq_bilinear hψ]
  simp [bilinearMatrix, Matrix.mulVec, dotProduct]

/-- Adaptive lower bound for the actual GLU scalar antipodal oracle: on its all-zero history the
policy chooses a fixed path, and fewer than `choose (n + 1) 2` queries leave a nonzero quadratic
invisible. -/
theorem adaptive_scalar_glu_lower_bound {n k : ℕ} (hk : k < (n + 1).choose 2)
    (next : List ℝ → Fin n → ℝ) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) :
    ∃ W : Matrix (Fin n) (Fin n) ℝ,
      let read := fun x : Fin n → ℝ => dotProduct (fun _ : Fin 1 => (1 : ℝ))
        (gluMatrix ψ 1 W (fun _ _ => 1) x + gluMatrix ψ 1 W (fun _ _ => 1) (-x))
      (∀ t < k, read (next (List.replicate t 0)) = 0) ∧ ∃ y, read y ≠ 0 := by
  let points := fun t : Fin k => next (List.replicate t.val 0)
  obtain ⟨W, hsym, hnz, hreads⟩ := exists_invisible_symmetric_matrix hk points
  refine ⟨W, ?_⟩
  dsimp only
  simp only [scalar_glu_even_eq_quadratic hψ]
  refine ⟨fun t ht => hreads ⟨t, ht⟩, ?_⟩
  by_contra! h
  apply hnz
  exact symmetric_matrix_unique_of_quadratic_eq hsym (by simp [Matrix.IsSymm])
    (fun x => by simpa using h x)

section VisibleRange

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

private theorem quad_add (H : E →ₗ[ℝ] E) (hs : H.IsSymmetric) (u v : E) :
    inner ℝ (u + v) (H (u + v)) =
      inner ℝ u (H u) + 2 * inner ℝ u (H v) + inner ℝ v (H v) := by
  rw [map_add, inner_add_left, inner_add_right, inner_add_right,
    show inner ℝ v (H u) = inner ℝ u (H v) by rw [real_inner_comm (H u) v, hs u v]]
  ring

/-- Finite pair sums recover precisely the visible bilinear pullback, including when the
normalization map is singular. The transformed probes may be linearly dependent. -/
theorem finite_visible_pullback_iff {n : ℕ} (T : E →ₗ[ℝ] E) (p : Fin n → E)
    (hspan : Submodule.span ℝ (Set.range (fun i => T (p i))) = LinearMap.range T)
    {H K : E →ₗ[ℝ] E} (hH : H.IsSymmetric) (hK : K.IsSymmetric) :
    (∀ i j, let z := T (p i + p j); inner ℝ z (H z) = inner ℝ z (K z)) ↔
      ∀ x y : E, inner ℝ (T x) (H (T y)) = inner ℝ (T x) (K (T y)) := by
  constructor
  · intro hp x y
    simp only [map_add T, quad_add H hH, quad_add K hK] at hp
    have hx : T x ∈ Submodule.span ℝ (Set.range (fun i => T (p i))) := by
      rw [hspan]
      exact ⟨x, rfl⟩
    have hy : T y ∈ Submodule.span ℝ (Set.range (fun i => T (p i))) := by
      rw [hspan]
      exact ⟨y, rfl⟩
    apply Submodule.span_induction₂ (p := fun u v _ _ =>
      inner ℝ u (H v) = inner ℝ u (K v)) _ _ _ _ _ _ _ hx hy
    · rintro _ _ ⟨i, rfl⟩ ⟨j, rfl⟩
      linarith [hp i i, hp j j, hp i j]
    · simp
    · simp
    · intro _ _ _ _ _ _ h₁ h₂
      simp only [inner_add_left, h₁, h₂]
    · intro _ _ _ _ _ _ h₁ h₂
      simp only [map_add, inner_add_right, h₁, h₂]
    · intro _ _ _ _ _ h
      simp only [real_inner_smul_left, h]
    · intro _ _ _ _ _ h
      simp only [map_smul, real_inner_smul_right, h]
  · exact fun h i j => h (p i + p j) (p i + p j)

/-- A scalar antipodal read of the actual pre-normalized residual block. -/
def prenormRead {J : Type*} (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (s : Finset J)
    (ψ : ℝ → ℝ) (w u d : J → E) (v x : E) : ℝ :=
  inner ℝ v (prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d x +
    prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (-x))

/-- Complete characterization for two bias-free pre-normalized GLUs with the same known
normalization: agreement on finite pair-sum reads is equivalent to agreement of their visible
symmetric bilinear operators on `range (Γ ∘ C)`. -/
theorem finite_prenorm_reads_iff_visible_quadratic {n : ℕ} {J J' : Type*} {D eps : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (C Γ : E →ₗ[ℝ] E) (p : Fin n → E)
    (hspan : Submodule.span ℝ (Set.range (fun i => Γ (C (p i)))) = LinearMap.range (Γ.comp C))
    (s : Finset J) (s' : Finset J') {ψ ψ' : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (hψ' : UnitSumGate ψ') (w u d : J → E) (w' u' d' : J' → E) (v : E) :
    (∀ i j, prenormRead D eps C Γ s ψ w u d v (p i + p j) =
      prenormRead D eps C Γ s' ψ' w' u' d' v (p i + p j)) ↔
      ∀ x y : E, inner ℝ (Γ (C x)) (bilinearOp s w u d v (Γ (C y))) =
        inner ℝ (Γ (C x)) (bilinearOp s' w' u' d' v (Γ (C y))) := by
  have equivalence := finite_visible_pullback_iff (Γ.comp C) p hspan
    (bilinearOp_isSymmetric s w u d v) (bilinearOp_isSymmetric s' w' u' d' v)
  refine Iff.trans ?_ equivalence
  have hpos (z : E) : (eps + ‖C z‖ ^ 2 / D)⁻¹ ≠ 0 := by positivity
  simp only [prenormRead, inner_prenorm_antipodal_eq_bilinearOp hD heps.le C Γ s hψ,
    inner_prenorm_antipodal_eq_bilinearOp hD heps.le C Γ s' hψ', LinearMap.comp_apply,
    mul_right_inj' (hpos _)]

/-- An orthogonal hidden direction gives a rank-one symmetric ambiguity invisible on every input. -/
theorem orthogonal_direction_invisible (T : E →ₗ[ℝ] E) {z : E} (hz : z ≠ 0)
    (horth : ∀ x, inner ℝ z (T x) = 0) :
    ∃ H : E →ₗ[ℝ] E, H.IsSymmetric ∧
      (∀ x y, inner ℝ (T x) (H (T y)) = 0) ∧ inner ℝ z (H z) ≠ 0 := by
  refine ⟨(innerSL ℝ z).toLinearMap.smulRight z, ?_, ?_, ?_⟩
  · intro u v
    simp only [LinearMap.smulRight_apply, ContinuousLinearMap.coe_coe, innerSL_apply_apply,
      real_inner_smul_left, real_inner_smul_right]
    rw [real_inner_comm u z, mul_comm]
  · intro x y
    simp [horth]
  · simp [real_inner_smul_right, hz]

/-- In finite dimension, all-input visible quadratic reads identify every symmetric ambient
operator if and only if the known normalization map is surjective. -/
theorem ambient_identifiability_iff_surjective [FiniteDimensional ℝ E] (T : E →ₗ[ℝ] E) :
    (∀ H K : E →ₗ[ℝ] E, H.IsSymmetric → K.IsSymmetric →
      (∀ x, inner ℝ (T x) (H (T x)) = inner ℝ (T x) (K (T x))) → H = K) ↔
      Function.Surjective T := by
  constructor
  · intro hall
    by_contra h
    have hproper : LinearMap.range T ≠ ⊤ := fun ht => h (LinearMap.range_eq_top.mp ht)
    have horth : (LinearMap.range T)ᗮ ≠ ⊥ :=
      fun hz => hproper (Submodule.orthogonal_eq_bot_iff.mp hz)
    obtain ⟨z, hz, hnz⟩ := (Submodule.ne_bot_iff _).mp horth
    obtain ⟨H, hH, hzero, hsep⟩ := orthogonal_direction_invisible T hnz
      (fun x => by rw [real_inner_comm]; exact hz (T x) ⟨x, rfl⟩)
    have hEq := hall H 0 hH (by intro u v; simp) (fun x => by simpa using hzero x x)
    simp [hEq] at hsep
  · intro hsurj H K hH hK hreads
    apply symmetric_operator_unique_of_quadratic_eq hH hK
    intro y
    obtain ⟨x, rfl⟩ := hsurj y
    exact hreads x

end VisibleRange

end VisibleQuadraticTomography

/-! ## Section 4: Two-Radius Inversion, Hyperplane Erasure & Sharp Sidon-Power Fixed-Line Design -/

section RadialProbeDesign

section Recovery

variable {E F : Type*} [AddCommGroup E] [Module ℝ E] [NormedAddCommGroup F] [NormedSpace ℝ F]

/-- The unit-constant representative of a radial realization: `x ↦ (√(1 + Q x))⁻¹ • A x`. -/
def read (A : E →ₗ[ℝ] F) (Q : QuadraticForm ℝ E) (x : E) : F :=
  (Real.sqrt (1 + Q x))⁻¹ • A x

theorem read_eq_eval (f : RadialForm E F) (hc : f.constant = 1) (x : E) :
    read f.linear f.quadratic x = f.eval x := by
  simp only [read, RadialForm.eval, hc]

theorem read_eq_zero_iff (A : E →ₗ[ℝ] F) (Q : QuadraticForm ℝ E) (hQ : ∀ x, 0 ≤ Q x) (x : E) :
    read A Q x = 0 ↔ A x = 0 := by
  have hp : 0 < 1 + Q x := by linarith [hQ x]
  simp [read, (Real.sqrt_pos.mpr hp).ne']

private theorem read_norm_sq (A : E →ₗ[ℝ] F) (Q : QuadraticForm ℝ E) (hQ : ∀ x, 0 ≤ Q x)
    (x : E) : ‖read A Q x‖ ^ 2 = ‖A x‖ ^ 2 / (1 + Q x) := by
  have hp : 0 < 1 + Q x := by linarith [hQ x]
  simp only [read, norm_smul, Real.norm_eq_abs, abs_inv, abs_of_nonneg (Real.sqrt_nonneg _),
    mul_pow, inv_pow, Real.sq_sqrt hp.le, div_eq_inv_mul]

/-- Algebraic inversion from two radii `v` and `2 • v`. The strict inequality `u < w` is the
nonzero denominator certificate for both fields of the recovered pair `(Q v, A v)`. -/
theorem two_radius_reconstruction (A : E →ₗ[ℝ] F) (Q : QuadraticForm ℝ E)
    (hQ : ∀ x, 0 ≤ Q x) (v : E) (hv : A v ≠ 0) :
    let u := ‖read A Q v‖ ^ 2
    let w := ‖read A Q ((2 : ℝ) • v)‖ ^ 2
    u < w ∧ Q v = (4 * u - w) / (4 * (w - u)) ∧
      A v = Real.sqrt (3 * w / (4 * (w - u))) • read A Q v := by
  intro u w
  let q := Q v
  let s := ‖A v‖ ^ 2
  have hs : 0 < s := pow_pos (norm_pos_iff.mpr hv) _
  have hq : 0 ≤ q := hQ v
  have h₁ : 0 < 1 + q := by linarith
  have h₂ : 0 < 1 + 4 * q := by linarith
  have hu : u = s / (1 + q) := read_norm_sq A Q hQ v
  have hw : w = 4 * s / (1 + 4 * q) := by
    dsimp [w, s, q]
    rw [read_norm_sq A Q hQ, map_smul, Q.map_smul, norm_smul, Real.norm_eq_abs, smul_eq_mul]
    norm_num
    ring
  have hd : w - u = 3 * s / ((1 + 4 * q) * (1 + q)) := by
    rw [hu, hw]
    field_simp
    ring
  have hwpos : 0 < w - u := hd ▸ div_pos (by positivity) (mul_pos h₂ h₁)
  have hdpos : 0 < 4 * (w - u) := by positivity
  have key : 3 * w / (4 * (w - u)) = 1 + q := by
    apply (div_eq_iff hdpos.ne').mpr
    rw [hd, hw]
    field_simp
  refine ⟨sub_pos.mp hwpos, (eq_div_iff hdpos.ne').mpr ?_, ?_⟩
  · change q * _ = _
    rw [hd, hu, hw]
    field_simp
    ring
  · rw [key, read, smul_smul]
    simp [q, (Real.sqrt_pos.mpr h₁).ne']

private theorem pair_identifies (A B : E →ₗ[ℝ] F) (Q R : QuadraticForm ℝ E)
    (hQ : ∀ x, 0 ≤ Q x) (hR : ∀ x, 0 ≤ R x) (v : E)
    (h₁ : read A Q v = read B R v)
    (h₂ : read A Q ((2 : ℝ) • v) = read B R ((2 : ℝ) • v)) :
    A v = B v ∧ (A v ≠ 0 → Q v = R v) := by
  have hz := (read_eq_zero_iff A Q hQ v).symm.trans
    (h₁ ▸ read_eq_zero_iff B R hR v)
  by_cases hv : A v = 0
  · exact ⟨hv.trans (hz.mp hv).symm, fun h => (h hv).elim⟩
  · have ha := two_radius_reconstruction A Q hQ v hv
    have hb := two_radius_reconstruction B R hR v (mt hz.mpr hv)
    dsimp only at ha hb
    rw [h₁, h₂] at ha
    exact ⟨ha.2.2.trans hb.2.2.symm, fun _ => ha.2.1.trans hb.2.1.symm⟩

/-- Two radii on each probe recover a nonzero numerator and its quadratic cost whenever the
visible observations surviving every linear hyperplane erasure determine the quadratic form. -/
theorem hyperplane_erasure_recovery {m : ℕ} (v : Fin m → E)
    (hspan : Submodule.span ℝ (Set.range v) = ⊤)
    (hdesign : ∀ (l : E →ₗ[ℝ] ℝ), l ≠ 0 → ∀ Q R : QuadraticForm ℝ E,
      (∀ i, l (v i) ≠ 0 → Q (v i) = R (v i)) → Q = R)
    (A B : E →ₗ[ℝ] F) (Q R : QuadraticForm ℝ E) (hA : A ≠ 0)
    (hQ : ∀ x, 0 ≤ Q x) (hR : ∀ x, 0 ≤ R x)
    (h : ∀ i (t : ℝ), (t = 1 ∨ t = 2) → read A Q (t • v i) = read B R (t • v i)) :
    A = B ∧ Q = R := by
  have observe (i : Fin m) := pair_identifies A B Q R hQ hR (v i)
    (by simpa using h i 1 (Or.inl rfl)) (h i 2 (Or.inr rfl))
  refine ⟨LinearMap.ext_on_range hspan (fun i => (observe i).1), ?_⟩
  obtain ⟨y, hy⟩ : ∃ y, A y ≠ 0 := by
    by_contra! hall
    exact hA (LinearMap.ext hall)
  obtain ⟨l, hl⟩ := Module.Projective.exists_dual_ne_zero ℝ hy
  have hn : l.comp A ≠ 0 := fun hzero => hl (congrArg (fun f : E →ₗ[ℝ] ℝ => f y) hzero)
  apply hdesign (l.comp A) hn
  intro i hi
  apply (observe i).2
  intro hzero
  exact hi (by simp [hzero])

end Recovery

section FiniteCoordinates

private abbrev Vec (d : ℕ) := Fin d → ℝ
private abbrev Mat (d : ℕ) := Matrix (Fin d) (Fin d) ℝ

private theorem gram_nonnegative {d : ℕ} (M : Mat d) (x : Vec d) :
    0 ≤ dotProduct x ((M.transpose * M).mulVec x) := by
  rw [← mulVec_mulVec, dotProduct_mulVec, vecMul_transpose]
  exact Finset.sum_nonneg fun _ _ => mul_self_nonneg _

/-- A nonzero signed symmetric ambiguity is, up to a fixed factor of `4`, the difference of two
positive semidefinite quadratic costs. This keeps both candidate radial functions physical. -/
private theorem psd_ambiguity {d : ℕ} {J : Mat d} (hs : J.IsSymm) (hj : J ≠ 0) :
    ∃ H K : Mat d, H.IsSymm ∧ K.IsSymm ∧ H ≠ K ∧
      (∀ x, 0 ≤ dotProduct x (H.mulVec x)) ∧ (∀ x, 0 ≤ dotProduct x (K.mulVec x)) ∧
      ∀ x, dotProduct x (J.mulVec x) = 0 →
        dotProduct x (H.mulVec x) = dotProduct x (K.mulVec x) := by
  let H := (1 + J).transpose * (1 + J)
  let K := (1 - J).transpose * (1 - J)
  have hd : H - K = J + J + J + J := by
    dsimp [H, K]
    rw [transpose_add, transpose_sub, transpose_one, hs.eq]
    noncomm_ring
  refine ⟨H, K, isSymm_transpose_mul_self _, isSymm_transpose_mul_self _, ?_,
    gram_nonnegative _, gram_nonnegative _, ?_⟩
  · intro he
    rw [he, sub_self] at hd
    apply hj
    ext i j
    have hentry := congrArg (fun M : Mat d => M i j) hd
    simp only [Matrix.zero_apply, Matrix.add_apply] at hentry ⊢
    linarith
  · intro x hx
    have hval := congrArg (fun M : Mat d => dotProduct x (M.mulVec x)) hd
    simpa only [sub_mulVec, dotProduct_sub, add_mulVec, dotProduct_add, hx, add_zero,
      sub_eq_zero] using hval

private theorem linear_vanishing {d m : ℕ} (v : Fin m → Vec d) (S : Finset (Fin m))
    (hc : S.card < d) :
    ∃ a : Vec d, a ≠ 0 ∧ ∀ i ∈ S, dotProduct a (v i) = 0 := by
  let P : Vec d →ₗ[ℝ] (S → ℝ) := LinearMap.pi fun i => dotProductEquiv ℝ (Fin d) (v i)
  have hn : ¬ Function.Injective P := by
    intro hi
    have hdim := LinearMap.finrank_le_finrank_of_injective hi
    simp only [Module.finrank_fintype_fun_eq_card, Fintype.card_fin, Fintype.card_coe] at hdim
    omega
  rw [Function.Injective] at hn
  push Not at hn
  obtain ⟨a, b, heq, hne⟩ := hn
  refine ⟨a - b, sub_ne_zero.mpr hne, ?_⟩
  intro i hi
  rw [dotProduct_comm, dotProduct_sub]
  exact sub_eq_zero.mpr (congrFun heq ⟨i, hi⟩)

/-- Mixed linear–quadratic complement property: every split `(S, Sᶜ)` of the probe roster either
separates linear numerators on `S` or separates symmetric quadratic forms on `Sᶜ`. -/
def MixedComplement {d m : ℕ} (v : Fin m → Vec d) : Prop :=
  ∀ S : Finset (Fin m),
    (∀ w : Vec d, (∀ i ∈ S, dotProduct (v i) w = 0) → w = 0) ∨
    (∀ J : Mat d, J.IsSymm → (∀ i ∈ Sᶜ, dotProduct (v i) (J.mulVec (v i)) = 0) → J = 0)

/-- Fixed-roster identifiability of nonzero-numerator unit-offset PSD radial models from two radii
`t ∈ {1, 2}` on each probe line. -/
def Identifies {d m : ℕ} (v : Fin m → Vec d) : Prop :=
  ∀ (a b : Vec d) (H K : Mat d), a ≠ 0 → H.IsSymm → K.IsSymm →
    (∀ x, 0 ≤ dotProduct x (H.mulVec x)) → (∀ x, 0 ≤ dotProduct x (K.mulVec x)) →
    (∀ (i : Fin m) (t : ℝ), (t = 1 ∨ t = 2) → let x := t • v i
      dotProduct a x / Real.sqrt (1 + dotProduct x (H.mulVec x)) =
      dotProduct b x / Real.sqrt (1 + dotProduct x (K.mulVec x))) → a = b ∧ H = K

private theorem matrix_quadratic_apply {d : ℕ} (H : Mat d) (x : Vec d) :
    H.toQuadraticForm' x = dotProduct x (H.mulVec x) := by
  simp [Matrix.toQuadraticForm', Matrix.toLinearMap₂'_apply']

private theorem scalar_probe {d : ℕ} (a : Vec d) (H : Mat d) (x : Vec d) :
    read (dotProductEquiv ℝ (Fin d) a) H.toQuadraticForm' x =
      dotProduct a x / Real.sqrt (1 + dotProduct x (H.mulVec x)) := by
  rw [read, matrix_quadratic_apply, div_eq_inv_mul]
  rfl

private theorem equal_on_split {d m : ℕ} (v : Fin m → Vec d) (S : Finset (Fin m)) (a : Vec d)
    (H K : Mat d)
    (hzero : ∀ i ∈ S, dotProduct a (v i) = 0)
    (hsame : ∀ i ∈ Sᶜ, dotProduct (v i) (H.mulVec (v i)) = dotProduct (v i) (K.mulVec (v i))) :
    ∀ (i : Fin m) (t : ℝ), let x := t • v i
      dotProduct a x / Real.sqrt (1 + dotProduct x (H.mulVec x)) =
      dotProduct a x / Real.sqrt (1 + dotProduct x (K.mulVec x)) := by
  intro i t x
  by_cases hi : i ∈ S
  · simp [x, dotProduct_smul, hzero i hi]
  · simp only [x, mulVec_smul, smul_dotProduct, dotProduct_smul,
      hsame i (Finset.mem_compl.mpr hi)]

/-- Exact fixed-roster criterion, including positive-semidefinite costs and rank-one scalar
outputs: `MixedComplement v ↔ Identifies v`. -/
theorem mixed_complement_iff_identifies {d m : ℕ} (hd : 0 < d) (v : Fin m → Vec d) :
    MixedComplement v ↔ Identifies v := by
  classical
  constructor
  · intro design a b H K ha hH hK hpH hpK hobs
    have ray (i : Fin m) :
        dotProduct a (v i) = dotProduct b (v i) ∧
        (dotProduct a (v i) ≠ 0 → dotProduct (v i) (H.mulVec (v i)) =
          dotProduct (v i) (K.mulVec (v i))) := by
      have hh (t : ℝ) (ht : t = 1 ∨ t = 2) :
          read (dotProductEquiv ℝ (Fin d) a) H.toQuadraticForm' (t • v i) =
          read (dotProductEquiv ℝ (Fin d) b) K.toQuadraticForm' (t • v i) := by
        simpa only [scalar_probe] using hobs i t ht
      have h := pair_identifies (dotProductEquiv ℝ (Fin d) a) (dotProductEquiv ℝ (Fin d) b)
        H.toQuadraticForm' K.toQuadraticForm' (by simpa only [matrix_quadratic_apply] using hpH)
        (by simpa only [matrix_quadratic_apply] using hpK) (v i)
        (by simpa using hh 1 (Or.inl rfl)) (hh 2 (Or.inr rfl))
      have dot (w : Vec d) : dotProductEquiv ℝ (Fin d) w (v i) = dotProduct w (v i) := rfl
      simpa only [matrix_quadratic_apply, dot] using h
    have hab : a = b := by
      rcases design Finset.univ with hlin | hquad
      · apply sub_eq_zero.mp
        apply hlin (a - b)
        intro i _
        rw [dotProduct_comm, sub_dotProduct, (ray i).1, sub_self]
      · have h1 := hquad 1 Matrix.isSymm_one (by simp)
        let j : Fin d := ⟨0, hd⟩
        have he := congrArg (fun M : Mat d => M j j) h1
        simp at he
    refine ⟨hab, sub_eq_zero.mp ?_⟩
    let S := Finset.univ.filter fun i => dotProduct a (v i) = 0
    rcases design S with hlin | hquad
    · exact (ha (hlin a (fun i hi => (dotProduct_comm ..).trans (Finset.mem_filter.mp hi).2))).elim
    · apply hquad (H - K) (hH.sub hK)
      intro i hi
      have hv : dotProduct a (v i) ≠ 0 := fun he => Finset.mem_compl.mp hi
        (Finset.mem_filter.mpr ⟨Finset.mem_univ _, he⟩)
      rw [sub_mulVec, dotProduct_sub, (ray i).2 hv, sub_self]
  · intro recover S
    by_contra hbad
    push Not at hbad
    obtain ⟨⟨a, hzero, ha⟩, J, hJ, hjv, hnJ⟩ := hbad
    obtain ⟨H, K, hsH, hsK, hne, hpH, hpK, hagree⟩ := psd_ambiguity hJ hnJ
    have hall := equal_on_split v S a H K (fun i hi => (dotProduct_comm ..).trans (hzero i hi))
      (fun i hi => hagree _ (hjv i hi))
    exact hne (recover a a H K ha hsH hsK hpH hpK (fun i t _ => hall i t)).2

/-- A roster smaller than `choose (d + 1) 2 + d - 1` cannot identify a unit-offset PSD radial
realization. The same nonzero scalar numerator in both models hides the ambiguity at every radius
`t : ℝ` on every chosen line. -/
theorem undersized_fixed_lines_psd_ambiguity {d m : ℕ} (hd : 0 < d)
    (hm : m < (d + 1).choose 2 + d - 1) (v : Fin m → Vec d) :
    ∃ (a : Vec d) (H K : Mat d), a ≠ 0 ∧ H.IsSymm ∧ K.IsSymm ∧ H ≠ K ∧
      (∀ x, 0 ≤ dotProduct x (H.mulVec x)) ∧ (∀ x, 0 ≤ dotProduct x (K.mulVec x)) ∧
      ∀ (i : Fin m) (t : ℝ), let x := t • v i
        dotProduct a x / Real.sqrt (1 + dotProduct x (H.mulVec x)) =
        dotProduct a x / Real.sqrt (1 + dotProduct x (K.mulVec x)) := by
  classical
  obtain ⟨S, _, hS⟩ := Finset.exists_subset_card_eq (s := (Finset.univ : Finset (Fin m)))
    (show min m (d - 1) ≤ Finset.univ.card from by simp)
  obtain ⟨a, ha, hzero⟩ := linear_vanishing v S (by omega)
  have hshort : Fintype.card (↥(Sᶜ) : Type) < (d + 1).choose 2 := by
    rw [Fintype.card_coe, Finset.card_compl, Fintype.card_fin]
    have hpos : 0 < (d + 1).choose 2 := Nat.choose_pos (by omega)
    omega
  let e := Fintype.equivFin (↥(Sᶜ) : Type)
  obtain ⟨J, hJ, hnJ, hvanish⟩ :=
    exists_invisible_symmetric_matrix hshort (fun j => v (e.symm j))
  obtain ⟨H, K, hsH, hsK, hne, hpH, hpK, hagree⟩ := psd_ambiguity hJ hnJ
  refine ⟨a, H, K, ha, hsH, hsK, hne, hpH, hpK, ?_⟩
  apply equal_on_split v S a H K hzero
  intro i hic
  apply hagree
  simpa using hvanish (e ⟨i, hic⟩)

private theorem variations_lt_support (P : Polynomial ℝ) (hp : P ≠ 0) :
    P.signVariations < P.support.card := by
  by_cases he : P.eraseLead = 0
  · have hm := P.eraseLead_add_monomial_natDegree_leadingCoeff
    rw [he, zero_add] at hm
    rw [Polynomial.card_support_eq_one_of_eraseLead_eq_zero hp he, ← hm,
      Polynomial.signVariations_monomial]
    decide
  · have h := variations_lt_support P.eraseLead he
    have h₁ := P.signVariations_le_eraseLead_succ
    have h₂ := Polynomial.card_support_eraseLead_add_one hp
    omega
termination_by P.support.card
decreasing_by exact Polynomial.eraseLead_support_card_lt hp

/-- Positive distinct nodes separate any fixed set of distinct monomials as soon as there are as
many nodes as monomials (Descartes' rule of signs). -/
private theorem sparse_separation {m : ℕ} {α : Type*} [Fintype α]
    (e : α → ℕ) (he : Function.Injective e) (t : Fin m → ℝ) (ht : Function.Injective t)
    (hpos : ∀ i, 0 < t i) (S : Finset (Fin m)) (hsize : Fintype.card α ≤ S.card)
    (w : α → ℝ) (hv : ∀ i ∈ S, ∑ j, w j * (t i) ^ (e j) = 0) : w = 0 := by
  classical
  let P : Polynomial ℝ := ∑ j, Polynomial.monomial (e j) (w j)
  have hc (k : ℕ) : P.coeff k = ∑ j, if e j = k then w j else 0 := by
    simp only [P, Polynomial.finsetSum_coeff, Polynomial.coeff_monomial]
  have hsupp : P.support ⊆ Finset.univ.image e := by
    intro k hk
    by_contra h
    apply Polynomial.mem_support_iff.mp hk
    rw [hc]
    apply Finset.sum_eq_zero
    intro j _
    exact if_neg fun heq => h (Finset.mem_image.mpr ⟨j, Finset.mem_univ _, heq⟩)
  have hcard : P.support.card ≤ Fintype.card α :=
    (Finset.card_le_card hsupp).trans (Finset.card_image_le)
  have hev (i : Fin m) (hi : i ∈ S) : P.eval (t i) = 0 := by
    simpa only [P, Polynomial.eval_finsetSum, Polynomial.eval_monomial] using hv i hi
  have hp : P = 0 := by
    by_contra hn
    have hsub : S.image t ⊆ (P.roots.filter (0 < ·)).toFinset := by
      intro x hx
      obtain ⟨i, hi, rfl⟩ := Finset.mem_image.mp hx
      simpa only [Multiset.mem_toFinset, Multiset.mem_filter, Polynomial.mem_roots hn] using
        (show Polynomial.IsRoot P (t i) ∧ 0 < t i from ⟨hev i hi, hpos i⟩)
    have hobs := Finset.card_le_card hsub
    rw [Finset.card_image_of_injective _ ht] at hobs
    have hnroots := Multiset.toFinset_card_le (P.roots.filter (0 < ·))
    have hsign := P.roots_countP_pos_le_signVariations
    rw [Multiset.countP_eq_card_filter] at hsign
    have hsupport := variations_lt_support P hn
    omega
  funext j
  have h := hc (e j)
  simpa [hp, he.eq_iff] using h.symm

/-- A Sidon-power direction sampled at a positive real parameter: `j ↦ t ^ (2 ^ j)`. -/
def sidonDirection (d : ℕ) (t : ℝ) : Vec d := fun j => t ^ (2 ^ j.val)

private def pairExponent {d : ℕ} (p : Sym2 (Fin d)) : ℕ := 2 ^ p.inf.val + 2 ^ p.sup.val

private theorem pairExponent_mk {d : ℕ} (i j : Fin d) :
    pairExponent s(i, j) = 2 ^ i.val + 2 ^ j.val := by
  rcases le_total i j with h | h
  · simp [pairExponent, inf_of_le_left h, sup_of_le_right h]
  · simp [pairExponent, inf_of_le_right h, sup_of_le_left h, Nat.add_comm]

private theorem pairExponent_injective {d : ℕ} : Function.Injective (pairExponent (d := d)) := by
  have upper {p q : Sym2 (Fin d)} (h : pairExponent p = pairExponent q) : p.sup ≤ q.sup := by
    by_contra! hbad
    have h₁ := Nat.pow_le_pow_right (by decide : 0 < 2)
      (show q.inf.val ≤ q.sup.val from q.inf_le_sup)
    have h₂ := Nat.pow_le_pow_right (by decide : 0 < 2)
      (show q.sup.val + 1 ≤ p.sup.val from hbad)
    have hpos : 0 < 2 ^ p.inf.val := by positivity
    rw [pow_succ] at h₂
    dsimp [pairExponent] at h
    omega
  intro p q h
  have hs := le_antisymm (upper h) (upper h.symm)
  apply Sym2.inf_eq_inf_and_sup_eq_sup.mp
  refine ⟨Fin.ext ?_, hs⟩
  dsimp [pairExponent] at h
  rw [hs] at h
  exact Nat.pow_right_injective (by decide : 1 < 2) (Nat.add_right_cancel h)

private def symCoeff {d : ℕ} (H : Mat d) (a : Sym2 (Fin d)) : ℝ :=
  ∑ p : Fin d × Fin d, if s(p.1, p.2) = a then H p.1 p.2 else 0

private def pairProduct {d : ℕ} (x : Vec d) : Sym2 (Fin d) → ℝ :=
  Sym2.lift ⟨fun i j => x i * x j, fun _ _ => mul_comm _ _⟩

private theorem quadratic_grouped {d : ℕ} (H : Mat d) (x : Vec d) :
    dotProduct x (H.mulVec x) = ∑ a, symCoeff H a * pairProduct x a := by
  classical
  simp only [symCoeff, Finset.sum_mul, ite_mul, zero_mul]
  rw [Finset.sum_comm, Fintype.sum_prod_type]
  simp only [Finset.sum_ite_eq, Finset.mem_univ, if_true, pairProduct, Sym2.lift_mk,
    dotProduct, Matrix.mulVec, Finset.mul_sum]
  exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring

private theorem sidon_pairProduct {d : ℕ} (z : ℝ) (a : Sym2 (Fin d)) :
    pairProduct (sidonDirection d z) a = z ^ pairExponent a := by
  induction a using Sym2.inductionOn with
  | _ i j => simp [pairProduct, sidonDirection, pairExponent_mk, pow_add]

/-- Every set of `d` distinct positive Sidon-power nodes determines a linear form, and every set
of `choose (d + 1) 2` such nodes determines a symmetric matrix. -/
theorem positive_sidon_direction_design {d m : ℕ} (t : Fin m → ℝ) (ht : Function.Injective t)
    (hpos : ∀ i, 0 < t i) (S : Finset (Fin m)) :
    (d ≤ S.card → ∀ w : Vec d,
      (∀ i ∈ S, dotProduct (sidonDirection d (t i)) w = 0) → w = 0) ∧
    ((d + 1).choose 2 ≤ S.card → ∀ H : Mat d, H.IsSymm →
      (∀ i ∈ S, dotProduct (sidonDirection d (t i)) (H.mulVec (sidonDirection d (t i))) = 0)
      → H = 0) := by
  constructor
  · intro hcard w hv
    apply sparse_separation (fun j : Fin d => 2 ^ j.val)
      (fun _ _ eq => Fin.ext (Nat.pow_right_injective (by decide : 1 < 2) eq))
      t ht hpos S (by simpa using hcard) w
    intro i hi
    simpa only [dotProduct, sidonDirection, mul_comm] using hv i hi
  · intro hcard H hH hv
    have hc : symCoeff H = 0 := by
      apply sparse_separation pairExponent pairExponent_injective t ht hpos S
        (by simpa only [Sym2.card, Fintype.card_fin] using hcard)
      intro i hi
      simpa only [quadratic_grouped, sidon_pairProduct] using hv i hi
    apply (symmetric_matrix_eq_iff_pair_reads hH Matrix.isSymm_zero).mp
    intro a
    rw [quadratic_grouped, hc]
    simp

/-- Any `m ≥ choose (d + 1) 2 + d - 1` distinct positive Sidon-power directions satisfy the mixed
complement property and therefore identify every nonzero-numerator unit-offset PSD radial model. -/
theorem sidon_identifies {d m : ℕ} (hd : 0 < d) (hm : (d + 1).choose 2 + d - 1 ≤ m)
    (t : Fin m → ℝ) (ht : Function.Injective t) (hpos : ∀ i, 0 < t i) :
    Identifies (fun i => sidonDirection d (t i)) := by
  apply (mixed_complement_iff_identifies hd _).mp
  intro S
  by_cases hS : d ≤ S.card
  · exact Or.inl ((positive_sidon_direction_design t ht hpos S).1 hS)
  · apply Or.inr
    apply (positive_sidon_direction_design t ht hpos Sᶜ).2
    rw [Finset.card_compl, Fintype.card_fin]
    omega

/-- Sharp fixed-line threshold for recovering the full scalar nonzero-numerator PSD radial model.
The constructive Sidon-power design uses two radii (`t ∈ {1, 2}`) per direction, while the
obstruction below the threshold persists with every radius `t : ℝ` available on every chosen line. -/
theorem exists_identifying_design_iff {d m : ℕ} (hd : 0 < d) :
    (∃ v : Fin m → Vec d, Identifies v) ↔ (d + 1).choose 2 + d - 1 ≤ m := by
  constructor
  · rintro ⟨v, hv⟩
    by_contra! h
    obtain ⟨a, H, K, ha, hsH, hsK, hne, hpH, hpK, he⟩ :=
      undersized_fixed_lines_psd_ambiguity hd h v
    exact hne (hv a a H K ha hsH hsK hpH hpK (fun i t _ => he i t)).2
  · intro hm
    let t (i : Fin m) : ℝ := (i.val : ℝ) + 1
    refine ⟨_, sidon_identifies hd hm t ?_ ?_⟩
    · intro i j h
      apply Fin.ext
      have h' : (i.val : ℝ) = j.val := add_right_cancel h
      exact_mod_cast h'
    · intro i
      dsimp [t]
      positivity

end FiniteCoordinates

end RadialProbeDesign

end

end StandaloneProofs.MechanisticInterpretability.RadialNormalizationCollapseAndVisibleQuadraticTomography
