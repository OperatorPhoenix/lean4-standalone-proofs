# Smooth Cross-Entropy Loss, Compositional Scaling Thresholds, and Topological Emergence

## Problem & Main Results

Why can smoothly decaying cross-entropy loss curves produce abrupt jumps in benchmark performance as scale increases? Two mathematically distinct mechanisms cause sharp transitions from smooth objectives, and conflating them obscures which jumps are artifacts of multi-step evaluation metrics and which reflect genuine changes in argmax decision topology. This module formalizes both mechanisms side by side, together with sharp two-sided parameter and compute thresholds:

1. **Mechanism A — Compositional Trajectory Slope Amplification and Autoregressive Total-Variation Coupling.**
   - For $T$-step independent exact-match reliability $\operatorname{trajSuccess}(\varepsilon, T) = (1 - \varepsilon)^T$, the crossover to $50\%$ trajectory reliability occurs at per-token error $\varepsilon_{1/2}(T) = 1 - 2^{-1/T}$ (`trajSuccess_halfSuccessErr`).
   - Differentiating along any smooth per-token error curve $\varepsilon(s)$ with decay rate $\varepsilon'(s) = -v < 0$ gives the exact chain-rule slope at the crossover (`trajSuccess_hasDerivAt`, `compositional_trajectory_slope_amplification`):
     $$\left.\frac{d}{ds}\bigl(1 - \varepsilon(s)\bigr)^T\right|_{\varepsilon(s) = \varepsilon_{1/2}(T)} = T \cdot 2^{-(T-1)/T} v \ge \frac{T}{2}\, v.$$
     Consequently, for any fixed decay speed $v > 0$ and any prescribed steepness $M$, sufficiently long horizon $T$ amplifies the slope strictly past $M$ (`compositional_slope_exceeds_any_threshold`), while any smooth error gap $\varepsilon_2 < \varepsilon_1 < 1$ induces an exponential reliability ratio $((1 - \varepsilon_1)/(1 - \varepsilon_2))^T$ (`compositional_cliff_ratio`).
   - For any two valid discrete-time autoregressive policies $P, Q$ over a finite vocabulary $V$ with uniform per-step total variation $\operatorname{TV}(P_t(\cdot \mid h), Q_t(\cdot \mid h)) \le \varepsilon$, telescoping total-variation coupling (`autoregressive_tv_telescoping_bound`, `autoregressive_tv_uniform_step_bound`) combines with Bernoulli's inequality to bound exact-match reliability, full $T$-step trajectory total variation, and every coarse response-pattern probability shift simultaneously (`autoregressive_exact_match_bernoulli_and_tv_bridge`):
     $$1 - T\varepsilon \le (1 - \varepsilon)^T, \qquad \operatorname{TV}(P_{1:T}, Q_{1:T}) \le T\varepsilon, \qquad \bigl|P_{1:T}(B \circ \pi) - Q_{1:T}(B \circ \pi)\bigr| \le T\varepsilon.$$

2. **Sharp Two-Sided Power-Law Emergence Scale Thresholds and Chinchilla Compute Budget.**
   - Under power-law per-token error $\varepsilon(N) = C N^{-\alpha}$ ($C, \alpha > 0$), achieving trajectory reliability at least $1 - \delta$ ($\delta \in (0, 1)$) obeys an exact biconditional at
     $$N_{\mathrm{exact}}^*(T, \delta) = \left(\frac{C}{1 - (1 - \delta)^{1/T}}\right)^{1/\alpha}$$
     (`exact_emergence_scale_iff`), strictly bracketed between an exponential failure wall and the closed-form Bernoulli sufficiency threshold (`emergence_threshold_sandwich`, `emergence_scale_threshold_sufficient`, `emergence_failure_wall_below_scale`):
     $$N_{\mathrm{fail}}(T, \delta) = \left(\frac{CT}{-\log(1 - \delta)}\right)^{1/\alpha} \le N_{\mathrm{exact}}^*(T, \delta) \le N^*(T, \delta) = \left(\frac{CT}{\delta}\right)^{1/\alpha}.$$
     Multiplying task horizon $T$ by $k \ge 1$ multiplies $N^*(T, \delta)$ by exactly $k^{1/\alpha}$, while $N^*(T, \delta)$ is strictly increasing in $T$ and strictly decreasing in tolerance $\delta$ (`emergenceScaleThreshold_horizon_scaling`).
   - Pairing $N^*(T, \delta)$ with the closed-form Chinchilla compute-optimal parameter allocation $N_{\mathrm{opt}}(C_{\mathrm{comp}})$ under $\kappa N D = C_{\mathrm{comp}}$ yields an exact biconditional on the training compute budget (`chinchilla_compute_for_emergence_threshold`):
     $$N^*(T, \delta) \le N_{\mathrm{opt}}(C_{\mathrm{comp}}) \iff \kappa \left(\frac{\beta_c B}{\alpha_c A}\right)^{1/\beta_c} \left(\frac{CT}{\delta}\right)^{(\alpha_c + \beta_c)/(\alpha \beta_c)} \le C_{\mathrm{comp}},$$
     which directly implies $(1 - \varepsilon(N_{\mathrm{opt}}(C_{\mathrm{comp}})))^T \ge 1 - \delta$.

