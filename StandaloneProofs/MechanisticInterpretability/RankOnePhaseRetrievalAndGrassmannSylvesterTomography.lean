import Mathlib

/-!
# Rank-One & Subspace Phase Retrieval, Grassmann–Sylvester Inertia, Minimax Noise Floors, and Depth-2 Pre-Norm Parity Obstructions

This standalone module formalizes seven interconnected exact laws for antipodal quadratic probing
of bias-free gated linear unit (`GLU` / `SwiGLU` / `GeGLU` / `ReGLU`) layers and Pre-Norm residual
blocks:

1. **Fixed Rank-One Phase Retrieval (`Section 1`):** The antipodal even read of a single tied
   bias-free unit-sum GLU neuron equals `(x · w)²` (`tied_read_eq_square`). Recovering the
   effective rank-at-most-one matrix `w wᵀ` from `m` fixed probes is equivalent to the real
   complement property (`recovers_iff_complement`, `tied_glu_identifies_matrix_iff`), yielding
   the sharp non-adaptive budget `m ≥ 2n - 1` (`fixed_tied_budget_iff`, realized deterministically
   by Vandermonde moment-curve probes `integer_power_probes_recover` and blocked below `2n - 1`
   even on genuinely nonzero neurons `short_family_confounds_nonzero_neurons`).
2. **Adaptive Rank-One Phase Retrieval (`Section 2`):** With deterministic adaptive queries, a
   coordinate pass followed by one normalized balanced-ternary radix probe recovers `w wᵀ` in
   `n + 1` unit-bounded queries (`coordinate_policy_identifies`), while for every `n ≥ 2` any
   `n`-query adaptive policy confounds two distinct nonzero effective matrices
   (`adaptive_n_queries_fail`, `adaptive_budget_iff`, `adaptive_tied_glu_budget_iff`).
3. **Adaptive Subspace-Union Phase Retrieval (`Section 3`):** On any finite union of real
   subspaces of dimension `≤ s`, `s` simultaneous fixed linear probes plus one adaptive sign probe
   (all with sup norm `≤ 1`) identify every weight modulo global sign (`union_upper`,
   `fiber_card_le`), giving the sharp budget `s + 1` once any subspace attains dimension `s ≥ 2`
   (`union_budget_iff`), instantiating directly to unknown-support `s`-sparse weights
   (`sparse_budget_iff`, `sparse_glu_budget_iff`), known lines (`known_line_budget_iff`), and
   unions of lines (`multiple_lines_budget_iff`, `one_sparse_budget_iff`).
4. **Robust Finite-Menu Subspace Recovery & Minimax Noise Floors (`Section 4`):** Selecting the
   final probe from a finite predetermined unit-bounded menu (`uniform_menu`) achieves a global
   square-root error bound `orbitDist x (decode d r) ≤ C √ε` on the entire subspace union under
   worst-case additive intensity noise `≤ ε` (`stable_union`, `stable_tied_glu`), matched up to
   constants by universal `t/2` noise floors at intensity error `t²` for arbitrary bounded adaptive
   protocols (`bounded_policy_noise_floor`, `direction_noise_floor`).
5. **Bilinear–Grassmann Sylvester Bridge & Trace–Frobenius Certificate (`Section 5`):** Expresses
   the symmetric bilinear interaction matrix `H_v` as a signed sum of symmetric outer-product
   sensitivity operators (`bilinearMatrix_eq_sum_symmOuterGrad`, `bilinearMatrix_trace`),
   establishes arbitrary-sign rank-`m` difference-of-squares polarization without pairwise
   orthogonality (`bilinearOp_signed_polarization_quad`, `bilinearOp_posDef_finrank_le`,
   `bilinearOp_negDef_finrank_le`), guarantees nonzero all-`α` zero-collateral null-cone steerers
   whenever `m < finrank S` (`bilinearOp_glu_even_zero_collateral_of_card_lt_finrank`, witnessed by
   an invertible `m = 2, d = 4` operator with `ker = ⊥`), and proves the polynomial-time
   Trace–Frobenius indefiniteness certificate `(tr (Qᵀ H Q))² < ‖Qᵀ H Q‖_F²`
   (`trace_frob_certifies_bilinearMatrix_null_cone`), exact at `m = 1`
   (`single_neuron_trace_frob_iff_balanced_signature_gap`) with explicit sharpness counterexamples
   `3 I₂` and `diag(4, 2, -1)`.
6. **All-Decoder Minimax Noise Amplification (`Section 6`):** Via Hahn–Banach duality, proves that
   for fixed linear measurements of an unconstrained real signal (and hence antipodal quadratic
   probes of real GLUs), the minimum `ℓ¹` coefficient mass `∑ |c_i|` is the exact worst-case noise
   amplification over ALL decoders (`optimal_noise_certificate`, `certificate_minimizes_mass`,
   `all_decoder_minimax`, `glu_probe_noise_minimax`), and proves that deterministic adaptivity over
   an arbitrary dictionary gives zero worst-case minimax advantage over the fixed zero-transcript
   schedule (`adaptive_zero_path_dominance`, `adaptive_iff_fixed_dictionary`).
7. **Depth-2 Pre-Norm Parity-Breaking Obstruction & Odd-Layer Penetration (`Section 7`):**
   Characterizes the exact Depth-2 cross-norm splitting identity
   `‖C₂ (B₁ x)‖² - ‖C₂ (B₁ (-x))‖² = 4 ⟨C₂ (oddPart B₁ x), C₂ (evenPart B₁ x)⟩`
   (`depth2_cross_norm_splitting`, `depth2_normScale_eq_iff`, `depth2_normScale_lt_iff`), proves
   radical-free collapse survives to Depth 2 whenever `C₂ (evenPart B₁ x) = 0`
   (`depth2_two_glu_blocks_radical_free`), separates Pre-LayerNorm from Pre-RMSNorm along the mean
   line (`depth2_euclidean_preLayerNorm_vs_preRMSNorm_separation`), proves an explicit non-vanishing
   SwiGLU odd-gate shift-bias obstruction on the orthogonal shell
   (`depth2_orthogonal_shell_swiglu_obstruction`), and shows antipodal collapse penetrates cleanly
   through arbitrarily many purely odd layers (`odd_chain_prenorm_glu_antipodal_collapse`).

## Prior Art & Attribution

- **Provenance:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Radu Balan, Pete Casazza & Dan Edidin**, "On signal reconstruction without phase,"
    *Applied and Computational Harmonic Analysis* 20(3):345–356, 2006 (complement property
    characterizing real phase retrieval injectivity).
  - **Emmanuel J. Candès, Thomas Strohmer & Vladislav Voroninski**, "PhaseLift: Exact and Stable
    Signal Recovery from Magnitude Measurements via Convex Programming," *Communications on Pure
    and Applied Mathematics* 66(8):1241–1274, 2013 (matrix lifting for phaseless recovery).
  - **James Joseph Sylvester**, "A demonstration of the theorem that every homogeneous quadratic
    polynomial is reducible by real orthogonal substitutions to the form of a sum of positive and
    negative squares," *Philosophical Magazine* 4(23):138–142, 1852 (Sylvester's Law of Inertia).
  - **Lucien Le Cam**, "Convergence of estimates under dimensionality restrictions," *Annals of
    Statistics* 1(1):38–53, 1973 (two-point minimax estimation lower bounds).
  - **Michael T. Pearce, Thomas Dooms, Alice Rigg, Jose M. Oramas & Lee Sharkey**, "Bilinear MLPs
    enable weight-based mechanistic interpretability," *ICLR 2025* (symmetric bilinear interaction
    matrices for gated/bilinear MLP spectral analysis).
- **Exact Contributions Beyond Prior Art:**
  - Connects the antipodal even read of a single tied bias-free unit-sum GLU neuron directly to
    Balan–Casazza–Edidin real phase retrieval (`tied_read_eq_square`, `recovers_iff_complement`),
    proves sharp adaptive query complexity (`n + 1` adaptive queries suffice while `n` queries fail
    for all `n ≥ 2`), lifts to finite unions of `s`-dimensional subspaces with noisy square-root
    stability from a finite predetermined unit-bounded menu (`stable_tied_glu`) and matching
    universal noise floors (`bounded_policy_noise_floor`, `direction_noise_floor`), proves exact
    all-decoder minimax noise amplification and zero adaptive minimax gain over unconstrained
    bilinear matrices (`glu_probe_noise_minimax`, `adaptive_iff_fixed_dictionary`), lifts Sylvester
    inertia caps to arbitrary-sign `m`-neuron gated MLPs without pairwise orthogonality alongside
    a polynomial-time Trace–Frobenius indefiniteness certificate with explicit `3 I₂` and
    `diag(4, 2, -1)` sharpness boundaries, and characterizes the exact Depth-2 Pre-Norm cross-norm
    parity-breaking boundary (`depth2_normScale_eq_iff`) and Pre-LayerNorm vs. Pre-RMSNorm
    separation.

## Scope & Non-Claims

- The phase-retrieval theorems (`Sections 1–4`) govern a single tied (`w_g = w_u`) bias-free
  unit-sum GLU neuron, identifying `w` up to global sign `±w` (equivalently, its rank-at-most-one
  matrix `w wᵀ`); untied or multi-neuron layers require higher-order tensor recovery and are not
  claimed here.
- The minimax noise theorems (`Section 6`, including `glu_probe_noise_minimax` and
  `adaptive_iff_fixed_dictionary`) model deterministic worst-case `ℓ∞` probe measurement noise
  `‖e‖ ≤ ε` over unconstrained real linear/symmetric spaces rather than stochastic sub-Gaussian
  estimation rates or restricted low-rank manifolds (where adaptivity strictly reduces query count,
  as proved in `Sections 2–3`).
- The Trace–Frobenius certificate (`Section 5`) is sufficient (and exact at `m = 1`), not
  necessary for `rank ≥ 3`, as explicitly witnessed by `diag(4, 2, -1)`
  (`trace_frob_not_necessary_indefinite`, `trace_frob_not_necessary_fails_ineq`).
