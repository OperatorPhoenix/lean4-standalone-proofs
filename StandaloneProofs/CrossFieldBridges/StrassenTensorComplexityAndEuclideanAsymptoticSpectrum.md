# Strassen Tensor Complexity, Border-Rank Orbit Gap, and Euclidean Asymptotic Spectrum

## Problem & Main Results

Strassen's asymptotic spectrum maps bilinear complexity problems (such as $2 \times 2$ matrix multiplication and higher-order tensor contractions) into monotone, additive, multiplicative real spectral points. How do subcubic rank bounds, border-rank orbit gaps, non-positively curved $\mathrm{CAT}(0)$ Hilbert spectral geometry, exterior CAR algebras, and gauge-invariant gated-MLP cubic tensors connect in one algebraic framework?

1. **Strassen 3-tensor semiring, spectral-point lower bounds, and flattening.** Under direct sum $\oplus$ and Kronecker product $\otimes$, 3-tensor rank is subadditive and submultiplicative (`directSum3_rank_subadditive`, `kronecker3_rank_submultiplicative`, `tensorPow3_rank_pow`). Any spectral point $\zeta$ (`StrassenSpectralPoint`) bounds asymptotic rank from below (`StrassenSpectralPoint.le_rpow_of_tensorPow_rank`), while mode-1 flattening gives explicit matrix-rank lower bounds (`rank_lower_bound_of_flattening1_rightInv`).

2. **$W$-tensor border-rank separation and Strassen's $2 \times 2$ rank-7 theorem.** The $W$-tensor $e_0\otimes e_0\otimes e_1 + e_0\otimes e_1\otimes e_0 + e_1\otimes e_0\otimes e_0$ has exact tensor rank $3$ (`wTensor3_rank_le_three`, `wTensor3_not_rank_two`), yet sits in the orbit closure of rank-2 tensors (`wTensor3_border_rank2_degeneration`), proving $\underline{R}(W) \le 2 < 3 = R(W)$. For $2 \times 2$ matrix multiplication `matMulTensor2`, flattening certifies rank $\ge 4$ (`matMulTensor2_rank_ge_four`), while Strassen's 7-product bilinear algorithm proves rank $\le 7$ and yields the subcubic power law (`strassen_matMul2_rank_le_seven`, `strassen_subcubic_power_law`).

3. **Euclidean $\mathrm{CAT}(0)$ spectral pricing, CAR algebra, and triangle half-perimeter.** Abstract log-spectral prices satisfy ordinary-sum and placement-Lipschitz bounds (`ordinary_sum_price_bound`, `placement_transport_lipschitz`). Every real inner-product space is $\mathrm{CAT}(0)$ (`innerProductSpace_cat0`, `cat0_four_point_inequality`), yielding the six-party energy-saving inequality (`six_party_cat0_energy_saving`) and obstructing any isometric $\mathrm{CAT}(0)$ embedding of the Hamming square (`not_exists_cat0_isometric_hamming_square`), while geometric-mean cut rank fails subadditivity (`geomMean_cutRank_strictly_superadditive`). Characteristic-free exterior creation/deletion operators satisfy canonical anticommutation relations (`car_anticommutation`), the Vandermonde–Pascal matrix is unimodular (`pascalMatrix_det_one`), and convex-hull support functions equate triangle mean width to half-perimeter (`triangle_mean_width_eq_half_perimeter`).

4. **Gated-MLP cubic tensor gauge invariance.** Casting a tied SwiGLU cubic tensor as a local restriction of a diagonal 3-tensor (`swiglu_cubic_tensor3_as_diagonal_restriction`) proves that local invertible and orthogonal gauges preserve every Strassen spectral point (`local_invertible_gauge_preserves_spectral_point`, `swiglu_orthogonal_gauge_preserves_spectral_point`), paired with a multi-branch Kraus-sum price ceiling (`mib_kraus_sum_price_ceiling`).

## How the Proof Works

For the $W$-tensor separation, `wTensor3_not_rank_two` evaluates the mode-1 flattening and checks that any rank-2 decomposition forces a contradiction among the bilinear slice equations, whereas `wTensor3_border_rank2_degeneration` exhibits the explicit $\varepsilon$-parametrized rank-2 family
$$W_\varepsilon = \frac{1}{\varepsilon}\Bigl((e_0 + \varepsilon e_1)^{\otimes 3} - e_0^{\otimes 3}\Bigr) = W + O(\varepsilon),$$
which converges coefficientwise to `wTensor3` as $\varepsilon \to 0$. For $2 \times 2$ matrix multiplication, `strassen_matMul2_rank_le_seven` constructs Strassen's 7 rank-1 factor triples directly and verifies entrywise equality with `matMulTensor2`; taking $k$-th Kronecker powers (`tensorPow3_rank_pow`) immediately yields $R(\langle 2^k, 2^k, 2^k\rangle) \le 7^k$.

