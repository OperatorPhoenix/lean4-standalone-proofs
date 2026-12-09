# Finite-Ray Hecke Spectral Trace Formula, Converse of Li's Criterion, and Selberg's Upper-Bound Sieve

## Problem & Main Results

This file proves three unconditional results from finite spectral theory, complex analysis of Li sums, and elementary sieve theory:

1. **Exact finite-ray Hecke spectral trace formula.**
   For $q > 0$ and $R \in \mathbb{N}$, define the $R \times R$ tridiagonal shift matrix $A_R(q)$ with $1$ on the superdiagonal and $q$ on the subdiagonal. Its columns of weighted Dirichlet sine modes
   $$P_{j,\ell} = (\sqrt{q})^j \sin\frac{\pi(\ell+1)(j+1)}{R+1}$$
   satisfy exact weighted orthogonality $P^T \operatorname{diag}(q^{-j}) P = \frac{R+1}{2} I_R$ (hence $\det P \neq 0$) and diagonalize $A_R(q)$ with eigenvalues $\lambda_\ell = 2\sqrt{q}\cos\bigl(\frac{\pi(\ell+1)}{R+1}\bigr)$. Consequently, for every power $m \in \mathbb{N}$,
   $$\operatorname{Tr}\bigl(A_R(q)^m\bigr) = \sum_{\ell=0}^{R-1} \left(2\sqrt{q}\cos\frac{\pi(\ell+1)}{R+1}\right)^m.$$

2. **Exact biconditional of Li's positivity criterion for symmetric zero pairs.**
   For any nonzero $\rho \in \mathbb{C}$, the Cayley transform obeys
   $$|1 - \rho^{-1}| \le 1 \iff \operatorname{Re}(\rho) \ge \tfrac{1}{2},$$
   which gives $\operatorname{Re}\sum_i (1 - (1 - \rho_i^{-1})^n) \ge 0$ whenever every $\operatorname{Re}(\rho_i) \ge \frac{1}{2}$. Conversely, if $\operatorname{Re}(\rho) < \frac{1}{2}$, then $\operatorname{Re}(1 - (1 - \rho^{-1})^n)$ is unbounded below as $n \to \infty$. Combining both directions for any symmetric pair $\{\rho, 1 - \rho\}$ ($\rho \neq 0, 1$) yields the exact biconditional:
   $$\Bigl(\forall n \in \mathbb{N},\; \operatorname{Re}\bigl((1 - (1 - \rho^{-1})^n) + (1 - (1 - (1-\rho)^{-1})^n)\bigr) \ge 0\Bigr) \iff \operatorname{Re}(\rho) = \tfrac{1}{2}.$$

3. **Weighted Selberg upper-bound sieve quadratic form.**
   For any integer $Q \ge 1$ and any real sieve weights $\lambda_d$ normalized by $\lambda_1 = 1$, the indicator of coprimality satisfies the pointwise majorant
   $$\mathbf{1}_{\gcd(n, Q) = 1} \le \left(\sum_{d \mid Q,\; d \mid n} \lambda_d\right)^2.$$
   For any finite set of primes $S$ with $Q = \prod_{p \in S} p$, non-negative weights $w(n) \ge 0$, observable $f : \mathbb{N} \to \mathbb{R}$, and prime-sieve projection $(\Pi_S f)(n) = f(n)\,\mathbf{1}_{\forall p \in S,\, p \nmid n}$, summing over $1 \le n \le N$ and swapping summation order yields Selberg's quadratic upper bound:
   $$\sum_{n=1}^N w(n) (\Pi_S f)(n)^2 \le \sum_{d_1 \mid Q} \sum_{d_2 \mid Q} \lambda_{d_1} \lambda_{d_2} \sum_{\substack{1 \le n \le N \\ \operatorname{lcm}(d_1, d_2) \mid n}} w(n) f(n)^2.$$

## How the Proof Works

In Part I, the product-to-sum identity $2\sin A \sin B = \cos(A - B) - \cos(A + B)$ reduces discrete orthogonality of the sine modes to Dirichlet's telescoping cosine sum $\sum_{t=0}^{M-1} \cos(a\pi t / M) = (1 - (-1)^a)/2$ for $0 < |a| < 2M$. Conjugating $A_R(q)^m = P D^m P^{-1}$ and applying cyclic trace invariance gives the closed-form trace formula directly.

In Part II, the converse direction uses an explicit Dirichlet pigeonhole step from 7 points into 6 buckets: partitioning $[0, 1)$ into $6$ equal subintervals, among the $7$ fractional parts $\{j N\theta/(2\pi)\}$ ($0 \le j \le 6$) two fall in the same sixth, so their difference $n = (b - a) N \in [N, 6N]$ satisfies $|n\theta - 2\pi k| \le \pi/3$ and hence $\cos(n\theta) \ge \frac{1}{2}$. For any off-line point $\rho$ with $\operatorname{Re}(\rho) < \frac{1}{2}$, the Cayley image $w = 1 - \rho^{-1}$ has $|w| > 1$; choosing $N$ so that $|w|^N > 2(B + 2)$ and applying the cosine return lemma gives $\operatorname{Re}(w^n) = |w|^n \cos(n \arg w) \ge \frac{1}{2}|w|^n > B + 2$, forcing $\operatorname{Re}(1 - w^n) < -B$. For a symmetric pair $\{\rho, 1 - \rho\}$ with $\operatorname{Re}(\rho) \neq \frac{1}{2}$, the right-half-plane partner contributes at most $+2$ while the left-half-plane partner drops below $-3$, breaking positivity.

