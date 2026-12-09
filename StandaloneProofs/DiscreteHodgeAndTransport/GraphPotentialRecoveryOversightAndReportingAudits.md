# Graph-Potential Optimal Recovery, Matched Oversight Cycle Audits, and Bayesian/Gibbs Reporting Audits

## Problem & Main Results

Auditing whether an AI model's reporting shifts reflect a genuine persona-dependent mechanism or an additive task-plus-cue baseline reduces to difference-constraint potentials on directed graphs, combined with KL-corrected action-class odds and minimax reporting duality. This module unifies five exact recovery and audit frameworks:

1. **Fault-Tolerant Graph-Potential Recovery and Coherent Complete-Table Contrasts.**
   - Recovering a vertex potential contrast $p(b) - p(a)$ from relative measurements under an unknown fault set $F$ has exact minimax error governed by surviving walk budgets (`path_budget_iff`, `decoder_iff_surviving_walks`).
   - On a complete $n$-vertex comparison table with entrywise noise $\varepsilon$, column means recover all pairwise contrasts simultaneously at the sharp minimax radius
     $$r_{\mathrm{minimax}} = \frac{2(n - 1)}{n} \varepsilon$$
     (`columnMean_all_pairs`, `coherent_decoder_iff`), paired with a sharp $n$-world witness requiring all $n$ fault worlds (`sharp_world_count`).

2. **Mixed-Comparison Short Cycles and Boxed Top-$k$ Router Margins.**
   - Allowing per-edge world switching, simultaneous one-sided contrast error is characterized by directed cycles of length $\le n$ (`common_estimate_iff_short_cycles`) and Helly-reduces to subfamilies of size $\le n$ (`common_estimate_iff_small_subfamilies`).
   - Boxed difference-constraint margins are characterized by cycles of length $\le n$ and open paths of length $< n$ (`boxed_margin_iff_bounded_walks`), lifting to Euclidean-ball certified Top-$k$ batch router margins (`robust_batch_margin_iff_bounded_walks`), small-subbatch Helly reduction (`boxed_feasible_iff_small_subbatches`), and sharp cyclic tightness (`top_one_subbatch_bound_sharp`).

3. **Matched and Held-Out Oversight Cycle/Path Audits.**
   - Fitting an additive task-plus-cue model under heterogeneous per-pair error intervals holds if and only if every short directed cycle has nonnegative interval cost (`fits_iff_short_cycles`, `additive_iff_fits`), with sharp matched radius (`sharp_matched_radius`), forced paired causal removal effects (`paired_effect_forced`), and exact Pre-Norm normalized readout removal decompositions (`native_paired_cycle_test`).
   - All attainable held-out margins across unobserved pairs are bounded sharply by shortest directed paths of length $< n$ (`held_out_iff_short_paths`, `attainable_interval_of_shortest`), whereas disconnected components leave held-out margins completely unconstrained (`disconnected_all_margins`).

4. **Matched Action-Class Odds and Tied-Vocabulary Permutation Controls.**
   - Aggregating token probabilities into action classes obeys an exact variational log-odds treatment identity (`native_event_odds`, `paired_class_odds`, `native_class_covector`), exact interval propagation across independent logit boxes (`action_box_exact`, `matched_class_box_iff`), and complete invariance under arbitrary probability redistribution within each class (`redistribution_invariant`, `arbitrary_token_motion_same_odds`).
   - Under tied-vocabulary permutations fixing orbit-closed classes, both single-step readouts and finite-horizon autoregressive trajectory events remain identically invariant (`class_invariance_iff`, `relabel_trajectory`, `native_response_event`).

5. **Adaptive, Bayesian, and Least-Favorable Gibbs Reporting Audits.**
   - By affine Farkas duality, forcing an adaptive continuation report across an unknown linear utility set is equivalent to a single mixed-plan dual certificate (`forced_iff_mixture`, `forced_report_over_rivals`).
   - Bilinear prior-weighted utility lifting linearizes joint Bayesian reporting fits (`weighted_utility_iff`, `joint_fit_iff`) with gap-free attainment across compact convex feasible sets (`attained_interval`), while Sion's minimax theorem yields a single fixed least-favorable Gibbs continuation policy (`least_favorable_gibbs`, `uniform_threshold_iff`).

## How the Proof Works

All graph-potential, boxed-router, and matched-oversight characterizations reduce to Bellman–Ford negative-cycle duality: an inequality system $p(v) - p(u) \le w(u, v)$ admits a solution if and only if no simple directed cycle of length $\le n$ has strictly negative total weight. To bound a held-out difference $p(b) - p(a)$, adding the constraint $p(b) - p(a) \ge M$ corresponds to adding the reverse edge $b \to a$ of weight $-M$; feasibility holds if and only if $-M$ plus the shortest path from $a$ to $b$ (of length $< n$) is nonnegative, pinning the exact attainable interval to shortest paths (`held_out_iff_short_paths`).

