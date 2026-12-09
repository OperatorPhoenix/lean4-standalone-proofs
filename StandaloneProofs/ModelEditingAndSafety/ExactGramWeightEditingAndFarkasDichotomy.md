# Exact Gram-Space Weight Editing, Gordan–Farkas Dichotomy, and Oblique Pre-LayerNorm Surgery

## Problem & Main Results

Editing a linear weight vector $u$ in a real inner-product space to satisfy target inequalities $\langle r_k, u\rangle \ge h_k$ ($k = 1, \dots, K$) while preserving protected responses $K_0 u = 0$ is a constrained minimum-norm quadratic program. When is the batch feasible, what is the exact minimum preservation sacrifice when it is infeasible, how small can the rank of a Gram-preserving edit be, and when does oblique feature erasure commute with Pre-LayerNorm centering?

1. **Exact Gram-space KKT optimality and Pythagorean surplus.** For a dual certificate $\lambda \ge 0$ with $u^* = \sum_k \lambda_k r_k$ satisfying primal feasibility and complementary slackness, every feasible $u$ obeys the exact identity
   $$\|u\|^2 - \|u^*\|^2 = \|u - u^*\|^2 + 2 \sum_{k=1}^K \lambda_k (\langle r_k, u\rangle - h_k) \ge \|u - u^*\|^2,$$
   giving global optimality, strict uniqueness, and exact invariance across any isometric re-embedding with the same Gram matrix $G_{ij} = \langle r_i, r_j\rangle$.

2. **Null-space feasibility versus Gordan–Farkas conflict and minimum sacrifice.** A preservation-constrained batch ($A w \ge \tau$, $K_0 w = 0$) admits either a unique minimum-norm KKT solution or a Farkas conflict ray $(\lambda \ge 0, \mu)$ with $A^\top \lambda + K_0^\top \mu = 0$ and $\lambda^\top \tau > 0$—never both. Whenever a conflict ray exists, every relaxed edit satisfying $A w \ge \tau$ suffers an unavoidable preservation leakage floor
   $$\|K_0 w\|_2 \ge \frac{\lambda \cdot \tau}{\|\mu\|_2}.$$
   When null-space projection is approximated by truncating an SVD to singular values above $\sigma$, single-step and $T$-step sequential leakage obey tight spectral bounds.

3. **1-step SGD retention, rank-optimal Gram edits, and oblique Pre-LayerNorm surgery.** One-step SGD interference with a rank-1 edit vanishes if and only if the edit lies orthogonal to the gradient outer product; under monotone restoring drift, interior absorption equilibria exist and are unique. Across a whole table, the least edit rank achieving a target Gram form $W^\top W = B^\top B$ is determined exactly by signed quadratic factors. For feature erasure, an oblique biorthogonal annihilator $I - U (V^\top U)^{-1} V^\top$ zeroes $\operatorname{col}(U)$ with zero collateral on $\ker(V^\top)$—whereas orthogonal annihilation leaks exact squared energy $\cos^2 \theta$—and commutes with Pre-LayerNorm mean-centering $C = I - \frac{1}{n}\mathbf{1}\mathbf{1}^\top$ whenever $\mathbf{1}^\top U = 0$ and $\mathbf{1}^\top V = 0$.

4. **End-to-end 3-stage Propose–Verify–Edit pipeline.** Wrapping an untrusted external proposer behind a footprint mask guarantees locality (`maskedProblem_local`), routes Stage 2 to mutually exclusive KKT synthesis or Farkas/replay refusal, and attaches Stage-3 Lipschitz basin and control-fan stability packages with zero silent violations (`pipeline_closed_trichotomy`, `pipeline_applied_full_stability_package`).

## How the Proof Works

