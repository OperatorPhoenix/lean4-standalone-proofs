# Institutional Cellular-Sheaf Belief Gluing, Governance Algebra, and Marginal Repair

## Problem & Main Results

Multi-agent institutions, governance committees, and distributed probability tables all face local-to-global aggregation obstructions: locally consistent pairwise agreements can hide global contradictions, scalar KPI summaries and suppressed channels can fabricate false consensus, and overlapping empirical tables can fail to admit a joint distribution. This file unifies five exact algebraic results:

1. **Institutional cellular-sheaf belief gluing, $k$-KPI blindness, and channel suppression.** Over a linear cellular sheaf $(G; F)$, global belief existence is equivalent in four ways to $H^1(G; F) = 0$, zero Hodge harmonic floor, and zero-limit forced Chebyshev diffusion (`federation_global_belief_iff_H1_zero`). Any $k < \dim H^1(G; F)$ linear scalar KPIs are blind to arbitrarily large harmonic contradictions (`k_scalar_summaries_blind_to_H1`), persisting under any rank-$r$ reform with $k + r < \dim H^1$ (`low_rank_reform_preserves_scalar_blindness`). Suppressing channels can manufacture false consensus (`channel_suppression_creates_false_consensus`), bounded by an exact $H^1$ suppression sandwich (`observedSheaf_H1_suppression_sandwich`, `min_suppression_dim_to_mask_H1`) and multi-cycle amplification (`multi_cycle_suppression_amplification`).

2. **Local-vs.-global viability conflict and sheaf resolvent optimality.** Global sheaf viability $\Phi_F(x)$ is uniquely maximized by the resolvent $x_F^* = (\alpha I + \beta L_F)^{-1}(\alpha x^*)$ (`sheaf_federation_viability_resolvent_opt`), whose gap from local optimality vanishes if and only if $x^* \in H^0(G; F)$. Purely local maximization strictly degrades global federation viability (`sheaf_local_max_strictly_degrades_federation`, `dominant_local_strategy_degrades_federation`).

3. **5-signal 4-way governance algebra and scalarization impossibility.** A sound governance rule over five distinct signals (`assent`, `dissent`, `abstention`, `unheardSilence`, `vacancy`) is constructively sound (`canonicalGovernanceRule_sound`), cannot be collapsed by any non-injective signal map when $2 \le q \le |V| - 1$ (`governance_four_way_non_collapsible`), and admits no weighted or additive real scalarization with order-convex verdict fibers (`governance_no_convex_fiber_weighted_scalarization`, `governance_no_convex_fiber_additive_scalarization`). Typed silence catches suppression that collapsed scalar rules miss (`suppression_caught_by_typed_silence_missed_by_collapse`).

4. **Finite binary exchangeability (finite de Finetti) and clique walls.** Finite exchangeable binary families are characterized by factorial-moment polygons (`factorial_moment_polygon`, `binary_pair_extension`, `pair_extension_facets`), with an explicit witness where every 3-clique and 4-clique extends yet 5-cliques fail (`four_cliques_pass_five_fails`).

5. **Sharp total-variation repair of overlapping marginals.** For two probability tables on $S \times A$ and $S \times B$, the exact minimum total-variation repair restoring marginal agreement splits cleanly across the overlap (`exact_repair_split`, `repair_budget_iff`), extending to group-difference offsets and cyclic-gradient budgets (`pair_repair_iff_difference`, `cyclic_gradient_iff`, `cycle_repair_budget`).

## How the Proof Works

In Sections 1–2, `k_scalar_summaries_blind_to_H1` is a pure linear-algebraic kernel count: $k$ linear functionals on the harmonic space $\ker \delta_0^* \cong H^1(G; F)$ have nontrivial intersection of kernels whenever $k < \dim H^1(G; F)$, and scaling any nonzero kernel element produces arbitrarily large global disagreement with exact $0$ reading on every KPI. For resolvent viability, expanding $\Phi_F(x) = \alpha\|x - x^*\|^2 + \beta\langle x, L_F x\rangle$ completes the square around $(\alpha I + \beta L_F)^{-1}(\alpha x^*)$, proving strict uniqueness because $\alpha I + \beta L_F \succ 0$.

