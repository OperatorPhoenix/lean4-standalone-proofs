# Multi-Chart Čech Tube Descent, Topological Program Algebra, and Metric Holonomy

## Problem & Main Results

Certifying a nonlinear neural network or discrete transition system globally from local charts and finite quotients requires gluing local affine tubes across overlaps, knowing when a finite sequence of operations can reach a target state, lifting finite quotient impossibility proofs to continuous substrates, and bounding drift around closed loops.

1. **Stratified multi-chart Čech tube descent and folding-crease converse.** On a cover of local directional affine-tube charts `LocalDirectionalChart` with per-chart defects $\delta_i$, the overlap frame-transition defect obeys $\|g_{ij}(x)\| \le \delta_i + \delta_j$ (`overlap_frame_defect_bound`), triple overlaps satisfy exact 2-cocycle closure $g_{ij} + g_{jk} + g_{ki} = 0$ (`triple_overlap_cocycle_zero`), and local strict-winner or DPO margin certificates glue across overlap-connected covers to force a global winner (`multi_chart_cech_tube_descent_winner`, `connected_cover_overlap_consistency_forces_global_winner`, `multi_chart_cech_tube_descent_dpo`). Subdividing a geodesic chart into $N$ sub-charts tightens quadratic curvature error by $N^2$ (`geodesic_chart_partition_curvature_tightening`), while opposite-signed endpoints force an intermediate-value folding crease (`folding_crease_h1_obstruction_converse`).

2. **Compositional topological program algebra and reachability–invariant duality.** State-space operations `TopoOp S := S → S` form a monoid preserving invariants (`preserves_id_and_seq`, `fixedWeight_program_preserves_weights`); disjoint-support masked edits commute identically (`disjoint_mask_ops_commute`) and compress to parallel depth 1 (`disjoint_mask_parallel_depth_one`), whereas coupled-support ops fail commutation (`coupled_support_ops_fail_commutation_witness`). Reachability satisfies exact duality: a target is unreachable if and only if an invariant separates initial and target states (`reachability_dual_invariant_iff`). On finite state spaces, BFS reachability stabilizes in at most $|S|$ steps, bounding shortest programs strictly below $|S|$ (`shortest_program_length_lt_card`, `constructive_synthesis_or_dual_invariant`).

3. **Quotient-lifted soundness and fiber-leakage obstruction.** Under an indexed semiconjugacy `OpListSemiconj`, finite quotient replay commutes exactly with concrete execution (`quotient_lifted_program_replay_exact`), so any finite quotient dual invariant proves impossibility on an arbitrary infinite or continuous concrete substrate (`quotient_dual_invariant_lifts_to_concrete_impossibility`, `quotient_lifted_dichotomy`). Conversely, fiber leakage—two concrete states sharing a quotient image that land in distinct quotient images under one op—blocks any semiconjugate quotient (`coarse_quotient_fiber_leakage_blocks_semiconjugacy`).

4. **Stabilized future-behavior quotients ($E_n \to E_\infty$) and metric holonomy.** For a deterministic system, if finite-horizon equivalence stabilizes in one step ($E_n = E_{n+1}$), it immediately collapses the entire infinite-horizon tower $E_n = E_\infty$ and yields a forward bisimulation congruence (`finite_horizon_stabilization_implies_inf_and_bisimulation`). Around a loop with $\rho$-contractive monodromy $L$ ($\rho < 1$), iterated holonomy decays geometrically with uniform drift cap $\operatorname{dist}(L s, s) / (1 - \rho)$ (`contractive_loop_holonomy_geometric_decay`), whereas isometric shift holonomy drifts linearly without bound (`isometric_holonomy_unbounded_drift_witness`).

## How the Proof Works

In Part I, overlap consistency uses the fact that two charts certifying strict winners $y_i, y_j$ on an overlapping ball must agree at every point of $U_i \cap U_j$ (strict winners are unique); induction along overlap paths propagates the unique winner across any connected cover component. In Part III, `reachability_dual_invariant_iff` takes the reachable set itself as the canonical minimal separating invariant when the target is unreachable; on finite `S`, the monotone chain $R_0 \subseteq R_1 \subseteq \dots$ must hit $R_k = R_{k+1}$ within $|S|$ steps by cardinality, and removing any repeated state from a witness trace yields a loop-free program of length $< |S|$.

