# Attention Log-Odds Rank, Causal Width, Feature Extrapolation, Reversible Address Pooling, and Preconditioned Certification

## Problem & Main Results

A finite softmax attention head maps query–key bilinear scores $L_{ij} = \langle q_i, k_j \rangle$ (with optional key biases $b_j$) through row-wise normalization $A_{ij} = e^{L_{ij}} / \sum_\ell e^{L_{i\ell}}$, hiding additive row shifts and $\mathrm{GL}(d)$ basis rotations. This module characterizes the exact minimum head width, held-out extrapolability, lossless address pooling, multi-head write identifiability, scalar readout fibers, and preconditioned perturbation stability of finite attention heads:

1. **Unrestricted, Causal, Projected, and Tied Head Width.**
   - Row-softmax tables coincide if and only if their score matrices differ by a row-constant shift (`softmax_eq_iff_log_shift`). Consequently, the exact minimum query–key width realizing an attention matrix equals the rank of its reference-anchored log-odds table (`attention_width_iff_log_odds_rank`), and allowing arbitrary free key biases drops the exact minimum width to the rank of the anchored four-corner interaction table (`attention_key_bias_width_iff_four_corner_rank`), with every integer width realized (`exact_width_all_dimensions`).
   - For lower-triangular causal attention, exact minimum width is governed by restricted column-tail pivot rank completion (`triangular_completion_iff`, `causal_attention_width_iff`). Fixed-feature projected width reduces to range, kernel, and rank tests (`projected_attention_width_iff`), while tied query–key attention ($Q = K$) is characterized by positive semidefinite Gram rank (`tied_attention_width_iff`) and a complete nonnegative constant-offset fiber (`minimal_gram_identifiability`, `full_gram_fiber`).

2. **Calibration Cross Gauge, Extrapolation, and Saturated Borders.**
   - A nonsingular $d \times d$ calibration cross fixes the $\mathrm{GL}(d)$ basis gauge uniquely and determines the entire rank-$d$ score table (`cross_iff_unique_gauge`, `cross_determines_table`); dropping any single cell of the cross destroys rank-$d$ determination (`determines_pivot_source_iff_contains_cross`).
   - Outside the observed query and key feature spans, rank-one perturbations remain indistinguishable (`indistinguishable_rank_one`), characterizing held-out extrapolability (`observational_extrapolability_iff`) and the exact attainable contrast range on a rank-capped fiber (`specific_fiber_range`). Saturated log-odds borders uniquely determine three-key normalized rows (`row_unique_of_saturated_log_odds_border`), and general sparse linear-roster identifiability reduces to a rank-$2d$ nullspace test (`sparse_score_iff_nullspace`).

3. **Reversible & Masked Address Pooling and Pre-Norm Compilers.**
   - Merging key addresses is lossless (admits a deterministic reverse channel) if and only if all four-corner interactions vanish within each merged fiber, equivalently if the pooling refines reference-centered key signatures (`reversiblePool_iff_fourCorner`, `reversiblePool_iff_refines_signature`, `native_qk_pool_iff`).
   - Under visibility masks, reversible pooling holds if and only if merged keys share identical visibility supports and vanish on common-support four-corners (`masked_reverse_iff_support_and_fourCorner`), forcing strict injectivity on full causal triangular tables (`full_causal_reverse_iff_injective`). Flat fibers compile into an exact representative head with row-stochastic fiber-supported value mixing (`exists_compiled_head_iff_fourCorner`), lift across pre-norm residual states via finite basis pullback (`prenorm_basis_iff_compiled_head`), and otherwise incur a quantitative two-row residual-write error floor (`two_row_write_error_floor`).

4. **Multi-Head Aggregate Writes, Scalar Fibers, and Preconditioned Certification.**
   - Recovering strictly positive multi-head probabilities from a single linear residual write is equivalent to trivial zero-mass kernel and joint contrast independence (`fixed_value_aggregate_iff`, `positive_probabilities_iff_contrast_independent`), enforcing the coordinate lower bound $h \cdot k \le m$ (`minimum_observable_coordinates`).
   - Native uniform-bias fixed-key softmax injectivity is equivalent to absence of a finite sign-vector witness (`uniform_bias_identifiability_iff_no_sign_witness`), while scalar exponential readouts obey sharp Chebyshev fiber caps (`level_at_n_queries_forces_constant`, `every_maximal_fiber_realized`) and exact monotone-nonconstant identifiability on three fixed-bias addresses (`extremum_alias_at_every_step`, `identified_iff_monotone_nonconstant`).
   - From an approximate inverse preconditioner with residual bound $\eta < 1$, every score minor in an entrywise $\ell_\infty$ perturbation box remains nonsingular (`det_ne_zero_of_preconditioned_budget`) with certified inverse decoder gain $\|x\|_\infty \le K e / (1 - \eta)$ (`preconditioned_inverse_gain`).

## How the Proof Works

