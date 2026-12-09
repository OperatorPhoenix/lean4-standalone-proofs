# Wagner $q$-Hodge Complex, Quantum Dilogarithm Pentagon, Bost & Gasbarri–Herblot Slopes, and Rallis Seesaw Duality

## Problem & Main Results

This file formalizes five algebraic and arithmetic-geometric mechanisms over $\mathbb{Z}[q]$, $(\mathbb{Z}[q])[x]$, and finite definite lattice fibers:

1. **Wagner $q$-Hodge differential in dimension $d = 1$ with zero inverted primes.**
   Over $(\mathbb{Z}[q])[x]$, define $D_{q,\mathrm{Hodge}}(F)(q, x) = F(q, qx) - F(q, x)$ and the diagonal Frobenius $\Phi_n(q, x) = (q^n, x^n)$. Although no $q$-integer $[n]_q$ ($n \ge 2$) is a unit in $\mathbb{Z}[q]$, the $(q - 1)$-scaled operator $D_{q,\mathrm{Hodge}}$ acts on coefficients by $(q - 1)[m]_q F_m(q)$, satisfies the $q$-twisted Leibniz rule, commutes identically with every $\Phi_n$ over $\mathbb{Z}$, preserves every Pochhammer ideal $(q;q)_N$, places every $(pk)$-th coefficient in $([p]_q)$, and recovers logarithmic differentiation $m F_m(1)$ at $q = 1$. For the $q$-factorial $[d]_q! = \prod_{j=1}^d [j]_q$, evaluation at $q = 1$ gives $d!$, so $p \mid ([d]_q!)(1) \iff p \le d$ (showing why $d = 1$ inverts no primes).

2. **Finite quantum dilogarithm and five-term Bloch–Steinberg pentagon.**
   The polynomial $(x;q)_N = \prod_{k=0}^{N-1} (1 - q^k x) \in (\mathbb{Z}[q])[x]$ obeys $(1 - x)(qx; q)_N = (1 - q^N x)(x; q)_N$, yielding the logarithmic residue
   $$(1 - x)\, D_{q,\mathrm{Hodge}}((x;q)_N) = -(q - 1)[N]_q\, x\,(x;q)_N,$$
   flat modulo $q^N - 1$ at all $N$-th roots of unity. Over any field $K$ and commutative ring $R$, for any two multiplicative-to-additive homomorphisms $v, w : K^\times \to R$, the five Bloch cross-ratios
   $$\left(x,\; y,\; \frac{1-x}{1-xy},\; 1-xy,\; \frac{1-y}{1-xy}\right)$$
   satisfy $\sum_{j=1}^5 \bigl(v(u_j) w(1 - u_j) - v(1 - u_j) w(u_j)\bigr) = 0$.

3. **Bost formal-disc jet slopes and supercritical algebraicity.**
   Along a 1-dimensional formal curve germ, jet subquotients have ranks $r_i \in \{0, 1\}$, forcing $R_D(R_D - 1) \le 2 W_D \le 2 R_D N$ for $R_D = \sum_{i=0}^N r_i$ and $W_D = \sum_{i=0}^N i r_i$. Under step bounds $d_i \le r_i(\mu_0 - i\gamma)$ with capacity surplus $\gamma > 0$ and quotient floor $R_{\mathrm{eval}}\mu_{\min} \le \sum d_i$, the evaluated rank satisfies the $N$-independent ceiling
   $$\gamma(R_{\mathrm{eval}} - 1) \le 2(\mu_0 - \mu_{\min}).$$
   On a surface section bundle of rank $(D + 1)^2$ with slope spread $\mu_0 - \mu_{\min} \le c_1 D + c_0$, any $D \ge 1$ with $2(c_1 + c_0) < \gamma(D + 2)$ guarantees a nonzero algebraic curve equation vanishing on the formal disc. Alongside this, Hasse–Schmidt divided-power derivatives stay inside any valuation subring $O \subseteq R$, whereas naive Kähler derivatives accumulate denominator products $\prod_{j=0}^{2k-1} j! \ge (k!)^k$.

