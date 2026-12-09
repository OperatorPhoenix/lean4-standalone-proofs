# Weighted Discrete Hodge Decomposition, Cycle-Holonomy Arbitrage Obstructions, and Conservative–Dissipative Splitting

## Problem & Main Results

On a finite directed multigraph $G = (V, E)$ with positive edge weights $W : E \to \mathbb{R}_{>0}$, an arbitrary edge $1$-cochain $\omega : E \to \mathbb{R}$ fails to be a graph gradient $d_0 \varphi$ whenever its line integral around a closed cycle is nonzero. This unit formalizes weighted discrete Helmholtz–Hodge theory alongside Bellman–Ford / Johnson cost holonomy, Farkas arbitrage duality, and Direct Preference Optimization (DPO) 4-cycle floors:

1. **Discrete Poincaré gluing and weighted Hodge orthogonal decomposition.**
   - A $1$-cochain $\omega$ is exact ($\omega = d_0 \varphi$) if and only if every closed oriented walk has zero circulation (`exact_iff_zero_cycle_residue`), with connected potentials unique up to additive constant (`d0_eq_iff_loadedEquivalent`).
   - Every $1$-cochain splits uniquely into an orthogonal sum $\omega = d_0 \varphi + h$ where $h$ is weighted divergence-free ($\mathrm{wdiv}_W h = 0$), minimizing Dirichlet energy $\|\omega - d_0 \psi\|_W^2$ globally at $\|h\|_W^2$ (`hodge_decomposition`, `hodge_decomposition_unique`, `hodge_min_l2`).
   - Any closed cycle $\gamma$ with nonzero circulation $\oint_\gamma \omega$ enforces simultaneous $L^2$ cycle-resistance and $L^\infty$ worst-edge floors:
     $$\frac{\bigl(\oint_\gamma \omega\bigr)^2}{\sum_{e \in \gamma} W(e)^{-1}} \le \|h\|_W^2, \qquad \frac{\lvert \oint_\gamma \omega \rvert}{\lvert \gamma \rvert} \le \max_{e \in \gamma} \lvert h(e) \rvert$$
     (`cycle_residue_sq_le_resistance_mul_energy`, `cycle_residue_linf_lower`).
   - Harmonic energy is monotone nondecreasing under edge-set refinement (`harmonic_energy_mono_sub`), and on the $2 \times 2$ square 4-cycle exactness is equivalent to additivity and vanishing four-corner residue (`square_additive_iff_exact_iff_zero_residue`, `squareCochain_exact_harmonic_energy`).

2. **Conservative–dissipative potential theorem, suppressed-edge false equilibrium, and Hodge-vs-Johnson gap.**
   - A nonnegative dissipative reweighting $C = d_0 \Phi + D$ ($D \ge 0$) exists if and only if no negative directed cycle exists (`conservative_dissipative_potential_iff`), and fails if and only if a nonnegative Farkas circulation witnesses negative total cost (`no_dissipative_potential_iff_farkas_circulation`).
   - Deleting a single edge $e^*$ from a directed $n$-cycle turns the observed graph into a DAG (`deleted_edge_cycle_is_dag`) admitting an apparent zero-dissipation equilibrium on all $n - 1$ observed edges, forcing the entire cycle holonomy onto $e^*$ and concentrating $n\times$ the minimum Hodge energy on that hidden edge (`suppressed_edge_false_equilibrium`, `suppressed_edge_n_times_energy_concentration`).
   - Every dissipative decomposition satisfies $\|D\|_W^2 \ge \|h\|_W^2$, hitting the Hodge floor if and only if the harmonic part $h$ is everywhere nonnegative (`dissipative_hits_hodge_floor_iff_harmonic_nonneg`); any negative harmonic edge forces a strict Johnson-vs-Hodge gap (`negative_harmonic_edge_forces_strict_dissipative_gap`).
   - Multiplicative no-arbitrage is equivalent to a positive pricing potential (`multiplicative_no_arbitrage_iff_pricing_potential`), Kolmogorov cycle reversibility characterizes detailed balance (`kolmogorov_reversibility_iff_detailed_balance`), and steady-state Schnakenberg entropy production decomposes orthogonally via harmonic flux (`schnakenberg_steady_state_harmonic_entropy_production`).

3. **DPO implicit-reward 4-cycle $L^2$ and $L^\infty$ Hodge floors.**
   - Partition functions cancel identically in DPO log-ratios (`dpo_log_ratio_eq`, `dpo_partition_cancellation`), so DPO four-corner differences and 4-cycle residues recover the implicit-reward circulation directly (`dpo_fourCorner_eq`, `dpo_squareCycle_eq`).
   - Any nonzero 4-cycle residue enforces simultaneous $L^2$ and $L^\infty$ non-additivity floors (`dpo_logRatio_hodge_l2_and_linf_floors`) matching the exact Hodge oscillation (`dpo_hodgeOscillation_eq`).

## How the Proof Works

The weighted Hodge decomposition projects $\omega$ orthogonally onto $\operatorname{im}(d_0)$ inside the finite-dimensional Hilbert space $(E \to \mathbb{R}, \langle\cdot,\cdot\rangle_W)$; discrete integration by parts $\langle d_0 \varphi, \eta \rangle_W = \sum_v \varphi(v)\,\mathrm{wdiv}_W(\eta)(v)$ identifies $(\operatorname{im} d_0)^\perp$ with $\ker(\mathrm{wdiv}_W)$. Applying Cauchy–Schwarz to $\oint_\gamma \omega = \oint_\gamma h = \sum_{e \in \gamma} (W(e)^{-1/2})(W(e)^{1/2} h(e))$ yields the cycle-resistance floor directly. For cost holonomy, constructive Bellman–Ford shortest-path relaxation produces $\Phi$ when no negative cycle exists, while `dissipative_energy_ge_hodge_floor` follows from Pythagorean orthogonality $\|D\|_W^2 = \|h\|_W^2 + \|D - h\|_W^2$ since $D - h \in \operatorname{im}(d_0)$.