- The Depth-2 results (`Section 7`) prove that radical-free antipodal collapse survives to Depth 2
  only under the exact annihilation condition `C₂ (evenPart B₁ x) = 0` (such as Layer-1 even writes
  lying in Layer-2 LayerNorm's constant-mean kernel); generic bias-free Depth-2 Pre-RMSNorm stacks
  and nonzero shift biases break exact radical-free cancellation.
-/

set_option autoImplicit false

namespace StandaloneProofs.MechanisticInterpretability.RankOnePhaseRetrievalAndGrassmannSylvesterTomography

open scoped BigOperators Matrix Topology
open Finset Matrix

noncomputable section

/-! ## Section 0: Shared Primitives (Gated MLPs, Bilinear Operators, Pre-Norm & Quadratic Cones) -/

section SharedPrimitives

/-- A gate function `ψ : ℝ → ℝ` satisfies the unit-sum parity law `ψ z + ψ (-z) = 1`. -/
def UnitSumGate (ψ : ℝ → ℝ) : Prop :=
  ∀ z : ℝ, ψ z + ψ (-z) = 1

/-- The gated activation `z ↦ z * ψ z` induced by a gate `ψ : ℝ → ℝ`. -/
def gatedAct (ψ : ℝ → ℝ) (z : ℝ) : ℝ :=
  z * ψ z

/-- The odd-part gate factor `2 ψ z - 1`. -/
def oddGateFactor (ψ : ℝ → ℝ) (z : ℝ) : ℝ :=
  2 * ψ z - 1

/-- The logistic sigmoid gate `σ(z) = (1 + exp (-z))⁻¹`. -/
def sigmoid (z : ℝ) : ℝ :=
  (1 + Real.exp (-z))⁻¹

theorem unitSumGate_neg {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (z : ℝ) : ψ (-z) = 1 - ψ z := by
  have h := hψ z
  linarith

theorem unitSumGate_sub_neg {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (z : ℝ) :
    ψ z - ψ (-z) = oddGateFactor ψ z := by
  unfold oddGateFactor
  rw [unitSumGate_neg hψ z]
  ring

theorem oddGateFactor_eq_zero_iff (ψ : ℝ → ℝ) (z : ℝ) :
    oddGateFactor ψ z = 0 ↔ ψ z = 1 / 2 := by
  unfold oddGateFactor
  constructor <;> intro h <;> linarith

/-- Bias-free matrix GLU block `x ↦ W_d ((W_g x) ⊙ ψ(W_g x) ⊙ (W_u x))`. -/
def gluMatrix {m n p : ℕ} (ψ : ℝ → ℝ) (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) : Fin p → ℝ :=
  Wd.mulVec fun i => gatedAct ψ (Wg.mulVec x i) * Wu.mulVec x i

/-- Bias-free matrix bilinear MLP block `x ↦ W_d ((W_g x) ⊙ (W_u x))`. -/
def bilinearMLPMatrix {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) : Fin p → ℝ :=
  Wd.mulVec (Wg.mulVec x * Wu.mulVec x)

/-- Matrix-form even-bilinear collapse:
`GLU(x) + GLU(-x) = W_d ((W_g x) ⊙ (W_u x))` for every `UnitSumGate ψ`. -/
theorem gluMatrix_even_eq_bilinear {m n p : ℕ} {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) :
    gluMatrix ψ Wg Wu Wd x + gluMatrix ψ Wg Wu Wd (-x) = bilinearMLPMatrix Wg Wu Wd x := by
  unfold gluMatrix bilinearMLPMatrix
  rw [← Matrix.mulVec_add]
  congr 1; funext i
  simp only [Pi.add_apply, Pi.mul_apply, Matrix.mulVec_neg, Pi.neg_apply, gatedAct]
  linear_combination (Wg.mulVec x i * Wu.mulVec x i) * hψ (Wg.mulVec x i)

/-- One output and identity gate weights realize the quadratic read of any up matrix. -/
theorem scalar_glu_even_eq_quadratic {n : ℕ} {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (W : Matrix (Fin n) (Fin n) ℝ) (x : Fin n → ℝ) :
    dotProduct (fun _ : Fin 1 => (1 : ℝ))
      (gluMatrix ψ 1 W (fun _ _ => 1) x + gluMatrix ψ 1 W (fun _ _ => 1) (-x)) =
      dotProduct x (W.mulVec x) := by
  rw [gluMatrix_even_eq_bilinear hψ]
  simp [bilinearMLPMatrix, Matrix.mulVec, dotProduct]

/-- Symmetric first-order sensitivity outer product `½ (u vᵀ + v uᵀ)`. -/
def symmOuterGrad {n : Type*} [Fintype n] (u v : n → ℝ) : Matrix n n ℝ :=
  (1 / 2 : ℝ) • Matrix.of (fun i j => u i * v j + v i * u j)

/-- Explicit coordinate symmetric bilinear interaction matrix `H_v ∈ ℝ^{n × n}` for weight matrices
`W_g, W_u ∈ ℝ^{m × n}`, `W_d ∈ ℝ^{p × m}`, and readout vector `v ∈ ℝ^p`:
`(H_v)_{ab} = (1/2) ∑_i (vᵀ W_d)_i ((W_g)_{ia} (W_u)_{ib} + (W_u)_{ia} (W_g)_{ib})`. -/
def bilinearMatrix {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ) : Matrix (Fin n) (Fin n) ℝ :=
  Matrix.of fun a b =>
    (1 / 2 : ℝ) * ∑ i : Fin m,
      (∑ r : Fin p, v r * Wd r i) * (Wg i a * Wu i b + Wu i a * Wg i b)

/-- `bilinearMatrix` is identically symmetric (`H_vᵀ = H_v`). -/
theorem bilinearMatrix_isSymm {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ) :
    (bilinearMatrix Wg Wu Wd v).IsSymm := by
  ext a b
  simp only [Matrix.transpose_apply, bilinearMatrix, Matrix.of_apply]
  exact congrArg _ (Finset.sum_congr rfl fun _ _ => by ring)

section InnerProductPrimitives

variable {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Single gated linear unit write `(act ⟨w, x⟩ * ⟨u, x⟩) • d`. -/
def gluWrite (act : ℝ → ℝ) (w u d : E) (x : E) : E :=
  (act (inner ℝ w x) * inner ℝ u x) • d

/-- Single pure bilinear neuron `x ↦ (⟨w, x⟩ * ⟨u, x⟩) • d`. -/
def bilinearUnit (w u d : E) (x : E) : E :=
  (inner ℝ w x * inner ℝ u x) • d

/-- Multi-neuron gated linear unit MLP over a finite index set `s`. -/
def gluMLP (s : Finset J) (act : ℝ → ℝ) (w u d : J → E) (x : E) : E :=
  ∑ j ∈ s, gluWrite act (w j) (u j) (d j) x

/-- Multi-neuron pure bilinear MLP over a finite index set `s`. -/
def bilinearMLP (s : Finset J) (w u d : J → E) (x : E) : E :=
  ∑ j ∈ s, bilinearUnit (w j) (u j) (d j) x

/-- Exact odd-part write of a single unit-sum GLU neuron. -/
def gluOddWrite (ψ : ℝ → ℝ) (w u d : E) (x : E) : E :=
  ((inner ℝ w x * inner ℝ u x) * oddGateFactor ψ (inner ℝ w x)) • d

/-- Exact odd-part write of a multi-neuron unit-sum GLU MLP. -/
def gluOddMLP (s : Finset J) (ψ : ℝ → ℝ) (w u d : J → E) (x : E) : E :=
  ∑ j ∈ s, gluOddWrite ψ (w j) (u j) (d j) x

theorem gluWrite_even_eq_bilinear {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (w u d x : E) :
    gluWrite (gatedAct ψ) w u d x + gluWrite (gatedAct ψ) w u d (-x) = bilinearUnit w u d x := by
  unfold gluWrite gatedAct bilinearUnit
  rw [inner_neg_right, inner_neg_right, ← add_smul]
  congr 1
  linear_combination (inner ℝ w x * inner ℝ u x) * hψ (inner ℝ w x)

theorem glu_even_eq_bilinear (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → E) (x : E) :
    gluMLP s (gatedAct ψ) w u d x + gluMLP s (gatedAct ψ) w u d (-x) =
      bilinearMLP s w u d x := by
  unfold gluMLP bilinearMLP
  rw [← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun j _ => gluWrite_even_eq_bilinear hψ (w j) (u j) (d j) x

theorem gluWrite_odd_eq {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (w u d x : E) :
    gluWrite (gatedAct ψ) w u d x - gluWrite (gatedAct ψ) w u d (-x) =
      gluOddWrite ψ w u d x := by
  unfold gluWrite gatedAct gluOddWrite
  rw [inner_neg_right, inner_neg_right, ← sub_smul]
  congr 1
  linear_combination (inner ℝ w x * inner ℝ u x) * unitSumGate_sub_neg hψ (inner ℝ w x)

theorem glu_odd_eq (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → E) (x : E) :
    gluMLP s (gatedAct ψ) w u d x - gluMLP s (gatedAct ψ) w u d (-x) =
      gluOddMLP s ψ w u d x := by
  unfold gluMLP gluOddMLP
  rw [← Finset.sum_sub_distrib]
  exact Finset.sum_congr rfl fun j _ => gluWrite_odd_eq hψ (w j) (u j) (d j) x

theorem bilinearMLP_smul (s : Finset J) (w u d : J → E) (t : ℝ) (x : E) :
    bilinearMLP s w u d (t • x) = (t ^ 2) • bilinearMLP s w u d x := by
  unfold bilinearMLP bilinearUnit
  rw [Finset.smul_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_right, real_inner_smul_right, smul_smul]
  congr 1
  ring

/-- Symmetric bilinear operator `H_v : E →ₗ[ℝ] E` associated to readout direction `v`:
`H_v(x) = (1/2) ∑_{j ∈ s} ⟨v, d_j⟩ (⟨w_j, x⟩ u_j + ⟨u_j, x⟩ w_j)`. -/
def bilinearOp (s : Finset J) (w u d : J → E) (v : E) : E →ₗ[ℝ] E :=
  ∑ j ∈ s, (inner ℝ v (d j) / 2) •
    ((innerSL ℝ (w j)).toLinearMap.smulRight (u j) +
      (innerSL ℝ (u j)).toLinearMap.smulRight (w j))

theorem bilinearOp_apply (s : Finset J) (w u d : J → E) (v x : E) :
    bilinearOp s w u d v x =
      ∑ j ∈ s, (inner ℝ v (d j) / 2) •
        (inner ℝ (w j) x • u j + inner ℝ (u j) x • w j) := by
  simp [bilinearOp, LinearMap.sum_apply, LinearMap.smul_apply, LinearMap.add_apply,
    LinearMap.smulRight_apply]

theorem bilinearOp_isSymmetric (s : Finset J) (w u d : J → E) (v : E) :
    (bilinearOp s w u d v).IsSymmetric := fun x y => by
  rw [bilinearOp_apply, bilinearOp_apply, sum_inner, inner_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_left, real_inner_smul_right, inner_add_left, inner_add_right,
    real_inner_smul_left, real_inner_smul_left, real_inner_smul_right, real_inner_smul_right,
    real_inner_comm (u j) x, real_inner_comm (w j) x]
  ring

theorem inner_bilinearMLP_eq_bilinearOp (s : Finset J) (w u d : J → E) (v x : E) :
    inner ℝ v (bilinearMLP s w u d x) = inner ℝ x (bilinearOp s w u d v x) := by
  unfold bilinearMLP bilinearUnit
  rw [bilinearOp_apply, inner_sum, inner_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_right, real_inner_smul_right, inner_add_right,
    real_inner_smul_right, real_inner_smul_right,
    real_inner_comm x (u j), real_inner_comm x (w j)]
  ring

theorem inner_glu_even_eq_bilinearOp (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → E) (v x : E) :
    inner ℝ v (gluMLP s (gatedAct ψ) w u d x + gluMLP s (gatedAct ψ) w u d (-x)) =
      inner ℝ x (bilinearOp s w u d v x) := by
  rw [glu_even_eq_bilinear s hψ, inner_bilinearMLP_eq_bilinearOp]

/-- Normalization denominator `σ(x) = √(ε + ‖x‖² / D)`. -/
def normScale (D eps : ℝ) (x : E) : ℝ :=
  Real.sqrt (eps + ‖x‖ ^ 2 / D)

/-- Normalized vector `ν(x) = x / σ(x)`. -/
def normVec (D eps : ℝ) (x : E) : E :=
  (normScale D eps x)⁻¹ • x

omit [InnerProductSpace ℝ E] in
theorem normScale_pos {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x : E) :
    0 < normScale D eps x :=
  Real.sqrt_pos.mpr (by positivity)

omit [InnerProductSpace ℝ E] in
theorem normScale_sq {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps) (x : E) :
    (normScale D eps x) ^ 2 = eps + ‖x‖ ^ 2 / D :=
  Real.sq_sqrt (by positivity)

omit [InnerProductSpace ℝ E] in
theorem normScale_neg (D eps : ℝ) (z : E) :
    normScale D eps (-z) = normScale D eps z := by
  unfold normScale
  rw [norm_neg]

theorem normVec_neg (D eps : ℝ) (z : E) :
    normVec D eps (-z) = -normVec D eps z := by
  unfold normVec
  rw [normScale_neg, smul_neg]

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
def prenormGLUResidual (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (s : Finset J)
    (act : ℝ → ℝ) (w u d : J → E) (x : E) : E :=
  x + gluMLP s act w u d (prenormVec D eps C Γ x)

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
    rw [prenormVec_neg]
    abel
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
    rw [prenormVec_neg, two_smul]
    abel
  rw [hre, glu_odd_eq s hψ]

private theorem shifted_prenorm_odd_residual_ne_zero_of_ne_half {D eps : ℝ} (hD : 0 < D)
    (heps : 0 < eps) {β w u d : E} (hw : w ≠ 0) (hd : d ≠ 0) (huβ : inner ℝ u β ≠ 0)
    {ψ : ℝ → ℝ}
    (hne : ∃ t : ℝ, 0 < t ∧ ψ (t * ‖w‖ ^ 2 / Real.sqrt (eps + (t * ‖w‖) ^ 2 / D)) ≠ 1 / 2) :
    ∃ x : E,
      ((inner ℝ w (prenormVec D eps LinearMap.id LinearMap.id x) * inner ℝ u β) *
        oddGateFactor ψ (inner ℝ w (prenormVec D eps LinearMap.id LinearMap.id x))) • d ≠ 0 := by
  obtain ⟨t, ht, hψne⟩ := hne
  refine ⟨t • w, ?_⟩
  have hwn_pos : 0 < ‖w‖ := norm_pos_iff.mpr hw
  have hrad_pos : 0 < Real.sqrt (eps + (t * ‖w‖) ^ 2 / D) := Real.sqrt_pos.mpr (by positivity)
  have hval : inner ℝ w (prenormVec D eps LinearMap.id LinearMap.id (t • w)) =
      t * ‖w‖ ^ 2 / Real.sqrt (eps + (t * ‖w‖) ^ 2 / D) := by
    unfold prenormVec normVec normScale
    simp only [LinearMap.id_apply]
    rw [real_inner_smul_right, real_inner_smul_right, real_inner_self_eq_norm_sq,
      norm_smul, Real.norm_of_nonneg ht.le, div_eq_mul_inv]; ring
  rw [hval]
  exact smul_ne_zero (mul_ne_zero (mul_ne_zero
    (div_ne_zero (mul_ne_zero ht.ne' (pow_ne_zero 2 hwn_pos.ne')) hrad_pos.ne') huβ)
    (mt (oddGateFactor_eq_zero_iff ψ _).mp hψne)) hd

private theorem shifted_prenorm_swiglu_odd_residual_ne_zero {D eps : ℝ} (hD : 0 < D)
    (heps : 0 < eps) {β w u d : E} (hw : w ≠ 0) (hd : d ≠ 0) (huβ : inner ℝ u β ≠ 0) :
    ∃ x : E,
      ((inner ℝ w (prenormVec D eps LinearMap.id LinearMap.id x) * inner ℝ u β) *
        oddGateFactor sigmoid (inner ℝ w (prenormVec D eps LinearMap.id LinearMap.id x))) • d ≠ 0 := by
  refine shifted_prenorm_odd_residual_ne_zero_of_ne_half hD heps hw hd huβ ⟨1, one_pos, fun h => ?_⟩
  have hwn_pos : 0 < ‖w‖ := norm_pos_iff.mpr hw
  have hrad_pos : 0 < Real.sqrt (eps + (1 * ‖w‖) ^ 2 / D) := Real.sqrt_pos.mpr (by positivity)
  have hz_pos : 0 < 1 * ‖w‖ ^ 2 / Real.sqrt (eps + (1 * ‖w‖) ^ 2 / D) := by positivity
  unfold sigmoid at h
  have hden : 1 + Real.exp (-(1 * ‖w‖ ^ 2 / Real.sqrt (eps + (1 * ‖w‖) ^ 2 / D))) ≠ 0 := by positivity
  have heq : Real.exp (-(1 * ‖w‖ ^ 2 / Real.sqrt (eps + (1 * ‖w‖) ^ 2 / D))) = 1 := by
    have := congrArg (· * (1 + Real.exp (-(1 * ‖w‖ ^ 2 / Real.sqrt (eps + (1 * ‖w‖) ^ 2 / D))))) h
    rw [inv_mul_cancel₀ hden] at this; linarith
  linarith [Real.exp_injective (heq.trans Real.exp_zero.symm)]

/-- Orthogonal centering projection `C_h(v) = v - ⟪h, v⟫ • h` off a unit direction `h`. -/
def centerProj (h : E) : E →ₗ[ℝ] E where
  toFun v := v - (inner ℝ h v) • h
  map_add' x y := by
    rw [inner_add_right, add_smul]
    abel
  map_smul' r x := by
    simp only [RingHom.id_apply, real_inner_smul_right, smul_sub, mul_smul]

theorem centerProj_self (h : E) (hh : ‖h‖ = 1) : centerProj h h = 0 := by
  change h - (inner ℝ h h) • h = 0
  rw [real_inner_self_eq_norm_sq, hh, one_pow, one_smul, sub_self]

theorem centerProj_smul_self (h : E) (hh : ‖h‖ = 1) (α : ℝ) :
    centerProj h (α • h) = 0 := by
  rw [map_smul, centerProj_self h hh, smul_zero]

/-- Unit uniform vector `1 / √d` in `EuclideanSpace ℝ (Fin d)` (the LayerNorm mean axis). -/
def unitOnes (d : ℕ) : EuclideanSpace ℝ (Fin d) :=
  WithLp.toLp 2 (fun _ : Fin d => (Real.sqrt (d : ℝ))⁻¹)

theorem unitOnes_norm {d : ℕ} (hd : 1 ≤ d) : ‖unitOnes d‖ = 1 := by
  have hd_pos : (0 : ℝ) < d := Nat.cast_pos.mpr (by omega)
  have hsq : ‖unitOnes d‖ ^ 2 = 1 := by
    rw [EuclideanSpace.norm_sq_eq]
    simp only [unitOnes, Real.norm_eq_abs, sq_abs, inv_pow, Real.sq_sqrt (le_of_lt hd_pos),
      Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    exact mul_inv_cancel₀ (ne_of_gt hd_pos)
  nlinarith [norm_nonneg (unitOnes d), sq_nonneg (‖unitOnes d‖ - 1)]

/-- Elementary algebraic avoidance: any finite set of nonzero vectors in a real inner-product space
admits a direction non-orthogonal to all of them. -/
private theorem exists_vec_not_ortho_all {ι : Type*} [DecidableEq ι] (s : Finset ι) (w : ι → E)
    (hw : ∀ i ∈ s, w i ≠ 0) :
    ∃ v : E, ∀ i ∈ s, inner ℝ (w i) v ≠ 0 := by
  induction s using Finset.induction_on with
  | empty => exact ⟨0, by simp⟩
  | @insert j s _ ih =>
    obtain ⟨v₀, hv₀⟩ := ih fun i hi => hw i (Finset.mem_insert_of_mem hi)
    by_cases hj0 : inner ℝ (w j) v₀ ≠ 0
    · exact ⟨v₀, fun i hi => (Finset.mem_insert.mp hi).elim (fun h => h ▸ hj0) (hv₀ i)⟩
    · push Not at hj0
      have hwj_pos : 0 < inner ℝ (w j) (w j) := by
        rw [real_inner_self_eq_norm_sq]
        exact sq_pos_of_pos (norm_pos_iff.mpr (hw j (Finset.mem_insert_self j s)))
      let M : ℝ := 1 + ∑ i ∈ s, |inner ℝ (w i) (w j)| / |inner ℝ (w i) v₀|
      have hM_pos : 0 < M := by
        have := Finset.sum_nonneg (s := s) fun i _ =>
          div_nonneg (abs_nonneg (inner ℝ (w i) (w j))) (abs_nonneg (inner ℝ (w i) v₀))
        dsimp only [M]; linarith
      refine ⟨v₀ + M⁻¹ • w j, fun i hi => ?_⟩
      rcases Finset.mem_insert.mp hi with rfl | his
      · rw [inner_add_right, hj0, zero_add, real_inner_smul_right]
        exact (mul_pos (inv_pos.mpr hM_pos) hwj_pos).ne'
      · rw [inner_add_right, real_inner_smul_right]
        have hvi_pos : 0 < |inner ℝ (w i) v₀| := abs_pos.mpr (hv₀ i his)
        have hle := Finset.single_le_sum (f := fun k => |inner ℝ (w k) (w j)| / |inner ℝ (w k) v₀|)
          (fun k _ => div_nonneg (abs_nonneg _) (abs_nonneg _)) his
        have hmul_lt : M⁻¹ * |inner ℝ (w i) (w j)| < |inner ℝ (w i) v₀| := by
          rw [inv_mul_lt_iff₀ hM_pos]
          have : |inner ℝ (w i) (w j)| / |inner ℝ (w i) v₀| < M := by dsimp only [M]; linarith
          linarith [(div_lt_iff₀ hvi_pos).mp this]
        intro hzero
        have habs : |inner ℝ (w i) v₀| = M⁻¹ * |inner ℝ (w i) (w j)| := by
          rw [show inner ℝ (w i) v₀ = -(M⁻¹ * inner ℝ (w i) (w j)) by linarith,
            abs_neg, abs_mul, abs_of_pos (inv_pos.mpr hM_pos)]
        linarith

/-- Nonlinear quadratic null cone `{s | ⟨s, H s⟩ = 0}` of a linear operator `H`. -/
def quadNullCone (H : E →ₗ[ℝ] E) : Set E :=
  {s | inner ℝ s (H s) = 0}

/-- Exact zero-second-order-collateral cone at state `x`: `{s | ⟨x, H s⟩ = 0 ∧ ⟨s, H s⟩ = 0}`. -/
def zeroSecondOrderCone (H : E →ₗ[ℝ] E) (x : E) : Set E :=
  {s | inner ℝ x (H s) = 0 ∧ inner ℝ s (H s) = 0}

/-- Codimension-`≤ dim(W_prot) + 1` linear-safe + zero-cross-term steering subspace
`S = W_protᗮ ∩ (H x)ᗮ`. -/
def linearAndCrossSubspace (W_prot : Submodule ℝ E) (H : E →ₗ[ℝ] E) (x : E) : Submodule ℝ E :=
  W_protᗮ ⊓ (Submodule.span ℝ {H x})ᗮ

/-- `H` is strictly positive definite on subspace `S`: `⟨u, H u⟩ > 0` for every nonzero `u ∈ S`. -/
def IsPosDefOn (H : E →ₗ[ℝ] E) (S : Submodule ℝ E) : Prop :=
  ∀ u ∈ S, u ≠ 0 → 0 < inner ℝ u (H u)

/-- `H` is strictly negative definite on subspace `S`: `⟨u, H u⟩ < 0` for every nonzero `u ∈ S`. -/
def IsNegDefOn (H : E →ₗ[ℝ] E) (S : Submodule ℝ E) : Prop :=
  ∀ u ∈ S, u ≠ 0 → inner ℝ u (H u) < 0

/-- `H` is strictly definite (either positive definite or negative definite) on subspace `S`. -/
def IsStrictDefiniteOn (H : E →ₗ[ℝ] E) (S : Submodule ℝ E) : Prop :=
  IsPosDefOn H S ∨ IsNegDefOn H S

/-- `H` is indefinite on subspace `S`: admits `u_pos, u_neg ∈ S` with opposite-sign quadratic forms. -/
def IsIndefiniteOn (H : E →ₗ[ℝ] E) (S : Submodule ℝ E) : Prop :=
  (∃ u_pos ∈ S, 0 < inner ℝ u_pos (H u_pos)) ∧ (∃ u_neg ∈ S, inner ℝ u_neg (H u_neg) < 0)

/-- Diagonal symmetric linear operator on `EuclideanSpace ℝ (Fin N)` with eigenvalues `d`. -/
def diagOp {N : ℕ} (d : Fin N → ℝ) :
    EuclideanSpace ℝ (Fin N) →ₗ[ℝ] EuclideanSpace ℝ (Fin N) where
  toFun x := WithLp.toLp 2 (fun i => d i * x i)
  map_add' x y := by ext i; simp [mul_add]
  map_smul' c x := by ext i; simp [mul_left_comm]

private theorem symOp_quadratic_shift_exact {H : E →ₗ[ℝ] E} (hH : H.IsSymmetric) (x s : E) (α : ℝ) :
    inner ℝ (x + α • s) (H (x + α • s)) - inner ℝ x (H x) =
      2 * α * inner ℝ x (H s) + α ^ 2 * inner ℝ s (H s) := by
  rw [map_add, map_smul, inner_add_left, inner_add_right, inner_add_right,
    real_inner_smul_left, real_inner_smul_left, real_inner_smul_right, real_inner_smul_right]
  have hsym : inner ℝ s (H x) = inner ℝ x (H s) := by
    rw [← real_inner_comm s (H x), hH x s]
  rw [hsym]
  ring

private theorem zeroSecondOrderCone_iff_all_alpha_zero_collateral {H : E →ₗ[ℝ] E}
    (hSym : H.IsSymmetric) (x s : E) :
    s ∈ zeroSecondOrderCone H x ↔
      ∀ α : ℝ, inner ℝ (x + α • s) (H (x + α • s)) = inner ℝ x (H x) := by
  constructor
  · rintro ⟨h1, h2⟩ α
    have h := symOp_quadratic_shift_exact hSym x s α
    rw [h1, h2] at h
    linarith
  · intro hall
    have h1 := symOp_quadratic_shift_exact hSym x s 1
    have hm1 := symOp_quadratic_shift_exact hSym x s (-1)
    rw [hall 1, sub_self] at h1
    rw [hall (-1), sub_self] at hm1
    exact ⟨by linarith, by linarith⟩

private theorem zeroSecondOrderCone_iff_glu_even_zero_collateral (idx : Finset J)
    {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (w u d : J → E) (v x s : E) :
    s ∈ zeroSecondOrderCone (bilinearOp idx w u d v) x ↔
      ∀ α : ℝ,
        inner ℝ v (gluMLP idx (gatedAct ψ) w u d (x + α • s) +
            gluMLP idx (gatedAct ψ) w u d (-(x + α • s))) =
          inner ℝ v (gluMLP idx (gatedAct ψ) w u d x + gluMLP idx (gatedAct ψ) w u d (-x)) := by
  rw [zeroSecondOrderCone_iff_all_alpha_zero_collateral (bilinearOp_isSymmetric idx w u d v) x s]
  refine forall_congr' fun α => ?_
  rw [inner_glu_even_eq_bilinearOp idx hψ, inner_glu_even_eq_bilinearOp idx hψ]

private theorem mem_linearAndCrossSubspace_iff (W_prot : Submodule ℝ E) {H : E →ₗ[ℝ] E}
    (hSym : H.IsSymmetric) (x s : E) :
    s ∈ linearAndCrossSubspace W_prot H x ↔
      (∀ w ∈ W_prot, inner ℝ w s = 0) ∧ inner ℝ x (H s) = 0 := by
  unfold linearAndCrossSubspace
  rw [Submodule.mem_inf, Submodule.mem_orthogonal, Submodule.mem_orthogonal]
  refine ⟨fun ⟨hW, hH⟩ => ⟨hW, by
      have h0 := hH (H x) (Submodule.subset_span (Set.mem_singleton _))
      rwa [hSym x s] at h0⟩,
    fun ⟨hW, hcross⟩ => ⟨hW, fun y hy => ?_⟩⟩
  rcases Submodule.mem_span_singleton.mp hy with ⟨c, rfl⟩
  rw [real_inner_smul_left, hSym x s, hcross, mul_zero]

private theorem quadForm_smul (H : E →ₗ[ℝ] E) (α : ℝ) (s : E) :
    inner ℝ (α • s) (H (α • s)) = α ^ 2 * inner ℝ s (H s) := by
  rw [map_smul, real_inner_smul_left, real_inner_smul_right]; ring

private theorem indefinite_pair_linearly_independent {H : E →ₗ[ℝ] E} {u_pos u_neg : E}
    (hpos : 0 < inner ℝ u_pos (H u_pos)) (hneg : inner ℝ u_neg (H u_neg) < 0) :
    (∀ c₁ c₂ : ℝ, c₁ • u_pos + c₂ • u_neg = 0 → c₁ = 0 ∧ c₂ = 0) ∧
      (∀ t : ℝ, u_pos + t • u_neg ≠ 0) := by
  have hu_neg_ne : u_neg ≠ 0 := fun h0 => by rw [h0, map_zero, inner_zero_right] at hneg; linarith
  have hind : ∀ c₁ c₂ : ℝ, c₁ • u_pos + c₂ • u_neg = 0 → c₁ = 0 ∧ c₂ = 0 := fun c₁ c₂ hlin => by
    have hc1 : c₁ = 0 := by
      by_contra hc1_ne
      have hu_pos_eq : u_pos = (-c₂ / c₁) • u_neg := calc
        u_pos = c₁⁻¹ • (c₁ • u_pos) := by rw [smul_smul, inv_mul_cancel₀ hc1_ne, one_smul]
        _ = c₁⁻¹ • ((-c₂) • u_neg) := by rw [neg_smul, eq_neg_of_add_eq_zero_left hlin]
        _ = (-c₂ / c₁) • u_neg := by rw [smul_smul]; congr 1; ring
      have hq : inner ℝ u_pos (H u_pos) = (-c₂ / c₁) ^ 2 * inner ℝ u_neg (H u_neg) := by
        conv_lhs => rw [hu_pos_eq]
        exact quadForm_smul H (-c₂ / c₁) u_neg
      linarith [mul_nonpos_of_nonneg_of_nonpos (sq_nonneg (-c₂ / c₁)) hneg.le]
    rw [hc1, zero_smul, zero_add] at hlin
    exact ⟨hc1, (smul_eq_zero.mp hlin).resolve_right hu_neg_ne⟩
  exact ⟨hind, fun t ht => by have := (hind 1 t (by simpa using ht)).1; norm_num at this⟩

private theorem quadratic_line_intersection_closed_form {H : E →ₗ[ℝ] E} (hSym : H.IsSymmetric)
    (s₀ u : E) (hopp : inner ℝ s₀ (H s₀) * inner ℝ u (H u) ≤ 0)
    (ha : inner ℝ u (H u) ≠ 0) :
    ∃ t : ℝ, inner ℝ (s₀ + t • u) (H (s₀ + t • u)) = 0 := by
  set a : ℝ := inner ℝ u (H u)
  set b : ℝ := inner ℝ s₀ (H u)
  set c : ℝ := inner ℝ s₀ (H s₀)
  set Δ : ℝ := b ^ 2 - a * c
  have hΔ_nn : 0 ≤ Δ := by dsimp only [Δ]; nlinarith [sq_nonneg b, mul_comm c a]
  have hsq : Real.sqrt Δ ^ 2 = Δ := Real.sq_sqrt hΔ_nn
  refine ⟨(-b + Real.sqrt Δ) / a, ?_⟩
  have hquad_eval : inner ℝ (s₀ + ((-b + Real.sqrt Δ) / a) • u)
      (H (s₀ + ((-b + Real.sqrt Δ) / a) • u)) =
      a * ((-b + Real.sqrt Δ) / a) ^ 2 + 2 * b * ((-b + Real.sqrt Δ) / a) + c := by
    have := symOp_quadratic_shift_exact hSym s₀ u ((-b + Real.sqrt Δ) / a)
    dsimp only [a, b, c]; linarith
  rw [hquad_eval]
  calc
    a * ((-b + Real.sqrt Δ) / a) ^ 2 + 2 * b * ((-b + Real.sqrt Δ) / a) + c
      = (Real.sqrt Δ ^ 2 - (b ^ 2 - a * c)) / a := by field_simp [ha]; ring
    _ = 0 := by rw [hsq]; dsimp only [Δ]; simp

private theorem indefinite_null_cone_nonzero_exists (W_prot : Submodule ℝ E) {H : E →ₗ[ℝ] E}
    (hSym : H.IsSymmetric) (x : E)
    (hind : IsIndefiniteOn H (linearAndCrossSubspace W_prot H x)) :
    ∃ s ∈ linearAndCrossSubspace W_prot H x,
      s ≠ 0 ∧
      (∀ α : ℝ, inner ℝ (x + α • s) (H (x + α • s)) = inner ℝ x (H x)) := by
  set S := linearAndCrossSubspace W_prot H x
  rcases hind with ⟨⟨u_pos, hu_posS, hpos⟩, ⟨u_neg, hu_negS, hneg⟩⟩
  rcases quadratic_line_intersection_closed_form hSym u_pos u_neg
    (mul_nonpos_of_nonneg_of_nonpos hpos.le hneg.le) hneg.ne with ⟨t, hquad0⟩
  let s : E := u_pos + t • u_neg
  have hsS : s ∈ S := S.add_mem hu_posS (S.smul_mem t hu_negS)
  have hcross : inner ℝ x (H s) = 0 := ((mem_linearAndCrossSubspace_iff W_prot hSym x s).mp hsS).2
  exact ⟨s, hsS, (indefinite_pair_linearly_independent hpos hneg).2 t,
    (zeroSecondOrderCone_iff_all_alpha_zero_collateral hSym x s).mp ⟨hcross, hquad0⟩⟩

end InnerProductPrimitives

end SharedPrimitives

/-! ## Section 1: Fixed Antipodal Phase Retrieval for a Single Tied GLU Neuron -/

section RankOnePhaseRetrieval

variable {n m : ℕ}

/-- A single tied GLU neuron, with a fixed scalar unit output weight, at both antipodes. -/
def tiedRead (ψ : ℝ → ℝ) (w x : Fin n → ℝ) : ℝ :=
  (gluMatrix ψ (fun _ : Fin 1 => w) (fun _ : Fin 1 => w) (fun _ _ : Fin 1 => 1) x +
    gluMatrix ψ (fun _ : Fin 1 => w) (fun _ : Fin 1 => w) (fun _ _ : Fin 1 => 1) (-x)) 0

theorem tied_read_eq_square {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (w x : Fin n → ℝ) :
    tiedRead ψ w x = (dotProduct x w) ^ 2 := by
  rw [tiedRead, gluMatrix_even_eq_bilinear hψ]
  change (∑ _ : Fin 1, 1 * (dotProduct w x * dotProduct w x)) = _
  simp [pow_two, dotProduct_comm]

/-- No distinction between sign ambiguity of a neuron and equality of its effective matrix. -/
theorem rank_one_eq_iff_sign (w v : Fin n → ℝ) :
    vecMulVec w w = vecMulVec v v ↔ w = v ∨ w = -v := by
  constructor
  · intro hh
    have h (i j : Fin n) : w i * w j = v i * v j := congrFun (congrFun hh i) j
    by_cases hzero : ∀ i, w i = 0
    · left
      funext j
      have hd := h j j
      rw [hzero j, zero_mul] at hd
      rw [hzero j]
      exact (mul_self_eq_zero.mp hd.symm).symm
    · push Not at hzero
      obtain ⟨i, hi⟩ := hzero
      have hsq : (w i) ^ 2 = (v i) ^ 2 := by simpa [pow_two] using h i i
      rcases sq_eq_sq_iff_eq_or_eq_neg.mp hsq with heq | heq
      · left
        funext j
        exact mul_left_cancel₀ hi (by rw [h i j, heq])
      · right
        funext j
        apply mul_left_cancel₀ hi
        rw [Pi.neg_apply, h i j, heq, neg_mul_neg]
  · rintro (rfl | rfl)
    · rfl
    · ext i j
      simp [vecMulVec]

/-- The probes in a subset distinguish every vector from zero by ordinary signed readings. -/
def Separates (p : Fin m → Fin n → ℝ) (S : Finset (Fin m)) : Prop :=
  ∀ w : Fin n → ℝ, (∀ i ∈ S, dotProduct (p i) w = 0) → w = 0

theorem separates_iff_span (p : Fin m → Fin n → ℝ) (S : Finset (Fin m)) :
    Separates p S ↔ Submodule.span ℝ (Set.range fun i : S => p i.val) = ⊤ := by
  let P := Submodule.span ℝ (Set.range fun i : S => p i.val)
  let e := dotProductEquiv ℝ (Fin n)
  constructor
  · intro h
    by_contra hne
    obtain ⟨f, hf, hP⟩ := P.exists_le_ker_of_lt_top (lt_top_iff_ne_top.mpr hne)
    let w := e.symm f
    have he : e w = f := e.apply_symm_apply f
    have hw : w = 0 := h w fun i hi => by
      rw [dotProduct_comm]
      change (e w) (p i) = 0
      rw [he]
      exact hP (Submodule.subset_span ⟨⟨i, hi⟩, rfl⟩)
    exact hf (he.symm.trans (by simp [hw]))
  · intro h w hw
    have contain : P ≤ LinearMap.ker (e w) := Submodule.span_le.mpr <| by
      rintro _ ⟨⟨i, hi⟩, rfl⟩
      change dotProduct w (p i) = 0
      rw [dotProduct_comm]
      exact hw i hi
    have : w ∈ P := by change w ∈ Submodule.span ℝ _; rw [h]; trivial
    exact dotProduct_self_eq_zero.mp (contain this)

/-- The classical real complement property, in its signed measurement kernel formulation. -/
def ComplementProperty (p : Fin m → Fin n → ℝ) : Prop :=
  ∀ S : Finset (Fin m), Separates p S ∨ Separates p Sᶜ

/-- Fixed squared scalar readings recover the weight up to its single global sign. -/
def Recovers (p : Fin m → Fin n → ℝ) : Prop :=
  ∀ w v : Fin n → ℝ, (∀ i, (dotProduct (p i) w) ^ 2 = (dotProduct (p i) v) ^ 2) →
    w = v ∨ w = -v

theorem recovers_iff_complement (p : Fin m → Fin n → ℝ) :
    Recovers p ↔ ComplementProperty p := by
  classical
  constructor
  · intro rec S
    by_contra h
    simp only [not_or, Separates, not_forall] at h
    obtain ⟨⟨u, hu, hnu⟩, ⟨v, hv, hnv⟩⟩ := h
    have eqRead (i : Fin m) :
        (dotProduct (p i) (u + v)) ^ 2 = (dotProduct (p i) (u - v)) ^ 2 := by
      rw [dotProduct_add, dotProduct_sub]
      by_cases hi : i ∈ S
      · simp [hu i hi]
      · simp [hv i (Finset.mem_compl.mpr hi)]
    rcases rec (u + v) (u - v) eqRead with hsame | hneg
    · apply hnv
      funext j
      have hj := congrFun hsame j
      simp only [Pi.add_apply, Pi.sub_apply] at hj
      change v j = 0
      linarith
    · apply hnu
      funext j
      have hj := congrFun hneg j
      simp only [Pi.add_apply, Pi.neg_apply, Pi.sub_apply] at hj
      change u j = 0
      linarith
  · intro cp w v h
    let S := Finset.univ.filter fun i => dotProduct (p i) w = dotProduct (p i) v
    rcases cp S with pos | neg
    · left
      apply sub_eq_zero.mp
      exact pos (w - v) fun i hi => by
        rw [dotProduct_sub, (Finset.mem_filter.mp hi).2, sub_self]
    · right
      apply eq_neg_of_add_eq_zero_left
      apply neg (w + v)
      intro i hi
      have hn : dotProduct (p i) w ≠ dotProduct (p i) v := fun he =>
        (Finset.mem_compl.mp hi) (Finset.mem_filter.mpr ⟨Finset.mem_univ _, he⟩)
      rw [dotProduct_add, (sq_eq_sq_iff_eq_or_eq_neg.mp (h i)).resolve_left hn, neg_add_cancel]

private theorem card_ge_of_separates (p : Fin m → Fin n → ℝ) (S : Finset (Fin m))
    (hS : Separates p S) : n ≤ S.card := by
  let A := LinearMap.pi fun i : S => dotProductEquiv ℝ (Fin n) (p i.val)
  have hinj : Function.Injective A := by
    intro u v huv
    apply sub_eq_zero.mp
    apply hS
    intro i hi
    rw [dotProduct_sub]
    exact sub_eq_zero.mpr (congrFun huv ⟨i, hi⟩)
  simpa [Module.finrank_fintype_fun_eq_card] using LinearMap.finrank_le_finrank_of_injective hinj

/-- Below twice the real dimension minus one, every fixed roster confounds two distinct forms. -/
theorem short_fixed_family_fails (hn : 0 < n) (hm : m < 2 * n - 1) (p : Fin m → Fin n → ℝ) :
    ∃ w v : Fin n → ℝ, (∀ i, (dotProduct (p i) w) ^ 2 = (dotProduct (p i) v) ^ 2) ∧
      w ≠ v ∧ w ≠ -v := by
  classical
  have hno : ¬ Recovers p := by
    intro h
    obtain ⟨S, _, hs⟩ := Finset.exists_subset_card_eq (s := (Finset.univ : Finset (Fin m)))
      (show min m (n - 1) ≤ Finset.univ.card from by simp)
    rcases (recovers_iff_complement p).mp h S with left | right
    · have hsize := card_ge_of_separates p S left
      omega
    · have hsize := card_ge_of_separates p Sᶜ right
      rw [Finset.card_compl, Fintype.card_fin] at hsize
      omega
  simp only [Recovers, not_forall, not_or] at hno
  obtain ⟨w, v, heq, hne, hneg⟩ := hno
  exact ⟨w, v, heq, hne, hneg⟩

/-- Rows of an ordinary real Vandermonde matrix, permitting any number of nodes. -/
def powerProbe (t : Fin m → ℝ) (i : Fin m) (j : Fin n) : ℝ := t i ^ j.val

/-- Any `n` rows at distinct nodes determine all the signed coordinates. -/
theorem power_probes_full_spark (t : Fin m → ℝ) (ht : Function.Injective t)
    (S : Finset (Fin m)) (hS : n ≤ S.card) : Separates (powerProbe (n := n) t) S := by
  classical
  obtain ⟨e, he⟩ := Function.Embedding.exists_of_card_le_finset (α := Fin n)
    (show Fintype.card (Fin n) ≤ S.card by simpa using hS)
  intro w hw
  let nodes := fun j : Fin n => t (e j)
  have hdet := Matrix.det_vandermonde_ne_zero_iff.mpr (ht.comp e.injective)
  apply Matrix.eq_zero_of_mulVec_eq_zero (M := Matrix.vandermonde nodes) hdet
  funext j
  exact hw (e j) (he ⟨j, rfl⟩)

/-- An explicit optimal roster: `2n - 1` different real nodes suffice for the moment-curve probes. -/
theorem power_probes_recover (hn : 0 < n) (hcount : 2 * n - 1 ≤ m)
    (t : Fin m → ℝ) (ht : Function.Injective t) : Recovers (powerProbe (n := n) t) := by
  apply (recovers_iff_complement _).mpr
  intro S
  by_cases h : n ≤ S.card
  · exact Or.inl (power_probes_full_spark t ht S h)
  · right
    apply power_probes_full_spark t ht
    rw [Finset.card_compl, Fintype.card_fin]
    omega

/-- Integer nodes `0, ..., 2n - 2` give an explicit deterministic exact measurement family. -/
theorem integer_power_probes_recover (hn : 0 < n) :
    Recovers (powerProbe (n := n) (fun i : Fin (2 * n - 1) => (i.val : ℝ))) := by
  apply power_probes_recover hn le_rfl
  intro i j h
  exact Fin.ext (Nat.cast_injective h)

/-- The criterion identifies the effective tied GLU matrix, including the zero neuron. -/
theorem tied_glu_identifies_matrix_iff {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (p : Fin m → Fin n → ℝ) :
    (∀ w v : Fin n → ℝ, (∀ i, tiedRead ψ w (p i) = tiedRead ψ v (p i)) →
      vecMulVec w w = vecMulVec v v) ↔ ComplementProperty p := by
  simpa only [Recovers, tied_read_eq_square hψ, rank_one_eq_iff_sign] using recovers_iff_complement p

/-- Even if zero neurons are excluded, every short fixed family confounds two genuinely
nonzero tied neurons with different effective matrices. -/
theorem short_family_confounds_nonzero_neurons (hn : 0 < n) (hm : m < 2 * n - 1)
    {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (p : Fin m → Fin n → ℝ) :
    ∃ w v : Fin n → ℝ, w ≠ 0 ∧ v ≠ 0 ∧ (∀ i, tiedRead ψ w (p i) = tiedRead ψ v (p i)) ∧
      vecMulVec w w ≠ vecMulVec v v := by
  have blind (w : Fin n → ℝ) (hnz : w ≠ 0) (hz : ∀ i, dotProduct (p i) w = 0) :
      ∃ a b : Fin n → ℝ, a ≠ 0 ∧ b ≠ 0 ∧ (∀ i, tiedRead ψ a (p i) = tiedRead ψ b (p i)) ∧
        vecMulVec a a ≠ vecMulVec b b := by
    obtain ⟨j, hj⟩ : ∃ j, w j ≠ 0 := by
      by_contra! hall
      exact hnz (funext hall)
    refine ⟨w, (2 : ℝ) • w, hnz, smul_ne_zero (by norm_num) hnz, ?_, ?_⟩
    · intro i
      simp [tied_read_eq_square hψ, dotProduct_smul, hz]
    · intro h
      rcases (rank_one_eq_iff_sign _ _).mp h with h | h
      all_goals
        have hh := congrFun h j
        simp only [Pi.smul_apply, Pi.neg_apply, smul_eq_mul] at hh
        exact hj (by linarith)
  obtain ⟨w, v, hr, hne, hneg⟩ := short_fixed_family_fails hn hm p
  by_cases hw : w = 0
  · subst w
    refine blind v (Ne.symm hne) fun i => ?_
    have hr' := hr i
    simpa using hr'.symm
  by_cases hv : v = 0
  · subst v
    exact blind w hw fun i => by simpa using hr i
  refine ⟨w, v, hw, hv, fun i => by simpa only [tied_read_eq_square hψ] using hr i, ?_⟩
  exact fun h => ((rank_one_eq_iff_sign _ _).mp h).elim hne hneg

/-- Exact fixed measurement budget for recovering tied real GLU forms. -/
theorem fixed_tied_budget_iff (hn : 0 < n) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) :
    (∃ p : Fin m → Fin n → ℝ, ∀ w v : Fin n → ℝ,
      (∀ i, tiedRead ψ w (p i) = tiedRead ψ v (p i)) → vecMulVec w w = vecMulVec v v) ↔
      2 * n - 1 ≤ m := by
  constructor
  · rintro ⟨p, h⟩
    by_contra! hm
    obtain ⟨w, v, _, _, hr, hne⟩ := short_family_confounds_nonzero_neurons hn hm hψ p
    exact hne (h w v hr)
  · intro hm
    let t := fun i : Fin m => (i.val : ℝ)
    have ht : Function.Injective t := fun i j h => Fin.ext (Nat.cast_injective h)
    exact ⟨powerProbe t, (tied_glu_identifies_matrix_iff hψ _).mpr
      ((recovers_iff_complement _).mp (power_probes_recover hn hm t ht))⟩

end RankOnePhaseRetrieval

/-! ## Section 2: Sharp Adaptive Phase Retrieval for a Real Tied GLU Neuron -/

section AdaptiveRankOnePhase

variable {n k : ℕ}

/-- The query at round `k` can use exactly its `k` preceding scalar readings. -/
abbrev Policy (n : ℕ) := (k : ℕ) → (Fin k → ℝ) → Fin n → ℝ

/-- The transcript is the ordered vector of squared real projections. -/
def history (p : Policy n) (w : Fin n → ℝ) : (k : ℕ) → Fin k → ℝ
  | 0 => Fin.elim0
  | k + 1 => Fin.snoc (history p w k) ((dotProduct (p k (history p w k)) w) ^ 2)

/-- Any two candidate weights with the same complete transcript differ only in global sign. -/
def Identifies (p : Policy n) (k : ℕ) : Prop :=
  ∀ w v, history p w k = history p v k → w = v ∨ w = -v

private theorem prefix_eq (p : Policy n) (w v : Fin n → ℝ) {a b : ℕ} (hab : a ≤ b)
    (h : history p w b = history p v b) : history p w a = history p v a := by
  induction b with
  | zero => have := Nat.eq_zero_of_le_zero hab; subst a; exact h
  | succ b ih =>
    rcases Nat.eq_or_lt_of_le hab with rfl | hlt
    · exact h
    · apply ih (Nat.le_of_lt_succ hlt)
      exact funext fun i => by simpa only [history, Fin.snoc_castSucc] using congrFun h i.castSucc

private def digit (a : ℝ) : ℤ := if a < 0 then -1 else if a = 0 then 0 else 1

private theorem digit_bounds (a : ℝ) : -1 ≤ digit a ∧ digit a ≤ 1 := by
  unfold digit
  split_ifs <;> decide

private theorem digit_reconstruct (a : ℝ) : (digit a : ℝ) * |a| = a := by
  rcases lt_trichotomy a 0 with h | rfl | h
  · simp [digit, h, abs_of_neg h]
  · simp [digit]
  · simp [digit, h.not_gt, h.ne', abs_of_pos h]

private theorem digit_neg (a : ℝ) : digit (-a) = -digit a := by
  rcases lt_trichotomy a 0 with h | rfl | h
  · simp [digit, h, h.ne, h.not_gt]
  · simp [digit]
  · simp [digit, h, h.not_gt, h.ne']

private def code (d : Fin n → ℤ) : ℤ := ∑ j, 3 ^ j.val * d j

private theorem code_succ (d : Fin (n + 1) → ℤ) : code d = d 0 + 3 * code (fun i => d i.succ) := by
  rw [code, Fin.sum_univ_succ, code, Finset.mul_sum]
  simp only [Fin.val_zero, pow_zero, one_mul, Fin.val_succ, pow_succ]
  congr 1
  exact Finset.sum_congr rfl fun i _ => by ring

private theorem code_injective (d e : Fin n → ℤ)
    (hd : ∀ i, -1 ≤ d i ∧ d i ≤ 1) (he : ∀ i, -1 ≤ e i ∧ e i ≤ 1)
    (h : code d = code e) : d = e := by
  induction n with
  | zero => exact Subsingleton.elim _ _
  | succ n ih =>
    rw [code_succ, code_succ] at h
    have hhead : d 0 = e 0 := by have := hd 0; have := he 0; omega
    have htail := ih (fun i => d i.succ) (fun i => e i.succ)
      (fun i => hd i.succ) (fun i => he i.succ) (by omega)
    exact funext (Fin.cases hhead fun i => congrFun htail i)

private theorem code_neg (d : Fin n → ℤ) : code (fun i => -d i) = -code d := by
  simp [code]

/-- Divide each radix weight by its measured coordinate magnitude. Division by zero gives zero. -/
def radixProbe (s : Fin n → ℝ) (i : Fin n) : ℝ := 3 ^ i.val / Real.sqrt (s i)

private theorem radix_dot (w : Fin n → ℝ) :
    dotProduct (radixProbe (fun i => (w i) ^ 2)) w = (code (fun i => digit (w i)) : ℝ) := by
  simp only [dotProduct, code, Int.cast_sum, Int.cast_mul, Int.cast_pow, Int.cast_ofNat]
  apply Finset.sum_congr rfl
  intro i _
  rw [radixProbe, Real.sqrt_sq_eq_abs]
  by_cases hw : w i = 0
  · simp [hw, digit]
  · have hpos := abs_ne_zero.mpr hw
    field_simp [hpos]
    have hrec := digit_reconstruct (w i)
    linear_combination -hrec

/-- Rescale the final probe by a known positive factor. Its sup norm is less than one. -/
def signProbe (s : Fin n → ℝ) : Fin n → ℝ := (1 + ‖radixProbe s‖)⁻¹ • radixProbe s

theorem signProbe_norm_lt_one (s : Fin n → ℝ) : ‖signProbe s‖ < 1 := by
  have hp : 0 < 1 + ‖radixProbe s‖ := by positivity
  rw [signProbe, norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hp), inv_mul_eq_div]
  exact (div_lt_one hp).mpr (by linarith)

/-- Equality of coordinate squares and of the one extra intensity identifies the sign orbit. -/
theorem sign_probe_identifies (w v : Fin n → ℝ) (hmag : ∀ i, (w i) ^ 2 = (v i) ^ 2)
    (hr : (dotProduct (signProbe (fun i => (w i) ^ 2)) w) ^ 2 =
      (dotProduct (signProbe (fun i => (v i) ^ 2)) v) ^ 2) : w = v ∨ w = -v := by
  have hvec : (fun i => (w i) ^ 2) = (fun i => (v i) ^ 2) := funext hmag
  simp only [signProbe, smul_dotProduct, smul_eq_mul, mul_pow, radix_dot] at hr
  rw [hvec] at hr
  have hp : (1 + ‖radixProbe (fun i => (v i) ^ 2)‖)⁻¹ ^ 2 ≠ 0 := by positivity
  have he := sq_eq_sq_iff_eq_or_eq_neg.mp (mul_left_cancel₀ hp hr)
  have hsame (a b : Fin n → ℝ) (habs : ∀ i, |a i| = |b i|)
      (hc : code (fun i => digit (a i)) = code (fun i => digit (b i))) : a = b := by
    have hd := code_injective _ _ (fun i => digit_bounds (a i)) (fun i => digit_bounds (b i)) hc
    funext i
    rw [← digit_reconstruct (a i), ← digit_reconstruct (b i), habs i, congrFun hd i]
  have habs (i : Fin n) := (sq_eq_sq_iff_abs_eq_abs _ _).mp (hmag i)
  rcases he with h | h
  · left
    apply hsame w v habs
    exact_mod_cast h
  · right
    apply hsame w (-v) (fun i => by simpa using habs i)
    simp only [Pi.neg_apply, digit_neg, code_neg]
    exact_mod_cast h

/-- Standard coordinate probes followed by the normalized radix sign probe. -/
def coordinatePolicy (n : ℕ) : Policy n := fun k h =>
  if hk : k < n then Pi.single ⟨k, hk⟩ 1
  else if heq : k = n then signProbe (fun i => h (Fin.cast heq.symm i)) else 0

/-- Every coefficient of every query is in the unit interval in absolute value, for all histories. -/
theorem coordinatePolicy_norm_le_one (h : Fin k → ℝ) : ‖coordinatePolicy n k h‖ ≤ 1 := by
  unfold coordinatePolicy
  split
  · apply (pi_norm_le_iff_of_nonneg zero_le_one).mpr
    intro i
    simp only [Pi.single_apply]
    split <;> simp
  · split
    · exact (signProbe_norm_lt_one _).le
    · simp

private theorem coordinate_prefix (w : Fin n → ℝ) (hk : k ≤ n) (i : Fin k) :
    history (coordinatePolicy n) w k i = (w ⟨i.val, lt_of_lt_of_le i.isLt hk⟩) ^ 2 := by
  induction k with
  | zero => exact Fin.elim0 i
  | succ k ih =>
    refine Fin.lastCases ?_ (fun j => ?_) i
    · simp [history, coordinatePolicy, show k < n by omega, single_dotProduct]
    · simpa only [history, Fin.snoc_castSucc, Fin.val_castSucc] using ih (by omega) j

theorem coordinate_policy_identifies : Identifies (coordinatePolicy n) (n + 1) := by
  intro w v h
  have hw : history (coordinatePolicy n) w n = fun i => (w i) ^ 2 :=
    funext fun i => coordinate_prefix w le_rfl i
  have hv : history (coordinatePolicy n) v n = fun i => (v i) ^ 2 :=
    funext fun i => coordinate_prefix v le_rfl i
  have hpre := prefix_eq _ _ _ (Nat.le_succ n) h
  rw [hw, hv] at hpre
  apply sign_probe_identifies w v (congrFun hpre)
  simpa [history, coordinatePolicy, hw, hv] using congrFun h (Fin.last n)

private theorem history_eq_of_path (p : Policy n) (x y : Fin n → ℝ) (k : ℕ)
    (heq : ∀ j < k, (dotProduct (p j (history p x j)) x) ^ 2 =
      (dotProduct (p j (history p x j)) y) ^ 2) : history p x k = history p y k := by
  induction k with
  | zero => rfl
  | succ k ih =>
    have hpre := ih fun j hj => heq j (Nat.lt_trans hj (Nat.lt_succ_self k))
    rw [history, history, ← hpre, heq k (Nat.lt_succ_self k)]

private theorem short_linear_null {r : ℕ} (rows : Fin r → Fin n → ℝ) (hr : r < n) :
    ∃ u : Fin n → ℝ, u ≠ 0 ∧ ∀ i, dotProduct (rows i) u = 0 := by
  let A := LinearMap.pi fun i => dotProductEquiv ℝ (Fin n) (rows i)
  by_contra! h
  have hinj : Function.Injective A := by
    intro u v huv
    by_contra hne
    obtain ⟨i, hi⟩ := h (u - v) (sub_ne_zero.mpr hne)
    exact hi (by rw [dotProduct_sub]; exact sub_eq_zero.mpr (congrFun huv i))
  have hd := LinearMap.finrank_le_finrank_of_injective hinj
  simp [Module.finrank_fintype_fun_eq_card] at hd
  omega

private theorem line_square_collision (a b : ℝ) :
    ∃ s t : ℝ, s ≠ t ∧ (a + s * b) ^ 2 = (a + t * b) ^ 2 := by
  by_cases hb : b = 0
  · exact ⟨0, 1, by norm_num, by simp [hb]⟩
  · refine ⟨-a / b - 1, -a / b + 1, by linarith, ?_⟩
    apply sq_eq_sq_iff_eq_or_eq_neg.mpr
    right
    field_simp
    ring

private theorem dimension_query_collision (d : ℕ) (p : Policy (d + 2)) :
    ∃ w v, w ≠ 0 ∧ v ≠ 0 ∧ history p w (d + 2) = history p v (d + 2) ∧ w ≠ v ∧ w ≠ -v := by
  let first := p 0 (history p (0 : Fin (d + 2) → ℝ) 0)
  by_cases h0 : first = 0
  · let rows := fun i : Fin (d + 1) => p (i.val + 1) (history p 0 (i.val + 1))
    obtain ⟨u, hnu, hu⟩ := short_linear_null rows (by omega)
    have invis (s : ℝ) : history p 0 (d + 2) = history p (s • u) (d + 2) := by
      apply history_eq_of_path
      intro j hj
      cases j with
      | zero => change (dotProduct first 0) ^ 2 = (dotProduct first (s • u)) ^ 2; simp [h0]
      | succ j =>
        have hrow : dotProduct (p (j + 1) (history p 0 (j + 1))) u = 0 := hu ⟨j, by omega⟩
        simp [dotProduct_smul, hrow]
    obtain ⟨i, hi⟩ : ∃ i, u i ≠ 0 := by
      by_contra! hall
      exact hnu (funext hall)
    refine ⟨u, (2 : ℝ) • u, hnu, smul_ne_zero (by norm_num) hnu, ?_, ?_, ?_⟩
    · simpa only [one_smul] using (invis 1).symm.trans (invis 2)
    all_goals
      intro h
      have hc := congrFun h i
      simp only [Pi.neg_apply, Pi.smul_apply, smul_eq_mul] at hc
      exact hi (by linarith)
  · let x := first
    have anchor : dotProduct first x ≠ 0 := fun h => h0 (dotProduct_self_eq_zero.mp h)
    let rows := fun i : Fin (d + 1) => p i.val (history p x i.val)
    obtain ⟨u, hnu, hu⟩ := short_linear_null rows (by omega)
    obtain ⟨j, hj⟩ : ∃ j, u j ≠ 0 := by
      by_contra! hall
      exact hnu (funext hall)
    have hfixed (s : ℝ) : history p x (d + 1) = history p (x + s • u) (d + 1) := by
      apply history_eq_of_path
      intro i hi
      have hrow := hu ⟨i, hi⟩
      change dotProduct (p i (history p x i)) u = 0 at hrow
      simp [dotProduct_add, dotProduct_smul, hrow]
    let last := p (d + 1) (history p x (d + 1))
    let a := dotProduct last x
    let b := dotProduct last u
    obtain ⟨s, t, hst, hsq⟩ := line_square_collision a b
    have transcript (v : ℝ) : history p (x + v • u) (d + 2) =
        Fin.snoc (history p x (d + 1)) ((a + v * b) ^ 2) := by
      rw [history, ← hfixed, dotProduct_add, dotProduct_smul]
      rfl
    have hu0 : dotProduct first u = 0 := hu 0
    have nz (v : ℝ) : x + v • u ≠ 0 := by
      intro h
      apply anchor
      simpa [dotProduct_add, dotProduct_smul, hu0] using congrArg (dotProduct first) h
    refine ⟨x + s • u, x + t • u, nz s, nz t, by rw [transcript, transcript, hsq], ?_, ?_⟩
    · intro heq
      have h := congrFun heq j
      simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul, add_right_inj] at h
      exact hst (mul_right_cancel₀ hj h)
    · intro hneg
      have h := congrArg (dotProduct first) hneg
      simp only [dotProduct_add, dotProduct_smul, dotProduct_neg, hu0, smul_zero, add_zero] at h
      exact anchor (by linarith)

/-- Every deterministic `n`-query policy in dimension `n ≥ 2` fails on a pair outside one sign orbit. -/
theorem adaptive_n_queries_fail (hn : 2 ≤ n) (p : Policy n) :
    ∃ w v, w ≠ 0 ∧ v ≠ 0 ∧ history p w n = history p v n ∧ w ≠ v ∧ w ≠ -v := by
  obtain ⟨d, hd⟩ := Nat.exists_eq_add_of_le hn
  rw [Nat.add_comm] at hd
  subst n
  exact dimension_query_collision d p

/-- Exact deterministic adaptive budget in dimension at least two. -/
theorem adaptive_budget_iff (hn : 2 ≤ n) :
    (∃ p : Policy n, Identifies p k) ↔ n + 1 ≤ k := by
  constructor
  · rintro ⟨p, hp⟩
    by_contra! h
    obtain ⟨w, v, _, _, heq, hne, hneg⟩ := adaptive_n_queries_fail hn p
    exact (hp w v (prefix_eq p w v (by omega) heq)).elim hne hneg
  · intro hk
    exact ⟨coordinatePolicy n, fun w v heq => coordinate_policy_identifies w v
      (prefix_eq _ w v hk heq)⟩

theorem one_dimensional_budget_iff :
    (∃ p : Policy 1, Identifies p k) ↔ 1 ≤ k := by
  constructor
  · rintro ⟨p, hp⟩
    by_contra! h
    have hk : k = 0 := by omega
    subst k
    have h := hp 0 1 rfl
    rcases h with h | h <;> have bad := congrFun h 0 <;> norm_num at bad
  · intro hk
    let p : Policy 1 := fun _ _ => Pi.single 0 1
    refine ⟨p, fun w v h => ?_⟩
    have hp := congrFun (prefix_eq p w v hk h) (Fin.last 0)
    have hs : (w 0) ^ 2 = (v 0) ^ 2 := by
      simp only [history, Fin.snoc_last, p, single_dotProduct, one_mul] at hp
      exact hp
    rcases sq_eq_sq_iff_eq_or_eq_neg.mp hs with h | h
    · left; funext i; simpa only [Subsingleton.elim i 0] using h
    · right; funext i; simpa only [Subsingleton.elim i 0, Pi.neg_apply] using h

/-- The squared-projection transcript is the actual forward transcript of the tied GLU. -/
def gluHistory (p : Policy n) (ψ : ℝ → ℝ) (w : Fin n → ℝ) : (k : ℕ) → Fin k → ℝ
  | 0 => Fin.elim0
  | k + 1 => Fin.snoc (gluHistory p ψ w k) (tiedRead ψ w (p k (gluHistory p ψ w k)))

theorem gluHistory_eq_history (p : Policy n) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (w : Fin n → ℝ)
    (k : ℕ) : gluHistory p ψ w k = history p w k := by
  induction k with
  | zero => rfl
  | succ k ih => rw [gluHistory, history, ih, tied_read_eq_square hψ]

/-- Exact adaptive budget for recovering the effective matrix from actual GLU evaluations. -/
theorem adaptive_tied_glu_budget_iff (hn : 2 ≤ n) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) :
    (∃ p : Policy n, ∀ w v, gluHistory p ψ w k = gluHistory p ψ v k →
      vecMulVec w w = vecMulVec v v) ↔ n + 1 ≤ k := by
  simpa only [gluHistory_eq_history _ hψ, rank_one_eq_iff_sign, Identifies] using
    (adaptive_budget_iff (k := k) hn)

end AdaptiveRankOnePhase

/-! ## Section 3: Adaptive Phase Retrieval on Finite Unions of Real Subspaces -/

section SubspaceAdaptivePhase

variable {n s k : ℕ} {ι : Type*} [Fintype ι]

abbrev Vec (n : ℕ) := Fin n → ℝ

private theorem bounded_avoid (F : Finset (Vec n)) (hF : ∀ x ∈ F, x ≠ 0) :
    ∃ a : Vec n, ‖a‖ ≤ 1 ∧ ∀ x ∈ F, dotProduct a x ≠ 0 := by
  classical
  let lift := fun x : Vec n => WithLp.toLp 2 x
  obtain ⟨v, hv⟩ := exists_vec_not_ortho_all
    (E := EuclideanSpace ℝ (Fin n)) F lift (fun x hx he => hF x hx (congrArg WithLp.ofLp he))
  let a := WithLp.ofLp v
  let c := (1 + ‖a‖)⁻¹
  have hc : 0 < c := by dsimp [c]; positivity
  refine ⟨c • a, ?_, fun x hx => ?_⟩
  · rw [norm_smul, Real.norm_eq_abs, abs_of_pos hc]
    dsimp only [c]
    rw [inv_mul_eq_div]
    exact (div_le_one (by positivity)).mpr (by linarith)
  · rw [smul_dotProduct, smul_eq_mul]
    apply mul_ne_zero hc.ne'
    simpa [EuclideanSpace.inner_eq_star_dotProduct, lift, a] using hv x hx

/-- The same `s` signed readings are injective on each of finitely many subspaces of
dimension at most `s`. Their amplitudes are bounded independently of the subspaces. -/
theorem simultaneous_reads (V : ι → Submodule ℝ (Vec n))
    (hd : ∀ j, Module.finrank ℝ (V j) ≤ s) :
    ∃ a : Fin s → Vec n, (∀ i, ‖a i‖ ≤ 1) ∧
      ∀ j (x : Vec n), x ∈ V j → (∀ i, dotProduct (a i) x = 0) → x = 0 := by
  classical
  induction s generalizing V with
  | zero =>
    refine ⟨Fin.elim0, fun i => i.elim0, fun j x hx _ => ?_⟩
    simpa [Submodule.finrank_eq_zero.mp (Nat.le_zero.mp (hd j))] using hx
  | succ s ih =>
    have ex (j : ι) (hj : V j ≠ ⊥) : ∃ w ∈ V j, w ≠ (0 : Vec n) := by
      by_contra! h
      exact hj (eq_bot_iff.mpr fun x hx => (Submodule.mem_bot ℝ).mpr (h x hx))
    let u (j : ι) : Vec n := if h : V j ≠ ⊥ then (ex j h).choose else 0
    let active := Finset.univ.filter (fun j => V j ≠ ⊥)
    obtain ⟨b, hb, avoid⟩ := bounded_avoid (active.image u) (by
      intro x hx
      obtain ⟨j, hj, rfl⟩ := Finset.mem_image.mp hx
      have hV := (Finset.mem_filter.mp hj).2
      simpa [u, hV] using (ex j hV).choose_spec.2)
    let V' := fun j => V j ⊓ LinearMap.ker (dotProductEquiv ℝ (Fin n) b)
    have smaller (j : ι) : Module.finrank ℝ (V' j) ≤ s := by
      by_cases hz : V j = ⊥
      · change Module.finrank ℝ ↥(V j ⊓ _) ≤ s
        rw [hz, bot_inf_eq, finrank_bot]
        exact Nat.zero_le _
      · have hstrict : V' j < V j := lt_of_le_of_ne inf_le_left (by
          intro eq
          have hu : u j ∈ V j := by simpa [u, hz] using (ex j hz).choose_spec.1
          have hh : u j ∈ V' j := eq.symm ▸ hu
          exact avoid _ (Finset.mem_image.mpr ⟨j, Finset.mem_filter.mpr ⟨Finset.mem_univ _, hz⟩, rfl⟩) hh.2)
        have := Submodule.finrank_lt_finrank_of_lt hstrict
        have := hd j
        omega
    obtain ⟨tail, ht, hinj⟩ := ih V' smaller
    refine ⟨Fin.cons b tail, fun i => Fin.cases hb ht i, fun j x hx h => ?_⟩
    exact hinj j x ⟨hx, by change dotProduct b x = 0; simpa only [Fin.cons_zero] using h 0⟩
      (fun i => by simpa only [Fin.cons_succ] using h i.succ)

/-- One extra bounded squared projection separates any finite set modulo global sign. -/
theorem finite_sign_separation (F : Finset (Vec n)) :
    ∃ a : Vec n, ‖a‖ ≤ 1 ∧ ∀ x ∈ F, ∀ y ∈ F,
      (dotProduct a x) ^ 2 = (dotProduct a y) ^ 2 → x = y ∨ x = -y := by
  classical
  let pairs := F ×ˢ F
  let dirs := (pairs.image (fun z => z.1 - z.2) ∪ pairs.image (fun z => z.1 + z.2)).erase 0
  obtain ⟨a, ha, avoid⟩ := bounded_avoid dirs fun _ h => (Finset.mem_erase.mp h).1
  refine ⟨a, ha, fun x hx y hy he => ?_⟩
  have hxy : (x, y) ∈ pairs := Finset.mem_product.mpr ⟨hx, hy⟩
  rcases sq_eq_sq_iff_eq_or_eq_neg.mp he with h | h
  · left
    by_contra hne
    exact avoid (x - y) (Finset.mem_erase.mpr ⟨sub_ne_zero.mpr hne,
      Finset.mem_union_left _ (Finset.mem_image.mpr ⟨(x, y), hxy, rfl⟩)⟩)
      (by rw [dotProduct_sub, h, sub_self])
  · right
    by_contra hne
    exact avoid (x + y) (Finset.mem_erase.mpr ⟨fun h0 => hne (eq_neg_of_add_eq_zero_left h0),
      Finset.mem_union_right _ (Finset.mem_image.mpr ⟨(x, y), hxy, rfl⟩)⟩)
      (by rw [dotProduct_add, h, neg_add_cancel])

/-- A model can include every point on every listed subspace, including zero. -/
def InModel (V : ι → Submodule ℝ (Vec n)) (x : Vec n) : Prop := ∃ j, x ∈ V j

abbrev fiber (V : ι → Submodule ℝ (Vec n)) (a : Fin s → Vec n) (d : Vec s) :=
  {x : Vec n // InModel V x ∧ ∀ i, (dotProduct (a i) x) ^ 2 = d i}

private def fiberCode (V : ι → Submodule ℝ (Vec n)) (a : Fin s → Vec n) (d : Vec s)
    (x : fiber V a d) : ι × (Fin s → Bool) :=
  ⟨x.property.1.choose, fun i => decide (dotProduct (a i) x.val < 0)⟩

omit [Fintype ι] in
private theorem fiberCode_injective (V : ι → Submodule ℝ (Vec n)) (a : Fin s → Vec n)
    (hinj : ∀ j (x : Vec n), x ∈ V j → (∀ i, dotProduct (a i) x = 0) → x = 0)
    (d : Vec s) : Function.Injective (fiberCode V a d) := by
  intro x y he
  have hj : x.property.1.choose = y.property.1.choose := congrArg Prod.fst he
  have hx := x.property.1.choose_spec
  have hy := y.property.1.choose_spec
  rw [← hj] at hy
  apply Subtype.ext
  apply sub_eq_zero.mp
  apply hinj _ _ ((V _).sub_mem hx hy)
  intro i
  have same := congrFun (congrArg Prod.snd he) i
  change decide (dotProduct (a i) x.val < 0) = decide (dotProduct (a i) y.val < 0) at same
  have hh := decide_eq_decide.mp same
  have hsq := (x.property.2 i).trans (y.property.2 i).symm
  rw [dotProduct_sub, sub_eq_zero]
  rcases sq_eq_sq_iff_eq_or_eq_neg.mp hsq with heq | heq
  · exact heq
  · by_cases h : dotProduct (a i) x.val < 0
    · have := hh.mp h; linarith
    · have := mt hh.mpr h; linarith

/-- The signed lift has at most `|ι| · 2^s` candidates, including any zero coordinates. -/
theorem fiber_card_le (V : ι → Submodule ℝ (Vec n)) (a : Fin s → Vec n)
    (hinj : ∀ j (x : Vec n), x ∈ V j → (∀ i, dotProduct (a i) x = 0) → x = 0)
    (d : Vec s) : Nat.card (fiber V a d) ≤ Fintype.card ι * 2 ^ s := by
  classical
  letI := Fintype.ofInjective (fiberCode V a d) (fiberCode_injective V a hinj d)
  simpa [Nat.card_eq_fintype_card, Fintype.card_fun] using
    Fintype.card_le_of_injective _ (fiberCode_injective V a hinj d)

private theorem final_probe (V : ι → Submodule ℝ (Vec n)) (a : Fin s → Vec n)
    (hinj : ∀ j (x : Vec n), x ∈ V j → (∀ i, dotProduct (a i) x = 0) → x = 0)
    (d : Vec s) : ∃ b : Vec n, ‖b‖ ≤ 1 ∧ ∀ x y : fiber V a d,
      (dotProduct b x.val) ^ 2 = (dotProduct b y.val) ^ 2 → x.val = y.val ∨ x.val = -y.val := by
  classical
  letI := Fintype.ofInjective (fiberCode V a d) (fiberCode_injective V a hinj d)
  let F := Finset.univ.image (Subtype.val : fiber V a d → Vec n)
  obtain ⟨b, hb, h⟩ := finite_sign_separation F
  exact ⟨b, hb, fun x y => h _ (Finset.mem_image.mpr ⟨x, Finset.mem_univ _, rfl⟩)
    _ (Finset.mem_image.mpr ⟨y, Finset.mem_univ _, rfl⟩)⟩

/-- Sign-orbit identifiability restricted to weights in a specified model. -/
def IdentifiesOn (M : Vec n → Prop) (p : Policy n) (k : ℕ) : Prop :=
  ∀ x, M x → ∀ y, M y → history p x k = history p y k → x = y ∨ x = -y

private def twoStage (a : Fin s → Vec n) (last : Vec s → Vec n) : Policy n := fun k h =>
  if hk : k < s then a ⟨k, hk⟩
  else if heq : k = s then last (fun i => h (Fin.cast heq.symm i)) else 0

private theorem twoStage_prefix (a : Fin s → Vec n) (last : Vec s → Vec n) (w : Vec n)
    (hk : k ≤ s) (i : Fin k) : history (twoStage a last) w k i =
      (dotProduct (a ⟨i.val, lt_of_lt_of_le i.isLt hk⟩) w) ^ 2 := by
  induction k with
  | zero => exact Fin.elim0 i
  | succ k ih =>
    refine Fin.lastCases ?_ (fun j => ?_) i
    · simp [history, twoStage, show k < s by omega]
    · simpa only [history, Fin.snoc_castSucc, Fin.val_castSucc] using ih (by omega) j

theorem history_prefix (p : Policy n) (w v : Vec n) {a b : ℕ} (hab : a ≤ b)
    (h : history p w b = history p v b) : history p w a = history p v a := by
  induction b with
  | zero => have := Nat.eq_zero_of_le_zero hab; subst a; exact h
  | succ b ih =>
    rcases Nat.eq_or_lt_of_le hab with rfl | hlt
    · exact h
    · apply ih (Nat.le_of_lt_succ hlt)
      exact funext fun i => by simpa only [history, Fin.snoc_castSucc] using congrFun h i.castSucc

/-- A finite union admits a sup-norm-bounded policy with `s` fixed probes and one adaptive probe. -/
theorem union_upper (V : ι → Submodule ℝ (Vec n)) (hd : ∀ j, Module.finrank ℝ (V j) ≤ s) :
    ∃ p : Policy n, (∀ k h, ‖p k h‖ ≤ 1) ∧ IdentifiesOn (InModel V) p (s + 1) := by
  classical
  obtain ⟨a, ha, hinj⟩ := simultaneous_reads V hd
  let last := fun d => (final_probe V a hinj d).choose
  let p := twoStage a last
  refine ⟨p, fun k h => ?_, fun x hx y hy heq => ?_⟩
  · dsimp only [p, twoStage]
    split
    · exact ha _
    · split
      · exact (final_probe V a hinj _).choose_spec.1
      · simp
  · let d := history p x s
    have hdxy := history_prefix p x y (Nat.le_succ s) heq
    have hxread (i : Fin s) : (dotProduct (a i) x) ^ 2 = d i :=
      (twoStage_prefix a last x le_rfl i).symm
    have hyread (i : Fin s) : (dotProduct (a i) y) ^ 2 = d i :=
      (twoStage_prefix a last y le_rfl i).symm.trans (congrFun hdxy.symm i)
    apply (final_probe V a hinj d).choose_spec.2 ⟨x, hx, hxread⟩ ⟨y, hy, hyread⟩
    have hh := congrFun heq (Fin.last s)
    simp only [history, Fin.snoc_last] at hh
    rw [← hdxy] at hh
    simpa [p, twoStage, d, last] using hh

/-- Every ambient adaptive query pulls back to a squared linear query on a model subspace. -/
private def pullPolicy (L : Vec s →ₗ[ℝ] Vec n) (p : Policy n) : Policy s := fun t h =>
  (dotProductEquiv ℝ (Fin s)).symm (((dotProductEquiv ℝ (Fin n)) (p t h)).comp L)

private theorem pull_history (L : Vec s →ₗ[ℝ] Vec n) (p : Policy n) (x : Vec s) (k : ℕ) :
    history (pullPolicy L p) x k = history p (L x) k := by
  induction k with
  | zero => rfl
  | succ k ih =>
    rw [history, history, ih]
    congr 2
    change (dotProductEquiv ℝ (Fin s) ((dotProductEquiv ℝ (Fin s)).symm _)) x = _
    rw [LinearEquiv.apply_symm_apply]
    rfl

private def coordinates (V : Submodule ℝ (Vec n)) (hd : Module.finrank ℝ V = s) :
    Vec s ≃ₗ[ℝ] V := (Module.finBasisOfFinrankEq ℝ V hd).equivFun.symm

/-- Any subspace of full intrinsic dimension transfers the dense adaptive lower bound. -/
theorem plane_lower (V : Submodule ℝ (Vec n)) (hd : Module.finrank ℝ V = s)
    {M : Vec n → Prop} (incl : ∀ x ∈ V, M x) (hs : 2 ≤ s)
    (p : Policy n) (success : IdentifiesOn M p k) : s + 1 ≤ k := by
  let e := coordinates V hd
  let L := V.subtype.comp e.toLinearMap
  have inj : Function.Injective L := Subtype.val_injective.comp e.injective
  apply (adaptive_budget_iff hs).mp
  refine ⟨pullPolicy L p, fun x y hh => ?_⟩
  rw [pull_history, pull_history] at hh
  rcases success _ (incl _ (e x).property) _ (incl _ (e y).property) hh with h | h
  · exact Or.inl (inj h)
  · exact Or.inr (inj (h.trans (map_neg L y).symm))

/-- The sharp worst-case number is `s + 1` once one model subspace attains dimension `s ≥ 2`. -/
theorem union_budget_iff (V : ι → Submodule ℝ (Vec n)) (hd : ∀ j, Module.finrank ℝ (V j) ≤ s)
    (attained : ∃ j, Module.finrank ℝ (V j) = s) (hs : 2 ≤ s) :
    (∃ p, IdentifiesOn (InModel V) p k) ↔ s + 1 ≤ k := by
  constructor
  · rintro ⟨p, hp⟩
    obtain ⟨j, hj⟩ := attained
    exact plane_lower (V j) hj (fun _ h => ⟨j, h⟩) hs p hp
  · intro hk
    obtain ⟨p, _, hp⟩ := union_upper V hd
    exact ⟨p, fun x hx y hy h => hp x hx y hy (history_prefix p x y hk h)⟩

/-- The coordinate plane with support contained in `T`. -/
def coordinatePlane (T : Finset (Fin n)) : Submodule ℝ (Vec n) where
  carrier := {x | ∀ i, i ∉ T → x i = 0}
  zero_mem' := by simp
  add_mem' hx hy i hi := by simp [hx i hi, hy i hi]
  smul_mem' c x hx i hi := by simp [hx i hi]

private def supportCoordinates (T : Finset (Fin n)) : coordinatePlane T ≃ₗ[ℝ] (T → ℝ) where
  toFun x i := x.val i.val
  invFun y := ⟨fun i => if h : i ∈ T then y ⟨i, h⟩ else 0, fun i hi => by simp [hi]⟩
  left_inv x := by
    apply Subtype.ext
    funext i
    by_cases hi : i ∈ T
    · simp [hi]
    · simp [hi, x.property i hi]
  right_inv y := by funext i; simp [i.property]
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

theorem coordinatePlane_finrank (T : Finset (Fin n)) :
    Module.finrank ℝ (coordinatePlane T) = T.card := by
  simpa using (supportCoordinates T).finrank_eq

/-- Sparse weights may use any subset of at most `s` coordinates. -/
def Sparse (s : ℕ) (x : Vec n) : Prop := (Finset.univ.filter (fun i => x i ≠ 0)).card ≤ s

private abbrev Supports (n s : ℕ) := {T : Finset (Fin n) // T.card ≤ s}

private theorem sparse_iff_union (x : Vec n) : Sparse s x ↔
    InModel (fun T : Supports n s => coordinatePlane T.val) x := by
  classical
  constructor
  · intro h
    refine ⟨⟨Finset.univ.filter (fun i => x i ≠ 0), h⟩, fun i hi => ?_⟩
    simpa using hi
  · rintro ⟨T, hT⟩
    apply le_trans _ T.property
    apply Finset.card_le_card
    intro i hi
    by_contra hn
    exact (Finset.mem_filter.mp hi).2 (hT i hn)

/-- Sharp adaptive recovery for unknown-support `s`-sparse real weights in any dimension `n ≥ s ≥ 2`. -/
theorem sparse_budget_iff (hs : 2 ≤ s) (hn : s ≤ n) :
    (∃ p : Policy n, IdentifiesOn (Sparse s) p k) ↔ s + 1 ≤ k := by
  classical
  have hmodel : Sparse s = (InModel (fun T : Supports n s => coordinatePlane T.val)) :=
    funext fun x => propext (sparse_iff_union x)
  rw [hmodel]
  apply union_budget_iff _ (fun T => (coordinatePlane_finrank _).trans_le T.property) _ hs
  obtain ⟨T, _, hT⟩ := Finset.exists_subset_card_eq (s := (Finset.univ : Finset (Fin n)))
    (n := s) (by simpa using hn)
  exact ⟨⟨T, hT.le⟩, (coordinatePlane_finrank T).trans hT⟩

/-- The sparse budget identifies the tied GLU's effective matrix from its actual forward reads. -/
theorem sparse_glu_budget_iff (hs : 2 ≤ s) (hn : s ≤ n) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) :
    (∃ p : Policy n, ∀ w, Sparse s w → ∀ v, Sparse s v →
      gluHistory p ψ w k = gluHistory p ψ v k → vecMulVec w w = vecMulVec v v) ↔ s + 1 ≤ k := by
  simpa only [gluHistory_eq_history _ hψ, rank_one_eq_iff_sign, IdentifiesOn] using
    (sparse_budget_iff (k := k) hs hn)

private theorem no_zero_reads {M : Vec n → Prop} (h0 : M 0) {x : Vec n}
    (hx : M x) (hn : x ≠ 0) (p : Policy n) : ¬ IdentifiesOn M p 0 := by
  intro h
  rcases h x hx 0 h0 rfl with h | h
  · exact hn h
  · exact hn (by simpa using h)

/-- A known one-dimensional subspace needs exactly one query. -/
theorem known_line_budget_iff (U : Submodule ℝ (Vec n)) (hd : Module.finrank ℝ U = 1) :
    (∃ p, IdentifiesOn (fun x => x ∈ U) p k) ↔ 1 ≤ k := by
  constructor
  · rintro ⟨p, hp⟩
    by_contra! h
    have : k = 0 := by omega
    subst k
    let e := coordinates U hd
    let u := (e (1 : Vec 1)).val
    have hu : u ≠ 0 := by
      intro hz
      have he : e (1 : Vec 1) = e 0 := by rw [map_zero]; exact Subtype.ext hz
      have hh := congrFun (e.injective he) 0
      norm_num at hh
    exact no_zero_reads U.zero_mem (e 1).property hu p hp
  · intro hk
    obtain ⟨a, _, hinj⟩ := simultaneous_reads (fun _ : Fin 1 => U) (fun _ => hd.le)
    let p : Policy n := fun _ _ => a 0
    refine ⟨p, fun x hx y hy hh => ?_⟩
    have h := congrFun (history_prefix p x y hk hh) (Fin.last 0)
    simp only [history, Fin.snoc_last, p] at h
    rcases sq_eq_sq_iff_eq_or_eq_neg.mp h with h | h
    · left
      apply sub_eq_zero.mp
      apply hinj 0 _ (U.sub_mem hx hy)
      intro i
      simp only [Subsingleton.elim i 0, dotProduct_sub, h, sub_self]
    · right
      apply eq_neg_of_add_eq_zero_left
      apply hinj 0 _ (U.add_mem hx hy)
      intro i
      simp only [Subsingleton.elim i 0, dotProduct_add, h, neg_add_cancel]

/-- Distinct lines admit signals with every common positive reading whenever the
first probe is nonzero on both. A blind line already collides with the zero signal. -/
private theorem two_directions_lower (U V : Submodule ℝ (Vec n)) (u v : Vec n)
    (hu : u ∈ U) (huV : u ∉ V) (hv : v ∈ V) (hnv : v ≠ 0)
    {M : Vec n → Prop} (hU : ∀ x ∈ U, M x) (hV : ∀ x ∈ V, M x) (p : Policy n) :
    ¬ IdentifiesOn M p 1 := by
  let a := p 0 Fin.elim0
  let b := dotProduct a u
  let c := dotProduct a v
  have eqh (x y : Vec n) (he : (dotProduct a x) ^ 2 = (dotProduct a y) ^ 2) :
      history p x 1 = history p y 1 := by
    change Fin.snoc (α := fun _ : Fin 1 => ℝ) Fin.elim0 ((dotProduct a x) ^ 2) =
      Fin.snoc (α := fun _ : Fin 1 => ℝ) Fin.elim0 ((dotProduct a y) ^ 2)
    rw [he]
  intro success
  by_cases hb : b = 0
  · have hh := success u (hU _ hu) 0 (hV _ V.zero_mem)
      (eqh _ _ (by change b ^ 2 = _; simp [hb]))
    have h0 : u = 0 := by rcases hh with h | h <;> simpa using h
    exact huV (h0 ▸ V.zero_mem)
  by_cases hc : c = 0
  · have hh := success v (hV _ hv) 0 (hV _ V.zero_mem)
      (eqh _ _ (by change c ^ 2 = _; simp [hc]))
    exact hnv (by rcases hh with h | h <;> simpa using h)
  have hh := success (c • u) (hU _ (U.smul_mem c hu)) (b • v) (hV _ (V.smul_mem b hv))
    (eqh _ _ (by simp only [dotProduct_smul, smul_eq_mul]; change (c * b) ^ 2 = (b * c) ^ 2; ring))
  have hmem : c • u ∈ V := by
    rcases hh with h | h
    · rw [h]; exact V.smul_mem _ hv
    · rw [h]; exact V.neg_mem (V.smul_mem _ hv)
  exact huV (by simpa [smul_smul, hc] using V.smul_mem c⁻¹ hmem)

/-- A finite union of lines containing two distinct lines needs exactly two queries. -/
theorem multiple_lines_budget_iff (V : ι → Submodule ℝ (Vec n))
    (hd : ∀ j, Module.finrank ℝ (V j) ≤ 1) {i j : ι}
    (hi : Module.finrank ℝ (V i) = 1) (hj : Module.finrank ℝ (V j) = 1) (hij : V i ≠ V j) :
    (∃ p, IdentifiesOn (InModel V) p k) ↔ 2 ≤ k := by
  constructor
  · rintro ⟨p, hp⟩
    by_contra! hk
    have hle : ¬ V i ≤ V j := fun h => hij (Submodule.eq_of_le_of_finrank_eq h (hi.trans hj.symm))
    obtain ⟨u, hu, hun⟩ := Set.not_subset.mp hle
    have hex : ∃ v ∈ V j, v ≠ (0 : Vec n) := by
      by_contra! hh
      have hb : V j = ⊥ := eq_bot_iff.mpr fun x hx => (Submodule.mem_bot ℝ).mpr (hh x hx)
      rw [hb, finrank_bot] at hj; omega
    obtain ⟨v, hv, hvn⟩ := hex
    exact two_directions_lower (V i) (V j) u v hu hun hv hvn (fun _ h => ⟨i, h⟩)
      (fun _ h => ⟨j, h⟩) p (fun x hx y hy h => hp x hx y hy (history_prefix p x y (by omega) h))
  · intro hk
    obtain ⟨p, _, hp⟩ := union_upper V hd
    exact ⟨p, fun x hx y hy h => hp x hx y hy (history_prefix p x y hk h)⟩

omit [Fintype ι] in
/-- A union consisting entirely of zero subspaces admits the zero-query policy. -/
theorem zero_union (V : ι → Submodule ℝ (Vec n)) (hd : ∀ j, Module.finrank ℝ (V j) = 0)
    (p : Policy n) : IdentifiesOn (InModel V) p 0 := by
  rintro x ⟨i, hi⟩ y ⟨j, hj⟩ _
  rw [Submodule.finrank_eq_zero.mp (hd i)] at hi
  rw [Submodule.finrank_eq_zero.mp (hd j)] at hj
  exact Or.inl (((Submodule.mem_bot ℝ).mp hi).trans ((Submodule.mem_bot ℝ).mp hj).symm)

/-- Unknown one-sparse support has sharp budget two as soon as there are two coordinates. -/
theorem one_sparse_budget_iff (hn : 2 ≤ n) :
    (∃ p : Policy n, IdentifiesOn (Sparse 1) p k) ↔ 2 ≤ k := by
  classical
  let i : Fin n := ⟨0, by omega⟩
  let j : Fin n := ⟨1, by omega⟩
  have hij : i ≠ j := by intro h; have hh := congrArg Fin.val h; norm_num [i, j] at hh
  let I : Supports n 1 := ⟨{i}, by simp⟩
  let J : Supports n 1 := ⟨{j}, by simp⟩
  let V := fun T : Supports n 1 => coordinatePlane T.val
  have hdiff : V I ≠ V J := by
    intro heq
    let w : Vec n := Pi.single i 1
    have hw : w ∈ V I := by
      intro t ht
      have hti : t ≠ i := by simpa [I] using ht
      simp [w, hti]
    rw [heq] at hw
    have hh := hw i (by simpa [J] using hij)
    simp [w] at hh
  have hmodel : Sparse 1 = InModel V := funext fun x => propext (sparse_iff_union x)
  rw [hmodel]
  apply multiple_lines_budget_iff V (fun T => (coordinatePlane_finrank _).trans_le T.property)
    (i := I) (j := J) _ _ hdiff
  · simp [V, I, coordinatePlane_finrank]
  · simp [V, J, coordinatePlane_finrank]

end SubspaceAdaptivePhase

/-! ## Section 4: Stable Adaptive Phase Retrieval with a Finite Menu & Noise Floors -/

section RobustSubspacePhase

variable {n s : ℕ} {ι : Type*} [Fintype ι]

private theorem positive_floor {α : Type*} (F : Finset α) (f : α → ℝ)
    (hf : ∀ i ∈ F, 0 < f i) : ∃ c > 0, ∀ i ∈ F, c < f i := by
  classical
  by_cases h : F.Nonempty
  · obtain ⟨i, hi, hmin⟩ := F.exists_min_image f h
    exact ⟨f i / 2, half_pos (hf i hi), fun j hj => lt_of_lt_of_le (half_lt_self (hf i hi)) (hmin j hj)⟩
  · exact ⟨1, zero_lt_one, fun i hi => False.elim (h ⟨i, hi⟩)⟩

/-- For every fixed tuple length, a finite unit-bounded menu contains a probe
with a uniform positive angular margin against every nonzero member of any tuple. -/
theorem uniform_menu (hn : 0 < n) (κ : Type*) [Fintype κ] :
    ∃ (F : Finset (Vec n)) (c : ℝ), 0 < c ∧ (∀ a ∈ F, ‖a‖ ≤ 1) ∧
      ∀ z : κ → Vec n, ∃ a ∈ F, ∀ i, c * ‖z i‖ ≤ |dotProduct a (z i)| := by
  classical
  let S := Metric.sphere (0 : Vec n) 1
  let X := κ → S
  have localChoice (x : X) : ∃ (a : Vec n) (d : ℝ),
      ‖a‖ ≤ 1 ∧ 0 < d ∧ ∀ i, d < |dotProduct a (x i).val| := by
    let T := insert 0 (Finset.univ.image (fun i => (x i).val))
    obtain ⟨a, ha, hsep⟩ := finite_sign_separation T
    have hp (i : κ) : 0 < |dotProduct a (x i).val| := by
      apply abs_pos.mpr
      intro h
      have hzero := hsep _ (Finset.mem_insert_of_mem (Finset.mem_image.mpr ⟨i, Finset.mem_univ _, rfl⟩))
        0 (Finset.mem_insert_self _ _) (by simp [h])
      have hnorm : ‖(x i).val‖ = 1 := by simpa only [S, Metric.mem_sphere, dist_zero_right] using (x i).property
      rcases hzero with he | he <;> simp [he] at hnorm
    obtain ⟨d, hd, hsmall⟩ := positive_floor Finset.univ _ (fun i _ => hp i)
    exact ⟨a, d, ha, hd, fun i => hsmall i (Finset.mem_univ _)⟩
  choose probe margin hprobe hpos hsmall using localChoice
  let U (x : X) : Set X := {y | ∀ i, margin x < |dotProduct (probe x) (y i).val|}
  have hopen (x : X) : IsOpen (U x) := by
    change IsOpen {y : X | ∀ i, margin x < |dotProduct (probe x) (y i).val|}
    rw [Set.setOf_forall]
    apply isOpen_iInter_of_finite
    intro i
    apply isOpen_lt continuous_const
    apply Continuous.abs
    exact continuous_const.dotProduct (continuous_subtype_val.comp (continuous_apply i))
  obtain ⟨T, cover⟩ := CompactSpace.elim_nhds_subcover U (fun x => (hopen x).mem_nhds (hsmall x))
  obtain ⟨c, hc, hcsmall⟩ := positive_floor T margin (fun i _ => hpos i)
  refine ⟨T.image probe, c, hc, fun a ha => ?_, fun z => ?_⟩
  · obtain ⟨i, _, rfl⟩ := Finset.mem_image.mp ha
    exact hprobe i
  · let fallback : S := ⟨Pi.single (⟨0, hn⟩ : Fin n) 1, by simp [S, Pi.norm_single]⟩
    let x (i : κ) : S := if h : z i = 0 then fallback else
      ⟨‖z i‖⁻¹ • z i, by simp [S, norm_smul, norm_ne_zero_iff.mpr h]⟩
    have hcov : x ∈ ⋃ t ∈ T, U t := by rw [cover]; trivial
    obtain ⟨t, ht, hx⟩ := Set.mem_iUnion₂.mp hcov
    refine ⟨probe t, Finset.mem_image.mpr ⟨t, ht, rfl⟩, fun i => ?_⟩
    by_cases hz : z i = 0
    · simp [hz]
    · have hh := (hcsmall t ht).trans (hx i)
      have hnorm := norm_pos_iff.mpr hz
      simp only [x, dif_neg hz, dotProduct_smul, smul_eq_mul, inv_mul_eq_div, abs_div, abs_of_pos hnorm] at hh
      exact ((lt_div_iff₀ hnorm).mp hh).le

/-- Worst-case error between two nonnegative amplitudes is bounded by the square root
of their absolute intensity difference, including a negative reported intensity. -/
theorem intensity_sqrt_error (t d ε : ℝ) (hε : 0 ≤ ε) (h : |t ^ 2 - d| ≤ ε) :
    abs (|t| - Real.sqrt d) ≤ Real.sqrt ε := by
  have hδ := Real.sqrt_nonneg d
  have he := Real.sqrt_nonneg ε
  have hesq := Real.sq_sqrt hε
  have hd := (Real.sq_sqrt' : (Real.sqrt d) ^ 2 = max d 0)
  have ha := abs_nonneg t
  have hs : |t| ^ 2 = t ^ 2 := sq_abs t
  have hlo := (abs_le.mp h).1
  have hhi := (abs_le.mp h).2
  apply abs_le.mpr
  rcases le_total 0 d with hd0 | hd0
  · rw [max_eq_left hd0] at hd
    constructor
    · by_contra! hh
      nlinarith [mul_pos (by linarith : 0 < Real.sqrt d - |t| - Real.sqrt ε)
        (by linarith : 0 < Real.sqrt d + |t| + Real.sqrt ε), mul_nonneg ha he]
    · by_contra! hh
      nlinarith [mul_pos (by linarith : 0 < |t| - Real.sqrt d - Real.sqrt ε)
        (by linarith : 0 < |t| + Real.sqrt d + Real.sqrt ε), mul_nonneg hδ he]
  · rw [Real.sqrt_eq_zero_of_nonpos hd0]
    constructor
    · linarith
    · by_contra! hh
      nlinarith [mul_pos (by linarith : 0 < |t| - Real.sqrt ε) (by linarith : 0 < |t| + Real.sqrt ε)]

/-- Distance of real weight vectors modulo a simultaneous sign change. -/
def orbitDist (x y : Vec n) : ℝ := min ‖x - y‖ ‖x + y‖

private theorem orbit_triangle (x y z : Vec n) :
    orbitDist x z ≤ ‖x - y‖ + orbitDist y z := by
  unfold orbitDist
  rcases le_total ‖y - z‖ ‖y + z‖ with h | h
  · rw [min_eq_left h]
    exact (min_le_left _ _).trans (by simpa [sub_add_sub_cancel] using norm_add_le (x - y) (y - z))
  · rw [min_eq_right h]
    exact (min_le_right _ _).trans (by simpa only [show x - y + (y + z) = x + z by abel] using norm_add_le (x - y) (y + z))

private theorem projected_orbits (a x y : Vec n) {c : ℝ} (hc : 0 ≤ c)
    (hsub : c * ‖x - y‖ ≤ |dotProduct a (x - y)|)
    (hadd : c * ‖x + y‖ ≤ |dotProduct a (x + y)|) :
    c * orbitDist x y ≤ abs (|dotProduct a x| - |dotProduct a y|) := by
  rw [dotProduct_sub] at hsub
  rw [dotProduct_add] at hadd
  have hs := (mul_le_mul_of_nonneg_left (min_le_left ‖x - y‖ ‖x + y‖) hc).trans hsub
  have hp := (mul_le_mul_of_nonneg_left (min_le_right ‖x - y‖ ‖x + y‖) hc).trans hadd
  unfold orbitDist
  rcases le_total 0 (dotProduct a x) with hx | hx <;>
    rcases le_total 0 (dotProduct a y) with hy | hy
  · simpa [abs_of_nonneg hx, abs_of_nonneg hy] using hs
  · simpa [abs_of_nonneg hx, abs_of_nonpos hy] using hp
  · rw [abs_of_nonpos hx, abs_of_nonneg hy, ← neg_add', abs_neg]
    exact hp
  · rw [abs_of_nonpos hx, abs_of_nonpos hy, neg_sub_neg, abs_sub_comm]
    exact hs

private def probeRows (a : Fin s → Vec n) : Vec n →ₗ[ℝ] Vec s :=
  LinearMap.pi (fun i => dotProductEquiv ℝ (Fin n) (a i))

/-- A fixed signed read map injective on each plane admits linear extensions of its
inverse, with a uniform operator-norm bound over the finite model family. -/
private theorem inverses (V : ι → Submodule ℝ (Vec n)) (a : Fin s → Vec n)
    (hinj : ∀ j (x : Vec n), x ∈ V j → (∀ i, dotProduct (a i) x = 0) → x = 0) :
    ∃ (g : ι → Vec s →L[ℝ] Vec n) (B : ℝ), 0 ≤ B ∧ (∀ j, ‖g j‖ ≤ B) ∧
      ∀ j (x : Vec n), x ∈ V j → g j (probeRows a x) = x := by
  classical
  let L (j : ι) := (probeRows a).comp (V j).subtype
  have hL (j : ι) : LinearMap.ker (L j) = ⊥ := by
    rw [Submodule.eq_bot_iff]
    intro x hx
    apply Subtype.ext
    exact hinj j x.val x.property (fun i => congrFun (show L j x = 0 from hx) i)
  let g (j : ι) := ((V j).subtype.comp (L j).leftInverse).toContinuousLinearMap
  refine ⟨g, ∑ j, ‖g j‖, Finset.sum_nonneg (fun _ _ => norm_nonneg _),
    fun j => Finset.single_le_sum (fun i _ => norm_nonneg (g i)) (Finset.mem_univ j), ?_⟩
  intro j x hx
  exact congrArg Subtype.val (LinearMap.leftInverse_apply_of_inj (hL j) (⟨x, hx⟩ : V j))

private def signedLift (d : Vec s) (sign : Fin s → Bool) : Vec s := fun i =>
  if sign i then -Real.sqrt (d i) else Real.sqrt (d i)

private theorem signedLift_close (a : Fin s → Vec n) (x : Vec n) (d : Vec s) {ε : ℝ} (hε : 0 ≤ ε)
    (h : ∀ i, |(dotProduct (a i) x) ^ 2 - d i| ≤ ε) :
    ∃ sign, ‖probeRows a x - signedLift d sign‖ ≤ Real.sqrt ε := by
  classical
  refine ⟨fun i => decide (dotProduct (a i) x < 0), (pi_norm_le_iff_of_nonneg (Real.sqrt_nonneg _)).mpr ?_⟩
  intro i
  have he := intensity_sqrt_error _ _ _ hε (h i)
  change |dotProduct (a i) x - (if decide (dotProduct (a i) x < 0) then -Real.sqrt (d i) else Real.sqrt (d i))| ≤ _
  by_cases hi : dotProduct (a i) x < 0
  · simp only [hi, decide_true, if_true, sub_neg_eq_add]
    rwa [abs_of_neg hi, ← neg_add', abs_neg] at he
  · simpa [hi, abs_of_nonneg (le_of_not_gt hi)] using he

private def probeFunctional (a : Vec n) := ((dotProductEquiv ℝ (Fin n)) a).toContinuousLinearMap

private theorem abs_read_lipschitz (a x y : Vec n) :
    abs (|dotProduct a x| - |dotProduct a y|) ≤ ‖probeFunctional a‖ * ‖x - y‖ := by
  apply (abs_abs_sub_abs_le_abs_sub _ _).trans
  rw [← dotProduct_sub]
  exact (probeFunctional a).le_opNorm _

private theorem abs_read_triangle (u v w : ℝ) : |u - w| ≤ |u - v| + |v - w| := by
  simpa only [Real.dist_eq] using dist_triangle u v w

/-- All first-stage and final probes have sup norm at most one. The same deterministic
selector and decoder work for every error level and every amplitude on the model union. -/
theorem stable_union (hn : 0 < n) (V : ι → Submodule ℝ (Vec n))
    (hd : ∀ j, Module.finrank ℝ (V j) ≤ s) :
    ∃ (a : Fin s → Vec n) (F : Finset (Vec n)) (last : Vec s → Vec n)
      (decode : Vec s → ℝ → Vec n) (C : ℝ), 0 < C ∧
      (∀ i, ‖a i‖ ≤ 1) ∧ (∀ b ∈ F, ‖b‖ ≤ 1) ∧ (∀ d, last d ∈ F) ∧
      ∀ j (x : Vec n), x ∈ V j → ∀ (d : Vec s) (r ε : ℝ), 0 ≤ ε →
        (∀ i, |(dotProduct (a i) x) ^ 2 - d i| ≤ ε) →
        |(dotProduct (last d) x) ^ 2 - r| ≤ ε →
        orbitDist x (decode d r) ≤ C * Real.sqrt ε := by
  classical
  cases isEmpty_or_nonempty ι with
  | inl empty =>
    exact ⟨0, {0}, fun _ => 0, fun _ _ => 0, 1, zero_lt_one, by simp, by simp, by simp, fun j => isEmptyElim j⟩
  | inr nonempty =>
    let K := ι × (Fin s → Bool)
    obtain ⟨a, ha, hinj⟩ := simultaneous_reads V hd
    obtain ⟨g, B, hB, hg, hleft⟩ := inverses V a hinj
    let candidates (d : Vec s) (i : K) := g i.1 (signedLift d i.2)
    obtain ⟨F, c, hc, hF, angular⟩ := uniform_menu hn (K × K × Bool)
    let directions (d : Vec s) (q : K × K × Bool) :=
      if q.2.2 then candidates d q.1 + candidates d q.2.1
      else candidates d q.1 - candidates d q.2.1
    choose last hmenu hmargin using fun d => angular (directions d)
    let H := ∑ b ∈ F, ‖probeFunctional b‖
    have hH : 0 ≤ H := Finset.sum_nonneg (fun _ _ => norm_nonneg _)
    have hfun (d : Vec s) : ‖probeFunctional (last d)‖ ≤ H :=
      Finset.single_le_sum (fun (b : Vec n) _ => norm_nonneg (probeFunctional b)) (hmenu d)
    let residual (d : Vec s) (r : ℝ) (i : K) :=
      abs (|dotProduct (last d) (candidates d i)| - Real.sqrt r)
    have best (d : Vec s) (r : ℝ) : ∃ i : K, ∀ j, residual d r i ≤ residual d r j := by
      obtain ⟨i, _, hi⟩ := Finset.univ.exists_min_image (residual d r) Finset.univ_nonempty
      exact ⟨i, fun j => hi j (Finset.mem_univ _)⟩
    choose select hbest using best
    let decode := fun d r => candidates d (select d r)
    let C := B + (2 * (H * B + 1)) / c
    refine ⟨a, F, last, decode, C, by dsimp [C]; positivity, ha, hF, hmenu, ?_⟩
    intro j x hx d r ε he hprefix hfinal
    obtain ⟨sign, hsg⟩ := signedLift_close a x d he hprefix
    let i : K := (j, sign)
    let y := candidates d i
    let z := decode d r
    let E := Real.sqrt ε
    have hE : 0 ≤ E := Real.sqrt_nonneg _
    have hxy : ‖x - y‖ ≤ B * E := by
      calc
        ‖x - y‖ = ‖g j (probeRows a x - signedLift d sign)‖ := by rw [map_sub, hleft j x hx]
        _ ≤ ‖g j‖ * ‖probeRows a x - signedLift d sign‖ := (g j).le_opNorm _
        _ ≤ B * E := mul_le_mul (hg j) hsg (norm_nonneg _) hB
    have hmxy := (abs_read_lipschitz (last d) y x).trans
      (mul_le_mul (hfun d) ((norm_sub_rev y x) ▸ hxy) (norm_nonneg _) hH)
    have hexact := intensity_sqrt_error _ _ _ he hfinal
    have herr : residual d r i ≤ (H * B + 1) * E := by
      have htr := abs_read_triangle |dotProduct (last d) y| |dotProduct (last d) x| (Real.sqrt r)
      change abs (|dotProduct (last d) y| - Real.sqrt r) ≤ _
      linarith [show abs (|dotProduct (last d) x| - Real.sqrt r) ≤ E from hexact,
        show abs (|dotProduct (last d) y| - |dotProduct (last d) x|) ≤ (H * B) * E from
          hmxy.trans_eq (mul_assoc H B E).symm]
    have hresz := (hbest d r i).trans herr
    have hgap : abs (|dotProduct (last d) y| - |dotProduct (last d) z|) ≤ 2 * (H * B + 1) * E := by
      have htr := abs_read_triangle |dotProduct (last d) y| (Real.sqrt r) |dotProduct (last d) z|
      rw [abs_sub_comm (Real.sqrt r)] at htr
      change abs (|dotProduct (last d) z| - Real.sqrt r) ≤ _ at hresz
      change abs (|dotProduct (last d) y| - Real.sqrt r) ≤ _ at herr
      linarith
    have horiz := projected_orbits (last d) y z hc.le
      (hmargin d (i, select d r, false)) (hmargin d (i, select d r, true))
    have hδ : orbitDist y z ≤ 2 * (H * B + 1) * E / c := (le_div_iff₀ hc).mpr
      (by rw [mul_comm]; exact horiz.trans hgap)
    calc orbitDist x z ≤ ‖x - y‖ + orbitDist y z := orbit_triangle x y z
         _ ≤ B * E + 2 * (H * B + 1) * E / c := add_le_add hxy hδ
         _ = C * E := by dsimp [C]; ring

/-- The stable two-stage observations can be supplied by actual tied real GLU evaluations. -/
theorem stable_tied_glu (hn : 0 < n) (V : ι → Submodule ℝ (Vec n))
    (hd : ∀ j, Module.finrank ℝ (V j) ≤ s) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) :
    ∃ (a : Fin s → Vec n) (F : Finset (Vec n)) (last : Vec s → Vec n)
      (decode : Vec s → ℝ → Vec n) (C : ℝ), 0 < C ∧
      (∀ i, ‖a i‖ ≤ 1) ∧ (∀ b ∈ F, ‖b‖ ≤ 1) ∧ (∀ d, last d ∈ F) ∧
      ∀ j (x : Vec n), x ∈ V j → ∀ (d : Vec s) (r ε : ℝ), 0 ≤ ε →
        (∀ i, |tiedRead ψ x (a i) - d i| ≤ ε) → |tiedRead ψ x (last d) - r| ≤ ε →
        orbitDist x (decode d r) ≤ C * Real.sqrt ε := by
  simpa only [tied_read_eq_square hψ] using stable_union hn V hd

/-- Transcript compatibility under adversarial additive intensity error at every round. -/
def Compatible {k : ℕ} (p : Policy n) (x : Vec n) (h : Fin k → ℝ) (ε : ℝ) : Prop :=
  ∀ i : Fin k, |(dotProduct (p i.val (fun j => h ⟨j.val, lt_trans j.isLt i.isLt⟩)) x) ^ 2 - h i| ≤ ε

/-- Any bounded adaptive protocol, with any number of calls, admits indistinguishable
zero and coordinate-axis signals at error `t²`. One estimate incurs sign-orbit error `≥ t / 2`. -/
theorem bounded_policy_noise_floor {k : ℕ} (p : Policy n) (hp : ∀ k h, ‖p k h‖ ≤ 1)
    (i : Fin n) (t : ℝ) (ht : 0 ≤ t) (estimate : (Fin k → ℝ) → Vec n) :
    let x := Pi.single i t
    Compatible p 0 (0 : Fin k → ℝ) (t ^ 2) ∧ Compatible p x (0 : Fin k → ℝ) (t ^ 2) ∧
      t / 2 ≤ max (orbitDist 0 (estimate 0)) (orbitDist x (estimate 0)) := by
  let x : Vec n := Pi.single i t
  have hnorm : ‖x‖ = t := by simp [x, Pi.norm_single, Real.norm_eq_abs, abs_of_nonneg ht]
  refine ⟨fun j => by simpa using sq_nonneg t, fun j => ?_, ?_⟩
  · let a := p j.val (fun _ => 0)
    have ha : |a i| ≤ 1 := (pi_norm_le_iff_of_nonneg zero_le_one).mp (hp _ _) i
    change |(dotProduct a (Pi.single i t)) ^ 2 - 0| ≤ t ^ 2
    rw [dotProduct_single, sub_zero, abs_of_nonneg (sq_nonneg _), mul_pow]
    have hsq : (a i) ^ 2 ≤ 1 := (sq_le_one_iff_abs_le_one _).mpr ha
    simpa only [one_mul] using mul_le_mul_of_nonneg_right hsq (sq_nonneg t)
  · let z := estimate 0
    have h1 := norm_sub_norm_le x z
    have h2 := norm_sub_norm_le x (-z)
    rw [norm_neg, sub_neg_eq_add] at h2
    have hdist : t - ‖z‖ ≤ orbitDist x z := le_min (hnorm ▸ h1) (hnorm ▸ h2)
    have hz : orbitDist (0 : Vec n) z = ‖z‖ := by simp [orbitDist]
    change t / 2 ≤ max (orbitDist 0 z) (orbitDist x z)
    rw [hz]
    exact le_max_iff.mpr (by by_cases hl : t / 2 ≤ ‖z‖; exact Or.inl hl; exact Or.inr (by linarith))

/-- On any direction `u`, errors `t² ‖u‖₁²` conceal `t · u` on the all-zero path of every
unit-bounded deterministic policy. This applies to each nonzero plane in a model union. -/
theorem direction_noise_floor {k : ℕ} (p : Policy n) (hp : ∀ k h, ‖p k h‖ ≤ 1)
    (u : Vec n) (t : ℝ) (ht : 0 ≤ t) (estimate : (Fin k → ℝ) → Vec n) :
    let ε := (t * ∑ i, |u i|) ^ 2
    Compatible p 0 (0 : Fin k → ℝ) ε ∧ Compatible p (t • u) (0 : Fin k → ℝ) ε ∧
      t * ‖u‖ / 2 ≤ max (orbitDist 0 (estimate 0)) (orbitDist (t • u) (estimate 0)) := by
  let S := ∑ i, |u i|
  let x := t • u
  have hS : 0 ≤ S := Finset.sum_nonneg (fun i _ => abs_nonneg _)
  have hnorm : ‖x‖ = t * ‖u‖ := by simp [x, norm_smul, abs_of_nonneg ht]
  refine ⟨fun j => by simpa only [dotProduct_zero, Pi.zero_apply, sub_zero, zero_pow (by decide : 2 ≠ 0), abs_zero] using sq_nonneg (t * S), fun j => ?_, ?_⟩
  · let a := p j.val (fun _ => 0)
    have ha : ∀ i, |a i| ≤ 1 := (pi_norm_le_iff_of_nonneg zero_le_one).mp (hp _ _)
    have bound : |dotProduct a u| ≤ S := by
      apply (Finset.abs_sum_le_sum_abs _ _).trans
      apply Finset.sum_le_sum
      intro i _
      rw [abs_mul]
      exact mul_le_of_le_one_left (abs_nonneg _) (ha i)
    change |(dotProduct a (t • u)) ^ 2 - 0| ≤ (t * S) ^ 2
    rw [dotProduct_smul, smul_eq_mul, sub_zero, abs_of_nonneg (sq_nonneg _), sq_le_sq,
      abs_mul, abs_mul, abs_of_nonneg ht, abs_of_nonneg hS]
    exact mul_le_mul_of_nonneg_left bound ht
  · let z := estimate 0
    have h1 := norm_sub_norm_le x z
    have h2 := norm_sub_norm_le x (-z)
    rw [norm_neg, sub_neg_eq_add] at h2
    have hdist : t * ‖u‖ - ‖z‖ ≤ orbitDist x z := le_min (hnorm ▸ h1) (hnorm ▸ h2)
    have hz : orbitDist (0 : Vec n) z = ‖z‖ := by simp [orbitDist]
    change t * ‖u‖ / 2 ≤ max (orbitDist 0 z) (orbitDist x z)
    rw [hz]
    exact le_max_iff.mpr (by by_cases hl : t * ‖u‖ / 2 ≤ ‖z‖; exact Or.inl hl; exact Or.inr (by linarith))

end RobustSubspacePhase

/-! ## Section 5: Bilinear–Grassmann Sylvester Bridge & Trace–Frobenius Indefiniteness Certificate -/

section BilinearGrassmannIdentity

/-- Exact Bilinear–Grassmann Operator Identity: `bilinearMatrix Wg Wu Wd v` is identically the
signed sum of symmetric outer-product sensitivity operators `symmOuterGrad (Wg i) (Wu i)`
weighted by `c_i = (vᵀ W_d)_i`. -/
theorem bilinearMatrix_eq_sum_symmOuterGrad {m n p : ℕ}
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ) :
    bilinearMatrix Wg Wu Wd v =
      ∑ i : Fin m, (∑ r : Fin p, v r * Wd r i) • symmOuterGrad (Wg i) (Wu i) := by
  ext a b
  simp only [bilinearMatrix, Matrix.of_apply, Matrix.sum_apply, Matrix.smul_apply,
    symmOuterGrad, smul_eq_mul, Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ => by ring

/-- Exact trace of a single symmetric outer-product sensitivity operator:
`tr(symmOuterGrad u v) = u ⬝ᵥ v`. -/
theorem symmOuterGrad_trace {n : Type*} [Fintype n] [DecidableEq n] (u v : n → ℝ) :
    (symmOuterGrad u v).trace = u ⬝ᵥ v := by
  simp only [Matrix.trace, Matrix.diag, symmOuterGrad, Matrix.smul_apply, Matrix.of_apply,
    smul_eq_mul, dotProduct]
  refine Finset.sum_congr rfl fun i _ => by ring

/-- Exact Bilinear Matrix Trace Identity: `tr(H_v) = ∑_i (vᵀ W_d)_i ⟨w_i, u_i⟩`. -/
theorem bilinearMatrix_trace {m n p : ℕ}
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ) :
    (bilinearMatrix Wg Wu Wd v).trace =
      ∑ i : Fin m, (∑ r : Fin p, v r * Wd r i) * (Wg i ⬝ᵥ Wu i) := by
  rw [bilinearMatrix_eq_sum_symmOuterGrad, Matrix.trace_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Matrix.trace_smul, smul_eq_mul, symmOuterGrad_trace]

/-- Positive rank-1 polarization factor for an arbitrary-sign weight `c : ℝ`.
Flipping the sign of `c` swaps `u + v` and `u - v`. -/
def signedPosFactor {n : Type*} (u v : n → ℝ) (c : ℝ) : n → ℝ :=
  fun k => (Real.sqrt |c| / 2) * (if 0 ≤ c then u k + v k else u k - v k)

/-- Negative rank-1 polarization factor for an arbitrary-sign weight `c : ℝ`. -/
def signedNegFactor {n : Type*} (u v : n → ℝ) (c : ℝ) : n → ℝ :=
  fun k => (Real.sqrt |c| / 2) * (if 0 ≤ c then u k - v k else u k + v k)

/-- Arbitrary-sign polarization decomposition of symmetric outer-product sums:
expresses `∑ i, c_i • symmOuterGrad (u_i) (v_i)` as a difference of two rank-`≤ |ι|` PSD sums. -/
theorem symmOuterGrad_signed_polarization_decomp {ι n : Type*} [Fintype ι] [Fintype n]
    (u v : ι → n → ℝ) (c : ι → ℝ) :
    (∑ i : ι, c i • symmOuterGrad (u i) (v i)) =
      (∑ i : ι, Matrix.vecMulVec (signedPosFactor (u i) (v i) (c i))
        (signedPosFactor (u i) (v i) (c i))) -
      (∑ i : ι, Matrix.vecMulVec (signedNegFactor (u i) (v i) (c i))
        (signedNegFactor (u i) (v i) (c i))) := by
  ext a b
  simp only [Matrix.sub_apply, Matrix.sum_apply, Matrix.smul_apply, smul_eq_mul,
    symmOuterGrad, Matrix.of_apply, Matrix.vecMulVec_apply, signedPosFactor, signedNegFactor]
  rw [← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  have hsq : Real.sqrt |c i| * Real.sqrt |c i| = |c i| := Real.mul_self_sqrt (abs_nonneg (c i))
  split_ifs with hci
  · have habs : |c i| = c i := abs_of_nonneg hci
    calc
      c i * (1 / 2 * (u i a * v i b + v i a * u i b))
        = (Real.sqrt |c i| * Real.sqrt |c i|) * (1 / 2 * (u i a * v i b + v i a * u i b)) := by
            rw [hsq, habs]
      _ = (Real.sqrt |c i| / 2 * (u i a + v i a)) * (Real.sqrt |c i| / 2 * (u i b + v i b)) -
          (Real.sqrt |c i| / 2 * (u i a - v i a)) * (Real.sqrt |c i| / 2 * (u i b - v i b)) := by
            ring
  · have habs : |c i| = -c i := abs_of_neg (not_le.mp hci)
    calc
      c i * (1 / 2 * (u i a * v i b + v i a * u i b))
        = -(Real.sqrt |c i| * Real.sqrt |c i|) * (1 / 2 * (u i a * v i b + v i a * u i b)) := by
            rw [hsq, habs, neg_neg]
      _ = (Real.sqrt |c i| / 2 * (u i a - v i a)) * (Real.sqrt |c i| / 2 * (u i b - v i b)) -
          (Real.sqrt |c i| / 2 * (u i a + v i a)) * (Real.sqrt |c i| / 2 * (u i b + v i b)) := by
            ring

/-- Arbitrary-sign polarization decomposition of `bilinearMatrix`:
every `m`-neuron bilinear interaction matrix is a difference of two rank-`≤ m` PSD Gram sums. -/
theorem bilinearMatrix_signed_polarization_decomp {m n p : ℕ}
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ) :
    bilinearMatrix Wg Wu Wd v =
      (∑ i : Fin m, Matrix.vecMulVec
        (signedPosFactor (Wg i) (Wu i) (∑ r : Fin p, v r * Wd r i))
        (signedPosFactor (Wg i) (Wu i) (∑ r : Fin p, v r * Wd r i))) -
      (∑ i : Fin m, Matrix.vecMulVec
        (signedNegFactor (Wg i) (Wu i) (∑ r : Fin p, v r * Wd r i))
        (signedNegFactor (Wg i) (Wu i) (∑ r : Fin p, v r * Wd r i))) := by
  rw [bilinearMatrix_eq_sum_symmOuterGrad]
  exact symmOuterGrad_signed_polarization_decomp (fun i => Wg i) (fun i => Wu i)
    (fun i => ∑ r : Fin p, v r * Wd r i)

private lemma dotProduct_vecMulVec_mulVec {n : Type*} [Fintype n] (a x : n → ℝ) :
    x ⬝ᵥ (Matrix.vecMulVec a a).mulVec x = (a ⬝ᵥ x) ^ 2 := by
  simp only [dotProduct, Matrix.mulVec, Matrix.vecMulVec_apply, sq]
  rw [Finset.sum_mul]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [Finset.mul_sum, Finset.mul_sum]
  refine Finset.sum_congr rfl fun k _ => by ring

private lemma dotProduct_sum_mulVec {ι n : Type*} [Fintype n]
    (s : Finset ι) (f : ι → Matrix n n ℝ) (x : n → ℝ) :
    x ⬝ᵥ (∑ i ∈ s, f i).mulVec x = ∑ i ∈ s, x ⬝ᵥ (f i).mulVec x := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert a s ha ih =>
    rw [Finset.sum_insert ha, Finset.sum_insert ha, Matrix.add_mulVec, dotProduct_add, ih]

/-- Exact signed quadratic form of `∑ i, c i • symmOuterGrad (u i) (v i)`. -/
theorem symmOuterGrad_signed_quadForm {ι n : Type*} [Fintype ι] [Fintype n]
    (u v : ι → n → ℝ) (c : ι → ℝ) (x : n → ℝ) :
    x ⬝ᵥ (∑ i : ι, c i • symmOuterGrad (u i) (v i)).mulVec x =
      (∑ i : ι, (signedPosFactor (u i) (v i) (c i) ⬝ᵥ x) ^ 2) -
      (∑ i : ι, (signedNegFactor (u i) (v i) (c i) ⬝ᵥ x) ^ 2) := by
  rw [symmOuterGrad_signed_polarization_decomp, Matrix.sub_mulVec, dotProduct_sub,
    dotProduct_sum_mulVec, dotProduct_sum_mulVec]
  congr 1 <;> exact Finset.sum_congr rfl fun i _ => dotProduct_vecMulVec_mulVec _ x

/-- Matrix-level arbitrary-sign Sylvester positive inertia cap:
any subspace `V ⊆ ℝⁿ` on which `∑ i : ι, c i • symmOuterGrad (u i) (v i)` is strictly positive
definite satisfies `finrank ℝ V ≤ Fintype.card ι`. -/
theorem symmOuterGrad_signed_posSubspace_finrank_le {ι n : Type*} [Fintype ι] [Fintype n]
    (u v : ι → n → ℝ) (c : ι → ℝ) (V : Submodule ℝ (n → ℝ))
    (hpos : ∀ x ∈ V, x ≠ 0 → 0 < x ⬝ᵥ (∑ i : ι, c i • symmOuterGrad (u i) (v i)).mulVec x) :
    Module.finrank ℝ V ≤ Fintype.card ι := by
  let L : V →ₗ[ℝ] (ι → ℝ) :=
    { toFun := fun x i => signedPosFactor (u i) (v i) (c i) ⬝ᵥ x.1
      map_add' := fun x y => by ext i; exact dotProduct_add _ x.1 y.1
      map_smul' := fun r x => by ext i; exact dotProduct_smul r _ x.1 }
  have hinj : Function.Injective L := by
    rw [injective_iff_map_eq_zero]
    intro x hx
    by_contra hxne
    have hq := symmOuterGrad_signed_quadForm u v c x.1
    have hp0 : (∑ i : ι, (signedPosFactor (u i) (v i) (c i) ⬝ᵥ x.1) ^ 2) = 0 :=
      Finset.sum_eq_zero fun i _ => by
        have hxi : signedPosFactor (u i) (v i) (c i) ⬝ᵥ x.1 = 0 := congr_fun hx i
        rw [hxi]; norm_num
    have hnn : 0 ≤ ∑ i : ι, (signedNegFactor (u i) (v i) (c i) ⬝ᵥ x.1) ^ 2 :=
      Finset.sum_nonneg fun _ _ => sq_nonneg _
    have hlt := hpos x.1 x.2 (fun h => hxne (Subtype.ext h))
    linarith
  simpa [Module.finrank_fintype_fun_eq_card] using LinearMap.finrank_le_finrank_of_injective hinj

/-- Matrix-level arbitrary-sign Sylvester negative inertia cap:
any subspace `V ⊆ ℝⁿ` on which `∑ i : ι, c i • symmOuterGrad (u i) (v i)` is strictly negative
definite satisfies `finrank ℝ V ≤ Fintype.card ι`. -/
theorem symmOuterGrad_signed_negSubspace_finrank_le {ι n : Type*} [Fintype ι] [Fintype n]
    (u v : ι → n → ℝ) (c : ι → ℝ) (V : Submodule ℝ (n → ℝ))
    (hneg : ∀ x ∈ V, x ≠ 0 → x ⬝ᵥ (∑ i : ι, c i • symmOuterGrad (u i) (v i)).mulVec x < 0) :
    Module.finrank ℝ V ≤ Fintype.card ι := by
  let L : V →ₗ[ℝ] (ι → ℝ) :=
    { toFun := fun x i => signedNegFactor (u i) (v i) (c i) ⬝ᵥ x.1
      map_add' := fun x y => by ext i; exact dotProduct_add _ x.1 y.1
      map_smul' := fun r x => by ext i; exact dotProduct_smul r _ x.1 }
  have hinj : Function.Injective L := by
    rw [injective_iff_map_eq_zero]
    intro x hx
    by_contra hxne
    have hq := symmOuterGrad_signed_quadForm u v c x.1
    have hn0 : (∑ i : ι, (signedNegFactor (u i) (v i) (c i) ⬝ᵥ x.1) ^ 2) = 0 :=
      Finset.sum_eq_zero fun i _ => by
        have hxi : signedNegFactor (u i) (v i) (c i) ⬝ᵥ x.1 = 0 := congr_fun hx i
        rw [hxi]; norm_num
    have hnn : 0 ≤ ∑ i : ι, (signedPosFactor (u i) (v i) (c i) ⬝ᵥ x.1) ^ 2 :=
      Finset.sum_nonneg fun _ _ => sq_nonneg _
    have hlt := hneg x.1 x.2 (fun h => hxne (Subtype.ext h))
    linarith
  simpa [Module.finrank_fintype_fun_eq_card] using LinearMap.finrank_le_finrank_of_injective hinj

end BilinearGrassmannIdentity

section ArbitrarySignSylvesterInertia

variable {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Positive rank-1 polarization bisector in any real inner-product space `E` for arbitrary weight
sign `c : ℝ`. -/
def bilinearPosBisector (w u : E) (c : ℝ) : E :=
  (Real.sqrt |c| / 2) • (if 0 ≤ c then w + u else w - u)

/-- Negative rank-1 polarization bisector in any real inner-product space `E` for arbitrary weight
sign `c : ℝ`. -/
def bilinearNegBisector (w u : E) (c : ℝ) : E :=
  (Real.sqrt |c| / 2) • (if 0 ≤ c then w - u else w + u)

/-- Exact arbitrary-sign polarization of the `bilinearOp` quadratic form:
for any finite set `s` of neurons with arbitrary readout weights `c_j = ⟨v, d_j⟩ ∈ ℝ`,
`⟨x, H_v x⟩ = ∑_{j ∈ s} ⟨p_j, x⟩² - ∑_{j ∈ s} ⟨q_j, x⟩²`. -/
theorem bilinearOp_signed_polarization_quad (s : Finset J) (w u d : J → E) (v x : E) :
    inner ℝ x (bilinearOp s w u d v x) =
      (∑ j ∈ s, (inner ℝ (bilinearPosBisector (w j) (u j) (inner ℝ v (d j))) x) ^ 2) -
      (∑ j ∈ s, (inner ℝ (bilinearNegBisector (w j) (u j) (inner ℝ v (d j))) x) ^ 2) := by
  rw [bilinearOp_apply, inner_sum, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun j _ => ?_
  set c := inner ℝ v (d j)
  have hsq : Real.sqrt |c| * Real.sqrt |c| = |c| := Real.mul_self_sqrt (abs_nonneg c)
  have hlhs : inner ℝ x ((c / 2) • (inner ℝ (w j) x • u j + inner ℝ (u j) x • w j)) =
      c * (inner ℝ (w j) x * inner ℝ (u j) x) := by
    rw [real_inner_smul_right, inner_add_right, real_inner_smul_right, real_inner_smul_right,
      real_inner_comm x (u j), real_inner_comm x (w j)]
    ring
  rw [hlhs]
  unfold bilinearPosBisector bilinearNegBisector
  split_ifs with hc
  · have habs : |c| = c := abs_of_nonneg hc
    rw [real_inner_smul_left, real_inner_smul_left, inner_add_left, inner_sub_left]
    calc
      c * (inner ℝ (w j) x * inner ℝ (u j) x)
        = (Real.sqrt |c| * Real.sqrt |c|) * (inner ℝ (w j) x * inner ℝ (u j) x) := by
            rw [hsq, habs]
      _ = (Real.sqrt |c| / 2 * (inner ℝ (w j) x + inner ℝ (u j) x)) ^ 2 -
          (Real.sqrt |c| / 2 * (inner ℝ (w j) x - inner ℝ (u j) x)) ^ 2 := by ring
  · have habs : |c| = -c := abs_of_neg (not_le.mp hc)
    rw [real_inner_smul_left, real_inner_smul_left, inner_add_left, inner_sub_left]
    calc
      c * (inner ℝ (w j) x * inner ℝ (u j) x)
        = -(Real.sqrt |c| * Real.sqrt |c|) * (inner ℝ (w j) x * inner ℝ (u j) x) := by
            rw [hsq, habs, neg_neg]
      _ = (Real.sqrt |c| / 2 * (inner ℝ (w j) x - inner ℝ (u j) x)) ^ 2 -
          (Real.sqrt |c| / 2 * (inner ℝ (w j) x + inner ℝ (u j) x)) ^ 2 := by ring

/-- Arbitrary-sign `m`-neuron Sylvester positive inertia bound without pairwise orthogonality:
every `m`-neuron bilinear operator obeys `finrank ℝ V_+ ≤ m` on any strictly positive-definite
subspace `V_+`. -/
theorem bilinearOp_posDef_finrank_le (s : Finset J) (w u d : J → E) (v : E)
    (V : Submodule ℝ E) [FiniteDimensional ℝ V]
    (hpos : IsPosDefOn (bilinearOp s w u d v) V) :
    Module.finrank ℝ V ≤ s.card := by
  let L : V →ₗ[ℝ] (s → ℝ) :=
    { toFun := fun x j => inner ℝ (bilinearPosBisector (w j.1) (u j.1) (inner ℝ v (d j.1))) x.1
      map_add' := fun x y => by ext j; exact inner_add_right _ x.1 y.1
      map_smul' := fun r x => by ext j; exact real_inner_smul_right _ x.1 r }
  have hinj : Function.Injective L := by
    rw [injective_iff_map_eq_zero]
    intro x hx
    by_contra hxne
    have hq := bilinearOp_signed_polarization_quad s w u d v x.1
    have hp0 : (∑ j ∈ s, (inner ℝ (bilinearPosBisector (w j) (u j) (inner ℝ v (d j))) x.1) ^ 2) = 0 :=
      Finset.sum_eq_zero fun j hj => by
        have hxj : inner ℝ (bilinearPosBisector (w j) (u j) (inner ℝ v (d j))) x.1 = 0 :=
          congr_fun hx ⟨j, hj⟩
        rw [hxj]; norm_num
    have hnn : 0 ≤ ∑ j ∈ s, (inner ℝ (bilinearNegBisector (w j) (u j) (inner ℝ v (d j))) x.1) ^ 2 :=
      Finset.sum_nonneg fun _ _ => sq_nonneg _
    have hlt := hpos x.1 x.2 (fun h => hxne (Subtype.ext h))
    linarith
  simpa [Module.finrank_fintype_fun_eq_card, Fintype.card_coe] using
    LinearMap.finrank_le_finrank_of_injective hinj

/-- Arbitrary-sign `m`-neuron Sylvester negative inertia bound without pairwise orthogonality:
every `m`-neuron bilinear operator obeys `finrank ℝ V_- ≤ m` on any strictly negative-definite
subspace `V_-`. -/
theorem bilinearOp_negDef_finrank_le (s : Finset J) (w u d : J → E) (v : E)
    (V : Submodule ℝ E) [FiniteDimensional ℝ V]
    (hneg : IsNegDefOn (bilinearOp s w u d v) V) :
    Module.finrank ℝ V ≤ s.card := by
  let L : V →ₗ[ℝ] (s → ℝ) :=
    { toFun := fun x j => inner ℝ (bilinearNegBisector (w j.1) (u j.1) (inner ℝ v (d j.1))) x.1
      map_add' := fun x y => by ext j; exact inner_add_right _ x.1 y.1
      map_smul' := fun r x => by ext j; exact real_inner_smul_right _ x.1 r }
  have hinj : Function.Injective L := by
    rw [injective_iff_map_eq_zero]
    intro x hx
    by_contra hxne
    have hq := bilinearOp_signed_polarization_quad s w u d v x.1
    have hn0 : (∑ j ∈ s, (inner ℝ (bilinearNegBisector (w j) (u j) (inner ℝ v (d j))) x.1) ^ 2) = 0 :=
      Finset.sum_eq_zero fun j hj => by
        have hxj : inner ℝ (bilinearNegBisector (w j) (u j) (inner ℝ v (d j))) x.1 = 0 :=
          congr_fun hx ⟨j, hj⟩
        rw [hxj]; norm_num
    have hnn : 0 ≤ ∑ j ∈ s, (inner ℝ (bilinearPosBisector (w j) (u j) (inner ℝ v (d j))) x.1) ^ 2 :=
      Finset.sum_nonneg fun _ _ => sq_nonneg _
    have hlt := hneg x.1 x.2 (fun h => hxne (Subtype.ext h))
    linarith
  simpa [Module.finrank_fintype_fun_eq_card, Fintype.card_coe] using
    LinearMap.finrank_le_finrank_of_injective hinj

/-- Whenever the neuron count satisfies `s.card < finrank ℝ S`, no `m`-neuron symmetric bilinear
operator can be strictly definite (positive or negative) on `S`. -/
theorem bilinearOp_not_strictDefinite_of_card_lt_finrank (s : Finset J) (w u d : J → E) (v : E)
    (S : Submodule ℝ E) [FiniteDimensional ℝ S]
    (hdim : s.card < Module.finrank ℝ S) :
    ¬ IsStrictDefiniteOn (bilinearOp s w u d v) S := by
  rintro (hpos | hneg)
  · exact not_le_of_gt hdim (bilinearOp_posDef_finrank_le s w u d v S hpos)
  · exact not_le_of_gt hdim (bilinearOp_negDef_finrank_le s w u d v S hneg)

/-- Unconditional sparse null-cone existence (`m < finrank S`, without orthogonality):
whenever `s.card < Module.finrank ℝ S`, there exists a nonzero vector `z ∈ S` lying in
`quadNullCone (bilinearOp s w u d v)` — even when `LinearMap.ker (bilinearOp s w u d v) = ⊥`. -/
theorem bilinearOp_nonzero_quadNullCone_of_card_lt_finrank (s : Finset J) (w u d : J → E) (v : E)
    (S : Submodule ℝ E) [FiniteDimensional ℝ S]
    (hdim : s.card < Module.finrank ℝ S) :
    ∃ z ∈ S, z ≠ 0 ∧ z ∈ quadNullCone (bilinearOp s w u d v) := by
  have hnotPos : ¬ IsPosDefOn (bilinearOp s w u d v) S := fun h =>
    not_le_of_gt hdim (bilinearOp_posDef_finrank_le s w u d v S h)
  have hnotNeg : ¬ IsNegDefOn (bilinearOp s w u d v) S := fun h =>
    not_le_of_gt hdim (bilinearOp_negDef_finrank_le s w u d v S h)
  unfold IsPosDefOn at hnotPos
  unfold IsNegDefOn at hnotNeg
  push Not at hnotPos hnotNeg
  rcases hnotPos with ⟨u_le, hu_leS, hu_le_ne, hle⟩
  rcases hnotNeg with ⟨u_ge, hu_geS, hu_ge_ne, hge⟩
  rcases eq_or_lt_of_le hle with h0 | hneg
  · exact ⟨u_le, hu_leS, hu_le_ne, h0⟩
  · rcases eq_or_lt_of_le hge with h0 | hpos
    · exact ⟨u_ge, hu_geS, hu_ge_ne, h0.symm⟩
    · have hSym := bilinearOp_isSymmetric s w u d v
      rcases quadratic_line_intersection_closed_form hSym u_ge u_le
        (mul_nonpos_of_nonneg_of_nonpos hpos.le hneg.le) hneg.ne with ⟨t, hquad0⟩
      exact ⟨u_ge + t • u_le, S.add_mem hu_geS (S.smul_mem t hu_leS),
        (indefinite_pair_linearly_independent hpos hneg).2 t, hquad0⟩

/-- Unconditional sparse all-`α` zero-collateral steerer (`m < finrank S`):
whenever `s.card < finrank ℝ (linearAndCrossSubspace W_prot H_v x)`, there exists a nonzero vector
`z ∈ linearAndCrossSubspace W_prot H_v x` inside `zeroSecondOrderCone H_v x`. -/
theorem bilinearOp_nonzero_zeroSecondOrderCone_of_card_lt_finrank
    (W_prot : Submodule ℝ E) (s : Finset J) (w u d : J → E) (v x : E)
    [FiniteDimensional ℝ (linearAndCrossSubspace W_prot (bilinearOp s w u d v) x)]
    (hdim : s.card < Module.finrank ℝ (linearAndCrossSubspace W_prot (bilinearOp s w u d v) x)) :
    ∃ z ∈ linearAndCrossSubspace W_prot (bilinearOp s w u d v) x,
      z ≠ 0 ∧ z ∈ zeroSecondOrderCone (bilinearOp s w u d v) x := by
  rcases bilinearOp_nonzero_quadNullCone_of_card_lt_finrank s w u d v
      (linearAndCrossSubspace W_prot (bilinearOp s w u d v) x) hdim with ⟨z, hzS, hzne, hzquad⟩
  have hcross : inner ℝ x (bilinearOp s w u d v z) = 0 :=
    ((mem_linearAndCrossSubspace_iff W_prot (bilinearOp_isSymmetric s w u d v) x z).mp hzS).2
  exact ⟨z, hzS, hzne, hcross, hzquad⟩

/-- Unconditional sparse all-`α` zero `UnitSumGate` GLU collateral (`m < finrank S`):
direct bridge to `SwiGLU` / `GeGLU` / `ReGLU` antipodal even parts without orthogonality. -/
theorem bilinearOp_glu_even_zero_collateral_of_card_lt_finrank
    (W_prot : Submodule ℝ E) (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → E) (v x : E)
    [FiniteDimensional ℝ (linearAndCrossSubspace W_prot (bilinearOp s w u d v) x)]
    (hdim : s.card < Module.finrank ℝ (linearAndCrossSubspace W_prot (bilinearOp s w u d v) x)) :
    ∃ z ∈ linearAndCrossSubspace W_prot (bilinearOp s w u d v) x,
      z ≠ 0 ∧
      ∀ α : ℝ,
        inner ℝ v (gluMLP s (gatedAct ψ) w u d (x + α • z) +
            gluMLP s (gatedAct ψ) w u d (-(x + α • z))) =
          inner ℝ v (gluMLP s (gatedAct ψ) w u d x + gluMLP s (gatedAct ψ) w u d (-x)) := by
  rcases bilinearOp_nonzero_zeroSecondOrderCone_of_card_lt_finrank W_prot s w u d v x hdim with
    ⟨z, hzS, hzne, hzcone⟩
  exact ⟨z, hzS, hzne,
    (zeroSecondOrderCone_iff_glu_even_zero_collateral s hψ w u d v x z).mp hzcone⟩

/-- Concrete `m = 2` gate weights on `ℝ⁴` realizing the invertible operator `diag(1, -1, 1, -1)`. -/
def invertibleTwoNeuronW : Fin 2 → EuclideanSpace ℝ (Fin 4) :=
  ![WithLp.toLp 2 ![1, 1, 0, 0], WithLp.toLp 2 ![0, 0, 1, 1]]

/-- Concrete `m = 2` up weights on `ℝ⁴` realizing `diag(1, -1, 1, -1)`. -/
def invertibleTwoNeuronU : Fin 2 → EuclideanSpace ℝ (Fin 4) :=
  ![WithLp.toLp 2 ![1, -1, 0, 0], WithLp.toLp 2 ![0, 0, 1, -1]]

/-- Concrete `m = 2` down weights on `ℝ⁴` realizing `diag(1, -1, 1, -1)`. -/
def invertibleTwoNeuronD : Fin 2 → EuclideanSpace ℝ (Fin 4) :=
  ![WithLp.toLp 2 ![1, 0, 0, 0], WithLp.toLp 2 ![1, 0, 0, 0]]

/-- Concrete `m = 2` bilinear operator on `ℝ⁴` equal to `diag(1, -1, 1, -1)`:
invertible (`ker H = ⊥`), yet `m = 2 < 3 = finrank (span {e₀}ᗮ)` guarantees a nonzero all-`α`
zero-collateral steerer. -/
def invertibleTwoNeuronBilinearOp :
    EuclideanSpace ℝ (Fin 4) →ₗ[ℝ] EuclideanSpace ℝ (Fin 4) :=
  bilinearOp (Finset.univ : Finset (Fin 2)) invertibleTwoNeuronW invertibleTwoNeuronU
    invertibleTwoNeuronD (WithLp.toLp 2 ![1, 0, 0, 0])

private lemma invertibleTwoNeuronBilinearOp_eq_diag :
    invertibleTwoNeuronBilinearOp = diagOp ![(1 : ℝ), -1, 1, -1] := by
  ext x i
  simp only [invertibleTwoNeuronBilinearOp, bilinearOp_apply, diagOp, LinearMap.coe_mk,
    AddHom.coe_mk, Fin.sum_univ_two, PiLp.inner_apply, invertibleTwoNeuronW, invertibleTwoNeuronU,
    invertibleTwoNeuronD, Matrix.cons_val_zero, Matrix.cons_val_one, Fin.sum_univ_four]
  fin_cases i <;>
    simp [Matrix.cons_val_zero, Matrix.cons_val_one] <;> ring

/-- The `m = 2, d = 4` bilinear operator has trivial linear kernel (`ker H = ⊥`). -/
theorem invertibleTwoNeuronBilinearOp_ker_bot :
    LinearMap.ker invertibleTwoNeuronBilinearOp = ⊥ := by
  rw [invertibleTwoNeuronBilinearOp_eq_diag, Submodule.eq_bot_iff]
  intro y hy
  ext i
  have hi := congrFun (congrArg WithLp.ofLp (LinearMap.mem_ker.mp hy)) i
  fin_cases i <;> simp [diagOp] at hi ⊢ <;> linarith

/-- Despite `ker H = ⊥`, the protected orthogonal complement
`S = linearAndCrossSubspace (span {e₀}) H 0` has `finrank ℝ S = 3 > 2 = m`. -/
theorem invertibleTwoNeuronBilinearOp_card_lt_finrank :
    (Finset.univ : Finset (Fin 2)).card <
      Module.finrank ℝ (linearAndCrossSubspace
        (Submodule.span ℝ {WithLp.toLp 2 ![(1 : ℝ), 0, 0, 0]}) invertibleTwoNeuronBilinearOp 0) := by
  let W : Submodule ℝ (EuclideanSpace ℝ (Fin 4)) :=
    Submodule.span ℝ {WithLp.toLp 2 ![(1 : ℝ), 0, 0, 0]}
  change (Finset.univ : Finset (Fin 2)).card <
    Module.finrank ℝ (linearAndCrossSubspace W invertibleTwoNeuronBilinearOp 0)
  have hS : linearAndCrossSubspace W invertibleTwoNeuronBilinearOp 0 = Wᗮ := by
    unfold linearAndCrossSubspace
    simp
  rw [hS, Finset.card_univ, Fintype.card_fin]
  have hadd : Module.finrank ℝ W + Module.finrank ℝ Wᗮ =
      Module.finrank ℝ (EuclideanSpace ℝ (Fin 4)) := Submodule.finrank_add_finrank_orthogonal W
  have hE : Module.finrank ℝ (EuclideanSpace ℝ (Fin 4)) = 4 := by simp
  have hW : Module.finrank ℝ W ≤ 1 := by
    simpa [W] using finrank_span_le_card ({WithLp.toLp 2 ![(1 : ℝ), 0, 0, 0]} : Set (EuclideanSpace ℝ (Fin 4)))
  rw [hE] at hadd
  omega

/-- Therefore `bilinearOp_nonzero_zeroSecondOrderCone_of_card_lt_finrank` produces a nonzero
all-`α` zero-collateral steerer inside `S = (span {e₀})ᗮ` even though `ker H = ⊥`. -/
theorem invertibleTwoNeuronBilinearOp_has_nonzero_steerer :
    ∃ z ∈ linearAndCrossSubspace
        (Submodule.span ℝ {WithLp.toLp 2 ![(1 : ℝ), 0, 0, 0]}) invertibleTwoNeuronBilinearOp 0,
      z ≠ 0 ∧ z ∈ zeroSecondOrderCone invertibleTwoNeuronBilinearOp 0 :=
  bilinearOp_nonzero_zeroSecondOrderCone_of_card_lt_finrank
    (Submodule.span ℝ {WithLp.toLp 2 ![(1 : ℝ), 0, 0, 0]})
    Finset.univ invertibleTwoNeuronW invertibleTwoNeuronU invertibleTwoNeuronD
    (WithLp.toLp 2 ![1, 0, 0, 0]) 0 invertibleTwoNeuronBilinearOp_card_lt_finrank

end ArbitrarySignSylvesterInertia

section TraceFrobeniusIndefiniteness

/-- Squared Frobenius norm `‖M‖_F² = ∑_{i, j} M_{ij}²` of a real square matrix. -/
def frobSq {r : ℕ} (M : Matrix (Fin r) (Fin r) ℝ) : ℝ :=
  ∑ i : Fin r, ∑ j : Fin r, (M i j) ^ 2

/-- For any symmetric matrix `M = Mᵀ`, `‖M‖_F² = tr(M * M)`. -/
theorem symm_frobSq_eq_trace_mul_self {r : ℕ} (M : Matrix (Fin r) (Fin r) ℝ) (hM : M.IsSymm) :
    frobSq M = (M * M).trace := by
  have hsym : ∀ i j : Fin r, M j i = M i j := fun i j => by
    simpa [Matrix.transpose_apply] using congrFun (congrFun hM.eq i) j
  simp only [frobSq, Matrix.trace, Matrix.diag, Matrix.mul_apply]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  rw [hsym i j, sq]

private lemma toEuclideanLin_inner_eq_dotProduct {r : ℕ} (M : Matrix (Fin r) (Fin r) ℝ)
    (x y : EuclideanSpace ℝ (Fin r)) :
    inner ℝ x (M.toEuclideanLin y) = x.ofLp ⬝ᵥ M.mulVec y.ofLp := by
  rw [PiLp.inner_apply]
  change ∑ i : Fin r, inner ℝ (x.ofLp i) ((Matrix.toLpLin 2 2 M y).ofLp i) = x.ofLp ⬝ᵥ M.mulVec y.ofLp
  simp [Matrix.toLpLin_apply, dotProduct, mul_comm]

private lemma isSymm_toEuclideanLin_isSymmetric {r : ℕ} (M : Matrix (Fin r) (Fin r) ℝ)
    (hM : M.IsSymm) : M.toEuclideanLin.IsSymmetric := fun x y => by
  rw [real_inner_comm y (M.toEuclideanLin x), toEuclideanLin_inner_eq_dotProduct,
    toEuclideanLin_inner_eq_dotProduct]
  calc
    y.ofLp ⬝ᵥ M.mulVec x.ofLp = (Mᵀ.mulVec y.ofLp) ⬝ᵥ x.ofLp := by
      rw [Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose]
    _ = x.ofLp ⬝ᵥ M.mulVec y.ofLp := by rw [hM.eq, dotProduct_comm]

private lemma spectral_trace_and_frobSq {r : ℕ} (M : Matrix (Fin r) (Fin r) ℝ) (hM : M.IsSymm) :
    let hH : M.IsHermitian := hM
    let lam : Fin r → ℝ := hH.eigenvalues
    let U : Matrix (Fin r) (Fin r) ℝ := (hH.eigenvectorUnitary : Matrix (Fin r) (Fin r) ℝ)
    M.trace = ∑ i : Fin r, lam i ∧
      frobSq M = ∑ i : Fin r, (lam i) ^ 2 ∧
      ∀ i : Fin r, (U.mulVec (Pi.single i 1)) ⬝ᵥ M.mulVec (U.mulVec (Pi.single i 1)) = lam i := by
  intro hH lam U
  have hspec : M = U * Matrix.diagonal lam * Uᵀ := by
    have h := hH.spectral_theorem
    simpa [U, lam, Matrix.star_eq_conjTranspose, Matrix.conjTranspose_eq_transpose_of_trivial] using h
  have hUtU : Uᵀ * U = 1 := by
    have h := (Matrix.mem_unitaryGroup_iff'.mp hH.eigenvectorUnitary.2)
    simpa [U, Matrix.star_eq_conjTranspose, Matrix.conjTranspose_eq_transpose_of_trivial] using h
  have htr : M.trace = ∑ i : Fin r, lam i := by
    calc
      M.trace = (U * Matrix.diagonal lam * Uᵀ).trace := by rw [hspec]
      _ = (Uᵀ * (U * Matrix.diagonal lam)).trace := Matrix.trace_mul_comm _ _
      _ = ((Uᵀ * U) * Matrix.diagonal lam).trace := by rw [Matrix.mul_assoc]
      _ = (Matrix.diagonal lam).trace := by rw [hUtU, Matrix.one_mul]
      _ = ∑ i : Fin r, lam i := Matrix.trace_diagonal lam
  have hfrob : frobSq M = ∑ i : Fin r, (lam i) ^ 2 := by
    rw [symm_frobSq_eq_trace_mul_self M hM]
    have hM2 : M * M = U * (Matrix.diagonal lam * Matrix.diagonal lam) * Uᵀ := by
      calc
        M * M = (U * Matrix.diagonal lam * Uᵀ) * (U * Matrix.diagonal lam * Uᵀ) := by rw [hspec]
        _ = U * Matrix.diagonal lam * (Uᵀ * U) * Matrix.diagonal lam * Uᵀ := by
            simp only [Matrix.mul_assoc]
        _ = U * (Matrix.diagonal lam * Matrix.diagonal lam) * Uᵀ := by
            rw [hUtU, Matrix.mul_one]
            simp only [Matrix.mul_assoc]
    calc
      (M * M).trace = (U * (Matrix.diagonal lam * Matrix.diagonal lam) * Uᵀ).trace := by rw [hM2]
      _ = (Uᵀ * (U * (Matrix.diagonal lam * Matrix.diagonal lam))).trace := Matrix.trace_mul_comm _ _
      _ = ((Uᵀ * U) * (Matrix.diagonal lam * Matrix.diagonal lam)).trace := by rw [Matrix.mul_assoc]
      _ = (Matrix.diagonal lam * Matrix.diagonal lam).trace := by rw [hUtU, Matrix.one_mul]
      _ = (Matrix.diagonal (fun i => (lam i) ^ 2)).trace := by
          rw [Matrix.diagonal_mul_diagonal]
          simp only [sq]
      _ = ∑ i : Fin r, (lam i) ^ 2 := Matrix.trace_diagonal _
  have hquad : ∀ i : Fin r,
      (U.mulVec (Pi.single i 1)) ⬝ᵥ M.mulVec (U.mulVec (Pi.single i 1)) = lam i := by
    intro i
    have hMU : M.mulVec (U.mulVec (Pi.single i 1)) =
        U.mulVec ((Matrix.diagonal lam).mulVec (Pi.single i 1)) := by
      rw [Matrix.mulVec_mulVec, hspec, Matrix.mul_assoc, Matrix.mul_assoc, hUtU, Matrix.mul_one,
        ← Matrix.mulVec_mulVec]
    rw [hMU, Matrix.dotProduct_mulVec, ← Matrix.vecMul_transpose, Matrix.vecMul_vecMul, hUtU,
      Matrix.vecMul_one]
    simp [Matrix.mulVec_diagonal, dotProduct, Pi.single_apply]
  exact ⟨htr, hfrob, hquad⟩

private lemma sum_sq_le_sq_sum_of_same_sign {r : ℕ} (lam : Fin r → ℝ)
    (hsame : ∀ i j : Fin r, 0 ≤ lam i * lam j) :
    ∑ i : Fin r, (lam i) ^ 2 ≤ (∑ i : Fin r, lam i) ^ 2 := by
  have hexp : (∑ i : Fin r, lam i) ^ 2 = ∑ i : Fin r, ∑ j : Fin r, lam i * lam j := by
    rw [sq, Finset.sum_mul]
    refine Finset.sum_congr rfl fun i _ => Finset.mul_sum _ _ _
  rw [hexp]
  refine Finset.sum_le_sum fun i _ => ?_
  have hsplit : ∑ j : Fin r, lam i * lam j =
      lam i * lam i + ∑ j ∈ Finset.univ.erase i, lam i * lam j :=
    (Finset.add_sum_erase Finset.univ (fun j => lam i * lam j) (Finset.mem_univ i)).symm
  rw [hsplit, ← sq]
  have hnn : 0 ≤ ∑ j ∈ Finset.univ.erase i, lam i * lam j :=
    Finset.sum_nonneg fun j _ => hsame i j
  linarith

/-- PSD Trace–Frobenius inequality: every symmetric positive-semidefinite matrix satisfies
`‖M‖_F² ≤ (tr M)²`. -/
theorem symm_psd_frobSq_le_trace_sq {r : ℕ} (M : Matrix (Fin r) (Fin r) ℝ) (hM : M.IsSymm)
    (hpsd : ∀ x : Fin r → ℝ, 0 ≤ x ⬝ᵥ M.mulVec x) :
    frobSq M ≤ M.trace ^ 2 := by
  let hH : M.IsHermitian := hM
  obtain ⟨htr, hfrob, hquad⟩ := spectral_trace_and_frobSq M hM
  rw [htr, hfrob]
  refine sum_sq_le_sq_sum_of_same_sign _ fun i j => ?_
  have hi : 0 ≤ hH.eigenvalues i := by rw [← hquad i]; exact hpsd _
  have hj : 0 ≤ hH.eigenvalues j := by rw [← hquad j]; exact hpsd _
  exact mul_nonneg hi hj

/-- NSD Trace–Frobenius inequality: every symmetric negative-semidefinite matrix satisfies
`‖M‖_F² ≤ (tr M)²`. -/
theorem symm_nsd_frobSq_le_trace_sq {r : ℕ} (M : Matrix (Fin r) (Fin r) ℝ) (hM : M.IsSymm)
    (hnsd : ∀ x : Fin r → ℝ, x ⬝ᵥ M.mulVec x ≤ 0) :
    frobSq M ≤ M.trace ^ 2 := by
  let hH : M.IsHermitian := hM
  obtain ⟨htr, hfrob, hquad⟩ := spectral_trace_and_frobSq M hM
  rw [htr, hfrob]
  refine sum_sq_le_sq_sum_of_same_sign _ fun i j => ?_
  have hi : hH.eigenvalues i ≤ 0 := by rw [← hquad i]; exact hnsd _
  have hj : hH.eigenvalues j ≤ 0 := by rw [← hquad j]; exact hnsd _
  exact mul_nonneg_of_nonpos_of_nonpos hi hj

/-- Polynomial-time Trace–Frobenius indefiniteness certificate (global):
for any symmetric matrix `M ∈ ℝ^{r × r}`, if `(tr M)² < ‖M‖_F²`, then `M` is strictly indefinite
(`IsIndefiniteOn M.toEuclideanLin ⊤`) — certified in `O(r²)` arithmetic with zero
eigendecomposition. -/
theorem trace_frob_certifies_indefinite_top {r : ℕ} (M : Matrix (Fin r) (Fin r) ℝ) (hM : M.IsSymm)
    (hcert : M.trace ^ 2 < frobSq M) :
    IsIndefiniteOn M.toEuclideanLin ⊤ := by
  have hex_pos : ∃ x : Fin r → ℝ, 0 < x ⬝ᵥ M.mulVec x := by
    by_contra h
    push Not at h
    exact not_le_of_gt hcert (symm_nsd_frobSq_le_trace_sq M hM h)
  have hex_neg : ∃ x : Fin r → ℝ, x ⬝ᵥ M.mulVec x < 0 := by
    by_contra h
    push Not at h
    exact not_le_of_gt hcert (symm_psd_frobSq_le_trace_sq M hM h)
  rcases hex_pos with ⟨xp, hxp⟩
  rcases hex_neg with ⟨xn, hxn⟩
  refine ⟨⟨WithLp.toLp 2 xp, Submodule.mem_top, ?_⟩, ⟨WithLp.toLp 2 xn, Submodule.mem_top, ?_⟩⟩
  · rwa [toEuclideanLin_inner_eq_dotProduct]
  · rwa [toEuclideanLin_inner_eq_dotProduct]

/-- Polynomial-time Trace–Frobenius subspace indefiniteness certificate (`Qᵀ H Q`):
for any symmetric `H ∈ ℝ^{d × d}` and any frame matrix `Q ∈ ℝ^{d × r}` mapping into `S`,
`(tr(Qᵀ H Q))² < ‖Qᵀ H Q‖_F²` certifies `IsIndefiniteOn H.toEuclideanLin S`. -/
theorem trace_frob_certifies_indefinite_on_subspace {d r : ℕ}
    (H : Matrix (Fin d) (Fin d) ℝ) (hH : H.IsSymm)
    (S : Submodule ℝ (EuclideanSpace ℝ (Fin d)))
    (Q : Matrix (Fin d) (Fin r) ℝ)
    (hQ : ∀ y : EuclideanSpace ℝ (Fin r), Q.toEuclideanLin y ∈ S)
    (hcert : (Qᵀ * H * Q).trace ^ 2 < frobSq (Qᵀ * H * Q)) :
    IsIndefiniteOn H.toEuclideanLin S := by
  have hM : (Qᵀ * H * Q).IsSymm := by
    change (Qᵀ * H * Q)ᵀ = Qᵀ * H * Q
    rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose, hH.eq,
      Matrix.mul_assoc]
  rcases trace_frob_certifies_indefinite_top (Qᵀ * H * Q) hM hcert with
    ⟨⟨yp, _, hyp⟩, ⟨yn, _, hyn⟩⟩
  have hpull : ∀ y : EuclideanSpace ℝ (Fin r),
      inner ℝ (Q.toEuclideanLin y) (H.toEuclideanLin (Q.toEuclideanLin y)) =
        inner ℝ y ((Qᵀ * H * Q).toEuclideanLin y) := fun y => by
    rw [toEuclideanLin_inner_eq_dotProduct, toEuclideanLin_inner_eq_dotProduct]
    change (Matrix.toLpLin 2 2 Q y).ofLp ⬝ᵥ H.mulVec (Matrix.toLpLin 2 2 Q y).ofLp =
      y.ofLp ⬝ᵥ (Qᵀ * H * Q).mulVec y.ofLp
    rw [Matrix.toLpLin_apply]
    calc
      (Q.mulVec y.ofLp) ⬝ᵥ H.mulVec (Q.mulVec y.ofLp)
        = (y.ofLp ᵥ* Qᵀ) ⬝ᵥ H.mulVec (Q.mulVec y.ofLp) := by rw [Matrix.vecMul_transpose]
      _ = y.ofLp ⬝ᵥ Qᵀ.mulVec (H.mulVec (Q.mulVec y.ofLp)) := (Matrix.dotProduct_mulVec _ _ _).symm
      _ = y.ofLp ⬝ᵥ (Qᵀ * H * Q).mulVec y.ofLp := by
          rw [Matrix.mulVec_mulVec, Matrix.mulVec_mulVec, Matrix.mul_assoc]
  refine ⟨⟨Q.toEuclideanLin yp, hQ yp, ?_⟩, ⟨Q.toEuclideanLin yn, hQ yn, ?_⟩⟩
  · rwa [hpull]
  · rwa [hpull]

/-- Dense-layer bilinear null-cone certification without eigendecomposition:
whenever `(tr(Qᵀ H_v Q))² < ‖Qᵀ H_v Q‖_F²` on a frame `Q` inside
`S = linearAndCrossSubspace W_prot (bilinearMatrix Wg Wu Wd v).toEuclideanLin x`, there exists a
nonzero steerer `s ∈ S` eliminating 100% of linear collateral on `W_prot` and 100% of quadratic
collateral for all `α : ℝ`. -/
theorem trace_frob_certifies_bilinearMatrix_null_cone {m d p r : ℕ}
    (Wg Wu : Matrix (Fin m) (Fin d) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ)
    (W_prot : Submodule ℝ (EuclideanSpace ℝ (Fin d))) (x : EuclideanSpace ℝ (Fin d))
    (Q : Matrix (Fin d) (Fin r) ℝ)
    (hQ : ∀ y : EuclideanSpace ℝ (Fin r),
      Q.toEuclideanLin y ∈ linearAndCrossSubspace W_prot (bilinearMatrix Wg Wu Wd v).toEuclideanLin x)
    (hcert : (Qᵀ * bilinearMatrix Wg Wu Wd v * Q).trace ^ 2 <
      frobSq (Qᵀ * bilinearMatrix Wg Wu Wd v * Q)) :
    ∃ s ∈ linearAndCrossSubspace W_prot (bilinearMatrix Wg Wu Wd v).toEuclideanLin x,
      s ≠ 0 ∧ s ∈ zeroSecondOrderCone (bilinearMatrix Wg Wu Wd v).toEuclideanLin x := by
  have hSymM := bilinearMatrix_isSymm Wg Wu Wd v
  have hSymL := isSymm_toEuclideanLin_isSymmetric (bilinearMatrix Wg Wu Wd v) hSymM
  have hind := trace_frob_certifies_indefinite_on_subspace (bilinearMatrix Wg Wu Wd v) hSymM
    (linearAndCrossSubspace W_prot (bilinearMatrix Wg Wu Wd v).toEuclideanLin x) Q hQ hcert
  rcases indefinite_null_cone_nonzero_exists W_prot hSymL x hind with
    ⟨s, hsS, hsne, hall⟩
  exact ⟨s, hsS, hsne, (zeroSecondOrderCone_iff_all_alpha_zero_collateral hSymL x s).mpr hall⟩

/-- Exact single-neuron Trace–Frobenius gap identity:
`‖c • symmOuterGrad w u‖_F² - (tr(c • symmOuterGrad w u))² = (c² / 2) (‖w‖² ‖u‖² - ⟨w, u⟩²)`. -/
theorem symmOuterGrad_frobSq_sub_trace_sq {n : ℕ} (c : ℝ) (w u : Fin n → ℝ) :
    frobSq (c • symmOuterGrad w u) - (c • symmOuterGrad w u).trace ^ 2 =
      (c ^ 2 / 2) * ((w ⬝ᵥ w) * (u ⬝ᵥ u) - (w ⬝ᵥ u) ^ 2) := by
  have htr : (c • symmOuterGrad w u).trace = c * (w ⬝ᵥ u) := by
    rw [Matrix.trace_smul, smul_eq_mul, symmOuterGrad_trace]
  have hfrob : frobSq (c • symmOuterGrad w u) =
      (c ^ 2 / 2) * ((w ⬝ᵥ w) * (u ⬝ᵥ u) + (w ⬝ᵥ u) ^ 2) := by
    unfold frobSq
    have hterm : ∀ i j : Fin n, ((c • symmOuterGrad w u) i j) ^ 2 =
        (c ^ 2 / 4) * ((w i ^ 2) * (u j ^ 2) + 2 * ((w i * u i) * (w j * u j)) +
          (u i ^ 2) * (w j ^ 2)) := fun i j => by
      simp only [Matrix.smul_apply, symmOuterGrad, Matrix.of_apply, smul_eq_mul]
      ring
    simp_rw [hterm, ← Finset.mul_sum, Finset.sum_add_distrib]
    have hprod : ∀ f g : Fin n → ℝ,
        ∑ i : Fin n, ∑ j : Fin n, f i * g j = (∑ i : Fin n, f i) * (∑ j : Fin n, g j) :=
      fun f g => by rw [Finset.sum_mul]; exact Finset.sum_congr rfl fun _ _ => (Finset.mul_sum ..).symm
    have hmid : ∑ i : Fin n, ∑ j : Fin n, 2 * (w i * u i * (w j * u j)) =
        2 * (w ⬝ᵥ u) ^ 2 := by
      simp_rw [← Finset.mul_sum]
      rw [← Finset.sum_mul, dotProduct, sq]
    have hww : ∑ i : Fin n, w i ^ 2 = w ⬝ᵥ w := by
      simp only [dotProduct, sq]
    have huu : ∑ i : Fin n, u i ^ 2 = u ⬝ᵥ u := by
      simp only [dotProduct, sq]
    rw [hprod (fun i => w i ^ 2) (fun j => u j ^ 2), hprod (fun i => u i ^ 2) (fun j => w j ^ 2),
      hmid, hww, huu]
    ring
  rw [htr, hfrob]
  ring

/-- Exact `m = 1` equivalence: for any nonzero readout weight `c ≠ 0`, the Trace–Frobenius
certificate holds if and only if `w` and `u` obey strict Cauchy–Schwarz `(w · u)² < (w · w)(u · u)`. -/
theorem single_neuron_trace_frob_iff_strict_cauchy_schwarz {n : ℕ}
    (c : ℝ) (hc : c ≠ 0) (w u : Fin n → ℝ) :
    (c • symmOuterGrad w u).trace ^ 2 < frobSq (c • symmOuterGrad w u) ↔
      (w ⬝ᵥ u) ^ 2 < (w ⬝ᵥ w) * (u ⬝ᵥ u) := by
  have hc2 : 0 < c ^ 2 / 2 := by positivity
  have hdiff := symmOuterGrad_frobSq_sub_trace_sq c w u
  constructor
  · intro hlt
    have hpos : 0 < (c ^ 2 / 2) * ((w ⬝ᵥ w) * (u ⬝ᵥ u) - (w ⬝ᵥ u) ^ 2) := by linarith
    have hsub : 0 < (w ⬝ᵥ w) * (u ⬝ᵥ u) - (w ⬝ᵥ u) ^ 2 := pos_of_mul_pos_right hpos hc2.le
    linarith
  · intro hcs
    have hpos : 0 < (c ^ 2 / 2) * ((w ⬝ᵥ w) * (u ⬝ᵥ u) - (w ⬝ᵥ u) ^ 2) :=
      mul_pos hc2 (by linarith)
    linarith

/-- In `EuclideanSpace ℝ (Fin n)`, `(tr H)² < ‖H‖_F²` at `m = 1` (`c ≠ 0`) is equivalent to the
balanced-signature strict Cauchy–Schwarz gap `|inner ℝ w u| < ‖w‖ * ‖u‖`. -/
theorem single_neuron_trace_frob_iff_balanced_signature_gap {n : ℕ}
    (c : ℝ) (hc : c ≠ 0) (w u : EuclideanSpace ℝ (Fin n)) :
    (c • symmOuterGrad w.ofLp u.ofLp).trace ^ 2 < frobSq (c • symmOuterGrad w.ofLp u.ofLp) ↔
      |inner ℝ w u| < ‖w‖ * ‖u‖ := by
  rw [single_neuron_trace_frob_iff_strict_cauchy_schwarz c hc w.ofLp u.ofLp]
  have hwu : w.ofLp ⬝ᵥ u.ofLp = inner ℝ w u := by
    rw [PiLp.inner_apply]; simp [dotProduct, mul_comm]
  have hww : w.ofLp ⬝ᵥ w.ofLp = ‖w‖ ^ 2 := by
    rw [← real_inner_self_eq_norm_sq, PiLp.inner_apply]; simp [dotProduct, sq]
  have huu : u.ofLp ⬝ᵥ u.ofLp = ‖u‖ ^ 2 := by
    rw [← real_inner_self_eq_norm_sq, PiLp.inner_apply]; simp [dotProduct, sq]
  rw [hwu, hww, huu]
  constructor
  · intro hlt
    have hsq : |inner ℝ w u| ^ 2 < (‖w‖ * ‖u‖) ^ 2 := by
      rw [sq_abs, mul_pow]; exact hlt
    nlinarith [abs_nonneg (inner ℝ w u), mul_nonneg (norm_nonneg w) (norm_nonneg u)]
  · intro hlt
    have hsq : |inner ℝ w u| ^ 2 < (‖w‖ * ‖u‖) ^ 2 := by
      nlinarith [abs_nonneg (inner ℝ w u), mul_nonneg (norm_nonneg w) (norm_nonneg u)]
    rw [sq_abs, mul_pow] at hsq
    exact hsq

/-- Gate weight matrix for the explicit 2-neuron `ℝ²` realization of `3 I₂ ≻ 0`. -/
def twoNeuronDefiniteWg : Matrix (Fin 2) (Fin 2) ℝ := ![![3, 1], ![3, -1]]

/-- Up weight matrix for the explicit 2-neuron `ℝ²` realization of `3 I₂ ≻ 0`. -/
def twoNeuronDefiniteWu : Matrix (Fin 2) (Fin 2) ℝ := ![![1, 3], ![1, -3]]

/-- Down weight matrix (`I₂`) for the `3 I₂` counterexample. -/
def twoNeuronDefiniteWd : Matrix (Fin 2) (Fin 2) ℝ := 1

/-- Readout vector `(1/2, 1/2)` for the `3 I₂` counterexample. -/
def twoNeuronDefiniteV : Fin 2 → ℝ := ![1 / 2, 1 / 2]

/-- Two non-collinear indefinite neurons in `ℝ²` (`m = 2 = d`) sum to the strictly
positive-definite bilinear interaction matrix `3 I₂`. -/
theorem twoNeuronDefinite_bilinearMatrix_eq_three_id :
    bilinearMatrix twoNeuronDefiniteWg twoNeuronDefiniteWu twoNeuronDefiniteWd twoNeuronDefiniteV =
      (3 : ℝ) • (1 : Matrix (Fin 2) (Fin 2) ℝ) := by
  ext a b
  fin_cases a <;> fin_cases b <;>
    simp [bilinearMatrix, twoNeuronDefiniteWg, twoNeuronDefiniteWu, twoNeuronDefiniteWd,
      twoNeuronDefiniteV, Fin.sum_univ_two] <;> norm_num

/-- Each individual neuron in the `3 I₂` counterexample is strictly non-collinear
(`(w_i · u_i)² = 36 < 100 = ‖w_i‖² ‖u_i‖²`), hence individually `(1+, 1-)` indefinite. -/
theorem twoNeuronDefinite_neurons_noncollinear (i : Fin 2) :
    (twoNeuronDefiniteWg i ⬝ᵥ twoNeuronDefiniteWu i) ^ 2 <
      (twoNeuronDefiniteWg i ⬝ᵥ twoNeuronDefiniteWg i) *
        (twoNeuronDefiniteWu i ⬝ᵥ twoNeuronDefiniteWu i) := by
  fin_cases i <;>
    simp [twoNeuronDefiniteWg, twoNeuronDefiniteWu, dotProduct, Fin.sum_univ_two] <;> norm_num

/-- `3 I₂` is strictly positive definite on `⊤` (proving `m < finrank S` is sharp). -/
theorem twoNeuronDefinite_isPosDefOn_top :
    IsPosDefOn ((3 : ℝ) • (1 : Matrix (Fin 2) (Fin 2) ℝ)).toEuclideanLin ⊤ := by
  intro u _ hune
  rw [toEuclideanLin_inner_eq_dotProduct]
  have hquad : u.ofLp ⬝ᵥ ((3 : ℝ) • (1 : Matrix (Fin 2) (Fin 2) ℝ)).mulVec u.ofLp =
      3 * (u.ofLp 0 ^ 2 + u.ofLp 1 ^ 2) := by
    simp [dotProduct, Matrix.mulVec, Fin.sum_univ_two]
    ring
  rw [hquad]
  have hpos : 0 < u.ofLp 0 ^ 2 + u.ofLp 1 ^ 2 := by
    by_contra h
    have h0 : u.ofLp 0 ^ 2 + u.ofLp 1 ^ 2 = 0 := le_antisymm (not_lt.mp h) (by positivity)
    have h00 : u.ofLp 0 = 0 := by nlinarith [sq_nonneg (u.ofLp 0), sq_nonneg (u.ofLp 1)]
    have h01 : u.ofLp 1 = 0 := by nlinarith [sq_nonneg (u.ofLp 0), sq_nonneg (u.ofLp 1)]
    apply hune
    ext i
    fin_cases i
    · exact h00
    · exact h01
  linarith

/-- On `3 I₂`, `(tr(3 I₂))² = 36`. -/
theorem twoNeuronDefinite_trace_sq_eq :
    (((3 : ℝ) • (1 : Matrix (Fin 2) (Fin 2) ℝ)).trace) ^ 2 = 36 := by
  simp [Matrix.trace, Matrix.diag]
  norm_num

/-- On `3 I₂`, `‖3 I₂‖_F² = 18`. -/
theorem twoNeuronDefinite_frobSq_eq :
    frobSq ((3 : ℝ) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) = 18 := by
  simp [frobSq, Fin.sum_univ_two]
  norm_num

/-- The Trace–Frobenius certificate cleanly rejects `3 I₂` (`‖3 I₂‖_F² = 18 ≤ 36 = (tr(3 I₂))²`). -/
theorem twoNeuronDefinite_trace_sq_ge_frobSq :
    frobSq ((3 : ℝ) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) ≤
      (((3 : ℝ) • (1 : Matrix (Fin 2) (Fin 2) ℝ)).trace) ^ 2 := by
  rw [twoNeuronDefinite_frobSq_eq, twoNeuronDefinite_trace_sq_eq]
  norm_num

/-- Sufficiency boundary: for `r ≥ 3`, `diag(4, 2, -1)` is strictly indefinite on `⊤`... -/
theorem trace_frob_not_necessary_indefinite :
    IsIndefiniteOn (Matrix.diagonal ![(4 : ℝ), 2, -1]).toEuclideanLin ⊤ := by
  refine ⟨⟨WithLp.toLp 2 ![1, 0, 0], Submodule.mem_top, ?_⟩,
    ⟨WithLp.toLp 2 ![0, 0, 1], Submodule.mem_top, ?_⟩⟩
  · rw [toEuclideanLin_inner_eq_dotProduct]
    simp [Matrix.mulVec_diagonal, dotProduct, Fin.sum_univ_three]
  · rw [toEuclideanLin_inner_eq_dotProduct]
    simp [Matrix.mulVec_diagonal, dotProduct, Fin.sum_univ_three]

/-- ...yet `‖diag(4, 2, -1)‖_F² = 21 ≤ 25 = (tr diag(4, 2, -1))²`, proving the Trace–Frobenius
inequality is strictly sufficient (not necessary) once `rank ≥ 3`. -/
theorem trace_frob_not_necessary_fails_ineq :
    frobSq (Matrix.diagonal ![(4 : ℝ), 2, -1]) ≤
      (Matrix.diagonal ![(4 : ℝ), 2, -1]).trace ^ 2 := by
  have hf : frobSq (Matrix.diagonal ![(4 : ℝ), 2, -1]) = 21 := by
    simp [frobSq, Fin.sum_univ_three]
    norm_num
  have ht : (Matrix.diagonal ![(4 : ℝ), 2, -1]).trace ^ 2 = 25 := by
    simp [Matrix.trace, Matrix.diag, Fin.sum_univ_three]
    norm_num
  rw [hf, ht]
  norm_num

end TraceFrobeniusIndefiniteness

/-! ## Section 6: Sharp All-Decoder Minimax Noise Amplification for Bilinear Probes -/

section BilinearNoiseMinimax

variable {m : ℕ} {V : Type*} [AddCommGroup V] [Module ℝ V]

private theorem weighted_abs_bound (c e : Fin m → ℝ) {ε : ℝ} (hε : 0 ≤ ε)
    (he : ‖e‖ ≤ ε) : |∑ i, c i * e i| ≤ ε * ∑ i, |c i| := by
  have he' := (pi_norm_le_iff_of_nonneg hε).mp he
  calc
    _ ≤ ∑ i, |c i * e i| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i, ε * |c i| := by
      apply Finset.sum_le_sum
      intro i _
      rw [abs_mul, mul_comm ε]
      exact mul_le_mul_of_nonneg_left (he' i) (abs_nonneg _)
    _ = _ := (Finset.mul_sum ..).symm

private theorem dual_coordinates (g : StrongDual ℝ (Fin m → ℝ)) (y : Fin m → ℝ) :
    g y = ∑ i, g (Pi.single i 1) * y i := by
  classical
  have expand : (∑ i, y i • Pi.single i (1 : ℝ)) = y := by
    ext j
    simp [Finset.sum_apply, Pi.single_apply]
  calc
    g y = g (∑ i, y i • Pi.single i (1 : ℝ)) := congrArg g expand.symm
    _ = _ := by simp only [map_sum, map_smul, smul_eq_mul, mul_comm]

private theorem dual_coordinate_mass_le (g : StrongDual ℝ (Fin m → ℝ)) :
    (∑ i : Fin m, |g (Pi.single i 1)|) ≤ ‖g‖ := by
  let sign := fun i : Fin m => if g (Pi.single i 1) < 0 then (-1 : ℝ) else 1
  have hs : ‖sign‖ ≤ 1 := (pi_norm_le_iff_of_nonneg zero_le_one).mpr fun i => by
    dsimp [sign]
    split <;> simp
  have hread : g sign = ∑ i, |g (Pi.single i 1)| := by
    rw [dual_coordinates g sign]
    refine Finset.sum_congr rfl fun i _ => ?_
    dsimp [sign]
    split <;> rename_i h
    · simp [abs_of_neg h]
    · simp [abs_of_nonneg (le_of_not_gt h)]
  have hb := g.unit_le_opNorm sign hs
  rw [Real.norm_eq_abs, hread, abs_of_nonneg (Finset.sum_nonneg fun _ _ => abs_nonneg _)] at hb
  exact hb

/-- A real functional on a finite-dimensional measurement range takes its positive norm on
the closed unit ball. This also covers a zero-dimensional range and the zero functional. -/
private theorem range_norm_attained (S : Submodule ℝ (Fin m → ℝ)) (f : StrongDual ℝ S) :
    ∃ u : S, ‖u‖ ≤ 1 ∧ f u = ‖f‖ := by
  let ball := Metric.closedBall (0 : S) 1
  have hm (x : S) : x ∈ ball ↔ ‖x‖ ≤ 1 := by simp [ball]
  obtain ⟨u, hu, hmax⟩ := (isCompact_closedBall (0 : S) 1).exists_isMaxOn
    (show ball.Nonempty from ⟨0, (hm 0).mpr (by simp)⟩) f.continuous.continuousOn
  have hpos : 0 ≤ f u := by simpa using hmax ((hm 0).mpr (by simp))
  refine ⟨u, (hm u).mp hu, le_antisymm ?_ ?_⟩
  · exact (le_abs_self (f u)).trans (f.unit_le_opNorm u ((hm u).mp hu))
  · apply ContinuousLinearMap.opNorm_le_of_unit_norm hpos
    intro y hy
    rw [Real.norm_eq_abs, abs_le]
    have hneg : f (-y) ≤ f u := hmax ((hm (-y)).mpr (by simp [hy]))
    rw [map_neg] at hneg
    exact ⟨by linarith, hmax ((hm y).mpr hy.le)⟩

/-- Matching primal and dual certificates. The coefficient vector reproduces the target;
the normalized signal attains its absolute coefficient sum. -/
theorem optimal_noise_certificate (A : V →ₗ[ℝ] (Fin m → ℝ)) (L : V →ₗ[ℝ] ℝ)
    (h : LinearMap.ker A ≤ LinearMap.ker L) :
    ∃ (c : Fin m → ℝ) (z : V), (∀ x, L x = ∑ i, c i * A x i) ∧
      ‖A z‖ ≤ 1 ∧ L z = ∑ i, |c i| := by
  let f₀ := ((LinearMap.ker A).liftQ L h).comp A.quotKerEquivRange.symm.toLinearMap
  let f : StrongDual ℝ (LinearMap.range A) := f₀.toContinuousLinearMap
  have f_image (x : V) : f ⟨A x, ⟨x, rfl⟩⟩ = L x := by
    change (LinearMap.ker A).liftQ L h (A.quotKerEquivRange.symm ⟨A x, _⟩) = L x
    rw [LinearMap.quotKerEquivRange_symm_apply_image]
    rfl
  obtain ⟨g, hg, hnorm⟩ := exists_extension_norm_eq (LinearMap.range A) f
  let c := fun i : Fin m => g (Pi.single i 1)
  have hrep (x : V) : L x = ∑ i, c i * A x i := by
    rw [← f_image x, ← hg ⟨A x, ⟨x, rfl⟩⟩]
    exact dual_coordinates g (A x)
  obtain ⟨⟨y, ⟨z, rfl⟩⟩, hu, hfu⟩ := range_norm_attained (LinearMap.range A) f
  have hunit : ‖A z‖ ≤ 1 := hu
  have hL : L z = ‖g‖ := (f_image z).symm.trans (hfu.trans hnorm.symm)
  refine ⟨c, z, hrep, hunit, le_antisymm ?_ ?_⟩
  · have hb := weighted_abs_bound c (A z) zero_le_one hunit
    rw [← hrep z, one_mul] at hb
    exact (le_abs_self _).trans hb
  · exact (dual_coordinate_mass_le g).trans hL.ge

/-- Every other exact set of interpolation weights has greater or equal absolute sum. -/
theorem certificate_minimizes_mass (A : V →ₗ[ℝ] (Fin m → ℝ)) (L : V →ₗ[ℝ] ℝ)
    (c b : Fin m → ℝ) (z : V) (hunit : ‖A z‖ ≤ 1) (hatt : L z = ∑ i, |c i|)
    (hb : ∀ x, L x = ∑ i, b i * A x i) : (∑ i, |c i|) ≤ ∑ i, |b i| := by
  have bound := weighted_abs_bound b (A z) zero_le_one hunit
  rw [← hb z, one_mul] at bound
  exact hatt.symm.le.trans ((le_abs_self _).trans bound)

/-- For every noise level and error budget, arbitrary decoders succeed precisely above the
attained minimum coefficient mass times the noise level. -/
theorem all_decoder_minimax (A : V →ₗ[ℝ] (Fin m → ℝ)) (L : V →ₗ[ℝ] ℝ)
    (h : LinearMap.ker A ≤ LinearMap.ker L) :
    ∃ c : Fin m → ℝ, (∀ x, L x = ∑ i, c i * A x i) ∧
      ∀ ε : ℝ, 0 ≤ ε → ∀ B : ℝ,
      (∃ d : (Fin m → ℝ) → ℝ, ∀ (x : V) (e : Fin m → ℝ),
        ‖e‖ ≤ ε → |d (A x + e) - L x| ≤ B) ↔ ε * (∑ i, |c i|) ≤ B := by
  obtain ⟨c, z, hrep, hunit, hatt⟩ := optimal_noise_certificate A L h
  refine ⟨c, hrep, fun ε hε B => ⟨?_, ?_⟩⟩
  · rintro ⟨d, good⟩
    have hnorm : ‖ε • A z‖ ≤ ε := by
      rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg hε]
      simpa using mul_le_mul_of_nonneg_left hunit hε
    have hp := good (ε • z) (-(ε • A z)) (by simpa using hnorm)
    have hm := good (-(ε • z)) (ε • A z) hnorm
    simp only [map_neg, map_smul, neg_add_cancel, add_neg_cancel, smul_eq_mul, hatt,
      abs_le] at hm hp
    linarith
  · intro hB
    refine ⟨fun y => ∑ i, c i * y i, fun x e he => ?_⟩
    simp only [Pi.add_apply, mul_add, Finset.sum_add_distrib, ← hrep x, add_sub_cancel_left]
    exact (weighted_abs_bound c e hε he).trans hB

/-- When a noiseless fiber changes the target, every decoder has unbounded worst-case error
even at the single observed vector zero. -/
theorem unbounded_error_on_zero_read (A : V →ₗ[ℝ] (Fin m → ℝ)) (L : V →ₗ[ℝ] ℝ)
    (h : ¬ LinearMap.ker A ≤ LinearMap.ker L) (d : (Fin m → ℝ) → ℝ) (M : ℝ) :
    ∃ x, A x = 0 ∧ M < |d 0 - L x| := by
  obtain ⟨z, hz, hz'⟩ := Set.not_subset.mp h
  change A z = 0 at hz
  change L z ≠ 0 at hz'
  let a := (d 0 + |M| + 1) / L z
  refine ⟨a • z, by simp [hz], ?_⟩
  rw [map_smul, smul_eq_mul, show a * L z = d 0 + |M| + 1 by
    exact div_mul_cancel₀ _ hz']
  have hlt := le_abs_self M
  have hsign : d 0 - (d 0 + |M| + 1) ≤ 0 := by linarith [abs_nonneg M]
  rw [abs_of_nonpos hsign]
  linarith

/-- The target has finite noise amplification precisely when a measurement combination
reproduces it. No finiteness assumption on the signal space is needed. -/
theorem readable_iff_coefficients (A : V →ₗ[ℝ] (Fin m → ℝ)) (L : V →ₗ[ℝ] ℝ) :
    LinearMap.ker A ≤ LinearMap.ker L ↔
      ∃ c : Fin m → ℝ, ∀ x, L x = ∑ i, c i * A x i := by
  constructor
  · intro h
    obtain ⟨c, _, hr, _⟩ := optimal_noise_certificate A L h
    exact ⟨c, hr⟩
  · rintro ⟨c, h⟩ x hx
    change A x = 0 at hx
    change L x = 0
    simp [h x, hx]

section GLUMinimax

variable {n : ℕ}

/-- For a fixed input, the scalar quadratic is linear in the unknown up matrix. -/
def quadraticMeasurement (x : Fin n → ℝ) : Matrix (Fin n) (Fin n) ℝ →ₗ[ℝ] ℝ where
  toFun W := dotProduct x (W.mulVec x)
  map_add' U V := by rw [Matrix.add_mulVec, dotProduct_add]
  map_smul' r U := by simp only [Matrix.smul_mulVec, dotProduct_smul, RingHom.id_apply]

/-- A width-`n` unit-sum GLU with identity gate weights and a scalar sum as its down map. -/
def gateRead (ψ : ℝ → ℝ) (W : Matrix (Fin n) (Fin n) ℝ) (x : Fin n → ℝ) : ℝ :=
  dotProduct (fun _ : Fin 1 => (1 : ℝ))
    (gluMatrix ψ 1 W (fun _ _ => 1) x + gluMatrix ψ 1 W (fun _ _ => 1) (-x))

/-- Fixed scalar antipodal probes of real GLUs obey the sharp all-decoder minimax law.
The premise says that every up matrix invisible at the probes is invisible at the target. -/
theorem glu_probe_noise_minimax {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (p : Fin m → Fin n → ℝ) (y : Fin n → ℝ)
    (h : ∀ W, (∀ t, gateRead ψ W (p t) = 0) → gateRead ψ W y = 0) :
    ∃ c : Fin m → ℝ, (∀ W, gateRead ψ W y = ∑ i, c i * gateRead ψ W (p i)) ∧
      ∀ ε : ℝ, 0 ≤ ε → ∀ B : ℝ,
      (∃ d : (Fin m → ℝ) → ℝ, ∀ (W : Matrix (Fin n) (Fin n) ℝ) (e : Fin m → ℝ),
        ‖e‖ ≤ ε → |d ((fun i => gateRead ψ W (p i)) + e) - gateRead ψ W y| ≤ B) ↔
        ε * (∑ i, |c i|) ≤ B := by
  let A := LinearMap.pi fun i => quadraticMeasurement (p i)
  let L := quadraticMeasurement y
  have hr (W : Matrix (Fin n) (Fin n) ℝ) (x : Fin n → ℝ) :
      gateRead ψ W x = quadraticMeasurement x W := scalar_glu_even_eq_quadratic hψ W x
  have hker : LinearMap.ker A ≤ LinearMap.ker L := by
    intro W hW
    change A W = 0 at hW
    change quadraticMeasurement y W = 0
    rw [← hr]
    exact h W fun i => (hr W (p i)).trans (congrFun hW i)
  have hA (W : Matrix (Fin n) (Fin n) ℝ) : A W = fun i => quadraticMeasurement (p i) W :=
    funext fun _ => rfl
  simpa only [hr, hA, L] using all_decoder_minimax A L hker

end GLUMinimax

section AdaptiveMinimax

variable {D : Type*}

/-- Each scalar answer lies within the noise budget for the query chosen from precisely
its earlier answers. The history length supplies the query index to the policy. -/
def Admissible (probe : D → V →ₗ[ℝ] ℝ) (next : List ℝ → D) (ε : ℝ)
    (x : V) (s : Fin m → ℝ) : Prop :=
  ∀ i : Fin m, |s i - probe (next ((List.ofFn s).take i.val)) x| ≤ ε

/-- The zero-transcript path of any successful adaptive policy admits fixed interpolation
weights with at most the same worst-case error. The dictionary may be infinite. -/
theorem adaptive_zero_path_dominance (probe : D → V →ₗ[ℝ] ℝ) (next : List ℝ → D)
    (L : V →ₗ[ℝ] ℝ) (d : (Fin m → ℝ) → ℝ) {ε B : ℝ} (he : 0 ≤ ε)
    (hgood : ∀ (x : V) (s : Fin m → ℝ), Admissible probe next ε x s →
      |d s - L x| ≤ B) :
    ∃ c : Fin m → ℝ, (∀ x, L x = ∑ i, c i * probe (next (List.replicate i.val 0)) x) ∧
      ε * (∑ i, |c i|) ≤ B := by
  let A := LinearMap.pi fun i : Fin m => probe (next (List.replicate i.val 0))
  have hzero (x : V) (hx : ‖A x‖ ≤ ε) : |d 0 - L x| ≤ B := by
    apply hgood x 0
    intro i
    have hprefix : (List.ofFn (0 : Fin m → ℝ)).take i.val = List.replicate i.val 0 := by
      change (List.ofFn (fun _ : Fin m => (0 : ℝ))).take i.val = _
      simp [List.ofFn_const]
    rw [hprefix]
    simpa only [A, LinearMap.pi_apply, Pi.zero_apply, zero_sub, abs_neg, Real.norm_eq_abs] using
      (pi_norm_le_iff_of_nonneg he).mp hx i
  have hker : LinearMap.ker A ≤ LinearMap.ker L := by
    by_contra hk
    obtain ⟨z, hz, hbad⟩ := unbounded_error_on_zero_read A L hk d B
    exact (not_lt_of_ge (hzero z (by simpa [hz] using he))) hbad
  obtain ⟨c, z, hr, hunit, hatt⟩ := optimal_noise_certificate A L hker
  refine ⟨c, hr, ?_⟩
  have hn : ‖A (ε • z)‖ ≤ ε := by
    rw [map_smul, norm_smul, Real.norm_eq_abs, abs_of_nonneg he]
    simpa using mul_le_mul_of_nonneg_left hunit he
  have hp := hzero (ε • z) hn
  have hm := hzero (-(ε • z)) (by simpa only [map_neg, norm_neg] using hn)
  simp only [map_neg, map_smul, smul_eq_mul, hatt, abs_le] at hm hp
  linarith

/-- Sharp equivalence over all deterministic policies, all decoders, and an arbitrary nonempty
dictionary. A fixed schedule that repeats indices is permitted. -/
theorem adaptive_iff_fixed_dictionary [Nonempty D] (probe : D → V →ₗ[ℝ] ℝ)
    (L : V →ₗ[ℝ] ℝ) {ε B : ℝ} (he : 0 ≤ ε) :
    (∃ (next : List ℝ → D) (d : (Fin m → ℝ) → ℝ), ∀ x s,
      Admissible probe next ε x s → |d s - L x| ≤ B) ↔
      ∃ (p : Fin m → D) (c : Fin m → ℝ), (∀ x, L x = ∑ i, c i * probe (p i) x) ∧
        ε * (∑ i, |c i|) ≤ B := by
  constructor
  · rintro ⟨next, d, good⟩
    exact ⟨fun i => next (List.replicate i.val 0), adaptive_zero_path_dominance probe next L d he good⟩
  · rintro ⟨p, c, hr, hb⟩
    classical
    let next := fun h : List ℝ => if hh : h.length < m then p ⟨h.length, hh⟩ else Classical.arbitrary D
    refine ⟨next, fun s => ∑ i, c i * s i, ?_⟩
    intro x s hadm
    have hs (i : Fin m) : next ((List.ofFn s).take i.val) = p i := by
      have hlen : ((List.ofFn s).take i.val).length = i.val := by
        simp
      simp only [next, hlen, dif_pos i.isLt]
    let e := fun i => s i - probe (p i) x
    have he' : ‖e‖ ≤ ε := (pi_norm_le_iff_of_nonneg he).mpr fun i => by
      simpa only [Real.norm_eq_abs, e, hs i] using hadm i
    calc
      |∑ i, c i * s i - L x| = |∑ i, c i * e i| := by
        rw [hr x]
        simp only [e, mul_sub, Finset.sum_sub_distrib]
      _ ≤ ε * ∑ i, |c i| := weighted_abs_bound c e he he'
      _ ≤ B := hb

end AdaptiveMinimax

end BilinearNoiseMinimax

/-! ## Section 7: Depth-2 Pre-Norm Parity-Breaking Obstruction & Odd-Layer Penetration -/

section Depth2ParityObstruction

section ParityAndCrossNorm

variable {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Canonical odd part `O(x) = (1 / 2) • (f(x) - f(-x))` of any map `f : E → E`. -/
def oddPart (f : E → E) (x : E) : E :=
  (1 / 2 : ℝ) • (f x - f (-x))

/-- Canonical even part `E(x) = (1 / 2) • (f(x) + f(-x))` of any map `f : E → E`. -/
def evenPart (f : E → E) (x : E) : E :=
  (1 / 2 : ℝ) • (f x + f (-x))

theorem oddPart_neg (f : E → E) (x : E) : oddPart f (-x) = -oddPart f x := by
  unfold oddPart
  rw [neg_neg, ← smul_neg]
  congr 1
  abel

theorem evenPart_neg (f : E → E) (x : E) : evenPart f (-x) = evenPart f x := by
  unfold evenPart
  rw [neg_neg, add_comm]

/-- Exact parity reconstruction: `f(x) = oddPart f x + evenPart f x` and
`f(-x) = evenPart f x - oddPart f x`. -/
theorem parity_decomposition (f : E → E) (x : E) :
    f x = oddPart f x + evenPart f x ∧ f (-x) = evenPart f x - oddPart f x := by
  unfold oddPart evenPart
  constructor
  · rw [← smul_add]
    have h : (f x - f (-x)) + (f x + f (-x)) = (2 : ℝ) • f x := by rw [two_smul]; abel
    rw [h, smul_smul]
    norm_num
  · rw [← smul_sub]
    have h : (f x + f (-x)) - (f x - f (-x)) = (2 : ℝ) • f (-x) := by rw [two_smul]; abel
    rw [h, smul_smul]
    norm_num

theorem antipodal_sum_eq_two_evenPart (f : E → E) (x : E) :
    f x + f (-x) = (2 : ℝ) • evenPart f x := by
  unfold evenPart
  rw [smul_smul]
  norm_num

theorem oddPart_eq_self_of_odd {f : E → E} (hodd : ∀ y, f (-y) = -f y) (x : E) :
    oddPart f x = f x := by
  unfold oddPart
  rw [hodd x, sub_neg_eq_add, ← two_smul ℝ, smul_smul]
  norm_num

theorem evenPart_eq_zero_of_odd {f : E → E} (hodd : ∀ y, f (-y) = -f y) (x : E) :
    evenPart f x = 0 := by
  unfold evenPart
  rw [hodd x, add_neg_cancel, smul_zero]

/-- Explicit identification of Layer-1 `prenormGLUResidual`'s even part as a half-scaled rational
bilinear tensor. -/
theorem prenormGLUResidual_evenPart_eq {D₁ eps₁ : ℝ} (hD₁ : 0 < D₁) (heps₁ : 0 ≤ eps₁)
    (C₁ Γ₁ : E →ₗ[ℝ] E) (s₁ : Finset J) {ψ₁ : ℝ → ℝ} (hψ₁ : UnitSumGate ψ₁)
    (w₁ u₁ d₁ : J → E) (x : E) :
    evenPart (prenormGLUResidual D₁ eps₁ C₁ Γ₁ s₁ (gatedAct ψ₁) w₁ u₁ d₁) x =
      (1 / 2 : ℝ) • ((eps₁ + ‖C₁ x‖ ^ 2 / D₁)⁻¹ • bilinearMLP s₁ w₁ u₁ d₁ (Γ₁ (C₁ x))) := by
  unfold evenPart
  rw [prenorm_glu_residual_antipodal_collapse hD₁ heps₁ C₁ Γ₁ s₁ hψ₁ w₁ u₁ d₁ x]

/-- Explicit identification of Layer-1 `prenormGLUResidual`'s odd part. -/
theorem prenormGLUResidual_oddPart_eq (D₁ eps₁ : ℝ) (C₁ Γ₁ : E →ₗ[ℝ] E) (s₁ : Finset J)
    {ψ₁ : ℝ → ℝ} (hψ₁ : UnitSumGate ψ₁) (w₁ u₁ d₁ : J → E) (x : E) :
    oddPart (prenormGLUResidual D₁ eps₁ C₁ Γ₁ s₁ (gatedAct ψ₁) w₁ u₁ d₁) x =
      x + (1 / 2 : ℝ) • gluOddMLP s₁ ψ₁ w₁ u₁ d₁ (prenormVec D₁ eps₁ C₁ Γ₁ x) := by
  unfold oddPart
  rw [prenorm_glu_residual_antipodal_diff D₁ eps₁ C₁ Γ₁ s₁ hψ₁ w₁ u₁ d₁ x, smul_add, smul_smul]
  norm_num

/-- Exact Depth-2 cross-norm splitting identity:
for any linear Layer-2 centering/projection `C₂` and any Layer-1 map `B₁`,
`‖C₂ (B₁ x)‖² - ‖C₂ (B₁ (-x))‖² = 4 * ⟪C₂ (oddPart B₁ x), C₂ (evenPart B₁ x)⟫`. -/
theorem depth2_cross_norm_splitting (C₂ : E →ₗ[ℝ] E) (B₁ : E → E) (x : E) :
    ‖C₂ (B₁ x)‖ ^ 2 - ‖C₂ (B₁ (-x))‖ ^ 2 =
      4 * inner ℝ (C₂ (oddPart B₁ x)) (C₂ (evenPart B₁ x)) := by
  obtain ⟨hpos, hneg⟩ := parity_decomposition B₁ x
  have h1 : C₂ (B₁ x) = C₂ (oddPart B₁ x) + C₂ (evenPart B₁ x) := by
    rw [hpos, map_add]
  have h2 : C₂ (B₁ (-x)) = C₂ (evenPart B₁ x) - C₂ (oddPart B₁ x) := by
    rw [hneg, map_sub]
  rw [h1, h2, norm_add_sq_real, norm_sub_sq_real, real_inner_comm (C₂ (evenPart B₁ x))]
  ring

/-- Exact Layer-2 normalization scale equality `iff`:
for `D₂ > 0, eps₂ ≥ 0`, the two antipodal Layer-2 normalization denominators coincide
(`normScale D₂ eps₂ (C₂ (B₁ x)) = normScale D₂ eps₂ (C₂ (B₁ (-x)))`) if and only if
`⟪C₂ (oddPart B₁ x), C₂ (evenPart B₁ x)⟫ = 0`. -/
theorem depth2_normScale_eq_iff {D₂ eps₂ : ℝ} (hD₂ : 0 < D₂) (heps₂ : 0 ≤ eps₂)
    (C₂ : E →ₗ[ℝ] E) (B₁ : E → E) (x : E) :
    normScale D₂ eps₂ (C₂ (B₁ x)) = normScale D₂ eps₂ (C₂ (B₁ (-x))) ↔
      inner ℝ (C₂ (oddPart B₁ x)) (C₂ (evenPart B₁ x)) = 0 := by
  have hsplit := depth2_cross_norm_splitting C₂ B₁ x
  constructor
  · intro heq
    have hsq := congrArg (· ^ 2) heq
    rw [normScale_sq hD₂ heps₂, normScale_sq hD₂ heps₂] at hsq
    have hnorm_eq : ‖C₂ (B₁ x)‖ ^ 2 = ‖C₂ (B₁ (-x))‖ ^ 2 := by
      have hdiv : ‖C₂ (B₁ x)‖ ^ 2 / D₂ = ‖C₂ (B₁ (-x))‖ ^ 2 / D₂ := by linarith
      exact (div_left_inj' hD₂.ne').mp hdiv
    linarith
  · intro horth
    have hnorm_eq : ‖C₂ (B₁ x)‖ ^ 2 = ‖C₂ (B₁ (-x))‖ ^ 2 := by linarith
    unfold normScale
    rw [hnorm_eq]

/-- Strict sign-ordered Layer-2 denominator splitting `iff`:
`σ₂(C₂ B₁(-x)) < σ₂(C₂ B₁(x)) ↔ 0 < ⟪C₂ (oddPart B₁ x), C₂ (evenPart B₁ x)⟫`. -/
theorem depth2_normScale_lt_iff {D₂ eps₂ : ℝ} (hD₂ : 0 < D₂) (heps₂ : 0 ≤ eps₂)
    (C₂ : E →ₗ[ℝ] E) (B₁ : E → E) (x : E) :
    normScale D₂ eps₂ (C₂ (B₁ (-x))) < normScale D₂ eps₂ (C₂ (B₁ x)) ↔
      0 < inner ℝ (C₂ (oddPart B₁ x)) (C₂ (evenPart B₁ x)) := by
  have hsplit := depth2_cross_norm_splitting C₂ B₁ x
  unfold normScale
  have hnn1 : 0 ≤ eps₂ + ‖C₂ (B₁ (-x))‖ ^ 2 / D₂ := by positivity
  rw [Real.sqrt_lt_sqrt_iff hnn1]
  constructor
  · intro hlt
    have hdiv : ‖C₂ (B₁ (-x))‖ ^ 2 / D₂ < ‖C₂ (B₁ x)‖ ^ 2 / D₂ := by linarith
    have hnorm : ‖C₂ (B₁ (-x))‖ ^ 2 < ‖C₂ (B₁ x)‖ ^ 2 := (div_lt_div_iff_of_pos_right hD₂).mp hdiv
    linarith
  · intro hpos
    have hnorm : ‖C₂ (B₁ (-x))‖ ^ 2 < ‖C₂ (B₁ x)‖ ^ 2 := by linarith
    have hdiv : ‖C₂ (B₁ (-x))‖ ^ 2 / D₂ < ‖C₂ (B₁ x)‖ ^ 2 / D₂ :=
      (div_lt_div_iff_of_pos_right hD₂).mpr hnorm
    linarith

end ParityAndCrossNorm

section Depth2SurvivalAndSeparation

variable {J₁ J₂ E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Exact Depth-2 radical-free survival (`C₂ (evenPart B₁ x) = 0`):
whenever Layer-2's centering map `C₂` annihilates Layer-1's even part at `x`, Layer-2's
normalized input is strictly odd and `B₂(B₁(x)) + B₂(B₁(-x))` collapses radical-free into
`2 • evenPart B₁ x` plus Layer-2's exact rational bilinear tensor on `oddPart B₁ x`. -/
theorem depth2_radical_free_survival_of_proj_even_zero {D₂ eps₂ : ℝ} (hD₂ : 0 < D₂)
    (heps₂ : 0 ≤ eps₂) (C₂ Γ₂ : E →ₗ[ℝ] E) (s₂ : Finset J₂) {ψ₂ : ℝ → ℝ} (hψ₂ : UnitSumGate ψ₂)
    (w₂ u₂ d₂ : J₂ → E) (B₁ : E → E) (x : E)
    (hzero : C₂ (evenPart B₁ x) = 0) :
    prenormGLUResidual D₂ eps₂ C₂ Γ₂ s₂ (gatedAct ψ₂) w₂ u₂ d₂ (B₁ x) +
        prenormGLUResidual D₂ eps₂ C₂ Γ₂ s₂ (gatedAct ψ₂) w₂ u₂ d₂ (B₁ (-x)) =
      (2 : ℝ) • evenPart B₁ x +
        (eps₂ + ‖C₂ (oddPart B₁ x)‖ ^ 2 / D₂)⁻¹ •
          bilinearMLP s₂ w₂ u₂ d₂ (Γ₂ (C₂ (oddPart B₁ x))) := by
  obtain ⟨hpos, hneg⟩ := parity_decomposition B₁ x
  have hCpos : C₂ (B₁ x) = C₂ (oddPart B₁ x) := by
    rw [hpos, map_add, hzero, add_zero]
  have hCneg : C₂ (B₁ (-x)) = -C₂ (oddPart B₁ x) := by
    rw [hneg, map_sub, hzero, zero_sub]
  have hpv_pos : prenormVec D₂ eps₂ C₂ Γ₂ (B₁ x) =
      prenormVec D₂ eps₂ C₂ Γ₂ (oddPart B₁ x) := by
    unfold prenormVec
    rw [hCpos]
  have hpv_neg : prenormVec D₂ eps₂ C₂ Γ₂ (B₁ (-x)) =
      -prenormVec D₂ eps₂ C₂ Γ₂ (oddPart B₁ x) := by
    unfold prenormVec
    rw [hCneg, normVec_neg, map_neg]
  unfold prenormGLUResidual
  have hre :
      (B₁ x + gluMLP s₂ (gatedAct ψ₂) w₂ u₂ d₂ (prenormVec D₂ eps₂ C₂ Γ₂ (B₁ x))) +
        (B₁ (-x) + gluMLP s₂ (gatedAct ψ₂) w₂ u₂ d₂ (prenormVec D₂ eps₂ C₂ Γ₂ (B₁ (-x)))) =
      (B₁ x + B₁ (-x)) +
        (gluMLP s₂ (gatedAct ψ₂) w₂ u₂ d₂ (prenormVec D₂ eps₂ C₂ Γ₂ (oddPart B₁ x)) +
          gluMLP s₂ (gatedAct ψ₂) w₂ u₂ d₂ (-prenormVec D₂ eps₂ C₂ Γ₂ (oddPart B₁ x))) := by
    rw [hpv_pos, hpv_neg]
    abel
  rw [hre, antipodal_sum_eq_two_evenPart, glu_even_eq_bilinear s₂ hψ₂, prenormVec_eq_inv_scale_smul,
    bilinearMLP_smul, inv_pow, normScale_sq hD₂ heps₂]

/-- Two-layer Pre-Norm GLU radical-free collapse:
when `B₁` and `B₂` are both bias-free Pre-Norm `UnitSumGate` residual blocks and `C₂` annihilates
Layer-1's even bilinear output (`C₂ (bilinearMLP₁ (Γ₁ (C₁ x))) = 0`), the Depth-2 antipodal sum
`B₂(B₁(x)) + B₂(B₁(-x))` is identically the sum of two radical-free rational bilinear tensors. -/
theorem depth2_two_glu_blocks_radical_free {D₁ eps₁ D₂ eps₂ : ℝ}
    (hD₁ : 0 < D₁) (heps₁ : 0 ≤ eps₁) (hD₂ : 0 < D₂) (heps₂ : 0 ≤ eps₂)
    (C₁ Γ₁ C₂ Γ₂ : E →ₗ[ℝ] E) (s₁ : Finset J₁) (s₂ : Finset J₂)
    {ψ₁ ψ₂ : ℝ → ℝ} (hψ₁ : UnitSumGate ψ₁) (hψ₂ : UnitSumGate ψ₂)
    (w₁ u₁ d₁ : J₁ → E) (w₂ u₂ d₂ : J₂ → E) (x : E)
    (hzero : C₂ (bilinearMLP s₁ w₁ u₁ d₁ (Γ₁ (C₁ x))) = 0) :
    let B₁ := prenormGLUResidual D₁ eps₁ C₁ Γ₁ s₁ (gatedAct ψ₁) w₁ u₁ d₁
    let B₂ := prenormGLUResidual D₂ eps₂ C₂ Γ₂ s₂ (gatedAct ψ₂) w₂ u₂ d₂
    B₂ (B₁ x) + B₂ (B₁ (-x)) =
      (eps₁ + ‖C₁ x‖ ^ 2 / D₁)⁻¹ • bilinearMLP s₁ w₁ u₁ d₁ (Γ₁ (C₁ x)) +
        (eps₂ + ‖C₂ (oddPart B₁ x)‖ ^ 2 / D₂)⁻¹ •
          bilinearMLP s₂ w₂ u₂ d₂ (Γ₂ (C₂ (oddPart B₁ x))) := by
  intro B₁ B₂
  have heven_eq : evenPart B₁ x =
      (1 / 2 : ℝ) • ((eps₁ + ‖C₁ x‖ ^ 2 / D₁)⁻¹ • bilinearMLP s₁ w₁ u₁ d₁ (Γ₁ (C₁ x))) :=
    prenormGLUResidual_evenPart_eq hD₁ heps₁ C₁ Γ₁ s₁ hψ₁ w₁ u₁ d₁ x
  have hC₂_even : C₂ (evenPart B₁ x) = 0 := by
    rw [heven_eq, map_smul, map_smul, hzero, smul_zero, smul_zero]
  have hsurv := depth2_radical_free_survival_of_proj_even_zero hD₂ heps₂ C₂ Γ₂ s₂ hψ₂ w₂ u₂ d₂
    B₁ x hC₂_even
  have htwo : (2 : ℝ) • evenPart B₁ x =
      (eps₁ + ‖C₁ x‖ ^ 2 / D₁)⁻¹ • bilinearMLP s₁ w₁ u₁ d₁ (Γ₁ (C₁ x)) := by
    rw [← antipodal_sum_eq_two_evenPart]
    exact prenorm_glu_residual_antipodal_collapse hD₁ heps₁ C₁ Γ₁ s₁ hψ₁ w₁ u₁ d₁ x
  rw [hsurv, htwo]

/-- Pre-LayerNorm Depth-2 survival along `span{h}`:
whenever Layer-1's even part lies in the LayerNorm centering kernel (`evenPart B₁ x = α • h`,
`‖h‖ = 1`), Pre-LayerNorm (`C₂ = centerProj h`) annihilates it and preserves Depth-2 radical-free
collapse. -/
theorem depth2_preLayerNorm_survives_of_span_even {D₂ eps₂ α : ℝ} (hD₂ : 0 < D₂)
    (heps₂ : 0 ≤ eps₂) (h : E) (hh : ‖h‖ = 1) (Γ₂ : E →ₗ[ℝ] E)
    (s₂ : Finset J₂) {ψ₂ : ℝ → ℝ} (hψ₂ : UnitSumGate ψ₂) (w₂ u₂ d₂ : J₂ → E)
    (B₁ : E → E) (x : E) (heven : evenPart B₁ x = α • h) :
    prenormGLUResidual D₂ eps₂ (centerProj h) Γ₂ s₂ (gatedAct ψ₂) w₂ u₂ d₂ (B₁ x) +
        prenormGLUResidual D₂ eps₂ (centerProj h) Γ₂ s₂ (gatedAct ψ₂) w₂ u₂ d₂ (B₁ (-x)) =
      (2 * α) • h +
        (eps₂ + ‖centerProj h (oddPart B₁ x)‖ ^ 2 / D₂)⁻¹ •
          bilinearMLP s₂ w₂ u₂ d₂ (Γ₂ (centerProj h (oddPart B₁ x))) := by
  have hzero : centerProj h (evenPart B₁ x) = 0 := by
    rw [heven, centerProj_smul_self h hh α]
  have hsurv := depth2_radical_free_survival_of_proj_even_zero hD₂ heps₂ (centerProj h) Γ₂ s₂
    hψ₂ w₂ u₂ d₂ B₁ x hzero
  rw [hsurv, heven, smul_smul]

/-- Pre-LayerNorm vs. Pre-RMSNorm Depth-2 architectural separation:
for the same Layer-1 output with nonzero mean-aligned even part (`evenPart B₁ x = α • h`,
`α ≠ 0`, `‖h‖ = 1`) and non-orthogonal odd component (`⟪oddPart B₁ x, h⟫ ≠ 0`),
Pre-LayerNorm keeps identical Layer-2 denominators while Pre-RMSNorm strictly splits them. -/
theorem depth2_preLayerNorm_vs_preRMSNorm_scale_split {D₂ eps₂ α : ℝ}
    (hD₂ : 0 < D₂) (heps₂ : 0 ≤ eps₂) (h : E) (hh : ‖h‖ = 1)
    (B₁ : E → E) (x : E) (heven : evenPart B₁ x = α • h) (hα : α ≠ 0)
    (hodd : inner ℝ (oddPart B₁ x) h ≠ 0) :
    normScale D₂ eps₂ (centerProj h (B₁ x)) = normScale D₂ eps₂ (centerProj h (B₁ (-x))) ∧
      normScale D₂ eps₂ (B₁ x) ≠ normScale D₂ eps₂ (B₁ (-x)) := by
  constructor
  · rw [depth2_normScale_eq_iff hD₂ heps₂ (centerProj h) B₁ x, heven,
      centerProj_smul_self h hh α, inner_zero_right]
  · intro heq
    have h0 := (depth2_normScale_eq_iff hD₂ heps₂ LinearMap.id B₁ x).mp heq
    simp only [LinearMap.id_apply, heven, real_inner_smul_right] at h0
    rcases mul_eq_zero.mp h0 with hα0 | hh0
    · exact hα hα0
    · exact hodd hh0

/-- Concrete `EuclideanSpace ℝ (Fin d)` (`d ≥ 1`) instantiation along the literal uniform mean
vector `unitOnes d`. -/
theorem depth2_euclidean_preLayerNorm_vs_preRMSNorm_separation {d : ℕ} (hd : 1 ≤ d)
    {D₂ eps₂ α : ℝ} (hD₂ : 0 < D₂) (heps₂ : 0 ≤ eps₂)
    (B₁ : EuclideanSpace ℝ (Fin d) → EuclideanSpace ℝ (Fin d))
    (x : EuclideanSpace ℝ (Fin d))
    (heven : evenPart B₁ x = α • unitOnes d) (hα : α ≠ 0)
    (hodd : inner ℝ (oddPart B₁ x) (unitOnes d) ≠ 0) :
    normScale D₂ eps₂ (centerProj (unitOnes d) (B₁ x)) =
        normScale D₂ eps₂ (centerProj (unitOnes d) (B₁ (-x))) ∧
      normScale D₂ eps₂ (B₁ x) ≠ normScale D₂ eps₂ (B₁ (-x)) :=
  depth2_preLayerNorm_vs_preRMSNorm_scale_split hD₂ heps₂ (unitOnes d) (unitOnes_norm hd)
    B₁ x heven hα hodd

end Depth2SurvivalAndSeparation

section OrthogonalShellObstruction

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Orthogonal-shell effective shift-bias identity:
when `⟪C₂ (oddPart B₁ x), C₂ (evenPart B₁ x)⟫ = 0`, Layer-2's normalization denominator `σ₂` is
shared by `B₁(x)` and `B₁(-x)`, so `prenormVec` evaluates to `±v + β` where
`v = σ₂⁻¹ • Γ₂ (C₂ (oddPart B₁ x))` and `β = σ₂⁻¹ • Γ₂ (C₂ (evenPart B₁ x))`. -/
theorem depth2_orthogonal_shell_prenorm_eq {D₂ eps₂ : ℝ} (hD₂ : 0 < D₂) (heps₂ : 0 ≤ eps₂)
    (C₂ Γ₂ : E →ₗ[ℝ] E) (B₁ : E → E) (x : E)
    (horth : inner ℝ (C₂ (oddPart B₁ x)) (C₂ (evenPart B₁ x)) = 0) :
    let σ := normScale D₂ eps₂ (C₂ (B₁ x))
    let v := σ⁻¹ • Γ₂ (C₂ (oddPart B₁ x))
    let β := σ⁻¹ • Γ₂ (C₂ (evenPart B₁ x))
    normScale D₂ eps₂ (C₂ (B₁ (-x))) = σ ∧
      prenormVec D₂ eps₂ C₂ Γ₂ (B₁ x) = v + β ∧
      prenormVec D₂ eps₂ C₂ Γ₂ (B₁ (-x)) = -v + β := by
  intro σ v β
  have hσ : normScale D₂ eps₂ (C₂ (B₁ (-x))) = σ :=
    ((depth2_normScale_eq_iff hD₂ heps₂ C₂ B₁ x).mpr horth).symm
  obtain ⟨hpos, hneg⟩ := parity_decomposition B₁ x
  refine ⟨hσ, ?_, ?_⟩
  · rw [prenormVec_eq_inv_scale_smul]
    change σ⁻¹ • Γ₂ (C₂ (B₁ x)) = v + β
    rw [hpos, map_add, map_add, smul_add]
  · rw [prenormVec_eq_inv_scale_smul, hσ, hneg, map_sub, map_sub, smul_sub]
    dsimp only [v, β]
    abel

/-- On the orthogonal shell `⟪C₂ O₁, C₂ E₁⟫ = 0`, Layer-2's normalized activation is odd
(`n₂(B₁(-x)) = -n₂(B₁(x))`) if and only if `Γ₂ (C₂ (evenPart B₁ x)) = 0`. -/
theorem depth2_orthogonal_shell_odd_iff {D₂ eps₂ : ℝ} (hD₂ : 0 < D₂) (heps₂ : 0 < eps₂)
    (C₂ Γ₂ : E →ₗ[ℝ] E) (B₁ : E → E) (x : E)
    (horth : inner ℝ (C₂ (oddPart B₁ x)) (C₂ (evenPart B₁ x)) = 0) :
    prenormVec D₂ eps₂ C₂ Γ₂ (B₁ (-x)) = -prenormVec D₂ eps₂ C₂ Γ₂ (B₁ x) ↔
      Γ₂ (C₂ (evenPart B₁ x)) = 0 := by
  obtain ⟨_, hpos, hneg⟩ := depth2_orthogonal_shell_prenorm_eq hD₂ heps₂.le C₂ Γ₂ B₁ x horth
  set σ := normScale D₂ eps₂ (C₂ (B₁ x))
  set v := σ⁻¹ • Γ₂ (C₂ (oddPart B₁ x))
  set β := σ⁻¹ • Γ₂ (C₂ (evenPart B₁ x))
  have hσ_ne : σ ≠ 0 := (normScale_pos hD₂ heps₂ (C₂ (B₁ x))).ne'
  rw [hpos, hneg]
  constructor
  · intro heq
    have h2β : (2 : ℝ) • β = 0 := by
      have hsum : (-v + β) + (v + β) = 0 := by rw [heq, neg_add_cancel]
      have hre : (-v + β) + (v + β) = (2 : ℝ) • β := by rw [two_smul]; abel
      rw [← hre, hsum]
    have hβ0 : β = 0 := (smul_eq_zero.mp h2β).resolve_left (by norm_num)
    exact (smul_eq_zero.mp hβ0).resolve_left (inv_ne_zero hσ_ne)
  · intro h0
    have hβ0 : β = 0 := by dsimp only [β]; rw [h0, smul_zero]
    rw [hβ0, add_zero, add_zero]

/-- Exact orthogonal-shell odd-gate radical obstruction (single Layer-2 `UnitSumGate` unit):
even when `⟪C₂ O₁, C₂ E₁⟫ = 0` keeps Layer-2 denominators equal and `⟪w₂, β⟫ = 0` prevents `β`
from shifting the gate argument, the projected even component `β = σ₂⁻¹ • Γ₂ (C₂ E₁(x))` injects
the explicit non-canceling odd-gate radical residual
`((⟪w₂, v⟫ * ⟪u₂, β⟫) * oddGateFactor ψ₂ ⟪w₂, v⟫) • d₂`. -/
theorem depth2_orthogonal_shell_unit_odd_residual {D₂ eps₂ : ℝ} (hD₂ : 0 < D₂) (heps₂ : 0 ≤ eps₂)
    (C₂ Γ₂ : E →ₗ[ℝ] E) (w₂ u₂ d₂ : E) {ψ₂ : ℝ → ℝ} (hψ₂ : UnitSumGate ψ₂)
    (B₁ : E → E) (x : E)
    (horth : inner ℝ (C₂ (oddPart B₁ x)) (C₂ (evenPart B₁ x)) = 0)
    (hwβ : inner ℝ w₂ (Γ₂ (C₂ (evenPart B₁ x))) = 0) :
    let σ := normScale D₂ eps₂ (C₂ (B₁ x))
    let v := σ⁻¹ • Γ₂ (C₂ (oddPart B₁ x))
    let β := σ⁻¹ • Γ₂ (C₂ (evenPart B₁ x))
    (B₁ x + gluWrite (gatedAct ψ₂) w₂ u₂ d₂ (prenormVec D₂ eps₂ C₂ Γ₂ (B₁ x))) +
        (B₁ (-x) + gluWrite (gatedAct ψ₂) w₂ u₂ d₂ (prenormVec D₂ eps₂ C₂ Γ₂ (B₁ (-x)))) =
      (2 : ℝ) • evenPart B₁ x +
        (eps₂ + (‖C₂ (oddPart B₁ x)‖ ^ 2 + ‖C₂ (evenPart B₁ x)‖ ^ 2) / D₂)⁻¹ •
          bilinearUnit w₂ u₂ d₂ (Γ₂ (C₂ (oddPart B₁ x))) +
        ((inner ℝ w₂ v * inner ℝ u₂ β) * oddGateFactor ψ₂ (inner ℝ w₂ v)) • d₂ := by
  intro σ v β
  obtain ⟨_, hpos, hneg⟩ := depth2_orthogonal_shell_prenorm_eq hD₂ heps₂ C₂ Γ₂ B₁ x horth
  have hwβ' : inner ℝ w₂ β = 0 := by
    dsimp only [β]
    rw [real_inner_smul_right, hwβ, mul_zero]
  have hnorm_sum : ‖C₂ (B₁ x)‖ ^ 2 =
      ‖C₂ (oddPart B₁ x)‖ ^ 2 + ‖C₂ (evenPart B₁ x)‖ ^ 2 := by
    obtain ⟨hp, _⟩ := parity_decomposition B₁ x
    rw [hp, map_add, norm_add_sq_real, horth]
    ring
  have hbil :
      bilinearUnit w₂ u₂ d₂ v =
        (eps₂ + (‖C₂ (oddPart B₁ x)‖ ^ 2 + ‖C₂ (evenPart B₁ x)‖ ^ 2) / D₂)⁻¹ •
          bilinearUnit w₂ u₂ d₂ (Γ₂ (C₂ (oddPart B₁ x))) := by
    dsimp only [v]
    unfold bilinearUnit
    rw [real_inner_smul_right, real_inner_smul_right, smul_smul]
    congr 1
    have hσ2 : σ ^ 2 = eps₂ + (‖C₂ (oddPart B₁ x)‖ ^ 2 + ‖C₂ (evenPart B₁ x)‖ ^ 2) / D₂ := by
      dsimp only [σ]
      rw [normScale_sq hD₂ heps₂, hnorm_sum]
    rw [← hσ2]
    ring
  have hre :
      (B₁ x + gluWrite (gatedAct ψ₂) w₂ u₂ d₂ (prenormVec D₂ eps₂ C₂ Γ₂ (B₁ x))) +
        (B₁ (-x) + gluWrite (gatedAct ψ₂) w₂ u₂ d₂ (prenormVec D₂ eps₂ C₂ Γ₂ (B₁ (-x)))) =
      (B₁ x + B₁ (-x)) +
        (gluWrite (gatedAct ψ₂) w₂ u₂ d₂ (v + β) +
          gluWrite (gatedAct ψ₂) w₂ u₂ d₂ (-v + β)) := by
    rw [hpos, hneg]
    abel
  rw [hre, antipodal_sum_eq_two_evenPart, ← hbil, add_assoc]
  congr 1
  unfold gluWrite gatedAct bilinearUnit
  rw [inner_add_right, inner_add_right, inner_add_right, inner_add_right,
    inner_neg_right, inner_neg_right, hwβ', add_zero, add_zero, ← add_smul, ← add_smul]
  congr 1
  have hsum := hψ₂ (inner ℝ w₂ v)
  have hsub := unitSumGate_sub_neg hψ₂ (inner ℝ w₂ v)
  calc
    inner ℝ w₂ v * ψ₂ (inner ℝ w₂ v) * (inner ℝ u₂ v + inner ℝ u₂ β) +
        -(inner ℝ w₂ v) * ψ₂ (-(inner ℝ w₂ v)) * (-(inner ℝ u₂ v) + inner ℝ u₂ β)
      = inner ℝ w₂ v * inner ℝ u₂ v * (ψ₂ (inner ℝ w₂ v) + ψ₂ (-(inner ℝ w₂ v))) +
          inner ℝ w₂ v * inner ℝ u₂ β * (ψ₂ (inner ℝ w₂ v) - ψ₂ (-(inner ℝ w₂ v))) := by ring
    _ = inner ℝ w₂ v * inner ℝ u₂ v * 1 +
          inner ℝ w₂ v * inner ℝ u₂ β * oddGateFactor ψ₂ (inner ℝ w₂ v) := by rw [hsum, hsub]
    _ = inner ℝ w₂ v * inner ℝ u₂ v +
          inner ℝ w₂ v * inner ℝ u₂ β * oddGateFactor ψ₂ (inner ℝ w₂ v) := by rw [mul_one]

/-- Helper: `oddGateFactor sigmoid z ≠ 0` whenever `z ≠ 0`. -/
theorem oddGateFactor_sigmoid_ne_zero {z : ℝ} (hz : z ≠ 0) :
    oddGateFactor sigmoid z ≠ 0 := by
  intro h0
  have hhalf : sigmoid z = 1 / 2 := (oddGateFactor_eq_zero_iff sigmoid z).mp h0
  unfold sigmoid at hhalf
  have hden : 1 + Real.exp (-z) ≠ 0 := by positivity
  have hexp : Real.exp (-z) = 1 := by
    have hmul := congrArg (fun a => a * (1 + Real.exp (-z))) hhalf
    rw [inv_mul_cancel₀ hden] at hmul
    linarith
  have hnz : -z = 0 := Real.exp_injective (hexp.trans Real.exp_zero.symm)
  exact hz (neg_eq_zero.mp hnz)

/-- Strict non-vanishing of the Depth-2 orthogonal-shell SwiGLU obstruction:
at any orthogonal-shell point where the Layer-2 gate sees nonzero odd signal
`⟪w₂, Γ₂ (C₂ O₁(x))⟫ ≠ 0`, the Layer-2 up-read sees nonzero projected even signal
`⟪u₂, Γ₂ (C₂ E₁(x))⟫ ≠ 0`, and `d₂ ≠ 0`, the Layer-2 SwiGLU odd-gate radical residual is
strictly nonzero. -/
theorem depth2_orthogonal_shell_swiglu_obstruction {D₂ eps₂ : ℝ} (hD₂ : 0 < D₂) (heps₂ : 0 < eps₂)
    (C₂ Γ₂ : E →ₗ[ℝ] E) {w₂ u₂ d₂ : E} (hd₂ : d₂ ≠ 0)
    (B₁ : E → E) (x : E)
    (hwO : inner ℝ w₂ (Γ₂ (C₂ (oddPart B₁ x))) ≠ 0)
    (huE : inner ℝ u₂ (Γ₂ (C₂ (evenPart B₁ x))) ≠ 0) :
    let σ := normScale D₂ eps₂ (C₂ (B₁ x))
    let v := σ⁻¹ • Γ₂ (C₂ (oddPart B₁ x))
    let β := σ⁻¹ • Γ₂ (C₂ (evenPart B₁ x))
    ((inner ℝ w₂ v * inner ℝ u₂ β) * oddGateFactor sigmoid (inner ℝ w₂ v)) • d₂ ≠ 0 := by
  intro σ v β
  have hσ_ne : σ⁻¹ ≠ 0 := inv_ne_zero (normScale_pos hD₂ heps₂ (C₂ (B₁ x))).ne'
  have hwv : inner ℝ w₂ v ≠ 0 := by
    dsimp only [v]
    rw [real_inner_smul_right]
    exact mul_ne_zero hσ_ne hwO
  have huβ : inner ℝ u₂ β ≠ 0 := by
    dsimp only [β]
    rw [real_inner_smul_right]
    exact mul_ne_zero hσ_ne huE
  exact smul_ne_zero
    (mul_ne_zero (mul_ne_zero hwv huβ) (oddGateFactor_sigmoid_ne_zero hwv)) hd₂

/-- Any nondegenerate SwiGLU unit (`w₂ ≠ 0, d₂ ≠ 0`) with an even bias satisfying `⟪u₂, β₀⟫ ≠ 0`
admits a concrete Layer-1 input `x` producing a strictly nonzero shift-bias odd-gate residual. -/
theorem depth2_shift_bias_swiglu_witness {D₂ eps₂ : ℝ} (hD₂ : 0 < D₂) (heps₂ : 0 < eps₂)
    {β₀ w₂ u₂ d₂ : E} (hw₂ : w₂ ≠ 0) (hd₂ : d₂ ≠ 0) (huβ : inner ℝ u₂ β₀ ≠ 0) :
    ∃ x : E,
      ((inner ℝ w₂ (prenormVec D₂ eps₂ LinearMap.id LinearMap.id x) * inner ℝ u₂ β₀) *
        oddGateFactor sigmoid (inner ℝ w₂ (prenormVec D₂ eps₂ LinearMap.id LinearMap.id x))) • d₂ ≠ 0 :=
  shifted_prenorm_swiglu_odd_residual_ne_zero hD₂ heps₂ hw₂ hd₂ huβ

end OrthogonalShellObstruction

section ArbitraryDepthPenetration

variable {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Sequential composition of an arbitrary finite list of residual blocks `[f₁, …, f_L]`. -/
def evalBlockList : List (E → E) → E → E
  | [], x => x
  | f :: fs, x => evalBlockList fs (f x)

omit [InnerProductSpace ℝ E] in
/-- Composing any finite list of purely odd layers (`∀ y, f(-y) = -f(y)`) yields an odd map. -/
theorem evalBlockList_odd : ∀ (fs : List (E → E)),
    (∀ f ∈ fs, ∀ y : E, f (-y) = -f y) →
    ∀ x : E, evalBlockList fs (-x) = -evalBlockList fs x
  | [], _, x => rfl
  | f :: fs, hodd, x => by
    have hf : ∀ y, f (-y) = -f y := hodd f (List.mem_cons_self ..)
    have hfs : ∀ g ∈ fs, ∀ y, g (-y) = -g y := fun g hg => hodd g (List.mem_cons_of_mem f hg)
    simp only [evalBlockList, hf x]
    exact evalBlockList_odd fs hfs (f x)

/-- Every bias-free `prenormVec` block is odd. -/
theorem prenormVec_isOdd (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) :
    ∀ y : E, prenormVec D eps C Γ (-y) = -prenormVec D eps C Γ y :=
  prenormVec_neg D eps C Γ

/-- Arbitrary-depth `L` odd-layer penetration law:
radical-free antipodal triple cancellation penetrates identically through any depth-`L` stack `fs`
of purely odd layers into the first bias-free Pre-Norm `UnitSumGate` residual block `B_L`:
`B_L(evalBlockList fs x) + B_L(evalBlockList fs (-x)) = (ε + ‖C (evalBlockList fs x)‖² / D)⁻¹ • bilinearMLP(Γ (C (evalBlockList fs x)))`. -/
theorem odd_chain_prenorm_glu_antipodal_collapse {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps)
    (C Γ : E →ₗ[ℝ] E) (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → E) (fs : List (E → E))
    (hodd : ∀ f ∈ fs, ∀ y : E, f (-y) = -f y) (x : E) :
    prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (evalBlockList fs x) +
        prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (evalBlockList fs (-x)) =
      (eps + ‖C (evalBlockList fs x)‖ ^ 2 / D)⁻¹ •
        bilinearMLP s w u d (Γ (C (evalBlockList fs x))) := by
  rw [evalBlockList_odd fs hodd x]
  exact prenorm_glu_residual_antipodal_collapse hD heps C Γ s hψ w u d (evalBlockList fs x)

/-- First-even-layer obstruction horizon:
if a depth-`L` odd prefix `fs` is followed by a layer `B_mid` with even part `E_mid` and then a
Pre-Norm layer with centering `C_next`, the cross-norm splitting at the very next normalization
equals `4 * ⟪C_next (oddPart B_mid (evalBlockList fs x)), C_next (evenPart B_mid (evalBlockList fs x))⟫`. -/
theorem odd_prefix_first_even_cross_norm_splitting (C_next : E →ₗ[ℝ] E)
    (fs : List (E → E)) (hodd : ∀ f ∈ fs, ∀ y : E, f (-y) = -f y)
    (B_mid : E → E) (x : E) :
    ‖C_next (B_mid (evalBlockList fs x))‖ ^ 2 - ‖C_next (B_mid (evalBlockList fs (-x)))‖ ^ 2 =
      4 * inner ℝ (C_next (oddPart B_mid (evalBlockList fs x)))
        (C_next (evenPart B_mid (evalBlockList fs x))) := by
  rw [evalBlockList_odd fs hodd x]
  exact depth2_cross_norm_splitting C_next B_mid (evalBlockList fs x)

end ArbitraryDepthPenetration

end Depth2ParityObstruction

end

end StandaloneProofs.MechanisticInterpretability.RankOnePhaseRetrievalAndGrassmannSylvesterTomography
