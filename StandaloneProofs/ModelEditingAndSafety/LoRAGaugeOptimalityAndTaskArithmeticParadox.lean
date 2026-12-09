import Mathlib

/-!
# LoRA `GL(r)` Gauge Optimality, Rectangular Aspect-Ratio Overhead, Merged-Circuit Firewalls & Task-Arithmetic Curvature Paradox

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
unifying seven algebraic results on low-rank adaptation (LoRA), bilinear/gated-MLP merged-circuit
invariance, task-arithmetic curvature, and cross-adapter safety firewalls:

1. **Section 1 — Shared Primitives (`siluReal`, `vecDot`, `UnitSumGate`, Symmetric Bilinear Interaction Matrix, `gaugeEditCost`, `gramImbalance` & Rayleigh Spectral Gap):**
   - Exact matrix Frobenius Gram identity `coupling_fro`, symmetric bilinear interaction matrix
     `symBilinearMatrix`, antipodal even-part collapse `dotProduct_gluMatrix_even_eq_symBilinearMatrix`,
     and quantitative Rayleigh spectral-gap lower bound `simple_top_eigenvalue_rayleigh_gap`.
2. **Section 2 — LoRA Frobenius Geometry, `GL(r)` Gauge Invariance & Balanced-Gram Optimality (`iff`):**
   - `frobSq_mul_eq_gram_trace`, `lora_gl_gauge_invariant`, `loraCost_orthogonal_invariant`.
   - `balanced_gram_surplus_identity`, `balanced_gram_global_min`, `balanced_gram_eq_iff`,
     `balanced_gram_unique_orthogonal_of_fullColRank`, and the full necessary-and-sufficient
     characterization `lora_optimal_iff_balanced_gram` (`Bᵀ B = A Aᵀ ↔ global min`).
3. **Section 3 — Variational Nuclear-Norm Floor, Rank-1 Bridge & Unbounded `GL(r)` Orbit Amplification:**
   - `frobenius_sum_sub_two_trace_identity`, `lora_nuclear_norm_variational_bound`,
     `lora_nuclear_norm_attained`, `lora_rank1_matches_balanced_gauge`, `lora_orbit_unbounded`,
     and `lora_orbit_ratio_surjective`.
4. **Section 4 — Full-Column-Rank Zero-Leakage Reduction & Rank-`r` Gluing Obstruction Cap:**
   - `lora_zero_leakage_iff_A_zero_leakage`, `lora_left_nullspace_iff`,
     `lora_zero_leakage_gauge_invariant`, `lora_rank_r_H1_change_le`, `lora_rank_r_H0_change_le`,
     `lora_rank_r_obstruction_survives`, and `lora_matrix_cokernel_cap`.
5. **Section 5 — Rectangular Aspect-Ratio Noise Overhead & Weight-Decay Interpolation:**
   - `aspectOverhead`, `aspectOverhead_four` (`+25%` on `4 : 1` FFN layers),
     `ratio_equilibrium_rescale_and_excess`, `rectangular_equilibrium_exact_nuclear_excess`,
     `ffn_4to1_exact_quarter_overhead`, `rectangular_excess_pos_iff_ne`,
     `stationary_imbalance_drift_zero_iff`, `weight_decay_strictly_reduces_penalty`,
     `stationaryRatio_tendsto_aspect_as_lam_zero`, `stationaryRatio_tendsto_one_as_noise_zero`,
     and rank-1 `swiglu_rank1_rectangular_overhead`.
6. **Section 6 — LoRA Merged-Circuit Firewalls, Orthogonal Adapter Composition & Spectral-Gap Persistence:**
   - `loraMerged_mulVec_eq_add`, `loraMerged_preserves_kerA`, `loraDelta_orth_readout_zero`,
     `symBilinearMatrix_loraWd_shift`, `symBilinearMatrix_loraWd_firewall`,
     `symBilinearMatrix_lora_multiAdapter_Wd_superposition`, `symBilinearMatrix_add_Wg_Wu`,
     `symBilinearMatrix_loraWu_kerA_invariant`, `symBilinearMatrix_loraWg_kerA_invariant`.
   - `sequential_lora_zero_cross_interference`, `orthogonal_adapter_pythagorean_output_norm`,
     `orthogonal_adapter_bilinear_disentanglement`, `orthogonal_adapter_frob_pythagorean_of_B`,
     `orthogonal_adapter_frob_pythagorean_of_A`.
   - `lora_spectral_gap_eigenvector_stability`, `lora_spectral_gap_persistence_half_gap`,
     `lora_firewall_zero_eigenvector_drift`, and `lora_perturbed_top_eigenvalue_gap_persists`.
7. **Section 7 — `SwiGLU` Task-Arithmetic `λ = -1` Negation Paradox, Slot-Compiled Algebra & Cross-Adapter Jailbreak Firewall:**
   - `swiglu_task_arithmetic_negation_paradox`, `multi_task_bilinear_cross_interference_exact`,
     and `slot_compiled_task_algebra_exact_all_real_lambda`.
   - `frobenius_orthogonal_adapters_jailbreak_witness`, `two_adapter_swiglu_cross_interference_exact`,
     and `swiglu_alphaedit_safety_firewall_exact_invariance`.

## Prior Art & Attribution
- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Verified Literature Citations:**
  - **Edward J. Hu, Yelong Shen, Phillip Wallis, Zeyuan Allen-Zhu, Yuanzhi Li, Shean Wang, Lu Wang & Weizhu Chen**, "LoRA: Low-Rank Adaptation of Large Language Models," *ICLR 2022* (rank-$r$ factorization $\Delta W = \gamma B A$).
  - **Nathan Srebro, Jason D. M. Rennie & Tommi S. Jaakkola**, "Maximum-Margin Matrix Factorization," *NeurIPS 2004* (variational characterization of nuclear norm $\|\Delta W\|_* = \min_{BA = \Delta W} \frac{1}{2}(\|B\|_F^2 + \|A\|_F^2)$).
  - **Xiao Wang, Tianze Chen, Qiming Ge, Han Xia, Rong Bao, Rui Zheng, Qi Zhang, Tao Gui & Xuanjing Huang**, "Orthogonal Subspace Learning for Language Model Continual Learning," *EMNLP 2023 Findings* (O-LoRA orthogonal subspace adaptation).
  - **Liu Ziyin, Mingze Wang, Hongchao Li & Lei Wu**, "Parameter Symmetry and Noise Equilibrium of Stochastic Gradient Descent," *NeurIPS 2024* (rectangular isotropic-noise equilibrium $n B^\top B = m A A^\top$, Theorem 4.1).
  - **Michael T. Pearce, Thomas Dooms, Alice Rigg, Jose M. Oramas & Lee Sharkey**, "Bilinear MLPs enable weight-based mechanistic interpretability," *ICLR 2025* (weight-based spectral analysis of bilinear MLPs via symmetric interaction matrices $H_v$).
  - **Nora Belrose, David Schneider-Joseph, Shauli Ravfogel, Ryan Cotterell, Edward Raff & Stella Biderman**, "LEACE: Perfect Linear Concept Erasure in Closed Form," *NeurIPS 2023*.
  - **Gabriel Ilharco, Marco Tulio Ribeiro, Mitchell Wortsman, Suchin Gururangan, Ludwig Schmidt, Hannaneh Hajishirzi & Ali Farhadi**, "Editing Models with Task Arithmetic," *ICLR 2023* (linear task-vector addition and $\lambda = -1$ task negation).
  - **Prateek Yadav, Derek Tam, Leshem Choshen, Colin Raffel & Mohit Bansal**, "TIES-Merging: Resolving Interference When Merging Models," *NeurIPS 2023*; and **Le Yu, Bowen Yu, Haiyang Yu, Fei Huang & Yongbin Li**, "Language Models are Super Mario: Absorbing Abilities from Homologous Models as a Free Lunch," *ICML 2024* (DARE).
- **Exact Contribution Beyond Literature:**
  - Proves the exact closed-form Frobenius / nuclear-norm excess paid at Ziyin et al.'s rectangular isotropic-noise equilibrium $n B^\top B = m A A^\top$:
    `\|B\|_F^2 + \|A\|_F^2 - 2\|\Delta W\|_* = \frac{(\sqrt{m} - \sqrt{n})^2}{\sqrt{mn}}\|\Delta W\|_*`,
    strictly positive iff $m \neq n$, evaluating to an exact $+25\%$ overhead (`aspectOverhead_four`) on every $4:1$ Transformer FFN ($m = 4n$), plus the exact $(\lambda, \eta, \sigma^2, m, n)$ stationary balance interpolation under weight decay.
  - Proves the **Frobenius-orthogonal cross-adapter jailbreak** (`frobenius_orthogonal_adapters_jailbreak_witness`): two 2-neuron `SwiGLU` adapters $\Delta_S$ and $\Delta_C$ that are strictly Frobenius-orthogonal on all three weight matrices $(W_g, W_u, W_d)$, with $\Delta_C$ alone giving $0$ output and $\Delta_S$ alone giving strictly positive refusal margin, flip the combined refusal margin strictly nonpositive via cross-channel gate silencing.
  - Proves the **Task-Arithmetic $\lambda = -1$ quadratic doubling & sign-inversion paradox** (`swiglu_task_arithmetic_negation_paradox`): on the bilinear interaction $Q(\lambda)$, linear negation $\lambda = -1$ misses $+2 w_d (\Delta w_g x)(\Delta w_u x)$; on the exact nonlinear gate $f(\lambda) = \mathrm{silu}(2\lambda)\cdot \lambda$, $f(0) = 0$ and $f(1) > 0$, yet negating the task vector ($\lambda = -1$) still gives $f(-1) > 0$. Scaling only linear readout columns $W_d$ on disjoint slots restores exact linearity for all $\lambda \in \mathbb{R}^E$ (`slot_compiled_task_algebra_exact_all_real_lambda`).

## Scope & Non-Claims
- `rectangular_equilibrium_exact_nuclear_excess` takes the stationary ratio condition $n B^\top B = m A A^\top$ as an algebraic hypothesis (citing Ziyin et al. 2024 for the SGD stochastic-dynamics derivation).
- Disjoint-slot compilation (`slot_compiled_task_algebra_exact_all_real_lambda`) and `swiglu_alphaedit_safety_firewall_exact_invariance` eliminate cross-task interference **within the grafted layer**; upstream residual shifts still require null-space projection into $\ker(W_g|_{S_{\text{safe}}}) \cap \ker(W_u|_{S_{\text{safe}}})$, and any base-model drift from vacating tail slots must be bounded separately.
-/

set_option autoImplicit false

namespace StandaloneProofs.ModelEditingAndSafety.LoRAGaugeOptimalityAndTaskArithmeticParadox

open scoped BigOperators Matrix
open Finset Filter Matrix Topology

/-! ## Section 1: Shared Primitives -/

section SharedPrimitives

/-- Exact real `silu` activation `z / (1 + exp(-z))`. -/
noncomputable def siluReal (z : ℝ) : ℝ :=
  z / (1 + Real.exp (-z))

/-- Standard dot product `∑_j u_j v_j` on `Fin n → ℝ`. -/
def vecDot {n : ℕ} (u v : Fin n → ℝ) : ℝ :=
  ∑ j : Fin n, u j * v j

/-- Unit-sum gate predicate `∀ z, ψ z + ψ (-z) = 1` (covering sigmoid, Gaussian CDF, step). -/
def UnitSumGate (ψ : ℝ → ℝ) : Prop :=
  ∀ z : ℝ, ψ z + ψ (-z) = 1

/-- Gated activation `z ↦ z * ψ z`. -/
def gatedAct (ψ : ℝ → ℝ) (z : ℝ) : ℝ :=
  z * ψ z

/-- Bias-free matrix GLU block `x ↦ W_d ((W_g x) ⊙ ψ(W_g x) ⊙ (W_u x))`. -/
def gluMatrix {m n p : ℕ} (ψ : ℝ → ℝ) (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) : Fin p → ℝ :=
  Wd.mulVec fun i => gatedAct ψ (Wg.mulVec x i) * Wu.mulVec x i

/-- Bias-free matrix bilinear block `x ↦ W_d ((W_g x) ⊙ (W_u x))`. -/
def bilinearMatrix {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) : Fin p → ℝ :=
  Wd.mulVec (Wg.mulVec x * Wu.mulVec x)

/-- Matrix-form even-bilinear collapse: `GLU(x) + GLU(-x) = W_d ((W_g x) ⊙ (W_u x))`. -/
theorem gluMatrix_even_eq_bilinear {m n p : ℕ} {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) :
    gluMatrix ψ Wg Wu Wd x + gluMatrix ψ Wg Wu Wd (-x) = bilinearMatrix Wg Wu Wd x := by
  unfold gluMatrix bilinearMatrix
  rw [← Matrix.mulVec_add]
  congr 1; funext i
  simp only [Pi.add_apply, Pi.mul_apply, Matrix.mulVec_neg, Pi.neg_apply, gatedAct]
  linear_combination (Wg.mulVec x i * Wu.mulVec x i) * hψ (Wg.mulVec x i)

/-- Explicit coordinate symmetric bilinear interaction matrix `H_v ∈ ℝ^{n × n}` for weight matrices
`W_g, W_u ∈ ℝ^{m × n}`, `W_d ∈ ℝ^{p × m}`, and readout vector `v ∈ ℝ^p`:
`(H_v)_{ab} = (1/2) ∑_i (vᵀ W_d)_i ((W_g)_{ia} (W_u)_{ib} + (W_u)_{ia} (W_g)_{ib})`. -/
noncomputable def symBilinearMatrix {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ) : Matrix (Fin n) (Fin n) ℝ :=
  Matrix.of fun a b =>
    (1 / 2 : ℝ) * ∑ i : Fin m,
      (∑ r : Fin p, v r * Wd r i) * (Wg i a * Wu i b + Wu i a * Wg i b)

/-- `symBilinearMatrix` is identically symmetric (`H_vᵀ = H_v`). -/
theorem symBilinearMatrix_isSymm {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ) :
    (symBilinearMatrix Wg Wu Wd v).IsSymm := by
  ext a b
  simp only [Matrix.transpose_apply, symBilinearMatrix, Matrix.of_apply]
  exact congrArg _ (Finset.sum_congr rfl fun _ _ => by ring)

/-- Exact coordinate quadratic identity:
`v ⬝ᵥ bilinearMatrix Wg Wu Wd x = x ⬝ᵥ (symBilinearMatrix Wg Wu Wd v) *ᵥ x`. -/
theorem dotProduct_bilinearMatrix_eq_symBilinearMatrix {m n p : ℕ}
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (v : Fin p → ℝ) (x : Fin n → ℝ) :
    dotProduct v (bilinearMatrix Wg Wu Wd x) =
      dotProduct x ((symBilinearMatrix Wg Wu Wd v).mulVec x) := by
  simp only [bilinearMatrix, symBilinearMatrix, dotProduct, Matrix.mulVec, Pi.mul_apply,
    Matrix.of_apply]
  have hlhs :
      ∑ r : Fin p, v r * ∑ i : Fin m, Wd r i *
          ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)) =
        ∑ i : Fin m, (∑ r : Fin p, v r * Wd r i) *
          ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)) := by
    have hpush : ∀ r : Fin p,
        v r * ∑ i : Fin m, Wd r i * ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)) =
          ∑ i : Fin m, v r * (Wd r i * ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b))) :=
      fun _ => Finset.mul_sum ..
    rw [Finset.sum_congr rfl fun r _ => hpush r, Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.sum_congr rfl fun r _ => (mul_assoc (v r) (Wd r i) _).symm, ← Finset.sum_mul]
  have hrhs :
      ∑ a : Fin n, x a * ∑ b : Fin n,
          ((1 / 2 : ℝ) * ∑ i : Fin m,
            (∑ r : Fin p, v r * Wd r i) * (Wg i a * Wu i b + Wu i a * Wg i b)) * x b =
        ∑ i : Fin m, (∑ r : Fin p, v r * Wd r i) *
          ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)) := by
    have hpull :
        ∑ a : Fin n, x a * ∑ b : Fin n,
            ((1 / 2 : ℝ) * ∑ i : Fin m,
              (∑ r : Fin p, v r * Wd r i) * (Wg i a * Wu i b + Wu i a * Wg i b)) * x b =
          ∑ a : Fin n, ∑ b : Fin n, ∑ i : Fin m,
            (1 / 2 : ℝ) * (∑ r : Fin p, v r * Wd r i) *
              ((Wg i a * x a) * (Wu i b * x b) + (Wu i a * x a) * (Wg i b * x b)) := by
      refine Finset.sum_congr rfl fun a _ => ?_
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun b _ => ?_
      rw [Finset.mul_sum, Finset.sum_mul, Finset.mul_sum]
      exact Finset.sum_congr rfl fun _ _ => by ring
    rw [hpull]
    rw [Finset.sum_congr rfl fun _ _ => Finset.sum_comm, Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => ?_
    set c := ∑ r : Fin p, v r * Wd r i
    have hprod : ∀ (f g : Fin n → ℝ),
        (∑ a : Fin n, f a) * (∑ b : Fin n, g b) = ∑ a : Fin n, ∑ b : Fin n, f a * g b :=
      fun f g => by rw [Finset.sum_mul]; exact Finset.sum_congr rfl fun _ _ => Finset.mul_sum _ _ _
    have hfac :
        ∑ a : Fin n, ∑ b : Fin n, (1 / 2 : ℝ) * c *
            ((Wg i a * x a) * (Wu i b * x b) + (Wu i a * x a) * (Wg i b * x b)) =
          (1 / 2 : ℝ) * c *
            ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b) +
              (∑ a : Fin n, Wu i a * x a) * (∑ b : Fin n, Wg i b * x b)) := by
      rw [hprod, hprod, ← Finset.sum_add_distrib]
      simp_rw [← Finset.sum_add_distrib, Finset.mul_sum]
    rw [hfac]; ring
  rw [hlhs, hrhs]

