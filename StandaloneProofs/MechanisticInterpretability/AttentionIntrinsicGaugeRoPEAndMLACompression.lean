import Mathlib

/-!
# Attention Intrinsic Gauge, RoPE Commutant & Context-Scaling Distortion, MLA Latent Compression, and BOS Sink vs. RoPE Lag Dichotomy

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
of the exact algebraic, geometric, and cohomological invariants of softmax attention, Rotary Position
Embeddings (`RoPE`), Multi-Head Latent Attention (`MLA`), Grouped-Query Attention (`GQA`), and
zero-value attention sinks:

1. **Part I — Attention Intrinsic Interaction, `GL(d_k)` Gauge, 4-Cycle Collapse & Sink Ray Invariance:**
   - Exact row-softmax shift equivalence (`rowSoftmax_eq_iff`, `rowSoftmax_eq_iff_rowCenter_eq`).
   - Doubly-centered log-attention intrinsic interaction `C(A) = P_Q (log A) P_K = P_Q L P_K`
     (`intrinsicInteraction_eq_centered_logits`), shift/sink invariance
     (`intrinsicInteraction_shift_invariant`), and `GL(d_k)` `QK` gauge invariance
     (`qkLogits_gl_gauge_invariant`, `intrinsicInteraction_qk_gl_gauge_invariant`).
   - 2×2 log-attention 4-cycle identity (`log_rowSoftmax_fourCorner_eq`), discrete Hodge square
     exactness and tight `L²` floor `(fourCorner L)² / 4` (`log_rowSoftmax_squareCycle_eq`,
     `log_rowSoftmax_square_exact_iff`, `log_rowSoftmax_square_l2_lower`), and the complete 5-way
     rank-1 collapse equivalence (`rankOne_collapse_tfae`,
     `rankOne_collapse_iff_intrinsicInteraction_zero`).
   - Zero-value attention-sink radial ray preservation (`sink_mass_in_open_unit`,
     `sink_real_weight_scaled`, `sink_log_ratio_invariant`, `sink_output_radial_scaling`,
     `sink_linear_readout_sign_iff`, `sink_singleton_matches_kernel`).

2. **Part II — RoPE Conformal Commutant Collapse (`G_RoPE ≅ (ℂˣ)^m`) & Multi-Axis `ComRoPE`:**
   - 2×2 rotation Cayley–Hamilton identity `rot2_sq`, conformal commutant characterization
     `rot2_commutant_iff`, and distinct-cosine intertwiner vanishing `rot2_intertwiner_zero`.
   - Distinct-frequency block-conformal collapse (`rope_commutant_block_conformal`,
     `ropeCommutantLinearEquiv`, `ropeCommutant_finrank`: `4m² → 2m` real DoFs) and exact
     multiplicative group isomorphism `(Fin m → ℂˣ) ≃* ropeCommutantUnits θ`
     (`ropeCommutantUnitsEquiv`).
   - Relative-offset orthogonal homomorphism equivalence (`relative_offset_iff_mul_transpose`,
     `relative_offset_iff_orth_hom`), multi-axis `ComRoPE` commutativity equivalence
     (`comrope_two_axis_iff_commute`), and standard multi-plane RoPE inhabitant
     (`ropeMatrix_relative_offset`).

3. **Part III — Exact RoPE Relative-Lag Fourier Algebra & Context-Scaling (`YaRN` vs. `PI`) Distortion:**
   - Exact trigonometric Fourier series in relative lag `Δp = p_q - p_k`
     (`rope_lag_fourier_cosine_sine_expansion`), `SO(2)` planar gauge invariance and
     Brahmagupta–Fibonacci Parseval conservation (`rope_fourier_amplitudes_rot2_gauge_invariant`),
     and lag-0 vs. lag-1 induction separation witness
     (`lag0_vs_lag1_fourier_induction_separation_witness`).
   - Sharp unit-constant frequency-warp chord distortion bound
     `|K_{ω̃}(Δp) - K_ω(Δp)| ≤ ∑_r ‖q_r‖₂ ‖k_r‖₂ · min(2, |Δp| · |ω̃_r - ω_r|)`
     (`rope_frequency_warp_lag_logit_distortion_bound`), exact zero distortion on preserved
     high-frequency `YaRN` planes (`yarn_high_freq_planes_exact_lag_invariance`), explicit `2×`
     Position Interpolation lag-1 destruction witness (`pi_destroys_lag1_induction_plane_witness`),
     and signed two-hop lag-contrast biclustering (`signed_two_hop_lag_contrast_biclustering_exact`).

4. **Part IV — Multi-Head Latent Attention (`MLA`) Absorption, Decoupled-RoPE Obstruction, `GQA` Wreath Symmetry & `H¹` Bottleneck Cap:**
   - Zero-approximation inference-time key and value weight absorption
     (`mla_key_weight_absorption`, `mla_key_matrix_absorption`, `mla_value_weight_absorption`,
     `mla_multihead_value_absorption`, `mla_multihead_absorption_residual_zero`).
   - Algebraic necessity of Decoupled RoPE: pushing relative RoPE past `W_UK` forces `W_UK` into
     the `2m`-DoF block-conformal commutant (`coupled_rope_commutant_obstruction_iff`), with an
     explicit 2-plane frequency-mixing impossibility witness
     (`coupled_rope_frequency_mixing_impossible`) and exact `[NoPE ‖ RoPE]` restoration
     (`decoupled_rope_exact_absorption`).
   - Shared-latent `GL(d_c)` invariance across logits, softmax, intrinsic interaction, Hodge
     oscillation, and Birkhoff–Dobrushin contraction (`mla_shared_latent_gl_invariant`,
     `mla_shared_latent_logits_and_hodge_invariant`, `mla_shared_latent_multihead_out_invariant`,
     `mla_per_head_qk_gl_invariant`), balanced-Gram Frobenius optimality
     (`mla_shared_latent_balanced_gram_iff`), `GQA` continuous gauge & wreath-product permutation
     symmetry (`gqa_continuous_gauge_invariant`, `gqa_wreath_group_card`,
     `gqa_wreath_permutation_invariant`), and shared-`d_c` effective rank & cellular-sheaf `H¹`
     obstruction survival (`mla_total_ov_finrank_le`, `mla_sheaf_cohomology_change_le`,
     `mla_sheaf_H1_obstruction_survives`).

5. **Part V — BOS Attention-Sink Primacy vs. RoPE Half-Angle Lag Dichotomy & Compression Bridge:**
   - Exact RoPE self-dot half-angle lag penalty `⟨R(p_q) q, R(p_k) q⟩ = ‖q‖² - δ`
     (`ropeMatrix_self_dot_eq_sub_lagPenalty`, `ropeLagPenalty_eq_zero_iff`,
     `ropeLagPenalty_pos_iff`).
   - Exact invariance of conditional needle mass and post-softmax binary Product-of-Experts to the
     BOS sink logit `b₀` (`primacy_sink_conditional_needle_eq_contextBudget`,
     `primacy_sink_conditional_poe_eq_postSoftmaxPoEBudget`,
     `primacy_sink_needle_distractor_log_odds_eq`) versus strict RoPE-lag degradation, hard sink
     ceiling `(1 + s)⁻¹` (`sinkRopeCascadedBudget_lt_of_ge_ceiling`), and factorized horizon tax
     (`sinkRopeCascadedHorizon_factorization`).
   - Decoupled `1 + r_c` sink-anchor + MLA + RoPE exact compression
     (`sink_mla_rope_decoupled_compression_exact`, `sink_mla_rope_self_match_lag_split`) versus
     pure coupled RoPE sink impossibility via a 3-point cosine recurrence and Cesàro boundedness
     (`rot2_three_point_recurrence`, `rot2_const_three_point_zero`,
     `self_dot_rope_const_two_point_zero`, `coupled_rope_all_offsets_const_zero`,
     `pure_coupled_rope_witness_no_nonzero_sink`).

## Prior Art & Attribution
- **Attention Lipschitz Geometry, Grouped-Query Attention & Attention Sinks:**
  - **Hyunjik Kim, George Papamakarios & Andriy Mnih**, "The Lipschitz Constant of Self-Attention,"
    *ICML 2021* (Lipschitz and Jacobian geometry of dot-product softmax attention).
  - **Joshua Ainslie, James Lee-Thorp, Michiel de Jong, Yury Zemlyanskiy, Federico Lebrón & Sumit
    Sanghai**, "GQA: Training Generalized Multi-Query Transformer Models from Multi-Head
    Checkpoints," *EMNLP 2023* (Grouped-Query Attention).
  - **Guangxuan Xiao, Yuandong Tian, Beidi Chen, Song Han & Mike Lewis**, "Efficient Streaming
    Language Models with Attention Sinks," *ICLR 2024* (zero-value attention sink phenomenon).
  - **Garrett Birkhoff** (1957), **Eberhard Hopf** (1963), and **Eugene Seneta** (projective /
    Dobrushin TV contraction for positive matrices).
- **Rotary Position Embeddings (`RoPE`), `ComRoPE` & Context-Window Scaling (`PI`, `YaRN`):**
  - **Jianlin Su, Murtadha Ahmed, Yu Lu, Shengfeng Pan, Wen Bo & Yunfeng Liu**, "RoFormer: Enhanced
    Transformer with Rotary Position Embedding," *Neurocomputing* 568:127063, 2024
    (arXiv:2104.09864, 2021).
  - **Shouyuan Chen, Sherman Wong, Liangjian Chen & Yuandong Tian**, "Extending Context Window of
    Large Language Models via Positional Interpolation," arXiv:2306.15595, 2023 (Position
    Interpolation, PI).
  - **Bowen Peng, Jeffrey Quesnelle, Honglu Fan & Enrico Shippole**, "YaRN: Efficient Context
    Window Extension of Large Language Models," *ICLR 2024* (piecewise high-frequency preservation).
  - **Hao Yu, Tangyu Jiang, Shuning Jia, Shannan Yan, Shunning Liu, Haolong Qian, Guanghao Li,
    Shuting Dong & Chun Yuan**, "ComRoPE: Scalable and Robust Rotary Position Embedding
    Parameterized by Trainable Commuting Angle Matrices," *CVPR 2025*.
- **Multi-Head Latent Attention (`MLA`) & Decoupled RoPE:**
  - **DeepSeek-AI**, "DeepSeek-V2: A Strong, Economical, and Efficient Mixture-of-Experts Language
    Model," arXiv:2405.04434, 2024 (Multi-Head Latent Attention, inference-time KV weight
    absorption, and Decoupled RoPE).
- **Provenance:** Combines **Mechanization of Known Theorem**, **Conditional Reduction /
  Cross-Domain Bridge**, and **Exact Sharpening / Boundary Counterexample** (5-way rank-1 collapse
  TFAE, exact `(ℂˣ)^m` RoPE commutant collapse and `ComRoPE` commutativity `iff`, unit-constant
  chord distortion bound with `PI` destruction witness, algebraic necessity of Decoupled RoPE for
  MLA absorption, 3-point cosine-recurrence impossibility of pure coupled-RoPE sinks, and exact
  BOS-sink vs. RoPE-lag horizon factorization).

## Scope & Non-Claims
- `ropeCommutantUnitsEquiv` and `coupled_rope_commutant_obstruction_iff` strictly require
  `sin (θ a) ≠ 0` and pairwise distinct cosines `cos (θ a) ≠ cos (θ b)` (`a ≠ b`); colliding
  rotary frequencies admit strictly larger off-diagonal intertwiners.
- `signed_two_hop_lag_contrast_biclustering_exact` assumes clean block-separated lag-0 versus lag-1
  subcircuits; arbitrary mixed-role real layers do not automatically factor into pure disjoint
  blocks.
- The BOS-sink radial scaling results (`sink_output_radial_scaling`, `sink_linear_readout_sign_iff`)
  require a strictly zero-value sink (`v(none) = 0`) and homogeneous linear readout; nonzero sink
  value vectors add a translation term rather than a pure radial rescaling.
- The BOS-sink vs. RoPE-lag dichotomy (`sinkRopeCascadedBudget`, `sinkRopeCascadedHorizon`,
  `postSoftmaxPoEBudget`) analyzes idealized uniform-distractor and scalar distractor-filtering
  (`ρ_i > 0`) attention-dilution regimes rather than full multi-token semantic interference.
- All results are pure algebraic/analytic theorems over arbitrary finite dimensions and symbolic
  parameters; no empirical model weights or training dynamics are claimed.
-/

set_option autoImplicit false

namespace StandaloneProofs.MechanisticInterpretability.AttentionIntrinsicGaugeRoPEAndMLACompression

open scoped BigOperators Matrix
open Finset Matrix

/-! ## Part 0: Self-Contained Auxiliary Primitives (Discrete 4-Cycle Hodge, Balanced-Gram Frobenius & Cellular Sheaf Rank Bounds) -/

section AuxiliaryPrimitives

/-! ### 0.1 Directed Graphs, Oriented Walks & 2×2 Square 4-Cycle Exactness -/

/-- A directed multigraph with vertex type `V`, edge type `E`, and incidence maps `src`, `tgt`. -/
structure DirGraph (V E : Type*) where
  src : E → V
  tgt : E → V

/-- Discrete 0-to-1 coboundary (graph gradient): `(d0 G φ)(e) = φ(tgt e) - φ(src e)`. -/
def d0 {V E : Type*} (G : DirGraph V E) (φ : V → ℝ) (e : E) : ℝ :=
  φ (G.tgt e) - φ (G.src e)

/-- A 1-cochain `ω : E → ℝ` is exact if it is the coboundary of some 0-cochain `φ : V → ℝ`. -/
def IsExact {V E : Type*} (G : DirGraph V E) (ω : E → ℝ) : Prop :=
  ∃ φ : V → ℝ, ω = d0 G φ

/-- Start vertex of an oriented step `(e, dir)`. -/
def stepStart {V E : Type*} (G : DirGraph V E) (s : E × Bool) : V :=
  if s.2 then G.src s.1 else G.tgt s.1

/-- End vertex of an oriented step `(e, dir)`. -/
def stepEnd {V E : Type*} (G : DirGraph V E) (s : E × Bool) : V :=
  if s.2 then G.tgt s.1 else G.src s.1

/-- Signed evaluation of a 1-cochain `ω` on an oriented step. -/
def stepEval {E : Type*} (ω : E → ℝ) (s : E × Bool) : ℝ :=
  if s.2 then ω s.1 else -ω s.1

theorem stepEval_d0 {V E : Type*} (G : DirGraph V E) (φ : V → ℝ) (s : E × Bool) :
    stepEval (d0 G φ) s = φ (stepEnd G s) - φ (stepStart G s) := by
  cases h : s.2 <;> simp [stepEval, stepStart, stepEnd, d0, h]

/-- `IsWalk G u v w` holds when the list of oriented steps `w` forms a walk from `u` to `v`. -/
def IsWalk {V E : Type*} (G : DirGraph V E) : V → V → List (E × Bool) → Prop
  | u, v, [] => u = v
  | u, v, s :: ws => stepStart G s = u ∧ IsWalk G (stepEnd G s) v ws

/-- Line integral / circulation `∮_w ω` of a 1-cochain `ω` along a walk `w`. -/
def walkSum {E : Type*} (ω : E → ℝ) : List (E × Bool) → ℝ
  | [] => 0
  | s :: ws => stepEval ω s + walkSum ω ws

theorem walkSum_d0 {V E : Type*} (G : DirGraph V E) (φ : V → ℝ) {u v : V}
    {w : List (E × Bool)} (hw : IsWalk G u v w) :
    walkSum (d0 G φ) w = φ v - φ u := by
  induction w generalizing u with
  | nil =>
    cases hw
    simp [walkSum]
  | cons s ws ih =>
    rcases hw with ⟨hs, hws⟩
    rw [walkSum, stepEval_d0, hs, ih hws]
    ring

theorem exact_cycleSum_zero {V E : Type*} (G : DirGraph V E) {ω : E → ℝ} (hex : IsExact G ω)
    {u : V} {γ : List (E × Bool)} (hγ : IsWalk G u u γ) :
    walkSum ω γ = 0 := by
  rcases hex with ⟨φ, rfl⟩
  rw [walkSum_d0 G φ hγ, sub_self]

/-- The directed 4-cycle graph on the `2 × 2` square:
`0 : (0,0) → (0,1)`, `1 : (0,1) → (1,1)`, `2 : (1,1) → (1,0)`, `3 : (1,0) → (0,0)`. -/
def squareGraph : DirGraph (Fin 2 × Fin 2) (Fin 4) where
  src
    | ⟨0, _⟩ => (0, 0)
    | ⟨1, _⟩ => (0, 1)
    | ⟨2, _⟩ => (1, 1)
    | ⟨3, _⟩ => (1, 0)
  tgt
    | ⟨0, _⟩ => (0, 1)
    | ⟨1, _⟩ => (1, 1)
    | ⟨2, _⟩ => (1, 0)
    | ⟨3, _⟩ => (0, 0)

/-- The canonical closed 4-cycle `(0,0) → (0,1) → (1,1) → (1,0) → (0,0)`. -/
def squareCycle : List (Fin 4 × Bool) :=
  [(0, true), (1, true), (2, true), (3, true)]

theorem squareCycle_isWalk : IsWalk squareGraph (0, 0) (0, 0) squareCycle := by
  refine ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- Alternating 1-cochain on the `2 × 2` square 4-cycle induced by `h : Fin 2 → Fin 2 → ℝ`. -/
def squareCochain (h : Fin 2 → Fin 2 → ℝ) : Fin 4 → ℝ
  | ⟨0, _⟩ => h 0 0
  | ⟨1, _⟩ => -h 0 1
  | ⟨2, _⟩ => h 1 1
  | ⟨3, _⟩ => -h 1 0

theorem squareCycle_residue_eq_four_corner (h : Fin 2 → Fin 2 → ℝ) :
    walkSum (squareCochain h) squareCycle = h 1 1 - h 0 1 - h 1 0 + h 0 0 := by
  simp only [squareCycle, walkSum, stepEval, ↓reduceIte, squareCochain]
  ring

/-- Explicit 0-cochain potential witnessing exactness of every additive four-corner field. -/
def additiveSquarePotential (l r : Fin 2 → ℝ) : Fin 2 × Fin 2 → ℝ
  | (0, 0) => 0
  | (0, 1) => l 0 + r 0
  | (1, 1) => r 0 - r 1
  | (1, 0) => l 1 + r 0

theorem additive_squareCochain_eq_d0 (l r : Fin 2 → ℝ) :
    squareCochain (fun i j => l i + r j) = d0 squareGraph (additiveSquarePotential l r) := by
  funext e
  fin_cases e <;> simp [squareCochain, d0, squareGraph, additiveSquarePotential] <;> ring

theorem additive_squareCochain_exact (l r : Fin 2 → ℝ) :
    IsExact squareGraph (squareCochain (fun i j => l i + r j)) :=
  ⟨additiveSquarePotential l r, additive_squareCochain_eq_d0 l r⟩

/-- Exact characterization on the `2 × 2` square: `h` is additive iff its alternating 4-cycle
cochain is exact iff its 4-cycle residue vanishes. -/
theorem square_additive_iff_exact_iff_zero_residue (h : Fin 2 → Fin 2 → ℝ) :
    ((∃ l r : Fin 2 → ℝ, ∀ i j, h i j = l i + r j) ↔
      IsExact squareGraph (squareCochain h)) ∧
    (IsExact squareGraph (squareCochain h) ↔ h 1 1 - h 0 1 - h 1 0 + h 0 0 = 0) := by
  have h1 : (∃ l r : Fin 2 → ℝ, ∀ i j, h i j = l i + r j) →
      IsExact squareGraph (squareCochain h) := by
    rintro ⟨l, r, hlr⟩
    have heq : h = fun i j => l i + r j := by funext i j; exact hlr i j
    rw [heq]
    exact additive_squareCochain_exact l r
  have h2 : IsExact squareGraph (squareCochain h) →
      h 1 1 - h 0 1 - h 1 0 + h 0 0 = 0 := by
    intro hex
    rw [← squareCycle_residue_eq_four_corner h]
    exact exact_cycleSum_zero squareGraph hex squareCycle_isWalk
  have h3 : h 1 1 - h 0 1 - h 1 0 + h 0 0 = 0 →
      ∃ l r : Fin 2 → ℝ, ∀ i j, h i j = l i + r j := by
    intro hz
    refine ⟨fun i => if i = 0 then h 0 0 else h 1 0,
      fun j => if j = 0 then 0 else h 0 1 - h 0 0, ?_⟩
    intro i j
    fin_cases i <;> fin_cases j <;> (simp; try linarith)
  exact ⟨⟨h1, fun hex => h3 (h2 hex)⟩, ⟨h2, fun hz => h1 (h3 hz)⟩⟩

/-- Quantitative Hodge `L²` obstruction on the `2 × 2` square: any additive approximation
`l i + r j` to `h` incurs total squared error at least `(h 1 1 - h 0 1 - h 1 0 + h 0 0)² / 4`. -/
theorem squareCochain_min_l2_lower (h : Fin 2 → Fin 2 → ℝ) (l r : Fin 2 → ℝ) :
    (h 1 1 - h 0 1 - h 1 0 + h 0 0) ^ 2 / 4 ≤
      (h 0 0 - (l 0 + r 0)) ^ 2 + (h 0 1 - (l 0 + r 1)) ^ 2 +
      (h 1 0 - (l 1 + r 0)) ^ 2 + (h 1 1 - (l 1 + r 1)) ^ 2 := by
  set e00 := h 0 0 - (l 0 + r 0)
  set e01 := h 0 1 - (l 0 + r 1)
  set e10 := h 1 0 - (l 1 + r 0)
  set e11 := h 1 1 - (l 1 + r 1)
  have hres : h 1 1 - h 0 1 - h 1 0 + h 0 0 = e00 - e01 - e10 + e11 := by
    dsimp only [e00, e01, e10, e11]; ring
  rw [hres]
  nlinarith [sq_nonneg (e00 + e01), sq_nonneg (e00 + e10), sq_nonneg (e00 - e11),
    sq_nonneg (e01 - e10), sq_nonneg (e01 + e11), sq_nonneg (e10 + e11)]

/-! ### 0.2 Squared Frobenius Norm & Balanced-Gram `GL(r)` Optimality -/

/-- Squared Frobenius norm of a real finite matrix: `‖M‖_F² = ∑ i, ∑ j, (M i j)²`. -/
def frobSq {p q : ℕ} (M : Matrix (Fin p) (Fin q) ℝ) : ℝ :=
  ∑ i : Fin p, ∑ j : Fin q, (M i j) ^ 2

/-- Combined two-factor Frobenius penalty `‖B‖_F² + ‖A‖_F²`. -/
def factorFrobCost {m r n : ℕ} (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) : ℝ :=
  frobSq B + frobSq A

theorem frobSq_nonneg {p q : ℕ} (M : Matrix (Fin p) (Fin q) ℝ) : 0 ≤ frobSq M :=
  Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => sq_nonneg _

theorem frobSq_transpose {p q : ℕ} (M : Matrix (Fin p) (Fin q) ℝ) :
    frobSq M.transpose = frobSq M := by
  unfold frobSq; rw [Finset.sum_comm]; rfl

theorem frobSq_eq_trace_mul_transpose {p q : ℕ} (M : Matrix (Fin p) (Fin q) ℝ) :
    frobSq M = (M * M.transpose).trace := by
  unfold frobSq
  simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, Matrix.transpose_apply]
  exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring

theorem frobSq_eq_trace_transpose_mul {p q : ℕ} (M : Matrix (Fin p) (Fin q) ℝ) :
    frobSq M = (M.transpose * M).trace := by
  rw [frobSq_eq_trace_mul_transpose, Matrix.trace_mul_comm]

