import Mathlib

/-!
# Neural Noether Conservation, AM-GM Training Drift, In-Context Linear Attention & Dynamics–Gauge Unification

This standalone Lean 4 module formalizes four coupled pillars of neural network training dynamics
and optimization geometry, with zero local imports (`import Mathlib` only), zero `sorry`, and only
the three standard axioms `[Classical.choice, Quot.sound, propext]`:

1. **Continuous Noether Conservation, Weight-Decay Contraction, Discrete `O(η²)` Defect &
   Scale-Invariant Radial Norm Growth (Part I):**
   - Exact matrix-calculus Noether conservation of the Gram imbalance tensor
     `I(B, A) = Bᵀ B - A Aᵀ` along factorized gradient flow `B' = -G Aᵀ, A' = -Bᵀ G` for arbitrary
     time-varying gradient fields `G(t)` (`noether_gramImbalance_conserved`,
     `noether_balanced_init_stays_lora_optimal`, `noether_rank1_stays_amgm_optimal`,
     `noether_chain_adjacent_conserved`).
   - Exact integrating-factor weight-decay contraction `I(t) = exp(-2 λ t) • I(0)` and
     exponential convergence `‖I(t)‖_F² = exp(-4 λ t) ‖I(0)‖_F² → 0` for all `λ > 0`
     (`weightDecay_gramImbalance_exact`, `weightDecay_gramImbalance_tendsto_zero`).
   - Exact discrete-step `O(η²)` Noether symmetry-breaking defect
     `I(B₁, A₁) = (1 - η λ)² I(B, A) + η² (A Gᵀ G Aᵀ - Bᵀ G Gᵀ B)` with a constructive witness
     kicking a strictly balanced initialization off the manifold in 1 step for every `η ≠ 0`
     (`discrete_gd_weightDecay_noether_defect_exact`, `discrete_gd_breaks_balanced_init_witness`).
   - Euler's radial orthogonality `⟨w, g⟩ = 0` for positive-scale-invariant objectives (witnessed
     by `eps = 0` normalized readouts), continuous norm conservation, discrete radial norm growth
     `‖w - η g‖² = ‖w‖² + η² ‖g‖²`, exact weight-decayed equilibrium radius
     `‖w*‖² = η ‖g‖² / (λ (2 - η λ))` (`scaleInvariant_gd_weightDecay_equilibrium_iff`), and
     `1 / R_t` angular-inertia suppression (`scaleInvariant_gd_angular_inertia_suppression`).

2. **Training Dynamics of AM-GM Gauge Drift, Non-Homogeneous Euler-Defect U-Curves & Tied vs.
   Untied Readout Cancellation (Part II):**
   - Exact continuous exponential collapse (`exp(-2 λ t)`) of squared-norm imbalance and
     `exp(-4 λ t)` decay of AM-GM norm excess `(‖u‖ - ‖d‖)²` (linked to `aspectOverhead`), plus
     exact Euler balance `⟨u, g_u⟩ = ⟨d, g_d⟩` for gated-linear-unit `(u, d)` pairs
     (`homogeneous_weightDecay_imbalance_exact_collapse`, `swiglu_ud_pair_exact_euler_balance`).
   - Exact activation Euler homogeneity defect `eulerDefect σ z = z σ'(z) - σ(z)`: zero for
     identity and ReLU (`z ≠ 0`), strictly positive `z² ψ'(z) > 0` for every smooth strictly
     increasing gated activation `z * ψ(z)` (including SiLU and Gaussian GELU), exact forced
     imbalance ODE `Δ'(t) = -2 λ Δ(t) - 2 F(t)`, nonzero asymptotic floor `|F_∞| / λ`, and both
     single-phase sign-crossing and two-phase turn-on U-curve rebound theorems
     (`forced_imbalance_const_exact_solution`, `forced_imbalance_ucurve_sign_crossing`,
     `two_phase_euler_turnon_ucurve`).
   - Tied vs. untied unembedding cancellation dichotomy: untied readout rows admit orthogonal
     null-component drift preserving logit margins identically while driving condition number
     `κ → ∞` and adversarial flip radius `r* → 0`, whereas weight tying `W_U = W_E` with bounded
     embedding norm `R_E` certifies `κ ≤ 2 R_E R_x / M` and `r* ≥ M / (2 R_E R_x)`
     (`untied_lmhead_kappa_unbounded_at_fixed_margin`, `tied_lmhead_kappa_bound`,
     `tied_lmhead_flipRadius_floor`).

3. **In-Context Linear Regression via Parallel Linear Self-Attention, Ridge Optimality, Welch
   Tight-Frame Bias & OOD Covariate Shift (Part III):**
   - Exact identification of 1-layer and `L`-layer parallel linear self-attention with
     preconditioned gradient descent `w_L - w* = (I - η Γ S)^L (w₀ - w*)` and `GL(d)` QK-gauge
     invariance (`linAttnReadout_zero_eq_bilinear_sum`, `linAttnUpdate_Lstep_error`,
     `linAttnUpdate_qk_gl_gauge_invariant`).
   - Unconditional positive definiteness and invertibility of `S + λ I` (`λ > 0`), exact
     Pythagorean ridge surplus identity, and unique global ridge optimality of 1-layer
     preconditioned linear attention `Γ = (S + λ I)⁻¹` (`ridge_preconditioned_linAttn_unique_min`).
   - Eigenvalue-free Welch tight-frame bias identity
     `‖I_d - η S‖_F² = d (1 - η m / d)² + η² ‖S - (m / d) I_d‖_F²`, exact zero-bias iff tight
     frame with `η = d / m`, strict oversubscribed bias `≥ (m - d)² / d`, and an explicit 2-key
     correlated separation witness contrasting unpreconditioned linear attention against
     preconditioned GD, Gram-KKT synthesis, and Kaczmarz frame bounds
     (`unpreconditioned_linAttn_welch_tight_frame_bias`,
     `correlated_keys_linAttn_vs_kaczmarz_kkt_separation`).
   - Exact OOD covariate-shift residual `-Γ (S_train - S_test) w*`, kernel characterization,
     isotropic `L`-layer trajectory `-(1 - η α)^L w*`, and the full Edge-of-Stability trichotomy
     (`0 < η α < 2` recovery, `η α = 2` period-2 oscillation, `η α > 2` exponential blow-up)
     (`ood_isotropic_scale_shift_Lstep`, `ood_scale_shift_eos_trichotomy`).

4. **Dynamics–Gauge–Sheaf–Invertibility Master Unification Chains (Part IV):**
   - Noether–LoRA–Zero-Leakage–Nuclear-Norm–Cokernel flow mastery, weight-decay contraction with
     cellular-sheaf `H¹` obstruction survival, discrete Noether defect coupled with Lipschitz
     commitment-window no-basin-flip certificates, and LoRA zero-leakage × Gram-KKT Pythagorean
     surplus (`noether_lora_flow_balanced_zeroLeakage_sheaf_master`,
     `weightDecay_lora_flow_contracts_with_sheaf_survival`,
     `discrete_noether_lora_sheaf_commitment_master`, `lora_zeroLeakage_kkt_pythagorean_bridge`).
   - Depth-1 and Depth-2 Pre-Norm GLU parity–invertibility–quantization–gauge triads (including a
     concrete non-vacuous SwiGLU witness) and the full Transformer block discrete-gauge /
     multi-head RoPE DoF collapse / cellular-sheaf survival / quantized Banach invertibility triad
     (`prenorm_glu_parity_invertibility_quantized_triad`,
     `prenorm_glu_triad_nonvacuous_swiglu_witness`,
     `depth2_prenorm_glu_survival_and_quantized_invertibility`,
     `full_block_descent_sheaf_invertibility_triad`).

## Prior Art & Attribution

- **B. T. Polyak (1963)**, *Gradient methods for minimizing functionals*, USSR Computational
  Mathematics and Mathematical Physics — classical Polyak–Łojasiewicz inequality and linear
  convergence of gradient descent.
- **S. S. Du, W. Hu, & J. D. Lee (NeurIPS 2018)**, *Algorithmic Regularization in Learning Deep
  Homogeneous Models: Layers are Automatically Balanced* — continuous balancedness conservation
  for factorized and homogeneous neural networks.
- **D. Kunin, J. Sagastuy-Brena, S. Ganguli, D. L. K. Yamins, & H. Tanaka (ICLR 2021)**,
  *Neural Mechanics: Symmetry and Broken Conservation Laws in Deep Learning Dynamics* — Noether
  conservation laws, weight-decay breaking, discrete `O(η²)` symmetry-breaking defects, and
  scale-invariant radial orthogonality / effective learning-rate decay.
- **J. M. Cohen, S. Kaur, Y. Li, J. Z. Kolter, & A. Talwalkar (ICLR 2021)**, *Gradient Descent
  on Neural Networks Typically Occurs at the Edge of Stability* — the `η λ = 2` stability boundary
  and Edge-of-Stability oscillation/blow-up trichotomy.
- **O. Press & L. Wolf (EACL 2017)** and **H. Inan, K. Khosravi, & R. Socher (ICLR 2017)** —
  input–output embedding weight tying (`W_U = W_E`).
- **J. von Oswald et al. (ICML 2023)**, **K. Ahn et al. (NeurIPS 2023)**, **R. Zhang, S. Frei,
  & P. L. Bartlett (JMLR 2024)**, and **A. Mahankali, T. B. Hashimoto, & T. Ma (ICLR 2024)** —
  in-context linear regression via preconditioned gradient descent in linear self-attention.
- **N. Srebro (2004)** — variational nuclear-norm characterization of factorized Frobenius cost;
  **L. R. Welch (1974)** — tight-frame coherence bound; **J. Behrmann et al. (ICML 2019)** —
  Banach contraction bi-Lipschitz invertibility of residual blocks; **J. Hansen & R. Ghrist
  (2019)** — cellular sheaf Laplacians and homological obstructions.

## Scope & Non-Claims

- **Deterministic continuous-time and discrete-time gradient dynamics:** All Noether conservation,
  weight-decay contraction, and AM-GM drift laws are proved for deterministic gradient flow ODEs
  and exact gradient descent recurrences. Stochastic mini-batch noise, momentum/Adam adaptive
  preconditioning dynamics, and finite-precision floating-point rounding inside optimizer updates
  are outside the scope of this file.
- **Linear self-attention in-context regression:** Part III analyzes linear self-attention updates
  `w_{ℓ+1} = w_ℓ + η Γ Xᵀ (y - X w_ℓ)` on linear targets `y = X w*` and quadratic ridge risk; it
  does not claim equivalence to nonlinear softmax multi-head attention or general non-linear
  in-context tasks.
- **Structural algebraic and Lipschitz certificates only:** The cellular-sheaf obstruction survival
  bounds, RoPE commutant dimension collapse, discrete block-gauge cardinalities, and Pre-Norm GLU
  bi-Lipschitz / zero-collision quantization certificates are pure general-law theorems quantifying
  over arbitrary abstract weights and spaces (`M < √ε`, `dim H¹ > r`, etc.). No empirical neural
  network checkpoints are imported, and verifying that a trained model satisfies `M < √ε` or a
  particular `dim H¹` is outside the scope of these symbolic theorems.
-/

namespace StandaloneProofs.OptimizationAndLearningTheory.NeuralNoetherConservationAndAMGMTrainingDrift

set_option autoImplicit false

open scoped BigOperators Matrix
open Finset Filter Topology

/-! ## Section 0: Self-Contained Linear, Metric, Gated-MLP, Sheaf & RoPE Foundations -/

section Foundations

/-! ### 0.1 Frobenius Squared Norm, LoRA Balance, Nuclear-Norm Floor & Cokernel Rank Cap -/

/-- Squared Frobenius norm of a real `m × n` matrix: `‖M‖_F² = ∑_{i, j} (M i j)²`. -/
def frobSq {m n : ℕ} (M : Matrix (Fin m) (Fin n) ℝ) : ℝ :=
  ∑ i : Fin m, ∑ j : Fin n, (M i j) ^ 2

/-- Combined LoRA squared Frobenius penalty `‖B‖_F² + ‖A‖_F²`. -/
def loraCost {m r n : ℕ} (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) : ℝ :=
  frobSq B + frobSq A

/-- Relative Frobenius / nuclear-norm overhead at Gram-balance ratio `κ > 0`:
`aspectOverhead κ = (√κ - 1)² / (2 √κ)`. -/
noncomputable def aspectOverhead (κ : ℝ) : ℝ :=
  (Real.sqrt κ - 1) ^ 2 / (2 * Real.sqrt κ)

theorem frobSq_nonneg {m n : ℕ} (M : Matrix (Fin m) (Fin n) ℝ) : 0 ≤ frobSq M :=
  Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => sq_nonneg _

theorem frobSq_transpose {m n : ℕ} (M : Matrix (Fin m) (Fin n) ℝ) :
    frobSq Mᵀ = frobSq M := by
  unfold frobSq
  rw [Finset.sum_comm]
  rfl

theorem frobSq_eq_trace_transpose_mul {m n : ℕ} (M : Matrix (Fin m) (Fin n) ℝ) :
    frobSq M = (Mᵀ * M).trace := by
  unfold frobSq
  rw [Finset.sum_comm]
  simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, Matrix.transpose_apply]
  refine Finset.sum_congr rfl fun j _ => Finset.sum_congr rfl fun i _ => by ring

theorem frobSq_eq_trace_mul_transpose {m n : ℕ} (M : Matrix (Fin m) (Fin n) ℝ) :
    frobSq M = (M * Mᵀ).trace := by
  rw [← frobSq_transpose, frobSq_eq_trace_transpose_mul, Matrix.transpose_transpose]

