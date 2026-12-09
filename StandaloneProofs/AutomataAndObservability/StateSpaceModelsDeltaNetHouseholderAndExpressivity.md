# State-Space Models, Gated DeltaNet Householder Geometry, Kaczmarz ICL, and Expressivity Walls

## Problem & Main Results

Modern sequence models split between linear/selective state-space recurrences (SSMs, LRUs, Gated DeltaNet) and unbounded-KV-cache softmax attention. This unit proves the exact algebraic stability, associative-memory convergence, two-way expressivity separation, and reduced-Krylov capacity walls governing these architectures:

1. **Complex-rotation SSM stability, RoPE-as-unitary-SSM, and LRU sensitivity dichotomy.**
   - Damped $2 \times 2$ rotation transitions $A(r, \theta) = r\,\mathrm{rot}_2(\theta)$ recover RoPE as the lossless unitary $r = 1$ limit (`dampedRot2_one_eq_rot2`) and partition into a 3-regime stability trichotomy (`dampedRot2_stability_trichotomy`).
   - Long memory horizons force proportional $\ell^1$ input sensitivity (`memory_horizon_l1_sensitivity_lower_bound`), yielding an exact input-quantization no-flip criterion (`ssm_quantized_input_no_flip_iff`). Under Orvieto LRU normalization $\gamma = \sqrt{1 - r^2}$, unit $\ell^2$ impulse energy (`lru_l2_impulse_energy_eq_one`) coexists with diverging $\ell^1$ sensitivity $\sqrt{(1+r)/(1-r)} \to +\infty$ (`lru_l1_sensitivity_tendsto_atTop`).
   - Diagonal SSM observability over any field is characterized exactly by Vandermonde/PBH distinct eigenvalues and nonzero readouts (`diagonal_ssm_futureSeparated_iff`, `diagonal_ssm_unobs_eq_bot_iff`).

2. **Gated DeltaNet Householder contraction, Kaczmarz ICL, and Newton–Schulz whitening.**
   - Generalized Householder maps $T_{\alpha, \beta, k}(v) = \alpha(v - \beta \langle k, v \rangle k)$ are contractive if and only if $0 \le \beta \le 2$ (`deltaHouseholder_contractive_iff`), specializing to idempotent erasure at $\beta = 1$ and isometric parity reflection at $\beta = 2$ (`householder_parity_iter`), with exact associative-memory overwrite and orthogonal zero-crosstalk (`deltaMemMatrixUpdate_mulVec_overwrite`, `deltaMemMatrixUpdate_mulVec_orth`).
   - Each DeltaNet Kaczmarz update obeys exact Pythagorean Frobenius descent (`deltaKaczmarzStep_pythagorean_descent`), steepest at $\beta = 1$ (`deltaKaczmarzStep_steepest_at_one`), coincides on one orthonormal pass with minimum-Frobenius Gram-KKT synthesis (`deltaKaczmarzPass_pythagorean_min_frob`), achieves vanishing cyclic residuals and frame geometric decay (`deltaKaczmarz_frame_geometric_decay`), and hits a sharp Farkas squared-error floor on conflicting contexts (`conflicting_context_residual_floor_pos`).
   - On coherent keys, 1-pass forgetting follows an exact recency–crosstalk envelope (`deltaKaczmarzPass_coherence_forgetting_envelope`), while Newton–Schulz key whitening contracts Gram eigenvalues and mutual coherence doubly exponentially across $(0, \sqrt{3})$ (`nsStep_iter_sq_doubly_exponential`, `nsUnitKey_coherence_doubly_exponential`, `deltaKaczmarz_nsWhitened_greedy_geometric_decay`).

3. **Exact two-way Transformer-vs-SSM separation and hybrid dominance.**
   - *Direction 1 (Copy / associative recall):* any $d$-dimensional linear SSM or DeltaNet matrix state fails exact recall once $M > d$ (`ssm_associative_recall_rank_wall`, `deltanet_seq_cannot_escape_rank_wall`), whereas 2D softmax attention with regular-polygon keys solves unbounded recall ($M$ arbitrary) at $O(\log M)$ temperature (`softmax_beats_ssm_rank_wall_in_dim2`).
   - *Direction 2 (State tracking / parity):* $O(1)$-state $\beta = 2$ Householder DeltaNet computes unbounded-length bitstream parity with horizon-1 collapse, whereas fixed-temperature softmax attention disperses to zero (`householder_parity_vs_fixed_temp_attention`).
   - A 2-component hybrid `(SoftmaxAttention, HouseholderDeltaNet)` strictly dominates both pure families (`hybrid_attention_deltanet_strictly_dominates`).

4. **Multi-generator reduced-Krylov collapse and horizon-independent Selective-SSM Zaslavsky wall.**
   - Multi-generator affine recurrences collapse behaviorally at horizon `reducedFutureRank - 1` (`affine_reduced_krylov_crystallization`), bounding 1-layer ReLU disconnected decision islands independently of rollout length $T$ by Zaslavsky's arrangement count $N \le \mathrm{zaslavskySum}(m, r_{\mathrm{red}})$ (`affine_polynomial_rollout_relu_zaslavsky_wall`), strictly tighter than the ambient dimension ceiling on a concrete 2-generator $\mathbb{R}^3$ witness (`witness_wall_strictly_beats_ambient`).

## How the Proof Works

