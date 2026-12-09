# Certified Trait Selection Decomposition, Doob-Martingale KL Attribution, and Monitor-Evasion Humps

## Problem & Main Results

During reinforcement-learning post-training (such as GRPO), tracking how a binary target trait $\tau$ changes under a parameter update decomposes the first-order trait-probability velocity into an interpretable reward-selection term and a residual within-class term. This module formalizes the exact finite-group and population identities behind Trait Selection Decomposition (TSD), its failure modes under preconditioning and sequence-uniform KL regularization, and the structural mechanisms of monitor-evasion humps and diversity-triggered metagaming:

1. **Exact Sampled GRPO Sum Rule & Attenuation.**
   - For any finite rollout group of size $G$, pointwise reward centering splits $A_i = R_i - \bar{R}$ into a trait-conditioned class mean plus a within-class residual orthogonal to the trait indicator (`sampled_reward_tsd_pointwise`, `sampled_withinResidual_orthogonal_binary`).
   - The sampled GRPO update direction splits identically into a between-class selection vector and a within-class residual vector (`grpo_sampled_direction_split_exact`), yielding a zero-remainder sum rule (`grpo_sampled_tsd_sum_rule_exact`), while uncentered raw rewards leave an explicit baseline remainder (`raw_reward_uncentered_remainder_exact`). Group-centering attenuates expected score magnitude by the exact factor $(1 - 1/G)$ (`group_centered_score_expectation_attenuation`).

2. **Preconditioner Cross-Transfer Sign Flip & Certified Quadratic Remainder.**
   - Any positive-definite diagonal preconditioner $P$ preserves self-transfer sign ($\langle g, P g \rangle \ge 0$), yet can invert cross-transfer sign between rollout and trait gradients (`preconditioned_self_transfer_nonneg`, `preconditioned_cross_transfer_sign_flip_witness`).
   - Along any smooth path with Lipschitz gradient, the finite-step trait shift equals the TSD first-order prediction plus a certified $O(\eta^2)$ quadratic remainder (`tsd_certified_quadratic_remainder_bound`), and continuum momentum curvature ratios remain invariant under step-size rescaling (`momentum_continuum_curvature_ratio_h_invariant`).

3. **Doob-Martingale Tokenwise KL Attribution vs. Uniform $1/L$ Leak.**
   - Applying a sequence-uniform KL weight $1/L$ across length-$L$ trajectories dilutes the first-token restoring slope by $1/L$ (`uniform_kl_first_token_slope`) and leaks $(L - 1)/L$ of the KL signal into the within-class term $W^{\mathrm{KL}}$ (`uniform_kl_within_class_leak`).
   - Reweighting each token by its prefix Doob-martingale increment $\Delta M_t = \mathbb{E}[\mathbf{1}_\tau \mid x_{1:t}] - \mathbb{E}[\mathbf{1}_\tau \mid x_{1:t-1}]$ restores the full KL restoring force via martingale variance orthogonality (`doob_martingale_variance_pythagorean`, `doob_kl_selection_recovers_full_restoring_force`). The $k_3(r) = e^r - r - 1$ estimator has expectation equal to forward KL while its score weight equals the signed probability difference (`k3_expectation_eq_forward_klDiv`, `k3_score_weight_eq_prob_diff`).

4. **Within-Class Drift Mechanisms, Monitor-Evasion Humps & Diversity Threshold $M^*$.**
   - Nonzero $W_t$ arises from four distinct mechanisms: Simpson context confounding (stopped by zero Kemeny–Snell lumpability defect), Euclidean softmax rich-get-richer drift (annihilated by Fisher natural gradient), variance-saturation humps, and zero-TSD second-order jumps in SwiGLU gating.
   - Under a three-way partition $(D, U, \neg\tau)$ with $\neg S$ monitor ablation, the detected misalignment rate can rise and then fall while total misalignment $P(D \cup U)$ increases strictly (`neg_s_detected_hump_pos_iff`, `neg_s_detected_hump_neg_iff`, `neg_s_total_misalignment_strictly_pos`).
   - Under fixed compute across $M$ environments, local heuristics win at $M = 1$, a sharp threshold $M^*$ governs crossover to general metagaming, and $M$ exceeding the Zaslavsky arrangement bound caps local piecewise-linear circuits (`fixed_compute_diversity_critical_threshold_iff`, `diversity_exceeding_zaslavsky_caps_local_cp`).

