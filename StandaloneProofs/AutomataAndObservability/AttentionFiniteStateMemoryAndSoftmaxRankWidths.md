# Finite-State Memory, Hankel Rank, Stochastic Realization, and Softmax Delayed-Query Widths

## Problem & Main Results

How much finite memory—measured in discrete states, stochastic states, linear Hankel dimension, or continuous summary coordinates—is required to simulate uniform or softmax attention over a streaming prefix? This unit proves exact sharp thresholds across all four regimes:

1. **Exact linear Hankel rank of uniform-logit attention.**
   - Single-needle uniform-logit attention produces the reciprocal response $1/(k + 1)$ (`needleOutput_eq`). Because the shifted Hilbert matrix $H_{ij} = 1/(i + a + j)$ is nonsingular (`hilbert_det_ne_zero`), its continuation row space is infinite-dimensional (`infinite_hankel_row_space`), ruling out any fixed-width exact linear realization (`no_fixed_width_needle_realization`).
   - On any finite prefix of length $L$, the exact minimal real linear state width is $\lceil L/2 \rceil$ (`width_r_matches_two_r_outputs`, `least_width`).

2. **Deterministic and stochastic finite-state memory budgets for binary streams.**
   - Every clock-free finite-state machine (deterministic or row-stochastic) incurs worst-case all-word error $\ge 1/2$ (`deterministic_half_floor`, `stochastic_half_floor`, attained by `constant_half`), while single-needle tracking with $m$ states has exact minimax error $1/(2(m+1))$ (`needle_budget_iff`).
   - For exact finite-horizon binary means on horizon $H \ge 2$, the exact deterministic clock-free state count is
     $$\mathrm{budget}(H) = \frac{H(H+1)}{2} + \varphi(H) - 1$$
     (`exact_budget_iff`), holding flat across a sharp precision plateau strictly below $1/(2H(H-1))$ before dropping at exact tolerance $1/(2H(H-1))$ (`precision_plateau_iff`, `first_budget_drop`).
   - Approximate deterministic tracking undergoes sharp phase transitions at error thresholds $1/4$ and $1/2$: strictly below $1/4$, state count is quadratic $\Omega(H^2)$ (`quadratic_lower`, `subquarter_scaling`), collapsing to linear $2H + 1$ at $1/4$ (`quarter_upper`) and staying $\Omega(H)$ strictly below $1/2$ (`subhalf_scaling`).
   - For exact expected output of row-stochastic machines, every horizon requires $K \ge H + 1$ states (`states_ge_horizon_add_one`); Gaussian quadrature on $[0, 1]$ attains exact minimum $2m + 1$ states at every even horizon $H = 2m$ (`gaussian_moments`, `even_least_states`), while a $[0, 1]$-bounded reservoir uses $2H$ states (`bounded_reservoir`).

3. **All-width delayed-query softmax minimax errors and two-coordinate affine rescue.**
   - Compressing $n$ scalar values ($\|v\|_2 \le 1$) into an $m$-dimensional linear summary before an arbitrary delayed softmax query reduces over free logits to simplex vertices (`freeRows_iff_vertices`) with exact trace lower bound (`freeRows_trace_floor`) and exact Parseval-frame attainment via prescribed projection diagonals (`prescribed_projection_diagonal`, `orthogonal_width_iff`, `all_vertex_subset_isLeast`, `free_logits_isLeast`).
   - Allowing a continuous two-coordinate encoder with affine decoder achieves exact minimax error
     $$\mathrm{affineRadius}(n) = \sqrt{\frac{1 - e(1 - e)}{2}}, \qquad e = \frac{1}{n - 1}$$
     (`affine_isLeast`, `free_affine_isLeast`), strictly beating both the optimal 1-scalar encoder (`affineRadius_lt_one_scalar`) and **every** width-2 linear measurement encoder for all $n \ge 4$ (`affineRadius_lt_two_linear`).

## How the Proof Works

For exact binary means on horizon $H$, every reduced fraction $p/q$ with $1 \le q \le H$ ($0 \le p \le q$) is reachable and pairwise distinguishable by appending constant suffixes, giving Farey count $\sum_{q=1}^H \varphi(q)$ adjusted by boundary states to $H(H+1)/2 + \varphi(H) - 1$; the smallest gap between distinct Farey fractions of denominator $\le H$ is $1/(H(H-1))$, creating the sharp precision plateau at half that gap. Below error $1/4$, adapting Yichuan Wang's rectangle/potential method forces $\Omega(H^2)$ distinct states; at error $1/4$, tracking only the signed count difference $2(\#1) - t$ in $[-H, H]$ achieves $2H + 1$ states.