4. **Gasbarri–Herblot multi-point Blaschke slopes.**
   Replacing a single jet filtration by $M$ distinct point evaluations with $r_s \in \{0, 1\}$ sharpens the jet-weight bracket to the exact identity
   $$2\sum_{s < M} r_s \sum_{t < s} r_t = R_{\mathrm{eval}}(R_{\mathrm{eval}} - 1),$$
   producing $\gamma(R_{\mathrm{eval}} - 1) \le 2(\mu_0 - \mu_{\min} + h_{\max})$ and a Bézout rational-point count ceiling $|\mathrm{pts}| \le D d_{\mathrm{curve}}$.

5. **Lubin–Tate height-2 duality and Kudla–Rallis seesaw.**
   For $f_p(T) = pT + T^{p^2}$ ($p \ge 2$), $f_p^{[k]}(t) \equiv t^{p^{2k}} \pmod{p}$ globally while $f_p^{[k]}(pz) \equiv p^{k+1} z \pmod{p^{k+2}}$ locally, giving exact valuation $v_p(f_p^{[k]}(pz)) = k + 1$ when $p \nmid z$. On finite definite fibers $X_1, X_2, Y$, swapping summation order proves the split-theta seesaw identity; on the diagonal over $\mathbb{Z}$, positivity of the self-pairing is equivalent to non-vanishing of the theta lift, forcing $p^E \le B$ whenever every coordinate is divisible by $p^E$ and bounded by $B$.

## How the Proof Works

In Section 1, the obstruction against naive Jackson $q$-differentiation follows by evaluating $u(q)[n]_q = 1$ at $q = 1$: since $[n]_1 = n \ge 2$ has no inverse in $\mathbb{Z}$, no polynomial $u \in \mathbb{Z}[q]$ can invert $[n]_q$. Retaining the factor $(q - 1)$ inside $D_{q,\mathrm{Hodge}}(F) = F(q, qx) - F(q, x)$ eliminates all denominators, and verifying on monomials $x^m \mapsto q^{nm} x^{nm}$ proves exact commutation with $\Phi_n$.

In Sections 3 and 4, algebraization comes from comparing quadratic vanishing weight against linear slope spread. **Worked example of the sharp jet-weight bracket:** when the first $R$ jets are all linearly independent ($r_0 = \dots = r_{R-1} = 1$, zero gaps), the weight is $W_D = \sum_{i=0}^{R-1} i = R(R-1)/2$, attaining equality in $R_D(R_D - 1) \le 2 W_D$. Any gap pushes mass to larger $i$ and strictly raises $W_D$. Combining $\gamma R(R-1) \le 2\gamma W_D \le 2 R(\mu_0 - \mu_{\min})$ and cancelling $R \ge 1$ yields the $N$-independent ceiling $\gamma(R - 1) \le 2(\mu_0 - \mu_{\min})$. Once the ambient rank $(D+1)^2$ exceeds $1 + 2(c_1 D + c_0)/\gamma$, linear algebra guarantees a nonzero kernel section.

In Section 5, the Lubin–Tate $p$-adic congruence proceeds by induction on $k$: assuming $u = f_p^{[m]}(pz) \equiv p^{m+1} z \pmod{p^{m+2}}$, the nonlinear term $u^{p^2}$ is divisible by $p^{(m+1)p^2}$, and because $p \ge 2$ gives $(m+1)p^2 \ge 4(m+1) \ge m + 3$, it vanishes modulo $p^{m+3}$. The seesaw identity is a finite Fubini exchange of sums over $X_2$ and $Y$.

## Prior Art & Exact Scope

- **$q$-Hodge complexes and Habiro ring:** F. Wagner (2024, arXiv:2410.23078; 2025, arXiv:2510.04782); P. Scholze (2017, *Ann. Fac. Sci. Toulouse* 26(5), 1163–1192); K. Habiro (2004, *Publ. RIMS* 40(4), 1127–1146).
- **Quantum dilogarithm and Bloch–Steinberg pentagon:** S. Garoufalidis, P. Scholze, C. Wheeler & D. Zagier (2024, arXiv:2412.04241); A. A. Suslin (1990) and S. Bloch on the Bloch group $\mathcal{B}(K)$.
- **Arakelov slope method and formal-disc interfaces:** J.-B. Bost (2001, *Publ. Math. IHÉS* 93, 161–221; 2020, *Prog. Math.* 334, Birkhäuser); D. R. Grayson (1984, *Comment. Math. Helv.* 59, 600–634); C. Gasbarri (2010); M. Herblot (2012). The formal-disc evaluation slope interface reflects Levent Alpöge's public Lean 4 archive `statements_only.tar.gz` (December 7, 2026).
- **Formal groups and seesaw duality:** J. Lubin & J. Tate (1965, *Ann. Math.* 81, 380–387); S. A. Stepanov (1969); S. S. Kudla (1984, *Prog. Math.* 46, 244–268); S. Rallis (1984).

