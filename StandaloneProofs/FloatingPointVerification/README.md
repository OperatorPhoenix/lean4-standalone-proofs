# Standalone Floating-Point Verification & Lattice Proofs (`StandaloneProofs/FloatingPointVerification/`)

This directory contains **8 strictly standalone (`import Mathlib` only) Lean 4 modules** formalizing exact IEEE-754 `binary32` signed-rank embeddings, floor-rank Galois connections, Miné octagon closure, Pareto monotone lattice synthesis, Higham summation cancellation sharpness, hardware reduction-tree invariance, `bfloat16` zero-ghost serialization and gauge-breaking argmax reversal, mixed-precision CEGAR certified runtimes, SmoothQuant / $E_8$ quantization geometry, Gauss–Radau / Cauchy memory frontiers, and complex-quadratic (`Quadro`) boundary dynamics, parity depth walls, certified noise balls, and `Q16.16` rounding soundness.

> **Scope & Non-Claims:** Every theorem in this directory is proved unconditionally **within its stated floating-point or lattice model** (`0 sorry`, `0 admit`, exact axioms `{Classical.choice, Quot.sound, propext}`). In particular:
> - `IEEE754Binary32RankAndMonotoneAbstractDomain` and `Binary32OctagonGaloisAndMonotoneLatticeSynthesis` merge `+0.0` and `-0.0` at rank `0`, extend `b32Val` linearly beyond `±maxFiniteRank` (with explicit finite-word predicates restricting to normal/subnormal IEEE-754 words), and model unary monotone / two-variable octagon constraints with exact real transfer functions rather than arbitrary general two-variable floating-point rounding.
> - `HighamFloatCancellationAndReductionTreeInvariance` proves exact sharpness over Higham's order-independent relative-error envelope class (`|flSum - exactSum| ≤ γ ∑ |f_i|`) and explicit parenthesization/FMA reduction trees, alongside bit-exact Dekker/Knuth `TwoSum` error-free transformations (`fp4_fast2sum_needs_order` boundary witness).
> - `QuantizationLatticeSmoothQuantAndE8Parity` proves exact algebraic lattice covering radii ($R_{\mathrm{cov}}^2 \le 1$ for $E_8$ vs. $\mathbb{Z}^8$) and diagonal-gauge minimax optimality rather than end-to-end empirical benchmark perplexity claims.

---

## Index of All 8 Standalone Files

