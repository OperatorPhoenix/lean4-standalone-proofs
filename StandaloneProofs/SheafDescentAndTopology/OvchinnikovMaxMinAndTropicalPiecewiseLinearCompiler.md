# Ovchinnikov Max-Min Representation and Tropical Piecewise-Linear ReLU Compiler

## Problem & Main Results

Every ReLU, LeakyReLU, or Maxout MLP is piecewise affine, and tropical max-affine functions arise as the $\beta \to \infty$ limit of LogSumExp. Which functions admit an exact zero-slab ($\delta = 0$) compilation into a pure-ReLU lattice tree without skip connections, how do flat polyhedral ReLU cells contrast with curved Pre-Norm hyperboloids, and what breaks when a single hidden layer tries to gate a 4-chamber quadrant or compile a discontinuous step?

1. **Tropical max-affine geometry and difference-of-convex (DC) MLP expansions.** Max-affine functions $f(x) = \max_i (\langle w_i, x\rangle + b_i)$ partition space into closed polyhedral greedy cells, have exact global Lipschitz constant $\max_i \|w_i\|$, identify strict Top-$k$ normal-fan cones, and satisfy the LogSumExp sandwich converging as $\beta \to \infty$ (`logSumExp_tendsto_tropicalMaxAffine`). Every 1-hidden-layer ReLU, LeakyReLU, and Maxout MLP admits a constructive global difference-of-convex tropical decomposition $f_+ - f_-$ (`reluMLP_dc_tropical_decomposition`, `leakyReluMLP_dc_tropical_decomposition`, `maxoutMLP_dc_tropical_decomposition`), while depth-$L$ ReLU networks obey the bottleneck-width Zaslavsky activation-pattern ceiling (`reluNet_activation_patterns_le`).

2. **Flat polyhedral ReLU cells vs. curved Pre-Norm hyperboloids.** Closed and strict ReLU sign cells remain convex for every bias (`reluSignCell_convex`), whereas biased Pre-Norm regions with $0 < b < \|w\|\sqrt{D}$ are strictly nonconvex positively curved hyperboloids (`flat_vs_hyperboloid_contrast`, `flat_vs_hyperboloid_contrast_euclidean2`).

3. **Wall-jump cocycle, quadrant-gating obstruction, and antipodal GLU synthesis.** Across every hyperplane wall, a 1-layer ReLU network's slope and bias jumps are strictly rank-1 (`relu1Layer_wall_slope_jump_rank1`), which blocks any 1-layer axis-aligned ReLU network from realizing the 4-chamber 2D quadrant gate for any biases (`quadrantGate_not_1layer_relu_any_axis_bias`). Clipped ramps compile arbitrary chamberwise-affine functions outside a $\delta$-slab (`chamberRampPatch_compiles_exact_outside_slab`), and $2k$ antipodal-paired bias-free unit-sum GLU neurons compile any rank-$k$ quadratic form exactly (`spectralAntipodalGLU_eq_quadratic`).

4. **Ovchinnikov max-min theorem and exact zero-slab pure-ReLU lattice characterization.** Using pure-ReLU realizations of $\mathrm{id}$, $\min$, and $\max$ (`reluMin2_eq_min`, `reluMax2_eq_max`), arbitrary-depth lattice trees compile max-min expressions with $\delta = 0$ and depth-independent $1$-Lipschitz $\ell_\infty$ stability (`evalReLULatticeTree_nonexpansive`). Via the 1D and convex-domain crossing lemma (`crossing_unitInterval`, `ovchinnikov_crossing`), a function on a nonempty convex domain is a continuous selection of finitely many affine pieces **if and only if** it equals a finite max-min pure-ReLU lattice tree (`ovchinnikov_max_min_representation`, `isContinuousAffineSelection_iff_exists_reluLatticeTree`), with boundary counterexamples proving continuity, convexity, finiteness, and both max and min levels are indispensable.

## How the Proof Works

Ovchinnikov's representation constructs, for each ordered pair $(x, y)$ in the convex domain $C$, the index subset $I(x, y) = \{i : f_i(x) \ge f(x) \text{ and } f_i(y) \le f(y)\}$. The 1D crossing lemma (`crossing_unitInterval`) proves $I(x, y)$ is always nonempty by partitioning the segment $[x, y]$ into closed sets $A_i = \{t : f(\gamma(t)) = f_i(\gamma(t))\}$ and walking the transition between the closed sets where $f_i \ge f$ and $f_i \le f$ via connectedness of $[0, 1]$. Taking $h(z) = \max_x \min_{i \in S(x)} f_i(z)$ over the finitely many nonempty subsets $S \subseteq \iota$ satisfying $\forall z, \min_{i \in S} f_i(z) \le f(z)$ matches $f$ identically on $C$. Each binary $\min$ and $\max$ compiles exactly into ReLU gates via $\max(a, b) = b + \operatorname{ReLU}(a - b)$ and $\min(a, b) = a - \operatorname{ReLU}(a - b)$ with zero skip-connection error (`evalReLULatticeTree_eq_exactLattice`).

