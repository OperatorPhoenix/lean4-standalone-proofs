# Simplicial Eckmann–Hodge Betti Calculus, Hollow-Simplex Obstruction, and Persistent Nerve Rank

## Problem & Main Results

Euler characteristic $\chi = \sum_q (-1)^q \beta_q$ cancels opposite-parity topological features: adding a 1-dimensional loop ($\beta_1$) and a 2-dimensional cavity ($\beta_2$) simultaneously leaves $\chi$ unchanged. How do we compute exact arbitrary-degree simplicial Betti numbers $\beta_q(K)$, characterize the nerve topology of punctured spheres and neural decision annuli, certify parameter-space persistence of those Betti numbers, and compute persistent nerve ranks under filtrations?

1. **Arbitrary-degree Eckmann–Hodge theorem and Euler–Poincaré.** For any finite abstract simplicial complex $K$ over $\mathbb{R}$, the degree-$q$ combinatorial Hodge Laplacian $L_q = d_{q-1} d_{q-1}^* + d_q^* d_q$ has harmonic kernel dimension equal to the $q$-th Betti number (`hodge_harmonic_finrank_eq_betti`: $\dim \ker L_q = \beta_q(K)$) and satisfies $\chi(K) = \sum_q (-1)^q \beta_q(K)$ (`euler_poincare_betti_identity`), with cones acyclic (`cone_complex_betti_acyclic`).

2. **Hollow-simplex ($\partial \Delta^{k+1}$) obstruction and Euler-proxy failure.** Covering a punctured sphere by $k + 2$ open convex half-space charts produces the hollow-simplex nerve $\partial \Delta^{k+1}$ with exact Betti numbers $\beta_0 = 1$, $\beta_k = 1$, and $\beta_q = 0$ otherwise (`hollowSimplexNerve_betti_exact`, `hollowSphereChart_betti_exact`), invariant under homeomorphisms and contractive residual stacks. Split Mayer–Vietoris produces exact loop birth $\beta_1$ from disconnected overlaps (`mayerVietoris_h1_loop_birth_exact`), and an explicit finite complex proves that Euler characteristic misses simultaneous $\beta_1$ and $\beta_2$ creation (`eulerProxyFailureUnion_eulerChar` vs. `eulerProxyFailureUnion_betti1`, `eulerProxyFailureUnion_betti2`).

3. **Annular $H^1$ decision-cell impossibility vs. degree-2 bilinear and 1-layer ReLU realizations.** A Euclidean annulus is path-connected (`euclidAnnulus_isPathConnected`, so invisible to $\beta_0$) yet nonconvex and $H^1$-obstructed (`annulus_invisible_to_h0_yet_h1_obstructed`), so no linear strict or closed greedy classifier can realize it (`euclidAnnulus_not_strictGreedyCell`). By contrast, a 2-neuron symmetric bilinear MLP realizes the Euclidean annulus exactly (`quadAnnulus_realizes_h1_annulus`), and a 1-layer ReLU network realizes the $\ell_1$ diamond annulus (`diamondAnnulus_complete_h1_theorem`).

4. **White-box margin persistence stability, simplex-attachment dichotomy, and persistent nerve rank.** If a score family has parameter Lipschitz constant $L_\theta$ and positive margin $\eta_0 > 0$ on a cover, every parameter perturbation with $\operatorname{dist}(\theta, \theta_0) < \eta_0 / (2 L_\theta)$ preserves the entire Čech nerve and all Betti numbers (`whitebox_lipschitz_margin_persistence_stability`), with contrapositive margin collapse whenever topology changes (`persistence_stability_contrapositive_margin_collapse`). Attaching one $q$-simplex changes either $\beta_q$ by $+1$ or $\beta_{q-1}$ by $-1$ (`simplex_attachment_betti_dichotomy`), and persistent nerve rank across nested covers obeys exact incidence block-rank formulas (`persistentRank_block`, `cech_persistentRank_le_middle`, `decisionCover_persistentRank`).

## How the Proof Works

On a finite abstract simplicial complex, the cochain coboundary operators satisfy $d_q \circ d_{q-1} = 0$, making $\operatorname{im} d_{q-1}$ orthogonal to $\operatorname{im} d_q^*$ under the standard Euclidean inner product on oriented $q$-simplices. Consequently $\langle L_q \omega, \omega\rangle = \|d_{q-1}^* \omega\|^2 + \|d_q \omega\|^2$, so $\ker L_q = \ker d_{q-1}^* \cap \ker d_q = (\operatorname{im} d_{q-1})^\perp \cap \ker d_q$, whose dimension equals $\dim(\ker d_q / \operatorname{im} d_{q-1}) = \beta_q$ (`hodge_harmonic_finrank_eq_betti`).

For white-box persistence stability, if $|\Delta s_y(x)| \le L_\theta \operatorname{dist}(\theta, \theta_0) < \eta_0 / 2$ uniformly over classes $y$, then every strict winner margin $s_{y^*}(x) - s_y(x) \ge \eta_0$ remains strictly positive after perturbation, locking every cover intersection simplex identically (`cechSimplex_decisionRestrictedCover_iff`) and preserving every simplicial invariant.