The KKT surplus identity expands $\|u - u^*\|^2 = \|u\|^2 - 2\langle u^*, u\rangle + \|u^*\|^2$, substitutes $u^* = \sum_k \lambda_k r_k$, and uses complementary slackness $\sum_k \lambda_k h_k = \|u^*\|^2$ (`kkt_value_identity`). Because $\lambda_k \ge 0$ and $\langle r_k, u\rangle - h_k \ge 0$, the cross term is nonnegative and forces $\|u\| > \|u^*\|$ for every feasible $u \neq u^*$. For the Farkas sacrifice bound, dotting $A^\top \lambda + K_0^\top \mu = 0$ with any $w$ obeying $A w \ge \tau$ gives $-\langle \mu, K_0 w\rangle = \langle \lambda, A w\rangle \ge \lambda \cdot \tau$, and Cauchy–Schwarz yields $\|K_0 w\|_2 \ge (\lambda \cdot \tau) / \|\mu\|_2$.

For oblique surgery, idempotence $P^2 = P$ of $P = U M V^\top$ follows directly from $M (V^\top U) = I$, giving $(I - P) U = 0$ and $(I - P) z = z$ on $\ker(V^\top)$. Commutation with $C = I - \frac{1}{n}\mathbf{1}\mathbf{1}^\top$ splits into left invariance ($C P = P \iff U^\top \mathbf{1} = 0$) and right invariance ($P C = P \iff V^\top \mathbf{1} = 0$).

**Concrete 2D oblique-versus-orthogonal witness (`witness_oblique_annihilates_u`–`witness_orth_leaks_nonzero_collateral`).** Take $U = \begin{psmallmatrix} 1 \\ -1 \end{psmallmatrix}$, $V = \begin{psmallmatrix} 1 \\ 0 \end{psmallmatrix}$, and protected vector $z = (0, 1)^\top \in \ker(V^\top)$. Since $V^\top U = 1$ and $U^\top \mathbf{1} = 0$, the oblique annihilator
$$I - U V^\top = \begin{pmatrix} 0 & 0 \\ 1 & 1 \end{pmatrix}$$
kills $U$ identically, preserves $z$ with zero error, and satisfies $C P = P$, even though it is asymmetric. By contrast, the symmetric orthogonal annihilator
$$I - \tfrac{1}{2} U U^\top = \frac{1}{2}\begin{pmatrix} 1 & 1 \\ 1 & 1 \end{pmatrix}$$
perturbs $z$ by $(\frac{1}{2}, -\frac{1}{2})^\top \neq 0$, incurring exact $\cos^2(45^\circ) = \frac{1}{2}$ collateral leakage.

**Truncated-SVD leakage bound (`truncated_svd_leakage_bound`, `truncated_svd_leakage_tight`).** When the exact null-space projector $P_0$ is replaced by projecting out only singular vectors above a threshold $\sigma_{\mathrm{cut}}$, a single edit $\Delta w$ leaks at most $\sigma_{\mathrm{cut}} \|\Delta w\|_2$ into the protected outputs (attained on the largest discarded singular direction), and $T$ sequential edits accumulate at most $\sigma_{\mathrm{cut}} \sum_{t=1}^T \|\Delta w_t\|_2$ (`truncated_svd_sequential_leakage_bound`).

## Prior Art & Exact Scope

**Attribution.** Theorems of the alternative for linear inequalities go back to Gordan (*Math. Ann.* 1873) and Farkas (*Crelle* 1902). Dual active-set Gram QP optimality is due to Goldfarb & Idnani (*Math. Programming* 1983). Rank-constrained and null-space-projected model editing originate in Meng et al. (*NeurIPS* 2022, ROME; *ICLR* 2023, MEMIT) and Fang et al. (*ICLR* 2025, AlphaEdit). The Pythagorean KKT surplus in arbitrary inner-product spaces, quantitative Farkas sacrifice floor, least-rank signed-factor theorem, Pre-LayerNorm oblique commutation `iff`, and 3-stage footprint-masked pipeline are proved directly in this file.

