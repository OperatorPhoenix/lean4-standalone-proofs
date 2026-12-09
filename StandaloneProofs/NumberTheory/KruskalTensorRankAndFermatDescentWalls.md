# Binary Fermat Tensor-Rank Rigidity, Cyclotomic Polynomial Fermat Descent, 1-Point Effectivity Walls, and Orbifold BMY Base-Change Envelopes

## Problem & Main Results

This unit collects derivative-free Fermat rigidity theorems over $\mathbb{R}$ and $K[X]$, quantitative barriers against naive 1-point Diophantine effectivity shortcuts, and orbifold Bogomolov–Miyaoka–Yau (BMY) slope and base-change mechanics:

1. **Derivative-free binary Fermat rigidity and identifiability.**
   - Over $\mathbb{R}$, no nontrivial identity $\sum_{j=1}^3 c_j (a_j x + b_j y)^5 = 0$ holds for pairwise non-proportional linear forms $(a_j, b_j)$ and $c_j \neq 0$.
   - Likewise, no nontrivial binary cubic identity $c_1(a_1 x + b_1 y)^3 + c_2(a_2 x + b_2 y)^3 = c_3(a_3 x + b_3 y)^3$ holds when $(a_1, b_1), (a_2, b_2)$ are linearly independent and $c_1, c_2 \neq 0$.
   - Any two agreeing $3$-term binary quintic power sums are equal up to permutation and rescaling.

2. **Derivative-free cyclotomic UFD polynomial Fermat descent.**
   - Over any algebraically closed field $K$ containing a primitive $N$-th root of unity $\zeta$ ($N \ge 3$), there is no non-constant coprime solution $a^N + b^N = c^N$ in $K[X]$, proved purely by cyclotomic factorization and degree descent without derivatives.

3. **Three 1-point effectivity walls.**
   - *Rational-map Roth collapse:* for $e \ge 3$, $r \ge 2$, and map degree $D \ge e(r-1)+1$, the pushed-forward exponent collapses to $r(2+\varepsilon)/D \le 1 + \varepsilon/2$ (below $2$ for $\varepsilon < 2$).
   - *Pushforward `abc` quality ceiling:* for a degree-$D \ge 2$ map $\mathbb{P}^1 \to \mathbb{P}^1$ and $q > 1$, $D/(D - 1 + 1/q) < \min(q, D/(D-1)) \le 2$.
   - *1-variable Minkowski collision:* for $1 \le j \le k$, $1 \le jk/(k+1-j)$, and the trivial power $(yX - x)^j$ vanishes at $x/y$ while evaluating at $\alpha$ to $y^j(\alpha - x/y)^j$.

4. **Orbifold BMY base-change envelopes, $A_{m-1}$ charts, and thickness–conductance crush.**
   - Extending $\rho(g, s)$ to any Chern ratio $C > 2$,
     $$\rho_C(g, s) = \min_{\alpha \in [0,1]} \bigl(2(C-2)(g-1)(1-\alpha) + C s \alpha^2\bigr)$$
     arises as the tame base-change envelope ($\alpha = 1/e$) of the no-boundary orbifold bound, with exact node-thickness $\delta$-cancellation inside $c_1^2 \le C c_2^{\mathrm{orb}}$ ($C = 4$ giving slope $2$; $C = 3$ giving slope $1$).
   - Over any commutative ring $R$, $u \mapsto x^m, v \mapsto y^m$ defines a $\mu_m$-invariant chart $R[u,v]/(uv - p^m) \to R[x,y]/(xy - p)$ without base-changing $R$.
   - By Cauchy–Schwarz, $(\sum |E_\ell| N_\ell)^2 \le \delta\,\Sigma_{\mathrm{cond}}$; uniform thickness $m_{\ell,q} \ge m_{\min}$ crushes $(m_{\min} - M/m_{\min})\sum |E_\ell| N_\ell \le A$ whenever $\delta \le M\Sigma_{\mathrm{cond}} + A$.

