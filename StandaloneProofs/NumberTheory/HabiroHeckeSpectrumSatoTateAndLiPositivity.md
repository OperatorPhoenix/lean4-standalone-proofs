# Habiro–Hecke Operator Algebra, Sato–Tate Catalan Moments, Operator-Norm Sharpness, Cyclotomic Gauss Spectra, and Li Positivity

## Problem & Main Results

Equipping $\mathbb{Z}[q]$ with the formal weight-$k$ Fourier inner product $\langle f, g\rangle_k = \sum_{n \ge 1} f_n g_n / n^{k-1}$ makes the Verschiebung down-shift $(U_m f)_k = f_{mk}$ the exact adjoint of $m^{k-1}\varphi_m$, generating a commuting self-adjoint Hecke algebra on polynomials. This unit formalizes that operator algebra together with its spectral sharpness, Sato–Tate vacuum moments, finite-level cyclotomic Gauss sums, and the forward direction of Li's positivity criterion:

1. **Full commutative self-adjoint Hecke algebra and divisor operator bound.**
   - Defining $T_n^{(k)} f = \sum_{d \mid n} d^{k-1} \varphi_d(U_{n/d} f)$ on $\mathbb{Z}[q]$ gives the symmetric coefficient formula $(T_n^{(k)} f)_m = \sum_{d \mid \gcd(n, m)} d^{k-1} f_{nm/d^2}$, self-adjointness $\langle T_n^{(k)} f, g\rangle_k = \langle f, T_n^{(k)} g\rangle_k$, Chebyshev prime-power recursion $T_p^{(k)} T_{p^{r+1}}^{(k)} = T_{p^{r+2}}^{(k)} + p^{k-1} T_{p^r}^{(k)}$, full multiplicativity $T_m^{(k)} T_n^{(k)} = \sum_{d \mid \gcd(m,n)} d^{k-1} T_{mn/d^2}^{(k)}$, and commutativity.
   - In the $\sigma$-shifted norm $\|f\|_{k,\sigma}^2 = \sum_{n \ge 1} f_n^2 / n^{k-1+\sigma}$, every $T_n^{(k)}$ satisfies the divisor operator bound, specializing at $\sigma = 0$ to
     $$\|T_n^{(k)} f\|_k \le d(n)\,\sqrt{n^{k-1}}\,\|f\|_k.$$
   - Whenever $|\lambda| \le 2\sqrt{q}$, every complex root of $1 - \lambda z + q z^2 = 0$ lies on $|z|^2 = q^{-1}$.

2. **Sato–Tate Catalan vacuum moments and orthogonal `abc` carry coupling.**
   - The vacuum state $q$ is cyclic ($T_n^{(k)}(q) = n^{k-1} q^n$) with $\langle T_n^{(k)} q, f\rangle_k = f_n$, and normalized eigenforms satisfy classical Hecke coefficient multiplicativity.
   - Iterating $T_p^{(k)}$ on $q$ gives Ballot–Chebyshev expansions whose odd vacuum moments vanish and whose even moments equal the Sato–Tate semicircle moments:
     $$\langle (T_p^{(k)})^{2r} q, q\rangle_k = C_r\,(p^{k-1})^r,$$
     where $C_r$ is the $r$-th Catalan number, and mixed moments factor independently across distinct primes.
   - In $\mathcal{H}_1$, $q[a]_q + q^{a+1}[b]_q = q[a+b]_q$ is an orthogonal decomposition with $\langle T_p^{(1)}(q[m]_q), q[m]_q\rangle_1 = 2\lfloor m/p\rfloor$, coupling its cross-term directly to the base-$p$ addition carry bit $\lfloor(a+b)/p\rfloor - \lfloor a/p\rfloor - \lfloor b/p\rfloor$.

3. **Sharpness, discrete Dirichlet sine modes, and truncated $X_0(11)$ witness.**
   - For odd weight $k = 2d+1$, the explicit $p$-ray vector $v_R = \sum_{j < R} p^{jd} q^{p^j}$ has $\|v_R\|_{2d+1}^2 = R$ and Rayleigh value $2 p^d(R - 1)$ for $T_p^{(2d+1)}$ (and $\ge (r+1)p^{rd}(R-r)$ for $T_{p^r}^{(2d+1)}$), proving operator-norm sharpness as $R \to \infty$.
   - On a truncated $p$-ray of depth $R$, $v_\ell(j) = q^{j/2}\sin(\pi\ell(j+1)/(R+1))$ satisfies the exact interior and boundary recurrence with strict Ramanujan eigenvalues $2\sqrt{q}\cos(\pi\ell/(R+1)) \in (-2\sqrt{q}, 2\sqrt{q})$.
   - At weight $2$, $f_{11}(q) = q(q;q)_{11}^2\varphi_{11}((q;q)_1^2)$ matches the $X_0(11)$ eigenvalues $(a_2, a_3, a_5) = (-2, -1, +1)$ on prefixes $1..6$, $1..4$, $1..2$, while omitting $\varphi_{11}$ breaks $T_2$ at $n = 6$. Entrywise CRT over $\mathbb{Z}[q]$ realizes non-commuting matrices mod $[p]_q$ and $[l]_q$, and $\mu_3$-averaging on the Picard–Parshin lattice gives a conditional slope-$1$ transfer.

