import Mathlib

/-!
# Quadratic Hyperboloid Curvature, Residual Depth Dynamics & Full Transformer Block Gauge Descent

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
of Pre-Norm decision-boundary hyperboloid geometry, residual-stream depth contraction/lock-in and
multi-layer cancellation laws, the Pre-Norm symmetry-breaking ladder, full modern Transformer block
gauge invariance and discrete orbit descent, and multi-head cellular sheaf obstruction survival:

1. **Section 1 — Exact Conic-Section & Two-Sheeted Hyperboloid Classification of Pre-Norm Boundaries:**
   - `prenormRead_zero_iff_quadric`, `prenormRead_zero_canonical_hyperbola`: exact quadric lift
     and canonical hyperboloid equation `(D ‖w‖² - b²) t² - b² ‖x_⊥‖² = D ε b²`.
   - `prenormRead_boundary_eq_hyperplane_iff` (`↔ b = 0`), `prenormRead_ne_zero_of_saturated`:
     exact flat-wall and empty-saturated regimes.
   - `apexPoint_mem_boundary`, `apexRadius_le_norm_of_boundary`, `apexPoint_unique_min_norm`,
     `boundary_cosine_gt_asymptotic_cone`, `boundary_cosine_tendsto_asymptotic_cone`,
     `sheetPoint_axial_deflection_eq`, `sheetPoint_osculating_paraboloid_le`,
     `sheetPoint_vertex_curvature_tendsto`, `hyperboloid_invariants_strictMono_abs_bias`,
     `prenormRead_boundary_trichotomy`: complete 3-regime classification with exact vertex normal
     curvature and asymptotic cone limits.
   - `normRouterBoundary_flat_iff`, `normRouterBoundary_hyperboloid_apex`,
     `normRouterBoundary_empty_of_bias_capture`, `normRouterBoundary_curvature_strictMono_in_bias_gap`:
     multi-class Pre-Norm pairwise router wall curvature under bias gaps.

2. **Section 2 — Residual Depth Dynamics: Angular Inertia, Edit-Leverage Lock-In & Multi-Layer Cancellation:**
   - `residual_drift_le_sum`, `residual_norm_envelope`, `prenorm_step_angular_drift_le`,
     `prenorm_step_angular_drift_inv_radius`, `prenorm_cumulative_angular_drift_le`,
     `prenorm_cumulative_margin_preservation`: `1 / R_ℓ` angular-inertia suppression across depth.
   - `late_edit_readout_shift_le`, `edit_leverage_lock_in_bias`, `edit_leverage_winner_lock_in`,
     `orthogonal_edit_exact_margin`, `orthogonal_edit_flip_dichotomy`, `critical_edit_norm_trichotomy`:
     sharp lock-in dichotomy with exact linear scaling `δ_crit(R)` of the critical flip edit norm.
   - `depth_margin_eq_sum_layers`, `grossMass_subadditive_depth`, `fine_kappa_ge_agg_kappa`,
     `layer_budgeted_no_flip_iff`, `zero_sum_layer_posMass_eq_half_gross`,
     `zero_sum_early_layer_penalty`: multi-layer cancellation fragility and zero-sum layer penalty.

3. **Section 3 — Residual-Stream Symmetry-Breaking Ladder (`O(d) → O(1⊥) × {±1} → {±1}^d`):**
   - `rmsNormScalar_orthogonal_equivariant`, `rmsNorm_orthogonal_transport`,
     `centerVec_orthogonal_equivariant_iff`, `layerNormScalar_orthogonal_equivariant_iff`,
     `orthogonal_commutes_distinct_diagonal_iff`, `rmsNorm_distinct_gain_equivariant_iff`,
     `rmsNorm_signedPerm_transport`, `signedPermMatrix_preserves_ones_iff`.

4. **Section 4 — Full Modern Transformer Block Gauge Equivariance & Discrete Orbit Descent:**
   - `rope_qk_blockConformal_invariant`, `multiHead_ropeCommutant_finrank_collapse`,
     `multiHead_ropeCommutantUnitsEquiv`: `h * 4m² → h * 2m` RoPE DoF collapse and `((ℂˣ)^m)^h` group.
   - `moeRouter_topKCone_equivariant`, `moeRouter_topKRadius_invariant`: router cone and radius
     invariance under `(α > 0, shift c, Q ∈ O(d), S_E)`.
   - `modernTransformerBlock_fullGauge_equivariant`, `wrappedTransformerBlock_fullGauge_invariant`:
     exact equivariance and end-to-end functional invariance of a complete Pre-RMSNorm RoPE-MHA +
     SwiGLU/Top-`k` MoE block under `FullBlockGauge`.
   - `BlockDiscreteGauge`, `card_blockDiscreteGauge`, `wrappedBlockEval_discrete_invariant`,
     `ResidualBlockMap`, `blockEval_discrete_equivariant`, and finite-group Čech orbit descent
     `equivariantMapEquivDescentDatum`.

5. **Section 5 — Multi-Head Rank Cap & Cellular Sheaf `H¹` Obstruction Survival:**
   - `multiHead_sum_finrank_le`, `multiHead_subset_finrank_le`, `multiHead_jointOV_edit_finrank_le`,
     `multiHead_sheaf_H1_H0_rank_change_bound`, `multiHead_sheaf_obstruction_survives`,
     `multiHead_jointOV_sheaf_obstruction_survives`, `multiHead_edgeEdit_sheaf_obstruction_survives`.