5. **Tame conservation, diagonal-quartic `EffectiveMordell ⇒ abc`, and Kähler collapse.**
   - Under any tame extension of degree $D = \sum e_w f_w$, radical loss and discriminant gain sum to $N$ ($\operatorname{rad}_F(x) + d_F$ is conserved), and canonical height bounds on $F_n$ ($n \ge 4$) transfer to $abc$ with slope $A(n-1)/(n-3)$.
   - Every solution to $r_1 s_1^4 + r_2 s_2^4 = r_3 s_3^4$ gives explicit points $P_1, P_2, P_3$ on three $j = 1728$ CM elliptic curves linked by $x(P_2)x(P_3) = r_2 r_3 x(P_1)$. Stripping $4$-th powers ($a = r s^4$ with $r \le \operatorname{rad}(a)^3$) turns any linear height bound $\log s_3 \le C \log \max(r_i) + B$ on diagonal quartics into effective $abc$ with slope $12C + 3$.
   - Any $\mathbb{Z}$-derivation obeys $D(p^q\alpha) = p^q D\alpha$, annihilating $D(p^q\alpha)$ whenever $p \cdot D\alpha = 0$; on $\mathbb{P}^1\setminus\{0,1,\infty\}$, global single-form cancellation ($= 0$) separates from local optimal pluriform sums ($= m\log\max(a,b)$).

## How the Proof Works