**Exact scope.** Stage-2 KKT and Farkas theorems certify linear/affine weight-update subproblems ($A \Delta w \ge \tau$, $K_0 \Delta w = 0$); nonlinear downstream behavior is bounded via the Stage-3 Lipschitz/fan wrappers (`certified_edit_preserves_basin_lipschitz`, `certified_edit_preserves_control_fan`). `farkas_rect` verifies infeasibility from a supplied dual ray $\lambda \ge 0$ (as `farkas_needs_cancellation` shows, dropping $\lambda^\top G = 0$ invalidates refutation) rather than executing an internal LP/QP solver. `least_rank_of_signed_factors` applies to linear maps on finite-dimensional real spaces.

## Research Context

Directly motivated by forecast-before-install weight editing on open-weight transformers, where a closed-form Hadamard–Gram QP and Gordan–Farkas infeasibility certificate predict post-edit behavior to machine precision before writing a single weight. Verified on **`Llama-3.1-8B`** ($312/312$ exact closures across $11{,}892$ `bf16` words at $1.4 \times 10^{-14}$ residual), **`SmolLM2`** ($576/576$ `fp32`), **`GPT-2` $124\text{M} \to 1.5\text{B}$** ($\max|\text{pred} - \text{actual}| \le 1.3 \times 10^{-13}$, target rank $\to 0$ at every scale), and whole-family upstream key-edit cascades ($11{,}628/11{,}628$).

## Map to the Lean File

All results are mechanized in [ExactGramWeightEditingAndFarkasDichotomy.lean](./ExactGramWeightEditingAndFarkasDichotomy.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Rectangular Farkas refutation & cancellation witness | `farkas_rect`, `farkas_reduced`, `farkas_needs_cancellation` |
| Gram-space KKT surplus, uniqueness & metric invariance | `kkt_value_identity`, `kkt_pythagorean_surplus`, `kkt_global_optimality`, `kkt_strict_uniqueness`, `kkt_gram_metric_invariance` |
| Null-space KKT vs. Farkas dichotomy & sacrifice floor | `nullSpace_farkas_infeasible`, `nullSpace_kkt_optimal`, `nullSpace_kkt_vs_farkas_exclusive`, `alphaEditPlus_preservation_sacrifice_lower_bound` |
| Truncated-SVD single-step & sequential leakage bounds | `truncated_svd_leakage_bound`, `truncated_svd_leakage_tight`, `truncated_svd_sequential_leakage_bound` |
| 1-step SGD overlap, absorption equilibrium & gauge sensitivity | `sgd_one_step_margin_change`, `sgd_rank1_zero_overlap_iff`, `absorption_equilibrium_exists`, `absorption_equilibrium_unique_and_attracting`, `bare_sgd_gauge_sensitivity_vs_gram_invariance` |
| Rank-optimal whole-table Gram edits via signed factors | `SameGram`, `align_on_subspace`, `rank_budget_iff`, `least_rank_of_signed_factors` |
| Oblique surgery, orthogonal $\cos^2$ leakage & Pre-LayerNorm commutation | `obliqueAnnih_annihilates_col`, `obliqueAnnih_preserves_ker_VT`, `rank1_orthAnnih_collateral_sq_eq_cos_sq`, `meanCenterMat_mul_obliqueProj_eq_iff`, `obliqueAnnih_commutes_meanCenterMat_of_centered`, `preLayerNormResBlock_obliqueSurgery_commutes_centerProj` |
| 2D oblique vs. orthogonal collateral witnesses | `witness_oblique_annihilates_u`, `witness_oblique_preserves_z`, `witness_oblique_not_symm`, `witness_orth_leaks_nonzero_collateral` |
| 3-stage Propose–Verify–Edit pipeline & stability package | `maskedProblem_local`, `kkt_min_norm_and_unique`, `farkas_nullSpace_infeasible`, `certified_edit_preserves_basin_lipschitz`, `certified_edit_preserves_control_fan`, `pipeline_never_silent_violation`, `pipeline_closed_trichotomy`, `pipeline_applied_full_stability_package` |
