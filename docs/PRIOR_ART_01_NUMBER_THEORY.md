# Prior Art & Literature Attribution — Number Theory (14 Files)

Public prior-art attribution and scope notes for all 14 standalone Lean 4 modules in `StandaloneProofs/NumberTheory/`. This arithmetic branch was developed at the tail end of the broader ML/verification program, partly motivated by inspecting Levent Alpöge's public proof-free `statements_only.tar.gz` Lean 4 statement packet; each module distinguishes which theorems model that public interface versus independent algebraic, spectral, or analytic results. See also [REFERENCES.bib](../REFERENCES.bib) and [THEOREM_INDEX.md](./THEOREM_INDEX.md).

## Provenance Categories

- **Mechanization of Known Theorem** — Formalization of an established mathematical, numerical-analysis, or machine-learning theorem, credited to its original authors.
- **Exact Sharpening / Boundary Counterexample** — Tightens a known bound to a necessary-and-sufficient (iff) characterization, sharpens constants, or exhibits a constructive boundary counterexample showing where a hypothesis cannot be dropped.
- **Conditional Reduction / Cross-Domain Bridge** — Reduces a neural, verification, or systems problem algebraically to an exact classical invariant, or connects two formal domains under explicit hypotheses.
- **No Prior Art Found (with exact search queries checked)** — Formulation for which targeted literature searches found no published equivalent; exact search queries are recorded alongside the unit.

---

## Number Theory (StandaloneProofs/NumberTheory/, 14 files)

### 1. [BrandtIsotropicFlagAndGaloisWronskianHolonomy](../StandaloneProofs/NumberTheory/BrandtIsotropicFlagAndGaloisWronskianHolonomy.lean) ([Guide](../StandaloneProofs/NumberTheory/BrandtIsotropicFlagAndGaloisWronskianHolonomy.md))

**Topic:** Brandt Isotropic-Jordan Flags, Weighted Adjugate Divisibility, Galois–Frobenius Wronskians, Discrete Square Holonomy & Cyclotomic Habiro Resonance

**Prior Art & Attribution**

- **Quaternion Brandt Matrices, Congruences & Quantum Ergodicity Context:** H. Brandt (1943),
  *Zur Zahlentheorie der Quaternionen*, Jber. DMV 53, 23–57; M. Eichler (1955), *Zur
  Zahlentheorie der Quaternionen-Algebren*, J. Reine Angew. Math. 195, 127–151; J.-L. Waldspurger
  (1981), *J. Math. Pures Appl.* 60, 375–484; B. H. Gross (1987), *Heights and the special values
  of $L$-series*, CMS Conf. Proc. 7, 115–187; K. A. Ribet (1990), *Invent. Math.* 100, 431–476;
  Z. Rudnick & P. Sarnak (1994), *The Behaviour of Eigenstates of Arithmetic Hyperbolic Manifolds*,
  Commun. Math. Phys. 161, 195–213.
  Provenance: **Mechanization of Known Theorem** (contextual framework).
- **Mod-`q` Isotropic-Jordan Flag, Weighted Adjugate-Trace Divisibility, Crest/IPR Sandwich &
  Kronecker Perron Leakage:**
  Provenance: **Exact Sharpening / Boundary Counterexample** (**No Prior Art Found** for the
  weighted adjugate-trace divisibility and simultaneous isotropic Jordan-flag theorems under query
  `"Brandt matrix" "isotropic" "Jordan" OR "adjugate" "trace" divisibility`).
- **Habiro Ring, `q`-Prismatic Context & Higham Summation Conditioning:** K. Habiro (2004),
  *Cyclotomic completions of polynomial rings*, Publ. RIMS 40(4), 1127–1146; P. Scholze (2017),
  *Canonical $q$-deformations in arithmetic geometry*, Ann. Fac. Sci. Toulouse 26(5), 1163–1192;
  N. J. Higham (2002), *Accuracy and Stability of Numerical Algorithms*, 2nd ed., SIAM.
  Provenance: **Mechanization of Known Theorem** (base `q`-integer, Frobenius, and summation
  conditioning identities).
- **Horizontal Arakelov Shtuka & Diophantine Interface Attribution:** The `HorizontalArakelovShtuka`
  admissibility interface, `CanonicalLe` switch analysis, and conditional linear-`abc` transfer
  model formal interfaces in **Levent Alpöge's** public Lean 4 archive `statements_only.tar.gz`
  (December 7, 2026). Provenance: **Conditional Reduction / Cross-Domain Bridge**.
- **CM Galois–Frobenius Wronskian Collapse, Brahmagupta Global Norm & Reduced Habiro–Wronskian
  Cyclotomic Floor (`‖Q̃_{a,b}‖₁ > c / √2`) + Higham Cancellation Flip:**
  Provenance: **Exact Sharpening / Boundary Counterexample**.

**Scope & Non-Claims**

- Every linear-algebra, weighted self-adjoint, discrete square-holonomy, CM Galois–Frobenius
  Wronskian, and cyclotomic Habiro–Wronskian theorem in this file is **unconditional** within its
  explicitly stated algebraic or analytic hypotheses.
- **No unconditional proof of Frey's degree conjecture, Quantum Unique Ergodicity, Effective
  Mordell, or the `abc` conjecture over `ℚ` is claimed or proved here.**
- While Part I–II is motivated by Brandt matrices of definite quaternion algebras, this file does
  **not** construct quaternion orders, Eichler–Selberg trace formulas, or subconvexity bounds for
  automorphic `L`-functions.
- In Part III, `cm_galois_wronskian_inert_ramified_collapse_and_shtuka_inhabitation` collapses
  only inert and ramified prime ideals (never split primes where `σ(𝔭) ≠ 𝔭`), and the cubic
  Siegel irrationality bound is strictly **conditional** on an explicit linear `abc` hypothesis.

### 2. [DiophantineBootstrapBelyiAndEffectiveRoth](../StandaloneProofs/NumberTheory/DiophantineBootstrapBelyiAndEffectiveRoth.lean) ([Guide](../StandaloneProofs/NumberTheory/DiophantineBootstrapBelyiAndEffectiveRoth.md))

**Topic:** Diophantine Bootstrap: Constructive Belyi Folding, Bombieri–Belyi Rational `abc ⇒ EffectiveRoth`, Kummer Pole Cancellation & `|T|`-Free Frame-Bucketed Subspace/Ridout

**Prior Art & Attribution**

