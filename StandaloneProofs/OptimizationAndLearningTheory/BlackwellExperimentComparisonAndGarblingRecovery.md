# Blackwell Comparison of Finite Experiments, Dynamic Channels, and Garbling Recovery

## Problem & Main Results

When is one stochastic channel $K$ at least as informative as another channel $L$ across all decision problems, how does that ordering change under state-dependent total-variation deficiency budgets or two-stage causal, feedback, and controlled interactions, and when can a garbled observation channel be stochastically reversed?

1. **Static Blackwell equivalence and Le Cam randomization budgets.** On finite alphabets, $L$ factors as a stochastic garbling $K G = L$ if and only if $K$ dominates $L$ in posterior $g$-vulnerability across every payoff table (`finite_blackwell_iff_gain`), paired with Blackwell data processing (`blackwell_data_processing`) and exact equality criteria (`postGVuln_garbling_eq_iff_common_action`). With state-dependent total-variation budgets $\varepsilon_x$, an approximate randomization exists if and only if every payoff gap is bounded by the oscillation-weighted TV allowance (`finite_randomization_iff_gain_budget`).

2. **Two-stage causal, feedback, controlled, and selective-reveal comparisons.** For prefix-consistent two-stage causal channels, deterministic adapted plans attain every linear payoff (`adapted_extremal_plan`) and characterize causal randomization budgets (`causal_randomization_iff_plan`), with revealing a binary state one stage late incurring exact deficiency $1/2$ (`late_binary_reveal_iff`). Under interactive testing, fixed-action discrepancy controls feedback discrepancy up to $\min(|A|, |U|)$ (`open_loop_feedback_price`), while a shared privately randomized controller satisfies every state and tester's TV budget if and only if every joint payoff stays below the backward-induction value plus TV allowance (`controlled_iff_backward_value`). On selectively revealing sources, shared fixed-action, shared feedback, and per-tester simulator radii separate sharply (`shared_fixed_radius`, `shared_feedback_radius`, `separate_fixed_radius`).

3. **Binary-decision garbling recovery and quantitative Bayes-reverse bounds.** At a strictly positive prior $\mu > 0$, a garbling $G$ of $K$ admits a stochastic reverse kernel $R$ satisfying $(K G) R = K$ if and only if $K G$ matches $K$ on all binary decision problems—or equivalently on coordinate bets or common posteriors (`coordinate_bets_iff_reverse`, `all_binary_decisions_iff_reverse`, `reverse_iff_common_posteriors`). Prior-weighted Bayes-reverse TV reconstruction error is controlled by coordinate-bet regret with sharp constant $1/2$ (`bayesReverse_tv_le_coordinate_regrets`, `binary_regret_constant_sharp`).

4. **Single separating score vs. fixed-menu obstruction.** A single experiment-dependent secret score $s : X \to \mathbb{R}$ tests reversibility of every finite garbling simultaneously (`exists_one_score_for_all_garblings`), whereas no preset finite menu of binary decisions can detect every irreversible merge of a full-support binary-state experiment (`no_fixed_finite_binary_menu`).

## How the Proof Works

The static and dynamic randomization `iff` theorems reduce to finite-dimensional Hahn–Banach / Farkas separation (`feasible_iff_all_payoffs`): the set of channels achievable from $K$ via stochastic garblings (or adapted causal decoders / privately randomized controllers) within a state-dependent $\ell_1$ ball is a compact convex polytope, so membership is equivalent to satisfying every linear supporting hyperplane. Because linear functionals over deterministic adapted plans and backward-induction strategies achieve the exact extreme points of those polytopes (`adapted_extremal_plan`, `backward_induction`), the dual support function simplifies directly to optimal payoff plus oscillation-weighted TV budget.

For binary-decision garbling recovery, preserving all coordinate bets forces each coarse output's posterior distribution to stay collinear with the original fiber posteriors (`reverse_iff_common_posteriors`), allowing Bayes' rule to define an explicit stochastic reverse kernel $R$.

**Concrete worked witnesses:**
- **Triggered-reveal open-loop vs. feedback gap (`matched_trigger_exact_deficiencies`):** On a uniform $m$-action triggered-reveal experiment, an open-loop fixed-action simulator incurs exact deficiency $\frac{1}{2m}$, whereas an interactive feedback tester amplifies deficiency $m$-fold to $\frac{1}{2}$.
- **Preset finite binary menu obstruction (`no_fixed_finite_binary_menu`):** Given any finite preset list of binary decision thresholds on $[0, 1]$, choosing two distinct interior posterior values that lie inside the same open threshold interval produces an irreversible merge that leaves every binary payoff in the preset menu unchanged.

## Prior Art & Exact Scope

**Attribution.** Equivalence of stochastic garbling and payoff dominance is due to Blackwell (*Proc. 2nd Berkeley Symp.* 1951; *Ann. Math. Statist.* 1953); deficiency distance and approximate randomization are due to Le Cam (*Ann. Math. Statist.* 1964); sequential Blackwell comparison draws on Greenshtein (*Ann. Statist.* 1996) and de Oliveira (*Games Econ. Behav.* 2018); posterior $g$-vulnerability and quantitative information flow follow McIver et al. (*POST* 2014) and Alvim et al. (*The Science of Quantitative Information Flow*, 2020).

**Exact scope.** All state spaces, signal alphabets, action sets, and test suites are finite (`[Fintype ...]`); infinite-dimensional Polish-space Blackwell–Sherman–Stein theorems are not formalized here. Dynamic comparisons cover two-stage interaction structures rather than arbitrary multi-round horizons. Reversibility characterizations (`all_binary_decisions_iff_reverse`, `exists_one_score_for_all_garblings`) require a strictly positive prior $\mu(x) > 0$.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to provide a complete Lean 4 foundation for comparing finite statistical experiments and stochastic channels—mechanizing static Blackwell informativeness (garbling $\leftrightarrow$ payoff dominance), two-stage causal, controlled, feedback, and selective-reveal dynamic Blackwell theorems, and binary-decision garbling reversibility.

## Map to the Lean File

All results are mechanized in [BlackwellExperimentComparisonAndGarblingRecovery.lean](./BlackwellExperimentComparisonAndGarblingRecovery.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Blackwell data processing, static garbling iff & Le Cam budgets | `blackwell_data_processing`, `postGVuln_garbling_eq_iff_common_action`, `finite_blackwell_iff_gain`, `deterministic_fiber_risk_budget`, `finite_randomization_iff_gain_budget` |
| Two-stage causal channels & late binary reveal deficiency $1/2$ | `adapted_extremal_plan`, `causal_randomization_iff_plan`, `late_binary_reveal_iff` |
| Feedback vs. fixed-action gap & triggered-reveal separation | `feedback_envelope`, `open_loop_feedback_price`, `binary_shared_simulator_iff`, `randomized_feedback_iff`, `matched_trigger_exact_deficiencies` |
| Controlled backward-induction duality & selective-reveal radii | `shared_plan_iff_payoffs`, `controlled_iff_payoffs`, `controlled_iff_backward_value`, `shared_fixed_radius`, `shared_feedback_radius`, `separate_fixed_radius` |
| Binary-decision garbling recovery & sharp Bayes-reverse TV bound | `coordinate_bets_iff_reverse`, `all_binary_decisions_iff_reverse`, `reverse_iff_common_posteriors`, `bayesReverse_tv_le_coordinate_regrets`, `binary_regret_constant_sharp` |
| Universal single separating score vs. fixed-menu obstruction | `exists_one_score_for_all_garblings`, `no_fixed_finite_binary_menu` |