| # | Module | Links | Plain-English Mathematical Summary | Primary Provenance Badge(s) |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `IEEE754Binary32RankAndMonotoneAbstractDomain` | [Guide](./IEEE754Binary32RankAndMonotoneAbstractDomain.md) · [Lean](./IEEE754Binary32RankAndMonotoneAbstractDomain.lean) | Total signed-rank order embedding `b32Val : ℤ → ℝ` for IEEE-754 `binary32`, exact floor-rank Galois adjunction (`GaloisConnection b32Val b32FloorRank`), sound unary monotone abstract domain, RNE tie-to-even parity flip, and the concrete 3-edge real-feasible / `binary32`-infeasible cycle refutation witness on $[1, 1 + \mathrm{ulp}]^2$. | `Exact Sharpening / Boundary Counterexample` + `Mechanization of Known Theorem` |
| 2 | `Binary32OctagonGaloisAndMonotoneLatticeSynthesis` | [Guide](./Binary32OctagonGaloisAndMonotoneLatticeSynthesis.md) · [Lean](./Binary32OctagonGaloisAndMonotoneLatticeSynthesis.lean) | Exact IEEE-754 `binary32` Miné octagon abstract-domain Galois closure, Pareto edge domination and Tarski / Chazan–Miranker chaotic-relaxation greatest fixed-point synthesis with exact infeasibility replay, and integer-grid `firstMax` argmax recovery under bounded rounding cutoff. | `Exact Sharpening / Boundary Counterexample` + `Mechanization of Known Theorem` |
| 3 | `HighamFloatCancellationAndReductionTreeInvariance` | [Guide](./HighamFloatCancellationAndReductionTreeInvariance.md) · [Lean](./HighamFloatCancellationAndReductionTreeInvariance.lean) | Sharp necessary-and-sufficient no-flip threshold over Higham's order-independent summation rounding envelope and its hyperbolic-velocity-addition coupled adversarial+rounding extension (`((ε+γ)/(1+εγ))(2·CS-1) < 1`), balanced `(+c, -c)` `fp32`-safe / `bf16`-breach witness, reduction-tree parenthesization/FMA interval sharpness, sharp $u/(1+u)$ standard model, and Knuth `TwoSum` / `Fast2Sum` error-free transformations. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` |
| 4 | `QuantizationLatticeSmoothQuantAndE8Parity` | [Guide](./QuantizationLatticeSmoothQuantAndE8Parity.md) · [Lean](./QuantizationLatticeSmoothQuantAndE8Parity.lean) | Uniform and equilibrated gauge-centered quantization lattice distortion bounds, SmoothQuant diagonal-scaling minimax optimality for Top-$k$ preservation, Walsh–Hadamard spike suppression, and algebraic $E_8$ root-lattice nested sublattices with exact covering radius $R_{\mathrm{cov}}^2 \le 1$ vs. $\mathbb{Z}^8$. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge` |
| 5 | `MultiStageBinary32CompositionAndBF16ZeroGhost` | [Guide](./MultiStageBinary32CompositionAndBF16ZeroGhost.md) · [Lean](./MultiStageBinary32CompositionAndBF16ZeroGhost.lean) | Multi-stage finite-precision `binary32` fiber composition warranties, exact `bfloat16` (`q(0) = 0`) zero-ghost serialization preservation for disjoint rank-$r$ weight grafts, and ideal-vs-native `binary32` chart-nerve stability and fracture bounds. | `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample` |
| 6 | `QuadratureMemoryFrontiersAndCauchyCertificates` | [Guide](./QuadratureMemoryFrontiersAndCauchyCertificates.md) · [Lean](./QuadratureMemoryFrontiersAndCauchyCertificates.lean) | Exact Cauchy-matrix inverse row certificates, Gauss–Radau / Christoffel quadrature stability frontiers, sharp Hilbert-matrix conditioning memory radii, and joint horizon–precision reciprocal memory frontiers. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` |
| 7 | `GaugeBreakingQuantizationReversalAndMixedPrecisionRuntime` | [Guide](./GaugeBreakingQuantizationReversalAndMixedPrecisionRuntime.md) · [Lean](./GaugeBreakingQuantizationReversalAndMixedPrecisionRuntime.lean) | Exact `bfloat16` gauge-breaking argmax reversal witnesses under real-invariant logit shifts, group-wise vs. global outlier quantization separation, mixed-precision depth assignment, runtime-observable 3-tier certified dispatch, and $G$-equivariant CEGAR semiconjugacy refinement. | `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge` |
| 8 | `ComplexQuadraticBoundaryDynamicsParityAndRounding` | [Guide](./ComplexQuadraticBoundaryDynamicsParityAndRounding.md) · [Lean](./ComplexQuadraticBoundaryDynamicsParityAndRounding.lean) | Real-root unateness proving universal $H \le 2$ XOR/XNOR impossibility for axis-aligned `Quadro` complex-quadratic dynamics and sharp $H = 3$ separation, Mandelbrot escape-radius & Minsky–Papert $H \ge \lceil \log_2 n \rceil$ parity depth wall, certified continuous noise-ball stability vs. zero-margin discontinuity, and exact `Q16.16` (`Int.ediv`) rounding soundness with an explicit decision-flip witness at $1 + 2^{-16}i$. | `Exact Sharpening / Boundary Counterexample` + `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge` |

---

## Verification

From the repository root:

```bash
# Audit all 8 Floating-Point Verification modules (full build + axioms + hygiene + headers)
python -B -O scripts/audit.py StandaloneProofs/FloatingPointVerification

# Compile any individual file directly with warnings-as-errors
lake env lean -DwarningAsError=true StandaloneProofs/FloatingPointVerification/IEEE754Binary32RankAndMonotoneAbstractDomain.lean
```

For full web-verified literature citations (IEEE 754-2019, Higham, Jeannerod–Rump, Dekker/Knuth, Miné, Conway–Sloane, SmoothQuant/QuaRot, Cauchy/Radau/Gautschi) see [`../../docs/PRIOR_ART_02_VERIFICATION_ML_EDITING.md`](../../docs/PRIOR_ART_02_VERIFICATION_ML_EDITING.md) (Families 1–6 & 26).