private theorem frobSq_mul_right_trace {m r : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (M : Matrix (Fin r) (Fin r) ℝ) :
    frobSq (B * M) = ((B.transpose * B) * (M * M.transpose)).trace := by
  rw [frobSq_eq_trace_transpose_mul, Matrix.transpose_mul, Matrix.mul_assoc,
    Matrix.trace_mul_comm M.transpose]
  simp only [Matrix.mul_assoc]

private theorem balanced_gram_surplus_identity {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (hbal : B.transpose * B = A * A.transpose)
    (G : (Matrix (Fin r) (Fin r) ℝ)ˣ) :
    factorFrobCost (B * G.val) (G.inv * A) =
      factorFrobCost B A + frobSq (B * (G.val - G.inv.transpose)) := by
  have h1 := frobSq_mul_right_trace B G.val
  have h3 := frobSq_mul_right_trace B (G.val - G.inv.transpose)
  have h2 : frobSq (G.inv * A) = ((B.transpose * B) * (G.inv.transpose * G.inv)).trace := by
    rw [← frobSq_transpose (G.inv * A), Matrix.transpose_mul, frobSq_mul_right_trace,
      Matrix.transpose_transpose, Matrix.transpose_transpose, ← hbal]
  have hfac : (G.val - G.inv.transpose) * (G.val - G.inv.transpose).transpose =
      G.val * G.val.transpose + G.inv.transpose * G.inv - (1 + 1) := by
    have hgt : G.inv.transpose * G.val.transpose = 1 := by
      rw [← Matrix.transpose_mul, G.val_inv, Matrix.transpose_one]
    rw [Matrix.transpose_sub, Matrix.transpose_transpose, Matrix.sub_mul, Matrix.mul_sub,
      Matrix.mul_sub, G.val_inv, hgt]
    abel
  have htr : ((B.transpose * B) * (G.val * G.val.transpose + G.inv.transpose * G.inv - (1 + 1))).trace =
      ((B.transpose * B) * (G.val * G.val.transpose)).trace +
      ((B.transpose * B) * (G.inv.transpose * G.inv)).trace -
      ((B.transpose * B).trace + (B.transpose * B).trace) := by
    rw [Matrix.mul_sub, Matrix.mul_add, Matrix.mul_add, Matrix.mul_one,
      Matrix.trace_sub, Matrix.trace_add, Matrix.trace_add]
  have hcost : factorFrobCost B A = (B.transpose * B).trace + (B.transpose * B).trace := by
    unfold factorFrobCost
    rw [frobSq_eq_trace_transpose_mul B, frobSq_eq_trace_mul_transpose A, ← hbal]
  unfold factorFrobCost at hcost ⊢; rw [h1, h2, h3, hfac, htr]; linarith

private theorem single_mul_single_eq_zero {r : ℕ} {i j : Fin r} (hij : i ≠ j) :
    Matrix.single i j (1 : ℝ) * Matrix.single i j (1 : ℝ) = 0 := by
  ext a b
  simp only [Matrix.mul_apply, Matrix.single, Matrix.of_apply, Matrix.zero_apply]
  refine Finset.sum_eq_zero fun k _ => ?_
  by_cases h1 : i = a ∧ j = k
  · have hk : i ≠ k := h1.2 ▸ hij
    simp [hk]
  · simp [h1]

private def shearUnit {r : ℕ} {i j : Fin r} (hij : i ≠ j) (t : ℝ) :
    (Matrix (Fin r) (Fin r) ℝ)ˣ where
  val := 1 + t • Matrix.single i j (1 : ℝ)
  inv := 1 - t • Matrix.single i j (1 : ℝ)
  val_inv := by
    let E : Matrix (Fin r) (Fin r) ℝ := Matrix.single i j (1 : ℝ)
    have hsq : E * E = 0 := single_mul_single_eq_zero hij
    change (1 + t • E) * (1 - t • E) = 1
    simp only [Matrix.mul_sub, Matrix.add_mul, Matrix.one_mul, Matrix.mul_one,
      Matrix.smul_mul, Matrix.mul_smul, hsq, smul_zero, add_zero, add_sub_cancel_right]
  inv_val := by
    let E : Matrix (Fin r) (Fin r) ℝ := Matrix.single i j (1 : ℝ)
    have hsq : E * E = 0 := single_mul_single_eq_zero hij
    change (1 - t • E) * (1 + t • E) = 1
    simp only [Matrix.mul_add, Matrix.sub_mul, Matrix.one_mul, Matrix.mul_one,
      Matrix.smul_mul, Matrix.mul_smul, hsq, smul_zero, sub_zero, sub_add_cancel]

private noncomputable def diagScaleUnit {r : ℕ} (i : Fin r) (c : ℝ) (hc : c ≠ 0) :
    (Matrix (Fin r) (Fin r) ℝ)ˣ where
  val := Matrix.diagonal (fun k => if k = i then c else 1)
  inv := Matrix.diagonal (fun k => if k = i then c⁻¹ else 1)
  val_inv := by
    rw [Matrix.diagonal_mul_diagonal]
    have hfun : (fun k : Fin r => (if k = i then c else 1) * (if k = i then c⁻¹ else 1)) = fun _ => 1 :=
      funext fun k => by by_cases hk : k = i <;> simp [hk, mul_inv_cancel₀ hc]
    rw [hfun, Matrix.diagonal_one]
  inv_val := by
    rw [Matrix.diagonal_mul_diagonal]
    have hfun : (fun k : Fin r => (if k = i then c⁻¹ else 1) * (if k = i then c else 1)) = fun _ => 1 :=
      funext fun k => by by_cases hk : k = i <;> simp [hk, inv_mul_cancel₀ hc]
    rw [hfun, Matrix.diagonal_one]

private theorem linear_term_zero_of_quad_nonneg {α β : ℝ}
    (h : ∀ t : ℝ, 0 ≤ α * t ^ 2 + β * t) : β = 0 := by
  by_contra hne
  have hpos : 0 < |α| + 1 := by positivity
  have h1 := h (-(β / (2 * (|α| + 1))))
  have hbound : α * (-(β / (2 * (|α| + 1)))) ^ 2 ≤ (|α| + 1) * (β / (2 * (|α| + 1))) ^ 2 := by
    rw [show (-(β / (2 * (|α| + 1)))) ^ 2 = (β / (2 * (|α| + 1))) ^ 2 by ring]
    exact mul_le_mul_of_nonneg_right (by linarith [le_abs_self α]) (sq_nonneg _)
  have hcalc : (|α| + 1) * (β / (2 * (|α| + 1))) ^ 2 + β * -(β / (2 * (|α| + 1))) =
      -(β ^ 2) / (4 * (|α| + 1)) := by field_simp [hpos.ne']; ring
  have hlt : -(β ^ 2) / (4 * (|α| + 1)) < 0 :=
    div_neg_of_neg_of_pos (neg_lt_zero.mpr (sq_pos_of_ne_zero hne)) (by positivity)
  exact lt_irrefl 0 (lt_of_le_of_lt h1 (lt_of_le_of_lt (add_le_add hbound le_rfl) (hcalc ▸ hlt)))

private theorem frobSq_mul_diagScale_sub {m r : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (i : Fin r) (c : ℝ) :
    frobSq (B * Matrix.diagonal (fun k => if k = i then c else 1)) - frobSq B =
      (c ^ 2 - 1) * (B.transpose * B) i i := by
  rw [frobSq_mul_right_trace, frobSq_eq_trace_transpose_mul, Matrix.diagonal_transpose,
    Matrix.diagonal_mul_diagonal, ← Matrix.trace_sub]
  have hsub : (B.transpose * B) * Matrix.diagonal (fun k => (if k = i then c else 1) * (if k = i then c else 1)) -
      B.transpose * B = (B.transpose * B) * Matrix.diagonal (fun k => if k = i then c ^ 2 - 1 else 0) := by
    rw [show (B.transpose * B) * Matrix.diagonal (fun k => (if k = i then c else 1) * (if k = i then c else 1)) -
        B.transpose * B = (B.transpose * B) * (Matrix.diagonal (fun k => (if k = i then c else 1) * (if k = i then c else 1)) - 1) by
      rw [Matrix.mul_sub, Matrix.mul_one]]
    congr 1; ext a b
    by_cases hab : a = b
    · subst hab; by_cases hi : a = i <;> simp [hi, sq]
    · simp [hab]
  rw [hsub]
  simp only [Matrix.trace, Matrix.diag]
  rw [Finset.sum_eq_single i]
  · simp [Matrix.mul_diagonal, mul_comm]
  · intro k _ hki; simp [Matrix.mul_diagonal, hki]
  · intro hi; exact absurd (Finset.mem_univ i) hi

private theorem le_of_diag_probe {a b : ℝ} (ha : 0 ≤ a)
    (h : ∀ c : ℝ, c ≠ 0 → 0 ≤ (c ^ 2 - 1) * b + ((c⁻¹) ^ 2 - 1) * a) : b ≤ a := by
  by_contra hlt
  push Not at hlt
  have hb_pos : 0 < b := lt_of_le_of_lt ha hlt
  set u : ℝ := (b + a) / (2 * b)
  have hu_pos : 0 < u := div_pos (by linarith) (by linarith)
  have hu_lt1 : u < 1 := (div_lt_one (by linarith)).mpr (by linarith)
  let c : ℝ := Real.sqrt u
  have hc_pos : 0 < c := Real.sqrt_pos.mpr hu_pos
  have hc_sq : c ^ 2 = u := Real.sq_sqrt hu_pos.le
  have hmul : 0 ≤ c ^ 2 * ((c ^ 2 - 1) * b + ((c⁻¹) ^ 2 - 1) * a) :=
    mul_nonneg (sq_nonneg c) (h c hc_pos.ne')
  have hrew : c ^ 2 * ((c ^ 2 - 1) * b + ((c⁻¹) ^ 2 - 1) * a) = (c ^ 2 - 1) * (c ^ 2 * b - a) := by
    have hcsq_ne : c ^ 2 ≠ 0 := (sq_pos_of_pos hc_pos).ne'
    rw [inv_pow]; field_simp [hcsq_ne]; ring
  have hpos : 0 < u * b - a := by
    rw [show u * b - a = (b - a) / 2 by dsimp only [u]; field_simp [hb_pos.ne']; ring]
    linarith
  rw [hrew, hc_sq] at hmul; nlinarith only [hmul, hu_lt1, hpos]

private theorem frobSq_mul_shear_sub {m r : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (i j : Fin r) (t : ℝ) :
    frobSq (B * (1 + t • Matrix.single i j (1 : ℝ))) - frobSq B =
      (B.transpose * B) i i * t ^ 2 + 2 * (B.transpose * B) i j * t := by
  let E : Matrix (Fin r) (Fin r) ℝ := Matrix.single i j (1 : ℝ)
  have hEEt : E * E.transpose = Matrix.single i i (1 : ℝ) := by
    ext a b
    simp only [E, Matrix.mul_apply, Matrix.transpose_apply, Matrix.single, Matrix.of_apply]
    rw [Finset.sum_eq_single j]
    · by_cases hia : i = a <;> by_cases hib : i = b <;> simp [hia, hib]
    · intro k _ hkj; simp [Ne.symm hkj]
    · intro hj; exact absurd (Finset.mem_univ j) hj
  have htr_single : ∀ (M : Matrix (Fin r) (Fin r) ℝ) (p q : Fin r),
      (M * Matrix.single p q (1 : ℝ)).trace = M q p := fun M p q => by
    simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, Matrix.single, Matrix.of_apply]
    rw [Finset.sum_eq_single q]
    · rw [Finset.sum_eq_single p]
      · simp
      · intro k _ hkp; simp [Ne.symm hkp]
      · intro hp; exact absurd (Finset.mem_univ p) hp
    · intro k _ hkq; exact Finset.sum_eq_zero fun _ _ => by simp [Ne.symm hkq]
    · intro hq; exact absurd (Finset.mem_univ q) hq
  have hsym : (B.transpose * B) j i = (B.transpose * B) i j := by
    simp only [Matrix.mul_apply, Matrix.transpose_apply]
    exact Finset.sum_congr rfl fun _ _ => mul_comm _ _
  have hEt : E.transpose = Matrix.single j i (1 : ℝ) := by
    ext a b; simp only [E, Matrix.transpose_apply, Matrix.single, Matrix.of_apply]
    by_cases h1 : i = b ∧ j = a <;> simp [h1, and_comm]
  rw [frobSq_mul_right_trace, frobSq_eq_trace_transpose_mul]
  have hexp : (1 + t • E) * (1 + t • E).transpose =
      1 + t • E + t • E.transpose + (t ^ 2) • (E * E.transpose) := by
    rw [Matrix.transpose_add, Matrix.transpose_one, Matrix.transpose_smul, Matrix.add_mul,
      Matrix.mul_add, Matrix.mul_add, Matrix.one_mul, Matrix.mul_one, Matrix.smul_mul,
      Matrix.mul_smul, Matrix.one_mul, Matrix.mul_smul, smul_smul, ← sq]
    abel
  rw [hexp, Matrix.mul_add, Matrix.mul_add, Matrix.mul_add, Matrix.mul_one,
    Matrix.mul_smul, Matrix.mul_smul, Matrix.mul_smul, Matrix.trace_add, Matrix.trace_add,
    Matrix.trace_add, Matrix.trace_smul, Matrix.trace_smul, Matrix.trace_smul, smul_eq_mul,
    smul_eq_mul, smul_eq_mul, hEEt, hEt, htr_single, htr_single, htr_single, hsym]
  ring

/-- **Balanced-Gram Frobenius Optimality (`iff`):**
A matrix factorization `(B, A)` globally minimizes `‖B G‖_F² + ‖G⁻¹ A‖_F²` over all `G ∈ GL(r, ℝ)`
if and only if `Bᵀ * B = A * Aᵀ`. -/
theorem factor_optimal_iff_balanced_gram {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    B.transpose * B = A * A.transpose ↔
      ∀ G : (Matrix (Fin r) (Fin r) ℝ)ˣ,
        factorFrobCost B A ≤ factorFrobCost (B * G.val) (G.inv * A) := by
  refine ⟨fun hbal G => by
    rw [balanced_gram_surplus_identity B A hbal G]
    linarith [frobSq_nonneg (B * (G.val - G.inv.transpose))], fun hmin => ?_⟩
  ext i j
  by_cases hij : i = j
  · subst hij
    have hprobe : ∀ c : ℝ, c ≠ 0 →
        0 ≤ (c ^ 2 - 1) * (B.transpose * B) i i + ((c⁻¹) ^ 2 - 1) * (A * A.transpose) i i := fun c hc => by
      have hm := hmin (diagScaleUnit i c hc)
      have hB := frobSq_mul_diagScale_sub B i c
      have hA : frobSq ((diagScaleUnit i c hc).inv * A) - frobSq A =
          ((c⁻¹) ^ 2 - 1) * (A * A.transpose) i i := by
        rw [← frobSq_transpose ((diagScaleUnit i c hc).inv * A), ← frobSq_transpose A]
        dsimp only [diagScaleUnit]
        rw [Matrix.transpose_mul, Matrix.diagonal_transpose]
        simpa only [Matrix.transpose_transpose] using frobSq_mul_diagScale_sub A.transpose i c⁻¹
      have hdiff : factorFrobCost (B * (diagScaleUnit i c hc).val) ((diagScaleUnit i c hc).inv * A) -
          factorFrobCost B A =
          (c ^ 2 - 1) * (B.transpose * B) i i + ((c⁻¹) ^ 2 - 1) * (A * A.transpose) i i := by
        rw [← hB, ← hA]; unfold factorFrobCost diagScaleUnit; ring
      exact hdiff ▸ sub_nonneg.mpr hm
    have hb_nn : 0 ≤ (B.transpose * B) i i := by
      simp only [Matrix.mul_apply, Matrix.transpose_apply]; exact Finset.sum_nonneg fun _ _ => mul_self_nonneg _
    have ha_nn : 0 ≤ (A * A.transpose) i i := by
      simp only [Matrix.mul_apply, Matrix.transpose_apply]; exact Finset.sum_nonneg fun _ _ => mul_self_nonneg _
    have hle1 := le_of_diag_probe ha_nn hprobe
    have hle2 := le_of_diag_probe hb_nn fun c hc => by
      have hp := hprobe c⁻¹ (inv_ne_zero hc); rwa [inv_inv, add_comm] at hp
    exact le_antisymm hle1 hle2
  · have hquad : ∀ t : ℝ,
        0 ≤ ((B.transpose * B) i i + (A * A.transpose) j j) * t ^ 2 +
          (2 * ((B.transpose * B) i j - (A * A.transpose) i j)) * t := fun t => by
      have hm := hmin (shearUnit hij t)
      have hB := frobSq_mul_shear_sub B i j t
      have hEt : (Matrix.single i j (1 : ℝ)).transpose = Matrix.single j i (1 : ℝ) := by
        ext a b; simp only [Matrix.transpose_apply, Matrix.single, Matrix.of_apply]
        by_cases h1 : i = b ∧ j = a <;> simp [h1, and_comm]
      have hA : frobSq ((shearUnit hij t).inv * A) - frobSq A =
          (A * A.transpose) j j * t ^ 2 - 2 * (A * A.transpose) i j * t := by
        have hstep := frobSq_mul_shear_sub A.transpose j i (-t)
        have hsymA : (A * A.transpose) j i = (A * A.transpose) i j := by
          simp only [Matrix.mul_apply, Matrix.transpose_apply]
          exact Finset.sum_congr rfl fun _ _ => mul_comm _ _
        have hrew : ((shearUnit hij t).inv * A).transpose =
            A.transpose * (1 + (-t) • Matrix.single j i (1 : ℝ)) := by
          dsimp only [shearUnit]
          rw [Matrix.transpose_mul, Matrix.transpose_sub, Matrix.transpose_one,
            Matrix.transpose_smul, hEt, sub_eq_add_neg, neg_smul]
        rw [← frobSq_transpose ((shearUnit hij t).inv * A), ← frobSq_transpose A, hrew, hstep,
          Matrix.transpose_transpose, hsymA]
        ring
      unfold factorFrobCost at hm; dsimp only [shearUnit] at hm hA; linarith
    linarith [linear_term_zero_of_quad_nonneg hquad]

/-! ### 0.3 Cellular Sheaf Cohomology & Incremental Rank-Change Bounds -/

theorem finrank_range_factor_le {E₀ E₁ : Type*}
    [AddCommGroup E₀] [Module ℝ E₀] [AddCommGroup E₁] [Module ℝ E₁]
    {r : ℕ} (A : E₀ →ₗ[ℝ] (Fin r → ℝ)) (B : (Fin r → ℝ) →ₗ[ℝ] E₁) :
    Module.finrank ℝ (LinearMap.range (B.comp A)) ≤ r := by
  have hsub : LinearMap.range (B.comp A) ≤ LinearMap.range B := by rintro y ⟨x, rfl⟩; exact ⟨A x, rfl⟩
  have h1 := Submodule.finrank_mono hsub
  have h2 := LinearMap.finrank_range_le B
  have h3 : Module.finrank ℝ (Fin r → ℝ) = r := by simp
  omega

private theorem finrank_range_add_le {E₀ E₁ : Type*}
    [AddCommGroup E₀] [Module ℝ E₀] [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    (A B : E₀ →ₗ[ℝ] E₁) :
    Module.finrank ℝ (LinearMap.range (A + B)) ≤
      Module.finrank ℝ (LinearMap.range A) + Module.finrank ℝ (LinearMap.range B) := by
  have hsub : LinearMap.range (A + B) ≤ LinearMap.range A ⊔ LinearMap.range B := by
    rintro y ⟨x, rfl⟩
    exact Submodule.add_mem_sup ⟨x, rfl⟩ ⟨x, rfl⟩
  have h1 := Submodule.finrank_mono hsub
  have h2 := Submodule.finrank_sup_add_finrank_inf_eq (LinearMap.range A) (LinearMap.range B)
  omega

private theorem range_neg_eq {E₀ E₁ : Type*}
    [AddCommGroup E₀] [Module ℝ E₀] [AddCommGroup E₁] [Module ℝ E₁] (Δ : E₀ →ₗ[ℝ] E₁) :
    LinearMap.range (-Δ) = LinearMap.range Δ := by
  ext y
  constructor <;> (rintro ⟨x, rfl⟩; exact ⟨-x, by simp⟩)

theorem linear_rank_change_le {E₀ E₁ : Type*}
    [AddCommGroup E₀] [Module ℝ E₀] [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    (A B : E₀ →ₗ[ℝ] E₁) :
    |(Module.finrank ℝ (LinearMap.range B) : ℤ) - (Module.finrank ℝ (LinearMap.range A) : ℤ)| ≤
      (Module.finrank ℝ (LinearMap.range (B - A)) : ℤ) := by
  have h1 : Module.finrank ℝ (LinearMap.range B) ≤
      Module.finrank ℝ (LinearMap.range A) + Module.finrank ℝ (LinearMap.range (B - A)) := by
    have heq : B = A + (B - A) := (add_sub_cancel A B).symm
    conv_lhs => rw [heq]
    exact finrank_range_add_le A (B - A)
  have h2 : Module.finrank ℝ (LinearMap.range A) ≤
      Module.finrank ℝ (LinearMap.range B) + Module.finrank ℝ (LinearMap.range (B - A)) := by
    have heq : A = B + (-(B - A)) := by abel
    have hle := finrank_range_add_le B (-(B - A))
    rw [← heq, range_neg_eq] at hle
    exact hle
  rw [abs_le]
  omega

theorem linear_cokernel_rank_change_le {E₀ E₁ : Type*}
    [AddCommGroup E₀] [Module ℝ E₀]
    [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    (δ δ' : E₀ →ₗ[ℝ] E₁) :
    |(Module.finrank ℝ (E₁ ⧸ LinearMap.range δ') : ℤ) -
        (Module.finrank ℝ (E₁ ⧸ LinearMap.range δ) : ℤ)| ≤
      (Module.finrank ℝ (LinearMap.range (δ' - δ)) : ℤ) := by
  have hq := Submodule.finrank_quotient_add_finrank (LinearMap.range δ)
  have hq' := Submodule.finrank_quotient_add_finrank (LinearMap.range δ')
  have hrc := linear_rank_change_le δ δ'
  have hdiff : (Module.finrank ℝ (E₁ ⧸ LinearMap.range δ') : ℤ) -
      (Module.finrank ℝ (E₁ ⧸ LinearMap.range δ) : ℤ) =
      -((Module.finrank ℝ (LinearMap.range δ') : ℤ) -
        (Module.finrank ℝ (LinearMap.range δ) : ℤ)) := by omega
  rw [hdiff, abs_neg]
  exact hrc

theorem linear_kernel_rank_change_le {E₀ E₁ : Type*}
    [AddCommGroup E₀] [Module ℝ E₀] [FiniteDimensional ℝ E₀]
    [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    (δ δ' : E₀ →ₗ[ℝ] E₁) :
    |(Module.finrank ℝ (LinearMap.ker δ') : ℤ) -
        (Module.finrank ℝ (LinearMap.ker δ) : ℤ)| ≤
      (Module.finrank ℝ (LinearMap.range (δ' - δ)) : ℤ) := by
  have hk := LinearMap.finrank_range_add_finrank_ker δ
  have hk' := LinearMap.finrank_range_add_finrank_ker δ'
  have hrc := linear_rank_change_le δ δ'
  have hdiff : (Module.finrank ℝ (LinearMap.ker δ') : ℤ) -
      (Module.finrank ℝ (LinearMap.ker δ) : ℤ) =
      -((Module.finrank ℝ (LinearMap.range δ') : ℤ) -
        (Module.finrank ℝ (LinearMap.range δ) : ℤ)) := by omega
  rw [hdiff, abs_neg]
  exact hrc

/-- A finite-dimensional real linear-restriction cellular sheaf on a directed graph `G`. -/
structure CellularSheaf {V E : Type*} (G : DirGraph V E) where
  vDim : V → ℕ
  eDim : E → ℕ
  resSrc : ∀ e : E, (Fin (vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (eDim e) → ℝ)
  resTgt : ∀ e : E, (Fin (vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (eDim e) → ℝ)

/-- Total vertex-stalk 0-cochain Hilbert space `C⁰(G; F) = ⨁_v ℝ^{vDim v}`. -/
abbrev C0 {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G) :=
  EuclideanSpace ℝ (Σ v : V, Fin (F.vDim v))

/-- Total edge-stalk 1-cochain Hilbert space `C¹(G; F) = ⨁_e ℝ^{eDim e}`. -/
abbrev C1 {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G) :=
  EuclideanSpace ℝ (Σ e : E, Fin (F.eDim e))

/-- Local vertex stalk vector of a 0-cochain `φ` at vertex `v`. -/
def stalkAt {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G) (φ : C0 F) (v : V) :
    Fin (F.vDim v) → ℝ :=
  fun i => φ ⟨v, i⟩

/-- Sheaf coboundary operator `δ₀ : C⁰(G; F) →ₗ[ℝ] C¹(G; F)`. -/
noncomputable def δ0 {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G) : C0 F →ₗ[ℝ] C1 F where
  toFun φ :=
    (EuclideanSpace.equiv (Σ e : E, Fin (F.eDim e)) ℝ).symm (fun p =>
      F.resTgt p.1 (stalkAt F φ (G.tgt p.1)) p.2 -
        F.resSrc p.1 (stalkAt F φ (G.src p.1)) p.2)
  map_add' φ ψ := by
    ext ⟨e, i⟩
    have hadd_t : stalkAt F (φ + ψ) (G.tgt e) = stalkAt F φ (G.tgt e) + stalkAt F ψ (G.tgt e) := rfl
    have hadd_s : stalkAt F (φ + ψ) (G.src e) = stalkAt F φ (G.src e) + stalkAt F ψ (G.src e) := rfl
    change F.resTgt e (stalkAt F (φ + ψ) (G.tgt e)) i -
        F.resSrc e (stalkAt F (φ + ψ) (G.src e)) i =
      (F.resTgt e (stalkAt F φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i) +
      (F.resTgt e (stalkAt F ψ (G.tgt e)) i - F.resSrc e (stalkAt F ψ (G.src e)) i)
    rw [hadd_t, hadd_s, map_add, map_add]
    simp only [Pi.add_apply]
    ring
  map_smul' c φ := by
    ext ⟨e, i⟩
    have hsmul_t : stalkAt F (c • φ) (G.tgt e) = c • stalkAt F φ (G.tgt e) := rfl
    have hsmul_s : stalkAt F (c • φ) (G.src e) = c • stalkAt F φ (G.src e) := rfl
    change F.resTgt e (stalkAt F (c • φ) (G.tgt e)) i -
        F.resSrc e (stalkAt F (c • φ) (G.src e)) i =
      c * (F.resTgt e (stalkAt F φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i)
    rw [hsmul_t, hsmul_s, map_smul, map_smul]
    simp only [Pi.smul_apply, smul_eq_mul]
    ring

/-- Global sections `H⁰(G; F) = ker δ₀`. -/
noncomputable def H0 {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G) :
    Submodule ℝ (C0 F) :=
  LinearMap.ker (δ0 F)

/-- First cohomology / gluing obstruction space `H¹(G; F) = C¹(G; F) ⧸ im δ₀`. -/
abbrev H1 {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G) :=
  C1 F ⧸ LinearMap.range (δ0 F)

/-- Restriction-edited cellular sheaf preserving vertex and edge stalk dimensions. -/
noncomputable abbrev editedSheaf {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G)
    (resSrc' : ∀ e : E, (Fin (F.vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (resTgt' : ∀ e : E, (Fin (F.vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ)) :
    CellularSheaf G where
  vDim := F.vDim
  eDim := F.eDim
  resSrc := resSrc'
  resTgt := resTgt'

end AuxiliaryPrimitives

/-! ## Part 1: Attention Intrinsic Interaction, `GL(d_k)` Gauge, 4-Cycle Collapse & Sink Ray Invariance -/

section AttentionIntrinsicGauge

variable {Q K : Type*}

/-- Row-wise softmax `A_{ij} = exp(L_{ij}) / ∑_k exp(L_{ik})`. -/
noncomputable def rowSoftmax [Fintype K] (L : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  Real.exp (L i j) / ∑ k : K, Real.exp (L i k)

/-- Inverse-temperature-`β` row-wise softmax `A_{ij} = exp(β L_{ij}) / ∑_k exp(β L_{ik})`. -/
noncomputable def rowSoftmaxTemp [Fintype K] (β : ℝ) (L : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  rowSoftmax (fun p q => β * L p q) i j

/-- Row-centering operator `(M P_K)_{ij} = M_{ij} - (1/|K|) ∑_k M_{ik}`. -/
noncomputable def rowCenter [Fintype K] (M : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  M i j - (∑ k : K, M i k) / (Fintype.card K : ℝ)

/-- Column-centering operator `(P_Q M)_{ij} = M_{ij} - (1/|Q|) ∑_q M_{qj}`. -/
noncomputable def colCenter [Fintype Q] (M : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  M i j - (∑ q : Q, M q j) / (Fintype.card Q : ℝ)

/-- Double-centering operator `(P_Q M P_K)_{ij} = colCenter (rowCenter M) i j`. -/
noncomputable def doubleCenter [Fintype Q] [Fintype K] (M : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  colCenter (rowCenter M) i j

/-- Doubly-centered log-attention intrinsic interaction `C(A) = P_Q (log A) P_K`. -/
noncomputable def intrinsicInteraction [Fintype Q] [Fintype K] (A : Q → K → ℝ) : Q → K → ℝ :=
  doubleCenter (fun i j => Real.log (A i j))

/-- Alternating 2×2 four-corner interaction (discrete 4-cycle) of a matrix `M`. -/
def fourCorner (M : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) : ℝ :=
  M i₁ j₁ - M i₁ j₂ - M i₂ j₁ + M i₂ j₂

/-- Restriction of `M` to the 2×2 sub-block indexed by `(i₁, i₂) × (j₁, j₂)`. -/
def subSquare (M : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) : Fin 2 → Fin 2 → ℝ :=
  fun a b => M (if a = 0 then i₁ else i₂) (if b = 0 then j₁ else j₂)

/-- Additivity (separability) of a matrix: `M i j = r i + c j`. -/
def IsAdditive (M : Q → K → ℝ) : Prop :=
  ∃ (r : Q → ℝ) (c : K → ℝ), ∀ i j, M i j = r i + c j

/-- Rank-1 row-collapse of a row-stochastic matrix: every pair of query rows is identical. -/
def HasIdenticalRows (A : Q → K → ℝ) : Prop :=
  ∀ i₁ i₂ : Q, ∀ j : K, A i₁ j = A i₂ j

section RowSoftmax

variable [Fintype K] [Nonempty K]

theorem rowSoftmax_denom_pos (L : Q → K → ℝ) (i : Q) :
    0 < ∑ k : K, Real.exp (L i k) :=
  Finset.sum_pos (fun k _ => Real.exp_pos (L i k)) Finset.univ_nonempty

theorem rowSoftmax_pos (L : Q → K → ℝ) (i : Q) (j : K) :
    0 < rowSoftmax L i j :=
  div_pos (Real.exp_pos (L i j)) (rowSoftmax_denom_pos L i)

theorem rowSoftmax_sum_one (L : Q → K → ℝ) (i : Q) :
    ∑ j : K, rowSoftmax L i j = 1 := by
  unfold rowSoftmax
  rw [← Finset.sum_div]
  exact div_self (rowSoftmax_denom_pos L i).ne'

theorem log_rowSoftmax (L : Q → K → ℝ) (i : Q) (j : K) :
    Real.log (rowSoftmax L i j) = L i j - Real.log (∑ k : K, Real.exp (L i k)) := by
  unfold rowSoftmax
  rw [Real.log_div (Real.exp_pos _).ne' (rowSoftmax_denom_pos L i).ne', Real.log_exp]

/-- **Exact Softmax Row-Shift Equivalence (`rowSoftmax_eq_iff`):**
two real logit matrices yield identical row-softmax attention matrices iff they differ by a
query-dependent row shift `r : Q → ℝ`. -/
theorem rowSoftmax_eq_iff (L L' : Q → K → ℝ) :
    rowSoftmax L = rowSoftmax L' ↔ ∃ r : Q → ℝ, ∀ i j, L' i j = L i j + r i := by
  constructor
  · intro heq
    refine ⟨fun i => Real.log (∑ k : K, Real.exp (L' i k)) - Real.log (∑ k : K, Real.exp (L i k)), ?_⟩
    intro i j
    have hij : rowSoftmax L i j = rowSoftmax L' i j := congrFun (congrFun heq i) j
    have hlog : Real.log (rowSoftmax L i j) = Real.log (rowSoftmax L' i j) := congrArg Real.log hij
    rw [log_rowSoftmax, log_rowSoftmax] at hlog
    linarith
  · rintro ⟨r, hr⟩
    funext i j
    unfold rowSoftmax
    simp_rw [hr, Real.exp_add, ← Finset.sum_mul]
    rw [mul_div_mul_right _ _ (Real.exp_pos (r i)).ne']

/-- Row-centering cancels arbitrary row shifts. -/
theorem rowCenter_add_row (M : Q → K → ℝ) (r : Q → ℝ) :
    rowCenter (fun i j => M i j + r i) = rowCenter M := by
  have hK : (Fintype.card K : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr Fintype.card_ne_zero
  funext i j
  unfold rowCenter
  rw [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ, nsmul_eq_mul, add_div,
    mul_div_cancel_left₀ _ hK]
  ring

/-- Equivalent projection form: `rowSoftmax L = rowSoftmax L' ↔ L P_K = L' P_K`. -/
theorem rowSoftmax_eq_iff_rowCenter_eq (L L' : Q → K → ℝ) :
    rowSoftmax L = rowSoftmax L' ↔ rowCenter L = rowCenter L' := by
  rw [rowSoftmax_eq_iff]
  constructor
  · rintro ⟨r, hr⟩
    have hL' : L' = fun i j => L i j + r i := by funext i j; exact hr i j
    rw [hL', rowCenter_add_row]
  · intro hrc
    refine ⟨fun i => (∑ k : K, L' i k) / (Fintype.card K : ℝ) -
        (∑ k : K, L i k) / (Fintype.card K : ℝ), ?_⟩
    intro i j
    have hij := congrFun (congrFun hrc i) j
    unfold rowCenter at hij
    linarith

end RowSoftmax

section IntrinsicInteraction

variable [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K]

omit [Nonempty Q] [Nonempty K] in
/-- Closed-form expansion of double-centering: `M_{ij} - rowMean_i - colMean_j + grandMean`. -/
theorem doubleCenter_eq (M : Q → K → ℝ) (i : Q) (j : K) :
    doubleCenter M i j =
      M i j - (∑ k : K, M i k) / (Fintype.card K : ℝ) -
        (∑ q : Q, M q j) / (Fintype.card Q : ℝ) +
        (∑ q : Q, ∑ k : K, M q k) / ((Fintype.card Q : ℝ) * (Fintype.card K : ℝ)) := by
  unfold doubleCenter colCenter rowCenter
  rw [Finset.sum_sub_distrib, ← Finset.sum_div, sub_div, div_div,
    mul_comm (Fintype.card K : ℝ) (Fintype.card Q : ℝ)]
  ring

omit [Nonempty Q] [Nonempty K] in
/-- Row-centering and column-centering commute: `colCenter (rowCenter M) = rowCenter (colCenter M)`. -/
theorem doubleCenter_comm (M : Q → K → ℝ) :
    colCenter (rowCenter M) = rowCenter (colCenter M) := by
  funext i j
  change doubleCenter M i j = rowCenter (colCenter M) i j
  rw [doubleCenter_eq]
  unfold rowCenter colCenter
  rw [Finset.sum_sub_distrib, ← Finset.sum_div, sub_div, div_div, Finset.sum_comm]
  ring

/-- **Exact 4-cycle average identity:** `(P_Q M P_K)_{ij}` is the uniform average of all 2×2
four-corner interactions anchored at `(i, j)`. -/
theorem doubleCenter_eq_avg_fourCorner (M : Q → K → ℝ) (i : Q) (j : K) :
    doubleCenter M i j =
      (∑ q : Q, ∑ k : K, fourCorner M i q j k) /
        ((Fintype.card Q : ℝ) * (Fintype.card K : ℝ)) := by
  have hQ : (Fintype.card Q : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr Fintype.card_ne_zero
  have hK : (Fintype.card K : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr Fintype.card_ne_zero
  rw [doubleCenter_eq]
  have hsum : ∑ q : Q, ∑ k : K, fourCorner M i q j k =
      (Fintype.card Q : ℝ) * (Fintype.card K : ℝ) * M i j -
        (Fintype.card Q : ℝ) * (∑ k : K, M i k) -
        (Fintype.card K : ℝ) * (∑ q : Q, M q j) +
        (∑ q : Q, ∑ k : K, M q k) := by
    unfold fourCorner
    simp only [Finset.sum_add_distrib, Finset.sum_sub_distrib, Finset.sum_const,
      Finset.card_univ, nsmul_eq_mul, ← Finset.mul_sum]
    ring
  rw [hsum]
  field_simp [hQ, hK]

/-- Double-centering annihilates arbitrary row shifts `r_i` and arbitrary column shifts `c_j`. -/
theorem doubleCenter_add_row_col (M : Q → K → ℝ) (r : Q → ℝ) (c : K → ℝ) :
    doubleCenter (fun i j => M i j + r i + c j) = doubleCenter M := by
  funext i j
  rw [doubleCenter_eq_avg_fourCorner, doubleCenter_eq_avg_fourCorner]
  congr 1
  refine Finset.sum_congr rfl fun q _ => Finset.sum_congr rfl fun k _ => ?_
  unfold fourCorner
  ring

/-- **Main Identity (`intrinsicInteraction_eq_centered_logits`):**
the doubly-centered log-attention matrix `C(A) = P_Q (log A) P_K` equals the doubly-centered
logit matrix `P_Q L P_K` identically. -/
theorem intrinsicInteraction_eq_centered_logits (L : Q → K → ℝ) :
    intrinsicInteraction (rowSoftmax L) = doubleCenter L := by
  unfold intrinsicInteraction
  have hlog : (fun i j => Real.log (rowSoftmax L i j)) =
      (fun i j => L i j + (-Real.log (∑ k : K, Real.exp (L i k))) + 0) := by
    funext i j
    rw [log_rowSoftmax]
    ring
  rw [hlog, doubleCenter_add_row_col]

/-- **Shift & Sink-Bias Invariance:** `C(rowSoftmax L)` is strictly invariant under both arbitrary
query row-shifts `r_i` and arbitrary key/sink column-shifts `b_j`. -/
theorem intrinsicInteraction_shift_invariant (L : Q → K → ℝ) (r : Q → ℝ) (b : K → ℝ) :
    intrinsicInteraction (rowSoftmax (fun i j => L i j + r i + b j)) =
      intrinsicInteraction (rowSoftmax L) := by
  rw [intrinsicInteraction_eq_centered_logits, intrinsicInteraction_eq_centered_logits,
    doubleCenter_add_row_col]

end IntrinsicInteraction

section QKGauge

variable {D : Type*} [Fintype D] [DecidableEq D]

/-- **`GL(d_k)` `QK` Gauge Invariance:** replacing `(M_Q, M_K)` by `(M_Q G, M_K (G⁻¹)ᵀ)` for any
`G * Ginv = 1` leaves the attention logit matrix `M_Q M_Kᵀ` identically unchanged. -/
theorem qkLogits_gl_gauge_invariant (M_Q : Matrix Q D ℝ) (M_K : Matrix K D ℝ)
    (G Ginv : Matrix D D ℝ) (hG : G * Ginv = 1) :
    (M_Q * G) * (M_K * Ginvᵀ)ᵀ = M_Q * M_Kᵀ := by
  rw [Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.mul_assoc,
    ← Matrix.mul_assoc G Ginv M_Kᵀ, hG, Matrix.one_mul]

/-- Consequence: both `rowSoftmax` and `intrinsicInteraction` are strictly `GL(d_k)`-invariant. -/
theorem intrinsicInteraction_qk_gl_gauge_invariant [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K]
    (M_Q : Matrix Q D ℝ) (M_K : Matrix K D ℝ)
    (G Ginv : Matrix D D ℝ) (hG : G * Ginv = 1) :
    rowSoftmax ((M_Q * G) * (M_K * Ginvᵀ)ᵀ) = rowSoftmax (M_Q * M_Kᵀ) ∧
      intrinsicInteraction (rowSoftmax ((M_Q * G) * (M_K * Ginvᵀ)ᵀ)) =
        intrinsicInteraction (rowSoftmax (M_Q * M_Kᵀ)) := by
  rw [qkLogits_gl_gauge_invariant M_Q M_K G Ginv hG]
  exact ⟨rfl, rfl⟩

end QKGauge

section FourCycleAndCollapse

/-- The alternating 4-cycle residue of `subSquare M` on `squareGraph` equals `fourCorner M`. -/
theorem subSquare_residue_eq_fourCorner (M : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) :
    walkSum (squareCochain (subSquare M i₁ i₂ j₁ j₂)) squareCycle =
      fourCorner M i₁ i₂ j₁ j₂ := by
  rw [squareCycle_residue_eq_four_corner]
  simp only [subSquare, fourCorner, ↓reduceIte, Fin.one_eq_zero_iff, Nat.reduceEqDiff]
  ring

/-- **2×2 Log-Attention Cross-Ratio = Logit 4-Cycle:** row-normalizers cancel identically around
every 2×2 square. -/
theorem log_rowSoftmax_fourCorner_eq [Fintype K] [Nonempty K]
    (L : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) :
    fourCorner (fun i j => Real.log (rowSoftmax L i j)) i₁ i₂ j₁ j₂ =
      fourCorner L i₁ i₂ j₁ j₂ := by
  unfold fourCorner
  simp_rw [log_rowSoftmax]
  ring

/-- The 4-cycle residue of `log A` on `squareGraph` equals `fourCorner L i₁ i₂ j₁ j₂`. -/
theorem log_rowSoftmax_squareCycle_eq [Fintype K] [Nonempty K]
    (L : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) :
    walkSum (squareCochain (subSquare (fun i j => Real.log (rowSoftmax L i j)) i₁ i₂ j₁ j₂))
        squareCycle =
      fourCorner L i₁ i₂ j₁ j₂ := by
  rw [subSquare_residue_eq_fourCorner, log_rowSoftmax_fourCorner_eq]

/-- Exactness on `squareGraph`: the 2×2 log-attention cochain is exact iff the 2×2 logit
four-corner interaction vanishes. -/
theorem log_rowSoftmax_square_exact_iff [Fintype K] [Nonempty K]
    (L : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) :
    IsExact squareGraph
        (squareCochain (subSquare (fun i j => Real.log (rowSoftmax L i j)) i₁ i₂ j₁ j₂)) ↔
      fourCorner L i₁ i₂ j₁ j₂ = 0 := by
  rw [(square_additive_iff_exact_iff_zero_residue _).2,
    ← squareCycle_residue_eq_four_corner, log_rowSoftmax_squareCycle_eq]

/-- **Quantitative Hodge `L²` Obstruction for 2×2 Log-Attention:** any additive approximation
`l a + r b` to the 2×2 log-attention sub-block pays squared error at least
`(fourCorner L i₁ i₂ j₁ j₂)² / 4`. -/
theorem log_rowSoftmax_square_l2_lower [Fintype K] [Nonempty K]
    (L : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) (l r : Fin 2 → ℝ) :
    let h := subSquare (fun i j => Real.log (rowSoftmax L i j)) i₁ i₂ j₁ j₂
    (fourCorner L i₁ i₂ j₁ j₂) ^ 2 / 4 ≤
      (h 0 0 - (l 0 + r 0)) ^ 2 + (h 0 1 - (l 0 + r 1)) ^ 2 +
      (h 1 0 - (l 1 + r 0)) ^ 2 + (h 1 1 - (l 1 + r 1)) ^ 2 := by
  intro h
  have hlow := squareCochain_min_l2_lower h l r
  have hres : h 1 1 - h 0 1 - h 1 0 + h 0 0 = fourCorner L i₁ i₂ j₁ j₂ := by
    rw [← squareCycle_residue_eq_four_corner h]
    exact log_rowSoftmax_squareCycle_eq L i₁ i₂ j₁ j₂
  rwa [hres] at hlow

/-- **Complete 5-Way Rank-1 Attention Collapse Equivalence (`rankOne_collapse_tfae`):**
for any logit matrix `L : Q → K → ℝ` on finite nonempty `Q, K`, the following are equivalent:
1. Rank-1 collapse (`HasIdenticalRows (rowSoftmax L)`);
2. Logit additivity (`IsAdditive L`);
3. Zero 2×2 log-attention 4-cycles;
4. Exactness of every 2×2 `squareCochain (subSquare (log A))`;
5. Zero intrinsic interaction (`intrinsicInteraction (rowSoftmax L) = 0`). -/
theorem rankOne_collapse_tfae [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K]
    (L : Q → K → ℝ) :
    List.TFAE
      [ HasIdenticalRows (rowSoftmax L),
        IsAdditive L,
        ∀ i₁ i₂ j₁ j₂, fourCorner (fun i j => Real.log (rowSoftmax L i j)) i₁ i₂ j₁ j₂ = 0,
        ∀ i₁ i₂ j₁ j₂, IsExact squareGraph
          (squareCochain (subSquare (fun i j => Real.log (rowSoftmax L i j)) i₁ i₂ j₁ j₂)),
        intrinsicInteraction (rowSoftmax L) = 0 ] := by
  tfae_have 1 → 2 := by
    intro hrows
    obtain ⟨i₀⟩ := ‹Nonempty Q›
    let L₀ : Q → K → ℝ := fun _ j => L i₀ j
    have hsm : rowSoftmax L₀ = rowSoftmax L := by
      funext i j
      exact hrows i₀ i j
    obtain ⟨r, hr⟩ := (rowSoftmax_eq_iff L₀ L).mp hsm
    exact ⟨r, fun j => L i₀ j, fun i j => by rw [hr i j]; dsimp [L₀]; ring⟩
  tfae_have 2 → 3 := by
    rintro ⟨r, c, hrc⟩ i₁ i₂ j₁ j₂
    rw [log_rowSoftmax_fourCorner_eq]
    unfold fourCorner
    simp only [hrc]
    ring
  tfae_have 3 → 4 := by
    intro h4 i₁ i₂ j₁ j₂
    rw [log_rowSoftmax_square_exact_iff, ← log_rowSoftmax_fourCorner_eq]
    exact h4 i₁ i₂ j₁ j₂
  tfae_have 4 → 5 := by
    intro hex
    rw [intrinsicInteraction_eq_centered_logits]
    funext i j
    rw [doubleCenter_eq_avg_fourCorner]
    have hzero : ∀ q k, fourCorner L i q j k = 0 := fun q k =>
      (log_rowSoftmax_square_exact_iff L i q j k).mp (hex i q j k)
    simp [hzero]
  tfae_have 5 → 2 := by
    intro hC
    rw [intrinsicInteraction_eq_centered_logits] at hC
    refine ⟨fun i => (∑ k : K, L i k) / (Fintype.card K : ℝ),
      fun j => (∑ q : Q, L q j) / (Fintype.card Q : ℝ) -
        (∑ q : Q, ∑ k : K, L q k) / ((Fintype.card Q : ℝ) * (Fintype.card K : ℝ)), ?_⟩
    intro i j
    have hij : doubleCenter L i j = 0 := congrFun (congrFun hC i) j
    rw [doubleCenter_eq] at hij
    linarith
  tfae_have 2 → 1 := by
    rintro ⟨r, c, hrc⟩ i₁ i₂ j
    have hconst : ∀ i : Q, rowSoftmax L i j =
        Real.exp (c j) / ∑ k : K, Real.exp (c k) := by
      intro i
      unfold rowSoftmax
      simp_rw [hrc, Real.exp_add, ← Finset.mul_sum]
      rw [mul_div_mul_left _ _ (Real.exp_pos (r i)).ne']
    rw [hconst i₁, hconst i₂]
  tfae_finish

/-- Direct `iff` extraction: rank-1 attention collapse iff vanishing intrinsic interaction. -/
theorem rankOne_collapse_iff_intrinsicInteraction_zero
    [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K] (L : Q → K → ℝ) :
    HasIdenticalRows (rowSoftmax L) ↔ intrinsicInteraction (rowSoftmax L) = 0 :=
  (rankOne_collapse_tfae L).out 0 4

end FourCycleAndCollapse

section BirkhoffDobrushinHodge

/-- Total variation distance `d_TV(p, q) = (1/2) ∑_j |p_j - q_j|`. -/
noncomputable def tvDist [Fintype K] (p q : K → ℝ) : ℝ :=
  (1 / 2 : ℝ) * ∑ j : K, |p j - q j|

/-- Dobrushin ergodicity coefficient `τ(A) = max_{i₁, i₂} d_TV(A_{i₁}, A_{i₂})`. -/
noncomputable def dobrushinCoeff [Fintype Q] [Nonempty Q] [Fintype K] (A : Q → K → ℝ) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty (fun p : Q × Q => tvDist (A p.1) (A p.2))

/-- Max 4-cycle Hodge oscillation `Ω(L) = max_{i₁, i₂, j₁, j₂} fourCorner L i₁ i₂ j₁ j₂`. -/
def hodgeOscillation [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K] (L : Q → K → ℝ) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty
    (fun t : (Q × Q) × (K × K) => fourCorner L t.1.1 t.1.2 t.2.1 t.2.2)

private theorem tvDist_eq_sum_posPart [Fintype K] (p q : K → ℝ)
    (heq : ∑ j : K, p j = ∑ j : K, q j) :
    tvDist p q = ∑ j : K, max (p j - q j) 0 ∧ tvDist p q = ∑ j : K, max (q j - p j) 0 := by
  have hdiff_zero : ∑ j : K, (p j - q j) = 0 := by
    rw [Finset.sum_sub_distrib, heq, sub_self]
  have hpos_id : ∀ x : ℝ, x + |x| = 2 * max x 0 := fun x => by
    rcases le_total 0 x with hx | hx
    · rw [abs_of_nonneg hx, max_eq_left hx]; ring
    · rw [abs_of_nonpos hx, max_eq_right hx]; ring
  have hneg_id : ∀ x : ℝ, |x| - x = 2 * max (-x) 0 := fun x => by
    rcases le_total 0 x with hx | hx
    · rw [abs_of_nonneg hx, max_eq_right (neg_nonpos.mpr hx)]; ring
    · rw [abs_of_nonpos hx, max_eq_left (neg_nonneg.mpr hx)]; ring
  have h1 : 2 * ∑ j : K, max (p j - q j) 0 = ∑ j : K, |p j - q j| := by
    rw [Finset.mul_sum]
    have hs : ∑ j : K, 2 * max (p j - q j) 0 = ∑ j : K, ((p j - q j) + |p j - q j|) :=
      Finset.sum_congr rfl fun j _ => (hpos_id (p j - q j)).symm
    rw [hs, Finset.sum_add_distrib, hdiff_zero, zero_add]
  have h2 : 2 * ∑ j : K, max (q j - p j) 0 = ∑ j : K, |p j - q j| := by
    rw [Finset.mul_sum]
    have hs : ∑ j : K, 2 * max (q j - p j) 0 = ∑ j : K, (|p j - q j| - (p j - q j)) :=
      Finset.sum_congr rfl fun j _ => by
        have : q j - p j = -(p j - q j) := by ring
        rw [this, ← hneg_id (p j - q j)]
    rw [hs, Finset.sum_sub_distrib, hdiff_zero, sub_zero]
  unfold tvDist
  exact ⟨by linarith, by linarith⟩

private theorem birkhoff_tv_ratio_bound [Fintype K] (p q : K → ℝ) {m M : ℝ} (hmM : m < M)
    (hp : ∑ j : K, p j = 1) (hq : ∑ j : K, q j = 1)
    (hlo : ∀ j : K, m * q j ≤ p j) (hhi : ∀ j : K, p j ≤ M * q j) :
    tvDist p q ≤ (M - 1) * (1 - m) / (M - m) := by
  classical
  have hm1 : m ≤ 1 := by
    have hs : ∑ j : K, m * q j ≤ ∑ j : K, p j := Finset.sum_le_sum fun j _ => hlo j
    rw [← Finset.mul_sum, hq, hp, mul_one] at hs
    exact hs
  have h1M : 1 ≤ M := by
    have hs : ∑ j : K, p j ≤ ∑ j : K, M * q j := Finset.sum_le_sum fun j _ => hhi j
    rw [← Finset.mul_sum, hq, hp, mul_one] at hs
    exact hs
  let S : Finset K := Finset.univ.filter (fun j => q j ≤ p j)
  let a : ℝ := ∑ j ∈ S, q j
  have hcompl : ∑ j ∈ Sᶜ, q j = 1 - a := by
    have hadd := Finset.sum_add_sum_compl S q
    rw [hq] at hadd; dsimp [a]; linarith
  have htv_S : tvDist p q ≤ (M - 1) * a := by
    rw [(tvDist_eq_sum_posPart p q (hp.trans hq.symm)).1]
    have hsplit : ∑ j : K, max (p j - q j) 0 = ∑ j ∈ S, (p j - q j) := by
      rw [← Finset.sum_add_sum_compl S]
      have hS : ∑ j ∈ S, max (p j - q j) 0 = ∑ j ∈ S, (p j - q j) :=
        Finset.sum_congr rfl fun j hj => max_eq_left (sub_nonneg.mpr (Finset.mem_filter.mp hj).2)
      have hSc : ∑ j ∈ Sᶜ, max (p j - q j) 0 = 0 :=
        Finset.sum_eq_zero fun j hj => by
          have hlt : p j < q j := by
            have := Finset.mem_compl.mp hj
            simp only [S, Finset.mem_filter, Finset.mem_univ, true_and, not_le] at this
            exact this
          exact max_eq_right (sub_nonpos.mpr hlt.le)
      rw [hS, hSc, add_zero]
    rw [hsplit]; dsimp [a]; rw [Finset.mul_sum]
    exact Finset.sum_le_sum fun j _ => by linarith [hhi j]
  have htv_Sc : tvDist p q ≤ (1 - m) * (1 - a) := by
    rw [(tvDist_eq_sum_posPart p q (hp.trans hq.symm)).2]
    have hsplit : ∑ j : K, max (q j - p j) 0 = ∑ j ∈ Sᶜ, (q j - p j) := by
      rw [← Finset.sum_add_sum_compl S]
      have hS : ∑ j ∈ S, max (q j - p j) 0 = 0 :=
        Finset.sum_eq_zero fun j hj => max_eq_right (sub_nonpos.mpr (Finset.mem_filter.mp hj).2)
      have hSc : ∑ j ∈ Sᶜ, max (q j - p j) 0 = ∑ j ∈ Sᶜ, (q j - p j) :=
        Finset.sum_congr rfl fun j hj => by
          have hlt : p j < q j := by
            have := Finset.mem_compl.mp hj
            simp only [S, Finset.mem_filter, Finset.mem_univ, true_and, not_le] at this
            exact this
          exact max_eq_left (sub_nonneg.mpr hlt.le)
      rw [hS, hSc, zero_add]
    rw [hsplit, ← hcompl, Finset.mul_sum]
    exact Finset.sum_le_sum fun j _ => by linarith [hlo j]
  have hcomb : (M - m) * tvDist p q ≤ (M - 1) * (1 - m) := by
    have h1 := mul_le_mul_of_nonneg_left htv_S (sub_nonneg.mpr hm1)
    have h2 := mul_le_mul_of_nonneg_left htv_Sc (sub_nonneg.mpr h1M)
    linarith
  exact (le_div_iff₀ (sub_pos.mpr hmM)).mpr (by linarith)

private theorem birkhoff_amgm_ratio {m M : ℝ} (hm : 0 < m) (hmM : m < M) :
    (M - 1) * (1 - m) / (M - m) ≤ (Real.sqrt (M / m) - 1) / (Real.sqrt (M / m) + 1) := by
  have hM : 0 < M := lt_trans hm hmM
  have hsm : 0 < Real.sqrt m := Real.sqrt_pos.mpr hm
  have hsM : 0 < Real.sqrt M := Real.sqrt_pos.mpr hM
  have hsqrt_div : Real.sqrt (M / m) = Real.sqrt M / Real.sqrt m := Real.sqrt_div hM.le m
  have hrhs_eq : (Real.sqrt (M / m) - 1) / (Real.sqrt (M / m) + 1) =
      (Real.sqrt M - Real.sqrt m) ^ 2 / (M - m) := by
    rw [hsqrt_div]
    have hsum_pos : 0 < Real.sqrt M + Real.sqrt m := add_pos hsM hsm
    have hdiff_sq : (Real.sqrt M - Real.sqrt m) * (Real.sqrt M + Real.sqrt m) = M - m := by
      have : (Real.sqrt M) ^ 2 - (Real.sqrt m) ^ 2 = M - m := by
        rw [Real.sq_sqrt hM.le, Real.sq_sqrt hm.le]
      linarith
    have h1 : (Real.sqrt M / Real.sqrt m - 1) / (Real.sqrt M / Real.sqrt m + 1) =
        (Real.sqrt M - Real.sqrt m) / (Real.sqrt M + Real.sqrt m) := by
      field_simp [hsm.ne', hsum_pos.ne']
    rw [h1, div_eq_div_iff hsum_pos.ne' (sub_pos.mpr hmM).ne']
    nlinarith
  rw [hrhs_eq]
  apply div_le_div_of_nonneg_right _ (sub_pos.mpr hmM).le
  have hexcess : (Real.sqrt M - Real.sqrt m) ^ 2 - (M - 1) * (1 - m) =
      (Real.sqrt M * Real.sqrt m - 1) ^ 2 := by
    have hsqM : Real.sqrt M ^ 2 = M := Real.sq_sqrt hM.le
    have hsqm : Real.sqrt m ^ 2 = m := Real.sq_sqrt hm.le
    nlinarith
  nlinarith [sq_nonneg (Real.sqrt M * Real.sqrt m - 1)]

private theorem sqrt_ratio_eq_tanh_log {R : ℝ} (hR : 0 < R) :
    (Real.sqrt R - 1) / (Real.sqrt R + 1) = Real.tanh (Real.log R / 4) := by
  set t := Real.log R / 4
  have het_pos : 0 < Real.exp t := Real.exp_pos t
  have hsqrt_eq : Real.sqrt R = Real.exp (2 * t) := by
    have h2t : 2 * t = Real.log R / 2 := by dsimp [t]; ring
    rw [h2t]
    have hsq : Real.exp (Real.log R / 2) ^ 2 = R := by
      rw [← Real.exp_nat_mul]
      have : (2 : ℕ) * (Real.log R / 2) = Real.log R := by push_cast; ring
      rw [this, Real.exp_log hR]
    exact (Real.sqrt_eq_iff_eq_sq hR.le (Real.exp_pos _).le).mpr hsq.symm
  rw [hsqrt_eq, Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq]
  have hexp2 : Real.exp (2 * t) = Real.exp t * Real.exp t := by rw [← Real.exp_add]; congr 1; ring
  have hexpneg : Real.exp (-t) = (Real.exp t)⁻¹ := Real.exp_neg t
  rw [hexp2, hexpneg]
  field_simp [het_pos.ne']

private theorem tanh_mono {x y : ℝ} (hxy : x ≤ y) : Real.tanh x ≤ Real.tanh y := by
  rw [Real.tanh_eq_sinh_div_cosh, Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq,
    Real.sinh_eq, Real.cosh_eq]
  have hcx : 0 < (Real.exp x + Real.exp (-x)) / 2 := by positivity
  have hcy : 0 < (Real.exp y + Real.exp (-y)) / 2 := by positivity
  rw [div_le_div_iff₀ hcx hcy]
  have hprod : Real.exp x * Real.exp (-y) ≤ Real.exp y * Real.exp (-x) :=
    mul_le_mul (Real.exp_le_exp.mpr hxy) (Real.exp_le_exp.mpr (by linarith))
      (Real.exp_pos _).le (Real.exp_pos _).le
  linarith

private theorem tanh_lt_one (x : ℝ) : Real.tanh x < 1 := by
  rw [Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq]
  have hc : 0 < (Real.exp x + Real.exp (-x)) / 2 := by positivity
  rw [div_lt_one hc]
  linarith [Real.exp_pos (-x)]

private theorem birkhoff_hopf_tv_le_tanh [Fintype K] [Nonempty K] (p q : K → ℝ) {Ω : ℝ}
    (hp0 : ∀ j : K, 0 < p j) (hq0 : ∀ j : K, 0 < q j)
    (hp : ∑ j : K, p j = 1) (hq : ∑ j : K, q j = 1)
    (hosc : ∀ j k : K, Real.log (p j / q j) - Real.log (p k / q k) ≤ Ω) :
    tvDist p q ≤ Real.tanh (Ω / 4) := by
  obtain ⟨j_min, _, hj_min⟩ := Finset.exists_min_image Finset.univ (fun j => p j / q j)
    Finset.univ_nonempty
  obtain ⟨j_max, _, hj_max⟩ := Finset.exists_max_image Finset.univ (fun j => p j / q j)
    Finset.univ_nonempty
  set m := p j_min / q j_min
  set M := p j_max / q j_max
  have hm : 0 < m := div_pos (hp0 j_min) (hq0 j_min)
  have hM : 0 < M := div_pos (hp0 j_max) (hq0 j_max)
  have hlo : ∀ j : K, m * q j ≤ p j := fun j =>
    (le_div_iff₀ (hq0 j)).mp (hj_min j (Finset.mem_univ j))
  have hhi : ∀ j : K, p j ≤ M * q j := fun j =>
    (div_le_iff₀ (hq0 j)).mp (hj_max j (Finset.mem_univ j))
  have hmM_le : m ≤ M := hj_min j_max (Finset.mem_univ j_max)
  have hlogR : Real.log (M / m) ≤ Ω := by
    rw [Real.log_div hM.ne' hm.ne']
    exact hosc j_max j_min
  rcases eq_or_lt_of_le hmM_le with heq | hmM
  · have hΩ0 : 0 ≤ Ω := by have := hosc j_min j_min; linarith
    have hm1 : m = 1 := by
      have hs1 : ∑ j : K, m * q j ≤ ∑ j : K, p j := Finset.sum_le_sum fun j _ => hlo j
      have hs2 : ∑ j : K, p j ≤ ∑ j : K, M * q j := Finset.sum_le_sum fun j _ => hhi j
      rw [← Finset.mul_sum, hq, hp, mul_one] at hs1 hs2
      linarith
    have hpq : p = q := by
      funext j
      have h1 := hlo j; have h2 := hhi j
      rw [← heq] at h2; rw [hm1, one_mul] at h1 h2; linarith
    rw [hpq]; simp only [tvDist, sub_self, abs_zero, Finset.sum_const_zero, mul_zero]
    have h0 : Real.tanh 0 = 0 := by simp [Real.tanh_eq_sinh_div_cosh]
    rw [← h0]; exact tanh_mono (by linarith)
  · have h1 := birkhoff_tv_ratio_bound p q hmM hp hq hlo hhi
    have h2 := birkhoff_amgm_ratio hm hmM
    have h3 := sqrt_ratio_eq_tanh_log (div_pos hM hm)
    have h4 := tanh_mono (div_le_div_of_nonneg_right hlogR (by norm_num : (0 : ℝ) ≤ 4))
    linarith

/-- **Birkhoff–Dobrushin–Hodge Softmax Contraction:**
`τ(rowSoftmaxTemp β L) ≤ Real.tanh (β * hodgeOscillation L / 4) < 1`. -/
theorem dobrushin_rowSoftmaxTemp_le_tanh_hodge [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K]
    (β : ℝ) (hβ : 0 ≤ β) (L : Q → K → ℝ) :
    dobrushinCoeff (rowSoftmaxTemp β L) ≤ Real.tanh (β * hodgeOscillation L / 4) ∧
      dobrushinCoeff (rowSoftmaxTemp β L) < 1 := by
  have hbound : dobrushinCoeff (rowSoftmaxTemp β L) ≤ Real.tanh (β * hodgeOscillation L / 4) := by
    unfold dobrushinCoeff
    rw [Finset.sup'_le_iff]
    intro ⟨i₁, i₂⟩ _
    have hp0 : ∀ j : K, 0 < rowSoftmaxTemp β L i₁ j :=
      fun j => rowSoftmax_pos (fun i k => β * L i k) i₁ j
    have hq0 : ∀ j : K, 0 < rowSoftmaxTemp β L i₂ j :=
      fun j => rowSoftmax_pos (fun i k => β * L i k) i₂ j
    have hp1 : ∑ j : K, rowSoftmaxTemp β L i₁ j = 1 :=
      rowSoftmax_sum_one (fun i k => β * L i k) i₁
    have hq1 : ∑ j : K, rowSoftmaxTemp β L i₂ j = 1 :=
      rowSoftmax_sum_one (fun i k => β * L i k) i₂
    refine birkhoff_hopf_tv_le_tanh (rowSoftmaxTemp β L i₁) (rowSoftmaxTemp β L i₂)
      hp0 hq0 hp1 hq1 ?_
    intro j₁ j₂
    rw [Real.log_div (hp0 j₁).ne' (hq0 j₁).ne', Real.log_div (hp0 j₂).ne' (hq0 j₂).ne']
    have hfc := log_rowSoftmax_fourCorner_eq (fun i k => β * L i k) i₁ i₂ j₁ j₂
    unfold rowSoftmaxTemp at ⊢
    unfold fourCorner at hfc
    have hlog_eq : Real.log (rowSoftmax (fun p q => β * L p q) i₁ j₁) -
        Real.log (rowSoftmax (fun p q => β * L p q) i₂ j₁) -
        (Real.log (rowSoftmax (fun p q => β * L p q) i₁ j₂) -
          Real.log (rowSoftmax (fun p q => β * L p q) i₂ j₂)) =
        β * fourCorner L i₁ i₂ j₁ j₂ := by
      unfold fourCorner; linarith
    rw [hlog_eq]
    have hle : fourCorner L i₁ i₂ j₁ j₂ ≤ hodgeOscillation L :=
      Finset.le_sup' (fun t : (Q × Q) × (K × K) => fourCorner L t.1.1 t.1.2 t.2.1 t.2.2)
        (Finset.mem_univ ((i₁, i₂), (j₁, j₂)))
    exact mul_le_mul_of_nonneg_left hle hβ
  exact ⟨hbound, lt_of_le_of_lt hbound (tanh_lt_one _)⟩

end BirkhoffDobrushinHodge

section AttentionSink

variable {E : Type*} [Fintype K] [Nonempty K]

/-- Single-row softmax over an index type `I`. -/
noncomputable def softmaxVec {I : Type*} [Fintype I] (s : I → ℝ) (j : I) : ℝ :=
  Real.exp (s j) / ∑ k : I, Real.exp (s k)

/-- Attention value blend `∑_k softmax(s)_k • v_k`. -/
noncomputable def attnOutput {I : Type*} [Fintype I] [AddCommGroup E] [Module ℝ E]
    (s : I → ℝ) (v : I → E) : E :=
  ∑ k : I, softmaxVec s k • v k

/-- Augmenting real keys `K` with a sink key `Option.none` carrying logit `b₀`. -/
def sinkLogits (ℓ : K → ℝ) (b₀ : ℝ) : Option K → ℝ
  | none => b₀
  | some k => ℓ k

/-- Augmenting real values `v : K → E` with a zero-value sink `v(none) = 0`. -/
def sinkValues [Zero E] (v : K → E) : Option K → E
  | none => 0
  | some k => v k

private theorem exp_sum_pos (ℓ : K → ℝ) : 0 < ∑ k : K, Real.exp (ℓ k) :=
  Finset.sum_pos (fun k _ => Real.exp_pos (ℓ k)) Finset.univ_nonempty

omit [Nonempty K] in
private theorem sink_denom_eq (ℓ : K → ℝ) (b₀ : ℝ) :
    ∑ o : Option K, Real.exp (sinkLogits ℓ b₀ o) = Real.exp b₀ + ∑ k : K, Real.exp (ℓ k) := by
  rw [Fintype.sum_option]
  rfl

/-- **Sink mass lies strictly in `(0, 1)`:** `0 < A_{sink} < 1` for every finite sink logit `b₀`
and nonempty real key set `K`. -/
theorem sink_mass_in_open_unit (ℓ : K → ℝ) (b₀ : ℝ) :
    0 < softmaxVec (sinkLogits ℓ b₀) none ∧ softmaxVec (sinkLogits ℓ b₀) none < 1 := by
  unfold softmaxVec
  rw [sink_denom_eq]
  have hZ : 0 < ∑ k : K, Real.exp (ℓ k) := exp_sum_pos ℓ
  have hb : 0 < Real.exp b₀ := Real.exp_pos b₀
  change 0 < Real.exp b₀ / (Real.exp b₀ + ∑ k : K, Real.exp (ℓ k)) ∧
    Real.exp b₀ / (Real.exp b₀ + ∑ k : K, Real.exp (ℓ k)) < 1
  refine ⟨div_pos hb (by linarith), (div_lt_one (by linarith)).mpr (by linarith)⟩

/-- **Uniform real-key weight scaling:** every real key weight scales identically by
`(1 - A_{sink}) ∈ (0, 1)`. -/
theorem sink_real_weight_scaled (ℓ : K → ℝ) (b₀ : ℝ) (k : K) :
    softmaxVec (sinkLogits ℓ b₀) (some k) =
      (1 - softmaxVec (sinkLogits ℓ b₀) none) * softmaxVec ℓ k := by
  unfold softmaxVec
  rw [sink_denom_eq]
  have hZ : 0 < ∑ j : K, Real.exp (ℓ j) := exp_sum_pos ℓ
  have hb : 0 < Real.exp b₀ := Real.exp_pos b₀
  have hZs : Real.exp b₀ + ∑ j : K, Real.exp (ℓ j) ≠ 0 := by linarith
  change Real.exp (ℓ k) / (Real.exp b₀ + ∑ j : K, Real.exp (ℓ j)) =
    (1 - Real.exp b₀ / (Real.exp b₀ + ∑ j : K, Real.exp (ℓ j))) *
      (Real.exp (ℓ k) / ∑ j : K, Real.exp (ℓ j))
  field_simp [hZ.ne', hZs]
  ring

/-- **Real-Key Log-Ratio Invariance:** adding a sink key with arbitrary logit `b₀` leaves every
real-key log-attention ratio `log (A_j / A_k) = ℓ_j - ℓ_k` identically unchanged. -/
theorem sink_log_ratio_invariant (ℓ : K → ℝ) (b₀ : ℝ) (j k : K) :
    Real.log (softmaxVec (sinkLogits ℓ b₀) (some j) / softmaxVec (sinkLogits ℓ b₀) (some k)) =
      ℓ j - ℓ k ∧
    Real.log (softmaxVec (sinkLogits ℓ b₀) (some j) / softmaxVec (sinkLogits ℓ b₀) (some k)) =
      Real.log (softmaxVec ℓ j / softmaxVec ℓ k) := by
  have hZ : 0 < ∑ m : K, Real.exp (ℓ m) := exp_sum_pos ℓ
  have hZs : 0 < Real.exp b₀ + ∑ m : K, Real.exp (ℓ m) := add_pos (Real.exp_pos b₀) hZ
  have hratio_sink :
      softmaxVec (sinkLogits ℓ b₀) (some j) / softmaxVec (sinkLogits ℓ b₀) (some k) =
        Real.exp (ℓ j - ℓ k) := by
    unfold softmaxVec
    rw [sink_denom_eq]
    change (Real.exp (ℓ j) / (Real.exp b₀ + ∑ m : K, Real.exp (ℓ m))) /
        (Real.exp (ℓ k) / (Real.exp b₀ + ∑ m : K, Real.exp (ℓ m))) = Real.exp (ℓ j - ℓ k)
    rw [div_div_div_cancel_right₀ hZs.ne', Real.exp_sub]
  have hratio_real : softmaxVec ℓ j / softmaxVec ℓ k = Real.exp (ℓ j - ℓ k) := by
    unfold softmaxVec
    rw [div_div_div_cancel_right₀ hZ.ne', Real.exp_sub]
  rw [hratio_sink, hratio_real, Real.log_exp]
  exact ⟨rfl, rfl⟩

/-- **Zero-Value Attention-Sink Radial Ray Preservation:**
appending a zero-value sink key (`v_0 = 0`, arbitrary logit `b₀`) scales the attention output
vector strictly radially by `(1 - A_{sink}) ∈ (0, 1)`. -/
theorem sink_output_radial_scaling [AddCommGroup E] [Module ℝ E]
    (ℓ : K → ℝ) (b₀ : ℝ) (v : K → E) :
    attnOutput (sinkLogits ℓ b₀) (sinkValues v) =
      (1 - softmaxVec (sinkLogits ℓ b₀) none) • attnOutput ℓ v := by
  unfold attnOutput
  rw [Fintype.sum_option, sinkValues, smul_zero, zero_add, Finset.smul_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [sinkValues, sink_real_weight_scaled ℓ b₀ k, mul_smul]

/-- Consequence: every homogeneous linear readout `φ : E →ₗ[ℝ] ℝ` has strictly identical sign
with or without a zero-value attention sink. -/
theorem sink_linear_readout_sign_iff [AddCommGroup E] [Module ℝ E]
    (ℓ : K → ℝ) (b₀ : ℝ) (v : K → E) (φ : E →ₗ[ℝ] ℝ) :
    0 < φ (attnOutput (sinkLogits ℓ b₀) (sinkValues v)) ↔ 0 < φ (attnOutput ℓ v) := by
  rw [sink_output_radial_scaling, map_smul, smul_eq_mul]
  have hpos : 0 < 1 - softmaxVec (sinkLogits ℓ b₀) none :=
    sub_pos.mpr (sink_mass_in_open_unit ℓ b₀).2
  exact mul_pos_iff_of_pos_left hpos

/-- For a single real key `K = Unit` with logit `s` competing against a sink of logit `b₀`, the
remaining real-key radial factor `1 - A_{sink}` equals `1 / (1 + exp(b₀ - s))`. -/
theorem sink_singleton_matches_kernel (s b₀ : ℝ) :
    1 - softmaxVec (sinkLogits (fun _ : Unit => s) b₀) none =
      1 / (1 + Real.exp (b₀ - s)) := by
  have h1 := sink_real_weight_scaled (fun _ : Unit => s) b₀ ()
  have hsm : softmaxVec (fun _ : Unit => s) () = 1 := by
    unfold softmaxVec
    simp [(Real.exp_pos s).ne']
  rw [hsm, mul_one] at h1
  rw [← h1]
  unfold softmaxVec
  rw [sink_denom_eq]
  simp only [sinkLogits, Finset.univ_unique, PUnit.default_eq_unit, Finset.sum_singleton]
  have hes : 0 < Real.exp s := Real.exp_pos s
  have hden : 0 < Real.exp b₀ + Real.exp s := add_pos (Real.exp_pos b₀) hes
  have hrhs : 0 < 1 + Real.exp (b₀ - s) := add_pos one_pos (Real.exp_pos _)
  rw [Real.exp_sub]
  field_simp [hes.ne', hden.ne', hrhs.ne']
  ring

end AttentionSink

end AttentionIntrinsicGauge

/-! ## Part 2: RoPE Conformal Commutant Collapse (`G_RoPE ≅ (ℂˣ)^m`) & Multi-Axis `ComRoPE` Homomorphism -/

section RoPEGaugeCommutant

section PlanarRot2

/-- Standard 2×2 planar rotation matrix `R(θ)`. -/
noncomputable def rot2 (θ : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![Real.cos θ, -Real.sin θ; Real.sin θ, Real.cos θ]

/-- 2×2 conformal (scaled-rotation / complex-number) matrix `![[a, -b], [b, a]]`. -/
def conformal2 (a b : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![a, -b; b, a]

/-- Predicate that a 2×2 real matrix is conformal (represents `a + bi ∈ ℂ`). -/
def IsConformal2 (M : Matrix (Fin 2) (Fin 2) ℝ) : Prop :=
  M 0 0 = M 1 1 ∧ M 0 1 = -M 1 0

theorem rot2_zero : rot2 0 = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [rot2]

theorem rot2_add (θ φ : ℝ) : rot2 (θ + φ) = rot2 θ * rot2 φ := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [rot2, Matrix.mul_apply, Fin.sum_univ_two, Real.cos_add, Real.sin_add] <;> ring

theorem rot2_transpose (θ : ℝ) : (rot2 θ)ᵀ = rot2 (-θ) := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [rot2, Real.cos_neg, Real.sin_neg]

theorem rot2_mul_transpose (θ : ℝ) : rot2 θ * (rot2 θ)ᵀ = 1 := by
  rw [rot2_transpose, ← rot2_add, add_neg_cancel, rot2_zero]

theorem transpose_mul_rot2 (θ : ℝ) : (rot2 θ)ᵀ * rot2 θ = 1 := by
  rw [rot2_transpose, ← rot2_add, neg_add_cancel, rot2_zero]

/-- Exact Cayley–Hamilton polynomial of `rot2 θ`: `R(θ)² = (2 cos θ) • R(θ) - 1`. -/
theorem rot2_sq (θ : ℝ) : rot2 θ * rot2 θ = (2 * Real.cos θ) • rot2 θ - 1 := by
  ext i j
  have hsc := Real.sin_sq_add_cos_sq θ
  fin_cases i <;> fin_cases j <;>
    simp [rot2, Matrix.mul_apply, Fin.sum_univ_two] <;> nlinarith

theorem conformal2_zero : conformal2 0 0 = 0 := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [conformal2]

theorem conformal2_one : conformal2 1 0 = 1 := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [conformal2]

theorem conformal2_add (a b c d : ℝ) :
    conformal2 a b + conformal2 c d = conformal2 (a + c) (b + d) := by
  ext i j; fin_cases i <;> fin_cases j <;> (simp [conformal2]; try ring)

theorem conformal2_smul (r a b : ℝ) :
    r • conformal2 a b = conformal2 (r * a) (r * b) := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [conformal2]

theorem conformal2_mul (a b c d : ℝ) :
    conformal2 a b * conformal2 c d = conformal2 (a * c - b * d) (a * d + b * c) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [conformal2, Matrix.mul_apply, Fin.sum_univ_two] <;> ring

theorem conformal2_det (a b : ℝ) : (conformal2 a b).det = a ^ 2 + b ^ 2 := by
  simp [conformal2, Matrix.det_fin_two]
  ring

theorem isConformal2_iff_exists (M : Matrix (Fin 2) (Fin 2) ℝ) :
    IsConformal2 M ↔ ∃ a b : ℝ, M = conformal2 a b := by
  constructor
  · rintro ⟨h00, h01⟩
    refine ⟨M 0 0, M 1 0, ?_⟩
    ext i j
    fin_cases i <;> fin_cases j <;> simp [conformal2, h00, h01]
  · rintro ⟨a, b, rfl⟩
    exact ⟨rfl, by simp [conformal2]⟩

/-- **2×2 Rotation Commutant Characterization (`rot2_commutant_iff`):**
whenever `sin θ ≠ 0`, a 2×2 real matrix `M` commutes with `rot2 θ` iff `M` is conformal. -/
theorem rot2_commutant_iff (θ : ℝ) (hsin : Real.sin θ ≠ 0) (M : Matrix (Fin 2) (Fin 2) ℝ) :
    M * rot2 θ = rot2 θ * M ↔ IsConformal2 M := by
  constructor
  · intro h
    have h00 := congrFun (congrFun h 0) 0
    have h01 := congrFun (congrFun h 0) 1
    simp only [Matrix.mul_apply, Fin.sum_univ_two, rot2, Matrix.of_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one] at h00 h01
    have h1 : Real.sin θ * (M 0 1 + M 1 0) = 0 := by linarith
    have h2 : Real.sin θ * (M 1 1 - M 0 0) = 0 := by linarith
    have hsum := (mul_eq_zero.mp h1).resolve_left hsin
    have hdiff := (mul_eq_zero.mp h2).resolve_left hsin
    exact ⟨by linarith, by linarith⟩
  · rintro ⟨h00, h01⟩
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp [Matrix.mul_apply, Fin.sum_univ_two, rot2, h00, h01] <;> ring

/-- **Distinct-Cosine Intertwiner Vanishing (`rot2_intertwiner_zero`):**
whenever `cos θ ≠ cos φ`, any 2×2 matrix `B` intertwining `rot2 φ` and `rot2 θ` (`B R(φ) = R(θ) B`)
must be identically zero. -/
theorem rot2_intertwiner_zero (θ φ : ℝ) (hcos : Real.cos θ ≠ Real.cos φ)
    (B : Matrix (Fin 2) (Fin 2) ℝ) (h : B * rot2 φ = rot2 θ * B) :
    B = 0 := by
  have hsq : B * (rot2 φ * rot2 φ) = (rot2 θ * rot2 θ) * B := by
    calc B * (rot2 φ * rot2 φ) = (B * rot2 φ) * rot2 φ := by rw [Matrix.mul_assoc]
      _ = (rot2 θ * B) * rot2 φ := by rw [h]
      _ = rot2 θ * (B * rot2 φ) := by rw [Matrix.mul_assoc]
      _ = rot2 θ * (rot2 θ * B) := by rw [h]
      _ = (rot2 θ * rot2 θ) * B := by rw [← Matrix.mul_assoc]
  rw [rot2_sq φ, rot2_sq θ, Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_one, Matrix.one_mul,
    Matrix.mul_smul, Matrix.smul_mul, h] at hsq
  have hsmul : (2 * (Real.cos φ - Real.cos θ)) • (rot2 θ * B) = 0 := by
    have hsub : (2 * Real.cos φ) • (rot2 θ * B) - (2 * Real.cos θ) • (rot2 θ * B) = 0 := by
      have hcancel := sub_eq_zero.mpr (congrArg (· + B) hsq)
      simpa only [sub_add_cancel] using hcancel
    rw [← sub_smul] at hsub
    simpa only [mul_sub] using hsub
  have hne : 2 * (Real.cos φ - Real.cos θ) ≠ 0 := fun hz => hcos (by linarith)
  have hRB : rot2 θ * B = 0 := (smul_eq_zero.mp hsmul).resolve_left hne
  calc B = 1 * B := by rw [Matrix.one_mul]
    _ = ((rot2 θ)ᵀ * rot2 θ) * B := by rw [transpose_mul_rot2]
    _ = (rot2 θ)ᵀ * (rot2 θ * B) := by rw [Matrix.mul_assoc]
    _ = (rot2 θ)ᵀ * 0 := by rw [hRB]
    _ = 0 := Matrix.mul_zero _

end PlanarRot2

section BlockRoPE

variable {m : ℕ}

/-- Block-diagonal RoPE matrix on `m` 2-D planes with angles `θ : Fin m → ℝ`. -/
noncomputable def ropeMatrix (θ : Fin m → ℝ) :
    Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ :=
  fun p q => if p.1 = q.1 then rot2 (θ p.1) p.2 q.2 else 0

/-- Extract the `(a, b)` 2×2 block of a `(Fin m × Fin 2)` matrix `G`. -/
def blockOf (G : Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ) (a b : Fin m) :
    Matrix (Fin 2) (Fin 2) ℝ :=
  fun r c => G (a, r) (b, c)

/-- Block-diagonal conformal matrix parameterized by `z : Fin m → ℂ`. -/
def blockConformal (z : Fin m → ℂ) :
    Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ :=
  fun p q => if p.1 = q.1 then conformal2 (z p.1).re (z p.1).im p.2 q.2 else 0

theorem ropeMatrix_zero : ropeMatrix (fun _ : Fin m => (0 : ℝ)) = 1 := by
  ext ⟨a, r⟩ ⟨b, c⟩
  by_cases hab : a = b
  · subst hab
    simp [ropeMatrix, rot2_zero, Matrix.one_apply]
  · simp [ropeMatrix, hab]

theorem ropeMatrix_add (θ φ : Fin m → ℝ) :
    ropeMatrix (fun a => θ a + φ a) = ropeMatrix θ * ropeMatrix φ := by
  ext ⟨a, r⟩ ⟨b, c⟩
  rw [Matrix.mul_apply, Fintype.sum_prod_type]
  simp only [ropeMatrix]
  rw [Finset.sum_eq_single a]
  · by_cases hab : a = b
    · subst hab
      simp only [↓reduceIte, rot2_add, Matrix.mul_apply]
    · simp [hab]
  · intro x _ hxa
    have hax : a ≠ x := Ne.symm hxa
    simp [hax]
  · intro h; exact absurd (Finset.mem_univ a) h

theorem ropeMatrix_transpose (θ : Fin m → ℝ) :
    (ropeMatrix θ)ᵀ = ropeMatrix (fun a => -θ a) := by
  ext ⟨a, r⟩ ⟨b, c⟩
  by_cases hab : a = b
  · subst hab
    simp only [Matrix.transpose_apply, ropeMatrix, ↓reduceIte]
    exact congrFun (congrFun (rot2_transpose (θ a)) r) c
  · have hba : b ≠ a := Ne.symm hab
    simp [Matrix.transpose_apply, ropeMatrix, hab, hba]

theorem ropeMatrix_mul_transpose (θ : Fin m → ℝ) :
    ropeMatrix θ * (ropeMatrix θ)ᵀ = 1 := by
  rw [ropeMatrix_transpose, ← ropeMatrix_add]
  have h0 : (fun a => θ a + -θ a) = (fun _ => (0 : ℝ)) := by funext a; ring
  rw [h0, ropeMatrix_zero]

theorem transpose_mul_ropeMatrix (θ : Fin m → ℝ) :
    (ropeMatrix θ)ᵀ * ropeMatrix θ = 1 := by
  rw [ropeMatrix_transpose, ← ropeMatrix_add]
  have h0 : (fun a => -θ a + θ a) = (fun _ => (0 : ℝ)) := by funext a; ring
  rw [h0, ropeMatrix_zero]

theorem blockOf_mul_ropeMatrix (G : Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ)
    (θ : Fin m → ℝ) (a b : Fin m) :
    blockOf (G * ropeMatrix θ) a b = blockOf G a b * rot2 (θ b) := by
  ext r c
  simp only [blockOf, Matrix.mul_apply, Fintype.sum_prod_type, ropeMatrix]
  rw [Finset.sum_eq_single b]
  · simp
  · intro x _ hxb; simp [hxb]
  · intro h; exact absurd (Finset.mem_univ b) h

theorem blockOf_ropeMatrix_mul (G : Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ)
    (θ : Fin m → ℝ) (a b : Fin m) :
    blockOf (ropeMatrix θ * G) a b = rot2 (θ a) * blockOf G a b := by
  ext r c
  simp only [blockOf, Matrix.mul_apply, Fintype.sum_prod_type, ropeMatrix]
  rw [Finset.sum_eq_single a]
  · simp
  · intro x _ hxa
    have hax : a ≠ x := Ne.symm hxa
    simp [hax]
  · intro h; exact absurd (Finset.mem_univ a) h

/-- **Distinct-Frequency RoPE Block-Conformal Collapse (`rope_commutant_block_conformal`):**
for `m` rotary planes with `sin (θ a) ≠ 0` and distinct cosines `cos (θ a) ≠ cos (θ b)` (`a ≠ b`),
`G` commutes with `ropeMatrix θ` iff every off-diagonal 2×2 block is zero and every diagonal 2×2
block is conformal. -/
theorem rope_commutant_block_conformal (θ : Fin m → ℝ)
    (hsin : ∀ a : Fin m, Real.sin (θ a) ≠ 0)
    (hcos : ∀ a b : Fin m, a ≠ b → Real.cos (θ a) ≠ Real.cos (θ b))
    (G : Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ) :
    G * ropeMatrix θ = ropeMatrix θ * G ↔
      (∀ a b : Fin m, a ≠ b → blockOf G a b = 0) ∧
        (∀ a : Fin m, IsConformal2 (blockOf G a a)) := by
  constructor
  · intro hcomm
    have hblk : ∀ a b : Fin m, blockOf G a b * rot2 (θ b) = rot2 (θ a) * blockOf G a b := by
      intro a b
      rw [← blockOf_mul_ropeMatrix, ← blockOf_ropeMatrix_mul, hcomm]
    refine ⟨fun a b hab => rot2_intertwiner_zero (θ a) (θ b) (hcos a b hab) (blockOf G a b) (hblk a b),
      fun a => (rot2_commutant_iff (θ a) (hsin a) (blockOf G a a)).mp (hblk a a)⟩
  · rintro ⟨hoff, hdiag⟩
    ext ⟨a, r⟩ ⟨b, c⟩
    have h1 := congrFun (congrFun (blockOf_mul_ropeMatrix G θ a b) r) c
    have h2 := congrFun (congrFun (blockOf_ropeMatrix_mul G θ a b) r) c
    dsimp [blockOf] at h1 h2
    rw [h1, h2]
    by_cases hab : a = b
    · subst hab
      have hcomm := (rot2_commutant_iff (θ a) (hsin a) (blockOf G a a)).mpr (hdiag a)
      exact congrFun (congrFun hcomm r) c
    · rw [hoff a b hab, Matrix.zero_mul, Matrix.mul_zero]

theorem blockConformal_zero : blockConformal (0 : Fin m → ℂ) = 0 := by
  ext ⟨a, r⟩ ⟨b, c⟩
  by_cases hab : a = b
  · subst hab; simp [blockConformal, conformal2_zero]
  · simp [blockConformal, hab]

theorem blockConformal_one : blockConformal (1 : Fin m → ℂ) = 1 := by
  ext ⟨a, r⟩ ⟨b, c⟩
  by_cases hab : a = b
  · subst hab; simp [blockConformal, conformal2_one, Matrix.one_apply]
  · simp [blockConformal, hab]

theorem blockConformal_add (z w : Fin m → ℂ) :
    blockConformal (z + w) = blockConformal z + blockConformal w := by
  ext ⟨a, r⟩ ⟨b, c⟩
  by_cases hab : a = b
  · subst hab
    simp only [blockConformal, ↓reduceIte, Pi.add_apply, Complex.add_re, Complex.add_im,
      Matrix.add_apply, ← conformal2_add]
  · simp [blockConformal, hab]

theorem blockConformal_smul (r : ℝ) (z : Fin m → ℂ) :
    blockConformal (r • z) = r • blockConformal z := by
  ext ⟨a, i⟩ ⟨b, j⟩
  by_cases hab : a = b
  · subst hab
    simp only [blockConformal, ↓reduceIte, Pi.smul_apply, Complex.real_smul, Complex.mul_re,
      Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero, Complex.mul_im, add_zero,
      Matrix.smul_apply, smul_eq_mul, ← conformal2_smul]
  · simp [blockConformal, hab]

theorem blockConformal_mul (z w : Fin m → ℂ) :
    blockConformal (z * w) = blockConformal z * blockConformal w := by
  ext ⟨a, r⟩ ⟨b, c⟩
  rw [Matrix.mul_apply, Fintype.sum_prod_type]
  simp only [blockConformal]
  rw [Finset.sum_eq_single a]
  · by_cases hab : a = b
    · subst hab
      simp only [↓reduceIte, Pi.mul_apply, Complex.mul_re, Complex.mul_im, ← conformal2_mul,
        Matrix.mul_apply]
    · simp [hab]
  · intro x _ hxa
    have hax : a ≠ x := Ne.symm hxa
    simp [hax]
  · intro h; exact absurd (Finset.mem_univ a) h

theorem blockConformal_injective : Function.Injective (blockConformal (m := m)) := by
  intro z w h
  funext a
  have hre : (blockConformal z) (a, 0) (a, 0) = (blockConformal w) (a, 0) (a, 0) :=
    congrFun (congrFun h (a, 0)) (a, 0)
  have him : (blockConformal z) (a, 1) (a, 0) = (blockConformal w) (a, 1) (a, 0) :=
    congrFun (congrFun h (a, 1)) (a, 0)
  simp only [blockConformal, ↓reduceIte, conformal2, Matrix.of_apply, Matrix.cons_val_zero,
    Matrix.cons_val_one, Matrix.cons_val_fin_one] at hre him
  exact Complex.ext hre him

/-- Exact `ℂ^m` parametrization of the distinct-frequency RoPE commutant. -/
theorem rope_commutant_iff_mem_range_blockConformal (θ : Fin m → ℝ)
    (hsin : ∀ a : Fin m, Real.sin (θ a) ≠ 0)
    (hcos : ∀ a b : Fin m, a ≠ b → Real.cos (θ a) ≠ Real.cos (θ b))
    (G : Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ) :
    G * ropeMatrix θ = ropeMatrix θ * G ↔ ∃ z : Fin m → ℂ, G = blockConformal z := by
  rw [rope_commutant_block_conformal θ hsin hcos G]
  constructor
  · rintro ⟨hoff, hdiag⟩
    refine ⟨fun a => ⟨G (a, 0) (a, 0), G (a, 1) (a, 0)⟩, ?_⟩
    ext ⟨a, r⟩ ⟨b, c⟩
    by_cases hab : a = b
    · subst hab
      rcases hdiag a with ⟨h00, h01⟩
      dsimp [blockOf] at h00 h01
      fin_cases r <;> fin_cases c <;> simp [blockConformal, conformal2, h00, h01]
    · have h0 := congrFun (congrFun (hoff a b hab) r) c
      simpa [blockOf, blockConformal, hab] using h0
  · rintro ⟨z, rfl⟩
    refine ⟨?_, ?_⟩
    · intro a b hab; ext r c; simp [blockOf, blockConformal, hab]
    · intro a
      refine ⟨by simp [blockOf, blockConformal, conformal2],
        by simp [blockOf, blockConformal, conformal2]⟩

/-- Real linear subspace of all `(2m × 2m)` matrices commuting with `ropeMatrix θ`. -/
def ropeCommutant (θ : Fin m → ℝ) :
    Submodule ℝ (Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ) where
  carrier := {G | G * ropeMatrix θ = ropeMatrix θ * G}
  add_mem' {A B} hA hB := by
    change (A + B) * ropeMatrix θ = ropeMatrix θ * (A + B)
    rw [Matrix.add_mul, Matrix.mul_add, hA, hB]
  zero_mem' := by change 0 * ropeMatrix θ = ropeMatrix θ * 0; simp
  smul_mem' r {A} hA := by
    change (r • A) * ropeMatrix θ = ropeMatrix θ * (r • A)
    rw [Matrix.smul_mul, Matrix.mul_smul, hA]

/-- `ℝ`-Linear Equivalence `(Fin m → ℂ) ≃ₗ[ℝ] ropeCommutant θ` under distinct frequencies. -/
noncomputable def ropeCommutantLinearEquiv (θ : Fin m → ℝ)
    (hsin : ∀ a : Fin m, Real.sin (θ a) ≠ 0)
    (hcos : ∀ a b : Fin m, a ≠ b → Real.cos (θ a) ≠ Real.cos (θ b)) :
    (Fin m → ℂ) ≃ₗ[ℝ] ropeCommutant θ :=
  LinearEquiv.ofBijective
    ({ toFun := fun z => ⟨blockConformal z,
         (rope_commutant_iff_mem_range_blockConformal θ hsin hcos _).mpr ⟨z, rfl⟩⟩
       map_add' := fun z w => Subtype.ext (blockConformal_add z w)
       map_smul' := fun r z => Subtype.ext (blockConformal_smul r z) } :
      (Fin m → ℂ) →ₗ[ℝ] ropeCommutant θ)
    ⟨fun _ _ h => blockConformal_injective (congrArg Subtype.val h),
     fun ⟨G, hG⟩ => by
       obtain ⟨z, hz⟩ := (rope_commutant_iff_mem_range_blockConformal θ hsin hcos G).mp hG
       exact ⟨z, Subtype.ext hz.symm⟩⟩

/-- Exact ambient `QK` matrix dimension `4 * m ^ 2`. -/
theorem matrix_finrank_eq :
    Module.finrank ℝ (Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ) = 4 * m ^ 2 := by
  rw [Module.finrank_matrix, Module.finrank_self, Fintype.card_prod, Fintype.card_fin,
    Fintype.card_fin]
  ring

/-- **Exact Dimension Collapse (`4m² → 2m` DoFs):** the distinct-frequency RoPE commutant has real
dimension `2 * m`. -/
theorem ropeCommutant_finrank (θ : Fin m → ℝ)
    (hsin : ∀ a : Fin m, Real.sin (θ a) ≠ 0)
    (hcos : ∀ a b : Fin m, a ≠ b → Real.cos (θ a) ≠ Real.cos (θ b)) :
    Module.finrank ℝ (ropeCommutant θ) = 2 * m := by
  rw [← (ropeCommutantLinearEquiv θ hsin hcos).finrank_eq, Module.finrank_pi_fintype,
    Complex.finrank_real_complex, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
    smul_eq_mul]
  ring

/-- Subgroup `G_RoPE` of invertible `(2m × 2m)` matrices commuting with `ropeMatrix θ`. -/
def ropeCommutantUnits (θ : Fin m → ℝ) :
    Subgroup (Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ)ˣ where
  carrier := {G | (G : Matrix _ _ ℝ) * ropeMatrix θ = ropeMatrix θ * (G : Matrix _ _ ℝ)}
  mul_mem' {A B} hA hB := by
    change ((A : Matrix _ _ ℝ) * (B : Matrix _ _ ℝ)) * ropeMatrix θ =
      ropeMatrix θ * ((A : Matrix _ _ ℝ) * (B : Matrix _ _ ℝ))
    rw [Matrix.mul_assoc, hB, ← Matrix.mul_assoc, hA, Matrix.mul_assoc]
  one_mem' := by change (1 : Matrix _ _ ℝ) * ropeMatrix θ = ropeMatrix θ * 1; simp
  inv_mem' {A} hA := by
    change (↑A⁻¹ : Matrix _ _ ℝ) * ropeMatrix θ = ropeMatrix θ * (↑A⁻¹ : Matrix _ _ ℝ)
    calc (↑A⁻¹ : Matrix _ _ ℝ) * ropeMatrix θ
        = (↑A⁻¹ : Matrix _ _ ℝ) * (ropeMatrix θ * 1) := by rw [Matrix.mul_one]
      _ = (↑A⁻¹ : Matrix _ _ ℝ) * (ropeMatrix θ * ((A : Matrix _ _ ℝ) * (↑A⁻¹ : Matrix _ _ ℝ))) := by
          rw [← Units.val_mul, mul_inv_cancel, Units.val_one]
      _ = (↑A⁻¹ : Matrix _ _ ℝ) * ((ropeMatrix θ * (A : Matrix _ _ ℝ)) * (↑A⁻¹ : Matrix _ _ ℝ)) := by
          rw [Matrix.mul_assoc]
      _ = (↑A⁻¹ : Matrix _ _ ℝ) * (((A : Matrix _ _ ℝ) * ropeMatrix θ) * (↑A⁻¹ : Matrix _ _ ℝ)) := by
          rw [hA]
      _ = ((↑A⁻¹ : Matrix _ _ ℝ) * (A : Matrix _ _ ℝ)) * (ropeMatrix θ * (↑A⁻¹ : Matrix _ _ ℝ)) := by
          simp only [Matrix.mul_assoc]
      _ = ropeMatrix θ * (↑A⁻¹ : Matrix _ _ ℝ) := by
          rw [← Units.val_mul, inv_mul_cancel, Units.val_one, Matrix.one_mul]

/-- **Exact Group Isomorphism `G_RoPE ≅ (ℂˣ)^m` (`ropeCommutantUnitsEquiv`).** -/
noncomputable def ropeCommutantUnitsEquiv (θ : Fin m → ℝ)
    (hsin : ∀ a : Fin m, Real.sin (θ a) ≠ 0)
    (hcos : ∀ a b : Fin m, a ≠ b → Real.cos (θ a) ≠ Real.cos (θ b)) :
    (Fin m → ℂˣ) ≃* ropeCommutantUnits θ :=
  MulEquiv.ofBijective
    ({ toFun := fun u =>
         ⟨⟨blockConformal (fun a => (u a : ℂ)),
           blockConformal (fun a => (↑(u a)⁻¹ : ℂ)),
           by rw [← blockConformal_mul]; convert blockConformal_one; ext a; simp,
           by rw [← blockConformal_mul]; convert blockConformal_one; ext a; simp⟩,
          (rope_commutant_iff_mem_range_blockConformal θ hsin hcos _).mpr
            ⟨fun a => (u a : ℂ), rfl⟩⟩
       map_one' := by
         apply Subtype.ext; apply Units.ext
         change blockConformal (fun _ : Fin m => (1 : ℂ)) = 1
         exact blockConformal_one
       map_mul' := fun u v => by
         apply Subtype.ext; apply Units.ext
         change blockConformal (fun a => (u a : ℂ) * (v a : ℂ)) =
           blockConformal (fun a => (u a : ℂ)) * blockConformal (fun a => (v a : ℂ))
         exact blockConformal_mul _ _ } :
      (Fin m → ℂˣ) →* ropeCommutantUnits θ)
    ⟨fun u v h => by
       have hval : blockConformal (fun a => (u a : ℂ)) = blockConformal (fun a => (v a : ℂ)) :=
         congrArg (fun x : ropeCommutantUnits θ => x.val.val) h
       have hfun := blockConformal_injective hval
       funext a
       exact Units.ext (congrFun hfun a),
     fun ⟨G, hG⟩ => by
       have hG_comm : (G : Matrix _ _ ℝ) * ropeMatrix θ = ropeMatrix θ * (G : Matrix _ _ ℝ) := hG
       have hGinv_comm :
           (↑G⁻¹ : Matrix _ _ ℝ) * ropeMatrix θ = ropeMatrix θ * (↑G⁻¹ : Matrix _ _ ℝ) :=
         (ropeCommutantUnits θ).inv_mem hG
       obtain ⟨z, hz⟩ :=
         (rope_commutant_iff_mem_range_blockConformal θ hsin hcos (G : Matrix _ _ ℝ)).mp hG_comm
       obtain ⟨w, hw⟩ :=
         (rope_commutant_iff_mem_range_blockConformal θ hsin hcos (↑G⁻¹ : Matrix _ _ ℝ)).mp hGinv_comm
       have hzw : z * w = 1 := blockConformal_injective (by
         rw [blockConformal_mul, ← hz, ← hw, ← Units.val_mul, mul_inv_cancel, Units.val_one,
           blockConformal_one])
       have hwz : w * z = 1 := blockConformal_injective (by
         rw [blockConformal_mul, ← hw, ← hz, ← Units.val_mul, inv_mul_cancel, Units.val_one,
           blockConformal_one])
       refine ⟨fun a => ⟨z a, w a, congrFun hzw a, congrFun hwz a⟩, ?_⟩
       apply Subtype.ext; apply Units.ext
       exact hz.symm⟩

end BlockRoPE

section RelativeOffsetAndComRoPE

variable {d : Type*} [Fintype d] [DecidableEq d]

private theorem dotProduct_mulVec_eq_iff (A B : Matrix d d ℝ) :
    (∀ q x : d → ℝ, dotProduct q (A *ᵥ x) = dotProduct q (B *ᵥ x)) ↔ A = B := by
  constructor
  · intro h
    ext i j
    have hij := h (Pi.single i 1) (Pi.single j 1)
    simpa [dotProduct, Matrix.mulVec, Pi.single_apply] using hij
  · intro h q x; rw [h]

omit [DecidableEq d] in
private theorem dotProduct_left_mulVec (A B : Matrix d d ℝ) (q x : d → ℝ) :
    dotProduct (A *ᵥ q) (B *ᵥ x) = dotProduct q ((Aᵀ * B) *ᵥ x) := by
  rw [← Matrix.vecMul_transpose, Matrix.dotProduct_mulVec, Matrix.vecMul_vecMul,
    ← Matrix.dotProduct_mulVec]

/-- **Relative-Offset Matrix Equivalence (`relative_offset_iff_mul_transpose`).** -/
theorem relative_offset_iff_mul_transpose (R : ℤ → Matrix d d ℝ) :
    (∀ p k : ℤ, ∀ q x : d → ℝ,
      dotProduct (R p *ᵥ q) (R k *ᵥ x) = dotProduct q (R (k - p) *ᵥ x)) ↔
      (∀ p k : ℤ, (R p)ᵀ * R k = R (k - p)) := by
  constructor
  · intro h p k
    refine (dotProduct_mulVec_eq_iff ((R p)ᵀ * R k) (R (k - p))).mp ?_
    intro q x
    rw [← dotProduct_left_mulVec]
    exact h p k q x
  · intro h p k q x
    rw [dotProduct_left_mulVec, h p k]

/-- **Relative-Offset Orthogonal Homomorphism (`relative_offset_iff_orth_hom`).** -/
theorem relative_offset_iff_orth_hom (R : ℤ → Matrix d d ℝ)
    (horth : ∀ p : ℤ, R p * (R p)ᵀ = 1) :
    (∀ p k : ℤ, ∀ q x : d → ℝ,
      dotProduct (R p *ᵥ q) (R k *ᵥ x) = dotProduct q (R (k - p) *ᵥ x)) ↔
      (R 0 = 1 ∧ (∀ p : ℤ, (R p)ᵀ = R (-p)) ∧ (∀ p k : ℤ, R (p + k) = R p * R k)) := by
  rw [relative_offset_iff_mul_transpose]
  constructor
  · intro h
    have hR0_left : (R 0)ᵀ * R 0 = 1 := mul_eq_one_comm.mp (horth 0)
    have h0 : R 0 = 1 := by
      have := h 0 0; rw [sub_self, hR0_left] at this; exact this.symm
    have hinv : ∀ p : ℤ, (R p)ᵀ = R (-p) := by
      intro p; have := h p 0; rw [h0, Matrix.mul_one, zero_sub] at this; exact this
    have hhom : ∀ p k : ℤ, R (p + k) = R p * R k := by
      intro p k
      have := h (-p) k
      rw [sub_neg_eq_add, add_comm k p, ← hinv p, Matrix.transpose_transpose] at this
      exact this.symm
    exact ⟨h0, hinv, hhom⟩
  · rintro ⟨_, hinv, hhom⟩ p k
    rw [hinv p, ← hhom (-p) k, neg_add_eq_sub]

/-- **Multi-Axis `ComRoPE` Commutativity `iff`:**
given two orthogonal 1-axis relative-offset representations `R₁, R₂`, the 2-axis composite
`R(p₁, p₂) = R₁(p₁) R₂(p₂)` satisfies 2-D relative-offset invariance **if and only if** `R₁(a)`
and `R₂(b)` commute for all `a, b : ℤ`. -/
theorem comrope_two_axis_iff_commute (R₁ R₂ : ℤ → Matrix d d ℝ)
    (h1o : ∀ p : ℤ, R₁ p * (R₁ p)ᵀ = 1)
    (h2o : ∀ p : ℤ, R₂ p * (R₂ p)ᵀ = 1)
    (h1r : ∀ p k : ℤ, (R₁ p)ᵀ * R₁ k = R₁ (k - p))
    (h2r : ∀ p k : ℤ, (R₂ p)ᵀ * R₂ k = R₂ (k - p)) :
    (∀ p₁ p₂ k₁ k₂ : ℤ, ∀ q x : d → ℝ,
      dotProduct ((R₁ p₁ * R₂ p₂) *ᵥ q) ((R₁ k₁ * R₂ k₂) *ᵥ x) =
        dotProduct q ((R₁ (k₁ - p₁) * R₂ (k₂ - p₂)) *ᵥ x)) ↔
      (∀ a b : ℤ, R₁ a * R₂ b = R₂ b * R₁ a) := by
  have h1hom := (relative_offset_iff_orth_hom R₁ h1o).mp
    ((relative_offset_iff_mul_transpose R₁).mpr h1r)
  have h2hom := (relative_offset_iff_orth_hom R₂ h2o).mp
    ((relative_offset_iff_mul_transpose R₂).mpr h2r)
  have hmat :
      (∀ p₁ p₂ k₁ k₂ : ℤ, ∀ q x : d → ℝ,
        dotProduct ((R₁ p₁ * R₂ p₂) *ᵥ q) ((R₁ k₁ * R₂ k₂) *ᵥ x) =
          dotProduct q ((R₁ (k₁ - p₁) * R₂ (k₂ - p₂)) *ᵥ x)) ↔
      (∀ p₁ p₂ k₁ k₂ : ℤ,
        (R₁ p₁ * R₂ p₂)ᵀ * (R₁ k₁ * R₂ k₂) = R₁ (k₁ - p₁) * R₂ (k₂ - p₂)) := by
    constructor
    · intro h p₁ p₂ k₁ k₂
      refine (dotProduct_mulVec_eq_iff _ _).mp fun q x => ?_
      rw [← dotProduct_left_mulVec]
      exact h p₁ p₂ k₁ k₂ q x
    · intro h p₁ p₂ k₁ k₂ q x
      rw [dotProduct_left_mulVec, h p₁ p₂ k₁ k₂]
  rw [hmat]
  constructor
  · intro h a b
    have hab := h 0 (-b) a 0
    rw [sub_zero, zero_sub, neg_neg, h1hom.1, Matrix.one_mul, h2hom.1, Matrix.mul_one,
      h2hom.2.1 (-b), neg_neg] at hab
    exact hab.symm
  · intro hcomm p₁ p₂ k₁ k₂
    calc (R₁ p₁ * R₂ p₂)ᵀ * (R₁ k₁ * R₂ k₂)
        = (R₂ p₂)ᵀ * (R₁ p₁)ᵀ * (R₁ k₁ * R₂ k₂) := by rw [Matrix.transpose_mul]
      _ = (R₂ p₂)ᵀ * (((R₁ p₁)ᵀ * R₁ k₁) * R₂ k₂) := by simp only [Matrix.mul_assoc]
      _ = (R₂ p₂)ᵀ * (R₁ (k₁ - p₁) * R₂ k₂) := by rw [h1r p₁ k₁]
      _ = (R₂ (-p₂) * R₁ (k₁ - p₁)) * R₂ k₂ := by rw [h2hom.2.1 p₂, Matrix.mul_assoc]
      _ = (R₁ (k₁ - p₁) * R₂ (-p₂)) * R₂ k₂ := by rw [hcomm (k₁ - p₁) (-p₂)]
      _ = R₁ (k₁ - p₁) * (R₂ (-p₂) * R₂ k₂) := by rw [Matrix.mul_assoc]
      _ = R₁ (k₁ - p₁) * R₂ (k₂ - p₂) := by rw [← h2hom.2.2 (-p₂) k₂, neg_add_eq_sub]

/-- **Standard Multi-Plane RoPE Inhabitant:** `p ↦ ropeMatrix (fun a => (p : ℝ) * ω a)` satisfies
the exact orthogonal relative-offset homomorphism law. -/
theorem ropeMatrix_relative_offset {m : ℕ} (ω : Fin m → ℝ) (p k : ℤ)
    (q x : Fin m × Fin 2 → ℝ) :
    let R : ℤ → Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ :=
      fun t => ropeMatrix (fun a => (t : ℝ) * ω a)
    (R p)ᵀ * R k = R (k - p) ∧
      dotProduct (R p *ᵥ q) (R k *ᵥ x) = dotProduct q (R (k - p) *ᵥ x) := by
  intro R
  have hmul : (R p)ᵀ * R k = R (k - p) := by
    dsimp [R]
    rw [ropeMatrix_transpose, ← ropeMatrix_add]
    congr 1; funext a; push_cast; ring
  refine ⟨hmul, ?_⟩
  rw [dotProduct_left_mulVec, hmul]

end RelativeOffsetAndComRoPE

end RoPEGaugeCommutant

/-! ## Part 3: RoPE Relative-Lag Fourier Algebra & Context-Extension (`YaRN` vs. `PI`) Distortion -/

section RoPELagFourierAndContextScaling

/-- **Exact Multi-Plane `RoPE` Relative-Lag Cosine-Sine Expansion:**
decomposes `∑_r ⟨rot2(p_q ω_r) q_r, rot2(p_k ω_r) k_r⟩` into an exact trigonometric Fourier series
in the relative token lag `Δp = p_q - p_k`. -/
theorem rope_lag_fourier_cosine_sine_expansion {m : ℕ}
    (ω : Fin m → ℝ) (p_q p_k : ℝ) (q k : Fin m → Fin 2 → ℝ) :
    (∑ r : Fin m, ∑ j : Fin 2,
      (∑ a : Fin 2, rot2 (p_q * ω r) j a * q r a) *
      (∑ b : Fin 2, rot2 (p_k * ω r) j b * k r b)) =
    ∑ r : Fin m,
      ((q r 0 * k r 0 + q r 1 * k r 1) * Real.cos ((p_q - p_k) * ω r) +
       (q r 0 * k r 1 - q r 1 * k r 0) * Real.sin ((p_q - p_k) * ω r)) := by
  refine Finset.sum_congr rfl fun r _ => ?_
  have hcos_sub :
      Real.cos ((p_q - p_k) * ω r) =
        Real.cos (p_q * ω r) * Real.cos (p_k * ω r) + Real.sin (p_q * ω r) * Real.sin (p_k * ω r) := by
    rw [sub_mul, Real.cos_sub]
  have hsin_sub :
      Real.sin ((p_q - p_k) * ω r) =
        Real.sin (p_q * ω r) * Real.cos (p_k * ω r) - Real.cos (p_q * ω r) * Real.sin (p_k * ω r) := by
    rw [sub_mul, Real.sin_sub]
  simp only [Fin.sum_univ_two, rot2, Matrix.of_apply, Matrix.cons_val_zero, Matrix.cons_val_one]
  rw [hcos_sub, hsin_sub]
  ring

/-- **`SO(2)` RoPE Plane Gauge Invariance & Brahmagupta–Fibonacci Parseval Law:**
jointly rotating `q` and `k` by `rot2 φ` leaves both `(A, B)` Fourier amplitudes identically
unchanged and conserves `A² + B² = ‖q‖² ‖k‖²`. -/
theorem rope_fourier_amplitudes_rot2_gauge_invariant
    (φ : ℝ) (q k : Fin 2 → ℝ) :
    let q' : Fin 2 → ℝ := fun j => ∑ a : Fin 2, rot2 φ j a * q a
    let k' : Fin 2 → ℝ := fun j => ∑ b : Fin 2, rot2 φ j b * k b
    (q' 0 * k' 0 + q' 1 * k' 1 = q 0 * k 0 + q 1 * k 1) ∧
      (q' 1 * k' 0 - q' 0 * k' 1 = q 1 * k 0 - q 0 * k 1) ∧
      ((q 0 * k 0 + q 1 * k 1) ^ 2 + (q 1 * k 0 - q 0 * k 1) ^ 2 =
        (q 0 ^ 2 + q 1 ^ 2) * (k 0 ^ 2 + k 1 ^ 2)) := by
  intro q' k'
  have htrig : Real.cos φ ^ 2 + Real.sin φ ^ 2 = 1 := Real.cos_sq_add_sin_sq φ
  refine ⟨?_, ?_, ?_⟩
  · dsimp [q', k']
    simp only [Fin.sum_univ_two, rot2, Matrix.of_apply, Matrix.cons_val_zero, Matrix.cons_val_one]
    linear_combination (q 0 * k 0 + q 1 * k 1) * htrig
  · dsimp [q', k']
    simp only [Fin.sum_univ_two, rot2, Matrix.of_apply, Matrix.cons_val_zero, Matrix.cons_val_one]
    linear_combination (q 1 * k 0 - q 0 * k 1) * htrig
  · ring

/-- **Lag-0 Syntax vs. Lag-1 Induction Separation Witness:**
`A_syn = ![1, 1]` and `A_ind = ![1, -1]` on frequencies `ω = ![0, π]` have identical lag-blind
squared norms (`2 = 2`), yet `K_syn(0) = 2, K_syn(1) = 0` whereas `K_ind(0) = 0, K_ind(1) = 2`. -/
theorem lag0_vs_lag1_fourier_induction_separation_witness :
    let ω : Fin 2 → ℝ := ![0, Real.pi]
    let A_syn : Fin 2 → ℝ := ![1, 1]
    let A_ind : Fin 2 → ℝ := ![1, -1]
    (∑ r : Fin 2, (A_syn r) ^ 2 = ∑ r : Fin 2, (A_ind r) ^ 2) ∧
      (∑ r : Fin 2, A_syn r * Real.cos (0 * ω r) = 2) ∧
      (∑ r : Fin 2, A_syn r * Real.cos (1 * ω r) = 0) ∧
      (∑ r : Fin 2, A_ind r * Real.cos (0 * ω r) = 0) ∧
      (∑ r : Fin 2, A_ind r * Real.cos (1 * ω r) = 2) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> simp [Fin.sum_univ_two] <;> ring

private theorem cos_sub_sq_add_sin_sub_sq (α β : ℝ) :
    (Real.cos α - Real.cos β) ^ 2 + (Real.sin α - Real.sin β) ^ 2 =
      (2 * Real.sin ((α - β) / 2)) ^ 2 := by
  let θ : ℝ := (α - β) / 2
  have hαβ : α - β = 2 * θ := by dsimp [θ]; ring
  have h1 := Real.cos_sq_add_sin_sq α
  have h2 := Real.cos_sq_add_sin_sq β
  have h3 := Real.cos_sub α β
  have h4 := Real.cos_two_mul θ
  have h5 := Real.cos_sq_add_sin_sq θ
  rw [hαβ] at h3
  have hexp_lhs :
      (Real.cos α - Real.cos β) ^ 2 + (Real.sin α - Real.sin β) ^ 2 =
        (Real.cos α ^ 2 + Real.sin α ^ 2) + (Real.cos β ^ 2 + Real.sin β ^ 2) -
          2 * (Real.cos α * Real.cos β + Real.sin α * Real.sin β) := by ring
  have hexp_rhs : (2 * Real.sin θ) ^ 2 = 4 * Real.sin θ ^ 2 := by ring
  change (Real.cos α - Real.cos β) ^ 2 + (Real.sin α - Real.sin β) ^ 2 = (2 * Real.sin θ) ^ 2
  linarith

private theorem plane_fourier_chord_bound (q₀ q₁ k₀ k₁ α β : ℝ) :
    let A := q₀ * k₀ + q₁ * k₁
    let B := q₀ * k₁ - q₁ * k₀
    |A * (Real.cos α - Real.cos β) + B * (Real.sin α - Real.sin β)| ≤
      Real.sqrt ((q₀ ^ 2 + q₁ ^ 2) * (k₀ ^ 2 + k₁ ^ 2)) * min 2 |α - β| := by
  intro A B
  let Δc : ℝ := Real.cos α - Real.cos β
  let Δs : ℝ := Real.sin α - Real.sin β
  let R_qk : ℝ := (q₀ ^ 2 + q₁ ^ 2) * (k₀ ^ 2 + k₁ ^ 2)
  let M : ℝ := min 2 |α - β|
  have hR_nn : 0 ≤ R_qk := mul_nonneg (by positivity) (by positivity)
  have hM_nn : 0 ≤ M := le_min (by norm_num) (abs_nonneg _)
  have hchord_le : 2 * |Real.sin ((α - β) / 2)| ≤ M := by
    refine le_min ?_ ?_
    · have hs1 := Real.abs_sin_le_one ((α - β) / 2); linarith
    · have hsa : |Real.sin ((α - β) / 2)| ≤ |(α - β) / 2| := Real.abs_sin_le_abs
      have habs_div : |(α - β) / 2| = |α - β| / 2 := by
        rw [abs_div, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
      rw [habs_div] at hsa
      linarith
  have hchord_sq : Δc ^ 2 + Δs ^ 2 ≤ M ^ 2 := by
    have htrig := cos_sub_sq_add_sin_sub_sq α β
    have habs_sin : (2 * Real.sin ((α - β) / 2)) ^ 2 = (2 * |Real.sin ((α - β) / 2)|) ^ 2 := by
      rw [mul_pow, mul_pow, sq_abs]
    calc Δc ^ 2 + Δs ^ 2
        = (2 * |Real.sin ((α - β) / 2)|) ^ 2 := by dsimp [Δc, Δs]; rw [htrig, habs_sin]
      _ ≤ M ^ 2 := pow_le_pow_left₀ (by positivity) hchord_le 2
  have hbf : (A * Δc + B * Δs) ^ 2 ≤ R_qk * (Δc ^ 2 + Δs ^ 2) := by
    have hid : R_qk * (Δc ^ 2 + Δs ^ 2) - (A * Δc + B * Δs) ^ 2 = (A * Δs - B * Δc) ^ 2 := by
      dsimp [R_qk, A, B]; ring
    linarith [sq_nonneg (A * Δs - B * Δc)]
  have hsq_final : (A * Δc + B * Δs) ^ 2 ≤ R_qk * M ^ 2 :=
    hbf.trans (mul_le_mul_of_nonneg_left hchord_sq hR_nn)
  have hsqrt := Real.sqrt_le_sqrt hsq_final
  rw [Real.sqrt_sq_eq_abs, Real.sqrt_mul hR_nn, Real.sqrt_sq hM_nn] at hsqrt
  exact hsqrt

/-- **Sharp `RoPE` Frequency-Warp Logit Distortion Bound:**
bounds attention `QK` logit drift under any frequency warp `ω ↦ ω_tilde` at lag `Δp = p_q - p_k`
with sharp unit chord constant `min(2, |Δp| · |ω̃_r - ω_r|)`. -/
theorem rope_frequency_warp_lag_logit_distortion_bound {m : ℕ}
    (ω ω_tilde : Fin m → ℝ) (p_q p_k : ℝ) (q k : Fin m → Fin 2 → ℝ) :
    |(∑ r : Fin m, ∑ j : Fin 2,
        (∑ a : Fin 2, rot2 (p_q * ω_tilde r) j a * q r a) *
        (∑ b : Fin 2, rot2 (p_k * ω_tilde r) j b * k r b)) -
      (∑ r : Fin m, ∑ j : Fin 2,
        (∑ a : Fin 2, rot2 (p_q * ω r) j a * q r a) *
        (∑ b : Fin 2, rot2 (p_k * ω r) j b * k r b))| ≤
      ∑ r : Fin m,
        Real.sqrt ((q r 0 ^ 2 + q r 1 ^ 2) * (k r 0 ^ 2 + k r 1 ^ 2)) *
          min 2 (|p_q - p_k| * |ω_tilde r - ω r|) := by
  rw [rope_lag_fourier_cosine_sine_expansion ω_tilde p_q p_k q k,
    rope_lag_fourier_cosine_sine_expansion ω p_q p_k q k,
    ← Finset.sum_sub_distrib]
  refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
  refine Finset.sum_le_sum fun r _ => ?_
  have hrew :
      ((q r 0 * k r 0 + q r 1 * k r 1) * Real.cos ((p_q - p_k) * ω_tilde r) +
        (q r 0 * k r 1 - q r 1 * k r 0) * Real.sin ((p_q - p_k) * ω_tilde r)) -
      ((q r 0 * k r 0 + q r 1 * k r 1) * Real.cos ((p_q - p_k) * ω r) +
        (q r 0 * k r 1 - q r 1 * k r 0) * Real.sin ((p_q - p_k) * ω r)) =
      (q r 0 * k r 0 + q r 1 * k r 1) *
        (Real.cos ((p_q - p_k) * ω_tilde r) - Real.cos ((p_q - p_k) * ω r)) +
      (q r 0 * k r 1 - q r 1 * k r 0) *
        (Real.sin ((p_q - p_k) * ω_tilde r) - Real.sin ((p_q - p_k) * ω r)) := by ring
  rw [hrew]
  have hp := plane_fourier_chord_bound (q r 0) (q r 1) (k r 0) (k r 1)
    ((p_q - p_k) * ω_tilde r) ((p_q - p_k) * ω r)
  have hdiff_abs : |(p_q - p_k) * ω_tilde r - (p_q - p_k) * ω r| =
      |p_q - p_k| * |ω_tilde r - ω r| := by rw [← mul_sub, abs_mul]
  rwa [hdiff_abs] at hp

/-- **`YaRN` High-Frequency Invariance Law:**
preserving `ω_yarn r = ω r` on every active high-frequency plane `r ∈ S_high` yields identically
zero logit distortion at every lag. -/
theorem yarn_high_freq_planes_exact_lag_invariance {m : ℕ}
    (S_high : Finset (Fin m)) (ω ω_yarn : Fin m → ℝ)
    (hyarn : ∀ r ∈ S_high, ω_yarn r = ω r)
    (p_q p_k : ℝ) (q k : Fin m → Fin 2 → ℝ)
    (hq_supp : ∀ r ∉ S_high, q r = 0) :
    (∑ r : Fin m, ∑ j : Fin 2,
      (∑ a : Fin 2, rot2 (p_q * ω_yarn r) j a * q r a) *
      (∑ b : Fin 2, rot2 (p_k * ω_yarn r) j b * k r b)) =
    ∑ r : Fin m, ∑ j : Fin 2,
      (∑ a : Fin 2, rot2 (p_q * ω r) j a * q r a) *
      (∑ b : Fin 2, rot2 (p_k * ω r) j b * k r b) := by
  refine Finset.sum_congr rfl fun r _ => ?_
  by_cases hr : r ∈ S_high
  · rw [hyarn r hr]
  · rw [hq_supp r hr]; simp

/-- **Position Interpolation (`PI`) Lag-1 Induction Destruction Witness:**
at `ω₀ = π`, `Δp = 1`, `q = ![1, 0], k = ![-1, 0]` achieves score `+1`, whereas `2×` uniform
Position Interpolation `ω_pi = π / 2` collapses the `Δp = 1` score to `0`. -/
theorem pi_destroys_lag1_induction_plane_witness :
    let ω₀ : ℝ := Real.pi
    let ω_pi : ℝ := Real.pi / 2
    let q : Fin 2 → ℝ := ![1, 0]
    let k : Fin 2 → ℝ := ![-1, 0]
    (∑ j : Fin 2, (∑ a : Fin 2, rot2 (1 * ω₀) j a * q a) * (∑ b : Fin 2, rot2 (0 * ω₀) j b * k b) = 1) ∧
      (∑ j : Fin 2, (∑ a : Fin 2, rot2 (1 * ω_pi) j a * q a) * (∑ b : Fin 2, rot2 (0 * ω_pi) j b * k b) = 0) := by
  intro ω₀ ω_pi q k
  dsimp [ω₀, ω_pi, q, k]
  refine ⟨?_, ?_⟩ <;>
    simp [Fin.sum_univ_two, rot2, Matrix.of_apply, Matrix.cons_val_zero, Matrix.cons_val_one]

/-- **Signed Two-Hop Lag-Contrast Biclustering:**
separates `H_syn × H'_syn` (`< 0`), `H_ind × H'_ind` (`> 0`), and cross-blocks (`= 0`) via
`T_diff(h, h') = ∑_i S_up(h, i) * (|K1(i, h')| - |K0(i, h')|)`. -/
theorem signed_two_hop_lag_contrast_biclustering_exact
    {H N : ℕ}
    (H_syn H_ind H'_syn H'_ind : Finset (Fin H))
    (N_syn N_ind : Finset (Fin N))
    (_hN_disj : Disjoint N_syn N_ind)
    (S_up : Fin H → Fin N → ℝ)
    (K0 K1 : Fin N → Fin H → ℝ)
    (hS_nn : ∀ h i, 0 ≤ S_up h i)
    (hS_syn_supp : ∀ h ∈ H_syn, ∀ i ∉ N_syn, S_up h i = 0)
    (hS_ind_supp : ∀ h ∈ H_ind, ∀ i ∉ N_ind, S_up h i = 0)
    (hK_syn_cross : ∀ i ∈ N_syn, ∀ h' ∈ H'_ind, K0 i h' = 0 ∧ K1 i h' = 0)
    (hK_ind_cross : ∀ i ∈ N_ind, ∀ h' ∈ H'_syn, K0 i h' = 0 ∧ K1 i h' = 0)
    (hK_syn_dom : ∀ h ∈ H_syn, ∀ h' ∈ H'_syn, ∃ i ∈ N_syn, 0 < S_up h i ∧ |K1 i h'| < |K0 i h'|)
    (hK_syn_le : ∀ i ∈ N_syn, ∀ h' ∈ H'_syn, |K1 i h'| ≤ |K0 i h'|)
    (hK_ind_dom : ∀ h ∈ H_ind, ∀ h' ∈ H'_ind, ∃ i ∈ N_ind, 0 < S_up h i ∧ |K0 i h'| < |K1 i h'|)
    (hK_ind_le : ∀ i ∈ N_ind, ∀ h' ∈ H'_ind, |K0 i h'| ≤ |K1 i h'|) :
    let T_diff : Fin H → Fin H → ℝ := fun h h' => ∑ i : Fin N, S_up h i * (|K1 i h'| - |K0 i h'|)
    (∀ h ∈ H_syn, ∀ h' ∈ H'_syn, T_diff h h' < 0) ∧
      (∀ h ∈ H_ind, ∀ h' ∈ H'_ind, 0 < T_diff h h') ∧
      (∀ h ∈ H_syn, ∀ h' ∈ H'_ind, T_diff h h' = 0) ∧
      (∀ h ∈ H_ind, ∀ h' ∈ H'_syn, T_diff h h' = 0) := by
  intro T_diff
  have hrestrict_syn : ∀ h ∈ H_syn, ∀ h' : Fin H,
      T_diff h h' = ∑ i ∈ N_syn, S_up h i * (|K1 i h'| - |K0 i h'|) := by
    intro h hh h'
    dsimp [T_diff]; symm
    refine Finset.sum_subset (Finset.subset_univ N_syn) fun i _ hi => ?_
    rw [hS_syn_supp h hh i hi, zero_mul]
  have hrestrict_ind : ∀ h ∈ H_ind, ∀ h' : Fin H,
      T_diff h h' = ∑ i ∈ N_ind, S_up h i * (|K1 i h'| - |K0 i h'|) := by
    intro h hh h'
    dsimp [T_diff]; symm
    refine Finset.sum_subset (Finset.subset_univ N_ind) fun i _ hi => ?_
    rw [hS_ind_supp h hh i hi, zero_mul]
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro h hh h' hh'
    rw [hrestrict_syn h hh h']
    rcases hK_syn_dom h hh h' hh' with ⟨i₀, hi₀, hS₀, hlt₀⟩
    have hsplit := Finset.add_sum_erase N_syn (fun i => S_up h i * (|K1 i h'| - |K0 i h'|)) hi₀
    rw [← hsplit]
    have hterm_neg : S_up h i₀ * (|K1 i₀ h'| - |K0 i₀ h'|) < 0 :=
      mul_neg_of_pos_of_neg hS₀ (by linarith)
    have hrest_np : ∑ i ∈ N_syn.erase i₀, S_up h i * (|K1 i h'| - |K0 i h'|) ≤ 0 := by
      refine Finset.sum_nonpos fun i hi => ?_
      have hi_in : i ∈ N_syn := Finset.mem_of_mem_erase hi
      exact mul_nonpos_of_nonneg_of_nonpos (hS_nn h i) (by linarith [hK_syn_le i hi_in h' hh'])
    linarith
  · intro h hh h' hh'
    rw [hrestrict_ind h hh h']
    rcases hK_ind_dom h hh h' hh' with ⟨i₀, hi₀, hS₀, hlt₀⟩
    have hsplit_ind := Finset.add_sum_erase N_ind (fun i => S_up h i * (|K1 i h'| - |K0 i h'|)) hi₀
    rw [← hsplit_ind]
    have hterm_pos : 0 < S_up h i₀ * (|K1 i₀ h'| - |K0 i₀ h'|) :=
      mul_pos hS₀ (by linarith)
    have hrest_nn : 0 ≤ ∑ i ∈ N_ind.erase i₀, S_up h i * (|K1 i h'| - |K0 i h'|) := by
      refine Finset.sum_nonneg fun i hi => ?_
      have hi_in : i ∈ N_ind := Finset.mem_of_mem_erase hi
      exact mul_nonneg (hS_nn h i) (by linarith [hK_ind_le i hi_in h' hh'])
    linarith
  · intro h hh h' hh'
    rw [hrestrict_syn h hh h']
    refine Finset.sum_eq_zero fun i hi => ?_
    rcases hK_syn_cross i hi h' hh' with ⟨h0, h1⟩
    simp [h0, h1]
  · intro h hh h' hh'
    rw [hrestrict_ind h hh h']
    refine Finset.sum_eq_zero fun i hi => ?_
    rcases hK_ind_cross i hi h' hh' with ⟨h0, h1⟩
    simp [h0, h1]

end RoPELagFourierAndContextScaling

/-! ## Part 4: Multi-Head Latent Attention (MLA) Absorption, Decoupled-RoPE Obstruction, GQA Wreath Symmetry & `H¹` Bottleneck Cap -/

section MLALatentAttentionGauge

section MLAAbsorption

variable {d dk dc dv K H : Type*}
  [Fintype d] [Fintype dk] [Fintype dc] [Fintype dv] [Fintype K] [Fintype H]

/-- Unabsorbed MLA per-head key logit `⟨W_Q q, W_UK c⟩`. -/
def mlaKeyLogit (W_Q : Matrix dk d ℝ) (W_UK : Matrix dk dc ℝ) (q : d → ℝ) (c : dc → ℝ) : ℝ :=
  dotProduct (W_Q *ᵥ q) (W_UK *ᵥ c)

/-- Absorbed MLA query matrix `W_Q_abs = W_UKᵀ W_Q` acting directly on the cached latent `c`. -/
def mlaAbsorbedQuery (W_Q : Matrix dk d ℝ) (W_UK : Matrix dk dc ℝ) : Matrix dc d ℝ :=
  W_UKᵀ * W_Q

/-- Absorbed MLA output-value matrix `W_OV_abs = W_O W_UV`. -/
def mlaAbsorbedOV (W_O : Matrix d dv ℝ) (W_UV : Matrix dv dc ℝ) : Matrix d dc ℝ :=
  W_O * W_UV

/-- Unabsorbed single-head MLA value readout. -/
def mlaHeadValueOut (W_O : Matrix d dv ℝ) (W_UV : Matrix dv dc ℝ)
    (A : K → ℝ) (c : K → dc → ℝ) : d → ℝ :=
  W_O *ᵥ (∑ t : K, A t • (W_UV *ᵥ c t))

/-- Absorbed single-head MLA value readout: pool latents first, then apply `W_O W_UV` once. -/
def mlaHeadValueOutAbsorbed (W_O : Matrix d dv ℝ) (W_UV : Matrix dv dc ℝ)
    (A : K → ℝ) (c : K → dc → ℝ) : d → ℝ :=
  mlaAbsorbedOV W_O W_UV *ᵥ (∑ t : K, A t • c t)

/-- Unabsorbed multi-head MLA layer output across heads `H` sharing one latent cache `c`. -/
def mlaMultiHeadOut (W_O : H → Matrix d dv ℝ) (W_UV : H → Matrix dv dc ℝ)
    (A : H → K → ℝ) (c : K → dc → ℝ) : d → ℝ :=
  ∑ h : H, mlaHeadValueOut (W_O h) (W_UV h) (A h) c

/-- Absorbed multi-head MLA layer output across heads `H` sharing one latent cache `c`. -/
def mlaMultiHeadOutAbsorbed (W_O : H → Matrix d dv ℝ) (W_UV : H → Matrix dv dc ℝ)
    (A : H → K → ℝ) (c : K → dc → ℝ) : d → ℝ :=
  ∑ h : H, mlaHeadValueOutAbsorbed (W_O h) (W_UV h) (A h) c

omit [Fintype dv] [Fintype K] [Fintype H] in
/-- **Exact MLA Key-Cache Weight Absorption:** `⟨W_Q q, W_UK c⟩ = ⟨(W_UKᵀ W_Q) q, c⟩`. -/
theorem mla_key_weight_absorption (W_Q : Matrix dk d ℝ) (W_UK : Matrix dk dc ℝ)
    (q : d → ℝ) (c : dc → ℝ) :
    mlaKeyLogit W_Q W_UK q c = dotProduct (mlaAbsorbedQuery W_Q W_UK *ᵥ q) c := by
  unfold mlaKeyLogit mlaAbsorbedQuery
  rw [Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose, Matrix.mulVec_mulVec]

omit [Fintype dv] [Fintype K] [Fintype H] in
/-- **Batch Matrix Form of MLA Key Absorption.** -/
theorem mla_key_matrix_absorption {Q : Type*} (X_Q : Matrix Q d ℝ) (C : Matrix K dc ℝ)
    (W_Q : Matrix dk d ℝ) (W_UK : Matrix dk dc ℝ) :
    (X_Q * W_Qᵀ) * (C * W_UKᵀ)ᵀ = (X_Q * (mlaAbsorbedQuery W_Q W_UK)ᵀ) * Cᵀ := by
  unfold mlaAbsorbedQuery
  rw [Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.transpose_mul,
    Matrix.transpose_transpose]
  simp only [Matrix.mul_assoc]

omit [Fintype d] [Fintype dk] [Fintype H] in
/-- **Exact MLA Value-Cache Weight Absorption.** -/
theorem mla_value_weight_absorption (W_O : Matrix d dv ℝ) (W_UV : Matrix dv dc ℝ)
    (A : K → ℝ) (c : K → dc → ℝ) :
    mlaHeadValueOut W_O W_UV A c = mlaHeadValueOutAbsorbed W_O W_UV A c := by
  unfold mlaHeadValueOut mlaHeadValueOutAbsorbed mlaAbsorbedOV
  rw [Matrix.mulVec_sum, Matrix.mulVec_sum]
  refine Finset.sum_congr rfl fun t _ => ?_
  rw [Matrix.mulVec_smul, Matrix.mulVec_smul, Matrix.mulVec_mulVec]

omit [Fintype d] [Fintype dk] in
/-- **Multi-Head MLA Value Absorption.** -/
theorem mla_multihead_value_absorption (W_O : H → Matrix d dv ℝ) (W_UV : H → Matrix dv dc ℝ)
    (A : H → K → ℝ) (c : K → dc → ℝ) :
    mlaMultiHeadOut W_O W_UV A c = mlaMultiHeadOutAbsorbed W_O W_UV A c := by
  unfold mlaMultiHeadOut mlaMultiHeadOutAbsorbed
  exact Finset.sum_congr rfl fun h _ => mla_value_weight_absorption (W_O h) (W_UV h) (A h) c

omit [Fintype d] [Fintype dk] in
/-- Zero-residual statement of multi-head MLA value absorption. -/
theorem mla_multihead_absorption_residual_zero (W_O : H → Matrix d dv ℝ) (W_UV : H → Matrix dv dc ℝ)
    (A : H → K → ℝ) (c : K → dc → ℝ) :
    mlaMultiHeadOut W_O W_UV A c - mlaMultiHeadOutAbsorbed W_O W_UV A c = 0 := by
  rw [mla_multihead_value_absorption, sub_self]

end MLAAbsorption

section DecoupledRoPEObstruction

/-- Coupled-RoPE MLA logit where relative RoPE `R(p), R(k)` is applied directly after `W_Q`, `W_UK`. -/
noncomputable def coupledRoPELogit {d m : ℕ}
    (W_Q W_UK : Matrix (Fin m × Fin 2) (Fin d) ℝ)
    (ω : Fin m → ℝ) (p k : ℤ) (q c : Fin d → ℝ) : ℝ :=
  dotProduct
    (ropeMatrix (fun a => (p : ℝ) * ω a) *ᵥ (W_Q *ᵥ q))
    (ropeMatrix (fun a => (k : ℝ) * ω a) *ᵥ (W_UK *ᵥ c))

theorem coupledRoPELogit_eq_relative {d m : ℕ}
    (W_Q W_UK : Matrix (Fin m × Fin 2) (Fin d) ℝ)
    (ω : Fin m → ℝ) (p k : ℤ) (q c : Fin d → ℝ) :
    coupledRoPELogit W_Q W_UK ω p k q c =
      dotProduct (W_Q *ᵥ q)
        ((ropeMatrix (fun a => ((k - p : ℤ) : ℝ) * ω a) * W_UK) *ᵥ c) := by
  unfold coupledRoPELogit
  rw [(ropeMatrix_relative_offset ω p k (W_Q *ᵥ q) (W_UK *ᵥ c)).2, Matrix.mulVec_mulVec]

theorem coupledRoPELogit_eq_kernel {d m : ℕ}
    (W_Q W_UK : Matrix (Fin m × Fin 2) (Fin d) ℝ)
    (ω : Fin m → ℝ) (p k : ℤ) (q c : Fin d → ℝ) :
    coupledRoPELogit W_Q W_UK ω p k q c =
      dotProduct q ((W_Qᵀ * ropeMatrix (fun a => ((k - p : ℤ) : ℝ) * ω a) * W_UK) *ᵥ c) := by
  rw [coupledRoPELogit_eq_relative]
  calc dotProduct (W_Q *ᵥ q) ((ropeMatrix (fun a => ((k - p : ℤ) : ℝ) * ω a) * W_UK) *ᵥ c)
      = dotProduct q (W_Qᵀ *ᵥ ((ropeMatrix (fun a => ((k - p : ℤ) : ℝ) * ω a) * W_UK) *ᵥ c)) := by
          rw [dotProduct_comm, Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose, dotProduct_comm]
    _ = dotProduct q ((W_Qᵀ * ropeMatrix (fun a => ((k - p : ℤ) : ℝ) * ω a) * W_UK) *ᵥ c) := by
          rw [Matrix.mulVec_mulVec, Matrix.mul_assoc]

private theorem ropeMatrix_int_comm_of_unit {m : ℕ} (ω : Fin m → ℝ)
    (W_UK : Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ)
    (h1 : ropeMatrix ω * W_UK = W_UK * ropeMatrix ω) (Δ : ℤ) :
    ropeMatrix (fun a => (Δ : ℝ) * ω a) * W_UK = W_UK * ropeMatrix (fun a => (Δ : ℝ) * ω a) := by
  have hneg : ropeMatrix (fun a => -(ω a)) * W_UK = W_UK * ropeMatrix (fun a => -(ω a)) := by
    have hL : ropeMatrix (fun a => -(ω a)) * ropeMatrix ω = 1 := by
      rw [← ropeMatrix_transpose, transpose_mul_ropeMatrix]
    have hR : ropeMatrix ω * ropeMatrix (fun a => -(ω a)) = 1 := by
      rw [← ropeMatrix_transpose, ropeMatrix_mul_transpose]
    calc ropeMatrix (fun a => -(ω a)) * W_UK
        = ropeMatrix (fun a => -(ω a)) * (W_UK * (ropeMatrix ω * ropeMatrix (fun a => -(ω a)))) := by
            rw [hR, Matrix.mul_one]
      _ = ropeMatrix (fun a => -(ω a)) * ((W_UK * ropeMatrix ω) * ropeMatrix (fun a => -(ω a))) := by
            rw [Matrix.mul_assoc]
      _ = ropeMatrix (fun a => -(ω a)) * ((ropeMatrix ω * W_UK) * ropeMatrix (fun a => -(ω a))) := by
            rw [h1]
      _ = ((ropeMatrix (fun a => -(ω a)) * ropeMatrix ω) * W_UK) * ropeMatrix (fun a => -(ω a)) := by
            simp only [Matrix.mul_assoc]
      _ = W_UK * ropeMatrix (fun a => -(ω a)) := by
            rw [hL, Matrix.one_mul]
  have hnat : ∀ n : ℕ,
      ropeMatrix (fun a => (n : ℝ) * ω a) * W_UK = W_UK * ropeMatrix (fun a => (n : ℝ) * ω a) := by
    intro n
    induction n with
    | zero =>
        have h0 : (fun a : Fin m => ((0 : ℕ) : ℝ) * ω a) = (fun _ => (0 : ℝ)) := by funext a; simp
        rw [h0, ropeMatrix_zero, Matrix.one_mul, Matrix.mul_one]
    | succ k ih =>
        have hstep : (fun a : Fin m => ((k + 1 : ℕ) : ℝ) * ω a) =
            (fun a => ((k : ℕ) : ℝ) * ω a + ω a) := by funext a; push_cast; ring
        rw [hstep, ropeMatrix_add, Matrix.mul_assoc, h1, ← Matrix.mul_assoc, ih, Matrix.mul_assoc]
  cases Δ with
  | ofNat n => simpa using hnat n
  | negSucc n =>
      have hns : (fun a : Fin m => ((Int.negSucc n : ℤ) : ℝ) * ω a) =
          (fun a => ((n + 1 : ℕ) : ℝ) * (-(ω a))) := by funext a; push_cast; ring
      rw [hns]; clear hns
      induction (n + 1) with
      | zero =>
          have h0 : (fun a : Fin m => ((0 : ℕ) : ℝ) * -(ω a)) = (fun _ => (0 : ℝ)) := by funext a; simp
          rw [h0, ropeMatrix_zero, Matrix.one_mul, Matrix.mul_one]
      | succ k ih =>
          have hstep : (fun a : Fin m => ((k + 1 : ℕ) : ℝ) * -(ω a)) =
              (fun a => ((k : ℕ) : ℝ) * -(ω a) + -(ω a)) := by funext a; push_cast; ring
          rw [hstep, ropeMatrix_add, Matrix.mul_assoc, hneg, ← Matrix.mul_assoc, ih, Matrix.mul_assoc]

/-- **Algebraic Coupled-RoPE Commutant Obstruction (`coupled_rope_commutant_obstruction_iff`):**
pushing relative RoPE uniformly past `W_UK` onto the cached latent holds iff `W_UK` lies in the
`2m`-DoF block-conformal subgroup (zero cross-frequency mixing, conformal diagonal blocks). -/
theorem coupled_rope_commutant_obstruction_iff {m : ℕ} (ω : Fin m → ℝ)
    (hsin : ∀ a : Fin m, Real.sin (ω a) ≠ 0)
    (hcos : ∀ a b : Fin m, a ≠ b → Real.cos (ω a) ≠ Real.cos (ω b))
    (W_UK : Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ) :
    (∀ Δ : ℤ, ropeMatrix (fun a => (Δ : ℝ) * ω a) * W_UK =
        W_UK * ropeMatrix (fun a => (Δ : ℝ) * ω a)) ↔
      (∀ a b : Fin m, a ≠ b → blockOf W_UK a b = 0) ∧
        (∀ a : Fin m, IsConformal2 (blockOf W_UK a a)) := by
  constructor
  · intro h
    have h1 := h 1
    have hω : (fun a : Fin m => ((1 : ℤ) : ℝ) * ω a) = ω := by funext a; simp
    rw [hω] at h1
    exact (rope_commutant_block_conformal ω hsin hcos W_UK).mp h1.symm
  · intro hbc Δ
    have h1 : ropeMatrix ω * W_UK = W_UK * ropeMatrix ω :=
      ((rope_commutant_block_conformal ω hsin hcos W_UK).mpr hbc).symm
    exact ropeMatrix_int_comm_of_unit ω W_UK h1 Δ

/-- **Position-Independent Absorbed-Matrix Obstruction `iff`.** -/
theorem coupled_rope_static_matrix_iff {d m : ℕ}
    (W_Q W_UK : Matrix (Fin m × Fin 2) (Fin d) ℝ) (ω : Fin m → ℝ) :
    (∃ M : Matrix (Fin d) (Fin d) ℝ,
        ∀ p k : ℤ, ∀ q c : Fin d → ℝ,
          coupledRoPELogit W_Q W_UK ω p k q c = dotProduct (M *ᵥ q) c) ↔
      (∀ Δ : ℤ, W_Qᵀ * ropeMatrix (fun a => (Δ : ℝ) * ω a) * W_UK = W_Qᵀ * W_UK) := by
  constructor
  · rintro ⟨M, hM⟩ Δ
    have heq_dot : ∀ q c : Fin d → ℝ,
        dotProduct q ((W_Qᵀ * ropeMatrix (fun a => (Δ : ℝ) * ω a) * W_UK) *ᵥ c) =
          dotProduct q ((W_Qᵀ * W_UK) *ᵥ c) := by
      intro q c
      have hΔ := hM 0 Δ q c
      have h0 := hM 0 0 q c
      rw [coupledRoPELogit_eq_kernel] at hΔ h0
      simp only [sub_zero] at hΔ h0
      have hz : (fun a : Fin m => ((0 : ℤ) : ℝ) * ω a) = (fun _ => (0 : ℝ)) := by funext a; simp
      rw [hz, ropeMatrix_zero, Matrix.mul_one] at h0
      linarith
    ext i j
    have hij := heq_dot (Pi.single i 1) (Pi.single j 1)
    simpa [Matrix.mulVec_single, Pi.single_apply] using hij
  · intro hconst
    refine ⟨W_UKᵀ * W_Q, fun p k q c => ?_⟩
    rw [coupledRoPELogit_eq_kernel, hconst (k - p)]
    calc dotProduct q ((W_Qᵀ * W_UK) *ᵥ c)
        = dotProduct (W_Q *ᵥ q) (W_UK *ᵥ c) := by
            rw [← Matrix.mulVec_mulVec, Matrix.dotProduct_mulVec, Matrix.vecMul_transpose]
      _ = dotProduct ((W_UKᵀ * W_Q) *ᵥ q) c := mla_key_weight_absorption W_Q W_UK q c

/-- Elementary 2-plane cross-frequency mixing matrix (`blockOf 0 1 = I₂`, zero elsewhere). -/
def crossPlaneMix : Matrix (Fin 2 × Fin 2) (Fin 2 × Fin 2) ℝ :=
  fun p q => if p.1 = 0 ∧ q.1 = 1 ∧ p.2 = q.2 then 1 else 0

/-- **Explicit Frequency-Mixing Impossibility Witness (`coupled_rope_frequency_mixing_impossible`).** -/
theorem coupled_rope_frequency_mixing_impossible (ω : Fin 2 → ℝ)
    (hcos_ne : Real.cos (ω 0) ≠ Real.cos (ω 1))
    (hcos0 : Real.cos (ω 0) ≠ 1) :
    (ropeMatrix ω * crossPlaneMix ≠ crossPlaneMix * ropeMatrix ω) ∧
      ¬ ∃ M : Matrix (Fin 2 × Fin 2) (Fin 2 × Fin 2) ℝ,
        ∀ p k : ℤ, ∀ q c : Fin 2 × Fin 2 → ℝ,
          dotProduct (ropeMatrix (fun a => (p : ℝ) * ω a) *ᵥ q)
            (ropeMatrix (fun a => (k : ℝ) * ω a) *ᵥ (crossPlaneMix *ᵥ c)) =
          dotProduct (M *ᵥ q) c := by
  constructor
  · intro hcomm
    have hblk : blockOf crossPlaneMix 0 1 * rot2 (ω 1) = rot2 (ω 0) * blockOf crossPlaneMix 0 1 := by
      rw [← blockOf_mul_ropeMatrix, ← blockOf_ropeMatrix_mul, hcomm]
    have hzero : blockOf crossPlaneMix 0 1 = 0 :=
      rot2_intertwiner_zero (ω 0) (ω 1) hcos_ne (blockOf crossPlaneMix 0 1) hblk
    have h00 := congrFun (congrFun hzero 0) 0
    simp [blockOf, crossPlaneMix] at h00
  · rintro ⟨M, hM⟩
    have h1 := hM 0 1 (Pi.single (0, 0) 1) (Pi.single (1, 0) 1)
    have h0 := hM 0 0 (Pi.single (0, 0) 1) (Pi.single (1, 0) 1)
    have hmix : crossPlaneMix *ᵥ Pi.single (1, 0) (1 : ℝ) = Pi.single (0, 0) 1 := by
      ext ⟨a, r⟩
      simp only [Matrix.mulVec_single, Pi.single_apply, Prod.mk.injEq]
      fin_cases a <;> fin_cases r <;> simp [crossPlaneMix]
    have hrel1 : dotProduct (ropeMatrix (fun a => ((0 : ℤ) : ℝ) * ω a) *ᵥ Pi.single (0, 0) 1)
        (ropeMatrix (fun a => ((1 : ℤ) : ℝ) * ω a) *ᵥ (crossPlaneMix *ᵥ Pi.single (1, 0) 1)) =
        Real.cos (ω 0) := by
      rw [(ropeMatrix_relative_offset ω 0 1 _ _).2, hmix]
      simp [Matrix.mulVec_single, ropeMatrix, rot2]
    have hrel0 : dotProduct (ropeMatrix (fun a => ((0 : ℤ) : ℝ) * ω a) *ᵥ Pi.single (0, 0) 1)
        (ropeMatrix (fun a => ((0 : ℤ) : ℝ) * ω a) *ᵥ (crossPlaneMix *ᵥ Pi.single (1, 0) 1)) = 1 := by
      rw [(ropeMatrix_relative_offset ω 0 0 _ _).2, hmix]
      simp [Matrix.mulVec_single, ropeMatrix, rot2]
    rw [hrel1] at h1
    rw [hrel0] at h0
    exact hcos0 (h1.trans h0.symm)

/-- Decoupled `[NoPE ‖ RoPE]` MLA logit. -/
noncomputable def decoupledMLALogit {d dk dc m : ℕ}
    (W_Q_nope : Matrix (Fin dk) (Fin d) ℝ) (W_UK : Matrix (Fin dk) (Fin dc) ℝ)
    (W_Q_rope W_KR : Matrix (Fin m × Fin 2) (Fin d) ℝ)
    (ω : Fin m → ℝ) (p k : ℤ) (q xk : Fin d → ℝ) (c : Fin dc → ℝ) : ℝ :=
  mlaKeyLogit W_Q_nope W_UK q c +
    dotProduct
      (ropeMatrix (fun a => (p : ℝ) * ω a) *ᵥ (W_Q_rope *ᵥ q))
      (ropeMatrix (fun a => (k : ℝ) * ω a) *ᵥ (W_KR *ᵥ xk))

/-- **Exact Decoupled-RoPE Restoration (`decoupled_rope_exact_absorption`).** -/
theorem decoupled_rope_exact_absorption {d dk dc m : ℕ}
    (W_Q_nope : Matrix (Fin dk) (Fin d) ℝ) (W_UK : Matrix (Fin dk) (Fin dc) ℝ)
    (W_Q_rope W_KR : Matrix (Fin m × Fin 2) (Fin d) ℝ)
    (ω : Fin m → ℝ) (p k : ℤ) (q xk : Fin d → ℝ) (c : Fin dc → ℝ) :
    decoupledMLALogit W_Q_nope W_UK W_Q_rope W_KR ω p k q xk c =
      dotProduct (mlaAbsorbedQuery W_Q_nope W_UK *ᵥ q) c +
        dotProduct (W_Q_rope *ᵥ q)
          (ropeMatrix (fun a => ((k - p : ℤ) : ℝ) * ω a) *ᵥ (W_KR *ᵥ xk)) := by
  unfold decoupledMLALogit
  rw [mla_key_weight_absorption W_Q_nope W_UK q c,
    (ropeMatrix_relative_offset ω p k (W_Q_rope *ᵥ q) (W_KR *ᵥ xk)).2]

end DecoupledRoPEObstruction

section MLAGaugeAndGQA

/-- **MLA Shared-Latent `GL(d_c)` Gauge Invariance.** -/
theorem mla_shared_latent_gl_invariant {d dk dc dv H : Type*}
    [Fintype d] [Fintype dk] [Fintype dc] [Fintype dv] [DecidableEq dc]
    (W_DKV : Matrix dc d ℝ) (W_UK : H → Matrix dk dc ℝ) (W_UV : H → Matrix dv dc ℝ)
    (G Ginv : Matrix dc dc ℝ) (hG : Ginv * G = 1) :
    (∀ h : H, (W_UK h * Ginv) * (G * W_DKV) = W_UK h * W_DKV) ∧
      (∀ h : H, (W_UV h * Ginv) * (G * W_DKV) = W_UV h * W_DKV) := by
  constructor <;> intro h <;>
    rw [Matrix.mul_assoc, ← Matrix.mul_assoc Ginv G W_DKV, hG, Matrix.one_mul]

/-- Effective batch logit matrix of an MLA head. -/
def mlaHeadLogits {Q K d dk dc : Type*} [Fintype d] [Fintype dk] [Fintype dc]
    (X_Q : Matrix Q d ℝ) (X_K : Matrix K d ℝ)
    (W_Q : Matrix dk d ℝ) (W_UK : Matrix dk dc ℝ) (W_DKV : Matrix dc d ℝ) : Matrix Q K ℝ :=
  (X_Q * W_Qᵀ) * (X_K * (W_UK * W_DKV)ᵀ)ᵀ

/-- **Shared-Latent `GL(d_c)` Invariance of Softmax, Intrinsic Interaction & Hodge–Dobrushin Contraction.** -/
theorem mla_shared_latent_logits_and_hodge_invariant {Q K d dk dc : Type*}
    [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K]
    [Fintype d] [Fintype dk] [Fintype dc] [DecidableEq dc]
    (X_Q : Matrix Q d ℝ) (X_K : Matrix K d ℝ)
    (W_Q : Matrix dk d ℝ) (W_UK : Matrix dk dc ℝ) (W_DKV : Matrix dc d ℝ)
    (G Ginv : Matrix dc dc ℝ) (hG : Ginv * G = 1) {β : ℝ} (hβ : 0 ≤ β) :
    let L := mlaHeadLogits X_Q X_K W_Q W_UK W_DKV
    let L' := mlaHeadLogits X_Q X_K W_Q (W_UK * Ginv) (G * W_DKV)
    L' = L ∧
      rowSoftmax L' = rowSoftmax L ∧
      intrinsicInteraction (rowSoftmax L') = intrinsicInteraction (rowSoftmax L) ∧
      hodgeOscillation L' = hodgeOscillation L ∧
      dobrushinCoeff (rowSoftmaxTemp β L') ≤ Real.tanh (β * hodgeOscillation L / 4) := by
  intro L L'
  have hL : L' = L := by
    dsimp only [L, L', mlaHeadLogits]
    rw [Matrix.mul_assoc W_UK Ginv (G * W_DKV), ← Matrix.mul_assoc Ginv G W_DKV, hG, Matrix.one_mul]
  refine ⟨hL, by rw [hL], by rw [hL], by rw [hL], ?_⟩
  rw [hL]
  exact (dobrushin_rowSoftmaxTemp_le_tanh_hodge β hβ L).1

/-- **Multi-Head MLA Value Output `GL(d_c)` Gauge Invariance.** -/
theorem mla_shared_latent_multihead_out_invariant {d dc dv K H : Type*}
    [Fintype d] [Fintype dc] [Fintype dv] [Fintype K] [Fintype H] [DecidableEq dc]
    (W_DKV : Matrix dc d ℝ) (W_UV : H → Matrix dv dc ℝ) (W_O : H → Matrix d dv ℝ)
    (A : H → K → ℝ) (X : K → d → ℝ)
    (G Ginv : Matrix dc dc ℝ) (hG : Ginv * G = 1) :
    mlaMultiHeadOut W_O (fun h => W_UV h * Ginv) A (fun t => (G * W_DKV) *ᵥ X t) =
      mlaMultiHeadOut W_O W_UV A (fun t => W_DKV *ᵥ X t) := by
  unfold mlaMultiHeadOut mlaHeadValueOut
  refine Finset.sum_congr rfl fun h _ => ?_
  congr 1
  refine Finset.sum_congr rfl fun t _ => ?_
  congr 1
  rw [Matrix.mulVec_mulVec, Matrix.mulVec_mulVec, Matrix.mul_assoc,
    ← Matrix.mul_assoc Ginv G W_DKV, hG, Matrix.one_mul]

/-- **Per-Head `GL(d_k)` `QK` Gauge Invariance inside MLA.** -/
theorem mla_per_head_qk_gl_invariant {Q K d dk dc : Type*}
    [Fintype d] [Fintype dk] [Fintype dc] [DecidableEq dk]
    (X_Q : Matrix Q d ℝ) (X_K : Matrix K d ℝ)
    (W_Q : Matrix dk d ℝ) (W_UK : Matrix dk dc ℝ) (W_DKV : Matrix dc d ℝ)
    (G Ginv : Matrix dk dk ℝ) (hG : G * Ginv = 1) :
    mlaHeadLogits X_Q X_K (Gᵀ * W_Q) (Ginv * W_UK) W_DKV =
      mlaHeadLogits X_Q X_K W_Q W_UK W_DKV := by
  unfold mlaHeadLogits
  have h1 : X_Q * (Gᵀ * W_Q)ᵀ = (X_Q * W_Qᵀ) * G := by
    rw [Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.mul_assoc]
  have h2 : X_K * ((Ginv * W_UK) * W_DKV)ᵀ = (X_K * (W_UK * W_DKV)ᵀ) * Ginvᵀ := by
    rw [Matrix.mul_assoc Ginv W_UK W_DKV, Matrix.transpose_mul, Matrix.mul_assoc]
  rw [h1, h2]
  exact qkLogits_gl_gauge_invariant (X_Q * W_Qᵀ) (X_K * (W_UK * W_DKV)ᵀ) G Ginv hG

/-- **MLA Shared-Latent Balanced-Gram Weight-Decay Optimality (`iff`).** -/
theorem mla_shared_latent_balanced_gram_iff {m_kv dc d : ℕ}
    (W_UKV : Matrix (Fin m_kv) (Fin dc) ℝ) (W_DKV : Matrix (Fin dc) (Fin d) ℝ) :
    W_UKVᵀ * W_UKV = W_DKV * W_DKVᵀ ↔
      ∀ G : (Matrix (Fin dc) (Fin dc) ℝ)ˣ,
        factorFrobCost W_UKV W_DKV ≤ factorFrobCost (W_UKV * G.val) (G.inv * W_DKV) :=
  factor_optimal_iff_balanced_gram W_UKV W_DKV

/-- **Grouped-Query Attention (GQA) Continuous `(GL(d_k))^g × (GL(d_v))^g` Gauge Invariance.** -/
theorem gqa_continuous_gauge_invariant {g r : ℕ} {Q K d dk dv : Type*}
    [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K]
    [Fintype d] [Fintype dk] [Fintype dv] [DecidableEq dk] [DecidableEq dv]
    (X_Q : Matrix Q d ℝ) (X_K : Matrix K d ℝ)
    (W_Q : Fin g × Fin r → Matrix d dk ℝ) (W_K : Fin g → Matrix d dk ℝ)
    (W_V : Fin g → Matrix d dv ℝ) (W_O : Fin g × Fin r → Matrix dv d ℝ)
    (G_K G_Kinv : Fin g → Matrix dk dk ℝ) (hGK : ∀ a, G_K a * G_Kinv a = 1)
    (G_V G_Vinv : Fin g → Matrix dv dv ℝ) (hGV : ∀ a, G_V a * G_Vinv a = 1) :
    (∀ a : Fin g, ∀ j : Fin r,
      let L := (X_Q * W_Q (a, j)) * (X_K * W_K a)ᵀ
      let L' := (X_Q * (W_Q (a, j) * G_K a)) * (X_K * (W_K a * (G_Kinv a)ᵀ))ᵀ
      L' = L ∧ hodgeOscillation L' = hodgeOscillation L) ∧
    (∑ p : Fin g × Fin r,
      Matrix.of (rowSoftmax ((X_Q * (W_Q p * G_K p.1)) * (X_K * (W_K p.1 * (G_Kinv p.1)ᵀ))ᵀ)) *
        X_K * ((W_V p.1 * G_V p.1) * (G_Vinv p.1 * W_O p)) =
      ∑ p : Fin g × Fin r,
        Matrix.of (rowSoftmax ((X_Q * W_Q p) * (X_K * W_K p.1)ᵀ)) *
          X_K * (W_V p.1 * W_O p)) := by
  have hlogits : ∀ p : Fin g × Fin r,
      (X_Q * (W_Q p * G_K p.1)) * (X_K * (W_K p.1 * (G_Kinv p.1)ᵀ))ᵀ =
        (X_Q * W_Q p) * (X_K * W_K p.1)ᵀ := by
    intro p
    rw [← Matrix.mul_assoc X_Q (W_Q p) (G_K p.1), ← Matrix.mul_assoc X_K (W_K p.1) (G_Kinv p.1)ᵀ]
    exact qkLogits_gl_gauge_invariant (X_Q * W_Q p) (X_K * W_K p.1) (G_K p.1) (G_Kinv p.1) (hGK p.1)
  have hov : ∀ p : Fin g × Fin r,
      (W_V p.1 * G_V p.1) * (G_Vinv p.1 * W_O p) = W_V p.1 * W_O p := by
    intro p
    rw [Matrix.mul_assoc, ← Matrix.mul_assoc (G_V p.1) (G_Vinv p.1) (W_O p), hGV p.1, Matrix.one_mul]
  refine ⟨fun a j => ?_, ?_⟩
  · have h := hlogits (a, j)
    exact ⟨h, by rw [h]⟩
  · refine Finset.sum_congr rfl fun p _ => ?_
    rw [hlogits p, hov p]

/-- Wreath-product head permutation `(σ, τ) ∈ S_g ⋉ (S_r)^g` acting on GQA heads `(a, j)`. -/
def gqaWreathPerm {g r : ℕ} (σ : Equiv.Perm (Fin g)) (τ : Fin g → Equiv.Perm (Fin r)) :
    Equiv.Perm (Fin g × Fin r) where
  toFun p := (σ p.1, τ p.1 p.2)
  invFun p := (σ.symm p.1, (τ (σ.symm p.1)).symm p.2)
  left_inv p := by simp
  right_inv p := by simp

theorem gqaWreathPerm_trans {g r : ℕ}
    (σ₁ σ₂ : Equiv.Perm (Fin g)) (τ₁ τ₂ : Fin g → Equiv.Perm (Fin r)) :
    (gqaWreathPerm σ₂ τ₂).trans (gqaWreathPerm σ₁ τ₁) =
      gqaWreathPerm (σ₂.trans σ₁) (fun a => (τ₂ a).trans (τ₁ (σ₂ a))) := by
  ext ⟨a, j⟩ <;> rfl

/-- **Exact GQA Discrete Wreath-Product Symmetry Cardinality:** `|S_g ⋉ (S_r)^g| = g! · (r!)^g`. -/
theorem gqa_wreath_group_card (g r : ℕ) :
    Fintype.card (Equiv.Perm (Fin g) × (Fin g → Equiv.Perm (Fin r))) =
      Nat.factorial g * (Nat.factorial r) ^ g := by
  rw [Fintype.card_prod, Fintype.card_perm, Fintype.card_fin,
    Fintype.card_fun, Fintype.card_perm, Fintype.card_fin, Fintype.card_fin]

/-- **GQA Discrete Wreath-Product Head-Permutation Invariance.** -/
theorem gqa_wreath_permutation_invariant {g r : ℕ} {Q K d dk dv : Type*}
    [Fintype K] [Fintype d] [Fintype dk] [Fintype dv]
    (X_Q : Matrix Q d ℝ) (X_K : Matrix K d ℝ)
    (W_Q : Fin g × Fin r → Matrix d dk ℝ) (W_K : Fin g → Matrix d dk ℝ)
    (W_V : Fin g → Matrix d dv ℝ) (W_O : Fin g × Fin r → Matrix dv d ℝ)
    (σ : Equiv.Perm (Fin g)) (τ : Fin g → Equiv.Perm (Fin r)) :
    let π := gqaWreathPerm σ τ
    ∑ p : Fin g × Fin r,
        Matrix.of (rowSoftmax ((X_Q * W_Q (π p)) * (X_K * W_K (σ p.1))ᵀ)) *
          X_K * (W_V (σ p.1) * W_O (π p)) =
      ∑ p : Fin g × Fin r,
        Matrix.of (rowSoftmax ((X_Q * W_Q p) * (X_K * W_K p.1)ᵀ)) *
          X_K * (W_V p.1 * W_O p) := by
  intro π
  exact Equiv.sum_comp π (fun p : Fin g × Fin r =>
    Matrix.of (rowSoftmax ((X_Q * W_Q p) * (X_K * W_K p.1)ᵀ)) *
      X_K * (W_V p.1 * W_O p))

end MLAGaugeAndGQA

section SharedBottleneckH1Cap

/-- Total multi-head MLA value-projection linear map acting on `x ∈ ℝ^d` with head weights `w`. -/
noncomputable def mlaTotalOVLinear {d dc dv : ℕ} {H : Type*} [Fintype H]
    (W_DKV : Matrix (Fin dc) (Fin d) ℝ)
    (W_UV : H → Matrix (Fin dv) (Fin dc) ℝ)
    (W_O : H → Matrix (Fin d) (Fin dv) ℝ)
    (w : H → ℝ) : (Fin d → ℝ) →ₗ[ℝ] (Fin d → ℝ) :=
  (∑ h : H, w h • Matrix.mulVecLin (W_O h * W_UV h)).comp (Matrix.mulVecLin W_DKV)

/-- **Shared-`d_c` Effective Rank Bottleneck Cap:** regardless of head count `|H|` and head value
dimension `dv`, the total multi-head MLA value map has rank at most `dc`. -/
theorem mla_total_ov_finrank_le {d dc dv : ℕ} {H : Type*} [Fintype H]
    (W_DKV : Matrix (Fin dc) (Fin d) ℝ)
    (W_UV : H → Matrix (Fin dv) (Fin dc) ℝ)
    (W_O : H → Matrix (Fin d) (Fin dv) ℝ)
    (w : H → ℝ) :
    Module.finrank ℝ (LinearMap.range (mlaTotalOVLinear W_DKV W_UV W_O w)) ≤ dc :=
  finrank_range_factor_le (Matrix.mulVecLin W_DKV)
    (∑ h : H, w h • Matrix.mulVecLin (W_O h * W_UV h))

/-- **Shared-`d_c` Multi-Head MLA Cellular-Sheaf `H¹` & `H⁰` Rank-Change Cap.** -/
theorem mla_sheaf_cohomology_change_le {V E H : Type*} [Fintype V] [Fintype E] [Fintype H]
    {G : DirGraph V E} (F : CellularSheaf G)
    (resSrc' : ∀ e : E, (Fin (F.vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (resTgt' : ∀ e : E, (Fin (F.vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (dc : ℕ) (P : C0 F →ₗ[ℝ] (Fin dc → ℝ)) (U : H → ((Fin dc → ℝ) →ₗ[ℝ] C1 F))
    (hfac : δ0 (editedSheaf F resSrc' resTgt') - δ0 F = ∑ h : H, (U h).comp P) :
    let F' := editedSheaf F resSrc' resTgt'
    |(Module.finrank ℝ (H1 F') : ℤ) - (Module.finrank ℝ (H1 F) : ℤ)| ≤ (dc : ℤ) ∧
      |(Module.finrank ℝ (H0 F') : ℤ) - (Module.finrank ℝ (H0 F) : ℤ)| ≤ (dc : ℤ) := by
  intro F'
  have hcomp : δ0 F' - δ0 F = (∑ h : H, U h).comp P := by
    rw [hfac]; ext φ; simp [LinearMap.sum_apply]
  have hr : Module.finrank ℝ (LinearMap.range (δ0 F' - δ0 F)) ≤ dc := by
    rw [hcomp]; exact finrank_range_factor_le P (∑ h : H, U h)
  have hrz : (Module.finrank ℝ (LinearMap.range (δ0 F' - δ0 F)) : ℤ) ≤ (dc : ℤ) := by
    exact_mod_cast hr
  exact ⟨le_trans (linear_cokernel_rank_change_le (δ0 F) (δ0 F')) hrz,
    le_trans (linear_kernel_rank_change_le (δ0 F) (δ0 F')) hrz⟩

/-- **MLA Shared-Latent `H¹` Obstruction Survival Theorem:**
whenever `dc < dim H¹(F)`, no shared-`dc`-latent MLA edit can eliminate the gluing obstruction. -/
theorem mla_sheaf_H1_obstruction_survives {V E H : Type*} [Fintype V] [Fintype E] [Fintype H]
    {G : DirGraph V E} (F : CellularSheaf G)
    (resSrc' : ∀ e : E, (Fin (F.vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (resTgt' : ∀ e : E, (Fin (F.vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (dc : ℕ) (P : C0 F →ₗ[ℝ] (Fin dc → ℝ)) (U : H → ((Fin dc → ℝ) →ₗ[ℝ] C1 F))
    (hfac : δ0 (editedSheaf F resSrc' resTgt') - δ0 F = ∑ h : H, (U h).comp P)
    (hlt : dc < Module.finrank ℝ (H1 F)) :
    let F' := editedSheaf F resSrc' resTgt'
    0 < Module.finrank ℝ (H1 F') ∧ Module.finrank ℝ (H1 F) - dc ≤ Module.finrank ℝ (H1 F') := by
  intro F'
  have h1 := (abs_le.mp (mla_sheaf_cohomology_change_le F resSrc' resTgt' dc P U hfac).1).1
  dsimp only [F'] at h1 ⊢
  omega

end SharedBottleneckH1Cap

end MLALatentAttentionGauge

/-! ## Part 5: BOS Attention-Sink Primacy vs. RoPE Half-Angle Lag Dichotomy & Compression Bridge -/

section PrimacySinkVsRoPELagDichotomy

/-- Worst-case single-head needle attention mass at context length `T`, inverse temperature `β`,
and needle-over-distractor gap `Δ`: `1 / (1 + (T - 1) exp(-β Δ))`. -/
noncomputable def contextBudget (β Δ : ℝ) (T : ℕ) : ℝ :=
  1 / (1 + ((T : ℝ) - 1) * Real.exp (-(β * Δ)))

/-- Continuous critical context horizon for `n` distractor-filtering stages `ρ`. -/
noncomputable def cascadedHorizon {n : ℕ} (β Δ : ℝ) (ρ : Fin n → ℝ) (b_thr : ℝ) : ℝ :=
  1 + ((1 - b_thr) / b_thr) * Real.exp (β * Δ) * (∏ i : Fin n, (ρ i)⁻¹)

/-- Post-softmax binary Product-of-Experts `K`-head attention budget. -/
noncomputable def postSoftmaxPoEBudget (K : ℕ) (β Δ : ℝ) (T : ℕ) : ℝ :=
  (1 + (((T : ℝ) - 1) * Real.exp (-(β * Δ))) ^ K)⁻¹

private theorem uniform_distractor_softmax_eq {T : ℕ} (β z₀ Δ : ℝ) (i₀ : Fin T) :
    softmaxVec (fun j : Fin T => if j = i₀ then β * z₀ else β * (z₀ - Δ)) i₀ =
      contextBudget β Δ T := by
  unfold softmaxVec contextBudget
  have hcard_erase : ((Finset.univ.erase i₀).card : ℝ) = (T : ℝ) - 1 := by
    rw [Finset.card_erase_of_mem (Finset.mem_univ i₀), Finset.card_univ, Fintype.card_fin,
      Nat.cast_sub (Nat.succ_le_of_lt (Fin.pos i₀)), Nat.cast_one]
  have hden :
      ∑ j : Fin T, Real.exp (if j = i₀ then β * z₀ else β * (z₀ - Δ)) =
        Real.exp (β * z₀) * (1 + ((T : ℝ) - 1) * Real.exp (-(β * Δ))) := by
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i₀)]
    simp only [↓reduceIte]
    have hrest :
        ∑ j ∈ Finset.univ.erase i₀, Real.exp (if j = i₀ then β * z₀ else β * (z₀ - Δ)) =
          ((T : ℝ) - 1) * Real.exp (β * (z₀ - Δ)) := by
      have hconst :
          ∑ j ∈ Finset.univ.erase i₀, Real.exp (if j = i₀ then β * z₀ else β * (z₀ - Δ)) =
            ∑ _j ∈ Finset.univ.erase i₀, Real.exp (β * (z₀ - Δ)) := by
        refine Finset.sum_congr rfl fun j hj => ?_
        have hne : j ≠ i₀ := (Finset.mem_erase.mp hj).1
        simp [hne]
      rw [hconst, Finset.sum_const, nsmul_eq_mul, hcard_erase]
    rw [hrest]
    have hexp : Real.exp (β * (z₀ - Δ)) = Real.exp (β * z₀) * Real.exp (-(β * Δ)) := by
      rw [← Real.exp_add]; congr 1; ring
    rw [hexp]; ring
  simp only [↓reduceIte, hden]
  have he : Real.exp (β * z₀) ≠ 0 := Real.exp_ne_zero _
  have hden_pos : 0 < 1 + ((T : ℝ) - 1) * Real.exp (-(β * Δ)) := by
    have h1 : (0 : ℝ) ≤ (T : ℝ) - 1 := by
      have : (1 : ℝ) ≤ (T : ℝ) := Nat.one_le_cast.mpr (Nat.succ_le_of_lt (Fin.pos i₀))
      linarith
    linarith [mul_nonneg h1 (Real.exp_pos (-(β * Δ))).le]
  field_simp [he, hden_pos.ne']

private theorem postSoftmaxPoEBudget_eq_odds_product (K : ℕ) (β Δ : ℝ) {T : ℕ} (hT : 1 ≤ T) :
    let p₁ := contextBudget β Δ T
    postSoftmaxPoEBudget K β Δ T = p₁ ^ K / (p₁ ^ K + (1 - p₁) ^ K) := by
  intro p₁
  let r : ℝ := ((T : ℝ) - 1) * Real.exp (-(β * Δ))
  have hr_nn : 0 ≤ r := by
    dsimp only [r]
    have h1 : (1 : ℝ) ≤ (T : ℝ) := Nat.one_le_cast.mpr hT
    exact mul_nonneg (by linarith) (Real.exp_pos _).le
  have hden_pos : 0 < 1 + r := by linarith
  have hp1 : p₁ = 1 / (1 + r) := rfl
  have h1mp1 : 1 - p₁ = r / (1 + r) := by rw [hp1]; field_simp [hden_pos.ne']; ring
  have hpow_pos : 0 < (1 + r) ^ K := pow_pos hden_pos K
  have hsum_pos : 0 < 1 + r ^ K := by linarith [pow_nonneg hr_nn K]
  unfold postSoftmaxPoEBudget
  change (1 + r ^ K)⁻¹ = p₁ ^ K / (p₁ ^ K + (1 - p₁) ^ K)
  rw [h1mp1, hp1, div_pow, div_pow, one_pow]
  field_simp [hpow_pos.ne', hsum_pos.ne']

section RoPEHalfAngleLag

/-- Squared Euclidean norm of the 2-D rotary plane `a` of `q : Fin m × Fin 2 → ℝ`. -/
def planeNormSq {m : ℕ} (q : Fin m × Fin 2 → ℝ) (a : Fin m) : ℝ :=
  (q (a, 0)) ^ 2 + (q (a, 1)) ^ 2

/-- Exact RoPE half-angle self-dot lag penalty at relative offset `τ : ℤ`:
`2 * ∑ a, sin(τ * ω_a / 2)² * (q_{a,0}² + q_{a,1}²)`. -/
noncomputable def ropeLagPenalty {m : ℕ} (ω : Fin m → ℝ) (q : Fin m × Fin 2 → ℝ) (τ : ℤ) : ℝ :=
  2 * ∑ a : Fin m, (Real.sin ((τ : ℝ) * ω a / 2)) ^ 2 * planeNormSq q a

theorem planeNormSq_nonneg {m : ℕ} (q : Fin m × Fin 2 → ℝ) (a : Fin m) :
    0 ≤ planeNormSq q a := by
  unfold planeNormSq; positivity

theorem sum_planeNormSq_eq_dotProduct {m : ℕ} (q : Fin m × Fin 2 → ℝ) :
    ∑ a : Fin m, planeNormSq q a = dotProduct q q := by
  unfold dotProduct planeNormSq
  rw [Fintype.sum_prod_type]
  refine Finset.sum_congr rfl fun a _ => ?_
  rw [Fin.sum_univ_two]; ring

private theorem one_sub_cos_eq_two_sin_sq_half (θ : ℝ) :
    1 - Real.cos θ = 2 * (Real.sin (θ / 2)) ^ 2 := by
  have h1 : Real.cos θ = Real.cos (2 * (θ / 2)) := by ring_nf
  have h2 := Real.cos_two_mul (θ / 2)
  have h3 := Real.sin_sq_add_cos_sq (θ / 2)
  linarith

private theorem dotProduct_self_ropeMatrix {m : ℕ} (θ : Fin m → ℝ) (q : Fin m × Fin 2 → ℝ) :
    dotProduct q (ropeMatrix θ *ᵥ q) = ∑ a : Fin m, Real.cos (θ a) * planeNormSq q a := by
  unfold dotProduct planeNormSq
  rw [Fintype.sum_prod_type]
  refine Finset.sum_congr rfl fun a _ => ?_
  rw [Fin.sum_univ_two]
  have h0 : (ropeMatrix θ *ᵥ q) (a, 0) =
      Real.cos (θ a) * q (a, 0) - Real.sin (θ a) * q (a, 1) := by
    rw [Matrix.mulVec, dotProduct, Fintype.sum_prod_type, Finset.sum_eq_single a]
    · rw [Fin.sum_univ_two]; simp [ropeMatrix, rot2]; ring
    · intro b _ hba; simp [ropeMatrix, Ne.symm hba]
    · intro h; exact absurd (Finset.mem_univ a) h
  have h1 : (ropeMatrix θ *ᵥ q) (a, 1) =
      Real.sin (θ a) * q (a, 0) + Real.cos (θ a) * q (a, 1) := by
    rw [Matrix.mulVec, dotProduct, Fintype.sum_prod_type, Finset.sum_eq_single a]
    · rw [Fin.sum_univ_two]; simp [ropeMatrix, rot2]
    · intro b _ hba; simp [ropeMatrix, Ne.symm hba]
    · intro h; exact absurd (Finset.mem_univ a) h
  rw [h0, h1]; ring

theorem ropeLagPenalty_eq_sub_cos {m : ℕ} (ω : Fin m → ℝ) (q : Fin m × Fin 2 → ℝ) (τ : ℤ) :
    ropeLagPenalty ω q τ = ∑ a : Fin m, (1 - Real.cos ((τ : ℝ) * ω a)) * planeNormSq q a := by
  unfold ropeLagPenalty
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun a _ => ?_
  rw [one_sub_cos_eq_two_sin_sq_half ((τ : ℝ) * ω a)]; ring

/-- **Exact RoPE Self-Dot Lag Identity:**
`⟨R(p_q) q, R(p_k) q⟩ = ‖q‖² - ropeLagPenalty ω q (p_q - p_k)`. -/
theorem ropeMatrix_self_dot_eq_sub_lagPenalty {m : ℕ} (ω : Fin m → ℝ)
    (q : Fin m × Fin 2 → ℝ) (p_q p_k : ℤ) :
    let R : ℤ → Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ :=
      fun t => ropeMatrix (fun a => (t : ℝ) * ω a)
    dotProduct (R p_q *ᵥ q) (R p_k *ᵥ q) = dotProduct q q - ropeLagPenalty ω q (p_q - p_k) := by
  intro R
  have hrel := (ropeMatrix_relative_offset ω p_q p_k q q).2
  change dotProduct (R p_q *ᵥ q) (R p_k *ᵥ q) = dotProduct q (R (p_k - p_q) *ᵥ q) at hrel
  rw [hrel]; dsimp only [R]
  rw [dotProduct_self_ropeMatrix, ropeLagPenalty_eq_sub_cos, ← sum_planeNormSq_eq_dotProduct,
    ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun a _ => ?_
  have hcos : Real.cos (((p_k - p_q : ℤ) : ℝ) * ω a) = Real.cos (((p_q - p_k : ℤ) : ℝ) * ω a) := by
    have hneg : (((p_k - p_q : ℤ) : ℝ) * ω a) = -(((p_q - p_k : ℤ) : ℝ) * ω a) := by
      push_cast; ring
    rw [hneg, Real.cos_neg]
  rw [hcos]; ring

theorem ropeLagPenalty_nonneg {m : ℕ} (ω : Fin m → ℝ) (q : Fin m × Fin 2 → ℝ) (τ : ℤ) :
    0 ≤ ropeLagPenalty ω q τ := by
  unfold ropeLagPenalty
  exact mul_nonneg (by norm_num)
    (Finset.sum_nonneg fun a _ => mul_nonneg (sq_nonneg _) (planeNormSq_nonneg q a))

theorem ropeLagPenalty_le_two_dotProduct {m : ℕ} (ω : Fin m → ℝ)
    (q : Fin m × Fin 2 → ℝ) (τ : ℤ) :
    ropeLagPenalty ω q τ ≤ 2 * dotProduct q q := by
  unfold ropeLagPenalty
  rw [← sum_planeNormSq_eq_dotProduct]
  refine mul_le_mul_of_nonneg_left ?_ (by norm_num)
  refine Finset.sum_le_sum fun a _ => ?_
  have hsin : (Real.sin ((τ : ℝ) * ω a / 2)) ^ 2 ≤ 1 := Real.sin_sq_le_one _
  calc (Real.sin ((τ : ℝ) * ω a / 2)) ^ 2 * planeNormSq q a
      ≤ 1 * planeNormSq q a := mul_le_mul_of_nonneg_right hsin (planeNormSq_nonneg q a)
    _ = planeNormSq q a := one_mul _

/-- **Exact Vanishing Criterion for RoPE Lag.** -/
theorem ropeLagPenalty_eq_zero_iff {m : ℕ} (ω : Fin m → ℝ)
    (q : Fin m × Fin 2 → ℝ) (τ : ℤ) :
    ropeLagPenalty ω q τ = 0 ↔
      ∀ a : Fin m, planeNormSq q a = 0 ∨ Real.sin ((τ : ℝ) * ω a / 2) = 0 := by
  unfold ropeLagPenalty
  rw [mul_eq_zero]
  have h2 : (2 : ℝ) ≠ 0 := by norm_num
  simp only [h2, false_or]
  rw [Finset.sum_eq_zero_iff_of_nonneg fun a _ =>
    mul_nonneg (sq_nonneg _) (planeNormSq_nonneg q a)]
  constructor
  · intro h a
    have ha := h a (Finset.mem_univ a)
    rcases mul_eq_zero.mp ha with hsin | hq
    · exact Or.inr (sq_eq_zero_iff.mp hsin)
    · exact Or.inl hq
  · intro h a _
    rcases h a with hq | hsin
    · simp [hq]
    · simp [hsin]

theorem ropeLagPenalty_pos_iff {m : ℕ} (ω : Fin m → ℝ)
    (q : Fin m × Fin 2 → ℝ) (τ : ℤ) :
    0 < ropeLagPenalty ω q τ ↔
      ∃ a : Fin m, planeNormSq q a ≠ 0 ∧ Real.sin ((τ : ℝ) * ω a / 2) ≠ 0 := by
  have hnn : 0 ≤ ropeLagPenalty ω q τ := ropeLagPenalty_nonneg ω q τ
  have hpos : 0 < ropeLagPenalty ω q τ ↔ ropeLagPenalty ω q τ ≠ 0 :=
    ⟨fun h => h.ne', fun h => lt_of_le_of_ne hnn h.symm⟩
  rw [hpos, ne_eq, ropeLagPenalty_eq_zero_iff]
  push Not
  rfl

theorem ropeLagPenalty_zero {m : ℕ} (ω : Fin m → ℝ) (q : Fin m × Fin 2 → ℝ) :
    ropeLagPenalty ω q 0 = 0 := by
  unfold ropeLagPenalty; simp

theorem ropeLagPenalty_neg {m : ℕ} (ω : Fin m → ℝ) (q : Fin m × Fin 2 → ℝ) (τ : ℤ) :
    ropeLagPenalty ω q (-τ) = ropeLagPenalty ω q τ := by
  unfold ropeLagPenalty
  congr 1
  refine Finset.sum_congr rfl fun a _ => ?_
  have harg : ((-τ : ℤ) : ℝ) * ω a / 2 = -((τ : ℝ) * ω a / 2) := by push_cast; ring
  rw [harg, Real.sin_neg, neg_sq]

theorem ropeMatrix_self_dot_le_self {m : ℕ} (ω : Fin m → ℝ)
    (q : Fin m × Fin 2 → ℝ) (p_q p_k : ℤ) :
    let R : ℤ → Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ :=
      fun t => ropeMatrix (fun a => (t : ℝ) * ω a)
    dotProduct (R p_q *ᵥ q) (R p_k *ᵥ q) ≤ dotProduct q q := by
  intro R
  rw [ropeMatrix_self_dot_eq_sub_lagPenalty ω q p_q p_k]
  linarith [ropeLagPenalty_nonneg ω q (p_q - p_k)]

theorem ropeMatrix_self_dot_ge_neg_self {m : ℕ} (ω : Fin m → ℝ)
    (q : Fin m × Fin 2 → ℝ) (p_q p_k : ℤ) :
    let R : ℤ → Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ :=
      fun t => ropeMatrix (fun a => (t : ℝ) * ω a)
    (-dotProduct q q) ≤ dotProduct (R p_q *ᵥ q) (R p_k *ᵥ q) := by
  intro R
  rw [ropeMatrix_self_dot_eq_sub_lagPenalty ω q p_q p_k]
  linarith [ropeLagPenalty_le_two_dotProduct ω q (p_q - p_k)]

theorem ropeMatrix_self_dot_eq_self_iff {m : ℕ} (ω : Fin m → ℝ)
    (q : Fin m × Fin 2 → ℝ) (p_q p_k : ℤ) :
    let R : ℤ → Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ :=
      fun t => ropeMatrix (fun a => (t : ℝ) * ω a)
    dotProduct (R p_q *ᵥ q) (R p_k *ᵥ q) = dotProduct q q ↔
      ∀ a : Fin m, planeNormSq q a = 0 ∨ Real.sin (((p_q - p_k : ℤ) : ℝ) * ω a / 2) = 0 := by
  intro R
  rw [ropeMatrix_self_dot_eq_sub_lagPenalty ω q p_q p_k, sub_eq_self]
  exact ropeLagPenalty_eq_zero_iff ω q (p_q - p_k)

end RoPEHalfAngleLag

section PrimacySinkVsRoPE

/-- Cascaded raw needle attention budget under BOS sink-to-needle ratio `s`, RoPE lag penalty `δ`,
and `n` upstream distractor-filtering stages `ρ`. -/
noncomputable def sinkRopeCascadedBudget {n : ℕ} (β Δ δ s : ℝ) (ρ : Fin n → ℝ) (T : ℕ) : ℝ :=
  1 / (1 + s + (∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * (Δ - δ))))

/-- Exact continuous critical context horizon where `sinkRopeCascadedBudget β Δ δ s ρ T = b_thr`. -/
noncomputable def sinkRopeCascadedHorizon {n : ℕ} (β Δ δ s : ℝ) (ρ : Fin n → ℝ)
    (b_thr : ℝ) : ℝ :=
  1 + ((1 - b_thr) / b_thr - s) * Real.exp (β * (Δ - δ)) * ∏ i : Fin n, (ρ i)⁻¹

private theorem sink_needle_denom_eq {T : ℕ} (β z₀ Δ δ b₀ : ℝ) (i₀ : Fin T) :
    let ℓ : Fin T → ℝ := fun j => if j = i₀ then β * (z₀ - δ) else β * (z₀ - Δ)
    ∑ o : Option (Fin T), Real.exp (sinkLogits ℓ b₀ o) =
      Real.exp b₀ + Real.exp (β * (z₀ - δ)) + ((T : ℝ) - 1) * Real.exp (β * (z₀ - Δ)) := by
  intro ℓ
  rw [Fintype.sum_option]; simp only [sinkLogits]
  rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i₀)]
  simp only [ℓ, ↓reduceIte]
  have hcard : ((Finset.univ.erase i₀).card : ℝ) = (T : ℝ) - 1 := by
    rw [Finset.card_erase_of_mem (Finset.mem_univ i₀), Finset.card_univ, Fintype.card_fin,
      Nat.cast_sub (Nat.succ_le_of_lt (Fin.pos i₀)), Nat.cast_one]
  have hrest :
      ∑ j ∈ Finset.univ.erase i₀, Real.exp (if j = i₀ then β * (z₀ - δ) else β * (z₀ - Δ)) =
        ((T : ℝ) - 1) * Real.exp (β * (z₀ - Δ)) := by
    have hconst :
        ∑ j ∈ Finset.univ.erase i₀, Real.exp (if j = i₀ then β * (z₀ - δ) else β * (z₀ - Δ)) =
          ∑ _j ∈ Finset.univ.erase i₀, Real.exp (β * (z₀ - Δ)) := by
      refine Finset.sum_congr rfl fun j hj => ?_
      have hne : j ≠ i₀ := (Finset.mem_erase.mp hj).1
      simp [hne]
    rw [hconst, Finset.sum_const, nsmul_eq_mul, hcard]
  rw [hrest]; ring

/-- **Exact Conditional Needle Mass Invariance under BOS Attention Sink:**
conditioning on non-sink tokens cancels `b₀` identically and recovers `contextBudget β (Δ - δ) T`. -/
theorem primacy_sink_conditional_needle_eq_contextBudget {T : ℕ}
    (β z₀ Δ δ b₀ : ℝ) (i₀ : Fin T) :
    let ℓ : Fin T → ℝ := fun j => if j = i₀ then β * (z₀ - δ) else β * (z₀ - Δ)
    let A := softmaxVec (sinkLogits ℓ b₀)
    A (some i₀) / (1 - A none) = contextBudget β (Δ - δ) T := by
  intro ℓ A
  haveI : Nonempty (Fin T) := ⟨i₀⟩
  have hrem : 0 < 1 - A none := sub_pos.mpr (sink_mass_in_open_unit ℓ b₀).2
  have hscale : A (some i₀) = (1 - A none) * softmaxVec ℓ i₀ := sink_real_weight_scaled ℓ b₀ i₀
  rw [hscale, mul_div_cancel_left₀ _ hrem.ne']
  have hℓ : ℓ = fun j : Fin T => if j = i₀ then β * (z₀ - δ) else β * ((z₀ - δ) - (Δ - δ)) := by
    funext j; dsimp only [ℓ]; split_ifs <;> ring
  rw [hℓ]
  exact uniform_distractor_softmax_eq β (z₀ - δ) (Δ - δ) i₀

/-- **Exact Post-Softmax Conditional PoE Invariance under BOS Attention Sink.** -/
theorem primacy_sink_conditional_poe_eq_postSoftmaxPoEBudget {K T : ℕ}
    (β z₀ Δ δ b₀ : ℝ) (i₀ : Fin T) :
    let ℓ : Fin T → ℝ := fun j => if j = i₀ then β * (z₀ - δ) else β * (z₀ - Δ)
    let A := softmaxVec (sinkLogits ℓ b₀)
    let p_cond := A (some i₀) / (1 - A none)
    p_cond ^ K / (p_cond ^ K + (1 - p_cond) ^ K) = postSoftmaxPoEBudget K β (Δ - δ) T := by
  intro ℓ A p_cond
  have hp : p_cond = contextBudget β (Δ - δ) T :=
    primacy_sink_conditional_needle_eq_contextBudget β z₀ Δ δ b₀ i₀
  rw [hp]
  exact (postSoftmaxPoEBudget_eq_odds_product K β (Δ - δ) (Nat.succ_le_of_lt (Fin.pos i₀))).symm

/-- **Strict Monotonicity of Post-Softmax PoE Budget in RoPE Lag (`δ < δ'`).** -/
theorem postSoftmaxPoEBudget_strictAnti_ropeLag {K T : ℕ} (hK : 1 ≤ K) (hT : 2 ≤ T)
    {β Δ δ δ' : ℝ} (hβ : 0 < β) (hδ : δ < δ') :
    postSoftmaxPoEBudget K β (Δ - δ') T < postSoftmaxPoEBudget K β (Δ - δ) T := by
  unfold postSoftmaxPoEBudget
  have hT1 : (0 : ℝ) < (T : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (T : ℝ) := Nat.ofNat_le_cast.mpr hT; linarith
  have hexp : Real.exp (-(β * (Δ - δ))) < Real.exp (-(β * (Δ - δ'))) :=
    Real.exp_lt_exp.mpr (by nlinarith)
  have hbase_pos : 0 < ((T : ℝ) - 1) * Real.exp (-(β * (Δ - δ))) :=
    mul_pos hT1 (Real.exp_pos _)
  have hbase_lt : ((T : ℝ) - 1) * Real.exp (-(β * (Δ - δ))) <
      ((T : ℝ) - 1) * Real.exp (-(β * (Δ - δ'))) :=
    mul_lt_mul_of_pos_left hexp hT1
  have hpow_lt : (((T : ℝ) - 1) * Real.exp (-(β * (Δ - δ)))) ^ K <
      (((T : ℝ) - 1) * Real.exp (-(β * (Δ - δ')))) ^ K :=
    pow_lt_pow_left₀ hbase_lt hbase_pos.le (by omega)
  have hd_pos : 0 < 1 + (((T : ℝ) - 1) * Real.exp (-(β * (Δ - δ)))) ^ K := by
    linarith [pow_pos hbase_pos K]
  exact inv_strictAnti₀ hd_pos (by linarith)

/-- Strict decay of `sinkRopeCascadedBudget` with increasing RoPE lag `δ < δ'`. -/
theorem sinkRopeCascadedBudget_strictAnti_ropeLag {n T : ℕ} (hT : 2 ≤ T)
    {β Δ δ δ' s : ℝ} {ρ : Fin n → ℝ} (hβ : 0 < β) (hρ0 : ∀ i : Fin n, 0 < ρ i)
    (hs : 0 < 1 + s) (hδ : δ < δ') :
    sinkRopeCascadedBudget β Δ δ' s ρ T < sinkRopeCascadedBudget β Δ δ s ρ T := by
  unfold sinkRopeCascadedBudget
  have hT1 : (0 : ℝ) < (T : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (T : ℝ) := Nat.ofNat_le_cast.mpr hT; linarith
  have hprod : 0 < ∏ i : Fin n, ρ i := Finset.prod_pos fun i _ => hρ0 i
  have hexp : Real.exp (-(β * (Δ - δ))) < Real.exp (-(β * (Δ - δ'))) :=
    Real.exp_lt_exp.mpr (by nlinarith)
  have hload_pos : 0 < (∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * (Δ - δ))) :=
    mul_pos (mul_pos hprod hT1) (Real.exp_pos _)
  have hload_lt : (∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * (Δ - δ))) <
      (∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * (Δ - δ'))) :=
    mul_lt_mul_of_pos_left hexp (mul_pos hprod hT1)
  exact one_div_lt_one_div_of_lt (by linarith) (by linarith)

/-- Concrete softmax realization of `sinkRopeCascadedBudget` (`n = 0`). -/
theorem primacy_sink_needle_mass_eq_sinkRopeCascadedBudget {T : ℕ}
    (β z₀ Δ δ b₀ : ℝ) (i₀ : Fin T) :
    let ℓ : Fin T → ℝ := fun j => if j = i₀ then β * (z₀ - δ) else β * (z₀ - Δ)
    let s := Real.exp (b₀ - β * (z₀ - δ))
    softmaxVec (sinkLogits ℓ b₀) (some i₀) =
      sinkRopeCascadedBudget β Δ δ s Fin.elim0 T := by
  intro ℓ s
  unfold softmaxVec sinkRopeCascadedBudget
  rw [sink_needle_denom_eq β z₀ Δ δ b₀ i₀]
  simp only [sinkLogits, ℓ, ↓reduceIte, Finset.univ_eq_empty, Finset.prod_empty, one_mul]
  have he : Real.exp (β * (z₀ - δ)) ≠ 0 := Real.exp_ne_zero _
  have hs_mul : Real.exp (β * (z₀ - δ)) * s = Real.exp b₀ := by
    dsimp only [s]; rw [← Real.exp_add]; congr 1; ring
  have hd_mul : Real.exp (β * (z₀ - δ)) * Real.exp (-(β * (Δ - δ))) = Real.exp (β * (z₀ - Δ)) := by
    rw [← Real.exp_add]; congr 1; ring
  have hden_fac :
      Real.exp b₀ + Real.exp (β * (z₀ - δ)) + ((T : ℝ) - 1) * Real.exp (β * (z₀ - Δ)) =
        Real.exp (β * (z₀ - δ)) * (1 + s + ((T : ℝ) - 1) * Real.exp (-(β * (Δ - δ)))) := by
    rw [← hs_mul, ← hd_mul]; ring
  rw [hden_fac]
  have h1 : (0 : ℝ) ≤ (T : ℝ) - 1 := by
    have : (1 : ℝ) ≤ (T : ℝ) := Nat.one_le_cast.mpr (Nat.succ_le_of_lt (Fin.pos i₀)); linarith
  have hpos_rhs : 0 < 1 + s + ((T : ℝ) - 1) * Real.exp (-(β * (Δ - δ))) := by
    have hs_pos : 0 < s := Real.exp_pos _
    have hnn : 0 ≤ ((T : ℝ) - 1) * Real.exp (-(β * (Δ - δ))) :=
      mul_nonneg h1 (Real.exp_pos _).le
    linarith
  field_simp [he, hpos_rhs.ne']

/-- **Exact Sub-Ceiling Cascaded Horizon Equivalence (`b_thr < budget ↔ T < T_crit`).** -/
theorem sinkRopeCascadedBudget_gt_iff_lt_horizon {n T : ℕ} (hT : 1 ≤ T)
    {β Δ δ s b_thr : ℝ} {ρ : Fin n → ℝ}
    (hρ0 : ∀ i : Fin n, 0 < ρ i) (hb0 : 0 < b_thr) (hthr : b_thr < (1 + s)⁻¹) :
    b_thr < sinkRopeCascadedBudget β Δ δ s ρ T ↔
      (T : ℝ) < sinkRopeCascadedHorizon β Δ δ s ρ b_thr := by
  unfold sinkRopeCascadedBudget sinkRopeCascadedHorizon
  have h1s_pos : 0 < 1 + s := inv_pos.mp (lt_trans hb0 hthr)
  have hprod_pos : 0 < ∏ i : Fin n, ρ i := Finset.prod_pos fun i _ => hρ0 i
  have hinv_eq : (∏ i : Fin n, (ρ i)⁻¹) = (∏ i : Fin n, ρ i)⁻¹ := Finset.prod_inv_distrib ρ
  have hprod_cancel : (∏ i : Fin n, ρ i) * (∏ i : Fin n, (ρ i)⁻¹) = 1 := by
    rw [hinv_eq, mul_inv_cancel₀ hprod_pos.ne']
  have hT1 : (0 : ℝ) ≤ (T : ℝ) - 1 := by
    have : (1 : ℝ) ≤ (T : ℝ) := Nat.one_le_cast.mpr hT; linarith
  have hexp_neg : 0 < Real.exp (-(β * (Δ - δ))) := Real.exp_pos _
  have hexp_pos : 0 < Real.exp (β * (Δ - δ)) := Real.exp_pos _
  have hinv_pos : 0 < ∏ i : Fin n, (ρ i)⁻¹ := Finset.prod_pos fun i _ => inv_pos.mpr (hρ0 i)
  have hden : 0 < 1 + s + (∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * (Δ - δ))) := by
    have hnn : 0 ≤ (∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * (Δ - δ))) :=
      mul_nonneg (mul_nonneg hprod_pos.le hT1) hexp_neg.le
    linarith
  rw [lt_div_iff₀ hden]
  have hprod_exp : Real.exp (β * (Δ - δ)) * Real.exp (-(β * (Δ - δ))) = 1 := by
    rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
  have hcoef : ((1 - b_thr) / b_thr - s) = (1 - b_thr * (1 + s)) / b_thr := by
    field_simp [hb0.ne']; ring
  have hmul_iff :
      b_thr * (1 + s + (∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * (Δ - δ)))) < 1 ↔
        (T : ℝ) - 1 < ((1 - b_thr) / b_thr - s) * Real.exp (β * (Δ - δ)) * ∏ i : Fin n, (ρ i)⁻¹ := by
    rw [hcoef, div_mul_eq_mul_div, div_mul_eq_mul_div, lt_div_iff₀ hb0]
    constructor
    · intro h
      have hsub : b_thr * ((∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * (Δ - δ)))) <
          1 - b_thr * (1 + s) := by linarith
      have hm := mul_lt_mul_of_pos_right hsub (mul_pos hexp_pos hinv_pos)
      have hl : b_thr * ((∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * (Δ - δ)))) *
            (Real.exp (β * (Δ - δ)) * (∏ i : Fin n, (ρ i)⁻¹)) = ((T : ℝ) - 1) * b_thr := by
        calc b_thr * ((∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * (Δ - δ)))) *
              (Real.exp (β * (Δ - δ)) * (∏ i : Fin n, (ρ i)⁻¹))
            = ((T : ℝ) - 1) * b_thr * (Real.exp (β * (Δ - δ)) * Real.exp (-(β * (Δ - δ)))) *
              ((∏ i : Fin n, ρ i) * (∏ i : Fin n, (ρ i)⁻¹)) := by ring
          _ = ((T : ℝ) - 1) * b_thr := by rw [hprod_exp, hprod_cancel, mul_one, mul_one]
      have hr : (1 - b_thr * (1 + s)) * (Real.exp (β * (Δ - δ)) * (∏ i : Fin n, (ρ i)⁻¹)) =
          (1 - b_thr * (1 + s)) * Real.exp (β * (Δ - δ)) * (∏ i : Fin n, (ρ i)⁻¹) := by ring
      linarith
    · intro h
      have hm := mul_lt_mul_of_pos_right h (mul_pos hexp_neg hprod_pos)
      have hr : (1 - b_thr * (1 + s)) * Real.exp (β * (Δ - δ)) * (∏ i : Fin n, (ρ i)⁻¹) *
            (Real.exp (-(β * (Δ - δ))) * (∏ i : Fin n, ρ i)) = 1 - b_thr * (1 + s) := by
        calc (1 - b_thr * (1 + s)) * Real.exp (β * (Δ - δ)) * (∏ i : Fin n, (ρ i)⁻¹) *
              (Real.exp (-(β * (Δ - δ))) * (∏ i : Fin n, ρ i))
            = (1 - b_thr * (1 + s)) * (Real.exp (β * (Δ - δ)) * Real.exp (-(β * (Δ - δ)))) *
              ((∏ i : Fin n, ρ i) * (∏ i : Fin n, (ρ i)⁻¹)) := by ring
          _ = 1 - b_thr * (1 + s) := by rw [hprod_exp, hprod_cancel, mul_one, mul_one]
      have hl : ((T : ℝ) - 1) * b_thr * (Real.exp (-(β * (Δ - δ))) * (∏ i : Fin n, ρ i)) =
          b_thr * ((∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * (Δ - δ)))) := by ring
      linarith
  rw [hmul_iff]
  constructor <;> intro h <;> linarith

theorem sinkRopeCascadedBudget_le_iff_ge_horizon {n T : ℕ} (hT : 1 ≤ T)
    {β Δ δ s b_thr : ℝ} {ρ : Fin n → ℝ}
    (hρ0 : ∀ i : Fin n, 0 < ρ i) (hb0 : 0 < b_thr) (hthr : b_thr < (1 + s)⁻¹) :
    sinkRopeCascadedBudget β Δ δ s ρ T ≤ b_thr ↔
      sinkRopeCascadedHorizon β Δ δ s ρ b_thr ≤ (T : ℝ) := by
  rw [← not_lt, ← not_lt]
  exact not_congr (sinkRopeCascadedBudget_gt_iff_lt_horizon hT hρ0 hb0 hthr)

/-- **Hard BOS-Sink Attention Ceiling (`budget < (1 + s)⁻¹`).** -/
theorem sinkRopeCascadedBudget_lt_ceiling {n T : ℕ} (hT : 2 ≤ T)
    {β Δ δ s : ℝ} {ρ : Fin n → ℝ}
    (hρ0 : ∀ i : Fin n, 0 < ρ i) (hs : 0 < 1 + s) :
    sinkRopeCascadedBudget β Δ δ s ρ T < (1 + s)⁻¹ := by
  unfold sinkRopeCascadedBudget
  have hT1 : (0 : ℝ) < (T : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (T : ℝ) := Nat.ofNat_le_cast.mpr hT; linarith
  have hprod : 0 < ∏ i : Fin n, ρ i := Finset.prod_pos fun i _ => hρ0 i
  have hload : 0 < (∏ i : Fin n, ρ i) * ((T : ℝ) - 1) * Real.exp (-(β * (Δ - δ))) :=
    mul_pos (mul_pos hprod hT1) (Real.exp_pos _)
  rw [one_div]
  exact inv_strictAnti₀ hs (by linarith)

/-- **Impossible-Ceiling Wall (`(1 + s)⁻¹ ≤ b_thr → budget < b_thr`).** -/
theorem sinkRopeCascadedBudget_lt_of_ge_ceiling {n T : ℕ} (hT : 2 ≤ T)
    {β Δ δ s b_thr : ℝ} {ρ : Fin n → ℝ}
    (hρ0 : ∀ i : Fin n, 0 < ρ i) (hs : 0 < 1 + s) (hceil : (1 + s)⁻¹ ≤ b_thr) :
    sinkRopeCascadedBudget β Δ δ s ρ T < b_thr :=
  lt_of_lt_of_le (sinkRopeCascadedBudget_lt_ceiling hT hρ0 hs) hceil

/-- **Exact Sink-to-Needle Attention Ratio (`A_sink / A_needle = exp(b₀ - β (z₀ - δ))`).** -/
theorem primacy_sink_to_needle_ratio_eq {T : ℕ} (β z₀ Δ δ b₀ : ℝ) (i₀ : Fin T) :
    let ℓ : Fin T → ℝ := fun j => if j = i₀ then β * (z₀ - δ) else β * (z₀ - Δ)
    let A := softmaxVec (sinkLogits ℓ b₀)
    A none / A (some i₀) = Real.exp (b₀ - β * (z₀ - δ)) := by
  intro ℓ A
  have hZ : 0 < ∑ o : Option (Fin T), Real.exp (sinkLogits ℓ b₀ o) :=
    Finset.sum_pos (fun o _ => Real.exp_pos _) ⟨none, Finset.mem_univ none⟩
  dsimp only [A]; unfold softmaxVec
  change (Real.exp b₀ / ∑ o : Option (Fin T), Real.exp (sinkLogits ℓ b₀ o)) /
      (Real.exp (if i₀ = i₀ then β * (z₀ - δ) else β * (z₀ - Δ)) /
        ∑ o : Option (Fin T), Real.exp (sinkLogits ℓ b₀ o)) = Real.exp (b₀ - β * (z₀ - δ))
  simp only [↓reduceIte]
  rw [div_div_div_cancel_right₀ hZ.ne', Real.exp_sub]

/-- **Exact Needle-vs-Distractor Log-Odds (`log((T - 1) A_needle / A_dist) = β (Δ - δ)`).** -/
theorem primacy_sink_needle_distractor_log_odds_eq {T : ℕ} (hT : 2 ≤ T)
    (β z₀ Δ δ b₀ : ℝ) (i₀ : Fin T) :
    let ℓ : Fin T → ℝ := fun j => if j = i₀ then β * (z₀ - δ) else β * (z₀ - Δ)
    let A := softmaxVec (sinkLogits ℓ b₀)
    let A_dist := ∑ j ∈ Finset.univ.erase i₀, A (some j)
    Real.log (((T : ℝ) - 1) * A (some i₀) / A_dist) = β * (Δ - δ) := by
  intro ℓ A A_dist
  have hZ : 0 < ∑ o : Option (Fin T), Real.exp (sinkLogits ℓ b₀ o) :=
    Finset.sum_pos (fun o _ => Real.exp_pos _) ⟨none, Finset.mem_univ none⟩
  have hT1 : (0 : ℝ) < (T : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (T : ℝ) := Nat.ofNat_le_cast.mpr hT; linarith
  have hcard : ((Finset.univ.erase i₀).card : ℝ) = (T : ℝ) - 1 := by
    rw [Finset.card_erase_of_mem (Finset.mem_univ i₀), Finset.card_univ, Fintype.card_fin,
      Nat.cast_sub (by omega : 1 ≤ T), Nat.cast_one]
  have hdist : A_dist = ((T : ℝ) - 1) * (Real.exp (β * (z₀ - Δ)) /
      ∑ o : Option (Fin T), Real.exp (sinkLogits ℓ b₀ o)) := by
    dsimp only [A_dist, A]; unfold softmaxVec
    have hconst :
        ∑ j ∈ Finset.univ.erase i₀,
            Real.exp (sinkLogits ℓ b₀ (some j)) /
              ∑ o : Option (Fin T), Real.exp (sinkLogits ℓ b₀ o) =
          ∑ _j ∈ Finset.univ.erase i₀,
            Real.exp (β * (z₀ - Δ)) /
              ∑ o : Option (Fin T), Real.exp (sinkLogits ℓ b₀ o) := by
      refine Finset.sum_congr rfl fun j hj => ?_
      have hne : j ≠ i₀ := (Finset.mem_erase.mp hj).1
      simp [sinkLogits, ℓ, hne]
    rw [hconst, Finset.sum_const, nsmul_eq_mul, hcard]
  have hneedle : A (some i₀) = Real.exp (β * (z₀ - δ)) /
      ∑ o : Option (Fin T), Real.exp (sinkLogits ℓ b₀ o) := by
    dsimp only [A]; unfold softmaxVec; simp [sinkLogits, ℓ]
  rw [hdist, hneedle, mul_div_mul_left _ _ hT1.ne', div_div_div_cancel_right₀ hZ.ne',
    ← Real.exp_sub, Real.log_exp]
  ring

/-- Direct RoPE-rotated conditional PoE law. -/
theorem rope_primacy_sink_conditional_poe_eq {m K T : ℕ}
    (ω : Fin m → ℝ) (q : Fin m × Fin 2 → ℝ) (p_q p_k : ℤ)
    (β Δ b₀ : ℝ) (i₀ : Fin T) :
    let R : ℤ → Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ :=
      fun t => ropeMatrix (fun a => (t : ℝ) * ω a)
    let ℓ : Fin T → ℝ := fun j =>
      if j = i₀ then β * dotProduct (R p_q *ᵥ q) (R p_k *ᵥ q)
      else β * (dotProduct q q - Δ)
    let A := softmaxVec (sinkLogits ℓ b₀)
    let p_cond := A (some i₀) / (1 - A none)
    p_cond ^ K / (p_cond ^ K + (1 - p_cond) ^ K) =
      postSoftmaxPoEBudget K β (Δ - ropeLagPenalty ω q (p_q - p_k)) T := by
  intro R ℓ A p_cond
  have hℓ : ℓ = fun j =>
      if j = i₀ then β * (dotProduct q q - ropeLagPenalty ω q (p_q - p_k))
      else β * (dotProduct q q - Δ) := by
    funext j; dsimp only [ℓ]; rw [ropeMatrix_self_dot_eq_sub_lagPenalty ω q p_q p_k]
  dsimp only [p_cond, A]; rw [hℓ]
  exact primacy_sink_conditional_poe_eq_postSoftmaxPoEBudget
    β (dotProduct q q) Δ (ropeLagPenalty ω q (p_q - p_k)) b₀ i₀

theorem rope_primacy_sink_needle_distractor_log_odds_eq {m T : ℕ} (hT : 2 ≤ T)
    (ω : Fin m → ℝ) (q : Fin m × Fin 2 → ℝ) (p_q p_k : ℤ)
    (β Δ b₀ : ℝ) (i₀ : Fin T) :
    let R : ℤ → Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ :=
      fun t => ropeMatrix (fun a => (t : ℝ) * ω a)
    let ℓ : Fin T → ℝ := fun j =>
      if j = i₀ then β * dotProduct (R p_q *ᵥ q) (R p_k *ᵥ q)
      else β * (dotProduct q q - Δ)
    let A := softmaxVec (sinkLogits ℓ b₀)
    let A_dist := ∑ j ∈ Finset.univ.erase i₀, A (some j)
    Real.log (((T : ℝ) - 1) * A (some i₀) / A_dist) =
      β * (Δ - ropeLagPenalty ω q (p_q - p_k)) := by
  intro R ℓ A A_dist
  have hℓ : ℓ = fun j =>
      if j = i₀ then β * (dotProduct q q - ropeLagPenalty ω q (p_q - p_k))
      else β * (dotProduct q q - Δ) := by
    funext j; dsimp only [ℓ]; rw [ropeMatrix_self_dot_eq_sub_lagPenalty ω q p_q p_k]
  dsimp only [A_dist, A]; rw [hℓ]
  exact primacy_sink_needle_distractor_log_odds_eq hT
    β (dotProduct q q) Δ (ropeLagPenalty ω q (p_q - p_k)) b₀ i₀

theorem rope_primacy_sink_log_odds_undiminished_iff {m T : ℕ} (hT : 2 ≤ T)
    (ω : Fin m → ℝ) (q : Fin m × Fin 2 → ℝ) (p_q p_k : ℤ)
    {β : ℝ} (hβ : 0 < β) (Δ b₀ : ℝ) (i₀ : Fin T) :
    let R : ℤ → Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ :=
      fun t => ropeMatrix (fun a => (t : ℝ) * ω a)
    let ℓ : Fin T → ℝ := fun j =>
      if j = i₀ then β * dotProduct (R p_q *ᵥ q) (R p_k *ᵥ q)
      else β * (dotProduct q q - Δ)
    let A := softmaxVec (sinkLogits ℓ b₀)
    let A_dist := ∑ j ∈ Finset.univ.erase i₀, A (some j)
    Real.log (((T : ℝ) - 1) * A (some i₀) / A_dist) = β * Δ ↔
      ∀ a : Fin m, planeNormSq q a = 0 ∨ Real.sin (((p_q - p_k : ℤ) : ℝ) * ω a / 2) = 0 := by
  intro R ℓ A A_dist
  rw [rope_primacy_sink_needle_distractor_log_odds_eq hT ω q p_q p_k β Δ b₀ i₀]
  have hmul : β * (Δ - ropeLagPenalty ω q (p_q - p_k)) = β * Δ ↔
      ropeLagPenalty ω q (p_q - p_k) = 0 := by
    constructor
    · intro h
      have hsub : β * ropeLagPenalty ω q (p_q - p_k) = 0 := by linarith
      exact (mul_eq_zero.mp hsub).resolve_left hβ.ne'
    · intro h; rw [h, sub_zero]
  rw [hmul]
  exact ropeLagPenalty_eq_zero_iff ω q (p_q - p_k)

theorem rope_primacy_sink_ratio_eq {m T : ℕ}
    (ω : Fin m → ℝ) (q : Fin m × Fin 2 → ℝ) (p_q p_k : ℤ)
    (β Δ b₀ : ℝ) (i₀ : Fin T) :
    let R : ℤ → Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ :=
      fun t => ropeMatrix (fun a => (t : ℝ) * ω a)
    let ℓ : Fin T → ℝ := fun j =>
      if j = i₀ then β * dotProduct (R p_q *ᵥ q) (R p_k *ᵥ q)
      else β * (dotProduct q q - Δ)
    let A := softmaxVec (sinkLogits ℓ b₀)
    A none / A (some i₀) =
      Real.exp (b₀ - β * dotProduct q q) * Real.exp (β * ropeLagPenalty ω q (p_q - p_k)) := by
  intro R ℓ A
  have hℓ : ℓ = fun j =>
      if j = i₀ then β * (dotProduct q q - ropeLagPenalty ω q (p_q - p_k))
      else β * (dotProduct q q - Δ) := by
    funext j; dsimp only [ℓ]; rw [ropeMatrix_self_dot_eq_sub_lagPenalty ω q p_q p_k]
  dsimp only [A]
  rw [hℓ, primacy_sink_to_needle_ratio_eq β (dotProduct q q) Δ (ropeLagPenalty ω q (p_q - p_k)) b₀ i₀,
    ← Real.exp_add]
  congr 1; ring

/-- **Exact Multiplicative Horizon Factorization (Sink Ceiling × RoPE Exponential Tax).** -/
theorem sinkRopeCascadedHorizon_factorization {n : ℕ}
    (β Δ δ s : ℝ) (ρ : Fin n → ℝ) {b_thr : ℝ} (hb0 : 0 < b_thr) (hb1 : b_thr < 1) :
    sinkRopeCascadedHorizon β Δ δ s ρ b_thr - 1 =
      (1 - s * b_thr / (1 - b_thr)) * Real.exp (-(β * δ)) *
        (cascadedHorizon β Δ ρ b_thr - 1) := by
  unfold sinkRopeCascadedHorizon cascadedHorizon
  have h1b : 1 - b_thr ≠ 0 := (sub_pos.mpr hb1).ne'
  have hexp : Real.exp (β * (Δ - δ)) = Real.exp (-(β * δ)) * Real.exp (β * Δ) := by
    rw [← Real.exp_add]; congr 1; ring
  rw [hexp]
  field_simp [hb0.ne', h1b]
  ring

end PrimacySinkVsRoPE

section RoPEMLASinkCompressionBridge

/-- Uncompressed score decomposing into `ω = 0` sink anchor, `r_c`-dim MLA content, and RoPE planes. -/
noncomputable def fullSinkMLARoPEScore {d dk rc m : ℕ}
    (u_sink : Fin d → ℝ) (W_Q_nope : Matrix (Fin dk) (Fin d) ℝ)
    (W_UK : Matrix (Fin dk) (Fin rc) ℝ) (ω : Fin m → ℝ) (p k : ℤ)
    (q : Fin d → ℝ) (k_sink : ℝ) (c : Fin rc → ℝ) (q_r k_r : Fin m × Fin 2 → ℝ) : ℝ :=
  dotProduct u_sink q * k_sink + mlaKeyLogit W_Q_nope W_UK q c +
    dotProduct (ropeMatrix (fun a => (p : ℝ) * ω a) *ᵥ q_r)
      (ropeMatrix (fun a => (k : ℝ) * ω a) *ᵥ k_r)

/-- Augmented `1 + r_c` decoupled KV latent vector `(k_sink, c_t)` on `Option (Fin rc)`. -/
def augmentedSinkLatent {rc : ℕ} (k_sink : ℝ) (c : Fin rc → ℝ) : Option (Fin rc) → ℝ
  | none => k_sink
  | some i => c i

/-- Absorbed `1 + r_c` decoupled query `(u_sink · q, (W_UKᵀ W_Q_nope) q)`. -/
def augmentedAbsorbedQuery {d dk rc : ℕ}
    (u_sink : Fin d → ℝ) (W_Q_nope : Matrix (Fin dk) (Fin d) ℝ)
    (W_UK : Matrix (Fin dk) (Fin rc) ℝ) (q : Fin d → ℝ) : Option (Fin rc) → ℝ
  | none => dotProduct u_sink q
  | some i => (mlaAbsorbedQuery W_Q_nope W_UK *ᵥ q) i

/-- Compressed decoupled `1 + r_c` MLA + relative-offset RoPE attention logit. -/
noncomputable def compressedSinkMLARoPEScore {d dk rc m : ℕ}
    (u_sink : Fin d → ℝ) (W_Q_nope : Matrix (Fin dk) (Fin d) ℝ)
    (W_UK : Matrix (Fin dk) (Fin rc) ℝ) (ω : Fin m → ℝ) (p k : ℤ)
    (q : Fin d → ℝ) (k_sink : ℝ) (c : Fin rc → ℝ) (q_r k_r : Fin m × Fin 2 → ℝ) : ℝ :=
  dotProduct (augmentedAbsorbedQuery u_sink W_Q_nope W_UK q) (augmentedSinkLatent k_sink c) +
    dotProduct q_r (ropeMatrix (fun a => ((k - p : ℤ) : ℝ) * ω a) *ᵥ k_r)

theorem omega_zero_plane_position_invariant (p k : ℤ) (q_s k_s : Fin 2 → ℝ) :
    dotProduct (rot2 ((p : ℝ) * 0) *ᵥ q_s) (rot2 ((k : ℝ) * 0) *ᵥ k_s) = dotProduct q_s k_s := by
  simp only [mul_zero, rot2_zero, Matrix.one_mulVec]

theorem sink_mla_rope_cache_dim_eq (rc : ℕ) : Fintype.card (Option (Fin rc)) = 1 + rc := by
  rw [Fintype.card_option, Fintype.card_fin]; omega

theorem dotProduct_augmentedSinkLatent {d dk rc : ℕ}
    (u_sink : Fin d → ℝ) (W_Q_nope : Matrix (Fin dk) (Fin d) ℝ)
    (W_UK : Matrix (Fin dk) (Fin rc) ℝ) (q : Fin d → ℝ) (k_sink : ℝ) (c : Fin rc → ℝ) :
    dotProduct (augmentedAbsorbedQuery u_sink W_Q_nope W_UK q) (augmentedSinkLatent k_sink c) =
      dotProduct u_sink q * k_sink + dotProduct (mlaAbsorbedQuery W_Q_nope W_UK *ᵥ q) c := by
  unfold dotProduct; rw [Fintype.sum_option]; rfl

/-- **Exact Decoupled `1 + r_c` Compression:** full score equals compressed score identically. -/
theorem sink_mla_rope_decoupled_compression_exact {d dk rc m : ℕ}
    (u_sink : Fin d → ℝ) (W_Q_nope : Matrix (Fin dk) (Fin d) ℝ)
    (W_UK : Matrix (Fin dk) (Fin rc) ℝ) (ω : Fin m → ℝ) (p k : ℤ)
    (q : Fin d → ℝ) (k_sink : ℝ) (c : Fin rc → ℝ) (q_r k_r : Fin m × Fin 2 → ℝ) :
    fullSinkMLARoPEScore u_sink W_Q_nope W_UK ω p k q k_sink c q_r k_r =
      compressedSinkMLARoPEScore u_sink W_Q_nope W_UK ω p k q k_sink c q_r k_r := by
  unfold fullSinkMLARoPEScore compressedSinkMLARoPEScore
  rw [dotProduct_augmentedSinkLatent, mla_key_weight_absorption W_Q_nope W_UK q c,
    (ropeMatrix_relative_offset ω p k q_r k_r).2]

theorem sink_mla_rope_decoupled_residual_zero {d dk rc m : ℕ}
    (u_sink : Fin d → ℝ) (W_Q_nope : Matrix (Fin dk) (Fin d) ℝ)
    (W_UK : Matrix (Fin dk) (Fin rc) ℝ) (ω : Fin m → ℝ) (p k : ℤ)
    (q : Fin d → ℝ) (k_sink : ℝ) (c : Fin rc → ℝ) (q_r k_r : Fin m × Fin 2 → ℝ) :
    fullSinkMLARoPEScore u_sink W_Q_nope W_UK ω p k q k_sink c q_r k_r -
      compressedSinkMLARoPEScore u_sink W_Q_nope W_UK ω p k q k_sink c q_r k_r = 0 := by
  rw [sink_mla_rope_decoupled_compression_exact, sub_self]

/-- **Self-Match RoPE Lag Isolation:** sink anchor and MLA latent channels pay `0` positional lag;
only rotating RoPE planes pay `ropeLagPenalty ω q_r (p - k)`. -/
theorem sink_mla_rope_self_match_lag_split {d dk rc m : ℕ}
    (u_sink : Fin d → ℝ) (W_Q_nope : Matrix (Fin dk) (Fin d) ℝ)
    (W_UK : Matrix (Fin dk) (Fin rc) ℝ) (ω : Fin m → ℝ) (p k : ℤ)
    (q : Fin d → ℝ) (k_sink : ℝ) (c : Fin rc → ℝ) (q_r : Fin m × Fin 2 → ℝ) :
    fullSinkMLARoPEScore u_sink W_Q_nope W_UK ω p k q k_sink c q_r q_r =
      dotProduct (augmentedAbsorbedQuery u_sink W_Q_nope W_UK q) (augmentedSinkLatent k_sink c) +
        (dotProduct q_r q_r - ropeLagPenalty ω q_r (p - k)) := by
  unfold fullSinkMLARoPEScore
  rw [dotProduct_augmentedSinkLatent, mla_key_weight_absorption W_Q_nope W_UK q c,
    ropeMatrix_self_dot_eq_sub_lagPenalty ω q_r p k]

/-- Single-plane RoPE bilinear score at integer offset `Δ : ℤ`. -/
noncomputable def planeRoPEScore (θ : ℝ) (q k : Fin 2 → ℝ) (Δ : ℤ) : ℝ :=
  dotProduct q (rot2 ((Δ : ℝ) * θ) *ᵥ k)

/-- **Exact 3-Point Cayley–Hamilton Recurrence (`Δ ∈ {0, 1, 2}`):**
`f(2) + f(0) = (2 * cos θ) * f(1)`. -/
theorem rot2_three_point_recurrence (θ : ℝ) (q k : Fin 2 → ℝ) :
    planeRoPEScore θ q k 2 + planeRoPEScore θ q k 0 =
      (2 * Real.cos θ) * planeRoPEScore θ q k 1 := by
  unfold planeRoPEScore
  have h2 : rot2 (((2 : ℤ) : ℝ) * θ) = (2 * Real.cos θ) • rot2 θ - 1 := by
    have hadd : (((2 : ℤ) : ℝ) * θ) = θ + θ := by norm_num; ring
    rw [hadd, rot2_add, rot2_sq]
  have h0 : rot2 (((0 : ℤ) : ℝ) * θ) = 1 := by rw [Int.cast_zero, zero_mul, rot2_zero]
  have h1 : rot2 (((1 : ℤ) : ℝ) * θ) = rot2 θ := by rw [Int.cast_one, one_mul]
  rw [h2, h0, h1, Matrix.sub_mulVec, Matrix.smul_mulVec, Matrix.one_mulVec, dotProduct_sub,
    dotProduct_smul, smul_eq_mul]
  ring

/-- **3-Point Pure-RoPE Sink Impossibility (`cos θ < 1`).** -/
theorem rot2_const_three_point_zero {θ s : ℝ} (hcos : Real.cos θ < 1) (q k : Fin 2 → ℝ)
    (h0 : planeRoPEScore θ q k 0 = s) (h1 : planeRoPEScore θ q k 1 = s)
    (h2 : planeRoPEScore θ q k 2 = s) : s = 0 := by
  have hrec := rot2_three_point_recurrence θ q k
  rw [h0, h1, h2] at hrec
  exact (mul_eq_zero.mp (show (1 - Real.cos θ) * s = 0 by linarith)).resolve_left
    (sub_pos.mpr hcos).ne'

/-- Multi-plane RoPE bilinear score at integer offset `Δ : ℤ`. -/
noncomputable def multiPlaneRoPEScore {m : ℕ} (ω : Fin m → ℝ)
    (q k : Fin m × Fin 2 → ℝ) (Δ : ℤ) : ℝ :=
  dotProduct q (ropeMatrix (fun a => (Δ : ℝ) * ω a) *ᵥ k)

theorem multiPlaneRoPEScore_eq_sum {m : ℕ} (ω : Fin m → ℝ) (q k : Fin m × Fin 2 → ℝ) (Δ : ℤ) :
    multiPlaneRoPEScore ω q k Δ =
      ∑ a : Fin m, planeRoPEScore (ω a) (fun r => q (a, r)) (fun r => k (a, r)) Δ := by
  unfold multiPlaneRoPEScore planeRoPEScore dotProduct
  rw [Fintype.sum_prod_type]
  refine Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun r _ => ?_
  congr 1
  rw [Matrix.mulVec, dotProduct, Fintype.sum_prod_type, Finset.sum_eq_single a]
  · simp [Matrix.mulVec, dotProduct, ropeMatrix]
  · intro b _ hba; simp [ropeMatrix, Ne.symm hba]
  · intro h; exact absurd (Finset.mem_univ a) h

/-- **Uniform-Frequency `m`-Plane 3-Point Impossibility (`cos θ < 1`).** -/
theorem uniform_rope_const_three_point_zero {m : ℕ} {θ s : ℝ} (hcos : Real.cos θ < 1)
    (q k : Fin m × Fin 2 → ℝ)
    (h0 : multiPlaneRoPEScore (fun _ => θ) q k 0 = s)
    (h1 : multiPlaneRoPEScore (fun _ => θ) q k 1 = s)
    (h2 : multiPlaneRoPEScore (fun _ => θ) q k 2 = s) : s = 0 := by
  have hrec : multiPlaneRoPEScore (fun _ => θ) q k 2 + multiPlaneRoPEScore (fun _ => θ) q k 0 =
      (2 * Real.cos θ) * multiPlaneRoPEScore (fun _ => θ) q k 1 := by
    rw [multiPlaneRoPEScore_eq_sum, multiPlaneRoPEScore_eq_sum, multiPlaneRoPEScore_eq_sum,
      ← Finset.sum_add_distrib, Finset.mul_sum]
    exact Finset.sum_congr rfl fun a _ =>
      rot2_three_point_recurrence θ (fun r => q (a, r)) (fun r => k (a, r))
  rw [h0, h1, h2] at hrec
  exact (mul_eq_zero.mp (show (1 - Real.cos θ) * s = 0 by linarith)).resolve_left
    (sub_pos.mpr hcos).ne'

/-- **Arbitrary-Frequency Self-Match 2-Point Impossibility (`Δ ∈ {0, 1}`).** -/
theorem self_dot_rope_const_two_point_zero {m : ℕ} {ω : Fin m → ℝ}
    (hcos : ∀ a : Fin m, Real.cos (ω a) < 1) (q : Fin m × Fin 2 → ℝ) {s : ℝ}
    (h0 : multiPlaneRoPEScore ω q q 0 = s) (h1 : multiPlaneRoPEScore ω q q 1 = s) : s = 0 := by
  have hq0 : multiPlaneRoPEScore ω q q 0 = dotProduct q q := by
    unfold multiPlaneRoPEScore
    have hz : (fun a : Fin m => ((0 : ℤ) : ℝ) * ω a) = (fun _ => (0 : ℝ)) := by funext a; simp
    rw [hz, ropeMatrix_zero, Matrix.one_mulVec]
  have hq1 : multiPlaneRoPEScore ω q q 1 = dotProduct q q - ropeLagPenalty ω q 1 := by
    have h01 := ropeMatrix_self_dot_eq_sub_lagPenalty ω q 0 1
    have hr01 := (ropeMatrix_relative_offset ω 0 1 q q).2
    dsimp only at h01 hr01
    rw [hr01, sub_zero] at h01
    change multiPlaneRoPEScore ω q q 1 = dotProduct q q - ropeLagPenalty ω q (-1) at h01
    rwa [ropeLagPenalty_neg ω q 1] at h01
  have hall := (ropeLagPenalty_eq_zero_iff ω q 1).mp (by linarith)
  have hqzero : dotProduct q q = 0 := by
    rw [← sum_planeNormSq_eq_dotProduct]
    refine Finset.sum_eq_zero fun a _ => ?_
    rcases hall a with hpa | hsin
    · exact hpa
    · exfalso
      have h1sub : 1 - Real.cos (ω a) = 2 * (Real.sin (ω a / 2)) ^ 2 := by
        have hc := Real.cos_two_mul (ω a / 2)
        have hsc := Real.sin_sq_add_cos_sq (ω a / 2)
        rw [show 2 * (ω a / 2) = ω a by ring] at hc
        linarith
      simp only [Int.cast_one, one_mul] at hsin
      rw [hsin] at h1sub
      linarith [hcos a]
  linarith

private lemma one_sub_rot2_norm_sq (θ : ℝ) (v : Fin 2 → ℝ) :
    dotProduct ((1 - rot2 θ) *ᵥ v) ((1 - rot2 θ) *ᵥ v) =
      2 * (1 - Real.cos θ) * dotProduct v v := by
  have hsc := Real.sin_sq_add_cos_sq θ
  simp [dotProduct, Matrix.mulVec, Fin.sum_univ_two, rot2]; nlinarith

private lemma rot2_preserve_dot_self (θ : ℝ) (v : Fin 2 → ℝ) :
    dotProduct (rot2 θ *ᵥ v) (rot2 θ *ᵥ v) = dotProduct v v := by
  have hsc := Real.sin_sq_add_cos_sq θ
  simp [dotProduct, Matrix.mulVec, Fin.sum_univ_two, rot2]; nlinarith

private lemma plane_telescoping_vec (θ : ℝ) (k : Fin 2 → ℝ) (N : ℕ) :
    (1 - rot2 θ) *ᵥ (∑ t ∈ Finset.range N, rot2 ((t : ℝ) * θ) *ᵥ k) =
      k - rot2 ((N : ℝ) * θ) *ᵥ k := by
  induction N with
  | zero => simp [rot2_zero]
  | succ n ih =>
      rw [Finset.sum_range_succ, Matrix.mulVec_add, ih]
      have hstep : (1 - rot2 θ) *ᵥ (rot2 ((n : ℝ) * θ) *ᵥ k) =
          rot2 ((n : ℝ) * θ) *ᵥ k - rot2 (((n + 1 : ℕ) : ℝ) * θ) *ᵥ k := by
        rw [Matrix.sub_mulVec, Matrix.one_mulVec, Matrix.mulVec_mulVec, ← rot2_add]
        congr 2; congr 1; push_cast; ring
      rw [hstep]; abel

private lemma plane_partial_sum_sq_bound {θ : ℝ} (hcos : Real.cos θ < 1)
    (q k : Fin 2 → ℝ) (N : ℕ) :
    (∑ t ∈ Finset.range N, planeRoPEScore θ q k t) ^ 2 ≤
      (2 / (1 - Real.cos θ)) * dotProduct q q * dotProduct k k := by
  set S : Fin 2 → ℝ := ∑ t ∈ Finset.range N, rot2 ((t : ℝ) * θ) *ᵥ k
  have hsum_eq : ∑ t ∈ Finset.range N, planeRoPEScore θ q k t = dotProduct q S := by
    dsimp only [S]; unfold planeRoPEScore
    have hlin : ∀ (s : Finset ℕ) (f : ℕ → Fin 2 → ℝ),
        dotProduct q (∑ t ∈ s, f t) = ∑ t ∈ s, dotProduct q (f t) := by
      intro s f; classical
      induction s using Finset.induction_on with
      | empty => simp
      | @insert a s ha ih => rw [Finset.sum_insert ha, Finset.sum_insert ha, dotProduct_add, ih]
    rw [hlin]
    exact Finset.sum_congr rfl fun t _ => by simp
  have hcs : (dotProduct q S) ^ 2 ≤ dotProduct q q * dotProduct S S := by
    simp only [dotProduct, Fin.sum_univ_two]; nlinarith [sq_nonneg (q 0 * S 1 - q 1 * S 0)]
  have hdiff_sq : dotProduct (k - rot2 ((N : ℝ) * θ) *ᵥ k) (k - rot2 ((N : ℝ) * θ) *ᵥ k) ≤
      4 * dotProduct k k := by
    have hnorm := rot2_preserve_dot_self ((N : ℝ) * θ) k
    have h2 : ∀ (u v : Fin 2 → ℝ), dotProduct (u - v) (u - v) ≤ 2 * (dotProduct u u + dotProduct v v) := by
      intro u v; simp only [dotProduct, Fin.sum_univ_two, Pi.sub_apply]
      nlinarith [sq_nonneg (u 0 + v 0), sq_nonneg (u 1 + v 1)]
    linarith [h2 k (rot2 ((N : ℝ) * θ) *ᵥ k)]
  have htele : 2 * (1 - Real.cos θ) * dotProduct S S ≤ 4 * dotProduct k k := by
    rw [← one_sub_rot2_norm_sq θ S, plane_telescoping_vec θ k N]; exact hdiff_sq
  have hS_le : dotProduct S S ≤ (2 / (1 - Real.cos θ)) * dotProduct k k := by
    rw [div_mul_eq_mul_div, le_div_iff₀ (sub_pos.mpr hcos)]; linarith
  have hqq : 0 ≤ dotProduct q q := by
    simp only [dotProduct, Fin.sum_univ_two]
    nlinarith [sq_nonneg (q 0), sq_nonneg (q 1)]
  rw [hsum_eq]
  calc (dotProduct q S) ^ 2 ≤ dotProduct q q * dotProduct S S := hcs
    _ ≤ dotProduct q q * ((2 / (1 - Real.cos θ)) * dotProduct k k) := mul_le_mul_of_nonneg_left hS_le hqq
    _ = (2 / (1 - Real.cos θ)) * dotProduct q q * dotProduct k k := by ring

/-- **General Arbitrary-`m`, Arbitrary-`(q, k)` Pure Coupled RoPE Sink Impossibility:**
with `∀ a, cos (ω a) < 1` (no `ω = 0` subspace), constancy across all `Δ : ℕ` forces `s = 0`. -/
theorem coupled_rope_all_offsets_const_zero {m : ℕ} {ω : Fin m → ℝ}
    (hcos : ∀ a : Fin m, Real.cos (ω a) < 1) (q k : Fin m × Fin 2 → ℝ) {s : ℝ}
    (hconst : ∀ Δ : ℕ, multiPlaneRoPEScore ω q k Δ = s) : s = 0 := by
  let C : ℝ := ∑ a : Fin m, Real.sqrt ((2 / (1 - Real.cos (ω a))) *
    dotProduct (fun r => q (a, r)) (fun r => q (a, r)) *
    dotProduct (fun r => k (a, r)) (fun r => k (a, r)))
  have hbound : ∀ N : ℕ, (N : ℝ) * |s| ≤ C := by
    intro N
    have hsum_const : ∑ t ∈ Finset.range N, multiPlaneRoPEScore ω q k t = (N : ℝ) * s := by
      calc ∑ t ∈ Finset.range N, multiPlaneRoPEScore ω q k t
          = ∑ _t ∈ Finset.range N, s := Finset.sum_congr rfl fun t _ => hconst t
        _ = (N : ℝ) * s := by rw [Finset.sum_const, Finset.card_range, nsmul_eq_mul]
    rw [show (N : ℝ) * |s| = |∑ t ∈ Finset.range N, multiPlaneRoPEScore ω q k t| by
      rw [hsum_const, abs_mul, abs_of_nonneg (Nat.cast_nonneg (α := ℝ) N)]]
    have hswap : ∑ t ∈ Finset.range N, multiPlaneRoPEScore ω q k t =
        ∑ a : Fin m, ∑ t ∈ Finset.range N,
          planeRoPEScore (ω a) (fun r => q (a, r)) (fun r => k (a, r)) t := by
      simp_rw [multiPlaneRoPEScore_eq_sum]; exact Finset.sum_comm
    rw [hswap]
    refine le_trans (Finset.abs_sum_le_sum_abs _ _) (Finset.sum_le_sum fun a _ => ?_)
    have hle := Real.sqrt_le_sqrt
      (plane_partial_sum_sq_bound (hcos a) (fun r => q (a, r)) (fun r => k (a, r)) N)
    rwa [Real.sqrt_sq_eq_abs] at hle
  by_contra hs
  obtain ⟨N, hN⟩ := exists_nat_gt (C / |s|)
  linarith [hbound N, (div_lt_iff₀ (abs_pos.mpr hs)).mp hN]

/-- Concrete unit query/key basis vector `e₀ = ![1, 0]` in `ℝ²`. -/
def unitE0 : Fin 2 → ℝ := ![1, 0]

theorem pure_coupled_rope_witness_eval_zero :
    planeRoPEScore (Real.pi / 2) unitE0 unitE0 0 = 1 := by
  unfold planeRoPEScore unitE0; simp [dotProduct, Matrix.mulVec, Fin.sum_univ_two, rot2]

theorem pure_coupled_rope_witness_eval_one :
    planeRoPEScore (Real.pi / 2) unitE0 unitE0 1 = 0 := by
  unfold planeRoPEScore unitE0
  simp [dotProduct, Matrix.mulVec, Fin.sum_univ_two, rot2, Real.cos_pi_div_two]

theorem pure_coupled_rope_witness_eval_two :
    planeRoPEScore (Real.pi / 2) unitE0 unitE0 2 = -1 := by
  unfold planeRoPEScore unitE0
  have hpi : (2 : ℝ) * (Real.pi / 2) = Real.pi := by ring
  simp [dotProduct, Matrix.mulVec, Fin.sum_univ_two, rot2, hpi, Real.cos_pi]

theorem pure_coupled_rope_witness_no_nonzero_sink :
    ¬ ∃ (s : ℝ), s ≠ 0 ∧
      planeRoPEScore (Real.pi / 2) unitE0 unitE0 0 = s ∧
      planeRoPEScore (Real.pi / 2) unitE0 unitE0 1 = s ∧
      planeRoPEScore (Real.pi / 2) unitE0 unitE0 2 = s := by
  rintro ⟨s, hs, h0, h1, h2⟩
  exact hs (rot2_const_three_point_zero (by rw [Real.cos_pi_div_two]; norm_num) unitE0 unitE0 h0 h1 h2)

end RoPEMLASinkCompressionBridge

end PrimacySinkVsRoPELagDichotomy

end StandaloneProofs.MechanisticInterpretability.AttentionIntrinsicGaugeRoPEAndMLACompression
