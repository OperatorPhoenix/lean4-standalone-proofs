# Brandt Isotropic-Jordan Flags, Weighted Adjugate Divisibility, Galois–Frobenius Wronskians, and Cyclotomic Habiro Resonance

## Problem & Main Results

This file develops two algebraic-spectral engines: weighted self-adjoint integer matrices (modeled on quaternion Brandt matrices) and carry-free Wronskian/holonomy obstructions over number fields and $\mathbb{Z}[q]$.

1. **Mod-$q$ isotropic-Jordan flags and weighted adjugate divisibility.**
   Equip $R^h$ with the weighted bilinear form $\langle u, v \rangle_w = \sum_{i=1}^h w_i u_i v_i$ and norm $\|v\|_w^2 = \langle v, v \rangle_w$. A matrix $B$ satisfying $w_i B_{i,j} = w_j B_{j,i}$ is self-adjoint for $\langle \cdot, \cdot \rangle_w$, so $\operatorname{Im}(B - aI) \perp_w v$ for every eigenvector $Bv = av$. Over $\mathbb{Z}$, $q \mid \|v\|_w^2$ if and only if $v \bmod q$ is isotropic in $(\mathbb{Z}/q\mathbb{Z})^h$. Whenever $v$ is an isotropic eigenvector of a commuting $w$-self-adjoint family $\{B_\ell\}$ with a $w$-dual $\langle u, v \rangle_w = 1$ and simple kernel $\ker(B_\ell - a_\ell I) = \operatorname{span}(v)$, every $(B_\ell - a_\ell I) u$ lies in $v^\perp \setminus \{0\}$, forcing a simultaneous non-semisimple flag $0 \subset \operatorname{span}(v) \subset v^\perp$; conversely, any length-2 Jordan chain $(B - aI) u = v$ forces $\|v\|_w^2 = 0$. Over $\mathbb{Z}$, if $w_i \neq 0$ and a primitive integer vector $v$ spans every column of $\operatorname{adj}(M)$, then $\operatorname{adj}(M)$ is itself $w$-self-adjoint and
   $$\|v\|_w^2 \;\Big|\; \Bigl(\prod_{i=1}^h w_i\Bigr)\operatorname{tr}(\operatorname{adj} M),$$
   extending to every integer linear combination across a commuting family $\{M_\ell\}$.

2. **Crest/IPR sandwich, Arakelov–tropical defect, parity splits, and Kronecker leakage.**
   Every nonzero $v \in \mathbb{R}^h$ with $M = \max_i |v_i|$ obeys the universal inverse participation ratio and crest sandwich
   $$1 \le h \frac{\sum_{i=1}^h v_i^4}{\bigl(\sum_{i=1}^h v_i^2\bigr)^2} \le \frac{h M^2}{\sum_{i=1}^h v_i^2} \le h,$$
   and its Arakelov $L^2$ height relates to its tropical height by
   $$h_{L^2}(v) = h_{\mathrm{trop}}(v) + \tfrac{1}{2}\log h - \tfrac{1}{2}\log(\operatorname{crest}^2(v)).$$
   Entrywise growth $|v_i| \le C h^\beta$ yields $\|v\|_w^2 \le W_{\max} C^2 h^{2\beta+1}$. The file also proves orthogonal parity decomposition under coordinate involutions, $m$-fold Khatri–Rao Welch-coherence trace injectivity, and Kronecker Perron spectral leakage: for a $d_1$-regular $G_1$ and $G_2 u = \mu u$, $1 \otimes u$ has eigenvalue $d_1 \mu$ for $G_1 \otimes G_2$, breaking the $(d_1 d_2)$-regular Ramanujan bound whenever $d_1^2 \mu^2 > 4(d_1 d_2 - 1)$.

3. **Discrete $2 \times 2$ square holonomy, CM Galois–Frobenius Wronskians, and cubic Siegel transfer.**
   On the directed 4-cycle of a $2 \times 2$ grid, every additively separable gauge $l_i + r_j$ is exact (zero circulation), whereas any field with alternating four-corner residue $\Delta$ forces squared $L^2$ error at least $\Delta^2 / 4$ against every additive gauge. For a ring endomorphism $\sigma$ and $\sigma$-invariant ideals $I_a, I_b, I_c$ containing $a, b, a+b$, the Galois–Frobenius Wronskian $W_\sigma(a, b) = a\sigma(b) - b\sigma(a)$ satisfies $W_\sigma(a, b) \in I_a \cap I_b \cap I_c$ with zero carry terms, giving norm cancellation $N_c \le 2^d N_{a,\mathrm{sp}} N_{b,\mathrm{sp}} N_{c,\mathrm{sp}}$ across inert and ramified primes, a constant-1 Brahmagupta global archimedean bound $\prod_\varphi \|\tau_\varphi W_\sigma\| \le \prod_\varphi (\|\tau_\varphi a\|^2 + \|\tau_\varphi b\|^2)$, and constructive inhabitation of `HorizontalArakelovShtuka`. A division-free 3-root Siegel identity transfers linear $abc$ ($h_x \le A\,\mathrm{rad}_K + B$) to irrationality exponent $3 - 1/A$.

