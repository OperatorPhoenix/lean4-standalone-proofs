# Metric-Free $\mathrm{SL}_n$ Pluriform Banach Algebra, Milnor–Wood Formal-Disc Duality, Carry Obstructions, and Multi-Prime CRT Rank Certification

## Problem & Main Results

This unit builds eight interconnected algebraic and analytic engines covering metric-free pluriform norms, carry obstructions, formal-disc univalence, Möbius cross-ratio transfers, and exact modular matrix rank certification:

1. **Metric-free graded pluriform norms and $\mathrm{SL}_n$ wedge scaling.**
   - On any measure space $(\alpha, \mu)$, $\|f\|_m = (\int f^{2/m}\,d\mu)^{m/2}$ ($m > 0$) is degree-$1$ homogeneous, pulls back along $d\cdot\mu$ by $d^{m/2}$, obeys Hölder submultiplicativity $\|fg\|_{m_1+m_2} \le \|f\|_{m_1}\|g\|_{m_2}$, and satisfies the genus-$2$ contraction $\|f^2\|_2\|fg\|_2\|g^2\|_2 \le (\|f\|_1\|g\|_1)^3$.
   - On $\mathbb{R}^n$, balancing any degree-$1$ homogeneous seminorm $\Phi$ via $\inf_{\gamma \in \mathrm{SL}_n(\mathbb{R})} \prod_k \Phi((\gamma v)_k)$ is $\mathrm{SL}_n(\mathbb{R})$-invariant and scales by exact $|\det A|$ under every $A \in \mathrm{GL}_n(\mathbb{R})$.

2. **Cauchy–Mirimanoff divisibility, non-abelian carry walls, and thick-node cutsets.**
   - For every prime $p \ge 5$, $C_5(a, b) \mid C_p(a, b)$ identically on $\mathbb{Z}^2$; for every prime $p \equiv 1 \pmod 6$, $C_7(a, b) \mid C_p(a, b)$.
   - For every odd prime $p$, the abelian Witt carry non-coboundary pairs with the non-abelian Heisenberg carry in $\mathrm{Heisenberg}(\mathbb{Z}/p\mathbb{Z})$: its central unit admits no neutralizing $p$-th root in the group, yet every homomorphism to a commutative group splits it trivially, and any normal overgroup neutralizing a prime-$p$ obstruction has index divisible by $p$.
   - On a directed dual graph with edge resistances $m_e > 0$ (conductances $L_e = 1/m_e$), any potential $\varphi_{\mathrm{supp}}$ exact outside a cutset $S$ obeys $(\|h_L\|_L^2)^2 \le (\sum_{e \in S} L_e h_L(e)^2)\,\|\omega - d_0\varphi_{\mathrm{supp}}\|_L^2$.

3. **Milnor–Wood formal-disc duality and genus-$1$ Weierstrass integrality.**
   - The pole orders $2g, 2g+1$ are coprime for all $g$. For formal-disc ratios $\psi(U)$ with unit-bounded Laurent coefficients, the Noshiro–Warschawski derivative majorant equals $20/21 < 1$ at radius $r = 1/8$ (certifying univalence) and $91/75 > 1$ at $r = 1/7$, while $\psi_{\mathrm{ext}}(u) = u(1 - 2u)$ folds symmetrically about $u = 1/4$ and fails injectivity for all $r > 1/4$.
   - Combining archimedean area pullback with ultrametric bounds gives the global adelic transfer `HeightLe ⇒ FormsLe` with shift $+4s$.
   - Over any commutative ring $R$ and subring $O$ (including characteristics $2$ and $3$), monic order-$(-2)$ and $(-3)$ Laurent series with coefficients in $O$ force all five Weierstrass coefficients $A_1, A_2, A_3, A_4, A_6 \in O$.

4. **4-root Möbius cross-ratios, slope transfers, and infiltration walls.**
   - For $m \ge 3$ roots, $m\binom{m-1}{2} = 3\binom{m}{3}$: a prime dividing one factor hits at most a $3/m$ share of the $\binom{m}{3}$ cross-ratios, transferring coarse constant-slope bounds to effective Fermat–Catalan bounds when $m \mid e_p$.
   - Further conditional transfers give `SlopeTwo ⇒` cubic Thue threshold $\frac{5}{2} + \frac{\delta}{2(2+\delta)}$ ($8/3 < 3$ at $\delta = 1$), `CanonicalLe` slope $m/(m-2) \to 1$, genus-$1$ Frey orbifold slope $< 5/3$ with elliptic Belyi degree $D \le 6$, and Sturm–Hadamard geometric averaging.
   - Odd power sums obey $ab(a+b) \mid (a+b)^{2k+1} - a^{2k+1} - b^{2k+1}$ (failing at $m = 2$ for $a+b > 2$), while Padé norm dilution and trivial factors seal naive single-variable and diagonal-fiber shortcuts.

