# Interchange-Faithful Causal Abstraction Quotients and Circuit-Localization Faithfulness Algebra

## Problem & Main Results

This file connects exact deterministic causal abstraction (interchange-intervention alignment between a low-level transition system and a high-level causal model) to behavioral quotient universality, Moore finite-horizon bounds, circuit-localization $(CPR, CMD)$ integral algebra, DAG Kirchhoff conservation, Grassmann subspace disentanglement, and attribution-warp blowup:

1. **Exact causal abstractions and terminal universality of the behavioral quotient.**
   For typed deterministic transition systems (`DeterministicSystem`), every exact interchange-faithful causal abstraction (`CausalAbstraction`) induces a sound bisimulation congruence refined by complete future equivalence (`FutureEquivalent`) and commutes with arbitrary multi-step intervention paths. The canonical behavioral quotient (`crystalSystem`) is the unique coarsest causal abstraction, and every surjective future-separated abstraction is canonically isomorphic to it. A surjection admits induced causal dynamics if and only if its kernel is a sound congruence—strictly stronger than merely factoring through the behavioral quotient (witnessed on 3 states by `kernel_le_future_strictly_weaker_than_dynamics`).

2. **Moore horizon inheritance and unfaithfulness disagreement floors.**
   On a finite $N$-state carrier, partition refinement stabilizes by depth $N - 1$ (or $N - 2$ when observations split at depth $0$). Any finite-state causal abstraction forces finite-horizon stabilization even on an infinite-state low-level system. Every unfaithful alignment admits a Moore-bounded distinguishing path, forcing interchange-intervention disagreement $\ge 1/2$ and scalar readout $L^\infty$ / $L^2$ error floors; a $(k + 3)$-state countdown system (`unfaithful_delaySystem_tight_witness`) proves the horizon bound is tight.

3. **Circuit-localization $(CPR, CMD)$ manifold and 3-term live-patching split.**
   For a trapezoid quadrature curve over grid width $W$, whenever faithfulness stays $\le 1$, $CPR + CMD = W$; generally $CMD \ge |CPR - W|$, so no single curve can explain a gap exceeding $CMD$. Unfaithful causal abstractions translate directly into $(CPR, CMD)$ gaps (`unfaithful_abstraction_cpr_cmd_gap`, `unfaithful_colliding_pair_mib_obstruction`). Live patching decomposes exact margin changes with zero residual into three terms (direct restoration, mixed interaction, and complement), and read-position-local / query-only attention interventions obey exact chain invariance.

4. **DAG Kirchhoff cut conservation, bottleneck path closure, and Grassmann disentanglement.**
   Stepping a topological cut across any vertex changes the cut flux by the local Kirchhoff divergence, telescoping across the whole DAG. Bottleneck path closure is an idempotent interior operator whose superlevel sets equal exact pruned sub-DAGs with zero orphan edges. For first-order Grassmann subspace interchange $\operatorname{tr}(P S)$ ($S$ symmetric), the steepest ascent squared norm equals $\|[P, S]\|_F^2$ (vanishing if and only if $P$ and $S$ commute), positive-spectrum projectors are optimal, and negative leakage is strictly suboptimal.

5. **Cancellation identities, universal `StrictMono` static-warp $CMD$ blowup, and greedy rescue.**
   The cancellation fraction $c_f = 1 - r^* = 1 - 1/\kappa$ couples gross mass, negative mass, and class share. Any strictly monotone zero-fixing static attribution warp separates positive and negative edges, forcing a universal lower bound on transition $CMD$ that diverges to $+\infty$ as cancellation grows (`cmd_floor_tendsto_atTop`). In contrast, sequential greedy margin-tracking restores a cancellation-independent ceiling $CMD \le B \cdot W$.

## How the Proof Works

In Part I, two states are `FutureEquivalent` if every finite intervention-and-observation path yields identical outcomes. Because an exact `CausalAbstraction` commutes with every single-step transition and observation, induction on path length proves that any two states merged by the abstraction have identical future signatures (`causalKernel_le_futureEquivalent`), so the abstraction factors uniquely through `crystalSystem`. On a finite carrier of size $N$, each non-stabilizing refinement step strictly increases the number of equivalence classes (bounded above by $N$), capping the stabilization depth at $N - 1$ (and $N - 2$ if at least two distinct depth-0 observations exist).

**Concrete 3-state separation witness (`kernel_le_future_strictly_weaker_than_dynamics`).** Take three states $\{0, 1, 2\}$ where $0$ and $1$ share identical observations and future behavior except that merging $0$ with $2$ violates transition congruence while a coarser quotient still factors through `crystalSystem`. This isolates why factoring at the level of outputs alone does not endow a coarse map with well-defined interventional dynamics.

In Part V, any strictly monotone static score warp $\phi$ with $\phi(0) = 0$ ranks every positive-contribution component ahead of every negative-contribution component. Thus the static prefix curve first climbs to the total positive mass $P = M + N_{\mathrm{neg}} = M \cdot \mathrm{CS}$ before dropping back to the true net margin $M$, forcing an overshoot area proportional to $N_{\mathrm{neg}} / M = c_f / (1 - c_f)$ that grows without bound as $c_f \to 1$. Greedy margin-tracking avoids this overshoot by interleaving positive and negative components to stay within distance $B$ of the target trajectory at every step.

