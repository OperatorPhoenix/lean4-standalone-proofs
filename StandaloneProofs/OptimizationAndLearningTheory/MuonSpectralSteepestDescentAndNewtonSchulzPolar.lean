import Mathlib

/-!
# Muon Spectral-Norm Polar Steepest Descent, Newton–Schulz Convergence, Rectangular LoRA Self-Balancing & Mirror-Descent Geometry

A self-contained Lean 4 formalization uniting spectral-norm polar steepest descent (Muon),
exact scalar and matrix Newton–Schulz polar convergence, `O(m) × O(n)` orthogonal gauge
equivariance and deterministic Pre-Norm bijectivity retention, rectangular LoRA zero-weight-decay
self-balancing, and Bregman mirror-descent / natural-gradient / entropic RLHF geometry:

1. **Spectral Operator Norm, Muon Polar Steepest Descent & Nuclear-vs-Frobenius `√r` Ratio:**
   - Exact equivalence between `ContinuousLinearMap` operator norm and quadratic operator-norm
     inequality (`matOpNorm_le_iff_isOpNormLe`), polar-factor spectral norm bounds
     (`polarFactor_opNorm_le_one`, `polarFactor_opNorm_eq_one`), and exact spectral–nuclear dual
     steepest descent (`muon_polar_steepest_descent`, `muon_polar_steepest_descent_unique`).
   - Exact variational nuclear-norm bridge to balanced SVD LoRA factorizations
     (`svd_polar_matches_lora_balanced_nuclear`), SVD Frobenius norm (`svdMatrix_frobSq`), and the
     sharp `√r` nuclear-vs-Frobenius speedup sandwich (`nuclear_vs_frobenius_sqrt_ratio`).
2. **Exact Newton–Schulz Polar Convergence (Scalar & Matrix Spectral Form):**
   - Exact 3rd-order and 5th-order defect identities (`nsStep_one_sub`, `nsStep5_one_sub_cubic`),
     1-step basin capture `(0, √3) → (0, 1]` (`nsStep_maps_Ioo_sqrt3_into_Ioc_one`), quadratic
     doubling (`nsStep_iter_quadratic_doubling`), geometric bound (`nsStep_iter_geom_bound`), and
     global scalar convergence (`nsStep_iter_tendsto_one`).
   - `O(m) × O(n)` equivariance of matrix Newton–Schulz (`nsMatStep_orthogonal_equivariant`),
     spectral action on SVD iterates (`nsMatStep_svd_eq`, `nsMatStep_iter_svd_eq`), and exact
     Frobenius convergence to the polar factor `U Vᵀ` (`nsMatStep_iter_tendsto_polar`).
3. **`O(m) × O(n)` Orthogonal-Gauge Equivariance & Pre-Norm Invertibility Retention:**
   - Exact orthogonal equivariance of polar updates and operator norms
     (`muon_polar_orthogonal_equivariant`, `matOpNorm_orthogonal_invariant`), compatibility with
     scalar Pre-RMSNorm (`muon_preserves_rmsNorm_orthogonal_gauge`), and an explicit `O(2)`
     symmetry-breaking witness for coordinatewise `sign` / SignSGD updates
     (`signUpdate_breaks_O2_equivariance`).
   - Gradient-norm-independent operator-norm envelopes (`muon_step_opNorm_exact`,
     `muon_weight_opNorm_drift_le`, `muon_multiStep_opNorm_le`) and deterministic single- and
     multi-step Pre-Norm residual bijectivity retention (`muon_preserves_prenorm_bijectivity`,
     `muon_multiStep_preserves_prenorm_bijectivity`).
4. **Rectangular LoRA `O(η²)` Cancellation, Zero-Weight-Decay Self-Balancing & `4 : 1` FFN Witness:**
   - Exact `O(η²)` Gram-imbalance cancellation across all rectangular aspect ratios `m ≠ n` for
     deterministic, weight-decayed, and finite mini-batch Muon polar updates
     (`muon_gramImbalance_second_order_cancel`, `muon_minibatch_expected_gramImbalance_exact`,
     `muon_minibatch_zero_mean_preserves_balanced`), paired with an explicit rank-deficiency
     boundary witness (`rank_deficient_polar_breaks_second_order_cancel`).
   - Exact all-orders aligned SVD evolution (`aligned_svd_muon_gramImbalance_exact`), all-step-size
     balanced invariance (`aligned_svd_muon_balanced_invariant`), exact Frobenius dissipation
     (`aligned_svd_muon_frobSq_dissipation_exact`), strict zero-weight-decay contraction on
     `0 < η < min_k (σ_{B,k} + σ_{A,k})` (`aligned_svd_muon_frobSq_strict_contraction`), sharp
     overshoot boundary (`aligned_svd_muon_frobSq_overshoot_strict_increase`), 1-step exact balance
     (`aligned_svd_muon_one_step_exact_balance`), and a concrete `4 : 1` FFN witness contrasting
     Muon (`0` expected defect, 1-step rescue at `η = 3/2`) against Euclidean SGD (`+3 η²` defect,
     `+25%` equilibrium overhead).
5. **Mirror Descent, Natural Gradient & Entropic RLHF Geometry:**
   - Hilbert-space and simplex Bregman three-point identities (`bregman_three_point_identity`,
     `bregmanFin_three_point_identity`), negative-entropy Bregman = KL divergence
     (`bregmanDivFin_negEntropy_eq_klDiv`, `klDiv_three_point_identity`), and exact equivalence of
     entropic mirror descent / Multiplicative Weights (Hedge) with 1-step KL-tilted RLHF
     (`mirrorDescentStep_eq_rlhf_tiltedSoftmax`, `mirrorDescent_unique_proximal_minimizer`,
     `mirrorDescent_step_three_point_exact`).
   - Exact softmax directional score derivative (`hasDerivAt_log_softmax_path`), Fisher information
     = covariance Jacobian (`fisherBilinear_eq_softmaxJacobian`,
     `fisherQuadForm_eq_softmaxJacobian_quad`, `fisherQuadForm_popoviciu_le`,
     `fisherQuadForm_eq_zero_iff_const`).
   - Pinsker-derived `O(√(T log N))` telescoping mirror-descent regret
     (`mirrorDescent_one_step_regret_osc`, `mirrorDescent_telescoping_regret_bound`,
     `mirrorDescent_uniform_regret_le_sqrt`), iterated RLHF closed form and Jeffreys reward gain
     (`iteratedRLHF_closed_form`, `iteratedRLHF_step_jeffreys_gain`,
     `iteratedRLHF_total_jeffreys_gain`), and prior-invariant Birkhoff–Dobrushin–Hodge contraction
     (`tiltedSoftmax_row_dobrushin_le_tanh_hodge`, `iteratedRLHF_row_dobrushin_le_tanh_hodge`).

