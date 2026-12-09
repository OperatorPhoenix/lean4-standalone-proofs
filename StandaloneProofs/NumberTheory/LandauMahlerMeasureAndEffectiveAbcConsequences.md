# Landau's Mahler-Measure Inequality and Effective Diophantine Consequences of $abc$

## Problem & Main Results

This file establishes three self-contained results: conditional effective Diophantine consequences of an explicit $abc$ bound, an unconditional Blaschke-reflection proof of Landau's Mahler-measure inequality for complex polynomials, and a universal $\sqrt{6}$ Mahler-measure ceiling for the 6-nomial $q$-Frobenius Wronskian.

1. **Effective Fermat–Catalan, Fermat, and Hall bounds from effective $abc$.**
   Let $\operatorname{rad}(n) = \prod_{p \mid n} p$. For all positive integers $a, b, c$ and exponents $p, q, r \in \mathbb{N}$, radical-power collapse gives $\operatorname{rad}(a^p b^q c^r) \mid abc$ and hence $\operatorname{rad}(a^p b^q c^r) \le abc$. Assuming an effective $abc$ inequality $c \le K \operatorname{rad}(abc)^{1 + \varepsilon}$ ($K > 0$, $\varepsilon \ge 0$) for every coprime positive triple $a + b = c$:
   - **Fermat–Catalan / Beal:** every coprime positive solution $x^p + y^q = z^r$ ($p, q, r \ge 1$) satisfies
     $$(z^r)^{1 - (1 + \varepsilon)\left(\frac{1}{p} + \frac{1}{q} + \frac{1}{r}\right)} \le K.$$
   - **Bounded-exponent Fermat:** every coprime positive solution $x^n + y^n = z^n$ ($n \ge 1$) satisfies
     $$z^{n - 3(1 + \varepsilon)} \le K.$$
   - **Hall's conjecture:** every coprime positive pair $x, y$ with $x^3 \neq y^2$ satisfies
     $$\max(x^3, y^2)^{1 - \frac{5}{6}(1 + \varepsilon)} \le K |x^3 - y^2|^{1 + \varepsilon}.$$

2. **Landau's Mahler-measure inequality and Vieta–Binomial converse.**
   For any complex polynomial $P(z) = c \prod_{\alpha \in S} (z - \alpha) \in \mathbb{C}[X]$, define its algebraic Mahler measure $M(P) := |c| \prod_{\alpha \in S} \max(1, |\alpha|)$. Using circle Fourier orthogonality and Parseval's identity, the file proves Landau's inequality
   $$M(P)^2 \le \sum_{k} |P_k|^2 = \|P\|_{L^2(S^1)}^2$$
   for every $P \in \mathbb{C}[X]$, together with the converse coefficient ceiling $|P_k| \le \binom{\deg P}{k} M(P)$ for every index $k$.

3. **Universal $\sqrt{6}$ Mahler-measure bound for the $q$-Frobenius Wronskian.**
   For the $q$-integer $[n]_q = \sum_{j=0}^{n-1} q^j$ and Frobenius $\varphi_R(q) = q^R$, define $\mathcal{W}_R(a, b) = [a]_q \varphi_R([a+b]_q) - \varphi_R([a]_q)[a+b]_q$. Multiplying by $(q - 1)(q^R - 1)$ yields the exact 6-nomial
   $$(q - 1)(q^R - 1)\mathcal{W}_R(a, b) = q^{R(a+b)+a} - q^{Ra+a+b} - q^{R(a+b)} + q^{Ra} + q^{a+b} - q^a.$$
   Whenever $a, b \ge 1$, $R \ge 2$, $Ra \neq a + b$, and $Rb \neq a + b$, all six exponents are pairwise distinct, so its squared $L^2(S^1)$ norm equals $6$ and Landau's inequality gives
   $$M\bigl((q - 1)(q^R - 1)\mathcal{W}_R(a, b)\bigr)^2 \le 6,$$
   uniformly in $a, b, R$.

## How the Proof Works

Part I is direct exponent accounting. For $x^p + y^q = z^r$, set $Z = z^r$. Since $x^p \le Z$, $y^q \le Z$, and $z^r = Z$, radical collapse gives $\operatorname{rad}(x^p y^q z^r) \le xyz \le Z^{1/p + 1/q + 1/r}$. Substituting into $Z \le K \operatorname{rad}(x^p y^q z^r)^{1 + \varepsilon}$ and dividing by $Z^{(1+\varepsilon)(1/p + 1/q + 1/r)}$ gives the Fermat–Catalan bound; specializing $p = q = r = n$ yields the Fermat exponent ceiling, and applying the same step to whichever of $x^3 + |x^3 - y^2| = y^2$ or $y^2 + |x^3 - y^2| = x^3$ holds gives Hall's inequality with exponent $\frac{1}{3} + \frac{1}{2} = \frac{5}{6}$.