3. **Mechanism B — Genuine Discontinuous Topological Bifurcation Under Everywhere-Differentiable Cross-Entropy Loss.**
   - Smoothness of cross-entropy loss does not rule out discontinuous jumps in decision-region topology. We construct an explicit $2$-class real logit family $f(t, x, c)$ on $K = [0, \tfrac{1}{2}]$ with cover $U_0 = [0, \tfrac{1}{2}]$ such that both $t \mapsto f(t, x, c)$ and the cross-entropy loss $t \mapsto \operatorname{ceLoss}(f(t, x), y)$ are everywhere differentiable on $\mathbb{R}$, yet the Čech decision simplex for class $1$ flips between $t = -1$ and $t = 1$, its simplicial nerve Euler characteristic jumps discontinuously from $\chi = 0$ to $\chi = 1$, and any continuous homotopy crosses a point $(s^*, x^*) \in [0, 1] \times K$ with exact zero top-two margin and cross-entropy loss at least $\log 2$ for every target label (`smooth_ceLoss_genuine_topological_bifurcation`).

## How the Proof Works

In **Part I**, `compositional_trajectory_slope_amplification` applies the chain rule to $t \mapsto (1 - \varepsilon(t))^T$ and substitutes $r = 1 - \varepsilon(s) = 2^{-1/T} \le 1$; writing $r^T = r^{T-1} r = \tfrac{1}{2}$ forces $r^{T-1} \ge \tfrac{1}{2}$, yielding the linear-in-$T$ slope lower bound $\tfrac{T}{2} v$. The autoregressive total-variation bound decomposes the $(T+1)$-token sequence space via `finSuccEquivProd` into prefix and final token, splits $|P_{1:T}(h) P_T(v \mid h) - Q_{1:T}(h) Q_T(v \mid h)|$ by the triangle inequality, and inducts on $T$ (`tvDist_trajProb_succ_le`, `autoregressive_tv_telescoping_bound`).