## Prior Art & Attribution

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`
  + `Conditional Reduction / Cross-Domain Bridge`.
- **Verified Literature Citations:**
  - **Jeremy Bernstein and Laker Newhouse (2024)**, *"Old Optimizer, New Norm: An Anthology"* and
    *"Modular Duality in Deep Learning"* — steepest descent under the matrix spectral (operator)
    norm yields the orthogonal polar factor `U Vᵀ`, with nuclear-vs-Frobenius duality.
  - **Keller Jordan et al. (2024)**, *"Muon: An optimizer for hidden layers in neural networks"* —
    practical MomentUm Orthogonalized by Newton–Schulz optimizer using odd-polynomial
    Newton–Schulz iterations.
  - **Liu Ziyin, Botao Wang, Zhiyuan Li, and Lei Wu (NeurIPS 2024)**, *"Parameter Symmetry and
    Noise Equilibrium of SGD"* (`arXiv:2402.07193`) — dimensional rectangular isotropic-noise
    equilibrium `n Bᵀ B = m A Aᵀ` for factorized layers.
  - **Lev M. Bregman (1967)**, *"The relaxation method of finding the common point of convex sets
    and its application to the solution of problems in convex programming"*, *USSR Computational
    Mathematics and Mathematical Physics* 7(3), pp. 200–217 — Bregman divergences and three-point
    identity.
  - **Arkadi S. Nemirovski and David B. Yudin (1983)**, *Problem Complexity and Method Efficiency
    in Optimization*, Wiley — mirror descent.
  - **Sham M. Kakade (NeurIPS 2001)**, *"A Natural Policy Gradient"* — Fisher-information natural
    policy gradient.
  - **Sanjeev Arora, Elad Hazan, and Satyen Kale (2012)**, *"The Multiplicative Weights Update
    Method: A Meta-Algorithm and Applications"*, *Theory of Computing* 8, pp. 121–164.
  - **Rafael Rafailov, Archit Sharma, Eric Mitchell, Stefano Ermon, Christopher D. Manning, and
    Chelsea Finn (NeurIPS 2023)**, *"Direct Preference Optimization: Your Language Model is
    Secretly a Reward Model"* — KL-regularized tilted Boltzmann RLHF policy characterization.
  - **Roland L. Dobrushin (1956)**, **Garrett Birkhoff (1957)**, and **Eberhard Hopf (1963)** —
    total-variation ergodicity coefficient and projective `tanh(Ω / 4)` contraction.

## Scope & Non-Claims

- Applies to exact matrix polar factors `U Vᵀ` and exact Newton–Schulz polynomial iterations in
  real arithmetic on finite-dimensional matrices. The rectangular LoRA all-orders self-balancing
  theorem assumes aligned singular subspaces (exact `O(η²)` cancellation holds for arbitrary
  general matrices without alignment); does not analyze finite-precision `bf16` rounding error in
  5-step Newton–Schulz GPU kernels or momentum-buffer coupling across steps.
- At the 1-step exact-balance step size `η = (σ_B + σ_A) / 2` with `σ_B ≠ σ_A`, the smaller factor
  singular value crosses zero (`min(σ_B, σ_A) - η < 0`) while achieving exact Gram balance
  `B₁ᵀ B₁ = A₁ A₁ᵀ`; strictly positive singular values on both factors are preserved whenever
  `0 < η < min_k min(σ_{B,k}, σ_{A,k})`.
- The mirror-descent, softmax-Fisher, and iterated-RLHF results apply to finite action alphabets
  and exact population objectives (finite-horizon online linear mirror descent and exact
  KL-regularized Boltzmann updates); they do not model stochastic gradient noise in online mirror
  descent, neural function-approximation error in RLHF, or continuous action spaces.
-/

namespace StandaloneProofs.OptimizationAndLearningTheory.MuonSpectralSteepestDescentAndNewtonSchulzPolar

set_option autoImplicit false

open scoped BigOperators Matrix
open Finset Filter Topology

noncomputable section

/-! ## Section 0: Self-Contained Algebraic & Analytic Primitives -/

section MatrixAndPreNormPrimitives

/-- Squared Frobenius norm of a real finite matrix: `‖M‖_F² = ∑ i, ∑ j, (M i j)²`. -/
def frobSq {p q : ℕ} (M : Matrix (Fin p) (Fin q) ℝ) : ℝ :=
  ∑ i : Fin p, ∑ j : Fin q, (M i j) ^ 2

/-- Combined LoRA Frobenius factor penalty `‖B‖_F² + ‖A‖_F²`. -/
def loraCost {m r n : ℕ} (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) : ℝ :=
  frobSq B + frobSq A

theorem frobSq_nonneg {p q : ℕ} (M : Matrix (Fin p) (Fin q) ℝ) : 0 ≤ frobSq M :=
  Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => sq_nonneg _

theorem frobSq_transpose {p q : ℕ} (M : Matrix (Fin p) (Fin q) ℝ) :
    frobSq M.transpose = frobSq M := by
  unfold frobSq; rw [Finset.sum_comm]; rfl

theorem frobSq_smul {p q : ℕ} (s : ℝ) (M : Matrix (Fin p) (Fin q) ℝ) :
    frobSq (s • M) = s ^ 2 * frobSq M := by
  unfold frobSq; simp only [Matrix.smul_apply, smul_eq_mul, mul_pow, ← Finset.mul_sum]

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

/-- Gram imbalance tensor `I(B, A) = Bᵀ B - A Aᵀ`. -/
def gramImbalance {m r n : ℕ} (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    Matrix (Fin r) (Fin r) ℝ :=
  Bᵀ * B - A * Aᵀ

theorem gramImbalance_eq_zero_iff {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    gramImbalance B A = 0 ↔ Bᵀ * B = A * Aᵀ :=
  sub_eq_zero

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
    Matrix.add_apply, Matrix.sub_apply, Matrix.smul_apply, smul_eq_mul, Matrix.mul_assoc]
  ring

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

private theorem sum_smul_mul_right_aux {ι : Type*} {a b c : ℕ} (s : Finset ι) (p : ι → ℝ)
    (X : ι → Matrix (Fin a) (Fin b) ℝ) (Y : Matrix (Fin b) (Fin c) ℝ) :
    ∑ i ∈ s, p i • (X i * Y) = (∑ i ∈ s, p i • X i) * Y := by
  rw [Matrix.sum_mul]; exact Finset.sum_congr rfl fun _ _ => (Matrix.smul_mul _ _ _).symm

private theorem sum_smul_mul_left_aux {ι : Type*} {a b c : ℕ} (s : Finset ι) (p : ι → ℝ)
    (X : Matrix (Fin a) (Fin b) ℝ) (Y : ι → Matrix (Fin b) (Fin c) ℝ) :
    ∑ i ∈ s, p i • (X * Y i) = X * (∑ i ∈ s, p i • Y i) := by
  rw [Matrix.mul_sum]; exact Finset.sum_congr rfl fun _ _ => (Matrix.mul_smul _ _ _).symm

private theorem transpose_sum_smul_aux {ι : Type*} {a b : ℕ} (s : Finset ι) (p : ι → ℝ)
    (X : ι → Matrix (Fin a) (Fin b) ℝ) :
    (∑ i ∈ s, p i • X i)ᵀ = ∑ i ∈ s, p i • (X i)ᵀ := by
  ext r c; simp only [Matrix.transpose_apply, Matrix.sum_apply, Matrix.smul_apply, smul_eq_mul]

private theorem second_moment_right_bias_variance {ι : Type*} {m n : ℕ} (s : Finset ι) (p : ι → ℝ)
    (hp : ∑ i ∈ s, p i = 1) (G : ι → Matrix (Fin m) (Fin n) ℝ) :
    ∑ i ∈ s, p i • ((G i)ᵀ * G i) =
      (weightedMean s p G)ᵀ * (weightedMean s p G) + rightNoiseCov s p G := by
  let Gbar := weightedMean s p G
  let ξ : ι → Matrix (Fin m) (Fin n) ℝ := fun i => G i - Gbar
  have hξ0 : ∑ i ∈ s, p i • ξ i = 0 := by
    simp_rw [ξ, smul_sub]
    rw [Finset.sum_sub_distrib, ← Finset.sum_smul, hp, one_smul]
    exact sub_self Gbar
  have hexpand : ∀ i : ι, p i • ((G i)ᵀ * G i) =
      p i • (Gbarᵀ * Gbar) + p i • ((ξ i)ᵀ * Gbar) + p i • (Gbarᵀ * ξ i) + p i • ((ξ i)ᵀ * ξ i) := fun i => by
    rw [show G i = ξ i + Gbar by simp [ξ], Matrix.transpose_add, Matrix.add_mul, Matrix.mul_add, Matrix.mul_add]
    simp only [smul_add]; abel
  calc ∑ i ∈ s, p i • ((G i)ᵀ * G i)
      = ∑ i ∈ s, (p i • (Gbarᵀ * Gbar) + p i • ((ξ i)ᵀ * Gbar) + p i • (Gbarᵀ * ξ i) + p i • ((ξ i)ᵀ * ξ i)) :=
        Finset.sum_congr rfl fun i _ => hexpand i
    _ = ((∑ i ∈ s, p i) • (Gbarᵀ * Gbar)) + ((∑ i ∈ s, p i • ξ i)ᵀ * Gbar) +
          (Gbarᵀ * (∑ i ∈ s, p i • ξ i)) + rightNoiseCov s p G := by
        rw [Finset.sum_add_distrib, Finset.sum_add_distrib, Finset.sum_add_distrib, ← Finset.sum_smul,
          sum_smul_mul_right_aux, ← transpose_sum_smul_aux, sum_smul_mul_left_aux]; rfl
    _ = Gbarᵀ * Gbar + rightNoiseCov s p G := by
        rw [hp, one_smul, hξ0, Matrix.transpose_zero, Matrix.zero_mul, Matrix.mul_zero, add_zero, add_zero]

private theorem second_moment_left_bias_variance {ι : Type*} {m n : ℕ} (s : Finset ι) (p : ι → ℝ)
    (hp : ∑ i ∈ s, p i = 1) (G : ι → Matrix (Fin m) (Fin n) ℝ) :
    ∑ i ∈ s, p i • (G i * (G i)ᵀ) =
      (weightedMean s p G) * (weightedMean s p G)ᵀ + leftNoiseCov s p G := by
  have h := second_moment_right_bias_variance s p hp (fun i => (G i)ᵀ)
  have hmean : weightedMean s p (fun i => (G i)ᵀ) = (weightedMean s p G)ᵀ :=
    (transpose_sum_smul_aux s p G).symm
  have hcov : rightNoiseCov s p (fun i => (G i)ᵀ) = leftNoiseCov s p G := by
    unfold rightNoiseCov leftNoiseCov
    dsimp only; rw [hmean]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [← Matrix.transpose_sub, Matrix.transpose_transpose]
  simpa only [Matrix.transpose_transpose, hmean, hcov] using h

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
  have hstep : ∀ i : ι,
      p i • gramImbalance (gdWeightDecayStepB η lam (G i) B A) (gdWeightDecayStepA η lam (G i) B A) =
        p i • (((1 - η * lam) ^ 2) • gramImbalance B A) +
          (η ^ 2) • (p i • (A * ((G i)ᵀ * G i) * Aᵀ) - p i • (Bᵀ * (G i * (G i)ᵀ) * B)) := fun i => by
    rw [discrete_gd_weightDecay_noether_defect_exact η lam (G i) B A, smul_add]
    congr 1; rw [smul_comm, smul_sub]; simp only [Matrix.mul_assoc]
  have hdrift : ∑ i ∈ s, p i • gramImbalance (gdWeightDecayStepB η lam (G i) B A)
      (gdWeightDecayStepA η lam (G i) B A) =
      (η ^ 2 * ((m : ℝ) - (n : ℝ)) * v) • (Bᵀ * B) := by
    rw [Finset.sum_congr rfl fun i _ => hstep i, Finset.sum_add_distrib, ← Finset.sum_smul, hp, one_smul,
      ← Finset.smul_sum, Finset.sum_sub_distrib, sum_smul_mul_right_aux, sum_smul_mul_left_aux,
      second_moment_right_bias_variance s p hp G, sum_smul_mul_right_aux, sum_smul_mul_left_aux,
      second_moment_left_bias_variance s p hp G, hmean, hbal, hCovR, hCovL]
    simp only [smul_zero, zero_add, Matrix.transpose_zero, Matrix.zero_mul, Matrix.mul_smul,
      Matrix.smul_mul, Matrix.mul_one, ← hgram_eq, ← sub_smul, smul_smul]
    congr 1; ring
  refine ⟨balanced_gram_global_min B A hgram_eq, hdrift, fun hη hv hBne => ?_⟩
  rw [hdrift, smul_eq_zero]
  refine ⟨fun h => ?_, fun hmn => Or.inl (by rw [hmn]; ring)⟩
  have hcoef : η ^ 2 * ((m : ℝ) - (n : ℝ)) * v = 0 := h.resolve_right hBne
  have h2 : (m : ℝ) - (n : ℝ) = 0 :=
    (mul_eq_zero.mp ((mul_eq_zero.mp hcoef).resolve_right hv)).resolve_left (pow_ne_zero 2 hη)
  exact Nat.cast_injective (sub_eq_zero.mp h2)

/-- Relative Frobenius / nuclear-norm overhead at Gram-balance ratio `κ > 0`:
`aspectOverhead κ = (√κ - 1)² / (2 √κ)`. -/
def aspectOverhead (κ : ℝ) : ℝ :=
  (Real.sqrt κ - 1) ^ 2 / (2 * Real.sqrt κ)

theorem aspectOverhead_four : aspectOverhead 4 = 1 / 4 := by
  unfold aspectOverhead
  have h4 : Real.sqrt 4 = 2 := by
    rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]
  rw [h4]; norm_num

theorem ffn_4to1_exact_quarter_overhead {m r n : ℕ} (hn : 0 < n) (h4 : (m : ℝ) = 4 * (n : ℝ))
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (heq : (n : ℝ) • (Bᵀ * B) = (m : ℝ) • (A * Aᵀ)) :
    let s := (Real.sqrt 2)⁻¹
    (s • B) * (s⁻¹ • A) = B * A ∧
      (s • B)ᵀ * (s • B) = (s⁻¹ • A) * (s⁻¹ • A)ᵀ ∧
      loraCost B A = (5 / 4 : ℝ) * loraCost (s • B) (s⁻¹ • A) ∧
      loraCost B A - loraCost (s • B) (s⁻¹ • A) = (1 / 4 : ℝ) * loraCost (s • B) (s⁻¹ • A) := by
  intro s
  have hn_pos : (0 : ℝ) < n := Nat.cast_pos.mpr hn
  have heq4 : Bᵀ * B = (4 : ℝ) • (A * Aᵀ) := by
    have h1 := congrArg ((n : ℝ)⁻¹ • ·) heq
    simp only [smul_smul, inv_mul_cancel₀ hn_pos.ne', one_smul] at h1
    rw [h1, h4]; congr 1; field_simp [hn_pos.ne']
  have hs2_pos : 0 < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  have hs_ne : s ≠ 0 := inv_ne_zero hs2_pos.ne'
  have hs2 : s ^ 2 = (2 : ℝ)⁻¹ := by dsimp only [s]; rw [inv_pow, Real.sq_sqrt (by norm_num)]
  have hsinv2 : (s⁻¹) ^ 2 = 2 := by dsimp only [s]; rw [inv_inv, Real.sq_sqrt (by norm_num)]
  have hprod : (s • B) * (s⁻¹ • A) = B * A := by
    rw [Matrix.smul_mul, Matrix.mul_smul, smul_smul, mul_inv_cancel₀ hs_ne, one_smul]
  have hbal : (s • B)ᵀ * (s • B) = (s⁻¹ • A) * (s⁻¹ • A)ᵀ := by
    rw [Matrix.transpose_smul, Matrix.transpose_smul, Matrix.smul_mul, Matrix.mul_smul,
      Matrix.smul_mul, Matrix.mul_smul, smul_smul, smul_smul, ← sq, ← sq, hs2, hsinv2,
      heq4, smul_smul]
    congr 1; norm_num
  have hfB : frobSq B = 4 * frobSq A := by
    rw [frobSq_eq_trace_transpose_mul B, frobSq_eq_trace_mul_transpose A, heq4,
      Matrix.trace_smul, smul_eq_mul]
  have hcost_orig : loraCost B A = 5 * frobSq A := by unfold loraCost; rw [hfB]; ring
  have hcost_bal : loraCost (s • B) (s⁻¹ • A) = 4 * frobSq A := by
    unfold loraCost; rw [frobSq_smul, frobSq_smul, hs2, hsinv2, hfB]; ring
  exact ⟨hprod, hbal, by linarith, by linarith⟩

/-- Scalar-gain RMSNorm on `Fin d → ℝ`. -/
def rmsDenom {d : ℕ} (eps : ℝ) (x : Fin d → ℝ) : ℝ :=
  Real.sqrt ((dotProduct x x) / (d : ℝ) + eps)

def rmsNormScalar {d : ℕ} (eps c : ℝ) (x : Fin d → ℝ) : Fin d → ℝ :=
  (rmsDenom eps x)⁻¹ • (c • x)

theorem rmsNormScalar_orthogonal_equivariant {d : ℕ} (eps c : ℝ)
    (Q : Matrix (Fin d) (Fin d) ℝ) (hQ : Qᵀ * Q = 1) (x : Fin d → ℝ) :
    rmsNormScalar eps c (Q *ᵥ x) = Q *ᵥ rmsNormScalar eps c x := by
  have hdot : dotProduct (Q *ᵥ x) (Q *ᵥ x) = dotProduct x x := by
    rw [Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose, Matrix.mulVec_mulVec, hQ, Matrix.one_mulVec]
  unfold rmsNormScalar rmsDenom
  rw [hdot, Matrix.mulVec_smul, Matrix.mulVec_smul]

/-- Pre-Norm normalization scale `σ(x) = √(ε + ‖x‖² / D)` and vector `ν(x) = σ(x)⁻¹ • x`. -/
def normScale {E : Type*} [NormedAddCommGroup E] (D eps : ℝ) (x : E) : ℝ :=
  Real.sqrt (eps + ‖x‖ ^ 2 / D)

def normVec {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] (D eps : ℝ) (x : E) : E :=
  (normScale D eps x)⁻¹ • x

/-- Pre-Norm residual block `B(x) = x + h(normVec D eps x)`. -/
def prenormResBlock {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (D eps : ℝ) (h : E → E) (x : E) : E :=
  x + h (normVec D eps x)

private theorem normVec_two_point_lipschitz_of_le {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    {x y : E} (hxy : ‖y‖ ≤ ‖x‖) :
    ‖normVec D eps x - normVec D eps y‖ ≤ ‖x - y‖ / normScale D eps y := by
  set sx := normScale D eps x
  set sy := normScale D eps y
  have hsx : 0 < sx := Real.sqrt_pos.mpr (by positivity)
  have hsy : 0 < sy := Real.sqrt_pos.mpr (by positivity)
  have hsx2 : sx ^ 2 = eps + ‖x‖ ^ 2 / D := Real.sq_sqrt (by positivity)
  have hsy2 : sy ^ 2 = eps + ‖y‖ ^ 2 / D := Real.sq_sqrt (by positivity)
  have hsy_le_sx : sy ≤ sx :=
    Real.sqrt_le_sqrt (add_le_add_right (div_le_div_of_nonneg_right
      (pow_le_pow_left₀ (norm_nonneg y) hxy 2) hD.le) eps)
  have hvec_sq : ‖sy • x - sx • y‖ ^ 2 ≤ sx ^ 2 * ‖x - y‖ ^ 2 := by
    have hexp1 : ‖sy • x - sx • y‖ ^ 2 = sy ^ 2 * ‖x‖ ^ 2 - 2 * sx * sy * inner ℝ x y + sx ^ 2 * ‖y‖ ^ 2 := by
      rw [norm_sub_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
        abs_of_pos hsx, abs_of_pos hsy, real_inner_smul_left, real_inner_smul_right]; ring
    have hexp2 : sx ^ 2 * ‖x - y‖ ^ 2 = sx ^ 2 * ‖x‖ ^ 2 - 2 * sx ^ 2 * inner ℝ x y + sx ^ 2 * ‖y‖ ^ 2 := by
      rw [norm_sub_sq_real]; ring
    have hfact : sx ^ 2 * ‖x - y‖ ^ 2 - ‖sy • x - sx • y‖ ^ 2 =
        (sx - sy) * ((sx + sy) * ‖x‖ ^ 2 - 2 * sx * inner ℝ x y) := by rw [hexp1, hexp2]; ring
    have hcross : sx * ‖y‖ ≤ sy * ‖x‖ := by
      have hsq_le : ‖y‖ ^ 2 ≤ ‖x‖ ^ 2 := pow_le_pow_left₀ (norm_nonneg y) hxy 2
      have hdiff : (sy * ‖x‖) ^ 2 - (sx * ‖y‖) ^ 2 = eps * (‖x‖ ^ 2 - ‖y‖ ^ 2) := by
        rw [mul_pow, mul_pow, hsx2, hsy2]; ring
      nlinarith [heps.le, mul_nonneg hsx.le (norm_nonneg y), mul_nonneg hsy.le (norm_nonneg x),
        sq_nonneg (sy * ‖x‖ - sx * ‖y‖)]
    have hbrack : 0 ≤ (sx + sy) * ‖x‖ ^ 2 - 2 * sx * inner ℝ x y := by
      have h1 : 2 * sx * ‖y‖ ≤ (sx + sy) * ‖x‖ := by nlinarith [mul_le_mul_of_nonneg_left hxy hsx.le]
      nlinarith [mul_le_mul_of_nonneg_right h1 (norm_nonneg x),
        mul_le_mul_of_nonneg_left (real_inner_le_norm x y) (by positivity : 0 ≤ 2 * sx)]
    nlinarith [sub_nonneg.mpr hsy_le_sx]
  have hrew : normVec D eps x - normVec D eps y = (sx * sy)⁻¹ • (sy • x - sx • y) := by
    unfold normVec; rw [smul_sub, smul_smul, smul_smul,
      show (sx * sy)⁻¹ * sy = sx⁻¹ by field_simp [hsx.ne', hsy.ne'],
      show (sx * sy)⁻¹ * sx = sy⁻¹ by field_simp [hsx.ne', hsy.ne']]
  rw [hrew, norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr (mul_pos hsx hsy)),
    inv_mul_le_iff₀ (mul_pos hsx hsy)]
  have hgoal_sq : ‖sy • x - sx • y‖ ^ 2 ≤ (sx * sy * (‖x - y‖ / sy)) ^ 2 := by
    rw [show sx * sy * (‖x - y‖ / sy) = sx * ‖x - y‖ by field_simp [hsy.ne'], mul_pow]; exact hvec_sq
  nlinarith [norm_nonneg (sy • x - sx • y), show 0 ≤ sx * sy * (‖x - y‖ / sy) by positivity,
    sq_nonneg (sx * sy * (‖x - y‖ / sy) - ‖sy • x - sx • y‖)]

theorem prenorm_clm_comp_bijective {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    [CompleteSpace E] {D eps L_g : ℝ} (hD : 0 < D) (heps : 0 < eps) (hLg : 0 ≤ L_g)
    (W : E →L[ℝ] E) (g : E → E)
    (hgLip : ∀ x y : E, ‖g x - g y‖ ≤ L_g * ‖x - y‖)
    (hW : ‖W‖ * L_g < Real.sqrt eps) :
    Function.Bijective (prenormResBlock D eps (fun z => W (g z))) := by
  have hnv : ∀ x y : E, ‖normVec D eps x - normVec D eps y‖ ≤ ‖x - y‖ / Real.sqrt eps := fun x y => by
    have hle : ∀ a b : E, ‖b‖ ≤ ‖a‖ → ‖normVec D eps a - normVec D eps b‖ ≤ ‖a - b‖ / Real.sqrt eps :=
      fun a b hab => (normVec_two_point_lipschitz_of_le hD heps hab).trans
        (div_le_div_of_nonneg_left (norm_nonneg _) (Real.sqrt_pos.mpr heps)
          (Real.sqrt_le_sqrt (le_add_of_nonneg_right (by positivity))))
    rcases le_total ‖y‖ ‖x‖ with h | h
    · exact hle x y h
    · rw [norm_sub_rev (normVec D eps x), norm_sub_rev x]; exact hle y x h
  set L := ‖W‖ * L_g / Real.sqrt eps
  have hL0 : 0 ≤ L := div_nonneg (mul_nonneg (norm_nonneg W) hLg) (Real.sqrt_nonneg eps)
  have hL1 : L < 1 := (div_lt_one (Real.sqrt_pos.mpr heps)).mpr hW
  have hfLip : ∀ x y : E, ‖W (g (normVec D eps x)) - W (g (normVec D eps y))‖ ≤ L * ‖x - y‖ := fun x y => by
    rw [← map_sub]
    calc ‖W (g (normVec D eps x) - g (normVec D eps y))‖
        ≤ ‖W‖ * ‖g (normVec D eps x) - g (normVec D eps y)‖ := W.le_opNorm _
      _ ≤ ‖W‖ * (L_g * ‖normVec D eps x - normVec D eps y‖) :=
          mul_le_mul_of_nonneg_left (hgLip _ _) (norm_nonneg W)
      _ ≤ ‖W‖ * (L_g * (‖x - y‖ / Real.sqrt eps)) :=
          mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left (hnv x y) hLg) (norm_nonneg W)
      _ = L * ‖x - y‖ := by dsimp only [L]; ring
  constructor
  · intro x y hxy
    have hdiff : (x - y) + (W (g (normVec D eps x)) - W (g (normVec D eps y))) = 0 := by
      unfold prenormResBlock at hxy
      have := sub_eq_zero.mpr hxy; convert this using 1; abel
    have htri : ‖x - y‖ - ‖W (g (normVec D eps x)) - W (g (normVec D eps y))‖ ≤ 0 := by
      have h := norm_sub_norm_le (x - y) (-(W (g (normVec D eps x)) - W (g (normVec D eps y))))
      rw [sub_neg_eq_add, norm_neg, hdiff, norm_zero] at h; exact h
    have hle0 : (1 - L) * ‖x - y‖ ≤ 0 := by linarith [hfLip x y]
    have hnorm0 : ‖x - y‖ ≤ 0 := nonpos_of_mul_nonpos_right hle0 (sub_pos.mpr hL1)
    exact sub_eq_zero.mp (norm_eq_zero.mp (le_antisymm hnorm0 (norm_nonneg _)))
  · intro y
    let T : E → E := fun x => y - W (g (normVec D eps x))
    have hLipT : LipschitzWith ⟨L, hL0⟩ T := LipschitzWith.of_dist_le_mul fun a b => by
      rw [dist_eq_norm, dist_eq_norm]
      have hsub : T a - T b = -(W (g (normVec D eps a)) - W (g (normVec D eps b))) := by dsimp only [T]; abel
      rw [hsub, norm_neg]; exact hfLip a b
    have hContr : ContractingWith ⟨L, hL0⟩ T := ⟨hL1, hLipT⟩
    obtain ⟨x, hx_fix, _, _⟩ := hContr.exists_fixedPoint y (edist_ne_top y (T y))
    exact ⟨x, (sub_eq_iff_eq_add.mp hx_fix).symm⟩

end MatrixAndPreNormPrimitives

section SimplexAndHodgePrimitives

variable {ι : Type*} [Fintype ι]

/-- A probability vector on `ι`: nonnegative entries summing to `1`. -/
def IsProbVec (p : ι → ℝ) : Prop :=
  (∀ i, 0 ≤ p i) ∧ ∑ i, p i = 1

/-- A strictly positive probability vector on `ι`. -/
def IsStrictProbVec (p : ι → ℝ) : Prop :=
  (∀ i, 0 < p i) ∧ ∑ i, p i = 1

theorem IsStrictProbVec.toProbVec {p : ι → ℝ} (hp : IsStrictProbVec p) : IsProbVec p :=
  ⟨fun i => le_of_lt (hp.1 i), hp.2⟩

/-- Expected value / mean `∑_i p_i v_i`. -/
def probMean (p v : ι → ℝ) : ℝ :=
  ∑ i : ι, p i * v i

/-- Covariance `Cov_p(u, v) = ∑_i p_i (u_i - E_p[u]) (v_i - E_p[v])`. -/
def probCov (p u v : ι → ℝ) : ℝ :=
  ∑ i : ι, p i * (u i - probMean p u) * (v i - probMean p v)

/-- Variance `Var_p(v) = ∑_i p_i (v_i - E_p[v])²`. -/
def probVar (p v : ι → ℝ) : ℝ :=
  ∑ i : ι, p i * (v i - probMean p v) ^ 2

/-- Softmax Jacobian linear operator `(J_p v)_i = p_i (v_i - E_p[v])`. -/
def softmaxJacobian (p : ι → ℝ) : (ι → ℝ) →ₗ[ℝ] (ι → ℝ) where
  toFun v i := p i * (v i - probMean p v)
  map_add' u v := by
    ext i; simp only [Pi.add_apply, probMean, mul_add, Finset.sum_add_distrib]; ring
  map_smul' c v := by
    ext i; simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, probMean]
    have hsum : (∑ j, p j * (c * v j)) = c * ∑ j, p j * v j := by
      rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun _ _ => by ring
    rw [hsum]; ring

/-- Temperature-`β` softmax distribution `softmax β z i = exp(β z_i) / ∑_j exp(β z_j)`. -/
def softmax (β : ℝ) (z : ι → ℝ) (i : ι) : ℝ :=
  Real.exp (β * z i) / ∑ j : ι, Real.exp (β * z j)

/-- Row-wise temperature-`β` softmax matrix. -/
def rowSoftmaxTemp {Q K : Type*} [Fintype K] (β : ℝ) (L : Q → K → ℝ) : Q → K → ℝ :=
  fun i => softmax β (L i)

/-- Kullback–Leibler divergence `D_KL(p ‖ q) = ∑_i p_i log (p_i / q_i)`. -/
def klDiv (p q : ι → ℝ) : ℝ :=
  ∑ i : ι, p i * Real.log (p i / q i)

/-- Shannon entropy `H(p) = -∑_i p_i log p_i`. -/
def shannonEntropy (p : ι → ℝ) : ℝ :=
  -∑ i : ι, p i * Real.log (p i)

/-- Partition function `Z(q, β, r) = ∑_i q_i exp(β r_i)`. -/
def tiltedPartition (q : ι → ℝ) (β : ℝ) (r : ι → ℝ) : ℝ :=
  ∑ i : ι, q i * Real.exp (β * r i)

/-- Exponentially tilted Gibbs policy `π*(i) = q_i exp(β r_i) / ∑_j q_j exp(β r_j)`. -/
def tiltedSoftmax (q : ι → ℝ) (β : ℝ) (r : ι → ℝ) (i : ι) : ℝ :=
  q i * Real.exp (β * r i) / tiltedPartition q β r

/-- KL-regularized free energy `β⁻¹ log (∑_i q_i exp(β r_i))`. -/
def tiltedFreeEnergy (q : ι → ℝ) (β : ℝ) (r : ι → ℝ) : ℝ :=
  β⁻¹ * Real.log (tiltedPartition q β r)

/-- Total variation distance `d_TV(p, q) = (1/2) ∑_j |p_j - q_j|`. -/
def tvDist (p q : ι → ℝ) : ℝ :=
  (1 / 2 : ℝ) * ∑ j : ι, |p j - q j|

/-- Four-corner cross-difference `L_{i₁,j₁} - L_{i₁,j₂} - L_{i₂,j₁} + L_{i₂,j₂}`. -/
def fourCorner {Q K : Type*} (L : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) : ℝ :=
  L i₁ j₁ - L i₁ j₂ - L i₂ j₁ + L i₂ j₂

/-- Dobrushin ergodicity coefficient `τ(A) = max_{i₁, i₂} d_TV(A_{i₁}, A_{i₂})`. -/
def dobrushinCoeff {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K] (A : Q → K → ℝ) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty (fun p : Q × Q => tvDist (A p.1) (A p.2))

/-- Max 4-cycle Hodge oscillation `Ω(L) = max_{i₁,i₂,j₁,j₂} fourCorner L i₁ i₂ j₁ j₂`. -/
def hodgeOscillation {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K]
    (L : Q → K → ℝ) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty
    (fun t : (Q × Q) × (K × K) => fourCorner L t.1.1 t.1.2 t.2.1 t.2.2)

theorem klDiv_self (p : ι → ℝ) : klDiv p p = 0 :=
  Finset.sum_eq_zero fun i _ => by
    by_cases h : p i = 0
    · simp [h]
    · rw [div_self h, Real.log_one, mul_zero]

omit [Fintype ι] in
private theorem log_sum_inequality (S : Finset ι) (p q : ι → ℝ)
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

theorem klDiv_nonneg {p q : ι → ℝ} (hp : IsProbVec p) (hq : IsStrictProbVec q) :
    0 ≤ klDiv p q := by
  have h := log_sum_inequality Finset.univ p q (fun i _ => hp.1 i) (fun i _ => hq.1 i) (by rw [hq.2]; norm_num)
  rwa [hp.2, hq.2, div_one, Real.log_one, mul_zero] at h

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

theorem tiltedSoftmax_isStrictProbVec [Nonempty ι] {q : ι → ℝ} (hq : ∀ i, 0 < q i)
    (β : ℝ) (r : ι → ℝ) : IsStrictProbVec (tiltedSoftmax q β r) :=
  ⟨fun i => div_pos (mul_pos (hq i) (Real.exp_pos (β * r i))) (tiltedPartition_pos hq β r),
    by unfold tiltedSoftmax; rw [← Finset.sum_div]; exact div_self (tiltedPartition_pos hq β r).ne'⟩

theorem rlhf_kl_variational_identity [Nonempty ι] {p q : ι → ℝ} (hp : IsProbVec p)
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

theorem rlhf_kl_jeffreys_reward_gain [Nonempty ι] {q : ι → ℝ} (hq : IsStrictProbVec q)
    (r : ι → ℝ) {β : ℝ} (hβ : 0 < β) :
    (∑ i : ι, tiltedSoftmax q β r i * r i) - (∑ i : ι, q i * r i) =
      β⁻¹ * (klDiv (tiltedSoftmax q β r) q + klDiv q (tiltedSoftmax q β r)) ∧
      ∑ i : ι, q i * r i ≤ ∑ i : ι, tiltedSoftmax q β r i * r i := by
  have hπ := tiltedSoftmax_isStrictProbVec hq.1 β r
  have h1 := rlhf_kl_variational_identity hπ.toProbVec hq.1 r hβ
  have h2 := rlhf_kl_variational_identity hq.toProbVec hq.1 r hβ
  rw [klDiv_self, mul_zero, sub_zero] at h1 h2
  have hgain : (∑ i : ι, tiltedSoftmax q β r i * r i) - (∑ i : ι, q i * r i) =
      β⁻¹ * (klDiv (tiltedSoftmax q β r) q + klDiv q (tiltedSoftmax q β r)) := by linarith
  have hkl1 := klDiv_nonneg hπ.toProbVec hq
  have hkl2 := klDiv_nonneg hq.toProbVec hπ
  have hβinv_nn := (inv_pos.mpr hβ).le
  exact ⟨hgain, by nlinarith⟩

private theorem binary_kl_zero_ge_two_sq {b : ℝ} (hb0 : 0 ≤ b) (hb1 : b < 1) :
    2 * b ^ 2 ≤ -Real.log (1 - b) := by
  let g : ℝ → ℝ := fun t => -Real.log (1 - t) - 2 * t ^ 2
  have hderiv : ∀ t ∈ Set.Icc (0 : ℝ) b, HasDerivAt g ((1 - 2 * t) ^ 2 / (1 - t)) t := fun t ht => by
    have h1t : 0 < 1 - t := by linarith [ht.2, hb1]
    exact ((((hasDerivAt_id t).const_sub (1 : ℝ)).log h1t.ne').neg.sub
      ((hasDerivAt_pow 2 t).const_mul (2 : ℝ))).congr_deriv (by simp; field_simp [h1t.ne']; ring)
  have hmono : MonotoneOn g (Set.Icc 0 b) := monotoneOn_of_deriv_nonneg (convex_Icc 0 b)
    (fun t ht => (hderiv t ht).continuousAt.continuousWithinAt)
    (fun t ht => (hderiv t (interior_subset ht)).differentiableAt.differentiableWithinAt)
    (fun t ht => by
      have ht_icc := interior_subset ht
      rw [(hderiv t ht_icc).deriv]; exact div_nonneg (sq_nonneg _) (by linarith [ht_icc.2, hb1]))
  have h0b := hmono ⟨le_rfl, hb0⟩ ⟨hb0, le_rfl⟩ hb0
  have hg0 : g 0 = 0 := by simp [g]
  dsimp only [g] at h0b; linarith

private theorem binary_kl_ge_two_sq {a b : ℝ} (ha0 : 0 ≤ a) (ha1 : a ≤ 1) (hb0 : 0 < b) (hb1 : b < 1) :
    2 * (a - b) ^ 2 ≤ a * Real.log (a / b) + (1 - a) * Real.log ((1 - a) / (1 - b)) := by
  rcases eq_or_lt_of_le ha0 with rfl | ha_pos
  · simpa [Real.log_inv] using binary_kl_zero_ge_two_sq hb0.le hb1
  rcases eq_or_lt_of_le ha1 with rfl | ha_lt1
  · have h := binary_kl_zero_ge_two_sq (sub_nonneg.mpr hb1.le) (by linarith : 1 - b < 1)
    rw [show 1 - (1 - b) = b by ring] at h; simpa [Real.log_inv] using h
  · let g : ℝ → ℝ := fun t =>
      a * Real.log a - a * Real.log t + (1 - a) * Real.log (1 - a) - (1 - a) * Real.log (1 - t) -
        2 * (a - t) ^ 2
    have hg_eq : ∀ t : ℝ, 0 < t → t < 1 →
        g t = a * Real.log (a / t) + (1 - a) * Real.log ((1 - a) / (1 - t)) - 2 * (a - t) ^ 2 :=
      fun t ht0 ht1 => by
        dsimp only [g]; rw [Real.log_div ha_pos.ne' ht0.ne', Real.log_div (sub_pos.mpr ha_lt1).ne' (sub_pos.mpr ht1).ne']; ring
    have hderiv : ∀ t : ℝ, 0 < t → t < 1 → HasDerivAt g ((t - a) * (1 - 2 * t) ^ 2 / (t * (1 - t))) t :=
      fun t ht0 ht1 => by
        have h1t : 0 < 1 - t := sub_pos.mpr ht1
        have hcomb := ((((hasDerivAt_const t (a * Real.log a)).sub ((Real.hasDerivAt_log ht0.ne').const_mul a)).add
          (hasDerivAt_const t ((1 - a) * Real.log (1 - a)))).sub
          ((((hasDerivAt_id t).const_sub (1 : ℝ)).log h1t.ne').const_mul (1 - a))).sub
          ((((hasDerivAt_id t).const_sub a).pow 2).const_mul (2 : ℝ))
        exact hcomb.congr_deriv (by simp; field_simp [ht0.ne', h1t.ne']; ring)
    have hga : g a = 0 := by
      rw [hg_eq a ha_pos ha_lt1, div_self ha_pos.ne', div_self (sub_pos.mpr ha_lt1).ne', Real.log_one]; ring
    have hgb_nonneg : 0 ≤ g b := by
      rcases le_total b a with hba | hab
      · have hanti : AntitoneOn g (Set.Icc b a) := antitoneOn_of_deriv_nonpos (convex_Icc b a)
          (fun t ht => (hderiv t (lt_of_lt_of_le hb0 ht.1) (lt_of_le_of_lt ht.2 ha_lt1)).continuousAt.continuousWithinAt)
          (fun t ht => (hderiv t (lt_of_lt_of_le hb0 (interior_subset ht).1)
            (lt_of_le_of_lt (interior_subset ht).2 ha_lt1)).differentiableAt.differentiableWithinAt)
          (fun t ht => by
            have ht_icc := interior_subset ht
            have ht0 := lt_of_lt_of_le hb0 ht_icc.1; have ht1 := lt_of_le_of_lt ht_icc.2 ha_lt1
            rw [(hderiv t ht0 ht1).deriv]
            exact div_nonpos_of_nonpos_of_nonneg (mul_nonpos_of_nonpos_of_nonneg (sub_nonpos.mpr ht_icc.2) (sq_nonneg _))
              (mul_pos ht0 (sub_pos.mpr ht1)).le)
        linarith [hanti ⟨le_rfl, hba⟩ ⟨hba, le_rfl⟩ hba]
      · have hmono : MonotoneOn g (Set.Icc a b) := monotoneOn_of_deriv_nonneg (convex_Icc a b)
          (fun t ht => (hderiv t (lt_of_lt_of_le ha_pos ht.1) (lt_of_le_of_lt ht.2 hb1)).continuousAt.continuousWithinAt)
          (fun t ht => (hderiv t (lt_of_lt_of_le ha_pos (interior_subset ht).1)
            (lt_of_le_of_lt (interior_subset ht).2 hb1)).differentiableAt.differentiableWithinAt)
          (fun t ht => by
            have ht_icc := interior_subset ht
            have ht0 := lt_of_lt_of_le ha_pos ht_icc.1; have ht1 := lt_of_le_of_lt ht_icc.2 hb1
            rw [(hderiv t ht0 ht1).deriv]
            exact div_nonneg (mul_nonneg (sub_nonneg.mpr ht_icc.1) (sq_nonneg _)) (mul_pos ht0 (sub_pos.mpr ht1)).le)
        linarith [hmono ⟨le_rfl, hab⟩ ⟨hab, le_rfl⟩ hab]
    rw [hg_eq b hb0 hb1] at hgb_nonneg; linarith

theorem pinsker_inequality {p q : ι → ℝ} (hp : IsProbVec p) (hq : IsStrictProbVec q) :
    2 * (tvDist p q) ^ 2 ≤ klDiv p q := by
  classical
  let A : Finset ι := Finset.univ.filter (fun i => q i ≤ p i)
  have htv_eq : tvDist p q = (∑ i ∈ A, p i) - ∑ i ∈ A, q i := by
    have hsplit : ∑ i : ι, |p i - q i| = (∑ i ∈ A, (p i - q i)) + ∑ i ∈ Aᶜ, (q i - p i) := by
      rw [← Finset.sum_add_sum_compl A (fun i => |p i - q i|)]
      refine congrArg₂ (· + ·)
        (Finset.sum_congr rfl fun i hi => abs_of_nonneg (sub_nonneg.mpr (Finset.mem_filter.mp hi).2))
        (Finset.sum_congr rfl fun i hi => by
          have hlt : p i < q i := lt_of_not_ge fun h => Finset.mem_compl.mp hi (Finset.mem_filter.mpr ⟨Finset.mem_univ i, h⟩)
          rw [abs_of_neg (sub_neg.mpr hlt)]; ring)
    have hzero : (∑ i ∈ A, (p i - q i)) + ∑ i ∈ Aᶜ, (p i - q i) = 0 := by
      rw [Finset.sum_add_sum_compl, Finset.sum_sub_distrib, hp.2, hq.2, sub_self]
    have hneg : ∑ i ∈ Aᶜ, (q i - p i) = -∑ i ∈ Aᶜ, (p i - q i) := by
      rw [← Finset.sum_neg_distrib]; exact Finset.sum_congr rfl fun _ _ => by ring
    unfold tvDist; rw [hsplit, show ∑ i ∈ Aᶜ, (q i - p i) = ∑ i ∈ A, (p i - q i) by linarith, Finset.sum_sub_distrib]; ring
  by_cases hA : A.Nonempty
  · by_cases hAc : Aᶜ.Nonempty
    · have hPA1 : ∑ i ∈ A, p i ≤ 1 := (Finset.sum_le_univ_sum_of_nonneg hp.1).trans_eq hp.2
      have hQA1 : ∑ i ∈ A, q i < 1 := by
        linarith [Finset.sum_pos (fun i _ => hq.1 i) hAc, (Finset.sum_add_sum_compl A q).trans hq.2]
      have hPAc : ∑ i ∈ Aᶜ, p i = 1 - ∑ i ∈ A, p i := by linarith [(Finset.sum_add_sum_compl A p).trans hp.2]
      have hQAc : ∑ i ∈ Aᶜ, q i = 1 - ∑ i ∈ A, q i := by linarith [(Finset.sum_add_sum_compl A q).trans hq.2]
      have h1 := log_sum_inequality A p q (fun i _ => hp.1 i) (fun i _ => hq.1 i) (Finset.sum_pos (fun i _ => hq.1 i) hA)
      have h2 := log_sum_inequality Aᶜ p q (fun i _ => hp.1 i) (fun i _ => hq.1 i) (Finset.sum_pos (fun i _ => hq.1 i) hAc)
      rw [hPAc, hQAc] at h2
      have hkl_split : klDiv p q = (∑ i ∈ A, p i * Real.log (p i / q i)) + ∑ i ∈ Aᶜ, p i * Real.log (p i / q i) :=
        (Finset.sum_add_sum_compl A (fun i => p i * Real.log (p i / q i))).symm
      rw [htv_eq]
      have hbin := binary_kl_ge_two_sq (Finset.sum_nonneg fun i _ => hp.1 i) hPA1
        (Finset.sum_pos (fun i _ => hq.1 i) hA) hQA1
      linarith
    · have hA_univ : A = Finset.univ := Finset.eq_univ_iff_forall.mpr fun i => by_contra fun hi =>
        Finset.notMem_empty i ((Finset.not_nonempty_iff_eq_empty.mp hAc) ▸ Finset.mem_compl.mpr hi)
      rw [htv_eq, hA_univ, hp.2, hq.2, sub_self]; nlinarith [klDiv_nonneg hp hq]
  · rw [htv_eq, Finset.not_nonempty_iff_eq_empty.mp hA, Finset.sum_empty, Finset.sum_empty, sub_self]
    nlinarith [klDiv_nonneg hp hq]

private theorem prob_diff_norm_le_tvDist_mul_diam {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {p q : ι → ℝ} (hp : ∑ j, p j = 1) (hq : ∑ j, q j = 1)
    (V : ι → E) {D : ℝ} (hD : ∀ j k : ι, ‖V j - V k‖ ≤ D) :
    ‖∑ j, p j • V j - ∑ j, q j • V j‖ ≤ tvDist p q * D := by
  let d : ι → ℝ := fun j => p j - q j
  let dp : ι → ℝ := fun j => max (d j) 0
  let dm : ι → ℝ := fun j => max (-d j) 0
  have hd_sub : ∀ j, dp j - dm j = d j := fun j => by
    dsimp [dp, dm]; rcases le_total 0 (d j) with h | h <;>
      simp [h, neg_nonpos.mpr, neg_nonneg.mpr]
  have hd_add : ∀ j, dp j + dm j = |d j| := fun j => by
    dsimp [dp, dm]; rcases le_total 0 (d j) with h | h
    · rw [max_eq_left h, max_eq_right (neg_nonpos.mpr h), add_zero, abs_of_nonneg h]
    · rw [max_eq_right h, max_eq_left (neg_nonneg.mpr h), zero_add, abs_of_nonpos h]
  have hsum_d : ∑ j, d j = 0 := by simp [d, Finset.sum_sub_distrib, hp, hq]
  have hsum_eq : ∑ j, dp j = ∑ j, dm j := by
    have : (∑ j, dp j) - ∑ j, dm j = 0 := by rw [← Finset.sum_sub_distrib]; simpa [hd_sub] using hsum_d
    linarith
  have hsum_add : (∑ j, dp j) + ∑ j, dm j = ∑ j, |d j| := by
    rw [← Finset.sum_add_distrib]; exact Finset.sum_congr rfl fun j _ => hd_add j
  have hsum_tv : ∑ j, dp j = tvDist p q := by unfold tvDist; linarith
  have hsum_dm_tv : ∑ j, dm j = tvDist p q := by linarith
  have htv_nn : 0 ≤ tvDist p q := hsum_tv ▸ Finset.sum_nonneg fun j _ => le_max_right _ _
  rcases eq_or_lt_of_le htv_nn with htv0 | htv_pos
  · have htv0' : tvDist p q = 0 := htv0.symm
    have hsum_abs0 : ∑ j, |d j| = 0 := by unfold tvDist at htv0'; linarith
    have hd0 : ∀ j, d j = 0 := fun j => abs_eq_zero.mp
      ((Finset.sum_eq_zero_iff_of_nonneg fun k _ => abs_nonneg _).mp hsum_abs0 j (Finset.mem_univ j))
    have hdiff0 : (∑ j, p j • V j) - ∑ j, q j • V j = 0 := by
      rw [← Finset.sum_sub_distrib]
      exact Finset.sum_eq_zero fun j _ => by rw [← sub_smul]; change d j • V j = 0; simp [hd0 j]
    rw [hdiff0, norm_zero, htv0', zero_mul]
  · have hdouble : tvDist p q • ((∑ j, p j • V j) - ∑ j, q j • V j) =
        ∑ j, ∑ k, (dp j * dm k) • (V j - V k) := by
      have hdiff_split : (∑ j, p j • V j) - ∑ j, q j • V j = (∑ j, dp j • V j) - ∑ k, dm k • V k := by
        rw [← Finset.sum_sub_distrib, ← Finset.sum_sub_distrib]
        exact Finset.sum_congr rfl fun j _ => by rw [← sub_smul, ← sub_smul, hd_sub j]
      have hL : tvDist p q • ∑ j, dp j • V j = ∑ j, ∑ k, (dp j * dm k) • V j := by
        rw [← hsum_dm_tv, Finset.smul_sum]
        refine Finset.sum_congr rfl fun j _ => ?_
        rw [smul_smul, Finset.sum_mul, Finset.sum_smul]
        exact Finset.sum_congr rfl fun k _ => by rw [mul_comm]
      have hR : tvDist p q • ∑ k, dm k • V k = ∑ j, ∑ k, (dp j * dm k) • V k := by
        rw [← hsum_tv, Finset.sum_smul]
        exact Finset.sum_congr rfl fun j _ => by rw [Finset.smul_sum]; simp_rw [smul_smul]
      rw [hdiff_split, smul_sub, hL, hR, ← Finset.sum_sub_distrib]
      exact Finset.sum_congr rfl fun j _ => by rw [← Finset.sum_sub_distrib]; simp_rw [smul_sub]
    have hnorm_le : tvDist p q * ‖∑ j, p j • V j - ∑ j, q j • V j‖ ≤ tvDist p q * (tvDist p q * D) := by
      have hlhs : tvDist p q * ‖∑ j, p j • V j - ∑ j, q j • V j‖ =
          ‖tvDist p q • (∑ j, p j • V j - ∑ j, q j • V j)‖ := by
        rw [norm_smul, Real.norm_of_nonneg htv_nn]
      rw [hlhs, hdouble]
      refine (norm_sum_le _ _).trans ((Finset.sum_le_sum fun j _ => norm_sum_le _ _).trans ?_)
      have hterm : ∑ j, ∑ k, ‖(dp j * dm k) • (V j - V k)‖ ≤ ∑ j, ∑ k, (dp j * dm k) * D :=
        Finset.sum_le_sum fun j _ => Finset.sum_le_sum fun k _ => by
          have hnn : 0 ≤ dp j * dm k := mul_nonneg (le_max_right _ _) (le_max_right _ _)
          rw [norm_smul, Real.norm_of_nonneg hnn]
          exact mul_le_mul_of_nonneg_left (hD j k) hnn
      refine hterm.trans_eq ?_
      rw [← hsum_tv, Finset.sum_mul]
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [hsum_eq, Finset.sum_mul, Finset.mul_sum]
      exact Finset.sum_congr rfl fun k _ => by ring
    exact le_of_mul_le_mul_left hnorm_le htv_pos

private theorem birkhoff_hopf_tv_le_tanh [Nonempty ι] (p q : ι → ℝ) {Ω : ℝ}
    (hp0 : ∀ j : ι, 0 < p j) (hq0 : ∀ j : ι, 0 < q j)
    (hp : ∑ j : ι, p j = 1) (hq : ∑ j : ι, q j = 1)
    (hosc : ∀ j k : ι, Real.log (p j / q j) - Real.log (p k / q k) ≤ Ω) :
    tvDist p q ≤ Real.tanh (Ω / 4) := by
  classical
  have htv_pos_neg : tvDist p q = ∑ j : ι, max (p j - q j) 0 ∧ tvDist p q = ∑ j : ι, max (q j - p j) 0 := by
    have hdiff_zero : ∑ j : ι, (p j - q j) = 0 := by rw [Finset.sum_sub_distrib, hp, hq, sub_self]
    have h1 : 2 * ∑ j : ι, max (p j - q j) 0 = ∑ j : ι, |p j - q j| := by
      rw [Finset.mul_sum]
      have hs : ∑ j : ι, 2 * max (p j - q j) 0 = ∑ j : ι, ((p j - q j) + |p j - q j|) :=
        Finset.sum_congr rfl fun j _ => by
          rcases le_total 0 (p j - q j) with h | h
          · rw [abs_of_nonneg h, max_eq_left h]; ring
          · rw [abs_of_nonpos h, max_eq_right h]; ring
      rw [hs, Finset.sum_add_distrib, hdiff_zero, zero_add]
    have h2 : 2 * ∑ j : ι, max (q j - p j) 0 = ∑ j : ι, |p j - q j| := by
      rw [Finset.mul_sum]
      have hs : ∑ j : ι, 2 * max (q j - p j) 0 = ∑ j : ι, (|p j - q j| - (p j - q j)) :=
        Finset.sum_congr rfl fun j _ => by
          rcases le_total 0 (p j - q j) with h | h
          · rw [abs_of_nonneg h, max_eq_right (by linarith)]; ring
          · rw [abs_of_nonpos h, max_eq_left (by linarith)]; ring
      rw [hs, Finset.sum_sub_distrib, hdiff_zero, sub_zero]
    unfold tvDist; exact ⟨by linarith, by linarith⟩
  have htanh_mono : ∀ {x y : ℝ}, x ≤ y → Real.tanh x ≤ Real.tanh y := fun {x y} hxy => by
    rw [Real.tanh_eq_sinh_div_cosh, Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq,
      Real.sinh_eq, Real.cosh_eq]
    have hcx : 0 < (Real.exp x + Real.exp (-x)) / 2 := by positivity
    have hcy : 0 < (Real.exp y + Real.exp (-y)) / 2 := by positivity
    rw [div_le_div_iff₀ hcx hcy]
    have hprod := mul_le_mul (Real.exp_le_exp.mpr hxy) (Real.exp_le_exp.mpr (by linarith : -y ≤ -x))
      (Real.exp_pos _).le (Real.exp_pos _).le
    linarith
  obtain ⟨j_min, _, hj_min⟩ := Finset.exists_min_image Finset.univ (fun j => p j / q j) Finset.univ_nonempty
  obtain ⟨j_max, _, hj_max⟩ := Finset.exists_max_image Finset.univ (fun j => p j / q j) Finset.univ_nonempty
  set m := p j_min / q j_min
  set M := p j_max / q j_max
  have hm : 0 < m := div_pos (hp0 j_min) (hq0 j_min)
  have hM : 0 < M := div_pos (hp0 j_max) (hq0 j_max)
  have hlo : ∀ j : ι, m * q j ≤ p j := fun j => (le_div_iff₀ (hq0 j)).mp (hj_min j (Finset.mem_univ j))
  have hhi : ∀ j : ι, p j ≤ M * q j := fun j => (div_le_iff₀ (hq0 j)).mp (hj_max j (Finset.mem_univ j))
  have hmM_le : m ≤ M := hj_min j_max (Finset.mem_univ j_max)
  have hlogR : Real.log (M / m) ≤ Ω := by rw [Real.log_div hM.ne' hm.ne']; exact hosc j_max j_min
  rcases eq_or_lt_of_le hmM_le with heq | hmM
  · have hΩ0 : 0 ≤ Ω := by linarith [hosc j_min j_min]
    have hm1 : m = 1 := by
      have hs1 : ∑ j : ι, m * q j ≤ ∑ j : ι, p j := Finset.sum_le_sum fun j _ => hlo j
      have hs2 : ∑ j : ι, p j ≤ ∑ j : ι, M * q j := Finset.sum_le_sum fun j _ => hhi j
      rw [← Finset.mul_sum, hq, hp, mul_one] at hs1 hs2; linarith
    have hpq : p = q := funext fun j => by
      have h1 := hlo j; have h2 := hhi j; rw [← heq] at h2; rw [hm1, one_mul] at h1 h2; linarith
    rw [hpq]; simp only [tvDist, sub_self, abs_zero, Finset.sum_const_zero, mul_zero]
    have h0 : Real.tanh 0 = 0 := by simp [Real.tanh_eq_sinh_div_cosh]
    rw [← h0]; exact htanh_mono (by linarith)
  · have hm1 : m ≤ 1 := by
      have hs : ∑ j : ι, m * q j ≤ ∑ j : ι, p j := Finset.sum_le_sum fun j _ => hlo j
      rwa [← Finset.mul_sum, hq, hp, mul_one] at hs
    have h1M : 1 ≤ M := by
      have hs : ∑ j : ι, p j ≤ ∑ j : ι, M * q j := Finset.sum_le_sum fun j _ => hhi j
      rwa [← Finset.mul_sum, hq, hp, mul_one] at hs
    let S : Finset ι := Finset.univ.filter (fun j => q j ≤ p j)
    let a : ℝ := ∑ j ∈ S, q j
    have hcompl : ∑ j ∈ Sᶜ, q j = 1 - a := by linarith [(Finset.sum_add_sum_compl S q).trans hq]
    have htv_S : tvDist p q ≤ (M - 1) * a := by
      rw [htv_pos_neg.1]
      have hsplit : ∑ j : ι, max (p j - q j) 0 = ∑ j ∈ S, (p j - q j) := by
        rw [← Finset.sum_add_sum_compl S]
        rw [Finset.sum_congr rfl fun j hj => max_eq_left (sub_nonneg.mpr (Finset.mem_filter.mp hj).2),
          Finset.sum_eq_zero fun j hj => max_eq_right (sub_nonpos.mpr (lt_of_not_ge fun h =>
            Finset.mem_compl.mp hj (Finset.mem_filter.mpr ⟨Finset.mem_univ j, h⟩)).le), add_zero]
      rw [hsplit]; dsimp only [a]; rw [Finset.mul_sum]
      exact Finset.sum_le_sum fun j _ => by linarith [hhi j]
    have htv_Sc : tvDist p q ≤ (1 - m) * (1 - a) := by
      rw [htv_pos_neg.2]
      have hsplit : ∑ j : ι, max (q j - p j) 0 = ∑ j ∈ Sᶜ, (q j - p j) := by
        rw [← Finset.sum_add_sum_compl S]
        rw [Finset.sum_eq_zero fun j hj => max_eq_right (sub_nonpos.mpr (Finset.mem_filter.mp hj).2),
          Finset.sum_congr rfl fun j hj => max_eq_left (sub_nonneg.mpr (lt_of_not_ge fun h =>
            Finset.mem_compl.mp hj (Finset.mem_filter.mpr ⟨Finset.mem_univ j, h⟩)).le), zero_add]
      rw [hsplit, ← hcompl, Finset.mul_sum]
      exact Finset.sum_le_sum fun j _ => by linarith [hlo j]
    have h1 : tvDist p q ≤ (M - 1) * (1 - m) / (M - m) :=
      (le_div_iff₀ (sub_pos.mpr hmM)).mpr (by
        have ha := mul_le_mul_of_nonneg_left htv_S (sub_nonneg.mpr hm1)
        have hb := mul_le_mul_of_nonneg_left htv_Sc (sub_nonneg.mpr h1M); linarith)
    have hsm : 0 < Real.sqrt m := Real.sqrt_pos.mpr hm
    have hsM : 0 < Real.sqrt M := Real.sqrt_pos.mpr hM
    have h2 : (M - 1) * (1 - m) / (M - m) ≤ (Real.sqrt (M / m) - 1) / (Real.sqrt (M / m) + 1) := by
      have hrhs_eq : (Real.sqrt (M / m) - 1) / (Real.sqrt (M / m) + 1) =
          (Real.sqrt M - Real.sqrt m) ^ 2 / (M - m) := by
        rw [Real.sqrt_div hM.le m]
        have hsum_pos : 0 < Real.sqrt M + Real.sqrt m := add_pos hsM hsm
        have hdiff_sq : (Real.sqrt M - Real.sqrt m) * (Real.sqrt M + Real.sqrt m) = M - m := by
          have : Real.sqrt M ^ 2 - Real.sqrt m ^ 2 = M - m := by rw [Real.sq_sqrt hM.le, Real.sq_sqrt hm.le]
          linarith
        have hc : (Real.sqrt M / Real.sqrt m - 1) / (Real.sqrt M / Real.sqrt m + 1) =
            (Real.sqrt M - Real.sqrt m) / (Real.sqrt M + Real.sqrt m) := by field_simp [hsm.ne', hsum_pos.ne']
        rw [hc, div_eq_div_iff hsum_pos.ne' (sub_pos.mpr hmM).ne']; nlinarith
      rw [hrhs_eq]
      apply div_le_div_of_nonneg_right _ (sub_pos.mpr hmM).le
      have hexcess : (Real.sqrt M - Real.sqrt m) ^ 2 - (M - 1) * (1 - m) = (Real.sqrt M * Real.sqrt m - 1) ^ 2 := by
        have hsqM : Real.sqrt M ^ 2 = M := Real.sq_sqrt hM.le
        have hsqm : Real.sqrt m ^ 2 = m := Real.sq_sqrt hm.le; nlinarith
      nlinarith [sq_nonneg (Real.sqrt M * Real.sqrt m - 1)]
    have h3 : (Real.sqrt (M / m) - 1) / (Real.sqrt (M / m) + 1) = Real.tanh (Real.log (M / m) / 4) := by
      set R := M / m; have hR : 0 < R := div_pos hM hm
      set t := Real.log R / 4; have het_pos : 0 < Real.exp t := Real.exp_pos t
      have hsqrt_eq : Real.sqrt R = Real.exp (2 * t) := by
        rw [show 2 * t = Real.log R / 2 by dsimp only [t]; ring]
        have hsq : Real.exp (Real.log R / 2) ^ 2 = R := by
          rw [← Real.exp_nat_mul, show (2 : ℕ) * (Real.log R / 2) = Real.log R by push_cast; ring, Real.exp_log hR]
        exact (Real.sqrt_eq_iff_eq_sq hR.le (Real.exp_pos _).le).mpr hsq.symm
      rw [hsqrt_eq, Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq,
        show Real.exp (2 * t) = Real.exp t * Real.exp t by rw [← Real.exp_add]; congr 1; ring,
        Real.exp_neg t]
      field_simp [het_pos.ne']
    have h4 := htanh_mono (div_le_div_of_nonneg_right hlogR (by norm_num : (0 : ℝ) ≤ 4))
    linarith

private theorem dobrushin_rowSoftmaxTemp_le_tanh_hodge {Q K : Type*} [Fintype Q] [Nonempty Q]
    [Fintype K] [Nonempty K] (β : ℝ) (hβ : 0 ≤ β) (L : Q → K → ℝ) :
    dobrushinCoeff (rowSoftmaxTemp β L) ≤ Real.tanh (β * hodgeOscillation L / 4) := by
  unfold dobrushinCoeff
  rw [Finset.sup'_le_iff]
  intro ⟨i₁, i₂⟩ _
  have hZpos : ∀ i : Q, 0 < ∑ k : K, Real.exp (β * L i k) := fun i =>
    Finset.sum_pos (fun k _ => Real.exp_pos _) Finset.univ_nonempty
  have hp0 : ∀ j : K, 0 < rowSoftmaxTemp β L i₁ j := fun j => div_pos (Real.exp_pos _) (hZpos i₁)
  have hq0 : ∀ j : K, 0 < rowSoftmaxTemp β L i₂ j := fun j => div_pos (Real.exp_pos _) (hZpos i₂)
  have hp1 : ∑ j : K, rowSoftmaxTemp β L i₁ j = 1 := by
    unfold rowSoftmaxTemp softmax; rw [← Finset.sum_div]; exact div_self (hZpos i₁).ne'
  have hq1 : ∑ j : K, rowSoftmaxTemp β L i₂ j = 1 := by
    unfold rowSoftmaxTemp softmax; rw [← Finset.sum_div]; exact div_self (hZpos i₂).ne'
  refine birkhoff_hopf_tv_le_tanh (rowSoftmaxTemp β L i₁) (rowSoftmaxTemp β L i₂) hp0 hq0 hp1 hq1 ?_
  intro j₁ j₂
  have hlog : ∀ i : Q, ∀ j : K, Real.log (rowSoftmaxTemp β L i j) =
      β * L i j - Real.log (∑ k : K, Real.exp (β * L i k)) := fun i j => by
    unfold rowSoftmaxTemp softmax
    rw [Real.log_div (Real.exp_pos _).ne' (hZpos i).ne', Real.log_exp]
  rw [Real.log_div (hp0 j₁).ne' (hq0 j₁).ne', Real.log_div (hp0 j₂).ne' (hq0 j₂).ne',
    hlog i₁ j₁, hlog i₂ j₁, hlog i₁ j₂, hlog i₂ j₂]
  have hfc : β * L i₁ j₁ - Real.log (∑ k : K, Real.exp (β * L i₁ k)) -
      (β * L i₂ j₁ - Real.log (∑ k : K, Real.exp (β * L i₂ k))) -
      (β * L i₁ j₂ - Real.log (∑ k : K, Real.exp (β * L i₁ k)) -
      (β * L i₂ j₂ - Real.log (∑ k : K, Real.exp (β * L i₂ k)))) =
      β * fourCorner L i₁ i₂ j₁ j₂ := by unfold fourCorner; ring
  rw [hfc]
  exact mul_le_mul_of_nonneg_left
    (Finset.le_sup' (fun t : (Q × Q) × (K × K) => fourCorner L t.1.1 t.1.2 t.2.1 t.2.2)
      (Finset.mem_univ ((i₁, i₂), (j₁, j₂)))) hβ

end SimplexAndHodgePrimitives

/-! ## Section 1: Spectral Operator Norm, Muon Polar Steepest Descent & `√r` Speedup -/

section SpectralDualSteepestDescent

/-- Matrix as a continuous linear map between finite-dimensional real Euclidean spaces. -/
def matToCLM {m n : ℕ} (M : Matrix (Fin m) (Fin n) ℝ) :
    EuclideanSpace ℝ (Fin n) →L[ℝ] EuclideanSpace ℝ (Fin m) :=
  (Matrix.toEuclideanLin M).toContinuousLinearMap

/-- Algebraic operator-norm bound `‖M x‖₂² ≤ L² ‖x‖₂²` for all `x : Fin n → ℝ`. -/
def IsOpNormLe {m n : ℕ} (M : Matrix (Fin m) (Fin n) ℝ) (L : ℝ) : Prop :=
  ∀ x : Fin n → ℝ, (M.mulVec x) ⬝ᵥ (M.mulVec x) ≤ L ^ 2 * (x ⬝ᵥ x)

/-- SVD-factored matrix `U * diag(σ) * Vᵀ`. -/
def svdMatrix {m n r : ℕ} (U : Matrix (Fin m) (Fin r) ℝ) (σ : Fin r → ℝ)
    (V : Matrix (Fin n) (Fin r) ℝ) : Matrix (Fin m) (Fin n) ℝ :=
  U * Matrix.diagonal σ * V.transpose

/-- Polar factor `P = U * Vᵀ` associated with orthonormal singular frames `U, V`. -/
def polarFactor {m n r : ℕ} (U : Matrix (Fin m) (Fin r) ℝ)
    (V : Matrix (Fin n) (Fin r) ℝ) : Matrix (Fin m) (Fin n) ℝ :=
  U * V.transpose

theorem euclid_norm_sq_eq_dot {n : ℕ} (v : EuclideanSpace ℝ (Fin n)) :
    ‖v‖ ^ 2 = v.ofLp ⬝ᵥ v.ofLp := by
  rw [EuclideanSpace.norm_sq_eq]; simp only [Real.norm_eq_abs, sq_abs]; simp only [dotProduct, sq]

theorem matToCLM_apply_ofLp {m n : ℕ} (M : Matrix (Fin m) (Fin n) ℝ)
    (v : EuclideanSpace ℝ (Fin n)) :
    (matToCLM M v).ofLp = M.mulVec v.ofLp := rfl

/-- Exact equivalence between `ContinuousLinearMap` operator norm `‖matToCLM M‖ ≤ L` and
`IsOpNormLe M L` (for `0 ≤ L`). -/
theorem matOpNorm_le_iff_isOpNormLe {m n : ℕ} (M : Matrix (Fin m) (Fin n) ℝ)
    {L : ℝ} (hL : 0 ≤ L) :
    ‖matToCLM M‖ ≤ L ↔ IsOpNormLe M L := by
  rw [ContinuousLinearMap.opNorm_le_iff hL]
  refine ⟨fun h x => ?_, fun h v => ?_⟩
  · have hsq := pow_le_pow_left₀ (norm_nonneg _) (h (WithLp.toLp 2 x)) 2
    simpa only [mul_pow, euclid_norm_sq_eq_dot, matToCLM_apply_ofLp] using hsq
  · have hsq : ‖matToCLM M v‖ ^ 2 ≤ (L * ‖v‖) ^ 2 := by
      rw [mul_pow, euclid_norm_sq_eq_dot, euclid_norm_sq_eq_dot, matToCLM_apply_ofLp]; exact h v.ofLp
    nlinarith [mul_nonneg hL (norm_nonneg v), norm_nonneg (matToCLM M v),
      sq_nonneg (L * ‖v‖ - ‖matToCLM M v‖)]

/-- Semi-orthogonal left multiplication preserves Euclidean vector norm. -/
theorem mulVec_dot_eq_of_semiOrth {m r : ℕ} (U : Matrix (Fin m) (Fin r) ℝ)
    (hU : U.transpose * U = 1) (y : Fin r → ℝ) :
    (U.mulVec y) ⬝ᵥ (U.mulVec y) = y ⬝ᵥ y := by
  rw [Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose, Matrix.mulVec_mulVec, hU, Matrix.one_mulVec]

/-- Semi-orthogonal transpose projection contracts Euclidean norm. -/
theorem transpose_mulVec_dot_le_of_semiOrth {n r : ℕ} (V : Matrix (Fin n) (Fin r) ℝ)
    (hV : V.transpose * V = 1) (x : Fin n → ℝ) :
    (V.transpose.mulVec x) ⬝ᵥ (V.transpose.mulVec x) ≤ x ⬝ᵥ x := by
  let p : Fin n → ℝ := V.mulVec (V.transpose.mulVec x)
  have hp_sq : p ⬝ᵥ p = (V.transpose.mulVec x) ⬝ᵥ (V.transpose.mulVec x) :=
    mulVec_dot_eq_of_semiOrth V hV _
  have hxp : x ⬝ᵥ p = (V.transpose.mulVec x) ⬝ᵥ (V.transpose.mulVec x) := by
    dsimp only [p]; rw [Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose]
  have hperp_nn : 0 ≤ (x - p) ⬝ᵥ (x - p) := Finset.sum_nonneg fun _ _ => mul_self_nonneg _
  rw [sub_dotProduct, dotProduct_sub, dotProduct_sub, dotProduct_comm p x] at hperp_nn
  linarith

/-- The polar factor `P = U Vᵀ` is always a spectral contraction (`‖P‖_op ≤ 1`). -/
theorem polarFactor_opNorm_le_one {m n r : ℕ} (U : Matrix (Fin m) (Fin r) ℝ)
    (V : Matrix (Fin n) (Fin r) ℝ) (hU : U.transpose * U = 1) (hV : V.transpose * V = 1) :
    ‖matToCLM (polarFactor U V)‖ ≤ 1 := by
  rw [matOpNorm_le_iff_isOpNormLe _ zero_le_one]
  intro x
  rw [one_pow, one_mul, polarFactor, ← Matrix.mulVec_mulVec,
    mulVec_dot_eq_of_semiOrth U hU (V.transpose.mulVec x)]
  exact transpose_mulVec_dot_le_of_semiOrth V hV x

/-- Whenever `0 < r`, the polar factor `P = U Vᵀ` has exact spectral operator norm `‖P‖_op = 1`. -/
theorem polarFactor_opNorm_eq_one {m n r : ℕ} (hr : 0 < r)
    (U : Matrix (Fin m) (Fin r) ℝ) (V : Matrix (Fin n) (Fin r) ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1) :
    ‖matToCLM (polarFactor U V)‖ = 1 := by
  refine le_antisymm (polarFactor_opNorm_le_one U V hU hV) ?_
  let e0 : Fin r → ℝ := fun k => if k = ⟨0, hr⟩ then 1 else 0
  let v0 : Fin n → ℝ := V.mulVec e0
  have he0_dot : e0 ⬝ᵥ e0 = 1 := by simp [dotProduct, e0]
  have hPv0 : (polarFactor U V).mulVec v0 = U.mulVec e0 := by
    dsimp only [polarFactor, v0]; rw [Matrix.mulVec_mulVec, Matrix.mul_assoc, hV, Matrix.mul_one]
  have hnorm_v0 : ‖WithLp.toLp 2 v0‖ = 1 := by
    have hsq : ‖WithLp.toLp 2 v0‖ ^ 2 = 1 := by
      rw [euclid_norm_sq_eq_dot]; exact (mulVec_dot_eq_of_semiOrth V hV e0).trans he0_dot
    nlinarith [norm_nonneg (WithLp.toLp 2 v0)]
  have hnorm_Pv0 : ‖matToCLM (polarFactor U V) (WithLp.toLp 2 v0)‖ = 1 := by
    have hsq : ‖matToCLM (polarFactor U V) (WithLp.toLp 2 v0)‖ ^ 2 = 1 := by
      rw [euclid_norm_sq_eq_dot, matToCLM_apply_ofLp, hPv0]
      exact (mulVec_dot_eq_of_semiOrth U hU e0).trans he0_dot
    nlinarith [norm_nonneg (matToCLM (polarFactor U V) (WithLp.toLp 2 v0))]
  simpa only [hnorm_v0, hnorm_Pv0, mul_one] using (matToCLM (polarFactor U V)).le_opNorm (WithLp.toLp 2 v0)

private theorem semiOrth_col_dot {m r : ℕ} (U : Matrix (Fin m) (Fin r) ℝ)
    (hU : U.transpose * U = 1) (i : Fin r) :
    (fun a => U a i) ⬝ᵥ (fun a => U a i) = 1 := by
  simpa [Matrix.mul_apply, Matrix.transpose_apply, dotProduct, Matrix.one_apply] using
    congrFun (congrFun hU i) i

private theorem entry_ut_delta_v_eq {m n r : ℕ}
    (U : Matrix (Fin m) (Fin r) ℝ) (V : Matrix (Fin n) (Fin r) ℝ)
    (Δ : Matrix (Fin m) (Fin n) ℝ) (i : Fin r) :
    (U.transpose * Δ * V) i i = (fun a => U a i) ⬝ᵥ (Δ.mulVec fun b => V b i) := by
  simp only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.mulVec, dotProduct]
  calc ∑ x : Fin n, (∑ a : Fin m, U a i * Δ a x) * V x i
      = ∑ x : Fin n, ∑ a : Fin m, U a i * (Δ a x * V x i) :=
        Finset.sum_congr rfl fun _ _ => by rw [Finset.sum_mul]; exact Finset.sum_congr rfl fun _ _ => by ring
    _ = ∑ a : Fin m, ∑ x : Fin n, U a i * (Δ a x * V x i) := Finset.sum_comm
    _ = ∑ a : Fin m, U a i * ∑ x : Fin n, Δ a x * V x i :=
        Finset.sum_congr rfl fun _ _ => (Finset.mul_sum _ _ _).symm

private theorem diag_ut_delta_v_le_one {m n r : ℕ}
    (U : Matrix (Fin m) (Fin r) ℝ) (V : Matrix (Fin n) (Fin r) ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1)
    (Δ : Matrix (Fin m) (Fin n) ℝ) (hΔ : IsOpNormLe Δ 1) (i : Fin r) :
    (U.transpose * Δ * V) i i ≤ 1 := by
  rw [entry_ut_delta_v_eq]
  have hcs : ((fun a => U a i) ⬝ᵥ Δ.mulVec fun b => V b i) ^ 2 ≤
      ((fun a => U a i) ⬝ᵥ fun a => U a i) * ((Δ.mulVec fun b => V b i) ⬝ᵥ (Δ.mulVec fun b => V b i)) := by
    simpa [dotProduct, sq] using Finset.sum_mul_sq_le_sq_mul_sq Finset.univ (fun a => U a i) (Δ.mulVec fun b => V b i)
  have hΔv : (Δ.mulVec fun b => V b i) ⬝ᵥ (Δ.mulVec fun b => V b i) ≤ 1 := by
    simpa only [one_pow, one_mul, semiOrth_col_dot V hV i] using hΔ (fun b => V b i)
  rw [semiOrth_col_dot U hU i, one_mul] at hcs
  nlinarith [sq_nonneg (((fun a => U a i) ⬝ᵥ Δ.mulVec fun b => V b i) - 1)]

/-- Trace inner product of an SVD matrix `G = U diag(σ) Vᵀ` with any `Δ` equals
`∑_i σ_i (Uᵀ Δ V)_{ii}`. -/
theorem trace_svd_transpose_mul {m n r : ℕ}
    (U : Matrix (Fin m) (Fin r) ℝ) (V : Matrix (Fin n) (Fin r) ℝ) (σ : Fin r → ℝ)
    (Δ : Matrix (Fin m) (Fin n) ℝ) :
    ((svdMatrix U σ V).transpose * Δ).trace = ∑ i : Fin r, σ i * (U.transpose * Δ * V) i i := by
  have htr : ((svdMatrix U σ V).transpose * Δ).trace =
      (Matrix.diagonal σ * (U.transpose * Δ * V)).trace := by
    unfold svdMatrix
    rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.diagonal_transpose]
    calc (V * (Matrix.diagonal σ * U.transpose) * Δ).trace
        = (V * (Matrix.diagonal σ * (U.transpose * Δ))).trace := by simp only [Matrix.mul_assoc]
      _ = (Matrix.diagonal σ * (U.transpose * Δ) * V).trace := Matrix.trace_mul_comm _ _
      _ = (Matrix.diagonal σ * (U.transpose * Δ * V)).trace := by simp only [Matrix.mul_assoc]
  rw [htr]; simp only [Matrix.trace, Matrix.diag, Matrix.diagonal_mul]

/-- **Exact Spectral–Nuclear Dual Steepest Descent (Muon Polar Optimality):**
For any SVD-factored gradient `G = U diag(σ) Vᵀ` (`Uᵀ U = 1`, `Vᵀ V = 1`, `σ ≥ 0`):
1. Every unit-spectral-norm step `Δ` (`‖Δ‖_op ≤ 1`) satisfies `tr(Gᵀ Δ) ≤ ∑_i σ_i`;
2. The polar factor `P = U Vᵀ` is feasible (`‖P‖_op ≤ 1`) and attains `tr(Gᵀ P) = ∑_i σ_i`;
3. If `∀ i, 0 < σ i`, every unit-op-norm maximizer satisfies `Δ * V = U`. -/
theorem muon_polar_steepest_descent {m n r : ℕ}
    (U : Matrix (Fin m) (Fin r) ℝ) (V : Matrix (Fin n) (Fin r) ℝ) (σ : Fin r → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1) (hσ : ∀ i, 0 ≤ σ i) :
    let G := svdMatrix U σ V
    let P := polarFactor U V
    ‖matToCLM P‖ ≤ 1 ∧
      (G.transpose * P).trace = ∑ i : Fin r, σ i ∧
      (∀ Δ : Matrix (Fin m) (Fin n) ℝ, ‖matToCLM Δ‖ ≤ 1 →
        (G.transpose * Δ).trace ≤ ∑ i : Fin r, σ i) ∧
      ((∀ i, 0 < σ i) → ∀ Δ : Matrix (Fin m) (Fin n) ℝ, ‖matToCLM Δ‖ ≤ 1 →
        (G.transpose * Δ).trace = ∑ i : Fin r, σ i → Δ * V = U) := by
  intro G P
  have hP_trace : (G.transpose * P).trace = ∑ i : Fin r, σ i := by
    rw [trace_svd_transpose_mul]
    have hmid : U.transpose * P * V = 1 := by
      dsimp only [P, polarFactor]
      calc U.transpose * (U * V.transpose) * V = (U.transpose * U) * (V.transpose * V) := by simp only [Matrix.mul_assoc]
        _ = 1 := by rw [hU, hV, Matrix.one_mul]
    rw [hmid]; simp only [Matrix.one_apply_eq, mul_one]
  refine ⟨polarFactor_opNorm_le_one U V hU hV, hP_trace, fun Δ hΔ => ?_, fun hσ_pos Δ hΔ heq => ?_⟩
  · have hΔ' := (matOpNorm_le_iff_isOpNormLe Δ zero_le_one).mp hΔ
    rw [trace_svd_transpose_mul]
    exact Finset.sum_le_sum fun i _ => by nlinarith [hσ i, diag_ut_delta_v_le_one U V hU hV Δ hΔ' i]
  · have hΔ' := (matOpNorm_le_iff_isOpNormLe Δ zero_le_one).mp hΔ
    rw [trace_svd_transpose_mul] at heq
    have hdiff_zero : ∑ i : Fin r, σ i * (1 - (U.transpose * Δ * V) i i) = 0 := by
      have hrew : ∑ i : Fin r, σ i * (1 - (U.transpose * Δ * V) i i) =
          (∑ i : Fin r, σ i) - ∑ i : Fin r, σ i * (U.transpose * Δ * V) i i := by
        rw [← Finset.sum_sub_distrib]; exact Finset.sum_congr rfl fun _ _ => by ring
      linarith
    have hdiag_one : ∀ i : Fin r, (U.transpose * Δ * V) i i = 1 := fun i => by
      have hzero := (Finset.sum_eq_zero_iff_of_nonneg fun j _ =>
        mul_nonneg (hσ j) (sub_nonneg.mpr (diag_ut_delta_v_le_one U V hU hV Δ hΔ' j))).mp hdiff_zero i
        (Finset.mem_univ i)
      linarith [(mul_eq_zero.mp hzero).resolve_left (hσ_pos i).ne']
    ext a i
    let ui : Fin m → ℝ := fun x => U x i
    let vi : Fin n → ℝ := fun y => V y i
    have hui := semiOrth_col_dot U hU i
    have hinner : ui ⬝ᵥ Δ.mulVec vi = 1 := (entry_ut_delta_v_eq U V Δ i).symm.trans (hdiag_one i)
    have hvi : vi ⬝ᵥ vi = 1 := semiOrth_col_dot V hV i
    have hΔv : (Δ.mulVec vi) ⬝ᵥ (Δ.mulVec vi) ≤ 1 := by
      simpa only [one_pow, one_mul, hvi] using hΔ' vi
    have hsq_zero : (Δ.mulVec vi - ui) ⬝ᵥ (Δ.mulVec vi - ui) = 0 :=
      le_antisymm (by rw [sub_dotProduct, dotProduct_sub, dotProduct_sub, dotProduct_comm (Δ.mulVec vi) ui]; linarith)
        (Finset.sum_nonneg fun _ _ => mul_self_nonneg _)
    have ha_zero := (Finset.sum_eq_zero_iff_of_nonneg fun _ _ => mul_self_nonneg _).mp hsq_zero a (Finset.mem_univ a)
    simpa [Matrix.mul_apply, Matrix.mulVec, dotProduct, ui, vi] using sub_eq_zero.mp (mul_self_eq_zero.mp ha_zero)

/-- Global uniqueness of the polar steepest-descent maximizer when `V` is square orthogonal. -/
theorem muon_polar_steepest_descent_unique {m n : ℕ}
    (U : Matrix (Fin m) (Fin n) ℝ) (V : Matrix (Fin n) (Fin n) ℝ) (σ : Fin n → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1) (hV' : V * V.transpose = 1)
    (hσ : ∀ i, 0 < σ i) {Δ : Matrix (Fin m) (Fin n) ℝ} (hΔ : ‖matToCLM Δ‖ ≤ 1)
    (hmax : ((svdMatrix U σ V).transpose * Δ).trace = ∑ i : Fin n, σ i) :
    Δ = polarFactor U V := by
  have hΔV := (muon_polar_steepest_descent U V σ hU hV (fun i => (hσ i).le)).2.2.2 hσ Δ hΔ hmax
  calc Δ = Δ * (V * V.transpose) := by rw [hV', Matrix.mul_one]
    _ = (Δ * V) * V.transpose := by simp only [Matrix.mul_assoc]
    _ = polarFactor U V := by rw [hΔV]; rfl

/-- Balanced SVD LoRA factorization matches the variational nuclear-norm floor `2 tr(Gᵀ P)`. -/
theorem svd_polar_matches_lora_balanced_nuclear {m n r : ℕ}
    (U : Matrix (Fin m) (Fin r) ℝ) (V : Matrix (Fin n) (Fin r) ℝ) (σ : Fin r → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1) (hσ : ∀ i, 0 ≤ σ i) :
    let B : Matrix (Fin m) (Fin r) ℝ := U * Matrix.diagonal (fun i => Real.sqrt (σ i))
    let A : Matrix (Fin r) (Fin n) ℝ := Matrix.diagonal (fun i => Real.sqrt (σ i)) * V.transpose
    B * A = svdMatrix U σ V ∧
      B.transpose * B = A * A.transpose ∧
      loraCost B A = 2 * ((svdMatrix U σ V).transpose * polarFactor U V).trace := by
  intro B A
  have h := lora_nuclear_norm_attained U V hU hV σ hσ
  have hP := (muon_polar_steepest_descent U V σ hU hV hσ).2.1
  exact ⟨h.1, h.2.2.2.1, by linarith [h.2.2.2.2]⟩

/-- Squared Frobenius norm of an SVD-factored matrix equals `∑_i σ_i²`. -/
theorem svdMatrix_frobSq {m n r : ℕ}
    (U : Matrix (Fin m) (Fin r) ℝ) (V : Matrix (Fin n) (Fin r) ℝ) (σ : Fin r → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1) :
    frobSq (svdMatrix U σ V) = ∑ i : Fin r, (σ i) ^ 2 := by
  rw [frobSq_eq_trace_transpose_mul]
  unfold svdMatrix
  rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.diagonal_transpose]
  have htr : (V * (Matrix.diagonal σ * U.transpose) * (U * Matrix.diagonal σ * V.transpose)).trace =
      (Matrix.diagonal σ * Matrix.diagonal σ).trace := calc
    (V * (Matrix.diagonal σ * U.transpose) * (U * Matrix.diagonal σ * V.transpose)).trace
        = (V * (Matrix.diagonal σ * (U.transpose * U) * Matrix.diagonal σ) * V.transpose).trace := by simp only [Matrix.mul_assoc]
      _ = (V * (Matrix.diagonal σ * Matrix.diagonal σ) * V.transpose).trace := by rw [hU, Matrix.mul_one]
      _ = (V.transpose * (V * (Matrix.diagonal σ * Matrix.diagonal σ))).trace := Matrix.trace_mul_comm _ _
      _ = ((V.transpose * V) * (Matrix.diagonal σ * Matrix.diagonal σ)).trace := by simp only [Matrix.mul_assoc]
      _ = (Matrix.diagonal σ * Matrix.diagonal σ).trace := by rw [hV, Matrix.one_mul]
  rw [htr, Matrix.diagonal_mul_diagonal]
  simp only [Matrix.trace, Matrix.diag, Matrix.diagonal_apply_eq, sq]

/-- **Exact `√r` Nuclear-vs-Frobenius Speedup Sandwich:**
`‖G‖_F ≤ ∑ σ_i ≤ √r · ‖G‖_F`. -/
theorem nuclear_vs_frobenius_sqrt_ratio {m n r : ℕ}
    (U : Matrix (Fin m) (Fin r) ℝ) (V : Matrix (Fin n) (Fin r) ℝ) (σ : Fin r → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1) (hσ : ∀ i, 0 ≤ σ i) :
    Real.sqrt (frobSq (svdMatrix U σ V)) ≤ ∑ i : Fin r, σ i ∧
      ∑ i : Fin r, σ i ≤ Real.sqrt (r : ℝ) * Real.sqrt (frobSq (svdMatrix U σ V)) := by
  rw [svdMatrix_frobSq U V σ hU hV]
  have hsum_nn : 0 ≤ ∑ i : Fin r, σ i := Finset.sum_nonneg fun i _ => hσ i
  have hsq_nn : 0 ≤ ∑ i : Fin r, (σ i) ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
  constructor
  · have hle : ∑ i : Fin r, (σ i) ^ 2 ≤ (∑ i : Fin r, σ i) ^ 2 := calc
      ∑ i : Fin r, (σ i) ^ 2 ≤ ∑ i : Fin r, σ i * ∑ j : Fin r, σ j :=
        Finset.sum_le_sum fun i _ => by rw [sq]; exact mul_le_mul_of_nonneg_left (Finset.single_le_sum (fun j _ => hσ j) (Finset.mem_univ i)) (hσ i)
      _ = (∑ i : Fin r, σ i) ^ 2 := by rw [← Finset.sum_mul, sq]
    rw [← Real.sqrt_sq hsum_nn]; exact Real.sqrt_le_sqrt hle
  · have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (Fin r)) (fun _ => (1 : ℝ)) σ
    simp only [one_mul, one_pow, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, mul_one] at hcs
    have hsq_rhs : (Real.sqrt (r : ℝ) * Real.sqrt (∑ i : Fin r, (σ i) ^ 2)) ^ 2 = (r : ℝ) * ∑ i : Fin r, (σ i) ^ 2 := by
      rw [mul_pow, Real.sq_sqrt (Nat.cast_nonneg r), Real.sq_sqrt hsq_nn]
    nlinarith [show 0 ≤ Real.sqrt (r : ℝ) * Real.sqrt (∑ i : Fin r, (σ i) ^ 2) by positivity,
      sq_nonneg (Real.sqrt (r : ℝ) * Real.sqrt (∑ i : Fin r, (σ i) ^ 2) - ∑ i : Fin r, σ i)]

end SpectralDualSteepestDescent

/-! ## Section 2: Exact Newton–Schulz Polar Convergence (Scalar & Matrix Spectral Form) -/

section NewtonSchulzConvergence

/-- Standard 3rd-order Newton–Schulz scalar polar iteration `f(x) = (1/2) x (3 - x²)`. -/
def nsStep (x : ℝ) : ℝ :=
  (1 / 2 : ℝ) * x * (3 - x ^ 2)

/-- 5th-order Newton–Schulz scalar polar iteration `f₅(x) = (1/8) x (15 - 10 x² + 3 x⁴)`. -/
def nsStep5 (x : ℝ) : ℝ :=
  (1 / 8 : ℝ) * x * (15 - 10 * x ^ 2 + 3 * x ^ 4)

/-- Matrix Newton–Schulz polar iteration `X_{k+1} = (3/2) X_k - (1/2) X_k X_kᵀ X_k`. -/
def nsMatStep {m n : ℕ} (X : Matrix (Fin m) (Fin n) ℝ) : Matrix (Fin m) (Fin n) ℝ :=
  ((3 / 2 : ℝ) • X) - ((1 / 2 : ℝ) • (X * X.transpose * X))

/-- **Exact 3rd-Order Newton–Schulz Defect Identity:** `1 - f(x) = (1 - x)² (1 + x / 2)`. -/
theorem nsStep_one_sub (x : ℝ) : 1 - nsStep x = (1 - x) ^ 2 * (1 + x / 2) := by
  unfold nsStep; ring

/-- **Exact 5th-Order Cubic Defect Identity:**
`1 - f₅(x) = (1 - x)³ (1 + (9/8) x + (3/8) x²)`. -/
theorem nsStep5_one_sub_cubic (x : ℝ) :
    1 - nsStep5 x = (1 - x) ^ 3 * (1 + (9 / 8 : ℝ) * x + (3 / 8 : ℝ) * x ^ 2) := by
  unfold nsStep5; ring

/-- **1-Step Basin Capture `(0, √3) → (0, 1]`.** -/
theorem nsStep_maps_Ioo_sqrt3_into_Ioc_one {x : ℝ} (hx0 : 0 < x) (hx3 : x < Real.sqrt 3) :
    0 < nsStep x ∧ nsStep x ≤ 1 := by
  have hxsq : x ^ 2 < 3 := by
    have h := pow_lt_pow_left₀ hx3 hx0.le two_ne_zero
    rwa [Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 3)] at h
  exact ⟨by unfold nsStep; exact mul_pos (mul_pos (by norm_num) hx0) (by linarith),
    by linarith [nsStep_one_sub x, mul_nonneg (sq_nonneg (1 - x)) (show (0 : ℝ) ≤ 1 + x / 2 by linarith)]⟩

/-- **Quadratic Contraction & Monotonicity on `(0, 1]`.** -/
theorem nsStep_contraction_on_Ioc {x : ℝ} (hx0 : 0 < x) (hx1 : x ≤ 1) :
    x ≤ nsStep x ∧ nsStep x ≤ 1 ∧ 0 ≤ 1 - nsStep x ∧ 1 - nsStep x ≤ (3 / 2 : ℝ) * (1 - x) ^ 2 := by
  have hdef := nsStep_one_sub x
  have hinc : nsStep x - x = (1 / 2 : ℝ) * x * (1 - x ^ 2) := by unfold nsStep; ring
  have hnn : 0 ≤ (1 - x) ^ 2 * (1 + x / 2) := mul_nonneg (sq_nonneg _) (by linarith)
  exact ⟨by nlinarith, by linarith, by linarith, by nlinarith [sq_nonneg (1 - x)]⟩

theorem nsStep_iter_mem_Icc {x : ℝ} (hx0 : 0 < x) (hx1 : x ≤ 1) (k : ℕ) :
    x ≤ nsStep^[k] x ∧ nsStep^[k] x ≤ 1 := by
  induction k with
  | zero => exact ⟨le_rfl, hx1⟩
  | succ k ih =>
    rw [Function.iterate_succ_apply']
    have hstep := nsStep_contraction_on_Ioc (lt_of_lt_of_le hx0 ih.1) ih.2
    exact ⟨ih.1.trans hstep.1, hstep.2.1⟩

/-- **Super-Exponential Quadratic Doubling on `(0, 1]`:**
`(3/2) (1 - f^[k] x) ≤ ((3/2) (1 - x)) ^ (2 ^ k)`. -/
theorem nsStep_iter_quadratic_doubling {x : ℝ} (hx0 : 0 < x) (hx1 : x ≤ 1) (k : ℕ) :
    (3 / 2 : ℝ) * (1 - nsStep^[k] x) ≤ ((3 / 2 : ℝ) * (1 - x)) ^ (2 ^ k) := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [Function.iterate_succ_apply', pow_succ, pow_mul]
    have hmem := nsStep_iter_mem_Icc hx0 hx1 k
    have hstep := nsStep_contraction_on_Ioc (lt_of_lt_of_le hx0 hmem.1) hmem.2
    have h1 : (3 / 2 : ℝ) * (1 - nsStep (nsStep^[k] x)) ≤ ((3 / 2 : ℝ) * (1 - nsStep^[k] x)) ^ 2 := by
      nlinarith [hstep.2.2.2]
    have h2 := pow_le_pow_left₀ (show (0 : ℝ) ≤ (3 / 2 : ℝ) * (1 - nsStep^[k] x) by linarith [hmem.2]) ih 2
    exact h1.trans (by simpa [pow_mul] using h2)

/-- Unconditional geometric error bound on `(0, 1]`. -/
theorem nsStep_iter_geom_bound {x : ℝ} (hx0 : 0 < x) (hx1 : x ≤ 1) (k : ℕ) :
    0 ≤ 1 - nsStep^[k] x ∧ 1 - nsStep^[k] x ≤ (1 - x / 2) ^ k * (1 - x) := by
  induction k with
  | zero => simp [hx1]
  | succ k ih =>
    rw [Function.iterate_succ_apply', pow_succ']
    have hmem := nsStep_iter_mem_Icc hx0 hx1 k
    have hstep := nsStep_contraction_on_Ioc (lt_of_lt_of_le hx0 hmem.1) hmem.2
    have hfac_le : (1 - nsStep^[k] x) * (1 + nsStep^[k] x / 2) ≤ 1 - x / 2 := by
      have : (1 - nsStep^[k] x) * (1 + nsStep^[k] x / 2) = 1 - nsStep^[k] x / 2 - (nsStep^[k] x) ^ 2 / 2 := by ring
      nlinarith [hmem.1, sq_nonneg (nsStep^[k] x)]
    have hstep_le : 1 - nsStep (nsStep^[k] x) ≤ (1 - x / 2) * (1 - nsStep^[k] x) := by
      rw [nsStep_one_sub, show (1 - nsStep^[k] x) ^ 2 * (1 + nsStep^[k] x / 2) =
        ((1 - nsStep^[k] x) * (1 + nsStep^[k] x / 2)) * (1 - nsStep^[k] x) by ring]
      exact mul_le_mul_of_nonneg_right hfac_le ih.1
    refine ⟨hstep.2.2.1, hstep_le.trans ?_⟩
    calc (1 - x / 2) * (1 - nsStep^[k] x)
        ≤ (1 - x / 2) * ((1 - x / 2) ^ k * (1 - x)) := mul_le_mul_of_nonneg_left ih.2 (by linarith)
      _ = (1 - x / 2) * (1 - x / 2) ^ k * (1 - x) := by ring

/-- **Global Scalar Newton–Schulz Convergence on `(0, √3)`.** -/
theorem nsStep_iter_tendsto_one {x : ℝ} (hx0 : 0 < x) (hx3 : x < Real.sqrt 3) :
    Tendsto (fun k => nsStep^[k] x) atTop (nhds 1) := by
  have ⟨hy0, hy1⟩ := nsStep_maps_Ioo_sqrt3_into_Ioc_one hx0 hx3
  set y : ℝ := nsStep x
  have hpow : Tendsto (fun k : ℕ => (1 - y / 2) ^ k * (1 - y)) atTop (nhds 0) := by
    simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one (by linarith) (by linarith)).mul_const (1 - y)
  have hshift := squeeze_zero (fun k => (nsStep_iter_geom_bound hy0 hy1 k).1)
    (fun k => (nsStep_iter_geom_bound hy0 hy1 k).2) hpow
  have hlim_y : Tendsto (fun k : ℕ => nsStep^[k] y) atTop (nhds 1) := by
    simpa only [sub_sub_cancel, sub_zero] using (tendsto_const_nhds (x := (1 : ℝ))).sub hshift
  rw [← tendsto_add_atTop_iff_nat 1,
    show (fun k : ℕ => nsStep^[k + 1] x) = fun k => nsStep^[k] y from funext fun k => Function.iterate_succ_apply _ _ _]
  exact hlim_y

/-- Every finite Newton–Schulz matrix iterate is strictly `O(m) × O(n)`-equivariant. -/
theorem nsMatStep_orthogonal_equivariant {m n : ℕ}
    (Q₁ : Matrix (Fin m) (Fin m) ℝ) (Q₂ : Matrix (Fin n) (Fin n) ℝ)
    (hQ₁ : Q₁.transpose * Q₁ = 1) (hQ₂ : Q₂.transpose * Q₂ = 1)
    (X : Matrix (Fin m) (Fin n) ℝ) :
    nsMatStep (Q₁ * X * Q₂.transpose) = Q₁ * nsMatStep X * Q₂.transpose := by
  unfold nsMatStep
  have hcube : (Q₁ * X * Q₂.transpose) * (Q₁ * X * Q₂.transpose).transpose * (Q₁ * X * Q₂.transpose) =
      Q₁ * (X * X.transpose * X) * Q₂.transpose := by
    rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose]
    calc (Q₁ * X * Q₂.transpose) * (Q₂ * (X.transpose * Q₁.transpose)) * (Q₁ * X * Q₂.transpose)
        = Q₁ * X * (Q₂.transpose * Q₂) * X.transpose * (Q₁.transpose * Q₁) * X * Q₂.transpose := by simp only [Matrix.mul_assoc]
      _ = Q₁ * (X * X.transpose * X) * Q₂.transpose := by rw [hQ₂, hQ₁, Matrix.mul_one, Matrix.mul_one]; simp only [Matrix.mul_assoc]
  rw [hcube, Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_smul, Matrix.smul_mul, Matrix.mul_smul, Matrix.smul_mul]

/-- Matrix Newton–Schulz acts entrywise by `nsStep` on singular values of `U diag(s) Vᵀ`. -/
theorem nsMatStep_svd_eq {m n r : ℕ}
    (U : Matrix (Fin m) (Fin r) ℝ) (V : Matrix (Fin n) (Fin r) ℝ) (s : Fin r → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1) :
    nsMatStep (svdMatrix U s V) = svdMatrix U (fun i => nsStep (s i)) V := by
  unfold nsMatStep svdMatrix
  have hcube : (U * Matrix.diagonal s * V.transpose) * (U * Matrix.diagonal s * V.transpose).transpose *
      (U * Matrix.diagonal s * V.transpose) = U * Matrix.diagonal (fun i => (s i) ^ 3) * V.transpose := by
    rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.diagonal_transpose]
    calc (U * Matrix.diagonal s * V.transpose) * (V * (Matrix.diagonal s * U.transpose)) * (U * Matrix.diagonal s * V.transpose)
        = U * Matrix.diagonal s * (V.transpose * V) * Matrix.diagonal s * (U.transpose * U) *
            Matrix.diagonal s * V.transpose := by simp only [Matrix.mul_assoc]
      _ = U * (Matrix.diagonal s * Matrix.diagonal s * Matrix.diagonal s) * V.transpose := by
          rw [hV, hU, Matrix.mul_one, Matrix.mul_one]; simp only [Matrix.mul_assoc]
      _ = U * Matrix.diagonal (fun i => (s i) ^ 3) * V.transpose := by
          rw [Matrix.diagonal_mul_diagonal, Matrix.diagonal_mul_diagonal]; congr 3; exact funext fun _ => by ring
  have hsmul : ∀ (c : ℝ) (d : Fin r → ℝ),
      c • (U * Matrix.diagonal d * V.transpose) = U * Matrix.diagonal (fun i => c * d i) * V.transpose := fun c d => by
    rw [← Matrix.smul_mul, ← Matrix.mul_smul]; congr 2; ext i j; by_cases h : i = j <;> simp [h]
  rw [hcube, hsmul, hsmul, ← Matrix.sub_mul, ← Matrix.mul_sub]
  congr 2; ext i j
  by_cases h : i = j
  · subst h; simp only [Matrix.sub_apply, Matrix.diagonal_apply_eq, nsStep]; ring
  · simp [h]

/-- Exact `k`-th iterate of matrix Newton–Schulz on an SVD-factored matrix. -/
theorem nsMatStep_iter_svd_eq {m n r : ℕ}
    (U : Matrix (Fin m) (Fin r) ℝ) (V : Matrix (Fin n) (Fin r) ℝ) (s : Fin r → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1) (k : ℕ) :
    nsMatStep^[k] (svdMatrix U s V) = svdMatrix U (fun i => nsStep^[k] (s i)) V := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [Function.iterate_succ_apply', ih, nsMatStep_svd_eq U V _ hU hV]
    congr 1; exact funext fun i => (Function.iterate_succ_apply' _ _ _).symm

/-- **Exact Matrix Newton–Schulz Convergence to the Polar Factor:**
for `X₀ = U diag(s) Vᵀ` with `0 < s_i < √3`, `‖nsMatStep^[k] X₀ - U Vᵀ‖_F² → 0`. -/
theorem nsMatStep_iter_tendsto_polar {m n r : ℕ}
    (U : Matrix (Fin m) (Fin r) ℝ) (V : Matrix (Fin n) (Fin r) ℝ) (s : Fin r → ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1)
    (hs : ∀ i : Fin r, 0 < s i ∧ s i < Real.sqrt 3) :
    Tendsto (fun k => frobSq (nsMatStep^[k] (svdMatrix U s V) - polarFactor U V))
      atTop (nhds 0) := by
  have hfrob : ∀ k : ℕ, frobSq (nsMatStep^[k] (svdMatrix U s V) - polarFactor U V) =
      ∑ i : Fin r, (nsStep^[k] (s i) - 1) ^ 2 := fun k => by
    rw [nsMatStep_iter_svd_eq U V s hU hV k]
    have hdiff : svdMatrix U (fun i => nsStep^[k] (s i)) V - polarFactor U V =
        svdMatrix U (fun i => nsStep^[k] (s i) - 1) V := by
      unfold svdMatrix polarFactor
      rw [show U * V.transpose = U * Matrix.diagonal (fun _ : Fin r => (1 : ℝ)) * V.transpose by
        rw [Matrix.diagonal_one, Matrix.mul_one], ← Matrix.sub_mul, ← Matrix.mul_sub]
      congr 2; ext i j; by_cases h : i = j <;> simp [h]
    rw [hdiff, svdMatrix_frobSq U V _ hU hV]
  simp_rw [hfrob]
  have hterm : ∀ i : Fin r, Tendsto (fun k => (nsStep^[k] (s i) - 1) ^ 2) atTop (nhds 0) := fun i => by
    simpa using ((nsStep_iter_tendsto_one (hs i).1 (hs i).2).sub (tendsto_const_nhds (x := (1 : ℝ)))).pow 2
  simpa using tendsto_finsetSum (Finset.univ : Finset (Fin r)) fun i _ => hterm i

end NewtonSchulzConvergence

/-! ## Section 3: `O(m) × O(n)` Orthogonal Equivariance & Pre-Norm Invertibility Retention -/

section OrthogonalEquivarianceAndInvertibility

/-- **Exact `O(m) × O(n)` Equivariance of SVD & Muon Polar Updates.** -/
theorem muon_polar_orthogonal_equivariant {m n r : ℕ}
    (Q₁ : Matrix (Fin m) (Fin m) ℝ) (Q₂ : Matrix (Fin n) (Fin n) ℝ)
    (U : Matrix (Fin m) (Fin r) ℝ) (V : Matrix (Fin n) (Fin r) ℝ) (σ : Fin r → ℝ)
    (hQ₁ : Q₁.transpose * Q₁ = 1) (hQ₂ : Q₂.transpose * Q₂ = 1)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1) :
    (Q₁ * U).transpose * (Q₁ * U) = 1 ∧
      (Q₂ * V).transpose * (Q₂ * V) = 1 ∧
      Q₁ * svdMatrix U σ V * Q₂.transpose = svdMatrix (Q₁ * U) σ (Q₂ * V) ∧
      polarFactor (Q₁ * U) (Q₂ * V) = Q₁ * polarFactor U V * Q₂.transpose := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [Matrix.transpose_mul]
    calc U.transpose * Q₁.transpose * (Q₁ * U) = U.transpose * (Q₁.transpose * Q₁) * U := by simp only [Matrix.mul_assoc]
      _ = 1 := by rw [hQ₁, Matrix.mul_one, hU]
  · rw [Matrix.transpose_mul]
    calc V.transpose * Q₂.transpose * (Q₂ * V) = V.transpose * (Q₂.transpose * Q₂) * V := by simp only [Matrix.mul_assoc]
      _ = 1 := by rw [hQ₂, Matrix.mul_one, hV]
  · unfold svdMatrix; rw [Matrix.transpose_mul]; simp only [Matrix.mul_assoc]
  · unfold polarFactor; rw [Matrix.transpose_mul]; simp only [Matrix.mul_assoc]

/-- Exact `O(m) × O(n)` invariance of the spectral operator norm `‖Q₁ M Q₂ᵀ‖_op = ‖M‖_op`. -/
theorem matOpNorm_orthogonal_invariant {m n : ℕ}
    (Q₁ : Matrix (Fin m) (Fin m) ℝ) (Q₂ : Matrix (Fin n) (Fin n) ℝ)
    (hQ₁ : Q₁.transpose * Q₁ = 1) (hQ₂ : Q₂.transpose * Q₂ = 1) (hQ₂' : Q₂ * Q₂.transpose = 1)
    (M : Matrix (Fin m) (Fin n) ℝ) :
    ‖matToCLM (Q₁ * M * Q₂.transpose)‖ = ‖matToCLM M‖ := by
  have hle : ∀ (A : Matrix (Fin m) (Fin m) ℝ) (B : Matrix (Fin n) (Fin n) ℝ)
      (X : Matrix (Fin m) (Fin n) ℝ), A.transpose * A = 1 → B.transpose * B = 1 →
      ‖matToCLM (A * X * B.transpose)‖ ≤ ‖matToCLM X‖ := fun A B X hA hB => by
    rw [matOpNorm_le_iff_isOpNormLe _ (norm_nonneg _)]
    intro x
    have hX := (matOpNorm_le_iff_isOpNormLe X (norm_nonneg _)).mp le_rfl (B.transpose.mulVec x)
    rw [Matrix.mul_assoc, ← Matrix.mulVec_mulVec, mulVec_dot_eq_of_semiOrth A hA, ← Matrix.mulVec_mulVec]
    nlinarith [transpose_mulVec_dot_le_of_semiOrth B hB x, sq_nonneg ‖matToCLM X‖]
  refine le_antisymm (hle Q₁ Q₂ M hQ₁ hQ₂) ?_
  have hback : Q₁.transpose * (Q₁ * M * Q₂.transpose) * Q₂ = M := calc
    Q₁.transpose * (Q₁ * M * Q₂.transpose) * Q₂ = (Q₁.transpose * Q₁) * M * (Q₂.transpose * Q₂) := by simp only [Matrix.mul_assoc]
    _ = M := by rw [hQ₁, hQ₂, Matrix.one_mul, Matrix.mul_one]
  calc ‖matToCLM M‖ = ‖matToCLM (Q₁.transpose * (Q₁ * M * Q₂.transpose) * Q₂.transpose.transpose)‖ := by
        rw [Matrix.transpose_transpose, hback]
    _ ≤ ‖matToCLM (Q₁ * M * Q₂.transpose)‖ :=
        hle Q₁.transpose Q₂.transpose _ (by rw [Matrix.transpose_transpose]; exact mul_eq_one_comm.mp hQ₁)
          (by rw [Matrix.transpose_transpose]; exact hQ₂')

/-- Muon polar updates commute identically with `O(d)` scalar Pre-RMSNorm residual-stream gauge. -/
theorem muon_preserves_rmsNorm_orthogonal_gauge {d r : ℕ}
    (Q : Matrix (Fin d) (Fin d) ℝ) (hQ : Q.transpose * Q = 1)
    (W : Matrix (Fin d) (Fin d) ℝ) (U V : Matrix (Fin d) (Fin r) ℝ)
    (η eps c : ℝ) (x : Fin d → ℝ) :
    let W' := W - η • polarFactor U V
    let W_rot' := (Q * W * Q.transpose) - η • polarFactor (Q * U) (Q * V)
    W_rot'.mulVec (rmsNormScalar eps c (Q.mulVec x)) =
      Q.mulVec (W'.mulVec (rmsNormScalar eps c x)) := by
  intro W' W_rot'
  have hW_eq : W_rot' = Q * W' * Q.transpose := by
    dsimp only [W_rot', W', polarFactor]
    rw [Matrix.transpose_mul, Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_smul, Matrix.smul_mul]
    simp only [Matrix.mul_assoc]
  rw [hW_eq, rmsNormScalar_orthogonal_equivariant eps c Q hQ x, Matrix.mul_assoc,
    ← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec, Matrix.mulVec_mulVec _ Q.transpose Q,
    hQ, Matrix.one_mulVec]

/-- Elementwise sign update `sign(G)` (idealized SignSGD / Adam direction). -/
def entrywiseSign {m n : ℕ} (M : Matrix (Fin m) (Fin n) ℝ) : Matrix (Fin m) (Fin n) ℝ :=
  fun i j => if 0 < M i j then 1 else if M i j < 0 then -1 else 0

/-- **Explicit `O(2)` Symmetry-Breaking Witness for Coordinatewise `sign` Updates:**
under the 45° rotation `Q ∈ O(2)`, `entrywiseSign (Q G Qᵀ) ≠ Q (entrywiseSign G) Qᵀ`. -/
theorem signUpdate_breaks_O2_equivariance :
    ∃ (Q G : Matrix (Fin 2) (Fin 2) ℝ),
      Q.transpose * Q = 1 ∧ Q * Q.transpose = 1 ∧
        entrywiseSign (Q * G * Q.transpose) ≠ Q * entrywiseSign G * Q.transpose := by
  let s : ℝ := (Real.sqrt 2)⁻¹
  have hs_sq : s * s = 1 / 2 := by
    dsimp only [s]; rw [← mul_inv, Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 2)]; norm_num
  let Q : Matrix (Fin 2) (Fin 2) ℝ := ![![s, -s], ![s, s]]
  let G : Matrix (Fin 2) (Fin 2) ℝ := ![![1, 0], ![0, 0]]
  refine ⟨Q, G, ?_, ?_, ?_⟩
  · ext i j; fin_cases i <;> fin_cases j <;>
      simp [Q, Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_two] <;> linarith [hs_sq]
  · ext i j; fin_cases i <;> fin_cases j <;>
      simp [Q, Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_two] <;> linarith [hs_sq]
  · intro heq
    have h00 := congrFun (congrFun heq 0) 0
    have hG_sign : entrywiseSign G = G := by ext i j; fin_cases i <;> fin_cases j <;> simp [entrywiseSign, G]
    have hQGQ00 : (Q * G * Q.transpose) 0 0 = 1 / 2 := by
      simp [Q, G, Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_two]; linarith [hs_sq]
    have hlhs : entrywiseSign (Q * G * Q.transpose) 0 0 = 1 := by simp only [entrywiseSign, hQGQ00]; norm_num
    rw [hlhs, hG_sign, hQGQ00] at h00
    norm_num at h00

/-- Every Muon step `-η • P` (`η ≥ 0`, `0 < r`) has exact operator norm `η`. -/
theorem muon_step_opNorm_exact {m n r : ℕ} (hr : 0 < r) {η : ℝ} (hη : 0 ≤ η)
    (U : Matrix (Fin m) (Fin r) ℝ) (V : Matrix (Fin n) (Fin r) ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1) :
    ‖matToCLM (-(η • polarFactor U V))‖ = η := by
  have hmap : matToCLM (-(η • polarFactor U V)) = -(η • matToCLM (polarFactor U V)) := by
    ext v i; simp [matToCLM, Matrix.toLpLin_apply]
  rw [hmap, norm_neg, norm_smul, Real.norm_of_nonneg hη, polarFactor_opNorm_eq_one hr U V hU hV, mul_one]

/-- Gradient-norm-independent single-step operator-norm drift bound: `‖W₀ - η • P‖_op ≤ ‖W₀‖_op + η`. -/
theorem muon_weight_opNorm_drift_le {m n r : ℕ} {η : ℝ} (hη : 0 ≤ η)
    (W₀ : Matrix (Fin m) (Fin n) ℝ)
    (U : Matrix (Fin m) (Fin r) ℝ) (V : Matrix (Fin n) (Fin r) ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1) :
    ‖matToCLM (W₀ - η • polarFactor U V)‖ ≤ ‖matToCLM W₀‖ + η := by
  have hmap : matToCLM (W₀ - η • polarFactor U V) = matToCLM W₀ - η • matToCLM (polarFactor U V) := by
    ext v i; simp [matToCLM, Matrix.toLpLin_apply]
  rw [hmap]
  calc ‖matToCLM W₀ - η • matToCLM (polarFactor U V)‖
      ≤ ‖matToCLM W₀‖ + ‖η • matToCLM (polarFactor U V)‖ := norm_sub_le _ _
    _ = ‖matToCLM W₀‖ + η * ‖matToCLM (polarFactor U V)‖ := by rw [norm_smul, Real.norm_of_nonneg hη]
    _ ≤ ‖matToCLM W₀‖ + η * 1 := add_le_add_right (mul_le_mul_of_nonneg_left (polarFactor_opNorm_le_one U V hU hV) hη) _
    _ = ‖matToCLM W₀‖ + η := by ring

/-- Multi-step Muon trajectory `W_{t+1} = W_t - η_t • polarFactor (U_t) (V_t)`. -/
def muonWeightSeq {m n r : ℕ} (W₀ : Matrix (Fin m) (Fin n) ℝ) (η : ℕ → ℝ)
    (U : ℕ → Matrix (Fin m) (Fin r) ℝ) (V : ℕ → Matrix (Fin n) (Fin r) ℝ) :
    ℕ → Matrix (Fin m) (Fin n) ℝ
  | 0 => W₀
  | t + 1 => muonWeightSeq W₀ η U V t - η t • polarFactor (U t) (V t)

/-- Gradient-norm-independent `T`-step spectral norm envelope: `‖W_T‖_op ≤ ‖W₀‖_op + ∑_{t < T} η_t`. -/
theorem muon_multiStep_opNorm_le {m n r : ℕ} (W₀ : Matrix (Fin m) (Fin n) ℝ)
    (η : ℕ → ℝ) (hη : ∀ t, 0 ≤ η t)
    (U : ℕ → Matrix (Fin m) (Fin r) ℝ) (V : ℕ → Matrix (Fin n) (Fin r) ℝ)
    (hU : ∀ t, (U t).transpose * U t = 1) (hV : ∀ t, (V t).transpose * V t = 1) (T : ℕ) :
    ‖matToCLM (muonWeightSeq W₀ η U V T)‖ ≤ ‖matToCLM W₀‖ + ∑ t ∈ Finset.range T, η t := by
  induction T with
  | zero => simp [muonWeightSeq]
  | succ T ih =>
    rw [muonWeightSeq, Finset.sum_range_succ]
    linarith [muon_weight_opNorm_drift_le (hη T) (muonWeightSeq W₀ η U V T) (U T) (V T) (hU T) (hV T)]

/-- **Deterministic Single-Step Pre-Norm Bijectivity Retention Across Muon Updates.** -/
theorem muon_preserves_prenorm_bijectivity {d r : ℕ} {D eps L_g η : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (hLg : 0 ≤ L_g) (hη : 0 ≤ η)
    (W₀ : Matrix (Fin d) (Fin d) ℝ)
    (U V : Matrix (Fin d) (Fin r) ℝ) (hU : U.transpose * U = 1) (hV : V.transpose * V = 1)
    (g : EuclideanSpace ℝ (Fin d) → EuclideanSpace ℝ (Fin d))
    (hgLip : ∀ x y, ‖g x - g y‖ ≤ L_g * ‖x - y‖)
    (hcrit : (‖matToCLM W₀‖ + η) * L_g < Real.sqrt eps) :
    Function.Bijective
      (prenormResBlock D eps (fun z => matToCLM (W₀ - η • polarFactor U V) (g z))) :=
  prenorm_clm_comp_bijective hD heps hLg (matToCLM (W₀ - η • polarFactor U V)) g hgLip
    (lt_of_le_of_lt (mul_le_mul_of_nonneg_right (muon_weight_opNorm_drift_le hη W₀ U V hU hV) hLg) hcrit)

/-- **Deterministic Multi-Step Pre-Norm Bijectivity Retention Across `T` Muon Updates.** -/
theorem muon_multiStep_preserves_prenorm_bijectivity {d r : ℕ} {D eps L_g : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (hLg : 0 ≤ L_g)
    (W₀ : Matrix (Fin d) (Fin d) ℝ) (η : ℕ → ℝ) (hη : ∀ t, 0 ≤ η t)
    (U V : ℕ → Matrix (Fin d) (Fin r) ℝ)
    (hU : ∀ t, (U t).transpose * U t = 1) (hV : ∀ t, (V t).transpose * V t = 1)
    (g : EuclideanSpace ℝ (Fin d) → EuclideanSpace ℝ (Fin d))
    (hgLip : ∀ x y, ‖g x - g y‖ ≤ L_g * ‖x - y‖)
    (T : ℕ) (hcrit : (‖matToCLM W₀‖ + ∑ t ∈ Finset.range T, η t) * L_g < Real.sqrt eps) :
    Function.Bijective
      (prenormResBlock D eps (fun z => matToCLM (muonWeightSeq W₀ η U V T) (g z))) :=
  prenorm_clm_comp_bijective hD heps hLg (matToCLM (muonWeightSeq W₀ η U V T)) g hgLip
    (lt_of_le_of_lt (mul_le_mul_of_nonneg_right (muon_multiStep_opNorm_le W₀ η hη U V hU hV T) hLg) hcrit)

end OrthogonalEquivarianceAndInvertibility

/-! ## Section 4: Rectangular LoRA `O(η²)` Cancellation & Zero-Weight-Decay Self-Balancing -/

section MuonLoRABalancing

/-- One-step Muon polar update on the tall LoRA factor `B`. -/
def muonLoRAStepB {m r : ℕ} (η : ℝ) (P_B B : Matrix (Fin m) (Fin r) ℝ) :
    Matrix (Fin m) (Fin r) ℝ :=
  B - η • P_B

/-- One-step Muon polar update on the wide LoRA factor `A`. -/
def muonLoRAStepA {r n : ℕ} (η : ℝ) (P_A A : Matrix (Fin r) (Fin n) ℝ) :
    Matrix (Fin r) (Fin n) ℝ :=
  A - η • P_A

/-- One-step weight-decayed Muon polar update on `B`. -/
def muonLoRAWeightDecayStepB {m r : ℕ} (η lam : ℝ) (P_B B : Matrix (Fin m) (Fin r) ℝ) :
    Matrix (Fin m) (Fin r) ℝ :=
  (1 - η * lam) • B - η • P_B

/-- One-step weight-decayed Muon polar update on `A`. -/
def muonLoRAWeightDecayStepA {r n : ℕ} (η lam : ℝ) (P_A A : Matrix (Fin r) (Fin n) ℝ) :
    Matrix (Fin r) (Fin n) ℝ :=
  (1 - η * lam) • A - η • P_A

/-- Full-rank tall polar factor satisfies `P_Bᵀ P_B = I_r` for every row dimension `m`. -/
theorem tall_polarFactor_gram {m r : ℕ}
    (U_B : Matrix (Fin m) (Fin r) ℝ) (V_B : Matrix (Fin r) (Fin r) ℝ)
    (hU : U_Bᵀ * U_B = 1) (hV : V_Bᵀ * V_B = 1) :
    (polarFactor U_B V_B)ᵀ * polarFactor U_B V_B = 1 := by
  have hV' : V_B * V_Bᵀ = 1 := mul_eq_one_comm.mp hV
  unfold polarFactor
  rw [Matrix.transpose_mul, Matrix.transpose_transpose]
  calc V_B * U_Bᵀ * (U_B * V_Bᵀ) = V_B * (U_Bᵀ * U_B) * V_Bᵀ := by simp only [Matrix.mul_assoc]
    _ = 1 := by rw [hU, Matrix.mul_one, hV']

/-- Full-rank wide polar factor satisfies `P_A P_Aᵀ = I_r` for every column dimension `n`. -/
theorem wide_polarFactor_gram {r n : ℕ}
    (U_A : Matrix (Fin r) (Fin r) ℝ) (V_A : Matrix (Fin n) (Fin r) ℝ)
    (hU : U_Aᵀ * U_A = 1) (hV : V_Aᵀ * V_A = 1) :
    polarFactor U_A V_A * (polarFactor U_A V_A)ᵀ = 1 := by
  have hU' : U_A * U_Aᵀ = 1 := mul_eq_one_comm.mp hU
  unfold polarFactor
  rw [Matrix.transpose_mul, Matrix.transpose_transpose]
  calc U_A * V_Aᵀ * (V_A * U_Aᵀ) = U_A * (V_Aᵀ * V_A) * U_Aᵀ := by simp only [Matrix.mul_assoc]
    _ = 1 := by rw [hV, Matrix.mul_one, hU']

/-- Exact general one-step Gram-imbalance expansion for `(B - η P_B, A - η P_A)`. -/
theorem muon_gramImbalance_general_exact {m r n : ℕ} (η : ℝ)
    (B P_B : Matrix (Fin m) (Fin r) ℝ) (A P_A : Matrix (Fin r) (Fin n) ℝ) :
    gramImbalance (muonLoRAStepB η P_B B) (muonLoRAStepA η P_A A) =
      gramImbalance B A -
        η • (Bᵀ * P_B + P_Bᵀ * B - A * P_Aᵀ - P_A * Aᵀ) +
        (η ^ 2) • (P_Bᵀ * P_B - P_A * P_Aᵀ) := by
  unfold gramImbalance muonLoRAStepB muonLoRAStepA
  ext i j
  simp only [Matrix.transpose_sub, Matrix.transpose_smul, Matrix.sub_mul, Matrix.mul_sub,
    Matrix.smul_mul, Matrix.mul_smul, Matrix.add_apply, Matrix.sub_apply, Matrix.smul_apply,
    smul_eq_mul]
  ring

/-- **Exact Deterministic `O(η²)` Cancellation Across All Aspect Ratios (`m ≠ n`).** -/
theorem muon_gramImbalance_second_order_cancel {m r n : ℕ} (η : ℝ)
    (B P_B : Matrix (Fin m) (Fin r) ℝ) (A P_A : Matrix (Fin r) (Fin n) ℝ)
    (hPB : P_Bᵀ * P_B = 1) (hPA : P_A * P_Aᵀ = 1) :
    gramImbalance (B - η • P_B) (A - η • P_A) =
      gramImbalance B A - η • (Bᵀ * P_B + P_Bᵀ * B - A * P_Aᵀ - P_A * Aᵀ) := by
  change gramImbalance (muonLoRAStepB η P_B B) (muonLoRAStepA η P_A A) = _
  rw [muon_gramImbalance_general_exact, hPB, hPA, sub_self, smul_zero, add_zero]

theorem muon_polarFactor_gramImbalance_second_order_cancel {m r n : ℕ} (η : ℝ)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (U_B : Matrix (Fin m) (Fin r) ℝ) (V_B : Matrix (Fin r) (Fin r) ℝ)
    (U_A : Matrix (Fin r) (Fin r) ℝ) (V_A : Matrix (Fin n) (Fin r) ℝ)
    (hUB : U_Bᵀ * U_B = 1) (hVB : V_Bᵀ * V_B = 1)
    (hUA : U_Aᵀ * U_A = 1) (hVA : V_Aᵀ * V_A = 1) :
    let P_B := polarFactor U_B V_B
    let P_A := polarFactor U_A V_A
    gramImbalance (B - η • P_B) (A - η • P_A) =
      gramImbalance B A - η • (Bᵀ * P_B + P_Bᵀ * B - A * P_Aᵀ - P_A * Aᵀ) :=
  muon_gramImbalance_second_order_cancel η B (polarFactor U_B V_B) A (polarFactor U_A V_A)
    (tall_polarFactor_gram U_B V_B hUB hVB) (wide_polarFactor_gram U_A V_A hUA hVA)

theorem muon_weightDecay_gramImbalance_second_order_cancel {m r n : ℕ} (η lam : ℝ)
    (B P_B : Matrix (Fin m) (Fin r) ℝ) (A P_A : Matrix (Fin r) (Fin n) ℝ)
    (hPB : P_Bᵀ * P_B = 1) (hPA : P_A * P_Aᵀ = 1) :
    gramImbalance (muonLoRAWeightDecayStepB η lam P_B B) (muonLoRAWeightDecayStepA η lam P_A A) =
      ((1 - η * lam) ^ 2) • gramImbalance B A -
        (η * (1 - η * lam)) • (Bᵀ * P_B + P_Bᵀ * B - A * P_Aᵀ - P_A * Aᵀ) := by
  have hdiff : P_Bᵀ * P_B - P_A * P_Aᵀ = 0 := by rw [hPB, hPA, sub_self]
  unfold gramImbalance muonLoRAWeightDecayStepB muonLoRAWeightDecayStepA
  ext i j
  have h0ij : (P_Bᵀ * P_B) i j - (P_A * P_Aᵀ) i j = 0 := by
    simpa [Matrix.sub_apply] using congrFun (congrFun hdiff i) j
  simp only [Matrix.transpose_sub, Matrix.transpose_smul, Matrix.sub_mul, Matrix.mul_sub,
    Matrix.smul_mul, Matrix.mul_smul, Matrix.add_apply, Matrix.sub_apply, Matrix.smul_apply,
    smul_eq_mul]
  linear_combination (η ^ 2) * h0ij

/-- **Exact Finite Mini-Batch Expected Gram Imbalance (Zero Noise-Covariance Aspect Drift).** -/
theorem muon_minibatch_expected_gramImbalance_exact {ι : Type*} {m r n : ℕ}
    (s : Finset ι) (p : ι → ℝ) (hp : ∑ i ∈ s, p i = 1) (η : ℝ)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (P_B : ι → Matrix (Fin m) (Fin r) ℝ) (P_A : ι → Matrix (Fin r) (Fin n) ℝ)
    (hPB : ∀ i ∈ s, (P_B i)ᵀ * P_B i = 1) (hPA : ∀ i ∈ s, P_A i * (P_A i)ᵀ = 1) :
    ∑ i ∈ s, p i • gramImbalance (B - η • P_B i) (A - η • P_A i) =
      gramImbalance B A -
        η • (Bᵀ * weightedMean s p P_B + (weightedMean s p P_B)ᵀ * B -
          A * (weightedMean s p P_A)ᵀ - weightedMean s p P_A * Aᵀ) := by
  have hstep : ∀ i ∈ s,
      p i • gramImbalance (B - η • P_B i) (A - η • P_A i) =
        p i • gramImbalance B A -
          η • (p i • (Bᵀ * P_B i) + p i • ((P_B i)ᵀ * B) -
            p i • (A * (P_A i)ᵀ) - p i • (P_A i * Aᵀ)) := fun i hi => by
    rw [muon_gramImbalance_second_order_cancel η B (P_B i) A (P_A i) (hPB i hi) (hPA i hi),
      smul_sub, smul_comm (p i) η]
    congr 2; rw [smul_sub, smul_sub, smul_add]
  rw [Finset.sum_congr rfl hstep, Finset.sum_sub_distrib, ← Finset.sum_smul, hp, one_smul,
    ← Finset.smul_sum, Finset.sum_sub_distrib, Finset.sum_sub_distrib, Finset.sum_add_distrib,
    sum_smul_mul_left_aux, sum_smul_mul_right_aux, sum_smul_mul_left_aux, sum_smul_mul_right_aux,
    ← transpose_sum_smul_aux, ← transpose_sum_smul_aux]
  rfl

theorem muon_minibatch_zero_mean_preserves_gramImbalance {ι : Type*} {m r n : ℕ}
    (s : Finset ι) (p : ι → ℝ) (hp : ∑ i ∈ s, p i = 1) (η : ℝ)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (P_B : ι → Matrix (Fin m) (Fin r) ℝ) (P_A : ι → Matrix (Fin r) (Fin n) ℝ)
    (hPB : ∀ i ∈ s, (P_B i)ᵀ * P_B i = 1) (hPA : ∀ i ∈ s, P_A i * (P_A i)ᵀ = 1)
    (hmB : weightedMean s p P_B = 0) (hmA : weightedMean s p P_A = 0) :
    ∑ i ∈ s, p i • gramImbalance (B - η • P_B i) (A - η • P_A i) = gramImbalance B A := by
  rw [muon_minibatch_expected_gramImbalance_exact s p hp η B A P_B P_A hPB hPA, hmB, hmA]; simp

theorem muon_minibatch_zero_mean_preserves_balanced {ι : Type*} {m r n : ℕ}
    (s : Finset ι) (p : ι → ℝ) (hp : ∑ i ∈ s, p i = 1) (η : ℝ)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (P_B : ι → Matrix (Fin m) (Fin r) ℝ) (P_A : ι → Matrix (Fin r) (Fin n) ℝ)
    (hbal : gramImbalance B A = 0)
    (hPB : ∀ i ∈ s, (P_B i)ᵀ * P_B i = 1) (hPA : ∀ i ∈ s, P_A i * (P_A i)ᵀ = 1)
    (hmB : weightedMean s p P_B = 0) (hmA : weightedMean s p P_A = 0) :
    ∑ i ∈ s, p i • gramImbalance (B - η • P_B i) (A - η • P_A i) = 0 := by
  rw [muon_minibatch_zero_mean_preserves_gramImbalance s p hp η B A P_B P_A hPB hPA hmB hmA, hbal]

/-- **Honest Rank-Deficiency Boundary:** unmatched rank-deficient polar projections leave `-η²`. -/
theorem rank_deficient_polar_second_order_entry (η : ℝ) :
    let P_B : Matrix (Fin 2) (Fin 2) ℝ := Matrix.diagonal ![1, 0]
    let P_A : Matrix (Fin 2) (Fin 2) ℝ := 1
    gramImbalance ((0 : Matrix (Fin 2) (Fin 2) ℝ) - η • P_B)
      ((0 : Matrix (Fin 2) (Fin 2) ℝ) - η • P_A) 1 1 = -(η ^ 2) := by
  intro P_B P_A
  have hexp := muon_gramImbalance_general_exact η (0 : Matrix (Fin 2) (Fin 2) ℝ) P_B 0 P_A
  unfold muonLoRAStepB muonLoRAStepA at hexp
  rw [hexp]
  simp only [gramImbalance, P_B, P_A, Matrix.transpose_zero, Matrix.zero_mul, Matrix.mul_zero,
    sub_self, add_zero, smul_zero, zero_add, Matrix.diagonal_transpose,
    Matrix.diagonal_mul_diagonal, Matrix.transpose_one, Matrix.mul_one, Matrix.smul_apply,
    Matrix.sub_apply, Matrix.diagonal_apply_eq, Matrix.one_apply_eq, smul_eq_mul,
    Matrix.cons_val_one, Matrix.cons_val_zero]
  ring

theorem rank_deficient_polar_breaks_second_order_cancel {η : ℝ} (hη : η ≠ 0) :
    let P_B : Matrix (Fin 2) (Fin 2) ℝ := Matrix.diagonal ![1, 0]
    let P_A : Matrix (Fin 2) (Fin 2) ℝ := 1
    gramImbalance ((0 : Matrix (Fin 2) (Fin 2) ℝ) - η • P_B)
      ((0 : Matrix (Fin 2) (Fin 2) ℝ) - η • P_A) ≠ 0 := by
  intro P_B P_A h0
  have hval := rank_deficient_polar_second_order_entry η
  have h11 := congrFun (congrFun h0 1) 1
  rw [hval, Matrix.zero_apply] at h11
  exact hη (sq_eq_zero_iff.mp (neg_eq_zero.mp h11))

theorem aligned_factorGradB_eq_svd {m r n : ℕ}
    (U_B : Matrix (Fin m) (Fin r) ℝ) (R : Matrix (Fin r) (Fin r) ℝ)
    (V_A : Matrix (Fin n) (Fin r) ℝ) (σ_A σ_G : Fin r → ℝ)
    (hV : V_Aᵀ * V_A = 1) :
    svdMatrix U_B σ_G V_A * (svdMatrix R σ_A V_A)ᵀ =
      svdMatrix U_B (fun k => σ_G k * σ_A k) R := by
  unfold svdMatrix
  rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.diagonal_transpose]
  calc U_B * Matrix.diagonal σ_G * V_Aᵀ * (V_A * (Matrix.diagonal σ_A * Rᵀ))
      = U_B * Matrix.diagonal σ_G * (V_Aᵀ * V_A) * Matrix.diagonal σ_A * Rᵀ := by simp only [Matrix.mul_assoc]
    _ = U_B * (Matrix.diagonal σ_G * Matrix.diagonal σ_A) * Rᵀ := by rw [hV, Matrix.mul_one]; simp only [Matrix.mul_assoc]
    _ = U_B * Matrix.diagonal (fun k => σ_G k * σ_A k) * Rᵀ := by rw [Matrix.diagonal_mul_diagonal]

theorem aligned_factorGradA_eq_svd {m r n : ℕ}
    (U_B : Matrix (Fin m) (Fin r) ℝ) (R : Matrix (Fin r) (Fin r) ℝ)
    (V_A : Matrix (Fin n) (Fin r) ℝ) (σ_B σ_G : Fin r → ℝ)
    (hU : U_Bᵀ * U_B = 1) :
    (svdMatrix U_B σ_B R)ᵀ * svdMatrix U_B σ_G V_A =
      svdMatrix R (fun k => σ_B k * σ_G k) V_A := by
  unfold svdMatrix
  rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.diagonal_transpose]
  calc R * (Matrix.diagonal σ_B * U_Bᵀ) * (U_B * Matrix.diagonal σ_G * V_Aᵀ)
      = R * Matrix.diagonal σ_B * (U_Bᵀ * U_B) * Matrix.diagonal σ_G * V_Aᵀ := by simp only [Matrix.mul_assoc]
    _ = R * (Matrix.diagonal σ_B * Matrix.diagonal σ_G) * V_Aᵀ := by rw [hU, Matrix.mul_one]; simp only [Matrix.mul_assoc]
    _ = R * Matrix.diagonal (fun k => σ_B k * σ_G k) * V_Aᵀ := by rw [Matrix.diagonal_mul_diagonal]

theorem aligned_factorGradB_unique_polar_maximizer {m r n : ℕ}
    (U_B : Matrix (Fin m) (Fin r) ℝ) (R : Matrix (Fin r) (Fin r) ℝ)
    (V_A : Matrix (Fin n) (Fin r) ℝ) (σ_A σ_G : Fin r → ℝ)
    (hU : U_Bᵀ * U_B = 1) (hR : Rᵀ * R = 1) (hV : V_Aᵀ * V_A = 1)
    (hσA : ∀ k, 0 < σ_A k) (hσG : ∀ k, 0 < σ_G k)
    {Δ : Matrix (Fin m) (Fin r) ℝ} (hΔ : ‖matToCLM Δ‖ ≤ 1)
    (hmax : ((svdMatrix U_B σ_G V_A * (svdMatrix R σ_A V_A)ᵀ)ᵀ * Δ).trace =
      ∑ k : Fin r, σ_G k * σ_A k) :
    Δ = polarFactor U_B R := by
  rw [aligned_factorGradB_eq_svd U_B R V_A σ_A σ_G hV] at hmax
  exact muon_polar_steepest_descent_unique U_B R (fun k => σ_G k * σ_A k)
    hU hR (mul_eq_one_comm.mp hR) (fun k => mul_pos (hσG k) (hσA k)) hΔ hmax

theorem aligned_factorGradA_polar_attains_steepest_descent {m r n : ℕ}
    (U_B : Matrix (Fin m) (Fin r) ℝ) (R : Matrix (Fin r) (Fin r) ℝ)
    (V_A : Matrix (Fin n) (Fin r) ℝ) (σ_B σ_G : Fin r → ℝ)
    (hU : U_Bᵀ * U_B = 1) (hR : Rᵀ * R = 1) (hV : V_Aᵀ * V_A = 1)
    (hσB : ∀ k, 0 ≤ σ_B k) (hσG : ∀ k, 0 ≤ σ_G k) :
    (((svdMatrix U_B σ_B R)ᵀ * svdMatrix U_B σ_G V_A)ᵀ * polarFactor R V_A).trace =
      ∑ k : Fin r, σ_B k * σ_G k := by
  rw [aligned_factorGradA_eq_svd U_B R V_A σ_B σ_G hU]
  exact (muon_polar_steepest_descent R V_A (fun k => σ_B k * σ_G k) hR hV
    (fun k => mul_nonneg (hσB k) (hσG k))).2.1

theorem aligned_muonStepB_eq_svd {m r : ℕ} (η : ℝ)
    (U_B : Matrix (Fin m) (Fin r) ℝ) (R : Matrix (Fin r) (Fin r) ℝ) (σ_B : Fin r → ℝ) :
    svdMatrix U_B σ_B R - η • polarFactor U_B R =
      svdMatrix U_B (fun k => σ_B k - η) R := by
  unfold svdMatrix polarFactor
  have hdiag : Matrix.diagonal (fun k : Fin r => σ_B k - η) =
      Matrix.diagonal σ_B - η • (1 : Matrix (Fin r) (Fin r) ℝ) := by
    ext i j; by_cases hij : i = j
    · subst hij; simp
    · simp [hij]
  rw [hdiag, Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_smul, Matrix.smul_mul, Matrix.mul_one]

theorem aligned_muonStepA_eq_svd {r n : ℕ} (η : ℝ)
    (R : Matrix (Fin r) (Fin r) ℝ) (V_A : Matrix (Fin n) (Fin r) ℝ) (σ_A : Fin r → ℝ) :
    svdMatrix R σ_A V_A - η • polarFactor R V_A =
      svdMatrix R (fun k => σ_A k - η) V_A := by
  unfold svdMatrix polarFactor
  have hdiag : Matrix.diagonal (fun k : Fin r => σ_A k - η) =
      Matrix.diagonal σ_A - η • (1 : Matrix (Fin r) (Fin r) ℝ) := by
    ext i j; by_cases hij : i = j
    · subst hij; simp
    · simp [hij]
  rw [hdiag, Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_smul, Matrix.smul_mul, Matrix.mul_one]

theorem aligned_svd_gramImbalance_initial {m r n : ℕ}
    (U_B : Matrix (Fin m) (Fin r) ℝ) (R : Matrix (Fin r) (Fin r) ℝ)
    (V_A : Matrix (Fin n) (Fin r) ℝ) (σ_B σ_A : Fin r → ℝ)
    (hU : U_Bᵀ * U_B = 1) (hV : V_Aᵀ * V_A = 1) :
    gramImbalance (svdMatrix U_B σ_B R) (svdMatrix R σ_A V_A) =
      svdMatrix R (fun k => σ_B k ^ 2 - σ_A k ^ 2) R := by
  have hB : (svdMatrix U_B σ_B R)ᵀ * svdMatrix U_B σ_B R =
      svdMatrix R (fun k => σ_B k * σ_B k) R :=
    aligned_factorGradA_eq_svd U_B R R σ_B σ_B hU
  have hA : svdMatrix R σ_A V_A * (svdMatrix R σ_A V_A)ᵀ =
      svdMatrix R (fun k => σ_A k * σ_A k) R :=
    aligned_factorGradB_eq_svd R R V_A σ_A σ_A hV
  unfold gramImbalance
  rw [hB, hA]; unfold svdMatrix
  rw [← Matrix.sub_mul, ← Matrix.mul_sub]
  congr 2; ext i j
  by_cases hij : i = j
  · subst hij; simp [sq]
  · simp [hij]

/-- **Exact All-Orders Aligned SVD Evolution Identity:**
`I(B₁, A₁) = R diag((σ_B - σ_A)(σ_B + σ_A - 2 η)) Rᵀ`. -/
theorem aligned_svd_muon_gramImbalance_exact {m r n : ℕ} (η : ℝ)
    (U_B : Matrix (Fin m) (Fin r) ℝ) (R : Matrix (Fin r) (Fin r) ℝ)
    (V_A : Matrix (Fin n) (Fin r) ℝ) (σ_B σ_A : Fin r → ℝ)
    (hU : U_Bᵀ * U_B = 1) (hV : V_Aᵀ * V_A = 1) :
    gramImbalance (svdMatrix U_B σ_B R - η • polarFactor U_B R)
      (svdMatrix R σ_A V_A - η • polarFactor R V_A) =
      svdMatrix R (fun k => (σ_B k - σ_A k) * (σ_B k + σ_A k - 2 * η)) R := by
  rw [aligned_muonStepB_eq_svd, aligned_muonStepA_eq_svd,
    aligned_svd_gramImbalance_initial U_B R V_A _ _ hU hV]
  congr 1; funext k; ring

/-- **All-Step-Size Balanced Invariance:** `σ_B = σ_A` remains balanced for every `η ∈ ℝ`. -/
theorem aligned_svd_muon_balanced_invariant {m r n : ℕ} (η : ℝ)
    (U_B : Matrix (Fin m) (Fin r) ℝ) (R : Matrix (Fin r) (Fin r) ℝ)
    (V_A : Matrix (Fin n) (Fin r) ℝ) (σ : Fin r → ℝ)
    (hU : U_Bᵀ * U_B = 1) (hV : V_Aᵀ * V_A = 1) :
    gramImbalance (svdMatrix U_B σ R - η • polarFactor U_B R)
      (svdMatrix R σ V_A - η • polarFactor R V_A) = 0 := by
  rw [aligned_svd_muon_gramImbalance_exact η U_B R V_A σ σ hU hV]
  unfold svdMatrix
  have h0 : (fun k : Fin r => (σ k - σ k) * (σ k + σ k - 2 * η)) = fun _ => 0 := by funext k; ring
  rw [h0, Matrix.diagonal_zero, Matrix.mul_zero, Matrix.zero_mul]

theorem aligned_svd_muon_balanced_stays_lora_optimal {m r n : ℕ} (η : ℝ)
    (U_B : Matrix (Fin m) (Fin r) ℝ) (R : Matrix (Fin r) (Fin r) ℝ)
    (V_A : Matrix (Fin n) (Fin r) ℝ) (σ : Fin r → ℝ)
    (hU : U_Bᵀ * U_B = 1) (hV : V_Aᵀ * V_A = 1)
    (G : (Matrix (Fin r) (Fin r) ℝ)ˣ) :
    loraCost (svdMatrix U_B σ R - η • polarFactor U_B R)
      (svdMatrix R σ V_A - η • polarFactor R V_A) ≤
      loraCost ((svdMatrix U_B σ R - η • polarFactor U_B R) * G.val)
        (G.inv * (svdMatrix R σ V_A - η • polarFactor R V_A)) := by
  have hbal := (gramImbalance_eq_zero_iff _ _).mp (aligned_svd_muon_balanced_invariant η U_B R V_A σ hU hV)
  exact balanced_gram_global_min _ _ hbal G

theorem aligned_svd_muon_frobSq_exact {m r n : ℕ} (η : ℝ)
    (U_B : Matrix (Fin m) (Fin r) ℝ) (R : Matrix (Fin r) (Fin r) ℝ)
    (V_A : Matrix (Fin n) (Fin r) ℝ) (σ_B σ_A : Fin r → ℝ)
    (hU : U_Bᵀ * U_B = 1) (hR : Rᵀ * R = 1) (hV : V_Aᵀ * V_A = 1) :
    frobSq (gramImbalance (svdMatrix U_B σ_B R - η • polarFactor U_B R)
      (svdMatrix R σ_A V_A - η • polarFactor R V_A)) =
      ∑ k : Fin r, ((σ_B k - σ_A k) * (σ_B k + σ_A k - 2 * η)) ^ 2 := by
  rw [aligned_svd_muon_gramImbalance_exact η U_B R V_A σ_B σ_A hU hV]
  exact svdMatrix_frobSq R R _ hR hR

/-- **Exact All-Orders Frobenius Dissipation Identity (Zero Weight Decay `λ = 0`).** -/
theorem aligned_svd_muon_frobSq_dissipation_exact {m r n : ℕ} (η : ℝ)
    (U_B : Matrix (Fin m) (Fin r) ℝ) (R : Matrix (Fin r) (Fin r) ℝ)
    (V_A : Matrix (Fin n) (Fin r) ℝ) (σ_B σ_A : Fin r → ℝ)
    (hU : U_Bᵀ * U_B = 1) (hR : Rᵀ * R = 1) (hV : V_Aᵀ * V_A = 1) :
    frobSq (gramImbalance (svdMatrix U_B σ_B R) (svdMatrix R σ_A V_A)) -
      frobSq (gramImbalance (svdMatrix U_B σ_B R - η • polarFactor U_B R)
        (svdMatrix R σ_A V_A - η • polarFactor R V_A)) =
      ∑ k : Fin r, 4 * η * (σ_B k + σ_A k - η) * (σ_B k - σ_A k) ^ 2 := by
  rw [aligned_svd_gramImbalance_initial U_B R V_A σ_B σ_A hU hV, svdMatrix_frobSq R R _ hR hR,
    aligned_svd_muon_frobSq_exact η U_B R V_A σ_B σ_A hU hR hV, ← Finset.sum_sub_distrib]
  exact Finset.sum_congr rfl fun k _ => by ring

theorem aligned_svd_muon_frobSq_nonincreasing {m r n : ℕ} (η : ℝ)
    (U_B : Matrix (Fin m) (Fin r) ℝ) (R : Matrix (Fin r) (Fin r) ℝ)
    (V_A : Matrix (Fin n) (Fin r) ℝ) (σ_B σ_A : Fin r → ℝ)
    (hU : U_Bᵀ * U_B = 1) (hR : Rᵀ * R = 1) (hV : V_Aᵀ * V_A = 1)
    (hη0 : 0 ≤ η) (hη_le : ∀ k : Fin r, η ≤ σ_B k + σ_A k) :
    frobSq (gramImbalance (svdMatrix U_B σ_B R - η • polarFactor U_B R)
      (svdMatrix R σ_A V_A - η • polarFactor R V_A)) ≤
      frobSq (gramImbalance (svdMatrix U_B σ_B R) (svdMatrix R σ_A V_A)) := by
  have hdiss := aligned_svd_muon_frobSq_dissipation_exact η U_B R V_A σ_B σ_A hU hR hV
  have hnn : 0 ≤ ∑ k : Fin r, 4 * η * (σ_B k + σ_A k - η) * (σ_B k - σ_A k) ^ 2 :=
    Finset.sum_nonneg fun k _ => by have h1 : 0 ≤ σ_B k + σ_A k - η := sub_nonneg.mpr (hη_le k); positivity
  linarith

/-- **Strict Zero-Weight-Decay Self-Balancing Contraction** on `0 < η < min_k (σ_{B,k} + σ_{A,k})`. -/
theorem aligned_svd_muon_frobSq_strict_contraction {m r n : ℕ} (η : ℝ)
    (U_B : Matrix (Fin m) (Fin r) ℝ) (R : Matrix (Fin r) (Fin r) ℝ)
    (V_A : Matrix (Fin n) (Fin r) ℝ) (σ_B σ_A : Fin r → ℝ)
    (hU : U_Bᵀ * U_B = 1) (hR : Rᵀ * R = 1) (hV : V_Aᵀ * V_A = 1)
    (hη0 : 0 < η) (hη_lt : ∀ k : Fin r, η < σ_B k + σ_A k)
    (hunbal : ∃ k : Fin r, σ_B k ≠ σ_A k) :
    frobSq (gramImbalance (svdMatrix U_B σ_B R - η • polarFactor U_B R)
      (svdMatrix R σ_A V_A - η • polarFactor R V_A)) <
      frobSq (gramImbalance (svdMatrix U_B σ_B R) (svdMatrix R σ_A V_A)) := by
  have hdiss := aligned_svd_muon_frobSq_dissipation_exact η U_B R V_A σ_B σ_A hU hR hV
  obtain ⟨k0, hk0⟩ := hunbal
  have hpos : 0 < ∑ k : Fin r, 4 * η * (σ_B k + σ_A k - η) * (σ_B k - σ_A k) ^ 2 := by
    refine Finset.sum_pos' (fun k _ => ?_) ⟨k0, Finset.mem_univ k0, ?_⟩
    · have h1 : 0 ≤ σ_B k + σ_A k - η := sub_nonneg.mpr (hη_lt k).le; positivity
    · have h1 : 0 < σ_B k0 + σ_A k0 - η := sub_pos.mpr (hη_lt k0)
      have h2 : 0 < (σ_B k0 - σ_A k0) ^ 2 := sq_pos_of_ne_zero (sub_ne_zero.mpr hk0); positivity
  linarith

/-- **Sharp Step-Size Overshoot Boundary:** `η > max_k (σ_{B,k} + σ_{A,k})` strictly increases imbalance. -/
theorem aligned_svd_muon_frobSq_overshoot_strict_increase {m r n : ℕ} (η : ℝ)
    (U_B : Matrix (Fin m) (Fin r) ℝ) (R : Matrix (Fin r) (Fin r) ℝ)
    (V_A : Matrix (Fin n) (Fin r) ℝ) (σ_B σ_A : Fin r → ℝ)
    (hU : U_Bᵀ * U_B = 1) (hR : Rᵀ * R = 1) (hV : V_Aᵀ * V_A = 1)
    (hη0 : 0 < η) (hη_gt : ∀ k : Fin r, σ_B k + σ_A k < η)
    (hunbal : ∃ k : Fin r, σ_B k ≠ σ_A k) :
    frobSq (gramImbalance (svdMatrix U_B σ_B R) (svdMatrix R σ_A V_A)) <
      frobSq (gramImbalance (svdMatrix U_B σ_B R - η • polarFactor U_B R)
        (svdMatrix R σ_A V_A - η • polarFactor R V_A)) := by
  have hdiss := aligned_svd_muon_frobSq_dissipation_exact η U_B R V_A σ_B σ_A hU hR hV
  obtain ⟨k0, hk0⟩ := hunbal
  have hneg : ∑ k : Fin r, 4 * η * (σ_B k + σ_A k - η) * (σ_B k - σ_A k) ^ 2 < 0 := by
    have hpos : 0 < ∑ k : Fin r, 4 * η * (η - (σ_B k + σ_A k)) * (σ_B k - σ_A k) ^ 2 := by
      refine Finset.sum_pos' (fun k _ => ?_) ⟨k0, Finset.mem_univ k0, ?_⟩
      · have h1 : 0 ≤ η - (σ_B k + σ_A k) := sub_nonneg.mpr (hη_gt k).le; positivity
      · have h1 : 0 < η - (σ_B k0 + σ_A k0) := sub_pos.mpr (hη_gt k0)
        have h2 : 0 < (σ_B k0 - σ_A k0) ^ 2 := sq_pos_of_ne_zero (sub_ne_zero.mpr hk0); positivity
    have hneg_eq : ∑ k : Fin r, 4 * η * (σ_B k + σ_A k - η) * (σ_B k - σ_A k) ^ 2 =
        -(∑ k : Fin r, 4 * η * (η - (σ_B k + σ_A k)) * (σ_B k - σ_A k) ^ 2) := by
      rw [← Finset.sum_neg_distrib]; exact Finset.sum_congr rfl fun k _ => by ring
    linarith
  linarith

/-- **One-Step Exact Balance Attainment** at `σ_B k + σ_A k = 2 η`. -/
theorem aligned_svd_muon_one_step_exact_balance {m r n : ℕ} (η : ℝ)
    (U_B : Matrix (Fin m) (Fin r) ℝ) (R : Matrix (Fin r) (Fin r) ℝ)
    (V_A : Matrix (Fin n) (Fin r) ℝ) (σ_B σ_A : Fin r → ℝ)
    (hU : U_Bᵀ * U_B = 1) (hV : V_Aᵀ * V_A = 1)
    (hstep : ∀ k : Fin r, σ_B k + σ_A k = 2 * η) :
    gramImbalance (svdMatrix U_B σ_B R - η • polarFactor U_B R)
      (svdMatrix R σ_A V_A - η • polarFactor R V_A) = 0 := by
  rw [aligned_svd_muon_gramImbalance_exact η U_B R V_A σ_B σ_A hU hV]
  unfold svdMatrix
  have h0 : (fun k : Fin r => (σ_B k - σ_A k) * (σ_B k + σ_A k - 2 * η)) = fun _ => 0 := by
    funext k; rw [hstep k]; ring
  rw [h0, Matrix.diagonal_zero, Matrix.mul_zero, Matrix.zero_mul]

theorem aligned_svd_muon_one_step_attains_lora_optimal {m r n : ℕ} (η : ℝ)
    (U_B : Matrix (Fin m) (Fin r) ℝ) (R : Matrix (Fin r) (Fin r) ℝ)
    (V_A : Matrix (Fin n) (Fin r) ℝ) (σ_B σ_A : Fin r → ℝ)
    (hU : U_Bᵀ * U_B = 1) (hV : V_Aᵀ * V_A = 1)
    (hstep : ∀ k : Fin r, σ_B k + σ_A k = 2 * η)
    (G : (Matrix (Fin r) (Fin r) ℝ)ˣ) :
    loraCost (svdMatrix U_B σ_B R - η • polarFactor U_B R)
      (svdMatrix R σ_A V_A - η • polarFactor R V_A) ≤
      loraCost ((svdMatrix U_B σ_B R - η • polarFactor U_B R) * G.val)
        (G.inv * (svdMatrix R σ_A V_A - η • polarFactor R V_A)) := by
  have hbal := (gramImbalance_eq_zero_iff _ _).mp
    (aligned_svd_muon_one_step_exact_balance η U_B R V_A σ_B σ_A hU hV hstep)
  exact balanced_gram_global_min _ _ hbal G

/-! ### Concrete `4 : 1` FFN Witness Contrasting Muon vs. Euclidean SGD -/

def ffn4to1BalancedB : Matrix (Fin 4) (Fin 1) ℝ := Matrix.of fun _ _ => (1 / 2 : ℝ)
def ffn4to1BalancedA : Matrix (Fin 1) (Fin 1) ℝ := 1
def ffn4to1BatchProb : (Fin 4 × Bool) → ℝ := fun _ => (1 / 8 : ℝ)
def ffn4to1NoiseBatch : (Fin 4 × Bool) → Matrix (Fin 4) (Fin 1) ℝ :=
  fun kb => Matrix.of fun i _ => if i = kb.1 then (if kb.2 then 2 else -2) else 0
def ffn4to1PolarB : (Fin 4 × Bool) → Matrix (Fin 4) (Fin 1) ℝ :=
  fun kb => Matrix.of fun i _ => if i = kb.1 then (if kb.2 then 1 else -1) else 0
def ffn4to1PolarA : (Fin 4 × Bool) → Matrix (Fin 1) (Fin 1) ℝ :=
  fun kb => Matrix.of fun _ _ => if kb.2 then 1 else -1

private theorem ffn4to1_prob_sum : ∑ k : Fin 4 × Bool, ffn4to1BatchProb k = 1 := by
  simp [ffn4to1BatchProb]

theorem ffn4to1_initial_balanced : gramImbalance ffn4to1BalancedB ffn4to1BalancedA = 0 := by
  ext i j; fin_cases i; fin_cases j
  simp [gramImbalance, ffn4to1BalancedB, ffn4to1BalancedA, Matrix.mul_apply]; norm_num

theorem ffn4to1_noiseBatch_mean_zero :
    weightedMean Finset.univ ffn4to1BatchProb ffn4to1NoiseBatch = 0 := by
  ext i j; fin_cases i <;> fin_cases j <;>
    simp [weightedMean, ffn4to1BatchProb, ffn4to1NoiseBatch, Fintype.sum_prod_type, Matrix.sum_apply]

theorem ffn4to1_noiseBatch_rightCov :
    rightNoiseCov Finset.univ ffn4to1BatchProb ffn4to1NoiseBatch =
      ((4 : ℝ) * 1) • (1 : Matrix (Fin 1) (Fin 1) ℝ) := by
  ext i j; fin_cases i; fin_cases j
  rw [rightNoiseCov, ffn4to1_noiseBatch_mean_zero]
  simp [ffn4to1BatchProb, ffn4to1NoiseBatch, Fintype.sum_prod_type, Matrix.sum_apply, Matrix.mul_apply]; norm_num

theorem ffn4to1_noiseBatch_leftCov :
    leftNoiseCov Finset.univ ffn4to1BatchProb ffn4to1NoiseBatch =
      ((1 : ℝ) * 1) • (1 : Matrix (Fin 4) (Fin 4) ℝ) := by
  ext i j; rw [leftNoiseCov, ffn4to1_noiseBatch_mean_zero]
  fin_cases i <;> fin_cases j <;>
    (simp [ffn4to1BatchProb, ffn4to1NoiseBatch, Fintype.sum_prod_type, Matrix.sum_apply, Matrix.mul_apply]; try norm_num)

theorem ffn4to1_polarB_matches_factorGrad (kb : Fin 4 × Bool) :
    ffn4to1NoiseBatch kb * ffn4to1BalancedAᵀ = (2 : ℝ) • ffn4to1PolarB kb := by
  ext i j; fin_cases j; rcases kb with ⟨k, b⟩
  cases b <;> by_cases hik : i = k <;> simp [ffn4to1NoiseBatch, ffn4to1BalancedA, ffn4to1PolarB, hik]

theorem ffn4to1_polarA_matches_factorGrad (kb : Fin 4 × Bool) :
    ffn4to1BalancedBᵀ * ffn4to1NoiseBatch kb = ffn4to1PolarA kb := by
  ext i j; fin_cases i; fin_cases j; rcases kb with ⟨k, b⟩
  fin_cases k <;> cases b <;> simp [ffn4to1BalancedB, ffn4to1NoiseBatch, ffn4to1PolarA, Matrix.mul_apply]

theorem ffn4to1_sgd_expected_imbalance (η lam : ℝ) :
    ∑ k : Fin 4 × Bool,
      ffn4to1BatchProb k •
        gramImbalance (gdWeightDecayStepB η lam (ffn4to1NoiseBatch k) ffn4to1BalancedB ffn4to1BalancedA)
          (gdWeightDecayStepA η lam (ffn4to1NoiseBatch k) ffn4to1BalancedB ffn4to1BalancedA) =
      (3 * η ^ 2) • (1 : Matrix (Fin 1) (Fin 1) ℝ) := by
  have hsgd := (sgd_rectangular_aspect_ratio_breaking Finset.univ ffn4to1BatchProb
    ffn4to1_prob_sum ffn4to1NoiseBatch η lam 1 ffn4to1BalancedB ffn4to1BalancedA
    ffn4to1_noiseBatch_mean_zero ffn4to1_initial_balanced
    (by simpa using ffn4to1_noiseBatch_rightCov)
    (by simpa using ffn4to1_noiseBatch_leftCov)).2.1
  have hBtB : ffn4to1BalancedBᵀ * ffn4to1BalancedB = (1 : Matrix (Fin 1) (Fin 1) ℝ) := by
    ext i j; fin_cases i; fin_cases j; simp [ffn4to1BalancedB, Matrix.mul_apply]; norm_num
  rw [hsgd, hBtB]; congr 1; ring

theorem ffn4to1_sgd_breaks_balance {η lam : ℝ} (hη : η ≠ 0) :
    ∑ k : Fin 4 × Bool,
      ffn4to1BatchProb k •
        gramImbalance (gdWeightDecayStepB η lam (ffn4to1NoiseBatch k) ffn4to1BalancedB ffn4to1BalancedA)
          (gdWeightDecayStepA η lam (ffn4to1NoiseBatch k) ffn4to1BalancedB ffn4to1BalancedA) ≠ 0 := by
  rw [ffn4to1_sgd_expected_imbalance η lam]
  intro h0
  have h00 := congrFun (congrFun h0 0) 0
  simp only [Matrix.smul_apply, Matrix.one_apply_eq, Matrix.zero_apply, smul_eq_mul, mul_one] at h00
  exact hη (sq_eq_zero_iff.mp (by linarith))

theorem ffn4to1_muon_expected_imbalance_zero (η : ℝ) :
    ∑ k : Fin 4 × Bool,
      ffn4to1BatchProb k •
        gramImbalance (ffn4to1BalancedB - η • ffn4to1PolarB k)
          (ffn4to1BalancedA - η • ffn4to1PolarA k) = 0 := by
  have hPB : ∀ k ∈ (Finset.univ : Finset (Fin 4 × Bool)),
      (ffn4to1PolarB k)ᵀ * ffn4to1PolarB k = 1 := by
    intro kb _; rcases kb with ⟨k, b⟩; ext i j; fin_cases i; fin_cases j
    fin_cases k <;> cases b <;> simp [ffn4to1PolarB, Matrix.mul_apply]
  have hPA : ∀ k ∈ (Finset.univ : Finset (Fin 4 × Bool)),
      ffn4to1PolarA k * (ffn4to1PolarA k)ᵀ = 1 := by
    intro kb _; rcases kb with ⟨k, b⟩; ext i j; fin_cases i; fin_cases j
    cases b <;> simp [ffn4to1PolarA, Matrix.mul_apply]
  have hmB : weightedMean Finset.univ ffn4to1BatchProb ffn4to1PolarB = 0 := by
    ext i j; fin_cases i <;> fin_cases j <;>
      simp [weightedMean, ffn4to1BatchProb, ffn4to1PolarB, Fintype.sum_prod_type, Matrix.sum_apply]
  have hmA : weightedMean Finset.univ ffn4to1BatchProb ffn4to1PolarA = 0 := by
    ext i j; fin_cases i; fin_cases j
    simp [weightedMean, ffn4to1BatchProb, ffn4to1PolarA, Fintype.sum_prod_type]
  exact muon_minibatch_zero_mean_preserves_balanced Finset.univ ffn4to1BatchProb
    ffn4to1_prob_sum η ffn4to1BalancedB ffn4to1BalancedA ffn4to1PolarB ffn4to1PolarA
    ffn4to1_initial_balanced hPB hPA hmB hmA

def ffn4to1EqB : Matrix (Fin 4) (Fin 1) ℝ := Matrix.of fun i _ => if i = 0 then 2 else 0
def ffn4to1EqU : Matrix (Fin 4) (Fin 1) ℝ := Matrix.of fun i _ => if i = 0 then 1 else 0

theorem ffn4to1Eq_is_sgd_equilibrium :
    (1 : ℝ) • (ffn4to1EqBᵀ * ffn4to1EqB) =
      (4 : ℝ) • ((1 : Matrix (Fin 1) (Fin 1) ℝ) * (1 : Matrix (Fin 1) (Fin 1) ℝ)ᵀ) := by
  ext i j; fin_cases i; fin_cases j; simp [ffn4to1EqB, Matrix.mul_apply]; norm_num

theorem ffn4to1Eq_sgd_pays_quarter_overhead :
    let s := (Real.sqrt 2)⁻¹
    loraCost ffn4to1EqB (1 : Matrix (Fin 1) (Fin 1) ℝ) -
        loraCost (s • ffn4to1EqB) (s⁻¹ • (1 : Matrix (Fin 1) (Fin 1) ℝ)) =
      aspectOverhead 4 * loraCost (s • ffn4to1EqB) (s⁻¹ • (1 : Matrix (Fin 1) (Fin 1) ℝ)) := by
  intro s
  have hq := (ffn_4to1_exact_quarter_overhead (m := 4) (r := 1) (n := 1) (by norm_num) (by norm_num)
    ffn4to1EqB (1 : Matrix (Fin 1) (Fin 1) ℝ) (by simpa using ffn4to1Eq_is_sgd_equilibrium)).2.2.2
  rw [aspectOverhead_four]; exact hq

private theorem ffn4to1EqU_semiOrth : ffn4to1EqUᵀ * ffn4to1EqU = 1 := by
  ext i j; fin_cases i; fin_cases j; simp [ffn4to1EqU, Matrix.mul_apply]

private theorem ffn4to1EqB_eq_svd :
    ffn4to1EqB = svdMatrix ffn4to1EqU (fun _ => (2 : ℝ)) (1 : Matrix (Fin 1) (Fin 1) ℝ) := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [ffn4to1EqB, ffn4to1EqU, svdMatrix, Matrix.mul_apply]

private theorem ffn4to1EqA_eq_svd :
    (1 : Matrix (Fin 1) (Fin 1) ℝ) =
      svdMatrix (1 : Matrix (Fin 1) (Fin 1) ℝ) (fun _ => (1 : ℝ)) (1 : Matrix (Fin 1) (Fin 1) ℝ) := by
  ext i j; fin_cases i; fin_cases j; simp [svdMatrix, Matrix.mul_apply]

theorem ffn4to1Eq_muon_one_step_balances :
    gramImbalance (ffn4to1EqB - (3 / 2 : ℝ) • ffn4to1EqU)
      ((1 : Matrix (Fin 1) (Fin 1) ℝ) - (3 / 2 : ℝ) • (1 : Matrix (Fin 1) (Fin 1) ℝ)) = 0 := by
  have h1 : (1 : Matrix (Fin 1) (Fin 1) ℝ)ᵀ * 1 = 1 := by rw [Matrix.transpose_one, Matrix.one_mul]
  have h := aligned_svd_muon_one_step_exact_balance (3 / 2 : ℝ) ffn4to1EqU 1 1
    (fun _ => 2) (fun _ => 1) ffn4to1EqU_semiOrth h1 (fun _ => by norm_num)
  rwa [← ffn4to1EqB_eq_svd, ← ffn4to1EqA_eq_svd, polarFactor, polarFactor, Matrix.transpose_one,
    Matrix.mul_one, Matrix.one_mul] at h

theorem ffn4to1Eq_muon_strict_contraction_open {η : ℝ} (hη0 : 0 < η) (hη3 : η < 3) :
    frobSq (gramImbalance (ffn4to1EqB - η • ffn4to1EqU)
      ((1 : Matrix (Fin 1) (Fin 1) ℝ) - η • (1 : Matrix (Fin 1) (Fin 1) ℝ))) <
      frobSq (gramImbalance ffn4to1EqB (1 : Matrix (Fin 1) (Fin 1) ℝ)) := by
  have h1 : (1 : Matrix (Fin 1) (Fin 1) ℝ)ᵀ * 1 = 1 := by rw [Matrix.transpose_one, Matrix.one_mul]
  have h := aligned_svd_muon_frobSq_strict_contraction η ffn4to1EqU 1 1
    (fun _ => 2) (fun _ => 1) ffn4to1EqU_semiOrth h1 h1 hη0
    (fun _ => by linarith) ⟨0, by norm_num⟩
  rwa [← ffn4to1EqB_eq_svd, ← ffn4to1EqA_eq_svd, polarFactor, polarFactor, Matrix.transpose_one,
    Matrix.mul_one, Matrix.one_mul] at h

end MuonLoRABalancing

/-! ## Section 5: Mirror Descent, Natural Gradient & Entropic RLHF Geometry -/

section MirrorDescentAndNaturalGradient

/-- Abstract Bregman divergence on any real inner-product space `E`. -/
def bregmanDiv {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (φ : E → ℝ) (gradφ : E → E) (u p : E) : ℝ :=
  φ u - φ p - inner ℝ (gradφ p) (u - p)

/-- **Exact Bregman Three-Point Identity (Hilbert Space):**
`D_φ(u, p) - D_φ(u, q) - D_φ(q, p) = ⟨∇φ(q) - ∇φ(p), u - q⟩`. -/
theorem bregman_three_point_identity {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (φ : E → ℝ) (gradφ : E → E) (u p q : E) :
    bregmanDiv φ gradφ u p - bregmanDiv φ gradφ u q - bregmanDiv φ gradφ q p =
      inner ℝ (gradφ q - gradφ p) (u - q) := by
  unfold bregmanDiv
  have h1 : inner ℝ (gradφ p) (u - p) =
      inner ℝ (gradφ p) (u - q) + inner ℝ (gradφ p) (q - p) := by
    rw [← inner_add_right]; congr 1; abel
  rw [h1, inner_sub_left]; ring

/-- Coordinatewise Bregman divergence on finite simplex space `ι → ℝ`. -/
def bregmanDivFin {ι : Type*} [Fintype ι]
    (φ : (ι → ℝ) → ℝ) (gradφ : (ι → ℝ) → (ι → ℝ)) (u p : ι → ℝ) : ℝ :=
  φ u - φ p - ∑ i : ι, gradφ p i * (u i - p i)

theorem bregmanFin_three_point_identity {ι : Type*} [Fintype ι]
    (φ : (ι → ℝ) → ℝ) (gradφ : (ι → ℝ) → (ι → ℝ)) (u p q : ι → ℝ) :
    bregmanDivFin φ gradφ u p - bregmanDivFin φ gradφ u q - bregmanDivFin φ gradφ q p =
      ∑ i : ι, (gradφ q i - gradφ p i) * (u i - q i) := by
  unfold bregmanDivFin
  have hsum : (∑ i : ι, (gradφ q i - gradφ p i) * (u i - q i)) +
        (∑ i : ι, gradφ p i * (u i - p i)) =
        (∑ i : ι, gradφ q i * (u i - q i)) + (∑ i : ι, gradφ p i * (q i - p i)) := by
    rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  linarith

/-- Negative Shannon entropy mirror map `φ(p) = ∑_i p_i log p_i = -H(p)`. -/
def negEntropy {ι : Type*} [Fintype ι] (p : ι → ℝ) : ℝ :=
  ∑ i : ι, p i * Real.log (p i)

/-- Gradient of negative Shannon entropy `(∇φ(p))_i = log p_i + 1`. -/
def negEntropyGrad {ι : Type*} (p : ι → ℝ) (i : ι) : ℝ :=
  Real.log (p i) + 1

theorem negEntropy_eq_neg_shannonEntropy {ι : Type*} [Fintype ι] (p : ι → ℝ) :
    negEntropy p = -shannonEntropy p := by
  unfold negEntropy shannonEntropy; ring

/-- **Exact Negative-Entropy Bregman = KL Divergence Identity.** -/
theorem bregmanDivFin_negEntropy_eq_klDiv {ι : Type*} [Fintype ι]
    {u p : ι → ℝ} (hu : IsProbVec u) (hp : IsStrictProbVec p) :
    bregmanDivFin negEntropy negEntropyGrad u p = klDiv u p := by
  unfold bregmanDivFin negEntropy negEntropyGrad klDiv
  have hterm : ∀ i : ι,
      u i * Real.log (u i) - p i * Real.log (p i) - (Real.log (p i) + 1) * (u i - p i) =
        u i * Real.log (u i / p i) - (u i - p i) := fun i => by
    rcases eq_or_lt_of_le (hu.1 i) with hu0 | hupos
    · rw [← hu0]; simp; ring
    · rw [Real.log_div hupos.ne' (hp.1 i).ne']; ring
  have hsum : (∑ i : ι, u i * Real.log (u i)) - (∑ i : ι, p i * Real.log (p i)) -
        (∑ i : ι, (Real.log (p i) + 1) * (u i - p i)) =
        ∑ i : ι, (u i * Real.log (u i / p i) - (u i - p i)) := by
    rw [← Finset.sum_sub_distrib, ← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun i _ => hterm i
  rw [hsum, Finset.sum_sub_distrib, Finset.sum_sub_distrib, hu.2, hp.2, sub_self, sub_zero]

/-- **Exact KL Divergence Three-Point Identity.** -/
theorem klDiv_three_point_identity {ι : Type*} [Fintype ι]
    {u p q : ι → ℝ} (hu : IsProbVec u) (hp : IsStrictProbVec p) (hq : IsStrictProbVec q) :
    klDiv u p - klDiv u q - klDiv q p =
      ∑ i : ι, (Real.log (q i) - Real.log (p i)) * (u i - q i) := by
  rw [← bregmanDivFin_negEntropy_eq_klDiv hu hp,
    ← bregmanDivFin_negEntropy_eq_klDiv hu hq,
    ← bregmanDivFin_negEntropy_eq_klDiv hq.toProbVec hp,
    bregmanFin_three_point_identity]
  exact Finset.sum_congr rfl fun i _ => by unfold negEntropyGrad; ring

variable {ι : Type*} [Fintype ι]

/-- Entropic mirror descent / Multiplicative Weights (Hedge) update `p⁺_i ∝ p_i exp(-η g_i)`. -/
def mirrorDescentStep (p : ι → ℝ) (η : ℝ) (g : ι → ℝ) : ι → ℝ :=
  tiltedSoftmax p (-η) g

theorem mirrorDescentStep_eq_rlhf_tiltedSoftmax (p : ι → ℝ) (η : ℝ) (g : ι → ℝ) :
    mirrorDescentStep p η g = tiltedSoftmax p η (fun i => -g i) := by
  funext i
  unfold mirrorDescentStep tiltedSoftmax tiltedPartition
  have h1 : (-η) * g i = η * (-g i) := by ring
  have h2 : (∑ j : ι, p j * Real.exp ((-η) * g j)) = ∑ j : ι, p j * Real.exp (η * (-g j)) :=
    Finset.sum_congr rfl fun j _ => by congr 2; ring
  rw [h1, h2]

theorem mirrorDescentStep_isStrictProbVec [Nonempty ι] {p : ι → ℝ} (hp : IsStrictProbVec p)
    (η : ℝ) (g : ι → ℝ) : IsStrictProbVec (mirrorDescentStep p η g) :=
  tiltedSoftmax_isStrictProbVec hp.1 (-η) g

/-- **Exact KL-Proximal Mirror Descent Variational Identity.** -/
theorem mirrorDescent_proximal_identity [Nonempty ι] {u p : ι → ℝ} (hu : IsProbVec u)
    (hp : IsStrictProbVec p) (g : ι → ℝ) {η : ℝ} (hη : 0 < η) :
    (∑ i : ι, u i * g i) + η⁻¹ * klDiv u p =
      -tiltedFreeEnergy p η (fun i => -g i) + η⁻¹ * klDiv u (mirrorDescentStep p η g) := by
  have hid := rlhf_kl_variational_identity hu hp.1 (fun i => -g i) hη
  rw [← mirrorDescentStep_eq_rlhf_tiltedSoftmax] at hid
  have hneg : ∑ i : ι, u i * (-g i) = -(∑ i : ι, u i * g i) := by
    rw [← Finset.sum_neg_distrib]; exact Finset.sum_congr rfl fun i _ => by ring
  rw [hneg] at hid; linarith

/-- **Entropic Mirror Descent = Unique KL-Proximal Minimizer = 1-Step Tilted RLHF.** -/
theorem mirrorDescent_unique_proximal_minimizer [Nonempty ι] {u p : ι → ℝ} (hu : IsProbVec u)
    (hp : IsStrictProbVec p) (g : ι → ℝ) {η : ℝ} (hη : 0 < η) :
    (∑ i : ι, mirrorDescentStep p η g i * g i) + η⁻¹ * klDiv (mirrorDescentStep p η g) p ≤
        (∑ i : ι, u i * g i) + η⁻¹ * klDiv u p ∧
      ((∑ i : ι, mirrorDescentStep p η g i * g i) + η⁻¹ * klDiv (mirrorDescentStep p η g) p =
          (∑ i : ι, u i * g i) + η⁻¹ * klDiv u p ↔ u = mirrorDescentStep p η g) := by
  have hq : IsStrictProbVec (mirrorDescentStep p η g) := mirrorDescentStep_isStrictProbVec hp η g
  have hu_id := mirrorDescent_proximal_identity hu hp g hη
  have hq_id := mirrorDescent_proximal_identity hq.toProbVec hp g hη
  rw [klDiv_self, mul_zero, add_zero] at hq_id
  have hkl_nn : 0 ≤ klDiv u (mirrorDescentStep p η g) := klDiv_nonneg hu hq
  have hηinv : 0 < η⁻¹ := inv_pos.mpr hη
  refine ⟨by nlinarith, ⟨fun heq => (klDiv_eq_zero_iff hu hq).mp (by nlinarith), fun hu_eq => by subst hu_eq; rfl⟩⟩

/-- **Exact Mirror-Descent Step Three-Point Identity.** -/
theorem mirrorDescent_step_three_point_exact [Nonempty ι] {u p : ι → ℝ} (hu : IsProbVec u)
    (hp : IsStrictProbVec p) (g : ι → ℝ) {η : ℝ} (hη : 0 < η) :
    let q := mirrorDescentStep p η g
    ∑ i : ι, (q i - u i) * g i = η⁻¹ * (klDiv u p - klDiv u q - klDiv q p) := by
  intro q
  have hq : IsStrictProbVec q := mirrorDescentStep_isStrictProbVec hp η g
  have h3 := klDiv_three_point_identity hu hp hq
  have hZ : 0 < tiltedPartition p (-η) g := tiltedPartition_pos hp.1 (-η) g
  have hlog : ∀ i : ι, Real.log (q i) - Real.log (p i) =
      (-η) * g i - Real.log (tiltedPartition p (-η) g) := fun i => by
    change Real.log (p i * Real.exp ((-η) * g i) / tiltedPartition p (-η) g) - Real.log (p i) = _
    rw [Real.log_div (mul_pos (hp.1 i) (Real.exp_pos _)).ne' hZ.ne',
      Real.log_mul (hp.1 i).ne' (Real.exp_pos _).ne', Real.log_exp]; ring
  have hsum : ∑ i : ι, (Real.log (q i) - Real.log (p i)) * (u i - q i) =
      η * ∑ i : ι, (q i - u i) * g i := by
    have h1 : ∑ i : ι, (Real.log (q i) - Real.log (p i)) * (u i - q i) =
        (∑ i : ι, η * ((q i - u i) * g i)) -
          Real.log (tiltedPartition p (-η) g) * ∑ i : ι, (u i - q i) := by
      rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
      exact Finset.sum_congr rfl fun i _ => by rw [hlog i]; ring
    have hzero : ∑ i : ι, (u i - q i) = 0 := by rw [Finset.sum_sub_distrib, hu.2, hq.2, sub_self]
    rw [h1, hzero, mul_zero, sub_zero, ← Finset.mul_sum]
  rw [h3, hsum, ← mul_assoc, inv_mul_cancel₀ hη.ne', one_mul]

/-- Categorical softmax directional score function `s_{p, v}(i) = v_i - E_p[v]`. -/
def softmaxScore (p v : ι → ℝ) (i : ι) : ℝ :=
  v i - probMean p v

/-- Softmax Fisher information bilinear form `I_p(u, v) = E_p[s_{p, u} · s_{p, v}]`. -/
def fisherBilinear (p u v : ι → ℝ) : ℝ :=
  ∑ i : ι, p i * softmaxScore p u i * softmaxScore p v i

/-- Softmax Fisher information quadratic form `vᵀ F(p) v = E_p[s_{p, v}²]`. -/
def fisherQuadForm (p v : ι → ℝ) : ℝ :=
  ∑ i : ι, p i * (softmaxScore p v i) ^ 2

/-- **Exact Categorical Softmax Log-Likelihood Directional Derivative.** -/
theorem hasDerivAt_log_softmax_path [Nonempty ι] (z v : ι → ℝ) (i : ι) :
    HasDerivAt (fun t : ℝ => Real.log (softmax 1 (fun j => z j + t * v j) i))
      (softmaxScore (softmax 1 z) v i) 0 := by
  have hfun : (fun t : ℝ => Real.log (softmax 1 (fun j => z j + t * v j) i)) =
      fun t : ℝ => (z i + t * v i) - Real.log (∑ j : ι, Real.exp (z j + t * v j)) := by
    funext t
    unfold softmax
    have hZ : 0 < ∑ j : ι, Real.exp (1 * (z j + t * v j)) :=
      Finset.sum_pos (fun j _ => Real.exp_pos _) Finset.univ_nonempty
    rw [Real.log_div (Real.exp_pos _).ne' hZ.ne', Real.log_exp]
    simp only [one_mul]
  rw [hfun]
  have hlin : ∀ j : ι, HasDerivAt (fun t : ℝ => z j + t * v j) (v j) 0 := fun j => by
    have h1 : HasDerivAt (fun t : ℝ => t * v j) (1 * v j) 0 := (hasDerivAt_id 0).mul_const (v j)
    simpa only [one_mul] using h1.const_add (z j)
  have hexp : ∀ j : ι, HasDerivAt (fun t : ℝ => Real.exp (z j + t * v j)) (Real.exp (z j) * v j) 0 :=
    fun j => by simpa only [zero_mul, add_zero] using (hlin j).exp
  have hsum : HasDerivAt (fun t : ℝ => ∑ j : ι, Real.exp (z j + t * v j))
      (∑ j : ι, Real.exp (z j) * v j) 0 := HasDerivAt.fun_sum fun j _ => hexp j
  have hZpos : 0 < ∑ j : ι, Real.exp (z j) := Finset.sum_pos (fun j _ => Real.exp_pos _) Finset.univ_nonempty
  have hlog : HasDerivAt (fun t : ℝ => Real.log (∑ j : ι, Real.exp (z j + t * v j)))
      ((∑ j : ι, Real.exp (z j) * v j) / (∑ j : ι, Real.exp (z j))) 0 := by
    simpa only [zero_mul, add_zero] using hsum.log (by simpa only [zero_mul, add_zero] using hZpos.ne')
  have hmean : (∑ j : ι, Real.exp (z j) * v j) / (∑ j : ι, Real.exp (z j)) =
      probMean (softmax 1 z) v := by
    unfold probMean softmax; rw [Finset.sum_div]
    exact Finset.sum_congr rfl fun j _ => by simp only [one_mul]; ring
  rw [hmean] at hlog
  exact (hlin i).sub hlog

private theorem centered_probMean {p : ι → ℝ} (v : ι → ℝ) (hsum : ∑ i : ι, p i = 1) :
    ∑ i : ι, p i * (v i - probMean p v) = 0 := by
  have h : ∑ i : ι, p i * (v i - probMean p v) = (∑ i : ι, p i * v i) - (∑ i : ι, p i) * probMean p v := by
    rw [Finset.sum_mul, ← Finset.sum_sub_distrib]; exact Finset.sum_congr rfl fun _ _ => by ring
  rw [h, hsum, one_mul]; exact sub_self _

/-- **Exact Softmax Fisher Bilinear Form = Softmax Jacobian = Covariance.** -/
theorem fisherBilinear_eq_softmaxJacobian {p : ι → ℝ} (hsum : ∑ i : ι, p i = 1) (u v : ι → ℝ) :
    fisherBilinear p u v = ∑ i : ι, u i * softmaxJacobian p v i ∧
      fisherBilinear p u v = probCov p u v := by
  have hcov : fisherBilinear p u v = probCov p u v := rfl
  refine ⟨?_, hcov⟩
  rw [hcov]
  have hsub : (∑ i, u i * softmaxJacobian p v i) - probCov p u v =
      probMean p u * ∑ i, p i * (v i - probMean p v) := by
    unfold probCov; rw [← Finset.sum_sub_distrib, Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ => by change u i * (p i * (v i - probMean p v)) - _ = _; ring
  rw [centered_probMean v hsum, mul_zero] at hsub; linarith

/-- **Exact Softmax Fisher Quadratic Form = Covariance Jacobian Quadratic Form = Variance.** -/
theorem fisherQuadForm_eq_softmaxJacobian_quad {p : ι → ℝ} (hsum : ∑ i : ι, p i = 1) (v : ι → ℝ) :
    fisherQuadForm p v = ∑ i : ι, v i * softmaxJacobian p v i ∧
      fisherQuadForm p v = probVar p v := by
  have hvar : fisherQuadForm p v = probVar p v := rfl
  have hself : probCov p v v = probVar p v :=
    Finset.sum_congr rfl fun _ _ => by ring
  exact ⟨hvar.trans (hself ▸ (fisherBilinear_eq_softmaxJacobian hsum v v).1), hvar⟩

theorem fisherQuadForm_psd {p : ι → ℝ} (hp : IsProbVec p) (v : ι → ℝ) :
    0 ≤ fisherQuadForm p v :=
  Finset.sum_nonneg fun i _ => mul_nonneg (hp.1 i) (sq_nonneg _)

/-- **Popoviciu Fisher Ceiling:** for `m ≤ v_i ≤ M`, `vᵀ F(p) v ≤ (1 / 4) (M - m)²`. -/
theorem fisherQuadForm_popoviciu_le {p : ι → ℝ} (hp : IsProbVec p) (v : ι → ℝ) {m M : ℝ}
    (hlo : ∀ i, m ≤ v i) (hhi : ∀ i, v i ≤ M) :
    fisherQuadForm p v ≤ (1 / 4 : ℝ) * (M - m) ^ 2 := by
  let c : ℝ := (M + m) / 2
  have hshift : fisherQuadForm p v = (∑ i, p i * (v i - c) ^ 2) - (probMean p v - c) ^ 2 := by
    unfold fisherQuadForm softmaxScore
    have hexp : ∑ i, p i * (v i - c) ^ 2 =
        (∑ i, p i * (v i - probMean p v) ^ 2) +
          2 * (probMean p v - c) * (∑ i, p i * (v i - probMean p v)) +
          (probMean p v - c) ^ 2 * (∑ i, p i) := by
      rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
      exact Finset.sum_congr rfl fun _ _ => by ring
    rw [hexp, centered_probMean v hp.2, hp.2]; ring
  rw [hshift]
  have hsum_le : ∑ i, p i * (v i - c) ^ 2 ≤ (1 / 4 : ℝ) * (M - m) ^ 2 := by
    calc ∑ i, p i * (v i - c) ^ 2
        ≤ ∑ i, p i * ((1 / 4 : ℝ) * (M - m) ^ 2) :=
          Finset.sum_le_sum fun i _ => mul_le_mul_of_nonneg_left (by
            have hid : (1 / 4 : ℝ) * (M - m) ^ 2 - (v i - c) ^ 2 = (v i - m) * (M - v i) := by dsimp only [c]; ring
            nlinarith [sub_nonneg.mpr (hlo i), sub_nonneg.mpr (hhi i)]) (hp.1 i)
      _ = (∑ i, p i) * ((1 / 4 : ℝ) * (M - m) ^ 2) := (Finset.sum_mul _ _ _).symm
      _ = (1 / 4 : ℝ) * (M - m) ^ 2 := by rw [hp.2, one_mul]
  linarith [sq_nonneg (probMean p v - c)]

/-- **Exact Fisher Nullspace = Shift-Gauge Line `span{1}`.** -/
theorem fisherQuadForm_eq_zero_iff_const {p : ι → ℝ} (hp : IsStrictProbVec p) (v : ι → ℝ) :
    fisherQuadForm p v = 0 ↔ ∃ c : ℝ, ∀ i : ι, v i = c := by
  unfold fisherQuadForm softmaxScore
  constructor
  · intro h
    refine ⟨probMean p v, fun i => ?_⟩
    have hi := (Finset.sum_eq_zero_iff_of_nonneg fun j _ => mul_nonneg (hp.1 j).le (sq_nonneg _)).mp
      h i (Finset.mem_univ i)
    linarith [sq_eq_zero_iff.mp ((mul_eq_zero.mp hi).resolve_left (hp.1 i).ne')]
  · rintro ⟨c, hc⟩
    have hmean : probMean p v = c := by
      unfold probMean
      rw [show (∑ j, p j * v j) = (∑ j, p j) * c by rw [Finset.sum_mul]; exact Finset.sum_congr rfl fun j _ => by rw [hc j],
        hp.2, one_mul]
    exact Finset.sum_eq_zero fun i _ => by rw [hc i, hmean, sub_self, zero_pow two_ne_zero, mul_zero]

/-- Logit shift-gauge invariance of the softmax Fisher metric: `F_p(v + c · 1) = F_p(v)`. -/
theorem fisherQuadForm_shift_invariant {p : ι → ℝ} (hsum : ∑ i : ι, p i = 1) (v : ι → ℝ) (c : ℝ) :
    fisherQuadForm p (fun i => v i + c) = fisherQuadForm p v := by
  have hmean : probMean p (fun i => v i + c) = probMean p v + c := by
    unfold probMean
    rw [show ∑ i, p i * (v i + c) = (∑ i, p i * v i) + (∑ i, p i) * c by
      rw [Finset.sum_mul, ← Finset.sum_add_distrib]; exact Finset.sum_congr rfl fun _ _ => by ring, hsum, one_mul]
  unfold fisherQuadForm softmaxScore
  exact Finset.sum_congr rfl fun i _ => by rw [hmean]; ring

/-- `t`-step entropic mirror descent trajectory. -/
def mirrorDescentIter (p₀ : ι → ℝ) (η : ℝ) (g : ℕ → ι → ℝ) : ℕ → ι → ℝ
  | 0 => p₀
  | t + 1 => mirrorDescentStep (mirrorDescentIter p₀ η g t) η (g t)

theorem mirrorDescentIter_isStrictProbVec [Nonempty ι] {p₀ : ι → ℝ} (hp₀ : IsStrictProbVec p₀)
    (η : ℝ) (g : ℕ → ι → ℝ) : ∀ t : ℕ, IsStrictProbVec (mirrorDescentIter p₀ η g t)
  | 0 => hp₀
  | t + 1 => mirrorDescentStep_isStrictProbVec (mirrorDescentIter_isStrictProbVec hp₀ η g t) η (g t)

/-- **Sharp Oscillation One-Step Mirror Descent Regret Bound.** -/
theorem mirrorDescent_one_step_regret_osc [Nonempty ι] {u p : ι → ℝ} (hu : IsProbVec u)
    (hp : IsStrictProbVec p) (g : ι → ℝ) {η osc : ℝ} (hη : 0 < η)
    (hosc : ∀ i j : ι, |g i - g j| ≤ osc) :
    ∑ i : ι, (p i - u i) * g i ≤
      η⁻¹ * (klDiv u p - klDiv u (mirrorDescentStep p η g)) + (η / 8) * osc ^ 2 := by
  let q := mirrorDescentStep p η g
  have hq : IsStrictProbVec q := mirrorDescentStep_isStrictProbVec hp η g
  have h3 := mirrorDescent_step_three_point_exact hu hp g hη
  have hsplit : ∑ i : ι, (p i - u i) * g i =
      (∑ i : ι, (p i - q i) * g i) + ∑ i : ι, (q i - u i) * g i := by
    rw [← Finset.sum_add_distrib]; exact Finset.sum_congr rfl fun i _ => by ring
  have htv_bound : ∑ i : ι, (p i - q i) * g i ≤ tvDist q p * osc := by
    have hD : ∀ i j : ι, ‖g i - g j‖ ≤ osc := fun i j => by simpa only [Real.norm_eq_abs] using hosc i j
    have hcp := prob_diff_norm_le_tvDist_mul_diam hq.2 hp.2 g hD
    have hsum_eq : (∑ i : ι, q i • g i) - ∑ i : ι, p i • g i = -(∑ i : ι, (p i - q i) * g i) := by
      simp only [smul_eq_mul]; rw [← Finset.sum_sub_distrib, ← Finset.sum_neg_distrib]
      exact Finset.sum_congr rfl fun i _ => by ring
    rw [hsum_eq, norm_neg, Real.norm_eq_abs] at hcp; exact le_trans (le_abs_self _) hcp
  have hpinsker : 2 * (tvDist q p) ^ 2 ≤ klDiv q p := pinsker_inequality hq.toProbVec hp
  have hquad : tvDist q p * osc - η⁻¹ * (2 * (tvDist q p) ^ 2) ≤ (η / 8) * osc ^ 2 := by
    have hsq : 0 ≤ 2 * η⁻¹ * (tvDist q p - η * osc / 4) ^ 2 :=
      mul_nonneg (mul_nonneg (by norm_num) (inv_pos.mpr hη).le) (sq_nonneg _)
    have hid : (η / 8) * osc ^ 2 - (tvDist q p * osc - η⁻¹ * (2 * (tvDist q p) ^ 2)) =
        2 * η⁻¹ * (tvDist q p - η * osc / 4) ^ 2 := by field_simp [hη.ne']; ring
    linarith
  have hpin_mul := mul_le_mul_of_nonneg_left hpinsker (inv_pos.mpr hη).le
  rw [hsplit, h3]
  change (∑ i : ι, (p i - q i) * g i) + η⁻¹ * (klDiv u p - klDiv u q - klDiv q p) ≤
    η⁻¹ * (klDiv u p - klDiv u q) + η / 8 * osc ^ 2
  linarith

/-- **One-Step `ℓ∞` Mirror Descent Regret Bound.** -/
theorem mirrorDescent_one_step_regret_linf [Nonempty ι] {u p : ι → ℝ} (hu : IsProbVec u)
    (hp : IsStrictProbVec p) (g : ι → ℝ) {η G : ℝ} (hη : 0 < η) (hG : ∀ i : ι, |g i| ≤ G) :
    ∑ i : ι, (p i - u i) * g i ≤
      η⁻¹ * (klDiv u p - klDiv u (mirrorDescentStep p η g)) + (η / 2) * G ^ 2 := by
  have h := mirrorDescent_one_step_regret_osc hu hp g hη (osc := 2 * G) fun i j =>
    (abs_sub (g i) (g j)).trans (by linarith [hG i, hG j])
  rwa [show (η / 8) * (2 * G) ^ 2 = (η / 2) * G ^ 2 by ring] at h

/-- **`T`-Step Telescoping KL Regret Bound.** -/
theorem mirrorDescent_telescoping_regret_bound [Nonempty ι] {u p₀ : ι → ℝ} (hu : IsProbVec u)
    (hp₀ : IsStrictProbVec p₀) (g : ℕ → ι → ℝ) (G : ℕ → ℝ) {η : ℝ} (hη : 0 < η)
    (T : ℕ) (hG : ∀ t < T, ∀ i : ι, |g t i| ≤ G t) :
    ∑ t ∈ Finset.range T, ∑ i : ι, (mirrorDescentIter p₀ η g t i - u i) * g t i ≤
      klDiv u p₀ / η + (η / 2) * ∑ t ∈ Finset.range T, (G t) ^ 2 := by
  have hstep : ∀ t ∈ Finset.range T,
      ∑ i : ι, (mirrorDescentIter p₀ η g t i - u i) * g t i ≤
        η⁻¹ * (klDiv u (mirrorDescentIter p₀ η g t) - klDiv u (mirrorDescentIter p₀ η g (t + 1))) +
          (η / 2) * (G t) ^ 2 := fun t ht =>
    mirrorDescent_one_step_regret_linf hu (mirrorDescentIter_isStrictProbVec hp₀ η g t)
      (g t) hη (hG t (Finset.mem_range.mp ht))
  have hsum_le := Finset.sum_le_sum hstep
  rw [Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum,
    Finset.sum_range_sub' (fun t => klDiv u (mirrorDescentIter p₀ η g t)) T] at hsum_le
  simp only [mirrorDescentIter] at hsum_le
  have hkl_end_nn := klDiv_nonneg hu (mirrorDescentIter_isStrictProbVec hp₀ η g T)
  have hηinv_nn : 0 ≤ η⁻¹ := (inv_pos.mpr hη).le
  have hdiv : η⁻¹ * klDiv u p₀ = klDiv u p₀ / η := by rw [div_eq_inv_mul]
  nlinarith

theorem klDiv_le_log_card_of_uniform [Nonempty ι] {u : ι → ℝ} (hu : IsProbVec u) :
    klDiv u (fun _ => (Fintype.card ι : ℝ)⁻¹) ≤ Real.log (Fintype.card ι : ℝ) := by
  have hN_pos : (0 : ℝ) < (Fintype.card ι : ℝ) := Nat.cast_pos.mpr Fintype.card_pos
  have hrew : klDiv u (fun _ => (Fintype.card ι : ℝ)⁻¹) =
      Real.log (Fintype.card ι : ℝ) - shannonEntropy u := by
    unfold klDiv shannonEntropy
    have hterm : ∀ i : ι, u i * Real.log (u i / (Fintype.card ι : ℝ)⁻¹) =
        u i * Real.log (u i) + u i * Real.log (Fintype.card ι : ℝ) := fun i => by
      rcases eq_or_lt_of_le (hu.1 i) with h0 | hpos
      · rw [← h0]; simp
      · rw [div_inv_eq_mul, Real.log_mul hpos.ne' hN_pos.ne']; ring
    rw [Finset.sum_congr rfl fun i _ => hterm i, Finset.sum_add_distrib, ← Finset.sum_mul, hu.2, one_mul]; ring
  linarith [shannonEntropy_nonneg hu]

/-- **Optimal `O(√(T log N))` Entropic Mirror Descent / Hedge Regret Theorem.** -/
theorem mirrorDescent_uniform_regret_le_sqrt [Nonempty ι] (hcard : 2 ≤ Fintype.card ι)
    {T : ℕ} (hT : 1 ≤ T) {G : ℝ} (hGpos : 0 < G)
    {u : ι → ℝ} (hu : IsProbVec u) (g : ℕ → ι → ℝ)
    (hG : ∀ t < T, ∀ i : ι, |g t i| ≤ G) :
    let p₀ : ι → ℝ := fun _ => (Fintype.card ι : ℝ)⁻¹
    let η : ℝ := Real.sqrt (2 * Real.log (Fintype.card ι : ℝ) / (T : ℝ)) / G
    ∑ t ∈ Finset.range T, ∑ i : ι, (mirrorDescentIter p₀ η g t i - u i) * g t i ≤
      Real.sqrt (2 * (T : ℝ) * Real.log (Fintype.card ι : ℝ)) * G := by
  intro p₀ η
  have hN_gt1 : (1 : ℝ) < (Fintype.card ι : ℝ) := by exact_mod_cast (show 1 < Fintype.card ι by omega)
  have hN_pos : (0 : ℝ) < (Fintype.card ι : ℝ) := by linarith
  have hT_pos : (0 : ℝ) < (T : ℝ) := Nat.cast_pos.mpr (by omega)
  have hlog_pos : 0 < Real.log (Fintype.card ι : ℝ) := Real.log_pos hN_gt1
  have hη_pos : 0 < η := div_pos (Real.sqrt_pos.mpr (div_pos (mul_pos two_pos hlog_pos) hT_pos)) hGpos
  have hp₀ : IsStrictProbVec p₀ := ⟨fun _ => inv_pos.mpr hN_pos, by simp [p₀, hN_pos.ne']⟩
  have htel := mirrorDescent_telescoping_regret_bound hu hp₀ g (fun _ => G) hη_pos T hG
  have hkl_le : klDiv u p₀ ≤ Real.log (Fintype.card ι : ℝ) := klDiv_le_log_card_of_uniform hu
  have hsumG : ∑ _t ∈ Finset.range T, G ^ 2 = (T : ℝ) * G ^ 2 := by simp [Finset.sum_const, nsmul_eq_mul]
  rw [hsumG] at htel
  have h1 : klDiv u p₀ / η ≤ Real.log (Fintype.card ι : ℝ) / η :=
    div_le_div_of_nonneg_right hkl_le hη_pos.le
  have hopt_eq : Real.log (Fintype.card ι : ℝ) / η + (η / 2) * ((T : ℝ) * G ^ 2) =
      Real.sqrt (2 * (T : ℝ) * Real.log (Fintype.card ι : ℝ)) * G := by
    let S := Real.sqrt (2 * Real.log (Fintype.card ι : ℝ) / (T : ℝ))
    have hS_pos : 0 < S := Real.sqrt_pos.mpr (div_pos (mul_pos two_pos hlog_pos) hT_pos)
    have hS_sq : S ^ 2 = 2 * Real.log (Fintype.card ι : ℝ) / (T : ℝ) :=
      Real.sq_sqrt (div_nonneg (mul_pos two_pos hlog_pos).le hT_pos.le)
    have hST : S * (T : ℝ) = Real.sqrt (2 * (T : ℝ) * Real.log (Fintype.card ι : ℝ)) := by
      have hsq : (S * (T : ℝ)) ^ 2 = (Real.sqrt (2 * (T : ℝ) * Real.log (Fintype.card ι : ℝ))) ^ 2 := by
        rw [mul_pow, hS_sq, Real.sq_sqrt (by positivity)]; field_simp [hT_pos.ne']
      nlinarith [mul_nonneg hS_pos.le hT_pos.le, Real.sqrt_nonneg (2 * (T : ℝ) * Real.log (Fintype.card ι : ℝ))]
    have hlog_eq : Real.log (Fintype.card ι : ℝ) = S ^ 2 * (T : ℝ) / 2 := by rw [hS_sq]; field_simp [hT_pos.ne']
    change Real.log (Fintype.card ι : ℝ) / (S / G) + (S / G / 2) * ((T : ℝ) * G ^ 2) = _
    rw [← hST, hlog_eq]; field_simp [hS_pos.ne', hGpos.ne']; ring
  linarith

/-- Iterated KL-regularized RLHF policy update `π_{t+1} = tiltedSoftmax π_t β r`. -/
def iteratedRLHF (q₀ : ι → ℝ) (β : ℝ) (r : ι → ℝ) : ℕ → ι → ℝ
  | 0 => q₀
  | t + 1 => tiltedSoftmax (iteratedRLHF q₀ β r t) β r

theorem iteratedRLHF_isStrictProbVec [Nonempty ι] {q₀ : ι → ℝ} (hq₀ : IsStrictProbVec q₀)
    (β : ℝ) (r : ι → ℝ) : ∀ t : ℕ, IsStrictProbVec (iteratedRLHF q₀ β r t)
  | 0 => hq₀
  | t + 1 => tiltedSoftmax_isStrictProbVec (iteratedRLHF_isStrictProbVec hq₀ β r t).1 β r

/-- **Exact Closed-Form `t`-Step Iterated RLHF Policy Composition.** -/
theorem iteratedRLHF_closed_form [Nonempty ι] {q₀ : ι → ℝ} (hq₀ : IsStrictProbVec q₀)
    (β : ℝ) (r : ι → ℝ) :
    ∀ t : ℕ, iteratedRLHF q₀ β r t = tiltedSoftmax q₀ ((t : ℝ) * β) r
  | 0 => by funext i; unfold iteratedRLHF tiltedSoftmax tiltedPartition; simp [hq₀.2]
  | t + 1 => by
    rw [iteratedRLHF, iteratedRLHF_closed_form hq₀ β r t]
    funext i; unfold tiltedSoftmax tiltedPartition
    set Zt := ∑ j : ι, q₀ j * Real.exp (((t : ℝ) * β) * r j)
    have hZt : 0 < Zt := tiltedPartition_pos hq₀.1 ((t : ℝ) * β) r
    have hnum : ∀ j : ι,
        q₀ j * Real.exp (((t : ℝ) * β) * r j) / Zt * Real.exp (β * r j) =
          (q₀ j * Real.exp ((((t + 1 : ℕ) : ℝ) * β) * r j)) / Zt := fun j => by
      rw [div_mul_eq_mul_div, mul_assoc, ← Real.exp_add]
      have hexp : ((t : ℝ) * β) * r j + β * r j = (((t + 1 : ℕ) : ℝ) * β) * r j := by push_cast; ring
      rw [hexp]
    simp_rw [hnum, ← Finset.sum_div, div_div_div_cancel_right₀ hZt.ne']

/-- **Per-Step Monotone Jeffreys Reward Gain.** -/
theorem iteratedRLHF_step_jeffreys_gain [Nonempty ι] {q₀ : ι → ℝ} (hq₀ : IsStrictProbVec q₀)
    {β : ℝ} (hβ : 0 < β) (r : ι → ℝ) (t : ℕ) :
    let πt := iteratedRLHF q₀ β r t
    let πnext := iteratedRLHF q₀ β r (t + 1)
    (∑ i : ι, πnext i * r i) - (∑ i : ι, πt i * r i) =
        β⁻¹ * (klDiv πnext πt + klDiv πt πnext) ∧
      (∑ i : ι, πt i * r i ≤ ∑ i : ι, πnext i * r i) ∧
      (πnext ≠ πt → ∑ i : ι, πt i * r i < ∑ i : ι, πnext i * r i) := by
  intro πt πnext
  have hπt : IsStrictProbVec πt := iteratedRLHF_isStrictProbVec hq₀ β r t
  have hπn : IsStrictProbVec πnext := iteratedRLHF_isStrictProbVec hq₀ β r (t + 1)
  have hgain := rlhf_kl_jeffreys_reward_gain hπt r hβ
  refine ⟨hgain.1, hgain.2, fun hne => ?_⟩
  have hkl1_pos : 0 < klDiv πnext πt :=
    lt_of_le_of_ne (klDiv_nonneg hπn.toProbVec hπt) (fun h0 => hne ((klDiv_eq_zero_iff hπn.toProbVec hπt).mp h0.symm))
  have hkl2_nn : 0 ≤ klDiv πt πnext := klDiv_nonneg hπt.toProbVec hπn
  have hpos : 0 < β⁻¹ * (klDiv πnext πt + klDiv πt πnext) := mul_pos (inv_pos.mpr hβ) (by linarith)
  have hEq : (∑ i : ι, πnext i * r i) - (∑ i : ι, πt i * r i) =
      β⁻¹ * (klDiv πnext πt + klDiv πt πnext) := hgain.1
  linarith

/-- **Total `T`-Step Telescoping Jeffreys Reward Gain.** -/
theorem iteratedRLHF_total_jeffreys_gain [Nonempty ι] {q₀ : ι → ℝ} (hq₀ : IsStrictProbVec q₀)
    {β : ℝ} (hβ : 0 < β) (r : ι → ℝ) (T : ℕ) :
    (∑ i : ι, iteratedRLHF q₀ β r T i * r i) - (∑ i : ι, q₀ i * r i) =
      β⁻¹ * ∑ t ∈ Finset.range T,
        (klDiv (iteratedRLHF q₀ β r (t + 1)) (iteratedRLHF q₀ β r t) +
          klDiv (iteratedRLHF q₀ β r t) (iteratedRLHF q₀ β r (t + 1))) := by
  induction T with
  | zero => simp [iteratedRLHF]
  | succ k ih =>
    rw [Finset.sum_range_succ, mul_add, ← ih]
    linarith [(iteratedRLHF_step_jeffreys_gain hq₀ hβ r k).1]

/-- **Prior-Invariant Birkhoff–Dobrushin–Hodge Contraction for Prompt-Conditioned Tilted RLHF:**
`τ(x ↦ tiltedSoftmax q₀ β (r x)) ≤ tanh(β Ω(r) / 4)`. -/
theorem tiltedSoftmax_row_dobrushin_le_tanh_hodge [Nonempty ι] {Q : Type*} [Fintype Q] [Nonempty Q]
    {q₀ : ι → ℝ} (hq₀ : ∀ j : ι, 0 < q₀ j) {β : ℝ} (hβ : 0 ≤ β) (r : Q → ι → ℝ) :
    dobrushinCoeff (fun x : Q => tiltedSoftmax q₀ β (r x)) ≤
      Real.tanh (β * hodgeOscillation r / 4) := by
  let L : Q → ι → ℝ := fun x j => β * r x j + Real.log (q₀ j)
  have hmat : (fun x : Q => tiltedSoftmax q₀ β (r x)) = rowSoftmaxTemp 1 L := by
    funext x j; unfold tiltedSoftmax tiltedPartition rowSoftmaxTemp softmax
    have hexp : ∀ k : ι, Real.exp (1 * L x k) = q₀ k * Real.exp (β * r x k) := fun k => by
      simp only [L, one_mul, Real.exp_add, Real.exp_log (hq₀ k)]; ring
    simp_rw [hexp]
  have hosc_eq : hodgeOscillation L = β * hodgeOscillation r := by
    have hfc : ∀ t : (Q × Q) × (ι × ι),
        fourCorner L t.1.1 t.1.2 t.2.1 t.2.2 = β * fourCorner r t.1.1 t.1.2 t.2.1 t.2.2 :=
      fun ⟨⟨i₁, i₂⟩, ⟨j₁, j₂⟩⟩ => by unfold fourCorner; dsimp only [L]; ring
    apply le_antisymm
    · unfold hodgeOscillation; rw [Finset.sup'_le_iff]
      intro t _; rw [hfc t]
      exact mul_le_mul_of_nonneg_left
        (Finset.le_sup' (fun t : (Q × Q) × (ι × ι) => fourCorner r t.1.1 t.1.2 t.2.1 t.2.2) (Finset.mem_univ t)) hβ
    · obtain ⟨t, _, hteq⟩ := Finset.exists_mem_eq_sup'
        (Finset.univ_nonempty : (Finset.univ : Finset ((Q × Q) × (ι × ι))).Nonempty)
        (fun t : (Q × Q) × (ι × ι) => fourCorner r t.1.1 t.1.2 t.2.1 t.2.2)
      calc β * hodgeOscillation r = β * fourCorner r t.1.1 t.1.2 t.2.1 t.2.2 := by rw [← hteq]; rfl
        _ = fourCorner L t.1.1 t.1.2 t.2.1 t.2.2 := (hfc t).symm
        _ ≤ hodgeOscillation L :=
            Finset.le_sup' (fun t : (Q × Q) × (ι × ι) => fourCorner L t.1.1 t.1.2 t.2.1 t.2.2) (Finset.mem_univ t)
  rw [hmat]
  have hbd := dobrushin_rowSoftmaxTemp_le_tanh_hodge 1 zero_le_one L
  rwa [one_mul, hosc_eq] at hbd

/-- `t`-step iterated RLHF inherits `τ(x ↦ π_t(x)) ≤ tanh(t β Ω(r) / 4)`. -/
theorem iteratedRLHF_row_dobrushin_le_tanh_hodge [Nonempty ι] {Q : Type*} [Fintype Q] [Nonempty Q]
    {q₀ : ι → ℝ} (hq₀ : IsStrictProbVec q₀) {β : ℝ} (hβ : 0 ≤ β) (r : Q → ι → ℝ) (t : ℕ) :
    dobrushinCoeff (fun x : Q => iteratedRLHF q₀ β (r x) t) ≤
      Real.tanh (((t : ℝ) * β) * hodgeOscillation r / 4) := by
  have hfun : (fun x : Q => iteratedRLHF q₀ β (r x) t) =
      fun x : Q => tiltedSoftmax q₀ ((t : ℝ) * β) (r x) :=
    funext fun x => iteratedRLHF_closed_form hq₀ β (r x) t
  rw [hfun]
  exact tiltedSoftmax_row_dobrushin_le_tanh_hodge hq₀.1 (mul_nonneg (Nat.cast_nonneg t) hβ) r

end MirrorDescentAndNaturalGradient

end

end StandaloneProofs.OptimizationAndLearningTheory.MuonSpectralSteepestDescentAndNewtonSchulzPolar
