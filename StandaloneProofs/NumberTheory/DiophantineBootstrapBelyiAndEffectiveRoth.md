# Diophantine Bootstrap: Constructive Belyi Folding, Bombieri–Belyi `abc ⇒ EffectiveRoth`, and $|T|$-Free Subspace Bucketing

## Problem & Main Results

Effective forms of the $abc$ conjecture over $\mathbb{Q}$ imply effective versions of Roth's theorem and Ridout's theorem, while a $|T|$-free effective Subspace theorem matches the strength of effective $abc$. This unit formalizes four conditional reduction engines and one bounded-multiplicity ceiling behind those links:

1. **Constructive Belyi folding and Bombieri–Belyi `abc ⇒ EffectiveRoth`.**
   - For any characteristic-$0$ field $K$ and integers $a, b \ge 1$, the normalized Belyi folding polynomial
     $$B_{a,b}(X) = \frac{(a+b)^{a+b}}{a^a b^b}\,X^a(1 - X)^b \in K[X]$$
     has derivative proportional to $X^{a-1}(1-X)^{b-1}(a - (a+b)X)$, all critical values in $\{0, 1\}$, and double-root ramification $(X - \frac{a}{a+b})^2 \mid (1 - B_{a,b}(X))$.
   - Over $\mathbb{N}$, any ramification power $F^M$ ($M \ge 1$) drops out of the squarefree radical: $\operatorname{rad}(c_0 F^M G) \mid c_0 F G$.
   - Combining this radical drop with archimedean bounds $F \le C_F y^{e - 2 - \varepsilon}$, $G \le C_G y^{D + 2 - e}$, and $c_{\min} y^D \le C$ cancels the algebraic degree $e$ identically, converting rational $abc$ ($C \le K_{\mathrm{abc}}\operatorname{rad}(ABC)^{1+\delta}$) into an explicit bound:
     $$y^{D - (1+\delta)(D - \varepsilon)} \le \frac{K_{\mathrm{abc}}(c_0 C_F C_G)^{1+\delta}}{c_{\min}}.$$

2. **Fermat–Kummer pole cancellation and polylogarithmic degree stability.**
   - For any coprime valuation triple $(v_a, v_b, v_c)$ at a prime $v$ (at least two of which are $0$), rewriting $(1 - x)/x = b/a$ for $x = a/c$ collapses the two-generator Kummer valuation lattice to $\gcd(|v_a - v_c|, |(v_b - v_c) - (v_a - v_c)|) = \max(v_a, v_b, v_c)$.
   - Hence the tame ramification index $e_v = m / \gcd(m, \max(v_a, v_b, v_c))$ satisfies $1 \le e_v \le m$ (never $m^2$) and $m(e_v - 1) \le (m - 1)e_v$.
   - Under any bounded-degree base change $d_K \le M d_F$, $(1 + \log d_K)^E \le 2^E (1 + \log d_F)^E + (2\log M)^E$ for every $E \in \mathbb{N}$, preserving polylogarithmic degree exponents.

3. **$|T|$-free frame-bucketing and `abc ⇒ |T|-free Effective Ridout`.**
   - Partitioning any finite place set $T$ by a frame assignment $f_F : V \to (\mathrm{Fin}\,r \to \mathrm{Fin}\,R)$ decomposes any place-additive weight sum into at most $R^r$ disjoint buckets independent of $|T|$, and one fixed frame captures at least a $1/R^r$ fraction of the total sum.
   - For every $N > 0$ and finite prime set $T$, $\operatorname{rad}(N) \le (\prod_{p \in T} p)\,\prod_{p \notin T} p^{v_p(N)}$. Paired with rational $abc$ and a $T$-truncated approximation $\prod_{p \notin T} p^{v_p(ABC)} \le C_L H^{1-\varepsilon}$, this yields a $|T|$-free height bound on $H^{1 - (1+\delta)(1-\varepsilon)}$.

4. **Hypercube Rademacher moments and bounded-multiplicity Subspace ceiling.**
   - Summing $S_m(\sigma) = \sum_{j=1}^m (\pm 1)$ over $\{\pm 1\}^m$ gives exact moments $\sum_\sigma S_m(\sigma)^2 = m 2^m$ and $\sum_\sigma S_m(\sigma)^4 = m(3m - 2) 2^m$.
   - On triples whose prime valuations satisfy $v(p) \le M_0$, every prime set $T$ admissible under $B_{\mathrm{sub}}\sum_{p \in T} w(p) < h_x$ achieves total non-archimedean saving at most $(M_0 / B_{\mathrm{sub}}) h_x$.

## How the Proof Works

In the Bombieri–Belyi reduction, the algebraic degree $e$ disappears by simple exponent addition once the Belyi multiplicity $M$ is stripped inside the radical. Because $F^M$ collapses to $F$ in $\operatorname{rad}(ABC)$, the radical is bounded by $c_0 C_F C_G\, y^{(e - 2 - \varepsilon) + (D + 2 - e)} = c_0 C_F C_G\, y^{D - \varepsilon}$. Raising to $1 + \delta$ and comparing with $c_{\min} y^D \le C \le K_{\mathrm{abc}}\operatorname{rad}(ABC)^{1+\delta}$ isolates $y^{D - (1+\delta)(D - \varepsilon)}$; any $\delta < \varepsilon/(D - \varepsilon)$ yields a positive exponent and an effective ceiling on $y$.

