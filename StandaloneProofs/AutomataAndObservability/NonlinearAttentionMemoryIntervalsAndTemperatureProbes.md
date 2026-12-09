# Nonlinear Attention Memory, Interval Universality, Temperature Probes, and Multichannel Frontiers

## Problem & Main Results

Finite-state and linear-recurrence memory bounds show what fixed-width linear models cannot remember—but what happens when an encoder is continuous and nonlinear, when stochastic states are allowed at odd horizons, when queries are probed across inverse temperatures $\beta$, or when $d$ parallel channels approximate the reciprocal attention kernel $k \mapsto 1/(k + 1)$?

1. **Continuous/Cantor universality vs. Lipschitz packing walls.** On compact metric spaces, equicontinuous memory faces a $1/2$ error floor (`compact_half_floor`), yet a fixed continuous map on the Cantor set or unit interval $[0, 1]$ can realize every bounded binary-word response table via unrestricted real seed precision (`universal_cantor`, `universal_interval`, `continuous_square_realization`). Imposing any finite Lipschitz constant breaks universality and forces doubly exponential seed packing (`labeled_query_packing`, `depth_lipschitz_cost`, `misses_binary_table`).

2. **Exact $H + 1$ stochastic binary-mean state budget at all horizons.** Using endpoint-prescribed Gauss–Radau quadrature nodes (`endpoint_nodes`) and coupled insertion modes (`insertion_modes`), strictly positive $(2m + 2)$-state stochastic machines realize every odd horizon $2m + 1$ (`odd_positive_attained`, `odd_horizon_attained`), establishing the exact minimum $H + 1$ state budget for every positive horizon $H$ (`least_states`), while proving strictly positive rows force signed readouts outside $[0, 1]$ (`strict_rows_force_signed`).

3. **Delayed-query Softmax obstructions, sparse continuous memory, and convex-hull widths.** By Rolle elimination for exponential sums (`exponential_coefficients_zero`), distinct real queries force full-rank Vandermonde/exponential determinants (`distinct_queries_det_ne_zero`, `least_width_all_queries`). Antipodal IVT obstructions (`scalar_encoder_error`, `softmax_scalar_encoder_error`) and locally Lipschitz Hausdorff-dimension floors (`locally_lipschitz_decoder_width`) bound nonlinear encoders, yet a token-count-independent continuous $2k$-moment soft-thresholding encoder on the Euclidean unit ball attains error $1/\sqrt{k+1}$ (`continuous_sparse_softmax`), strictly beating every width-$2k$ linear encoder for $n > 2(k + 1)$ (`sparse_strict_linear_gap`). One-number linear and continuous Softmax errors are governed solely by convex-hull extreme vertices (`key_hull_one_number`, `scalar_keys_continuous_one_number`, `equal_vertex_multiplicity`).

4. **Inverse-temperature probe complexity and multichannel Hankel frontiers.** Equivalence of Softmax readouts across inverse temperatures is characterized by pairwise logit-sum spectra and fiber imbalances (`readout_eq_iff_sum`, `all_iff_fibers`, `all_of_arbitrary_probes`), with minimum comparison count equal to incidence-matrix rank (`least_comparisons`) and exact value $m + n - \gcd(m, n)$ on arithmetic-progression logits (`all_iff_common_period`, `least_arithmetic_comparisons`). For $d$ parallel reciprocal channels, Kronecker Cauchy inverse-row certificates (`det_ne_of_channel_block_rows`) yield matching $\Theta(d \cdot \operatorname{relativeScale}(b, H))$ lower and upper frontiers (`channel_joint_lower`, `channel_joint_upper`) and tight near-unit tolerance scaling (`near_unit_all_horizons`).

## How the Proof Works

In Part I, `universal_cantor` encodes an entire infinite binary response table into the base-3 digits of a Cantor seed $x \in [0, 1]$ and uses Tietze extension to lift the continuous Cantor map to $[0, 1]$ (`universal_interval`); conversely, `depth_lipschitz_cost` shows that separating $2^T$ binary histories through an $L$-Lipschitz step map shrinks initial-seed separation by $L^{-T}$, overflowing the compact interval whenever $L$ is fixed (`misses_binary_table`).

