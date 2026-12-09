# Petersson–Habiro Adjointness, Bost–Connes Ladders, Mellin Flow, and Theta-Lift Amplification

## Problem & Main Results

Equip the integer polynomial ring $\mathbb{Z}[q]$ with the formal Fourier-weighted weight-$k$ inner product on positive modes:
$$\langle f, g \rangle_k := \sum_{n \ge 1} \frac{f_n g_n}{n^{k-1}}, \qquad \|f\|_k^2 := \langle f, f \rangle_k.$$
For each integer $p \ge 1$, the Frobenius substitution $(\varphi_p f)(q) = f(q^p)$ and Verschiebung extraction $(U_p f)(q) = \sum_n f_{pn} q^n$ define the weight-$k$ prime Hecke operator $T_p^{(k)} = U_p + p^{k-1}\varphi_p$. This file proves four families of operator-algebraic, analytic, combinatorial, and lattice-matrix results:

1. **Adjointness and Rayleigh bounds on $\mathcal{H}_k$.**
   On $\mathbb{Z}[q]$, $\varphi_p$ scales $\langle \cdot, \cdot \rangle_k$ by $p^{-(k-1)}$, $U_p$ is the exact adjoint of $p^{k-1}\varphi_p$, $P_p = \varphi_p \circ U_p$ is an orthogonal projection, and $T_p^{(k)}$ is self-adjoint. For every sign $\varepsilon \in \{\pm 1\}$,
   $$\sqrt{p^{k-1}}\Bigl(2\sqrt{p^{k-1}}\|f\|_k^2 - \varepsilon \langle T_p^{(k)} f, f \rangle_k\Bigr) = \sum_{n \ge 1} \frac{(\sqrt{p^{k-1}} f_n - \varepsilon p^{k-1}(\varphi_p f)_n)^2}{n^{k-1}}.$$
   This yields $|\langle T_p^{(k)} f, f \rangle_k| \le 2\sqrt{p^{k-1}}\|f\|_k^2$ (strict for every non-constant polynomial when $p \ge 2$), the $\sigma$-shifted operator bound
   $$\|T_p^{(k)} f\|_{k,\sigma} \le \bigl(p^{(k-1+\sigma)/2} + p^{(k-1-\sigma)/2}\bigr)\|f\|_{k,\sigma},$$
   and critical-circle root locking $\|z\|^2 = q^{-1}$ for $1 - \lambda z + qz^2 = 0$ whenever $|\lambda| \le 2\sqrt{q}$.

2. **Gram invariance and Harder–Narasimhan slopes.**
   Under the unweighted Parseval pairing $\langle f, g \rangle_{L^2(S^1)} = \sum_n f_n g_n$, every $\varphi_m$ is an isometry preserving $r \times r$ Gram matrices. Abstract metrized bundles satisfy short-exact-sequence slope convexity, morphism slope bounds, filtration degree sums, and shtuka modification slope floors.

3. **Weight-2 harmonic height, Bost–Connes ladder algebra, and Euler sieves.**
   The shifted $q$-integer $q[m]_q = \sum_{n=1}^m q^n$ has weight-2 norm $\|q[m]_q\|_2^2 = H_m \in [\log(m+1),\, 1 + \log m]$ and Hecke pairing $\langle T_p^{(2)}(q[m]_q), q[m]_q \rangle_2 = 2 H_{\lfloor m/p \rfloor}$, sandwiching the spectral defect $H_m - H_{\lfloor m/p \rfloor}$ between $\log\frac{m+1}{\lfloor m/p \rfloor + 1}$ and $\log\frac{m}{\lfloor m/p \rfloor}$.
   On sequences $f : \mathbb{N} \to \mathbb{R}$, the logarithmic generator $(D_{\log} f)(n) = (\log n) f(n)$ obeys $[D_{\log}, \varphi_m] = (\log m)\varphi_m$, $[D_{\log}, U_m] = -(\log m) U_m$, $[D_{\log}, [D_{\log}, T_p^{(k)}]] = (\log p)^2 T_p^{(k)}$, and the weight-shifting intertwining
   $$e^{-\frac{k-1}{2} D_{\log}} \circ T_p^{(k)} \circ e^{+\frac{k-1}{2} D_{\log}} = \sqrt{p^{k-1}}\, T_p^{(1)}.$$
   The sieve projection $\Pi_S$ (zeroing modes divisible by any $p \in S$) is idempotent, commuting, satisfies $\Pi_{S \cup \{p\}} = (I - P_p)\Pi_S$, obeys a weighted Pythagorean decomposition, and expands by Möbius inclusion–exclusion over subsets $T \subseteq S$.