**Concrete worked witnesses:**
- **Annular $H^1$ separation (`annulus_invisible_to_h0_yet_h1_obstructed`, `quadAnnulus_realizes_h1_annulus`):** In $\mathbb{R}^2$, an open Euclidean annulus $r_1 < \|x\| < r_2$ cannot be a linear greedy cell (the midpoint of antipodal points falls into the excluded center), has a 4-chart convex cover whose nerve is a hollow 4-cycle ($\chi = 0$, $\beta_1 = 1$), and is realized exactly as a strict winner of two quadratic neurons $\|x\|^2 = x_0^2 + x_1^2$ bounded above and below.
- **Euler-characteristic mirage (`eulerProxyFailurePieceK1_eulerChar`–`eulerProxyFailureUnion_betti1`):** Attaching a bridge complex $K_2$ to $K_1$ leaves $\chi(K_1 \cup K_2)$ blind to concurrent changes in $\beta_1$ and $\beta_2$ that the Eckmann–Hodge Betti spectrum detects immediately.

## Prior Art & Exact Scope

**Attribution.** Arbitrary-degree combinatorial Hodge theory ($\ker L_q \cong H^q(K; \mathbb{R})$) is due to Eckmann (*Comment. Math. Helv.* 1944), with the modern matrix formulation $L_q = d_{q-1} d_{q-1}^* + d_q^* d_q$ synthesized by Lim (*SIAM Review* 2020). Persistent Laplacians and persistent rank invariants follow Mémoli, Wan & Wang (*SIAM J. Math. Data Sci.* 2022). The hollow-simplex $\partial \Delta^{k+1}$ Betti calculation, Euler-proxy failure witness, quadratic/ReLU annular realizations, and white-box Lipschitz persistence stability bounds are proved directly in this file.

**Exact scope.** Results apply to finite abstract simplicial complexes over $\mathbb{R}$ (`Finset (Finset ι)`) and finite-cover Čech nerves; they compute real cohomology / Betti numbers and do not formalize integer torsion homology or singular homology of arbitrary non-triangulable spaces. Parameter persistence stability requires a caller-supplied Lipschitz bound $L_\theta$ and strict margin $\eta_0 > 0$.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to replace fragile Euler-characteristic proxies on decision-region Čech nerves with exact arbitrary-degree simplicial cochain complexes and Eckmann–Hodge Laplacians ($\dim \ker L_q = \beta_q$), proving the $k + 2$ half-space hollow-simplex $\partial\Delta^{k+1}$ Betti obstruction, split Mayer–Vietoris loop birth, and Lipschitz parameter-margin persistence ($\operatorname{dist}(\theta, \theta_0) < \eta_0 / (2 L_\theta)$), verified across $k = 0\text{..}4$ planted simplicial complexes.

## Map to the Lean File

All results are mechanized in [SimplicialEckmannHodgeBettiAndHollowSimplexObstruction.lean](./SimplicialEckmannHodgeBettiAndHollowSimplexObstruction.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Eckmann–Hodge harmonic dimension, Euler–Poincaré & cone acyclicity | `hodgeLaplacian_ker_eq_zero`, `hodgeLaplacian_ker_eq_succ`, `hodge_harmonic_finrank_eq_betti`, `euler_poincare_betti_identity`, `cone_complex_betti_acyclic` |
| Hollow-simplex $\partial\Delta^{k+1}$ Betti numbers & residual-stack invariance | `hollowSimplexNerve_betti_exact`, `hollowSphereChart_betti_exact`, `hollowSimplexNerve_eulerChar`, `hollowSimplexNerve_resStack_invariant`, `hollowShell_S2_eulerChar_two` |
| Annular $H^1$ linear impossibility vs. bilinear & ReLU realizations | `euclidAnnulus_not_strictGreedyCell`, `annulus_invisible_to_h0_yet_h1_obstructed`, `quadAnnulus_realizes_h1_annulus`, `diamondAnnulus_complete_h1_theorem` |
| Mayer–Vietoris loop birth & Euler-characteristic proxy failure | `mayerVietoris_h0_connected_exact`, `mayerVietoris_h1_loop_birth_exact`, `eulerProxyFailureUnion_eulerChar`, `eulerProxyFailureUnion_betti1`, `eulerProxyFailureUnion_betti2` |
| White-box Lipschitz margin persistence stability & non-vacuity | `whitebox_lipschitz_margin_persistence_stability`, `whitebox_compact_basin_persistence_stability`, `persistence_stability_contrapositive_margin_collapse`, `whitebox_persistence_stability_nonvacuous_witness` |
| Simplex-attachment Betti dichotomy & persistent nerve rank | `simplex_attachment_betti_dichotomy`, `betti_spectrum_edit_budget`, `persistentRank_block`, `persistentRank_le_middle_betti`, `cech_persistentRank_le_middle`, `decisionCover_persistentRank` |
