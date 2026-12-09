# Gated DeltaNet Exact Observability, Attainable Action Balls, and Joint Memory Realization

## Problem & Main Results

A Gated DeltaNet layer evolves a matrix memory $S$ via generalized Householder updates $S' = S(\alpha(I - \beta k k^\top)) + \beta v k^\top$. When can two hidden memory states $S_1, S_2$ be distinguished by future token queries, what is the shortest distinguishing word length, what exact set of outputs is attainable from a norm-bounded memory ball, and when are multiple query-value observations jointly consistent with one bounded-gain memory?

1. **Ordered key-overlap routes and complete observability horizon.** Evaluating the readout gap between two memories across a future token word `w` isolates an exact rank-one ordered key-overlap product `route` (`gap_cons`, `exists_route_of_gap`, `exists_gap_of_route`), with zero cancellation at the first distinguishing step (`gap_eq_route_at_first`, `detectable_by_iff_route_by`) and exact arbitrary-order gate contrasts (`contrast_eq_route`, `contrast_blind`). Over a switched-linear query roster $Q$ in a $d$-dimensional key space $E$, any distinguishable initial memory gap is detected within horizon
   $$|w| \le \dim(E) - \dim(\operatorname{span} Q)$$
   (`exists_short_word_for_query_roster`, `native_complete_horizon`), matching the exact key-graph layer characterization (`reached_iff_route`, `reached_iff_native`) and proved sharp at every width and query rank (`sharp_at_every_query_rank`).

2. **Paired asymmetric futures and bounded-gain contraction.** Comparing two trajectories with distinct future writes decomposes the observed readout difference cleanly into the reference-path initial-memory gap plus local write/query/readout source defects (`observed_eq_memory_add_sources`, `memory_interval`, `exceeds_sources_implies_route`). Under non-unit keys and bounded writes, memory operator-norm balls are preserved (`gain_preserved`, `run_gain`), initial states are forgotten exponentially (`run_forgets`), and finite suffixes suffice for strict binary decisions (`exists_action_iff_short_action`), with an explicit boundary breakdown at exact ties (`contraction_at_tie`).

3. **Exact attainable output balls and Gram-matrix joint memory feasibility.** For initial memories of operator norm $\le B$, backward query transport characterizes the exact attainable output ball (`attainable_output_ball`), common downstream decisions (`common_decision_iff`), strict action endpoints (`strict_action_endpoints`), and ball-constant short witnesses (`exists_short_for_ball_constant`). Lifting Douglas's operator factorization (`bounded_factor`) proves that a finite roster of observed query-output pairs is consistent with a single norm-$\le B$ memory if and only if the difference Gram matrix $B^2 G_Q - G_Y$ is positive semidefinite (`joint_gain_iff`, `joint_gram_iff`, `native_joint_gram`), with noise-tolerant incompatibility certificates (`noisy_witness_excludes`).

4. **Finite-state controller continuations and RMS-normalized SiLU head monotonicity.** Lifting affine history-dependent finite-state controllers (`simulate`, `exists_short_controller_witness`) extends short distinguishing horizons to native feedback-driven DeltaNet writes (`delta_affine`, `native_step`), while RMS-normalized SiLU-gated scalar DeltaNet readouts preserve strict order (`headRead_strictMono`, `opposed_rows_iff`).

## How the Proof Works

In Parts II–III, dualizing the forward memory update $S' q = S(\alpha(q - \beta\langle k, q\rangle k)) + \beta\langle k, q\rangle v$ moves the linear transition onto the query vector (`gap_eq_backward`): the initial memory difference $\Delta S = S_1 - S_2$ is evaluated at backward-transported queries $T_w(q) \in E$. Because the subspaces $V_k = \operatorname{span}\{T_u(q) : |u| \le k, q \in Q\}$ form an ascending chain starting from $V_0 = \operatorname{span} Q$ inside the finite-dimensional space $E$, dimension growth can stall at most once before stabilizing—forcing complete observability in at most $\dim(E) - \dim(\operatorname{span} Q)$ steps.