**Worked obstruction witnesses.**
- *Checkerboard $2 \times 2$ obstruction:* `checkerboard_no_additive_certificate_via_hodge` shows that any $2 \times 2$ table with nonzero four-corner alternating sum $\Gamma = h_{00} - h_{01} - h_{10} + h_{11}$ has exact harmonic energy $\Gamma^2 / 4$ on uniform edges and admits no additive decomposition $l_i + r_j$.
- *Suppressed-edge $n\times$ concentration:* on a uniform directed $n$-cycle with circulation $\Gamma$, the unconstrained Hodge floor spreads $\Gamma/n$ per edge with total energy $\Gamma^2 / n$. Forcing $D = 0$ on $n - 1$ observed edges concentrates all $\Gamma$ onto the suppressed edge $e^*$ with energy $\Gamma^2 = n \cdot (\Gamma^2/n)$.
- *Strict Hodge-vs-Johnson gap:* `hodge_negative_edge_strict_gap_witness` constructs a graph whose harmonic cochain $h$ has a strictly negative edge entry, forcing every nonnegative Johnson reweighting $D \ge 0$ strictly above $\|h\|_W^2$.

## Prior Art & Exact Scope

- **Combinatorial Hodge theory:** B. Eckmann (*Comment. Math. Helv.* 17, 1944); X. Jiang, L.-H. Lim, Y. Yao & Y. Ye (*Math. Program.* 127(1), 2011); L.-H. Lim (*SIAM Rev.* 62(3), 2020).
- **Shortest-path potentials, arbitrage, and dissipation:** L. R. Ford Jr. (1956); R. Bellman (1958); D. B. Johnson (*J. ACM* 24(1), 1977); R. M. Karp (1978); A. N. Kolmogorov (1936); J. Schnakenberg (*Rev. Mod. Phys.* 48(4), 1976); R. Rafailov et al. (NeurIPS 2023).
- **Provenance:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Exact scope:** Applies to finite directed multigraphs $(V, E)$ with strictly positive edge weights $W$ and real cochains (graph $1$-complexes $\operatorname{im} d_0 \oplus \ker d_0^*$); higher-degree simplicial curl ($q \ge 2$), continuous manifolds, and continuous-time stochastic arbitrage are outside scope.

## Research Context

Motivated by quantifying irreducible non-additivity and context-order non-commutativity in live LLMs via weighted discrete Helmholtz–Hodge cycle residues. On `Mistral-7B-Instruct-v0.3`, multi-turn context-edit non-commutativity ($E_b \circ E_a$ vs. $E_a \circ E_b$) yielded $\mathrm{comm} = -0.6051$ on `fact_override_alpha_beta` (forcing exact $L^2$ harmonic floor $0.09155$ and $L^\infty$ worst-edge floor $0.1513$), while suppressing just the top 2 bilinear-dominant Layer 31 heads ($H_3, H_0$) hid $96.99\%$ of quadratic energy behind an artificially calm observed head roster — directly instantiating the suppressed-edge false-equilibrium theorem.

## Map to the Lean File

All declarations live in [WeightedDiscreteHodgeAndCycleArbitrageObstructions.lean](./WeightedDiscreteHodgeAndCycleArbitrageObstructions.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Discrete Poincaré gluing & connected potential uniqueness | `walkSum_d0`, `exact_iff_zero_cycle_residue`, `d0_eq_iff_loadedEquivalent`, `d0_eq_and_anchor_iff` |
| Weighted Hodge decomposition, optimality & cycle-resistance floors | `inner1_d0_eq_sum_wdiv`, `hodge_decomposition`, `hodge_decomposition_unique`, `hodge_min_l2`, `cycle_residue_sq_le_resistance_mul_energy`, `cycle_residue_linf_lower`, `exact_iff_harmonic_energy_zero` |
| 2×2 square 4-cycle additivity, checkerboard obstruction & refinement | `square_additive_iff_exact_iff_zero_residue`, `squareCochain_exact_harmonic_energy`, `checkerboard_no_additive_certificate_via_hodge`, `harmonic_energy_mono_sub` |
| Bellman–Ford / Farkas cost holonomy & suppressed-edge $n\times$ concentration | `conservative_dissipative_potential_iff`, `no_dissipative_potential_iff_farkas_circulation`, `dissipation_cycle_holonomy_gauge_invariant`, `deleted_edge_cycle_is_dag`, `suppressed_edge_false_equilibrium`, `suppressed_edge_n_times_energy_concentration` |
| Hodge-vs-Johnson gap, FTAP, Kolmogorov reversibility & Schnakenberg EPR | `cbb_iff_dissipative_decomp`, `dissipative_energy_ge_hodge_floor`, `dissipative_hits_hodge_floor_iff_harmonic_nonneg`, `negative_harmonic_edge_forces_strict_dissipative_gap`, `multiplicative_no_arbitrage_iff_pricing_potential`, `kolmogorov_reversibility_iff_detailed_balance`, `schnakenberg_steady_state_harmonic_entropy_production`, `hodge_negative_edge_strict_gap_witness` |
| DPO partition cancellation & 4-cycle $L^2$/$L^\infty$ Hodge floors | `dpo_log_ratio_eq`, `dpo_partition_cancellation`, `dpo_fourCorner_eq`, `dpo_squareCycle_eq`, `dpo_logRatio_hodge_l2_and_linf_floors`, `dpo_hodgeOscillation_eq` |