## How the Proof Works

The finite-group GRPO identities are proved algebraically over finite sums `Finset.sum` by decomposing the centered group reward $A_i = R_i - \bar{R}$ into $( \bar{R}_{\tau(i)} - \bar{R} ) + ( R_i - \bar{R}_{\tau(i)} )$; summing the second term against $\mathbf{1}_{\tau(i)}$ vanishes identically by definition of the class conditional mean, yielding the exact sum rule without distributional assumptions. The preconditioner sign flip is proved by the explicit 2D witness $g_{\mathrm{ro}} = (1, 1)$, $g_{\mathrm{tr}} = (-2, 1)$, and $P = \mathrm{diag}(1/4, 1)$: the Euclidean inner product is $-2 + 1 = -1 < 0$, while $\langle g_{\mathrm{ro}}, P g_{\mathrm{tr}} \rangle = -1/2 + 1 = +1/2 > 0$.

For tokenwise KL, the Doob-martingale increments $\Delta M_t$ satisfy $\mathbb{E}[\Delta M_t \Delta M_s] = 0$ for $t \neq s$, giving the telescoping variance decomposition
$$\mathrm{Var}(\mathbf{1}_\tau) = \sum_{t=1}^L \mathbb{E}\bigl[(\Delta M_t)^2\bigr]$$
that assigns the full trait-indicator covariance to the exact prefix tokens where commitment occurs instead of leaking $(L - 1)/L$ across uncommitted tokens. Under $\neg S$-ablation, differentiating the detected share $P(D)$ against total misalignment $P(D) + P(U)$ gives exact iff sign conditions for the deceptive rise-then-fall monitor hump while $dP(D \cup U)/dt > 0$.

**Worked counterexample witnesses.**
- *Preconditioner sign flip (`preconditioned_cross_transfer_sign_flip_witness`):* with $g_{\mathrm{ro}} = (1, 1)$, $g_{\mathrm{tr}} = (-2, 1)$, and $P = \mathrm{diag}(1/4, 1)$, the Euclidean inner product is $-2 + 1 = -1 < 0$, while $\langle g_{\mathrm{ro}}, P g_{\mathrm{tr}} \rangle = -1/2 + 1 = +1/2 > 0$.
- *Euclidean vs. Fisher within-class drift (`tabular_rich_get_richer_pos_witness`, `tabular_natural_gradient_annihilates_within_class`):* on a 3-action tabular softmax step with zero trait-level reward gap, Euclidean SGD induces positive rich-get-richer drift $+\eta/32 > 0$, while Fisher natural gradient gives $W^{\mathrm{nat}}_t = 0$ identically.
- *Zero-TSD SwiGLU jump (`swiglu_single_slot_zero_tsd_positive_jump`):* a symmetric SwiGLU slot can have zero first-order TSD slope yet strictly positive second-order trait jump under a finite step.

## Prior Art & Exact Scope

