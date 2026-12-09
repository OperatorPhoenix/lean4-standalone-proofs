# Simultaneous Bilinear Two-Ball Quartic Warranties and Shared Tied-Weight Rank-One Edit Geometry

## Problem & Main Results

Certifying that a linear or tied-bilinear score stays above a threshold when both weights and inputs move inside Euclidean balls—or finding the exact minimum Frobenius or rank-one weight edit needed to flip a tied comparison $\langle W q, W d \rangle$—reduces to exact quartic polynomial and secular-equation geometry in real inner-product spaces:

1. **Simultaneous Weight-Ball $\times$ Input-Ball Bilinear Quartic Warranty.**
   - Fixing an input $x$, the worst-case inner product over a weight ball $B(a, s)$ is attained explicitly at $a - s\,x/\|x\|$ (`row_ball_minimizer`, `row_ball_threshold_iff`).
   - Letting both $x \in B(x_0, r)$ and $w \in B(a, s)$ vary simultaneously in any inner-product space of dimension $\ge 2$, the universal inequality $\forall x \in B(x_0, r), \forall w \in B(a, s), c \le \langle w, x \rangle$ reduces identically to a 1D orthogonal-slice lower envelope (`two_ball_threshold_iff_slice`), a radical-free signed quartic polynomial test (`two_ball_threshold_iff_quartic`), and a raw Gram-coordinate rational test (`two_ball_threshold_iff_gram`).
   - For concentric unit-centered balls, the exact attained minimum exhibits a sharp positivity transition at $2 r^2 < 1$ (`common_unit_minimum`, `common_unit_positive_iff`). General strict simultaneous two-ball positivity is characterized by a tangent supporting-plane condition (`tangent_cone_iff`) and the symmetric three-inequality rational Gram criterion
     $$0 < P, \qquad 0 < L, \qquad 4 r^2 s^2 G < L^2$$
     (`strict_sign_iff_gram`).

2. **Tied-Weight Frobenius Comparison Radius, Nearest Tie Uniqueness, and Secular Distance.**
   - For a shared linear map $W : E \to \mathbb{R}^m$ (such as tied Q/K attention or a shared readout), the quadratic comparison $\langle W q, W d \rangle > 0$ survives every perturbation of Frobenius norm $< \rho$ if and only if
     $$2 \rho < \|M(q + d)\| - \|M(q - d)\|$$
     (`strict_comparison_radius`), with exact attained minimum Frobenius tie cost (`nearest_tie`), realization inside a rank-$\le 2$ span (`two_direction_tie`), raw Gram quartic equivalence (`raw_gram_iff`), and uniqueness of the minimal-energy boundary tie (`nearest_tie_unique`).
   - For any prescribed tied score $\langle W q, W d \rangle = c$ with nonzero sum/difference axes, a unique secular Lagrange multiplier exists strictly between its spectral poles (`unique_multiplier`), yielding the exact least squared Frobenius displacement (`target_distance`).

3. **Shared Rank-One Edit Separation and Unique Interior Axis Allocation.**
   - Whenever $M(q - d)$ and $M(q + d)$ are linearly independent, every shared rank-one edit at the unrestricted Frobenius tie radius keeps $\langle W q, W d \rangle$ strictly positive (`rank_one_positive_at_boundary`), witnessed explicitly by a planar example whose rank-one tie radius $1/2$ strictly exceeds its unrestricted Frobenius tie radius $2/5$ (`planted_rank_one_radius`).
   - All shared rank-one edits are characterized by a 1D budget-allocation quartic Gram criterion (`rank_one_quartic_gram`, `operator_rank_one_score`, `rank_one_threshold_iff`). Any nonzero cross-Gram coupling $k > 0$ forces a unique strictly interior axis-budget allocation $z \in (0, l)$ (`unique_interior_allocation`) and strictly lowers the global floor (`strict_cross_gram_floor`).

## How the Proof Works

In the two-ball certification problem, expanding $x = t e + w_\perp$ along the unit axis $e = a/\|a\|$ turns the weight-ball infimum into $\|a\| t - s \sqrt{t^2 + \|w_\perp\|^2}$. Because $s \ge 0$, minimizing over the transverse coordinate $\|w_\perp\|$ pushes it to the upper boundary of the slice disk $\sqrt{r^2 - (t - \mu)^2} + \beta$, collapsing the arbitrary-dimensional optimization to a 1D function of $t$ whose global sign condition clears square roots into a radical-free quartic polynomial in the Gram entries $(\|a\|^2, \|x_0\|^2, \langle a, x_0 \rangle, r^2, s^2)$.

