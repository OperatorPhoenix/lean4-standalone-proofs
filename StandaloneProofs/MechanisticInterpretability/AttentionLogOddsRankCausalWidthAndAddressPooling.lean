import Mathlib

/-!
# Attention Log-Odds Rank, Causal Width, Feature Extrapolation, Reversible Address Pooling, Scalar Readout Fibers, and Preconditioned Certification

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
unifying the exact algebraic, rank-completion, information-theoretic, and numerical-stability theory
of finite softmax attention heads:

1. **Part I — Unrestricted, Causal, Fixed-Feature, and Tied Attention Head Width:**
   - Exact matrix factorization rank characterization (`rank_le_iff_factor`) and row-softmax log-shift
     recovery (`softmax_eq_iff_log_shift`).
   - Exact minimum query/key width from reference-anchored log-odds rank
     (`attention_width_iff_log_odds_rank`), key-bias width from anchored four-corner rank
     (`attention_key_bias_width_iff_four_corner_rank`), and realization of every width
     (`exact_width_all_dimensions`).
   - Lower-triangular minimum-rank completion via restricted column-tail pivots
     (`triangular_completion_iff`) and exact causal dot-product attention head width
     (`causal_attention_width_iff`).
   - Fixed-feature projected attention width via range, kernel, and rank tests
     (`fixed_matrix_factor_iff`, `projected_attention_width_iff`).
   - Tied query-key Gram factorizability (`gram_factor_iff_psd_rank`, `tied_attention_width_iff`)
     and complete nonnegative constant-offset Gram fiber characterization at minimal and surplus
     widths (`minimal_gram_identifiability`, `full_gram_fiber`).

2. **Part II — Calibration Cross Gauge, Observation Cost, Feature Extrapolation, and Sparse Observation:**
   - Unique `GL(d)` gauge identification and full rectangular table determination from a nonsingular
     calibration cross (`cross_iff_unique_gauge`, `cross_determines_table`).
   - Indispensability of every cell in a nonsingular calibration cross for rank-`d` identification
     (`determines_pivot_source_iff_contains_cross`).
   - Separating dual functionals (`separating_vector`), bilinear interpolation (`interpolate`),
     rank-one indistinguishability outside the observed feature spans (`indistinguishable_rank_one`),
     and universal held-out extrapolability equivalence (`observational_extrapolability_iff`).
   - Full attainable range of a held-out scalar contrast on a rank-capped observational fiber
     (`specific_fiber_range`), saturated bordered-corner rigidity (`saturated_bordered_corner`), and
     unique completion of a three-key attention row from a saturated log-odds border
     (`normalized_three_key_row_from_ratios`, `row_unique_of_saturated_log_odds_border`).
   - Rank-`2d` difference characterization (`rank_le_double_iff_difference`) and general linear-roster
     sparse identifiability nullspace criterion (`sparse_score_iff_nullspace`).

3. **Part III — Reversible & Masked Address Pooling, Pooled/Pre-Norm Compilers, and Projected/Quantitative OV Pooling:**
   - Exact unmasked reversible address pooling iff vanishing four-corner interactions iff refining
     reference-centered key signatures (`reversiblePool_iff_fourCorner`,
     `reversiblePool_iff_refines_signature`, `native_qk_pool_iff`).
   - General proportional-column criterion for deterministic reverse channels
     (`deterministic_reverse_iff_proportional`), masked softmax pooling iff identical visibility
     supports and common-support four-corner vanishing (`masked_reverse_iff_support_and_fourCorner`),
     and strict injectivity rigidity of full causal triangular tables
     (`full_causal_reverse_iff_injective`).
   - Explicit representative-head compilation with row-stochastic fiber-supported value mixing
     (`valueMix_stochastic`, `representative_head_value_exact`,
     `exists_compiled_head_iff_fourCorner`).
   - Finite basis pullback certification for pre-norm attention sites on all internal residual states
     (`prenorm_basis_iff_compiled_head`) and exact attained antipodal ball oscillation
     (`prenorm_logodds_ball_oscillation`).
   - Exact pooling equivalence under affinely independent realized projected values
     (`projected_value_pool_iff_fourCorner`), two-coordinate minor affine-independence certification
     (`three_values_independent_of_minor`), and quantitative two-row residual-write error floor
     (`two_row_write_error_floor`).

4. **Part IV — Aggregate Multi-Head Write Identifiability, Native Softmax Sign Obstruction, and Scalar Readout Fibers:**
   - Single-write multi-head probability recovery under injective output projection and affinely
     independent values (`fixed_value_aggregate_iff`), equivalence of strictly positive probability
     injectivity with trivial zero-mass kernel (`positive_probabilities_iff_zero_mass_kernel`),
     joint contrast independence (`aggregate_kernel_iff_contrast_independent`,
     `positive_probabilities_iff_contrast_independent`), and coordinate lower bound `h * k ≤ m`
     (`minimum_observable_coordinates`).
   - Exact finite sign-vector obstruction for uniform-bias native fixed-key softmax row
     identifiability (`uniform_bias_identifiability_iff_no_sign_witness`).
   - Exponential Chebyshev cardinality bound and prescribed maximal fibers for scalar attention
     readouts (`level_at_n_queries_forces_constant`, `every_maximal_fiber_realized`,
     `compiled_affine_read_has_prescribed_fiber`).
   - Three-address fixed-bias scalar attention aliasing at strict middle extrema
     (`extremum_alias_at_every_step`) and exact monotone-nonconstant identifiability equivalence
     (`identified_iff_monotone_nonconstant`).

5. **Part V — Preconditioned Attention Certification and Aggregate Decoder Gain:**
   - Certified nonsingularity of a score minor throughout an entrywise `ℓ∞` perturbation box from an
     approximate inverse preconditioner (`det_ne_zero_of_preconditioned_budget`).
   - Certified `ℓ∞` inverse decoder gain `‖x‖∞ ≤ K e / (1 - η)` from a preconditioned residual
     bound (`preconditioned_inverse_gain`).

## Prior Art & Attribution
- **Low-Rank Attention Bottlenecks & Softmax Factorization:**
  - **Srinadh Bhojanapalli, Chulhee Yun, Ankit Singh Rawat, Sashank J. Reddi & Sanjiv Kumar**,
    "Low-Rank Bottleneck in Multi-head Attention Models," *ICML 2020* (low-rank constraints on
    dot-product attention heads and representation capacity).
  - **Zhilin Yang, Zihang Dai, Ruslan Salakhutdinov & William W. Cohen**,
    "Breaking the Softmax Bottleneck: A High-Rank RNN Language Model," *ICLR 2018* (row-shift
    minimum-rank characterization of the softmax bottleneck).
- **Partial Matrix Completion & Triangular Rank Extension:**
  - **Robert Grone, Charles R. Johnson, Eduardo M. Sá & Henry Wolkowicz**,
    "Positive definite completions of partial Hermitian matrices," *Linear Algebra and its
    Applications* 58:109–124, 1984 (foundational partial matrix completion theory).
  - **Hugo J. Woerdeman**, *Matrix and Operator Extensions*, CWI Tract 68, Centrum voor Wiskunde en
    Informatica, 1989 (lower-triangular minimum-rank matrix completion).
- **Transformer Circuits, QK/OV Factorizations & Information Sufficiency:**
  - **Nelson Elhage, Neel Nanda, Catherine Olsson, Tom Henighan, Nicholas Joseph, Ben Mann, Amanda
    Askell, Yuntao Bai, Anna Chen, Tom Conerly, Nova DasSarma, Dawn Drain, Deep Ganguli, Zac
    Hatfield-Dodds, Danny Hernandez, Andy Jones, Jackson Kernion, Liane Lovitt, Kamal Ndousse, Dario
    Amodei, Tom Brown, Jack Clark, Jared Kaplan, Sam McCandlish & Chris Olah**, "A Mathematical
    Framework for Transformer Circuits," *Transformer Circuits Thread*, 2021 (QK/OV decomposition of
    attention heads and residual-stream linear writes).
  - **David Blackwell**, "Equivalent Comparisons of Experiments," *Annals of Mathematical
    Statistics* 24(2):265–272, 1953 (garbling order and stochastic sufficiency of finite channels).
- **Exponential Maps & Chebyshev Systems:**
  - **Stefan Müller, Elisabeth Feliu, Georg Regensburger, Carsten Conradi, Anne Shiu & Alicia
    Dickenstein**, "Sign Conditions for Injectivity of Generalized Polynomial Maps with Applications
    to Chemical Reaction Networks and Real Algebraic Geometry," *Foundations of Computational
    Mathematics* 16:69–97, 2016 (arXiv:1311.5493) (sign-vector injectivity for exponential maps).
  - **Samuel Karlin & William J. Studden**, *Tchebycheff Systems: With Applications in Analysis and
    Statistics*, Interscience Publishers, 1966 (Chebyshev property of real exponential families).

## Scope & Non-Claims
- **Exact Finite-Dimensional Scope:** Every theorem in this file is proved over exact real
  arithmetic (`ℝ`) or an arbitrary field `𝕜` for finite query/key/head index sets and
  finite-dimensional real vector or inner-product spaces.
- **Single-Head / Single-Site Exactness:** The width, completion, pooling, compiler, fiber, and
  value-identifiability equivalences apply to one exact attention layer or fixed linear aggregate
  write; they do not claim end-to-end identifiability across multi-layer nonlinear residual stacks
  or approximate finite-precision floating-point training dynamics beyond the explicit perturbation
  radius and gain bounds in Part V.
- **No Empirical Claims:** Zero learned weights, checkpoints, or empirical benchmarks appear in
  this file; all statements are pure mathematical laws and sharp algebraic equivalences.
-/

set_option autoImplicit false

namespace StandaloneProofs.MechanisticInterpretability.AttentionLogOddsRankCausalWidthAndAddressPooling

open scoped BigOperators Matrix

/-! ## Section 0: Foundational Primitives -/

section FoundationalPrimitives

/-! ### 0.1 Row-Softmax and Four-Corner Interactions -/

