import Mathlib

/-!
# Gauge-Breaking Quantization Reversal, Mixed-Precision Certification & Equivariant CEGAR Runtime

A self-contained Lean 4 formalization unifying finite-precision gauge breaking, nested dyadic
bit-planes, depth-adaptive mixed-precision quantization, hybrid specialist-slot/folded-bulk
compression, runtime-observable three-tier certified dispatch, self-growing multi-chart rollout
closure, and `G`-equivariant CEGAR quotient refinement:

1. **Gauge-Breaking Finite-Precision Decision Stability (`Section 2`):**
   - Exact real translation-gauge invariance (`gauge_shift_preserves_margins`,
     `linear_gauge_shift_preserves_dot_margins`).
   - Monotone grid rounding cannot strictly reverse a scalar lead (`roundToGrid_monotone`,
     `scalar_rounding_cannot_strictly_reverse`), preserves strict separation in the leader-midpoint
     gauge (`centered_gauge_preserves_strict_margin`), yet collapses strict margins to `0` at
     `ulp > m` (`gauge_shift_collapses_margin_at_ulp_gt_m`,
     `bfloat16_minus_100_margin_collapse_witness`).
   - Concrete zero-shift gauge (`μᵀ h = 0`) 4-term `bfloat16` left-to-right inner-product witness
     exhibiting strict argmax reversal (`0 < 8` vs. ideal `6 > 5`) with zero rounding ties
     (`zero_shift_gauge_strict_argmax_reversal_witness`).
   - Leader-midpoint optimality (`leader_midpoint_minimizes_max_abs`) vs. unweighted mean-centering
     outlier margin erasure (`mean_centering_outlier_erases_margin_witness`).
2. **Full Internal Gauge Canonicalization, Nested Dyadic Bit-Planes & Bilinear Splitting (`Section 3`):**
   - LayerNorm gain absorption with column-mean centering
     (`layernorm_gain_absorbed_column_centered_exact`) and `GL(d_k)` diagonal `Q/K` and `V/O`
     equilibration invariance (`qk_vo_diagonal_gauge_exact_invariance`).
   - Nested dyadic bit-plane exact additive reconstruction (`dyadic_bitplane_reconstruct_eq`),
     `2^{b2}×` Plane-2 error contraction (`dyadic_bitplane_coarse_error_bound`), and additive
     inner-product refinement (`dyadic_bitplane_dot_additive_refinement`).
   - Center-subtracted bilinear splitting (`bilinear_center_subtracted_exact_identity`,
     `bilinear_center_subtracted_strict_gain`, `bilinear_center_subtracted_preserves_margin`) and
     two-plane internal escalation exact parity (`nested_two_plane_escalation_exact_parity`,
     `nested_two_plane_full_true_parity`).
3. **Whole-Model Mixed-Precision Quantization & Hybrid Bulk Folding (`Section 4`):**
   - Group-wise quantization range contraction (`groupwise_quant_error_le_global`) and strict
     `INT4` outlier separation witness (`groupwise_strictly_beats_global_outlier_witness`).
   - Depth-adaptive early-fine / late-coarse Dunkl–Williams advantage
     (`mixed_precision_advantage_eq`, `mixed_precision_early_fine_beats_reverse`), coupled
     body+unembed directional certification (`whole_model_block_and_unembed_margin_cert`), and
     `T`-step closed-loop autoregressive rollout exactness (`quantized_whole_model_rollout_exact`).
   - Active-slot plus folded-bulk nonlinear-residual decomposition
     (`active_slot_plus_folded_bulk_exact_error`, `active_slot_plus_folded_bulk_abs_bound`,
     `linear_neurons_fold_with_zero_error`), pairwise directional certification vs. symmetric `L∞`
     guards (`directional_pair_error_certifies_host`,
     `directional_strictly_beats_symmetric_guard_witness`), growing-norm Dunkl–Williams depth
     damping (`dunkl_williams_growing_norm_damps_step`,
     `dunkl_williams_damped_stack_lt_undamped`), and composite quantized hybrid layer bounds
     (`hybrid_quantized_slot_and_folded_bulk_error_decomp`,
     `hybrid_quantized_layer_preserves_decision`).
4. **Low-Rank + Sparse-Exception Fact Compression, Subspace-Split Gluing & Fused Runtime (`Section 5`):**
   - Lossless low-rank + sparse-exception compression (`low_rank_plus_sparse_exception_exact_decision`,
     `breached_fact_requires_nonzero_exception`), signed vs. unsigned `ℓ₁` active-neuron tail
     truncation (`active_neuron_signed_tail_truncation_preserves_argmax`,
     `active_neuron_l1_tail_truncation_preserves_argmax`,
     `signed_cancellation_tail_beats_l1_witness`), and multi-relation operator packing
     (`disjoint_subspace_relation_operators_pack_without_interference`,
     `bounded_leakage_relation_packing_preserves_argmax`).
   - Subspace-split normalized-read gluing (`subspace_split_ln_margin_identity`,
     `orthogonal_shift_preserves_ln_winner`, `subspace_split_two_tier_full_vocab_strict_winner`),
     first-order linearized MLP folding (`first_order_linearized_mlp_exact_decision`), static
     Layer-0 embedding folding (`context_free_mlp0_folds_into_static_embedding`), and disjoint
     spectral-community overlap bounds (`disjoint_spectral_communities_bound_motif_overlap`).
   - Runtime-observable compressed-margin certification
     (`runtime_observable_comp_margin_certifies_host`, `lipschitz_body_budget_certifies_argmax`),
     three-tier fused dispatch (`three_tier_fused_dispatch_zero_silent_error`,
     `runThreeTierCounts_exact_partition`), compression crossover and amortized hit-rate asymptote
     (`fused_atlas_compression_crossover`, `amortized_hit_rate_asymptote`), and compositional
     multi-layer Lipschitz error recursion (`multilayer_lipschitz_local_error_step`,
     `multilayer_depth_error_recursion`).
5. **Self-Growing Multi-Chart Atlases & `G`-Equivariant CEGAR Refinement (`Section 6`):**
   - Quadratic-curvature radius contraction (`multichart_quadratic_radius_contraction`,
     `multichart_cover_preserves_all_decisions`), self-growing online coverage and finite-universe
     spawn ceiling (`self_growing_atlas_step_sound_and_monotone`,
     `runSelfGrowingStream_spawns_eq_card_gain`,
     `runSelfGrowingStream_spawns_le_universe_card`), closed-loop multi-step rollout exactness
     (`compressed_multistep_rollout_exact_under_step_guards`), and non-commuting edit commutators
     (`nonzero_edit_commutator_rules_out_commuting_quotient`,
     `nonzero_commutator_forces_nonabelian_quotient_and_hodge_floor`).
   - `G`-equivariant program replay and dual-invariant orbit lifting
     (`equivariant_execProgram_commutes`, `equivariant_program_replay_on_orbit`,
     `equivariant_dual_invariant_lifts_to_orbit`), linear nullspace quotient
     (`linear_nullspace_exact_quotient`), approximate equivariance margin guard
     (`approx_equivariant_margin_preserves_argmax`), and automatic CEGAR/Moore quotient refinement
     (`cegar_refine_strictly_splits_leakage`, `cegar_stable_iff_congruence`,
     `cegar_preserves_finer_congruence`).

## Contents

1. **Section 1 — Self-Contained Preliminaries:**
   - Program execution, reachability invariants, and edit commutators (`TopoOp`, `execProgram`,
     `Preserves`, `ProgramReachable`, `invariant_blocks_program_reachability`, `editCommutator`).
2. **Section 2 — Gauge-Breaking Finite-Precision Decision Stability:**
   - `gaugeShift`, `linearGaugeShift`, `gauge_shift_preserves_margins`,
     `linear_gauge_shift_preserves_dot_margins`, `roundToGrid`, `roundToGrid_monotone`,
     `scalar_rounding_cannot_strictly_reverse`, `centered_gauge_preserves_strict_margin`,
     `gauge_shift_collapses_margin_at_ulp_gt_m`, `bfloat16_minus_100_margin_collapse_witness`,
     `bf16BinadeRound`, `bf16Dot4LTR`, `zero_shift_gauge_strict_argmax_reversal_witness`,
     `leader_midpoint_minimizes_max_abs`, `mean_centering_outlier_erases_margin_witness`.
3. **Section 3 — Internal Gauge Canonicalization, Nested Dyadic Bit-Planes & Bilinear Splitting:**
   - `layernorm_gain_absorbed_column_centered_exact`, `qk_vo_diagonal_gauge_exact_invariance`,
     `dyadicCoarse`, `dyadicPlane2Delta`, `dyadicFine`, `dyadic_bitplane_reconstruct_eq`,
     `dyadic_bitplane_coarse_error_bound`, `dyadic_bitplane_dot_additive_refinement`,
     `bilinear_center_subtracted_exact_identity`, `bilinear_center_subtracted_strict_gain`,
     `bilinear_center_subtracted_preserves_margin`, `nested_two_plane_escalation_exact_parity`,
     `nested_two_plane_full_true_parity`.
4. **Section 4 — Mixed-Precision Quantization & Hybrid Bulk Folding:**
   - `groupwise_quant_error_le_global`, `groupwise_strictly_beats_global_outlier_witness`,
     `mixed_precision_advantage_eq`, `mixed_precision_early_fine_beats_reverse`,
     `whole_model_block_and_unembed_margin_cert`, `quantized_whole_model_rollout_exact`,
     `active_slot_plus_folded_bulk_exact_error`, `active_slot_plus_folded_bulk_abs_bound`,
     `linear_neurons_fold_with_zero_error`, `directional_pair_error_certifies_host`,
     `directional_strictly_beats_symmetric_guard_witness`,
     `dunkl_williams_growing_norm_damps_step`, `dunkl_williams_damped_stack_lt_undamped`,
     `hybrid_quantized_slot_and_folded_bulk_error_decomp`,
     `hybrid_quantized_layer_preserves_decision`.
5. **Section 5 — Fact-Table Compression, Subspace-Split Gluing & Fused Three-Tier Runtime:**
   - `reconstructFactScore`, `low_rank_plus_sparse_exception_exact_decision`,
     `breached_fact_requires_nonzero_exception`,
     `active_neuron_signed_tail_truncation_preserves_argmax`,
     `active_neuron_l1_tail_truncation_preserves_argmax`,
     `signed_cancellation_tail_beats_l1_witness`,
     `disjoint_subspace_relation_operators_pack_without_interference`,
     `bounded_leakage_relation_packing_preserves_argmax`,
     `subspace_split_ln_margin_identity`, `orthogonal_shift_preserves_ln_winner`,
     `subspace_split_two_tier_full_vocab_strict_winner`,
     `first_order_linearized_mlp_exact_decision`,
     `context_free_mlp0_folds_into_static_embedding`,
     `disjoint_spectral_communities_bound_motif_overlap`,
     `runtime_observable_comp_margin_certifies_host`, `lipschitz_body_budget_certifies_argmax`,
     `three_tier_fused_dispatch_zero_silent_error`, `runThreeTierCounts`,
     `runThreeTierCounts_exact_partition`, `fused_atlas_compression_crossover`,
     `amortized_hit_rate_asymptote`, `multilayer_lipschitz_local_error_step`,
     `layerErrorBudget`, `multilayer_depth_error_recursion`.
6. **Section 6 — Self-Growing Multi-Chart Atlases & `G`-Equivariant CEGAR Refinement:**
   - `multichart_quadratic_radius_contraction`, `multichart_cover_preserves_all_decisions`,
     `self_growing_atlas_step_sound_and_monotone`, `runSelfGrowingStream`,
     `runSelfGrowingStream_spawns_eq_card_gain`, `runSelfGrowingStream_spawns_le_universe_card`,
     `compressed_multistep_rollout_exact_under_step_guards`,
     `nonzero_edit_commutator_rules_out_commuting_quotient`,
     `nonzero_commutator_forces_nonabelian_quotient_and_hodge_floor`,
     `equivariant_execProgram_commutes`, `equivariant_program_replay_on_orbit`,
     `equivariant_dual_invariant_lifts_to_orbit`, `linear_nullspace_exact_quotient`,
     `approx_equivariant_margin_preserves_argmax`, `cegarRefineStep`,
     `cegar_refine_strictly_splits_leakage`, `cegar_stable_iff_congruence`,
     `cegar_preserves_finer_congruence`.

## Prior Art & Attribution

- **Provenance Badge:** `Exact Sharpening / Boundary Counterexample` +
  `Conditional Reduction / Cross-Domain Bridge` + `Mechanization of Known Theorem`.