In Part III, `moments_injective_on_sparse` uses Vandermonde nonsingularity to show that the first $2k$ power moments identify every $k$-sparse vector on the Euclidean unit ball uniquely, so Tietze extension produces a continuous decoder (`continuous_sparse_recovery`) achieving uniform error $1/\sqrt{k+1}$ independent of sequence length $n$. In Part IV, reading a logit table at distinct temperatures $\beta$ evaluates a finite exponential sum $\sum c_i e^{\beta \lambda_i}$, which vanishes identically only when all equal-exponent coefficients sum to $0$ (`exponential_coefficients_zero`), collapsing equivalence testing to the rank of the difference incidence matrix (`incidence_zero_iff`).

**Concrete worked witnesses:**
- **Arithmetic-progression probe count (`all_iff_common_period`, `least_arithmetic_comparisons`):** Comparing an $m$-term and $n$-term arithmetic progression of logits across inverse temperatures reduces to checking periodicity at $\gcd(m, n)$, requiring exactly $m + n - \gcd(m, n)$ temperature comparisons—no fewer suffice.
- **Sparse nonlinear memory beats linear width (`sparse_strict_linear_gap`):** For $n > 2(k + 1)$ tokens on the unit ball, the $2k$-coordinate continuous moment encoder beats every width-$2k$ linear encoder strictly in worst-case Softmax error.

## Prior Art & Exact Scope

**Attribution.** Cantor-set homeomorphisms and continuous extension follow Cantor (1883) and Tietze (1915); streaming approximate-counting bounds draw on Wang (*SODA* 2025). Hankel realization rank, Cauchy inverse certificates, and Gauss–Radau quadrature follow Kronecker (1881), Fliess (1974), Cauchy (1841), and Radau (1880). Uniqueness of real exponential sums goes back to Prony (1795) and Dirichlet; topological/convex obstructions use Borsuk–Ulam / IVT, Hausdorff-dimension monotonicity, and Krein–Milman polytope separation.

**Exact scope.** `universal_cantor` and `universal_interval` rely on unrestricted real precision in the seed $x \in [0, 1]$ (broken by any finite Lipschitz bound per `misses_binary_table`). `least_states` governs exact expected output of time-homogeneous row-stochastic machines with unrestricted real readouts (`strict_rows_force_signed` shows strictly positive transitions require readouts outside $[0, 1]$). `continuous_sparse_softmax` operates on the unit ball $\|v\|_2 \le 1$ with a continuous nonlinear decoder. Multichannel and near-unit frontiers (`channel_joint_lower`, `near_unit_all_horizons`) govern stationary real linear recurrences approximating $1/(k+1)$ on $[0, H]$.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to map the sharp boundary between finite/linear and continuous/nonlinear sequence memory in attention heads—proving Cantor-set interval universality, sharp $H + 1$ stochastic state sufficiency for odd binary-mean horizons, token-count-independent sparse softmax memory, inverse-temperature probe complexity, and multichannel Hankel precision frontiers.

## Map to the Lean File

All results are mechanized in [NonlinearAttentionMemoryIntervalsAndTemperatureProbes.lean](./NonlinearAttentionMemoryIntervalsAndTemperatureProbes.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Cantor/interval universality vs. Lipschitz packing impossibility | `compact_half_floor`, `continuous_square_realization`, `universal_cantor`, `universal_interval`, `depth_lipschitz_cost`, `misses_binary_table` |
| Sharp $H + 1$ odd-horizon stochastic budget & signed-readout forcing | `endpoint_nodes`, `odd_positive_attained`, `odd_horizon_attained`, `least_states`, `strict_rows_force_signed` |
| Exponential uniqueness, antipodal/Lipschitz floors & sparse continuous memory | `exponential_coefficients_zero`, `distinct_queries_det_ne_zero`, `softmax_scalar_encoder_error`, `locally_lipschitz_decoder_width`, `continuous_sparse_softmax`, `sparse_strict_linear_gap` |
| Convex-hull extreme-vertex & equal-multiplicity one-number widths | `exposed_modes_isLeast`, `scalar_keys_one_number`, `scalar_keys_continuous_one_number`, `key_hull_one_number`, `equal_vertex_multiplicity` |
| Inverse-temperature probe complexity & $m + n - \gcd(m, n)$ law | `readout_eq_iff_sum`, `all_of_arbitrary_probes`, `least_comparisons`, `all_iff_common_period`, `least_arithmetic_comparisons` |
| Multichannel Kronecker Hankel frontiers & near-unit relative scaling | `det_ne_of_channel_block_rows`, `channel_joint_lower`, `channel_joint_upper`, `slack_dyadic_width`, `near_unit_all_horizons` |
