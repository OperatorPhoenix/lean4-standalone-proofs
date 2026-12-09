import Mathlib

/-!
# Normalized-Ball Readout Convexity, Sharp Fixed-Fan Control Flip, Dunkl–Williams RMSNorm Damping & Residual Invertibility

A self-contained Lean 4 formalization (depending only on `Mathlib`) unifying five coupled theorems
on Pre-Norm readout geometry, fixed-fan perturbation thresholds, `ε`-regularized Dunkl–Williams
angular damping, and Banach bi-Lipschitz residual invertibility:

1. **Exact Normalized-Read Euclidean-Ball Decision Theorem & Radical-Free Quartic Elimination:**
   reduces universal certification of a biased normalized linear readout
   `b + A ⟨e, x⟩ / √(ε + ‖x‖² / D) ≥ c` over any closed Euclidean ball `B(x₀, r)` in any real
   inner-product space with `dim ≥ 2` to an exact 1D slice envelope (`NormalizedReadBall.threshold_iff`,
   `NormalizedReadBall.strict_threshold_iff`) and an exact radical-free 1D quartic test
   (`NormalizedQuarticRule.complete_weak`, `complete_strict`, `source_weak`, `source_strict`),
   together with exact inverse fibers and normalized images of quadratic source regions
   (`normVec_eq_iff_radial_source`, `normVec_image_affine_quadratic`, `normVec_image_quadratic`).
2. **Pre-Norm Readout Convexity Dichotomy, Routing Obstructions & Biased Ball Dominance:**
   proves convexity of linear readout greedy cells (`closedGreedyCell_convex`,
   `strictGreedyCell_convex`, `tieBrokenGreedyCell_convex`), routing obstructions
   (`routing_triple_obstruction`, `routing_adjacency_obstruction`, `routing_destination_sound`),
   the exact Pre-Norm convexity dichotomy (`prenorm_strict_region_convex_iff`: convex iff
   `b ≤ 0 ∨ A √D ≤ b`, with explicit orthogonal-energy midpoint flip
   `prenorm_midpoint_flips_of_pos_bias`), exact biased Pre-Norm ball `↔` certification
   (`biased_prenorm_ball_margin_ge_iff`, `biased_prenorm_ball_strictGreedyCell_iff`,
   `biased_prenorm_ball_tieBrokenGreedyCell_iff`), and universal + strict radial dominance over
   isotropic funnel Lipschitz screens (`funnel_ball_margin_screen_le_envelope`,
   `radial_ball_nonconvex_biased_envelope_certifies`, `radial_ball_boundary_flip_witness`).
3. **Sharp `κ = 2 CS - 1` Fixed-Fan Control Flip Law & Normalized Equal-Bias Dichotomy:**
   establishes the exact condition identity `κ = G / M = 2 CS - 1` (`kappa_eq_two_classShare_sub_one`),
   the unimprovable coordinatewise-relative no-flip equivalence `ε < r* = 1 / κ`
   (`sharp_no_flip_iff`, `sharp_nonneg_margin_iff`, `flipRadius_unimprovable`), uniqueness of the
   boundary zero adversary (`boundary_adversary_hits_zero`, `boundary_zero_unique_on_support`),
   balanced `(+c, -c)` cancellation-injection dynamics (`cancellation_injection_exact`), fixed-norm
   delivery erase projections (`eraseWrite_proj`, `eraseWrite_annihilates`, `eraseWrite_preserves_orth`),
   and the exact normalized equal-bias flip dichotomy (`normalized_sharp_flip_law_iff_equal_bias`).
4. **ε-Regularized Dunkl–Williams Angular Damping, Ball-Wise Lipschitz Dimension Dichotomy &
   SwiGLU Non-Vacuity:**
   proves the `ε`-regularized Dunkl–Williams inequality `‖ν(x) - ν(y)‖ ≤ 2 ‖x - y‖ / (σ(x) + σ(y))`
   (`dw_core`, `radial_dunkl_williams`, `dw_normVec_dunkl_williams`) with exact sphere equality
   characterization (`dw_normVec_eq_iff`), classical Dunkl–Williams (`dw_unit_projection`,
   `dw_unit_projection_eq_iff`), sharp global constant `1 / √ε` never attained
   (`dw_normVec_global_lipschitz_sharp_iff`, `normVec_global_lipschitz_strict`), the ball-wise
   Lipschitz dimension dichotomy (`1 / σ_min` when `dim ≥ 2` via `normVec_ball_lipschitz_sharp_iff`
   vs. radial `ε / σ_min³` in 1D via `normVec_ball_lipschitz_sharp_iff_one_dim`), the improved
   Dunkl–Williams funnel screen (`dw_funnel_ball_margin_screen`, `radial_ball_dw_strictly_beats_funnel`),
   depth-uniform pre-norm stack damping (`discrete_gronwall_exp`, `prenorm_stack_damping_geometric`,
   `prenorm_eps_stack_damping`), and SwiGLU unit-sphere non-vacuity
   (`swiglu_unit_sphere_hypotheses_nonvacuous`, `prenorm_eps_swiglu_stack_damping`).
5. **Residual Bi-Lipschitz Invertibility, Pre-Norm Global/Exterior-Shell Certificates &
   Zero-Collision Quantized Hidden States:**
   formalizes Banach bi-Lipschitz residual invertibility (`resBlock_bilipschitz`,
   `resBlock_bijective_of_complete`, `resBlock_bilipschitz_inverse`,
   `resBlock_fixed_point_error_bound`, `resBlock_sharp_collapse_at_one`), heterogeneous depth-`d`
   conditioning cones (`evalResStack_heterogeneous_bilipschitz`,
   `evalResStack_heterogeneous_bijective`), deterministic global (`M < √ε`) and exterior-shell
   (`M < √(ε + R² / D)`) Pre-Norm invertibility certificates (`prenormResBlock_global_bijective`,
   `prenormResBlock_shell_injective`, `prenorm_sink_damped_attn_bijective`,
   `prenorm_qk_gauge_preserves_resBlock`), and exact zero-collision quantization separation
   thresholds with zero-slack sharpness (`quantized_resStack_zero_collision`,
   `quantized_prenormResBlock_iterate_zero_collision`, `quantized_collision_sharp_at_threshold`).

## Prior Art & Attribution
- **Provenance:**
  - *Exact Normalized-Read Euclidean-Ball Decision Theorem & Biased Pre-Norm Convexity Dichotomy:*
    `No Prior Art Found (with exact search queries checked)` for the zero-relaxation-gap 1D
    radical-free quartic `iff` over LayerNorm/RMSNorm balls + `Exact Sharpening / Boundary Counterexample`
    for the Pre-Norm convexity dichotomy and equal-bias sharp flip law.
    Search queries checked:
    `"NormalizedReadBall" OR ("LayerNorm" OR "RMSNorm" "Euclidean ball" "quartic" "exact" "if and only if")`;
    `exact quartic criterion LayerNorm RMSNorm linear classifier Euclidean ball robustness certification necessary and sufficient`.
  - *Sharp Fixed-Fan Control Flip Law (`κ = 2 CS - 1`):* `Exact Sharpening / Boundary Counterexample`.
  - *ε-Regularized Dunkl–Williams Law for RMSNorm & Ball-Wise Lipschitz Dimension Dichotomy:*
    `Exact Sharpening / Boundary Counterexample`.
  - *Banach Bi-Lipschitz Residual Invertibility & Zero-Collision Quantization:*
    `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Charles F. Dunkl & Kenneth S. Williams**, "A simple norm inequality,"
    *American Mathematical Monthly* 71(1):53–54, 1964
    (`‖x / ‖x‖ - y / ‖y‖‖ ≤ 4 ‖x - y‖ / (‖x‖ + ‖y‖)` in general normed spaces).
  - **William A. Kirk & Malcolm F. Smiley**, "Another characterization of inner product spaces,"
    *American Mathematical Monthly* 71(8):880–882, 1964
    (proves the sharpened constant `2` characterizes real inner-product spaces).
  - **Nicholas J. Higham**, *Accuracy and Stability of Numerical Algorithms*, 2nd ed., SIAM, 2002,
    Chapters 3–4 (conditioning of summation and cancellation sensitivity).
  - **Jimmy Lei Ba, Jamie Ryan Kiros & Geoffrey E. Hinton**, "Layer Normalization,"
    arXiv:1607.06450, 2016.
  - **Biao Zhang & Rico Sennrich**, "Root Mean Square Layer Normalization," *NeurIPS 2019*
    (RMSNorm definition `σ(x) = √(ε + ‖x‖² / D)`).
  - **Jens Behrmann, Will Grathwohl, Ricky T. Q. Chen, David Duvenaud & Jörn-Henrik Jacobsen**,
    "Invertible Residual Networks," *ICML 2019* (`Lip(f) < 1` Banach contraction invertibility for
    residual blocks `B(x) = x + f(x)`).
  - **Ruibin Xiong, Yunchang Yang, Di He, Kai Zheng, Shuxin Zheng, Chen Xing, Huishuai Zhang,
    Yanyan Lan, Liwei Wang & Tie-Yan Liu**, "On Layer Normalization in the Transformer Architecture,"
    *ICML 2020* (Pre-LN residual block formulation).
  - **Hyunjik Kim, George Papamakarios & Andriy Mnih**, "The Lipschitz Constant of Self-Attention,"
    *ICML 2021* (Lipschitz analysis of Transformer blocks).
  - **Guangxuan Xiao, Yuandong Tian, Beidi Chen, Song Han & Mike Lewis**, "Efficient Streaming
    Language Models with Attention Sinks," *ICLR 2024* (attention-sink formulation).
- **Exact Contribution Beyond Literature:**
  1. Reduces universal certification of a biased normalized linear readout over any closed
     Euclidean ball `B(x₀, r)` (`dim E ≥ 2`) to an exact 1D radical-free quartic criterion with
     zero relaxation gap, proves the exact Pre-Norm convexity dichotomy (`b ≤ 0 ∨ A √D ≤ b`),
     establishes universal dominance and a 1-parameter radial separation family over isotropic
     funnel screens, and proves the equal-bias sharp flip dichotomy (`c t = c j`).
  2. Proves the `ε`-regularized Dunkl–Williams law for RMSNorm with exact sphere equality
     characterization (`‖x‖ = ‖y‖`), the ball-wise local Lipschitz dimension dichotomy (`1 / σ_min`
     when `dim ≥ 2` vs. radial `ε / σ_min³` in 1D), and the SwiGLU unit-sphere non-vacuity witness
     showing why global-Lipschitz residual-step theorems are vacuous for SwiGLU.
  3. Formalizes Banach bi-Lipschitz residual invertibility on complete normed spaces, deterministic
     global (`M < √ε`) and exterior-shell (`M < √(ε + R² / D)`) Pre-Norm invertibility certificates,
     and the exact zero-collision quantization threshold `Δ √n / ∏ (1 - L_ℓ)` with zero-slack
     boundary collision witness.

## Scope & Non-Claims
- `NormalizedReadBall.threshold_iff`, `prenorm_midpoint_flips_of_pos_bias`, and
  `normVec_ball_lipschitz_sharp_iff` require an orthogonal unit direction `u ⊥ e` (i.e.,
  `dim E ≥ 2`); in 1D, transverse norm `s = 0` collapses the slice to a single point and the local
  ball Lipschitz constant on `(0, ∞)` drops to the radial constant `ε / σ_min³`.
- Radical-free polynomial elimination (`NormalizedQuarticRule`) carries explicit sign-sheet guards
  (`0 ≤ z`, `0 < τ`, etc.); naive squaring without sign guards introduces spurious sheets.
- `dw_normVec_dunkl_williams` requires a real inner-product space (Euclidean norm; fails with
  constant `2` in non-Hilbert Banach norms by Kirk–Smiley 1964).
- Depth-uniform damping (`prenorm_stack_damping_geometric`) requires an explicit geometric
  residual-norm growth hypothesis `‖h_l‖ ≥ ρ₀ q^l` (`q > 1`); this file does not prove that
  trained network norms grow geometrically.
- Residual invertibility certificates assume caller-supplied Lipschitz bounds `L < 1` (or `M < √ε`
  / `M < √(ε + R² / D)`) and coordinatewise uniform `Δ`-quantization without dynamic-range
  clipping; they do not claim empirical weight norms of any specific trained checkpoint satisfy
  these inequalities.
-/

set_option autoImplicit false

namespace StandaloneProofs.MechanisticInterpretability.NormalizedBallReadoutConvexityAndControlFlip

open scoped BigOperators Matrix
open Finset

/-! ## Section 1: Exact Normalized-Read Euclidean-Ball Decision Theorem & Radical-Free Quartic Elimination -/

namespace NormalizedProjectionObservation
noncomputable section

section Algebra
variable {E F : Type*} [AddCommGroup E] [Module ℝ E]
  [AddCommGroup F] [Module ℝ F]

/-- Centering map `C(v) = v - m(v) • h` and rank-one normalization correction `r(v) • z`. -/
theorem centering_defect (A : E →ₗ[ℝ] F) (m r : E →ₗ[ℝ] ℝ) (h z v : E) :
    A ((v - m v • h) - r (v - m v • h) • z) - A ((v - m v • h) - r v • z) =
      (m v * r h) • A z := by
  simp only [map_sub, map_smul, smul_eq_mul]
  simp only [sub_smul, mul_smul]
  abel

theorem idempotent_factor (C : E →ₗ[ℝ] E) (Z : E →ₗ[ℝ] E)
    (A : E →ₗ[ℝ] F) (hC : C.comp C = C) :
    (A.comp (LinearMap.id - Z)).comp C = (A.comp (C - Z)).comp C := by
  ext v
  have h := LinearMap.congr_fun hC v
  simp only [LinearMap.comp_apply] at h
  simp [h]

theorem zero_consumer_defect (A : E →ₗ[ℝ] F) (m r : E →ₗ[ℝ] ℝ)
    (h z v : E) (g : F →ₗ[ℝ] ℝ) (hg : g (A z) = 0) :
    g (A ((v - m v • h) - r (v - m v • h) • z)) =
      g (A ((v - m v • h) - r v • z)) := by
  have hd := congrArg g (centering_defect A m r h z v)
  have hz : g (A ((v - m v • h) - r (v - m v • h) • z)) -
      g (A ((v - m v • h) - r v • z)) = 0 := by
    rw [map_sub, map_smul, hg, smul_zero] at hd
    exact hd
  exact sub_eq_zero.mp hz

end Algebra

section Norm
variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [NormedAddCommGroup F] [NormedSpace ℝ F]

theorem contractive_input_bound (C : E →ₗ[ℝ] E) (K : E →ₗ[ℝ] F)
    (bound : ℝ) (hb : 0 ≤ bound)
    (hc : ∀ v, ‖C v‖ ≤ ‖v‖) (hk : ∀ v, ‖K v‖ ≤ bound * ‖v‖) :
    ∀ v, ‖K (C v)‖ ≤ bound * ‖v‖ := by
  intro v
  exact (hk (C v)).trans (mul_le_mul_of_nonneg_left (hc v) hb)

theorem defect_norm (A : E →ₗ[ℝ] F) (m r : E →ₗ[ℝ] ℝ) (h z v : E) :
    ‖A ((v - m v • h) - r (v - m v • h) • z) - A ((v - m v • h) - r v • z)‖ =
      |m v * r h| * ‖A z‖ := by
  rw [centering_defect, norm_smul, Real.norm_eq_abs]

end Norm
end
end NormalizedProjectionObservation

namespace NormalizedReadSlice
noncomputable section

def radius (r mu t : ℝ) : ℝ := Real.sqrt (r ^ 2 - (t - mu) ^ 2)
def lower (beta q : ℝ) : ℝ := max 0 (beta - q)
def upper (beta q : ℝ) : ℝ := beta + q
def admitted (r mu beta t s : ℝ) : Prop :=
  0 ≤ s ∧ (t - mu) ^ 2 + (s - beta) ^ 2 ≤ r ^ 2
def score (D eps A b t s : ℝ) : ℝ :=
  b + A * t / Real.sqrt (eps + (t ^ 2 + s ^ 2) / D)
def minimizingNorm (beta q t : ℝ) : ℝ :=
  if 0 ≤ t then upper beta q else lower beta q
def envelope (D eps A b r mu beta t : ℝ) : ℝ :=
  score D eps A b t (minimizingNorm beta (radius r mu t) t)

theorem radius_sq (r mu t : ℝ) (h : (t - mu) ^ 2 ≤ r ^ 2) :
    (radius r mu t) ^ 2 = r ^ 2 - (t - mu) ^ 2 :=
  Real.sq_sqrt (sub_nonneg.mpr h)

theorem radius_nonneg (r mu t : ℝ) : 0 ≤ radius r mu t := Real.sqrt_nonneg _

theorem lower_nonneg (beta q : ℝ) : 0 ≤ lower beta q := le_max_left _ _

theorem slice_bounds (r mu beta t s : ℝ) (h : admitted r mu beta t s) :
    (t - mu) ^ 2 ≤ r ^ 2 ∧ lower beta (radius r mu t) ≤ s ∧
      s ≤ upper beta (radius r mu t) := by
  obtain ⟨hs, hd⟩ := h
  have ht : (t - mu) ^ 2 ≤ r ^ 2 := by nlinarith [sq_nonneg (s - beta)]
  have hq := radius_nonneg r mu t
  have hq2 := radius_sq r mu t ht
  have hleft : beta - radius r mu t ≤ s := by
    nlinarith [sq_nonneg (s - beta + radius r mu t)]
  have hright : s ≤ beta + radius r mu t := by
    nlinarith [sq_nonneg (s - beta - radius r mu t)]
  exact ⟨ht, max_le hs hleft, hright⟩

theorem lower_admitted (r mu beta t : ℝ) (hb : 0 ≤ beta)
    (ht : (t - mu) ^ 2 ≤ r ^ 2) :
    admitted r mu beta t (lower beta (radius r mu t)) := by
  have hq := radius_nonneg r mu t
  have hq2 := radius_sq r mu t ht
  refine ⟨lower_nonneg _ _, ?_⟩
  by_cases h : 0 ≤ beta - radius r mu t
  · rw [lower, max_eq_right h]; nlinarith
  · rw [lower, max_eq_left (le_of_not_ge h)]; nlinarith

theorem upper_admitted (r mu beta t : ℝ) (hb : 0 ≤ beta)
    (ht : (t - mu) ^ 2 ≤ r ^ 2) :
    admitted r mu beta t (upper beta (radius r mu t)) := by
  have hq := radius_nonneg r mu t
  have hq2 := radius_sq r mu t ht
  constructor
  · exact add_nonneg hb hq
  · dsimp [upper]; nlinarith

theorem minimizing_admitted (r mu beta t : ℝ) (hb : 0 ≤ beta)
    (ht : (t - mu) ^ 2 ≤ r ^ 2) :
    admitted r mu beta t (minimizingNorm beta (radius r mu t) t) := by
  by_cases h : 0 ≤ t
  · simpa [minimizingNorm, h] using upper_admitted r mu beta t hb ht
  · simpa [minimizingNorm, h] using lower_admitted r mu beta t hb ht

theorem scale_pos (D eps t s : ℝ) (hD : 0 < D) (he : 0 < eps) :
    0 < Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) := by
  apply Real.sqrt_pos.mpr
  have hn : 0 ≤ (t ^ 2 + s ^ 2) / D := div_nonneg (by positivity) (le_of_lt hD)
  linarith

theorem scale_mono (D eps t s z : ℝ) (hD : 0 < D)
    (hs : 0 ≤ s) (hz : s ≤ z) :
    Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) ≤ Real.sqrt (eps + (t ^ 2 + z ^ 2) / D) := by
  apply Real.sqrt_le_sqrt
  apply add_le_add (le_refl eps)
  apply div_le_div_of_nonneg_right _ (le_of_lt hD)
  nlinarith

theorem score_antitone_of_nonneg (D eps A b t s z : ℝ)
    (hD : 0 < D) (he : 0 < eps) (hA : 0 ≤ A) (ht : 0 ≤ t)
    (hs : 0 ≤ s) (hz : s ≤ z) : score D eps A b t z ≤ score D eps A b t s := by
  unfold score
  apply add_le_add (le_refl b)
  exact div_le_div_of_nonneg_left (mul_nonneg hA ht)
    (scale_pos D eps t s hD he) (scale_mono D eps t s z hD hs hz)

theorem score_monotone_of_nonpos (D eps A b t s z : ℝ)
    (hD : 0 < D) (he : 0 < eps) (hA : 0 ≤ A) (ht : t ≤ 0)
    (hs : 0 ≤ s) (hz : s ≤ z) : score D eps A b t s ≤ score D eps A b t z := by
  have hp : 0 ≤ -(A * t) := neg_nonneg.mpr (mul_nonpos_of_nonneg_of_nonpos hA ht)
  have h := div_le_div_of_nonneg_left hp (scale_pos D eps t s hD he)
    (scale_mono D eps t s z hD hs hz)
  simp only [neg_div] at h
  dsimp [score]
  linarith

theorem complete_lower (D eps A b r mu beta t s : ℝ)
    (hD : 0 < D) (he : 0 < eps) (hA : 0 ≤ A)
    (h : admitted r mu beta t s) :
    envelope D eps A b r mu beta t ≤ score D eps A b t s := by
  obtain ⟨_, hlo, hhi⟩ := slice_bounds r mu beta t s h
  by_cases ht : 0 ≤ t
  · simpa [envelope, minimizingNorm, ht] using
      score_antitone_of_nonneg D eps A b t s (upper beta (radius r mu t))
        hD he hA ht h.1 hhi
  · simpa [envelope, minimizingNorm, ht] using
      score_monotone_of_nonpos D eps A b t (lower beta (radius r mu t)) s
        hD he hA (le_of_not_ge ht) (lower_nonneg _ _) hlo

/-- Exact attainment in the scalar slice image (weak threshold). -/
theorem threshold_iff (D eps A b r mu beta c : ℝ)
    (hD : 0 < D) (he : 0 < eps) (hA : 0 ≤ A) (hb : 0 ≤ beta) :
    (∀ t s, admitted r mu beta t s → c ≤ score D eps A b t s) ↔
      (∀ t, (t - mu) ^ 2 ≤ r ^ 2 → c ≤ envelope D eps A b r mu beta t) := by
  constructor
  · intro h t ht
    exact h t _ (minimizing_admitted r mu beta t hb ht)
  · intro h t s hs
    exact le_trans (h t (slice_bounds r mu beta t s hs).1)
      (complete_lower D eps A b r mu beta t s hD he hA hs)

/-- Exact attainment in the scalar slice image (strict threshold). -/
theorem strict_threshold_iff (D eps A b r mu beta c : ℝ)
    (hD : 0 < D) (he : 0 < eps) (hA : 0 ≤ A) (hb : 0 ≤ beta) :
    (∀ t s, admitted r mu beta t s → c < score D eps A b t s) ↔
      (∀ t, (t - mu) ^ 2 ≤ r ^ 2 → c < envelope D eps A b r mu beta t) := by
  constructor
  · intro h t ht
    exact h t _ (minimizing_admitted r mu beta t hb ht)
  · intro h t s hs
    exact lt_of_lt_of_le (h t (slice_bounds r mu beta t s hs).1)
      (complete_lower D eps A b r mu beta t s hD he hA hs)

section Geometry
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

theorem orthogonal_sq (e w : E) (t : ℝ) (he : ‖e‖ = 1)
    (hw : inner ℝ e w = 0) : ‖t • e + w‖ ^ 2 = t ^ 2 + ‖w‖ ^ 2 := by
  rw [norm_add_sq_real, real_inner_smul_left, hw, norm_smul, Real.norm_eq_abs, he]
  rw [mul_one, sq_abs]
  ring

theorem source_admitted (e v w : E) (t mu r : ℝ) (he : ‖e‖ = 1)
    (hv : inner ℝ e v = 0) (hw : inner ℝ e w = 0)
    (h : ‖(t - mu) • e + (w - v)‖ ^ 2 ≤ r ^ 2) :
    admitted r mu ‖v‖ t ‖w‖ := by
  have hvw : inner ℝ e (w - v) = 0 := by rw [inner_sub_right, hw, hv, sub_self]
  rw [orthogonal_sq e (w - v) (t - mu) he hvw] at h
  have h1 : ‖w‖ - ‖v‖ ≤ ‖w - v‖ := norm_sub_norm_le w v
  have h2 : ‖v‖ - ‖w‖ ≤ ‖w - v‖ := by
    simpa only [norm_sub_rev v w] using norm_sub_norm_le v w
  have hn := norm_nonneg (w - v)
  have hsq : (‖w‖ - ‖v‖) ^ 2 ≤ ‖w - v‖ ^ 2 := by nlinarith
  exact ⟨norm_nonneg w, by linarith⟩

end Geometry
end
end NormalizedReadSlice

namespace NormalizedReadBall
open NormalizedReadSlice
noncomputable section
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

def read (D eps A b : ℝ) (e x : E) : ℝ :=
  b + A * inner ℝ e x / Real.sqrt (eps + ‖x‖ ^ 2 / D)

theorem sub_chart (e v w : E) (t mu : ℝ) :
    (t • e + w) - (mu • e + v) = (t - mu) • e + (w - v) := by
  rw [sub_smul]
  abel

theorem chart (e x : E) (he : ‖e‖ = 1) :
    inner ℝ e (x - (inner ℝ e x) • e) = 0 ∧
      (inner ℝ e x) • e + (x - (inner ℝ e x) • e) = x := by
  constructor
  · rw [inner_sub_right, real_inner_smul_right, real_inner_self_eq_norm_sq, he]
    ring
  · abel

theorem read_chart (D eps A b t : ℝ) (e w : E) (he : ‖e‖ = 1)
    (hw : inner ℝ e w = 0) :
    read D eps A b e (t • e + w) = score D eps A b t ‖w‖ := by
  unfold read score
  rw [inner_add_right, real_inner_smul_right, real_inner_self_eq_norm_sq, he, hw,
    orthogonal_sq e w t he hw]
  simp

/-- Every admitted scalar norm `s` is realized inside the Euclidean ball using an orthogonal unit
direction `u ⊥ e`. -/
theorem lift_slice (e v u : E) (t mu r s : ℝ) (he : ‖e‖ = 1)
    (hv : inner ℝ e v = 0) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0)
    (h : admitted r mu ‖v‖ t s) :
    ∃ w : E, inner ℝ e w = 0 ∧ ‖w‖ = s ∧
      ‖(t - mu) • e + (w - v)‖ ^ 2 ≤ r ^ 2 := by
  obtain ⟨hs, hd⟩ := h
  by_cases hz : ‖v‖ = 0
  · have hv0 : v = 0 := norm_eq_zero.mp hz
    refine ⟨s • u, ?_, ?_, ?_⟩
    · rw [real_inner_smul_right, heu, mul_zero]
    · rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg hs, hu, mul_one]
    · have ho : inner ℝ e (s • u - v) = 0 := by
        rw [hv0, sub_zero, real_inner_smul_right, heu, mul_zero]
      rw [orthogonal_sq e (s • u - v) (t - mu) he ho, hv0, sub_zero,
        norm_smul, Real.norm_eq_abs, abs_of_nonneg hs, hu, mul_one]
      simpa [hz] using hd
  · have hb : 0 < ‖v‖ := lt_of_le_of_ne (norm_nonneg _) (Ne.symm hz)
    let k := s / ‖v‖
    have hk : 0 ≤ k := div_nonneg hs (le_of_lt hb)
    have hn : ‖k • v‖ = s := by
      rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg hk]
      exact div_mul_cancel₀ s hz
    have ho : inner ℝ e (k • v) = 0 := by rw [real_inner_smul_right, hv, mul_zero]
    have hdif : ‖k • v - v‖ ^ 2 = (s - ‖v‖) ^ 2 := by
      have hvv : k • v - v = (k - 1) • v := by rw [sub_smul, one_smul]
      rw [hvv, norm_smul, Real.norm_eq_abs, mul_pow, sq_abs]
      dsimp [k]
      field_simp
    refine ⟨k • v, ho, hn, ?_⟩
    have hsub : inner ℝ e (k • v - v) = 0 := by rw [inner_sub_right, ho, hv, sub_self]
    rw [orthogonal_sq e (k • v - v) (t - mu) he hsub, hdif]
    exact hd

/-- **Exact Normalized-Read Euclidean-Ball Decision Theorem (weak threshold):**
on any real inner-product space with `dim ≥ 2` (`e ⊥ u` unit vectors), `c ≤ read D eps A b e x`
holds across the entire closed ball `‖x - (μ • e + v)‖² ≤ r²` iff `c ≤ envelope` on `[μ - r, μ + r]`. -/
theorem threshold_iff (D eps A b r mu c : ℝ) (e v u : E)
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 ≤ A)
    (he : ‖e‖ = 1) (hv : inner ℝ e v = 0) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0) :
    (∀ x : E, ‖x - (mu • e + v)‖ ^ 2 ≤ r ^ 2 → c ≤ read D eps A b e x) ↔
      (∀ t, (t - mu) ^ 2 ≤ r ^ 2 → c ≤ envelope D eps A b r mu ‖v‖ t) := by
  constructor
  · intro h t ht
    let s := minimizingNorm ‖v‖ (radius r mu t) t
    obtain ⟨w, hw, hn, hball⟩ := lift_slice e v u t mu r s he hv hu heu
      (minimizing_admitted r mu ‖v‖ t (norm_nonneg _) ht)
    have hc := h (t • e + w) (by simpa only [sub_chart] using hball)
    rw [read_chart D eps A b t e w he hw, hn] at hc
    exact hc
  · intro h x hx
    let t := inner ℝ e x
    let w := x - t • e
    obtain ⟨hw, hrep⟩ := chart e x he
    have hball : ‖(t - mu) • e + (w - v)‖ ^ 2 ≤ r ^ 2 := by
      rw [← sub_chart, hrep]
      exact hx
    have ha := source_admitted e v w t mu r he hv hw hball
    have hc := le_trans (h t (slice_bounds r mu ‖v‖ t ‖w‖ ha).1)
      (complete_lower D eps A b r mu ‖v‖ t ‖w‖ hD heps hA ha)
    rw [← hrep, read_chart D eps A b t e w he hw]
    exact hc

/-- **Exact Normalized-Read Euclidean-Ball Decision Theorem (strict threshold):**
strict (`<`) counterpart of `NormalizedReadBall.threshold_iff`. -/
theorem strict_threshold_iff (D eps A b r mu c : ℝ) (e v u : E)
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 ≤ A)
    (he : ‖e‖ = 1) (hv : inner ℝ e v = 0) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0) :
    (∀ x : E, ‖x - (mu • e + v)‖ ^ 2 ≤ r ^ 2 → c < read D eps A b e x) ↔
      (∀ t, (t - mu) ^ 2 ≤ r ^ 2 → c < envelope D eps A b r mu ‖v‖ t) := by
  constructor
  · intro h t ht
    let s := minimizingNorm ‖v‖ (radius r mu t) t
    obtain ⟨w, hw, hn, hball⟩ := lift_slice e v u t mu r s he hv hu heu
      (minimizing_admitted r mu ‖v‖ t (norm_nonneg _) ht)
    have hc := h (t • e + w) (by simpa only [sub_chart] using hball)
    rw [read_chart D eps A b t e w he hw, hn] at hc
    exact hc
  · intro h x hx
    let t := inner ℝ e x
    let w := x - t • e
    obtain ⟨hw, hrep⟩ := chart e x he
    have hball : ‖(t - mu) • e + (w - v)‖ ^ 2 ≤ r ^ 2 := by
      rw [← sub_chart, hrep]
      exact hx
    have ha := source_admitted e v w t mu r he hv hw hball
    have hc := lt_of_lt_of_le (h t (slice_bounds r mu ‖v‖ t ‖w‖ ha).1)
      (complete_lower D eps A b r mu ‖v‖ t ‖w‖ hD heps hA ha)
    rw [← hrep, read_chart D eps A b t e w he hw]
    exact hc

end
end NormalizedReadBall

namespace NormalizedRegionLift
noncomputable section
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

def scale (D eps : ℝ) (x : E) : ℝ := Real.sqrt (eps + ‖x‖ ^ 2 / D)
def Graph (D eps : ℝ) (x : E) (t : ℝ) : Prop :=
  0 < t ∧ D * t ^ 2 = D * eps + ‖x‖ ^ 2
def read (D eps : ℝ) (a : E) (c : ℝ) (x : E) : ℝ :=
  c + inner ℝ a x / scale D eps x
def comparison (a b : E) (c d m t : ℝ) (x : E) : ℝ :=
  inner ℝ (a - b) x + (c - d - m) * t

omit [InnerProductSpace ℝ E] in
theorem scale_pos (D eps : ℝ) (x : E) (hD : 0 < D) (heps : 0 < eps) :
    0 < scale D eps x := by
  simpa [scale] using NormalizedReadSlice.scale_pos D eps 0 ‖x‖ hD heps

omit [InnerProductSpace ℝ E] in
theorem graph_scale (D eps : ℝ) (x : E) (hD : 0 < D) (heps : 0 < eps) :
    Graph D eps x (scale D eps x) := by
  refine ⟨scale_pos D eps x hD heps, ?_⟩
  have hn : 0 ≤ eps + ‖x‖ ^ 2 / D := by positivity
  dsimp [scale]
  rw [Real.sq_sqrt hn]
  field_simp

omit [InnerProductSpace ℝ E] in
theorem graph_iff (D eps : ℝ) (x : E) (t : ℝ) (hD : 0 < D) (heps : 0 < eps) :
    Graph D eps x t ↔ t = scale D eps x := by
  constructor
  · rintro ⟨ht, he⟩
    have hs : t ^ 2 = eps + ‖x‖ ^ 2 / D := by
      field_simp
      nlinarith
    rw [scale, ← hs, Real.sqrt_sq (le_of_lt ht)]
  · rintro rfl
    exact graph_scale D eps x hD heps

theorem margin_identity (D eps : ℝ) (a b x : E) (c d m t : ℝ)
    (hD : 0 < D) (heps : 0 < eps) (hg : Graph D eps x t) :
    read D eps a c x - read D eps b d x - m = comparison a b c d m t x / t := by
  have ht := (graph_iff D eps x t hD heps).mp hg
  have hn := ne_of_gt hg.1
  dsimp [read, comparison]
  rw [← ht, inner_sub_left]
  field_simp
  ring

theorem strict_margin_iff (D eps : ℝ) (a b x : E) (c d m t : ℝ)
    (hD : 0 < D) (heps : 0 < eps) (hg : Graph D eps x t) :
    m < read D eps a c x - read D eps b d x ↔ 0 < comparison a b c d m t x := by
  rw [← sub_pos, margin_identity D eps a b x c d m t hD heps hg]
  exact div_pos_iff_of_pos_right hg.1

theorem weak_margin_iff (D eps : ℝ) (a b x : E) (c d m t : ℝ)
    (hD : 0 < D) (heps : 0 < eps) (hg : Graph D eps x t) :
    m ≤ read D eps a c x - read D eps b d x ↔ 0 ≤ comparison a b c d m t x := by
  rw [← sub_nonneg, margin_identity D eps a b x c d m t hD heps hg]
  simpa using (le_div_iff₀ hg.1 : 0 ≤ comparison a b c d m t x / t ↔
    0 * t ≤ comparison a b c d m t x)

omit [InnerProductSpace ℝ E] in
theorem region_lift (D eps : ℝ) (R : Set E) (P : E → ℝ → Prop)
    (hD : 0 < D) (heps : 0 < eps) :
    (∃ x ∈ R, P x (scale D eps x)) ↔
    ∃ x ∈ R, ∃ t, Graph D eps x t ∧ P x t := by
  constructor
  · rintro ⟨x, hx, hp⟩
    exact ⟨x, hx, scale D eps x, graph_scale D eps x hD heps, hp⟩
  · rintro ⟨x, hx, t, hg, hp⟩
    rw [(graph_iff D eps x t hD heps).mp hg] at hp
    exact ⟨x, hx, hp⟩

end
end NormalizedRegionLift

namespace NormalizedQuarticCore
noncomputable section

def K (F eps z H Q tau : ℝ) : ℝ :=
  F * z ^ 2 - tau ^ 2 * (F * eps + z ^ 2 + H + Q)
def J (F eps z H Q tau : ℝ) : ℝ :=
  (K F eps z H Q tau) ^ 2 - 4 * tau ^ 4 * H * Q
def V (F eps z tau : ℝ) : ℝ := tau ^ 2 * (F * eps + z ^ 2) - F * z ^ 2

theorem positive_ratio (z d tau : ℝ) (hd : 0 < d) (ht : 0 < tau) :
    tau ≤ z / d ↔ 0 ≤ z ∧ tau ^ 2 * d ^ 2 ≤ z ^ 2 := by
  rw [le_div_iff₀ hd]
  have hp : 0 ≤ tau * d := le_of_lt (mul_pos ht hd)
  constructor
  · intro h
    have hz := le_trans hp h
    have hs := (sq_le_sq₀ hp hz).mpr h
    exact ⟨hz, by nlinarith⟩
  · rintro ⟨hz, h⟩
    apply (sq_le_sq₀ hp hz).mp
    nlinarith

theorem positive_ratio_strict (z d tau : ℝ) (hd : 0 < d) (ht : 0 < tau) :
    tau < z / d ↔ 0 < z ∧ tau ^ 2 * d ^ 2 < z ^ 2 := by
  rw [lt_div_iff₀ hd]
  have hp : 0 < tau * d := mul_pos ht hd
  constructor
  · intro h
    have hz := lt_trans hp h
    have hs := (sq_lt_sq₀ hp.le hz.le).mpr h
    exact ⟨hz, by nlinarith⟩
  · rintro ⟨hz, h⟩
    apply (sq_lt_sq₀ hp.le hz.le).mp
    nlinarith

theorem negative_ratio (z d tau : ℝ) (hd : 0 < d) (ht : tau < 0) (hz : z < 0) :
    tau ≤ z / d ↔ z ^ 2 ≤ tau ^ 2 * d ^ 2 := by
  rw [le_div_iff₀ hd]
  have hp : 0 ≤ -(tau * d) := le_of_lt (neg_pos.mpr (mul_neg_of_neg_of_pos ht hd))
  have hz' : 0 ≤ -z := le_of_lt (neg_pos.mpr hz)
  constructor
  · intro h
    have hs := (sq_le_sq₀ hz' hp).mpr (show -z ≤ -(tau * d) by linarith)
    nlinarith
  · intro h
    have hs := (sq_le_sq₀ hz' hp).mp (show (-z) ^ 2 ≤ (-(tau * d)) ^ 2 by nlinarith)
    linarith

theorem negative_ratio_strict (z d tau : ℝ) (hd : 0 < d) (ht : tau < 0) (hz : z < 0) :
    tau < z / d ↔ z ^ 2 < tau ^ 2 * d ^ 2 := by
  rw [lt_div_iff₀ hd]
  have hp : 0 ≤ -(tau * d) := le_of_lt (neg_pos.mpr (mul_neg_of_neg_of_pos ht hd))
  have hz' : 0 ≤ -z := le_of_lt (neg_pos.mpr hz)
  constructor
  · intro h
    have hs := (sq_lt_sq₀ hz' hp).mpr (show -z < -(tau * d) by linarith)
    nlinarith
  · intro h
    have hs := (sq_lt_sq₀ hz' hp).mp (show (-z) ^ 2 < (-(tau * d)) ^ 2 by nlinarith)
    linarith

theorem radical_weak (k tau H Q : ℝ) (hH : 0 ≤ H) (hQ : 0 ≤ Q) :
    2 * tau ^ 2 * Real.sqrt (H * Q) ≤ k ↔
      0 ≤ k ∧ 0 ≤ k ^ 2 - 4 * tau ^ 4 * H * Q := by
  have hr : 0 ≤ 2 * tau ^ 2 * Real.sqrt (H * Q) := by positivity
  have hs := Real.sq_sqrt (mul_nonneg hH hQ)
  have hh : (2 * tau ^ 2 * Real.sqrt (H * Q)) ^ 2 = 4 * tau ^ 4 * H * Q := by
    calc _ = 4 * tau ^ 4 * (Real.sqrt (H * Q)) ^ 2 := by ring
      _ = _ := by rw [hs]; ring
  constructor
  · intro h
    have hk := le_trans hr h
    have hx := (sq_le_sq₀ hr hk).mpr h
    rw [hh] at hx
    exact ⟨hk, by linarith⟩
  · rintro ⟨hk, hx⟩
    apply (sq_le_sq₀ hr hk).mp
    rw [hh]
    linarith

theorem radical_strict (k tau H Q : ℝ) (hH : 0 ≤ H) (hQ : 0 ≤ Q) :
    2 * tau ^ 2 * Real.sqrt (H * Q) < k ↔
      0 < k ∧ 0 < k ^ 2 - 4 * tau ^ 4 * H * Q := by
  have hr : 0 ≤ 2 * tau ^ 2 * Real.sqrt (H * Q) := by positivity
  have hs := Real.sq_sqrt (mul_nonneg hH hQ)
  have hh : (2 * tau ^ 2 * Real.sqrt (H * Q)) ^ 2 = 4 * tau ^ 4 * H * Q := by
    calc _ = 4 * tau ^ 4 * (Real.sqrt (H * Q)) ^ 2 := by ring
      _ = _ := by rw [hs]; ring
  constructor
  · intro h
    have hk := lt_of_le_of_lt hr h
    have hx := (sq_lt_sq₀ hr hk.le).mpr h
    rw [hh] at hx
    exact ⟨hk, by linarith⟩
  · rintro ⟨hk, hx⟩
    apply (sq_lt_sq₀ hr hk.le).mp
    rw [hh]
    linarith

theorem upper_gap (F eps z H Q tau d : ℝ)
    (h : F * d ^ 2 = F * eps + z ^ 2 + H + Q + 2 * Real.sqrt (H * Q)) :
    F * (z ^ 2 - tau ^ 2 * d ^ 2) = K F eps z H Q tau - 2 * tau ^ 2 * Real.sqrt (H * Q) := by
  calc _ = F * z ^ 2 - tau ^ 2 * (F * d ^ 2) := by ring
    _ = _ := by rw [h]; unfold K; ring

theorem lower_gap (F eps z H Q tau d : ℝ)
    (h : F * d ^ 2 = F * eps + z ^ 2 + H + Q - 2 * Real.sqrt (H * Q)) :
    F * (tau ^ 2 * d ^ 2 - z ^ 2) = -K F eps z H Q tau - 2 * tau ^ 2 * Real.sqrt (H * Q) := by
  calc _ = tau ^ 2 * (F * d ^ 2) - F * z ^ 2 := by ring
    _ = _ := by rw [h]; unfold K; ring

theorem upper_weak (F eps z H Q tau d : ℝ)
    (hF : 0 < F) (hd : 0 < d) (ht : 0 < tau) (hH : 0 ≤ H) (hQ : 0 ≤ Q)
    (hscale : F * d ^ 2 = F * eps + z ^ 2 + H + Q + 2 * Real.sqrt (H * Q)) :
    tau ≤ z / d ↔ 0 ≤ z ∧ 0 ≤ K F eps z H Q tau ∧ 0 ≤ J F eps z H Q tau := by
  rw [positive_ratio z d tau hd ht]
  have hg := upper_gap F eps z H Q tau d hscale
  have heq : tau ^ 2 * d ^ 2 ≤ z ^ 2 ↔ 2 * tau ^ 2 * Real.sqrt (H * Q) ≤ K F eps z H Q tau := by
    constructor
    · intro h
      have hx := mul_nonneg hF.le (sub_nonneg.mpr h)
      rw [hg] at hx; linarith
    · intro h
      have hx : 0 ≤ F * (z ^ 2 - tau ^ 2 * d ^ 2) := by rw [hg]; linarith
      exact sub_nonneg.mp (nonneg_of_mul_nonneg_right hx hF)
  rw [heq, radical_weak _ tau H Q hH hQ]
  rfl

theorem upper_strict (F eps z H Q tau d : ℝ)
    (hF : 0 < F) (hd : 0 < d) (ht : 0 < tau) (hH : 0 ≤ H) (hQ : 0 ≤ Q)
    (hscale : F * d ^ 2 = F * eps + z ^ 2 + H + Q + 2 * Real.sqrt (H * Q)) :
    tau < z / d ↔ 0 < z ∧ 0 < K F eps z H Q tau ∧ 0 < J F eps z H Q tau := by
  rw [positive_ratio_strict z d tau hd ht]
  have hg := upper_gap F eps z H Q tau d hscale
  have heq : tau ^ 2 * d ^ 2 < z ^ 2 ↔ 2 * tau ^ 2 * Real.sqrt (H * Q) < K F eps z H Q tau := by
    constructor
    · intro h
      have hx := mul_pos hF (sub_pos.mpr h)
      rw [hg] at hx; linarith
    · intro h
      have hx : 0 < F * (z ^ 2 - tau ^ 2 * d ^ 2) := by rw [hg]; linarith
      exact sub_pos.mp (pos_of_mul_pos_right hx hF.le)
  rw [heq, radical_strict _ tau H Q hH hQ]
  rfl

theorem lower_weak (F eps z H Q tau d : ℝ)
    (hF : 0 < F) (hd : 0 < d) (ht : tau < 0) (hz : z < 0) (hH : 0 ≤ H) (hQ : 0 ≤ Q)
    (hscale : F * d ^ 2 = F * eps + z ^ 2 + H + Q - 2 * Real.sqrt (H * Q)) :
    tau ≤ z / d ↔ K F eps z H Q tau ≤ 0 ∧ 0 ≤ J F eps z H Q tau := by
  rw [negative_ratio z d tau hd ht hz]
  have hg := lower_gap F eps z H Q tau d hscale
  have heq : z ^ 2 ≤ tau ^ 2 * d ^ 2 ↔ 2 * tau ^ 2 * Real.sqrt (H * Q) ≤ -K F eps z H Q tau := by
    constructor
    · intro h
      have hx := mul_nonneg hF.le (sub_nonneg.mpr h)
      rw [hg] at hx; linarith
    · intro h
      have hx : 0 ≤ F * (tau ^ 2 * d ^ 2 - z ^ 2) := by rw [hg]; linarith
      exact sub_nonneg.mp (nonneg_of_mul_nonneg_right hx hF)
  rw [heq, radical_weak _ tau H Q hH hQ]
  simp only [neg_nonneg, neg_sq, J]

theorem lower_strict (F eps z H Q tau d : ℝ)
    (hF : 0 < F) (hd : 0 < d) (ht : tau < 0) (hz : z < 0) (hH : 0 ≤ H) (hQ : 0 ≤ Q)
    (hscale : F * d ^ 2 = F * eps + z ^ 2 + H + Q - 2 * Real.sqrt (H * Q)) :
    tau < z / d ↔ K F eps z H Q tau < 0 ∧ 0 < J F eps z H Q tau := by
  rw [negative_ratio_strict z d tau hd ht hz]
  have hg := lower_gap F eps z H Q tau d hscale
  have heq : z ^ 2 < tau ^ 2 * d ^ 2 ↔ 2 * tau ^ 2 * Real.sqrt (H * Q) < -K F eps z H Q tau := by
    constructor
    · intro h
      have hx := mul_pos hF (sub_pos.mpr h)
      rw [hg] at hx; linarith
    · intro h
      have hx : 0 < F * (tau ^ 2 * d ^ 2 - z ^ 2) := by rw [hg]; linarith
      exact sub_pos.mp (pos_of_mul_pos_right hx hF.le)
  rw [heq, radical_strict _ tau H Q hH hQ]
  simp only [neg_pos, neg_sq, J]

end
end NormalizedQuarticCore

namespace NormalizedQuarticScale
noncomputable section

def radial (H Q z : ℝ) : ℝ :=
  if 0 ≤ z then Real.sqrt H + Real.sqrt Q else max 0 (Real.sqrt H - Real.sqrt Q)
def scale (F eps z H Q : ℝ) : ℝ :=
  Real.sqrt (eps + (z ^ 2 + (radial H Q z) ^ 2) / F)

theorem scale_pos (F eps z H Q : ℝ) (hF : 0 < F) (he : 0 < eps) :
    0 < scale F eps z H Q := by
  apply Real.sqrt_pos.mpr
  have h : 0 ≤ (z ^ 2 + (radial H Q z) ^ 2) / F := div_nonneg (by positivity) hF.le
  linarith

theorem scale_sq (F eps z H Q : ℝ) (hF : 0 < F) (he : 0 < eps) :
    F * (scale F eps z H Q) ^ 2 = F * eps + z ^ 2 + (radial H Q z) ^ 2 := by
  unfold scale
  rw [Real.sq_sqrt (by positivity)]
  field_simp
  ring

theorem upper (F eps z H Q : ℝ) (hF : 0 < F) (he : 0 < eps)
    (hH : 0 ≤ H) (hQ : 0 ≤ Q) (hz : 0 ≤ z) :
    F * (scale F eps z H Q) ^ 2 = F * eps + z ^ 2 + H + Q + 2 * Real.sqrt (H * Q) := by
  rw [scale_sq F eps z H Q hF he, radial, if_pos hz, Real.sqrt_mul hH]
  have h1 := Real.sq_sqrt hH
  have h2 := Real.sq_sqrt hQ
  nlinarith

theorem lower_zero (F eps z H Q : ℝ) (hF : 0 < F) (he : 0 < eps)
    (hz : z < 0) (hHQ : H ≤ Q) :
    F * (scale F eps z H Q) ^ 2 = F * eps + z ^ 2 := by
  rw [scale_sq F eps z H Q hF he, radial, if_neg (not_le.mpr hz)]
  rw [max_eq_left (sub_nonpos.mpr (Real.sqrt_le_sqrt hHQ))]
  ring

theorem lower_mix (F eps z H Q : ℝ) (hF : 0 < F) (he : 0 < eps)
    (hH : 0 ≤ H) (hQ : 0 ≤ Q) (hz : z < 0) (hQH : Q < H) :
    F * (scale F eps z H Q) ^ 2 = F * eps + z ^ 2 + H + Q - 2 * Real.sqrt (H * Q) := by
  rw [scale_sq F eps z H Q hF he, radial, if_neg (not_le.mpr hz)]
  rw [max_eq_right (sub_nonneg.mpr (Real.sqrt_le_sqrt hQH.le)), Real.sqrt_mul hH]
  have h1 := Real.sq_sqrt hH
  have h2 := Real.sq_sqrt hQ
  nlinarith

theorem chart_scale (D eps A beta q t : ℝ) (hD : 0 < D) (hA : 0 < A)
    (hb : 0 ≤ beta) (hq : 0 ≤ q) :
    scale (D * A ^ 2) eps (A * t) ((A * beta) ^ 2) ((A * q) ^ 2) =
      Real.sqrt (eps + (t ^ 2 + (NormalizedReadSlice.minimizingNorm beta q t) ^ 2) / D) := by
  have hrootb : Real.sqrt ((A * beta) ^ 2) = A * beta := Real.sqrt_sq (mul_nonneg hA.le hb)
  have hrootq : Real.sqrt ((A * q) ^ 2) = A * q := Real.sqrt_sq (mul_nonneg hA.le hq)
  have hs : radial ((A * beta) ^ 2) ((A * q) ^ 2) (A * t) =
      A * NormalizedReadSlice.minimizingNorm beta q t := by
    unfold radial NormalizedReadSlice.minimizingNorm
    rw [hrootb, hrootq]
    by_cases ht : 0 ≤ t
    · rw [if_pos ht, if_pos (mul_nonneg hA.le ht)]
      unfold NormalizedReadSlice.upper; ring
    · have hzt : A * t < 0 := mul_neg_of_pos_of_neg hA (lt_of_not_ge ht)
      rw [if_neg ht, if_neg (not_le.mpr hzt)]
      unfold NormalizedReadSlice.lower
      by_cases hqb : 0 ≤ beta - q
      · rw [max_eq_right hqb, max_eq_right (by nlinarith : 0 ≤ A * beta - A * q)]; ring
      · rw [max_eq_left (le_of_not_ge hqb), max_eq_left (by nlinarith : A * beta - A * q ≤ 0)]; ring
  unfold scale
  rw [hs]
  congr 2
  field_simp

end
end NormalizedQuarticScale

namespace NormalizedQuarticRule
open NormalizedQuarticCore NormalizedQuarticScale
noncomputable section

def Weak (F eps z H Q tau : ℝ) : Prop :=
  if 0 < tau then 0 ≤ z ∧ 0 ≤ K F eps z H Q tau ∧ 0 ≤ J F eps z H Q tau
  else if tau = 0 then 0 ≤ z
  else if 0 ≤ z then True
  else if H ≤ Q then 0 ≤ V F eps z tau
  else K F eps z H Q tau ≤ 0 ∧ 0 ≤ J F eps z H Q tau

def Strict (F eps z H Q tau : ℝ) : Prop :=
  if 0 < tau then 0 < z ∧ 0 < K F eps z H Q tau ∧ 0 < J F eps z H Q tau
  else if tau = 0 then 0 < z
  else if 0 ≤ z then True
  else if H ≤ Q then 0 < V F eps z tau
  else K F eps z H Q tau < 0 ∧ 0 < J F eps z H Q tau

theorem zero_weak (F eps z tau d : ℝ) (hF : 0 < F) (hd : 0 < d)
    (ht : tau < 0) (hz : z < 0) (hs : F * d ^ 2 = F * eps + z ^ 2) :
    tau ≤ z / d ↔ 0 ≤ V F eps z tau := by
  rw [negative_ratio z d tau hd ht hz]
  have hg : F * (tau ^ 2 * d ^ 2 - z ^ 2) = V F eps z tau := by
    calc _ = tau ^ 2 * (F * d ^ 2) - F * z ^ 2 := by ring
      _ = _ := by rw [hs]; rfl
  constructor
  · intro h; rw [← hg]; exact mul_nonneg hF.le (sub_nonneg.mpr h)
  · intro h; rw [← hg] at h; exact sub_nonneg.mp (nonneg_of_mul_nonneg_right h hF)

theorem zero_strict (F eps z tau d : ℝ) (hF : 0 < F) (hd : 0 < d)
    (ht : tau < 0) (hz : z < 0) (hs : F * d ^ 2 = F * eps + z ^ 2) :
    tau < z / d ↔ 0 < V F eps z tau := by
  rw [negative_ratio_strict z d tau hd ht hz]
  have hg : F * (tau ^ 2 * d ^ 2 - z ^ 2) = V F eps z tau := by
    calc _ = tau ^ 2 * (F * d ^ 2) - F * z ^ 2 := by ring
      _ = _ := by rw [hs]; rfl
  constructor
  · intro h; rw [← hg]; exact mul_pos hF (sub_pos.mpr h)
  · intro h; rw [← hg] at h; exact sub_pos.mp (pos_of_mul_pos_right h hF.le)

/-- **Complete radical-free quartic elimination (weak threshold):**
`τ ≤ z / scale F eps z H Q ↔ Weak F eps z H Q τ`. -/
theorem complete_weak (F eps z H Q tau : ℝ)
    (hF : 0 < F) (he : 0 < eps) (hH : 0 ≤ H) (hQ : 0 ≤ Q) :
    tau ≤ z / scale F eps z H Q ↔ Weak F eps z H Q tau := by
  have hd := scale_pos F eps z H Q hF he
  by_cases ht : 0 < tau
  · rw [Weak, if_pos ht]
    by_cases hz : 0 ≤ z
    · exact upper_weak F eps z H Q tau _ hF hd ht hH hQ
        (upper F eps z H Q hF he hH hQ hz)
    · have hn := div_neg_of_neg_of_pos (lt_of_not_ge hz) hd
      constructor
      · intro h; exfalso; linarith
      · intro h; exact (hz h.1).elim
  · by_cases h0 : tau = 0
    · subst tau
      simp only [Weak, lt_self_iff_false, if_false, if_true, le_div_iff₀ hd, zero_mul]
    · have hn : tau < 0 := lt_of_le_of_ne (le_of_not_gt ht) h0
      by_cases hz : 0 ≤ z
      · rw [Weak, if_neg ht, if_neg h0, if_pos hz]
        exact iff_true_intro (le_trans hn.le (div_nonneg hz hd.le))
      · have hzn : z < 0 := lt_of_not_ge hz
        by_cases hHQ : H ≤ Q
        · rw [Weak, if_neg ht, if_neg h0, if_neg hz, if_pos hHQ]
          exact zero_weak F eps z tau _ hF hd hn hzn
            (lower_zero F eps z H Q hF he hzn hHQ)
        · rw [Weak, if_neg ht, if_neg h0, if_neg hz, if_neg hHQ]
          exact lower_weak F eps z H Q tau _ hF hd hn hzn hH hQ
            (lower_mix F eps z H Q hF he hH hQ hzn (lt_of_not_ge hHQ))

/-- **Complete radical-free quartic elimination (strict threshold):**
`τ < z / scale F eps z H Q ↔ Strict F eps z H Q τ`. -/
theorem complete_strict (F eps z H Q tau : ℝ)
    (hF : 0 < F) (he : 0 < eps) (hH : 0 ≤ H) (hQ : 0 ≤ Q) :
    tau < z / scale F eps z H Q ↔ Strict F eps z H Q tau := by
  have hd := scale_pos F eps z H Q hF he
  by_cases ht : 0 < tau
  · rw [Strict, if_pos ht]
    by_cases hz : 0 ≤ z
    · exact upper_strict F eps z H Q tau _ hF hd ht hH hQ
        (upper F eps z H Q hF he hH hQ hz)
    · have hn := div_neg_of_neg_of_pos (lt_of_not_ge hz) hd
      constructor
      · intro h; exfalso; linarith
      · intro h; exact (hz h.1.le).elim
  · by_cases h0 : tau = 0
    · subst tau
      simp only [Strict, lt_self_iff_false, if_false, if_true, lt_div_iff₀ hd, zero_mul]
    · have hn : tau < 0 := lt_of_le_of_ne (le_of_not_gt ht) h0
      by_cases hz : 0 ≤ z
      · rw [Strict, if_neg ht, if_neg h0, if_pos hz]
        exact iff_true_intro (lt_of_lt_of_le hn (div_nonneg hz hd.le))
      · have hzn : z < 0 := lt_of_not_ge hz
        by_cases hHQ : H ≤ Q
        · rw [Strict, if_neg ht, if_neg h0, if_neg hz, if_pos hHQ]
          exact zero_strict F eps z tau _ hF hd hn hzn
            (lower_zero F eps z H Q hF he hzn hHQ)
        · rw [Strict, if_neg ht, if_neg h0, if_neg hz, if_neg hHQ]
          exact lower_strict F eps z H Q tau _ hF hd hn hzn hH hQ
            (lower_mix F eps z H Q hF he hH hQ hzn (lt_of_not_ge hHQ))

/-- Exact polynomial test for the 1D slice envelope (weak threshold). -/
theorem source_weak (D eps A b r mu beta t c : ℝ)
    (hD : 0 < D) (he : 0 < eps) (hA : 0 < A) (hb : 0 ≤ beta) :
    c ≤ NormalizedReadSlice.envelope D eps A b r mu beta t ↔
      Weak (D * A ^ 2) eps (A * t) ((A * beta) ^ 2)
        ((A * NormalizedReadSlice.radius r mu t) ^ 2) (c - b) := by
  have hF : 0 < D * A ^ 2 := mul_pos hD (sq_pos_of_pos hA)
  have h := complete_weak (D * A ^ 2) eps (A * t) ((A * beta) ^ 2)
    ((A * NormalizedReadSlice.radius r mu t) ^ 2) (c - b) hF he (sq_nonneg _) (sq_nonneg _)
  rw [chart_scale D eps A beta (NormalizedReadSlice.radius r mu t) t hD hA hb
    (NormalizedReadSlice.radius_nonneg _ _ _)] at h
  unfold NormalizedReadSlice.envelope NormalizedReadSlice.score
  constructor
  · intro hc; apply h.mp; linarith
  · intro hc; have hx := h.mpr hc; linarith

/-- Exact polynomial test for the 1D slice envelope (strict threshold). -/
theorem source_strict (D eps A b r mu beta t c : ℝ)
    (hD : 0 < D) (he : 0 < eps) (hA : 0 < A) (hb : 0 ≤ beta) :
    c < NormalizedReadSlice.envelope D eps A b r mu beta t ↔
      Strict (D * A ^ 2) eps (A * t) ((A * beta) ^ 2)
        ((A * NormalizedReadSlice.radius r mu t) ^ 2) (c - b) := by
  have hF : 0 < D * A ^ 2 := mul_pos hD (sq_pos_of_pos hA)
  have h := complete_strict (D * A ^ 2) eps (A * t) ((A * beta) ^ 2)
    ((A * NormalizedReadSlice.radius r mu t) ^ 2) (c - b) hF he (sq_nonneg _) (sq_nonneg _)
  rw [chart_scale D eps A beta (NormalizedReadSlice.radius r mu t) t hD hA hb
    (NormalizedReadSlice.radius_nonneg _ _ _)] at h
  unfold NormalizedReadSlice.envelope NormalizedReadSlice.score
  constructor
  · intro hc; apply h.mp; linarith
  · intro hc; have hx := h.mpr hc; linarith

theorem radius_polynomial (A r mu t : ℝ) (ht : (t - mu) ^ 2 ≤ r ^ 2) :
    (A * NormalizedReadSlice.radius r mu t) ^ 2 = A ^ 2 * r ^ 2 - (A * t - A * mu) ^ 2 := by
  rw [mul_pow, NormalizedReadSlice.radius_sq r mu t ht]
  ring

theorem K_polynomial (D eps B P R r tau z : ℝ) :
    K (D * B) eps z (B * R - P ^ 2) (B * r ^ 2 - (z - P) ^ 2) tau =
      D * B * z ^ 2 - tau ^ 2 * (D * B * eps + B * (R + r ^ 2) - 2 * P ^ 2 + 2 * P * z) := by
  unfold K; ring

end
end NormalizedQuarticRule

/-! ## Section 2: Pre-Norm Readout Convexity Dichotomy, Routing Obstructions & Biased Ball Dominance -/

section CoreReadoutAndNormalization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
variable {K : Type*}

/-- Folded linear readout logit `ℓ_k(ν) = ⟨a_k, ν⟩ + c_k`. -/
noncomputable def logit (a : K → E) (c : K → ℝ) (k : K) (ν : E) : ℝ :=
  inner ℝ (a k) ν + c k

/-- Pairwise readout margin `M_{s,j}(ν) = ℓ_s(ν) - ℓ_j(ν)`. -/
noncomputable def margin (a : K → E) (c : K → ℝ) (s j : K) (ν : E) : ℝ :=
  logit a c s ν - logit a c j ν

/-- Final RMSNorm denominator `σ(x) = √(ε + ‖x‖² / D)`. -/
noncomputable def normScale (D eps : ℝ) (x : E) : ℝ :=
  Real.sqrt (eps + ‖x‖ ^ 2 / D)

/-- Normalized vector `ν(x) = x / σ(x)` entering the folded linear readout. -/
noncomputable def normVec (D eps : ℝ) (x : E) : E :=
  (normScale D eps x)⁻¹ • x

/-- Minimum normalization scale on the ball `B(x₀, r)`: `σ_min = √(ε + max(‖x₀‖ - r, 0)² / D)`. -/
noncomputable def sigmaMin (D eps r₀ r : ℝ) : ℝ :=
  Real.sqrt (eps + (max (r₀ - r) 0) ^ 2 / D)

omit [InnerProductSpace ℝ E] in
theorem normScale_pos {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x : E) :
    0 < normScale D eps x :=
  Real.sqrt_pos.mpr (by positivity)

omit [InnerProductSpace ℝ E] in
theorem normScale_sq {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps) (x : E) :
    (normScale D eps x) ^ 2 = eps + ‖x‖ ^ 2 / D :=
  Real.sq_sqrt (by positivity)

theorem sigmaMin_pos {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (r₀ r : ℝ) :
    0 < sigmaMin D eps r₀ r :=
  Real.sqrt_pos.mpr (by positivity)

omit [InnerProductSpace ℝ E] in
theorem normScale_eq_regionLift_scale (D eps : ℝ) (x : E) :
    normScale D eps x = NormalizedRegionLift.scale D eps x :=
  rfl

/-- Compatibility bridge: `NormalizedReadBall.read` equals the linear readout on `normVec`. -/
theorem read_eq_logit_normVec (D eps A b : ℝ) (e x : E) :
    NormalizedReadBall.read D eps A b e x =
      b + inner ℝ (A • e) (normVec D eps x) := by
  unfold NormalizedReadBall.read normVec normScale
  rw [real_inner_smul_left, real_inner_smul_right, div_eq_mul_inv]; ring

/-- Every normalized vector lands strictly inside the open image ball `‖ν‖² < D`. -/
theorem normVec_norm_sq_lt_D {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x : E) :
    ‖normVec D eps x‖ ^ 2 < D := by
  have hs := normScale_pos hD heps x
  unfold normVec
  rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (inv_nonneg.mpr hs.le), mul_pow, inv_pow,
    normScale_sq hD heps.le x, inv_mul_eq_div, div_lt_iff₀ (by positivity)]
  field_simp [hD.ne']; nlinarith

/-- Prompt-reachable shell bound: if `‖x‖ ≤ R`, then `‖ν(x)‖² ≤ D R² / (ε D + R²)`. -/
theorem normVec_norm_sq_le_shell {D eps R : ℝ} (hD : 0 < D) (heps : 0 < eps)
    {x : E} (hR : ‖x‖ ≤ R) :
    ‖normVec D eps x‖ ^ 2 ≤ D * R ^ 2 / (eps * D + R ^ 2) := by
  have hs := normScale_pos hD heps x
  have hsq : ‖x‖ ^ 2 ≤ R ^ 2 := pow_le_pow_left₀ (norm_nonneg x) hR 2
  unfold normVec
  rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (inv_nonneg.mpr hs.le), mul_pow, inv_pow,
    normScale_sq hD heps.le x, inv_mul_eq_div, div_le_div_iff₀ (by positivity) (by positivity)]
  have hmul : (eps + ‖x‖ ^ 2 / D) * (D * R ^ 2) = eps * D * R ^ 2 + ‖x‖ ^ 2 * R ^ 2 := by
    field_simp [hD.ne']
  nlinarith [mul_pos hD heps]

private theorem normScale_smul_eq_iff {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    {s : ℝ} (hs : 0 < s) (y : E) :
    normScale D eps (s • y) = s ↔ s ^ 2 * (1 - ‖y‖ ^ 2 / D) = eps := by
  have heq := normScale_sq hD heps.le (s • y)
  rw [norm_smul, Real.norm_eq_abs, abs_of_pos hs, mul_pow] at heq
  have hpos := normScale_pos hD heps (s • y)
  rw [mul_sub, mul_one, ← mul_div_assoc]
  constructor
  · intro h; rw [h] at heq; linarith
  · intro h
    have he : normScale D eps (s • y) ^ 2 = s ^ 2 := by linarith
    nlinarith [sq_nonneg (normScale D eps (s • y) - s)]

/-- **Exact inverse fiber of RMSNorm:** `ν(x) = y` iff `‖y‖² < D` and `x` is the unique radial
source `√(ε / (1 - ‖y‖² / D)) • y`. -/
theorem normVec_eq_iff_radial_source {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x y : E) :
    normVec D eps x = y ↔ ‖y‖ ^ 2 < D ∧
      x = Real.sqrt (eps / (1 - ‖y‖ ^ 2 / D)) • y := by
  let u := 1 - ‖y‖ ^ 2 / D
  constructor
  · intro h
    have hy : ‖y‖ ^ 2 < D := h ▸ normVec_norm_sq_lt_D hD heps x
    have hu : 0 < u := sub_pos.mpr ((div_lt_one hD).mpr hy)
    let s := normScale D eps x
    have hs : 0 < s := normScale_pos hD heps x
    have hxy : x = s • y := by
      rw [← h, normVec, smul_smul]
      simp [s, (normScale_pos hD heps x).ne']
    have heq : s ^ 2 * u = eps :=
      (normScale_smul_eq_iff hD heps hs y).mp (by rw [← hxy])
    have hroot : Real.sqrt (eps / u) = s := by
      rw [← heq, mul_div_cancel_right₀ _ hu.ne', Real.sqrt_sq hs.le]
    exact ⟨hy, hroot ▸ hxy⟩
  · rintro ⟨hy, hxy⟩
    have hu : 0 < u := sub_pos.mpr ((div_lt_one hD).mpr hy)
    let s := Real.sqrt (eps / u)
    have hs : 0 < s := Real.sqrt_pos.mpr (div_pos heps hu)
    have heq : s ^ 2 * u = eps := by
      rw [show s ^ 2 = eps / u from Real.sq_sqrt (div_pos heps hu).le,
        div_mul_cancel₀ _ hu.ne']
    change x = s • y at hxy
    rw [hxy, normVec, (normScale_smul_eq_iff hD heps hs y).mpr heq,
      smul_smul, inv_mul_cancel₀ hs.ne', one_smul]

/-- **Exact normalized image of a translated quadratic inequality** (possibly indefinite `Q`). -/
theorem normVec_image_affine_quadratic (Q : E → ℝ)
    (hQ : ∀ (a : ℝ) (x : E), Q (a • x) = a ^ 2 * Q x)
    (L : E →ₗ[ℝ] ℝ) (D eps b : ℝ) (hD : 0 < D) (heps : 0 < eps) :
    normVec D eps '' {x | Q x + L x ≤ b} =
      {y | ‖y‖ ^ 2 < D ∧ eps * Q y + Real.sqrt (eps * (1 - ‖y‖ ^ 2 / D)) * L y
        ≤ b * (1 - ‖y‖ ^ 2 / D)} := by
  ext y
  let u := 1 - ‖y‖ ^ 2 / D
  let s := Real.sqrt (eps / u)
  have transfer (hy : ‖y‖ ^ 2 < D) :
      Q (s • y) + L (s • y) ≤ b ↔
        eps * Q y + Real.sqrt (eps * u) * L y ≤ b * u := by
    have hu : 0 < u := sub_pos.mpr ((div_lt_one hD).mpr hy)
    have hs : s ^ 2 * u = eps := by
      rw [show s ^ 2 = eps / u from Real.sq_sqrt (div_pos heps hu).le,
        div_mul_cancel₀ _ hu.ne']
    have hroot : Real.sqrt (eps * u) = s * u := by
      rw [← hs, show s ^ 2 * u * u = (s * u) ^ 2 by ring,
        Real.sqrt_sq (mul_nonneg (Real.sqrt_nonneg _) hu.le)]
    rw [hQ, map_smul, smul_eq_mul, ← mul_le_mul_iff_left₀ hu, hroot, ← hs]
    ring_nf
  constructor
  · rintro ⟨x, hx, hxy⟩
    obtain ⟨hy, rfl⟩ := (normVec_eq_iff_radial_source hD heps x y).mp hxy
    exact ⟨hy, (transfer hy).mp hx⟩
  · rintro ⟨hy, hbound⟩
    exact ⟨s • y, (transfer hy).mpr hbound,
      (normVec_eq_iff_radial_source hD heps _ _).mpr ⟨hy, rfl⟩⟩

/-- Centered quadratic source regions remain quadratic inside the open image ball `‖y‖² < D`. -/
theorem normVec_image_quadratic (Q : E → ℝ)
    (hQ : ∀ (a : ℝ) (x : E), Q (a • x) = a ^ 2 * Q x)
    (D eps b : ℝ) (hD : 0 < D) (heps : 0 < eps) :
    normVec D eps '' {x | Q x ≤ b} =
      {y | ‖y‖ ^ 2 < D ∧ eps * Q y + b * (‖y‖ ^ 2 / D) ≤ b} := by
  simpa only [LinearMap.zero_apply, mul_zero, add_zero, mul_sub, mul_one,
    le_sub_iff_add_le] using
    normVec_image_affine_quadratic Q hQ 0 D eps b hD heps

end CoreReadoutAndNormalization

section LinearReadoutAndRouting

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
variable {K : Type*}

/-- Closed greedy cell `C̄_k`: states where `k` achieves maximal logit (ties allowed). -/
def ClosedGreedyCell (a : K → E) (c : K → ℝ) (k : K) : Set E :=
  {ν : E | ∀ j : K, logit a c j ν ≤ logit a c k ν}

/-- Strict greedy cell `G_k`: states where `k` strictly beats every rival `j ≠ k`. -/
def StrictGreedyCell (a : K → E) (c : K → ℝ) (k : K) : Set E :=
  {ν : E | ∀ j : K, j ≠ k → logit a c j ν < logit a c k ν}

/-- Lowest-index tie-broken greedy cell `C_k`. -/
def TieBrokenGreedyCell [LinearOrder K] (a : K → E) (c : K → ℝ) (k : K) : Set E :=
  {ν : E | (∀ j : K, logit a c j ν ≤ logit a c k ν) ∧
    (∀ j : K, j < k → logit a c j ν < logit a c k ν)}

/-- Open normalized image ball `{ν : E | ‖ν‖² < D}`. -/
def normImageBall (D : ℝ) : Set E :=
  {ν : E | ‖ν‖ ^ 2 < D}

private lemma convex_comb_lt {α β u₁ u₂ v₁ v₂ : ℝ} (hα : 0 ≤ α) (hβ : 0 ≤ β) (hαβ : α + β = 1)
    (h1 : u₁ < v₁) (h2 : u₂ < v₂) : α * u₁ + β * u₂ < α * v₁ + β * v₂ := by
  rcases eq_or_lt_of_le hα with rfl | hαpos
  · have hβ1 : β = 1 := by linarith
    subst hβ1; simpa using h2
  · exact add_lt_add_of_lt_of_le (mul_lt_mul_of_pos_left h1 hαpos) (mul_le_mul_of_nonneg_left h2.le hβ)

theorem logit_convex_comb (a : K → E) (c : K → ℝ) (k : K) {x y : E} {α β : ℝ}
    (hαβ : α + β = 1) :
    logit a c k (α • x + β • y) = α * logit a c k x + β * logit a c k y := by
  unfold logit
  rw [inner_add_right, real_inner_smul_right, real_inner_smul_right]
  have hc : c k = (α + β) * c k := by rw [hαβ, one_mul]
  linarith

theorem margin_sub_eq_inner (a : K → E) (c : K → ℝ) (s j : K) (x y : E) :
    margin a c s j x - margin a c s j y = inner ℝ (a s - a j) (x - y) := by
  unfold margin logit; rw [inner_sub_left, inner_sub_right, inner_sub_right]; ring

theorem closedGreedyCell_convex (a : K → E) (c : K → ℝ) (k : K) :
    Convex ℝ (ClosedGreedyCell a c k) := fun _ hx _ hy _ _ hα hβ hαβ j => by
  rw [logit_convex_comb a c j hαβ, logit_convex_comb a c k hαβ]
  exact add_le_add (mul_le_mul_of_nonneg_left (hx j) hα) (mul_le_mul_of_nonneg_left (hy j) hβ)

theorem strictGreedyCell_convex (a : K → E) (c : K → ℝ) (k : K) :
    Convex ℝ (StrictGreedyCell a c k) := fun _ hx _ hy _ _ hα hβ hαβ j hjk => by
  rw [logit_convex_comb a c j hαβ, logit_convex_comb a c k hαβ]
  exact convex_comb_lt hα hβ hαβ (hx j hjk) (hy j hjk)

theorem tieBrokenGreedyCell_convex [LinearOrder K] (a : K → E) (c : K → ℝ) (k : K) :
    Convex ℝ (TieBrokenGreedyCell a c k) := fun _ hx _ hy _ _ hα hβ hαβ =>
  ⟨closedGreedyCell_convex a c k hx.1 hy.1 hα hβ hαβ, fun j hjk => by
    rw [logit_convex_comb a c j hαβ, logit_convex_comb a c k hαβ]
    exact convex_comb_lt hα hβ hαβ (hx.2 j hjk) (hy.2 j hjk)⟩

theorem closedGreedyCell_isClosed (a : K → E) (c : K → ℝ) (k : K) :
    IsClosed (ClosedGreedyCell a c k) := by
  have hset : ClosedGreedyCell a c k = ⋂ j : K, {ν : E | logit a c j ν ≤ logit a c k ν} := by
    ext ν; simp [ClosedGreedyCell]
  rw [hset]
  exact isClosed_iInter fun j => isClosed_le
    ((continuous_const.inner continuous_id).add continuous_const)
    ((continuous_const.inner continuous_id).add continuous_const)

theorem tieBrokenGreedyCell_disjoint [LinearOrder K] (a : K → E) (c : K → ℝ) {k₁ k₂ : K}
    (hne : k₁ ≠ k₂) :
    Disjoint (TieBrokenGreedyCell a c k₁) (TieBrokenGreedyCell a c k₂) :=
  Set.disjoint_left.mpr fun _ h1 h2 =>
    (lt_or_gt_of_ne hne).elim (fun hlt => not_lt_of_ge (h1.1 k₂) (h2.2 k₁ hlt))
      (fun hgt => not_lt_of_ge (h2.1 k₁) (h1.2 k₂ hgt))

theorem exists_tieBrokenGreedyCell [LinearOrder K] [Fintype K] [Nonempty K]
    (a : K → E) (c : K → ℝ) (ν : E) :
    ∃ k : K, ν ∈ TieBrokenGreedyCell a c k := by
  classical
  obtain ⟨m, _, hm⟩ := Finset.exists_max_image Finset.univ (fun j => logit a c j ν) Finset.univ_nonempty
  let M : Finset K := Finset.univ.filter (fun j => logit a c j ν = logit a c m ν)
  have hMne : M.Nonempty := ⟨m, Finset.mem_filter.mpr ⟨Finset.mem_univ m, rfl⟩⟩
  let k := M.min' hMne
  have hkeq : logit a c k ν = logit a c m ν := (Finset.mem_filter.mp (Finset.min'_mem M hMne)).2
  refine ⟨k, fun j => hkeq ▸ hm j (Finset.mem_univ j), fun j hjk =>
    lt_of_le_of_ne (hkeq ▸ hm j (Finset.mem_univ j)) fun hjeq =>
      not_lt_of_ge (Finset.min'_le M j (Finset.mem_filter.mpr ⟨Finset.mem_univ j, hjeq.trans hkeq⟩)) hjk⟩

theorem normImageBall_convex (D : ℝ) : Convex ℝ (normImageBall (E := E) D) := fun x hx y hy α β hα hβ hαβ => by
  change ‖α • x + β • y‖ ^ 2 < D
  have htri : ‖α • x + β • y‖ ≤ α * ‖x‖ + β * ‖y‖ := by
    simpa [norm_smul, Real.norm_eq_abs, abs_of_nonneg hα, abs_of_nonneg hβ] using norm_add_le (α • x) (β • y)
  have hsq : ‖α • x + β • y‖ ^ 2 ≤ (α * ‖x‖ + β * ‖y‖) ^ 2 := pow_le_pow_left₀ (norm_nonneg _) htri 2
  have hquad : (α * ‖x‖ + β * ‖y‖) ^ 2 ≤ α * ‖x‖ ^ 2 + β * ‖y‖ ^ 2 := by
    have h1 : α * ‖x‖ ^ 2 + β * ‖y‖ ^ 2 - (α * ‖x‖ + β * ‖y‖) ^ 2 = α * β * (‖x‖ - ‖y‖) ^ 2 := by
      have := congrArg (· * (α * ‖x‖ ^ 2 + β * ‖y‖ ^ 2)) hαβ; nlinarith
    nlinarith [mul_nonneg hα hβ, sq_nonneg (‖x‖ - ‖y‖)]
  have hstrict : α * ‖x‖ ^ 2 + β * ‖y‖ ^ 2 < D := by
    have := convex_comb_lt hα hβ hαβ hx hy
    rwa [← add_mul, hαβ, one_mul] at this
  linarith

/-- **Triple routing obstruction:** if a linear readout `(a', c')` serves `s` at `x` and strictly
serves a distinct token `j ≠ s` at an interior convex combination `(1 - t) • x + t • z`, then
`(a', c')` cannot serve `s` at `z`. -/
theorem routing_triple_obstruction (a' : K → E) (c' : K → ℝ) {s j : K} (hjs : j ≠ s)
    {x z : E} {t : ℝ} (ht0 : 0 ≤ t) (ht1 : t ≤ 1)
    (hx : x ∈ ClosedGreedyCell a' c' s)
    (hp : (1 - t) • x + t • z ∈ StrictGreedyCell a' c' j) :
    z ∉ ClosedGreedyCell a' c' s := fun hz =>
  not_lt_of_ge (closedGreedyCell_convex a' c' s hx hz (sub_nonneg.mpr ht1) ht0 (by ring) j) (hp s hjs.symm)

/-- **Topological adjacency routing obstruction:** if `ClosedGreedyCell a c s` and
`ClosedGreedyCell a c h` are disjoint, no linear readout edit `(a', c')` preserving every
lowest-index decision outside `TieBrokenGreedyCell a c h` can route a point `z ∈ C_h` into `s`
when `C_s` is nonempty. -/
theorem routing_adjacency_obstruction [LinearOrder K] [Fintype K] [Nonempty K]
    (a a' : K → E) (c c' : K → ℝ) {s h : K} {x z : E}
    (hdisj : Disjoint (ClosedGreedyCell a c s) (ClosedGreedyCell a c h))
    (hx : x ∈ TieBrokenGreedyCell a c s)
    (hz : z ∈ TieBrokenGreedyCell a c h)
    (hpres : ∀ ν : E, ∀ k : K, k ≠ h →
      ν ∈ TieBrokenGreedyCell a c k → ν ∈ TieBrokenGreedyCell a' c' k) :
    z ∉ TieBrokenGreedyCell a' c' s := by
  intro hz'
  have hsh : s ≠ h := fun heq => Set.disjoint_left.mp hdisj hx.1 (heq ▸ hx.1)
  have hx' : x ∈ TieBrokenGreedyCell a' c' s := hpres x s hsh hx
  let γ : ℝ → E := fun t => (1 - t) • x + t • z
  have hγ_cont : Continuous γ :=
    ((continuous_const.sub continuous_id).smul continuous_const).add (continuous_id.smul continuous_const)
  let U : Set ℝ := γ ⁻¹' ClosedGreedyCell a c s
  let V : Set ℝ := γ ⁻¹' ClosedGreedyCell a c h
  have hsub : Set.Icc (0 : ℝ) 1 ⊆ U ∪ V := fun t ht => by
    have hseg : γ t ∈ TieBrokenGreedyCell a' c' s :=
      tieBrokenGreedyCell_convex a' c' s hx' hz' (sub_nonneg.mpr ht.2) ht.1 (by ring)
    obtain ⟨k, hk⟩ := exists_tieBrokenGreedyCell a c (γ t)
    by_cases hkh : k = h
    · subst hkh; exact Or.inr hk.1
    · have hks : k = s := by_contra fun hne =>
        Set.disjoint_left.mp (tieBrokenGreedyCell_disjoint a' c' hne) (hpres (γ t) k hkh hk) hseg
      subst hks; exact Or.inl hk.1
  have hdisj_UV : Set.Icc (0 : ℝ) 1 ∩ (U ∩ V) = ∅ := by
    ext t; simp only [Set.mem_inter_iff, Set.mem_empty_iff_false, iff_false, not_and]
    exact fun _ htU htV => Set.disjoint_left.mp hdisj htU htV
  have h0U : (0 : ℝ) ∈ U := by
    show (1 - (0 : ℝ)) • x + (0 : ℝ) • z ∈ ClosedGreedyCell a c s
    rw [sub_zero, one_smul, zero_smul, add_zero]; exact hx.1
  have h1V : (1 : ℝ) ∈ V := by
    show (1 - (1 : ℝ)) • x + (1 : ℝ) • z ∈ ClosedGreedyCell a c h
    rw [sub_self, zero_smul, one_smul, zero_add]; exact hz.1
  rcases isPreconnected_iff_subset_of_disjoint_closed.mp (isPreconnected_Icc (a := (0 : ℝ)) (b := 1))
      U V ((closedGreedyCell_isClosed a c s).preimage hγ_cont)
      ((closedGreedyCell_isClosed a c h).preimage hγ_cont) hsub hdisj_UV with hIccU | hIccV
  · exact Set.disjoint_left.mp hdisj (hIccU ⟨zero_le_one, le_rfl⟩) h1V
  · exact Set.disjoint_left.mp hdisj h0U (hIccV ⟨le_rfl, zero_le_one⟩)

/-- **Destination-set routing soundness:** an edit `(a', c')` leaving every row outside hazard
set `H` unchanged, strictly eliminating every `h ∈ H` at `ν`, and leaving every `k ∉ H ∪ S`
strictly beaten by some `s ∈ S` under `(a, c)` routes every edited greedy winner at `ν` into `S`. -/
theorem routing_destination_sound (a a' : K → E) (c c' : K → ℝ) (H S : Set K) (ν : E)
    (hkeep : ∀ k ∉ H, a' k = a k ∧ c' k = c k)
    (helim : ∀ h ∈ H, ∃ k ∉ H, logit a' c' h ν < logit a' c' k ν)
    (hexcl : ∀ k, k ∉ H → k ∉ S → ∃ s ∈ S, s ∉ H ∧ logit a c k ν < logit a c s ν)
    {w : K} (hw : ν ∈ ClosedGreedyCell a' c' w) :
    w ∈ S := by
  have hw_not_H : w ∉ H := fun hwH => let ⟨k, _, hlt⟩ := helim w hwH; not_lt_of_ge (hw k) hlt
  by_contra hw_not_S
  obtain ⟨s, _, hs_not_H, hlt⟩ := hexcl w hw_not_H hw_not_S
  have heq : ∀ k ∉ H, logit a' c' k ν = logit a c k ν := fun k hk => by
    unfold logit; rw [(hkeep k hk).1, (hkeep k hk).2]
  linarith [hw s, heq w hw_not_H, heq s hs_not_H]

end LinearReadoutAndRouting

section PreNormConvexityDichotomy

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- `x ↦ σ(x) = √(ε + ‖x‖² / D)` is convex on every real inner-product space `E`. -/
theorem normScale_convex {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps) :
    ConvexOn ℝ Set.univ (normScale (E := E) D eps) := by
  refine ⟨convex_univ, fun x _ y _ α β hα hβ hαβ => ?_⟩
  change normScale D eps (α • x + β • y) ≤ α * normScale D eps x + β * normScale D eps y
  set sx := normScale D eps x
  set sy := normScale D eps y
  have hsx0 : 0 ≤ sx := Real.sqrt_nonneg _
  have hsy0 : 0 ≤ sy := Real.sqrt_nonneg _
  have hsx2 : sx ^ 2 = eps + ‖x‖ ^ 2 / D := normScale_sq hD heps x
  have hsy2 : sy ^ 2 = eps + ‖y‖ ^ 2 / D := normScale_sq hD heps y
  have hcs : eps + ‖x‖ * ‖y‖ / D ≤ sx * sy := by
    have hdiff : (sx * sy) ^ 2 - (eps + ‖x‖ * ‖y‖ / D) ^ 2 = (eps / D) * (‖x‖ - ‖y‖) ^ 2 := by
      rw [mul_pow, hsx2, hsy2]; field_simp [hD.ne']; ring
    nlinarith [div_nonneg heps hD.le, sq_nonneg (‖x‖ - ‖y‖),
      show 0 ≤ eps + ‖x‖ * ‖y‖ / D by positivity, mul_nonneg hsx0 hsy0,
      sq_nonneg (sx * sy - (eps + ‖x‖ * ‖y‖ / D))]
  have htri : ‖α • x + β • y‖ ≤ α * ‖x‖ + β * ‖y‖ := by
    simpa [norm_smul, Real.norm_eq_abs, abs_of_nonneg hα, abs_of_nonneg hβ] using norm_add_le (α • x) (β • y)
  have hdiv : ‖α • x + β • y‖ ^ 2 / D ≤ (α * ‖x‖ + β * ‖y‖) ^ 2 / D :=
    div_le_div_of_nonneg_right (pow_le_pow_left₀ (norm_nonneg _) htri 2) hD.le
  have hexpand : eps + (α * ‖x‖ + β * ‖y‖) ^ 2 / D =
      α ^ 2 * sx ^ 2 + β ^ 2 * sy ^ 2 + 2 * α * β * (eps + ‖x‖ * ‖y‖ / D) := by
    have he1 : eps = (α + β) ^ 2 * eps := by rw [hαβ]; ring
    rw [hsx2, hsy2]
    calc eps + (α * ‖x‖ + β * ‖y‖) ^ 2 / D
        = (α + β) ^ 2 * eps + (α * ‖x‖ + β * ‖y‖) ^ 2 / D := by rw [← he1]
      _ = α ^ 2 * (eps + ‖x‖ ^ 2 / D) + β ^ 2 * (eps + ‖y‖ ^ 2 / D) +
          2 * α * β * (eps + ‖x‖ * ‖y‖ / D) := by field_simp [hD.ne']; ring
  unfold normScale; rw [Real.sqrt_le_iff]
  exact ⟨add_nonneg (mul_nonneg hα hsx0) (mul_nonneg hβ hsy0), by nlinarith [mul_nonneg hα hβ]⟩

/-- For nonpositive bias `b ≤ 0`, the pre-norm strict winner region is convex. -/
theorem prenorm_strict_region_convex_of_nonpos_bias {D eps A b : ℝ} {e : E}
    (hD : 0 < D) (heps : 0 < eps) (hb : b ≤ 0) :
    Convex ℝ {x : E | 0 < NormalizedReadBall.read D eps A b e x} := by
  have hmul : ∀ z : E, 0 < NormalizedReadBall.read D eps A b e z ↔
      (-b) * normScale D eps z < A * inner ℝ e z := fun z => by
    have hsz := normScale_pos hD heps z
    unfold NormalizedReadBall.read normScale at *
    constructor
    · intro h
      have h1 := mul_pos h hsz
      rw [add_mul, div_mul_cancel₀ _ hsz.ne'] at h1; linarith
    · intro h
      have h1 : 0 < (b * Real.sqrt (eps + ‖z‖ ^ 2 / D) + A * inner ℝ e z) /
          Real.sqrt (eps + ‖z‖ ^ 2 / D) := div_pos (by linarith) hsz
      rwa [add_div, mul_div_cancel_right₀ _ hsz.ne'] at h1
  intro x hx y hy α β hα hβ hαβ
  change 0 < NormalizedReadBall.read D eps A b e (α • x + β • y)
  change 0 < NormalizedReadBall.read D eps A b e x at hx
  change 0 < NormalizedReadBall.read D eps A b e y at hy
  rw [hmul] at hx hy ⊢
  have hconv : normScale D eps (α • x + β • y) ≤ α * normScale D eps x + β * normScale D eps y :=
    (normScale_convex hD heps.le).2 (Set.mem_univ x) (Set.mem_univ y) hα hβ hαβ
  have hle : (-b) * normScale D eps (α • x + β • y) ≤
      α * ((-b) * normScale D eps x) + β * ((-b) * normScale D eps y) := by
    nlinarith [mul_le_mul_of_nonneg_left hconv (neg_nonneg.mpr hb)]
  have hlin : A * inner ℝ e (α • x + β • y) = α * (A * inner ℝ e x) + β * (A * inner ℝ e y) := by
    rw [inner_add_right, real_inner_smul_right, real_inner_smul_right]; ring
  rw [hlin]
  rcases eq_or_lt_of_le hα with rfl | hαpos
  · have hβ1 : β = 1 := by linarith
    subst hβ1; linarith
  · linarith [add_lt_add_of_lt_of_le (mul_lt_mul_of_pos_left hx hαpos) (mul_le_mul_of_nonneg_left hy.le hβ)]

/-- When `0 < A` and `A * √D ≤ b`, every pre-norm vector strictly favors the winner. -/
theorem prenorm_strict_region_univ_of_large_bias {D eps A b : ℝ} {e : E}
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A) (he : ‖e‖ = 1) (hb : A * Real.sqrt D ≤ b) :
    ∀ x : E, 0 < NormalizedReadBall.read D eps A b e x := fun x => by
  have hs := normScale_pos hD heps x
  have hcs : |inner ℝ e x| ≤ ‖x‖ := by simpa [he] using abs_real_inner_le_norm e x
  have hnorm_lt : ‖x‖ < Real.sqrt D * normScale D eps x := by
    have hsq : ‖x‖ ^ 2 < (Real.sqrt D * normScale D eps x) ^ 2 := by
      rw [mul_pow, Real.sq_sqrt hD.le, normScale_sq hD heps.le x]; field_simp [hD.ne']; nlinarith
    nlinarith [norm_nonneg x, show 0 ≤ Real.sqrt D * normScale D eps x by positivity,
      sq_nonneg (Real.sqrt D * normScale D eps x - ‖x‖)]
  have hinner : -(Real.sqrt D * normScale D eps x) < inner ℝ e x := by linarith [neg_abs_le (inner ℝ e x)]
  have hmul : -(b * normScale D eps x) < A * inner ℝ e x := by
    nlinarith [mul_lt_mul_of_pos_left hinner hA, mul_le_mul_of_nonneg_right hb hs.le]
  unfold NormalizedReadBall.read normScale at *
  have hdiv : 0 < (b * Real.sqrt (eps + ‖x‖ ^ 2 / D) + A * inner ℝ e x) /
      Real.sqrt (eps + ‖x‖ ^ 2 / D) := div_pos (by linarith) hs
  rwa [add_div, mul_div_cancel_right₀ _ hs.ne'] at hdiv

/-- **Pre-norm non-convexity construction (`0 < b < A √D`):**
in any inner-product space of dimension `≥ 2` (`e ⊥ u` unit vectors), orthogonal energy `±s • u`
dilutes the negative margin at both `x₁ = -t • e + s • u` and `x₂ = -t • e - s • u`, while their
midpoint `-t • e` cancels the orthogonal energy and strictly flips negative. -/
theorem prenorm_midpoint_flips_of_pos_bias {D eps A b : ℝ} {e u : E}
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A) (hb0 : 0 < b) (hb : b < A * Real.sqrt D)
    (he : ‖e‖ = 1) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0) :
    ∃ x₁ x₂ : E,
      0 < NormalizedReadBall.read D eps A b e x₁ ∧
      0 < NormalizedReadBall.read D eps A b e x₂ ∧
      NormalizedReadBall.read D eps A b e ((1 / 2 : ℝ) • x₁ + (1 / 2 : ℝ) • x₂) < 0 := by
  have hgap : 0 < A ^ 2 - b ^ 2 / D := by
    have hsq : b ^ 2 < (A * Real.sqrt D) ^ 2 := by nlinarith
    rw [mul_pow, Real.sq_sqrt hD.le] at hsq
    rwa [sub_pos, div_lt_iff₀ hD]
  let t : ℝ := Real.sqrt (b ^ 2 * eps / (A ^ 2 - b ^ 2 / D) + 1)
  have ht_pos : 0 < t := Real.sqrt_pos.mpr (by positivity)
  have ht_sq : t ^ 2 = b ^ 2 * eps / (A ^ 2 - b ^ 2 / D) + 1 := Real.sq_sqrt (by positivity)
  let s : ℝ := A * t * Real.sqrt D / b + 1
  have hs_pos : 0 < s := by positivity
  let x₁ : E := (-t) • e + s • u
  let x₂ : E := (-t) • e + (-s) • u
  have hmid : (1 / 2 : ℝ) • x₁ + (1 / 2 : ℝ) • x₂ = (-t) • e := by
    dsimp [x₁, x₂]; simp only [smul_add, smul_smul]
    calc ((1 / 2 : ℝ) * -t) • e + ((1 / 2 : ℝ) * s) • u +
          (((1 / 2 : ℝ) * -t) • e + ((1 / 2 : ℝ) * -s) • u)
        = (((1 / 2 : ℝ) * -t) + ((1 / 2 : ℝ) * -t)) • e +
          (((1 / 2 : ℝ) * s) + ((1 / 2 : ℝ) * -s)) • u := by rw [add_smul, add_smul]; abel
      _ = (-t) • e := by
          rw [show (1 / 2 : ℝ) * -t + (1 / 2 : ℝ) * -t = -t by ring,
              show (1 / 2 : ℝ) * s + (1 / 2 : ℝ) * -s = 0 by ring, zero_smul, add_zero]
  have hnorm_orth : ∀ c : ℝ, ‖(-t) • e + c • u‖ ^ 2 = t ^ 2 + c ^ 2 := fun c => by
    rw [norm_add_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
      he, hu, mul_one, mul_one, sq_abs, sq_abs, real_inner_smul_left, real_inner_smul_right, heu]; ring
  have hinner_orth : ∀ c : ℝ, inner ℝ e ((-t) • e + c • u) = -t := fun c => by
    rw [inner_add_right, real_inner_smul_right, real_inner_smul_right,
      real_inner_self_eq_norm_sq, he, heu]; ring
  have hpos_end : ∀ c : ℝ, c ^ 2 = s ^ 2 →
      0 < NormalizedReadBall.read D eps A b e ((-t) • e + c • u) := fun c hc2 => by
    unfold NormalizedReadBall.read; rw [hinner_orth c, hnorm_orth c, hc2]
    have hrad : 0 < eps + (t ^ 2 + s ^ 2) / D := by positivity
    have hden : 0 < Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) := Real.sqrt_pos.mpr hrad
    have hbs_gt : A * t * Real.sqrt D < b * s := by
      have := (div_lt_iff₀ hb0).mp (show A * t * Real.sqrt D / b < s by dsimp [s]; linarith); linarith
    have hsq_lt : (A * t) ^ 2 < (b * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D)) ^ 2 := by
      have h1 : (A * t * Real.sqrt D) ^ 2 < (b * s) ^ 2 := by
        nlinarith [mul_pos (mul_pos hA ht_pos) (Real.sqrt_pos.mpr hD), mul_pos hb0 hs_pos]
      rw [mul_pow, Real.sq_sqrt hD.le] at h1
      have h2 : (A * t) ^ 2 < b ^ 2 * (s ^ 2 / D) := by rw [mul_div_assoc', lt_div_iff₀ hD]; nlinarith
      rw [mul_pow b, Real.sq_sqrt hrad.le]
      nlinarith [show 0 < b ^ 2 * (eps + t ^ 2 / D) by positivity,
        show b ^ 2 * (eps + (t ^ 2 + s ^ 2) / D) = b ^ 2 * (eps + t ^ 2 / D) + b ^ 2 * (s ^ 2 / D) by ring]
    have hlt_b : A * t < b * Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) := by
      nlinarith [mul_pos hA ht_pos, mul_pos hb0 hden]
    have hdiv := (div_lt_iff₀ hden).mpr hlt_b
    rw [show A * -t / Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) =
      -(A * t / Real.sqrt (eps + (t ^ 2 + s ^ 2) / D)) by ring]; linarith
  have hneg_mid : NormalizedReadBall.read D eps A b e ((-t) • e) < 0 := by
    unfold NormalizedReadBall.read
    rw [real_inner_smul_right, real_inner_self_eq_norm_sq, he,
      norm_smul, Real.norm_eq_abs, he, mul_one, sq_abs]
    have hrad : 0 < eps + (-t) ^ 2 / D := by positivity
    have hden : 0 < Real.sqrt (eps + (-t) ^ 2 / D) := Real.sqrt_pos.mpr hrad
    have hsq_gt : (b * Real.sqrt (eps + (-t) ^ 2 / D)) ^ 2 < (A * t) ^ 2 := by
      have h1 : b ^ 2 * eps < (A ^ 2 - b ^ 2 / D) * t ^ 2 := by
        rw [ht_sq, mul_add, mul_div_cancel₀ _ hgap.ne', mul_one]; linarith
      rw [mul_pow, Real.sq_sqrt hrad.le, show (-t) ^ 2 = t ^ 2 by ring]
      nlinarith [show (A ^ 2 - b ^ 2 / D) * t ^ 2 = (A * t) ^ 2 - b ^ 2 * (t ^ 2 / D) by ring]
    have hgt_b : b * Real.sqrt (eps + (-t) ^ 2 / D) < A * t := by
      nlinarith [mul_pos hA ht_pos, mul_pos hb0 hden]
    have hdiv := (lt_div_iff₀ hden).mpr hgt_b
    rw [show A * (-t * 1 ^ 2) / Real.sqrt (eps + (-t) ^ 2 / D) =
      -(A * t / Real.sqrt (eps + (-t) ^ 2 / D)) by ring]; linarith
  exact ⟨x₁, x₂, hpos_end s rfl, hpos_end (-s) (by ring), hmid ▸ hneg_mid⟩

/-- **Exact Pre-Norm Readout Convexity Dichotomy (`↔`):**
in dimension `≥ 2`, `{x : E | 0 < read D eps A b e x}` is convex iff `b ≤ 0 ∨ A * √D ≤ b`. -/
theorem prenorm_strict_region_convex_iff {D eps A b : ℝ} {e u : E}
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 < A)
    (he : ‖e‖ = 1) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0) :
    Convex ℝ {x : E | 0 < NormalizedReadBall.read D eps A b e x} ↔
      (b ≤ 0 ∨ A * Real.sqrt D ≤ b) := by
  refine ⟨fun hconv => by_contra fun hnot => ?_, fun hb => hb.elim
    (prenorm_strict_region_convex_of_nonpos_bias hD heps)
    (fun hb => by
      rw [show {x : E | 0 < NormalizedReadBall.read D eps A b e x} = Set.univ from
        Set.eq_univ_of_forall (prenorm_strict_region_univ_of_large_bias hD heps hA he hb)]
      exact convex_univ)⟩
  push Not at hnot
  obtain ⟨x₁, x₂, h1, h2, hmid⟩ := prenorm_midpoint_flips_of_pos_bias hD heps hA hnot.1 hnot.2 he hu heu
  exact not_lt_of_gt (hconv h1 h2 (by norm_num) (by norm_num) (by norm_num)) hmid

end PreNormConvexityDichotomy

section ShellLipschitzAndDominance

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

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

/-- Calculus-free exact two-point Lipschitz law for RMSNorm:
`‖ν(x) - ν(y)‖ ≤ ‖x - y‖ / min (σ(x)) (σ(y))`. -/
theorem normVec_two_point_lipschitz {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x y : E) :
    ‖normVec D eps x - normVec D eps y‖ ≤ ‖x - y‖ / min (normScale D eps x) (normScale D eps y) := by
  have hmono : ∀ a b : E, ‖a‖ ≤ ‖b‖ → normScale D eps a ≤ normScale D eps b := fun a b hab =>
    Real.sqrt_le_sqrt (add_le_add_right (div_le_div_of_nonneg_right (pow_le_pow_left₀ (norm_nonneg a) hab 2) hD.le) eps)
  rcases le_total ‖y‖ ‖x‖ with hle | hle
  · rw [min_eq_right (hmono y x hle)]; exact normVec_two_point_lipschitz_of_le hD heps hle
  · rw [min_eq_left (hmono x y hle), norm_sub_rev (normVec D eps x), norm_sub_rev x]
    exact normVec_two_point_lipschitz_of_le hD heps hle

/-- Global `1 / √ε`-Lipschitz bound for `normVec` on all of `E`. -/
theorem normVec_global_lipschitz {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x y : E) :
    ‖normVec D eps x - normVec D eps y‖ ≤ ‖x - y‖ / Real.sqrt eps :=
  le_trans (normVec_two_point_lipschitz hD heps x y)
    (div_le_div_of_nonneg_left (norm_nonneg _) (Real.sqrt_pos.mpr heps)
      (le_min (Real.sqrt_le_sqrt (le_add_of_nonneg_right (by positivity)))
        (Real.sqrt_le_sqrt (le_add_of_nonneg_right (by positivity)))))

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

/-- **Isotropic funnel screen inequality:** on `‖x - x₀‖ ≤ r`,
`M_{s,j}(ν(x)) ≥ M_{s,j}(ν(x₀)) - ‖a_s - a_j‖ * r / σ_min(‖x₀‖, r)`. -/
theorem funnel_ball_margin_screen {K : Type*} {D eps r : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (a : K → E) (c : K → ℝ) (s j : K) {x x₀ : E} (hr : ‖x - x₀‖ ≤ r) :
    margin a c s j (normVec D eps x₀) -
      ‖a s - a j‖ * r / sigmaMin D eps ‖x₀‖ r ≤
    margin a c s j (normVec D eps x) := by
  have hsig_pos := sigmaMin_pos hD heps ‖x₀‖ r
  have hdrift : ‖normVec D eps x - normVec D eps x₀‖ ≤ r / sigmaMin D eps ‖x₀‖ r :=
    le_trans (normVec_two_point_lipschitz hD heps x x₀)
      (le_trans (div_le_div_of_nonneg_left (norm_nonneg _) hsig_pos (sigmaMin_le_min_normScale eps hD hr))
        (div_le_div_of_nonneg_right hr hsig_pos.le))
  have hcs : |margin a c s j (normVec D eps x) - margin a c s j (normVec D eps x₀)| ≤
      ‖a s - a j‖ * ‖normVec D eps x - normVec D eps x₀‖ := by
    rw [margin_sub_eq_inner]; exact abs_real_inner_le_norm _ _
  have hbound : ‖a s - a j‖ * ‖normVec D eps x - normVec D eps x₀‖ ≤
      ‖a s - a j‖ * r / sigmaMin D eps ‖x₀‖ r := by
    rw [mul_div_assoc]; exact mul_le_mul_of_nonneg_left hdrift (norm_nonneg _)
  linarith [neg_abs_le (margin a c s j (normVec D eps x) - margin a c s j (normVec D eps x₀))]

omit [InnerProductSpace ℝ E] in
theorem prenorm_stack_drift_le (x : ℕ → E) (F : ℕ → E → E) (L : ℕ) (B : ℝ)
    (hstep : ∀ k, x (k + 1) = x k + F k (x k))
    (hbud : ∑ k ∈ range L, ‖F k (x k)‖ ≤ B) :
    ‖x L - x 0‖ ≤ B := by
  have hsum : ∀ n : ℕ, ‖x n - x 0‖ ≤ ∑ k ∈ range n, ‖F k (x k)‖ := fun n => by
    induction n with
    | zero => simp
    | succ m ih =>
      rw [sum_range_succ, hstep m, show x m + F m (x m) - x 0 = (x m - x 0) + F m (x m) by abel]
      exact le_trans (norm_add_le _ _) (by linarith)
  exact le_trans (hsum L) hbud

theorem prenorm_residual_dominance_margin {K : Type*} {D eps B : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (a : K → E) (c : K → ℝ) (s j : K)
    (x : ℕ → E) (F : ℕ → E → E) (L : ℕ)
    (hstep : ∀ k, x (k + 1) = x k + F k (x k))
    (hbud : ∑ k ∈ range L, ‖F k (x k)‖ ≤ B) :
    margin a c s j (normVec D eps (x 0)) -
      ‖a s - a j‖ * B / sigmaMin D eps ‖x 0‖ B ≤
    margin a c s j (normVec D eps (x L)) :=
  funnel_ball_margin_screen hD heps a c s j (prenorm_stack_drift_le x F L B hstep hbud)

theorem prenorm_residual_dominance_winner_preserved {K : Type*} {D eps B : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (a : K → E) (c : K → ℝ) (s : K)
    (x : ℕ → E) (F : ℕ → E → E) (L : ℕ)
    (hstep : ∀ k, x (k + 1) = x k + F k (x k))
    (hbud : ∑ k ∈ range L, ‖F k (x k)‖ ≤ B)
    (hmargin : ∀ j : K, j ≠ s →
      ‖a s - a j‖ * B / sigmaMin D eps ‖x 0‖ B < margin a c s j (normVec D eps (x 0))) :
    normVec D eps (x L) ∈ StrictGreedyCell a c s := fun j hjs => by
  have hpos : 0 < margin a c s j (normVec D eps (x L)) := by
    linarith [prenorm_residual_dominance_margin hD heps a c s j x F L hstep hbud, hmargin j hjs]
  unfold margin at hpos; linarith

theorem normVec_ray_to_sphere_le {D eps R : ℝ} (hD : 0 < D) (heps : 0 < eps) (hR : 0 < R)
    {v : E} (hv : ‖v‖ = 1) :
    ‖normVec D eps (R • v) - Real.sqrt D • v‖ ≤ D * Real.sqrt D * eps / R ^ 2 := by
  set σ := normScale D eps (R • v)
  have hσ : 0 < σ := normScale_pos hD heps (R • v)
  have hnormRv : ‖R • v‖ = R := by rw [norm_smul, Real.norm_eq_abs, abs_of_pos hR, hv, mul_one]
  have hσ2 : σ ^ 2 = eps + R ^ 2 / D := by simpa [hnormRv] using normScale_sq hD heps.le (R • v)
  have hσ_gt : R / Real.sqrt D < σ := by
    have h1 : (R / Real.sqrt D) ^ 2 < σ ^ 2 := by rw [div_pow, Real.sq_sqrt hD.le, hσ2]; linarith
    nlinarith [div_pos hR (Real.sqrt_pos.mpr hD), hσ]
  have hcoeff_nn : 0 ≤ Real.sqrt D - R / σ := by
    rw [sub_nonneg, div_le_iff₀ hσ]; linarith [(div_lt_iff₀ (Real.sqrt_pos.mpr hD)).mp hσ_gt]
  have hvec : normVec D eps (R • v) - Real.sqrt D • v = -(Real.sqrt D - R / σ) • v := by
    unfold normVec; change σ⁻¹ • (R • v) - Real.sqrt D • v = _; rw [smul_smul, ← sub_smul]; congr 1; ring
  rw [hvec, norm_smul, Real.norm_eq_abs, hv, mul_one, abs_neg, abs_of_nonneg hcoeff_nn]
  have hident : (Real.sqrt D - R / σ) * (Real.sqrt D * σ + R) = D * eps / σ := by
    have hmul : (Real.sqrt D * σ - R) * (Real.sqrt D * σ + R) = D * eps := by
      calc (Real.sqrt D * σ - R) * (Real.sqrt D * σ + R) = (Real.sqrt D) ^ 2 * σ ^ 2 - R ^ 2 := by ring
        _ = D * (eps + R ^ 2 / D) - R ^ 2 := by rw [Real.sq_sqrt hD.le, hσ2]
        _ = D * eps := by field_simp [hD.ne']; ring
    rw [show (Real.sqrt D - R / σ) * (Real.sqrt D * σ + R) =
      (Real.sqrt D * σ - R) * (Real.sqrt D * σ + R) / σ by field_simp [hσ.ne'], hmul]
  have hdenom_pos : 0 < Real.sqrt D * σ + R := by positivity
  have hσR : R / Real.sqrt D * R ≤ σ * (Real.sqrt D * σ + R) :=
    mul_le_mul hσ_gt.le (by linarith [mul_pos (Real.sqrt_pos.mpr hD) hσ]) hR.le hσ.le
  calc Real.sqrt D - R / σ = D * eps / (σ * (Real.sqrt D * σ + R)) := by
        rw [← div_div, ← hident, mul_div_cancel_right₀ _ hdenom_pos.ne']
    _ ≤ D * eps / (R / Real.sqrt D * R) := div_le_div_of_nonneg_left (by positivity) (by positivity) hσR
    _ = D * Real.sqrt D * eps / R ^ 2 := by field_simp [(Real.sqrt_pos.mpr hD).ne', hR.ne']

theorem prenorm_stack_sphere_drift_le {D eps R B : ℝ} (hD : 0 < D) (heps : 0 < eps)
    {v : E} (hv : ‖v‖ = 1) (hB : 0 ≤ B) (hRB : B < R)
    (x : ℕ → E) (F : ℕ → E → E) (L : ℕ)
    (hx0 : x 0 = R • v)
    (hstep : ∀ k, x (k + 1) = x k + F k (x k))
    (hbud : ∑ k ∈ range L, ‖F k (x k)‖ ≤ B) :
    ‖normVec D eps (x L) - Real.sqrt D • v‖ ≤
      Real.sqrt D * B / (R - B) + D * Real.sqrt D * eps / R ^ 2 := by
  have hR : 0 < R := by linarith
  have hRB_pos : 0 < R - B := sub_pos.mpr hRB
  have hdrift : ‖x L - R • v‖ ≤ B := by simpa [hx0] using prenorm_stack_drift_le x F L B hstep hbud
  have hnormRv : ‖R • v‖ = R := by rw [norm_smul, Real.norm_eq_abs, abs_of_pos hR, hv, mul_one]
  have hsig_ge : (R - B) / Real.sqrt D ≤ sigmaMin D eps ‖R • v‖ B := by
    rw [hnormRv]; unfold sigmaMin; rw [max_eq_left hRB_pos.le, Real.le_sqrt (by positivity) (by positivity),
      div_pow, Real.sq_sqrt hD.le]; linarith
  have hpos : 0 < (R - B) / Real.sqrt D := div_pos hRB_pos (Real.sqrt_pos.mpr hD)
  have hlip : ‖normVec D eps (x L) - normVec D eps (R • v)‖ ≤ Real.sqrt D * B / (R - B) := by
    have h1 := le_trans (normVec_two_point_lipschitz hD heps (x L) (R • v))
      (le_trans (div_le_div_of_nonneg_left (norm_nonneg _) hpos
          (le_trans hsig_ge (sigmaMin_le_min_normScale eps hD hdrift)))
        (div_le_div_of_nonneg_right hdrift hpos.le))
    rwa [show B / ((R - B) / Real.sqrt D) = Real.sqrt D * B / (R - B) by
      field_simp [(Real.sqrt_pos.mpr hD).ne', hRB_pos.ne']] at h1
  have htri := norm_add_le (normVec D eps (x L) - normVec D eps (R • v))
    (normVec D eps (R • v) - Real.sqrt D • v)
  rw [show (normVec D eps (x L) - normVec D eps (R • v)) + (normVec D eps (R • v) - Real.sqrt D • v) =
    normVec D eps (x L) - Real.sqrt D • v by abel] at htri
  exact le_trans htri (add_le_add hlip (normVec_ray_to_sphere_le hD heps hR hv))

/-- **Uneliminability of a strict sphere witness:** if `√D • v` (`‖v‖ = 1`) strictly favors token `s`,
then for any finite pre-norm residual budget `B ≥ 0`, every sufficiently large radial initialization
`x 0 = R • v` (`R ≥ R₀`) still strictly favors `s` after all `L` blocks. -/
theorem sphere_witness_uneliminable {K : Type*} [Fintype K] [DecidableEq K]
    {D eps B : ℝ} (hD : 0 < D) (heps : 0 < eps) (hB : 0 ≤ B)
    (a : K → E) (c : K → ℝ) (s : K) {v : E} (hv : ‖v‖ = 1)
    (hwit : Real.sqrt D • v ∈ StrictGreedyCell a c s) :
    ∃ R₀ : ℝ, B < R₀ ∧ ∀ R : ℝ, R₀ ≤ R →
      ∀ (x : ℕ → E) (F : ℕ → E → E) (L : ℕ),
        x 0 = R • v →
        (∀ k, x (k + 1) = x k + F k (x k)) →
        ∑ k ∈ range L, ‖F k (x k)‖ ≤ B →
        normVec D eps (x L) ∈ StrictGreedyCell a c s := by
  let rivals : Finset K := Finset.univ.erase s
  by_cases hremp : rivals.Nonempty
  · obtain ⟨j₀, hj₀, hmin_m⟩ := Finset.exists_min_image rivals
      (fun j => margin a c s j (Real.sqrt D • v)) hremp
    let m : ℝ := margin a c s j₀ (Real.sqrt D • v)
    have hm_pos : 0 < m := by
      have := hwit j₀ (Finset.mem_erase.mp hj₀).1; unfold m margin; linarith
    obtain ⟨j₁, _, hmax_a⟩ := Finset.exists_max_image rivals (fun j => ‖a s - a j‖) hremp
    let Amax : ℝ := ‖a s - a j₁‖ + 1
    have hAmax_pos : 0 < Amax := by dsimp [Amax]; linarith [norm_nonneg (a s - a j₁)]
    let R₀ : ℝ := max (B + 2 * Amax * Real.sqrt D * B / m + 1)
      (Real.sqrt (2 * Amax * D * Real.sqrt D * eps / m) + 1)
    have hB_lt_R₀ : B < R₀ := by
      linarith [le_max_left (B + 2 * Amax * Real.sqrt D * B / m + 1)
        (Real.sqrt (2 * Amax * D * Real.sqrt D * eps / m) + 1),
        show 0 ≤ 2 * Amax * Real.sqrt D * B / m by positivity]
    refine ⟨R₀, hB_lt_R₀, fun R hR x F L hx0 hstep hbud j hjs => ?_⟩
    have hj_mem : j ∈ rivals := Finset.mem_erase.mpr ⟨hjs, Finset.mem_univ j⟩
    have hRB : B < R := lt_of_lt_of_le hB_lt_R₀ hR
    have hRB_pos : 0 < R - B := sub_pos.mpr hRB
    have hR_pos : 0 < R := by linarith
    have hterm1 : Real.sqrt D * B / (R - B) < m / (2 * Amax) := by
      have hdiff_gt : 2 * Amax * Real.sqrt D * B / m < R - B := by
        linarith [le_trans (le_max_left _ _) hR]
      rw [div_lt_div_iff₀ hRB_pos (by positivity)]
      linarith [(div_lt_iff₀ hm_pos).mp hdiff_gt]
    have hterm2 : D * Real.sqrt D * eps / R ^ 2 < m / (2 * Amax) := by
      have hsqrt_lt : Real.sqrt (2 * Amax * D * Real.sqrt D * eps / m) < R := by
        linarith [le_trans (le_max_right _ _) hR]
      have hsq_lt : 2 * Amax * D * Real.sqrt D * eps / m < R ^ 2 := by
        have h1 : (Real.sqrt (2 * Amax * D * Real.sqrt D * eps / m)) ^ 2 < R ^ 2 := by
          nlinarith [Real.sqrt_nonneg (2 * Amax * D * Real.sqrt D * eps / m)]
        rwa [Real.sq_sqrt (by positivity)] at h1
      rw [div_lt_div_iff₀ (pow_pos hR_pos 2) (by positivity)]
      linarith [(div_lt_iff₀ hm_pos).mp hsq_lt]
    have hdrift_lt : ‖normVec D eps (x L) - Real.sqrt D • v‖ < m / Amax := by
      have hsum : m / (2 * Amax) + m / (2 * Amax) = m / Amax := by field_simp [hAmax_pos.ne']; ring
      linarith [prenorm_stack_sphere_drift_le hD heps hv hB hRB x F L hx0 hstep hbud]
    have hcs : |margin a c s j (normVec D eps (x L)) - margin a c s j (Real.sqrt D • v)| ≤
        ‖a s - a j‖ * ‖normVec D eps (x L) - Real.sqrt D • v‖ := by
      rw [margin_sub_eq_inner]; exact abs_real_inner_le_norm _ _
    have hdrop : ‖a s - a j‖ * ‖normVec D eps (x L) - Real.sqrt D • v‖ < m := by
      have h1 := mul_le_mul_of_nonneg_right (show ‖a s - a j‖ ≤ Amax by dsimp [Amax]; linarith [hmax_a j hj_mem])
        (norm_nonneg (normVec D eps (x L) - Real.sqrt D • v))
      have h2 := mul_lt_mul_of_pos_left hdrift_lt hAmax_pos
      rw [mul_div_cancel₀ _ hAmax_pos.ne'] at h2; linarith
    have hpos : 0 < margin a c s j (normVec D eps (x L)) := by
      linarith [hmin_m j hj_mem,
        neg_abs_le (margin a c s j (normVec D eps (x L)) - margin a c s j (Real.sqrt D • v))]
    unfold margin at hpos; linarith
  · exact ⟨B + 1, by linarith, fun _ _ _ _ _ _ _ _ j hjs =>
      (hremp ⟨j, Finset.mem_erase.mpr ⟨hjs, Finset.mem_univ j⟩⟩).elim⟩

end ShellLipschitzAndDominance

section BiasedPreNormBallDominance

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

open Classical in
/-- Canonical unit direction for `a s - a j` (falling back to `e₀` when `a s - a j = 0`). -/
noncomputable def pairDir {K : Type*} (a : K → E) (s j : K) (e₀ : E) : E :=
  if a s - a j = 0 then e₀ else ‖a s - a j‖⁻¹ • (a s - a j)

theorem pairDir_norm {K : Type*} (a : K → E) (s j : K) {e₀ : E} (he₀ : ‖e₀‖ = 1) :
    ‖pairDir a s j e₀‖ = 1 := by
  classical
  unfold pairDir
  split_ifs with h
  · exact he₀
  · rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (inv_nonneg.mpr (norm_nonneg _)),
      inv_mul_cancel₀ (norm_ne_zero_iff.mpr h)]

theorem pairDir_smul {K : Type*} (a : K → E) (s j : K) (e₀ : E) :
    a s - a j = ‖a s - a j‖ • pairDir a s j e₀ := by
  classical
  unfold pairDir
  split_ifs with h
  · simp [h]
  · rw [smul_smul, mul_inv_cancel₀ (norm_ne_zero_iff.mpr h), one_smul]

theorem margin_normVec_eq_normalizedReadBall {K : Type*} (D eps : ℝ) (a : K → E) (c : K → ℝ)
    (s j : K) {e : E} (hdir : a s - a j = ‖a s - a j‖ • e) (x : E) :
    margin a c s j (normVec D eps x) =
      NormalizedReadBall.read D eps ‖a s - a j‖ (c s - c j) e x := by
  rw [read_eq_logit_normVec, ← hdir]
  unfold margin logit
  rw [inner_sub_left]
  ring

noncomputable def pairMarginEnvelope {K : Type*} (D eps : ℝ) (a : K → E) (c : K → ℝ) (s j : K)
    (r : ℝ) (x₀ e : E) (t : ℝ) : ℝ :=
  NormalizedReadSlice.envelope D eps ‖a s - a j‖ (c s - c j) r
    (inner ℝ e x₀) ‖x₀ - (inner ℝ e x₀) • e‖ t

def PairMarginRule {K : Type*} [LinearOrder K] (s j : K) (val : ℝ) : Prop :=
  if j < s then 0 < val else 0 ≤ val

theorem mem_tieBrokenGreedyCell_iff_pairMarginRule {K : Type*} [LinearOrder K]
    (a : K → E) (c : K → ℝ) (s : K) (ν : E) :
    ν ∈ TieBrokenGreedyCell a c s ↔ ∀ j : K, PairMarginRule s j (margin a c s j ν) := by
  constructor
  · intro h j
    unfold PairMarginRule margin
    split_ifs with hlt
    · exact sub_pos.mpr (h.2 j hlt)
    · exact sub_nonneg.mpr (h.1 j)
  · intro h
    refine ⟨fun j => ?_, fun j hlt => ?_⟩
    · have hj := h j
      unfold PairMarginRule margin at hj
      split_ifs at hj with hlt'
      · linarith
      · linarith
    · have hj := h j
      unfold PairMarginRule margin at hj
      rw [if_pos hlt] at hj
      linarith

private lemma exists_unit_orth_of_orthonormal_pair {e₁ e₂ e : E}
    (he₁ : ‖e₁‖ = 1) (he₂ : ‖e₂‖ = 1) (h12 : inner ℝ e₁ e₂ = 0) (he : ‖e‖ = 1) :
    ∃ u : E, ‖u‖ = 1 ∧ inner ℝ e u = 0 := by
  let w₁ : E := e₁ - (inner ℝ e e₁) • e
  let w₂ : E := e₂ - (inner ℝ e e₂) • e
  have horth₁ : inner ℝ e w₁ = 0 := (NormalizedReadBall.chart e e₁ he).1
  have horth₂ : inner ℝ e w₂ = 0 := (NormalizedReadBall.chart e e₂ he).1
  by_cases h1 : w₁ ≠ 0
  · refine ⟨‖w₁‖⁻¹ • w₁, ?_, ?_⟩
    · rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (inv_nonneg.mpr (norm_nonneg _)),
        inv_mul_cancel₀ (norm_ne_zero_iff.mpr h1)]
    · rw [real_inner_smul_right, horth₁, mul_zero]
  · push Not at h1
    have h2 : w₂ ≠ 0 := by
      intro hw₂
      have he₁_eq : e₁ = (inner ℝ e e₁) • e := sub_eq_zero.mp h1
      have he₂_eq : e₂ = (inner ℝ e e₂) • e := sub_eq_zero.mp hw₂
      have hprod : inner ℝ e e₁ * inner ℝ e e₂ = 0 := by
        have h := h12
        rw [he₁_eq, he₂_eq, real_inner_smul_left, real_inner_smul_right,
          real_inner_self_eq_norm_sq, he] at h
        linarith
      rcases mul_eq_zero.mp hprod with hc₁ | hc₂
      · rw [hc₁, zero_smul] at he₁_eq; rw [he₁_eq, norm_zero] at he₁; norm_num at he₁
      · rw [hc₂, zero_smul] at he₂_eq; rw [he₂_eq, norm_zero] at he₂; norm_num at he₂
    refine ⟨‖w₂‖⁻¹ • w₂, ?_, ?_⟩
    · rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (inv_nonneg.mpr (norm_nonneg _)),
        inv_mul_cancel₀ (norm_ne_zero_iff.mpr h2)]
    · rw [real_inner_smul_right, horth₂, mul_zero]

omit [InnerProductSpace ℝ E] in
private lemma norm_sub_le_iff_sq_le {r : ℝ} (hr : 0 ≤ r) (x x₀ : E) :
    ‖x - x₀‖ ≤ r ↔ ‖x - x₀‖ ^ 2 ≤ r ^ 2 := by
  constructor
  · intro h; exact pow_le_pow_left₀ (norm_nonneg _) h 2
  · intro h; nlinarith [norm_nonneg (x - x₀), sq_nonneg (r - ‖x - x₀‖)]

/-- **Exact Biased Pre-Norm Ball Margin Biconditional (`↔`, weak threshold).** -/
theorem biased_prenorm_ball_margin_ge_iff {K : Type*} {D eps r : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (hr : 0 ≤ r)
    (a : K → E) (c : K → ℝ) (s j : K) (m : ℝ) (x₀ e u : E)
    (he : ‖e‖ = 1) (hdir : a s - a j = ‖a s - a j‖ • e)
    (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0) :
    (∀ x : E, ‖x - x₀‖ ≤ r → m ≤ margin a c s j (normVec D eps x)) ↔
      (∀ t : ℝ, (t - inner ℝ e x₀) ^ 2 ≤ r ^ 2 →
        m ≤ pairMarginEnvelope D eps a c s j r x₀ e t) := by
  obtain ⟨hv, hrep⟩ := NormalizedReadBall.chart e x₀ he
  have hiff := NormalizedReadBall.threshold_iff D eps ‖a s - a j‖ (c s - c j) r
    (inner ℝ e x₀) m e (x₀ - (inner ℝ e x₀) • e) u hD heps (norm_nonneg _) he hv hu heu
  unfold pairMarginEnvelope
  rw [← hiff]
  constructor
  · intro h x hx
    rw [hrep] at hx
    rw [← margin_normVec_eq_normalizedReadBall D eps a c s j hdir x]
    exact h x ((norm_sub_le_iff_sq_le hr x x₀).mpr hx)
  · intro h x hx
    rw [margin_normVec_eq_normalizedReadBall D eps a c s j hdir x]
    exact h x (by rw [hrep]; exact (norm_sub_le_iff_sq_le hr x x₀).mp hx)

/-- **Exact Biased Pre-Norm Ball Margin Biconditional (`↔`, strict threshold).** -/
theorem biased_prenorm_ball_margin_gt_iff {K : Type*} {D eps r : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (hr : 0 ≤ r)
    (a : K → E) (c : K → ℝ) (s j : K) (m : ℝ) (x₀ e u : E)
    (he : ‖e‖ = 1) (hdir : a s - a j = ‖a s - a j‖ • e)
    (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0) :
    (∀ x : E, ‖x - x₀‖ ≤ r → m < margin a c s j (normVec D eps x)) ↔
      (∀ t : ℝ, (t - inner ℝ e x₀) ^ 2 ≤ r ^ 2 →
        m < pairMarginEnvelope D eps a c s j r x₀ e t) := by
  obtain ⟨hv, hrep⟩ := NormalizedReadBall.chart e x₀ he
  have hiff := NormalizedReadBall.strict_threshold_iff D eps ‖a s - a j‖ (c s - c j) r
    (inner ℝ e x₀) m e (x₀ - (inner ℝ e x₀) • e) u hD heps (norm_nonneg _) he hv hu heu
  unfold pairMarginEnvelope
  rw [← hiff]
  constructor
  · intro h x hx
    rw [hrep] at hx
    rw [← margin_normVec_eq_normalizedReadBall D eps a c s j hdir x]
    exact h x ((norm_sub_le_iff_sq_le hr x x₀).mpr hx)
  · intro h x hx
    rw [margin_normVec_eq_normalizedReadBall D eps a c s j hdir x]
    exact h x (by rw [hrep]; exact (norm_sub_le_iff_sq_le hr x x₀).mp hx)

/-- **Exact Biased Pre-Norm Ball `ClosedGreedyCell` Certification (`↔`).** -/
theorem biased_prenorm_ball_closedGreedyCell_iff {K : Type*} {D eps r : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (hr : 0 ≤ r)
    {e₁ e₂ : E} (he₁ : ‖e₁‖ = 1) (he₂ : ‖e₂‖ = 1) (h12 : inner ℝ e₁ e₂ = 0)
    (a : K → E) (c : K → ℝ) (s : K) (x₀ : E) :
    (∀ x : E, ‖x - x₀‖ ≤ r → normVec D eps x ∈ ClosedGreedyCell a c s) ↔
      (∀ j : K, ∀ t : ℝ, (t - inner ℝ (pairDir a s j e₁) x₀) ^ 2 ≤ r ^ 2 →
        0 ≤ pairMarginEnvelope D eps a c s j r x₀ (pairDir a s j e₁) t) := by
  constructor
  · intro h j
    have he := pairDir_norm a s j he₁
    obtain ⟨u, hu, heu⟩ := exists_unit_orth_of_orthonormal_pair he₁ he₂ h12 he
    exact (biased_prenorm_ball_margin_ge_iff hD heps hr a c s j 0 x₀ (pairDir a s j e₁) u
      he (pairDir_smul a s j e₁) hu heu).mp fun x hx => sub_nonneg.mpr (h x hx j)
  · intro h x hx j
    have he := pairDir_norm a s j he₁
    obtain ⟨u, hu, heu⟩ := exists_unit_orth_of_orthonormal_pair he₁ he₂ h12 he
    have hm := (biased_prenorm_ball_margin_ge_iff hD heps hr a c s j 0 x₀ (pairDir a s j e₁) u
      he (pairDir_smul a s j e₁) hu heu).mpr (h j) x hx
    unfold margin at hm
    linarith

/-- **Exact Biased Pre-Norm Ball `StrictGreedyCell` Certification (`↔`).** -/
theorem biased_prenorm_ball_strictGreedyCell_iff {K : Type*} {D eps r : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (hr : 0 ≤ r)
    {e₁ e₂ : E} (he₁ : ‖e₁‖ = 1) (he₂ : ‖e₂‖ = 1) (h12 : inner ℝ e₁ e₂ = 0)
    (a : K → E) (c : K → ℝ) (s : K) (x₀ : E) :
    (∀ x : E, ‖x - x₀‖ ≤ r → normVec D eps x ∈ StrictGreedyCell a c s) ↔
      (∀ j : K, j ≠ s → ∀ t : ℝ, (t - inner ℝ (pairDir a s j e₁) x₀) ^ 2 ≤ r ^ 2 →
        0 < pairMarginEnvelope D eps a c s j r x₀ (pairDir a s j e₁) t) := by
  constructor
  · intro h j hjs
    have he := pairDir_norm a s j he₁
    obtain ⟨u, hu, heu⟩ := exists_unit_orth_of_orthonormal_pair he₁ he₂ h12 he
    exact (biased_prenorm_ball_margin_gt_iff hD heps hr a c s j 0 x₀ (pairDir a s j e₁) u
      he (pairDir_smul a s j e₁) hu heu).mp fun x hx => sub_pos.mpr (h x hx j hjs)
  · intro h x hx j hjs
    have he := pairDir_norm a s j he₁
    obtain ⟨u, hu, heu⟩ := exists_unit_orth_of_orthonormal_pair he₁ he₂ h12 he
    have hm := (biased_prenorm_ball_margin_gt_iff hD heps hr a c s j 0 x₀ (pairDir a s j e₁) u
      he (pairDir_smul a s j e₁) hu heu).mpr (h j hjs) x hx
    unfold margin at hm
    linarith

/-- **Exact Biased Pre-Norm Ball `TieBrokenGreedyCell` Certification (`↔`).** -/
theorem biased_prenorm_ball_tieBrokenGreedyCell_iff {K : Type*} [LinearOrder K] {D eps r : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (hr : 0 ≤ r)
    {e₁ e₂ : E} (he₁ : ‖e₁‖ = 1) (he₂ : ‖e₂‖ = 1) (h12 : inner ℝ e₁ e₂ = 0)
    (a : K → E) (c : K → ℝ) (s : K) (x₀ : E) :
    (∀ x : E, ‖x - x₀‖ ≤ r → normVec D eps x ∈ TieBrokenGreedyCell a c s) ↔
      (∀ j : K, ∀ t : ℝ, (t - inner ℝ (pairDir a s j e₁) x₀) ^ 2 ≤ r ^ 2 →
        PairMarginRule s j (pairMarginEnvelope D eps a c s j r x₀ (pairDir a s j e₁) t)) := by
  constructor
  · intro h j
    have he := pairDir_norm a s j he₁
    obtain ⟨u, hu, heu⟩ := exists_unit_orth_of_orthonormal_pair he₁ he₂ h12 he
    unfold PairMarginRule
    split_ifs with hlt
    · exact (biased_prenorm_ball_margin_gt_iff hD heps hr a c s j 0 x₀ (pairDir a s j e₁) u
        he (pairDir_smul a s j e₁) hu heu).mp fun x hx =>
        sub_pos.mpr ((h x hx).2 j hlt)
    · exact (biased_prenorm_ball_margin_ge_iff hD heps hr a c s j 0 x₀ (pairDir a s j e₁) u
        he (pairDir_smul a s j e₁) hu heu).mp fun x hx =>
        sub_nonneg.mpr ((h x hx).1 j)
  · intro h x hx
    rw [mem_tieBrokenGreedyCell_iff_pairMarginRule]
    intro j
    have he := pairDir_norm a s j he₁
    obtain ⟨u, hu, heu⟩ := exists_unit_orth_of_orthonormal_pair he₁ he₂ h12 he
    have hj := h j
    unfold PairMarginRule at hj ⊢
    split_ifs with hlt
    · exact (biased_prenorm_ball_margin_gt_iff hD heps hr a c s j 0 x₀ (pairDir a s j e₁) u
        he (pairDir_smul a s j e₁) hu heu).mpr (by simpa [hlt] using hj) x hx
    · exact (biased_prenorm_ball_margin_ge_iff hD heps hr a c s j 0 x₀ (pairDir a s j e₁) u
        he (pairDir_smul a s j e₁) hu heu).mpr (by simpa [hlt] using hj) x hx

/-- **Universal dominance over the isotropic funnel screen:** on every real inner-product space `E`,
the exact 1D slice envelope dominates `funnel_ball_margin_screen` at every slice coordinate `t`. -/
theorem funnel_ball_margin_screen_le_envelope {K : Type*} {D eps r : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (hr : 0 ≤ r)
    (a : K → E) (c : K → ℝ) (s j : K) (x₀ e : E)
    (he : ‖e‖ = 1) (hdir : a s - a j = ‖a s - a j‖ • e)
    (t : ℝ) (ht : (t - inner ℝ e x₀) ^ 2 ≤ r ^ 2) :
    margin a c s j (normVec D eps x₀) -
      ‖a s - a j‖ * r / sigmaMin D eps ‖x₀‖ r ≤
    pairMarginEnvelope D eps a c s j r x₀ e t := by
  let μ : ℝ := inner ℝ e x₀
  let v : E := x₀ - μ • e
  let β : ℝ := ‖v‖
  let A : ℝ := ‖a s - a j‖
  let b : ℝ := c s - c j
  have hv_orth : inner ℝ e v = 0 := (NormalizedReadBall.chart e x₀ he).1
  have hrep : μ • e + v = x₀ := (NormalizedReadBall.chart e x₀ he).2
  have hx0_sq : ‖x₀‖ ^ 2 = μ ^ 2 + β ^ 2 := by
    rw [← hrep]
    exact NormalizedReadSlice.orthogonal_sq e v μ he hv_orth
  let sMin : ℝ := NormalizedReadSlice.minimizingNorm β (NormalizedReadSlice.radius r μ t) t
  have hadm : NormalizedReadSlice.admitted r μ β t sMin :=
    NormalizedReadSlice.minimizing_admitted r μ β t (norm_nonneg _) ht
  let e₂ : EuclideanSpace ℝ (Fin 2) := EuclideanSpace.single 0 (1 : ℝ)
  let u₂ : EuclideanSpace ℝ (Fin 2) := EuclideanSpace.single 1 (1 : ℝ)
  have he₂ : ‖e₂‖ = 1 := by simp [e₂]
  have hu₂ : ‖u₂‖ = 1 := by simp [u₂]
  have he₂u₂ : inner ℝ e₂ u₂ = 0 := by
    simp [e₂, u₂, EuclideanSpace.inner_single_left]
  let y₀ : EuclideanSpace ℝ (Fin 2) := μ • e₂ + β • u₂
  let yₜ : EuclideanSpace ℝ (Fin 2) := t • e₂ + sMin • u₂
  have hy0_norm_sq : ‖y₀‖ ^ 2 = ‖x₀‖ ^ 2 := by
    have horth : inner ℝ e₂ (β • u₂) = 0 := by rw [real_inner_smul_right, he₂u₂, mul_zero]
    rw [NormalizedReadSlice.orthogonal_sq e₂ (β • u₂) μ he₂ horth, norm_smul, Real.norm_eq_abs,
      abs_of_nonneg (norm_nonneg _), hu₂, mul_one, hx0_sq]
  have hy0_norm : ‖y₀‖ = ‖x₀‖ := by
    nlinarith [norm_nonneg y₀, norm_nonneg x₀, sq_nonneg (‖y₀‖ - ‖x₀‖)]
  have hdist : ‖yₜ - y₀‖ ≤ r := by
    have hdiff : yₜ - y₀ = (t - μ) • e₂ + (sMin - β) • u₂ := by
      dsimp [yₜ, y₀]; rw [sub_smul, sub_smul]; abel
    have horth : inner ℝ e₂ ((sMin - β) • u₂) = 0 := by
      rw [real_inner_smul_right, he₂u₂, mul_zero]
    have hsq : ‖yₜ - y₀‖ ^ 2 ≤ r ^ 2 := by
      rw [hdiff, NormalizedReadSlice.orthogonal_sq e₂ ((sMin - β) • u₂) (t - μ) he₂ horth,
        norm_smul, Real.norm_eq_abs, hu₂, mul_one, sq_abs]
      exact hadm.2
    exact (norm_sub_le_iff_sq_le hr yₜ y₀).mpr hsq
  let a₂ : Bool → EuclideanSpace ℝ (Fin 2) := fun k => if k then A • e₂ else 0
  let c₂ : Bool → ℝ := fun k => if k then b else 0
  have ha₂_norm : ‖a₂ true - a₂ false‖ = A := by
    have hdiff : a₂ true - a₂ false = A • e₂ := by simp [a₂]
    rw [hdiff, norm_smul, Real.norm_eq_abs, abs_of_nonneg (norm_nonneg (a s - a j)), he₂, mul_one]
  have hscreen := funnel_ball_margin_screen hD heps a₂ c₂ true false hdist
  have hm0 : margin a₂ c₂ true false (normVec D eps y₀) = margin a c s j (normVec D eps x₀) := by
    rw [margin_normVec_eq_normalizedReadBall D eps a c s j hdir x₀]
    have hdir₂ : a₂ true - a₂ false = ‖a₂ true - a₂ false‖ • e₂ := by
      rw [ha₂_norm]; simp [a₂]
    rw [margin_normVec_eq_normalizedReadBall D eps a₂ c₂ true false hdir₂ y₀, ha₂_norm]
    have hinner_y0 : inner ℝ e₂ y₀ = μ := by
      dsimp [y₀]
      rw [inner_add_right, real_inner_smul_right, real_inner_smul_right,
        real_inner_self_eq_norm_sq, he₂, he₂u₂]
      ring
    have hc2 : c₂ true - c₂ false = b := by simp [c₂]
    unfold NormalizedReadBall.read
    rw [hc2, hinner_y0, hy0_norm_sq]
  have hmt : margin a₂ c₂ true false (normVec D eps yₜ) =
      pairMarginEnvelope D eps a c s j r x₀ e t := by
    have hdir₂ : a₂ true - a₂ false = ‖a₂ true - a₂ false‖ • e₂ := by
      rw [ha₂_norm]; simp [a₂]
    rw [margin_normVec_eq_normalizedReadBall D eps a₂ c₂ true false hdir₂ yₜ, ha₂_norm]
    have hc2 : c₂ true - c₂ false = b := by simp [c₂]
    rw [hc2]
    have horth : inner ℝ e₂ (sMin • u₂) = 0 := by rw [real_inner_smul_right, he₂u₂, mul_zero]
    have hnorm_s : ‖sMin • u₂‖ = sMin := by
      rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg hadm.1, hu₂, mul_one]
    have hchart := NormalizedReadBall.read_chart D eps A b t e₂ (sMin • u₂) he₂ horth
    rw [hnorm_s] at hchart
    exact hchart
  rw [hm0, hmt, ha₂_norm, hy0_norm] at hscreen
  exact hscreen

theorem radial_ball_funnel_screen_eq (e : E) (he : ‖e‖ = 1) (b : ℝ) :
    margin (fun k : Bool => if k then e else 0) (fun k : Bool => if k then b else 0)
        true false (normVec 1 1 ((2 : ℝ) • e)) -
      ‖e - 0‖ * (3 / 2 : ℝ) / sigmaMin 1 1 ‖(2 : ℝ) • e‖ (3 / 2) =
    b - 1 / Real.sqrt 5 := by
  have hnorm2 : ‖(2 : ℝ) • e‖ = 2 := by
    rw [norm_smul, Real.norm_eq_abs, he, mul_one]; norm_num
  have hscale : normScale 1 1 ((2 : ℝ) • e) = Real.sqrt 5 := by
    unfold normScale; rw [hnorm2]; norm_num
  have hsig : sigmaMin 1 1 ‖(2 : ℝ) • e‖ (3 / 2) = Real.sqrt 5 / 2 := by
    unfold sigmaMin
    rw [hnorm2, show max ((2 : ℝ) - 3 / 2) 0 = 1 / 2 by norm_num,
      show (1 : ℝ) + (1 / 2) ^ 2 / 1 = 5 / 4 by norm_num,
      Real.sqrt_div (by norm_num : (0 : ℝ) ≤ 5),
      show Real.sqrt 4 = 2 by rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]]
  have hm : margin (fun k : Bool => if k then e else 0) (fun k : Bool => if k then b else 0)
      true false (normVec 1 1 ((2 : ℝ) • e)) = b + 2 / Real.sqrt 5 := by
    unfold margin logit normVec
    simp only [ite_true, Bool.false_eq_true, ite_false, inner_zero_left, zero_add, sub_zero]
    rw [hscale, real_inner_smul_right, real_inner_smul_right, real_inner_self_eq_norm_sq, he]
    ring
  rw [hm, hsig, sub_zero, he]
  have hsq5 : Real.sqrt 5 ≠ 0 := (Real.sqrt_pos.mpr (by norm_num : (0 : ℝ) < 5)).ne'
  field_simp [hsq5]
  ring

theorem radial_ball_funnel_screen_neg (e : E) (he : ‖e‖ = 1) (b : ℝ)
    (hb : b < 1 / Real.sqrt 5) :
    margin (fun k : Bool => if k then e else 0) (fun k : Bool => if k then b else 0)
        true false (normVec 1 1 ((2 : ℝ) • e)) -
      ‖e - 0‖ * (3 / 2 : ℝ) / sigmaMin 1 1 ‖(2 : ℝ) • e‖ (3 / 2) < 0 := by
  rw [radial_ball_funnel_screen_eq e he b]
  linarith

theorem radial_ball_envelope_lower_bound (b t : ℝ) (ht : (t - 2) ^ 2 ≤ (3 / 2 : ℝ) ^ 2) :
    b + 1 / Real.sqrt 5 ≤ NormalizedReadSlice.envelope 1 1 1 b (3 / 2) 2 0 t := by
  have ht_ge : (1 / 2 : ℝ) ≤ t := by nlinarith [sq_nonneg (t - 1 / 2)]
  have ht_nonneg : (0 : ℝ) ≤ t := by linarith
  have hrad_sq : (NormalizedReadSlice.radius (3 / 2) 2 t) ^ 2 = (3 / 2 : ℝ) ^ 2 - (t - 2) ^ 2 :=
    NormalizedReadSlice.radius_sq (3 / 2) 2 t ht
  have hden_eq : (1 : ℝ) + (t ^ 2 + (NormalizedReadSlice.radius (3 / 2) 2 t) ^ 2) / 1 =
      4 * t - 3 / 4 := by
    rw [hrad_sq]; ring
  have hden_pos : (0 : ℝ) < 4 * t - 3 / 4 := by linarith
  have hsqrt_pos : (0 : ℝ) < Real.sqrt (4 * t - 3 / 4) := Real.sqrt_pos.mpr hden_pos
  have hsq5_pos : (0 : ℝ) < Real.sqrt 5 := Real.sqrt_pos.mpr (by norm_num)
  have hpoly : 4 * t - 3 / 4 ≤ 5 * t ^ 2 := by
    have hfac : 20 * t ^ 2 - 16 * t + 3 = (2 * t - 1) * (10 * t - 3) := by ring
    nlinarith [mul_nonneg (show 0 ≤ 2 * t - 1 by linarith) (show 0 ≤ 10 * t - 3 by linarith)]
  have hratio : 1 / Real.sqrt 5 ≤ t / Real.sqrt (4 * t - 3 / 4) := by
    rw [div_le_div_iff₀ hsq5_pos hsqrt_pos, one_mul]
    have hsq_le : (Real.sqrt (4 * t - 3 / 4)) ^ 2 ≤ (t * Real.sqrt 5) ^ 2 := by
      rw [Real.sq_sqrt hden_pos.le, mul_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 5)]
      linarith
    nlinarith [hsqrt_pos, mul_nonneg ht_nonneg hsq5_pos.le,
      sq_nonneg (t * Real.sqrt 5 - Real.sqrt (4 * t - 3 / 4))]
  unfold NormalizedReadSlice.envelope NormalizedReadSlice.score
    NormalizedReadSlice.minimizingNorm NormalizedReadSlice.upper
  rw [if_pos ht_nonneg, zero_add, one_mul, hden_eq]
  linarith

theorem radial_ball_envelope_pos (b t : ℝ) (hb : -(1 / Real.sqrt 5) < b)
    (ht : (t - 2) ^ 2 ≤ (3 / 2 : ℝ) ^ 2) :
    0 < NormalizedReadSlice.envelope 1 1 1 b (3 / 2) 2 0 t :=
  lt_of_lt_of_le (by linarith) (radial_ball_envelope_lower_bound b t ht)

theorem radial_ball_nonconvex_biased_funnel_fails (e : E) (he : ‖e‖ = 1) :
    margin (fun k : Bool => if k then e else 0)
        (fun k : Bool => if k then (1 / 4 : ℝ) else 0) true false (normVec 1 1 ((2 : ℝ) • e)) -
      ‖e - 0‖ * (3 / 2 : ℝ) / sigmaMin 1 1 ‖(2 : ℝ) • e‖ (3 / 2) < 0 := by
  refine radial_ball_funnel_screen_neg e he (1 / 4) ?_
  have hsq5_pos : (0 : ℝ) < Real.sqrt 5 := Real.sqrt_pos.mpr (by norm_num)
  rw [lt_div_iff₀ hsq5_pos]
  have hlt : Real.sqrt 5 < 4 := by
    rw [Real.sqrt_lt' (by norm_num : (0 : ℝ) < 4)]; norm_num
  linarith

theorem radial_ball_nonconvex_biased_envelope_certifies (t : ℝ)
    (ht : (t - 2) ^ 2 ≤ (3 / 2 : ℝ) ^ 2) :
    0 < NormalizedReadSlice.envelope 1 1 1 (1 / 4) (3 / 2) 2 0 t := by
  refine radial_ball_envelope_pos (1 / 4) t ?_ ht
  have hpos : (0 : ℝ) < 1 / Real.sqrt 5 := div_pos one_pos (Real.sqrt_pos.mpr (by norm_num))
  linarith

theorem radial_ball_boundary_flip_witness (e : E) (he : ‖e‖ = 1) :
    margin (fun k : Bool => if k then e else 0)
      (fun k : Bool => if k then (-1 / 2 : ℝ) else 0) true false
      (normVec 1 1 ((1 / 2 : ℝ) • e)) < 0 := by
  have hnorm : ‖(1 / 2 : ℝ) • e‖ = 1 / 2 := by
    rw [norm_smul, Real.norm_eq_abs, he, mul_one]; norm_num
  have hscale : normScale 1 1 ((1 / 2 : ℝ) • e) = Real.sqrt 5 / 2 := by
    unfold normScale
    rw [hnorm, show (1 : ℝ) + (1 / 2) ^ 2 / 1 = 5 / 4 by norm_num,
      Real.sqrt_div (by norm_num : (0 : ℝ) ≤ 5),
      show Real.sqrt 4 = 2 by rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]]
  have hm : margin (fun k : Bool => if k then e else 0)
      (fun k : Bool => if k then (-1 / 2 : ℝ) else 0) true false
      (normVec 1 1 ((1 / 2 : ℝ) • e)) = -1 / 2 + 1 / Real.sqrt 5 := by
    unfold margin logit normVec
    simp only [ite_true, Bool.false_eq_true, ite_false, inner_zero_left, zero_add, sub_zero]
    rw [hscale, real_inner_smul_right, real_inner_smul_right, real_inner_self_eq_norm_sq, he]
    have hsq5 : Real.sqrt 5 ≠ 0 := (Real.sqrt_pos.mpr (by norm_num : (0 : ℝ) < 5)).ne'
    field_simp [hsq5]
    ring
  rw [hm]
  have hsq5_pos : (0 : ℝ) < Real.sqrt 5 := Real.sqrt_pos.mpr (by norm_num)
  have h2lt : (2 : ℝ) < Real.sqrt 5 := by
    rw [Real.lt_sqrt (by norm_num : (0 : ℝ) ≤ 2)]; norm_num
  have hdiv : 1 / Real.sqrt 5 < 1 / 2 := by
    rw [div_lt_div_iff₀ hsq5_pos (by norm_num)]; linarith
  linarith

end BiasedPreNormBallDominance

/-! ## Section 3: Sharp `κ = 2 CS - 1` Fixed-Fan Control Flip Law & Normalized Equal-Bias Dichotomy -/

section FixedFanControlFlip

variable {ι : Type*}

/-- Parent closing margin `M = ∑_{i ∈ s} f_i` of a signed fan on `s`. -/
def fanMargin (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, f i

/-- Positive contributing mass `P = ∑_{i ∈ s} max(f_i, 0)`. -/
def posMass (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, max (f i) 0

/-- Opposing (negative) mass `N = ∑_{i ∈ s} max(-f_i, 0)`. -/
def negMass (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, max (-f i) 0

/-- Gross fan mass `G = ∑_{i ∈ s} |f_i|`. -/
def grossMass (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, |f i|

/-- Cancellation ratio / class share `CS = P / M`. -/
noncomputable def classShare (s : Finset ι) (f : ι → ℝ) : ℝ :=
  posMass s f / fanMargin s f

/-- Gross-to-net condition number `κ = G / M`. -/
noncomputable def kappa (s : Finset ι) (f : ι → ℝ) : ℝ :=
  grossMass s f / fanMargin s f

/-- Sharp coordinatewise-relative no-flip radius `r* = κ⁻¹ = M / G`. -/
noncomputable def flipRadius (s : Finset ι) (f : ι → ℝ) : ℝ :=
  (kappa s f)⁻¹

/-- Coordinatewise-relative perturbation class: `|δ_i| ≤ ε |f_i|` for every `i ∈ s`. -/
def AdmissibleRel (s : Finset ι) (f : ι → ℝ) (ε : ℝ) (δ : ι → ℝ) : Prop :=
  ∀ i ∈ s, |δ i| ≤ ε * |f i|

/-- Worst-case adversarial perturbation at radius `ε`: `δ_i = -ε |f_i|`. -/
def adversarialPert (f : ι → ℝ) (ε : ℝ) : ι → ℝ :=
  fun i => -(ε * |f i|)

private theorem max_zero_sub_max_neg_zero (x : ℝ) : max x 0 - max (-x) 0 = x := by
  rcases le_total 0 x with hx | hx
  · rw [max_eq_left hx, max_eq_right (neg_nonpos.mpr hx), sub_zero]
  · rw [max_eq_right hx, max_eq_left (neg_nonneg.mpr hx)]; ring

private theorem max_zero_add_max_neg_zero (x : ℝ) : max x 0 + max (-x) 0 = |x| := by
  rcases le_total 0 x with hx | hx
  · rw [max_eq_left hx, max_eq_right (neg_nonpos.mpr hx), add_zero, abs_of_nonneg hx]
  · rw [max_eq_right hx, max_eq_left (neg_nonneg.mpr hx), zero_add, abs_of_nonpos hx]

theorem posMass_nonneg (s : Finset ι) (f : ι → ℝ) : 0 ≤ posMass s f :=
  Finset.sum_nonneg fun _ _ => le_max_right _ _

theorem negMass_nonneg (s : Finset ι) (f : ι → ℝ) : 0 ≤ negMass s f :=
  Finset.sum_nonneg fun _ _ => le_max_right _ _

theorem grossMass_nonneg (s : Finset ι) (f : ι → ℝ) : 0 ≤ grossMass s f :=
  Finset.sum_nonneg fun _ _ => abs_nonneg _

theorem posMass_sub_negMass (s : Finset ι) (f : ι → ℝ) :
    posMass s f - negMass s f = fanMargin s f := by
  unfold posMass negMass fanMargin
  rw [← Finset.sum_sub_distrib]
  exact Finset.sum_congr rfl fun i _ => max_zero_sub_max_neg_zero (f i)

theorem posMass_add_negMass (s : Finset ι) (f : ι → ℝ) :
    posMass s f + negMass s f = grossMass s f := by
  unfold posMass negMass grossMass
  rw [← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun i _ => max_zero_add_max_neg_zero (f i)

theorem grossMass_eq_two_posMass_sub_margin (s : Finset ι) (f : ι → ℝ) :
    grossMass s f = 2 * posMass s f - fanMargin s f := by
  linarith [posMass_sub_negMass s f, posMass_add_negMass s f]

theorem fanMargin_le_grossMass (s : Finset ι) (f : ι → ℝ) :
    fanMargin s f ≤ grossMass s f := by
  linarith [posMass_sub_negMass s f, posMass_add_negMass s f, negMass_nonneg s f]

theorem grossMass_pos_of_margin_pos {s : Finset ι} {f : ι → ℝ} (hM : 0 < fanMargin s f) :
    0 < grossMass s f :=
  lt_of_lt_of_le hM (fanMargin_le_grossMass s f)

/-- **Exact fixed-fan condition identity:** `κ = 2 * CS - 1` whenever `M ≠ 0`. -/
theorem kappa_eq_two_classShare_sub_one {s : Finset ι} {f : ι → ℝ} (hM : fanMargin s f ≠ 0) :
    kappa s f = 2 * classShare s f - 1 := by
  unfold kappa classShare
  rw [grossMass_eq_two_posMass_sub_margin]
  field_simp [hM]

theorem flipRadius_eq_margin_div_grossMass (s : Finset ι) (f : ι → ℝ) :
    flipRadius s f = fanMargin s f / grossMass s f := by
  unfold flipRadius kappa
  rw [inv_div]

theorem flipRadius_pos {s : Finset ι} {f : ι → ℝ} (hM : 0 < fanMargin s f) :
    0 < flipRadius s f := by
  rw [flipRadius_eq_margin_div_grossMass]
  exact div_pos hM (grossMass_pos_of_margin_pos hM)

theorem one_le_classShare {s : Finset ι} {f : ι → ℝ} (hM : 0 < fanMargin s f) :
    1 ≤ classShare s f := by
  unfold classShare
  rw [one_le_div hM]
  linarith [posMass_sub_negMass s f, negMass_nonneg s f]

theorem one_le_kappa {s : Finset ι} {f : ι → ℝ} (hM : 0 < fanMargin s f) :
    1 ≤ kappa s f := by
  unfold kappa
  rw [one_le_div hM]
  exact fanMargin_le_grossMass s f

theorem flipRadius_le_one {s : Finset ι} {f : ι → ℝ} (hM : 0 < fanMargin s f) :
    flipRadius s f ≤ 1 := by
  rw [flipRadius_eq_margin_div_grossMass]
  exact (div_le_one (grossMass_pos_of_margin_pos hM)).mpr (fanMargin_le_grossMass s f)

theorem kappa_eq_one_iff_nonneg {s : Finset ι} {f : ι → ℝ} (hM : 0 < fanMargin s f) :
    kappa s f = 1 ↔ ∀ i ∈ s, 0 ≤ f i := by
  unfold kappa
  rw [div_eq_one_iff_eq hM.ne']
  have hdiff : grossMass s f - fanMargin s f = 2 * negMass s f := by
    linarith [posMass_sub_negMass s f, posMass_add_negMass s f]
  constructor
  · intro heq i hi
    have hN : negMass s f = 0 := by linarith
    have hzero : max (-f i) 0 = 0 :=
      (Finset.sum_eq_zero_iff_of_nonneg fun j _ => le_max_right (-f j) 0).mp hN i hi
    have hle : -f i ≤ 0 := by
      have := le_max_left (-f i) 0; linarith
    linarith
  · intro hnn
    have hN : negMass s f = 0 := by
      unfold negMass
      exact Finset.sum_eq_zero fun i hi => max_eq_right (neg_nonpos.mpr (hnn i hi))
    linarith

theorem perturbed_margin_lower_bound {s : Finset ι} {f δ : ι → ℝ} {ε : ℝ}
    (hadm : AdmissibleRel s f ε δ) :
    fanMargin s f - ε * grossMass s f ≤ fanMargin s (fun i => f i + δ i) := by
  unfold fanMargin grossMass
  rw [Finset.sum_add_distrib, Finset.mul_sum, sub_eq_add_neg, ← Finset.sum_neg_distrib]
  apply add_le_add_right
  exact Finset.sum_le_sum fun i hi => neg_le_of_abs_le (hadm i hi)

theorem perturbed_margin_lower_bound_kappa {s : Finset ι} {f δ : ι → ℝ} {ε : ℝ}
    (hM : fanMargin s f ≠ 0) (hadm : AdmissibleRel s f ε δ) :
    fanMargin s f * (1 - ε * kappa s f) ≤ fanMargin s (fun i => f i + δ i) := by
  have heq : fanMargin s f * (1 - ε * kappa s f) = fanMargin s f - ε * grossMass s f := by
    unfold kappa; field_simp [hM]
  rw [heq]
  exact perturbed_margin_lower_bound hadm

theorem adversarialPert_admissible (s : Finset ι) (f : ι → ℝ) {ε : ℝ} (hε : 0 ≤ ε) :
    AdmissibleRel s f ε (adversarialPert f ε) := by
  intro i _
  unfold adversarialPert
  rw [abs_neg, abs_of_nonneg (mul_nonneg hε (abs_nonneg _))]

theorem adversarialPert_margin_eq (s : Finset ι) (f : ι → ℝ) (ε : ℝ) :
    fanMargin s (fun i => f i + adversarialPert f ε i) = fanMargin s f - ε * grossMass s f := by
  unfold fanMargin adversarialPert grossMass
  rw [Finset.sum_add_distrib, Finset.mul_sum, sub_eq_add_neg, ← Finset.sum_neg_distrib]

theorem perturbed_margin_eq_lower_iff {s : Finset ι} {f δ : ι → ℝ} {ε : ℝ}
    (hadm : AdmissibleRel s f ε δ) :
    fanMargin s (fun i => f i + δ i) = fanMargin s f - ε * grossMass s f ↔
      ∀ i ∈ s, δ i = adversarialPert f ε i := by
  unfold fanMargin grossMass adversarialPert
  rw [Finset.sum_add_distrib, Finset.mul_sum]
  have hiff :
      (∑ i ∈ s, f i) + (∑ i ∈ s, δ i) = (∑ i ∈ s, f i) - ∑ i ∈ s, ε * |f i| ↔
        ∑ i ∈ s, (δ i + ε * |f i|) = 0 := by
    rw [Finset.sum_add_distrib]
    constructor <;> intro h <;> linarith
  rw [hiff]
  have hnn : ∀ i ∈ s, 0 ≤ δ i + ε * |f i| := by
    intro i hi; linarith [neg_le_of_abs_le (hadm i hi)]
  rw [Finset.sum_eq_zero_iff_of_nonneg hnn]
  constructor
  · intro h i hi; linarith [h i hi]
  · intro h i hi; linarith [h i hi]

theorem no_flip_of_lt_flipRadius {s : Finset ι} {f δ : ι → ℝ} {ε : ℝ}
    (hM : 0 < fanMargin s f) (hε : ε < flipRadius s f) (hadm : AdmissibleRel s f ε δ) :
    0 < fanMargin s (fun i => f i + δ i) := by
  have hG : 0 < grossMass s f := grossMass_pos_of_margin_pos hM
  rw [flipRadius_eq_margin_div_grossMass, lt_div_iff₀ hG] at hε
  linarith [perturbed_margin_lower_bound hadm]

theorem nonneg_margin_of_le_flipRadius {s : Finset ι} {f δ : ι → ℝ} {ε : ℝ}
    (hM : 0 < fanMargin s f) (hε : ε ≤ flipRadius s f) (hadm : AdmissibleRel s f ε δ) :
    0 ≤ fanMargin s (fun i => f i + δ i) := by
  have hG : 0 < grossMass s f := grossMass_pos_of_margin_pos hM
  rw [flipRadius_eq_margin_div_grossMass, le_div_iff₀ hG] at hε
  linarith [perturbed_margin_lower_bound hadm]

/-- **Sharp fixed-fan no-flip characterization (`↔`):** for `M > 0` and `ε ≥ 0`, every
coordinatewise-relative perturbation at radius `ε` preserves `M' > 0` iff `ε < 1 / κ`. -/
theorem sharp_no_flip_iff {s : Finset ι} {f : ι → ℝ} (hM : 0 < fanMargin s f)
    {ε : ℝ} (hε : 0 ≤ ε) :
    (∀ δ : ι → ℝ, AdmissibleRel s f ε δ → 0 < fanMargin s (fun i => f i + δ i)) ↔
      ε < flipRadius s f := by
  constructor
  · intro hall
    have hpos := hall (adversarialPert f ε) (adversarialPert_admissible s f hε)
    rw [adversarialPert_margin_eq] at hpos
    rw [flipRadius_eq_margin_div_grossMass, lt_div_iff₀ (grossMass_pos_of_margin_pos hM)]
    linarith
  · intro hlt δ hadm
    exact no_flip_of_lt_flipRadius hM hlt hadm

/-- **Exact boundary attainment (`ε = r*`):** `δ* = -r* |f|` is admissible and hits `M' = 0`. -/
theorem boundary_adversary_hits_zero {s : Finset ι} {f : ι → ℝ} (hM : 0 < fanMargin s f) :
    AdmissibleRel s f (flipRadius s f) (adversarialPert f (flipRadius s f)) ∧
      fanMargin s (fun i => f i + adversarialPert f (flipRadius s f) i) = 0 := by
  have hG : 0 < grossMass s f := grossMass_pos_of_margin_pos hM
  have hr : 0 ≤ flipRadius s f := (flipRadius_pos hM).le
  refine ⟨adversarialPert_admissible s f hr, ?_⟩
  rw [adversarialPert_margin_eq, flipRadius_eq_margin_div_grossMass]
  field_simp [hG.ne']
  ring

/-- **Uniqueness of the boundary zero:** at `ε = r*`, `δ* = -r* |f|` is the unique admissible
perturbation on `s` that drives the margin to zero. -/
theorem boundary_zero_unique_on_support {s : Finset ι} {f δ : ι → ℝ}
    (hM : 0 < fanMargin s f) (hadm : AdmissibleRel s f (flipRadius s f) δ) :
    fanMargin s (fun i => f i + δ i) = 0 ↔
      ∀ i ∈ s, δ i = adversarialPert f (flipRadius s f) i := by
  have hG : 0 < grossMass s f := grossMass_pos_of_margin_pos hM
  have hzero : fanMargin s f - flipRadius s f * grossMass s f = 0 := by
    rw [flipRadius_eq_margin_div_grossMass]
    field_simp [hG.ne']
    ring
  rw [← hzero]
  exact perturbed_margin_eq_lower_iff hadm

theorem adversary_flips_of_gt_flipRadius {s : Finset ι} {f : ι → ℝ} {ε : ℝ}
    (hM : 0 < fanMargin s f) (hgt : flipRadius s f < ε) :
    AdmissibleRel s f ε (adversarialPert f ε) ∧
      fanMargin s (fun i => f i + adversarialPert f ε i) < 0 := by
  have hG : 0 < grossMass s f := grossMass_pos_of_margin_pos hM
  have hε : 0 ≤ ε := le_trans (flipRadius_pos hM).le hgt.le
  refine ⟨adversarialPert_admissible s f hε, ?_⟩
  rw [adversarialPert_margin_eq]
  rw [flipRadius_eq_margin_div_grossMass, div_lt_iff₀ hG] at hgt
  linarith

theorem sharp_nonneg_margin_iff {s : Finset ι} {f : ι → ℝ} (hM : 0 < fanMargin s f)
    {ε : ℝ} (hε : 0 ≤ ε) :
    (∀ δ : ι → ℝ, AdmissibleRel s f ε δ → 0 ≤ fanMargin s (fun i => f i + δ i)) ↔
      ε ≤ flipRadius s f := by
  constructor
  · intro hall
    have hnn := hall (adversarialPert f ε) (adversarialPert_admissible s f hε)
    rw [adversarialPert_margin_eq] at hnn
    rw [flipRadius_eq_margin_div_grossMass, le_div_iff₀ (grossMass_pos_of_margin_pos hM)]
    linarith
  · intro hle δ hadm
    exact nonneg_margin_of_le_flipRadius hM hle hadm

theorem flipRadius_unimprovable {s : Finset ι} {f : ι → ℝ} (hM : 0 < fanMargin s f) {R : ℝ}
    (hR : ∀ ε : ℝ, 0 ≤ ε → ε < R →
      ∀ δ : ι → ℝ, AdmissibleRel s f ε δ → 0 < fanMargin s (fun i => f i + δ i)) :
    R ≤ flipRadius s f := by
  by_contra hlt
  push Not at hlt
  obtain ⟨hadm, hzero⟩ := boundary_adversary_hits_zero hM
  have hpos := hR (flipRadius s f) (flipRadius_pos hM).le hlt
    (adversarialPert f (flipRadius s f)) hadm
  linarith

/-- **Balanced cancellation-injection law:** injecting a fresh opposing pair `(+c, -c)` preserves
`M` identically while shifting `CS ↦ CS + c / M`, `κ ↦ κ + 2 c / M`, and strictly shrinking `r*`. -/
theorem cancellation_injection_exact [DecidableEq ι]
    {s : Finset ι} {f g : ι → ℝ} {a b : ι} {c : ℝ}
    (ha : a ∉ s) (hb : b ∉ s) (hab : a ≠ b) (hc : 0 < c)
    (hM : 0 < fanMargin s f)
    (hga : g a = c) (hgb : g b = -c) (hgs : ∀ i ∈ s, g i = f i) :
    let s' := insert a (insert b s)
    fanMargin s' g = fanMargin s f ∧
    posMass s' g = posMass s f + c ∧
    grossMass s' g = grossMass s f + 2 * c ∧
    classShare s' g = classShare s f + c / fanMargin s f ∧
    kappa s' g = kappa s f + 2 * c / fanMargin s f ∧
    flipRadius s' g < flipRadius s f := by
  intro s'
  have ha_ins : a ∉ insert b s := by simp [Finset.mem_insert, hab, ha]
  have hmargin : fanMargin s' g = fanMargin s f := by
    unfold fanMargin
    change ∑ i ∈ insert a (insert b s), g i = ∑ i ∈ s, f i
    rw [Finset.sum_insert ha_ins, Finset.sum_insert hb, hga, hgb,
      Finset.sum_congr rfl fun i hi => hgs i hi]; ring
  have hpos : posMass s' g = posMass s f + c := by
    unfold posMass
    change ∑ i ∈ insert a (insert b s), max (g i) 0 = (∑ i ∈ s, max (f i) 0) + c
    rw [Finset.sum_insert ha_ins, Finset.sum_insert hb, hga, hgb,
      Finset.sum_congr rfl fun i hi => by rw [hgs i hi],
      max_eq_left hc.le, max_eq_right (neg_nonpos.mpr hc.le)]; ring
  have hgross : grossMass s' g = grossMass s f + 2 * c := by
    unfold grossMass
    change ∑ i ∈ insert a (insert b s), |g i| = (∑ i ∈ s, |f i|) + 2 * c
    rw [Finset.sum_insert ha_ins, Finset.sum_insert hb, hga, hgb,
      Finset.sum_congr rfl fun i hi => by rw [hgs i hi],
      abs_of_pos hc, abs_neg, abs_of_pos hc]; ring
  have hcs : classShare s' g = classShare s f + c / fanMargin s f := by
    unfold classShare; rw [hmargin, hpos, add_div]
  have hkap : kappa s' g = kappa s f + 2 * c / fanMargin s f := by
    unfold kappa; rw [hmargin, hgross, add_div]
  have hrad : flipRadius s' g < flipRadius s f := by
    rw [flipRadius_eq_margin_div_grossMass, flipRadius_eq_margin_div_grossMass, hmargin, hgross]
    have hG : 0 < grossMass s f := grossMass_pos_of_margin_pos hM
    exact div_lt_div_of_pos_left hM hG (by linarith)
  exact ⟨hmargin, hpos, hgross, hcs, hkap, hrad⟩

section DeliveryErase

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Fixed-norm directional erase family `w'(u) = w - u * ⟨rhat, w⟩ • rhat`. -/
noncomputable def eraseWrite (w rhat : E) (u : ℝ) : E :=
  w - (u * inner ℝ rhat w) • rhat

theorem eraseWrite_proj (w rhat : E) (u : ℝ) (hr : ‖rhat‖ = 1) :
    inner ℝ rhat (eraseWrite w rhat u) = (1 - u) * inner ℝ rhat w := by
  unfold eraseWrite
  rw [inner_sub_right, real_inner_smul_right, real_inner_self_eq_norm_sq, hr]; ring

theorem eraseWrite_annihilates (w rhat : E) (hr : ‖rhat‖ = 1) :
    inner ℝ rhat (eraseWrite w rhat 1) = 0 := by
  rw [eraseWrite_proj w rhat 1 hr]; ring

theorem eraseWrite_preserves_orth (w rhat v : E) (u : ℝ) (hv : inner ℝ rhat v = 0) :
    inner ℝ v (eraseWrite w rhat u) = inner ℝ v w := by
  unfold eraseWrite
  rw [inner_sub_right, real_inner_smul_right, real_inner_comm rhat v, hv, mul_zero, sub_zero]

end DeliveryErase

section NormalizedReadoutFlipDichotomy

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] {K : Type*}

private theorem margin_normVec_of_eq_bias {D eps : ℝ} (a : K → E) (c : K → ℝ) (t j : K)
    (hc : c t = c j) (x : E) :
    margin a c t j (normVec D eps x) = (normScale D eps x)⁻¹ * inner ℝ (a t - a j) x := by
  unfold margin logit normVec
  rw [real_inner_smul_right, real_inner_smul_right, inner_sub_left, hc]; ring

private theorem margin_normVec_pos_iff {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (a : K → E)
    (c : K → ℝ) (t j : K) (hc : c t = c j) (x : E) :
    0 < margin a c t j (normVec D eps x) ↔ 0 < inner ℝ (a t - a j) x := by
  rw [margin_normVec_of_eq_bias a c t j hc x]
  exact mul_pos_iff_of_pos_left (inv_pos.mpr (normScale_pos hD heps x))

private theorem inner_sum_writes (v : E) (S : Finset ι) (w δ : ι → E) :
    inner ℝ v (∑ i ∈ S, (w i + δ i)) =
      fanMargin S (fun i => inner ℝ v (w i) + inner ℝ v (δ i)) := by
  unfold fanMargin
  rw [inner_sum]
  exact Finset.sum_congr rfl fun i _ => inner_add_right _ _ _

theorem margin_normVec_eq {D eps : ℝ} (a : K → E) (c : K → ℝ) (t j : K) (x : E) :
    margin a c t j (normVec D eps x) =
      (normScale D eps x)⁻¹ * inner ℝ (a t - a j) x + (c t - c j) := by
  unfold margin logit normVec
  rw [real_inner_smul_right, real_inner_smul_right, inner_sub_left]; ring

/-- Equal-bias sharp normalized readout flip law (`ε ≥ 0`). -/
theorem stated_equal_bias_sharp_flip_iff {D eps : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (a : K → E) (c : K → ℝ) (t j : K) (hc : c t = c j)
    (S : Finset ι) (w : ι → E)
    (hM : 0 < fanMargin S (fun i => inner ℝ (a t - a j) (w i)))
    {ε : ℝ} (hε : 0 ≤ ε) :
    (∀ δ : ι → E, (∀ i ∈ S, |inner ℝ (a t - a j) (δ i)| ≤ ε * |inner ℝ (a t - a j) (w i)|) →
        0 < margin a c t j (normVec D eps (∑ i ∈ S, (w i + δ i)))) ↔
      ε < flipRadius S (fun i => inner ℝ (a t - a j) (w i)) := by
  have key : ∀ δ : ι → E,
      0 < margin a c t j (normVec D eps (∑ i ∈ S, (w i + δ i))) ↔
        0 < fanMargin S (fun i => inner ℝ (a t - a j) (w i) + inner ℝ (a t - a j) (δ i)) := by
    intro δ
    rw [margin_normVec_pos_iff hD heps a c t j hc, inner_sum_writes]
  constructor
  · intro hall
    refine (sharp_no_flip_iff hM hε).mp ?_
    intro δ' hadm
    have hv : a t - a j ≠ 0 := by
      intro h0; rw [h0] at hM; simp [fanMargin] at hM
    have hn : ‖a t - a j‖ ^ 2 ≠ 0 := pow_ne_zero 2 (norm_ne_zero_iff.mpr hv)
    have hin : ∀ i, inner ℝ (a t - a j) ((δ' i / ‖a t - a j‖ ^ 2) • (a t - a j)) = δ' i := by
      intro i
      rw [real_inner_smul_right, real_inner_self_eq_norm_sq, div_mul_cancel₀ _ hn]
    have h1 := hall (fun i => (δ' i / ‖a t - a j‖ ^ 2) • (a t - a j))
      (by intro i hi; rw [hin i]; exact hadm i hi)
    rw [key] at h1
    simpa only [hin] using h1
  · intro hlt δ hδ
    rw [key]
    exact no_flip_of_lt_flipRadius hM hlt (fun i hi => hδ i hi)

/-- Equal-bias sharp normalized readout flip law for arbitrary real `ε`. -/
theorem equal_bias_normalized_readout_sharp_flip_iff_any_radius {D eps : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (a : K → E) (c : K → ℝ) (t j : K) (hc : c t = c j)
    (S : Finset ι) (w : ι → E)
    (hM : 0 < fanMargin S (fun i => inner ℝ (a t - a j) (w i))) (ε : ℝ) :
    (∀ δ : ι → E, (∀ i ∈ S, |inner ℝ (a t - a j) (δ i)| ≤ ε * |inner ℝ (a t - a j) (w i)|) →
        0 < margin a c t j (normVec D eps (∑ i ∈ S, (w i + δ i)))) ↔
      ε < flipRadius S (fun i => inner ℝ (a t - a j) (w i)) := by
  by_cases hε : 0 ≤ ε
  · exact stated_equal_bias_sharp_flip_iff hD heps a c t j hc S w hM hε
  · have hneg : ε < 0 := not_le.mp hε
    constructor
    · intro _; exact lt_trans hneg (flipRadius_pos hM)
    · intro _ δ hδ
      exfalso
      have hex : ∃ i ∈ S, inner ℝ (a t - a j) (w i) ≠ 0 := by
        by_contra hcon
        push Not at hcon
        have h0 : fanMargin S (fun i => inner ℝ (a t - a j) (w i)) = 0 := by
          unfold fanMargin; exact Finset.sum_eq_zero hcon
        rw [h0] at hM; exact lt_irrefl _ hM
      obtain ⟨i, hi, hfi⟩ := hex
      have h1 := hδ i hi
      have h2 : ε * |inner ℝ (a t - a j) (w i)| < 0 :=
        mul_neg_of_neg_of_pos hneg (abs_pos.mpr hfi)
      linarith [abs_nonneg (inner ℝ (a t - a j) (δ i))]

/-- With a bias surplus (`c j < c t`), every perturbation at radius `r*` still preserves strict
positivity of the normalized margin. -/
theorem surplus_bias_no_flip_at_radius {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (a : K → E)
    (c : K → ℝ) (t j : K) (hc : c j < c t) (S : Finset ι) (w : ι → E)
    (hM : 0 < fanMargin S (fun i => inner ℝ (a t - a j) (w i))) :
    ∀ δ : ι → E, (∀ i ∈ S, |inner ℝ (a t - a j) (δ i)| ≤
        flipRadius S (fun i => inner ℝ (a t - a j) (w i)) * |inner ℝ (a t - a j) (w i)|) →
      0 < margin a c t j (normVec D eps (∑ i ∈ S, (w i + δ i))) := by
  intro δ hδ
  rw [margin_normVec_eq, inner_sum_writes]
  have h0 := nonneg_margin_of_le_flipRadius (f := fun i => inner ℝ (a t - a j) (w i))
    (δ := fun i => inner ℝ (a t - a j) (δ i)) hM le_rfl (fun i hi => hδ i hi)
  have hσ := inv_pos.mpr (normScale_pos hD heps (∑ i ∈ S, (w i + δ i)))
  have := mul_nonneg hσ.le h0
  linarith

/-- With a bias deficit (`c t < c j`) and an orthogonal direction `u ⊥ (a t - a j)`, a
zero-projection perturbation (`ε = 0`) already flips the normalized margin negative by inflating
the normalization denominator. -/
theorem deficit_bias_flips_at_zero_radius {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (a : K → E)
    (c : K → ℝ) (t j : K) (hc : c t < c j) (S : Finset ι) (w : ι → E) (hS : S.Nonempty)
    (u : E) (hu : u ≠ 0) (hperp : inner ℝ (a t - a j) u = 0) :
    ∃ δ : ι → E, (∀ i, inner ℝ (a t - a j) (δ i) = 0) ∧
      margin a c t j (normVec D eps (∑ i ∈ S, (w i + δ i))) < 0 := by
  classical
  obtain ⟨i0, hi0⟩ := hS
  have hΔ : 0 < c j - c t := sub_pos.mpr hc
  have hΔ2 : 0 < (c j - c t) ^ 2 := pow_pos hΔ 2
  have hun : 0 < ‖u‖ := norm_pos_iff.mpr hu
  obtain ⟨x, hx⟩ : ∃ x : E, x = ∑ i ∈ S, w i := ⟨_, rfl⟩
  obtain ⟨M, hMdef⟩ : ∃ M : ℝ, M = inner ℝ (a t - a j) x := ⟨_, rfl⟩
  obtain ⟨B, hB⟩ : ∃ B : ℝ, B = M ^ 2 * D / (c j - c t) ^ 2 + 1 := ⟨_, rfl⟩
  have hB1 : 1 ≤ B := by
    have : 0 ≤ M ^ 2 * D / (c j - c t) ^ 2 :=
      div_nonneg (mul_nonneg (sq_nonneg M) hD.le) hΔ2.le
    rw [hB]; linarith
  obtain ⟨s, hs⟩ : ∃ s : ℝ, s = (B + ‖x‖) / ‖u‖ := ⟨_, rfl⟩
  have hs0 : 0 ≤ s := by
    rw [hs]; exact div_nonneg (by linarith [norm_nonneg x]) hun.le
  refine ⟨fun i => if i = i0 then s • u else 0, ?_, ?_⟩
  · intro i
    dsimp only
    by_cases h : i = i0
    · rw [if_pos h, real_inner_smul_right, hperp, mul_zero]
    · rw [if_neg h, inner_zero_right]
  · have hsum : ∑ i ∈ S, (w i + (if i = i0 then s • u else 0)) = x + s • u := by
      rw [Finset.sum_add_distrib, Finset.sum_ite_eq', if_pos hi0, hx]
    rw [hsum, margin_normVec_eq]
    have hin : inner ℝ (a t - a j) (x + s • u) = M := by
      rw [inner_add_right, real_inner_smul_right, hperp, mul_zero, add_zero, hMdef]
    rw [hin]
    have hσ : 0 < normScale D eps (x + s • u) := normScale_pos hD heps _
    have hσ2 : normScale D eps (x + s • u) ^ 2 = eps + ‖x + s • u‖ ^ 2 / D :=
      normScale_sq hD heps.le _
    have hnorm : B ≤ ‖x + s • u‖ := by
      have h1 : ‖s • u‖ = B + ‖x‖ := by
        rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg hs0, hs, div_mul_cancel₀ _ hun.ne']
      have h2 : ‖s • u‖ ≤ ‖x + s • u‖ + ‖x‖ := by
        have h3 := norm_sub_le (x + s • u) x
        rwa [add_sub_cancel_left] at h3
      linarith
    have hsq : B ≤ ‖x + s • u‖ ^ 2 := by nlinarith
    have hlt : M ^ 2 < ((c j - c t) * normScale D eps (x + s • u)) ^ 2 := by
      have h3 : M ^ 2 * D / (c j - c t) ^ 2 < B := by rw [hB]; linarith
      have h4 : M ^ 2 * D < B * (c j - c t) ^ 2 := by rwa [div_lt_iff₀ hΔ2] at h3
      have h5 : B * (c j - c t) ^ 2 ≤ ‖x + s • u‖ ^ 2 * (c j - c t) ^ 2 :=
        mul_le_mul_of_nonneg_right hsq hΔ2.le
      have h6 : M ^ 2 < (c j - c t) ^ 2 * ‖x + s • u‖ ^ 2 / D := by
        rw [lt_div_iff₀ hD]; linarith
      have h7 : 0 < (c j - c t) ^ 2 * eps := mul_pos hΔ2 heps
      rw [mul_pow, hσ2, mul_add, ← mul_div_assoc]
      linarith
    have hML : M < (c j - c t) * normScale D eps (x + s • u) :=
      lt_of_pow_lt_pow_left₀ 2 (mul_nonneg hΔ.le hσ.le) hlt
    have hfin : (normScale D eps (x + s • u))⁻¹ * M < c j - c t := by
      rw [inv_mul_lt_iff₀ hσ]; linarith
    linarith

/-- **Equal-bias sharp normalized flip dichotomy (`↔`):**
the projected fan flip radius `r* = 1 / κ` is the sharp no-flip radius of the normalized readout
if and only if the two readout biases agree (`c t = c j`). -/
theorem normalized_sharp_flip_law_iff_equal_bias {D eps : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (a : K → E) (c : K → ℝ) (t j : K)
    (S : Finset ι) (w : ι → E)
    (hM : 0 < fanMargin S (fun i => inner ℝ (a t - a j) (w i)))
    (u : E) (hu : u ≠ 0) (hperp : inner ℝ (a t - a j) u = 0) :
    (∀ ε : ℝ, 0 ≤ ε →
      ((∀ δ : ι → E, (∀ i ∈ S, |inner ℝ (a t - a j) (δ i)| ≤ ε * |inner ℝ (a t - a j) (w i)|) →
          0 < margin a c t j (normVec D eps (∑ i ∈ S, (w i + δ i)))) ↔
        ε < flipRadius S (fun i => inner ℝ (a t - a j) (w i)))) ↔ c t = c j := by
  constructor
  · intro hall
    by_contra hne
    rcases lt_or_gt_of_ne hne with hlt | hgt
    · have hS : S.Nonempty := by
        rcases S.eq_empty_or_nonempty with h | h
        · subst h; simp [fanMargin] at hM
        · exact h
      obtain ⟨δ, hδ0, hneg⟩ :=
        deficit_bias_flips_at_zero_radius hD heps a c t j hlt S w hS u hu hperp
      have hpos := (hall 0 le_rfl).mpr (flipRadius_pos hM) δ
        (by intro i _; rw [hδ0 i]; simp)
      linarith
    · have h := (hall _ (flipRadius_pos hM).le).mp
        (surplus_bias_no_flip_at_radius hD heps a c t j hgt S w hM)
      exact lt_irrefl _ h
  · intro hc ε hε
    exact stated_equal_bias_sharp_flip_iff hD heps a c t j hc S w hM hε

end NormalizedReadoutFlipDichotomy

end FixedFanControlFlip

/-! ## Section 4: `ε`-Regularized Dunkl–Williams Angular Damping, Ball-Wise Lipschitz Dimension Dichotomy & SwiGLU Non-Vacuity -/

section DunklWilliamsAndPreNormDamping

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Polynomial core of the co-monotone Dunkl–Williams inequality. -/
theorem dw_polynomial_core {a b p q t : ℝ} (ha : 0 < a) (hb : 0 < b) (hp : 0 ≤ p) (hq : 0 ≤ q)
    (ht : -(p * q) ≤ t) (hco : 0 ≤ (a - b) * (b * p - a * q)) :
    (a + b) ^ 2 * (b ^ 2 * p ^ 2 - 2 * (a * b) * t + a ^ 2 * q ^ 2) ≤
      4 * (a * b) ^ 2 * (p ^ 2 - 2 * t + q ^ 2) := by
  have hid : 4 * (a * b) ^ 2 * (p ^ 2 - 2 * t + q ^ 2) -
      (a + b) ^ 2 * (b ^ 2 * p ^ 2 - 2 * (a * b) * t + a ^ 2 * q ^ 2) =
      2 * (a * b) * (a - b) ^ 2 * (t + p * q) +
        (a - b) * (b * p - a * q) * (2 * (a * b) * (p + q) + (a + b) * (b * p + a * q)) := by ring
  have h1 : 0 ≤ 2 * (a * b) * (a - b) ^ 2 * (t + p * q) :=
    mul_nonneg (mul_nonneg (by positivity) (sq_nonneg _)) (by linarith)
  have h2 : 0 ≤ (a - b) * (b * p - a * q) * (2 * (a * b) * (p + q) + (a + b) * (b * p + a * q)) :=
    mul_nonneg hco (by positivity)
  linarith

/-- **Dunkl–Williams core:** for scales `a, b > 0` co-monotone with the radii,
`‖a⁻¹ • x - b⁻¹ • y‖ ≤ 2 ‖x - y‖ / (a + b)`. -/
theorem dw_core {a b : ℝ} (ha : 0 < a) (hb : 0 < b) (x y : E)
    (hco : 0 ≤ (a - b) * (b * ‖x‖ - a * ‖y‖)) :
    ‖a⁻¹ • x - b⁻¹ • y‖ ≤ 2 * ‖x - y‖ / (a + b) := by
  have hab : 0 < a * b := mul_pos ha hb
  have hrew : a⁻¹ • x - b⁻¹ • y = (a * b)⁻¹ • (b • x - a • y) := by
    rw [smul_sub, smul_smul, smul_smul, show (a * b)⁻¹ * b = a⁻¹ by field_simp,
      show (a * b)⁻¹ * a = b⁻¹ by field_simp]
  have hsq : ‖b • x - a • y‖ ^ 2 =
      b ^ 2 * ‖x‖ ^ 2 - 2 * (a * b) * inner ℝ x y + a ^ 2 * ‖y‖ ^ 2 := by
    rw [norm_sub_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs, abs_of_pos ha,
      abs_of_pos hb, real_inner_smul_left, real_inner_smul_right]; ring
  have ht : -(‖x‖ * ‖y‖) ≤ inner ℝ x y := by
    linarith [abs_real_inner_le_norm x y, neg_abs_le (inner ℝ x y)]
  have hpoly := dw_polynomial_core ha hb (norm_nonneg x) (norm_nonneg y) ht hco
  rw [← hsq, show ‖x‖ ^ 2 - 2 * inner ℝ x y + ‖y‖ ^ 2 = ‖x - y‖ ^ 2 from
    (norm_sub_sq_real x y).symm] at hpoly
  have hlin : (a + b) * ‖b • x - a • y‖ ≤ 2 * (a * b) * ‖x - y‖ := by
    refine (pow_le_pow_iff_left₀ (by positivity) (by positivity) two_ne_zero).mp ?_
    rw [mul_pow, mul_pow, mul_pow]; nlinarith [hpoly]
  rw [hrew, norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hab), inv_mul_le_iff₀ hab,
    mul_div_assoc', le_div_iff₀ (by positivity)]
  nlinarith [hlin]

/-- **Dunkl–Williams for radial rescalings:** if `s > 0`, `s` is nondecreasing, and `r / s(r)` is
nondecreasing on `[0, ∞)`, then `‖x / s(‖x‖) - y / s(‖y‖)‖ ≤ 2 ‖x - y‖ / (s(‖x‖) + s(‖y‖))`. -/
theorem radial_dunkl_williams (s : ℝ → ℝ) (hpos : ∀ r, 0 ≤ r → 0 < s r)
    (hmono : ∀ p q, 0 ≤ q → q ≤ p → s q ≤ s p)
    (hratio : ∀ p q, 0 ≤ q → q ≤ p → s p * q ≤ s q * p) (x y : E) :
    ‖(s ‖x‖)⁻¹ • x - (s ‖y‖)⁻¹ • y‖ ≤ 2 * ‖x - y‖ / (s ‖x‖ + s ‖y‖) := by
  refine dw_core (hpos _ (norm_nonneg x)) (hpos _ (norm_nonneg y)) x y ?_
  rcases le_total ‖y‖ ‖x‖ with h | h
  · exact mul_nonneg (sub_nonneg.mpr (hmono _ _ (norm_nonneg y) h))
      (sub_nonneg.mpr (hratio _ _ (norm_nonneg y) h))
  · exact mul_nonneg_of_nonpos_of_nonpos (sub_nonpos.mpr (hmono _ _ (norm_nonneg x) h))
      (sub_nonpos.mpr (hratio _ _ (norm_nonneg x) h))

omit [InnerProductSpace ℝ E] in
theorem normScale_mono {D eps : ℝ} (hD : 0 < D) {x y : E} (h : ‖y‖ ≤ ‖x‖) :
    normScale D eps y ≤ normScale D eps x :=
  Real.sqrt_le_sqrt (add_le_add_right (div_le_div_of_nonneg_right
    (pow_le_pow_left₀ (norm_nonneg y) h 2) hD.le) eps)

omit [InnerProductSpace ℝ E] in
theorem normScale_cross {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps) {x y : E} (h : ‖y‖ ≤ ‖x‖) :
    normScale D eps x * ‖y‖ ≤ normScale D eps y * ‖x‖ := by
  have hdiff : (normScale D eps y * ‖x‖) ^ 2 - (normScale D eps x * ‖y‖) ^ 2 =
      eps * (‖x‖ ^ 2 - ‖y‖ ^ 2) := by
    rw [mul_pow, mul_pow, normScale_sq hD heps x, normScale_sq hD heps y]; ring
  have hsq : ‖y‖ ^ 2 ≤ ‖x‖ ^ 2 := pow_le_pow_left₀ (norm_nonneg y) h 2
  refine (sq_le_sq₀ (mul_nonneg (Real.sqrt_nonneg _) (norm_nonneg y))
    (mul_nonneg (Real.sqrt_nonneg _) (norm_nonneg x))).mp ?_
  show (normScale D eps x * ‖y‖) ^ 2 ≤ (normScale D eps y * ‖x‖) ^ 2
  linarith [mul_nonneg heps (sub_nonneg.mpr hsq)]

omit [InnerProductSpace ℝ E] in
theorem normScale_comono {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps) (x y : E) :
    0 ≤ (normScale D eps x - normScale D eps y) *
      (normScale D eps y * ‖x‖ - normScale D eps x * ‖y‖) := by
  rcases le_total ‖y‖ ‖x‖ with h | h
  · exact mul_nonneg (sub_nonneg.mpr (normScale_mono hD h))
      (sub_nonneg.mpr (normScale_cross hD heps h))
  · exact mul_nonneg_of_nonpos_of_nonpos (sub_nonpos.mpr (normScale_mono hD h))
      (sub_nonpos.mpr (normScale_cross hD heps h))

/-- **Sharp `ε`-regularized Dunkl–Williams law for RMSNorm:**
`‖ν(x) - ν(y)‖ ≤ 2 ‖x - y‖ / (σ(x) + σ(y))`. -/
theorem dw_normVec_dunkl_williams {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x y : E) :
    ‖normVec D eps x - normVec D eps y‖ ≤
      2 * ‖x - y‖ / (normScale D eps x + normScale D eps y) :=
  dw_core (normScale_pos hD heps x) (normScale_pos hD heps y) x y (normScale_comono hD heps.le x y)

theorem dw_normVec_eq_on_spheres {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) {x y : E}
    (h : ‖x‖ = ‖y‖) :
    ‖normVec D eps x - normVec D eps y‖ =
      2 * ‖x - y‖ / (normScale D eps x + normScale D eps y) := by
  have hs : normScale D eps x = normScale D eps y := by unfold normScale; rw [h]
  have hpos := normScale_pos hD heps y
  unfold normVec
  rw [hs, ← smul_sub, norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hpos)]
  field_simp
  ring

theorem dw_core_strict {a b : ℝ} (ha : 0 < a) (hb : 0 < b) (x y : E)
    (hco : 0 < (a - b) * (b * ‖x‖ - a * ‖y‖)) :
    ‖a⁻¹ • x - b⁻¹ • y‖ < 2 * ‖x - y‖ / (a + b) := by
  have hab : 0 < a * b := mul_pos ha hb
  have hrew : a⁻¹ • x - b⁻¹ • y = (a * b)⁻¹ • (b • x - a • y) := by
    rw [smul_sub, smul_smul, smul_smul, show (a * b)⁻¹ * b = a⁻¹ by field_simp,
      show (a * b)⁻¹ * a = b⁻¹ by field_simp]
  have hsq : ‖b • x - a • y‖ ^ 2 =
      b ^ 2 * ‖x‖ ^ 2 - 2 * (a * b) * inner ℝ x y + a ^ 2 * ‖y‖ ^ 2 := by
    rw [norm_sub_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs, abs_of_pos ha,
      abs_of_pos hb, real_inner_smul_left, real_inner_smul_right]; ring
  have ht : -(‖x‖ * ‖y‖) ≤ inner ℝ x y := by
    linarith [abs_real_inner_le_norm x y, neg_abs_le (inner ℝ x y)]
  have hpq : 0 < ‖x‖ + ‖y‖ := by
    rcases (add_nonneg (norm_nonneg x) (norm_nonneg y)).eq_or_lt with h0 | h0
    · have hx : ‖x‖ = 0 := by linarith [norm_nonneg x, norm_nonneg y]
      have hy : ‖y‖ = 0 := by linarith [norm_nonneg x, norm_nonneg y]
      rw [hx, hy] at hco; simp at hco
    · exact h0
  have hK : 0 < 2 * (a * b) * (‖x‖ + ‖y‖) + (a + b) * (b * ‖x‖ + a * ‖y‖) := by positivity
  have hid : 4 * (a * b) ^ 2 * (‖x‖ ^ 2 - 2 * inner ℝ x y + ‖y‖ ^ 2) -
      (a + b) ^ 2 * (b ^ 2 * ‖x‖ ^ 2 - 2 * (a * b) * inner ℝ x y + a ^ 2 * ‖y‖ ^ 2) =
      2 * (a * b) * (a - b) ^ 2 * (inner ℝ x y + ‖x‖ * ‖y‖) +
        (a - b) * (b * ‖x‖ - a * ‖y‖) *
          (2 * (a * b) * (‖x‖ + ‖y‖) + (a + b) * (b * ‖x‖ + a * ‖y‖)) := by ring
  have h1 : 0 ≤ 2 * (a * b) * (a - b) ^ 2 * (inner ℝ x y + ‖x‖ * ‖y‖) :=
    mul_nonneg (mul_nonneg (by positivity) (sq_nonneg _)) (by linarith)
  have h2 := mul_pos hco hK
  rw [← hsq, show ‖x‖ ^ 2 - 2 * inner ℝ x y + ‖y‖ ^ 2 = ‖x - y‖ ^ 2 from
    (norm_sub_sq_real x y).symm] at hid
  have hlin : (a + b) * ‖b • x - a • y‖ < 2 * (a * b) * ‖x - y‖ := by
    refine (pow_lt_pow_iff_left₀ (by positivity) (by positivity) two_ne_zero).mp ?_
    rw [mul_pow, mul_pow, mul_pow]; nlinarith [hid]
  rw [hrew, norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hab), inv_mul_lt_iff₀ hab,
    mul_div_assoc', lt_div_iff₀ (by positivity)]
  nlinarith [hlin]

omit [InnerProductSpace ℝ E] in
theorem normScale_comono_strict {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) {x y : E}
    (h : ‖x‖ ≠ ‖y‖) :
    0 < (normScale D eps x - normScale D eps y) *
      (normScale D eps y * ‖x‖ - normScale D eps x * ‖y‖) := by
  have key : ∀ p q : E, ‖q‖ < ‖p‖ → normScale D eps q < normScale D eps p ∧
      normScale D eps p * ‖q‖ < normScale D eps q * ‖p‖ := fun p q hpq => by
    have hsq : ‖q‖ ^ 2 < ‖p‖ ^ 2 := pow_lt_pow_left₀ hpq (norm_nonneg q) two_ne_zero
    refine ⟨Real.sqrt_lt_sqrt (by positivity) (by
      have := div_lt_div_of_pos_right hsq hD; linarith), ?_⟩
    have hdiff : (normScale D eps q * ‖p‖) ^ 2 - (normScale D eps p * ‖q‖) ^ 2 =
        eps * (‖p‖ ^ 2 - ‖q‖ ^ 2) := by
      rw [mul_pow, mul_pow, normScale_sq hD heps.le p, normScale_sq hD heps.le q]; ring
    refine (pow_lt_pow_iff_left₀ (mul_nonneg (Real.sqrt_nonneg _) (norm_nonneg q))
      (mul_nonneg (Real.sqrt_nonneg _) (norm_nonneg p)) two_ne_zero).mp ?_
    show (normScale D eps p * ‖q‖) ^ 2 < (normScale D eps q * ‖p‖) ^ 2
    nlinarith [mul_pos heps (sub_pos.mpr hsq)]
  rcases lt_or_gt_of_ne h with hlt | hlt
  · obtain ⟨h1, h2⟩ := key y x hlt
    exact mul_pos_of_neg_of_neg (by linarith) (by linarith)
  · obtain ⟨h1, h2⟩ := key x y hlt
    exact mul_pos (by linarith) (by linarith)

/-- **Exact sphere equality characterization (`ε > 0`):**
`‖ν(x) - ν(y)‖ = 2 ‖x - y‖ / (σ(x) + σ(y)) ↔ ‖x‖ = ‖y‖`. -/
theorem dw_normVec_eq_iff {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x y : E) :
    ‖normVec D eps x - normVec D eps y‖ =
        2 * ‖x - y‖ / (normScale D eps x + normScale D eps y) ↔ ‖x‖ = ‖y‖ := by
  refine ⟨fun heq => ?_, fun h => dw_normVec_eq_on_spheres hD heps h⟩
  by_contra hne
  exact (ne_of_lt (dw_core_strict (normScale_pos hD heps x) (normScale_pos hD heps y) x y
    (normScale_comono_strict hD heps hne))) heq

omit [InnerProductSpace ℝ E] in
theorem dw_strictly_improves_two_point_lipschitz {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    {x y : E} (h : ‖x‖ ≠ ‖y‖) :
    2 * ‖x - y‖ / (normScale D eps x + normScale D eps y) <
      ‖x - y‖ / min (normScale D eps x) (normScale D eps y) := by
  have ha := normScale_pos hD heps x
  have hb := normScale_pos hD heps y
  have hxy : 0 < ‖x - y‖ := norm_pos_iff.mpr (fun he => h (by rw [sub_eq_zero.mp he]))
  have hne : normScale D eps x ≠ normScale D eps y := by
    intro he
    have h2 : ‖x‖ ^ 2 = ‖y‖ ^ 2 := by
      have := congrArg (· ^ 2) he
      simp only [normScale_sq hD heps.le] at this
      field_simp at this; linarith
    have h3 : ‖x‖ = ‖y‖ := by
      nlinarith [norm_nonneg x, norm_nonneg y, sq_nonneg (‖x‖ - ‖y‖), sq_nonneg (‖x‖ + ‖y‖)]
    exact h h3
  rw [div_lt_div_iff₀ (by positivity) (lt_min ha hb)]
  rcases lt_or_gt_of_ne hne with hlt | hlt
  · rw [min_eq_left hlt.le]; nlinarith
  · rw [min_eq_right hlt.le]; nlinarith

theorem dw_exact_two_point_identity {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x y : E) :
    ‖normVec D eps x - normVec D eps y‖ ^ 2 =
      (‖x‖ / normScale D eps x - ‖y‖ / normScale D eps y) ^ 2 +
        2 * (‖x‖ * ‖y‖ - inner ℝ x y) / (normScale D eps x * normScale D eps y) := by
  have ha := normScale_pos hD heps x
  have hb := normScale_pos hD heps y
  unfold normVec
  rw [norm_sub_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
    abs_of_pos (inv_pos.mpr ha), abs_of_pos (inv_pos.mpr hb), real_inner_smul_left,
    real_inner_smul_right]
  field_simp
  ring

omit [InnerProductSpace ℝ E] in
theorem dw_radial_gap {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x y : E) :
    ‖x‖ / normScale D eps x - ‖y‖ / normScale D eps y =
      eps * (‖x‖ ^ 2 - ‖y‖ ^ 2) / (normScale D eps x * normScale D eps y *
        (‖x‖ * normScale D eps y + ‖y‖ * normScale D eps x)) := by
  have ha := normScale_pos hD heps x
  have hb := normScale_pos hD heps y
  have hkey : (‖x‖ * normScale D eps y - ‖y‖ * normScale D eps x) *
      (‖x‖ * normScale D eps y + ‖y‖ * normScale D eps x) = eps * (‖x‖ ^ 2 - ‖y‖ ^ 2) := by
    have h2 : (‖x‖ * normScale D eps y - ‖y‖ * normScale D eps x) *
        (‖x‖ * normScale D eps y + ‖y‖ * normScale D eps x) =
        ‖x‖ ^ 2 * normScale D eps y ^ 2 - ‖y‖ ^ 2 * normScale D eps x ^ 2 := by ring
    rw [h2, normScale_sq hD heps.le x, normScale_sq hD heps.le y]; ring
  have hx0 := mul_nonneg (norm_nonneg x) hb.le
  have hy0 := mul_nonneg (norm_nonneg y) ha.le
  rcases (add_nonneg hx0 hy0).eq_or_lt with h0 | hpos
  · have hx : ‖x‖ = 0 := by
      rcases mul_eq_zero.mp (show ‖x‖ * normScale D eps y = 0 by linarith) with h | h
      · exact h
      · exact absurd h hb.ne'
    have hy : ‖y‖ = 0 := by
      rcases mul_eq_zero.mp (show ‖y‖ * normScale D eps x = 0 by linarith) with h | h
      · exact h
      · exact absurd h ha.ne'
    rw [hx, hy]; simp
  · rw [← hkey, mul_div_mul_right _ _ hpos.ne', div_sub_div _ _ ha.ne' hb.ne']; ring

omit [InnerProductSpace ℝ E] in
theorem dw_radial_damping {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x y : E) :
    |‖x‖ / normScale D eps x - ‖y‖ / normScale D eps y| ≤
      eps * |‖x‖ - ‖y‖| / (min (normScale D eps x) (normScale D eps y)) ^ 3 := by
  rw [dw_radial_gap hD heps x y]
  set a := normScale D eps x
  set b := normScale D eps y
  have ha : 0 < a := normScale_pos hD heps x
  have hb : 0 < b := normScale_pos hD heps y
  have hm : 0 < min a b := lt_min ha hb
  have hma : min a b ≤ a := min_le_left _ _
  have hmb : min a b ≤ b := min_le_right _ _
  have hx0 := mul_nonneg (norm_nonneg x) hb.le
  have hy0 := mul_nonneg (norm_nonneg y) ha.le
  have hrhs : 0 ≤ eps * |‖x‖ - ‖y‖| / (min a b) ^ 3 := by positivity
  rcases (add_nonneg hx0 hy0).eq_or_lt with h0 | hpos
  · rw [← h0, mul_zero, div_zero, abs_zero]; exact hrhs
  · have hden : 0 < a * b * (‖x‖ * b + ‖y‖ * a) := mul_pos (mul_pos ha hb) hpos
    rw [abs_div, abs_of_pos hden, abs_mul, abs_of_pos heps, sq_sub_sq, abs_mul,
      abs_of_nonneg (add_nonneg (norm_nonneg x) (norm_nonneg y)),
      div_le_div_iff₀ hden (pow_pos hm 3)]
    have h1 : (min a b) ^ 2 ≤ a * b := by nlinarith [mul_le_mul hma hmb hm.le ha.le]
    have h2 : (‖x‖ + ‖y‖) * min a b ≤ ‖x‖ * b + ‖y‖ * a := by
      nlinarith [mul_le_mul_of_nonneg_left hmb (norm_nonneg x),
        mul_le_mul_of_nonneg_left hma (norm_nonneg y)]
    have h3 : (‖x‖ + ‖y‖) * (min a b) ^ 3 ≤ a * b * (‖x‖ * b + ‖y‖ * a) := by
      have := mul_le_mul h1 h2 (by positivity) (by positivity)
      nlinarith [this]
    have h4 := mul_le_mul_of_nonneg_left h3 (mul_nonneg heps.le (abs_nonneg (‖x‖ - ‖y‖)))
    nlinarith [h4]

theorem dw_exact_two_point_identity_and_radial_damping {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (x y : E) :
    ‖normVec D eps x - normVec D eps y‖ ^ 2 =
        (‖x‖ / normScale D eps x - ‖y‖ / normScale D eps y) ^ 2 +
          2 * (‖x‖ * ‖y‖ - inner ℝ x y) / (normScale D eps x * normScale D eps y) ∧
      ‖x‖ / normScale D eps x - ‖y‖ / normScale D eps y =
        eps * (‖x‖ ^ 2 - ‖y‖ ^ 2) / (normScale D eps x * normScale D eps y *
          (‖x‖ * normScale D eps y + ‖y‖ * normScale D eps x)) ∧
      |‖x‖ / normScale D eps x - ‖y‖ / normScale D eps y| ≤
        eps * |‖x‖ - ‖y‖| / (min (normScale D eps x) (normScale D eps y)) ^ 3 :=
  ⟨dw_exact_two_point_identity hD heps x y, dw_radial_gap hD heps x y,
    dw_radial_damping hD heps x y⟩

theorem exists_pos_lt_of_continuousAt {f : ℝ → ℝ} (hf : ContinuousAt f 0) {c : ℝ} (h0 : f 0 < c)
    {δ₀ : ℝ} (hδ₀ : 0 < δ₀) : ∃ η, 0 < η ∧ η ≤ δ₀ ∧ f η < c := by
  obtain ⟨δ, hδ, hδ'⟩ := Metric.continuousAt_iff.mp hf (c - f 0) (by linarith)
  have hη : 0 < min (δ / 2) δ₀ := lt_min (half_pos hδ) hδ₀
  refine ⟨min (δ / 2) δ₀, hη, min_le_right _ _, ?_⟩
  have hd : dist (min (δ / 2) δ₀) 0 < δ := by
    rw [Real.dist_eq, sub_zero, abs_of_pos hη]
    exact lt_of_le_of_lt (min_le_left _ _) (half_lt_self hδ)
  have h1 := hδ' hd
  rw [Real.dist_eq] at h1
  linarith [le_abs_self (f (min (δ / 2) δ₀) - f 0)]

/-- **Sharp global Lipschitz constant of RMSNorm with `ε`:** on a nontrivial real inner-product
space, `ν` is `L`-Lipschitz iff `1 / √ε ≤ L`. -/
theorem dw_normVec_global_lipschitz_sharp_iff [Nontrivial E] {D eps : ℝ} (hD : 0 < D)
    (heps : 0 < eps) (L : ℝ) :
    (∀ x y : E, ‖normVec D eps x - normVec D eps y‖ ≤ L * ‖x - y‖) ↔ 1 / Real.sqrt eps ≤ L := by
  have hse : 0 < Real.sqrt eps := Real.sqrt_pos.mpr heps
  constructor
  · intro H
    obtain ⟨v, hv⟩ := exists_ne (0 : E)
    have hu : ‖‖v‖⁻¹ • v‖ = 1 := by
      rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (inv_nonneg.mpr (norm_nonneg v)),
        inv_mul_cancel₀ (norm_ne_zero_iff.mpr hv)]
    have hbound : ∀ t : ℝ, 0 < t → 1 ≤ L * Real.sqrt (eps + t ^ 2 / D) := by
      intro t ht
      have hxn : ‖t • (‖v‖⁻¹ • v)‖ = t := by
        rw [norm_smul, Real.norm_eq_abs, abs_of_pos ht, hu, mul_one]
      have hyn : ‖-(t • (‖v‖⁻¹ • v))‖ = t := by rw [norm_neg, hxn]
      have heq := dw_normVec_eq_on_spheres hD heps (hxn.trans hyn.symm)
      have hs : normScale D eps (t • (‖v‖⁻¹ • v)) = Real.sqrt (eps + t ^ 2 / D) := by
        unfold normScale; rw [hxn]
      have hs' : normScale D eps (-(t • (‖v‖⁻¹ • v))) = Real.sqrt (eps + t ^ 2 / D) := by
        unfold normScale; rw [hyn]
      have hd : ‖t • (‖v‖⁻¹ • v) - -(t • (‖v‖⁻¹ • v))‖ = 2 * t := by
        rw [sub_neg_eq_add, ← two_smul ℝ, norm_smul, hxn, Real.norm_two]
      have H1 := H (t • (‖v‖⁻¹ • v)) (-(t • (‖v‖⁻¹ • v)))
      rw [heq, hs, hs', hd] at H1
      have hσ : 0 < Real.sqrt (eps + t ^ 2 / D) := Real.sqrt_pos.mpr (by positivity)
      rw [div_le_iff₀ (by positivity)] at H1
      nlinarith
    by_contra hlt'
    have hlt := not_le.mp hlt'
    have hL : L * Real.sqrt (eps + (0 : ℝ) ^ 2 / D) < 1 := by
      rw [show eps + (0 : ℝ) ^ 2 / D = eps by ring]
      rwa [lt_div_iff₀ hse] at hlt
    have hcont : ContinuousAt (fun t : ℝ => L * Real.sqrt (eps + t ^ 2 / D)) 0 := by fun_prop
    obtain ⟨η, hη, -, hη'⟩ := exists_pos_lt_of_continuousAt hcont hL one_pos
    exact absurd (hbound η hη) (not_le.mpr hη')
  · intro hL x y
    calc ‖normVec D eps x - normVec D eps y‖ ≤ ‖x - y‖ / Real.sqrt eps :=
          normVec_global_lipschitz hD heps x y
      _ = 1 / Real.sqrt eps * ‖x - y‖ := by ring
      _ ≤ L * ‖x - y‖ := mul_le_mul_of_nonneg_right hL (norm_nonneg _)

/-- **The sharp global Lipschitz constant `1 / √ε` is never attained** for `x ≠ y`. -/
theorem normVec_global_lipschitz_strict {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) {x y : E}
    (hxy : x ≠ y) :
    ‖normVec D eps x - normVec D eps y‖ < ‖x - y‖ / Real.sqrt eps := by
  have hse : 0 < Real.sqrt eps := Real.sqrt_pos.mpr heps
  have hge : ∀ z : E, Real.sqrt eps ≤ normScale D eps z := fun z =>
    Real.sqrt_le_sqrt (le_add_of_nonneg_right (by positivity))
  have hgt : ∀ z : E, z ≠ 0 → Real.sqrt eps < normScale D eps z := fun z hz =>
    Real.sqrt_lt_sqrt heps.le (lt_add_of_pos_right _ (by have := norm_pos_iff.mpr hz; positivity))
  have hsum : 2 * Real.sqrt eps < normScale D eps x + normScale D eps y := by
    rcases eq_or_ne x 0 with rfl | hx
    · linarith [hge (0 : E), hgt y (Ne.symm hxy)]
    · linarith [hgt x hx, hge y]
  have hd : 0 < ‖x - y‖ := norm_pos_iff.mpr (sub_ne_zero.mpr hxy)
  refine (dw_normVec_dunkl_williams hD heps x y).trans_lt ?_
  rw [div_lt_div_iff₀ (by linarith) hse]
  nlinarith

theorem norm_inv_norm_smul_self {h : E} (hh : h ≠ 0) : ‖‖h‖⁻¹ • h‖ = 1 := by
  rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (inv_nonneg.mpr (norm_nonneg h)),
    inv_mul_cancel₀ (norm_ne_zero_iff.mpr hh)]

/-- **Classical Dunkl–Williams inequality (`ε = 0`, Kirk–Smiley constant `2`):**
on every real inner-product space, `‖x / ‖x‖ - y / ‖y‖‖ ≤ 2 ‖x - y‖ / (‖x‖ + ‖y‖)`. -/
theorem dw_unit_projection (x y : E) :
    ‖‖x‖⁻¹ • x - ‖y‖⁻¹ • y‖ ≤ 2 * ‖x - y‖ / (‖x‖ + ‖y‖) := by
  rcases eq_or_ne x 0 with rfl | hx
  · rcases eq_or_ne y 0 with rfl | hy
    · simp
    · simp only [norm_zero, inv_zero, zero_smul, zero_sub, norm_neg, zero_add]
      rw [norm_inv_norm_smul_self hy, mul_div_assoc, div_self (norm_ne_zero_iff.mpr hy)]
      norm_num
  · rcases eq_or_ne y 0 with rfl | hy
    · simp only [norm_zero, inv_zero, zero_smul, sub_zero, add_zero]
      rw [norm_inv_norm_smul_self hx, mul_div_assoc, div_self (norm_ne_zero_iff.mpr hx)]
      norm_num
    · exact dw_core (norm_pos_iff.mpr hx) (norm_pos_iff.mpr hy) x y
        (by rw [mul_comm ‖y‖ ‖x‖, sub_self, mul_zero])

/-- **Equality case of classical Dunkl–Williams:** for nonzero `x, y`, equality holds iff
`‖x‖ = ‖y‖` or `x, y` are antiparallel (`⟪x, y⟫ = -‖x‖ ‖y‖`). -/
theorem dw_unit_projection_eq_iff {x y : E} (hx : x ≠ 0) (hy : y ≠ 0) :
    ‖‖x‖⁻¹ • x - ‖y‖⁻¹ • y‖ = 2 * ‖x - y‖ / (‖x‖ + ‖y‖) ↔
      ‖x‖ = ‖y‖ ∨ inner ℝ x y = -(‖x‖ * ‖y‖) := by
  have hp : 0 < ‖x‖ := norm_pos_iff.mpr hx
  have hq : 0 < ‖y‖ := norm_pos_iff.mpr hy
  have hL : ‖‖x‖⁻¹ • x - ‖y‖⁻¹ • y‖ ^ 2 = 2 - 2 * inner ℝ x y / (‖x‖ * ‖y‖) := by
    rw [norm_sub_sq_real, norm_inv_norm_smul_self hx, norm_inv_norm_smul_self hy,
      real_inner_smul_left, real_inner_smul_right]
    field_simp; ring
  have hdiff : (2 * ‖x - y‖ / (‖x‖ + ‖y‖)) ^ 2 - ‖‖x‖⁻¹ • x - ‖y‖⁻¹ • y‖ ^ 2 =
      2 * (‖x‖ - ‖y‖) ^ 2 * (inner ℝ x y + ‖x‖ * ‖y‖) / (‖x‖ * ‖y‖ * (‖x‖ + ‖y‖) ^ 2) := by
    rw [hL, div_pow, mul_pow, norm_sub_sq_real]; field_simp; ring
  have hden : 0 < ‖x‖ * ‖y‖ * (‖x‖ + ‖y‖) ^ 2 := by positivity
  have hnn : 0 ≤ 2 * ‖x - y‖ / (‖x‖ + ‖y‖) := by positivity
  constructor
  · intro h
    have h0 : 2 * (‖x‖ - ‖y‖) ^ 2 * (inner ℝ x y + ‖x‖ * ‖y‖) /
        (‖x‖ * ‖y‖ * (‖x‖ + ‖y‖) ^ 2) = 0 := by rw [← hdiff, h, sub_self]
    rcases mul_eq_zero.mp ((div_eq_zero_iff.mp h0).resolve_right hden.ne') with h1 | h1
    · left
      have h2 : (‖x‖ - ‖y‖) ^ 2 = 0 := by linarith
      exact sub_eq_zero.mp (pow_eq_zero_iff two_ne_zero |>.mp h2)
    · right; linarith
  · intro h
    have h0 : (2 * ‖x - y‖ / (‖x‖ + ‖y‖)) ^ 2 - ‖‖x‖⁻¹ • x - ‖y‖⁻¹ • y‖ ^ 2 = 0 := by
      rw [hdiff]
      rcases h with h | h
      · rw [h, sub_self]; simp
      · rw [h, neg_add_cancel, mul_zero, zero_div]
    exact (pow_left_inj₀ (norm_nonneg _) hnn two_ne_zero).mp (by linarith)

/-- **Unit-sphere pre-RMSNorm residual step:** blocks need only be `L`-Lipschitz and `B`-close
on the unit sphere `‖u‖ = 1`, giving sharp damping `2 L / (‖h‖ + ‖h'‖)`. -/
theorem prenorm_residual_step_sphere (F_full F_kept : E → E) {L B : ℝ} (hL : 0 ≤ L)
    (hLip : ∀ u u' : E, ‖u‖ = 1 → ‖u'‖ = 1 → ‖F_kept u' - F_kept u‖ ≤ L * ‖u' - u‖)
    (hPrune : ∀ u : E, ‖u‖ = 1 → ‖F_kept u - F_full u‖ ≤ B) {h h' : E} (hh : h ≠ 0)
    (hh' : h' ≠ 0) :
    ‖(h' + F_kept (‖h'‖⁻¹ • h')) - (h + F_full (‖h‖⁻¹ • h))‖ ≤
      (1 + 2 * L / (‖h‖ + ‖h'‖)) * ‖h' - h‖ + B := by
  have hsplit : (h' + F_kept (‖h'‖⁻¹ • h')) - (h + F_full (‖h‖⁻¹ • h)) =
      ((h' - h) + (F_kept (‖h‖⁻¹ • h) - F_full (‖h‖⁻¹ • h))) +
        (F_kept (‖h'‖⁻¹ • h') - F_kept (‖h‖⁻¹ • h)) := by abel
  have h1 := hPrune _ (norm_inv_norm_smul_self hh)
  have h2 := (hLip _ _ (norm_inv_norm_smul_self hh) (norm_inv_norm_smul_self hh')).trans
    (mul_le_mul_of_nonneg_left (dw_unit_projection h' h) hL)
  have h3 := norm_add_le (h' - h) (F_kept (‖h‖⁻¹ • h) - F_full (‖h‖⁻¹ • h))
  have h4 : (1 + 2 * L / (‖h‖ + ‖h'‖)) * ‖h' - h‖ + B =
      ‖h' - h‖ + B + L * (2 * ‖h' - h‖ / (‖h'‖ + ‖h‖)) := by rw [add_comm ‖h'‖ ‖h‖]; ring
  rw [hsplit]
  linarith [norm_add_le ((h' - h) + (F_kept (‖h‖⁻¹ • h) - F_full (‖h‖⁻¹ • h)))
    (F_kept (‖h'‖⁻¹ • h') - F_kept (‖h‖⁻¹ • h))]

/-- **Discrete Grönwall inequality (exponential form):**
`e_{l+1} ≤ (1 + c_l) e_l + B_l` implies `e_N ≤ exp(∑ c_l) * (e_0 + ∑ B_l)`. -/
theorem discrete_gronwall_exp (N : ℕ) (e c B : ℕ → ℝ) (hc : ∀ l < N, 0 ≤ c l)
    (hB : ∀ l < N, 0 ≤ B l) (he0 : 0 ≤ e 0)
    (hstep : ∀ l < N, e (l + 1) ≤ (1 + c l) * e l + B l) :
    e N ≤ Real.exp (∑ l ∈ range N, c l) * (e 0 + ∑ l ∈ range N, B l) := by
  have key : ∀ n, n ≤ N →
      e n ≤ Real.exp (∑ l ∈ range n, c l) * (e 0 + ∑ l ∈ range n, B l) := by
    intro n
    induction n with
    | zero => intro _; simp
    | succ n ih =>
      intro hn
      have hnN : n < N := hn
      have ih' := ih hnN.le
      have hS : 0 ≤ e 0 + ∑ l ∈ range n, B l :=
        add_nonneg he0 (sum_nonneg fun l hl => hB l (lt_trans (mem_range.mp hl) hnN))
      have hC : 0 ≤ ∑ l ∈ range n, c l :=
        sum_nonneg fun l hl => hc l (lt_trans (mem_range.mp hl) hnN)
      have hcn := hc n hnN
      have hBn := hB n hnN
      have hexp1 : 1 + c n ≤ Real.exp (c n) := by linarith [Real.add_one_le_exp (c n)]
      have hX : 0 ≤ Real.exp (∑ l ∈ range n, c l) * (e 0 + ∑ l ∈ range n, B l) :=
        mul_nonneg (Real.exp_pos _).le hS
      have h1 := mul_le_mul_of_nonneg_left ih' (show 0 ≤ 1 + c n by linarith)
      have h2 := mul_le_mul_of_nonneg_right hexp1 hX
      have hone : 1 ≤ Real.exp (∑ l ∈ range n, c l) * Real.exp (c n) := by
        rw [← Real.exp_add]; exact Real.one_le_exp (by linarith)
      have h3 := mul_le_mul_of_nonneg_right hone hBn
      rw [sum_range_succ, sum_range_succ, Real.exp_add]
      nlinarith [hstep n hnN]
  exact key N le_rfl

theorem geometric_inverse_sum_le {q : ℝ} (hq : 1 < q) (N : ℕ) :
    ∑ l ∈ range N, (q ^ l)⁻¹ ≤ q / (q - 1) := by
  have hq0 : 0 < q := by linarith
  have h := geom_sum_Ico_le_of_lt_one (m := 0) (n := N) (inv_nonneg.mpr hq0.le)
    (inv_lt_one_of_one_lt₀ hq)
  rw [← range_eq_Ico, pow_zero] at h
  calc ∑ l ∈ range N, (q ^ l)⁻¹ = ∑ l ∈ range N, q⁻¹ ^ l := by simp only [inv_pow]
    _ ≤ 1 / (1 - q⁻¹) := h
    _ = q / (q - 1) := by field_simp

theorem prenorm_stack_damping_sphere (N : ℕ) (h h' : ℕ → E) (F_full F_kept : ℕ → E → E)
    (L B : ℕ → ℝ) (hL : ∀ l, 0 ≤ L l)
    (hLip : ∀ l (u u' : E), ‖u‖ = 1 → ‖u'‖ = 1 → ‖F_kept l u' - F_kept l u‖ ≤ L l * ‖u' - u‖)
    (hPrune : ∀ l (u : E), ‖u‖ = 1 → ‖F_kept l u - F_full l u‖ ≤ B l)
    (hrun : ∀ l, h (l + 1) = h l + F_full l (‖h l‖⁻¹ • h l))
    (hrun' : ∀ l, h' (l + 1) = h' l + F_kept l (‖h' l‖⁻¹ • h' l))
    (hne : ∀ l < N, h l ≠ 0) (hne' : ∀ l < N, h' l ≠ 0) :
    ‖h' N - h N‖ ≤ Real.exp (∑ l ∈ range N, 2 * L l / (‖h l‖ + ‖h' l‖)) *
      (‖h' 0 - h 0‖ + ∑ l ∈ range N, B l) := by
  refine discrete_gronwall_exp N (fun l => ‖h' l - h l‖) (fun l => 2 * L l / (‖h l‖ + ‖h' l‖)) B
    (fun l _ => div_nonneg (by linarith [hL l]) (by positivity))
    (fun l hl => le_trans (norm_nonneg _) (hPrune l _ (norm_inv_norm_smul_self (hne l hl))))
    (norm_nonneg _) (fun l hl => ?_)
  rw [hrun l, hrun' l]
  exact prenorm_residual_step_sphere (F_full l) (F_kept l) (hL l) (hLip l) (hPrune l)
    (hne l hl) (hne' l hl)

/-- **Depth-uniform pre-norm damping under geometric residual growth `‖h_l‖ ≥ ρ₀ q^l` (`q > 1`).** -/
theorem prenorm_stack_damping_geometric (N : ℕ) (h h' : ℕ → E) (F_full F_kept : ℕ → E → E)
    (L B : ℕ → ℝ) (hL : ∀ l, 0 ≤ L l)
    (hLip : ∀ l (u u' : E), ‖u‖ = 1 → ‖u'‖ = 1 → ‖F_kept l u' - F_kept l u‖ ≤ L l * ‖u' - u‖)
    (hPrune : ∀ l (u : E), ‖u‖ = 1 → ‖F_kept l u - F_full l u‖ ≤ B l)
    (hrun : ∀ l, h (l + 1) = h l + F_full l (‖h l‖⁻¹ • h l))
    (hrun' : ∀ l, h' (l + 1) = h' l + F_kept l (‖h' l‖⁻¹ • h' l))
    (hne' : ∀ l < N, h' l ≠ 0) {Lmax ρ₀ q : ℝ} (hLmax0 : 0 ≤ Lmax) (hLmax : ∀ l, L l ≤ Lmax)
    (hρ₀ : 0 < ρ₀) (hq : 1 < q) (hgrow : ∀ l < N, ρ₀ * q ^ l ≤ ‖h l‖) :
    ‖h' N - h N‖ ≤ Real.exp (2 * Lmax / ρ₀ * (q / (q - 1))) *
      (‖h' 0 - h 0‖ + ∑ l ∈ range N, B l) := by
  have hq0 : 0 < q := by linarith
  have hpos : ∀ l < N, 0 < ‖h l‖ := fun l hl => lt_of_lt_of_le (by positivity) (hgrow l hl)
  have hne : ∀ l < N, h l ≠ 0 := fun l hl => norm_pos_iff.mp (hpos l hl)
  have hmain := prenorm_stack_damping_sphere N h h' F_full F_kept L B hL hLip hPrune hrun hrun'
    hne hne'
  have hBsum : 0 ≤ ‖h' 0 - h 0‖ + ∑ l ∈ range N, B l := add_nonneg (norm_nonneg _)
    (sum_nonneg fun l hl => le_trans (norm_nonneg _)
      (hPrune l _ (norm_inv_norm_smul_self (hne l (mem_range.mp hl)))))
  have hsum : ∑ l ∈ range N, 2 * L l / (‖h l‖ + ‖h' l‖) ≤ 2 * Lmax / ρ₀ * (q / (q - 1)) := by
    calc ∑ l ∈ range N, 2 * L l / (‖h l‖ + ‖h' l‖)
        ≤ ∑ l ∈ range N, 2 * Lmax / ρ₀ * (q ^ l)⁻¹ := by
          refine sum_le_sum fun l hl => ?_
          have hl' := mem_range.mp hl
          rw [show 2 * Lmax / ρ₀ * (q ^ l)⁻¹ = 2 * Lmax / (ρ₀ * q ^ l) by field_simp]
          exact div_le_div₀ (by positivity) (by linarith [hLmax l]) (by positivity)
            (le_trans (hgrow l hl') (le_add_of_nonneg_right (norm_nonneg _)))
      _ = 2 * Lmax / ρ₀ * ∑ l ∈ range N, (q ^ l)⁻¹ := by rw [mul_sum]
      _ ≤ 2 * Lmax / ρ₀ * (q / (q - 1)) :=
          mul_le_mul_of_nonneg_left (geometric_inverse_sum_le hq N) (by positivity)
  exact hmain.trans (mul_le_mul_of_nonneg_right (Real.exp_le_exp.mpr hsum) hBsum)

theorem normVec_norm_le_sqrt {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x : E) :
    ‖normVec D eps x‖ ≤ Real.sqrt D := by
  rw [← Real.sqrt_sq (norm_nonneg (normVec D eps x))]
  exact Real.sqrt_le_sqrt (normVec_norm_sq_lt_D hD heps x).le

/-- **ε-regularized pre-RMSNorm residual step:** blocks need hypotheses only on `‖u‖ ≤ √D`. -/
theorem prenorm_eps_residual_step {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (F_full F_kept : E → E) {L B : ℝ} (hL : 0 ≤ L)
    (hLip : ∀ u u' : E, ‖u‖ ≤ Real.sqrt D → ‖u'‖ ≤ Real.sqrt D →
      ‖F_kept u' - F_kept u‖ ≤ L * ‖u' - u‖)
    (hPrune : ∀ u : E, ‖u‖ ≤ Real.sqrt D → ‖F_kept u - F_full u‖ ≤ B) (h h' : E) :
    ‖(h' + F_kept (normVec D eps h')) - (h + F_full (normVec D eps h))‖ ≤
      (1 + 2 * L / (normScale D eps h + normScale D eps h')) * ‖h' - h‖ + B := by
  have hsplit : (h' + F_kept (normVec D eps h')) - (h + F_full (normVec D eps h)) =
      ((h' - h) + (F_kept (normVec D eps h) - F_full (normVec D eps h))) +
        (F_kept (normVec D eps h') - F_kept (normVec D eps h)) := by abel
  have h1 := hPrune _ (normVec_norm_le_sqrt hD heps h)
  have h2 := (hLip _ _ (normVec_norm_le_sqrt hD heps h) (normVec_norm_le_sqrt hD heps h')).trans
    (mul_le_mul_of_nonneg_left (dw_normVec_dunkl_williams hD heps h' h) hL)
  have h3 := norm_add_le (h' - h) (F_kept (normVec D eps h) - F_full (normVec D eps h))
  have h4 : (1 + 2 * L / (normScale D eps h + normScale D eps h')) * ‖h' - h‖ + B =
      ‖h' - h‖ + B + L * (2 * ‖h' - h‖ / (normScale D eps h' + normScale D eps h)) := by
    rw [add_comm (normScale D eps h') (normScale D eps h)]; ring
  rw [hsplit]
  linarith [norm_add_le ((h' - h) + (F_kept (normVec D eps h) - F_full (normVec D eps h)))
    (F_kept (normVec D eps h') - F_kept (normVec D eps h))]

/-- **ε-regularized pre-RMSNorm stack damping law** (no nonvanishing state hypothesis required). -/
theorem prenorm_eps_stack_damping {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (N : ℕ)
    (h h' : ℕ → E) (F_full F_kept : ℕ → E → E) (L B : ℕ → ℝ) (hL : ∀ l, 0 ≤ L l)
    (hLip : ∀ l (u u' : E), ‖u‖ ≤ Real.sqrt D → ‖u'‖ ≤ Real.sqrt D →
      ‖F_kept l u' - F_kept l u‖ ≤ L l * ‖u' - u‖)
    (hPrune : ∀ l (u : E), ‖u‖ ≤ Real.sqrt D → ‖F_kept l u - F_full l u‖ ≤ B l)
    (hrun : ∀ l, h (l + 1) = h l + F_full l (normVec D eps (h l)))
    (hrun' : ∀ l, h' (l + 1) = h' l + F_kept l (normVec D eps (h' l))) :
    ‖h' N - h N‖ ≤
      Real.exp (∑ l ∈ range N, 2 * L l / (normScale D eps (h l) + normScale D eps (h' l))) *
        (‖h' 0 - h 0‖ + ∑ l ∈ range N, B l) := by
  refine discrete_gronwall_exp N (fun l => ‖h' l - h l‖)
    (fun l => 2 * L l / (normScale D eps (h l) + normScale D eps (h' l))) B
    (fun l _ => div_nonneg (by linarith [hL l])
      (add_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)))
    (fun l _ => le_trans (norm_nonneg _) (hPrune l 0 (by rw [norm_zero]; exact Real.sqrt_nonneg _)))
    (norm_nonneg _) (fun l _ => ?_)
  rw [hrun l, hrun' l]
  exact prenorm_eps_residual_step hD heps (F_full l) (F_kept l) (hL l) (hLip l) (hPrune l) _ _

/-! ### SwiGLU Unit-Sphere Non-Vacuity & Multi-Layer Pruning Instantiation -/

section SwiGLUNonVacuity

/-- Real SiLU activation `z / (1 + exp(-z))`. -/
noncomputable def siluReal (z : ℝ) : ℝ :=
  z / (1 + Real.exp (-z))

/-- Single SwiGLU neuron write `silu(⟪w, x⟫) * ⟪u, x⟫ • d`. -/
noncomputable def swigluWrite (w u d x : E) : E :=
  (siluReal (inner ℝ w x) * inner ℝ u x) • d

private theorem siluReal_abs_le_abs (z : ℝ) : |siluReal z| ≤ |z| := by
  unfold siluReal
  have hexp : 0 < Real.exp (-z) := Real.exp_pos (-z)
  have hden_pos : 0 < 1 + Real.exp (-z) := by linarith
  rw [abs_div, abs_of_pos hden_pos, div_le_iff₀ hden_pos]
  nlinarith [abs_nonneg z]

private theorem siluReal_antipodal_sub (z : ℝ) : siluReal z - siluReal (-z) = z := by
  unfold siluReal
  rw [neg_neg]
  have h1 : 0 < 1 + Real.exp (-z) := by linarith [Real.exp_pos (-z)]
  have h2 : 0 < 1 + Real.exp z := by linarith [Real.exp_pos z]
  have hexp_mul : Real.exp (-z) * Real.exp z = 1 := by
    rw [← Real.exp_add, neg_add_cancel, Real.exp_zero]
  field_simp [h1.ne', h2.ne']
  linear_combination -z * hexp_mul

private lemma siluReal_sub_bounds_nonneg {a b : ℝ} (hb0 : 0 ≤ b) (hba : b ≤ a) :
    0 ≤ siluReal a - siluReal b ∧ siluReal a - siluReal b ≤ 2 * (a - b) := by
  unfold siluReal
  set ea := Real.exp (-a)
  set eb := Real.exp (-b)
  have hea_pos : 0 < ea := Real.exp_pos (-a)
  have heb_pos : 0 < eb := Real.exp_pos (-b)
  have hda_pos : 0 < 1 + ea := by linarith
  have hdb_pos : 0 < 1 + eb := by linarith
  have hsplit : a / (1 + ea) - b / (1 + eb) =
      (a - b) / (1 + ea) + b * (eb - ea) / ((1 + ea) * (1 + eb)) := by
    field_simp [hda_pos.ne', hdb_pos.ne']; ring
  rw [hsplit]
  have hea_le_eb : ea ≤ eb := Real.exp_le_exp.mpr (by linarith)
  have hterm1_nn : 0 ≤ (a - b) / (1 + ea) := div_nonneg (by linarith) hda_pos.le
  have hterm2_nn : 0 ≤ b * (eb - ea) / ((1 + ea) * (1 + eb)) :=
    div_nonneg (mul_nonneg hb0 (by linarith)) (mul_pos hda_pos hdb_pos).le
  refine ⟨by linarith, ?_⟩
  have hterm1_le : (a - b) / (1 + ea) ≤ a - b := by rw [div_le_iff₀ hda_pos]; nlinarith
  have hexp_diff : eb - ea ≤ eb * (a - b) := by
    have hmul : ea = eb * Real.exp (-(a - b)) := by
      dsimp [ea, eb]; rw [← Real.exp_add]; congr 1; ring
    have h1 : 1 - (a - b) ≤ Real.exp (-(a - b)) := by linarith [Real.add_one_le_exp (-(a - b))]
    rw [hmul]; nlinarith
  have hbeb_le : b * eb ≤ (1 + ea) * (1 + eb) := by
    have hb_le_expb : b ≤ Real.exp b := by linarith [Real.add_one_le_exp b]
    have hprod1 : Real.exp b * eb = 1 := by
      dsimp [eb]; rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
    have hbeb_le_one : b * eb ≤ 1 := by nlinarith
    nlinarith
  have hterm2_le : b * (eb - ea) / ((1 + ea) * (1 + eb)) ≤ a - b := by
    rw [div_le_iff₀ (mul_pos hda_pos hdb_pos)]
    have hstep1 : b * (eb - ea) ≤ (b * eb) * (a - b) := by nlinarith
    have hstep2 : (b * eb) * (a - b) ≤ ((1 + ea) * (1 + eb)) * (a - b) :=
      mul_le_mul_of_nonneg_right hbeb_le (by linarith)
    linarith
  linarith

private theorem siluReal_global_two_lipschitz (a b : ℝ) :
    |siluReal a - siluReal b| ≤ 2 * |a - b| := by
  have hord : ∀ {x y : ℝ}, y ≤ x → |siluReal x - siluReal y| ≤ 2 * (x - y) := fun {x y} hyx => by
    rcases le_or_gt 0 y with hy0 | hy_neg
    · have hbnd := siluReal_sub_bounds_nonneg hy0 hyx
      rw [abs_of_nonneg hbnd.1]; exact hbnd.2
    · rcases le_or_gt x 0 with hx0 | hx_pos
      · have hbnd := siluReal_sub_bounds_nonneg (a := -y) (b := -x) (by linarith) (by linarith)
        have hx_anti := siluReal_antipodal_sub (-x)
        have hy_anti := siluReal_antipodal_sub (-y)
        rw [neg_neg] at hx_anti hy_anti
        have hrew : siluReal x - siluReal y = (x - y) - (siluReal (-y) - siluReal (-x)) := by
          linarith
        rw [hrew, abs_le]; constructor <;> linarith [hbnd.1, hbnd.2]
      · have hx_abs := siluReal_abs_le_abs x
        have hy_abs := siluReal_abs_le_abs y
        rw [abs_of_pos hx_pos] at hx_abs
        rw [abs_of_neg hy_neg] at hy_abs
        calc |siluReal x - siluReal y| ≤ |siluReal x| + |siluReal y| := abs_sub _ _
          _ ≤ x + (-y) := add_le_add hx_abs hy_abs
          _ ≤ 2 * (x - y) := by linarith
  rcases le_total b a with hba | hab
  · simpa [abs_of_nonneg (sub_nonneg.mpr hba)] using hord hba
  · rw [abs_sub_comm, abs_sub_comm a b]
    simpa [abs_of_nonneg (sub_nonneg.mpr hab)] using hord hab

private theorem siluReal_ge_half {t : ℝ} (ht : 0 ≤ t) : t / 2 ≤ siluReal t := by
  unfold siluReal
  have h1 : Real.exp (-t) ≤ 1 := Real.exp_le_one_iff.mpr (by linarith)
  exact div_le_div_of_nonneg_left ht (by positivity) (by linarith)

theorem swiglu_ball_lipschitz (w u d : E) {R : ℝ} {x x' : E} (hx : ‖x‖ ≤ R) (hx' : ‖x'‖ ≤ R) :
    ‖swigluWrite w u d x' - swigluWrite w u d x‖ ≤ 3 * R * (‖w‖ * ‖u‖ * ‖d‖) * ‖x' - x‖ := by
  have hR : 0 ≤ R := (norm_nonneg x).trans hx
  unfold swigluWrite
  rw [← sub_smul, norm_smul, Real.norm_eq_abs]
  have h1 : |siluReal (inner ℝ w x')| ≤ ‖w‖ * R := (siluReal_abs_le_abs _).trans
    ((abs_real_inner_le_norm w x').trans (mul_le_mul_of_nonneg_left hx' (norm_nonneg w)))
  have h2 : |inner ℝ u x' - inner ℝ u x| ≤ ‖u‖ * ‖x' - x‖ := by
    rw [← inner_sub_right]; exact abs_real_inner_le_norm u (x' - x)
  have h3 : |siluReal (inner ℝ w x') - siluReal (inner ℝ w x)| ≤ 2 * (‖w‖ * ‖x' - x‖) :=
    (siluReal_global_two_lipschitz _ _).trans (mul_le_mul_of_nonneg_left
      (by rw [← inner_sub_right]; exact abs_real_inner_le_norm w (x' - x)) two_pos.le)
  have h4 : |inner ℝ u x| ≤ ‖u‖ * R :=
    (abs_real_inner_le_norm u x).trans (mul_le_mul_of_nonneg_left hx (norm_nonneg u))
  have hsplit : siluReal (inner ℝ w x') * inner ℝ u x' - siluReal (inner ℝ w x) * inner ℝ u x =
      siluReal (inner ℝ w x') * (inner ℝ u x' - inner ℝ u x) +
        (siluReal (inner ℝ w x') - siluReal (inner ℝ w x)) * inner ℝ u x := by ring
  have hb : |siluReal (inner ℝ w x') * inner ℝ u x' - siluReal (inner ℝ w x) * inner ℝ u x| ≤
      3 * R * (‖w‖ * ‖u‖) * ‖x' - x‖ := by
    rw [hsplit]
    refine (abs_add_le _ _).trans ?_
    rw [abs_mul, abs_mul]
    have h5 := mul_le_mul h1 h2 (abs_nonneg _) (mul_nonneg (norm_nonneg w) hR)
    have h6 := mul_le_mul h3 h4 (abs_nonneg _) (by positivity)
    linarith
  calc |siluReal (inner ℝ w x') * inner ℝ u x' - siluReal (inner ℝ w x) * inner ℝ u x| * ‖d‖
      ≤ 3 * R * (‖w‖ * ‖u‖) * ‖x' - x‖ * ‖d‖ := mul_le_mul_of_nonneg_right hb (norm_nonneg d)
    _ = 3 * R * (‖w‖ * ‖u‖ * ‖d‖) * ‖x' - x‖ := by ring

theorem swiglu_ball_bound (w u d : E) {R : ℝ} {x : E} (hx : ‖x‖ ≤ R) :
    ‖swigluWrite w u d x‖ ≤ R ^ 2 * (‖w‖ * ‖u‖ * ‖d‖) := by
  have hR : 0 ≤ R := (norm_nonneg x).trans hx
  unfold swigluWrite
  rw [norm_smul, Real.norm_eq_abs, abs_mul]
  have h1 : |siluReal (inner ℝ w x)| ≤ ‖w‖ * R := (siluReal_abs_le_abs _).trans
    ((abs_real_inner_le_norm w x).trans (mul_le_mul_of_nonneg_left hx (norm_nonneg w)))
  have h4 : |inner ℝ u x| ≤ ‖u‖ * R :=
    (abs_real_inner_le_norm u x).trans (mul_le_mul_of_nonneg_left hx (norm_nonneg u))
  calc |siluReal (inner ℝ w x)| * |inner ℝ u x| * ‖d‖ ≤ (‖w‖ * R) * (‖u‖ * R) * ‖d‖ :=
        mul_le_mul_of_nonneg_right (mul_le_mul h1 h4 (abs_nonneg _)
          (mul_nonneg (norm_nonneg w) hR)) (norm_nonneg d)
    _ = R ^ 2 * (‖w‖ * ‖u‖ * ‖d‖) := by ring

theorem swiglu_mlp_ball_lipschitz {J : Type*} (s : Finset J) (w u d : J → E) {R : ℝ} {x x' : E}
    (hx : ‖x‖ ≤ R) (hx' : ‖x'‖ ≤ R) :
    ‖∑ j ∈ s, swigluWrite (w j) (u j) (d j) x' - ∑ j ∈ s, swigluWrite (w j) (u j) (d j) x‖ ≤
      3 * R * (∑ j ∈ s, ‖w j‖ * ‖u j‖ * ‖d j‖) * ‖x' - x‖ := by
  rw [← sum_sub_distrib, mul_sum, sum_mul]
  exact (norm_sum_le _ _).trans
    (sum_le_sum fun j _ => swiglu_ball_lipschitz (w j) (u j) (d j) hx hx')

theorem swiglu_mlp_ball_bound {J : Type*} (s : Finset J) (w u d : J → E) {R : ℝ} {x : E}
    (hx : ‖x‖ ≤ R) :
    ‖∑ j ∈ s, swigluWrite (w j) (u j) (d j) x‖ ≤ R ^ 2 * ∑ j ∈ s, ‖w j‖ * ‖u j‖ * ‖d j‖ := by
  rw [mul_sum]
  exact (norm_sum_le _ _).trans (sum_le_sum fun j _ => swiglu_ball_bound (w j) (u j) (d j) hx)

/-- **SwiGLU unit-sphere non-vacuity vs. global impossibility:** a unit SwiGLU neuron is
`3`-Lipschitz and bounded by `1` on the unit sphere, yet is neither globally Lipschitz nor
globally bounded on `E`. -/
theorem swiglu_unit_sphere_hypotheses_nonvacuous (w u d : E) (hw : ‖w‖ = 1) (hu : ‖u‖ = 1)
    (hd : ‖d‖ = 1) :
    (∀ x x' : E, ‖x‖ = 1 → ‖x'‖ = 1 →
      ‖swigluWrite w u d x' - swigluWrite w u d x‖ ≤ 3 * ‖x' - x‖) ∧
    (∀ x : E, ‖x‖ = 1 → ‖(0 : E) - swigluWrite w u d x‖ ≤ 1) ∧
    (¬ ∃ L : ℝ, ∀ x x' : E, ‖swigluWrite w u d x' - swigluWrite w u d x‖ ≤ L * ‖x' - x‖) ∧
    (¬ ∃ B : ℝ, ∀ x : E, ‖(0 : E) - swigluWrite w u d x‖ ≤ B) := by
  have hzero : swigluWrite w u d 0 = 0 := by
    unfold swigluWrite; rw [inner_zero_right, inner_zero_right, mul_zero, zero_smul]
  have hray : ∀ t : ℝ, swigluWrite w u d (t • w) = (siluReal t * (t * inner ℝ u w)) • d := fun t => by
    unfold swigluWrite
    rw [real_inner_smul_right, real_inner_smul_right, real_inner_self_eq_norm_sq, hw, one_pow, mul_one]
  have hshift : inner ℝ u w = 0 → ∀ t : ℝ, swigluWrite w u d (t • w + u) = siluReal t • d := fun hc t => by
    have hc' : inner ℝ w u = 0 := by rw [real_inner_comm]; exact hc
    unfold swigluWrite
    rw [inner_add_right, inner_add_right, real_inner_smul_right, real_inner_smul_right,
      real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq, hw, hu, hc, hc']
    norm_num
  refine ⟨fun x x' hx hx' => ?_, fun x hx => ?_, ?_, ?_⟩
  · simpa [hw, hu, hd] using swiglu_ball_lipschitz w u d hx.le hx'.le
  · simpa [hw, hu, hd] using swiglu_ball_bound w u d hx.le
  · rintro ⟨L, hL⟩
    by_cases hc : inner ℝ u w = 0
    · have h1 := hL ((2 * (|L| + 1)) • w) ((2 * (|L| + 1)) • w + u)
      rw [hshift hc, hray, hc, mul_zero, mul_zero, zero_smul,
        sub_zero, add_sub_cancel_left, hu, mul_one, norm_smul, hd, mul_one, Real.norm_eq_abs] at h1
      have h2 := siluReal_ge_half (show (0 : ℝ) ≤ 2 * (|L| + 1) by positivity)
      linarith [le_abs_self (siluReal (2 * (|L| + 1))), le_abs_self L]
    · have hc0 : 0 < |inner ℝ u w| := abs_pos.mpr hc
      set t : ℝ := 2 * (|L| + 1) / |inner ℝ u w| with ht_def
      have ht : 0 < t := by positivity
      have htc : t * |inner ℝ u w| = 2 * (|L| + 1) := by rw [ht_def]; field_simp
      have h1 := hL 0 (t • w)
      have hs := siluReal_ge_half ht.le
      have hspos : 0 < siluReal t := lt_of_lt_of_le (by positivity) hs
      rw [hray, hzero, sub_zero, sub_zero, norm_smul, norm_smul, hd, hw,
        mul_one, mul_one, Real.norm_eq_abs, Real.norm_eq_abs, abs_mul, abs_mul, abs_of_pos hspos,
        abs_of_pos ht] at h1
      have h3 := mul_le_mul_of_nonneg_right hs (mul_nonneg ht.le (abs_nonneg (inner ℝ u w)))
      nlinarith [le_abs_self L]
  · rintro ⟨B, hB⟩
    by_cases hc : inner ℝ u w = 0
    · have h1 := hB ((2 * (|B| + 1)) • w + u)
      rw [hshift hc, zero_sub, norm_neg, norm_smul, hd, mul_one, Real.norm_eq_abs] at h1
      have h2 := siluReal_ge_half (show (0 : ℝ) ≤ 2 * (|B| + 1) by positivity)
      linarith [le_abs_self (siluReal (2 * (|B| + 1))), le_abs_self B]
    · have hc0 : 0 < |inner ℝ u w| := abs_pos.mpr hc
      set t : ℝ := 2 * (|B| + 1) / |inner ℝ u w| + 1 with ht_def
      have ht : 1 ≤ t := by
        rw [ht_def]; linarith [show 0 ≤ 2 * (|B| + 1) / |inner ℝ u w| by positivity]
      have htc : t * |inner ℝ u w| = 2 * (|B| + 1) + |inner ℝ u w| := by rw [ht_def]; field_simp
      have h1 := hB (t • w)
      have hs := siluReal_ge_half (show 0 ≤ t by linarith)
      have hspos : 0 < siluReal t := lt_of_lt_of_le (by linarith) hs
      rw [hray, zero_sub, norm_neg, norm_smul, hd, mul_one, Real.norm_eq_abs,
        abs_mul, abs_mul, abs_of_pos hspos, abs_of_pos (by linarith : (0 : ℝ) < t)] at h1
      have h3 := mul_le_mul_of_nonneg_right hs (mul_nonneg (by linarith : (0 : ℝ) ≤ t)
        (abs_nonneg (inner ℝ u w)))
      nlinarith [le_abs_self B, mul_le_mul_of_nonneg_right ht (abs_nonneg (inner ℝ u w))]

/-- **Certified data-free multi-layer pruning of a pre-RMSNorm SwiGLU stack (`ε > 0`).** -/
theorem prenorm_eps_swiglu_stack_damping {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) {J : Type*}
    (N : ℕ) (s P : ℕ → Finset J) (w u d : ℕ → J → E) (h h' : ℕ → E)
    (hrun : ∀ l, h (l + 1) = h l +
      (∑ j ∈ s l, swigluWrite (w l j) (u l j) (d l j) (normVec D eps (h l)) +
        ∑ j ∈ P l, swigluWrite (w l j) (u l j) (d l j) (normVec D eps (h l))))
    (hrun' : ∀ l, h' (l + 1) = h' l +
      ∑ j ∈ s l, swigluWrite (w l j) (u l j) (d l j) (normVec D eps (h' l))) :
    ‖h' N - h N‖ ≤
      Real.exp (∑ l ∈ range N, 2 * (3 * Real.sqrt D * ∑ j ∈ s l, ‖w l j‖ * ‖u l j‖ * ‖d l j‖) /
          (normScale D eps (h l) + normScale D eps (h' l))) *
        (‖h' 0 - h 0‖ + ∑ l ∈ range N, D * ∑ j ∈ P l, ‖w l j‖ * ‖u l j‖ * ‖d l j‖) := by
  refine prenorm_eps_stack_damping hD heps N h h'
    (fun l x => ∑ j ∈ s l, swigluWrite (w l j) (u l j) (d l j) x +
      ∑ j ∈ P l, swigluWrite (w l j) (u l j) (d l j) x)
    (fun l x => ∑ j ∈ s l, swigluWrite (w l j) (u l j) (d l j) x)
    (fun l => 3 * Real.sqrt D * ∑ j ∈ s l, ‖w l j‖ * ‖u l j‖ * ‖d l j‖)
    (fun l => D * ∑ j ∈ P l, ‖w l j‖ * ‖u l j‖ * ‖d l j‖) (fun l => by positivity)
    (fun l v v' hv hv' => swiglu_mlp_ball_lipschitz (s l) (w l) (u l) (d l) hv hv')
    (fun l v hv => ?_) hrun hrun'
  show ‖∑ j ∈ s l, swigluWrite (w l j) (u l j) (d l j) v -
    (∑ j ∈ s l, swigluWrite (w l j) (u l j) (d l j) v +
      ∑ j ∈ P l, swigluWrite (w l j) (u l j) (d l j) v)‖ ≤ _
  rw [sub_add_cancel_left, norm_neg]
  have h1 := swiglu_mlp_ball_bound (P l) (w l) (u l) (d l) hv
  rwa [Real.sq_sqrt hD.le] at h1

end SwiGLUNonVacuity

/-! ### Ball-Wise Lipschitz Dimension Dichotomy & Dunkl–Williams Funnel Screen -/

section BallLipschitzDichotomyAndDWFunnel

theorem normVec_ball_two_point_le {D eps r : ℝ} (hD : 0 < D) (heps : 0 < eps) {x₀ x y : E}
    (hx : ‖x - x₀‖ ≤ r) (hy : ‖y - x₀‖ ≤ r) :
    ‖normVec D eps x - normVec D eps y‖ ≤ ‖x - y‖ / sigmaMin D eps ‖x₀‖ r := by
  have hm := sigmaMin_pos hD heps ‖x₀‖ r
  have hsx := (sigmaMin_le_min_normScale eps hD hx).trans (min_le_left _ _)
  have hsy := (sigmaMin_le_min_normScale eps hD hy).trans (min_le_left _ _)
  refine (dw_normVec_dunkl_williams hD heps x y).trans ?_
  rw [div_le_div_iff₀ (by linarith) hm]
  nlinarith [mul_le_mul_of_nonneg_left (add_le_add hsx hsy) (norm_nonneg (x - y))]

private theorem orthonormal_pair_norm_sq {e w : E} (he : ‖e‖ = 1) (hw : ‖w‖ = 1)
    (hew : inner ℝ e w = 0) (a b : ℝ) : ‖a • e + b • w‖ ^ 2 = a ^ 2 + b ^ 2 := by
  rw [norm_add_sq_real, norm_smul, norm_smul, real_inner_smul_left, real_inner_smul_right, hew,
    he, hw, Real.norm_eq_abs, Real.norm_eq_abs, mul_pow, mul_pow, sq_abs, sq_abs]; ring

theorem normVec_tangential_pair {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) {p w : E}
    (hw : ‖w‖ = 1) (hwp : inner ℝ w p = 0) (η : ℝ) :
    ‖normVec D eps (p + η • w) - normVec D eps (p - η • w)‖ =
      2 * |η| / Real.sqrt (eps + (‖p‖ ^ 2 + η ^ 2) / D) := by
  have hpw : inner ℝ p w = 0 := by rw [real_inner_comm]; exact hwp
  have hn : ∀ s : ℝ, ‖p + s • w‖ ^ 2 = ‖p‖ ^ 2 + s ^ 2 := fun s => by
    rw [norm_add_sq_real, real_inner_smul_right, hpw, norm_smul, hw, Real.norm_eq_abs, mul_one,
      sq_abs]; ring
  have hσ : 0 < Real.sqrt (eps + (‖p‖ ^ 2 + η ^ 2) / D) := Real.sqrt_pos.mpr (by positivity)
  have h1 : normScale D eps (p + η • w) = Real.sqrt (eps + (‖p‖ ^ 2 + η ^ 2) / D) := by
    unfold normScale; rw [hn η]
  have h2 : normScale D eps (p - η • w) = Real.sqrt (eps + (‖p‖ ^ 2 + η ^ 2) / D) := by
    unfold normScale; rw [sub_eq_add_neg, ← neg_smul, hn (-η), neg_sq]
  unfold normVec
  rw [h1, h2, ← smul_sub, norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hσ),
    show p + η • w - (p - η • w) = (2 * η) • w by rw [mul_smul, two_smul]; abel, norm_smul, hw,
    Real.norm_eq_abs, abs_mul, abs_two]
  field_simp

/-- **Sharp local Lipschitz constant of RMSNorm on a ball (`dim ≥ 2`):**
for `r > 0` and a unit `w ⊥ x₀`, `ν` is `L`-Lipschitz on `B(x₀, r)` iff `1 / σ_min ≤ L`. -/
theorem normVec_ball_lipschitz_sharp_iff {D eps r : ℝ} (hD : 0 < D) (heps : 0 < eps) (hr : 0 < r)
    {x₀ w : E} (hw : ‖w‖ = 1) (hwx : inner ℝ w x₀ = 0) (L : ℝ) :
    (∀ x y : E, ‖x - x₀‖ ≤ r → ‖y - x₀‖ ≤ r →
        ‖normVec D eps x - normVec D eps y‖ ≤ L * ‖x - y‖) ↔
      1 / sigmaMin D eps ‖x₀‖ r ≤ L := by
  have hm := sigmaMin_pos hD heps ‖x₀‖ r
  refine ⟨fun H => ?_, fun hL x y hx hy => ?_⟩
  · by_contra hlt'
    have hLm : L * sigmaMin D eps ‖x₀‖ r < 1 := by
      have hlt := not_le.mp hlt'
      rwa [lt_div_iff₀ hm] at hlt
    suffices hex : ∃ p : E, ∃ η : ℝ, 0 < η ∧ inner ℝ w p = 0 ∧ ‖p + η • w - x₀‖ ≤ r ∧
        ‖p - η • w - x₀‖ ≤ r ∧ L * Real.sqrt (eps + (‖p‖ ^ 2 + η ^ 2) / D) < 1 by
      obtain ⟨p, η, hη, hwp, h1, h2, hlt⟩ := hex
      have hH := H _ _ h1 h2
      rw [normVec_tangential_pair hD heps hw hwp η,
        show p + η • w - (p - η • w) = (2 * η) • w by rw [mul_smul, two_smul]; abel, norm_smul, hw,
        Real.norm_eq_abs, abs_of_pos hη, abs_of_pos (by positivity : (0 : ℝ) < 2 * η)] at hH
      have hσ : 0 < Real.sqrt (eps + (‖p‖ ^ 2 + η ^ 2) / D) := Real.sqrt_pos.mpr (by positivity)
      rw [div_le_iff₀ hσ] at hH
      nlinarith
    rcases eq_or_ne x₀ 0 with rfl | hx0
    · have hsm : sigmaMin D eps ‖(0 : E)‖ r = Real.sqrt (eps + ((0 : ℝ) ^ 2 + 0 ^ 2) / D) := by
        unfold sigmaMin; rw [norm_zero, zero_sub, max_eq_right (by linarith)]; ring_nf
      have hcont : ContinuousAt (fun η : ℝ => L * Real.sqrt (eps + ((0 : ℝ) ^ 2 + η ^ 2) / D)) 0 := by
        fun_prop
      obtain ⟨η, hη, hηr, hlt⟩ := exists_pos_lt_of_continuousAt hcont (by rwa [← hsm]) hr
      have hb : ∀ s : ℝ, |s| ≤ r → ‖(0 : E) + s • w - 0‖ ≤ r := fun s hs => by
        rw [zero_add, sub_zero, norm_smul, hw, mul_one, Real.norm_eq_abs]; exact hs
      refine ⟨0, η, hη, inner_zero_right _, hb η (by rwa [abs_of_pos hη]), ?_, by simpa using hlt⟩
      rw [zero_sub, sub_zero, norm_neg, norm_smul, hw, mul_one, Real.norm_eq_abs, abs_of_pos hη]
      exact hηr
    · have hn0 : 0 < ‖x₀‖ := norm_pos_iff.mpr hx0
      set m := max (‖x₀‖ - r) 0 with hm_def
      set μ := ‖x₀‖ - m with hμ_def
      have hμpos : 0 < μ := by
        rw [hμ_def, hm_def]; rcases le_total (‖x₀‖ - r) 0 with h | h
        · rw [max_eq_right h]; linarith
        · rw [max_eq_left h]; linarith
      have hμr : μ ≤ r := by rw [hμ_def, hm_def]; linarith [le_max_left (‖x₀‖ - r) 0]
      have hm0 : 0 ≤ m := le_max_right _ _
      set e : E := ‖x₀‖⁻¹ • x₀ with he_def
      have he : ‖e‖ = 1 := by
        rw [he_def, norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hn0), inv_mul_cancel₀ hn0.ne']
      have hx0e : x₀ = ‖x₀‖ • e := by rw [he_def, smul_smul, mul_inv_cancel₀ hn0.ne', one_smul]
      have hwe : inner ℝ w e = 0 := by rw [he_def, real_inner_smul_right, hwx, mul_zero]
      have hew : inner ℝ e w = 0 := by rw [real_inner_comm]; exact hwe
      have hsm : sigmaMin D eps ‖x₀‖ r = Real.sqrt (eps + ((m + 0) ^ 2 + 0 ^ 2) / D) := by
        unfold sigmaMin; rw [← hm_def]; ring_nf
      have hcont : ContinuousAt (fun η : ℝ => L * Real.sqrt (eps + ((m + η) ^ 2 + η ^ 2) / D)) 0 := by
        fun_prop
      obtain ⟨η, hη, hημ, hlt⟩ := exists_pos_lt_of_continuousAt hcont (by rwa [← hsm]) hμpos
      have hvec : ∀ s : ℝ, (m + η) • e + s • w - x₀ = (η - μ) • e + s • w := fun s => by
        conv_lhs => rw [hx0e]
        rw [hμ_def, sub_smul, sub_smul, add_smul]
        abel
      have hball : ∀ s : ℝ, s ^ 2 = η ^ 2 → ‖(m + η) • e + s • w - x₀‖ ≤ r := fun s hs => by
        rw [hvec s]
        have hsq : ‖(η - μ) • e + s • w‖ ^ 2 ≤ r ^ 2 := by
          rw [orthonormal_pair_norm_sq he hw hew, hs]
          nlinarith [mul_nonneg hη.le (sub_nonneg.mpr hημ), mul_le_mul hμr hμr hμpos.le hr.le]
        exact (pow_le_pow_iff_left₀ (norm_nonneg _) hr.le two_ne_zero).mp hsq
      have hpn : ‖(m + η) • e‖ = m + η := by
        rw [norm_smul, he, mul_one, Real.norm_eq_abs, abs_of_pos (by linarith)]
      refine ⟨(m + η) • e, η, hη, by rw [real_inner_smul_right, hwe, mul_zero], hball η rfl, ?_,
        by rwa [hpn]⟩
      have h2 := hball (-η) (neg_sq η)
      rwa [neg_smul, ← sub_eq_add_neg] at h2
  · refine (normVec_ball_two_point_le hD heps hx hy).trans ?_
    rw [div_eq_mul_one_div, mul_comm]
    exact mul_le_mul_of_nonneg_right hL (norm_nonneg _)

/-- **Exact one-dimensional ball Lipschitz constant (dimension dichotomy):**
on `[x₀ - r, x₀ + r] ⊂ (0, ∞)` of `ℝ`, `ν` is `L`-Lipschitz iff `ε / σ_min³ ≤ L`, strictly
below the `dim ≥ 2` tangential constant `1 / σ_min`. -/
theorem normVec_ball_lipschitz_sharp_iff_one_dim {D eps r x₀ : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (hr : 0 < r) (hrx : r < x₀) (L : ℝ) :
    (∀ x y : ℝ, ‖x - x₀‖ ≤ r → ‖y - x₀‖ ≤ r →
        ‖normVec D eps x - normVec D eps y‖ ≤ L * ‖x - y‖) ↔
      eps / sigmaMin D eps ‖x₀‖ r ^ 3 ≤ L := by
  have hm : 0 < x₀ - r := by linarith
  have hsm : sigmaMin D eps ‖x₀‖ r = normScale D eps (x₀ - r) := by
    unfold sigmaMin normScale
    rw [Real.norm_of_nonneg (by linarith : (0 : ℝ) ≤ x₀), max_eq_left hm.le,
      Real.norm_of_nonneg hm.le]
  have hσm := normScale_pos hD heps (x₀ - r)
  have hg : ∀ t : ℝ, 0 < t → normVec D eps t = ‖t‖ / normScale D eps t := fun t ht => by
    unfold normVec; rw [smul_eq_mul, Real.norm_of_nonneg ht.le, div_eq_inv_mul]
  have hball : ∀ t : ℝ, ‖t - x₀‖ ≤ r → x₀ - r ≤ t := fun t ht => by
    rw [Real.norm_eq_abs, abs_le] at ht; linarith
  rw [hsm]
  constructor
  · intro H
    by_contra hlt'
    have hlt := not_le.mp hlt'
    have hσm' : normScale D eps (x₀ - r) = Real.sqrt (eps + (x₀ - r + 0) ^ 2 / D) := by
      unfold normScale; rw [Real.norm_of_nonneg hm.le, add_zero]
    have hcont : ContinuousAt (fun η : ℝ => L - eps * (2 * (x₀ - r) + η) /
        (Real.sqrt (eps + (x₀ - r + η) ^ 2 / D) * normScale D eps (x₀ - r) *
          ((x₀ - r + η) * normScale D eps (x₀ - r) +
            (x₀ - r) * Real.sqrt (eps + (x₀ - r + η) ^ 2 / D)))) 0 := by
      refine continuousAt_const.sub (ContinuousAt.div (by fun_prop) (by fun_prop) ?_)
      rw [← hσm']; positivity
    have h0 : L - eps * (2 * (x₀ - r) + 0) /
        (Real.sqrt (eps + (x₀ - r + 0) ^ 2 / D) * normScale D eps (x₀ - r) *
          ((x₀ - r + 0) * normScale D eps (x₀ - r) +
            (x₀ - r) * Real.sqrt (eps + (x₀ - r + 0) ^ 2 / D))) < 0 := by
      rw [← hσm', show eps * (2 * (x₀ - r) + 0) / (normScale D eps (x₀ - r) *
          normScale D eps (x₀ - r) * ((x₀ - r + 0) * normScale D eps (x₀ - r) +
            (x₀ - r) * normScale D eps (x₀ - r))) = eps / normScale D eps (x₀ - r) ^ 3 by
          field_simp; ring]
      linarith
    obtain ⟨η, hη, hη2r, hφ⟩ := exists_pos_lt_of_continuousAt hcont h0 (by linarith : 0 < 2 * r)
    have hS : normScale D eps (x₀ - r + η) = Real.sqrt (eps + (x₀ - r + η) ^ 2 / D) := by
      unfold normScale; rw [Real.norm_of_nonneg (by linarith)]
    have hgap := dw_radial_gap hD heps (x₀ - r + η) (x₀ - r)
    rw [Real.norm_of_nonneg (by linarith : (0 : ℝ) ≤ x₀ - r + η), Real.norm_of_nonneg hm.le,
      hS] at hgap
    have hval : ‖normVec D eps (x₀ - r + η) - normVec D eps (x₀ - r)‖ =
        η * (eps * (2 * (x₀ - r) + η) / (Real.sqrt (eps + (x₀ - r + η) ^ 2 / D) *
          normScale D eps (x₀ - r) * ((x₀ - r + η) * normScale D eps (x₀ - r) +
            (x₀ - r) * Real.sqrt (eps + (x₀ - r + η) ^ 2 / D)))) := by
      rw [hg _ (by linarith), hg _ hm, Real.norm_of_nonneg (by linarith : (0 : ℝ) ≤ x₀ - r + η),
        Real.norm_of_nonneg hm.le, hS, hgap, Real.norm_eq_abs,
        abs_of_nonneg (div_nonneg (mul_nonneg heps.le (by nlinarith)) (by positivity))]
      ring
    have hx : ‖x₀ - r + η - x₀‖ ≤ r := by rw [Real.norm_eq_abs, abs_le]; constructor <;> linarith
    have hy : ‖x₀ - r - x₀‖ ≤ r := by rw [Real.norm_eq_abs, abs_le]; constructor <;> linarith
    have H1 := H _ _ hx hy
    rw [hval, show x₀ - r + η - (x₀ - r) = η by ring, Real.norm_eq_abs, abs_of_pos hη] at H1
    nlinarith
  · intro hL x y hx hy
    have hxm := hball x hx
    have hym := hball y hy
    have hσge : ∀ t : ℝ, x₀ - r ≤ t → normScale D eps (x₀ - r) ≤ normScale D eps t := fun t ht =>
      normScale_mono hD (by rw [Real.norm_of_nonneg hm.le, Real.norm_of_nonneg (by linarith)]; exact ht)
    have hmin : normScale D eps (x₀ - r) ≤ min (normScale D eps x) (normScale D eps y) :=
      le_min (hσge x hxm) (hσge y hym)
    rw [hg x (by linarith), hg y (by linarith), Real.norm_eq_abs]
    refine (dw_radial_damping hD heps x y).trans ?_
    calc eps * |‖x‖ - ‖y‖| / min (normScale D eps x) (normScale D eps y) ^ 3
        ≤ eps * ‖x - y‖ / normScale D eps (x₀ - r) ^ 3 :=
          div_le_div₀ (by positivity) (mul_le_mul_of_nonneg_left (abs_norm_sub_norm_le x y) heps.le)
            (pow_pos hσm 3) (pow_le_pow_left₀ hσm.le hmin 3)
      _ = eps / normScale D eps (x₀ - r) ^ 3 * ‖x - y‖ := by ring
      _ ≤ L * ‖x - y‖ := mul_le_mul_of_nonneg_right hL (norm_nonneg _)

/-- **Dunkl–Williams funnel screen:** on `‖x - x₀‖ ≤ r`,
`M(ν(x)) ≥ M(ν(x₀)) - ‖a_s - a_j‖ * 2 r / (σ(x₀) + σ_min)`. -/
theorem dw_funnel_ball_margin_screen {K : Type*} {D eps r : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (a : K → E) (c : K → ℝ) (s j : K) {x x₀ : E} (hr : ‖x - x₀‖ ≤ r) :
    margin a c s j (normVec D eps x₀) -
      ‖a s - a j‖ * (2 * r / (normScale D eps x₀ + sigmaMin D eps ‖x₀‖ r)) ≤
    margin a c s j (normVec D eps x) := by
  have hm := sigmaMin_pos hD heps ‖x₀‖ r
  have hx0 := normScale_pos hD heps x₀
  have hsx := (sigmaMin_le_min_normScale eps hD hr).trans (min_le_left _ _)
  have hdrift : ‖normVec D eps x - normVec D eps x₀‖ ≤
      2 * r / (normScale D eps x₀ + sigmaMin D eps ‖x₀‖ r) :=
    (dw_normVec_dunkl_williams hD heps x x₀).trans (div_le_div₀ (by linarith [norm_nonneg (x - x₀)])
      (by linarith) (add_pos hx0 hm) (by linarith))
  have hcs : |margin a c s j (normVec D eps x) - margin a c s j (normVec D eps x₀)| ≤
      ‖a s - a j‖ * ‖normVec D eps x - normVec D eps x₀‖ := by
    rw [margin_sub_eq_inner]; exact abs_real_inner_le_norm _ _
  have hb := mul_le_mul_of_nonneg_left hdrift (norm_nonneg (a s - a j))
  linarith [neg_abs_le (margin a c s j (normVec D eps x) - margin a c s j (normVec D eps x₀))]

omit [InnerProductSpace ℝ E] in
theorem dw_funnel_deduction_le_funnel {D eps r : ℝ} (hD : 0 < D) (heps : 0 < eps) (hr : 0 ≤ r)
    (x₀ : E) :
    2 * r / (normScale D eps x₀ + sigmaMin D eps ‖x₀‖ r) ≤ r / sigmaMin D eps ‖x₀‖ r := by
  have hm := sigmaMin_pos hD heps ‖x₀‖ r
  have hs : sigmaMin D eps ‖x₀‖ r ≤ normScale D eps x₀ :=
    (sigmaMin_le_min_normScale eps hD (by rw [sub_self, norm_zero]; exact hr)).trans
      (min_le_left _ _)
  rw [div_le_div_iff₀ (by linarith) hm]
  nlinarith [mul_le_mul_of_nonneg_left hs hr]

theorem radial_ball_dw_funnel_screen_eq (e : E) (he : ‖e‖ = 1) (b : ℝ) :
    margin (fun k : Bool => if k then e else 0) (fun k : Bool => if k then b else 0)
        true false (normVec 1 1 ((2 : ℝ) • e)) -
      ‖e - 0‖ * (2 * (3 / 2 : ℝ) /
        (normScale 1 1 ((2 : ℝ) • e) + sigmaMin 1 1 ‖(2 : ℝ) • e‖ (3 / 2))) = b := by
  have hnorm2 : ‖(2 : ℝ) • e‖ = 2 := by
    rw [norm_smul, Real.norm_eq_abs, he, mul_one]; norm_num
  have hscale : normScale 1 1 ((2 : ℝ) • e) = Real.sqrt 5 := by
    unfold normScale; rw [hnorm2]; norm_num
  have hsig : sigmaMin 1 1 ‖(2 : ℝ) • e‖ (3 / 2) = Real.sqrt 5 / 2 := by
    unfold sigmaMin
    rw [hnorm2, show max ((2 : ℝ) - 3 / 2) 0 = 1 / 2 by norm_num,
      show (1 : ℝ) + (1 / 2) ^ 2 / 1 = 5 / 4 by norm_num,
      Real.sqrt_div (by norm_num : (0 : ℝ) ≤ 5),
      show Real.sqrt 4 = 2 by rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]]
  have hm : margin (fun k : Bool => if k then e else 0) (fun k : Bool => if k then b else 0)
      true false (normVec 1 1 ((2 : ℝ) • e)) = b + 2 / Real.sqrt 5 := by
    unfold margin logit normVec
    simp only [ite_true, Bool.false_eq_true, ite_false, inner_zero_left, zero_add, sub_zero]
    rw [hscale, real_inner_smul_right, real_inner_smul_right, real_inner_self_eq_norm_sq, he]
    ring
  rw [hm, hscale, hsig, sub_zero, he]
  have hsq5 : Real.sqrt 5 ≠ 0 := (Real.sqrt_pos.mpr (by norm_num : (0 : ℝ) < 5)).ne'
  field_simp
  ring

/-- **Strict separation from the isotropic funnel screen:** for `0 < b < 1 / √5`, the isotropic
funnel screen is strictly negative while the Dunkl–Williams funnel screen is strictly positive. -/
theorem radial_ball_dw_strictly_beats_funnel (e : E) (he : ‖e‖ = 1) {b : ℝ} (hb0 : 0 < b)
    (hb : b < 1 / Real.sqrt 5) :
    margin (fun k : Bool => if k then e else 0) (fun k : Bool => if k then b else 0)
          true false (normVec 1 1 ((2 : ℝ) • e)) -
        ‖e - 0‖ * (3 / 2 : ℝ) / sigmaMin 1 1 ‖(2 : ℝ) • e‖ (3 / 2) < 0 ∧
      0 < margin (fun k : Bool => if k then e else 0) (fun k : Bool => if k then b else 0)
          true false (normVec 1 1 ((2 : ℝ) • e)) -
        ‖e - 0‖ * (2 * (3 / 2 : ℝ) /
          (normScale 1 1 ((2 : ℝ) • e) + sigmaMin 1 1 ‖(2 : ℝ) • e‖ (3 / 2))) :=
  ⟨radial_ball_funnel_screen_neg e he b hb, by rw [radial_ball_dw_funnel_screen_eq e he b]; exact hb0⟩

end BallLipschitzDichotomyAndDWFunnel

end DunklWilliamsAndPreNormDamping

/-! ## Section 5: Residual Bi-Lipschitz Invertibility, Pre-Norm Certificates & Zero-Collision Quantization -/

section ResidualBiLipschitzAndQuantization

section SingleAndStackedBlocks

variable {E : Type*} [NormedAddCommGroup E]

/-- Residual block `B(x) = x + f(x)`. -/
def resBlock (f : E → E) (x : E) : E :=
  x + f x

/-- **Two-sided bi-Lipschitz residual envelope (Behrmann et al. ICML 2019):**
`(1 - L) ‖x - y‖ ≤ ‖B(x) - B(y)‖ ≤ (1 + L) ‖x - y‖`. -/
theorem resBlock_bilipschitz {f : E → E} {L : ℝ}
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) (x y : E) :
    (1 - L) * ‖x - y‖ ≤ ‖resBlock f x - resBlock f y‖ ∧
      ‖resBlock f x - resBlock f y‖ ≤ (1 + L) * ‖x - y‖ := by
  have hdiff : resBlock f x - resBlock f y = (x - y) + (f x - f y) := by
    unfold resBlock; abel
  rw [hdiff]
  have hf := hLip x y
  constructor
  · have htri : ‖x - y‖ - ‖f x - f y‖ ≤ ‖(x - y) + (f x - f y)‖ := by
      have h := norm_sub_norm_le (x - y) (-(f x - f y))
      rw [sub_neg_eq_add, norm_neg] at h
      exact h
    linarith
  · have htri : ‖(x - y) + (f x - f y)‖ ≤ ‖x - y‖ + ‖f x - f y‖ := norm_add_le _ _
    linarith

theorem resBlock_injective {f : E → E} {L : ℝ} (hL1 : L < 1)
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) :
    Function.Injective (resBlock f) := by
  intro x y hxy
  have hlo := (resBlock_bilipschitz hLip x y).1
  rw [hxy, sub_self, norm_zero] at hlo
  have hpos : 0 < 1 - L := sub_pos.mpr hL1
  have hnorm0 : ‖x - y‖ ≤ 0 := nonpos_of_mul_nonpos_right hlo hpos
  exact sub_eq_zero.mp (norm_eq_zero.mp (le_antisymm hnorm0 (norm_nonneg _)))

theorem resBlock_inv_bounds {f : E → E} {L : ℝ} (hL0 : 0 ≤ L) (hL1 : L < 1)
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) (x y : E) :
    (1 + L)⁻¹ * ‖resBlock f x - resBlock f y‖ ≤ ‖x - y‖ ∧
      ‖x - y‖ ≤ (1 - L)⁻¹ * ‖resBlock f x - resBlock f y‖ := by
  obtain ⟨hlo, hhi⟩ := resBlock_bilipschitz hLip x y
  have hpos_lo : 0 < 1 - L := sub_pos.mpr hL1
  have hpos_hi : 0 < 1 + L := by linarith
  exact ⟨(inv_mul_le_iff₀ hpos_hi).mpr hhi, (le_inv_mul_iff₀ hpos_lo).mpr hlo⟩

/-- **Banach fixed-point bijectivity (i-ResNet theorem):** on any complete normed space,
`0 ≤ L < 1` guarantees `B(x) = x + f(x)` is globally bijective. -/
theorem resBlock_bijective_of_complete [CompleteSpace E] {f : E → E} {L : ℝ}
    (hL0 : 0 ≤ L) (hL1 : L < 1)
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) :
    Function.Bijective (resBlock f) := by
  refine ⟨resBlock_injective hL1 hLip, ?_⟩
  intro y
  let g : E → E := fun x => y - f x
  have hLip_g : LipschitzWith ⟨L, hL0⟩ g := by
    refine LipschitzWith.of_dist_le_mul fun a b => ?_
    rw [dist_eq_norm, dist_eq_norm]
    show ‖(y - f a) - (y - f b)‖ ≤ L * ‖a - b‖
    have hsub : (y - f a) - (y - f b) = -(f a - f b) := by abel
    rw [hsub, norm_neg]
    exact hLip a b
  have hContr : ContractingWith ⟨L, hL0⟩ g := ⟨hL1, hLip_g⟩
  obtain ⟨x, hx_fix, _, _⟩ := hContr.exists_fixedPoint y (edist_ne_top y (g y))
  refine ⟨x, ?_⟩
  have hgx : y - f x = x := hx_fix
  unfold resBlock
  exact (sub_eq_iff_eq_add.mp hgx).symm

theorem resBlock_bilipschitz_inverse [CompleteSpace E] {f : E → E} {L : ℝ}
    (hL0 : 0 ≤ L) (hL1 : L < 1)
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) :
    ∃ inv : E → E,
      (∀ x : E, inv (resBlock f x) = x) ∧
      (∀ y : E, resBlock f (inv y) = y) ∧
      (∀ y₁ y₂ : E, (1 + L)⁻¹ * ‖y₁ - y₂‖ ≤ ‖inv y₁ - inv y₂‖ ∧
        ‖inv y₁ - inv y₂‖ ≤ (1 - L)⁻¹ * ‖y₁ - y₂‖) := by
  have hbij := resBlock_bijective_of_complete hL0 hL1 hLip
  let e := Equiv.ofBijective (resBlock f) hbij
  refine ⟨e.symm, fun x => e.symm_apply_apply x, fun y => e.apply_symm_apply y, ?_⟩
  intro y₁ y₂
  have h := resBlock_inv_bounds hL0 hL1 hLip (e.symm y₁) (e.symm y₂)
  have h1 : resBlock f (e.symm y₁) = y₁ := e.apply_symm_apply y₁
  have h2 : resBlock f (e.symm y₂) = y₂ := e.apply_symm_apply y₂
  rwa [h1, h2] at h

theorem resBlock_fixed_point_error_bound {f : E → E} {L : ℝ} (hL0 : 0 ≤ L)
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖)
    {xStar y : E} (hfix : resBlock f xStar = y) (x₀ : E) (n : ℕ) :
    ‖(fun z => y - f z)^[n] x₀ - xStar‖ ≤ L ^ n * ‖x₀ - xStar‖ := by
  have hstep : ∀ z : E, (y - f z) - xStar = -(f z - f xStar) := by
    intro z; rw [← hfix]; unfold resBlock; abel
  induction n with
  | zero => simp
  | succ k ih =>
    rw [Function.iterate_succ_apply', hstep, norm_neg, pow_succ', mul_assoc]
    exact le_trans (hLip _ xStar) (mul_le_mul_of_nonneg_left ih hL0)

/-- **Sharp collapse at `L = 1`:** `f(x) = -x` is `1`-Lipschitz yet `B(x) = 0` collapses all of `E`. -/
theorem resBlock_sharp_collapse_at_one {v : E} (hv : v ≠ 0) :
    (∀ x y : E, ‖(-x) - (-y)‖ ≤ (1 : ℝ) * ‖x - y‖) ∧
      (∀ x : E, resBlock (fun z => -z) x = 0) ∧
      ¬ Function.Injective (resBlock (fun z : E => -z)) := by
  refine ⟨?_, ?_, ?_⟩
  · intro x y
    have h : (-x) - (-y) = -(x - y) := by abel
    rw [h, norm_neg, one_mul]
  · intro x; exact add_neg_cancel x
  · intro hinj
    have h0 : resBlock (fun z : E => -z) v = resBlock (fun z : E => -z) 0 := by simp [resBlock]
    exact hv (hinj h0)

def evalResStack : List (E → E) → E → E
  | [], x => x
  | f :: fs, x => evalResStack fs (resBlock f x)

def prodLower (Ls : List ℝ) : ℝ :=
  (Ls.map (fun L => 1 - L)).prod

def prodUpper (Ls : List ℝ) : ℝ :=
  (Ls.map (fun L => 1 + L)).prod

theorem prodLower_nonneg : ∀ {Ls : List ℝ}, (∀ L ∈ Ls, L ≤ 1) → 0 ≤ prodLower Ls
  | [], _ => by simp [prodLower]
  | L :: Ls, h => by
    simp only [prodLower, List.map_cons, List.prod_cons]
    exact mul_nonneg (sub_nonneg.mpr (h L (List.mem_cons_self ..)))
      (prodLower_nonneg (fun a ha => h a (List.mem_cons_of_mem L ha)))

theorem prodLower_pos : ∀ {Ls : List ℝ}, (∀ L ∈ Ls, L < 1) → 0 < prodLower Ls
  | [], _ => by simp [prodLower]
  | L :: Ls, h => by
    simp only [prodLower, List.map_cons, List.prod_cons]
    exact mul_pos (sub_pos.mpr (h L (List.mem_cons_self ..)))
      (prodLower_pos (fun a ha => h a (List.mem_cons_of_mem L ha)))

theorem prodUpper_nonneg : ∀ {Ls : List ℝ}, (∀ L ∈ Ls, 0 ≤ L) → 0 ≤ prodUpper Ls
  | [], _ => by simp [prodUpper]
  | L :: Ls, h => by
    simp only [prodUpper, List.map_cons, List.prod_cons]
    exact mul_nonneg (by linarith [h L (List.mem_cons_self ..)])
      (prodUpper_nonneg (fun a ha => h a (List.mem_cons_of_mem L ha)))

theorem resBlock_iterate_bilipschitz {f : E → E} {L : ℝ}
    (hL0 : 0 ≤ L) (hL1 : L ≤ 1)
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) (d : ℕ) (x y : E) :
    (1 - L) ^ d * ‖x - y‖ ≤ ‖(resBlock f)^[d] x - (resBlock f)^[d] y‖ ∧
      ‖(resBlock f)^[d] x - (resBlock f)^[d] y‖ ≤ (1 + L) ^ d * ‖x - y‖ := by
  induction d with
  | zero => simp
  | succ k ih =>
    rw [Function.iterate_succ_apply', Function.iterate_succ_apply']
    obtain ⟨hlo, hhi⟩ := resBlock_bilipschitz hLip ((resBlock f)^[k] x) ((resBlock f)^[k] y)
    have h1L : 0 ≤ 1 - L := sub_nonneg.mpr hL1
    have h1Lp : 0 ≤ 1 + L := by linarith
    constructor
    · calc (1 - L) ^ (k + 1) * ‖x - y‖ = (1 - L) * ((1 - L) ^ k * ‖x - y‖) := by rw [pow_succ', mul_assoc]
        _ ≤ (1 - L) * ‖(resBlock f)^[k] x - (resBlock f)^[k] y‖ := mul_le_mul_of_nonneg_left ih.1 h1L
        _ ≤ ‖resBlock f ((resBlock f)^[k] x) - resBlock f ((resBlock f)^[k] y)‖ := hlo
    · calc ‖resBlock f ((resBlock f)^[k] x) - resBlock f ((resBlock f)^[k] y)‖
          ≤ (1 + L) * ‖(resBlock f)^[k] x - (resBlock f)^[k] y‖ := hhi
        _ ≤ (1 + L) * ((1 + L) ^ k * ‖x - y‖) := mul_le_mul_of_nonneg_left ih.2 h1Lp
        _ = (1 + L) ^ (k + 1) * ‖x - y‖ := by rw [pow_succ', mul_assoc]

theorem evalResStack_heterogeneous_bilipschitz :
    ∀ (blocks : List ((E → E) × ℝ)),
      (∀ p ∈ blocks, 0 ≤ p.2 ∧ p.2 ≤ 1 ∧ ∀ x y : E, ‖p.1 x - p.1 y‖ ≤ p.2 * ‖x - y‖) →
      ∀ x y : E,
        prodLower (blocks.map Prod.snd) * ‖x - y‖ ≤
          ‖evalResStack (blocks.map Prod.fst) x - evalResStack (blocks.map Prod.fst) y‖ ∧
        ‖evalResStack (blocks.map Prod.fst) x - evalResStack (blocks.map Prod.fst) y‖ ≤
          prodUpper (blocks.map Prod.snd) * ‖x - y‖
  | [], _, x, y => by simp [evalResStack, prodLower, prodUpper]
  | (f, L) :: rest, hblocks, x, y => by
    have hhead := hblocks (f, L) (List.mem_cons_self ..)
    have hrest : ∀ p ∈ rest, 0 ≤ p.2 ∧ p.2 ≤ 1 ∧ ∀ a b : E, ‖p.1 a - p.1 b‖ ≤ p.2 * ‖a - b‖ :=
      fun p hp => hblocks p (List.mem_cons_of_mem (f, L) hp)
    obtain ⟨hstep_lo, hstep_hi⟩ := resBlock_bilipschitz hhead.2.2 x y
    obtain ⟨hih_lo, hih_hi⟩ :=
      evalResStack_heterogeneous_bilipschitz rest hrest (resBlock f x) (resBlock f y)
    have hlo_nn : 0 ≤ prodLower (rest.map Prod.snd) :=
      prodLower_nonneg (fun a ha => by rcases List.mem_map.mp ha with ⟨p, hp, rfl⟩; exact (hrest p hp).2.1)
    have hhi_nn : 0 ≤ prodUpper (rest.map Prod.snd) :=
      prodUpper_nonneg (fun a ha => by rcases List.mem_map.mp ha with ⟨p, hp, rfl⟩; exact (hrest p hp).1)
    simp only [List.map_cons, evalResStack, prodLower, prodUpper, List.prod_cons]
    constructor
    · calc (1 - L) * prodLower (rest.map Prod.snd) * ‖x - y‖
          = prodLower (rest.map Prod.snd) * ((1 - L) * ‖x - y‖) := by ring
        _ ≤ prodLower (rest.map Prod.snd) * ‖resBlock f x - resBlock f y‖ :=
            mul_le_mul_of_nonneg_left hstep_lo hlo_nn
        _ ≤ ‖evalResStack (rest.map Prod.fst) (resBlock f x) -
              evalResStack (rest.map Prod.fst) (resBlock f y)‖ := hih_lo
    · calc ‖evalResStack (rest.map Prod.fst) (resBlock f x) -
              evalResStack (rest.map Prod.fst) (resBlock f y)‖
          ≤ prodUpper (rest.map Prod.snd) * ‖resBlock f x - resBlock f y‖ := hih_hi
        _ ≤ prodUpper (rest.map Prod.snd) * ((1 + L) * ‖x - y‖) :=
            mul_le_mul_of_nonneg_left hstep_hi hhi_nn
        _ = (1 + L) * prodUpper (rest.map Prod.snd) * ‖x - y‖ := by ring

theorem evalResStack_heterogeneous_bijective [CompleteSpace E] :
    ∀ (blocks : List ((E → E) × ℝ)),
      (∀ p ∈ blocks, 0 ≤ p.2 ∧ p.2 < 1 ∧ ∀ x y : E, ‖p.1 x - p.1 y‖ ≤ p.2 * ‖x - y‖) →
      Function.Bijective (evalResStack (blocks.map Prod.fst))
  | [], _ => Function.bijective_id
  | (f, L) :: rest, hblocks => by
    have hhead := hblocks (f, L) (List.mem_cons_self ..)
    have hrest : ∀ p ∈ rest, 0 ≤ p.2 ∧ p.2 < 1 ∧ ∀ a b : E, ‖p.1 a - p.1 b‖ ≤ p.2 * ‖a - b‖ :=
      fun p hp => hblocks p (List.mem_cons_of_mem (f, L) hp)
    exact (evalResStack_heterogeneous_bijective rest hrest).comp
      (resBlock_bijective_of_complete hhead.1 hhead.2.1 hhead.2.2)

end SingleAndStackedBlocks

section PreNormInvertibilityCertificates

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Pre-Norm residual block `B(x) = x + h(normVec D eps x)`. -/
noncomputable def prenormResBlock (D eps : ℝ) (h : E → E) (x : E) : E :=
  resBlock (fun z => h (normVec D eps z)) x

theorem prenorm_sublayer_global_lipschitz_of_ball_lip {D eps M : ℝ} {h : E → E}
    (hD : 0 < D) (heps : 0 < eps) (hM0 : 0 ≤ M)
    (hLip : ∀ a b : E, ‖a‖ ≤ Real.sqrt D → ‖b‖ ≤ Real.sqrt D → ‖h a - h b‖ ≤ M * ‖a - b‖)
    (x y : E) :
    ‖h (normVec D eps x) - h (normVec D eps y)‖ ≤ (M / Real.sqrt eps) * ‖x - y‖ := by
  calc ‖h (normVec D eps x) - h (normVec D eps y)‖
      ≤ M * ‖normVec D eps x - normVec D eps y‖ :=
        hLip _ _ (normVec_norm_le_sqrt hD heps x) (normVec_norm_le_sqrt hD heps y)
    _ ≤ M * (‖x - y‖ / Real.sqrt eps) :=
        mul_le_mul_of_nonneg_left (normVec_global_lipschitz hD heps x y) hM0
    _ = (M / Real.sqrt eps) * ‖x - y‖ := by ring

/-- **Deterministic global Pre-Norm bijectivity certificate (`M < √ε` on `‖a‖ ≤ √D`).** -/
theorem prenormResBlock_global_bijective_of_ball_lip [CompleteSpace E] {D eps M : ℝ} {h : E → E}
    (hD : 0 < D) (heps : 0 < eps) (hM0 : 0 ≤ M) (hM : M < Real.sqrt eps)
    (hLip : ∀ a b : E, ‖a‖ ≤ Real.sqrt D → ‖b‖ ≤ Real.sqrt D → ‖h a - h b‖ ≤ M * ‖a - b‖) :
    Function.Bijective (prenormResBlock D eps h) := by
  have hnn : 0 ≤ M / Real.sqrt eps := div_nonneg hM0 (Real.sqrt_nonneg eps)
  have hlt : M / Real.sqrt eps < 1 := (div_lt_one (Real.sqrt_pos.mpr heps)).mpr hM
  exact resBlock_bijective_of_complete hnn hlt
    (prenorm_sublayer_global_lipschitz_of_ball_lip hD heps hM0 hLip)

theorem prenormResBlock_global_bijective [CompleteSpace E] {D eps M : ℝ} {h : E → E}
    (hD : 0 < D) (heps : 0 < eps) (hM0 : 0 ≤ M) (hM : M < Real.sqrt eps)
    (hLip : ∀ x y : E, ‖h x - h y‖ ≤ M * ‖x - y‖) :
    Function.Bijective (prenormResBlock D eps h) :=
  prenormResBlock_global_bijective_of_ball_lip hD heps hM0 hM (fun a b _ _ => hLip a b)

/-- **Deterministic exterior-shell Pre-Norm bi-Lipschitz law:** on `{x | R ≤ ‖x‖}`, the local
normalization Lipschitz constant tightens from `1 / √ε` to `1 / √(ε + R² / D)`. -/
theorem prenormResBlock_shell_bilipschitz {D eps R M : ℝ} {h : E → E}
    (hD : 0 < D) (heps : 0 < eps) (hR : 0 ≤ R) (hM0 : 0 ≤ M)
    (hLip : ∀ x y : E, ‖h x - h y‖ ≤ M * ‖x - y‖)
    {x y : E} (hx : R ≤ ‖x‖) (hy : R ≤ ‖y‖) :
    (1 - M / Real.sqrt (eps + R ^ 2 / D)) * ‖x - y‖ ≤
        ‖prenormResBlock D eps h x - prenormResBlock D eps h y‖ ∧
      ‖prenormResBlock D eps h x - prenormResBlock D eps h y‖ ≤
        (1 + M / Real.sqrt (eps + R ^ 2 / D)) * ‖x - y‖ := by
  have hrad : 0 < eps + R ^ 2 / D := by positivity
  have hsqrt_pos : 0 < Real.sqrt (eps + R ^ 2 / D) := Real.sqrt_pos.mpr hrad
  have hmin : Real.sqrt (eps + R ^ 2 / D) ≤ min (normScale D eps x) (normScale D eps y) := by
    apply le_min
    · unfold normScale
      exact Real.sqrt_le_sqrt (add_le_add_right
        (div_le_div_of_nonneg_right (pow_le_pow_left₀ hR hx 2) hD.le) eps)
    · unfold normScale
      exact Real.sqrt_le_sqrt (add_le_add_right
        (div_le_div_of_nonneg_right (pow_le_pow_left₀ hR hy 2) hD.le) eps)
  have hnv : ‖normVec D eps x - normVec D eps y‖ ≤ ‖x - y‖ / Real.sqrt (eps + R ^ 2 / D) :=
    le_trans (normVec_two_point_lipschitz hD heps x y)
      (div_le_div_of_nonneg_left (norm_nonneg _) hsqrt_pos hmin)
  have hbr : ‖h (normVec D eps x) - h (normVec D eps y)‖ ≤
      (M / Real.sqrt (eps + R ^ 2 / D)) * ‖x - y‖ := by
    calc ‖h (normVec D eps x) - h (normVec D eps y)‖
        ≤ M * ‖normVec D eps x - normVec D eps y‖ := hLip _ _
      _ ≤ M * (‖x - y‖ / Real.sqrt (eps + R ^ 2 / D)) := mul_le_mul_of_nonneg_left hnv hM0
      _ = (M / Real.sqrt (eps + R ^ 2 / D)) * ‖x - y‖ := by ring
  have hdiff : prenormResBlock D eps h x - prenormResBlock D eps h y =
      (x - y) + (h (normVec D eps x) - h (normVec D eps y)) := by
    unfold prenormResBlock resBlock; abel
  rw [hdiff]
  constructor
  · have htri : ‖x - y‖ - ‖h (normVec D eps x) - h (normVec D eps y)‖ ≤
        ‖(x - y) + (h (normVec D eps x) - h (normVec D eps y))‖ := by
      have h' := norm_sub_norm_le (x - y) (-(h (normVec D eps x) - h (normVec D eps y)))
      rw [sub_neg_eq_add, norm_neg] at h'
      exact h'
    linarith
  · have htri : ‖(x - y) + (h (normVec D eps x) - h (normVec D eps y))‖ ≤
        ‖x - y‖ + ‖h (normVec D eps x) - h (normVec D eps y)‖ := norm_add_le _ _
    linarith

/-- **Deterministic exterior-shell injectivity certificate (`M < √(ε + R² / D)`).** -/
theorem prenormResBlock_shell_injective {D eps R M : ℝ} {h : E → E}
    (hD : 0 < D) (heps : 0 < eps) (hR : 0 ≤ R) (hM0 : 0 ≤ M)
    (hM : M < Real.sqrt (eps + R ^ 2 / D))
    (hLip : ∀ x y : E, ‖h x - h y‖ ≤ M * ‖x - y‖)
    {x y : E} (hx : R ≤ ‖x‖) (hy : R ≤ ‖y‖)
    (heq : prenormResBlock D eps h x = prenormResBlock D eps h y) :
    x = y := by
  have hlo := (prenormResBlock_shell_bilipschitz hD heps hR hM0 hLip hx hy).1
  rw [heq, sub_self, norm_zero] at hlo
  have hsqrt_pos : 0 < Real.sqrt (eps + R ^ 2 / D) := Real.sqrt_pos.mpr (by positivity)
  have hpos : 0 < 1 - M / Real.sqrt (eps + R ^ 2 / D) :=
    sub_pos.mpr ((div_lt_one hsqrt_pos).mpr hM)
  have hnorm0 : ‖x - y‖ ≤ 0 := nonpos_of_mul_nonpos_right hlo hpos
  exact sub_eq_zero.mp (norm_eq_zero.mp (le_antisymm hnorm0 (norm_nonneg _)))

noncomputable def softmaxVec {I : Type*} [Fintype I] (s : I → ℝ) (j : I) : ℝ :=
  Real.exp (s j) / ∑ k : I, Real.exp (s k)

noncomputable def attnOutput {I : Type*} [Fintype I] (s : I → ℝ) (v : I → E) : E :=
  ∑ k : I, softmaxVec s k • v k

def sinkLogits {K : Type*} (ℓ : K → ℝ) (b₀ : ℝ) : Option K → ℝ
  | none => b₀
  | some k => ℓ k

def sinkValues {K : Type*} (v : K → E) : Option K → E
  | none => 0
  | some k => v k

private theorem sink_mass_lt_one {K : Type*} [Fintype K] [Nonempty K] (ℓ : K → ℝ) (b₀ : ℝ) :
    softmaxVec (sinkLogits ℓ b₀) none < 1 := by
  unfold softmaxVec
  have hden : ∑ o : Option K, Real.exp (sinkLogits ℓ b₀ o) = Real.exp b₀ + ∑ k : K, Real.exp (ℓ k) := by
    rw [Fintype.sum_option]; rfl
  rw [hden]
  have hZ : 0 < ∑ k : K, Real.exp (ℓ k) :=
    Finset.sum_pos (fun k _ => Real.exp_pos (ℓ k)) Finset.univ_nonempty
  have hb : 0 < Real.exp b₀ := Real.exp_pos b₀
  change Real.exp b₀ / (Real.exp b₀ + ∑ k : K, Real.exp (ℓ k)) < 1
  exact (div_lt_one (by linarith)).mpr (by linarith)

private theorem sink_output_radial_scaling {K : Type*} [Fintype K] [Nonempty K]
    (ℓ : K → ℝ) (b₀ : ℝ) (v : K → E) :
    attnOutput (sinkLogits ℓ b₀) (sinkValues v) =
      (1 - softmaxVec (sinkLogits ℓ b₀) none) • attnOutput ℓ v := by
  unfold attnOutput
  rw [Fintype.sum_option, sinkValues, smul_zero, zero_add, Finset.smul_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [sinkValues, ← mul_smul]
  congr 1
  unfold softmaxVec
  have hden : ∑ o : Option K, Real.exp (sinkLogits ℓ b₀ o) = Real.exp b₀ + ∑ j : K, Real.exp (ℓ j) := by
    rw [Fintype.sum_option]; rfl
  rw [hden]
  have hZ : 0 < ∑ j : K, Real.exp (ℓ j) :=
    Finset.sum_pos (fun j _ => Real.exp_pos (ℓ j)) Finset.univ_nonempty
  have hb : 0 < Real.exp b₀ := Real.exp_pos b₀
  have hZs : Real.exp b₀ + ∑ j : K, Real.exp (ℓ j) ≠ 0 := by linarith
  change Real.exp (ℓ k) / (Real.exp b₀ + ∑ j : K, Real.exp (ℓ j)) =
    (1 - Real.exp b₀ / (Real.exp b₀ + ∑ j : K, Real.exp (ℓ j))) *
      (Real.exp (ℓ k) / ∑ j : K, Real.exp (ℓ j))
  field_simp [hZ.ne', hZs]
  ring

/-- **Attention-sink radial damping widens deterministic Pre-Norm bijectivity:**
`(1 - A_sink) * M_v < √ε` suffices for global bijectivity of a zero-value sink attention block. -/
theorem prenorm_sink_damped_attn_bijective [CompleteSpace E] {K : Type*} [Fintype K] [Nonempty K]
    {D eps M_v : ℝ} (hD : 0 < D) (heps : 0 < eps) (hMv : 0 ≤ M_v)
    (ℓ : K → ℝ) (b₀ : ℝ) (v : K → E → E)
    (hvLip : ∀ k : K, ∀ x y : E, ‖v k x - v k y‖ ≤ M_v * ‖x - y‖)
    (hcrit : (1 - softmaxVec (sinkLogits ℓ b₀) none) * M_v < Real.sqrt eps) :
    Function.Bijective
      (prenormResBlock D eps
        (fun z => attnOutput (sinkLogits ℓ b₀) (sinkValues (fun k => v k z)))) := by
  have h1s : 0 ≤ 1 - softmaxVec (sinkLogits ℓ b₀) none := sub_nonneg.mpr (sink_mass_lt_one ℓ b₀).le
  have hsm_nn : ∀ k : K, 0 ≤ softmaxVec ℓ k := fun k => by
    unfold softmaxVec
    exact div_nonneg (Real.exp_pos _).le
      (Finset.sum_pos (fun j _ => Real.exp_pos (ℓ j)) Finset.univ_nonempty).le
  have hsm_sum : ∑ k : K, softmaxVec ℓ k = 1 := by
    unfold softmaxVec
    rw [← Finset.sum_div]
    exact div_self (Finset.sum_pos (fun j _ => Real.exp_pos (ℓ j)) Finset.univ_nonempty).ne'
  have hLip : ∀ x y : E,
      ‖attnOutput (sinkLogits ℓ b₀) (sinkValues (fun k => v k x)) -
          attnOutput (sinkLogits ℓ b₀) (sinkValues (fun k => v k y))‖ ≤
        ((1 - softmaxVec (sinkLogits ℓ b₀) none) * M_v) * ‖x - y‖ := by
    intro x y
    rw [sink_output_radial_scaling, sink_output_radial_scaling, ← smul_sub, norm_smul,
      Real.norm_eq_abs, abs_of_nonneg h1s, mul_assoc]
    refine mul_le_mul_of_nonneg_left ?_ h1s
    unfold attnOutput
    rw [← Finset.sum_sub_distrib]
    calc ‖∑ k : K, (softmaxVec ℓ k • v k x - softmaxVec ℓ k • v k y)‖
        ≤ ∑ k : K, ‖softmaxVec ℓ k • v k x - softmaxVec ℓ k • v k y‖ := norm_sum_le _ _
      _ = ∑ k : K, softmaxVec ℓ k * ‖v k x - v k y‖ := by
          refine Finset.sum_congr rfl fun k _ => ?_
          rw [← smul_sub, norm_smul, Real.norm_eq_abs, abs_of_nonneg (hsm_nn k)]
      _ ≤ ∑ k : K, softmaxVec ℓ k * (M_v * ‖x - y‖) :=
          Finset.sum_le_sum fun k _ => mul_le_mul_of_nonneg_left (hvLip k x y) (hsm_nn k)
      _ = (∑ k : K, softmaxVec ℓ k) * (M_v * ‖x - y‖) := by rw [← Finset.sum_mul]
      _ = M_v * ‖x - y‖ := by rw [hsm_sum, one_mul]
  exact prenormResBlock_global_bijective hD heps (mul_nonneg h1s hMv) hcrit hLip

/-- `GL(d_k)` `QK`-gauge invariance of Pre-Norm attention residual blocks. -/
theorem prenorm_qk_gauge_preserves_resBlock {Q K Dk : Type*} [Fintype Dk] [DecidableEq Dk]
    (D eps : ℝ) (M_Q : Matrix Q Dk ℝ) (M_K : Matrix K Dk ℝ)
    (G Ginv : Matrix Dk Dk ℝ) (hG : G * Ginv = 1)
    (head : (Q → K → ℝ) → E → E) :
    prenormResBlock D eps (head (fun i j => (M_Q * G * (M_K * Ginvᵀ)ᵀ) i j)) =
      prenormResBlock D eps (head (fun i j => (M_Q * M_Kᵀ) i j)) := by
  have hmat : M_Q * G * (M_K * Ginvᵀ)ᵀ = M_Q * M_Kᵀ := by
    rw [Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.mul_assoc M_Q G,
      ← Matrix.mul_assoc G Ginv, hG, Matrix.one_mul]
  rw [hmat]

end PreNormInvertibilityCertificates

section QuantizedZeroCollision

/-- Coordinatewise uniform `Δ`-quantizer on `EuclideanSpace ℝ (Fin n)`. -/
def IsCoordQuantizer {n : ℕ} (Δ : ℝ)
    (q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)) : Prop :=
  ∀ z : EuclideanSpace ℝ (Fin n), ∀ j : Fin n, |q z j - z j| ≤ Δ / 2

theorem coord_quantizer_l2_error_le {n : ℕ} {Δ : ℝ} (hΔ : 0 ≤ Δ)
    {q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)} (hq : IsCoordQuantizer Δ q)
    (z : EuclideanSpace ℝ (Fin n)) :
    ‖q z - z‖ ≤ (Δ / 2) * Real.sqrt (n : ℝ) := by
  have hsq : ‖q z - z‖ ^ 2 ≤ ((Δ / 2) * Real.sqrt (n : ℝ)) ^ 2 := by
    rw [EuclideanSpace.norm_sq_eq, mul_pow, Real.sq_sqrt (Nat.cast_nonneg n)]
    calc ∑ j : Fin n, ‖(q z - z) j‖ ^ 2
        = ∑ j : Fin n, |q z j - z j| ^ 2 := by
          refine Finset.sum_congr rfl fun j _ => ?_; simp [Real.norm_eq_abs]
      _ ≤ ∑ _j : Fin n, (Δ / 2) ^ 2 :=
          Finset.sum_le_sum fun j _ => pow_le_pow_left₀ (abs_nonneg _) (hq z j) 2
      _ = (n : ℝ) * (Δ / 2) ^ 2 := by simp [Finset.sum_const, nsmul_eq_mul]
      _ = (Δ / 2) ^ 2 * (n : ℝ) := by ring
  have hrhs : 0 ≤ (Δ / 2) * Real.sqrt (n : ℝ) := by positivity
  nlinarith [norm_nonneg (q z - z), sq_nonneg ((Δ / 2) * Real.sqrt (n : ℝ) - ‖q z - z‖)]

theorem quantized_separation_lower_bound {n : ℕ} {Δ : ℝ} (hΔ : 0 ≤ Δ)
    {q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)} (hq : IsCoordQuantizer Δ q)
    (z₁ z₂ : EuclideanSpace ℝ (Fin n)) :
    ‖z₁ - z₂‖ - Δ * Real.sqrt (n : ℝ) ≤ ‖q z₁ - q z₂‖ := by
  have hsplit : z₁ - z₂ = (z₁ - q z₁) + (q z₁ - q z₂) + (q z₂ - z₂) := by abel
  have htri : ‖z₁ - z₂‖ ≤ ‖z₁ - q z₁‖ + ‖q z₁ - q z₂‖ + ‖q z₂ - z₂‖ := by
    rw [hsplit]
    exact le_trans (norm_add_le _ _) (add_le_add (norm_add_le _ _) le_rfl)
  have he1 : ‖z₁ - q z₁‖ ≤ (Δ / 2) * Real.sqrt (n : ℝ) := by
    rw [norm_sub_rev]; exact coord_quantizer_l2_error_le hΔ hq z₁
  have he2 : ‖q z₂ - z₂‖ ≤ (Δ / 2) * Real.sqrt (n : ℝ) :=
    coord_quantizer_l2_error_le hΔ hq z₂
  linarith

/-- **Zero-collision quantized hidden states (heterogeneous depth-`d` stack):**
`‖x - y‖ > Δ √n / ∏ (1 - L_ℓ)` implies `q(evalResStack fs x) ≠ q(evalResStack fs y)`. -/
theorem quantized_resStack_zero_collision {n : ℕ} {Δ : ℝ} (hΔ : 0 ≤ Δ)
    (blocks : List ((EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)) × ℝ))
    (hblocks : ∀ p ∈ blocks, 0 ≤ p.2 ∧ p.2 < 1 ∧
      ∀ a b : EuclideanSpace ℝ (Fin n), ‖p.1 a - p.1 b‖ ≤ p.2 * ‖a - b‖)
    {q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)} (hq : IsCoordQuantizer Δ q)
    {x y : EuclideanSpace ℝ (Fin n)}
    (hsep : Δ * Real.sqrt (n : ℝ) / prodLower (blocks.map Prod.snd) < ‖x - y‖) :
    q (evalResStack (blocks.map Prod.fst) x) ≠ q (evalResStack (blocks.map Prod.fst) y) := by
  have hle : ∀ p ∈ blocks, 0 ≤ p.2 ∧ p.2 ≤ 1 ∧
      ∀ a b : EuclideanSpace ℝ (Fin n), ‖p.1 a - p.1 b‖ ≤ p.2 * ‖a - b‖ :=
    fun p hp => ⟨(hblocks p hp).1, (hblocks p hp).2.1.le, (hblocks p hp).2.2⟩
  have hpos : 0 < prodLower (blocks.map Prod.snd) :=
    prodLower_pos (fun a ha => by rcases List.mem_map.mp ha with ⟨p, hp, rfl⟩; exact (hblocks p hp).2.1)
  have hmul : Δ * Real.sqrt (n : ℝ) < prodLower (blocks.map Prod.snd) * ‖x - y‖ := by
    have := (div_lt_iff₀ hpos).mp hsep; linarith
  have hlo := (evalResStack_heterogeneous_bilipschitz blocks hle x y).1
  have hqsep := quantized_separation_lower_bound hΔ hq
    (evalResStack (blocks.map Prod.fst) x) (evalResStack (blocks.map Prod.fst) y)
  intro heq
  rw [heq, sub_self, norm_zero] at hqsep
  linarith

theorem quantized_resBlock_iterate_zero_collision {n : ℕ} {Δ L : ℝ} (d : ℕ)
    (hΔ : 0 ≤ Δ) (hL0 : 0 ≤ L) (hL1 : L < 1)
    {f q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)}
    (hLip : ∀ a b : EuclideanSpace ℝ (Fin n), ‖f a - f b‖ ≤ L * ‖a - b‖)
    (hq : IsCoordQuantizer Δ q)
    {x y : EuclideanSpace ℝ (Fin n)}
    (hsep : Δ * Real.sqrt (n : ℝ) / (1 - L) ^ d < ‖x - y‖) :
    q ((resBlock f)^[d] x) ≠ q ((resBlock f)^[d] y) := by
  have hpos : 0 < (1 - L) ^ d := pow_pos (sub_pos.mpr hL1) d
  have hmul : Δ * Real.sqrt (n : ℝ) < (1 - L) ^ d * ‖x - y‖ := by
    have := (div_lt_iff₀ hpos).mp hsep; linarith
  have hlo := (resBlock_iterate_bilipschitz hL0 hL1.le hLip d x y).1
  have hqsep := quantized_separation_lower_bound hΔ hq ((resBlock f)^[d] x) ((resBlock f)^[d] y)
  intro heq
  rw [heq, sub_self, norm_zero] at hqsep
  linarith

/-- **End-to-end Pre-Norm Transformer zero-collision quantization certificate (`M < √ε`).** -/
theorem quantized_prenormResBlock_iterate_zero_collision {n : ℕ} {D eps M Δ : ℝ} (d : ℕ)
    (hD : 0 < D) (heps : 0 < eps) (hM0 : 0 ≤ M) (hM : M < Real.sqrt eps) (hΔ : 0 ≤ Δ)
    {h q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n)}
    (hLip : ∀ a b : EuclideanSpace ℝ (Fin n),
      ‖a‖ ≤ Real.sqrt D → ‖b‖ ≤ Real.sqrt D → ‖h a - h b‖ ≤ M * ‖a - b‖)
    (hq : IsCoordQuantizer Δ q)
    {x y : EuclideanSpace ℝ (Fin n)}
    (hsep : Δ * Real.sqrt (n : ℝ) / (1 - M / Real.sqrt eps) ^ d < ‖x - y‖) :
    q ((prenormResBlock D eps h)^[d] x) ≠ q ((prenormResBlock D eps h)^[d] y) := by
  have hL0 : 0 ≤ M / Real.sqrt eps := div_nonneg hM0 (Real.sqrt_nonneg eps)
  have hL1 : M / Real.sqrt eps < 1 := (div_lt_one (Real.sqrt_pos.mpr heps)).mpr hM
  exact quantized_resBlock_iterate_zero_collision d hΔ hL0 hL1
    (prenorm_sublayer_global_lipschitz_of_ball_lip hD heps hM0 hLip) hq hsep

/-- **Zero-slack sharpness of the quantized separation threshold:** for every `n ≥ 1`, `Δ > 0`,
`0 ≤ L < 1`, and `d : ℕ`, there exist `f`, `q`, and `x ≠ y` at exact boundary distance
`‖x - y‖ = Δ √n / (1 - L)^d` whose depth-`d` quantized hidden states collide identically. -/
theorem quantized_collision_sharp_at_threshold {n : ℕ} (hn : 0 < n) {Δ L : ℝ} (d : ℕ)
    (hΔ : 0 < Δ) (hL0 : 0 ≤ L) (hL1 : L < 1) :
    ∃ (f q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n))
      (x y : EuclideanSpace ℝ (Fin n)),
      (∀ a b : EuclideanSpace ℝ (Fin n), ‖f a - f b‖ ≤ L * ‖a - b‖) ∧
      IsCoordQuantizer Δ q ∧
      x ≠ y ∧
      ‖x - y‖ = Δ * Real.sqrt (n : ℝ) / (1 - L) ^ d ∧
      q ((resBlock f)^[d] x) = q ((resBlock f)^[d] y) := by
  classical
  let f : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n) := fun z => (-L) • z
  let q : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n) :=
    fun z => (WithLp.equiv 2 (Fin n → ℝ)).symm
      (fun j => if |z j| ≤ Δ / 2 then 0 else z j)
  let ones : EuclideanSpace ℝ (Fin n) := (WithLp.equiv 2 (Fin n → ℝ)).symm (fun _ => (1 : ℝ))
  have h1L_pos : 0 < 1 - L := sub_pos.mpr hL1
  have hpow_pos : 0 < (1 - L) ^ d := pow_pos h1L_pos d
  let c : ℝ := (Δ / 2) / (1 - L) ^ d
  let x : EuclideanSpace ℝ (Fin n) := c • ones
  let y : EuclideanSpace ℝ (Fin n) := (-c) • ones
  have hLip : ∀ a b : EuclideanSpace ℝ (Fin n), ‖f a - f b‖ ≤ L * ‖a - b‖ := by
    intro a b; dsimp only [f]
    rw [← smul_sub, norm_smul, Real.norm_eq_abs, abs_neg, abs_of_nonneg hL0]
  have hq : IsCoordQuantizer Δ q := by
    intro z j
    change |(if |z j| ≤ Δ / 2 then (0 : ℝ) else z j) - z j| ≤ Δ / 2
    split_ifs with h
    · simpa [zero_sub, abs_neg] using h
    · rw [sub_self, abs_zero]; positivity
  have hones_norm : ‖ones‖ = Real.sqrt (n : ℝ) := by
    have hsq : ‖ones‖ ^ 2 = (n : ℝ) := by
      rw [EuclideanSpace.norm_sq_eq]
      have h1 : ∀ j : Fin n, ones j = 1 := fun _ => rfl
      simp [h1]
    rw [← Real.sqrt_sq (norm_nonneg ones), hsq]
  have hdist : ‖x - y‖ = Δ * Real.sqrt (n : ℝ) / (1 - L) ^ d := by
    have hxy : x - y = (2 * c) • ones := by
      dsimp only [x, y]; rw [neg_smul, sub_neg_eq_add, ← add_smul, two_mul]
    rw [hxy, norm_smul, Real.norm_eq_abs, hones_norm]
    have h2c : 2 * c = Δ / (1 - L) ^ d := by dsimp only [c]; ring
    rw [h2c, abs_of_pos (div_pos hΔ hpow_pos), div_mul_eq_mul_div]
  have hiter : ∀ (k : ℕ) (z : EuclideanSpace ℝ (Fin n)),
      (resBlock f)^[k] z = ((1 - L) ^ k) • z := by
    intro k
    induction k with
    | zero => intro z; simp
    | succ m ih =>
      intro z
      rw [Function.iterate_succ_apply', ih z]
      unfold resBlock; dsimp only [f]
      rw [smul_smul, ← add_smul, pow_succ']; congr 1; ring
  have hqx : q ((resBlock f)^[d] x) = 0 := by
    ext j
    rw [hiter d x]
    change (if |(((1 - L) ^ d • (c • ones)) j)| ≤ Δ / 2 then (0 : ℝ)
      else (((1 - L) ^ d • (c • ones)) j)) = 0
    have hval : (((1 - L) ^ d • (c • ones)) j) = Δ / 2 := by
      rw [smul_smul]
      have hmul : (1 - L) ^ d * c = Δ / 2 := by dsimp only [c]; field_simp [hpow_pos.ne']
      rw [hmul]; change (Δ / 2) * (1 : ℝ) = Δ / 2; ring
    rw [hval, abs_of_nonneg (by linarith : (0 : ℝ) ≤ Δ / 2)]; simp
  have hqy : q ((resBlock f)^[d] y) = 0 := by
    ext j
    rw [hiter d y]
    change (if |(((1 - L) ^ d • ((-c) • ones)) j)| ≤ Δ / 2 then (0 : ℝ)
      else (((1 - L) ^ d • ((-c) • ones)) j)) = 0
    have hval : (((1 - L) ^ d • ((-c) • ones)) j) = -(Δ / 2) := by
      rw [smul_smul]
      have hmul : (1 - L) ^ d * (-c) = -(Δ / 2) := by dsimp only [c]; field_simp [hpow_pos.ne']
      rw [hmul]; change (-(Δ / 2)) * (1 : ℝ) = -(Δ / 2); ring
    rw [hval, abs_neg, abs_of_nonneg (by linarith : (0 : ℝ) ≤ Δ / 2)]; simp
  have hne : x ≠ y := by
    intro hxy
    have h0 : ‖x - y‖ = 0 := by rw [hxy, sub_self, norm_zero]
    have hpos : 0 < Δ * Real.sqrt (n : ℝ) / (1 - L) ^ d :=
      div_pos (mul_pos hΔ (Real.sqrt_pos.mpr (Nat.cast_pos.mpr hn))) hpow_pos
    linarith
  exact ⟨f, q, x, y, hLip, hq, hne, hdist, hqx.trans hqy.symm⟩

end QuantizedZeroCollision

end ResidualBiLipschitzAndQuantization

end StandaloneProofs.MechanisticInterpretability.NormalizedBallReadoutConvexityAndControlFlip