**Exact scope.** Sections 1–2 formalize the 1-dimensional polynomial algebraic core of Wagner's $q$-Hodge operator and finite $(x;q)_N$, not derived or condensed $\infty$-categorical cohomology or analytic Chern–Simons invariants. Sections 3–4 prove abstract filtration, rank-ceiling, and polynomial root-counting bounds; they do not construct supercritical adelic formal discs on curves of genus $g \ge 2$ or prove Effective Mordell or the $abc$ conjecture. Section 5 treats finite-fiber seesaw sums and elementary congruences for $f_p(T) = pT + T^{p^2}$, not global automorphic theta lifts.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to formalize zero-inverted-prime Wagner $q$-Hodge complexes in dimension $d = 1$, Bost's supercritical formal-disc jet-evaluation slope method for effective algebraicity, Kudla–Rallis definite-theta seesaw bilinear duality, and Gasbarri–Herblot multi-point Blaschke slopes. The Hasse–Schmidt vs. Kähler factorial denominator comparison explains why naive Kähler differentials suffer $\prod j! \ge (k!)^k$ denominator blowup in characteristic $0$.

## Map to the Lean File

All declarations live in [WagnerQHodgeBostSlopeAndRallisSeesaw.lean](./WagnerQHodgeBostSlopeAndRallisSeesaw.lean).

| Mathematical Result | Lean Declaration(s) |
| :--- | :--- |
| Non-invertibility of $[n]_q$ ($n \ge 2$) in $\mathbb{Z}[q]$ | `jackson_qInt_not_unit_in_habiro_base` |
| $D_{q,\mathrm{Hodge}}$ coefficient law, twisted Leibniz, and $\Phi_n$-commutation | `wagner_qhodge_coeff_and_twisted_leibniz`, `wagner_qhodge_bivariate_frobenius_comm` |
| $(q;q)_N$-descent, all-primes Cartier kernel, $q = 1$ limit, and $[d]_q!$ threshold | `wagner_qhodge_pochhammer_descent_and_cartier_kernel`, `wagner_qfactorial_eval_one_and_prime_inversion_threshold` |
| Finite $(x;q)_N$ shift equation, $q$-Hodge residue, and mod $(q^N - 1)$ flatness | `bloch_qpochhammer_qshift_difference_equation`, `bloch_qpochhammer_wagner_qhodge_abc_residue_and_cyclotomic_flatness` |
| Five-term Bloch–Steinberg wedge pentagon cocycle | `bloch_steinberg_five_term_pentagon_cocycle` |
| 1D formal-disc jet weight bracket & Bost evaluation slope inequality | `bost_curve_germ_jet_weight_bracket`, `bost_isdisc_jet_evaluation_slope_inequality` |
| Hasse–Schmidt integrality vs. Kähler factorial denominator blowup | `hasse_schmidt_jet_integrality_vs_kahler_factorial_blowup` |
| Supercritical $N$-independent rank ceiling & surface algebraization threshold | `bost_supercritical_isdisc_evaluated_rank_bound`, `bost_isdisc_surface_effective_algebraicity_kernel`, `bost_isdisc_explicit_degree_threshold_sufficient` |
| Gasbarri–Herblot multi-point Blaschke weight, rank ceiling, and Bézout bound | `gasbarri_herblot_multipoint_blaschke_exact_quadratic_weight`, `gasbarri_herblot_multipoint_slope_and_rank_ceiling`, `gasbarri_bezout_multipoint_rational_point_count_bound` |
| Lubin–Tate height-2 mod-$p$ vs. $p$-adic valuation duality | `lubin_tate_height2_stepanov_mod_p_and_padic_duality` |
| Rallis seesaw split-theta identity, diagonal positivity, and $p^E$ floor | `rallis_seesaw_split_theta_identity`, `rallis_seesaw_diagonal_self_pairing_pos_iff`, `rallis_seesaw_iterated_divisibility_archimedean_floor` |
