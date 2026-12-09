# Discrete Graph Cheeger Expansion, Spectral Cellular Sheaf Diffusion, and Oversmoothing Dichotomy

## Problem & Main Results

The spectral gap $\lambda_2$ of a normalized graph Laplacian (or cellular sheaf Laplacian $L_F = \delta_0^\top \delta_0$) controls both how fast diffusion mixes across a graph and how strongly topological bottlenecks resist mixing. This unit formalizes the full two-sided discrete Cheeger inequality, spectral cellular sheaf diffusion with optimal Chebyshev acceleration, and the expander-oversmoothing vs. bottleneck-slow-mode dichotomy:

1. **Two-sided discrete graph Cheeger inequality ($h_G^2 / 2 \le \lambda_2 \le 2 h_G$).**
   - On any finite connected weighted graph with positive vertex degrees, conductance $h_G = \min_{\mathrm{vol}(S) \le \mathrm{vol}(V)/2} \mathrm{cut}(S)/\mathrm{vol}(S)$, and degree-weighted Rayleigh quotient $\mathcal{R}(f)$, the cut test function yields the upper bound $\lambda_2 \le 2 h_G$ (`cutTestFn_rayleigh_le_two_conductance`, `cheeger_upper_bound`).
   - Volume-weighted median centering, positive/negative Dirichlet energy splitting, and a measure-free finite threshold-sweep discrete coarea identity yield the hard lower bound $h_G^2 / 2 \le \lambda_2$ (`cheeger_lower_bound`, `cheeger_lower_bound_rayleigh`), assembling the full two-sided bracket:
     $$\frac{h_G^2}{2} \le \lambda_2 \le 2 h_G$$
     (`discrete_cheeger_two_sided`).

2. **Spectral cellular sheaf diffusion, Chebyshev optimality, and $H^1$ harmonic floor.**
   - Every finite-dimensional linear-restriction cellular sheaf Laplacian $L_F = \delta_0^\top \delta_0$ is symmetric positive semidefinite with an unconditional positive spectral gap $\lambda_1 > 0$ on $(\ker L_F)^\perp = H^0(F)^\perp$ (`exists_sheaf_spectral_gap`).
   - Constant-step consensus $\varphi_{t+1} = (I - \eta L_F)\varphi_t$ converges exponentially to the orthogonal projection onto global sections $H^0(F)$ (`sheafConsensus_exp_convergence`, `sheafConsensus_tendsto_projH0`, `sheafConsensus_dirichlet_energy_decay`).
   - The contraction factor is uniquely minimized at the Chebyshev step size $\eta^* = 2/(\lambda_1 + \lambda_{\max})$, attaining the exact condition-number rate $(\kappa - 1)/(\kappa + 1)$ (`chebyshevRate_unique_min`, `optimalChebyshevRate_eq_condition_ratio`).
   - Under a forced edge-disagreement cochain $\omega$, sheaf gradient flow monotonically decreases energy to the exact harmonic $H^1$ obstruction floor $\|h\|^2$, converging to $0$ if and only if the $H^1$ class vanishes (`forcedSheafFlow_tendsto_harmonic_energy`, `forcedSheafFlow_converges_to_zero_iff_H1_zero`).

3. **Expander oversmoothing vs. bottleneck slow-mode dichotomy and barbell witnesses.**
   - Translating Cheeger to `constantSheaf G` yields two opposing linear-diffusion laws: high-conductance expanders contract non-constant energy exponentially as $(1 - \eta d h_G^2 / 2)^t$ (`cheeger_expander_oversmoothing`), whereas graphs with a low-conductance bottleneck $\varepsilon$ admit a slow mode decaying no faster than $(1 - 2\eta d \varepsilon)^t$ (`cheeger_bottleneck_slow_mode`).
   - Concrete witnesses verify the slow mode on an 8-vertex 3-regular 2-community barbell graph (`barbell8_bottleneck_slow_decay`) and compute exact parametric conductance on a 4-vertex weighted barbell (`weightedBarbell4_conductance_eq`).

## How the Proof Works

The hard half of discrete Cheeger shifts $f$ by a volume-weighted median $m$ (`exists_vol_median`) so both $\{f > 0\}$ and $\{f < 0\}$ carry at most half the total graph volume, splitting the Dirichlet energy across positive and negative parts (`dirichletEnergy_split_pos_neg`). On the larger branch $g \ge 0$, applying Cauchy–Schwarz to $\sum_e w_e \lvert g(u)^2 - g(v)^2 \rvert = \sum_e w_e \lvert g(u) - g(v) \rvert (g(u) + g(v))$ bounds the discrete coarea integral by $\sqrt{2\,\mathcal{E}(g)\,\|g\|_{\mathrm{deg}}^2}$ (`coarea_cauchy_schwarz`). Ordering the finitely many vertex values expresses the sum over edges as a finite telescoping threshold sweep over superlevel cuts $\{g > \tau\}$, each having cut-to-volume ratio $\ge h_G$, yielding $h_G^2 / 2 \le \mathcal{R}(g)$.