**Concrete boundary witnesses:**
- **2D quadrant-gate obstruction (`quadrantGate_not_1layer_relu_any_axis_bias`):** In $\mathbb{R}^2$, any 1-layer axis-aligned ReLU network has additive jump along the $x$-axis independent of $y$ and vice versa, so its 2-face jump across $(0,0)$ vanishes identically—contradicting the $+1$ quadrant indicator on $x > 0, y > 0$.
- **Indispensability of continuity, convexity, and both lattice levels (`step_selection_not_reluLatticeTree`, `nonconvex_selection_not_reluLatticeTree`, `clamp_not_maxAffine_not_minAffine`):** A discontinuous step function cannot be realized by any continuous lattice tree; a nonconvex two-component domain allows a continuous selection with no global max-min extension; and the 1D clamp $\min(1, \max(0, x))$ is neither purely max-affine (convex) nor purely min-affine (concave), requiring both lattice levels.

## Prior Art & Exact Scope

**Attribution.** Exact max-min representation of continuous piecewise-linear functions is due to Ovchinnikov (*Beitr. Algebra Geom.* 2002), building on Bartels, Kuntz & Scholtes (*Nonlinear Anal.* 1995) and Tarela & Martínez (*Math. Comput. Modelling* 1999), and linked to ReLU networks by Arora, Basu, Mianjy & Mukherjee (*ICLR* 2018, Theorem 2.1). Hyperplane-arrangement region bounds are due to Zaslavsky (*Mem. AMS* 154, 1975).

**Exact scope.** Zero-slab ($\delta = 0$) pure-ReLU compilation applies strictly to continuous selections of finitely many affine pieces on a nonempty convex domain; discontinuous boundaries require a $\delta > 0$ ramp slab. Canonical Ovchinnikov max-min trees can have up to $2^{|\iota|} - 1$ min-terms in the worst case; no size minimality is claimed. Depth-$L$ bottleneck Zaslavsky bounds upper-bound realizable open activation trajectories without claiming tightness for $L \ge 2$. Spectral antipodal GLU synthesis assumes bias-free unit-sum gates ($\psi(z) + \psi(-z) = 1$).

## Research Context

Motivated by constructive compilation of exact continuous piecewise-linear decision boundaries into zero-slab pure-ReLU tropical max-min trees (Ovchinnikov 2002) vs. $\delta$-slab clipped ReGLU compilers for discontinuous step boundaries, supporting the exact micro-network compilation pipeline benchmarked on `SmolLM2-135M` and `Qwen2.5-0.5B`.

## Map to the Lean File

All results are mechanized in [OvchinnikovMaxMinAndTropicalPiecewiseLinearCompiler.lean](./OvchinnikovMaxMinAndTropicalPiecewiseLinearCompiler.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Tropical max-affine geometry, Lipschitz norm & LogSumExp limit | `tropicalMaxAffine_eq_logit_iff`, `tropicalMaxAffine_lipschitz`, `tropicalMaxAffine_unique_max_iff_topKCone`, `logSumExp_tropicalMaxAffine_sandwich`, `logSumExp_tendsto_tropicalMaxAffine` |
| DC tropical expansions of ReLU / LeakyReLU / Maxout & depth-$L$ Zaslavsky | `reluMLP_dc_tropical_decomposition`, `leakyReluMLP_dc_tropical_decomposition`, `maxoutMLP_dc_tropical_decomposition`, `zaslavsky_region_bound`, `reluNet_activation_patterns_le` |
| Flat ReLU polyhedra vs. curved Pre-Norm hyperboloids | `reluSignCell_convex`, `flat_vs_hyperboloid_contrast`, `flat_vs_hyperboloid_contrast_euclidean2` |
| Wall-jump cocycle, quadrant obstruction, $\delta$-slab ramp & antipodal GLU | `relu1Layer_wall_slope_jump_rank1`, `quadrantGate_not_1layer_relu_any_axis_bias`, `chamberRampPatch_compiles_exact_outside_slab`, `spectralAntipodalGLU_eq_quadratic`, `prenorm_spectralAntipodalGLU_pos_iff` |
| Zero-skip pure-ReLU lattice trees & $\ell_\infty$ nonexpansiveness | `reluMin2_eq_min`, `reluMax2_eq_max`, `evalReLULatticeTree_eq_exactLattice`, `evalReLULatticeTree_nonexpansive`, `ovchinnikov_zero_slab_reluLatticeTree_exact` |
| Ovchinnikov crossing lemma, exact characterization & counterexamples | `crossing_unitInterval`, `ovchinnikov_crossing`, `ovchinnikov_max_min_representation`, `isContinuousAffineSelection_iff_exists_reluLatticeTree`, `step_selection_not_reluLatticeTree`, `nonconvex_selection_not_reluLatticeTree`, `clamp_not_maxAffine_not_minAffine` |
