# $|T|$-Free `EffectiveSubspace ⇒ Effective abc`, Arakelov–Tropical Height Sandwich, and Cyclotomic Schreier Ramanujan–Cheeger Duality

## Problem & Main Results

This unit formalizes three exact cross-domain theorems uniting Diophantine approximation, archimedean height comparison, and spectral graph theory:

1. **$|T|$-free `EffectiveSubspace (r = 2, R = 3)` implies effective linear `abc`.**
   - For every positive integer $n$, the global product formula holds over its prime factors: $\prod_{p \mid n} |n|_p = n^{-1}$.
   - For coprime positive integers $a + b = c$, evaluating the linear forms $\{x_0, x_1, x_0 + x_1\}$ at $(a, b)$—picking $(x_0, x_1)$ at $\infty$ and at primes $p \mid ab$, and $(x_0, x_0 + x_1)$ at primes $p \mid c$ across $T = \operatorname{supp}(abc)$—gives
     $$\frac{ab}{\max(a,b)^2}\prod_{p \in T} \begin{cases}|a|_p|c|_p & (p \mid c) \\ |a|_p|b|_p & (p \nmid c)\end{cases} = \frac{1}{c \max(a,b)^2} < \frac{1}{\max(a,b)^3}.$$
   - Every nonzero integer covector $(y_0, y_1) \in \mathbb{Z}^2$ orthogonal to coprime $(a, b)$ has height $\max(|y_0|, |y_1|) \ge \max(a, b)$.
   - Consequently, any $|T|$-free `EffectiveSubspace` theorem at $(r=2, R=3)$ with hyperplane height bound $H_{\mathrm{hyp}}$ and prime-sum factor $K_{\mathrm{sub}}$ implies effective linear $abc$:
     $$\log c \le \max\!\left(\log(2 H_{\mathrm{hyp}}),\; K_{\mathrm{sub}} \log \operatorname{rad}(abc) + \log 2\right).$$
   - The exact product-formula identity generalizes to any $r \ge 1$ positive integers $x_1, \dots, x_r$ whose sum $S = \sum x_i$ is coprime to each $x_i$, giving $(S H^r)^{-1}$.

2. **Arakelov–tropical / Fubini–Study–Weil height sandwich.**
   - On any finite nonempty index set $\iota$, define the Weil/tropical height $h_\infty(x) = \max_i \log |x_i|$ and Arakelov $L^p$ height $h_{L^p}(x) = p^{-1}\log\sum_i |x_i|^p$ ($p > 0$).
   - For every nonzero tuple $x : \iota \to \mathbb{R}$,
     $$h_\infty(x) \le h_{L^p}(x) \le h_\infty(x) + \frac{\log |\iota|}{p},$$
     specializing at $p = 2$ to the exact Hermitian Fubini–Study vs. Weil gap $\frac{1}{2}\log |\iota|$.
   - Upper equality holds if and only if all $|x_i|$ are equal, and $h_{L^p}(x) \to h_\infty(x)$ as $p \to \infty$.

3. **Cyclotomic Schreier graph and two-sided Ramanujan–Cheeger duality.**
   - On any finite weighted directed graph $G = (V, E, W)$ with conductance $h_G$, the normalized Laplacian satisfies both halves of discrete Cheeger: $\lambda_2 \le 2 h_G$ and $h_G^2 / 2 \le R(f)$ for all $f \perp_{\deg} 1$.
   - The weighted Dirichlet energy satisfies $\mathcal{E}(f) = \|f\|_{\deg}^2 - 2\sum_e W_e f(\mathrm{src}\,e) f(\mathrm{tgt}\,e)$, yielding bidirectional spectral-gap $\leftrightarrow$ conductance bounds.
   - On the $2$-regular cyclotomic Schreier graph $x \mapsto ux$ on $\mathbb{Z}/N\mathbb{Z}$ ($u \in (\mathbb{Z}/N\mathbb{Z})^\times$), the Dirichlet energy of any real $f$ equals
     $$\mathcal{E}(f) = 2\|f\|_2^2 - \operatorname{Re}\langle T_u^{(1)} f, f\rangle,$$
     where $T_u^{(1)} = U_u + \varphi_u$ is the weight-$1$ cyclotomic Hecke operator.

## How the Proof Works

In Part I, coprimality of $a, b, c$ ensures that at every $p \in \operatorname{supp}(abc)$, whichever of $b$ or $c$ is omitted from the chosen pair satisfies $| \cdot |_p = 1$. The product over $T$ therefore splits into $(\prod_p |a|_p)(\prod_p |b|_p)(\prod_p |c|_p) = (abc)^{-1}$. Multiplying by $ab / \max(a,b)^2$ cancels $ab$ and leaves $(c\max(a,b)^2)^{-1} < \max(a,b)^{-3}$, beating the Subspace threshold $H^{-(2+\varepsilon)}$ for every $\varepsilon < 1$. Because no hyperplane of height below $\max(a,b)$ contains primitive $(a,b)$, the Subspace dichotomy bounds $\log \max(a,b)$ linearly in $\sum_{p \in T} \log p = \log \operatorname{rad}(abc)$.

In Part II, writing $|x_i|^p = \exp(p\log|x_i|)$ identifies $h_{L^p}(x)$ with $\operatorname{LogSumExp}_p(\log|x_i|)$. Bounding $\sum_i \exp(p z_i)$ between $\exp(p \max z)$ and $|\iota|\exp(p \max z)$ gives the sandwich, the equality condition, and the $p \to \infty$ tropical limit.

