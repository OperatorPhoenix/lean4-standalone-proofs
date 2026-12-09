# Habiro–Hecke Hankel Rank, Bergman–Jensen Duality, Weil Pencils, and Newton–Theta Walls

## Problem & Main Results

This file proves six families of results spanning Hankel realization theory, complex disc inequalities, quadratic-form pencils, formal-group Newton polygons, Arakelov slope unification, and Diophantine obstructions:

1. **Catalan–Hankel determinant and infinite Hankel rank.**
   For the weight-$k$ prime Hecke operator $T_p^{(k)} = U_p + p^{k-1}\varphi_p$ on $\mathbb{Z}[q]$, form the $r \times r$ vacuum Hankel matrix $H_{i,j} = \langle (T_p^{(k)})^{i+j} q, q \rangle_k$. It admits a lower-triangular Ballot–Cholesky factorization $H_r = L_r L_r^T$, giving
   $$\det(H_r) = (p^{k-1})^{r(r-1)/2} > 0, \qquad \det(H_r^{(1)}) = 1.$$
   Any $n$-dimensional linear system $(x, A, o)$ matching the vacuum moments through degree $2r - 2$ must satisfy $r \le n$, so no finite-dimensional linear realization can match the full sequence.

2. **2D Bergman $L^2$, Cauchy $L^1$, and pluricanonical Jensen duality.**
   On the disc $D(0, R) \subset \mathbb{C}$, circle Fourier orthogonality yields Parseval's identity, the 2D Bergman $L^2$ expansion
   $$\iint_{D(0,R)} |P|^2\,dA = \pi \sum_n |c_n|^2 \frac{R^{2n+2}}{n+1},$$
   point-evaluation bounds $\pi R^2 |P(0)|^2 \le \iint_{D(0,R)} |P|^2\,dA$ and $\pi R^2 |P(0)| \le \iint_{D(0,R)} |P|\,dA$, and a general weight-$m$ Jensen duality ceiling $\log v \le m(-\log R) - \frac{m}{2}\log\pi$ under unit area mass.

3. **Finite-node Weil–Guinand pencils and Finsler equivalence.**
   On $\mathbb{R}^R$, the finite-node form $W_\alpha(h) = \sum_{j=1}^M \bigl|\sum_{r=0}^{R-1} h_r \alpha_j^r\bigr|^2$ is positive semidefinite, and strictly positive definite whenever $M \ge R$ nodes $\alpha_j \in \mathbb{C}$ are distinct. By Finsler's lemma, strict positivity of any real quadratic form $W$ on a pole-canceling hyperplane $\{x : L(x) = 0\}$ is equivalent to $\exists \mu \in \mathbb{R}$ such that $W + \mu L^2$ is positive definite.

4. **Height-$h$ Newton-polygon divisibility and zero-forcing.**
   For any $p \ge 2$, $h \ge 1$, and height-$h$ endomorphism $f(X) = p X g(X) + X^{p^h} h_0(X) \in \mathbb{Z}[X]$, every power satisfies $p^{\lceil (p^h m - k)/(p^h - 1) \rceil} \mid (f^m)_k$. At $k = pm$, ordinary height $h = 1$ drops to exponent $0$, whereas height $h = 2$ retains exponent $\ge \max(\lfloor m/2 \rfloor,\, \lceil pm/(p+1) \rceil)$. Composing $L$ matrix stages whose entries arise from such coefficients forces the product to vanish whenever $\prod_j C_j < p^{\sum_j e_j}$.

5. **Twisted-lattice cancellation, Kodaira–Spencer dichotomy, and horizontal Arakelov shtukas.**
   The file proves main-term cancellation across $\dim/2 \le n \le \dim$, supersingular asymmetric jet clearance $p^k k! \mid p^b b!$ with positive valuation gain for $b < a$, carry-free Galois Frobenius cycle lifts, the rank-2 Kodaira–Spencer dichotomy (degree $\ge 3$ forces scalar endomorphisms, while quadratic irrationalities admit companion matrices), simplex exclusion, level-$2\ell$ Riemann–Hurwitz slope-2 transfers (including the Klein quartic $X(7)$ factor $4/7$), Hoeffding inert-prime square bounds $(n+1)^6 L^5$, and a unified `HorizontalArakelovShtuka` slope bound instantiating four rank-2 Diophantine regimes.