In Part V, one-step stabilization $E_n = E_{n+1}$ proves $E_k = E_n$ for all $k \ge n$ by induction on $k$, because $(n+1)$-step equivalence of $(x, y)$ is equivalent to same observation plus $n$-step equivalence of $(\operatorname{step} x, \operatorname{step} y)$. Contractive holonomy telescopes $\operatorname{dist}(L^k s, s) \le \sum_{j=0}^{k-1} \rho^j \operatorname{dist}(L s, s) \le \operatorname{dist}(L s, s)/(1 - \rho)$.

**Concrete worked witnesses:**
- **Routing vs. surgery controllability separation (`routing_vs_surgery_controllability_separation`, `calcified_mode_unreachable_escape`):** An absorbing ("calcified") mode invariant blocks all fixed-basin routing operations from escaping, whereas adding a surgery operation breaks the invariant and reaches the target in one step.
- **Pre-stabilization refinement and isometric holonomy drift (`strict_refinement_before_stabilization_witness`, `isometric_holonomy_unbounded_drift_witness`):** A 3-state system (`Fin 3`) strictly refines between horizon 0 and horizon 1 before stabilizing; on $\mathbb{R}$, the isometric shift $L(x) = x + 1$ accumulates exact drift $\operatorname{dist}(L^k 0, 0) = k$, separating $\rho = 1$ from $\rho < 1$.

## Prior Art & Exact Scope

**Attribution.** Čech overlap cocycles and descent follow Grothendieck (*Sém. Bourbaki* Exp. 190, 1959–1960), Vistoli (2005), and Leray (1945). Monotone lattice fixpoints, inductive invariants, finite-state reachability, and coalgebraic behavioral quotients follow Tarski (*Pacific J. Math.* 1955), Moore (1956), Clarke, Grumberg & Peled (*Model Checking*, 1999), and Rutten (*Theor. Comput. Sci.* 2000). Contractive loop holonomy rests on Banach's contraction principle (*Fund. Math.* 1922).

**Exact scope.** Part I assumes caller-supplied sound local affine-tube charts; it does not construct neural Taylor bounds automatically. Parts II–IV cover deterministic operations `S → S` and exact semiconjugate quotients `q : X → Q` (not stochastic transitions or approximate bisimulations). Part V treats deterministic systems and pseudo-metric monodromy maps, not Riemannian holonomy groups.

## Research Context

Motivated by gluing multi-chart local linearized tubes across nonlinear Transformer regions (`SmolLM2-135M` and `Qwen2.5-0.5B` multi-chart micro-atlases) while certifying overlap cocycle vanishing, geodesic curvature tightening, constructive shortest-program synthesis with dual invariants, and semiconjugacy quotient-lifting soundness.

## Map to the Lean File

All results are mechanized in [MultiChartTubeDescentAndTopologicalProgramAlgebra.lean](./MultiChartTubeDescentAndTopologicalProgramAlgebra.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Multi-chart Čech overlap defects, cocycle & winner/DPO gluing | `overlap_frame_defect_bound`, `triple_overlap_cocycle_zero`, `full_vocab_quotient_pullback_strictWinner`, `multi_chart_cech_tube_descent_winner`, `connected_cover_overlap_consistency_forces_global_winner`, `multi_chart_cech_tube_descent_dpo` |
| Geodesic $N^2$ curvature tightening & folding-crease $H^1$ converse | `geodesic_chart_partition_curvature_tightening`, `folding_crease_h1_obstruction_converse` |
| Program monoid, disjoint-mask commutation & controllability walls | `topoOp_seq_assoc`, `fixedWeight_program_preserves_weights`, `disjoint_mask_ops_commute`, `coupled_support_ops_fail_commutation_witness`, `calcified_mode_unreachable_escape`, `routing_vs_surgery_controllability_separation` |
| Reachability–invariant duality, shortest program & parallel depth 1 | `reachability_dual_invariant_iff`, `finite_monotone_finset_stabilizes`, `finite_program_reachability_iff_mem_reachSet`, `shortest_program_length_lt_card`, `constructive_synthesis_or_dual_invariant`, `disjoint_mask_parallel_depth_one` |
| Quotient-lifted replay, impossibility lifting & fiber-leakage block | `quotient_lifted_program_replay_exact`, `quotient_dual_invariant_lifts_to_concrete_impossibility`, `quotient_lifted_dichotomy`, `coarse_quotient_fiber_leakage_blocks_semiconjugacy`, `margin_guarded_trace_preserves_argmax` |
| Horizon stabilization ($E_n \to E_\infty$) & contractive vs. isometric holonomy | `finite_horizon_stabilization_implies_inf_and_bisimulation`, `strict_refinement_before_stabilization_witness`, `contractive_loop_holonomy_geometric_decay`, `isometric_holonomy_unbounded_drift_witness`, `approximate_cocycle_triangle_composition` |
