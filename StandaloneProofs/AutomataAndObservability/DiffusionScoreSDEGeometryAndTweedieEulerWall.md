# Diffusion Score-SDE Geometry, Tweedie–Fisher Euler Fold Wall, Behavioral Motifs, and Commitment Kinematics

## Problem & Main Results

Score-based generative models, multi-turn LLM attractors, causal-cone locality, and discrete training-trajectory commitment all hinge on when nonlinear vector fields remain invertible or force fold bifurcations and holonomy floors. This unit unifies six formal pillars:

1. **Diffusion/flow-matching optimality, Tweedie softmax posterior, and OU KL contraction.**
   - Finite-mixture Denoising Score-Matching (DSM) and Conditional Flow-Matching (CFM) obey exact Pythagorean identities with unique minimizers (`dsm_pythagorean_identity`, `dsm_unique_minimizer`, `cfm_pythagorean_and_unique_minimizer`).
   - Exact directional calculus connects the log-density gradient of an isotropic Gaussian mixture to the softmax posterior mean (`tweedie_formula_softmax_posterior`, `tweedie_posterior_mem_convexHull`, `tweedie_posterior_elbo_identity`), with prior-invariant TV sensitivity (`tweedie_posterior_tv_stability_prior_invariant`).
   - Ornstein–Uhlenbeck / VP-SDE dynamics preserve unit variance and contract isotropic Gaussian KL exponentially as $e^{-2t}$ (`vp_sde_unit_variance_preservation`, `ou_gaussKL_exponential_contraction`), while $K$-step discrete Euler ODE maps are bi-Lipschitz with exact zero-collision quantized latent separation (`eulerFlow_heterogeneous_invertibility_and_quantized_separation`).

2. **Tweedie–Fisher covariance, Sinkhorn barycenter, and reverse Score-Euler fold wall.**
   - Row-normalized quadratic-cost Sinkhorn Gibbs plans coincide identically with Tweedie softmax posteriors (`sinkhorn_quadratic_barycenter_eq_posteriorMean`).
   - Differentiating Tweedie's posterior mean yields the positive semidefinite posterior covariance (`tweedie_posteriorMean_hasDerivAt_fisher`), making it monotone and Lipschitz (`tweedie_posteriorMean_monotone`, `tweedie_mixtureScore_lipschitz`).
   - Zarantonello contraction yields global forward Score-Euler bijectivity for $0 \le \eta < \sigma^2$ independent of prototype diameter $\Delta_c$ (`tweedie_forward_euler_bijective`), unconditional reverse bijectivity for $\Delta_c \le 2\sigma$ (`tweedie_reverse_euler_bijective_unconditional`), and bounded reverse bijectivity for
     $$0 \le \tau < \frac{4\sigma^4}{\Delta_c^2 - 4\sigma^2}$$
     (`tweedie_reverse_euler_bijective_bounded`), matched by a sharp symmetric 2-mode fold-wall witness collapsing 3 distinct points to $0$ for every $\tau$ past that threshold (`symmetricTwoMode_reverse_euler_fold_wall_witness`, `symmetricTwoMode_reverse_euler_not_injective`).

3. **Multi-turn context-edit Hodge curl, behavioral attractors, and motif grain-lifting.**
   - Non-commuting context edits force exact 4-cycle and $n$-cycle harmonic $L^2$/$L^\infty$ floors ruling out any additive bag-of-turns model (`turnOrderCochain_exact_iff_commute`, `turnOrderCochain_harmonic_energy_floor`, `no_bag_of_turns_additive_model`).
   - Contractive basins snap back exponentially under transient perturbations while persistent forcing crosses separatrices (`exponential_basin_snapback`, `two_basin_separatrix_flip`, `transient_vs_persistent_1d_motif`), and rank-$r$ $W_{\mathrm{down}}$ LoRA orthogonal firewalls lift cleanly to dynamically lumpable motif quotients (`lora_firewall_lifts_to_motif_crystal`).

4. **Space–time–holonomy reasoning walls, commitment kinematics, and sharp Moore delay bounds.**
   - A 3-weight continuous bilinear recurrent cell computes exact arbitrary-length parity (`recurrent_bilinear_gate_parity`), Depth-2 linear-width Hamming steps break the Depth-1 Minsky–Papert threshold-degree wall (`depth1_wall_vs_depth2_linear_width_collapse`), and finite causal cones are blind to global parity and spanning-tree Tseitin $H^1(G; \mathbb{Z}/2\mathbb{Z})$ consistency (`causal_cone_parity_blindness`, `causal_cone_tseitin_complete_indistinguishability`).
   - Hybrid trajectory dynamics split into an exact 3-term decomposition whose earliest divergence is pure Term-2 (`three_term_decomposition`, `first_divergence_is_pure_term2`), with durable onset $\tau_{\mathrm{commit}}$ classification, monotone no-flicker guarantees, and TV/Lipschitz no-flip clearance certificates (`isTauCommit_iff_durable_and_pred_lt`, `monotone_no_flicker`, `no_basin_flip_of_total_variation`).
   - Across finite deterministic systems, stabilization delay is unbounded (`no_universal_finite_horizon`), yet bounded sharply per carrier by $N - c_0$, $N - 1$, and $N - 2$ (`finite_carrier_stabilization_exact`, `moore_bound_tight`, `general_bound_tight`).

## How the Proof Works