4. **Reduced Habiro–Wronskian quotient $\widetilde{Q}_{a,b}(q)$ and Higham cancellation flip.**
   For coprime $a, b > 0$, $c = a + b$, and $R = \operatorname{rad}(abc)$, the $q$-Frobenius Wronskian factors in $\mathbb{Z}[q]$ as $\mathcal{W}_R(a, b) = (q - 1) D_{a,b} \widetilde{Q}_{a,b}$ with $R D_{a,b}(1) = abc$, $2\widetilde{Q}_{a,b}(1) = R(R-1)$, and $2^{v_2(abc)}|\widetilde{Q}_{a,b}(-1)| = \operatorname{even}(a,b,c)$. Evaluating at primitive $2p$-th roots of unity $-\omega^j$ for an odd prime $p \mid abc$ produces $\prod_{j=1}^{p-1} |\widetilde{Q}_{a,b}(-\omega^j)| > c^{p-1}/2$, forcing the $R$-independent coefficient $\ell^1$ floor $\|\widetilde{Q}_{a,b}\|_1 > c/\sqrt{2}$, condition-number explosion $\kappa > \sqrt{2} c / (R(R-1))$, forced negative coefficients whenever $R(R-1) \le \sqrt{2} c$, and a floating-point sign flip under Higham's summation bound when $R(R-1) \le \sqrt{2}\gamma c$.

## How the Proof Works

In Part I, adjugate self-adjointness follows by applying $\operatorname{adj}$ to $DM = M^T D$ ($D = \operatorname{diag}(w)$) and cancelling $\det(D) = \prod w_i \neq 0$ over an integral domain. When every column of $\operatorname{adj}(M)$ is $c_j v$ for a primitive vector $v$, Bézout's identity yields $u \in \mathbb{Z}^h$ with $\sum u_i v_i = 1$. Writing $P = \prod w_k$ and $W_i = P / w_i$, weighted symmetry $w_i c_j v_i = w_j c_i v_j$ summed against $u_i W_i$ gives $P c_j = K w_j v_j$ for the integer $K = \sum u_i W_i c_i$; summing $P (\operatorname{adj} M)_{j,j} = P c_j v_j = K w_j v_j^2$ over $j$ gives $P \operatorname{tr}(\operatorname{adj} M) = K \|v\|_w^2$.

**Concrete Jordan-flag example.** Take unweighted $w = (1, 1)$, $q = 2$, $B = \begin{pmatrix} 1 & 1 \\ 1 & 1 \end{pmatrix}$, and $v = (1, 1)^T$ with eigenvalue $a = 0$. Then $\|v\|_w^2 = 2 \equiv 0 \pmod 2$, $B v = 0$, the dual $u = (1, 0)^T$ satisfies $\langle u, v \rangle = 1$, and $(B - 0I)u = (1, 1)^T = v \in v^\perp \setminus \{0\}$, producing a $2 \times 2$ Jordan block over $\mathbb{F}_2$.

In Part IV, evaluating the 6-nomial identity for $\mathcal{W}_R(a, b)$ at $-\omega^j$ ($1 \le j < p$, $\omega = e^{2\pi i/p}$) turns every prime factor of $D_{a,b}$ into a $(\mathbb{Z}/p\mathbb{Z})^\times$-invariant cyclotomic unit whose product over $1 \le j < p$ equals $1$. The surviving numerator product exceeds $c^{p-1}/2$, so the maximum modulus on the unit circle exceeds $(c^{p-1}/2)^{1/(p-1)} \ge c/\sqrt{2}$ (since $p \ge 3$), giving $\|\widetilde{Q}_{a,b}\|_1 > c/\sqrt{2}$ despite $\widetilde{Q}_{a,b}(1) = R(R-1)/2$.

## Prior Art & Exact Scope

- **Brandt matrices, congruences, and quantum ergodicity:** H. Brandt (1943, *Jber. DMV* 53, 23–57); M. Eichler (1955, *J. Reine Angew. Math.* 195, 127–151); J.-L. Waldspurger (1981, *J. Math. Pures Appl.* 60, 375–484); B. H. Gross (1987, *CMS Conf. Proc.* 7, 115–187); K. A. Ribet (1990, *Invent. Math.* 100, 431–476); Z. Rudnick & P. Sarnak (1994, *Commun. Math. Phys.* 161, 195–213). The weighted adjugate-trace divisibility law and simultaneous mod-$q$ isotropic Jordan-flag theorem are self-contained integer linear-algebra results motivated by this setting.
- **Habiro ring and numerical summation conditioning:** K. Habiro (2004, *Publ. RIMS* 40(4), 1127–1146); P. Scholze (2017, *Ann. Fac. Sci. Toulouse* 26(5), 1163–1192); N. J. Higham (2002, *Accuracy and Stability of Numerical Algorithms*, 2nd ed., SIAM).
- **Interface attribution:** The `HorizontalArakelovShtuka` admissibility record, logarithmic-differential switch analysis, and conditional linear-$abc$ transfer model formal interfaces in Levent Alpöge's public Lean 4 archive `statements_only.tar.gz` (December 7, 2026).