4. **Mellin–Petersson flow, single-ray telescoping, Behrend spheres, and iterated lifts.**
   The wave $E_f(t) = \sum_{n \ge 1} f_n^2 e^{-nt}$ turns $\varphi_m$ into the continuous multiplicative flow $t \mapsto mt$, and its normalized Mellin transform $\Gamma(s)^{-1}\int_0^\infty E_f(t) t^{s-1}\,dt$ equals $\|f\|_{k,\sigma}^2$ at $s = k - 1 + \sigma > 0$.
   For a real Hecke recurrence $\lambda a_0 = a_1$, $\lambda a_{j+1} = a_{j+2} + q a_j$, sub-exponential growth of $E(R) = \sum_{j < R} a_j^2/q^j$ forces $|\lambda| \le 2\sqrt{q}$.
   Digit vectors on a Euclidean sphere in $\{0, \dots, M-1\}^m$ embedded in base $B \ge 2M$ are 3-AP-free with pigeonhole density $|S_R| \ge M^m / (m(M-1)^2 + 1)$.
   Finally, a product of $L$ integer matrices $M_j \in \mathrm{Mat}_r(\mathbb{Z})$ with $p^{e_j} \mid M_j$ entrywise and $\|M_j\|_F \le C_j$ must vanish if $\prod_j C_j < p^{\sum_j e_j}$.

## How the Proof Works

The Hilbert-space core rests on one index substitution: writing $n = pm$, the denominator $(pm)^{k-1} = p^{k-1} m^{k-1}$ factors cleanly, turning $\langle U_p f, g \rangle_k$ into $\langle f, p^{k-1}\varphi_p g \rangle_k$ and making $T_p^{(k)} = U_p + p^{k-1}\varphi_p$ self-adjoint. Expanding the weighted sum of squares $\sum_{n \ge 1} (\sqrt{p^{k-1}} f_n - \varepsilon p^{k-1} (\varphi_p f)_n)^2 / n^{k-1}$ uses $\|\varphi_p f\|_k^2 = p^{-(k-1)}\|f\|_k^2$ so the two diagonal sums combine into $2 p^{k-1} \|f\|_k^2$, while the cross term equals $\varepsilon \sqrt{p^{k-1}}\langle T_p^{(k)} f, f \rangle_k$.

**Concrete strictness witness.** Take any polynomial $f \in \mathbb{Z}[q]$ of degree $d \ge 1$ and any $p \ge 2$. Its leading term $f_d q^d$ is sent by $\varphi_p$ to $f_d q^{pd}$, where $pd > d$ forces $f_{pd} = 0$. The $(pd)$-th term of the Rayleigh sum of squares is therefore
$$\frac{(p^{k-1} f_d)^2}{(pd)^{k-1}} = \frac{p^{k-1} f_d^2}{d^{k-1}} > 0,$$
forbidding equality $|\langle T_p^{(k)} f, f \rangle_k| = 2\sqrt{p^{k-1}}\|f\|_k^2$ on every non-constant polynomial.

In Part IV, termwise integration of $e^{-nt} t^{s-1}$ via $\int_0^\infty E(\lambda t) t^{s-1}\,dt = \lambda^{-s}\int_0^\infty E(u) u^{s-1}\,du$ recovers $\|f\|_{k,\sigma}^2$ directly. On a single $p$-ray, telescoping adjacent terms of $\lambda a_{j+1} = a_{j+2} + q a_j$ expresses $\lambda E(R)$ as the sum of two cross-sums bounded by Cauchy–Schwarz via $\sqrt{E(R \pm 1)/E(R)}$; taking $E(R+1)/E(R) \to 1$ gives $|\lambda| \le 2\sqrt{q}$. For iterated integer lifts, Cauchy–Schwarz gives Frobenius submultiplicativity $\|\prod M_j\|_F \le \prod \|M_j\|_F$, while entrywise divisibility adds exponents to $p^{\sum e_j}$, so any nonzero entry would force $p^{\sum e_j} \le \|\prod M_j\|_F \le \prod C_j$.

## Prior Art & Exact Scope

- **Hecke operators, Petersson structure, and Ramanujan bounds:** E. Hecke (1937, *Math. Ann.* 114, 1–28 & 316–351); H. Petersson (1939); R. A. Rankin (1939) & A. Selberg (1940); P. Deligne (1974, *Publ. Math. IHÉS* 43, 273–307); T. Barnet-Lamb, D. Geraghty, M. Harris & R. Taylor (2011, *Publ. RIMS* 47(1), 29–98). Classical algebraic identities and critical-circle root locking are mechanizations of known results; the formal $\mathbb{Z}[q]$ Petersson–Habiro adjointness and strict polynomial Rayleigh gap refine that operator framework on polynomials.
- **Habiro ring, Harder–Narasimhan slopes, Bost–Connes algebra, and Deninger flows:** K. Habiro (2004, *Publ. RIMS* 40(4), 1127–1146); P. Scholze (2017, *Ann. Fac. Sci. Toulouse* 26(5), 1163–1192); D. R. Grayson (1984, *Comment. Math. Helv.* 59, 600–634); J.-B. Bost (2001, *Publ. Math. IHÉS* 93; 2020, *Prog. Math.* 334, Birkhäuser); J.-B. Bost & A. Connes (1995, *Selecta Math.* 1(3), 411–457); C. Deninger (1998, *Proc. ICM Berlin* Vol. I, 163–186).
- **Additive combinatorics:** F. A. Behrend (1946, *PNAS* 32(12), 331–332).