Row-softmax eliminates an additive row shift $r_i$ from $L_{ij}$, so subtracting a reference column $j_0$ yields the exact log-odds matrix $\Delta_{ij} = \log(A_{ij}/A_{ij_0}) = L_{ij} - L_{ij_0}$, whose rank equals the minimum factor dimension $d$ in $L_{ij} = \langle q_i, k_j \rangle + r_i$. Allowing free key biases $b_j$ adds a column shift canceled by subtracting a reference row $i_0$, leaving the four-corner matrix
$$F_{ij} = L_{ij} - L_{ij_0} - L_{i_0 j} + L_{i_0 j_0}$$
whose rank is the exact key-bias width. For causal lower-triangular tables, greedy minimal-rank completion builds factors inductively by pivoting on restricted lower-right column tails (`triangular_completion_iff`). For reversible pooling, deterministic stochastic post-processing collapses onto proportional columns (`deterministic_reverse_iff_proportional`), which for positive softmax rows reduces to constant column log-ratios and hence vanishing four-corner residues.

**Worked structural obstructions.**
- *Full causal rigidity (`full_causal_reverse_iff_injective`):* in a strictly lower-triangular causal attention table, every distinct key index $j_1 < j_2$ has strictly different visibility support (query $i = j_1$ sees $j_1$ but not $j_2$), so no non-trivial address merging admits a reverse channel.
- *Three-address scalar aliasing (`extremum_alias_at_every_step`):* when a 1D scalar attention readout has a strict middle extremum across three keys, intermediate queries cross the same output value twice, forcing non-injectivity unless the three key values are monotone and nonconstant.

## Prior Art & Exact Scope

- **Low-rank attention and partial completion:** S. Bhojanapalli et al. (ICML 2020); Z. Yang et al. (ICLR 2018); R. Grone, C. R. Johnson, E. M. Sá & H. Wolkowicz (*LAA* 58, 1984); H. J. Woerdeman (CWI Tract 68, 1989).
- **Transformer circuits, sufficiency, and exponential maps:** N. Elhage et al. (*Transformer Circuits Thread*, 2021); D. Blackwell (*Ann. Math. Stat.* 24(2), 1953); S. Müller et al. (*FoCM* 16, 2016); S. Karlin & W. J. Studden (*Tchebycheff Systems*, 1966).
- **Provenance:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Exact scope:** Every theorem holds over exact real arithmetic (`ℝ`) or an arbitrary field `𝕜` for finite query/key/head index sets and one exact attention layer or linear aggregate write; multi-layer nonlinear residual stacks and floating-point rounding outside the Part V $\ell_\infty$ perturbation boxes are outside scope.

## Research Context

Directly validated on `EleutherAI/pythia-70m` layer-0 head-0 across `4,096` and `4,160` three-token prompts using exact dyadic rational lifting modulo `65,537` (score determinant `53,147` uncentered and `48,828` centered; max full-model logit discrepancy `3.64e-12`, log-odds discrepancy `1.78e-15`). The theorems certified that this 64-coordinate head genuinely requires all `64` interaction dimensions even when arbitrary free key biases are permitted, with a certified minimum log-odds error floor of `3.74733e-6` for any rank-`≤ 63` compression, alongside exact reversible address-pooling and aggregate-write recovery criteria.

## Map to the Lean File

All declarations live in [AttentionLogOddsRankCausalWidthAndAddressPooling.lean](./AttentionLogOddsRankCausalWidthAndAddressPooling.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Log-odds rank, key-bias four-corner width & causal triangular completion | `rank_le_iff_factor`, `softmax_eq_iff_log_shift`, `attention_width_iff_log_odds_rank`, `attention_key_bias_width_iff_four_corner_rank`, `exact_width_all_dimensions`, `triangular_completion_iff`, `causal_attention_width_iff` |
| Projected fixed-feature width, tied PSD Gram width & offset fiber | `fixed_matrix_factor_iff`, `projected_attention_width_iff`, `gram_factor_iff_psd_rank`, `tied_attention_width_iff`, `minimal_gram_identifiability`, `full_gram_fiber` |
| Calibration cross gauge, extrapolation range & sparse nullspace test | `cross_iff_unique_gauge`, `cross_determines_table`, `determines_pivot_source_iff_contains_cross`, `indistinguishable_rank_one`, `observational_extrapolability_iff`, `specific_fiber_range`, `row_unique_of_saturated_log_odds_border`, `sparse_score_iff_nullspace` |
| Reversible/masked address pooling, causal rigidity & pre-norm compiler | `reversiblePool_iff_fourCorner`, `reversiblePool_iff_refines_signature`, `native_qk_pool_iff`, `deterministic_reverse_iff_proportional`, `masked_reverse_iff_support_and_fourCorner`, `full_causal_reverse_iff_injective`, `exists_compiled_head_iff_fourCorner`, `prenorm_basis_iff_compiled_head`, `two_row_write_error_floor` |
| Multi-head aggregate write identifiability, sign witness & scalar fibers | `fixed_value_aggregate_iff`, `positive_probabilities_iff_contrast_independent`, `minimum_observable_coordinates`, `uniform_bias_identifiability_iff_no_sign_witness`, `level_at_n_queries_forces_constant`, `every_maximal_fiber_realized`, `extremum_alias_at_every_step`, `identified_iff_monotone_nonconstant` |
| Preconditioned minor nonsingularity & $\ell_\infty$ inverse decoder gain | `det_ne_zero_of_preconditioned_budget`, `preconditioned_inverse_gain` |
