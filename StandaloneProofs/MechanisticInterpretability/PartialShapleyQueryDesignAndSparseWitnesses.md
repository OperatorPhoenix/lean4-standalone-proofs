# Partial-Observation Shapley Query Design, Closure Budgets, Marked Order Filters, and Sparse Witnesses

## Problem & Main Results

Evaluating exact Shapley values over $n$ features requires $2^n$ coalition evaluations, so interpretability audits routinely observe only a partial subset of coalitions under bounded noise or monotonicity constraints. This module determines the exact minimum coalition rosters, adaptive-vs-nonadaptive minimax query optimality, closed-form bounds over intersection-closed intervention families, marked order-filter envelopes for monotone games, and Carathéodory sparsity of extremal Shapley completions:

1. **Exact $2^{n-1}$ Pivotal Coalition Roster for Pairwise Shapley Gaps.**
   - Under Boolean Möbius–Harsanyi inversion (`mobius_harsanyi_inversion`, `shapley_contrast_expansion`), each coalition $S$ separating players $i$ and $j$ carries an exact factorial gap weight (`point_game_ranking_weight`, `gapWeight_formula`).
   - Under any positive $\ell^1$ Harsanyi-mass budget, omitting even a single pivotal coalition leaves the sign of the pairwise Shapley gap strictly ambiguous (`missed_pivotal_row_ambiguity`). Thus the exact $2^{n-1}$ pivotal roster is both necessary and sufficient for sign identification (`positive_budget_exact_ranking_roster`, `pairwise_roster_count`), even against deterministic adaptive query protocols (`adaptive_sign_transcript_must_query`).

2. **Adaptive vs. Nonadaptive Query Optimality on Bounded Payoff Boxes.**
   - When unobserved coalition values lie in known intervals (`inBox`), the midpoint estimator attains the exact conditional minimax error across the full conditional score image (`conditional_error_bound`, `conditional_score_image`).
   - Any deterministic adaptive $q$-query protocol incurs at least the worst-case center-transcript error (`adaptive_center_radius`), which is matched identically by a fixed nonadaptive $q$-query roster sorting coalitions by weight-times-halfwidth (`optimal_budget_roster`, `threshold_roster_optimal`, `top_pairwise_roster_matches_adaptive`).

3. **Intersection-Closed Intervention Families and Monotone Marked Order Filters.**
   - When observed coalitions form an intersection-closed family, exact coalition observations determine closure-class Harsanyi dividend totals (`closure_fiber_mass_iff`), yielding a closed-form Shapley contrast maximum under a shared $\ell^1$ dividend budget (`shared_budget_support`, `closure_shapley_max`).
   - For partially observed monotone games, horizontal slab decomposition reduces linear score maximization to binary marked upper sets (`exists_optimal_slab_filter`, `binary_order_filter_rounding`), extending via threshold Minkowski splitting (`marked_order_splitting`) to multi-level non-nested filter games (`exists_optimal_filter_game`).

4. **Carathéodory-Sparse Extremal Shapley Witnesses.**
   - Support-preserving Carathéodory compression (`sparse_moments`) reduces arbitrary feasible mixtures to $n + 1$ support points (`sparse_optimal_mixtures`), proving that worst-case Shapley completions over $n$ linear observations are attained by $(n + 1)$-sparse Harsanyi-dividend witnesses under exact observations (`sparse_exact_shapley_extremizer`) and $(n + 2)$-sparse joint dividend-and-error witnesses under correlated noise (`sparse_signed_polyhedral_extremizer`, `sparse_correlated_shapley_extremizer`).

## How the Proof Works

Writing the pairwise Shapley contrast $\phi_i(f) - \phi_j(f) = \sum_S w_{ij}(S) f(S)$ exposes the exact support of coalitions with $w_{ij}(S) \neq 0$: every coalition containing exactly one of $\{i, j\}$ has nonzero weight, giving $2 \cdot 2^{n-2} = 2^{n-1}$ pivotal coalitions. Adding a single-coalition spike $\pm \delta \cdot \mathbf{1}_S$ on any unqueried pivotal coalition $S$ leaves all queried observations untouched while reversing the sign of $\phi_i - \phi_j$ (`missed_pivotal_row_ambiguity`).