## Prior Art & Exact Scope

- **Causal abstraction and circuit benchmarks:** A. Geiger, H. Lu, T. F. Icard & C. Potts (2021, *NeurIPS*); A. Geiger et al. (2025, *JMLR* 26); A. Mueller et al. (2025, *ICML*, MIB: $CPR$/$CMD$ circuit-localization benchmark).
- **Finite-state distinguishability:** E. F. Moore (1956, *Automata Studies*, 129–153).

**Exact scope.** Parts I–II govern exact (zero-error) deterministic interchange-faithful abstractions over declared intervention sets; graded or stochastic interchange accuracy ($IIA < 1$) requires separate quantitative perturbation bounds. Parts III–V hold identically for any finite scored DAG and grid quadrature without assuming specific neural weights. First-order Grassmann disentanglement analyzes the linearized trace objective $\operatorname{tr}(P S)$ for symmetric $S$, omitting downstream nonlinear curvature.

## Research Context

Directly motivated by a forensic dissection of the official ICML 2025 Mechanistic Interpretability Benchmark (`MIB-circuit-track`, commit `b759df34`), which uncovered a dead `--ablation` CLI flag bug in `run_evaluation.py` (stamping requested ablation modes into output filenames while silently running `'patching'` on every call, verified by byte-identical outputs across `patching`, `zero`, and `mean`). The Lean theorems prove the universal $(\mathrm{CPR}, \mathrm{CMD})$ manifold bound $\mathrm{CMD} \ge |\mathrm{CPR} - 0.999|$ (showing from public toplines alone that a reported pair $\mathrm{CPR} = 2.43, \mathrm{CMD} = 0.03$ cannot come from one circuit artifact since $\mathrm{CPR} = 2.43$ forces $\mathrm{CMD} \ge 1.431$), the exact 3-term live-patching split ($5 \times 10^{-14}$ residual), and monotone-warp $\mathrm{CMD}$ blowup obstructions.

## Map to the Lean File

All declarations live in [CausalAbstractionQuotientAndCircuitFaithfulness.lean](./CausalAbstractionQuotientAndCircuitFaithfulness.lean).

| Mathematical Result | Lean Declaration(s) |
| :--- | :--- |
| Causal abstraction soundness, path commutation, and quotient universality | `causalKernel_isSoundCongruence`, `CausalAbstraction.path_interchange_commute`, `crystal_is_unique_coarsest_causal_abstraction`, `futureSeparated_causalAbstraction_unique_up_to_iso` |
| Induced dynamics `iff` & 3-state factorization separation witness | `surjection_admits_causal_dynamics_iff_sound_congruence`, `crystal_factors_through_iff_kernel_le_future`, `kernel_le_future_strictly_weaker_than_dynamics` |
| Finite-carrier Moore stabilization & infinite-state horizon collapse | `finite_carrier_moore_bound`, `finite_carrier_moore_bound_of_obs_split`, `finite_abstraction_forces_finite_horizon` |
| Unfaithfulness finite witnesses, $\ge 1/2$ error floor, and tight countdown | `unfaithful_alignment_finite_witness`, `unfaithful_interchange_error_ge_half`, `unfaithful_scalar_readout_linf_l2_floor`, `unfaithful_delaySystem_tight_witness` |
| $(CPR, CMD)$ trapezoid manifold & unfaithfulness-to-MIB bridge | `cpr_add_cmd_eq_width_of_le_one`, `cmd_ge_abs_cpr_sub_width`, `exact_causal_abstraction_cpr_cmd`, `unfaithful_abstraction_cpr_cmd_gap`, `unfaithful_colliding_pair_mib_obstruction` |
| 3-term live-patching closure & `<q>`-only read-position invariance | `three_term_margin_closure`, `restoration_independent_of_live_writes`, `attnQOnly_isReadPosLocal`, `readPosLocal_chain_invariant` |
| DAG Kirchhoff cut telescoping & idempotent bottleneck path closure | `dag_kirchhoff_telescoping`, `dag_cut_invariant_of_kirchhoff_zero`, `bottleneckClosure_superlevel_eq_prune`, `bottleneckClosure_zero_orphans`, `bottleneckClosure_idempotent` |
| First-order Grassmann disentanglement & negative-leakage suboptimality | `grassmann_first_order_ascent_eq_frobSq`, `grassmann_ascent_eq_zero_iff_commutes`, `positive_spectrum_projector_optimal`, `strict_suboptimality_of_negative_leakage` |
| Cancellation identities, `StrictMono` warp $CMD$ blowup, and greedy rescue | `cancelFraction_eq_one_sub_flipRadius`, `strictMono_warp_transition_cmd_lower_bound`, `cmd_floor_tendsto_atTop`, `greedyMarginTrace_cmd_le` |
