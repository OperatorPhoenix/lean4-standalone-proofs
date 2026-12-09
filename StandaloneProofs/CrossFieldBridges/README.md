# Standalone Cross-Field Bridges & Tensor Asymptotic Spectrum Proofs (`StandaloneProofs/CrossFieldBridges/`)

This directory contains **7 strictly standalone (`import Mathlib` only) Lean 4 modules** formalizing Strassen tensor complexity and Euclidean asymptotic spectra, Berlekamp–Graver Eventown and Minsky–Papert Boolean Walsh–Fourier walls, Boolean-cube minimax proper-order approximation, unequal per-corner tolerance contact, and pairwise sign-certificate obstructions, Lawvere fixed-point diagonalization and performative equilibrium pitchforks, discrete-cent Eisenberg–Noe financial clearing lattices, POMDP quantitative opacity, mobile sensor barrier-coverage corridors, and cellular-sheaf institutional belief gluing / governance algebra.

> **Scope & Non-Claims:** Every theorem in this directory formalizes a clean, self-contained mathematical core (`0 sorry`, `0 admit`, exact axioms `{Classical.choice, Quot.sound, propext}`) rather than a full production solver in external engineering domains. In particular, `StrassenTensorComplexityAndEuclideanAsymptoticSpectrum` covers finite-dimensional algebraic restriction, border-rank orbit gaps, and Euclidean asymptotic functionals (without claiming general Positivstellensatz completeness), and `LawvereFixedPointAndPerformativeEquilibriumLimits` formalizes pure Lawvere diagonalization and discrete performative-prediction fixed-point dynamics.

---

## Index of All 7 Standalone Files

| # | Module | Links | Plain-English Mathematical Summary | Primary Provenance Badge(s) |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `StrassenTensorComplexityAndEuclideanAsymptoticSpectrum` | [Guide](./StrassenTensorComplexityAndEuclideanAsymptoticSpectrum.md) · [Lean](./StrassenTensorComplexityAndEuclideanAsymptoticSpectrum.lean) | Strassen tensor restriction preorder, tensor rank vs. border-rank orbit separation (Bini / $W$-tensor / rank-7 witnesses), and Euclidean asymptotic spectrum monotone functionals. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` |
| 2 | `LawvereFixedPointAndPerformativeEquilibriumLimits` | [Guide](./LawvereFixedPointAndPerformativeEquilibriumLimits.md) · [Lean](./LawvereFixedPointAndPerformativeEquilibriumLimits.lean) | Lawvere's fixed-point theorem and diagonal blindspot for embedded self-models, Cantor cardinality walls vs. meta-observer capacity escape, and contractive unique calibrated equilibrium vs. supercritical reflexive pitchfork bifurcation in performative prediction. | `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge` |
| 3 | `DiscreteEisenbergNoeLatticeClearingNetworks` | [Guide](./DiscreteEisenbergNoeLatticeClearingNetworks.md) · [Lean](./DiscreteEisenbergNoeLatticeClearingNetworks.lean) | Tarski greatest-and-least clearing-vector fixed points and discrete-cent Galois lattice transfer for Eisenberg–Noe financial liability networks, systemic default cascades, and monotone comparative statics. | `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample` |
| 4 | `POMDPQuantitativeOpacityAndMobileSensorCorridors` | [Guide](./POMDPQuantitativeOpacityAndMobileSensorCorridors.md) · [Lean](./POMDPQuantitativeOpacityAndMobileSensorCorridors.lean) | Hardware leakage contracts, quantitative opacity and lumpability witnesses for finite-state POMDPs under autoregressive drift, plus mobile sensor barrier-coverage corridor existence and zero-hole drift bounds via Čech nerve homology. | `Conditional Reduction / Cross-Domain Bridge` |
| 5 | `InstitutionalSheafBeliefGluingAndGovernanceAlgebra` | [Guide](./InstitutionalSheafBeliefGluingAndGovernanceAlgebra.md) · [Lean](./InstitutionalSheafBeliefGluingAndGovernanceAlgebra.lean) | Cellular-sheaf $H^1$ institutional belief gluing and $k$-scalar KPI blindness, 5-signal 4-way non-collapsible governance algebra, finite binary de Finetti exchangeability, and Vorob'ev two-marginal / difference-law repair. | `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge` |
| 6 | `EventownDisjunctiveCapCoversAndBooleanFourierWalls` | [Guide](./EventownDisjunctiveCapCoversAndBooleanFourierWalls.md) · [Lean](./EventownDisjunctiveCapCoversAndBooleanFourierWalls.lean) | Berlekamp–Graver Eventown theorem over $\mathbb{F}_2$ ($|\mathcal{F}| \le 2^{\lfloor n/2 \rfloor}$ with sharp paired-even attainment), exact disjunctive monotone cap-cover lower bounds for Boolean parity and fixed-weight functions, and the Minsky–Papert unbounded-weight Walsh–Fourier degree wall. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` |
| 7 | `BooleanCubeMinimaxParityAndPairwiseObstructions` | [Guide](./BooleanCubeMinimaxParityAndPairwiseObstructions.md) · [Lean](./BooleanCubeMinimaxParityAndPairwiseObstructions.lean) | Boolean-cube Möbius inversion, exact uniform minimax proper-order $L^\infty$ error $|\Delta_T(g)| / 2^{|T|}$ with alternating equioscillation, exact unequal per-corner tolerance feasibility (`proper_contact_iff`) and inflation minimax, and additive ($2 \times 2$), pairwise ($2 \times 2 \times 2$), arbitrary-dimension parity, and affine-segment sign-certificate obstructions with sharp attainment witnesses. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` |

---

## Verification

From the repository root:

```bash
# Audit all 7 Cross-Field Bridges modules (full build + axioms + hygiene + headers)
python -B -O scripts/audit.py StandaloneProofs/CrossFieldBridges

# Compile any individual file directly with warnings-as-errors
lake env lean -DwarningAsError=true StandaloneProofs/CrossFieldBridges/StrassenTensorComplexityAndEuclideanAsymptoticSpectrum.lean
```

For full web-verified literature citations (Strassen 1969/1988, Bini 1980, Wigderson–Zuiddam 2023, Lawvere 1969, Perdomo et al. 2020, Eisenberg–Noe 2001, Saboori–Hadjicostis, de Silva–Ghrist 2007, Arrow 1951, Diaconis–Freedman 1980, Hansen–Ghrist) see [`../../docs/PRIOR_ART_03_HODGE_AUTOMATA_TOPOLOGY.md`](../../docs/PRIOR_ART_03_HODGE_AUTOMATA_TOPOLOGY.md) (§§7.14–7.17, 7.19–7.20).