For soft reporting audits, the regularized payoff $\mathbb{E}_\pi[u] - \beta^{-1} D_{\mathrm{KL}}(\pi \| q)$ is concave and continuous in the policy $\pi$ and affine in the unknown utility $u \in U$. Since both the simplex and $U$ are compact and convex, Sion's minimax theorem exchanges $\max_\pi \min_{u \in U}$ and $\min_{u \in U} \max_\pi$, certifying a single least-favorable Gibbs policy $\pi^* \propto q e^{\beta u^*}$ (`least_favorable_gibbs`).

**Worked audit witness.**
- *Complete-table minimax radius (`coherent_decoder_iff`, `sharp_world_count`):* on $n$ items with $\lvert m_{ij} - (p_j - p_i) \rvert \le \varepsilon$, averaging column differences $\hat{p}_j - \hat{p}_i = \frac{1}{n}\sum_k (m_{kj} - m_{ki})$ incurs error at most $\frac{2(n-1)}{n}\varepsilon$ (the $k = i$ and $k = j$ terms share $m_{ij}$), and an explicit pair of potentials separated by $\frac{4(n-1)}{n}\varepsilon$ proves no decoder can beat this radius.

## Prior Art & Exact Scope

- **Difference constraints, HodgeRank, and reporting duality:** L. R. Ford Jr. (1956); R. Bellman (1958); R. E. Shostak (*J. ACM* 28(4), 1981); R. Dechter, I. Meiri & J. Pearl (*Artif. Intell.* 49, 1991); X. Jiang, L.-H. Lim, Y. Yao & Y. Ye (*Math. Program.* 127(1), 2011); M. Sion (*Pacific J. Math.* 8(1), 1958); E. Kamenica & M. Gentzkow (*AER* 101(6), 2011); A. Mallen et al. (arXiv:2312.01037, 2023).
- **Provenance:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Exact scope:** All results are pure real-valued theorems (`ℝ`); empirical benchmark inputs are external. `joint_fit_iff` and `attained_interval` assume strictly positive evidence denominators, and `least_favorable_gibbs` requires a compact convex utility set $U$, strictly positive reference $q > 0$, and finite $\beta > 0$.

## Research Context

Directly validated on `EleutherAI/pythia-410m-capitals` (Quirky Capitals, rank-8 PEFT adapter on 24-block 410M Pythia, `FP16` base / `BF16` adapter, `434`-term exact Yes-vs-No logit-margin attribution across 8 pre-registered geographic prompts toggling Alice/capital vs. Bob/most-populous reporting personas). The short-cycle matched oversight tests, graph-potential walk-recovery bounds, and Bayesian/Gibbs reporting audits certify when observed reporting shifts force a genuine persona-dependent mechanism rather than an additive prompt/cue baseline.

## Map to the Lean File

All declarations live in [GraphPotentialRecoveryOversightAndReportingAudits.lean](./GraphPotentialRecoveryOversightAndReportingAudits.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Fault-tolerant surviving-walk recovery & sharp $2(n-1)\varepsilon/n$ table radius | `path_budget_iff`, `decoder_iff_surviving_walks`, `columnMean_all_pairs`, `coherent_decoder_iff`, `sharp_world_count` |
| Per-edge world-switching short cycles & boxed ball-certified router margins | `common_estimate_iff_short_cycles`, `common_estimate_iff_small_subfamilies`, `boxed_margin_iff_bounded_walks`, `robust_batch_margin_iff_bounded_walks`, `boxed_feasible_iff_small_subbatches`, `top_one_subbatch_bound_sharp` |
| Matched oversight short-cycle test, Pre-Norm removal & held-out paths | `fits_iff_short_cycles`, `sharp_matched_radius`, `additive_iff_fits`, `paired_effect_forced`, `native_paired_cycle_test`, `held_out_iff_short_paths`, `attainable_interval_of_shortest`, `disconnected_all_margins` |
| Action-class variational odds, logit boxes & tied-vocabulary relabeling | `native_event_odds`, `paired_class_odds`, `action_box_exact`, `matched_class_box_iff`, `redistribution_invariant`, `arbitrary_token_motion_same_odds`, `class_invariance_iff`, `relabel_trajectory`, `native_response_event` |
| Adaptive Farkas certificates, Bayesian lifting & Sion Gibbs minimax | `forced_iff_mixture`, `forced_report_over_rivals`, `weighted_utility_iff`, `joint_fit_iff`, `attained_interval`, `least_favorable_gibbs`, `uniform_threshold_iff` |
