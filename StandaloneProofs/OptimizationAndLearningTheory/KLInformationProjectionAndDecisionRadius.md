# Exact KL Information Projection, Event Decision Radius, and Forced Greedy Paths

## Problem & Main Results

What is the exact minimum Kullback–Leibler divergence $D_{\mathrm{KL}}(q \Vert p)$ required to reverse a pairwise event comparison, project a categorical distribution onto a prescribed argmax winner, or force a multi-step greedy autoregressive trajectory onto a target word?

1. **Exact pairwise event-comparison KL decision radius.** For any strictly positive finite reference law $p$ and disjoint positive-mass events $A, B$ with $p(B) \le p(A)$, the least KL divergence $D_{\mathrm{KL}}(q \Vert p)$ needed to tie or reverse the comparison ($q(A) \le q(B)$) is attained by an exponential tilt with exact closed-form value
   $$\operatorname{comparisonRadius}(p(A), p(B)) = -\log\Bigl(1 - \bigl(\sqrt{p(A)} - \sqrt{p(B)}\bigr)^2\Bigr)$$
   (`event_comparison_least_kl`). Simultaneous preservation of an arbitrary family of strict event comparisons—and of every strict next-token greedy decision along a finite word $w$—holds if and only if $D_{\mathrm{KL}}(q \Vert p)$ stays strictly below the infimum of those radii (`strict_comparison_family_iff`, `strict_greedy_path_kl_iff`, `comparisonRadius_of_prefix_mass`).

2. **Multiway categorical winner projection via capped geometric pooling.** For a prescribed winner $w$ on a finite strictly positive reference law $a$, there exists a unique water-filling threshold $t \in \mathbb{R}$ solving
   $$t - \log a_w = \sum_{i \neq w} \max(\log a_i - t, 0)$$
   (`unique_pooling_level`). Capped geometric pooling at level $e^t$ attains the exact minimum KL divergence onto the weak-winner cone $\{q : \forall i,\, q_i \le q_w\}$ with value $-\log(e^t + \sum_{i \neq w} \min(a_i, e^t))$ (`pooled_law_optimal`, `multiway_winner_least_kl`), lifting via backward Bellman recursion to the exact minimum reach-weighted KL cost of enforcing a finite-vocabulary greedy path (`multiway_path_partition_least`, `multiway_greedy_path_least`).

3. **Forced binary greedy path and first-exit KL equivalence.** For a binary greedy trajectory, backward Bellman folding obeys the exact closed-form partition recursion
   $$\operatorname{prependPartition}(p, Z) = \begin{cases} p Z + (1 - p) & \text{if } 1 - p \le p Z, \\ 2\sqrt{p Z (1 - p)} & \text{otherwise,} \end{cases}$$
   where Todorov's linear desirability sum switches to twice a geometric mean whenever the greedy ordering constraint binds (`prepend_partition_least`, `forced_path_partition_least`). This backward recursion equals the exact attained joint KL divergence on the $n + 1$ concrete first-exit trajectory atoms (`forced_path_first_exit_kl_least`).

## How the Proof Works

All three projections rest on the finite log-sum inequality (`log_sum_inequality`) and the exact variational KL tilting identity (`kl_tilted_variational_identity`): for any exponentially tilted candidate $q^*$ whose tilt parameters satisfy complementary slackness on the active constraints, $D_{\mathrm{KL}}(q \Vert p) - D_{\mathrm{KL}}(q^* \Vert p) \ge D_{\mathrm{KL}}(q \Vert q^*) \ge 0$ for every feasible $q$ (Csiszár's Pythagorean inequality).

In the pairwise case, grouping outcomes into $A$, $B$, and $(A \cup B)^c$ via `log_sum_inequality` reduces the minimization to three scalars; setting the boundary equality $q(A) = q(B)$ makes the optimal tilt equalize $\sqrt{p(A) p(B)}$ on both events, yielding normalizing mass $1 - p(A) - p(B) + 2\sqrt{p(A) p(B)} = 1 - (\sqrt{p(A)} - \sqrt{p(B)})^2$. In the multiway case, the strictly increasing continuous map $t \mapsto (t - \log a_w) - \sum_{i \neq w}\max(\log a_i - t, 0)$ crosses $0$ uniquely by the Intermediate Value Theorem (`unique_pooling_level`), identifying the exact active runner-up set clipped to $e^t$.

**Concrete worked regime (Todorov linear-to-geometric switch in `prepend_partition_least`):** At a step where the target token has probability $p$ and continuation partition value $Z \in (0, 1]$, if $p Z \ge 1 - p$ the unconstrained optimal tilt keeps target probability $\ge \frac{1}{2}$ automatically, giving total partition $p Z + (1 - p)$. Once $p Z < 1 - p$, the greedy constraint $q(\text{target}) \ge q(\text{exit})$ binds at $\frac{1}{2}$ each, forcing the optimal partition down to the geometric mean $2\sqrt{p Z (1 - p)}$ and raising the required KL cost to $-\log(2\sqrt{p Z (1 - p)})$.

## Prior Art & Exact Scope

**Attribution.** Pythagorean I-projection onto convex sets via exponential tilting is due to Csiszár (*Ann. Probab.* 1975); the log-sum inequality and Gibbs' inequality are standard in Cover & Thomas (*Elements of Information Theory*, 2006); exponentiated backward KL-control partition recursions originate with Todorov (*NeurIPS* 2006); the singleton mode-swap KL exponent $-\log(1 - (\sqrt{a} - \sqrt{b})^2)$ appears in Jain, Mason, Nowak & Jamieson (*NeurIPS* 2021, Theorems 1–2).

**Exact scope.** All results treat finite discrete spaces (`[Fintype ι]`) with strictly positive reference distributions (`IsStrictProbVec` / $\forall i, 0 < a_i$); zero-mass support boundaries and continuous measures are outside scope. Feasible boundary sets include ties ($q(A) = q(B)$ or $q_i = q_w$) so minima are attained (`IsLeast`), while strict order preservation corresponds to strict inequality against the attained KL radius. Backward Bellman folds model chain-structured greedy paths where continuation KL is paid only along the prescribed prefix.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to determine the exact minimum Kullback–Leibler divergence required to flip a pairwise event comparison, project a categorical distribution onto a prescribed argmax winner, or prescribe a binary greedy rollout path.

## Map to the Lean File

All results are mechanized in [KLInformationProjectionAndDecisionRadius.lean](./KLInformationProjectionAndDecisionRadius.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Log-sum inequality, Gibbs nonnegativity & tilted variational identity | `log_sum_inequality`, `klDiv_nonneg`, `kl_tilted_variational_identity` |
| Pairwise event-comparison KL radius & strict family/path iff | `event_comparison_least_kl`, `strict_comparison_family_iff`, `strict_greedy_path_kl_iff`, `comparisonRadius_of_prefix_mass` |
| Multiway water-filling pooling level & winner-cone KL minimum | `unique_pooling_level`, `pooled_law_optimal`, `multiway_winner_least_kl` |
| Multiway backward Bellman greedy-path partition & KL minimum | `multiway_path_partition_least`, `multiway_greedy_path_least` |
| Binary forced-path linear/geometric recursion & first-exit equivalence | `prepend_partition_least`, `forced_path_partition_least`, `forced_path_first_exit_kl_least` |
