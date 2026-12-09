# Linear-Recurrence Skolem Bridges, Dyadic Ridout Collapse, Low-Rank Householder Recurrences, and Modular Coercivity

## Problem & Main Results

This file pairs unconditional linear-algebra, shift-operator, dyadic-height, and modular-determinant theorems with conditional bridges to classical Diophantine hypotheses (Skolem/Positivity, Ridout, Subspace, Mordell, Erdős–Szemerédi, $abc$, and polynomial value rigidity):

1. **Rotary and integer-matrix linear recurrences.**
   Any $2 \times 2$ damped rotation $r R(\theta)$ obeys $y(k+2) = 2r\cos\theta\, y(k+1) - r^2 y(k)$, single-plane half-angle lag penalties obey an order-3 recurrence, and every scaled rational rotation $\begin{pmatrix} u & -v \\ v & u \end{pmatrix}$ ($v \neq 0$) has separable characteristic polynomial $X^2 - 2uX + (u^2 + v^2)$ over $\mathbb{Q}$ with nonzero constant term. Under a finite-horizon Skolem or Positivity oracle, infinite-horizon ties or sign changes reduce to an explicit finite prefix.

2. **Shift-operator annihilator algebra and oscillating escape brackets.**
   Evaluating $P \in R[X]$ on the forward shift turns polynomial multiplication into operator composition (`evalShift_mul`), yielding degree-$2m$ and $(2m+1)$ annihilators for $m$-plane rotary sequences and pairwise-coprime irreducible quadratic factors for distinct rational rotations. Unconditionally, any margin $m(k) = a - b k + \mathrm{osc}(k)$ with $b > 0$ and $|\mathrm{osc}(k)| \le M$ satisfies:
   - **Safe zone:** $k b < a - M \implies m(k) > 0$;
   - **Permanent lockout:** $k b > a + M \implies m(k) < 0$, guaranteeing a negative crossing at or before $\lfloor \max(0, (a+M)/b) \rfloor + 1$.

3. **Dyadic $S$-unit/Ridout halving, sum-product escape, and algebraic decision curves.**
   For odd $x \in \mathbb{Z}$, $\|x\|_2 \|2^k\|_2 = 2^{-k}$, so specializing an $S$-adic Ridout bound to $S = \{2\}$ halves the Diophantine exponent from $2 + \varepsilon$ to $1 + \varepsilon$:
   $$2^{-(1+\varepsilon)k} < \left|\alpha - \frac{x}{2^k}\right|,$$
   matching nearest-dyadic rounding $|\alpha - x/2^k| \le 2^{-k-1}$. Unconditionally, odd-mantissa dyadics obey affine and projective Weil height floors $k \log 2 \le h(x/2^k)$, arithmetic/geometric grids have sumset/productset size $\le 2N - 1$, and smooth complete intersections of $m$ quadrics in $\mathbb{P}^{m+1}$ follow the genus trichotomy $g = 0, 1, 5$ ($g \ge 5$ for $m \ge 3$). Conditionally, Erdős–Szemerédi forces $> |A|^{2-\varepsilon} - |A|$ out-of-alphabet values, Effective Mordell caps dyadic precision on plane curves at $B / \log 2$, and 2-adic Effective Subspace collapses tight dyadic $S$-unit cancellations onto low-height hyperplanes.

4. **$P$-step Householder recurrences, Fermat-prime modular coercivity, and $abc$/polynomial bridges.**
   A rank-1 gated update $S' = \alpha S(I - \beta k k^T) + \beta v k^T$ in any ambient dimension $d_k$ obeys an order-2 (ungated) or order-3 (gated) recurrence; more generally, an arbitrary periodic $P$-step Householder product $M = \bar{\alpha} I - K C K^T$ collapses via $K^T M = T' K^T$ to the $P \times P$ Gram–Schur matrix $T'$, giving dimension-independent order-$(P+1)$ and order-$(P+2)$ annihilators. Over $\mathbb{Z}$, a single nonzero reduced determinant $\det(N \bmod p) \neq 0$ (in particular at the Fermat prime $p = 65537$) certifies $|\det(2^{-s} N)| \ge 2^{-ns}$, row-scaled floors $2^{-\sum s_i} \le |\det M|$, and preconditioner-free real coercivity
   $$2^{-ns}|v_i| \le n \cdot n! \max(B, 1)^n Y$$
   from Cramer's rule. Finally, $abc$ bounds coprime dyadic perfect-power sums $u_1 2^k + u_2 = m^d$ by $m^{d-1-\varepsilon} \le K(2 u_1 u_2)^{1+\varepsilon}$ (at $d = 2, \varepsilon = 1/3$: $u_1 2^k + u_2 \le K^3 (2 u_1 u_2)^4$), and polynomial-value rigidity hypotheses give Landau sparsity for 2D rational Gram-energy polynomials and degree-2/rational-slope rigidity for sector packings.