theorem lora_gl_gauge_invariant {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (U : (Matrix (Fin r) (Fin r) ℝ)ˣ) :
    (B * U.val) * (U.inv * A) = B * A := by
  rw [Matrix.mul_assoc, ← Matrix.mul_assoc U.val, U.val_inv, Matrix.one_mul]

/-- Exact balanced-Gram variational inequality: whenever `Bᵀ B = A Aᵀ`, `(B, A)` globally
minimizes `loraCost (B * U) (U⁻¹ * A)` across all `U ∈ GL(r)`. -/
theorem lora_balanced_gram_is_optimal {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (hbal : Bᵀ * B = A * Aᵀ) (U : (Matrix (Fin r) (Fin r) ℝ)ˣ) :
    loraCost B A ≤ loraCost (B * U.val) (U.inv * A) := by
  have h1 : frobSq (B * U.val) = ((Bᵀ * B) * (U.val * U.valᵀ)).trace := by
    rw [frobSq_eq_trace_transpose_mul, Matrix.transpose_mul, Matrix.mul_assoc,
      Matrix.trace_mul_comm U.valᵀ, ← Matrix.mul_assoc Bᵀ B, Matrix.mul_assoc (Bᵀ * B)]
  have h2 : frobSq (U.inv * A) = ((A * Aᵀ) * (U.invᵀ * U.inv)).trace := by
    rw [frobSq_eq_trace_mul_transpose, Matrix.transpose_mul, Matrix.mul_assoc,
      Matrix.trace_mul_comm U.inv, ← Matrix.mul_assoc A Aᵀ, Matrix.mul_assoc (A * Aᵀ)]
  have hsq : frobSq (B * U.val - B * U.invᵀ) =
      frobSq (B * U.val) + frobSq (B * U.invᵀ) - 2 * frobSq B := by
    rw [frobSq_eq_trace_transpose_mul, Matrix.transpose_sub, Matrix.sub_mul, Matrix.mul_sub,
      Matrix.mul_sub, Matrix.trace_sub, Matrix.trace_sub, Matrix.trace_sub]
    have ht1 : ((B * U.val)ᵀ * (B * U.val)).trace = frobSq (B * U.val) :=
      (frobSq_eq_trace_transpose_mul _).symm
    have ht2 : ((B * U.invᵀ)ᵀ * (B * U.invᵀ)).trace = frobSq (B * U.invᵀ) :=
      (frobSq_eq_trace_transpose_mul _).symm
    have hc1 : ((B * U.val)ᵀ * (B * U.invᵀ)).trace = frobSq B := by
      rw [Matrix.transpose_mul, Matrix.mul_assoc, Matrix.trace_mul_comm U.valᵀ,
        ← Matrix.mul_assoc Bᵀ B, Matrix.mul_assoc (Bᵀ * B), ← Matrix.transpose_mul,
        U.val_inv, Matrix.transpose_one, Matrix.mul_one, ← frobSq_eq_trace_transpose_mul]
    have hc2 : ((B * U.invᵀ)ᵀ * (B * U.val)).trace = frobSq B := by
      rw [Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.mul_assoc,
        Matrix.trace_mul_comm U.inv, ← Matrix.mul_assoc Bᵀ B, Matrix.mul_assoc (Bᵀ * B),
        U.val_inv, Matrix.mul_one, ← frobSq_eq_trace_transpose_mul]
    rw [ht1, ht2, hc1, hc2]; ring
  have hBinv : frobSq (B * U.invᵀ) = frobSq (U.inv * A) := by
    rw [frobSq_eq_trace_transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose,
      Matrix.mul_assoc, Matrix.trace_mul_comm U.inv, ← Matrix.mul_assoc Bᵀ B,
      Matrix.mul_assoc (Bᵀ * B), hbal, ← h2]
  have hBA : frobSq B = frobSq A := by
    rw [frobSq_eq_trace_transpose_mul, hbal, ← frobSq_eq_trace_mul_transpose]
  unfold loraCost
  linarith [frobSq_nonneg (B * U.val - B * U.invᵀ)]

/-- Exact Srebro Frobenius-minus-nuclear-trace Pythagorean identity for any semi-orthogonal
`Uᵀ U = 1`, `Vᵀ V = 1`. -/
theorem frobenius_sum_sub_two_trace_identity {m r n k : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (U : Matrix (Fin m) (Fin k) ℝ) (V : Matrix (Fin n) (Fin k) ℝ)
    (hU : Uᵀ * U = 1) (hV : Vᵀ * V = 1) :
    loraCost B A - 2 * (Uᵀ * (B * A) * V).trace =
      frobSq (Uᵀ * B - Vᵀ * Aᵀ) + frobSq (B - U * (Uᵀ * B)) + frobSq (Aᵀ - V * (Vᵀ * Aᵀ)) := by
  have hPB : frobSq (B - U * (Uᵀ * B)) = frobSq B - frobSq (Uᵀ * B) := by
    rw [frobSq_eq_trace_transpose_mul, Matrix.transpose_sub, Matrix.sub_mul, Matrix.mul_sub,
      Matrix.mul_sub, Matrix.trace_sub, Matrix.trace_sub, Matrix.trace_sub]
    have h1 : (Bᵀ * B).trace = frobSq B := (frobSq_eq_trace_transpose_mul B).symm
    have h2 : (Bᵀ * (U * (Uᵀ * B))).trace = frobSq (Uᵀ * B) := by
      have htr : Bᵀ * U = (Uᵀ * B)ᵀ := by rw [Matrix.transpose_mul, Matrix.transpose_transpose]
      rw [← Matrix.mul_assoc Bᵀ U, htr, ← frobSq_eq_trace_transpose_mul]
    have h3 : ((U * (Uᵀ * B))ᵀ * B).trace = frobSq (Uᵀ * B) := by
      rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.mul_assoc,
        Matrix.mul_assoc]
      exact h2
    have h4 : ((U * (Uᵀ * B))ᵀ * (U * (Uᵀ * B))).trace = frobSq (Uᵀ * B) := by
      rw [Matrix.transpose_mul, Matrix.mul_assoc, ← Matrix.mul_assoc Uᵀ U, hU, Matrix.one_mul]
      exact (frobSq_eq_trace_transpose_mul (Uᵀ * B)).symm
    rw [h1, h2, h3, h4]; ring
  have hPA : frobSq (Aᵀ - V * (Vᵀ * Aᵀ)) = frobSq A - frobSq (Vᵀ * Aᵀ) := by
    rw [frobSq_eq_trace_transpose_mul, Matrix.transpose_sub, Matrix.sub_mul, Matrix.mul_sub,
      Matrix.mul_sub, Matrix.trace_sub, Matrix.trace_sub, Matrix.trace_sub]
    have h1 : ((Aᵀ)ᵀ * Aᵀ).trace = frobSq A := by
      rw [← frobSq_eq_trace_transpose_mul, frobSq_transpose]
    have h2 : ((Aᵀ)ᵀ * (V * (Vᵀ * Aᵀ))).trace = frobSq (Vᵀ * Aᵀ) := by
      have htr : (Aᵀ)ᵀ * V = (Vᵀ * Aᵀ)ᵀ := by
        rw [Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.transpose_transpose]
      rw [← Matrix.mul_assoc (Aᵀ)ᵀ V, htr, ← frobSq_eq_trace_transpose_mul]
    have h3 : ((V * (Vᵀ * Aᵀ))ᵀ * Aᵀ).trace = frobSq (Vᵀ * Aᵀ) := by
      rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.mul_assoc,
        Matrix.mul_assoc]
      exact h2
    have h4 : ((V * (Vᵀ * Aᵀ))ᵀ * (V * (Vᵀ * Aᵀ))).trace = frobSq (Vᵀ * Aᵀ) := by
      rw [Matrix.transpose_mul, Matrix.mul_assoc, ← Matrix.mul_assoc Vᵀ V, hV, Matrix.one_mul]
      exact (frobSq_eq_trace_transpose_mul (Vᵀ * Aᵀ)).symm
    rw [h1, h2, h3, h4]; ring
  have hD : frobSq (Uᵀ * B - Vᵀ * Aᵀ) =
      frobSq (Uᵀ * B) + frobSq (Vᵀ * Aᵀ) - 2 * (Uᵀ * (B * A) * V).trace := by
    rw [frobSq_eq_trace_transpose_mul, Matrix.transpose_sub, Matrix.sub_mul, Matrix.mul_sub,
      Matrix.mul_sub, Matrix.trace_sub, Matrix.trace_sub, Matrix.trace_sub]
    have h1 : ((Uᵀ * B)ᵀ * (Uᵀ * B)).trace = frobSq (Uᵀ * B) :=
      (frobSq_eq_trace_transpose_mul _).symm
    have h2 : ((Vᵀ * Aᵀ)ᵀ * (Vᵀ * Aᵀ)).trace = frobSq (Vᵀ * Aᵀ) :=
      (frobSq_eq_trace_transpose_mul _).symm
    have h3 : ((Uᵀ * B)ᵀ * (Vᵀ * Aᵀ)).trace = (Uᵀ * (B * A) * V).trace := by
      rw [← Matrix.trace_transpose, Matrix.transpose_mul, Matrix.transpose_transpose,
        Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.transpose_transpose,
        Matrix.trace_mul_comm]
      simp only [Matrix.mul_assoc]
    have h4 : ((Vᵀ * Aᵀ)ᵀ * (Uᵀ * B)).trace = (Uᵀ * (B * A) * V).trace := by
      rw [← Matrix.trace_transpose, Matrix.transpose_mul, Matrix.transpose_transpose]
      exact h3
    rw [h1, h2, h3, h4]; ring
  unfold loraCost
  linarith

theorem lora_zero_leakage_iff_A_zero_leakage {m r n p : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (K₀ : Matrix (Fin n) (Fin p) ℝ)
    (hinj : ∀ v : Fin r → ℝ, B.mulVec v = 0 → v = 0) :
    B * A * K₀ = 0 ↔ A * K₀ = 0 := by
  constructor
  · intro h
    ext k j
    have hv : B.mulVec (fun i => (A * K₀) i j) = 0 := by
      ext r'
      have hr := congrFun (congrFun h r') j
      rw [Matrix.mul_assoc] at hr
      simpa [Matrix.mulVec, dotProduct, Matrix.mul_apply] using hr
    exact congrFun (hinj _ hv) k
  · intro h
    rw [Matrix.mul_assoc, h, Matrix.mul_zero]

theorem lora_zero_leakage_gauge_invariant {r n p : ℕ}
    (A : Matrix (Fin r) (Fin n) ℝ) (K₀ : Matrix (Fin n) (Fin p) ℝ)
    (U : (Matrix (Fin r) (Fin r) ℝ)ˣ) :
    (U.inv * A) * K₀ = 0 ↔ A * K₀ = 0 := by
  constructor
  · intro h
    calc A * K₀ = 1 * (A * K₀) := (Matrix.one_mul _).symm
      _ = (U.val * U.inv) * (A * K₀) := by rw [U.val_inv]
      _ = U.val * ((U.inv * A) * K₀) := by simp only [Matrix.mul_assoc]
      _ = 0 := by rw [h, Matrix.mul_zero]
  · intro h
    rw [Matrix.mul_assoc, h, Matrix.mul_zero]

theorem finrank_range_add_le {E₀ E₁ : Type*}
    [AddCommGroup E₀] [Module ℝ E₀] [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    (f g : E₀ →ₗ[ℝ] E₁) :
    Module.finrank ℝ (LinearMap.range (f + g)) ≤
      Module.finrank ℝ (LinearMap.range f) + Module.finrank ℝ (LinearMap.range g) := by
  have hsub : LinearMap.range (f + g) ≤ LinearMap.range f ⊔ LinearMap.range g := by
    rintro y ⟨x, rfl⟩; exact Submodule.add_mem_sup ⟨x, rfl⟩ ⟨x, rfl⟩
  have h1 := Submodule.finrank_mono hsub
  have h2 := Submodule.finrank_sup_add_finrank_inf_eq (LinearMap.range f) (LinearMap.range g)
  omega

theorem range_neg_eq {E₀ E₁ : Type*} [AddCommGroup E₀] [Module ℝ E₀]
    [AddCommGroup E₁] [Module ℝ E₁] (Δ : E₀ →ₗ[ℝ] E₁) :
    LinearMap.range (-Δ) = LinearMap.range Δ := by
  ext y; constructor
  · rintro ⟨x, rfl⟩; exact ⟨-x, by simp⟩
  · rintro ⟨x, rfl⟩; exact ⟨-x, by simp⟩

theorem linear_rank_change_le {E₀ E₁ : Type*}
    [AddCommGroup E₀] [Module ℝ E₀] [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    (f g : E₀ →ₗ[ℝ] E₁) :
    |(Module.finrank ℝ (LinearMap.range g) : ℤ) - (Module.finrank ℝ (LinearMap.range f) : ℤ)| ≤
      (Module.finrank ℝ (LinearMap.range (g - f)) : ℤ) := by
  have h1 : Module.finrank ℝ (LinearMap.range g) ≤
      Module.finrank ℝ (LinearMap.range f) + Module.finrank ℝ (LinearMap.range (g - f)) := by
    have heq : g = f + (g - f) := (add_sub_cancel f g).symm
    conv_lhs => rw [heq]
    exact finrank_range_add_le f (g - f)
  have h2 : Module.finrank ℝ (LinearMap.range f) ≤
      Module.finrank ℝ (LinearMap.range g) + Module.finrank ℝ (LinearMap.range (g - f)) := by
    have heq : f = g + (-(g - f)) := by abel
    have hle := finrank_range_add_le g (-(g - f))
    rw [← heq, range_neg_eq] at hle
    exact hle
  rw [abs_le]; omega

theorem linear_cokernel_rank_change_le {E₀ E₁ : Type*}
    [AddCommGroup E₀] [Module ℝ E₀] [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    (δ δ' : E₀ →ₗ[ℝ] E₁) :
    |(Module.finrank ℝ (E₁ ⧸ LinearMap.range δ') : ℤ) -
        (Module.finrank ℝ (E₁ ⧸ LinearMap.range δ) : ℤ)| ≤
      (Module.finrank ℝ (LinearMap.range (δ' - δ)) : ℤ) := by
  have hq := Submodule.finrank_quotient_add_finrank (LinearMap.range δ)
  have hq' := Submodule.finrank_quotient_add_finrank (LinearMap.range δ')
  have hrc := linear_rank_change_le δ δ'
  have hdiff : (Module.finrank ℝ (E₁ ⧸ LinearMap.range δ') : ℤ) -
      (Module.finrank ℝ (E₁ ⧸ LinearMap.range δ) : ℤ) =
      -((Module.finrank ℝ (LinearMap.range δ') : ℤ) -
        (Module.finrank ℝ (LinearMap.range δ) : ℤ)) := by omega
  rw [hdiff, abs_neg]; exact hrc

theorem finrank_range_comp_le_intermediate {E₀ E₁ : Type*}
    [AddCommGroup E₀] [Module ℝ E₀] [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    (r : ℕ) (B : (Fin r → ℝ) →ₗ[ℝ] E₁) (A : E₀ →ₗ[ℝ] (Fin r → ℝ)) :
    Module.finrank ℝ (LinearMap.range (B.comp A)) ≤ r := by
  have h1 := Submodule.finrank_mono (show LinearMap.range (B.comp A) ≤ LinearMap.range B from
    fun _ ⟨x, hx⟩ => hx ▸ ⟨A x, rfl⟩)
  have h2 := LinearMap.finrank_range_add_finrank_ker B
  rw [Module.finrank_fin_fun] at h2; omega

theorem lora_rank_r_H1_change_le {E₀ E₁ : Type*}
    [AddCommGroup E₀] [Module ℝ E₀] [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    {r : ℕ} (δ δ' : E₀ →ₗ[ℝ] E₁)
    (A : E₀ →ₗ[ℝ] (Fin r → ℝ)) (B : (Fin r → ℝ) →ₗ[ℝ] E₁)
    (hfac : δ' - δ = B.comp A) :
    |(Module.finrank ℝ (E₁ ⧸ LinearMap.range δ') : ℤ) -
        (Module.finrank ℝ (E₁ ⧸ LinearMap.range δ) : ℤ)| ≤ (r : ℤ) := by
  have h1 := linear_cokernel_rank_change_le δ δ'
  have hr : (Module.finrank ℝ (LinearMap.range (δ' - δ)) : ℤ) ≤ (r : ℤ) := by
    exact_mod_cast (hfac ▸ finrank_range_comp_le_intermediate r B A)
  exact le_trans h1 hr

theorem lora_rank_r_obstruction_survives {E₀ E₁ : Type*}
    [AddCommGroup E₀] [Module ℝ E₀] [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    {r : ℕ} (δ δ' : E₀ →ₗ[ℝ] E₁)
    (A : E₀ →ₗ[ℝ] (Fin r → ℝ)) (B : (Fin r → ℝ) →ₗ[ℝ] E₁)
    (hfac : δ' - δ = B.comp A)
    (hgt : r < Module.finrank ℝ (E₁ ⧸ LinearMap.range δ)) :
    0 < Module.finrank ℝ (E₁ ⧸ LinearMap.range δ') ∧
      Module.finrank ℝ (E₁ ⧸ LinearMap.range δ) - r ≤
        Module.finrank ℝ (E₁ ⧸ LinearMap.range δ') := by
  have hcap := (abs_le.mp (lora_rank_r_H1_change_le δ δ' A B hfac)).1
  omega

theorem lora_matrix_cokernel_cap {m r n : ℕ}
    (W : Matrix (Fin m) (Fin n) ℝ)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    |(Module.finrank ℝ ((Fin m → ℝ) ⧸ LinearMap.range (Matrix.toLin' (W + B * A))) : ℤ) -
        (Module.finrank ℝ ((Fin m → ℝ) ⧸ LinearMap.range (Matrix.toLin' W)) : ℤ)| ≤ (r : ℤ) := by
  apply lora_rank_r_H1_change_le (Matrix.toLin' W) (Matrix.toLin' (W + B * A))
    (Matrix.toLin' A) (Matrix.toLin' B)
  rw [map_add, add_sub_cancel_left, Matrix.toLin'_mul]

/-! ### 0.2 RMSNorm / Pre-Norm Vector Normalization & Angular-Drift Bounds -/

section NormVecFoundations

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- RMSNorm denominator `σ(z) = √(ε + ‖z‖² / D)`. -/
noncomputable def normScale (D eps : ℝ) (z : E) : ℝ :=
  Real.sqrt (eps + ‖z‖ ^ 2 / D)

/-- RMSNorm vector map `n(z) = σ(z)⁻¹ • z`. -/
noncomputable def normVec (D eps : ℝ) (z : E) : E :=
  (normScale D eps z)⁻¹ • z

omit [InnerProductSpace ℝ E] in
theorem normScale_pos {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (z : E) :
    0 < normScale D eps z := by
  unfold normScale
  exact Real.sqrt_pos.mpr (by positivity)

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

theorem norm_normVec_le_sqrt {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (z : E) :
    ‖normVec D eps z‖ ≤ Real.sqrt D := by
  unfold normVec
  rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr (normScale_pos hD heps z))]
  have hpos : 0 < normScale D eps z := normScale_pos hD heps z
  rw [inv_mul_le_iff₀ hpos]
  have hsq : ‖z‖ ^ 2 ≤ (normScale D eps z * Real.sqrt D) ^ 2 := by
    rw [mul_pow, normScale_sq hD heps.le z, Real.sq_sqrt hD.le, add_mul, div_mul_cancel₀ _ hD.ne']
    nlinarith [mul_pos heps hD]
  nlinarith [norm_nonneg z, mul_nonneg hpos.le (Real.sqrt_nonneg D)]

/-- Sharp two-point Lipschitz bound for `normVec`:
`‖n(x) - n(y)‖ ≤ ‖x - y‖ / min (σ(x)) (σ(y))`. -/
theorem normVec_two_point_lipschitz {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x y : E) :
    ‖normVec D eps x - normVec D eps y‖ ≤
      ‖x - y‖ / min (normScale D eps x) (normScale D eps y) := by
  suffices hsym : ∀ a b : E, ‖a‖ ≤ ‖b‖ →
      ‖normVec D eps a - normVec D eps b‖ ≤ ‖a - b‖ / normScale D eps a by
    rcases le_total ‖x‖ ‖y‖ with hxy | hyx
    · have hs : normScale D eps x ≤ normScale D eps y :=
        Real.sqrt_le_sqrt (by
          have : ‖x‖ ^ 2 ≤ ‖y‖ ^ 2 := by nlinarith [norm_nonneg x]
          linarith [div_le_div_of_nonneg_right this hD.le])
      rw [min_eq_left hs]
      exact hsym x y hxy
    · have hs : normScale D eps y ≤ normScale D eps x :=
        Real.sqrt_le_sqrt (by
          have : ‖y‖ ^ 2 ≤ ‖x‖ ^ 2 := by nlinarith [norm_nonneg y]
          linarith [div_le_div_of_nonneg_right this hD.le])
      rw [min_eq_right hs, norm_sub_rev (normVec D eps x), norm_sub_rev x]
      exact hsym y x hyx
  intro a b hab
  set sa := normScale D eps a
  set sb := normScale D eps b
  have hsa : 0 < sa := normScale_pos hD heps a
  have hsb : 0 < sb := normScale_pos hD heps b
  have hsab : sa ≤ sb := Real.sqrt_le_sqrt (by
    have : ‖a‖ ^ 2 ≤ ‖b‖ ^ 2 := by nlinarith [norm_nonneg a]
    linarith [div_le_div_of_nonneg_right this hD.le])
  have h_eq : normVec D eps a - normVec D eps b =
      sa⁻¹ • (a - b) + (sa⁻¹ - sb⁻¹) • b := by
    unfold normVec
    rw [smul_sub, sub_smul]
    abel
  have hsq : ‖normVec D eps a - normVec D eps b‖ ^ 2 ≤ (‖a - b‖ / sa) ^ 2 := by
    rw [h_eq, norm_add_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
      abs_of_pos (inv_pos.mpr hsa), abs_of_nonneg (sub_nonneg.mpr (inv_anti₀ hsa hsab)),
      real_inner_smul_left, real_inner_smul_right, div_pow, mul_pow, mul_pow,
      show ‖a - b‖ ^ 2 / sa ^ 2 = sa⁻¹ ^ 2 * ‖a - b‖ ^ 2 by field_simp [hsa.ne']]
    have hinner_id : 2 * inner ℝ (a - b) b = ‖a‖ ^ 2 - ‖b‖ ^ 2 - ‖a - b‖ ^ 2 := by
      have h := norm_sub_sq_real a b
      rw [inner_sub_left, real_inner_self_eq_norm_sq]
      linarith
    have hrem_nonpos :
        2 * (sa⁻¹ * ((sa⁻¹ - sb⁻¹) * inner ℝ (a - b) b)) + (sa⁻¹ - sb⁻¹) ^ 2 * ‖b‖ ^ 2 ≤ 0 := by
      have h1 : 2 * (sa⁻¹ * ((sa⁻¹ - sb⁻¹) * inner ℝ (a - b) b)) =
          sa⁻¹ * (sa⁻¹ - sb⁻¹) * (‖a‖ ^ 2 - ‖b‖ ^ 2 - ‖a - b‖ ^ 2) := by
        linear_combination (sa⁻¹ * (sa⁻¹ - sb⁻¹)) * hinner_id
      rw [h1]
      have hkey : sb * ‖a‖ ^ 2 ≤ sa * ‖b‖ ^ 2 := by
        have hba2 : ‖a‖ ^ 2 ≤ ‖b‖ ^ 2 := by nlinarith [norm_nonneg a]
        have hkey_sq : (sb * ‖a‖ ^ 2) ^ 2 ≤ (sa * ‖b‖ ^ 2) ^ 2 := by
          rw [mul_pow, mul_pow, normScale_sq hD heps.le a, normScale_sq hD heps.le b]
          have hfact :
              (eps + ‖a‖ ^ 2 / D) * (‖b‖ ^ 2) ^ 2 - (eps + ‖b‖ ^ 2 / D) * (‖a‖ ^ 2) ^ 2 =
                eps * ((‖b‖ ^ 2) ^ 2 - (‖a‖ ^ 2) ^ 2) +
                  (‖a‖ ^ 2 * ‖b‖ ^ 2 / D) * (‖b‖ ^ 2 - ‖a‖ ^ 2) := by ring
          have ht1 : 0 ≤ eps * ((‖b‖ ^ 2) ^ 2 - (‖a‖ ^ 2) ^ 2) :=
            mul_nonneg heps.le (by nlinarith [sq_nonneg ‖a‖, sq_nonneg ‖b‖])
          have ht2 : 0 ≤ (‖a‖ ^ 2 * ‖b‖ ^ 2 / D) * (‖b‖ ^ 2 - ‖a‖ ^ 2) :=
            mul_nonneg (div_nonneg (mul_nonneg (sq_nonneg _) (sq_nonneg _)) hD.le) (by linarith)
          linarith
        nlinarith [mul_nonneg hsb.le (sq_nonneg ‖a‖), mul_nonneg hsa.le (sq_nonneg ‖b‖)]
      have halg :
          sa⁻¹ * (sa⁻¹ - sb⁻¹) * (‖a‖ ^ 2 - ‖b‖ ^ 2 - ‖a - b‖ ^ 2) + (sa⁻¹ - sb⁻¹) ^ 2 * ‖b‖ ^ 2 =
            (sa⁻¹ - sb⁻¹) * (sa⁻¹ * sb⁻¹) * (sb * ‖a‖ ^ 2 - sa * ‖b‖ ^ 2) -
              sa⁻¹ * (sa⁻¹ - sb⁻¹) * ‖a - b‖ ^ 2 := by
        field_simp [hsa.ne', hsb.ne']; ring
      rw [halg]
      have hfac1 : 0 ≤ (sa⁻¹ - sb⁻¹) * (sa⁻¹ * sb⁻¹) :=
        mul_nonneg (sub_nonneg.mpr (inv_anti₀ hsa hsab))
          (mul_nonneg (inv_pos.mpr hsa).le (inv_pos.mpr hsb).le)
      have hfac2 : 0 ≤ sa⁻¹ * (sa⁻¹ - sb⁻¹) * ‖a - b‖ ^ 2 :=
        mul_nonneg (mul_nonneg (inv_pos.mpr hsa).le (sub_nonneg.mpr (inv_anti₀ hsa hsab)))
          (sq_nonneg _)
      nlinarith
    linarith
  nlinarith [norm_nonneg (normVec D eps a - normVec D eps b), div_nonneg (norm_nonneg (a - b)) hsa.le]

theorem normVec_global_lipschitz {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x y : E) :
    ‖normVec D eps x - normVec D eps y‖ ≤ ‖x - y‖ / Real.sqrt eps := by
  have h1 := normVec_two_point_lipschitz hD heps x y
  have hmin : Real.sqrt eps ≤ min (normScale D eps x) (normScale D eps y) :=
    le_min (Real.sqrt_le_sqrt (by linarith [div_nonneg (sq_nonneg ‖x‖) hD.le]))
      (Real.sqrt_le_sqrt (by linarith [div_nonneg (sq_nonneg ‖y‖) hD.le]))
  exact le_trans h1 (div_le_div_of_nonneg_left (norm_nonneg _) (Real.sqrt_pos.mpr heps) hmin)

theorem prenorm_step_angular_drift_le {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (x : ℕ → E) (f : ℕ → E → E) (B : ℕ → ℝ) (ℓ : ℕ)
    (hstep : x (ℓ + 1) = x ℓ + f ℓ (normVec D eps (x ℓ)))
    (hb : ‖f ℓ (normVec D eps (x ℓ))‖ ≤ B ℓ) :
    ‖normVec D eps (x (ℓ + 1)) - normVec D eps (x ℓ)‖ ≤
      B ℓ / min (normScale D eps (x ℓ)) (normScale D eps (x (ℓ + 1))) := by
  have hlip := normVec_two_point_lipschitz hD heps (x (ℓ + 1)) (x ℓ)
  have hdiff : x (ℓ + 1) - x ℓ = f ℓ (normVec D eps (x ℓ)) := by rw [hstep]; abel
  have hmin_pos : 0 < min (normScale D eps (x ℓ)) (normScale D eps (x (ℓ + 1))) :=
    lt_min (normScale_pos hD heps _) (normScale_pos hD heps _)
  rw [min_comm (normScale D eps (x (ℓ + 1))) (normScale D eps (x ℓ)), hdiff] at hlip
  exact le_trans hlip (div_le_div_of_nonneg_right hb hmin_pos.le)

/-- `1 / R_ℓ` angular-inertia suppression for normalized residual steps. -/
theorem prenorm_step_angular_drift_inv_radius {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (x : ℕ → E) (f : ℕ → E → E) (B R : ℕ → ℝ) (ℓ : ℕ)
    (hstep : x (ℓ + 1) = x ℓ + f ℓ (normVec D eps (x ℓ)))
    (hb : ‖f ℓ (normVec D eps (x ℓ))‖ ≤ B ℓ)
    (hRpos : 0 < R ℓ) (hR0 : R ℓ ≤ ‖x ℓ‖) (hR1 : R ℓ ≤ ‖x (ℓ + 1)‖) :
    ‖normVec D eps (x (ℓ + 1)) - normVec D eps (x ℓ)‖ ≤ Real.sqrt D * B ℓ / R ℓ := by
  have h1 := prenorm_step_angular_drift_le hD heps x f B ℓ hstep hb
  have hB0 : 0 ≤ B ℓ := le_trans (norm_nonneg _) hb
  have hscale_ge : ∀ z : E, R ℓ ≤ ‖z‖ → R ℓ / Real.sqrt D ≤ normScale D eps z := by
    intro z hz
    unfold normScale
    rw [Real.le_sqrt (by positivity) (by positivity)]
    have hsq : (R ℓ) ^ 2 ≤ ‖z‖ ^ 2 := pow_le_pow_left₀ hRpos.le hz 2
    rw [div_pow, Real.sq_sqrt hD.le]
    have hdiv : (R ℓ) ^ 2 / D ≤ ‖z‖ ^ 2 / D := div_le_div_of_nonneg_right hsq hD.le
    linarith
  have hmin_ge : R ℓ / Real.sqrt D ≤ min (normScale D eps (x ℓ)) (normScale D eps (x (ℓ + 1))) :=
    le_min (hscale_ge _ hR0) (hscale_ge _ hR1)
  have hpos : 0 < R ℓ / Real.sqrt D := div_pos hRpos (Real.sqrt_pos.mpr hD)
  calc ‖normVec D eps (x (ℓ + 1)) - normVec D eps (x ℓ)‖
      ≤ B ℓ / min (normScale D eps (x ℓ)) (normScale D eps (x (ℓ + 1))) := h1
    _ ≤ B ℓ / (R ℓ / Real.sqrt D) := div_le_div_of_nonneg_left hB0 hpos hmin_ge
    _ = Real.sqrt D * B ℓ / R ℓ := by field_simp [(Real.sqrt_pos.mpr hD).ne', hRpos.ne']

/-- Orthogonal centering projection `C_h(v) = v - ⟨h, v⟩ • h`. -/
def centerProj (h : E) : E →ₗ[ℝ] E where
  toFun v := v - (inner ℝ h v) • h
  map_add' x y := by rw [inner_add_right, add_smul]; abel
  map_smul' r x := by simp only [RingHom.id_apply, real_inner_smul_right, smul_sub, mul_smul]

/-- Pre-norm normalized vector `x ↦ Γ (normVec D eps (C x))`. -/
noncomputable def prenormVec (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (x : E) : E :=
  Γ (normVec D eps (C x))

theorem prenormVec_eq_inv_scale_smul (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (x : E) :
    prenormVec D eps C Γ x = (normScale D eps (C x))⁻¹ • Γ (C x) := by
  unfold prenormVec normVec; rw [map_smul]

theorem prenormVec_neg (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (x : E) :
    prenormVec D eps C Γ (-x) = -prenormVec D eps C Γ x := by
  unfold prenormVec; rw [map_neg, normVec_neg, map_neg]

end NormVecFoundations

/-! ### 0.3 Unit-Sum Gated Linear Units, Parity Collapse & AM-GM Gauge Cost -/

section GLUFoundations

/-- A gate function `ψ : ℝ → ℝ` satisfies the unit-sum parity law `ψ z + ψ (-z) = 1`. -/
def UnitSumGate (ψ : ℝ → ℝ) : Prop :=
  ∀ z : ℝ, ψ z + ψ (-z) = 1

/-- The gated activation `z ↦ z * ψ z`. -/
def gatedAct (ψ : ℝ → ℝ) (z : ℝ) : ℝ :=
  z * ψ z

/-- Logistic sigmoid gate `σ(z) = (1 + exp (-z))⁻¹`. -/
noncomputable def sigmoid (z : ℝ) : ℝ :=
  (1 + Real.exp (-z))⁻¹

theorem unitSumGate_sigmoid : UnitSumGate sigmoid := by
  intro z
  unfold sigmoid
  rw [neg_neg, Real.exp_neg]
  have he : Real.exp z ≠ 0 := Real.exp_ne_zero z
  have h1 : 1 + Real.exp z ≠ 0 := by positivity
  have h2 : 1 + (Real.exp z)⁻¹ ≠ 0 := by positivity
  field_simp; ring

/-- Single gated linear unit neuron write `x ↦ (act ⟨w, x⟩ * ⟨u, x⟩) • d`. -/
def gluWrite {U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    (act : ℝ → ℝ) (w u : U) (d : D) (x : U) : D :=
  (act (inner ℝ w x) * inner ℝ u x) • d

/-- Single quadratic bilinear neuron `x ↦ (⟨w, x⟩ * ⟨u, x⟩) • d`. -/
def bilinearUnit {U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    (w u : U) (d : D) (x : U) : D :=
  (inner ℝ w x * inner ℝ u x) • d

/-- Multi-neuron gated linear unit MLP over a finite index set `s`. -/
def gluMLP {J U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    (s : Finset J) (act : ℝ → ℝ) (w u : J → U) (d : J → D) (x : U) : D :=
  ∑ j ∈ s, gluWrite act (w j) (u j) (d j) x

/-- Multi-neuron quadratic bilinear MLP over a finite index set `s`. -/
def bilinearMLP {J U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    (s : Finset J) (w u : J → U) (d : J → D) (x : U) : D :=
  ∑ j ∈ s, bilinearUnit (w j) (u j) (d j) x

theorem glu_even_eq_bilinear {J U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u : J → U) (d : J → D) (x : U) :
    gluMLP s (gatedAct ψ) w u d x + gluMLP s (gatedAct ψ) w u d (-x) =
      bilinearMLP s w u d x := by
  unfold gluMLP bilinearMLP
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun j _ => ?_
  unfold gluWrite gatedAct bilinearUnit
  rw [inner_neg_right, inner_neg_right, ← add_smul]
  congr 1
  linear_combination (inner ℝ (w j) x * inner ℝ (u j) x) * hψ (inner ℝ (w j) x)

theorem bilinearMLP_smul {J U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    (s : Finset J) (w u : J → U) (d : J → D) (t : ℝ) (x : U) :
    bilinearMLP s w u d (t • x) = (t ^ 2) • bilinearMLP s w u d x := by
  unfold bilinearMLP bilinearUnit
  rw [Finset.smul_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_right, real_inner_smul_right, smul_smul]
  congr 1; ring

theorem gluMLP_gauge_invariant {J U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    (s : Finset J) (act : ℝ → ℝ) (w u : J → U) (d : J → D)
    (α : J → ℝ) (hα : ∀ j ∈ s, α j ≠ 0) (x : U) :
    gluMLP s act w (fun j => α j • u j) (fun j => (α j)⁻¹ • d j) x =
      gluMLP s act w u d x := by
  unfold gluMLP gluWrite
  refine Finset.sum_congr rfl fun j hj => ?_
  have hne : α j ≠ 0 := hα j hj
  rw [real_inner_smul_left, smul_smul]
  congr 1
  field_simp

/-- Squared Euclidean edit cost of a coupled `(Δu, Δd)` edit in gauge `α`. -/
noncomputable def gaugeEditCost {U D : Type*} [NormedAddCommGroup U] [NormedSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    (α : ℝ) (Δu : U) (Δd : D) : ℝ :=
  ‖α • Δu‖ ^ 2 + ‖α⁻¹ • Δd‖ ^ 2

theorem gaugeEditCost_eq_min_iff_balanced {U D : Type*} [NormedAddCommGroup U] [NormedSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    {α : ℝ} (hα : α ≠ 0) (Δu : U) (Δd : D) :
    gaugeEditCost α Δu Δd = 2 * (‖Δu‖ * ‖Δd‖) ↔ ‖α • Δu‖ = ‖α⁻¹ • Δd‖ := by
  have hprod : ‖α • Δu‖ * ‖α⁻¹ • Δd‖ = ‖Δu‖ * ‖Δd‖ := by
    rw [norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs, abs_inv]
    have hab : |α| ≠ 0 := abs_ne_zero.mpr hα
    field_simp
  have hid : gaugeEditCost α Δu Δd = 2 * (‖Δu‖ * ‖Δd‖) + (‖α • Δu‖ - ‖α⁻¹ • Δd‖) ^ 2 := by
    unfold gaugeEditCost
    nlinarith [hprod]
  rw [hid]
  exact ⟨fun h => sub_eq_zero.mp (sq_eq_zero_iff.mp (by linarith)),
    fun h => by rw [h, sub_self, zero_pow two_ne_zero, add_zero]⟩

/-- Pre-norm GLU residual block `B(x) = x + GLU(Γ (normVec D eps (C x)))`. -/
noncomputable def prenormGLUResidual {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (s : Finset J)
    (act : ℝ → ℝ) (w u d : J → E) (x : E) : E :=
  x + gluMLP s act w u d (prenormVec D eps C Γ x)

/-- Canonical odd part `O(x) = (1 / 2) • (f(x) - f(-x))`. -/
noncomputable def oddPart {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (f : E → E) (x : E) : E :=
  (1 / 2 : ℝ) • (f x - f (-x))

/-- Canonical even part `E(x) = (1 / 2) • (f(x) + f(-x))`. -/
noncomputable def evenPart {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (f : E → E) (x : E) : E :=
  (1 / 2 : ℝ) • (f x + f (-x))

theorem parity_decomposition {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (f : E → E) (x : E) :
    f x = oddPart f x + evenPart f x ∧ f (-x) = evenPart f x - oddPart f x := by
  unfold oddPart evenPart
  constructor
  · rw [← smul_add]
    have h : (f x - f (-x)) + (f x + f (-x)) = (2 : ℝ) • f x := by rw [two_smul]; abel
    rw [h, smul_smul]; norm_num
  · rw [← smul_sub]
    have h : (f x + f (-x)) - (f x - f (-x)) = (2 : ℝ) • f (-x) := by rw [two_smul]; abel
    rw [h, smul_smul]; norm_num

theorem prenorm_glu_residual_antipodal_collapse {J E : Type*}
    [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps)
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

theorem depth2_two_glu_blocks_radical_free {J₁ J₂ E : Type*}
    [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {D₁ eps₁ D₂ eps₂ : ℝ} (hD₁ : 0 < D₁) (heps₁ : 0 ≤ eps₁) (hD₂ : 0 < D₂) (heps₂ : 0 ≤ eps₂)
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
  have hB1_sum : B₁ x + B₁ (-x) =
      (eps₁ + ‖C₁ x‖ ^ 2 / D₁)⁻¹ • bilinearMLP s₁ w₁ u₁ d₁ (Γ₁ (C₁ x)) :=
    prenorm_glu_residual_antipodal_collapse hD₁ heps₁ C₁ Γ₁ s₁ hψ₁ w₁ u₁ d₁ x
  have hC₂_even : C₂ (evenPart B₁ x) = 0 := by
    unfold evenPart
    rw [hB1_sum, map_smul, map_smul, hzero, smul_zero, smul_zero]
  obtain ⟨hpos, hneg⟩ := parity_decomposition B₁ x
  have hCpos : C₂ (B₁ x) = C₂ (oddPart B₁ x) := by rw [hpos, map_add, hC₂_even, add_zero]
  have hCneg : C₂ (B₁ (-x)) = -C₂ (oddPart B₁ x) := by rw [hneg, map_sub, hC₂_even, zero_sub]
  have hpv_pos : prenormVec D₂ eps₂ C₂ Γ₂ (B₁ x) = prenormVec D₂ eps₂ C₂ Γ₂ (oddPart B₁ x) := by
    unfold prenormVec; rw [hCpos]
  have hpv_neg : prenormVec D₂ eps₂ C₂ Γ₂ (B₁ (-x)) = -prenormVec D₂ eps₂ C₂ Γ₂ (oddPart B₁ x) := by
    unfold prenormVec; rw [hCneg, normVec_neg, map_neg]
  change (B₁ x + gluMLP s₂ (gatedAct ψ₂) w₂ u₂ d₂ (prenormVec D₂ eps₂ C₂ Γ₂ (B₁ x))) +
      (B₁ (-x) + gluMLP s₂ (gatedAct ψ₂) w₂ u₂ d₂ (prenormVec D₂ eps₂ C₂ Γ₂ (B₁ (-x)))) = _
  have hre :
      (B₁ x + gluMLP s₂ (gatedAct ψ₂) w₂ u₂ d₂ (prenormVec D₂ eps₂ C₂ Γ₂ (B₁ x))) +
        (B₁ (-x) + gluMLP s₂ (gatedAct ψ₂) w₂ u₂ d₂ (prenormVec D₂ eps₂ C₂ Γ₂ (B₁ (-x)))) =
      (B₁ x + B₁ (-x)) +
        (gluMLP s₂ (gatedAct ψ₂) w₂ u₂ d₂ (prenormVec D₂ eps₂ C₂ Γ₂ (oddPart B₁ x)) +
          gluMLP s₂ (gatedAct ψ₂) w₂ u₂ d₂ (-prenormVec D₂ eps₂ C₂ Γ₂ (oddPart B₁ x))) := by
    rw [hpv_pos, hpv_neg]; abel
  rw [hre, hB1_sum, glu_even_eq_bilinear s₂ hψ₂, prenormVec_eq_inv_scale_smul, bilinearMLP_smul,
    inv_pow, normScale_sq hD₂ heps₂]

end GLUFoundations

/-! ### 0.4 Fixed-Fan Cancellation Condition Number, Gram-KKT & Welch Frame Primitives -/

/-- Net signed margin `M = ∑_{i ∈ s} f_i`. -/
def fanMargin {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, f i

/-- Gross fan mass `G = ∑_{i ∈ s} |f_i|`. -/
def grossMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, |f i|

/-- Gross-to-net condition number `κ = G / M`. -/
noncomputable def kappa {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  grossMass s f / fanMargin s f

/-- Sharp coordinatewise-relative flip radius `r* = κ⁻¹ = M / G`. -/
noncomputable def flipRadius {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  (kappa s f)⁻¹

/-- Gram matrix `G_{ij} = ⟨r_i, r_j⟩` of a finite family of constraint rows. -/
noncomputable def gramMatrix {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {K : ℕ} (r : Fin K → E) : Matrix (Fin K) (Fin K) ℝ :=
  fun i j => inner ℝ (r i) (r j)

/-- Primal feasibility `⟨r_k, u⟩ ≥ h_k`. -/
def IsFeasible {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {K : ℕ} (r : Fin K → E) (h : Fin K → ℝ) (u : E) : Prop :=
  ∀ k : Fin K, h k ≤ inner ℝ (r k) u

/-- Dual synthesis `u* = ∑_k λ_k r_k`. -/
def gramSynthesize {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {K : ℕ} (r : Fin K → E) (lam : Fin K → ℝ) : E :=
  ∑ k : Fin K, lam k • r k

/-- Exact Gram-only KKT certificate: dual nonnegativity, primal feasibility, complementary slackness. -/
structure IsKKTCertificate {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {K : ℕ} (r : Fin K → E) (h : Fin K → ℝ) (lam : Fin K → ℝ) : Prop where
  dualNonneg : ∀ k : Fin K, 0 ≤ lam k
  primalFeasible : ∀ k : Fin K, h k ≤ (gramMatrix r).mulVec lam k
  compSlack : ∀ k : Fin K, lam k * ((gramMatrix r).mulVec lam k - h k) = 0

theorem inner_row_gramSynthesize {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {K : ℕ} (r : Fin K → E) (lam : Fin K → ℝ) (k : Fin K) :
    inner ℝ (r k) (gramSynthesize r lam) = (gramMatrix r).mulVec lam k := by
  unfold gramSynthesize gramMatrix
  rw [inner_sum]
  simp only [Matrix.mulVec, dotProduct, real_inner_smul_right]
  exact Finset.sum_congr rfl fun j _ => by ring

theorem kkt_pythagorean_surplus {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {K : ℕ} (r : Fin K → E) (h lam : Fin K → ℝ) (u : E)
    (hcs : ∀ k : Fin K, lam k * ((gramMatrix r).mulVec lam k - h k) = 0) :
    ‖u‖ ^ 2 - ‖gramSynthesize r lam‖ ^ 2 =
      ‖u - gramSynthesize r lam‖ ^ 2 +
        2 * ∑ k : Fin K, lam k * (inner ℝ (r k) u - h k) := by
  have hval : ‖gramSynthesize r lam‖ ^ 2 = ∑ k : Fin K, lam k * h k := by
    rw [← real_inner_self_eq_norm_sq]
    have h1 : inner ℝ (gramSynthesize r lam) (gramSynthesize r lam) =
        ∑ k : Fin K, lam k * inner ℝ (r k) (gramSynthesize r lam) := by
      conv_lhs => rw [gramSynthesize]
      rw [sum_inner]
      exact Finset.sum_congr rfl fun k _ => real_inner_smul_left _ _ _
    rw [h1]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [inner_row_gramSynthesize]
    have hk := hcs k
    linarith
  have hcross : inner ℝ (gramSynthesize r lam) u = ∑ k : Fin K, lam k * inner ℝ (r k) u := by
    unfold gramSynthesize
    rw [sum_inner]
    exact Finset.sum_congr rfl fun k _ => real_inner_smul_left _ _ _
  have hdiff : ‖u - gramSynthesize r lam‖ ^ 2 =
      ‖u‖ ^ 2 - 2 * inner ℝ (gramSynthesize r lam) u + ‖gramSynthesize r lam‖ ^ 2 := by
    rw [norm_sub_sq_real, real_inner_comm]
  have hsum : ∑ k : Fin K, lam k * (inner ℝ (r k) u - h k) =
      (∑ k : Fin K, lam k * inner ℝ (r k) u) - ∑ k : Fin K, lam k * h k := by
    rw [← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun k _ => by ring
  linarith

/-- Feature Gram matrix `G = Fᵀ * F`. -/
def gram {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ) : Matrix (Fin M) (Fin M) ℝ :=
  Fᵀ * F

/-- Frame operator `S = F * Fᵀ` on `ℝᵈ`. -/
def frameOp {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ) : Matrix (Fin d) (Fin d) ℝ :=
  F * Fᵀ

/-- A dictionary of `M` unit-norm feature columns in `ℝᵈ`. -/
def IsUnitDictionary {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ) : Prop :=
  ∀ j : Fin M, gram F j j = 1

theorem trace_frameOp_eq_card {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ)
    (hunit : IsUnitDictionary F) :
    (frameOp F).trace = (M : ℝ) := by
  unfold frameOp
  rw [Matrix.trace_mul_comm]
  change (gram F).trace = (M : ℝ)
  simp only [Matrix.trace, Matrix.diag]
  rw [Finset.sum_congr rfl (fun j _ => hunit j)]
  simp

theorem frameOp_sq_trace_exact_excess {d M : ℕ} (hd : 0 < d)
    (F : Matrix (Fin d) (Fin M) ℝ) (hunit : IsUnitDictionary F) :
    (frameOp F * frameOp F).trace =
      (M : ℝ) ^ 2 / (d : ℝ) +
        ∑ a : Fin d, ∑ b : Fin d,
          (frameOp F a b - ((M : ℝ) / (d : ℝ)) * (1 : Matrix (Fin d) (Fin d) ℝ) a b) ^ 2 := by
  set c : ℝ := (M : ℝ) / (d : ℝ)
  set D : Matrix (Fin d) (Fin d) ℝ := frameOp F - c • (1 : Matrix (Fin d) (Fin d) ℝ)
  have hFsym : (frameOp F)ᵀ = frameOp F := by
    unfold frameOp; rw [Matrix.transpose_mul, Matrix.transpose_transpose]
  have hDsym : Dᵀ = D := by
    simp only [D, Matrix.transpose_sub, Matrix.transpose_smul, Matrix.transpose_one, hFsym]
  have hDsum : (D * D).trace =
      ∑ a : Fin d, ∑ b : Fin d,
        (frameOp F a b - c * (1 : Matrix (Fin d) (Fin d) ℝ) a b) ^ 2 := by
    simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply]
    refine Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => ?_
    have hab : D b a = D a b := by
      have := congrFun (congrFun hDsym a) b
      simpa [Matrix.transpose_apply] using this
    rw [hab, sq]
    simp [D]
  have hDexp : (D * D).trace =
      (frameOp F * frameOp F).trace - 2 * c * (frameOp F).trace +
        c ^ 2 * (1 : Matrix (Fin d) (Fin d) ℝ).trace := by
    simp only [D, Matrix.sub_mul, Matrix.mul_sub, Matrix.smul_mul, Matrix.mul_smul,
      Matrix.one_mul, Matrix.mul_one, Matrix.trace_sub, Matrix.trace_smul, smul_eq_mul]
    ring
  have htr1 : (1 : Matrix (Fin d) (Fin d) ℝ).trace = (d : ℝ) := by simp [Matrix.trace]
  have htrF : (frameOp F).trace = (M : ℝ) := trace_frameOp_eq_card F hunit
  have hd_ne : (d : ℝ) ≠ 0 := ne_of_gt (Nat.cast_pos.mpr hd)
  rw [hDsum] at hDexp
  have hc_alg : 2 * c * (M : ℝ) - c ^ 2 * (d : ℝ) = (M : ℝ) ^ 2 / (d : ℝ) := by
    dsimp only [c]; field_simp [hd_ne]; ring
  rw [htrF, htr1] at hDexp
  linarith

theorem qkLogits_gl_gauge_invariant {d : ℕ}
    (M_Q M_K G Ginv : Matrix (Fin d) (Fin d) ℝ) (hG : G * Ginv = 1) :
    (M_Q * G) * (M_K * Ginvᵀ)ᵀ = M_Q * M_Kᵀ := by
  rw [Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.mul_assoc,
    ← Matrix.mul_assoc G Ginv, hG, Matrix.one_mul]

/-! ### 0.5 Cellular Sheaves, Commitment Kinematics, Residual Invertibility & Block Gauges -/

/-- A directed graph with source and target incidence maps. -/
structure DirGraph (V E : Type*) where
  src : E → V
  tgt : E → V

/-- A finite-dimensional real linear-restriction cellular sheaf on a directed graph `G`. -/
structure CellularSheaf {V E : Type*} (G : DirGraph V E) where
  vDim : V → ℕ
  eDim : E → ℕ
  resSrc : ∀ e : E, (Fin (vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (eDim e) → ℝ)
  resTgt : ∀ e : E, (Fin (vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (eDim e) → ℝ)

abbrev SheafC0 {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G) :=
  EuclideanSpace ℝ (Σ v : V, Fin (F.vDim v))

abbrev SheafC1 {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G) :=
  EuclideanSpace ℝ (Σ e : E, Fin (F.eDim e))

def stalkAt {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G)
    (φ : SheafC0 F) (v : V) : Fin (F.vDim v) → ℝ :=
  fun i => φ ⟨v, i⟩

/-- Sheaf coboundary operator `δ₀ : C⁰(G; F) →ₗ[ℝ] C¹(G; F)`. -/
noncomputable def sheafδ0 {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G) :
    SheafC0 F →ₗ[ℝ] SheafC1 F where
  toFun φ :=
    (EuclideanSpace.equiv (Σ e : E, Fin (F.eDim e)) ℝ).symm (fun p =>
      F.resTgt p.1 (stalkAt F φ (G.tgt p.1)) p.2 -
        F.resSrc p.1 (stalkAt F φ (G.src p.1)) p.2)
  map_add' φ ψ := by
    ext ⟨e, i⟩
    have ht : stalkAt F (φ + ψ) (G.tgt e) = stalkAt F φ (G.tgt e) + stalkAt F ψ (G.tgt e) := rfl
    have hs : stalkAt F (φ + ψ) (G.src e) = stalkAt F φ (G.src e) + stalkAt F ψ (G.src e) := rfl
    change F.resTgt e (stalkAt F (φ + ψ) (G.tgt e)) i -
        F.resSrc e (stalkAt F (φ + ψ) (G.src e)) i =
      (F.resTgt e (stalkAt F φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i) +
      (F.resTgt e (stalkAt F ψ (G.tgt e)) i - F.resSrc e (stalkAt F ψ (G.src e)) i)
    rw [ht, hs, map_add, map_add]; simp only [Pi.add_apply]; ring
  map_smul' c φ := by
    ext ⟨e, i⟩
    have ht : stalkAt F (c • φ) (G.tgt e) = c • stalkAt F φ (G.tgt e) := rfl
    have hs : stalkAt F (c • φ) (G.src e) = c • stalkAt F φ (G.src e) := rfl
    change F.resTgt e (stalkAt F (c • φ) (G.tgt e)) i -
        F.resSrc e (stalkAt F (c • φ) (G.src e)) i =
      c * (F.resTgt e (stalkAt F φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i)
    rw [ht, hs, map_smul, map_smul]; simp only [Pi.smul_apply, smul_eq_mul]; ring

/-- First cohomology / gluing obstruction space `H¹(G; F) = C¹(G; F) ⧸ im δ₀`. -/
abbrev SheafH1 {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G) :=
  SheafC1 F ⧸ LinearMap.range (sheafδ0 F)

noncomputable abbrev editedSheaf {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G)
    (resSrc' : ∀ e : E, (Fin (F.vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (resTgt' : ∀ e : E, (Fin (F.vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ)) :
    CellularSheaf G where
  vDim := F.vDim
  eDim := F.eDim
  resSrc := resSrc'
  resTgt := resTgt'

theorem finrank_range_sum_le {ι U W : Type*} [DecidableEq ι]
    [AddCommGroup U] [Module ℝ U] [AddCommGroup W] [Module ℝ W] [FiniteDimensional ℝ W]
    (S : Finset ι) (T : ι → (U →ₗ[ℝ] W)) :
    Module.finrank ℝ (LinearMap.range (∑ a ∈ S, T a)) ≤
      ∑ a ∈ S, Module.finrank ℝ (LinearMap.range (T a)) := by
  induction S using Finset.induction_on with
  | empty => rw [Finset.sum_empty, Finset.sum_empty, LinearMap.range_zero, finrank_bot]
  | @insert a s ha ih =>
    rw [Finset.sum_insert ha, Finset.sum_insert ha]
    exact le_trans (finrank_range_add_le (T a) (∑ b ∈ s, T b)) (Nat.add_le_add_left ih _)

theorem multiHead_sheaf_obstruction_survives {V E : Type*} [Fintype V] [Fintype E]
    {G : DirGraph V E} (F : CellularSheaf G)
    (resSrc' : ∀ e : E, (Fin (F.vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (resTgt' : ∀ e : E, (Fin (F.vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    {h d_v : ℕ} (K : Finset (Fin h))
    (O : Fin h → ((Fin d_v → ℝ) →ₗ[ℝ] SheafC1 F))
    (W : Fin h → (SheafC0 F →ₗ[ℝ] (Fin d_v → ℝ)))
    (hΔ : sheafδ0 (editedSheaf F resSrc' resTgt') - sheafδ0 F = ∑ a ∈ K, (O a).comp (W a))
    (hlt : K.card * d_v < Module.finrank ℝ (SheafH1 F)) :
    let F' := editedSheaf F resSrc' resTgt'
    0 < Module.finrank ℝ (SheafH1 F') ∧
      Module.finrank ℝ (SheafH1 F) - K.card * d_v ≤ Module.finrank ℝ (SheafH1 F') := by
  intro F'
  have hrank : Module.finrank ℝ (LinearMap.range (sheafδ0 F' - sheafδ0 F)) ≤ K.card * d_v := by
    rw [hΔ]
    calc Module.finrank ℝ (LinearMap.range (∑ a ∈ K, (O a).comp (W a)))
        ≤ ∑ a ∈ K, Module.finrank ℝ (LinearMap.range ((O a).comp (W a))) :=
          finrank_range_sum_le K _
      _ ≤ ∑ _a ∈ K, d_v := Finset.sum_le_sum fun a _ =>
          finrank_range_comp_le_intermediate d_v (O a) (W a)
      _ = K.card * d_v := by simp
  have hcap : -((K.card * d_v : ℕ) : ℤ) ≤
      (Module.finrank ℝ (SheafH1 F') : ℤ) - (Module.finrank ℝ (SheafH1 F) : ℤ) :=
    (abs_le.mp (le_trans (linear_cokernel_rank_change_le (sheafδ0 F) (sheafδ0 F'))
      (Int.ofNat_le.mpr hrank))).1
  omega

/-- Binary threshold label at threshold `θ`. -/
noncomputable def thresholdLabel (exc : ℕ → ℝ) (θ : ℝ) (t : ℕ) : Bool :=
  letI := Classical.propDecidable (θ ≤ exc t)
  decide (θ ≤ exc t)

/-- Constancy of binary threshold labels on the half-open window `[lo, hi)`. -/
def NoEventOnWindow (exc : ℕ → ℝ) (θ : ℝ) (lo hi : ℕ) : Prop :=
  ∀ i j, lo ≤ i → i < hi → lo ≤ j → j < hi → thresholdLabel exc θ i = thresholdLabel exc θ j

theorem no_basin_flip_of_lipschitz_clearance {Z Cfg : Type*} [NormedAddCommGroup Z]
    (stepFn : ℕ → Cfg → Z → Z) (b b' : ℕ → Cfg) (z z' : ℕ → Z)
    (margin : Z → ℝ) (L K θ : ℝ) (T : ℕ)
    (hL : 0 ≤ L) (hK : 0 ≤ K)
    (hz : ∀ t < T, z (t + 1) = stepFn t (b t) (z t))
    (hz' : ∀ t < T, z' (t + 1) = stepFn t (b' t) (z' t))
    (hcfg : ∀ t < T, b' t = b t)
    (hFlip : ∀ t < T, ∀ u v : Z, ‖stepFn t (b t) u - stepFn t (b t) v‖ ≤ L * ‖u - v‖)
    (hmlip : ∀ u v : Z, |margin u - margin v| ≤ K * ‖u - v‖)
    (hclear : ∀ t ≤ T, K * L ^ t * ‖z' 0 - z 0‖ < |margin (z t) - θ|) :
    ∀ t ≤ T, (θ ≤ margin (z' t) ↔ θ ≤ margin (z t)) := by
  have hnorm : ∀ t ≤ T, ‖z' t - z t‖ ≤ L ^ t * ‖z' 0 - z 0‖ := by
    intro t
    induction t with
    | zero => intro _; simp
    | succ t ih =>
      intro ht
      have hlt : t < T := Nat.lt_of_succ_le ht
      rw [hz' t hlt, hz t hlt, hcfg t hlt]
      calc ‖stepFn t (b t) (z' t) - stepFn t (b t) (z t)‖
          ≤ L * ‖z' t - z t‖ := hFlip t hlt (z' t) (z t)
        _ ≤ L * (L ^ t * ‖z' 0 - z 0‖) := mul_le_mul_of_nonneg_left (ih (Nat.le_of_lt hlt)) hL
        _ = L ^ (t + 1) * ‖z' 0 - z 0‖ := by rw [pow_succ']; ring
  intro t ht
  have hmdiff : |margin (z' t) - margin (z t)| < |margin (z t) - θ| :=
    calc |margin (z' t) - margin (z t)|
        ≤ K * ‖z' t - z t‖ := hmlip (z' t) (z t)
      _ ≤ K * (L ^ t * ‖z' 0 - z 0‖) := mul_le_mul_of_nonneg_left (hnorm t ht) hK
      _ = K * L ^ t * ‖z' 0 - z 0‖ := by ring
      _ < |margin (z t) - θ| := hclear t ht
  rcases le_or_gt θ (margin (z t)) with hge | hlt
  · have habs : |margin (z t) - θ| = margin (z t) - θ := abs_of_nonneg (by linarith)
    rw [habs, abs_lt] at hmdiff
    exact ⟨fun _ => hge, fun _ => by linarith⟩
  · have habs : |margin (z t) - θ| = θ - margin (z t) := by rw [abs_of_neg (by linarith)]; ring
    rw [habs, abs_lt] at hmdiff
    have hlt' : margin (z' t) < θ := by linarith
    exact ⟨fun h => absurd h (not_le_of_gt hlt'), fun h => absurd h (not_le_of_gt hlt)⟩

theorem no_event_window_of_lipschitz_clearance {Z Cfg : Type*} [NormedAddCommGroup Z]
    (stepFn : ℕ → Cfg → Z → Z) (b b' : ℕ → Cfg) (z z' : ℕ → Z)
    (margin : Z → ℝ) (L K θ : ℝ) (T : ℕ)
    (hL : 0 ≤ L) (hK : 0 ≤ K)
    (hz : ∀ t < T, z (t + 1) = stepFn t (b t) (z t))
    (hz' : ∀ t < T, z' (t + 1) = stepFn t (b' t) (z' t))
    (hcfg : ∀ t < T, b' t = b t)
    (hFlip : ∀ t < T, ∀ u v : Z, ‖stepFn t (b t) u - stepFn t (b t) v‖ ≤ L * ‖u - v‖)
    (hmlip : ∀ u v : Z, |margin u - margin v| ≤ K * ‖u - v‖)
    (hclear : ∀ t ≤ T, K * L ^ t * ‖z' 0 - z 0‖ < |margin (z t) - θ|)
    (hbase : NoEventOnWindow (fun t => margin (z t)) θ 0 (T + 1)) :
    NoEventOnWindow (fun t => margin (z' t)) θ 0 (T + 1) := by
  have hiff := no_basin_flip_of_lipschitz_clearance stepFn b b' z z' margin L K θ T
    hL hK hz hz' hcfg hFlip hmlip hclear
  intro i j _ hi _ hj
  classical
  have hbase_ij := hbase i j (Nat.zero_le i) hi (Nat.zero_le j) hj
  unfold thresholdLabel at hbase_ij ⊢
  simp only [decide_eq_decide] at hbase_ij ⊢
  exact (hiff i (by omega)).trans (hbase_ij.trans (hiff j (by omega)).symm)

section ResidualInvertibilityFoundations

/-- Residual block `B(x) = x + f(x)`. -/
def resBlock {E : Type*} [NormedAddCommGroup E] (f : E → E) (x : E) : E :=
  x + f x

theorem resBlock_bilipschitz {E : Type*} [NormedAddCommGroup E] {f : E → E} {L : ℝ}
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) (x y : E) :
    (1 - L) * ‖x - y‖ ≤ ‖resBlock f x - resBlock f y‖ ∧
      ‖resBlock f x - resBlock f y‖ ≤ (1 + L) * ‖x - y‖ := by
  have hdiff : resBlock f x - resBlock f y = (x - y) + (f x - f y) := by unfold resBlock; abel
  rw [hdiff]
  have hf := hLip x y
  constructor
  · have htri : ‖x - y‖ - ‖f x - f y‖ ≤ ‖(x - y) + (f x - f y)‖ := by
      have h := norm_sub_norm_le (x - y) (-(f x - f y))
      rw [sub_neg_eq_add, norm_neg] at h; exact h
    linarith
  · linarith [norm_add_le (x - y) (f x - f y)]

theorem resBlock_bijective_of_complete {E : Type*} [NormedAddCommGroup E] [CompleteSpace E]
    {f : E → E} {L : ℝ} (hL0 : 0 ≤ L) (hL1 : L < 1)
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) :
    Function.Bijective (resBlock f) := by
  refine ⟨fun x y hxy => ?_, fun y => ?_⟩
  · have hlo := (resBlock_bilipschitz hLip x y).1
    rw [hxy, sub_self, norm_zero] at hlo
    have hnorm0 : ‖x - y‖ ≤ 0 := nonpos_of_mul_nonpos_right hlo (sub_pos.mpr hL1)
    exact sub_eq_zero.mp (norm_eq_zero.mp (le_antisymm hnorm0 (norm_nonneg _)))
  · let g : E → E := fun x => y - f x
    have hLip_g : LipschitzWith ⟨L, hL0⟩ g := by
      refine LipschitzWith.of_dist_le_mul fun a b => ?_
      rw [dist_eq_norm, dist_eq_norm]
      show ‖(y - f a) - (y - f b)‖ ≤ L * ‖a - b‖
      rw [show (y - f a) - (y - f b) = -(f a - f b) by abel, norm_neg]
      exact hLip a b
    have hContr : ContractingWith ⟨L, hL0⟩ g := ⟨hL1, hLip_g⟩
    obtain ⟨x, hx_fix, _, _⟩ := hContr.exists_fixedPoint y (edist_ne_top y (g y))
    exact ⟨x, (sub_eq_iff_eq_add.mp hx_fix).symm⟩

theorem resBlock_iterate_bilipschitz {E : Type*} [NormedAddCommGroup E] {f : E → E} {L : ℝ}
    (hL0 : 0 ≤ L) (hL1 : L ≤ 1)
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) (d : ℕ) (x y : E) :
    (1 - L) ^ d * ‖x - y‖ ≤ ‖(resBlock f)^[d] x - (resBlock f)^[d] y‖ ∧
      ‖(resBlock f)^[d] x - (resBlock f)^[d] y‖ ≤ (1 + L) ^ d * ‖x - y‖ := by
  induction d with
  | zero => simp
  | succ k ih =>
    rw [Function.iterate_succ_apply', Function.iterate_succ_apply']
    obtain ⟨hlo, hhi⟩ := resBlock_bilipschitz hLip ((resBlock f)^[k] x) ((resBlock f)^[k] y)
    constructor
    · calc (1 - L) ^ (k + 1) * ‖x - y‖
          = (1 - L) * ((1 - L) ^ k * ‖x - y‖) := by rw [pow_succ', mul_assoc]
        _ ≤ (1 - L) * ‖(resBlock f)^[k] x - (resBlock f)^[k] y‖ :=
            mul_le_mul_of_nonneg_left ih.1 (sub_nonneg.mpr hL1)
        _ ≤ ‖resBlock f ((resBlock f)^[k] x) - resBlock f ((resBlock f)^[k] y)‖ := hlo
    · calc ‖resBlock f ((resBlock f)^[k] x) - resBlock f ((resBlock f)^[k] y)‖
          ≤ (1 + L) * ‖(resBlock f)^[k] x - (resBlock f)^[k] y‖ := hhi
        _ ≤ (1 + L) * ((1 + L) ^ k * ‖x - y‖) :=
            mul_le_mul_of_nonneg_left ih.2 (by linarith)
        _ = (1 + L) ^ (k + 1) * ‖x - y‖ := by rw [pow_succ', mul_assoc]

def evalResStack {E : Type*} [NormedAddCommGroup E] : List (E → E) → E → E
  | [], x => x
  | f :: fs, x => evalResStack fs (resBlock f x)

def prodLower (Ls : List ℝ) : ℝ :=
  (Ls.map (fun L => 1 - L)).prod

def prodUpper (Ls : List ℝ) : ℝ :=
  (Ls.map (fun L => 1 + L)).prod

theorem prodLower_nonneg : ∀ {Ls : List ℝ}, (∀ L ∈ Ls, L ≤ 1) → 0 ≤ prodLower Ls
  | [], _ => by simp [prodLower]
  | L :: Ls, h => by
    simp only [prodLower, List.map_cons, List.prod_cons]
    exact mul_nonneg (sub_nonneg.mpr (h L (List.mem_cons_self ..)))
      (prodLower_nonneg fun a ha => h a (List.mem_cons_of_mem L ha))

theorem prodLower_pos : ∀ {Ls : List ℝ}, (∀ L ∈ Ls, L < 1) → 0 < prodLower Ls
  | [], _ => by simp [prodLower]
  | L :: Ls, h => by
    simp only [prodLower, List.map_cons, List.prod_cons]
    exact mul_pos (sub_pos.mpr (h L (List.mem_cons_self ..)))
      (prodLower_pos fun a ha => h a (List.mem_cons_of_mem L ha))

theorem prodUpper_nonneg : ∀ {Ls : List ℝ}, (∀ L ∈ Ls, 0 ≤ L) → 0 ≤ prodUpper Ls
  | [], _ => by simp [prodUpper]
  | L :: Ls, h => by
    simp only [prodUpper, List.map_cons, List.prod_cons]
    exact mul_nonneg (by linarith [h L (List.mem_cons_self ..)])
      (prodUpper_nonneg fun a ha => h a (List.mem_cons_of_mem L ha))

theorem evalResStack_heterogeneous_bilipschitz {E : Type*} [NormedAddCommGroup E] :
    ∀ (blocks : List ((E → E) × ℝ)),
      (∀ p ∈ blocks, 0 ≤ p.2 ∧ p.2 ≤ 1 ∧ ∀ x y : E, ‖p.1 x - p.1 y‖ ≤ p.2 * ‖x - y‖) →
      ∀ x y : E,
        prodLower (blocks.map Prod.snd) * ‖x - y‖ ≤
          ‖evalResStack (blocks.map Prod.fst) x - evalResStack (blocks.map Prod.fst) y‖ ∧
        ‖evalResStack (blocks.map Prod.fst) x - evalResStack (blocks.map Prod.fst) y‖ ≤
          prodUpper (blocks.map Prod.snd) * ‖x - y‖
  | [], _, x, y => by simp [evalResStack, prodLower, prodUpper]
  | (f, L) :: rest, hblocks, x, y => by
    have hhead := hblocks (f, L) (List.mem_cons_self ..)
    have hrest : ∀ p ∈ rest, 0 ≤ p.2 ∧ p.2 ≤ 1 ∧ ∀ a b : E, ‖p.1 a - p.1 b‖ ≤ p.2 * ‖a - b‖ :=
      fun p hp => hblocks p (List.mem_cons_of_mem (f, L) hp)
    obtain ⟨hstep_lo, hstep_hi⟩ := resBlock_bilipschitz hhead.2.2 x y
    obtain ⟨hih_lo, hih_hi⟩ :=
      evalResStack_heterogeneous_bilipschitz rest hrest (resBlock f x) (resBlock f y)
    have hlo_nn : 0 ≤ prodLower (rest.map Prod.snd) :=
      prodLower_nonneg fun a ha => by
        rcases List.mem_map.mp ha with ⟨p, hp, rfl⟩; exact (hrest p hp).2.1
    have hhi_nn : 0 ≤ prodUpper (rest.map Prod.snd) :=
      prodUpper_nonneg fun a ha => by
        rcases List.mem_map.mp ha with ⟨p, hp, rfl⟩; exact (hrest p hp).1
    simp only [List.map_cons, evalResStack, prodLower, prodUpper, List.prod_cons]
    constructor
    · calc (1 - L) * prodLower (rest.map Prod.snd) * ‖x - y‖
          = prodLower (rest.map Prod.snd) * ((1 - L) * ‖x - y‖) := by ring
        _ ≤ prodLower (rest.map Prod.snd) * ‖resBlock f x - resBlock f y‖ :=
            mul_le_mul_of_nonneg_left hstep_lo hlo_nn
        _ ≤ _ := hih_lo
    · calc ‖evalResStack (rest.map Prod.fst) (resBlock f x) -
              evalResStack (rest.map Prod.fst) (resBlock f y)‖
          ≤ prodUpper (rest.map Prod.snd) * ‖resBlock f x - resBlock f y‖ := hih_hi
        _ ≤ prodUpper (rest.map Prod.snd) * ((1 + L) * ‖x - y‖) :=
            mul_le_mul_of_nonneg_left hstep_hi hhi_nn
        _ = (1 + L) * prodUpper (rest.map Prod.snd) * ‖x - y‖ := by ring

theorem evalResStack_heterogeneous_bijective {E : Type*} [NormedAddCommGroup E] [CompleteSpace E] :
    ∀ (blocks : List ((E → E) × ℝ)),
      (∀ p ∈ blocks, 0 ≤ p.2 ∧ p.2 < 1 ∧ ∀ x y : E, ‖p.1 x - p.1 y‖ ≤ p.2 * ‖x - y‖) →
      Function.Bijective (evalResStack (blocks.map Prod.fst))
  | [], _ => Function.bijective_id
  | (f, L) :: rest, hblocks => by
    have hhead := hblocks (f, L) (List.mem_cons_self ..)
    have hrest : ∀ p ∈ rest, 0 ≤ p.2 ∧ p.2 < 1 ∧ ∀ a b : E, ‖p.1 a - p.1 b‖ ≤ p.2 * ‖a - b‖ :=
      fun p hp => hblocks p (List.mem_cons_of_mem (f, L) hp)
    exact (evalResStack_heterogeneous_bijective rest hrest).comp
      (resBlock_bijective_of_complete hhead.1 hhead.2.1 hhead.2.2)

/-- Coordinatewise uniform `Δ`-quantizer on `EuclideanSpace ℝ (Fin n)`. -/
def IsCoordQuantizer {n : ℕ} (Δ : ℝ)
    (q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)) : Prop :=
  ∀ z : EuclideanSpace ℝ (Fin n), ∀ j : Fin n, |q z j - z j| ≤ Δ / 2

theorem quantized_separation_lower_bound {n : ℕ} {Δ : ℝ} (hΔ : 0 ≤ Δ)
    {q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)} (hq : IsCoordQuantizer Δ q)
    (z₁ z₂ : EuclideanSpace ℝ (Fin n)) :
    ‖z₁ - z₂‖ - Δ * Real.sqrt (n : ℝ) ≤ ‖q z₁ - q z₂‖ := by
  have herr : ∀ z : EuclideanSpace ℝ (Fin n), ‖q z - z‖ ≤ (Δ / 2) * Real.sqrt (n : ℝ) := by
    intro z
    have hsq : ‖q z - z‖ ^ 2 ≤ ((Δ / 2) * Real.sqrt (n : ℝ)) ^ 2 := by
      rw [EuclideanSpace.norm_sq_eq, mul_pow, Real.sq_sqrt (Nat.cast_nonneg n)]
      calc ∑ j : Fin n, ‖(q z - z) j‖ ^ 2
          = ∑ j : Fin n, |q z j - z j| ^ 2 := Finset.sum_congr rfl fun j _ => by
              simp [Real.norm_eq_abs]
        _ ≤ ∑ _j : Fin n, (Δ / 2) ^ 2 :=
            Finset.sum_le_sum fun j _ => pow_le_pow_left₀ (abs_nonneg _) (hq z j) 2
        _ = (Δ / 2) ^ 2 * (n : ℝ) := by simp [Finset.sum_const, nsmul_eq_mul]; ring
    nlinarith [norm_nonneg (q z - z), mul_nonneg (div_nonneg hΔ (by norm_num : (0 : ℝ) ≤ 2)) (Real.sqrt_nonneg (n : ℝ))]
  have hsplit : z₁ - z₂ = (z₁ - q z₁) + (q z₁ - q z₂) + (q z₂ - z₂) := by abel
  have htri : ‖z₁ - z₂‖ ≤ ‖z₁ - q z₁‖ + ‖q z₁ - q z₂‖ + ‖q z₂ - z₂‖ := by
    rw [hsplit]; exact le_trans (norm_add_le _ _) (add_le_add (norm_add_le _ _) le_rfl)
  have he1 : ‖z₁ - q z₁‖ ≤ (Δ / 2) * Real.sqrt (n : ℝ) := by rw [norm_sub_rev]; exact herr z₁
  linarith [herr z₂]

theorem quantized_resStack_zero_collision {n : ℕ} {Δ : ℝ} (hΔ : 0 ≤ Δ)
    (blocks : List ((EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)) × ℝ))
    (hblocks : ∀ p ∈ blocks, 0 ≤ p.2 ∧ p.2 < 1 ∧
      ∀ a b : EuclideanSpace ℝ (Fin n), ‖p.1 a - p.1 b‖ ≤ p.2 * ‖a - b‖)
    {q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)} (hq : IsCoordQuantizer Δ q)
    {x y : EuclideanSpace ℝ (Fin n)}
    (hsep : Δ * Real.sqrt (n : ℝ) / prodLower (blocks.map Prod.snd) < ‖x - y‖) :
    q (evalResStack (blocks.map Prod.fst) x) ≠ q (evalResStack (blocks.map Prod.fst) y) := by
  have hle : ∀ p ∈ blocks, 0 ≤ p.2 ∧ p.2 ≤ 1 ∧
      ∀ a b : EuclideanSpace ℝ (Fin n), ‖p.1 a - p.1 b‖ ≤ p.2 * ‖a - b‖ :=
    fun p hp => ⟨(hblocks p hp).1, (hblocks p hp).2.1.le, (hblocks p hp).2.2⟩
  have hpos : 0 < prodLower (blocks.map Prod.snd) :=
    prodLower_pos fun a ha => by
      rcases List.mem_map.mp ha with ⟨p, hp, rfl⟩; exact (hblocks p hp).2.1
  have hmul : Δ * Real.sqrt (n : ℝ) < prodLower (blocks.map Prod.snd) * ‖x - y‖ := by
    have := (div_lt_iff₀ hpos).mp hsep; linarith
  have hlo := (evalResStack_heterogeneous_bilipschitz blocks hle x y).1
  have hqsep := quantized_separation_lower_bound hΔ hq
    (evalResStack (blocks.map Prod.fst) x) (evalResStack (blocks.map Prod.fst) y)
  intro heq; rw [heq, sub_self, norm_zero] at hqsep; linarith

theorem quantized_resBlock_iterate_zero_collision {n : ℕ} {Δ L : ℝ} (d : ℕ)
    (hΔ : 0 ≤ Δ) (hL0 : 0 ≤ L) (hL1 : L < 1)
    {f q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)}
    (hLip : ∀ a b : EuclideanSpace ℝ (Fin n), ‖f a - f b‖ ≤ L * ‖a - b‖)
    (hq : IsCoordQuantizer Δ q)
    {x y : EuclideanSpace ℝ (Fin n)}
    (hsep : Δ * Real.sqrt (n : ℝ) / (1 - L) ^ d < ‖x - y‖) :
    q ((resBlock f)^[d] x) ≠ q ((resBlock f)^[d] y) := by
  have hpos : 0 < (1 - L) ^ d := pow_pos (sub_pos.mpr hL1) d
  have hmul : Δ * Real.sqrt (n : ℝ) < (1 - L) ^ d * ‖x - y‖ := by
    have := (div_lt_iff₀ hpos).mp hsep; linarith
  have hlo := (resBlock_iterate_bilipschitz hL0 hL1.le hLip d x y).1
  have hqsep := quantized_separation_lower_bound hΔ hq ((resBlock f)^[d] x) ((resBlock f)^[d] y)
  intro heq; rw [heq, sub_self, norm_zero] at hqsep; linarith

noncomputable def prenormResBlock {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps : ℝ) (h : E → E) (x : E) : E :=
  resBlock (fun z => h (normVec D eps z)) x

theorem prenorm_sublayer_global_lipschitz_of_ball_lip {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] {D eps M : ℝ} {h : E → E}
    (hD : 0 < D) (heps : 0 < eps) (hM0 : 0 ≤ M)
    (hLip : ∀ a b : E, ‖a‖ ≤ Real.sqrt D → ‖b‖ ≤ Real.sqrt D → ‖h a - h b‖ ≤ M * ‖a - b‖)
    (x y : E) :
    ‖h (normVec D eps x) - h (normVec D eps y)‖ ≤ (M / Real.sqrt eps) * ‖x - y‖ :=
  calc ‖h (normVec D eps x) - h (normVec D eps y)‖
      ≤ M * ‖normVec D eps x - normVec D eps y‖ :=
        hLip _ _ (norm_normVec_le_sqrt hD heps x) (norm_normVec_le_sqrt hD heps y)
    _ ≤ M * (‖x - y‖ / Real.sqrt eps) :=
        mul_le_mul_of_nonneg_left (normVec_global_lipschitz hD heps x y) hM0
    _ = (M / Real.sqrt eps) * ‖x - y‖ := by ring

theorem prenormResBlock_global_bilipschitz_of_ball_lip {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] {D eps M : ℝ} {h : E → E}
    (hD : 0 < D) (heps : 0 < eps) (hM0 : 0 ≤ M)
    (hLip : ∀ a b : E, ‖a‖ ≤ Real.sqrt D → ‖b‖ ≤ Real.sqrt D → ‖h a - h b‖ ≤ M * ‖a - b‖)
    (x y : E) :
    (1 - M / Real.sqrt eps) * ‖x - y‖ ≤
        ‖prenormResBlock D eps h x - prenormResBlock D eps h y‖ ∧
      ‖prenormResBlock D eps h x - prenormResBlock D eps h y‖ ≤
        (1 + M / Real.sqrt eps) * ‖x - y‖ :=
  resBlock_bilipschitz (prenorm_sublayer_global_lipschitz_of_ball_lip hD heps hM0 hLip) x y

theorem prenormResBlock_global_bijective_of_ball_lip {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] [CompleteSpace E] {D eps M : ℝ} {h : E → E}
    (hD : 0 < D) (heps : 0 < eps) (hM0 : 0 ≤ M) (hM : M < Real.sqrt eps)
    (hLip : ∀ a b : E, ‖a‖ ≤ Real.sqrt D → ‖b‖ ≤ Real.sqrt D → ‖h a - h b‖ ≤ M * ‖a - b‖) :
    Function.Bijective (prenormResBlock D eps h) :=
  resBlock_bijective_of_complete (div_nonneg hM0 (Real.sqrt_nonneg eps))
    ((div_lt_one (Real.sqrt_pos.mpr heps)).mpr hM)
    (prenorm_sublayer_global_lipschitz_of_ball_lip hD heps hM0 hLip)

theorem quantized_prenormResBlock_iterate_zero_collision_of_ball_lip {n : ℕ} {D eps M Δ : ℝ}
    (d : ℕ) (hD : 0 < D) (heps : 0 < eps) (hM0 : 0 ≤ M) (hM : M < Real.sqrt eps) (hΔ : 0 ≤ Δ)
    {h q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)}
    (hLip : ∀ a b : EuclideanSpace ℝ (Fin n),
      ‖a‖ ≤ Real.sqrt D → ‖b‖ ≤ Real.sqrt D → ‖h a - h b‖ ≤ M * ‖a - b‖)
    (hq : IsCoordQuantizer Δ q) {x y : EuclideanSpace ℝ (Fin n)}
    (hsep : Δ * Real.sqrt (n : ℝ) / (1 - M / Real.sqrt eps) ^ d < ‖x - y‖) :
    q ((prenormResBlock D eps h)^[d] x) ≠ q ((prenormResBlock D eps h)^[d] y) :=
  quantized_resBlock_iterate_zero_collision d hΔ (div_nonneg hM0 (Real.sqrt_nonneg eps))
    ((div_lt_one (Real.sqrt_pos.mpr heps)).mpr hM)
    (prenorm_sublayer_global_lipschitz_of_ball_lip hD heps hM0 hLip) hq hsep

end ResidualInvertibilityFoundations

section BlockDiscreteGaugeAndRoPE

/-- Finite discrete sign-flip gauge `{±1}^d`. -/
abbrev SignFlipGauge (d : ℕ) : Type := Fin d → ℤˣ

/-- Finite discrete permutation gauge `S_k`. -/
abbrev PermGauge (k : ℕ) : Type := Equiv.Perm (Fin k)

/-- Finite discrete Transformer block gauge subgroup `{±1}^d × S_h × S_{d_ff} × S_E`. -/
abbrev BlockDiscreteGauge (d h d_ff E : ℕ) : Type :=
  SignFlipGauge d × PermGauge h × PermGauge d_ff × PermGauge E

theorem card_blockDiscreteGauge (d h d_ff E : ℕ) :
    Fintype.card (BlockDiscreteGauge d h d_ff E) =
      2 ^ d * Nat.factorial h * Nat.factorial d_ff * Nat.factorial E := by
  have hcard_z : Fintype.card ℤˣ = 2 := by decide
  simp only [BlockDiscreteGauge, SignFlipGauge, PermGauge, Fintype.card_prod, Fintype.card_pi,
    Finset.prod_const, Finset.card_univ, Fintype.card_fin, hcard_z, Fintype.card_perm]
  ring

/-- Standard `2 × 2` planar rotation matrix `R(θ)`. -/
noncomputable def rot2 (θ : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![Real.cos θ, -Real.sin θ; Real.sin θ, Real.cos θ]

/-- `2 × 2` conformal matrix representing `a + b i ∈ ℂ`. -/
def conformal2 (a b : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![a, -b; b, a]

/-- Predicate that a `2 × 2` real matrix is conformal. -/
def IsConformal2 (M : Matrix (Fin 2) (Fin 2) ℝ) : Prop :=
  M 0 0 = M 1 1 ∧ M 0 1 = -M 1 0

/-- Block-diagonal RoPE matrix on `m` rotary planes with angles `θ : Fin m → ℝ`. -/
noncomputable def ropeMatrix {m : ℕ} (θ : Fin m → ℝ) :
    Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ :=
  fun p q => if p.1 = q.1 then rot2 (θ p.1) p.2 q.2 else 0

/-- Extract the `(a, b)` `2 × 2` block of a `(Fin m × Fin 2)` matrix. -/
def blockOf {m : ℕ} (G : Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ) (a b : Fin m) :
    Matrix (Fin 2) (Fin 2) ℝ :=
  fun r c => G (a, r) (b, c)

/-- Block-diagonal conformal matrix parameterized by `z : Fin m → ℂ`. -/
def blockConformal {m : ℕ} (z : Fin m → ℂ) :
    Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ :=
  fun p q => if p.1 = q.1 then conformal2 (z p.1).re (z p.1).im p.2 q.2 else 0

/-- Real linear subspace of `(2m × 2m)` matrices commuting with `ropeMatrix θ`. -/
def ropeCommutant {m : ℕ} (θ : Fin m → ℝ) :
    Submodule ℝ (Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ) where
  carrier := {G | G * ropeMatrix θ = ropeMatrix θ * G}
  add_mem' {A B} hA hB := by
    change (A + B) * ropeMatrix θ = ropeMatrix θ * (A + B)
    rw [Matrix.add_mul, Matrix.mul_add, hA, hB]
  zero_mem' := by change 0 * ropeMatrix θ = ropeMatrix θ * 0; simp
  smul_mem' r {A} hA := by
    change (r • A) * ropeMatrix θ = ropeMatrix θ * (r • A)
    rw [Matrix.smul_mul, Matrix.mul_smul, hA]

private theorem rot2_sq (θ : ℝ) : rot2 θ * rot2 θ = (2 * Real.cos θ) • rot2 θ - 1 := by
  ext i j
  have hsc := Real.sin_sq_add_cos_sq θ
  fin_cases i <;> fin_cases j <;>
    simp [rot2, Matrix.mul_apply, Fin.sum_univ_two] <;> nlinarith

private theorem transpose_mul_rot2 (θ : ℝ) : (rot2 θ)ᵀ * rot2 θ = 1 := by
  ext i j
  have hsc := Real.sin_sq_add_cos_sq θ
  fin_cases i <;> fin_cases j <;>
    simp [rot2, Matrix.mul_apply, Fin.sum_univ_two] <;> nlinarith

private theorem rot2_commutant_iff (θ : ℝ) (hsin : Real.sin θ ≠ 0) (M : Matrix (Fin 2) (Fin 2) ℝ) :
    M * rot2 θ = rot2 θ * M ↔ IsConformal2 M := by
  constructor
  · intro h
    have h00 := congrFun (congrFun h 0) 0
    have h01 := congrFun (congrFun h 0) 1
    simp only [Matrix.mul_apply, Fin.sum_univ_two, rot2, Matrix.of_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one] at h00 h01
    have hsum := (mul_eq_zero.mp (show Real.sin θ * (M 0 1 + M 1 0) = 0 by linarith)).resolve_left hsin
    have hdiff := (mul_eq_zero.mp (show Real.sin θ * (M 1 1 - M 0 0) = 0 by linarith)).resolve_left hsin
    exact ⟨by linarith, by linarith⟩
  · rintro ⟨h00, h01⟩
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp [Matrix.mul_apply, Fin.sum_univ_two, rot2, h00, h01] <;> ring

private theorem rot2_intertwiner_zero (θ φ : ℝ) (hcos : Real.cos θ ≠ Real.cos φ)
    (B : Matrix (Fin 2) (Fin 2) ℝ) (h : B * rot2 φ = rot2 θ * B) : B = 0 := by
  have hsq : B * (rot2 φ * rot2 φ) = (rot2 θ * rot2 θ) * B := by
    calc B * (rot2 φ * rot2 φ) = (B * rot2 φ) * rot2 φ := by rw [Matrix.mul_assoc]
      _ = (rot2 θ * B) * rot2 φ := by rw [h]
      _ = rot2 θ * (B * rot2 φ) := by rw [Matrix.mul_assoc]
      _ = rot2 θ * (rot2 θ * B) := by rw [h]
      _ = (rot2 θ * rot2 θ) * B := by rw [← Matrix.mul_assoc]
  rw [rot2_sq φ, rot2_sq θ, Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_one, Matrix.one_mul,
    Matrix.mul_smul, Matrix.smul_mul, h] at hsq
  have hsmul : (2 * (Real.cos φ - Real.cos θ)) • (rot2 θ * B) = 0 := by
    have hsub : (2 * Real.cos φ) • (rot2 θ * B) - (2 * Real.cos θ) • (rot2 θ * B) = 0 := by
      simpa only [sub_add_cancel] using sub_eq_zero.mpr (congrArg (· + B) hsq)
    rw [← sub_smul] at hsub
    simpa only [mul_sub] using hsub
  have hRB : rot2 θ * B = 0 := (smul_eq_zero.mp hsmul).resolve_left (fun hz => hcos (by linarith))
  calc B = 1 * B := by rw [Matrix.one_mul]
    _ = ((rot2 θ)ᵀ * rot2 θ) * B := by rw [transpose_mul_rot2]
    _ = (rot2 θ)ᵀ * (rot2 θ * B) := by rw [Matrix.mul_assoc]
    _ = 0 := by rw [hRB, Matrix.mul_zero]

theorem ropeCommutant_finrank {m : ℕ} (θ : Fin m → ℝ)
    (hsin : ∀ a : Fin m, Real.sin (θ a) ≠ 0)
    (hcos : ∀ a b : Fin m, a ≠ b → Real.cos (θ a) ≠ Real.cos (θ b)) :
    Module.finrank ℝ (ropeCommutant θ) = 2 * m := by
  have hmulR : ∀ (G : Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ) (a b : Fin m),
      blockOf (G * ropeMatrix θ) a b = blockOf G a b * rot2 (θ b) := fun G a b => by
    ext r c; simp only [blockOf, Matrix.mul_apply, Fintype.sum_prod_type, ropeMatrix]
    rw [Finset.sum_eq_single b]
    · simp
    · intro x _ hxb; simp [hxb]
    · intro h; exact absurd (Finset.mem_univ b) h
  have hRmul : ∀ (G : Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ) (a b : Fin m),
      blockOf (ropeMatrix θ * G) a b = rot2 (θ a) * blockOf G a b := fun G a b => by
    ext r c; simp only [blockOf, Matrix.mul_apply, Fintype.sum_prod_type, ropeMatrix]
    rw [Finset.sum_eq_single a]
    · simp
    · intro x _ hxa; simp [Ne.symm hxa]
    · intro h; exact absurd (Finset.mem_univ a) h
  have hmem : ∀ G : Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ,
      G ∈ ropeCommutant θ ↔ ∃ z : Fin m → ℂ, G = blockConformal z := fun G => by
    change G * ropeMatrix θ = ropeMatrix θ * G ↔ _
    constructor
    · intro hcomm
      have hblk : ∀ a b : Fin m, blockOf G a b * rot2 (θ b) = rot2 (θ a) * blockOf G a b :=
        fun a b => by rw [← hmulR, ← hRmul, hcomm]
      refine ⟨fun a => ⟨G (a, 0) (a, 0), G (a, 1) (a, 0)⟩, ?_⟩
      ext ⟨a, r⟩ ⟨b, c⟩
      by_cases hab : a = b
      · subst hab
        rcases (rot2_commutant_iff (θ a) (hsin a) (blockOf G a a)).mp (hblk a a) with ⟨h00, h01⟩
        dsimp [blockOf] at h00 h01
        fin_cases r <;> fin_cases c <;> simp [blockConformal, conformal2, h00, h01]
      · have h0 := congrFun (congrFun (rot2_intertwiner_zero (θ a) (θ b) (hcos a b hab)
          (blockOf G a b) (hblk a b)) r) c
        simpa [blockOf, blockConformal, hab] using h0
    · rintro ⟨z, rfl⟩
      ext ⟨a, r⟩ ⟨b, c⟩
      have h1 := congrFun (congrFun (hmulR (blockConformal z) a b) r) c
      have h2 := congrFun (congrFun (hRmul (blockConformal z) a b) r) c
      dsimp [blockOf] at h1 h2; rw [h1, h2]
      by_cases hab : a = b
      · subst hab
        have hc := (rot2_commutant_iff (θ a) (hsin a) (blockOf (blockConformal z) a a)).mpr
          ⟨by simp [blockOf, blockConformal, conformal2], by simp [blockOf, blockConformal, conformal2]⟩
        exact congrFun (congrFun hc r) c
      · have h0 : blockOf (blockConformal z) a b = 0 := by
          ext i j; simp [blockOf, blockConformal, hab]
        rw [h0, Matrix.zero_mul, Matrix.mul_zero]
  have hadd : ∀ z w : Fin m → ℂ, blockConformal (z + w) = blockConformal z + blockConformal w := by
    intro z w; ext ⟨a, r⟩ ⟨b, c⟩
    by_cases hab : a = b
    · subst hab; fin_cases r <;> fin_cases c <;>
        simp [blockConformal, conformal2, add_comm]
    · simp [blockConformal, hab]
  have hsmul : ∀ (r : ℝ) (z : Fin m → ℂ), blockConformal (r • z) = r • blockConformal z := by
    intro r z; ext ⟨a, i⟩ ⟨b, j⟩
    by_cases hab : a = b
    · subst hab; fin_cases i <;> fin_cases j <;>
        simp [blockConformal, conformal2, Complex.real_smul]
    · simp [blockConformal, hab]
  have hinj : Function.Injective (blockConformal (m := m)) := fun z w h => by
    funext a
    have hre := congrFun (congrFun h (a, 0)) (a, 0)
    have him := congrFun (congrFun h (a, 1)) (a, 0)
    simp only [blockConformal, ↓reduceIte, conformal2, Matrix.of_apply, Matrix.cons_val_zero,
      Matrix.cons_val_one, Matrix.cons_val_fin_one] at hre him
    exact Complex.ext hre him
  let e : (Fin m → ℂ) ≃ₗ[ℝ] ropeCommutant θ :=
    LinearEquiv.ofBijective
      ({ toFun := fun z => ⟨blockConformal z, (hmem _).mpr ⟨z, rfl⟩⟩
         map_add' := fun z w => Subtype.ext (hadd z w)
         map_smul' := fun r z => Subtype.ext (hsmul r z) } : (Fin m → ℂ) →ₗ[ℝ] ropeCommutant θ)
      ⟨fun _ _ h => hinj (congrArg Subtype.val h),
       fun ⟨G, hG⟩ => by obtain ⟨z, hz⟩ := (hmem G).mp hG; exact ⟨z, Subtype.ext hz.symm⟩⟩
  rw [← e.finrank_eq, Module.finrank_pi_fintype, Complex.finrank_real_complex, Finset.sum_const,
    Finset.card_univ, Fintype.card_fin, smul_eq_mul]
  ring

theorem multiHead_ropeCommutant_finrank_collapse (h m : ℕ) (ω : Fin h → Fin m → ℝ)
    (hsin : ∀ a p, Real.sin (ω a p) ≠ 0)
    (hcos : ∀ a p q, p ≠ q → Real.cos (ω a p) ≠ Real.cos (ω a q)) :
    Module.finrank ℝ (Fin h → Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ) = h * (4 * m ^ 2) ∧
      Module.finrank ℝ (∀ a : Fin h, ropeCommutant (ω a)) = h * (2 * m) := by
  constructor <;> rw [Module.finrank_pi_fintype]
  · simp only [Module.finrank_matrix, Module.finrank_self, Fintype.card_prod, Fintype.card_fin,
      Finset.sum_const, Finset.card_univ, smul_eq_mul]; ring
  · simp [fun a => ropeCommutant_finrank (ω a) (hsin a) (hcos a)]

end BlockDiscreteGaugeAndRoPE

end Foundations

/-! ## Part I: Continuous Noether Conservation, Weight-Decay Contraction, Discrete `O(η²)` Defect & Scale-Invariant Radial Norm Growth -/

section ContinuousNoether

/-- Entrywise derivative of a matrix trajectory `M : ℝ → Matrix (Fin p) (Fin q) ℝ` at time `t`. -/
def HasMatrixDerivAt {p q : ℕ} (M : ℝ → Matrix (Fin p) (Fin q) ℝ)
    (M' : Matrix (Fin p) (Fin q) ℝ) (t : ℝ) : Prop :=
  ∀ (i : Fin p) (j : Fin q), HasDerivAt (fun s => M s i j) (M' i j) t

/-- Gram imbalance tensor `I(B, A) = Bᵀ B - A Aᵀ` measuring departure from the balanced-gauge
manifold `Bᵀ B = A Aᵀ`. -/
def gramImbalance {m r n : ℕ} (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    Matrix (Fin r) (Fin r) ℝ :=
  Bᵀ * B - A * Aᵀ

theorem gramImbalance_eq_zero_iff {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    gramImbalance B A = 0 ↔ Bᵀ * B = A * Aᵀ :=
  sub_eq_zero

private theorem hasDerivAt_finset_sum {ι : Type*} (s : Finset ι)
    (f : ι → ℝ → ℝ) (f' : ι → ℝ) (t : ℝ)
    (hf : ∀ k ∈ s, HasDerivAt (f k) (f' k) t) :
    HasDerivAt (fun x => ∑ k ∈ s, f k x) (∑ k ∈ s, f' k) t := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa using hasDerivAt_const t (0 : ℝ)
  | @insert a u ha ih =>
    have h1 := hf a (Finset.mem_insert_self a u)
    have h2 := ih fun k hk => hf k (Finset.mem_insert_of_mem hk)
    simpa only [Finset.sum_insert ha] using h1.fun_add h2

theorem hasMatrixDerivAt_transpose {p q : ℕ} {M : ℝ → Matrix (Fin p) (Fin q) ℝ}
    {M' : Matrix (Fin p) (Fin q) ℝ} {t : ℝ} (hM : HasMatrixDerivAt M M' t) :
    HasMatrixDerivAt (fun s => (M s)ᵀ) M'ᵀ t :=
  fun i j => hM j i

theorem hasMatrixDerivAt_sub {p q : ℕ} {M N : ℝ → Matrix (Fin p) (Fin q) ℝ}
    {M' N' : Matrix (Fin p) (Fin q) ℝ} {t : ℝ}
    (hM : HasMatrixDerivAt M M' t) (hN : HasMatrixDerivAt N N' t) :
    HasMatrixDerivAt (fun s => M s - N s) (M' - N') t :=
  fun i j => (hM i j).sub (hN i j)

theorem hasMatrixDerivAt_mul {p q l : ℕ}
    {M : ℝ → Matrix (Fin p) (Fin q) ℝ} {M' : Matrix (Fin p) (Fin q) ℝ}
    {N : ℝ → Matrix (Fin q) (Fin l) ℝ} {N' : Matrix (Fin q) (Fin l) ℝ} {t : ℝ}
    (hM : HasMatrixDerivAt M M' t) (hN : HasMatrixDerivAt N N' t) :
    HasMatrixDerivAt (fun s => M s * N s) (M' * N t + M t * N') t := by
  intro i j
  have hterm : ∀ k ∈ (Finset.univ : Finset (Fin q)),
      HasDerivAt (fun s => M s i k * N s k j) (M' i k * N t k j + M t i k * N' k j) t :=
    fun k _ => (hM i k).mul (hN k j)
  have hsum := hasDerivAt_finset_sum Finset.univ _ _ t hterm
  simpa only [Matrix.mul_apply, Matrix.add_apply, Finset.sum_add_distrib] using hsum

theorem hasMatrixDerivAt_smul {p q : ℕ} {c : ℝ → ℝ} {c' : ℝ}
    {M : ℝ → Matrix (Fin p) (Fin q) ℝ} {M' : Matrix (Fin p) (Fin q) ℝ} {t : ℝ}
    (hc : HasDerivAt c c' t) (hM : HasMatrixDerivAt M M' t) :
    HasMatrixDerivAt (fun s => c s • M s) (c' • M t + c t • M') t := by
  intro i j
  simpa only [Matrix.smul_apply, Matrix.add_apply, smul_eq_mul] using hc.fun_mul (hM i j)

/-- Zero matrix derivative everywhere implies a constant matrix trajectory `M t = M 0`. -/
theorem const_of_hasMatrixDerivAt_zero {p q : ℕ} {M : ℝ → Matrix (Fin p) (Fin q) ℝ}
    (h0 : ∀ t : ℝ, HasMatrixDerivAt M 0 t) (t : ℝ) :
    M t = M 0 := by
  ext i j
  exact is_const_of_deriv_eq_zero
    (fun s => (h0 s i j).differentiableAt) (fun s => (h0 s i j).deriv) t 0

/-- **Continuous Noether Derivative Identity:**
along factorized gradient flow `B' = -G Aᵀ`, `A' = -Bᵀ G` (for arbitrary gradient field `G(t)`),
the time derivative of the Gram imbalance `B(t)ᵀ B(t) - A(t) A(t)ᵀ` vanishes identically. -/
theorem noether_gramImbalance_deriv_zero {m r n : ℕ}
    (B : ℝ → Matrix (Fin m) (Fin r) ℝ) (A : ℝ → Matrix (Fin r) (Fin n) ℝ)
    (G : ℝ → Matrix (Fin m) (Fin n) ℝ) (t : ℝ)
    (hB : HasMatrixDerivAt B (-(G t * (A t)ᵀ)) t)
    (hA : HasMatrixDerivAt A (-((B t)ᵀ * G t)) t) :
    HasMatrixDerivAt (fun s => gramImbalance (B s) (A s)) 0 t := by
  have hBtB := hasMatrixDerivAt_mul (hasMatrixDerivAt_transpose hB) hB
  have hAAt := hasMatrixDerivAt_mul hA (hasMatrixDerivAt_transpose hA)
  have hsub := hasMatrixDerivAt_sub hBtB hAAt
  have hzero :
      ((-(G t * (A t)ᵀ))ᵀ * B t + (B t)ᵀ * (-(G t * (A t)ᵀ))) -
        (-((B t)ᵀ * G t) * (A t)ᵀ + A t * (-((B t)ᵀ * G t))ᵀ) = 0 := by
    simp only [Matrix.transpose_neg, Matrix.transpose_mul, Matrix.transpose_transpose,
      Matrix.neg_mul, Matrix.mul_neg, Matrix.mul_assoc]
    abel
  rwa [hzero] at hsub

/-- **Noether's Balancedness Conservation Theorem:**
under factorized gradient flow `B' = -G Aᵀ`, `A' = -Bᵀ G`, the Gram imbalance tensor
`B(t)ᵀ B(t) - A(t) A(t)ᵀ` is strictly conserved for all `t : ℝ`. -/
theorem noether_gramImbalance_conserved {m r n : ℕ}
    (B : ℝ → Matrix (Fin m) (Fin r) ℝ) (A : ℝ → Matrix (Fin r) (Fin n) ℝ)
    (G : ℝ → Matrix (Fin m) (Fin n) ℝ)
    (hB : ∀ t, HasMatrixDerivAt B (-(G t * (A t)ᵀ)) t)
    (hA : ∀ t, HasMatrixDerivAt A (-((B t)ᵀ * G t)) t) (t : ℝ) :
    gramImbalance (B t) (A t) = gramImbalance (B 0) (A 0) :=
  const_of_hasMatrixDerivAt_zero
    (fun s => noether_gramImbalance_deriv_zero B A G s (hB s) (hA s)) t

/-- Any balanced initialization (`B(0)ᵀ B(0) = A(0) A(0)ᵀ`) stays permanently on the global
minimum-Frobenius-cost balanced-Gram manifold across the entire `GL(r)` gauge orbit. -/
theorem noether_balanced_init_stays_lora_optimal {m r n : ℕ}
    (B : ℝ → Matrix (Fin m) (Fin r) ℝ) (A : ℝ → Matrix (Fin r) (Fin n) ℝ)
    (G : ℝ → Matrix (Fin m) (Fin n) ℝ)
    (hB : ∀ t, HasMatrixDerivAt B (-(G t * (A t)ᵀ)) t)
    (hA : ∀ t, HasMatrixDerivAt A (-((B t)ᵀ * G t)) t)
    (hbal0 : (B 0)ᵀ * B 0 = A 0 * (A 0)ᵀ) (t : ℝ) :
    (B t)ᵀ * B t = A t * (A t)ᵀ ∧
      ∀ U : (Matrix (Fin r) (Fin r) ℝ)ˣ,
        loraCost (B t) (A t) ≤ loraCost (B t * U.val) (U.inv * A t) := by
  have hcons := noether_gramImbalance_conserved B A G hB hA t
  have hbal_t : (B t)ᵀ * B t = A t * (A t)ᵀ := by
    rw [← gramImbalance_eq_zero_iff, hcons, gramImbalance_eq_zero_iff]
    exact hbal0
  exact ⟨hbal_t, lora_balanced_gram_is_optimal (B t) (A t) hbal_t⟩

theorem frobSq_sub_eq_trace_gramImbalance {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    frobSq B - frobSq A = (gramImbalance B A).trace := by
  rw [frobSq_eq_trace_transpose_mul B, frobSq_eq_trace_mul_transpose A, gramImbalance,
    Matrix.trace_sub]

theorem noether_frobSq_diff_conserved {m r n : ℕ}
    (B : ℝ → Matrix (Fin m) (Fin r) ℝ) (A : ℝ → Matrix (Fin r) (Fin n) ℝ)
    (G : ℝ → Matrix (Fin m) (Fin n) ℝ)
    (hB : ∀ t, HasMatrixDerivAt B (-(G t * (A t)ᵀ)) t)
    (hA : ∀ t, HasMatrixDerivAt A (-((B t)ᵀ * G t)) t) (t : ℝ) :
    frobSq (B t) - frobSq (A t) = frobSq (B 0) - frobSq (A 0) := by
  rw [frobSq_sub_eq_trace_gramImbalance, frobSq_sub_eq_trace_gramImbalance,
    noether_gramImbalance_conserved B A G hB hA t]

/-- Rank-1 AM-GM balance conservation: a balanced coupled pair stays at the AM-GM edit-cost floor
`2 ‖u(t)‖ ‖d(t)‖` permanently along factorized gradient flow. -/
theorem noether_rank1_stays_amgm_optimal {m n : ℕ}
    (B : ℝ → Matrix (Fin m) (Fin 1) ℝ) (A : ℝ → Matrix (Fin 1) (Fin n) ℝ)
    (G : ℝ → Matrix (Fin m) (Fin n) ℝ)
    (hB : ∀ t, HasMatrixDerivAt B (-(G t * (A t)ᵀ)) t)
    (hA : ∀ t, HasMatrixDerivAt A (-((B t)ᵀ * G t)) t)
    (hbal0 : frobSq (B 0) = frobSq (A 0)) (t : ℝ) :
    frobSq (B t) = frobSq (A t) ∧
      gaugeEditCost 1 (WithLp.toLp 2 (fun j => A t 0 j)) (WithLp.toLp 2 (fun i => B t i 0)) =
        2 * (‖WithLp.toLp 2 (fun j => A t 0 j)‖ * ‖WithLp.toLp 2 (fun i => B t i 0)‖) := by
  have hdiff := noether_frobSq_diff_conserved B A G hB hA t
  have hfeq : frobSq (B t) = frobSq (A t) := by linarith
  have hnormA : ‖WithLp.toLp 2 (fun j => A t 0 j)‖ ^ 2 = frobSq (A t) := by
    rw [EuclideanSpace.norm_sq_eq]; simp [frobSq, Real.norm_eq_abs, sq_abs]
  have hnormB : ‖WithLp.toLp 2 (fun i => B t i 0)‖ ^ 2 = frobSq (B t) := by
    rw [EuclideanSpace.norm_sq_eq]; simp [frobSq, Real.norm_eq_abs, sq_abs]
  have hnorm_eq : ‖WithLp.toLp 2 (fun j => A t 0 j)‖ = ‖WithLp.toLp 2 (fun i => B t i 0)‖ := by
    nlinarith [norm_nonneg (WithLp.toLp 2 (fun j => A t 0 j)),
      norm_nonneg (WithLp.toLp 2 (fun i => B t i 0))]
  refine ⟨hfeq, ?_⟩
  rw [gaugeEditCost_eq_min_iff_balanced one_ne_zero, one_smul, inv_one, one_smul]
  exact hnorm_eq

/-- Adjacent-pair Noether conservation in deep linear chains. -/
theorem noether_chain_adjacent_conserved {d₂ d₁ d₀ : ℕ}
    (W₂ : ℝ → Matrix (Fin d₂) (Fin d₁) ℝ) (W₁ : ℝ → Matrix (Fin d₁) (Fin d₀) ℝ)
    (G_prod : ℝ → Matrix (Fin d₂) (Fin d₀) ℝ)
    (hW₂ : ∀ t, HasMatrixDerivAt W₂ (-(G_prod t * (W₁ t)ᵀ)) t)
    (hW₁ : ∀ t, HasMatrixDerivAt W₁ (-((W₂ t)ᵀ * G_prod t)) t) (t : ℝ) :
    (W₂ t)ᵀ * W₂ t - W₁ t * (W₁ t)ᵀ = (W₂ 0)ᵀ * W₂ 0 - W₁ 0 * (W₁ 0)ᵀ :=
  noether_gramImbalance_conserved W₂ W₁ G_prod hW₂ hW₁ t

end ContinuousNoether

section WeightDecayContraction

/-- Under weight-decayed factorized gradient flow `B' = -G Aᵀ - λ B`, `A' = -Bᵀ G - λ A`,
the Gram imbalance satisfies `I'(t) = -(2 λ) • I(t)`. -/
theorem weightDecay_gramImbalance_deriv {m r n : ℕ} (lam : ℝ)
    (B : ℝ → Matrix (Fin m) (Fin r) ℝ) (A : ℝ → Matrix (Fin r) (Fin n) ℝ)
    (G : ℝ → Matrix (Fin m) (Fin n) ℝ) (t : ℝ)
    (hB : HasMatrixDerivAt B (-(G t * (A t)ᵀ) - lam • B t) t)
    (hA : HasMatrixDerivAt A (-((B t)ᵀ * G t) - lam • A t) t) :
    HasMatrixDerivAt (fun s => gramImbalance (B s) (A s))
      (-(2 * lam) • gramImbalance (B t) (A t)) t := by
  have hBtB := hasMatrixDerivAt_mul (hasMatrixDerivAt_transpose hB) hB
  have hAAt := hasMatrixDerivAt_mul hA (hasMatrixDerivAt_transpose hA)
  have hsub := hasMatrixDerivAt_sub hBtB hAAt
  have hval :
      ((-(G t * (A t)ᵀ) - lam • B t)ᵀ * B t + (B t)ᵀ * (-(G t * (A t)ᵀ) - lam • B t)) -
        ((-((B t)ᵀ * G t) - lam • A t) * (A t)ᵀ + A t * (-((B t)ᵀ * G t) - lam • A t)ᵀ) =
      -(2 * lam) • gramImbalance (B t) (A t) := by
    ext i j
    simp only [gramImbalance, Matrix.transpose_sub, Matrix.transpose_neg, Matrix.transpose_mul,
      Matrix.transpose_smul, Matrix.transpose_transpose, Matrix.sub_mul, Matrix.mul_sub,
      Matrix.neg_mul, Matrix.mul_neg, Matrix.smul_mul, Matrix.mul_smul, Matrix.mul_assoc,
      Matrix.sub_apply, Matrix.add_apply, Matrix.neg_apply, Matrix.smul_apply, smul_eq_mul]
    ring
  rwa [hval] at hsub

theorem weightDecay_gramImbalance_integrating_deriv_zero {m r n : ℕ} (lam : ℝ)
    (B : ℝ → Matrix (Fin m) (Fin r) ℝ) (A : ℝ → Matrix (Fin r) (Fin n) ℝ)
    (G : ℝ → Matrix (Fin m) (Fin n) ℝ) (t : ℝ)
    (hB : HasMatrixDerivAt B (-(G t * (A t)ᵀ) - lam • B t) t)
    (hA : HasMatrixDerivAt A (-((B t)ᵀ * G t) - lam • A t) t) :
    HasMatrixDerivAt (fun s => Real.exp (2 * lam * s) • gramImbalance (B s) (A s)) 0 t := by
  have hexp : HasDerivAt (fun s : ℝ => Real.exp (2 * lam * s))
      (Real.exp (2 * lam * t) * (2 * lam)) t := by
    have hlin : HasDerivAt (fun s : ℝ => 2 * lam * s) (2 * lam) t := by
      simpa using (hasDerivAt_id t).const_mul (2 * lam)
    exact hlin.exp
  have hprod := hasMatrixDerivAt_smul hexp (weightDecay_gramImbalance_deriv lam B A G t hB hA)
  have hzero :
      (Real.exp (2 * lam * t) * (2 * lam)) • gramImbalance (B t) (A t) +
        Real.exp (2 * lam * t) • (-(2 * lam) • gramImbalance (B t) (A t)) = 0 := by
    ext i j
    simp only [Matrix.add_apply, Matrix.smul_apply, Matrix.zero_apply, smul_eq_mul]
    ring
  rwa [hzero] at hprod

/-- **Exact Closed-Form Weight-Decay Contraction:** `I(t) = exp(-2 λ t) • I(0)` for all `t : ℝ`. -/
theorem weightDecay_gramImbalance_exact {m r n : ℕ} (lam : ℝ)
    (B : ℝ → Matrix (Fin m) (Fin r) ℝ) (A : ℝ → Matrix (Fin r) (Fin n) ℝ)
    (G : ℝ → Matrix (Fin m) (Fin n) ℝ)
    (hB : ∀ t, HasMatrixDerivAt B (-(G t * (A t)ᵀ) - lam • B t) t)
    (hA : ∀ t, HasMatrixDerivAt A (-((B t)ᵀ * G t) - lam • A t) t) (t : ℝ) :
    gramImbalance (B t) (A t) = Real.exp (-(2 * lam * t)) • gramImbalance (B 0) (A 0) := by
  have hconst := const_of_hasMatrixDerivAt_zero
    (fun s => weightDecay_gramImbalance_integrating_deriv_zero lam B A G s (hB s) (hA s)) t
  simp only [mul_zero, Real.exp_zero, one_smul] at hconst
  have hmul := congrArg (fun M => Real.exp (-(2 * lam * t)) • M) hconst
  rw [smul_smul, ← Real.exp_add, neg_add_cancel, Real.exp_zero, one_smul] at hmul
  exact hmul

/-- Squared Frobenius norm of the Gram imbalance decays strictly at rate `exp(-4 λ t)`. -/
theorem weightDecay_gramImbalance_frobSq_decay {m r n : ℕ} (lam : ℝ)
    (B : ℝ → Matrix (Fin m) (Fin r) ℝ) (A : ℝ → Matrix (Fin r) (Fin n) ℝ)
    (G : ℝ → Matrix (Fin m) (Fin n) ℝ)
    (hB : ∀ t, HasMatrixDerivAt B (-(G t * (A t)ᵀ) - lam • B t) t)
    (hA : ∀ t, HasMatrixDerivAt A (-((B t)ᵀ * G t) - lam • A t) t) (t : ℝ) :
    frobSq (gramImbalance (B t) (A t)) =
      Real.exp (-(4 * lam * t)) * frobSq (gramImbalance (B 0) (A 0)) := by
  rw [weightDecay_gramImbalance_exact lam B A G hB hA t]
  unfold frobSq
  have hsq : Real.exp (-(2 * lam * t)) ^ 2 = Real.exp (-(4 * lam * t)) := by
    rw [sq, ← Real.exp_add]; congr 1; ring
  simp only [Matrix.smul_apply, smul_eq_mul, mul_pow, hsq, ← Finset.mul_sum]

/-- Exponential convergence of both entrywise Gram imbalance and its squared Frobenius norm to `0`
for every `λ > 0`. -/
theorem weightDecay_gramImbalance_tendsto_zero {m r n : ℕ} {lam : ℝ} (hlam : 0 < lam)
    (B : ℝ → Matrix (Fin m) (Fin r) ℝ) (A : ℝ → Matrix (Fin r) (Fin n) ℝ)
    (G : ℝ → Matrix (Fin m) (Fin n) ℝ)
    (hB : ∀ t, HasMatrixDerivAt B (-(G t * (A t)ᵀ) - lam • B t) t)
    (hA : ∀ t, HasMatrixDerivAt A (-((B t)ᵀ * G t) - lam • A t) t) :
    (∀ i j, Tendsto (fun t => gramImbalance (B t) (A t) i j) atTop (nhds 0)) ∧
      Tendsto (fun t => frobSq (gramImbalance (B t) (A t))) atTop (nhds 0) := by
  have hexp2 : Tendsto (fun t : ℝ => Real.exp (-(2 * lam * t))) atTop (nhds 0) :=
    Real.tendsto_exp_atBot.comp
      (tendsto_neg_atTop_atBot.comp
        (Tendsto.const_mul_atTop (by positivity : 0 < 2 * lam) tendsto_id))
  have hexp4 : Tendsto (fun t : ℝ => Real.exp (-(4 * lam * t))) atTop (nhds 0) :=
    Real.tendsto_exp_atBot.comp
      (tendsto_neg_atTop_atBot.comp
        (Tendsto.const_mul_atTop (by positivity : 0 < 4 * lam) tendsto_id))
  constructor
  · intro i j
    have heq : (fun t => gramImbalance (B t) (A t) i j) =
        fun t => Real.exp (-(2 * lam * t)) * gramImbalance (B 0) (A 0) i j := by
      funext t; rw [weightDecay_gramImbalance_exact lam B A G hB hA t]; simp
    rw [heq]
    simpa only [zero_mul] using hexp2.mul_const (gramImbalance (B 0) (A 0) i j)
  · have heq : (fun t => frobSq (gramImbalance (B t) (A t))) =
        fun t => Real.exp (-(4 * lam * t)) * frobSq (gramImbalance (B 0) (A 0)) := by
      funext t; exact weightDecay_gramImbalance_frobSq_decay lam B A G hB hA t
    rw [heq]
    simpa only [zero_mul] using hexp4.mul_const (frobSq (gramImbalance (B 0) (A 0)))

theorem weightDecay_frobSq_diff_exact_and_tendsto_zero {m r n : ℕ} {lam : ℝ} (hlam : 0 < lam)
    (B : ℝ → Matrix (Fin m) (Fin r) ℝ) (A : ℝ → Matrix (Fin r) (Fin n) ℝ)
    (G : ℝ → Matrix (Fin m) (Fin n) ℝ)
    (hB : ∀ t, HasMatrixDerivAt B (-(G t * (A t)ᵀ) - lam • B t) t)
    (hA : ∀ t, HasMatrixDerivAt A (-((B t)ᵀ * G t) - lam • A t) t) :
    (∀ t, frobSq (B t) - frobSq (A t) =
      Real.exp (-(2 * lam * t)) * (frobSq (B 0) - frobSq (A 0))) ∧
    Tendsto (fun t => frobSq (B t) - frobSq (A t)) atTop (nhds 0) := by
  have hexact : ∀ t, frobSq (B t) - frobSq (A t) =
      Real.exp (-(2 * lam * t)) * (frobSq (B 0) - frobSq (A 0)) := fun t => by
    rw [frobSq_sub_eq_trace_gramImbalance, frobSq_sub_eq_trace_gramImbalance,
      weightDecay_gramImbalance_exact lam B A G hB hA t, Matrix.trace_smul, smul_eq_mul]
  refine ⟨hexact, ?_⟩
  have hexp2 : Tendsto (fun t : ℝ => Real.exp (-(2 * lam * t))) atTop (nhds 0) :=
    Real.tendsto_exp_atBot.comp
      (tendsto_neg_atTop_atBot.comp
        (Tendsto.const_mul_atTop (by positivity : 0 < 2 * lam) tendsto_id))
  rw [show (fun t => frobSq (B t) - frobSq (A t)) =
      fun t => Real.exp (-(2 * lam * t)) * (frobSq (B 0) - frobSq (A 0)) from funext hexact]
  simpa only [zero_mul] using hexp2.mul_const (frobSq (B 0) - frobSq (A 0))

end WeightDecayContraction

section DiscreteNoetherDefect

def gdStepB {m r n : ℕ} (η : ℝ) (G : Matrix (Fin m) (Fin n) ℝ)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    Matrix (Fin m) (Fin r) ℝ :=
  B - η • (G * Aᵀ)

def gdStepA {m r n : ℕ} (η : ℝ) (G : Matrix (Fin m) (Fin n) ℝ)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    Matrix (Fin r) (Fin n) ℝ :=
  A - η • (Bᵀ * G)

def gdWeightDecayStepB {m r n : ℕ} (η lam : ℝ) (G : Matrix (Fin m) (Fin n) ℝ)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    Matrix (Fin m) (Fin r) ℝ :=
  (1 - η * lam) • B - η • (G * Aᵀ)

def gdWeightDecayStepA {m r n : ℕ} (η lam : ℝ) (G : Matrix (Fin m) (Fin n) ℝ)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    Matrix (Fin r) (Fin n) ℝ :=
  (1 - η * lam) • A - η • (Bᵀ * G)

/-- **Exact Discrete-Step Weight-Decayed `O(η²)` Noether Defect Identity:**
the linear `O(η)` cross-terms cancel identically, yielding
`I(B₁, A₁) = (1 - η λ)² • I(B, A) + η² • (A Gᵀ G Aᵀ - Bᵀ G Gᵀ B)`. -/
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

theorem discrete_gd_noether_defect_exact {m r n : ℕ} (η : ℝ)
    (G : Matrix (Fin m) (Fin n) ℝ)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    gramImbalance (gdStepB η G B A) (gdStepA η G B A) =
      gramImbalance B A + (η ^ 2) • (A * Gᵀ * G * Aᵀ - Bᵀ * G * Gᵀ * B) := by
  simpa [gdWeightDecayStepB, gdWeightDecayStepA, gdStepB, gdStepA] using
    discrete_gd_weightDecay_noether_defect_exact η 0 G B A

theorem discrete_gd_defect_zero_iff {m r n : ℕ} (η : ℝ)
    (G : Matrix (Fin m) (Fin n) ℝ)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    gramImbalance (gdStepB η G B A) (gdStepA η G B A) = gramImbalance B A ↔
      η = 0 ∨ A * Gᵀ * G * Aᵀ = Bᵀ * G * Gᵀ * B := by
  rw [discrete_gd_noether_defect_exact, add_eq_left, smul_eq_zero, sq_eq_zero_iff, sub_eq_zero]

/-- Constructive symmetry-breaking witness: a strictly balanced initialization is kicked off the
balanced manifold in 1 step with exact defect `-η² ≠ 0` for every `η ≠ 0`. -/
theorem discrete_gd_breaks_balanced_init_witness {η : ℝ} (hη : η ≠ 0) :
    let B : Matrix (Fin 2) (Fin 1) ℝ := Matrix.of fun i _ => if i = 0 then 1 else 0
    let A : Matrix (Fin 1) (Fin 2) ℝ := Matrix.of fun _ j => if j = 0 then 1 else 0
    let G : Matrix (Fin 2) (Fin 2) ℝ := Matrix.of fun i j => if i = 0 ∧ j = 1 then 1 else 0
    gramImbalance B A = 0 ∧
      gramImbalance (gdStepB η G B A) (gdStepA η G B A) 0 0 = -(η ^ 2) ∧
      gramImbalance (gdStepB η G B A) (gdStepA η G B A) ≠ 0 := by
  intro B A G
  have hbal : gramImbalance B A = 0 := by
    ext i j; fin_cases i; fin_cases j
    simp [gramImbalance, B, A, Matrix.mul_apply]
  have hval : gramImbalance (gdStepB η G B A) (gdStepA η G B A) 0 0 = -(η ^ 2) := by
    rw [discrete_gd_noether_defect_exact, hbal, zero_add]
    simp only [Matrix.smul_apply, Matrix.sub_apply, smul_eq_mul, B, A, G, Matrix.mul_apply,
      Matrix.transpose_apply, Fin.sum_univ_two, Matrix.of_apply, Fin.isValue]
    norm_num
  refine ⟨hbal, hval, fun h0 => ?_⟩
  have h00 := congrFun (congrFun h0 0) 0
  rw [hval, Matrix.zero_apply] at h00
  exact hη (sq_eq_zero_iff.mp (neg_eq_zero.mp h00))

end DiscreteNoetherDefect

section ScaleInvariantNormGrowth

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Positive scale invariance of a functional `L : E → ℝ`. -/
def IsPosScaleInvariant (L : E → ℝ) : Prop :=
  ∀ (α : ℝ), 0 < α → ∀ w : E, L (α • w) = L w

/-- Concrete witness: `eps = 0` normalized readout `w ↦ f (normVec D 0 w)` is positive scale
invariant for every `D : ℝ` and downstream objective `f`. -/
theorem normVec_zero_eps_pos_scale_invariant (D : ℝ) (f : E → ℝ) :
    IsPosScaleInvariant (fun w : E => f (normVec D 0 w)) := by
  intro α hα w
  apply congrArg f
  unfold normVec normScale
  rw [norm_smul, Real.norm_of_nonneg hα.le, mul_pow, mul_div_assoc, zero_add, zero_add,
    Real.sqrt_mul (sq_nonneg α), Real.sqrt_sq hα.le, mul_inv, smul_smul]
  congr 1; field_simp [hα.ne']

/-- **Euler's Radial Orthogonality Theorem:** for any positive-scale-invariant objective `L` with
Fréchet gradient `g` at `w`, `⟨w, g⟩ = 0` identically. -/
theorem euler_radial_orthogonality (L : E → ℝ) (w g : E)
    (hscale : IsPosScaleInvariant L) (hgrad : HasFDerivAt L (innerSL ℝ g) w) :
    inner ℝ w g = 0 := by
  have hray : HasDerivAt (fun α : ℝ => α • w) w 1 := by
    simpa only [one_smul] using (hasDerivAt_id' (1 : ℝ)).smul_const w
  have hcomp : HasDerivAt (fun α : ℝ => L (α • w)) ((innerSL ℝ g) w) 1 := by
    have h1 : (1 : ℝ) • w = w := one_smul ℝ w
    rw [← h1] at hgrad
    exact hgrad.comp_hasDerivAt (1 : ℝ) hray
  have hev : (fun α : ℝ => L (α • w)) =ᶠ[nhds (1 : ℝ)] (fun _ : ℝ => L w) :=
    Filter.eventually_of_mem (Ioi_mem_nhds zero_lt_one) fun α hα => hscale α hα w
  have hconst : HasDerivAt (fun α : ℝ => L (α • w)) 0 1 :=
    (hasDerivAt_const (1 : ℝ) (L w)).congr_of_eventuallyEq hev
  rw [real_inner_comm]
  exact hcomp.unique hconst

theorem hasDerivAt_norm_sq {w : ℝ → E} {w' : E} {t : ℝ} (hw : HasDerivAt w w' t) :
    HasDerivAt (fun s => ‖w s‖ ^ 2) (2 * inner ℝ (w t) w') t := by
  have hinner := hw.inner ℝ hw
  have heq : (fun s => inner ℝ (w s) (w s)) = fun s => ‖w s‖ ^ 2 :=
    funext fun s => real_inner_self_eq_norm_sq (w s)
  have hval : inner ℝ (w t) w' + inner ℝ w' (w t) = 2 * inner ℝ (w t) w' := by
    rw [real_inner_comm w' (w t)]; ring
  rw [heq, hval] at hinner
  exact hinner

/-- Continuous scale-invariant gradient flow conserves `‖w(t)‖² = ‖w(0)‖²` identically. -/
theorem scaleInvariant_flow_norm_sq_conserved (w g : ℝ → E)
    (hflow : ∀ t, HasDerivAt w (-g t) t)
    (horth : ∀ t, inner ℝ (w t) (g t) = 0) (t : ℝ) :
    ‖w t‖ ^ 2 = ‖w 0‖ ^ 2 ∧ ‖w t‖ = ‖w 0‖ := by
  have h0 : ∀ s, HasDerivAt (fun u => ‖w u‖ ^ 2) 0 s := fun s => by
    have h := hasDerivAt_norm_sq (hflow s)
    rw [inner_neg_right, horth s, neg_zero, mul_zero] at h; exact h
  have hsq : ‖w t‖ ^ 2 = ‖w 0‖ ^ 2 :=
    is_const_of_deriv_eq_zero (fun s => (h0 s).differentiableAt) (fun s => (h0 s).deriv) t 0
  exact ⟨hsq, by nlinarith [norm_nonneg (w t), norm_nonneg (w 0)]⟩

/-- Weight-decayed continuous scale-invariant flow obeys `‖w(t)‖² = exp(-2 λ t) ‖w(0)‖²`. -/
theorem scaleInvariant_weightDecay_norm_sq_exact (lam : ℝ) (w g : ℝ → E)
    (hflow : ∀ t, HasDerivAt w (-g t - lam • w t) t)
    (horth : ∀ t, inner ℝ (w t) (g t) = 0) (t : ℝ) :
    ‖w t‖ ^ 2 = Real.exp (-(2 * lam * t)) * ‖w 0‖ ^ 2 := by
  have h0 : ∀ s, HasDerivAt (fun u => Real.exp (2 * lam * u) * ‖w u‖ ^ 2) 0 s := fun s => by
    have hexp : HasDerivAt (fun u : ℝ => Real.exp (2 * lam * u))
        (Real.exp (2 * lam * s) * (2 * lam)) s := by
      have hlin : HasDerivAt (fun u : ℝ => 2 * lam * u) (2 * lam) s := by
        simpa using (hasDerivAt_id s).const_mul (2 * lam)
      exact hlin.exp
    have hnsq := hasDerivAt_norm_sq (hflow s)
    have hval : 2 * inner ℝ (w s) (-g s - lam • w s) = -(2 * lam) * ‖w s‖ ^ 2 := by
      rw [inner_sub_right, inner_neg_right, inner_smul_right, horth s, real_inner_self_eq_norm_sq]
      ring
    rw [hval] at hnsq
    exact (hexp.mul hnsq).congr_deriv (by ring)
  have hconst : Real.exp (2 * lam * t) * ‖w t‖ ^ 2 = Real.exp (2 * lam * 0) * ‖w 0‖ ^ 2 :=
    is_const_of_deriv_eq_zero (fun s => (h0 s).differentiableAt) (fun s => (h0 s).deriv) t 0
  simp only [mul_zero, Real.exp_zero, one_mul] at hconst
  have hmul := congrArg (fun x => Real.exp (-(2 * lam * t)) * x) hconst
  rw [← mul_assoc, ← Real.exp_add, neg_add_cancel, Real.exp_zero, one_mul] at hmul
  exact hmul

/-- Discrete GD monotone radial norm growth: `‖w - η • g‖² = ‖w‖² + η² ‖g‖²`. -/
theorem scaleInvariant_gd_norm_sq_growth (w g : E) (η : ℝ) (horth : inner ℝ w g = 0) :
    ‖w - η • g‖ ^ 2 = ‖w‖ ^ 2 + η ^ 2 * ‖g‖ ^ 2 := by
  rw [norm_sub_sq_real, inner_smul_right, horth, norm_smul, Real.norm_eq_abs, mul_pow, sq_abs]
  ring

theorem scaleInvariant_gd_norm_strict_growth {w g : E} {η : ℝ}
    (horth : inner ℝ w g = 0) (hη : η ≠ 0) (hg : g ≠ 0) :
    ‖w‖ < ‖w - η • g‖ := by
  have hsq := scaleInvariant_gd_norm_sq_growth w g η horth
  have hpos : 0 < η ^ 2 * ‖g‖ ^ 2 :=
    mul_pos (sq_pos_of_ne_zero hη) (sq_pos_of_ne_zero (norm_ne_zero_iff.mpr hg))
  nlinarith [norm_nonneg w, norm_nonneg (w - η • g)]

theorem scaleInvariant_gd_iter_norm_sq (w g : ℕ → E) (η : ℕ → ℝ) (T : ℕ)
    (hstep : ∀ t, w (t + 1) = w t - η t • g t)
    (horth : ∀ t, inner ℝ (w t) (g t) = 0) :
    ‖w T‖ ^ 2 = ‖w 0‖ ^ 2 + ∑ t ∈ Finset.range T, η t ^ 2 * ‖g t‖ ^ 2 := by
  induction T with
  | zero => simp
  | succ n ih =>
    rw [Finset.sum_range_succ, hstep n, scaleInvariant_gd_norm_sq_growth (w n) (g n) (η n) (horth n),
      ih]
    ring

theorem scaleInvariant_gd_weightDecay_norm_sq (w g : E) (η lam : ℝ)
    (horth : inner ℝ w g = 0) :
    ‖(1 - η * lam) • w - η • g‖ ^ 2 = (1 - η * lam) ^ 2 * ‖w‖ ^ 2 + η ^ 2 * ‖g‖ ^ 2 := by
  rw [norm_sub_sq_real, inner_smul_left, inner_smul_right, horth, norm_smul, norm_smul,
    Real.norm_eq_abs, Real.norm_eq_abs, mul_pow, mul_pow, sq_abs, sq_abs]
  ring

/-- **Exact Equilibrium Radius of Weight-Decayed Scale-Invariant GD:**
under `w' = (1 - η λ) w - η g` with `⟨w, g⟩ = 0` and `0 < η λ < 2`,
`‖w'‖² = ‖w‖² ↔ ‖w‖² = η ‖g‖² / (λ (2 - η λ))`. -/
theorem scaleInvariant_gd_weightDecay_equilibrium_iff {w g : E} {η lam : ℝ}
    (horth : inner ℝ w g = 0) (hη : 0 < η) (hlam : 0 < lam) (hstab : η * lam < 2) :
    ‖(1 - η * lam) • w - η • g‖ ^ 2 = ‖w‖ ^ 2 ↔
      ‖w‖ ^ 2 = η * ‖g‖ ^ 2 / (lam * (2 - η * lam)) := by
  rw [scaleInvariant_gd_weightDecay_norm_sq w g η lam horth]
  have hden : lam * (2 - η * lam) ≠ 0 := mul_ne_zero hlam.ne' (by linarith)
  constructor
  · intro heq
    have h1 : η * (lam * (2 - η * lam) * ‖w‖ ^ 2 - η * ‖g‖ ^ 2) = 0 := by linarith
    have h2 : lam * (2 - η * lam) * ‖w‖ ^ 2 = η * ‖g‖ ^ 2 :=
      sub_eq_zero.mp ((mul_eq_zero.mp h1).resolve_left hη.ne')
    rw [eq_div_iff hden]; linarith
  · intro heq
    have h1 : ‖w‖ ^ 2 * (lam * (2 - η * lam)) = η * ‖g‖ ^ 2 := (eq_div_iff hden).mp heq
    nlinarith

/-- **`1 / R_t` Angular-Inertia Suppression for Scale-Invariant Discrete GD:**
monotone radial norm growth `R_t = √(‖w₀‖² + ∑_{s < t} η_s² ‖g_s‖²)` suppresses normalized angular
updates inversely in `R_t`. -/
theorem scaleInvariant_gd_angular_inertia_suppression {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (w g : ℕ → E) (η B : ℕ → ℝ) (t : ℕ)
    (hstep : ∀ s, w (s + 1) = w s - η s • g s)
    (horth : ∀ s, inner ℝ (w s) (g s) = 0)
    (hw0 : 0 < ‖w 0‖)
    (hb : ‖g t‖ ≤ B t) :
    let R_t := Real.sqrt (‖w 0‖ ^ 2 + ∑ s ∈ Finset.range t, η s ^ 2 * ‖g s‖ ^ 2)
    0 < R_t ∧ R_t = ‖w t‖ ∧
      ‖normVec D eps (w (t + 1)) - normVec D eps (w t)‖ ≤
        Real.sqrt D * (|η t| * B t) / R_t := by
  intro R_t
  have hwt_sq := scaleInvariant_gd_iter_norm_sq w g η t hstep horth
  have hRt_eq : R_t = ‖w t‖ := by
    dsimp only [R_t]; rw [← hwt_sq, Real.sqrt_sq (norm_nonneg _)]
  have hsum_nn : 0 ≤ ∑ s ∈ Finset.range t, η s ^ 2 * ‖g s‖ ^ 2 :=
    Finset.sum_nonneg fun s _ => mul_nonneg (sq_nonneg _) (sq_nonneg _)
  have hRt_pos : 0 < R_t := Real.sqrt_pos.mpr (by nlinarith)
  have hgrow : R_t ≤ ‖w (t + 1)‖ := by
    rw [hRt_eq]
    have hsq1 := scaleInvariant_gd_norm_sq_growth (w t) (g t) (η t) (horth t)
    rw [← hstep t] at hsq1
    have hnn : 0 ≤ η t ^ 2 * ‖g t‖ ^ 2 := mul_nonneg (sq_nonneg _) (sq_nonneg _)
    nlinarith [norm_nonneg (w t), norm_nonneg (w (t + 1))]
  have hf_step : w (t + 1) = w t + (fun _ _ => -(η t • g t)) t (normVec D eps (w t)) := by
    rw [hstep t, sub_eq_add_neg]
  have hf_bound : ‖(fun _ _ => -(η t • g t)) t (normVec D eps (w t))‖ ≤ |η t| * B t := by
    simp only [norm_neg, norm_smul, Real.norm_eq_abs]
    exact mul_le_mul_of_nonneg_left hb (abs_nonneg _)
  exact ⟨hRt_pos, hRt_eq, prenorm_step_angular_drift_inv_radius hD heps w
    (fun s _ => -(η s • g s)) (fun s => |η s| * B s) (fun _ => R_t) t
    hf_step hf_bound hRt_pos hRt_eq.le hgrow⟩

end ScaleInvariantNormGrowth

/-! ## Part II: Training Dynamics of AM-GM Gauge Drift, Non-Homogeneous Euler-Defect U-Curves & Tied vs. Untied Readout Cancellation -/

section HomogeneousNoetherDissipation

variable {E₁ E₂ : Type*}
variable [NormedAddCommGroup E₁] [InnerProductSpace ℝ E₁]
variable [NormedAddCommGroup E₂] [InnerProductSpace ℝ E₂]

/-- Squared-norm imbalance `Δ(u, d) = ‖u‖² - ‖d‖²` of an input–output neuron pair. -/
def normSqImbalance (u : E₁) (d : E₂) : ℝ :=
  ‖u‖ ^ 2 - ‖d‖ ^ 2

/-- AM-GM norm excess `‖u‖² + ‖d‖² - 2 ‖u‖ ‖d‖ = (‖u‖ - ‖d‖)²`. -/
def amgmExcess (u : E₁) (d : E₂) : ℝ :=
  ‖u‖ ^ 2 + ‖d‖ ^ 2 - 2 * ‖u‖ * ‖d‖

omit [InnerProductSpace ℝ E₁] [InnerProductSpace ℝ E₂] in
theorem amgmExcess_eq_sq_sub (u : E₁) (d : E₂) :
    amgmExcess u d = (‖u‖ - ‖d‖) ^ 2 := by
  unfold amgmExcess; ring

omit [InnerProductSpace ℝ E₁] [InnerProductSpace ℝ E₂] in
theorem amgmExcess_nonneg (u : E₁) (d : E₂) : 0 ≤ amgmExcess u d := by
  rw [amgmExcess_eq_sq_sub]; exact sq_nonneg _

omit [InnerProductSpace ℝ E₁] [InnerProductSpace ℝ E₂] in
theorem amgmExcess_eq_zero_iff (u : E₁) (d : E₂) :
    amgmExcess u d = 0 ↔ ‖u‖ = ‖d‖ := by
  rw [amgmExcess_eq_sq_sub, sq_eq_zero_iff, sub_eq_zero]

omit [InnerProductSpace ℝ E₁] [InnerProductSpace ℝ E₂] in
theorem amgmExcess_mul_sum_sq_eq (u : E₁) (d : E₂) :
    amgmExcess u d * (‖u‖ + ‖d‖) ^ 2 = (normSqImbalance u d) ^ 2 := by
  unfold amgmExcess normSqImbalance; ring

omit [InnerProductSpace ℝ E₁] [InnerProductSpace ℝ E₂] in
theorem amgmExcess_eq_aspectOverhead (u : E₁) (d : E₂) (hu : 0 < ‖u‖) (hd : 0 < ‖d‖) :
    amgmExcess u d = 2 * ‖u‖ * ‖d‖ * aspectOverhead (‖u‖ ^ 2 / ‖d‖ ^ 2) := by
  unfold aspectOverhead
  have hsqrt : Real.sqrt (‖u‖ ^ 2 / ‖d‖ ^ 2) = ‖u‖ / ‖d‖ := by
    rw [Real.sqrt_div (sq_nonneg _), Real.sqrt_sq (norm_nonneg u), Real.sqrt_sq (norm_nonneg d)]
  rw [hsqrt, amgmExcess_eq_sq_sub]
  field_simp [hd.ne', hu.ne']

theorem homogeneous_weightDecay_imbalance_ode
    {u : ℝ → E₁} {d : ℝ → E₂} {g_u : ℝ → E₁} {g_d : ℝ → E₂} {lam t : ℝ}
    (hu : HasDerivAt u (-g_u t - lam • u t) t)
    (hd : HasDerivAt d (-g_d t - lam • d t) t)
    (heuler : inner ℝ (u t) (g_u t) = inner ℝ (d t) (g_d t)) :
    HasDerivAt (fun s => normSqImbalance (u s) (d s))
      (-(2 * lam) * normSqImbalance (u t) (d t)) t := by
  exact ((hasDerivAt_norm_sq hu).sub (hasDerivAt_norm_sq hd)).congr_deriv (by
    unfold normSqImbalance
    rw [inner_sub_right, inner_neg_right, real_inner_smul_right, real_inner_self_eq_norm_sq,
      inner_sub_right, inner_neg_right, real_inner_smul_right, real_inner_self_eq_norm_sq, heuler]
    ring)

theorem exp_ode_exact_solution {Δ : ℝ → ℝ} {lam : ℝ}
    (hode : ∀ t : ℝ, HasDerivAt Δ (-(2 * lam) * Δ t) t) (t : ℝ) :
    Δ t = Real.exp (-(2 * lam * t)) * Δ 0 := by
  let g : ℝ → ℝ := fun s => Real.exp (2 * lam * s) * Δ s
  have hg_zero : ∀ s : ℝ, HasDerivAt g 0 s := fun s => by
    have hlin : HasDerivAt (fun x => 2 * lam * x) (2 * lam) s := by
      simpa using (hasDerivAt_id s).const_mul (2 * lam)
    exact (hlin.exp.mul (hode s)).congr_deriv (by ring)
  have hconst : g t = g 0 :=
    is_const_of_deriv_eq_zero (fun s => (hg_zero s).differentiableAt)
      (fun s => (hg_zero s).deriv) t 0
  have hg0 : g 0 = Δ 0 := by simp [g]
  rw [hg0] at hconst
  dsimp only [g] at hconst
  calc Δ t = Real.exp (-(2 * lam * t)) * (Real.exp (2 * lam * t) * Δ t) := by
        rw [← mul_assoc, ← Real.exp_add]; simp
    _ = Real.exp (-(2 * lam * t)) * Δ 0 := by rw [hconst]

theorem tendsto_exp_neg_two_mul_zero {lam : ℝ} (hlam : 0 < lam) (c : ℝ) :
    Tendsto (fun t : ℝ => Real.exp (-(2 * lam * t)) * c) atTop (nhds 0) := by
  have hlin : Tendsto (fun t : ℝ => -(2 * lam) * t) atTop atBot :=
    tendsto_id.const_mul_atTop_of_neg (by linarith)
  have hexp : Tendsto (fun t : ℝ => Real.exp (-(2 * lam) * t)) atTop (nhds 0) :=
    Real.tendsto_exp_atBot.comp hlin
  have heq : (fun t : ℝ => Real.exp (-(2 * lam * t)) * c) =
      (fun t : ℝ => Real.exp (-(2 * lam) * t) * c) := by
    funext t; congr 2; ring
  rw [heq]; simpa using hexp.mul_const c

/-- **Exact Exponential Collapse of Homogeneous Neuron Imbalance:**
under Euler-balanced weight-decayed gradient flow (`⟨u, g_u⟩ = ⟨d, g_d⟩`), squared-norm imbalance
collapses as `exp(-2 λ t) (‖u(0)‖² - ‖d(0)‖²) → 0` (`λ > 0`). -/
theorem homogeneous_weightDecay_imbalance_exact_collapse
    (u : ℝ → E₁) (d : ℝ → E₂) (g_u : ℝ → E₁) (g_d : ℝ → E₂) (lam : ℝ)
    (hu : ∀ t : ℝ, HasDerivAt u (-g_u t - lam • u t) t)
    (hd : ∀ t : ℝ, HasDerivAt d (-g_d t - lam • d t) t)
    (heuler : ∀ t : ℝ, inner ℝ (u t) (g_u t) = inner ℝ (d t) (g_d t)) :
    (∀ t : ℝ, normSqImbalance (u t) (d t) =
      Real.exp (-(2 * lam * t)) * normSqImbalance (u 0) (d 0)) ∧
    (0 < lam → Tendsto (fun t => normSqImbalance (u t) (d t)) atTop (nhds 0)) := by
  have hexact : ∀ t : ℝ, normSqImbalance (u t) (d t) =
      Real.exp (-(2 * lam * t)) * normSqImbalance (u 0) (d 0) :=
    fun t => exp_ode_exact_solution
      (fun s => homogeneous_weightDecay_imbalance_ode (hu s) (hd s) (heuler s)) t
  refine ⟨hexact, fun hlam => ?_⟩
  rw [show (fun t => normSqImbalance (u t) (d t)) =
      (fun t => Real.exp (-(2 * lam * t)) * normSqImbalance (u 0) (d 0)) from funext hexact]
  exact tendsto_exp_neg_two_mul_zero hlam (normSqImbalance (u 0) (d 0))

theorem homogeneous_weightDecay_amgmExcess_bound
    (u : ℝ → E₁) (d : ℝ → E₂) (g_u : ℝ → E₁) (g_d : ℝ → E₂) (lam c : ℝ)
    (hc : 0 < c)
    (hu : ∀ t : ℝ, HasDerivAt u (-g_u t - lam • u t) t)
    (hd : ∀ t : ℝ, HasDerivAt d (-g_d t - lam • d t) t)
    (heuler : ∀ t : ℝ, inner ℝ (u t) (g_u t) = inner ℝ (d t) (g_d t))
    (t : ℝ) (hnorm : c ≤ ‖u t‖ + ‖d t‖) :
    amgmExcess (u t) (d t) ≤
      Real.exp (-(4 * lam * t)) * (normSqImbalance (u 0) (d 0)) ^ 2 / c ^ 2 := by
  have hexact := (homogeneous_weightDecay_imbalance_exact_collapse u d g_u g_d lam hu hd heuler).1 t
  have hsum_sq : c ^ 2 ≤ (‖u t‖ + ‖d t‖) ^ 2 := by nlinarith
  have hexp_sq : Real.exp (-(2 * lam * t)) ^ 2 = Real.exp (-(4 * lam * t)) := by
    rw [sq, ← Real.exp_add]; congr 1; ring
  have hmul : amgmExcess (u t) (d t) * c ^ 2 ≤
      Real.exp (-(4 * lam * t)) * (normSqImbalance (u 0) (d 0)) ^ 2 :=
    calc amgmExcess (u t) (d t) * c ^ 2
        ≤ amgmExcess (u t) (d t) * (‖u t‖ + ‖d t‖) ^ 2 :=
          mul_le_mul_of_nonneg_left hsum_sq (amgmExcess_nonneg (u t) (d t))
      _ = (normSqImbalance (u t) (d t)) ^ 2 := amgmExcess_mul_sum_sq_eq (u t) (d t)
      _ = (Real.exp (-(2 * lam * t)) * normSqImbalance (u 0) (d 0)) ^ 2 := by rw [hexact]
      _ = Real.exp (-(4 * lam * t)) * (normSqImbalance (u 0) (d 0)) ^ 2 := by rw [mul_pow, hexp_sq]
  exact (le_div_iff₀ (sq_pos_of_pos hc)).mpr hmul

theorem discrete_gd_weightDecay_imbalance_exact
    (u g_u : E₁) (d g_d : E₂) (η lam : ℝ)
    (heuler : inner ℝ u g_u = inner ℝ d g_d) :
    normSqImbalance ((1 - η * lam) • u - η • g_u) ((1 - η * lam) • d - η • g_d) =
      (1 - η * lam) ^ 2 * normSqImbalance u d + η ^ 2 * (‖g_u‖ ^ 2 - ‖g_d‖ ^ 2) := by
  unfold normSqImbalance
  simp only [norm_sub_sq_real, norm_smul, Real.norm_eq_abs, mul_pow, sq_abs,
    real_inner_smul_left, real_inner_smul_right, heuler]
  ring

theorem discrete_gd_weightDecay_imbalance_contraction
    (u g_u : E₁) (d g_d : E₂) (η lam : ℝ)
    (heuler : inner ℝ u g_u = inner ℝ d g_d) :
    |normSqImbalance ((1 - η * lam) • u - η • g_u) ((1 - η * lam) • d - η • g_d)| ≤
      (1 - η * lam) ^ 2 * |normSqImbalance u d| + η ^ 2 * |‖g_u‖ ^ 2 - ‖g_d‖ ^ 2| := by
  rw [discrete_gd_weightDecay_imbalance_exact u g_u d g_d η lam heuler]
  calc |(1 - η * lam) ^ 2 * normSqImbalance u d + η ^ 2 * (‖g_u‖ ^ 2 - ‖g_d‖ ^ 2)|
      ≤ |(1 - η * lam) ^ 2 * normSqImbalance u d| + |η ^ 2 * (‖g_u‖ ^ 2 - ‖g_d‖ ^ 2)| :=
        abs_add_le _ _
    _ = (1 - η * lam) ^ 2 * |normSqImbalance u d| + η ^ 2 * |‖g_u‖ ^ 2 - ‖g_d‖ ^ 2| := by
        rw [abs_mul, abs_mul, abs_of_nonneg (sq_nonneg (1 - η * lam)), abs_of_nonneg (sq_nonneg η)]

/-- Exact Euler balance for gated-linear-unit `(u, d)` pairs regardless of the separate gate value. -/
theorem swiglu_ud_pair_exact_euler_balance (u x : E₁) (d v : E₂) (g_gate : ℝ) :
    inner ℝ u ((inner ℝ v d * g_gate) • x) = inner ℝ d ((g_gate * inner ℝ u x) • v) := by
  rw [real_inner_smul_right, real_inner_smul_right, real_inner_comm d v]; ring

end HomogeneousNoetherDissipation

section NonHomogeneousEulerForcing

/-- Exact Euler homogeneity defect `eulerDefect σ z = z * deriv σ z - σ z`. -/
noncomputable def eulerDefect (σ : ℝ → ℝ) (z : ℝ) : ℝ :=
  z * deriv σ z - σ z

theorem eulerDefect_id_zero (z : ℝ) : eulerDefect id z = 0 := by
  unfold eulerDefect; rw [deriv_id']; simp

theorem eulerDefect_relu_zero_of_ne {z : ℝ} (hz : z ≠ 0) :
    eulerDefect (fun t : ℝ => max t 0) z = 0 := by
  unfold eulerDefect
  rcases lt_or_gt_of_ne hz with hneg | hpos
  · have hev : (fun t : ℝ => max t 0) =ᶠ[nhds z] (fun _ : ℝ => (0 : ℝ)) := by
      filter_upwards [Iio_mem_nhds hneg] with t ht; exact max_eq_right (le_of_lt ht)
    rw [hev.deriv_eq, deriv_const]; dsimp only; rw [max_eq_right hneg.le]; ring
  · have hev : (fun t : ℝ => max t 0) =ᶠ[nhds z] id := by
      filter_upwards [Ioi_mem_nhds hpos] with t ht; exact max_eq_left (le_of_lt ht)
    rw [hev.deriv_eq, deriv_id']; dsimp only; rw [max_eq_left hpos.le]; ring

/-- Universal gated-activation Euler-defect identity: `eulerDefect (gatedAct ψ) z = z² * ψ'(z)`. -/
theorem eulerDefect_gatedAct_eq {ψ : ℝ → ℝ} {z ψ' : ℝ} (hψ : HasDerivAt ψ ψ' z) :
    eulerDefect (gatedAct ψ) z = z ^ 2 * ψ' := by
  unfold eulerDefect gatedAct
  have hprod : HasDerivAt (fun t => t * ψ t) (1 * ψ z + z * ψ') z :=
    (hasDerivAt_id z).mul hψ
  rw [hprod.deriv]; ring

theorem eulerDefect_gatedAct_pos_of_deriv_pos {ψ : ℝ → ℝ} {z ψ' : ℝ}
    (hψ : HasDerivAt ψ ψ' z) (hψ'_pos : 0 < ψ') (hz : z ≠ 0) :
    0 < eulerDefect (gatedAct ψ) z := by
  rw [eulerDefect_gatedAct_eq hψ]; exact mul_pos (sq_pos_of_ne_zero hz) hψ'_pos

theorem hasDerivAt_sigmoid (z : ℝ) :
    HasDerivAt sigmoid (sigmoid z * (1 - sigmoid z)) z := by
  have hden : 1 + Real.exp (-z) ≠ 0 := by positivity
  have h1 : HasDerivAt (fun t : ℝ => 1 + Real.exp (-t)) (Real.exp (-z) * (-1)) z :=
    ((hasDerivAt_id z).neg.exp).const_add 1
  have hinv := h1.inv hden
  rwa [show -(Real.exp (-z) * -1) / (1 + Real.exp (-z)) ^ 2 = sigmoid z * (1 - sigmoid z) by
    unfold sigmoid; field_simp [hden]; ring] at hinv

theorem eulerDefect_silu_exact_and_pos {z : ℝ} (hz : z ≠ 0) :
    eulerDefect (gatedAct sigmoid) z = z ^ 2 * sigmoid z * (1 - sigmoid z) ∧
      0 < eulerDefect (gatedAct sigmoid) z := by
  have hdef : eulerDefect (gatedAct sigmoid) z = z ^ 2 * sigmoid z * (1 - sigmoid z) := by
    rw [eulerDefect_gatedAct_eq (hasDerivAt_sigmoid z)]; ring
  have hsig_pos : 0 < sigmoid z := by unfold sigmoid; positivity
  have hsig_lt_one : sigmoid z < 1 := by
    unfold sigmoid; exact inv_lt_one_of_one_lt₀ (by linarith [Real.exp_pos (-z)])
  exact ⟨hdef, by rw [hdef]; exact mul_pos (mul_pos (sq_pos_of_ne_zero hz) hsig_pos) (sub_pos.mpr hsig_lt_one)⟩

theorem nonhomogeneous_neuron_euler_forcing_exact
    {E₁ E₂ : Type*} [NormedAddCommGroup E₁] [InnerProductSpace ℝ E₁]
    [NormedAddCommGroup E₂] [InnerProductSpace ℝ E₂]
    (σ : ℝ → ℝ) (u x : E₁) (d v : E₂) :
    inner ℝ u ((inner ℝ v d * deriv σ (inner ℝ u x)) • x) -
      inner ℝ d (σ (inner ℝ u x) • v) =
      inner ℝ v d * eulerDefect σ (inner ℝ u x) := by
  unfold eulerDefect; rw [real_inner_smul_right, real_inner_smul_right, real_inner_comm d v]; ring

theorem affine_bias_neuron_euler_forcing_exact
    {E₁ E₂ : Type*} [NormedAddCommGroup E₁] [InnerProductSpace ℝ E₁]
    [NormedAddCommGroup E₂] [InnerProductSpace ℝ E₂]
    (σ : ℝ → ℝ) (u x : E₁) (d v : E₂) (b : ℝ) :
    inner ℝ u ((inner ℝ v d * deriv σ (inner ℝ u x + b)) • x) -
      inner ℝ d (σ (inner ℝ u x + b) • v) =
      inner ℝ v d * (eulerDefect σ (inner ℝ u x + b) - b * deriv σ (inner ℝ u x + b)) := by
  unfold eulerDefect; rw [real_inner_smul_right, real_inner_smul_right, real_inner_comm d v]; ring

theorem nonhomogeneous_weightDecay_imbalance_ode
    {E₁ E₂ : Type*} [NormedAddCommGroup E₁] [InnerProductSpace ℝ E₁]
    [NormedAddCommGroup E₂] [InnerProductSpace ℝ E₂]
    {u : ℝ → E₁} {d : ℝ → E₂} {g_u : ℝ → E₁} {g_d : ℝ → E₂} {lam F_t t : ℝ}
    (hu : HasDerivAt u (-g_u t - lam • u t) t)
    (hd : HasDerivAt d (-g_d t - lam • d t) t)
    (hforce : inner ℝ (u t) (g_u t) - inner ℝ (d t) (g_d t) = F_t) :
    HasDerivAt (fun s => normSqImbalance (u s) (d s))
      (-(2 * lam) * normSqImbalance (u t) (d t) - 2 * F_t) t :=
  ((hasDerivAt_norm_sq hu).sub (hasDerivAt_norm_sq hd)).congr_deriv (by
    unfold normSqImbalance
    rw [inner_sub_right, inner_neg_right, real_inner_smul_right, real_inner_self_eq_norm_sq,
      inner_sub_right, inner_neg_right, real_inner_smul_right, real_inner_self_eq_norm_sq]
    linarith)

theorem forced_imbalance_integrating_factor {Δ F : ℝ → ℝ} {lam t : ℝ}
    (hode : HasDerivAt Δ (-(2 * lam) * Δ t - 2 * F t) t) :
    HasDerivAt (fun s => Real.exp (2 * lam * s) * Δ s)
      (-(2 * Real.exp (2 * lam * t) * F t)) t := by
  have hlin : HasDerivAt (fun x => 2 * lam * x) (2 * lam) t := by
    simpa using (hasDerivAt_id t).const_mul (2 * lam)
  exact (hlin.exp.mul hode).congr_deriv (by ring)

/-- **Exact Forced Imbalance Solution & Nonzero Equilibrium Floor (`-(F_∞ / λ)`):** -/
theorem forced_imbalance_const_exact_solution {Δ : ℝ → ℝ} {lam F_inf : ℝ}
    (hlam : 0 < lam)
    (hode : ∀ t : ℝ, HasDerivAt Δ (-(2 * lam) * Δ t - 2 * F_inf) t) :
    (∀ t : ℝ, Δ t = -(F_inf / lam) + Real.exp (-(2 * lam * t)) * (Δ 0 + F_inf / lam)) ∧
      Tendsto Δ atTop (nhds (-(F_inf / lam))) := by
  let Ψ : ℝ → ℝ := fun s => Δ s + F_inf / lam
  have hΨ_ode : ∀ t : ℝ, HasDerivAt Ψ (-(2 * lam) * Ψ t) t := fun t =>
    ((hode t).add_const (F_inf / lam)).congr_deriv (by dsimp only [Ψ]; field_simp [hlam.ne']; ring)
  have hΔ_sol : ∀ t : ℝ, Δ t = -(F_inf / lam) + Real.exp (-(2 * lam * t)) * (Δ 0 + F_inf / lam) := by
    intro t; have ht := exp_ode_exact_solution hΨ_ode t; dsimp only [Ψ] at ht; linarith
  refine ⟨hΔ_sol, ?_⟩
  have hlim_shift := (tendsto_exp_neg_two_mul_zero hlam (Δ 0 + F_inf / lam)).const_add (-(F_inf / lam))
  simpa only [← hΔ_sol, add_zero] using hlim_shift

/-- **Single-Phase Sign-Crossing U-Curve Theorem:** initial imbalance `Δ(0) > 0` facing opposing
Euler forcing `F_∞ > 0` crosses `0` at `t* = log(1 + λ Δ(0) / F_∞) / (2 λ)` and rebounds
strictly monotonically toward `F_∞ / λ > 0`. -/
theorem forced_imbalance_ucurve_sign_crossing {Δ : ℝ → ℝ} {lam F_inf : ℝ}
    (hlam : 0 < lam) (hΔ0 : 0 < Δ 0) (hF : 0 < F_inf)
    (hode : ∀ t : ℝ, HasDerivAt Δ (-(2 * lam) * Δ t - 2 * F_inf) t) :
    let t_star := Real.log (1 + lam * Δ 0 / F_inf) / (2 * lam)
    0 < t_star ∧ Δ t_star = 0 ∧
      (∀ t₁ t₂ : ℝ, t_star ≤ t₁ → t₁ < t₂ → |Δ t₁| < |Δ t₂|) := by
  intro t_star
  have hsol := (forced_imbalance_const_exact_solution hlam hode).1
  have harg_gt1 : 1 < 1 + lam * Δ 0 / F_inf := by
    linarith [div_pos (mul_pos hlam hΔ0) hF]
  have harg_pos : 0 < 1 + lam * Δ 0 / F_inf := by linarith
  have ht_pos : 0 < t_star := div_pos (Real.log_pos harg_gt1) (by linarith)
  have hexp_tstar : Real.exp (-(2 * lam * t_star)) = (1 + lam * Δ 0 / F_inf)⁻¹ := by
    have hmul : 2 * lam * t_star = Real.log (1 + lam * Δ 0 / F_inf) := by
      dsimp only [t_star]; field_simp [hlam.ne']
    rw [hmul, Real.exp_neg, Real.exp_log harg_pos]
  have hΔ_zero : Δ t_star = 0 := by
    rw [hsol t_star, hexp_tstar]; field_simp [hlam.ne', hF.ne', harg_pos.ne']; ring
  refine ⟨ht_pos, hΔ_zero, fun t₁ t₂ h1 h12 => ?_⟩
  have hcoeff_pos : 0 < Δ 0 + F_inf / lam := add_pos hΔ0 (div_pos hF hlam)
  have hstrict_anti : ∀ a b : ℝ, a < b → Δ b < Δ a := fun a b hab => by
    rw [hsol a, hsol b]
    have hexp_lt : Real.exp (-(2 * lam * b)) < Real.exp (-(2 * lam * a)) :=
      Real.exp_lt_exp.mpr (by nlinarith)
    linarith [mul_lt_mul_of_pos_right hexp_lt hcoeff_pos]
  have hΔ1_le : Δ t₁ ≤ 0 := by
    rcases eq_or_lt_of_le h1 with rfl | hlt
    · exact hΔ_zero.le
    · exact (hstrict_anti t_star t₁ hlt).le.trans hΔ_zero.le
  have hΔ2_lt : Δ t₂ < Δ t₁ := hstrict_anti t₁ t₂ h12
  rw [abs_of_nonpos hΔ1_le, abs_of_nonpos (le_trans hΔ2_lt.le hΔ1_le)]
  linarith

/-- **Two-Phase Turn-On U-Curve Theorem:** early weight-decay drop followed by late Euler-forcing
rebound toward equilibrium `E_eq > Δ₁(t₁)`. -/
theorem two_phase_euler_turnon_ucurve {Δ₁ Δ₂ : ℝ → ℝ} {lam t₁ E_eq : ℝ}
    (hlam : 0 < lam) (ht₁ : 0 < t₁) (hΔ0 : 0 < Δ₁ 0)
    (hphase1 : ∀ t : ℝ, HasDerivAt Δ₁ (-(2 * lam) * Δ₁ t) t)
    (hmatch : Δ₂ 0 = Δ₁ t₁)
    (hE_gt : Δ₁ t₁ < E_eq)
    (hphase2 : ∀ s : ℝ, HasDerivAt Δ₂ (-(2 * lam) * Δ₂ s - 2 * (-(lam * E_eq))) s) :
    Δ₁ t₁ < Δ₁ 0 ∧
      (∀ s : ℝ, 0 < s → Δ₁ t₁ < Δ₂ s) ∧
      Tendsto Δ₂ atTop (nhds E_eq) := by
  have h1_sol := exp_ode_exact_solution hphase1 t₁
  have hexp_lt1 : Real.exp (-(2 * lam * t₁)) < 1 := Real.exp_lt_one_iff.mpr (by nlinarith)
  have hdrop : Δ₁ t₁ < Δ₁ 0 := by rw [h1_sol]; nlinarith
  have h2_all := forced_imbalance_const_exact_solution hlam hphase2
  have hEq_simp : -(-(lam * E_eq) / lam) = E_eq := by field_simp [hlam.ne']
  refine ⟨hdrop, fun s hs => ?_, by rw [← hEq_simp]; exact h2_all.2⟩
  have h2s := h2_all.1 s
  have hneg_div : -(lam * E_eq) / lam = -E_eq := by field_simp [hlam.ne']
  rw [hEq_simp, hneg_div, hmatch] at h2s
  have hexp_s : Real.exp (-(2 * lam * s)) < 1 := Real.exp_lt_one_iff.mpr (by nlinarith)
  nlinarith

end NonHomogeneousEulerForcing

section TiedVsUntiedLMHead

theorem untied_lmhead_orth_drift_preserves_logits
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (w x u : E) (horth : inner ℝ u x = 0) (hu : u ≠ 0) (R : ℝ) :
    (∀ α : ℝ, inner ℝ (w + α • u) x = inner ℝ w x) ∧
      ∃ α : ℝ, R ≤ ‖w + α • u‖ := by
  refine ⟨fun α => by rw [inner_add_left, real_inner_smul_left, horth, mul_zero, add_zero], ?_⟩
  have hpos : 0 < ‖u‖ := norm_pos_iff.mpr hu
  set α : ℝ := (max R 0 + ‖w‖) / ‖u‖
  refine ⟨α, ?_⟩
  have hα_nn : 0 ≤ α := div_nonneg (add_nonneg (le_max_right _ _) (norm_nonneg _)) hpos.le
  have hnorm_smul : ‖α • u‖ = max R 0 + ‖w‖ := by
    rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg hα_nn]
    exact div_mul_cancel₀ _ hpos.ne'
  have htri : ‖α • u‖ - ‖w‖ ≤ ‖w + α • u‖ := by
    have h := norm_add_le (w + α • u) (-w)
    rw [show w + α • u + -w = α • u by abel, norm_neg] at h; linarith
  linarith [le_max_left R 0]

theorem untied_lmhead_uniform_shift_preserves_contrasts
    {E ι : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (W_U : ι → E) (c x : E) (a b : ι) :
    inner ℝ ((W_U a + c) - (W_U b + c)) x = inner ℝ (W_U a - W_U b) x := by
  rw [show (W_U a + c) - (W_U b + c) = W_U a - W_U b by abel]

/-- Untied readout orthogonal null-component drift preserves logit margin `M` identically while
driving `kappa ≥ K` for arbitrarily large `K`. -/
theorem untied_lmhead_kappa_unbounded_at_fixed_margin {n : ℕ}
    (x w : Fin n → ℝ) {i₀ i₁ : Fin n} (hne : i₀ ≠ i₁)
    (hx0 : x i₀ ≠ 0) (hx1 : x i₁ ≠ 0)
    (hM : 0 < fanMargin Finset.univ (fun i => w i * x i)) (K : ℝ) :
    ∃ u : Fin n → ℝ,
      u ⬝ᵥ x = 0 ∧
      fanMargin Finset.univ (fun i => (w i + u i) * x i) =
        fanMargin Finset.univ (fun i => w i * x i) ∧
      K ≤ kappa Finset.univ (fun i => (w i + u i) * x i) := by
  let M : ℝ := fanMargin Finset.univ (fun i => w i * x i)
  let p : ℝ := |x i₁ * x i₀|
  have hp_pos : 0 < p := abs_pos.mpr (mul_ne_zero hx1 hx0)
  let α : ℝ := (max K 0 * M + |w i₀ * x i₀|) / p
  have hα_nn : 0 ≤ α :=
    div_nonneg (add_nonneg (mul_nonneg (le_max_right K 0) hM.le) (abs_nonneg _)) hp_pos.le
  let u : Fin n → ℝ := fun i =>
    if i = i₀ then α * x i₁ else if i = i₁ then -(α * x i₀) else 0
  have hu_dot : u ⬝ᵥ x = 0 := by
    simp only [dotProduct]
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i₀),
      ← Finset.add_sum_erase _ _ (Finset.mem_erase.mpr ⟨hne.symm, Finset.mem_univ i₁⟩)]
    have hrest : ∑ i ∈ (Finset.univ.erase i₀).erase i₁, u i * x i = 0 :=
      Finset.sum_eq_zero fun i hi => by
        have hni1 : i ≠ i₁ := (Finset.mem_erase.mp hi).1
        have hni0 : i ≠ i₀ := (Finset.mem_erase.mp (Finset.mem_erase.mp hi).2).1
        simp [u, hni0, hni1]
    rw [hrest, add_zero]; simp only [u, ↓reduceIte, hne.symm]; ring
  have hmargin_eq : fanMargin Finset.univ (fun i => (w i + u i) * x i) = M := by
    unfold fanMargin M
    have hsplit : ∀ i : Fin n, (w i + u i) * x i = w i * x i + u i * x i := fun i => by ring
    simp_rw [hsplit, Finset.sum_add_distrib]
    change (∑ i : Fin n, w i * x i) + u ⬝ᵥ x = ∑ i : Fin n, w i * x i
    rw [hu_dot, add_zero]
  have hgross_ge : K * M ≤ grossMass Finset.univ (fun i => (w i + u i) * x i) := by
    unfold grossMass
    have hsingle : |(w i₀ + u i₀) * x i₀| ≤ ∑ i : Fin n, |(w i + u i) * x i| :=
      Finset.single_le_sum (f := fun i => |(w i + u i) * x i|)
        (fun _ _ => abs_nonneg _) (Finset.mem_univ i₀)
    have hterm : |(w i₀ + u i₀) * x i₀| = |w i₀ * x i₀ + α * (x i₁ * x i₀)| := by
      simp only [u, ↓reduceIte]; congr 1; ring
    have hrev : α * p - |w i₀ * x i₀| ≤ |w i₀ * x i₀ + α * (x i₁ * x i₀)| := by
      have h := abs_add_le (w i₀ * x i₀ + α * (x i₁ * x i₀)) (-(w i₀ * x i₀))
      rw [show w i₀ * x i₀ + α * (x i₁ * x i₀) + -(w i₀ * x i₀) = α * (x i₁ * x i₀) by ring,
        abs_neg, abs_mul, abs_of_nonneg hα_nn] at h
      dsimp only [p]; linarith
    have hαp : α * p = max K 0 * M + |w i₀ * x i₀| := div_mul_cancel₀ _ hp_pos.ne'
    have hKM : K * M ≤ max K 0 * M := mul_le_mul_of_nonneg_right (le_max_left K 0) hM.le
    linarith
  exact ⟨u, hu_dot, hmargin_eq, by unfold kappa; rw [hmargin_eq]; exact (le_div_iff₀ hM).mpr hgross_ge⟩

theorem untied_lmhead_flipRadius_arbitrarily_small {n : ℕ}
    (x w : Fin n → ℝ) {i₀ i₁ : Fin n} (hne : i₀ ≠ i₁)
    (hx0 : x i₀ ≠ 0) (hx1 : x i₁ ≠ 0)
    (hM : 0 < fanMargin Finset.univ (fun i => w i * x i)) {ε : ℝ} (hε : 0 < ε) :
    ∃ u : Fin n → ℝ,
      u ⬝ᵥ x = 0 ∧
      fanMargin Finset.univ (fun i => (w i + u i) * x i) =
        fanMargin Finset.univ (fun i => w i * x i) ∧
      flipRadius Finset.univ (fun i => (w i + u i) * x i) ≤ ε := by
  obtain ⟨u, hdot, hm, hk⟩ :=
    untied_lmhead_kappa_unbounded_at_fixed_margin x w hne hx0 hx1 hM ε⁻¹
  refine ⟨u, hdot, hm, ?_⟩
  unfold flipRadius
  simpa using inv_anti₀ (inv_pos.mpr hε) hk

/-- **Tied Weight Constraint (`W_U = W_E`) Certifies `κ` Ceiling:**
when unembedding weights are tied to bounded input embeddings `‖W_E v‖₂ ≤ R_E` and `‖x‖₂ ≤ R_x`,
`grossMass ≤ 2 R_E R_x` and `kappa ≤ (2 R_E R_x) / M`. -/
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
    rw [Finset.sum_congr rfl (fun i _ => abs_mul (W_E a i - W_E b i) (x i))]
    have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (Fin n))
      (fun i => |W_E a i - W_E b i|) (fun i => |x i|)
    simp_rw [sq_abs] at hcs
    have hprod : (∑ i : Fin n, (W_E a i - W_E b i) ^ 2) * (∑ i : Fin n, (x i) ^ 2) ≤
        (2 * R_E) ^ 2 * R_x ^ 2 :=
      mul_le_mul hdiff_sq hx (Finset.sum_nonneg fun _ _ => sq_nonneg _) (sq_nonneg _)
    exact le_trans hcs ((show (2 * R_E) ^ 2 * R_x ^ 2 = (2 * R_E * R_x) ^ 2 by ring) ▸ hprod)
  have hgross_le : grossMass Finset.univ (fun i => (W_E a i - W_E b i) * x i) ≤ 2 * R_E * R_x := by
    have hgnn : 0 ≤ grossMass Finset.univ (fun i => (W_E a i - W_E b i) * x i) :=
      Finset.sum_nonneg fun _ _ => abs_nonneg _
    nlinarith [mul_nonneg (mul_nonneg (by norm_num : (0 : ℝ) ≤ 2) hRE_nn) hRx_nn]
  exact ⟨hgross_le, div_le_div_of_nonneg_right hgross_le hM.le⟩

/-- **Certified Flip-Radius Lower Floor for Tied Readout Weights (`W_U = W_E`).** -/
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
        grossMass Finset.univ (fun i => (W_E a i - W_E b i) * x i) :=
      le_trans (le_abs_self _) (Finset.abs_sum_le_sum_abs _ _)
    exact div_pos (lt_of_lt_of_le hM hg_ge) hM
  unfold flipRadius
  have hinv := inv_anti₀ hk_pos hk
  rwa [inv_div] at hinv

end TiedVsUntiedLMHead

/-! ## Part III: In-Context Linear Regression via Parallel Linear Self-Attention, Ridge Optimality, Welch Tight-Frame Bias & OOD Covariate Shift -/

section PreconditionedGD

/-- Empirical feature covariance matrix `S = Xᵀ X`. -/
def empCov {m d : ℕ} (X : Matrix (Fin m) (Fin d) ℝ) : Matrix (Fin d) (Fin d) ℝ :=
  Xᵀ * X

/-- Context-key Gram matrix `G = X Xᵀ`. -/
def contextGram {m d : ℕ} (X : Matrix (Fin m) (Fin d) ℝ) : Matrix (Fin m) (Fin m) ℝ :=
  X * Xᵀ

/-- One layer of preconditioned parallel linear self-attention ICL update:
`w_{ℓ+1} = w_ℓ + η Γ Xᵀ (y - X w_ℓ)`. -/
def linAttnUpdate {m d : ℕ} (X : Matrix (Fin m) (Fin d) ℝ) (y : Fin m → ℝ)
    (Γ : Matrix (Fin d) (Fin d) ℝ) (η : ℝ) (w : Fin d → ℝ) : Fin d → ℝ :=
  w + η • (Γ.mulVec (Xᵀ.mulVec (y - X.mulVec w)))

/-- Query readout `ŷ(q) = ⟨q, w + η Γ Xᵀ (y - X w)⟩`. -/
def linAttnReadout {m d : ℕ} (X : Matrix (Fin m) (Fin d) ℝ) (y : Fin m → ℝ)
    (Γ : Matrix (Fin d) (Fin d) ℝ) (η : ℝ) (w q : Fin d → ℝ) : ℝ :=
  q ⬝ᵥ linAttnUpdate X y Γ η w

theorem linAttnReadout_zero_eq_bilinear_sum {m d : ℕ} (X : Matrix (Fin m) (Fin d) ℝ)
    (y : Fin m → ℝ) (Γ : Matrix (Fin d) (Fin d) ℝ) (η : ℝ) (q : Fin d → ℝ) :
    linAttnReadout X y Γ η 0 q = η * ∑ t : Fin m, (q ⬝ᵥ Γ.mulVec (X t)) * y t := by
  unfold linAttnReadout linAttnUpdate
  simp only [Matrix.mulVec_zero, sub_zero, zero_add, dotProduct_smul, smul_eq_mul]
  congr 1
  simp only [dotProduct, Matrix.mulVec, Matrix.transpose_apply]
  calc ∑ i : Fin d, q i * ∑ j : Fin d, Γ i j * ∑ t : Fin m, X t j * y t
      = ∑ i : Fin d, ∑ j : Fin d, ∑ t : Fin m, q i * (Γ i j * (X t j * y t)) := by
        refine Finset.sum_congr rfl fun i _ => ?_
        rw [Finset.mul_sum]
        exact Finset.sum_congr rfl fun j _ => by rw [Finset.mul_sum, Finset.mul_sum]
    _ = ∑ i : Fin d, ∑ t : Fin m, ∑ j : Fin d, q i * (Γ i j * (X t j * y t)) :=
        Finset.sum_congr rfl fun i _ => Finset.sum_comm
    _ = ∑ t : Fin m, ∑ i : Fin d, ∑ j : Fin d, q i * (Γ i j * (X t j * y t)) := Finset.sum_comm
    _ = ∑ t : Fin m, (∑ i : Fin d, q i * ∑ j : Fin d, Γ i j * X t j) * y t := by
        refine Finset.sum_congr rfl fun t _ => ?_
        rw [Finset.sum_mul]
        refine Finset.sum_congr rfl fun i _ => ?_
        rw [Finset.mul_sum, Finset.sum_mul]
        exact Finset.sum_congr rfl fun j _ => by ring

theorem linAttnUpdate_oneStep_error {m d : ℕ} (X : Matrix (Fin m) (Fin d) ℝ)
    (wStar : Fin d → ℝ) (Γ : Matrix (Fin d) (Fin d) ℝ) (η : ℝ) (w : Fin d → ℝ) :
    linAttnUpdate X (X.mulVec wStar) Γ η w - wStar =
      (1 - η • (Γ * empCov X)).mulVec (w - wStar) := by
  unfold linAttnUpdate empCov
  rw [Matrix.sub_mulVec, Matrix.one_mulVec, Matrix.smul_mulVec, ← Matrix.mulVec_mulVec,
    ← Matrix.mulVec_mulVec]
  have hneg : X.mulVec wStar - X.mulVec w = -(X.mulVec (w - wStar)) := by
    rw [Matrix.mulVec_sub]; abel
  rw [hneg, Matrix.mulVec_neg, Matrix.mulVec_neg, smul_neg]; abel

theorem linAttnUpdate_Lstep_error {m d : ℕ} (X : Matrix (Fin m) (Fin d) ℝ)
    (wStar w₀ : Fin d → ℝ) (Γ : Matrix (Fin d) (Fin d) ℝ) (η : ℝ) (L : ℕ) :
    (linAttnUpdate X (X.mulVec wStar) Γ η)^[L] w₀ - wStar =
      ((1 - η • (Γ * empCov X)) ^ L).mulVec (w₀ - wStar) := by
  induction L with
  | zero => simp
  | succ L ih =>
    rw [Function.iterate_succ_apply', linAttnUpdate_oneStep_error, ih, pow_succ',
      Matrix.mulVec_mulVec]

theorem linAttnUpdate_Lstep_from_zero {m d : ℕ} (X : Matrix (Fin m) (Fin d) ℝ)
    (wStar : Fin d → ℝ) (Γ : Matrix (Fin d) (Fin d) ℝ) (η : ℝ) (L : ℕ) :
    (linAttnUpdate X (X.mulVec wStar) Γ η)^[L] 0 - wStar =
      -(((1 - η • (Γ * empCov X)) ^ L).mulVec wStar) := by
  rw [linAttnUpdate_Lstep_error, zero_sub, Matrix.mulVec_neg]

theorem linAttnUpdate_qk_gl_gauge_invariant {m d : ℕ} (X : Matrix (Fin m) (Fin d) ℝ)
    (y : Fin m → ℝ) (M_Q M_K G Ginv : Matrix (Fin d) (Fin d) ℝ) (hG : G * Ginv = 1)
    (η : ℝ) (w q : Fin d → ℝ) (L : ℕ) :
    linAttnUpdate X y ((M_Q * G) * (M_K * Ginvᵀ)ᵀ) η w = linAttnUpdate X y (M_Q * M_Kᵀ) η w ∧
    linAttnReadout X y ((M_Q * G) * (M_K * Ginvᵀ)ᵀ) η w q =
      linAttnReadout X y (M_Q * M_Kᵀ) η w q ∧
    (linAttnUpdate X y ((M_Q * G) * (M_K * Ginvᵀ)ᵀ) η)^[L] w =
      (linAttnUpdate X y (M_Q * M_Kᵀ) η)^[L] w := by
  rw [qkLogits_gl_gauge_invariant M_Q M_K G Ginv hG]
  exact ⟨rfl, rfl, rfl⟩

theorem linAttnUpdate_exact_oneStep_of_left_inv {m d : ℕ} (X : Matrix (Fin m) (Fin d) ℝ)
    (wStar w : Fin d → ℝ) (Γ : Matrix (Fin d) (Fin d) ℝ) (hinv : Γ * empCov X = 1) :
    linAttnUpdate X (X.mulVec wStar) Γ 1 w = wStar := by
  have h := linAttnUpdate_oneStep_error X wStar Γ 1 w
  rw [hinv, one_smul, sub_self, Matrix.zero_mulVec] at h
  exact sub_eq_zero.mp h

end PreconditionedGD

section RidgeOptimality

/-- Ridge-regularized empirical least-squares objective `R_λ(w) = ‖X w - y‖₂² + λ ‖w‖₂²`. -/
def ridgeRisk {m d : ℕ} (X : Matrix (Fin m) (Fin d) ℝ) (y : Fin m → ℝ) (lam : ℝ)
    (w : Fin d → ℝ) : ℝ :=
  (X.mulVec w - y) ⬝ᵥ (X.mulVec w - y) + lam * (w ⬝ᵥ w)

private theorem dotProduct_self_nonneg {k : ℕ} (u : Fin k → ℝ) : 0 ≤ u ⬝ᵥ u :=
  Finset.sum_nonneg fun _ _ => mul_self_nonneg _

private theorem dotProduct_self_eq_zero_iff {k : ℕ} (u : Fin k → ℝ) : u ⬝ᵥ u = 0 ↔ u = 0 := by
  constructor
  · intro h; ext i
    exact mul_self_eq_zero.mp ((Finset.sum_eq_zero_iff_of_nonneg fun j _ =>
      mul_self_nonneg (u j)).mp h i (Finset.mem_univ i))
  · rintro rfl; simp [dotProduct]

private theorem dotProduct_empCov_eq {m d : ℕ} (X : Matrix (Fin m) (Fin d) ℝ) (u v : Fin d → ℝ) :
    u ⬝ᵥ ((empCov X).mulVec v) = (X.mulVec u) ⬝ᵥ (X.mulVec v) := by
  unfold empCov; rw [← Matrix.mulVec_mulVec, Matrix.dotProduct_mulVec, Matrix.vecMul_transpose]

theorem ridge_matrix_pos_def_and_inj {m d : ℕ} (X : Matrix (Fin m) (Fin d) ℝ) {lam : ℝ}
    (hlam : 0 < lam) :
    (∀ v : Fin d → ℝ, v ≠ 0 → 0 < v ⬝ᵥ ((empCov X + lam • (1 : Matrix (Fin d) (Fin d) ℝ)).mulVec v)) ∧
    (∀ v : Fin d → ℝ, (empCov X + lam • (1 : Matrix (Fin d) (Fin d) ℝ)).mulVec v = 0 → v = 0) := by
  have hpd : ∀ v : Fin d → ℝ, v ≠ 0 →
      0 < v ⬝ᵥ ((empCov X + lam • (1 : Matrix (Fin d) (Fin d) ℝ)).mulVec v) := fun v hv => by
    rw [Matrix.add_mulVec, Matrix.smul_mulVec, Matrix.one_mulVec, dotProduct_add,
      dotProduct_empCov_eq, dotProduct_smul, smul_eq_mul]
    have hXnn : 0 ≤ (X.mulVec v) ⬝ᵥ (X.mulVec v) := dotProduct_self_nonneg _
    have hvpos : 0 < v ⬝ᵥ v :=
      lt_of_le_of_ne (dotProduct_self_nonneg v) (Ne.symm (mt (dotProduct_self_eq_zero_iff v).mp hv))
    nlinarith
  refine ⟨hpd, fun v hv0 => ?_⟩
  by_contra hne
  have hpos := hpd v hne
  rw [hv0, dotProduct_zero] at hpos
  exact lt_irrefl 0 hpos

theorem ridge_matrix_isUnit_det {m d : ℕ} (X : Matrix (Fin m) (Fin d) ℝ) {lam : ℝ}
    (hlam : 0 < lam) :
    IsUnit (empCov X + lam • (1 : Matrix (Fin d) (Fin d) ℝ)).det := by
  have hdet_ne : (empCov X + lam • (1 : Matrix (Fin d) (Fin d) ℝ)).det ≠ 0 := by
    intro hdet0
    obtain ⟨v, hvne, hv0⟩ := Matrix.exists_mulVec_eq_zero_iff.mpr hdet0
    exact hvne ((ridge_matrix_pos_def_and_inj X hlam).2 v hv0)
  exact isUnit_iff_ne_zero.mpr hdet_ne

theorem ridgeRisk_pythagorean_surplus {m d : ℕ} (X : Matrix (Fin m) (Fin d) ℝ) (y : Fin m → ℝ)
    (lam : ℝ) (wHat w : Fin d → ℝ)
    (hnorm : (empCov X + lam • (1 : Matrix (Fin d) (Fin d) ℝ)).mulVec wHat = Xᵀ.mulVec y) :
    ridgeRisk X y lam w =
      ridgeRisk X y lam wHat +
        (X.mulVec (w - wHat)) ⬝ᵥ (X.mulVec (w - wHat)) +
        lam * ((w - wHat) ⬝ᵥ (w - wHat)) := by
  let δ := w - wHat
  have hw : w = wHat + δ := by simp [δ]
  have hXsplit : X.mulVec w - y = (X.mulVec wHat - y) + X.mulVec δ := by
    rw [hw, Matrix.mulVec_add]; abel
  have hcross : (X.mulVec wHat - y) ⬝ᵥ (X.mulVec δ) + lam * (wHat ⬝ᵥ δ) = 0 := by
    have ha : (X.mulVec wHat) ⬝ᵥ (X.mulVec δ) = ((empCov X).mulVec wHat) ⬝ᵥ δ := by
      rw [dotProduct_comm, ← dotProduct_empCov_eq, dotProduct_comm]
    have hb : y ⬝ᵥ (X.mulVec δ) = (Xᵀ.mulVec y) ⬝ᵥ δ := by
      rw [Matrix.dotProduct_mulVec, ← Matrix.vecMul_transpose, Matrix.transpose_transpose]
    have h1 : (X.mulVec wHat - y) ⬝ᵥ (X.mulVec δ) =
        ((empCov X).mulVec wHat - Xᵀ.mulVec y) ⬝ᵥ δ := by
      rw [sub_dotProduct, sub_dotProduct, ha, hb]
    have hnorm_sub : (empCov X).mulVec wHat - Xᵀ.mulVec y = -(lam • wHat) := by
      rw [Matrix.add_mulVec, Matrix.smul_mulVec, Matrix.one_mulVec] at hnorm
      have h0 : (empCov X).mulVec wHat + lam • wHat - Xᵀ.mulVec y = 0 := sub_eq_zero.mpr hnorm
      exact eq_neg_of_add_eq_zero_left
        (by simpa [sub_eq_add_neg, add_assoc, add_comm, add_left_comm] using h0)
    rw [h1, hnorm_sub, neg_dotProduct, smul_dotProduct, smul_eq_mul]; ring
  unfold ridgeRisk
  rw [hXsplit, add_dotProduct, dotProduct_add, dotProduct_add,
    dotProduct_comm (X.mulVec δ) (X.mulVec wHat - y)]
  conv_lhs =>
    rhs
    rw [hw, add_dotProduct, dotProduct_add, dotProduct_add, dotProduct_comm δ wHat]
  linarith

/-- Unique global ridge optimality of 1-layer preconditioned linear self-attention. -/
theorem ridge_preconditioned_linAttn_unique_min {m d : ℕ} (X : Matrix (Fin m) (Fin d) ℝ)
    (y : Fin m → ℝ) {lam : ℝ} (hlam : 0 < lam)
    (Γ : Matrix (Fin d) (Fin d) ℝ)
    (hinv : (empCov X + lam • (1 : Matrix (Fin d) (Fin d) ℝ)) * Γ = 1) :
    let wHat := linAttnUpdate X y Γ 1 0
    (∀ w : Fin d → ℝ, ridgeRisk X y lam wHat ≤ ridgeRisk X y lam w) ∧
    (∀ w : Fin d → ℝ, ridgeRisk X y lam w = ridgeRisk X y lam wHat ↔ w = wHat) := by
  intro wHat
  have hwHat_eq : wHat = Γ.mulVec (Xᵀ.mulVec y) := by simp [wHat, linAttnUpdate]
  have hnorm : (empCov X + lam • (1 : Matrix (Fin d) (Fin d) ℝ)).mulVec wHat = Xᵀ.mulVec y := by
    rw [hwHat_eq, Matrix.mulVec_mulVec, hinv, Matrix.one_mulVec]
  refine ⟨fun w => ?_, fun w => ⟨?_, fun h => h ▸ rfl⟩⟩
  · rw [ridgeRisk_pythagorean_surplus X y lam wHat w hnorm]
    nlinarith [dotProduct_self_nonneg (X.mulVec (w - wHat)), dotProduct_self_nonneg (w - wHat)]
  · intro heq
    rw [ridgeRisk_pythagorean_surplus X y lam wHat w hnorm] at heq
    have hzero : (w - wHat) ⬝ᵥ (w - wHat) = 0 := by
      nlinarith [dotProduct_self_nonneg (X.mulVec (w - wHat)), dotProduct_self_nonneg (w - wHat)]
    exact sub_eq_zero.mp ((dotProduct_self_eq_zero_iff (w - wHat)).mp hzero)

theorem ridge_preconditioned_shrinkage_bias {m d : ℕ} (X : Matrix (Fin m) (Fin d) ℝ)
    (wStar : Fin d → ℝ) (lam : ℝ) (Γ : Matrix (Fin d) (Fin d) ℝ)
    (hinv : Γ * (empCov X + lam • (1 : Matrix (Fin d) (Fin d) ℝ)) = 1) :
    linAttnUpdate X (X.mulVec wStar) Γ 1 0 - wStar = -(lam • (Γ.mulVec wStar)) := by
  have h1 := linAttnUpdate_oneStep_error X wStar Γ 1 0
  rw [zero_sub, one_smul, Matrix.mulVec_neg] at h1
  have hsub : 1 - Γ * empCov X = lam • Γ := by
    rw [Matrix.mul_add, Matrix.mul_smul, Matrix.mul_one] at hinv
    exact eq_of_sub_eq_zero (by rw [← hinv]; abel)
  rw [h1, hsub, Matrix.smul_mulVec]

end RidgeOptimality

section SeparationAndWelch

theorem orthonormal_keys_linAttn_eq_kaczmarz_and_kkt {m d : ℕ} (X : Matrix (Fin m) (Fin d) ℝ)
    (y : Fin m → ℝ) (horth : contextGram X = 1) :
    let w₁ := linAttnUpdate X y 1 1 0
    X.mulVec w₁ = y ∧
    w₁ = ∑ t : Fin m, y t • X t ∧
    (WithLp.toLp 2 w₁ : EuclideanSpace ℝ (Fin d)) =
      gramSynthesize (fun t : Fin m => (WithLp.toLp 2 (X t) : EuclideanSpace ℝ (Fin d))) y ∧
    (∀ w : Fin d → ℝ, X.mulVec w = y → w ⬝ᵥ w = w₁ ⬝ᵥ w₁ + (w - w₁) ⬝ᵥ (w - w₁)) := by
  intro w₁
  have hw₁ : w₁ = Xᵀ.mulVec y := by simp [w₁, linAttnUpdate]
  have hinterp : X.mulVec w₁ = y := by
    rw [hw₁, Matrix.mulVec_mulVec]; change (contextGram X).mulVec y = y; rw [horth, Matrix.one_mulVec]
  have hsum : w₁ = ∑ t : Fin m, y t • X t := by
    ext j; rw [hw₁]
    simp only [Matrix.mulVec, dotProduct, Matrix.transpose_apply, Finset.sum_apply,
      Pi.smul_apply, smul_eq_mul]
    exact Finset.sum_congr rfl fun t _ => mul_comm _ _
  have hgram : (WithLp.toLp 2 w₁ : EuclideanSpace ℝ (Fin d)) =
      gramSynthesize (fun t : Fin m => (WithLp.toLp 2 (X t) : EuclideanSpace ℝ (Fin d))) y := by
    unfold gramSynthesize; ext j; rw [hsum]
    simp only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul]
    change (∑ t : Fin m, y t * X t j) = (∑ t : Fin m, y t • WithLp.toLp 2 (X t)).ofLp j
    simp
  refine ⟨hinterp, hsum, hgram, fun w hw => ?_⟩
  have horth_diff : w₁ ⬝ᵥ (w - w₁) = 0 := by
    calc w₁ ⬝ᵥ (w - w₁) = (Xᵀ.mulVec y) ⬝ᵥ (w - w₁) := congrArg (· ⬝ᵥ (w - w₁)) hw₁
      _ = (w - w₁) ⬝ᵥ (Xᵀ.mulVec y) := dotProduct_comm _ _
      _ = (X.mulVec (w - w₁)) ⬝ᵥ y := by rw [Matrix.dotProduct_mulVec, Matrix.vecMul_transpose]
      _ = 0 := by rw [Matrix.mulVec_sub, hw, hinterp, sub_self, zero_dotProduct]
  have hsplit : w = w₁ + (w - w₁) := by abel
  conv_lhs => rw [hsplit]
  rw [add_dotProduct, dotProduct_add, dotProduct_add, dotProduct_comm (w - w₁) w₁, horth_diff]
  ring

theorem orthonormal_basis_linAttn_exact_recovery {m d : ℕ} (X : Matrix (Fin m) (Fin d) ℝ)
    (wStar : Fin d → ℝ) (hcov : empCov X = 1) :
    linAttnUpdate X (X.mulVec wStar) 1 1 0 = wStar :=
  linAttnUpdate_exact_oneStep_of_left_inv X wStar 0 1 (by rw [Matrix.one_mul, hcov])

theorem unpreconditioned_linAttn_inContext_residual {m d : ℕ} (X : Matrix (Fin m) (Fin d) ℝ)
    (y : Fin m → ℝ) :
    X.mulVec (linAttnUpdate X y 1 1 0) - y = (contextGram X - 1).mulVec y := by
  have hw₁ : linAttnUpdate X y 1 1 0 = Xᵀ.mulVec y := by simp [linAttnUpdate]
  rw [hw₁, Matrix.mulVec_mulVec, Matrix.sub_mulVec, Matrix.one_mulVec]; rfl

/-- **Exact Welch Tight-Frame Bias Identity for 1-Layer Unpreconditioned Linear Self-Attention:**
`‖1 - η S‖_F² = d (1 - η m / d)² + η² ∑_{a, b} (S_{ab} - (m / d) δ_{ab})²`. -/
theorem unpreconditioned_linAttn_welch_tight_frame_bias {m d : ℕ} (hd : 0 < d)
    (X : Matrix (Fin m) (Fin d) ℝ) (hunit : IsUnitDictionary Xᵀ) (η : ℝ) :
    ((1 - η • empCov X) * (1 - η • empCov X)).trace =
      (d : ℝ) * (1 - η * (m : ℝ) / (d : ℝ)) ^ 2 +
        η ^ 2 * ∑ a : Fin d, ∑ b : Fin d,
          (empCov X a b - ((m : ℝ) / (d : ℝ)) * (1 : Matrix (Fin d) (Fin d) ℝ) a b) ^ 2 := by
  have hF : frameOp Xᵀ = empCov X := by unfold frameOp empCov; rw [Matrix.transpose_transpose]
  have htrS : (empCov X).trace = (m : ℝ) := by rw [← hF]; exact trace_frameOp_eq_card Xᵀ hunit
  have htrS2 : (empCov X * empCov X).trace =
      (m : ℝ) ^ 2 / (d : ℝ) +
        ∑ a : Fin d, ∑ b : Fin d,
          (empCov X a b - ((m : ℝ) / (d : ℝ)) * (1 : Matrix (Fin d) (Fin d) ℝ) a b) ^ 2 := by
    rw [← hF]; exact frameOp_sq_trace_exact_excess hd Xᵀ hunit
  have htr1 : (1 : Matrix (Fin d) (Fin d) ℝ).trace = (d : ℝ) := by simp [Matrix.trace]
  have hexpand : ((1 - η • empCov X) * (1 - η • empCov X)).trace =
      (1 : Matrix (Fin d) (Fin d) ℝ).trace - 2 * η * (empCov X).trace +
        η ^ 2 * (empCov X * empCov X).trace := by
    simp only [Matrix.sub_mul, Matrix.mul_sub, Matrix.one_mul, Matrix.mul_one,
      Matrix.smul_mul, Matrix.mul_smul, Matrix.trace_sub, Matrix.trace_smul, smul_eq_mul]
    ring
  have hd_ne : (d : ℝ) ≠ 0 := ne_of_gt (Nat.cast_pos.mpr hd)
  rw [hexpand, htr1, htrS, htrS2]; field_simp [hd_ne]; ring

theorem unpreconditioned_linAttn_zero_bias_iff_tight_frame {m d : ℕ} (hd : 0 < d) (hm : 0 < m)
    (X : Matrix (Fin m) (Fin d) ℝ) (hunit : IsUnitDictionary Xᵀ) (η : ℝ) :
    1 - η • empCov X = 0 ↔
      empCov X = ((m : ℝ) / (d : ℝ)) • (1 : Matrix (Fin d) (Fin d) ℝ) ∧
      η = (d : ℝ) / (m : ℝ) := by
  have hd_pos : (0 : ℝ) < (d : ℝ) := Nat.cast_pos.mpr hd
  have hm_pos : (0 : ℝ) < (m : ℝ) := Nat.cast_pos.mpr hm
  constructor
  · intro hzero
    have htr0 : ((1 - η • empCov X) * (1 - η • empCov X)).trace = 0 := by
      rw [hzero, Matrix.zero_mul, Matrix.trace_zero]
    rw [unpreconditioned_linAttn_welch_tight_frame_bias hd X hunit η] at htr0
    have hsum_nn : 0 ≤ ∑ a : Fin d, ∑ b : Fin d,
        (empCov X a b - ((m : ℝ) / (d : ℝ)) * (1 : Matrix (Fin d) (Fin d) ℝ) a b) ^ 2 :=
      Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => sq_nonneg _
    have ht1_nn : 0 ≤ (d : ℝ) * (1 - η * (m : ℝ) / (d : ℝ)) ^ 2 := mul_nonneg hd_pos.le (sq_nonneg _)
    have ht2_nn : 0 ≤ η ^ 2 * ∑ a : Fin d, ∑ b : Fin d,
        (empCov X a b - ((m : ℝ) / (d : ℝ)) * (1 : Matrix (Fin d) (Fin d) ℝ) a b) ^ 2 :=
      mul_nonneg (sq_nonneg _) hsum_nn
    have ht1_0 : (d : ℝ) * (1 - η * (m : ℝ) / (d : ℝ)) ^ 2 = 0 := by linarith
    have ht2_0 : η ^ 2 * ∑ a : Fin d, ∑ b : Fin d,
        (empCov X a b - ((m : ℝ) / (d : ℝ)) * (1 : Matrix (Fin d) (Fin d) ℝ) a b) ^ 2 = 0 := by
      linarith
    have hlin : η * (m : ℝ) / (d : ℝ) = 1 :=
      (sub_eq_zero.mp (sq_eq_zero_iff.mp ((mul_eq_zero.mp ht1_0).resolve_left hd_pos.ne'))).symm
    have hη_eq : η = (d : ℝ) / (m : ℝ) := by field_simp [hd_pos.ne', hm_pos.ne'] at hlin ⊢; linarith
    have hsum_0 : ∑ a : Fin d, ∑ b : Fin d,
        (empCov X a b - ((m : ℝ) / (d : ℝ)) * (1 : Matrix (Fin d) (Fin d) ℝ) a b) ^ 2 = 0 :=
      (mul_eq_zero.mp ht2_0).resolve_left (pow_ne_zero 2 (hη_eq ▸ (div_pos hd_pos hm_pos).ne'))
    have htight : empCov X = ((m : ℝ) / (d : ℝ)) • (1 : Matrix (Fin d) (Fin d) ℝ) := by
      ext a b
      have ha := (Finset.sum_eq_zero_iff_of_nonneg fun a' _ =>
        Finset.sum_nonneg fun _ _ => sq_nonneg _).mp hsum_0 a (Finset.mem_univ a)
      have hab := (Finset.sum_eq_zero_iff_of_nonneg fun _ _ => sq_nonneg _).mp ha b
        (Finset.mem_univ b)
      simpa [Matrix.smul_apply, smul_eq_mul] using sub_eq_zero.mp (sq_eq_zero_iff.mp hab)
    exact ⟨htight, hη_eq⟩
  · rintro ⟨htight, hη_eq⟩
    rw [htight, hη_eq, smul_smul,
      show ((d : ℝ) / (m : ℝ)) * ((m : ℝ) / (d : ℝ)) = 1 by field_simp [hd_pos.ne', hm_pos.ne'],
      one_smul, sub_self]

theorem oversubscribed_unscaled_linAttn_strict_bias {m d : ℕ} (hd : 0 < d) (hmd : d < m)
    (X : Matrix (Fin m) (Fin d) ℝ) (hunit : IsUnitDictionary Xᵀ) :
    ((m : ℝ) - (d : ℝ)) ^ 2 / (d : ℝ) ≤ ((1 - empCov X) * (1 - empCov X)).trace ∧
    0 < ((1 - empCov X) * (1 - empCov X)).trace ∧
    ∃ wStar : Fin d → ℝ, linAttnUpdate X (X.mulVec wStar) 1 1 0 ≠ wStar := by
  have hd_pos : (0 : ℝ) < (d : ℝ) := Nat.cast_pos.mpr hd
  have hm_gt : (d : ℝ) < (m : ℝ) := Nat.cast_lt.mpr hmd
  have hbias := unpreconditioned_linAttn_welch_tight_frame_bias hd X hunit 1
  simp only [one_smul, one_mul, one_pow] at hbias
  have hterm1 : (d : ℝ) * (1 - (m : ℝ) / (d : ℝ)) ^ 2 = ((m : ℝ) - (d : ℝ)) ^ 2 / (d : ℝ) := by
    field_simp [hd_pos.ne']; ring
  have hsum_nn : 0 ≤ ∑ a : Fin d, ∑ b : Fin d,
      (empCov X a b - ((m : ℝ) / (d : ℝ)) * (1 : Matrix (Fin d) (Fin d) ℝ) a b) ^ 2 :=
    Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => sq_nonneg _
  have hge : ((m : ℝ) - (d : ℝ)) ^ 2 / (d : ℝ) ≤ ((1 - empCov X) * (1 - empCov X)).trace := by
    linarith
  have hpos : 0 < ((1 - empCov X) * (1 - empCov X)).trace :=
    lt_of_lt_of_le (div_pos (pow_pos (sub_pos.mpr hm_gt) 2) hd_pos) hge
  refine ⟨hge, hpos, ?_⟩
  by_contra hall; push Not at hall
  have hmat0 : 1 - empCov X = 0 := by
    ext i j
    have herr := linAttnUpdate_oneStep_error X (Pi.single j (1 : ℝ)) 1 1 0
    rw [hall (Pi.single j (1 : ℝ)), sub_self, zero_sub, one_smul, Matrix.one_mul,
      Matrix.mulVec_neg] at herr
    have hi := congrFun (neg_eq_zero.mp herr.symm) i
    simpa [Matrix.mulVec_single] using hi
  rw [hmat0, Matrix.zero_mul, Matrix.trace_zero] at hpos
  exact lt_irrefl 0 hpos

/-- Constructive correlated-key strict separation witness contrasting 1-layer unpreconditioned
linear attention against preconditioned GD, Gram-KKT synthesis, and Kaczmarz frame bounds. -/
theorem correlated_keys_linAttn_vs_kaczmarz_kkt_separation :
    let X : Matrix (Fin 2) (Fin 2) ℝ := !![1, 0; (3 / 5 : ℝ), (4 / 5 : ℝ)]
    let wStar : Fin 2 → ℝ := ![1, (1 / 2 : ℝ)]
    let y : Fin 2 → ℝ := X.mulVec wStar
    let Γ : Matrix (Fin 2) (Fin 2) ℝ := !![(1 : ℝ), (-3 / 4 : ℝ); (-3 / 4 : ℝ), (17 / 8 : ℝ)]
    let wUnprec : Fin 2 → ℝ := linAttnUpdate X y 1 1 0
    let kVec : Fin 2 → EuclideanSpace ℝ (Fin 2) := fun t => WithLp.toLp 2 (X t)
    let lam : Fin 2 → ℝ := fun _ => (5 / 8 : ℝ)
    IsUnitDictionary Xᵀ ∧
    y = ![1, 1] ∧
    (wUnprec - wStar) ⬝ᵥ (wUnprec - wStar) = (9 / 20 : ℝ) ∧
    (X.mulVec wUnprec - y) ⬝ᵥ (X.mulVec wUnprec - y) = (18 / 25 : ℝ) ∧
    linAttnUpdate X y Γ 1 0 = wStar ∧
    IsKKTCertificate kVec y lam ∧
    gramSynthesize kVec lam = WithLp.toLp 2 wStar ∧
    (∀ u : Fin 2 → ℝ, (2 / 5 : ℝ) * (u ⬝ᵥ u) ≤ ∑ t : Fin 2, (X t ⬝ᵥ u) ^ 2) := by
  intro X wStar y Γ wUnprec kVec lam
  have hunit : IsUnitDictionary Xᵀ := fun j => by
    fin_cases j <;>
      (simp only [gram, Matrix.transpose_transpose, Matrix.mul_apply, Matrix.transpose_apply,
        Fin.sum_univ_two, X, Matrix.of_apply, Matrix.cons_val', Matrix.cons_val_zero,
        Matrix.cons_val_one, Matrix.cons_val_fin_one]; norm_num)
  have hy : y = ![1, 1] := by
    ext i; fin_cases i <;>
      (simp only [y, X, wStar, Matrix.mulVec, dotProduct, Fin.sum_univ_two,
        Matrix.of_apply, Matrix.cons_val', Matrix.cons_val_zero, Matrix.cons_val_one,
        Matrix.cons_val_fin_one]; norm_num)
  have hwUnprec_val : wUnprec = ![(8 / 5 : ℝ), (4 / 5 : ℝ)] := by
    ext i; fin_cases i <;>
      (simp only [wUnprec, linAttnUpdate, hy, X, Matrix.mulVec_zero, sub_zero, zero_add,
        one_smul, Matrix.one_mulVec, Matrix.mulVec, dotProduct, Matrix.transpose_apply,
        Fin.sum_univ_two, Matrix.of_apply, Matrix.cons_val', Matrix.cons_val_zero,
        Matrix.cons_val_one, Matrix.cons_val_fin_one]; norm_num)
  have hparam_err : (wUnprec - wStar) ⬝ᵥ (wUnprec - wStar) = (9 / 20 : ℝ) := by
    rw [hwUnprec_val]
    simp only [dotProduct, Pi.sub_apply, wStar, Fin.sum_univ_two, Matrix.cons_val_zero,
      Matrix.cons_val_one, Matrix.cons_val_fin_one]; norm_num
  have hic_err : (X.mulVec wUnprec - y) ⬝ᵥ (X.mulVec wUnprec - y) = (18 / 25 : ℝ) := by
    rw [hwUnprec_val, hy]
    simp only [dotProduct, Pi.sub_apply, Matrix.mulVec, X, Fin.sum_univ_two, Matrix.of_apply,
      Matrix.cons_val', Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one]; norm_num
  have hprecond : linAttnUpdate X y Γ 1 0 = wStar := by
    ext i; fin_cases i <;>
      (simp only [linAttnUpdate, hy, X, Γ, wStar, Matrix.mulVec_zero, sub_zero, zero_add,
        one_smul, Matrix.mulVec, dotProduct, Matrix.transpose_apply, Fin.sum_univ_two,
        Matrix.of_apply, Matrix.cons_val', Matrix.cons_val_zero, Matrix.cons_val_one,
        Matrix.cons_val_fin_one]; norm_num)
  have hGmul : (gramMatrix kVec).mulVec lam = y := by
    ext i; rw [hy]; fin_cases i <;>
      (simp only [gramMatrix, kVec, lam, Matrix.mulVec, dotProduct, PiLp.inner_apply,
        RCLike.inner_apply, conj_trivial, Fin.sum_univ_two, X, Matrix.of_apply, Matrix.cons_val',
        Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one]; norm_num)
  have hkkt : IsKKTCertificate kVec y lam :=
    ⟨fun _ => by norm_num [lam], fun k => by rw [hGmul], fun k => by rw [hGmul, sub_self, mul_zero]⟩
  have hsynth : gramSynthesize kVec lam = WithLp.toLp 2 wStar := by
    unfold gramSynthesize; ext j; fin_cases j <;>
      (simp only [kVec, lam, X, wStar, Fin.sum_univ_two, PiLp.add_apply, PiLp.smul_apply,
        smul_eq_mul, Matrix.of_apply, Matrix.cons_val', Matrix.cons_val_zero,
        Matrix.cons_val_one, Matrix.cons_val_fin_one]; norm_num)
  have hframe : ∀ u : Fin 2 → ℝ, (2 / 5 : ℝ) * (u ⬝ᵥ u) ≤ ∑ t : Fin 2, (X t ⬝ᵥ u) ^ 2 := fun u => by
    simp only [dotProduct, Fin.sum_univ_two, X, Matrix.of_apply, Matrix.cons_val',
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one]
    nlinarith [sq_nonneg (2 * u 0 + u 1)]
  exact ⟨hunit, hy, hparam_err, hic_err, hprecond, hkkt, hsynth, hframe⟩

end SeparationAndWelch

section OODCovariateShift

theorem ood_oneStep_covariate_shift_error {m d : ℕ} (X_test : Matrix (Fin m) (Fin d) ℝ)
    (S_train Γ : Matrix (Fin d) (Fin d) ℝ) (hinv : Γ * S_train = 1) (wStar : Fin d → ℝ) :
    linAttnUpdate X_test (X_test.mulVec wStar) Γ 1 0 - wStar =
      -((1 - Γ * empCov X_test).mulVec wStar) ∧
    linAttnUpdate X_test (X_test.mulVec wStar) Γ 1 0 - wStar =
      -(Γ.mulVec ((S_train - empCov X_test).mulVec wStar)) := by
  have h1 : linAttnUpdate X_test (X_test.mulVec wStar) Γ 1 0 - wStar =
      -((1 - Γ * empCov X_test).mulVec wStar) := by
    simpa [one_smul] using linAttnUpdate_Lstep_from_zero X_test wStar Γ 1 1
  have h2 : 1 - Γ * empCov X_test = Γ * (S_train - empCov X_test) := by rw [Matrix.mul_sub, hinv]
  exact ⟨h1, by rw [h1, h2, Matrix.mulVec_mulVec]⟩

theorem ood_oneStep_exact_iff_ker {m d : ℕ} (X_test : Matrix (Fin m) (Fin d) ℝ)
    (S_train Γ : Matrix (Fin d) (Fin d) ℝ) (hinv : Γ * S_train = 1)
    (hinj : ∀ v : Fin d → ℝ, Γ.mulVec v = 0 → v = 0) (wStar : Fin d → ℝ) :
    linAttnUpdate X_test (X_test.mulVec wStar) Γ 1 0 = wStar ↔
      (empCov X_test - S_train).mulVec wStar = 0 := by
  have herr := (ood_oneStep_covariate_shift_error X_test S_train Γ hinv wStar).2
  rw [← sub_eq_zero, herr, neg_eq_zero]
  constructor
  · intro h
    have h0 := hinj _ h
    rw [Matrix.sub_mulVec] at h0 ⊢
    exact sub_eq_zero.mpr (sub_eq_zero.mp h0).symm
  · intro h
    rw [Matrix.sub_mulVec] at h ⊢
    rw [show S_train.mulVec wStar - (empCov X_test).mulVec wStar = 0 from
      sub_eq_zero.mpr (sub_eq_zero.mp h).symm, Matrix.mulVec_zero]

/-- **Exact `L`-Layer Isotropic OOD Scale-Shift Trajectory:**
when `S_test = α • S_train` under `Γ * S_train = 1`, `w_L - w* = -((1 - η α)^L • w*)`. -/
theorem ood_isotropic_scale_shift_Lstep {m d : ℕ} (X_test : Matrix (Fin m) (Fin d) ℝ)
    (S_train Γ : Matrix (Fin d) (Fin d) ℝ) (α η : ℝ)
    (hinv : Γ * S_train = 1) (hscale : empCov X_test = α • S_train)
    (wStar : Fin d → ℝ) (L : ℕ) :
    (linAttnUpdate X_test (X_test.mulVec wStar) Γ η)^[L] 0 - wStar =
      -(((1 - η * α) ^ L) • wStar) := by
  rw [linAttnUpdate_Lstep_from_zero, hscale, Matrix.mul_smul, hinv, smul_smul,
    show (1 : Matrix (Fin d) (Fin d) ℝ) - (η * α) • (1 : Matrix (Fin d) (Fin d) ℝ) =
      (1 - η * α) • (1 : Matrix (Fin d) (Fin d) ℝ) by rw [sub_smul, one_smul],
    smul_pow, one_pow, Matrix.smul_mulVec, Matrix.one_mulVec]

/-- **OOD Scale-Shift Edge-of-Stability Trichotomy (`α > 0, η > 0, w* ≠ 0`):**
1. `0 < η α < 2`: exponential OOD recovery `‖e_L‖ → 0` as depth `L → ∞`;
2. `η α = 2`: permanent period-2 oscillation `‖e_L‖ = ‖w*‖`;
3. `η α > 2`: exponential OOD blow-up `‖e_L‖ → +∞`. -/
theorem ood_scale_shift_eos_trichotomy {m d : ℕ} (X_test : Matrix (Fin m) (Fin d) ℝ)
    (S_train Γ : Matrix (Fin d) (Fin d) ℝ) {α η : ℝ} (hα : 0 < α) (hη : 0 < η)
    (hinv : Γ * S_train = 1) (hscale : empCov X_test = α • S_train)
    {wStar : Fin d → ℝ} (hw : wStar ≠ 0) :
    let errNorm : ℕ → ℝ := fun L =>
      ‖(WithLp.toLp 2 ((linAttnUpdate X_test (X_test.mulVec wStar) Γ η)^[L] 0 - wStar) :
          EuclideanSpace ℝ (Fin d))‖
    (η * α < 2 → Tendsto errNorm atTop (nhds 0)) ∧
    (η * α = 2 → ∀ L : ℕ, errNorm L = ‖(WithLp.toLp 2 wStar : EuclideanSpace ℝ (Fin d))‖) ∧
    (2 < η * α → Tendsto errNorm atTop atTop) := by
  intro errNorm
  have hw_eucl_ne : (WithLp.toLp 2 wStar : EuclideanSpace ℝ (Fin d)) ≠ 0 := fun h0 => hw <| by
    ext i; simpa using congrArg (fun z : EuclideanSpace ℝ (Fin d) => z.ofLp i) h0
  have hw_pos : 0 < ‖(WithLp.toLp 2 wStar : EuclideanSpace ℝ (Fin d))‖ :=
    norm_pos_iff.mpr hw_eucl_ne
  have herr_eq : ∀ L : ℕ,
      errNorm L = |1 - η * α| ^ L * ‖(WithLp.toLp 2 wStar : EuclideanSpace ℝ (Fin d))‖ := fun L => by
    dsimp only [errNorm]
    rw [ood_isotropic_scale_shift_Lstep X_test S_train Γ α η hinv hscale wStar L]
    have hto : (WithLp.toLp 2 (-(((1 - η * α) ^ L) • wStar)) : EuclideanSpace ℝ (Fin d)) =
        -(((1 - η * α) ^ L) • (WithLp.toLp 2 wStar : EuclideanSpace ℝ (Fin d))) := rfl
    rw [hto, norm_neg, norm_smul, Real.norm_eq_abs, abs_pow]
  refine ⟨?_, ?_, ?_⟩
  · intro hlt
    have habs : |1 - η * α| < 1 := abs_lt.mpr ⟨by linarith, by linarith [mul_pos hη hα]⟩
    rw [show errNorm = fun L =>
        |1 - η * α| ^ L * ‖(WithLp.toLp 2 wStar : EuclideanSpace ℝ (Fin d))‖ from funext herr_eq]
    simpa only [zero_mul] using
      (tendsto_pow_atTop_nhds_zero_of_lt_one (abs_nonneg _) habs).mul_const _
  · intro heq L; rw [herr_eq L, heq]; norm_num
  · intro hgt
    have habs : |1 - η * α| = η * α - 1 := by rw [abs_of_neg (by linarith)]; ring
    rw [show errNorm = fun L =>
        (η * α - 1) ^ L * ‖(WithLp.toLp 2 wStar : EuclideanSpace ℝ (Fin d))‖ from
      funext fun L => by rw [herr_eq L, habs]]
    exact (tendsto_pow_atTop_atTop_of_one_lt (by linarith : 1 < η * α - 1)).atTop_mul_const hw_pos

end OODCovariateShift

/-! ## Part IV: Dynamics–Gauge–Sheaf–Invertibility Master Unification Chains -/

section NoetherLoRASheafCommitment

/-- **Noether–LoRA–Zero-Leakage–Nuclear-Norm–Cokernel Flow Master Theorem:** -/
theorem noether_lora_flow_balanced_zeroLeakage_sheaf_master {m r n p k : ℕ}
    (B : ℝ → Matrix (Fin m) (Fin r) ℝ) (A : ℝ → Matrix (Fin r) (Fin n) ℝ)
    (G : ℝ → Matrix (Fin m) (Fin n) ℝ)
    (hB : ∀ t, HasMatrixDerivAt B (-(G t * (A t)ᵀ)) t)
    (hA : ∀ t, HasMatrixDerivAt A (-((B t)ᵀ * G t)) t)
    (hbal0 : (B 0)ᵀ * B 0 = A 0 * (A 0)ᵀ)
    (K₀ : Matrix (Fin n) (Fin p) ℝ) (t : ℝ)
    (hinj : ∀ v : Fin r → ℝ, (B t).mulVec v = 0 → v = 0)
    (U : Matrix (Fin m) (Fin k) ℝ) (V : Matrix (Fin n) (Fin k) ℝ)
    (hU : Uᵀ * U = 1) (hV : Vᵀ * V = 1) :
    (∀ Q : (Matrix (Fin r) (Fin r) ℝ)ˣ,
      loraCost (B t) (A t) ≤ loraCost (B t * Q.val) (Q.inv * A t)) ∧
    2 * (Uᵀ * (B t * A t) * V).trace ≤ loraCost (B t) (A t) ∧
    (B t * A t * K₀ = 0 ↔ A t * K₀ = 0) ∧
    (∀ Q : (Matrix (Fin r) (Fin r) ℝ)ˣ, (Q.inv * A t) * K₀ = 0 ↔ A t * K₀ = 0) ∧
    (∀ W : Matrix (Fin m) (Fin n) ℝ,
      |(Module.finrank ℝ ((Fin m → ℝ) ⧸ LinearMap.range (Matrix.toLin' (W + B t * A t))) : ℤ) -
        (Module.finrank ℝ ((Fin m → ℝ) ⧸ LinearMap.range (Matrix.toLin' W)) : ℤ)| ≤ (r : ℤ)) := by
  have hopt := (noether_balanced_init_stays_lora_optimal B A G hB hA hbal0 t).2
  have hnuc : 2 * (Uᵀ * (B t * A t) * V).trace ≤ loraCost (B t) (A t) := by
    have hid := frobenius_sum_sub_two_trace_identity (B t) (A t) U V hU hV
    linarith [frobSq_nonneg (Uᵀ * B t - Vᵀ * (A t)ᵀ),
      frobSq_nonneg (B t - U * (Uᵀ * B t)),
      frobSq_nonneg ((A t)ᵀ - V * (Vᵀ * (A t)ᵀ))]
  exact ⟨hopt, hnuc, lora_zero_leakage_iff_A_zero_leakage (B t) (A t) K₀ hinj,
    fun Q => lora_zero_leakage_gauge_invariant (A t) K₀ Q,
    fun W => lora_matrix_cokernel_cap W (B t) (A t)⟩

/-- **Weight-Decay Contraction + Cellular-Sheaf `H¹` Obstruction Survival Along Rank-`r` Flows:** -/
theorem weightDecay_lora_flow_contracts_with_sheaf_survival
    {m r n : ℕ} {lam : ℝ} (hlam : 0 < lam)
    (B : ℝ → Matrix (Fin m) (Fin r) ℝ) (A : ℝ → Matrix (Fin r) (Fin n) ℝ)
    (G : ℝ → Matrix (Fin m) (Fin n) ℝ)
    (hB : ∀ t, HasMatrixDerivAt B (-(G t * (A t)ᵀ) - lam • B t) t)
    (hA : ∀ t, HasMatrixDerivAt A (-((B t)ᵀ * G t) - lam • A t) t)
    {V E : Type*} [Fintype V] [Fintype E] {Gr : DirGraph V E}
    (F : CellularSheaf Gr)
    (resSrc' : ∀ e : E, (Fin (F.vDim (Gr.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (resTgt' : ∀ e : E, (Fin (F.vDim (Gr.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (A_lin : SheafC0 F →ₗ[ℝ] (Fin r → ℝ))
    (B_lin : (Fin r → ℝ) →ₗ[ℝ] SheafC1 F)
    (hfac : sheafδ0 (editedSheaf F resSrc' resTgt') - sheafδ0 F = B_lin.comp A_lin)
    (hgt : r < Module.finrank ℝ (SheafH1 F)) :
    Tendsto (fun t => frobSq (gramImbalance (B t) (A t))) atTop (nhds 0) ∧
    (∀ t (Q : (Matrix (Fin r) (Fin r) ℝ)ˣ), (B t * Q.val) * (Q.inv * A t) = B t * A t) ∧
    0 < Module.finrank ℝ (SheafH1 (editedSheaf F resSrc' resTgt')) ∧
    Module.finrank ℝ (SheafH1 F) - r ≤
      Module.finrank ℝ (SheafH1 (editedSheaf F resSrc' resTgt')) := by
  have hwd := (weightDecay_gramImbalance_tendsto_zero hlam B A G hB hA).2
  have hsurv := lora_rank_r_obstruction_survives
    (sheafδ0 F) (sheafδ0 (editedSheaf F resSrc' resTgt')) A_lin B_lin hfac hgt
  exact ⟨hwd, fun t Q => lora_gl_gauge_invariant (B t) (A t) Q, hsurv.1, hsurv.2⟩

/-- **Discrete Noether Defect + Lipschitz Commitment-Window No-Basin-Flip Master Certificate:** -/
theorem discrete_noether_lora_sheaf_commitment_master
    {m r n : ℕ} (η lam : ℝ) (G : Matrix (Fin m) (Fin n) ℝ)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    {Z Cfg : Type*} [NormedAddCommGroup Z]
    (stepFn : ℕ → Cfg → Z → Z) (b b' : ℕ → Cfg) (z z' : ℕ → Z)
    (margin : Z → ℝ) (L K θ : ℝ) (T : ℕ)
    (hL : 0 ≤ L) (hK : 0 ≤ K)
    (hz : ∀ t < T, z (t + 1) = stepFn t (b t) (z t))
    (hz' : ∀ t < T, z' (t + 1) = stepFn t (b' t) (z' t))
    (hcfg : ∀ t < T, b' t = b t)
    (hFlip : ∀ t < T, ∀ u v : Z, ‖stepFn t (b t) u - stepFn t (b t) v‖ ≤ L * ‖u - v‖)
    (hmlip : ∀ u v : Z, |margin u - margin v| ≤ K * ‖u - v‖)
    (hclear : ∀ t ≤ T, K * L ^ t * ‖z' 0 - z 0‖ < |margin (z t) - θ|)
    (hbase : NoEventOnWindow (fun t => margin (z t)) θ 0 (T + 1)) :
    gramImbalance (gdWeightDecayStepB η lam G B A) (gdWeightDecayStepA η lam G B A) =
      ((1 - η * lam) ^ 2) • gramImbalance B A +
        (η ^ 2) • (A * Gᵀ * G * Aᵀ - Bᵀ * G * Gᵀ * B) ∧
    (∀ t ≤ T, (θ ≤ margin (z' t) ↔ θ ≤ margin (z t))) ∧
    NoEventOnWindow (fun t => margin (z' t)) θ 0 (T + 1) :=
  ⟨discrete_gd_weightDecay_noether_defect_exact η lam G B A,
    no_basin_flip_of_lipschitz_clearance stepFn b b' z z' margin L K θ T
      hL hK hz hz' hcfg hFlip hmlip hclear,
    no_event_window_of_lipschitz_clearance stepFn b b' z z' margin L K θ T
      hL hK hz hz' hcfg hFlip hmlip hclear hbase⟩

/-- **Exact-Gram KKT × LoRA Zero-Leakage Bridge:** -/
theorem lora_zeroLeakage_kkt_pythagorean_bridge {m r n p q : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (K₀ : Matrix (Fin n) (Fin p) ℝ)
    (hinj : ∀ v : Fin r → ℝ, B.mulVec v = 0 → v = 0)
    (i : Fin m)
    (rows : Fin q → EuclideanSpace ℝ (Fin n)) (h : Fin q → ℝ) (lam : Fin q → ℝ)
    (hcert : IsKKTCertificate rows h lam)
    (hfeas : IsFeasible rows h ((EuclideanSpace.equiv (Fin n) ℝ).symm ((B * A) i))) :
    let u_i : EuclideanSpace ℝ (Fin n) := (EuclideanSpace.equiv (Fin n) ℝ).symm ((B * A) i)
    let u_star : EuclideanSpace ℝ (Fin n) := gramSynthesize rows lam
    (B * A * K₀ = 0 ↔ A * K₀ = 0) ∧
    (A * K₀ = 0 → ∀ j : Fin p,
      inner ℝ ((EuclideanSpace.equiv (Fin n) ℝ).symm (K₀ᵀ j)) u_i = 0) ∧
    (‖u_i‖ ^ 2 - ‖u_star‖ ^ 2 =
      ‖u_i - u_star‖ ^ 2 + 2 * ∑ k : Fin q, lam k * (inner ℝ (rows k) u_i - h k)) ∧
    ‖u_star‖ ^ 2 ≤ ‖u_i‖ ^ 2 := by
  intro u_i u_star
  have hzl := lora_zero_leakage_iff_A_zero_leakage B A K₀ hinj
  have horth : A * K₀ = 0 → ∀ j : Fin p,
      inner ℝ ((EuclideanSpace.equiv (Fin n) ℝ).symm (K₀ᵀ j)) u_i = 0 := fun hAK j => by
    have hij : (B * A * K₀) i j = 0 := congrFun (congrFun (hzl.mpr hAK) i) j
    have hinner : inner ℝ ((EuclideanSpace.equiv (Fin n) ℝ).symm (K₀ᵀ j)) u_i = (B * A * K₀) i j := by
      rw [PiLp.inner_apply]; simp only [u_i, Matrix.mul_apply, RCLike.inner_apply, conj_trivial]; rfl
    exact hinner.trans hij
  have hpyth := kkt_pythagorean_surplus rows h lam u_i hcert.compSlack
  have hnonneg : 0 ≤ ∑ k : Fin q, lam k * (inner ℝ (rows k) u_i - h k) :=
    Finset.sum_nonneg fun k _ => mul_nonneg (hcert.dualNonneg k) (sub_nonneg.mpr (hfeas k))
  exact ⟨hzl, horth, hpyth, by nlinarith [sq_nonneg ‖u_i - u_star‖]⟩

end NoetherLoRASheafCommitment

section PreNormParityDescentInvertibility

theorem centerProj_nonexpansive {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (h : E) (hh : ‖h‖ = 1) (x y : E) :
    ‖centerProj h x - centerProj h y‖ ≤ ‖x - y‖ := by
  let z := x - y
  rw [show centerProj h x - centerProj h y = centerProj h z from (map_sub (centerProj h) x y).symm]
  have horth : inner ℝ (centerProj h z) ((inner ℝ h z) • h) = 0 := by
    simp only [centerProj, LinearMap.coe_mk, AddHom.coe_mk, inner_smul_right, inner_sub_left,
      inner_smul_left, real_inner_self_eq_norm_sq, hh, one_pow, mul_one, conj_trivial]
    rw [real_inner_comm]; ring
  have hsq : ‖z‖ ^ 2 = ‖centerProj h z‖ ^ 2 + ‖(inner ℝ h z) • h‖ ^ 2 := by
    conv_lhs => rw [show z = centerProj h z + (inner ℝ h z) • h by simp [centerProj]]
    rw [norm_add_sq_real, horth]; ring
  rw [norm_smul, Real.norm_eq_abs, hh, mul_one, sq_abs] at hsq
  nlinarith [sq_nonneg (inner ℝ h z), norm_nonneg (centerProj h z), norm_nonneg z]

theorem preLayerNorm_sublayer_global_lipschitz_of_ball_lip {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] {D eps M : ℝ} (hD : 0 < D) (heps : 0 < eps) (hM0 : 0 ≤ M)
    (h : E) (hh : ‖h‖ = 1) {g : E → E}
    (hLip : ∀ a b : E, ‖a‖ ≤ Real.sqrt D → ‖b‖ ≤ Real.sqrt D → ‖g a - g b‖ ≤ M * ‖a - b‖)
    (x y : E) :
    ‖g (prenormVec D eps (centerProj h) LinearMap.id x) -
        g (prenormVec D eps (centerProj h) LinearMap.id y)‖ ≤
      (M / Real.sqrt eps) * ‖x - y‖ := by
  have h4 : ‖normVec D eps (centerProj h x) - normVec D eps (centerProj h y)‖ ≤
      ‖x - y‖ / Real.sqrt eps :=
    (normVec_global_lipschitz hD heps (centerProj h x) (centerProj h y)).trans
      (div_le_div_of_nonneg_right (centerProj_nonexpansive h hh x y) (Real.sqrt_pos.mpr heps).le)
  calc ‖g (prenormVec D eps (centerProj h) LinearMap.id x) -
          g (prenormVec D eps (centerProj h) LinearMap.id y)‖
      ≤ M * ‖normVec D eps (centerProj h x) - normVec D eps (centerProj h y)‖ :=
        hLip _ _ (norm_normVec_le_sqrt hD heps _) (norm_normVec_le_sqrt hD heps _)
    _ ≤ M * (‖x - y‖ / Real.sqrt eps) := mul_le_mul_of_nonneg_left h4 hM0
    _ = (M / Real.sqrt eps) * ‖x - y‖ := by ring

theorem preLayerNorm_sublayer_global_lipschitz {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] {D eps M : ℝ} (hD : 0 < D) (heps : 0 < eps) (hM0 : 0 ≤ M)
    (h : E) (hh : ‖h‖ = 1) {g : E → E} (hLip : ∀ a b : E, ‖g a - g b‖ ≤ M * ‖a - b‖)
    (x y : E) :
    ‖g (prenormVec D eps (centerProj h) LinearMap.id x) -
        g (prenormVec D eps (centerProj h) LinearMap.id y)‖ ≤
      (M / Real.sqrt eps) * ‖x - y‖ :=
  preLayerNorm_sublayer_global_lipschitz_of_ball_lip hD heps hM0 h hh (fun a b _ _ => hLip a b) x y

/-- **Depth-1 Pre-Norm GLU Parity–Invertibility–Quantization–Gauge Triad:** -/
theorem prenorm_glu_parity_invertibility_quantized_triad {J : Type*} {n : ℕ}
    {D eps M Δ : ℝ} (hD : 0 < D) (heps : 0 < eps) (hM0 : 0 ≤ M) (hM : M < Real.sqrt eps)
    (hΔ : 0 ≤ Δ) (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → EuclideanSpace ℝ (Fin n))
    (hLip : ∀ a b, ‖a‖ ≤ Real.sqrt D → ‖b‖ ≤ Real.sqrt D →
      ‖gluMLP s (gatedAct ψ) w u d a - gluMLP s (gatedAct ψ) w u d b‖ ≤ M * ‖a - b‖)
    {q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)} (hq : IsCoordQuantizer Δ q)
    (L : ℕ) :
    let B := prenormGLUResidual D eps LinearMap.id LinearMap.id s (gatedAct ψ) w u d
    (∀ x, B x + B (-x) = (eps + ‖x‖ ^ 2 / D)⁻¹ • bilinearMLP s w u d x) ∧
    Function.Bijective B ∧
    (∀ x y, (1 - M / Real.sqrt eps) * ‖x - y‖ ≤ ‖B x - B y‖ ∧
      ‖B x - B y‖ ≤ (1 + M / Real.sqrt eps) * ‖x - y‖) ∧
    (∀ x y, Δ * Real.sqrt (n : ℝ) / (1 - M / Real.sqrt eps) ^ L < ‖x - y‖ →
      q (B^[L] x) ≠ q (B^[L] y)) ∧
    (∀ (α : J → ℝ), (∀ j ∈ s, α j ≠ 0) → ∀ x,
      prenormGLUResidual D eps LinearMap.id LinearMap.id s (gatedAct ψ)
        w (fun j => α j • u j) (fun j => (α j)⁻¹ • d j) x = B x) := by
  intro B
  refine ⟨fun x => prenorm_glu_residual_antipodal_collapse hD heps.le LinearMap.id LinearMap.id s hψ w u d x,
    prenormResBlock_global_bijective_of_ball_lip hD heps hM0 hM hLip,
    fun x y => prenormResBlock_global_bilipschitz_of_ball_lip hD heps hM0 hLip x y,
    fun _ _ hsep => quantized_prenormResBlock_iterate_zero_collision_of_ball_lip L hD heps hM0 hM hΔ hLip hq hsep,
    fun α hα x => by unfold prenormGLUResidual B; rw [gluMLP_gauge_invariant s (gatedAct ψ) w u d α hα]; rfl⟩

/-- Explicit non-vacuous SwiGLU witness inhabiting `prenorm_glu_parity_invertibility_quantized_triad`. -/
theorem prenorm_glu_triad_nonvacuous_swiglu_witness
    {Δ : ℝ} (hΔ : 0 ≤ Δ)
    {q : EuclideanSpace ℝ (Fin 1) → EuclideanSpace ℝ (Fin 1)} (hq : IsCoordQuantizer Δ q)
    (L : ℕ) :
    let e₀ : EuclideanSpace ℝ (Fin 1) := WithLp.toLp 2 (fun _ : Fin 1 => (1 : ℝ))
    let w : Unit → EuclideanSpace ℝ (Fin 1) := fun _ => e₀
    let u : Unit → EuclideanSpace ℝ (Fin 1) := fun _ => e₀
    let d : Unit → EuclideanSpace ℝ (Fin 1) := fun _ => (1 / 6 : ℝ) • e₀
    let B := prenormGLUResidual 1 1 LinearMap.id LinearMap.id ({()} : Finset Unit)
      (gatedAct sigmoid) w u d
    bilinearMLP ({()} : Finset Unit) w u d e₀ ≠ 0 ∧
    (∀ a b : EuclideanSpace ℝ (Fin 1), ‖a‖ ≤ Real.sqrt 1 → ‖b‖ ≤ Real.sqrt 1 →
      ‖gluMLP ({()} : Finset Unit) (gatedAct sigmoid) w u d a -
          gluMLP ({()} : Finset Unit) (gatedAct sigmoid) w u d b‖ ≤ (1 / 2 : ℝ) * ‖a - b‖) ∧
    (∀ x, B x + B (-x) = (1 + ‖x‖ ^ 2 / 1)⁻¹ • bilinearMLP ({()} : Finset Unit) w u d x) ∧
    Function.Bijective B ∧
    (∀ x y, (1 - (1 / 2 : ℝ) / Real.sqrt 1) * ‖x - y‖ ≤ ‖B x - B y‖ ∧
      ‖B x - B y‖ ≤ (1 + (1 / 2 : ℝ) / Real.sqrt 1) * ‖x - y‖) ∧
    (∀ x y, Δ * Real.sqrt (1 : ℝ) / (1 - (1 / 2 : ℝ) / Real.sqrt 1) ^ L < ‖x - y‖ →
      q (B^[L] x) ≠ q (B^[L] y)) := by
  intro e₀ w u d B
  have hinner : ∀ a : EuclideanSpace ℝ (Fin 1), inner ℝ e₀ a = a 0 := fun a => by
    rw [EuclideanSpace.inner_eq_star_dotProduct]; simp [e₀, dotProduct]
  have hnorm : ∀ a : EuclideanSpace ℝ (Fin 1), ‖a‖ = |a 0| := fun a =>
    (sq_eq_sq₀ (norm_nonneg a) (abs_nonneg (a 0))).mp
      (by rw [EuclideanSpace.norm_sq_eq, Fin.sum_univ_one, Real.norm_eq_abs])
  have he₀_norm : ‖e₀‖ = 1 := by rw [hnorm]; simp [e₀]
  have hbil_ne : bilinearMLP ({()} : Finset Unit) w u d e₀ ≠ 0 := fun h0 => by
    have hnorm0 := congrArg norm (by simpa [bilinearMLP, bilinearUnit, w, u, d, he₀_norm] using h0)
    rw [he₀_norm, norm_zero] at hnorm0; norm_num at hnorm0
  let f : ℝ → ℝ := fun t => t ^ 2 * sigmoid t
  have hf_lip : ∀ x y : ℝ, |x| ≤ 1 → |y| ≤ 1 → |f x - f y| ≤ 3 * |x - y| := fun x y hx hy => by
    have hderiv : ∀ t ∈ Set.Icc (-1 : ℝ) 1,
        HasDerivWithinAt f (2 * t * sigmoid t + t ^ 2 * (sigmoid t * (1 - sigmoid t)))
          (Set.Icc (-1 : ℝ) 1) t := fun t _ => by
      have hm := (hasDerivAt_pow 2 t).mul (hasDerivAt_sigmoid t)
      have hder : (↑(2 : ℕ) : ℝ) * t ^ (2 - 1) * sigmoid t + t ^ 2 * (sigmoid t * (1 - sigmoid t)) =
          2 * t * sigmoid t + t ^ 2 * (sigmoid t * (1 - sigmoid t)) := by norm_num
      rw [hder] at hm; exact hm.hasDerivWithinAt
    have hbound : ∀ t ∈ Set.Icc (-1 : ℝ) 1,
        ‖2 * t * sigmoid t + t ^ 2 * (sigmoid t * (1 - sigmoid t))‖ ≤ (3 : ℝ) := fun t ht => by
      rw [Real.norm_eq_abs]
      have ht_abs : |t| ≤ 1 := abs_le.mpr ht
      have hs0 : 0 < sigmoid t := inv_pos.mpr (by positivity)
      have hs1 : sigmoid t < 1 := inv_lt_one_of_one_lt₀ (by linarith [Real.exp_pos (-t)])
      have hss0 : 0 ≤ sigmoid t * (1 - sigmoid t) := mul_nonneg hs0.le (by linarith)
      have hss_le : sigmoid t * (1 - sigmoid t) ≤ 1 / 4 := by nlinarith [sq_nonneg (sigmoid t - 1 / 2)]
      have ht_sq : t ^ 2 ≤ 1 := by rw [← sq_abs t]; nlinarith [abs_nonneg t]
      calc |2 * t * sigmoid t + t ^ 2 * (sigmoid t * (1 - sigmoid t))|
          ≤ |2 * t * sigmoid t| + |t ^ 2 * (sigmoid t * (1 - sigmoid t))| := abs_add_le _ _
        _ = 2 * |t| * sigmoid t + t ^ 2 * (sigmoid t * (1 - sigmoid t)) := by
            rw [abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2), abs_of_pos hs0,
              abs_mul, abs_of_nonneg (sq_nonneg t), abs_of_nonneg hss0]
        _ ≤ 3 := by nlinarith [abs_nonneg t, sq_nonneg t]
    simpa only [Real.norm_eq_abs] using Convex.norm_image_sub_le_of_norm_hasDerivWithin_le
      hderiv hbound (convex_Icc (-1 : ℝ) 1) (abs_le.mp hy) (abs_le.mp hx)
  have hLip : ∀ a b : EuclideanSpace ℝ (Fin 1), ‖a‖ ≤ Real.sqrt 1 → ‖b‖ ≤ Real.sqrt 1 →
      ‖gluMLP ({()} : Finset Unit) (gatedAct sigmoid) w u d a -
          gluMLP ({()} : Finset Unit) (gatedAct sigmoid) w u d b‖ ≤ (1 / 2 : ℝ) * ‖a - b‖ := by
    intro a b ha hb; rw [Real.sqrt_one, hnorm] at ha hb
    have hglu : ∀ z : EuclideanSpace ℝ (Fin 1),
        gluMLP ({()} : Finset Unit) (gatedAct sigmoid) w u d z = ((1 / 6 : ℝ) * f (z 0)) • e₀ := fun z => by
      simp only [gluMLP, Finset.sum_singleton, gluWrite, gatedAct, w, u, d, hinner, smul_smul, f]
      congr 1; ring
    rw [hglu a, hglu b, ← sub_smul, norm_smul, Real.norm_eq_abs, he₀_norm, mul_one,
      ← mul_sub, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 6), hnorm]
    change (1 / 6 : ℝ) * |f (a 0) - f (b 0)| ≤ (1 / 2 : ℝ) * |a 0 - b 0|
    linarith [hf_lip (a 0) (b 0) ha hb]
  have htriad := prenorm_glu_parity_invertibility_quantized_triad (D := 1) (eps := 1) (M := 1 / 2)
    (Δ := Δ) one_pos one_pos (by norm_num) (by norm_num) hΔ ({()} : Finset Unit)
    unitSumGate_sigmoid w u d hLip hq L
  exact ⟨hbil_ne, hLip, htriad.1, htriad.2.1, htriad.2.2.1,
    by simpa only [Nat.cast_one] using htriad.2.2.2.1⟩

/-- **Depth-2 Pre-LayerNorm Radical-Free Survival, Global Banach Bijectivity & Quantized
Invertibility:** -/
theorem depth2_prenorm_glu_survival_and_quantized_invertibility {J₁ J₂ : Type*} {n : ℕ}
    {D₁ eps₁ M₁ D₂ eps₂ M₂ Δ : ℝ}
    (hD₁ : 0 < D₁) (heps₁ : 0 < eps₁) (hM₁0 : 0 ≤ M₁) (hM₁ : M₁ < Real.sqrt eps₁)
    (hD₂ : 0 < D₂) (heps₂ : 0 < eps₂) (hM₂0 : 0 ≤ M₂) (hM₂ : M₂ < Real.sqrt eps₂)
    (hΔ : 0 ≤ Δ)
    (h : EuclideanSpace ℝ (Fin n)) (hh : ‖h‖ = 1)
    (s₁ : Finset J₁) (s₂ : Finset J₂)
    {ψ₁ ψ₂ : ℝ → ℝ} (hψ₁ : UnitSumGate ψ₁) (hψ₂ : UnitSumGate ψ₂)
    (w₁ u₁ d₁ : J₁ → EuclideanSpace ℝ (Fin n))
    (w₂ u₂ d₂ : J₂ → EuclideanSpace ℝ (Fin n))
    (hLip₁ : ∀ a b, ‖a‖ ≤ Real.sqrt D₁ → ‖b‖ ≤ Real.sqrt D₁ →
      ‖gluMLP s₁ (gatedAct ψ₁) w₁ u₁ d₁ a - gluMLP s₁ (gatedAct ψ₁) w₁ u₁ d₁ b‖ ≤
        M₁ * ‖a - b‖)
    (hLip₂ : ∀ a b, ‖a‖ ≤ Real.sqrt D₂ → ‖b‖ ≤ Real.sqrt D₂ →
      ‖gluMLP s₂ (gatedAct ψ₂) w₂ u₂ d₂ a - gluMLP s₂ (gatedAct ψ₂) w₂ u₂ d₂ b‖ ≤
        M₂ * ‖a - b‖)
    {q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)} (hq : IsCoordQuantizer Δ q) :
    let B₁ := prenormGLUResidual D₁ eps₁ LinearMap.id LinearMap.id s₁ (gatedAct ψ₁) w₁ u₁ d₁
    let B₂ := prenormGLUResidual D₂ eps₂ (centerProj h) LinearMap.id s₂ (gatedAct ψ₂) w₂ u₂ d₂
    let L₁ := M₁ / Real.sqrt eps₁
    let L₂ := M₂ / Real.sqrt eps₂
    (∀ x, centerProj h (bilinearMLP s₁ w₁ u₁ d₁ x) = 0 →
      B₂ (B₁ x) + B₂ (B₁ (-x)) =
        (eps₁ + ‖x‖ ^ 2 / D₁)⁻¹ • bilinearMLP s₁ w₁ u₁ d₁ x +
          (eps₂ + ‖centerProj h (oddPart B₁ x)‖ ^ 2 / D₂)⁻¹ •
            bilinearMLP s₂ w₂ u₂ d₂ (centerProj h (oddPart B₁ x))) ∧
    Function.Bijective (B₂ ∘ B₁) ∧
    (∀ x y, (1 - L₁) * (1 - L₂) * ‖x - y‖ ≤ ‖B₂ (B₁ x) - B₂ (B₁ y)‖ ∧
      ‖B₂ (B₁ x) - B₂ (B₁ y)‖ ≤ (1 + L₁) * (1 + L₂) * ‖x - y‖) ∧
    (∀ x y, Δ * Real.sqrt (n : ℝ) / ((1 - L₁) * (1 - L₂)) < ‖x - y‖ →
      q (B₂ (B₁ x)) ≠ q (B₂ (B₁ y))) := by
  intro B₁ B₂ L₁ L₂
  let f₁ : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n) :=
    fun x => gluMLP s₁ (gatedAct ψ₁) w₁ u₁ d₁ (normVec D₁ eps₁ x)
  let f₂ : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n) :=
    fun x => gluMLP s₂ (gatedAct ψ₂) w₂ u₂ d₂ (prenormVec D₂ eps₂ (centerProj h) LinearMap.id x)
  let blocks : List ((EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)) × ℝ) :=
    [(f₁, L₁), (f₂, L₂)]
  have hblocks : ∀ p ∈ blocks, 0 ≤ p.2 ∧ p.2 < 1 ∧
      ∀ a b : EuclideanSpace ℝ (Fin n), ‖p.1 a - p.1 b‖ ≤ p.2 * ‖a - b‖ := by
    intro p hp; simp only [blocks, List.mem_cons, List.not_mem_nil, or_false] at hp
    rcases hp with rfl | rfl
    · exact ⟨div_nonneg hM₁0 (Real.sqrt_nonneg _), (div_lt_one (Real.sqrt_pos.mpr heps₁)).mpr hM₁,
        prenorm_sublayer_global_lipschitz_of_ball_lip hD₁ heps₁ hM₁0 hLip₁⟩
    · exact ⟨div_nonneg hM₂0 (Real.sqrt_nonneg _), (div_lt_one (Real.sqrt_pos.mpr heps₂)).mpr hM₂,
        preLayerNorm_sublayer_global_lipschitz_of_ball_lip hD₂ heps₂ hM₂0 h hh hLip₂⟩
  have hblocks_le : ∀ p ∈ blocks, 0 ≤ p.2 ∧ p.2 ≤ 1 ∧
      ∀ a b : EuclideanSpace ℝ (Fin n), ‖p.1 a - p.1 b‖ ≤ p.2 * ‖a - b‖ :=
    fun p hp => ⟨(hblocks p hp).1, (hblocks p hp).2.1.le, (hblocks p hp).2.2⟩
  have heval : ∀ x, evalResStack (blocks.map Prod.fst) x = B₂ (B₁ x) := fun _ => rfl
  have hprodLo : prodLower (blocks.map Prod.snd) = (1 - L₁) * (1 - L₂) := by simp [blocks, prodLower]
  have hprodHi : prodUpper (blocks.map Prod.snd) = (1 + L₁) * (1 + L₂) := by simp [blocks, prodUpper]
  refine ⟨fun x hzero => depth2_two_glu_blocks_radical_free hD₁ heps₁.le hD₂ heps₂.le
      LinearMap.id LinearMap.id (centerProj h) LinearMap.id s₁ s₂ hψ₁ hψ₂ w₁ u₁ d₁ w₂ u₂ d₂ x hzero,
    evalResStack_heterogeneous_bijective blocks hblocks,
    fun x y => by simpa only [heval, hprodLo, hprodHi] using
      evalResStack_heterogeneous_bilipschitz blocks hblocks_le x y,
    fun x y hsep => by simpa only [heval] using
      quantized_resStack_zero_collision hΔ blocks hblocks hq (by simpa only [hprodLo] using hsep)⟩

/-- **Full Transformer Block Gauge + Multi-Head RoPE/Sheaf Survival + Quantized Invertibility
Triad:**
simultaneously certifies finite discrete block-gauge order `2^d · h! · d_ff! · E!`, multi-head
distinct-frequency RoPE DoF collapse to `h * 2m`, cellular-sheaf `H¹` obstruction survival when
`K.card * d_v < dim H¹(F)`, global Banach bijectivity, and depth-`L` quantized zero-collision. -/
theorem full_block_descent_sheaf_invertibility_triad
    {d h m d_v d_ff E : ℕ}
    (ω : Fin h → Fin m → ℝ)
    (hsin : ∀ a p, Real.sin (ω a p) ≠ 0)
    (hcos : ∀ a p q, p ≠ q → Real.cos (ω a p) ≠ Real.cos (ω a q))
    {V_s E_s : Type*} [Fintype V_s] [Fintype E_s] {Gr : DirGraph V_s E_s}
    (F : CellularSheaf Gr)
    (resSrc' : ∀ e : E_s, (Fin (F.vDim (Gr.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (resTgt' : ∀ e : E_s, (Fin (F.vDim (Gr.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (K_heads : Finset (Fin h))
    (O_h : Fin h → ((Fin d_v → ℝ) →ₗ[ℝ] SheafC1 F))
    (W_h : Fin h → (SheafC0 F →ₗ[ℝ] (Fin d_v → ℝ)))
    (hΔ : sheafδ0 (editedSheaf F resSrc' resTgt') - sheafδ0 F = ∑ a ∈ K_heads, (O_h a).comp (W_h a))
    (hlt : K_heads.card * d_v < Module.finrank ℝ (SheafH1 F))
    {L_res Δ : ℝ} (hΔ0 : 0 ≤ Δ) (hL0 : 0 ≤ L_res) (hL1 : L_res < 1)
    {f_res q : EuclideanSpace ℝ (Fin d) → EuclideanSpace ℝ (Fin d)}
    (hLip : ∀ a b, ‖f_res a - f_res b‖ ≤ L_res * ‖a - b‖)
    (hq : IsCoordQuantizer Δ q) (depth : ℕ) :
    Fintype.card (BlockDiscreteGauge d h d_ff E) =
      2 ^ d * Nat.factorial h * Nat.factorial d_ff * Nat.factorial E ∧
    Module.finrank ℝ (∀ a : Fin h, ropeCommutant (ω a)) = h * (2 * m) ∧
    0 < Module.finrank ℝ (SheafH1 (editedSheaf F resSrc' resTgt')) ∧
    Function.Bijective (resBlock f_res) ∧
    (∀ x y, Δ * Real.sqrt (d : ℝ) / (1 - L_res) ^ depth < ‖x - y‖ →
      q ((resBlock f_res)^[depth] x) ≠ q ((resBlock f_res)^[depth] y)) :=
  ⟨card_blockDiscreteGauge d h d_ff E,
    (multiHead_ropeCommutant_finrank_collapse h m ω hsin hcos).2,
    (multiHead_sheaf_obstruction_survives F resSrc' resTgt' K_heads O_h W_h hΔ hlt).1,
    resBlock_bijective_of_complete hL0 hL1 hLip,
    fun _ _ hsep => quantized_resBlock_iterate_zero_collision depth hΔ0 hL0 hL1 hLip hq hsep⟩

end PreNormParityDescentInvertibility

end StandaloneProofs.OptimizationAndLearningTheory.NeuralNoetherConservationAndAMGMTrainingDrift