6. **Big Witt $abc$ defect, `AbsoluteShtukaDatum`, and infiltration barriers.**
   The Big Witt defect series $\Delta_W(a,b)(T) = 1 + ab T^2/(1 - (a+b)T)$ obeys $(1 - (a+b)T)\Delta_W(a,b) = (1 - aT)(1 - bT)$ and couples Frobenius $p$-th powers directly to the Witt carry cocycle $C_p(a,b)$. For an abstract `AbsoluteShtukaDatum`, strict contraction $1 + \beta < \lambda$ bounds the slope additively over legs, while equality $\beta = \lambda - 1$ admits arbitrarily large slopes. Three geometric sign/angle barriers (Hodge-index sign trap, Castelnuovo–Severi trace bound, and balanced Galois-orbit obtuse-angle floor $-\|v\|^2/(m-1)$) accompany the $\operatorname{Sym}^D$ Coppersmith volume cliff $D(L_{ABC}/2 - L_c)$ and universal trivial-power infiltration $(bX - aY)^D$.

## How the Proof Works

In Part I, iterating $T_p^{(k)}$ on the vacuum $q$ produces a Ballot-triangle expansion in the orthogonal ray basis $e_j = (p^j)^{k-1} q^{p^j}$ with coefficients $B(m, j) (p^{k-1})^{(m-j)/2}$. Self-adjointness rewrites $\langle (T_p^{(k)})^{i+j} q, q \rangle_k = \langle (T_p^{(k)})^i q, (T_p^{(k)})^j q \rangle_k$, turning $H_r$ into $L_r L_r^T$. Because $B(i, i) = 1$ and $B(i, s) = 0$ for $s > i$, $L_r$ is lower triangular with diagonal $(\sqrt{p^{k-1}})^i$, giving $\det(H_r) = (\det L_r)^2 = (p^{k-1})^{r(r-1)/2}$. Any $n$-dimensional realization has Hankel blocks of rank at most $n$, forcing $r \le n$ for every $r$.

In Part IV, expanding $(pXg + X^{p^h} h_0)^m$ by the binomial theorem shows that the $j$-th summand carries both a factor $p^j$ and minimal $X$-degree $j + p^h(m - j)$. Contributing to degree $k$ requires $j + p^h(m - j) \le k$, which rearranges to $(p^h - 1) j \ge p^h m - k$, forcing $j \ge \lceil (p^h m - k)/(p^h - 1) \rceil$.

**Concrete obstruction witnesses in Part VI.** First, setting $\beta = \lambda - 1$ with empty legs in `AbsoluteShtukaDatum` reduces the modification inequality $\lambda \mu \le (1 + \beta)\mu$ to $\lambda\mu \le \lambda\mu$ for every slope $\mu = M$, proving $1 + \beta < \lambda$ is sharp. Second, for any $a + b = c$ and divisors $A \mid a$, $B \mid b$, $C \mid c$, the trivial power $(bX - aY)^D$ vanishes at $(a, b)$ and simultaneously satisfies all three Coppersmith congruence chains up to order $m \le D$, preventing naive single-triple lattice methods from separating genuine relations from $(bX - aY)^D$.

## Prior Art & Exact Scope

- **Hecke–Petersson, Catalan–Hankel, and weighted automata:** E. Hecke (1937, *Math. Ann.* 114); H. Petersson (1939); classical Catalan–Hankel identity $\det(C_{i+j}) = 1$; J. W. Carlyle & A. Paz (1971) and M. Fliess (1974) on Hankel rank realization. The infinite-Hankel-rank non-realizability of the formal $\mathbb{Z}[q]$ Habiro–Hecke sequence is a boundary obstruction on that polynomial model.
- **Bergman/Jensen duality, Weil positivity, and Finsler's lemma:** J.-B. Bost (2001, *Publ. Math. IHÉS* 93; 2020, *Prog. Math.* 334); J. Milnor (1958, *Comment. Math. Helv.* 32); J. W. Wood (1971, *Comment. Math. Helv.* 46); A. Weil (1952, *Comm. Sém. Math. Univ. Lund*, 252–265); P. Finsler (1937, *Comment. Math. Helv.* 9, 188–192).
- **Formal groups, Arakelov geometry, and Coppersmith bounds:** J. Lubin & J. Tate (1965, *Ann. Math.* 81, 380–387); A. Weil (1948, Castelnuovo–Severi); P. Vojta (1987, *LNM* 1239); G. Faltings (1991, *Ann. Math.* 133); D. Coppersmith (1997, *J. Cryptology* 10, 233–260); A. Langer (2003, *Proc. LMS* 86(2), 358–396); J. Borger (2009, arXiv:0906.3146).
- **Interface attribution:** The pluricanonical height-to-forms duality, twisted-lattice sign-flip cancellation, supersingular jet normal forms, level-$2\ell$ modular-curve reductions, $(n+1)^6 L^5$ exponent laws, and `HorizontalArakelovShtuka` / `AbsoluteShtukaDatum` interfaces model and analyze signatures in Levent Alpöge's public Lean 4 archive `statements_only.tar.gz` (December 7, 2026).

