# Cyclic Carry Group Cohomology, CSP Polymorphism Barriers, and Tseitin Local Blindness

## Problem & Main Results

Local consistency, linear-programming relaxations, and abelian quotients all fail to detect global obstructions when nonabelian commutators, lack of algebraic polymorphisms, or parity coboundaries intervene. This file unites six discrete cohomological and combinatorial obstruction mechanisms:

1. **Cyclic carry 2-cocycle and odd-prime Heisenberg abelian blindness.** The wrap-around carry cocycle `carry z i j` over $\mathbb{Z}/n\mathbb{Z}$ is a normalized 2-cocycle that neutralizes (equivalently, splits its central extension) if and only if $z$ has an $n$-th root in $G$ (`neutralizable_iff_root`, `splitting_iff_neutralizable`). Over the Heisenberg group $\mathrm{Heis}(\mathbb{Z}/p\mathbb{Z})$ for any odd prime $p$, every element satisfies $g^p = 1$ (`Heisenberg.pow_prime`), so the central carry cannot be neutralized—yet every homomorphism into any abelian group kills the commutator and splits the carry (`Heisenberg.all_abelian_shadows_split`, `nonsplit_with_split_abelian_images`). Subgroups reflect carries under retractions and coprime-index normal embeddings (`reflects_of_normal_coprime`), with sharp enlargement at index $m + 2$.

2. **CSP presheaf polymorphisms and the 6-way Schaefer barrier.** Any local relation polymorphism lifts automatically to global sections (`globalSections_closed_under_polymorphism`), instantiating majority closure for 2-SAT and affine Mal'tsev closure for 3-XOR-SAT. By contrast, `1-in-3-SAT` simultaneously refutes all six tractable Schaefer polymorphisms (`oneInThree_complete_schaefer_barrier`: $0$-valid, $1$-valid, $\mathrm{AND}$, $\mathrm{OR}$, every ternary majority, and every ternary Mal'tsev operation).

3. **Tetrahedron `1-in-3-SAT` mirage and Tseitin $(|V|-1)$ local blindness.** On the 4-vertex tetrahedron, `1-in-3-SAT` is simultaneously pairwise 2-consistent, real $[0, 1]^4$-LP feasible at $(\frac{1}{3}, \frac{1}{3}, \frac{1}{3}, \frac{1}{3})$, and $\mathbb{F}_2$-parity feasible at $(1, 1, 1, 1)$, yet has empty discrete global sections (`tetrahedron_lp_zmod2_mirage_vs_unsat`). For Tseitin graph-parity systems, the $\mathbb{F}_2$ handshaking identity $\sum_v \text{parity}(v) = 0$ makes odd total charge globally unsatisfiable (`tseitin_odd_charge_unsat`), while spanning-tree leaf peeling proves every proper subset omitting one vertex is $100\%$ satisfiable (`tseitin_proper_subset_satisfiable`).

4. **Selected-nerve $H^2$ isomorphism, projective $C_2$ GLU witness, and transducer quotients.** Degree-two local-coefficient selected-nerve cohomology $Z^2/B^2$ on $\mathrm{SingleObj}\,G^{\mathrm{op}}$ is canonically isomorphic to Mathlib's `groupCohomology.H2` (`selectedNerveH2_mulEquiv_groupCohomologyH2`). A cocycle-twisted groupoid transport has no cartesian section if and only if its $H^2$ class is nonzero (`cocycleTwisted_no_cartesianSection_iff_H2_ne_zero`), witnessed by a projective $C_2$ ($\pm 1$) gauge flip realized on a concrete 2-neuron gated MLP (`signedSwap2_projective_cocycle`, `signedSwap2_gluWrite_invariant`). Finally, deterministic transducers embed functorially into deterministic systems, identifying bounded depth equivalence with `fullTrace` (`transducer_futureEquivalent_iff_fullTrace`).

## How the Proof Works

In the Heisenberg group of upper-triangular $3 \times 3$ matrices over $\mathbb{Z}/p\mathbb{Z}$ ($p$ odd), the closed-form power formula gives $(a, b, c)^p = (p a, p b, p c + \binom{p}{2} a b) = (0, 0, 0)$ because $p \mid \binom{p}{2}$ for every odd prime $p$. Hence $x^p z = 1$ has no solution for the nontrivial central element $z = (0, 0, 1)$, proving non-neutralizability. Yet $z$ is the commutator $[(1,0,0), (0,1,0)]$, so every group homomorphism into an abelian group maps $z \mapsto 1$, splitting the pushforward extension everywhere.

For Tseitin local blindness (`tseitin_spanning_tree_delete_root_satisfiable`), given a spanning tree rooted at $r$, assigning edges inductively from leaves toward $r$ matches every non-root vertex's target parity uniquely, dumping the entire odd charge discrepancy onto the omitted root $r$.