In Section 3, `governance_no_convex_fiber_weighted_scalarization` constructs two profiles on the same verdict fiber whose convex intermediate weight profile must cross into a distinct verdict mandated by quorum or silence axioms, contradicting convexity of fibers on $\mathbb{R}$.

**Concrete worked witnesses:**
- **Locally consistent $n$-node ring (`federation_ring_local_consistent_global_obstructed`):** Every $n$-node ring ($n \ge 3$) carrying nonzero cycle discrepancy $R$ is satisfiable on every individual link, yet forces sharp global disagreement floors $R^2 / n$ ($L^2$) and $|R| / n$ ($L^\infty$).
- **4-cliques pass, 5-cliques fail (`four_cliques_pass_five_fails`):** Exhibits a concrete pair-correlation specification that admits valid exchangeable binary distributions on all subsets of size $3$ and $4$, yet violates the 5-variable occupancy polytope facet inequality.

## Prior Art & Exact Scope

**Attribution.** Axiomatic social-choice impossibility originates with Arrow (*Social Choice and Individual Values*, 1951); marginal-extension obstructions are due to Vorob'ev (*Theory Probab. Appl.* 1962); finite exchangeable binary sequences are characterized by Diaconis & Freedman (*Ann. Probab.* 1980). Discourse-sheaf belief gluing, sheaf $H^1$ disagreement, and sheaf-Laplacian consensus follow Hansen & Ghrist (*J. Appl. Comput. Topol.* 2019; *SIAM J. Appl. Math.* 2021).

**Exact scope.** The sheaf-epistemics results apply to finite-dimensional linear cellular sheaves and static quadratic viability objectives. The 5-signal scalarization impossibility applies to rules with order-convex (interval) verdict fibers on $\mathbb{R}$ obeying quorum/dissent/silence/vacancy axioms (not arbitrary multi-dimensional voting rules). Finite exchangeability and TV marginal repair govern exact finite probability tables over finite alphabets, not infinite-sequence measure-theoretic de Finetti theorems.

## Research Context

Pure theoretical / structural result (no empirical model run); developed as a cross-field application of cellular-sheaf $H^1$ obstructions and discrete marginal-repair duality to multi-agent and institutional epistemology, proving multi-cycle suppression amplification, $k$-scalar KPI blindness, 4-way non-collapsibility of 5-signal governance rules, finite binary de Finetti exchangeability, and exact total-variation repair of inconsistent local probability tables.

## Map to the Lean File

All results are mechanized in [InstitutionalSheafBeliefGluingAndGovernanceAlgebra.lean](./InstitutionalSheafBeliefGluingAndGovernanceAlgebra.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Global belief iff $H^1 = 0$, ring floors & $k$-KPI blindness | `federation_global_belief_iff_H1_zero`, `federation_ring_local_consistent_global_obstructed`, `k_scalar_summaries_blind_to_H1`, `low_rank_reform_preserves_scalar_blindness` |
| Channel suppression sandwich, amplification & shared blind spot | `channel_suppression_creates_false_consensus`, `observedSheaf_H1_suppression_sandwich`, `min_suppression_dim_to_mask_H1`, `multi_cycle_suppression_amplification`, `shared_blind_spot_invariance` |
| Sheaf resolvent optimality & local-vs.-global viability conflict | `sheaf_federation_viability_resolvent_opt`, `sheaf_local_max_strictly_degrades_federation`, `dominant_local_strategy_degrades_federation` |
| 5-signal 4-way governance soundness & scalarization impossibility | `canonicalGovernanceRule_sound`, `governance_four_way_non_collapsible`, `governance_no_convex_fiber_weighted_scalarization`, `governance_no_convex_fiber_additive_scalarization`, `suppression_caught_by_typed_silence_missed_by_collapse` |
| Finite binary de Finetti exchangeability & 4-vs.-5 clique wall | `factorial_moment_polygon`, `binary_pair_extension`, `pair_extension_facets`, `four_cliques_pass_five_fails` |
| Sharp total-variation marginal repair & cyclic-gradient budgets | `exact_repair_split`, `repair_budget_iff`, `pair_repair_iff_difference`, `failure_budget_iff_weights`, `offset_repair_iff_weighted`, `cyclic_gradient_iff`, `cycle_repair_budget` |