Part II avoids Jensen's integral formula by reflecting outer roots across the unit circle. For each root $\alpha$ of $P$, define the Blaschke factor $B_\alpha(X) = X - \alpha$ if $|\alpha| \le 1$, and $B_\alpha(X) = 1 - \bar{\alpha} X$ if $|\alpha| > 1$. When $|z| = 1$, $z\bar{z} = 1$ implies $|1 - \bar{\alpha} z|^2 = |z - \alpha|^2$, so the reflected polynomial $Q(X) = c \prod_{\alpha} B_\alpha(X)$ satisfies $|Q(z)| = |P(z)|$ pointwise on the unit circle. By Parseval's identity on $[0, 2\pi]$, $\sum_k |Q_k|^2 = \sum_k |P_k|^2$. Each factor $B_\alpha$ has degree $1$ and leading-coefficient modulus $\max(1, |\alpha|)$, so the top coefficient of $Q$ has modulus $|Q_{\deg P}| = M(P)$, and therefore $M(P)^2 = |Q_{\deg P}|^2 \le \sum_k |Q_k|^2 = \sum_k |P_k|^2$.

**Worked example.** Take $P(X) = (X - 2)(X - \tfrac{1}{2}) = X^2 - \tfrac{5}{2} X + 1$. Its Mahler measure is $M(P) = 2 \cdot 1 = 2$ and $\|P\|_{L^2(S^1)}^2 = 1 + \tfrac{25}{4} + 1 = \tfrac{33}{4}$. Blaschke reflection replaces $(X - 2)$ by $(1 - 2X)$, giving
$$Q(X) = (1 - 2X)\bigl(X - \tfrac{1}{2}\bigr) = -2X^2 + 2X - \tfrac{1}{2},$$
which preserves $\|Q\|_{L^2(S^1)}^2 = 4 + 4 + \tfrac{1}{4} = \tfrac{33}{4}$ while concentrating $M(P) = 2$ into the leading coefficient $-2$.

## Prior Art & Exact Scope

- **Diophantine conjectures and classical reductions:** D. Masser (1985) and J. Oesterlé (1988, *Séminaire Bourbaki* Exp. 694); H. Darmon & A. Granville (1995, *Bull. London Math. Soc.* 27, 513–543); A. Granville & T. J. Tucker (2002, *Notices AMS* 49(10), 1224–1231); M. Hall Jr. (1971, in *Computers in Number Theory*, Atkin & Birch, eds.).
- **Landau's Mahler-measure inequality:** E. Landau (1905, *Bull. Soc. Math. France* 33, 251–261); K. Mahler (1962, *J. London Math. Soc.* s1-37(1), 341–344).

**Exact scope.** Part I is strictly conditional: each theorem takes an explicit effective $abc$ inequality as a hypothesis and makes no claim toward proving $abc$, Fermat–Catalan, Fermat's Last Theorem, or Hall's conjecture unconditionally. Part II and Part III (Landau's inequality, the Vieta–Binomial bound, and the $\sqrt{6}$ Wronskian Mahler bound) are unconditional theorems for polynomials over $\mathbb{C}$ and $\mathbb{Z}$.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to give self-contained, unconditional Lean 4 formalizations of classical conditional $abc$ consequences (Fermat–Catalan / Beal and Hall's conjecture height bounds) alongside an elementary Blaschke-reflection proof of Landau's Mahler-measure inequality $M(P) \le \|P\|_{L^2(S^1)}$ for every $P \in \mathbb{C}[X]$ and its Vieta–binomial coefficient converse.

## Map to the Lean File

All declarations live in [LandauMahlerMeasureAndEffectiveAbcConsequences.lean](./LandauMahlerMeasureAndEffectiveAbcConsequences.lean).

| Mathematical Result | Lean Declaration(s) |
| :--- | :--- |
| Natural radical divisibility & radical-power collapse $\operatorname{rad}(a^p b^q c^r) \mid abc$ | `radNat`, `radNat_dvd`, `radNat_le`, `radNat_pow_mul_dvd`, `radNat_pow_mul_le` |
| Effective $abc$ $\implies$ Fermat–Catalan / Beal height ceiling | `abc_implies_effective_fermat_catalan` |
| Effective $abc$ $\implies$ bounded-exponent Fermat & Hall's conjecture | `abc_implies_effective_fermat_exponent_bound`, `abc_implies_effective_hall_conjecture` |
| Circle Fourier orthogonality & exact Parseval identity | `integral_exp_int_mul_I_zero_two_pi`, `circle_parseval_poly` |
| Blaschke reflection unit-circle isometry & top-coefficient modulus $= M(P)$ | `blaschkeFactor_unit_circle_norm_eq`, `blaschkeReflect_unit_circle_norm_eq`, `blaschkeReflect_degree_and_top_coeff` |
| Landau's Mahler-measure inequality $M(P)^2 \le \|P\|_{L^2(S^1)}^2$ | `landau_mahler_le_l2_norm`, `landau_mahler_le_l2_norm_of_poly` |
| Converse Vieta–Binomial coefficient bound $|P_k| \le \binom{d}{k} M(P)$ | `poly_coeff_norm_le_choose_mul_mahler` |
| 6-nomial $q$-Frobenius Wronskian identity, $L^2$ norm $= \sqrt{6}$, and $M^2 \le 6$ | `qFrobWronskian_six_nomial_identity`, `qFrobWronskian_six_nomial_l2_sq_eq_six`, `qFrobWronskian_six_nomial_mahler_sq_le_six` |
