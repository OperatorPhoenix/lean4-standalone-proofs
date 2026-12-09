# Chain-of-Thought Parity Breakthrough, Topological Amplification, and Sharp Trajectory Variation

## Problem & Main Results

Multi-step autoregressive Chain-of-Thought (CoT) generation trades sequential time steps for parallel circuit depth, turning simple convex single-step token policies into exponentially complex global decision partitions while propagating per-step Softmax perturbations along trajectories. How sharply does CoT break single-step parity and ReLU width walls, and what are the exact nonlinear total-variation and Bhattacharyya-affinity laws governing multi-step autoregressive trajectories?

1. **Prefix-tree pullback and emergent pattern-grain disconnection.** A deterministic $T$-step autoregressive rollout partitions input space into trajectory cells equal to finite intersections of prefix-conditioned pullbacks (`decisionCell_arRollout_eq_trajectoryCell`), while coarse response-pattern cells are unions of trajectory cells invariant under homeomorphisms (`patternCell_eq_iUnion_trajectoryCell`, `patternCell_homeomorph_iff`). Even when every single-token and fine trajectory cell is convex and path-connected, the coarse pattern cell can split into disconnected components across an intermediate-value wall (`emergent_pattern_grain_disconnection`).

2. **Constant-width 1-bit CoT parity breakthrough.** A constant-width 1-bit scratchpad CoT realizes exact $n$-bit signed parity $(-1)^{|\{i : x_i = \mathrm{true}\}|}$ in $n$ steps for every $n \ge 1$ (`parityCoT_nbit_exact_sign`), breaking both the degree-$< 3$ quadratic/bilinear parity wall on $\{0, 1\}^3$ (`cot_breaks_quadratic_bilinear_parity_wall`) and fixed-temperature single-step Softmax attention dispersion (`needle_mass_const_temp_tendsto_zero`, `cot_breaks_fixed_temp_single_step_attention_wall`).

3. **Exponential topological amplification from convex CoT steps.** A 1-bit dyadic bisection CoT whose single-step and $T$-step trajectory cells are all convex (`dyadicCoTPolicy_cells_convex`, `dyadicCoT_trajectoryCell_convex`) achieves universal $T$-bit Boolean realizability on $[0, 1]$ (`dyadicCoT_universal_boolean_realizability`), creates $2^{T-1}$ IVT-separated disconnected pattern islands (`cot_exponential_pattern_islands`), and forces any sign-matching 1-hidden-layer ReLU MLP (even with a linear skip) to have width $m \ge 2^T - 2$ (`cot_exponential_relu_width_separation`).