**Exact scope.** All linear-algebra, holonomy, CM Galois–Frobenius Wronskian, and cyclotomic $\ell^1$ theorems are unconditional within their stated hypotheses. Parts I–II do not construct quaternion orders, Eichler–Selberg trace formulas, or prove QUE or subconvexity. In Part III, `cm_galois_wronskian_inert_ramified_collapse_and_shtuka_inhabitation` collapses only inert and ramified prime ideals (never split primes where $\sigma(\mathfrak{p}) \neq \mathfrak{p}$), and the cubic Siegel bound is conditional on a linear $abc$ hypothesis.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to analyze the exact mod-$q$ linear-algebraic and spectral structure of primitive integer eigenvectors of commuting weighted self-adjoint Brandt-type adjacency operators, together with CM Galois–Frobenius Wronskian global-norm identities and cyclotomic Habiro quotient $L^1$ floors. It establishes rank-independent non-semisimple isotropic Jordan flags whenever $q \mid \|v\|_w^2$, weighted adjugate-trace divisibility, universal QUE crest / IPR height sandwiches, and Kronecker-product Perron spectral-leakage witnesses.

## Map to the Lean File

All declarations live in [BrandtIsotropicFlagAndGaloisWronskianHolonomy.lean](./BrandtIsotropicFlagAndGaloisWronskianHolonomy.lean).

| Mathematical Result | Lean Declaration(s) |
| :--- | :--- |
| Weighted self-adjointness & mod-$q$ isotropicity equivalence | `weightedSelfAdjoint_inner_mulVec`, `weightedSelfAdjoint_image_ortho_eigenvector`, `weightedNormSq_dvd_iff_isotropic_zmod` |
| Mod-$q$ isotropic Jordan-block flag, converse, and commuting family | `isotropic_jordan_block_flag_of_simple_ker`, `jordan_chain_implies_isotropic`, `commuting_family_simultaneous_isotropic_flag` |
| Weighted adjugate symmetry & $\|v\|_w^2 \mid (\prod w_i)\operatorname{tr}(\operatorname{adj} M)$ | `weighted_adjugate_symm`, `primitive_int_vec_bezout`, `weighted_adjugate_trace_divisibility`, `unweighted_adjugate_trace_dvd`, `commuting_family_adjugate_linear_comb_divisibility` |
| Crest/IPR sandwich, Arakelov–tropical defect, and polynomial transfer | `crest_ipr_universal_sandwich`, `crest_sq_le_dim`, `arakelov_l2_height_eq_tropical_plus_crest_defect`, `weightedNormSq_poly_height_transfer` |
| Parity split, Khatri–Rao trace injectivity, and Kronecker Perron leakage | `parityEven_ortho_parityOdd_and_pythagoras`, `sym_m_eigenform_trace_dictionary_injective`, `kronecker_commuting_pair_norm_mul_and_eig`, `kronecker_perron_leakage_breaks_ramanujan` |
| Discrete $2 \times 2$ square holonomy & additive $L^2$ obstruction | `squareCycle_residue_eq_four_corner`, `additive_squareCochain_exact`, `squareCochain_min_l2_lower`, `hodge_square_holonomy_unifies_vertical_gauge_canonicalLe_and_habiro_excess` |
| CM Galois–Frobenius Wronskian collapse & Brahmagupta norm bound | `cm_galois_wronskian_inert_ramified_collapse_and_shtuka_inhabitation`, `galois_wronskian_brahmagupta_global_norm_and_longforms_completion`, `cubic_siegel_cross_ratio_squarefree_abc_and_roth_exponent_reduction` |
| Reduced Habiro–Wronskian factorization, $2p$ cyclotomic floor, and $p^e$ resonance | `habiro_wronskian_reduced_quotient_exists_eval_one_and_neg_one`, `habiro_quotient_composite_2p_cyclotomic_product_and_l1_floor`, `habiro_quotient_prime_power_derivative_resonance_identity`, `habiro_quotient_prime_power_b_leg_derivative_resonance_identity` |
| Higham condition-number explosion, negative coefficient, and float sign flip | `habiro_quotient_higham_kappa_explosion_and_float_flip` |