The Tweedie–Fisher Score-Euler fold wall pairs Popoviciu's covariance ceiling with Zarantonello bijectivity. Since the Jacobian of the Tweedie mean $\mu_\sigma(x)$ is $\sigma^{-2}\mathrm{Cov}_x(C) \preceq \frac{\Delta_c^2}{4\sigma^2} I$, the forward Euler map $x + \eta s_\sigma(x) = (1 - \eta/\sigma^2)x + (\eta/\sigma^2)\mu_\sigma(x)$ is a positive-weight sum of a strictly positive multiple of $I$ and a monotone operator whenever $\eta < \sigma^2$, hence globally bijective for every diameter $\Delta_c$. In the reverse direction $x - \tau s_\sigma(x) = (1 + \tau/\sigma^2)x - (\tau/\sigma^2)\mu_\sigma(x)$, strong monotonicity holds whenever $1 + \tau/\sigma^2 > \tau \Delta_c^2 / (4\sigma^4)$, giving the exact fold threshold $\tau_{\mathrm{crit}} = 4\sigma^4 / (\Delta_c^2 - 4\sigma^2)$.

**Worked fold-wall witness (`symmetricTwoMode_reverse_euler_fold_wall_witness`).**
- For two symmetric prototypes $\pm a$ ($\Delta_c = 2a > 2\sigma$), the 1D reverse Score-Euler map is $g(x) = (1 + \tau/\sigma^2)x - (\tau a/\sigma^2)\tanh(a x/\sigma^2)$. At the origin, $g'(0) = 1 + \tau/\sigma^2 - \tau a^2/\sigma^4 < 0$ for every $\tau > 4\sigma^4 / ((2a)^2 - 4\sigma^2)$, while $g(x) \to +\infty$ as $x \to +\infty$. By IVT and odd symmetry, $g$ hits $0$ at three distinct points $\{-x_*, 0, +x_*\}$, folding the latent space and breaking injectivity immediately past the bound.

## Prior Art & Exact Scope

- **Diffusion, Empirical Bayes, and flow matching:** H. Robbins (1956); P. Vincent (*Neural Comput.* 23(7), 2011); Y. Song et al. (ICLR 2021); Y. Lipman et al. (ICLR 2023); M. Cuturi (NeurIPS 2013); E. H. Zarantonello (1960); J. Behrmann et al. (ICML 2019).
- **Behavioral minimization, causal abstraction, Hodge, and parity walls:** E. F. Moore (1956); J. Myhill (1957); A. Nerode (1958); J. J. M. M. Rutten (2000); A. Geiger et al. (NeurIPS 2021; JMLR 2025); A. Mueller et al. (ICML 2025); J. G. Kemeny & J. L. Snell (1960); B. Eckmann (1944); L.-H. Lim (2020); E. J. Hu et al. (ICLR 2022); M. Minsky & S. Papert (1969); G. S. Tseitin (1968); E. Ben-Sasson & A. Wigderson (JACM 2001); W. Merrill & A. Sabharwal (ICLR 2024).
- **Provenance:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Exact scope:** Diffusion theorems apply to finite isotropic Gaussian mixtures and explicit discrete Euler steps (not Itô SDE existence or multi-step Heun/DPM solvers). Behavioral and causal-cone walls apply to exact deterministic systems and spanning-tree $\mathbb{Z}/2\mathbb{Z}$ Tseitin instances. Commitment clearance bounds are conditional on caller-supplied Lipschitz or TV envelopes.

## Research Context

Motivated in part by live multi-turn attractor snap-back and context-edit non-commutativity observations on `Mistral-7B-Instruct-v0.3` (where step-1-only steering at $1.5\,\alpha_{\mathrm{flip}}$ snapped back into the baseline semantic basin on $3/3$ prompts while persistent steering escaped, and order-swapped context edits induced $\mathrm{comm} = -0.6051$), combined with pure structural analysis of Tweedie–Fisher score identities, reverse Euler–Maruyama fold walls, and causal-cone parity/Tseitin blindness.

## Map to the Lean File

All declarations live in [DiffusionScoreSDEGeometryAndTweedieEulerWall.lean](./DiffusionScoreSDEGeometryAndTweedieEulerWall.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| DSM/CFM optimality, Tweedie softmax posterior & OU $e^{-2t}$ KL decay | `dsm_pythagorean_identity`, `cfm_pythagorean_and_unique_minimizer`, `tweedie_formula_softmax_posterior`, `tweedie_posterior_elbo_identity`, `ou_gaussKL_exponential_contraction`, `eulerFlow_heterogeneous_invertibility_and_quantized_separation` |
| Sinkhorn barycenter, Tweedie–Fisher Jacobian & reverse Score-Euler fold wall | `sinkhorn_quadratic_barycenter_eq_posteriorMean`, `tweedie_posteriorMean_hasDerivAt_fisher`, `tweedie_forward_euler_bijective`, `tweedie_reverse_euler_bijective_unconditional`, `tweedie_reverse_euler_bijective_bounded`, `symmetricTwoMode_reverse_euler_fold_wall_witness` |
| Multi-turn context-edit Hodge curl, basin snap-back & motif firewall lift | `turnOrderCochain_exact_iff_commute`, `turnOrderCochain_harmonic_energy_floor`, `no_bag_of_turns_additive_model`, `exponential_basin_snapback`, `two_basin_separatrix_flip`, `lora_firewall_lifts_to_motif_crystal` |
| Bilinear parity cell, Depth-2 collapse & causal-cone parity/Tseitin walls | `recurrent_bilinear_gate_parity`, `depth1_wall_vs_depth2_linear_width_collapse`, `causal_cone_parity_blindness`, `causal_cone_tseitin_complete_indistinguishability` |
| Hybrid 3-term split, commitment kinematics & sharp Moore stabilization bounds | `three_term_decomposition`, `first_divergence_is_pure_term2`, `isTauCommit_iff_durable_and_pred_lt`, `monotone_no_flicker`, `no_basin_flip_of_total_variation`, `no_universal_finite_horizon`, `finite_carrier_stabilization_exact`, `moore_bound_tight` |