For tied comparisons, the polarization identity $4 \langle W q, W d \rangle = \|W(q+d)\|^2 - \|W(q-d)\|^2$ decouples the problem along the sum and difference vectors $u_+ = q + d$ and $u_- = q - d$: minimizing $\|E\|_F^2$ subject to $\| (M+E) u_+ \| = \| (M+E) u_- \|$ achieves its exact optimum by contracting $M u_+$ and expanding $M u_-$ along their own directions, which requires rank $2$ whenever $M u_+$ and $M u_-$ are linearly independent—explaining why every rank-one edit must pay strictly more Frobenius norm to reach a tie.

**Worked separation witnesses.**
- *Rank-one vs. unrestricted Frobenius tie radius (`planted_rank_one_radius`):* on a planar diagonal read bank with orthogonal sum/difference images, the unrestricted rank-2 tie occurs at Frobenius radius $\rho_{\mathrm{Frob}} = 2/5$, whereas every rank-one shared perturbation stays strictly positive up to $\rho_{\mathrm{rank1}} = 1/2 > 2/5$.
- *Concentric unit-ball transition (`common_unit_positive_iff`):* for $a = x_0$ with $\|a\| = 1$ and shared radius $r$, simultaneous positivity across $B(a, r) \times B(a, r)$ holds if and only if $2 r^2 < 1$, failing immediately at $r = 1/\sqrt{2}$ when orthogonal antipodal displacements meet at right angles.

## Prior Art & Exact Scope

- **Perturbation and secular-equation geometry:** G. W. Stewart & J.-g. Sun (*Matrix Perturbation Theory*, 1990); J. Moré & D. C. Sorensen (*SIAM J. Sci. Stat. Comput.* 4(3), 1983); W. Gander, G. H. Golub & U. von Matt (*LAA* 114/115, 1989).
- **Provenance:** `Exact Sharpening / Boundary Counterexample` + `Mechanization of Known Theorem`.
- **Exact scope:** Simultaneous two-ball theorems require $\dim V \ge 2$ (existence of a unit vector orthogonal to the center axis). Tied-weight theorems certify exact quadratic inner products $\langle W q, W d \rangle$ of a single shared linear map $W$ over exact real arithmetic (`ℝ`) without composing through downstream nonlinearities; `target_distance` assumes nonzero sum and difference image axes.

## Research Context

Pure theoretical and structural formalization (no empirical model run); developed to generalize single-ball normalized readout certification to simultaneous weight-ball $\times$ input-ball bilinear sign tests (radical-free quartic equivalence) and to determine exact quartic comparison radii, secular distances, and unique Frobenius-norm allocations under shared rank-one weight edits.

## Map to the Lean File

All declarations live in [BilinearTwoBallWarrantyAndTiedRankOneEdits.lean](./BilinearTwoBallWarrantyAndTiedRankOneEdits.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Row-ball minimizer & simultaneous two-ball slice / quartic / Gram tests | `row_ball_minimizer`, `row_ball_threshold_iff`, `two_ball_threshold_iff_slice`, `two_ball_threshold_iff_quartic`, `two_ball_threshold_iff_gram` |
| Concentric unit-ball $2r^2 < 1$ transition & rational positivity cone | `common_unit_minimum`, `common_unit_positive_iff`, `tangent_cone_iff`, `strict_sign_iff_gram` |
| Tied-weight Frobenius comparison radius, rank-2 tie & boundary uniqueness | `strict_comparison_radius`, `nearest_tie`, `two_direction_tie`, `raw_gram_iff`, `nearest_tie_unique`, `rank_one_positive_at_boundary` |
| Secular Lagrange multiplier uniqueness & exact target-score distance | `unique_multiplier`, `target_distance` |
| Shared rank-one quartic Gram test & $1/2 > 2/5$ separation witness | `rank_one_quartic_gram`, `operator_rank_one_score`, `rank_one_threshold_iff`, `planted_rank_one_radius` |
| Unique interior axis allocation under cross-Gram coupling | `unique_interior_allocation`, `strict_cross_gram_floor` |
