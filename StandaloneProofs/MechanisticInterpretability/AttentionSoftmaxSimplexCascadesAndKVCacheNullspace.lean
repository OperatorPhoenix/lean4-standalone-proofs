import Mathlib

/-!
# Attention Softmax Simplex Geometry, GQA Merge Ghosts, Long-Context Cascades & KV-Cache Nullspace Firewalls

Self-contained Lean 4 formalization (`import Mathlib` only, `0 sorry`, standard axioms
`{Classical.choice, Quot.sound, propext}`) unifying six exact algebraic and analytic pillars of
Transformer attention geometry, long-context retrieval dilution, and autoregressive KV-cache
isolation:

1. **Part I — Softmax Covariance Jacobian, Popoviciu Variance Ceiling & Sharp `1/2`-Lipschitz Law:**
   - Exact covariance/variance operator identity for the softmax Jacobian
     `J_p = Diag(p) - p pᵀ`: `softmaxJacobian_bilinear_eq_cov`, `softmaxJacobian_symmetric`,
     `softmaxJacobian_quad_eq_var`, `softmaxJacobian_psd`, and exact kernel characterization
     `ker J_p = span{1}` on the open simplex (`softmaxJacobian_ker_iff`).
   - Sharp Popoviciu variance ceiling `Var_p(v) ≤ (1/4) (max v - min v)²` (`popoviciu_var_le`,
     `popoviciu_var_le_osc`, `popoviciu_var_attained`) and sharp Jacobian `ℓ₁` contraction
     `‖J_p v‖₁ ≤ (1/2) osc(v)` (`softmaxJacobian_l1_le_half_osc`, `softmaxJacobian_l1_attained`).
   - Directional derivative along logit rays (`hasDerivAt_softmaxVec_path`), global sharp
     `1/2`-Lipschitz `ℓ₁`-vs-oscillation and `1`-Lipschitz `ℓ₁`-vs-`ℓ∞` laws
     (`softmax_l1_le_half_span`, `softmax_l1_le_half_osc`, `softmax_l1_le_linf`), and boundary
     sharpness witnesses on `Fin 2` via `Real.tanh (t / 2)` proving neither constant can be
     strictly improved (`softmax_half_osc_sharp`, `softmax_linf_sharp`).

2. **Part II — Dobrushin Ergodicity, Universal Coupling & Iterated Softmax Rank-Collapse:**
   - Exact TV–overlap duality (`tvDist_eq_one_sub_overlap`, `dobrushin_eq_one_sub_inf_overlap`),
     zero-coefficient rank-1 equivalence (`dobrushin_eq_zero_iff`), strict contraction `< 1` for
     every finite-logit softmax matrix (`rowSoftmax_dobrushin_lt_one`), universal coupling bound in
     arbitrary real normed spaces (`prob_diff_norm_le_tvDist_mul_diam`), exact submultiplicativity
     `τ(A B) ≤ τ(A) τ(B)` (`dobrushin_mul_le`, `dobrushin_pow_le`), exponential convex-hull
     diameter contraction across pure-attention depth (`dobrushin_diam_contraction`,
     `dobrushin_pow_diam_contraction`, `dobrushin_chain_diam_contraction`,
     `rowSoftmax_iterated_rank_collapse`), and linear readout logit-spread contraction
     (`dobrushin_readout_logit_spread_le`).

3. **Part III — Grouped-Query Attention (`GQA`) Merge Ghosts & Sequence-Length-Independent Softmax Warranty:**
   - Explicit 2D orthogonal-adapter merge ghost witness (`gqa_linear_merge_qk_routing_ghost_witness`):
     two QK adapters with zero standalone logit shift and mutual orthogonality generate nonzero
     bilinear cross-term `⟨dq₁ + dq₂, dk₁ + dk₂⟩ = 2 ≠ 0` upon linear merging.
   - Calculus-free, sequence-length-independent (`O(1)` in `T`) softmax perturbation warranty
     `‖∑ α'_s • v_s - ∑ α_s • v_s‖ ≤ (exp(2ε) - 1) * M_v` under uniform logit shift `|z'_s - z_s| ≤ ε`
     (`attention_simplex_logit_perturbation_tv_bound`).
   - Exact zero-ghost additive separation for disjoint-head GQA output-value grafting
     (`gqa_disjoint_kv_group_graft_zero_ghost`).

4. **Part IV — Long-Context Needle Dilution, Logarithmic-Temperature Phase Transition, Attention-Sink Margin Split & Fano Entropy Bound:**
   - Exact worst-case needle mass `needleMassBound N β Δ = 1 / (1 + (N - 1) exp(-β Δ))`, sharp
     attainment at uniform distractors (`needle_mass_ge`, `needle_mass_uniform_eq`), exact `log N`
     logit-margin tax (`needle_mass_ge_iff_log_margin`), and unavoidable constant-temperature
     dispersion (`needle_mass_const_temp_tendsto_zero`).
   - Exact 3-way phase-transition trichotomy under logarithmic temperature scaling `β(N) = c log N`
     (`needle_phase_subcritical`, `needle_phase_critical`, `needle_phase_supercritical`,
     `needle_log_scaling_phase_trichotomy`) together with the Birkhoff–Hopf–Seneta 4-cycle Hodge
     oscillation Dobrushin ceiling (`dobrushin_rowSoftmaxTemp_le_tanh_hodge`,
     `logScaled_hodge_dobrushin_le`).
   - Attention-sink direction-vs-margin dichotomy: appending a zero-value sink key leaves linear
     readout sign, class share, condition number `κ`, and relative flip radius `r* = 1/κ`
     identically invariant (`sink_preserves_classShare`, `sink_preserves_kappa`,
     `sink_preserves_flipRadius`), while strictly contracting absolute margin by `(1 - A_sink)`
     (`sink_linear_margin_scaled`, `sink_abs_margin_strict_contraction`, `sink_additive_flip_window`,
     `sink_residual_pull_toward_identity`).
   - Exact Shannon maximum-entropy and Fano concentration sandwich (`shannonEntropy_le_log_card`,
     `fano_entropy_le`, `fano_entropy_attained`, `fano_entropy_tendsto_zero`,
     `needle_softmax_fano_le`).

5. **Part V — Pure Multi-Head & Cascaded Retrieval Horizon Expansion and Saturation-Cliff Geometry:**
   - Exact separation of `n`-stage distractor-filtering cascades (`cascadedBudget`, `cascadedHorizon`),
     pre-softmax additive-logit `K`-head aggregation (`parallelAdditiveLogitBudget`), post-softmax
     binary Product-of-Experts (`postSoftmaxPoEBudget`), and additive residual-stream margin
     (`parallelResidualMargin`).
   - Exact multiplicative and exponential distractor-capacity expansion
     (`cascadedHorizon_multiplicative_expansion`, `cascadedHorizon_uniform_exponential`,
     `parallelAdditiveLogit_horizon_exponential_expansion`), threshold-crossing equivalences
     (`cascadedBudget_lt_iff_gt_horizon`, `cascadedBudget_gt_iff_lt_horizon`), and exact log-context
     bridges (`postSoftmaxPoEBudget_eq_odds_product`, `postSoftmaxPoEBudget_eq_log_form`,
     `parallelResidualMargin_homog_eq_log_form`).
   - Pure mathematical corridor-widening, saturation-cliff steepening (`-K / 2`, `-K / 4`, and
     exponential `g ^ L` cascade-depth slope), and 3-horizon ordering theorems
     (`backup_heads_strictly_widen_silent_corridor`, `parallel_margin_saturation_slope_exact`,
     `poe_cliff_saturation_slope_and_plunge`, `cascaded_depth_exponential_cliff_slope`,
     `early_warning_lower_layer_monitoring_order`, `early_warning_parallel_additive_logit_order`,
     `exists_early_warning_context_length`, `redundancy_cliff_paradox_capstone`,
     `cascaded_resilience_nonvacuous_witness`).

6. **Part VI — Autoregressive KV-Cache Nullspace Firewalls, Multi-Horizon Dimension Law & Joint Vocabulary-and-Slot Transplants:**
   - Exact KV-cache non-pollution law (`kv_nullspace_edit_preserves_future_kv_cache_exact`) and
     2D unprojected-vs-firewalled drift witness (`unprojected_edit_kv_cache_future_attention_drift_witness`).
   - Exact `H_hor`-layer simultaneous GQA/MLA KV-nullspace dimension lower bound
     `dim(⋂_m (ker K_m ∩ ker V_m)) ≥ d - 2 * H_hor * d_kv`
     (`multi_horizon_kv_nullspace_dimension_lower_bound`).
   - Terminal-layer KV-free slot transplant turn-termination flip warranty
     (`terminal_layer_slot_transplant_kv_free_turn_flip`) and joint protocol-unembedding plus
     vacated-slot transplant margin invariance and turn-flip warranties
     (`joint_vocab_and_slot_transplant_protected_margin_exact`,
     `joint_vocab_and_slot_raw_base_eot_flip`).

## Prior Art & Attribution

**Provenance Classification:** `Conditional Reduction / Cross-Domain Bridge` +
`Exact Sharpening / Boundary Counterexample` + `Mechanization of Known Theorem`.

- **Classical Probability, Information Theory & Markov Contraction Foundations:**
  - **Tiberiu Popoviciu**, "Sur les équations algébriques ayant toutes leurs racines réelles,"
    *Mathematica (Cluj)* 9:129–145, 1935 (sharp variance ceiling `Var(X) ≤ (M - m)² / 4`).
  - **Roland L. Dobrushin**, "Central limit theorem for nonstationary Markov chains. I, II,"
    *Theory of Probability and Its Applications* 1(1):65–80 and 1(4):329–383, 1956
    (ergodicity coefficient `τ(A)` and submultiplicative total-variation contraction).
  - **Garrett Birkhoff**, "Extensions of Jentzsch's theorem," *Transactions of the American
    Mathematical Society* 85(1):219–227, 1957; **Eberhard Hopf**, "An inequality for positive
    linear integral operators," *Journal of Mathematics and Mechanics* 12(5):683–692, 1963; and
    **Eugene Seneta**, *Non-negative Matrices and Markov Chains*, Springer, 1981
    (projective / hyperbolic-tangent TV contraction from log-ratio oscillation).
  - **Robert M. Fano**, *Class Notes for Course 6.574: Transmission of Information*, MIT, 1952
    (Fano entropy-concentration inequality).
- **Transformer Attention, GQA, MLA, Sinks & Circuit Editing Prior Art:**
  - **Noam Shazeer**, "GLU Variants Improve Transformer," arXiv:2002.05202, 2020 (SwiGLU MLP
    parameterization used in the terminal-layer slot transplant lemmas).
  - **Hyunjik Kim, George Papamakarios & Andriy Mnih**, "The Lipschitz Constant of Self-Attention,"
    *ICML 2021* (Lipschitz and Jacobian geometry of dot-product softmax attention).
  - **Nelson Elhage, Neel Nanda, Catherine Olsson, Tom Henighan et al.**, "A Mathematical
    Framework for Transformer Circuits," *Transformer Circuits Thread*, 2021; **Mor Geva, Roei
    Schuster, Jonathan Berant & Omer Levy**, "Transformer Feed-Forward Layers Are Key-Value
    Memories," *EMNLP 2021*; and **Catherine Olsson, Nelson Elhage, Neel Nanda et al.**,
    "In-context Learning and Induction Heads," *Transformer Circuits Thread*, arXiv:2209.11895,
    2022.
  - **Joshua Ainslie, James Lee-Thorp, Michiel de Jong, Yury Zemlyanskiy, Federico Lebrón &
    Sumit Sanghai**, "GQA: Training Generalized Multi-Query Transformer Models from Multi-Head
    Checkpoints," *EMNLP 2023* (Grouped-Query Attention).
  - **Guangxuan Xiao, Yuandong Tian, Beidi Chen, Song Han & Mike Lewis**, "Efficient Streaming
    Language Models with Attention Sinks," *ICLR 2024* (zero-value attention sink phenomenon).
  - **DeepSeek-AI**, "DeepSeek-V2: A Strong, Economical, and Efficient Mixture-of-Experts
    Language Model," arXiv:2405.04434, 2024 (Multi-Head Latent Attention KV projection geometry).

## Scope & Non-Claims

- **Pre-softmax logit perturbation scope:** `attention_simplex_logit_perturbation_tv_bound` and
  `softmax_l1_le_half_osc` / `softmax_l1_le_linf` assume explicit bounds on the pre-softmax logit
  perturbation (`|z'_s - z_s| ≤ ε` or `osc(z' - z)`) and value norms (`‖v_s‖ ≤ M_v`). They do not
  bound how raw input perturbations map into dot-product logits `qᵀ k` without explicit input norm
  or normalization bounds (dot-product self-attention is not globally Lipschitz on unbounded
  inputs, per Kim–Papamakarios–Mnih 2021).
- **Pure-attention vs. residual/MLP rank collapse:** `rowSoftmax_iterated_rank_collapse` and
  `dobrushin_chain_diam_contraction` govern compositions of pure row-stochastic attention maps
  `A_0 ⋯ A_{L-1} V`; they do not claim rank collapse in full Transformers with residual skip
  connections, layer normalization, or nonlinear MLP blocks.
- **Idealized long-context & cascade dilution models:** Parts IV–V analyze worst-case scalar
  needle-vs-distractor logit margins (`Δ ≤ z i₀ - z j`), uniform scalar distractor-filtering
  stages `ρ_i ∈ (0, 1)`, pre-softmax additive-logit `K`-head aggregation, and binary
  Product-of-Experts aggregation. These are exact analytical models of attention-dilution regimes,
  not claims about full multi-token semantic interference or training dynamics.
- **Static KV-nullspace & single-step transplant scope:** `kv_nullspace_edit_preserves_future_kv_cache_exact`
  and `multi_horizon_kv_nullspace_dimension_lower_bound` certify exact zero Key/Value drift for
  linear maps `K_m, V_m` acting directly on the perturbed residual vector `h + dh`; downstream
  nonlinear layer transformations (LayerNorm/RMSNorm or intervening MLPs) must be composed
  separately if edits are inserted earlier than the final block. Likewise, the slot-transplant
  flip warranties certify a strict pairwise logit inequality (`v_eot > v_alt`) under caller-supplied
  tail, gain, and deficit bounds `deficit + B_tail < gain`, not global benchmark accuracy across
  arbitrary prompts.
-/

set_option autoImplicit false

namespace StandaloneProofs.MechanisticInterpretability.AttentionSoftmaxSimplexCascadesAndKVCacheNullspace

open scoped BigOperators Matrix
open Finset Matrix Filter Topology

noncomputable section

/-! ============================================================================
    PART I: Softmax Covariance Jacobian, Popoviciu Variance Ceiling &
            Sharp `1/2`-Lipschitz Law
    ============================================================================ -/

section SoftmaxJacobian

variable {ι : Type*} [Fintype ι]

/-- Probability-weighted mean `E_p[u] = ∑_i p_i u_i`. -/
def mean (p u : ι → ℝ) : ℝ :=
  ∑ i, p i * u i

theorem mean_shift (p d : ι → ℝ) (c : ℝ) (hp : ∑ i, p i = 1) :
    mean p (fun i => d i - c) = mean p d - c := by
  simp only [mean, mul_sub, Finset.sum_sub_distrib, ← Finset.sum_mul, hp, one_mul]

theorem centered_mean (p d : ι → ℝ) (hp : ∑ i, p i = 1) :
    mean p (fun i => d i - mean p d) = 0 := by
  rw [mean_shift p d _ hp, sub_self]

/-- Removing a common score shift leaves the softmax tangent unchanged. -/
theorem tangent_shift (p d : ι → ℝ) (c : ℝ) (hp : ∑ i, p i = 1) (i : ι) :
    p i * ((d i - c) - mean p (fun j => d j - c)) = p i * (d i - mean p d) := by
  rw [mean_shift p d c hp]
  ring

/-- A probability vector on `ι`: nonnegative entries summing to `1`. -/
def IsProbVec (p : ι → ℝ) : Prop :=
  (∀ i, 0 ≤ p i) ∧ ∑ i, p i = 1

/-- A strictly positive probability vector on `ι` (interior of the probability simplex). -/
def IsStrictProbVec (p : ι → ℝ) : Prop :=
  (∀ i, 0 < p i) ∧ ∑ i, p i = 1

theorem IsStrictProbVec.toProbVec {p : ι → ℝ} (hp : IsStrictProbVec p) : IsProbVec p :=
  ⟨fun i => le_of_lt (hp.1 i), hp.2⟩

/-- Covariance `Cov_p(u, v) = ∑_i p_i (u_i - E_p[u]) (v_i - E_p[v])`. -/
def probCov (p u v : ι → ℝ) : ℝ :=
  ∑ i, p i * (u i - mean p u) * (v i - mean p v)

/-- Variance `Var_p(v) = ∑_i p_i (v_i - E_p[v])²`. -/
def probVar (p v : ι → ℝ) : ℝ :=
  ∑ i, p i * (v i - mean p v) ^ 2

theorem probCov_self (p v : ι → ℝ) : probCov p v v = probVar p v := by
  unfold probCov probVar
  refine Finset.sum_congr rfl fun i _ => by ring

/-- The softmax Jacobian linear operator `J_p = Diag(p) - p pᵀ`:
`(J_p v)_i = p_i (v_i - ∑_j p_j v_j)`. -/
def softmaxJacobian (p : ι → ℝ) : (ι → ℝ) →ₗ[ℝ] (ι → ℝ) where
  toFun v i := p i * (v i - mean p v)
  map_add' u v := by
    ext i
    simp only [Pi.add_apply, mean, mul_add, Finset.sum_add_distrib]
    ring
  map_smul' c v := by
    ext i
    simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, mean]
    have hsum : (∑ j, p j * (c * v j)) = c * ∑ j, p j * v j := by
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun j _ => by ring
    rw [hsum]
    ring

theorem softmaxJacobian_apply (p v : ι → ℝ) (i : ι) :
    softmaxJacobian p v i = p i * (v i - mean p v) := rfl

theorem softmaxJacobian_eq_diag_sub_outer (p v : ι → ℝ) (i : ι) :
    softmaxJacobian p v i = p i * v i - p i * (∑ j, p j * v j) := by
  unfold softmaxJacobian mean
  simp only [LinearMap.coe_mk, AddHom.coe_mk]
  ring

/-- Constant shifts lie in the kernel of `softmaxJacobian p`. -/
theorem softmaxJacobian_shift {p : ι → ℝ} (hsum : ∑ i, p i = 1) (v : ι → ℝ) (c : ℝ) :
    softmaxJacobian p (fun i => v i - c) = softmaxJacobian p v := by
  ext i
  exact tangent_shift p v c hsum i

/-- Every image vector of `softmaxJacobian p` has zero coordinate sum. -/
theorem softmaxJacobian_sum_zero {p : ι → ℝ} (hsum : ∑ i, p i = 1) (v : ι → ℝ) :
    ∑ i, softmaxJacobian p v i = 0 :=
  centered_mean p v hsum

