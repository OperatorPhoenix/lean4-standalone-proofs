# Standalone Discrete Hodge Theory & Optimal Transport Proofs (`StandaloneProofs/DiscreteHodgeAndTransport/`)

This directory contains **6 strictly standalone (`import Mathlib` only) Lean 4 modules** formalizing weighted discrete Helmholtz–Hodge decompositions, conservative–dissipative cost holonomy and arbitrage bounds, graph-potential recovery from faulty comparisons & matched oversight/reporting cycle audits, two-sided graph Cheeger inequalities and oversmoothing, Dobrushin Markov contraction and HodgeRank collapse, Sinkhorn–Birkhoff projective contraction, Birkhoff–von Neumann 2D integrality vs. 3D matching fractional vertices, and conductance-weighted chemical reaction network (CRN) Onsager entropy production.

> **Scope & Non-Claims:** Every theorem in this directory is proved unconditionally on **finite weighted graphs, finite Markov kernels, finite coupling polytopes, and finite reaction networks** (`0 sorry`, `0 admit`, exact axioms `{Classical.choice, Quot.sound, propext}`). Continuous Riemannian Hodge theory, infinite-dimensional Monge–Kantorovich duality, and open thermodynamic kinetics outside declared finite networks are outside scope.

---

## Index of All 6 Standalone Files

| # | Module | Links | Plain-English Mathematical Summary | Primary Provenance Badge(s) |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `WeightedDiscreteHodgeAndCycleArbitrageObstructions` | [Guide](./WeightedDiscreteHodgeAndCycleArbitrageObstructions.md) · [Lean](./WeightedDiscreteHodgeAndCycleArbitrageObstructions.lean) | Weighted discrete Helmholtz–Hodge decomposition ($\operatorname{im}(\operatorname{grad}) \oplus_w \ker(\operatorname{div})$), cycle-resistance and cycle-holonomy exactness ($H^1 = 0 \iff$ conservative potential), conservative–dissipative cost holonomy, Hodge-vs-Johnson energy gap, and arbitrage lower bounds from cycle circulation. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` |
| 2 | `GraphCheegerExpansionAndSpectralOversmoothing` | [Guide](./GraphCheegerExpansionAndSpectralOversmoothing.md) · [Lean](./GraphCheegerExpansionAndSpectralOversmoothing.lean) | Two-sided discrete graph Cheeger inequality (both easy and hard halves), algebraic connectivity bounds on Dirichlet energy decay, oversmoothing-vs-bottleneck dichotomy, and spectral cellular sheaf diffusion Chebyshev rates with $H^1$ obstruction energy floors. | `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample` |
| 3 | `DobrushinMarkovContractionAndHodgeRankCollapse` | [Guide](./DobrushinMarkovContractionAndHodgeRankCollapse.md) · [Lean](./DobrushinMarkovContractionAndHodgeRankCollapse.lean) | Dobrushin ergodicity coefficient contraction in total variation, sharp $2 \times 2$ Birkhoff–Dobrushin–Hodge softmax rank-collapse bounds, flat two-face causal transport bridges, and monotone cycle certificates / difference-constraint duality. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge` |
| 4 | `SinkhornOptimalTransportAndBirkhoffIntegralityWall` | [Guide](./SinkhornOptimalTransportAndBirkhoffIntegralityWall.md) · [Lean](./SinkhornOptimalTransportAndBirkhoffIntegralityWall.lean) | Kantorovich–Rubinstein $W_1 = d_{\mathrm{TV}}$, Birkhoff–Hilbert projective metric contraction and squared-Hodge Sinkhorn convergence (including the one-cycle criterion), Birkhoff–von Neumann doubly-stochastic 2D integrality, and an explicit fractional-vertex obstruction wall for 3D axial assignment polytopes. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` |
| 5 | `ConductanceWeightedCRNHodgeAndOnsagerEPR` | [Guide](./ConductanceWeightedCRNHodgeAndOnsagerEPR.md) · [Lean](./ConductanceWeightedCRNHodgeAndOnsagerEPR.lean) | Conductance-weighted chemical reaction network (CRN) Hodge decomposition, Onsager symmetric metric on cycle fluxes, housekeeping entropy production rate (EPR) lower bounds, and cutset-cycle amplification inequalities (with explicit $7\times$ witness). | `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample` |
| 6 | `GraphPotentialRecoveryOversightAndReportingAudits` | [Guide](./GraphPotentialRecoveryOversightAndReportingAudits.md) · [Lean](./GraphPotentialRecoveryOversightAndReportingAudits.lean) | Short-walk and short-cycle exact characterizations of graph-potential recovery from faulty edge comparisons, boxed batch-routing margins, matched and held-out oversight cycle audits, and adaptive / Bayesian / Gibbs reporting audits. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` |

---

## Verification

From the repository root:

```bash
# Audit all 6 Discrete Hodge & Transport modules (full build + axioms + hygiene + headers)
python -B -O scripts/audit.py StandaloneProofs/DiscreteHodgeAndTransport

# Compile any individual file directly with warnings-as-errors
lake env lean -DwarningAsError=true StandaloneProofs/DiscreteHodgeAndTransport/WeightedDiscreteHodgeAndCycleArbitrageObstructions.lean
```

For full web-verified literature citations (Eckmann 1944, Lim 2020, Jiang–Lim–Yao–Ye 2011, Cheeger 1970, Dobrushin 1956, Birkhoff 1957, Sinkhorn 1964, Schnakenberg 1976, Hansen–Ghrist) see [`../../docs/PRIOR_ART_03_HODGE_AUTOMATA_TOPOLOGY.md`](../../docs/PRIOR_ART_03_HODGE_AUTOMATA_TOPOLOGY.md) (§§5.1–5.9).