For binary quintics, expanding $\sum_{j=1}^3 c_j (a_j x + b_j y)^5$ extracts the moments $M_k = \sum_j c_j a_j^k b_j^{5-k}$. The $3 \times 3$ shifted Sylvester catalecticant $H_t(r, s) = M_{r+s+1} + t M_{r+s}$ factors as $V^\top \operatorname{diag}(c_j(a_j + t b_j)) V$, where $V$ is the quadratic Vandermonde matrix with $\det V = \prod_{i>j}(a_i b_j - a_j b_i) \neq 0$. Choosing $t \in \mathbb{R}$ so $a_j + t b_j \neq 0$ forces $\det H_t \neq 0$, blocking vanishing. For identifiability, the cubic kernel vector encoding $Q(x, y) = \prod_{k=0}^2 (b_k x - a_k y)$ annihilates the $3 \times 4$ moment matrix; inverting $(V')^\top$ forces every $(a'_j, b'_j)$ to be a root of $Q$, hence a scalar multiple of some $(a_{\sigma(j)}, b_{\sigma(j)})$.

In polynomial Fermat descent, factoring $c^N - b^N = \prod_{k=0}^{N-1}(c - \zeta^k b) = a^N$ produces pairwise coprime factors. Because $K[X]$ is a UFD and $K$ is algebraically closed, each factor is an $N$-th power $u_k^N$ of degree $< \max(\deg b, \deg c)$. Eliminating $b$ and $c$ among $u_0^N, u_1^N, u_2^N$ creates a strictly smaller-degree coprime Fermat solution, contradicting strong induction on degree.

**Worked example.** On $(a, b, c) = (1, 16, 17)$, $4$-th power stripping yields $(r_1, s_1) = (1, 1)$, $(r_2, s_2) = (1, 2)$, $(r_3, s_3) = (17, 1)$, solving $1\cdot 1^4 + 1\cdot 2^4 = 17\cdot 1^4$. The three $j = 1728$ CM elliptic points are $P_1 = (17/4, 17/8)$, $P_2 = (17, 68)$, and $P_3 = (17/4, 289/8)$, checking $x(P_2) x(P_3) = 17 \cdot (17/4) = r_2 r_3 x(P_1)$.

## Prior Art & Exact Scope

- **Binary form rigidity & tensor uniqueness:** J. J. Sylvester (1851), *An essay on canonical forms*; J. B. Kruskal (1977), *Linear Algebra Appl.* 18(2), 95–138; N. D. Sidiropoulos & R. Bro (2000), *J. Chemometrics* 14(3), 229–239. **Provenance:** `Conditional Reduction / Cross-Domain Bridge` / `Mechanization of Known Theorem`.
- **Cyclotomic polynomial Fermat descent:** Classical UFD infinite descent over algebraically closed $K[X]$. **Provenance:** `Mechanization of Known Theorem`.
- **Arithmetic BMY, orbifold Euler numbers, Xiao slope, and diagonal-quartic reductions:** G. Xiao (1987), *Math. Ann.* 276(3); A. N. Parshin (1988), *Prog. Math.* 75; L. Moret-Bailly (1990), *Astérisque* 183; N. D. Elkies (1991), *IMRN* 1991(7); A. Langer (2003), *Proc. LMS* (3) 86(2); P. Vojta (1987), *LNM* 1239. **Provenance:** `Mechanization of Known Theorem` / `Conditional Reduction / Cross-Domain Bridge`.
- **1-point walls, variational `bmyRhoC`, and interface attribution:** The orbifold function `bmyRho`, `FormsLe` local-global mismatch, and slope conventions analyze interfaces in **Levent Alpöge's** public Lean 4 `statements_only.tar.gz` (December 7, 2026). **Provenance:** `Exact Sharpening / Boundary Counterexample`.
- **Exact scope:** No unconditional proof of $abc$, Effective Roth, Effective Mordell, arithmetic BMY, or Fermat's Last Theorem over $\mathbb{Z}$ or $\mathbb{Q}$ is proved or claimed. Polynomial Fermat descent relies on $K[X]$ being a UFD with $K^\times = (K^\times)^N$ and does not transfer to $\mathbb{Z}[\zeta_N]$; all Diophantine height and slope transfers are strictly conditional on their stated `Prop` hypotheses.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to map derivative-free routes to polynomial and binary Fermat rigidity (via Kruskal 3-way tensor uniqueness and cyclotomic UFD descent) alongside orbifold Bogomolov–Miyaoka–Yau base-change slope envelopes and 1-point effectivity barriers. These bounds clarify where naive rational-map pushforwards and Minkowski-box arguments hit exact algebraic ceilings without implying unconditional Diophantine results over $\mathbb{Z}$.

## Map to the Lean File

All declarations live in [KruskalTensorRankAndFermatDescentWalls.lean](./KruskalTensorRankAndFermatDescentWalls.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Binary cubic & quintic Fermat impossibility and $3$-term identifiability | `binary_fermat_quintic_impossibility_of_kruskal`, `binary_fermat_cubic_impossibility_of_kruskal`, `binary_quintic_three_term_identifiable_of_kruskal` |
| Derivative-free cyclotomic UFD polynomial Fermat descent ($N \ge 3$) | `poly_pow_sub_pow_eq_prod_roots`, `poly_exists_pow_of_isCoprime_mul_eq_pow`, `poly_fermat_derivative_free_descent` |
| Rational-map Roth collapse, `abc` quality ceiling & 1-var Minkowski trap | `rational_map_roth_exponent_collapse`, `pushforward_abc_quality_ceiling`, `minkowski_1var_threshold_collision`, `minkowski_trivial_power_infiltration` |
| Thickness–conductance Cauchy–Schwarz & asymptotic-Fermat crush | `thickness_conductance_cauchy_schwarz`, `asymptotic_fermat_orbifold_crush` |
| Variational `bmyRhoC` base-change envelope & $C=4$ vs. $C=3$ slopes | `bmyRhoC`, `bmyRhoC_eq_min_orbifold_interp`, `bmyRhoC_base_change_envelope`, `orbifold_delta_cancellation_equiv`, `bogomolov_four_vs_miyaoka_three_slopes` |
| Arithmetic $A_{m-1}$ quotient chart & $\mu_m$-invariance over any ring | `NodeRingA`, `aSingularityQuotientMap`, `aSingularityMuAction`, `aSingularityQuotientMap_is_mu_invariant` |
| Tame $\operatorname{rad}_F + d_F$ conservation, Fermat-lift slope & graph trap | `tame_rad_plus_disc_conservation`, `fermat_lift_slope_transfer`, `fermat_tower_graph_trap` |
| Diagonal quartic $\to$ triple CM elliptic curves & `EffectiveMordell ⇒ abc` | `twisted_fermat_quartic_triple_cm_elliptic`, `fourth_power_strip_exists`, `linear_mordell_diagonal_quartics_implies_abc` |
| $d(p) = 0$ Kähler collapse & local-vs.-global `FormsLe` mismatch | `kahler_int_pow_collapse`, `kahler_tame_different_annihilation`, `formsLe_local_global_mismatch` |
