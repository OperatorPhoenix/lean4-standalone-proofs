# Sinkhorn Optimal Transport, Squared-Hodge Contraction, and the Birkhoff Integrality Wall

## Problem & Main Results

Entropic optimal transport computes a Gibbs coupling $\pi^*_{ij} = u_i K_{ij} v_j$ ($K_{ij} = e^{-C_{ij}/\varepsilon}$) via iterative Sinkhorn–Knopp row and column scaling, while unregularized discrete assignment lives on the doubly stochastic polytope. This unit formalizes discrete optimal transport duality, squared-Hodge Sinkhorn convergence, and the sharp polyhedral boundary separating 2D integral matching from 3D fractional assignment:

1. **Kantorovich–Rubinstein $W_1 = d_{\mathrm{TV}}$ duality and entropic OT Hodge invariance.**
   - Under the discrete $0\text{–}1$ metric, weak Kantorovich–Rubinstein duality (`kantorovich_rubinstein_weak_duality`) is attained constructively by the maximal coupling, proving $W_1(p, q) = d_{\mathrm{TV}}(p, q)$ (`discrete_transport_ge_tvDist`, `discrete_wasserstein_attained_eq_tvDist`).
   - Entropic OT satisfies an exact Gibbs variational KL surplus identity (`entropicOT_gibbs_surplus_identity`), guaranteeing unique global optimality (`entropicOT_gibbs_unique_min`).
   - Shifting costs by row or column potentials $C_{ij} \mapsto C_{ij} + r_i + c_j$ leaves the Gibbs coupling invariant (`entropicOT_shift_gauge_invariant`), and every 4-corner log-ratio and doubly-centered intrinsic interaction of $\pi^*$ equals $-C/\varepsilon$ up to scaling (`gibbsPlan_fourCorner_eq`, `gibbsPlan_hodgeOscillation_eq`, `gibbsPlan_intrinsicInteraction_eq`).

2. **Sinkhorn Pythagorean KL descent and squared-Hodge Hilbert contraction.**
   - Alternating row and column marginal projections satisfy exact Pythagorean KL identities (`sinkhorn_rowNormalize_pythagorean_kl`, `sinkhorn_colNormalize_pythagorean_kl`, `sinkhorn_full_cycle_pythagorean_kl`).
   - The positive Gibbs kernel $K = \exp(-C/\varepsilon)$ contracts Hilbert's projective metric by $\kappa = \tanh(\Omega(C)/(4\varepsilon))$ (`sinkhorn_kernel_hilbert_contraction`), and Sinkhorn scaling leaves the Dobrushin–Hodge bound invariant (`sinkformer_dobrushin_le_tanh_hodge`).
   - Because diagonal inversion is a Hilbert isometry (`sinkhornRowStep_hilbertDist_eq`, `sinkhornColStep_hilbertDist_eq`), each full row-column Sinkhorn cycle contracts projective distance by $\kappa^2$:
     $$d_H(u^{(t)}, u^*) \le \kappa^{2t}\, d_H(u^{(0)}, u^*), \qquad \kappa = \tanh\!\left(\frac{\Omega(C)}{4\varepsilon}\right)$$
     (`sinkhornCycle_squared_hodge_contraction`), yielding online a-posteriori marginal TV certificates (`sinkhorn_aposteriori_marginal_tv_bound`, `sinkhorn_aposteriori_row_marginal_tv_bound`) and geometric primal coupling TV decay (`sinkhorn_primal_coupling_tv_geometric_rate`).
   - One-cycle exact convergence holds **if and only if** the 4-corner Hodge oscillation $\Omega(C)$ vanishes (`sinkhorn_one_cycle_exact_iff_hodgeOscillation_zero`).

3. **Birkhoff–von Neumann 2D integrality vs. 3D assignment fractional vertex and $8 < 9$ gap.**
   - For every $n$, every extreme point of the $n \times n$ doubly stochastic polytope is a $\{0, 1\}$ permutation matrix (`birkhoff_extreme_point_zero_one`, `zero_one_doublyStochastic_eq_permMatrix`).
   - In 3D, integrality fails already at $n = 3$: the explicit $3 \times 3 \times 3$ planar triply stochastic tensor `cruseHalfVertex` with entries in $\{0, \frac{1}{2}, 1\}$ is uniquely determined on its support, forms a fractional extreme point (`threeDim_birkhoff_fractional_extreme_point`), and exhibits a strict LP relaxation integrality gap $8 < 9$ (`cruseHalfVertex_integrality_gap_eight_lt_nine`).

## How the Proof Works

