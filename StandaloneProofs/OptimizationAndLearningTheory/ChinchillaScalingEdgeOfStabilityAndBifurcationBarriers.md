# Chinchilla Scaling, Edge of Stability, Stochastic Noether Drift, and Decision-Topology Bifurcation Barriers

## Problem & Main Results

Training dynamics and compute allocation in neural networks are governed by four distinct geometric boundaries: compute-optimal capacity trade-offs, step-size stability thresholds, stochastic symmetry-breaking drift, and topological barriers across decision-boundary transitions. This module proves exact algebraic and analytic results for all four:

1. **Chinchilla Compute-Optimal Scaling & Lifecycle Inference Shift.**
   - Minimizing $L(N, D) = E + A N^{-\alpha} + B D^{-\beta}$ under training budget $6ND = C$ yields a unique global minimizer scaling as
     $$N^*(C) \propto C^{\beta/(\alpha+\beta)}, \qquad D^*(C) \propto C^{\alpha/(\alpha+\beta)}$$
     (`chinchilla_optimality_iff_unique_opt`, `chinchilla_power_law_scaling`).
   - Multiplicative over-training by $\kappa > 0$ incurs an exact excess loss symmetric under $\kappa \mapsto \kappa^{-1}$ (`chinchilla_overtraining_excess_reciprocal_symmetry`). Adding downstream inference cost proportional to $N \cdot T_{\mathrm{inf}}$ strictly lowers the unique lifecycle-optimal parameter count: $N^*(T_{\mathrm{inf}}) < N^*(0)$ (`inference_exists_unique_global_min_lt_chinchillaOptN`).

2. **Edge-of-Stability $2/L$ Trichotomy & Polyak–Łojasiewicz Unification.**
   - For an $L$-smooth objective, gradient descent obeys the descent lemma with optimal single-step decrease at $\eta = 1/L$ (`lsmooth_descent_lemma`, `lsmooth_optimal_step_descent`). On quadratic and sheaf-Laplacian energies with top eigenvalue $\lambda_{\max}$, dynamics partition at $\eta = 2/\lambda_{\max}$ into monotone contraction, period-2 oscillation, and geometric divergence (`edge_of_stability_trichotomy`, `sheafLaplacian_edge_of_stability_bifurcation`).
   - Under the Polyak–Łojasiewicz (PL) condition ($\mu \le L$), gradient descent converges geometrically (`pl_geometric_convergence`), unifying Kaczmarz frame updates and forced sheaf-Laplacian relaxation (`kaczmarz_frame_pl_geometric_convergence`, `sheaf_forced_energy_pl_unification`).

3. **Stochastic $O(\eta^2)$ Noether Gram-Imbalance Drift.**
   - Continuous gradient flow on a bilinear factor pair $(W_1, W_2)$ conserves $W_2^\top W_2 - W_1 W_1^\top$, whereas discrete SGD with finite-batch noise injects an exact $O(\eta^2)$ expected imbalance drift even at a global minimum (`sgd_expected_gramImbalance_exact`, `sgd_global_minimum_noise_noether_drift`).
   - Isotropic noise self-balances square layers toward zero imbalance (`sgd_isotropic_noise_self_balancing_contraction`), whereas rectangular aspect ratios break balanced equilibria with an explicit stationary shift (`sgd_rectangular_aspect_ratio_breaking`, `sgd_rectangular_noise_equilibrium_iff`).

4. **Decision-Topology Bifurcation Barriers & Max-Margin Stability.**
   - Across any open parameter or input basin where the top-two logit margin stays strictly positive, the Čech nerve and adjacency graph of decision regions remain constant (`local_nerve_constancy_on_positive_margin_basin`, `lipschitz_parameter_basin_nerve_constancy`).
   - Any continuous parameter path flipping a sample's top-1 label must hit a zero top-two margin tie where cross-entropy loss is at least $\log 2$ (`continuous_path_label_flip_hits_zero_margin_and_ce_barrier`), enforcing mandatory barriers on Čech-nerve and boundary-adjacency transitions (`mandatory_cech_nerve_bifurcation_barrier`, `mandatory_boundary_adj_bifurcation_barrier`). Raising the top-two margin strictly enlarges the cover stability radius and lowers the cross-entropy ceiling (`coverStabilityRadius_strict_mono_of_margin_gain`, `ceLoss_upper_bound_of_positive_margin`).

## How the Proof Works

Chinchilla scaling is proved without Lagrange multipliers by rewriting $A N^{-\alpha} + B D^{-\beta}$ via the weighted AM-GM inequality with weights $\beta/(\alpha+\beta)$ and $\alpha/(\alpha+\beta)$; equality holds if and only if $\alpha A N^{-\alpha} = \beta B D^{-\beta}$, which uniquely determines $(N^*, D^*)$ and immediately exposes the reciprocal symmetry of multiplicative over-training. For lifecycle inference cost, differentiating the strictly convex one-variable reduced objective along $D = (C - c_{\mathrm{inf}} N T_{\mathrm{inf}})/(6N)$ shows that the derivative at $N^*(0)$ is strictly positive whenever $T_{\mathrm{inf}} > 0$, forcing the unique global minimizer strictly below $N^*(0)$.

The Edge-of-Stability trichotomy reduces via spectral expansion to the scalar multiplier $(1 - \eta \lambda)^k$, whose modulus crosses $1$ at $\eta = 2/\lambda_{\max}$. For stochastic Noether drift, expanding one discrete SGD step on $W_2^\top W_2 - W_1 W_1^\top$ cancels the $O(\eta)$ gradient terms identically and isolates the $O(\eta^2)$ noise covariance trace. Finally, the decision-topology barrier applies the Intermediate Value Theorem to the continuous top-two margin function along any continuous parameter path connecting two distinct argmax labels: a zero-margin tie must occur, at which the softmax probability of the true class is at most $1/2$, forcing $-\log p_y \ge \log 2$.