For cellular sheaf diffusion, spectral diagonalization of self-adjoint $L_F \succeq 0$ decomposes the error into eigenmodes with eigenvalues in $[\lambda_1, \lambda_{\max}]$. Minimizing the worst-mode multiplier $\max(\lvert 1 - \eta \lambda_1 \rvert, \lvert 1 - \eta \lambda_{\max} \rvert)$ equates the two endpoints at
$$\eta^* = \frac{2}{\lambda_1 + \lambda_{\max}}, \qquad \rho(\eta^*) = \frac{\kappa - 1}{\kappa + 1}, \qquad \kappa = \frac{\lambda_{\max}}{\lambda_1}.$$
Under a forced edge-disagreement cochain $\omega$, subtracting the harmonic projection $h$ leaves an exact coboundary $\delta_0 \varphi^*$, so gradient flow contracts $\|\varphi_t - \varphi^*\|$ exponentially while preserving the orthogonal $H^1$ energy floor $\|h\|^2$.

**Worked spectral witnesses.**
- *Square 4-cycle constant sheaf:* `squareConstantSheaf_spectral_gap` computes the exact positive spectral gap on $C_4$, while `squareConstantSheaf_forced_flow_floor` verifies convergence of forced disagreement flow to the exact 4-cycle harmonic energy floor.
- *8-vertex 3-regular barbell (`barbell8`):* two 4-vertex cliques joined by a single bridge have small bottleneck conductance, forcing an explicit cut indicator mode to retain $(1 - 2\eta d \varepsilon)^t$ energy (`barbell8_bottleneck_slow_decay`).
- *Parametric 4-vertex barbell (`weightedBarbell4`):* varying the bridge weight $w$ against internal triangle weights yields an exact closed-form conductance curve (`weightedBarbell4_conductance_eq`).

## Prior Art & Exact Scope

- **Cheeger inequalities and graph curvature:** J. Cheeger (1970); N. Alon & V. D. Milman (*JCTB* 38(1), 1985); F. R. K. Chung (*Spectral Graph Theory*, AMS, 1997); J. Topping et al. (ICLR 2022).
- **Spectral cellular sheaves and neural sheaf diffusion:** J. Hansen & R. Ghrist (*JACT* 3:315–358, 2019); C. Bodnar et al. (NeurIPS 2022).
- **Provenance:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Exact scope:** Applies to finite connected weighted graphs with positive vertex degrees and finite-dimensional real cellular sheaves with fixed linear restriction maps under constant-step linear diffusion. Nonlinear message-passing activations, time-varying attention weights, and infinite graphs are outside scope.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to mechanize the two-sided discrete Cheeger inequality ($h_G^2/2 \le \lambda_2 \le 2 h_G$), spectral cellular-sheaf diffusion with optimal Chebyshev step size, and the expander-oversmoothing vs. barbell-bottleneck dichotomy, verified via exact planted graph and sheaf checks (including 8-vertex 3-regular barbell witnesses and $C_4$ sheaf gaps).

## Map to the Lean File

All declarations live in [GraphCheegerExpansionAndSpectralOversmoothing.lean](./GraphCheegerExpansionAndSpectralOversmoothing.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Weighted graph handshaking, Dirichlet ceiling & Cheeger upper bound | `handshaking`, `dirichletEnergy_le_two_degNormSq`, `cutTestFn_rayleigh_le_two_conductance`, `cheeger_upper_bound` |
| Volume median, discrete coarea & two-sided Cheeger inequality | `exists_vol_median`, `dirichletEnergy_split_pos_neg`, `coarea_cauchy_schwarz`, `cheeger_lower_bound`, `cheeger_lower_bound_rayleigh`, `discrete_cheeger_two_sided` |
| Sheaf spectral gap, consensus decay & unique Chebyshev optimal step | `exists_sheaf_spectral_gap`, `sheafConsensus_exp_convergence`, `sheafConsensus_tendsto_projH0`, `sheafConsensus_dirichlet_energy_decay`, `chebyshevRate_unique_min`, `optimalChebyshevRate_eq_condition_ratio` |
| Forced sheaf flow $H^1$ harmonic floor & $C_4$ witnesses | `forcedSheafFlow_monotone_energy`, `forcedSheafFlow_tendsto_harmonic_energy`, `forcedSheafFlow_converges_to_zero_iff_H1_zero`, `squareConstantSheaf_spectral_gap`, `squareConstantSheaf_forced_flow_floor` |
| Expander oversmoothing vs. bottleneck slow mode & barbell witnesses | `constantSheaf_cheeger_spectral_gap`, `cheeger_expander_oversmoothing`, `cheeger_bottleneck_slow_mode`, `barbell8_bottleneck_slow_decay`, `weightedBarbell4_conductance_eq` |
