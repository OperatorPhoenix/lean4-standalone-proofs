import Mathlib

/-!
# Quantization Lattice Geometry, SmoothQuant Minimax, Equilibration & Algebraic E₈ Parity

A self-contained Lean 4 formalization of uniform and channel-equilibrated quantization lattice
geometry, SmoothQuant diagonal-gauge optimality and minimax condition-number thresholds, sharp
`ℓ_∞` quantized Top-`k` Mixture-of-Experts (MoE) routing preservation, orthogonal Walsh–Hadamard
`H₄` spike suppression, and the Conway–Sloane `E₈` root-lattice nested sublattice structure and
covering radius (`R_cov(E₈)² ≤ 1` vs. scalar `ℤ⁸` deep hole `R_cov(ℤ⁸)² ≥ 2`).

## Contents

1. **Section 1 — Self-Contained Preliminaries:**
   - Signed-fan margin/mass/condition-number primitives (`fanMargin`, `grossMass`, `kappa`,
     `flipRadius`, `AdmissibleRel`, `no_flip_of_lt_flipRadius`), strict Top-`k` router cone
     primitives (`TopKCone`, `wallPairs`, `wallDist`, `topKRadius`,
     `mem_topKCone_of_norm_lt_topKRadius`), diagonal-gain commutation (`gain_commutes_iff`),
     and coupled rescaling edit cost (`gaugeEditCost`).
2. **Section 2 — Uniform Quantization Margin, Outlier Collapse & SmoothQuant Diagonal-Gauge Optimality:**
   - `quant_dot_error_bound`, `quant_margin_lower_bound`, `quant_decision_preserved`,
     `advQuantized_hits_zero_at_boundary`, `advQuantized_flips_above_boundary`,
     `sharp_uniform_quant_no_flip_iff`, `relQuant_no_flip_of_lt_flipRadius`, and
     `joint_wa_quant_error_bound`.
   - `outlier_amplifies_step_and_error`, `single_outlier_flips_readout`.
   - `smoothQuant_dot_invariant`, `smoothQuant_matrix_invariant`, `smoothQuant_matches_editGauge`,
     `linearJointProxy_min_iff`, `quadJointProxy_eq_gaugeEditCost`, `quadJointProxy_min_iff`,
     `smoothQuant_minimax_iff`, `smoothQuant_multichannel_min_iff`,
     `smoothQuant_outlier_sqrt_reduction`.
   - `euclidean_norm_le_sqrt_dim_mul_half_step`, `quantized_topk_routing_preserved`,
     `quantized_topk_routing_preserved_l1`, `quantized_topk_routing_preserved_maxNorm`.
3. **Section 3 — Sharp `ℓ_∞` Quantized Top-`k` Routing, Orthogonal Commutant & SmoothQuant Minimax:**
   - `wallDistL1`, `topKRadiusL1`, `l2_norm_le_l1Norm`, `l1Norm_le_sqrt_dim_mul_l2_norm`,
     `l1Norm_eq_l2_norm_of_one_sparse`, `l1Norm_eq_sqrt_dim_mul_l2_norm_of_flat`.
   - `advQuantizedVec_hits_wall_at_topKRadiusL1`, `advQuantizedVec_exits_topKCone_of_ge_topKRadiusL1`,
     `advQuantizedVec_strict_flip_of_gt_topKRadiusL1`, `sharp_quantized_topk_routing_iff`,
     `topKRadiusL1_sandwich_lower`, `topKRadiusL1_sandwich_upper`.
   - `diag_gain_commutes_matrix_iff`, `diag_gain_commutes_orthogonal_router_iff`,
     `diag_gain_conj_orthogonal_iff`, `diag_gain_nonscalar_swap_defect`.
   - `smoothQuant_maxNorm_excess_eq`, `smoothQuant_maxNorm_minimax_grossMass_le`,
     `smoothQuant_maxNorm_minimax_grossMass_eq_iff`, `smoothQuant_absAct_gauge_attains_minimax`,
     `smoothQuant_minimax_noFlip_requires_lt_flipRadius`,
     `smoothQuant_exists_gauge_noFlip_iff_lt_flipRadius`,
     `smoothQuant_exists_gauge_noFlip_iff_kappa_lt`, `smoothQuant_topKCone_iff`.
4. **Section 4 — Translation-Gauge Centering, Asymmetric Grids, Channel Equilibration & Walsh–Hadamard `H₄`:**
   - `gauge_centered_unembed_preserves_margins_and_shrinks_cone`,
     `asymmetric_dot_error_lt_half_symmetric_on_pos_cone`,
     `channel_equilibrated_dot_error_bound`, `channel_equilibrated_outlier_separation_witness`,
     `hadamard4_preserves_dot_product`, `hadamard4_involutive`, `hadamard4_spike_linf_halved`.
5. **Section 5 — Algebraic `E₈` Root Lattice, Covering Radius (`R_cov(E₈)² ≤ 1`) & Activation/Wave Envelopes:**
   - `InE8`, `e8_add_closed`, `e8_self_similar_nested_sublattice_closure`, `e8_bit_exact_dyadic_split`.
   - `e8_covering_radius_sq_le_one`, `z8_deep_hole_lower_bound`,
     `e8_covering_radius_sq_le_one_beats_z8`.
   - `algebraic_activation_uniform_envelope_bound`, `wave_plus_lattice_residual_contraction`,
     `algebraic_gpt2_end_to_end_winner_certification`.

## Prior Art & Attribution

- **Provenance Badge:** `Exact Sharpening / Boundary Counterexample` + `Mechanization of Known Theorem`
  + `Conditional Reduction / Cross-Domain Bridge`.
- **Verified Literature Citations:**
  - **John H. Conway & Neil J. A. Sloane**, *Sphere Packings, Lattices and Groups*,
    Springer-Verlag, 1988 (3rd ed., 1999): construction of the `E₈ = D₈ ∪ (D₈ + (1/2)⁸)`
    unimodular root lattice, its exact covering radius `R_cov(E₈) = 1` (`R_cov² = 1` vs.
    `R_cov(ℤ⁸)² = 2`), and nearest-lattice-point decoding.
  - **Albert Tseng, Jerry Chee, Qingyao Sun, Volodymyr Kuleshov & Christopher De Sa**,
    "QuIP#: Even Better LLM Quantization with Hadamard Incoherence and Lattice Codebooks,"
    *ICML 2024* (application of the `E₈` lattice codebook to neural-network weight quantization).
  - **Guangxuan Xiao, Ji Lin, Mickael Seznec, Hao Wu, Julien Demouth & Song Han**,
    "SmoothQuant: Accurate and Efficient Post-Training Quantization for Large Language Models,"
    *ICML 2023* (diagonal weight–activation migration `W diag(s), diag(s)⁻¹ x`).
  - **Saleh Ashkboos, Amirkeivan Mohtashami, Maximilian L. Croci, Bo Li, Pashmina Cameron,
    Martin Jaggi, Dan Alistarh, Torsten Hoefler & James Hensman**,
    "QuaRot: Outlier-Free 4-Bit Inference in Rotated LLMs," *NeurIPS 2024*
    (orthogonal Walsh–Hadamard rotations to suppress `ℓ_∞` activation spikes).
- **Exact Contribution Beyond Literature:**
  - Proves exact `iff` tightness for uniform `ℓ_∞` quantization (`sharp_uniform_quant_no_flip_iff`,
    `sharp_quantized_topk_routing_iff`) with exact `√d` sandwich endpoints on 1-sparse vs. flat walls.
  - Exhibits an explicit outlier-collapse witness (`single_outlier_flips_readout`) showing a single
    coordinate `|x_k| > 2 Q ⟨w, x⟩ / ‖w‖₁` flips the quantized decision **even when `w_k = 0`**.
  - Proves `diag(g)` commutes with all orthogonal routers `Q ∈ O(d)` iff `g` is constant
    (`diag_gain_commutes_orthogonal_router_iff`), and proves the exact SmoothQuant condition-number
    threshold (`smoothQuant_exists_gauge_noFlip_iff_kappa_lt`).
  - Mechanizes the algebraic structure of `E₈` (group closure, `2^k`-dyadic self-similar nesting,
    covering radius upper bound `R_cov² ≤ 1`, and exact `2×` worst-case squared-error advantage over
    `ℤ⁸` at equal unit covolume `det = 1`) via elementary parity/pigeonhole duality between `D₈`
    and `D₈ + (1/2)⁸`.

## Scope & Non-Claims

- Uniform quantization bounds assume an `ℓ_∞` error envelope `|q(x)_i - x_i| ≤ Δ / 2` (no
  clipping/saturation beyond dynamic range).
- `hadamard4_*` formalizes the exact `4 × 4` normalized Walsh–Hadamard matrix `H₄` (extending by
  Kronecker products to `2^k × 2^k`, not arbitrary non-power-of-two dimensions).
- `algebraic_activation_uniform_envelope_bound`, `wave_plus_lattice_residual_contraction`, and
  `algebraic_gpt2_end_to_end_winner_certification` are abstract `L_∞`/`L_2` error propagation laws
  assuming caller-supplied uniform activation error `ε_act` and lattice scale contraction
  `s_res < s_raw`; they do not prove a specific Padé/tropical approximation error for a particular
  transcendental function inside this module.
-/

set_option autoImplicit false

namespace StandaloneProofs.FloatingPointVerification.QuantizationLatticeSmoothQuantAndE8Parity

open scoped BigOperators Matrix
open Finset

/-! ## Section 1: Self-Contained Preliminaries -/

section Preliminaries

variable {ι : Type*}