In entropic OT, minimizing $\langle C, \pi \rangle + \varepsilon\,\mathrm{KL}(\pi \| p \otimes q)$ over couplings $\pi$ differs from $\varepsilon\,\mathrm{KL}(\pi \| \pi^*)$ by a constant independent of $\pi$ because $\log \pi^*_{ij} = \log u_i + \log v_j - C_{ij}/\varepsilon$ and marginal constraints fix $\sum_{i,j} \pi_{ij}(\log u_i + \log v_j)$. For Sinkhorn contraction, one full cycle applies
$$v^{(t+1)} = \frac{q}{K^\top u^{(t)}}, \qquad u^{(t+1)} = \frac{p}{K v^{(t+1)}}.$$
Because entrywise reciprocation and positive diagonal multiplication preserve Hilbert's projective metric $d_H(x, y) = \log(\max_i(x_i/y_i) / \min_i(x_i/y_i))$, applying Birkhoff–Bushell contraction twice (once for $K^\top$, once for $K$) squares the contraction factor to $\kappa^2$. When $\Omega(C) = 0$, the cost splits additively as $C_{ij} = r_i + c_j$, so $K$ has rank $1$ and one normalization step already produces the exact product coupling $p \otimes q$.

For Birkhoff–von Neumann in 2D, any non-integral doubly stochastic matrix contains a fractional entry in $(0, 1)$, whose alternating bipartite walk closes into a simple even cycle; perturbing $\pm \delta$ around that cycle writes the matrix as a nontrivial midpoint of two doubly stochastic matrices, contradicting extremality.

**Worked 3D integrality counterexample (`cruseHalfVertex`).**
- On $\mathrm{Fin}\,3 \times \mathrm{Fin}\,3 \times \mathrm{Fin}\,3$, placing entries $1$ and $\frac{1}{2}$ on a rigid 3-index support gives a planar triply stochastic tensor whose linear system on its support has a unique solution (`cruseHalfVertex_unique_on_support`), making it an extreme vertex despite fractional $\frac{1}{2}$ entries.
- Scoring each zero-support entry by $1$ and support entries by $0$ gives cost $0$ at `cruseHalfVertex` versus strict integer-matching gap $8 < 9$ (`cruseHalfVertex_integrality_gap_eight_lt_nine`).

## Prior Art & Exact Scope

- **Optimal transport and Sinkhorn convergence:** L. V. Kantorovich & G. Sh. Rubinstein (1958); R. Sinkhorn (*Ann. Math. Stat.* 35(2), 1964); J. Franklin & J. Lorenz (*LAA* 114–115, 1989); M. Cuturi (NeurIPS 2013); G. Peyré & M. Cuturi (*Found. Trends Mach. Learn.* 11(5–6), 2019).
- **2D vs. 3D assignment polytopes:** G. Birkhoff (1946); J. von Neumann (1953); J. Csima (1970); R. M. Karp (1972); A. B. Cruse (1975).
- **Provenance:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Exact scope:** Applies to finite discrete state spaces with strictly positive marginals $p, q > 0$ and finite real cost matrices ($K > 0$). Continuous measures, sparse zero-entry kernels, log-domain floating-point underflow, and computational NP-hardness reductions (`3DM`) are outside scope.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to unify Kantorovich–Rubinstein duality ($W_1 = d_{\mathrm{TV}}$), squared-Hodge Sinkhorn–Knopp projective contraction ($\kappa^{2t}$ with exact one-cycle convergence if and only if $2 \times 2$ cross-ratio oscillation vanishes), and the exact polyhedral wall separating 2D Birkhoff–von Neumann permutation integrality from 3D triply stochastic fractional $\{0, \frac{1}{2}\}$ extreme points (integrality gap $8 < 9$).

## Map to the Lean File

All declarations live in [SinkhornOptimalTransportAndBirkhoffIntegralityWall.lean](./SinkhornOptimalTransportAndBirkhoffIntegralityWall.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Kantorovich–Rubinstein $W_1 = d_{\mathrm{TV}}$ & entropic OT Gibbs uniqueness | `kantorovich_rubinstein_weak_duality`, `discrete_wasserstein_attained_eq_tvDist`, `entropicOT_gibbs_surplus_identity`, `entropicOT_gibbs_unique_min`, `entropicOT_shift_gauge_invariant`, `gibbsPlan_hodgeOscillation_eq` |
| Sinkhorn Pythagorean KL descent & Hilbert projective contraction | `sinkhorn_rowNormalize_pythagorean_kl`, `sinkhorn_colNormalize_pythagorean_kl`, `sinkhorn_full_cycle_pythagorean_kl`, `sinkhorn_kernel_hilbert_contraction`, `sinkformer_dobrushin_le_tanh_hodge` |
| Squared-Hodge $\kappa^{2t}$ rate, online TV certificates & 1-cycle criterion | `sinkhornRowStep_hilbertDist_eq`, `sinkhornCycle_squared_hodge_contraction`, `sinkhorn_aposteriori_marginal_tv_bound`, `sinkhorn_primal_coupling_tv_geometric_rate`, `sinkhorn_one_cycle_exact_iff_hodgeOscillation_zero` |
| Birkhoff–von Neumann 2D integrality vs. 3D fractional vertex & $8 < 9$ gap | `birkhoff_extreme_point_zero_one`, `zero_one_doublyStochastic_eq_permMatrix`, `cruseHalfVertex`, `cruseHalfVertex_unique_on_support`, `threeDim_birkhoff_fractional_extreme_point`, `cruseHalfVertex_integrality_gap_eight_lt_nine` |
