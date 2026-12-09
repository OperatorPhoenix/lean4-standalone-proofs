# Habiro / $q$-Prismatic Frobenius Isometry, All-Weights Motivic Cohomology, $\mathrm{GL}_2$ Rigidity, and Bivariate Curve-Fibered Shtukas

## Problem & Main Results

Over $\mathbb{Z}[q]$, the commuting Frobenius endomorphisms $\varphi_m(q) = q^m$ ($m \ge 1$) preserve the Habiro $q$-Pochhammer filtration $(q;q)_n = \prod_{k=1}^n (1 - q^k)$, satisfy the prismatic cocycle law $[m]_q \varphi_m([n]_q) = [mn]_q$, and act as exact isometries in both Parseval $L^2(S^1)$ and Wiener $\ell^1$. This unit builds a concrete polynomial absolute shtuka model over $\mathbb{Z}[q]$ and $\mathbb{Z}[t][q]$, classifies its motivic cohomology $H^0$ and $H^1$ in every Tate weight $r \ge 0$, and maps both its algebraic obstructions and its bivariate lifts:

1. **Global radical-Frobenius $q$-Wronskian and 6-nomial Mahler ceiling.**
   - For coprime $a + b = c$ with $R = \operatorname{rad}(abc)$, the $q$-Frobenius Wronskian $\mathcal{W}_R(a,b)(q) = [a]_q\varphi_R([c]_q) - \varphi_R([a]_q)[c]_q \in \mathbb{Z}[q]$ simultaneously drops every prime-power orbit:
     $$\prod_{p \mid abc} \varphi_p\!\left([p^{v_p(abc)-1}]_q\right) \;\Big|\; \mathcal{W}_R(a,b)(q),$$
     avoiding the single-prime integer $p$-Wronskian trap.
   - Multiplying by $(q - 1)(q^R - 1)$ collapses $\mathcal{W}_R$ to a universal $6$-nomial of Parseval norm squared identically $6$ (whenever $Ra \neq c$ and $Rb \neq c$). Conversely, sparse fewnomials with $F(1) = \|F\|_2^2 = K$ can have arbitrarily large degree $N - 1$.

2. **Complete all-weights polynomial motivic $H^0$ and $H^1$ classification.**
   - Over any characteristic-$0$ field $K$ and every Tate weight $r \ge 0$, $f \cdot [2]_q^r = \varphi_2(f) \iff f \in K \cdot (q - 1)^r$, giving $H^0(\mathbb{N}^+, K[q](r)) \cong K$.
   - Every polynomial $1$-cocycle $u(mn) = \varphi_m(u(n)) + u(m)\varphi_m([n]_q^r)$ ($u(1) = 0$) decomposes as
     $$u(m) = v(m)(q^m - 1)^r + \bigl(g\,[m]_q^r - \varphi_m(g)\bigr)$$
     for an additive homomorphism $v : (\mathbb{N}^+, \cdot) \to (K, +)$ and $g \in K[q]$. For $m \ge 2$ and $v(m) \neq 0$, $v(m)(q^m - 1)^r$ is never a coboundary, giving $H^1(\mathbb{N}^+, K[q](r)) \cong \operatorname{Hom}_{\mathrm{Mon}}(\mathbb{N}^+, K)$.
   - *Completion necessity:* any weight-$r$ polynomial $1$-cocycle that splits locally at every prime $p$ splits globally over $K[q]$. Thus uncompleted $\mathbb{Q}[q]$ cannot host odd-weight Borel $K$-theory extensions $K_{2r-1}(\mathbb{Z}) \otimes \mathbb{Q}$ without passing to the $(q;q)_n$-completion.

3. **Missing-prime idempotents and three-level $\mathrm{GL}_2$ specialization rigidity.**
   - For every prime $p$, $((q;q)_{p-1})^2$ is not divisible by $(q;q)_p$ in $\mathbb{Q}[q]$ yet is fixed modulo $(q;q)_p$ by every $\varphi_m$ with $\gcd(m, p) = 1$, disconnecting $\mathbb{Q}[q]/((q;q)_p)$ if any prime is omitted.
   - For rank-$2$ shtukas ($M_p\varphi_p(M_\ell) = M_{p\ell}$): $[5]_q$ is not a sum of two squares in $\mathbb{Q}[q]$, though a non-$\mathbb{Z}[i]$-equivariant lift in $M_2(\mathbb{Z}[q])$ with $\det = [5]_q$ exists.
   - Because $M_p(1)$ and $M_\ell(1)$ commute, any commuting pair in $M_2(\mathbb{Q})$ where one matrix has non-square discriminant has discriminant ratio a rational square. Consequently, no strict polynomial `HabiroAbsoluteShtuka 2` over $\mathbb{Z}[q]$ realizes the non-CM $X_0(11)$ traces $(a_2, a_3) = (-2, -1)$ at $q = 1$.

