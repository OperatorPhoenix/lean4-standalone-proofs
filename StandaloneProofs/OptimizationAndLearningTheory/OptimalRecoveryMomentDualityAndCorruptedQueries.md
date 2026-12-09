# Optimal Recovery, Finite Moment-Matching Duality, and Corrupted-Query Complexity

## Problem & Main Results

How accurately can a functional or vector be recovered from noisy or partially corrupted measurements, when can adaptive queries outperform fixed nonadaptive queries, and how many queries are required when an adversary can corrupt up to $k$ coordinate reports or binary answers?

1. **Micchelli–Rivlin optimal recovery and noisy finite moment-matching duality.** On any centrally symmetric convex signal class $K$, the worst-case scalar recovery radius under bounded measurement noise equals the zero-data fiber radius (`achievable_iff_zero_data`, `zero_radius_isLeast`, `compact_zero_radius_attained`), and adaptive measurement schedules cannot beat the fixed zero-transcript schedule (`bounded_adaptive_zero_path`). On finite probability spaces and sensor-table subspaces, uniform approximation error equals half the maximum discrepancy between indistinguishable laws (`attained_moment_matching_duality`, `minimax_expectation_decoder`, `matched_sensor_tables_iff`); under coordinatewise tolerances $\varepsilon_j$, affine estimators attain exact minimax risk over all nonlinear decoders (`attained_indistinguishable_noisy_laws`, `simplex_noisy_affine_minimax`).

2. **Noisy linear readout recovery, Helly variance, multiclass separation, and marginal-window ambiguity.** Hahn–Banach dual budgets $\Vert q - g \circ A\Vert + \Vert g\Vert \le r$ characterize worst-case linear recovery and sign decoding (`ambiguity_iff_dual_budget`, `decoder_iff_dual_budget`, `sign_decoder_iff_strict_dual`), Helly/Jung enclosing balls reduce simultaneous vector recovery to mixtures of at most $\dim(V) + 1$ targets (`decoder_iff_variance`, `decoder_iff_small_variances`), and pairwise dual contrasts characterize noisy multiclass separation (`decoder_iff_distances`, `decoder_iff_pairwise_dual`). On marginal observation windows, payoff identifiability holds if and only if higher-order Möbius–Harsanyi dividends vanish (`marginal_null_iff_moment_null`, `payoff_identifiability`, `sharp_payoff_ambiguity`).

3. **Ulam–Rényi corrupted binary search and exact 5-class threshold.** Under up to $k$ arbitrary binary lies, transcript balls bound adaptive decision capacity (`transcript_ball_card`, `adaptive_packing`, `adaptive_list_capacity`). For 5 hypotheses with 1 lie, first-answer parity forces at least 6 adaptive binary rounds (`first_answer_parity_obstruction`, `five_rounds_insufficient`, `six_rounds_suffice`, `five_class_minimum`), strictly beating the naive Berlekamp sphere-packing bound $5(1 + 5) = 30 \le 2^5 = 32$.

4. **Corrupted coordinate-sum queries, conditional rechecks, and sparse adversarial readouts.** Recovering a sum of $m$ coordinates against $k$ arbitrary outlier corruptions takes exactly $(2k + 1)m$ nonadaptive queries versus $(k + 1)m + k$ adaptive queries (`fixed_iff_repetitions`, `causal_query_lower`, `causal_query_upper`), and rechecking the largest disagreement achieves the exact ordinary-noise floor $\sum e_i$ in $2m + 1$ queries (`largest_disagreement_recheck`, `sharp_query_lower`). Against $k$ arbitrary readout outliers, recovery is equivalent to $2k$-erasure recovery while every uniformly bounded linear decoder collapses to $0$ (`decoder_iff_erasure`, `bounded_linear_decoder_eq_zero`), paired with backward-induction sequential mechanism audits (`achievable_iff_backward`, `paired_power_budget`).

## How the Proof Works

In Section 2, central symmetry ($-K = K$) and convexity imply that if $x, y \in K$ produce identical noisy observations within tolerance $\varepsilon$, then $z = \frac{1}{2}(x - y) \in K$ produces observation within $\varepsilon$ of $0$, showing the diameter of any observation fiber is bounded by twice the zero-observation fiber radius (`achievable_iff_zero_data`). In Section 3, finite Hahn–Banach separation (`feasible_iff_all_payoffs`) dualizes uniform approximation over the simplex directly into a pair of indistinguishable distributions matching all moments up to $\varepsilon_j$.