## Prior Art & Attribution
- **Provenance:** `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Jimmy Lei Ba, Jamie Ryan Kiros & Geoffrey E. Hinton**, "Layer Normalization," arXiv:1607.06450, 2016;
    **Biao Zhang & Rico Sennrich**, "Root Mean Square Layer Normalization," *NeurIPS 2019*; and
    **Ruibin Xiong et al.**, "On Layer Normalization in the Transformer Architecture," *ICML 2020*.
  - **Noam Shazeer**, "GLU Variants Improve Transformer," arXiv:2002.05202, 2020.
  - **Jianlin Su, Murtadha Ahmed, Yu Lu, Shengfeng Pan, Wen Bo & Yunfeng Liu**, "RoFormer: Enhanced
    Transformer with Rotary Position Embedding," *Neurocomputing* 568:127063, 2024 (arXiv:2104.09864, 2021).
  - **Hyunjik Kim, George Papamakarios & Andriy Mnih**, "The Lipschitz Constant of Self-Attention,"
    *ICML 2021*.
  - **Michael T. Pearce, Thomas Dooms, Alice Rigg, Jose M. Oramas & Lee Sharkey**, "Bilinear MLPs
    enable weight-based mechanistic interpretability," *ICLR 2025*.
- **Exact Contribution Beyond Literature:**
  1. Classifies every Pre-Norm linear readout and multi-class router wall across all biases into an
     exact 3-regime conic trichotomy (flat hyperplane iff `b = 0`, curved hyperboloid sheet with
     explicit vertex normal curvature `|b| / √(ε D (D ‖w‖² - b²))` and asymptotic cone limit, or
     empty saturated boundary).
  2. Proves the `1 / R_ℓ` angular-inertia residual depth law, exact linear scaling of the critical
     orthogonal edit norm `δ_crit(R)`, and multi-layer cancellation fragility (`κ_agg ≤ κ_fine`,
     zero-sum layer penalty).
  3. Formalizes the residual-stream symmetry-breaking ladder (`O(d) → O(1⊥) × {±1} → {±1}^d`),
     simultaneous composite gauge equivariance of a complete Pre-RMSNorm RoPE-MHA + SwiGLU/Top-`k`
     MoE Transformer block, and multi-head rank caps for cellular sheaf `H¹` gluing obstructions.

## Scope & Non-Claims
- All hyperboloid, angular-inertia, and edit-leverage theorems hold in arbitrary real inner-product
  spaces `E` for exact real RMSNorm/Pre-Norm geometry (`D > 0, ε > 0`).
- `FullBlockGauge` establishes formal architectural gauge-orbit invariance and discrete descent
  equivalences for bias-free scalar-gain Pre-RMSNorm blocks; it does not prove that SGD converges
  to any particular gauge representative.
- Multi-head cellular sheaf survival theorems bound rank changes of linear restriction edits on
  fixed-stalk-dimension cellular sheaves; nonlinear downstream weight-edit dynamics are outside
  this linear coboundary rank cap.
-/

set_option autoImplicit false

namespace StandaloneProofs.MechanisticInterpretability.QuadraticHyperboloidCurvatureAndResidualDepth

open scoped BigOperators Matrix
open Finset

/-! ## Section 1: Exact Conic-Section & Two-Sheeted Hyperboloid Classification of Pre-Norm Boundaries -/

section HyperboloidCurvature

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- RMSNorm scale `σ(x) = √(ε + ‖x‖² / D)`. -/
noncomputable def normScale (D eps : ℝ) (x : E) : ℝ :=
  Real.sqrt (eps + ‖x‖ ^ 2 / D)

/-- Normalized vector `ν(x) = σ(x)⁻¹ • x`. -/
noncomputable def normVec (D eps : ℝ) (x : E) : E :=
  (normScale D eps x)⁻¹ • x

/-- Lower bound on `σ` over a ball of radius `r` around a vector of norm `R`. -/
noncomputable def sigmaMin (D eps R r : ℝ) : ℝ :=
  Real.sqrt (eps + (max (R - r) 0) ^ 2 / D)

/-- Pre-Norm affine linear readout `b + ⟨w, x⟩ / σ(x)`. -/
noncomputable def prenormRead (D eps : ℝ) (w : E) (b : ℝ) (x : E) : ℝ :=
  b + inner ℝ w x / normScale D eps x

omit [InnerProductSpace ℝ E] in
theorem normScale_pos {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x : E) :
    0 < normScale D eps x := by
  unfold normScale
  apply Real.sqrt_pos.mpr
  have hnn : 0 ≤ ‖x‖ ^ 2 / D := div_nonneg (sq_nonneg _) hD.le
  linarith

omit [InnerProductSpace ℝ E] in
theorem normScale_sq {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps) (x : E) :
    (normScale D eps x) ^ 2 = eps + ‖x‖ ^ 2 / D := by
  unfold normScale
  exact Real.sq_sqrt (add_nonneg heps (div_nonneg (sq_nonneg _) hD.le))

omit [InnerProductSpace ℝ E] in
theorem sigmaMin_pos {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (R r : ℝ) :
    0 < sigmaMin D eps R r := by
  unfold sigmaMin
  apply Real.sqrt_pos.mpr
  have hnn : 0 ≤ (max (R - r) 0) ^ 2 / D := div_nonneg (sq_nonneg _) hD.le
  linarith

/-- Exact quadric lifting identity: `b + ⟨w, x⟩ / σ(x) = 0` iff `0 ≤ -(b * ⟨w, x⟩)` and
`⟨w, x⟩² = b² (ε + ‖x‖² / D)`. -/
theorem prenormRead_zero_iff_quadric {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (w : E) (b : ℝ) (x : E) :
    prenormRead D eps w b x = 0 ↔
      0 ≤ -(b * inner ℝ w x) ∧ (inner ℝ w x) ^ 2 = b ^ 2 * (eps + ‖x‖ ^ 2 / D) := by
  have hσ : 0 < normScale D eps x := normScale_pos hD heps x
  have hσ2 : (normScale D eps x) ^ 2 = eps + ‖x‖ ^ 2 / D := normScale_sq hD heps.le x
  unfold prenormRead
  constructor
  · intro h0
    have hmul : inner ℝ w x = -(b * normScale D eps x) := by
      have h1 : inner ℝ w x / normScale D eps x = -b := by linarith
      have h2 := (div_eq_iff hσ.ne').mp h1
      linarith
    refine ⟨?_, ?_⟩
    · rw [hmul]
      have : -(b * -(b * normScale D eps x)) = b ^ 2 * normScale D eps x := by ring
      rw [this]
      exact mul_nonneg (sq_nonneg b) hσ.le
    · rw [hmul]
      calc (-(b * normScale D eps x)) ^ 2 = b ^ 2 * (normScale D eps x) ^ 2 := by ring
        _ = b ^ 2 * (eps + ‖x‖ ^ 2 / D) := by rw [hσ2]
  · rintro ⟨hsign, hsq⟩
    have hsq' : (inner ℝ w x) ^ 2 = (-(b * normScale D eps x)) ^ 2 := by
      rw [hsq, ← hσ2]; ring
    rcases sq_eq_sq_iff_eq_or_eq_neg.mp hsq' with hpos | hneg
    · rw [hpos]
      have : -(b * normScale D eps x) / normScale D eps x = -b := by
        field_simp [hσ.ne']
      linarith
    · have hinner : inner ℝ w x = b * normScale D eps x := by linarith
      rw [hinner] at hsign
      have hb0 : b = 0 := by
        have hbn : b ^ 2 * normScale D eps x ≤ 0 := by linarith
        have hb2 : b ^ 2 ≤ 0 := nonpos_of_mul_nonpos_left hbn hσ
        exact sq_eq_zero_iff.mp (le_antisymm hb2 (sq_nonneg b))
      rw [hinner, hb0]
      simp

/-- Canonical hyperboloid equation in axial–orthogonal coordinates `(t, x_⊥)` along `e = ‖w‖⁻¹ • w`:
`(D ‖w‖² - b²) t² - b² ‖x_⊥‖² = D ε b²`. -/
theorem prenormRead_zero_canonical_hyperbola {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    {w : E} (hw : w ≠ 0) (b : ℝ) (x : E)
    (hx : prenormRead D eps w b x = 0) :
    let e := ‖w‖⁻¹ • w
    let t := inner ℝ e x
    let x_perp := x - t • e
    (D * ‖w‖ ^ 2 - b ^ 2) * t ^ 2 - b ^ 2 * ‖x_perp‖ ^ 2 = D * eps * b ^ 2 := by
  intro e t x_perp
  have hwn : 0 < ‖w‖ := norm_pos_iff.mpr hw
  have he_norm : ‖e‖ = 1 := by
    dsimp only [e]
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hwn), inv_mul_cancel₀ hwn.ne']
  have he_inner : inner ℝ e e = 1 := by
    rw [real_inner_self_eq_norm_sq, he_norm, one_pow]
  have horth : inner ℝ e x_perp = 0 := by
    dsimp only [x_perp]
    rw [inner_sub_right, real_inner_smul_right, he_inner, mul_one, sub_self]
  have hpyth : ‖x‖ ^ 2 = t ^ 2 + ‖x_perp‖ ^ 2 := by
    have hdecomp : x = t • e + x_perp := by dsimp only [x_perp]; abel
    conv_lhs => rw [hdecomp]
    rw [norm_add_sq_real, norm_smul, Real.norm_eq_abs, he_norm, mul_one, sq_abs,
      real_inner_smul_left, horth]
    ring
  have hwx : inner ℝ w x = ‖w‖ * t := by
    dsimp only [t, e]
    rw [real_inner_smul_left, ← mul_assoc, mul_inv_cancel₀ hwn.ne', one_mul]
  have hsq := ((prenormRead_zero_iff_quadric hD heps w b x).mp hx).2
  rw [hwx, hpyth] at hsq
  have hmul : D * (‖w‖ * t) ^ 2 = D * (b ^ 2 * (eps + (t ^ 2 + ‖x_perp‖ ^ 2) / D)) :=
    congrArg (D * ·) hsq
  have hclean : D * (b ^ 2 * (eps + (t ^ 2 + ‖x_perp‖ ^ 2) / D)) =
      D * eps * b ^ 2 + b ^ 2 * (t ^ 2 + ‖x_perp‖ ^ 2) := by
    field_simp [hD.ne']
  rw [hclean] at hmul
  linarith

/-- Unbiased flat hyperplane regime (`b = 0`). -/
theorem prenormRead_zero_iff_hyperplane_of_bias_zero {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (w : E) (x : E) :
    prenormRead D eps w 0 x = 0 ↔ inner ℝ w x = 0 := by
  have hσ : 0 < normScale D eps x := normScale_pos hD heps x
  unfold prenormRead
  rw [zero_add, div_eq_zero_iff]
  exact ⟨fun h => h.resolve_right hσ.ne', Or.inl⟩

/-- The origin lies on the Pre-Norm boundary iff `b = 0`. -/
theorem zero_mem_prenormBoundary_iff (D eps : ℝ) (w : E) (b : ℝ) :
    prenormRead D eps w b 0 = 0 ↔ b = 0 := by
  unfold prenormRead
  simp

/-- Exact flat-hyperplane characterization: the Pre-Norm decision boundary equals `{x | ⟨w, x⟩ = 0}`
if and only if `b = 0`. -/
theorem prenormRead_boundary_eq_hyperplane_iff {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (w : E) (b : ℝ) :
    {x : E | prenormRead D eps w b x = 0} = {x : E | inner ℝ w x = 0} ↔ b = 0 := by
  constructor
  · intro heq
    have h0 : (0 : E) ∈ {x : E | prenormRead D eps w b x = 0} := by
      rw [heq]; simp
    exact (zero_mem_prenormBoundary_iff D eps w b).mp h0
  · rintro rfl
    ext x
    exact prenormRead_zero_iff_hyperplane_of_bias_zero hD heps w x

/-- Total saturation / empty boundary regime: whenever `b ≠ 0` and `‖w‖ √D ≤ |b|`,
the readout never vanishes. -/
theorem prenormRead_ne_zero_of_saturated {D eps b : ℝ} {w : E}
    (hD : 0 < D) (heps : 0 < eps) (hb0 : b ≠ 0) (hsat : ‖w‖ * Real.sqrt D ≤ |b|) (x : E) :
    prenormRead D eps w b x ≠ 0 := by
  have hσ : 0 < normScale D eps x := normScale_pos hD heps x
  have hσ2 : (normScale D eps x) ^ 2 = eps + ‖x‖ ^ 2 / D := normScale_sq hD heps.le x
  have hbp : 0 < b ^ 2 := sq_pos_of_ne_zero hb0
  have hstrict : |inner ℝ w x| < |b| * normScale D eps x := by
    have hcs : |inner ℝ w x| ≤ ‖w‖ * ‖x‖ := abs_real_inner_le_norm w x
    have hlt_sq : (‖w‖ * ‖x‖) ^ 2 < (|b| * normScale D eps x) ^ 2 := by
      have hb2 : ‖w‖ ^ 2 * D ≤ b ^ 2 := by
        have h1 : (‖w‖ * Real.sqrt D) ^ 2 ≤ |b| ^ 2 :=
          pow_le_pow_left₀ (by positivity) hsat 2
        rw [mul_pow, Real.sq_sqrt hD.le, sq_abs] at h1
        exact h1
      rw [mul_pow, mul_pow, sq_abs, hσ2]
      have hdiv : ‖w‖ ^ 2 * ‖x‖ ^ 2 ≤ b ^ 2 * (‖x‖ ^ 2 / D) := by
        rw [mul_div_assoc', le_div_iff₀ hD]
        have : ‖w‖ ^ 2 * ‖x‖ ^ 2 * D = (‖w‖ ^ 2 * D) * ‖x‖ ^ 2 := by ring
        rw [this]
        exact mul_le_mul_of_nonneg_right hb2 (sq_nonneg ‖x‖)
      nlinarith [mul_pos hbp heps]
    have hlt : ‖w‖ * ‖x‖ < |b| * normScale D eps x := by
      nlinarith [mul_nonneg (norm_nonneg w) (norm_nonneg x),
        mul_nonneg (abs_nonneg b) hσ.le,
        sq_nonneg (|b| * normScale D eps x - ‖w‖ * ‖x‖)]
    exact lt_of_le_of_lt hcs hlt
  intro h0
  have hmul : inner ℝ w x = -(b * normScale D eps x) := by
    unfold prenormRead at h0
    have h1 : inner ℝ w x / normScale D eps x = -b := by linarith
    have h2 := (div_eq_iff hσ.ne').mp h1
    linarith
  have habs : |inner ℝ w x| = |b| * normScale D eps x := by
    rw [hmul, abs_neg, abs_mul, abs_of_pos hσ]
  linarith

/-- Exact minimum-norm apex radius `r_min = |b| √(ε D) / √(D ‖w‖² - b²)` of the hyperboloid sheet. -/
noncomputable def apexRadius (D eps : ℝ) (w : E) (b : ℝ) : ℝ :=
  |b| * Real.sqrt (eps * D) / Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)

/-- Exact unique minimum-norm apex point of the hyperboloid sheet. -/
noncomputable def apexPoint (D eps : ℝ) (w : E) (b : ℝ) : E :=
  (-(b * Real.sqrt (eps * D) / (‖w‖ * Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)))) • w

/-- Exact asymptotic cone half-angle cosine `cos θ = |b| / (‖w‖ √D)`. -/
noncomputable def asymptoticCosine (D : ℝ) (w : E) (b : ℝ) : ℝ :=
  |b| / (‖w‖ * Real.sqrt D)

/-- Exact principal normal curvature at the vertex: `κ_vertex = |b| / √(ε D (D ‖w‖² - b²))`. -/
noncomputable def vertexCurvature (D eps : ℝ) (w : E) (b : ℝ) : ℝ :=
  |b| / Real.sqrt (eps * D * (D * ‖w‖ ^ 2 - b ^ 2))

/-- Explicit meridian hyperbola parameterization along unit orthogonal direction `u ⊥ w`. -/
noncomputable def sheetPoint (D eps : ℝ) (w : E) (b : ℝ) (u : E) (s : ℝ) : E :=
  (-(b * Real.sqrt (D * eps + s ^ 2) / (‖w‖ * Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)))) • w + s • u

omit [InnerProductSpace ℝ E] in
private theorem denom_pos_of_active {D b : ℝ} {w : E}
    (hD : 0 < D) (hact : |b| < ‖w‖ * Real.sqrt D) :
    0 < D * ‖w‖ ^ 2 - b ^ 2 := by
  have h1 : |b| ^ 2 < (‖w‖ * Real.sqrt D) ^ 2 :=
    sq_lt_sq' (by linarith [abs_nonneg b]) hact
  rw [sq_abs, mul_pow, Real.sq_sqrt hD.le] at h1
  linarith

omit [InnerProductSpace ℝ E] in
private theorem norm_pos_of_active {D b : ℝ} {w : E}
    (hD : 0 < D) (hact : |b| < ‖w‖ * Real.sqrt D) :
    0 < ‖w‖ := by
  have hmul : 0 < ‖w‖ * Real.sqrt D := lt_of_le_of_lt (abs_nonneg b) hact
  exact pos_of_mul_pos_left hmul (Real.sqrt_pos.mpr hD).le

omit [InnerProductSpace ℝ E] in
theorem apexRadius_pos {D eps b : ℝ} {w : E}
    (hD : 0 < D) (heps : 0 < eps) (hb0 : b ≠ 0) (hact : |b| < ‖w‖ * Real.sqrt D) :
    0 < apexRadius D eps w b := by
  have hden : 0 < D * ‖w‖ ^ 2 - b ^ 2 := denom_pos_of_active hD hact
  unfold apexRadius
  exact div_pos (mul_pos (abs_pos.mpr hb0) (Real.sqrt_pos.mpr (mul_pos heps hD)))
    (Real.sqrt_pos.mpr hden)

theorem apexPoint_norm_eq {D eps b : ℝ} {w : E}
    (hD : 0 < D) (heps : 0 < eps) (hact : |b| < ‖w‖ * Real.sqrt D) :
    ‖apexPoint D eps w b‖ = apexRadius D eps w b := by
  have hw : 0 < ‖w‖ := norm_pos_of_active hD hact
  have hden : 0 < D * ‖w‖ ^ 2 - b ^ 2 := denom_pos_of_active hD hact
  have hsq1 : 0 < Real.sqrt (eps * D) := Real.sqrt_pos.mpr (mul_pos heps hD)
  have hsq2 : 0 < Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2) := Real.sqrt_pos.mpr hden
  unfold apexPoint apexRadius
  rw [norm_smul, Real.norm_eq_abs, abs_neg, abs_div, abs_mul, abs_mul,
    abs_of_pos hsq1, abs_of_pos hw, abs_of_pos hsq2]
  field_simp [hw.ne', hsq2.ne']

/-- Exact meridian-curve membership on the active hyperboloid sheet. -/
theorem sheetPoint_mem_boundary {D eps b : ℝ} {w u : E}
    (hD : 0 < D) (heps : 0 < eps) (hact : |b| < ‖w‖ * Real.sqrt D)
    (hu : ‖u‖ = 1) (hwu : inner ℝ w u = 0) (s : ℝ) :
    prenormRead D eps w b (sheetPoint D eps w b u s) = 0 := by
  have hw : 0 < ‖w‖ := norm_pos_of_active hD hact
  have hden : 0 < D * ‖w‖ ^ 2 - b ^ 2 := denom_pos_of_active hD hact
  have hnum : 0 < D * eps + s ^ 2 := by positivity
  set R := Real.sqrt (D * eps + s ^ 2)
  set Q := Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)
  have hR : 0 < R := Real.sqrt_pos.mpr hnum
  have hQ : 0 < Q := Real.sqrt_pos.mpr hden
  have hR2 : R ^ 2 = D * eps + s ^ 2 := Real.sq_sqrt hnum.le
  have hQ2 : Q ^ 2 = D * ‖w‖ ^ 2 - b ^ 2 := Real.sq_sqrt hden.le
  set c := -(b * R / (‖w‖ * Q))
  have hnorm_sq : ‖sheetPoint D eps w b u s‖ ^ 2 =
      (b ^ 2 * (D * eps + s ^ 2)) / (D * ‖w‖ ^ 2 - b ^ 2) + s ^ 2 := by
    change ‖c • w + s • u‖ ^ 2 = _
    rw [norm_add_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
      hu, mul_one, mul_pow, sq_abs, sq_abs, real_inner_smul_left, real_inner_smul_right, hwu]
    dsimp only [c]
    have hc2 : (-(b * R / (‖w‖ * Q))) ^ 2 * ‖w‖ ^ 2 = b ^ 2 * R ^ 2 / Q ^ 2 := by
      field_simp [hw.ne', hQ.ne']
    rw [hc2, hR2, hQ2]
    ring
  have hscale : normScale D eps (sheetPoint D eps w b u s) = ‖w‖ * R / Q := by
    unfold normScale
    have hrad : eps + ‖sheetPoint D eps w b u s‖ ^ 2 / D = (‖w‖ * R / Q) ^ 2 := by
      rw [hnorm_sq, div_pow, mul_pow, hR2, hQ2]
      field_simp [hD.ne', hden.ne']
      ring
    rw [hrad, Real.sqrt_sq (by positivity)]
  have hinner : inner ℝ w (sheetPoint D eps w b u s) = -(b * ‖w‖ * R / Q) := by
    change inner ℝ w (c • w + s • u) = _
    rw [inner_add_right, real_inner_smul_right, real_inner_smul_right,
      real_inner_self_eq_norm_sq, hwu, mul_zero, add_zero]
    dsimp only [c]
    field_simp [hw.ne', hQ.ne']
  unfold prenormRead
  rw [hinner, hscale]
  field_simp [hw.ne', hR.ne', hQ.ne']
  ring

/-- Apex membership: `apexPoint D eps w b` lies identically on the boundary. -/
theorem apexPoint_mem_boundary {D eps b : ℝ} {w : E}
    (hD : 0 < D) (heps : 0 < eps) (hact : |b| < ‖w‖ * Real.sqrt D) :
    prenormRead D eps w b (apexPoint D eps w b) = 0 := by
  have hw : 0 < ‖w‖ := norm_pos_of_active hD hact
  have hden : 0 < D * ‖w‖ ^ 2 - b ^ 2 := denom_pos_of_active hD hact
  set R := Real.sqrt (eps * D)
  set Q := Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)
  have hR : 0 < R := Real.sqrt_pos.mpr (mul_pos heps hD)
  have hQ : 0 < Q := Real.sqrt_pos.mpr hden
  have hR2 : R ^ 2 = eps * D := Real.sq_sqrt (mul_pos heps hD).le
  have hQ2 : Q ^ 2 = D * ‖w‖ ^ 2 - b ^ 2 := Real.sq_sqrt hden.le
  have hnorm_sq : ‖apexPoint D eps w b‖ ^ 2 = b ^ 2 * (eps * D) / (D * ‖w‖ ^ 2 - b ^ 2) := by
    rw [apexPoint_norm_eq hD heps hact]
    unfold apexRadius
    rw [div_pow, mul_pow, sq_abs, hR2, hQ2]
  have hscale : normScale D eps (apexPoint D eps w b) = ‖w‖ * R / Q := by
    unfold normScale
    have hrad : eps + ‖apexPoint D eps w b‖ ^ 2 / D = (‖w‖ * R / Q) ^ 2 := by
      rw [hnorm_sq, div_pow, mul_pow, hR2, hQ2]
      field_simp [hD.ne', hden.ne']
      ring
    rw [hrad, Real.sqrt_sq (by positivity)]
  have hinner : inner ℝ w (apexPoint D eps w b) = -(b * ‖w‖ * R / Q) := by
    unfold apexPoint
    rw [real_inner_smul_right, real_inner_self_eq_norm_sq]
    dsimp only [R, Q]
    field_simp [hw.ne', (Real.sqrt_pos.mpr hden).ne']
  unfold prenormRead
  rw [hinner, hscale]
  field_simp [hw.ne', hR.ne', hQ.ne']
  ring

/-- Global minimum-norm vertex bound on the active hyperboloid sheet. -/
theorem apexRadius_le_norm_of_boundary {D eps b : ℝ} {w : E}
    (hD : 0 < D) (heps : 0 < eps) (hact : |b| < ‖w‖ * Real.sqrt D)
    {x : E} (hx : prenormRead D eps w b x = 0) :
    apexRadius D eps w b ≤ ‖x‖ := by
  have hden : 0 < D * ‖w‖ ^ 2 - b ^ 2 := denom_pos_of_active hD hact
  have hsq := ((prenormRead_zero_iff_quadric hD heps w b x).mp hx).2
  have hcs : (inner ℝ w x) ^ 2 ≤ ‖w‖ ^ 2 * ‖x‖ ^ 2 := by
    have h1 := abs_real_inner_le_norm w x
    have h2 := pow_le_pow_left₀ (abs_nonneg _) h1 2
    rwa [sq_abs, mul_pow] at h2
  have hineq : b ^ 2 * (eps + ‖x‖ ^ 2 / D) ≤ ‖w‖ ^ 2 * ‖x‖ ^ 2 := by linarith
  have hmul : b ^ 2 * (eps * D) ≤ (D * ‖w‖ ^ 2 - b ^ 2) * ‖x‖ ^ 2 := by
    have hD_ineq := mul_le_mul_of_nonneg_left hineq hD.le
    have hlhs : D * (b ^ 2 * (eps + ‖x‖ ^ 2 / D)) = b ^ 2 * (eps * D) + b ^ 2 * ‖x‖ ^ 2 := by
      field_simp [hD.ne']
    linarith
  have hrad_sq : (apexRadius D eps w b) ^ 2 ≤ ‖x‖ ^ 2 := by
    unfold apexRadius
    rw [div_pow, mul_pow, sq_abs, Real.sq_sqrt (mul_pos heps hD).le, Real.sq_sqrt hden.le]
    exact (div_le_iff₀ hden).mpr (by linarith)
  have hrnn : 0 ≤ apexRadius D eps w b := by
    unfold apexRadius
    exact div_nonneg (mul_nonneg (abs_nonneg b) (Real.sqrt_nonneg _)) (Real.sqrt_nonneg _)
  nlinarith [norm_nonneg x, sq_nonneg (‖x‖ - apexRadius D eps w b)]

/-- Unique minimum-norm boundary point theorem: `‖x‖ = apexRadius ↔ x = apexPoint`. -/
theorem apexPoint_unique_min_norm {D eps b : ℝ} {w : E}
    (hD : 0 < D) (heps : 0 < eps) (hact : |b| < ‖w‖ * Real.sqrt D)
    {x : E} (hx : prenormRead D eps w b x = 0) :
    ‖x‖ = apexRadius D eps w b ↔ x = apexPoint D eps w b := by
  constructor
  · intro hnorm
    have hw : 0 < ‖w‖ := norm_pos_of_active hD hact
    have hden : 0 < D * ‖w‖ ^ 2 - b ^ 2 := denom_pos_of_active hD hact
    set R := Real.sqrt (eps * D)
    set Q := Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)
    have hR : 0 < R := Real.sqrt_pos.mpr (mul_pos heps hD)
    have hQ : 0 < Q := Real.sqrt_pos.mpr hden
    have hR2 : R ^ 2 = eps * D := Real.sq_sqrt (mul_pos heps hD).le
    have hQ2 : Q ^ 2 = D * ‖w‖ ^ 2 - b ^ 2 := Real.sq_sqrt hden.le
    have hx_sq : ‖x‖ ^ 2 = b ^ 2 * (eps * D) / (D * ‖w‖ ^ 2 - b ^ 2) := by
      rw [hnorm]
      unfold apexRadius
      rw [div_pow, mul_pow, sq_abs, hR2, hQ2]
    have hscale : normScale D eps x = ‖w‖ * R / Q := by
      unfold normScale
      have hrad : eps + ‖x‖ ^ 2 / D = (‖w‖ * R / Q) ^ 2 := by
        rw [hx_sq, div_pow, mul_pow, hR2, hQ2]
        field_simp [hD.ne', hden.ne']
        ring
      rw [hrad, Real.sqrt_sq (by positivity)]
    have hσ : 0 < normScale D eps x := normScale_pos hD heps x
    have hinner : inner ℝ w x = -(b * ‖w‖ * R / Q) := by
      unfold prenormRead at hx
      have h1 : inner ℝ w x / normScale D eps x = -b := by linarith
      have h2 := (div_eq_iff hσ.ne').mp h1
      rw [hscale] at h2
      rw [h2]
      ring
    have hdiff_sq : ‖x - apexPoint D eps w b‖ ^ 2 = 0 := by
      rw [norm_sub_sq_real, apexPoint_norm_eq hD heps hact]
      have hap_sq : (apexRadius D eps w b) ^ 2 = b ^ 2 * (eps * D) / (D * ‖w‖ ^ 2 - b ^ 2) := by
        unfold apexRadius
        rw [div_pow, mul_pow, sq_abs, hR2, hQ2]
      have hcross : inner ℝ x (apexPoint D eps w b) =
          b ^ 2 * (eps * D) / (D * ‖w‖ ^ 2 - b ^ 2) := by
        unfold apexPoint
        rw [real_inner_smul_right, real_inner_comm, hinner]
        have : -(b * R / (‖w‖ * Q)) * -(b * ‖w‖ * R / Q) = b ^ 2 * R ^ 2 / Q ^ 2 := by
          field_simp [hw.ne', hQ.ne']
        rw [this, hR2, hQ2]
      rw [hx_sq, hap_sq, hcross]
      ring
    exact sub_eq_zero.mp (norm_eq_zero.mp (sq_eq_zero_iff.mp hdiff_sq))
  · rintro rfl
    exact apexPoint_norm_eq hD heps hact

/-- Strict asymptotic cone enclosure on the active hyperboloid sheet. -/
theorem boundary_cosine_gt_asymptotic_cone {D eps b : ℝ} {w : E}
    (hD : 0 < D) (heps : 0 < eps) (hb0 : b ≠ 0) (hact : |b| < ‖w‖ * Real.sqrt D)
    {x : E} (hx : prenormRead D eps w b x = 0) :
    0 < ‖x‖ ∧ asymptoticCosine D w b < |inner ℝ w x| / (‖w‖ * ‖x‖) := by
  have hw : 0 < ‖w‖ := norm_pos_of_active hD hact
  have hnorm_pos : 0 < ‖x‖ :=
    lt_of_lt_of_le (apexRadius_pos hD heps hb0 hact) (apexRadius_le_norm_of_boundary hD heps hact hx)
  refine ⟨hnorm_pos, ?_⟩
  have hsq := ((prenormRead_zero_iff_quadric hD heps w b x).mp hx).2
  have hlt_sq : (asymptoticCosine D w b) ^ 2 < (|inner ℝ w x| / (‖w‖ * ‖x‖)) ^ 2 := by
    unfold asymptoticCosine
    rw [div_pow, div_pow, mul_pow, mul_pow, sq_abs, sq_abs, Real.sq_sqrt hD.le, hsq]
    have hden1 : 0 < ‖w‖ ^ 2 * D := by positivity
    have hden2 : 0 < ‖w‖ ^ 2 * ‖x‖ ^ 2 := by positivity
    rw [div_lt_div_iff₀ hden1 hden2]
    have hlhs : b ^ 2 * (eps + ‖x‖ ^ 2 / D) * (‖w‖ ^ 2 * D) =
        b ^ 2 * eps * ‖w‖ ^ 2 * D + b ^ 2 * (‖w‖ ^ 2 * ‖x‖ ^ 2) := by
      field_simp [hD.ne']
    have hb2 : 0 < b ^ 2 := sq_pos_of_ne_zero hb0
    nlinarith [mul_pos (mul_pos (mul_pos hb2 heps) (pow_pos hw 2)) hD]
  have hnn1 : 0 ≤ asymptoticCosine D w b := by unfold asymptoticCosine; positivity
  have hnn2 : 0 ≤ |inner ℝ w x| / (‖w‖ * ‖x‖) := by positivity
  nlinarith [sq_nonneg (|inner ℝ w x| / (‖w‖ * ‖x‖) - asymptoticCosine D w b)]

/-- Exact asymptotic cone limit as `s → ∞` along any meridian curve `sheetPoint`. -/
theorem boundary_cosine_tendsto_asymptotic_cone {D eps b : ℝ} {w u : E}
    (hD : 0 < D) (heps : 0 < eps) (hact : |b| < ‖w‖ * Real.sqrt D)
    (hu : ‖u‖ = 1) (hwu : inner ℝ w u = 0) :
    Filter.Tendsto
      (fun s : ℝ => |inner ℝ w (sheetPoint D eps w b u s)| /
        (‖w‖ * ‖sheetPoint D eps w b u s‖))
      Filter.atTop (nhds (asymptoticCosine D w b)) := by
  have hw : 0 < ‖w‖ := norm_pos_of_active hD hact
  have hden : 0 < D * ‖w‖ ^ 2 - b ^ 2 := denom_pos_of_active hD hact
  have hsq_eq : ∀ s : ℝ, 0 < s →
      (|inner ℝ w (sheetPoint D eps w b u s)| / (‖w‖ * ‖sheetPoint D eps w b u s‖)) ^ 2 =
        (b ^ 2 * (D * eps * (s ^ 2)⁻¹ + 1)) / (b ^ 2 * D * eps * (s ^ 2)⁻¹ + D * ‖w‖ ^ 2) := by
    intro s hs
    have hmem := sheetPoint_mem_boundary hD heps hact hu hwu s
    have hq := ((prenormRead_zero_iff_quadric hD heps w b (sheetPoint D eps w b u s)).mp hmem).2
    have hnorm_sq : ‖sheetPoint D eps w b u s‖ ^ 2 =
        (b ^ 2 * D * eps + D * ‖w‖ ^ 2 * s ^ 2) / (D * ‖w‖ ^ 2 - b ^ 2) := by
      unfold sheetPoint
      rw [norm_add_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
        hu, mul_one, mul_pow, sq_abs, sq_abs, real_inner_smul_left, real_inner_smul_right, hwu]
      have hnum : 0 ≤ D * eps + s ^ 2 := by positivity
      have h1 : (-(b * Real.sqrt (D * eps + s ^ 2) /
            (‖w‖ * Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)))) ^ 2 * ‖w‖ ^ 2 =
          b ^ 2 * (D * eps + s ^ 2) / (D * ‖w‖ ^ 2 - b ^ 2) := by
        rw [neg_sq, div_pow, mul_pow, mul_pow,
          Real.sq_sqrt hnum, Real.sq_sqrt hden.le]
        field_simp [hw.ne', hden.ne']
      rw [h1]
      field_simp [hden.ne']
      ring
    have hinner_sq : (inner ℝ w (sheetPoint D eps w b u s)) ^ 2 =
        b ^ 2 * ‖w‖ ^ 2 * (D * eps + s ^ 2) / (D * ‖w‖ ^ 2 - b ^ 2) := by
      rw [hq, hnorm_sq]
      field_simp [hD.ne', hden.ne']
      ring
    have hs2 : s ^ 2 ≠ 0 := (pow_pos hs 2).ne'
    have hnorm_pos : 0 < b ^ 2 * D * eps + D * ‖w‖ ^ 2 * s ^ 2 := by positivity
    rw [div_pow, mul_pow, sq_abs, hinner_sq, hnorm_sq]
    have hstep1 :
        (b ^ 2 * ‖w‖ ^ 2 * (D * eps + s ^ 2) / (D * ‖w‖ ^ 2 - b ^ 2)) /
          (‖w‖ ^ 2 * ((b ^ 2 * D * eps + D * ‖w‖ ^ 2 * s ^ 2) / (D * ‖w‖ ^ 2 - b ^ 2))) =
        (b ^ 2 * (D * eps + s ^ 2)) / (b ^ 2 * D * eps + D * ‖w‖ ^ 2 * s ^ 2) := by
      have hden' : ‖w‖ ^ 2 * D - b ^ 2 ≠ 0 := by linarith
      field_simp [hw.ne', hden.ne', hden', hnorm_pos.ne']
    rw [hstep1]
    field_simp [hs2, hnorm_pos.ne']
  have hlim_inv : Filter.Tendsto (fun s : ℝ => (s ^ 2)⁻¹) Filter.atTop (nhds 0) :=
    Filter.Tendsto.inv_tendsto_atTop (Filter.tendsto_pow_atTop (by norm_num : 2 ≠ 0))
  have hlim_sq : Filter.Tendsto
      (fun s : ℝ => (b ^ 2 * (D * eps * (s ^ 2)⁻¹ + 1)) /
        (b ^ 2 * D * eps * (s ^ 2)⁻¹ + D * ‖w‖ ^ 2))
      Filter.atTop (nhds (b ^ 2 / (D * ‖w‖ ^ 2))) := by
    have hnum : Filter.Tendsto (fun s : ℝ => b ^ 2 * (D * eps * (s ^ 2)⁻¹ + 1))
        Filter.atTop (nhds (b ^ 2 * (D * eps * 0 + 1))) :=
      Filter.Tendsto.const_mul (b ^ 2)
        ((Filter.Tendsto.const_mul (D * eps) hlim_inv).add tendsto_const_nhds)
    have hden_lim : Filter.Tendsto (fun s : ℝ => b ^ 2 * D * eps * (s ^ 2)⁻¹ + D * ‖w‖ ^ 2)
        Filter.atTop (nhds (b ^ 2 * D * eps * 0 + D * ‖w‖ ^ 2)) :=
      (Filter.Tendsto.const_mul (b ^ 2 * D * eps) hlim_inv).add tendsto_const_nhds
    have hdiv := hnum.div hden_lim (by
      have : 0 < D * ‖w‖ ^ 2 := mul_pos hD (pow_pos hw 2)
      linarith)
    have hdiv' : Filter.Tendsto
        (fun s : ℝ => (b ^ 2 * (D * eps * (s ^ 2)⁻¹ + 1)) /
          (b ^ 2 * D * eps * (s ^ 2)⁻¹ + D * ‖w‖ ^ 2))
        Filter.atTop (nhds ((b ^ 2 * (D * eps * 0 + 1)) / (b ^ 2 * D * eps * 0 + D * ‖w‖ ^ 2))) :=
      hdiv
    simpa only [mul_zero, zero_add, mul_one] using hdiv'
  have hlim_sqrt : Filter.Tendsto
      (fun s : ℝ => Real.sqrt ((b ^ 2 * (D * eps * (s ^ 2)⁻¹ + 1)) /
        (b ^ 2 * D * eps * (s ^ 2)⁻¹ + D * ‖w‖ ^ 2)))
      Filter.atTop (nhds (asymptoticCosine D w b)) := by
    have hgoal : Real.sqrt (b ^ 2 / (D * ‖w‖ ^ 2)) = asymptoticCosine D w b := by
      unfold asymptoticCosine
      rw [Real.sqrt_div (sq_nonneg b), Real.sqrt_sq_eq_abs,
        Real.sqrt_mul hD.le, Real.sqrt_sq hw.le, mul_comm (Real.sqrt D) ‖w‖]
    rw [← hgoal]
    exact (Real.continuous_sqrt.tendsto _).comp hlim_sq
  refine Filter.Tendsto.congr' ?_ hlim_sqrt
  filter_upwards [Filter.eventually_gt_atTop (0 : ℝ)] with s hs
  rw [← hsq_eq s hs, Real.sqrt_sq (by positivity)]

/-- Exact axial deflection identity along any meridian curve `sheetPoint`. -/
theorem sheetPoint_axial_deflection_eq {D eps b : ℝ} {w u : E}
    (hD : 0 < D) (heps : 0 < eps) (hact : |b| < ‖w‖ * Real.sqrt D)
    (hwu : inner ℝ w u = 0) (s : ℝ) :
    |inner ℝ (‖w‖⁻¹ • w) (sheetPoint D eps w b u s)| - apexRadius D eps w b =
      (vertexCurvature D eps w b / (1 + Real.sqrt (1 + s ^ 2 / (D * eps)))) * s ^ 2 := by
  have hw : 0 < ‖w‖ := norm_pos_of_active hD hact
  have hden : 0 < D * ‖w‖ ^ 2 - b ^ 2 := denom_pos_of_active hD hact
  have hDe : 0 < D * eps := mul_pos hD heps
  have heD : 0 < eps * D := mul_pos heps hD
  have hrad : 0 < D * eps + s ^ 2 := by positivity
  have h1s : 0 < 1 + s ^ 2 / (D * eps) := by positivity
  have hsqrt_rel : Real.sqrt (D * eps + s ^ 2) =
      Real.sqrt (eps * D) * Real.sqrt (1 + s ^ 2 / (D * eps)) := by
    rw [← Real.sqrt_mul heD.le]
    congr 1
    field_simp [hD.ne', heps.ne']
  have hax : |inner ℝ (‖w‖⁻¹ • w) (sheetPoint D eps w b u s)| =
      |b| * Real.sqrt (D * eps + s ^ 2) / Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2) := by
    unfold sheetPoint
    rw [inner_add_right, real_inner_smul_left, real_inner_smul_left,
      real_inner_smul_right, real_inner_smul_right, real_inner_self_eq_norm_sq, hwu,
      mul_zero, mul_zero, add_zero]
    have hsimpl : ‖w‖⁻¹ * (-(b * Real.sqrt (D * eps + s ^ 2) /
          (‖w‖ * Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2))) * ‖w‖ ^ 2) =
        -(b * Real.sqrt (D * eps + s ^ 2) / Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)) := by
      field_simp [hw.ne', (Real.sqrt_pos.mpr hden).ne']
    rw [hsimpl, abs_neg, abs_div, abs_mul,
      abs_of_pos (Real.sqrt_pos.mpr hrad), abs_of_pos (Real.sqrt_pos.mpr hden)]
  rw [hax, hsqrt_rel]
  unfold apexRadius vertexCurvature
  have hden1 : 0 < 1 + Real.sqrt (1 + s ^ 2 / (D * eps)) := by positivity
  have hconj : (Real.sqrt (1 + s ^ 2 / (D * eps)) - 1) * (1 + Real.sqrt (1 + s ^ 2 / (D * eps))) =
      s ^ 2 / (D * eps) := by
    have : (Real.sqrt (1 + s ^ 2 / (D * eps)) - 1) * (1 + Real.sqrt (1 + s ^ 2 / (D * eps))) =
        (Real.sqrt (1 + s ^ 2 / (D * eps))) ^ 2 - 1 := by ring
    rw [this, Real.sq_sqrt h1s.le]
    ring
  have hcurv : Real.sqrt (eps * D * (D * ‖w‖ ^ 2 - b ^ 2)) =
      Real.sqrt (eps * D) * Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2) :=
    Real.sqrt_mul heD.le _
  rw [hcurv]
  have hQ : Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2) ≠ 0 := (Real.sqrt_pos.mpr hden).ne'
  have hR : Real.sqrt (eps * D) ≠ 0 := (Real.sqrt_pos.mpr heD).ne'
  have hR2 : (Real.sqrt (eps * D)) ^ 2 = eps * D := Real.sq_sqrt heD.le
  have hdiff : Real.sqrt (1 + s ^ 2 / (D * eps)) - 1 =
      (s ^ 2 / (D * eps)) / (1 + Real.sqrt (1 + s ^ 2 / (D * eps))) :=
    eq_div_of_mul_eq hden1.ne' hconj
  calc |b| * (Real.sqrt (eps * D) * Real.sqrt (1 + s ^ 2 / (D * eps))) /
          Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2) -
        |b| * Real.sqrt (eps * D) / Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)
      = (|b| * Real.sqrt (eps * D) / Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)) *
          (Real.sqrt (1 + s ^ 2 / (D * eps)) - 1) := by ring
    _ = (|b| * Real.sqrt (eps * D) / Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)) *
          ((s ^ 2 / (D * eps)) / (1 + Real.sqrt (1 + s ^ 2 / (D * eps)))) := by rw [hdiff]
    _ = (|b| / (Real.sqrt (eps * D) * Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)) /
          (1 + Real.sqrt (1 + s ^ 2 / (D * eps)))) * s ^ 2 := by
        field_simp [hQ, hR, hden1.ne', hD.ne', heps.ne']
        rw [hR2]
        ring

/-- Global osculating-paraboloid upper bound at the hyperboloid vertex. -/
theorem sheetPoint_osculating_paraboloid_le {D eps b : ℝ} {w u : E}
    (hD : 0 < D) (heps : 0 < eps) (hact : |b| < ‖w‖ * Real.sqrt D)
    (hwu : inner ℝ w u = 0) (s : ℝ) :
    0 ≤ |inner ℝ (‖w‖⁻¹ • w) (sheetPoint D eps w b u s)| - apexRadius D eps w b ∧
      |inner ℝ (‖w‖⁻¹ • w) (sheetPoint D eps w b u s)| - apexRadius D eps w b ≤
        (vertexCurvature D eps w b / 2) * s ^ 2 := by
  rw [sheetPoint_axial_deflection_eq hD heps hact hwu s]
  have hcurv_nn : 0 ≤ vertexCurvature D eps w b := by unfold vertexCurvature; positivity
  have hge1 : 1 ≤ Real.sqrt (1 + s ^ 2 / (D * eps)) := by
    calc (1 : ℝ) = Real.sqrt 1 := Real.sqrt_one.symm
      _ ≤ Real.sqrt (1 + s ^ 2 / (D * eps)) :=
        Real.sqrt_le_sqrt (le_add_of_nonneg_right (div_nonneg (sq_nonneg s) (mul_pos hD heps).le))
  have hge2 : (2 : ℝ) ≤ 1 + Real.sqrt (1 + s ^ 2 / (D * eps)) := by linarith
  constructor
  · positivity
  · exact mul_le_mul_of_nonneg_right
      (div_le_div_of_nonneg_left hcurv_nn (by norm_num) hge2) (sq_nonneg s)

/-- Exact second-order vertex normal curvature limit as `s → 0`. -/
theorem sheetPoint_vertex_curvature_tendsto {D eps b : ℝ} {w u : E}
    (hD : 0 < D) (heps : 0 < eps) (hact : |b| < ‖w‖ * Real.sqrt D)
    (hwu : inner ℝ w u = 0) :
    Filter.Tendsto
      (fun s : ℝ => (|inner ℝ (‖w‖⁻¹ • w) (sheetPoint D eps w b u s)| - apexRadius D eps w b) / s ^ 2)
      (nhdsWithin 0 {0}ᶜ) (nhds (vertexCurvature D eps w b / 2)) := by
  have hcont : Filter.Tendsto
      (fun s : ℝ => vertexCurvature D eps w b / (1 + Real.sqrt (1 + s ^ 2 / (D * eps))))
      (nhds 0) (nhds (vertexCurvature D eps w b / 2)) := by
    have hinner : Filter.Tendsto (fun s : ℝ => 1 + s ^ 2 / (D * eps)) (nhds 0) (nhds 1) := by
      have h0 : Filter.Tendsto (fun s : ℝ => 1 + s ^ 2 / (D * eps)) (nhds 0)
          (nhds (1 + (0 : ℝ) ^ 2 / (D * eps))) :=
        (tendsto_const_nhds (x := (1 : ℝ))).add
          (((continuous_pow 2 : Continuous fun x : ℝ => x ^ 2).tendsto 0).div_const (D * eps))
      simpa using h0
    have hsqrt : Filter.Tendsto (fun s : ℝ => 1 + Real.sqrt (1 + s ^ 2 / (D * eps)))
        (nhds 0) (nhds 2) := by
      have h1 : Filter.Tendsto (fun s : ℝ => 1 + Real.sqrt (1 + s ^ 2 / (D * eps)))
          (nhds 0) (nhds (1 + Real.sqrt 1)) :=
        (tendsto_const_nhds (x := (1 : ℝ))).add ((Real.continuous_sqrt.tendsto 1).comp hinner)
      simpa [Real.sqrt_one, one_add_one_eq_two] using h1
    exact tendsto_const_nhds.div hsqrt (by norm_num)
  refine Filter.Tendsto.congr' ?_ (hcont.mono_left nhdsWithin_le_nhds)
  filter_upwards [self_mem_nhdsWithin] with s hs
  have hs0 : s ≠ 0 := Set.mem_compl_singleton_iff.mp hs
  rw [sheetPoint_axial_deflection_eq hD heps hact hwu s,
    mul_div_cancel_right₀ _ (pow_ne_zero 2 hs0)]

omit [InnerProductSpace ℝ E] in
/-- Strict monotonicity of apex radius, vertex curvature, and asymptotic cone cosine in `|b|`. -/
theorem hyperboloid_invariants_strictMono_abs_bias {D eps b₁ b₂ : ℝ} {w : E}
    (hD : 0 < D) (heps : 0 < eps)
    (hb1 : b₁ ≠ 0) (hlt : |b₁| < |b₂|) (hact2 : |b₂| < ‖w‖ * Real.sqrt D) :
    apexRadius D eps w b₁ < apexRadius D eps w b₂ ∧
      vertexCurvature D eps w b₁ < vertexCurvature D eps w b₂ ∧
      asymptoticCosine D w b₁ < asymptoticCosine D w b₂ := by
  have hw : 0 < ‖w‖ := norm_pos_of_active hD hact2
  have hact1 : |b₁| < ‖w‖ * Real.sqrt D := lt_trans hlt hact2
  have hden2 : 0 < D * ‖w‖ ^ 2 - b₂ ^ 2 := denom_pos_of_active hD hact2
  have hden1 : 0 < D * ‖w‖ ^ 2 - b₁ ^ 2 := denom_pos_of_active hD hact1
  have hb_sq : b₁ ^ 2 < b₂ ^ 2 := by
    have h1 : |b₁| ^ 2 < |b₂| ^ 2 := sq_lt_sq' (by linarith [abs_nonneg b₁]) hlt
    rwa [sq_abs, sq_abs] at h1
  have hden_lt : D * ‖w‖ ^ 2 - b₂ ^ 2 < D * ‖w‖ ^ 2 - b₁ ^ 2 := by linarith
  have hsqrt_den : Real.sqrt (D * ‖w‖ ^ 2 - b₂ ^ 2) < Real.sqrt (D * ‖w‖ ^ 2 - b₁ ^ 2) :=
    Real.sqrt_lt_sqrt hden2.le hden_lt
  have hR : 0 < Real.sqrt (eps * D) := Real.sqrt_pos.mpr (mul_pos heps hD)
  refine ⟨?_, ?_, ?_⟩
  · unfold apexRadius
    have hnum_lt : |b₁| * Real.sqrt (eps * D) < |b₂| * Real.sqrt (eps * D) :=
      mul_lt_mul_of_pos_right hlt hR
    calc |b₁| * Real.sqrt (eps * D) / Real.sqrt (D * ‖w‖ ^ 2 - b₁ ^ 2)
        < |b₂| * Real.sqrt (eps * D) / Real.sqrt (D * ‖w‖ ^ 2 - b₁ ^ 2) :=
          div_lt_div_of_pos_right hnum_lt (Real.sqrt_pos.mpr hden1)
      _ < |b₂| * Real.sqrt (eps * D) / Real.sqrt (D * ‖w‖ ^ 2 - b₂ ^ 2) :=
          div_lt_div_of_pos_left (mul_pos (lt_trans (abs_pos.mpr hb1) hlt) hR)
            (Real.sqrt_pos.mpr hden2) hsqrt_den
  · unfold vertexCurvature
    have hcurv_den : Real.sqrt (eps * D * (D * ‖w‖ ^ 2 - b₂ ^ 2)) <
        Real.sqrt (eps * D * (D * ‖w‖ ^ 2 - b₁ ^ 2)) :=
      Real.sqrt_lt_sqrt (by positivity) (mul_lt_mul_of_pos_left hden_lt (mul_pos heps hD))
    calc |b₁| / Real.sqrt (eps * D * (D * ‖w‖ ^ 2 - b₁ ^ 2))
        < |b₂| / Real.sqrt (eps * D * (D * ‖w‖ ^ 2 - b₁ ^ 2)) :=
          div_lt_div_of_pos_right hlt (Real.sqrt_pos.mpr (by positivity))
      _ < |b₂| / Real.sqrt (eps * D * (D * ‖w‖ ^ 2 - b₂ ^ 2)) :=
          div_lt_div_of_pos_left (lt_trans (abs_pos.mpr hb1) hlt)
            (Real.sqrt_pos.mpr (by positivity)) hcurv_den
  · unfold asymptoticCosine
    exact div_lt_div_of_pos_right hlt (mul_pos hw (Real.sqrt_pos.mpr hD))

/-- Complete 3-regime conic classification trichotomy for Pre-Norm boundaries. -/
theorem prenormRead_boundary_trichotomy {D eps : ℝ} (w : E)
    (hD : 0 < D) (heps : 0 < eps) (b : ℝ) :
    (b = 0 ∧ {x : E | prenormRead D eps w b x = 0} = {x : E | inner ℝ w x = 0}) ∨
    (b ≠ 0 ∧ |b| < ‖w‖ * Real.sqrt D ∧
      prenormRead D eps w b (apexPoint D eps w b) = 0 ∧
      0 < apexRadius D eps w b ∧
      ∀ x : E, prenormRead D eps w b x = 0 →
        apexRadius D eps w b ≤ ‖x‖ ∧
        (‖x‖ = apexRadius D eps w b ↔ x = apexPoint D eps w b) ∧
        asymptoticCosine D w b < |inner ℝ w x| / (‖w‖ * ‖x‖)) ∨
    (b ≠ 0 ∧ ‖w‖ * Real.sqrt D ≤ |b| ∧
      {x : E | prenormRead D eps w b x = 0} = ∅) := by
  by_cases hb0 : b = 0
  · left
    exact ⟨hb0, (prenormRead_boundary_eq_hyperplane_iff hD heps w b).mpr hb0⟩
  · by_cases hact : |b| < ‖w‖ * Real.sqrt D
    · right; left
      refine ⟨hb0, hact, apexPoint_mem_boundary hD heps hact,
        apexRadius_pos hD heps hb0 hact, fun x hx => ?_⟩
      exact ⟨apexRadius_le_norm_of_boundary hD heps hact hx,
        apexPoint_unique_min_norm hD heps hact hx,
        (boundary_cosine_gt_asymptotic_cone hD heps hb0 hact hx).2⟩
    · right; right
      have hsat : ‖w‖ * Real.sqrt D ≤ |b| := not_lt.mp hact
      refine ⟨hb0, hsat, ?_⟩
      ext x
      simp only [Set.mem_setOf_eq, Set.mem_empty_iff_false, iff_false]
      exact prenormRead_ne_zero_of_saturated hD heps hb0 hsat x

/-- Pre-Norm router/classifier score `b_i + ⟨W_i, ν(x)⟩`. -/
noncomputable def normRouterScore {ι : Type*} (D eps : ℝ) (W : ι → E) (b : ι → ℝ) (i : ι) (x : E) : ℝ :=
  b i + inner ℝ (W i) (normVec D eps x)

/-- Pairwise decision boundary `{x | r_i(x) = r_j(x)}` of a Pre-Norm router/classifier. -/
def NormRouterBoundary {ι : Type*} (D eps : ℝ) (W : ι → E) (b : ι → ℝ) (i j : ι) : Set E :=
  {x : E | normRouterScore D eps W b i x = normRouterScore D eps W b j x}

theorem normRouterBoundary_eq_prenormRead_zero {ι : Type*} (D eps : ℝ) (W : ι → E) (b : ι → ℝ)
    (i j : ι) :
    NormRouterBoundary D eps W b i j =
      {x : E | prenormRead D eps (W i - W j) (b i - b j) x = 0} := by
  ext x
  simp only [NormRouterBoundary, Set.mem_setOf_eq, normRouterScore, prenormRead, normVec,
    inner_sub_left, real_inner_smul_right, div_eq_mul_inv]
  constructor <;> intro h <;> linarith

theorem normRouterBoundary_flat_iff {ι : Type*} {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (W : ι → E) (b : ι → ℝ) (i j : ι) :
    NormRouterBoundary D eps W b i j = {x : E | inner ℝ (W i - W j) x = 0} ↔ b i = b j := by
  rw [normRouterBoundary_eq_prenormRead_zero,
    prenormRead_boundary_eq_hyperplane_iff hD heps (W i - W j) (b i - b j), sub_eq_zero]

theorem normRouterBoundary_hyperboloid_apex {ι : Type*} {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (W : ι → E) (b : ι → ℝ) {i j : ι}
    (hb : b i ≠ b j) (hact : |b i - b j| < ‖W i - W j‖ * Real.sqrt D) :
    apexPoint D eps (W i - W j) (b i - b j) ∈ NormRouterBoundary D eps W b i j ∧
      0 < apexRadius D eps (W i - W j) (b i - b j) ∧
      ∀ x ∈ NormRouterBoundary D eps W b i j,
        apexRadius D eps (W i - W j) (b i - b j) ≤ ‖x‖ ∧
        (‖x‖ = apexRadius D eps (W i - W j) (b i - b j) ↔
          x = apexPoint D eps (W i - W j) (b i - b j)) ∧
        asymptoticCosine D (W i - W j) (b i - b j) <
          |inner ℝ (W i - W j) x| / (‖W i - W j‖ * ‖x‖) := by
  have hb0 : b i - b j ≠ 0 := sub_ne_zero.mpr hb
  rw [normRouterBoundary_eq_prenormRead_zero]
  refine ⟨apexPoint_mem_boundary hD heps hact, apexRadius_pos hD heps hb0 hact, fun x hx => ?_⟩
  exact ⟨apexRadius_le_norm_of_boundary hD heps hact hx,
    apexPoint_unique_min_norm hD heps hact hx,
    (boundary_cosine_gt_asymptotic_cone hD heps hb0 hact hx).2⟩

theorem normRouterBoundary_empty_of_bias_capture {ι : Type*} {D eps : ℝ} (hD : 0 < D)
    (heps : 0 < eps) (W : ι → E) (b : ι → ℝ) {i j : ι}
    (hb : b i ≠ b j) (hsat : ‖W i - W j‖ * Real.sqrt D ≤ |b i - b j|) :
    NormRouterBoundary D eps W b i j = ∅ := by
  rw [normRouterBoundary_eq_prenormRead_zero]
  ext x
  simp only [Set.mem_setOf_eq, Set.mem_empty_iff_false, iff_false]
  exact prenormRead_ne_zero_of_saturated hD heps (sub_ne_zero.mpr hb) hsat x

omit [InnerProductSpace ℝ E] in
theorem normRouterBoundary_curvature_strictMono_in_bias_gap {ι : Type*} {D eps : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (W : ι → E) (b₁ b₂ : ι → ℝ) {i j : ι}
    (hb1 : b₁ i ≠ b₁ j) (hlt : |b₁ i - b₁ j| < |b₂ i - b₂ j|)
    (hact2 : |b₂ i - b₂ j| < ‖W i - W j‖ * Real.sqrt D) :
    apexRadius D eps (W i - W j) (b₁ i - b₁ j) < apexRadius D eps (W i - W j) (b₂ i - b₂ j) ∧
      vertexCurvature D eps (W i - W j) (b₁ i - b₁ j) <
        vertexCurvature D eps (W i - W j) (b₂ i - b₂ j) ∧
      asymptoticCosine D (W i - W j) (b₁ i - b₁ j) <
        asymptoticCosine D (W i - W j) (b₂ i - b₂ j) :=
  hyperboloid_invariants_strictMono_abs_bias hD heps (sub_ne_zero.mpr hb1) hlt hact2

end HyperboloidCurvature

/-! ## Section 2: Residual Depth Dynamics, Angular Inertia & Multi-Layer Cancellation -/

section ResidualDepthDynamics

variable {E : Type*}

/-- Exact telescoping cumulative drift of an `L`-step residual stream. -/
theorem residual_drift_le_sum [NormedAddCommGroup E] (x u : ℕ → E) (B : ℕ → ℝ) (L : ℕ)
    (hstep : ∀ ℓ, x (ℓ + 1) = x ℓ + u ℓ) (hb : ∀ ℓ, ‖u ℓ‖ ≤ B ℓ) :
    ‖x L - x 0‖ ≤ ∑ ℓ ∈ range L, B ℓ := by
  induction L with
  | zero => simp
  | succ n ih =>
    rw [sum_range_succ, hstep n]
    calc ‖x n + u n - x 0‖ = ‖(x n - x 0) + u n‖ := by congr 1; abel
      _ ≤ ‖x n - x 0‖ + ‖u n‖ := norm_add_le _ _
      _ ≤ (∑ ℓ ∈ range n, B ℓ) + B n := add_le_add ih (hb n)

/-- Exact cumulative residual norm envelope `‖x 0‖ - ∑ B_ℓ ≤ ‖x L‖ ≤ ‖x 0‖ + ∑ B_ℓ`. -/
theorem residual_norm_envelope [NormedAddCommGroup E] (x u : ℕ → E) (B : ℕ → ℝ) (L : ℕ)
    (hstep : ∀ ℓ, x (ℓ + 1) = x ℓ + u ℓ) (hb : ∀ ℓ, ‖u ℓ‖ ≤ B ℓ) :
    ‖x L‖ ≤ ‖x 0‖ + ∑ ℓ ∈ range L, B ℓ ∧ ‖x 0‖ - ∑ ℓ ∈ range L, B ℓ ≤ ‖x L‖ := by
  have hdrift := residual_drift_le_sum x u B L hstep hb
  have hup : ‖x L‖ - ‖x 0‖ ≤ ‖x L - x 0‖ := norm_sub_norm_le (x L) (x 0)
  have hlo : ‖x 0‖ - ‖x L‖ ≤ ‖x L - x 0‖ := by
    simpa only [norm_sub_rev (x L) (x 0)] using norm_sub_norm_le (x 0) (x L)
  exact ⟨by linarith, by linarith⟩

variable [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Linear readout logit `⟨a_k, ν⟩ + c_k`. -/
def logit {K : Type*} (a : K → E) (c : K → ℝ) (k : K) (ν : E) : ℝ :=
  inner ℝ (a k) ν + c k

/-- Pairwise readout margin `logit_s(ν) - logit_j(ν)`. -/
def margin {K : Type*} (a : K → E) (c : K → ℝ) (s j : K) (ν : E) : ℝ :=
  logit a c s ν - logit a c j ν

/-- Strict greedy readout cell `G_k`. -/
def StrictGreedyCell {K : Type*} (a : K → E) (c : K → ℝ) (k : K) : Set E :=
  {ν : E | ∀ j : K, j ≠ k → logit a c j ν < logit a c k ν}

theorem margin_sub_eq_inner {K : Type*} (a : K → E) (c : K → ℝ) (s j : K) (x y : E) :
    margin a c s j x - margin a c s j y = inner ℝ (a s - a j) (x - y) := by
  unfold margin logit; rw [inner_sub_left, inner_sub_right, inner_sub_right]; ring

private theorem normVec_two_point_lipschitz_of_le {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    {x y : E} (hxy : ‖y‖ ≤ ‖x‖) :
    ‖normVec D eps x - normVec D eps y‖ ≤ ‖x - y‖ / normScale D eps y := by
  set sx := normScale D eps x
  set sy := normScale D eps y
  have hsx : 0 < sx := normScale_pos hD heps x
  have hsy : 0 < sy := normScale_pos hD heps y
  have hsx2 : sx ^ 2 = eps + ‖x‖ ^ 2 / D := normScale_sq hD heps.le x
  have hsy2 : sy ^ 2 = eps + ‖y‖ ^ 2 / D := normScale_sq hD heps.le y
  have hsq_le : ‖y‖ ^ 2 ≤ ‖x‖ ^ 2 := pow_le_pow_left₀ (norm_nonneg y) hxy 2
  have hsy_le_sx : sy ≤ sx :=
    Real.sqrt_le_sqrt (add_le_add_right (div_le_div_of_nonneg_right hsq_le hD.le) eps)
  have hcross : sx * ‖y‖ ≤ sy * ‖x‖ := by
    have hdiff : (sy * ‖x‖) ^ 2 - (sx * ‖y‖) ^ 2 = eps * (‖x‖ ^ 2 - ‖y‖ ^ 2) := by
      rw [mul_pow, mul_pow, hsx2, hsy2]; ring
    nlinarith [heps.le, mul_nonneg hsx.le (norm_nonneg y), mul_nonneg hsy.le (norm_nonneg x),
      sq_nonneg (sy * ‖x‖ - sx * ‖y‖)]
  have hvec_sq : ‖sy • x - sx • y‖ ^ 2 ≤ sx ^ 2 * ‖x - y‖ ^ 2 := by
    have hexp1 : ‖sy • x - sx • y‖ ^ 2 = sy ^ 2 * ‖x‖ ^ 2 - 2 * sx * sy * inner ℝ x y + sx ^ 2 * ‖y‖ ^ 2 := by
      rw [norm_sub_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
        abs_of_pos hsx, abs_of_pos hsy, real_inner_smul_left, real_inner_smul_right]; ring
    have hexp2 : sx ^ 2 * ‖x - y‖ ^ 2 = sx ^ 2 * ‖x‖ ^ 2 - 2 * sx ^ 2 * inner ℝ x y + sx ^ 2 * ‖y‖ ^ 2 := by
      rw [norm_sub_sq_real]; ring
    have hfact : sx ^ 2 * ‖x - y‖ ^ 2 - ‖sy • x - sx • y‖ ^ 2 =
        (sx - sy) * ((sx + sy) * ‖x‖ ^ 2 - 2 * sx * inner ℝ x y) := by rw [hexp1, hexp2]; ring
    have hbrack : 0 ≤ (sx + sy) * ‖x‖ ^ 2 - 2 * sx * inner ℝ x y := by
      have h1 : 2 * sx * ‖y‖ ≤ (sx + sy) * ‖x‖ := by nlinarith [mul_le_mul_of_nonneg_left hxy hsx.le]
      nlinarith [mul_le_mul_of_nonneg_right h1 (norm_nonneg x),
        mul_le_mul_of_nonneg_left (real_inner_le_norm x y) (by positivity : 0 ≤ 2 * sx)]
    nlinarith [sub_nonneg.mpr hsy_le_sx]
  have hrew : normVec D eps x - normVec D eps y = (sx * sy)⁻¹ • (sy • x - sx • y) := by
    unfold normVec; rw [smul_sub, smul_smul, smul_smul,
      show (sx * sy)⁻¹ * sy = sx⁻¹ by field_simp [hsx.ne', hsy.ne'],
      show (sx * sy)⁻¹ * sx = sy⁻¹ by field_simp [hsx.ne', hsy.ne']]
  rw [hrew, norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr (mul_pos hsx hsy)),
    inv_mul_le_iff₀ (mul_pos hsx hsy)]
  have hgoal_sq : ‖sy • x - sx • y‖ ^ 2 ≤ (sx * sy * (‖x - y‖ / sy)) ^ 2 := by
    rw [show sx * sy * (‖x - y‖ / sy) = sx * ‖x - y‖ by field_simp [hsy.ne'], mul_pow]; exact hvec_sq
  nlinarith [norm_nonneg (sy • x - sx • y), show 0 ≤ sx * sy * (‖x - y‖ / sy) by positivity,
    sq_nonneg (sx * sy * (‖x - y‖ / sy) - ‖sy • x - sx • y‖)]

/-- Exact two-point Lipschitz law for `normVec`: `‖ν(x) - ν(y)‖ ≤ ‖x - y‖ / min (σ(x)) (σ(y))`. -/
theorem normVec_two_point_lipschitz {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x y : E) :
    ‖normVec D eps x - normVec D eps y‖ ≤ ‖x - y‖ / min (normScale D eps x) (normScale D eps y) := by
  have hmono : ∀ a b : E, ‖a‖ ≤ ‖b‖ → normScale D eps a ≤ normScale D eps b := fun a b hab =>
    Real.sqrt_le_sqrt (add_le_add_right (div_le_div_of_nonneg_right (pow_le_pow_left₀ (norm_nonneg a) hab 2) hD.le) eps)
  rcases le_total ‖y‖ ‖x‖ with hle | hle
  · rw [min_eq_right (hmono y x hle)]; exact normVec_two_point_lipschitz_of_le hD heps hle
  · rw [min_eq_left (hmono x y hle), norm_sub_rev (normVec D eps x), norm_sub_rev x]
    exact normVec_two_point_lipschitz_of_le hD heps hle

omit [InnerProductSpace ℝ E] in
theorem sigmaMin_le_min_normScale {D r : ℝ} (eps : ℝ) (hD : 0 < D) {x x₀ : E}
    (hr : ‖x - x₀‖ ≤ r) :
    sigmaMin D eps ‖x₀‖ r ≤ min (normScale D eps x) (normScale D eps x₀) := by
  have hr0 : 0 ≤ r := le_trans (norm_nonneg _) hr
  have hx_lo : max (‖x₀‖ - r) 0 ≤ ‖x‖ := max_le (by
    have htri : ‖x₀‖ - ‖x‖ ≤ ‖x - x₀‖ := by simpa only [norm_sub_rev x x₀] using norm_sub_norm_le x₀ x
    linarith) (norm_nonneg x)
  have hx0_lo : max (‖x₀‖ - r) 0 ≤ ‖x₀‖ := max_le (by linarith) (norm_nonneg x₀)
  have hle : ∀ z : E, max (‖x₀‖ - r) 0 ≤ ‖z‖ → sigmaMin D eps ‖x₀‖ r ≤ normScale D eps z := fun z hz =>
    Real.sqrt_le_sqrt (add_le_add_right (div_le_div_of_nonneg_right (pow_le_pow_left₀ (le_max_right _ _) hz 2) hD.le) eps)
  exact le_min (hle x hx_lo) (hle x₀ hx0_lo)

/-- Step-by-step angular-drift ceiling for a pre-norm residual layer. -/
theorem prenorm_step_angular_drift_le {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (x : ℕ → E) (f : ℕ → E → E) (B : ℕ → ℝ) (ℓ : ℕ)
    (hstep : x (ℓ + 1) = x ℓ + f ℓ (normVec D eps (x ℓ)))
    (hb : ‖f ℓ (normVec D eps (x ℓ))‖ ≤ B ℓ) :
    ‖normVec D eps (x (ℓ + 1)) - normVec D eps (x ℓ)‖ ≤
      B ℓ / min (normScale D eps (x ℓ)) (normScale D eps (x (ℓ + 1))) := by
  have hlip := normVec_two_point_lipschitz hD heps (x (ℓ + 1)) (x ℓ)
  have hdiff : x (ℓ + 1) - x ℓ = f ℓ (normVec D eps (x ℓ)) := by rw [hstep]; abel
  have hmin_pos : 0 < min (normScale D eps (x ℓ)) (normScale D eps (x (ℓ + 1))) :=
    lt_min (normScale_pos hD heps _) (normScale_pos hD heps _)
  rw [min_comm (normScale D eps (x (ℓ + 1))) (normScale D eps (x ℓ)), hdiff] at hlip
  exact le_trans hlip (div_le_div_of_nonneg_right hb hmin_pos.le)

theorem prenorm_step_angular_drift_sigmaMin {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (x : ℕ → E) (f : ℕ → E → E) (B : ℕ → ℝ) (ℓ : ℕ)
    (hstep : x (ℓ + 1) = x ℓ + f ℓ (normVec D eps (x ℓ)))
    (hb : ‖f ℓ (normVec D eps (x ℓ))‖ ≤ B ℓ) :
    ‖normVec D eps (x (ℓ + 1)) - normVec D eps (x ℓ)‖ ≤
      B ℓ / sigmaMin D eps ‖x ℓ‖ (B ℓ) := by
  have h1 := prenorm_step_angular_drift_le hD heps x f B ℓ hstep hb
  have hdiff : ‖x (ℓ + 1) - x ℓ‖ ≤ B ℓ := by
    have : x (ℓ + 1) - x ℓ = f ℓ (normVec D eps (x ℓ)) := by rw [hstep]; abel
    rwa [this]
  have hsig := sigmaMin_le_min_normScale eps hD hdiff
  rw [min_comm] at hsig
  have hB0 : 0 ≤ B ℓ := le_trans (norm_nonneg _) hb
  exact le_trans h1 (div_le_div_of_nonneg_left hB0 (sigmaMin_pos hD heps _ _) hsig)

/-- `1 / R_ℓ` angular-inertia suppression of normalized step drift. -/
theorem prenorm_step_angular_drift_inv_radius {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (x : ℕ → E) (f : ℕ → E → E) (B R : ℕ → ℝ) (ℓ : ℕ)
    (hstep : x (ℓ + 1) = x ℓ + f ℓ (normVec D eps (x ℓ)))
    (hb : ‖f ℓ (normVec D eps (x ℓ))‖ ≤ B ℓ)
    (hRpos : 0 < R ℓ) (hR0 : R ℓ ≤ ‖x ℓ‖) (hR1 : R ℓ ≤ ‖x (ℓ + 1)‖) :
    ‖normVec D eps (x (ℓ + 1)) - normVec D eps (x ℓ)‖ ≤ Real.sqrt D * B ℓ / R ℓ := by
  have h1 := prenorm_step_angular_drift_le hD heps x f B ℓ hstep hb
  have hB0 : 0 ≤ B ℓ := le_trans (norm_nonneg _) hb
  have hscale_ge : ∀ z : E, R ℓ ≤ ‖z‖ → R ℓ / Real.sqrt D ≤ normScale D eps z := by
    intro z hz
    unfold normScale
    rw [Real.le_sqrt (by positivity) (by positivity)]
    have hsq : (R ℓ) ^ 2 ≤ ‖z‖ ^ 2 := pow_le_pow_left₀ hRpos.le hz 2
    rw [div_pow, Real.sq_sqrt hD.le]
    have hdiv : (R ℓ) ^ 2 / D ≤ ‖z‖ ^ 2 / D := div_le_div_of_nonneg_right hsq hD.le
    linarith
  have hmin_ge : R ℓ / Real.sqrt D ≤ min (normScale D eps (x ℓ)) (normScale D eps (x (ℓ + 1))) :=
    le_min (hscale_ge _ hR0) (hscale_ge _ hR1)
  have hpos : 0 < R ℓ / Real.sqrt D := div_pos hRpos (Real.sqrt_pos.mpr hD)
  calc ‖normVec D eps (x (ℓ + 1)) - normVec D eps (x ℓ)‖
      ≤ B ℓ / min (normScale D eps (x ℓ)) (normScale D eps (x (ℓ + 1))) := h1
    _ ≤ B ℓ / (R ℓ / Real.sqrt D) := div_le_div_of_nonneg_left hB0 hpos hmin_ge
    _ = Real.sqrt D * B ℓ / R ℓ := by
        field_simp [(Real.sqrt_pos.mpr hD).ne', hRpos.ne']

/-- Telescoping cumulative angular-drift ceiling across `L` pre-norm layers. -/
theorem prenorm_cumulative_angular_drift_le {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (x : ℕ → E) (f : ℕ → E → E) (B : ℕ → ℝ) (L : ℕ)
    (hstep : ∀ ℓ, x (ℓ + 1) = x ℓ + f ℓ (normVec D eps (x ℓ)))
    (hb : ∀ ℓ, ‖f ℓ (normVec D eps (x ℓ))‖ ≤ B ℓ) :
    ‖normVec D eps (x L) - normVec D eps (x 0)‖ ≤
      ∑ ℓ ∈ range L, B ℓ / min (normScale D eps (x ℓ)) (normScale D eps (x (ℓ + 1))) := by
  induction L with
  | zero => simp
  | succ n ih =>
    rw [sum_range_succ]
    have hstep_n := prenorm_step_angular_drift_le hD heps x f B n (hstep n) (hb n)
    calc ‖normVec D eps (x (n + 1)) - normVec D eps (x 0)‖
        = ‖(normVec D eps (x n) - normVec D eps (x 0)) +
            (normVec D eps (x (n + 1)) - normVec D eps (x n))‖ := by congr 1; abel
      _ ≤ ‖normVec D eps (x n) - normVec D eps (x 0)‖ +
          ‖normVec D eps (x (n + 1)) - normVec D eps (x n)‖ := norm_add_le _ _
      _ ≤ (∑ ℓ ∈ range n, B ℓ / min (normScale D eps (x ℓ)) (normScale D eps (x (ℓ + 1)))) +
          B n / min (normScale D eps (x n)) (normScale D eps (x (n + 1))) :=
          add_le_add ih hstep_n

theorem prenorm_cumulative_angular_drift_inv_radius {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (x : ℕ → E) (f : ℕ → E → E) (B R : ℕ → ℝ) (L : ℕ)
    (hstep : ∀ ℓ, x (ℓ + 1) = x ℓ + f ℓ (normVec D eps (x ℓ)))
    (hb : ∀ ℓ, ‖f ℓ (normVec D eps (x ℓ))‖ ≤ B ℓ)
    (hRpos : ∀ ℓ < L, 0 < R ℓ) (hR0 : ∀ ℓ < L, R ℓ ≤ ‖x ℓ‖)
    (hR1 : ∀ ℓ < L, R ℓ ≤ ‖x (ℓ + 1)‖) :
    ‖normVec D eps (x L) - normVec D eps (x 0)‖ ≤
      ∑ ℓ ∈ range L, Real.sqrt D * B ℓ / R ℓ := by
  have hsum : ∀ n ≤ L,
      ‖normVec D eps (x n) - normVec D eps (x 0)‖ ≤
        ∑ ℓ ∈ range n, Real.sqrt D * B ℓ / R ℓ := by
    intro n hn
    induction n with
    | zero => simp
    | succ m ih =>
      rw [sum_range_succ]
      have hmL : m < L := Nat.lt_of_succ_le hn
      have hstep_m := prenorm_step_angular_drift_inv_radius hD heps x f B R m
        (hstep m) (hb m) (hRpos m hmL) (hR0 m hmL) (hR1 m hmL)
      calc ‖normVec D eps (x (m + 1)) - normVec D eps (x 0)‖
          = ‖(normVec D eps (x m) - normVec D eps (x 0)) +
              (normVec D eps (x (m + 1)) - normVec D eps (x m))‖ := by congr 1; abel
        _ ≤ ‖normVec D eps (x m) - normVec D eps (x 0)‖ +
            ‖normVec D eps (x (m + 1)) - normVec D eps (x m)‖ := norm_add_le _ _
        _ ≤ (∑ ℓ ∈ range m, Real.sqrt D * B ℓ / R ℓ) + Real.sqrt D * B m / R m :=
            add_le_add (ih (Nat.le_of_lt hmL)) hstep_m
  exact hsum L le_rfl

/-- Multi-layer angular-inertia winner preservation across `L` pre-norm layers. -/
theorem prenorm_cumulative_margin_preservation {K : Type*} {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (a : K → E) (c : K → ℝ) (s : K)
    (x : ℕ → E) (f : ℕ → E → E) (B : ℕ → ℝ) (L : ℕ)
    (hstep : ∀ ℓ, x (ℓ + 1) = x ℓ + f ℓ (normVec D eps (x ℓ)))
    (hb : ∀ ℓ, ‖f ℓ (normVec D eps (x ℓ))‖ ≤ B ℓ)
    (hmargin : ∀ j : K, j ≠ s →
      ‖a s - a j‖ *
          (∑ ℓ ∈ range L, B ℓ / min (normScale D eps (x ℓ)) (normScale D eps (x (ℓ + 1)))) <
        margin a c s j (normVec D eps (x 0))) :
    normVec D eps (x L) ∈ StrictGreedyCell a c s := by
  intro j hjs
  have hdrift := prenorm_cumulative_angular_drift_le hD heps x f B L hstep hb
  have hcs : |margin a c s j (normVec D eps (x L)) - margin a c s j (normVec D eps (x 0))| ≤
      ‖a s - a j‖ * ‖normVec D eps (x L) - normVec D eps (x 0)‖ := by
    rw [margin_sub_eq_inner]
    exact abs_real_inner_le_norm _ _
  have hmul : ‖a s - a j‖ * ‖normVec D eps (x L) - normVec D eps (x 0)‖ ≤
      ‖a s - a j‖ *
        (∑ ℓ ∈ range L, B ℓ / min (normScale D eps (x ℓ)) (normScale D eps (x (ℓ + 1)))) :=
    mul_le_mul_of_nonneg_left hdrift (norm_nonneg _)
  have hpos : 0 < margin a c s j (normVec D eps (x L)) := by
    linarith [neg_abs_le (margin a c s j (normVec D eps (x L)) - margin a c s j (normVec D eps (x 0))),
      hmargin j hjs]
  unfold margin at hpos
  linarith

theorem sigmaMin_mono {D eps R R' δ δ' : ℝ} (hD : 0 < D) (hR : R ≤ R') (hδ : δ' ≤ δ) :
    sigmaMin D eps R δ ≤ sigmaMin D eps R' δ' := by
  unfold sigmaMin
  have hmax : max (R - δ) 0 ≤ max (R' - δ') 0 :=
    max_le (le_trans (by linarith) (le_max_left _ _)) (le_max_right _ _)
  have hsq : (max (R - δ) 0) ^ 2 ≤ (max (R' - δ') 0) ^ 2 :=
    pow_le_pow_left₀ (le_max_right _ _) hmax 2
  exact Real.sqrt_le_sqrt (add_le_add_right (div_le_div_of_nonneg_right hsq hD.le) eps)

/-- Late-layer edit readout-shift ceiling. -/
theorem late_edit_readout_shift_le {D eps R δ : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (w x Δ : E) (hR : R ≤ ‖x‖) (hδ : ‖Δ‖ ≤ δ) :
    |inner ℝ w (normVec D eps (x + Δ)) - inner ℝ w (normVec D eps x)| ≤
      ‖w‖ * δ / sigmaMin D eps R δ := by
  have hdiff : (x + Δ) - x = Δ := by abel
  have hlip := normVec_two_point_lipschitz hD heps (x + Δ) x
  have hsig1 : sigmaMin D eps ‖x‖ ‖Δ‖ ≤ min (normScale D eps (x + Δ)) (normScale D eps x) :=
    sigmaMin_le_min_normScale eps hD (by rw [hdiff])
  have hsig2 : sigmaMin D eps R δ ≤ sigmaMin D eps ‖x‖ ‖Δ‖ :=
    sigmaMin_mono hD hR hδ
  have hsig : sigmaMin D eps R δ ≤ min (normScale D eps (x + Δ)) (normScale D eps x) :=
    le_trans hsig2 hsig1
  have hsig_pos : 0 < sigmaMin D eps R δ := sigmaMin_pos hD heps R δ
  have hdrift : ‖normVec D eps (x + Δ) - normVec D eps x‖ ≤ δ / sigmaMin D eps R δ := by
    calc ‖normVec D eps (x + Δ) - normVec D eps x‖
        ≤ ‖(x + Δ) - x‖ / min (normScale D eps (x + Δ)) (normScale D eps x) := hlip
      _ ≤ ‖Δ‖ / sigmaMin D eps R δ := by
          rw [hdiff]
          exact div_le_div_of_nonneg_left (norm_nonneg Δ) hsig_pos hsig
      _ ≤ δ / sigmaMin D eps R δ := div_le_div_of_nonneg_right hδ hsig_pos.le
  have hcs : |inner ℝ w (normVec D eps (x + Δ)) - inner ℝ w (normVec D eps x)| ≤
      ‖w‖ * ‖normVec D eps (x + Δ) - normVec D eps x‖ := by
    rw [← inner_sub_right]
    exact abs_real_inner_le_norm _ _
  calc |inner ℝ w (normVec D eps (x + Δ)) - inner ℝ w (normVec D eps x)|
      ≤ ‖w‖ * ‖normVec D eps (x + Δ) - normVec D eps x‖ := hcs
    _ ≤ ‖w‖ * (δ / sigmaMin D eps R δ) := mul_le_mul_of_nonneg_left hdrift (norm_nonneg w)
    _ = ‖w‖ * δ / sigmaMin D eps R δ := by rw [mul_div_assoc]

theorem late_edit_margin_shift_le {K : Type*} {D eps R δ : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (a : K → E) (c : K → ℝ) (s j : K) (x Δ : E) (hR : R ≤ ‖x‖) (hδ : ‖Δ‖ ≤ δ) :
    margin a c s j (normVec D eps x) - ‖a s - a j‖ * δ / sigmaMin D eps R δ ≤
      margin a c s j (normVec D eps (x + Δ)) := by
  have h1 := late_edit_readout_shift_le hD heps (a s - a j) x Δ hR hδ
  have hrew : inner ℝ (a s - a j) (normVec D eps (x + Δ)) -
      inner ℝ (a s - a j) (normVec D eps x) =
      margin a c s j (normVec D eps (x + Δ)) - margin a c s j (normVec D eps x) := by
    rw [← inner_sub_right, ← margin_sub_eq_inner]
  rw [hrew] at h1
  linarith [neg_abs_le (margin a c s j (normVec D eps (x + Δ)) - margin a c s j (normVec D eps x))]

/-- Depth-weighted edit leverage lock-in: once `R > δ + √D * ‖w‖ * δ / m`, no edit of norm `≤ δ`
can flip the sign of `b + ⟨w, normVec D eps (x + Δ)⟩`. -/
theorem edit_leverage_lock_in_bias {D eps R δ b m : ℝ} (hD : 0 < D) (heps : 0 < eps) (hm : 0 < m)
    (w x Δ : E) (hR : R ≤ ‖x‖) (hδ : ‖Δ‖ ≤ δ)
    (hlock : δ + Real.sqrt D * ‖w‖ * δ / m < R)
    (hinit : m ≤ b + inner ℝ w (normVec D eps x)) :
    0 < b + inner ℝ w (normVec D eps (x + Δ)) := by
  have hδ0 : 0 ≤ δ := le_trans (norm_nonneg Δ) hδ
  have hRδ_pos : 0 < R - δ := by
    have : 0 ≤ Real.sqrt D * ‖w‖ * δ / m := by positivity
    linarith
  have hsig_gt : (R - δ) / Real.sqrt D < sigmaMin D eps R δ := by
    unfold sigmaMin
    rw [max_eq_left hRδ_pos.le]
    have hsq : ((R - δ) / Real.sqrt D) ^ 2 < eps + (R - δ) ^ 2 / D := by
      rw [div_pow, Real.sq_sqrt hD.le]
      linarith
    have hnn : 0 ≤ (R - δ) / Real.sqrt D := by positivity
    have hsig_pos : 0 < Real.sqrt (eps + (R - δ) ^ 2 / D) := Real.sqrt_pos.mpr (by positivity)
    have hsq2 : ((R - δ) / Real.sqrt D) ^ 2 < (Real.sqrt (eps + (R - δ) ^ 2 / D)) ^ 2 := by
      rwa [Real.sq_sqrt (by positivity)]
    nlinarith
  have hshift := late_edit_readout_shift_le hD heps w x Δ hR hδ
  have hshift_lt_m : ‖w‖ * δ / sigmaMin D eps R δ < m := by
    have hdiv1 : ‖w‖ * δ / sigmaMin D eps R δ ≤ ‖w‖ * δ / ((R - δ) / Real.sqrt D) :=
      div_le_div_of_nonneg_left (mul_nonneg (norm_nonneg w) hδ0)
        (div_pos hRδ_pos (Real.sqrt_pos.mpr hD)) hsig_gt.le
    have hdiv2 : ‖w‖ * δ / ((R - δ) / Real.sqrt D) < m := by
      rw [div_div_eq_mul_div, div_lt_iff₀ hRδ_pos]
      have h1 : Real.sqrt D * ‖w‖ * δ / m < R - δ := by linarith
      have h2 := (div_lt_iff₀ hm).mp h1
      linarith
    exact lt_of_le_of_lt hdiv1 hdiv2
  linarith [neg_abs_le (inner ℝ w (normVec D eps (x + Δ)) - inner ℝ w (normVec D eps x))]

theorem edit_leverage_lock_in {D eps R δ m : ℝ} (hD : 0 < D) (heps : 0 < eps) (hm : 0 < m)
    (w x Δ : E) (hR : R ≤ ‖x‖) (hδ : ‖Δ‖ ≤ δ)
    (hlock : δ + Real.sqrt D * ‖w‖ * δ / m < R)
    (hinit : m ≤ inner ℝ w (normVec D eps x)) :
    0 < inner ℝ w (normVec D eps (x + Δ)) := by
  simpa using edit_leverage_lock_in_bias (b := 0) hD heps hm w x Δ hR hδ hlock (by simpa using hinit)

theorem edit_leverage_winner_lock_in {K : Type*} {D eps R δ : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (a : K → E) (c : K → ℝ) (s : K) (x Δ : E) (hR : R ≤ ‖x‖) (hδ : ‖Δ‖ ≤ δ)
    (hpos : ∀ j : K, j ≠ s → 0 < margin a c s j (normVec D eps x))
    (hlock : ∀ j : K, j ≠ s →
      δ + Real.sqrt D * ‖a s - a j‖ * δ / margin a c s j (normVec D eps x) < R) :
    normVec D eps (x + Δ) ∈ StrictGreedyCell a c s := by
  intro j hjs
  have hres := edit_leverage_lock_in_bias hD heps (hpos j hjs) (a s - a j) x Δ hR hδ
    (hlock j hjs) (b := c s - c j) (by
      unfold margin logit
      rw [inner_sub_left]
      linarith)
  have hrew : (c s - c j) + inner ℝ (a s - a j) (normVec D eps (x + Δ)) =
      margin a c s j (normVec D eps (x + Δ)) := by
    unfold margin logit
    rw [inner_sub_left]
    ring
  rw [hrew] at hres
  unfold margin at hres
  linarith

/-- Exact closed-form margin of an orthogonal edit `Δ = (-δ) • e` on `x = R • v`. -/
theorem orthogonal_edit_exact_margin {D eps A b R δ : ℝ} {e v : E}
    (he : ‖e‖ = 1) (hv : ‖v‖ = 1) (hev : inner ℝ e v = 0) :
    b + inner ℝ (A • e) (normVec D eps (R • v + (-δ) • e)) =
      b - A * δ / Real.sqrt (eps + (R ^ 2 + δ ^ 2) / D) := by
  have hnorm_sq : ‖R • v + (-δ) • e‖ ^ 2 = R ^ 2 + δ ^ 2 := by
    rw [norm_add_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
      hv, he, mul_one, mul_one, sq_abs, sq_abs, real_inner_smul_left, real_inner_smul_right,
      real_inner_comm e v, hev]
    ring
  have hinner : inner ℝ (A • e) (R • v + (-δ) • e) = -(A * δ) := by
    rw [inner_add_right, real_inner_smul_left, real_inner_smul_left, real_inner_smul_right,
      real_inner_smul_right, hev, real_inner_self_eq_norm_sq, he]
    ring
  unfold normVec normScale
  rw [real_inner_smul_right, hinner, hnorm_sq]
  ring

/-- Sharp edit-leverage lock-in dichotomy for orthogonal edits. -/
theorem orthogonal_edit_flip_dichotomy {D eps A b R δ : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A) (hb : 0 < b) (hδ : 0 ≤ δ)
    {e v : E} (he : ‖e‖ = 1) (hv : ‖v‖ = 1) (hev : inner ℝ e v = 0) :
    ((b + inner ℝ (A • e) (normVec D eps (R • v + (-δ) • e)) < 0) ↔
        b ^ 2 * (eps + R ^ 2 / D) < (A ^ 2 - b ^ 2 / D) * δ ^ 2) ∧
    ((0 < b + inner ℝ (A • e) (normVec D eps (R • v + (-δ) • e))) ↔
        (A ^ 2 - b ^ 2 / D) * δ ^ 2 < b ^ 2 * (eps + R ^ 2 / D)) := by
  rw [orthogonal_edit_exact_margin he hv hev]
  set rad := eps + (R ^ 2 + δ ^ 2) / D
  have hrad : 0 < rad := by dsimp [rad]; positivity
  have hden : 0 < Real.sqrt rad := Real.sqrt_pos.mpr hrad
  have hident : (A * δ) ^ 2 - (b * Real.sqrt rad) ^ 2 =
      (A ^ 2 - b ^ 2 / D) * δ ^ 2 - b ^ 2 * (eps + R ^ 2 / D) := by
    rw [mul_pow b, Real.sq_sqrt hrad.le]
    dsimp [rad]
    ring
  have hAδ_nn : 0 ≤ A * δ := mul_nonneg hA.le hδ
  have hbden_pos : 0 < b * Real.sqrt rad := mul_pos hb hden
  constructor
  · have h1 : b - A * δ / Real.sqrt rad < 0 ↔ b * Real.sqrt rad < A * δ := by
      rw [sub_lt_zero, lt_div_iff₀ hden]
    rw [h1]
    constructor
    · intro hlt
      have hsq : (b * Real.sqrt rad) ^ 2 < (A * δ) ^ 2 := by nlinarith
      linarith
    · intro hsq_gt
      have hsq : (b * Real.sqrt rad) ^ 2 < (A * δ) ^ 2 := by linarith
      nlinarith
  · have h1 : 0 < b - A * δ / Real.sqrt rad ↔ A * δ < b * Real.sqrt rad := by
      rw [sub_pos, div_lt_iff₀ hden]
    rw [h1]
    constructor
    · intro hlt
      have hsq : (A * δ) ^ 2 < (b * Real.sqrt rad) ^ 2 := by nlinarith
      linarith
    · intro hsq_lt
      have hsq : (A * δ) ^ 2 < (b * Real.sqrt rad) ^ 2 := by linarith
      nlinarith

/-- Exact linear scaling of the critical flip edit norm `δ_crit(R)`. -/
theorem critical_edit_norm_trichotomy {D eps A b R : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A) (hb0 : 0 < b) (hb : b < A * Real.sqrt D)
    {e v : E} (he : ‖e‖ = 1) (hv : ‖v‖ = 1) (hev : inner ℝ e v = 0) :
    let δ_crit := b * Real.sqrt ((eps + R ^ 2 / D) / (A ^ 2 - b ^ 2 / D))
    0 < δ_crit ∧
    b / Real.sqrt (D * A ^ 2 - b ^ 2) * |R| < δ_crit ∧
    b + inner ℝ (A • e) (normVec D eps (R • v + (-δ_crit) • e)) = 0 := by
  intro δ_crit
  have hgap : 0 < A ^ 2 - b ^ 2 / D := by
    have hsq : b ^ 2 < (A * Real.sqrt D) ^ 2 := by nlinarith
    rw [mul_pow, Real.sq_sqrt hD.le] at hsq
    rw [sub_pos, div_lt_iff₀ hD]
    exact hsq
  have hDgap : 0 < D * A ^ 2 - b ^ 2 := by
    have : D * (A ^ 2 - b ^ 2 / D) = D * A ^ 2 - b ^ 2 := by field_simp [hD.ne']
    nlinarith
  have hδ_pos : 0 < δ_crit := by
    dsimp [δ_crit]
    exact mul_pos hb0 (Real.sqrt_pos.mpr (by positivity))
  have hδ_sq : δ_crit ^ 2 = b ^ 2 * ((eps + R ^ 2 / D) / (A ^ 2 - b ^ 2 / D)) := by
    dsimp [δ_crit]
    rw [mul_pow, Real.sq_sqrt (by positivity)]
  have hlin_lt : b / Real.sqrt (D * A ^ 2 - b ^ 2) * |R| < δ_crit := by
    have hsq_lt : (b / Real.sqrt (D * A ^ 2 - b ^ 2) * |R|) ^ 2 < δ_crit ^ 2 := by
      rw [mul_pow, div_pow, Real.sq_sqrt hDgap.le, sq_abs, hδ_sq]
      have hlhs : b ^ 2 / (D * A ^ 2 - b ^ 2) * R ^ 2 =
          b ^ 2 * ((R ^ 2 / D) / (A ^ 2 - b ^ 2 / D)) := by
        field_simp [hD.ne', hgap.ne', hDgap.ne']
      rw [hlhs]
      have hdiv_lt : (R ^ 2 / D) / (A ^ 2 - b ^ 2 / D) < (eps + R ^ 2 / D) / (A ^ 2 - b ^ 2 / D) :=
        div_lt_div_of_pos_right (by linarith) hgap
      exact mul_lt_mul_of_pos_left hdiv_lt (sq_pos_of_pos hb0)
    have hnn : 0 ≤ b / Real.sqrt (D * A ^ 2 - b ^ 2) * |R| := by positivity
    nlinarith
  have hzero : b + inner ℝ (A • e) (normVec D eps (R • v + (-δ_crit) • e)) = 0 := by
    have hdic := orthogonal_edit_flip_dichotomy hD heps hA hb0 hδ_pos.le he hv hev (R := R)
    have heq : (A ^ 2 - b ^ 2 / D) * δ_crit ^ 2 = b ^ 2 * (eps + R ^ 2 / D) := by
      rw [hδ_sq, mul_left_comm, mul_div_cancel₀ _ hgap.ne']
    have hnot_lt : ¬ b + inner ℝ (A • e) (normVec D eps (R • v + (-δ_crit) • e)) < 0 := by
      rw [hdic.1]; linarith
    have hnot_gt : ¬ 0 < b + inner ℝ (A • e) (normVec D eps (R • v + (-δ_crit) • e)) := by
      rw [hdic.2]; linarith
    linarith
  exact ⟨hδ_pos, hlin_lt, hzero⟩

/-! ### Multi-Layer Signed-Fan Cancellation Composition -/

/-- Net signed fan margin `M = ∑_{i ∈ s} f_i`. -/
def fanMargin {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ := ∑ i ∈ s, f i

/-- Positive contributing mass `P = ∑_{i ∈ s} max(f_i, 0)`. -/
def posMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ := ∑ i ∈ s, max (f i) 0

/-- Opposing mass `N = ∑_{i ∈ s} max(-f_i, 0)`. -/
def negMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ := ∑ i ∈ s, max (-f i) 0

/-- Gross fan mass `G = ∑_{i ∈ s} |f_i|`. -/
def grossMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ := ∑ i ∈ s, |f i|

/-- Class share `CS = P / M`. -/
noncomputable def classShare {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ := posMass s f / fanMargin s f

/-- Gross-to-net condition number `κ = G / M`. -/
noncomputable def kappa {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ := grossMass s f / fanMargin s f

/-- Sharp coordinatewise-relative no-flip radius `r* = κ⁻¹ = M / G`. -/
noncomputable def flipRadius {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ := (kappa s f)⁻¹

/-- Coordinatewise-relative perturbation class `|δ_i| ≤ ε |f_i|`. -/
def AdmissibleRel {ι : Type*} (s : Finset ι) (f : ι → ℝ) (ε : ℝ) (δ : ι → ℝ) : Prop :=
  ∀ i ∈ s, |δ i| ≤ ε * |f i|

/-- Worst-case adversarial perturbation `δ_i = -ε |f_i|`. -/
def adversarialPert {ι : Type*} (f : ι → ℝ) (ε : ℝ) : ι → ℝ := fun i => -(ε * |f i|)

private theorem posMass_sub_negMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) :
    posMass s f - negMass s f = fanMargin s f := by
  unfold posMass negMass fanMargin
  rw [← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  rcases le_total 0 (f i) with h | h
  · rw [max_eq_left h, max_eq_right (neg_nonpos.mpr h), sub_zero]
  · rw [max_eq_right h, max_eq_left (neg_nonneg.mpr h)]; ring

private theorem posMass_add_negMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) :
    posMass s f + negMass s f = grossMass s f := by
  unfold posMass negMass grossMass
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  rcases le_total 0 (f i) with h | h
  · rw [max_eq_left h, max_eq_right (neg_nonpos.mpr h), add_zero, abs_of_nonneg h]
  · rw [max_eq_right h, max_eq_left (neg_nonneg.mpr h), zero_add, abs_of_nonpos h]

private theorem fanMargin_le_grossMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) :
    fanMargin s f ≤ grossMass s f := by
  have hN : 0 ≤ negMass s f := Finset.sum_nonneg fun _ _ => le_max_right _ _
  linarith [posMass_sub_negMass s f, posMass_add_negMass s f]

private theorem one_le_kappa {ι : Type*} {s : Finset ι} {f : ι → ℝ} (hM : 0 < fanMargin s f) :
    1 ≤ kappa s f := by
  unfold kappa; rw [one_le_div hM]; exact fanMargin_le_grossMass s f

private theorem flipRadius_eq_margin_div_grossMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) :
    flipRadius s f = fanMargin s f / grossMass s f := by
  unfold flipRadius kappa; rw [inv_div]

private theorem adversarialPert_admissible {ι : Type*} (s : Finset ι) (f : ι → ℝ) {ε : ℝ}
    (hε : 0 ≤ ε) : AdmissibleRel s f ε (adversarialPert f ε) := fun i _ => by
  unfold adversarialPert; rw [abs_neg, abs_of_nonneg (mul_nonneg hε (abs_nonneg _))]

private theorem adversarialPert_margin_eq {ι : Type*} (s : Finset ι) (f : ι → ℝ) (ε : ℝ) :
    fanMargin s (fun i => f i + adversarialPert f ε i) = fanMargin s f - ε * grossMass s f := by
  unfold fanMargin adversarialPert grossMass
  rw [Finset.sum_add_distrib, Finset.mul_sum, sub_eq_add_neg, ← Finset.sum_neg_distrib]

private theorem perturbed_margin_lower_bound {ι : Type*} {s : Finset ι} {f δ : ι → ℝ} {ε : ℝ}
    (hadm : AdmissibleRel s f ε δ) :
    fanMargin s f - ε * grossMass s f ≤ fanMargin s (fun i => f i + δ i) := by
  unfold fanMargin grossMass
  rw [Finset.sum_add_distrib, Finset.mul_sum, sub_eq_add_neg, ← Finset.sum_neg_distrib]
  exact add_le_add_right (Finset.sum_le_sum fun i hi => neg_le_of_abs_le (hadm i hi)) _

theorem depth_margin_eq_sum_layers {LIdx UIdx : Type*} (Ls : Finset LIdx) (Us : Finset UIdx)
    (F : LIdx → UIdx → ℝ) :
    fanMargin Us (fun i => ∑ ℓ ∈ Ls, F ℓ i) = ∑ ℓ ∈ Ls, fanMargin Us (F ℓ) ∧
      fanMargin (Ls ×ˢ Us) (fun p => F p.1 p.2) = ∑ ℓ ∈ Ls, fanMargin Us (F ℓ) := by
  unfold fanMargin
  exact ⟨Finset.sum_comm, Finset.sum_product Ls Us (fun p => F p.1 p.2)⟩

theorem fine_grossMass_eq_sum_layers {LIdx UIdx : Type*} (Ls : Finset LIdx) (Us : Finset UIdx)
    (F : LIdx → UIdx → ℝ) :
    grossMass (Ls ×ˢ Us) (fun p => F p.1 p.2) = ∑ ℓ ∈ Ls, grossMass Us (F ℓ) := by
  unfold grossMass
  exact Finset.sum_product Ls Us (fun p => |F p.1 p.2|)

/-- Gross-mass subadditivity across depth: `G(∑_ℓ F_ℓ) ≤ ∑_ℓ G(F_ℓ)`. -/
theorem grossMass_subadditive_depth {LIdx UIdx : Type*} (Ls : Finset LIdx) (Us : Finset UIdx)
    (F : LIdx → UIdx → ℝ) :
    grossMass Us (fun i => ∑ ℓ ∈ Ls, F ℓ i) ≤ ∑ ℓ ∈ Ls, grossMass Us (F ℓ) := by
  unfold grossMass
  rw [Finset.sum_comm]
  exact Finset.sum_le_sum fun i _ => Finset.abs_sum_le_sum_abs (fun ℓ => F ℓ i) Ls

/-- Depth-collapse condition-number and flip-radius hierarchy (`κ_agg ≤ κ_fine`, `r*_fine ≤ r*_agg`). -/
theorem fine_kappa_ge_agg_kappa {LIdx UIdx : Type*} (Ls : Finset LIdx) (Us : Finset UIdx)
    (F : LIdx → UIdx → ℝ) (hM : 0 < ∑ ℓ ∈ Ls, fanMargin Us (F ℓ)) :
    kappa Us (fun i => ∑ ℓ ∈ Ls, F ℓ i) ≤ kappa (Ls ×ˢ Us) (fun p => F p.1 p.2) ∧
      flipRadius (Ls ×ˢ Us) (fun p => F p.1 p.2) ≤ flipRadius Us (fun i => ∑ ℓ ∈ Ls, F ℓ i) := by
  obtain ⟨hm_agg, hm_fine⟩ := depth_margin_eq_sum_layers Ls Us F
  have hG_sub := grossMass_subadditive_depth Ls Us F
  rw [← fine_grossMass_eq_sum_layers] at hG_sub
  have hkap : kappa Us (fun i => ∑ ℓ ∈ Ls, F ℓ i) ≤ kappa (Ls ×ˢ Us) (fun p => F p.1 p.2) := by
    unfold kappa
    rw [hm_agg, hm_fine]
    exact div_le_div_of_nonneg_right hG_sub hM.le
  have hkap_pos : 0 < kappa Us (fun i => ∑ ℓ ∈ Ls, F ℓ i) := by
    have hM_agg : 0 < fanMargin Us (fun i => ∑ ℓ ∈ Ls, F ℓ i) := by linarith
    exact lt_of_lt_of_le zero_lt_one (one_le_kappa hM_agg)
  refine ⟨hkap, ?_⟩
  unfold flipRadius
  exact inv_anti₀ hkap_pos hkap

/-- Sharp layer-budgeted no-flip equivalence (`↔ ∑_ℓ ε_ℓ G_ℓ < M`). -/
theorem layer_budgeted_no_flip_iff {LIdx UIdx : Type*} (Ls : Finset LIdx) (Us : Finset UIdx)
    (F : LIdx → UIdx → ℝ) (ε : LIdx → ℝ) (hε : ∀ ℓ ∈ Ls, 0 ≤ ε ℓ) :
    (∀ δ : LIdx → UIdx → ℝ,
        (∀ ℓ ∈ Ls, AdmissibleRel Us (F ℓ) (ε ℓ) (δ ℓ)) →
        0 < ∑ ℓ ∈ Ls, fanMargin Us (fun i => F ℓ i + δ ℓ i)) ↔
      (∑ ℓ ∈ Ls, ε ℓ * grossMass Us (F ℓ)) < ∑ ℓ ∈ Ls, fanMargin Us (F ℓ) := by
  constructor
  · intro hall
    let δ : LIdx → UIdx → ℝ := fun ℓ => adversarialPert (F ℓ) (ε ℓ)
    have hadm : ∀ ℓ ∈ Ls, AdmissibleRel Us (F ℓ) (ε ℓ) (δ ℓ) :=
      fun ℓ hℓ => adversarialPert_admissible Us (F ℓ) (hε ℓ hℓ)
    have hpos := hall δ hadm
    have heq : ∑ ℓ ∈ Ls, fanMargin Us (fun i => F ℓ i + δ ℓ i) =
        (∑ ℓ ∈ Ls, fanMargin Us (F ℓ)) - ∑ ℓ ∈ Ls, ε ℓ * grossMass Us (F ℓ) := by
      rw [← Finset.sum_sub_distrib]
      exact Finset.sum_congr rfl fun ℓ _ => adversarialPert_margin_eq Us (F ℓ) (ε ℓ)
    linarith
  · intro hlt δ hadm
    have hlow : (∑ ℓ ∈ Ls, fanMargin Us (F ℓ)) - ∑ ℓ ∈ Ls, ε ℓ * grossMass Us (F ℓ) ≤
        ∑ ℓ ∈ Ls, fanMargin Us (fun i => F ℓ i + δ ℓ i) := by
      rw [← Finset.sum_sub_distrib]
      exact Finset.sum_le_sum fun ℓ hℓ => perturbed_margin_lower_bound (hadm ℓ hℓ)
    linarith

theorem layer_budgeted_boundary_zero {LIdx UIdx : Type*} (Ls : Finset LIdx) (Us : Finset UIdx)
    (F : LIdx → UIdx → ℝ) (ε : LIdx → ℝ) (hε : ∀ ℓ ∈ Ls, 0 ≤ ε ℓ)
    (heq : ∑ ℓ ∈ Ls, ε ℓ * grossMass Us (F ℓ) = ∑ ℓ ∈ Ls, fanMargin Us (F ℓ)) :
    let δ : LIdx → UIdx → ℝ := fun ℓ => adversarialPert (F ℓ) (ε ℓ)
    (∀ ℓ ∈ Ls, AdmissibleRel Us (F ℓ) (ε ℓ) (δ ℓ)) ∧
      ∑ ℓ ∈ Ls, fanMargin Us (fun i => F ℓ i + δ ℓ i) = 0 := by
  intro δ
  refine ⟨fun ℓ hℓ => adversarialPert_admissible Us (F ℓ) (hε ℓ hℓ), ?_⟩
  have hsum : ∑ ℓ ∈ Ls, fanMargin Us (fun i => F ℓ i + δ ℓ i) =
      (∑ ℓ ∈ Ls, fanMargin Us (F ℓ)) - ∑ ℓ ∈ Ls, ε ℓ * grossMass Us (F ℓ) := by
    rw [← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun ℓ _ => adversarialPert_margin_eq Us (F ℓ) (ε ℓ)
  linarith

theorem layer_budgeted_flips_above {LIdx UIdx : Type*} (Ls : Finset LIdx) (Us : Finset UIdx)
    (F : LIdx → UIdx → ℝ) (ε : LIdx → ℝ) (hε : ∀ ℓ ∈ Ls, 0 ≤ ε ℓ)
    (hgt : ∑ ℓ ∈ Ls, fanMargin Us (F ℓ) < ∑ ℓ ∈ Ls, ε ℓ * grossMass Us (F ℓ)) :
    let δ : LIdx → UIdx → ℝ := fun ℓ => adversarialPert (F ℓ) (ε ℓ)
    (∀ ℓ ∈ Ls, AdmissibleRel Us (F ℓ) (ε ℓ) (δ ℓ)) ∧
      ∑ ℓ ∈ Ls, fanMargin Us (fun i => F ℓ i + δ ℓ i) < 0 := by
  intro δ
  refine ⟨fun ℓ hℓ => adversarialPert_admissible Us (F ℓ) (hε ℓ hℓ), ?_⟩
  have hsum : ∑ ℓ ∈ Ls, fanMargin Us (fun i => F ℓ i + δ ℓ i) =
      (∑ ℓ ∈ Ls, fanMargin Us (F ℓ)) - ∑ ℓ ∈ Ls, ε ℓ * grossMass Us (F ℓ) := by
    rw [← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun ℓ _ => adversarialPert_margin_eq Us (F ℓ) (ε ℓ)
  linarith

/-- Any zero-sum layer splits its gross mass equally: `P_early = N_early = G_early / 2`. -/
theorem zero_sum_layer_posMass_eq_half_gross {ι : Type*} (s_early : Finset ι) (f : ι → ℝ)
    (hzero : fanMargin s_early f = 0) :
    posMass s_early f = grossMass s_early f / 2 ∧ negMass s_early f = grossMass s_early f / 2 := by
  have hsub := posMass_sub_negMass s_early f
  have hadd := posMass_add_negMass s_early f
  exact ⟨by linarith, by linarith⟩

/-- Zero-sum early-layer penalty: attaching any disjoint zero-sum layer preserves total margin
while strictly inflating `CS` and `κ` and strictly shrinking `flipRadius`. -/
theorem zero_sum_early_layer_penalty {ι : Type*} [DecidableEq ι]
    (s_early s_rest : Finset ι) (f : ι → ℝ)
    (hdisj : Disjoint s_early s_rest)
    (hzero : fanMargin s_early f = 0)
    (hposG : 0 < grossMass s_early f)
    (hM : 0 < fanMargin s_rest f) :
    fanMargin (s_early ∪ s_rest) f = fanMargin s_rest f ∧
    posMass (s_early ∪ s_rest) f = posMass s_rest f + grossMass s_early f / 2 ∧
    grossMass (s_early ∪ s_rest) f = grossMass s_rest f + grossMass s_early f ∧
    classShare (s_early ∪ s_rest) f = classShare s_rest f + (grossMass s_early f / 2) / fanMargin s_rest f ∧
    kappa (s_early ∪ s_rest) f = kappa s_rest f + grossMass s_early f / fanMargin s_rest f ∧
    classShare s_rest f < classShare (s_early ∪ s_rest) f ∧
    kappa s_rest f < kappa (s_early ∪ s_rest) f ∧
    flipRadius (s_early ∪ s_rest) f < flipRadius s_rest f := by
  have hmargin : fanMargin (s_early ∪ s_rest) f = fanMargin s_rest f := by
    unfold fanMargin; rw [Finset.sum_union hdisj]
    change fanMargin s_early f + fanMargin s_rest f = fanMargin s_rest f; linarith
  have hpos_early := (zero_sum_layer_posMass_eq_half_gross s_early f hzero).1
  have hpos : posMass (s_early ∪ s_rest) f = posMass s_rest f + grossMass s_early f / 2 := by
    unfold posMass; rw [Finset.sum_union hdisj]
    change posMass s_early f + posMass s_rest f = posMass s_rest f + grossMass s_early f / 2; linarith
  have hgross : grossMass (s_early ∪ s_rest) f = grossMass s_rest f + grossMass s_early f := by
    unfold grossMass; rw [Finset.sum_union hdisj]
    change grossMass s_early f + grossMass s_rest f = grossMass s_rest f + grossMass s_early f; ring
  have hcs_eq : classShare (s_early ∪ s_rest) f =
      classShare s_rest f + (grossMass s_early f / 2) / fanMargin s_rest f := by
    unfold classShare; rw [hmargin, hpos, add_div]
  have hkap_eq : kappa (s_early ∪ s_rest) f =
      kappa s_rest f + grossMass s_early f / fanMargin s_rest f := by
    unfold kappa; rw [hmargin, hgross, add_div]
  have hcs_lt : classShare s_rest f < classShare (s_early ∪ s_rest) f := by
    rw [hcs_eq]; linarith [div_pos (half_pos hposG) hM]
  have hkap_lt : kappa s_rest f < kappa (s_early ∪ s_rest) f := by
    rw [hkap_eq]; linarith [div_pos hposG hM]
  have hrad_lt : flipRadius (s_early ∪ s_rest) f < flipRadius s_rest f := by
    rw [flipRadius_eq_margin_div_grossMass, flipRadius_eq_margin_div_grossMass, hmargin, hgross]
    have hG : 0 < grossMass s_rest f := lt_of_lt_of_le hM (fanMargin_le_grossMass s_rest f)
    exact div_lt_div_of_pos_left hM hG (by linarith)
  exact ⟨hmargin, hpos, hgross, hcs_eq, hkap_eq, hcs_lt, hkap_lt, hrad_lt⟩

end ResidualDepthDynamics

/-! ## Section 3: Residual-Stream Symmetry-Breaking Ladder -/

section SymmetryBreakingLadder

/-- Finite sign-flip gauge group `{±1}^d` (order `2^d`). -/
abbrev SignFlipGauge (d : ℕ) : Type := Fin d → ℤˣ

/-- Finite permutation gauge group `S_d` (order `d!`). -/
abbrev PermGauge (d : ℕ) : Type := Equiv.Perm (Fin d)

/-- Real sign `±1` of a unit in `ℤˣ`. -/
def unitSignReal (u : ℤˣ) : ℝ := ((u : ℤ) : ℝ)

theorem unitSignReal_one : unitSignReal 1 = 1 := by simp [unitSignReal]

theorem unitSignReal_mul (u v : ℤˣ) : unitSignReal (u * v) = unitSignReal u * unitSignReal v := by
  simp [unitSignReal]

variable {d : ℕ}

def sqNorm (x : Fin d → ℝ) : ℝ := dotProduct x x

noncomputable def rmsDenom (eps : ℝ) (x : Fin d → ℝ) : ℝ :=
  Real.sqrt (sqNorm x / (d : ℝ) + eps)

noncomputable def rmsNorm (eps : ℝ) (γ : Fin d → ℝ) (x : Fin d → ℝ) : Fin d → ℝ :=
  (rmsDenom eps x)⁻¹ • (Matrix.diagonal γ *ᵥ x)

noncomputable def rmsNormScalar (eps c : ℝ) (x : Fin d → ℝ) : Fin d → ℝ :=
  rmsNorm eps (fun _ => c) x

def onesVec (d : ℕ) : Fin d → ℝ := fun _ => (1 : ℝ)

noncomputable def meanVal (x : Fin d → ℝ) : ℝ := (∑ i : Fin d, x i) / (d : ℝ)

noncomputable def centerVec (x : Fin d → ℝ) : Fin d → ℝ := fun i => x i - meanVal x

noncomputable def lnDenom (eps : ℝ) (x : Fin d → ℝ) : ℝ := rmsDenom eps (centerVec x)

noncomputable def layerNorm (eps : ℝ) (γ : Fin d → ℝ) (x : Fin d → ℝ) : Fin d → ℝ :=
  (lnDenom eps x)⁻¹ • (Matrix.diagonal γ *ᵥ centerVec x)

noncomputable def layerNormScalar (eps c : ℝ) (x : Fin d → ℝ) : Fin d → ℝ :=
  layerNorm eps (fun _ => c) x

def signDiagMatrix (σ : SignFlipGauge d) : Matrix (Fin d) (Fin d) ℝ :=
  Matrix.diagonal (fun i => unitSignReal (σ i))

def permMatrix (π : Equiv.Perm (Fin d)) : Matrix (Fin d) (Fin d) ℝ :=
  Matrix.of fun i j => if π j = i then (1 : ℝ) else 0

def signedPermMatrix (π : Equiv.Perm (Fin d)) (σ : SignFlipGauge d) :
    Matrix (Fin d) (Fin d) ℝ :=
  permMatrix π * signDiagMatrix σ

private theorem dotProduct_left_mulVec_gen {α β : Type*} [Fintype α] [Fintype β]
    (A B : Matrix β α ℝ) (x y : α → ℝ) :
    dotProduct (A *ᵥ x) (B *ᵥ y) = dotProduct x ((Aᵀ * B) *ᵥ y) := by
  rw [← Matrix.vecMul_transpose, Matrix.dotProduct_mulVec, Matrix.vecMul_vecMul,
    ← Matrix.dotProduct_mulVec]

theorem dotProduct_orthogonal (Q : Matrix (Fin d) (Fin d) ℝ) (hQ : Qᵀ * Q = 1)
    (x y : Fin d → ℝ) :
    dotProduct (Q *ᵥ x) (Q *ᵥ y) = dotProduct x y := by
  rw [dotProduct_left_mulVec_gen, hQ, Matrix.one_mulVec]

theorem sqNorm_orthogonal (Q : Matrix (Fin d) (Fin d) ℝ) (hQ : Qᵀ * Q = 1) (x : Fin d → ℝ) :
    sqNorm (Q *ᵥ x) = sqNorm x := dotProduct_orthogonal Q hQ x x

theorem sqNorm_nonneg (x : Fin d → ℝ) : 0 ≤ sqNorm x := by
  unfold sqNorm dotProduct; exact Finset.sum_nonneg fun i _ => mul_self_nonneg (x i)

theorem rmsDenom_orthogonal (eps : ℝ) (Q : Matrix (Fin d) (Fin d) ℝ) (hQ : Qᵀ * Q = 1)
    (x : Fin d → ℝ) : rmsDenom eps (Q *ᵥ x) = rmsDenom eps x := by
  unfold rmsDenom; rw [sqNorm_orthogonal Q hQ x]

theorem rmsDenom_pos {eps : ℝ} (heps : 0 < eps) (x : Fin d → ℝ) : 0 < rmsDenom eps x := by
  apply Real.sqrt_pos.mpr
  have h1 : 0 ≤ sqNorm x / (d : ℝ) := div_nonneg (sqNorm_nonneg x) (Nat.cast_nonneg d)
  linarith

theorem rmsNormScalar_eq_smul (eps c : ℝ) (x : Fin d → ℝ) :
    rmsNormScalar eps c x = (rmsDenom eps x)⁻¹ • (c • x) := by
  ext i; simp [rmsNormScalar, rmsNorm]

/-- Full `O(d)` equivariance of scalar Pre-RMSNorm. -/
theorem rmsNormScalar_orthogonal_equivariant (eps c : ℝ) (Q : Matrix (Fin d) (Fin d) ℝ)
    (hQ : Qᵀ * Q = 1) (x : Fin d → ℝ) :
    rmsNormScalar eps c (Q *ᵥ x) = Q *ᵥ rmsNormScalar eps c x := by
  rw [rmsNormScalar_eq_smul, rmsNormScalar_eq_smul, rmsDenom_orthogonal eps Q hQ x,
    Matrix.mulVec_smul, Matrix.mulVec_smul]

/-- General-gain RMSNorm orthogonal transport law. -/
theorem rmsNorm_orthogonal_transport (eps : ℝ) (γ : Fin d → ℝ)
    (Q : Matrix (Fin d) (Fin d) ℝ) (hQ : Qᵀ * Q = 1) (x : Fin d → ℝ) :
    rmsNorm eps γ (Q *ᵥ x) =
      Q *ᵥ ((rmsDenom eps x)⁻¹ • ((Qᵀ * Matrix.diagonal γ * Q) *ᵥ x)) := by
  have hQ' : Q * Qᵀ = 1 := mul_eq_one_comm.mp hQ
  unfold rmsNorm
  rw [rmsDenom_orthogonal eps Q hQ x, Matrix.mulVec_smul, Matrix.mulVec_mulVec,
    Matrix.mulVec_mulVec]
  congr 2
  rw [← Matrix.mul_assoc, ← Matrix.mul_assoc, hQ', Matrix.one_mul]

theorem meanVal_ones (hd : 0 < d) : meanVal (onesVec d) = 1 := by
  have hd0 : (d : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr hd.ne'
  simp [meanVal, onesVec, hd0]

theorem centerVec_ones (hd : 0 < d) : centerVec (onesVec d) = 0 := by
  ext i; simp [centerVec, onesVec, meanVal_ones hd]

theorem dotProduct_ones (x : Fin d → ℝ) : dotProduct (onesVec d) x = ∑ i : Fin d, x i := by
  simp [dotProduct, onesVec]

theorem sqNorm_ones : sqNorm (onesVec d) = (d : ℝ) := by
  simp [sqNorm, dotProduct, onesVec]

private lemma eq_sign_smul_ones_of_centerVec_zero (hd : 0 < d)
    (Q : Matrix (Fin d) (Fin d) ℝ) (hQ : Qᵀ * Q = 1)
    (hc0 : centerVec (Q *ᵥ onesVec d) = 0) :
    ∃ s : ℝ, s ^ 2 = 1 ∧ Q *ᵥ onesVec d = s • onesVec d := by
  have hd0 : (d : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr hd.ne'
  let s : ℝ := meanVal (Q *ᵥ onesVec d)
  have hQs : Q *ᵥ onesVec d = s • onesVec d := by
    ext i
    have hi := sub_eq_zero.mp (congrFun hc0 i)
    simp [s, onesVec, hi]
  have hsq : sqNorm (s • onesVec d) = (d : ℝ) := by
    rw [← hQs, sqNorm_orthogonal Q hQ, sqNorm_ones]
  have hsq_s : sqNorm (s • onesVec d) = s ^ 2 * (d : ℝ) := by
    simp [sqNorm, dotProduct, onesVec, sq]; ring
  exact ⟨s, mul_right_cancel₀ hd0 (by linarith), hQs⟩

/-- Exact `O(1⊥) × {±1}` equivariance characterization for mean-centering. -/
theorem centerVec_orthogonal_equivariant_iff (hd : 0 < d)
    (Q : Matrix (Fin d) (Fin d) ℝ) (hQ : Qᵀ * Q = 1) :
    (∀ x : Fin d → ℝ, centerVec (Q *ᵥ x) = Q *ᵥ centerVec x) ↔
      ∃ s : ℝ, s ^ 2 = 1 ∧ Q *ᵥ onesVec d = s • onesVec d := by
  constructor
  · intro heq
    have h1 := heq (onesVec d)
    rw [centerVec_ones hd, Matrix.mulVec_zero] at h1
    exact eq_sign_smul_ones_of_centerVec_zero hd Q hQ h1
  · rintro ⟨s, hs2, hQs⟩ x
    have hQts : Qᵀ *ᵥ onesVec d = s • onesVec d := by
      have h1 : Qᵀ *ᵥ (Q *ᵥ onesVec d) = onesVec d := by
        rw [Matrix.mulVec_mulVec, hQ, Matrix.one_mulVec]
      rw [hQs, Matrix.mulVec_smul] at h1
      have h2 := congrArg (fun v => s • v) h1
      rwa [smul_smul, ← sq, hs2, one_smul] at h2
    have hmean : meanVal (Q *ᵥ x) = s * meanVal x := by
      unfold meanVal
      have hv : onesVec d ᵥ* Q = Qᵀ *ᵥ onesVec d := by
        ext j; simp [Matrix.vecMul, Matrix.mulVec, dotProduct, mul_comm]
      rw [← dotProduct_ones, Matrix.dotProduct_mulVec, hv, hQts,
        smul_dotProduct, dotProduct_ones, smul_eq_mul, mul_div_assoc]
    have hcx : centerVec x = x - meanVal x • onesVec d := by ext i; simp [centerVec, onesVec]
    ext i
    rw [hcx, Matrix.mulVec_sub, Matrix.mulVec_smul, hQs]
    simp only [centerVec, Pi.sub_apply, Pi.smul_apply, smul_eq_mul, onesVec, hmean]; ring

/-- Exact `O(1⊥) × {±1}` equivariance characterization for scalar Pre-LayerNorm. -/
theorem layerNormScalar_orthogonal_equivariant_iff (hd : 0 < d) {eps c : ℝ}
    (heps : 0 < eps) (hc : c ≠ 0) (Q : Matrix (Fin d) (Fin d) ℝ) (hQ : Qᵀ * Q = 1) :
    (∀ x : Fin d → ℝ, layerNormScalar eps c (Q *ᵥ x) = Q *ᵥ layerNormScalar eps c x) ↔
      ∃ s : ℝ, s ^ 2 = 1 ∧ Q *ᵥ onesVec d = s • onesVec d := by
  constructor
  · intro heq
    have h1 := heq (onesVec d)
    have hln0 : layerNormScalar eps c (onesVec d) = 0 := by
      simp [layerNormScalar, layerNorm, centerVec_ones hd]
    rw [hln0, Matrix.mulVec_zero] at h1
    have hden_inv : (lnDenom eps (Q *ᵥ onesVec d))⁻¹ ≠ 0 := inv_ne_zero (rmsDenom_pos heps _).ne'
    have hc0 : centerVec (Q *ᵥ onesVec d) = 0 := by
      ext i
      have hi := congrFun h1 i
      simp only [layerNormScalar, layerNorm, Pi.smul_apply, smul_eq_mul, Matrix.mulVec_diagonal,
        Pi.zero_apply] at hi
      exact (mul_eq_zero.mp ((mul_eq_zero.mp hi).resolve_left hden_inv)).resolve_left hc
    exact eq_sign_smul_ones_of_centerVec_zero hd Q hQ hc0
  · intro hQs x
    have hcent := (centerVec_orthogonal_equivariant_iff hd Q hQ).mpr hQs x
    have hden : lnDenom eps (Q *ᵥ x) = lnDenom eps x := by
      unfold lnDenom; rw [hcent, rmsDenom_orthogonal eps Q hQ]
    unfold layerNormScalar layerNorm
    rw [hcent, hden]
    have hdiag : ∀ v : Fin d → ℝ, Matrix.diagonal (fun _ : Fin d => c) *ᵥ v = c • v := fun v => by
      ext i; simp [Matrix.mulVec_diagonal]
    rw [hdiag, hdiag, Matrix.mulVec_smul, Matrix.mulVec_smul]

theorem signDiagMatrix_transpose (σ : SignFlipGauge d) :
    (signDiagMatrix σ)ᵀ = signDiagMatrix σ := by simp [signDiagMatrix]

theorem signDiagMatrix_orthogonal (σ : SignFlipGauge d) :
    (signDiagMatrix σ)ᵀ * signDiagMatrix σ = 1 := by
  rw [signDiagMatrix_transpose]
  ext i j
  by_cases hij : i = j
  · subst hij
    simp only [signDiagMatrix, Matrix.diagonal_mul_diagonal, Matrix.diagonal_apply_eq,
      Matrix.one_apply_eq]
    rcases Int.units_eq_one_or (σ i) with h | h <;> simp [unitSignReal, h]
  · simp [signDiagMatrix, hij]

theorem signDiagMatrix_one : signDiagMatrix (1 : SignFlipGauge d) = 1 := by
  ext i j; by_cases hij : i = j
  · subst hij; simp [signDiagMatrix, unitSignReal_one]
  · simp [signDiagMatrix, hij]

theorem signDiagMatrix_mul (σ τ : SignFlipGauge d) :
    signDiagMatrix (σ * τ) = signDiagMatrix σ * signDiagMatrix τ := by
  ext i j; by_cases hij : i = j
  · subst hij; simp [signDiagMatrix, unitSignReal_mul]
  · simp [signDiagMatrix, hij]

theorem card_signFlipGauge_eq_two_pow (d : ℕ) :
    Fintype.card (SignFlipGauge d) = 2 ^ d := by
  have h2 : Fintype.card ℤˣ = 2 := by decide
  simp [SignFlipGauge, Fintype.card_pi, h2]

/-- Exact `{±1}^d` commutant of distinct-gain `diag(γ)` in `O(d)`. -/
theorem orthogonal_commutes_distinct_diagonal_iff (γ : Fin d → ℝ) (hγ : Function.Injective γ)
    (Q : Matrix (Fin d) (Fin d) ℝ) (hQ : Qᵀ * Q = 1) :
    Q * Matrix.diagonal γ = Matrix.diagonal γ * Q ↔
      ∃ σ : SignFlipGauge d, Q = signDiagMatrix σ := by
  constructor
  · intro hcomm
    have hoff : ∀ i j : Fin d, i ≠ j → Q i j = 0 := fun i j hij => by
      have h := congrFun (congrFun hcomm i) j
      simp only [Matrix.mul_diagonal, Matrix.diagonal_mul] at h
      exact (mul_eq_zero.mp (show Q i j * (γ j - γ i) = 0 by linarith)).resolve_right
        (sub_ne_zero.mpr fun heq => hij (hγ heq).symm)
    have hdiag_sq : ∀ i : Fin d, Q i i = 1 ∨ Q i i = -1 := fun i => by
      have h := congrFun (congrFun hQ i) i
      simp only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply_eq] at h
      rw [Finset.sum_eq_single i] at h
      · exact sq_eq_one_iff.mp (by nlinarith)
      · intro k _ hki; rw [hoff k i hki, mul_zero]
      · intro hi; exact absurd (Finset.mem_univ i) hi
    refine ⟨fun i => if Q i i = 1 then (1 : ℤˣ) else (-1 : ℤˣ), ?_⟩
    ext i j
    by_cases hij : i = j
    · subst hij
      rcases hdiag_sq i with h1 | hm1
      · simp [signDiagMatrix, h1, unitSignReal]
      · norm_num [signDiagMatrix, hm1, unitSignReal]
    · simp [signDiagMatrix, hij, hoff i j hij]
  · rintro ⟨σ, rfl⟩
    ext i j
    by_cases hij : i = j <;> simp [signDiagMatrix, hij, mul_comm]

/-- Exact `{±1}^d` equivariance collapse of distinct-gain RMSNorm. -/
theorem rmsNorm_distinct_gain_equivariant_iff {eps : ℝ} (heps : 0 < eps)
    (γ : Fin d → ℝ) (hγ : Function.Injective γ)
    (Q : Matrix (Fin d) (Fin d) ℝ) (hQ : Qᵀ * Q = 1) :
    (∀ x : Fin d → ℝ, rmsNorm eps γ (Q *ᵥ x) = Q *ᵥ rmsNorm eps γ x) ↔
      ∃ σ : SignFlipGauge d, Q = signDiagMatrix σ := by
  rw [← orthogonal_commutes_distinct_diagonal_iff γ hγ Q hQ]
  constructor
  · intro heq
    have hmul : ∀ x : Fin d → ℝ, Matrix.diagonal γ *ᵥ (Q *ᵥ x) = Q *ᵥ (Matrix.diagonal γ *ᵥ x) := by
      intro x
      have hx := heq x
      unfold rmsNorm at hx
      rw [rmsDenom_orthogonal eps Q hQ x, Matrix.mulVec_smul] at hx
      have h2 := congrArg (fun v => rmsDenom eps x • v) hx
      simpa [smul_smul, mul_inv_cancel₀ (rmsDenom_pos heps x).ne'] using h2
    ext i j
    have hj := congrFun (hmul (Pi.single j 1)) i
    rw [Matrix.mulVec_mulVec, Matrix.mulVec_mulVec] at hj
    simpa [Matrix.mulVec_single, Matrix.col_apply] using hj.symm
  · intro hcomm x
    unfold rmsNorm
    rw [rmsDenom_orthogonal eps Q hQ x, Matrix.mulVec_smul, Matrix.mulVec_mulVec,
      Matrix.mulVec_mulVec, hcomm]

theorem permMatrix_mulVec (π : Equiv.Perm (Fin d)) (x : Fin d → ℝ) :
    permMatrix π *ᵥ x = fun i => x (π⁻¹ i) := by
  ext i
  simp only [permMatrix, Matrix.mulVec, dotProduct, Matrix.of_apply]
  rw [Finset.sum_eq_single (π⁻¹ i)]
  · simp
  · intro j _ hj; simp [show π j ≠ i from fun h => hj (by rw [← h]; simp)]
  · intro h; exact absurd (Finset.mem_univ _) h

theorem permMatrix_transpose (π : Equiv.Perm (Fin d)) :
    (permMatrix π)ᵀ = permMatrix π⁻¹ := by
  ext i j
  simp only [Matrix.transpose_apply, permMatrix, Matrix.of_apply]
  by_cases h : π i = j
  · subst h; simp
  · rw [if_neg h, if_neg (fun heq => h (by rw [← heq]; simp))]

theorem permMatrix_mul (π ρ : Equiv.Perm (Fin d)) :
    permMatrix (π * ρ) = permMatrix π * permMatrix ρ := by
  ext i j
  simp only [permMatrix, Matrix.mul_apply, Matrix.of_apply]
  rw [Finset.sum_eq_single (ρ j)]
  · simp [Equiv.Perm.mul_apply]
  · intro k _ hk; simp [Ne.symm hk]
  · intro h; exact absurd (Finset.mem_univ _) h

theorem permMatrix_one : permMatrix (1 : Equiv.Perm (Fin d)) = 1 := by
  ext i j
  by_cases hij : i = j
  · subst hij; simp [permMatrix]
  · simp [permMatrix, hij, Ne.symm hij]

theorem permMatrix_orthogonal (π : Equiv.Perm (Fin d)) :
    (permMatrix π)ᵀ * permMatrix π = 1 := by
  rw [permMatrix_transpose, ← permMatrix_mul, inv_mul_cancel, permMatrix_one]

theorem signedPermMatrix_orthogonal (π : Equiv.Perm (Fin d)) (σ : SignFlipGauge d) :
    (signedPermMatrix π σ)ᵀ * signedPermMatrix π σ = 1 := by
  unfold signedPermMatrix
  rw [Matrix.transpose_mul, Matrix.mul_assoc, ← Matrix.mul_assoc (permMatrix π)ᵀ,
    permMatrix_orthogonal, Matrix.one_mul, signDiagMatrix_orthogonal]

theorem signedPermMatrix_mulVec (π : Equiv.Perm (Fin d)) (σ : SignFlipGauge d) (x : Fin d → ℝ) :
    signedPermMatrix π σ *ᵥ x = fun i => unitSignReal (σ (π⁻¹ i)) * x (π⁻¹ i) := by
  unfold signedPermMatrix
  rw [← Matrix.mulVec_mulVec, permMatrix_mulVec]
  ext i; simp [signDiagMatrix, Matrix.mulVec_diagonal]

/-- Hyperoctahedral `B_d` transport for per-channel RMSNorm (`γ ↦ γ ∘ π⁻¹`). -/
theorem rmsNorm_signedPerm_transport (eps : ℝ) (γ : Fin d → ℝ)
    (π : Equiv.Perm (Fin d)) (σ : SignFlipGauge d) (x : Fin d → ℝ) :
    rmsNorm eps (fun i => γ (π⁻¹ i)) (signedPermMatrix π σ *ᵥ x) =
      signedPermMatrix π σ *ᵥ rmsNorm eps γ x := by
  unfold rmsNorm
  rw [rmsDenom_orthogonal eps _ (signedPermMatrix_orthogonal π σ) x, Matrix.mulVec_smul]
  congr 1; ext i; simp only [signedPermMatrix_mulVec, Matrix.mulVec_diagonal]; ring

/-- LayerNorm collapses signed permutations `B_d` to uniform-sign permutations `{±1} × S_d`. -/
theorem signedPermMatrix_preserves_ones_iff (π : Equiv.Perm (Fin d)) (σ : SignFlipGauge d)
    (s : ℝ) :
    signedPermMatrix π σ *ᵥ onesVec d = s • onesVec d ↔ ∀ j : Fin d, unitSignReal (σ j) = s := by
  constructor
  · intro h j; simpa [signedPermMatrix_mulVec, onesVec] using congrFun h (π j)
  · intro hall; ext i; rw [signedPermMatrix_mulVec]
    simp only [onesVec, mul_one, Pi.smul_apply, smul_eq_mul]; exact hall (π⁻¹ i)

end SymmetryBreakingLadder

/-! ## Section 4: Full Modern Transformer Block Gauge Equivariance & Discrete Orbit Descent -/

section FullBlockGaugeDescent

/-! ### RoPE Commutant & Multi-Head `4m² → 2m` DoF Collapse -/

noncomputable def rot2 (θ : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![Real.cos θ, -Real.sin θ; Real.sin θ, Real.cos θ]

def conformal2 (a b : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![a, -b; b, a]

def IsConformal2 (M : Matrix (Fin 2) (Fin 2) ℝ) : Prop :=
  M 0 0 = M 1 1 ∧ M 0 1 = -M 1 0

private theorem rot2_zero : rot2 0 = 1 := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [rot2]

private theorem rot2_add (θ φ : ℝ) : rot2 (θ + φ) = rot2 θ * rot2 φ := by
  ext i j; fin_cases i <;> fin_cases j <;>
    simp [rot2, Matrix.mul_apply, Fin.sum_univ_two, Real.cos_add, Real.sin_add] <;> ring

private theorem rot2_transpose (θ : ℝ) : (rot2 θ)ᵀ = rot2 (-θ) := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [rot2, Real.cos_neg, Real.sin_neg]

private theorem transpose_mul_rot2 (θ : ℝ) : (rot2 θ)ᵀ * rot2 θ = 1 := by
  rw [rot2_transpose, ← rot2_add, neg_add_cancel, rot2_zero]

private theorem rot2_sq (θ : ℝ) : rot2 θ * rot2 θ = (2 * Real.cos θ) • rot2 θ - 1 := by
  ext i j
  have hsc := Real.sin_sq_add_cos_sq θ
  fin_cases i <;> fin_cases j <;> simp [rot2, Matrix.mul_apply, Fin.sum_univ_two] <;> nlinarith

private theorem conformal2_one : conformal2 1 0 = 1 := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [conformal2]

private theorem conformal2_add (a b c d : ℝ) :
    conformal2 a b + conformal2 c d = conformal2 (a + c) (b + d) := by
  ext i j; fin_cases i <;> fin_cases j <;> (simp [conformal2]; try ring)

private theorem conformal2_smul (r a b : ℝ) :
    r • conformal2 a b = conformal2 (r * a) (r * b) := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [conformal2]

private theorem conformal2_mul (a b c d : ℝ) :
    conformal2 a b * conformal2 c d = conformal2 (a * c - b * d) (a * d + b * c) := by
  ext i j; fin_cases i <;> fin_cases j <;>
    simp [conformal2, Matrix.mul_apply, Fin.sum_univ_two] <;> ring

private theorem rot2_commutant_iff (θ : ℝ) (hsin : Real.sin θ ≠ 0) (M : Matrix (Fin 2) (Fin 2) ℝ) :
    M * rot2 θ = rot2 θ * M ↔ IsConformal2 M := by
  constructor
  · intro h
    have h00 := congrFun (congrFun h 0) 0
    have h01 := congrFun (congrFun h 0) 1
    simp only [Matrix.mul_apply, Fin.sum_univ_two, rot2, Matrix.of_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one] at h00 h01
    have h1 : Real.sin θ * (M 0 1 + M 1 0) = 0 := by linarith
    have h2 : Real.sin θ * (M 1 1 - M 0 0) = 0 := by linarith
    exact ⟨by linarith [(mul_eq_zero.mp h2).resolve_left hsin],
      by linarith [(mul_eq_zero.mp h1).resolve_left hsin]⟩
  · rintro ⟨h00, h01⟩
    ext i j; fin_cases i <;> fin_cases j <;>
      simp [Matrix.mul_apply, Fin.sum_univ_two, rot2, h00, h01] <;> ring

private theorem rot2_intertwiner_zero (θ φ : ℝ) (hcos : Real.cos θ ≠ Real.cos φ)
    (B : Matrix (Fin 2) (Fin 2) ℝ) (h : B * rot2 φ = rot2 θ * B) : B = 0 := by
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
    _ = 0 := by rw [hRB, Matrix.mul_zero]

noncomputable def ropeMatrix {m : ℕ} (θ : Fin m → ℝ) :
    Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ :=
  fun p q => if p.1 = q.1 then rot2 (θ p.1) p.2 q.2 else 0

def blockConformal {m : ℕ} (z : Fin m → ℂ) :
    Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ :=
  fun p q => if p.1 = q.1 then conformal2 (z p.1).re (z p.1).im p.2 q.2 else 0

private def blockOf {m : ℕ} (G : Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ) (a b : Fin m) :
    Matrix (Fin 2) (Fin 2) ℝ := fun r c => G (a, r) (b, c)

theorem blockConformal_one {m : ℕ} : blockConformal (1 : Fin m → ℂ) = 1 := by
  ext ⟨a, r⟩ ⟨b, c⟩
  by_cases hab : a = b
  · subst hab; simp [blockConformal, conformal2_one, Matrix.one_apply]
  · simp [blockConformal, hab]

theorem blockConformal_add {m : ℕ} (z w : Fin m → ℂ) :
    blockConformal (z + w) = blockConformal z + blockConformal w := by
  ext ⟨a, r⟩ ⟨b, c⟩
  by_cases hab : a = b
  · subst hab
    simp only [blockConformal, ↓reduceIte, Pi.add_apply, Complex.add_re, Complex.add_im,
      Matrix.add_apply, ← conformal2_add]
  · simp [blockConformal, hab]

theorem blockConformal_smul {m : ℕ} (r : ℝ) (z : Fin m → ℂ) :
    blockConformal (r • z) = r • blockConformal z := by
  ext ⟨a, i⟩ ⟨b, j⟩
  by_cases hab : a = b
  · subst hab
    simp only [blockConformal, ↓reduceIte, Pi.smul_apply, Complex.real_smul, Complex.mul_re,
      Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero, Complex.mul_im, add_zero,
      Matrix.smul_apply, smul_eq_mul, ← conformal2_smul]
  · simp [blockConformal, hab]

theorem blockConformal_mul {m : ℕ} (z w : Fin m → ℂ) :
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
  · intro x _ hxa; simp [Ne.symm hxa]
  · intro h; exact absurd (Finset.mem_univ a) h

theorem blockConformal_injective {m : ℕ} : Function.Injective (blockConformal (m := m)) := by
  intro z w h
  funext a
  have hre := congrFun (congrFun h (a, 0)) (a, 0)
  have him := congrFun (congrFun h (a, 1)) (a, 0)
  simp only [blockConformal, ↓reduceIte, conformal2, Matrix.of_apply, Matrix.cons_val_zero,
    Matrix.cons_val_one, Matrix.cons_val_fin_one] at hre him
  exact Complex.ext hre him

theorem blockConformal_transpose {m : ℕ} (z : Fin m → ℂ) :
    (blockConformal z)ᵀ = blockConformal (fun a => star (z a)) := by
  ext ⟨a, r⟩ ⟨b, c⟩
  by_cases hab : a = b
  · subst hab; fin_cases r <;> fin_cases c <;> simp [blockConformal, conformal2]
  · simp [blockConformal, hab, Ne.symm hab]

theorem ropeMatrix_eq_blockConformal {m : ℕ} (θ : Fin m → ℝ) :
    ropeMatrix θ = blockConformal (fun a => ⟨Real.cos (θ a), Real.sin (θ a)⟩) := by
  ext ⟨a, r⟩ ⟨b, c⟩
  by_cases hab : a = b
  · subst hab; fin_cases r <;> fin_cases c <;> simp [ropeMatrix, rot2, blockConformal, conformal2]
  · simp [ropeMatrix, blockConformal, hab]

theorem blockConformal_comm_ropeMatrix {m : ℕ} (z : Fin m → ℂ) (θ : Fin m → ℝ) :
    blockConformal z * ropeMatrix θ = ropeMatrix θ * blockConformal z := by
  rw [ropeMatrix_eq_blockConformal, ← blockConformal_mul, ← blockConformal_mul, mul_comm]

/-- Exact RoPE `QK` commutant invariance under `(ℂˣ)^m`. -/
theorem rope_qk_blockConformal_invariant {m : ℕ} (ω : Fin m → ℝ) (u : Fin m → ℂˣ)
    (p k : ℤ) (q x : Fin m × Fin 2 → ℝ) :
    let R : ℤ → Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ :=
      fun t => ropeMatrix (fun a => (t : ℝ) * ω a)
    let G := blockConformal (fun a => (u a : ℂ))
    let Ginv := blockConformal (fun a => ((u a)⁻¹ : ℂ))
    dotProduct (R p *ᵥ (G *ᵥ q)) (R k *ᵥ (Ginvᵀ *ᵥ x)) =
      dotProduct (R p *ᵥ q) (R k *ᵥ x) := by
  intro R G Ginv
  have hGp : R p * G = G * R p := (blockConformal_comm_ropeMatrix _ _).symm
  have hGk : R k * Ginvᵀ = Ginvᵀ * R k := by
    dsimp only [R, Ginv]; rw [blockConformal_transpose]
    exact (blockConformal_comm_ropeMatrix _ _).symm
  have hGGinv : Ginv * G = 1 := by
    dsimp only [G, Ginv]; rw [← blockConformal_mul]
    convert blockConformal_one (m := m); funext a; simp
  rw [Matrix.mulVec_mulVec, hGp, Matrix.mulVec_mulVec, hGk,
    ← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec,
    ← Matrix.vecMul_transpose, Matrix.dotProduct_mulVec, Matrix.vecMul_vecMul,
    ← Matrix.dotProduct_mulVec, ← Matrix.transpose_mul, hGGinv,
    Matrix.transpose_one, Matrix.one_mulVec]

def ropeCommutant {m : ℕ} (θ : Fin m → ℝ) :
    Submodule ℝ (Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ) where
  carrier := {G | G * ropeMatrix θ = ropeMatrix θ * G}
  add_mem' {A B} hA hB := by
    change (A + B) * ropeMatrix θ = ropeMatrix θ * (A + B)
    rw [Matrix.add_mul, Matrix.mul_add, hA, hB]
  zero_mem' := by change 0 * ropeMatrix θ = ropeMatrix θ * 0; simp
  smul_mem' r {A} hA := by
    change (r • A) * ropeMatrix θ = ropeMatrix θ * (r • A)
    rw [Matrix.smul_mul, Matrix.mul_smul, hA]

def ropeCommutantUnits {m : ℕ} (θ : Fin m → ℝ) :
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

private theorem rope_commutant_iff_mem_range_blockConformal {m : ℕ} (θ : Fin m → ℝ)
    (hsin : ∀ a : Fin m, Real.sin (θ a) ≠ 0)
    (hcos : ∀ a b : Fin m, a ≠ b → Real.cos (θ a) ≠ Real.cos (θ b))
    (G : Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ) :
    G * ropeMatrix θ = ropeMatrix θ * G ↔ ∃ z : Fin m → ℂ, G = blockConformal z := by
  have hmulR : ∀ a b : Fin m, blockOf (G * ropeMatrix θ) a b = blockOf G a b * rot2 (θ b) := by
    intro a b; ext r c
    simp only [blockOf, Matrix.mul_apply, Fintype.sum_prod_type, ropeMatrix]
    rw [Finset.sum_eq_single b]
    · simp
    · intro x _ hxb; simp [hxb]
    · intro h; exact absurd (Finset.mem_univ b) h
  have hRmul : ∀ a b : Fin m, blockOf (ropeMatrix θ * G) a b = rot2 (θ a) * blockOf G a b := by
    intro a b; ext r c
    simp only [blockOf, Matrix.mul_apply, Fintype.sum_prod_type, ropeMatrix]
    rw [Finset.sum_eq_single a]
    · simp
    · intro x _ hxa; simp [Ne.symm hxa]
    · intro h; exact absurd (Finset.mem_univ a) h
  constructor
  · intro hcomm
    have hblk : ∀ a b : Fin m, blockOf G a b * rot2 (θ b) = rot2 (θ a) * blockOf G a b := by
      intro a b; rw [← hmulR, ← hRmul, hcomm]
    have hoff : ∀ a b : Fin m, a ≠ b → blockOf G a b = 0 :=
      fun a b hab => rot2_intertwiner_zero (θ a) (θ b) (hcos a b hab) (blockOf G a b) (hblk a b)
    have hdiag : ∀ a : Fin m, IsConformal2 (blockOf G a a) :=
      fun a => (rot2_commutant_iff (θ a) (hsin a) (blockOf G a a)).mp (hblk a a)
    refine ⟨fun a => ⟨G (a, 0) (a, 0), G (a, 1) (a, 0)⟩, ?_⟩
    ext ⟨a, r⟩ ⟨b, c⟩
    by_cases hab : a = b
    · subst hab; rcases hdiag a with ⟨h00, h01⟩; dsimp [blockOf] at h00 h01
      fin_cases r <;> fin_cases c <;> simp [blockConformal, conformal2, h00, h01]
    · simpa [blockOf, blockConformal, hab] using congrFun (congrFun (hoff a b hab) r) c
  · rintro ⟨z, rfl⟩; exact blockConformal_comm_ropeMatrix z θ

noncomputable def ropeCommutantLinearEquiv {m : ℕ} (θ : Fin m → ℝ)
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

noncomputable def ropeCommutantUnitsEquiv {m : ℕ} (θ : Fin m → ℝ)
    (hsin : ∀ a : Fin m, Real.sin (θ a) ≠ 0)
    (hcos : ∀ a b : Fin m, a ≠ b → Real.cos (θ a) ≠ Real.cos (θ b)) :
    (Fin m → ℂˣ) ≃* ropeCommutantUnits θ :=
  MulEquiv.ofBijective
    ({ toFun := fun u =>
         ⟨⟨blockConformal (fun a => (u a : ℂ)),
           blockConformal (fun a => (↑(u a)⁻¹ : ℂ)),
           by rw [← blockConformal_mul]; convert blockConformal_one; ext a; simp,
           by rw [← blockConformal_mul]; convert blockConformal_one; ext a; simp⟩,
          (rope_commutant_iff_mem_range_blockConformal θ hsin hcos _).mpr ⟨fun a => (u a : ℂ), rfl⟩⟩
       map_one' := by
         apply Subtype.ext; apply Units.ext
         change blockConformal (fun _ : Fin m => (1 : ℂ)) = 1; exact blockConformal_one
       map_mul' := fun u v => by
         apply Subtype.ext; apply Units.ext
         change blockConformal (fun a => (u a : ℂ) * (v a : ℂ)) =
           blockConformal (fun a => (u a : ℂ)) * blockConformal (fun a => (v a : ℂ))
         exact blockConformal_mul _ _ } : (Fin m → ℂˣ) →* ropeCommutantUnits θ)
    ⟨fun u v h => by
       have hval : blockConformal (fun a => (u a : ℂ)) = blockConformal (fun a => (v a : ℂ)) :=
         congrArg (fun x : ropeCommutantUnits θ => x.val.val) h
       have hfun := blockConformal_injective hval
       funext a; exact Units.ext (congrFun hfun a),
     fun ⟨G, hG⟩ => by
       have hG_comm : (G : Matrix _ _ ℝ) * ropeMatrix θ = ropeMatrix θ * (G : Matrix _ _ ℝ) := hG
       have hGinv_comm :
           (↑G⁻¹ : Matrix _ _ ℝ) * ropeMatrix θ = ropeMatrix θ * (↑G⁻¹ : Matrix _ _ ℝ) :=
         (ropeCommutantUnits θ).inv_mem hG
       obtain ⟨z, hz⟩ := (rope_commutant_iff_mem_range_blockConformal θ hsin hcos (G : Matrix _ _ ℝ)).mp hG_comm
       obtain ⟨w, hw⟩ := (rope_commutant_iff_mem_range_blockConformal θ hsin hcos (↑G⁻¹ : Matrix _ _ ℝ)).mp hGinv_comm
       have hzw : z * w = 1 := blockConformal_injective (by
         rw [blockConformal_mul, ← hz, ← hw, ← Units.val_mul, mul_inv_cancel, Units.val_one, blockConformal_one])
       have hwz : w * z = 1 := blockConformal_injective (by
         rw [blockConformal_mul, ← hw, ← hz, ← Units.val_mul, inv_mul_cancel, Units.val_one, blockConformal_one])
       refine ⟨fun a => ⟨z a, w a, congrFun hzw a, congrFun hwz a⟩, ?_⟩
       apply Subtype.ext; apply Units.ext; exact hz.symm⟩

/-- Multi-head RoPE DoF collapse (`h * 4m² → h * 2m`). -/
theorem multiHead_ropeCommutant_finrank_collapse (h m : ℕ) (ω : Fin h → Fin m → ℝ)
    (hsin : ∀ a p, Real.sin (ω a p) ≠ 0)
    (hcos : ∀ a p q, p ≠ q → Real.cos (ω a p) ≠ Real.cos (ω a q)) :
    Module.finrank ℝ (Fin h → Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ) = h * (4 * m ^ 2) ∧
      Module.finrank ℝ (∀ a : Fin h, ropeCommutant (ω a)) = h * (2 * m) := by
  constructor <;> rw [Module.finrank_pi_fintype]
  · have hmat : Module.finrank ℝ (Matrix (Fin m × Fin 2) (Fin m × Fin 2) ℝ) = 4 * m ^ 2 := by
      rw [Module.finrank_matrix, Module.finrank_self, Fintype.card_prod, Fintype.card_fin, Fintype.card_fin]; ring
    simp [hmat]
  · have hrc : ∀ a : Fin h, Module.finrank ℝ (ropeCommutant (ω a)) = 2 * m := fun a => by
      rw [← (ropeCommutantLinearEquiv (ω a) (hsin a) (hcos a)).finrank_eq, Module.finrank_pi_fintype,
        Complex.finrank_real_complex, Finset.sum_const, Finset.card_univ, Fintype.card_fin, smul_eq_mul]; ring
    simp [hrc]

/-- Multi-head RoPE unit group isomorphism `((ℂˣ)^m)^h ≃* G_RoPE^h`. -/
noncomputable def multiHead_ropeCommutantUnitsEquiv (h m : ℕ) (ω : Fin h → Fin m → ℝ)
    (hsin : ∀ a p, Real.sin (ω a p) ≠ 0)
    (hcos : ∀ a p q, p ≠ q → Real.cos (ω a p) ≠ Real.cos (ω a q)) :
    (Fin h → Fin m → ℂˣ) ≃* (∀ a : Fin h, ropeCommutantUnits (ω a)) :=
  MulEquiv.piCongrRight fun a => ropeCommutantUnitsEquiv (ω a) (hsin a) (hcos a)

/-! ### Top-`k` Router Polytope Gauge Equivariance -/

def TopKCone {V ι : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    (W : ι → V) (S : Finset ι) : Set V :=
  {x : V | ∀ i ∈ S, ∀ j ∉ S, 0 < inner ℝ (W i - W j) x}

def wallPairs {ι : Type*} [Fintype ι] [DecidableEq ι] (S : Finset ι) : Finset (ι × ι) :=
  S ×ˢ Sᶜ

noncomputable def wallDist {V ι : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    (W : ι → V) (x : V) (p : ι × ι) : ℝ :=
  inner ℝ (W p.1 - W p.2) x / ‖W p.1 - W p.2‖

noncomputable def topKRadius {V ι : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    [Fintype ι] [DecidableEq ι] (W : ι → V) (S : Finset ι)
    (hwall : (wallPairs S).Nonempty) (x : V) : ℝ :=
  (wallPairs S).inf' hwall (wallDist W x)

noncomputable def orthLinearIsometryEquiv {d : ℕ} (Q : Matrix (Fin d) (Fin d) ℝ)
    (hQ : Qᵀ * Q = 1) :
    EuclideanSpace ℝ (Fin d) ≃ₗᵢ[ℝ] EuclideanSpace ℝ (Fin d) :=
  let hQ' : Q * Qᵀ = 1 := mul_eq_one_comm.mp hQ
  { toLinearEquiv :=
      LinearEquiv.ofLinear
        { toFun := fun v => WithLp.toLp 2 (Q *ᵥ WithLp.ofLp v)
          map_add' := fun u v => by ext i; exact congrFun (Matrix.mulVec_add Q _ _) i
          map_smul' := fun r u => by ext i; exact congrFun (Matrix.mulVec_smul Q r _) i }
        { toFun := fun v => WithLp.toLp 2 (Qᵀ *ᵥ WithLp.ofLp v)
          map_add' := fun u v => by ext i; exact congrFun (Matrix.mulVec_add Qᵀ _ _) i
          map_smul' := fun r u => by ext i; exact congrFun (Matrix.mulVec_smul Qᵀ r _) i }
        (by ext v i; change (Q *ᵥ (Qᵀ *ᵥ WithLp.ofLp v)) i = _; rw [Matrix.mulVec_mulVec, hQ', Matrix.one_mulVec]; rfl)
        (by ext v i; change (Qᵀ *ᵥ (Q *ᵥ WithLp.ofLp v)) i = _; rw [Matrix.mulVec_mulVec, hQ, Matrix.one_mulVec]; rfl)
    norm_map' := fun v => by
      change ‖WithLp.toLp 2 (Q *ᵥ WithLp.ofLp v)‖ = ‖v‖
      have hnorm_sq : ∀ w : EuclideanSpace ℝ (Fin d), ‖w‖ ^ 2 = sqNorm (WithLp.ofLp w) := fun w => by
        rw [EuclideanSpace.norm_sq_eq]; unfold sqNorm dotProduct
        exact Finset.sum_congr rfl fun i _ => by rw [Real.norm_eq_abs, sq_abs, sq]
      have hsq : ‖WithLp.toLp 2 (Q *ᵥ WithLp.ofLp v)‖ ^ 2 = ‖v‖ ^ 2 := by
        rw [hnorm_sq, hnorm_sq, sqNorm_orthogonal Q hQ]
      nlinarith [norm_nonneg (WithLp.toLp 2 (Q *ᵥ WithLp.ofLp v)), norm_nonneg v] }

/-- Exact Top-`k` cone equivariance under `(α > 0, shift c, Q ∈ O(d), S_E)`. -/
theorem moeRouter_topKCone_equivariant {d E : ℕ} (W_r : Matrix (Fin E) (Fin d) ℝ)
    (S : Finset (Fin E)) (α : ℝ) (hα : 0 < α) (c : Fin d → ℝ)
    (Q : Matrix (Fin d) (Fin d) ℝ) (hQ : Qᵀ * Q = 1) (π_E : Equiv.Perm (Fin E))
    (x : Fin d → ℝ) :
    let W_r' : Fin E → EuclideanSpace ℝ (Fin d) :=
      fun e => WithLp.toLp 2 (α • (Q *ᵥ W_r (π_E⁻¹ e)) + c)
    let W_r0 : Fin E → EuclideanSpace ℝ (Fin d) := fun e => WithLp.toLp 2 (W_r e)
    WithLp.toLp 2 (Q *ᵥ x) ∈ TopKCone W_r' (S.map π_E.toEmbedding) ↔
      WithLp.toLp 2 x ∈ TopKCone W_r0 S := by
  intro W_r' W_r0
  let Qi := orthLinearIsometryEquiv Q hQ
  have hdiff : ∀ i j : Fin E,
      inner ℝ (W_r' (π_E i) - W_r' (π_E j)) (WithLp.toLp 2 (Q *ᵥ x)) =
        α * inner ℝ (W_r0 i - W_r0 j) (WithLp.toLp 2 x) := by
    intro i j
    have hvec : W_r' (π_E i) - W_r' (π_E j) = α • Qi (W_r0 i - W_r0 j) := by
      ext k
      simp [W_r', W_r0, Qi, orthLinearIsometryEquiv, Matrix.mulVec_sub]
      ring
    rw [hvec, real_inner_smul_left]
    change α * inner ℝ (Qi (W_r0 i - W_r0 j)) (Qi (WithLp.toLp 2 x)) = _
    rw [Qi.inner_map_map]
  constructor
  · intro h i hi j hj
    have hj' : π_E j ∉ S.map π_E.toEmbedding := by
      intro hm; rcases Finset.mem_map.mp hm with ⟨k, hk, hkeq⟩
      exact hj (by rw [← π_E.injective hkeq]; exact hk)
    have hpos := h (π_E i) (Finset.mem_map_of_mem _ hi) (π_E j) hj'
    rw [hdiff i j] at hpos
    exact (mul_pos_iff_of_pos_left hα).mp hpos
  · intro h i' hi' j' hj'
    rcases Finset.mem_map.mp hi' with ⟨i, hi, rfl⟩
    have hj : π_E⁻¹ j' ∉ S := fun hm => hj' (Finset.mem_map.mpr ⟨_, hm, π_E.apply_symm_apply j'⟩)
    have hinv : π_E (π_E⁻¹ j') = j' := by simp
    simp only [Equiv.toEmbedding_apply]
    rw [← hinv, hdiff i (π_E⁻¹ j')]
    exact mul_pos hα (h i hi (π_E⁻¹ j') hj)

/-- Exact wall-distance radius invariance under `(α > 0, shift c, Q ∈ O(d))`. -/
theorem moeRouter_topKRadius_invariant {d E : ℕ} (W_r : Matrix (Fin E) (Fin d) ℝ)
    (S : Finset (Fin E)) (hwall : (wallPairs S).Nonempty)
    (α : ℝ) (hα : 0 < α) (c : Fin d → ℝ)
    (Q : Matrix (Fin d) (Fin d) ℝ) (hQ : Qᵀ * Q = 1) (x : Fin d → ℝ) :
    let W_r' : Fin E → EuclideanSpace ℝ (Fin d) :=
      fun e => WithLp.toLp 2 (α • (Q *ᵥ W_r e) + c)
    let W_r0 : Fin E → EuclideanSpace ℝ (Fin d) := fun e => WithLp.toLp 2 (W_r e)
    topKRadius W_r' S hwall (WithLp.toLp 2 (Q *ᵥ x)) =
      topKRadius W_r0 S hwall (WithLp.toLp 2 x) := by
  intro W_r' W_r0
  let Qi := orthLinearIsometryEquiv Q hQ
  refine Finset.inf'_congr hwall rfl fun p _ => ?_
  unfold wallDist
  have hvec : W_r' p.1 - W_r' p.2 = α • Qi (W_r0 p.1 - W_r0 p.2) := by
    ext k
    simp [W_r', W_r0, Qi, orthLinearIsometryEquiv, Matrix.mulVec_sub]
    ring
  rw [hvec, real_inner_smul_left, norm_smul, Real.norm_eq_abs, abs_of_pos hα, Qi.norm_map]
  change (α * inner ℝ (Qi (W_r0 p.1 - W_r0 p.2)) (Qi (WithLp.toLp 2 x))) / (α * ‖W_r0 p.1 - W_r0 p.2‖) = _
  rw [Qi.inner_map_map, mul_div_mul_left _ _ hα.ne']

/-! ### Complete Modern Transformer Block & Composite Gauge Action -/

noncomputable def rowSoftmax {Q K : Type*} [Fintype K] (L : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  Real.exp (L i j) / ∑ k : K, Real.exp (L i k)

noncomputable def rowCenter {Q K : Type*} [Fintype K] (M : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  M i j - (∑ k : K, M i k) / (Fintype.card K : ℝ)

noncomputable def colCenter {Q K : Type*} [Fintype Q] (M : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  M i j - (∑ q : Q, M q j) / (Fintype.card Q : ℝ)

noncomputable def intrinsicInteraction {Q K : Type*} [Fintype Q] [Fintype K]
    (A : Q → K → ℝ) : Q → K → ℝ :=
  colCenter (rowCenter (fun i j => Real.log (A i j)))

noncomputable def sigmoid (z : ℝ) : ℝ := (1 + Real.exp (-z))⁻¹

def gatedAct (ψ : ℝ → ℝ) (z : ℝ) : ℝ := z * ψ z

def gluMatrix {m n p : ℕ} (ψ : ℝ → ℝ) (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) : Fin p → ℝ :=
  Wd.mulVec fun i => gatedAct ψ (Wg.mulVec x i) * Wu.mulVec x i

theorem gluMatrix_gauge_invariant {m n p : ℕ} (ψ : ℝ → ℝ)
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (α : Fin m → ℝ) (hα : ∀ i, α i ≠ 0) (x : Fin n → ℝ) :
    gluMatrix ψ Wg (Matrix.of fun i k => α i * Wu i k)
        (Matrix.of fun r i => (α i)⁻¹ * Wd r i) x =
      gluMatrix ψ Wg Wu Wd x := by
  funext r
  simp only [gluMatrix, Matrix.mulVec, dotProduct, Matrix.of_apply]
  refine Finset.sum_congr rfl fun i _ => ?_
  have hne : α i ≠ 0 := hα i
  have hrow : (∑ k : Fin n, α i * Wu i k * x k) = α i * ∑ k : Fin n, Wu i k * x k := by
    rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun k _ => by ring
  rw [hrow]
  field_simp

/-- Complete Pre-RMSNorm Multi-Head RoPE-Attention + SwiGLU / Top-`k` MoE Transformer block. -/
structure ModernTransformerBlock (d h m d_v d_ff E : ℕ) where
  eps_attn : ℝ
  c_attn : ℝ
  attn_scale : ℝ
  ω : Fin h → Fin m → ℝ
  W_Q : Fin h → Matrix (Fin m × Fin 2) (Fin d) ℝ
  W_K : Fin h → Matrix (Fin m × Fin 2) (Fin d) ℝ
  W_V : Fin h → Matrix (Fin d_v) (Fin d) ℝ
  W_O : Fin h → Matrix (Fin d) (Fin d_v) ℝ
  eps_ffn : ℝ
  c_ffn : ℝ
  W_g : Fin E → Matrix (Fin d_ff) (Fin d) ℝ
  W_u : Fin E → Matrix (Fin d_ff) (Fin d) ℝ
  W_d : Fin E → Matrix (Fin d) (Fin d_ff) ℝ
  W_r : Matrix (Fin E) (Fin d) ℝ
  router_temp : ℝ

/-- Composite gauge group acting simultaneously on every layer of `ModernTransformerBlock`. -/
structure FullBlockGauge (d h m d_v d_ff E : ℕ) where
  Q : Matrix (Fin d) (Fin d) ℝ
  Q_orth : Qᵀ * Q = 1
  u_rope : Fin h → Fin m → ℂˣ
  M_ov : Fin h → (Matrix (Fin d_v) (Fin d_v) ℝ)ˣ
  π_h : Equiv.Perm (Fin h)
  α_ff : Fin E → Fin d_ff → ℝˣ
  π_ff : Fin E → Equiv.Perm (Fin d_ff)
  α_r : ℝ
  α_r_pos : 0 < α_r
  shift_r : Fin d → ℝ
  π_E : Equiv.Perm (Fin E)

noncomputable def headLogits {d h m d_v d_ff E : ℕ} {Pos : Type*}
    (B : ModernTransformerBlock d h m d_v d_ff E) (pos : Pos → ℤ)
    (X_hat : Pos → Fin d → ℝ) (a : Fin h) (t s : Pos) : ℝ :=
  B.attn_scale *
    dotProduct
      (ropeMatrix (fun p => (pos t : ℝ) * B.ω a p) *ᵥ (B.W_Q a *ᵥ X_hat t))
      (ropeMatrix (fun p => (pos s : ℝ) * B.ω a p) *ᵥ (B.W_K a *ᵥ X_hat s))

noncomputable def headOutput {d h m d_v d_ff E : ℕ} {Pos : Type*} [Fintype Pos]
    (B : ModernTransformerBlock d h m d_v d_ff E) (pos : Pos → ℤ)
    (X_hat : Pos → Fin d → ℝ) (a : Fin h) (t : Pos) : Fin d → ℝ :=
  let A := rowSoftmax (headLogits B pos X_hat a)
  ∑ s : Pos, A t s • (B.W_O a *ᵥ (B.W_V a *ᵥ X_hat s))

noncomputable def mhaResidual {d h m d_v d_ff E : ℕ} {Pos : Type*} [Fintype Pos]
    (B : ModernTransformerBlock d h m d_v d_ff E) (pos : Pos → ℤ)
    (X : Pos → Fin d → ℝ) (t : Pos) : Fin d → ℝ :=
  let X_hat := fun s => rmsNormScalar B.eps_attn B.c_attn (X s)
  X t + ∑ a : Fin h, headOutput B pos X_hat a t

noncomputable def activeRouterWeight {d E : ℕ} (S : Finset (Fin E)) (τ : ℝ)
    (W_r : Matrix (Fin E) (Fin d) ℝ) (y : Fin d → ℝ) (e : Fin E) : ℝ :=
  Real.exp (dotProduct (W_r e) y / τ) / ∑ e' ∈ S, Real.exp (dotProduct (W_r e') y / τ)

noncomputable def moeFFN {d h m d_v d_ff E : ℕ}
    (B : ModernTransformerBlock d h m d_v d_ff E) (S : Finset (Fin E))
    (y_hat : Fin d → ℝ) : Fin d → ℝ :=
  ∑ e ∈ S,
    activeRouterWeight S B.router_temp B.W_r y_hat e •
      gluMatrix sigmoid (B.W_g e) (B.W_u e) (B.W_d e) y_hat

noncomputable def blockEval {d h m d_v d_ff E : ℕ} {Pos : Type*} [Fintype Pos]
    (B : ModernTransformerBlock d h m d_v d_ff E) (pos : Pos → ℤ)
    (active : Pos → Finset (Fin E)) (X : Pos → Fin d → ℝ) (t : Pos) : Fin d → ℝ :=
  let Y := mhaResidual B pos X t
  let Y_hat := rmsNormScalar B.eps_ffn B.c_ffn Y
  Y + moeFFN B (active t) Y_hat

noncomputable def actFullBlockGauge {d h m d_v d_ff E : ℕ}
    (g : FullBlockGauge d h m d_v d_ff E) (B : ModernTransformerBlock d h m d_v d_ff E) :
    ModernTransformerBlock d h m d_v d_ff E where
  eps_attn := B.eps_attn
  c_attn := B.c_attn
  attn_scale := B.attn_scale
  ω := fun a => B.ω (g.π_h⁻¹ a)
  W_Q := fun a =>
    let b := g.π_h⁻¹ a
    blockConformal (fun p => (g.u_rope b p : ℂ)) * B.W_Q b * g.Qᵀ
  W_K := fun a =>
    let b := g.π_h⁻¹ a
    (blockConformal (fun p => ((g.u_rope b p)⁻¹ : ℂ)))ᵀ * B.W_K b * g.Qᵀ
  W_V := fun a =>
    let b := g.π_h⁻¹ a
    (g.M_ov b : Matrix (Fin d_v) (Fin d_v) ℝ) * B.W_V b * g.Qᵀ
  W_O := fun a =>
    let b := g.π_h⁻¹ a
    g.Q * B.W_O b * (↑(g.M_ov b)⁻¹ : Matrix (Fin d_v) (Fin d_v) ℝ)
  eps_ffn := B.eps_ffn
  c_ffn := B.c_ffn
  W_g := fun e => permMatrix (g.π_ff (g.π_E⁻¹ e)) * B.W_g (g.π_E⁻¹ e) * g.Qᵀ
  W_u := fun e =>
    let e₀ := g.π_E⁻¹ e
    permMatrix (g.π_ff e₀) * (Matrix.of fun i k => (g.α_ff e₀ i : ℝ) * B.W_u e₀ i k) * g.Qᵀ
  W_d := fun e =>
    let e₀ := g.π_E⁻¹ e
    g.Q * (Matrix.of fun r i => ((g.α_ff e₀ i : ℝ))⁻¹ * B.W_d e₀ r i) * (permMatrix (g.π_ff e₀))ᵀ
  W_r := Matrix.of fun e j => (g.α_r • (g.Q *ᵥ B.W_r (g.π_E⁻¹ e)) + g.shift_r) j
  router_temp := g.α_r * B.router_temp

theorem headLogits_fullGauge_equivariant {d h m d_v d_ff E : ℕ} {Pos : Type*}
    (g : FullBlockGauge d h m d_v d_ff E) (B : ModernTransformerBlock d h m d_v d_ff E)
    (pos : Pos → ℤ) (X_hat : Pos → Fin d → ℝ) (a : Fin h) (t s : Pos) :
    headLogits (actFullBlockGauge g B) pos (fun r => g.Q *ᵥ X_hat r) a t s =
      headLogits B pos X_hat (g.π_h⁻¹ a) t s := by
  unfold headLogits actFullBlockGauge; dsimp only; congr 1
  have hcancel : ∀ {α : Type} (A : Matrix α (Fin d) ℝ) (v : Fin d → ℝ),
      (A * g.Qᵀ) *ᵥ (g.Q *ᵥ v) = A *ᵥ v := fun A v => by
    rw [Matrix.mulVec_mulVec, Matrix.mul_assoc, g.Q_orth, Matrix.mul_one]
  rw [hcancel, hcancel, ← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec]
  exact rope_qk_blockConformal_invariant (B.ω (g.π_h⁻¹ a)) (g.u_rope (g.π_h⁻¹ a)) (pos t) (pos s)
    (B.W_Q (g.π_h⁻¹ a) *ᵥ X_hat t) (B.W_K (g.π_h⁻¹ a) *ᵥ X_hat s)

theorem headAttention_fullGauge_equivariant {d h m d_v d_ff E : ℕ} {Pos : Type*} [Fintype Pos]
    (g : FullBlockGauge d h m d_v d_ff E) (B : ModernTransformerBlock d h m d_v d_ff E)
    (pos : Pos → ℤ) (X_hat : Pos → Fin d → ℝ) (a : Fin h) :
    rowSoftmax (headLogits (actFullBlockGauge g B) pos (fun r => g.Q *ᵥ X_hat r) a) =
      rowSoftmax (headLogits B pos X_hat (g.π_h⁻¹ a)) ∧
    intrinsicInteraction
        (rowSoftmax (headLogits (actFullBlockGauge g B) pos (fun r => g.Q *ᵥ X_hat r) a)) =
      intrinsicInteraction (rowSoftmax (headLogits B pos X_hat (g.π_h⁻¹ a))) := by
  have hL : headLogits (actFullBlockGauge g B) pos (fun r => g.Q *ᵥ X_hat r) a =
      headLogits B pos X_hat (g.π_h⁻¹ a) :=
    funext fun t => funext fun s => headLogits_fullGauge_equivariant g B pos X_hat a t s
  rw [hL]; exact ⟨rfl, rfl⟩

theorem headOutput_fullGauge_equivariant {d h m d_v d_ff E : ℕ} {Pos : Type*} [Fintype Pos]
    (g : FullBlockGauge d h m d_v d_ff E) (B : ModernTransformerBlock d h m d_v d_ff E)
    (pos : Pos → ℤ) (X_hat : Pos → Fin d → ℝ) (a : Fin h) (t : Pos) :
    headOutput (actFullBlockGauge g B) pos (fun r => g.Q *ᵥ X_hat r) a t =
      g.Q *ᵥ headOutput B pos X_hat (g.π_h⁻¹ a) t := by
  unfold headOutput
  rw [(headAttention_fullGauge_equivariant g B pos X_hat a).1, Matrix.mulVec_sum]
  refine Finset.sum_congr rfl fun s _ => ?_
  rw [Matrix.mulVec_smul]; congr 1
  dsimp only [actFullBlockGauge]
  rw [Matrix.mulVec_mulVec, Matrix.mulVec_mulVec, Matrix.mulVec_mulVec, Matrix.mulVec_mulVec]
  congr 1
  have hM : (↑(g.M_ov (g.π_h⁻¹ a))⁻¹ : Matrix (Fin d_v) (Fin d_v) ℝ) *
      (g.M_ov (g.π_h⁻¹ a) : Matrix (Fin d_v) (Fin d_v) ℝ) = 1 := by
    rw [← Units.val_mul, inv_mul_cancel, Units.val_one]
  simp only [Matrix.mul_assoc]
  rw [g.Q_orth, Matrix.mul_one]
  congr 2
  rw [← Matrix.mul_assoc, hM, Matrix.one_mul]

theorem mhaResidual_fullGauge_equivariant {d h m d_v d_ff E : ℕ} {Pos : Type*} [Fintype Pos]
    (g : FullBlockGauge d h m d_v d_ff E) (B : ModernTransformerBlock d h m d_v d_ff E)
    (pos : Pos → ℤ) (X : Pos → Fin d → ℝ) (t : Pos) :
    mhaResidual (actFullBlockGauge g B) pos (fun r => g.Q *ᵥ X r) t =
      g.Q *ᵥ mhaResidual B pos X t := by
  unfold mhaResidual; dsimp only
  have hnorm : (fun s => rmsNormScalar (actFullBlockGauge g B).eps_attn (actFullBlockGauge g B).c_attn
      (g.Q *ᵥ X s)) = fun s => g.Q *ᵥ rmsNormScalar B.eps_attn B.c_attn (X s) :=
    funext fun s => rmsNormScalar_orthogonal_equivariant B.eps_attn B.c_attn g.Q g.Q_orth (X s)
  rw [hnorm, Matrix.mulVec_add, Matrix.mulVec_sum]; congr 1
  rw [Finset.sum_congr rfl fun a _ => headOutput_fullGauge_equivariant g B pos _ a t]
  exact Fintype.sum_equiv g.π_h⁻¹ _ _ fun _ => rfl

theorem swiglu_fullGauge_equivariant {d d_ff : ℕ}
    (Wg Wu : Matrix (Fin d_ff) (Fin d) ℝ) (Wd : Matrix (Fin d) (Fin d_ff) ℝ)
    (Q : Matrix (Fin d) (Fin d) ℝ) (hQ : Qᵀ * Q = 1)
    (α : Fin d_ff → ℝˣ) (π : Equiv.Perm (Fin d_ff)) (y : Fin d → ℝ) :
    gluMatrix sigmoid
        (permMatrix π * Wg * Qᵀ)
        (permMatrix π * (Matrix.of fun i k => (α i : ℝ) * Wu i k) * Qᵀ)
        (Q * (Matrix.of fun r i => ((α i : ℝ))⁻¹ * Wd r i) * (permMatrix π)ᵀ)
        (Q *ᵥ y) =
      Q *ᵥ gluMatrix sigmoid Wg Wu Wd y := by
  let Wu_s : Matrix (Fin d_ff) (Fin d) ℝ := Matrix.of fun i k => (α i : ℝ) * Wu i k
  let Wd_s : Matrix (Fin d) (Fin d_ff) ℝ := Matrix.of fun r i => ((α i : ℝ))⁻¹ * Wd r i
  have hmul : ∀ M : Matrix (Fin d_ff) (Fin d) ℝ,
      (permMatrix π * M * Qᵀ) *ᵥ (Q *ᵥ y) = permMatrix π *ᵥ (M *ᵥ y) := fun M => by
    rw [Matrix.mulVec_mulVec, Matrix.mul_assoc _ Qᵀ Q, hQ, Matrix.mul_one, ← Matrix.mulVec_mulVec]
  have hmid : (fun i : Fin d_ff =>
      gatedAct sigmoid (((permMatrix π * Wg * Qᵀ) *ᵥ (Q *ᵥ y)) i) *
        ((permMatrix π * Wu_s * Qᵀ) *ᵥ (Q *ᵥ y)) i) =
      permMatrix π *ᵥ (fun j : Fin d_ff => gatedAct sigmoid ((Wg *ᵥ y) j) * (Wu_s *ᵥ y) j) := by
    rw [hmul Wg, hmul Wu_s, permMatrix_mulVec, permMatrix_mulVec, permMatrix_mulVec]
  have hglu : gluMatrix sigmoid (permMatrix π * Wg * Qᵀ) (permMatrix π * Wu_s * Qᵀ)
      (Q * Wd_s * (permMatrix π)ᵀ) (Q *ᵥ y) = Q *ᵥ gluMatrix sigmoid Wg Wu_s Wd_s y := by
    unfold gluMatrix
    rw [hmid, Matrix.mulVec_mulVec, Matrix.mul_assoc (Q * Wd_s),
      permMatrix_orthogonal π, Matrix.mul_one, ← Matrix.mulVec_mulVec]
  rw [hglu, gluMatrix_gauge_invariant sigmoid Wg Wu Wd (fun i => (α i : ℝ))
    (fun i => Units.ne_zero (α i)) y]

theorem activeRouterWeight_fullGauge_equivariant {d E : ℕ} (S : Finset (Fin E))
    {τ : ℝ} (W_r : Matrix (Fin E) (Fin d) ℝ) (α : ℝ) (hα : 0 < α) (c : Fin d → ℝ)
    (Q : Matrix (Fin d) (Fin d) ℝ) (hQ : Qᵀ * Q = 1) (π_E : Equiv.Perm (Fin E))
    (y : Fin d → ℝ) (e : Fin E) :
    let W_r' : Matrix (Fin E) (Fin d) ℝ :=
      Matrix.of fun i j => (α • (Q *ᵥ W_r (π_E⁻¹ i)) + c) j
    activeRouterWeight (S.map π_E.toEmbedding) (α * τ) W_r' (Q *ᵥ y) (π_E e) =
      activeRouterWeight S τ W_r y e := by
  intro W_r'
  let shift : ℝ := dotProduct c (Q *ᵥ y) / (α * τ)
  have hlogit : ∀ i : Fin E,
      dotProduct (W_r' (π_E i)) (Q *ᵥ y) / (α * τ) = dotProduct (W_r i) y / τ + shift := fun i => by
    have hrow : W_r' (π_E i) = α • (Q *ᵥ W_r i) + c := by ext j; simp [W_r']
    rw [hrow, add_dotProduct, smul_dotProduct, smul_eq_mul,
      dotProduct_orthogonal Q hQ (W_r i) y, add_div, mul_div_mul_left _ _ hα.ne']
  unfold activeRouterWeight
  rw [Finset.sum_map]
  simp only [Equiv.toEmbedding_apply, hlogit, Real.exp_add, ← Finset.sum_mul]
  exact mul_div_mul_right _ _ (Real.exp_ne_zero shift)

theorem moeFFN_fullGauge_equivariant {d h m d_v d_ff E : ℕ}
    (g : FullBlockGauge d h m d_v d_ff E) (B : ModernTransformerBlock d h m d_v d_ff E)
    (S : Finset (Fin E)) (y_hat : Fin d → ℝ) :
    moeFFN (actFullBlockGauge g B) (S.map g.π_E.toEmbedding) (g.Q *ᵥ y_hat) =
      g.Q *ᵥ moeFFN B S y_hat := by
  unfold moeFFN
  rw [Finset.sum_map, Matrix.mulVec_sum]
  refine Finset.sum_congr rfl fun e _ => ?_
  rw [Matrix.mulVec_smul]
  dsimp only [Equiv.toEmbedding_apply, actFullBlockGauge]
  have he : g.π_E⁻¹ (g.π_E e) = e := by simp
  rw [activeRouterWeight_fullGauge_equivariant S B.W_r g.α_r g.α_r_pos g.shift_r g.Q g.Q_orth g.π_E
    y_hat e, he]
  congr 1
  exact swiglu_fullGauge_equivariant (B.W_g e) (B.W_u e) (B.W_d e) g.Q g.Q_orth (g.α_ff e)
    (g.π_ff e) y_hat

/-- Unified full modern Transformer block `O(d)`-equivariance under `FullBlockGauge`. -/
theorem modernTransformerBlock_fullGauge_equivariant {d h m d_v d_ff E : ℕ}
    {Pos : Type*} [Fintype Pos]
    (g : FullBlockGauge d h m d_v d_ff E) (B : ModernTransformerBlock d h m d_v d_ff E)
    (pos : Pos → ℤ) (active : Pos → Finset (Fin E)) (X : Pos → Fin d → ℝ) (t : Pos) :
    blockEval (actFullBlockGauge g B) pos (fun r => (active r).map g.π_E.toEmbedding)
        (fun r => g.Q *ᵥ X r) t =
      g.Q *ᵥ blockEval B pos active X t := by
  unfold blockEval; dsimp only
  rw [mhaResidual_fullGauge_equivariant g B pos X t,
    show rmsNormScalar (actFullBlockGauge g B).eps_ffn (actFullBlockGauge g B).c_ffn
        (g.Q *ᵥ mhaResidual B pos X t) =
      g.Q *ᵥ rmsNormScalar B.eps_ffn B.c_ffn (mhaResidual B pos X t) from
      rmsNormScalar_orthogonal_equivariant B.eps_ffn B.c_ffn g.Q g.Q_orth _,
    moeFFN_fullGauge_equivariant g B (active t), ← Matrix.mulVec_add]

structure WrappedTransformerBlock (d_in d_out d h m d_v d_ff E : ℕ) where
  E_in : Matrix (Fin d) (Fin d_in) ℝ
  E_out : Matrix (Fin d_out) (Fin d) ℝ
  block : ModernTransformerBlock d h m d_v d_ff E

noncomputable def wrappedBlockEval {d_in d_out d h m d_v d_ff E : ℕ}
    {Pos : Type*} [Fintype Pos]
    (W : WrappedTransformerBlock d_in d_out d h m d_v d_ff E) (pos : Pos → ℤ)
    (active : Pos → Finset (Fin E)) (X : Pos → Fin d_in → ℝ) (t : Pos) : Fin d_out → ℝ :=
  W.E_out *ᵥ blockEval W.block pos active (fun r => W.E_in *ᵥ X r) t

noncomputable def actWrappedFullBlockGauge {d_in d_out d h m d_v d_ff E : ℕ}
    (g : FullBlockGauge d h m d_v d_ff E)
    (W : WrappedTransformerBlock d_in d_out d h m d_v d_ff E) :
    WrappedTransformerBlock d_in d_out d h m d_v d_ff E where
  E_in := g.Q * W.E_in
  E_out := W.E_out * g.Qᵀ
  block := actFullBlockGauge g W.block

/-- Exact end-to-end functional invariance of a wrapped modern Transformer block. -/
theorem wrappedTransformerBlock_fullGauge_invariant {d_in d_out d h m d_v d_ff E : ℕ}
    {Pos : Type*} [Fintype Pos]
    (g : FullBlockGauge d h m d_v d_ff E)
    (W : WrappedTransformerBlock d_in d_out d h m d_v d_ff E)
    (pos : Pos → ℤ) (active : Pos → Finset (Fin E)) (X : Pos → Fin d_in → ℝ) (t : Pos) :
    wrappedBlockEval (actWrappedFullBlockGauge g W) pos
        (fun r => (active r).map g.π_E.toEmbedding) X t =
      wrappedBlockEval W pos active X t := by
  unfold wrappedBlockEval actWrappedFullBlockGauge; dsimp only
  have hin : (fun r => (g.Q * W.E_in) *ᵥ X r) = fun r => g.Q *ᵥ (W.E_in *ᵥ X r) :=
    funext fun r => (Matrix.mulVec_mulVec _ _ _).symm
  rw [hin, modernTransformerBlock_fullGauge_equivariant g W.block pos active
    (fun r => W.E_in *ᵥ X r) t, Matrix.mulVec_mulVec, Matrix.mul_assoc, g.Q_orth, Matrix.mul_one]

/-! ### Finite Discrete Block-Gauge Subgroup & Equivariant Čech Orbit Descent -/

/-- Finite discrete Transformer block gauge subgroup `{±1}^d × S_h × S_{d_ff} × S_E`. -/
abbrev BlockDiscreteGauge (d h d_ff E : ℕ) : Type :=
  SignFlipGauge d × PermGauge h × PermGauge d_ff × PermGauge E

theorem card_blockDiscreteGauge (d h d_ff E : ℕ) :
    Fintype.card (BlockDiscreteGauge d h d_ff E) =
      2 ^ d * Nat.factorial h * Nat.factorial d_ff * Nat.factorial E := by
  simp only [BlockDiscreteGauge, Fintype.card_prod, card_signFlipGauge_eq_two_pow,
    PermGauge, Fintype.card_perm, Fintype.card_fin]; ring

def discreteToFullBlockGauge {d h m d_v d_ff E : ℕ}
    (g : BlockDiscreteGauge d h d_ff E) : FullBlockGauge d h m d_v d_ff E where
  Q := signDiagMatrix g.1
  Q_orth := signDiagMatrix_orthogonal g.1
  u_rope := fun _ _ => 1
  M_ov := fun _ => 1
  π_h := g.2.1
  α_ff := fun _ _ => 1
  π_ff := fun _ => g.2.2.1
  α_r := 1
  α_r_pos := zero_lt_one
  shift_r := 0
  π_E := g.2.2.2

def actDiscreteBlock {d h m d_v d_ff E : ℕ}
    (g : BlockDiscreteGauge d h d_ff E) (B : ModernTransformerBlock d h m d_v d_ff E) :
    ModernTransformerBlock d h m d_v d_ff E where
  eps_attn := B.eps_attn
  c_attn := B.c_attn
  attn_scale := B.attn_scale
  ω := fun a => B.ω (g.2.1⁻¹ a)
  W_Q := fun a => B.W_Q (g.2.1⁻¹ a) * signDiagMatrix g.1
  W_K := fun a => B.W_K (g.2.1⁻¹ a) * signDiagMatrix g.1
  W_V := fun a => B.W_V (g.2.1⁻¹ a) * signDiagMatrix g.1
  W_O := fun a => signDiagMatrix g.1 * B.W_O (g.2.1⁻¹ a)
  eps_ffn := B.eps_ffn
  c_ffn := B.c_ffn
  W_g := fun e => permMatrix g.2.2.1 * B.W_g (g.2.2.2⁻¹ e) * signDiagMatrix g.1
  W_u := fun e => permMatrix g.2.2.1 * B.W_u (g.2.2.2⁻¹ e) * signDiagMatrix g.1
  W_d := fun e => signDiagMatrix g.1 * B.W_d (g.2.2.2⁻¹ e) * (permMatrix g.2.2.1)ᵀ
  W_r := Matrix.of fun e j => (signDiagMatrix g.1 *ᵥ B.W_r (g.2.2.2⁻¹ e)) j
  router_temp := B.router_temp

private lemma signDiagMatrix_comm {d : ℕ} (σ τ : SignFlipGauge d) :
    signDiagMatrix σ * signDiagMatrix τ = signDiagMatrix τ * signDiagMatrix σ := by
  rw [← signDiagMatrix_mul, ← signDiagMatrix_mul, mul_comm]

instance blockDiscreteGaugeAction {d h m d_v d_ff E : ℕ} :
    MulAction (BlockDiscreteGauge d h d_ff E) (ModernTransformerBlock d h m d_v d_ff E) where
  smul := actDiscreteBlock
  one_smul B := by
    change actDiscreteBlock 1 B = B
    cases B; unfold actDiscreteBlock; congr 1
    · funext a; simp [signDiagMatrix_one]
    · funext a; simp [signDiagMatrix_one]
    · funext a; simp [signDiagMatrix_one]
    · funext a; simp [signDiagMatrix_one]
    · funext e; simp [permMatrix_one, signDiagMatrix_one]
    · funext e; simp [permMatrix_one, signDiagMatrix_one]
    · funext e; simp [permMatrix_one, signDiagMatrix_one]
    · ext e j; simp [signDiagMatrix_one]
  mul_smul g₁ g₂ B := by
    change actDiscreteBlock (g₁ * g₂) B = actDiscreteBlock g₁ (actDiscreteBlock g₂ B)
    cases B; unfold actDiscreteBlock
    have hcomm := signDiagMatrix_comm g₁.1 g₂.1
    congr 1
    · funext a; simp only [Prod.fst_mul, Prod.snd_mul, mul_inv_rev, Equiv.Perm.mul_apply,
        signDiagMatrix_mul, hcomm, Matrix.mul_assoc]
    · funext a; simp only [Prod.fst_mul, Prod.snd_mul, mul_inv_rev, Equiv.Perm.mul_apply,
        signDiagMatrix_mul, hcomm, Matrix.mul_assoc]
    · funext a; simp only [Prod.fst_mul, Prod.snd_mul, mul_inv_rev, Equiv.Perm.mul_apply,
        signDiagMatrix_mul, hcomm, Matrix.mul_assoc]
    · funext a; simp only [Prod.fst_mul, Prod.snd_mul, mul_inv_rev, Equiv.Perm.mul_apply,
        signDiagMatrix_mul, Matrix.mul_assoc]
    · funext e; simp only [Prod.fst_mul, Prod.snd_mul, mul_inv_rev, Equiv.Perm.mul_apply,
        signDiagMatrix_mul, permMatrix_mul, hcomm, Matrix.mul_assoc]
    · funext e; simp only [Prod.fst_mul, Prod.snd_mul, mul_inv_rev, Equiv.Perm.mul_apply,
        signDiagMatrix_mul, permMatrix_mul, hcomm, Matrix.mul_assoc]
    · funext e; simp only [Prod.fst_mul, Prod.snd_mul, mul_inv_rev, Equiv.Perm.mul_apply,
        signDiagMatrix_mul, permMatrix_mul, Matrix.transpose_mul, Matrix.mul_assoc]
    · ext e j
      simp only [Prod.fst_mul, Prod.snd_mul, mul_inv_rev, Equiv.Perm.mul_apply,
        signDiagMatrix_mul, Matrix.of_apply]
      rw [← Matrix.mulVec_mulVec]; rfl

theorem discrete_smul_eq_actFullBlockGauge {d h m d_v d_ff E : ℕ}
    (g : BlockDiscreteGauge d h d_ff E) (B : ModernTransformerBlock d h m d_v d_ff E) :
    g • B = actFullBlockGauge (discreteToFullBlockGauge g) B := by
  change actDiscreteBlock g B = actFullBlockGauge (discreteToFullBlockGauge g) B
  cases B; unfold actDiscreteBlock actFullBlockGauge discreteToFullBlockGauge
  have hbc : blockConformal (fun _ : Fin m => (1 : ℂ)) = 1 := blockConformal_one
  congr 1
  · funext a; simp [signDiagMatrix_transpose, hbc]
  · funext a; simp [signDiagMatrix_transpose, hbc]
  · funext a; simp [signDiagMatrix_transpose]
  · funext a; simp
  · funext e; simp [signDiagMatrix_transpose]
  · funext e; simp only [signDiagMatrix_transpose, Units.val_one, one_mul]; congr 2
  · funext e; simp only [Units.val_one, inv_one, one_mul]; congr 2
  · ext e j; simp [Matrix.of_apply]
  · simp

def actDiscreteWrappedBlock {d_in d_out d h m d_v d_ff E : ℕ}
    (g : BlockDiscreteGauge d h d_ff E)
    (W : WrappedTransformerBlock d_in d_out d h m d_v d_ff E) :
    WrappedTransformerBlock d_in d_out d h m d_v d_ff E where
  E_in := signDiagMatrix g.1 * W.E_in
  E_out := W.E_out * signDiagMatrix g.1
  block := g • W.block

instance wrappedBlockDiscreteGaugeAction {d_in d_out d h m d_v d_ff E : ℕ} :
    MulAction (BlockDiscreteGauge d h d_ff E)
      (WrappedTransformerBlock d_in d_out d h m d_v d_ff E) where
  smul := actDiscreteWrappedBlock
  one_smul W := by
    change actDiscreteWrappedBlock 1 W = W
    cases W; unfold actDiscreteWrappedBlock; congr 1
    · simp [signDiagMatrix_one]
    · simp [signDiagMatrix_one]
    · exact one_smul _ _
  mul_smul g₁ g₂ W := by
    change actDiscreteWrappedBlock (g₁ * g₂) W =
      actDiscreteWrappedBlock g₁ (actDiscreteWrappedBlock g₂ W)
    cases W; unfold actDiscreteWrappedBlock; congr 1
    · simp only [Prod.fst_mul, signDiagMatrix_mul, Matrix.mul_assoc]
    · simp only [Prod.fst_mul, signDiagMatrix_mul, signDiagMatrix_comm g₁.1 g₂.1, Matrix.mul_assoc]
    · exact mul_smul g₁ g₂ _

theorem wrapped_discrete_smul_eq_actFullBlockGauge {d_in d_out d h m d_v d_ff E : ℕ}
    (g : BlockDiscreteGauge d h d_ff E)
    (W : WrappedTransformerBlock d_in d_out d h m d_v d_ff E) :
    g • W = actWrappedFullBlockGauge (discreteToFullBlockGauge g) W := by
  change actDiscreteWrappedBlock g W = actWrappedFullBlockGauge (discreteToFullBlockGauge g) W
  cases W; unfold actDiscreteWrappedBlock actWrappedFullBlockGauge; dsimp only; congr 1
  · simp [discreteToFullBlockGauge, signDiagMatrix_transpose]
  · exact discrete_smul_eq_actFullBlockGauge g _

private lemma map_univ_perm {E : ℕ} (π : Equiv.Perm (Fin E)) :
    Finset.univ.map π.toEmbedding = Finset.univ := by
  ext e; simp only [Finset.mem_map, Finset.mem_univ, true_and, Equiv.toEmbedding_apply, iff_true]
  exact ⟨π⁻¹ e, π.apply_symm_apply e⟩

/-- Discrete block-gauge invariance for dense / all-active wrapped blocks. -/
theorem wrappedBlockEval_discrete_invariant {d_in d_out d h m d_v d_ff E : ℕ}
    {Pos : Type*} [Fintype Pos]
    (g : BlockDiscreteGauge d h d_ff E)
    (W : WrappedTransformerBlock d_in d_out d h m d_v d_ff E)
    (pos : Pos → ℤ) (X : Pos → Fin d_in → ℝ) (t : Pos) :
    wrappedBlockEval (g • W) pos (fun _ => Finset.univ) X t =
      wrappedBlockEval W pos (fun _ => Finset.univ) X t := by
  rw [wrapped_discrete_smul_eq_actFullBlockGauge]
  simpa only [discreteToFullBlockGauge, map_univ_perm] using
    wrappedTransformerBlock_fullGauge_invariant (discreteToFullBlockGauge g) W pos
      (fun _ => Finset.univ) X t

/-- Residual-stream output fiber carrying the nontrivial `SignFlipGauge d` conjugation action. -/
structure ResidualBlockMap (Pos : Type*) (d : ℕ) where
  fn : (Pos → Fin d → ℝ) → (Pos → Fin d → ℝ)

@[ext]
theorem ResidualBlockMap.ext {Pos : Type*} {d : ℕ} {f₁ f₂ : ResidualBlockMap Pos d}
    (h : f₁.fn = f₂.fn) : f₁ = f₂ := by
  cases f₁; cases f₂; simp only at h; subst h; rfl

instance residualBlockMapAction {Pos : Type*} {d h d_ff E : ℕ} :
    MulAction (BlockDiscreteGauge d h d_ff E) (ResidualBlockMap Pos d) where
  smul g F := ⟨fun X t => signDiagMatrix g.1 *ᵥ F.fn (fun r => signDiagMatrix g.1 *ᵥ X r) t⟩
  one_smul F := by
    apply ResidualBlockMap.ext; funext X t
    change signDiagMatrix (1 : SignFlipGauge d) *ᵥ
      F.fn (fun r => signDiagMatrix (1 : SignFlipGauge d) *ᵥ X r) t = F.fn X t
    simp [signDiagMatrix_one]
  mul_smul g₁ g₂ F := by
    apply ResidualBlockMap.ext; funext X t
    change signDiagMatrix (g₁.1 * g₂.1) *ᵥ F.fn (fun r => signDiagMatrix (g₁.1 * g₂.1) *ᵥ X r) t =
      signDiagMatrix g₁.1 *ᵥ (signDiagMatrix g₂.1 *ᵥ
        F.fn (fun r => signDiagMatrix g₂.1 *ᵥ (signDiagMatrix g₁.1 *ᵥ X r)) t)
    simp only [signDiagMatrix_mul, Matrix.mulVec_mulVec]
    congr 2; funext r; rw [signDiagMatrix_comm]

/-- `blockEval` is genuinely `BlockDiscreteGauge`-equivariant into `ResidualBlockMap Pos d`. -/
theorem blockEval_discrete_equivariant {d h m d_v d_ff E : ℕ} {Pos : Type*} [Fintype Pos]
    (g : BlockDiscreteGauge d h d_ff E) (B : ModernTransformerBlock d h m d_v d_ff E)
    (pos : Pos → ℤ) :
    (⟨blockEval (g • B) pos (fun _ => Finset.univ)⟩ : ResidualBlockMap Pos d) =
      g • (⟨blockEval B pos (fun _ => Finset.univ)⟩ : ResidualBlockMap Pos d) := by
  apply ResidualBlockMap.ext; funext X t
  have hsq : signDiagMatrix g.1 * signDiagMatrix g.1 = 1 := by
    simpa [signDiagMatrix_transpose] using signDiagMatrix_orthogonal g.1
  have hX : X = fun r => signDiagMatrix g.1 *ᵥ (signDiagMatrix g.1 *ᵥ X r) :=
    funext fun r => by rw [Matrix.mulVec_mulVec, hsq, Matrix.one_mulVec]
  change blockEval (g • B) pos (fun _ => Finset.univ) X t =
    signDiagMatrix g.1 *ᵥ
      blockEval B pos (fun _ => Finset.univ) (fun r => signDiagMatrix g.1 *ᵥ X r) t
  rw [discrete_smul_eq_actFullBlockGauge]
  conv_lhs => rw [hX]
  simpa only [discreteToFullBlockGauge, map_univ_perm] using
    modernTransformerBlock_fullGauge_equivariant (discreteToFullBlockGauge g) B pos
      (fun _ => Finset.univ) (fun r => signDiagMatrix g.1 *ᵥ X r) t

/-- Framed gauge Čech descent datum for a group `G` acting on base configurations `X` and fiber `Y`:
a local chart family `loc : G → X → Y` satisfying exact Čech overlap transition compatibility along
every transition `g₂ * g₁⁻¹` together with base-action transport. -/
structure GaugeCechDescentDatum (G X Y : Type*) [Group G] [MulAction G X] [MulAction G Y] where
  loc : G → X → Y
  overlap : ∀ (g₁ g₂ : G) (x : X), loc g₂ x = (g₂ * g₁⁻¹) • loc g₁ x
  transport : ∀ (g : G) (x : X), loc 1 (g • x) = loc g x

/-- Exact finite-group Čech descent equivalence: global `G`-equivariant sections `X → Y` are in
canonical bijection with framed Čech descent data `GaugeCechDescentDatum G X Y`. -/
def equivariantMapEquivDescentDatum (G X Y : Type*) [Group G] [MulAction G X] [MulAction G Y] :
    {f : X → Y // ∀ (g : G) (x : X), f (g • x) = g • f x} ≃ GaugeCechDescentDatum G X Y where
  toFun f :=
    { loc := fun g x => g • f.1 x
      overlap := fun g₁ g₂ x => by rw [smul_smul, inv_mul_cancel_right]
      transport := fun g x => by rw [one_smul, f.2 g x] }
  invFun d :=
    ⟨fun x => d.loc 1 x, fun g x => by
      dsimp only
      rw [d.transport g x, d.overlap 1 g x, inv_one, mul_one]⟩
  left_inv f := by ext x; exact one_smul G (f.1 x)
  right_inv d := by
    cases d with
    | mk loc ov tr =>
      dsimp only
      congr 1; funext g x
      have h := ov 1 g x
      simpa using h.symm

/-- Canonical inhabited equivariant Čech descent datum on the discrete gauge orbit of any
unwrapped `ModernTransformerBlock`. -/
noncomputable def blockResidualOrbitDescentDatum {d h m d_v d_ff E : ℕ} {Pos : Type*} [Fintype Pos]
    (B : ModernTransformerBlock d h m d_v d_ff E) (pos : Pos → ℤ) :
    GaugeCechDescentDatum (BlockDiscreteGauge d h d_ff E) (BlockDiscreteGauge d h d_ff E)
      (ResidualBlockMap Pos d) :=
  (equivariantMapEquivDescentDatum (BlockDiscreteGauge d h d_ff E) (BlockDiscreteGauge d h d_ff E)
    (ResidualBlockMap Pos d))
    ⟨fun g => ⟨blockEval (g • B) pos (fun _ => Finset.univ)⟩,
     fun g₁ g₂ => by
       dsimp only
       rw [smul_eq_mul, mul_smul]
       exact blockEval_discrete_equivariant g₁ (g₂ • B) pos⟩

end FullBlockGaugeDescent

/-! ## Section 5: Multi-Head Rank Cap & Cellular Sheaf `H¹` Obstruction Survival -/

section MultiHeadSheafCap

/-- Finite directed graph `(V, E, src, tgt)`. -/
structure DirGraph (V E : Type*) where
  src : E → V
  tgt : E → V

/-- Finite-dimensional real linear-restriction cellular sheaf on a directed graph `G`. -/
structure CellularSheaf {V E : Type*} (G : DirGraph V E) where
  vDim : V → ℕ
  eDim : E → ℕ
  resSrc : ∀ e : E, (Fin (vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (eDim e) → ℝ)
  resTgt : ∀ e : E, (Fin (vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (eDim e) → ℝ)

abbrev C0 {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G) :=
  EuclideanSpace ℝ (Σ v : V, Fin (F.vDim v))

abbrev C1 {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G) :=
  EuclideanSpace ℝ (Σ e : E, Fin (F.eDim e))

def stalkAt {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G) (φ : C0 F) (v : V) :
    Fin (F.vDim v) → ℝ :=
  fun i => φ ⟨v, i⟩

noncomputable def δ0 {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G) : C0 F →ₗ[ℝ] C1 F where
  toFun φ :=
    (EuclideanSpace.equiv (Σ e : E, Fin (F.eDim e)) ℝ).symm (fun p =>
      F.resTgt p.1 (stalkAt F φ (G.tgt p.1)) p.2 -
        F.resSrc p.1 (stalkAt F φ (G.src p.1)) p.2)
  map_add' φ ψ := by
    ext ⟨e, i⟩
    change F.resTgt e (stalkAt F φ (G.tgt e) + stalkAt F ψ (G.tgt e)) i -
        F.resSrc e (stalkAt F φ (G.src e) + stalkAt F ψ (G.src e)) i =
      (F.resTgt e (stalkAt F φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i) +
      (F.resTgt e (stalkAt F ψ (G.tgt e)) i - F.resSrc e (stalkAt F ψ (G.src e)) i)
    rw [map_add, map_add]; simp only [Pi.add_apply]; ring
  map_smul' c φ := by
    ext ⟨e, i⟩
    change F.resTgt e (c • stalkAt F φ (G.tgt e)) i - F.resSrc e (c • stalkAt F φ (G.src e)) i =
      c * (F.resTgt e (stalkAt F φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i)
    rw [map_smul, map_smul]; simp only [Pi.smul_apply, smul_eq_mul]; ring

noncomputable def H0 {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G) : Submodule ℝ (C0 F) :=
  LinearMap.ker (δ0 F)

abbrev H1 {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G) :=
  C1 F ⧸ LinearMap.range (δ0 F)

noncomputable abbrev editedSheaf {V E : Type*} {G : DirGraph V E} (F : CellularSheaf G)
    (resSrc' : ∀ e : E, (Fin (F.vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (resTgt' : ∀ e : E, (Fin (F.vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ)) :
    CellularSheaf G where
  vDim := F.vDim
  eDim := F.eDim
  resSrc := resSrc'
  resTgt := resTgt'

theorem finrank_range_add_le {U W : Type*} [AddCommGroup U] [Module ℝ U]
    [AddCommGroup W] [Module ℝ W] [FiniteDimensional ℝ W]
    (f g : U →ₗ[ℝ] W) :
    Module.finrank ℝ (LinearMap.range (f + g)) ≤
      Module.finrank ℝ (LinearMap.range f) + Module.finrank ℝ (LinearMap.range g) := by
  have hmono := Submodule.finrank_mono (show LinearMap.range (f + g) ≤
    LinearMap.range f ⊔ LinearMap.range g from fun _ ⟨x, hx⟩ => hx ▸ Submodule.add_mem_sup ⟨x, rfl⟩ ⟨x, rfl⟩)
  have hsup := Submodule.finrank_sup_add_finrank_inf_eq (LinearMap.range f) (LinearMap.range g)
  omega

private theorem range_neg_eq {U W : Type*} [AddCommGroup U] [Module ℝ U]
    [AddCommGroup W] [Module ℝ W] (Δ : U →ₗ[ℝ] W) :
    LinearMap.range (-Δ) = LinearMap.range Δ := by
  ext y; exact ⟨fun ⟨x, hx⟩ => ⟨-x, by simpa using hx⟩, fun ⟨x, hx⟩ => ⟨-x, by simpa using hx⟩⟩

theorem linear_rank_change_le {U W : Type*} [AddCommGroup U] [Module ℝ U]
    [AddCommGroup W] [Module ℝ W] [FiniteDimensional ℝ W]
    (A B : U →ₗ[ℝ] W) :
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
    rw [← heq, range_neg_eq] at hle; exact hle
  rw [abs_le]; omega

theorem linear_cokernel_rank_change_le {U W : Type*} [AddCommGroup U] [Module ℝ U]
    [AddCommGroup W] [Module ℝ W] [FiniteDimensional ℝ W]
    (δ δ' : U →ₗ[ℝ] W) :
    |(Module.finrank ℝ (W ⧸ LinearMap.range δ') : ℤ) -
        (Module.finrank ℝ (W ⧸ LinearMap.range δ) : ℤ)| ≤
      (Module.finrank ℝ (LinearMap.range (δ' - δ)) : ℤ) := by
  have hq := Submodule.finrank_quotient_add_finrank (LinearMap.range δ)
  have hq' := Submodule.finrank_quotient_add_finrank (LinearMap.range δ')
  have hrc := linear_rank_change_le δ δ'
  have hdiff : (Module.finrank ℝ (W ⧸ LinearMap.range δ') : ℤ) -
      (Module.finrank ℝ (W ⧸ LinearMap.range δ) : ℤ) =
      -((Module.finrank ℝ (LinearMap.range δ') : ℤ) -
        (Module.finrank ℝ (LinearMap.range δ) : ℤ)) := by omega
  rw [hdiff, abs_neg]; exact hrc

theorem linear_kernel_rank_change_le {U W : Type*} [AddCommGroup U] [Module ℝ U]
    [FiniteDimensional ℝ U] [AddCommGroup W] [Module ℝ W] [FiniteDimensional ℝ W]
    (δ δ' : U →ₗ[ℝ] W) :
    |(Module.finrank ℝ (LinearMap.ker δ') : ℤ) - (Module.finrank ℝ (LinearMap.ker δ) : ℤ)| ≤
      (Module.finrank ℝ (LinearMap.range (δ' - δ)) : ℤ) := by
  have hk := LinearMap.finrank_range_add_finrank_ker δ
  have hk' := LinearMap.finrank_range_add_finrank_ker δ'
  have hrc := linear_rank_change_le δ δ'
  have hdiff : (Module.finrank ℝ (LinearMap.ker δ') : ℤ) -
      (Module.finrank ℝ (LinearMap.ker δ) : ℤ) =
      -((Module.finrank ℝ (LinearMap.range δ') : ℤ) -
        (Module.finrank ℝ (LinearMap.range δ) : ℤ)) := by omega
  rw [hdiff, abs_neg]; exact hrc

theorem finrank_range_sum_le {ι U W : Type*} [DecidableEq ι]
    [AddCommGroup U] [Module ℝ U]
    [AddCommGroup W] [Module ℝ W] [FiniteDimensional ℝ W]
    (S : Finset ι) (T : ι → (U →ₗ[ℝ] W)) :
    Module.finrank ℝ (LinearMap.range (∑ a ∈ S, T a)) ≤
      ∑ a ∈ S, Module.finrank ℝ (LinearMap.range (T a)) := by
  induction S using Finset.induction_on with
  | empty => rw [Finset.sum_empty, Finset.sum_empty, LinearMap.range_zero, finrank_bot]
  | @insert a s ha ih =>
    rw [Finset.sum_insert ha, Finset.sum_insert ha]
    exact le_trans (finrank_range_add_le (T a) (∑ b ∈ s, T b)) (Nat.add_le_add_left ih _)

theorem finrank_range_comp_le_intermediate {U W : Type*}
    [AddCommGroup U] [Module ℝ U]
    [AddCommGroup W] [Module ℝ W] [FiniteDimensional ℝ W]
    (d_v : ℕ) (O : (Fin d_v → ℝ) →ₗ[ℝ] W) (V : U →ₗ[ℝ] (Fin d_v → ℝ)) :
    Module.finrank ℝ (LinearMap.range (O.comp V)) ≤ d_v := by
  have h1 := Submodule.finrank_mono (show LinearMap.range (O.comp V) ≤ LinearMap.range O from
    fun _ ⟨x, hx⟩ => hx ▸ ⟨V x, rfl⟩)
  have h2 := LinearMap.finrank_range_add_finrank_ker O
  rw [Module.finrank_fin_fun] at h2; omega

/-- Multi-head sum rank cap: summing `h` heads of value dimension `d_v` has rank `≤ h * d_v`. -/
theorem multiHead_sum_finrank_le {U W : Type*}
    [AddCommGroup U] [Module ℝ U]
    [AddCommGroup W] [Module ℝ W] [FiniteDimensional ℝ W]
    (h d_v : ℕ) (O : Fin h → ((Fin d_v → ℝ) →ₗ[ℝ] W)) (V : Fin h → (U →ₗ[ℝ] (Fin d_v → ℝ))) :
    Module.finrank ℝ (LinearMap.range (∑ a : Fin h, (O a).comp (V a))) ≤ h * d_v :=
  calc Module.finrank ℝ (LinearMap.range (∑ a : Fin h, (O a).comp (V a)))
      ≤ ∑ a : Fin h, Module.finrank ℝ (LinearMap.range ((O a).comp (V a))) :=
        finrank_range_sum_le Finset.univ _
    _ ≤ ∑ _a : Fin h, d_v := Finset.sum_le_sum fun a _ => finrank_range_comp_le_intermediate d_v (O a) (V a)
    _ = h * d_v := by simp

theorem multiHead_subset_finrank_le {U W : Type*}
    [AddCommGroup U] [Module ℝ U]
    [AddCommGroup W] [Module ℝ W] [FiniteDimensional ℝ W]
    {h d_v : ℕ} (K : Finset (Fin h))
    (O : Fin h → ((Fin d_v → ℝ) →ₗ[ℝ] W)) (V : Fin h → (U →ₗ[ℝ] (Fin d_v → ℝ))) :
    Module.finrank ℝ (LinearMap.range (∑ a ∈ K, (O a).comp (V a))) ≤ K.card * d_v :=
  calc Module.finrank ℝ (LinearMap.range (∑ a ∈ K, (O a).comp (V a)))
      ≤ ∑ a ∈ K, Module.finrank ℝ (LinearMap.range ((O a).comp (V a))) :=
        finrank_range_sum_le K _
    _ ≤ ∑ _a ∈ K, d_v := Finset.sum_le_sum fun a _ => finrank_range_comp_le_intermediate d_v (O a) (V a)
    _ = K.card * d_v := by simp

theorem multiHead_jointOV_edit_finrank_le {U W : Type*}
    [AddCommGroup U] [Module ℝ U]
    [AddCommGroup W] [Module ℝ W] [FiniteDimensional ℝ W]
    {h d_v : ℕ} (K : Finset (Fin h))
    (O O' : Fin h → ((Fin d_v → ℝ) →ₗ[ℝ] W)) (V V' : Fin h → (U →ₗ[ℝ] (Fin d_v → ℝ))) :
    Module.finrank ℝ (LinearMap.range (∑ a ∈ K, ((O' a).comp (V' a) - (O a).comp (V a)))) ≤
      2 * K.card * d_v := by
  have hsub : (∑ a ∈ K, ((O' a).comp (V' a) - (O a).comp (V a))) =
      (∑ a ∈ K, (O' a).comp (V' a)) + ∑ a ∈ K, ((-O a).comp (V a)) := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun a _ => by ext x; simp [sub_eq_add_neg]
  rw [hsub]
  have h1 := finrank_range_add_le (∑ a ∈ K, (O' a).comp (V' a)) (∑ a ∈ K, ((-O a).comp (V a)))
  have h2 := multiHead_subset_finrank_le K O' V'
  have h3 := multiHead_subset_finrank_le K (fun a => -O a) V
  have hmul : 2 * K.card * d_v = K.card * d_v + K.card * d_v := by ring
  omega

/-- Multi-head cellular sheaf `H¹` and `H⁰` rank-change cap (`≤ k * d_v`). -/
theorem multiHead_sheaf_H1_H0_rank_change_bound {V E : Type*} [Fintype V] [Fintype E]
    {G : DirGraph V E} (F : CellularSheaf G)
    (resSrc' : ∀ e : E, (Fin (F.vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (resTgt' : ∀ e : E, (Fin (F.vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    {h d_v : ℕ} (K : Finset (Fin h))
    (O : Fin h → ((Fin d_v → ℝ) →ₗ[ℝ] C1 F))
    (W : Fin h → (C0 F →ₗ[ℝ] (Fin d_v → ℝ)))
    (hΔ : δ0 (editedSheaf F resSrc' resTgt') - δ0 F = ∑ a ∈ K, (O a).comp (W a)) :
    let F' := editedSheaf F resSrc' resTgt'
    |(Module.finrank ℝ (H1 F') : ℤ) - (Module.finrank ℝ (H1 F) : ℤ)| ≤ (K.card * d_v : ℤ) ∧
    |(Module.finrank ℝ (H0 F') : ℤ) - (Module.finrank ℝ (H0 F) : ℤ)| ≤ (K.card * d_v : ℤ) := by
  intro F'
  have hrank_z : (Module.finrank ℝ (LinearMap.range (δ0 F' - δ0 F)) : ℤ) ≤ (K.card * d_v : ℤ) := by
    exact_mod_cast (hΔ ▸ multiHead_subset_finrank_le K O W)
  exact ⟨le_trans (linear_cokernel_rank_change_le (δ0 F) (δ0 F')) hrank_z,
    le_trans (linear_kernel_rank_change_le (δ0 F) (δ0 F')) hrank_z⟩

/-- Multi-head cellular sheaf obstruction survival: if `k * d_v < dim H¹(G; F)`, then
no `k`-head edit eliminates the gluing obstruction (`0 < dim H¹(G; F')`). -/
theorem multiHead_sheaf_obstruction_survives {V E : Type*} [Fintype V] [Fintype E]
    {G : DirGraph V E} (F : CellularSheaf G)
    (resSrc' : ∀ e : E, (Fin (F.vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (resTgt' : ∀ e : E, (Fin (F.vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    {h d_v : ℕ} (K : Finset (Fin h))
    (O : Fin h → ((Fin d_v → ℝ) →ₗ[ℝ] C1 F))
    (W : Fin h → (C0 F →ₗ[ℝ] (Fin d_v → ℝ)))
    (hΔ : δ0 (editedSheaf F resSrc' resTgt') - δ0 F = ∑ a ∈ K, (O a).comp (W a))
    (hlt : K.card * d_v < Module.finrank ℝ (H1 F)) :
    let F' := editedSheaf F resSrc' resTgt'
    0 < Module.finrank ℝ (H1 F') ∧
      Module.finrank ℝ (H1 F) - K.card * d_v ≤ Module.finrank ℝ (H1 F') := by
  intro F'
  have h1 := (abs_le.mp (multiHead_sheaf_H1_H0_rank_change_bound F resSrc' resTgt' K O W hΔ).1).1
  dsimp only [F'] at h1 ⊢
  omega

/-- Joint-OV multi-head obstruction survival corollary (`2 * k * d_v` threshold). -/
theorem multiHead_jointOV_sheaf_obstruction_survives {V E : Type*} [Fintype V] [Fintype E]
    {G : DirGraph V E} (F : CellularSheaf G)
    (resSrc' : ∀ e : E, (Fin (F.vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (resTgt' : ∀ e : E, (Fin (F.vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    {h d_v : ℕ} (K : Finset (Fin h))
    (O O' : Fin h → ((Fin d_v → ℝ) →ₗ[ℝ] C1 F))
    (W W' : Fin h → (C0 F →ₗ[ℝ] (Fin d_v → ℝ)))
    (hΔ : δ0 (editedSheaf F resSrc' resTgt') - δ0 F =
      ∑ a ∈ K, ((O' a).comp (W' a) - (O a).comp (W a)))
    (hlt : 2 * K.card * d_v < Module.finrank ℝ (H1 F)) :
    let F' := editedSheaf F resSrc' resTgt'
    |(Module.finrank ℝ (H1 F') : ℤ) - (Module.finrank ℝ (H1 F) : ℤ)| ≤ (2 * K.card * d_v : ℤ) ∧
      0 < Module.finrank ℝ (H1 F') := by
  intro F'
  have hrank : Module.finrank ℝ (LinearMap.range (δ0 F' - δ0 F)) ≤ 2 * K.card * d_v :=
    hΔ ▸ multiHead_jointOV_edit_finrank_le K O O' W W'
  have hbd : |(Module.finrank ℝ (H1 F') : ℤ) - (Module.finrank ℝ (H1 F) : ℤ)| ≤ (2 * K.card * d_v : ℤ) :=
    le_trans (linear_cokernel_rank_change_le (δ0 F) (δ0 F')) (by exact_mod_cast hrank)
  have hlo := (abs_le.mp hbd).1
  have hlt_z : (2 * K.card * d_v : ℤ) < (Module.finrank ℝ (H1 F) : ℤ) := by exact_mod_cast hlt
  exact ⟨hbd, by omega⟩

/-- Concrete single-edge multi-head restriction edit survival witness. -/
theorem multiHead_edgeEdit_sheaf_obstruction_survives {V E : Type*} [Fintype V] [Fintype E]
    [DecidableEq E] {G : DirGraph V E} (F : CellularSheaf G) (e₀ : E)
    {h d_v : ℕ} (K : Finset (Fin h))
    (O : Fin h → ((Fin d_v → ℝ) →ₗ[ℝ] (Fin (F.eDim e₀) → ℝ)))
    (W : Fin h → ((Fin (F.vDim (G.tgt e₀)) → ℝ) →ₗ[ℝ] (Fin d_v → ℝ))) :
    let resTgt' : ∀ e : E, (Fin (F.vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ) :=
      fun e => if he : e = e₀ then he ▸ (F.resTgt e₀ + ∑ a ∈ K, (O a).comp (W a)) else F.resTgt e
    let F' := editedSheaf F F.resSrc resTgt'
    |(Module.finrank ℝ (H1 F') : ℤ) - (Module.finrank ℝ (H1 F) : ℤ)| ≤ (K.card * d_v : ℤ) ∧
      (K.card * d_v < Module.finrank ℝ (H1 F) → 0 < Module.finrank ℝ (H1 F')) := by
  intro resTgt' F'
  let incl : (Fin (F.eDim e₀) → ℝ) →ₗ[ℝ] C1 F :=
    { toFun := fun v => WithLp.toLp 2 (fun p : Σ e : E, Fin (F.eDim e) =>
        if he : p.1 = e₀ then v (he ▸ p.2) else 0)
      map_add' := fun u v => by
        ext ⟨e, i⟩; change (if he : e = e₀ then (u + v) (he ▸ i) else 0) =
          (if he : e = e₀ then u (he ▸ i) else 0) + (if he : e = e₀ then v (he ▸ i) else 0)
        by_cases he : e = e₀
        · subst he; simp
        · simp [he]
      map_smul' := fun r u => by
        ext ⟨e, i⟩; change (if he : e = e₀ then (r • u) (he ▸ i) else 0) =
          r * (if he : e = e₀ then u (he ▸ i) else 0)
        by_cases he : e = e₀
        · subst he; simp
        · simp [he] }
  let proj : C0 F →ₗ[ℝ] (Fin (F.vDim (G.tgt e₀)) → ℝ) :=
    { toFun := fun φ => stalkAt F φ (G.tgt e₀), map_add' := fun _ _ => rfl, map_smul' := fun _ _ => rfl }
  have hΔ : δ0 F' - δ0 F = ∑ a ∈ K, (incl.comp (O a)).comp ((W a).comp proj) := by
    ext φ ⟨e, i⟩
    change (F'.resTgt e (stalkAt F' φ (G.tgt e)) i - F'.resSrc e (stalkAt F' φ (G.src e)) i) -
        (F.resTgt e (stalkAt F φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i) =
      ((∑ a ∈ K, (incl.comp (O a)).comp ((W a).comp proj)) φ).ofLp ⟨e, i⟩
    rw [LinearMap.sum_apply, WithLp.ofLp_sum, Finset.sum_apply]
    by_cases he : e = e₀
    · subst he
      have hrhs : ∑ a ∈ K, (incl (O a (W a (stalkAt F φ (G.tgt e))))).ofLp ⟨e, i⟩ =
          ∑ a ∈ K, O a (W a (stalkAt F φ (G.tgt e))) i :=
        Finset.sum_congr rfl fun a _ => by simp [incl]
      have hres : F'.resTgt e (stalkAt F' φ (G.tgt e)) i =
          F.resTgt e (stalkAt F φ (G.tgt e)) i + ∑ a ∈ K, O a (W a (stalkAt F φ (G.tgt e))) i := by
        simp [F', editedSheaf, resTgt']; rfl
      change (F'.resTgt e (stalkAt F' φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i) -
          (F.resTgt e (stalkAt F φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i) =
        ∑ a ∈ K, (incl (O a (W a (stalkAt F φ (G.tgt e))))).ofLp ⟨e, i⟩
      rw [hres, hrhs]; ring
    · have hrhs : ∑ a ∈ K, (incl (O a (W a (stalkAt F φ (G.tgt e₀))))).ofLp ⟨e, i⟩ = 0 :=
        Finset.sum_eq_zero fun a _ => by simp [incl, he]
      have hres : F'.resTgt e (stalkAt F' φ (G.tgt e)) i = F.resTgt e (stalkAt F φ (G.tgt e)) i := by
        simp only [F', editedSheaf, resTgt', he, ↓reduceDIte]; rfl
      change (F'.resTgt e (stalkAt F' φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i) -
          (F.resTgt e (stalkAt F φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i) =
        ∑ a ∈ K, (incl (O a (W a (stalkAt F φ (G.tgt e₀))))).ofLp ⟨e, i⟩
      rw [hres, hrhs]; ring
  exact ⟨(multiHead_sheaf_H1_H0_rank_change_bound F F.resSrc resTgt' K
      (fun a => incl.comp (O a)) (fun a => (W a).comp proj) hΔ).1,
    fun hlt => (multiHead_sheaf_obstruction_survives F F.resSrc resTgt' K
      (fun a => incl.comp (O a)) (fun a => (W a).comp proj) hΔ hlt).1⟩

end MultiHeadSheafCap

end StandaloneProofs.MechanisticInterpretability.QuadraticHyperboloidCurvatureAndResidualDepth