4. **Cayley–Li positivity and finite-level cyclotomic Gauss spectra.**
   - For $\rho \in \mathbb{C}\setminus\{0\}$, $|1 - \rho^{-1}| \le 1 \iff \operatorname{Re}(\rho) \ge 1/2$, locking symmetric pairs $\{\rho, 1-\rho\}$ to $\operatorname{Re}(\rho) = 1/2$ and giving
     $$\operatorname{Re}\sum_{i \in s} \bigl(1 - (1 - \rho_i^{-1})^n\bigr) \ge 0$$
     for any finite set of points with $\operatorname{Re}(\rho_i) \ge 1/2$.
   - On $L^2(\mathbb{Z}/N\mathbb{Z})$, the unitary shifts $U_u$ and $\varphi_u$ form a commuting self-adjoint Hecke family $T_u^{(1)} = U_u + \varphi_u$ with $\|T_u^{(1)}\|_{\mathrm{op}} \le 2$, diagonalized by Dirichlet characters $\chi$ with eigenvalue $2\operatorname{Re}(\chi(u))$, and prime-conductor Gauss sums obey $|\tau(\chi)|^2 = p$ for every nontrivial $\chi \bmod p$.

## How the Proof Works

Adjointness $\langle U_p f, g\rangle_k = \langle f, p^{k-1}\varphi_p g\rangle_k$ comes from substituting $n = pm$ in the Fourier sum: $p^{k-1}$ in the numerator cancels $(pm)^{k-1} = p^{k-1} m^{k-1}$ in the denominator. Pairing $d$ with $n/d$ across $n$'s divisors makes every $T_n^{(k)}$ self-adjoint. In the $\sigma$-shifted norm, each summand $d^{k-1}\varphi_d(U_{n/d} f)$ has norm at most $d^{(k-1-\sigma)/2}(n/d)^{(k-1+\sigma)/2}$; at $\sigma = 0$ each divisor contributes $\sqrt{n^{k-1}}$, summing to $d(n)\sqrt{n^{k-1}}$.

Sato–Tate moments follow by induction on $m$ from the Chebyshev recursion $T_p^{(k)} T_{p^{r+1}}^{(k)} = T_{p^{r+2}}^{(k)} + p^{k-1} T_{p^r}^{(k)}$: the coefficient of $T_{p^j}^{(k)}(q)$ in $(T_p^{(k)})^m(q)$ satisfies the Dyck-path ballot recurrence $B(m+1, j+1) = B(m, j) + B(m, j+2)$ with reflecting wall $B(m+1, 0) = B(m, 1)$, so projecting onto $q$ extracts $B(2r, 0) = C_r$. For the Gauss sum norm, summing $|\sum_a \chi(a) e^{2\pi i b a/p}|^2$ over $b \in \mathbb{Z}/p\mathbb{Z}$ gives $(p - 1)|\tau(\chi)|^2$ by character shifting (since $b = 0$ vanishes by $\sum_a \chi(a) = 0$) and equals $p(p - 1)$ by Fourier orthogonality; canceling $p - 1 > 0$ yields $|\tau(\chi)|^2 = p$.

**Worked witness.** Expanding $f_{11}(q) = q(q;q)_{11}^2(1 - q^{11})^2 \bmod q^{13}$ gives $q - 2q^2 - q^3 + 2q^4 + q^5 + 2q^6 - 2q^7 - 2q^9 - 2q^{10} + q^{11} - 2q^{12}$. At $n = 6$, $(T_2^{(2)} f_{11})_6 = a_{12} + 2a_3 = (-2) + 2(-1) = -4 = -2 a_6$. Dropping $(1 - q^{11})^2$ shifts $a_{12}$ from $-2$ to $0$, producing $(T_2^{(2)} g)_6 = 0 + 2(-1) = -2 \neq -4$.

## Prior Art & Exact Scope