For the $|T|$-free Ridout bound, splitting $N = ABC$ at $T$ keeps every prime in $T$ to the first power inside $\prod_{p \in T} p$, while primes outside $T$ remain at their full prime-power contributions. No constant or exponent depends on $|T|$. Likewise, summing over frame fibers $\alpha \in (\mathrm{Fin}\,r \to \mathrm{Fin}\,R)$ partitions $T$ into $R^r$ buckets whose count depends only on $(r, R)$, never on $|T|$.

**Worked examples.**
- *Pure-radical Belyi collapse:* for $\beta(X) = X^e / d_0$ evaluated at $x/y$ ($x^e < d_0 y^e$), setting $N = x^e (d_0 y^e - x^e)(d_0 y^e)$ forces $\operatorname{rad}(N) \mid d_0 (d_0 y^e - x^e) x y$, dropping degree $2e$ in $(x, y)$ down to degree $2$.
- *Bounded-multiplicity obstruction:* if every prime valuation satisfies $v(p) \le M_0 = 2$ and the Subspace threshold requires $100 \sum_{p \in T} w(p) < h_x$, then $\sum_{p \in T} v(p) w(p) \le (2/100) h_x = 0.02\,h_x$, preventing a one-step Subspace deduction of slope-$1$ $abc$ from bounded-multiplicity triples.

## Prior Art & Exact Scope

- **Classical reductions:** D. Masser (1985); J. Oesterlé (1988), *Sém. Bourbaki* Exp. 694; G. V. Belyi (1979/1980), *Math. USSR-Izv.*; K. Roth (1955), *Mathematika* 2, 1–20; D. Ridout (1957), *Mathematika* 4; W. M. Schmidt (1972), *Ann. Math.* 96; H. P. Schlickewei (1977); J.-H. Evertse & H. P. Schlickewei (2002); P. Vojta (1987), *LNM* 1239; G. Faltings (1991), *Ann. Math.* 133; N. D. Elkies (1991), *IMRN* 1991(7); E. Bombieri (1994), ETH Zürich Preprint; A. Granville & T. J. Tucker (2002), *Notices AMS* 49(10). **Provenance:** `Mechanization of Known Theorem` / `Conditional Reduction / Cross-Domain Bridge`.
- **Interface attribution:** The bootstrap interfaces (`AbcInequalityRationals`, `EffectiveRoth`, $|T|$-free `EffectiveSubspace`, and constant-scaling signatures) model and analyze the public Lean 4 statement archive `statements_only.tar.gz` released by **Levent Alpöge** (December 7, 2026). All Diophantine implications take their open conjectures as explicit `Prop` hypotheses; nothing here duplicates or supplies Alpöge's forthcoming proofs.
- **Frame-bucketing & bounded-multiplicity ceiling:** **Provenance:** `Exact Sharpening / Boundary Counterexample` / `Conditional Reduction / Cross-Domain Bridge`.
- **Exact scope:** No unconditional proof of $abc$, Effective Roth, Effective Ridout, Effective Subspace, or Effective Mordell over $\mathbb{Q}$ is proved or claimed. The Belyi polynomial identities, radical factorizations, Kummer valuation collapse, Rademacher moments, and bounded-multiplicity ceiling are unconditional algebraic theorems; the bounds on $y$ and $H$ are strictly conditional on their stated $abc$ hypotheses.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to audit the exact logical dependencies inside conditional Diophantine bootstrap hierarchies following Levent Alpöge's public December 2026 Lean 4 statement interface (`statements_only.tar.gz`). It mechanizes constructive Belyi folding polynomials, Bombieri's conditional reduction from effective $abc$ over $\mathbb{Q}$ to effective Roth, and the exact strength of the $\lvert T \rvert$-free effective Subspace hypothesis relative to classical $\lvert T \rvert$-dependent Schmidt–Schlickewei bounds, verified via exact-arithmetic planted checks.

## Map to the Lean File

All declarations live in [DiophantineBootstrapBelyiAndEffectiveRoth.lean](./DiophantineBootstrapBelyiAndEffectiveRoth.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Belyi folding derivative and $\{0, 1\}$ critical values | `belyi_folding_poly_derivative_and_critical_values` |
| Double-root ramification $(X - \frac{a}{a+b})^2 \mid (1 - B_{a,b}(X))$ | `belyi_folding_poly_double_root_at_critical_point` |
| Radical multiplicity-$M$ drop & pure-radical $\beta(X) = X^e/d_0$ collapse | `nat_radical_belyi_factorization_bound`, `nat_radical_pure_radical_belyi_collapse` |
| Conditional Bombieri–Belyi `abc ⇒ EffectiveRoth` degree-$e$ cancellation | `bombieri_belyi_rational_abc_implies_effective_roth` |
| Fermat–Kummer pole-cancelled valuation lattice ($e_v \le m$) | `kummer_pole_cancelled_ramification_le_m` |
| Polylogarithmic degree-exponent stability under bounded base change | `polylog_degree_error_base_change_stability` |
| $\lvert T\rvert$-free $R^r$ frame-fiber partition & single-frame pigeonhole | `subspace_frame_fiber_partition_and_pigeonhole` |
| $T$-truncated radical split & conditional $\mathrm{abc} \Rightarrow \lvert T\rvert$-free Ridout | `natRad_le_prod_T_mul_tFreePart`, `rational_abc_implies_t_free_effective_ridout` |
| Hypercube Rademacher 2nd & 4th moments | `hypercube_rademacher_second_and_fourth_moments` |
| Bounded-multiplicity Subspace valuation-saving ceiling | `bounded_multiplicity_subspace_saving_ceiling` |
