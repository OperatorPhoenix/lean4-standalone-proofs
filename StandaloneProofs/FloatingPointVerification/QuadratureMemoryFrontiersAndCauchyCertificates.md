# Gauss–Radau Quadrature, Cauchy Inverse Row Certificates, and Joint Horizon–Precision Memory Frontiers

## Problem & Main Results

Uniform-logit single-needle attention produces the reciprocal trace $f(k) = 1/(k + 1)$ over context steps $k = 0, 1, \dots, H$. How many real state coordinates $n$ does a stationary linear recurrence $h_{k+1} = T h_k$, $y_k = o(h_k)$ need to approximate $1/(k + 1)$ within absolute tolerance $2^{-b}$ or relative tolerance $2^{-b}/(k + 1)$ across horizon $H$? This unit establishes matching lower and upper state-width frontiers up to explicit universal constants:

1. **Sharp Hilbert memory radius and exterior-node Gauss–Radau quadrature.**
   - Every invertible $r \times r$ Hankel minor of a linear recurrence certifies state width $n \ge r$ (`width_ge_of_invertible_block`). For $1/(k + 1)$, the shifted Hilbert matrix $H_{ij} = 1/(i + a + j)$ is nonsingular (`hilbert_det_ne_zero`), and its inverse has exact checkerboard sign pattern (`hilbert_inverse_checkerboard`).
   - On the first $2m + 1$ steps $0 \le k \le 2m$, the exact optimal $\ell_\infty$ approximation error for width-$m$ linear recurrences equals $1 / \mathrm{inverseMass}(m)$:
     - every width-$m$ recurrence incurs error $\ge 1/\mathrm{inverseMass}(m)$ (`some_error_ge_radius`), while
     - a constructive Christoffel / Gauss–Radau quadrature rule on $[0, 1]$ with prescribed exterior node at $-1$ and positive weights (`positive_exterior_rule`, `endpoint_finite_linear_width`) attains exact alternating Chebyshev error $(-1)^k / \mathrm{inverseMass}(m)$.

2. **All-horizon quadratic precision frontier ($\Theta(b^2)$).**
   - Approximating $1/(k + 1)$ uniformly for **all** $k \in \mathbb{N}$ within absolute error $2^{-b}$ requires width $n = \Theta(b^2)$: specifically,
     $$\lfloor b / 48 \rfloor^2 \le \mathrm{minimumAllHorizonWidth}(b) \le (2b + 3)(b + 2) + 1$$
     (`minimum_width_dyadic_bounds`, with a continuous-tolerance bracket in `width_bounds_at_tolerance`).

3. **Joint finite-horizon absolute and relative memory frontiers.**
   - On a finite horizon $0 \le k \le H$ at absolute dyadic tolerance $2^{-b}$, matching Cauchy-inverse rectangular lower bounds and dyadic panel-halving upper bounds bracket the minimum linear state width around `frontierScale b H`:
     $$\mathrm{frontierScale}(b, H) \le 4 \cdot \mathrm{minimumAbsoluteWidth}(b, H), \qquad \mathrm{minimumAbsoluteWidth}(b, H) \le 5000 \cdot \mathrm{frontierScale}(b, H)$$
     (`joint_absolute_width`), attained already by positive stable exponential modes (`positive_joint_frontier`).
   - Under relative tolerance $\lvert y_k - \frac{1}{k+1} \rvert \le \frac{2^{-b}}{k+1}$ ($b > 0$) on $0 \le k \le H$, matching scaled Cauchy-inverse row certificates and dyadic panel-halving quadrature bracket the minimum width around `relativeScale b H` (growing as $q \log(H/q)$ with $q = \min(\lfloor b/48 \rfloor, \lfloor H/16 \rfloor)$):
     $$\mathrm{relativeScale}(b, H) \le 6 \cdot \mathrm{minimumDyadicRelativeWidth}(b, H), \qquad \mathrm{minimumDyadicRelativeWidth}(b, H) \le 3000 \cdot \mathrm{relativeScale}(b, H)$$
     (`joint_relative_width`), extended to every real relative tolerance $\delta \in (0, 1/2]$ in `real_relative_width`.

## How the Proof Works

**Upper bounds (positive exponential sums via quadrature).** Because $1/(k + 1) = \int_0^1 t^k \, dt$, any $n$-node quadrature rule $\sum_{j=1}^n w_j r_j^k$ with nodes $r_j \in (0, 1)$ and weights $w_j > 0$ is realized by a diagonal width-$n$ linear recurrence. Partitioning $[0, 1]$ into dyadic geometric panels near $1$ (`rightMap`, `moment_halves`, `panel_envelope`) and applying Gauss–Radau quadrature on each panel halves moment errors geometrically, achieving root-exponential accuracy on single panels (`positive_modes_root_exponential`) and matching both the finite-horizon absolute and relative scales (`joint_horizon_precision_upper`, `joint_relative_upper`). Carathéodory compression (`compress_positive_moments`) trims excess positive nodes cleanly.

