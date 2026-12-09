# Standalone Automata, Observability & Sequence Dynamics Proofs (`StandaloneProofs/AutomataAndObservability/`)

This directory contains **8 strictly standalone (`import Mathlib` only) Lean 4 modules** formalizing coalgebraic bisimulation / Myhill–Nerode minimization, Kalman observability and Hankel realization, state-space model (SSM / LRU) stability and Gated DeltaNet Householder contraction, observability & action-support balls, Chain-of-Thought parity breakthroughs & sharp trajectory TV, finite-state and continuous/nonlinear attention memory widths & temperature probes, sharp Fannes–Audenaert / Zhang Shannon entropy continuity moduli, speculative decoding maximal coupling, and diffusion score-SDE / Tweedie–Euler discretization walls.

> **Scope & Non-Claims:** Every theorem in this directory is proved unconditionally within its declared deterministic/stochastic transition, linear-system, or discrete-time diffusion model (`0 sorry`, `0 admit`, exact axioms `{Classical.choice, Quot.sound, propext}`). Continuous-time Itô stochastic calculus and empirical language-model perplexity benchmarks are outside scope.

---

## Index of All 8 Standalone Files

| # | Module | Links | Plain-English Mathematical Summary | Primary Provenance Badge(s) |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `CoalgebraicBisimulationAndObservabilityQuotient` | [Guide](./CoalgebraicBisimulationAndObservabilityQuotient.md) · [Lean](./CoalgebraicBisimulationAndObservabilityQuotient.lean) | Terminal coarsest future-equivalence (Myhill–Nerode / coalgebraic bisimulation) reflector, exponential product horizon gap over Moore's $N - 1$ bound, continuous-state Kalman observability minimization, and finite/switched Hankel realization certificates. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge` |
| 2 | `StateSpaceModelsDeltaNetHouseholderAndExpressivity` | [Guide](./StateSpaceModelsDeltaNetHouseholderAndExpressivity.md) · [Lean](./StateSpaceModelsDeltaNetHouseholderAndExpressivity.lean) | Complex-rotation SSM / LRU stability and $\sqrt{1 - r^2}$ normalization, Gated DeltaNet / DeltaProduct generalized Householder reflection contraction ($\|I - \beta k k^\top\|_2 \le 1$), online Kaczmarz in-context regression Pythagorean descent, reduced-Krylov rank walls, and two-way SSM-vs-Transformer finite-state separation. | `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample` |
| 3 | `AttentionFiniteStateMemoryAndSoftmaxRankWidths` | [Guide](./AttentionFiniteStateMemoryAndSoftmaxRankWidths.md) · [Lean](./AttentionFiniteStateMemoryAndSoftmaxRankWidths.lean) | Exact finite-state and Kronecker/Fliess Hankel rank characterizations of uniform and Softmax attention memory, exact mean-state complexity budgets, and Softmax affine / query-width separation theorems. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` |
| 4 | `SharpEntropyContinuityAndSpeculativeDecodingCoupling` | [Guide](./SharpEntropyContinuityAndSpeculativeDecodingCoupling.md) · [Lean](./SharpEntropyContinuityAndSpeculativeDecodingCoupling.lean) | Sharp Fannes–Audenaert / Zhang / Ho–Yeung Shannon entropy continuity moduli in total variation (including exact breakdown past $1 - 1/m$), exact maximal-coupling acceptance law and Pareto frontier for speculative decoding, stochastic coupling-reset rollouts, and Blackwell–QIF response quotients. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge` |
| 5 | `DiffusionScoreSDEGeometryAndTweedieEulerWall` | [Guide](./DiffusionScoreSDEGeometryAndTweedieEulerWall.md) · [Lean](./DiffusionScoreSDEGeometryAndTweedieEulerWall.lean) | Diffusion and flow-matching score geometry, Tweedie–Fisher covariance identity, exact 2-mode Score–Euler fold-wall counterexample, behavioral attractor/motif algebra, and dynamical commitment kinematics. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` |
| 6 | `ChainOfThoughtParityAndSharpTrajectoryVariation` | [Guide](./ChainOfThoughtParityAndSharpTrajectoryVariation.md) · [Lean](./ChainOfThoughtParityAndSharpTrajectoryVariation.lean) | Constant-width 1-bit Chain-of-Thought computing $n$-bit parity (breaking the quadratic/bilinear degree wall), 1-bit dyadic bisection exponential decision-cell amplification, exact nonlinear $1 - \prod(1 - \delta_t)$ autoregressive trajectory TV attainment, and Bhattacharyya-vs-Softmax $1/\cosh$ affinity. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge` |
| 7 | `DeltaNetObservabilityActionSupportAndJointMemory` | [Guide](./DeltaNetObservabilityActionSupportAndJointMemory.md) · [Lean](./DeltaNetObservabilityActionSupportAndJointMemory.lean) | Exact attainable output balls, shortest distinguishing future routes (sharp at every query rank), finite-controller observability, and joint-memory Gram feasibility for native Gated DeltaNet. | `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge` |
| 8 | `NonlinearAttentionMemoryIntervalsAndTemperatureProbes` | [Guide](./NonlinearAttentionMemoryIntervalsAndTemperatureProbes.md) · [Lean](./NonlinearAttentionMemoryIntervalsAndTemperatureProbes.lean) | Continuous Cantor-set and interval attention memory universality, sharp $H + 1$ stochastic state counts for odd binary-mean horizons, token-count-independent sparse Softmax memory, nonlinear encoder obstructions, temperature-probe complexity, and multichannel Hankel frontiers. | `Exact Sharpening / Boundary Counterexample` + `Mechanization of Known Theorem` |

---

## Verification

From the repository root:

```bash
# Audit all 8 Automata & Observability modules (full build + axioms + hygiene + headers)
python -B -O scripts/audit.py StandaloneProofs/AutomataAndObservability

# Compile any individual file directly with warnings-as-errors
lake env lean -DwarningAsError=true StandaloneProofs/AutomataAndObservability/CoalgebraicBisimulationAndObservabilityQuotient.lean
```

For full web-verified literature citations (Myhill 1957, Nerode 1958, Moore 1956, Kalman 1960, Kronecker 1881, Fliess 1974, Orvieto et al. 2023, Yang et al. Gated DeltaNet, Zhang 2007, Ho–Yeung 2010, Leviathan et al. 2023, Tweedie/Efron) see [`../../docs/PRIOR_ART_03_HODGE_AUTOMATA_TOPOLOGY.md`](../../docs/PRIOR_ART_03_HODGE_AUTOMATA_TOPOLOGY.md) (§§6.1–6.2, 6.4–6.6, 6.8–6.10) and [`../../docs/PRIOR_ART_02_VERIFICATION_ML_EDITING.md`](../../docs/PRIOR_ART_02_VERIFICATION_ML_EDITING.md) (Family 28).