- **Verified Literature Citations:**
  - **Nicholas J. Higham**, *Accuracy and Stability of Numerical Algorithms*, 2nd ed., SIAM, 2002
    (catastrophic cancellation, floating-point binade ULP absorption, and finite-precision
    inner-product non-associativity).
  - **Tim Dettmers, Mike Lewis, Younes Belkada & Luke Zettlemoyer**, "LLM.int8(): 8-bit Matrix
    Multiplication for Transformers at Scale," *NeurIPS 2022*; **Ji Lin, Jiaming Tang, Haotian
    Tang, Shang Yang, Wei-Ming Chen, Wei-Chen Wang, Guangxuan Xiao, Xingyu Dang, Chuang Gan &
    Song Han**, "AWQ: Activation-Aware Weight Quantization for On-Device LLM Compression and
    Acceleration," *MLSys 2024* (group-wise quantization and outlier isolation).
  - **Charles F. Dunkl & Kenneth S. Williams**, "A simple norm inequality," *American Mathematical
    Monthly* 71(1):53–54, 1964 (angular normalization Lipschitz damping as residual scale grows).
  - **Edmund Clarke, Orna Grumberg, Somesh Jha, Yuan Lu & Helmut Veith**, "Counterexample-Guided
    Abstraction Refinement," *CAV 2000* / *Journal of the ACM* 50(5):752–794, 2003 (CEGAR
    quotient refinement and congruence stabilization).
- **Exact Contribution Beyond Literature:**
  - Exhibits an exact tie-free zero-shift gauge (`μᵀ h = 0`) `bfloat16` inner-product witness
    that strictly reverses argmax (`0 < 8` vs. ideal `6 > 5`) while proving single-step scalar
    rounding can collapse but never strictly reverse a lead, and proves leader-midpoint optimality
    vs. unweighted mean-centering outlier collapse.
  - Formalizes nested dyadic bit-plane refinement, center-subtracted bilinear splitting,
    depth-adaptive early-fine mixed precision, hybrid specialist-slot/folded-bulk error
    decompositions, runtime-observable three-tier certified dispatch, and `G`-equivariant CEGAR
    semiconjugacy refinement in one unified standalone Lean 4 development.

## Scope & Non-Claims

- `bf16BinadeRound` and `roundToGrid` model exact binade nearest-grid rounding on the finite
  ranges exercised by the concrete witnesses (no `NaN`, `±Inf`, subnormal underflow, or IEEE
  exception flags).
- All runtime certification, rollout exactness, and compression preservation theorems are
  **conditional** on caller-supplied error bounds (`d_body`, `d_head`, `delta`, `L_k`, `eps_k`)
  and margin guards clearing those bounds; they guarantee zero silent errors whenever the guard
  fires and rely on fallback escalation otherwise.
- `runSelfGrowingStream_spawns_le_universe_card` bounds chart spawns by `U.card` on a declared
  finite query universe `U`; continuous open-domain query streams require explicit ball-cover
  compactness arguments outside this combinatorial bound.
-/

set_option autoImplicit false

namespace StandaloneProofs.FloatingPointVerification.GaugeBreakingQuantizationReversalAndMixedPrecisionRuntime

open scoped BigOperators
open Finset

/-! ## Section 1: Self-Contained Preliminaries -/

section Preliminaries

/-- Primitive state-space endomorphism. -/
abbrev TopoOp (X : Type*) := X → X

/-- Execute a finite program indexed into a list of primitive operations. -/
def execProgram {X : Type*} (ops : List (TopoOp X)) (prog : List (Fin ops.length)) (x₀ : X) : X :=
  prog.foldl (fun s idx => (ops[idx]) s) x₀

/-- Forward invariance of a predicate `I` under an operation `f`. -/
def Preserves {X : Type*} (I : X → Prop) (f : TopoOp X) : Prop :=
  ∀ x, I x → I (f x)

/-- Reachability from `x₀` to `x_t` using a finite sequence of operations in `ops`. -/
def ProgramReachable {X : Type*} (ops : Set (TopoOp X)) (x₀ x_t : X) : Prop :=
  Relation.ReflTransGen (fun a b => ∃ f ∈ ops, b = f a) x₀ x_t

/-- Any forward-invariant predicate preserved by all `f ∈ ops` is preserved along every reachable
trajectory. -/
theorem invariant_blocks_program_reachability {X : Type*} (ops : Set (TopoOp X))
    (I : X → Prop) (hinv : ∀ f ∈ ops, Preserves I f) {x₀ x_t : X}
    (hreach : ProgramReachable ops x₀ x_t) (h0 : I x₀) : I x_t := by
  induction hreach with
  | refl => exact h0
  | tail _ hstep ih =>
    rcases hstep with ⟨f, hf, rfl⟩
    exact hinv f hf _ ih

/-- Turn-order edit commutator `P (Eb (Ea s)) - P (Ea (Eb s))`. -/
def editCommutator {X : Type*} (P : X → ℝ) (Ea Eb : X → X) (s : X) : ℝ :=
  P (Eb (Ea s)) - P (Ea (Eb s))

end Preliminaries

/-! ## Section 2: Gauge-Breaking Finite-Precision Decision Stability -/

section GaugeBreakingFinitePrecision

/-- Scalar translation-gauge shift `z ↦ z + c · 1`. -/
def gaugeShift {V : Type*} (z : V → ℝ) (c : ℝ) : V → ℝ :=
  fun i => z i + c

/-- Row-constant linear-head gauge shift `W ↦ W + 1 · μᵀ`. -/
def linearGaugeShift {V d : Type*} (W : V → d → ℝ) (μ : d → ℝ) : V → d → ℝ :=
  fun i r => W i r + μ r

/-- Adding any constant `c ∈ ℝ` to every score preserves all pairwise score differences and strict
orderings identically. -/
theorem gauge_shift_preserves_margins {V : Type*} (z : V → ℝ) (c : ℝ) (i j : V) :
    (gaugeShift z c i - gaugeShift z c j = z i - z j) ∧
    (gaugeShift z c j < gaugeShift z c i ↔ z j < z i) := by
  unfold gaugeShift
  constructor
  · ring
  · constructor <;> intro h <;> linarith

/-- Adding a common vector `μ` to every row of `W` shifts every dot product by `∑ r, μ r * h r`,
leaving all exact pairwise margins invariant. -/
theorem linear_gauge_shift_preserves_dot_margins {V d : Type*} [Fintype d]
    (W : V → d → ℝ) (μ h : d → ℝ) (i j : V) :
    ((∑ r : d, linearGaugeShift W μ i r * h r) =
      (∑ r : d, W i r * h r) + ∑ r : d, μ r * h r) ∧
    ((∑ r : d, linearGaugeShift W μ i r * h r) - (∑ r : d, linearGaugeShift W μ j r * h r) =
      (∑ r : d, W i r * h r) - (∑ r : d, W j r * h r)) := by
  have hrow : ∀ k : V,
      (∑ r : d, linearGaugeShift W μ k r * h r) =
      (∑ r : d, W k r * h r) + ∑ r : d, μ r * h r := by
    intro k
    unfold linearGaugeShift
    simp only [add_mul, Finset.sum_add_distrib]
  refine ⟨hrow i, ?_⟩
  rw [hrow i, hrow j]
  ring

/-- Round `x` to the nearest integer multiple of grid spacing `step > 0`. -/
noncomputable def roundToGrid (step x : ℝ) : ℝ :=
  (⌊x / step + 1 / 2⌋ : ℝ) * step

theorem roundToGrid_monotone {step x y : ℝ} (hstep : 0 < step) (hxy : x ≤ y) :
    roundToGrid step x ≤ roundToGrid step y := by
  unfold roundToGrid
  have hdiv : x / step + 1 / 2 ≤ y / step + 1 / 2 := by
    have := div_le_div_of_nonneg_right hxy hstep.le
    linarith
  have hfl : (⌊x / step + 1 / 2⌋ : ℝ) ≤ (⌊y / step + 1 / 2⌋ : ℝ) := by
    exact_mod_cast Int.floor_mono hdiv
  exact mul_le_mul_of_nonneg_right hfl hstep.le

/-- Single-step scalar rounding can collapse a strict lead to a tie, never strictly reverse it. -/
theorem scalar_rounding_cannot_strictly_reverse {step z₁ z₂ c : ℝ}
    (hstep : 0 < step) (hlead : z₂ < z₁) :
    ¬ (roundToGrid step (z₁ + c) < roundToGrid step (z₂ + c)) :=
  not_lt.mpr (roundToGrid_monotone hstep (by linarith))

/-- In the leader-midpoint gauge `c₀ = -(z₁ + z₂) / 2`, any grid spacing `step < z₁ - z₂`
preserves strict separation. -/
theorem centered_gauge_preserves_strict_margin {step z₁ z₂ : ℝ}
    (hstep : 0 < step) (hfine : step < z₁ - z₂) :
    let c₀ : ℝ := -(z₁ + z₂) / 2
    roundToGrid step (z₂ + c₀) < roundToGrid step (z₁ + c₀) := by
  intro c₀
  unfold roundToGrid
  have h1 : (z₁ + c₀) / step + 1 / 2 = (z₁ - z₂) / (2 * step) + 1 / 2 := by
    dsimp only [c₀]; field_simp; ring
  have h2 : (z₂ + c₀) / step + 1 / 2 = -((z₁ - z₂) / (2 * step)) + 1 / 2 := by
    dsimp only [c₀]; field_simp; ring
  have hhalf : 1 / 2 < (z₁ - z₂) / (2 * step) := by
    rw [div_lt_div_iff₀ (by norm_num : (0 : ℝ) < 2) (by linarith)]
    linarith
  have hhi : (1 : ℝ) < (z₁ + c₀) / step + 1 / 2 := by rw [h1]; linarith
  have hlo : (z₂ + c₀) / step + 1 / 2 < (0 : ℝ) := by rw [h2]; linarith
  have hk1 : (1 : ℤ) ≤ ⌊(z₁ + c₀) / step + 1 / 2⌋ := Int.le_floor.mpr (by exact_mod_cast hhi.le)
  have hk2 : ⌊(z₂ + c₀) / step + 1 / 2⌋ < (0 : ℤ) := Int.floor_lt.mpr (by exact_mod_cast hlo)
  have hlt_int : (⌊(z₂ + c₀) / step + 1 / 2⌋ : ℝ) < (⌊(z₁ + c₀) / step + 1 / 2⌋ : ℝ) := by
    exact_mod_cast (lt_of_lt_of_le hk2 (by omega : (0 : ℤ) ≤ ⌊(z₁ + c₀) / step + 1 / 2⌋))
  exact mul_lt_mul_of_pos_right hlt_int hstep

/-- Whenever `z₁ - z₂ < step`, shifting into the Voronoi cell of `y = k * step` collapses both
scores to `y` (`0` margin). -/
theorem gauge_shift_collapses_margin_at_ulp_gt_m {step z₁ z₂ : ℝ} (k : ℤ)
    (hstep : 0 < step) (hm : 0 < z₁ - z₂) (hulp : z₁ - z₂ < step) :
    let y : ℝ := (k : ℝ) * step
    let c : ℝ := y - (z₁ + z₂) / 2
    roundToGrid step (z₁ + c) = y ∧
    roundToGrid step (z₂ + c) = y ∧
    roundToGrid step (z₁ + c) - roundToGrid step (z₂ + c) = 0 := by
  intro y c
  have hhalf : (z₁ - z₂) / (2 * step) < 1 / 2 := by
    rw [div_lt_div_iff₀ (by linarith) (by norm_num : (0 : ℝ) < 2)]
    linarith
  have hpos : 0 < (z₁ - z₂) / (2 * step) := div_pos hm (by linarith)
  have harg1 : (z₁ + c) / step + 1 / 2 = (k : ℝ) + ((z₁ - z₂) / (2 * step) + 1 / 2) := by
    dsimp only [c, y]; field_simp; ring
  have harg2 : (z₂ + c) / step + 1 / 2 = (k : ℝ) + (1 / 2 - (z₁ - z₂) / (2 * step)) := by
    dsimp only [c, y]; field_simp; ring
  have hfl1 : ⌊(z₁ + c) / step + 1 / 2⌋ = k := by
    rw [harg1, Int.floor_eq_iff]; constructor <;> linarith
  have hfl2 : ⌊(z₂ + c) / step + 1 / 2⌋ = k := by
    rw [harg2, Int.floor_eq_iff]; constructor <;> linarith
  have hr1 : roundToGrid step (z₁ + c) = y := by unfold roundToGrid; rw [hfl1]
  have hr2 : roundToGrid step (z₂ + c) = y := by unfold roundToGrid; rw [hfl2]
  exact ⟨hr1, hr2, by rw [hr1, hr2, sub_self]⟩