- **Hecke operators, Petersson structure, Sato–Tate, Dirichlet–Gauss sums, and Li positivity:** E. Hecke (1937), *Math. Ann.* 114; H. Petersson (1939); R. A. Rankin (1939); A. Selberg (1940); P. Deligne (1974), *Publ. Math. IHÉS* 43; T. Barnet-Lamb, D. Geraghty, M. Harris & R. Taylor (2011), *Publ. RIMS* 47(1); P. G. L. Dirichlet (1837); X.-J. Li (1997), *J. Number Theory* 65(2), 325–333; E. Bombieri & J. C. Lagarias (1999), *J. Number Theory* 77(2), 274–287. **Provenance:** `Mechanization of Known Theorem` for the classical algebraic, spectral, and Gauss-sum identities.
- **Formal $\mathbb{Z}[q]$ Petersson–Habiro realization, $1 - r/R$ sharpness, truncated $X_0(11)$ witness, and orthogonal `abc` carry coupling:** **Provenance:** `Exact Sharpening / Boundary Counterexample` (`No Prior Art Found` under query `"Habiro" "Hecke" "Petersson" OR "q-Frobenius Wronskian" OR "Habiro shtuka"`).
- **Exact scope:** `peterssonInner` is the formal Fourier-weighted inner product on polynomials $\mathbb{Z}[q]$, not the hyperbolic Petersson integral on classical cusp forms $S_k(\Gamma_0(N))$; non-trivial cusp forms have $\sum |a_n|^2/n^{k-1} = \infty$ and lie outside this finite-energy space, so the operator bound does not reprove Deligne's theorem for cusp forms. The $X_0(11)$ witness checks only the stated finite prefixes ($1..6$, $1..4$, $1..2$), Li positivity is proved for finite sets of points with $\operatorname{Re}(\rho_i) \ge 1/2$ (not the Riemann Hypothesis), and the Picard–Parshin slope-1 bound is conditional on its dual-functional hypothesis.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to establish exact spectral-norm sharpness ($2\sqrt{q}$), Sato–Tate moment bounds, cyclotomic Dirichlet–Gauss spectra, and the forward direction of Li's positivity criterion ($\operatorname{Re}(\rho) \ge 1/2 \implies \operatorname{Re}(\lambda_n(\rho)) \ge 0$) on the polynomial Habiro–Hecke operator algebra. It includes the concrete $X_0(11)$ $q$-Pochhammer simultaneous Hecke eigenform modulo $q^{12}$ via Euler's pentagonal expansion, verified by exact-arithmetic checks.

## Map to the Lean File

All declarations live in [HabiroHeckeSpectrumSatoTateAndLiPositivity.lean](./HabiroHeckeSpectrumSatoTateAndLiPositivity.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Verschiebung $U_m$, prime Hecke $T_p^{(k)}$, $\ell^1$ bounds & recursion | `qVerschiebung`, `qVerschiebung_qFrob_id`, `qPrimeHecke`, `qPrimeHecke_comm_of_coprime`, `qPrimeHecke_sq_recursion`, `qPrimeHecke_l1_bound` |
| Truncated $X_0(11)$ witness, adversary failure & disjoint-fiber CRT | `x0_11_habiro_pochhammer_hecke_eigenform`, `x0_11_without_level11_frob_fails_at_six`, `disjoint_cyclotomic_integral_matrix_realization`, `x0_11_disjoint_cyclotomic_integral_matrix` |
| Picard–Parshin $\mu_3$ orthogonality, Kodaira–Spencer residue & slope-1 | `picardParshin_mu3_character_orthogonality`, `picardParshin_kodaira_spencer_residue_identity`, `picardParshin_mu3_invariant_ks_slope_one_transfer`, `picardParshin_naive_cleared_ks_blowup` |
| Full Hecke algebra $\{T_n^{(k)}\}$: adjointness, multiplicativity & commutativity | `peterssonInner`, `qVerschiebung_petersson_adjoint`, `qHecke`, `qHecke_coeff`, `qHecke_petersson_selfAdjoint`, `qHecke_prime_pow_chebyshev`, `qHecke_mul_full`, `qHecke_comm` |
| Universal $\sigma$-shifted & Ramanujan divisor bounds + critical circle | `qHecke_sigma_operator_bound`, `qHecke_ramanujan_divisor_bound`, `ramanujan_euler_factor_critical_circle` |
| Vacuum cyclicity, eigenform multiplicativity & Sato–Tate Catalan moments | `qHecke_vacuum`, `qHecke_eigenform_multiplicative`, `qPrimeHecke_iter_vacuum_expansion`, `qPrimeHecke_vacuum_odd_moment_eq_zero`, `qPrimeHecke_vacuum_even_moment_eq_catalan`, `qPrimeHecke_vacuum_coprime_moment_factor` |
| Orthogonal `abc` Pythagorean lift & base-$p$ carry-bit coupling | `qInt_shift_abc_orthogonal`, `qPrimeHecke_qInt_rayleigh_eq_two_div`, `qPrimeHecke_abc_carry_coupling` |
| Exact $1 - r/R$ operator sharpness & discrete Dirichlet sine modes | `rayTestVec_peterssonNormSq`, `qPrimeHecke_rayTestVec_sharp_rayleigh`, `qHecke_prime_pow_rayTestVec_sharp_lower`, `raySineMode_eigen_interior`, `raySineMode_eigenvalue_strict_ramanujan` |
| Cayley critical-line equivalences & finite-sum Li positivity | `cayley_norm_le_one_iff_re_ge_half`, `cayley_functional_eq_critical_line_iff`, `liCoeff_re_nonneg_of_re_ge_half` |
| Finite-level cyclotomic Hecke algebra, Dirichlet eigenfunctions & Gauss sums | `cycHecke_selfAdjoint`, `cycHecke_norm_le_two`, `cycHecke_dirichletChar_eigen`, `dirichletChar_euler_factor_critical_circle`, `dirichletChar_prime_sum_eq_zero`, `habiroGaussSum_prime_norm_sq` |