4. **Bivariate curve-fibered shtukas and 3-fiber unification.**
   - Lifting Frobenius to $\Phi_m(t, q) = (t^m, q^m)$ on $\mathbb{Z}[t][q]$ with $[m]_{t,q} = \sum_{j<m} t^j q^{m-1-j}$ (unit-torus $L^2(T^2)$ energy $m$) unifies three fibers: $t = 1$ gives $[m]_q$, $t = q$ gives $m q^{m-1}$, and $(t, q) = (a, -b)$ (odd prime $p$) or $(a+b, a)$ (all primes $p$) recovers the Witt carry $2$-cocycle:
     $$(a + b)\,[p]_{a, -b} = (a + b)^p - p\,C_p(a, b), \qquad b\,[p]_{a+b, a} = b^p + p\,C_p(a, b).$$
   - Conjugating the prime-$2$ Kummer shtuka by $U(t) = \bigl(\begin{smallmatrix}1 & t\\ t & 1+t^2\end{smallmatrix}\bigr) \in \mathrm{SL}_2(\mathbb{Z}[t])$ breaks the abelian $q = 1$ wall at $(t, q) = (2, 1)$.

## How the Proof Works

To classify $H^1(\mathbb{N}^+, K[q](r))$ for general $r \ge 0$, an $r$-step induction subtracts scalar coboundaries to force $(q - 1)$ divisibility at each step, descending from the bi-weighted $(0, r)$ cocycle equation to an equal-weight $(r, r)$ cocycle $w_r$. Commuting $m$ with $m+1$ and using $[m]_q \mid (\varphi_{m+1}(f) - f)$ forces $[m]_q^r \mid w_r(m)$, dividing out to a weight-$0$ cocycle $z(mn) = \varphi_m(z(n)) + z(m)$. Eliminating even-degree terms of $z(2)$ via coboundaries and comparing leading coefficients of $(2, 3)$ commutation forces every $z(m)$ to be constant.

For the $X_0(11)$ no-go theorem, specializing $M_2 \varphi_2(M_3) = M_3 \varphi_3(M_2)$ at $q = 1$ forces $A = M_2(1)$ and $B = M_3(1)$ to commute in $M_2(\mathbb{Q})$. Since $\Delta(A) = (-2)^2 - 4(2) = -4$ is not a square in $\mathbb{Q}$, $B = \alpha I + \beta A$, forcing $\Delta(B) = \beta^2 \Delta(A)$. For $X_0(11)$, $\Delta(B) = (-1)^2 - 4(3) = -11$, which would give $4\beta^2 = 11$ in $\mathbb{Q}$, impossible by $11$-adic valuation.

**Worked witnesses.**
- *Breaking the $q = 1$ wall over $\mathbb{Z}[t][q]$:* twisting `habiroPrimeKummerShtuka 2` by $U(t)$ evaluates at $(t, q) = (2, 1)$ to $M_2 = \bigl(\begin{smallmatrix}1 & 0\\ -6 & 2\end{smallmatrix}\bigr)$ and $M_3 = \bigl(\begin{smallmatrix}17 & -2\\ 10 & -1\end{smallmatrix}\bigr)$, which satisfy $M_2 M_3 \neq M_3 M_2$ and have discriminants $1$ and $244$ (non-square in $\mathbb{Z}$).
- *Non-$\mathbb{Z}[i]$-equivariant lift:* $M_5(q) = \bigl(\begin{smallmatrix}-q^2 & -(1+q^3)\\ 1+q & -1\end{smallmatrix}\bigr)$ satisfies $\det M_5 = [5]_q$ and $M_5(1) = \bigl(\begin{smallmatrix}-1 & -2\\ 2 & -1\end{smallmatrix}\bigr)$.

## Prior Art & Exact Scope

