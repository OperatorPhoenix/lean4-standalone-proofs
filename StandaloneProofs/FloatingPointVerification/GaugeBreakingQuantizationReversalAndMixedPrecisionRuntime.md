# Gauge-Breaking Quantization Reversal, Mixed-Precision Certification, and Equivariant CEGAR Runtime

## Problem & Main Results

Exact real neural networks enjoy continuous shift and diagonal rescaling gauges that leave every decision margin invariant, yet finite-precision binade rounding (`bfloat16`, `INT4`) breaks those gauges and can silently erase margins or reverse argmax. This module formalizes exact finite-precision gauge breaking, nested dyadic bit-plane refinement, depth-adaptive mixed-precision and hybrid folded-bulk compression, runtime-observable three-tier certified dispatch, and $G$-equivariant CEGAR quotient refinement:

1. **Gauge-Breaking Finite-Precision Decision Stability.**
   - Constant real logit shifts preserve margins identically (`gauge_shift_preserves_margins`), and monotone scalar rounding can never strictly reverse a lead (`scalar_rounding_cannot_strictly_reverse`), preserving strict separation in the leader-midpoint gauge (`centered_gauge_preserves_strict_margin`).
   - Yet shifting into a coarser binade where $\mathrm{ulp} > m$ collapses strict real margins to $0$ (`gauge_shift_collapses_margin_at_ulp_gt_m`, `bfloat16_minus_100_margin_collapse_witness`). Even under a zero-shift gauge ($\mu^\top h = 0$), a 4-term left-to-right `bfloat16` inner product exhibits strict tie-free argmax reversal (`zero_shift_gauge_strict_argmax_reversal_witness`: `0 < 8` vs. ideal `6 > 5`). Leader-midpoint centering uniquely minimizes peak magnitude (`leader_midpoint_minimizes_max_abs`), whereas unweighted mean centering lets a single outlier erase the margin (`mean_centering_outlier_erases_margin_witness`).

2. **Internal Gauge Canonicalization, Nested Dyadic Bit-Planes, and Bilinear Splitting.**
   - LayerNorm gain absorption with column-mean centering and $\mathrm{GL}(d_k)$ diagonal $Q/K$ and $V/O$ equilibration preserve exact outputs (`layernorm_gain_absorbed_column_centered_exact`, `qk_vo_diagonal_gauge_exact_invariance`).
   - Nested dyadic bit-planes reconstruct fine weights additively (`dyadic_bitplane_reconstruct_eq`), contract Plane-2 error by $2^{b_2}$ (`dyadic_bitplane_coarse_error_bound`), and combine with center-subtracted bilinear splitting (`bilinear_center_subtracted_preserves_margin`) to guarantee exact two-plane escalation parity (`nested_two_plane_full_true_parity`).

3. **Mixed-Precision Quantization, Hybrid Bulk Folding, and Fact-Table Compression.**
   - Group-wise quantization contracts error relative to global scaling (`groupwise_quant_error_le_global`) with a strict `INT4` outlier witness (`groupwise_strictly_beats_global_outlier_witness`). Under Dunkl–Williams growing-norm damping (`dunkl_williams_damped_stack_lt_undamped`), early-fine / late-coarse mixed precision strictly beats reverse bit allocation (`mixed_precision_early_fine_beats_reverse`) and certifies $T$-step closed-loop autoregressive rollouts (`quantized_whole_model_rollout_exact`).
   - Splitting active specialist neurons from a folded linear bulk isolates exact nonlinear residuals (`active_slot_plus_folded_bulk_exact_error`), where pairwise directional guards strictly beat symmetric $L_\infty$ guards (`directional_strictly_beats_symmetric_guard_witness`). Low-rank plus sparse-exception tables preserve exact decisions (`low_rank_plus_sparse_exception_exact_decision`), signed tail cancellation beats unsigned $\ell_1$ bounds (`signed_cancellation_tail_beats_l1_witness`), and subspace-split LayerNorm gluing certifies full-vocabulary winners (`subspace_split_two_tier_full_vocab_strict_winner`).

4. **Runtime-Observable Three-Tier Dispatch, Self-Growing Covers, and $G$-Equivariant CEGAR.**
   - Checking a runtime-observable compressed margin against certified error budgets certifies the host argmax (`runtime_observable_comp_margin_certifies_host`), yielding three-tier fused dispatch with zero silent errors (`three_tier_fused_dispatch_zero_silent_error`), compression crossover (`fused_atlas_compression_crossover`), and compositional depth error recursion (`multilayer_depth_error_recursion`).
   - Quadratic curvature contracts chart radii (`multichart_quadratic_radius_contraction`), self-growing online covers spawn at most $\lvert U \rvert$ charts on a finite universe (`runSelfGrowingStream_spawns_le_universe_card`), and nonzero edit commutators force nonabelian quotients with a Hodge floor (`nonzero_commutator_forces_nonabelian_quotient_and_hodge_floor`). Under a symmetry group $G$, equivariant programs and dual invariants lift across orbits (`equivariant_program_replay_on_orbit`, `equivariant_dual_invariant_lifts_to_orbit`), while CEGAR splitting strictly eliminates leakage and stabilizes if and only if the quotient is a congruence (`cegar_refine_strictly_splits_leakage`, `cegar_stable_iff_congruence`).

## How the Proof Works