## How the Proof Works

Two algebraic reductions drive the unconditional core. First, for a $P$-step periodic Householder update in $\mathbb{R}^{d_v \times d_k}$, induction shows the prefix product $\prod_{j=0}^{P-1}(I - \beta_j k_j k_j^T)$ takes the form $I - K C K^T$, where $K$ stacks the $P$ key vectors. Intertwining $K^T (\bar{\alpha} I - K C K^T) = (\bar{\alpha} I_P - (K^T K) C) K^T$ lifts to every polynomial $p$, so applying Cayley–Hamilton to the $P \times P$ matrix $T' = \bar{\alpha} I_P - (K^T K) C$ annihilates $(M - \bar{\alpha} I) \cdot p_{T'}(M)$ independently of $d_k$.

Second, for modular coercivity, $\det(N \bmod p) \neq 0$ forces $\det(N) \in \mathbb{Z} \setminus \{0\}$, hence $|\det N| \ge 1$ and $|\det(2^{-s} N)| \ge 2^{-ns}$. Combining this determinant floor with the Leibniz cofactor bound $|(\operatorname{adj} M)_{i,j}| \le n! \max(B, 1)^n$ inside $(\operatorname{adj} M)(M v) = (\det M) v$ gives an explicit $\ell^\infty$ lower bound on $Mv$ with zero floating-point condition-number estimation.

**Worked example of dyadic Ridout halving.** Take $\alpha = \sqrt{2}$ (root of $X^2 - 2$) and $S = \{2\}$. For any odd integer $x$ and $k \ge 1$, the 2-adic product is $\|x\|_2 \|2^k\|_2 = 1 \cdot 2^{-k}$, so multiplying Ridout's inequality $(2^k)^{-2-\varepsilon} < |\sqrt{2} - x/2^k| \cdot 2^{-k}$ by $2^k$ cancels one full power of $2^k$ and leaves $2^{-(1+\varepsilon)k} < |\sqrt{2} - x/2^k|$.

## Prior Art & Exact Scope

- **Classical Diophantine foundations:** T. Skolem (1934); K. Mahler (1935, *Proc. Kon. Nederl. Akad. Wet.* 38); C. Lech (1953, *Ark. Mat.* 2(5), 417–421); D. Ridout (1957, *Mathematika* 4); W. M. Schmidt (1972, *Ann. Math.* 96); H. P. Schlickewei (1977); P. Erdős & E. Szemerédi (1983); R. Fueter & G. Pólya (1923, *Vierteljahrsschr. Naturforsch. Ges. Zürich* 68, 380–386); D. Masser (1985) and J. Oesterlé (1988, *Séminaire Bourbaki* Exp. 694).
- **Interface attribution:** The conditional Diophantine hypotheses (`SkolemFiniteHorizon`, `PositivityFiniteHorizon`, `RidoutBoundProp`, `RatTwoAdicSubspaceBound`, `RatPlaneCurveHeightBound`, `RatSumProductWith`, `RatFourTermHeightBound`, `AbcNaturalInequalityAt`, `PolynomialFewValuesProp`, `SectorPackingProp`) model formal interfaces in Levent Alpöge's public Lean 4 archive `statements_only.tar.gz` (December 7, 2026).