- **Habiro ring, $q$-deformations & shtukas:** K. Habiro (2004), *Publ. RIMS* 40(4), 1127–1146; P. Scholze (2017), *Ann. Fac. Sci. Toulouse* (6) 26(5), 1163–1192; S. Garoufalidis, P. Scholze, C. Wheeler & D. Zagier (2024), arXiv:2412.04241; V. G. Drinfeld (1977); A. Borel (1974), *Ann. Sci. ÉNS* 7; C. Soulé (1979), *Invent. Math.* 55; A. Buium (mid-1990s); J. Borger (2009), arXiv:0906.3146. **Provenance:** `Mechanization of Known Theorem` for base $q$-integer, $q$-Pochhammer, and Frobenius identities.
- **Interface attribution:** Motivated independently by the absolute-shtuka program and formal-disc (`IsDisc`) / polylog-degree interfaces highlighted in **Levent Alpöge's** December 7, 2026 `statements_only.tar.gz`; this polynomial $\mathbb{Z}[q]$/$\mathbb{Z}[t][q]$ model is independent of Alpöge's forthcoming construction.
- **All-weights polynomial $H^0/H^1$, completion-necessity vanishing, missing-prime idempotents, $X_0(11)$ no-go & bivariate 3-fiber unification:** **Provenance:** `Exact Sharpening / Boundary Counterexample` (`No Prior Art Found` under query `"Habiro" "Hecke" "Petersson" OR "q-Frobenius Wronskian" OR "Habiro shtuka"`).
- **Exact scope:** Every cohomology classification, non-splitting result, $X_0(11)$ no-go theorem, and bivariate identity holds unconditionally over the polynomial rings $\mathbb{Z}[q]$, $K[q]$, and $\mathbb{Z}[t][q]$—not over the completed Habiro ring $\mathcal{H}(\mathbb{Z})$ or a geometric curve over $\mathbb{F}_1$. The Picard–Parshin / `IsDisc` slope-1 transfers are strictly conditional on their analytic dual-functional hypotheses; no unconditional proof of $abc$, Effective Mordell, or ERH is claimed.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to construct and stress-test a concrete polynomial $\mathbb{Z}[q]$ prototype of Habiro / $q$-prismatic absolute shtukas and determine how far uncompleted polynomial Frobenius actions can reach. The complete all-weights $H^0$/$H^1$ classification and the explicit $X_0(11)$ non-CM strict-commutativity no-go theorem isolate the exact obstruction showing why odd-weight Borel $K$-theory extensions require $(q; q)_n$-completion rather than uncompleted $\mathbb{Q}[q]$.

## Map to the Lean File

All declarations live in [HabiroQPrismaticFrobeniusAndMotivicCohomology.lean](./HabiroQPrismaticFrobeniusAndMotivicCohomology.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Base ring $[n]_q$, $(q;q)_n$, $\varphi_m$, cocycle law & $L^2$/$\ell^1$ isometries | `qInt`, `qPochhammer`, `qFrob_preserves_qPochhammer`, `qInt_mul_qFrob`, `qFrob_l2_isometry`, `qFrob_l1_isometry` |
| Rank-$r$ shtukas, gauge equivalence & non-split Kummer shtukas | `HabiroAbsoluteShtuka`, `HabiroAbsoluteShtuka.eval_one_comm`, `eval_one_det_eq_of_isGaugeRelated`, `habiroKummerShtuka_not_split`, `habiroRationalKummerShtuka_not_split_of_ne` |
| Global radical $q$-Wronskian drop, $6$-nomial $L^2 = \sqrt{6}$ & fewnomial wall | `qFrobWronskian_global_radical_drop_dvd`, `qFrobWronskian_six_nomial_identity`, `qFrobWronskian_six_nomial_l2_sq_eq_six`, `sparse_fewnomial_no_degree_ceiling` |
| All-weights $H^0$ & $H^1$ classification + unramified completion necessity | `habiro_H0_tate_weight_iff`, `habiro_H1_weight_zero_complete_classification`, `habiro_H1_weight_one_complete_classification`, `habiro_H1_all_weights_complete_classification`, `habiro_kummer_all_weights_not_split`, `habiro_H1_all_weights_unramified_vanishing` |
| Missing-prime Pochhammer idempotents disconnecting $\mathbb{Q}[q]/((q;q)_p)$ | `habiro_missing_prime_pochhammer_square_not_dvd`, `habiro_missing_prime_pochhammer_square_invariant` |
| $\mathrm{GL}_2$ hierarchy: $[5]_q$ sum-of-squares wall & $X_0(11)$ no-go | `cm_elliptic_p5_no_gaussian_qInt_sum_of_squares`, `cm_elliptic_p5_non_equivariant_habiro_lift`, `mat2_comm_quadratic_discriminant_ratio_is_square`, `non_cm_x0_11_no_strict_habiro_shtuka` |
| Split-radical $\ell^1$ ceiling & conditional `IsDisc` slope-1 bridge | `splitRadicalHabiroDet_l1_le_two_mul`, `picardParshin_teichmuller_dual_gives_abc`, `isdisc_bergman_picardParshin_slope_one_bridge` |
| Bivariate $[m]_{t,q}$ 3-fiber carry unification & non-abelian twist | `qIntBiv`, `qIntBiv_eval_t_one`, `qIntBiv_eval_diag`, `qIntBiv_unifies_borger_carry`, `qIntBiv_torus_l2_sq`, `curveFiberedNonAbelianShtuka_breaks_commutativity_and_cm_wall` |