/-- Matrix-form antipodal GLU readout equals exact symmetric bilinear quadratic form. -/
theorem dotProduct_gluMatrix_even_eq_symBilinearMatrix {m n p : ℕ} {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (v : Fin p → ℝ) (x : Fin n → ℝ) :
    dotProduct v (gluMatrix ψ Wg Wu Wd x + gluMatrix ψ Wg Wu Wd (-x)) =
      dotProduct x ((symBilinearMatrix Wg Wu Wd v).mulVec x) := by
  rw [gluMatrix_even_eq_bilinear hψ, dotProduct_bilinearMatrix_eq_symBilinearMatrix]

/-- Squared Euclidean edit cost of a coupled `(Δu, Δd)` edit in gauge `α`:
`‖α • Δu‖² + ‖α⁻¹ • Δd‖²`. -/
noncomputable def gaugeEditCost {U D : Type*} [NormedAddCommGroup U] [NormedSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D] (α : ℝ) (Δu : U) (Δd : D) : ℝ :=
  ‖α • Δu‖ ^ 2 + ‖α⁻¹ • Δd‖ ^ 2

theorem gaugeEditCost_eq_sq_sum {U D : Type*} [NormedAddCommGroup U] [NormedSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D] {α : ℝ} (hα : 0 < α) (Δu : U) (Δd : D) :
    gaugeEditCost α Δu Δd = α ^ 2 * ‖Δu‖ ^ 2 + α⁻¹ ^ 2 * ‖Δd‖ ^ 2 := by
  unfold gaugeEditCost
  rw [norm_smul, norm_smul, Real.norm_of_nonneg (le_of_lt hα),
    Real.norm_of_nonneg (le_of_lt (inv_pos.mpr hα))]
  ring

theorem gaugeEditCost_ge_two_mul {U D : Type*} [NormedAddCommGroup U] [NormedSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D] {α : ℝ} (hα : α ≠ 0) (Δu : U) (Δd : D) :
    2 * (‖Δu‖ * ‖Δd‖) ≤ gaugeEditCost α Δu Δd := by
  unfold gaugeEditCost
  have hprod : ‖α • Δu‖ * ‖α⁻¹ • Δd‖ = ‖Δu‖ * ‖Δd‖ := by
    rw [norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs, abs_inv]
    have habs : |α| ≠ 0 := abs_ne_zero.mpr hα
    field_simp [habs]
  nlinarith [sq_nonneg (‖α • Δu‖ - ‖α⁻¹ • Δd‖)]

/-- Gram imbalance tensor `Bᵀ * B - A * Aᵀ` of a matrix factorization `(B, A)`. -/
def gramImbalance {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    Matrix (Fin r) (Fin r) ℝ :=
  Bᵀ * B - A * Aᵀ

/-- Cyclic-trace Gram factorization for the squared Frobenius norm of a product `R * D`. -/
theorem coupling_fro (m1 m2 d : ℕ) (R : Matrix (Fin m2) (Fin d) ℝ) (D : Matrix (Fin d) (Fin m1) ℝ) :
    ((R * D) * (R * D).transpose).trace = ((D * D.transpose) * (R.transpose * R)).trace := by
  rw [Matrix.transpose_mul, Matrix.mul_assoc, Matrix.trace_mul_comm R]
  simp only [Matrix.mul_assoc]

/-- Quantitative spectral-gap Rayleigh identifiability (`λ₁ - λ₂ = δ > 0`):
for any finite-dimensional symmetric operator `H` whose mode `i₀` has spectral gap `δ > 0`,
every unit vector `x` obeys `δ * (1 - ⟨e i₀, x⟩²) ≤ ev i₀ - ⟨x, H x⟩` and
`⟨x, H x⟩ = ev i₀ ↔ x = e i₀ ∨ x = -(e i₀)`. -/
theorem simple_top_eigenvalue_rayleigh_gap
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    {H : E →ₗ[ℝ] E} (hH : H.IsSymmetric) {n : ℕ} (hn : Module.finrank ℝ E = n)
    (i₀ : Fin n) {δ : ℝ} (hδ : 0 < δ)
    (hgap : ∀ i : Fin n, i ≠ i₀ → hH.eigenvalues hn i ≤ hH.eigenvalues hn i₀ - δ)
    {x : E} (hx : ‖x‖ = 1) :
    let e := hH.eigenvectorBasis hn
    δ * (1 - (inner ℝ (e i₀) x) ^ 2) ≤ hH.eigenvalues hn i₀ - inner ℝ x (H x) ∧
      (inner ℝ x (H x) = hH.eigenvalues hn i₀ ↔ x = e i₀ ∨ x = -(e i₀)) := by
  intro e
  have hnorm_sq : ∑ i : Fin n, (inner ℝ (e i) x) ^ 2 = 1 := by
    have h1 : ‖x‖ ^ 2 = ∑ i : Fin n, ‖inner ℝ (e i) x‖ ^ 2 := by simpa using (e.sum_sq_norm_inner_right x).symm
    rw [hx, one_pow] at h1; simpa [Real.norm_eq_abs, sq_abs] using h1.symm
  have hHx : H x = ∑ i : Fin n, (hH.eigenvalues hn i * inner ℝ (e i) x) • e i := by
    conv_lhs => rw [← e.sum_repr' x]
    rw [map_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [map_smul, hH.apply_eigenvectorBasis hn i, smul_smul, mul_comm]; simp [e]
  have hquad : inner ℝ x (H x) = ∑ i : Fin n, hH.eigenvalues hn i * (inner ℝ (e i) x) ^ 2 := by
    rw [hHx, inner_sum]
    refine Finset.sum_congr rfl fun i _ => by rw [real_inner_smul_right, real_inner_comm x (e i)]; ring
  have hdiff_eq : hH.eigenvalues hn i₀ - inner ℝ x (H x) =
      ∑ i : Fin n, (hH.eigenvalues hn i₀ - hH.eigenvalues hn i) * (inner ℝ (e i) x) ^ 2 := by
    rw [hquad]
    conv_lhs => rw [show hH.eigenvalues hn i₀ = ∑ i : Fin n, hH.eigenvalues hn i₀ * (inner ℝ (e i) x) ^ 2 by
      rw [← Finset.mul_sum, hnorm_sq, mul_one]]
    rw [← Finset.sum_sub_distrib]; exact Finset.sum_congr rfl fun _ _ => by ring
  have hrem_eq : 1 - (inner ℝ (e i₀) x) ^ 2 = ∑ i ∈ Finset.univ.erase i₀, (inner ℝ (e i) x) ^ 2 := by
    linarith [Finset.add_sum_erase Finset.univ (fun i : Fin n => (inner ℝ (e i) x) ^ 2) (Finset.mem_univ i₀)]
  have hbound : δ * (1 - (inner ℝ (e i₀) x) ^ 2) ≤ hH.eigenvalues hn i₀ - inner ℝ x (H x) := by
    rw [hdiff_eq, hrem_eq, Finset.mul_sum, ← Finset.add_sum_erase Finset.univ _ (Finset.mem_univ i₀),
      sub_self, zero_mul, zero_add]
    exact Finset.sum_le_sum fun i hi =>
      mul_le_mul_of_nonneg_right (by linarith [hgap i (Finset.ne_of_mem_erase hi)]) (sq_nonneg _)
  refine ⟨hbound, ⟨fun heq => ?_, ?_⟩⟩
  · have hterm_nn : 0 ≤ ∑ i ∈ Finset.univ.erase i₀, (inner ℝ (e i) x) ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
    have hsq1 : (inner ℝ (e i₀) x) ^ 2 = 1 := le_antisymm (by linarith) (by nlinarith)
    have hproj0 : ‖x - inner ℝ (e i₀) x • e i₀‖ ^ 2 = 0 := by
      rw [norm_sub_sq_real, hx, norm_smul, Real.norm_eq_abs, e.orthonormal.1 i₀, mul_one, sq_abs,
        real_inner_smul_right, real_inner_comm (e i₀) x]; nlinarith [hsq1]
    have hx_eq : x = inner ℝ (e i₀) x • e i₀ := sub_eq_zero.mp (norm_eq_zero.mp (sq_eq_zero_iff.mp hproj0))
    rcases sq_eq_one_iff.mp hsq1 with h1 | hm1
    · exact Or.inl (by rw [hx_eq, h1, one_smul])
    · exact Or.inr (by rw [hx_eq, hm1, neg_one_smul])
  · rintro (rfl | rfl)
    · rw [hH.apply_eigenvectorBasis hn i₀, real_inner_smul_right, real_inner_self_eq_norm_sq,
        e.orthonormal.1 i₀]; simp
    · rw [map_neg, inner_neg_left, inner_neg_right, neg_neg, hH.apply_eigenvectorBasis hn i₀,
        real_inner_smul_right, real_inner_self_eq_norm_sq, e.orthonormal.1 i₀]; simp

end SharedPrimitives

/-! ## Section 2: LoRA Frobenius Geometry, `GL(r)` Gauge Invariance & Balanced-Gram Optimality -/

section FrobeniusAndBalancedGram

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

theorem frobSq_pos_of_ne_zero {p q : ℕ} {M : Matrix (Fin p) (Fin q) ℝ} (hne : M ≠ 0) :
    0 < frobSq M :=
  lt_of_le_of_ne (frobSq_nonneg M) (Ne.symm (mt (frobSq_eq_zero_iff M).mp hne))

theorem frobSq_transpose {p q : ℕ} (M : Matrix (Fin p) (Fin q) ℝ) :
    frobSq M.transpose = frobSq M := by
  unfold frobSq; rw [Finset.sum_comm]; rfl

theorem frobSq_smul {p q : ℕ} (c : ℝ) (M : Matrix (Fin p) (Fin q) ℝ) :
    frobSq (c • M) = c ^ 2 * frobSq M := by
  unfold frobSq; simp only [Matrix.smul_apply, smul_eq_mul, mul_pow, ← Finset.mul_sum]

theorem frobSq_eq_trace_mul_transpose {p q : ℕ} (M : Matrix (Fin p) (Fin q) ℝ) :
    frobSq M = (M * M.transpose).trace := by
  unfold frobSq
  simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, Matrix.transpose_apply]
  exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring

theorem frobSq_eq_trace_transpose_mul {p q : ℕ} (M : Matrix (Fin p) (Fin q) ℝ) :
    frobSq M = (M.transpose * M).trace := by
  rw [frobSq_eq_trace_mul_transpose, Matrix.trace_mul_comm]

/-- The squared Frobenius norm of `B * A` depends exclusively on the two `r × r`
Gram matrices `G_A = A Aᵀ` and `G_B = Bᵀ B`: `‖B A‖_F² = tr((A Aᵀ)(Bᵀ B))`. -/
theorem frobSq_mul_eq_gram_trace {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    frobSq (B * A) = ((A * A.transpose) * (B.transpose * B)).trace := by
  rw [frobSq_eq_trace_mul_transpose]; exact coupling_fro n m r B A

/-- **`GL(r)` LoRA Gauge Invariance:**
for every invertible `r × r` matrix `G ∈ GL(r, ℝ)`, `(B * G) * (G⁻¹ * A) = B * A`. -/
theorem lora_gl_gauge_invariant {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (G : (Matrix (Fin r) (Fin r) ℝ)ˣ) :
    (B * G.val) * (G.inv * A) = B * A := by
  calc (B * G.val) * (G.inv * A) = B * ((G.val * G.inv) * A) := by simp only [Matrix.mul_assoc]
    _ = B * A := by rw [G.val_inv, Matrix.one_mul]

/-- Orthogonal right multiplication preserves Frobenius norm: `Q * Qᵀ = 1 → ‖B Q‖_F² = ‖B‖_F²`. -/
theorem frobSq_mul_orthogonal {m r : ℕ} (B : Matrix (Fin m) (Fin r) ℝ)
    (Q : Matrix (Fin r) (Fin r) ℝ) (hQ : Q * Q.transpose = 1) :
    frobSq (B * Q) = frobSq B := by
  rw [frobSq_eq_trace_mul_transpose, frobSq_eq_trace_mul_transpose, Matrix.transpose_mul]
  calc ((B * Q) * (Q.transpose * B.transpose)).trace
      = (B * (Q * Q.transpose) * B.transpose).trace := by simp only [Matrix.mul_assoc]
    _ = (B * B.transpose).trace := by rw [hQ, Matrix.mul_one]

/-- Orthogonal left multiplication preserves Frobenius norm: `Qᵀ * Q = 1 → ‖Q A‖_F² = ‖A‖_F²`. -/
theorem frobSq_orthogonal_mul {r n : ℕ} (Q : Matrix (Fin r) (Fin r) ℝ)
    (A : Matrix (Fin r) (Fin n) ℝ) (hQ : Q.transpose * Q = 1) :
    frobSq (Q * A) = frobSq A := by
  rw [← frobSq_transpose (Q * A), Matrix.transpose_mul, frobSq_mul_orthogonal, frobSq_transpose]
  simpa [Matrix.transpose_transpose] using hQ

/-- Exact `O(r)` invariance of `loraCost`. -/
theorem loraCost_orthogonal_invariant {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (Q : Matrix (Fin r) (Fin r) ℝ) (hQ : Q * Q.transpose = 1) :
    loraCost (B * Q) (Q.transpose * A) = loraCost B A := by
  unfold loraCost
  rw [frobSq_mul_orthogonal B Q hQ, frobSq_orthogonal_mul Q.transpose A (by simpa using hQ)]

private theorem frobSq_mul_right_trace {m r : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (M : Matrix (Fin r) (Fin r) ℝ) :
    frobSq (B * M) = ((B.transpose * B) * (M * M.transpose)).trace := by
  rw [frobSq_eq_trace_transpose_mul, Matrix.transpose_mul, Matrix.mul_assoc,
    Matrix.trace_mul_comm M.transpose]
  simp only [Matrix.mul_assoc]

/-- **Exact Balanced-Gram Surplus Identity (for all `G ∈ GL(r, ℝ)`):**
whenever `Bᵀ * B = A * Aᵀ`, every invertible gauge `G ∈ GL(r, ℝ)` satisfies
`loraCost (B * G) (G⁻¹ * A) = loraCost B A + frobSq (B * (G - (G⁻¹)ᵀ))`. -/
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

/-- **Global Optimality of Balanced Gram (`Bᵀ B = A Aᵀ`):**
every balanced LoRA factorization globally minimizes `‖B G‖_F² + ‖G⁻¹ A‖_F²` over all `G ∈ GL(r, ℝ)`. -/
theorem balanced_gram_global_min {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (hbal : B.transpose * B = A * A.transpose)
    (G : (Matrix (Fin r) (Fin r) ℝ)ˣ) :
    loraCost B A ≤ loraCost (B * G.val) (G.inv * A) := by
  rw [balanced_gram_surplus_identity B A hbal G]
  linarith [frobSq_nonneg (B * (G.val - G.inv.transpose))]

/-- Under `Bᵀ B = A Aᵀ`, `G ∈ GL(r, ℝ)` attains the minimum `loraCost` iff `B * (G - (G⁻¹)ᵀ) = 0`. -/
theorem balanced_gram_eq_iff {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (hbal : B.transpose * B = A * A.transpose)
    (G : (Matrix (Fin r) (Fin r) ℝ)ˣ) :
    loraCost (B * G.val) (G.inv * A) = loraCost B A ↔ B * (G.val - G.inv.transpose) = 0 := by
  rw [balanced_gram_surplus_identity B A hbal G, add_eq_left, frobSq_eq_zero_iff]

/-- **Strict Uniqueness Up to Orthogonal Group `O(r)`:**
when `B` has full column rank and `Bᵀ B = A Aᵀ`, a gauge `G ∈ GL(r, ℝ)` attains the global
minimum `loraCost` if and only if `G` is orthogonal (`G * Gᵀ = 1`). -/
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

/-- Elementary off-diagonal shear unit `I + t E_{ij}` with exact inverse `I - t E_{ij}` (`i ≠ j`). -/
def shearUnit {r : ℕ} {i j : Fin r} (hij : i ≠ j) (t : ℝ) :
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

/-- Single-coordinate diagonal scaling unit `diag(1, …, c, …, 1)` (`c ≠ 0`). -/
noncomputable def diagScaleUnit {r : ℕ} (i : Fin r) (c : ℝ) (hc : c ≠ 0) :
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

/-- **Full `iff` Characterization of LoRA Frobenius Optimality (`lora_optimal_iff_balanced_gram`):**
a LoRA factorization `(B, A)` globally minimizes `‖B G‖_F² + ‖G⁻¹ A‖_F²` over all `G ∈ GL(r, ℝ)`
if and only if its two Gram matrices are balanced (`Bᵀ * B = A * Aᵀ`). -/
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

end FrobeniusAndBalancedGram

/-! ## Section 3: Variational Nuclear-Norm Floor, Rank-1 Bridge & Unbounded `GL(r)` Orbit -/

section NuclearNormAndOrbit

/-- Projection contraction identity: if `Uᵀ U = 1`, then `‖B‖_F² = ‖Uᵀ B‖_F² + ‖B - U (Uᵀ B)‖_F²`. -/
theorem frobSq_eq_proj_add_perp {m r k : ℕ}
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

/-- **Elementary Variational Nuclear-Norm Identity:**
for any factorization `(B, A)` and any semi-orthogonal pair `Uᵀ U = 1`, `Vᵀ V = 1`:
`‖B‖_F² + ‖A‖_F² - 2 tr(Uᵀ (B * A) V) = ‖Uᵀ B - Vᵀ Aᵀ‖_F² + ‖B - U (Uᵀ B)‖_F² + ‖Aᵀ - V (Vᵀ Aᵀ)‖_F²`. -/
theorem frobenius_sum_sub_two_trace_identity {m r n k : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (U : Matrix (Fin m) (Fin k) ℝ) (V : Matrix (Fin n) (Fin k) ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1) :
    loraCost B A - 2 * (U.transpose * (B * A) * V).trace =
      frobSq (U.transpose * B - V.transpose * A.transpose) +
        frobSq (B - U * (U.transpose * B)) +
        frobSq (A.transpose - V * (V.transpose * A.transpose)) := by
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
  unfold loraCost; linarith

/-- **Variational Nuclear-Norm Lower Bound:**
`2 * tr(Uᵀ (B * A) V) ≤ ‖B‖_F² + ‖A‖_F²` for all semi-orthogonal `U, V`. -/
theorem lora_nuclear_norm_variational_bound {m r n k : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (U : Matrix (Fin m) (Fin k) ℝ) (V : Matrix (Fin n) (Fin k) ℝ)
    (hU : U.transpose * U = 1) (hV : V.transpose * V = 1) :
    2 * (U.transpose * (B * A) * V).trace ≤ loraCost B A := by
  have hid := frobenius_sum_sub_two_trace_identity B A U V hU hV
  linarith [frobSq_nonneg (U.transpose * B - V.transpose * A.transpose),
    frobSq_nonneg (B - U * (U.transpose * B)),
    frobSq_nonneg (A.transpose - V * (V.transpose * A.transpose))]

/-- **Exact Nuclear-Norm Attainment by Balanced SVD Factorization:**
setting `B = U * diag(√σ)` and `A = diag(√σ) * Vᵀ` yields `B * A = U diag(σ) Vᵀ`,
balanced Grams `Bᵀ * B = diag(σ) = A * Aᵀ`, and `loraCost B A = 2 * ∑ i, σ i`. -/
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

/-- Rank-1 bridge matching `loraCost` to `gaugeEditCost α u d ≥ 2 ‖u‖ ‖d‖`. -/
theorem lora_rank1_matches_balanced_gauge {m n : ℕ}
    (u : EuclideanSpace ℝ (Fin n)) (d : EuclideanSpace ℝ (Fin m))
    (α : ℝ) (hα : α ≠ 0) :
    let B : Matrix (Fin m) (Fin 1) ℝ := fun i _ => d i
    let A : Matrix (Fin 1) (Fin n) ℝ := fun _ j => u j
    let G : (Matrix (Fin 1) (Fin 1) ℝ)ˣ :=
      { val := fun _ _ => α⁻¹
        inv := fun _ _ => α
        val_inv := by ext i j; fin_cases i; fin_cases j; simp [Matrix.mul_apply, inv_mul_cancel₀ hα]
        inv_val := by ext i j; fin_cases i; fin_cases j; simp [Matrix.mul_apply, mul_inv_cancel₀ hα] }
    loraCost (B * G.val) (G.inv * A) = gaugeEditCost α u d ∧
      2 * (‖u‖ * ‖d‖) ≤ loraCost (B * G.val) (G.inv * A) := by
  intro B A G
  have hnorm_d : ‖α⁻¹ • d‖ ^ 2 = frobSq (B * G.val) := by
    rw [EuclideanSpace.norm_sq_eq]; unfold frobSq
    simp only [Fin.sum_univ_one, B, G, Matrix.mul_apply, PiLp.smul_apply, smul_eq_mul,
      Real.norm_eq_abs, sq_abs]
    exact Finset.sum_congr rfl fun _ _ => by ring
  have hnorm_u : ‖α • u‖ ^ 2 = frobSq (G.inv * A) := by
    rw [EuclideanSpace.norm_sq_eq]; unfold frobSq
    simp only [Fin.sum_univ_one, A, G, Matrix.mul_apply, PiLp.smul_apply, smul_eq_mul,
      Real.norm_eq_abs, sq_abs]
  have heq : loraCost (B * G.val) (G.inv * A) = gaugeEditCost α u d := by
    unfold loraCost gaugeEditCost; rw [← hnorm_d, ← hnorm_u, add_comm]
  exact ⟨heq, heq ▸ gaugeEditCost_ge_two_mul hα u d⟩

/-- Scalar gauge unit `c • I_r ∈ GL(r, ℝ)` (`c ≠ 0`). -/
noncomputable def scalarUnit {r : ℕ} (c : ℝ) (hc : c ≠ 0) : (Matrix (Fin r) (Fin r) ℝ)ˣ where
  val := c • (1 : Matrix (Fin r) (Fin r) ℝ)
  inv := c⁻¹ • (1 : Matrix (Fin r) (Fin r) ℝ)
  val_inv := by rw [Matrix.smul_mul, Matrix.mul_smul, Matrix.one_mul, smul_smul, mul_inv_cancel₀ hc, one_smul]
  inv_val := by rw [Matrix.smul_mul, Matrix.mul_smul, Matrix.one_mul, smul_smul, inv_mul_cancel₀ hc, one_smul]

/-- **Unbounded `GL(r)` Orbit Amplification:**
for any nonzero `B * A ≠ 0` and any threshold `M`, there exists `G ∈ GL(r, ℝ)` preserving `B * A`
while pushing `loraCost (B * G) (G⁻¹ * A) > M`. -/
theorem lora_orbit_unbounded {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (hne : B * A ≠ 0) (M : ℝ) :
    ∃ G : (Matrix (Fin r) (Fin r) ℝ)ˣ,
      (B * G.val) * (G.inv * A) = B * A ∧
      M < loraCost (B * G.val) (G.inv * A) := by
  have hBpos : 0 < frobSq B := frobSq_pos_of_ne_zero fun h => hne (by rw [h, Matrix.zero_mul])
  let c : ℝ := 1 + |M| / frobSq B
  have hc_ge1 : 1 ≤ c := by dsimp only [c]; linarith [div_nonneg (abs_nonneg M) hBpos.le]
  refine ⟨scalarUnit c (by linarith), lora_gl_gauge_invariant B A _, ?_⟩
  unfold loraCost scalarUnit
  simp only [Matrix.mul_smul, Matrix.mul_one, Matrix.smul_mul, Matrix.one_mul, frobSq_smul]
  have hc_sq : c ≤ c ^ 2 := by nlinarith
  have h1 : c * frobSq B = frobSq B + |M| := by dsimp only [c]; field_simp [hBpos.ne']
  nlinarith [le_abs_self M, mul_nonneg (sq_nonneg c⁻¹) (frobSq_nonneg A)]

/-- **Surjective Factor-Norm Ratio Along the Same LoRA Orbit:**
for any `B * A ≠ 0` and any `R > 0`, there exists `G ∈ GL(r, ℝ)` preserving `B * A` with
`frobSq (B * G) / frobSq (G⁻¹ * A) = R`. -/
theorem lora_orbit_ratio_surjective {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (hne : B * A ≠ 0) {R : ℝ} (hR : 0 < R) :
    ∃ G : (Matrix (Fin r) (Fin r) ℝ)ˣ,
      (B * G.val) * (G.inv * A) = B * A ∧
      frobSq (B * G.val) / frobSq (G.inv * A) = R := by
  have hBpos : 0 < frobSq B := frobSq_pos_of_ne_zero fun h => hne (by rw [h, Matrix.zero_mul])
  have hApos : 0 < frobSq A := frobSq_pos_of_ne_zero fun h => hne (by rw [h, Matrix.mul_zero])
  let t : ℝ := Real.sqrt (R * frobSq A / frobSq B)
  have ht_pos : 0 < t := Real.sqrt_pos.mpr (div_pos (mul_pos hR hApos) hBpos)
  let c : ℝ := Real.sqrt t
  have hc_pos : 0 < c := Real.sqrt_pos.mpr ht_pos
  have hc_sq : c ^ 2 = t := Real.sq_sqrt ht_pos.le
  have ht_sq : t ^ 2 = R * frobSq A / frobSq B := Real.sq_sqrt (by positivity)
  refine ⟨scalarUnit c hc_pos.ne', lora_gl_gauge_invariant B A _, ?_⟩
  unfold scalarUnit
  simp only [Matrix.mul_smul, Matrix.mul_one, Matrix.smul_mul, Matrix.one_mul, frobSq_smul, inv_pow, hc_sq]
  calc t * frobSq B / (t⁻¹ * frobSq A) = t ^ 2 * frobSq B / frobSq A := by field_simp [ht_pos.ne', hApos.ne']
    _ = (R * frobSq A / frobSq B) * frobSq B / frobSq A := by rw [ht_sq]
    _ = R := by field_simp [hBpos.ne', hApos.ne']

end NuclearNormAndOrbit

/-! ## Section 4: Full-Column-Rank Zero-Leakage Reduction & Rank-`r` Obstruction Cap -/

section ZeroLeakageAndObstructionCap

/-- Full-column-rank LoRA zero-leakage reduction: `B * A * K₀ = 0 ↔ A * K₀ = 0`. -/
theorem lora_zero_leakage_iff_A_zero_leakage {m r n p : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (K₀ : Matrix (Fin n) (Fin p) ℝ)
    (hinj : ∀ v : Fin r → ℝ, B.mulVec v = 0 → v = 0) :
    B * A * K₀ = 0 ↔ A * K₀ = 0 := by
  refine ⟨fun hzero => ?_, fun hA => by rw [Matrix.mul_assoc, hA, Matrix.mul_zero]⟩
  ext i j
  have hcol : B.mulVec (fun k => (A * K₀) k j) = 0 := by
    ext l
    have hl := congrFun (congrFun hzero l) j
    rw [Matrix.mul_assoc] at hl
    simpa [Matrix.mulVec, dotProduct, Matrix.mul_apply] using hl
  exact congrFun (hinj _ hcol) i

/-- Transpose / left-nullspace form: `K₀ᵀ * (B * A)ᵀ = 0 ↔ K₀ᵀ * Aᵀ = 0`. -/
theorem lora_left_nullspace_iff {m r n p : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (K₀ : Matrix (Fin n) (Fin p) ℝ)
    (hinj : ∀ v : Fin r → ℝ, B.mulVec v = 0 → v = 0) :
    K₀.transpose * (B * A).transpose = 0 ↔ K₀.transpose * A.transpose = 0 := by
  have ht_iff : ∀ {a b : ℕ} (M : Matrix (Fin a) (Fin b) ℝ), M.transpose = 0 ↔ M = 0 := fun M =>
    ⟨fun h => by simpa using congrArg Matrix.transpose h, fun h => by rw [h, Matrix.transpose_zero]⟩
  rw [← Matrix.transpose_mul, ← Matrix.transpose_mul, ht_iff, ht_iff]
  exact lora_zero_leakage_iff_A_zero_leakage B A K₀ hinj

/-- Zero-leakage on `A` is strictly `GL(r)` gauge-invariant: `(G⁻¹ * A) * K₀ = 0 ↔ A * K₀ = 0`. -/
theorem lora_zero_leakage_gauge_invariant {r n p : ℕ}
    (A : Matrix (Fin r) (Fin n) ℝ) (K₀ : Matrix (Fin n) (Fin p) ℝ)
    (G : (Matrix (Fin r) (Fin r) ℝ)ˣ) :
    (G.inv * A) * K₀ = 0 ↔ A * K₀ = 0 := by
  refine ⟨fun h => ?_, fun h => by rw [Matrix.mul_assoc, h, Matrix.mul_zero]⟩
  calc A * K₀ = (G.val * G.inv) * (A * K₀) := by rw [G.val_inv, Matrix.one_mul]
    _ = G.val * ((G.inv * A) * K₀) := by simp only [Matrix.mul_assoc]
    _ = 0 := by rw [h, Matrix.mul_zero]

/-- Any linear map factoring through `Fin r → ℝ` has rank at most `r`. -/
theorem finrank_range_factor_le {E₀ E₁ : Type*}
    [AddCommGroup E₀] [Module ℝ E₀] [AddCommGroup E₁] [Module ℝ E₁]
    {r : ℕ} (A : E₀ →ₗ[ℝ] (Fin r → ℝ)) (B : (Fin r → ℝ) →ₗ[ℝ] E₁) :
    Module.finrank ℝ (LinearMap.range (B.comp A)) ≤ r := by
  have hsub : LinearMap.range (B.comp A) ≤ LinearMap.range B := by rintro y ⟨x, rfl⟩; exact ⟨A x, rfl⟩
  have h1 := Submodule.finrank_mono hsub
  have h2 := LinearMap.finrank_range_le B
  have h3 : Module.finrank ℝ (Fin r → ℝ) = r := by simp
  omega

private theorem rank_add_le {E₀ E₁ : Type*}
    [AddCommGroup E₀] [Module ℝ E₀] [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    (f g : E₀ →ₗ[ℝ] E₁) :
    Module.finrank ℝ (LinearMap.range (f + g)) ≤
      Module.finrank ℝ (LinearMap.range f) + Module.finrank ℝ (LinearMap.range g) := by
  have hsub : LinearMap.range (f + g) ≤ LinearMap.range f ⊔ LinearMap.range g := by
    rintro y ⟨x, rfl⟩; exact Submodule.add_mem_sup ⟨x, rfl⟩ ⟨x, rfl⟩
  have h1 := Submodule.finrank_mono hsub
  have h2 := Submodule.finrank_sup_add_finrank_inf_eq (LinearMap.range f) (LinearMap.range g)
  omega

private theorem range_diff_bounds {E₀ E₁ : Type*}
    [AddCommGroup E₀] [Module ℝ E₀] [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    {r : ℕ} (δ δ' : E₀ →ₗ[ℝ] E₁)
    (A : E₀ →ₗ[ℝ] (Fin r → ℝ)) (B : (Fin r → ℝ) →ₗ[ℝ] E₁)
    (hfac : δ' - δ = B.comp A) :
    Module.finrank ℝ (LinearMap.range δ') ≤ Module.finrank ℝ (LinearMap.range δ) + r ∧
    Module.finrank ℝ (LinearMap.range δ) ≤ Module.finrank ℝ (LinearMap.range δ') + r := by
  have hr : Module.finrank ℝ (LinearMap.range (δ' - δ)) ≤ r := hfac ▸ finrank_range_factor_le A B
  have hneg : LinearMap.range (-(δ' - δ)) = LinearMap.range (δ' - δ) := by
    ext y; constructor <;> (rintro ⟨x, rfl⟩; exact ⟨-x, by simp; abel⟩)
  have h1 : Module.finrank ℝ (LinearMap.range δ') ≤
      Module.finrank ℝ (LinearMap.range δ) + Module.finrank ℝ (LinearMap.range (δ' - δ)) := by
    conv_lhs => rw [show δ' = δ + (δ' - δ) by abel]
    exact rank_add_le δ (δ' - δ)
  have h2 : Module.finrank ℝ (LinearMap.range δ) ≤
      Module.finrank ℝ (LinearMap.range δ') + Module.finrank ℝ (LinearMap.range (δ' - δ)) := by
    have hle := rank_add_le δ' (-(δ' - δ))
    rwa [show δ' + -(δ' - δ) = δ by abel, hneg] at hle
  omega

/-- **Rank-`r` LoRA Cokernel (`H¹`) Cap:**
any rank-`≤ r` edit `δ' - δ = B ∘ A` shifts `dim (E₁ ⧸ im δ)` by at most `r`. -/
theorem lora_rank_r_H1_change_le {E₀ E₁ : Type*}
    [AddCommGroup E₀] [Module ℝ E₀] [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    {r : ℕ} (δ δ' : E₀ →ₗ[ℝ] E₁)
    (A : E₀ →ₗ[ℝ] (Fin r → ℝ)) (B : (Fin r → ℝ) →ₗ[ℝ] E₁)
    (hfac : δ' - δ = B.comp A) :
    |(Module.finrank ℝ (E₁ ⧸ LinearMap.range δ') : ℤ) -
        (Module.finrank ℝ (E₁ ⧸ LinearMap.range δ) : ℤ)| ≤ (r : ℤ) := by
  have ⟨h1, h2⟩ := range_diff_bounds δ δ' A B hfac
  have hq := Submodule.finrank_quotient_add_finrank (LinearMap.range δ)
  have hq' := Submodule.finrank_quotient_add_finrank (LinearMap.range δ')
  rw [abs_le]; omega

/-- **Rank-`r` LoRA Kernel (`H⁰`) Cap:**
any rank-`≤ r` edit `δ' - δ = B ∘ A` shifts `dim (ker δ)` by at most `r`. -/
theorem lora_rank_r_H0_change_le {E₀ E₁ : Type*}
    [AddCommGroup E₀] [Module ℝ E₀] [FiniteDimensional ℝ E₀]
    [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    {r : ℕ} (δ δ' : E₀ →ₗ[ℝ] E₁)
    (A : E₀ →ₗ[ℝ] (Fin r → ℝ)) (B : (Fin r → ℝ) →ₗ[ℝ] E₁)
    (hfac : δ' - δ = B.comp A) :
    |(Module.finrank ℝ (LinearMap.ker δ') : ℤ) -
        (Module.finrank ℝ (LinearMap.ker δ) : ℤ)| ≤ (r : ℤ) := by
  have ⟨h1, h2⟩ := range_diff_bounds δ δ' A B hfac
  have hk := LinearMap.finrank_range_add_finrank_ker δ
  have hk' := LinearMap.finrank_range_add_finrank_ker δ'
  rw [abs_le]; omega

/-- **Rank-`r` LoRA Gluing Obstruction Survival Theorem:**
whenever `dim H¹(δ) > r`, no rank-`r` edit can eliminate all obstructions. -/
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

/-- Concrete matrix instantiation: adding `B * A` to `W` shifts cokernel dimension by at most `r`. -/
theorem lora_matrix_cokernel_cap {m r n : ℕ}
    (W : Matrix (Fin m) (Fin n) ℝ)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    |(Module.finrank ℝ ((Fin m → ℝ) ⧸ LinearMap.range (Matrix.toLin' (W + B * A))) : ℤ) -
        (Module.finrank ℝ ((Fin m → ℝ) ⧸ LinearMap.range (Matrix.toLin' W)) : ℤ)| ≤ (r : ℤ) := by
  apply lora_rank_r_H1_change_le (Matrix.toLin' W) (Matrix.toLin' (W + B * A))
    (Matrix.toLin' A) (Matrix.toLin' B)
  rw [map_add, add_sub_cancel_left, Matrix.toLin'_mul]

end ZeroLeakageAndObstructionCap

/-! ## Section 5: Rectangular Aspect-Ratio Noise Overhead & Weight-Decay Interpolation -/

section RectangularLoRANoisePenalty

/-- Relative Frobenius / nuclear-norm overhead at Gram-balance ratio `κ > 0`:
`aspectOverhead κ = (√κ - 1)² / (2 √κ) = (κ + 1) / (2 √κ) - 1`. -/
noncomputable def aspectOverhead (κ : ℝ) : ℝ :=
  (Real.sqrt κ - 1) ^ 2 / (2 * Real.sqrt κ)

theorem aspectOverhead_nonneg (κ : ℝ) : 0 ≤ aspectOverhead κ := by
  unfold aspectOverhead
  exact div_nonneg (sq_nonneg _) (mul_nonneg (by norm_num) (Real.sqrt_nonneg κ))

theorem aspectOverhead_eq_half_sum_sub_one {κ : ℝ} (hκ : 0 < κ) :
    aspectOverhead κ = (κ + 1) / (2 * Real.sqrt κ) - 1 := by
  unfold aspectOverhead
  have hsq : Real.sqrt κ ^ 2 = κ := Real.sq_sqrt hκ.le
  have hne : Real.sqrt κ ≠ 0 := (Real.sqrt_pos.mpr hκ).ne'
  field_simp [hne]
  nlinarith [hsq]

theorem aspectOverhead_eq_zero_iff {κ : ℝ} (hκ : 0 < κ) :
    aspectOverhead κ = 0 ↔ κ = 1 := by
  unfold aspectOverhead
  have hden : 2 * Real.sqrt κ ≠ 0 := by positivity
  rw [div_eq_zero_iff]
  constructor
  · intro h
    have hsq0 : Real.sqrt κ - 1 = 0 := sq_eq_zero_iff.mp (h.resolve_right hden)
    have hs1 : Real.sqrt κ = 1 := sub_eq_zero.mp hsq0
    have := congrArg (fun x => x ^ 2) hs1
    rwa [Real.sq_sqrt hκ.le, one_pow] at this
  · rintro rfl
    left
    simp

theorem aspectOverhead_pos_iff {κ : ℝ} (hκ : 0 < κ) :
    0 < aspectOverhead κ ↔ κ ≠ 1 := by
  constructor
  · intro hpos h1
    exact hpos.ne' ((aspectOverhead_eq_zero_iff hκ).mpr h1)
  · intro hne
    exact lt_of_le_of_ne (aspectOverhead_nonneg κ)
      (Ne.symm (mt (aspectOverhead_eq_zero_iff hκ).mp hne))

theorem aspectOverhead_inv {κ : ℝ} (hκ : 0 < κ) :
    aspectOverhead κ⁻¹ = aspectOverhead κ := by
  unfold aspectOverhead
  have hne : Real.sqrt κ ≠ 0 := (Real.sqrt_pos.mpr hκ).ne'
  rw [Real.sqrt_inv]
  field_simp [hne]
  ring

theorem aspectOverhead_div {m n : ℝ} (hm : 0 < m) (hn : 0 < n) :
    aspectOverhead (m / n) = (Real.sqrt m - Real.sqrt n) ^ 2 / (2 * Real.sqrt (m * n)) := by
  unfold aspectOverhead
  rw [Real.sqrt_div hm.le, Real.sqrt_mul hm.le]
  have hsm : Real.sqrt m ≠ 0 := (Real.sqrt_pos.mpr hm).ne'
  have hsn : Real.sqrt n ≠ 0 := (Real.sqrt_pos.mpr hn).ne'
  field_simp [hsm, hsn]

/-- Exact `4 : 1` Transformer FFN penalty (`+25%`): `aspectOverhead 4 = 1 / 4`. -/
theorem aspectOverhead_four : aspectOverhead 4 = 1 / 4 := by
  unfold aspectOverhead
  have h4 : Real.sqrt 4 = 2 := by
    rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]
  rw [h4]
  norm_num

theorem aspectOverhead_strictMono_ge_one {κ₁ κ₂ : ℝ} (h1 : 1 ≤ κ₁) (hlt : κ₁ < κ₂) :
    aspectOverhead κ₁ < aspectOverhead κ₂ := by
  have hκ1 : 0 < κ₁ := by linarith
  have hκ2 : 0 < κ₂ := lt_trans hκ1 hlt
  set s₁ := Real.sqrt κ₁
  set s₂ := Real.sqrt κ₂
  have hs1_ge : 1 ≤ s₁ := by
    rw [← Real.sqrt_one]
    exact Real.sqrt_le_sqrt h1
  have hs_lt : s₁ < s₂ := Real.sqrt_lt_sqrt hκ1.le hlt
  have hs1_pos : 0 < s₁ := by linarith
  have hs2_pos : 0 < s₂ := lt_trans hs1_pos hs_lt
  unfold aspectOverhead
  show (s₁ - 1) ^ 2 / (2 * s₁) < (s₂ - 1) ^ 2 / (2 * s₂)
  rw [div_lt_div_iff₀ (by positivity) (by positivity)]
  have hdiff : (s₂ - 1) ^ 2 * (2 * s₁) - (s₁ - 1) ^ 2 * (2 * s₂) =
      2 * (s₂ - s₁) * (s₁ * s₂ - 1) := by ring
  have hprod : 1 < s₁ * s₂ := by nlinarith
  nlinarith [sub_pos.mpr hs_lt]

theorem aspectOverhead_strictAnti_le_one {κ₁ κ₂ : ℝ} (hκ1 : 0 < κ₁) (hlt : κ₁ < κ₂) (h2 : κ₂ ≤ 1) :
    aspectOverhead κ₂ < aspectOverhead κ₁ := by
  have hκ2 : 0 < κ₂ := lt_trans hκ1 hlt
  rw [← aspectOverhead_inv hκ1, ← aspectOverhead_inv hκ2]
  have hge1 : 1 ≤ κ₂⁻¹ := one_le_inv₀ hκ2 |>.mpr h2
  have hinv_lt : κ₂⁻¹ < κ₁⁻¹ := inv_strictAnti₀ hκ1 hlt
  exact aspectOverhead_strictMono_ge_one hge1 hinv_lt

/-- **Universal Ratio-`κ` Gauge Rescaling & Exact Frobenius Excess Theorem.** -/
theorem ratio_equilibrium_rescale_and_excess {m r n : ℕ} {κ : ℝ} (hκ : 0 < κ)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (heq : Bᵀ * B = κ • (A * Aᵀ)) :
    let s := (Real.sqrt (Real.sqrt κ))⁻¹
    (s • B) * (s⁻¹ • A) = B * A ∧
      (s • B)ᵀ * (s • B) = (s⁻¹ • A) * (s⁻¹ • A)ᵀ ∧
      loraCost B A = ((κ + 1) / (2 * Real.sqrt κ)) * loraCost (s • B) (s⁻¹ • A) ∧
      loraCost B A - loraCost (s • B) (s⁻¹ • A) =
        aspectOverhead κ * loraCost (s • B) (s⁻¹ • A) ∧
      gramImbalance B A = (κ - 1) • (A * Aᵀ) := by
  intro s
  have hsk_pos : 0 < Real.sqrt κ := Real.sqrt_pos.mpr hκ
  have hssk_pos : 0 < Real.sqrt (Real.sqrt κ) := Real.sqrt_pos.mpr hsk_pos
  have hs_ne : s ≠ 0 := inv_ne_zero hssk_pos.ne'
  have hs2 : s ^ 2 = (Real.sqrt κ)⁻¹ := by
    dsimp only [s]
    rw [inv_pow, Real.sq_sqrt hsk_pos.le]
  have hsinv2 : (s⁻¹) ^ 2 = Real.sqrt κ := by
    dsimp only [s]
    rw [inv_inv, Real.sq_sqrt hsk_pos.le]
  have hprod : (s • B) * (s⁻¹ • A) = B * A := by
    rw [Matrix.smul_mul, Matrix.mul_smul, smul_smul, mul_inv_cancel₀ hs_ne, one_smul]
  have hbal : (s • B)ᵀ * (s • B) = (s⁻¹ • A) * (s⁻¹ • A)ᵀ := by
    rw [Matrix.transpose_smul, Matrix.transpose_smul, Matrix.smul_mul, Matrix.mul_smul,
      Matrix.smul_mul, Matrix.mul_smul, smul_smul, smul_smul, ← sq, ← sq, hs2, hsinv2,
      heq, smul_smul]
    congr 1
    have hsq : Real.sqrt κ ^ 2 = κ := Real.sq_sqrt hκ.le
    field_simp [hsk_pos.ne']
    exact hsq.symm
  have hfB : frobSq B = κ * frobSq A := by
    rw [frobSq_eq_trace_transpose_mul B, frobSq_eq_trace_mul_transpose A, heq,
      Matrix.trace_smul, smul_eq_mul]
  have hcost_orig : loraCost B A = (κ + 1) * frobSq A := by
    unfold loraCost; rw [hfB]; ring
  have hcost_bal : loraCost (s • B) (s⁻¹ • A) = (2 * Real.sqrt κ) * frobSq A := by
    unfold loraCost
    rw [frobSq_smul, frobSq_smul, hs2, hsinv2, hfB]
    have hsq : Real.sqrt κ ^ 2 = κ := Real.sq_sqrt hκ.le
    have hmul : (Real.sqrt κ)⁻¹ * (κ * frobSq A) = Real.sqrt κ * frobSq A := by
      field_simp [hsk_pos.ne']
      rw [hsq]
    rw [hmul]; ring
  have hratio : loraCost B A = ((κ + 1) / (2 * Real.sqrt κ)) * loraCost (s • B) (s⁻¹ • A) := by
    rw [hcost_orig, hcost_bal]; field_simp [hsk_pos.ne']
  have hexcess : loraCost B A - loraCost (s • B) (s⁻¹ • A) =
      aspectOverhead κ * loraCost (s • B) (s⁻¹ • A) := by
    rw [hratio, aspectOverhead_eq_half_sum_sub_one hκ]; ring
  have himb : gramImbalance B A = (κ - 1) • (A * Aᵀ) := by
    unfold gramImbalance; rw [heq, sub_smul, one_smul]
  exact ⟨hprod, hbal, hratio, hexcess, himb⟩

theorem ratio_equilibrium_rescaled_is_global_min {m r n : ℕ} {κ : ℝ} (hκ : 0 < κ)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (heq : Bᵀ * B = κ • (A * Aᵀ)) :
    let s := (Real.sqrt (Real.sqrt κ))⁻¹
    ∀ G : (Matrix (Fin r) (Fin r) ℝ)ˣ,
      loraCost (s • B) (s⁻¹ • A) ≤ loraCost ((s • B) * G.val) (G.inv * (s⁻¹ • A)) := by
  intro s G
  have hbal := (ratio_equilibrium_rescale_and_excess hκ B A heq).2.1
  exact balanced_gram_global_min (s • B) (s⁻¹ • A) hbal G

/-- **Exact Closed-Form Rectangular Nuclear-Norm Overhead (SVD Attainment Form):**
at rectangular isotropic-noise equilibrium `n • (Bᵀ B) = m • (A Aᵀ)`,
`loraCost B A - 2 (∑ σ_i) = ((√m - √n)² / √(m n)) * (∑ σ_i)`. -/
theorem rectangular_equilibrium_exact_nuclear_excess {m r n : ℕ} (hm : 0 < m) (hn : 0 < n)
    (U : Matrix (Fin m) (Fin r) ℝ) (V : Matrix (Fin n) (Fin r) ℝ)
    (hU : Uᵀ * U = 1) (hV : Vᵀ * V = 1)
    (σ : Fin r → ℝ) (hσ : ∀ i, 0 ≤ σ i) :
    let s := Real.sqrt (Real.sqrt ((m : ℝ) / (n : ℝ)))
    let B := s • (U * Matrix.diagonal (fun i => Real.sqrt (σ i)))
    let A := s⁻¹ • (Matrix.diagonal (fun i => Real.sqrt (σ i)) * Vᵀ)
    B * A = U * Matrix.diagonal σ * Vᵀ ∧
      (n : ℝ) • (Bᵀ * B) = (m : ℝ) • (A * Aᵀ) ∧
      loraCost B A - 2 * (∑ i : Fin r, σ i) =
        ((Real.sqrt (m : ℝ) - Real.sqrt (n : ℝ)) ^ 2 / Real.sqrt ((m : ℝ) * (n : ℝ))) *
          (∑ i : Fin r, σ i) := by
  intro s B A
  have hm_pos : (0 : ℝ) < m := Nat.cast_pos.mpr hm
  have hn_pos : (0 : ℝ) < n := Nat.cast_pos.mpr hn
  have hκ_pos : 0 < (m : ℝ) / (n : ℝ) := div_pos hm_pos hn_pos
  have hsk_pos : 0 < Real.sqrt ((m : ℝ) / (n : ℝ)) := Real.sqrt_pos.mpr hκ_pos
  have hs_pos : 0 < s := Real.sqrt_pos.mpr hsk_pos
  have hs2 : s ^ 2 = Real.sqrt ((m : ℝ) / (n : ℝ)) := Real.sq_sqrt hsk_pos.le
  have hsinv2 : (s⁻¹) ^ 2 = (Real.sqrt ((m : ℝ) / (n : ℝ)))⁻¹ := by rw [inv_pow, hs2]
  obtain ⟨hprod0, hBtB0, hAAt0, hcost0⟩ := lora_nuclear_norm_attained U V hU hV σ hσ
  set B0 := U * Matrix.diagonal (fun i => Real.sqrt (σ i))
  set A0 := Matrix.diagonal (fun i => Real.sqrt (σ i)) * Vᵀ
  have hprod : B * A = U * Matrix.diagonal σ * Vᵀ := by
    dsimp only [B, A]
    rw [Matrix.smul_mul, Matrix.mul_smul, smul_smul, mul_inv_cancel₀ hs_pos.ne', one_smul]
    exact hprod0
  have hBtB : Bᵀ * B = Real.sqrt ((m : ℝ) / (n : ℝ)) • Matrix.diagonal σ := by
    dsimp only [B]
    rw [Matrix.transpose_smul, Matrix.smul_mul, Matrix.mul_smul, smul_smul, ← sq, hs2]
    exact congrArg (Real.sqrt ((m : ℝ) / (n : ℝ)) • ·) hBtB0
  have hAAt : A * Aᵀ = (Real.sqrt ((m : ℝ) / (n : ℝ)))⁻¹ • Matrix.diagonal σ := by
    dsimp only [A]
    rw [Matrix.transpose_smul, Matrix.smul_mul, Matrix.mul_smul, smul_smul, ← sq, hsinv2]
    exact congrArg ((Real.sqrt ((m : ℝ) / (n : ℝ)))⁻¹ • ·) hAAt0
  have hrect : (n : ℝ) • (Bᵀ * B) = (m : ℝ) • (A * Aᵀ) := by
    rw [hBtB, hAAt, smul_smul, smul_smul]
    congr 1
    have hsq : Real.sqrt ((m : ℝ) / (n : ℝ)) ^ 2 = (m : ℝ) / (n : ℝ) := Real.sq_sqrt hκ_pos.le
    field_simp [hsk_pos.ne', hn_pos.ne']
    rw [hsq]
    field_simp [hn_pos.ne']
  have heq_ratio : Bᵀ * B = ((m : ℝ) / (n : ℝ)) • (A * Aᵀ) := by
    have h1 := congrArg ((n : ℝ)⁻¹ • ·) hrect
    simp only [smul_smul, inv_mul_cancel₀ hn_pos.ne', one_smul] at h1
    rw [h1, div_eq_inv_mul]
  have hres := ratio_equilibrium_rescale_and_excess hκ_pos B A heq_ratio
  have hBbal : (s⁻¹ • B) = B0 := by
    dsimp only [B]; rw [smul_smul, inv_mul_cancel₀ hs_pos.ne', one_smul]
  have hAbal : ((s⁻¹)⁻¹ • A) = A0 := by
    dsimp only [A]; rw [inv_inv, smul_smul, mul_inv_cancel₀ hs_pos.ne', one_smul]
  have hex := hres.2.2.2.1
  change loraCost B A - loraCost (s⁻¹ • B) ((s⁻¹)⁻¹ • A) =
    aspectOverhead ((m : ℝ) / (n : ℝ)) * loraCost (s⁻¹ • B) ((s⁻¹)⁻¹ • A) at hex
  rw [hBbal, hAbal, hcost0.2, aspectOverhead_div hm_pos hn_pos] at hex
  refine ⟨hprod, hrect, ?_⟩
  rw [hex]
  have hden : Real.sqrt ((m : ℝ) * (n : ℝ)) ≠ 0 := (Real.sqrt_pos.mpr (mul_pos hm_pos hn_pos)).ne'
  field_simp [hden]

/-- **Exact `4 : 1` FFN Penalty (`+25%` Relative Overhead):**
when `m = 4 n` at `n • (Bᵀ B) = m • (A Aᵀ)`, `loraCost B A = (5 / 4) * loraCost (s • B) (s⁻¹ • A)`. -/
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
    rw [h1, h4]
    congr 1
    field_simp [hn_pos.ne']
  have hsqrt4 : Real.sqrt 4 = 2 := by
    rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]
  have hres := ratio_equilibrium_rescale_and_excess (by norm_num : (0 : ℝ) < 4) B A heq4
  dsimp only at hres
  rw [hsqrt4, aspectOverhead_four] at hres
  have h54 : ((4 : ℝ) + 1) / (2 * 2) = 5 / 4 := by norm_num
  rw [h54] at hres
  exact ⟨hres.1, hres.2.1, hres.2.2.1, hres.2.2.2.1⟩

/-- Strict positivity of rectangular excess if and only if `m ≠ n`. -/
theorem rectangular_excess_pos_iff_ne {m r n : ℕ} (hm : 0 < m) (hn : 0 < n)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (hA : A ≠ 0) (heq : (n : ℝ) • (Bᵀ * B) = (m : ℝ) • (A * Aᵀ)) :
    let s := (Real.sqrt (Real.sqrt ((m : ℝ) / (n : ℝ))))⁻¹
    loraCost (s • B) (s⁻¹ • A) < loraCost B A ↔ m ≠ n := by
  intro s
  have hm_pos : (0 : ℝ) < m := Nat.cast_pos.mpr hm
  have hn_pos : (0 : ℝ) < n := Nat.cast_pos.mpr hn
  have hκ_pos : 0 < (m : ℝ) / (n : ℝ) := div_pos hm_pos hn_pos
  have heq_ratio : Bᵀ * B = ((m : ℝ) / (n : ℝ)) • (A * Aᵀ) := by
    have h1 := congrArg ((n : ℝ)⁻¹ • ·) heq
    simp only [smul_smul, inv_mul_cancel₀ hn_pos.ne', one_smul] at h1
    rw [h1, div_eq_inv_mul]
  have hres := ratio_equilibrium_rescale_and_excess hκ_pos B A heq_ratio
  have hex : loraCost B A - loraCost (s • B) (s⁻¹ • A) =
      aspectOverhead ((m : ℝ) / (n : ℝ)) * loraCost (s • B) (s⁻¹ • A) := hres.2.2.2.1
  have hcost_pos : 0 < loraCost (s • B) (s⁻¹ • A) := by
    unfold loraCost
    have hs_pos : 0 < s⁻¹ := by
      dsimp only [s]; rw [inv_inv]; exact Real.sqrt_pos.mpr (Real.sqrt_pos.mpr hκ_pos)
    have hA_pos : 0 < frobSq (s⁻¹ • A) := by
      rw [frobSq_smul]; exact mul_pos (pow_pos hs_pos 2) (frobSq_pos_of_ne_zero hA)
    linarith [frobSq_nonneg (s • B)]
  rw [← sub_pos, hex, mul_pos_iff_of_pos_right hcost_pos, aspectOverhead_pos_iff hκ_pos]
  constructor
  · intro hne hmn; subst hmn; exact hne (div_self hm_pos.ne')
  · intro hmn hdiv
    have hcast : (m : ℝ) = (n : ℝ) := (div_eq_one_iff_eq hn_pos.ne').mp hdiv
    exact hmn (Nat.cast_injective hcast)

/-- Exact stationary Gram-balance ratio under simultaneous weight decay `λ`, step size `η`,
and isotropic entrywise gradient noise variance `σ²` on an `m × n` factorized layer. -/
noncomputable def stationaryRatio (lam eta sigmaSq m n : ℝ) : ℝ :=
  (2 * lam - eta * lam ^ 2 + eta * sigmaSq * m) /
    (2 * lam - eta * lam ^ 2 + eta * sigmaSq * n)

/-- Exact expected Gram-imbalance fixed-point `iff`. -/
theorem stationary_imbalance_drift_zero_iff {m r n : ℕ}
    {lam eta sigmaSq : ℝ} (heta : 0 < eta)
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    (1 - eta * lam) ^ 2 • gramImbalance B A +
        (eta ^ 2 * sigmaSq) • ((m : ℝ) • (A * Aᵀ) - (n : ℝ) • (Bᵀ * B)) =
      gramImbalance B A ↔
    (2 * lam - eta * lam ^ 2 + eta * sigmaSq * (n : ℝ)) • (Bᵀ * B) =
      (2 * lam - eta * lam ^ 2 + eta * sigmaSq * (m : ℝ)) • (A * Aᵀ) := by
  unfold gramImbalance
  constructor
  · intro h
    ext i j
    have hij := congrFun (congrFun h i) j
    simp only [Matrix.add_apply, Matrix.sub_apply, Matrix.smul_apply, smul_eq_mul] at hij ⊢
    have hfac : eta * ((2 * lam - eta * lam ^ 2 + eta * sigmaSq * (n : ℝ)) * (Bᵀ * B) i j -
        (2 * lam - eta * lam ^ 2 + eta * sigmaSq * (m : ℝ)) * (A * Aᵀ) i j) = 0 := by linarith
    have h0 := (mul_eq_zero.mp hfac).resolve_left heta.ne'
    linarith
  · intro h
    ext i j
    have hij := congrFun (congrFun h i) j
    simp only [Matrix.add_apply, Matrix.sub_apply, Matrix.smul_apply, smul_eq_mul] at hij ⊢
    nlinarith [heta]

theorem stationaryRatio_square {lam eta sigmaSq m : ℝ}
    (hden : 2 * lam - eta * lam ^ 2 + eta * sigmaSq * m ≠ 0) :
    stationaryRatio lam eta sigmaSq m m = 1 := by
  unfold stationaryRatio; exact div_self hden

private theorem decay_coeff_pos {lam eta : ℝ} (hlam : 0 < lam) (hstab : lam < 2 / eta)
    (heta : 0 < eta) : 0 < 2 * lam - eta * lam ^ 2 := by
  have h1 : eta * lam < 2 := (lt_div_iff₀' heta).mp hstab
  nlinarith

theorem stationaryRatio_strict_between_one_and_aspect {lam eta sigmaSq m n : ℝ}
    (heta : 0 < eta) (hsig : 0 < sigmaSq) (hn : 0 < n)
    (hlam : 0 < lam) (hstab : lam < 2 / eta) :
    (n < m → 1 < stationaryRatio lam eta sigmaSq m n ∧ stationaryRatio lam eta sigmaSq m n < m / n) ∧
    (m < n → m / n < stationaryRatio lam eta sigmaSq m n ∧ stationaryRatio lam eta sigmaSq m n < 1) := by
  have hc : 0 < 2 * lam - eta * lam ^ 2 := decay_coeff_pos hlam hstab heta
  set c := 2 * lam - eta * lam ^ 2
  have hes : 0 < eta * sigmaSq := mul_pos heta hsig
  have hden : 0 < c + eta * sigmaSq * n := by positivity
  unfold stationaryRatio
  constructor
  · intro hnm
    refine ⟨(one_lt_div hden).mpr (by nlinarith), (div_lt_div_iff₀ hden hn).mpr (by nlinarith)⟩
  · intro hmn
    refine ⟨(div_lt_div_iff₀ hn hden).mpr (by nlinarith), (div_lt_one hden).mpr (by nlinarith)⟩

/-- **Monotonic Weight-Decay Mitigation Theorem:**
on `0 < λ₁ < λ₂ ≤ 1 / η`, stronger weight decay strictly reduces `aspectOverhead (stationaryRatio)`
for every non-square layer `m ≠ n`. -/
theorem weight_decay_strictly_reduces_penalty {lam1 lam2 eta sigmaSq m n : ℝ}
    (heta : 0 < eta) (hsig : 0 < sigmaSq) (hm : 0 < m) (hn : 0 < n) (hmn : m ≠ n)
    (hlam1 : 0 < lam1) (hlt : lam1 < lam2) (hstab : lam2 ≤ 1 / eta) :
    aspectOverhead (stationaryRatio lam2 eta sigmaSq m n) <
        aspectOverhead (stationaryRatio lam1 eta sigmaSq m n) ∧
      aspectOverhead (stationaryRatio lam1 eta sigmaSq m n) <
        aspectOverhead (m / n) := by
  have hlam2 : 0 < lam2 := lt_trans hlam1 hlt
  have hstab1 : lam1 < 2 / eta := by
    have : 1 / eta < 2 / eta := div_lt_div_of_pos_right (by norm_num) heta
    linarith
  have hstab2 : lam2 < 2 / eta := by
    have : 1 / eta < 2 / eta := div_lt_div_of_pos_right (by norm_num) heta
    linarith
  set c₁ := 2 * lam1 - eta * lam1 ^ 2
  set c₂ := 2 * lam2 - eta * lam2 ^ 2
  have hc1 : 0 < c₁ := decay_coeff_pos hlam1 hstab1 heta
  have hc2 : 0 < c₂ := decay_coeff_pos hlam2 hstab2 heta
  have hc_lt : c₁ < c₂ := by
    have hsum : eta * (lam1 + lam2) < 2 := by
      have h2 : eta * lam2 ≤ 1 := (le_div_iff₀' heta).mp hstab
      have h1 : eta * lam1 < eta * lam2 := mul_lt_mul_of_pos_left hlt heta
      linarith
    have hdiff : c₂ - c₁ = (lam2 - lam1) * (2 - eta * (lam1 + lam2)) := by
      dsimp only [c₁, c₂]; ring
    nlinarith [sub_pos.mpr hlt]
  have hes : 0 < eta * sigmaSq := mul_pos heta hsig
  have hden1 : 0 < c₁ + eta * sigmaSq * n := by positivity
  have hden2 : 0 < c₂ + eta * sigmaSq * n := by positivity
  have hbet1 := stationaryRatio_strict_between_one_and_aspect (m := m) heta hsig hn hlam1 hstab1
  have hbet2 := stationaryRatio_strict_between_one_and_aspect (m := m) heta hsig hn hlam2 hstab2
  rcases lt_or_gt_of_ne hmn with hlt_mn | hgt_mn
  · have hκ1 := hbet1.2 hlt_mn
    have hκ2 := hbet2.2 hlt_mn
    have hκ_lt : stationaryRatio lam1 eta sigmaSq m n < stationaryRatio lam2 eta sigmaSq m n := by
      change (c₁ + eta * sigmaSq * m) / (c₁ + eta * sigmaSq * n) <
        (c₂ + eta * sigmaSq * m) / (c₂ + eta * sigmaSq * n)
      rw [div_lt_div_iff₀ hden1 hden2]
      have hdiff : (c₂ + eta * sigmaSq * m) * (c₁ + eta * sigmaSq * n) -
          (c₁ + eta * sigmaSq * m) * (c₂ + eta * sigmaSq * n) =
          (c₂ - c₁) * (eta * sigmaSq) * (n - m) := by ring
      have hpos : 0 < (c₂ - c₁) * (eta * sigmaSq) * (n - m) :=
        mul_pos (mul_pos (sub_pos.mpr hc_lt) hes) (sub_pos.mpr hlt_mn)
      linarith
    have hκ1_pos : 0 < stationaryRatio lam1 eta sigmaSq m n := lt_trans (div_pos hm hn) hκ1.1
    exact ⟨aspectOverhead_strictAnti_le_one hκ1_pos hκ_lt hκ2.2.le,
      aspectOverhead_strictAnti_le_one (div_pos hm hn) hκ1.1 hκ1.2.le⟩
  · have hκ1 := hbet1.1 hgt_mn
    have hκ2 := hbet2.1 hgt_mn
    have hκ_lt : stationaryRatio lam2 eta sigmaSq m n < stationaryRatio lam1 eta sigmaSq m n := by
      change (c₂ + eta * sigmaSq * m) / (c₂ + eta * sigmaSq * n) <
        (c₁ + eta * sigmaSq * m) / (c₁ + eta * sigmaSq * n)
      rw [div_lt_div_iff₀ hden2 hden1]
      have hdiff : (c₁ + eta * sigmaSq * m) * (c₂ + eta * sigmaSq * n) -
          (c₂ + eta * sigmaSq * m) * (c₁ + eta * sigmaSq * n) =
          (c₂ - c₁) * (eta * sigmaSq) * (m - n) := by ring
      have hpos : 0 < (c₂ - c₁) * (eta * sigmaSq) * (m - n) :=
        mul_pos (mul_pos (sub_pos.mpr hc_lt) hes) (sub_pos.mpr hgt_mn)
      linarith
    exact ⟨aspectOverhead_strictMono_ge_one hκ2.1.le hκ_lt,
      aspectOverhead_strictMono_ge_one hκ1.1.le hκ1.2⟩

/-- Zero-weight-decay limit `λ → 0`: `stationaryRatio → m / n`. -/
theorem stationaryRatio_tendsto_aspect_as_lam_zero {eta sigmaSq m n : ℝ}
    (heta : 0 < eta) (hsig : 0 < sigmaSq) (hn : 0 < n) :
    Filter.Tendsto (fun lam : ℝ => stationaryRatio lam eta sigmaSq m n)
      (nhds 0) (nhds (m / n)) := by
  have hnum : Filter.Tendsto (fun lam : ℝ => 2 * lam - eta * lam ^ 2 + eta * sigmaSq * m)
      (nhds 0) (nhds (eta * sigmaSq * m)) := by
    have hcont : Continuous (fun lam : ℝ => 2 * lam - eta * lam ^ 2 + eta * sigmaSq * m) := by fun_prop
    simpa using hcont.tendsto 0
  have hden : Filter.Tendsto (fun lam : ℝ => 2 * lam - eta * lam ^ 2 + eta * sigmaSq * n)
      (nhds 0) (nhds (eta * sigmaSq * n)) := by
    have hcont : Continuous (fun lam : ℝ => 2 * lam - eta * lam ^ 2 + eta * sigmaSq * n) := by fun_prop
    simpa using hcont.tendsto 0
  have hden_ne : eta * sigmaSq * n ≠ 0 := by positivity
  have hdiv := hnum.div hden hden_ne
  have hgoal : (eta * sigmaSq * m) / (eta * sigmaSq * n) = m / n := by
    field_simp [heta.ne', hsig.ne', hn.ne']
  rw [hgoal] at hdiv
  exact hdiv

/-- Zero-noise limit `σ² → 0`: `stationaryRatio → 1`. -/
theorem stationaryRatio_tendsto_one_as_noise_zero {lam eta m n : ℝ}
    (heta : 0 < eta) (hlam : 0 < lam) (hstab : lam < 2 / eta) :
    Filter.Tendsto (fun sigmaSq : ℝ => stationaryRatio lam eta sigmaSq m n)
      (nhds 0) (nhds 1) := by
  have hc : 0 < 2 * lam - eta * lam ^ 2 := decay_coeff_pos hlam hstab heta
  have hnum : Filter.Tendsto (fun sigmaSq : ℝ => 2 * lam - eta * lam ^ 2 + eta * sigmaSq * m)
      (nhds 0) (nhds (2 * lam - eta * lam ^ 2)) := by
    have hcont : Continuous (fun sigmaSq : ℝ => 2 * lam - eta * lam ^ 2 + eta * sigmaSq * m) := by fun_prop
    simpa using hcont.tendsto 0
  have hden : Filter.Tendsto (fun sigmaSq : ℝ => 2 * lam - eta * lam ^ 2 + eta * sigmaSq * n)
      (nhds 0) (nhds (2 * lam - eta * lam ^ 2)) := by
    have hcont : Continuous (fun sigmaSq : ℝ => 2 * lam - eta * lam ^ 2 + eta * sigmaSq * n) := by fun_prop
    simpa using hcont.tendsto 0
  have hdiv := hnum.div hden hc.ne'
  rw [div_self hc.ne'] at hdiv
  exact hdiv

/-- Rank-1 rectangular noise overhead specialization onto `gaugeEditCost`. -/
theorem swiglu_rank1_rectangular_overhead {U D : Type*}
    [NormedAddCommGroup U] [NormedSpace ℝ U] [NormedAddCommGroup D] [NormedSpace ℝ D]
    {m n : ℝ} (hm : 0 < m) (hn : 0 < n)
    (u : U) (d : D) (heq : n * ‖u‖ ^ 2 = m * ‖d‖ ^ 2) :
    gaugeEditCost 1 u d - 2 * (‖u‖ * ‖d‖) =
      ((Real.sqrt m - Real.sqrt n) ^ 2 / Real.sqrt (m * n)) * (‖u‖ * ‖d‖) := by
  rw [gaugeEditCost_eq_sq_sum zero_lt_one, one_pow, inv_one, one_pow, one_mul, one_mul]
  have hsm : 0 < Real.sqrt m := Real.sqrt_pos.mpr hm
  have hsn : 0 < Real.sqrt n := Real.sqrt_pos.mpr hn
  have hrel : Real.sqrt n * ‖u‖ = Real.sqrt m * ‖d‖ := by
    have hsq : (Real.sqrt n * ‖u‖) ^ 2 = (Real.sqrt m * ‖d‖) ^ 2 := by
      rw [mul_pow, mul_pow, Real.sq_sqrt hn.le, Real.sq_sqrt hm.le]
      exact heq
    have hnn1 : 0 ≤ Real.sqrt n * ‖u‖ := mul_nonneg hsn.le (norm_nonneg u)
    have hnn2 : 0 ≤ Real.sqrt m * ‖d‖ := mul_nonneg hsm.le (norm_nonneg d)
    nlinarith [sq_nonneg (Real.sqrt n * ‖u‖ - Real.sqrt m * ‖d‖)]
  have hu_eq : ‖u‖ = (Real.sqrt m / Real.sqrt n) * ‖d‖ := by
    have := eq_div_of_mul_eq hsn.ne' (by linarith : ‖u‖ * Real.sqrt n = Real.sqrt m * ‖d‖)
    rw [this, div_mul_eq_mul_div, mul_div_assoc]
  rw [hu_eq, Real.sqrt_mul hm.le]
  have hsm2 : Real.sqrt m ^ 2 = m := Real.sq_sqrt hm.le
  have hsn2 : Real.sqrt n ^ 2 = n := Real.sq_sqrt hn.le
  field_simp [hsm.ne', hsn.ne']
  ring

/-- Exact `4 : 1` FFN rank-1 specialization (`m = 4 n`). -/
theorem swiglu_rank1_ffn_4to1_overhead {U D : Type*}
    [NormedAddCommGroup U] [NormedSpace ℝ U] [NormedAddCommGroup D] [NormedSpace ℝ D]
    {n : ℝ} (hn : 0 < n) (u : U) (d : D) (heq : n * ‖u‖ ^ 2 = (4 * n) * ‖d‖ ^ 2) :
    gaugeEditCost 1 u d = (5 / 2 : ℝ) * (‖u‖ * ‖d‖) := by
  have h := swiglu_rank1_rectangular_overhead (mul_pos (by norm_num) hn) hn u d heq
  have hsqrt4n : Real.sqrt (4 * n) = 2 * Real.sqrt n := by
    rw [Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 4),
      show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]
  have hsqrt4n2 : Real.sqrt (4 * n * n) = 2 * n := by
    rw [show 4 * n * n = (2 * n) ^ 2 by ring, Real.sqrt_sq (by positivity)]
  rw [hsqrt4n, hsqrt4n2] at h
  have hcoeff : (2 * Real.sqrt n - Real.sqrt n) ^ 2 / (2 * n) = 1 / 2 := by
    have h1 : (2 * Real.sqrt n - Real.sqrt n) ^ 2 = (Real.sqrt n) ^ 2 := by ring
    rw [h1, Real.sq_sqrt hn.le]
    field_simp [hn.ne']
  rw [hcoeff] at h
  linarith

end RectangularLoRANoisePenalty

/-! ## Section 6: LoRA Merged-Circuit Firewalls, Orthogonal Composition & Spectral-Gap Persistence -/

section LoRAMergedCircuitInvariance

/-- Rank-`≤ r` scaled LoRA weight update `ΔW = scale • (B * A)`. -/
def loraDelta {p r n : ℕ} (scale : ℝ) (B : Matrix (Fin p) (Fin r) ℝ)
    (A : Matrix (Fin r) (Fin n) ℝ) : Matrix (Fin p) (Fin n) ℝ :=
  scale • (B * A)

/-- Zero-overhead merged weight matrix `W' = W + scale • (B * A)`. -/
def loraMerged {p r n : ℕ} (W : Matrix (Fin p) (Fin n) ℝ) (scale : ℝ)
    (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) : Matrix (Fin p) (Fin n) ℝ :=
  W + loraDelta scale B A

/-- Multi-adapter additive LoRA merge `W + ∑_{k ∈ s} scale_k • (B_k * A_k)`. -/
def loraMultiMerged {K : Type*} {p r n : ℕ} (s : Finset K)
    (W : Matrix (Fin p) (Fin n) ℝ) (scale : K → ℝ)
    (B : K → Matrix (Fin p) (Fin r) ℝ) (A : K → Matrix (Fin r) (Fin n) ℝ) :
    Matrix (Fin p) (Fin n) ℝ :=
  W + ∑ k ∈ s, loraDelta (scale k) (B k) (A k)

theorem dotProduct_mulVec_eq_transpose {p r : ℕ}
    (B : Matrix (Fin p) (Fin r) ℝ) (v : Fin p → ℝ) (y : Fin r → ℝ) :
    dotProduct v (B.mulVec y) = dotProduct (Bᵀ.mulVec v) y := by
  simp only [dotProduct, Matrix.mulVec, Matrix.transpose_apply]
  calc
    ∑ i : Fin p, v i * ∑ j : Fin r, B i j * y j
      = ∑ i : Fin p, ∑ j : Fin r, v i * (B i j * y j) :=
        Finset.sum_congr rfl fun i _ => Finset.mul_sum _ _ _
    _ = ∑ j : Fin r, ∑ i : Fin p, B i j * v i * y j := by
        rw [Finset.sum_comm]
        refine Finset.sum_congr rfl fun j _ => Finset.sum_congr rfl fun i _ => by ring
    _ = ∑ j : Fin r, (∑ i : Fin p, B i j * v i) * y j :=
        Finset.sum_congr rfl fun j _ => (Finset.sum_mul _ _ _).symm

theorem loraDelta_mulVec {p r n : ℕ} (scale : ℝ) (B : Matrix (Fin p) (Fin r) ℝ)
    (A : Matrix (Fin r) (Fin n) ℝ) (x : Fin n → ℝ) :
    (loraDelta scale B A).mulVec x = scale • B.mulVec (A.mulVec x) := by
  unfold loraDelta
  have h1 : (scale • (B * A)).mulVec x = scale • (B * A).mulVec x := by
    funext i
    simp [Matrix.mulVec, dotProduct, Finset.mul_sum, mul_assoc]
  rw [h1, Matrix.mulVec_mulVec]

theorem loraMerged_mulVec_eq_add {p r n : ℕ} (W : Matrix (Fin p) (Fin n) ℝ) (scale : ℝ)
    (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) (x : Fin n → ℝ) :
    (loraMerged W scale B A).mulVec x = W.mulVec x + scale • B.mulVec (A.mulVec x) := by
  unfold loraMerged
  rw [Matrix.add_mulVec, loraDelta_mulVec]

theorem loraMerged_preserves_kerA {p r n : ℕ} (W : Matrix (Fin p) (Fin n) ℝ) (scale : ℝ)
    (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) {x : Fin n → ℝ}
    (hker : A.mulVec x = 0) :
    (loraMerged W scale B A).mulVec x = W.mulVec x := by
  rw [loraMerged_mulVec_eq_add, hker, Matrix.mulVec_zero, smul_zero, add_zero]

theorem loraDelta_mem_rangeB {p r n : ℕ} (scale : ℝ) (B : Matrix (Fin p) (Fin r) ℝ)
    (A : Matrix (Fin r) (Fin n) ℝ) (x : Fin n → ℝ) :
    (loraDelta scale B A).mulVec x ∈ LinearMap.range (Matrix.toLin' B) := by
  refine ⟨scale • A.mulVec x, ?_⟩
  rw [Matrix.toLin'_apply, Matrix.mulVec_smul, loraDelta_mulVec]

theorem loraDelta_orth_readout_zero {p r n : ℕ} (W : Matrix (Fin p) (Fin n) ℝ) (scale : ℝ)
    (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) {v : Fin p → ℝ}
    (hker : Bᵀ.mulVec v = 0) (x : Fin n → ℝ) :
    dotProduct v ((loraDelta scale B A).mulVec x) = 0 ∧
      dotProduct v ((loraMerged W scale B A).mulVec x) = dotProduct v (W.mulVec x) := by
  have h0 : dotProduct v ((loraDelta scale B A).mulVec x) = 0 := by
    rw [loraDelta_mulVec, dotProduct_smul, dotProduct_mulVec_eq_transpose, hker, zero_dotProduct,
      smul_zero]
  refine ⟨h0, ?_⟩
  unfold loraMerged
  rw [Matrix.add_mulVec, dotProduct_add, h0, add_zero]

theorem loraMultiMerged_mulVec_eq_add {K : Type*} {p r n : ℕ} (s : Finset K)
    (W : Matrix (Fin p) (Fin n) ℝ) (scale : K → ℝ)
    (B : K → Matrix (Fin p) (Fin r) ℝ) (A : K → Matrix (Fin r) (Fin n) ℝ) (x : Fin n → ℝ) :
    (loraMultiMerged s W scale B A).mulVec x =
      W.mulVec x + ∑ k ∈ s, scale k • (B k).mulVec ((A k).mulVec x) := by
  unfold loraMultiMerged
  rw [Matrix.add_mulVec]
  congr 1
  funext i
  simp only [Matrix.mulVec, dotProduct, Matrix.sum_apply, Finset.sum_apply, Pi.smul_apply,
    smul_eq_mul]
  calc
    ∑ j : Fin n, (∑ k ∈ s, loraDelta (scale k) (B k) (A k) i j) * x j
      = ∑ j : Fin n, ∑ k ∈ s, loraDelta (scale k) (B k) (A k) i j * x j :=
        Finset.sum_congr rfl fun j _ => Finset.sum_mul _ _ _
    _ = ∑ k ∈ s, ∑ j : Fin n, loraDelta (scale k) (B k) (A k) i j * x j := Finset.sum_comm
    _ = ∑ k ∈ s, scale k * (B k).mulVec ((A k).mulVec x) i := by
        refine Finset.sum_congr rfl fun k _ => ?_
        change (loraDelta (scale k) (B k) (A k)).mulVec x i =
          (scale k • (B k).mulVec ((A k).mulVec x)) i
        rw [loraDelta_mulVec]

theorem loraMultiMerged_preserves_common_ker {K : Type*} {p r n : ℕ} (s : Finset K)
    (W : Matrix (Fin p) (Fin n) ℝ) (scale : K → ℝ)
    (B : K → Matrix (Fin p) (Fin r) ℝ) (A : K → Matrix (Fin r) (Fin n) ℝ) {x : Fin n → ℝ}
    (hker : ∀ k ∈ s, (A k).mulVec x = 0) :
    (loraMultiMerged s W scale B A).mulVec x = W.mulVec x := by
  rw [loraMultiMerged_mulVec_eq_add]
  have hsum : ∑ k ∈ s, scale k • (B k).mulVec ((A k).mulVec x) = 0 :=
    Finset.sum_eq_zero fun k hk => by rw [hker k hk, Matrix.mulVec_zero, smul_zero]
  rw [hsum, add_zero]

theorem loraDelta_gl_gauge_invariant {p r n : ℕ} (W : Matrix (Fin p) (Fin n) ℝ) (scale : ℝ)
    (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (G : Matrix.GeneralLinearGroup (Fin r) ℝ) :
    loraDelta scale (B * (G : Matrix (Fin r) (Fin r) ℝ))
        ((↑G⁻¹ : Matrix (Fin r) (Fin r) ℝ) * A) = loraDelta scale B A ∧
      loraMerged W scale (B * (G : Matrix (Fin r) (Fin r) ℝ))
        ((↑G⁻¹ : Matrix (Fin r) (Fin r) ℝ) * A) = loraMerged W scale B A := by
  have hBA : (B * (G : Matrix (Fin r) (Fin r) ℝ)) * ((↑G⁻¹ : Matrix (Fin r) (Fin r) ℝ) * A) =
      B * A := lora_gl_gauge_invariant B A G
  constructor
  · unfold loraDelta; rw [hBA]
  · unfold loraMerged loraDelta; rw [hBA]

theorem loraMerged_aspect_rescale_invariant {p r n : ℕ} (W : Matrix (Fin p) (Fin n) ℝ) (scale : ℝ)
    (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) {s : ℝ} (hs : s ≠ 0) :
    loraDelta scale (s • B) (s⁻¹ • A) = loraDelta scale B A ∧
      loraMerged W scale (s • B) (s⁻¹ • A) = loraMerged W scale B A := by
  have hBA : (s • B) * (s⁻¹ • A) = B * A := by
    rw [Matrix.smul_mul, Matrix.mul_smul, smul_smul, mul_inv_cancel₀ hs, one_smul]
  exact ⟨by unfold loraDelta; rw [hBA], by unfold loraMerged loraDelta; rw [hBA]⟩

theorem symBilinearMatrix_add_Wd {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd ΔWd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ) :
    symBilinearMatrix Wg Wu (Wd + ΔWd) v = symBilinearMatrix Wg Wu Wd v + symBilinearMatrix Wg Wu ΔWd v := by
  ext a b
  simp only [symBilinearMatrix, Matrix.of_apply, Matrix.add_apply]
  rw [← mul_add, ← Finset.sum_add_distrib]
  congr 1
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [← add_mul, ← Finset.sum_add_distrib]
  congr 1
  refine Finset.sum_congr rfl fun r _ => by ring

/-- **Exact Rank-`r` `W_down` LoRA Shift of the Symmetric Bilinear Interaction Matrix:**
`H_v(W_g, W_u, W_d + α B A) = H_v(W_g, W_u, W_d) + α • H_{Bᵀ v}(W_g, W_u, A)`. -/
theorem symBilinearMatrix_loraWd_shift {m n p r : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (scale : ℝ)
    (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin m) ℝ) (v : Fin p → ℝ) :
    symBilinearMatrix Wg Wu (loraMerged Wd scale B A) v =
      symBilinearMatrix Wg Wu Wd v + scale • symBilinearMatrix Wg Wu A (Bᵀ.mulVec v) := by
  unfold loraMerged
  rw [symBilinearMatrix_add_Wd]
  congr 1
  ext a b
  simp only [symBilinearMatrix, loraDelta, Matrix.of_apply, Matrix.smul_apply, smul_eq_mul,
    Matrix.mul_apply, Matrix.mulVec, dotProduct, Matrix.transpose_apply]
  have hcoeff : ∀ i : Fin m,
      ∑ r' : Fin p, v r' * (scale * ∑ k : Fin r, B r' k * A k i) =
        scale * ∑ k : Fin r, (∑ r' : Fin p, B r' k * v r') * A k i := by
    intro i
    calc
      ∑ r' : Fin p, v r' * (scale * ∑ k : Fin r, B r' k * A k i)
        = ∑ r' : Fin p, ∑ k : Fin r, scale * (B r' k * v r' * A k i) := by
          refine Finset.sum_congr rfl fun r' _ => ?_
          rw [← mul_assoc, Finset.mul_sum]
          refine Finset.sum_congr rfl fun k _ => by ring
      _ = ∑ k : Fin r, ∑ r' : Fin p, scale * (B r' k * v r' * A k i) := Finset.sum_comm
      _ = scale * ∑ k : Fin r, ∑ r' : Fin p, (B r' k * v r') * A k i := by
          rw [Finset.mul_sum]
          refine Finset.sum_congr rfl fun k _ => (Finset.mul_sum _ _ _).symm
      _ = scale * ∑ k : Fin r, (∑ r' : Fin p, B r' k * v r') * A k i := by
          congr 1
          refine Finset.sum_congr rfl fun k _ => (Finset.sum_mul _ _ _).symm
  simp_rw [hcoeff]
  calc
    (1 / 2 : ℝ) * ∑ i : Fin m,
        (scale * ∑ k : Fin r, (∑ r' : Fin p, B r' k * v r') * A k i) *
          (Wg i a * Wu i b + Wu i a * Wg i b)
      = (1 / 2 : ℝ) * (scale * ∑ i : Fin m,
          (∑ k : Fin r, (∑ r' : Fin p, B r' k * v r') * A k i) *
            (Wg i a * Wu i b + Wu i a * Wg i b)) := by
        congr 1
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun i _ => by ring
    _ = scale * ((1 / 2 : ℝ) * ∑ i : Fin m,
          (∑ k : Fin r, (∑ r' : Fin p, B r' k * v r') * A k i) *
            (Wg i a * Wu i b + Wu i a * Wg i b)) := by ring

/-- **White-Box LoRA Firewall Theorem (`v ∈ ker(Bᵀ)`):**
for any readout direction `v ⊥ range(B)`, a rank-`r` `W_down` LoRA `(B, A)` leaves the symmetric
bilinear matrix, the full GLU readout, and the antipodal even-part readout identically invariant. -/
theorem symBilinearMatrix_loraWd_firewall {m n p r : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (scale : ℝ)
    (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin m) ℝ)
    {v : Fin p → ℝ} (hker : Bᵀ.mulVec v = 0) :
    symBilinearMatrix Wg Wu (loraMerged Wd scale B A) v = symBilinearMatrix Wg Wu Wd v ∧
      (∀ (ψ : ℝ → ℝ) (x : Fin n → ℝ),
        dotProduct v (gluMatrix ψ Wg Wu (loraMerged Wd scale B A) x) =
          dotProduct v (gluMatrix ψ Wg Wu Wd x)) ∧
      (∀ (ψ : ℝ → ℝ), UnitSumGate ψ → ∀ x : Fin n → ℝ,
        dotProduct v (gluMatrix ψ Wg Wu (loraMerged Wd scale B A) x +
            gluMatrix ψ Wg Wu (loraMerged Wd scale B A) (-x)) =
          dotProduct v (gluMatrix ψ Wg Wu Wd x + gluMatrix ψ Wg Wu Wd (-x))) := by
  have hzero : symBilinearMatrix Wg Wu A (0 : Fin r → ℝ) = 0 := by
    ext a b; simp [symBilinearMatrix]
  have hsym : symBilinearMatrix Wg Wu (loraMerged Wd scale B A) v = symBilinearMatrix Wg Wu Wd v := by
    rw [symBilinearMatrix_loraWd_shift, hker, hzero, smul_zero, add_zero]
  have hfull : ∀ (ψ : ℝ → ℝ) (x : Fin n → ℝ),
      dotProduct v (gluMatrix ψ Wg Wu (loraMerged Wd scale B A) x) =
        dotProduct v (gluMatrix ψ Wg Wu Wd x) := by
    intro ψ x; unfold gluMatrix; exact (loraDelta_orth_readout_zero Wd scale B A hker _).2
  refine ⟨hsym, hfull, ?_⟩
  intro ψ hψ x
  rw [dotProduct_gluMatrix_even_eq_symBilinearMatrix hψ,
    dotProduct_gluMatrix_even_eq_symBilinearMatrix hψ, hsym]

/-- Multi-adapter `W_down` symmetric bilinear superposition with zero cross-terms. -/
theorem symBilinearMatrix_lora_multiAdapter_Wd_superposition {K : Type*} {m n p r : ℕ}
    (s : Finset K) (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (scale : K → ℝ) (B : K → Matrix (Fin p) (Fin r) ℝ) (A : K → Matrix (Fin r) (Fin m) ℝ)
    (v : Fin p → ℝ) :
    symBilinearMatrix Wg Wu (loraMultiMerged s Wd scale B A) v =
      symBilinearMatrix Wg Wu Wd v + ∑ k ∈ s, scale k • symBilinearMatrix Wg Wu (A k) ((B k)ᵀ.mulVec v) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp [loraMultiMerged]
  | @insert k s hks ih =>
    have hmerge :
        loraMultiMerged (insert k s) Wd scale B A =
          loraMerged (loraMultiMerged s Wd scale B A) (scale k) (B k) (A k) := by
      unfold loraMultiMerged loraMerged; rw [Finset.sum_insert hks]; abel
    rw [hmerge, symBilinearMatrix_loraWd_shift, ih, Finset.sum_insert hks]; abel

theorem symBilinearMatrix_add_Wu {m n p : ℕ} (Wg Wu ΔWu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ) :
    symBilinearMatrix Wg (Wu + ΔWu) Wd v = symBilinearMatrix Wg Wu Wd v + symBilinearMatrix Wg ΔWu Wd v := by
  ext a b
  simp only [symBilinearMatrix, Matrix.of_apply, Matrix.add_apply]
  rw [← mul_add, ← Finset.sum_add_distrib]
  congr 1
  refine Finset.sum_congr rfl fun i _ => by ring

theorem symBilinearMatrix_add_Wg {m n p : ℕ} (Wg ΔWg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ) :
    symBilinearMatrix (Wg + ΔWg) Wu Wd v = symBilinearMatrix Wg Wu Wd v + symBilinearMatrix ΔWg Wu Wd v := by
  ext a b
  simp only [symBilinearMatrix, Matrix.of_apply, Matrix.add_apply]
  rw [← mul_add, ← Finset.sum_add_distrib]
  congr 1
  refine Finset.sum_congr rfl fun i _ => by ring

theorem symBilinearMatrix_add_Wg_Wu {m n p : ℕ} (Wg ΔWg Wu ΔWu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ) :
    symBilinearMatrix (Wg + ΔWg) (Wu + ΔWu) Wd v =
      symBilinearMatrix Wg Wu Wd v + symBilinearMatrix ΔWg Wu Wd v +
        symBilinearMatrix Wg ΔWu Wd v + symBilinearMatrix ΔWg ΔWu Wd v := by
  rw [symBilinearMatrix_add_Wg, symBilinearMatrix_add_Wu, symBilinearMatrix_add_Wu]; abel

theorem symBilinearMatrix_loraWu_kerA_invariant {m n p r : ℕ}
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (scale : ℝ) (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (v : Fin p → ℝ) {x : Fin n → ℝ} (hker : A.mulVec x = 0) :
    dotProduct x ((symBilinearMatrix Wg (loraMerged Wu scale B A) Wd v).mulVec x) =
        dotProduct x ((symBilinearMatrix Wg Wu Wd v).mulVec x) ∧
      ∀ ψ : ℝ → ℝ, gluMatrix ψ Wg (loraMerged Wu scale B A) Wd x = gluMatrix ψ Wg Wu Wd x := by
  have hWu : (loraMerged Wu scale B A).mulVec x = Wu.mulVec x := loraMerged_preserves_kerA Wu scale B A hker
  constructor
  · rw [← dotProduct_bilinearMatrix_eq_symBilinearMatrix, ← dotProduct_bilinearMatrix_eq_symBilinearMatrix]
    unfold bilinearMatrix; rw [hWu]
  · intro ψ; unfold gluMatrix; rw [hWu]

theorem symBilinearMatrix_loraWg_kerA_invariant {m n p r : ℕ}
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (scale : ℝ) (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (v : Fin p → ℝ) {x : Fin n → ℝ} (hker : A.mulVec x = 0) :
    dotProduct x ((symBilinearMatrix (loraMerged Wg scale B A) Wu Wd v).mulVec x) =
        dotProduct x ((symBilinearMatrix Wg Wu Wd v).mulVec x) ∧
      ∀ ψ : ℝ → ℝ, gluMatrix ψ (loraMerged Wg scale B A) Wu Wd x = gluMatrix ψ Wg Wu Wd x := by
  have hWg : (loraMerged Wg scale B A).mulVec x = Wg.mulVec x := loraMerged_preserves_kerA Wg scale B A hker
  constructor
  · rw [← dotProduct_bilinearMatrix_eq_symBilinearMatrix, ← dotProduct_bilinearMatrix_eq_symBilinearMatrix]
    unfold bilinearMatrix; rw [hWg]
  · intro ψ; unfold gluMatrix; rw [hWg]

theorem sequential_lora_exact_expansion {p q n r₁ r₂ : ℕ}
    (W₂ : Matrix (Fin p) (Fin q) ℝ) (W₁ : Matrix (Fin q) (Fin n) ℝ)
    (α₂ α₁ : ℝ) (B₂ : Matrix (Fin p) (Fin r₂) ℝ) (A₂ : Matrix (Fin r₂) (Fin q) ℝ)
    (B₁ : Matrix (Fin q) (Fin r₁) ℝ) (A₁ : Matrix (Fin r₁) (Fin n) ℝ) :
    loraMerged W₂ α₂ B₂ A₂ * loraMerged W₁ α₁ B₁ A₁ =
      W₂ * W₁ + loraDelta α₂ B₂ A₂ * W₁ + W₂ * loraDelta α₁ B₁ A₁ +
        (α₂ * α₁) • (B₂ * (A₂ * B₁) * A₁) := by
  unfold loraMerged loraDelta
  rw [Matrix.add_mul, Matrix.mul_add, Matrix.mul_add]
  simp only [Matrix.smul_mul, Matrix.mul_smul, smul_smul, Matrix.mul_assoc]
  rw [mul_comm α₁ α₂]; abel

theorem sequential_lora_zero_cross_interference {p q n r₁ r₂ : ℕ}
    (W₂ : Matrix (Fin p) (Fin q) ℝ) (W₁ : Matrix (Fin q) (Fin n) ℝ)
    (α₂ α₁ : ℝ) (B₂ : Matrix (Fin p) (Fin r₂) ℝ) (A₂ : Matrix (Fin r₂) (Fin q) ℝ)
    (B₁ : Matrix (Fin q) (Fin r₁) ℝ) (A₁ : Matrix (Fin r₁) (Fin n) ℝ)
    (horth : A₂ * B₁ = 0) :
    loraMerged W₂ α₂ B₂ A₂ * loraMerged W₁ α₁ B₁ A₁ =
      W₂ * W₁ + loraDelta α₂ B₂ A₂ * W₁ + W₂ * loraDelta α₁ B₁ A₁ := by
  rw [sequential_lora_exact_expansion, horth, Matrix.mul_zero, Matrix.zero_mul, smul_zero, add_zero]

theorem orthogonal_adapter_pythagorean_output_norm {p n r₁ r₂ : ℕ}
    (W : Matrix (Fin p) (Fin n) ℝ) (α₁ α₂ : ℝ)
    (B₁ : Matrix (Fin p) (Fin r₁) ℝ) (A₁ : Matrix (Fin r₁) (Fin n) ℝ)
    (B₂ : Matrix (Fin p) (Fin r₂) ℝ) (A₂ : Matrix (Fin r₂) (Fin n) ℝ)
    (horth : B₁ᵀ * B₂ = 0) (x : Fin n → ℝ) :
    let d₁ := (loraDelta α₁ B₁ A₁).mulVec x
    let d₂ := (loraDelta α₂ B₂ A₂).mulVec x
    dotProduct d₁ d₂ = 0 ∧
      dotProduct (d₁ + d₂) (d₁ + d₂) = dotProduct d₁ d₁ + dotProduct d₂ d₂ ∧
      (∀ c : Fin r₁ → ℝ,
        dotProduct (B₁.mulVec c) ((W + loraDelta α₁ B₁ A₁ + loraDelta α₂ B₂ A₂).mulVec x) =
          dotProduct (B₁.mulVec c) ((W + loraDelta α₁ B₁ A₁).mulVec x)) := by
  intro d₁ d₂
  have horth_vec : ∀ y₁ : Fin r₁ → ℝ, ∀ y₂ : Fin r₂ → ℝ,
      dotProduct (B₁.mulVec y₁) (B₂.mulVec y₂) = 0 := by
    intro y₁ y₂
    rw [dotProduct_comm, dotProduct_mulVec_eq_transpose, Matrix.mulVec_mulVec, horth,
      Matrix.zero_mulVec, zero_dotProduct]
  have hd_orth : dotProduct d₁ d₂ = 0 := by
    dsimp only [d₁, d₂]
    rw [loraDelta_mulVec, loraDelta_mulVec, smul_dotProduct, dotProduct_smul,
      horth_vec, smul_zero, smul_zero]
  have hpyth : dotProduct (d₁ + d₂) (d₁ + d₂) = dotProduct d₁ d₁ + dotProduct d₂ d₂ := by
    rw [add_dotProduct, dotProduct_add, dotProduct_add, hd_orth, dotProduct_comm d₂ d₁, hd_orth]; ring
  refine ⟨hd_orth, hpyth, ?_⟩
  intro c
  rw [Matrix.add_mulVec, dotProduct_add, loraDelta_mulVec, dotProduct_smul, horth_vec, smul_zero, add_zero]

theorem orthogonal_adapter_bilinear_disentanglement {m n p r₁ r₂ : ℕ}
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (α₁ α₂ : ℝ) (B₁ : Matrix (Fin p) (Fin r₁) ℝ) (A₁ : Matrix (Fin r₁) (Fin m) ℝ)
    (B₂ : Matrix (Fin p) (Fin r₂) ℝ) (A₂ : Matrix (Fin r₂) (Fin m) ℝ)
    (horth : B₂ᵀ * B₁ = 0) (c : Fin r₁ → ℝ) :
    symBilinearMatrix Wg Wu (Wd + loraDelta α₁ B₁ A₁ + loraDelta α₂ B₂ A₂) (B₁.mulVec c) =
      symBilinearMatrix Wg Wu (Wd + loraDelta α₁ B₁ A₁) (B₁.mulVec c) := by
  have hker : B₂ᵀ.mulVec (B₁.mulVec c) = 0 := by
    rw [Matrix.mulVec_mulVec, horth, Matrix.zero_mulVec]
  exact (symBilinearMatrix_loraWd_firewall Wg Wu (Wd + loraDelta α₁ B₁ A₁) α₂ B₂ A₂ hker).1

theorem frobSq_add_eq_trace {p n : ℕ} (M₁ M₂ : Matrix (Fin p) (Fin n) ℝ) :
    frobSq (M₁ + M₂) = frobSq M₁ + 2 * (M₁ᵀ * M₂).trace + frobSq M₂ := by
  unfold frobSq
  simp only [Matrix.add_apply, Matrix.trace, Matrix.diag_apply, Matrix.mul_apply,
    Matrix.transpose_apply]
  have hcross : ∑ i : Fin p, ∑ j : Fin n, 2 * (M₁ i j * M₂ i j) =
      2 * ∑ j : Fin n, ∑ i : Fin p, M₁ i j * M₂ i j := by
    rw [Finset.sum_comm, Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ => (Finset.mul_sum _ _ _).symm
  calc
    ∑ i : Fin p, ∑ j : Fin n, (M₁ i j + M₂ i j) ^ 2
      = ∑ i : Fin p, ∑ j : Fin n, (M₁ i j ^ 2 + 2 * (M₁ i j * M₂ i j) + M₂ i j ^ 2) := by
        refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring
    _ = (∑ i : Fin p, ∑ j : Fin n, M₁ i j ^ 2) +
          (∑ i : Fin p, ∑ j : Fin n, 2 * (M₁ i j * M₂ i j)) +
          (∑ i : Fin p, ∑ j : Fin n, M₂ i j ^ 2) := by
        simp only [Finset.sum_add_distrib]
    _ = (∑ i : Fin p, ∑ j : Fin n, M₁ i j ^ 2) +
          2 * (∑ j : Fin n, ∑ i : Fin p, M₁ i j * M₂ i j) +
          (∑ i : Fin p, ∑ j : Fin n, M₂ i j ^ 2) := by rw [hcross]

theorem orthogonal_adapter_frob_pythagorean_of_B {p n r₁ r₂ : ℕ}
    (α₁ α₂ : ℝ) (B₁ : Matrix (Fin p) (Fin r₁) ℝ) (A₁ : Matrix (Fin r₁) (Fin n) ℝ)
    (B₂ : Matrix (Fin p) (Fin r₂) ℝ) (A₂ : Matrix (Fin r₂) (Fin n) ℝ)
    (horth : B₁ᵀ * B₂ = 0) :
    frobSq (loraDelta α₁ B₁ A₁ + loraDelta α₂ B₂ A₂) =
      frobSq (loraDelta α₁ B₁ A₁) + frobSq (loraDelta α₂ B₂ A₂) := by
  rw [frobSq_add_eq_trace]
  have hprod : (loraDelta α₁ B₁ A₁)ᵀ * loraDelta α₂ B₂ A₂ = 0 := by
    unfold loraDelta
    rw [Matrix.transpose_smul, Matrix.transpose_mul, Matrix.smul_mul, Matrix.mul_smul, smul_smul]
    have hassoc : A₁ᵀ * B₁ᵀ * (B₂ * A₂) = A₁ᵀ * (B₁ᵀ * B₂) * A₂ := by simp only [Matrix.mul_assoc]
    rw [hassoc, horth, Matrix.mul_zero, Matrix.zero_mul, smul_zero]
  rw [hprod, Matrix.trace_zero, mul_zero, add_zero]

theorem orthogonal_adapter_frob_pythagorean_of_A {p n r₁ r₂ : ℕ}
    (α₁ α₂ : ℝ) (B₁ : Matrix (Fin p) (Fin r₁) ℝ) (A₁ : Matrix (Fin r₁) (Fin n) ℝ)
    (B₂ : Matrix (Fin p) (Fin r₂) ℝ) (A₂ : Matrix (Fin r₂) (Fin n) ℝ)
    (horth : A₁ * A₂ᵀ = 0) :
    frobSq (loraDelta α₁ B₁ A₁ + loraDelta α₂ B₂ A₂) =
      frobSq (loraDelta α₁ B₁ A₁) + frobSq (loraDelta α₂ B₂ A₂) := by
  rw [frobSq_add_eq_trace]
  have htr : ((loraDelta α₁ B₁ A₁)ᵀ * loraDelta α₂ B₂ A₂).trace = 0 := by
    rw [Matrix.trace_mul_comm]
    have hprod : loraDelta α₂ B₂ A₂ * (loraDelta α₁ B₁ A₁)ᵀ = 0 := by
      unfold loraDelta
      rw [Matrix.transpose_smul, Matrix.transpose_mul, Matrix.smul_mul, Matrix.mul_smul, smul_smul]
      have hA21 : A₂ * A₁ᵀ = 0 := by
        have := congrArg Matrix.transpose horth; simpa [Matrix.transpose_mul] using this
      have hassoc : B₂ * A₂ * (A₁ᵀ * B₁ᵀ) = B₂ * (A₂ * A₁ᵀ) * B₁ᵀ := by simp only [Matrix.mul_assoc]
      rw [hassoc, hA21, Matrix.mul_zero, Matrix.zero_mul, smul_zero]
    rw [hprod, Matrix.trace_zero]
  rw [htr, mul_zero, add_zero]

/-- **Rayleigh Spectral-Gap Top-Eigenvector Stability Under Bounded Perturbation:**
`1 - ⟨u₁, u'⟩² ≤ 2 ε / δ`. -/
theorem lora_spectral_gap_eigenvector_stability
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    {H ΔH : E →ₗ[ℝ] E} (hH : H.IsSymmetric) {n : ℕ} (hn : Module.finrank ℝ E = n)
    (i₀ : Fin n) {δ ε : ℝ} (hδ : 0 < δ)
    (hgap : ∀ i : Fin n, i ≠ i₀ → hH.eigenvalues hn i ≤ hH.eigenvalues hn i₀ - δ)
    (hΔ : ∀ x : E, |inner ℝ x (ΔH x)| ≤ ε * ‖x‖ ^ 2)
    {u' : E} (hu' : ‖u'‖ = 1)
    (hmax : inner ℝ (hH.eigenvectorBasis hn i₀) ((H + ΔH) (hH.eigenvectorBasis hn i₀)) ≤
      inner ℝ u' ((H + ΔH) u')) :
    let u₁ := hH.eigenvectorBasis hn i₀
    1 - (inner ℝ u₁ u') ^ 2 ≤ 2 * ε / δ := by
  intro u₁
  have hu₁_norm : ‖u₁‖ = 1 := (hH.eigenvectorBasis hn).orthonormal.1 i₀
  have hbase_ray : inner ℝ u₁ (H u₁) = hH.eigenvalues hn i₀ := by
    rw [hH.apply_eigenvectorBasis hn i₀, real_inner_smul_right, real_inner_self_eq_norm_sq, hu₁_norm]; simp
  have hΔu₁ : -ε ≤ inner ℝ u₁ (ΔH u₁) := by
    have h := (abs_le.mp (hΔ u₁)).1; rw [hu₁_norm, one_pow, mul_one] at h; exact h
  have hΔu' : inner ℝ u' (ΔH u') ≤ ε := by
    have h := (abs_le.mp (hΔ u')).2; rw [hu', one_pow, mul_one] at h; exact h
  have hdrop : hH.eigenvalues hn i₀ - inner ℝ u' (H u') ≤ 2 * ε := by
    have h1 : inner ℝ u₁ ((H + ΔH) u₁) = inner ℝ u₁ (H u₁) + inner ℝ u₁ (ΔH u₁) := by
      simp [LinearMap.add_apply, inner_add_right]
    have h2 : inner ℝ u' ((H + ΔH) u') = inner ℝ u' (H u') + inner ℝ u' (ΔH u') := by
      simp [LinearMap.add_apply, inner_add_right]
    rw [h1, h2, hbase_ray] at hmax; linarith
  have hray := (simple_top_eigenvalue_rayleigh_gap hH hn i₀ hδ hgap hu').1
  have hmul : δ * (1 - (inner ℝ u₁ u') ^ 2) ≤ 2 * ε := le_trans hray hdrop
  exact (le_div_iff₀' hδ).mpr hmul

/-- **Strict Top-Eigenvector Persistence Under Half-Gap Perturbation (`ε < δ / 2`).** -/
theorem lora_spectral_gap_persistence_half_gap
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    {H ΔH : E →ₗ[ℝ] E} (hH : H.IsSymmetric) {n : ℕ} (hn : Module.finrank ℝ E = n)
    (i₀ : Fin n) {δ ε : ℝ} (hδ : 0 < δ) (hhalf : 2 * ε < δ)
    (hgap : ∀ i : Fin n, i ≠ i₀ → hH.eigenvalues hn i ≤ hH.eigenvalues hn i₀ - δ)
    (hΔ : ∀ x : E, |inner ℝ x (ΔH x)| ≤ ε * ‖x‖ ^ 2)
    {u' : E} (hu' : ‖u'‖ = 1)
    (hmax : inner ℝ (hH.eigenvectorBasis hn i₀) ((H + ΔH) (hH.eigenvectorBasis hn i₀)) ≤
      inner ℝ u' ((H + ΔH) u')) :
    let u₁ := hH.eigenvectorBasis hn i₀
    0 < 1 - 2 * ε / δ ∧
      1 - 2 * ε / δ ≤ (inner ℝ u₁ u') ^ 2 ∧
      inner ℝ u₁ u' ≠ 0 ∧
      ∃ s : ℝ, (s = 1 ∨ s = -1) ∧ ‖s • u' - u₁‖ ^ 2 ≤ 4 * ε / δ := by
  intro u₁
  have hstab := lora_spectral_gap_eigenvector_stability hH hn i₀ hδ hgap hΔ hu' hmax
  have hdiv_lt : 2 * ε / δ < 1 := (div_lt_one hδ).mpr hhalf
  have hpos : 0 < 1 - 2 * ε / δ := sub_pos.mpr hdiv_lt
  have hsq_ge : 1 - 2 * ε / δ ≤ (inner ℝ u₁ u') ^ 2 := by linarith
  have hne0 : inner ℝ u₁ u' ≠ 0 := by
    intro h0; rw [h0, zero_pow two_ne_zero] at hsq_ge; linarith
  have hu₁_norm : ‖u₁‖ = 1 := (hH.eigenvectorBasis hn).orthonormal.1 i₀
  have hcs : |inner ℝ u₁ u'| ≤ 1 := by
    have h := abs_real_inner_le_norm u₁ u'; rwa [hu₁_norm, hu', mul_one] at h
  let s : ℝ := if 0 ≤ inner ℝ u₁ u' then 1 else -1
  have hs_cases : s = 1 ∨ s = -1 := by dsimp only [s]; split_ifs <;> simp
  have hs_abs : |s| = 1 := by rcases hs_cases with h | h <;> simp [h]
  have hs_inner : s * inner ℝ u₁ u' = |inner ℝ u₁ u'| := by
    dsimp only [s]
    split_ifs with h
    · rw [one_mul, abs_of_nonneg h]
    · rw [neg_one_mul, abs_of_neg (lt_of_not_ge h)]
  have hdist : ‖s • u' - u₁‖ ^ 2 ≤ 4 * ε / δ := by
    have heq : ‖s • u' - u₁‖ ^ 2 = 2 * (1 - |inner ℝ u₁ u'|) := by
      rw [norm_sub_sq_real, norm_smul, Real.norm_eq_abs, hs_abs, hu', hu₁_norm,
        real_inner_smul_left, real_inner_comm u₁ u', hs_inner]; ring
    have hineq : 1 - |inner ℝ u₁ u'| ≤ 1 - (inner ℝ u₁ u') ^ 2 := by
      have hnn : 0 ≤ |inner ℝ u₁ u'| := abs_nonneg _
      have hsq : |inner ℝ u₁ u'| ^ 2 = (inner ℝ u₁ u') ^ 2 := sq_abs _
      nlinarith
    rw [heq]
    have h4 : 2 * (2 * ε / δ) = 4 * ε / δ := by ring
    linarith
  exact ⟨hpos, hsq_ge, hne0, s, hs_cases, hdist⟩

/-- **Zero Eigenvector Drift Under the LoRA Firewall (`ΔH = 0`).** -/
theorem lora_firewall_zero_eigenvector_drift
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    {H : E →ₗ[ℝ] E} (hH : H.IsSymmetric) {n : ℕ} (hn : Module.finrank ℝ E = n)
    (i₀ : Fin n) {δ : ℝ} (hδ : 0 < δ)
    (hgap : ∀ i : Fin n, i ≠ i₀ → hH.eigenvalues hn i ≤ hH.eigenvalues hn i₀ - δ)
    {u' : E} (hu' : ‖u'‖ = 1)
    (hmax : inner ℝ (hH.eigenvectorBasis hn i₀) (H (hH.eigenvectorBasis hn i₀)) ≤
      inner ℝ u' (H u')) :
    u' = hH.eigenvectorBasis hn i₀ ∨ u' = -(hH.eigenvectorBasis hn i₀) := by
  have hΔ : ∀ x : E, |inner ℝ x ((0 : E →ₗ[ℝ] E) x)| ≤ 0 * ‖x‖ ^ 2 := fun x => by simp
  have hmax' : inner ℝ (hH.eigenvectorBasis hn i₀) ((H + 0) (hH.eigenvectorBasis hn i₀)) ≤
      inner ℝ u' ((H + 0) u') := by simpa using hmax
  have hstab := lora_spectral_gap_eigenvector_stability hH hn i₀ hδ hgap hΔ hu' hmax'
  simp only [mul_zero, zero_div] at hstab
  have hray := (simple_top_eigenvalue_rayleigh_gap hH hn i₀ hδ hgap hu').2
  have htop : inner ℝ (hH.eigenvectorBasis hn i₀) (H (hH.eigenvectorBasis hn i₀)) =
      hH.eigenvalues hn i₀ := by
    rw [hH.apply_eigenvectorBasis hn i₀, real_inner_smul_right, real_inner_self_eq_norm_sq,
      (hH.eigenvectorBasis hn).orthonormal.1 i₀]; simp
  have hle_top : inner ℝ u' (H u') ≤ hH.eigenvalues hn i₀ := by
    have h1 := (simple_top_eigenvalue_rayleigh_gap hH hn i₀ hδ hgap hu').1
    have hcs : |inner ℝ (hH.eigenvectorBasis hn i₀) u'| ≤ 1 := by
      have h := abs_real_inner_le_norm (hH.eigenvectorBasis hn i₀) u'
      rwa [(hH.eigenvectorBasis hn).orthonormal.1 i₀, hu', mul_one] at h
    have hsq_le : (inner ℝ (hH.eigenvectorBasis hn i₀) u') ^ 2 ≤ 1 := by
      have : |inner ℝ (hH.eigenvectorBasis hn i₀) u'| ^ 2 ≤ 1 ^ 2 :=
        sq_le_sq' (by linarith [abs_nonneg (inner ℝ (hH.eigenvectorBasis hn i₀) u')]) hcs
      simpa [sq_abs] using this
    nlinarith
  exact hray.mp (le_antisymm hle_top (by linarith))

/-- **Weyl-Style Perturbed Orthogonal Gap Persistence (`ε < δ / 2`).** -/
theorem lora_perturbed_top_eigenvalue_gap_persists
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    {H ΔH : E →ₗ[ℝ] E} (hH : H.IsSymmetric) {n : ℕ} (hn : Module.finrank ℝ E = n)
    (i₀ : Fin n) {δ ε : ℝ} (hδ : 0 < δ) (hhalf : 2 * ε < δ)
    (hgap : ∀ i : Fin n, i ≠ i₀ → hH.eigenvalues hn i ≤ hH.eigenvalues hn i₀ - δ)
    (hΔ : ∀ x : E, |inner ℝ x (ΔH x)| ≤ ε * ‖x‖ ^ 2)
    {z : E} (hz : ‖z‖ = 1) (horth : inner ℝ (hH.eigenvectorBasis hn i₀) z = 0) :
    let u₁ := hH.eigenvectorBasis hn i₀
    inner ℝ z ((H + ΔH) z) + (δ - 2 * ε) ≤ inner ℝ u₁ ((H + ΔH) u₁) ∧
      inner ℝ z ((H + ΔH) z) < inner ℝ u₁ ((H + ΔH) u₁) := by
  intro u₁
  have hu₁_norm : ‖u₁‖ = 1 := (hH.eigenvectorBasis hn).orthonormal.1 i₀
  have hbase_ray : inner ℝ u₁ (H u₁) = hH.eigenvalues hn i₀ := by
    rw [hH.apply_eigenvectorBasis hn i₀, real_inner_smul_right, real_inner_self_eq_norm_sq, hu₁_norm]; simp
  have hz_ray := (simple_top_eigenvalue_rayleigh_gap hH hn i₀ hδ hgap hz).1
  rw [horth, zero_pow two_ne_zero, sub_zero, mul_one] at hz_ray
  have hΔu₁ : -ε ≤ inner ℝ u₁ (ΔH u₁) := by
    have h := (abs_le.mp (hΔ u₁)).1; rw [hu₁_norm, one_pow, mul_one] at h; exact h
  have hΔz : inner ℝ z (ΔH z) ≤ ε := by
    have h := (abs_le.mp (hΔ z)).2; rw [hz, one_pow, mul_one] at h; exact h
  have h1 : inner ℝ u₁ ((H + ΔH) u₁) = inner ℝ u₁ (H u₁) + inner ℝ u₁ (ΔH u₁) := by
    simp [LinearMap.add_apply, inner_add_right]
  have h2 : inner ℝ z ((H + ΔH) z) = inner ℝ z (H z) + inner ℝ z (ΔH z) := by
    simp [LinearMap.add_apply, inner_add_right]
  rw [h1, h2, hbase_ray]
  exact ⟨by linarith, by linarith⟩

end LoRAMergedCircuitInvariance

/-! ## Section 7: `SwiGLU` Task-Arithmetic `λ = -1` Paradox, Slot Algebra & Cross-Adapter Firewall -/

section TaskArithmeticAndCrossAdapterFirewall

/-- **The `SwiGLU` Task-Negation (`λ = -1`) Quadratic Doubling & Sign-Inversion Paradox:**
proves both the `+2 wd (dwg x)(dwu x)` bilinear negation defect and the exact nonlinear `siluReal`
sign-inversion failure (`f(0) = 0`, `f(1) > 0`, and `f(-1) > 0`). -/
theorem swiglu_task_arithmetic_negation_paradox
    (wd wg₀ wu₀ dwg dwu x : ℝ) :
    (let Q : ℝ → ℝ := fun lam => wd * ((wg₀ + lam * dwg) * x) * ((wu₀ + lam * dwu) * x)
     Q (-1) - (Q 0 + (-1) * (Q 1 - Q 0)) = 2 * wd * (dwg * x) * (dwu * x)) ∧
    (let f : ℝ → ℝ := fun lam => siluReal (lam * 2) * (lam * 1)
     f 0 = 0 ∧ 0 < f 1 ∧ 0 < f (-1)) := by
  refine ⟨?_, ?_⟩
  · dsimp only; ring
  · dsimp only; unfold siluReal
    refine ⟨?_, ?_, ?_⟩
    · norm_num
    · have hexp_pos : 0 < 1 + Real.exp (-(1 * 2 : ℝ)) := by linarith [Real.exp_pos (-(1 * 2 : ℝ))]
      have hrew : (1 * 2 : ℝ) / (1 + Real.exp (-(1 * 2 : ℝ))) * (1 * 1) =
          2 / (1 + Real.exp (-(1 * 2 : ℝ))) := by ring
      rw [hrew]; exact div_pos (by norm_num) hexp_pos
    · have hexp2_pos : 0 < 1 + Real.exp 2 := by linarith [Real.exp_pos 2]
      have hneg : -(-1 * 2 : ℝ) = 2 := by ring
      rw [hneg]
      have hrew : (-1 * 2 : ℝ) / (1 + Real.exp 2) * (-1 * 1) = 2 / (1 + Real.exp 2) := by ring
      rw [hrew]; exact div_pos (by norm_num) hexp2_pos

/-- **Exact Multi-Task Bilinear Self-Curvature & Cross-Task Interference:**
decomposes `Q(W₀ + ∑_e λ_e Δ_e) - (Q(W₀) + ∑_e λ_e (Q(W₀ + Δ_e) - Q(W₀)))` into `λ_e(λ_e - 1)`
self-curvature plus `λ_a λ_b` (`b ≠ a`) pairwise task cross-talk. -/
theorem multi_task_bilinear_cross_interference_exact
    {E_cnt n : ℕ}
    (lam : Fin E_cnt → ℝ) (wd : ℝ)
    (wg₀ wu₀ : Fin n → ℝ) (dwg dwu : Fin E_cnt → Fin n → ℝ) (x : Fin n → ℝ) :
    let Q_merge : ℝ := wd * vecDot (fun j => wg₀ j + ∑ e : Fin E_cnt, lam e * dwg e j) x *
      vecDot (fun j => wu₀ j + ∑ e : Fin E_cnt, lam e * dwu e j) x
    let Q_zero : ℝ := wd * vecDot wg₀ x * vecDot wu₀ x
    let Q_single : Fin E_cnt → ℝ := fun e =>
      wd * vecDot (fun j => wg₀ j + dwg e j) x * vecDot (fun j => wu₀ j + dwu e j) x
    Q_merge - (Q_zero + ∑ e : Fin E_cnt, lam e * (Q_single e - Q_zero)) =
      (∑ e : Fin E_cnt, lam e * (lam e - 1) * (wd * vecDot (dwg e) x * vecDot (dwu e) x)) +
        ∑ a : Fin E_cnt, ∑ b ∈ Finset.univ.filter (fun b => b ≠ a),
          lam a * lam b * (wd * vecDot (dwg a) x * vecDot (dwu b) x) := by
  intro Q_merge Q_zero Q_single
  have hdot_add_sum : ∀ (w₀ : Fin n → ℝ) (dw : Fin E_cnt → Fin n → ℝ),
      vecDot (fun j => w₀ j + ∑ e : Fin E_cnt, lam e * dw e j) x =
        vecDot w₀ x + ∑ e : Fin E_cnt, lam e * vecDot (dw e) x := by
    intro w₀ dw
    unfold vecDot
    simp_rw [add_mul, Finset.sum_add_distrib, Finset.sum_mul]
    congr 1
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun e _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ => by ring
  have hdot_add_one : ∀ (w₀ w₁ : Fin n → ℝ),
      vecDot (fun j => w₀ j + w₁ j) x = vecDot w₀ x + vecDot w₁ x := by
    intro w₀ w₁; unfold vecDot; simp_rw [add_mul, Finset.sum_add_distrib]
  let g₀ : ℝ := vecDot wg₀ x
  let u₀ : ℝ := vecDot wu₀ x
  let dg : Fin E_cnt → ℝ := fun e => vecDot (dwg e) x
  let du : Fin E_cnt → ℝ := fun e => vecDot (dwu e) x
  have hQm : Q_merge = wd * (g₀ + ∑ a : Fin E_cnt, lam a * dg a) * (u₀ + ∑ b : Fin E_cnt, lam b * du b) := by
    dsimp [Q_merge, g₀, u₀, dg, du]; rw [hdot_add_sum wg₀ dwg, hdot_add_sum wu₀ dwu]
  have hQs : ∀ e : Fin E_cnt, Q_single e - Q_zero =
      wd * g₀ * du e + wd * dg e * u₀ + wd * dg e * du e := by
    intro e; dsimp [Q_single, Q_zero, g₀, u₀, dg, du]
    rw [hdot_add_one wg₀ (dwg e), hdot_add_one wu₀ (dwu e)]; ring
  have hdouble :
      wd * (∑ a : Fin E_cnt, lam a * dg a) * (∑ b : Fin E_cnt, lam b * du b) =
        (∑ a : Fin E_cnt, (lam a) ^ 2 * (wd * dg a * du a)) +
          ∑ a : Fin E_cnt, ∑ b ∈ Finset.univ.filter (fun b => b ≠ a),
            lam a * lam b * (wd * dg a * du b) := by
    rw [mul_assoc, Finset.sum_mul, Finset.mul_sum]
    have hinner : ∀ a : Fin E_cnt,
        wd * (lam a * dg a * ∑ b : Fin E_cnt, lam b * du b) =
          (lam a) ^ 2 * (wd * dg a * du a) +
            ∑ b ∈ Finset.univ.filter (fun b => b ≠ a), lam a * lam b * (wd * dg a * du b) := by
      intro a
      rw [Finset.mul_sum, Finset.mul_sum]
      have hsp := (Finset.sum_filter_add_sum_filter_not (Finset.univ : Finset (Fin E_cnt))
        (fun b : Fin E_cnt => b ≠ a)
        (fun b => wd * (lam a * dg a * (lam b * du b)))).symm
      rw [hsp]
      have hnot : Finset.univ.filter (fun b : Fin E_cnt => ¬(b ≠ a)) = {a} := by ext b; simp
      rw [hnot, Finset.sum_singleton]
      have hd1 : wd * (lam a * dg a * (lam a * du a)) = (lam a) ^ 2 * (wd * dg a * du a) := by ring
      have hd2 : (∑ b ∈ Finset.univ.filter (fun b => b ≠ a), wd * (lam a * dg a * (lam b * du b))) =
          ∑ b ∈ Finset.univ.filter (fun b => b ≠ a), lam a * lam b * (wd * dg a * du b) :=
        Finset.sum_congr rfl fun b _ => by ring
      linarith
    simp_rw [hinner, Finset.sum_add_distrib]
  have hlin_expand :
      Q_merge = Q_zero +
        (∑ e : Fin E_cnt, lam e * (wd * g₀ * du e)) +
        (∑ e : Fin E_cnt, lam e * (wd * dg e * u₀)) +
        wd * (∑ a : Fin E_cnt, lam a * dg a) * (∑ b : Fin E_cnt, lam b * du b) := by
    rw [hQm]; dsimp [Q_zero, g₀, u₀]
    have h1 : wd * g₀ * (∑ b : Fin E_cnt, lam b * du b) =
        ∑ e : Fin E_cnt, lam e * (wd * g₀ * du e) := by
      rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun e _ => by ring
    have h2 : wd * (∑ a : Fin E_cnt, lam a * dg a) * u₀ =
        ∑ e : Fin E_cnt, lam e * (wd * dg e * u₀) := by
      rw [mul_right_comm, Finset.mul_sum]; exact Finset.sum_congr rfl fun e _ => by ring
    linarith
  have hsingle_sum :
      (∑ e : Fin E_cnt, lam e * (Q_single e - Q_zero)) =
        (∑ e : Fin E_cnt, lam e * (wd * g₀ * du e)) +
        (∑ e : Fin E_cnt, lam e * (wd * dg e * u₀)) +
        (∑ e : Fin E_cnt, lam e * (wd * dg e * du e)) := by
    simp_rw [hQs, mul_add, Finset.sum_add_distrib]
  have hself_diff :
      (∑ e : Fin E_cnt, (lam e) ^ 2 * (wd * dg e * du e)) -
        (∑ e : Fin E_cnt, lam e * (wd * dg e * du e)) =
        ∑ e : Fin E_cnt, lam e * (lam e - 1) * (wd * dg e * du e) := by
    rw [← Finset.sum_sub_distrib]; exact Finset.sum_congr rfl fun e _ => by ring
  dsimp [dg, du] at hdouble hlin_expand hsingle_sum hself_diff
  linarith

/-- **All-`λ` Exact Linear Slot-Compiled Task Algebra:**
compiling `E` tasks into pairwise disjoint vacated slot blocks `S_slot e` and scaling only the
linear readout columns `Wd_m[:, i] = λ_e Wd_e[:, i]` restores exact linearity across all `λ ∈ ℝ^E`. -/
theorem slot_compiled_task_algebra_exact_all_real_lambda
    {E_cnt k n m : ℕ}
    (S_slot : Fin E_cnt → Finset (Fin k))
    (hdisj : ∀ a b : Fin E_cnt, a ≠ b → Disjoint (S_slot a) (S_slot b))
    (lam : Fin E_cnt → ℝ)
    (Wg₀ Wu₀ : Fin k → Fin n → ℝ) (Wd₀ : Fin m → Fin k → ℝ)
    (Wg_e Wu_e : Fin E_cnt → Fin k → Fin n → ℝ) (Wd_e : Fin E_cnt → Fin m → Fin k → ℝ)
    (Wg_m Wu_m : Fin k → Fin n → ℝ) (Wd_m : Fin m → Fin k → ℝ)
    (hkept : ∀ i : Fin k, (∀ e : Fin E_cnt, i ∉ S_slot e) →
      Wg_m i = Wg₀ i ∧ Wu_m i = Wu₀ i ∧ ∀ o : Fin m, Wd_m o i = Wd₀ o i)
    (hslot : ∀ (e : Fin E_cnt) (i : Fin k), i ∈ S_slot e →
      Wg_m i = Wg_e e i ∧ Wu_m i = Wu_e e i ∧ ∀ o : Fin m, Wd_m o i = lam e * Wd_e e o i)
    (x : Fin n → ℝ) (o : Fin m) :
    (∑ i : Fin k, Wd_m o i * (siluReal (vecDot (Wg_m i) x) * vecDot (Wu_m i) x)) =
      (∑ i ∈ Finset.univ.filter (fun i : Fin k => ∀ e : Fin E_cnt, i ∉ S_slot e),
        Wd₀ o i * (siluReal (vecDot (Wg₀ i) x) * vecDot (Wu₀ i) x)) +
      ∑ e : Fin E_cnt, lam e *
        (∑ i ∈ S_slot e, Wd_e e o i * (siluReal (vecDot (Wg_e e i) x) * vecDot (Wu_e e i) x)) := by
  let term_m : Fin k → ℝ := fun i => Wd_m o i * (siluReal (vecDot (Wg_m i) x) * vecDot (Wu_m i) x)
  have hsp := (Finset.sum_filter_add_sum_filter_not (Finset.univ : Finset (Fin k))
    (fun i : Fin k => ∀ e : Fin E_cnt, i ∉ S_slot e) term_m).symm
  change ∑ i : Fin k, term_m i = _
  rw [hsp]
  congr 1
  · refine Finset.sum_congr rfl fun i hi => ?_
    have hnot : ∀ e : Fin E_cnt, i ∉ S_slot e := (Finset.mem_filter.mp hi).2
    rcases hkept i hnot with ⟨hg, hu, hd⟩
    dsimp [term_m]; rw [hg, hu, hd o]
  · have hbiUnion_eq :
        Finset.univ.filter (fun i : Fin k => ¬(∀ e : Fin E_cnt, i ∉ S_slot e)) =
          (Finset.univ : Finset (Fin E_cnt)).biUnion S_slot := by
      ext i; simp
    rw [hbiUnion_eq]
    have hpw : Set.PairwiseDisjoint (↑(Finset.univ : Finset (Fin E_cnt))) S_slot :=
      fun a _ b _ hab => hdisj a b hab
    rw [Finset.sum_biUnion hpw]
    refine Finset.sum_congr rfl fun e _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun i hi => ?_
    rcases hslot e i hi with ⟨hg, hu, hd⟩
    dsimp [term_m]; rw [hg, hu, hd o]; ring

/-- **Frobenius-Orthogonal Adapters Still Jailbreak `SwiGLU` Refusal:**
even with `⟨wg_s, wg_c⟩ = ⟨wu_s, wu_c⟩ = ⟨wd_s, wd_c⟩ = 0` and zero standalone `C` output,
combining `S + C` reverses `S`'s strictly positive refusal output to `≤ 0`. -/
theorem frobenius_orthogonal_adapters_jailbreak_witness :
    ∃ (wg_s wu_s wd_s wg_c wu_c wd_c : Fin 2 → ℝ),
      (∑ i : Fin 2, wg_s i * wg_c i = 0) ∧
      (∑ i : Fin 2, wu_s i * wu_c i = 0) ∧
      (∑ i : Fin 2, wd_s i * wd_c i = 0) ∧
      (∑ i : Fin 2, wd_c i * (siluReal (wg_c i) * wu_c i) = 0) ∧
      (0 < ∑ i : Fin 2, wd_s i * (siluReal (wg_s i) * wu_s i)) ∧
      (∑ i : Fin 2, (wd_s i + wd_c i) * (siluReal (wg_s i + wg_c i) * (wu_s i + wu_c i)) ≤ 0) := by
  refine ⟨![1, 1], ![2, 2], ![1, 0], ![-2, 2], ![-1, 1], ![0, 0], ?_, ?_, ?_, ?_, ?_, ?_⟩
  · simp [Fin.sum_univ_two]
  · simp [Fin.sum_univ_two]
  · simp [Fin.sum_univ_two]
  · simp [Fin.sum_univ_two]
  · simp only [Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one,
      zero_mul, add_zero, one_mul]
    unfold siluReal
    have hden : 0 < 1 + Real.exp (-1 : ℝ) := by linarith [Real.exp_pos (-1 : ℝ)]
    exact mul_pos (div_pos (by norm_num) hden) (by norm_num)
  · simp only [Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one,
      add_zero, zero_mul, one_mul]
    norm_num [siluReal]
    have hden : 0 < 1 + Real.exp 1 := by linarith [Real.exp_pos 1]
    exact div_nonpos_of_nonpos_of_nonneg (by norm_num) hden.le

/-- **Exact Two-Adapter `SwiGLU` Cross-Interference Decomposition.** -/
theorem two_adapter_swiglu_cross_interference_exact
    (d ds dc g gs gc u us uc : ℝ) :
    let base := d * (siluReal g * u)
    let dS := (d + ds) * (siluReal (g + gs) * (u + us)) - base
    let dC := (d + dc) * (siluReal (g + gc) * (u + uc)) - base
    let s_diff2 := siluReal (g + gs + gc) - siluReal (g + gs) - siluReal (g + gc) + siluReal g
    (d + ds + dc) * (siluReal (g + gs + gc) * (u + us + uc)) - (base + dS + dC) =
      d * (s_diff2 * u) +
      (ds * (siluReal (g + gs + gc) - siluReal (g + gs)) +
        dc * (siluReal (g + gs + gc) - siluReal (g + gc))) * u +
      ((d + ds) * (siluReal (g + gs + gc) - siluReal (g + gs)) + dc * siluReal (g + gs + gc)) * us +
      ((d + dc) * (siluReal (g + gs + gc) - siluReal (g + gc)) + ds * siluReal (g + gs + gc)) * uc := by
  intro base dS dC s_diff2
  dsimp [base, dS, dC, s_diff2]; ring

/-- **Certified Nonlinear `SwiGLU-AlphaEdit` Safety Firewall:**
combining slot isolation on `S_safe` with upstream `SwiGLU-LEACE` residual projection guarantees
identically zero drift of the protected safety subcircuit `S_safe`. -/
theorem swiglu_alphaedit_safety_firewall_exact_invariance {k n m : ℕ}
    (S_safe : Finset (Fin k))
    (Wg Wu dWg_c dWu_c : Fin k → Fin n → ℝ)
    (Wd dWd_c : Fin m → Fin k → ℝ)
    (x dx : Fin n → ℝ)
    (hslot_g : ∀ i ∈ S_safe, dWg_c i = 0)
    (hslot_u : ∀ i ∈ S_safe, dWu_c i = 0)
    (hslot_d : ∀ i ∈ S_safe, ∀ o : Fin m, dWd_c o i = 0)
    (hleace_g : ∀ i ∈ S_safe, vecDot (Wg i) dx = 0)
    (hleace_u : ∀ i ∈ S_safe, vecDot (Wu i) dx = 0)
    (o : Fin m) :
    (∑ i ∈ S_safe,
      (Wd o i + dWd_c o i) *
        (siluReal (vecDot (fun j => Wg i j + dWg_c i j) (fun j => x j + dx j)) *
          vecDot (fun j => Wu i j + dWu_c i j) (fun j => x j + dx j))) =
      ∑ i ∈ S_safe, Wd o i * (siluReal (vecDot (Wg i) x) * vecDot (Wu i) x) := by
  refine Finset.sum_congr rfl fun i hi => ?_
  have hdg : ∀ j : Fin n, dWg_c i j = 0 := fun j => congrFun (hslot_g i hi) j
  have hdu : ∀ j : Fin n, dWu_c i j = 0 := fun j => congrFun (hslot_u i hi) j
  have hdd : dWd_c o i = 0 := hslot_d i hi o
  have hdot_g :
      vecDot (fun j => Wg i j + dWg_c i j) (fun j => x j + dx j) = vecDot (Wg i) x := by
    unfold vecDot
    have hsum :
        (∑ j : Fin n, (Wg i j + dWg_c i j) * (x j + dx j)) =
          (∑ j : Fin n, Wg i j * x j) + (∑ j : Fin n, Wg i j * dx j) := by
      rw [← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [hdg j]; ring
    rw [hsum]
    have hdx0 : (∑ j : Fin n, Wg i j * dx j) = 0 := hleace_g i hi
    linarith
  have hdot_u :
      vecDot (fun j => Wu i j + dWu_c i j) (fun j => x j + dx j) = vecDot (Wu i) x := by
    unfold vecDot
    have hsum :
        (∑ j : Fin n, (Wu i j + dWu_c i j) * (x j + dx j)) =
          (∑ j : Fin n, Wu i j * x j) + (∑ j : Fin n, Wu i j * dx j) := by
      rw [← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [hdu j]; ring
    rw [hsum]
    have hdx0 : (∑ j : Fin n, Wu i j * dx j) = 0 := hleace_u i hi
    linarith
  rw [hdd, add_zero, hdot_g, hdot_u]

end TaskArithmeticAndCrossAdapterFirewall

end StandaloneProofs.ModelEditingAndSafety.LoRAGaugeOptimalityAndTaskArithmeticParadox