In Section 6, `first_answer_parity_obstruction` counts the binary partition after round 1: splitting 5 hypotheses into two subsets forces at least one side to have size $\ge 3$. To survive 1 lie in the remaining 4 rounds, the larger side needs $3(1 + 4) = 15$ transcript slots while the smaller side (which already spent its 1 lie budget) needs $2 \cdot 1 = 2$ slots—totaling $17 > 2^4 = 16$ slots, proving 5 rounds cannot suffice!

**Concrete boundary witnesses:**
- **Nonconvex corners break zero-fiber recovery (`corners_not_convex`, `corners_zero_fiber`, `corners_global_radius`):** Without convexity, the zero-observation fiber can be strictly smaller than the worst-case recovery radius across the full class.
- **Exact adaptive vs. nonadaptive coordinate-sum gap (`fixed_iff_three`, `causal_query_lower_one`, `causal_query_upper_one`):** With $k = 1$ outlier across $m$ coordinates, nonadaptive querying needs $3m$ queries (majority vote of 3 per coordinate), whereas adaptive querying queries each coordinate twice ($2m$) and spends at most $1$ extra recheck on the sole disagreeing coordinate ($2m + 1$ total).

## Prior Art & Exact Scope

**Attribution.** Optimal recovery and linear-method optimality originate with Bakhvalov (1971), Micchelli, Rivlin & Winograd (*Numer. Math.* 1976), Micchelli & Rivlin (1977), Traub & Woźniakowski (1980), Ettehad & Foucart (*SIAM/ASA JUQ* 2021), and Foucart (2022). Moment-matching minimax duality follows Wu & Yang (*Ann. Statist.* 2019, 2020). Corrupted binary search is due to Rényi (1961), Ulam (1976), Berlekamp (1968), and Pelc (*Theor. Comput. Sci.* 2002); minimax classification separation relates to Takeda, Mitsugi & Kanamori (*ICML* 2012 / *Neural Comput.* 2013).

**Exact scope.** Optimal recovery (`achievable_iff_zero_data`, `bounded_adaptive_zero_path`) requires convexity and central symmetry of $K$ (as witnessed by `corners_not_convex`). Moment-matching duality, marginal-window identifiability, Ulam–Rényi capacity, and sequential audits apply to finite discrete index spaces (`[Fintype ...]`). Corrupted-query bounds assume deterministic worst-case adversaries corrupting at most $k$ responses rather than stochastic i.i.d. error channels.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to unify Micchelli–Rivlin optimal recovery on centrally symmetric convex signal classes, finite moment-matching minimax duality with noisy observations, and Ulam–Rényi adaptive vs. nonadaptive query complexity when up to $k$ coordinate reports or binary replies may be arbitrarily corrupted.

## Map to the Lean File

All results are mechanized in [OptimalRecoveryMomentDualityAndCorruptedQueries.lean](./OptimalRecoveryMomentDualityAndCorruptedQueries.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Micchelli–Rivlin zero-fiber recovery, adaptivity & nonconvex witness | `achievable_iff_zero_data`, `zero_radius_isLeast`, `bounded_adaptive_zero_path`, `box_weight_sum_radius`, `corners_not_convex`, `corners_global_radius` |
| Exact & noisy finite moment-matching minimax duality | `attained_moment_matching_duality`, `minimax_expectation_decoder`, `matched_sensor_tables_iff`, `attained_indistinguishable_noisy_laws`, `simplex_noisy_affine_minimax` |
| Linear dual budgets, Helly variance & multiclass separation | `ambiguity_iff_dual_budget`, `decoder_iff_dual_budget`, `decoder_iff_variance`, `decoder_iff_small_variances`, `decoder_iff_distances`, `decoder_iff_pairwise_dual` |
| Marginal-window Möbius–Harsanyi payoff identifiability | `marginal_null_iff_moment_null`, `payoff_identifiability`, `proper_marginal_payoff_gap`, `sharp_payoff_ambiguity` |
| Ulam–Rényi capacity & exact 5-class 6-round parity obstruction | `transcript_ball_card`, `adaptive_packing`, `first_answer_parity_obstruction`, `five_rounds_insufficient`, `six_rounds_suffice`, `five_class_minimum` |
| Corrupted coordinate-sum complexity & conditional recheck floors | `fixed_iff_repetitions`, `causal_query_lower`, `causal_query_upper`, `largest_disagreement_recheck`, `sharp_query_lower`, `rechecked_radius`, `full_oracle_floor` |
| Sparse adversarial readout $2k$-erasure & sequential mechanism audits | `decoder_iff_erasure`, `bounded_linear_decoder_eq_zero`, `achievable_iff_backward`, `paired_power_budget` |
