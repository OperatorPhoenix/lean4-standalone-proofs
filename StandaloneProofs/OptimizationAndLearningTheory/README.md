# Standalone Optimization & Learning Theory Proofs (`StandaloneProofs/OptimizationAndLearningTheory/`)

This directory contains **9 strictly standalone (`import Mathlib` only) Lean 4 modules** formalizing neural Noether conservation laws and discrete $O(\eta^2)$ drift, Muon spectral-norm steepest descent and Newton–Schulz polar orthogonalization, mirror-descent / natural-gradient duality, finite Donsker–Varadhan & quantized PAC-Bayes / balanced-LoRA Rademacher generalization bounds, KL–Softmax / DPO–Gibbs / InfoNCE duality, certified GRPO trait-selection Doob-martingale attribution and monitor-evasion humps, Chinchilla AM-GM scaling, Edge-of-Stability stochastic noise escape, finite & dynamic Blackwell comparison of experiments, exact Csiszár KL information projection, and Micchelli–Rivlin optimal recovery / Ulam–Rényi corrupted-query complexity.

> **Scope & Non-Claims:** Every theorem in this directory is proved unconditionally within its declared finite-dimensional optimization, finite-probability, or tabular/convex model (`0 sorry`, `0 admit`, exact axioms `{Classical.choice, Quot.sound, propext}`). Continuous-time Noether invariants are explicitly contrasted with $O(\eta^2)$ discrete-step drift; Doob-martingale tokenwise KL attribution assumes declared prefix conditional trait expectations; the 3-class deceptive softmax hump models tabular softmax normalization without shared-feature cross-transfer.

---

## Index of All 9 Standalone Files

| # | Module | Links | Plain-English Mathematical Summary | Primary Provenance Badge(s) |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `NeuralNoetherConservationAndAMGMTrainingDrift` | [Guide](./NeuralNoetherConservationAndAMGMTrainingDrift.md) · [Lean](./NeuralNoetherConservationAndAMGMTrainingDrift.lean) | Continuous-time Noether conservation laws for homogeneous/scale-invariant neural gradient flow, exact discrete $O(\eta^2)$ Noether drift and AM-GM training invariants, and linear-attention in-context regression gradient-descent equivalence. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` |
| 2 | `MuonSpectralSteepestDescentAndNewtonSchulzPolar` | [Guide](./MuonSpectralSteepestDescentAndNewtonSchulzPolar.md) · [Lean](./MuonSpectralSteepestDescentAndNewtonSchulzPolar.lean) | Spectral-norm polar steepest descent (Muon) orthogonal equivariance (with explicit SignSGD $O(2)$ non-equivariance counterexample), Newton–Schulz odd-polynomial polar convergence, $O(\eta^2)$ rectangular LoRA self-balancing cancellation, and Bregman mirror-descent / Hedge / 1-step RLHF duality. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge` |
| 3 | `PACBayesQuantizedGeneralizationAndLoRARademacher` | [Guide](./PACBayesQuantizedGeneralizationAndLoRARademacher.md) · [Lean](./PACBayesQuantizedGeneralizationAndLoRARademacher.lean) | Finite Donsker–Varadhan variational formula, Catoni / McAllester PAC-Bayes generalization bounds, quantized sub-Gaussian compression PAC-Bayes bounds, and balanced-LoRA Rademacher complexity bounds. | `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge` |
| 4 | `KLSoftmaxGibbsDualityAndInfoNCEAlignmentUniformity` | [Guide](./KLSoftmaxGibbsDualityAndInfoNCEAlignmentUniformity.md) · [Lean](./KLSoftmaxGibbsDualityAndInfoNCEAlignmentUniformity.lean) | Legendre–Fenchel KL-regularized Gibbs / RLHF softmax duality, Condorcet / DPO Hodge inconsistency and Pinsker drift bounds, and InfoNCE contrastive alignment–uniformity, Welch floor, and Simplex ETF optimality. | `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge` |
| 5 | `CertifiedTraitSelectionDoobMartingaleAndMonitorHump` | [Guide](./CertifiedTraitSelectionDoobMartingaleAndMonitorHump.md) · [Lean](./CertifiedTraitSelectionDoobMartingaleAndMonitorHump.lean) | Exact finite-group GRPO trait-selection sum rule and $(1 - 1/G)$ centering attenuation, 2nd-order Lipschitz-gradient remainder, prefix Doob-martingale $\Delta M_t$ tokenwise KL attribution ($0$ leak vs. $(L-1)/L$ sequence-uniform leak), 3-class deceptive softmax hump, and fixed-compute RL diversity threshold $M^*$. | `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge` |
| 6 | `ChinchillaScalingEdgeOfStabilityAndBifurcationBarriers` | [Guide](./ChinchillaScalingEdgeOfStabilityAndBifurcationBarriers.md) · [Lean](./ChinchillaScalingEdgeOfStabilityAndBifurcationBarriers.lean) | AM-GM Chinchilla compute-optimal scaling and inference-adjusted over-training shifts, Edge-of-Stability $2/L$ trichotomy and Polyak–Łojasiewicz stochastic noise escape, and training-trajectory topological bifurcation barriers. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge` |
| 7 | `BlackwellExperimentComparisonAndGarblingRecovery` | [Guide](./BlackwellExperimentComparisonAndGarblingRecovery.md) · [Lean](./BlackwellExperimentComparisonAndGarblingRecovery.lean) | Complete finite Blackwell comparison of experiments (garbling iff payoff dominance), two-stage causal, controlled, feedback, and selective-reveal dynamic Blackwell theorems, and binary-decision reversibility of finite garblings. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` |
| 8 | `KLInformationProjectionAndDecisionRadius` | [Guide](./KLInformationProjectionAndDecisionRadius.md) · [Lean](./KLInformationProjectionAndDecisionRadius.lean) | Exact closed-form Csiszár KL information projection onto strict categorical argmax cones, event-comparison half-spaces, and minimum KL cost of prescribing a forced binary greedy path. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` |
| 9 | `OptimalRecoveryMomentDualityAndCorruptedQueries` | [Guide](./OptimalRecoveryMomentDualityAndCorruptedQueries.md) · [Lean](./OptimalRecoveryMomentDualityAndCorruptedQueries.lean) | Micchelli–Rivlin optimal recovery on centrally symmetric convex signal classes, finite moment-matching minimax duality with observation noise, and exact adaptive vs. nonadaptive Ulam–Rényi query complexity with up to $k$ corrupted answers. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` |

---

## Verification

From the repository root:

```bash
# Audit all 9 Optimization & Learning Theory modules (full build + axioms + hygiene + headers)
python -B -O scripts/audit.py StandaloneProofs/OptimizationAndLearningTheory

# Compile any individual file directly with warnings-as-errors
lake env lean -DwarningAsError=true StandaloneProofs/OptimizationAndLearningTheory/MuonSpectralSteepestDescentAndNewtonSchulzPolar.lean
```

For full web-verified literature citations (Tanaka–Kunin 2021, Jordan et al. Muon / Bernstein–Newhouse, McAllester/Catoni/Lotfi et al. ICML 2024, Wang–Isola 2020, Hoffmann et al. 2022, Cohen et al. 2021, Tang–Munos 2025, van der Weij et al. 2026) see [`../../docs/PRIOR_ART_03_HODGE_AUTOMATA_TOPOLOGY.md`](../../docs/PRIOR_ART_03_HODGE_AUTOMATA_TOPOLOGY.md) (§§7.8–7.13).