For adaptive box queries, an adversary answers every query with the box midpoint `middle`; along this center transcript, the remaining unqueried coordinates vary freely across their full intervals, so the worst-case radius equals the sum of unqueried $\lvert w(S) \rvert \cdot r(S)$ terms:
$$R_{\mathrm{adaptive}}(q) \ge \min_{\lvert Q \rvert \le q} \sum_{S \notin Q} \lvert w(S) \rvert \, r(S).$$
Selecting the top-$q$ coalitions by $\lvert w(S) \rvert r(S)$ nonadaptively attains this exact lower bound. For monotone games, integrating the horizontal layer indicator $\mathbf{1}\{f(x) \ge t\}$ over $t$ writes any monotone game as a positive combination of upper-set indicator games, so linear functionals peak at marked order filters; Carathéodory's theorem in $\mathbb{R}^{n+1}$ compresses the extreme-point decomposition to $n + 1$ exact or $n + 2$ noisy atoms.

**Worked ambiguity witnesses.**
- *One missed pivotal coalition (`missed_pivotal_row_ambiguity`):* even if $2^{n-1} - 1$ pivotal coalitions are known exactly and all unqueried Harsanyi dividends share a tiny $\ell^1$ budget $\varepsilon > 0$, shifting the single missing coalition $S^*$ by $\pm \varepsilon / 2^{n-1}$ flips the sign of $\phi_i(f) - \phi_j(f)$ whenever the base gap is near zero.
- *Nonadaptive threshold sorting (`top_pairwise_roster_matches_adaptive`):* sorting all $2^{n-1}$ pivotal coalitions by $\lvert w_{ij}(S)\rvert \, r(S)$ and querying the top $q$ upfront achieves the exact same minimax error radius as any deterministic adaptive $q$-query algorithm.

## Prior Art & Exact Scope

- **Cooperative games, Möbius inversion, and Carathéodory sparsity:** L. S. Shapley (*Ann. Math. Stud.* 28, 1953); J. C. Harsanyi (*Int. Econ. Rev.* 4(2), 1963); C. Carathéodory (*Math. Ann.* 64, 1907); M. Grabisch & M. Roubens (*Int. J. Game Theory* 28, 1999); M. Sundararajan & A. Najmi (ICML 2020).
- **Provenance:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Exact scope:** Applies to finite player sets `ι`, finite preorders `P`, and finite observation rosters `Fin n` over exact real arithmetic (`ℝ`). Adaptive lower bounds apply to deterministic query transcripts (not randomized Monte Carlo estimators with failure probability $\delta > 0$), and Carathéodory sparsity proves existence of $(n+1)$/$(n+2)$-sparse extremizers without claiming unique attainment or polynomial-time recovery.

## Research Context

Pure theoretical and structural formalization (no empirical model run); developed to determine the exact minimal coalition query rosters required to certify pairwise Shapley rankings under bounded observation intervals, intersection-closed intervention families, monotone game envelopes, and Carathéodory-sparse extreme-point witnesses.

## Map to the Lean File

All declarations live in [PartialShapleyQueryDesignAndSparseWitnesses.lean](./PartialShapleyQueryDesignAndSparseWitnesses.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Möbius–Harsanyi inversion, Shapley symmetry & polyhedral error duality | `mobius_harsanyi_inversion`, `mobius_harsanyi_unique`, `shapley_linear`, `shapley_symmetry_perm`, `shapley_contrast_expansion`, `affine_farkas`, `signed_polyhedral_error_dual` |
| Exact $2^{n-1}$ pivotal ranking roster & adaptive sign lower bound | `point_game_ranking_weight`, `missed_pivotal_row_ambiguity`, `positive_budget_exact_ranking_roster`, `pairwise_roster_count`, `slack_completion_identifiability`, `adaptive_sign_transcript_must_query` |
| Box conditional image & nonadaptive optimality matching adaptive queries | `conditional_error_bound`, `conditional_score_image`, `adaptive_center_radius`, `optimal_budget_roster`, `threshold_roster_optimal`, `shapley_gap_eq_score`, `gapWeight_formula`, `top_pairwise_roster_matches_adaptive` |
| Intersection-closed intervention families & closed-form Shapley max | `closure_fiber_mass_iff`, `shared_budget_support`, `closure_shapley_max` |
| Monotone game slab rounding, Minkowski splitting & filter-game optimality | `exists_optimal_slab_filter`, `binary_order_filter_rounding`, `marked_order_splitting`, `exists_optimal_filter_game` |
| Carathéodory $(n+1)$ exact & $(n+2)$ noisy sparse Shapley extremizers | `sparse_moments`, `sparse_optimal_mixtures`, `sparse_signed_polyhedral_extremizer`, `sparse_correlated_shapley_extremizer`, `sparse_exact_shapley_extremizer` |