/-- Concrete `bfloat16` (`c = -100`, `ulp = 1/2`) margin collapse witness at `z = (0.15, -0.15)`. -/
theorem bfloat16_minus_100_margin_collapse_witness :
    let z₁ : ℝ := 3 / 20
    let z₂ : ℝ := -3 / 20
    roundToGrid (1 / 1024) z₂ < roundToGrid (1 / 1024) z₁ ∧
    roundToGrid (1 / 2) (z₁ - 100) = -100 ∧
    roundToGrid (1 / 2) (z₂ - 100) = -100 := by
  intro z₁ z₂
  have hcen : roundToGrid (1 / 1024) z₂ < roundToGrid (1 / 1024) z₁ := by
    have h := centered_gauge_preserves_strict_margin (step := 1 / 1024) (z₁ := z₁) (z₂ := z₂)
      (by norm_num) (by dsimp only [z₁, z₂]; norm_num)
    have hz : -(z₁ + z₂) / 2 = 0 := by dsimp only [z₁, z₂]; ring
    dsimp only at h
    rw [hz, add_zero, add_zero] at h
    exact h
  have hcol := gauge_shift_collapses_margin_at_ulp_gt_m (step := 1 / 2) (z₁ := z₁) (z₂ := z₂) (-200)
    (by norm_num) (by dsimp only [z₁, z₂]; norm_num) (by dsimp only [z₁, z₂]; norm_num)
  have hy : ((-200 : ℤ) : ℝ) * (1 / 2 : ℝ) = -100 := by norm_num
  have hc : (-100 : ℝ) - (z₁ + z₂) / 2 = -100 := by dsimp only [z₁, z₂]; ring
  dsimp only at hcol
  rw [hy, hc] at hcol
  refine ⟨hcen, ?_, ?_⟩
  · simpa [sub_eq_add_neg] using hcol.1
  · simpa [sub_eq_add_neg] using hcol.2.1

/-- Binade grid rounding matching IEEE-754 `bfloat16` (`ulp = 8` on `[1024, 2048)`). -/
noncomputable def bf16BinadeRound (x : ℝ) : ℝ :=
  if 1024 ≤ x then roundToGrid 8 x else x

/-- Left-to-right `bfloat16` binade accumulation of a 4-term inner product. -/
noncomputable def bf16Dot4LTR (w h : Fin 4 → ℝ) : ℝ :=
  bf16BinadeRound
    (bf16BinadeRound
      (bf16BinadeRound (bf16BinadeRound (w 0 * h 0) + w 1 * h 1) + w 2 * h 2) + w 3 * h 3)

/-- Zero-shift gauge (`μᵀ h = 0`) strict argmax reversal witness: ideal logits are unchanged
(`6 > 5`), yet left-to-right `bfloat16` accumulation produces `0 < 8` with zero rounding ties. -/
theorem zero_shift_gauge_strict_argmax_reversal_witness :
    let h : Fin 4 → ℝ := ![1, 1, 1, 1]
    let w₁ : Fin 4 → ℝ := ![0, 3, 3, 0]
    let w₂ : Fin 4 → ℝ := ![0, 0, 5, 0]
    let μ : Fin 4 → ℝ := ![1024, 0, 0, -1024]
    let w₁' : Fin 4 → ℝ := fun r => w₁ r + μ r
    let w₂' : Fin 4 → ℝ := fun r => w₂ r + μ r
    (∑ r : Fin 4, μ r * h r = 0) ∧
    (∑ r : Fin 4, w₁' r * h r = 6) ∧
    (∑ r : Fin 4, w₂' r * h r = 5) ∧
    (bf16Dot4LTR w₁' h = 0) ∧
    (bf16Dot4LTR w₂' h = 8) ∧
    (bf16Dot4LTR w₁' h < bf16Dot4LTR w₂' h) := by
  intro h w₁ w₂ μ w₁' w₂'
  have hmu : ∑ r : Fin 4, μ r * h r = 0 := by
    simp [Fin.sum_univ_four, μ, h]
  have hex1 : ∑ r : Fin 4, w₁' r * h r = 6 := by
    simp [Fin.sum_univ_four, w₁', w₁, μ, h]; norm_num
  have hex2 : ∑ r : Fin 4, w₂' r * h r = 5 := by
    simp [Fin.sum_univ_four, w₂', w₂, μ, h]
  have hr1024 : roundToGrid 8 1024 = 1024 := by
    unfold roundToGrid
    have hf : ⌊(1024 : ℝ) / 8 + 1 / 2⌋ = 128 := by rw [Int.floor_eq_iff]; norm_num
    rw [hf]; norm_num
  have hr1027 : roundToGrid 8 1027 = 1024 := by
    unfold roundToGrid
    have hf : ⌊(1027 : ℝ) / 8 + 1 / 2⌋ = 128 := by rw [Int.floor_eq_iff]; norm_num
    rw [hf]; norm_num
  have hr1029 : roundToGrid 8 1029 = 1032 := by
    unfold roundToGrid
    have hf : ⌊(1029 : ℝ) / 8 + 1 / 2⌋ = 129 := by rw [Int.floor_eq_iff]; norm_num
    rw [hf]; norm_num
  have hd1 : bf16Dot4LTR w₁' h = 0 := by
    unfold bf16Dot4LTR bf16BinadeRound
    have he0 : w₁' 0 * h 0 = 1024 := by simp [w₁', w₁, μ, h]
    have he1 : w₁' 1 * h 1 = 3 := by simp [w₁', w₁, μ, h]
    have he2 : w₁' 2 * h 2 = 3 := by simp [w₁', w₁, μ, h]
    have he3 : w₁' 3 * h 3 = -1024 := by simp [w₁', w₁, μ, h]
    rw [he0, he1, he2, he3]
    rw [if_pos (by norm_num : (1024 : ℝ) ≤ 1024), hr1024]
    have hs1 : (1024 : ℝ) + 3 = 1027 := by norm_num
    rw [hs1, if_pos (by norm_num : (1024 : ℝ) ≤ 1027), hr1027]
    rw [hs1, if_pos (by norm_num : (1024 : ℝ) ≤ 1027), hr1027]
    have hs3 : (1024 : ℝ) + -1024 = 0 := by norm_num
    rw [hs3, if_neg (by norm_num : ¬ (1024 : ℝ) ≤ 0)]
  have hd2 : bf16Dot4LTR w₂' h = 8 := by
    unfold bf16Dot4LTR bf16BinadeRound
    have he0 : w₂' 0 * h 0 = 1024 := by simp [w₂', w₂, μ, h]
    have he1 : w₂' 1 * h 1 = 0 := by simp [w₂', w₂, μ, h]
    have he2 : w₂' 2 * h 2 = 5 := by simp [w₂', w₂, μ, h]
    have he3 : w₂' 3 * h 3 = -1024 := by simp [w₂', w₂, μ, h]
    rw [he0, he1, he2, he3]
    rw [if_pos (by norm_num : (1024 : ℝ) ≤ 1024), hr1024]
    have hs1 : (1024 : ℝ) + 0 = 1024 := by norm_num
    rw [hs1, if_pos (by norm_num : (1024 : ℝ) ≤ 1024), hr1024]
    have hs2 : (1024 : ℝ) + 5 = 1029 := by norm_num
    rw [hs2, if_pos (by norm_num : (1024 : ℝ) ≤ 1029), hr1029]
    have hs3 : (1032 : ℝ) + -1024 = 8 := by norm_num
    rw [hs3, if_neg (by norm_num : ¬ (1024 : ℝ) ≤ 8)]
  exact ⟨hmu, hex1, hex2, hd1, hd2, by rw [hd1, hd2]; norm_num⟩

/-- Over all gauge shifts `c ∈ ℝ`, the leader midpoint `-(z₁ + z₂) / 2` achieves the global
minimum `|z₁ - z₂| / 2` of `max |z₁ + c| |z₂ + c|`. -/
theorem leader_midpoint_minimizes_max_abs (z₁ z₂ c : ℝ) :
    |z₁ - z₂| / 2 ≤ max |z₁ + c| |z₂ + c| ∧
    max |z₁ + (-(z₁ + z₂) / 2)| |z₂ + (-(z₁ + z₂) / 2)| = |z₁ - z₂| / 2 := by
  constructor
  · have htri : |z₁ - z₂| ≤ |z₁ + c| + |z₂ + c| := by
      have hsub : z₁ - z₂ = (z₁ + c) - (z₂ + c) := by ring
      rw [hsub]
      exact abs_sub (z₁ + c) (z₂ + c)
    have h1 : |z₁ + c| ≤ max |z₁ + c| |z₂ + c| := le_max_left _ _
    have h2 : |z₂ + c| ≤ max |z₁ + c| |z₂ + c| := le_max_right _ _
    linarith
  · have ha : z₁ + -(z₁ + z₂) / 2 = (z₁ - z₂) / 2 := by ring
    have hb : z₂ + -(z₁ + z₂) / 2 = -((z₁ - z₂) / 2) := by ring
    rw [ha, hb, abs_neg, max_self, abs_div, abs_of_pos (by norm_num : (0 : ℝ) < 2)]

/-- Unweighted mean-centering outlier counterexample: subtracting the mean `-100` shifts both
leaders `±1/8` to `100 ± 1/8` where `ulp = 1/2` erases the margin to `0`. -/
theorem mean_centering_outlier_erases_margin_witness :
    let w : Fin 3 → ℝ := ![1 / 8, -1 / 8, -300]
    let μ : ℝ := (∑ i : Fin 3, w i) / 3
    μ = -100 ∧
    roundToGrid (1 / 1024) (w 0) - roundToGrid (1 / 1024) (w 1) = 1 / 4 ∧
    roundToGrid (1 / 2) (w 0 - μ) = 100 ∧
    roundToGrid (1 / 2) (w 1 - μ) = 100 ∧
    roundToGrid (1 / 2) (w 0 - μ) - roundToGrid (1 / 2) (w 1 - μ) = 0 := by
  intro w μ
  have hmu : μ = -100 := by
    dsimp only [μ, w]; simp [Fin.sum_univ_three]; norm_num
  have hw0 : w 0 = 1 / 8 := rfl
  have hw1 : w 1 = -1 / 8 := rfl
  have ho0 : roundToGrid (1 / 1024) (w 0) = 1 / 8 := by
    unfold roundToGrid; rw [hw0]
    have hf : ⌊(1 / 8 : ℝ) / (1 / 1024) + 1 / 2⌋ = 128 := by rw [Int.floor_eq_iff]; norm_num
    rw [hf]; norm_num
  have ho1 : roundToGrid (1 / 1024) (w 1) = -1 / 8 := by
    unfold roundToGrid; rw [hw1]
    have hf : ⌊(-1 / 8 : ℝ) / (1 / 1024) + 1 / 2⌋ = -128 := by rw [Int.floor_eq_iff]; norm_num
    rw [hf]; norm_num
  have hc0 : roundToGrid (1 / 2) (w 0 - μ) = 100 := by
    unfold roundToGrid; rw [hw0, hmu]
    have hf : ⌊((1 / 8 : ℝ) - -100) / (1 / 2) + 1 / 2⌋ = 200 := by rw [Int.floor_eq_iff]; norm_num
    rw [hf]; norm_num
  have hc1 : roundToGrid (1 / 2) (w 1 - μ) = 100 := by
    unfold roundToGrid; rw [hw1, hmu]
    have hf : ⌊((-1 / 8 : ℝ) - -100) / (1 / 2) + 1 / 2⌋ = 200 := by rw [Int.floor_eq_iff]; norm_num
    rw [hf]; norm_num
  exact ⟨hmu, by rw [ho0, ho1]; norm_num, hc0, hc1, by rw [hc0, hc1, sub_self]⟩

end GaugeBreakingFinitePrecision

/-! ## Section 3: Internal Gauge Canonicalization, Nested Dyadic Bit-Planes & Bilinear Splitting -/

section NestedBitPlanesAndBilinearSplitting