**Exact scope.** The pairing $\langle f, g \rangle_k = \sum_{n \ge 1} f_n g_n / n^{k-1}$ is a formal Fourier-weighted Hilbert space on $\mathbb{Z}[q]$, not the hyperbolic Petersson integral on modular cusp forms $S_k(\Gamma_0(N))$ (whose infinite $q$-expansions have divergent $\sum |a_n|^2/n^{k-1}$). Thus $\|T_p^{(k)}\|_{\mathrm{op}} \le 2\sqrt{p^{k-1}}$ on $\mathcal{H}_k$ does not reprove Deligne's theorem for classical cusp forms. The single-ray Ramanujan criterion assumes sub-exponential energy growth explicitly, and nothing here proves the Riemann Hypothesis, ERH, the $abc$ conjecture, or new Roth 3-AP bounds.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to equip the polynomial Habiro space with a weight-$k$ Petersson inner product satisfying exact $U_p = (p^{k-1} \varphi_p)^\dagger$ adjointness, harmonic-log weight-2 height sandwiches, Bost–Connes / Deninger Mellin-flow scaling, and idempotent Euler prime-sieve projections. These algebraic identities provide a self-contained Hilbert-space foundation for the spectral trace and sieve inequalities in [HabiroHeckeSpectrumSatoTateAndLiPositivity.md](./HabiroHeckeSpectrumSatoTateAndLiPositivity.md) and [FiniteRayHeckeTraceLiConverseAndSelbergSieve.md](./FiniteRayHeckeTraceLiConverseAndSelbergSieve.md).

## Map to the Lean File

All declarations live in [PeterssonHabiroAdjointnessAndBostConnesLadder.lean](./PeterssonHabiroAdjointnessAndBostConnesLadder.lean).

| Mathematical Result | Lean Declaration(s) |
| :--- | :--- |
| Frobenius scaling $\langle \varphi_p f, \varphi_p g \rangle_k = p^{-(k-1)}\langle f, g \rangle_k$ | `qFrob_peterssonInner_scaling`, `qFrob_peterssonNormSq_scaling` |
| Adjointness $U_p = (p^{k-1}\varphi_p)^\dagger$, projection $P_p$, self-adjoint $T_p^{(k)}$ | `qVerschiebung_petersson_adjoint`, `qFrob_comp_qVerschiebung_proj`, `qPrimeHecke_petersson_selfAdjoint` |
| Sum-of-squares Rayleigh identity, bound, and strict polynomial gap | `qPrimeHecke_ramanujan_rayleigh_sos`, `qPrimeHecke_ramanujan_rayleigh_bound`, `qPrimeHecke_ramanujan_rayleigh_strict` |
| $\sigma$-shifted operator bound & critical-circle root locking | `qPrimeHecke_sigma_operator_bound`, `qPrimeHecke_ramanujan_operator_bound`, `ramanujan_euler_factor_critical_circle` |
| $L^2(S^1)$ Gram invariance & Bost–Grayson HN slope calculus | `qFrob_l2Inner_isometry`, `qFrob_preserves_habiroGramMatrix`, `bost_hn_exact_seq_additivity`, `bost_hn_morphism_slope_bound`, `bost_hn_filtration_degree_bound`, `metrized_habiro_shtuka_modification_slope_floor` |
| Weight-2 harmonic norm, log sandwich, and prime-log defect | `peterssonNormSq_weightTwo_qInt`, `harmonic_log_sandwich`, `qPrimeHecke_weightTwo_qInt_inner`, `qPrimeHecke_weightTwo_qInt_defect_log_sandwich` |
| Bost–Connes ladder commutators & weight-$k$ unitary intertwining | `deningerGen_comm_frob`, `deningerGen_comm_versh`, `deningerGen_double_comm_hecke`, `deningerExpFlow_intertwines_weight_k_hecke` |
| Commuting Euler-sieve projection, Pythagoras, and Möbius expansion | `sieveProj_idempotent`, `sieveProj_comm`, `sieveProj_insert`, `sieveProj_pythagorean`, `sieveProj_inclusion_exclusion_finset` |
| Continuous Mellin–Petersson Parseval identity | `deningerWave_qFrob_eq_deningerFlow`, `deningerFlow_mellin_scaling`, `deningerWave_mellin_eq_peterssonNormSqShift` |
| Single-ray Hecke telescoping & sub-exponential Ramanujan criterion | `hecke_single_ray_telescoping`, `hecke_single_ray_cauchy_schwarz_ramanujan_bound`, `hecke_single_ray_subexp_implies_ramanujan` |
| Behrend zero-carry 3-AP-free spheres & pigeonhole cardinality | `behrend_sphere_zero_carry_ap3_free`, `behrend_sphere_pigeonhole_card` |
| Iterated integer-matrix lift divisibility, Frobenius norm, and zero-forcing | `iterated_lift_two_step_gram_trace`, `iterated_lift_gl_gauge_invariant`, `iterated_lift_linear_divisibility`, `iterated_lift_frobenius_submul`, `iterated_lift_zero_forcing_wall` |