**Worked example for Part II.** Take $\rho = \tfrac{1}{3}$ (so $1 - \rho = \tfrac{2}{3}$). Then $w_1 = 1 - \rho^{-1} = -2$ and $w_2 = 1 - (1 - \rho)^{-1} = -\tfrac{1}{2}$. At $n = 2$,
$$\operatorname{Re}(1 - w_1^2) + \operatorname{Re}(1 - w_2^2) = (1 - 4) + \bigl(1 - \tfrac{1}{4}\bigr) = -\tfrac{9}{4} < 0.$$

In Part III, the pointwise inequality is immediate: when $\gcd(n, Q) = 1$, only $d = 1$ divides both $n$ and $Q$, so the squared sum equals $\lambda_1^2 = 1$; when $\gcd(n, Q) > 1$, the left side is $0$ and the right side is a square. Expanding the square and rewriting $d_1 \mid n \land d_2 \mid n \iff \operatorname{lcm}(d_1, d_2) \mid n$ gives the quadratic form.

## Prior Art & Exact Scope

- **Tridiagonal sine diagonalization and Hecke context:** Classical discrete sine-wave diagonalization of tridiagonal Toeplitz/Chebyshev matrices; Hecke operator context from E. Hecke (1937, *Math. Ann.* 114, 1–28 & 316–351) and H. Petersson (1939).
- **Li's positivity criterion:** X.-J. Li (1997, *J. Number Theory* 65(2), 325–333); E. Bombieri & J. C. Lagarias (1999, *J. Number Theory* 77(2), 274–287).
- **Selberg upper-bound sieve:** A. Selberg (1947, *Norske Vid. Selsk. Forh.*).

**Exact scope.** All results in this file are unconditional theorems about finite matrices, finite complex zero pairs, and finite sums. `rayHeckeMat` is a finite $R \times R$ tridiagonal shift matrix, not a Hecke operator on hyperbolic cusp forms $S_k(\Gamma_0(N))$. `liCoeff_symmetric_pair_iff_critical_line` applies to finite symmetric pairs $\{\rho, 1 - \rho\}$ and is not connected to the infinite zero multiset of $\zeta(s)$ or any $L$-function; nothing here proves RH, ERH, Ramanujan–Petersson for classical cusp forms, or any open sieve conjecture.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to complete the spectral and analytic toolkit of [HabiroHeckeSpectrumSatoTateAndLiPositivity.md](./HabiroHeckeSpectrumSatoTateAndLiPositivity.md) and [PeterssonHabiroAdjointnessAndBostConnesLadder.md](./PeterssonHabiroAdjointnessAndBostConnesLadder.md) by proving discrete Dirichlet sine orthogonality, the exact finite-ray Chebyshev/Hecke trace formula, the Dirichlet-pigeonhole converse completing Li's critical-line biconditional ($\bigl(\forall n,\, \operatorname{Re}(\lambda_n(\rho) + \lambda_n(1 - \rho)) \ge 0\bigr) \iff \operatorname{Re}(\rho) = 1/2$), and the weighted Selberg upper-bound sieve quadratic form.

## Map to the Lean File

All declarations live in [FiniteRayHeckeTraceLiConverseAndSelbergSieve.lean](./FiniteRayHeckeTraceLiConverseAndSelbergSieve.lean).

| Mathematical Result | Lean Declaration(s) |
| :--- | :--- |
| Discrete sine eigenmode interior & boundary equations | `raySineMode`, `raySineMode_eigen_interior`, `raySineMode_eigen_left_boundary`, `raySineMode_vanishes_at_right_boundary` |
| Dirichlet cosine telescoping & discrete sine orthogonality | `sum_cos_int_mul_pi_div`, `discrete_sine_orthog` |
| Finite-ray matrix diagonalization, invertibility, and spectral trace formula | `rayHeckeMat`, `rayHeckeMat_mul_raySineMatrix`, `raySineMatrix_weighted_orthog`, `raySineMatrix_det_ne_zero`, `rayHeckeMat_trace_pow` |
| Cayley half-plane equivalence & critical-half-plane Li positivity | `cayley_norm_le_one_iff_re_ge_half`, `liCoeff_re_nonneg_of_re_ge_half` |
| Dirichlet pigeonhole cosine return lemma ($\cos(n\theta) \ge \frac{1}{2}$) | `exists_mul_cos_ge_half` |
| Off-line unbounded negativity & symmetric-pair critical-line biconditional | `liCoeff_single_offline_zero_unbounded_below`, `liCoeff_symmetric_pair_iff_critical_line` |
| Pointwise Selberg majorant & weighted Selberg sieve quadratic upper bound | `sieveProj`, `selberg_pointwise_upper_bound`, `selberg_sieve_upper_bound_quadratic` |