In the delayed-query softmax setting, prescribed-diagonal orthogonal projections are constructed explicitly by finite sequences of planar rotations (`prescribed_projection_diagonal`) matching Schur–Horn diagonal majorization. For two-coordinate affine decoding, Helly's theorem on finite convex intersections establishes the minimax lower bound (`affine_decoder_floor`), matched by an explicit continuous sup-slope encoder (`continuous_affineCode`).

**Worked separation witnesses.**
- *Sharp $1/4$ phase transition:* moving tolerance from $1/4 - \varepsilon$ to $1/4$ drops deterministic binary-mean state complexity from quadratic $\Theta(H^2)$ (`subquarter_scaling`) to linear $2H + 1$ (`quarter_upper`).
- *Nonlinear two-coordinate beat over width-2 linear summaries:* for every $n \ge 4$, `affineRadius n` lies strictly below the optimal 2-dimensional linear subspace error (`affineRadius_lt_two_linear`), proving even simple continuous affine decoders outperform all linear summaries of equal dimension.

## Prior Art & Exact Scope

- **Hankel rank and streaming counting:** L. Kronecker (1881); M. Fliess (*JMPA* 53, 1974); Y. Wang (*SODA 2025*, §4).
- **Quadrature, convexity, and frame theory:** C. F. Gauss (1814); E. Helly (1923); I. Schur (1923); A. Horn (1954).
- **Provenance:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Exact scope:** Deterministic state budgets assume clock-free, time-homogeneous automata queried at arbitrary horizons $\le H$. Stochastic budgets govern exact *expected* output (tight $(2m+1)$-state phase machines use flagged readouts $> 1$; `bounded_reservoir` restricts readouts to $[0, 1]$). Hankel width bounds apply to exact linear realizations of $1/(k+1)$. Softmax query widths measure worst-case error over $\|v\|_2 \le 1$ for value-linear or two-coordinate continuous affine decoders.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to prove exact finite-state, Hankel-rank, mean-state complexity, and Softmax query-width lower and upper bounds for uniform and Softmax attention heads, mapping the sharp threshold ($1/4$ error vs. logarithmic/infinite-rank regimes) where finite memory can or cannot simulate attention.

## Map to the Lean File

All declarations live in [AttentionFiniteStateMemoryAndSoftmaxRankWidths.lean](./AttentionFiniteStateMemoryAndSoftmaxRankWidths.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Switched Hankel realization & exact $\lceil L/2 \rceil$ width for $1/(k+1)$ | `realizes_iff_hankel_finrank`, `width_ge_of_invertible_block`, `hilbert_det_ne_zero`, `no_fixed_width_needle_realization`, `least_width`, `infinite_hankel_row_space` |
| All-word $1/2$ floors & exact single-needle $1/(2(m+1))$ budget | `deterministic_half_floor`, `stochastic_half_floor`, `constant_half`, `needle_budget_iff` |
| Exact Farey binary-mean budget, $1/(2H(H-1))$ plateau & $1/4$ phase split | `exact_budget_iff`, `precision_plateau_iff`, `first_budget_drop`, `quadratic_lower`, `subquarter_scaling`, `quarter_upper`, `subhalf_scaling` |
| Stochastic $H+1$ lower bound & Gaussian-quadrature $2m+1$ minimum | `states_ge_horizon_add_one`, `bounded_reservoir`, `gaussian_moments`, `even_least_states` |
| Prescribed Parseval frames & exact all-width delayed softmax minimax | `freeRows_iff_vertices`, `freeRows_trace_floor`, `prescribed_projection_diagonal`, `orthogonal_width_iff`, `all_vertex_subset_isLeast`, `free_logits_isLeast` |
| Two-coordinate continuous affine minimax beating width-2 linear encoders | `continuous_affineCode`, `affine_decoder_floor`, `affine_isLeast`, `free_affine_isLeast`, `affineRadius_lt_one_scalar`, `affineRadius_lt_two_linear` |