**Exact scope.** The Weil quadratic form is proved for finite complex node sets and does not connect to the zeros of $\zeta(s)$ or prove RH/ERH. The `HorizontalArakelovShtuka` and `AbsoluteShtukaDatum` bounds are strictly conditional on their product-formula admissibility or strict contraction hypotheses; no unconditional proof of the $abc$ conjecture, Effective Roth, Effective Subspace, or Effective Mordell is claimed.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to formalize unit-circle Parseval identities, infinite-rank Habiro Hankel–Bergman duality, 2D Bergman/Cauchy/Jensen inequalities, Newton–theta height floors, and $\mathrm{Sym}^D$ Coppersmith volume-gain cliffs ($A B C \le c^2$) together with trivial-power infiltration walls. These results delineate exact algebraic boundaries for lattice-based and theta-lift approaches to Diophantine approximation.

## Map to the Lean File

All declarations live in [HabiroHankelBergmanDualityAndNewtonTheta.lean](./HabiroHankelBergmanDualityAndNewtonTheta.lean).

| Mathematical Result | Lean Declaration(s) |
| :--- | :--- |
| Ballot–Cholesky factorization & Catalan–Hankel determinant | `habiroHankel_eq_mul_transpose`, `habiroHankel_det`, `catalan_hankel_det_eq_one` |
| Minimum realization dimension & infinite Hankel rank of $\mathcal{H}_k$ | `habiroHecke_realization_width_ge`, `no_finite_dim_habiro_hecke_realization` |
| Circle mean-value, Parseval, 2D Bergman $L^2$, and Cauchy $L^1$ bounds | `circle_mean_eval_poly`, `circle_parseval_poly`, `bergman_disc_l2_identity`, `bergman_disc_l2_point_eval_bound`, `cauchy_disc_l1_point_eval_bound` |
| General weight-$m$ pluricanonical Jensen–Bergman duality | `pluricanonical_jensen_finite_step`, `pluricanonical_disc_duality_heightLe_to_formsLe` |
| Finite-node Weil positive definiteness & Finsler pencil equivalence | `weilQuadForm_posDef_of_injective_ge`, `primitive_weil_positivity_iff_shifted_posdef` |
| Height-$h$ Newton-polygon divisibility, height-2 separation, and zero-forcing | `height_h_endomorphism_pow_coeff_dvd`, `height_two_vs_height_one_separation_at_pm`, `newton_theta_lift_zero_forcing_wall` |
| Twisted-lattice sign-flip, asymmetric CM jets, and Frobenius cycle lifts | `twisted_lattice_star_inequality_sign_flip_cancellation`, `has_normal_form_supersingular_asymmetric_jet_divisibility`, `has_normal_form_asymmetric_quotient_and_divisibility_gain`, `frobenius_cycle_carry_free_degree_one_lift` |
| Kodaira–Spencer dichotomy, simplex exclusion, $X(2\ell)$/$X(7)$ transfers, Hoeffding law | `kodaira_spencer_quadratic_vs_cubic_dichotomy`, `simplex_exclusion_and_vertical_twisted_gauge_cancellation`, `modular_curve_x2ell_slope_two_and_klein_quartic_abc_reduction`, `klein_quartic_x7_linear_abc_specialization`, `hoeffding_inert_prime_squares_and_log_height_absorption_laws` |
| Unified rank-2 `HorizontalArakelovShtuka` four-flagship instantiation | `HorizontalArakelovShtuka.hn_slope_bound_of_admissible`, `horizontal_shtuka_four_flagship_instantiations` |
| Big Witt $abc$ defect rational identity & Frobenius carry discrepancy | `wittAbcDefectSeries_mul_denom`, `wittAbcDefectSeries_in_leg_ideal`, `wittAbcDefectSeries_frobenius_carry_discrepancy` |
| `AbsoluteShtukaDatum` contraction, Borger sharpness, and orbifold bound | `absoluteShtuka_slope_contraction`, `absoluteShtuka_borger_cancellation_barrier`, `absoluteShtuka_orbifold_bmyRhoC_bound`, `absoluteShtuka_nonvacuous_witness` |
| Hodge sign trap, Castelnuovo–Severi, Galois obtuse angle, Coppersmith walls | `fixed_surface_hodge_index_sign_trap`, `castelnuovo_severi_weil_trace_bound`, `galois_orbit_obtuse_angle_wall`, `coppersmith_abc_volume_gain_le`, `coppersmith_trivial_power_infiltrates_all_divisors`, `equal_height_bidegree_infiltration_ratio` |