/-- Row-wise softmax `A_{ij} = exp(L_{ij}) / ∑_k exp(L_{ik})`. -/
noncomputable def rowSoftmax {Q K : Type*} [Fintype K] (L : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  Real.exp (L i j) / ∑ k : K, Real.exp (L i k)

/-- Alternating 2×2 four-corner interaction of a matrix `M`. -/
def fourCorner {Q K : Type*} (M : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) : ℝ :=
  M i₁ j₁ - M i₁ j₂ - M i₂ j₁ + M i₂ j₂

theorem rowSoftmax_denom_pos {Q K : Type*} [Fintype K] [Nonempty K]
    (L : Q → K → ℝ) (i : Q) :
    0 < ∑ k : K, Real.exp (L i k) :=
  Finset.sum_pos (fun k _ => Real.exp_pos (L i k)) Finset.univ_nonempty

theorem rowSoftmax_pos {Q K : Type*} [Fintype K] [Nonempty K]
    (L : Q → K → ℝ) (i : Q) (j : K) :
    0 < rowSoftmax L i j :=
  div_pos (Real.exp_pos (L i j)) (rowSoftmax_denom_pos L i)

theorem rowSoftmax_sum_one {Q K : Type*} [Fintype K] [Nonempty K]
    (L : Q → K → ℝ) (i : Q) :
    ∑ j : K, rowSoftmax L i j = 1 := by
  unfold rowSoftmax
  rw [← Finset.sum_div]
  exact div_self (rowSoftmax_denom_pos L i).ne'

theorem log_rowSoftmax {Q K : Type*} [Fintype K] [Nonempty K]
    (L : Q → K → ℝ) (i : Q) (j : K) :
    Real.log (rowSoftmax L i j) = L i j - Real.log (∑ k : K, Real.exp (L i k)) := by
  unfold rowSoftmax
  rw [Real.log_div (Real.exp_pos _).ne' (rowSoftmax_denom_pos L i).ne', Real.log_exp]

/-- Exact row-softmax shift equivalence: two logit matrices produce identical row-softmax tables
iff they differ by a query-dependent row shift. -/
theorem rowSoftmax_eq_iff {Q K : Type*} [Fintype K] [Nonempty K]
    (L L' : Q → K → ℝ) :
    rowSoftmax L = rowSoftmax L' ↔ ∃ r : Q → ℝ, ∀ i j, L' i j = L i j + r i := by
  constructor
  · intro heq
    refine ⟨fun i => Real.log (∑ k : K, Real.exp (L' i k)) - Real.log (∑ k : K, Real.exp (L i k)),
      ?_⟩
    intro i j
    have hij : rowSoftmax L i j = rowSoftmax L' i j := congrFun (congrFun heq i) j
    have hlog : Real.log (rowSoftmax L i j) = Real.log (rowSoftmax L' i j) := congrArg Real.log hij
    rw [log_rowSoftmax, log_rowSoftmax] at hlog
    linarith
  · rintro ⟨r, hr⟩
    funext i j
    unfold rowSoftmax
    simp_rw [hr, Real.exp_add, ← Finset.sum_mul]
    rw [mul_div_mul_right _ _ (Real.exp_pos (r i)).ne']

/-- Log-softmax four-corner invariance: row-normalizers cancel around every 2×2 square. -/
theorem log_rowSoftmax_fourCorner_eq {Q K : Type*} [Fintype K] [Nonempty K]
    (L : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) :
    fourCorner (fun i j => Real.log (rowSoftmax L i j)) i₁ i₂ j₁ j₂ =
      fourCorner L i₁ i₂ j₁ j₂ := by
  unfold fourCorner
  simp_rw [log_rowSoftmax]
  ring

/-! ### 0.2 Linear-Map Rank Subadditivity -/

/-- Subadditivity of linear-map rank: `rank (A + B) ≤ rank A + rank B`. -/
theorem finrank_range_add_le {E₀ E₁ : Type*}
    [AddCommGroup E₀] [Module ℝ E₀] [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    (A B : E₀ →ₗ[ℝ] E₁) :
    Module.finrank ℝ (LinearMap.range (A + B)) ≤
      Module.finrank ℝ (LinearMap.range A) + Module.finrank ℝ (LinearMap.range B) := by
  have hsub : LinearMap.range (A + B) ≤ LinearMap.range A ⊔ LinearMap.range B := by
    rintro y ⟨x, rfl⟩
    exact Submodule.add_mem_sup ⟨x, rfl⟩ ⟨x, rfl⟩
  have h1 : Module.finrank ℝ (LinearMap.range (A + B)) ≤
      Module.finrank ℝ (↥(LinearMap.range A ⊔ LinearMap.range B)) :=
    Submodule.finrank_mono hsub
  have h2 := Submodule.finrank_sup_add_finrank_inf_eq (LinearMap.range A) (LinearMap.range B)
  omega

/-! ### 0.3 Finite Stochastic Channels and Posterior Reversibility -/

/-- A finite row-stochastic channel `K : X → Y → ℝ`. -/
def IsStochasticChannel {X Y : Type*} [Fintype Y] (K : X → Y → ℝ) : Prop :=
  ∀ x : X, (∀ y : Y, 0 ≤ K x y) ∧ ∑ y : Y, K x y = 1

/-- Matrix composition `(K * G)(x, z) = ∑_y K(x, y) G(y, z)` of two finite channels. -/
def channelComp {X Y Z : Type*} [Fintype Y] (K : X → Y → ℝ) (G : Y → Z → ℝ)
    (x : X) (z : Z) : ℝ :=
  ∑ y : Y, K x y * G y z

/-- Deterministic post-processing map `π : Y → Z` as a `0/1`-valued row-stochastic kernel. -/
def detGarbling {Y Z : Type*} [DecidableEq Z] (π : Y → Z) (y : Y) (z : Z) : ℝ :=
  if π y = z then 1 else 0

/-- Predictive output mass `∑_x μ(x) K(x, y)` under positive weights `μ`. -/
def outputMass {X Y : Type*} [Fintype X] (μ : X → ℝ) (K : X → Y → ℝ) (y : Y) : ℝ :=
  ∑ x : X, μ x * K x y

theorem channelComp_isStochasticChannel {X Y Z : Type*} [Fintype Y] [Fintype Z]
    {K : X → Y → ℝ} {G : Y → Z → ℝ}
    (hK : IsStochasticChannel K) (hG : IsStochasticChannel G) :
    IsStochasticChannel (channelComp K G) := by
  intro x
  refine ⟨fun z => Finset.sum_nonneg (fun y _ => mul_nonneg ((hK x).1 y) ((hG y).1 z)), ?_⟩
  unfold channelComp
  rw [Finset.sum_comm]
  simp_rw [← Finset.mul_sum, (hG _).2, mul_one]
  exact (hK x).2

theorem detGarbling_isStochasticChannel {Y Z : Type*} [Fintype Z] [DecidableEq Z]
    (π : Y → Z) :
    IsStochasticChannel (detGarbling π) := by
  intro y
  refine ⟨fun z => by unfold detGarbling; split_ifs <;> norm_num, ?_⟩
  simp [detGarbling]

private theorem outputMass_comp {X Y Z : Type*} [Fintype X] [Fintype Y]
    (μ : X → ℝ) (K : X → Y → ℝ) (G : Y → Z → ℝ) (z : Z) :
    outputMass μ (channelComp K G) z = ∑ y : Y, outputMass μ K y * G y z := by
  unfold outputMass channelComp
  simp only [Finset.mul_sum, Finset.sum_mul, mul_assoc]
  rw [Finset.sum_comm]

private theorem outputMass_nonneg {X Y : Type*} [Fintype X] [Fintype Y]
    (μ : X → ℝ) (hμ : ∀ x, 0 < μ x) {K : X → Y → ℝ} (hK : IsStochasticChannel K) (y : Y) :
    0 ≤ outputMass μ K y :=
  Finset.sum_nonneg fun x _ => mul_nonneg (hμ x).le ((hK x).1 y)

private theorem weighted_entry_eq_zero_of_outputMass_zero {X Y : Type*} [Fintype X] [Fintype Y]
    (μ : X → ℝ) (hμ : ∀ x, 0 < μ x) {K : X → Y → ℝ} (hK : IsStochasticChannel K)
    {y : Y} (hy : outputMass μ K y = 0) (x : X) :
    μ x * K x y = 0 :=
  (Finset.sum_eq_zero_iff_of_nonneg (s := Finset.univ)
    fun i _ => mul_nonneg (hμ i).le ((hK i).1 y)).mp hy x (Finset.mem_univ _)

private noncomputable def posPartValue {X Y : Type*} [Fintype X] [Fintype Y]
    (μ : X → ℝ) (K : X → Y → ℝ) (f : X → ℝ) : ℝ :=
  ∑ y : Y, max (∑ x : X, μ x * K x y * f x) 0

private theorem max_sum_zero_le {Y : Type*} [Fintype Y] (a : Y → ℝ) :
    max (∑ y : Y, a y) 0 ≤ ∑ y : Y, max (a y) 0 :=
  max_le (Finset.sum_le_sum fun _ _ => le_max_left _ _)
    (Finset.sum_nonneg fun _ _ => le_max_right _ _)

private theorem posPartValue_comp_le {X Y Z : Type*} [Fintype X] [Fintype Y] [Fintype Z]
    (μ : X → ℝ) (K : X → Y → ℝ) {G : Y → Z → ℝ} (hG : IsStochasticChannel G) (f : X → ℝ) :
    posPartValue μ (channelComp K G) f ≤ posPartValue μ K f := by
  let s : Y → ℝ := fun y => ∑ x : X, μ x * K x y * f x
  have hscore (z : Z) : ∑ x : X, μ x * channelComp K G x z * f x = ∑ y : Y, s y * G y z := by
    simp only [s, channelComp, Finset.mul_sum, Finset.sum_mul]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring
  calc
    posPartValue μ (channelComp K G) f
        = ∑ z : Z, max (∑ y : Y, s y * G y z) 0 := by
          unfold posPartValue
          exact Finset.sum_congr rfl fun z _ => by rw [hscore z]
    _ ≤ ∑ z : Z, ∑ y : Y, max (s y * G y z) 0 :=
          Finset.sum_le_sum fun z _ => max_sum_zero_le _
    _ = ∑ z : Z, ∑ y : Y, max (s y) 0 * G y z :=
          Finset.sum_congr rfl fun z _ => Finset.sum_congr rfl fun y _ => by
            rw [max_mul_of_nonneg _ _ ((hG y).1 z), zero_mul]
    _ = ∑ y : Y, max (s y) 0 * ∑ z : Z, G y z := by
          rw [Finset.sum_comm]
          exact Finset.sum_congr rfl fun y _ => (Finset.mul_sum ..).symm
    _ = posPartValue μ K f := by
          unfold posPartValue
          exact Finset.sum_congr rfl fun y _ => by rw [(hG y).2, mul_one]

/-- Two fine observations may contribute to the same coarse output under a reversible garbling
precisely when their positive-mass posterior distributions agree. -/
theorem reverse_iff_common_posteriors {X Y Z : Type*} [Fintype X] [Fintype Y] [Nonempty Y]
    [Fintype Z] (μ : X → ℝ) (hμ : ∀ x, 0 < μ x)
    {K : X → Y → ℝ} {G : Y → Z → ℝ} (hK : IsStochasticChannel K) (hG : IsStochasticChannel G) :
    (∃ R : Z → Y → ℝ, IsStochasticChannel R ∧ channelComp (channelComp K G) R = K) ↔
      ∀ z y y', 0 < G y z → 0 < G y' z → 0 < outputMass μ K y →
        0 < outputMass μ K y' → ∀ x,
          μ x * K x y / outputMass μ K y = μ x * K x y' / outputMass μ K y' := by
  classical
  constructor
  · rintro ⟨R, hR, hrec⟩ z y y' hgy hgy' hmy hmy' x
    let C := channelComp K G
    have hmCz : 0 < outputMass μ C z := by
      rw [outputMass_comp]
      exact lt_of_lt_of_le (mul_pos hmy hgy)
        (Finset.single_le_sum (fun u _ => mul_nonneg (outputMass_nonneg μ hμ hK u) ((hG u).1 z))
          (Finset.mem_univ y))
    let t : ℝ := μ x * C x z / outputMass μ C z
    let f : X → ℝ := fun i => (if i = x then (1 : ℝ) else 0) - t
    have hval_eq : posPartValue μ C f = posPartValue μ K f := by
      apply le_antisymm (posPartValue_comp_le μ K hG f)
      simpa only [C, hrec] using posPartValue_comp_le μ C hR f
    let s : Y → ℝ := fun u => ∑ i : X, μ i * K i u * f i
    have hs_eval (u : Y) : s u = μ x * K x u - outputMass μ K u * t := by
      simp [s, f, mul_sub, mul_ite, Finset.sum_sub_distrib, outputMass, Finset.sum_mul]
    have hscore (w : Z) : ∑ i : X, μ i * C i w * f i = ∑ u : Y, s u * G u w := by
      simp only [s, C, channelComp, Finset.mul_sum, Finset.sum_mul]
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring
    have hD_nonneg (w : Z) :
        0 ≤ (∑ u : Y, max (s u) 0 * G u w) - max (∑ u : Y, s u * G u w) 0 := by
      have hre : (∑ u : Y, max (s u) 0 * G u w) = ∑ u : Y, max (s u * G u w) 0 :=
        Finset.sum_congr rfl fun u _ => by rw [max_mul_of_nonneg _ _ ((hG u).1 w), zero_mul]
      rw [hre]
      exact sub_nonneg.mpr (max_sum_zero_le _)
    have hD_sum :
        ∑ w : Z, ((∑ u : Y, max (s u) 0 * G u w) - max (∑ u : Y, s u * G u w) 0) = 0 := by
      rw [Finset.sum_sub_distrib]
      have h1 : (∑ w : Z, ∑ u : Y, max (s u) 0 * G u w) = posPartValue μ K f := by
        rw [Finset.sum_comm]
        unfold posPartValue
        refine Finset.sum_congr rfl fun u _ => ?_
        rw [← Finset.mul_sum, (hG u).2, mul_one]
      have h2 : (∑ w : Z, max (∑ u : Y, s u * G u w) 0) = posPartValue μ C f := by
        unfold posPartValue
        exact Finset.sum_congr rfl fun w _ => by rw [hscore w]
      rw [h1, h2, hval_eq, sub_self]
    have hDz : (∑ u : Y, max (s u) 0 * G u z) - max (∑ u : Y, s u * G u z) 0 = 0 :=
      (Finset.sum_eq_zero_iff_of_nonneg fun w _ => hD_nonneg w).mp hD_sum z (Finset.mem_univ z)
    have hsum_zero : ∑ u : Y, s u * G u z = 0 := by
      rw [← hscore z]
      have hC_eval : ∑ i : X, μ i * C i z * f i = μ x * C x z - outputMass μ C z * t := by
        simp [f, mul_sub, mul_ite, Finset.sum_sub_distrib, outputMass, Finset.sum_mul]
      rw [hC_eval]
      dsimp only [t]
      field_simp [hmCz.ne']
      ring
    have hpos_sum_zero : ∑ u : Y, max (s u * G u z) 0 = 0 := by
      have hre : (∑ u : Y, max (s u * G u z) 0) = ∑ u : Y, max (s u) 0 * G u z :=
        Finset.sum_congr rfl fun u _ => by rw [max_mul_of_nonneg _ _ ((hG u).1 z), zero_mul]
      rw [hre]
      rw [hsum_zero, max_self, sub_zero] at hDz
      exact hDz
    have hnonpos (u : Y) : s u * G u z ≤ 0 := by
      have hm0 : max (s u * G u z) 0 = 0 :=
        (Finset.sum_eq_zero_iff_of_nonneg fun v _ => le_max_right _ _).mp hpos_sum_zero u
          (Finset.mem_univ u)
      exact le_of_le_of_eq (le_max_left _ _) hm0
    have hzero_term (u : Y) : s u * G u z = 0 :=
      (Finset.sum_eq_zero_iff_of_nonpos fun v _ => hnonpos v).mp hsum_zero u (Finset.mem_univ u)
    have hpost (u : Y) (hgu : 0 < G u z) (hmu : 0 < outputMass μ K u) :
        μ x * K x u / outputMass μ K u = t := by
      have hsu : s u = 0 := (mul_eq_zero.mp (hzero_term u)).resolve_right hgu.ne'
      rw [hs_eval u, sub_eq_zero] at hsu
      exact (div_eq_iff hmu.ne').mpr (by linarith)
    exact (hpost y hgy hmy).trans (hpost y' hgy' hmy').symm
  · intro hcommon
    let y₀ : Y := Classical.choice ‹Nonempty Y›
    let C := channelComp K G
    let R : Z → Y → ℝ := fun z y =>
      if outputMass μ C z = 0 then (if y = y₀ then 1 else 0)
      else outputMass μ K y * G y z / outputMass μ C z
    have hC : IsStochasticChannel C := channelComp_isStochasticChannel hK hG
    have hR : IsStochasticChannel R := by
      intro z
      by_cases hz : outputMass μ C z = 0
      · refine ⟨fun y => by simp only [R, if_pos hz]; split_ifs <;> norm_num, ?_⟩
        simp [R, hz]
      · refine ⟨fun y => ?_, ?_⟩
        · simp only [R, if_neg hz]
          exact div_nonneg (mul_nonneg (outputMass_nonneg μ hμ hK y) ((hG y).1 z))
            (outputMass_nonneg μ hμ hC z)
        · simp only [R, if_neg hz, ← Finset.sum_div, ← outputMass_comp]
          exact div_self hz
    refine ⟨R, hR, ?_⟩
    funext x y
    have hedge (z : Z) : C x z * R z y = K x y * G y z := by
      by_cases hz : outputMass μ C z = 0
      · have hCx : C x z = 0 :=
          (mul_eq_zero.mp (weighted_entry_eq_zero_of_outputMass_zero μ hμ hC hz x)).resolve_left
            (hμ x).ne'
        have hmyg : outputMass μ K y * G y z = 0 := by
          rw [outputMass_comp] at hz
          exact (Finset.sum_eq_zero_iff_of_nonneg fun u _ =>
            mul_nonneg (outputMass_nonneg μ hμ hK u) ((hG u).1 z)).mp hz y (Finset.mem_univ y)
        rw [hCx, zero_mul]
        rcases mul_eq_zero.mp hmyg with hmy | hgy
        · have hKx : K x y = 0 :=
            (mul_eq_zero.mp (weighted_entry_eq_zero_of_outputMass_zero μ hμ hK hmy x)).resolve_left
              (hμ x).ne'
          rw [hKx, zero_mul]
        · rw [hgy, mul_zero]
      · simp only [R, if_neg hz]
        have hscaled : μ x * (C x z * (outputMass μ K y * G y z)) =
            μ x * (K x y * G y z * outputMass μ C z) := by
          have h1 : μ x * (C x z * (outputMass μ K y * G y z)) =
              ∑ y' : Y, (μ x * K x y' * G y' z) * (outputMass μ K y * G y z) := by
            simp only [C, channelComp, Finset.mul_sum, Finset.sum_mul]
            exact Finset.sum_congr rfl fun _ _ => by ring
          have h2 : μ x * (K x y * G y z * outputMass μ C z) =
              ∑ y' : Y, (μ x * K x y * G y z) * (outputMass μ K y' * G y' z) := by
            rw [outputMass_comp]
            simp only [Finset.mul_sum]
            exact Finset.sum_congr rfl fun _ _ => by ring
          rw [h1, h2]
          refine Finset.sum_congr rfl fun y' _ => ?_
          rcases ((hG y).1 z).eq_or_lt with hgy0 | hgy
          · simp [← hgy0]
          rcases ((hG y').1 z).eq_or_lt with hgy'0 | hgy'
          · simp [← hgy'0]
          rcases (outputMass_nonneg μ hμ hK y).eq_or_lt with hmy0 | hmy
          · have hKx := weighted_entry_eq_zero_of_outputMass_zero μ hμ hK hmy0.symm x
            simp [← hmy0, hKx]
          rcases (outputMass_nonneg μ hμ hK y').eq_or_lt with hmy'0 | hmy'
          · have hKx' := weighted_entry_eq_zero_of_outputMass_zero μ hμ hK hmy'0.symm x
            simp [← hmy'0, hKx']
          have heq := (div_eq_div_iff hmy.ne' hmy'.ne').mp (hcommon z y y' hgy hgy' hmy hmy' x)
          linear_combination -heq * (G y z * G y' z)
        have hmul : C x z * (outputMass μ K y * G y z) = K x y * G y z * outputMass μ C z :=
          mul_left_cancel₀ (hμ x).ne' hscaled
        rw [← mul_div_assoc, hmul, mul_div_cancel_right₀ _ hz]
    change ∑ z : Z, C x z * R z y = K x y
    simp_rw [hedge, ← Finset.mul_sum, (hG y).2, mul_one]

/-! ### 0.4 Pre-Norm Normalization Primitives -/

/-- Pre-norm root-mean-square scale `σ(x) = √(ε + ‖x‖² / D)`. -/
noncomputable def normScale {E : Type*} [NormedAddCommGroup E] (D eps : ℝ) (x : E) : ℝ :=
  Real.sqrt (eps + ‖x‖ ^ 2 / D)

/-- Pre-norm normalized vector `ν(x) = σ(x)⁻¹ • x`. -/
noncomputable def normVec {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (D eps : ℝ) (x : E) : E :=
  (normScale D eps x)⁻¹ • x

/-- Bias-free pre-norm normalized activation `x ↦ Γ (C x / σ(C x))`. -/
noncomputable def prenormVec {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (x : E) : E :=
  Γ (normVec D eps (C x))

theorem normScale_pos {E : Type*} [NormedAddCommGroup E]
    {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x : E) :
    0 < normScale D eps x :=
  Real.sqrt_pos.mpr (by positivity)

theorem normScale_sq {E : Type*} [NormedAddCommGroup E]
    {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps) (x : E) :
    (normScale D eps x) ^ 2 = eps + ‖x‖ ^ 2 / D :=
  Real.sq_sqrt (by positivity)

theorem prenormVec_eq_inv_scale_smul {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (x : E) :
    prenormVec D eps C Γ x = (normScale D eps (C x))⁻¹ • Γ (C x) := by
  unfold prenormVec normVec
  rw [map_smul]

/-- Shell bound for normalized vectors: `‖x‖ ≤ R` implies `‖ν(x)‖² ≤ D R² / (ε D + R²)`. -/
theorem normVec_norm_sq_le_shell {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {D eps R : ℝ} (hD : 0 < D) (heps : 0 < eps) {x : E} (hR : ‖x‖ ≤ R) :
    ‖normVec D eps x‖ ^ 2 ≤ D * R ^ 2 / (eps * D + R ^ 2) := by
  have hs := normScale_pos hD heps x
  have hsq : ‖x‖ ^ 2 ≤ R ^ 2 := pow_le_pow_left₀ (norm_nonneg x) hR 2
  unfold normVec
  rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (inv_nonneg.mpr hs.le), mul_pow, inv_pow,
    normScale_sq hD heps.le x, inv_mul_eq_div, div_le_div_iff₀ (by positivity) (by positivity)]
  have hmul : (eps + ‖x‖ ^ 2 / D) * (D * R ^ 2) = eps * D * R ^ 2 + ‖x‖ ^ 2 * R ^ 2 := by
    field_simp [hD.ne']
  nlinarith [mul_pos hD heps]

/-! ### 0.5 Real Exponential Chebyshev System -/

/-- Exponentials of distinct real rates form a Chebyshev system on `ℝ`: if a linear combination of
`n` exponentials with distinct rates vanishes at `n` strictly increasing points, all coefficients
vanish. -/
theorem exponential_coefficients_zero {n : ℕ} (q k c : Fin n → ℝ)
    (hq : StrictMono q) (hk : Function.Injective k)
    (hz : ∀ i, ∑ j, c j * Real.exp (k j * q i) = 0) : ∀ j, c j = 0 := by
  induction n with
  | zero => intro j; exact Fin.elim0 j
  | succ n ih =>
    let rate (j : Fin (n + 1)) := k j - k 0
    let g (t : ℝ) := ∑ j, c j * Real.exp (rate j * t)
    let dg (t : ℝ) := ∑ j : Fin n, (c j.succ * rate j.succ) * Real.exp (rate j.succ * t)
    have hg (i : Fin (n + 1)) : g (q i) = 0 := by
      calc
        g (q i) = (∑ j, c j * Real.exp (k j * q i)) * Real.exp (-(k 0 * q i)) := by
          rw [Finset.sum_mul]
          apply Finset.sum_congr rfl
          intro j _
          rw [mul_assoc, ← Real.exp_add]
          congr 2
          dsimp [rate]
          ring
        _ = 0 := by rw [hz, zero_mul]
    have hd (t : ℝ) : HasDerivAt g (dg t) t := by
      have ht (j : Fin (n + 1)) : HasDerivAt (fun z => c j * Real.exp (rate j * z))
          ((c j * rate j) * Real.exp (rate j * t)) t := by
        simpa only [mul_assoc, mul_left_comm, mul_comm] using
          (HasDerivAt.const_mul (c j) (hasDerivAt_const_mul (x := t) (rate j)).exp)
      have hd' := HasDerivAt.fun_sum (u := Finset.univ) (fun j _ => ht j)
      simpa only [g, dg, Fin.sum_univ_succ (f := fun j => c j * rate j * Real.exp (rate j * t)),
        rate, sub_self, mul_zero, zero_mul, zero_add] using hd'
    have hr (i : Fin n) : ∃ t ∈ Set.Ioo (q i.castSucc) (q i.succ), dg t = 0 :=
      exists_hasDerivAt_eq_zero (hq (show i.castSucc < i.succ from Fin.castSucc_lt_succ))
        (continuous_iff_continuousAt.mpr (fun t => (hd t).continuousAt)).continuousOn
        ((hg _).trans (hg _).symm) (fun t _ => hd t)
    choose t hbetween hroots using hr
    have hmono : StrictMono t := by
      intro i j hij
      have hle : i.succ ≤ j.castSucc := by change i.val + 1 ≤ j.val; exact hij
      exact (hbetween i).2.trans_le (hq.monotone hle) |>.trans (hbetween j).1
    have hdistinct : Function.Injective (fun j : Fin n => rate j.succ) := by
      intro i j he
      exact Fin.succ_injective _ (hk (sub_left_inj.mp he))
    have hrest := ih t (fun j => rate j.succ) (fun j => c j.succ * rate j.succ)
      hmono hdistinct hroots
    have hcz (j : Fin n) : c j.succ = 0 :=
      (mul_eq_zero.mp (hrest j)).resolve_right
        (sub_ne_zero.mpr (fun he => Fin.succ_ne_zero j (hk he)))
    rw [Fin.forall_fin_succ]
    refine ⟨?_, hcz⟩
    simpa [Fin.sum_univ_succ, hcz, Real.exp_ne_zero] using hz 0

end FoundationalPrimitives

/-! ## Part I: Unrestricted, Causal, Fixed-Feature, and Tied Attention Head Width -/

/-! ### 1. Minimum Width of an Unrestricted Dot-Product Attention Table -/

section AttentionHeadWidth

/-- A finite matrix over a field factors through exactly the widths at least its rank. -/
theorem rank_le_iff_factor {𝕜 : Type*} [Field 𝕜] {m n d : ℕ}
    (A : Matrix (Fin m) (Fin n) 𝕜) :
    A.rank ≤ d ↔ ∃ (U : Matrix (Fin m) (Fin d) 𝕜)
      (V : Matrix (Fin d) (Fin n) 𝕜), U * V = A := by
  classical
  constructor
  · intro h
    let f := A.mulVecLin
    have hdim : Module.finrank 𝕜 (LinearMap.range f) ≤ Module.finrank 𝕜 (Fin d → 𝕜) := by
      simpa [f, Matrix.rank] using h
    obtain ⟨enc, hinj⟩ := finrank_le_iff_exists_linearMap.mp hdim
    let dec := (LinearMap.range f).subtype.comp enc.leftInverse
    let read := enc.comp f.rangeRestrict
    have hcomp : dec.comp read = f := by
      apply LinearMap.ext
      intro x
      change ((enc.leftInverse (enc (f.rangeRestrict x))) : Fin m → 𝕜) = f x
      rw [LinearMap.leftInverse_apply_of_inj (LinearMap.ker_eq_bot.mpr hinj)]
      rfl
    refine ⟨LinearMap.toMatrix' dec, LinearMap.toMatrix' read, ?_⟩
    rw [← LinearMap.toMatrix'_comp, hcomp]
    exact LinearMap.toMatrix'_toLin' A
  · rintro ⟨U, V, rfl⟩
    exact (Matrix.rank_mul_le_left U V).trans U.rank_le_width

/-- Recover every logit column from a known positive probability table up to its row shift. -/
theorem softmax_eq_iff_log_shift {m n : ℕ} [Nonempty (Fin n)]
    (A L : Matrix (Fin m) (Fin n) ℝ)
    (hpos : ∀ i j, 0 < A i j) (hsum : ∀ i, ∑ j, A i j = 1) :
    rowSoftmax L = A ↔ ∃ r : Fin m → ℝ, ∀ i j, Real.log (A i j) = L i j + r i := by
  have hA : rowSoftmax (fun i j => Real.log (A i j)) = A := by
    funext i j
    simp [rowSoftmax, Real.exp_log (hpos _ _), hsum]
  calc
    rowSoftmax L = A ↔ rowSoftmax L = rowSoftmax (fun i j => Real.log (A i j)) := by rw [hA]
    _ ↔ _ := rowSoftmax_eq_iff L (fun i j => Real.log (A i j))

/-- Exact width criterion from the log-odds against any reference key. -/
theorem attention_width_iff_log_odds_rank {m n d : ℕ}
    (A : Matrix (Fin m) (Fin n) ℝ) (k : Fin n)
    (hpos : ∀ i j, 0 < A i j) (hsum : ∀ i, ∑ j, A i j = 1) :
    (∃ (U : Matrix (Fin m) (Fin d) ℝ) (V : Matrix (Fin d) (Fin n) ℝ),
        rowSoftmax (U * V) = A) ↔
      (Matrix.of (fun i j => Real.log (A i j) - Real.log (A i k))).rank ≤ d := by
  letI : Nonempty (Fin n) := ⟨k⟩
  rw [rank_le_iff_factor]
  constructor
  · rintro ⟨U, V, h⟩
    obtain ⟨r, hr⟩ := (softmax_eq_iff_log_shift A _ hpos hsum).mp h
    refine ⟨U, Matrix.of (fun t j => V t j - V t k), ?_⟩
    ext i j
    simp only [Matrix.mul_apply, Matrix.of_apply, mul_sub, Finset.sum_sub_distrib,
      hr i j, hr i k]
    ring
  · rintro ⟨U, V, h⟩
    refine ⟨U, V, (softmax_eq_iff_log_shift A _ hpos hsum).mpr ?_⟩
    exact ⟨fun i => Real.log (A i k), fun i j => by rw [h]; simp⟩

/-- With a free key bias, the exact minimum width is the rank of the anchored
four-corner interactions. Zero width permits any identical family of rows. -/
theorem attention_key_bias_width_iff_four_corner_rank {m n d : ℕ}
    (A : Matrix (Fin m) (Fin n) ℝ) (k : Fin n)
    (hpos : ∀ i j, 0 < A i j) (hsum : ∀ i, ∑ j, A i j = 1) (q : Fin m) :
    (∃ (U : Matrix (Fin m) (Fin d) ℝ) (V : Matrix (Fin d) (Fin n) ℝ) (b : Fin n → ℝ),
        rowSoftmax (fun i j => (U * V) i j + b j) = A) ↔
      (Matrix.of (fun i j => fourCorner (fun a c => Real.log (A a c)) i q j k)).rank ≤ d := by
  letI : Nonempty (Fin n) := ⟨k⟩
  rw [rank_le_iff_factor]
  constructor
  · rintro ⟨U, V, b, h⟩
    obtain ⟨r, hr⟩ := (softmax_eq_iff_log_shift A _ hpos hsum).mp h
    refine ⟨Matrix.of (fun i t => U i t - U q t),
      Matrix.of (fun t j => V t j - V t k), ?_⟩
    ext i j
    simp only [Matrix.of_apply, fourCorner, hr i j, hr i k, hr q j, hr q k,
      Matrix.mul_apply, mul_sub, sub_mul, Finset.sum_sub_distrib]
    ring
  · rintro ⟨U, V, h⟩
    refine ⟨U, V, (fun j => Real.log (A q j) - Real.log (A q k)),
      (softmax_eq_iff_log_shift A _ hpos hsum).mpr ?_⟩
    refine ⟨fun i => Real.log (A i k), fun i j => ?_⟩
    rw [h]
    simp only [Matrix.of_apply, fourCorner]
    ring

/-- Every width occurs. A common reference key followed by one preferred key
per query leaves the identity matrix on the nonreference log-odds columns. -/
theorem exact_width_all_dimensions (d w : ℕ) :
    let L := Matrix.of (fun (i : Fin d) (j : Fin (d + 1)) =>
      if i.succ = j then (1 : ℝ) else 0)
    (∃ (U : Matrix (Fin d) (Fin w) ℝ) (V : Matrix (Fin w) (Fin (d + 1)) ℝ),
      rowSoftmax (U * V) = rowSoftmax L) ↔ d ≤ w := by
  intro L
  rw [attention_width_iff_log_odds_rank (rowSoftmax L) (0 : Fin (d + 1))
    (rowSoftmax_pos L) (rowSoftmax_sum_one L)]
  have hlog : Matrix.of (fun i j => Real.log (rowSoftmax L i j) -
      Real.log (rowSoftmax L i 0)) = L := by
    ext i j
    simp [log_rowSoftmax, L, Matrix.of_apply]
  have hsub : L.submatrix id Fin.succ = (1 : Matrix (Fin d) (Fin d) ℝ) := by
    ext i j
    simp [L, Matrix.submatrix_apply, Matrix.one_apply]
  have hlo := L.rank_submatrix_le id Fin.succ
  rw [hsub, Matrix.rank_one, Fintype.card_fin] at hlo
  rw [hlog, Nat.le_antisymm L.rank_le_height hlo]

end AttentionHeadWidth

/-! ### 2. Triangular Matrix Completion and Causal Attention Width -/

section CausalAttentionWidth

/-- Restrict a column to the coordinates visible when column `j` starts. -/
def tail {𝕜 : Type*} [Field 𝕜] {n : ℕ} (D : Matrix (Fin n) (Fin n) 𝕜) (j c i : Fin n) : 𝕜 :=
  if j ≤ i then D i c else 0

/-- Columns that force a new independent direction under every completion. -/
def pivotColumns {𝕜 : Type*} [Field 𝕜] {n : ℕ} (D : Matrix (Fin n) (Fin n) 𝕜) : Set (Fin n) :=
  {j | tail D j j ∉ Submodule.span 𝕜 (Set.range (fun c : {c : Fin n // c < j} => tail D j c.1))}

private def projectTail {𝕜 : Type*} [Field 𝕜] {n : ℕ} (j : Fin n) :
    (Fin n → 𝕜) →ₗ[𝕜] (Fin n → 𝕜) :=
  LinearMap.pi (fun i => if j ≤ i then LinearMap.proj i else 0)

private theorem projectTail_completion {𝕜 : Type*} [Field 𝕜] {n : ℕ}
    (D B : Matrix (Fin n) (Fin n) 𝕜) (hb : ∀ i j, j ≤ i → B i j = D i j)
    (j c : Fin n) (hc : c ≤ j) :
    projectTail j (B.col c) = tail D j c := by
  funext i
  by_cases h : j ≤ i
  · simpa [projectTail, tail, h, Matrix.col_apply] using hb i c (hc.trans h)
  · simp [projectTail, tail, h]

private theorem forced_columns_le_rank {𝕜 : Type*} [Field 𝕜] {n : ℕ}
    (D B : Matrix (Fin n) (Fin n) 𝕜) (hb : ∀ i j, j ≤ i → B i j = D i j) :
    (pivotColumns D).ncard ≤ B.rank := by
  classical
  have ind (s : Finset (Fin n)) : (∀ a ∈ s, a ∈ pivotColumns D) →
      LinearIndepOn 𝕜 B.col (s : Set (Fin n)) := by
    induction s using Finset.induction_on_max with
    | empty => simp [linearIndepOn_empty]
    | insert a s hlt ih =>
      intro hs
      have hnot : a ∉ s := fun h => (hlt a h).false
      rw [Finset.coe_insert, linearIndepOn_insert (by simpa using hnot)]
      refine ⟨ih (fun k hk => hs k (Finset.mem_insert_of_mem hk)), ?_⟩
      intro hm
      have hp := hs a (Finset.mem_insert_self _ _)
      apply hp
      rw [← projectTail_completion D B hb a a le_rfl]
      apply Submodule.span_mono _ (Submodule.apply_mem_span_image_of_mem_span (projectTail a) hm)
      rintro _ ⟨_, ⟨c, hc, rfl⟩, rfl⟩
      exact ⟨⟨c, hlt c hc⟩, (projectTail_completion D B hb a c (hlt c hc).le).symm⟩
  have hli : LinearIndependent 𝕜 (fun c : pivotColumns D => B.col c.1) := by
    have hs := ind (pivotColumns D).toFinset (fun _ h => Set.mem_toFinset.mp h)
    rw [Set.coe_toFinset] at hs
    exact hs.linearIndependent
  rw [← Set.fintypeCard_eq_ncard, ← finrank_span_eq_card hli, Matrix.rank_eq_finrank_span_cols]
  apply Submodule.finrank_mono
  apply Submodule.span_mono
  rintro _ ⟨j, rfl⟩
  exact ⟨j.1, rfl⟩

private theorem completion_of_forced_columns {𝕜 : Type*} [Field 𝕜] {n : ℕ}
    (D : Matrix (Fin n) (Fin n) 𝕜) :
    ∃ B : Matrix (Fin n) (Fin n) 𝕜,
      (∀ i j, j ≤ i → B i j = D i j) ∧ B.rank ≤ (pivotColumns D).ncard := by
  classical
  let P := Submodule.span 𝕜 (Set.range (fun c : pivotColumns D => D.col c.1))
  have lift (j : Fin n) : ∃ v ∈ P, ∀ i, j ≤ i → v i = D i j := by
    induction j using WellFoundedLT.induction with
    | ind j ih =>
      by_cases hp : j ∈ pivotColumns D
      · exact ⟨D.col j, Submodule.subset_span ⟨⟨j, hp⟩, rfl⟩, fun _ _ => rfl⟩
      · have hdep : tail D j j ∈ Submodule.span 𝕜
            (Set.range (fun c : {c : Fin n // c < j} => tail D j c.1)) := by
          by_contra h
          exact hp h
        obtain ⟨w, hw⟩ := (Submodule.mem_span_range_iff_exists_fun 𝕜).mp hdep
        choose v hv ha using (fun c : {c : Fin n // c < j} => ih c.1 c.2)
        refine ⟨∑ c, w c • v c, P.sum_mem (fun c _ => P.smul_mem _ (hv c)), ?_⟩
        intro i hi
        have he := congrFun hw i
        simp only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul, tail, if_pos hi] at he
        calc
          (∑ c, w c • v c) i = ∑ c, w c * v c i := by
            simp only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul]
          _ = ∑ c, w c * D i c.1 := Finset.sum_congr rfl
            (fun c _ => by rw [ha c i (c.2.le.trans hi)])
          _ = D i j := he
  choose v hspan hagree using lift
  let B := Matrix.of (fun i j => v j i)
  refine ⟨B, fun i j h => hagree j i h, ?_⟩
  have hle : Submodule.span 𝕜 (Set.range B.col) ≤ P := by
    apply Submodule.span_le.mpr
    rintro _ ⟨c, rfl⟩
    exact hspan c
  rw [Matrix.rank_eq_finrank_span_cols]
  exact (Submodule.finrank_mono hle).trans
    ((finrank_range_le_card (R := 𝕜) _).trans (Set.fintypeCard_eq_ncard _).le)

/-- For lower-triangular observations, counting independent restricted column
tails gives the exact least completion rank. Upper-triangular entries of the
input never constrain the completion. -/
theorem triangular_completion_iff {𝕜 : Type*} [Field 𝕜] {n d : ℕ}
    (D : Matrix (Fin n) (Fin n) 𝕜) :
    (∃ B : Matrix (Fin n) (Fin n) 𝕜, (∀ i j, j ≤ i → B i j = D i j) ∧ B.rank ≤ d) ↔
      (pivotColumns D).ncard ≤ d := by
  constructor
  · rintro ⟨B, h, hdim⟩
    exact (forced_columns_le_rank D B h).trans hdim
  · intro h
    obtain ⟨B, hB, hd⟩ := completion_of_forced_columns D
    exact ⟨B, hB, hd.trans h⟩

/-- The minimum width of one causal dot-product attention head is the minimum
rank of a completion of its visible anchored log odds. The pivot count computes
this rank from visible cells alone. -/
theorem causal_attention_width_iff {n : ℕ} (A : Matrix (Fin (n + 1)) (Fin (n + 1)) ℝ)
    (d : ℕ) (hpos : ∀ i j, j ≤ i → 0 < A i j)
    (hsum : ∀ i, ∑ j ∈ Finset.univ.filter (fun j => j ≤ i), A i j = 1) :
    let D := Matrix.of (fun i j => Real.log (A i j) - Real.log (A i 0))
    (∃ (U : Matrix (Fin (n + 1)) (Fin d) ℝ) (V : Matrix (Fin d) (Fin (n + 1)) ℝ),
      ∀ i j, j ≤ i → Real.exp ((U * V) i j) /
        (∑ k ∈ Finset.univ.filter (fun k => k ≤ i), Real.exp ((U * V) i k)) = A i j) ↔
      (pivotColumns D).ncard ≤ d := by
  intro D
  rw [← triangular_completion_iff D]
  constructor
  · rintro ⟨U, V, huv⟩
    let W := Matrix.of (fun t j => V t j - V t 0)
    refine ⟨U * W, ?_, (Matrix.rank_mul_le_left _ _).trans U.rank_le_width⟩
    intro i j hj
    let Z := ∑ k ∈ Finset.univ.filter (fun k => k ≤ i), Real.exp ((U * V) i k)
    have hz : 0 < Z := Finset.sum_pos (fun _ _ => Real.exp_pos _) ⟨i, by simp⟩
    have hlog (c : Fin (n + 1)) (hc : c ≤ i) : Real.log (A i c) = (U * V) i c - Real.log Z := by
      rw [← huv i c hc, Real.log_div (Real.exp_pos _).ne' hz.ne', Real.log_exp]
    simp [D, W, Matrix.mul_apply, mul_sub, Finset.sum_sub_distrib, hlog j hj,
      hlog 0 (Fin.zero_le i)]
  · rintro ⟨B, hB, hd⟩
    obtain ⟨U, V, huv⟩ := (rank_le_iff_factor B).mp hd
    refine ⟨U, V, ?_⟩
    rw [huv]
    intro i j hj
    have h0 := hpos i 0 (Fin.zero_le i)
    have he (c : Fin (n + 1)) (hc : c ≤ i) : Real.exp (B i c) = A i c / A i 0 := by
      rw [hB i c hc]
      simp [D, Real.exp_sub, Real.exp_log (hpos i c hc), Real.exp_log h0]
    have hz : (∑ k ∈ Finset.univ.filter (fun k => k ≤ i), Real.exp (B i k)) = 1 / A i 0 := by
      calc
        _ = ∑ k ∈ Finset.univ.filter (fun k => k ≤ i), A i k / A i 0 :=
          Finset.sum_congr rfl (fun k hk => he k (Finset.mem_filter.mp hk).2)
        _ = _ := by rw [← Finset.sum_div, hsum]
    rw [he j hj, hz]
    field_simp

end CausalAttentionWidth

/-! ### 3. Fixed-Feature Projected Attention Width -/

section FixedFeatureAttentionWidth

private theorem exists_inner_inverse {𝕜 : Type*} [Field 𝕜] {n m : ℕ}
    (A : Matrix (Fin m) (Fin n) 𝕜) :
    ∃ B : Matrix (Fin n) (Fin m) 𝕜, ∀ x, A *ᵥ (B *ᵥ (A *ᵥ x)) = A *ᵥ x := by
  classical
  let f := A.mulVecLin
  let R := LinearMap.range f
  obtain ⟨s, hs⟩ := f.rangeRestrict.exists_rightInverse_of_surjective f.range_rangeRestrict
  let g := s.comp R.subtype.leftInverse
  refine ⟨LinearMap.toMatrix' g, fun x => ?_⟩
  rw [LinearMap.toMatrix'_mulVec]
  have retract : R.subtype.leftInverse (f x) = f.rangeRestrict x :=
    LinearMap.leftInverse_apply_of_inj R.ker_subtype (f.rangeRestrict x)
  change f (s (R.subtype.leftInverse (f x))) = f x
  rw [retract]
  exact congrArg Subtype.val (LinearMap.congr_fun hs (f.rangeRestrict x))

/-- A rank-constrained factorization between fixed outside matrices exists
exactly when the target respects both outside maps and the middle width. -/
theorem fixed_matrix_factor_iff {𝕜 : Type*} [Field 𝕜] {m n p q d : ℕ}
    (D : Matrix (Fin m) (Fin n) 𝕜)
    (X : Matrix (Fin m) (Fin p) 𝕜) (Y : Matrix (Fin q) (Fin n) 𝕜) :
    (∃ (U : Matrix (Fin p) (Fin d) 𝕜) (V : Matrix (Fin d) (Fin q) 𝕜),
      X * U * V * Y = D) ↔
      LinearMap.range D.mulVecLin ≤ LinearMap.range X.mulVecLin ∧
      LinearMap.ker Y.mulVecLin ≤ LinearMap.ker D.mulVecLin ∧ D.rank ≤ d := by
  constructor
  · rintro ⟨U, V, rfl⟩
    refine ⟨?_, ?_, ?_⟩
    · rintro _ ⟨v, rfl⟩
      exact ⟨U *ᵥ (V *ᵥ (Y *ᵥ v)), by
        simp only [Matrix.mulVecLin_apply, Matrix.mulVec_mulVec, Matrix.mul_assoc]⟩
    · intro v hv
      change Y *ᵥ v = 0 at hv
      change (X * U * V * Y) *ᵥ v = 0
      rw [← Matrix.mulVec_mulVec, hv, Matrix.mulVec_zero]
    · rw [Matrix.mul_assoc (X * U) V Y]
      exact (Matrix.rank_mul_le_left _ _).trans (X * U).rank_le_width
  · rintro ⟨hx, hy, hd⟩
    obtain ⟨B, hB⟩ := exists_inner_inverse X
    obtain ⟨C, hC⟩ := exists_inner_inverse Y
    have hXD : X * B * D = D := by
      apply Matrix.ext_iff_mulVec.mpr
      intro v
      obtain ⟨u, hu⟩ := hx (show D.mulVecLin v ∈ LinearMap.range D.mulVecLin from ⟨v, rfl⟩)
      change X *ᵥ u = D *ᵥ v at hu
      rw [← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec, ← hu, hB]
    have hDY : D * C * Y = D := by
      apply Matrix.ext_iff_mulVec.mpr
      intro v
      have hk : C *ᵥ (Y *ᵥ v) - v ∈ LinearMap.ker Y.mulVecLin := by
        change Y *ᵥ (C *ᵥ (Y *ᵥ v) - v) = 0
        rw [Matrix.mulVec_sub, hC, sub_self]
      have hk' := hy hk
      change D *ᵥ (C *ᵥ (Y *ᵥ v) - v) = 0 at hk'
      rw [Matrix.mulVec_sub] at hk'
      simpa only [Matrix.mulVec_mulVec, Matrix.mul_assoc] using sub_eq_zero.mp hk'
    have hdim : (B * D * C).rank ≤ d :=
      (Matrix.rank_mul_le_left _ _).trans ((Matrix.rank_mul_le_right _ _).trans hd)
    obtain ⟨U, V, hUV⟩ := (rank_le_iff_factor _).mp hdim
    refine ⟨U, V, ?_⟩
    calc
      X * U * V * Y = X * (U * V) * Y := by rw [Matrix.mul_assoc X U V]
      _ = X * (B * D * C) * Y := by rw [hUV]
      _ = (X * B * D) * C * Y := by simp only [Matrix.mul_assoc]
      _ = D := by rw [hXD, hDY]

/-- A positive attention table is attainable with learned projections of fixed
query and key features iff its log odds pass both subspace tests and fit the
chosen latent width. The reference key is arbitrary. -/
theorem projected_attention_width_iff {m n p q d : ℕ}
    (A : Matrix (Fin m) (Fin n) ℝ) (k : Fin n)
    (X : Matrix (Fin m) (Fin p) ℝ) (Y : Matrix (Fin q) (Fin n) ℝ)
    (hpos : ∀ i j, 0 < A i j) (hsum : ∀ i, ∑ j, A i j = 1) :
    let D := Matrix.of (fun i j => Real.log (A i j) - Real.log (A i k))
    let Y₀ := Matrix.of (fun t j => Y t j - Y t k)
    (∃ (U : Matrix (Fin p) (Fin d) ℝ) (V : Matrix (Fin d) (Fin q) ℝ),
      rowSoftmax (X * U * V * Y) = A) ↔
      LinearMap.range D.mulVecLin ≤ LinearMap.range X.mulVecLin ∧
      LinearMap.ker Y₀.mulVecLin ≤ LinearMap.ker D.mulVecLin ∧ D.rank ≤ d := by
  letI : Nonempty (Fin n) := ⟨k⟩
  intro D Y₀
  rw [← fixed_matrix_factor_iff D X Y₀]
  have shift (B : Matrix (Fin m) (Fin q) ℝ) (i : Fin m) (j : Fin n) :
      (B * Y₀) i j = (B * Y) i j - (B * Y) i k := by
    simp [Matrix.mul_apply, Y₀, mul_sub, Finset.sum_sub_distrib]
  constructor
  · rintro ⟨U, V, h⟩
    obtain ⟨r, hr⟩ := (softmax_eq_iff_log_shift A _ hpos hsum).mp h
    refine ⟨U, V, ?_⟩
    ext i j
    rw [shift]
    change _ = Real.log (A i j) - Real.log (A i k)
    rw [hr i j, hr i k]
    ring
  · rintro ⟨U, V, h⟩
    refine ⟨U, V, (softmax_eq_iff_log_shift A _ hpos hsum).mpr ?_⟩
    refine ⟨fun i => Real.log (A i k) - (X * U * V * Y) i k, fun i j => ?_⟩
    have h' := congrFun (congrFun h i) j
    rw [shift] at h'
    change _ = Real.log (A i j) - Real.log (A i k) at h'
    linarith

end FixedFeatureAttentionWidth

/-! ### 4. Tied Query-Key Attention Gram Criterion -/

section TiedAttentionGram

private theorem real_gram_psd {m d : ℕ} (X : Matrix (Fin m) (Fin d) ℝ) :
    (X * X.transpose).PosSemidef := by
  simpa only [Matrix.conjTranspose_eq_transpose_of_trivial] using
    Matrix.posSemidef_self_mul_conjTranspose X

open scoped MatrixOrder in
private theorem square_gram {n : ℕ} (G : Matrix (Fin n) (Fin n) ℝ) (h : G.PosSemidef) :
    ∃ S : Matrix (Fin n) (Fin n) ℝ, S * S.transpose = G := by
  obtain ⟨B, hB⟩ := CStarAlgebra.nonneg_iff_eq_star_mul_self.mp h.nonneg
  refine ⟨B.transpose, ?_⟩
  simpa only [Matrix.transpose_transpose, Matrix.star_eq_conjTranspose,
    Matrix.conjTranspose_eq_transpose_of_trivial] using hB.symm

/-- A real Gram factor exists at exactly the widths at least the rank of a
positive semidefinite matrix. This also covers zero width. -/
theorem gram_factor_iff_psd_rank {n d : ℕ} (G : Matrix (Fin n) (Fin n) ℝ) :
    (∃ X : Matrix (Fin n) (Fin d) ℝ, X * X.transpose = G) ↔ G.PosSemidef ∧ G.rank ≤ d := by
  constructor
  · rintro ⟨X, rfl⟩
    exact ⟨real_gram_psd X, (Matrix.rank_self_mul_transpose X).le.trans X.rank_le_width⟩
  · rintro ⟨hpsd, hd⟩
    obtain ⟨S, hS⟩ := square_gram G hpsd
    have hs : S.rank ≤ d := by simpa only [← hS, Matrix.rank_self_mul_transpose] using hd
    obtain ⟨U, V, hUV⟩ := (rank_le_iff_factor S).mp hs
    obtain ⟨B, hB⟩ := square_gram (V * V.transpose) (real_gram_psd V)
    refine ⟨U * B, ?_⟩
    calc
      (U * B) * (U * B).transpose = U * (B * B.transpose) * U.transpose := by
        simp only [Matrix.transpose_mul, Matrix.mul_assoc]
      _ = U * (V * V.transpose) * U.transpose := by rw [hB]
      _ = (U * V) * (U * V).transpose := by simp only [Matrix.transpose_mul, Matrix.mul_assoc]
      _ = G := by rw [hUV, hS]

private theorem gram_range {n d : ℕ} (B : Matrix (Fin n) (Fin d) ℝ) :
    LinearMap.range (B * B.transpose).mulVecLin = LinearMap.range B.mulVecLin := by
  apply Submodule.eq_of_le_of_finrank_eq
  · rintro _ ⟨x, rfl⟩
    exact ⟨B.transpose *ᵥ x, Matrix.mulVec_mulVec x B B.transpose⟩
  · exact Matrix.rank_self_mul_transpose B

/-- Tied query and key embeddings realize a positive stochastic table exactly
when its anchored four-corner matrix is a Gram matrix of the available width
and its reference row log odds lie in that Gram matrix's column space. -/
theorem tied_attention_width_iff {n d : ℕ} (A : Matrix (Fin n) (Fin n) ℝ) (q : Fin n)
    (hpos : ∀ i j, 0 < A i j) (hsum : ∀ i, ∑ j, A i j = 1) :
    let G := Matrix.of (fun i j => fourCorner (fun a c => Real.log (A a c)) i q j q)
    let h := fun j => Real.log (A q j) - Real.log (A q q)
    (∃ X : Matrix (Fin n) (Fin d) ℝ, rowSoftmax (X * X.transpose) = A) ↔
      G.PosSemidef ∧ h ∈ LinearMap.range G.mulVecLin ∧ G.rank ≤ d := by
  letI : Nonempty (Fin n) := ⟨q⟩
  intro G h
  constructor
  · rintro ⟨X, hX⟩
    obtain ⟨r, hr⟩ := (softmax_eq_iff_log_shift A _ hpos hsum).mp hX
    let B := Matrix.of (fun i t => X i t - X q t)
    have hgram : B * B.transpose = G := by
      ext i j
      simp only [G, Matrix.of_apply, fourCorner, hr, Matrix.mul_apply,
        Matrix.transpose_apply, B, sub_mul, mul_sub, Finset.sum_sub_distrib]
      ring
    have href : B *ᵥ X q = h := by
      funext j
      simp only [B, h, hr, Matrix.mulVec, dotProduct, Matrix.of_apply, sub_mul,
        Finset.sum_sub_distrib, Matrix.mul_apply, Matrix.transpose_apply]
      simp only [mul_comm]
      ring
    obtain ⟨hg, hd⟩ := (gram_factor_iff_psd_rank G).mp ⟨B, hgram⟩
    refine ⟨hg, ?_, hd⟩
    rw [← hgram, gram_range]
    exact ⟨X q, href⟩
  · rintro ⟨hg, hmem, hd⟩
    obtain ⟨B, hB⟩ := (gram_factor_iff_psd_rank G).mpr ⟨hg, hd⟩
    rw [← hB, gram_range] at hmem
    obtain ⟨v, hv⟩ := hmem
    let X := Matrix.of (fun i t => B i t + v t)
    have hgij (i j : Fin n) : ∑ t, B i t * B j t = G i j := congrFun (congrFun hB i) j
    have hbv (i : Fin n) : ∑ t, B i t * v t = h i := congrFun hv i
    have hvb (i : Fin n) : ∑ t, v t * B i t = h i := by simpa only [mul_comm] using hbv i
    have hscore (i j : Fin n) : (X * X.transpose) i j =
        G i j + h i + h j + ∑ t, v t * v t := by
      simp only [X, Matrix.mul_apply, Matrix.transpose_apply, Matrix.of_apply,
        add_mul, mul_add, Finset.sum_add_distrib, hgij, hbv, hvb]
      ring
    refine ⟨X, (softmax_eq_iff_log_shift A _ hpos hsum).mpr ?_⟩
    refine ⟨fun i => Real.log (A i q) - h i - ∑ t, v t * v t, fun i j => ?_⟩
    rw [hscore]
    simp only [G, Matrix.of_apply, fourCorner, h]
    ring

end TiedAttentionGram

/-! ### 5. Tied Attention Gram Fiber Identifiability -/

section TiedAttentionGramFiber

private def delta {n d : ℕ} (X : Matrix (Fin n) (Fin d) ℝ) (q : Fin n) :
    Matrix (Fin n) (Fin d) ℝ := Matrix.of (fun i t => X i t - X q t)

private theorem delta_rank {n d : ℕ} (X : Matrix (Fin n) (Fin d) ℝ) (q : Fin n) :
    (delta X q).rank = (Matrix.of (fun i j => fourCorner (X * X.transpose) i q j q)).rank := by
  rw [← Matrix.rank_self_mul_transpose (delta X q)]
  congr 1
  ext i j
  simp only [delta, Matrix.of_apply, fourCorner, Matrix.mul_apply, Matrix.transpose_apply,
    sub_mul, mul_sub, Finset.sum_sub_distrib]
  ring

private theorem affine_origin {n d : ℕ} (q : Fin n) (X : Matrix (Fin n) (Fin d) ℝ)
    (hd : (delta X q).rank = d) :
    ∃ a : Fin n → ℝ, (∑ i, a i) = 1 ∧ X.transpose *ᵥ a = 0 := by
  classical
  have ht : LinearMap.range (delta X q).transpose.mulVecLin = ⊤ := by
    apply Submodule.eq_top_of_finrank_eq
    change (delta X q).transpose.rank = _
    simp [Matrix.rank_transpose, hd]
  obtain ⟨w, hw⟩ := LinearMap.range_eq_top.mp ht (X q)
  let a := fun i => (if i = q then (1 + ∑ k, w k) else 0) - w i
  refine ⟨a, ?_, ?_⟩
  · simp [a, Finset.sum_sub_distrib]
  · funext t
    have hw' := congrFun hw t
    change (∑ i, (X i t - X q t) * w i) = X q t at hw'
    simp only [sub_mul, Finset.sum_sub_distrib, ← Finset.mul_sum] at hw'
    change (∑ i, X i t * ((if i = q then 1 + ∑ k, w k else 0) - w i)) = 0
    simp only [mul_sub, Finset.sum_sub_distrib, mul_ite, mul_zero,
      Finset.sum_ite_eq', Finset.mem_univ, if_true]
    linarith

private theorem shift_nonneg {n d e : ℕ} (q : Fin n) (X : Matrix (Fin n) (Fin d) ℝ)
    (Y : Matrix (Fin n) (Fin e) ℝ) (hd : (delta X q).rank = d) (c : ℝ)
    (hs : ∀ i j, (Y * Y.transpose) i j = (X * X.transpose) i j + c) : 0 ≤ c := by
  obtain ⟨a, ha, hXa⟩ := affine_origin q X hd
  have hzero : (X * X.transpose) *ᵥ a = 0 := by
    rw [← Matrix.mulVec_mulVec, hXa, Matrix.mulVec_zero]
  have hy : (Y * Y.transpose) *ᵥ a = fun _ => c := by
    funext i
    have hz := congrFun hzero i
    change (∑ j, (X * X.transpose) i j * a j) = 0 at hz
    simp only [Matrix.mulVec, dotProduct, hs, add_mul, Finset.sum_add_distrib,
      ← Finset.mul_sum, ha, hz, zero_add, mul_one]
  have hg := ((gram_factor_iff_psd_rank (Y * Y.transpose)).mp ⟨Y, rfl⟩).1
  have hp := hg.dotProduct_mulVec_nonneg a
  simpa only [hy, star_trivial, dotProduct, ← Finset.sum_mul, ha, one_mul] using hp

private theorem gram_symm {n d : ℕ} (X : Matrix (Fin n) (Fin d) ℝ) (i j : Fin n) :
    (X * X.transpose) i j = (X * X.transpose) j i := by
  simp only [Matrix.mul_apply, Matrix.transpose_apply]
  simp only [mul_comm]

/-- Every tied realization of the same table shares the minimal Gram up to a
single nonnegative offset, which vanishes when the widths agree. -/
theorem minimal_gram_identifiability {n d e : ℕ} (q : Fin n) (X : Matrix (Fin n) (Fin d) ℝ)
    (hmin : (Matrix.of (fun i j => fourCorner (X * X.transpose) i q j q)).rank = d)
    (Y : Matrix (Fin n) (Fin e) ℝ)
    (h : rowSoftmax (Y * Y.transpose) = rowSoftmax (X * X.transpose)) :
    d ≤ e ∧ ∃ c : ℝ, 0 ≤ c ∧ (d = e → c = 0) ∧
      ∀ i j, (Y * Y.transpose) i j = (X * X.transpose) i j + c := by
  letI : Nonempty (Fin n) := ⟨q⟩
  obtain ⟨r, hr⟩ := (rowSoftmax_eq_iff _ _).mp h.symm
  have hs (i j : Fin n) : (Y * Y.transpose) i j = (X * X.transpose) i j + r q := by
    have hi := hr i q
    rw [gram_symm Y i q, gram_symm X i q, hr q i] at hi
    linarith [hr i j]
  have hcorn : Matrix.of (fun i j => fourCorner (Y * Y.transpose) i q j q) =
      Matrix.of (fun i j => fourCorner (X * X.transpose) i q j q) := by
    ext i j
    simp only [Matrix.of_apply, fourCorner, hs]
    ring
  have hdx := (delta_rank X q).trans hmin
  have hdy : (delta Y q).rank = d := by rw [delta_rank, hcorn, hmin]
  have hc := shift_nonneg q X Y hdx (r q) hs
  refine ⟨hdy ▸ (delta Y q).rank_le_width, r q, hc, ?_, hs⟩
  intro he
  have hc' := shift_nonneg q Y X (hdy.trans he) (-r q) (fun i j => by linarith [hs i j])
  linarith

/-- All nonnegative offsets occur at every surplus width; this describes the
whole Gram fiber, including zero width and singular centered data. -/
theorem full_gram_fiber {n d e : ℕ} (q : Fin n) (X : Matrix (Fin n) (Fin d) ℝ)
    (hmin : (Matrix.of (fun i j => fourCorner (X * X.transpose) i q j q)).rank = d)
    (L : Matrix (Fin n) (Fin n) ℝ) :
    (∃ Y : Matrix (Fin n) (Fin e) ℝ, rowSoftmax (Y * Y.transpose) = rowSoftmax (X * X.transpose)
        ∧ Y * Y.transpose = L) ↔ d ≤ e ∧ ∃ c : ℝ, 0 ≤ c ∧ (d = e → c = 0) ∧
        ∀ i j, L i j = (X * X.transpose) i j + c := by
  letI : Nonempty (Fin n) := ⟨q⟩
  constructor
  · rintro ⟨Y, h, rfl⟩
    exact minimal_gram_identifiability q X hmin Y h
  · rintro ⟨hle, c, hc, hzero, hs⟩
    have hfactor : ∃ Y : Matrix (Fin n) (Fin e) ℝ, Y * Y.transpose = L := by
      apply (gram_factor_iff_psd_rank L).mpr
      by_cases h : c = 0
      · have hL : L = X * X.transpose := by ext i j; simp [hs i j, h]
        rw [hL]
        obtain ⟨hpsd, hr⟩ := (gram_factor_iff_psd_rank _).mp ⟨X, rfl⟩
        exact ⟨hpsd, hr.trans hle⟩
      · have hd : d + 1 ≤ e := by by_contra! hn; exact h (hzero (by omega))
        let W : Matrix (Fin n) (Fin (d + 1)) ℝ :=
          Matrix.of (fun i => Fin.cons (Real.sqrt c) (X i))
        have hw : W * W.transpose = L := by
          ext i j
          rw [hs]
          simp only [W, Matrix.mul_apply, Matrix.transpose_apply, Matrix.of_apply,
            Fin.sum_univ_succ, Fin.cons_zero, Fin.cons_succ, Real.mul_self_sqrt hc]
          ring
        obtain ⟨hpsd, hr⟩ := (gram_factor_iff_psd_rank _).mp ⟨W, hw⟩
        exact ⟨hpsd, hr.trans hd⟩
    obtain ⟨Y, hy⟩ := hfactor
    refine ⟨Y, ?_, hy⟩
    rw [hy]
    exact ((rowSoftmax_eq_iff _ _).mpr ⟨fun _ => c, hs⟩).symm

end TiedAttentionGramFiber

/-! ## Part II: Calibration Cross Gauge, Observation Cost, Feature Extrapolation, and Sparse Observation -/

/-! ### 6. Calibration Cross Gauge Uniqueness -/

section CalibrationCrossGauge

/-- Observations on the rows and columns of a nonsingular `d × d` calibration cross force a unique
invertible change of basis `G ∈ GL(d, ℝ)` between compatible rank-`d` factorizations. -/
theorem cross_iff_unique_gauge {X Y : Type*} {d : ℕ}
    (Q Q' : Matrix X (Fin d) ℝ) (K K' : Matrix (Fin d) Y ℝ)
    (r : Fin d → X) (c : Fin d → Y) (hp : (Q.submatrix r id * K.submatrix id c).det ≠ 0) :
    (Q * K.submatrix id c = Q' * K'.submatrix id c ∧
      Q.submatrix r id * K = Q'.submatrix r id * K') ↔
    ∃! G : Matrix (Fin d) (Fin d) ℝ, IsUnit G ∧ Q' = Q * G ∧ K = G * K' := by
  classical
  let A := Q.submatrix r id
  let B := K.submatrix id c
  let A' := Q'.submatrix r id
  let B' := K'.submatrix id c
  constructor
  · rintro ⟨hcol, hrow⟩
    have core : A * B = A' * B' := by
      ext i j
      exact congrFun (congrFun hcol (r i)) j
    change (A * B).det ≠ 0 at hp
    have hpair : A.det ≠ 0 ∧ B.det ≠ 0 := by simpa only [Matrix.det_mul, mul_ne_zero_iff] using hp
    rw [core] at hp
    have hpair' : A'.det ≠ 0 ∧ B'.det ≠ 0 := by
      simpa only [Matrix.det_mul, mul_ne_zero_iff] using hp
    have ha := isUnit_iff_ne_zero.mpr hpair.1
    have hb := isUnit_iff_ne_zero.mpr hpair.2
    have hb' := isUnit_iff_ne_zero.mpr hpair'.2
    let G := B * B'⁻¹
    have gu : IsUnit G :=
      ((Matrix.isUnit_iff_isUnit_det B).mpr hb).mul
        ((Matrix.isUnit_iff_isUnit_det _).mpr (B'.isUnit_nonsing_inv_det hb'))
    have qg : Q' = Q * G := by
      calc
        Q' = Q' * B' * B'⁻¹ := (B'.mul_nonsing_inv_cancel_right Q' hb').symm
        _ = Q * B * B'⁻¹ := congrArg (fun m => m * B'⁻¹) hcol.symm
        _ = Q * G := Matrix.mul_assoc _ _ _
    have restricted (H : Matrix (Fin d) (Fin d) ℝ) (hq : Q' = Q * H) : A' = A * H := by
      ext i j
      exact congrFun (congrFun hq (r i)) j
    have ag := restricted G qg
    have kg : K = G * K' := by
      change A * K = A' * K' at hrow
      rw [ag, Matrix.mul_assoc] at hrow
      have hh := congrArg (fun v => A⁻¹ * v) hrow
      simpa only [A.nonsing_inv_mul_cancel_left _ ha] using hh
    refine ⟨G, ⟨gu, qg, kg⟩, ?_⟩
    rintro H ⟨_, hq, _⟩
    have hh := congrArg (fun v => A⁻¹ * v) ((restricted H hq).symm.trans ag)
    simpa only [A.nonsing_inv_mul_cancel_left _ ha] using hh
  · rintro ⟨G, ⟨_, hq, hk⟩, _⟩
    have whole : Q * K = Q' * K' := by rw [hk, hq, Matrix.mul_assoc]
    constructor
    · ext i j
      exact congrFun (congrFun whole i) (c j)
    · ext i j
      exact congrFun (congrFun whole (r i)) j

/-- The product on the whole rectangular family is forced by cross agreement. -/
theorem cross_determines_table {X Y : Type*} {d : ℕ}
    (Q Q' : Matrix X (Fin d) ℝ) (K K' : Matrix (Fin d) Y ℝ)
    (r : Fin d → X) (c : Fin d → Y) (hp : (Q.submatrix r id * K.submatrix id c).det ≠ 0)
    (hcol : Q * K.submatrix id c = Q' * K'.submatrix id c)
    (hrow : Q.submatrix r id * K = Q'.submatrix r id * K') : Q * K = Q' * K' := by
  obtain ⟨G, ⟨_, hg, hk⟩, _⟩ := (cross_iff_unique_gauge Q Q' K K' r c hp).mp ⟨hcol, hrow⟩
  rw [hg, hk, Matrix.mul_assoc]

end CalibrationCrossGauge

/-! ### 7. Indispensable Observations on a Nonsingular Calibration Cross -/

section CalibrationCrossCost

open Matrix

private theorem rank_bottom_zero {d m : ℕ} {Y : Type*} [Fintype Y]
    (A : Matrix (Fin d ⊕ Fin m) Y ℝ) (zero : ∀ i j, A (.inr i) j = 0) : A.rank ≤ d := by
  let P := Matrix.fromRows (1 : Matrix (Fin d) (Fin d) ℝ) (0 : Matrix (Fin m) (Fin d) ℝ)
  have fac : P * A.submatrix Sum.inl id = A := by
    dsimp only [P]
    rw [Matrix.fromRows_mul, Matrix.one_mul, Matrix.zero_mul]
    ext (i | i) j <;> simp [Matrix.submatrix_apply, zero]
  rw [← fac]
  exact (Matrix.rank_mul_le_left _ _).trans (by simpa using P.rank_le_card_width)

private theorem rank_right_zero {d n : ℕ} {X : Type*} [Fintype X]
    (A : Matrix X (Fin d ⊕ Fin n) ℝ) (zero : ∀ i j, A i (.inr j) = 0) : A.rank ≤ d := by
  let P := Matrix.fromCols (1 : Matrix (Fin d) (Fin d) ℝ) (0 : Matrix (Fin d) (Fin n) ℝ)
  have fac : A.submatrix id Sum.inl * P = A := by
    dsimp only [P]
    rw [Matrix.mul_fromCols, Matrix.mul_one, Matrix.mul_zero]
    ext i (j | j) <;> simp [Matrix.submatrix_apply, zero]
  rw [← fac]
  exact (Matrix.rank_mul_le_left _ _).trans
    (by simpa using (A.submatrix id Sum.inl).rank_le_card_width)

private theorem pivot_perturbation {d : ℕ} (i j : Fin d) :
    ((1 : Matrix (Fin d) (Fin d) ℝ) + Matrix.single i j 1).det ≠ 0 := by
  classical
  by_cases h : i = j
  · subst j
    have diag : (1 : Matrix (Fin d) (Fin d) ℝ) + Matrix.single i i 1 =
        Matrix.diagonal (fun a => if a = i then (2 : ℝ) else 1) := by
      ext a b
      by_cases ha : a = i <;> by_cases hb : b = i <;> by_cases hab : a = b <;>
        simp_all [Matrix.single] <;> norm_num <;> tauto
    rw [diag, Matrix.det_diagonal]
    exact Finset.prod_ne_zero_iff.mpr fun a _ => by split <;> norm_num
  · change (Matrix.transvection i j (1 : ℝ)).det ≠ 0
    rw [Matrix.det_transvection_of_ne _ _ h 1]
    exact one_ne_zero

/-- A subset of observed cells uniquely identifies the canonical rank-`d` pivot block matrix among
all rank-at-most-`d` matrices with nonsingular top-left `d × d` minor iff it contains the entire
calibration cross. -/
theorem determines_pivot_source_iff_contains_cross {d m n : ℕ}
    (S : Set ((Fin d ⊕ Fin m) × (Fin d ⊕ Fin n))) :
    let M : Matrix (Fin d ⊕ Fin m) (Fin d ⊕ Fin n) ℝ := Matrix.fromBlocks 1 0 0 0
    (∀ A : Matrix (Fin d ⊕ Fin m) (Fin d ⊕ Fin n) ℝ, A.rank ≤ d →
      (A.submatrix Sum.inl Sum.inl).det ≠ 0 →
      (∀ i j, (i, j) ∈ S → A i j = M i j) → A = M) ↔
      ∀ i j, ((∃ t, i = Sum.inl t) ∨ (∃ t, j = Sum.inl t)) → (i, j) ∈ S := by
  classical
  intro M
  constructor
  · intro determines i j cross
    by_contra missing
    let A := M + Matrix.single i j (1 : ℝ)
    have small : A.rank ≤ d := by
      rcases cross with ⟨t, rfl⟩ | ⟨t, rfl⟩
      · apply rank_bottom_zero
        intro u v
        cases v <;> simp [A, M, Matrix.single]
      · apply rank_right_zero
        intro u v
        cases u <;> simp [A, M, Matrix.single]
    have nonsing : (A.submatrix Sum.inl Sum.inl).det ≠ 0 := by
      cases i with
      | inl a =>
        cases j with
        | inl b =>
          have eq : A.submatrix Sum.inl Sum.inl = 1 + Matrix.single a b 1 := by
            ext x y
            simp [A, M, Matrix.submatrix_apply, Matrix.single]
          rw [eq]
          exact pivot_perturbation _ _
        | inr b =>
          have eq : A.submatrix Sum.inl Sum.inl = 1 := by
            ext x y
            simp [A, M, Matrix.submatrix_apply, Matrix.single]
          simp [eq]
      | inr a =>
        have eq : A.submatrix Sum.inl Sum.inl = 1 := by
          ext x y
          simp [A, M, Matrix.submatrix_apply, Matrix.single]
        simp [eq]
    have eq := determines A small nonsing (by
      intro u v huv
      have different : ¬ (i = u ∧ j = v) := by rintro ⟨rfl, rfl⟩; exact missing huv
      simp [A, Matrix.single, different])
    have impossible := congrFun (congrFun eq i) j
    simp [A] at impossible
  · intro covers A small _ hagree
    have top (i : Fin d) (j : Fin d ⊕ Fin n) := hagree (.inl i) j (covers _ _ (Or.inl ⟨i, rfl⟩))
    have left (i : Fin d ⊕ Fin m) (j : Fin d) := hagree i (.inl j) (covers _ _ (Or.inr ⟨j, rfl⟩))
    ext (i | i) (j | j)
    · exact top _ _
    · exact top _ _
    · exact left _ _
    · change A (.inr i) (.inr j) = 0
      by_contra nz
      let r : Fin d ⊕ Unit → Fin d ⊕ Fin m := Sum.map id (fun _ => i)
      let c : Fin d ⊕ Unit → Fin d ⊕ Fin n := Sum.map id (fun _ => j)
      let B := A.submatrix r c
      let V : Matrix Unit Unit ℝ := fun _ _ => A (.inr i) (.inr j)
      have form : B = Matrix.fromBlocks 1 0 0 V := by
        ext (a | a) (b | b)
        · exact top a (.inl b)
        · exact top a (.inr j)
        · exact left (.inr i) b
        · rfl
      have hdet : B.det ≠ 0 := by
        rw [form, Matrix.det_fromBlocks_zero₂₁, Matrix.det_one, one_mul, Matrix.det_unique]
        exact nz
      have full := B.rank_of_isUnit ((B.isUnit_iff_isUnit_det).mpr (isUnit_iff_ne_zero.mpr hdet))
      have upper := (A.rank_submatrix_le r c).trans small
      change B.rank ≤ d at upper
      rw [full] at upper
      simp at upper

end CalibrationCrossCost

/-! ### 8. Feature Extrapolation and Rank-One Indistinguishability -/

section AttentionFeatureExtrapolation

/-- A normalized linear functional vanishing on a subspace and reading one on
any specified vector outside it. -/
theorem separating_vector {p : ℕ} (S : Submodule ℝ (Fin p → ℝ))
    (x : Fin p → ℝ) (hx : x ∉ S) :
    ∃ u : Fin p → ℝ, u ⬝ᵥ x = 1 ∧ ∀ y ∈ S, u ⬝ᵥ y = 0 := by
  have hq : S.mkQ x ≠ 0 := fun h => hx ((Submodule.Quotient.mk_eq_zero S).mp h)
  obtain ⟨f, hf⟩ := Module.Projective.exists_dual_eq_one ℝ hq
  obtain ⟨u, hu⟩ := (dotProductEquiv ℝ (Fin p)).surjective (f.comp S.mkQ)
  have he (y : Fin p → ℝ) : u ⬝ᵥ y = f (S.mkQ y) := LinearMap.congr_fun hu y
  refine ⟨u, (he x).trans hf, fun y hy => ?_⟩
  rw [he, show S.mkQ y = 0 from (Submodule.Quotient.mk_eq_zero S).mpr hy, map_zero]

private theorem kills_matrix {k n : ℕ} (Y : Matrix (Fin k) (Fin n) ℝ) (v : Fin k → ℝ)
    (hv : ∀ y ∈ LinearMap.range Y.mulVecLin, v ⬝ᵥ y = 0) : v ᵥ* Y = 0 := by
  funext j
  apply hv (Y.col j)
  exact ⟨Pi.single j 1, Matrix.mulVec_single_one Y j⟩

/-- Coefficients interpolating the new features also interpolate its log odds
from the observed bilinear table, for every middle matrix. -/
theorem interpolate {m n p k : ℕ} (X : Matrix (Fin m) (Fin p) ℝ)
    (Y : Matrix (Fin k) (Fin n) ℝ) (W : Matrix (Fin p) (Fin k) ℝ)
    (a : Fin m → ℝ) (b : Fin n → ℝ) :
    (X.transpose *ᵥ a) ⬝ᵥ (W *ᵥ (Y *ᵥ b)) = a ⬝ᵥ ((X * W * Y) *ᵥ b) := by
  rw [Matrix.mulVec_transpose, ← Matrix.dotProduct_mulVec]
  simp only [Matrix.mulVec_mulVec, Matrix.mul_assoc]

/-- Any nonzero held-out contrast outside the product of observed feature
spans has a rank-at-most-one witness that reads zero on the full roster
and one on the held-out pair. -/
theorem indistinguishable_rank_one {m n p k : ℕ} (X : Matrix (Fin m) (Fin p) ℝ)
    (Y : Matrix (Fin k) (Fin n) ℝ) (x : Fin p → ℝ) (z : Fin k → ℝ)
    (hx : x ≠ 0) (hz : z ≠ 0)
    (h : ¬(x ∈ LinearMap.range X.transpose.mulVecLin ∧ z ∈ LinearMap.range Y.mulVecLin)) :
    ∃ W : Matrix (Fin p) (Fin k) ℝ, W.rank ≤ 1 ∧ X * W * Y = 0 ∧ x ⬝ᵥ (W *ᵥ z) = 1 := by
  have build (u : Fin p → ℝ) (v : Fin k → ℝ) (hu : u ⬝ᵥ x = 1) (hv : v ⬝ᵥ z = 1)
      (hnull : X *ᵥ u = 0 ∨ v ᵥ* Y = 0) :
      ∃ W : Matrix (Fin p) (Fin k) ℝ, W.rank ≤ 1 ∧ X * W * Y = 0 ∧ x ⬝ᵥ (W *ᵥ z) = 1 := by
    refine ⟨Matrix.vecMulVec u v, Matrix.rank_vecMulVec_le _ _, ?_, ?_⟩
    · rw [Matrix.mul_vecMulVec, Matrix.vecMulVec_mul]
      rcases hnull with h' | h' <;> rw [h'] <;> ext i j <;> simp [Matrix.vecMulVec]
    · rw [Matrix.vecMulVec_mulVec, hv]
      simpa [dotProduct_comm] using hu
  by_cases hrow : x ∈ LinearMap.range X.transpose.mulVecLin
  · obtain ⟨u, hu, _⟩ := separating_vector ⊥ x (by simpa using hx)
    obtain ⟨v, hv, hvY⟩ := separating_vector _ z (fun hzY => h ⟨hrow, hzY⟩)
    exact build u v hu hv (.inr (kills_matrix Y v hvY))
  · obtain ⟨u, hu, huX⟩ := separating_vector _ x hrow
    obtain ⟨v, hv, _⟩ := separating_vector ⊥ z (by simpa using hz)
    have hzero := kills_matrix X.transpose u huX
    rw [Matrix.vecMul_transpose] at hzero
    exact build u v hu hv (.inl hzero)

/-- A held-out query/key contrast has a unique value over every observational
fiber with positive width cap exactly when each side is in its observed span. -/
theorem observational_extrapolability_iff {m n p k d : ℕ} (hd : 0 < d)
    (X : Matrix (Fin m) (Fin p) ℝ) (Y : Matrix (Fin k) (Fin n) ℝ)
    (x : Fin p → ℝ) (z : Fin k → ℝ) (hx : x ≠ 0) (hz : z ≠ 0) :
    (∀ W W' : Matrix (Fin p) (Fin k) ℝ, W.rank ≤ d → W'.rank ≤ d →
      X * W * Y = X * W' * Y → x ⬝ᵥ (W *ᵥ z) = x ⬝ᵥ (W' *ᵥ z)) ↔
      x ∈ LinearMap.range X.transpose.mulVecLin ∧ z ∈ LinearMap.range Y.mulVecLin := by
  constructor
  · intro hdet
    by_contra hout
    obtain ⟨W, hr, hW, hpair⟩ := indistinguishable_rank_one X Y x z hx hz hout
    have heq := hdet W 0 (hr.trans hd) (by simp) (by simpa using hW)
    simp [hpair] at heq
  · rintro ⟨⟨a, rfl⟩, ⟨b, rfl⟩⟩ W W' _ _ heq
    simp only [Matrix.mulVecLin_apply, interpolate, heq]

end AttentionFeatureExtrapolation

/-! ### 9. Observational Fiber Range and Saturated Bordered Corners -/

section AttentionFeatureFiber

attribute [local instance] Classical.propDecidable

private theorem same_kernel {p k m : ℕ} (W : Matrix (Fin p) (Fin k) ℝ)
    (X : Matrix (Fin m) (Fin p) ℝ) (h : (X * W).rank = W.rank) :
    LinearMap.ker W.mulVecLin = LinearMap.ker (X * W).mulVecLin := by
  apply Submodule.eq_of_le_of_finrank_eq
  · intro z hz
    change W *ᵥ z = 0 at hz
    change (X * W) *ᵥ z = 0
    rw [← Matrix.mulVec_mulVec, hz, Matrix.mulVec_zero]
  · have h₁ := W.mulVecLin.finrank_range_add_finrank_ker
    have h₂ := (X * W).mulVecLin.finrank_range_add_finrank_ker
    change Module.finrank ℝ (LinearMap.range (X * W).mulVecLin) =
      Module.finrank ℝ (LinearMap.range W.mulVecLin) at h
    omega

private theorem minimum_representative {m n p k d : ℕ}
    (X : Matrix (Fin m) (Fin p) ℝ) (Y : Matrix (Fin k) (Fin n) ℝ)
    (W : Matrix (Fin p) (Fin k) ℝ) (hw : W.rank ≤ d) :
    ∃ B : Matrix (Fin p) (Fin k) ℝ, B.rank ≤ (X * W * Y).rank ∧ X * B * Y = X * W * Y := by
  obtain ⟨U, V, hUV⟩ := (rank_le_iff_factor W).mp hw
  have hf := (fixed_matrix_factor_iff (d := d) (X * W * Y) X Y).mp
    ⟨U, V, by rw [Matrix.mul_assoc X, hUV]⟩
  obtain ⟨P, Q, hpq⟩ := (fixed_matrix_factor_iff (d := (X * W * Y).rank) _ X Y).mpr
    ⟨hf.1, hf.2.1, le_rfl⟩
  exact ⟨P * Q, (Matrix.rank_mul_le_left _ _).trans P.rank_le_width,
    by simpa only [Matrix.mul_assoc] using hpq⟩

private theorem change_query {m p : ℕ} (X : Matrix (Fin m) (Fin p) ℝ)
    (x a : Fin p → ℝ) (hx : x ∉ LinearMap.range X.transpose.mulVecLin) :
    ∃ N : Matrix (Fin p) (Fin p) ℝ, X * N = X ∧ x ᵥ* N = a := by
  obtain ⟨u, hu, hkill⟩ := separating_vector _ x hx
  have hXu : X *ᵥ u = 0 := by
    rw [← Matrix.vecMul_transpose]
    funext j
    exact hkill (X.transpose.col j) ⟨Pi.single j 1, Matrix.mulVec_single_one X.transpose j⟩
  refine ⟨1 + Matrix.vecMulVec u (a - x), ?_, ?_⟩
  · simp [Matrix.mul_add, Matrix.mul_vecMulVec, hXu]
  · rw [Matrix.vecMul_add, Matrix.vecMul_one, Matrix.vecMul_vecMulVec, dotProduct_comm x u, hu]
    simp

private theorem change_key {k n : ℕ} (Y : Matrix (Fin k) (Fin n) ℝ)
    (z b : Fin k → ℝ) (hz : z ∉ LinearMap.range Y.mulVecLin) :
    ∃ N : Matrix (Fin k) (Fin k) ℝ, N * Y = Y ∧ N *ᵥ z = b := by
  obtain ⟨T, ht, ht'⟩ := change_query Y.transpose z b (by simpa using hz)
  exact ⟨T.transpose, by simpa using congrArg Matrix.transpose ht,
    by simpa only [Matrix.mulVec_transpose] using ht'⟩

private def Attains {m n p k : ℕ} (d : ℕ) (X : Matrix (Fin m) (Fin p) ℝ)
    (Y : Matrix (Fin k) (Fin n) ℝ) (W₀ : Matrix (Fin p) (Fin k) ℝ)
    (x : Fin p → ℝ) (z : Fin k → ℝ) (t : ℝ) : Prop :=
  ∃ W : Matrix (Fin p) (Fin k) ℝ, W.rank ≤ d ∧ X * W * Y = X * W₀ * Y ∧ x ⬝ᵥ (W *ᵥ z) = t

private theorem adjust_query {m n p k d : ℕ} (X : Matrix (Fin m) (Fin p) ℝ)
    (Y : Matrix (Fin k) (Fin n) ℝ) (W : Matrix (Fin p) (Fin k) ℝ) (hw : W.rank ≤ d)
    (x : Fin p → ℝ) (z : Fin k → ℝ) (hx : x ∉ LinearMap.range X.transpose.mulVecLin)
    (a : Fin p → ℝ) : Attains d X Y W x z (a ⬝ᵥ (W *ᵥ z)) := by
  obtain ⟨N, hN, hxN⟩ := change_query X x a hx
  refine ⟨N * W, (Matrix.rank_mul_le_right _ _).trans hw, ?_, ?_⟩
  · rw [← Matrix.mul_assoc X N W, hN]
  · rw [← Matrix.mulVec_mulVec, Matrix.dotProduct_mulVec x N, hxN]

private theorem any_nonzero_image {m n p k d : ℕ} (X : Matrix (Fin m) (Fin p) ℝ)
    (Y : Matrix (Fin k) (Fin n) ℝ) (W : Matrix (Fin p) (Fin k) ℝ) (hw : W.rank ≤ d)
    (x : Fin p → ℝ) (z : Fin k → ℝ) (hx : x ∉ LinearMap.range X.transpose.mulVecLin)
    (hz : W *ᵥ z ≠ 0) (t : ℝ) : Attains d X Y W x z t := by
  obtain ⟨a, ha, _⟩ := separating_vector ⊥ (W *ᵥ z) (by simpa using hz)
  simpa [smul_dotProduct, ha] using adjust_query X Y W hw x z hx (t • a)

private theorem with_slack {m n p k d : ℕ} (X : Matrix (Fin m) (Fin p) ℝ)
    (Y : Matrix (Fin k) (Fin n) ℝ) (W₀ : Matrix (Fin p) (Fin k) ℝ) (hw : W₀.rank ≤ d)
    (x : Fin p → ℝ) (z : Fin k → ℝ) (hx : x ≠ 0) (hz : z ≠ 0)
    (hout : ¬(x ∈ LinearMap.range X.transpose.mulVecLin ∧ z ∈ LinearMap.range Y.mulVecLin))
    (hsmall : (X * W₀ * Y).rank < d) (t : ℝ) : Attains d X Y W₀ x z t := by
  obtain ⟨B, hB, hobs⟩ := minimum_representative X Y W₀ hw
  obtain ⟨P, hP, hPobs, hp⟩ := indistinguishable_rank_one X Y x z hx hz hout
  let s := t - x ⬝ᵥ (B *ᵥ z)
  let R : Matrix (Fin p) (Fin k) ℝ := (s • (1 : Matrix (Fin p) (Fin p) ℝ)) * P
  have hR : R = s • P := by simp [R]
  have hRdim : R.rank ≤ 1 := (Matrix.rank_mul_le_right _ _).trans hP
  refine ⟨B + R, ?_, ?_, ?_⟩
  · have hadd : (B + R).rank ≤ B.rank + R.rank := by
      unfold Matrix.rank
      rw [Matrix.mulVecLin_add]
      exact finrank_range_add_le _ _
    omega
  · simp [hR, Matrix.mul_add, Matrix.add_mul, Matrix.mul_smul, Matrix.smul_mul, hPobs, hobs]
  · simp [hR, Matrix.add_mulVec, Matrix.smul_mulVec, dotProduct_add, dotProduct_smul, hp, s]

private theorem new_query_iff {m n p k d : ℕ} (X : Matrix (Fin m) (Fin p) ℝ)
    (Y : Matrix (Fin k) (Fin n) ℝ) (W₀ : Matrix (Fin p) (Fin k) ℝ) (hw : W₀.rank ≤ d)
    (x : Fin p → ℝ) (z : Fin k → ℝ) (hx : x ≠ 0) (hz : z ≠ 0)
    (hxout : x ∉ LinearMap.range X.transpose.mulVecLin) (hzin : z ∈ LinearMap.range Y.mulVecLin)
    (t : ℝ) : Attains d X Y W₀ x z t ↔ t = 0 ∨ (X * W₀ * Y).rank < d ∨ X *ᵥ (W₀ *ᵥ z) ≠ 0 := by
  constructor
  · rintro ⟨W, hr, heq, ht⟩
    by_cases hs : (X * W₀ * Y).rank < d
    · exact .inr (.inl hs)
    by_cases hv : X *ᵥ (W₀ *ᵥ z) = 0
    · left
      have hr₁ := Matrix.rank_mul_le_left (X * W) Y
      rw [heq] at hr₁
      have hr₂ := Matrix.rank_mul_le_right X W
      have hker := same_kernel W X (by omega)
      obtain ⟨b, rfl⟩ := hzin
      have hk : Y.mulVecLin b ∈ LinearMap.ker (X * W).mulVecLin := by
        change (X * W) *ᵥ (Y *ᵥ b) = 0
        simpa only [Matrix.mulVecLin_apply, Matrix.mulVec_mulVec, ← Matrix.mul_assoc, heq] using hv
      rw [← hker] at hk
      change W *ᵥ (Y.mulVecLin b) = 0 at hk
      simpa only [hk, dotProduct_zero] using ht.symm
    · exact .inr (.inr hv)
  · rintro (rfl | hs | hv)
    · simpa using adjust_query X Y W₀ hw x z hxout 0
    · exact with_slack X Y W₀ hw x z hx hz (fun h => hxout h.1) hs t
    · apply any_nonzero_image X Y W₀ hw x z hxout _ t
      exact fun h => hv (by rw [h, Matrix.mulVec_zero])

private theorem flip_attains {m n p k d : ℕ} {X : Matrix (Fin m) (Fin p) ℝ}
    {Y : Matrix (Fin k) (Fin n) ℝ} {W₀ : Matrix (Fin p) (Fin k) ℝ}
    {x : Fin p → ℝ} {z : Fin k → ℝ} {t : ℝ} (h : Attains d X Y W₀ x z t) :
    Attains d Y.transpose X.transpose W₀.transpose z x t := by
  obtain ⟨W, hr, ho, ht⟩ := h
  refine ⟨W.transpose, by simpa only [Matrix.rank_transpose] using hr, ?_, ?_⟩
  · simpa only [Matrix.transpose_mul, Matrix.mul_assoc] using congrArg Matrix.transpose ho
  · simpa only [Matrix.dotProduct_transpose_mulVec] using ht

/-- Full attainable range of a held-out scalar contrast on the specified
observational fiber. A rank-saturated roster can force zero on a feature
outside one observed span. -/
theorem specific_fiber_range {m n p k d : ℕ} (hd : 0 < d) (X : Matrix (Fin m) (Fin p) ℝ)
    (Y : Matrix (Fin k) (Fin n) ℝ) (W₀ : Matrix (Fin p) (Fin k) ℝ) (hw : W₀.rank ≤ d)
    (x : Fin p → ℝ) (z : Fin k → ℝ) (hx : x ≠ 0) (hz : z ≠ 0) (t : ℝ) :
    (∃ W : Matrix (Fin p) (Fin k) ℝ, W.rank ≤ d ∧ X * W * Y = X * W₀ * Y ∧ x ⬝ᵥ (W *ᵥ z) = t) ↔
    (if x ∈ LinearMap.range X.transpose.mulVecLin then
      if z ∈ LinearMap.range Y.mulVecLin then t = x ⬝ᵥ (W₀ *ᵥ z)
      else t = 0 ∨ (X * W₀ * Y).rank < d ∨ (x ᵥ* W₀) ᵥ* Y ≠ 0
     else if z ∈ LinearMap.range Y.mulVecLin then t = 0 ∨ (X * W₀ * Y).rank < d ∨ X *ᵥ (W₀ *ᵥ z) ≠ 0
     else True) := by
  classical
  by_cases hxin : x ∈ LinearMap.range X.transpose.mulVecLin
  · rw [if_pos hxin]
    by_cases hzin : z ∈ LinearMap.range Y.mulVecLin
    · rw [if_pos hzin]
      constructor
      · rintro ⟨W, hr, ho, rfl⟩
        exact (observational_extrapolability_iff hd X Y x z hx hz).mpr ⟨hxin, hzin⟩ W W₀ hr hw ho
      · rintro rfl
        exact ⟨W₀, hw, rfl, rfl⟩
    · rw [if_neg hzin]
      have hflip : Attains d X Y W₀ x z t ↔
          Attains d Y.transpose X.transpose W₀.transpose z x t :=
        ⟨flip_attains, fun h => by simpa only [Matrix.transpose_transpose] using flip_attains h⟩
      change Attains d X Y W₀ x z t ↔ _
      rw [hflip]
      have he := new_query_iff Y.transpose X.transpose W₀.transpose (by simpa using hw)
        z x hz hx (by simpa using hzin) hxin t
      simpa only [← Matrix.transpose_mul, Matrix.rank_transpose, Matrix.mul_assoc,
        Matrix.mulVec_transpose] using he
  · rw [if_neg hxin]
    by_cases hzin : z ∈ LinearMap.range Y.mulVecLin
    · rw [if_pos hzin]
      exact new_query_iff X Y W₀ hw x z hx hz hxin hzin t
    · rw [if_neg hzin, iff_true]
      by_cases hs : (X * W₀ * Y).rank < d
      · exact with_slack X Y W₀ hw x z hx hz (fun h => hxin h.1) hs t
      have hn : W₀ ≠ 0 := by
        rintro rfl
        simp [hd] at hs
      have hb : ∃ b, W₀ *ᵥ b ≠ 0 := by
        by_contra! h
        exact hn (Matrix.ext_iff_mulVec.mpr (by simpa using h))
      obtain ⟨b, hb⟩ := hb
      obtain ⟨N, hNY, hNz⟩ := change_key Y z b hzin
      have ha := any_nonzero_image X Y (W₀ * N) ((Matrix.rank_mul_le_left _ _).trans hw)
        x z hxin (by rwa [← Matrix.mulVec_mulVec, hNz]) t
      obtain ⟨W, hw', ho, ht⟩ := ha
      exact ⟨W, hw', by simpa only [Matrix.mul_assoc, hNY] using ho, ht⟩

/-- If the surrounding row and column are known and compatible, a saturated
central block forces its remaining corner, even for singular rectangular
central blocks. -/
theorem saturated_bordered_corner {m n : ℕ} (A : Matrix (Fin m) (Fin n) ℝ)
    (u : Fin m → ℝ) (v : Fin n → ℝ) (t : ℝ) :
    (Matrix.of (Fin.cons (Fin.cons t (u ᵥ* A)) (fun i => Fin.cons ((A *ᵥ v) i) (A i)))).rank ≤
      A.rank ↔ t = u ⬝ᵥ (A *ᵥ v) := by
  let B := Matrix.of (Fin.cons (Fin.cons t (u ᵥ* A)) (fun i => Fin.cons ((A *ᵥ v) i) (A i)))
  change B.rank ≤ A.rank ↔ _
  constructor
  · intro hb
    let X : Matrix (Fin m) (Fin (m + 1)) ℝ := Matrix.of (fun i j => if j = i.succ then 1 else 0)
    have hXB (i : Fin m) (j : Fin (n + 1)) : (X * B) i j = B i.succ j := by
      simp [X, Matrix.mul_apply, ite_mul]
    have hs : (X * B).submatrix id Fin.succ = A := by
      ext i j
      rw [Matrix.submatrix_apply, hXB]
      rfl
    have hsub := (X * B).rank_submatrix_le id Fin.succ
    rw [hs] at hsub
    have hker := same_kernel B X ((Matrix.rank_mul_le_right _ _).antisymm (hb.trans hsub))
    let w : Fin (n + 1) → ℝ := Fin.cons (1 : ℝ) (-v)
    have hzero : w ∈ LinearMap.ker (X * B).mulVecLin := by
      change (X * B) *ᵥ w = 0
      funext i
      change (∑ j, (X * B) i j * w j) = 0
      simp only [hXB]
      simp only [Matrix.mulVec, dotProduct, w, Fin.sum_univ_succ, B, Matrix.of_apply,
        Fin.cons_zero, Fin.cons_succ, Pi.neg_apply, mul_one, mul_neg, Finset.sum_neg_distrib,
        add_neg_cancel]
    rw [← hker] at hzero
    have htop := congrFun (show B *ᵥ w = 0 from hzero) 0
    change t = _
    rw [Matrix.dotProduct_mulVec]
    change t = ∑ j, (u ᵥ* A) j * v j
    change (∑ j, B 0 j * w j) = 0 at htop
    simp only [w, Fin.sum_univ_succ, B, Matrix.of_apply, Fin.cons_zero, Fin.cons_succ,
      Pi.neg_apply, mul_one, mul_neg, Finset.sum_neg_distrib] at htop
    linarith
  · intro ht
    let P : Matrix (Fin (m + 1)) (Fin m) ℝ := Matrix.of (Fin.cons u (1 : Matrix (Fin m) (Fin m) ℝ))
    let Q : Matrix (Fin n) (Fin (n + 1)) ℝ := Matrix.of
      (fun i => Fin.cons (v i) ((1 : Matrix (Fin n) (Fin n) ℝ) i))
    have hp₀ (j : Fin n) : (P * A) 0 j = (u ᵥ* A) j := rfl
    have hps (i : Fin m) (j : Fin n) : (P * A) i.succ j = A i j := by
      simp [P, Matrix.mul_apply, Matrix.one_apply, ite_mul]
    have hq₀ (i : Fin (m + 1)) : (P * A * Q) i 0 = ∑ j, (P * A) i j * v j := rfl
    have hqs (i : Fin (m + 1)) (j : Fin n) : (P * A * Q) i j.succ = (P * A) i j := by
      simp [Q, Matrix.mul_apply, Matrix.one_apply, mul_ite]
    have hfactor : P * A * Q = B := by
      ext i j
      refine Fin.cases ?_ (fun r => ?_) i <;> refine Fin.cases ?_ (fun c => ?_) j
      · change (P * A * Q) 0 0 = t
        rw [hq₀, ht, Matrix.dotProduct_mulVec]
        simp only [hp₀, dotProduct]
      · rw [hqs, hp₀]
        rfl
      · rw [hq₀]
        simp only [hps, B, Matrix.of_apply, Fin.cons_zero, Fin.cons_succ, Matrix.mulVec, dotProduct]
      · rw [hqs, hps]
        rfl
    rw [← hfactor]
    exact (Matrix.rank_mul_le_left _ _).trans (Matrix.rank_mul_le_right _ _)

end AttentionFeatureFiber

/-! ### 10. Bordered Attention Row Uniqueness -/

section BorderedAttentionRows

/-- A positive three-key probability vector is uniquely determined by its two odds ratios against
the anchor key. -/
theorem normalized_three_key_row_from_ratios (p q : Fin 3 → ℝ)
    (hp : ∀ i, 0 < p i) (hq : ∀ i, 0 < q i)
    (hs : p 0 + p 1 + p 2 = 1) (ht : q 0 + q 1 + q 2 = 1)
    (h0 : p 0 / p 1 = q 0 / q 1) (h2 : p 2 / p 1 = q 2 / q 1) : p = q := by
  have hc0 := (div_eq_div_iff (hp 1).ne' (hq 1).ne').mp h0
  have hc2 := (div_eq_div_iff (hp 1).ne' (hq 1).ne').mp h2
  have h1 : p 1 = q 1 := by
    linear_combination q 1 * hs - p 1 * ht - hc0 - hc2
  rw [h1] at hc0 hc2
  have hzero := mul_right_cancel₀ (hq 1).ne' hc0
  have htwo := mul_right_cancel₀ (hq 1).ne' hc2
  funext i
  fin_cases i <;> assumption

/-- Two candidate rows share the self/anchor ratio from the fresh-query
border. A compatible saturated score rectangle forces the variable/anchor
ratio and hence all three probabilities. -/
theorem row_unique_of_saturated_log_odds_border {m n : ℕ} (A : Matrix (Fin m) (Fin n) ℝ)
    (u : Fin m → ℝ) (v : Fin n → ℝ) (a : ℝ) (p q : Fin 3 → ℝ)
    (hp : ∀ i, 0 < p i) (hq : ∀ i, 0 < q i)
    (hs : p 0 + p 1 + p 2 = 1) (ht : q 0 + q 1 + q 2 = 1)
    (hself : p 2 / p 1 = q 2 / q 1)
    (hr : ∀ z ∈ ({p, q} : Finset (Fin 3 → ℝ)),
      (Matrix.of (Fin.cons (Fin.cons (Real.log (z 0 / z 1) - a) (u ᵥ* A))
        (fun i => Fin.cons ((A *ᵥ v) i) (A i)))).rank ≤ A.rank) : p = q := by
  have hcorner (z : Fin 3 → ℝ) (hz : z ∈ ({p, q} : Finset (Fin 3 → ℝ))) :=
    (saturated_bordered_corner A u v (Real.log (z 0 / z 1) - a)).mp (hr z hz)
  apply normalized_three_key_row_from_ratios p q hp hq hs ht _ hself
  apply Real.log_injOn_pos (div_pos (hp 0) (hp 1)) (div_pos (hq 0) (hq 1))
  linarith [hcorner p (by simp), hcorner q (by simp)]

end BorderedAttentionRows

/-! ### 11. Sparse Attention Observation Nullspace Criterion -/

section SparseAttentionObservation

/-- Rank at most twice the head budget characterizes differences of two
admissible effective bilinear forms. -/
theorem rank_le_double_iff_difference {p k d : ℕ} (T : Matrix (Fin p) (Fin k) ℝ) :
    T.rank ≤ d + d ↔ ∃ U V : Matrix (Fin p) (Fin k) ℝ,
      U.rank ≤ d ∧ V.rank ≤ d ∧ T = U - V := by
  constructor
  · intro ht
    obtain ⟨P, Q, hpq⟩ := (rank_le_iff_factor T).mp ht
    let P₁ := P.submatrix id (Fin.castAdd d)
    let P₂ := P.submatrix id (Fin.natAdd d)
    let Q₁ := Q.submatrix (Fin.castAdd d) id
    let Q₂ := Q.submatrix (Fin.natAdd d) id
    refine ⟨P₁ * Q₁, (-P₂) * Q₂, (Matrix.rank_mul_le_left _ _).trans P₁.rank_le_width,
      (Matrix.rank_mul_le_left _ _).trans (-P₂).rank_le_width, ?_⟩
    rw [← hpq, Matrix.neg_mul, sub_neg_eq_add]
    ext i j
    simp only [Matrix.mul_apply, Fin.sum_univ_add, Matrix.add_apply,
      P₁, P₂, Q₁, Q₂, Matrix.submatrix_apply, id_eq]
  · rintro ⟨U, V, hu, hv, rfl⟩
    obtain ⟨P, Q, rfl⟩ := (rank_le_iff_factor V).mp hv
    have hn : (-(P * Q)).rank ≤ d := by
      rw [← Matrix.neg_mul]
      exact (Matrix.rank_mul_le_left _ _).trans (-P).rank_le_width
    rw [sub_eq_add_neg]
    have hs : (U + -(P * Q)).rank ≤ U.rank + (-(P * Q)).rank := by
      unfold Matrix.rank
      rw [Matrix.mulVecLin_add]
      exact finrank_range_add_le _ _
    omega

/-- Identifiability of any specified linear score from any linear measurement
roster is exactly vanishing on the invisible rank-at-most-twice-budget cone. -/
theorem sparse_score_iff_nullspace {p k d : ℕ} {F : Type*} [AddCommGroup F] [Module ℝ F]
    (E : Matrix (Fin p) (Fin k) ℝ →ₗ[ℝ] F) (s : Matrix (Fin p) (Fin k) ℝ →ₗ[ℝ] ℝ) :
    (∀ U V : Matrix (Fin p) (Fin k) ℝ, U.rank ≤ d → V.rank ≤ d → E U = E V → s U = s V) ↔
    ∀ T : Matrix (Fin p) (Fin k) ℝ, T.rank ≤ d + d → E T = 0 → s T = 0 := by
  constructor
  · intro h T ht hE
    obtain ⟨U, V, hu, hv, rfl⟩ := (rank_le_double_iff_difference T).mp ht
    rw [map_sub, sub_eq_zero] at hE ⊢
    exact h U V hu hv hE
  · intro h U V hu hv hE
    have hr := (rank_le_double_iff_difference (U - V)).mpr ⟨U, V, hu, hv, rfl⟩
    have hs := h (U - V) hr (by simp [hE])
    exact sub_eq_zero.mp (by simpa only [map_sub] using hs)

end SparseAttentionObservation

/-! ## Part III: Reversible & Masked Address Pooling, Compilers, and Projected/Quantitative OV Pooling -/

/-! ### 12. Reversible Address Pooling -/

section ReversibleAddressPooling

/-- The observed key group must be sufficient to reproduce the full query-to-address table
using a single stochastic row for each group. -/
def ReversiblePool {Q K Z : Type*} [Fintype K] [Fintype Z] [DecidableEq Z]
    (L : Q → K → ℝ) (π : K → Z) : Prop :=
  ∃ R : Z → K → ℝ, IsStochasticChannel R ∧
    channelComp (channelComp (rowSoftmax L) (detGarbling π)) R = rowSoftmax L

/-- Reference-centered column for one key address, directly in stored logit units. -/
def keySignature {Q K : Type*} (L : Q → K → ℝ) (i₀ : Q) (j : K) (i : Q) : ℝ :=
  L i j - L i₀ j

/-- Unmasked address pooling is reversible iff every pooled key pair has vanishing four-corner
interaction against every pair of queries. -/
theorem reversiblePool_iff_fourCorner {Q K Z : Type*} [Fintype Q] [Nonempty Q]
    [Fintype K] [Nonempty K] [Fintype Z] [DecidableEq Z]
    (L : Q → K → ℝ) (π : K → Z) :
    ReversiblePool L π ↔ ∀ i i' j j', π j = π j' → fourCorner L i i' j j' = 0 := by
  classical
  let A := rowSoftmax L
  let μ := fun _ : Q => (1 : ℝ)
  let M := outputMass μ A
  have ha (i : Q) (j : K) : 0 < A i j := rowSoftmax_pos L i j
  have hm (j : K) : 0 < M j :=
    Finset.sum_pos (fun i _ => mul_pos zero_lt_one (ha i j)) Finset.univ_nonempty
  have hK : IsStochasticChannel A := fun i => ⟨fun j => (ha i j).le, rowSoftmax_sum_one L i⟩
  have hc := reverse_iff_common_posteriors μ (fun _ => zero_lt_one) hK
    (detGarbling_isStochasticChannel π)
  constructor
  · intro hr i i' j k hpool
    have hj : 0 < detGarbling π j (π j) := by simp [detGarbling]
    have hk : 0 < detGarbling π k (π j) := by simp [detGarbling, hpool]
    have h (u : Q) : A u j / M j = A u k / M k := by
      simpa [μ, M] using hc.mp hr (π j) j k hj hk (hm j) (hm k) u
    have hl (u : Q) :
        Real.log (A u j) - Real.log (M j) = Real.log (A u k) - Real.log (M k) := by
      simpa only [Real.log_div (ha u j).ne' (hm j).ne',
        Real.log_div (ha u k).ne' (hm k).ne'] using congrArg Real.log (h u)
    rw [← log_rowSoftmax_fourCorner_eq]
    change Real.log (A i j) - Real.log (A i k) - Real.log (A i' j) + Real.log (A i' k) = 0
    linarith [hl i, hl i']
  · intro hf
    apply hc.mpr
    intro z j k hj hk _ _ i
    have hπ (u : K) (h : 0 < detGarbling π u z) : π u = z := by
      by_contra hn
      simp [detGarbling, hn] at h
    have he := (hπ j hj).trans (hπ k hk).symm
    let i₀ : Q := Classical.choice ‹Nonempty Q›
    let t := A i₀ j / A i₀ k
    have hprop (u : Q) : A u j = t * A u k := by
      have h := hf u i₀ j k he
      rw [← log_rowSoftmax_fourCorner_eq] at h
      change Real.log (A u j) - Real.log (A u k) - Real.log (A i₀ j) + Real.log (A i₀ k) = 0 at h
      apply (div_eq_iff (ha u k).ne').mp
      apply Real.log_injOn_pos (div_pos (ha u j) (ha u k)) (div_pos (ha i₀ j) (ha i₀ k))
      rw [Real.log_div (ha u j).ne' (ha u k).ne', Real.log_div (ha i₀ j).ne' (ha i₀ k).ne']
      linarith
    have hmass : M j = t * M k := by
      dsimp only [M, outputMass, μ]
      simp_rw [one_mul]
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun u _ => hprop u
    change 1 * A i j / M j = 1 * A i k / M k
    simp only [one_mul]
    apply (div_eq_div_iff (hm j).ne' (hm k).ne').mpr
    rw [hprop i, hmass]
    ring

/-- Every reversible grouping refines the partition by equal signatures; the converse says
every refinement, including that partition itself, is reversible. -/
theorem reversiblePool_iff_refines_signature {Q K Z : Type*} [Fintype Q] [Nonempty Q]
    [Fintype K] [Nonempty K] [Fintype Z] [DecidableEq Z]
    (L : Q → K → ℝ) (π : K → Z) (i₀ : Q) :
    ReversiblePool L π ↔ ∀ j k, π j = π k → keySignature L i₀ j = keySignature L i₀ k := by
  rw [reversiblePool_iff_fourCorner]
  constructor
  · intro h j k hjk
    funext i
    have hc := h i i₀ j k hjk
    unfold keySignature fourCorner at *
    linarith
  · intro h i i' j k hjk
    have hi := congrFun (h j k hjk) i
    have hi' := congrFun (h j k hjk) i'
    unfold keySignature fourCorner at *
    linarith

/-- For a dot-product head the entire decision reduces to raw query and key differences. -/
theorem native_qk_pool_iff {Q K Z D : Type*} [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K]
    [Fintype Z] [DecidableEq Z] [Fintype D] (q : Q → D → ℝ) (k : K → D → ℝ)
    (π : K → Z) :
    ReversiblePool (fun i j => ∑ d, q i d * k j d) π ↔
      ∀ i i' j j', π j = π j' → ∑ d, (q i d - q i' d) * (k j d - k j' d) = 0 := by
  rw [reversiblePool_iff_fourCorner]
  have h (i i' : Q) (j j' : K) :
      fourCorner (fun u v => ∑ d, q u d * k v d) i i' j j' =
      ∑ d, (q i d - q i' d) * (k j d - k j' d) := by
    unfold fourCorner
    rw [← Finset.sum_sub_distrib, ← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun d _ => by ring
  simp_rw [h]

end ReversibleAddressPooling

/-! ### 13. Masked Address Pooling and Full Causal Rigidity -/

section MaskedAddressPooling

/-- Uniform-prior sufficiency for a used finite channel becomes proportionality of the
likelihood columns. Entries within those columns may vanish. -/
theorem deterministic_reverse_iff_proportional {Q K Z : Type*} [Fintype Q] [Fintype K]
    [Nonempty K] [Fintype Z] [DecidableEq Z]
    (A : Q → K → ℝ) (hA : IsStochasticChannel A)
    (used : ∀ j, ∃ i, 0 < A i j) (π : K → Z) :
    (∃ R : Z → K → ℝ, IsStochasticChannel R ∧ channelComp (channelComp A (detGarbling π)) R = A) ↔
      ∀ j k, π j = π k → ∃ t : ℝ, 0 < t ∧ ∀ i, A i j = t * A i k := by
  classical
  let μ := fun _ : Q => (1 : ℝ)
  let M := outputMass μ A
  have hm (j : K) : 0 < M j := by
    obtain ⟨i, hi⟩ := used j
    exact lt_of_lt_of_le (mul_pos zero_lt_one hi)
      (Finset.single_le_sum (s := Finset.univ) (f := fun a => μ a * A a j)
        (fun a _ => mul_nonneg zero_le_one ((hA a).1 j)) (Finset.mem_univ i))
  have hc := reverse_iff_common_posteriors μ (fun _ => zero_lt_one) hA
    (detGarbling_isStochasticChannel π)
  constructor
  · intro hr j k hπ
    have hj : 0 < detGarbling π j (π j) := by simp [detGarbling]
    have hk : 0 < detGarbling π k (π j) := by simp [detGarbling, hπ]
    refine ⟨M j / M k, div_pos (hm j) (hm k), fun i => ?_⟩
    have hi : A i j / M j = A i k / M k := by
      simpa [μ, M] using hc.mp hr (π j) j k hj hk (hm j) (hm k) i
    have h := (div_eq_div_iff (hm j).ne' (hm k).ne').mp hi
    field_simp [(hm k).ne']
    linarith
  · intro h
    apply hc.mpr
    intro z j k hj hk _ _ i
    have hπ (a : K) (ha : 0 < detGarbling π a z) : π a = z := by
      by_contra hn
      simp [detGarbling, hn] at ha
    obtain ⟨t, _, ht⟩ := h j k ((hπ j hj).trans (hπ k hk).symm)
    have hsum : M j = t * M k := by
      dsimp only [M, outputMass, μ]
      simp_rw [one_mul]
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun u _ => ht u
    change 1 * A i j / M j = 1 * A i k / M k
    simp only [one_mul]
    apply (div_eq_div_iff (hm j).ne' (hm k).ne').mpr
    rw [ht i, hsum]
    ring

private noncomputable def maskedEntry {Q K : Type*} (L : Q → K → ℝ) (v : Q → K → Bool)
    (i : Q) (j : K) : ℝ :=
  if v i j then Real.exp (L i j) else 0

/-- Normalized finite logits on the visible keys and exact zeros on the others. -/
noncomputable def maskedSoftmax {Q K : Type*} [Fintype K] (L : Q → K → ℝ) (v : Q → K → Bool)
    (i : Q) (j : K) : ℝ :=
  maskedEntry L v i j / ∑ k, maskedEntry L v i k

/-- Masked softmax address pooling is reversible iff pooled addresses share identical visibility
supports and have vanishing four-corner interactions throughout their common support. -/
theorem masked_reverse_iff_support_and_fourCorner {Q K Z : Type*} [Fintype Q] [Fintype K]
    [Nonempty K] [Fintype Z] [DecidableEq Z]
    (L : Q → K → ℝ) (v : Q → K → Bool)
    (rows : ∀ i, ∃ j, v i j = true) (cols : ∀ j, ∃ i, v i j = true) (π : K → Z) :
    (∃ R : Z → K → ℝ, IsStochasticChannel R ∧
      channelComp (channelComp (maskedSoftmax L v) (detGarbling π)) R = maskedSoftmax L v) ↔
      ∀ j k, π j = π k → (∀ i, v i j = v i k) ∧
        ∀ i i', v i j = true → v i' j = true → fourCorner L i i' j k = 0 := by
  let A := maskedSoftmax L v
  have hn (i : Q) (j : K) : 0 ≤ maskedEntry L v i j := by
    unfold maskedEntry
    split <;> positivity
  have hd (i : Q) : 0 < ∑ k, maskedEntry L v i k := by
    obtain ⟨j, hj⟩ := rows i
    have he : 0 < maskedEntry L v i j := by simp [maskedEntry, hj, Real.exp_pos]
    exact he.trans_le (Finset.single_le_sum (fun j _ => hn i j) (Finset.mem_univ j))
  have hA : IsStochasticChannel A := fun i =>
    ⟨fun j => div_nonneg (hn i j) (hd i).le, by
      change (∑ j, maskedEntry L v i j / ∑ k, maskedEntry L v i k) = 1
      rw [← Finset.sum_div, div_self (hd i).ne']⟩
  have hpos (i : Q) (j : K) : 0 < A i j ↔ v i j = true := by
    change 0 < maskedEntry L v i j / _ ↔ _
    rw [div_pos_iff_of_pos_right (hd i)]
    cases hv : v i j <;> simp [maskedEntry, hv, Real.exp_pos]
  have hused (j : K) : ∃ i, 0 < A i j := by
    obtain ⟨i, hi⟩ := cols j
    exact ⟨i, (hpos i j).mpr hi⟩
  have hr (i : Q) (j k : K) (hj : v i j = true) (hk : v i k = true) :
      A i j / A i k = Real.exp (L i j - L i k) := by
    simp only [A, maskedSoftmax, maskedEntry, hj, hk, if_true, Real.exp_sub]
    exact div_div_div_cancel_right₀ (by simpa [maskedEntry] using (hd i).ne') _ _
  rw [deterministic_reverse_iff_proportional A hA hused π]
  constructor
  · intro h j k hπ
    obtain ⟨t, ht, hprop⟩ := h j k hπ
    have hs (i : Q) : v i j = v i k := by
      apply Bool.eq_iff_iff.mpr
      rw [← hpos, ← hpos, hprop i, mul_pos_iff_of_pos_left ht]
    refine ⟨hs, fun i i' hi hi' => ?_⟩
    have hrat (u : Q) (hu : v u j = true) : Real.exp (L u j - L u k) = t := by
      have hk : v u k = true := (hs u).symm.trans hu
      rw [← hr u j k hu hk, hprop u, mul_div_cancel_right₀ _ ((hpos u k).mpr hk).ne']
    have he := Real.exp_injective ((hrat i hi).trans (hrat i' hi').symm)
    unfold fourCorner
    linarith
  · intro h j k hπ
    obtain ⟨hs, hc⟩ := h j k hπ
    obtain ⟨u, hu⟩ := cols j
    refine ⟨Real.exp (L u j - L u k), Real.exp_pos _, fun i => ?_⟩
    cases hi : v i j with
    | false =>
      have hk := (hs i).symm.trans hi
      simp [A, maskedSoftmax, maskedEntry, hi, hk]
    | true =>
      have hk := (hs i).symm.trans hi
      have hfour := hc i u hi hu
      unfold fourCorner at hfour
      apply (div_eq_iff ((hpos i k).mpr hk).ne').mp
      rw [hr i j k hi hk]
      congr 1
      linarith

/-- The full causal triangle forbids every noninjective address pooling. The obstruction
is a counterexample at an earlier query where its own key is positive and a later key is zero. -/
theorem full_causal_reverse_iff_injective {Z : Type*} [Fintype Z] [DecidableEq Z]
    (n : ℕ) [NeZero n] (A : Fin n → Fin n → ℝ)
    (hA : IsStochasticChannel A) (mask : ∀ i j, 0 < A i j ↔ j ≤ i) (π : Fin n → Z) :
    (∃ R : Z → Fin n → ℝ, IsStochasticChannel R ∧
      channelComp (channelComp A (detGarbling π)) R = A) ↔ Function.Injective π := by
  rw [deterministic_reverse_iff_proportional A hA (fun j => ⟨j, (mask j j).mpr le_rfl⟩) π]
  constructor
  · intro h j k hjk
    obtain ⟨t, ht, hp⟩ := h j k hjk
    have he (i : Fin n) : j ≤ i ↔ k ≤ i := by
      rw [← mask, ← mask, hp, mul_pos_iff_of_pos_left ht]
    exact le_antisymm ((he k).mpr le_rfl) ((he j).mp le_rfl)
  · intro h j k hjk
    have : j = k := h hjk
    subst k
    exact ⟨1, zero_lt_one, by simp⟩

end MaskedAddressPooling

/-! ### 14. Pooled Attention Head Compiler -/

section PooledAttentionCompiler

/-- Relative weight of an original key to its group's representative at a reference query. -/
noncomputable def relativeKeyWeight {Q K Z : Type*} (L : Q → K → ℝ) (π : K → Z) (r : Z → K)
    (i₀ : Q) (j : K) : ℝ :=
  Real.exp (L i₀ j - L i₀ (r (π j)))

private def fiberSum {K Z : Type*} [Fintype K] [DecidableEq Z]
    (π : K → Z) (w : K → ℝ) (z : Z) : ℝ :=
  ∑ j, if π j = z then w j else 0

private theorem sum_fibers {K Z : Type*} [Fintype K] [Fintype Z] [DecidableEq Z]
    (π : K → Z) (w : K → ℝ) : ∑ z, fiberSum π w z = ∑ j, w j := by
  unfold fiberSum
  rw [Finset.sum_comm]
  simp

private theorem fiberSum_pos {K Z : Type*} [Fintype K] [DecidableEq Z]
    (π : K → Z) (w : K → ℝ) (hw : ∀ j, 0 < w j)
    (r : Z → K) (hr : ∀ z, π (r z) = z) (z : Z) : 0 < fiberSum π w z := by
  apply lt_of_lt_of_le (hw (r z))
  have h := Finset.single_le_sum (s := Finset.univ)
    (f := fun j => if π j = z then w j else 0)
    (fun j _ => by split <;> first | exact (hw j).le | exact le_rfl) (Finset.mem_univ (r z))
  simpa only [hr, if_true, fiberSum] using h

private theorem cancel_group_weight (a t s d : ℝ) (ht : t ≠ 0) :
    a * t / d * (s / t) = a * s / d := by
  calc
    a * t / d * (s / t) = (a * s / d) * (t * t⁻¹) := by ring
    _ = a * s / d := by rw [mul_inv_cancel₀ ht, mul_one]

/-- Fixed scalar group bias for a representative key of group `z`. -/
noncomputable def representativeBias {Q K Z : Type*} [Fintype K] [DecidableEq Z]
    (L : Q → K → ℝ) (π : K → Z) (r : Z → K) (i₀ : Q) (z : Z) : ℝ :=
  Real.log (fiberSum π (relativeKeyWeight L π r i₀) z)

/-- Query-independent within-group convex value mixing kernel for group `z`. -/
noncomputable def valueMix {Q K Z : Type*} [Fintype K] [DecidableEq Z]
    (L : Q → K → ℝ) (π : K → Z) (r : Z → K) (i₀ : Q) (z : Z) (j : K) : ℝ :=
  (if π j = z then relativeKeyWeight L π r i₀ j else 0) /
    fiberSum π (relativeKeyWeight L π r i₀) z

/-- The explicit compiled mixing kernel is row-stochastic, including singleton groups. -/
theorem valueMix_stochastic {Q K Z : Type*} [Fintype K] [DecidableEq Z]
    (L : Q → K → ℝ) (π : K → Z) (r : Z → K) (hr : ∀ z, π (r z) = z) (i₀ : Q) :
    IsStochasticChannel (valueMix L π r i₀) := by
  let w := relativeKeyWeight L π r i₀
  have hw (j : K) : 0 < w j := Real.exp_pos _
  intro z
  have hT := fiberSum_pos π w hw r hr z
  refine ⟨fun j => div_nonneg ?_ hT.le, ?_⟩
  · split <;> first | exact (hw j).le | exact le_rfl
  · change (∑ j, (if π j = z then w j else 0) / fiberSum π w z) = 1
    rw [← Finset.sum_div]
    exact div_self hT.ne'

/-- A head compiled from the reference logits reproduces each value intervention. -/
theorem representative_head_value_exact {Q K Z : Type*} [Fintype K] [Fintype Z] [DecidableEq Z]
    (L : Q → K → ℝ) (π : K → Z) (r : Z → K)
    (hr : ∀ z, π (r z) = z) (i₀ : Q) (hc : ∀ i i' j j', π j = π j' → fourCorner L i i' j j' = 0)
    (v : K → ℝ) (i : Q) :
    (∑ j, rowSoftmax L i j * v j) =
      ∑ z, rowSoftmax (fun u z => L u (r z) + representativeBias L π r i₀ z) i z *
        (∑ j, valueMix L π r i₀ z j * v j) := by
  let w := relativeKeyWeight L π r i₀
  let T := fiberSum π w
  let B := representativeBias L π r i₀
  let N := rowSoftmax (fun u z => L u (r z) + B z)
  have hw (j : K) : 0 < w j := Real.exp_pos _
  have hT (z : Z) : 0 < T z := fiberSum_pos π w hw r hr z
  have hfactor (j : K) : Real.exp (L i j) = Real.exp (L i (r (π j))) * w j := by
    have h := hc i i₀ j (r (π j)) (hr _).symm
    unfold fourCorner at h
    change _ = Real.exp _ * Real.exp _
    rw [← Real.exp_add]
    congr 1
    linarith
  have hgroup (z : Z) : Real.exp (L i (r z) + B z) = Real.exp (L i (r z)) * T z := by
    rw [Real.exp_add, show B z = Real.log (T z) from rfl, Real.exp_log (hT z)]
  have hden : (∑ z, Real.exp (L i (r z) + B z)) = ∑ j, Real.exp (L i j) := by
    rw [← sum_fibers π (fun j => Real.exp (L i j))]
    refine Finset.sum_congr rfl fun z _ => ?_
    rw [hgroup]
    change Real.exp (L i (r z)) * (∑ j, if π j = z then w j else 0) =
      ∑ j, if π j = z then Real.exp (L i j) else 0
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    split_ifs with hj
    · simpa [hj] using (hfactor j).symm
    · exact mul_zero _
  have hedge (z : Z) (j : K) : N i z * valueMix L π r i₀ z j =
      if π j = z then rowSoftmax L i j else 0 := by
    by_cases hj : π j = z
    · change (Real.exp (L i (r z) + B z) / (∑ z, Real.exp (L i (r z) + B z))) *
          ((if π j = z then w j else 0) / T z) = _
      rw [if_pos hj, if_pos hj, hden, hgroup, rowSoftmax, hfactor j]
      rw [hj]
      exact cancel_group_weight _ _ _ _ (hT z).ne'
    · simp [valueMix, hj]
  change _ = ∑ z, N i z * (∑ j, valueMix L π r i₀ z j * v j)
  rw [← sum_fibers π (fun j => rowSoftmax L i j * v j)]
  refine Finset.sum_congr rfl fun z _ => ?_
  rw [Finset.mul_sum, fiberSum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [← mul_assoc, hedge]
  split_ifs <;> simp

/-- Any proposed convex, fiber-supported value mixer that works under every independent
value intervention must preserve the original within-group odds. -/
theorem exists_compiled_head_iff_fourCorner {Q K Z : Type*} [Nonempty Q] [Fintype K] [Nonempty K]
    [Fintype Z] [Nonempty Z] [DecidableEq Z]
    (L : Q → K → ℝ) (π : K → Z) (r : Z → K) (hr : ∀ z, π (r z) = z) :
    (∀ i i' j j', π j = π j' → fourCorner L i i' j j' = 0) ↔
      ∃ (b : Z → ℝ) (R : Z → K → ℝ), IsStochasticChannel R ∧
        (∀ z j, π j ≠ z → R z j = 0) ∧ ∀ (v : K → ℝ) (i : Q),
        (∑ j, rowSoftmax L i j * v j) =
          ∑ z, rowSoftmax (fun u a => L u (r a) + b a) i z * (∑ j, R z j * v j) := by
  classical
  constructor
  · intro h
    let i₀ : Q := Classical.choice ‹Nonempty Q›
    refine ⟨_, _, valueMix_stochastic L π r hr i₀, ?_, representative_head_value_exact L π r hr i₀ h⟩
    intro z j hj
    simp [valueMix, hj]
  · rintro ⟨b, R, _, hsupp, hall⟩
    let N := rowSoftmax (fun u z => L u (r z) + b z)
    have h (i : Q) (j : K) : rowSoftmax L i j = N i (π j) * R (π j) j := by
      have h₁ := hall (fun k => if k = j then (1 : ℝ) else 0) i
      have h₂ : rowSoftmax L i j = ∑ z, N i z * R z j := by simpa [mul_ite, N] using h₁
      rw [h₂]
      apply Finset.sum_eq_single (π j)
      · intro z _ hz
        rw [hsupp z j (Ne.symm hz), mul_zero]
      · intro hn
        exact (hn (Finset.mem_univ _)).elim
    have hp (j : K) : 0 < R (π j) j := by
      have hpos := rowSoftmax_pos L (Classical.choice ‹Nonempty Q›) j
      rw [h] at hpos
      exact pos_of_mul_pos_right hpos (rowSoftmax_pos _ _ _).le
    have hlog (i : Q) (j : K) : Real.log (rowSoftmax L i j) =
        Real.log (N i (π j)) + Real.log (R (π j) j) := by
      rw [h, Real.log_mul (rowSoftmax_pos _ _ _).ne' (hp j).ne']
    intro i i' j k he
    rw [← log_rowSoftmax_fourCorner_eq]
    unfold fourCorner
    simp only [hlog, he]
    ring

end PooledAttentionCompiler

/-! ### 15. Pre-Norm Attention Address Compiler and Ball Oscillation -/

section PreNormAddressCompiler

/-- A finite pullback test on the stored operators is equivalent to a single
representative head that works for all residual states and all value assignments. -/
theorem prenorm_basis_iff_compiled_head {E F I K Z : Type*}
    [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    [NormedAddCommGroup F] [InnerProductSpace ℝ F]
    [Fintype I] [Fintype K] [Nonempty K] [Fintype Z] [Nonempty Z] [DecidableEq Z]
    (e : Module.Basis I ℝ E)
    (D eps : ℝ) (hD : 0 < D) (heps : 0 < eps) (C Γ : E →ₗ[ℝ] E)
    (W : E →ₗ[ℝ] F) (b : F) (key : K → F)
    (π : K → Z) (r : Z → K) (hr : ∀ z, π (r z) = z) :
    let L := fun (x : E) (j : K) => inner ℝ (W (prenormVec D eps C Γ x) + b) (key j)
    (∀ j k, π j = π k → ∀ a : I, inner ℝ (W (Γ (C (e a)))) (key j - key k) = 0) ↔
      ∃ (offset : Z → ℝ) (R : Z → K → ℝ), IsStochasticChannel R ∧
        (∀ z j, π j ≠ z → R z j = 0) ∧ ∀ (v : K → ℝ) (x : E),
        (∑ j, rowSoftmax L x j * v j) =
          ∑ z, rowSoftmax (fun u a => L u (r a) + offset a) x z * (∑ j, R z j * v j) := by
  intro L
  rw [← exists_compiled_head_iff_fourCorner L π r hr]
  have corners (x y : E) (j k : K) : fourCorner L x y j k =
      (normScale D eps (C x))⁻¹ * inner ℝ (W (Γ (C x))) (key j - key k) -
      (normScale D eps (C y))⁻¹ * inner ℝ (W (Γ (C y))) (key j - key k) := by
    simp only [fourCorner, L, prenormVec_eq_inv_scale_smul, map_smul, inner_add_left,
      real_inner_smul_left, inner_sub_right]
    ring
  constructor
  · intro h x y j k hjk
    have vanishes (u : E) : inner ℝ (W (Γ (C u))) (key j - key k) = 0 := by
      conv_lhs => rw [← e.sum_repr u]
      simp only [map_sum, map_smul, sum_inner, real_inner_smul_left, h j k hjk,
        mul_zero, Finset.sum_const_zero]
    simp [corners, vanishes]
  · intro h j k hjk a
    have ht := h (e a) 0 j k hjk
    rw [corners] at ht
    simp only [map_zero, inner_zero_left, mul_zero, sub_zero] at ht
    exact (mul_eq_zero.mp ht).resolve_left (inv_ne_zero (normScale_pos hD heps _).ne')

/-- Exact attained change of a normalized key log-odds contrast on a residual ball.
The two optimizing residuals are antipodal in the pulled-back direction. -/
theorem prenorm_logodds_ball_oscillation {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (w : E) (D eps B : ℝ) (hD : 0 < D) (heps : 0 < eps) (hB : 0 ≤ B) :
    let f := fun (x : E) => inner ℝ x w / normScale D eps x
    IsGreatest {t : ℝ | ∃ x y : E, ‖x‖ ≤ B ∧ ‖y‖ ≤ B ∧ t = f x - f y}
      (2 * B * ‖w‖ / Real.sqrt (eps + B ^ 2 / D)) := by
  intro f
  let den := Real.sqrt (eps + B ^ 2 / D)
  have hden : 0 < den := Real.sqrt_pos.mpr (by positivity)
  have hbnd (x : E) (hx : ‖x‖ ≤ B) : ‖normVec D eps x‖ ≤ B / den := by
    have hs := normVec_norm_sq_le_shell hD heps hx
    have heq : (B / den) ^ 2 = D * B ^ 2 / (eps * D + B ^ 2) := by
      rw [div_pow, show den ^ 2 = eps + B ^ 2 / D from Real.sq_sqrt (by positivity)]
      field_simp
    rw [← heq] at hs
    nlinarith [norm_nonneg (normVec D eps x), div_nonneg hB hden.le]
  have hval (x : E) (hx : ‖x‖ ≤ B) : |f x| ≤ B * ‖w‖ / den := by
    calc
      |f x| = |inner ℝ (normVec D eps x) w| := by
        simp [f, normVec, real_inner_smul_left, div_eq_inv_mul]
      _ ≤ ‖normVec D eps x‖ * ‖w‖ := abs_real_inner_le_norm _ _
      _ ≤ (B / den) * ‖w‖ := mul_le_mul_of_nonneg_right (hbnd x hx) (norm_nonneg _)
      _ = _ := by ring
  constructor
  · by_cases hw : w = 0
    · exact ⟨0, 0, by simpa using hB, by simpa using hB, by simp [f, hw]⟩
    have hn := norm_pos_iff.mpr hw
    let x := (B / ‖w‖) • w
    have hnx : ‖x‖ = B := by
      rw [show ‖x‖ = ‖B / ‖w‖‖ * ‖w‖ from norm_smul _ _, Real.norm_eq_abs,
        abs_of_nonneg (div_nonneg hB hn.le), div_mul_cancel₀ _ hn.ne']
    have hdot : inner ℝ x w = B * ‖w‖ := by
      rw [show inner ℝ x w = (B / ‖w‖) * inner ℝ w w from real_inner_smul_left _ _ _,
        real_inner_self_eq_norm_sq]
      field_simp
    exact ⟨x, -x, hnx.le, by simpa [norm_neg] using hnx.le, by
      simp only [f, normScale, norm_neg, hnx, inner_neg_left, hdot]
      ring⟩
  · rintro t ⟨x, y, hx, hy, rfl⟩
    have hup := (abs_le.mp (hval x hx)).2
    have hlo := (abs_le.mp (hval y hy)).1
    change f x - f y ≤ 2 * B * ‖w‖ / den
    linarith [show 2 * B * ‖w‖ / den = 2 * (B * ‖w‖ / den) by ring]

end PreNormAddressCompiler

/-! ### 16. Projected Value Pooling -/

section ProjectedValuePooling

private theorem mix_values {Q K Z E : Type*} [Fintype K] [Fintype Z] [AddCommGroup E] [Module ℝ E]
    (P : Q → Z → ℝ) (R : Z → K → ℝ) (v : K → E) (i : Q) :
    (∑ z, P i z • (∑ j, R z j • v j)) = ∑ j, (channelComp P R i j) • v j := by
  simp only [Finset.smul_sum, smul_smul, channelComp, Finset.sum_smul]
  rw [Finset.sum_comm]

/-- Matching a single affinely independent set of realized projected values forces the
fine address weights. Allowing any query-dependent coarse attention does not enlarge
the valid groupings. -/
theorem projected_value_pool_iff_fourCorner {Q K Z E : Type*} [Nonempty Q] [Fintype K] [Nonempty K]
    [Fintype Z] [Nonempty Z] [DecidableEq Z] [AddCommGroup E] [Module ℝ E]
    (L : Q → K → ℝ) (V : Q → K → E)
    (hV : ∀ i, AffineIndependent ℝ (V i)) (π : K → Z) (r : Z → K)
    (hr : ∀ z, π (r z) = z) :
    (∃ (P : Q → Z → ℝ) (R : Z → K → ℝ), IsStochasticChannel P ∧ IsStochasticChannel R ∧
      (∀ z j, π j ≠ z → R z j = 0) ∧ ∀ i, (∑ j, rowSoftmax L i j • V i j) =
        ∑ z, P i z • (∑ j, R z j • V i j)) ↔
      ∀ i i' j k, π j = π k → fourCorner L i i' j k = 0 := by
  classical
  constructor
  · rintro ⟨P, R, hP, hR, hs, hout⟩
    have heq (i : Q) (j : K) : rowSoftmax L i j = channelComp P R i j := by
      have hp := rowSoftmax_sum_one L i
      have ht := ((channelComp_isStochasticChannel hP hR) i).2
      have hu := (hV i).affineCombination_eq_iff_eq hp ht
      apply hu.mp _ j (Finset.mem_univ _)
      rw [Finset.affineCombination_eq_linear_combination _ _ _ hp,
        Finset.affineCombination_eq_linear_combination _ _ _ ht, ← mix_values]
      exact hout i
    have hfactor (i : Q) (j : K) : rowSoftmax L i j = P i (π j) * R (π j) j := by
      rw [heq, channelComp]
      apply Finset.sum_eq_single (π j)
      · intro z _ hz
        rw [hs z j (Ne.symm hz), mul_zero]
      · intro hn
        exact (hn (Finset.mem_univ _)).elim
    have hlog (i : Q) (j : K) : Real.log (rowSoftmax L i j) =
        Real.log (P i (π j)) + Real.log (R (π j) j) := by
      have h := rowSoftmax_pos L i j
      rw [hfactor] at h ⊢
      exact Real.log_mul (pos_of_mul_pos_left h ((hR _).1 _)).ne'
        (pos_of_mul_pos_right h ((hP _).1 _)).ne'
    intro i i' j k hjk
    rw [← log_rowSoftmax_fourCorner_eq]
    unfold fourCorner
    simp only [hlog, hjk]
    ring
  · intro hf
    obtain ⟨b, R, hR, hs, h⟩ := (exists_compiled_head_iff_fourCorner L π r hr).mp hf
    let N := fun u a => L u (r a) + b a
    refine ⟨rowSoftmax N, R, fun i => ⟨fun z => (rowSoftmax_pos N i z).le,
      rowSoftmax_sum_one N i⟩, hR, hs, fun i => ?_⟩
    rw [mix_values]
    refine Finset.sum_congr rfl fun j _ => ?_
    have he := h (fun a => if a = j then (1 : ℝ) else 0) i
    have hc : rowSoftmax L i j = channelComp (rowSoftmax N) R i j := by
      simpa [channelComp, N, mul_ite] using he
    rw [hc]

end ProjectedValuePooling

/-! ### 17. Quantitative OV Pooling Separation -/

section QuantitativeOVPooling

/-- A single two-coordinate minor of three projected values certifies the affine-independence
premise needed to identify the entire attention row from the head's residual write. -/
theorem three_values_independent_of_minor {D : Type*} (V : Fin 3 → D → ℝ) (x y : D)
    (det : (V 0 x - V 2 x) * (V 1 y - V 2 y) - (V 1 x - V 2 x) * (V 0 y - V 2 y) ≠ 0) :
    AffineIndependent ℝ V := by
  rw [affineIndependent_iff_of_fintype]
  intro w hw hv j
  rw [Finset.weightedVSub_eq_linear_combination _ hw] at hv
  rw [Fin.sum_univ_three] at hw hv
  have coord (c : D) : w 0 * (V 0 c - V 2 c) + w 1 * (V 1 c - V 2 c) = 0 := by
    have e := congrFun hv c
    change w 0 * V 0 c + w 1 * V 1 c + w 2 * V 2 c = 0 at e
    linear_combination e - (V 2 c) * hw
  have h0 : w 0 = 0 := by
    apply (mul_eq_zero.mp ?_).resolve_right det
    linear_combination (V 1 y - V 2 y) * coord x - (V 1 x - V 2 x) * coord y
  have h1 : w 1 = 0 := by
    apply (mul_eq_zero.mp ?_).resolve_right det
    linear_combination (V 0 x - V 2 x) * coord y - (V 0 y - V 2 y) * coord x
  fin_cases j <;> simp_all

private theorem conditional_residual_bound {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (a b m t c : ℝ) (ht : 0 ≤ t) (ht' : t ≤ 1) (u v : E)
    (h : ∀ s z : ℝ, max |s| |z| ≤ c * ‖s • u + z • v‖) :
    |a - t * (a + b)| ≤ c * ‖(a - m * t) • u + (b - m * (1 - t)) • v‖ := by
  let B := c * ‖(a - m * t) • u + (b - m * (1 - t)) • v‖
  obtain ⟨ha, hb⟩ := max_le_iff.mp (h (a - m * t) (b - m * (1 - t)))
  change |a - t * (a + b)| ≤ B
  calc
    |a - t * (a + b)| = |(1 - t) * (a - m * t) - t * (b - m * (1 - t))| := by congr 1; ring
    _ ≤ |(1 - t) * (a - m * t)| + |t * (b - m * (1 - t))| := abs_sub _ _
    _ = (1 - t) * |a - m * t| + t * |b - m * (1 - t)| := by
      rw [abs_mul, abs_mul, abs_of_nonneg (sub_nonneg.mpr ht'), abs_of_nonneg ht]
    _ ≤ (1 - t) * B + t * B := add_le_add (mul_le_mul_of_nonneg_left ha (sub_nonneg.mpr ht'))
      (mul_le_mul_of_nonneg_left hb ht)
    _ = B := by ring

/-- Any common within-group fraction, even with two freely chosen coarse group masses,
incurs enough residual-write error to explain the determinant of the fine probabilities. -/
theorem two_row_write_error_floor {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (a b a' b' m m' t c c' : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b) (ha' : 0 ≤ a') (hb' : 0 ≤ b')
    (ht : 0 ≤ t) (ht' : t ≤ 1) (hc : 0 ≤ c) (hc' : 0 ≤ c') (u v u' v' : E)
    (h : ∀ s z : ℝ, max |s| |z| ≤ c * ‖s • u + z • v‖)
    (h' : ∀ s z : ℝ, max |s| |z| ≤ c' * ‖s • u' + z • v'‖) :
    let d := ‖(a - m * t) • u + (b - m * (1 - t)) • v‖
    let d' := ‖(a' - m' * t) • u' + (b' - m' * (1 - t)) • v'‖
    |a * b' - a' * b| ≤ (c * (a' + b') + c' * (a + b)) * max d d' := by
  intro d d'
  have h₀ := conditional_residual_bound a b m t c ht ht' u v h
  have h₁ := conditional_residual_bound a' b' m' t c' ht ht' u' v' h'
  have h₀' : |a - t * (a + b)| ≤ c * max d d' :=
    h₀.trans (mul_le_mul_of_nonneg_left (le_max_left d d') hc)
  have h₁' : |a' - t * (a' + b')| ≤ c' * max d d' :=
    h₁.trans (mul_le_mul_of_nonneg_left (le_max_right d d') hc')
  calc
    |a * b' - a' * b| = |(a - t * (a + b)) * (a' + b') - (a' - t * (a' + b')) * (a + b)| := by
      congr 1; ring
    _ ≤ |(a - t * (a + b)) * (a' + b')| + |(a' - t * (a' + b')) * (a + b)| := abs_sub _ _
    _ = |a - t * (a + b)| * (a' + b') + |a' - t * (a' + b')| * (a + b) := by
      rw [abs_mul, abs_mul, abs_of_nonneg (add_nonneg ha hb), abs_of_nonneg (add_nonneg ha' hb')]
    _ ≤ (c * max d d') * (a' + b') + (c' * max d d') * (a + b) := add_le_add
      (mul_le_mul_of_nonneg_right h₀' (add_nonneg ha' hb'))
      (mul_le_mul_of_nonneg_right h₁' (add_nonneg ha hb))
    _ = _ := by ring

end QuantitativeOVPooling

/-! ## Part IV: Aggregate Multi-Head Write Identifiability, Native Softmax Sign Obstruction, and Scalar Readout Fibers -/

/-! ### 18. Aggregate Multi-Head Attention Write Identifiability -/

section AggregateAttentionWrite

/-- Under an injective output projection and per-head affinely independent values, a single
aggregate write uniquely identifies all head probability rows. -/
theorem fixed_value_aggregate_iff {h k : ℕ} [NeZero k] {E F : Type*}
    [AddCommGroup E] [Module ℝ E] [AddCommGroup F] [Module ℝ F]
    (V : Fin h → Fin k → E) (O : (Fin h → E) →ₗ[ℝ] F) (hO : Function.Injective O)
    (hV : ∀ i, AffineIndependent ℝ (V i)) (p p' : Fin h → Fin k → ℝ)
    (hs : ∀ i, ∑ j, p i j = 1) (hs' : ∀ i, ∑ j, p' i j = 1) :
    O (fun i => ∑ j, p i j • V i j) = O (fun i => ∑ j, p' i j • V i j) ↔ p = p' := by
  constructor
  · intro he
    have he' := hO he
    funext i j
    have hu := (hV i).affineCombination_eq_iff_eq (hs i) (hs' i)
    apply hu.mp _ j (Finset.mem_univ _)
    rw [Finset.affineCombination_eq_linear_combination _ _ _ (hs i),
      Finset.affineCombination_eq_linear_combination _ _ _ (hs' i)]
    exact congrFun he' i
  · rintro rfl
    rfl

private def aggregateLinearMap {h k : ℕ} {E F : Type*}
    [AddCommGroup E] [Module ℝ E] [AddCommGroup F] [Module ℝ F]
    (V : Fin h → Fin k → E) (O : (Fin h → E) →ₗ[ℝ] F) : (Fin h → Fin k → ℝ) →ₗ[ℝ] F where
  toFun p := O (fun i => ∑ j, p i j • V i j)
  map_add' p p' := by
    rw [← map_add]
    apply congrArg O
    funext i
    simp [add_smul, Finset.sum_add_distrib]
  map_smul' c p := by
    rw [RingHom.id_apply, ← map_smul]
    apply congrArg O
    funext i
    simp [Finset.smul_sum, smul_smul]

/-- Injectivity even on strictly positive probability vectors is equivalent
to the linear map having trivial kernel on all row-mass-zero directions.
Neither injectivity of the full output projection nor positive definiteness
of an ambient Gram matrix is required for this criterion. -/
theorem positive_probabilities_iff_zero_mass_kernel {h k : ℕ} [NeZero k] {E F : Type*}
    [AddCommGroup E] [Module ℝ E] [AddCommGroup F] [Module ℝ F]
    (V : Fin h → Fin k → E) (O : (Fin h → E) →ₗ[ℝ] F) :
    (∀ p p' : Fin h → Fin k → ℝ, (∀ i j, 0 < p i j) → (∀ i j, 0 < p' i j) →
      (∀ i, ∑ j, p i j = 1) → (∀ i, ∑ j, p' i j = 1) →
      O (fun i => ∑ j, p i j • V i j) = O (fun i => ∑ j, p' i j • V i j) → p = p') ↔
    ∀ δ : Fin h → Fin k → ℝ, (∀ i, ∑ j, δ i j = 0) →
      O (fun i => ∑ j, δ i j • V i j) = 0 → δ = 0 := by
  let T := aggregateLinearMap V O
  constructor
  · intro hinj δ hsum hδ
    let big := ∑ i, ∑ j, |δ i j|
    have hbig : 0 ≤ big :=
      Finset.sum_nonneg (fun i _ => Finset.sum_nonneg (fun j _ => abs_nonneg _))
    have habs (i : Fin h) (j : Fin k) : |δ i j| ≤ big := by
      apply (Finset.single_le_sum (fun a _ => abs_nonneg (δ i a)) (Finset.mem_univ j)).trans
      exact Finset.single_le_sum
        (fun a _ => Finset.sum_nonneg (fun b _ => abs_nonneg (δ a b))) (Finset.mem_univ i)
    let a : ℝ := (k : ℝ)⁻¹
    let c := a / (big + 1)
    have hk : 0 < k := Nat.pos_of_ne_zero (NeZero.ne k)
    have ha : 0 < a := inv_pos.mpr (by exact_mod_cast hk)
    have hc : 0 < c := div_pos ha (by linarith)
    have hca : c * (big + 1) = a := by
      unfold c
      exact div_mul_cancel₀ _ (by linarith)
    let uniform : Fin h → Fin k → ℝ := fun _ _ => a
    have hunif (i : Fin h) : ∑ j, uniform i j = 1 := by simp [uniform, a, NeZero.ne k]
    have hp (i : Fin h) (j : Fin k) : 0 < (uniform + c • δ) i j := by
      change 0 < a + c * δ i j
      have hl := neg_abs_le (δ i j)
      have hj := habs i j
      nlinarith [mul_le_mul_of_nonneg_left (show -big ≤ δ i j by linarith) hc.le]
    have hs (i : Fin h) : ∑ j, (uniform + c • δ) i j = 1 := by
      change (∑ j, (uniform i j + c * δ i j)) = 1
      rw [Finset.sum_add_distrib, ← Finset.mul_sum, hsum i, hunif i, mul_zero, add_zero]
    have ht : T (uniform + c • δ) = T uniform := by
      change T δ = 0 at hδ
      rw [map_add, map_smul, hδ, smul_zero, add_zero]
    have he := hinj (uniform + c • δ) uniform hp (fun _ _ => ha) hs hunif ht
    funext i j
    have hv := congrFun (congrFun he i) j
    change a + c * δ i j = a at hv
    exact (mul_eq_zero.mp (show c * δ i j = 0 by linarith)).resolve_left hc.ne'
  · intro hker p p' _ _ hs hs' he
    apply sub_eq_zero.mp
    apply hker (p - p')
    · intro i
      simp only [Pi.sub_apply, Finset.sum_sub_distrib, hs, hs', sub_self]
    · change T p = T p' at he
      change T (p - p') = 0
      rw [map_sub, he, sub_self]

/-- The zero-mass directions have one free coefficient for each nonreference
key in each head. Triviality of their aggregate kernel is joint linear
independence of the corresponding projected value differences. -/
theorem aggregate_kernel_iff_contrast_independent {h k : ℕ} {E : Type*}
    [AddCommGroup E] [Module ℝ E] (V : Fin h → Fin (k + 1) → E) :
    (∀ δ : Fin h → Fin (k + 1) → ℝ, (∀ i, ∑ j, δ i j = 0) →
      (∑ i, ∑ j, δ i j • V i j) = 0 → δ = 0) ↔
      LinearIndependent ℝ (fun p : Fin h × Fin k => V p.1 p.2.succ - V p.1 0) := by
  let expand (g : Fin h × Fin k → ℝ) (i : Fin h) : Fin (k + 1) → ℝ :=
    Fin.cons (-∑ j, g (i, j)) (fun j => g (i, j))
  have hmass (g : Fin h × Fin k → ℝ) (i : Fin h) : ∑ j, expand g i j = 0 := by
    rw [Fin.sum_univ_succ]
    simp [expand]
  have hwrite (g : Fin h × Fin k → ℝ) : (∑ i, ∑ j, expand g i j • V i j) =
      ∑ p : Fin h × Fin k, g p • (V p.1 p.2.succ - V p.1 0) := by
    rw [Fintype.sum_prod_type]
    apply Finset.sum_congr rfl
    intro i _
    rw [Fin.sum_univ_succ]
    simp only [expand, Fin.cons_zero, Fin.cons_succ, neg_smul, Finset.sum_smul, smul_sub,
      Finset.sum_sub_distrib]
    abel
  rw [Fintype.linearIndependent_iff]
  constructor
  · intro hker g hg ij
    have he := hker (expand g) (hmass g) ((hwrite g).trans hg)
    exact congrFun (congrFun he ij.1) ij.2.succ
  · intro hind δ hs hz
    let g (p : Fin h × Fin k) := δ p.1 p.2.succ
    have he : expand g = δ := by
      funext i j
      refine Fin.cases ?_ (fun _ => rfl) j
      have hsum := hs i
      rw [Fin.sum_univ_succ] at hsum
      change -(∑ j : Fin k, δ i j.succ) = δ i 0
      linarith
    have hg := hind g (by rw [← hwrite, he, hz])
    rw [← he]
    funext i j
    refine Fin.cases ?_ (fun t => hg (i, t)) j
    simp only [expand, Fin.cons_zero, hg, Finset.sum_const_zero, neg_zero, Pi.zero_apply]

/-- A single finite list of linear observations on the aggregate determines
all strictly positive normalized rows exactly when the measured value
contrasts, taken jointly over heads, are independent. -/
theorem positive_probabilities_iff_contrast_independent {h k : ℕ} {E : Type*}
    [AddCommGroup E] [Module ℝ E] (V : Fin h → Fin (k + 1) → E) :
    (∀ p p' : Fin h → Fin (k + 1) → ℝ, (∀ i j, 0 < p i j) → (∀ i j, 0 < p' i j) →
      (∀ i, ∑ j, p i j = 1) → (∀ i, ∑ j, p' i j = 1) →
      (∑ i, ∑ j, p i j • V i j) = (∑ i, ∑ j, p' i j • V i j) → p = p') ↔
      LinearIndependent ℝ (fun p : Fin h × Fin k => V p.1 p.2.succ - V p.1 0) := by
  let S : (Fin h → E) →ₗ[ℝ] E := ∑ i, LinearMap.proj i
  have hS (f : Fin h → E) : S f = ∑ i, f i := by
    simp [S, LinearMap.sum_apply, LinearMap.proj_apply]
  have hk := positive_probabilities_iff_zero_mass_kernel V S
  simp only [hS] at hk
  exact hk.trans (aggregate_kernel_iff_contrast_independent V)

/-- Each nonreference key in each head needs one scalar observation for
unrestricted positive-row identification at a single fixed prompt. -/
theorem minimum_observable_coordinates {h k m : ℕ} (V : Fin h → Fin (k + 1) → Fin m → ℝ)
    (hdet : ∀ δ : Fin h → Fin (k + 1) → ℝ, (∀ i, ∑ j, δ i j = 0) →
      (∑ i, ∑ j, δ i j • V i j) = 0 → δ = 0) : h * k ≤ m := by
  simpa using ((aggregate_kernel_iff_contrast_independent V).mp hdet).fintype_card_le_finrank

end AggregateAttentionWrite

/-! ### 19. Native Fixed-Key Softmax Value Identifiability -/

section NativeSoftmaxValueIdentifiability

private theorem positive_exp_step (h f : ℝ) (hz : h = 0 ↔ f = 0) (hp : 0 < h ↔ 0 < f) :
    ∃ w : ℝ, 0 < w ∧ w * Real.exp f = w + h := by
  by_cases hf : f = 0
  · exact ⟨1, zero_lt_one, by simp [hf, hz.mpr hf]⟩
  have he : Real.exp f - 1 ≠ 0 :=
    sub_ne_zero.mpr (fun hh => hf (Real.exp_injective (hh.trans Real.exp_zero.symm)))
  refine ⟨h / (Real.exp f - 1), ?_, ?_⟩
  · by_cases pos : 0 < f
    · exact div_pos (hp.mpr pos) (sub_pos.mpr (Real.one_lt_exp_iff.mpr pos))
    · have hneg : h < 0 := lt_of_le_of_ne (le_of_not_gt (fun hh => pos (hp.mp hh)))
        (fun hh => hf (hz.mp hh))
      exact div_pos_of_neg_of_neg hneg (sub_neg.mpr (Real.exp_lt_one_iff.mpr
        (lt_of_le_of_ne (le_of_not_gt pos) hf)))
  · field_simp
    ring

/-- Complete finite sign obstruction for row identifiability at all common address biases.
Keys and projected values are fixed. Equality means equality of the attention rows,
so unobservable translations of the query are allowed. -/
theorem uniform_bias_identifiability_iff_no_sign_witness {K D E : Type*} [Fintype K] [Nonempty K]
    [Fintype D] [AddCommGroup E] [Module ℝ E] (key : K → D → ℝ) (v : K → E) :
    let A := fun (b : K → ℝ) (q : D → ℝ) =>
      rowSoftmax (fun u j => b j + ∑ a, u a * key j a) q
    (∀ (b : K → ℝ) (q q' : D → ℝ), (∑ j, A b q j • v j) = (∑ j, A b q' j • v j) →
      A b q = A b q') ↔ ¬ ∃ (h : K → ℝ) (d : D → ℝ) (s : ℝ), h ≠ 0 ∧
        (∑ j, h j) = 0 ∧ (∑ j, h j • v j) = 0 ∧
        ∀ j, (h j = 0 ↔ s + ∑ a, d a * key j a = 0) ∧ (0 < h j ↔ 0 < s + ∑ a, d a * key j a) := by
  classical
  intro A
  constructor
  · intro identify
    rintro ⟨h, d, s, hne, hmass, hvalues, hsign⟩
    let dot := fun j : K => ∑ a, d a * key j a
    choose w hwpos he using fun j => positive_exp_step (h j) (s + dot j) (hsign j).1 (hsign j).2
    let S := ∑ j, w j
    have hS : 0 < S := Finset.sum_pos (fun j _ => hwpos j) Finset.univ_nonempty
    let b := fun j => Real.log (w j)
    have h₀ (j : K) : A b 0 j = w j / S := by
      simp [A, rowSoftmax, b, S, Real.exp_log (hwpos _)]
    have hnum (j : K) : Real.exp (b j + dot j) = (w j + h j) / Real.exp s := by
      apply (eq_div_iff (Real.exp_pos _).ne').mpr
      rw [← Real.exp_add, show b j + dot j + s = b j + (s + dot j) by ring,
        Real.exp_add, show Real.exp (b j) = w j from Real.exp_log (hwpos j), he j]
    have h₁ (j : K) : A b d j = (w j + h j) / S := by
      change Real.exp (b j + dot j) / (∑ k, Real.exp (b k + dot k)) = _
      simp_rw [hnum]
      rw [← Finset.sum_div, Finset.sum_add_distrib, hmass, add_zero]
      exact div_div_div_cancel_right₀ (Real.exp_pos _).ne' _ _
    have hv : (∑ j, (A b d j) • v j) = ∑ j, (A b 0 j) • v j := by
      simp_rw [h₁, h₀, div_eq_inv_mul, mul_smul, add_smul]
      rw [← Finset.smul_sum, ← Finset.smul_sum, Finset.sum_add_distrib, hvalues, add_zero]
    have eqs := identify b d 0 hv
    apply hne
    funext j
    have hh := congrFun eqs j
    rw [h₁, h₀, div_left_inj' hS.ne'] at hh
    change h j = 0
    linarith
  · intro noWitness b q q' hout
    by_contra different
    let p := A b q
    let p' := A b q'
    let h := fun j => p j - p' j
    let d := fun a => q a - q' a
    let L := fun (u : D → ℝ) (j : K) => b j + ∑ a, u a * key j a
    let z := fun u => Real.log (∑ k, Real.exp (L u k))
    let s := z q' - z q
    apply noWitness
    refine ⟨h, d, s, ?_, ?_, ?_, fun j => ?_⟩
    · intro zero
      apply different
      funext j
      exact sub_eq_zero.mp (congrFun zero j)
    · dsimp only [h]
      rw [Finset.sum_sub_distrib, show ∑ j, p j = 1 from rowSoftmax_sum_one L q,
        show ∑ j, p' j = 1 from rowSoftmax_sum_one L q', sub_self]
    · simp only [h, sub_smul, Finset.sum_sub_distrib]
      exact sub_eq_zero.mpr hout
    · have he : s + ∑ a, d a * key j a = Real.log (p j) - Real.log (p' j) := by
        rw [show Real.log (p j) = L q j - z q from log_rowSoftmax L q j,
          show Real.log (p' j) = L q' j - z q' from log_rowSoftmax L q' j]
        simp only [d, s, L, sub_mul, Finset.sum_sub_distrib]
        ring
      have hp : 0 < p j := rowSoftmax_pos L q j
      have hp' : 0 < p' j := rowSoftmax_pos L q' j
      rw [he]
      change (p j - p' j = 0 ↔ _) ∧ (0 < p j - p' j ↔ _)
      simp only [sub_eq_zero, sub_pos]
      exact ⟨⟨congrArg Real.log, Real.log_injOn_pos hp hp'⟩, (Real.log_lt_log_iff hp' hp).symm⟩

end NativeSoftmaxValueIdentifiability

/-! ### 20. Scalar Attention Readout Level Fibers -/

section ScalarReadLevelFibers

/-- A level seen at `n` distinct queries of an `n`-address head is the value at every
address. A nonconstant read therefore has at most `n - 1` distinct queries at a level. -/
theorem level_at_n_queries_forces_constant {n : ℕ} [NeZero n] (s v b : Fin n → ℝ)
    (hs : Function.Injective s) (q : Fin n → ℝ) (hq : Function.Injective q) (a : ℝ) :
    let A := rowSoftmax (fun (t : ℝ) j => b j + t * s j)
    (∀ i, (∑ j, A (q i) j * v j) = a) → ∀ j, v j = a := by
  classical
  intro A h
  let c := fun j => Real.exp (b j) * (v j - a)
  have raw (i : Fin n) : ∑ j, c j * Real.exp (s j * q i) = 0 := by
    let L := fun (t : ℝ) (j : Fin n) => b j + t * s j
    let z := ∑ j, Real.exp (L (q i) j)
    have pos : 0 < z := rowSoftmax_denom_pos L (q i)
    have ha : ∑ j, A (q i) j * (v j - a) = 0 := by
      simp only [mul_sub, Finset.sum_sub_distrib, ← Finset.sum_mul, h i,
        show ∑ j, A (q i) j = 1 from rowSoftmax_sum_one L _, one_mul, sub_self]
    calc
      _ = ∑ j, z * (A (q i) j * (v j - a)) := by
        refine Finset.sum_congr rfl fun j _ => ?_
        change Real.exp (b j) * (v j - a) * Real.exp (s j * q i) =
          z * (Real.exp (b j + q i * s j) / z * (v j - a))
        rw [Real.exp_add, mul_comm (s j) (q i)]
        field_simp
      _ = z * (∑ j, A (q i) j * (v j - a)) := (Finset.mul_sum ..).symm
      _ = 0 := by rw [ha, mul_zero]
  let points := Finset.univ.image q
  have card : points.card = n := by simp [points, Finset.card_image_of_injective _ hq]
  let ordered := points.orderEmbOfFin card
  have roots (i : Fin n) : ∑ j, c j * Real.exp (s j * ordered i) = 0 := by
    obtain ⟨t, _, ht⟩ := Finset.mem_image.mp (points.orderEmbOfFin_mem card i)
    change (∑ j, c j * Real.exp (s j * points.orderEmbOfFin card i)) = 0
    rw [← ht]
    exact raw t
  have zero := exponential_coefficients_zero ordered s c ordered.strictMono hs roots
  intro j
  exact sub_eq_zero.mp ((mul_eq_zero.mp (zero j)).resolve_left (Real.exp_pos _).ne')

/-- Prescribe `n` query locations in a head with `n + 1` distinct key rates and arbitrary
fixed bias. A nonzero value assignment has exactly the prescribed zero set. -/
theorem every_maximal_fiber_realized (n : ℕ) (s b : Fin (n + 1) → ℝ) (hs : Function.Injective s)
    (q : Fin n → ℝ) (hq : Function.Injective q) :
    let A := rowSoftmax (fun (t : ℝ) j => b j + t * s j)
    ∃ v : Fin (n + 1) → ℝ, v ≠ 0 ∧ ∀ t : ℝ, (∑ j, A t j * v j) = 0 ↔ ∃ i, q i = t := by
  classical
  intro A
  obtain ⟨r, hr⟩ := (Set.finite_range q).exists_notMem
  let samples := Fin.cons (α := fun _ : Fin (n + 1) => ℝ) r q
  have hinj : Function.Injective samples := Fin.cons_injective_iff.mpr ⟨hr, hq⟩
  let T : (Fin (n + 1) → ℝ) →ₗ[ℝ] (Fin (n + 1) → ℝ) :=
    Matrix.mulVecLin (Matrix.of fun i j => A (samples i) j)
  have eval (w : Fin (n + 1) → ℝ) (i : Fin (n + 1)) :
      T w i = ∑ j, A (samples i) j * w j := rfl
  have ti : Function.Injective T := by
    apply LinearMap.ker_eq_bot.mp
    apply LinearMap.ker_eq_bot'.mpr
    intro w hw
    have zero := level_at_n_queries_forces_constant s w b hs samples hinj 0
      (fun i => (eval w i).symm.trans (congrFun hw i))
    exact funext zero
  let target := Fin.cons (α := fun _ : Fin (n + 1) => ℝ) (1 : ℝ) (fun _ : Fin n => 0)
  obtain ⟨v, hv⟩ := (LinearMap.injective_iff_surjective.mp ti) target
  have nonzero : v ≠ 0 := by
    intro he
    have hh := congrFun hv 0
    simp [he, target] at hh
  have hits (i : Fin n) : ∑ j, A (q i) j * v j = 0 := by
    have h := (eval v i.succ).symm.trans (congrFun hv i.succ)
    simpa [samples, target] using h
  refine ⟨v, nonzero, fun t => ⟨fun ht => ?_, ?_⟩⟩
  · by_contra hn
    have i' : Function.Injective (Fin.cons (α := fun _ : Fin (n + 1) => ℝ) t q) :=
      Fin.cons_injective_iff.mpr ⟨hn, hq⟩
    have allzero (i : Fin (n + 1)) :
        ∑ j, A (Fin.cons (α := fun _ : Fin (n + 1) => ℝ) t q i) j * v j = 0 := by
      refine Fin.cases ?_ (fun k => ?_) i
      · exact ht
      · exact hits k
    exact nonzero (funext (level_at_n_queries_forces_constant s v b hs _ i' 0 allzero))
  · rintro ⟨i, rfl⟩
    exact hits i

/-- The extremal fiber is realizable by an affine functional of the fixed output
vectors if the value family is affinely independent. -/
theorem compiled_affine_read_has_prescribed_fiber {E : Type*} [AddCommGroup E] [Module ℝ E]
    (n : ℕ) (s b : Fin (n + 1) → ℝ) (hs : Function.Injective s) (V : Fin (n + 1) → E)
    (hV : AffineIndependent ℝ V) (q : Fin n → ℝ) (hq : Function.Injective q) :
    let A := rowSoftmax (fun (t : ℝ) j => b j + t * s j)
    ∃ L : ℝ × E →ₗ[ℝ] ℝ, ∀ t : ℝ, L (1, ∑ j, A t j • V j) = 0 ↔ ∃ i, q i = t := by
  classical
  intro A
  obtain ⟨v, _, roots⟩ := every_maximal_fiber_realized n s b hs q hq
  let T : (Fin (n + 1) → ℝ) →ₗ[ℝ] (ℝ × E) :=
    { toFun := fun w => (∑ j, w j, ∑ j, w j • V j)
      map_add' := by intro w w'; simp [add_smul, Finset.sum_add_distrib]
      map_smul' := by intro c w; simp [Finset.mul_sum, Finset.smul_sum, mul_smul] }
  have zero : LinearMap.ker T = ⊥ := by
    apply LinearMap.ker_eq_bot'.mpr
    intro w hw
    have hm : ∑ j, w j = 0 := congrArg Prod.fst hw
    have hv : ∑ j, w j • V j = 0 := congrArg Prod.snd hw
    apply funext
    apply (affineIndependent_iff_of_fintype ℝ V).mp hV w hm
    rwa [Finset.weightedVSub_eq_linear_combination _ hm]
  obtain ⟨inv, recon⟩ := T.exists_leftInverse_of_injective zero
  let value : (Fin (n + 1) → ℝ) →ₗ[ℝ] ℝ :=
    { toFun := fun w => ∑ j, w j * v j
      map_add' := by intro w w'; simp [add_mul, Finset.sum_add_distrib]
      map_smul' := by intro c w; simp [Finset.mul_sum, mul_assoc] }
  refine ⟨value.comp inv, fun t => ?_⟩
  have row : T (A t) = (1, ∑ j, A t j • V j) := by
    apply Prod.ext
    · change (∑ j, A t j) = 1
      exact rowSoftmax_sum_one (fun (u : ℝ) j => b j + u * s j) t
    · rfl
  have hrec := LinearMap.congr_fun recon (A t)
  change inv (T (A t)) = A t at hrec
  rw [← row, LinearMap.comp_apply, hrec]
  exact roots t

end ScalarReadLevelFibers

/-! ### 21. Three-Address Fixed-Bias Scalar Attention Readout -/

section ThreeAddressScalarRead

open Filter Topology

noncomputable section

private def threeAddrWeight (s b : Fin 3 → ℝ) (t : ℝ) (j : Fin 3) : ℝ :=
  Real.exp (b j + t * s j)

private def threeAddrNum (s v b : Fin 3 → ℝ) (t : ℝ) : ℝ :=
  ∑ j, threeAddrWeight s b t j * v j

private def threeAddrDen (s b : Fin 3 → ℝ) (t : ℝ) : ℝ :=
  ∑ j, threeAddrWeight s b t j

private def threeAddrPair (s v b : Fin 3 → ℝ) (h : ℝ) (i j : Fin 3) : ℝ :=
  Real.exp (b i + b j) * (Real.exp (h * s j) - Real.exp (h * s i)) * (v j - v i)

private def threeAddrDiff (s v b : Fin 3 → ℝ) (h t : ℝ) : ℝ :=
  threeAddrPair s v b h 0 1 * Real.exp (t * (s 1 - s 2)) + threeAddrPair s v b h 0 2 +
    threeAddrPair s v b h 1 2 * Real.exp (t * (s 1 - s 0))

private theorem threeAddr_cross (s v b : Fin 3 → ℝ) (h t : ℝ) :
    threeAddrNum s v b (t + h) * threeAddrDen s b t -
      threeAddrNum s v b t * threeAddrDen s b (t + h) =
      Real.exp (t * (s 0 + s 2)) * threeAddrDiff s v b h t := by
  let w := threeAddrWeight s b t
  let e := fun i => Real.exp (h * s i)
  have wshift (i : Fin 3) : threeAddrWeight s b (t + h) i = w i * e i := by
    change Real.exp _ = Real.exp _ * Real.exp _
    rw [← Real.exp_add]
    congr 1; ring
  have wp (i j : Fin 3) : w i * w j =
      Real.exp (b i + b j) * Real.exp (t * (s i + s j)) := by
    change Real.exp _ * Real.exp _ = _
    rw [← Real.exp_add, ← Real.exp_add]
    congr 1; ring
  let term := fun i j => w i * w j * (e j - e i) * (v j - v i)
  have hp (i j : Fin 3) : term i j = Real.exp (t * (s i + s j)) * threeAddrPair s v b h i j := by
    simp only [term, wp, threeAddrPair, e]
    ring
  have ex (i j : Fin 3) : Real.exp (t * (s i + s j)) =
      Real.exp (t * (s 0 + s 2)) * Real.exp (t * (s i + s j - (s 0 + s 2))) := by
    rw [← Real.exp_add]
    congr 1; ring
  calc
    _ = term 0 1 + term 0 2 + term 1 2 := by
      simp only [threeAddrNum, threeAddrDen, Fin.sum_univ_three, wshift]
      change ((w 0 * e 0 * v 0 + w 1 * e 1 * v 1 + w 2 * e 2 * v 2) * (w 0 + w 1 + w 2) -
        (w 0 * v 0 + w 1 * v 1 + w 2 * v 2) * (w 0 * e 0 + w 1 * e 1 + w 2 * e 2)) = _
      dsimp only [term]
      ring
    _ = _ := by
      simp only [hp, threeAddrDiff]
      rw [ex 0 1, ex 1 2, show s 0 + s 1 - (s 0 + s 2) = s 1 - s 2 by ring,
        show s 1 + s 2 - (s 0 + s 2) = s 1 - s 0 by ring]
      ring

private theorem threeAddr_scalar_eq_iff (s v b : Fin 3 → ℝ) (h t : ℝ) :
    let A := rowSoftmax (fun (u : ℝ) j => b j + u * s j)
    (∑ j, A (t + h) j * v j) = (∑ j, A t j * v j) ↔ threeAddrDiff s v b h t = 0 := by
  intro A
  have read (u : ℝ) : (∑ j, A u j * v j) = threeAddrNum s v b u / threeAddrDen s b u := by
    unfold threeAddrNum
    rw [Finset.sum_div]
    refine Finset.sum_congr rfl fun j _ => ?_
    change threeAddrWeight s b u j / threeAddrDen s b u * v j = _
    ring
  have pos (u : ℝ) : 0 < threeAddrDen s b u :=
    rowSoftmax_denom_pos (fun (u : ℝ) j => b j + u * s j) u
  rw [read, read, div_eq_div_iff (pos _).ne' (pos _).ne', ← sub_eq_zero, threeAddr_cross,
    mul_eq_zero, or_iff_right (Real.exp_pos _).ne']

private theorem threeAddr_row_inj (s b : Fin 3 → ℝ) (hs : s 0 < s 2) :
    Function.Injective (rowSoftmax (fun (t : ℝ) j => b j + t * s j)) := by
  let L := fun (t : ℝ) j => b j + t * s j
  intro t u eq
  have h (j : Fin 3) := congrArg Real.log (congrFun eq j)
  have h₀ := h 0
  have h₂ := h 2
  change Real.log (rowSoftmax L t 0) = Real.log (rowSoftmax L u 0) at h₀
  change Real.log (rowSoftmax L t 2) = Real.log (rowSoftmax L u 2) at h₂
  simp only [log_rowSoftmax] at h₀ h₂
  have e : (t - u) * (s 2 - s 0) = 0 := by
    dsimp only [L] at h₀ h₂
    linear_combination h₂ - h₀
  exact sub_eq_zero.mp ((mul_eq_zero.mp e).resolve_right (sub_ne_zero.mpr hs.ne'))

private theorem exp_decay_bot {k : ℝ} (hk : 0 < k) :
    Tendsto (fun t : ℝ => Real.exp (t * k)) atBot (𝓝 0) :=
  Real.tendsto_exp_atBot.comp ((tendsto_mul_const_atBot_of_pos hk).mpr tendsto_id)

private theorem exp_decay_top {k : ℝ} (hk : k < 0) :
    Tendsto (fun t : ℝ => Real.exp (t * k)) atTop (𝓝 0) :=
  Real.tendsto_exp_atBot.comp (tendsto_id.atTop_mul_const_of_neg hk)

private theorem tails_zero {A B C u v : ℝ} (hu : 0 < u) (hv : 0 < v) (hAC : A * C < 0) :
    ∃ t : ℝ, A * Real.exp (t * (-u)) + B + C * Real.exp (t * v) = 0 := by
  let g := fun t : ℝ => A * Real.exp (t * (-u)) + B + C * Real.exp (t * v)
  have cc : Continuous g := by dsimp [g]; fun_prop
  have neg_prod (t x : ℝ) : Real.exp (t * (-x)) * Real.exp (t * x) = 1 := by
    rw [← Real.exp_add, show t * (-x) + t * x = 0 by ring, Real.exp_zero]
  have hL : Tendsto (fun t => g t * Real.exp (t * u)) atBot (𝓝 A) := by
    have heq (t : ℝ) : g t * Real.exp (t * u) =
        A + B * Real.exp (t * u) + C * (Real.exp (t * v) * Real.exp (t * u)) := by
      dsimp only [g]
      linear_combination A * (neg_prod t u)
    simp_rw [heq]
    simpa using (tendsto_const_nhds.add ((exp_decay_bot hu).const_mul B)).add
      (((exp_decay_bot hv).mul (exp_decay_bot hu)).const_mul C)
  have hR : Tendsto (fun t => g t * Real.exp (t * (-v))) atTop (𝓝 C) := by
    have heq (t : ℝ) : g t * Real.exp (t * (-v)) =
        A * (Real.exp (t * (-u)) * Real.exp (t * (-v))) + B * Real.exp (t * (-v)) + C := by
      dsimp only [g]
      linear_combination C * (neg_prod t v)
    simp_rw [heq]
    simpa using ((((exp_decay_top (neg_lt_zero.mpr hu)).mul
      (exp_decay_top (neg_lt_zero.mpr hv))).const_mul A).add
      ((exp_decay_top (neg_lt_zero.mpr hv)).const_mul B)).add tendsto_const_nhds
  have pos {l : Filter ℝ} [NeBot l] {k a : ℝ}
      (hg : Tendsto (fun t => g t * Real.exp (t * k)) l (𝓝 a)) (ha : 0 < a) :
      ∃ t, 0 ≤ g t := by
    obtain ⟨t, ht⟩ := (hg.eventually (eventually_gt_nhds ha)).exists
    exact ⟨t, (pos_of_mul_pos_left ht (Real.exp_pos _).le).le⟩
  have neg {l : Filter ℝ} [NeBot l] {k a : ℝ}
      (hg : Tendsto (fun t => g t * Real.exp (t * k)) l (𝓝 a)) (ha : a < 0) :
      ∃ t, g t ≤ 0 := by
    obtain ⟨t, ht⟩ := (hg.eventually (eventually_lt_nhds ha)).exists
    exact ⟨t, (neg_of_mul_neg_left ht (Real.exp_pos _).le).le⟩
  rcases mul_neg_iff.mp hAC with ⟨ha, hc⟩ | ⟨ha, hc⟩
  · exact mem_range_of_exists_le_of_exists_ge cc (neg hR hc) (pos hL ha)
  · exact mem_range_of_exists_le_of_exists_ge cc (neg hL ha) (pos hR hc)

private theorem pair_factor_positive (s b : Fin 3 → ℝ) {i j : Fin 3} {h : ℝ}
    (hi : s i < s j) (hh : 0 < h) :
    0 < Real.exp (b i + b j) * (Real.exp (h * s j) - Real.exp (h * s i)) :=
  mul_pos (Real.exp_pos _) (sub_pos.mpr (Real.exp_lt_exp.mpr (mul_lt_mul_of_pos_left hi hh)))

/-- At a strict middle extremum, every positive query separation has an alias at the
given, fixed biases. The two queries have different full attention rows. -/
theorem extremum_alias_at_every_step (s v b : Fin 3 → ℝ) (h01 : s 0 < s 1) (h12 : s 1 < s 2) :
    let A := rowSoftmax (fun (t : ℝ) j => b j + t * s j)
    let y := fun t : ℝ => ∑ j, A t j * v j
    (v 0 < v 1 ∧ v 2 < v 1 ∨ v 1 < v 0 ∧ v 1 < v 2) →
      ∀ h : ℝ, 0 < h → ∃ t : ℝ, y (t + h) = y t ∧ A (t + h) ≠ A t := by
  intro A y hv h hh
  have z : threeAddrPair s v b h 0 1 * threeAddrPair s v b h 1 2 < 0 := by
    have p := pair_factor_positive s b h01 hh
    have q := pair_factor_positive s b h12 hh
    unfold threeAddrPair
    rcases hv with ⟨h₀, h₂⟩ | ⟨h₀, h₂⟩
    · exact mul_neg_of_pos_of_neg (mul_pos p (sub_pos.mpr h₀))
        (mul_neg_of_pos_of_neg q (sub_neg.mpr h₂))
    · exact mul_neg_of_neg_of_pos (mul_neg_of_pos_of_neg p (sub_neg.mpr h₀))
        (mul_pos q (sub_pos.mpr h₂))
  obtain ⟨t, ht⟩ :=
    tails_zero (B := threeAddrPair s v b h 0 2) (sub_pos.mpr h12) (sub_pos.mpr h01) z
  refine ⟨t, (threeAddr_scalar_eq_iff _ _ _ _ _).mpr ?_, fun eq => ?_⟩
  · simpa only [threeAddrDiff, neg_sub] using ht
  · have e := threeAddr_row_inj s b (h01.trans h12) eq
    linarith

/-- The regime where the fixed-bias scalar write identifies all native rows, including
ties at one end and constant-value degeneracy. -/
theorem identified_iff_monotone_nonconstant (s v b : Fin 3 → ℝ)
    (h01 : s 0 < s 1) (h12 : s 1 < s 2) :
    let A := rowSoftmax (fun (t : ℝ) j => b j + t * s j)
    let y := fun t : ℝ => ∑ j, A t j * v j
    (∀ t u, y t = y u → A t = A u) ↔ ((v 0 ≤ v 1 ∧ v 1 ≤ v 2 ∧ v 0 < v 2) ∨
      (v 2 ≤ v 1 ∧ v 1 ≤ v 0 ∧ v 2 < v 0)) := by
  intro A y
  constructor
  · intro identifies
    by_contra bad
    by_cases cst : v 0 = v 1 ∧ v 1 = v 2
    · have e : y (0 + 1) = y 0 :=
        (threeAddr_scalar_eq_iff _ _ _ _ _).mpr (by simp [threeAddrDiff, threeAddrPair, cst.1, cst.2])
      have eq := threeAddr_row_inj s b (h01.trans h12) (identifies _ _ e)
      norm_num at eq
    · have hx : v 0 < v 1 ∧ v 2 < v 1 ∨ v 1 < v 0 ∧ v 1 < v 2 := by grind
      obtain ⟨t, he, hn⟩ := extremum_alias_at_every_step s v b h01 h12 hx 1 zero_lt_one
      exact hn (identifies _ _ he)
  · intro order
    have distinct (t u : ℝ) (ht : t < u) : y u ≠ y t := by
      intro hy
      let h := u - t
      have hh : 0 < h := sub_pos.mpr ht
      have htu : t + h = u := by dsimp only [h]; ring
      have e := (threeAddr_scalar_eq_iff s v b h t).mp (by simpa only [htu] using hy)
      have p := pair_factor_positive s b h01 hh
      have q := pair_factor_positive s b (h01.trans h12) hh
      have r := pair_factor_positive s b h12 hh
      have ea := Real.exp_pos (t * (s 1 - s 2))
      have ec := Real.exp_pos (t * (s 1 - s 0))
      unfold threeAddrDiff threeAddrPair at e
      rcases order with ⟨a, z, m⟩ | ⟨z, a, m⟩
      · have x := mul_nonneg (mul_nonneg p.le (sub_nonneg.mpr a)) ea.le
        have y₁ := mul_pos q (sub_pos.mpr m)
        have y₂ := mul_nonneg (mul_nonneg r.le (sub_nonneg.mpr z)) ec.le
        linarith
      · have x := mul_nonpos_of_nonpos_of_nonneg
          (mul_nonpos_of_nonneg_of_nonpos p.le (sub_nonpos.mpr a)) ea.le
        have y₁ := mul_neg_of_pos_of_neg q (sub_neg.mpr m)
        have y₂ := mul_nonpos_of_nonpos_of_nonneg
          (mul_nonpos_of_nonneg_of_nonpos r.le (sub_nonpos.mpr z)) ec.le
        linarith
    intro t u eq
    rcases lt_trichotomy t u with lt | rfl | gt
    · exact (distinct t u lt eq.symm).elim
    · rfl
    · exact (distinct u t gt eq).elim

end

end ThreeAddressScalarRead

/-! ## Part V: Preconditioned Attention Certification and Aggregate Decoder Gain -/

/-! ### 22. Preconditioned Attention Nonsingularity Radius -/

section PreconditionedAttentionRadius

private theorem row_control {n : ℕ} (P : Matrix (Fin n) (Fin n) ℝ) (x : Fin n → ℝ)
    (i : Fin n) (K L : ℝ) (hL : 0 ≤ L) (hv : ∀ j, |x j| ≤ L)
    (hrow : (∑ j, |P i j|) ≤ K) : |(P *ᵥ x) i| ≤ K * L := by
  calc
    |(P *ᵥ x) i| ≤ ∑ j, |P i j| * |x j| := by
      simpa only [Matrix.mulVec, dotProduct, abs_mul] using
        Finset.abs_sum_le_sum_abs (fun j => P i j * x j) Finset.univ
    _ ≤ ∑ j, |P i j| * L :=
      Finset.sum_le_sum (fun j _ => mul_le_mul_of_nonneg_left (hv j) (abs_nonneg _))
    _ = (∑ j, |P i j|) * L := (Finset.sum_mul ..).symm
    _ ≤ K * L := mul_le_mul_of_nonneg_right hrow hL

/-- A computed approximate inverse with certified maximum row-sum residual
and row-sum norm certifies nonsingularity throughout an entrywise box. -/
theorem det_ne_zero_of_preconditioned_budget {n : ℕ} [NeZero n]
    (A B M : Matrix (Fin n) (Fin n) ℝ) (η K ε : ℝ) (hε : 0 ≤ ε)
    (hE : ∀ i, (∑ j, |(1 - B * A) i j|) ≤ η) (hB : ∀ i, (∑ j, |B i j|) ≤ K)
    (hM : ∀ i j, |M i j - A i j| ≤ ε) (hsmall : η + n * K * ε < 1) : M.det ≠ 0 := by
  apply isUnit_iff_ne_zero.mp
  apply (Matrix.isUnit_iff_isUnit_det _).mp
  apply Matrix.linearIndependent_cols_iff_isUnit.mp
  apply Matrix.mulVec_injective_iff.mp
  change Function.Injective M.mulVecLin
  apply LinearMap.ker_eq_bot.mp
  apply Matrix.ker_mulVecLin_eq_bot_iff.mpr
  intro x hMx
  obtain ⟨i, _, hi⟩ := Finset.exists_max_image Finset.univ (fun j => |x j|) Finset.univ_nonempty
  have hmax (j : Fin n) : |x j| ≤ |x i| := hi j (Finset.mem_univ _)
  by_cases hz : |x i| = 0
  · funext j
    exact abs_eq_zero.mp (le_antisymm ((hmax j).trans_eq hz) (abs_nonneg _))
  have hpos : 0 < |x i| := lt_of_le_of_ne (abs_nonneg _) (Ne.symm hz)
  have hdiff (j : Fin n) : (∑ k, |(A - M) j k|) ≤ (n : ℝ) * ε := by
    calc
      _ ≤ ∑ _k : Fin n, ε := Finset.sum_le_sum (fun k _ => by
        simpa only [Matrix.sub_apply, abs_sub_comm] using hM j k)
      _ = _ := by simp
  have hAx (j : Fin n) : |(A *ᵥ x) j| ≤ n * ε * |x i| := by
    simpa only [Matrix.sub_mulVec, hMx, sub_zero] using
      row_control (A - M) x j (n * ε) |x i| hpos.le hmax (hdiff j)
  have hBx := row_control B (A *ᵥ x) i K (n * ε * |x i|) (by positivity) hAx (hB i)
  have hRx := row_control (1 - B * A) x i η |x i| hpos.le hmax (hE i)
  have hvec : (1 - B * A) *ᵥ x + B *ᵥ (A *ᵥ x) = x := by
    rw [Matrix.sub_mulVec, Matrix.one_mulVec, Matrix.mulVec_mulVec, sub_add_cancel]
  have hbound : |x i| ≤ (η + n * K * ε) * |x i| := by
    calc
      |x i| = |((1 - B * A) *ᵥ x) i + (B *ᵥ (A *ᵥ x)) i| := congrArg abs (congrFun hvec i).symm
      _ ≤ |((1 - B * A) *ᵥ x) i| + |(B *ᵥ (A *ᵥ x)) i| := abs_add_le _ _
      _ ≤ η * |x i| + K * (n * ε * |x i|) := add_le_add hRx hBx
      _ = _ := by ring
  linarith [mul_lt_mul_of_pos_right hsmall hpos]

end PreconditionedAttentionRadius

/-! ### 23. Aggregate Decoder Preconditioned Inverse Gain -/

section AggregateDecoderGain

/-- A certified approximate inverse bounds the `ℓ∞` norm of the coefficient vector needed to
explain an `ℓ∞`-bounded perturbation of the measured aggregate coordinates. -/
theorem preconditioned_inverse_gain {n : ℕ} [NeZero n] (M B : Matrix (Fin n) (Fin n) ℝ)
    (η K e : ℝ) (hη : η < 1) (he : 0 ≤ e) (hE : ∀ i, (∑ j, |(1 - B * M) i j|) ≤ η)
    (hB : ∀ i, (∑ j, |B i j|) ≤ K) (x : Fin n → ℝ) (hx : ∀ i, |(M *ᵥ x) i| ≤ e) :
    ∀ i, |x i| ≤ K * e / (1 - η) := by
  have row (A : Matrix (Fin n) (Fin n) ℝ) (v : Fin n → ℝ) (i : Fin n) (L : ℝ)
      (hv : ∀ j, |v j| ≤ L) : |(A *ᵥ v) i| ≤ (∑ j, |A i j|) * L := by
    calc
      _ ≤ ∑ j, |A i j| * |v j| := by
        simpa only [Matrix.mulVec, dotProduct, abs_mul] using
          Finset.abs_sum_le_sum_abs (fun j => A i j * v j) Finset.univ
      _ ≤ ∑ j, |A i j| * L :=
        Finset.sum_le_sum (fun j _ => mul_le_mul_of_nonneg_left (hv j) (abs_nonneg _))
      _ = _ := (Finset.sum_mul ..).symm
  obtain ⟨i, _, hi⟩ := Finset.exists_max_image Finset.univ (fun j => |x j|) Finset.univ_nonempty
  have hmax (j : Fin n) : |x j| ≤ |x i| := hi j (Finset.mem_univ _)
  have hRx := (row (1 - B * M) x i _ hmax).trans (mul_le_mul_of_nonneg_right (hE i) (abs_nonneg _))
  have hBx := (row B (M *ᵥ x) i e hx).trans (mul_le_mul_of_nonneg_right (hB i) he)
  have hvec : (1 - B * M) *ᵥ x + B *ᵥ (M *ᵥ x) = x := by
    rw [Matrix.sub_mulVec, Matrix.one_mulVec, Matrix.mulVec_mulVec, sub_add_cancel]
  have hbound : |x i| ≤ η * |x i| + K * e := by
    calc
      _ = |((1 - B * M) *ᵥ x) i + (B *ᵥ (M *ᵥ x)) i| := congrArg abs (congrFun hvec i).symm
      _ ≤ _ := (abs_add_le _ _).trans (add_le_add hRx hBx)
  intro j
  apply (hmax j).trans
  exact (le_div_iff₀ (by linarith : 0 < 1 - η)).mpr (by linarith)

end AggregateDecoderGain

end StandaloneProofs.MechanisticInterpretability.AttentionLogOddsRankCausalWidthAndAddressPooling