5. **Gauge-quotiented arithmetic defect, multi-prime CRT exact rank, and reflective Householder pairs.**
   - Every matrix $M \in M_n(\mathbb{R})$ obeys the factorial-free bound $|\det M| \le \prod_i \|M_{i,\cdot}\|_1$, whose ratio $\mathrm{rowArithDefect}(M)$ is row-scaling invariant and governs Cramer coercivity.
   - For any $N \in M_n(\mathbb{Z})$ and finite prime set $P$ with $\prod_{p \in P} p > \prod_i \|N_{i,\cdot}\|_1$,
     $$\det N \neq 0 \iff \exists p \in P,\; \det(N \bmod p) \neq 0.$$
   - Composing two unit-vector reflections $I - 2 k_0 k_0^\top$ and $I - 2 k_1 k_1^\top$ ($k_0 \cdot k_1 = \cos\theta$) factors as $I - K C K^\top$ with characteristic polynomial $X^2 - 2\cos(2\theta)X + 1$.

## How the Proof Works

In Section 1, Hölder's inequality with conjugate exponents $p = (m_1 + m_2)/m_1$ and $q = (m_1 + m_2)/m_2$ turns $\int (fg)^{2/(m_1+m_2)}$ into $\|f\|_{m_1}\|g\|_{m_2}$ after raising to $(m_1+m_2)/2$. For $\mathrm{GL}_n$ scaling, any invertible $A$ decomposes as $c D_s B'$ with $c = |\det A|^{1/n}$, $B' \in \mathrm{SL}_n(\mathbb{R})$, and a diagonal sign matrix $D_s$ of determinant $\pm 1$; conjugating $\gamma \mapsto D_s \gamma D_s$ leaves $\mathrm{SL}_n$ invariant while degree-$1$ homogeneity pulls out $c^n = |\det A|$.

In Section 3, $X^2 + X + 1$ divides $(X+1)^p - X^p - 1$ for every prime $p \ge 5$ because $X+1 \equiv -X^2 \pmod{X^2+X+1}$ and $p \not\equiv 0 \pmod 3$. When $p \equiv 1 \pmod 6$, $X^2 + X + 1$ also divides the derivative of $R(X) = ((X+1)^p - X^p - 1)/p$, forcing $(X^2+X+1)^2 \mid R$ and hence $C_7 \mid C_p$ after homogenization. In Section 8, expanding $\det M$ over permutations and embedding $S_n \hookrightarrow (\mathrm{Fin}\,n \to \mathrm{Fin}\,n)$ gives $|\det M| \le \prod_i \|M_{i,\cdot}\|_1$; if $N \in M_n(\mathbb{Z})$ vanishes mod every $p \in P$, then $\prod_{p \in P} p \mid |\det N| \le \prod_i \|N_{i,\cdot}\|_1$, forcing $\det N = 0$.

**Worked witnesses.**
- *Formal-disc folding:* $\psi_{\mathrm{ext}}(u) = u(1 - 2u)$ satisfies $\psi_{\mathrm{ext}}(\frac{1}{4} - \delta) = \psi_{\mathrm{ext}}(\frac{1}{4} + \delta) = \frac{1}{8} - 2\delta^2$ for all $\delta \in \mathbb{R}$, so any disc $\{|u| < r\}$ with $r > 1/4$ loses injectivity.
- *Odd vs. even power sums:* at $(a, b) = (1, 2)$, $(1+2)^2 - 1^2 - 2^2 = 4$ is not divisible by $1 \cdot 2 \cdot 3 = 6$, whereas $(1+2)^3 - 1^3 - 2^3 = 18 = 3 \cdot 6$.

## Prior Art & Exact Scope