- **Diophantine Conjectures & Classical Reductions:** D. Masser (1985) and J. Oesterlé (1988,
  *Séminaire Bourbaki* Exp. 694) on the `abc` conjecture; G. V. Belyi (1979/1980, *Math. USSR-Izv.*);
  K. Roth (1955, *Mathematika* 2, 1–20); D. Ridout (1957, *Mathematika* 4); W. M. Schmidt (1972,
  *Ann. Math.* 96); H. P. Schlickewei (1977); J.-H. Evertse & H. P. Schlickewei (2002); P. Vojta
  (1987, *LNM 1239*); G. Faltings (1991, *Ann. Math.* 133); N. D. Elkies (1991, *IMRN* 1991(7),
  99–109); E. Bombieri (1994, ETH Zürich Preprint, *Roth's theorem and the abc-conjecture*);
  A. Granville & T. J. Tucker (2002, *Notices AMS* 49(10), 1224–1231).
  Provenance: **Mechanization of Known Theorem** / **Conditional Reduction / Cross-Domain Bridge**.
- **Interface Attribution (Levent Alpöge):** The formal bootstrap interfaces (`AbcInequalityRationals`,
  `EffectiveRoth`, `|T|`-free `EffectiveSubspace`, `SlopeTwoExplicit`, and constant-scaling
  signatures) model and analyze the public Lean 4 statement interfaces released by **Levent Alpöge**
  (`statements_only.tar.gz`, December 7, 2026). All equivalences and transfers are proved
  conditionally taking those statements as explicit `Prop` hypotheses; nothing here duplicates or
  claims to supply Alpöge's forthcoming proofs.
- **Bounded-Multiplicity Subspace Saving Ceiling & Frame-Bucketing Analysis:** Provenance:
  **Exact Sharpening / Boundary Counterexample** / **Conditional Reduction / Cross-Domain Bridge**.

**Scope & Non-Claims**

- **No unconditional proof of the `abc` conjecture over `ℚ`, Effective Roth, Effective Ridout,
  Effective Subspace, or Effective Mordell over `ℚ` is claimed or proved here.**
- Every Diophantine bound in this file is strictly **conditional**: it assumes an explicit `abc`
  or `|T|`-free Subspace inequality as a Lean `Prop` parameter and derives the stated consequence
  (or proves an unconditional algebraic identity/obstruction such as Belyi folding ramification,
  Kummer valuation cancellation, hypercube Rademacher moments, or the bounded-multiplicity saving
  ceiling).

### 3. [EffectiveSubspaceAbcAndTropicalHeightEquivalence](../StandaloneProofs/NumberTheory/EffectiveSubspaceAbcAndTropicalHeightEquivalence.lean) ([Guide](../StandaloneProofs/NumberTheory/EffectiveSubspaceAbcAndTropicalHeightEquivalence.md))

**Topic:** `|T|`-Free `EffectiveSubspace ⇒ Effective abc`, Arakelov–Tropical Height Sandwich & Cyclotomic Schreier Ramanujan–Cheeger Duality

**Prior Art & Attribution**

- **Diophantine Subspace Theorem & `abc` Equivalences:** D. Masser (1985) and J. Oesterlé (1988,
  *Séminaire Bourbaki* Exp. 694); W. M. Schmidt (1972, *Ann. Math.* 96); H. P. Schlickewei (1977);
  J.-H. Evertse & H. P. Schlickewei (2002); P. Vojta (1987, *LNM 1239*); N. D. Elkies (1991,
  *IMRN*); E. Bombieri (1994, ETH Zürich Preprint); A. Granville & T. J. Tucker (2002,
  *Notices AMS*). Provenance: **Mechanization of Known Theorem** / **Conditional Reduction /
  Cross-Domain Bridge**.
- **Interface Attribution (Levent Alpöge):** The `|T|`-free `EffectiveSubspace` interface at
  `(r = 2, R = 3)` analyzed in Part I models the public Lean 4 statement interface released by
  **Levent Alpöge** (`statements_only.tar.gz`, December 7, 2026), clarifying the exact equivalence
  between `|T|`-free effective Subspace bounds and effective linear `abc` (as opposed to the
  classical `|T|`-dependent Schmidt–Schlickewei Subspace Theorem). Every implication takes the
  Subspace bound explicitly as a `Prop` hypothesis.
- **Arakelov / Fubini–Study–Weil Height Sandwich & Discrete Cheeger–Ramanujan Duality:** Standard
  archimedean local height comparison (`L^p` / Fubini–Study vs. Weil `L^∞`), J. Cheeger (1970)
  and N. Alon & V. D. Milman (1985) discrete Cheeger conductance–spectral gap inequality, and
  finite-level cyclotomic Hecke / Schreier operators on `L²(ZMod N)`. Provenance: **Mechanization
  of Known Theorem** / **Conditional Reduction / Cross-Domain Bridge**.

**Scope & Non-Claims**

- **No unconditional proof of the `abc` conjecture over `ℚ`, Effective Subspace, Effective Roth,
  or Effective Mordell over `ℚ` is claimed or proved here.**
- `t_free_effective_subspace_r2_R3_implies_effective_abc` is strictly a **conditional** theorem:
  it assumes an explicit `|T|`-free `EffectiveSubspace` hypothesis as a Lean `Prop` parameter and
  derives effective linear `abc`.
- All product-formula identities, Arakelov–tropical height sandwiches, weighted-graph Cheeger
  bounds, and cyclotomic Schreier–Hecke Dirichlet identities are unconditional algebraic/analytic
  theorems over finite sets and finite graphs.

### 4. [FiniteRayHeckeTraceLiConverseAndSelbergSieve](../StandaloneProofs/NumberTheory/FiniteRayHeckeTraceLiConverseAndSelbergSieve.lean) ([Guide](../StandaloneProofs/NumberTheory/FiniteRayHeckeTraceLiConverseAndSelbergSieve.md))

**Topic:** Finite-Ray Hecke Spectral Trace Formula, Exact Converse of Li's Positivity Criterion, and Selberg Upper-Bound Sieve Quadratic Form

**Prior Art & Attribution**

- **Finite-Ray Tridiagonal Hecke Matrix & Chebyshev Sine Spectral Trace Formula:** Classical
  discrete sine-wave diagonalization of tridiagonal Toeplitz / Chebyshev matrices; Hecke operator
  context from E. Hecke (1937), *Über Modulfunktionen und die Dirichletschen Reihen mit Eulerscher
  Produktentwicklung*, Math. Ann. 114, and H. Petersson (1939). Provenance: **Mechanization of
  Known Theorem**.
- **Li's Positivity Criterion (Forward & Converse Biconditional):** X.-J. Li (1997), *The
  positivity of a sequence of numbers and the Riemann hypothesis*, J. Number Theory 65(2),
  325–333; E. Bombieri & J. C. Lagarias (1999), *Complements to Li's criterion for the Riemann
  hypothesis*, J. Number Theory 77(2), 274–287. Provenance: **Mechanization of Known Theorem**.
- **Selberg Upper-Bound Sieve Quadratic Form:** A. Selberg (1947), *On an elementary method in
  the theory of primes*, Norske Vid. Selsk. Forh. (Selberg's $\Lambda^2$ upper-bound sieve).
  Provenance: **Mechanization of Known Theorem**.

**Scope & Non-Claims**

- Every theorem in this file is unconditional over finite matrices, finite sums, and complex
  numbers.
- **No claim of the Riemann Hypothesis, ERH, or Ramanujan–Petersson for classical cusp forms:**
  - `rayHeckeMat q R` is the finite `R × R` truncated single-prime ray matrix (formal tridiagonal
    shift operator), **not** a Hecke operator acting on classical hyperbolic cusp forms
    $S_k(\Gamma_0(N))$ with the hyperbolic Petersson integral.
  - Li's biconditional `liCoeff_symmetric_pair_iff_critical_line` is proved for **finite symmetric
    pairs** `{ρ, 1 - ρ}` (and finite sums thereof), **not** connected to the infinite zero multiset
    of $\zeta(s)$ or any automorphic $L$-function.
  - No unconditional proof of the `abc` conjecture over `ℚ` or any open sieve conjecture is claimed.

### 5. [HabiroHankelBergmanDualityAndNewtonTheta](../StandaloneProofs/NumberTheory/HabiroHankelBergmanDualityAndNewtonTheta.lean) ([Guide](../StandaloneProofs/NumberTheory/HabiroHankelBergmanDualityAndNewtonTheta.md))

**Topic:** Habiro–Hecke Catalan–Hankel Infinite Rank, 2D Bergman/Jensen Duality, Weil–Guinand Positivity Pencils, Height-`h` Newton–Theta Amplification, Twisted-Lattice Synthesis, and Big Witt `abc` Obstructions

**Prior Art & Attribution**

- **Habiro–Hecke Algebra, Catalan–Hankel Determinant & Weighted-Automata Hankel Rank:**
  E. Hecke (1937, *Math. Ann.* 114); H. Petersson (1939); classical Catalan–Hankel determinant
  `det(C_{i+j}) = 1`; J. W. Carlyle & A. Paz (1971) / M. Fliess (1974) weighted-automata Hankel
  realization (see S. Kiefer, arXiv:2009.01217). Provenance: **Mechanization of Known Theorem**
  (classical determinant and Hankel realization width bound) and **Exact Sharpening / Boundary
  Counterexample** (**No Prior Art Found** under query
  `"Habiro" "Hecke" "Petersson" OR "q-Frobenius Wronskian" OR "Habiro shtuka"`) for the
  infinite-Hankel-rank non-realizability of the formal `ℤ[q]` Habiro–Hecke shtuka.
- **2D Bergman / Cauchy / Pluricanonical Jensen Duality & Formal-Disc Interfaces:**
  J.-B. Bost (2001, *Publ. Math. IHÉS* 93, 161–221; 2020, *Prog. Math.* 334, Birkhäuser);
  J. Milnor (1958, *Comment. Math. Helv.* 32); J. W. Wood (1971, *Comment. Math. Helv.* 46).
  The `HeightLe ⇒ FormsLe` pluricanonical duality structure models interfaces in **Levent Alpöge's**
  public Lean 4 `statements_only.tar.gz` (`Arithmetic.MilnorWood` / `SharpMordellConjecture`,
  December 7, 2026). Provenance: **Mechanization of Known Theorem** / **Conditional Reduction /
  Cross-Domain Bridge**.
- **Weil Explicit-Formula Positivity & Finsler's Lemma:** A. Weil (1952), *Sur les "formules
  explicites" de la théorie des nombres premiers*, Comm. Sém. Math. Univ. Lund, 252–265;
  P. Finsler (1937), *Über das Vorkommen definiter und semidefiniter Formen in Scharen
  quadratischer Formen*, Comment. Math. Helv. 9, 188–192. Provenance: **Mechanization of Known
  Theorem** / **Conditional Reduction / Cross-Domain Bridge**.
- **Formal-Group Newton Polygons, Twisted-Lattice Reductions, Big Witt Defects & Obstructions:**
  J. Lubin & J. Tate (1965), *Formal complex multiplication in local fields*, Ann. Math. (2) 81,
  380–387; A. Weil (1948, Castelnuovo–Severi); P. Vojta (1987, *LNM* 1239); G. Faltings (1991,
  *Ann. Math.* 133); D. Coppersmith (1997, *J. Cryptology* 10, 233–260); A. Langer (2003,
  *Proc. LMS* 86(2), 358–396); J. Borger (2009, *Lambda-rings and the field with one element*,
  arXiv:0906.3146). Twisted-lattice `star_inequality`, `HasNormalForm`, level-`2ℓ` modular-curve
  reductions, `(n + 1)^6 L^5` exponent laws, and `HorizontalArakelovShtuka` / `AbsoluteShtukaDatum`
  admissibility structures model and analyze interfaces in **Levent Alpöge's** public Lean 4
  `statements_only.tar.gz` (December 7, 2026). Provenance: **Mechanization of Known Theorem**,
  **Conditional Reduction / Cross-Domain Bridge**, and **Exact Sharpening / Boundary Counterexample**
  (height-2 vs. height-1 Newton separation at `k = p m`, Borger cancellation sharpness, and
  Coppersmith trivial-power infiltration).

**Scope & Non-Claims**

- Every theorem in this file is unconditionally proved within its stated algebraic, analytic,
  or abstract Arakelov hypotheses, using only `[Classical.choice, Quot.sound, propext]`.
- The finite-node Weil quadratic form (`weilQuadForm`) is formalized on finite complex node sets
  and does **not** connect to the infinite zero multiset of `ζ(s)` or prove the Riemann Hypothesis
  or ERH.
- The `HorizontalArakelovShtuka` and `AbsoluteShtukaDatum` slope bounds are strictly **conditional**
  on the abstract `IsProductFormulaAdmissible` or strict contraction gap `1 + β < λ` hypotheses.
- This file does **not** claim an unconditional proof of the `abc` conjecture over `ℚ`, Effective
  Roth, Effective Subspace, Effective Mordell, or Sharp Mordell.

### 6. [HabiroHeckeSpectrumSatoTateAndLiPositivity](../StandaloneProofs/NumberTheory/HabiroHeckeSpectrumSatoTateAndLiPositivity.lean) ([Guide](../StandaloneProofs/NumberTheory/HabiroHeckeSpectrumSatoTateAndLiPositivity.md))

**Topic:** Habiro–Hecke Operator Algebra, Sato–Tate Catalan Moments, Operator-Norm Sharpness, Cyclotomic Dirichlet–Gauss Spectra, and Li Positivity

**Prior Art & Attribution**

- **Hecke Operators, Petersson Structure & Ramanujan–Sato–Tate Context:** E. Hecke (1937),
  *Über Modulfunktionen und die Dirichletschen Reihen mit Eulerscher Produktentwicklung*,
  Math. Ann. 114, 1–28 & 316–351; H. Petersson (1939); R. A. Rankin (1939) and A. Selberg (1940);
  P. Deligne (1974), *La conjecture de Weil : I*, Publ. Math. IHÉS 43, 273–307; T. Barnet-Lamb,
  D. Geraghty, M. Harris & R. Taylor (2011), *A family of Calabi–Yau varieties and potential
  automorphy II*, Publ. RIMS 47(1), 29–98; classical discrete sine-wave Chebyshev diagonalization
  and Ballot/Catalan moment identities. Provenance: **Mechanization of Known Theorem** for the
  classical Hecke algebra, Chebyshev/Ballot, and Dirichlet–Gauss sum identities.
- **Li's Positivity Criterion & Cayley Critical-Line Equivalence:** X.-J. Li (1997), *The
  positivity of a sequence of numbers and the Riemann hypothesis*, J. Number Theory 65(2),
  325–333; E. Bombieri & J. C. Lagarias (1999), *Complements to Li's criterion for the Riemann
  hypothesis*, J. Number Theory 77(2), 274–287. Provenance: **Mechanization of Known Theorem**.
- **Classical Dirichlet Characters & Gauss Sums:** P. G. L. Dirichlet (1837) and classical
  analytic number theory (`|G(χ)|² = p` for nontrivial characters modulo a prime `p`).
  Provenance: **Mechanization of Known Theorem**.
- **Formal `ℤ[q]` Petersson–Habiro Operator Realization, Exact `1 - r/R` Sharpness, Truncated
  `X₀(11)` `q`-Pochhammer Witness & Orthogonal `abc` Carry-Bit Coupling:** Provenance: **Exact
  Sharpening / Boundary Counterexample** (**No Prior Art Found** under query
  `"Habiro" "Hecke" "Petersson" OR "q-Frobenius Wronskian" OR "Habiro shtuka"`).

**Scope & Non-Claims**

- **Formal `ℤ[q]` Inner Product vs. Hyperbolic Petersson Integral:** The inner product
  `peterssonInner k f g := ∑_{n ≥ 1} f_n g_n / n^{k-1}` is the **formal Fourier-weighted Hilbert
  space** on polynomials `ℤ[q]`, **NOT** the hyperbolic Petersson integral
  $\iint_{\Gamma_0(N)\backslash\mathbb{H}} f(z)\overline{g(z)} y^{k-2}\,dx\,dy$ on classical
  cusp forms $S_k(\Gamma_0(N))$.
- **No Re-Proof of Deligne's Ramanujan–Petersson Conjecture for Cusp Forms:** Proving
  `‖T_n^{(k)}‖_{op} = d(n) √(n^{k-1})` on `ℋ_k` does **not** prove Deligne's theorem for classical
  modular cusp forms, because non-trivial cusp forms have infinite `q`-expansions with
  $\sum |a_n|^2 / n^{k-1} = \infty$, lying outside the finite-energy polynomial space `ℋ_k`.
- **Finite-Prefix `X₀(11)` Witness:** `x0_11_habiro_pochhammer_hecke_eigenform` verifies Hecke
  eigenform congruences only on the explicitly stated finite prefixes (`n = 1..6` for `T_2`,
  `1..4` for `T_3`, `1..2` for `T_5`), not on the full infinite series $\eta(q)^2 \eta(q^{11})^2$.
- **Finite-Sum Li Positivity vs. RH & No Unconditional Proof of `abc`:**
  `liCoeff_re_nonneg_of_re_ge_half` applies to finite sets of complex numbers with `Re(ρ) ≥ 1/2`
  and does **not** prove the Riemann Hypothesis or ERH. The Picard–Parshin slope-1 transfer is
  strictly conditional on an explicit dual functional hypothesis and makes **no** unconditional
  claim toward the `abc` conjecture over `ℚ`.

### 7. [HabiroQPrismaticFrobeniusAndMotivicCohomology](../StandaloneProofs/NumberTheory/HabiroQPrismaticFrobeniusAndMotivicCohomology.lean) ([Guide](../StandaloneProofs/NumberTheory/HabiroQPrismaticFrobeniusAndMotivicCohomology.md))

**Topic:** Habiro / `q`-Prismatic Frobenius Isometry, `q`-Frobenius Wronskian, All-Weights Motivic `H⁰`/`H¹` Classification, `GL₂` Specialization Rigidity, and Bivariate Curve-Fibered Shtukas

**Prior Art & Attribution**

- **Habiro Ring & `q`-Prismatic Context:** K. Habiro (2004), *Cyclotomic completions of polynomial
  rings*, Publ. RIMS 40(4), 1127–1146; P. Scholze (2017), *Canonical `q`-deformations in arithmetic
  geometry*, Ann. Fac. Sci. Toulouse (6) 26(5), 1163–1192; S. Garoufalidis, P. Scholze, C. Wheeler
  & D. Zagier (2024), *The Habiro ring of a number field*, arXiv:2412.04241. Provenance:
  **Mechanization of Known Theorem** for the base `q`-integer, `q`-Pochhammer, and commuting
  Frobenius identities.
- **Shtukas, Algebraic `K`-Theory & Witt/Borger Carry Context:** V. G. Drinfeld (1977, elliptic
  modules and shtukas over function fields); A. Borel (1974, *Ann. Sci. ÉNS* 7, 235–272) and
  C. Soulé (1979, *Invent. Math.* 55, 251–295) on `K_{2r-1}(ℤ)`; A. Buium (mid-1990s) and
  J. Borger (2009), *Lambda-rings and the field with one element*, arXiv:0906.3146.
  Motivated independently by the broader absolute-shtuka program highlighted in **Levent Alpöge's**
  December 7, 2026 announcement (`statements_only.tar.gz`, including the formal-disc `IsDisc` and
  polylog-in-degree interface signatures), though this concrete polynomial `ℤ[q]` / `ℤ[t][q]` model
  is independent of Alpöge's forthcoming construction.
- **All-Weights Polynomial `H⁰`/`H¹` Classification, Unramified Completion-Necessity Vanishing,
  Missing-Prime Pochhammer Idempotents, `X₀(11)` Strict-Commutativity No-Go & Bivariate 3-Fiber
  Unification:** Provenance: **Exact Sharpening / Boundary Counterexample** (**No Prior Art Found**
  under query `"Habiro" "Hecke" "Petersson" OR "q-Frobenius Wronskian" OR "Habiro shtuka"`).

**Scope & Non-Claims**

- **Polynomial Ring vs. Full Habiro Completion:** Every cohomology classification, non-splitting
  obstruction, `X₀(11)` no-go theorem, and bivariate lifting identity is an **unconditional**
  theorem over the polynomial rings `ℤ[q]`, `K[q]`, or `ℤ[t][q]`, **NOT** over the full Habiro
  completion `ℋ(ℤ)` or a geometric curve over `𝔽₁`.
- **Explicit Limitation of Uncompleted `ℚ[q]`:** `habiro_H1_all_weights_unramified_vanishing`
  explicitly demonstrates that uncompleted `ℚ[q]` cannot host odd-weight Borelian algebraic
  `K`-theory extensions without `(q; q)_n`-completion.
- **No Unconditional Proof of `abc`, Effective Mordell, or ERH:** The Teichmüller/Picard–Parshin
  and `isdisc_bergman_picardParshin_slope_one_bridge` inequalities are strictly **conditional**
  implications from explicit analytic dual-functional hypotheses; this file does **not** prove the
  `abc` conjecture, Effective Mordell, or ERH over `ℚ`.

### 8. [KruskalTensorRankAndFermatDescentWalls](../StandaloneProofs/NumberTheory/KruskalTensorRankAndFermatDescentWalls.lean) ([Guide](../StandaloneProofs/NumberTheory/KruskalTensorRankAndFermatDescentWalls.md))

**Topic:** Binary Fermat Tensor-Rank Rigidity, Cyclotomic UFD Polynomial Fermat Descent, 1-Point Effectivity Walls & Orbifold BMY Base-Change Envelopes

**Prior Art & Attribution**

- **Binary Form Rigidity & Tensor Uniqueness:** J. J. Sylvester (1851), *An essay on canonical forms*
  (binary catalecticant rank & uniqueness); J. B. Kruskal (1977), *Three-way arrays: rank and
  uniqueness of trilinear decompositions, with application to arithmetic complexity and statistics*,
  Linear Algebra Appl. 18(2), 95–138; N. D. Sidiropoulos & R. Bro (2000), *On the uniqueness of
  multilinear decomposition of N-way arrays*, J. Chemometrics 14(3), 229–239.
  Provenance: **Conditional Reduction / Cross-Domain Bridge** / **Mechanization of Known Theorem**.
- **Cyclotomic Polynomial Fermat Descent:** Classical infinite-descent proof over algebraically
  closed `K[X]` using UFD principality and `Kˣ = (Kˣ)^N`. Provenance: **Mechanization of Known Theorem**.
- **Arithmetic BMY, Orbifold Euler Numbers, Xiao's Slope Inequality & Diagonal-Quartic Reductions:**
  G. Xiao (1987), *Fibered algebraic surfaces with low slope*, Math. Ann. 276(3), 449–466;
  A. N. Parshin (1988), *The Bogomolov–Miyaoka–Yau inequality for arithmetical surfaces and its
  applications*, Prog. Math. 75, Birkhäuser, 299–312; L. Moret-Bailly (1990), *Hauteurs et classes
  de Chern sur les surfaces arithmétiques*, Astérisque 183, 37–58; N. D. Elkies (1991),
  *ABC implies Mordell*, IMRN 1991(7), 99–109; A. Langer (2003), *Logarithmic orbifold Euler numbers
  of surfaces with applications*, Proc. LMS (3) 86(2), 358–396; P. Vojta (1987, *LNM 1239*).
  Provenance: **Mechanization of Known Theorem** / **Conditional Reduction / Cross-Domain Bridge**.
- **1-Point Effectivity Obstructions, Variational `bmyRhoC` Envelope & Interface Attribution:**
  The orbifold BMY conductance function `bmyRho`, `FormsLe` local-global comparison, and slope
  conventions model and analyze interfaces from **Levent Alpöge's** public Lean 4
  `statements_only.tar.gz` (December 7, 2026). Provenance: **Exact Sharpening / Boundary Counterexample**.

**Scope & Non-Claims**

- **No unconditional proof of the `abc` conjecture, Effective Roth, Effective Mordell, arithmetic
  Bogomolov–Miyaoka–Yau, or Fermat's Last Theorem over `ℤ` or `ℚ` is claimed or proved here.**
- Polynomial Fermat descent (`poly_fermat_derivative_free_descent`) holds over algebraically closed
  polynomial rings `K[X]` and does not transfer directly to `ℤ[ζ_N]`, where nontrivial Dirichlet
  units and class groups obstruct descent.
- Every Diophantine height or slope bound (`fermat_lift_slope_transfer`,
  `linear_mordell_diagonal_quartics_implies_abc`, `asymptotic_fermat_orbifold_crush`) is strictly
  **conditional** on explicit external `Prop` hypotheses.

### 9. [LandauMahlerMeasureAndEffectiveAbcConsequences](../StandaloneProofs/NumberTheory/LandauMahlerMeasureAndEffectiveAbcConsequences.lean) ([Guide](../StandaloneProofs/NumberTheory/LandauMahlerMeasureAndEffectiveAbcConsequences.md))

**Topic:** Landau's Mahler-Measure Inequality (`M(P) ≤ ‖P‖_{L²(S¹)}`) and Effective Diophantine Consequences of `abc`

**Prior Art & Attribution**

- **Diophantine Conjectures & Classical Conditional Reductions:** D. Masser (1985) and J. Oesterlé
  (1988, *Séminaire Bourbaki* Exp. 694) on the `abc` conjecture; H. Darmon & A. Granville (1995),
  *On the equations `z^m = F(x, y)` and `Ax^p + By^q = Cz^r`*, Bull. London Math. Soc. 27, 513–543;
  A. Granville & T. J. Tucker (2002), *It's as easy as abc*, Notices AMS 49(10), 1224–1231;
  M. Hall Jr. (1971), *The Diophantine equation `x^3 - y^2 = k`*, in *Computers in Number Theory*
  (Atkin & Birch, eds.). Provenance: **Mechanization of Known Theorem** / **Conditional Reduction /
  Cross-Domain Bridge**.
- **Landau's Mahler-Measure Inequality (`M(P) ≤ ‖P‖_{L²(S¹)}`):** E. Landau (1905), *Sur quelques
  théorèmes de M. Petrovitch relatifs aux zéros des fonctions analytiques*, Bull. Soc. Math. France
  33, 251–261; K. Mahler (1962), *On some inequalities for polynomials in several variables*,
  J. London Math. Soc. s1-37(1), 341–344 (proved here via finite Blaschke-factor reflection and
  unit-circle Parseval). Provenance: **Mechanization of Known Theorem** (with the `q`-Frobenius
  Wronskian 6-nomial `M² ≤ 6` corollary as **Conditional Reduction / Cross-Domain Bridge**).

**Scope & Non-Claims**

- **No unconditional proof of the `abc` conjecture, Fermat–Catalan / Beal, Fermat's Last Theorem,
  Hall's Conjecture, or Effective Mordell over `ℚ` is claimed or proved here.**
- Every Diophantine bound in Part I is strictly **conditional**: it accepts an explicit effective
  `abc` inequality `c ≤ K · rad(a b c)^{1 + ε}` as a Lean `Prop` hypothesis and derives the stated
  consequence.
- Landau's inequality (`landau_mahler_le_l2_norm`, `landau_mahler_le_l2_norm_of_poly`), the
  Vieta–Binomial coefficient bound, and the 6-nomial `q`-Frobenius Wronskian Mahler-measure bound
  in Part II are unconditional theorems for polynomials over `ℂ` and `ℤ`.

### 10. [LinearRecurrenceSkolemDiophantineAndDyadicRidout](../StandaloneProofs/NumberTheory/LinearRecurrenceSkolemDiophantineAndDyadicRidout.lean) ([Guide](../StandaloneProofs/NumberTheory/LinearRecurrenceSkolemDiophantineAndDyadicRidout.md))

**Topic:** Linear-Recurrence Skolem–Positivity Annihilators, Oscillating Escape-Time Brackets, Dyadic `S`-Unit / Ridout Collapse, Low-Rank Householder Recurrences & Fermat-Prime Modular Coercivity

**Prior Art & Attribution**

- **Classical Diophantine Foundations:** T. Skolem (1934), *Ein Verfahren zur Behandlung gewisser
  exponentialer Gleichungen*; K. Mahler (1935), *Eine arithmetische Eigenschaft der
  Taylor-Koeffizienten rationaler Funktionen*, Proc. Kon. Nederl. Akad. Wet. 38; C. Lech (1953),
  *A note on recurring series*, Ark. Mat. 2(5), 417–421; D. Ridout (1957), *The $p$-adic
  generalization of the Thue–Siegel–Roth theorem*, Mathematika 4; W. M. Schmidt (1972), *Norm form
  equations*, Ann. Math. 96; H. P. Schlickewei (1977) on the $p$-adic Subspace Theorem; P. Erdős &
  E. Szemerédi (1983), *On sums and products of integers*; R. Fueter & G. Pólya (1923), *Rationale
  Abzählung der Gitterpunkte*, Vierteljahrsschr. Naturforsch. Ges. Zürich 68, 380–386; D. Masser
  (1985) and J. Oesterlé (1988), *Séminaire Bourbaki* Exp. 694.
  Provenance: **Mechanization of Known Theorem** (classical algebraic/number-theoretic ingredients).
- **Interface Attribution (Levent Alpöge):** The conditional Diophantine corollaries explicitly
  accept formal hypotheses modeled on **Levent Alpöge's** public Lean 4 archive
  `statements_only.tar.gz` (`SkolemProblem`, `EffectiveRidout`, `EffectiveSubspace`,
  `EffectiveMordell`, `AbcInequalityRationals`, `ErdosSzemeredi`, `FourTermEquation`,
  `PolynomialValues`, December 7, 2026).
  Provenance: **Conditional Reduction / Cross-Domain Bridge**.
- **Unconditional Linear-Algebra, Shift-Operator, Escape-Bracket & Modular-Coercivity Core:**
  Dimension-independent `P`-step rank-one Householder Gram–Schur recurrence collapse, oscillating
  secular escape-time bracket, dyadic Weil height bit-width floors, row-scaled modular determinant
  floors, and preconditioner-free mod-`p` (`p = 65537`) real coercivity certification.
  Provenance: **Exact Sharpening / Boundary Counterexample**.

**Scope & Non-Claims**

- All linear-recurrence extractions, shift-operator annihilators, oscillating escape-time brackets,
  dyadic `2`-adic product and Weil height lower bounds, quadric complete-intersection genus
  formulas, `P`-step Householder Gram–Schur collapses, modular determinant floors, and real
  coercivity bounds are **unconditional** theorems.
- Every Diophantine finiteness or height-ceiling corollary (Skolem/Positivity horizon bounds,
  dyadic Ridout margins, `EffectiveSubspace` hyperplane collapse, `EffectiveMordell` precision
  ceilings, `ErdosSzemeredi` alphabet-escape bounds, `FourTermEquation` height ceilings, `abc`
  dyadic square-root gap ceilings, and `PolynomialValues` sparsity/sector rigidity) is strictly
  **conditional** on an explicit external `Prop` hypothesis.
- **No unconditional proof of Frey's degree conjecture, the `abc` conjecture over `ℚ`, the
  Skolem/Positivity problem, Effective Ridout, Effective Subspace, Effective Mordell,
  Erdős–Szemerédi, or `PolynomialValues` is claimed or proved here.**

### 11. [PeterssonHabiroAdjointnessAndBostConnesLadder](../StandaloneProofs/NumberTheory/PeterssonHabiroAdjointnessAndBostConnesLadder.lean) ([Guide](../StandaloneProofs/NumberTheory/PeterssonHabiroAdjointnessAndBostConnesLadder.md))

**Topic:** Weight-`k` Petersson–Habiro Adjointness, Bost–Connes / Deninger Ladder Algebra, Mellin–Petersson Flow, Behrend Zero-Carry Spheres, and Iterated Theta-Lift Amplification

**Prior Art & Attribution**

- **Hecke Operators, Petersson Structure & Ramanujan–Sato–Tate Context:** E. Hecke (1937),
  *Über Modulfunktionen und die Dirichletschen Reihen mit Eulerscher Produktentwicklung*,
  Math. Ann. 114, 1–28 & 316–351; H. Petersson (1939); R. A. Rankin (1939) and A. Selberg (1940);
  P. Deligne (1974), *La conjecture de Weil : I*, Publ. Math. IHÉS 43, 273–307; T. Barnet-Lamb,
  D. Geraghty, M. Harris & R. Taylor (2011), *A family of Calabi–Yau varieties and potential
  automorphy II*, Publ. RIMS 47(1), 29–98. Provenance: **Mechanization of Known Theorem** for
  the classical algebraic identities and critical-circle root locking; **Exact Sharpening /
  Boundary Counterexample** (**No Prior Art Found** under query
  `"Habiro" "Hecke" "Petersson" OR "q-Frobenius Wronskian" OR "Habiro shtuka"`) for the formal
  `ℤ[q]` Petersson–Habiro Hilbert-space adjointness and strict polynomial Rayleigh bound.
- **Habiro Ring, Bost–Grayson Slopes, Bost–Connes Algebra & Deninger Flows:** K. Habiro (2004),
  *Cyclotomic completions of polynomial rings*, Publ. RIMS 40(4), 1127–1146; P. Scholze (2017),
  *Canonical `q`-deformations in arithmetic geometry*, Ann. Fac. Sci. Toulouse 26(5), 1163–1192;
  D. R. Grayson (1984), *Reduction theory using semistability*, Comment. Math. Helv. 59, 600–634;
  J.-B. Bost (2001, *Publ. Math. IHÉS* 93; 2020, *Prog. Math.* 334, Birkhäuser);
  J.-B. Bost & A. Connes (1995), *Hecke algebras, type III factors and phase transitions with
  spontaneous symmetry breaking in number theory*, Selecta Math. 1(3), 411–457; C. Deninger (1998),
  *Some analogies between number theory and dynamical systems on foliated spaces*, Proc. ICM
  Berlin 1998, Vol. I, 163–186. Provenance: **Mechanization of Known Theorem** (with exact
  weight-`k` unitary intertwining, weight-2 prime-log defect sandwich, and truncated eigenform
  telescoping as **Conditional Reduction / Cross-Domain Bridge**).
- **Additive Combinatorics & Iterated Matrix Lifts:** F. A. Behrend (1946), *On sets of integers
  which contain no three terms in arithmetical progression*, PNAS 32(12), 331–332. Provenance:
  **Mechanization of Known Theorem** (Behrend's 3-AP-free sphere construction) and **Exact
  Sharpening / Boundary Counterexample** (iterated Frobenius-norm zero-forcing wall).

**Scope & Non-Claims**

- **Formal Hilbert Space vs. Classical Cusp Forms:** The inner product
  `⟨f, g⟩_k := ∑_{n ≥ 1} f_n g_n / n^{k - 1}` is the **formal Fourier-weighted Hilbert space** on
  polynomials `ℤ[q]`, **NOT** the hyperbolic Petersson integral
  `∬_{Γ_0(N)\ℍ} f(z) conj(g(z)) y^{k-2} dx dy` on cusp forms `S_k(Γ_0(N))`. Proving
  `‖T_p^{(k)}‖_op ≤ 2 √(p^{k - 1})` on `ℋ_k` does **not** reprove Deligne's Ramanujan–Petersson
  theorem for classical modular cusp forms (whose infinite `q`-expansions have divergent
  `∑ |a_n|² / n^{k - 1}`).
- The single-ray Ramanujan theorem (`hecke_single_ray_subexp_implies_ramanujan`) takes
  sub-exponential energy-ratio growth explicitly as a hypothesis.
- This file does **not** prove the Riemann Hypothesis, ERH, the `abc` conjecture over `ℚ`, or
  new asymptotic bounds for Roth's theorem on 3-term arithmetic progressions.

### 12. [PolynomialMasonStothersAndCarryWronskian](../StandaloneProofs/NumberTheory/PolynomialMasonStothersAndCarryWronskian.lean) ([Guide](../StandaloneProofs/NumberTheory/PolynomialMasonStothersAndCarryWronskian.md))

**Topic:** Polynomial Mason–Stothers (`K[X]` `abc`), Buium–Borger `p`-Derivations, Prime-Indexed Witt Carry `H²(𝔽_p, 𝔽_p)` & the `p`-Wronskian Multiplicity-Trap Wall

**Prior Art & Attribution**

- **Polynomial Mason–Stothers Theorem:** W. W. Stothers (1981), *Polynomial identities and
  Hauptmoduln*, Q. J. Math. 32(3), 349–370; R. C. Mason (1984), *Diophantine Equations over
  Function Fields*, LMS Lecture Note Series 96, Cambridge Univ. Press; elementary Wronskian/gcd
  proof following Noah Snyder (2000), *An alternate proof of Mason's theorem*, Elem. Math. 55(3),
  93–94. Provenance: **Mechanization of Known Theorem** (characteristic-free over any field `K`
  with nonzero Wronskian `W(a, b) ≠ 0`).
- **$p$-Derivations & $\Lambda$-Ring Carry Cocycles:** Alexandru Buium (mid-1990s, arithmetic
  $p$-derivations $\delta_p$ and arithmetic jet spaces); James Borger (2009), *Lambda-rings and
  the field with one element*, arXiv:0906.3146. Provenance: **Mechanization of Known Theorem**.
- **Cauchy–Mirimanoff Factorizations & Frey–Hellegouarch Curve:** A.-L. Cauchy (1839) and
  D. Mirimanoff (1903) on $(x + y)^p - x^p - y^p$; Y. Hellegouarch (1971), *Points d'ordre fini
  des variétés abéliennes de dimension un*; G. Frey (1986), *Links between stable elliptic curves
  and certain Diophantine equations*, Ann. Univ. Saraviensis 1(1), 1–40. Provenance: **Mechanization
  of Known Theorem** (with explicit ratio identity $j(E_{a,b}) = 256 C_5^3 / C_3^5$).
- **Single-Prime $p$-Wronskian Multiplicity Trap (`borgerWronskian_other_prime_no_drop`):**
  Proves that while $W_p(a, b) = a^p \delta_p(b) - b^p \delta_p(a)$ drops $p$-adic multiplicity by
  $1$, every coprime prime power $q^e \mid ab(a+b)$ divides $W_p(a, b)$ with zero drop.
  Provenance: **Exact Sharpening / Boundary Counterexample** (**No Prior Art Found** under query
  `"Borger" "p-derivation" "Wronskian" "abc" OR "Mason-Stothers"`).
- **Arithmetic BMY, Orbifold Euler Numbers & Xiao's Slope Inequality:** G. Xiao (1987), *Fibered
  algebraic surfaces with low slope*, Math. Ann. 276(3), 449–466; A. N. Parshin (1988), *The
  Bogomolov–Miyaoka–Yau inequality for arithmetical surfaces and its applications*, Prog. Math. 75,
  299–312; L. Moret-Bailly (1990), *Hauteurs et classes de Chern sur les surfaces arithmétiques*,
  Astérisque 183, 37–58; A. Langer (2003), *Logarithmic orbifold Euler numbers of surfaces with
  applications*, Proc. LMS (3) 86(2), 358–396. The piecewise-hyperbolic function `bmyRho` also
  analyzes the orbifold conductance-to-curvature formula appearing in **Levent Alpöge's** public
  Lean 4 `statements_only.tar.gz` (`BogomolovMiyaokaYau`, December 7, 2026). Provenance:
  **Mechanization of Known Theorem** / **Exact Sharpening / Boundary Counterexample**.

**Scope & Non-Claims**

- All theorems in this file are unconditional over `K[X]`, `ℤ`, `ZMod p`, and `ℝ`.
- The polynomial Mason–Stothers theorem does **not** imply the integer `abc` conjecture over `ℚ`
  or Effective Mordell over `ℚ`: as formalized here, every `ℤ`-derivation on `ℤ` vanishes
  identically (`int_derivation_eq_zero`), finite-prime local tests fail unconditionally, and
  single-prime Buium–Borger `p`-Wronskians suffer zero multiplicity drop at all primes `q ≠ p`.
- The orbifold BMY / Noether–Xiao inequalities are purely algebraic/variational consequences of
  explicit slope hypotheses; this file does **not** prove the arithmetic Bogomolov–Miyaoka–Yau
  inequality or the `abc` conjecture over `ℚ`.

### 13. [SLnPluriFormBanachAlgebraAndCarryObstructions](../StandaloneProofs/NumberTheory/SLnPluriFormBanachAlgebraAndCarryObstructions.lean) ([Guide](../StandaloneProofs/NumberTheory/SLnPluriFormBanachAlgebraAndCarryObstructions.md))

**Topic:** Metric-Free `SL_n` Graded Pluriform Banach Algebra, Milnor–Wood Formal-Disc Duality, Carry Obstructions & Multi-Prime CRT Rank Certification

**Prior Art & Attribution**

- **Cauchy–Mirimanoff Divisibility & Witt Carry Cocycles:** A.-L. Cauchy (1839) and D. Mirimanoff
  (1903) on `(x + y)^p - x^p - y^p`; A. Buium (mid-1990s, arithmetic `p`-derivations); J. Borger
  (2009), *Lambda-rings and the field with one element*, arXiv:0906.3146.
  Provenance: **Mechanization of Known Theorem**.
- **Metric-Free Pluriform Norm (`wedgeNorm`) & Milnor–Wood Formal-Disc Interfaces:** J. Milnor
  (1958, *Comment. Math. Helv.* 32); J. W. Wood (1971, *Comment. Math. Helv.* 46); K. Noshiro
  (1934/1935) and S. E. Warschawski (1935, *Math. Z.*) univalence criterion; J.-B. Bost (2001,
  *Publ. Math. IHÉS* 93); P. Vojta (1987, *LNM 1239*); G. Faltings (1991, *Ann. Math.* 133).
  The metric-free graded pluriform norm (`pluriformNorm`, `slWedgeNorm`), `IsDisc` / `HeightLe ⇒
  FormsLe` shift, `CanonicalLe`, and `SlopeTwoExplicit` interfaces model and analyze signatures
  from **Levent Alpöge's** public Lean 4 `statements_only.tar.gz` (December 7, 2026).
  Provenance: **Exact Sharpening / Boundary Counterexample** (Hölder submultiplicativity,
  `GL_n` determinant scaling, Noshiro–Warschawski `1/8` vs. `1/7` radius bracket, folding witness
  `u(1 - 2u)` at `r > 1/4`, and infiltration walls) and **Conditional Reduction / Cross-Domain Bridge**.
- **Row-`ℓ₁` Determinant Bound, Multi-Prime CRT Rank Certification & Reflective Householder Pairs:**
  Classical Chinese Remainder Theorem and Cartan–Dieudonné orthogonal reflection composition.
  Provenance: **Mechanization of Known Theorem** / **Exact Sharpening / Boundary Counterexample**.

**Scope & Non-Claims**

- **No unconditional proof of the `abc` conjecture, Effective Roth, Effective Subspace, Effective
  Mordell, Sharp Mordell, or arithmetic Bogomolov–Miyaoka–Yau over `ℚ` is claimed or proved here.**
- All measure-theoretic norm inequalities, `SL_n`/`GL_n` scaling identities, carry obstructions,
  univalence certificates, Weierstrass integrality, row-`ℓ₁` determinant bounds, multi-prime CRT
  equivalences, and Householder characteristic polynomials are **unconditional** theorems.
- Every Diophantine height or slope consequence (`mobius_cross_ratio_all_fields_transfer`,
  `slope_two_implies_effective_cubic_thue`, `effective_subspace_r2_R3_implies_weak_linear_abc`,
  `canonicalLe_extracts_one_plus_eps`) is strictly **conditional** on explicit external `Prop` hypotheses.

### 14. [WagnerQHodgeBostSlopeAndRallisSeesaw](../StandaloneProofs/NumberTheory/WagnerQHodgeBostSlopeAndRallisSeesaw.lean) ([Guide](../StandaloneProofs/NumberTheory/WagnerQHodgeBostSlopeAndRallisSeesaw.md))

**Topic:** Wagner `q`-Hodge Complex, Quantum Dilogarithm Pentagon, Bost & Gasbarri–Herblot Slopes, Lubin–Tate Height-2 Formal Groups, and Kudla–Rallis Seesaw Duality

**Prior Art & Attribution**

- **`q`-Hodge Complexes over the Habiro Ring:** F. Wagner (2024), *`q`-Witt vectors and `q`-Hodge
  complexes*, arXiv:2410.23078; F. Wagner (2025), *`q`-Hodge complexes over the Habiro ring*,
  arXiv:2510.04782; P. Scholze (2017), *Canonical `q`-deformations in arithmetic geometry*,
  Ann. Fac. Sci. Toulouse 26(5), 1163–1192; K. Habiro (2004), *Cyclotomic completions of polynomial
  rings*, Publ. RIMS 40(4), 1127–1146. Provenance: **Mechanization of Known Theorem** (with
  `jackson_qInt_not_unit_in_habiro_base` as **Exact Sharpening / Boundary Counterexample**).
- **Quantum Dilogarithm & Bloch–Steinberg Five-Term Cocycle:** S. Garoufalidis, P. Scholze,
  C. Wheeler & D. Zagier (2024), *The Habiro ring of a number field*, arXiv:2412.04241;
  A. A. Suslin (1990) and S. Bloch on the Bloch group `ℬ(K)` and the five-term pentagon identity.
  Provenance: **Mechanization of Known Theorem** (with the integral polynomial `q`-Hodge residue
  identity as **Exact Sharpening / Boundary Counterexample**).
- **Arakelov Slope Method, Formal-Disc Algebraicity & Multi-Point Evaluation:** J.-B. Bost (2001),
  *Algebraic leaves of algebraic foliations over number fields*, Publ. Math. IHÉS 93, 161–221;
  J.-B. Bost (2020), *Theta Invariants of Euclidean Lattices and Infinite-Dimensional Hermitian
  Vector Bundles over Arithmetic Curves*, Prog. Math. 334, Birkhäuser; D. R. Grayson (1984),
  *Reduction theory using semistability*, Comment. Math. Helv. 59, 600–634; C. Gasbarri (2010),
  *Analytic subvarieties with many rational points*; M. Herblot (2012), *Algebraic points on
  meromorphic curves*. Formal-disc `IsDisc` evaluation slope interfaces also reflect the public
  Lean 4 statement archive of **Levent Alpöge** (`statements_only.tar.gz`, December 7, 2026).
  Provenance: **Mechanization of Known Theorem** (with Hasse–Schmidt integrality vs. Kähler
  factorial denominator separation as **Exact Sharpening / Boundary Counterexample**).
- **Formal Groups & Theta Seesaw Duality:** J. Lubin & J. Tate (1965), *Formal complex
  multiplication in local fields*, Ann. Math. (2) 81, 380–387; S. A. Stepanov (1969), elementary
  high-multiplicity polynomial method; S. S. Kudla (1984), *Seesaw dual reductive pairs*,
  Prog. Math. 46, Birkhäuser, 244–268; S. Rallis (1984), theta correspondences and seesaw
  inner-product identities. Provenance: **Mechanization of Known Theorem** (with the explicit
  archimedean floor under iterated `p^E`-divisibility as **Exact Sharpening / Boundary
  Counterexample**).

**Scope & Non-Claims**

- Every theorem in this file is unconditionally proved within its stated algebraic, combinatorial,
  or abstract Arakelov-filtration hypotheses, using only `[Classical.choice, Quot.sound, propext]`.
- Section 1–2 mechanize the 1-dimensional polynomial algebraic core of Wagner's `q`-Hodge operator
  on `(ℤ[q])[x]` and the finite polynomial quantum dilogarithm `(x; q)_N`, NOT the full derived or
  condensed infinity-categorical cohomology theory of Wagner (2025) or the analytic Chern–Simons
  invariants of Garoufalidis–Scholze–Wheeler–Zagier (2024).
- Section 3–4 prove abstract slope, rank-ceiling, and polynomial root-counting theorems; they do
  **not** construct supercritical adelic formal discs on arithmetic curves of genus `g ≥ 2` and do
  **not** prove Effective Mordell, Sharp Mordell, or the `abc` conjecture over `ℚ`.
- Section 5 proves finite-fiber seesaw identities and elementary integer congruences for
  `f_p(T) = p T + T^{p²}`; it does **not** construct global automorphic theta lifts or prove
  unconditional Diophantine height bounds over `Spec ℤ`.

