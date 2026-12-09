# Polynomial Mason–Stothers, Witt Carry Cocycles, and the $p$-Wronskian Multiplicity Trap

## Problem & Main Results

Over a polynomial ring $K[X]$, the $abc$ conjecture is an elementary theorem (Mason–Stothers): for any field $K$ of arbitrary characteristic and pairwise coprime nonzero polynomials $a + b = c$ with nonzero Wronskian $W(a, b) = ab' - a'b \neq 0$,

$$\max(\deg a, \deg b, \deg c) + 1 \le \deg\!\left(\frac{abc}{\gcd(abc, (abc)')}\right).$$

This unit places that characteristic-free polynomial theorem alongside the exact algebraic obstructions that block the same argument over $\mathbb{Z}$, together with the Frey–Hellegouarch carry identities and orbifold Bogomolov–Miyaoka–Yau (BMY) slope mechanics:

1. **Local-only and $\mathbb{Z}$-derivation barriers.**
   - For any finite set of primes $S$ and exponent $e \in \mathbb{N}$, there exist coprime positive integers $a + b = c$ with $p^e \mid c$ for every $p \in S$. Thus no finite-prime local test can bound $\log c / \log \operatorname{rad}(abc)$.
   - Every additive Leibniz derivation $D : \mathbb{Z} \to M$ into any $\mathbb{Z}$-module $M$ vanishes identically ($D = 0$).

2. **Buium–Borger $p$-derivations and prime-indexed $H^2(\mathbb{F}_p, \mathbb{F}_p)$.**
   - The Fermat quotient $\delta_p(n) = (n - n^p)/p$ drops $p$-adic multiplicity ($p^e \mid n \implies p^{e-1} \mid \delta_p(n)$ for $e \ge 2$) and obeys the $\Lambda$-ring multiplicative Leibniz law $\delta_p(ab) = a^p\delta_p(b) + b^p\delta_p(a) + p\delta_p(a)\delta_p(b)$.
   - Its additive defect is the symmetric Witt carry $2$-cocycle $C_p(a, b) = ((a+b)^p - a^p - b^p)/p$, obeying $\delta_p(a+b) = \delta_p(a) + \delta_p(b) - C_p(a, b)$ and archimedean blowup $a^{p-1} b \le C_p(a, b)$.
   - Reducing modulo $p$ gives a nonzero cohomology class $[C_p \bmod p] \in H^2(\mathbb{F}_p, \mathbb{F}_p)$ for every prime $p$, coinciding literally at $p = 2$ with the nonsplit extension $1 \to C_2 \to C_4 \to C_2 \to 1$.
   - For every odd prime $p$, $C_p(a,b) = ab(a+b)\,Q_p(a,b)$ with $p \nmid Q_p(a,b)$ whenever $\gcd(a,b)=1$ and $p \mid ab(a+b)$, giving exact valuation conservation: $p^e \mid C_p(a,b) \iff p^e \mid ab(a+b)$.

3. **Frey–Hellegouarch carry ratio.**
   - The first odd carry polynomials satisfy $C_3 = ab(a+b)$, $C_5 = ab(a+b)(a^2+ab+b^2)$, $C_7 = ab(a+b)(a^2+ab+b^2)^2$, and $C_3 C_7 = C_5^2$.
   - For $E_{a,b} : y^2 = x(x-a)(x+b)$, the Weierstrass invariants satisfy $c_4^3 - c_6^2 = 1728\Delta$, the $j$-invariant obeys the exact division-free carry ratio $c_4^3 C_3^5 = 256\,\Delta\,C_5^3$ (i.e. $j(E_{a,b}) = 256 C_5^3 / C_3^5$), and $\operatorname{rad}(\Delta) \mid 2\operatorname{rad}(abc)$.

4. **Single-prime $p$-Wronskian multiplicity trap.**
   - Defining $W_p(a, b) = a^p\delta_p(b) - b^p\delta_p(a)$ gives $p\,W_p(a, b) = ab(a^{p-1} - b^{p-1})$ and $p$-adic multiplicity drop ($p^e \mid ab(a+b) \implies p^{e-1} \mid W_p(a, b)$ for odd $p$ and $e \ge 1$).
   - However, for every odd prime $p$ and every $q$ coprime to $p$, $q^e \mid ab(a+b) \implies q^e \mid W_p(a, b)$ with zero multiplicity drop.

5. **Orbifold BMY and genus-2 Picard–Parshin anatomy.**
   - For genus $g \ge 2$ and conductance $s > 0$, the piecewise-hyperbolic function $\rho(g, s)$ satisfies the variational identity
     $$\rho(g, s) = \min_{\alpha \in [0,1]} \bigl(2(g-1)(1-\alpha) + 3s\alpha^2\bigr).$$
   - Noether's formula $12\lambda = \kappa + \delta$ combined with Xiao's slope inequality $\kappa \ge \frac{4(g-1)}{g}\lambda$ gives $\delta \le \frac{2g+1}{g-1}\kappa$, amplifying any $\kappa \le (2g-2+\varepsilon)\Delta + \tau$ to discriminant slope $4g+2$.
   - On the genus-$2$ curve $Y^3 = X^2(X-c)(X-a)$, the vertical Wronskian vanishes at the collar midpoint $X^2 = \lambda$, integral scaling shifts $\det\deg(2) - \det\deg(1)$ by $2\log c$, and tame bad primes of node thickness $e \ge 9$ place the Theta-graph conductance $s = 3/e$ in the linear regime $\rho(2, 3/e) = 9/e \le 1$.

## How the Proof Works

In $K[X]$, differentiating $a + b = c$ yields the three-way Wronskian equality $W(a,b) = W(a,c) = W(c,b)$. Pairwise coprimality of $a, b, c$ gives $\gcd(abc, (abc)') \mid \gcd(a,a')\gcd(b,b')\gcd(c,c)$, and each factor divides $W(a,b)$. Because $W(a,b) \neq 0$, its degree is at least $\deg \gcd(abc, (abc)')$ and at most $\deg u + \deg v - 1$ for every pair $\{u,v\} \subset \{a,b,c\}$. Subtracting from $\deg(abc) = \deg a + \deg b + \deg c$ gives the Mason–Stothers bound without dividing by integer exponents, so it holds in every characteristic.

Over $\mathbb{Z}$, replacing $d/dX$ with $\delta_p$ breaks three-way symmetry by the carry cocycle: $W_p(a, a+b) - W_p(a, b) = -a\,C_p(a, b)$. Moreover, because $p - 1$ is even for every odd prime $p$, $a + b$ divides $a^2 - b^2$ which divides $a^{p-1} - b^{p-1}$, forcing $ab(a+b) \mid p\,W_p(a,b)$. Any coprime prime power $q^e \mid ab(a+b)$ cancels nothing against $p$ and divides $W_p(a,b)$ intact.

To prove $[C_p \bmod p] \neq 0 \in H^2(\mathbb{F}_p, \mathbb{F}_p)$, sum $C_p(k, 1)$ over $k = 0, \dots, p - 1$: multiplying by $p$ telescopes $\sum_{k=0}^{p-1}((k+1)^p - k^p - 1) = p^p - p$, so $\sum_{k=0}^{p-1} C_p(k, 1) = p^{p-1} - 1 \equiv -1 \pmod p$. Any coboundary $g(k) + g(1) - g(k+1)$ telescopes to $p\,g(1) \equiv 0 \pmod p$, a contradiction.

**Worked witnesses.**
- *Sharp Mason–Stothers equality in $\mathbb{Q}[X]$:* $a = (X^2 - 1)^2$, $b = 4X^2$, $c = (X^2 + 1)^2$ are coprime with $a + b = c$, $\max(\deg a, \deg b, \deg c) + 1 = 5$, and $W(a, b) = -8X(X^2 - 1)(X^2 + 1)$ of degree $5$.
- *Integer $p$-Wronskian trap:* at $p = 3$ and $(a, b, c) = (1, 8, 9) = (1, 2^3, 3^2)$, $W_3(1, 8) = \frac{1 \cdot 8 \cdot (1 - 64)}{3} = -168 = -2^3 \cdot 3 \cdot 7$: the $3$-adic exponent drops from $3^2$ to $3^1$, while $2^3$ does not drop at all.

## Prior Art & Exact Scope

- **Polynomial Mason–Stothers:** W. W. Stothers (1981), *Q. J. Math.* 32(3), 349–370; R. C. Mason (1984), *Diophantine Equations over Function Fields*, LMS LNS 96; Wronskian/gcd proof following Noah Snyder (2000), *Elem. Math.* 55(3), 93–94. **Provenance:** `Mechanization of Known Theorem`.
- **$p$-Derivations, carry cocycles, Cauchy–Mirimanoff, and Frey–Hellegouarch:** A. Buium (mid-1990s); J. Borger (2009), arXiv:0906.3146; A.-L. Cauchy (1839); D. Mirimanoff (1903); Y. Hellegouarch (1971); G. Frey (1986), *Ann. Univ. Sarav.* 1(1), 1–40. **Provenance:** `Mechanization of Known Theorem`.
- **Single-prime $p$-Wronskian multiplicity trap:** **Provenance:** `Exact Sharpening / Boundary Counterexample` (`No Prior Art Found` under query `"Borger" "p-derivation" "Wronskian" "abc" OR "Mason-Stothers"`).
- **Orbifold BMY and Xiao slope inequality:** G. Xiao (1987), *Math. Ann.* 276(3), 449–466; A. N. Parshin (1988), *Prog. Math.* 75; L. Moret-Bailly (1990), *Astérisque* 183; A. Langer (2003), *Proc. LMS* (3) 86(2). The function `bmyRho` also analyzes the conductance formula in Levent Alpöge's public Lean 4 `statements_only.tar.gz` (`BogomolovMiyaokaYau`, Dec. 7, 2026). **Provenance:** `Mechanization of Known Theorem` / `Exact Sharpening / Boundary Counterexample`.
- **Exact scope:** Every theorem here is unconditional over $K[X]$, $\mathbb{Z}$, $\mathbb{Z}/p\mathbb{Z}$, and $\mathbb{R}$. Nothing in this file proves the integer $abc$ conjecture, arithmetic BMY, or Effective Mordell over $\mathbb{Q}$; the BMY and Noether–Xiao inequalities are purely algebraic consequences of their explicit slope hypotheses.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to map the exact algebraic obstruction separating function-field $abc$ (where the polynomial Mason–Stothers Wronskian proof works unconditionally over $K[X]$) from the integer setting over $\mathbb{Z}$. Formalizing prime-indexed Buium–Borger $p$-derivations, Witt carry $2$-cocycles in $H^2(\mathbb{F}_p, \mathbb{F}_p)$, and the single-prime $p$-Wronskian multiplicity trap alongside the Frey–Hellegouarch discriminant identity isolates why single-prime arithmetic differentiation drops multiplicity at $p$ while failing to compress coprime prime powers $q^e$. All identities were cross-checked with exact-rational unit tests against planted counterexamples.

## Map to the Lean File

All declarations live in [PolynomialMasonStothersAndCarryWronskian.lean](./PolynomialMasonStothersAndCarryWronskian.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Finite-prime unbounded multiplicity & zero $\mathbb{Z}$-derivations | `local_finite_primes_unbounded_multiplicity`, `int_derivation_eq_zero` |
| Characteristic-free polynomial Mason–Stothers & sharp witness | `poly_wronskian_abc_identity`, `poly_radical_gcd_dvd_wronskian`, `poly_mason_stothers_degree_wall`, `poly_mason_stothers_sharp_witness` |
| Buium–Borger $\delta_p$: multiplicity drop, Leibniz law, carry defect | `pDerivation`, `pDerivation_pow_dvd_drop`, `pDerivation_mul_leibniz`, `pDerivation_add_carry_defect` |
| Carry 2-cocycle non-coboundary, blowup & $H^2(\mathbb{F}_p, \mathbb{F}_p)$ class | `carryCocycle`, `carryCocycle_mod_p_not_coboundary`, `carryCocycle_archimedean_blowup`, `borgerCarryH2Class_ne_zero`, `borgerCarryFactor_two_eq_nonsplitC2Factor` |
| Odd-prime factorization & exact $p$-adic valuation conservation | `carryCocycle_odd_prime_factor`, `carryCocycle_odd_prime_prime_pow_iff` |
| Frey–Hellegouarch discriminant, $j$-carry ratio & radical bound | `carryCocycle_3_5_7_geom_prog`, `frey_weierstrass_discriminant_identity`, `frey_jInv_eq_borger_carry_ratio`, `frey_delta_radical_dvd` |
| Single-prime $p$-Wronskian drop vs. coprime-prime multiplicity trap | `borgerWronskian`, `mul_borgerWronskian`, `borgerWronskian_abc_defect`, `borgerWronskian_exact_p_drop`, `borgerWronskian_other_prime_no_drop` |
| Variational `bmyRho`, Noether–Xiao amplification & Picard–Parshin | `bmyRho_eq_min_orbifold_interp`, `noether_xiao_implies_delta_bound`, `noether_xiao_bmy_delta_amplification`, `picardParshin_vertical_wronskian_numerator`, `picardParshin_integral_detDegree_shift`, `picardParshin_theta_orbifold_regime` |