4. **Sharp trajectory TV coupling, Softmax $1/\cosh$ affinity, and exact two-step adaptive variation.** Per-step TV errors $\varepsilon_t$ obey the sharp multiplicative trajectory bound $\mathrm{TV}(P_{1:T}, Q_{1:T}) \le 1 - \prod_{t < T}(1 - \varepsilon_t)$ (`trajectory_tv_le_one_sub_prod`), attained simultaneously at all horizons (`binary_trajectory_tv_attains_all_horizons`). Under Softmax logit oscillation $\operatorname{osc}(z' - z)$, one-step Bhattacharyya affinity satisfies $\mathrm{BC} \ge 1/\cosh(\beta\operatorname{osc}/4)$ (`softmax_affinity_ge_inv_cosh`, sharp on binary logits), multiplying across steps (`trajectory_affinity_ge_prod`) and bounding trajectory TV via $\mathrm{TV}^2 + \mathrm{BC}^2 \le 1$ (`softmax_trajectory_variation_affinity_budget`). For two adaptive Softmax draws of odds spread $r > 1$, the exact optimal TV upper bound is $(r^4 + 1 - \frac{4 r^3}{1 + r^2})/(r^4 - 1)$, attained at every $r > 1$ (`adaptive_two_step_upper`, `adaptive_two_step_sharp`).

## How the Proof Works

In Part III, `dyadicCoTStep` records the $T$ binary digits of $x \in [0, 1]$ one bit per step by comparing against the current dyadic midpoint and rescaling—so each step is a single linear threshold (convex half-line) and each $T$-step trajectory cell is a dyadic interval $[k 2^{-T}, (k+1) 2^{-T}]$. Alternating target labels across adjacent dyadic intervals creates $2^{T-1}$ separated positive islands; any 1-hidden-layer ReLU + skip function is piecewise affine with at most $m + 1$ linear pieces on $\mathbb{R}$, so matching $2^T - 1$ strict sign alternations forces $m + 1 \ge 2^T - 1$.

In Parts IV–V, coupling overlap $1 - \mathrm{TV}(P_{1:t}, Q_{1:t})$ satisfies `overlap_traj_succ_ge` by conditioning on the shared prefix mass, immediately yielding $1 - \prod_{t < T}(1 - \varepsilon_t) \le \sum \varepsilon_t$. Centering the log-likelihood ratio $\Delta_v = \beta(z'_v - z_v)$ around its midrange places every entry in $[-\omega/2, +\omega/2]$, where convexity of $\cosh$ turns the Bhattacharyya sum $\sum \sqrt{p_v q_v}$ into the exact lower bound $1/\cosh(\omega/4)$.

**Concrete worked witnesses:**
- **Exact adaptive two-step Softmax witness (`adaptive_two_step_at_sixteen`):** At odds spread $r = 2$ ($r^4 = 16$), the sharp two-step adaptive Softmax TV ceiling evaluates to the exact rational number $\frac{16 + 1 - 32/5}{15} = \frac{53}{75}$, attained by a concrete 2-step adaptive binary policy pair.
- **Emergent pattern disconnection (`emergent_pattern_grain_disconnection`):** Two convex 2-step trajectory cells mapped to the same coarse response pattern separated by an opposing middle interval produce a disconnected coarse pattern cell despite 100% convex fine cells.

## Prior Art & Exact Scope

**Attribution.** Time-to-depth Chain-of-Thought expressivity follows Merrill & Sabharwal (*ICLR* 2024); constant-temperature Softmax attention dispersion follows Chiang & Cholak (*ACL* 2022) and Barbero et al. (*NeurIPS* 2024). Bhattacharyya affinity is Bhattacharyya (1943); the $\mathrm{TV}^2 + \mathrm{BC}^2 \le 1$ circle inequality is Le Cam (1986) / Fuchs & van de Graaf (*IEEE TIT* 1999); multiplicative trajectory TV coupling $1 - \prod(1 - \varepsilon_t)$ is Theorem 2 of Abate, Redig & Tkachev (*Statist. Probab. Lett.* 2014); adaptive bounded-range exponential-mechanism composition draws on Dong, Durfee & Rogers (*ICML* 2020).

**Exact scope.** Parts I–III model exact deterministic real-valued rollouts and 1-hidden-layer ReLU MLPs without floating-point rounding or stochastic noise; `cot_breaks_fixed_temp_single_step_attention_wall` fixes inverse temperature $\beta$ and gap $\Delta$ as context length $N \to \infty$ (logarithmically growing $\beta(N)$ can avoid dispersion). Parts IV–VI treat finite-alphabet discrete-time policies under exact total variation and Softmax laws; `adaptive_two_step_upper` solves the exact $T = 2$ equal-budget adaptive problem rather than arbitrary $T \ge 3$.

## Research Context

Motivated by quantifying why multi-step autoregressive Chain-of-Thought (CoT) breaks fixed-depth bilinear/quadratic parity walls (using constant-width 1-bit CoT for $n$-bit parity and dyadic bisection for exponential connected-cell amplification) and by tightening autoregressive multi-step perturbation tracking on `Mistral-7B` (`INT8`/`INT4`/`INT3` 20-token commitment-fork audits, where `INT8` matched $20/20$ tokens on two prompts and diverged first at the exact minimum-margin fork token $t^* = 13$ on the `"math_false"` prompt). The sharp $1 - \prod(1 - \delta_t)$ TV coupling and Bhattacharyya-vs-Softmax $1/\cosh$ affinity strictly improve naive additive telescoping bounds.

## Map to the Lean File

All results are mechanized in [ChainOfThoughtParityAndSharpTrajectoryVariation.lean](./ChainOfThoughtParityAndSharpTrajectoryVariation.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Prefix-tree trajectory pullback & emergent pattern disconnection | `decisionCell_arRollout_eq_trajectoryCell`, `patternCell_eq_iUnion_trajectoryCell`, `patternCell_homeomorph_iff`, `emergent_pattern_grain_disconnection` |
| Constant-width 1-bit CoT parity breakthrough vs. bilinear & Softmax walls | `parityCoT_nbit_exact_sign`, `parity3_unattainable_by_quadratic_bilinear`, `cot_breaks_quadratic_bilinear_parity_wall`, `needle_mass_const_temp_tendsto_zero`, `cot_breaks_fixed_temp_single_step_attention_wall` |
| Convex dyadic CoT exponential islands & 1-layer ReLU width separation | `dyadicCoTPolicy_cells_convex`, `dyadicCoT_trajectoryCell_convex`, `dyadicCoT_universal_boolean_realizability`, `cot_exponential_pattern_islands`, `cot_exponential_relu_width_separation` |
| Sharp multiplicative trajectory TV coupling & all-horizon attainment | `overlap_traj_succ_ge`, `trajectory_tv_le_one_sub_prod`, `binary_trajectory_tv_attains_all_horizons` |
| Softmax $1/\cosh$ Bhattacharyya affinity & trajectory TV-affinity budget | `softmax_affinity_ge_inv_cosh`, `binary_softmax_affinity_eq_inv_cosh`, `variation_sq_add_affinity_sq_le_one`, `trajectory_affinity_ge_prod`, `softmax_trajectory_variation_affinity_budget` |
| Exact two-step adaptive Softmax TV upper bound, sharpness & $53/75$ witness | `weighted_profile_upper`, `weighted_profile_sharp`, `softmax_cross_iff_osc`, `adaptive_two_step_upper`, `adaptive_two_step_sharp`, `adaptive_two_step_at_sixteen` |