**Worked boundary witnesses.**
- *Rectangular Noether breaking (`sgd_noise_breaks_balanced_global_min_witness`):* starting at a balanced global minimum ($W_2^\top W_2 = W_1 W_1^\top$) with mismatched layer widths, isotropic mini-batch noise injects unequal $O(\eta^2)$ trace contributions into the two factors, producing strictly nonzero expected Gram-imbalance drift on the very first SGD step.
- *Zero-margin $\log 2$ tie barrier (`ceLoss_ge_log_two_of_topTwoMargin_eq_zero`):* whenever two classes tie for the maximum logit ($z_{y_1} = z_{y_2} = \max_k z_k$), the softmax denominator is at least $2 e^{z_{y_1}}$, forcing $p_{y_1} \le 1/2$ and cross-entropy loss $-\log p_{y_1} \ge \log 2$.

## Prior Art & Exact Scope

- **Provenance:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Attribution:** Compute-optimal scaling and inference-adjusted over-training formalize Hoffmann et al. (DeepMind, 2022) and Sardana et al. (ICML 2024); PL convergence and Edge of Stability formalize Polyak (1963) and Cohen et al. (ICLR 2021), linked to cellular sheaf Laplacians of Hansen–Ghrist (2019, 2021); Noether imbalance conservation and SGD symmetry breaking build on Du–Hu–Lee (NeurIPS 2018) and Tanaka–Kunin (NeurIPS 2021); max-margin and topological transition barriers connect to Soudry et al. (JMLR 2018), Lyu–Li (ICLR 2020), Naitzat–Zhitnikov–Lim (JMLR 2020), and grokking transitions in Power et al. (2022).
- **Exact Scope:** All theorems hold in exact real arithmetic (`ℝ`) under stated smoothness, PL, isotropic-noise, or continuity hypotheses. Chinchilla results analyze the deterministic parametric power-law surface rather than finite-sample empirical fits; SGD Noether drift treats bilinear two-layer matrix factors; the $\log 2$ barrier applies to single-sample label flips along continuous parameter paths under standard softmax cross-entropy.

## Research Context

This is a pure theoretical and structural formalization with no empirical model run; it was developed to formalize AM-GM Chinchilla compute-optimal scaling and exact inference-adjusted over-training shifts ($N^*_{\mathrm{inf}} < N^*_{\mathrm{Chinchilla}}$), the $2/L$ Edge-of-Stability trichotomy, Polyak–Łojasiewicz stochastic escape and sheaf unification, finite-batch Noether Gram-imbalance drift, and training-trajectory topological bifurcation barriers across zero top-two margin.

## Map to the Lean File

Every declaration below lives in [ChinchillaScalingEdgeOfStabilityAndBifurcationBarriers.lean](./ChinchillaScalingEdgeOfStabilityAndBifurcationBarriers.lean).

| Mathematical Result | Lean Declaration(s) |
|---|---|
| Weighted AM-GM, Chinchilla unique opt, power law & over-training symmetry | `weighted_amgm_two`, `chinchilla_optimality_iff_unique_opt`, `chinchilla_power_law_scaling`, `chinchilla_symmetric_overtraining_excess_exact`, `chinchilla_overtraining_excess_reciprocal_symmetry` |
| Lifecycle inference derivative & strict downward parameter shift | `inferenceLoss_hasDerivAt`, `inference_exists_unique_global_min_lt_chinchillaOptN` |
| $L$-smooth descent, $2/L$ Edge-of-Stability trichotomy & sheaf bifurcation | `lsmooth_descent_lemma`, `lsmooth_optimal_step_descent`, `edge_of_stability_trichotomy`, `sheafLaplacian_edge_of_stability_bifurcation` |
| PL convergence, Kaczmarz frame & forced sheaf-Laplacian unification | `pl_mu_le_L`, `pl_geometric_convergence`, `kaczmarz_frame_pl_geometric_convergence`, `sheaf_forced_energy_pl_unification` |
| Stochastic $O(\eta^2)$ Noether Gram-imbalance drift & rectangular breaking | `sgd_expected_gramImbalance_exact`, `sgd_global_minimum_noise_noether_drift`, `sgd_isotropic_noise_self_balancing_contraction`, `sgd_rectangular_aspect_ratio_breaking`, `sgd_rectangular_noise_equilibrium_iff`, `sgd_noise_breaks_balanced_global_min_witness` |
| Positive-margin Čech-nerve constancy & Lipschitz parameter basins | `local_nerve_constancy_on_positive_margin_basin`, `lipschitz_parameter_basin_nerve_constancy` |
| Zero-margin tie, $\ge \log 2$ cross-entropy & mandatory bifurcation barriers | `topTwoMargin_eq_zero_iff_top_tie`, `ceLoss_ge_log_two_of_topTwoMargin_eq_zero`, `continuous_path_label_flip_hits_zero_margin_and_ce_barrier`, `mandatory_cech_nerve_bifurcation_barrier`, `mandatory_boundary_adj_bifurcation_barrier` |
| Max-margin open-ball stability, flip radius & cross-entropy ceiling | `max_margin_open_ball_strictWinner`, `coverStabilityRadius_strict_mono_of_margin_gain`, `max_margin_bounds_cancellation_and_flipRadius`, `ceLoss_upper_bound_of_positive_margin` |