In Part VIII, `bounded_factor` adapts Douglas's Hilbert-space factorization theorem to finite-dimensional inner-product spaces: a linear map $S$ with $\|S\|_{\mathrm{op}} \le B$ satisfying $S q_i = y_i$ exists if and only if $\|\sum c_i y_i\|^2 \le B^2 \|\sum c_i q_i\|^2$ for all coefficient vectors $c$, which is identically positive semidefiniteness of $B^2 G_Q - G_Y$ (`joint_gram_iff`).

**Concrete sharpness and boundary witnesses:**
- **Sharp horizon attainment at every query rank (`sharp_at_every_query_rank`):** Constructs an explicit half-strength, half-decay ($\alpha = \frac{1}{2}, \beta = \frac{1}{2}$) rank-one Gated DeltaNet chain of dimension $n + s$ with query-span rank $s$ whose first distinguishing future word has length strictly equal to $n = \dim(E) - \operatorname{rank}(Q)$.
- **Tie-boundary counterexample (`contraction_at_tie`):** Shows that when a binary threshold lands right on a tie boundary, exponential forgetting of initial memory never resolves the binary decision in finite suffix length—proving strict separation is required for `exists_action_iff_short_action`.

## Prior Art & Exact Scope

**Attribution.** The Gated DeltaNet state recurrence $S' = S(\alpha(I - \beta k k^\top)) + \beta v k^\top$ is due to Yang, Kautz & Hatamizadeh (*ICLR* 2025). Finite-dimensional linear observability horizons originate with Kálmán (*IFAC* 1960), generalized here to switched-linear DeltaNet query rosters. Finite-dimensional bounded-operator interpolation adapts Douglas's lemma (*Proc. AMS* 1966).

**Exact scope.** All theorems govern exact real-valued linear/affine Gated DeltaNet recurrences over real inner-product key spaces and normed/inner-product value spaces; floating-point rounding is outside scope. `native_complete_horizon` and `attainable_output_ball` fix the letter-to-write map across trajectories (with asymmetric write defects bounded explicitly in `observed_eq_memory_add_sources`). `native_joint_gram` certifies consistency with some operator-norm-bounded matrix $S$, independent of whether $S$ is reachable from a specific earlier prefix.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to characterize exact attainable output balls, shortest distinguishing future sequences (sharp at every query rank), finite-controller continuation tests, and joint-memory Gram feasibility for native Gated DeltaNet recurrent states.

## Map to the Lean File

All results are mechanized in [DeltaNetObservabilityActionSupportAndJointMemory.lean](./DeltaNetObservabilityActionSupportAndJointMemory.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Generalized Householder, DeltaNet update & ordered key-overlap routes | `deltaMemUpdate_recall_key`, `gap_cons`, `exists_route_of_gap`, `exists_gap_of_route`, `gap_eq_route_at_first`, `detectable_by_iff_route_by`, `contrast_eq_route` |
| Complete observability horizon, key-graph search & sharp lower bound | `exists_short_word_for_query_roster`, `gap_eq_backward`, `native_complete_horizon`, `reached_iff_route`, `reached_iff_native`, `sharp_at_every_query_rank` |
| Asymmetric future separation & bounded-gain contraction / tie witness | `observed_eq_memory_add_sources`, `memory_interval`, `exceeds_sources_implies_route`, `gain_preserved`, `run_forgets`, `exists_action_iff_short_action`, `contraction_at_tie` |
| Exact attainable output ball & common downstream decision iff | `gain_image`, `vector_response`, `attainable_output_ball`, `common_decision_iff`, `strict_action_endpoints`, `exists_short_for_ball_constant` |
| Douglas factorization, Gram joint-memory iff & noisy incompatibility | `bounded_factor`, `joint_gain_iff`, `joint_gram_iff`, `native_joint_gram`, `noisy_witness_excludes` |
| Finite-state controller horizons & RMS-SiLU scalar head monotonicity | `observed_difference`, `exists_short_controller_witness`, `delta_affine`, `headRead_strictMono`, `opposed_rows_iff` |