The Householder norm identity $\|v - \beta\langle k, v \rangle k\|^2 = \|v\|^2 - \beta(2 - \beta)\langle k, v \rangle^2$ for unit $k$ immediately locks contraction to $\beta(2 - \beta) \ge 0$, i.e., $\beta \in [0, 2]$, maximizes one-step descent at $\beta = 1$, and yields exact isometry at $\beta = 2$. In the two-way separation, linear querying $S k_t$ maps at most $d$ linearly independent keys to arbitrary values (pigeonhole rank bound), while regular-polygon unit keys in $\mathbb{R}^2$ maintain positive cosine gap $1 - \cos(2\pi/M) > 0$ so softmax separates any $M$ keys once $\beta \gtrsim \log M$. Conversely, $\beta = 2$ Householder reflection multiplies a 1D sign state by $-1$ on every `1` bit with zero drift over arbitrary length.

**Worked sharpness witnesses.**
- *2-key crosstalk sharpness (`deltaKaczmarzPass_crosstalk_envelope_sharp_two_keys`):* two non-orthogonal keys attain the exact 1-pass recency–crosstalk forgetting envelope, proving final-key recall is exact while earlier keys suffer coherence leakage proportional to $\lvert\langle k_1, k_2 \rangle\rvert$.
- *Strict reduced-Krylov Zaslavsky separation (`witness_wall_strictly_beats_ambient`):* two non-commuting generators in $\mathbb{R}^3$ whose reachable future space has reduced rank $2$ cap ReLU islands strictly below the ambient $\mathbb{R}^3$ Zaslavsky ceiling across all horizons.

## Prior Art & Exact Scope

- **SSMs, LRUs, and Mamba:** R. E. Kalman (1960); A. Gu, K. Goel & C. Ré (ICLR 2022); A. Orvieto et al. (ICML 2023); A. Gu & T. Dao (2023); J. Su et al. (2021); T. Zaslavsky (1975).
- **DeltaNet, Kaczmarz, and expressivity separation:** S. Kaczmarz (1937); S. Yang, J. Kautz & A. Hatamizadeh (ICLR 2025); J. Siems et al. (2025); R. Grazzi et al. (ICLR 2025); S. Jelassi et al. (ICML 2024); W. Merrill, J. Petty & A. Sabharwal (ICML 2024); D. Chiang & P. Cholak (ACL 2022); F. Barbero et al. (NeurIPS 2024).
- **Provenance:** `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample` + `Mechanization of Known Theorem`.
- **Exact scope:** Observability, LRU sensitivity, and Krylov Zaslavsky walls apply to exact finite-dimensional linear or finitely switched affine recurrences (not nonlinear inter-step activations). The $M > d$ recall wall governs single-head linear matrix states $S k_t$; multi-head states with total capacity $H d_k \ge M$ or nonlinear readouts escape the single-head bound.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to formalize spectral stability and memory-fragility conservation for complex-rotation SSMs/LRUs, generalized Householder contraction ($\|I - \beta k k^\top\|_2 \le 1$) and online Kaczmarz / Newton–Schulz whitened in-context regression convergence for Gated DeltaNet, multi-generator Krylov rank walls, and exact two-way finite-state expressivity separation between Transformers, SSMs, and hybrids.

## Map to the Lean File

All declarations live in [StateSpaceModelsDeltaNetHouseholderAndExpressivity.lean](./StateSpaceModelsDeltaNetHouseholderAndExpressivity.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Damped-rotation SSM stability, LRU $\ell^1$ blowup & diagonal observability | `dampedRot2_one_eq_rot2`, `dampedRot2_stability_trichotomy`, `memory_horizon_l1_sensitivity_lower_bound`, `lru_l2_impulse_energy_eq_one`, `lru_l1_sensitivity_tendsto_atTop`, `diagonal_ssm_futureSeparated_iff`, `diagonal_ssm_unobs_eq_bot_iff` |
| Householder $[0, 2]$ contraction, DeltaProduct & associative memory | `deltaHouseholder_contractive_iff`, `householder_parity_iter`, `deltaProduct_contractive`, `deltaMemMatrixUpdate_mulVec_overwrite`, `deltaMemMatrixUpdate_mulVec_orth` |
| Kaczmarz Pythagorean descent, Gram-KKT equivalence & Farkas floor | `deltaKaczmarzStep_pythagorean_descent`, `deltaKaczmarzStep_steepest_at_one`, `deltaKaczmarzPass_pythagorean_min_frob`, `deltaKaczmarz_frame_geometric_decay`, `conflicting_context_residual_floor_pos` |
| Recency–crosstalk envelope & Newton–Schulz doubly-exponential whitening | `deltaKaczmarzPass_coherence_forgetting_envelope`, `deltaKaczmarzPass_crosstalk_envelope_sharp_two_keys`, `nsStep_iter_sq_doubly_exponential`, `nsUnitKey_coherence_doubly_exponential`, `nsUnitKey_frame_lower_bound`, `deltaKaczmarz_nsWhitened_greedy_geometric_decay` |
| Two-way Transformer-vs-SSM separation & hybrid dominance | `ssm_associative_recall_rank_wall`, `deltanet_seq_cannot_escape_rank_wall`, `softmax_beats_ssm_rank_wall_in_dim2`, `householder_parity_vs_fixed_temp_attention`, `hybrid_attention_deltanet_strictly_dominates` |
| Reduced-Krylov collapse & Selective-SSM Zaslavsky capacity wall | `affine_reduced_krylov_crystallization`, `affine_polynomial_rollout_relu_zaslavsky_wall`, `witness_reducedFutureRank_eq_two`, `witness_wall_strictly_beats_ambient` |