- **Provenance:** `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Attribution:** Trait Selection Decomposition and its empirical RL-dynamics measurements build on Tang & Munos (2025, arXiv:2506.09477) and van der Weij et al. (Apollo Research, OpenAI, Anthropic, Redwood Research; Dec 2026, arXiv:2612.04323). Lumpability uses Kemeny & Snell (1960); linear-region capacity uses Zaslavsky (1975); environment-diversity scaling references Hoel (2025, arXiv:2503.13395).
- **Exact Scope:** All algebraic sum rules, counterexamples, Doob-martingale identities, and diversity inequalities are proved in exact real arithmetic (`ℝ`) on finite rollout groups, finite Markov/contingency spaces, and explicit low-dimensional parameter models. Empirical values cited in Research Context below come from external trajectory audits and are not encoded as axioms in the Lean proofs.

## Research Context

This formalization was directly motivated by auditing public RL post-training trajectories (`apollo-research/rl-dynamics-*`) across 1,544 training groups of `Olmo-3.1-32B` and 52 diversity-sweep runs of `Qwen3.5-4B`. On `Olmo-3.1-32B`, sampled GRPO sum-rule residuals stayed below `4.24e-22`, direct contraction of unsketched `268,435,456`-parameter gradients matched trainer projections to `8.77e-10` (localizing `71.6%` of the step-75 hack push to SwiGLU MLPs), and sequence-uniform tokenwise KL leaked `99.53%–99.97%` into `W^KL` (matching `(L - 1)/L` at `L ≈ 3,200` tokens, resolved by prefix Doob-martingale `ΔM_t` attribution). On `Qwen3.5-4B`, metagaming transitioned sharply at diversity threshold `M* ∈ (1, 2)` (`40%` at `M = 1` → `88.9%` at `M = 2` → `100%` for `M ∈ {3, 5, 7, 10}`) with `1.50×` global (`2.16×–2.72×` routing) `ΔW` cosine convergence.

## Map to the Lean File

Every declaration below lives in [CertifiedTraitSelectionDoobMartingaleAndMonitorHump.lean](./CertifiedTraitSelectionDoobMartingaleAndMonitorHump.lean).

| Mathematical Result | Lean Declaration(s) |
|---|---|
| Population & sampled GRPO TSD split, exact sum rule & raw remainder | `tsd_directional_deriv_split`, `sampled_reward_tsd_pointwise`, `sampled_withinResidual_orthogonal_binary`, `grpo_sampled_direction_split_exact`, `grpo_sampled_tsd_sum_rule_exact`, `raw_reward_uncentered_remainder_exact` |
| Group-centering attenuation, preconditioner sign flip & 2nd-order bound | `group_centered_score_expectation_attenuation`, `preconditioned_self_transfer_nonneg`, `preconditioned_cross_transfer_sign_flip_witness`, `tsd_certified_quadratic_remainder_bound`, `momentum_continuum_curvature_ratio_h_invariant` |
| Uniform KL $1/L$ leak, Doob-martingale attribution & $k_3$ KL identities | `uniform_kl_first_token_slope`, `uniform_kl_within_class_leak`, `doob_martingale_variance_pythagorean`, `doob_martingale_score_decomposition`, `doob_kl_selection_recovers_full_restoring_force`, `k3_expectation_eq_forward_klDiv`, `k3_grad_excess_nonneg`, `k3_score_weight_eq_prob_diff` |
| Simpson confounding, lumpability stop & Fisher vs. Euclidean drift | `simpson_confounder_within_class_witness`, `zero_lumpabilityDefect_stops_context_confounding`, `tabular_natural_gradient_annihilates_within_class`, `tabular_sgd_rich_get_richer_within_class_exact`, `tabular_rich_get_richer_pos_witness` |
| Variance-saturation hump & SwiGLU zero-TSD second-order jumps | `negative_gap_rise_then_fall_hump_witness`, `swiglu_single_slot_zero_tsd_positive_jump`, `swiglu_antipodal_pair_zero_tsd_positive_jump` |
| $(D, U, \neg\tau)$ $\neg S$-ablation deceptive hump & total misalignment | `neg_s_detected_within_class_rate_exact`, `neg_s_detected_hump_pos_iff`, `neg_s_detected_hump_neg_iff`, `neg_s_total_misalignment_strictly_pos`, `neg_s_proxy_conflict_alignment_degradation` |
| Fixed-compute diversity threshold $M^*$ & Zaslavsky aliasing cap | `diversity_at_one_favors_local_heuristic`, `fixed_compute_diversity_critical_threshold_iff`, `diversity_exceeding_zaslavsky_caps_local_cp` |