**Concrete worked witnesses:**
- **Tetrahedron `1-in-3-SAT` mirage (`tetrahedron_lp_zmod2_mirage_vs_unsat`):** Four Boolean variables $x_0, x_1, x_2, x_3$ constrained by all four 3-variable clauses $x_i + x_j + x_k = 1$ satisfy pairwise consistency, real LP relaxation ($x_i = 1/3$), and mod-2 parity ($x_i = 1$), yet summing all four integer equations forces $3(x_0+x_1+x_2+x_3) = 4$, which has no integer solution.
- **Projective $C_2$ 2-neuron GLU realization (`signedSwap2_projective_cocycle`, `signedSwap2_gluWrite_invariant`):** The $2 \times 2$ signed swap matrix $R = \begin{psmallmatrix} 0 & -1 \\ 1 & 0 \end{psmallmatrix}$ satisfies $R^2 = -I_2$ (nontrivial projective $C_2$ 2-cocycle in $H^2(C_2, \{\pm 1\})$) while leaving the 2-neuron antipodal GLU write identically invariant.

## Prior Art & Exact Scope

**Attribution.** Tseitin parity contradictions and proof-complexity resolution bounds stem from Tseitin (1968), Cook & Reckhow (*J. Symbolic Logic* 1979), Urquhart (*J. ACM* 1987), and Ben-Sasson & Wigderson (*J. ACM* 2001). CSP polymorphism barriers and sheaf contextuality follow Schaefer (*STOC* 1978), Jeavons, Cohen & Gyssens (*J. ACM* 1997), Abramsky et al. (*CSL* 2015), Bulatov (*FOCS* 2017), and Zhuk (*J. ACM* 2020). Group cohomology $H^2$ and coalgebraic behavioral quotients follow Eilenberg & MacLane (*Ann. Math.* 1947), Grothendieck (1959–1960), Moore (1956), and Rutten (*Theor. Comput. Sci.* 2000).

**Exact scope.** Parts I–II treat cyclic carry 2-cocycles and central extensions over `Multiplicative (Fin n)`, not arbitrary non-cyclic extensions or $H^n$ ($n \ge 3$). Parts III–IV prove the algebraic polymorphism barrier on `1-in-3-SAT`, the tetrahedron relaxation gap, and $(|V|-1)$ Tseitin local satisfiability; they do not formalize the full NP-completeness reduction of Schaefer's dichotomy or resolution proof-length lower bounds. Part V fixes a one-object base `SingleObj Gᵐᵒᵖ` with commutative band $A$, and Part VI treats deterministic transducers.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to characterize non-split cyclic carry 2-cocycle extensions missed by every abelian quotient, sheaf-cohomological CSP polymorphism walls (such as 1-in-3 SAT vs. $\mathbb{Z}/2\mathbb{Z}$ LP mirages), and Tseitin local-blindness proof-complexity obstructions, while supplying the cohomological carry bridge connecting arithmetic carry cocycles to nonabelian gauge obstructions.

## Map to the Lean File

All results are mechanized in [CyclicCarryCohomologySheafCSPAndTseitinBlindness.lean](./CyclicCarryCohomologySheafCSPAndTseitinBlindness.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Cyclic carry 2-cocycle, root criterion & Heisenberg abelian blindness | `carry_cocycle`, `neutralizable_iff_root`, `Heisenberg.pow_prime`, `Heisenberg.all_abelian_shadows_split`, `splitting_iff_neutralizable`, `nonsplit_with_split_abelian_images` |
| Coprime-index normal reflection & sharp centralizing enlargement | `reflects_all_carries_iff`, `reflects_of_retraction`, `reflects_of_normal_coprime`, `sharp_centralizing_enlargement` |
| CSP polymorphisms, 6-way Schaefer barrier & tetrahedron mirage | `globalSections_closed_under_polymorphism`, `twoSat_globalSections_closed_under_maj3`, `parity3_globalSections_closed_under_maltsev3`, `oneInThree_complete_schaefer_barrier`, `tetrahedron_pairwise_2consistent`, `tetrahedron_lp_zmod2_mirage_vs_unsat` |
| Tseitin odd-charge refutation & $(|V|-1)$ local satisfiability | `tseitin_coboundary_sum_zero`, `tseitin_odd_charge_unsat`, `tseitin_spanning_tree_delete_root_satisfiable`, `tseitin_proper_subset_satisfiable` |
| Selected-nerve $H^2$ isomorphism & projective $C_2$ GLU witness | `selectedNerveH2_mulEquiv_groupCohomologyH2`, `cocycleTwisted_obstructed_iff_H2_ne_zero`, `cocycleTwisted_no_cartesianSection_iff_H2_ne_zero`, `projectiveC2_no_cartesianSection`, `projectiveC2Split_nonempty_cartesianSection`, `signedSwap2_projective_cocycle`, `signedSwap2_gluWrite_invariant` |
| Functorial transducer-to-system behavioral quotient embedding | `ofTransducerHom_comp`, `transducer_depthRelation_iff_bounded_fullTrace`, `transducer_futureEquivalent_iff_fullTrace`, `transducer_crystalQuotient_eq_iff_fullTrace` |