**Lower bounds (Cauchy inverse row certificates).** Every linear recurrence of width $n < r$ has a singular $r \times r$ Hankel block on any choice of integer prefix/suffix sample nodes. Evaluating $1/(k + 1)$ on a sparse rectangular grid of integer Cauchy nodes produces a Cauchy matrix $C_{ij} = 1/(x_i + y_j)$ whose explicit inverse entries (`cauchy_inverse_abs`) are bounded in $\ell_1$ row mass by explicit product ratios (`cauchy_inverse_mass_bound`, `scaled_inverse_row_certificate`). If an approximation has error strictly smaller than the reciprocal of every inverse row's weighted $\ell_1$ norm (`det_ne_of_row_budgets`), the perturbed Hankel block stays nonsingular, forcing state width $n \ge r$.

**Worked extremal witnesses.**
- *Sharp alternating Hilbert endpoint:* at any width $m$, solving $H_{m+1} u = s$ for the alternating sign vector $s_j = (-1)^j$ produces a strictly alternating-sign solution because $H_{m+1}^{-1}$ is checkerboard-signed (`hilbert_inverse_checkerboard`). Normalizing by $S = \mathrm{inverseMass}(m) = \sum_{i,j} \lvert (H_{m+1}^{-1})_{ij} \rvert$ yields a singular perturbed Hilbert matrix
  $$H_{m+1} - S^{-1} s s^\top$$
  (`boundary_hilbert_singular`), which forces every width-$m$ approximation to err by at least $S^{-1}$ on $\{0, \dots, 2m\}$ while the exterior Gauss–Radau rule hits $\pm S^{-1}$ with exact alternation.
- *Boundary relative-tolerance degeneracies:* at relative tolerance $\delta \ge 1$, the zero state suffices (`one_le_tolerance_width_zero`), whereas at $b = 0$ (strict unit relative error $< 1$) the exact minimum width jumps discontinuously (`zero_bit_width`, `strict_unit_relative_least`).

## Prior Art & Exact Scope

- **Cauchy matrices, orthogonal quadrature, and Hankel realization:** A.-L. Cauchy (*Exercices d'analyse* 2:151–159, 1841); E. B. Christoffel (*Crelle* 55:61–82, 1858); R. Radau (*JMPA* 6:283–336, 1880); L. Kronecker (1881); M. Fliess (*JMPA* 53:197–222, 1974); W. Gautschi (*Orthogonal Polynomials*, OUP, 2004); L. N. Trefethen (*Approximation Theory and Approximation Practice*, SIAM, 2013).
- **Provenance:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Exact scope:** Bounds apply to stationary finite-width real (or positive) linear recurrences approximating $k \mapsto 1/(k + 1)$ on $[0, H]$ or $\mathbb{N}$ under absolute and relative $\ell_\infty$ tolerances. Lower bounds govern linear finite-rank state recurrences via scaled Cauchy/Hilbert nonsingularity and do not apply to nonlinear or input-adaptive memory updates.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to establish sharp lower and upper memory-width frontiers for finite-horizon linear approximations of reciprocal attention kernels $h(k) = 1/(k + 1)$ using Cauchy inverse row certificates, Gauss–Radau quadrature, Hilbert-matrix conditioning radii, and sparse integer Cauchy node grids.

## Map to the Lean File

All declarations live in [QuadratureMemoryFrontiersAndCauchyCertificates.lean](./QuadratureMemoryFrontiersAndCauchyCertificates.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Hankel minor width certificate, Hilbert nonsingularity & checkerboard inverse | `width_ge_of_invertible_block`, `needleOutput_eq`, `hilbert_det_ne_zero`, `hilbert_inverse_checkerboard`, `boundary_hilbert_singular`, `some_error_ge_radius` |
| Christoffel / Gauss–Radau exterior-node rule & root-exponential modes | `interior_roots_of_orthogonal`, `positive_weights_of_radau_moments`, `positive_exterior_rule`, `endpoint_finite_linear_width`, `positive_modes_root_exponential` |
| Dyadic panel-halving absolute & relative upper bounds | `moment_halves`, `panel_envelope`, `joint_horizon_precision_upper`, `joint_relative_upper` |
| Sparse Cauchy inverse bounds & all-horizon $\Theta(b^2)$ precision frontier | `cauchy_inverse_abs`, `cauchy_inverse_mass_bound`, `scaled_inverse_row_certificate`, `width_ge_of_dyadic_precision`, `minimum_width_dyadic_bounds`, `width_bounds_at_tolerance` |
| Joint finite-horizon absolute frontier & Carathéodory compression | `finite_absolute_frontier_lower`, `frontierScale`, `frontier_scale_lower`, `compress_positive_moments`, `positive_joint_frontier`, `joint_absolute_width` |
| Joint finite-horizon relative frontier (dyadic, boundary & arbitrary real $\delta$) | `one_le_tolerance_width_zero`, `det_ne_of_row_budgets`, `relativeScale`, `relative_joint_lower`, `positive_joint_relative_upper`, `joint_relative_width`, `zero_bit_width`, `strict_unit_relative_least`, `real_relative_width` |
