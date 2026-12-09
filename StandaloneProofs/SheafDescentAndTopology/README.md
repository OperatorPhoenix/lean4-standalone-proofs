# Standalone Sheaf Descent & Combinatorial Topology Proofs (`StandaloneProofs/SheafDescentAndTopology/`)

This directory contains **8 strictly standalone (`import Mathlib` only) Lean 4 modules** formalizing constructive finite Čech effective descent, finite Boolean-frame and clopen-interchange descent, cellular-sheaf $H^1$ gluing obstructions, slice-to-global decision lifting and hyperboloid 2-D quotient / cover-nerve sheaf gluing, finite real simplicial cochain complexes and Eckmann–Hodge Betti numbers, hollow-simplex obstructions, Leray convex-cover nerve completeness, Zaslavsky hyperplane-arrangement capacity walls, constructive Ovchinnikov max-min / tropical ReLU compilers, cyclic-carry / sheaf-CSP / Tseitin proof-complexity blindness walls, and multi-chart tube descent / topological program algebra.

> **Scope & Non-Claims:** Every theorem in this directory is proved unconditionally for **finite covers, finite abstract simplicial complexes over $\mathbb{R}$, finite hyperplane arrangements, and finite piecewise-affine collections** (`0 sorry`, `0 admit`, exact axioms `{Classical.choice, Quot.sound, propext}`). Singular homology of non-triangulable infinite topological spaces and arbitrary Grothendieck sites are outside scope.

---

## Index of All 8 Standalone Files

| # | Module | Links | Plain-English Mathematical Summary | Primary Provenance Badge(s) |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `FiniteCechEffectiveDescentAndGluingObstructionSpine` | [Guide](./FiniteCechEffectiveDescentAndGluingObstructionSpine.md) · [Lean](./FiniteCechEffectiveDescentAndGluingObstructionSpine.lean) | Constructive finite Čech effective descent and overlap-forced gluing, cellular-sheaf $H^1$ gluing obstruction spine, Volk rank-subadditivity bound, nonabelian residual classification, and section-fiber classification. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` |
| 2 | `SimplicialEckmannHodgeBettiAndHollowSimplexObstruction` | [Guide](./SimplicialEckmannHodgeBettiAndHollowSimplexObstruction.md) · [Lean](./SimplicialEckmannHodgeBettiAndHollowSimplexObstruction.lean) | Finite real simplicial cochain complexes $(C^q(K; \mathbb{R}), d_q)$, Eckmann–Hodge Laplacians with exact $\dim(\ker L_q) = \beta_q(K)$ and Euler–Poincaré identity, hollow-simplex boundary $\partial\Delta^{k+1}$ Betti obstruction realized by $k+2$ half-spaces in $\mathbb{R}^{k+1}$, split Mayer–Vietoris loop birth, and Lipschitz margin persistence. | `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge` |
| 3 | `ConvexCoverLerayNerveAndZaslavskyHyperplaneWall` | [Guide](./ConvexCoverLerayNerveAndZaslavskyHyperplaneWall.md) · [Lean](./ConvexCoverLerayNerveAndZaslavskyHyperplaneWall.lean) | Discrete Leray nerve $\pi_0$ bijection and $H^1$ exactness for convex covers (with annulus vs. disk separation), Zaslavsky hyperplane-arrangement region-count capacity wall (including 2D parabola-tangent sharpness), joint nerve completeness, and multi-motif product chart gluing with cross-motif interference guards. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` |
| 4 | `OvchinnikovMaxMinAndTropicalPiecewiseLinearCompiler` | [Guide](./OvchinnikovMaxMinAndTropicalPiecewiseLinearCompiler.md) · [Lean](./OvchinnikovMaxMinAndTropicalPiecewiseLinearCompiler.lean) | Constructive Ovchinnikov (2002) max-min representation theorem for continuous piecewise-affine functions (paired with exact crossing counterexamples and the $\delta = 0$ continuity wall), zero-slab pure-ReLU tropical lattice compiler, chamberwise affine/GLU compilation, and tropical polyhedral regions. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` |
| 5 | `CyclicCarryCohomologySheafCSPAndTseitinBlindness` | [Guide](./CyclicCarryCohomologySheafCSPAndTseitinBlindness.md) · [Lean](./CyclicCarryCohomologySheafCSPAndTseitinBlindness.lean) | Cyclic carry 2-cocycle group extensions, sheaf-cohomological CSP polymorphism obstructions (Schaefer `1-in-3-SAT` tetrahedron LP/$\mathbb{F}_2$ mirage), Tseitin formula $(|V| - 1)$-local blindness walls, and transducer-cohomology bridges. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` |
| 6 | `MultiChartTubeDescentAndTopologicalProgramAlgebra` | [Guide](./MultiChartTubeDescentAndTopologicalProgramAlgebra.md) · [Lean](./MultiChartTubeDescentAndTopologicalProgramAlgebra.lean) | Multi-chart Čech tube descent, compositional topological program algebra, constructive shortest-program synthesis ($< |S|$ steps) with closed dual invariants, semiconjugate quotient-lifted replay, and stabilized fiber-quotient metric holonomy. | `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample` |
| 7 | `FiniteBooleanFrameAndClopenInterchangeDescent` | [Guide](./FiniteBooleanFrameAndClopenInterchangeDescent.md) · [Lean](./FiniteBooleanFrameAndClopenInterchangeDescent.lean) | Finite Boolean-frame descent, marked zero-extended pullbacks, finite Boolean atom patching, independent finite-clopen flag descent, and strict-atlas state-closure / descent interchange. | `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge` |
| 8 | `SliceDecisionLiftingAndHyperboloidGluing` | [Guide](./SliceDecisionLiftingAndHyperboloidGluing.md) · [Lean](./SliceDecisionLiftingAndHyperboloidGluing.lean) | Unconditional affine/continuous slice-to-global decision lifting, 4-corner curl floors, and principal-plane hyperboloid matching paired with the sharp 3-D parabolic-arch counterexample to disconnection lifting; exact biased normalized hyperboloid boundary algebra, 2-D cylindrical behavioral quotient collapse with ball-certificate descent; and cover-nerve cellular-sheaf $H^0/H^1$ gluing, Hodge energy floors, and low-rank edit survival. | `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge` |

---

## Verification

From the repository root:

```bash
# Audit all 8 Sheaf Descent & Topology modules (full build + axioms + hygiene + headers)
python -B -O scripts/audit.py StandaloneProofs/SheafDescentAndTopology

# Compile any individual file directly with warnings-as-errors
lake env lean -DwarningAsError=true StandaloneProofs/SheafDescentAndTopology/SimplicialEckmannHodgeBettiAndHollowSimplexObstruction.lean
```

For full web-verified literature citations (Grothendieck descent, Eckmann 1944, Leray 1945, Zaslavsky 1975, Ovchinnikov 2002, Tseitin 1968, Abramsky–Barbosa–Mansfield, Hansen–Ghrist) see [`../../docs/PRIOR_ART_03_HODGE_AUTOMATA_TOPOLOGY.md`](../../docs/PRIOR_ART_03_HODGE_AUTOMATA_TOPOLOGY.md) (§§7.1–7.6) and [`../../docs/PRIOR_ART_02_VERIFICATION_ML_EDITING.md`](../../docs/PRIOR_ART_02_VERIFICATION_ML_EDITING.md) (Families 6 & 19).