In floating-point arithmetic, shifting logits $z \mapsto z - 100$ pushes nearby scores (such as $0.25$ and $0$) into the $[-128, -64]$ `bfloat16` binade whose ULP is $0.5 > 0.25$, mapping both shifted values to the same grid point and annihilating the margin. In a 4-term left-to-right `bfloat16` inner product, non-associative intermediate rounding allows a large canceling pair $(+1024, -1024)$ to swallow a small signal term $6$ completely while leaving a competing candidate's unswallowed $5$ intact, strictly reversing argmax even though $\mu^\top h = 0$ leaves exact real dot products unchanged.

For runtime dispatch, checking the observable compressed gap $m_{\mathrm{comp}}$ between the top two logits against the certified worst-case perturbation budget $\Delta$,
$$m_{\mathrm{comp}} > 2\Delta \implies \operatorname{argmax}(z_{\mathrm{comp}}) = \operatorname{argmax}(z_{\mathrm{host}}),$$
guarantees that every rival logit stays strictly below the compressed winner's host logit; whenever the guard fails, escalation to Plane-2 or the exact host eliminates silent errors completely.

**Worked finite-precision reversal witnesses.**
- *Tie-free zero-shift argmax reversal (`zero_shift_gauge_strict_argmax_reversal_witness`):* under left-to-right `bfloat16` accumulation with zero real gauge shift ($\mu^\top h = 0$), the ideal winner has exact dot product $6 > 5$, yet intermediate binade absorption rounds its running sum to $0$ while the rival accumulates to $8$, producing a tie-free strict reversal $0 < 8$.
- *Mean-centering outlier erasure (`mean_centering_outlier_erases_margin_witness`):* shifting logits by the unweighted mean of a vocabulary containing one large negative outlier drags the top-two logits into a coarse binade where ULP exceeds their gap, whereas leader-midpoint centering (`leader_midpoint_minimizes_max_abs`) keeps both leaders in the finest binade around $0$.

## Prior Art & Exact Scope

- **Floating-point stability and quantization:** N. J. Higham (*Accuracy and Stability of Numerical Algorithms*, 2nd ed., SIAM, 2002); T. Dettmers et al. (NeurIPS 2022, `LLM.int8()`); J. Lin et al. (MLSys 2024, `AWQ`); C. F. Dunkl & K. S. Williams (*Amer. Math. Monthly* 71(1), 1964).
- **Abstraction refinement:** E. Clarke, O. Grumberg, S. Jha, Y. Lu & H. Veith (CAV 2000 / *J. ACM* 50(5), 2003).
- **Provenance:** `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge` + `Mechanization of Known Theorem`.
- **Exact scope:** `bf16BinadeRound` and `roundToGrid` model exact finite-range nearest-grid rounding without `NaN`, `±Inf`, subnormal underflow, or exception flags. Runtime certification and rollout theorems are conditional on caller-supplied error bounds and guard checks, and the self-growing chart spawn ceiling applies to a declared finite query universe `U`.

## Research Context

Directly motivated by real quantization anomalies in low-precision LLM inference (`bfloat16`, `INT4`/`W8`/`W4`) and whole-model compressed runtime certification. Proves concretely that a constant real-valued logit shift ($z \mapsto z - 100$) leaving exact real margins invariant collapses strict margins and reverses argmax in `bfloat16`, proves strict outlier separation for group-wise vs. global quantization, and establishes soundness for runtime-observable three-tier certified dispatch and $G$-equivariant CEGAR semiconjugacy refinement.

## Map to the Lean File

All declarations live in [GaugeBreakingQuantizationReversalAndMixedPrecisionRuntime.lean](./GaugeBreakingQuantizationReversalAndMixedPrecisionRuntime.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Real gauge invariance, bfloat16 collapse & tie-free argmax reversal | `gauge_shift_preserves_margins`, `scalar_rounding_cannot_strictly_reverse`, `gauge_shift_collapses_margin_at_ulp_gt_m`, `bfloat16_minus_100_margin_collapse_witness`, `zero_shift_gauge_strict_argmax_reversal_witness`, `leader_midpoint_minimizes_max_abs`, `mean_centering_outlier_erases_margin_witness` |
| Internal gauge absorption, nested dyadic bit-planes & bilinear split | `layernorm_gain_absorbed_column_centered_exact`, `qk_vo_diagonal_gauge_exact_invariance`, `dyadic_bitplane_reconstruct_eq`, `dyadic_bitplane_coarse_error_bound`, `bilinear_center_subtracted_preserves_margin`, `nested_two_plane_full_true_parity` |
| Group-wise INT4, early-fine mixed precision & hybrid bulk folding | `groupwise_strictly_beats_global_outlier_witness`, `mixed_precision_early_fine_beats_reverse`, `quantized_whole_model_rollout_exact`, `active_slot_plus_folded_bulk_exact_error`, `directional_strictly_beats_symmetric_guard_witness`, `dunkl_williams_damped_stack_lt_undamped` |
| Low-rank+sparse tables, subspace-split gluing & 3-tier certified dispatch | `low_rank_plus_sparse_exception_exact_decision`, `signed_cancellation_tail_beats_l1_witness`, `subspace_split_two_tier_full_vocab_strict_winner`, `runtime_observable_comp_margin_certifies_host`, `three_tier_fused_dispatch_zero_silent_error`, `multilayer_depth_error_recursion` |
| Self-growing covers, edit commutators, $G$-equivariance & CEGAR | `multichart_quadratic_radius_contraction`, `runSelfGrowingStream_spawns_le_universe_card`, `nonzero_commutator_forces_nonabelian_quotient_and_hodge_floor`, `equivariant_program_replay_on_orbit`, `equivariant_dual_invariant_lifts_to_orbit`, `cegar_refine_strictly_splits_leakage`, `cegar_stable_iff_congruence` |