On the geometric side, `innerProductSpace_cat0` expands the parallelogram law in a real inner-product space to establish the $\mathrm{CAT}(0)$ comparison inequality, from which the four-point inequality rules out the Hamming square (where the opposite-diagonal sum exceeds the side-square sum).

**Concrete worked witnesses:**
- **Hamming square violates $\mathrm{CAT}(0)$ (`hamming_square_violates_cat0_fourPoint`, `not_exists_cat0_isometric_hamming_square`):** On the 4-vertex Hamming cycle $\{0, 1\}^2$ with $\ell_1$ distance, opposite vertices sit at distance $2$ while adjacent sides have distance $1$, violating the $\mathrm{CAT}(0)$ four-point bound and blocking any isometric embedding into a $\mathrm{CAT}(0)$ space.
- **Triangle copying marginal cost (`triangle_copy_marginal_cost_eq_half_excess`, `triangle_copy_marginal_cost_eq_zero_on_segment`):** Inserting a point into the convex hull of a triangle adds marginal support-width cost equal to half the perimeter excess, vanishing identically along the boundary segment.

## Prior Art & Exact Scope

**Attribution.** Rank-7 $2 \times 2$ matrix multiplication is Strassen (*Numer. Math.* 1969); border rank and orbit-closure degeneration are due to Bini, Capovani, Romani & Lotti (*Inf. Process. Lett.* 1979) and Bini (*SIAM J. Comput.* 1980); the asymptotic spectrum of tensors is Strassen (*Crelle* 1988), synthesized by Landsberg (*Tensors: Geometry and Applications*, 2012) and Wigderson & Zuiddam (2023). Hilbert-space spectral price calculus, $\mathrm{CAT}(0)$ spectral geometry, exterior CAR algebra, and half-perimeter mean-width pricing draw on the OpenAI Math Release (November 2026).

**Exact scope.** Formalizes the finite-dimensional 3-tensor semiring, explicit rank/border-rank separations ($W$-tensor, $2 \times 2$ matrix multiplication), and finite-dimensional $\mathrm{CAT}(0)$/CAR/mean-width laws. Does not mechanize non-constructive existence of Euclidean flats in arbitrary dimensions, Strassen's general Positivstellensatz compactness theorem for the full asymptotic spectrum, or post-Strassen exponents ($\omega < 2.807$).

## Research Context

Pure theoretical / structural result (no empirical model run); developed to formalize Strassen's tensor restriction preorder, $2 \times 2$ rank-7 subcubic power laws, rank vs. border-rank separation, and Euclidean asymptotic spectrum monotone functionals, together with algebraic invariance bridges to orthogonal gated-MLP gauges and circuit-localization Kraus sums (verified via 6 planted CPU checks).

## Map to the Lean File

All results are mechanized in [StrassenTensorComplexityAndEuclideanAsymptoticSpectrum.lean](./StrassenTensorComplexityAndEuclideanAsymptoticSpectrum.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Spectral price calculus & non-spectrality of geometric-mean cut rank | `SpectralPriceCore`, `ordinary_sum_price_bound`, `placement_transport_lipschitz`, `geomMean_cutRank_strictly_superadditive` |
| Exterior CAR algebra & Vandermonde–Pascal unimodularity | `car_anticommutation`, `car_create_anticomm`, `car_delete_anticomm`, `vandermonde_pascal_gram_identity`, `pascalMatrix_det_one` |
| $\mathrm{CAT}(0)$ geometry, Hamming-square obstruction & 6-party energy saving | `innerProductSpace_cat0`, `cat0_four_point_inequality`, `hamming_square_violates_cat0_fourPoint`, `not_exists_cat0_isometric_hamming_square`, `six_party_cat0_energy_saving` |
| Support functions, triangle half-perimeter & convex-hull copying | `supportFn_submodular_of_intersecting`, `triangle_mean_width_eq_half_perimeter`, `triangle_copy_marginal_cost_eq_half_excess`, `triangle_copy_marginal_cost_eq_zero_on_segment` |
| SwiGLU cubic 3-tensor restriction & spectral-point gauge invariance | `swiglu_cubic_tensor3_as_diagonal_restriction`, `local_invertible_gauge_preserves_spectral_point`, `swiglu_orthogonal_gauge_preserves_spectral_point`, `mib_kraus_sum_price_ceiling` |
| Strassen 3-tensor semiring, spectral points & mode-1 flattening | `directSum3_rank_subadditive`, `kronecker3_rank_submultiplicative`, `tensorPow3_rank_pow`, `StrassenSpectralPoint.le_rpow_of_tensorPow_rank`, `rank_lower_bound_of_flattening1_rightInv` |
| $W$-tensor rank 3 vs. border rank 2 & Strassen $2 \times 2$ rank 7 | `wTensor3_rank_le_three`, `wTensor3_not_rank_two`, `wTensor3_border_rank2_degeneration`, `matMulTensor2_rank_ge_four`, `strassen_matMul2_rank_le_seven`, `strassen_subcubic_power_law` |