/-- **Exact Bilinear Form = Covariance:** `uᵀ (Diag(p) - p pᵀ) v = Cov_p(u, v)`. -/
theorem softmaxJacobian_bilinear_eq_cov {p : ι → ℝ} (hsum : ∑ i, p i = 1) (u v : ι → ℝ) :
    ∑ i, u i * softmaxJacobian p v i = probCov p u v := by
  have hzero : ∑ i, p i * (v i - mean p v) = 0 := centered_mean p v hsum
  unfold probCov
  have hsub :
      (∑ i, u i * softmaxJacobian p v i) - ∑ i, p i * (u i - mean p u) * (v i - mean p v) =
        mean p u * ∑ i, p i * (v i - mean p v) := by
    rw [← Finset.sum_sub_distrib, Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [softmaxJacobian_apply]
    ring
  rw [hzero, mul_zero] at hsub
  linarith

/-- `softmaxJacobian p` is self-adjoint (symmetric). -/
theorem softmaxJacobian_symmetric {p : ι → ℝ} (hsum : ∑ i, p i = 1) (u v : ι → ℝ) :
    ∑ i, u i * softmaxJacobian p v i = ∑ i, softmaxJacobian p u i * v i := by
  have h1 := softmaxJacobian_bilinear_eq_cov hsum u v
  have h2 := softmaxJacobian_bilinear_eq_cov hsum v u
  have hcomm : probCov p u v = probCov p v u := by
    unfold probCov
    refine Finset.sum_congr rfl fun i _ => by ring
  have hswap : (∑ i, softmaxJacobian p u i * v i) = ∑ i, v i * softmaxJacobian p u i := by
    refine Finset.sum_congr rfl fun i _ => mul_comm _ _
  rw [h1, hcomm, ← h2, hswap]

/-- **Exact Quadratic Form = Variance:** `vᵀ (Diag(p) - p pᵀ) v = ∑_i p_i (v_i - E_p[v])²`. -/
theorem softmaxJacobian_quad_eq_var {p : ι → ℝ} (hsum : ∑ i, p i = 1) (v : ι → ℝ) :
    ∑ i, v i * softmaxJacobian p v i = probVar p v := by
  rw [softmaxJacobian_bilinear_eq_cov hsum v v, probCov_self]

/-- **Positive Semidefiniteness of the Softmax Jacobian:** `vᵀ (Diag(p) - p pᵀ) v ≥ 0`. -/
theorem softmaxJacobian_psd {p : ι → ℝ} (hp : IsProbVec p) (v : ι → ℝ) :
    0 ≤ ∑ i, v i * softmaxJacobian p v i := by
  rw [softmaxJacobian_quad_eq_var hp.2 v]
  exact Finset.sum_nonneg fun i _ => mul_nonneg (hp.1 i) (sq_nonneg _)

/-- **Exact Kernel Characterization (`ker J_p = span{1}`):**
for every strictly positive probability vector `p`, `J_p v = 0` iff `v` is constant. -/
theorem softmaxJacobian_ker_iff {p : ι → ℝ} (hp : IsStrictProbVec p) (v : ι → ℝ) :
    softmaxJacobian p v = 0 ↔ ∃ c : ℝ, ∀ i, v i = c := by
  constructor
  · intro h
    refine ⟨mean p v, fun i => ?_⟩
    have hi : p i * (v i - mean p v) = 0 := congrFun h i
    have hsub : v i - mean p v = 0 := (mul_eq_zero.mp hi).resolve_left (ne_of_gt (hp.1 i))
    linarith
  · rintro ⟨c, hc⟩
    ext i
    rw [softmaxJacobian_apply]
    have hmean : mean p v = c := by
      unfold mean
      have hconst : (∑ j, p j * v j) = (∑ j, p j) * c := by
        rw [Finset.sum_mul]
        exact Finset.sum_congr rfl fun j _ => by rw [hc j]
      rw [hconst, hp.2, one_mul]
    rw [hc i, hmean, sub_self, mul_zero]
    rfl

/-- For strictly positive `p`, `vᵀ J_p v = 0` iff `v` is constant. -/
theorem softmaxJacobian_quad_eq_zero_iff {p : ι → ℝ} (hp : IsStrictProbVec p) (v : ι → ℝ) :
    ∑ i, v i * softmaxJacobian p v i = 0 ↔ ∃ c : ℝ, ∀ i, v i = c := by
  rw [softmaxJacobian_quad_eq_var hp.2 v]
  constructor
  · intro h
    refine ⟨mean p v, fun i => ?_⟩
    have hnn : ∀ j ∈ (Finset.univ : Finset ι), 0 ≤ p j * (v j - mean p v) ^ 2 :=
      fun j _ => mul_nonneg (le_of_lt (hp.1 j)) (sq_nonneg _)
    have hi : p i * (v i - mean p v) ^ 2 = 0 :=
      (Finset.sum_eq_zero_iff_of_nonneg hnn).mp h i (Finset.mem_univ i)
    have hsq : (v i - mean p v) ^ 2 = 0 := (mul_eq_zero.mp hi).resolve_left (ne_of_gt (hp.1 i))
    linarith [sq_eq_zero_iff.mp hsq]
  · intro h
    have hker := (softmaxJacobian_ker_iff hp v).mpr h
    rw [← softmaxJacobian_quad_eq_var hp.2 v, hker]
    simp

/-- Parallel-axis variance shift identity:
`Var_p(v) = ∑_i p_i (v_i - c)² - (E_p[v] - c)²` for every `c : ℝ`. -/
theorem probVar_eq_sub_sq {p : ι → ℝ} (hsum : ∑ i, p i = 1) (v : ι → ℝ) (c : ℝ) :
    probVar p v = (∑ i, p i * (v i - c) ^ 2) - (mean p v - c) ^ 2 := by
  unfold probVar
  have hexp :
      ∑ i, p i * (v i - c) ^ 2 =
        (∑ i, p i * (v i - mean p v) ^ 2) +
          2 * (mean p v - c) * (∑ i, p i * (v i - mean p v)) +
          (mean p v - c) ^ 2 * (∑ i, p i) := by
    rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun i _ => by ring
  have hcm : ∑ i, p i * (v i - mean p v) = 0 := centered_mean p v hsum
  rw [hexp, hcm, hsum]
  ring

/-- **Popoviciu's Variance Ceiling:** for any probability vector `p` and any `v` with `m ≤ v i ≤ M`,
`Var_p(v) ≤ (1 / 4) * (M - m)²`. -/
theorem popoviciu_var_le {p : ι → ℝ} (hp : IsProbVec p) (v : ι → ℝ) {m M : ℝ}
    (hlo : ∀ i, m ≤ v i) (hhi : ∀ i, v i ≤ M) :
    probVar p v ≤ (1 / 4 : ℝ) * (M - m) ^ 2 := by
  let c : ℝ := (M + m) / 2
  rw [probVar_eq_sub_sq hp.2 v c]
  have hterm : ∀ i, p i * (v i - c) ^ 2 ≤ p i * ((1 / 4 : ℝ) * (M - m) ^ 2) := by
    intro i
    have hsq : (v i - c) ^ 2 ≤ (1 / 4 : ℝ) * (M - m) ^ 2 := by
      have h1 : 0 ≤ v i - m := sub_nonneg.mpr (hlo i)
      have h2 : 0 ≤ M - v i := sub_nonneg.mpr (hhi i)
      have hid : (1 / 4 : ℝ) * (M - m) ^ 2 - (v i - c) ^ 2 = (v i - m) * (M - v i) := by
        dsimp [c]
        ring
      nlinarith
    exact mul_le_mul_of_nonneg_left hsq (hp.1 i)
  have hsum_le : ∑ i, p i * (v i - c) ^ 2 ≤ (1 / 4 : ℝ) * (M - m) ^ 2 := by
    calc
      ∑ i, p i * (v i - c) ^ 2 ≤ ∑ i, p i * ((1 / 4 : ℝ) * (M - m) ^ 2) :=
        Finset.sum_le_sum fun i _ => hterm i
      _ = (∑ i, p i) * ((1 / 4 : ℝ) * (M - m) ^ 2) := (Finset.sum_mul _ _ _).symm
      _ = (1 / 4 : ℝ) * (M - m) ^ 2 := by rw [hp.2, one_mul]
  linarith [sq_nonneg (mean p v - c)]

/-- Oscillation (spread) of a function on a nonempty finite type: `osc v = max v - min v`. -/
def osc [Nonempty ι] (v : ι → ℝ) : ℝ :=
  univ.sup' univ_nonempty v - univ.inf' univ_nonempty v

theorem osc_nonneg [Nonempty ι] (v : ι → ℝ) : 0 ≤ osc v := by
  unfold osc
  obtain ⟨i₀⟩ := ‹Nonempty ι›
  have h1 : univ.inf' univ_nonempty v ≤ v i₀ := Finset.inf'_le v (Finset.mem_univ i₀)
  have h2 : v i₀ ≤ univ.sup' univ_nonempty v := Finset.le_sup' v (Finset.mem_univ i₀)
  linarith

theorem popoviciu_var_le_osc [Nonempty ι] {p : ι → ℝ} (hp : IsProbVec p) (v : ι → ℝ) :
    probVar p v ≤ (1 / 4 : ℝ) * osc v ^ 2 :=
  popoviciu_var_le hp v
    (fun i => Finset.inf'_le v (Finset.mem_univ i))
    (fun i => Finset.le_sup' v (Finset.mem_univ i))

/-- Exact attainment of the Popoviciu variance ceiling at `p = (1/2, 1/2)` on `![m, M]`. -/
theorem popoviciu_var_attained (m M : ℝ) :
    probVar (fun _ : Fin 2 => (1 / 2 : ℝ)) ![m, M] = (1 / 4 : ℝ) * (M - m) ^ 2 := by
  unfold probVar mean
  simp [Fin.sum_univ_two]
  ring

/-- Cauchy–Schwarz bound on the Jacobian `ℓ₁` norm: `(∑ |J_p v|)² ≤ Var_p(v)`. -/
theorem softmaxJacobian_l1_sq_le_var {p : ι → ℝ} (hp : IsProbVec p) (v : ι → ℝ) :
    (∑ i, |softmaxJacobian p v i|) ^ 2 ≤ probVar p v := by
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset ι)
    (fun i => Real.sqrt (p i)) (fun i => Real.sqrt (p i) * |v i - mean p v|)
  have hlhs :
      (∑ i, Real.sqrt (p i) * (Real.sqrt (p i) * |v i - mean p v|)) =
        ∑ i, |softmaxJacobian p v i| := by
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [softmaxJacobian_apply, abs_mul, abs_of_nonneg (hp.1 i), ← mul_assoc,
      Real.mul_self_sqrt (hp.1 i)]
  have hrhs1 : (∑ i, Real.sqrt (p i) ^ 2) = 1 := by
    calc
      ∑ i, Real.sqrt (p i) ^ 2 = ∑ i, p i :=
        Finset.sum_congr rfl fun i _ => Real.sq_sqrt (hp.1 i)
      _ = 1 := hp.2
  have hrhs2 : (∑ i, (Real.sqrt (p i) * |v i - mean p v|) ^ 2) = probVar p v := by
    unfold probVar
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [mul_pow, Real.sq_sqrt (hp.1 i), sq_abs]
  rw [hlhs, hrhs1, hrhs2, one_mul] at hcs
  exact hcs

/-- **Sharp Softmax Jacobian `ℓ₁`-vs-Oscillation Ceiling (`1/2`-Contraction):**
`∑_i |(J_p v)_i| ≤ (1 / 2) * (M - m)` whenever `m ≤ v i ≤ M` and `m ≤ M`. -/
theorem softmaxJacobian_l1_le_half_span {p : ι → ℝ} (hp : IsProbVec p) (v : ι → ℝ) {m M : ℝ}
    (hmM : m ≤ M) (hlo : ∀ i, m ≤ v i) (hhi : ∀ i, v i ≤ M) :
    ∑ i, |softmaxJacobian p v i| ≤ (1 / 2 : ℝ) * (M - m) := by
  have hsq : (∑ i, |softmaxJacobian p v i|) ^ 2 ≤ ((1 / 2 : ℝ) * (M - m)) ^ 2 := by
    calc
      (∑ i, |softmaxJacobian p v i|) ^ 2 ≤ probVar p v := softmaxJacobian_l1_sq_le_var hp v
      _ ≤ (1 / 4 : ℝ) * (M - m) ^ 2 := popoviciu_var_le hp v hlo hhi
      _ = ((1 / 2 : ℝ) * (M - m)) ^ 2 := by ring
  have hnn1 : 0 ≤ ∑ i, |softmaxJacobian p v i| := Finset.sum_nonneg fun i _ => abs_nonneg _
  have hnn2 : 0 ≤ (1 / 2 : ℝ) * (M - m) := by linarith
  nlinarith [sq_nonneg ((1 / 2 : ℝ) * (M - m) - ∑ i, |softmaxJacobian p v i|)]

theorem softmaxJacobian_l1_le_half_osc [Nonempty ι] {p : ι → ℝ} (hp : IsProbVec p) (v : ι → ℝ) :
    ∑ i, |softmaxJacobian p v i| ≤ (1 / 2 : ℝ) * osc v := by
  obtain ⟨i₀⟩ := ‹Nonempty ι›
  have hmM : univ.inf' univ_nonempty v ≤ univ.sup' univ_nonempty v :=
    (Finset.inf'_le v (Finset.mem_univ i₀)).trans (Finset.le_sup' v (Finset.mem_univ i₀))
  exact softmaxJacobian_l1_le_half_span hp v hmM
    (fun i => Finset.inf'_le v (Finset.mem_univ i))
    (fun i => Finset.le_sup' v (Finset.mem_univ i))

/-- Exact attainment of `‖J_p v‖₁ = (1/2) * (M - m)` at `p = (1/2, 1/2)` on `![m, M]` (`m ≤ M`). -/
theorem softmaxJacobian_l1_attained {m M : ℝ} (hmM : m ≤ M) :
    ∑ i : Fin 2, |softmaxJacobian (fun _ : Fin 2 => (1 / 2 : ℝ)) ![m, M] i| =
      (1 / 2 : ℝ) * (M - m) := by
  unfold softmaxJacobian mean
  simp only [LinearMap.coe_mk, AddHom.coe_mk, Fin.sum_univ_two, Matrix.cons_val_zero,
    Matrix.cons_val_one, Matrix.cons_val_fin_one]
  have h1 : (1 / 2 : ℝ) * (m - (1 / 2 * m + 1 / 2 * M)) = -((1 / 4 : ℝ) * (M - m)) := by ring
  have h2 : (1 / 2 : ℝ) * (M - (1 / 2 * m + 1 / 2 * M)) = (1 / 4 : ℝ) * (M - m) := by ring
  rw [h1, h2, abs_neg, abs_of_nonneg (by linarith)]
  ring

end SoftmaxJacobian

section SoftmaxLipschitz

variable {ι : Type*} [Fintype ι]

/-- Vector softmax `softmaxVec z i = exp(z i) / ∑_j exp(z j)`. -/
def softmaxVec (z : ι → ℝ) (i : ι) : ℝ :=
  Real.exp (z i) / ∑ j, Real.exp (z j)

theorem softmaxVec_denom_pos [Nonempty ι] (z : ι → ℝ) : 0 < ∑ j, Real.exp (z j) := by
  obtain ⟨i₀⟩ := ‹Nonempty ι›
  exact Finset.sum_pos' (fun j _ => (Real.exp_pos (z j)).le)
    ⟨i₀, Finset.mem_univ i₀, Real.exp_pos (z i₀)⟩

theorem softmaxVec_pos [Nonempty ι] (z : ι → ℝ) (i : ι) : 0 < softmaxVec z i :=
  div_pos (Real.exp_pos (z i)) (softmaxVec_denom_pos z)

theorem softmaxVec_sum_one [Nonempty ι] (z : ι → ℝ) : ∑ i, softmaxVec z i = 1 := by
  unfold softmaxVec
  rw [← Finset.sum_div]
  exact div_self (ne_of_gt (softmaxVec_denom_pos z))

theorem softmaxVec_isStrictProbVec [Nonempty ι] (z : ι → ℝ) : IsStrictProbVec (softmaxVec z) :=
  ⟨softmaxVec_pos z, softmaxVec_sum_one z⟩

theorem softmaxVec_isProbVec [Nonempty ι] (z : ι → ℝ) : IsProbVec (softmaxVec z) :=
  (softmaxVec_isStrictProbVec z).toProbVec

theorem softmaxVec_shift (z : ι → ℝ) (c : ℝ) :
    softmaxVec (fun i => z i + c) = softmaxVec z := by
  ext i
  unfold softmaxVec
  have hsum : (∑ j, Real.exp (z j + c)) = (∑ j, Real.exp (z j)) * Real.exp c := by
    rw [Finset.sum_mul]
    exact Finset.sum_congr rfl fun j _ => Real.exp_add (z j) c
  rw [Real.exp_add, hsum, mul_div_mul_right _ _ (Real.exp_ne_zero c)]

/-- **Exact Directional Derivative of Softmax along `t ↦ z + t • v`:**
`d/dt (softmaxVec (z + t • v) i) = (softmaxJacobian (softmaxVec (z + t • v)) v) i`. -/
theorem hasDerivAt_softmaxVec_path [Nonempty ι] (z v : ι → ℝ) (i : ι) (t : ℝ) :
    HasDerivAt (fun s : ℝ => softmaxVec (fun j => z j + s * v j) i)
      (softmaxJacobian (softmaxVec (fun j => z j + t * v j)) v i) t := by
  have hexp : ∀ j : ι,
      HasDerivAt (fun s : ℝ => Real.exp (z j + s * v j))
        (Real.exp (z j + t * v j) * v j) t := by
    intro j
    have hlin : HasDerivAt (fun s : ℝ => z j + s * v j) (v j) t := by
      have h1 : HasDerivAt (fun s : ℝ => s * v j) (1 * v j) t :=
        (hasDerivAt_id t).mul_const (v j)
      simpa using h1.const_add (z j)
    exact hlin.exp
  have hden :
      HasDerivAt (fun s : ℝ => ∑ j : ι, Real.exp (z j + s * v j))
        (∑ j : ι, Real.exp (z j + t * v j) * v j) t :=
    HasDerivAt.fun_sum fun j _ => hexp j
  have hZne : (∑ j : ι, Real.exp (z j + t * v j)) ≠ 0 :=
    ne_of_gt (softmaxVec_denom_pos (fun j => z j + t * v j))
  have hq : HasDerivAt (fun s : ℝ => softmaxVec (fun j => z j + s * v j) i)
      ((Real.exp (z i + t * v i) * v i * ∑ j, Real.exp (z j + t * v j) -
          Real.exp (z i + t * v i) * ∑ j, Real.exp (z j + t * v j) * v j) /
        (∑ j, Real.exp (z j + t * v j)) ^ 2) t :=
    (hexp i).div hden hZne
  refine hq.congr_deriv ?_
  rw [softmaxJacobian_eq_diag_sub_outer]
  unfold softmaxVec
  set Z := ∑ j : ι, Real.exp (z j + t * v j)
  have hsum_div :
      (∑ j : ι, Real.exp (z j + t * v j) / Z * v j) =
        (∑ j : ι, Real.exp (z j + t * v j) * v j) / Z := by
    rw [Finset.sum_div]
    exact Finset.sum_congr rfl fun j _ => by ring
  rw [hsum_div]
  field_simp [hZne]

/-- **Sharp Softmax `ℓ₁`-vs-Oscillation Contraction (`1/2`-Lipschitz):**
for every nonempty finite `ι` and every `z, z' : ι → ℝ` with `m ≤ z' i - z i ≤ M`,
`∑_i |softmax z' i - softmax z i| ≤ (1 / 2) * (M - m)`. -/
theorem softmax_l1_le_half_span [Nonempty ι] (z z' : ι → ℝ) {m M : ℝ}
    (hlo : ∀ i, m ≤ z' i - z i) (hhi : ∀ i, z' i - z i ≤ M) :
    ∑ i, |softmaxVec z' i - softmaxVec z i| ≤ (1 / 2 : ℝ) * (M - m) := by
  obtain ⟨i₀⟩ := ‹Nonempty ι›
  have hmM : m ≤ M := (hlo i₀).trans (hhi i₀)
  let s : ι → ℝ := fun i => if softmaxVec z i ≤ softmaxVec z' i then 1 else -1
  let v : ι → ℝ := fun i => z' i - z i
  let g : ℝ → ℝ := fun t => ∑ i, s i * softmaxVec (fun j => z j + t * v j) i
  let g' : ℝ → ℝ := fun t => ∑ i, s i * softmaxJacobian (softmaxVec (fun j => z j + t * v j)) v i
  have hderiv : ∀ t : ℝ, HasDerivAt g (g' t) t := fun t =>
    HasDerivAt.fun_sum fun i _ => (hasDerivAt_softmaxVec_path z v i t).const_mul (s i)
  obtain ⟨c, _, hc⟩ := exists_hasDerivAt_eq_slope g g' (by norm_num : (0 : ℝ) < 1)
    (fun t _ => (hderiv t).continuousAt.continuousWithinAt) (fun t _ => hderiv t)
  have hgap : g 1 - g 0 = ∑ i, |softmaxVec z' i - softmaxVec z i| := by
    have hz0 : (fun j => z j + (0 : ℝ) * v j) = z := by ext j; ring
    have hz1 : (fun j => z j + (1 : ℝ) * v j) = z' := by ext j; dsimp [v]; ring
    simp only [g, hz0, hz1, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    dsimp [s]
    split_ifs with hle
    · rw [abs_of_nonneg (sub_nonneg.mpr hle)]; ring
    · rw [abs_of_neg (sub_neg.mpr (lt_of_not_ge hle))]; ring
  have hslope : ∑ i, |softmaxVec z' i - softmaxVec z i| = g' c := by
    simpa [hgap] using hc.symm
  rw [hslope]
  have hle_abs : g' c ≤ ∑ i, |softmaxJacobian (softmaxVec (fun j => z j + c * v j)) v i| := by
    refine Finset.sum_le_sum fun i _ => ?_
    have hsabs : |s i| = 1 := by dsimp [s]; split_ifs <;> norm_num
    simpa [abs_mul, hsabs] using
      le_abs_self (s i * softmaxJacobian (softmaxVec (fun j => z j + c * v j)) v i)
  exact hle_abs.trans (softmaxJacobian_l1_le_half_span
    (softmaxVec_isProbVec (fun j => z j + c * v j)) v hmM hlo hhi)

/-- Oscillation form: `‖softmax z' - softmax z‖₁ ≤ (1 / 2) * osc (z' - z)`. -/
theorem softmax_l1_le_half_osc [Nonempty ι] (z z' : ι → ℝ) :
    ∑ i, |softmaxVec z' i - softmaxVec z i| ≤ (1 / 2 : ℝ) * osc (fun i => z' i - z i) :=
  softmax_l1_le_half_span z z'
    (fun i => Finset.inf'_le (fun j => z' j - z j) (Finset.mem_univ i))
    (fun i => Finset.le_sup' (fun j => z' j - z j) (Finset.mem_univ i))

/-- `ℓ∞` Lipschitz corollary: `|z' i - z i| ≤ R` implies `‖softmax z' - softmax z‖₁ ≤ R`. -/
theorem softmax_l1_le_linf [Nonempty ι] (z z' : ι → ℝ) {R : ℝ}
    (hR : ∀ i, |z' i - z i| ≤ R) :
    ∑ i, |softmaxVec z' i - softmaxVec z i| ≤ R := by
  have h := softmax_l1_le_half_span z z'
    (fun i => (abs_le.mp (hR i)).1) (fun i => (abs_le.mp (hR i)).2)
  linarith

/-- Closed-form 2-coordinate softmax `ℓ₁` displacement along `![t, 0]` (`t ≥ 0`):
`‖softmax ![t, 0] - softmax ![0, 0]‖₁ = tanh (t / 2)`. -/
theorem softmax_fin2_l1_eq_tanh_half {t : ℝ} (ht : 0 ≤ t) :
    ∑ i : Fin 2, |softmaxVec ![t, 0] i - softmaxVec ![0, 0] i| = Real.tanh (t / 2) := by
  unfold softmaxVec
  simp only [Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one,
    Real.exp_zero]
  have h1 : (1 : ℝ) + 1 = 2 := by norm_num
  rw [h1]
  have hege : 1 ≤ Real.exp t := Real.one_le_exp ht
  have hden : 0 < Real.exp t + 1 := by positivity
  have hdiff0 : Real.exp t / (Real.exp t + 1) - 1 / 2 = (Real.exp t - 1) / (2 * (Real.exp t + 1)) := by
    field_simp; ring
  have hdiff1 : 1 / (Real.exp t + 1) - 1 / 2 = -((Real.exp t - 1) / (2 * (Real.exp t + 1))) := by
    field_simp; ring
  rw [hdiff0, hdiff1, abs_neg, abs_of_nonneg (div_nonneg (by linarith) (by positivity))]
  rw [Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq]
  have hden2 : Real.exp (t / 2) + Real.exp (-(t / 2)) ≠ 0 := by positivity
  have hmul : Real.exp (t / 2) * Real.exp (-(t / 2)) = 1 := by
    rw [← Real.exp_add]; simp
  have hsq : Real.exp (t / 2) * Real.exp (t / 2) = Real.exp t := by
    rw [← Real.exp_add]; congr 1; ring
  have hden_ne : Real.exp t + 1 ≠ 0 := ne_of_gt hden
  field_simp
  rw [← hsq]
  have hring :
      (Real.exp (t / 2) * Real.exp (t / 2) - 1) * (1 + 1) *
          (Real.exp (t / 2) + Real.exp (-(t / 2))) -
        2 * (Real.exp (t / 2) * Real.exp (t / 2) + 1) *
          (Real.exp (t / 2) - Real.exp (-(t / 2))) =
        4 * Real.exp (t / 2) * (Real.exp (t / 2) * Real.exp (-(t / 2)) - 1) := by ring
  rw [hmul, sub_self, mul_zero] at hring
  linarith

/-- **Sharpness of the `1/2` Oscillation Constant:**
for every `L < 1 / 2`, there exists `t > 0` with `osc (![t, 0] - ![0, 0]) = t` such that
`L * t < ‖softmax ![t, 0] - softmax ![0, 0]‖₁`. -/
theorem softmax_half_osc_sharp {L : ℝ} (hL : L < 1 / 2) :
    ∃ t : ℝ, 0 < t ∧
      osc (fun i : Fin 2 => (![t, 0] : Fin 2 → ℝ) i - (![0, 0] : Fin 2 → ℝ) i) = t ∧
      L * t < ∑ i : Fin 2, |softmaxVec ![t, 0] i - softmaxVec ![0, 0] i| := by
  have htanh0 : HasDerivAt Real.tanh 1 ((0 : ℝ) / 2) := by
    have h : HasDerivAt (fun x : ℝ => Real.sinh x / Real.cosh x)
        ((Real.cosh 0 * Real.cosh 0 - Real.sinh 0 * Real.sinh 0) / Real.cosh 0 ^ 2) 0 :=
      (Real.hasDerivAt_sinh 0).div (Real.hasDerivAt_cosh 0) (by simp)
    have h1 : HasDerivAt (fun x : ℝ => Real.sinh x / Real.cosh x) 1 0 := by simpa using h
    simpa [zero_div] using h1.congr_of_eventuallyEq (Filter.Eventually.of_forall Real.tanh_eq_sinh_div_cosh)
  have hderiv : HasDerivAt (fun s : ℝ => Real.tanh (s / 2)) (1 / 2) 0 := by
    have hc := htanh0.comp (0 : ℝ) (by simpa using (hasDerivAt_id (0 : ℝ)).div_const (2 : ℝ))
    simpa [Function.comp_def] using hc
  have hev : ∀ᶠ t : ℝ in nhdsWithin 0 (Set.Ioi 0),
      L < t⁻¹ • (Real.tanh ((0 + t) / 2) - Real.tanh (0 / 2)) :=
    hderiv.tendsto_slope_zero_right.eventually (Ioi_mem_nhds hL)
  haveI : (nhdsWithin (0 : ℝ) (Set.Ioi 0)).NeBot := nhdsWithin_Ioi_neBot le_rfl
  obtain ⟨t, hgt, ht_pos⟩ := (hev.and self_mem_nhdsWithin).exists
  refine ⟨t, ht_pos, ?_, ?_⟩
  · have hfun : (fun i : Fin 2 => (![t, 0] : Fin 2 → ℝ) i - (![0, 0] : Fin 2 → ℝ) i) = ![t, 0] := by
      ext i; fin_cases i <;> simp
    rw [osc, hfun]
    have hsup : (univ : Finset (Fin 2)).sup' univ_nonempty ![t, 0] = t :=
      le_antisymm (Finset.sup'_le _ _ fun i _ => by fin_cases i <;> simp [ht_pos.le])
        (Finset.le_sup' ![t, 0] (Finset.mem_univ (0 : Fin 2)))
    have hinf : (univ : Finset (Fin 2)).inf' univ_nonempty ![t, 0] = 0 :=
      le_antisymm (Finset.inf'_le ![t, 0] (Finset.mem_univ (1 : Fin 2)))
        (Finset.le_inf' _ _ fun i _ => by fin_cases i <;> simp [ht_pos.le])
    rw [hsup, hinf, sub_zero]
  · simp only [zero_add, zero_div, Real.tanh_zero, sub_zero, smul_eq_mul] at hgt
    rw [softmax_fin2_l1_eq_tanh_half ht_pos.le]
    have hmul := mul_lt_mul_of_pos_right hgt ht_pos
    rwa [inv_mul_eq_div, div_mul_cancel₀ _ ht_pos.ne'] at hmul

/-- **Sharpness of the `1` `ℓ∞` Constant:**
for every `L < 1`, there exists `t > 0` with `|![t, -t] i - ![0, 0] i| = t` such that
`L * t < ‖softmax ![t, -t] - softmax ![0, 0]‖₁`. -/
theorem softmax_linf_sharp {L : ℝ} (hL : L < 1) :
    ∃ t : ℝ, 0 < t ∧
      (∀ i : Fin 2, |(![t, -t] : Fin 2 → ℝ) i - (![0, 0] : Fin 2 → ℝ) i| = t) ∧
      L * t < ∑ i : Fin 2, |softmaxVec ![t, -t] i - softmaxVec ![0, 0] i| := by
  obtain ⟨s, hs, _, hgt⟩ := softmax_half_osc_sharp (L := L / 2) (by linarith)
  refine ⟨s / 2, half_pos hs, ?_, ?_⟩
  · intro i
    fin_cases i
    · simp [abs_of_pos (half_pos hs)]
    · simp [abs_of_pos (half_pos hs)]
  · have hshift : softmaxVec ![s / 2, -(s / 2)] = softmaxVec ![s, 0] := by
      have harg : (fun i : Fin 2 => (![s / 2, -(s / 2)] : Fin 2 → ℝ) i + s / 2) = ![s, 0] := by
        ext i; fin_cases i <;> simp
      rw [← harg, softmaxVec_shift]
    rw [hshift]
    linarith

end SoftmaxLipschitz

/-! ============================================================================
    PART II: Dobrushin Ergodicity, Universal Coupling &
             Multi-Layer Attention Rank-Collapse Contraction
    ============================================================================ -/

section DobrushinContraction

variable {ι : Type*} [Fintype ι]

/-- Folded linear readout logit `ℓ_k(ν) = ⟨a_k, ν⟩ + c_k`. -/
def readoutLogit {E K : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (a : K → E) (c : K → ℝ) (k : K) (ν : E) : ℝ :=
  inner ℝ (a k) ν + c k

/-- Row-stochastic matrix predicate: nonnegative entries with every row summing to `1`. -/
def IsRowStochastic (A : Matrix ι ι ℝ) : Prop :=
  (∀ i j, 0 ≤ A i j) ∧ (∀ i, ∑ j, A i j = 1)

/-- Row-wise softmax attention matrix `A_{ij} = exp(L_{ij}) / ∑_k exp(L_{ik})`. -/
def rowSoftmax (L : Matrix ι ι ℝ) : Matrix ι ι ℝ :=
  Matrix.of fun i j => softmaxVec (L i) j

/-- Total variation distance `d_TV(p, q) = (1/2) ∑_j |p_j - q_j|`. -/
def tvDist (p q : ι → ℝ) : ℝ :=
  (1 / 2 : ℝ) * ∑ j, |p j - q j|

/-- Overlap (minimum-mass) coefficient `∑_j min(p_j, q_j)`. -/
def overlap (p q : ι → ℝ) : ℝ :=
  ∑ j, min (p j) (q j)

theorem tvDist_nonneg (p q : ι → ℝ) : 0 ≤ tvDist p q :=
  mul_nonneg (by norm_num) (Finset.sum_nonneg fun _ _ => abs_nonneg _)

theorem tvDist_self (p : ι → ℝ) : tvDist p p = 0 := by
  simp [tvDist]

/-- Exact TV-overlap duality: for any two unit-sum vectors `p, q`,
`(1/2) ∑_j |p_j - q_j| = 1 - ∑_j min(p_j, q_j)`. -/
theorem tvDist_eq_one_sub_overlap {p q : ι → ℝ} (hp : ∑ j, p j = 1) (hq : ∑ j, q j = 1) :
    tvDist p q = 1 - overlap p q := by
  unfold tvDist overlap
  have hpt : ∀ j, |p j - q j| = p j + q j - 2 * min (p j) (q j) := by
    intro j
    rcases le_total (p j) (q j) with h | h
    · rw [abs_of_nonpos (sub_nonpos.mpr h), min_eq_left h]; ring
    · rw [abs_of_nonneg (sub_nonneg.mpr h), min_eq_right h]; ring
  simp_rw [hpt]
  rw [Finset.sum_sub_distrib, Finset.sum_add_distrib, ← Finset.mul_sum, hp, hq]
  ring

/-- Dobrushin ergodicity coefficient of a matrix `A`:
`τ(A) = (1/2) max_{i, i'} ∑_j |A_{ij} - A_{i'j}|`. -/
def dobrushin [Nonempty ι] (A : Matrix ι ι ℝ) : ℝ :=
  (1 / 2 : ℝ) * univ.sup' univ_nonempty (fun pq : ι × ι => ∑ j, |A pq.1 j - A pq.2 j|)

theorem tvDist_le_dobrushin [Nonempty ι] (A : Matrix ι ι ℝ) (i i' : ι) :
    tvDist (A i) (A i') ≤ dobrushin A := by
  unfold tvDist dobrushin
  have hle :
      (∑ j, |A i j - A i' j|) ≤
        univ.sup' univ_nonempty (fun pq : ι × ι => ∑ j, |A pq.1 j - A pq.2 j|) :=
    Finset.le_sup' (fun pq : ι × ι => ∑ j, |A pq.1 j - A pq.2 j|) (Finset.mem_univ (i, i'))
  linarith

theorem dobrushin_le_iff [Nonempty ι] (A : Matrix ι ι ℝ) (c : ℝ) :
    dobrushin A ≤ c ↔ ∀ i i' : ι, tvDist (A i) (A i') ≤ c := by
  constructor
  · intro h i i'
    exact (tvDist_le_dobrushin A i i').trans h
  · intro h
    unfold dobrushin
    have hsup :
        univ.sup' univ_nonempty (fun pq : ι × ι => ∑ j, |A pq.1 j - A pq.2 j|) ≤ 2 * c := by
      refine Finset.sup'_le _ _ fun pq _ => ?_
      have hpq := h pq.1 pq.2
      unfold tvDist at hpq
      linarith
    linarith

/-- Exact overlap formula for the Dobrushin ergodicity coefficient:
`τ(A) = 1 - min_{i, i'} ∑_j min(A_{ij}, A_{i'j})`. -/
theorem dobrushin_eq_one_sub_inf_overlap [Nonempty ι] {A : Matrix ι ι ℝ} (hA : IsRowStochastic A) :
    dobrushin A = 1 - univ.inf' univ_nonempty (fun pq : ι × ι => overlap (A pq.1) (A pq.2)) := by
  apply le_antisymm
  · rw [dobrushin_le_iff]
    intro i i'
    rw [tvDist_eq_one_sub_overlap (hA.2 i) (hA.2 i')]
    have hinf :
        univ.inf' univ_nonempty (fun pq : ι × ι => overlap (A pq.1) (A pq.2)) ≤
          overlap (A i) (A i') :=
      Finset.inf'_le (fun pq : ι × ι => overlap (A pq.1) (A pq.2)) (Finset.mem_univ (i, i'))
    linarith
  · have hle :
        1 - dobrushin A ≤
          univ.inf' univ_nonempty (fun pq : ι × ι => overlap (A pq.1) (A pq.2)) := by
      refine Finset.le_inf' _ _ fun pq _ => ?_
      have htv := tvDist_le_dobrushin A pq.1 pq.2
      rw [tvDist_eq_one_sub_overlap (hA.2 pq.1) (hA.2 pq.2)] at htv
      linarith
    linarith

theorem dobrushin_nonneg [Nonempty ι] (A : Matrix ι ι ℝ) : 0 ≤ dobrushin A := by
  obtain ⟨i₀⟩ := ‹Nonempty ι›
  exact (tvDist_nonneg (A i₀) (A i₀)).trans (tvDist_le_dobrushin A i₀ i₀)

theorem dobrushin_le_one [Nonempty ι] {A : Matrix ι ι ℝ} (hA : IsRowStochastic A) :
    dobrushin A ≤ 1 := by
  rw [dobrushin_le_iff]
  intro i i'
  rw [tvDist_eq_one_sub_overlap (hA.2 i) (hA.2 i')]
  have hnn : 0 ≤ overlap (A i) (A i') :=
    Finset.sum_nonneg fun j _ => le_min (hA.1 i j) (hA.1 i' j)
  linarith

/-- `τ(A) = 0` iff all rows of `A` are identical (rank-1 row-stochastic matrix). -/
theorem dobrushin_eq_zero_iff [Nonempty ι] (A : Matrix ι ι ℝ) :
    dobrushin A = 0 ↔ ∀ i i' j, A i j = A i' j := by
  constructor
  · intro h0 i i' j
    have htv : tvDist (A i) (A i') ≤ 0 := by
      rw [← h0]
      exact tvDist_le_dobrushin A i i'
    unfold tvDist at htv
    have hsum : ∑ k, |A i k - A i' k| = 0 :=
      le_antisymm (by linarith) (Finset.sum_nonneg fun k _ => abs_nonneg _)
    have hj : |A i j - A i' j| = 0 :=
      (Finset.sum_eq_zero_iff_of_nonneg fun k _ => abs_nonneg _).mp hsum j (Finset.mem_univ j)
    exact sub_eq_zero.mp (abs_eq_zero.mp hj)
  · intro heq
    apply le_antisymm _ (dobrushin_nonneg A)
    rw [dobrushin_le_iff]
    intro i i'
    unfold tvDist
    simp [heq i i']

/-- **Strict Contraction `< 1` under Positive Row Overlap:**
if every pair of rows `(i, i')` shares at least one strictly positive column `j`, then `τ(A) < 1`. -/
theorem dobrushin_lt_one_of_pos_overlap [Nonempty ι] {A : Matrix ι ι ℝ} (hA : IsRowStochastic A)
    (hov : ∀ i i' : ι, ∃ j : ι, 0 < A i j ∧ 0 < A i' j) :
    dobrushin A < 1 := by
  rw [dobrushin_eq_one_sub_inf_overlap hA]
  have hpos :
      0 < univ.inf' univ_nonempty (fun pq : ι × ι => overlap (A pq.1) (A pq.2)) := by
    rw [Finset.lt_inf'_iff]
    intro pq _
    obtain ⟨j, hj1, hj2⟩ := hov pq.1 pq.2
    exact Finset.sum_pos' (fun k _ => le_min (hA.1 pq.1 k) (hA.1 pq.2 k))
      ⟨j, Finset.mem_univ j, lt_min hj1 hj2⟩
  linarith

theorem rowSoftmax_isRowStochastic [Nonempty ι] (L : Matrix ι ι ℝ) :
    IsRowStochastic (rowSoftmax L) :=
  ⟨fun i j => le_of_lt (softmaxVec_pos (L i) j), fun i => softmaxVec_sum_one (L i)⟩

theorem rowSoftmax_pos [Nonempty ι] (L : Matrix ι ι ℝ) (i j : ι) :
    0 < rowSoftmax L i j :=
  softmaxVec_pos (L i) j

/-- **Every Finite-Logit Softmax Attention Matrix is a Strict Dobrushin Contraction (`τ < 1`).** -/
theorem rowSoftmax_dobrushin_lt_one [Nonempty ι] (L : Matrix ι ι ℝ) :
    dobrushin (rowSoftmax L) < 1 := by
  obtain ⟨j₀⟩ := ‹Nonempty ι›
  exact dobrushin_lt_one_of_pos_overlap (rowSoftmax_isRowStochastic L)
    (fun i i' => ⟨j₀, rowSoftmax_pos L i j₀, rowSoftmax_pos L i' j₀⟩)

/-- **Universal Coupling Inequality in Any Real Normed Space `E`:**
for any two unit-sum weight vectors `p, q : ι → ℝ`, any value map `V : ι → E`, and any pairwise
diameter bound `∀ j k, ‖V j - V k‖ ≤ D`,
`‖∑_j p_j • V_j - ∑_j q_j • V_j‖ ≤ d_TV(p, q) * D`. -/
theorem prob_diff_norm_le_tvDist_mul_diam {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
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
  · have hdouble :
        tvDist p q • ((∑ j, p j • V j) - ∑ j, q j • V j) =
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

theorem isRowStochastic_one [DecidableEq ι] : IsRowStochastic (1 : Matrix ι ι ℝ) := by
  refine ⟨fun i j => ?_, fun i => ?_⟩
  · by_cases h : i = j <;> simp [Matrix.one_apply, h]
  · simp [Matrix.one_apply]

theorem isRowStochastic_mul {A B : Matrix ι ι ℝ} (hA : IsRowStochastic A) (hB : IsRowStochastic B) :
    IsRowStochastic (A * B) := by
  refine ⟨fun i l => ?_, fun i => ?_⟩
  · rw [Matrix.mul_apply]
    exact Finset.sum_nonneg fun j _ => mul_nonneg (hA.1 i j) (hB.1 j l)
  · simp_rw [Matrix.mul_apply]
    rw [Finset.sum_comm]
    calc
      ∑ j, ∑ l, A i j * B j l = ∑ j, A i j * ∑ l, B j l :=
        Finset.sum_congr rfl fun j _ => (Finset.mul_sum _ _ _).symm
      _ = ∑ j, A i j * 1 := Finset.sum_congr rfl fun j _ => by rw [hB.2 j]
      _ = 1 := by simp [hA.2 i]

theorem isRowStochastic_pow [DecidableEq ι] {A : Matrix ι ι ℝ} (hA : IsRowStochastic A) :
    ∀ k : ℕ, IsRowStochastic (A ^ k)
  | 0 => by simpa using isRowStochastic_one
  | k + 1 => by
    rw [pow_succ]
    exact isRowStochastic_mul (isRowStochastic_pow hA k) hA

/-- **Exact Submultiplicativity of the Dobrushin Ergodicity Coefficient (`τ(A B) ≤ τ(A) τ(B)`):**
holds for every row-stochastic `A` and arbitrary real matrix `B`. -/
theorem dobrushin_mul_le [Nonempty ι] {A : Matrix ι ι ℝ} (hA : IsRowStochastic A)
    (B : Matrix ι ι ℝ) :
    dobrushin (A * B) ≤ dobrushin A * dobrushin B := by
  rw [dobrushin_le_iff]
  intro i i'
  let V : ι → PiLp 1 (fun _ : ι => ℝ) := fun j => WithLp.toLp 1 (B j)
  have hdiam : ∀ j k : ι, ‖V j - V k‖ ≤ 2 * dobrushin B := by
    intro j k
    have hnorm : ‖V j - V k‖ = ∑ l, |B j l - B k l| := by
      rw [PiLp.norm_eq_sum (p := (1 : ENNReal)) (by simp)]
      simp [V]
    rw [hnorm]
    have htv := tvDist_le_dobrushin B j k
    unfold tvDist at htv
    linarith
  have hcp := prob_diff_norm_le_tvDist_mul_diam (hA.2 i) (hA.2 i') V hdiam
  have hlhs :
      ‖∑ j, A i j • V j - ∑ j, A i' j • V j‖ = ∑ l, |(A * B) i l - (A * B) i' l| := by
    rw [PiLp.norm_eq_sum (p := (1 : ENNReal)) (by simp)]
    simp only [ENNReal.toReal_one, Real.rpow_one, one_div, inv_one, Real.norm_eq_abs]
    refine Finset.sum_congr rfl fun l _ => ?_
    simp [V, Matrix.mul_apply]
  rw [hlhs] at hcp
  have htvA : tvDist (A i) (A i') ≤ dobrushin A := tvDist_le_dobrushin A i i'
  have hBnn : 0 ≤ dobrushin B := dobrushin_nonneg B
  have h1 : tvDist ((A * B) i) ((A * B) i') ≤ tvDist (A i) (A i') * dobrushin B := by
    unfold tvDist at hcp ⊢
    linarith
  exact h1.trans (mul_le_mul_of_nonneg_right htvA hBnn)

/-- Exact power decay of the Dobrushin coefficient: `τ(A^L) ≤ τ(A)^L`. -/
theorem dobrushin_pow_le [Nonempty ι] [DecidableEq ι] {A : Matrix ι ι ℝ}
    (hA : IsRowStochastic A) :
    ∀ L : ℕ, dobrushin (A ^ L) ≤ (dobrushin A) ^ L
  | 0 => by
    rw [pow_zero, pow_zero]
    exact dobrushin_le_one isRowStochastic_one
  | L + 1 => by
    rw [pow_succ, pow_succ]
    exact (dobrushin_mul_le (isRowStochastic_pow hA L) A).trans
      (mul_le_mul_of_nonneg_right (dobrushin_pow_le hA L) (dobrushin_nonneg A))

/-- Value-tensor convex-hull diameter `diam(V) = max_{j, k} ‖V_j - V_k‖` in any normed space `E`. -/
def vecDiam [Nonempty ι] {E : Type*} [NormedAddCommGroup E] (V : ι → E) : ℝ :=
  univ.sup' univ_nonempty (fun pq : ι × ι => ‖V pq.1 - V pq.2‖)

theorem vecDiam_nonneg [Nonempty ι] {E : Type*} [NormedAddCommGroup E] (V : ι → E) :
    0 ≤ vecDiam V := by
  obtain ⟨i₀⟩ := ‹Nonempty ι›
  have h0 : (0 : ℝ) ≤ ‖V i₀ - V i₀‖ := norm_nonneg _
  exact h0.trans (Finset.le_sup' (fun pq : ι × ι => ‖V pq.1 - V pq.2‖) (Finset.mem_univ (i₀, i₀)))

/-- Linear application of an attention matrix `A` to token value vectors `V : ι → E`:
`(A V)_i = ∑_j A_{ij} • V_j`. -/
def matApply {E : Type*} [AddCommMonoid E] [Module ℝ E]
    (A : Matrix ι ι ℝ) (V : ι → E) (i : ι) : E :=
  ∑ j, A i j • V j

theorem matApply_mul {E : Type*} [AddCommGroup E] [Module ℝ E]
    (A B : Matrix ι ι ℝ) (V : ι → E) :
    matApply (A * B) V = matApply A (matApply B V) := by
  ext i
  unfold matApply
  simp_rw [Matrix.mul_apply, Finset.sum_smul, Finset.smul_sum, mul_smul]
  rw [Finset.sum_comm]

/-- **Pairwise Value-Difference Contraction:**
`∀ i i', ‖(A V)_i - (A V)_{i'}‖ ≤ τ(A) * diam(V)` in any real normed space `E`. -/
theorem matApply_diff_norm_le [Nonempty ι] {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {A : Matrix ι ι ℝ} (hA : IsRowStochastic A) (V : ι → E) (i i' : ι) :
    ‖matApply A V i - matApply A V i'‖ ≤ dobrushin A * vecDiam V := by
  have hD : ∀ j k : ι, ‖V j - V k‖ ≤ vecDiam V := fun j k =>
    Finset.le_sup' (fun pq : ι × ι => ‖V pq.1 - V pq.2‖) (Finset.mem_univ (j, k))
  have hcp := prob_diff_norm_le_tvDist_mul_diam (hA.2 i) (hA.2 i') V hD
  exact hcp.trans (mul_le_mul_of_nonneg_right (tvDist_le_dobrushin A i i') (vecDiam_nonneg V))

/-- **Exact Convex-Hull Diameter Contraction (`dobrushin_diam_contraction`):**
`diam(A V) ≤ τ(A) * diam(V)` for every row-stochastic matrix `A` and every `V : ι → E`. -/
theorem dobrushin_diam_contraction [Nonempty ι] {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {A : Matrix ι ι ℝ} (hA : IsRowStochastic A) (V : ι → E) :
    vecDiam (matApply A V) ≤ dobrushin A * vecDiam V :=
  Finset.sup'_le _ _ fun pq _ => matApply_diff_norm_le hA V pq.1 pq.2

/-- **Multi-Layer Power Contraction:** `diam(A^L V) ≤ τ(A)^L * diam(V)`. -/
theorem dobrushin_pow_diam_contraction [Nonempty ι] [DecidableEq ι]
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {A : Matrix ι ι ℝ} (hA : IsRowStochastic A) (V : ι → E) (L : ℕ) :
    vecDiam (matApply (A ^ L) V) ≤ (dobrushin A) ^ L * vecDiam V :=
  (dobrushin_diam_contraction (isRowStochastic_pow hA L) V).trans
    (mul_le_mul_of_nonneg_right (dobrushin_pow_le hA L) (vecDiam_nonneg V))

/-- **Arbitrary Layer-Sequence Contraction:** for any depth-`L` list of row-stochastic attention
matrices `As`, `diam(A_0 ⋯ A_{L-1} V) ≤ (∏_l τ(A_l)) * diam(V)`. -/
theorem dobrushin_chain_diam_contraction [Nonempty ι]
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (V : ι → E) :
    ∀ As : List (Matrix ι ι ℝ), (∀ A ∈ As, IsRowStochastic A) →
      vecDiam (As.foldr matApply V) ≤ (As.map dobrushin).prod * vecDiam V
  | [], _ => by simp
  | A :: As, hAs => by
    simp only [List.foldr_cons, List.map_cons, List.prod_cons]
    have hA : IsRowStochastic A := hAs A List.mem_cons_self
    have htail : ∀ B ∈ As, IsRowStochastic B := fun B hB => hAs B (List.mem_cons_of_mem A hB)
    calc
      vecDiam (matApply A (As.foldr matApply V))
        ≤ dobrushin A * vecDiam (As.foldr matApply V) := dobrushin_diam_contraction hA _
      _ ≤ dobrushin A * ((As.map dobrushin).prod * vecDiam V) :=
        mul_le_mul_of_nonneg_left (dobrushin_chain_diam_contraction V As htail) (dobrushin_nonneg A)
      _ = (dobrushin A * (As.map dobrushin).prod) * vecDiam V := by ring

/-- **Exponential Rank-1 Convergence across Pure-Attention Depth:**
whenever `IsRowStochastic A` and `τ(A) < 1`, `diam(A^L V) → 0` as `L → ∞`. -/
theorem dobrushin_pow_diam_tendsto_zero [Nonempty ι] [DecidableEq ι]
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {A : Matrix ι ι ℝ} (hA : IsRowStochastic A) (hlt : dobrushin A < 1) (V : ι → E) :
    Filter.Tendsto (fun L : ℕ => vecDiam (matApply (A ^ L) V)) Filter.atTop (nhds 0) := by
  have hpow : Filter.Tendsto (fun L : ℕ => (dobrushin A) ^ L * vecDiam V) Filter.atTop (nhds 0) := by
    have h0 := tendsto_pow_atTop_nhds_zero_of_lt_one (dobrushin_nonneg A) hlt
    simpa only [zero_mul] using h0.mul_const (vecDiam V)
  exact squeeze_zero (fun L => vecDiam_nonneg _)
    (fun L => dobrushin_pow_diam_contraction hA V L) hpow

/-- **Every Finite-Logit Softmax Attention Matrix Collapses Value Diameter Exponentially to `0`.** -/
theorem rowSoftmax_iterated_rank_collapse [Nonempty ι] [DecidableEq ι]
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (L : Matrix ι ι ℝ) (V : ι → E) :
    Filter.Tendsto (fun k : ℕ => vecDiam (matApply ((rowSoftmax L) ^ k) V)) Filter.atTop (nhds 0) :=
  dobrushin_pow_diam_tendsto_zero (rowSoftmax_isRowStochastic L) (rowSoftmax_dobrushin_lt_one L) V

/-- **Readout Logit Contraction Bridge:**
after a row-stochastic attention layer `A`, token-to-token linear readout logit spread is
contracted by `‖a k‖ * τ(A) * diam(V)`. -/
theorem dobrushin_readout_logit_spread_le [Nonempty ι]
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] {K : Type*}
    (a : K → E) (c : K → ℝ) (k : K) {A : Matrix ι ι ℝ} (hA : IsRowStochastic A)
    (V : ι → E) (i i' : ι) :
    |readoutLogit a c k (matApply A V i) - readoutLogit a c k (matApply A V i')| ≤
      ‖a k‖ * (dobrushin A * vecDiam V) := by
  unfold readoutLogit
  have hsub :
      (inner ℝ (a k) (matApply A V i) + c k) - (inner ℝ (a k) (matApply A V i') + c k) =
        inner ℝ (a k) (matApply A V i - matApply A V i') := by
    rw [inner_sub_right]
    ring
  rw [hsub]
  exact (abs_real_inner_le_norm (a k) (matApply A V i - matApply A V i')).trans
    (mul_le_mul_of_nonneg_left (matApply_diff_norm_le hA V i i') (norm_nonneg _))

end DobrushinContraction

/-! ============================================================================
    PART III: Grouped-Query Attention (`GQA`) Merge Ghost &
              Sequence-Length-Independent Softmax Perturbation Warranty
    ============================================================================ -/

section GQAMergeGhostAndSimplexPerturbation

/-- **Orthogonal `QK` Adapters Still Spawn Linear-Merge Routing Ghosts:**
`dq₁ = ![1, 0], dk₁ = ![0, 1]` and `dq₂ = ![0, 1], dk₂ = ![1, 0]` have `0` standalone score and
are pairwise orthogonal (`dq₁ · dq₂ = dk₁ · dk₂ = 0`), yet `(dq₁ + dq₂) · (dk₁ + dk₂) = 2 ≠ 0`. -/
theorem gqa_linear_merge_qk_routing_ghost_witness :
    ∃ (dq1 dk1 dq2 dk2 : Fin 2 → ℝ),
      (∑ j : Fin 2, dq1 j * dk1 j = 0) ∧
      (∑ j : Fin 2, dq2 j * dk2 j = 0) ∧
      (∑ j : Fin 2, dq1 j * dq2 j = 0) ∧
      (∑ j : Fin 2, dk1 j * dk2 j = 0) ∧
      (∑ j : Fin 2, (dq1 j + dq2 j) * (dk1 j + dk2 j) ≠ 0) := by
  refine ⟨![1, 0], ![0, 1], ![0, 1], ![1, 0], ?_, ?_, ?_, ?_, ?_⟩
  · simp [Fin.sum_univ_two]
  · simp [Fin.sum_univ_two]
  · simp [Fin.sum_univ_two]
  · simp [Fin.sum_univ_two]
  · simp [Fin.sum_univ_two]

/-- **Sequence-Length-Independent Softmax Attention Perturbation Bound (Calculus-Free):**
for every context length `T > 0`, uniform logit perturbation `|z'_s - z_s| ≤ ε` shifts the
`Softmax`-weighted value sum by at most `(exp(2ε) - 1) * M_v` with zero `T` dependence. -/
theorem attention_simplex_logit_perturbation_tv_bound
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {T : ℕ} (hT : 0 < T)
    (z z' : Fin T → ℝ) (v : Fin T → E)
    (ε M_v : ℝ) (hε : 0 ≤ ε) (_hM : 0 ≤ M_v)
    (hshift : ∀ s : Fin T, |z' s - z s| ≤ ε)
    (hv : ∀ s : Fin T, ‖v s‖ ≤ M_v) :
    let Z := ∑ t : Fin T, Real.exp (z t)
    let Z' := ∑ t : Fin T, Real.exp (z' t)
    ‖(∑ s : Fin T, (Real.exp (z' s) / Z') • v s) -
      (∑ s : Fin T, (Real.exp (z s) / Z) • v s)‖ ≤
      (Real.exp (2 * ε) - 1) * M_v := by
  intro Z Z'
  haveI : Nonempty (Fin T) := Fin.pos_iff_nonempty.mp hT
  have hZ_pos : 0 < Z :=
    Finset.sum_pos (fun t _ => Real.exp_pos (z t)) Finset.univ_nonempty
  have hZ'_pos : 0 < Z' :=
    Finset.sum_pos (fun t _ => Real.exp_pos (z' t)) Finset.univ_nonempty
  have hexp_lo : ∀ s : Fin T, Real.exp (-ε) * Real.exp (z s) ≤ Real.exp (z' s) := by
    intro s
    rw [← Real.exp_add]
    exact Real.exp_le_exp.mpr (by linarith [(abs_le.mp (hshift s)).1])
  have hexp_hi : ∀ s : Fin T, Real.exp (z' s) ≤ Real.exp ε * Real.exp (z s) := by
    intro s
    rw [← Real.exp_add]
    exact Real.exp_le_exp.mpr (by linarith [(abs_le.mp (hshift s)).2])
  have hZ_lo : Real.exp (-ε) * Z ≤ Z' := by
    dsimp [Z, Z']
    rw [Finset.mul_sum]
    exact Finset.sum_le_sum fun t _ => hexp_lo t
  have hZ_hi : Z' ≤ Real.exp ε * Z := by
    dsimp [Z, Z']
    rw [Finset.mul_sum]
    exact Finset.sum_le_sum fun t _ => hexp_hi t
  have hweight_diff : ∀ s : Fin T,
      |Real.exp (z' s) / Z' - Real.exp (z s) / Z| ≤
        (Real.exp (2 * ε) - 1) * (Real.exp (z s) / Z) := by
    intro s
    have hα_pos : 0 < Real.exp (z s) / Z := div_pos (Real.exp_pos (z s)) hZ_pos
    have he_neg_pos : 0 < Real.exp (-ε) := Real.exp_pos (-ε)
    have he_pos : 0 < Real.exp ε := Real.exp_pos ε
    have h_upper : Real.exp (z' s) / Z' ≤ Real.exp (2 * ε) * (Real.exp (z s) / Z) := by
      have h1 : Real.exp (z' s) / Z' ≤ (Real.exp ε * Real.exp (z s)) / (Real.exp (-ε) * Z) := by
        exact div_le_div₀ (mul_nonneg he_pos.le (Real.exp_pos (z s)).le)
          (hexp_hi s) (mul_pos he_neg_pos hZ_pos) hZ_lo
      have h2 : (Real.exp ε * Real.exp (z s)) / (Real.exp (-ε) * Z) =
          Real.exp (2 * ε) * (Real.exp (z s) / Z) := by
        have hexp2 : Real.exp ε / Real.exp (-ε) = Real.exp (2 * ε) := by
          rw [← Real.exp_sub]
          congr 1
          ring
        calc (Real.exp ε * Real.exp (z s)) / (Real.exp (-ε) * Z)
            = (Real.exp ε / Real.exp (-ε)) * (Real.exp (z s) / Z) := (div_mul_div_comm _ _ _ _).symm
          _ = Real.exp (2 * ε) * (Real.exp (z s) / Z) := by rw [hexp2]
      exact h1.trans_eq h2
    have h_lower : Real.exp (-(2 * ε)) * (Real.exp (z s) / Z) ≤ Real.exp (z' s) / Z' := by
      have h1 : (Real.exp (-ε) * Real.exp (z s)) / (Real.exp ε * Z) ≤ Real.exp (z' s) / Z' := by
        exact div_le_div₀ (Real.exp_pos (z' s)).le (hexp_lo s) hZ'_pos hZ_hi
      have h2 : (Real.exp (-ε) * Real.exp (z s)) / (Real.exp ε * Z) =
          Real.exp (-(2 * ε)) * (Real.exp (z s) / Z) := by
        have hexp2 : Real.exp (-ε) / Real.exp ε = Real.exp (-(2 * ε)) := by
          rw [← Real.exp_sub]
          congr 1
          ring
        calc (Real.exp (-ε) * Real.exp (z s)) / (Real.exp ε * Z)
            = (Real.exp (-ε) / Real.exp ε) * (Real.exp (z s) / Z) := (div_mul_div_comm _ _ _ _).symm
          _ = Real.exp (-(2 * ε)) * (Real.exp (z s) / Z) := by rw [hexp2]
      exact h2.symm.trans_le h1
    have hsym_exp : 1 - Real.exp (-(2 * ε)) ≤ Real.exp (2 * ε) - 1 := by
      have hprod : Real.exp ε * Real.exp (-ε) = 1 := by
        rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
      have he2_pos : Real.exp (2 * ε) = (Real.exp ε) ^ 2 := by
        rw [sq, ← Real.exp_add]
        congr 1; ring
      have he2_neg : Real.exp (-(2 * ε)) = (Real.exp (-ε)) ^ 2 := by
        rw [sq, ← Real.exp_add]
        congr 1; ring
      have hsos : 0 ≤ (Real.exp ε - Real.exp (-ε)) ^ 2 := sq_nonneg _
      nlinarith
    refine abs_le.mpr ⟨?_, ?_⟩
    · have hmul := mul_le_mul_of_nonneg_right hsym_exp hα_pos.le
      linarith
    · linarith
  have hsum_sub :
      (∑ s : Fin T, (Real.exp (z' s) / Z') • v s) -
        (∑ s : Fin T, (Real.exp (z s) / Z) • v s) =
        ∑ s : Fin T, ((Real.exp (z' s) / Z' - Real.exp (z s) / Z) • v s) := by
    rw [← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun s _ => (sub_smul _ _ _).symm
  rw [hsum_sub]
  have hsum_alpha : (∑ s : Fin T, Real.exp (z s) / Z) = 1 := by
    rw [← Finset.sum_div]
    exact div_self hZ_pos.ne'
  have hexp2_ge_one : 0 ≤ Real.exp (2 * ε) - 1 := by
    have h1 : (1 : ℝ) ≤ Real.exp (2 * ε) := Real.one_le_exp (by linarith)
    linarith
  calc ‖∑ s : Fin T, ((Real.exp (z' s) / Z' - Real.exp (z s) / Z) • v s)‖
      ≤ ∑ s : Fin T, ‖(Real.exp (z' s) / Z' - Real.exp (z s) / Z) • v s‖ := norm_sum_le _ _
    _ = ∑ s : Fin T, |Real.exp (z' s) / Z' - Real.exp (z s) / Z| * ‖v s‖ := by
        refine Finset.sum_congr rfl fun s _ => ?_
        rw [norm_smul, Real.norm_eq_abs]
    _ ≤ ∑ s : Fin T, ((Real.exp (2 * ε) - 1) * (Real.exp (z s) / Z)) * M_v := by
        refine Finset.sum_le_sum fun s _ => ?_
        exact mul_le_mul (hweight_diff s) (hv s) (norm_nonneg _)
          (mul_nonneg hexp2_ge_one (div_nonneg (Real.exp_pos _).le hZ_pos.le))
    _ = (Real.exp (2 * ε) - 1) * (∑ s : Fin T, Real.exp (z s) / Z) * M_v := by
        rw [← Finset.sum_mul, ← Finset.mul_sum]
    _ = (Real.exp (2 * ε) - 1) * M_v := by
        rw [hsum_alpha, mul_one]

/-- **Disjoint-Head `GQA` `OV` Zero-Ghost Merge Identity:**
assigning Task 1 and Task 2 to disjoint query-head subsets `H₁ ∩ H₂ = ∅` with unused heads zeroed
(`WO h = 0` outside `H₁ ∪ H₂`) separates `∑_h WO_h WV_{grp(h)}` additively with zero ghost terms. -/
theorem gqa_disjoint_kv_group_graft_zero_ghost {H G d : ℕ}
    (grp : Fin H → Fin G)
    (H₁ H₂ : Finset (Fin H)) (hdisj : Disjoint H₁ H₂)
    (WO : Fin H → Matrix (Fin d) (Fin d) ℝ)
    (WV : Fin G → Matrix (Fin d) (Fin d) ℝ)
    (hzero_out : ∀ h : Fin H, h ∉ H₁ ∪ H₂ → WO h = 0) :
    (∑ h : Fin H, WO h * WV (grp h)) =
      (∑ h ∈ H₁, WO h * WV (grp h)) + (∑ h ∈ H₂, WO h * WV (grp h)) := by
  ext a b
  simp only [Matrix.sum_apply, Matrix.add_apply]
  let term : Fin H → ℝ := fun h => (WO h * WV (grp h)) a b
  have hsplit := (Finset.sum_filter_add_sum_filter_not (Finset.univ : Finset (Fin H))
    (fun h : Fin H => h ∈ H₁ ∪ H₂) term).symm
  dsimp [term] at hsplit
  rw [hsplit]
  have hfilt : Finset.univ.filter (fun h : Fin H => h ∈ H₁ ∪ H₂) = H₁ ∪ H₂ := by
    ext h
    simp
  rw [hfilt, Finset.sum_union hdisj]
  have hrest :
      (∑ h ∈ Finset.univ.filter (fun h => ¬(h ∈ H₁ ∪ H₂)), (WO h * WV (grp h)) a b) = 0 := by
    refine Finset.sum_eq_zero fun h hh => ?_
    have hnot : h ∉ H₁ ∪ H₂ := (Finset.mem_filter.mp hh).2
    rw [hzero_out h hnot, Matrix.zero_mul, Matrix.zero_apply]
  linarith

end GQAMergeGhostAndSimplexPerturbation

/-! ============================================================================
    PART IV: Long-Context Needle Dilution, Logarithmic-Temperature Phase
             Transition, Attention-Sink Margin Split & Fano Entropy Bound
    ============================================================================ -/

section TemperatureSoftmaxAndHodgeHelpers

/-- Inverse-temperature-`β` softmax distribution on a finite index set `ι`. -/
def tempSoftmax {ι : Type*} [Fintype ι] (β : ℝ) (z : ι → ℝ) (i : ι) : ℝ :=
  Real.exp (β * z i) / ∑ j : ι, Real.exp (β * z j)

theorem tempSoftmax_denom_pos {ι : Type*} [Fintype ι] [Nonempty ι] (β : ℝ) (z : ι → ℝ) :
    0 < ∑ j : ι, Real.exp (β * z j) :=
  Finset.sum_pos (fun j _ => Real.exp_pos (β * z j)) Finset.univ_nonempty

theorem tempSoftmax_pos {ι : Type*} [Fintype ι] [Nonempty ι] (β : ℝ) (z : ι → ℝ) (i : ι) :
    0 < tempSoftmax β z i :=
  div_pos (Real.exp_pos (β * z i)) (tempSoftmax_denom_pos β z)

theorem tempSoftmax_sum_one {ι : Type*} [Fintype ι] [Nonempty ι] (β : ℝ) (z : ι → ℝ) :
    ∑ i : ι, tempSoftmax β z i = 1 := by
  unfold tempSoftmax
  rw [← Finset.sum_div]
  exact div_self (tempSoftmax_denom_pos β z).ne'

theorem log_tempSoftmax {ι : Type*} [Fintype ι] [Nonempty ι] (β : ℝ) (z : ι → ℝ) (i : ι) :
    Real.log (tempSoftmax β z i) = β * z i - Real.log (∑ j : ι, Real.exp (β * z j)) := by
  unfold tempSoftmax
  rw [Real.log_div (Real.exp_pos _).ne' (tempSoftmax_denom_pos β z).ne', Real.log_exp]

/-- Multiplicity-tight Top-1 probability lower bound under inverse temperature `β ≥ 0`. -/
theorem tempSoftmax_top1_ge {ι : Type*} [Fintype ι] [DecidableEq ι] [Nonempty ι]
    {β Δ : ℝ} (hβ : 0 ≤ β) (z : ι → ℝ) (i₀ : ι)
    (hgap : ∀ j : ι, j ≠ i₀ → Δ ≤ z i₀ - z j) :
    Real.exp (β * Δ) / (((Fintype.card ι : ℝ) - 1) + Real.exp (β * Δ)) ≤ tempSoftmax β z i₀ := by
  have hN1_nonneg : (0 : ℝ) ≤ (Fintype.card ι : ℝ) - 1 := by
    have : (1 : ℝ) ≤ (Fintype.card ι : ℝ) := Nat.one_le_cast.mpr Fintype.card_pos
    linarith
  have hcard_erase : ((Finset.univ.erase i₀).card : ℝ) = (Fintype.card ι : ℝ) - 1 := by
    rw [Finset.card_erase_of_mem (Finset.mem_univ i₀), Finset.card_univ,
      Nat.cast_sub Fintype.card_pos, Nat.cast_one]
  have hrest_le : ∑ j ∈ Finset.univ.erase i₀, Real.exp (β * z j) ≤
      ((Fintype.card ι : ℝ) - 1) * Real.exp (β * (z i₀ - Δ)) := by
    calc ∑ j ∈ Finset.univ.erase i₀, Real.exp (β * z j)
        ≤ ∑ _j ∈ Finset.univ.erase i₀, Real.exp (β * (z i₀ - Δ)) :=
          Finset.sum_le_sum fun j hj => Real.exp_le_exp.mpr
            (mul_le_mul_of_nonneg_left (by linarith [hgap j (Finset.mem_erase.mp hj).1]) hβ)
      _ = ((Fintype.card ι : ℝ) - 1) * Real.exp (β * (z i₀ - Δ)) := by
          rw [Finset.sum_const, nsmul_eq_mul, hcard_erase]
  have hden_le : ∑ j : ι, Real.exp (β * z j) ≤
      Real.exp (β * z i₀) + ((Fintype.card ι : ℝ) - 1) * Real.exp (β * (z i₀ - Δ)) := by
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i₀)]
    linarith
  have hrhs_pos : 0 < ((Fintype.card ι : ℝ) - 1) + Real.exp (β * Δ) := by
    linarith [Real.exp_pos (β * Δ)]
  have hexp_split : Real.exp (β * (z i₀ - Δ)) * Real.exp (β * Δ) = Real.exp (β * z i₀) := by
    rw [← Real.exp_add]; congr 1; ring
  unfold tempSoftmax
  rw [div_le_div_iff₀ hrhs_pos (tempSoftmax_denom_pos β z)]
  have hmul := mul_le_mul_of_nonneg_left hden_le (Real.exp_pos (β * Δ)).le
  calc Real.exp (β * Δ) * ∑ j : ι, Real.exp (β * z j)
      ≤ Real.exp (β * Δ) * Real.exp (β * z i₀) +
          ((Fintype.card ι : ℝ) - 1) * (Real.exp (β * (z i₀ - Δ)) * Real.exp (β * Δ)) := by linarith
    _ = Real.exp (β * z i₀) * (((Fintype.card ι : ℝ) - 1) + Real.exp (β * Δ)) := by
        rw [hexp_split]; ring

/-- Temperature-`β` row-wise softmax `A_β(L)_{ij} = exp(β L_{ij}) / ∑_k exp(β L_{ik})`. -/
def rowSoftmaxTemp {Q K : Type*} [Fintype K] (β : ℝ) (L : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  tempSoftmax β (L i) j

/-- Alternating `2 × 2` four-corner interaction (discrete 4-cycle) of a matrix `M`. -/
def fourCorner {Q K : Type*} (M : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) : ℝ :=
  M i₁ j₁ - M i₁ j₂ - M i₂ j₁ + M i₂ j₂

theorem fourCorner_log_rowSoftmaxTemp_eq {Q K : Type*} [Fintype K] [Nonempty K]
    (β : ℝ) (L : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) :
    fourCorner (fun q k => Real.log (rowSoftmaxTemp β L q k)) i₁ i₂ j₁ j₂ =
      β * fourCorner L i₁ i₂ j₁ j₂ := by
  unfold fourCorner rowSoftmaxTemp
  simp_rw [log_tempSoftmax]
  ring

/-- Rectangular Dobrushin ergodicity coefficient `τ(A) = max_{i₁, i₂} d_TV(A_{i₁}, A_{i₂})`. -/
def dobrushinCoeff {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K] (A : Q → K → ℝ) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty (fun p : Q × Q => tvDist (A p.1) (A p.2))

/-- Maximum `2 × 2` 4-cycle Hodge oscillation `Ω(L) = max_{i₁, i₂, j₁, j₂} fourCorner L i₁ i₂ j₁ j₂`. -/
def hodgeOscillation {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K]
    (L : Q → K → ℝ) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty
    (fun t : (Q × Q) × (K × K) => fourCorner L t.1.1 t.1.2 t.2.1 t.2.2)

theorem dobrushinCoeff_le_iff {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K]
    (A : Q → K → ℝ) (c : ℝ) :
    dobrushinCoeff A ≤ c ↔ ∀ i₁ i₂ : Q, tvDist (A i₁) (A i₂) ≤ c := by
  unfold dobrushinCoeff
  rw [Finset.sup'_le_iff]
  constructor
  · intro h i₁ i₂; exact h (i₁, i₂) (Finset.mem_univ _)
  · intro h ⟨i₁, i₂⟩ _; exact h i₁ i₂

theorem fourCorner_le_hodgeOscillation {Q K : Type*} [Fintype Q] [Nonempty Q]
    [Fintype K] [Nonempty K] (L : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) :
    fourCorner L i₁ i₂ j₁ j₂ ≤ hodgeOscillation L :=
  Finset.le_sup' (fun t : (Q × Q) × (K × K) => fourCorner L t.1.1 t.1.2 t.2.1 t.2.2)
    (Finset.mem_univ ((i₁, i₂), (j₁, j₂)))

private theorem tvDist_eq_sum_posPart {K : Type*} [Fintype K] (p q : K → ℝ)
    (heq : ∑ j : K, p j = ∑ j : K, q j) :
    tvDist p q = ∑ j : K, max (p j - q j) 0 ∧ tvDist p q = ∑ j : K, max (q j - p j) 0 := by
  have hdiff_zero : ∑ j : K, (p j - q j) = 0 := by
    rw [Finset.sum_sub_distrib, heq, sub_self]
  have hpos_id : ∀ x : ℝ, x + |x| = 2 * max x 0 := by
    intro x
    rcases le_total 0 x with hx | hx
    · rw [abs_of_nonneg hx, max_eq_left hx]; ring
    · rw [abs_of_nonpos hx, max_eq_right hx]; ring
  have hneg_id : ∀ x : ℝ, |x| - x = 2 * max (-x) 0 := by
    intro x
    rcases le_total 0 x with hx | hx
    · rw [abs_of_nonneg hx, max_eq_right (neg_nonpos.mpr hx)]; ring
    · rw [abs_of_nonpos hx, max_eq_left (neg_nonneg.mpr hx)]; ring
  have h1 : 2 * ∑ j : K, max (p j - q j) 0 = ∑ j : K, |p j - q j| := by
    rw [Finset.mul_sum]
    have hs : ∑ j : K, 2 * max (p j - q j) 0 = ∑ j : K, ((p j - q j) + |p j - q j|) :=
      Finset.sum_congr rfl fun j _ => (hpos_id (p j - q j)).symm
    rw [hs, Finset.sum_add_distrib, hdiff_zero, zero_add]
  have h2 : 2 * ∑ j : K, max (q j - p j) 0 = ∑ j : K, |p j - q j| := by
    rw [Finset.mul_sum]
    have hs : ∑ j : K, 2 * max (q j - p j) 0 = ∑ j : K, (|p j - q j| - (p j - q j)) :=
      Finset.sum_congr rfl fun j _ => by
        have : q j - p j = -(p j - q j) := by ring
        rw [this, ← hneg_id (p j - q j)]
    rw [hs, Finset.sum_sub_distrib, hdiff_zero, sub_zero]
  unfold tvDist
  exact ⟨by linarith, by linarith⟩

private theorem birkhoff_tv_ratio_bound {K : Type*} [Fintype K] (p q : K → ℝ) {m M : ℝ}
    (hmM : m < M) (hp : ∑ j : K, p j = 1) (hq : ∑ j : K, q j = 1)
    (hlo : ∀ j : K, m * q j ≤ p j) (hhi : ∀ j : K, p j ≤ M * q j) :
    tvDist p q ≤ (M - 1) * (1 - m) / (M - m) := by
  classical
  have hm1 : m ≤ 1 := by
    have hs : ∑ j : K, m * q j ≤ ∑ j : K, p j := Finset.sum_le_sum fun j _ => hlo j
    rw [← Finset.mul_sum, hq, hp, mul_one] at hs
    exact hs
  have h1M : 1 ≤ M := by
    have hs : ∑ j : K, p j ≤ ∑ j : K, M * q j := Finset.sum_le_sum fun j _ => hhi j
    rw [← Finset.mul_sum, hq, hp, mul_one] at hs
    exact hs
  let S : Finset K := Finset.univ.filter (fun j => q j ≤ p j)
  let a : ℝ := ∑ j ∈ S, q j
  have hcompl : ∑ j ∈ Sᶜ, q j = 1 - a := by
    have hadd := Finset.sum_add_sum_compl S q
    rw [hq] at hadd
    dsimp [a]
    linarith
  have htv_S : tvDist p q ≤ (M - 1) * a := by
    rw [(tvDist_eq_sum_posPart p q (hp.trans hq.symm)).1]
    have hsplit : ∑ j : K, max (p j - q j) 0 = ∑ j ∈ S, (p j - q j) := by
      rw [← Finset.sum_add_sum_compl S]
      have hS : ∑ j ∈ S, max (p j - q j) 0 = ∑ j ∈ S, (p j - q j) :=
        Finset.sum_congr rfl fun j hj =>
          max_eq_left (sub_nonneg.mpr (Finset.mem_filter.mp hj).2)
      have hSc : ∑ j ∈ Sᶜ, max (p j - q j) 0 = 0 :=
        Finset.sum_eq_zero fun j hj => by
          have hlt : p j < q j := by
            have := Finset.mem_compl.mp hj
            simp only [S, Finset.mem_filter, Finset.mem_univ, true_and, not_le] at this
            exact this
          exact max_eq_right (sub_nonpos.mpr hlt.le)
      rw [hS, hSc, add_zero]
    rw [hsplit]
    dsimp [a]
    rw [Finset.mul_sum]
    exact Finset.sum_le_sum fun j _ => by linarith [hhi j]
  have htv_Sc : tvDist p q ≤ (1 - m) * (1 - a) := by
    rw [(tvDist_eq_sum_posPart p q (hp.trans hq.symm)).2]
    have hsplit : ∑ j : K, max (q j - p j) 0 = ∑ j ∈ Sᶜ, (q j - p j) := by
      rw [← Finset.sum_add_sum_compl S]
      have hS : ∑ j ∈ S, max (q j - p j) 0 = 0 :=
        Finset.sum_eq_zero fun j hj =>
          max_eq_right (sub_nonpos.mpr (Finset.mem_filter.mp hj).2)
      have hSc : ∑ j ∈ Sᶜ, max (q j - p j) 0 = ∑ j ∈ Sᶜ, (q j - p j) :=
        Finset.sum_congr rfl fun j hj => by
          have hlt : p j < q j := by
            have := Finset.mem_compl.mp hj
            simp only [S, Finset.mem_filter, Finset.mem_univ, true_and, not_le] at this
            exact this
          exact max_eq_left (sub_nonneg.mpr hlt.le)
      rw [hS, hSc, zero_add]
    rw [hsplit, ← hcompl, Finset.mul_sum]
    exact Finset.sum_le_sum fun j _ => by linarith [hlo j]
  have hcomb : (M - m) * tvDist p q ≤ (M - 1) * (1 - m) := by
    have h1 := mul_le_mul_of_nonneg_left htv_S (sub_nonneg.mpr hm1)
    have h2 := mul_le_mul_of_nonneg_left htv_Sc (sub_nonneg.mpr h1M)
    linarith
  exact (le_div_iff₀ (sub_pos.mpr hmM)).mpr (by linarith)

private theorem birkhoff_amgm_ratio {m M : ℝ} (hm : 0 < m) (hmM : m < M) :
    (M - 1) * (1 - m) / (M - m) ≤ (Real.sqrt (M / m) - 1) / (Real.sqrt (M / m) + 1) := by
  have hM : 0 < M := lt_trans hm hmM
  have hsm : 0 < Real.sqrt m := Real.sqrt_pos.mpr hm
  have hsM : 0 < Real.sqrt M := Real.sqrt_pos.mpr hM
  have hsqrt_div : Real.sqrt (M / m) = Real.sqrt M / Real.sqrt m := Real.sqrt_div hM.le m
  have hrhs_eq : (Real.sqrt (M / m) - 1) / (Real.sqrt (M / m) + 1) =
      (Real.sqrt M - Real.sqrt m) ^ 2 / (M - m) := by
    rw [hsqrt_div]
    have hsum_pos : 0 < Real.sqrt M + Real.sqrt m := add_pos hsM hsm
    have hdiff_sq : (Real.sqrt M - Real.sqrt m) * (Real.sqrt M + Real.sqrt m) = M - m := by
      have : (Real.sqrt M) ^ 2 - (Real.sqrt m) ^ 2 = M - m := by
        rw [Real.sq_sqrt hM.le, Real.sq_sqrt hm.le]
      linarith
    have h1 : (Real.sqrt M / Real.sqrt m - 1) / (Real.sqrt M / Real.sqrt m + 1) =
        (Real.sqrt M - Real.sqrt m) / (Real.sqrt M + Real.sqrt m) := by
      field_simp [hsm.ne', hsum_pos.ne']
    rw [h1, div_eq_div_iff hsum_pos.ne' (sub_pos.mpr hmM).ne']
    nlinarith
  rw [hrhs_eq]
  apply div_le_div_of_nonneg_right _ (sub_pos.mpr hmM).le
  have hexcess : (Real.sqrt M - Real.sqrt m) ^ 2 - (M - 1) * (1 - m) =
      (Real.sqrt M * Real.sqrt m - 1) ^ 2 := by
    have hsqM : Real.sqrt M ^ 2 = M := Real.sq_sqrt hM.le
    have hsqm : Real.sqrt m ^ 2 = m := Real.sq_sqrt hm.le
    nlinarith
  nlinarith [sq_nonneg (Real.sqrt M * Real.sqrt m - 1)]

private theorem sqrt_ratio_eq_tanh_log {R : ℝ} (hR : 0 < R) :
    (Real.sqrt R - 1) / (Real.sqrt R + 1) = Real.tanh (Real.log R / 4) := by
  set t := Real.log R / 4
  have het_pos : 0 < Real.exp t := Real.exp_pos t
  have hsqrt_eq : Real.sqrt R = Real.exp (2 * t) := by
    have h2t : 2 * t = Real.log R / 2 := by dsimp [t]; ring
    rw [h2t]
    have hsq : Real.exp (Real.log R / 2) ^ 2 = R := by
      rw [← Real.exp_nat_mul]
      have : (2 : ℕ) * (Real.log R / 2) = Real.log R := by push_cast; ring
      rw [this, Real.exp_log hR]
    have hnn : 0 ≤ Real.exp (Real.log R / 2) := (Real.exp_pos _).le
    exact (Real.sqrt_eq_iff_eq_sq hR.le hnn).mpr hsq.symm
  rw [hsqrt_eq, Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq]
  have hexp2 : Real.exp (2 * t) = Real.exp t * Real.exp t := by
    rw [← Real.exp_add]; congr 1; ring
  have hexpneg : Real.exp (-t) = (Real.exp t)⁻¹ := Real.exp_neg t
  rw [hexp2, hexpneg]
  field_simp [het_pos.ne']

private theorem tanh_mono {x y : ℝ} (hxy : x ≤ y) : Real.tanh x ≤ Real.tanh y := by
  rw [Real.tanh_eq_sinh_div_cosh, Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq,
    Real.sinh_eq, Real.cosh_eq]
  have hcx : 0 < (Real.exp x + Real.exp (-x)) / 2 := by positivity
  have hcy : 0 < (Real.exp y + Real.exp (-y)) / 2 := by positivity
  rw [div_le_div_iff₀ hcx hcy]
  have h1 : Real.exp x ≤ Real.exp y := Real.exp_le_exp.mpr hxy
  have h2 : Real.exp (-y) ≤ Real.exp (-x) := Real.exp_le_exp.mpr (by linarith)
  have hprod : Real.exp x * Real.exp (-y) ≤ Real.exp y * Real.exp (-x) :=
    mul_le_mul h1 h2 (Real.exp_pos _).le (Real.exp_pos _).le
  linarith

private theorem tanh_lt_one (x : ℝ) : Real.tanh x < 1 := by
  rw [Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq]
  have hc : 0 < (Real.exp x + Real.exp (-x)) / 2 := by positivity
  rw [div_lt_one hc]
  linarith [Real.exp_pos (-x)]

/-- **Birkhoff–Hopf–Seneta TV Contraction Theorem:**
for any positive distributions `p, q` on finite nonempty `K` whose log-ratio oscillation satisfies
`∀ j k, log (p_j / q_j) - log (p_k / q_k) ≤ Ω`, `d_TV(p, q) ≤ Real.tanh (Ω / 4)`. -/
theorem birkhoff_hopf_tv_le_tanh {K : Type*} [Fintype K] [Nonempty K] (p q : K → ℝ) {Ω : ℝ}
    (hp0 : ∀ j : K, 0 < p j) (hq0 : ∀ j : K, 0 < q j)
    (hp : ∑ j : K, p j = 1) (hq : ∑ j : K, q j = 1)
    (hosc : ∀ j k : K, Real.log (p j / q j) - Real.log (p k / q k) ≤ Ω) :
    tvDist p q ≤ Real.tanh (Ω / 4) := by
  obtain ⟨j_min, _, hj_min⟩ := Finset.exists_min_image Finset.univ (fun j => p j / q j)
    Finset.univ_nonempty
  obtain ⟨j_max, _, hj_max⟩ := Finset.exists_max_image Finset.univ (fun j => p j / q j)
    Finset.univ_nonempty
  set m := p j_min / q j_min
  set M := p j_max / q j_max
  have hm : 0 < m := div_pos (hp0 j_min) (hq0 j_min)
  have hM : 0 < M := div_pos (hp0 j_max) (hq0 j_max)
  have hlo : ∀ j : K, m * q j ≤ p j := fun j =>
    (le_div_iff₀ (hq0 j)).mp (hj_min j (Finset.mem_univ j))
  have hhi : ∀ j : K, p j ≤ M * q j := fun j =>
    (div_le_iff₀ (hq0 j)).mp (hj_max j (Finset.mem_univ j))
  have hmM_le : m ≤ M := hj_min j_max (Finset.mem_univ j_max)
  have hlogR : Real.log (M / m) ≤ Ω := by
    rw [Real.log_div hM.ne' hm.ne']
    exact hosc j_max j_min
  rcases eq_or_lt_of_le hmM_le with heq | hmM
  · have hΩ0 : 0 ≤ Ω := by
      have := hosc j_min j_min
      linarith
    have hm1 : m = 1 := by
      have hs1 : ∑ j : K, m * q j ≤ ∑ j : K, p j := Finset.sum_le_sum fun j _ => hlo j
      have hs2 : ∑ j : K, p j ≤ ∑ j : K, M * q j := Finset.sum_le_sum fun j _ => hhi j
      rw [← Finset.mul_sum, hq, hp, mul_one] at hs1 hs2
      linarith
    have hpq : p = q := by
      funext j
      have h1 := hlo j
      have h2 := hhi j
      rw [← heq] at h2
      rw [hm1, one_mul] at h1 h2
      linarith
    rw [hpq, tvDist_self]
    have h0 : Real.tanh 0 = 0 := by simp [Real.tanh_eq_sinh_div_cosh]
    rw [← h0]
    exact tanh_mono (by linarith)
  · have h1 := birkhoff_tv_ratio_bound p q hmM hp hq hlo hhi
    have h2 := birkhoff_amgm_ratio hm hmM
    have h3 := sqrt_ratio_eq_tanh_log (div_pos hM hm)
    have h4 := tanh_mono (div_le_div_of_nonneg_right hlogR (by norm_num : (0 : ℝ) ≤ 4))
    linarith

/-- **Birkhoff–Dobrushin–Hodge Softmax Contraction:**
for every `β ≥ 0` and logit matrix `L : Q → K → ℝ`,
`τ(rowSoftmaxTemp β L) ≤ Real.tanh (β * Ω(L) / 4) < 1`. -/
theorem dobrushin_rowSoftmaxTemp_le_tanh_hodge {Q K : Type*} [Fintype Q] [Nonempty Q]
    [Fintype K] [Nonempty K] (β : ℝ) (hβ : 0 ≤ β) (L : Q → K → ℝ) :
    dobrushinCoeff (rowSoftmaxTemp β L) ≤ Real.tanh (β * hodgeOscillation L / 4) ∧
      dobrushinCoeff (rowSoftmaxTemp β L) < 1 := by
  have hbound : dobrushinCoeff (rowSoftmaxTemp β L) ≤ Real.tanh (β * hodgeOscillation L / 4) := by
    rw [dobrushinCoeff_le_iff]
    intro i₁ i₂
    have hp0 : ∀ j : K, 0 < rowSoftmaxTemp β L i₁ j := fun j => tempSoftmax_pos β (L i₁) j
    have hq0 : ∀ j : K, 0 < rowSoftmaxTemp β L i₂ j := fun j => tempSoftmax_pos β (L i₂) j
    have hp1 : ∑ j : K, rowSoftmaxTemp β L i₁ j = 1 := tempSoftmax_sum_one β (L i₁)
    have hq1 : ∑ j : K, rowSoftmaxTemp β L i₂ j = 1 := tempSoftmax_sum_one β (L i₂)
    refine birkhoff_hopf_tv_le_tanh (rowSoftmaxTemp β L i₁) (rowSoftmaxTemp β L i₂)
      hp0 hq0 hp1 hq1 ?_
    intro j₁ j₂
    rw [Real.log_div (hp0 j₁).ne' (hq0 j₁).ne', Real.log_div (hp0 j₂).ne' (hq0 j₂).ne']
    have hfc := fourCorner_log_rowSoftmaxTemp_eq β L i₁ i₂ j₁ j₂
    unfold fourCorner at hfc
    have hlog_eq : Real.log (rowSoftmaxTemp β L i₁ j₁) - Real.log (rowSoftmaxTemp β L i₂ j₁) -
        (Real.log (rowSoftmaxTemp β L i₁ j₂) - Real.log (rowSoftmaxTemp β L i₂ j₂)) =
        β * fourCorner L i₁ i₂ j₁ j₂ := by
      unfold fourCorner
      linarith
    rw [hlog_eq]
    exact mul_le_mul_of_nonneg_left (fourCorner_le_hodgeOscillation L i₁ i₂ j₁ j₂) hβ
  exact ⟨hbound, lt_of_le_of_lt hbound (tanh_lt_one _)⟩

end TemperatureSoftmaxAndHodgeHelpers

section NeedleDilution

/-- Worst-case needle attention mass at context length `N`, inverse temperature `β`, and minimum
needle-over-distractor logit gap `Δ`: `1 / (1 + (N - 1) exp(-β Δ))`. -/
def needleMassBound (N : ℕ) (β Δ : ℝ) : ℝ :=
  1 / (1 + ((N : ℝ) - 1) * Real.exp (-(β * Δ)))

/-- Equivalent exponential ratio form matching `tempSoftmax_top1_ge`. -/
theorem needleMassBound_eq_exp_form (N : ℕ) (β Δ : ℝ) :
    needleMassBound N β Δ = Real.exp (β * Δ) / (((N : ℝ) - 1) + Real.exp (β * Δ)) := by
  unfold needleMassBound
  have he : Real.exp (β * Δ) ≠ 0 := Real.exp_ne_zero _
  rw [Real.exp_neg]
  field_simp [he]
  ring

theorem needleMassBound_pos {N : ℕ} (hN : 1 ≤ N) (β Δ : ℝ) : 0 < needleMassBound N β Δ := by
  unfold needleMassBound
  have h1 : (0 : ℝ) ≤ (N : ℝ) - 1 := by
    have : (1 : ℝ) ≤ (N : ℝ) := Nat.one_le_cast.mpr hN
    linarith
  have hden : 0 < 1 + ((N : ℝ) - 1) * Real.exp (-(β * Δ)) := by
    have : 0 ≤ ((N : ℝ) - 1) * Real.exp (-(β * Δ)) := mul_nonneg h1 (Real.exp_pos _).le
    linarith
  exact div_pos one_pos hden

theorem needleMassBound_le_one {N : ℕ} (hN : 1 ≤ N) (β Δ : ℝ) : needleMassBound N β Δ ≤ 1 := by
  unfold needleMassBound
  have h1 : (0 : ℝ) ≤ (N : ℝ) - 1 := by
    have : (1 : ℝ) ≤ (N : ℝ) := Nat.one_le_cast.mpr hN
    linarith
  have hnn : 0 ≤ ((N : ℝ) - 1) * Real.exp (-(β * Δ)) := mul_nonneg h1 (Real.exp_pos _).le
  rw [div_le_one (by linarith)]
  linarith

/-- **Needle Attention Mass Lower Bound:**
for any key logits `z` with needle `i₀` outscoring every distractor `j ≠ i₀` by at least `Δ`,
`1 / (1 + (N - 1) exp(-β Δ)) ≤ tempSoftmax β z i₀`. -/
theorem needle_mass_ge {ι : Type*} [Fintype ι] [DecidableEq ι] [Nonempty ι]
    {β Δ : ℝ} (hβ : 0 ≤ β) (z : ι → ℝ) (i₀ : ι)
    (hgap : ∀ j : ι, j ≠ i₀ → Δ ≤ z i₀ - z j) :
    needleMassBound (Fintype.card ι) β Δ ≤ tempSoftmax β z i₀ := by
  rw [needleMassBound_eq_exp_form]
  exact tempSoftmax_top1_ge hβ z i₀ hgap

/-- **Exact Attainment at Uniform Distractors:**
when all `N - 1` distractors sit at `z₀ - Δ`, needle attention mass equals `needleMassBound` identically. -/
theorem needle_mass_uniform_eq {ι : Type*} [Fintype ι] [DecidableEq ι] [Nonempty ι]
    (β z₀ Δ : ℝ) (i₀ : ι) :
    tempSoftmax β (fun j => if j = i₀ then z₀ else z₀ - Δ) i₀ =
      needleMassBound (Fintype.card ι) β Δ := by
  unfold tempSoftmax needleMassBound
  have hcard_erase : ((Finset.univ.erase i₀).card : ℝ) = (Fintype.card ι : ℝ) - 1 := by
    rw [Finset.card_erase_of_mem (Finset.mem_univ i₀), Finset.card_univ,
      Nat.cast_sub Fintype.card_pos, Nat.cast_one]
  have hden :
      ∑ j : ι, Real.exp (β * (if j = i₀ then z₀ else z₀ - Δ)) =
        Real.exp (β * z₀) * (1 + ((Fintype.card ι : ℝ) - 1) * Real.exp (-(β * Δ))) := by
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i₀)]
    simp only [↓reduceIte]
    have hrest :
        ∑ j ∈ Finset.univ.erase i₀, Real.exp (β * (if j = i₀ then z₀ else z₀ - Δ)) =
          ((Fintype.card ι : ℝ) - 1) * Real.exp (β * (z₀ - Δ)) := by
      have hconst :
          ∑ j ∈ Finset.univ.erase i₀, Real.exp (β * (if j = i₀ then z₀ else z₀ - Δ)) =
            ∑ _j ∈ Finset.univ.erase i₀, Real.exp (β * (z₀ - Δ)) := by
        refine Finset.sum_congr rfl fun j hj => ?_
        have hne : j ≠ i₀ := (Finset.mem_erase.mp hj).1
        simp [hne]
      rw [hconst, Finset.sum_const, nsmul_eq_mul, hcard_erase]
    rw [hrest]
    have hexp : Real.exp (β * (z₀ - Δ)) = Real.exp (β * z₀) * Real.exp (-(β * Δ)) := by
      rw [← Real.exp_add]
      congr 1
      ring
    rw [hexp]
    ring
  simp only [↓reduceIte, hden]
  have he : Real.exp (β * z₀) ≠ 0 := Real.exp_ne_zero _
  have hden_pos : 0 < 1 + ((Fintype.card ι : ℝ) - 1) * Real.exp (-(β * Δ)) := by
    have h1 : (0 : ℝ) ≤ (Fintype.card ι : ℝ) - 1 := by
      have : (1 : ℝ) ≤ (Fintype.card ι : ℝ) := Nat.one_le_cast.mpr Fintype.card_pos
      linarith
    linarith [mul_nonneg h1 (Real.exp_pos (-(β * Δ))).le]
  field_simp [he, hden_pos.ne']

/-- **Sharp `log N` Logit-Margin Tax (`needle_mass_ge_iff_log_margin`):**
for context length `N ≥ 2` and target attention mass `τ ∈ (0, 1)`, the worst-case needle mass
satisfies `τ ≤ 1 / (1 + (N - 1) exp(-β Δ))` **if and only if**
`log ((τ / (1 - τ)) * (N - 1)) ≤ β * Δ`. -/
theorem needle_mass_ge_iff_log_margin {N : ℕ} (hN : 2 ≤ N) (β Δ : ℝ)
    {τ : ℝ} (hτ0 : 0 < τ) (hτ1 : τ < 1) :
    τ ≤ needleMassBound N β Δ ↔ Real.log ((τ / (1 - τ)) * ((N : ℝ) - 1)) ≤ β * Δ := by
  have hN1_pos : (0 : ℝ) < (N : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (N : ℝ) := Nat.ofNat_le_cast.mpr hN
    linarith
  have h1τ_pos : 0 < 1 - τ := sub_pos.mpr hτ1
  have hden_pos : 0 < 1 + ((N : ℝ) - 1) * Real.exp (-(β * Δ)) := by positivity
  have harg_pos : 0 < (τ / (1 - τ)) * ((N : ℝ) - 1) := by positivity
  unfold needleMassBound
  rw [le_div_iff₀ hden_pos, Real.log_le_iff_le_exp harg_pos]
  constructor
  · intro h
    have h1 : τ * ((N : ℝ) - 1) * Real.exp (-(β * Δ)) ≤ 1 - τ := by linarith
    have h2 : (τ / (1 - τ)) * ((N : ℝ) - 1) * Real.exp (-(β * Δ)) ≤ 1 := by
      rw [div_mul_eq_mul_div, div_mul_eq_mul_div, div_le_one h1τ_pos]
      exact h1
    have hmul := mul_le_mul_of_nonneg_right h2 (Real.exp_pos (β * Δ)).le
    rw [mul_assoc, ← Real.exp_add, neg_add_cancel, Real.exp_zero, mul_one, one_mul] at hmul
    exact hmul
  · intro h
    have hmul := mul_le_mul_of_nonneg_right h (Real.exp_pos (-(β * Δ))).le
    rw [← Real.exp_add, add_neg_cancel, Real.exp_zero] at hmul
    have h1 : τ * ((N : ℝ) - 1) * Real.exp (-(β * Δ)) ≤ 1 - τ := by
      rw [div_mul_eq_mul_div, div_mul_eq_mul_div, div_le_one h1τ_pos] at hmul
      exact hmul
    linarith

/-- Uniform-distractor specialization of the exact `log N` margin tax. -/
theorem needle_mass_uniform_ge_iff_log_margin {ι : Type*} [Fintype ι] [DecidableEq ι]
    (hN : 2 ≤ Fintype.card ι) (β z₀ Δ : ℝ) (i₀ : ι)
    {τ : ℝ} (hτ0 : 0 < τ) (hτ1 : τ < 1) :
    τ ≤ tempSoftmax β (fun j => if j = i₀ then z₀ else z₀ - Δ) i₀ ↔
      Real.log ((τ / (1 - τ)) * ((Fintype.card ι : ℝ) - 1)) ≤ β * Δ := by
  haveI : Nonempty ι := Fintype.card_pos_iff.mp (by omega)
  rw [needle_mass_uniform_eq β z₀ Δ i₀]
  exact needle_mass_ge_iff_log_margin hN β Δ hτ0 hτ1

/-- **Constant-Temperature Long-Context Dispersion:** for any fixed `β, Δ : ℝ`,
`needleMassBound N β Δ → 0` as context length `N → ∞`. -/
theorem needle_mass_const_temp_tendsto_zero (β Δ : ℝ) :
    Tendsto (fun N : ℕ => needleMassBound N β Δ) atTop (nhds 0) := by
  unfold needleMassBound
  have hcast : Tendsto (fun N : ℕ => (N : ℝ)) atTop atTop := tendsto_natCast_atTop_atTop
  have hsub : Tendsto (fun N : ℕ => (N : ℝ) - 1) atTop atTop :=
    hcast.atTop_add tendsto_const_nhds
  have hmul : Tendsto (fun N : ℕ => ((N : ℝ) - 1) * Real.exp (-(β * Δ))) atTop atTop :=
    hsub.atTop_mul_const (Real.exp_pos _)
  have hden : Tendsto (fun N : ℕ => 1 + ((N : ℝ) - 1) * Real.exp (-(β * Δ))) atTop atTop :=
    tendsto_const_nhds.add_atTop hmul
  exact tendsto_const_nhds.div_atTop hden

end NeedleDilution

section LogTemperaturePhaseTransition

/-- Needle attention mass under logarithmic temperature scaling `β(N) = c * log N`. -/
def logScaledNeedleMass (c Δ : ℝ) (N : ℕ) : ℝ :=
  needleMassBound N (c * Real.log (N : ℝ)) Δ

/-- Exact power-law reduction for `N ≥ 1`:
`logScaledNeedleMass c Δ N = 1 / (1 + (1 - N⁻¹) * N ^ (1 - c * Δ))`. -/
theorem logScaledNeedleMass_eq (c Δ : ℝ) {N : ℕ} (hN : 1 ≤ N) :
    logScaledNeedleMass c Δ N =
      1 / (1 + (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ)) := by
  have hNpos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr (by omega)
  unfold logScaledNeedleMass needleMassBound
  have hexp : Real.exp (-(c * Real.log (N : ℝ) * Δ)) = (N : ℝ) ^ (-(c * Δ)) := by
    rw [Real.rpow_def_of_pos hNpos]
    congr 1
    ring
  have hpow : (N : ℝ) * (N : ℝ) ^ (-(c * Δ)) = (N : ℝ) ^ (1 - c * Δ) := by
    calc
      (N : ℝ) * (N : ℝ) ^ (-(c * Δ))
        = (N : ℝ) ^ (1 : ℝ) * (N : ℝ) ^ (-(c * Δ)) := by rw [Real.rpow_one]
      _ = (N : ℝ) ^ ((1 : ℝ) + -(c * Δ)) := (Real.rpow_add hNpos _ _).symm
      _ = (N : ℝ) ^ (1 - c * Δ) := by congr 1
  have hfac : ((N : ℝ) - 1) * (N : ℝ) ^ (-(c * Δ)) = (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ) := by
    rw [← hpow]
    have hNne : (N : ℝ) ≠ 0 := hNpos.ne'
    calc
      ((N : ℝ) - 1) * (N : ℝ) ^ (-(c * Δ))
        = (1 - (N : ℝ)⁻¹) * (N : ℝ) * (N : ℝ) ^ (-(c * Δ)) := by field_simp [hNne]
      _ = (1 - (N : ℝ)⁻¹) * ((N : ℝ) * (N : ℝ) ^ (-(c * Δ))) := by ring
  rw [hexp, hfac]

/-- At the critical point `c * Δ = 1`, `logScaledNeedleMass c Δ N = N / (2 N - 1)` for all `N ≥ 1`. -/
theorem logScaledNeedleMass_critical_eq {c Δ : ℝ} (hcrit : c * Δ = 1) {N : ℕ} (hN : 1 ≤ N) :
    logScaledNeedleMass c Δ N = (N : ℝ) / (2 * (N : ℝ) - 1) := by
  rw [logScaledNeedleMass_eq c Δ hN, hcrit, sub_self, Real.rpow_zero, mul_one]
  have hNne : (N : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  field_simp [hNne]
  ring

/-- **Subcritical Phase (`c * Δ < 1`):** needle mass disperses to `0` as `N → ∞`. -/
theorem needle_phase_subcritical {c Δ : ℝ} (hsub : c * Δ < 1) :
    Tendsto (logScaledNeedleMass c Δ) atTop (nhds 0) := by
  have hpos_exp : 0 < 1 - c * Δ := sub_pos.mpr hsub
  have hcast : Tendsto (fun N : ℕ => (N : ℝ)) atTop atTop := tendsto_natCast_atTop_atTop
  have hinv : Tendsto (fun N : ℕ => (N : ℝ)⁻¹) atTop (nhds 0) :=
    tendsto_inv_atTop_zero.comp hcast
  have hcoef : Tendsto (fun N : ℕ => 1 - (N : ℝ)⁻¹) atTop (nhds 1) := by
    simpa only [sub_zero] using tendsto_const_nhds.sub hinv
  have hpow : Tendsto (fun N : ℕ => (N : ℝ) ^ (1 - c * Δ)) atTop atTop :=
    (tendsto_rpow_atTop hpos_exp).comp hcast
  have hprod : Tendsto (fun N : ℕ => (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ)) atTop atTop :=
    Tendsto.pos_mul_atTop one_pos hcoef hpow
  have hden : Tendsto (fun N : ℕ => 1 + (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ)) atTop atTop :=
    tendsto_const_nhds.add_atTop hprod
  have hlim : Tendsto (fun N : ℕ => 1 / (1 + (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ)))
      atTop (nhds 0) :=
    tendsto_const_nhds.div_atTop hden
  refine hlim.congr' ?_
  filter_upwards [eventually_ge_atTop (1 : ℕ)] with N hN
  exact (logScaledNeedleMass_eq c Δ hN).symm

/-- **Critical Phase (`c * Δ = 1`):** needle mass converges to the exact non-degenerate limit `1 / 2`. -/
theorem needle_phase_critical {c Δ : ℝ} (hcrit : c * Δ = 1) :
    Tendsto (logScaledNeedleMass c Δ) atTop (nhds (1 / 2)) := by
  have hcast : Tendsto (fun N : ℕ => (N : ℝ)) atTop atTop := tendsto_natCast_atTop_atTop
  have hinv : Tendsto (fun N : ℕ => (N : ℝ)⁻¹) atTop (nhds 0) :=
    tendsto_inv_atTop_zero.comp hcast
  have hden : Tendsto (fun N : ℕ => 1 + (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ))
      atTop (nhds 2) := by
    have h2 : (1 : ℝ) + (1 - 0) * 1 = 2 := by norm_num
    rw [hcrit, sub_self]
    have hlim : Tendsto (fun N : ℕ => 1 + (1 - (N : ℝ)⁻¹) * (1 : ℝ)) atTop (nhds 2) := by
      have h0 : Tendsto (fun N : ℕ => 1 + (1 - (N : ℝ)⁻¹) * (1 : ℝ)) atTop
          (nhds ((1 : ℝ) + (1 - 0) * 1)) :=
        (tendsto_const_nhds (x := (1 : ℝ))).add
          (((tendsto_const_nhds (x := (1 : ℝ))).sub hinv).mul (tendsto_const_nhds (x := (1 : ℝ))))
      rw [h2] at h0
      exact h0
    refine hlim.congr' ?_
    filter_upwards [eventually_ge_atTop (1 : ℕ)] with N _
    rw [Real.rpow_zero]
  have hlim : Tendsto (fun N : ℕ => 1 / (1 + (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ)))
      atTop (nhds (1 / 2)) :=
    tendsto_const_nhds.div hden (by norm_num)
  refine hlim.congr' ?_
  filter_upwards [eventually_ge_atTop (1 : ℕ)] with N hN
  exact (logScaledNeedleMass_eq c Δ hN).symm

/-- **Supercritical Phase (`1 < c * Δ`):** needle mass concentrates sharply to `1` as `N → ∞`. -/
theorem needle_phase_supercritical {c Δ : ℝ} (hsup : 1 < c * Δ) :
    Tendsto (logScaledNeedleMass c Δ) atTop (nhds 1) := by
  have hpos_exp : 0 < c * Δ - 1 := sub_pos.mpr hsup
  have hcast : Tendsto (fun N : ℕ => (N : ℝ)) atTop atTop := tendsto_natCast_atTop_atTop
  have hinv : Tendsto (fun N : ℕ => (N : ℝ)⁻¹) atTop (nhds 0) :=
    tendsto_inv_atTop_zero.comp hcast
  have hcoef : Tendsto (fun N : ℕ => 1 - (N : ℝ)⁻¹) atTop (nhds 1) := by
    have h0 : Tendsto (fun N : ℕ => (1 : ℝ) - (N : ℝ)⁻¹) atTop (nhds ((1 : ℝ) - 0)) :=
      tendsto_const_nhds.sub hinv
    rw [sub_zero] at h0
    exact h0
  have hpow : Tendsto (fun N : ℕ => (N : ℝ) ^ (1 - c * Δ)) atTop (nhds 0) := by
    have h0 : Tendsto (fun N : ℕ => (N : ℝ) ^ (-(c * Δ - 1))) atTop (nhds 0) :=
      (tendsto_rpow_neg_atTop hpos_exp).comp hcast
    have hneg_eq : -(c * Δ - 1) = 1 - c * Δ := by ring
    rw [hneg_eq] at h0
    exact h0
  have hprod : Tendsto (fun N : ℕ => (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ)) atTop (nhds 0) := by
    have h0 : Tendsto (fun N : ℕ => (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ)) atTop (nhds (1 * 0)) :=
      hcoef.mul hpow
    rw [mul_zero] at h0
    exact h0
  have hden : Tendsto (fun N : ℕ => 1 + (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ))
      atTop (nhds 1) := by
    have h0 : Tendsto (fun N : ℕ => (1 : ℝ) + (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ))
        atTop (nhds ((1 : ℝ) + 0)) :=
      tendsto_const_nhds.add hprod
    rw [add_zero] at h0
    exact h0
  have hlim : Tendsto (fun N : ℕ => 1 / (1 + (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ)))
      atTop (nhds 1) := by
    have h0 : Tendsto (fun N : ℕ => (1 : ℝ) / (1 + (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ)))
        atTop (nhds ((1 : ℝ) / 1)) :=
      tendsto_const_nhds.div hden one_ne_zero
    rw [div_one] at h0
    exact h0
  refine hlim.congr' ?_
  filter_upwards [eventually_ge_atTop (1 : ℕ)] with N hN
  exact (logScaledNeedleMass_eq c Δ hN).symm

/-- **Unified 3-Way Logarithmic-Temperature Phase-Transition Trichotomy (`c Δ ⋚ 1`):** -/
theorem needle_log_scaling_phase_trichotomy (c Δ : ℝ) :
    (c * Δ < 1 → Tendsto (logScaledNeedleMass c Δ) atTop (nhds 0)) ∧
    (c * Δ = 1 → Tendsto (logScaledNeedleMass c Δ) atTop (nhds (1 / 2))) ∧
    (1 < c * Δ → Tendsto (logScaledNeedleMass c Δ) atTop (nhds 1)) :=
  ⟨needle_phase_subcritical, needle_phase_critical, needle_phase_supercritical⟩

/-- **Birkhoff–Dobrushin–Hodge Bridge under Logarithmic Temperature Scaling:**
for `c ≥ 0` and `N ≥ 1`, `τ(rowSoftmaxTemp (c * log N) L) ≤ tanh (c * log N * Ω(L) / 4) < 1`. -/
theorem logScaled_hodge_dobrushin_le {Q K : Type*} [Fintype Q] [Nonempty Q]
    [Fintype K] [Nonempty K] {c : ℝ} (hc : 0 ≤ c) {N : ℕ} (hN : 1 ≤ N)
    (L : Q → K → ℝ) :
    dobrushinCoeff (rowSoftmaxTemp (c * Real.log (N : ℝ)) L) ≤
      Real.tanh (c * Real.log (N : ℝ) * hodgeOscillation L / 4) ∧
    dobrushinCoeff (rowSoftmaxTemp (c * Real.log (N : ℝ)) L) < 1 := by
  have hlog : 0 ≤ Real.log (N : ℝ) := Real.log_nonneg (Nat.one_le_cast.mpr hN)
  exact dobrushin_rowSoftmaxTemp_le_tanh_hodge (c * Real.log (N : ℝ)) (mul_nonneg hc hlog) L

end LogTemperaturePhaseTransition

section AttentionSinkDichotomy

/-- Attention value blend `∑_k softmax(s)_k • v_k`. -/
def attnOutput {I E : Type*} [Fintype I] [AddCommGroup E] [Module ℝ E]
    (s : I → ℝ) (v : I → E) : E :=
  ∑ k : I, softmaxVec s k • v k

/-- Augmenting real keys `K` with a sink key `Option.none` carrying logit `b₀`. -/
def sinkLogits {K : Type*} (ℓ : K → ℝ) (b₀ : ℝ) : Option K → ℝ
  | none => b₀
  | some k => ℓ k

/-- Augmenting real values `v : K → E` with a zero-value sink `v(none) = 0`. -/
def sinkValues {K E : Type*} [Zero E] (v : K → E) : Option K → E
  | none => 0
  | some k => v k

private theorem sink_denom_eq {K : Type*} [Fintype K] (ℓ : K → ℝ) (b₀ : ℝ) :
    ∑ o : Option K, Real.exp (sinkLogits ℓ b₀ o) = Real.exp b₀ + ∑ k : K, Real.exp (ℓ k) := by
  rw [Fintype.sum_option]
  rfl

/-- **Sink mass lies strictly in `(0, 1)`** for every finite sink logit `b₀` and nonempty `K`. -/
theorem sink_mass_in_open_unit {K : Type*} [Fintype K] [Nonempty K] (ℓ : K → ℝ) (b₀ : ℝ) :
    0 < softmaxVec (sinkLogits ℓ b₀) none ∧ softmaxVec (sinkLogits ℓ b₀) none < 1 := by
  unfold softmaxVec
  rw [sink_denom_eq]
  have hZ : 0 < ∑ k : K, Real.exp (ℓ k) := softmaxVec_denom_pos ℓ
  have hb : 0 < Real.exp b₀ := Real.exp_pos b₀
  change 0 < Real.exp b₀ / (Real.exp b₀ + ∑ k : K, Real.exp (ℓ k)) ∧
    Real.exp b₀ / (Real.exp b₀ + ∑ k : K, Real.exp (ℓ k)) < 1
  refine ⟨div_pos hb (by linarith), (div_lt_one (by linarith)).mpr (by linarith)⟩

/-- Every real key weight scales uniformly by `(1 - A_sink) ∈ (0, 1)`. -/
theorem sink_real_weight_scaled {K : Type*} [Fintype K] [Nonempty K]
    (ℓ : K → ℝ) (b₀ : ℝ) (k : K) :
    softmaxVec (sinkLogits ℓ b₀) (some k) =
      (1 - softmaxVec (sinkLogits ℓ b₀) none) * softmaxVec ℓ k := by
  unfold softmaxVec
  rw [sink_denom_eq]
  have hZ : 0 < ∑ j : K, Real.exp (ℓ j) := softmaxVec_denom_pos ℓ
  have hb : 0 < Real.exp b₀ := Real.exp_pos b₀
  have hZs : Real.exp b₀ + ∑ j : K, Real.exp (ℓ j) ≠ 0 := by linarith
  change Real.exp (ℓ k) / (Real.exp b₀ + ∑ j : K, Real.exp (ℓ j)) =
    (1 - Real.exp b₀ / (Real.exp b₀ + ∑ j : K, Real.exp (ℓ j))) *
      (Real.exp (ℓ k) / ∑ j : K, Real.exp (ℓ j))
  field_simp [hZ.ne', hZs]
  ring

/-- **Zero-Value Attention-Sink Radial Ray Preservation:**
appending a zero-value sink key scales the attention output strictly radially by `(1 - A_sink)`. -/
theorem sink_output_radial_scaling {K E : Type*} [Fintype K] [Nonempty K]
    [AddCommGroup E] [Module ℝ E] (ℓ : K → ℝ) (b₀ : ℝ) (v : K → E) :
    attnOutput (sinkLogits ℓ b₀) (sinkValues v) =
      (1 - softmaxVec (sinkLogits ℓ b₀) none) • attnOutput ℓ v := by
  unfold attnOutput
  rw [Fintype.sum_option, sinkValues, smul_zero, zero_add, Finset.smul_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [sinkValues, sink_real_weight_scaled ℓ b₀ k, mul_smul]

/-- Parent closing margin `M = ∑_{i ∈ s} f_i` of a signed contributor fan. -/
def fanMargin {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, f i

/-- Positive contributing mass `P = ∑_{i ∈ s} max(f_i, 0)`. -/
def posMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, max (f i) 0

/-- Gross fan mass `G = ∑_{i ∈ s} |f_i|`. -/
def grossMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, |f i|

/-- Cancellation ratio / class share `CS = P / M`. -/
def classShare {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  posMass s f / fanMargin s f

/-- Gross-to-net condition number `κ = G / M`. -/
def fanKappa {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  grossMass s f / fanMargin s f

/-- Sharp coordinatewise-relative no-flip radius `r* = κ⁻¹ = M / G`. -/
def flipRadius {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  (fanKappa s f)⁻¹

private theorem fanMargin_scale {ι : Type*} (s : Finset ι) (f : ι → ℝ) (c : ℝ) :
    fanMargin s (fun i => c * f i) = c * fanMargin s f := by
  unfold fanMargin; rw [← Finset.mul_sum]

private theorem posMass_pos_scale {ι : Type*} (s : Finset ι) (f : ι → ℝ) {c : ℝ} (hc : 0 ≤ c) :
    posMass s (fun i => c * f i) = c * posMass s f := by
  unfold posMass
  rw [Finset.mul_sum]
  exact Finset.sum_congr rfl fun i _ => by rw [mul_max_of_nonneg _ _ hc, mul_zero]

private theorem grossMass_pos_scale {ι : Type*} (s : Finset ι) (f : ι → ℝ) {c : ℝ} (hc : 0 ≤ c) :
    grossMass s (fun i => c * f i) = c * grossMass s f := by
  unfold grossMass
  rw [Finset.mul_sum]
  exact Finset.sum_congr rfl fun i _ => by rw [abs_mul, abs_of_nonneg hc]

theorem classShare_pos_scale {ι : Type*} (s : Finset ι) (f : ι → ℝ) {c : ℝ} (hc : 0 < c) :
    classShare s (fun i => c * f i) = classShare s f := by
  unfold classShare
  rw [posMass_pos_scale s f hc.le, fanMargin_scale, mul_div_mul_left _ _ hc.ne']

theorem fanKappa_pos_scale {ι : Type*} (s : Finset ι) (f : ι → ℝ) {c : ℝ} (hc : 0 < c) :
    fanKappa s (fun i => c * f i) = fanKappa s f := by
  unfold fanKappa
  rw [grossMass_pos_scale s f hc.le, fanMargin_scale, mul_div_mul_left _ _ hc.ne']

theorem flipRadius_pos_scale {ι : Type*} (s : Finset ι) (f : ι → ℝ) {c : ℝ} (hc : 0 < c) :
    flipRadius s (fun i => c * f i) = flipRadius s f := by
  unfold flipRadius
  rw [fanKappa_pos_scale s f hc]

variable {K E : Type*} [Fintype K] [Nonempty K]

/-- Unsinked real-key linear readout fan `k ↦ A_raw(k) * φ(v_k)`. -/
def rawReadoutFan [AddCommGroup E] [Module ℝ E]
    (ℓ : K → ℝ) (v : K → E) (φ : E →ₗ[ℝ] ℝ) (k : K) : ℝ :=
  softmaxVec ℓ k * φ (v k)

/-- Sinked real-key linear readout fan `k ↦ A_sink(some k) * φ(v_k)`. -/
def sinkReadoutFan [AddCommGroup E] [Module ℝ E]
    (ℓ : K → ℝ) (b₀ : ℝ) (v : K → E) (φ : E →ₗ[ℝ] ℝ) (k : K) : ℝ :=
  softmaxVec (sinkLogits ℓ b₀) (some k) * φ (v k)

theorem sink_remaining_mass_pos (ℓ : K → ℝ) (b₀ : ℝ) :
    0 < 1 - softmaxVec (sinkLogits ℓ b₀) none :=
  sub_pos.mpr (sink_mass_in_open_unit ℓ b₀).2

theorem sink_remaining_mass_lt_one (ℓ : K → ℝ) (b₀ : ℝ) :
    1 - softmaxVec (sinkLogits ℓ b₀) none < 1 :=
  sub_lt_self 1 (sink_mass_in_open_unit ℓ b₀).1

/-- Every real-key contribution in the sinked fan scales uniformly by `(1 - A_sink) ∈ (0, 1)`. -/
theorem sinkReadoutFan_eq_scale [AddCommGroup E] [Module ℝ E]
    (ℓ : K → ℝ) (b₀ : ℝ) (v : K → E) (φ : E →ₗ[ℝ] ℝ) (k : K) :
    sinkReadoutFan ℓ b₀ v φ k =
      (1 - softmaxVec (sinkLogits ℓ b₀) none) * rawReadoutFan ℓ v φ k := by
  unfold sinkReadoutFan rawReadoutFan
  rw [sink_real_weight_scaled ℓ b₀ k]
  ring

omit [Nonempty K] in
/-- The parent closing margin of `rawReadoutFan` equals the linear readout of `attnOutput ℓ v`. -/
theorem fanMargin_rawReadoutFan_eq [AddCommGroup E] [Module ℝ E]
    (ℓ : K → ℝ) (v : K → E) (φ : E →ₗ[ℝ] ℝ) :
    fanMargin univ (rawReadoutFan ℓ v φ) = φ (attnOutput ℓ v) := by
  unfold fanMargin rawReadoutFan attnOutput
  rw [map_sum]
  refine Finset.sum_congr rfl fun k _ => by rw [map_smul, smul_eq_mul]

/-- The parent closing margin of `sinkReadoutFan` equals the linear readout of the sinked output. -/
theorem fanMargin_sinkReadoutFan_eq [AddCommGroup E] [Module ℝ E]
    (ℓ : K → ℝ) (b₀ : ℝ) (v : K → E) (φ : E →ₗ[ℝ] ℝ) :
    fanMargin univ (sinkReadoutFan ℓ b₀ v φ) =
      φ (attnOutput (sinkLogits ℓ b₀) (sinkValues v)) := by
  rw [sink_output_radial_scaling, map_smul, smul_eq_mul, ← fanMargin_rawReadoutFan_eq ℓ v φ]
  unfold fanMargin
  rw [Finset.mul_sum]
  exact Finset.sum_congr rfl fun k _ => sinkReadoutFan_eq_scale ℓ b₀ v φ k

/-- **Exact Linear Margin Contraction by `(1 - s)`:** -/
theorem sink_linear_margin_scaled [AddCommGroup E] [Module ℝ E]
    (ℓ : K → ℝ) (b₀ : ℝ) (v : K → E) (φ : E →ₗ[ℝ] ℝ) :
    φ (attnOutput (sinkLogits ℓ b₀) (sinkValues v)) =
      (1 - softmaxVec (sinkLogits ℓ b₀) none) * φ (attnOutput ℓ v) := by
  rw [sink_output_radial_scaling, map_smul, smul_eq_mul]

/-- **Strict Absolute Margin Shrinkage:** whenever `φ (attnOutput ℓ v) ≠ 0`, appending a zero-value
attention sink strictly decreases the absolute readout margin. -/
theorem sink_abs_margin_strict_contraction [AddCommGroup E] [Module ℝ E]
    (ℓ : K → ℝ) (b₀ : ℝ) (v : K → E) (φ : E →ₗ[ℝ] ℝ)
    (hne : φ (attnOutput ℓ v) ≠ 0) :
    |φ (attnOutput (sinkLogits ℓ b₀) (sinkValues v))| < |φ (attnOutput ℓ v)| := by
  rw [sink_linear_margin_scaled, abs_mul, abs_of_pos (sink_remaining_mass_pos ℓ b₀)]
  exact mul_lt_of_lt_one_left (abs_pos.mpr hne) (sink_remaining_mass_lt_one ℓ b₀)

/-- Appending a zero-value attention sink contracts `fanMargin` by `(1 - A_sink)`. -/
theorem sink_contracts_fanMargin [AddCommGroup E] [Module ℝ E]
    (ℓ : K → ℝ) (b₀ : ℝ) (v : K → E) (φ : E →ₗ[ℝ] ℝ) :
    fanMargin univ (sinkReadoutFan ℓ b₀ v φ) =
      (1 - softmaxVec (sinkLogits ℓ b₀) none) * fanMargin univ (rawReadoutFan ℓ v φ) := by
  rw [fanMargin_sinkReadoutFan_eq, fanMargin_rawReadoutFan_eq, sink_linear_margin_scaled]

/-- Appending a zero-value attention sink leaves `classShare` identically invariant. -/
theorem sink_preserves_classShare [AddCommGroup E] [Module ℝ E]
    (ℓ : K → ℝ) (b₀ : ℝ) (v : K → E) (φ : E →ₗ[ℝ] ℝ) :
    classShare univ (sinkReadoutFan ℓ b₀ v φ) = classShare univ (rawReadoutFan ℓ v φ) := by
  have hfun : sinkReadoutFan ℓ b₀ v φ =
      fun k => (1 - softmaxVec (sinkLogits ℓ b₀) none) * rawReadoutFan ℓ v φ k :=
    funext (sinkReadoutFan_eq_scale ℓ b₀ v φ)
  rw [hfun]
  exact classShare_pos_scale univ (rawReadoutFan ℓ v φ) (sink_remaining_mass_pos ℓ b₀)

/-- Appending a zero-value attention sink leaves relative condition number `κ` identically invariant. -/
theorem sink_preserves_kappa [AddCommGroup E] [Module ℝ E]
    (ℓ : K → ℝ) (b₀ : ℝ) (v : K → E) (φ : E →ₗ[ℝ] ℝ) :
    fanKappa univ (sinkReadoutFan ℓ b₀ v φ) = fanKappa univ (rawReadoutFan ℓ v φ) := by
  have hfun : sinkReadoutFan ℓ b₀ v φ =
      fun k => (1 - softmaxVec (sinkLogits ℓ b₀) none) * rawReadoutFan ℓ v φ k :=
    funext (sinkReadoutFan_eq_scale ℓ b₀ v φ)
  rw [hfun]
  exact fanKappa_pos_scale univ (rawReadoutFan ℓ v φ) (sink_remaining_mass_pos ℓ b₀)

/-- Appending a zero-value attention sink leaves relative flip radius `r* = 1 / κ` identically invariant. -/
theorem sink_preserves_flipRadius [AddCommGroup E] [Module ℝ E]
    (ℓ : K → ℝ) (b₀ : ℝ) (v : K → E) (φ : E →ₗ[ℝ] ℝ) :
    flipRadius univ (sinkReadoutFan ℓ b₀ v φ) = flipRadius univ (rawReadoutFan ℓ v φ) := by
  have hfun : sinkReadoutFan ℓ b₀ v φ =
      fun k => (1 - softmaxVec (sinkLogits ℓ b₀) none) * rawReadoutFan ℓ v φ k :=
    funext (sinkReadoutFan_eq_scale ℓ b₀ v φ)
  rw [hfun]
  exact flipRadius_pos_scale univ (rawReadoutFan ℓ v φ) (sink_remaining_mass_pos ℓ b₀)

/-- **Additive / Quantization Vulnerability Window Created by Attention Sinks:**
for any positive unsinked margin `M_raw > 0`, there exists an additive perturbation `η > 0`
inside `((1 - s) * M_raw, M_raw)` that the unsinked readout absorbs while flipping the sinked readout. -/
theorem sink_additive_flip_window [AddCommGroup E] [Module ℝ E]
    (ℓ : K → ℝ) (b₀ : ℝ) (v : K → E) (φ : E →ₗ[ℝ] ℝ)
    (hM : 0 < φ (attnOutput ℓ v)) :
    ∃ η : ℝ, 0 < η ∧
      0 < φ (attnOutput ℓ v) - η ∧
      φ (attnOutput (sinkLogits ℓ b₀) (sinkValues v)) - η < 0 := by
  set M := φ (attnOutput ℓ v)
  set c := 1 - softmaxVec (sinkLogits ℓ b₀) none
  have hc0 : 0 < c := sink_remaining_mass_pos ℓ b₀
  have hc1 : c < 1 := sink_remaining_mass_lt_one ℓ b₀
  refine ⟨((c + 1) / 2) * M, by nlinarith, by nlinarith, ?_⟩
  rw [sink_linear_margin_scaled]
  change c * M - ((c + 1) / 2) * M < 0
  nlinarith

/-- Inside a residual block `x + attnOutput`, appending a zero-value attention sink attenuates the
attention update strictly toward the identity skip `x` by factor `(1 - A_sink) ∈ (0, 1)`. -/
theorem sink_residual_branch_scaled [AddCommGroup E] [Module ℝ E]
    (x : E) (ℓ : K → ℝ) (b₀ : ℝ) (v : K → E) :
    x + attnOutput (sinkLogits ℓ b₀) (sinkValues v) =
      x + (1 - softmaxVec (sinkLogits ℓ b₀) none) • attnOutput ℓ v := by
  rw [sink_output_radial_scaling]

theorem sink_residual_pull_toward_identity [NormedAddCommGroup E] [NormedSpace ℝ E]
    (x : E) (ℓ : K → ℝ) (b₀ : ℝ) (v : K → E) :
    ‖(x + attnOutput (sinkLogits ℓ b₀) (sinkValues v)) - x‖ =
      (1 - softmaxVec (sinkLogits ℓ b₀) none) * ‖attnOutput ℓ v‖ := by
  rw [sink_residual_branch_scaled, add_sub_cancel_left, norm_smul,
    Real.norm_of_nonneg (sink_remaining_mass_pos ℓ b₀).le]

end AttentionSinkDichotomy

section FanoEntropy

variable {ι : Type*} [Fintype ι]

/-- Discrete Shannon entropy `H(p) = -∑_i p_i log p_i` (with Mathlib's `0 * log 0 = 0`). -/
def shannonEntropy (p : ι → ℝ) : ℝ :=
  -(∑ i : ι, p i * Real.log (p i))

/-- Binary Shannon entropy `h₂(t) = -(t log t + (1 - t) log (1 - t))`. -/
def binaryEntropy (t : ℝ) : ℝ :=
  -(t * Real.log t + (1 - t) * Real.log (1 - t))

omit [Fintype ι] in
/-- Elementary Gibbs / KL inequality on any finset `s`:
for `a ≥ 0` and `b > 0`, `∑ a_i log(b_i) - ∑ a_i log(a_i) ≤ ∑ b_i - ∑ a_i`. -/
theorem gibbs_sum_le (s : Finset ι) (a b : ι → ℝ)
    (ha : ∀ i ∈ s, 0 ≤ a i) (hb : ∀ i ∈ s, 0 < b i) :
    (∑ i ∈ s, a i * Real.log (b i)) - (∑ i ∈ s, a i * Real.log (a i)) ≤
      (∑ i ∈ s, b i) - (∑ i ∈ s, a i) := by
  rw [← Finset.sum_sub_distrib, ← Finset.sum_sub_distrib]
  refine Finset.sum_le_sum fun i hi => ?_
  rcases eq_or_lt_of_le (ha i hi) with h0 | hapos
  · rw [← h0]
    simp [(hb i hi).le]
  · have hlog : Real.log (b i / a i) ≤ b i / a i - 1 :=
      Real.log_le_sub_one_of_pos (div_pos (hb i hi) hapos)
    rw [Real.log_div (hb i hi).ne' hapos.ne'] at hlog
    have hmul := mul_le_mul_of_nonneg_left hlog hapos.le
    rw [mul_sub, mul_sub, mul_div_cancel₀ _ hapos.ne', mul_one] at hmul
    exact hmul

theorem binaryEntropy_zero : binaryEntropy 0 = 0 := by
  unfold binaryEntropy
  simp

theorem binaryEntropy_one : binaryEntropy 1 = 0 := by
  unfold binaryEntropy
  simp

theorem binaryEntropy_nonneg {t : ℝ} (ht0 : 0 ≤ t) (ht1 : t ≤ 1) : 0 ≤ binaryEntropy t := by
  unfold binaryEntropy
  have h1 : t * Real.log t ≤ 0 := by
    rcases eq_or_lt_of_le ht0 with rfl | hpos
    · simp
    · exact mul_nonpos_of_nonneg_of_nonpos hpos.le (Real.log_nonpos hpos.le ht1)
  have h2 : (1 - t) * Real.log (1 - t) ≤ 0 := by
    rcases eq_or_lt_of_le (sub_nonneg.mpr ht1) with h0 | hpos
    · rw [← h0]; simp
    · exact mul_nonpos_of_nonneg_of_nonpos hpos.le (Real.log_nonpos hpos.le (by linarith))
  linarith

theorem continuous_binaryEntropy : Continuous binaryEntropy := by
  unfold binaryEntropy
  have h1 : Continuous (fun t : ℝ => t * Real.log t) := Real.continuous_mul_log
  have h2 : Continuous (fun t : ℝ => (1 - t) * Real.log (1 - t)) :=
    Real.continuous_mul_log.comp (continuous_const.sub continuous_id)
  exact (h1.add h2).neg

/-- Nonnegativity of Shannon entropy on any probability distribution (`0 ≤ H(p)`). -/
theorem shannonEntropy_nonneg {p : ι → ℝ} (hnn : ∀ i, 0 ≤ p i) (hsum : ∑ i, p i = 1) :
    0 ≤ shannonEntropy p := by
  unfold shannonEntropy
  have hle1 : ∀ i, p i ≤ 1 := fun i => by
    calc
      p i ≤ ∑ j : ι, p j := Finset.single_le_sum (fun j _ => hnn j) (Finset.mem_univ i)
      _ = 1 := hsum
  have hneg : ∑ i : ι, p i * Real.log (p i) ≤ 0 := by
    refine Finset.sum_nonpos fun i _ => ?_
    rcases eq_or_lt_of_le (hnn i) with h0 | hpos
    · rw [← h0]; simp
    · exact mul_nonpos_of_nonneg_of_nonpos hpos.le (Real.log_nonpos hpos.le (hle1 i))
  linarith

/-- **Maximum Entropy Ceiling (`H(p) ≤ log N`):**
every probability distribution on a nonempty finite set of size `N` has `shannonEntropy p ≤ log N`. -/
theorem shannonEntropy_le_log_card [Nonempty ι] {p : ι → ℝ}
    (hnn : ∀ i, 0 ≤ p i) (hsum : ∑ i, p i = 1) :
    shannonEntropy p ≤ Real.log (Fintype.card ι : ℝ) := by
  have hNpos : (0 : ℝ) < (Fintype.card ι : ℝ) := Nat.cast_pos.mpr Fintype.card_pos
  have hg := gibbs_sum_le (Finset.univ : Finset ι) p (fun _ => (Fintype.card ι : ℝ)⁻¹)
    (fun i _ => hnn i) (fun _ _ => inv_pos.mpr hNpos)
  have hsum_b : ∑ _i : ι, (Fintype.card ι : ℝ)⁻¹ = 1 := by
    rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul, mul_inv_cancel₀ hNpos.ne']
  have hsum_log :
      ∑ i : ι, p i * Real.log ((Fintype.card ι : ℝ)⁻¹) = -Real.log (Fintype.card ι : ℝ) := by
    rw [Real.log_inv, ← Finset.sum_mul, hsum, one_mul]
  rw [hsum_b, hsum, sub_self, hsum_log] at hg
  unfold shannonEntropy
  linarith

/-- Exact attainment of maximum entropy `H = log N` at the uniform distribution `p_i = 1 / N`. -/
theorem shannonEntropy_uniform_eq [Nonempty ι] :
    shannonEntropy (fun _ : ι => (Fintype.card ι : ℝ)⁻¹) = Real.log (Fintype.card ι : ℝ) := by
  have hNpos : (0 : ℝ) < (Fintype.card ι : ℝ) := Nat.cast_pos.mpr Fintype.card_pos
  unfold shannonEntropy
  rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul, Real.log_inv, ← mul_assoc,
    mul_inv_cancel₀ hNpos.ne', one_mul, neg_neg]

/-- **Exact Fano Concentration Ceiling (`fano_entropy_le`):**
for any distribution `p` on `ι` (`|ι| = N ≥ 2`) and any distinguished coordinate `i₀ : ι`,
`H(p) ≤ h₂(p i₀) + (1 - p i₀) * log (N - 1)`. -/
theorem fano_entropy_le [DecidableEq ι] (hN : 2 ≤ Fintype.card ι) {p : ι → ℝ}
    (hnn : ∀ i, 0 ≤ p i) (hsum : ∑ i, p i = 1) (i₀ : ι) :
    shannonEntropy p ≤
      binaryEntropy (p i₀) + (1 - p i₀) * Real.log ((Fintype.card ι : ℝ) - 1) := by
  have hN1_pos : (0 : ℝ) < (Fintype.card ι : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (Fintype.card ι : ℝ) := Nat.ofNat_le_cast.mpr hN
    linarith
  have hcard_erase : ((Finset.univ.erase i₀).card : ℝ) = (Fintype.card ι : ℝ) - 1 := by
    rw [Finset.card_erase_of_mem (Finset.mem_univ i₀), Finset.card_univ,
      Nat.cast_sub (by omega : 1 ≤ Fintype.card ι), Nat.cast_one]
  have hrest_sum : ∑ j ∈ Finset.univ.erase i₀, p j = 1 - p i₀ := by
    have h := hsum
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i₀)] at h
    linarith
  have hrem_nn : 0 ≤ 1 - p i₀ := by
    rw [← hrest_sum]
    exact Finset.sum_nonneg fun j _ => hnn j
  rcases eq_or_lt_of_le hrem_nn with hrem0 | hrem_pos
  · have hpi1 : p i₀ = 1 := by linarith
    have hrest0 : ∀ j ∈ Finset.univ.erase i₀, p j = 0 := by
      have h0 : ∑ j ∈ Finset.univ.erase i₀, p j = 0 := by linarith
      exact (Finset.sum_eq_zero_iff_of_nonneg fun j _ => hnn j).mp h0
    unfold shannonEntropy
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i₀)]
    have hsum0 : ∑ j ∈ Finset.univ.erase i₀, p j * Real.log (p j) = 0 :=
      Finset.sum_eq_zero fun j hj => by rw [hrest0 j hj]; simp
    rw [hsum0, add_zero, hpi1, Real.log_one, mul_zero, neg_zero, binaryEntropy_one,
      sub_self, zero_mul, add_zero]
  · set bval : ℝ := (1 - p i₀) / ((Fintype.card ι : ℝ) - 1)
    have hb_pos : 0 < bval := div_pos hrem_pos hN1_pos
    have hg := gibbs_sum_le (Finset.univ.erase i₀) p (fun _ => bval)
      (fun j _ => hnn j) (fun _ _ => hb_pos)
    have hsum_b : ∑ _j ∈ Finset.univ.erase i₀, bval = 1 - p i₀ := by
      rw [Finset.sum_const, nsmul_eq_mul, hcard_erase]
      dsimp [bval]
      exact mul_div_cancel₀ _ hN1_pos.ne'
    have hsum_log :
        ∑ j ∈ Finset.univ.erase i₀, p j * Real.log bval =
          (1 - p i₀) * (Real.log (1 - p i₀) - Real.log ((Fintype.card ι : ℝ) - 1)) := by
      rw [← Finset.sum_mul, hrest_sum]
      dsimp [bval]
      rw [Real.log_div hrem_pos.ne' hN1_pos.ne']
    rw [hsum_b, hrest_sum, sub_self, hsum_log] at hg
    unfold shannonEntropy binaryEntropy
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i₀)]
    linarith

/-- Exact attainment of Fano's bound when all `N - 1` non-needle coordinates share uniform mass
`(1 - q) / (N - 1)`. -/
theorem fano_entropy_attained [DecidableEq ι] (hN : 2 ≤ Fintype.card ι) (i₀ : ι)
    {q : ℝ} (hq1 : q < 1) :
    shannonEntropy (fun j => if j = i₀ then q else (1 - q) / ((Fintype.card ι : ℝ) - 1)) =
      binaryEntropy q + (1 - q) * Real.log ((Fintype.card ι : ℝ) - 1) := by
  have hN1_pos : (0 : ℝ) < (Fintype.card ι : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (Fintype.card ι : ℝ) := Nat.ofNat_le_cast.mpr hN
    linarith
  have hrem_pos : 0 < 1 - q := sub_pos.mpr hq1
  have hcard_erase : ((Finset.univ.erase i₀).card : ℝ) = (Fintype.card ι : ℝ) - 1 := by
    rw [Finset.card_erase_of_mem (Finset.mem_univ i₀), Finset.card_univ,
      Nat.cast_sub (by omega : 1 ≤ Fintype.card ι), Nat.cast_one]
  unfold shannonEntropy binaryEntropy
  rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i₀)]
  simp only [↓reduceIte]
  have hrest :
      ∑ j ∈ Finset.univ.erase i₀,
          (if j = i₀ then q else (1 - q) / ((Fintype.card ι : ℝ) - 1)) *
            Real.log (if j = i₀ then q else (1 - q) / ((Fintype.card ι : ℝ) - 1)) =
        (1 - q) * (Real.log (1 - q) - Real.log ((Fintype.card ι : ℝ) - 1)) := by
    have hconst :
        ∑ j ∈ Finset.univ.erase i₀,
            (if j = i₀ then q else (1 - q) / ((Fintype.card ι : ℝ) - 1)) *
              Real.log (if j = i₀ then q else (1 - q) / ((Fintype.card ι : ℝ) - 1)) =
          ∑ _j ∈ Finset.univ.erase i₀,
            ((1 - q) / ((Fintype.card ι : ℝ) - 1)) *
              Real.log ((1 - q) / ((Fintype.card ι : ℝ) - 1)) := by
      refine Finset.sum_congr rfl fun j hj => ?_
      have hne : j ≠ i₀ := (Finset.mem_erase.mp hj).1
      simp [hne]
    rw [hconst, Finset.sum_const, nsmul_eq_mul, hcard_erase, ← mul_assoc,
      mul_div_cancel₀ _ hN1_pos.ne', Real.log_div hrem_pos.ne' hN1_pos.ne']
  rw [hrest]
  ring

/-- **Quantitative Fano Entropy Collapse (`p_n i₀ → 1 ⇒ H(p_n) → 0`):** -/
theorem fano_entropy_tendsto_zero [DecidableEq ι] (hN : 2 ≤ Fintype.card ι) (i₀ : ι)
    (p : ℕ → ι → ℝ) (hnn : ∀ n i, 0 ≤ p n i) (hsum : ∀ n, ∑ i, p n i = 1)
    (hlim : Tendsto (fun n => p n i₀) atTop (nhds 1)) :
    Tendsto (fun n => shannonEntropy (p n)) atTop (nhds 0) := by
  have hbin : Tendsto (fun n => binaryEntropy (p n i₀)) atTop (nhds 0) := by
    have hc := (continuous_binaryEntropy.tendsto 1).comp hlim
    simpa only [Function.comp_def, binaryEntropy_one] using hc
  have hrem : Tendsto (fun n => (1 - p n i₀) * Real.log ((Fintype.card ι : ℝ) - 1))
      atTop (nhds 0) := by
    have h0 : Tendsto (fun n => 1 - p n i₀) atTop (nhds 0) := by
      simpa only [sub_self] using (tendsto_const_nhds (x := (1 : ℝ))).sub hlim
    simpa only [zero_mul] using h0.mul_const (Real.log ((Fintype.card ι : ℝ) - 1))
  have hupper :
      Tendsto (fun n => binaryEntropy (p n i₀) +
        (1 - p n i₀) * Real.log ((Fintype.card ι : ℝ) - 1)) atTop (nhds 0) := by
    simpa only [add_zero] using hbin.add hrem
  exact squeeze_zero (fun n => shannonEntropy_nonneg (hnn n) (hsum n))
    (fun n => fano_entropy_le hN (hnn n) (hsum n) i₀) hupper

/-- Direct Fano entropy ceiling for inverse-temperature-`β` softmax distributions. -/
theorem needle_softmax_fano_le [DecidableEq ι] (hN : 2 ≤ Fintype.card ι)
    (β : ℝ) (z : ι → ℝ) (i₀ : ι) :
    shannonEntropy (tempSoftmax β z) ≤
      binaryEntropy (tempSoftmax β z i₀) +
        (1 - tempSoftmax β z i₀) * Real.log ((Fintype.card ι : ℝ) - 1) := by
  haveI : Nonempty ι := Fintype.card_pos_iff.mp (by omega)
  exact fano_entropy_le hN
    (fun i => (tempSoftmax_pos β z i).le)
    (tempSoftmax_sum_one β z) i₀

end FanoEntropy

/-! ============================================================================
    PART V: Pure Multi-Head & Cascaded Retrieval Horizon Expansion and
            Saturation-Cliff Geometry
    ============================================================================ -/

section CascadedMultiHeadHorizon

/-- Single-head worst-case needle attention budget `1 / (1 + (T - 1) exp(-β Δ))` at context length `T`. -/
def contextBudget (β Δ : ℝ) (T : ℕ) : ℝ :=
  needleMassBound T β Δ

/-- Exact continuous critical context horizon where `contextBudget β Δ T = b_thr`:
`1 + ((1 - b_thr) / b_thr) * exp(β * Δ)`. -/
def criticalContextHorizon (β Δ b_thr : ℝ) : ℝ :=
  1 + ((1 - b_thr) / b_thr) * Real.exp (β * Δ)

theorem contextBudget_lt_iff_gt_horizon {β Δ b_thr : ℝ} {T : ℕ} (hT : 1 ≤ T) (hb0 : 0 < b_thr) :
    contextBudget β Δ T < b_thr ↔ criticalContextHorizon β Δ b_thr < (T : ℝ) := by
  unfold contextBudget needleMassBound criticalContextHorizon
  have h1 : (0 : ℝ) ≤ (T : ℝ) - 1 := by
    have : (1 : ℝ) ≤ (T : ℝ) := Nat.one_le_cast.mpr hT
    linarith
  have hexp_neg : 0 < Real.exp (-(β * Δ)) := Real.exp_pos _
  have hexp_pos : 0 < Real.exp (β * Δ) := Real.exp_pos _
  have hden : 0 < 1 + ((T : ℝ) - 1) * Real.exp (-(β * Δ)) := by
    have : 0 ≤ ((T : ℝ) - 1) * Real.exp (-(β * Δ)) := mul_nonneg h1 hexp_neg.le
    linarith
  rw [div_lt_iff₀ hden]
  have hprod_exp : Real.exp (β * Δ) * Real.exp (-(β * Δ)) = 1 := by
    rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
  have hmul_iff : 1 < b_thr * (1 + ((T : ℝ) - 1) * Real.exp (-(β * Δ))) ↔
      ((1 - b_thr) / b_thr) * Real.exp (β * Δ) < (T : ℝ) - 1 := by
    rw [div_mul_eq_mul_div, div_lt_iff₀ hb0]
    constructor
    · intro h
      have hsub : 1 - b_thr < b_thr * (((T : ℝ) - 1) * Real.exp (-(β * Δ))) := by linarith
      have hm := mul_lt_mul_of_pos_right hsub hexp_pos
      have hr : b_thr * (((T : ℝ) - 1) * Real.exp (-(β * Δ))) * Real.exp (β * Δ) =
          ((T : ℝ) - 1) * b_thr := by
        calc b_thr * (((T : ℝ) - 1) * Real.exp (-(β * Δ))) * Real.exp (β * Δ)
            = ((T : ℝ) - 1) * b_thr * (Real.exp (β * Δ) * Real.exp (-(β * Δ))) := by ring
          _ = ((T : ℝ) - 1) * b_thr := by rw [hprod_exp, mul_one]
      linarith
    · intro h
      have hm := mul_lt_mul_of_pos_right h hexp_neg
      have hl : (1 - b_thr) * Real.exp (β * Δ) * Real.exp (-(β * Δ)) = 1 - b_thr := by
        calc (1 - b_thr) * Real.exp (β * Δ) * Real.exp (-(β * Δ))
            = (1 - b_thr) * (Real.exp (β * Δ) * Real.exp (-(β * Δ))) := by ring
          _ = 1 - b_thr := by rw [hprod_exp, mul_one]
      have hr : ((T : ℝ) - 1) * b_thr * Real.exp (-(β * Δ)) =
          b_thr * (((T : ℝ) - 1) * Real.exp (-(β * Δ))) := by ring
      linarith
  rw [hmul_iff]
  constructor <;> intro h <;> linarith

theorem criticalContextHorizon_strictAnti_threshold {β Δ b₁ b₂ : ℝ}
    (hb₁ : 0 < b₁) (hlt : b₁ < b₂) :
    criticalContextHorizon β Δ b₂ < criticalContextHorizon β Δ b₁ := by
  have hb₂ : 0 < b₂ := lt_trans hb₁ hlt
  unfold criticalContextHorizon
  have hfrac : (1 - b₂) / b₂ < (1 - b₁) / b₁ := by
    rw [div_lt_div_iff₀ hb₂ hb₁]
    nlinarith
  have hm := mul_lt_mul_of_pos_right hfrac (Real.exp_pos (β * Δ))
  linarith

/-- Surviving effective distractor load after `n` upstream distractor-filtering stages with
suppression factors `ρ : Fin n → ℝ`: `(∏ i, ρ i) * (T - 1) * exp(-(β * Δ))`. -/
def cascadedDistractorLoad {n : ℕ} (β Δ : ℝ) (ρ : Fin n → ℝ) (T : ℕ) : ℝ :=
  (∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * Δ))

/-- Effective cascaded needle attention budget after `n` upstream filtering stages `ρ`:
`1 / (1 + (∏ i, ρ i) * (T - 1) * exp(-(β * Δ)))`. -/
def cascadedBudget {n : ℕ} (β Δ : ℝ) (ρ : Fin n → ℝ) (T : ℕ) : ℝ :=
  1 / (1 + cascadedDistractorLoad β Δ ρ T)

/-- Exact continuous critical context horizon where `cascadedBudget β Δ ρ T = b_thr`:
`1 + ((1 - b_thr) / b_thr) * exp(β * Δ) * (∏ i, (ρ i)⁻¹)`. -/
def cascadedHorizon {n : ℕ} (β Δ : ℝ) (ρ : Fin n → ℝ) (b_thr : ℝ) : ℝ :=
  1 + ((1 - b_thr) / b_thr) * Real.exp (β * Δ) * (∏ i : Fin n, (ρ i)⁻¹)

/-- Pre-softmax additive-logit `K`-head attention budget `contextBudget (K * β) Δ T`. -/
def parallelAdditiveLogitBudget (K : ℕ) (β Δ : ℝ) (T : ℕ) : ℝ :=
  contextBudget ((K : ℝ) * β) Δ T

/-- Post-softmax binary Product-of-Experts `K`-head attention budget:
`p₁^K / (p₁^K + (1 - p₁)^K) = (1 + ((T - 1) exp(-β Δ))^K)⁻¹`. -/
def postSoftmaxPoEBudget (K : ℕ) (β Δ : ℝ) (T : ℕ) : ℝ :=
  (1 + (((T : ℝ) - 1) * Real.exp (-(β * Δ))) ^ K)⁻¹

/-- Parallel `K`-head additive residual-stream retrieval margin around threshold `bStar`. -/
def parallelResidualMargin {K : ℕ} (w β Δ : Fin K → ℝ) (bStar : ℝ) (T : ℕ) : ℝ :=
  ∑ h : Fin K, w h * (contextBudget (β h) (Δ h) T - bStar)

theorem cascadedBudget_one {n : ℕ} (β Δ : ℝ) (ρ : Fin n → ℝ) :
    cascadedBudget β Δ ρ 1 = 1 := by
  unfold cascadedBudget cascadedDistractorLoad
  simp

theorem cascadedBudget_pos_and_le_one {n : ℕ} (β Δ : ℝ) {ρ : Fin n → ℝ}
    (hρ : ∀ i : Fin n, 0 < ρ i) {T : ℕ} (hT : 1 ≤ T) :
    0 < cascadedBudget β Δ ρ T ∧ cascadedBudget β Δ ρ T ≤ 1 := by
  unfold cascadedBudget cascadedDistractorLoad
  have hprod : 0 < ∏ i : Fin n, ρ i := Finset.prod_pos fun i _ => hρ i
  have hT1 : (0 : ℝ) ≤ (T : ℝ) - 1 := by
    have : (1 : ℝ) ≤ (T : ℝ) := Nat.one_le_cast.mpr hT
    linarith
  have hload : 0 ≤ (∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * Δ)) :=
    mul_nonneg (mul_nonneg hprod.le hT1) (Real.exp_pos _).le
  refine ⟨div_pos one_pos (by linarith), (div_le_one (by linarith)).mpr (by linarith)⟩

theorem cascadedBudget_strictAnti {n : ℕ} {β Δ : ℝ} {ρ : Fin n → ℝ}
    (hρ : ∀ i : Fin n, 0 < ρ i) {T₁ T₂ : ℕ} (hT₁ : 1 ≤ T₁) (hlt : T₁ < T₂) :
    cascadedBudget β Δ ρ T₂ < cascadedBudget β Δ ρ T₁ := by
  unfold cascadedBudget cascadedDistractorLoad
  have hprod : 0 < ∏ i : Fin n, ρ i := Finset.prod_pos fun i _ => hρ i
  have h1 : (1 : ℝ) ≤ (T₁ : ℝ) := Nat.one_le_cast.mpr hT₁
  have h12 : (T₁ : ℝ) < (T₂ : ℝ) := Nat.cast_lt.mpr hlt
  have hexp : 0 < Real.exp (-(β * Δ)) := Real.exp_pos _
  have hd1 : 0 < 1 + (∏ i : Fin n, ρ i) * ((T₁ : ℝ) - 1) * Real.exp (-(β * Δ)) := by
    have hnn : 0 ≤ (∏ i : Fin n, ρ i) * ((T₁ : ℝ) - 1) * Real.exp (-(β * Δ)) :=
      mul_nonneg (mul_nonneg hprod.le (by linarith)) hexp.le
    linarith
  have hd2 : 1 + (∏ i : Fin n, ρ i) * ((T₁ : ℝ) - 1) * Real.exp (-(β * Δ)) <
      1 + (∏ i : Fin n, ρ i) * ((T₂ : ℝ) - 1) * Real.exp (-(β * Δ)) := by
    have hm : (∏ i : Fin n, ρ i) * ((T₁ : ℝ) - 1) < (∏ i : Fin n, ρ i) * ((T₂ : ℝ) - 1) :=
      mul_lt_mul_of_pos_left (by linarith) hprod
    have hm2 := mul_lt_mul_of_pos_right hm hexp
    linarith
  exact one_div_lt_one_div_of_lt hd1 hd2

private theorem prod_lt_one_and_inv_gt_one {n : ℕ} (hn : 1 ≤ n) {ρ : Fin n → ℝ}
    (hρ0 : ∀ i : Fin n, 0 < ρ i) (hρ1 : ∀ i : Fin n, ρ i < 1) :
    (0 < ∏ i : Fin n, ρ i) ∧ (∏ i : Fin n, ρ i < 1) ∧ (1 < ∏ i : Fin n, (ρ i)⁻¹) := by
  have hpos : 0 < ∏ i : Fin n, ρ i := Finset.prod_pos fun i _ => hρ0 i
  have h0 : (⟨0, by omega⟩ : Fin n) ∈ (Finset.univ : Finset (Fin n)) := Finset.mem_univ _
  have hlt1 : ∏ i : Fin n, ρ i < 1 := by
    rw [← Finset.mul_prod_erase Finset.univ ρ h0]
    have hrest_le : ∏ i ∈ Finset.univ.erase ⟨0, by omega⟩, ρ i ≤ 1 :=
      Finset.prod_le_one (fun i _ => (hρ0 i).le) (fun i _ => (hρ1 i).le)
    have hrest_pos : 0 < ∏ i ∈ Finset.univ.erase ⟨0, by omega⟩, ρ i :=
      Finset.prod_pos fun i _ => hρ0 i
    have h0_lt : ρ ⟨0, by omega⟩ < 1 := hρ1 ⟨0, by omega⟩
    nlinarith
  have hinv_eq : (∏ i : Fin n, (ρ i)⁻¹) = (∏ i : Fin n, ρ i)⁻¹ :=
    Finset.prod_inv_distrib ρ
  have hinv_gt1 : 1 < ∏ i : Fin n, (ρ i)⁻¹ := by
    rw [hinv_eq]
    exact one_lt_inv_iff₀.mpr ⟨hpos, hlt1⟩
  exact ⟨hpos, hlt1, hinv_gt1⟩

/-- Every nontrivial distractor-filtering cascade strictly boosts attention budget over the base
single head for all `T ≥ 2`. -/
theorem cascadedBudget_gt_single_head {n : ℕ} (hn : 1 ≤ n) {β Δ : ℝ} {ρ : Fin n → ℝ}
    (hρ0 : ∀ i : Fin n, 0 < ρ i) (hρ1 : ∀ i : Fin n, ρ i < 1) {T : ℕ} (hT : 2 ≤ T) :
    contextBudget β Δ T < cascadedBudget β Δ ρ T := by
  obtain ⟨hpos, hlt1, _⟩ := prod_lt_one_and_inv_gt_one hn hρ0 hρ1
  unfold contextBudget needleMassBound cascadedBudget cascadedDistractorLoad
  have hT_gt : (0 : ℝ) < (T : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (T : ℝ) := Nat.ofNat_le_cast.mpr hT
    linarith
  have hexp : 0 < Real.exp (-(β * Δ)) := Real.exp_pos _
  have hd_casc : 0 < 1 + (∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * Δ)) := by
    have : 0 < (∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * Δ)) :=
      mul_pos (mul_pos hpos hT_gt) hexp
    linarith
  have hd_lt : 1 + (∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * Δ)) <
      1 + ((T : ℝ) - 1) * Real.exp (-(β * Δ)) := by
    have h1 : (∏ i : Fin n, ρ i) * ((T : ℝ) - 1) < 1 * ((T : ℝ) - 1) :=
      mul_lt_mul_of_pos_right hlt1 hT_gt
    rw [one_mul] at h1
    have h2 := mul_lt_mul_of_pos_right h1 hexp
    linarith
  exact one_div_lt_one_div_of_lt hd_casc hd_lt

/-- **Exact Cascaded Upper-Threshold Horizon Equivalence (`b_L(T) < b_thr ↔ T_crit^{(L)} < T`):** -/
theorem cascadedBudget_lt_iff_gt_horizon {n : ℕ} {β Δ b_thr : ℝ} {ρ : Fin n → ℝ}
    (hρ0 : ∀ i : Fin n, 0 < ρ i) (hb0 : 0 < b_thr) {T : ℕ} (hT : 1 ≤ T) :
    cascadedBudget β Δ ρ T < b_thr ↔ cascadedHorizon β Δ ρ b_thr < (T : ℝ) := by
  unfold cascadedBudget cascadedDistractorLoad cascadedHorizon
  have hprod_pos : 0 < ∏ i : Fin n, ρ i := Finset.prod_pos fun i _ => hρ0 i
  have hinv_eq : (∏ i : Fin n, (ρ i)⁻¹) = (∏ i : Fin n, ρ i)⁻¹ :=
    Finset.prod_inv_distrib ρ
  have hprod_cancel : (∏ i : Fin n, ρ i) * (∏ i : Fin n, (ρ i)⁻¹) = 1 := by
    rw [hinv_eq, mul_inv_cancel₀ hprod_pos.ne']
  have h1 : (0 : ℝ) ≤ (T : ℝ) - 1 := by
    have : (1 : ℝ) ≤ (T : ℝ) := Nat.one_le_cast.mpr hT
    linarith
  have hexp_neg : 0 < Real.exp (-(β * Δ)) := Real.exp_pos _
  have hexp_pos : 0 < Real.exp (β * Δ) := Real.exp_pos _
  have hinv_pos : 0 < ∏ i : Fin n, (ρ i)⁻¹ := Finset.prod_pos fun i _ => inv_pos.mpr (hρ0 i)
  have hden : 0 < 1 + (∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * Δ)) := by
    have : 0 ≤ (∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * Δ)) :=
      mul_nonneg (mul_nonneg hprod_pos.le h1) hexp_neg.le
    linarith
  rw [div_lt_iff₀ hden]
  have hprod_exp : Real.exp (β * Δ) * Real.exp (-(β * Δ)) = 1 := by
    rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
  have hmul_iff : 1 < b_thr * (1 + (∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * Δ))) ↔
      ((1 - b_thr) / b_thr) * Real.exp (β * Δ) * (∏ i : Fin n, (ρ i)⁻¹) < (T : ℝ) - 1 := by
    rw [div_mul_eq_mul_div, div_mul_eq_mul_div, div_lt_iff₀ hb0]
    constructor
    · intro h
      have hsub : 1 - b_thr <
          b_thr * ((∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * Δ))) := by linarith
      have hm := mul_lt_mul_of_pos_right hsub (mul_pos hexp_pos hinv_pos)
      have hr : b_thr * ((∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * Δ))) *
            (Real.exp (β * Δ) * (∏ i : Fin n, (ρ i)⁻¹)) = ((T : ℝ) - 1) * b_thr := by
        calc b_thr * ((∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * Δ))) *
              (Real.exp (β * Δ) * (∏ i : Fin n, (ρ i)⁻¹))
            = ((T : ℝ) - 1) * b_thr * (Real.exp (β * Δ) * Real.exp (-(β * Δ))) *
              ((∏ i : Fin n, ρ i) * (∏ i : Fin n, (ρ i)⁻¹)) := by ring
          _ = ((T : ℝ) - 1) * b_thr := by rw [hprod_exp, hprod_cancel, mul_one, mul_one]
      have hl : (1 - b_thr) * (Real.exp (β * Δ) * (∏ i : Fin n, (ρ i)⁻¹)) =
          (1 - b_thr) * Real.exp (β * Δ) * (∏ i : Fin n, (ρ i)⁻¹) := by ring
      linarith
    · intro h
      have hm := mul_lt_mul_of_pos_right h (mul_pos hexp_neg hprod_pos)
      have hl : (1 - b_thr) * Real.exp (β * Δ) * (∏ i : Fin n, (ρ i)⁻¹) *
            (Real.exp (-(β * Δ)) * (∏ i : Fin n, ρ i)) = 1 - b_thr := by
        calc (1 - b_thr) * Real.exp (β * Δ) * (∏ i : Fin n, (ρ i)⁻¹) *
              (Real.exp (-(β * Δ)) * (∏ i : Fin n, ρ i))
            = (1 - b_thr) * (Real.exp (β * Δ) * Real.exp (-(β * Δ))) *
              ((∏ i : Fin n, ρ i) * (∏ i : Fin n, (ρ i)⁻¹)) := by ring
          _ = 1 - b_thr := by rw [hprod_exp, hprod_cancel, mul_one, mul_one]
      have hr : ((T : ℝ) - 1) * b_thr * (Real.exp (-(β * Δ)) * (∏ i : Fin n, ρ i)) =
          b_thr * ((∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * Δ))) := by ring
      linarith
  rw [hmul_iff]
  constructor <;> intro h <;> linarith

/-- **Exact Cascaded Lower-Threshold Horizon Equivalence (`b_thr < b_L(T) ↔ T < T_crit^{(L)}`):** -/
theorem cascadedBudget_gt_iff_lt_horizon {n : ℕ} {β Δ b_thr : ℝ} {ρ : Fin n → ℝ}
    (hρ0 : ∀ i : Fin n, 0 < ρ i) (hb0 : 0 < b_thr) {T : ℕ} (hT : 1 ≤ T) :
    b_thr < cascadedBudget β Δ ρ T ↔ (T : ℝ) < cascadedHorizon β Δ ρ b_thr := by
  unfold cascadedBudget cascadedDistractorLoad cascadedHorizon
  have hprod_pos : 0 < ∏ i : Fin n, ρ i := Finset.prod_pos fun i _ => hρ0 i
  have hinv_eq : (∏ i : Fin n, (ρ i)⁻¹) = (∏ i : Fin n, ρ i)⁻¹ :=
    Finset.prod_inv_distrib ρ
  have hprod_cancel : (∏ i : Fin n, ρ i) * (∏ i : Fin n, (ρ i)⁻¹) = 1 := by
    rw [hinv_eq, mul_inv_cancel₀ hprod_pos.ne']
  have h1 : (0 : ℝ) ≤ (T : ℝ) - 1 := by
    have : (1 : ℝ) ≤ (T : ℝ) := Nat.one_le_cast.mpr hT
    linarith
  have hexp_neg : 0 < Real.exp (-(β * Δ)) := Real.exp_pos _
  have hexp_pos : 0 < Real.exp (β * Δ) := Real.exp_pos _
  have hinv_pos : 0 < ∏ i : Fin n, (ρ i)⁻¹ := Finset.prod_pos fun i _ => inv_pos.mpr (hρ0 i)
  have hden : 0 < 1 + (∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * Δ)) := by
    have : 0 ≤ (∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * Δ)) :=
      mul_nonneg (mul_nonneg hprod_pos.le h1) hexp_neg.le
    linarith
  rw [lt_div_iff₀ hden]
  have hprod_exp : Real.exp (β * Δ) * Real.exp (-(β * Δ)) = 1 := by
    rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
  have hmul_iff : b_thr * (1 + (∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * Δ))) < 1 ↔
      (T : ℝ) - 1 < ((1 - b_thr) / b_thr) * Real.exp (β * Δ) * (∏ i : Fin n, (ρ i)⁻¹) := by
    rw [div_mul_eq_mul_div, div_mul_eq_mul_div, lt_div_iff₀ hb0]
    constructor
    · intro h
      have hsub : b_thr * ((∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * Δ))) <
          1 - b_thr := by linarith
      have hm := mul_lt_mul_of_pos_right hsub (mul_pos hexp_pos hinv_pos)
      have hl : b_thr * ((∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * Δ))) *
            (Real.exp (β * Δ) * (∏ i : Fin n, (ρ i)⁻¹)) = ((T : ℝ) - 1) * b_thr := by
        calc b_thr * ((∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * Δ))) *
              (Real.exp (β * Δ) * (∏ i : Fin n, (ρ i)⁻¹))
            = ((T : ℝ) - 1) * b_thr * (Real.exp (β * Δ) * Real.exp (-(β * Δ))) *
              ((∏ i : Fin n, ρ i) * (∏ i : Fin n, (ρ i)⁻¹)) := by ring
          _ = ((T : ℝ) - 1) * b_thr := by rw [hprod_exp, hprod_cancel, mul_one, mul_one]
      have hr : (1 - b_thr) * (Real.exp (β * Δ) * (∏ i : Fin n, (ρ i)⁻¹)) =
          (1 - b_thr) * Real.exp (β * Δ) * (∏ i : Fin n, (ρ i)⁻¹) := by ring
      linarith
    · intro h
      have hm := mul_lt_mul_of_pos_right h (mul_pos hexp_neg hprod_pos)
      have hr : (1 - b_thr) * Real.exp (β * Δ) * (∏ i : Fin n, (ρ i)⁻¹) *
            (Real.exp (-(β * Δ)) * (∏ i : Fin n, ρ i)) = 1 - b_thr := by
        calc (1 - b_thr) * Real.exp (β * Δ) * (∏ i : Fin n, (ρ i)⁻¹) *
              (Real.exp (-(β * Δ)) * (∏ i : Fin n, ρ i))
            = (1 - b_thr) * (Real.exp (β * Δ) * Real.exp (-(β * Δ))) *
              ((∏ i : Fin n, ρ i) * (∏ i : Fin n, (ρ i)⁻¹)) := by ring
          _ = 1 - b_thr := by rw [hprod_exp, hprod_cancel, mul_one, mul_one]
      have hl : ((T : ℝ) - 1) * b_thr * (Real.exp (-(β * Δ)) * (∏ i : Fin n, ρ i)) =
          b_thr * ((∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * Δ))) := by ring
      linarith
  rw [hmul_iff]
  constructor <;> intro h <;> linarith

theorem cascadedBudget_le_iff_ge_horizon {n : ℕ} {β Δ b_thr : ℝ} {ρ : Fin n → ℝ}
    (hρ0 : ∀ i : Fin n, 0 < ρ i) (hb0 : 0 < b_thr) {T : ℕ} (hT : 1 ≤ T) :
    cascadedBudget β Δ ρ T ≤ b_thr ↔ cascadedHorizon β Δ ρ b_thr ≤ (T : ℝ) := by
  rw [← not_lt, ← not_lt]
  exact not_congr (cascadedBudget_gt_iff_lt_horizon hρ0 hb0 hT)

/-- **Exact Multiplicative Cascaded Horizon Expansion (`T_fail^{(L)} - 1 = (T_fail^{(1)} - 1) ∏ ρ_i⁻¹`):** -/
theorem cascadedHorizon_multiplicative_expansion {n : ℕ} (β Δ b_thr : ℝ) (ρ : Fin n → ℝ)
    (hρ0 : ∀ i : Fin n, 0 < ρ i) :
    cascadedHorizon β Δ ρ b_thr - 1 =
      (criticalContextHorizon β Δ b_thr - 1) * (∏ i : Fin n, (ρ i)⁻¹) ∧
    (2 ≤ criticalContextHorizon β Δ b_thr →
      (1 / 2 : ℝ) * criticalContextHorizon β Δ b_thr * (∏ i : Fin n, (ρ i)⁻¹) ≤
        cascadedHorizon β Δ ρ b_thr) := by
  have hexact : cascadedHorizon β Δ ρ b_thr - 1 =
      (criticalContextHorizon β Δ b_thr - 1) * (∏ i : Fin n, (ρ i)⁻¹) := by
    unfold cascadedHorizon criticalContextHorizon
    ring
  refine ⟨hexact, fun hge2 => ?_⟩
  have hinv_pos : 0 < ∏ i : Fin n, (ρ i)⁻¹ := Finset.prod_pos fun i _ => inv_pos.mpr (hρ0 i)
  have hhalf : (1 / 2 : ℝ) * criticalContextHorizon β Δ b_thr ≤ criticalContextHorizon β Δ b_thr - 1 := by
    linarith
  have hm := mul_le_mul_of_nonneg_right hhalf hinv_pos.le
  linarith

/-- **Uniform-Filtering Exponential Horizon Expansion (`(1 / ρ)^n`):** -/
theorem cascadedHorizon_uniform_exponential (n : ℕ) (β Δ b_thr ρ : ℝ) :
    cascadedHorizon β Δ (fun _ : Fin n => ρ) b_thr - 1 =
      (criticalContextHorizon β Δ b_thr - 1) * (ρ⁻¹) ^ n := by
  unfold cascadedHorizon criticalContextHorizon
  simp only [Finset.prod_const, Finset.card_univ, Fintype.card_fin]
  ring

/-- **Pre-Softmax Additive-Logit `K`-Head Exponential Horizon Expansion:** -/
theorem parallelAdditiveLogit_horizon_exponential_expansion {K : ℕ} (hK : 1 ≤ K)
    (β Δ b_thr : ℝ) :
    criticalContextHorizon ((K : ℝ) * β) Δ b_thr - 1 =
      (criticalContextHorizon β Δ b_thr - 1) * (Real.exp (β * Δ)) ^ (K - 1) ∧
    (0 < b_thr → ∀ T : ℕ, 1 ≤ T →
      (parallelAdditiveLogitBudget K β Δ T < b_thr ↔
        criticalContextHorizon ((K : ℝ) * β) Δ b_thr < (T : ℝ))) := by
  refine ⟨?_, fun hb0 T hT => contextBudget_lt_iff_gt_horizon hT hb0⟩
  unfold criticalContextHorizon
  have hKeq : (K : ℝ) * β * Δ = β * Δ + ((K - 1 : ℕ) : ℝ) * (β * Δ) := by
    have hcast : ((K - 1 : ℕ) : ℝ) = (K : ℝ) - 1 := by
      rw [Nat.cast_sub hK, Nat.cast_one]
    rw [hcast]
    ring
  rw [hKeq, Real.exp_add, Real.exp_nat_mul]
  ring

/-- **Post-Softmax Binary PoE Odds-Product Identity:** -/
theorem postSoftmaxPoEBudget_eq_odds_product (K : ℕ) (β Δ : ℝ) {T : ℕ} (hT : 1 ≤ T) :
    let p₁ := contextBudget β Δ T
    postSoftmaxPoEBudget K β Δ T = p₁ ^ K / (p₁ ^ K + (1 - p₁) ^ K) := by
  intro p₁
  let r : ℝ := ((T : ℝ) - 1) * Real.exp (-(β * Δ))
  have hr_nn : 0 ≤ r := by
    dsimp only [r]
    have h1 : (1 : ℝ) ≤ (T : ℝ) := Nat.one_le_cast.mpr hT
    exact mul_nonneg (by linarith) (Real.exp_pos _).le
  have hden_pos : 0 < 1 + r := by linarith
  have hp1 : p₁ = 1 / (1 + r) := rfl
  have h1mp1 : 1 - p₁ = r / (1 + r) := by
    rw [hp1]
    field_simp [hden_pos.ne']
    ring
  have hpow_pos : 0 < (1 + r) ^ K := pow_pos hden_pos K
  have hsum_pos : 0 < 1 + r ^ K := by linarith [pow_nonneg hr_nn K]
  unfold postSoftmaxPoEBudget
  change (1 + r ^ K)⁻¹ = p₁ ^ K / (p₁ ^ K + (1 - p₁) ^ K)
  rw [h1mp1, hp1, div_pow, div_pow, one_pow]
  field_simp [hpow_pos.ne', hsum_pos.ne']

/-- **Exact Log-Distractor Bridge for Post-Softmax Binary PoE:** -/
theorem postSoftmaxPoEBudget_eq_log_form (K : ℕ) (β Δ : ℝ) {T : ℕ} (hT : 2 ≤ T) :
    postSoftmaxPoEBudget K β Δ T =
      (1 + Real.exp ((K : ℝ) * (Real.log ((T : ℝ) - 1) - β * Δ)))⁻¹ := by
  have hT_sub_pos : (0 : ℝ) < (T : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (T : ℝ) := Nat.ofNat_le_cast.mpr hT
    linarith
  unfold postSoftmaxPoEBudget
  congr 2
  have hbase : ((T : ℝ) - 1) * Real.exp (-(β * Δ)) =
      Real.exp (Real.log ((T : ℝ) - 1) - β * Δ) := by
    rw [Real.exp_sub, Real.exp_log hT_sub_pos, Real.exp_neg, div_eq_mul_inv]
  rw [hbase, ← Real.exp_nat_mul]

/-- **Exact Log-Distractor Bridge for Homogeneous Parallel Residual Margin:** -/
theorem parallelResidualMargin_homog_eq_log_form (K : ℕ) (β Δ : ℝ) {T : ℕ} (hT : 2 ≤ T) :
    parallelResidualMargin (fun _ : Fin K => (2 : ℝ)) (fun _ => β) (fun _ => Δ) (1 / 2) T =
      (K : ℝ) * (2 * (1 + Real.exp (Real.log ((T : ℝ) - 1) - β * Δ))⁻¹ - 1) := by
  have hT_sub_pos : (0 : ℝ) < (T : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (T : ℝ) := Nat.ofNat_le_cast.mpr hT
    linarith
  unfold parallelResidualMargin contextBudget needleMassBound
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, one_div]
  have hbase : ((T : ℝ) - 1) * Real.exp (-(β * Δ)) =
      Real.exp (Real.log ((T : ℝ) - 1) - β * Δ) := by
    rw [Real.exp_sub, Real.exp_log hT_sub_pos, Real.exp_neg, div_eq_mul_inv]
  rw [hbase]
  ring

/-- **Backup Filtering Stages Strictly Widen the Pre-Threshold Horizon Corridor:**
for `n ≥ 1`, `ρ i ∈ (0, 1)`, and `0 < bStar < b_cap < 1`:
1. `0 < criticalContextHorizon β Δ bStar - criticalContextHorizon β Δ b_cap`;
2. `criticalContextHorizon β Δ bStar < cascadedHorizon β Δ ρ bStar`;
3. `T_fail^{(1)} - T_cap^{(1)} < T_fail^{(L)} - T_cap^{(1)}`. -/
theorem backup_heads_strictly_widen_silent_corridor {n : ℕ} (hn : 1 ≤ n)
    {β Δ bStar b_cap : ℝ} {ρ : Fin n → ℝ}
    (hbStar : 0 < bStar) (hlt : bStar < b_cap) (hbCap : b_cap < 1)
    (hρ0 : ∀ i : Fin n, 0 < ρ i) (hρ1 : ∀ i : Fin n, ρ i < 1) :
    0 < criticalContextHorizon β Δ bStar - criticalContextHorizon β Δ b_cap ∧
    criticalContextHorizon β Δ bStar < cascadedHorizon β Δ ρ bStar ∧
    criticalContextHorizon β Δ bStar - criticalContextHorizon β Δ b_cap <
      cascadedHorizon β Δ ρ bStar - criticalContextHorizon β Δ b_cap := by
  obtain ⟨_, _, hinv_gt1⟩ := prod_lt_one_and_inv_gt_one hn hρ0 hρ1
  have hbase_corridor : 0 < criticalContextHorizon β Δ bStar - criticalContextHorizon β Δ b_cap :=
    sub_pos.mpr (criticalContextHorizon_strictAnti_threshold hbStar hlt)
  have hbStar_lt1 : bStar < 1 := lt_trans hlt hbCap
  have hbase_pos : 0 < ((1 - bStar) / bStar) * Real.exp (β * Δ) :=
    mul_pos (div_pos (sub_pos.mpr hbStar_lt1) hbStar) (Real.exp_pos _)
  have hgt : criticalContextHorizon β Δ bStar < cascadedHorizon β Δ ρ bStar := by
    unfold criticalContextHorizon cascadedHorizon
    have hm : ((1 - bStar) / bStar) * Real.exp (β * Δ) * 1 <
        ((1 - bStar) / bStar) * Real.exp (β * Δ) * (∏ i : Fin n, (ρ i)⁻¹) :=
      mul_lt_mul_of_pos_left hinv_gt1 hbase_pos
    linarith
  exact ⟨hbase_corridor, hgt, by linarith⟩

/-- **Linear `K×` Aggregate Margin Saturation Slope:**
at simultaneous saturation `u = θ`, the derivative of `K * (2 * (1 + exp(u - θ))⁻¹ - 1)` is `-K / 2`. -/
theorem parallel_margin_saturation_slope_exact (K : ℕ) (θ : ℝ) :
    HasDerivAt (fun u : ℝ => (K : ℝ) * (2 * (1 + Real.exp (u - θ))⁻¹ - 1))
      (-(K : ℝ) / 2) θ := by
  have hsub : HasDerivAt (fun u : ℝ => u - θ) 1 θ := (hasDerivAt_id θ).sub_const θ
  have hexp : HasDerivAt (fun u : ℝ => Real.exp (u - θ)) (Real.exp (θ - θ) * 1) θ := hsub.exp
  have hden : HasDerivAt (fun u : ℝ => 1 + Real.exp (u - θ)) (Real.exp (θ - θ) * 1) θ :=
    hexp.const_add 1
  have hne : 1 + Real.exp (θ - θ) ≠ 0 := by positivity
  have hinv := hden.inv hne
  have hfull := ((hinv.const_mul 2).sub_const 1).const_mul (K : ℝ)
  have hval : (K : ℝ) * (2 * (-(Real.exp (θ - θ) * 1) / (1 + Real.exp (θ - θ)) ^ 2)) =
      -(K : ℝ) / 2 := by
    rw [sub_self, Real.exp_zero]; ring
  rw [hval] at hfull
  exact hfull

/-- **Linear `K×` PoE Probability Cliff Slope & Post-Threshold Plunge:** -/
theorem poe_cliff_saturation_slope_and_plunge (K : ℕ) (θ : ℝ) :
    HasDerivAt (fun u : ℝ => (1 + Real.exp ((K : ℝ) * (u - θ)))⁻¹) (-(K : ℝ) / 4) θ ∧
    (2 ≤ K → ∀ δ : ℝ, 0 < δ →
      (1 + Real.exp ((K : ℝ) * ((θ + δ) - θ)))⁻¹ < (1 + Real.exp ((1 : ℝ) * ((θ + δ) - θ)))⁻¹) := by
  refine ⟨?_, ?_⟩
  · have hlin : HasDerivAt (fun u : ℝ => (K : ℝ) * (u - θ)) ((K : ℝ) * 1) θ :=
      ((hasDerivAt_id θ).sub_const θ).const_mul (K : ℝ)
    have hden := hlin.exp.const_add 1
    have hne : 1 + Real.exp ((K : ℝ) * (θ - θ)) ≠ 0 := by positivity
    have hinv := hden.inv hne
    have hval : -(Real.exp ((K : ℝ) * (θ - θ)) * ((K : ℝ) * 1)) /
        (1 + Real.exp ((K : ℝ) * (θ - θ))) ^ 2 = -(K : ℝ) / 4 := by
      rw [sub_self, mul_zero, Real.exp_zero]; ring
    rw [hval] at hinv
    exact hinv
  · intro hK δ hδ
    have hK_gt1 : (1 : ℝ) < (K : ℝ) := by exact_mod_cast (by omega : 1 < K)
    have hsub : (θ + δ) - θ = δ := by ring
    rw [hsub, one_mul]
    have hexp_lt : Real.exp δ < Real.exp ((K : ℝ) * δ) :=
      Real.exp_lt_exp.mpr (by nlinarith)
    have hd1 : 0 < 1 + Real.exp δ := by positivity
    exact inv_strictAnti₀ hd1 (by linarith)

/-- Smooth logistic-gain cascade stage `x ↦ (1 + exp(-(4 * g * (x - 1 / 2))))⁻¹`. -/
def cascadeGainStep (g x : ℝ) : ℝ :=
  (1 + Real.exp (-(4 * g * (x - 1 / 2))))⁻¹

theorem cascadeGainStep_fixed_half (g : ℝ) : cascadeGainStep g (1 / 2) = 1 / 2 := by
  unfold cascadeGainStep
  norm_num

theorem cascadeGainStep_hasDerivAt_half (g : ℝ) :
    HasDerivAt (cascadeGainStep g) g (1 / 2) := by
  unfold cascadeGainStep
  have h1 : HasDerivAt (fun x : ℝ => -(4 * g * (x - 1 / 2))) (-(4 * g * 1)) (1 / 2) :=
    (((hasDerivAt_id (1 / 2 : ℝ)).sub_const (1 / 2)).const_mul (4 * g)).neg
  have h2 := h1.exp.const_add 1
  have hne : 1 + Real.exp (-(4 * g * (1 / 2 - 1 / 2))) ≠ 0 := by positivity
  have h3 := h2.inv hne
  have hval : -(Real.exp (-(4 * g * (1 / 2 - 1 / 2))) * -(4 * g * 1)) /
      (1 + Real.exp (-(4 * g * (1 / 2 - 1 / 2)))) ^ 2 = g := by
    norm_num
  rw [hval] at h3
  exact h3

/-- **Exponential `g ^ L` Cascade-Depth Cliff Slope:** -/
theorem cascaded_depth_exponential_cliff_slope (g : ℝ) :
    ∀ L : ℕ,
      ((cascadeGainStep g)^[L]) (1 / 2) = 1 / 2 ∧
      HasDerivAt ((cascadeGainStep g)^[L]) (g ^ L) (1 / 2)
  | 0 => ⟨rfl, by simpa using hasDerivAt_id (1 / 2 : ℝ)⟩
  | L + 1 => by
    obtain ⟨hfix, hder⟩ := cascaded_depth_exponential_cliff_slope g L
    refine ⟨?_, ?_⟩
    · rw [Function.iterate_succ_apply', hfix, cascadeGainStep_fixed_half]
    · rw [Function.iterate_succ']
      have hstep : HasDerivAt (cascadeGainStep g) g (((cascadeGainStep g)^[L]) (1 / 2)) := by
        rw [hfix]
        exact cascadeGainStep_hasDerivAt_half g
      have hcomp := HasDerivAt.comp (1 / 2 : ℝ) hstep hder
      rwa [← pow_succ'] at hcomp

/-- **Strict 3-Horizon Lower-Layer Monitoring Order (`T_cap^{(1)} < T_cap^{(L)} < T_fail^{(L)}`):** -/
theorem early_warning_lower_layer_monitoring_order {n : ℕ} (hn : 1 ≤ n)
    {β Δ bStar b_cap : ℝ} {ρ : Fin n → ℝ}
    (hbStar : 0 < bStar) (hlt : bStar < b_cap) (hbCap : b_cap < 1)
    (hρ0 : ∀ i : Fin n, 0 < ρ i) (hρ1 : ∀ i : Fin n, ρ i < 1) :
    let T_cap1 := criticalContextHorizon β Δ b_cap
    let T_capL := cascadedHorizon β Δ ρ b_cap
    let T_failL := cascadedHorizon β Δ ρ bStar
    T_cap1 < T_capL ∧
    T_capL < T_failL ∧
    T_capL - T_cap1 = ((1 - b_cap) / b_cap) * Real.exp (β * Δ) * ((∏ i : Fin n, (ρ i)⁻¹) - 1) ∧
    T_failL - T_capL < T_failL - T_cap1 := by
  intro T_cap1 T_capL T_failL
  obtain ⟨_, _, hinv_gt1⟩ := prod_lt_one_and_inv_gt_one hn hρ0 hρ1
  have hbCap_pos : 0 < b_cap := lt_trans hbStar hlt
  have hinv_pos : 0 < ∏ i : Fin n, (ρ i)⁻¹ := by linarith
  have hlead : T_capL - T_cap1 =
      ((1 - b_cap) / b_cap) * Real.exp (β * Δ) * ((∏ i : Fin n, (ρ i)⁻¹) - 1) := by
    dsimp only [T_cap1, T_capL]
    unfold cascadedHorizon criticalContextHorizon
    ring
  have hlead_pos : 0 < T_capL - T_cap1 := by
    rw [hlead]
    exact mul_pos (mul_pos (div_pos (sub_pos.mpr hbCap) hbCap_pos) (Real.exp_pos _))
      (sub_pos.mpr hinv_gt1)
  have h23 : T_capL < T_failL := by
    dsimp only [T_capL, T_failL]
    unfold cascadedHorizon
    have hfrac : (1 - b_cap) / b_cap < (1 - bStar) / bStar := by
      rw [div_lt_div_iff₀ hbCap_pos hbStar]
      nlinarith
    have hm1 := mul_lt_mul_of_pos_right hfrac (Real.exp_pos (β * Δ))
    have hm2 := mul_lt_mul_of_pos_right hm1 hinv_pos
    linarith
  exact ⟨by linarith, h23, hlead, by linarith⟩

/-- **Pre-Softmax Additive-Logit `K`-Head 3-Horizon Ordering (`T_cap^{(1)} < T_cap^{(K)} < T_fail^{(K)}`):** -/
theorem early_warning_parallel_additive_logit_order {K : ℕ} (hK : 2 ≤ K) {β Δ bStar b_cap : ℝ}
    (hβΔ : 0 < β * Δ) (hbStar : 0 < bStar) (hlt : bStar < b_cap) (hbCap : b_cap < 1) :
    criticalContextHorizon β Δ b_cap < criticalContextHorizon ((K : ℝ) * β) Δ b_cap ∧
    criticalContextHorizon ((K : ℝ) * β) Δ b_cap < criticalContextHorizon ((K : ℝ) * β) Δ bStar ∧
    ∀ T : ℕ, 1 ≤ T →
      (parallelAdditiveLogitBudget K β Δ T < b_cap ↔
        criticalContextHorizon ((K : ℝ) * β) Δ b_cap < (T : ℝ)) := by
  have hbCap_pos : 0 < b_cap := lt_trans hbStar hlt
  have hK_gt1 : (1 : ℝ) < (K : ℝ) := by exact_mod_cast (by omega : 1 < K)
  have h12 : criticalContextHorizon β Δ b_cap < criticalContextHorizon ((K : ℝ) * β) Δ b_cap := by
    unfold criticalContextHorizon
    have hexp_lt : Real.exp (β * Δ) < Real.exp ((K : ℝ) * β * Δ) :=
      Real.exp_lt_exp.mpr (by nlinarith)
    have hfrac_pos : 0 < (1 - b_cap) / b_cap := div_pos (sub_pos.mpr hbCap) hbCap_pos
    have hm := mul_lt_mul_of_pos_left hexp_lt hfrac_pos
    linarith
  have h23 : criticalContextHorizon ((K : ℝ) * β) Δ b_cap <
      criticalContextHorizon ((K : ℝ) * β) Δ bStar :=
    criticalContextHorizon_strictAnti_threshold hbStar hlt
  exact ⟨h12, h23, fun T hT => contextBudget_lt_iff_gt_horizon hT hbCap_pos⟩

/-- **Concrete Integer Early-Warning Witness:**
whenever `1 < T_cap^{(L)} - T_cap^{(1)}`, there exists `T ≥ 2` where the base head has already
crossed `b_cap` while the cascaded head remains strictly above both `b_cap` and `bStar`. -/
theorem exists_early_warning_context_length {n : ℕ} (hn : 1 ≤ n)
    {β Δ bStar b_cap : ℝ} {ρ : Fin n → ℝ}
    (hbStar : 0 < bStar) (hlt : bStar < b_cap) (hbCap : b_cap < 1)
    (hρ0 : ∀ i : Fin n, 0 < ρ i) (hρ1 : ∀ i : Fin n, ρ i < 1)
    (hlead : 1 < cascadedHorizon β Δ ρ b_cap - criticalContextHorizon β Δ b_cap) :
    ∃ T : ℕ, 2 ≤ T ∧
      contextBudget β Δ T < b_cap ∧
      b_cap < cascadedBudget β Δ ρ T ∧
      bStar < cascadedBudget β Δ ρ T := by
  have hbCap_pos : 0 < b_cap := lt_trans hbStar hlt
  have hTcap1_gt1 : 1 < criticalContextHorizon β Δ b_cap := by
    unfold criticalContextHorizon
    have hpos : 0 < ((1 - b_cap) / b_cap) * Real.exp (β * Δ) :=
      mul_pos (div_pos (sub_pos.mpr hbCap) hbCap_pos) (Real.exp_pos _)
    linarith
  let T : ℕ := Nat.floor (criticalContextHorizon β Δ b_cap) + 1
  have hT_ge2 : 2 ≤ T := by
    dsimp only [T]
    have hfl : 1 ≤ Nat.floor (criticalContextHorizon β Δ b_cap) :=
      Nat.le_floor (by rw [Nat.cast_one]; exact hTcap1_gt1.le)
    omega
  have hT1 : 1 ≤ T := by omega
  have hT_gt : criticalContextHorizon β Δ b_cap < (T : ℝ) := by
    dsimp only [T]; push_cast; exact Nat.lt_floor_add_one _
  have hT_ltL : (T : ℝ) < cascadedHorizon β Δ ρ b_cap := by
    dsimp only [T]; push_cast
    have hfl_le : (Nat.floor (criticalContextHorizon β Δ b_cap) : ℝ) ≤
        criticalContextHorizon β Δ b_cap := Nat.floor_le (by linarith)
    linarith
  have hord := early_warning_lower_layer_monitoring_order hn (β := β) (Δ := Δ) hbStar hlt hbCap hρ0 hρ1
  have hT_lt_fail : (T : ℝ) < cascadedHorizon β Δ ρ bStar := lt_trans hT_ltL hord.2.1
  exact ⟨T, hT_ge2,
    (contextBudget_lt_iff_gt_horizon hT1 hbCap_pos).mpr hT_gt,
    (cascadedBudget_gt_iff_lt_horizon hρ0 hbCap_pos hT1).mpr hT_ltL,
    (cascadedBudget_gt_iff_lt_horizon hρ0 hbStar hT1).mpr hT_lt_fail⟩

/-- **Unified Cascade Horizon, Corridor Widening, Cliff Steepening & 3-Horizon Ordering Capstone:** -/
theorem redundancy_cliff_paradox_capstone {n K L : ℕ} (hn : 1 ≤ n)
    {β Δ bStar b_cap g θ : ℝ} {ρ : Fin n → ℝ}
    (hbStar : 0 < bStar) (hlt : bStar < b_cap) (hbCap : b_cap < 1)
    (hρ0 : ∀ i : Fin n, 0 < ρ i) (hρ1 : ∀ i : Fin n, ρ i < 1) :
    (cascadedHorizon β Δ ρ bStar - 1 =
      (criticalContextHorizon β Δ bStar - 1) * (∏ i : Fin n, (ρ i)⁻¹)) ∧
    (0 < criticalContextHorizon β Δ bStar - criticalContextHorizon β Δ b_cap ∧
      criticalContextHorizon β Δ bStar - criticalContextHorizon β Δ b_cap <
        cascadedHorizon β Δ ρ bStar - criticalContextHorizon β Δ b_cap) ∧
    HasDerivAt (fun u : ℝ => (K : ℝ) * (2 * (1 + Real.exp (u - θ))⁻¹ - 1)) (-(K : ℝ) / 2) θ ∧
    HasDerivAt (fun u : ℝ => (1 + Real.exp ((K : ℝ) * (u - θ)))⁻¹) (-(K : ℝ) / 4) θ ∧
    HasDerivAt ((cascadeGainStep g)^[L]) (g ^ L) (1 / 2) ∧
    (criticalContextHorizon β Δ b_cap < cascadedHorizon β Δ ρ b_cap ∧
      cascadedHorizon β Δ ρ b_cap < cascadedHorizon β Δ ρ bStar) := by
  have hexp := (cascadedHorizon_multiplicative_expansion β Δ bStar ρ hρ0).1
  have hwid := backup_heads_strictly_widen_silent_corridor hn (β := β) (Δ := Δ) hbStar hlt hbCap hρ0 hρ1
  have hpar := parallel_margin_saturation_slope_exact K θ
  have hpoe := (poe_cliff_saturation_slope_and_plunge K θ).1
  have hcas := (cascaded_depth_exponential_cliff_slope g L).2
  have hew := early_warning_lower_layer_monitoring_order hn (β := β) (Δ := Δ) hbStar hlt hbCap hρ0 hρ1
  exact ⟨hexp, ⟨hwid.1, hwid.2.2⟩, hpar, hpoe, hcas, hew.1, hew.2.1⟩

/-- **Non-Vacuity Witness for Cascaded Multi-Head Retrieval Horizons:** -/
theorem cascaded_resilience_nonvacuous_witness :
    ∃ (T : ℕ), 2 ≤ T ∧
      contextBudget 2 1 T < (3 / 4 : ℝ) ∧
      (3 / 4 : ℝ) < cascadedBudget 2 1 (fun _ : Fin 2 => (1 / 2 : ℝ)) T ∧
      (1 / 2 : ℝ) < cascadedBudget 2 1 (fun _ : Fin 2 => (1 / 2 : ℝ)) T := by
  have hlead : 1 < cascadedHorizon 2 1 (fun _ : Fin 2 => (1 / 2 : ℝ)) (3 / 4) -
      criticalContextHorizon 2 1 (3 / 4) := by
    have hew := (early_warning_lower_layer_monitoring_order (n := 2) (by omega)
      (β := 2) (Δ := 1) (bStar := 1 / 2) (b_cap := 3 / 4)
      (ρ := fun _ : Fin 2 => (1 / 2 : ℝ))
      (by norm_num) (by norm_num) (by norm_num)
      (fun _ => by norm_num) (fun _ => by norm_num)).2.2.1
    rw [hew]
    have hprod : (∏ _i : Fin 2, ((1 / 2 : ℝ))⁻¹) = 4 := by
      simp only [Finset.prod_const, Finset.card_univ, Fintype.card_fin]
      norm_num
    rw [hprod]
    have hexp_ge : (2 : ℝ) ≤ Real.exp (2 * 1) := by
      have h1 := Real.add_one_le_exp (2 * 1 : ℝ)
      linarith
    have hsimp : (1 - 3 / 4 : ℝ) / (3 / 4) * Real.exp (2 * 1) * (4 - 1) = Real.exp (2 * 1) := by
      ring
    rw [hsimp]
    linarith
  exact exists_early_warning_context_length (n := 2) (by omega)
    (by norm_num) (by norm_num) (by norm_num)
    (fun _ => by norm_num) (fun _ => by norm_num) hlead

end CascadedMultiHeadHorizon

/-! ============================================================================
    PART VI: Autoregressive KV-Cache Nullspace Firewalls, Multi-Horizon
             Dimension Law & Joint Vocabulary-and-Slot Transplants
    ============================================================================ -/

section KVCacheFirewallAndSlotTransplant

/-- Exact real `silu` activation `z / (1 + exp(-z))`. -/
def siluReal (z : ℝ) : ℝ :=
  z / (1 + Real.exp (-z))

/-- Standard dot product `∑_j u_j v_j` on `Fin n → ℝ`. -/
def vecDot {n : ℕ} (u v : Fin n → ℝ) : ℝ :=
  ∑ j : Fin n, u j * v j

/-- **Exact Subcircuit Slot Transplant Identity:**
transplanting an `r_s`-neuron subcircuit `(Wg_sub, Wu_sub, Wd_sub)` onto vacated tail slots `P`
via injection `idx : Fin r_s ↪ Fin k` (`range(idx) = P`) evaluates
`F_base_kept(x) + F_subcircuit(x)` identically (`0` cross-slot ghost interference). -/
theorem transplanted_subcircuit_zero_ghost_and_margin_shift {k n m r_s : ℕ}
    (P : Finset (Fin k)) (idx : Fin r_s ↪ Fin k)
    (hmem : ∀ j : Fin r_s, idx j ∈ P)
    (hsurj : ∀ i ∈ P, ∃ j : Fin r_s, idx j = i)
    (Wg_b Wu_b : Fin k → Fin n → ℝ) (Wd_b : Fin m → Fin k → ℝ)
    (Wg_sub Wu_sub : Fin r_s → Fin n → ℝ) (Wd_sub : Fin m → Fin r_s → ℝ)
    (Wg_tx Wu_tx : Fin k → Fin n → ℝ) (Wd_tx : Fin m → Fin k → ℝ)
    (hkept : ∀ i ∉ P, Wg_tx i = Wg_b i ∧ Wu_tx i = Wu_b i ∧ ∀ o, Wd_tx o i = Wd_b o i)
    (hgraft : ∀ j : Fin r_s, Wg_tx (idx j) = Wg_sub j ∧ Wu_tx (idx j) = Wu_sub j ∧ ∀ o, Wd_tx o (idx j) = Wd_sub o j)
    (x : Fin n → ℝ) (o : Fin m) :
    (∑ i : Fin k, Wd_tx o i * (siluReal (vecDot (Wg_tx i) x) * vecDot (Wu_tx i) x)) =
      (∑ i ∈ Finset.univ.filter (fun i => i ∉ P),
        Wd_b o i * (siluReal (vecDot (Wg_b i) x) * vecDot (Wu_b i) x)) +
      (∑ j : Fin r_s,
        Wd_sub o j * (siluReal (vecDot (Wg_sub j) x) * vecDot (Wu_sub j) x)) := by
  let term : Fin k → ℝ := fun i => Wd_tx o i * (siluReal (vecDot (Wg_tx i) x) * vecDot (Wu_tx i) x)
  have hsplit := (Finset.sum_filter_add_sum_filter_not (Finset.univ : Finset (Fin k))
    (fun i : Fin k => i ∉ P) term).symm
  dsimp [term] at hsplit
  rw [hsplit]
  congr 1
  · refine Finset.sum_congr rfl fun i hi => ?_
    have hnot : i ∉ P := (Finset.mem_filter.mp hi).2
    rcases hkept i hnot with ⟨hg, hu, hd⟩
    rw [hg, hu, hd o]
  · have hfilt_P : Finset.univ.filter (fun i : Fin k => ¬(i ∉ P)) = P := by
      ext i
      simp
    rw [hfilt_P]
    have hmap_P : Finset.map idx Finset.univ = P := by
      ext i
      simp only [Finset.mem_map, Finset.mem_univ, true_and]
      exact ⟨fun ⟨j, hj⟩ => hj ▸ hmem j, hsurj i⟩
    rw [← hmap_P, Finset.sum_map]
    refine Finset.sum_congr rfl fun j _ => ?_
    rcases hgraft j with ⟨hg, hu, hd⟩
    rw [hg, hu, hd o]

/-- **Exact KV-Cache Non-Pollution Law:**
if `WK * Wd_sub = 0` and `WV * Wd_sub = 0`, adding `dh = Wd_sub * a` leaves every key coordinate
`WK (h + dh)` and value coordinate `WV (h + dh)` identically unchanged. -/
theorem kv_nullspace_edit_preserves_future_kv_cache_exact {d d_kv r_s : ℕ}
    (WK WV : Matrix (Fin d_kv) (Fin d) ℝ)
    (Wd_sub : Matrix (Fin d) (Fin r_s) ℝ)
    (hK : WK * Wd_sub = 0) (hV : WV * Wd_sub = 0)
    (h : Fin d → ℝ) (a : Fin r_s → ℝ) :
    let dh : Fin d → ℝ := fun i => ∑ j : Fin r_s, Wd_sub i j * a j
    (∀ m : Fin d_kv, (∑ i : Fin d, WK m i * (h i + dh i)) = ∑ i : Fin d, WK m i * h i) ∧
      (∀ m : Fin d_kv, (∑ i : Fin d, WV m i * (h i + dh i)) = ∑ i : Fin d, WV m i * h i) := by
  intro dh
  have hzero_mul : ∀ (M : Matrix (Fin d_kv) (Fin d) ℝ), M * Wd_sub = 0 →
      ∀ m : Fin d_kv, (∑ i : Fin d, M m i * dh i) = 0 := by
    intro M hM m
    dsimp [dh]
    have hexp :
        (∑ i : Fin d, M m i * ∑ j : Fin r_s, Wd_sub i j * a j) =
          ∑ j : Fin r_s, (M * Wd_sub) m j * a j := by
      simp_rw [Finset.mul_sum]
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [Matrix.mul_apply, Finset.sum_mul]
      refine Finset.sum_congr rfl fun i _ => by ring
    rw [hexp, hM]
    simp
  refine ⟨fun m => ?_, fun m => ?_⟩
  · have hsplit :
        (∑ i : Fin d, WK m i * (h i + dh i)) =
          (∑ i : Fin d, WK m i * h i) + (∑ i : Fin d, WK m i * dh i) := by
      rw [← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun i _ => by ring
    rw [hsplit, hzero_mul WK hK m, add_zero]
  · have hsplit :
        (∑ i : Fin d, WV m i * (h i + dh i)) =
          (∑ i : Fin d, WV m i * h i) + (∑ i : Fin d, WV m i * dh i) := by
      rw [← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun i _ => by ring
    rw [hsplit, hzero_mul WV hV m, add_zero]

/-- **Unprojected Edit KV-Pollution vs. KV-Firewalled Edit Witness:**
for `WU = ![1, 0]` and `WV = ![1, 1]`, raw edit `dh_raw = ![1, 0]` pollutes `WV · dh_raw = 1 ≠ 0`,
whereas KV-nullspace-projected `dh_fw = ![1, -1]` achieves `WU · dh_fw = 1` with `WV · dh_fw = 0`. -/
theorem unprojected_edit_kv_cache_future_attention_drift_witness :
    ∃ (WU WV : Fin 2 → ℝ) (dh_raw dh_fw : Fin 2 → ℝ),
      (∑ j : Fin 2, WU j * dh_raw j = 1) ∧
      (∑ j : Fin 2, WU j * dh_fw j = 1) ∧
      (∑ j : Fin 2, WV j * dh_raw j ≠ 0) ∧
      (∑ j : Fin 2, WV j * dh_fw j = 0) := by
  refine ⟨![1, 0], ![1, 1], ![1, 0], ![1, -1], ?_, ?_, ?_, ?_⟩ <;> simp [Fin.sum_univ_two]

/-- **Terminal-Layer Slot Transplant Turn-Termination Flip Warranty:**
transplanting `r_s` protocol neurons onto vacated tail slots `P` of the final layer strictly flips
`v_alt` to `v_eot` under any Softmax common-mode shift `μ` whenever `deficit + B_tail < gain`. -/
theorem terminal_layer_slot_transplant_kv_free_turn_flip {V d k r_s : ℕ}
    (P : Finset (Fin k)) (idx : Fin r_s ↪ Fin k)
    (hmem : ∀ j : Fin r_s, idx j ∈ P)
    (hsurj : ∀ i ∈ P, ∃ j : Fin r_s, idx j = i)
    (Wg_b Wu_b : Fin k → Fin d → ℝ) (Wd_b : Fin d → Fin k → ℝ)
    (Wg_s Wu_s : Fin r_s → Fin d → ℝ) (Wd_s : Fin d → Fin r_s → ℝ)
    (Wg_tx Wu_tx : Fin k → Fin d → ℝ) (Wd_tx : Fin d → Fin k → ℝ)
    (hkept : ∀ i ∉ P, Wg_tx i = Wg_b i ∧ Wu_tx i = Wu_b i ∧ ∀ o, Wd_tx o i = Wd_b o i)
    (hgraft : ∀ j : Fin r_s, Wg_tx (idx j) = Wg_s j ∧ Wu_tx (idx j) = Wu_s j ∧ ∀ o, Wd_tx o (idx j) = Wd_s o j)
    (WU : Fin V → Fin d → ℝ) (μ h x : Fin d → ℝ) (v_eot v_alt : Fin V)
    (B_tail gain deficit : ℝ)
    (htail : |(∑ c : Fin d, (WU v_eot c - WU v_alt c) *
      (∑ i ∈ P, Wd_b c i * (siluReal (vecDot (Wg_b i) x) * vecDot (Wu_b i) x)))| ≤ B_tail)
    (hgain : gain ≤ ∑ c : Fin d, (WU v_eot c - WU v_alt c) *
      (∑ j : Fin r_s, Wd_s c j * (siluReal (vecDot (Wg_s j) x) * vecDot (Wu_s j) x)))
    (hdef : (∑ c : Fin d, (WU v_alt c - WU v_eot c) *
      (h c + ∑ i : Fin k, Wd_b c i * (siluReal (vecDot (Wg_b i) x) * vecDot (Wu_b i) x))) ≤ deficit)
    (hflip : deficit + B_tail < gain) :
    let h_tx : Fin d → ℝ := fun c =>
      h c + ∑ i : Fin k, Wd_tx c i * (siluReal (vecDot (Wg_tx i) x) * vecDot (Wu_tx i) x)
    (∑ c : Fin d, (WU v_alt c - μ c) * h_tx c) < ∑ c : Fin d, (WU v_eot c - μ c) * h_tx c := by
  intro h_tx
  let F_all_b : Fin d → ℝ := fun c => ∑ i : Fin k, Wd_b c i * (siluReal (vecDot (Wg_b i) x) * vecDot (Wu_b i) x)
  let F_P_b : Fin d → ℝ := fun c => ∑ i ∈ P, Wd_b c i * (siluReal (vecDot (Wg_b i) x) * vecDot (Wu_b i) x)
  let F_kept_b : Fin d → ℝ := fun c =>
    ∑ i ∈ Finset.univ.filter (fun i => i ∉ P), Wd_b c i * (siluReal (vecDot (Wg_b i) x) * vecDot (Wu_b i) x)
  let F_sub : Fin d → ℝ := fun c => ∑ j : Fin r_s, Wd_s c j * (siluReal (vecDot (Wg_s j) x) * vecDot (Wu_s j) x)
  have htx_split : ∀ c : Fin d, h_tx c = h c + F_kept_b c + F_sub c := by
    intro c
    dsimp [h_tx, F_kept_b, F_sub]
    have htr := transplanted_subcircuit_zero_ghost_and_margin_shift P idx hmem hsurj
      Wg_b Wu_b Wd_b Wg_s Wu_s Wd_s Wg_tx Wu_tx Wd_tx hkept hgraft x c
    linarith
  have hb_split : ∀ c : Fin d, F_all_b c = F_kept_b c + F_P_b c := by
    intro c
    dsimp [F_all_b, F_kept_b, F_P_b]
    have hsp := (Finset.sum_filter_add_sum_filter_not (Finset.univ : Finset (Fin k))
      (fun i : Fin k => i ∉ P)
      (fun i => Wd_b c i * (siluReal (vecDot (Wg_b i) x) * vecDot (Wu_b i) x))).symm
    have hfilt_P : Finset.univ.filter (fun i : Fin k => ¬(i ∉ P)) = P := by
      ext i; simp
    rw [hsp, hfilt_P]
  have hmargin_eq :
      (∑ c : Fin d, (WU v_eot c - μ c) * h_tx c) - (∑ c : Fin d, (WU v_alt c - μ c) * h_tx c) =
        -(∑ c : Fin d, (WU v_alt c - WU v_eot c) * (h c + F_all_b c)) -
          (∑ c : Fin d, (WU v_eot c - WU v_alt c) * F_P_b c) +
          (∑ c : Fin d, (WU v_eot c - WU v_alt c) * F_sub c) := by
    simp only [← Finset.sum_sub_distrib, ← Finset.sum_add_distrib, ← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun c _ => ?_
    rw [htx_split c, hb_split c]
    ring
  have htail_hi : (∑ c : Fin d, (WU v_eot c - WU v_alt c) * F_P_b c) ≤ B_tail :=
    (le_abs_self _).trans htail
  dsimp [F_all_b] at hmargin_eq
  dsimp [F_P_b] at htail_hi hmargin_eq
  dsimp [F_sub] at hmargin_eq
  linarith

private theorem finrank_ker_ge_sub {d d_kv : ℕ}
    (f : (Fin d → ℝ) →ₗ[ℝ] (Fin d_kv → ℝ)) :
    d - d_kv ≤ Module.finrank ℝ (LinearMap.ker f) := by
  have hrn := LinearMap.finrank_range_add_finrank_ker f
  have hdom : Module.finrank ℝ (Fin d → ℝ) = d := Module.finrank_fin_fun ℝ
  have hran : Module.finrank ℝ (LinearMap.range f) ≤ d_kv := by
    have hle := Submodule.finrank_le (LinearMap.range f)
    rwa [Module.finrank_fin_fun ℝ] at hle
  omega

private theorem finrank_inf_ge_add_sub {d : ℕ}
    (A B : Submodule ℝ (Fin d → ℝ)) :
    Module.finrank ℝ A + Module.finrank ℝ B - d ≤ Module.finrank ℝ ↥(A ⊓ B) := by
  have hsup_inf := Submodule.finrank_sup_add_finrank_inf_eq A B
  have hsup_le : Module.finrank ℝ ↥(A ⊔ B) ≤ d := by
    have hle := Submodule.finrank_le (A ⊔ B)
    rwa [Module.finrank_fin_fun ℝ] at hle
  omega

private theorem finrank_finset_inf_kv_ge {d d_kv H_hor : ℕ}
    (K_map V_map : Fin H_hor → ((Fin d → ℝ) →ₗ[ℝ] (Fin d_kv → ℝ)))
    (M : Finset (Fin H_hor)) :
    d - 2 * M.card * d_kv ≤
      Module.finrank ℝ ↥(M.inf fun m => LinearMap.ker (K_map m) ⊓ LinearMap.ker (V_map m)) := by
  induction M using Finset.induction_on with
  | empty =>
    rw [Finset.card_empty, Finset.inf_empty]
    simp only [mul_zero, zero_mul, Nat.sub_zero]
    have htop : Module.finrank ℝ (⊤ : Submodule ℝ (Fin d → ℝ)) = d := by
      rw [finrank_top, Module.finrank_fin_fun ℝ]
    omega
  | @insert m₀ s hm₀ ih =>
    rw [Finset.inf_insert, Finset.card_insert_of_notMem hm₀]
    let Sm₀ : Submodule ℝ (Fin d → ℝ) := LinearMap.ker (K_map m₀) ⊓ LinearMap.ker (V_map m₀)
    let Ss : Submodule ℝ (Fin d → ℝ) := s.inf fun m => LinearMap.ker (K_map m) ⊓ LinearMap.ker (V_map m)
    have hK := finrank_ker_ge_sub (K_map m₀)
    have hV := finrank_ker_ge_sub (V_map m₀)
    have hKV := finrank_inf_ge_add_sub (LinearMap.ker (K_map m₀)) (LinearMap.ker (V_map m₀))
    have hSm₀ : d - 2 * d_kv ≤ Module.finrank ℝ Sm₀ := by
      dsimp [Sm₀]; omega
    have hcomb := finrank_inf_ge_add_sub Sm₀ Ss
    have hSs : d - 2 * s.card * d_kv ≤ Module.finrank ℝ Ss := ih
    have hmul : 2 * (s.card + 1) * d_kv = 2 * d_kv + 2 * s.card * d_kv := by ring
    change d - 2 * (s.card + 1) * d_kv ≤ Module.finrank ℝ ↥(Sm₀ ⊓ Ss)
    omega

/-- **Exact `H_hor`-Layer `GQA`/`MLA` Simultaneous KV-Nullspace Dimension Law:**
the joint multi-layer KV-cache firewall `N_kv = ⨅ m, (ker(K_map m) ⊓ ker(V_map m))` has dimension
at least `d - 2 * H_hor * d_kv` and guarantees zero Key/Value drift across all `H_hor` layers. -/
theorem multi_horizon_kv_nullspace_dimension_lower_bound
    {d d_kv H_hor : ℕ}
    (K_map V_map : Fin H_hor → ((Fin d → ℝ) →ₗ[ℝ] (Fin d_kv → ℝ))) :
    let N_kv : Submodule ℝ (Fin d → ℝ) :=
      ⨅ m : Fin H_hor, (LinearMap.ker (K_map m) ⊓ LinearMap.ker (V_map m))
    d - 2 * H_hor * d_kv ≤ Module.finrank ℝ N_kv ∧
      ∀ (dh : Fin d → ℝ), dh ∈ N_kv → ∀ (h : Fin d → ℝ) (m : Fin H_hor),
        K_map m (h + dh) = K_map m h ∧ V_map m (h + dh) = V_map m h := by
  intro N_kv
  refine ⟨?_, ?_⟩
  · have hinf_eq : N_kv = (Finset.univ : Finset (Fin H_hor)).inf
        (fun m => LinearMap.ker (K_map m) ⊓ LinearMap.ker (V_map m)) := by
      dsimp [N_kv]
      rw [Finset.inf_univ_eq_iInf]
    rw [hinf_eq]
    have hbound := finrank_finset_inf_kv_ge K_map V_map Finset.univ
    simpa [Finset.card_univ, Fintype.card_fin] using hbound
  · intro dh hdh h m
    have hm : dh ∈ LinearMap.ker (K_map m) ⊓ LinearMap.ker (V_map m) :=
      (Submodule.mem_iInf _).mp hdh m
    rcases Submodule.mem_inf.mp hm with ⟨hKm, hVm⟩
    rw [LinearMap.mem_ker] at hKm hVm
    refine ⟨?_, ?_⟩
    · rw [map_add, hKm, add_zero]
    · rw [map_add, hVm, add_zero]

/-- **Joint `(ΔW_U[S_proto] + Slot)` Protected-Vocabulary Margin Identity:**
for any two untouched vocabulary tokens `u₁, u₂ ∉ S_proto`, updating protocol unembedding rows
`S_proto` alongside `r_s` vacated terminal slots changes their pairwise logit margin under
arbitrary Softmax centerings `μ_tx, μ_b` solely by `⟨WU_b u₁ - WU_b u₂, f_sub - f_tail⟩`. -/
theorem joint_vocab_and_slot_transplant_protected_margin_exact
    {V d k r_s : ℕ}
    (S_proto : Finset (Fin V)) (P : Finset (Fin k)) (idx : Fin r_s ↪ Fin k)
    (hmem : ∀ j : Fin r_s, idx j ∈ P) (hsurj : ∀ i ∈ P, ∃ j : Fin r_s, idx j = i)
    (WU_b WU_tx : Fin V → Fin d → ℝ)
    (hWU_prot : ∀ u ∉ S_proto, WU_tx u = WU_b u)
    (Wg_b Wu_b : Fin k → Fin d → ℝ) (Wd_b : Fin d → Fin k → ℝ)
    (Wg_s Wu_s : Fin r_s → Fin d → ℝ) (Wd_s : Fin d → Fin r_s → ℝ)
    (Wg_tx Wu_tx : Fin k → Fin d → ℝ) (Wd_tx : Fin d → Fin k → ℝ)
    (hkept : ∀ i ∉ P, Wg_tx i = Wg_b i ∧ Wu_tx i = Wu_b i ∧ ∀ o, Wd_tx o i = Wd_b o i)
    (hgraft : ∀ j : Fin r_s, Wg_tx (idx j) = Wg_s j ∧ Wu_tx (idx j) = Wu_s j ∧ ∀ o, Wd_tx o (idx j) = Wd_s o j)
    (μ_tx μ_b h x : Fin d → ℝ) (u₁ u₂ : Fin V) (hu₁ : u₁ ∉ S_proto) (hu₂ : u₂ ∉ S_proto) :
    let h_base : Fin d → ℝ := fun c =>
      h c + ∑ i : Fin k, Wd_b c i * (siluReal (vecDot (Wg_b i) x) * vecDot (Wu_b i) x)
    let h_tx : Fin d → ℝ := fun c =>
      h c + ∑ i : Fin k, Wd_tx c i * (siluReal (vecDot (Wg_tx i) x) * vecDot (Wu_tx i) x)
    ((∑ c : Fin d, (WU_tx u₁ c - μ_tx c) * h_tx c) - (∑ c : Fin d, (WU_tx u₂ c - μ_tx c) * h_tx c)) -
      ((∑ c : Fin d, (WU_b u₁ c - μ_b c) * h_base c) - (∑ c : Fin d, (WU_b u₂ c - μ_b c) * h_base c)) =
      (∑ c : Fin d, (WU_b u₁ c - WU_b u₂ c) *
        (∑ j : Fin r_s, Wd_s c j * (siluReal (vecDot (Wg_s j) x) * vecDot (Wu_s j) x))) -
      (∑ c : Fin d, (WU_b u₁ c - WU_b u₂ c) *
        (∑ i ∈ P, Wd_b c i * (siluReal (vecDot (Wg_b i) x) * vecDot (Wu_b i) x))) := by
  intro h_base h_tx
  rw [hWU_prot u₁ hu₁, hWU_prot u₂ hu₂]
  let F_kept : Fin d → ℝ := fun c =>
    ∑ i ∈ Finset.univ.filter (fun i => i ∉ P), Wd_b c i * (siluReal (vecDot (Wg_b i) x) * vecDot (Wu_b i) x)
  let F_tail : Fin d → ℝ := fun c =>
    ∑ i ∈ P, Wd_b c i * (siluReal (vecDot (Wg_b i) x) * vecDot (Wu_b i) x)
  let F_sub : Fin d → ℝ := fun c =>
    ∑ j : Fin r_s, Wd_s c j * (siluReal (vecDot (Wg_s j) x) * vecDot (Wu_s j) x)
  have htx_eq : ∀ c : Fin d, h_tx c = h c + F_kept c + F_sub c := by
    intro c
    dsimp [h_tx, F_kept, F_sub]
    have htr := transplanted_subcircuit_zero_ghost_and_margin_shift P idx hmem hsurj
      Wg_b Wu_b Wd_b Wg_s Wu_s Wd_s Wg_tx Wu_tx Wd_tx hkept hgraft x c
    linarith
  have hb_eq : ∀ c : Fin d, h_base c = h c + F_kept c + F_tail c := by
    intro c
    dsimp [h_base, F_kept, F_tail]
    have hsp := (Finset.sum_filter_add_sum_filter_not (Finset.univ : Finset (Fin k))
      (fun i : Fin k => i ∉ P)
      (fun i => Wd_b c i * (siluReal (vecDot (Wg_b i) x) * vecDot (Wu_b i) x))).symm
    have hfilt : Finset.univ.filter (fun i : Fin k => ¬(i ∉ P)) = P := by ext i; simp
    rw [hsp, hfilt]
    ring
  simp only [← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun c _ => ?_
  change (((WU_b u₁ c - μ_tx c) * h_tx c - (WU_b u₂ c - μ_tx c) * h_tx c) -
      ((WU_b u₁ c - μ_b c) * h_base c - (WU_b u₂ c - μ_b c) * h_base c)) =
    (WU_b u₁ c - WU_b u₂ c) * F_sub c - (WU_b u₁ c - WU_b u₂ c) * F_tail c
  rw [htx_eq c, hb_eq c]
  ring

/-- **Joint `(ΔW_U[S_proto] + Slot)` Raw-Base Turn-Termination Flip Warranty:**
installing `WU_tx[v_eot] = WU_i[v_eot]` (`v_eot ∈ S_proto`) alongside `r_s` terminal protocol slots
strictly flips the updated `WU_tx` readout from `v_alt ∉ S_proto` to `v_eot ∈ S_proto` under any
Softmax centering `μ` whenever `deficit + B_tail < gain`. -/
theorem joint_vocab_and_slot_raw_base_eot_flip
    {V d k r_s : ℕ}
    (S_proto : Finset (Fin V)) (P : Finset (Fin k)) (idx : Fin r_s ↪ Fin k)
    (hmem : ∀ j : Fin r_s, idx j ∈ P) (hsurj : ∀ i ∈ P, ∃ j : Fin r_s, idx j = i)
    (WU_b WU_i WU_tx : Fin V → Fin d → ℝ)
    (hWU_prot : ∀ u ∉ S_proto, WU_tx u = WU_b u)
    (hWU_proto : ∀ p ∈ S_proto, WU_tx p = WU_i p)
    (Wg_b Wu_b : Fin k → Fin d → ℝ) (Wd_b : Fin d → Fin k → ℝ)
    (Wg_s Wu_s : Fin r_s → Fin d → ℝ) (Wd_s : Fin d → Fin r_s → ℝ)
    (Wg_tx Wu_tx : Fin k → Fin d → ℝ) (Wd_tx : Fin d → Fin k → ℝ)
    (hkept : ∀ i ∉ P, Wg_tx i = Wg_b i ∧ Wu_tx i = Wu_b i ∧ ∀ o, Wd_tx o i = Wd_b o i)
    (hgraft : ∀ j : Fin r_s, Wg_tx (idx j) = Wg_s j ∧ Wu_tx (idx j) = Wu_s j ∧ ∀ o, Wd_tx o (idx j) = Wd_s o j)
    (μ h x : Fin d → ℝ) (v_eot v_alt : Fin V) (heot : v_eot ∈ S_proto) (halt : v_alt ∉ S_proto)
    (B_tail gain deficit : ℝ)
    (htail : |(∑ c : Fin d, (WU_i v_eot c - WU_b v_alt c) *
      (∑ i ∈ P, Wd_b c i * (siluReal (vecDot (Wg_b i) x) * vecDot (Wu_b i) x)))| ≤ B_tail)
    (hgain : gain ≤ ∑ c : Fin d, (WU_i v_eot c - WU_b v_alt c) *
      (∑ j : Fin r_s, Wd_s c j * (siluReal (vecDot (Wg_s j) x) * vecDot (Wu_s j) x)))
    (hdef : (∑ c : Fin d, (WU_b v_alt c - WU_i v_eot c) *
      (h c + ∑ i : Fin k, Wd_b c i * (siluReal (vecDot (Wg_b i) x) * vecDot (Wu_b i) x))) ≤ deficit)
    (hflip : deficit + B_tail < gain) :
    let h_tx : Fin d → ℝ := fun c =>
      h c + ∑ i : Fin k, Wd_tx c i * (siluReal (vecDot (Wg_tx i) x) * vecDot (Wu_tx i) x)
    (∑ c : Fin d, (WU_tx v_alt c - μ c) * h_tx c) < ∑ c : Fin d, (WU_tx v_eot c - μ c) * h_tx c := by
  intro h_tx
  rw [hWU_proto v_eot heot, hWU_prot v_alt halt]
  let F_all_b : Fin d → ℝ := fun c => ∑ i : Fin k, Wd_b c i * (siluReal (vecDot (Wg_b i) x) * vecDot (Wu_b i) x)
  let F_P_b : Fin d → ℝ := fun c => ∑ i ∈ P, Wd_b c i * (siluReal (vecDot (Wg_b i) x) * vecDot (Wu_b i) x)
  let F_kept_b : Fin d → ℝ := fun c =>
    ∑ i ∈ Finset.univ.filter (fun i => i ∉ P), Wd_b c i * (siluReal (vecDot (Wg_b i) x) * vecDot (Wu_b i) x)
  let F_sub : Fin d → ℝ := fun c => ∑ j : Fin r_s, Wd_s c j * (siluReal (vecDot (Wg_s j) x) * vecDot (Wu_s j) x)
  have htx_split : ∀ c : Fin d, h_tx c = h c + F_kept_b c + F_sub c := by
    intro c
    dsimp [h_tx, F_kept_b, F_sub]
    have htr := transplanted_subcircuit_zero_ghost_and_margin_shift P idx hmem hsurj
      Wg_b Wu_b Wd_b Wg_s Wu_s Wd_s Wg_tx Wu_tx Wd_tx hkept hgraft x c
    linarith
  have hb_split : ∀ c : Fin d, F_all_b c = F_kept_b c + F_P_b c := by
    intro c
    dsimp [F_all_b, F_kept_b, F_P_b]
    have hsp := (Finset.sum_filter_add_sum_filter_not (Finset.univ : Finset (Fin k))
      (fun i : Fin k => i ∉ P)
      (fun i => Wd_b c i * (siluReal (vecDot (Wg_b i) x) * vecDot (Wu_b i) x))).symm
    have hfilt_P : Finset.univ.filter (fun i : Fin k => ¬(i ∉ P)) = P := by ext i; simp
    rw [hsp, hfilt_P]
  have hmargin_eq :
      (∑ c : Fin d, (WU_i v_eot c - μ c) * h_tx c) - (∑ c : Fin d, (WU_b v_alt c - μ c) * h_tx c) =
        -(∑ c : Fin d, (WU_b v_alt c - WU_i v_eot c) * (h c + F_all_b c)) -
          (∑ c : Fin d, (WU_i v_eot c - WU_b v_alt c) * F_P_b c) +
          (∑ c : Fin d, (WU_i v_eot c - WU_b v_alt c) * F_sub c) := by
    simp only [← Finset.sum_sub_distrib, ← Finset.sum_add_distrib, ← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun c _ => ?_
    rw [htx_split c, hb_split c]
    ring
  have htail_hi : (∑ c : Fin d, (WU_i v_eot c - WU_b v_alt c) * F_P_b c) ≤ B_tail :=
    (le_abs_self _).trans htail
  dsimp [F_all_b] at hmargin_eq
  dsimp [F_P_b] at htail_hi hmargin_eq
  dsimp [F_sub] at hmargin_eq
  linarith

end KVCacheFirewallAndSlotTransplant

end

end StandaloneProofs.MechanisticInterpretability.AttentionSoftmaxSimplexCascadesAndKVCacheNullspace