In **Part II**, exact power-law inversion (`powerLawErr_le_iff_scale_ge`, `powerLawErr_gt_iff_scale_lt`) reduces reliability inequalities on $(1 - C N^{-\alpha})^T$ to direct inequalities on $N$. The two-sided sandwich `emergence_threshold_sandwich` brackets $\varepsilon_0 = 1 - (1 - \delta)^{1/T}$ between $\delta / T$ (via Bernoulli's inequality `bernoulli_one_sub_pow_ge`) and $-\log(1 - \delta) / T$ (via `one_sub_pow_le_exp` and $\log$ monotonicity). Taking logarithms of `emergenceScaleThreshold` and `chinchillaOptN` linearizes all exponents and gives the exact Chinchilla compute-budget equivalence (`chinchilla_compute_for_emergence_threshold`).

In **Part III**, the simplicial nerve Euler characteristic $\chi(\mathcal{N}(U)) = \sum_k (-1)^k f_k(\mathcal{N}(U))$ is rewritten as a direct sum over nonempty Čech simplices (`nerveEulerChar_eq_sum_simplices`). For any cone cover with apex $i_0$, pairing simplices $S \not\ni i_0$ with $S \cup \{i_0\}$ cancels all non-singleton terms in pairs and leaves $\chi = 1$ (`nerveEulerChar_cone_one`). Along any continuous score homotopy that changes a Čech decision simplex between nondegenerate endpoints, some $x \in K$ flips strict argmax winner; applying the Intermediate Value Theorem to its continuous signed margin forces a top-place tie (`topTwoMargin = 0`), where two tied maxima push the softmax denominator to at least $2 e^{s_y}$ and enforce $\operatorname{ceLoss}(s, y) \ge \log 2$ for every class $y$ (`ceLoss_ge_log_two_of_topTwoMargin_eq_zero`, `mandatory_cech_nerve_bifurcation_barrier`).

**Concrete boundary witnesses.**
- *Numerical emergence sandwich (`emergence_threshold_nonvacuous_witness`):* at $C = 1$, $\alpha = \tfrac{1}{2}$, $\delta = \tfrac{1}{2}$, and $T = 4$, the Bernoulli threshold evaluates to $N^* = 64$, with $N_{\mathrm{fail}} \le N_{\mathrm{exact}}^* \le 64$; reliability reaches at least $\tfrac{1}{2}$ at $N = 64$ ($\varepsilon = \tfrac{1}{8}$) and stays strictly below $\tfrac{1}{2}$ at $N = 16$ ($\varepsilon = \tfrac{1}{4}$, $(3/4)^4 = 81/256 < 1/2$).
- *Smooth cross-entropy topological jump (`smooth_ceLoss_genuine_topological_bifurcation`):* for $f(t, x, 0) = 0$ and $f(t, x, 1) = t - x$ on $K = [0, \tfrac{1}{2}]$, the cross-entropy loss $\log(1 + e^{t - x}) - f(t, x, y)$ is smooth everywhere in $t$, yet class $1$'s restricted nerve jumps from empty ($\chi = 0$) at $t = -1$ to a nonempty contractible cone ($\chi = 1$) at $t = 1$, crossing $t = x$ where both logits tie and cross-entropy equals $\log 2$.

## Prior Art & Exact Scope

- **Provenance:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Attribution:** Empirical emergent capability jumps follow Wei et al. (TMLR 2022); compositional multi-step metric sharpening $(1 - \varepsilon)^T$ from smooth power-law token error $\varepsilon(N) = C N^{-\alpha}$ formalizes Schaeffer, Miranda, and Koyejo (NeurIPS 2023, Outstanding Paper); finite-horizon autoregressive total-variation coupling follows Abate, Redig, and Tkachev (2014); compute-optimal parameter allocation $N_{\mathrm{opt}}(C_{\mathrm{comp}})$ follows Hoffmann et al. (DeepMind, 2022); simplicial Čech nerves and neural decision-region topology connect Alexandroff (1928), Leray (1945), and Naitzat, Zhitnikov, and Lim (JMLR 2020).
- **Exact Scope:** All theorems hold in exact real arithmetic (`ℝ`) for finite vocabularies (`[Fintype V]`), finite covers (`[Fintype ι]`), and exact parametric power-law and Chinchilla curves. The module does not derive empirical scaling exponents $(\alpha, \alpha_c, \beta_c)$ from stochastic training dynamics, nor does it assert whether any specific empirical benchmark transition is driven by Mechanism A or Mechanism B.

## Research Context

Pure theoretical and structural formalization with no empirical model run; developed to separate continuous compositional slope amplification and sharp two-sided power-law / Chinchilla compute thresholds from genuine discontinuous Čech-nerve and Euler-characteristic bifurcations under everywhere-differentiable cross-entropy loss.

## Map to the Lean File

Every declaration below lives in [SmoothCrossEntropyLossAndTopologicalEmergence.lean](./SmoothCrossEntropyLossAndTopologicalEmergence.lean) (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`).

| Mathematical Result | Verified Lean Declaration(s) |
|---|---|
| Half-success crossover, chain-rule derivative, slope amplification & cliff ratio | `trajSuccess_halfSuccessErr`, `trajSuccess_hasDerivAt`, `compositional_trajectory_slope_amplification`, `compositional_slope_exceeds_any_threshold`, `compositional_cliff_ratio` |
| Bernoulli & exponential bounds, autoregressive TV coupling & pattern-event bridge | `bernoulli_one_sub_pow_ge`, `one_sub_pow_le_exp`, `abs_event_prob_sub_le_tvDist`, `trajProb_isProbDist`, `tvDist_trajProb_succ_le`, `autoregressive_tv_telescoping_bound`, `autoregressive_tv_uniform_step_bound`, `autoregressive_exact_match_bernoulli_and_tv_bridge` |
| Power-law error inversion, antitonicity & Bernoulli threshold sufficiency | `powerLawErr_le_iff_scale_ge`, `powerLawErr_gt_iff_scale_lt`, `powerLawErr_strictAnti_N`, `emergence_scale_threshold_sufficient` |
| Exact `iff` emergence scale, converse failure wall, sandwich & horizon scaling | `exact_emergence_scale_iff`, `emergence_failure_wall_below_scale`, `emergence_threshold_sandwich`, `emergenceScaleThreshold_horizon_scaling` |
| Chinchilla compute-optimal budget equivalence for emergence threshold | `chinchillaOptN_pos`, `chinchilla_compute_for_emergence_threshold` |
| Simplicial Čech-nerve simplex sum & contractible cone theorem ($\chi = 1$) | `nerveEulerChar_eq_sum_simplices`, `nerveEulerChar_cone_one` |
| Top-two margin tie characterization, $\ge \log 2$ cross-entropy floor & IVT barriers | `strictWinnerSet_unique`, `topTwoMargin_nonneg`, `classSignedMargin_pos_iff`, `topTwoMargin_eq_zero_iff_top_tie`, `topTwoMargin_eq_zero_of_classSignedMargin_eq_zero`, `ceLoss_ge_log_two_of_topTwoMargin_eq_zero`, `continuous_path_label_flip_hits_zero_margin_and_ce_barrier`, `mandatory_cech_nerve_bifurcation_barrier` |
| Smooth cross-entropy topological bifurcation ($\chi: 0 \to 1$) & numerical witness | `smooth_ceLoss_genuine_topological_bifurcation`, `emergence_threshold_nonvacuous_witness` |