In Part III, the hard half of Cheeger shifts $f$ by a volume-median $m$, splits $f - m$ into nonnegative parts $g_+, g_-$ each supported on at most half the total volume, applies a finite threshold-sweep discrete coarea identity on the sorted values of $g^2$, and finishes by Cauchy–Schwarz. For the cyclotomic Schreier graph, shifting the index by the bijection $x \mapsto u^{-1} x$ pairs $\langle U_u f, f\rangle$ and $\langle \varphi_u f, f\rangle$ into twice the graph adjacency sum.

**Worked example.** Take the coprime triple $(a, b, c) = (1, 8, 9)$ with $T = \{2, 3\}$ and $\max(a, b) = 8$. The archimedean factor is $1 \cdot 8 / 8^2 = 1/8$. At $p = 2 \nmid 9$, $|1|_2 |8|_2 = 1/8$; at $p = 3 \mid 9$, $|1|_3 |9|_3 = 1/9$. Their product is $(1/8)(1/8)(1/9) = 1/576 < 1/512 = 8^{-3}$. Any nonzero orthogonal covector satisfies $y_0 + 8 y_1 = 0$, forcing $\max(|y_0|, |y_1|) \ge 8 = \max(a, b)$.

## Prior Art & Exact Scope

- **Subspace Theorem and $abc$ reductions:** D. Masser (1985); J. Oesterlé (1988), *Sém. Bourbaki* Exp. 694; W. M. Schmidt (1972), *Ann. Math.* 96; H. P. Schlickewei (1977); J.-H. Evertse & H. P. Schlickewei (2002); P. Vojta (1987), *LNM* 1239; N. D. Elkies (1991), *IMRN*; E. Bombieri (1994); A. Granville & T. J. Tucker (2002), *Notices AMS*. **Provenance:** `Mechanization of Known Theorem` / `Conditional Reduction / Cross-Domain Bridge`.
- **Interface attribution:** Part I models and analyzes the $|T|$-free `EffectiveSubspace` interface at $(r = 2, R = 3)$ from **Levent Alpöge's** public Lean 4 archive `statements_only.tar.gz` (December 7, 2026), clarifying why $|T|$-freeness distinguishes it from the classical $|T|$-dependent Schmidt–Schlickewei theorem.
- **Arakelov heights and discrete Cheeger duality:** Standard archimedean local height comparison; J. Cheeger (1970); N. Alon & V. D. Milman (1985). **Provenance:** `Mechanization of Known Theorem` / `Conditional Reduction / Cross-Domain Bridge`.
- **Exact scope:** `t_free_effective_subspace_r2_R3_implies_effective_abc` is strictly conditional on its explicit Subspace `Prop` hypothesis; no unconditional proof of $abc$ or Effective Subspace over $\mathbb{Q}$ is proved or claimed. All product-formula identities, height sandwiches, Cheeger inequalities, and Schreier–Hecke identities are unconditional theorems over finite sets and finite graphs.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to test whether the $\lvert T \rvert$-free effective Subspace bound (with $r = 2, R = 3$) is strictly equivalent to effective linear $abc$ over $\mathbb{Q}$, and to connect Arakelov $L^p$ and tropical LogSumExp height inequalities with Ramanujan–Cheeger spectral gaps on cyclotomic Schreier graphs. All conditional equivalences and height sandwiches were independently verified against exact-arithmetic test cases.

## Map to the Lean File

All declarations live in [EffectiveSubspaceAbcAndTropicalHeightEquivalence.lean](./EffectiveSubspaceAbcAndTropicalHeightEquivalence.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Global product formula $\prod_{p \mid n} \lvert n\rvert_p = n^{-1}$ | `padicNormFactor`, `padicNormFactor_prod_eq_inv`, `padicNormFactor_prod_superset` |
| Exact $(r=2, R=3)$ `abc` Subspace product $= (c \max(a,b)^2)^{-1} < \max(a,b)^{-3}$ | `abc_subspace_exact_product_formula`, `abc_subspace_product_le_inv_cube` |
| Primitive orthogonal hyperplane height floor $\max(a,b) \le \max(\lvert y_0\rvert, \lvert y_1\rvert)$ | `coprime_orthog_hyperplane_height_ge` |
| Conditional $\lvert T\rvert$-free `EffectiveSubspace (r=2, R=3)` $\Rightarrow$ effective linear `abc` | `radNat`, `t_free_effective_subspace_r2_R3_implies_effective_abc` |
| $r$-term multi-variable Subspace product-formula identity | `multi_term_subspace_exact_product_formula` |
| LogSumExp & Arakelov–tropical / Fubini–Study–Weil height sandwich | `logSumExp_sandwich`, `tropicalHeight`, `arakelovLpHeight`, `arakelov_lp_tropical_height_sandwich`, `arakelov_fubini_study_tropical_sandwich` |
| Balanced equality characterization & $p \to \infty$ tropical limit | `arakelov_lp_height_eq_upper_iff_balanced`, `arakelov_lp_height_tendsto_tropical` |
| Weighted-graph Cheeger inequalities & spectral-gap $\leftrightarrow$ conductance duality | `cheeger_upper_bound`, `cheeger_lower_bound_rayleigh`, `dirichletEnergy_eq_degNormSq_sub_two_adj`, `spectral_gap_implies_cheeger_conductance`, `cheeger_conductance_implies_spectral_bound` |
| $2$-regular cyclotomic Schreier graph & Dirichlet–Hecke energy identity | `cyclotomicSchreierGraph`, `cyclotomicSchreierGraph_deg`, `cyclotomic_schreier_dirichlet_eq_hecke` |