- **Cauchy–Mirimanoff & Witt carry cocycles:** A.-L. Cauchy (1839); D. Mirimanoff (1903); A. Buium (mid-1990s); J. Borger (2009), arXiv:0906.3146. **Provenance:** `Mechanization of Known Theorem`.
- **Formal-disc univalence, pluriform norms & Diophantine interfaces:** J. Milnor (1958), *Comment. Math. Helv.* 32; J. W. Wood (1971), *Comment. Math. Helv.* 46; K. Noshiro (1934/1935) and S. E. Warschawski (1935), *Math. Z.*; J.-B. Bost (2001), *Publ. Math. IHÉS* 93; P. Vojta (1987), *LNM* 1239; G. Faltings (1991), *Ann. Math.* 133. The metric-free graded pluriform norm (`pluriformNorm`, `slWedgeNorm`), `IsDisc` / `HeightLe ⇒ FormsLe` shift, `CanonicalLe`, and `SlopeTwoExplicit` interfaces model signatures from **Levent Alpöge's** public Lean 4 `statements_only.tar.gz` (December 7, 2026). **Provenance:** `Exact Sharpening / Boundary Counterexample` / `Conditional Reduction / Cross-Domain Bridge`.
- **Row-$\ell_1$ determinant ceiling, multi-prime CRT rank, and reflective pairs:** Classical Chinese Remainder Theorem and Cartan–Dieudonné orthogonal reflection composition. **Provenance:** `Mechanization of Known Theorem` / `Exact Sharpening / Boundary Counterexample`.
- **Exact scope:** All norm inequalities, $\mathrm{SL}_n/\mathrm{GL}_n$ scaling laws, carry obstructions, univalence certificates, Weierstrass integrality, row-$\ell_1$/CRT rank theorems, and Householder identities are unconditional. Every Diophantine height or slope consequence is strictly conditional on its explicit `Prop` hypothesis; no unconditional proof of $abc$, Effective Roth, Effective Subspace, Effective Mordell, or arithmetic BMY over $\mathbb{Q}$ is claimed.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to analyze the metric-free $\mathrm{SL}_n$-invariant graded pluriform Banach norm (`wedgeNorm`), 4-root Möbius cross-ratio and Milnor–Wood formal-disc univalence brackets, and gauge-quotiented arithmetic defect walls modeled on public Diophantine interfaces. The explicit univalence brackets ($r = 1/8$ certified vs. $r = 1/7$ failure and $u(1 - 2u)$ folding for $r > 1/4$) pinpoint exact analytic sharpness boundaries.

## Map to the Lean File

All declarations live in [SLnPluriFormBanachAlgebraAndCarryObstructions.lean](./SLnPluriFormBanachAlgebraAndCarryObstructions.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Metric-free pluriform norm: homogeneity, pullback, Hölder & genus-$2$ | `pluriformNorm`, `pluriformNorm_cover_pullback`, `pluriformNorm_holder_submul`, `pluriformNorm_m2_prod_le_m1_cube` |
| $\mathrm{SL}_n$ invariance and $\mathrm{GL}_n$ determinant scaling | `slWedgeNorm`, `slWedgeNorm_sl_invariant`, `slWedgeNorm_gl_det_scaling` |
| Cauchy–Mirimanoff $C_5 \mid C_p$ ($p \ge 5$) & $C_7 \mid C_p$ ($p \equiv 1 \pmod 6$) | `carryCocycle_mod_p_not_coboundary`, `cauchy_mirimanoff_C5_dvd_Cp`, `cauchy_mirimanoff_C7_dvd_Cp` |
| Non-abelian Heisenberg carry wall, index-$p$ splitting & cutset floor | `Heisenberg`, `neutralizable_iff_root`, `nonabelian_carry_vs_prime_index_wall`, `dual_graph_thick_node_conductance_cutset_floor` |
| `IsDisc` univalence bracket $[1/8, 1/4]$, `+4s` transfer & Weierstrass integrality | `isdisc_function_field_coprime_poles`, `isdisc_univalence_radius_bracket`, `heightLe_implies_formsLe_plus_four_shift`, `weierstrass_coeffs_integral_of_monic_laurent_g1` |
| 4-root Möbius cross-ratio transfers, cubic Thue & `CanonicalLe` extraction | `mobius_four_root_cross_ratio_identities`, `mobius_triple_hit_average_eq_three_div_m`, `mobius_cross_ratio_fermat_catalan_transfer`, `slope_two_implies_effective_cubic_thue`, `canonicalLe_extracts_one_plus_eps` |
| Odd power-sum divisibility, $m=2$ failure & dilution/infiltration walls | `odd_power_sum_abc_divisibility`, `even_square_not_abc_divisible`, `pade_galois_splitting_norm_dilution_wall`, `one_var_multi_place_taylor_trap_infiltration`, `diagonal_faltings_product_fiber_infiltration` |
| Translation/diagonal gauges, row-$\ell_1$ ceiling & multi-prime CRT exact rank | `translation_gauge_midpoint_attains`, `diagonal_gauge_equilibration_attains`, `matrix_det_abs_le_rowL1Volume`, `gauge_invariant_cramer_coercivity`, `multi_prime_crt_det_ne_zero_iff` |
| Reflective Householder pair factorization, $\cos(2\theta)$ charpoly & lock-in | `householderStep`, `reflective_deltanet_pair_factor`, `reflective_deltanet_pair_cos_charpoly`, `contractive_lockin_horizon` |