/-- Signed fan margin `M = ∑_{i ∈ s} f_i`. -/
def fanMargin (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, f i

/-- Gross fan mass `G = ∑_{i ∈ s} |f_i|`. -/
def grossMass (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, |f i|

/-- Gross-to-net condition number `κ = G / M`. -/
noncomputable def kappa (s : Finset ι) (f : ι → ℝ) : ℝ :=
  grossMass s f / fanMargin s f

/-- Sharp coordinatewise-relative no-flip radius `r* = κ⁻¹ = M / G`. -/
noncomputable def flipRadius (s : Finset ι) (f : ι → ℝ) : ℝ :=
  (kappa s f)⁻¹

/-- Coordinatewise-relative perturbation class: `|δ_i| ≤ ε |f_i|` for every `i ∈ s`. -/
def AdmissibleRel (s : Finset ι) (f : ι → ℝ) (ε : ℝ) (δ : ι → ℝ) : Prop :=
  ∀ i ∈ s, |δ i| ≤ ε * |f i|

theorem fanMargin_le_grossMass (s : Finset ι) (f : ι → ℝ) :
    fanMargin s f ≤ grossMass s f :=
  Finset.sum_le_sum fun i _ => le_abs_self (f i)

theorem grossMass_pos_of_margin_pos {s : Finset ι} {f : ι → ℝ} (hM : 0 < fanMargin s f) :
    0 < grossMass s f :=
  lt_of_lt_of_le hM (fanMargin_le_grossMass s f)

theorem one_le_kappa {s : Finset ι} {f : ι → ℝ} (hM : 0 < fanMargin s f) :
    1 ≤ kappa s f := by
  unfold kappa
  rw [one_le_div hM]
  exact fanMargin_le_grossMass s f

theorem flipRadius_eq_margin_div_grossMass (s : Finset ι) (f : ι → ℝ) :
    flipRadius s f = fanMargin s f / grossMass s f := by
  unfold flipRadius kappa
  rw [inv_div]

theorem perturbed_margin_lower_bound {s : Finset ι} {f δ : ι → ℝ} {ε : ℝ}
    (hadm : AdmissibleRel s f ε δ) :
    fanMargin s f - ε * grossMass s f ≤ fanMargin s (fun i => f i + δ i) := by
  unfold fanMargin grossMass
  rw [Finset.sum_add_distrib, Finset.mul_sum, sub_eq_add_neg, ← Finset.sum_neg_distrib]
  apply add_le_add_right
  exact Finset.sum_le_sum fun i hi => neg_le_of_abs_le (hadm i hi)

theorem no_flip_of_lt_flipRadius {s : Finset ι} {f δ : ι → ℝ} {ε : ℝ}
    (hM : 0 < fanMargin s f) (hε : ε < flipRadius s f) (hadm : AdmissibleRel s f ε δ) :
    0 < fanMargin s (fun i => f i + δ i) := by
  have hG : 0 < grossMass s f := grossMass_pos_of_margin_pos hM
  rw [flipRadius_eq_margin_div_grossMass, lt_div_iff₀ hG] at hε
  linarith [perturbed_margin_lower_bound hadm]

/-- Strict Top-`k` routing region for router rows `W : ι → V` and active expert set `S`. -/
def TopKCone {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    (W : ι → V) (S : Finset ι) : Set V :=
  {x : V | ∀ i ∈ S, ∀ j ∉ S, 0 < inner ℝ (W i - W j) x}

/-- Cross-boundary expert pairs `(i, j)` with `i ∈ S` and `j ∉ S`. -/
def wallPairs [Fintype ι] [DecidableEq ι] (S : Finset ι) : Finset (ι × ι) :=
  S ×ˢ Sᶜ

theorem mem_wallPairs_iff [Fintype ι] [DecidableEq ι] (S : Finset ι) (p : ι × ι) :
    p ∈ wallPairs S ↔ p.1 ∈ S ∧ p.2 ∉ S := by
  simp [wallPairs]

/-- Signed Euclidean distance from `x` to the wall hyperplane `⟨W_{p.1} - W_{p.2}, ·⟩ = 0`. -/
noncomputable def wallDist {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    (W : ι → V) (x : V) (p : ι × ι) : ℝ :=
  inner ℝ (W p.1 - W p.2) x / ‖W p.1 - W p.2‖

/-- Exact Euclidean margin radius `r*(x, S) = min_{i ∈ S, j ∉ S} ⟨W_i - W_j, x⟩ / ‖W_i - W_j‖`. -/
noncomputable def topKRadius {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    [Fintype ι] [DecidableEq ι] (W : ι → V) (S : Finset ι)
    (hwall : (wallPairs S).Nonempty) (x : V) : ℝ :=
  (wallPairs S).inf' hwall (wallDist W x)

theorem wallNormal_ne_zero_of_mem_topKCone {V : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] {W : ι → V} {S : Finset ι} {x : V}
    (hx : x ∈ TopKCone W S) {i j : ι} (hi : i ∈ S) (hj : j ∉ S) :
    W i - W j ≠ 0 := fun hzero => by
  have hpos := hx i hi j hj
  rw [hzero, inner_zero_left] at hpos
  exact lt_irrefl 0 hpos

theorem wallNormal_norm_pos_of_mem_topKCone {V : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] {W : ι → V} {S : Finset ι} {x : V}
    (hx : x ∈ TopKCone W S) {i j : ι} (hi : i ∈ S) (hj : j ∉ S) :
    0 < ‖W i - W j‖ :=
  norm_pos_iff.mpr (wallNormal_ne_zero_of_mem_topKCone hx hi hj)

theorem mem_topKCone_of_norm_lt_topKRadius {V : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] [Fintype ι] [DecidableEq ι] {W : ι → V} {S : Finset ι}
    (hwall : (wallPairs S).Nonempty) {x δ : V} (hx : x ∈ TopKCone W S)
    (hδ : ‖δ‖ < topKRadius W S hwall x) :
    x + δ ∈ TopKCone W S := by
  intro i hi j hj
  have hp : (i, j) ∈ wallPairs S := (mem_wallPairs_iff S (i, j)).mpr ⟨hi, hj⟩
  have hnorm : 0 < ‖W i - W j‖ := wallNormal_norm_pos_of_mem_topKCone hx hi hj
  have hlt_wall : ‖δ‖ < inner ℝ (W i - W j) x / ‖W i - W j‖ :=
    lt_of_lt_of_le hδ (Finset.inf'_le (wallDist W x) hp)
  have hmul := (lt_div_iff₀ hnorm).mp hlt_wall
  have hneg : -inner ℝ (W i - W j) δ ≤ ‖W i - W j‖ * ‖δ‖ :=
    le_trans (neg_le_abs _) (abs_real_inner_le_norm (W i - W j) δ)
  rw [inner_add_right]
  linarith

/-- Squared Euclidean edit cost of a coupled `(Δu, Δd)` edit in gauge `α`:
`‖α • Δu‖² + ‖α⁻¹ • Δd‖²`. -/
noncomputable def gaugeEditCost {U D : Type*} [NormedAddCommGroup U] [NormedSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D] (α : ℝ) (Δu : U) (Δd : D) : ℝ :=
  ‖α • Δu‖ ^ 2 + ‖α⁻¹ • Δd‖ ^ 2

/-- Coordinate commutator identity for `diag(g) Q - Q diag(g)`. -/
theorem gain_coordinates {I : Type*} [Fintype I] (Q : I → I → ℝ) (g x : I → ℝ) (i : I) :
    g i * (∑ j, Q i j * x j) - (∑ j, Q i j * (g j * x j)) =
      ∑ j, (g i - g j) * Q i j * x j := by
  rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun j _ => by ring

/-- Exact coordinatewise commutation characterization for a diagonal gain `diag(g)` and matrix `Q`. -/
theorem gain_commutes_iff {I : Type*} [Fintype I] (Q : I → I → ℝ) (g : I → ℝ) :
    (∀ (x : I → ℝ) i, g i * (∑ j, Q i j * x j) = ∑ j, Q i j * (g j * x j)) ↔
      ∀ i j, g i = g j ∨ Q i j = 0 := by
  classical
  constructor
  · intro h i j
    let e : I → ℝ := fun k => if k = j then 1 else 0
    have zero := (gain_coordinates Q g e i).symm.trans (sub_eq_zero.mpr (h e i))
    simpa [e, mul_ite, sub_eq_zero, mul_eq_zero] using zero
  · intro h x i
    apply sub_eq_zero.mp
    rw [gain_coordinates]
    apply Finset.sum_eq_zero
    intro j _
    rcases h i j with he | hz
    · simp [he]
    · simp [hz]

end Preliminaries

/-! ## Section 2: Exact Uniform Quantization Margin, Outlier Collapse & SmoothQuant Gauge -/

section UniformQuantization

variable {ι : Type*}

/-- Dot product restricted to finite support `s : Finset ι`. -/
def dotOn (s : Finset ι) (w x : ι → ℝ) : ℝ :=
  ∑ i ∈ s, w i * x i

/-- `ℓ₁` norm restricted to finite support `s : Finset ι`. -/
def l1Norm (s : Finset ι) (w : ι → ℝ) : ℝ :=
  ∑ i ∈ s, |w i|

/-- Uniform coordinatewise quantization error bound: `|qx i - x i| ≤ Δ / 2` on `s`. -/
def UniformQuantError (s : Finset ι) (Δ : ℝ) (x qx : ι → ℝ) : Prop :=
  ∀ i ∈ s, |qx i - x i| ≤ Δ / 2

/-- Adversarial worst-case grid-alignment quantization error opposing the sign of `w i`. -/
noncomputable def advQuantErr (w : ι → ℝ) (Δ : ℝ) (i : ι) : ℝ :=
  if 0 ≤ w i then -(Δ / 2) else Δ / 2

/-- Adversarial quantized vector `x + advQuantErr w Δ`. -/
noncomputable def advQuantized (w : ι → ℝ) (Δ : ℝ) (x : ι → ℝ) : ι → ℝ :=
  fun i => x i + advQuantErr w Δ i

theorem l1Norm_nonneg (s : Finset ι) (w : ι → ℝ) : 0 ≤ l1Norm s w :=
  Finset.sum_nonneg fun i _ => abs_nonneg (w i)

/-- **Exact `ℓ₁`/`ℓ∞` Hölder quantization error bound:**
`UniformQuantError s Δ x qx → |⟨w, qx⟩ - ⟨w, x⟩| ≤ (Δ / 2) * ‖w‖₁`. -/
theorem quant_dot_error_bound (s : Finset ι) (w x qx : ι → ℝ) (Δ : ℝ)
    (herr : UniformQuantError s Δ x qx) :
    |dotOn s w qx - dotOn s w x| ≤ (Δ / 2) * l1Norm s w := by
  have hdiff : dotOn s w qx - dotOn s w x = ∑ i ∈ s, w i * (qx i - x i) := by
    unfold dotOn
    rw [← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  rw [hdiff]
  calc
    |∑ i ∈ s, w i * (qx i - x i)|
      ≤ ∑ i ∈ s, |w i * (qx i - x i)| := Finset.abs_sum_le_sum_abs _ _
    _ = ∑ i ∈ s, |w i| * |qx i - x i| := Finset.sum_congr rfl fun i _ => abs_mul _ _
    _ ≤ ∑ i ∈ s, |w i| * (Δ / 2) :=
        Finset.sum_le_sum fun i hi => mul_le_mul_of_nonneg_left (herr i hi) (abs_nonneg _)
    _ = (Δ / 2) * l1Norm s w := by
        unfold l1Norm
        rw [← Finset.sum_mul, mul_comm]

/-- Lower bound on the quantized linear readout: `⟨w, x⟩ - (Δ / 2) * ‖w‖₁ ≤ ⟨w, qx⟩`. -/
theorem quant_margin_lower_bound (s : Finset ι) (w x qx : ι → ℝ) (Δ : ℝ)
    (herr : UniformQuantError s Δ x qx) :
    dotOn s w x - (Δ / 2) * l1Norm s w ≤ dotOn s w qx := by
  have h := (abs_le.mp (quant_dot_error_bound s w x qx Δ herr)).1
  linarith

/-- **Sufficient Linear Decision Preservation under Uniform Quantization:**
whenever `(Δ / 2) * ‖w‖₁ < ⟨w, x⟩`, every `Δ`-accurate quantization preserves `0 < ⟨w, qx⟩`. -/
theorem quant_decision_preserved (s : Finset ι) (w x qx : ι → ℝ) (Δ : ℝ)
    (hmargin : (Δ / 2) * l1Norm s w < dotOn s w x)
    (herr : UniformQuantError s Δ x qx) :
    0 < dotOn s w qx := by
  linarith [quant_margin_lower_bound s w x qx Δ herr]

/-- The adversarial grid-alignment witness `advQuantized w Δ x` is admissible for every `Δ ≥ 0`. -/
theorem advQuantized_admissible (s : Finset ι) (w x : ι → ℝ) {Δ : ℝ} (hΔ : 0 ≤ Δ) :
    UniformQuantError s Δ x (advQuantized w Δ x) := by
  intro i _
  unfold advQuantized advQuantErr
  simp only [add_sub_cancel_left]
  split_ifs
  · rw [abs_neg, abs_of_nonneg (by linarith)]
  · rw [abs_of_nonneg (by linarith)]

/-- Exact readout value attained by the adversarial grid-alignment witness:
`⟨w, advQuantized w Δ x⟩ = ⟨w, x⟩ - (Δ / 2) * ‖w‖₁`. -/
theorem advQuantized_dot_eq (s : Finset ι) (w x : ι → ℝ) (Δ : ℝ) :
    dotOn s w (advQuantized w Δ x) = dotOn s w x - (Δ / 2) * l1Norm s w := by
  unfold dotOn advQuantized advQuantErr l1Norm
  have hterm : ∀ i ∈ s,
      w i * (x i + if 0 ≤ w i then -(Δ / 2) else Δ / 2) = w i * x i - (Δ / 2) * |w i| := by
    intro i _
    split_ifs with hw
    · rw [abs_of_nonneg hw]; ring
    · rw [abs_of_neg (not_le.mp hw)]; ring
  rw [Finset.sum_congr rfl hterm, Finset.sum_sub_distrib, ← Finset.mul_sum]

/-- **Exact Boundary Attainment (`⟨w, q(x)⟩ = 0`):** at `(Δ / 2) * ‖w‖₁ = ⟨w, x⟩`, the adversarial
grid-alignment witness hits exact zero margin. -/
theorem advQuantized_hits_zero_at_boundary (s : Finset ι) (w x : ι → ℝ) {Δ : ℝ} (hΔ : 0 ≤ Δ)
    (hbd : (Δ / 2) * l1Norm s w = dotOn s w x) :
    UniformQuantError s Δ x (advQuantized w Δ x) ∧ dotOn s w (advQuantized w Δ x) = 0 := by
  refine ⟨advQuantized_admissible s w x hΔ, ?_⟩
  rw [advQuantized_dot_eq, hbd, sub_self]

/-- **Strict Flip Above the Boundary:** whenever `⟨w, x⟩ < (Δ / 2) * ‖w‖₁`, the adversarial
witness strictly flips the readout sign negative. -/
theorem advQuantized_flips_above_boundary (s : Finset ι) (w x : ι → ℝ) {Δ : ℝ} (hΔ : 0 ≤ Δ)
    (hgt : dotOn s w x < (Δ / 2) * l1Norm s w) :
    UniformQuantError s Δ x (advQuantized w Δ x) ∧ dotOn s w (advQuantized w Δ x) < 0 := by
  refine ⟨advQuantized_admissible s w x hΔ, ?_⟩
  rw [advQuantized_dot_eq]
  linarith

/-- **Sharp Necessary-and-Sufficient Uniform Quantization No-Flip Theorem (`↔`):**
For any step size `Δ ≥ 0`, every `Δ`-accurate quantization preserves `0 < ⟨w, qx⟩`
**if and only if** `(Δ / 2) * ‖w‖₁ < ⟨w, x⟩`. -/
theorem sharp_uniform_quant_no_flip_iff (s : Finset ι) (w x : ι → ℝ) {Δ : ℝ} (hΔ : 0 ≤ Δ) :
    (∀ qx : ι → ℝ, UniformQuantError s Δ x qx → 0 < dotOn s w qx) ↔
      (Δ / 2) * l1Norm s w < dotOn s w x := by
  constructor
  · intro hall
    have hpos := hall (advQuantized w Δ x) (advQuantized_admissible s w x hΔ)
    rw [advQuantized_dot_eq] at hpos
    linarith
  · intro hlt qx herr
    exact quant_decision_preserved s w x qx Δ hlt herr

/-- **Relative Coordinatewise Quantization No-Flip Theorem:**
Under relative coordinatewise quantization `|qx i - x i| ≤ ε * |x i|`, positive linear readout
`0 < ⟨w, x⟩` is preserved whenever `ε < flipRadius s (fun i => w i * x i)`. -/
theorem relQuant_no_flip_of_lt_flipRadius (s : Finset ι) (w x qx : ι → ℝ) {ε : ℝ}
    (hM : 0 < dotOn s w x)
    (hε : ε < flipRadius s (fun i => w i * x i))
    (hrel : ∀ i ∈ s, |qx i - x i| ≤ ε * |x i|) :
    0 < dotOn s w qx := by
  let f : ι → ℝ := fun i => w i * x i
  let δ : ι → ℝ := fun i => w i * (qx i - x i)
  have hadm : AdmissibleRel s f ε δ := by
    intro i hi
    dsimp only [f, δ]
    rw [abs_mul, abs_mul]
    calc
      |w i| * |qx i - x i| ≤ |w i| * (ε * |x i|) :=
        mul_le_mul_of_nonneg_left (hrel i hi) (abs_nonneg _)
      _ = ε * (|w i| * |x i|) := by ring
  have hpos := no_flip_of_lt_flipRadius (s := s) (f := f) (δ := δ) hM hε hadm
  have hsum : dotOn s w qx = fanMargin s (fun i => f i + δ i) := by
    unfold dotOn fanMargin
    exact Finset.sum_congr rfl fun i _ => by dsimp only [f, δ]; ring
  rwa [hsum]

/-- **Simultaneous Weight + Activation Quantization Error Bound:**
when weights are quantized within `Δ_w / 2` and activations within `Δ_x / 2`,
`|⟨qw, qx⟩ - ⟨w, x⟩| ≤ (Δ_x / 2) ‖w‖₁ + (Δ_w / 2) ‖x‖₁ + (Δ_w Δ_x / 4) |s|`. -/
theorem joint_wa_quant_error_bound (s : Finset ι) (w qw x qx : ι → ℝ) (Δ_w Δ_x : ℝ)
    (hΔw : 0 ≤ Δ_w) (hw : UniformQuantError s Δ_w w qw) (hx : UniformQuantError s Δ_x x qx) :
    |dotOn s qw qx - dotOn s w x| ≤
      (Δ_x / 2) * l1Norm s w + (Δ_w / 2) * l1Norm s x + (Δ_w * Δ_x / 4) * (s.card : ℝ) := by
  have hdiff : dotOn s qw qx - dotOn s w x =
      ∑ i ∈ s, (w i * (qx i - x i) + (qw i - w i) * x i + (qw i - w i) * (qx i - x i)) := by
    unfold dotOn
    rw [← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  rw [hdiff]
  calc
    |∑ i ∈ s, (w i * (qx i - x i) + (qw i - w i) * x i + (qw i - w i) * (qx i - x i))|
      ≤ ∑ i ∈ s, |w i * (qx i - x i) + (qw i - w i) * x i + (qw i - w i) * (qx i - x i)| :=
        Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i ∈ s, ((Δ_x / 2) * |w i| + (Δ_w / 2) * |x i| + Δ_w * Δ_x / 4) := by
        refine Finset.sum_le_sum fun i hi => ?_
        have h1 : |w i * (qx i - x i)| ≤ (Δ_x / 2) * |w i| := by
          rw [abs_mul, mul_comm]
          exact mul_le_mul_of_nonneg_right (hx i hi) (abs_nonneg _)
        have h2 : |(qw i - w i) * x i| ≤ (Δ_w / 2) * |x i| := by
          rw [abs_mul]
          exact mul_le_mul_of_nonneg_right (hw i hi) (abs_nonneg _)
        have h3 : |(qw i - w i) * (qx i - x i)| ≤ Δ_w * Δ_x / 4 := by
          rw [abs_mul]
          have hmul := mul_le_mul (hw i hi) (hx i hi) (abs_nonneg _) (by linarith)
          linarith
        have htri1 := abs_add_le (w i * (qx i - x i) + (qw i - w i) * x i)
          ((qw i - w i) * (qx i - x i))
        have htri2 := abs_add_le (w i * (qx i - x i)) ((qw i - w i) * x i)
        linarith
    _ = (Δ_x / 2) * l1Norm s w + (Δ_w / 2) * l1Norm s x + (Δ_w * Δ_x / 4) * (s.card : ℝ) := by
        unfold l1Norm
        rw [Finset.sum_add_distrib, Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum,
          Finset.sum_const, nsmul_eq_mul]
        ring

end UniformQuantization

section SmoothQuantGauge

variable {ι : Type*}

/-- Symmetric per-tensor max-norm quantization step `Δ(x) = ‖x‖_∞ / Q` on nonempty support `s`. -/
noncomputable def maxNormStep (s : Finset ι) (hs : s.Nonempty) (Q : ℝ) (x : ι → ℝ) : ℝ :=
  (s.sup' hs (fun i => |x i|)) / Q

theorem maxNormStep_nonneg (s : Finset ι) (hs : s.Nonempty) {Q : ℝ} (hQ : 0 < Q) (x : ι → ℝ) :
    0 ≤ maxNormStep s hs Q x := by
  unfold maxNormStep
  rcases hs with ⟨i₀, hi₀⟩
  exact div_nonneg (le_trans (abs_nonneg (x i₀)) (Finset.le_sup' (fun i => |x i|) hi₀)) hQ.le

/-- **Outlier-Amplification Floor:**
Any single activation coordinate `k ∈ s` forces both `|x k| / Q ≤ maxNormStep s hs Q x` and a
linear worst-case readout error floor `(|x k| / (2 Q)) * ‖w‖₁ ≤ (Δ(x) / 2) * ‖w‖₁`. -/
theorem outlier_amplifies_step_and_error (s : Finset ι) (hs : s.Nonempty) (w x : ι → ℝ)
    {Q : ℝ} (hQ : 0 < Q) {k : ι} (hk : k ∈ s) :
    |x k| / Q ≤ maxNormStep s hs Q x ∧
      (|x k| / (2 * Q)) * l1Norm s w ≤ (maxNormStep s hs Q x / 2) * l1Norm s w := by
  have hstep : |x k| / Q ≤ maxNormStep s hs Q x :=
    div_le_div_of_nonneg_right (Finset.le_sup' (fun i => |x i|) hk) hQ.le
  refine ⟨hstep, ?_⟩
  have hhalf : |x k| / (2 * Q) ≤ maxNormStep s hs Q x / 2 := by
    have heq : |x k| / (2 * Q) = (|x k| / Q) / 2 := by ring
    rw [heq]
    linarith
  exact mul_le_mul_of_nonneg_right hhalf (l1Norm_nonneg s w)

/-- **Single-Outlier Quantization Collapse Theorem:**
Under max-norm symmetric quantization `Δ(x) = ‖x‖_∞ / Q`, a single outlier coordinate `k ∈ s`
exceeding `2 Q ⟨w, x⟩ / ‖w‖₁` causes an admissible quantization to strictly flip the decision
sign negative (`⟨w, q(x)⟩ < 0`) — even when `w k = 0`. -/
theorem single_outlier_flips_readout (s : Finset ι) (hs : s.Nonempty) (w x : ι → ℝ)
    {Q : ℝ} (hQ : 0 < Q) {k : ι} (hk : k ∈ s)
    (hw1 : 0 < l1Norm s w)
    (hout : 2 * Q * dotOn s w x / l1Norm s w < |x k|) :
    ∃ qx : ι → ℝ,
      UniformQuantError s (maxNormStep s hs Q x) x qx ∧ dotOn s w qx < 0 := by
  have hstep_nn : 0 ≤ maxNormStep s hs Q x := maxNormStep_nonneg s hs hQ x
  have hfloor := (outlier_amplifies_step_and_error s hs w x hQ hk).2
  have hlt1 : dotOn s w x < (|x k| / (2 * Q)) * l1Norm s w := by
    rw [div_lt_iff₀ hw1] at hout
    have h2Q : 0 < 2 * Q := by linarith
    have heq : (|x k| / (2 * Q)) * l1Norm s w = (|x k| * l1Norm s w) / (2 * Q) := by ring
    rw [heq, lt_div_iff₀ h2Q]
    linarith
  have hlt2 : dotOn s w x < (maxNormStep s hs Q x / 2) * l1Norm s w := lt_of_lt_of_le hlt1 hfloor
  exact ⟨advQuantized w (maxNormStep s hs Q x) x,
    advQuantized_flips_above_boundary s w x hstep_nn hlt2⟩

/-- SmoothQuant diagonal activation rescaling `(diag g)⁻¹ x`. -/
noncomputable def smoothAct (g x : ι → ℝ) : ι → ℝ :=
  fun j => (g j)⁻¹ * x j

/-- SmoothQuant diagonal weight rescaling `(diag g) w`. -/
def smoothWeight (g w : ι → ℝ) : ι → ℝ :=
  fun j => g j * w j

/-- **Exact SmoothQuant Diagonal-Gauge Invariance (Dot Product):**
rescaling `(w_j, x_j) ↦ (g_j w_j, g_j⁻¹ x_j)` with `g_j ≠ 0` preserves `⟨w, x⟩` identically. -/
theorem smoothQuant_dot_invariant (s : Finset ι) (g w x : ι → ℝ) (hg : ∀ j ∈ s, g j ≠ 0) :
    dotOn s (smoothWeight g w) (smoothAct g x) = dotOn s w x := by
  unfold dotOn smoothWeight smoothAct
  refine Finset.sum_congr rfl fun j hj => ?_
  have hne : g j ≠ 0 := hg j hj
  field_simp

/-- **Exact SmoothQuant Diagonal-Gauge Invariance (Matrix-Vector Form):**
`(W · diag(g)) ((diag g)⁻¹ x) = W x` for any matrix `W` and invertible diagonal scale `g`. -/
theorem smoothQuant_matrix_invariant {m n : ℕ} (W : Matrix (Fin m) (Fin n) ℝ)
    (g x : Fin n → ℝ) (hg : ∀ j, g j ≠ 0) :
    (Matrix.of fun i j => g j * W i j).mulVec (smoothAct g x) = W.mulVec x := by
  funext i
  simp only [Matrix.mulVec, dotProduct, Matrix.of_apply, smoothAct]
  refine Finset.sum_congr rfl fun j _ => ?_
  have hne : g j ≠ 0 := hg j
  field_simp

/-- **Per-Channel Rescaling Functional & Norm-Product Invariance:**
channelwise SmoothQuant scaling `(w_j, x_j) ↦ (g_j w_j, g_j⁻¹ x_j)` preserves both the exact
scalar product `w * x` and the norm product `‖w‖ * ‖x‖`. -/
theorem smoothQuant_matches_editGauge (g w x : ℝ) (hg : g ≠ 0) :
    (g * w) * (g⁻¹ * x) = w * x ∧ ‖g • w‖ * ‖g⁻¹ • x‖ = ‖w‖ * ‖x‖ := by
  have hg' : ‖g‖ ≠ 0 := norm_ne_zero_iff.mpr hg
  refine ⟨by field_simp, ?_⟩
  rw [norm_smul, norm_smul, norm_inv, mul_mul_mul_comm, mul_inv_cancel₀ hg', one_mul]

/-- Linear joint activation + weight quantization-error proxy `s⁻¹ * a + s * b`. -/
noncomputable def linearJointProxy (s a b : ℝ) : ℝ :=
  s⁻¹ * a + s * b

/-- Quadratic joint activation + weight quantization-error proxy `s⁻² * a² + s² * b²`. -/
noncomputable def quadJointProxy (s a b : ℝ) : ℝ :=
  s⁻¹ ^ 2 * a ^ 2 + s ^ 2 * b ^ 2

/-- **Exact AM-GM Excess Decomposition (Linear Proxy):**
for `s > 0, a > 0, b > 0`, `s⁻¹ a + s b = 2 √(a b) + (√(a / s) - √(s b))²`. -/
theorem linearJointProxy_eq_two_sqrt_add_sq {s a b : ℝ} (hs : 0 < s) (ha : 0 < a) (hb : 0 < b) :
    linearJointProxy s a b =
      2 * Real.sqrt (a * b) + (Real.sqrt (a / s) - Real.sqrt (s * b)) ^ 2 := by
  unfold linearJointProxy
  have h1 : (Real.sqrt (a / s)) ^ 2 = a / s := Real.sq_sqrt (div_nonneg ha.le hs.le)
  have h2 : (Real.sqrt (s * b)) ^ 2 = s * b := Real.sq_sqrt (mul_nonneg hs.le hb.le)
  have hprod : Real.sqrt (a / s) * Real.sqrt (s * b) = Real.sqrt (a * b) := by
    rw [← Real.sqrt_mul (div_nonneg ha.le hs.le)]
    congr 1
    field_simp
  have hdiv : a / s = s⁻¹ * a := by rw [div_eq_inv_mul]
  nlinarith [h1, h2, hprod, hdiv]

theorem linearJointProxy_ge_two_sqrt {s a b : ℝ} (hs : 0 < s) (ha : 0 < a) (hb : 0 < b) :
    2 * Real.sqrt (a * b) ≤ linearJointProxy s a b := by
  rw [linearJointProxy_eq_two_sqrt_add_sq hs ha hb]
  linarith [sq_nonneg (Real.sqrt (a / s) - Real.sqrt (s * b))]

/-- **Exact SmoothQuant Linear Proxy Optimality (`↔`):**
for `s > 0, a > 0, b > 0`, `s⁻¹ a + s b` attains its global minimum `2 √(a b)` **if and only if**
`s = √(a / b)` (the unique geometric-mean SmoothQuant scale). -/
theorem linearJointProxy_min_iff {s a b : ℝ} (hs : 0 < s) (ha : 0 < a) (hb : 0 < b) :
    linearJointProxy s a b = 2 * Real.sqrt (a * b) ↔ s = Real.sqrt (a / b) := by
  rw [linearJointProxy_eq_two_sqrt_add_sq hs ha hb]
  constructor
  · intro heq
    have hsq0 : (Real.sqrt (a / s) - Real.sqrt (s * b)) ^ 2 = 0 := by linarith
    have hsqrt_eq : Real.sqrt (a / s) = Real.sqrt (s * b) := sub_eq_zero.mp (sq_eq_zero_iff.mp hsq0)
    have harg_eq : a / s = s * b := by
      have hsq := congrArg (· ^ 2) hsqrt_eq
      rwa [Real.sq_sqrt (div_nonneg ha.le hs.le), Real.sq_sqrt (mul_nonneg hs.le hb.le)] at hsq
    have hs2 : s ^ 2 = a / b := by
      field_simp [hs.ne', hb.ne'] at harg_eq ⊢
      linarith
    rw [← hs2, Real.sqrt_sq hs.le]
  · intro hs_eq
    have hs2 : s ^ 2 = a / b := by
      rw [hs_eq, Real.sq_sqrt (div_nonneg ha.le hb.le)]
    have harg_eq : a / s = s * b := by
      field_simp [hs.ne', hb.ne'] at hs2 ⊢
      linarith
    rw [harg_eq, sub_self, zero_pow two_ne_zero, add_zero]

theorem linearJointProxy_strict_gt_of_ne {s a b : ℝ} (hs : 0 < s) (ha : 0 < a) (hb : 0 < b)
    (hne : s ≠ Real.sqrt (a / b)) :
    2 * Real.sqrt (a * b) < linearJointProxy s a b :=
  lt_of_le_of_ne (linearJointProxy_ge_two_sqrt hs ha hb)
    (fun h => hne ((linearJointProxy_min_iff hs ha hb).mp h.symm))

/-- **Identification with Coupled Gauge Edit Cost:**
the quadratic SmoothQuant proxy `s⁻² a² + s² b²` coincides identically with `gaugeEditCost s b a`. -/
theorem quadJointProxy_eq_gaugeEditCost (s a b : ℝ) :
    quadJointProxy s a b = gaugeEditCost s b a := by
  unfold quadJointProxy gaugeEditCost
  simp only [smul_eq_mul, Real.norm_eq_abs, mul_pow, sq_abs]
  ring

/-- **Exact Quadratic SmoothQuant Optimality (`↔`):**
the same unique geometric mean `s* = √(a / b)` minimizes the quadratic proxy `s⁻² a² + s² b²`
with exact global minimum `2 a b`. -/
theorem quadJointProxy_min_iff {s a b : ℝ} (hs : 0 < s) (ha : 0 < a) (hb : 0 < b) :
    quadJointProxy s a b = 2 * a * b ↔ s = Real.sqrt (a / b) := by
  have hexcess : quadJointProxy s a b = 2 * a * b + (s⁻¹ * a - s * b) ^ 2 := by
    unfold quadJointProxy
    have hmul : s⁻¹ * a * (s * b) = a * b := by field_simp
    nlinarith [hmul]
  rw [hexcess]
  constructor
  · intro heq
    have h0 : s⁻¹ * a - s * b = 0 := sq_eq_zero_iff.mp (by linarith)
    have hs2 : s ^ 2 = a / b := by
      field_simp [hs.ne', hb.ne'] at h0 ⊢
      linarith
    rw [← hs2, Real.sqrt_sq hs.le]
  · intro hs_eq
    have hs2 : s ^ 2 = a / b := by
      rw [hs_eq, Real.sq_sqrt (div_nonneg ha.le hb.le)]
    have h0 : s⁻¹ * a - s * b = 0 := by
      field_simp [hs.ne', hb.ne'] at hs2 ⊢
      linarith
    rw [h0, zero_pow two_ne_zero, add_zero]

/-- **Minimax Dynamic-Range Optimality of SmoothQuant (`↔`):**
`√(a b) ≤ max (s⁻¹ a) (s b)` for every `s > 0`, with equality **if and only if** `s = √(a / b)`. -/
theorem smoothQuant_minimax_le {s a b : ℝ} (hs : 0 < s) (ha : 0 < a) (hb : 0 < b) :
    Real.sqrt (a * b) ≤ max (s⁻¹ * a) (s * b) := by
  have hsum := linearJointProxy_ge_two_sqrt hs ha hb
  unfold linearJointProxy at hsum
  have h1 : s⁻¹ * a ≤ max (s⁻¹ * a) (s * b) := le_max_left _ _
  have h2 : s * b ≤ max (s⁻¹ * a) (s * b) := le_max_right _ _
  linarith

theorem smoothQuant_minimax_iff {s a b : ℝ} (hs : 0 < s) (ha : 0 < a) (hb : 0 < b) :
    max (s⁻¹ * a) (s * b) = Real.sqrt (a * b) ↔ s = Real.sqrt (a / b) := by
  constructor
  · intro hmax
    have h1 : s⁻¹ * a ≤ Real.sqrt (a * b) := hmax ▸ le_max_left _ _
    have h2 : s * b ≤ Real.sqrt (a * b) := hmax ▸ le_max_right _ _
    have hsum_le : linearJointProxy s a b ≤ 2 * Real.sqrt (a * b) := by
      unfold linearJointProxy; linarith
    have hsum_eq : linearJointProxy s a b = 2 * Real.sqrt (a * b) :=
      le_antisymm hsum_le (linearJointProxy_ge_two_sqrt hs ha hb)
    exact (linearJointProxy_min_iff hs ha hb).mp hsum_eq
  · intro hs_eq
    have hs2 : s ^ 2 = a / b := by rw [hs_eq, Real.sq_sqrt (div_nonneg ha.le hb.le)]
    have hprod : s * b = Real.sqrt (a * b) := by
      have hsq : (s * b) ^ 2 = a * b := by
        rw [mul_pow, hs2]; field_simp
      rw [← hsq, Real.sqrt_sq (mul_nonneg hs.le hb.le)]
    have hinv : s⁻¹ * a = s * b := by
      field_simp [hs.ne', hb.ne'] at hs2 ⊢
      linarith
    rw [hinv, max_self, hprod]

/-- **Multi-Channel SmoothQuant Global Optimality:**
summing over all channels `j ∈ s`, `∑ j ∈ s, (g j)⁻¹ a j + g j b j ≥ 2 ∑ j ∈ s, √(a j b j)`,
uniquely attained when `∀ j ∈ s, g j = √(a j / b j)`. -/
theorem smoothQuant_multichannel_min_iff (s : Finset ι) (g a b : ι → ℝ)
    (hg : ∀ j ∈ s, 0 < g j) (ha : ∀ j ∈ s, 0 < a j) (hb : ∀ j ∈ s, 0 < b j) :
    (∑ j ∈ s, linearJointProxy (g j) (a j) (b j)) = 2 * ∑ j ∈ s, Real.sqrt (a j * b j) ↔
      ∀ j ∈ s, g j = Real.sqrt (a j / b j) := by
  rw [Finset.mul_sum]
  have hge : ∀ j ∈ s, 2 * Real.sqrt (a j * b j) ≤ linearJointProxy (g j) (a j) (b j) :=
    fun j hj => linearJointProxy_ge_two_sqrt (hg j hj) (ha j hj) (hb j hj)
  constructor
  · intro heq j hj
    have hzero : ∑ i ∈ s, (linearJointProxy (g i) (a i) (b i) - 2 * Real.sqrt (a i * b i)) = 0 := by
      rw [Finset.sum_sub_distrib, heq, sub_self]
    have hterm := (Finset.sum_eq_zero_iff_of_nonneg fun i hi => sub_nonneg.mpr (hge i hi)).mp
      hzero j hj
    exact (linearJointProxy_min_iff (hg j hj) (ha j hj) (hb j hj)).mp (sub_eq_zero.mp hterm)
  · intro hall
    refine Finset.sum_congr rfl fun j hj => ?_
    exact (linearJointProxy_min_iff (hg j hj) (ha j hj) (hb j hj)).mpr (hall j hj)

/-- **Exact `√M` Outlier-Migration Factor:**
when activation dynamic range exceeds weight dynamic range by `a = M * b` (`M > 1`, `b > 0`),
SmoothQuant scaling `s* = √M` lowers the worst-case dynamic range from `M * b` to `√M * b`. -/
theorem smoothQuant_outlier_sqrt_reduction {M b : ℝ} (hM : 1 < M) (hb : 0 < b) :
    let a := M * b
    let s := Real.sqrt M
    max (s⁻¹ * a) (s * b) = Real.sqrt M * b ∧ Real.sqrt M * b < max a b := by
  intro a s
  have hM0 : 0 < M := by linarith
  have ha : 0 < a := mul_pos hM0 hb
  have hs_pos : 0 < s := Real.sqrt_pos.mpr hM0
  have hs_eq : s = Real.sqrt (a / b) := by
    dsimp only [s, a]
    rw [mul_div_cancel_right₀ M hb.ne']
  have hmax : max (s⁻¹ * a) (s * b) = Real.sqrt (a * b) :=
    (smoothQuant_minimax_iff hs_pos ha hb).mpr hs_eq
  have hsqrt : Real.sqrt (a * b) = Real.sqrt M * b := by
    dsimp only [a]
    have harg : M * b * b = M * b ^ 2 := by ring
    rw [harg, Real.sqrt_mul hM0.le, Real.sqrt_sq hb.le]
  have hlt : Real.sqrt M < M := by
    have hsq : (Real.sqrt M) ^ 2 < M ^ 2 := by
      rw [Real.sq_sqrt hM0.le]
      nlinarith
    nlinarith [Real.sqrt_nonneg M, sq_nonneg (M - Real.sqrt M)]
  refine ⟨by rw [hmax, hsqrt], ?_⟩
  have ha_gt : Real.sqrt M * b < a := mul_lt_mul_of_pos_right hlt hb
  exact lt_of_lt_of_le ha_gt (le_max_left a b)

end SmoothQuantGauge

section QuantizedTopKMoE

/-- **Cube-to-Sphere Embedding (`ℓ∞ → ℓ₂`):**
if every coordinate of `qx - x` in `EuclideanSpace ℝ (Fin d)` lies within `Δ / 2` (`Δ ≥ 0`),
then `‖qx - x‖ ≤ Δ * √d / 2`. -/
theorem euclidean_norm_le_sqrt_dim_mul_half_step {d : ℕ}
    (x qx : EuclideanSpace ℝ (Fin d)) {Δ : ℝ} (hΔ : 0 ≤ Δ)
    (herr : ∀ j : Fin d, |qx j - x j| ≤ Δ / 2) :
    ‖qx - x‖ ≤ Δ * Real.sqrt (d : ℝ) / 2 := by
  have hsq : ‖qx - x‖ ^ 2 ≤ (Δ * Real.sqrt (d : ℝ) / 2) ^ 2 := by
    rw [EuclideanSpace.norm_sq_eq]
    calc
      ∑ j : Fin d, ‖(qx - x) j‖ ^ 2
        ≤ ∑ _j : Fin d, (Δ / 2) ^ 2 := by
          refine Finset.sum_le_sum fun j _ => ?_
          have hcoord : ‖(qx - x) j‖ = |qx j - x j| := by
            simp [Real.norm_eq_abs]
          rw [hcoord]
          exact pow_le_pow_left₀ (abs_nonneg _) (herr j) 2
      _ = (d : ℝ) * (Δ / 2) ^ 2 := by simp
      _ = (Δ * Real.sqrt (d : ℝ) / 2) ^ 2 := by
          rw [div_pow, div_pow, mul_pow, Real.sq_sqrt (Nat.cast_nonneg d)]
          ring
  have hrhs_nn : 0 ≤ Δ * Real.sqrt (d : ℝ) / 2 := by positivity
  nlinarith [norm_nonneg (qx - x), sq_nonneg (Δ * Real.sqrt (d : ℝ) / 2 - ‖qx - x‖)]

/-- **Quantized Top-`k` MoE Routing Preservation (Euclidean Ball Form):**
For any finite expert set `ι`, router matrix `W : ι → EuclideanSpace ℝ (Fin d)`, active subset `S`
with `(wallPairs S).Nonempty`, and input `x ∈ TopKCone W S`, any uniform quantizer with
coordinatewise error `|qx j - x j| ≤ Δ / 2` and `Δ * √d / 2 < topKRadius W S hwall x`
guarantees `qx ∈ TopKCone W S` identically. -/
theorem quantized_topk_routing_preserved {ι : Type*} [Fintype ι] [DecidableEq ι] {d : ℕ}
    (W : ι → EuclideanSpace ℝ (Fin d)) (S : Finset ι) (hwall : (wallPairs S).Nonempty)
    (x qx : EuclideanSpace ℝ (Fin d)) {Δ : ℝ} (hΔ : 0 ≤ Δ)
    (hx : x ∈ TopKCone W S)
    (herr : ∀ j : Fin d, |qx j - x j| ≤ Δ / 2)
    (hrad : Δ * Real.sqrt (d : ℝ) / 2 < topKRadius W S hwall x) :
    qx ∈ TopKCone W S := by
  have hnorm : ‖qx - x‖ < topKRadius W S hwall x :=
    lt_of_le_of_lt (euclidean_norm_le_sqrt_dim_mul_half_step x qx hΔ herr) hrad
  have hmem := mem_topKCone_of_norm_lt_topKRadius hwall hx hnorm
  have hadd : x + (qx - x) = qx := add_sub_cancel x qx
  rwa [hadd] at hmem

/-- **Sharper Per-Wall `ℓ₁` Quantized Top-`k` Routing Preservation:**
even when `Δ * √d / 2 ≥ topKRadius`, zero routing flips still hold whenever every cross-boundary
wall normal `W i - W j` satisfies `(Δ / 2) * ‖W i - W j‖₁ < ⟨W i - W j, x⟩`. -/
theorem quantized_topk_routing_preserved_l1 {ι : Type*} {d : ℕ}
    (W : ι → EuclideanSpace ℝ (Fin d)) (S : Finset ι)
    (x qx : EuclideanSpace ℝ (Fin d)) (Δ : ℝ)
    (herr : ∀ j : Fin d, |qx j - x j| ≤ Δ / 2)
    (hwall_l1 : ∀ i ∈ S, ∀ j ∉ S,
      (Δ / 2) * l1Norm Finset.univ (fun k : Fin d => (W i - W j) k) <
        inner ℝ (W i - W j) x) :
    qx ∈ TopKCone W S := by
  intro i hi j hj
  have hdot_x : inner ℝ (W i - W j) x =
      dotOn Finset.univ (fun k : Fin d => (W i - W j) k) (fun k : Fin d => x k) := by
    rw [EuclideanSpace.inner_eq_star_dotProduct]
    simp only [star_trivial, dotProduct, dotOn]
    exact Finset.sum_congr rfl fun k _ => mul_comm _ _
  have hdot_qx : inner ℝ (W i - W j) qx =
      dotOn Finset.univ (fun k : Fin d => (W i - W j) k) (fun k : Fin d => qx k) := by
    rw [EuclideanSpace.inner_eq_star_dotProduct]
    simp only [star_trivial, dotProduct, dotOn]
    exact Finset.sum_congr rfl fun k _ => mul_comm _ _
  rw [hdot_qx]
  have hlt := hwall_l1 i hi j hj
  rw [hdot_x] at hlt
  exact quant_decision_preserved Finset.univ (fun k => (W i - W j) k)
    (fun k => x k) (fun k => qx k) Δ hlt (fun k _ => herr k)

/-- **Max-Norm Symmetric Quantized Top-`k` MoE Corollary:**
under symmetric max-norm quantization `Δ = (max_k |x_k|) / Q`, zero routing flips occur whenever
`((max_k |x_k|) / Q) * √d / 2 < topKRadius W S hwall x`. -/
theorem quantized_topk_routing_preserved_maxNorm {ι : Type*} [Fintype ι] [DecidableEq ι] {d : ℕ}
    (hd : 0 < d) (W : ι → EuclideanSpace ℝ (Fin d)) (S : Finset ι) (hwall : (wallPairs S).Nonempty)
    (x qx : EuclideanSpace ℝ (Fin d)) {Q : ℝ} (hQ : 0 < Q)
    (hx : x ∈ TopKCone W S)
    (hs : (Finset.univ : Finset (Fin d)).Nonempty :=
      ⟨⟨0, hd⟩, Finset.mem_univ _⟩)
    (herr : ∀ j : Fin d, |qx j - x j| ≤ maxNormStep Finset.univ hs Q (fun k => x k) / 2)
    (hrad : maxNormStep Finset.univ hs Q (fun k => x k) * Real.sqrt (d : ℝ) / 2 <
      topKRadius W S hwall x) :
    qx ∈ TopKCone W S :=
  quantized_topk_routing_preserved W S hwall x qx
    (maxNormStep_nonneg Finset.univ hs hQ (fun k => x k)) hx herr hrad

end QuantizedTopKMoE

/-! ## Section 3: Sharp `ℓ_∞` Quantized Top-`k` Routing, Orthogonal Commutant & SmoothQuant Minimax -/

section SharpQuantizedTopK

/-- Signed `ℓ_1`-normalized distance from `x` to the wall hyperplane `⟨W_{p.1} - W_{p.2}, ·⟩ = 0`
in `EuclideanSpace ℝ (Fin d)`. -/
noncomputable def wallDistL1 {ι : Type*} {d : ℕ}
    (W : ι → EuclideanSpace ℝ (Fin d)) (x : EuclideanSpace ℝ (Fin d)) (p : ι × ι) : ℝ :=
  inner ℝ (W p.1 - W p.2) x / l1Norm Finset.univ (fun k : Fin d => (W p.1 - W p.2) k)

/-- Exact `ℓ_∞` quantized Top-`k` margin radius
`r_1*(x, S) = min_{i ∈ S, j ∉ S} ⟨W_i - W_j, x⟩ / ‖W_i - W_j‖_1`. -/
noncomputable def topKRadiusL1 {ι : Type*} [Fintype ι] [DecidableEq ι] {d : ℕ}
    (W : ι → EuclideanSpace ℝ (Fin d)) (S : Finset ι) (hwall : (wallPairs S).Nonempty)
    (x : EuclideanSpace ℝ (Fin d)) : ℝ :=
  (wallPairs S).inf' hwall (wallDistL1 W x)

/-- Explicit adversarial `Δ`-quantization of `x` in `EuclideanSpace ℝ (Fin d)` opposing wall `p`. -/
noncomputable def advQuantizedVec {ι : Type*} {d : ℕ}
    (W : ι → EuclideanSpace ℝ (Fin d)) (p : ι × ι) (Δ : ℝ)
    (x : EuclideanSpace ℝ (Fin d)) : EuclideanSpace ℝ (Fin d) :=
  (EuclideanSpace.equiv (Fin d) ℝ).symm
    (advQuantized (fun k : Fin d => (W p.1 - W p.2) k) Δ (fun k : Fin d => x k))

private theorem inner_eq_dotOn {d : ℕ} (v x : EuclideanSpace ℝ (Fin d)) :
    inner ℝ v x = dotOn Finset.univ (fun k : Fin d => v k) (fun k : Fin d => x k) := by
  rw [EuclideanSpace.inner_eq_star_dotProduct]
  simp only [star_trivial, dotProduct, dotOn]
  exact Finset.sum_congr rfl fun _ _ => mul_comm _ _

/-- **Norm Comparison (Lower):** On `ℝ^d`, `‖v‖_2 ≤ ‖v‖_1`. -/
theorem l2_norm_le_l1Norm {d : ℕ} (v : EuclideanSpace ℝ (Fin d)) :
    ‖v‖ ≤ l1Norm Finset.univ (fun k : Fin d => v k) := by
  have h1_nn : 0 ≤ l1Norm Finset.univ (fun k : Fin d => v k) := l1Norm_nonneg _ _
  have hsq : ‖v‖ ^ 2 ≤ (l1Norm Finset.univ (fun k : Fin d => v k)) ^ 2 := by
    rw [EuclideanSpace.norm_sq_eq]
    calc
      ∑ k : Fin d, ‖v k‖ ^ 2
        = ∑ k : Fin d, |v k| * |v k| := by
            refine Finset.sum_congr rfl fun k _ => ?_
            simp [Real.norm_eq_abs, pow_two]
      _ ≤ ∑ k : Fin d, |v k| * l1Norm Finset.univ (fun j : Fin d => v j) := by
            refine Finset.sum_le_sum fun k _ => ?_
            exact mul_le_mul_of_nonneg_left
              (Finset.single_le_sum (f := fun j : Fin d => |v j|)
                (fun _ _ => abs_nonneg _) (Finset.mem_univ k))
              (abs_nonneg _)
      _ = (l1Norm Finset.univ (fun k : Fin d => v k)) ^ 2 := by
            rw [← Finset.sum_mul]
            simp [l1Norm, pow_two]
  nlinarith [norm_nonneg v, sq_nonneg (l1Norm Finset.univ (fun k : Fin d => v k) - ‖v‖)]

/-- **Norm Comparison (Upper / Cauchy–Schwarz):** On `ℝ^d`, `‖v‖_1 ≤ √d · ‖v‖_2`. -/
theorem l1Norm_le_sqrt_dim_mul_l2_norm {d : ℕ} (v : EuclideanSpace ℝ (Fin d)) :
    l1Norm Finset.univ (fun k : Fin d => v k) ≤ Real.sqrt (d : ℝ) * ‖v‖ := by
  have hrhs_nn : 0 ≤ Real.sqrt (d : ℝ) * ‖v‖ := by positivity
  have hsq : (l1Norm Finset.univ (fun k : Fin d => v k)) ^ 2 ≤ (Real.sqrt (d : ℝ) * ‖v‖) ^ 2 := by
    have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (Fin d))
      (fun _ => (1 : ℝ)) (fun k => |v k|)
    have hlhs : (∑ k : Fin d, (1 : ℝ) * |v k|) ^ 2 =
        (l1Norm Finset.univ (fun k : Fin d => v k)) ^ 2 := by
      simp [l1Norm]
    have hrhs : (∑ _k : Fin d, (1 : ℝ) ^ 2) * (∑ k : Fin d, |v k| ^ 2) =
        (Real.sqrt (d : ℝ) * ‖v‖) ^ 2 := by
      rw [mul_pow, Real.sq_sqrt (Nat.cast_nonneg d), EuclideanSpace.norm_sq_eq]
      simp [Real.norm_eq_abs]
    linarith [hcs, hlhs, hrhs]
  nlinarith [l1Norm_nonneg Finset.univ (fun k : Fin d => v k),
    sq_nonneg (Real.sqrt (d : ℝ) * ‖v‖ - l1Norm Finset.univ (fun k : Fin d => v k))]

/-- Exact `ℓ_1 = ℓ_2` attainment on any 1-sparse vector (gives full `√d` advantage for `topKRadiusL1`). -/
theorem l1Norm_eq_l2_norm_of_one_sparse {d : ℕ} (v : EuclideanSpace ℝ (Fin d)) (k₀ : Fin d)
    (hsparse : ∀ k : Fin d, k ≠ k₀ → v k = 0) :
    l1Norm Finset.univ (fun k : Fin d => v k) = ‖v‖ := by
  have hl1 : l1Norm Finset.univ (fun k : Fin d => v k) = |v k₀| := by
    unfold l1Norm
    rw [Finset.sum_eq_single k₀]
    · intro k _ hk; simp [hsparse k hk]
    · intro h; exact absurd (Finset.mem_univ k₀) h
  have hl2_sq : ‖v‖ ^ 2 = |v k₀| ^ 2 := by
    rw [EuclideanSpace.norm_sq_eq, Finset.sum_eq_single k₀]
    · simp [Real.norm_eq_abs]
    · intro k _ hk; simp [hsparse k hk]
    · intro h; exact absurd (Finset.mem_univ k₀) h
  have hl2 : ‖v‖ = |v k₀| := by
    nlinarith [norm_nonneg v, abs_nonneg (v k₀), sq_nonneg (‖v‖ - |v k₀|)]
  rw [hl1, hl2]

/-- Exact `ℓ_1 = √d · ℓ_2` attainment on any flat-magnitude vector `|v k| = c` (`0 ≤ c`). -/
theorem l1Norm_eq_sqrt_dim_mul_l2_norm_of_flat {d : ℕ} (v : EuclideanSpace ℝ (Fin d)) {c : ℝ}
    (hc : 0 ≤ c) (hflat : ∀ k : Fin d, |v k| = c) :
    l1Norm Finset.univ (fun k : Fin d => v k) = Real.sqrt (d : ℝ) * ‖v‖ := by
  have hl1 : l1Norm Finset.univ (fun k : Fin d => v k) = (d : ℝ) * c := by
    unfold l1Norm
    simp [hflat]
  have hl2_sq : ‖v‖ ^ 2 = (d : ℝ) * c ^ 2 := by
    rw [EuclideanSpace.norm_sq_eq]
    have hterm : ∀ k ∈ (Finset.univ : Finset (Fin d)), ‖v k‖ ^ 2 = c ^ 2 := fun k _ => by
      rw [Real.norm_eq_abs, hflat k]
    rw [Finset.sum_congr rfl hterm]
    simp
  have hl2 : ‖v‖ = Real.sqrt (d : ℝ) * c := by
    have hsq : ‖v‖ ^ 2 = (Real.sqrt (d : ℝ) * c) ^ 2 := by
      rw [hl2_sq, mul_pow, Real.sq_sqrt (Nat.cast_nonneg d)]
    have hrhs_nn : 0 ≤ Real.sqrt (d : ℝ) * c := by positivity
    nlinarith [norm_nonneg v, sq_nonneg (‖v‖ - Real.sqrt (d : ℝ) * c)]
  rw [hl1, hl2, ← mul_assoc, Real.mul_self_sqrt (Nat.cast_nonneg d)]

theorem wallNormal_l1Norm_pos_of_mem_topKCone {ι : Type*} {d : ℕ}
    {W : ι → EuclideanSpace ℝ (Fin d)} {S : Finset ι} {x : EuclideanSpace ℝ (Fin d)}
    (hx : x ∈ TopKCone W S) {i j : ι} (hi : i ∈ S) (hj : j ∉ S) :
    0 < l1Norm Finset.univ (fun k : Fin d => (W i - W j) k) :=
  lt_of_lt_of_le (wallNormal_norm_pos_of_mem_topKCone hx hi hj) (l2_norm_le_l1Norm (W i - W j))

theorem dim_pos_of_mem_topKCone {ι : Type*} [Fintype ι] [DecidableEq ι] {d : ℕ}
    {W : ι → EuclideanSpace ℝ (Fin d)} {S : Finset ι} (hwall : (wallPairs S).Nonempty)
    {x : EuclideanSpace ℝ (Fin d)} (hx : x ∈ TopKCone W S) :
    0 < d := by
  obtain ⟨p, hp⟩ := hwall
  have hp' := (mem_wallPairs_iff S p).mp hp
  have hpos := wallNormal_l1Norm_pos_of_mem_topKCone hx hp'.1 hp'.2
  by_contra hd
  have hd0 : d = 0 := Nat.eq_zero_of_not_pos hd
  subst hd0
  simp [l1Norm] at hpos

theorem wallDistL1_pos_of_mem_topKCone {ι : Type*} {d : ℕ}
    {W : ι → EuclideanSpace ℝ (Fin d)} {S : Finset ι} {x : EuclideanSpace ℝ (Fin d)}
    (hx : x ∈ TopKCone W S) {i j : ι} (hi : i ∈ S) (hj : j ∉ S) :
    0 < wallDistL1 W x (i, j) :=
  div_pos (hx i hi j hj) (wallNormal_l1Norm_pos_of_mem_topKCone hx hi hj)

/-- Every interior point `x ∈ TopKCone W S` has strictly positive `ℓ_∞` wall-distance radius. -/
theorem topKRadiusL1_pos {ι : Type*} [Fintype ι] [DecidableEq ι] {d : ℕ}
    {W : ι → EuclideanSpace ℝ (Fin d)} {S : Finset ι} (hwall : (wallPairs S).Nonempty)
    {x : EuclideanSpace ℝ (Fin d)} (hx : x ∈ TopKCone W S) :
    0 < topKRadiusL1 W S hwall x := by
  rw [topKRadiusL1, Finset.lt_inf'_iff]
  intro p hp
  rw [mem_wallPairs_iff] at hp
  exact wallDistL1_pos_of_mem_topKCone hx hp.1 hp.2

/-- Positive homogeneity of `topKRadiusL1` in the input `x`. -/
theorem topKRadiusL1_pos_smul {ι : Type*} [Fintype ι] [DecidableEq ι] {d : ℕ}
    (W : ι → EuclideanSpace ℝ (Fin d)) (S : Finset ι) (hwall : (wallPairs S).Nonempty)
    {α : ℝ} (hα : 0 < α) (x : EuclideanSpace ℝ (Fin d)) :
    topKRadiusL1 W S hwall (α • x) = α * topKRadiusL1 W S hwall x := by
  have hwd : ∀ p : ι × ι, wallDistL1 W (α • x) p = α * wallDistL1 W x p := fun p => by
    simp only [wallDistL1, real_inner_smul_right, mul_div_assoc]
  apply le_antisymm
  · obtain ⟨p, hp, hpeq⟩ := Finset.exists_mem_eq_inf' hwall (wallDistL1 W x)
    calc topKRadiusL1 W S hwall (α • x)
        ≤ wallDistL1 W (α • x) p := Finset.inf'_le _ hp
      _ = α * topKRadiusL1 W S hwall x := by rw [hwd p, ← hpeq]; rfl
  · simp only [topKRadiusL1]
    rw [Finset.le_inf'_iff]
    intro p hp
    rw [hwd p]
    exact mul_le_mul_of_nonneg_left (Finset.inf'_le (wallDistL1 W x) hp) hα.le

theorem advQuantizedVec_coord_err {ι : Type*} {d : ℕ}
    (W : ι → EuclideanSpace ℝ (Fin d)) (p : ι × ι) {Δ : ℝ} (hΔ : 0 ≤ Δ)
    (x : EuclideanSpace ℝ (Fin d)) (k : Fin d) :
    |advQuantizedVec W p Δ x k - x k| ≤ Δ / 2 := by
  have hadm := advQuantized_admissible Finset.univ
    (fun j : Fin d => (W p.1 - W p.2) j) (fun j : Fin d => x j) hΔ k (Finset.mem_univ k)
  simpa [advQuantizedVec] using hadm

theorem advQuantizedVec_inner_eq {ι : Type*} {d : ℕ}
    (W : ι → EuclideanSpace ℝ (Fin d)) (p : ι × ι) (Δ : ℝ)
    (x : EuclideanSpace ℝ (Fin d)) :
    inner ℝ (W p.1 - W p.2) (advQuantizedVec W p Δ x) =
      inner ℝ (W p.1 - W p.2) x - (Δ / 2) * l1Norm Finset.univ (fun k : Fin d => (W p.1 - W p.2) k) := by
  rw [inner_eq_dotOn, inner_eq_dotOn]
  have hcoord : (fun k : Fin d => advQuantizedVec W p Δ x k) =
      advQuantized (fun k : Fin d => (W p.1 - W p.2) k) Δ (fun k : Fin d => x k) := by
    funext k
    simp [advQuantizedVec]
  rw [hcoord, advQuantized_dot_eq]

/-- **Exact Boundary Attainment (`Δ / 2 = topKRadiusL1`):** on an attaining wall pair `p*`,
`advQuantizedVec` collapses the wall margin identically to `0`. -/
theorem advQuantizedVec_hits_wall_at_topKRadiusL1 {ι : Type*} [Fintype ι] [DecidableEq ι] {d : ℕ}
    {W : ι → EuclideanSpace ℝ (Fin d)} {S : Finset ι} (hwall : (wallPairs S).Nonempty)
    {x : EuclideanSpace ℝ (Fin d)} (hx : x ∈ TopKCone W S)
    {p : ι × ι} (hp : p ∈ wallPairs S)
    (hmin : wallDistL1 W x p = topKRadiusL1 W S hwall x) :
    inner ℝ (W p.1 - W p.2) (advQuantizedVec W p (2 * topKRadiusL1 W S hwall x) x) = 0 := by
  have hp' := (mem_wallPairs_iff S p).mp hp
  have hl1_pos := wallNormal_l1Norm_pos_of_mem_topKCone hx hp'.1 hp'.2
  rw [advQuantizedVec_inner_eq, ← hmin, wallDistL1]
  field_simp [hl1_pos.ne']
  ring

/-- **Cone Exit at or Above `topKRadiusL1`:** whenever `topKRadiusL1 ≤ Δ / 2`, the adversarial
quantization on an attaining wall exits `TopKCone W S`. -/
theorem advQuantizedVec_exits_topKCone_of_ge_topKRadiusL1 {ι : Type*} [Fintype ι] [DecidableEq ι]
    {d : ℕ} {W : ι → EuclideanSpace ℝ (Fin d)} {S : Finset ι} (hwall : (wallPairs S).Nonempty)
    {x : EuclideanSpace ℝ (Fin d)} (hx : x ∈ TopKCone W S)
    {p : ι × ι} (hp : p ∈ wallPairs S)
    (hmin : wallDistL1 W x p = topKRadiusL1 W S hwall x)
    {Δ : ℝ} (hge : topKRadiusL1 W S hwall x ≤ Δ / 2) :
    advQuantizedVec W p Δ x ∉ TopKCone W S := by
  intro hmem
  have hp' := (mem_wallPairs_iff S p).mp hp
  have hl1_pos := wallNormal_l1Norm_pos_of_mem_topKCone hx hp'.1 hp'.2
  have hpos := hmem p.1 hp'.1 p.2 hp'.2
  rw [advQuantizedVec_inner_eq] at hpos
  have hge' : wallDistL1 W x p ≤ Δ / 2 := hmin.symm ▸ hge
  rw [wallDistL1, div_le_iff₀ hl1_pos] at hge'
  linarith

/-- **Strict Routing Inversion Above `topKRadiusL1`:** whenever `topKRadiusL1 < Δ / 2`, the
adversarial quantization strictly flips the attaining wall margin negative. -/
theorem advQuantizedVec_strict_flip_of_gt_topKRadiusL1 {ι : Type*} [Fintype ι] [DecidableEq ι]
    {d : ℕ} {W : ι → EuclideanSpace ℝ (Fin d)} {S : Finset ι} (hwall : (wallPairs S).Nonempty)
    {x : EuclideanSpace ℝ (Fin d)} (hx : x ∈ TopKCone W S)
    {p : ι × ι} (hp : p ∈ wallPairs S)
    (hmin : wallDistL1 W x p = topKRadiusL1 W S hwall x)
    {Δ : ℝ} (hgt : topKRadiusL1 W S hwall x < Δ / 2) :
    inner ℝ (W p.1 - W p.2) (advQuantizedVec W p Δ x) < 0 := by
  have hp' := (mem_wallPairs_iff S p).mp hp
  have hl1_pos := wallNormal_l1Norm_pos_of_mem_topKCone hx hp'.1 hp'.2
  rw [advQuantizedVec_inner_eq]
  have hgt' : wallDistL1 W x p < Δ / 2 := hmin.symm ▸ hgt
  rw [wallDistL1, div_lt_iff₀ hl1_pos] at hgt'
  linarith

/-- **Sharp `ℓ_∞` Quantized Top-`k` Routing Characterization (`↔`):**
For any `x ∈ TopKCone W S` and step size `Δ ≥ 0`, every coordinatewise `Δ`-accurate quantization
`qx` (`∀ k, |qx k - x k| ≤ Δ / 2`) preserves strict Top-`k` routing (`qx ∈ TopKCone W S`)
**if and only if** `Δ / 2 < topKRadiusL1 W S hwall x`. -/
theorem sharp_quantized_topk_routing_iff {ι : Type*} [Fintype ι] [DecidableEq ι] {d : ℕ}
    (W : ι → EuclideanSpace ℝ (Fin d)) (S : Finset ι) (hwall : (wallPairs S).Nonempty)
    {x : EuclideanSpace ℝ (Fin d)} (hx : x ∈ TopKCone W S) {Δ : ℝ} (hΔ : 0 ≤ Δ) :
    (∀ qx : EuclideanSpace ℝ (Fin d), (∀ k : Fin d, |qx k - x k| ≤ Δ / 2) → qx ∈ TopKCone W S) ↔
      Δ / 2 < topKRadiusL1 W S hwall x := by
  constructor
  · intro hall
    rw [topKRadiusL1, Finset.lt_inf'_iff]
    intro p hp
    have hp' := (mem_wallPairs_iff S p).mp hp
    have hl1_pos := wallNormal_l1Norm_pos_of_mem_topKCone hx hp'.1 hp'.2
    have hmem := hall (advQuantizedVec W p Δ x) (advQuantizedVec_coord_err W p hΔ x)
    have hpos := hmem p.1 hp'.1 p.2 hp'.2
    rw [advQuantizedVec_inner_eq] at hpos
    rw [wallDistL1, lt_div_iff₀ hl1_pos]
    linarith
  · intro hlt qx herr
    refine quantized_topk_routing_preserved_l1 W S x qx Δ herr ?_
    intro i hi j hj
    have hp : (i, j) ∈ wallPairs S := (mem_wallPairs_iff S (i, j)).mpr ⟨hi, hj⟩
    have hl1_pos := wallNormal_l1Norm_pos_of_mem_topKCone hx hi hj
    have hwall_lt : Δ / 2 < wallDistL1 W x (i, j) :=
      lt_of_lt_of_le hlt (Finset.inf'_le (wallDistL1 W x) hp)
    exact (lt_div_iff₀ hl1_pos).mp hwall_lt

/-- Per-wall lower comparison: `wallDist / √d ≤ wallDistL1`. -/
theorem wallDistL1_ge_wallDist_div_sqrt {ι : Type*} {d : ℕ}
    {W : ι → EuclideanSpace ℝ (Fin d)} {S : Finset ι} {x : EuclideanSpace ℝ (Fin d)}
    (hx : x ∈ TopKCone W S) {p : ι × ι} (hp1 : p.1 ∈ S) (hp2 : p.2 ∉ S) :
    wallDist W x p / Real.sqrt (d : ℝ) ≤ wallDistL1 W x p := by
  have hm : 0 < inner ℝ (W p.1 - W p.2) x := hx p.1 hp1 p.2 hp2
  have hl2 : 0 < ‖W p.1 - W p.2‖ := wallNormal_norm_pos_of_mem_topKCone hx hp1 hp2
  have hl1 : 0 < l1Norm Finset.univ (fun k : Fin d => (W p.1 - W p.2) k) :=
    wallNormal_l1Norm_pos_of_mem_topKCone hx hp1 hp2
  have hle := l1Norm_le_sqrt_dim_mul_l2_norm (W p.1 - W p.2)
  have hsqrt_pos : 0 < Real.sqrt (d : ℝ) := by
    have hprod : 0 < Real.sqrt (d : ℝ) * ‖W p.1 - W p.2‖ := lt_of_lt_of_le hl1 hle
    exact pos_of_mul_pos_left hprod hl2.le
  unfold wallDist wallDistL1
  rw [div_div, mul_comm ‖W p.1 - W p.2‖ (Real.sqrt (d : ℝ))]
  exact div_le_div_of_nonneg_left hm.le hl1 hle

/-- Per-wall upper comparison: `wallDistL1 ≤ wallDist`. -/
theorem wallDistL1_le_wallDist {ι : Type*} {d : ℕ}
    {W : ι → EuclideanSpace ℝ (Fin d)} {S : Finset ι} {x : EuclideanSpace ℝ (Fin d)}
    (hx : x ∈ TopKCone W S) {p : ι × ι} (hp1 : p.1 ∈ S) (hp2 : p.2 ∉ S) :
    wallDistL1 W x p ≤ wallDist W x p := by
  have hm : 0 < inner ℝ (W p.1 - W p.2) x := hx p.1 hp1 p.2 hp2
  have hl2 : 0 < ‖W p.1 - W p.2‖ := wallNormal_norm_pos_of_mem_topKCone hx hp1 hp2
  unfold wallDist wallDistL1
  exact div_le_div_of_nonneg_left hm.le hl2 (l2_norm_le_l1Norm (W p.1 - W p.2))

/-- **Euclidean–`ℓ₁` Radius Sandwich (Lower):**
`topKRadius W S hwall x / √d ≤ topKRadiusL1 W S hwall x`. -/
theorem topKRadiusL1_sandwich_lower {ι : Type*} [Fintype ι] [DecidableEq ι] {d : ℕ}
    (W : ι → EuclideanSpace ℝ (Fin d)) (S : Finset ι) (hwall : (wallPairs S).Nonempty)
    {x : EuclideanSpace ℝ (Fin d)} (hx : x ∈ TopKCone W S) :
    topKRadius W S hwall x / Real.sqrt (d : ℝ) ≤ topKRadiusL1 W S hwall x := by
  have hd_pos : 0 < d := dim_pos_of_mem_topKCone hwall hx
  have hsqrt_pos : 0 < Real.sqrt (d : ℝ) := Real.sqrt_pos.mpr (Nat.cast_pos.mpr hd_pos)
  rw [topKRadiusL1, Finset.le_inf'_iff]
  intro p hp
  have hp' := (mem_wallPairs_iff S p).mp hp
  calc
    topKRadius W S hwall x / Real.sqrt (d : ℝ)
      ≤ wallDist W x p / Real.sqrt (d : ℝ) :=
        div_le_div_of_nonneg_right (Finset.inf'_le (wallDist W x) hp) hsqrt_pos.le
    _ ≤ wallDistL1 W x p := wallDistL1_ge_wallDist_div_sqrt hx hp'.1 hp'.2

/-- **Euclidean–`ℓ₁` Radius Sandwich (Upper):**
`topKRadiusL1 W S hwall x ≤ topKRadius W S hwall x`. -/
theorem topKRadiusL1_sandwich_upper {ι : Type*} [Fintype ι] [DecidableEq ι] {d : ℕ}
    (W : ι → EuclideanSpace ℝ (Fin d)) (S : Finset ι) (hwall : (wallPairs S).Nonempty)
    {x : EuclideanSpace ℝ (Fin d)} (hx : x ∈ TopKCone W S) :
    topKRadiusL1 W S hwall x ≤ topKRadius W S hwall x := by
  rw [topKRadius, Finset.le_inf'_iff]
  intro p hp
  have hp' := (mem_wallPairs_iff S p).mp hp
  calc
    topKRadiusL1 W S hwall x
      ≤ wallDistL1 W x p := Finset.inf'_le (wallDistL1 W x) hp
    _ ≤ wallDist W x p := wallDistL1_le_wallDist hx hp'.1 hp'.2

end SharpQuantizedTopK

section OrthogonalRouterCommutant

/-- Orthogonal coordinate-swap permutation matrix for `Equiv.swap i j` on `Fin d`. -/
def swapMatrix {d : ℕ} (i j : Fin d) : Matrix (Fin d) (Fin d) ℝ :=
  Matrix.of fun r c => if Equiv.swap i j c = r then (1 : ℝ) else 0

theorem swapMatrix_transpose {d : ℕ} (i j : Fin d) :
    (swapMatrix i j)ᵀ = swapMatrix i j := by
  ext r c
  simp only [Matrix.transpose_apply, swapMatrix, Matrix.of_apply]
  have hiff : Equiv.swap i j r = c ↔ Equiv.swap i j c = r := by
    constructor <;> intro h <;> rw [← h, Equiv.swap_apply_self]
  by_cases h : Equiv.swap i j r = c
  · rw [if_pos h, if_pos (hiff.mp h)]
  · rw [if_neg h, if_neg (fun h' => h (hiff.mpr h'))]

theorem swapMatrix_orthogonal {d : ℕ} (i j : Fin d) :
    (swapMatrix i j)ᵀ * swapMatrix i j = 1 := by
  rw [swapMatrix_transpose]
  ext r c
  simp only [Matrix.mul_apply, swapMatrix, Matrix.of_apply]
  rw [Finset.sum_eq_single (Equiv.swap i j c)]
  · by_cases hrc : r = c
    · subst hrc; simp
    · simp [hrc, Ne.symm hrc]
  · intro k _ hk
    simp [Ne.symm hk]
  · intro h; exact absurd (Finset.mem_univ _) h

theorem swapMatrix_apply_eq_one {d : ℕ} (i j : Fin d) :
    swapMatrix i j i j = 1 := by
  simp [swapMatrix]

/-- `Matrix.mulVec` form of diagonal-gain commutation characterization. -/
theorem diag_gain_commutes_matrix_iff {d : ℕ} (Q : Matrix (Fin d) (Fin d) ℝ) (g : Fin d → ℝ) :
    (∀ x : Fin d → ℝ, ∀ i : Fin d, g i * (Q.mulVec x i) = Q.mulVec (fun j => g j * x j) i) ↔
      ∀ i j : Fin d, g i = g j ∨ Q i j = 0 := by
  simpa [Matrix.mulVec, dotProduct] using gain_commutes_iff (fun i j => Q i j) g

/-- **Exact Orthogonal Router-Gauge Commutant Closure (`O(d)`):**
a diagonal gain `diag(g)` commutes with every orthogonal matrix `Q` (`Qᵀ * Q = 1`)
**if and only if** `g` is scalar (`∀ i j, g i = g j`). -/
theorem diag_gain_commutes_orthogonal_router_iff {d : ℕ} (g : Fin d → ℝ) :
    (∀ Q : Matrix (Fin d) (Fin d) ℝ, Qᵀ * Q = 1 →
      ∀ x : Fin d → ℝ, ∀ i : Fin d, g i * (Q.mulVec x i) = Q.mulVec (fun j => g j * x j) i) ↔
    ∀ i j : Fin d, g i = g j := by
  constructor
  · intro hall i j
    have hcomm := (diag_gain_commutes_matrix_iff (swapMatrix i j) g).mp
      (hall (swapMatrix i j) (swapMatrix_orthogonal i j)) i j
    rcases hcomm with hEq | hzero
    · exact hEq
    · rw [swapMatrix_apply_eq_one] at hzero
      norm_num at hzero
  · intro hscalar Q _ x i
    exact (diag_gain_commutes_matrix_iff Q g).mpr (fun r c => Or.inl (hscalar r c)) x i

private theorem mul_pi_single_one {d : ℕ} (g : Fin d → ℝ) (j : Fin d) :
    (fun k : Fin d => g k * (Pi.single j (1 : ℝ) : Fin d → ℝ) k) =
      (Pi.single j (g j) : Fin d → ℝ) := by
  funext k
  by_cases hk : k = j
  · subst hk; simp
  · simp [Pi.single_eq_of_ne hk]

/-- **Matrix-Conjugation Form (`Qᵀ diag(g) Q = diag(g)` over `O(d)`):**
a diagonal SmoothQuant/RMSNorm gain matrix `Matrix.diagonal g` is invariant under orthogonal
conjugation `Qᵀ * diag(g) * Q = diag(g)` for all `Q ∈ O(d)` **if and only if** `g` is scalar. -/
theorem diag_gain_conj_orthogonal_iff {d : ℕ} (g : Fin d → ℝ) :
    (∀ Q : Matrix (Fin d) (Fin d) ℝ, Qᵀ * Q = 1 →
      Qᵀ * Matrix.diagonal g * Q = Matrix.diagonal g) ↔
    ∀ i j : Fin d, g i = g j := by
  rw [← diag_gain_commutes_orthogonal_router_iff g]
  constructor
  · intro hconj Q hQ x i
    have hmul : Matrix.diagonal g * Q = Q * Matrix.diagonal g := by
      have hQ' : Q * Qᵀ = 1 := mul_eq_one_comm.mp hQ
      calc
        Matrix.diagonal g * Q = (Q * Qᵀ) * (Matrix.diagonal g * Q) := by
            rw [hQ', Matrix.one_mul]
        _ = Q * (Qᵀ * Matrix.diagonal g * Q) := by
            simp only [Matrix.mul_assoc]
        _ = Q * Matrix.diagonal g := by rw [hconj Q hQ]
    have hvec := congrFun (congrArg (fun M => M.mulVec x) hmul) i
    have hdiag : Matrix.diagonal g *ᵥ x = fun j => g j * x j := by
      ext j; simp [Matrix.mulVec_diagonal]
    rw [← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec, Matrix.mulVec_diagonal, hdiag] at hvec
    exact hvec
  · intro hcomm Q hQ
    have hmul : Matrix.diagonal g * Q = Q * Matrix.diagonal g := by
      ext i j
      have hx := hcomm Q hQ (Pi.single j (1 : ℝ)) i
      rw [mul_pi_single_one g j] at hx
      simpa [Matrix.mulVec_single, Matrix.col_apply, Matrix.diagonal_mul, Matrix.mul_diagonal,
        mul_comm] using hx
    calc
      Qᵀ * Matrix.diagonal g * Q = Qᵀ * (Matrix.diagonal g * Q) := by rw [Matrix.mul_assoc]
      _ = Qᵀ * (Q * Matrix.diagonal g) := by rw [hmul]
      _ = (Qᵀ * Q) * Matrix.diagonal g := by rw [← Matrix.mul_assoc]
      _ = Matrix.diagonal g := by rw [hQ, Matrix.one_mul]

/-- **Explicit `O(d)` Non-Commutativity Defect Witness:**
for any two coordinates `i, j` with `g i ≠ g j`, the orthogonal coordinate swap `swapMatrix i j`
yields exact nonzero commutator defect `g i - g j` on `Pi.single j 1`. -/
theorem diag_gain_nonscalar_swap_defect {d : ℕ} (g : Fin d → ℝ) (i j : Fin d) :
    g i * ((swapMatrix i j).mulVec (Pi.single j (1 : ℝ)) i) -
      (swapMatrix i j).mulVec (fun k => g k * (Pi.single j (1 : ℝ) : Fin d → ℝ) k) i = g i - g j := by
  have h1 : (swapMatrix i j).mulVec (Pi.single j (1 : ℝ)) i = 1 := by
    simp [Matrix.mulVec_single, Matrix.col_apply, swapMatrix_apply_eq_one]
  have h3 : (swapMatrix i j).mulVec (Pi.single j (g j)) i = g j := by
    simp [Matrix.mulVec_single, Matrix.col_apply, swapMatrix_apply_eq_one]
  rw [h1, mul_pi_single_one g j, h3, mul_one]

end OrthogonalRouterCommutant

section SmoothQuantControlFlipMinimax

/-- **Exact Nonnegative Excess Decomposition:**
For any positive SmoothQuant gauge `g > 0` on `s`, the excess of the worst-case max-norm
quantization readout error `(Δ(g⁻¹ x) / 2) * ‖g w‖_1` above `(1 / (2 Q)) * grossMass(w ⊙ x)`
is identically `(1 / (2 Q)) * ∑_{k ∈ s} (sup_j |g_j⁻¹ x_j| - |g_k⁻¹ x_k|) * (g_k |w_k|)`. -/
theorem smoothQuant_maxNorm_excess_eq {ι : Type*} (s : Finset ι) (hs : s.Nonempty)
    (w x g : ι → ℝ) (Q : ℝ) (hg : ∀ k ∈ s, 0 < g k) :
    (maxNormStep s hs Q (smoothAct g x) / 2) * l1Norm s (smoothWeight g w) -
        (1 / (2 * Q)) * grossMass s (fun k => w k * x k) =
      (1 / (2 * Q)) * ∑ k ∈ s,
        (s.sup' hs (fun j => |smoothAct g x j|) - |smoothAct g x k|) * (g k * |w k|) := by
  set M_act : ℝ := s.sup' hs (fun j => |smoothAct g x j|)
  have hl1 : l1Norm s (smoothWeight g w) = ∑ k ∈ s, g k * |w k| := by
    unfold l1Norm smoothWeight
    refine Finset.sum_congr rfl fun k hk => ?_
    rw [abs_mul, abs_of_pos (hg k hk)]
  have hgross : grossMass s (fun k => w k * x k) =
      ∑ k ∈ s, |smoothAct g x k| * (g k * |w k|) := by
    unfold grossMass smoothAct
    refine Finset.sum_congr rfl fun k hk => ?_
    have hgk : 0 < g k := hg k hk
    rw [abs_mul, abs_mul, abs_inv, abs_of_pos hgk]
    field_simp [hgk.ne']
  have hstep : maxNormStep s hs Q (smoothAct g x) / 2 = (1 / (2 * Q)) * M_act := by
    unfold maxNormStep
    ring
  rw [hstep, hl1, hgross, mul_assoc, ← mul_sub, Finset.mul_sum, ← Finset.sum_sub_distrib]
  congr 1
  refine Finset.sum_congr rfl fun k _ => ?_
  ring

/-- **SmoothQuant Minimax Lower Bound:**
For every positive diagonal SmoothQuant gauge `g > 0` and quantization bin scale `Q > 0`,
the worst-case symmetric max-norm quantization readout error is universally bounded below by
`(1 / (2 Q)) * grossMass s (fun k => w k * x k)`. -/
theorem smoothQuant_maxNorm_minimax_grossMass_le {ι : Type*} (s : Finset ι) (hs : s.Nonempty)
    (w x g : ι → ℝ) {Q : ℝ} (hQ : 0 < Q) (hg : ∀ k ∈ s, 0 < g k) :
    (1 / (2 * Q)) * grossMass s (fun k => w k * x k) ≤
      (maxNormStep s hs Q (smoothAct g x) / 2) * l1Norm s (smoothWeight g w) := by
  have hdiff := smoothQuant_maxNorm_excess_eq s hs w x g Q hg
  have hsum_nn : 0 ≤ ∑ k ∈ s,
      (s.sup' hs (fun j => |smoothAct g x j|) - |smoothAct g x k|) * (g k * |w k|) := by
    refine Finset.sum_nonneg fun k hk => ?_
    have hle : |smoothAct g x k| ≤ s.sup' hs (fun j => |smoothAct g x j|) :=
      Finset.le_sup' (fun j => |smoothAct g x j|) hk
    have hgw : 0 ≤ g k * |w k| := mul_nonneg (hg k hk).le (abs_nonneg _)
    exact mul_nonneg (sub_nonneg.mpr hle) hgw
  have hcoef : 0 ≤ 1 / (2 * Q) := by positivity
  linarith [mul_nonneg hcoef hsum_nn]

/-- **Exact SmoothQuant Minimax Equality Characterization (`↔`):**
A positive SmoothQuant diagonal gauge `g > 0` attains the exact gross-mass floor
`(1 / (2 Q)) * grossMass s (w ⊙ x)` **if and only if** every active coordinate (`w k ≠ 0`)
equalizes the smoothed activation magnitude `|smoothAct g x k| = sup_{j ∈ s} |smoothAct g x j|`. -/
theorem smoothQuant_maxNorm_minimax_grossMass_eq_iff {ι : Type*} (s : Finset ι) (hs : s.Nonempty)
    (w x g : ι → ℝ) {Q : ℝ} (hQ : 0 < Q) (hg : ∀ k ∈ s, 0 < g k) :
    (maxNormStep s hs Q (smoothAct g x) / 2) * l1Norm s (smoothWeight g w) =
        (1 / (2 * Q)) * grossMass s (fun k => w k * x k) ↔
      ∀ k ∈ s, w k = 0 ∨ |smoothAct g x k| = s.sup' hs (fun j => |smoothAct g x j|) := by
  have hdiff := smoothQuant_maxNorm_excess_eq s hs w x g Q hg
  have hcoef_pos : 0 < 1 / (2 * Q) := by positivity
  have hterm_nn : ∀ k ∈ s,
      0 ≤ (s.sup' hs (fun j => |smoothAct g x j|) - |smoothAct g x k|) * (g k * |w k|) := by
    intro k hk
    exact mul_nonneg (sub_nonneg.mpr (Finset.le_sup' (fun j => |smoothAct g x j|) hk))
      (mul_nonneg (hg k hk).le (abs_nonneg _))
  rw [← sub_eq_zero, hdiff, mul_eq_zero, or_iff_right hcoef_pos.ne',
    Finset.sum_eq_zero_iff_of_nonneg hterm_nn]
  constructor
  · intro hall k hk
    rcases mul_eq_zero.mp (hall k hk) with hsup | hgw
    · exact Or.inr (sub_eq_zero.mp hsup).symm
    · rcases mul_eq_zero.mp hgw with hg0 | hw0
      · exact absurd hg0 (hg k hk).ne'
      · exact Or.inl (abs_eq_zero.mp hw0)
  · intro hall k hk
    rcases hall k hk with hw0 | heq
    · simp [hw0]
    · simp [heq]

/-- **Concrete Attainment on Nonzero Activations:**
Whenever `∀ k ∈ s, x k ≠ 0`, the activation-equalizing gauge `g k = |x k|` achieves the exact
minimax floor `(1 / (2 Q)) * grossMass s (w ⊙ x)`. -/
theorem smoothQuant_absAct_gauge_attains_minimax {ι : Type*} (s : Finset ι) (hs : s.Nonempty)
    (w x : ι → ℝ) {Q : ℝ} (hQ : 0 < Q) (hx : ∀ k ∈ s, x k ≠ 0) :
    (maxNormStep s hs Q (smoothAct (fun k => |x k|) x) / 2) *
        l1Norm s (smoothWeight (fun k => |x k|) w) =
      (1 / (2 * Q)) * grossMass s (fun k => w k * x k) := by
  have hg : ∀ k ∈ s, 0 < |x k| := fun k hk => abs_pos.mpr (hx k hk)
  rw [smoothQuant_maxNorm_minimax_grossMass_eq_iff s hs w x (fun k => |x k|) hQ hg]
  have hone : ∀ k ∈ s, |smoothAct (fun j => |x j|) x k| = 1 := fun k hk => by
    unfold smoothAct
    rw [abs_mul, abs_inv, abs_abs, inv_mul_cancel₀ (hg k hk).ne']
  have hsup : s.sup' hs (fun j => |smoothAct (fun i => |x i|) x j|) = 1 := by
    apply le_antisymm
    · exact (Finset.sup'_le_iff hs _).mpr fun j hj => (hone j hj).le
    · rcases hs with ⟨k₀, hk₀⟩
      rw [← hone k₀ hk₀]
      exact Finset.le_sup' (fun j => |smoothAct (fun i => |x i|) x j|) hk₀
  intro k hk
  exact Or.inr (by rw [hone k hk, hsup])

/-- **Necessary `flipRadius` Condition for SmoothQuant No-Flip:**
If a positive SmoothQuant gauge `g > 0` keeps the worst-case max-norm quantization readout error
strictly below a positive margin `0 < dotOn s w x`, then necessarily
`1 / (2 Q) < flipRadius s (fun k => w k * x k)`. -/
theorem smoothQuant_minimax_noFlip_requires_lt_flipRadius {ι : Type*} (s : Finset ι)
    (hs : s.Nonempty) (w x g : ι → ℝ) {Q : ℝ} (hQ : 0 < Q) (hg : ∀ k ∈ s, 0 < g k)
    (hM : 0 < dotOn s w x)
    (hnoflip : (maxNormStep s hs Q (smoothAct g x) / 2) * l1Norm s (smoothWeight g w) <
      dotOn s w x) :
    1 / (2 * Q) < flipRadius s (fun k => w k * x k) := by
  have hM_fan : 0 < fanMargin s (fun k => w k * x k) := hM
  have hG_pos : 0 < grossMass s (fun k => w k * x k) := grossMass_pos_of_margin_pos hM_fan
  have hle := smoothQuant_maxNorm_minimax_grossMass_le s hs w x g hQ hg
  have hlt : (1 / (2 * Q)) * grossMass s (fun k => w k * x k) <
      fanMargin s (fun k => w k * x k) := lt_of_le_of_lt hle hnoflip
  rw [flipRadius_eq_margin_div_grossMass, lt_div_iff₀ hG_pos]
  exact hlt

/-- **Exact SmoothQuant Threshold Theorem (`↔`, `flipRadius` form):**
For any positive linear readout `0 < dotOn s w x` and symmetric max-norm quantizer with `Q > 0`,
there exists a positive SmoothQuant diagonal gauge `g > 0` under which every admissible max-norm
quantization preserves the positive sign of the readout **if and only if**
`1 / (2 Q) < flipRadius s (fun k => w k * x k)`. -/
theorem smoothQuant_exists_gauge_noFlip_iff_lt_flipRadius {ι : Type*} (s : Finset ι)
    (hs : s.Nonempty) (w x : ι → ℝ) {Q : ℝ} (hQ : 0 < Q) (hM : 0 < dotOn s w x) :
    (∃ g : ι → ℝ, (∀ k ∈ s, 0 < g k) ∧
      ∀ qx : ι → ℝ,
        UniformQuantError s (maxNormStep s hs Q (smoothAct g x)) (smoothAct g x) qx →
          0 < dotOn s (smoothWeight g w) qx) ↔
      1 / (2 * Q) < flipRadius s (fun k => w k * x k) := by
  classical
  have hM_fan : 0 < fanMargin s (fun k => w k * x k) := hM
  have hG_pos : 0 < grossMass s (fun k => w k * x k) := grossMass_pos_of_margin_pos hM_fan
  constructor
  · rintro ⟨g, hg, hall⟩
    have hstep_nn : 0 ≤ maxNormStep s hs Q (smoothAct g x) :=
      maxNormStep_nonneg s hs hQ (smoothAct g x)
    have hlt := (sharp_uniform_quant_no_flip_iff s (smoothWeight g w) (smoothAct g x) hstep_nn).mp hall
    rw [smoothQuant_dot_invariant s g w x (fun k hk => (hg k hk).ne')] at hlt
    exact smoothQuant_minimax_noFlip_requires_lt_flipRadius s hs w x g hQ hg hM hlt
  · intro hlt_rad
    rw [flipRadius_eq_margin_div_grossMass, lt_div_iff₀ hG_pos] at hlt_rad
    have h2Q : 0 < 2 * Q := by linarith
    have hslack : 0 < 2 * Q * dotOn s w x - grossMass s (fun k => w k * x k) := by
      have hmul : grossMass s (fun k => w k * x k) < 2 * Q * dotOn s w x := by
        have h1 : (1 / (2 * Q)) * grossMass s (fun k => w k * x k) =
            grossMass s (fun k => w k * x k) / (2 * Q) := by ring
        rw [h1, div_lt_iff₀ h2Q] at hlt_rad
        change grossMass s (fun k => w k * x k) < dotOn s w x * (2 * Q) at hlt_rad
        linarith
      linarith
    have hex_nz : ∃ k₀ ∈ s, x k₀ ≠ 0 := by
      by_contra hno
      push Not at hno
      have hzero : dotOn s w x = 0 := by
        unfold dotOn
        exact Finset.sum_eq_zero fun k hk => by simp [hno k hk]
      linarith
    obtain ⟨k₀, hk₀, hxk₀⟩ := hex_nz
    set ε : ℝ := 2 * Q * dotOn s w x - grossMass s (fun k => w k * x k)
    set W0 : ℝ := ∑ k ∈ s, if x k = 0 then |w k| else 0
    have hW0_nn : 0 ≤ W0 := Finset.sum_nonneg fun k _ => by split_ifs <;> positivity
    set α : ℝ := ε / (2 * (W0 + 1))
    have hα_pos : 0 < α := by
      dsimp only [α]
      positivity
    let g : ι → ℝ := fun k => if x k = 0 then α else |x k|
    have hg : ∀ k ∈ s, 0 < g k := fun k _ => by
      dsimp only [g]
      split_ifs with hxk
      · exact hα_pos
      · exact abs_pos.mpr hxk
    have hact_le : ∀ k ∈ s, |smoothAct g x k| ≤ 1 := fun k _ => by
      dsimp only [smoothAct, g]
      split_ifs with hxk
      · simp [hxk]
      · have hpos : 0 < |x k| := abs_pos.mpr hxk
        rw [abs_mul, abs_inv, abs_abs, inv_mul_cancel₀ hpos.ne']
    have hact_k0 : |smoothAct g x k₀| = 1 := by
      dsimp only [smoothAct, g]
      rw [if_neg hxk₀, abs_mul, abs_inv, abs_abs, inv_mul_cancel₀ (abs_pos.mpr hxk₀).ne']
    have hsup : s.sup' hs (fun j => |smoothAct g x j|) = 1 := by
      apply le_antisymm
      · exact (Finset.sup'_le_iff hs _).mpr hact_le
      · rw [← hact_k0]
        exact Finset.le_sup' (fun j => |smoothAct g x j|) hk₀
    have hstep_eq : maxNormStep s hs Q (smoothAct g x) / 2 = 1 / (2 * Q) := by
      unfold maxNormStep
      rw [hsup]
      ring
    have hl1_eq : l1Norm s (smoothWeight g w) = grossMass s (fun k => w k * x k) + α * W0 := by
      unfold l1Norm smoothWeight grossMass
      have hterm : ∀ k ∈ s, |g k * w k| = |w k * x k| + α * (if x k = 0 then |w k| else 0) := by
        intro k _
        dsimp only [g]
        split_ifs with hxk
        · rw [hxk, mul_zero, abs_zero, zero_add, abs_mul, abs_of_pos hα_pos]
        · rw [mul_zero, add_zero, abs_mul, abs_mul, abs_abs, mul_comm]
      rw [Finset.sum_congr rfl hterm, Finset.sum_add_distrib, ← Finset.mul_sum]
    have hαW0_lt : α * W0 < ε := by
      have hden : 0 < 2 * (W0 + 1) := by linarith
      have h1 : α * W0 = ε * (W0 / (2 * (W0 + 1))) := by dsimp only [α]; ring
      have hfrac : W0 / (2 * (W0 + 1)) < 1 := (div_lt_one hden).mpr (by linarith)
      rw [h1]
      nlinarith
    have herr_lt : (maxNormStep s hs Q (smoothAct g x) / 2) * l1Norm s (smoothWeight g w) <
        dotOn s (smoothWeight g w) (smoothAct g x) := by
      rw [smoothQuant_dot_invariant s g w x (fun k hk => (hg k hk).ne'), hstep_eq, hl1_eq]
      have hlt_num : grossMass s (fun k => w k * x k) + α * W0 < 2 * Q * dotOn s w x := by
        dsimp only [ε] at hαW0_lt
        linarith
      have hrew : (1 / (2 * Q)) * (grossMass s (fun k => w k * x k) + α * W0) =
          (grossMass s (fun k => w k * x k) + α * W0) / (2 * Q) := by ring
      rw [hrew, div_lt_iff₀ h2Q]
      linarith
    have hstep_nn : 0 ≤ maxNormStep s hs Q (smoothAct g x) :=
      maxNormStep_nonneg s hs hQ (smoothAct g x)
    exact ⟨g, hg,
      (sharp_uniform_quant_no_flip_iff s (smoothWeight g w) (smoothAct g x) hstep_nn).mpr herr_lt⟩

/-- **Condition-Number Form (`kappa < 2 Q`):**
A positive SmoothQuant diagonal gauge preventing all max-norm quantization sign flips exists
**if and only if** `kappa s (fun k => w k * x k) < 2 * Q`. -/
theorem smoothQuant_exists_gauge_noFlip_iff_kappa_lt {ι : Type*} (s : Finset ι)
    (hs : s.Nonempty) (w x : ι → ℝ) {Q : ℝ} (hQ : 0 < Q) (hM : 0 < dotOn s w x) :
    (∃ g : ι → ℝ, (∀ k ∈ s, 0 < g k) ∧
      ∀ qx : ι → ℝ,
        UniformQuantError s (maxNormStep s hs Q (smoothAct g x)) (smoothAct g x) qx →
          0 < dotOn s (smoothWeight g w) qx) ↔
      kappa s (fun k => w k * x k) < 2 * Q := by
  rw [smoothQuant_exists_gauge_noFlip_iff_lt_flipRadius s hs w x hQ hM]
  have hM_fan : 0 < fanMargin s (fun k => w k * x k) := hM
  have hkap_pos : 0 < kappa s (fun k => w k * x k) := lt_of_lt_of_le zero_lt_one (one_le_kappa hM_fan)
  have h2Q : 0 < 2 * Q := by linarith
  unfold flipRadius
  rw [one_div, inv_lt_inv₀ h2Q hkap_pos]

/-- SmoothQuant diagonal rescaling of a vector in `EuclideanSpace ℝ (Fin d)`. -/
noncomputable def smoothActVec {d : ℕ} (g : Fin d → ℝ)
    (x : EuclideanSpace ℝ (Fin d)) : EuclideanSpace ℝ (Fin d) :=
  (EuclideanSpace.equiv (Fin d) ℝ).symm (smoothAct g (fun k : Fin d => x k))

/-- SmoothQuant diagonal rescaling of router rows `W : ι → EuclideanSpace ℝ (Fin d)`. -/
noncomputable def smoothWeightRows {ι : Type*} {d : ℕ} (g : Fin d → ℝ)
    (W : ι → EuclideanSpace ℝ (Fin d)) (i : ι) : EuclideanSpace ℝ (Fin d) :=
  (EuclideanSpace.equiv (Fin d) ℝ).symm (smoothWeight g (fun k : Fin d => W i k))

/-- **Exact SmoothQuant Invariance of `TopKCone` Membership:**
Diagonal SmoothQuant rescaling `(W_i, x) ↦ (diag(g) W_i, diag(g)⁻¹ x)` (`∀ k, g k ≠ 0`)
preserves strict Top-`k` routing cones identically. -/
theorem smoothQuant_topKCone_iff {ι : Type*} {d : ℕ} (g : Fin d → ℝ) (hg : ∀ k : Fin d, g k ≠ 0)
    (W : ι → EuclideanSpace ℝ (Fin d)) (S : Finset ι) (x : EuclideanSpace ℝ (Fin d)) :
    smoothActVec g x ∈ TopKCone (smoothWeightRows g W) S ↔ x ∈ TopKCone W S := by
  have hinner : ∀ i j : ι,
      inner ℝ (smoothWeightRows g W i - smoothWeightRows g W j) (smoothActVec g x) =
        inner ℝ (W i - W j) x := fun i j => by
    rw [inner_eq_dotOn, inner_eq_dotOn]
    have hrow : (fun k : Fin d => (smoothWeightRows g W i - smoothWeightRows g W j) k) =
        smoothWeight g (fun k : Fin d => (W i - W j) k) := by
      funext k
      simp [smoothWeightRows, smoothWeight, mul_sub]
    have hact : (fun k : Fin d => smoothActVec g x k) = smoothAct g (fun k : Fin d => x k) := by
      funext k
      simp [smoothActVec]
    rw [hrow, hact]
    exact smoothQuant_dot_invariant Finset.univ g (fun k => (W i - W j) k) (fun k => x k)
      (fun k _ => hg k)
  simp only [TopKCone, Set.mem_setOf_eq, hinner]

end SmoothQuantControlFlipMinimax

/-! ## Section 4: Translation-Gauge Centering, Asymmetric Grids, Channel Equilibration & Walsh–Hadamard `H₄` -/

section EquilibrationAndHadamard

/-- **Translation-Gauge Centered Unembedding Preserves Margins & Shrinks Cone Range:**
Subtracting any common row vector `μ` from all rows of `U` leaves every pairwise logit margin
`⟨U w, x⟩ - ⟨U c, x⟩` identically unchanged while strictly shrinking shifted-cone range
`(hi - lo) / 2 < hi` whenever `0 < lo < hi`. -/
theorem gauge_centered_unembed_preserves_margins_and_shrinks_cone
    {V d : ℕ} (U : Fin V → Fin d → ℝ) (μ x : Fin d → ℝ) (w c : Fin V)
    (lo hi : ℝ) (hlo : 0 < lo) (hlt : lo < hi) :
    ((∑ j : Fin d, (U w j - μ j) * x j) - (∑ j : Fin d, (U c j - μ j) * x j) =
      (∑ j : Fin d, U w j * x j) - (∑ j : Fin d, U c j * x j)) ∧
    ((hi - lo) / 2 < hi) := by
  constructor
  · rw [← Finset.sum_sub_distrib, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun j _ => ?_
    ring
  · linarith

/-- **Asymmetric Grid Strictly More Than Halves Symmetric Dot-Product Error:**
On any shifted positive cone `[lo, hi]` (`0 < lo < hi`), asymmetric grid spacing `(hi - lo) / Q`
has half-step `(hi - lo) / (2 * Q) < (1 / 2) * (hi / Q)` — strictly more than `2×` tighter than
symmetric `[-hi, hi]` quantization (`half-step = hi / Q`) for every nonzero activation vector `x`. -/
theorem asymmetric_dot_error_lt_half_symmetric_on_pos_cone
    {g : ℕ} (x : Fin g → ℝ) (lo hi Q : ℝ)
    (hQ : 0 < Q) (hlo : 0 < lo) (_hlt : lo < hi)
    (hx : 0 < ∑ j : Fin g, |x j|) :
    ((hi - lo) / (2 * Q)) * (∑ j : Fin g, |x j|) <
      (1 / 2 : ℝ) * ((hi / Q) * (∑ j : Fin g, |x j|)) := by
  have h2Q : 0 < 2 * Q := by linarith
  have hstep : (hi - lo) / (2 * Q) < hi / (2 * Q) :=
    div_lt_div_of_pos_right (by linarith) h2Q
  have hmul := mul_lt_mul_of_pos_right hstep hx
  have hrhs : (1 / 2 : ℝ) * ((hi / Q) * ∑ j : Fin g, |x j|) =
      (hi / (2 * Q)) * ∑ j : Fin g, |x j| := by ring
  linarith

/-- **Channel-Equilibrated Dot-Product Quantization Error Bound:**
Normalizing each channel `j` by `dc j > 0`, quantizing `M j / dc j` to `Mq j` within `Δ / 2`,
and restoring `Mq j * dc j` bounds the exact dot-product error by `(Δ / 2) * ∑_j dc j * |x j|`. -/
theorem channel_equilibrated_dot_error_bound
    {d : ℕ} (M Mq dc x : Fin d → ℝ) (delta : ℝ)
    (hdc : ∀ j, 0 < dc j)
    (herr : ∀ j, |Mq j - M j / dc j| ≤ delta / 2) :
    |(∑ j : Fin d, (Mq j * dc j) * x j) - (∑ j : Fin d, M j * x j)| ≤
      (delta / 2) * ∑ j : Fin d, dc j * |x j| := by
  rw [← Finset.sum_sub_distrib, Finset.mul_sum]
  refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
  refine Finset.sum_le_sum fun j _ => ?_
  have hdc_ne : dc j ≠ 0 := ne_of_gt (hdc j)
  have hrew : (Mq j * dc j) * x j - M j * x j = ((Mq j - M j / dc j) * dc j) * x j := by
    field_simp [hdc_ne]
  rw [hrew, abs_mul, abs_mul, abs_of_pos (hdc j)]
  have h1 : |Mq j - M j / dc j| * dc j ≤ (delta / 2) * dc j :=
    mul_le_mul_of_nonneg_right (herr j) (le_of_lt (hdc j))
  have h2 := mul_le_mul_of_nonneg_right h1 (abs_nonneg (x j))
  linarith

/-- **Explicit 2-Channel Outlier Separation Witness for Channel Equilibration:**
With channel scales `dc = ![100, 1]`, balanced activations `x = ![1/100, 1]`, and step `Δ = 1`:
equilibrated error is `(1/2) * (100*(1/100) + 1*1) = 1 < 10 = m`, whereas un-equilibrated
quantization driven by `max dc = 100` incurs error `(1/2) * 100 * (1/100 + 1) = 50.5 ≥ 10`. -/
theorem channel_equilibrated_outlier_separation_witness :
    ∃ (dc x : Fin 2 → ℝ) (dc_max delta m : ℝ),
      (∀ j, 0 < dc j) ∧
      (∀ j, dc j ≤ dc_max) ∧
      ((delta / 2) * (∑ j : Fin 2, dc j * |x j|) < m) ∧
      (m ≤ (delta / 2) * dc_max * (∑ j : Fin 2, |x j|)) := by
  refine ⟨![100, 1], ![1 / 100, 1], 100, 1, 10, ?_, ?_, ?_, ?_⟩
  · intro j; fin_cases j <;> norm_num
  · intro j; fin_cases j <;> norm_num
  · simp [Fin.sum_univ_two]; norm_num
  · simp [Fin.sum_univ_two]; norm_num

/-- Normalized `4 × 4` orthogonal Walsh–Hadamard transform `H₄ *ᵥ v` (`H₄ᵀ H₄ = I₄`). -/
noncomputable def hadamard4Apply (v : Fin 4 → ℝ) : Fin 4 → ℝ
  | ⟨0, _⟩ => (v 0 + v 1 + v 2 + v 3) / 2
  | ⟨1, _⟩ => (v 0 - v 1 + v 2 - v 3) / 2
  | ⟨2, _⟩ => (v 0 + v 1 - v 2 - v 3) / 2
  | ⟨3, _⟩ => (v 0 - v 1 - v 2 + v 3) / 2

/-- **Exact Orthogonal Inner-Product Invariance of `H₄`:**
Rotating both weight `w` and activation `x` by `H₄` preserves exact inner products identically
with zero extra parameters. -/
theorem hadamard4_preserves_dot_product (w x : Fin 4 → ℝ) :
    (∑ i : Fin 4, hadamard4Apply w i * hadamard4Apply x i) = ∑ i : Fin 4, w i * x i := by
  simp only [Fin.sum_univ_four, hadamard4Apply]
  ring

/-- **Exact `H₄` Self-Inversion (`H₄ (H₄ v) = v`):**
Applying `H₄` twice recovers `v` identically. -/
theorem hadamard4_involutive (v : Fin 4 → ℝ) (i : Fin 4) :
    hadamard4Apply (hadamard4Apply v) i = v i := by
  fin_cases i <;> simp [hadamard4Apply] <;> ring

/-- **Exact `2×` (`√4`) `ℓ_∞` Spike Contraction Under `H₄`:**
A 1-sparse outlier spike `(M, 0, 0, 0)` (`M > 0`) spreads uniformly across all 4 coordinates to
magnitude `M / 2 < M`. -/
theorem hadamard4_spike_linf_halved (M : ℝ) (hM : 0 < M) (i : Fin 4) :
    |hadamard4Apply ![M, 0, 0, 0] i| = M / 2 ∧ |hadamard4Apply ![M, 0, 0, 0] i| < M := by
  fin_cases i <;> simp [hadamard4Apply, abs_of_pos (by linarith : 0 < M / 2)] <;> linarith

end EquilibrationAndHadamard

/-! ## Section 5: Algebraic `E₈` Root Lattice, Covering Radius (`R_cov(E₈)² ≤ 1`) & Envelopes -/

section E8NestedClosure

/-- Membership in the `E₈` root lattice in `ℝ⁸`:
`E₈ = {z ∈ ℤ⁸ : Even (∑ z_i)} ∪ {z + (1/2)⁸ : z ∈ ℤ⁸, Even (∑ z_i)}`. -/
def InE8 (c : Fin 8 → ℝ) : Prop :=
  (∃ z : Fin 8 → ℤ, (∀ i, c i = (z i : ℝ)) ∧ Even (∑ i : Fin 8, z i)) ∨
  (∃ z : Fin 8 → ℤ, (∀ i, c i = (z i : ℝ) + (1 / 2 : ℝ)) ∧ Even (∑ i : Fin 8, z i))

private theorem even_two_pow_mul_int (k : ℕ) (hk : 1 ≤ k) (n : ℤ) :
    Even (((2 ^ k : ℕ) : ℤ) * n) := by
  obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le' hk
  refine ⟨((2 ^ m : ℕ) : ℤ) * n, ?_⟩
  push_cast [pow_succ]
  ring

private theorem even_sum_const_eight (a : ℤ) : Even (∑ _i : Fin 8, a) := by
  refine ⟨4 * a, ?_⟩
  simp [Finset.sum_const]
  ring

/-- `E₈` is closed under addition (`E₈ + E₈ ⊆ E₈`). -/
theorem e8_add_closed (c1 c2 : Fin 8 → ℝ) (h1 : InE8 c1) (h2 : InE8 c2) :
    InE8 (fun i => c1 i + c2 i) := by
  rcases h1 with ⟨z1, hz1, he1⟩ | ⟨z1, hz1, he1⟩ <;>
  rcases h2 with ⟨z2, hz2, he2⟩ | ⟨z2, hz2, he2⟩
  · left
    refine ⟨fun i => z1 i + z2 i, fun i => by dsimp only; rw [hz1 i, hz2 i]; push_cast; ring, ?_⟩
    rw [Finset.sum_add_distrib]
    exact he1.add he2
  · right
    refine ⟨fun i => z1 i + z2 i, fun i => by dsimp only; rw [hz1 i, hz2 i]; push_cast; ring, ?_⟩
    rw [Finset.sum_add_distrib]
    exact he1.add he2
  · right
    refine ⟨fun i => z1 i + z2 i, fun i => by dsimp only; rw [hz1 i, hz2 i]; push_cast; ring, ?_⟩
    rw [Finset.sum_add_distrib]
    exact he1.add he2
  · left
    refine ⟨fun i => z1 i + z2 i + 1, fun i => by dsimp only; rw [hz1 i, hz2 i]; push_cast; ring, ?_⟩
    have hsum : (∑ i : Fin 8, (z1 i + z2 i + 1)) =
        (∑ i : Fin 8, z1 i) + (∑ i : Fin 8, z2 i) + (∑ _i : Fin 8, (1 : ℤ)) := by
      simp [Finset.sum_add_distrib]
    rw [hsum]
    exact (he1.add he2).add (even_sum_const_eight 1)

/-- **`E₈` Self-Similar Nested Sublattice Closure:**
For every `c₁, c₂ ∈ E₈` and `k ≥ 1`, `2^k • c₁ + c₂ ∈ E₈`, so any nested 2-plane `E₈` code
`s (c₁ + 2^{-k} c₂)` lies strictly inside `(s 2^{-k}) E₈`. -/
theorem e8_self_similar_nested_sublattice_closure
    (c1 c2 : Fin 8 → ℝ) (k : ℕ)
    (hc1 : InE8 c1) (hc2 : InE8 c2) (hk : 1 ≤ k) :
    InE8 (fun i => ((2 ^ k : ℕ) : ℝ) * c1 i + c2 i) := by
  have hscaled : InE8 (fun i => ((2 ^ k : ℕ) : ℝ) * c1 i) := by
    left
    rcases hc1 with ⟨z1, hz1, _⟩ | ⟨z1, hz1, _⟩
    · refine ⟨fun i => ((2 ^ k : ℕ) : ℤ) * z1 i, fun i => by dsimp only; rw [hz1 i]; push_cast; ring, ?_⟩
      rw [← Finset.mul_sum]
      exact even_two_pow_mul_int k hk _
    · obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le' hk
      refine ⟨fun i => ((2 ^ (m + 1) : ℕ) : ℤ) * z1 i + ((2 ^ m : ℕ) : ℤ), fun i => ?_, ?_⟩
      · dsimp only
        rw [hz1 i]
        push_cast [pow_succ]
        ring
      · rw [Finset.sum_add_distrib, ← Finset.mul_sum]
        exact (even_two_pow_mul_int (m + 1) (by omega) _).add (even_sum_const_eight _)
  exact e8_add_closed _ _ hscaled hc2

/-- **Bit-Exact Nested Dyadic `E₈` Split Identity:**
Splitting the nonnegative integer coordinate `U = 2^{b_lo} U_hi + U_lo` plus shared coset bit
`coset ∈ {0, 1}` into coarse and fine planes recovers the exact fine `E₈` coordinate
`U + coset / 2 - off` with zero error. -/
theorem e8_bit_exact_dyadic_split (U_hi U_lo b_lo : ℕ) (coset off mid qsc : ℝ) :
    let shift : ℝ := ((2 ^ b_lo : ℕ) : ℝ)
    let mid_off : ℝ := (shift - 1) / 2 + 1 / 4
    let c_coarse : ℝ := (U_hi : ℝ) * shift + mid_off - off
    let c_delta : ℝ := (U_lo : ℝ) + coset / 2 - mid_off
    mid + qsc * (c_coarse + c_delta) =
      mid + qsc * ((((2 ^ b_lo * U_hi + U_lo : ℕ) : ℝ)) + coset / 2 - off) := by
  dsimp only
  push_cast
  ring

end E8NestedClosure

section E8CoveringRadius

/-- Duality lemma: for any `a : Fin 8 → ℝ` in `[0, 1/2]` with max `A` and min `m`,
either `∑ a_i² + (1 - 2 A) ≤ 1` or `∑ (1/2 - a_i)² + 2 m ≤ 1`. -/
private theorem e8_dual_coset_min_le_one (a : Fin 8 → ℝ)
    (ha0 : ∀ i, 0 ≤ a i) (ha1 : ∀ i, a i ≤ (1 / 2 : ℝ))
    (j_max j_min : Fin 8)
    (hmax : ∀ i, a i ≤ a j_max) (hmin : ∀ i, a j_min ≤ a i) :
    (∑ i : Fin 8, (a i) ^ 2) + (1 - 2 * a j_max) ≤ 1 ∨
    (∑ i : Fin 8, ((1 / 2 : ℝ) - a i) ^ 2) + 2 * a j_min ≤ 1 := by
  by_contra h
  push Not at h
  obtain ⟨h1, h2⟩ := h
  set A : ℝ := a j_max
  set B : ℝ := (1 / 2 : ℝ) - a j_min
  have hsum_a2_gt : 2 * A < ∑ i : Fin 8, (a i) ^ 2 := by linarith
  have hsum_b2_gt : 2 * B < ∑ i : Fin 8, ((1 / 2 : ℝ) - a i) ^ 2 := by
    dsimp only [B]; linarith
  have hsum_a2_le : ∑ i : Fin 8, (a i) ^ 2 ≤ A * ∑ i : Fin 8, a i := by
    rw [Finset.mul_sum]
    exact Finset.sum_le_sum fun i _ => by
      have hi0 := ha0 i
      have him := hmax i
      nlinarith
  have hsum_b2_le : ∑ i : Fin 8, ((1 / 2 : ℝ) - a i) ^ 2 ≤ B * ∑ i : Fin 8, ((1 / 2 : ℝ) - a i) := by
    rw [Finset.mul_sum]
    exact Finset.sum_le_sum fun i _ => by
      have hi1 := ha1 i
      have hib : (1 / 2 : ℝ) - a i ≤ B := by dsimp only [B]; linarith [hmin i]
      nlinarith
  have hA_pos : 0 < A := by
    by_contra hA0
    have hA_eq : A = 0 := le_antisymm (not_lt.mp hA0) (ha0 j_max)
    have hzero : ∑ i : Fin 8, (a i) ^ 2 = 0 := Finset.sum_eq_zero fun i _ => by
      have : a i = 0 := le_antisymm (by linarith [hmax i]) (ha0 i)
      simp [this]
    linarith
  have hB_pos : 0 < B := by
    by_contra hB0
    have hB_eq : B = 0 := le_antisymm (not_lt.mp hB0) (by dsimp only [B]; linarith [ha1 j_min])
    have hzero : ∑ i : Fin 8, ((1 / 2 : ℝ) - a i) ^ 2 = 0 := Finset.sum_eq_zero fun i _ => by
      have hi_eq : (1 / 2 : ℝ) - a i = 0 :=
        le_antisymm (by dsimp only [B] at hB_eq; linarith [hmin i]) (by linarith [ha1 i])
      rw [hi_eq]
      norm_num
    linarith
  have hsum_a_gt : (2 : ℝ) < ∑ i : Fin 8, a i := by nlinarith
  have hsum_b_gt : (2 : ℝ) < ∑ i : Fin 8, ((1 / 2 : ℝ) - a i) := by nlinarith
  have htot : (∑ i : Fin 8, a i) + (∑ i : Fin 8, ((1 / 2 : ℝ) - a i)) = 4 := by
    rw [← Finset.sum_add_distrib]
    have hpt : ∑ i : Fin 8, (a i + ((1 / 2 : ℝ) - a i)) = ∑ _i : Fin 8, (1 / 2 : ℝ) :=
      Finset.sum_congr rfl fun _ _ => by ring
    rw [hpt, Finset.sum_const]
    norm_num
  linarith

/-- For any real `t`, its nearest integer `z = ⌊t + 1/2⌋` satisfies `|t - z| ≤ 1/2`. -/
private theorem abs_sub_nearest_int_le_half (t : ℝ) :
    |t - (⌊t + (1 / 2 : ℝ)⌋ : ℝ)| ≤ (1 / 2 : ℝ) := by
  have h1 : (⌊t + (1 / 2 : ℝ)⌋ : ℝ) ≤ t + (1 / 2 : ℝ) := Int.floor_le _
  have h2 : t + (1 / 2 : ℝ) < (⌊t + (1 / 2 : ℝ)⌋ : ℝ) + 1 := Int.lt_floor_add_one _
  rw [abs_le]
  constructor <;> linarith

/-- **Exact Conway–Sloane `E₈` Covering Radius Theorem (`R_cov(E₈)² ≤ 1`):**
For every `x ∈ ℝ⁸`, there exists an `E₈` lattice point `c ∈ E₈` at squared Euclidean distance
`∑_{i=0}^7 (x_i - c_i)² ≤ 1`. -/
theorem e8_covering_radius_sq_le_one (x : Fin 8 → ℝ) :
    ∃ c : Fin 8 → ℝ, InE8 c ∧ (∑ i : Fin 8, (x i - c i) ^ 2) ≤ 1 := by
  classical
  let z : Fin 8 → ℤ := fun i => ⌊x i + (1 / 2 : ℝ)⌋
  let u : Fin 8 → ℝ := fun i => x i - (z i : ℝ)
  let a : Fin 8 → ℝ := fun i => |u i|
  have ha0 : ∀ i, 0 ≤ a i := fun i => abs_nonneg _
  have ha1 : ∀ i, a i ≤ (1 / 2 : ℝ) := fun i => abs_sub_nearest_int_le_half (x i)
  have hne : (Finset.univ : Finset (Fin 8)).Nonempty := Finset.univ_nonempty
  obtain ⟨j_max, _, hj_max⟩ := Finset.exists_max_image Finset.univ a hne
  obtain ⟨j_min, _, hj_min⟩ := Finset.exists_min_image Finset.univ a hne
  have hmax : ∀ i, a i ≤ a j_max := fun i => hj_max i (Finset.mem_univ i)
  have hmin : ∀ i, a j_min ≤ a i := fun i => hj_min i (Finset.mem_univ i)
  rcases e8_dual_coset_min_le_one a ha0 ha1 j_max j_min hmax hmin with hd8 | hhalf
  · by_cases hev : Even (∑ i : Fin 8, z i)
    · refine ⟨fun i => (z i : ℝ), Or.inl ⟨z, fun _ => rfl, hev⟩, ?_⟩
      have hsq : ∑ i : Fin 8, (x i - (z i : ℝ)) ^ 2 = ∑ i : Fin 8, (a i) ^ 2 :=
        Finset.sum_congr rfl fun i _ => by dsimp only [a, u]; rw [sq_abs]
      rw [hsq]
      linarith [ha1 j_max]
    · let delta : ℤ := if 0 ≤ u j_max then 1 else -1
      let z' : Fin 8 → ℤ := fun i => if i = j_max then z i + delta else z i
      have hev' : Even (∑ i : Fin 8, z' i) := by
        have hsum : (∑ i : Fin 8, z' i) = (∑ i : Fin 8, z i) + delta := by
          rw [← Finset.add_sum_erase _ _ (Finset.mem_univ j_max),
              ← Finset.add_sum_erase _ z (Finset.mem_univ j_max)]
          have hrest : ∑ i ∈ Finset.univ.erase j_max, z' i = ∑ i ∈ Finset.univ.erase j_max, z i :=
            Finset.sum_congr rfl fun i hi => by
              simp [z', (Finset.mem_erase.mp hi).1]
          rw [hrest]
          simp [z']
          ring
        rw [hsum]
        have hodd_z : Odd (∑ i : Fin 8, z i) := Int.not_even_iff_odd.mp hev
        have hodd_d : Odd delta := by
          dsimp only [delta]
          split_ifs
          · exact ⟨0, by omega⟩
          · exact ⟨-1, by omega⟩
        exact hodd_z.add_odd hodd_d
      refine ⟨fun i => (z' i : ℝ), Or.inl ⟨z', fun _ => rfl, hev'⟩, ?_⟩
      have hdiff :
          (∑ i : Fin 8, (x i - (z' i : ℝ)) ^ 2) =
            (∑ i : Fin 8, (a i) ^ 2) + (1 - 2 * a j_max) := by
        rw [← Finset.add_sum_erase _ _ (Finset.mem_univ j_max),
            ← Finset.add_sum_erase _ (fun i => (a i) ^ 2) (Finset.mem_univ j_max)]
        have hrest :
            ∑ i ∈ Finset.univ.erase j_max, (x i - (z' i : ℝ)) ^ 2 =
              ∑ i ∈ Finset.univ.erase j_max, (a i) ^ 2 :=
          Finset.sum_congr rfl fun i hi => by
            simp only [z', (Finset.mem_erase.mp hi).1, ↓reduceIte, a, u]
            rw [sq_abs]
        rw [hrest]
        have hj : (x j_max - (z' j_max : ℝ)) ^ 2 = (a j_max) ^ 2 + (1 - 2 * a j_max) := by
          simp only [z', ↓reduceIte, delta, a, u]
          split_ifs with hu
          · push_cast
            rw [abs_of_nonneg hu]
            ring
          · push_cast
            rw [abs_of_neg (not_le.mp hu)]
            ring
        linarith
      rw [hdiff]
      exact hd8
  · let w : Fin 8 → ℤ := fun i => if 0 ≤ u i then z i else z i - 1
    have hw_dist : ∀ i, (x i - ((w i : ℝ) + (1 / 2 : ℝ))) ^ 2 = ((1 / 2 : ℝ) - a i) ^ 2 := fun i => by
      dsimp only [w, a, u]
      split_ifs with hu
      · rw [abs_of_nonneg hu]; ring
      · push_cast; rw [abs_of_neg (not_le.mp hu)]; ring
    by_cases hev : Even (∑ i : Fin 8, w i)
    · refine ⟨fun i => (w i : ℝ) + (1 / 2 : ℝ), Or.inr ⟨w, fun _ => rfl, hev⟩, ?_⟩
      have hsq : ∑ i : Fin 8, (x i - ((w i : ℝ) + (1 / 2 : ℝ))) ^ 2 =
          ∑ i : Fin 8, ((1 / 2 : ℝ) - a i) ^ 2 := Finset.sum_congr rfl fun i _ => hw_dist i
      rw [hsq]
      linarith [ha0 j_min]
    · let delta : ℤ := if 0 ≤ u j_min then -1 else 1
      let w' : Fin 8 → ℤ := fun i => if i = j_min then w i + delta else w i
      have hev' : Even (∑ i : Fin 8, w' i) := by
        have hsum : (∑ i : Fin 8, w' i) = (∑ i : Fin 8, w i) + delta := by
          rw [← Finset.add_sum_erase _ _ (Finset.mem_univ j_min),
              ← Finset.add_sum_erase _ w (Finset.mem_univ j_min)]
          have hrest : ∑ i ∈ Finset.univ.erase j_min, w' i = ∑ i ∈ Finset.univ.erase j_min, w i :=
            Finset.sum_congr rfl fun i hi => by simp [w', (Finset.mem_erase.mp hi).1]
          rw [hrest]; simp [w']; ring
        rw [hsum]
        have hodd_w : Odd (∑ i : Fin 8, w i) := Int.not_even_iff_odd.mp hev
        have hodd_d : Odd delta := by
          dsimp only [delta]; split_ifs
          · exact ⟨-1, by omega⟩
          · exact ⟨0, by omega⟩
        exact hodd_w.add_odd hodd_d
      refine ⟨fun i => (w' i : ℝ) + (1 / 2 : ℝ), Or.inr ⟨w', fun _ => rfl, hev'⟩, ?_⟩
      have hdiff :
          (∑ i : Fin 8, (x i - ((w' i : ℝ) + (1 / 2 : ℝ))) ^ 2) =
            (∑ i : Fin 8, ((1 / 2 : ℝ) - a i) ^ 2) + 2 * a j_min := by
        rw [← Finset.add_sum_erase _ _ (Finset.mem_univ j_min),
            ← Finset.add_sum_erase _ (fun i => ((1 / 2 : ℝ) - a i) ^ 2) (Finset.mem_univ j_min)]
        have hrest :
            ∑ i ∈ Finset.univ.erase j_min, (x i - ((w' i : ℝ) + (1 / 2 : ℝ))) ^ 2 =
              ∑ i ∈ Finset.univ.erase j_min, ((1 / 2 : ℝ) - a i) ^ 2 :=
          Finset.sum_congr rfl fun i hi => by
            simp only [w', (Finset.mem_erase.mp hi).1, ↓reduceIte]
            exact hw_dist i
        rw [hrest]
        have hj : (x j_min - ((w' j_min : ℝ) + (1 / 2 : ℝ))) ^ 2 =
            ((1 / 2 : ℝ) - a j_min) ^ 2 + 2 * a j_min := by
          simp only [w', ↓reduceIte, w, delta, a, u]
          split_ifs with hu
          · push_cast; rw [abs_of_nonneg hu]; ring
          · push_cast; rw [abs_of_neg (not_le.mp hu)]; ring
        linarith
      rw [hdiff]
      exact hhalf

/-- **Sharp Scalar `ℤ⁸` Deep-Hole Lower Bound:**
At `x = (1/2, ..., 1/2)`, every integer point `z ∈ ℤ⁸` incurs squared distance `≥ 2`. -/
theorem z8_deep_hole_lower_bound (z : Fin 8 → ℤ) :
    (2 : ℝ) ≤ ∑ i : Fin 8, ((1 / 2 : ℝ) - (z i : ℝ)) ^ 2 := by
  have hterm : ∀ i : Fin 8, (1 / 4 : ℝ) ≤ ((1 / 2 : ℝ) - (z i : ℝ)) ^ 2 := fun i => by
    have hcases : (z i : ℤ) ≤ 0 ∨ 1 ≤ (z i : ℤ) := by omega
    rcases hcases with h0 | h1
    · have h0r : (z i : ℝ) ≤ 0 := by exact_mod_cast h0
      nlinarith
    · have h1r : (1 : ℝ) ≤ (z i : ℝ) := by exact_mod_cast h1
      nlinarith
  have hsum := Finset.sum_le_sum fun i (_ : i ∈ (Finset.univ : Finset (Fin 8))) => hterm i
  have hconst : ∑ _i : Fin 8, (1 / 4 : ℝ) = (2 : ℝ) := by
    simp [Finset.sum_const]; norm_num
  linarith

/-- **Combined `E₈` vs. `ℤ⁸` Covering-Radius Separation (`1` vs. `2`):**
Every `x ∈ ℝ⁸` lies within squared distance `≤ 1` of `E₈`, whereas `ℤ⁸` has worst-case squared
distance `≥ 2` at `(1/2, ..., 1/2)` (exact `2×` squared-error / `√2` `ℓ₂` improvement at equal
unit covolume). -/
theorem e8_covering_radius_sq_le_one_beats_z8 (x : Fin 8 → ℝ) :
    (∃ c : Fin 8 → ℝ, InE8 c ∧ (∑ i : Fin 8, (x i - c i) ^ 2) ≤ 1) ∧
    (∀ z : Fin 8 → ℤ, (2 : ℝ) ≤ ∑ i : Fin 8, ((1 / 2 : ℝ) - (z i : ℝ)) ^ 2) :=
  ⟨e8_covering_radius_sq_le_one x, z8_deep_hole_lower_bound⟩

end E8CoveringRadius

section AlgebraicActivationAndWaveEnvelopes

/-- **Zero-Transcendental Activation Uniform Envelope Propagation:**
Replacing `φ_true` by an algebraic activation `φ_alg` with global `L_∞` error
`|φ_true t - φ_alg t| ≤ ε_act` shifts any linear readout `∑ φ(u_j) v_j` by at most
`ε_act * ∑ |v_j|`. -/
theorem algebraic_activation_uniform_envelope_bound
    {m : ℕ} (phi_true phi_alg : ℝ → ℝ) (u v : Fin m → ℝ) (eps_act : ℝ)
    (hact : ∀ t : ℝ, |phi_true t - phi_alg t| ≤ eps_act) :
    |∑ j : Fin m, phi_true (u j) * v j - ∑ j : Fin m, phi_alg (u j) * v j| ≤
      eps_act * ∑ j : Fin m, |v j| := by
  rw [← Finset.sum_sub_distrib, Finset.mul_sum]
  calc |∑ j : Fin m, (phi_true (u j) * v j - phi_alg (u j) * v j)|
      ≤ ∑ j : Fin m, |phi_true (u j) * v j - phi_alg (u j) * v j| :=
        Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ j : Fin m, eps_act * |v j| := Finset.sum_le_sum fun j _ => by
        rw [← sub_mul, abs_mul]
        exact mul_le_mul_of_nonneg_right (hact (u j)) (abs_nonneg _)

/-- **Wave + Lattice Residual Contraction:**
When a smooth component `w_wave` captures the dominant structure so the residual `w - w_wave`
quantizes at scale `0 ≤ s_res < s_raw` on a lattice of covering radius `R_cov > 0`, total squared
reconstruction error is strictly smaller than direct raw quantization `(s_raw R_cov)²`. -/
theorem wave_plus_lattice_residual_contraction
    {d : ℕ} (w w_wave r_q : Fin d → ℝ) (s_raw s_res R_cov : ℝ)
    (hpos : 0 < R_cov) (hs_nn : 0 ≤ s_res) (hs : s_res < s_raw)
    (hq : ∑ i : Fin d, ((w i - w_wave i) - r_q i) ^ 2 ≤ (s_res * R_cov) ^ 2) :
    ∑ i : Fin d, (w i - (w_wave i + r_q i)) ^ 2 < (s_raw * R_cov) ^ 2 := by
  have heq : ∑ i : Fin d, (w i - (w_wave i + r_q i)) ^ 2 =
      ∑ i : Fin d, ((w i - w_wave i) - r_q i) ^ 2 :=
    Finset.sum_congr rfl fun i _ => by ring
  rw [heq]
  have hprod_lt : s_res * R_cov < s_raw * R_cov := mul_lt_mul_of_pos_right hs hpos
  have hprod_nn : 0 ≤ s_res * R_cov := mul_nonneg hs_nn hpos.le
  have hsq : (s_res * R_cov) ^ 2 < (s_raw * R_cov) ^ 2 := by nlinarith
  exact lt_of_le_of_lt hq hsq

/-- **End-to-End Algebraic Argmax Winner Certification:**
Composing lattice error `ε_lat`, algebraic activation error `ε_act`, and wave-residual error
`ε_wave` strictly preserves the exact argmax winner `w` over all rivals `y ≠ w` whenever
`2 (ε_lat + ε_act + ε_wave) < s_alg w - s_alg y`. -/
theorem algebraic_gpt2_end_to_end_winner_certification
    {Y : Type*} (s_true s_alg : Y → ℝ) (w : Y) (eps_lat eps_act eps_wave : ℝ)
    (herr : ∀ y : Y, |s_true y - s_alg y| ≤ eps_lat + eps_act + eps_wave)
    (hmargin : ∀ y : Y, y ≠ w → 2 * (eps_lat + eps_act + eps_wave) < s_alg w - s_alg y) :
    ∀ y : Y, y ≠ w → s_true y < s_true w := by
  intro y hy
  have hw := abs_le.mp (herr w)
  have hy' := abs_le.mp (herr y)
  have hm := hmargin y hy
  linarith

end AlgebraicActivationAndWaveEnvelopes

end StandaloneProofs.FloatingPointVerification.QuantizationLatticeSmoothQuantAndE8Parity