/-- Absorbing LayerNorm gain `γ` and subtracting any column-constant mean `μ` leaves the exact
dot product invariant on mean-centered inputs (`∑ xc_i = 0`). -/
theorem layernorm_gain_absorbed_column_centered_exact
    {d : ℕ} (xc gamma w : Fin d → ℝ) (mu : ℝ)
    (hxc : ∑ i : Fin d, xc i = 0) :
    ∑ i : Fin d, xc i * (gamma i * w i - mu) = ∑ i : Fin d, (gamma i * xc i) * w i := by
  have h1 :
      ∑ i : Fin d, xc i * (gamma i * w i - mu) =
        (∑ i : Fin d, (gamma i * xc i) * w i) - (∑ i : Fin d, xc i * mu) := by
    rw [← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    ring
  rw [h1, ← Finset.sum_mul, hxc, zero_mul, sub_zero]

/-- `GL(d_k)` diagonal `Q/K` and `V/O` equilibration invariance. -/
theorem qk_vo_diagonal_gauge_exact_invariance
    {d : ℕ} (q k s : Fin d → ℝ) (hs : ∀ i : Fin d, s i ≠ 0) :
    ∑ i : Fin d, (s i * q i) * ((s i)⁻¹ * k i) = ∑ i : Fin d, q i * k i := by
  refine Finset.sum_congr rfl fun i _ => ?_
  calc (s i * q i) * ((s i)⁻¹ * k i)
      = (s i * (s i)⁻¹) * (q i * k i) := by ring
    _ = 1 * (q i * k i) := by rw [mul_inv_cancel₀ (hs i)]
    _ = q i * k i := one_mul _

/-- Unbiased Plane-1 coarse midpoint sharing `(lo, qsc)` with `b2` LSB bits. -/
noncomputable def dyadicCoarse (lo qsc : ℝ) (Q_hi b2 : ℕ) : ℝ :=
  lo + qsc * ((2 ^ b2 * Q_hi : ℕ) : ℝ) + qsc * (((2 ^ b2 : ℕ) : ℝ) - 1) / 2

/-- Plane-2 zero-centered additive refinement delta. -/
noncomputable def dyadicPlane2Delta (qsc : ℝ) (Q_lo b2 : ℕ) : ℝ :=
  qsc * ((Q_lo : ℝ) - (((2 ^ b2 : ℕ) : ℝ) - 1) / 2)

/-- Combined fine `(b1 + b2)`-bit dequantized weight on one shared `(lo, qsc)` header. -/
noncomputable def dyadicFine (lo qsc : ℝ) (Q_hi Q_lo b2 : ℕ) : ℝ :=
  lo + qsc * ((2 ^ b2 * Q_hi + Q_lo : ℕ) : ℝ)

theorem dyadic_bitplane_reconstruct_eq
    (lo qsc : ℝ) (Q_hi Q_lo b2 : ℕ) :
    dyadicCoarse lo qsc Q_hi b2 + dyadicPlane2Delta qsc Q_lo b2 =
      dyadicFine lo qsc Q_hi Q_lo b2 := by
  unfold dyadicCoarse dyadicPlane2Delta dyadicFine
  push_cast
  ring

theorem dyadic_bitplane_coarse_error_bound
    (w lo qsc : ℝ) (Q_hi Q_lo b2 : ℕ)
    (hqsc : 0 ≤ qsc)
    (hlo_lt : Q_lo < 2 ^ b2)
    (hfine : |w - dyadicFine lo qsc Q_hi Q_lo b2| ≤ qsc / 2) :
    |w - dyadicCoarse lo qsc Q_hi b2| ≤ (((2 ^ b2 : ℕ) : ℝ) / 2) * qsc := by
  have hQ_le_nat : Q_lo + 1 ≤ 2 ^ b2 := hlo_lt
  have hQ_le : (Q_lo : ℝ) ≤ ((2 ^ b2 : ℕ) : ℝ) - 1 := by
    have hcast : ((Q_lo + 1 : ℕ) : ℝ) ≤ ((2 ^ b2 : ℕ) : ℝ) := by exact_mod_cast hQ_le_nat
    rw [Nat.cast_add, Nat.cast_one] at hcast
    linarith
  have hQ_nn : (0 : ℝ) ≤ (Q_lo : ℝ) := Nat.cast_nonneg Q_lo
  have hdiff_abs : |(Q_lo : ℝ) - (((2 ^ b2 : ℕ) : ℝ) - 1) / 2| ≤ (((2 ^ b2 : ℕ) : ℝ) - 1) / 2 := by
    rw [abs_le]
    constructor <;> linarith
  have hdelta_abs : |dyadicPlane2Delta qsc Q_lo b2| ≤ qsc * ((((2 ^ b2 : ℕ) : ℝ) - 1) / 2) := by
    unfold dyadicPlane2Delta
    rw [abs_mul, abs_of_nonneg hqsc]
    exact mul_le_mul_of_nonneg_left hdiff_abs hqsc
  have hsplit :
      w - dyadicCoarse lo qsc Q_hi b2 =
        (w - dyadicFine lo qsc Q_hi Q_lo b2) + dyadicPlane2Delta qsc Q_lo b2 := by
    rw [← dyadic_bitplane_reconstruct_eq lo qsc Q_hi Q_lo b2]
    ring
  rw [hsplit]
  have htri := abs_add_le (w - dyadicFine lo qsc Q_hi Q_lo b2) (dyadicPlane2Delta qsc Q_lo b2)
  linarith

theorem dyadic_bitplane_dot_additive_refinement
    {d : ℕ} (x : Fin d → ℝ) (lo qsc : Fin d → ℝ) (Q_hi Q_lo : Fin d → ℕ) (b2 : ℕ) :
    (∑ i : Fin d, x i * dyadicFine (lo i) (qsc i) (Q_hi i) (Q_lo i) b2) =
      (∑ i : Fin d, x i * dyadicCoarse (lo i) (qsc i) (Q_hi i) b2) +
      (∑ i : Fin d, x i * dyadicPlane2Delta (qsc i) (Q_lo i) b2) := by
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [← mul_add, dyadic_bitplane_reconstruct_eq]

theorem bilinear_center_subtracted_exact_identity
    {d : ℕ} (x c w_q dw : Fin d → ℝ) :
    (∑ i : Fin d, x i * (w_q i + dw i)) =
      (∑ i : Fin d, x i * w_q i) + (∑ i : Fin d, c i * dw i) +
      (∑ i : Fin d, (x i - c i) * dw i) := by
  rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  ring

theorem bilinear_center_subtracted_strict_gain
    {d : ℕ} (x c w_q dw : Fin d → ℝ) (r norm_c norm_dw : ℝ)
    (hvar : |∑ i : Fin d, (x i - c i) * dw i| ≤ r * norm_dw)
    (hdw_pos : 0 < norm_dw) (hr_lt : r < norm_c) :
    |(∑ i : Fin d, x i * (w_q i + dw i)) -
      ((∑ i : Fin d, x i * w_q i) + (∑ i : Fin d, c i * dw i))| <
      norm_c * norm_dw := by
  have hsub :
      (∑ i : Fin d, x i * (w_q i + dw i)) -
        ((∑ i : Fin d, x i * w_q i) + (∑ i : Fin d, c i * dw i)) =
        ∑ i : Fin d, (x i - c i) * dw i := by
    rw [bilinear_center_subtracted_exact_identity]
    ring
  rw [hsub]
  have hlt : r * norm_dw < norm_c * norm_dw := mul_lt_mul_of_pos_right hr_lt hdw_pos
  linarith

theorem bilinear_center_subtracted_preserves_margin
    {d : ℕ} (x c w_qw w_qu dw_w dw_u : Fin d → ℝ) (r rho_w rho_u : ℝ)
    (hvar_w : |∑ i : Fin d, (x i - c i) * dw_w i| ≤ r * rho_w)
    (hvar_u : |∑ i : Fin d, (x i - c i) * dw_u i| ≤ r * rho_u)
    (hmargin :
      r * (rho_w + rho_u) <
        ((∑ i : Fin d, x i * w_qw i) + (∑ i : Fin d, c i * dw_w i)) -
        ((∑ i : Fin d, x i * w_qu i) + (∑ i : Fin d, c i * dw_u i))) :
    (∑ i : Fin d, x i * (w_qu i + dw_u i)) < (∑ i : Fin d, x i * (w_qw i + dw_w i)) := by
  rw [bilinear_center_subtracted_exact_identity x c w_qu dw_u,
      bilinear_center_subtracted_exact_identity x c w_qw dw_w]
  have hw := (abs_le.mp hvar_w).1
  have hu := (abs_le.mp hvar_u).2
  linarith

theorem nested_two_plane_escalation_exact_parity
    {E Y : Type*}
    (s_fine : Y → E → ℝ) (win_coarse : E → Y)
    (cert_p1 : E → Prop) [DecidablePred cert_p1]
    (D_fine : E → Y)
    (hcert_sound : ∀ x, cert_p1 x → ∀ y, y ≠ win_coarse x → s_fine y x < s_fine (win_coarse x) x)
    (hD_fine : ∀ x w, (∀ y, y ≠ w → s_fine y x < s_fine w x) → D_fine x = w)
    (x : E) :
    (if cert_p1 x then win_coarse x else D_fine x) = D_fine x := by
  by_cases hc : cert_p1 x
  · simp only [hc, ↓reduceIte]
    exact (hD_fine x (win_coarse x) (hcert_sound x hc)).symm
  · simp only [hc, ↓reduceIte]

theorem nested_two_plane_full_true_parity
    {E Y : Type*}
    (s_true s_fine : Y → E → ℝ) (win_coarse win_true : E → Y)
    (cert_p1 : E → Prop) [DecidablePred cert_p1]
    (D_fine : E → Y) (m_true eps_fine : E → ℝ)
    (hcert_sound : ∀ x, cert_p1 x → ∀ y, y ≠ win_coarse x → s_fine y x < s_fine (win_coarse x) x)
    (hD_fine : ∀ x w, (∀ y, y ≠ w → s_fine y x < s_fine w x) → D_fine x = w)
    (x : E)
    (hm_true : ∀ y, y ≠ win_true x → m_true x ≤ s_true (win_true x) x - s_true y x)
    (herr_fine : ∀ y, |s_fine y x - s_true y x| ≤ eps_fine x)
    (hclear : 2 * eps_fine x < m_true x) :
    (if cert_p1 x then win_coarse x else D_fine x) = win_true x := by
  rw [nested_two_plane_escalation_exact_parity s_fine win_coarse cert_p1 D_fine hcert_sound hD_fine x]
  refine hD_fine x (win_true x) fun y hy => ?_
  have h1 := hm_true y hy
  have hw := (abs_le.mp (herr_fine (win_true x))).1
  have hy2 := (abs_le.mp (herr_fine y)).2
  linarith

end NestedBitPlanesAndBilinearSplitting

/-! ## Section 4: Mixed-Precision Quantization & Hybrid Bulk Folding -/

section MixedPrecisionAndHybridFolding

theorem groupwise_quant_error_le_global {G : ℕ}
    (M_g L1_g : Fin G → ℝ) (M_glob Q : ℝ)
    (hQ : 0 < Q) (hL1 : ∀ g, 0 ≤ L1_g g) (hM : ∀ g, M_g g ≤ M_glob) :
    (∑ g : Fin G, (M_g g / (2 * Q)) * L1_g g) ≤
      (M_glob / (2 * Q)) * (∑ g : Fin G, L1_g g) := by
  rw [Finset.mul_sum]
  refine Finset.sum_le_sum fun g _ => ?_
  have h2Q : 0 < 2 * Q := by linarith
  have hdiv : M_g g / (2 * Q) ≤ M_glob / (2 * Q) :=
    div_le_div_of_nonneg_right (hM g) (le_of_lt h2Q)
  exact mul_le_mul_of_nonneg_right hdiv (hL1 g)

theorem groupwise_strictly_beats_global_outlier_witness :
    ∃ (M_g L1_g : Fin 2 → ℝ) (M_glob Q m : ℝ),
      0 < Q ∧
      (∀ g, 0 ≤ L1_g g) ∧
      (∀ g, M_g g ≤ M_glob) ∧
      ((∑ g : Fin 2, (M_g g / (2 * Q)) * L1_g g) < m) ∧
      (m ≤ (M_glob / (2 * Q)) * (∑ g : Fin 2, L1_g g)) := by
  refine ⟨![14, 1], ![1, 14], 14, 7, 3, by norm_num, ?_, ?_, ?_, ?_⟩
  · intro g; fin_cases g <;> norm_num
  · intro g; fin_cases g <;> norm_num
  · simp [Fin.sum_univ_two]; norm_num
  · simp [Fin.sum_univ_two]; norm_num

theorem mixed_precision_advantage_eq (L s_high eps_fine eps_coarse : ℝ) :
    ((1 + L / s_high) * eps_coarse + eps_fine) -
      ((1 + L / s_high) * eps_fine + eps_coarse) =
    (L / s_high) * (eps_coarse - eps_fine) := by
  ring

theorem mixed_precision_early_fine_beats_reverse
    (L s_high eps_fine eps_coarse : ℝ)
    (hL : 0 < L) (hs : 0 < s_high) (heps : eps_fine < eps_coarse) :
    (1 + L / s_high) * eps_fine + eps_coarse <
      (1 + L / s_high) * eps_coarse + eps_fine := by
  have hgap := mixed_precision_advantage_eq L s_high eps_fine eps_coarse
  have hpos : 0 < (L / s_high) * (eps_coarse - eps_fine) :=
    mul_pos (div_pos hL hs) (sub_pos.mpr heps)
  linarith

theorem whole_model_block_and_unembed_margin_cert
    {C : Type*} (scoreHost scoreBodyQ scoreFullQ : C → ℝ) (w : C)
    (d_body d_head : C → ℝ)
    (hbody : ∀ c, c ≠ w → |(scoreBodyQ w - scoreBodyQ c) - (scoreHost w - scoreHost c)| ≤ d_body c)
    (hhead : ∀ c, c ≠ w → |(scoreFullQ w - scoreFullQ c) - (scoreBodyQ w - scoreBodyQ c)| ≤ d_head c)
    (hguard : ∀ c, c ≠ w → d_body c + d_head c < scoreFullQ w - scoreFullQ c) :
    ∀ c, c ≠ w → scoreHost c < scoreHost w := by
  intro c hc
  have hb := abs_le.mp (hbody c hc)
  have hh := abs_le.mp (hhead c hc)
  have hg := hguard c hc
  linarith

theorem quantized_whole_model_rollout_exact
    {Tok : Type*} (scoreHost scoreBodyQ scoreFullQ : List Tok → Tok → ℝ)
    (argMax : (Tok → ℝ) → Tok)
    (harg : ∀ s w, (∀ t, t ≠ w → s t < s w) → argMax s = w)
    (d_body d_head : List Tok → Tok → ℝ)
    (hbody : ∀ ctx t, t ≠ argMax (scoreFullQ ctx) →
      |(scoreBodyQ ctx (argMax (scoreFullQ ctx)) - scoreBodyQ ctx t) -
       (scoreHost ctx (argMax (scoreFullQ ctx)) - scoreHost ctx t)| ≤ d_body ctx t)
    (hhead : ∀ ctx t, t ≠ argMax (scoreFullQ ctx) →
      |(scoreFullQ ctx (argMax (scoreFullQ ctx)) - scoreFullQ ctx t) -
       (scoreBodyQ ctx (argMax (scoreFullQ ctx)) - scoreBodyQ ctx t)| ≤ d_head ctx t)
    (hguard : ∀ ctx t, t ≠ argMax (scoreFullQ ctx) →
      d_body ctx t + d_head ctx t <
        scoreFullQ ctx (argMax (scoreFullQ ctx)) - scoreFullQ ctx t)
    (init : List Tok) (T : ℕ) :
    Nat.iterate (fun ctx => ctx ++ [argMax (scoreFullQ ctx)]) T init =
      Nat.iterate (fun ctx => ctx ++ [argMax (scoreHost ctx)]) T init := by
  have hstep : ∀ ctx, argMax (scoreFullQ ctx) = argMax (scoreHost ctx) := by
    intro ctx
    symm
    apply harg (scoreHost ctx) (argMax (scoreFullQ ctx))
    exact whole_model_block_and_unembed_margin_cert
      (scoreHost ctx) (scoreBodyQ ctx) (scoreFullQ ctx)
      (argMax (scoreFullQ ctx)) (d_body ctx) (d_head ctx)
      (hbody ctx) (hhead ctx) (hguard ctx)
  induction T with
  | zero => rfl
  | succ n ih =>
    simp only [Function.iterate_succ_apply']
    rw [ih, hstep]

theorem active_slot_plus_folded_bulk_exact_error {k : ℕ}
    (S_act : Finset (Fin k)) (f a eta : Fin k → ℝ)
    (hdecomp : ∀ i, f i = a i + eta i) :
    ((∑ i ∈ S_act, f i) + (∑ i ∈ Finset.univ.filter (fun i => i ∉ S_act), a i)) -
      (∑ i : Fin k, f i) =
    -(∑ i ∈ Finset.univ.filter (fun i => i ∉ S_act), eta i) := by
  have hsplit : (∑ i : Fin k, f i) =
      (∑ i ∈ Finset.univ.filter (fun i => i ∈ S_act), f i) +
      (∑ i ∈ Finset.univ.filter (fun i => i ∉ S_act), f i) :=
    (Finset.sum_filter_add_sum_filter_not Finset.univ (fun i => i ∈ S_act) f).symm
  have hfilt : Finset.univ.filter (fun i : Fin k => i ∈ S_act) = S_act := by
    ext i; simp
  rw [hfilt] at hsplit
  have hbulk : (∑ i ∈ Finset.univ.filter (fun i => i ∉ S_act), f i) =
      (∑ i ∈ Finset.univ.filter (fun i => i ∉ S_act), a i) +
      (∑ i ∈ Finset.univ.filter (fun i => i ∉ S_act), eta i) := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun i _ => hdecomp i
  rw [hsplit, hbulk]
  ring

theorem active_slot_plus_folded_bulk_abs_bound {k : ℕ}
    (S_act : Finset (Fin k)) (f a eta : Fin k → ℝ)
    (hdecomp : ∀ i, f i = a i + eta i) :
    |((∑ i ∈ S_act, f i) + (∑ i ∈ Finset.univ.filter (fun i => i ∉ S_act), a i)) -
      (∑ i : Fin k, f i)| ≤
    ∑ i ∈ Finset.univ.filter (fun i => i ∉ S_act), |eta i| := by
  rw [active_slot_plus_folded_bulk_exact_error S_act f a eta hdecomp, abs_neg]
  exact Finset.abs_sum_le_sum_abs eta _

theorem linear_neurons_fold_with_zero_error {k : ℕ}
    (S_act : Finset (Fin k)) (f a eta : Fin k → ℝ)
    (hdecomp : ∀ i, f i = a i + eta i)
    (hzero : ∀ i, i ∉ S_act → eta i = 0) :
    (∑ i ∈ S_act, f i) + (∑ i ∈ Finset.univ.filter (fun i => i ∉ S_act), a i) =
      ∑ i : Fin k, f i := by
  have hsub := active_slot_plus_folded_bulk_exact_error S_act f a eta hdecomp
  have hsum0 : (∑ i ∈ Finset.univ.filter (fun i => i ∉ S_act), eta i) = 0 :=
    Finset.sum_eq_zero fun i hi => hzero i (Finset.mem_filter.mp hi).2
  linarith

theorem directional_pair_error_certifies_host
    {C : Type*} (scoreHost scoreComp : C → ℝ) (w : C) (d_pair : C → ℝ)
    (herr : ∀ c, c ≠ w → |(scoreComp w - scoreComp c) - (scoreHost w - scoreHost c)| ≤ d_pair c)
    (hguard : ∀ c, c ≠ w → d_pair c < scoreComp w - scoreComp c) :
    ∀ c, c ≠ w → scoreHost c < scoreHost w := by
  intro c hc
  have h1 := abs_le.mp (herr c hc)
  have h2 := hguard c hc
  linarith

theorem directional_strictly_beats_symmetric_guard_witness :
    ∃ (scoreHost scoreComp : Fin 2 → ℝ) (d_sym d_pair : ℝ),
      (∀ c, |scoreComp c - scoreHost c| ≤ d_sym) ∧
      (scoreComp 0 - scoreComp 1 ≤ 2 * d_sym) ∧
      (|(scoreComp 0 - scoreComp 1) - (scoreHost 0 - scoreHost 1)| ≤ d_pair) ∧
      (d_pair < scoreComp 0 - scoreComp 1) ∧
      (scoreHost 1 < scoreHost 0) := by
  refine ⟨![1, -1], ![3, 0], 2, 1, ?_, ?_, ?_, ?_, ?_⟩
  · intro c
    fin_cases c <;> norm_num
  · norm_num
  · norm_num
  · norm_num
  · norm_num

theorem dunkl_williams_growing_norm_damps_step
    (L s_low s_high : ℝ) (hL : 0 < L) (hlow : 0 < s_low) (hgrow : s_low < s_high) :
    1 + 2 * L / (2 * s_high) < 1 + 2 * L / (2 * s_low) := by
  have hdiv : L / s_high < L / s_low := div_lt_div_of_pos_left hL hlow hgrow
  have h1 : 2 * L / (2 * s_high) = L / s_high := by field_simp
  have h2 : 2 * L / (2 * s_low) = L / s_low := by field_simp
  linarith

theorem dunkl_williams_damped_stack_lt_undamped
    (k : ℕ) (hk : 0 < k) (L s_base : ℝ) (s : Fin k → ℝ)
    (hL : 0 < L) (hbase : 0 < s_base) (hgrow : ∀ j : Fin k, s_base < s j) :
    (∏ j : Fin k, (1 + L / s j)) < (1 + L / s_base) ^ k := by
  have hterm : ∀ j : Fin k, 1 + L / s j < 1 + L / s_base := fun j => by
    have hdiv := div_lt_div_of_pos_left hL hbase (hgrow j)
    linarith
  have hnn : ∀ j : Fin k, 0 < 1 + L / s j := fun j => by
    have hsj : 0 < s j := lt_trans hbase (hgrow j)
    have : 0 < L / s j := div_pos hL hsj
    linarith
  have hprod : (∏ j : Fin k, (1 + L / s j)) < (∏ _j : Fin k, (1 + L / s_base)) := by
    refine Finset.prod_lt_prod_of_nonempty (fun j _ => hnn j) (fun j _ => hterm j) ?_
    exact Finset.univ_nonempty_iff.mpr ⟨⟨0, hk⟩⟩
  simpa using hprod

theorem hybrid_quantized_slot_and_folded_bulk_error_decomp {k : ℕ}
    (S_act : Finset (Fin k)) (f a eta : Fin k → ℝ)
    (hdecomp : ∀ i, f i = a i + eta i)
    (quantSlots lowRankBulk δ_slot δ_rank : ℝ)
    (hslot : |quantSlots - ∑ i ∈ S_act, f i| ≤ δ_slot)
    (hrank : |lowRankBulk - ∑ i ∈ Finset.univ.filter (fun i => i ∉ S_act), a i| ≤ δ_rank) :
    |(quantSlots + lowRankBulk) - ∑ i : Fin k, f i| ≤
      δ_slot + (∑ i ∈ Finset.univ.filter (fun i => i ∉ S_act), |eta i|) + δ_rank := by
  have hbulk := active_slot_plus_folded_bulk_abs_bound S_act f a eta hdecomp
  have hrew : (quantSlots + lowRankBulk) - ∑ i : Fin k, f i =
      (quantSlots - ∑ i ∈ S_act, f i) +
      (((∑ i ∈ S_act, f i) + (∑ i ∈ Finset.univ.filter (fun i => i ∉ S_act), a i)) - ∑ i : Fin k, f i) +
      (lowRankBulk - ∑ i ∈ Finset.univ.filter (fun i => i ∉ S_act), a i) := by ring
  rw [hrew]
  have h1 := abs_add_le
    ((quantSlots - ∑ i ∈ S_act, f i) +
      (((∑ i ∈ S_act, f i) + (∑ i ∈ Finset.univ.filter (fun i => i ∉ S_act), a i)) - ∑ i : Fin k, f i))
    (lowRankBulk - ∑ i ∈ Finset.univ.filter (fun i => i ∉ S_act), a i)
  have h2 := abs_add_le
    (quantSlots - ∑ i ∈ S_act, f i)
    (((∑ i ∈ S_act, f i) + (∑ i ∈ Finset.univ.filter (fun i => i ∉ S_act), a i)) - ∑ i : Fin k, f i)
  linarith

theorem hybrid_quantized_layer_preserves_decision
    {C : Type*} (scoreHost scoreComp : C → ℝ) (w : C)
    (δ_slot bulk_nl δ_rank : C → ℝ)
    (herr : ∀ c, c ≠ w →
      |(scoreComp w - scoreComp c) - (scoreHost w - scoreHost c)| ≤ δ_slot c + bulk_nl c + δ_rank c)
    (hguard : ∀ c, c ≠ w → δ_slot c + bulk_nl c + δ_rank c < scoreComp w - scoreComp c) :
    ∀ c, c ≠ w → scoreHost c < scoreHost w :=
  directional_pair_error_certifies_host scoreHost scoreComp w
    (fun c => δ_slot c + bulk_nl c + δ_rank c) herr hguard

end MixedPrecisionAndHybridFolding

/-! ## Section 5: Fact-Table Compression, Subspace-Split Gluing & Fused Three-Tier Runtime -/

section FactCompressionGluingAndRuntime

/-- Reconstructed score for fact `x` from a low-rank model plus a sparse exception ledger `E`. -/
noncomputable def reconstructFactScore {F C : Type*} [DecidableEq F]
    (scoreExact scoreLow : F → C → ℝ) (E : Finset F) (x : F) (c : C) : ℝ :=
  if x ∈ E then scoreLow x c + (scoreExact x c - scoreLow x c) else scoreLow x c

theorem low_rank_plus_sparse_exception_exact_decision
    {F C : Type*} [DecidableEq F]
    (scoreExact scoreLow : F → C → ℝ)
    (win : F → C) (m d : F → ℝ) (E : Finset F)
    (hm_pos : ∀ x, 0 < m x)
    (hm : ∀ x c, c ≠ win x → m x ≤ scoreExact x (win x) - scoreExact x c)
    (hfree : ∀ x, x ∉ E → (∀ c, |scoreExact x c - scoreLow x c| ≤ d x) ∧ 2 * d x < m x)
    (x : F) (c : C) (hc : c ≠ win x) :
    reconstructFactScore scoreExact scoreLow E x c <
      reconstructFactScore scoreExact scoreLow E x (win x) := by
  unfold reconstructFactScore
  by_cases hx : x ∈ E
  · simp only [hx, ↓reduceIte, add_sub_cancel]
    have h1 := hm x c hc
    have hpos := hm_pos x
    linarith
  · simp only [hx, ↓reduceIte]
    obtain ⟨herr, hguard⟩ := hfree x hx
    have h1 := hm x c hc
    have hdw := abs_le.mp (herr (win x))
    have hdc := abs_le.mp (herr c)
    linarith

theorem breached_fact_requires_nonzero_exception
    (m d : ℝ) (hm : 0 < m) (hbreach : m < 2 * d) :
    ∃ (scoreExact scoreLow : Bool → ℝ),
      (∀ c : Bool, c ≠ false → m ≤ scoreExact false - scoreExact c) ∧
      (∀ c : Bool, |scoreExact c - scoreLow c| ≤ d) ∧
      (∀ exc : Bool → ℝ,
        scoreLow true + exc true < scoreLow false + exc false →
        ∃ c : Bool, exc c ≠ 0) := by
  have hd_pos : 0 < d := by linarith
  refine ⟨fun c => if c then 0 else m, fun c => if c then d else m - d, ?_, ?_, ?_⟩
  · intro c hc
    cases c
    · exact absurd rfl hc
    · simp
  · intro c
    cases c
    · simp only [Bool.false_eq_true, ↓reduceIte, sub_sub_cancel]
      rw [abs_of_pos hd_pos]
    · simp only [↓reduceIte, zero_sub, abs_neg]
      rw [abs_of_pos hd_pos]
  · intro exc hrestore
    by_contra hall
    push Not at hall
    have h0 : exc false = 0 := hall false
    have h1 : exc true = 0 := hall true
    simp only [Bool.false_eq_true, ↓reduceIte, h0, h1, add_zero] at hrestore
    linarith

theorem active_neuron_signed_tail_truncation_preserves_argmax
    {C ι : Type*} [DecidableEq ι]
    (I S_core : Finset ι) (hsub : S_core ⊆ I)
    (base : C → ℝ) (contrib : C → ι → ℝ)
    (w : C) (m d : ℝ)
    (hm : ∀ c, c ≠ w →
      m ≤ (base w + ∑ j ∈ I, contrib w j) - (base c + ∑ j ∈ I, contrib c j))
    (htail : ∀ c, |∑ j ∈ I \ S_core, contrib c j| ≤ d)
    (hguard : 2 * d < m)
    (c : C) (hc : c ≠ w) :
    base c + ∑ j ∈ S_core, contrib c j < base w + ∑ j ∈ S_core, contrib w j := by
  have hsplit : ∀ k : C,
      (∑ j ∈ I, contrib k j) = (∑ j ∈ S_core, contrib k j) + (∑ j ∈ I \ S_core, contrib k j) := by
    intro k
    rw [← Finset.sum_union Finset.disjoint_sdiff, Finset.union_sdiff_of_subset hsub]
  have h1 := hm c hc
  rw [hsplit w, hsplit c] at h1
  have hdw := abs_le.mp (htail w)
  have hdc := abs_le.mp (htail c)
  linarith

theorem active_neuron_l1_tail_truncation_preserves_argmax
    {C ι : Type*} [DecidableEq ι]
    (I S_core : Finset ι) (hsub : S_core ⊆ I)
    (base : C → ℝ) (contrib : C → ι → ℝ) (B : ι → ℝ)
    (w : C) (m : ℝ)
    (hm : ∀ c, c ≠ w →
      m ≤ (base w + ∑ j ∈ I, contrib w j) - (base c + ∑ j ∈ I, contrib c j))
    (hbound : ∀ c, ∀ j ∈ I \ S_core, |contrib c j| ≤ B j)
    (hguard : 2 * (∑ j ∈ I \ S_core, B j) < m)
    (c : C) (hc : c ≠ w) :
    base c + ∑ j ∈ S_core, contrib c j < base w + ∑ j ∈ S_core, contrib w j := by
  apply active_neuron_signed_tail_truncation_preserves_argmax I S_core hsub base contrib w m
    (∑ j ∈ I \ S_core, B j) hm _ hguard c hc
  intro k
  calc |∑ j ∈ I \ S_core, contrib k j|
      ≤ ∑ j ∈ I \ S_core, |contrib k j| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ j ∈ I \ S_core, B j := Finset.sum_le_sum (hbound k)

theorem signed_cancellation_tail_beats_l1_witness
    (m T : ℝ) (hm : 0 < m) :
    ∃ tail : Bool → ℝ,
      2 * |∑ j : Bool, tail j| < m ∧
      T < ∑ j : Bool, |tail j| := by
  let A : ℝ := max (|T| + 1) 1
  have hA_pos : 0 < A := lt_of_lt_of_le zero_lt_one (le_max_right _ _)
  have hT_lt : T < A := by
    have h1 : T ≤ |T| := le_abs_self T
    have h2 : |T| + 1 ≤ A := le_max_left _ _
    linarith
  refine ⟨fun j => if j then A else -A, ?_, ?_⟩
  · simp [hm]
  · simp only [Fintype.sum_bool, ↓reduceIte, Bool.false_eq_true, abs_neg]
    rw [abs_of_pos hA_pos]
    linarith

theorem disjoint_subspace_relation_operators_pack_without_interference
    {E F : Type*} [AddCommGroup E] [Module ℝ E] [AddCommGroup F] [Module ℝ F]
    (L1 L2 : E →ₗ[ℝ] F) (x y : E) (hx : L2 x = 0) (hy : L1 y = 0) :
    (L1 + L2) x = L1 x ∧ (L1 + L2) y = L2 y := by
  constructor
  · simp [LinearMap.add_apply, hx]
  · simp [LinearMap.add_apply, hy]

theorem bounded_leakage_relation_packing_preserves_argmax
    {C : Type*} (score1 leak : C → ℝ) (w : C) (m δ_leak : ℝ)
    (hm : ∀ c, c ≠ w → m ≤ score1 w - score1 c)
    (hleak : ∀ c, |leak c| ≤ δ_leak)
    (hguard : 2 * δ_leak < m)
    (c : C) (hc : c ≠ w) :
    score1 c + leak c < score1 w + leak w := by
  have h1 := hm c hc
  have hdw := abs_le.mp (hleak w)
  have hdc := abs_le.mp (hleak c)
  linarith

theorem subspace_split_ln_margin_identity
    (p0 dpar db std0 stdg : ℝ) (h0 : 0 < std0) (hg : 0 < stdg) :
    (p0 + dpar) / stdg + db =
      (std0 / stdg) * (p0 / std0 + db) + (1 - std0 / stdg) * db + dpar / stdg := by
  have h0ne : std0 ≠ 0 := ne_of_gt h0
  have hgne : stdg ≠ 0 := ne_of_gt hg
  field_simp [h0ne, hgne]
  ring

theorem orthogonal_shift_preserves_ln_winner
    (p0 db std0 stdg m0 : ℝ) (h0 : 0 < std0) (hg : 0 < stdg)
    (hm : m0 ≤ p0 / std0 + db)
    (hbias : |(1 - std0 / stdg) * db| < (std0 / stdg) * m0) :
    0 < p0 / stdg + db := by
  have hid := subspace_split_ln_margin_identity p0 0 db std0 stdg h0 hg
  simp only [add_zero, zero_div] at hid
  rw [hid]
  have hrho_pos : 0 < std0 / stdg := div_pos h0 hg
  have hscaled : (std0 / stdg) * m0 ≤ (std0 / stdg) * (p0 / std0 + db) :=
    mul_le_mul_of_nonneg_left hm (le_of_lt hrho_pos)
  have hble := (abs_lt.mp hbias).1
  linarith

theorem subspace_split_two_tier_full_vocab_strict_winner
    {V : Type*} [DecidableEq V]
    (S_frontier : Finset V) (w : V)
    (p0 dpar db : V → ℝ) (std0 stdg : ℝ)
    (h0 : 0 < std0) (hg : 0 < stdg)
    (htier1 : ∀ v, v ≠ w → v ∉ S_frontier →
      0 < (std0 / stdg) * (p0 v / std0 + db v) - |(1 - std0 / stdg) * db v| - |dpar v| / stdg)
    (htier2 : ∀ v, v ≠ w → v ∈ S_frontier →
      0 < (std0 / stdg) * (p0 v / std0 + db v) + (1 - std0 / stdg) * db v + dpar v / stdg)
    (v : V) (hv : v ≠ w) :
    0 < (p0 v + dpar v) / stdg + db v := by
  rw [subspace_split_ln_margin_identity (p0 v) (dpar v) (db v) std0 stdg h0 hg]
  by_cases hmem : v ∈ S_frontier
  · exact htier2 v hv hmem
  · have h1 := htier1 v hv hmem
    have hdb : -|(1 - std0 / stdg) * db v| ≤ (1 - std0 / stdg) * db v := neg_abs_le _
    have hdp : -(|dpar v| / stdg) ≤ dpar v / stdg := by
      have hneg : -|dpar v| ≤ dpar v := neg_abs_le _
      rw [← neg_div]
      exact div_le_div_of_nonneg_right hneg (le_of_lt hg)
    linarith

theorem first_order_linearized_mlp_exact_decision
    {F C : Type*} [DecidableEq F]
    (scoreExact scoreLin : F → C → ℝ)
    (win : F → C) (m dQuad dTail : F → ℝ) (E : Finset F)
    (hm_pos : ∀ x, 0 < m x)
    (hm : ∀ x c, c ≠ win x → m x ≤ scoreExact x (win x) - scoreExact x c)
    (hfree : ∀ x, x ∉ E →
      (∀ c, |scoreExact x c - scoreLin x c| ≤ dQuad x + dTail x) ∧
      2 * (dQuad x + dTail x) < m x)
    (x : F) (c : C) (hc : c ≠ win x) :
    (if x ∈ E then scoreExact x c else scoreLin x c) <
      (if x ∈ E then scoreExact x (win x) else scoreLin x (win x)) := by
  have h := low_rank_plus_sparse_exception_exact_decision
    scoreExact scoreLin win m (fun y => dQuad y + dTail y) E hm_pos hm hfree x c hc
  unfold reconstructFactScore at h
  by_cases hx : x ∈ E
  · simp only [hx, ↓reduceIte, add_sub_cancel] at h ⊢
    exact h
  · simp only [hx, ↓reduceIte] at h ⊢
    exact h

theorem context_free_mlp0_folds_into_static_embedding
    {C : Type*} (scoreFull scoreStatic : C → ℝ) (w : C) (m δ_attn : ℝ)
    (hm : ∀ c, c ≠ w → m ≤ scoreFull w - scoreFull c)
    (hshift : ∀ c, |scoreStatic c - scoreFull c| ≤ δ_attn)
    (hguard : 2 * δ_attn < m)
    (c : C) (hc : c ≠ w) :
    scoreStatic c < scoreStatic w := by
  have h1 := hm c hc
  have hdw := abs_le.mp (hshift w)
  have hdc := abs_le.mp (hshift c)
  linarith

private theorem finset_sum_mul_le_sqrt_mul_sqrt
    {ι : Type*} (S : Finset ι) (a b : ι → ℝ) :
    ∑ i ∈ S, a i * b i ≤ Real.sqrt (∑ i ∈ S, (a i) ^ 2) * Real.sqrt (∑ i ∈ S, (b i) ^ 2) := by
  have hcs : (∑ i ∈ S, a i * b i) ^ 2 ≤ (∑ i ∈ S, (a i) ^ 2) * (∑ i ∈ S, (b i) ^ 2) :=
    Finset.sum_mul_sq_le_sq_mul_sq S a b
  have ha_nn : 0 ≤ ∑ i ∈ S, (a i) ^ 2 := Finset.sum_nonneg (fun _ _ => sq_nonneg _)
  calc ∑ i ∈ S, a i * b i
      ≤ Real.sqrt ((∑ i ∈ S, a i * b i) ^ 2) := Real.le_sqrt_of_sq_le le_rfl
    _ ≤ Real.sqrt ((∑ i ∈ S, (a i) ^ 2) * (∑ i ∈ S, (b i) ^ 2)) := Real.sqrt_le_sqrt hcs
    _ = Real.sqrt (∑ i ∈ S, (a i) ^ 2) * Real.sqrt (∑ i ∈ S, (b i) ^ 2) :=
        Real.sqrt_mul ha_nn _

theorem disjoint_spectral_communities_bound_motif_overlap
    {ι : Type*} [DecidableEq ι]
    (I C1 C2 : Finset ι) (hC1 : C1 ⊆ I) (_hC2 : C2 ⊆ I) (hdisj : Disjoint C1 C2)
    (u v : ι → ℝ)
    (_hu_nn : ∀ i ∈ I, 0 ≤ u i) (_hv_nn : ∀ i ∈ I, 0 ≤ v i)
    (hu_unit : ∑ i ∈ I, (u i) ^ 2 ≤ 1) (hv_unit : ∑ i ∈ I, (v i) ^ 2 ≤ 1)
    (eps1 eps2 : ℝ)
    (he1 : ∑ i ∈ I \ C1, (u i) ^ 2 ≤ eps1)
    (he2 : ∑ i ∈ I \ C2, (v i) ^ 2 ≤ eps2)
    (_he1_nn : 0 ≤ eps1) (_he2_nn : 0 ≤ eps2) :
    ∑ i ∈ I, u i * v i ≤ Real.sqrt eps1 + Real.sqrt eps2 := by
  have hsplit : ∑ i ∈ I, u i * v i = (∑ i ∈ C1, u i * v i) + (∑ i ∈ I \ C1, u i * v i) := by
    rw [← Finset.sum_union Finset.disjoint_sdiff, Finset.union_sdiff_of_subset hC1]
  rw [hsplit]
  have hC1_sub_notC2 : C1 ⊆ I \ C2 := by
    intro i hi
    exact Finset.mem_sdiff.mpr ⟨hC1 hi, Finset.disjoint_left.mp hdisj hi⟩
  have hu_C1 : ∑ i ∈ C1, (u i) ^ 2 ≤ 1 :=
    le_trans (Finset.sum_le_sum_of_subset_of_nonneg hC1 (fun _ _ _ => sq_nonneg _)) hu_unit
  have hv_C1 : ∑ i ∈ C1, (v i) ^ 2 ≤ eps2 :=
    le_trans (Finset.sum_le_sum_of_subset_of_nonneg hC1_sub_notC2 (fun _ _ _ => sq_nonneg _)) he2
  have hterm1 : ∑ i ∈ C1, u i * v i ≤ Real.sqrt eps2 := by
    calc ∑ i ∈ C1, u i * v i
        ≤ Real.sqrt (∑ i ∈ C1, (u i) ^ 2) * Real.sqrt (∑ i ∈ C1, (v i) ^ 2) :=
          finset_sum_mul_le_sqrt_mul_sqrt C1 u v
      _ ≤ Real.sqrt 1 * Real.sqrt eps2 :=
          mul_le_mul (Real.sqrt_le_sqrt hu_C1) (Real.sqrt_le_sqrt hv_C1)
            (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
      _ = Real.sqrt eps2 := by simp
  have hv_rem : ∑ i ∈ I \ C1, (v i) ^ 2 ≤ 1 :=
    le_trans (Finset.sum_le_sum_of_subset_of_nonneg Finset.sdiff_subset (fun _ _ _ => sq_nonneg _)) hv_unit
  have hterm2 : ∑ i ∈ I \ C1, u i * v i ≤ Real.sqrt eps1 := by
    calc ∑ i ∈ I \ C1, u i * v i
        ≤ Real.sqrt (∑ i ∈ I \ C1, (u i) ^ 2) * Real.sqrt (∑ i ∈ I \ C1, (v i) ^ 2) :=
          finset_sum_mul_le_sqrt_mul_sqrt (I \ C1) u v
      _ ≤ Real.sqrt eps1 * Real.sqrt 1 :=
          mul_le_mul (Real.sqrt_le_sqrt he1) (Real.sqrt_le_sqrt hv_rem)
            (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
      _ = Real.sqrt eps1 := by simp
  linarith

theorem runtime_observable_comp_margin_certifies_host
    {C : Type*} (scoreHost scoreComp : C → ℝ) (w : C) (m_comp delta : ℝ)
    (hm : ∀ c, c ≠ w → m_comp ≤ scoreComp w - scoreComp c)
    (herr : ∀ c, |scoreComp c - scoreHost c| ≤ delta)
    (hguard : 2 * delta < m_comp) :
    ∀ c, c ≠ w → scoreHost c < scoreHost w := by
  intro c hc
  have h1 := hm c hc
  have hdw := abs_le.mp (herr w)
  have hdc := abs_le.mp (herr c)
  linarith

theorem lipschitz_body_budget_certifies_argmax
    {C : Type*} (scoreHost scoreComp : C → ℝ) (w : C) (L_read E_body m_comp : ℝ)
    (hm : ∀ c, c ≠ w → m_comp ≤ scoreComp w - scoreComp c)
    (herr : ∀ c, |scoreComp c - scoreHost c| ≤ L_read * E_body)
    (hguard : 2 * (L_read * E_body) < m_comp) :
    ∀ c, c ≠ w → scoreHost c < scoreHost w :=
  runtime_observable_comp_margin_certifies_host scoreHost scoreComp w m_comp (L_read * E_body)
    hm herr hguard

theorem three_tier_fused_dispatch_zero_silent_error
    {X Y : Type*} (host tier1 tier2 : X → Y) (hit1 hit2 : X → Prop)
    [DecidablePred hit1] [DecidablePred hit2]
    (h1 : ∀ x, hit1 x → tier1 x = host x)
    (h2 : ∀ x, hit2 x → tier2 x = host x) (x : X) :
    (if hit1 x then tier1 x else if hit2 x then tier2 x else host x) = host x := by
  by_cases hx1 : hit1 x
  · simp only [hx1, ↓reduceIte]
    exact h1 x hx1
  · simp only [hx1, ↓reduceIte]
    by_cases hx2 : hit2 x
    · simp only [hx2, ↓reduceIte]
      exact h2 x hx2
    · simp only [hx2, ↓reduceIte]

/-- Stream counter for 3-tier dispatch returning `(tier1_hits, tier2_hits, tier3_escalations)`. -/
def runThreeTierCounts {X : Type*} (hit1 hit2 : X → Bool) : List X → ℕ × ℕ × ℕ
  | [] => (0, 0, 0)
  | x :: xs =>
    let (a, b, c) := runThreeTierCounts hit1 hit2 xs
    if hit1 x then (a + 1, b, c)
    else if hit2 x then (a, b + 1, c)
    else (a, b, c + 1)

theorem runThreeTierCounts_exact_partition
    {X : Type*} (hit1 hit2 : X → Bool) (qs : List X) :
    let res := runThreeTierCounts hit1 hit2 qs
    res.1 + res.2.1 + res.2.2 = qs.length := by
  induction qs with
  | nil => simp [runThreeTierCounts]
  | cons x rest ih =>
    simp only [runThreeTierCounts, List.length_cons]
    rcases h : runThreeTierCounts hit1 hit2 rest with ⟨a, b, c⟩
    simp only [h] at ih ⊢
    cases hit1 x <;> cases hit2 x <;> simp <;> omega

theorem fused_atlas_compression_crossover
    (P_raw K P_chart E P_exc gamma : ℝ)
    (hpos : 0 < K * P_chart + E * P_exc)
    (hcross : gamma * (K * P_chart + E * P_exc) < P_raw) :
    gamma < P_raw / (K * P_chart + E * P_exc) :=
  (lt_div_iff₀ hpos).mpr hcross

theorem amortized_hit_rate_asymptote
    (N S U eps : ℝ) (hN : 0 < N) (hSU : S ≤ U) (heps : 0 < eps) (hbig : U / eps < N) :
    1 - eps < (N - S) / N := by
  have hU_lt : U < eps * N := by
    have h1 := (div_lt_iff₀ heps).mp hbig
    linarith
  have hS_lt : S < eps * N := lt_of_le_of_lt hSU hU_lt
  rw [lt_div_iff₀ hN]
  nlinarith

theorem multilayer_lipschitz_local_error_step
    {X : Type*} (dist : X → X → ℝ)
    (htri : ∀ a b c, dist a c ≤ dist a b + dist b c)
    (F G : X → X) (L eps : ℝ)
    (hlip : ∀ u v, dist (F u) (F v) ≤ L * dist u v)
    (hloc : ∀ u, dist (G u) (F u) ≤ eps) (x y : X) :
    dist (G x) (F y) ≤ L * dist x y + eps := by
  have h1 : dist (G x) (F y) ≤ dist (G x) (F x) + dist (F x) (F y) := htri (G x) (F x) (F y)
  have h2 : dist (G x) (F x) ≤ eps := hloc x
  have h3 : dist (F x) (F y) ≤ L * dist x y := hlip x y
  linarith

/-- Recursive compositional error budget across `k` compressed layers. -/
def layerErrorBudget (L eps : ℕ → ℝ) : ℕ → ℝ
  | 0 => 0
  | k + 1 => L k * layerErrorBudget L eps k + eps k

theorem multilayer_depth_error_recursion
    {X : Type*} (dist : X → X → ℝ)
    (htri : ∀ a b c, dist a c ≤ dist a b + dist b c)
    (F G : ℕ → X → X) (L eps : ℕ → ℝ) (x0 : X)
    (hL_nn : ∀ k, 0 ≤ L k)
    (hdist0 : dist x0 x0 = 0)
    (hlip : ∀ k u v, dist (F k u) (F k v) ≤ L k * dist u v)
    (hloc : ∀ k u, dist (G k u) (F k u) ≤ eps k) :
    ∀ k, dist (Nat.rec x0 (fun j s => G j s) k) (Nat.rec x0 (fun j s => F j s) k) ≤
      layerErrorBudget L eps k := by
  intro k
  induction k with
  | zero =>
    simp [layerErrorBudget, hdist0]
  | succ j ih =>
    simp only [layerErrorBudget]
    have hstep := multilayer_lipschitz_local_error_step dist htri (F j) (G j) (L j) (eps j)
      (hlip j) (hloc j)
      (Nat.rec x0 (fun i s => G i s) j) (Nat.rec x0 (fun i s => F i s) j)
    have hmul : L j * dist (Nat.rec x0 (fun i s => G i s) j) (Nat.rec x0 (fun i s => F i s) j) ≤
        L j * layerErrorBudget L eps j :=
      mul_le_mul_of_nonneg_left ih (hL_nn j)
    linarith

end FactCompressionGluingAndRuntime

/-! ## Section 6: Self-Growing Multi-Chart Atlases & `G`-Equivariant CEGAR Refinement -/

section MultiChartAtlasesAndEquivariantCEGAR

theorem multichart_quadratic_radius_contraction
    (H R alpha m : ℝ) (hH : 0 < H) (hR : 0 < R) (halpha : 1 < alpha)
    (_hfail : m ≤ H * R ^ 2) (hpass : H * (R / alpha) ^ 2 < m) :
    H * (R / alpha) ^ 2 < H * R ^ 2 ∧ H * (R / alpha) ^ 2 < m := by
  have halpha_pos : 0 < alpha := lt_trans zero_lt_one halpha
  have hdiv_lt : R / alpha < R := (div_lt_iff₀ halpha_pos).mpr (by nlinarith)
  have hdiv_nn : 0 ≤ R / alpha := le_of_lt (div_pos hR halpha_pos)
  have hsq_lt : (R / alpha) ^ 2 < R ^ 2 := by nlinarith
  exact ⟨mul_lt_mul_of_pos_left hsq_lt hH, hpass⟩

theorem multichart_cover_preserves_all_decisions
    {X M C : Type*}
    (scoreExact : X → C → ℝ) (scoreChart : M → X → C → ℝ)
    (chartOf : X → M) (win : X → C) (m d : X → ℝ)
    (hm : ∀ x c, c ≠ win x → m x ≤ scoreExact x (win x) - scoreExact x c)
    (hlocal : ∀ x, (∀ c, |scoreChart (chartOf x) x c - scoreExact x c| ≤ d x) ∧ 2 * d x < m x)
    (x : X) (c : C) (hc : c ≠ win x) :
    scoreChart (chartOf x) x c < scoreChart (chartOf x) x (win x) := by
  obtain ⟨herr, hguard⟩ := hlocal x
  have h1 := hm x c hc
  have hdw := abs_le.mp (herr (win x))
  have hdc := abs_le.mp (herr c)
  linarith

theorem self_growing_atlas_step_sound_and_monotone
    {X Y : Type*} [DecidableEq X]
    (host : X → Y) (covered : Finset X) (chartPred : X → Y)
    (hsound : ∀ x ∈ covered, chartPred x = host x) (q : X) :
    (if q ∈ covered then chartPred q else host q) = host q ∧
    (q ∉ covered → covered.card < (insert q covered).card) := by
  constructor
  · by_cases hq : q ∈ covered
    · simp only [hq, ↓reduceIte]
      exact hsound q hq
    · simp only [hq, ↓reduceIte]
  · intro hnot
    rw [Finset.card_insert_of_notMem hnot]
    exact Nat.lt_succ_self _

/-- Online stream runner returning `(final_covered_set, total_out_of_atlas_spawns)`. -/
def runSelfGrowingStream {X : Type*} [DecidableEq X]
    (covered : Finset X) : List X → Finset X × ℕ
  | [] => (covered, 0)
  | q :: qs =>
    if q ∈ covered then
      runSelfGrowingStream covered qs
    else
      let res := runSelfGrowingStream (insert q covered) qs
      (res.1, res.2 + 1)

theorem runSelfGrowingStream_spawns_eq_card_gain
    {X : Type*} [DecidableEq X] (qs : List X) (covered : Finset X) :
    (runSelfGrowingStream covered qs).1.card = covered.card + (runSelfGrowingStream covered qs).2 := by
  induction qs generalizing covered with
  | nil => simp [runSelfGrowingStream]
  | cons q rest ih =>
    unfold runSelfGrowingStream
    by_cases hq : q ∈ covered
    · simp only [hq, ↓reduceIte]
      exact ih covered
    · simp only [hq, ↓reduceIte]
      have hrec := ih (insert q covered)
      rw [Finset.card_insert_of_notMem hq] at hrec
      omega

theorem runSelfGrowingStream_spawns_le_universe_card
    {X : Type*} [DecidableEq X] (U : Finset X) (qs : List X) (covered : Finset X)
    (hcov : covered ⊆ U) (hqs : ∀ q ∈ qs, q ∈ U) :
    covered.card + (runSelfGrowingStream covered qs).2 ≤ U.card := by
  have hsub : (runSelfGrowingStream covered qs).1 ⊆ U := by
    induction qs generalizing covered with
    | nil => simpa [runSelfGrowingStream] using hcov
    | cons q rest ih =>
      unfold runSelfGrowingStream
      have hqU : q ∈ U := hqs q (List.mem_cons_self ..)
      have hrestU : ∀ r ∈ rest, r ∈ U := fun r hr => hqs r (List.mem_cons_of_mem q hr)
      by_cases hq : q ∈ covered
      · simp only [hq, ↓reduceIte]
        exact ih covered hcov hrestU
      · simp only [hq, ↓reduceIte]
        exact ih (insert q covered) (Finset.insert_subset hqU hcov) hrestU
  rw [← runSelfGrowingStream_spawns_eq_card_gain qs covered]
  exact Finset.card_le_card hsub

theorem compressed_multistep_rollout_exact_under_step_guards
    {Tok : Type*}
    (scoreHost scoreComp : List Tok → Tok → ℝ)
    (argMax : (Tok → ℝ) → Tok)
    (harg : ∀ s w, (∀ t, t ≠ w → s t < s w) → argMax s = w)
    (m d : List Tok → ℝ)
    (hm : ∀ ctx t, t ≠ argMax (scoreHost ctx) →
      m ctx ≤ scoreHost ctx (argMax (scoreHost ctx)) - scoreHost ctx t)
    (hguard : ∀ ctx,
      (∀ t, |scoreComp ctx t - scoreHost ctx t| ≤ d ctx) ∧ 2 * d ctx < m ctx)
    (init : List Tok) (T : ℕ) :
    Nat.iterate (fun ctx => ctx ++ [argMax (scoreComp ctx)]) T init =
      Nat.iterate (fun ctx => ctx ++ [argMax (scoreHost ctx)]) T init := by
  have hstep : ∀ ctx, argMax (scoreComp ctx) = argMax (scoreHost ctx) := by
    intro ctx
    apply harg (scoreComp ctx) (argMax (scoreHost ctx))
    intro t ht
    obtain ⟨herr, hg⟩ := hguard ctx
    have h1 := hm ctx t ht
    have hdw := abs_le.mp (herr (argMax (scoreHost ctx)))
    have hdt := abs_le.mp (herr t)
    linarith
  induction T with
  | zero => rfl
  | succ n ih =>
    simp only [Function.iterate_succ_apply']
    rw [ih, hstep]

theorem nonzero_edit_commutator_rules_out_commuting_quotient
    {X Q : Type*} (q : X → Q) (P : X → ℝ) (Ea Eb : X → X) (s : X)
    (hfactor : ∃ Pq : Q → ℝ, ∀ x, P x = Pq (q x))
    (hcomm_ne : P (Eb (Ea s)) ≠ P (Ea (Eb s))) :
    q (Eb (Ea s)) ≠ q (Ea (Eb s)) := by
  intro hq_eq
  obtain ⟨Pq, hPq⟩ := hfactor
  apply hcomm_ne
  rw [hPq (Eb (Ea s)), hPq (Ea (Eb s)), hq_eq]

theorem nonzero_commutator_forces_nonabelian_quotient_and_hodge_floor
    {X Q : Type*} (q : X → Q) (P : X → ℝ) (Ea Eb : X → X) (s : X)
    (hfactor : ∃ Pq : Q → ℝ, ∀ x, P x = Pq (q x))
    (hcomm_ne : editCommutator P Ea Eb s ≠ 0) :
    q (Eb (Ea s)) ≠ q (Ea (Eb s)) ∧
    0 < (editCommutator P Ea Eb s) ^ 2 / 4 := by
  have hne : P (Eb (Ea s)) ≠ P (Ea (Eb s)) := by
    unfold editCommutator at hcomm_ne
    exact sub_ne_zero.mp hcomm_ne
  exact ⟨nonzero_edit_commutator_rules_out_commuting_quotient q P Ea Eb s hfactor hne,
    by positivity⟩

theorem equivariant_execProgram_commutes {G X : Type*} [Monoid G] [MulAction G X]
    (opsX : List (TopoOp X))
    (heq : ∀ (i : Fin opsX.length) (g : G) (x : X), (opsX[i]) (g • x) = g • (opsX[i]) x)
    (prog : List (Fin opsX.length)) (g : G) (x₀ : X) :
    execProgram opsX prog (g • x₀) = g • execProgram opsX prog x₀ := by
  induction prog generalizing x₀ with
  | nil => rfl
  | cons idx rest ih =>
    unfold execProgram
    simp only [List.foldl_cons]
    rw [heq idx g x₀]
    exact ih ((opsX[idx]) x₀)

theorem equivariant_program_replay_on_orbit {G X Q : Type*} [Monoid G] [MulAction G X] [MulAction G Q]
    (q : X → Q) (opsX : List (TopoOp X))
    (hq : ∀ (g : G) (x : X), q (g • x) = g • q x)
    (heq : ∀ (i : Fin opsX.length) (g : G) (x : X), (opsX[i]) (g • x) = g • (opsX[i]) x)
    (prog : List (Fin opsX.length)) (g : G) (x₀ : X) :
    q (execProgram opsX prog (g • x₀)) = g • q (execProgram opsX prog x₀) := by
  rw [equivariant_execProgram_commutes opsX heq prog g x₀, hq]

theorem equivariant_dual_invariant_lifts_to_orbit {G X : Type*} [Group G] [MulAction G X]
    (ops : Set (TopoOp X))
    (heq : ∀ f ∈ ops, ∀ (g : G) (x : X), f (g • x) = g • f x)
    (g : G) (x₀ x_t : X)
    (hunreach : ¬ ProgramReachable ops x₀ x_t) :
    ¬ ProgramReachable ops (g • x₀) (g • x_t) := by
  intro hreach
  have hinv : ∀ f ∈ ops, Preserves (fun x : X => ProgramReachable ops x₀ (g⁻¹ • x)) f := by
    intro f hf x hx
    rw [← heq f hf g⁻¹ x]
    exact Relation.ReflTransGen.tail hx ⟨f, hf, rfl⟩
  have h0 : ProgramReachable ops x₀ (g⁻¹ • (g • x₀)) := by
    rw [inv_smul_smul]; exact Relation.ReflTransGen.refl
  have hbad := invariant_blocks_program_reachability ops
    (fun x : X => ProgramReachable ops x₀ (g⁻¹ • x)) hinv hreach h0
  rw [inv_smul_smul] at hbad
  exact hunreach hbad

theorem linear_nullspace_exact_quotient {E F : Type*}
    [AddCommGroup E] [Module ℝ E] [AddCommGroup F] [Module ℝ F]
    (W : E →ₗ[ℝ] F) (x δ : E) (hker : W δ = 0) :
    W (x + δ) = W x := by
  rw [map_add, hker, add_zero]

theorem approx_equivariant_margin_preserves_argmax {G X V : Type*}
    [Monoid G] [MulAction G X] [MulAction G V]
    (score : X → V → ℝ) (g : G) (x : X) (win : V) (δ_sym : ℝ)
    (hbij : Function.Bijective (fun v : V => g • v))
    (hsym : ∀ v : V, |score (g • x) (g • v) - score x v| ≤ δ_sym)
    (hguard : ∀ v : V, v ≠ win → 2 * δ_sym < score x win - score x v) :
    ∀ w : V, w ≠ g • win → score (g • x) w < score (g • x) (g • win) := by
  intro w hw
  obtain ⟨v, rfl⟩ := hbij.2 w
  have hv : v ≠ win := fun h => hw (congrArg (fun u => g • u) h)
  have hg := hguard v hv
  have h1 := (abs_le.mp (hsym win)).1
  have h2 := (abs_le.mp (hsym v)).2
  linarith

/-- One automatic Moore / CEGAR quotient refinement step adjoining next-op images under `ops`. -/
def cegarRefineStep {X Q : Type*} (ops : List (X → X)) (q : X → Q) (x : X) : Q × List Q :=
  (q x, ops.map (fun f => q (f x)))

theorem cegar_refine_strictly_splits_leakage {X Q : Type*}
    (ops : List (X → X)) (q : X → Q) (x₁ x₂ : X)
    (f : X → X) (hf : f ∈ ops) (hsplit : q (f x₁) ≠ q (f x₂)) :
    cegarRefineStep ops q x₁ ≠ cegarRefineStep ops q x₂ := by
  intro heq
  have hmap : ops.map (fun g => q (g x₁)) = ops.map (fun g => q (g x₂)) :=
    congrArg Prod.snd heq
  obtain ⟨i, hi, rfl⟩ := List.mem_iff_getElem.mp hf
  have hget := congrArg (fun l => l[i]?) hmap
  simp only [List.getElem?_map, List.getElem?_eq_getElem hi, Option.map_some, Option.some.injEq] at hget
  exact hsplit hget

theorem cegar_stable_iff_congruence {X Q : Type*}
    (ops : List (X → X)) (q : X → Q) :
    (∀ x₁ x₂ : X, q x₁ = q x₂ → cegarRefineStep ops q x₁ = cegarRefineStep ops q x₂) ↔
      (∀ f ∈ ops, ∀ x₁ x₂ : X, q x₁ = q x₂ → q (f x₁) = q (f x₂)) := by
  constructor
  · intro hstab f hf x₁ x₂ hq
    by_contra hne
    exact cegar_refine_strictly_splits_leakage ops q x₁ x₂ f hf hne (hstab x₁ x₂ hq)
  · intro hcong x₁ x₂ hq
    unfold cegarRefineStep
    refine Prod.ext hq ?_
    exact List.map_congr_left fun f hf => hcong f hf x₁ x₂ hq

theorem cegar_preserves_finer_congruence {X Q R : Type*}
    (ops : List (X → X)) (q : X → Q) (r : X → R)
    (href : ∀ x₁ x₂, r x₁ = r x₂ → q x₁ = q x₂)
    (hcong : ∀ f ∈ ops, ∀ x₁ x₂, r x₁ = r x₂ → r (f x₁) = r (f x₂)) :
    ∀ x₁ x₂, r x₁ = r x₂ → cegarRefineStep ops q x₁ = cegarRefineStep ops q x₂ := by
  intro x₁ x₂ hr
  unfold cegarRefineStep
  refine Prod.ext (href x₁ x₂ hr) ?_
  exact List.map_congr_left fun f hf => href (f x₁) (f x₂) (hcong f hf x₁ x₂ hr)

end MultiChartAtlasesAndEquivariantCEGAR

end StandaloneProofs.FloatingPointVerification.GaugeBreakingQuantizationReversalAndMixedPrecisionRuntime