**Exact scope.** All recurrence extractions, shift-operator identities, escape-time brackets, dyadic height floors, quadric genus formulas, $P$-step Householder collapses, modular determinant floors, and real coercivity bounds are unconditional. Every Diophantine horizon, precision, escape, or exponent-gap corollary is strictly conditional on its explicit hypothesis; no open Diophantine conjecture is proved unconditionally here.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to map exact bridges between classical Diophantine finiteness and hardness theorems (Skolem–Mahler–Lech, dyadic $S$-unit / Ridout precision collapse, Erdős–Szemerédi sum-product escape, Cayley–Hamilton orbit annihilation) and finite-precision neural sequence dynamics such as multi-plane Rotary Position Embeddings (RoPE) and low-rank recurrent updates. The modular coercivity theorems at the Fermat prime $65537$ connect dyadic rational weight certification to exact finite-field determinant checks.

## Map to the Lean File

All declarations live in [LinearRecurrenceSkolemDiophantineAndDyadicRidout.lean](./LinearRecurrenceSkolemDiophantineAndDyadicRidout.lean).

| Mathematical Result | Lean Declaration(s) |
| :--- | :--- |
| $2 \times 2$ damped/rotary recurrences & separable integer rotations | `dampedRot2_second_order_recurrence`, `rope_fourier_plane_recurrence`, `ropeLagPenalty_single_plane_recurrence`, `intSSM2_satisfies_recurrence`, `intRotSSM2_charpoly_separable_and_coeff0_ne_zero` |
| Conditional Skolem & Positivity finite-prefix equivalences | `intSSM2_tie_iff_bounded_of_skolem`, `intRotSSM2_infinite_margin_iff_finite_prefix`, `multiplane_intRot_infinite_margin_iff_finite_prefix` |
| Shift-operator annihilator algebra & $m$-plane rotary annihilators | `evalShift_mul`, `evalShift_monic_eq_zero_iff_recurrence`, `multiplane_rope_fourier_annihilated`, `multiplane_ropeLagPenalty_annihilated`, `multiplane_intRotQuad_prod_properties` |
| Unconditional oscillating + secular-drift escape-time bracket | `rope_fourier_abs_le_amplitude_sum`, `oscillating_secular_escape_bracket`, `oscillating_secular_guaranteed_crossing` |
| Dyadic 2-adic product, Ridout halving, and nearest-dyadic sharpness | `dyadic_two_adic_norm_product`, `dyadic_ridout_halves_exponent`, `nearest_dyadic_upper_bound`, `apexRadius_root_of_intPoly` |
| Grid sum-product witnesses, Erdős–Szemerédi escape, and 4-term bound | `arithmetic_grid_small_sumset`, `geometric_grid_small_prodset`, `quantization_alphabet_forced_escape_of_erdosSzemeredi`, `four_term_rational_cancellation_height_ceiling` |
| Dyadic Weil height floors, quadric genus trichotomy, Mordell & Subspace | `dyadic_logHeight₁_ge_bits`, `dyadic_proj_height_ge_bits`, `quadric_steering_genus_trichotomy`, `mordell_plane_curve_dyadic_precision_ceiling`, `dyadic_sunit_cancellation_forces_hyperplane` |
| Dimension-independent $P$-step Householder Gram–Schur recurrence collapse | `ungated_deltaNet_order2_recurrence`, `gated_deltaNet_order3_annihilated`, `lowRank_charpoly_annihilates_transpose`, `periodic_ungated_deltaNet_order_P_plus_1`, `periodic_gated_deltaNet_order_P_plus_2` |
| Mod-$p$ ($p = 65537$) dyadic determinant floors & real coercivity | `dyadic_matrix_det_abs_floor_of_mod_p`, `fermat_prime_65537_odd_prime`, `attention_modular_rank_65537_certifies_det_floor`, `dyadic_rowScaled_det_abs_floor_of_mod_p`, `mod_p_certifies_dyadic_coercivity` |
| Conditional $abc$ dyadic power ceilings & polynomial-value bridges | `naturalRadical_dyadic_pow_le`, `dyadic_sum_perfect_power_ceiling_of_abc`, `dyadic_sum_square_rmsnorm_gap_ceiling_of_abc`, `gram_energy_integer_values_landau_sparse_of_fewValues`, `activation_wedge_no_nonquadratic_or_irrational_packing_of_sectors` |
