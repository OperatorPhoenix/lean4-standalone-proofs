import Mathlib

/-!
# Indefinite Null-Cone Steering, Second-Order Bilinear Control, Compositional Curl Cancellation & Unmasking Rescue

Self-contained Lean 4 formalization of the exact white-box geometry of activation steering,
indefinite quadratic null-cone control, second-order bilinear nullspace projection and rollout
dynamics, compositional 2-face Hodge curl cancellation, and hidden cancellation unmasking with
paired co-scaling rescue:

1. **Section 1 — Self-Contained Prerequisites (Normalization, Unit-Sum GLU Bilinear Operators,
   LoRA Firewall, Residual Homeomorphisms & Higham Summation Bounds):**
   Inlines `normScale`, `normVec`, `prenormRead`, `UnitSumGate`, `gatedAct`, `gluMLP`,
   `bilinearMLP`, `bilinearOp`, `bilinearMatrix`, `loraMerged`, `bilinearMatrix_loraWd_firewall`,
   `resBlock`, `evalResStack`, `resBlockIterateHomeomorph`, `evalResStack_preserves_decision_topology`,
   `prenorm_strict_pos_isPathConnected`, `prenorm_strict_neg_isPathConnected`,
   `sliceParallelogram`, `slice_twoFaceCurl_global_affine_floors`, projected-fan `fanMargin` /
   `grossMass` / `classShare` / `kappa` / `flipRadius`, and Higham's `highamGamma` / `SumTree` /
   `RoundedEval`.
2. **Section 2 — Pre-RMSNorm Radial Saturation, Orthogonal Projection & Quadratic Bilinear Leakage:**
   Exact norm clamping (`‖normVec D 0 z‖ = √D`), strict sphere cap (`‖normVec D eps z‖ < √D`),
   calculus-free `StrictMono` alignment on `ℝ`, exact `O(1 / α²)` saturation identity and ray
   convergence `normVec D eps (x + α • s) → √D • ŝ`, unique unit zero-collateral orthogonal
   projection, exact quadratic shift `2 α ⟨x, H s⟩ + α² ⟨s, H s⟩`, SwiGLU/GeGLU/ReGLU and Pre-Norm
   antipodal steered collateral laws, concrete zero-linear/nonzero-quadratic witness, certified
   Lipschitz safe steering corridor `(α_flip, α_max)`, and span / conflicting-cone impossibilities.
3. **Section 3 — Indefinite Null-Cone Signature Dichotomy, Simultaneous Sylvester Obstruction &
   LoRA Null-Cone Preservation:**
   Exact characterization of `zeroSecondOrderCone H x` (strict superset of `ker H`), definite
   impossibility on `W_protᗮ ∩ (H x)ᗮ`, closed-form quadratic line intersection `Δ = b² - a c ≥ 0`,
   codimension-`≤ 2` indefinite null-cone repair, exact target-gain efficiency lower bound
   `‖w_safe‖ / √(1 + r)` and flip-amplitude ratio `≤ 1 + r / 2`, multi-contrast Sylvester
   obstruction with contrasting `ℝ²` obstruction and `ℝ³` simultaneous-solution witnesses, and
   firewalled `W_down` LoRA invariance of bilinear null cones and signatures.
4. **Section 4 — Second-Order Joint Nullspace Control, Truncated Top-`r` Spectral Residual Law &
   Multi-Step Steered Rollout:**
   Optimal unique unit steerer in `P_linᗮ ∩ ⋂_j ker(H_j)`, truncated top-`r` spectral-projection
   residual ceiling `2 |α| σ ‖P_{>r} x‖ ‖P_{>r} s‖ + α² σ ‖P_{>r} s‖²` with monotone ceiling
   reduction and full-rank annihilation, plus transient exponential basin snap-back vs. persistent
   `(1 - ρ)⁻¹`-amplified lock-in with sharp separation witness.
5. **Section 5 — Compositional 2-Face Hodge Curl Algebra, `H`-Conjugacy Cancellation &
   Curved-Yet-Unfolded Bi-Lipschitz Corridors:**
   Exact quadratic 2-face curl `2 ⟨u, H v⟩`, bilinear GLU curl, `Aᵀ H A` preconditioning and
   `H`-conjugacy cancellation, eigenbasis alignment vs. diagonal bisector amplification `2 (μ₁ - μ₂)`,
   nonlinear 2-layer residual curl decomposition with contractive and nonlinear exact cancellation
   witnesses, closed-form Pre-RMSNorm 2-face curl formula, and arbitrary-curl / zero-disconnection
   (`β₀ = 1`) contractive residual corridors.
6. **Section 6 — Hidden Compositional Cancellation Ratio `κ_curl`, Perturbation Unmasking &
   Paired Co-Scaling Rescue:**
   Exact correspondence `κ_curl = κ = 2 * CS - 1`, exact opposite-sign layer unmasking floors
   `(κ_curl ± 1) / 2`, sharp IEEE-754 Higham rounding sign-flip characterization `γ * κ_curl < 1`,
   clean-forward-equivalent / decision-cell-identical 2-layer networks with arbitrary perturbation
   fragility and unmasked global affine-surrogate floors, common-mode vs. differential-mode
   decomposition, and paired co-scaling rescue (`|ε| * (C / δ₀) → |ε|`) separated against the
   coordinatewise adversarial box.

## Prior Art & Attribution

- **Provenance Badge:** Conditional Reduction / Cross-Domain Bridge + Exact Sharpening /
  Boundary Counterexample.
- **Activation Steering & Representation Engineering:**
  - Alexander Matt Turner, Lisa Thiergart, Gavin Leech, David Udell, Juan J. Vazquez,
    Ulisse Mini & Monte MacDiarmid (2023, `arXiv:2308.10248`), *Activation Addition: Steering
    Language Models Without Optimization*.
  - Andy Zou, Long Phan, Sarah Chen, James Campbell, Phillip Guo, Richard Ren, Alexander Pan,
    Xuwang Yin, Mantas Mazeika, Ann-Kathrin Dombrowski, Shashwat Goel, Nathaniel Li,
    Michael J. Byun, Zifan Wang, Alex Mallen, Steven Basart, Sanmi Koyejo, Dawn Song,
    Matt Fredrikson, J. Zico Kolter & Dan Hendrycks (2023, `arXiv:2310.01405`), *Representation
    Engineering: A Top-Down Approach to AI Transparency*.
  - Nina Rimsky, Nick Gabrieli, Julian Schulz, Meg Tong, Evan Hubinger & Alexander Matt Turner
    (ACL 2024, `arXiv:2312.06681`), *Steering Llama 2 via Contrastive Activation Addition*.
- **Quadratic Forms, Bilinear MLPs & Invertible Residual Topology:**
  - James Joseph Sylvester (Philosophical Magazine, 1852), *A demonstration of the theorem that
    every homogeneous quadratic polynomial is reducible by real orthogonal substitutions to the
    form of a sum of positive and negative squares* (Sylvester's law of inertia).
  - Michael T. Pearce, Thomas Dooms, Alice Rigg, Jose M. Oramas & Lee Sharkey (ICLR 2025,
    `arXiv:2410.08417`), *Bilinear MLPs enable weight-based mechanistic interpretability*.
  - Jens Behrmann, Will Grathwohl, Ricky T. Q. Chen, David Duvenaud & Jörn-Henrik Jacobsen
    (ICML 2019, `arXiv:1811.00995`), *Invertible Residual Networks*.
  - Gregory Naitzat, Andrey Zhitnikov & Lek-Heng Lim (JMLR 2020, `arXiv:2004.06093`),
    *Topology of Deep Neural Networks*.
- **Numerical Cancellation & Paired Co-Scaling:**
  - Nicholas J. Higham (*Accuracy and Stability of Numerical Algorithms*, 2nd ed., SIAM 2002,
    Ch. 3–4) — classical summation condition number `(|a| + |b|) / |a + b|` and order-independent
    `γ_n` rounding bounds.
  - Guangxuan Xiao, Ji Lin, Mickael Seznec, Hao Wu, Julien Demouth & Song Han (ICML 2023,
    `arXiv:2211.10438`), *SmoothQuant: Accurate and Efficient Post-Training Quantization for Large
    Language Models* (paired activation/weight rescaling invariance).
- **LoRA & Orthogonal Subspace Adaptation:**
  - Edward J. Hu, Yelong Shen, Phillip Wallis, Zeyuan Allen-Zhu, Yuanzhi Li, Shean Wang,
    Lu Wang & Weizhu Chen (ICLR 2022, `arXiv:2106.09685`), *LoRA: Low-Rank Adaptation of Large
    Language Models*.

## Scope & Non-Claims

- **Indefiniteness Hypothesis Boundary:** Indefinite null-cone steering requires indefiniteness of
  the quadratic operator *restricted to the protected orthogonal complement*
  `W_protᗮ ∩ (H x)ᗮ`. Multi-neuron SwiGLU quadratic forms are **not** guaranteed to be indefinite
  without structural assumptions (for example, two non-collinear `(1+, 1-)` rank-2 neurons in `ℝ²`
  can sum to a strictly positive definite operator such as `3 I₂ ≻ 0`, blocking all nonzero
  null-cone steering).
- **Even-Part vs. Odd-Part Scope:** Zero-collateral guarantees proved for symmetric bilinear
  operators `H_v` govern the exact antipodal even part `GLU(x) + GLU(-x)` of bias-free
  `UnitSumGate` GLU layers (`SwiGLU`, `GeGLU`, `ReGLU`); they do **not** automatically cancel the
  odd higher-order gate residual (`tanh(z / 2)` for SwiGLU, `|z|` for ReGLU) at large steering
  amplitude `α`.
- **Single-Layer vs. Multi-Layer Scope:** Single-layer Pre-RMSNorm saturation, null-cone repair,
  and 2-layer compositional curl cancellation / unmasking formulas are proved as exact algebraic
  and topological laws for the specified operators and residual compositions; they do not claim
  universal absence of higher-order cross-layer drift in unconstrained deep networks.
- **Pure Mathematical Law Extent:** All results are symbolic over arbitrary real inner-product /
  Banach spaces, finite index sets, and matrix dimensions, with zero empirical data, external
  weights, or unverified axioms.
-/

set_option autoImplicit false

namespace StandaloneProofs.ModelEditingAndSafety.IndefiniteNullConeSteeringAndCancellationUnmasking

open scoped BigOperators Matrix
open Finset Filter Topology Metric

noncomputable section

/-! ## Section 1: Self-Contained Prerequisites -/

section Prerequisites

/-! ### 1A. Normalization Scale, Pre-Norm Readout & Path-Connectedness -/

section NormAndPreNorm

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- RMSNorm denominator scale `σ(z) = √(ε + ‖z‖² / D)`. -/
def normScale (D eps : ℝ) (z : E) : ℝ :=
  Real.sqrt (eps + ‖z‖ ^ 2 / D)

/-- Pre-RMSNorm normalized vector `z / σ(z)`. -/
def normVec (D eps : ℝ) (z : E) : E :=
  (normScale D eps z)⁻¹ • z

/-- Pre-Norm affine readout `b + ⟨w, z⟩ / σ(z)`. -/
def prenormRead (D eps : ℝ) (w : E) (b : ℝ) (z : E) : ℝ :=
  b + inner ℝ w z / normScale D eps z

omit [InnerProductSpace ℝ E] in
theorem normScale_pos {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (z : E) :
    0 < normScale D eps z :=
  Real.sqrt_pos.mpr (by positivity)

omit [InnerProductSpace ℝ E] in
theorem normScale_sq {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps) (z : E) :
    (normScale D eps z) ^ 2 = eps + ‖z‖ ^ 2 / D :=
  Real.sq_sqrt (add_nonneg heps (div_nonneg (sq_nonneg _) hD.le))

omit [InnerProductSpace ℝ E] in
theorem normScale_neg (D eps : ℝ) (z : E) :
    normScale D eps (-z) = normScale D eps z := by
  unfold normScale; rw [norm_neg]

theorem normVec_neg (D eps : ℝ) (z : E) :
    normVec D eps (-z) = -normVec D eps z := by
  unfold normVec; rw [normScale_neg, smul_neg]

/-- `z ↦ √(ε + ‖z‖² / D)` is convex on every real inner-product space. -/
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
    simpa [norm_smul, Real.norm_eq_abs, abs_of_nonneg hα, abs_of_nonneg hβ] using
      norm_add_le (α • x) (β • y)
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

/-- For nonpositive bias `b ≤ 0`, the strict Pre-Norm positive region is convex. -/
theorem prenorm_strict_pos_convex_of_nonpos_bias {D eps b : ℝ} {w : E}
    (hD : 0 < D) (heps : 0 < eps) (hb : b ≤ 0) :
    Convex ℝ {x : E | 0 < prenormRead D eps w b x} := by
  intro x hx y hy α β hα hβ hαβ
  have hiff : ∀ z : E, 0 < prenormRead D eps w b z ↔ (-b) * normScale D eps z < inner ℝ w z := by
    intro z
    have hσ : 0 < normScale D eps z := normScale_pos hD heps z
    change 0 < b + inner ℝ w z / normScale D eps z ↔ _
    constructor
    · intro h; exact (lt_div_iff₀ hσ).mp (by linarith)
    · intro h; have h1 := (lt_div_iff₀ hσ).mpr h; linarith
  have hx' := (hiff x).mp hx
  have hy' := (hiff y).mp hy
  rw [Set.mem_setOf_eq, hiff]
  have hσ_conv : normScale D eps (α • x + β • y) ≤ α * normScale D eps x + β * normScale D eps y :=
    (normScale_convex (E := E) hD heps.le).2 (Set.mem_univ x) (Set.mem_univ y) hα hβ hαβ
  have h1 : (-b) * normScale D eps (α • x + β • y) ≤
      α * ((-b) * normScale D eps x) + β * ((-b) * normScale D eps y) := by
    nlinarith [mul_le_mul_of_nonneg_left hσ_conv (neg_nonneg.mpr hb)]
  have hinner : inner ℝ w (α • x + β • y) = α * inner ℝ w x + β * inner ℝ w y := by
    rw [inner_add_right, real_inner_smul_right, real_inner_smul_right]
  rw [hinner]
  rcases eq_or_lt_of_le hα with rfl | hαp
  · have hβ1 : β = 1 := by linarith
    subst hβ1; linarith
  · have hstrict : α * ((-b) * normScale D eps x) + β * ((-b) * normScale D eps y) <
        α * inner ℝ w x + β * inner ℝ w y :=
      add_lt_add_of_lt_of_le (mul_lt_mul_of_pos_left hx' hαp)
        (mul_le_mul_of_nonneg_left hy'.le hβ)
    exact lt_of_le_of_lt h1 hstrict

/-- Positive-ray invariance of biased Pre-Norm positive regions (`b > 0`). -/
theorem prenorm_pos_ray_invariant {D eps b : ℝ} {w : E}
    (hD : 0 < D) (heps : 0 < eps) (hb : 0 < b)
    {x : E} (hx : 0 < prenormRead D eps w b x) {t : ℝ} (ht : 0 ≤ t) :
    0 < prenormRead D eps w b (x + t • w) := by
  have hσx : 0 < normScale D eps x := normScale_pos hD heps x
  have hσxt : 0 < normScale D eps (x + t • w) := normScale_pos hD heps (x + t • w)
  have hinner_xt : inner ℝ w (x + t • w) = inner ℝ w x + t * ‖w‖ ^ 2 := by
    rw [inner_add_right, real_inner_smul_right, real_inner_self_eq_norm_sq]
  by_cases hnonneg : 0 ≤ inner ℝ w (x + t • w)
  · change 0 < b + inner ℝ w (x + t • w) / normScale D eps (x + t • w)
    linarith [div_nonneg hnonneg hσxt.le]
  · have hneg_xt : inner ℝ w (x + t • w) < 0 := not_le.mp hnonneg
    have hneg_x : inner ℝ w x < 0 := by nlinarith [sq_nonneg ‖w‖]
    by_cases hsat : ‖w‖ * Real.sqrt D ≤ b
    · have hcs : |inner ℝ w (x + t • w)| ≤ ‖w‖ * ‖x + t • w‖ := abs_real_inner_le_norm w _
      have hb2 : ‖w‖ ^ 2 * D ≤ b ^ 2 := by
        have h1 : (‖w‖ * Real.sqrt D) ^ 2 ≤ b ^ 2 := pow_le_pow_left₀ (by positivity) hsat 2
        rwa [mul_pow, Real.sq_sqrt hD.le] at h1
      have hσ2 : (normScale D eps (x + t • w)) ^ 2 = eps + ‖x + t • w‖ ^ 2 / D :=
        normScale_sq hD heps.le (x + t • w)
      have hsq_lt : (‖w‖ * ‖x + t • w‖) ^ 2 < (b * normScale D eps (x + t • w)) ^ 2 := by
        rw [mul_pow, mul_pow, hσ2]
        have hdiv : ‖w‖ ^ 2 * ‖x + t • w‖ ^ 2 ≤ b ^ 2 * (‖x + t • w‖ ^ 2 / D) := by
          rw [mul_div_assoc', le_div_iff₀ hD]
          have : ‖w‖ ^ 2 * ‖x + t • w‖ ^ 2 * D = (‖w‖ ^ 2 * D) * ‖x + t • w‖ ^ 2 := by ring
          rw [this]; exact mul_le_mul_of_nonneg_right hb2 (sq_nonneg _)
        nlinarith [mul_pos (sq_pos_of_pos hb) heps]
      have hlt_abs : |inner ℝ w (x + t • w)| < b * normScale D eps (x + t • w) := by
        have hlt_n : ‖w‖ * ‖x + t • w‖ < b * normScale D eps (x + t • w) := by
          nlinarith [show 0 ≤ ‖w‖ * ‖x + t • w‖ by positivity,
            show 0 ≤ b * normScale D eps (x + t • w) by positivity,
            sq_nonneg (b * normScale D eps (x + t • w) - ‖w‖ * ‖x + t • w‖)]
        exact lt_of_le_of_lt hcs hlt_n
      have hneg_lt : -(b * normScale D eps (x + t • w)) < inner ℝ w (x + t • w) := by
        linarith [neg_abs_le (inner ℝ w (x + t • w))]
      change 0 < b + inner ℝ w (x + t • w) / normScale D eps (x + t • w)
      have hdiv : -b < inner ℝ w (x + t • w) / normScale D eps (x + t • w) :=
        (lt_div_iff₀ hσxt).mpr (by linarith)
      linarith
    · have hact : b < ‖w‖ * Real.sqrt D := not_le.mp hsat
      have hcoef : 0 < D * ‖w‖ ^ 2 - b ^ 2 := by
        have h1 : b ^ 2 < (‖w‖ * Real.sqrt D) ^ 2 := by nlinarith [Real.sqrt_nonneg D]
        rw [mul_pow, Real.sq_sqrt hD.le] at h1; linarith
      have hσx2 : (normScale D eps x) ^ 2 = eps + ‖x‖ ^ 2 / D := normScale_sq hD heps.le x
      have hσxt2 : (normScale D eps (x + t • w)) ^ 2 = eps + ‖x + t • w‖ ^ 2 / D :=
        normScale_sq hD heps.le (x + t • w)
      have hx_mul : -(b * normScale D eps x) < inner ℝ w x := by
        change 0 < b + inner ℝ w x / normScale D eps x at hx
        have h1 : -b < inner ℝ w x / normScale D eps x := by linarith
        have h2 := (lt_div_iff₀ hσx).mp h1
        linarith
      have hx_sq : D * (inner ℝ w x) ^ 2 - b ^ 2 * ‖x‖ ^ 2 < D * eps * b ^ 2 := by
        have hlt1 : (-inner ℝ w x) ^ 2 < (b * normScale D eps x) ^ 2 := by
          nlinarith [mul_pos hb hσx]
        rw [neg_sq, mul_pow, hσx2] at hlt1
        have hmul := mul_lt_mul_of_pos_left hlt1 hD
        have hclean : D * (b ^ 2 * (eps + ‖x‖ ^ 2 / D)) = D * eps * b ^ 2 + b ^ 2 * ‖x‖ ^ 2 := by
          field_simp [hD.ne']
        rw [hclean] at hmul; linarith
      have hnorm_diff : ‖x + t • w‖ ^ 2 - ‖x‖ ^ 2 = t * (2 * inner ℝ w x + t * ‖w‖ ^ 2) := by
        rw [norm_add_sq_real, norm_smul, Real.norm_eq_abs, abs_of_nonneg ht,
          real_inner_smul_right, real_inner_comm]; ring
      have hinner_diff : (inner ℝ w (x + t • w)) ^ 2 - (inner ℝ w x) ^ 2 =
          ‖w‖ ^ 2 * (t * (2 * inner ℝ w x + t * ‖w‖ ^ 2)) := by
        rw [hinner_xt]; ring
      have hdelta : (D * (inner ℝ w (x + t • w)) ^ 2 - b ^ 2 * ‖x + t • w‖ ^ 2) -
          (D * (inner ℝ w x) ^ 2 - b ^ 2 * ‖x‖ ^ 2) =
          (D * ‖w‖ ^ 2 - b ^ 2) * (t * (2 * inner ℝ w x + t * ‖w‖ ^ 2)) := by
        linear_combination D * hinner_diff - b ^ 2 * hnorm_diff
      have hnonpos : (D * ‖w‖ ^ 2 - b ^ 2) * (t * (2 * inner ℝ w x + t * ‖w‖ ^ 2)) ≤ 0 :=
        mul_nonpos_of_nonneg_of_nonpos hcoef.le (mul_nonpos_of_nonneg_of_nonpos ht (by linarith))
      have hxt_sq : (inner ℝ w (x + t • w)) ^ 2 < (b * normScale D eps (x + t • w)) ^ 2 := by
        have h1 : D * (inner ℝ w (x + t • w)) ^ 2 < D * (b ^ 2 * (eps + ‖x + t • w‖ ^ 2 / D)) := by
          have hclean : D * (b ^ 2 * (eps + ‖x + t • w‖ ^ 2 / D)) =
              D * eps * b ^ 2 + b ^ 2 * ‖x + t • w‖ ^ 2 := by field_simp [hD.ne']
          rw [hclean]; linarith
        have h2 := lt_of_mul_lt_mul_left h1 hD.le
        rwa [mul_pow, hσxt2]
      have hxt_mul : -(b * normScale D eps (x + t • w)) < inner ℝ w (x + t • w) := by
        nlinarith [mul_pos hb hσxt,
          sq_nonneg (b * normScale D eps (x + t • w) + inner ℝ w (x + t • w))]
      change 0 < b + inner ℝ w (x + t • w) / normScale D eps (x + t • w)
      have hdiv : -b < inner ℝ w (x + t • w) / normScale D eps (x + t • w) :=
        (lt_div_iff₀ hσxt).mpr (by linarith)
      linarith

/-- Universal path-connectedness of Pre-Norm positive regions across all bias regimes. -/
theorem prenorm_strict_pos_isPathConnected {D eps b : ℝ} {w : E}
    (hD : 0 < D) (heps : 0 < eps) (hw : w ≠ 0)
    (hne : {x : E | 0 < prenormRead D eps w b x}.Nonempty) :
    IsPathConnected {x : E | 0 < prenormRead D eps w b x} := by
  rcases le_or_gt b 0 with hb | hb
  · exact (prenorm_strict_pos_convex_of_nonpos_bias hD heps hb).isPathConnected hne
  · obtain ⟨x₀, hx₀⟩ := hne
    refine ⟨x₀, hx₀, fun x hx => ?_⟩
    have hwn2 : 0 < ‖w‖ ^ 2 := sq_pos_of_pos (norm_pos_iff.mpr hw)
    let t₀ : ℝ := max 0 (-inner ℝ w x₀ / ‖w‖ ^ 2)
    let t₁ : ℝ := max 0 (-inner ℝ w x / ‖w‖ ^ 2)
    let y₀ : E := x₀ + t₀ • w
    let y₁ : E := x + t₁ • w
    have hjoin1 : JoinedIn {z : E | 0 < prenormRead D eps w b z} x₀ y₀ := by
      refine ⟨{
        toFun := fun s => x₀ + ((s : ℝ) * t₀) • w
        continuous_toFun := continuous_const.add
          (((continuous_subtype_val.mul continuous_const).smul continuous_const))
        source' := by simp
        target' := by simp [y₀] }, fun s => ?_⟩
      exact prenorm_pos_ray_invariant hD heps hb hx₀ (mul_nonneg s.2.1 (le_max_left 0 _))
    have hjoin3 : JoinedIn {z : E | 0 < prenormRead D eps w b z} x y₁ := by
      refine ⟨{
        toFun := fun s => x + ((s : ℝ) * t₁) • w
        continuous_toFun := continuous_const.add
          (((continuous_subtype_val.mul continuous_const).smul continuous_const))
        source' := by simp
        target' := by simp [y₁] }, fun s => ?_⟩
      exact prenorm_pos_ray_invariant hD heps hb hx (mul_nonneg s.2.1 (le_max_left 0 _))
    have hy₀_nn : 0 ≤ inner ℝ w y₀ := by
      dsimp only [y₀, t₀]
      rw [inner_add_right, real_inner_smul_right, real_inner_self_eq_norm_sq]
      have hmul := mul_le_mul_of_nonneg_right (le_max_right 0 (-inner ℝ w x₀ / ‖w‖ ^ 2)) hwn2.le
      rw [div_mul_cancel₀ _ hwn2.ne'] at hmul; linarith
    have hy₁_nn : 0 ≤ inner ℝ w y₁ := by
      dsimp only [y₁, t₁]
      rw [inner_add_right, real_inner_smul_right, real_inner_self_eq_norm_sq]
      have hmul := mul_le_mul_of_nonneg_right (le_max_right 0 (-inner ℝ w x / ‖w‖ ^ 2)) hwn2.le
      rw [div_mul_cancel₀ _ hwn2.ne'] at hmul; linarith
    have hjoin2 : JoinedIn {z : E | 0 < prenormRead D eps w b z} y₀ y₁ := by
      refine ⟨{
        toFun := fun s => (1 - (s : ℝ)) • y₀ + (s : ℝ) • y₁
        continuous_toFun := ((continuous_const.sub continuous_subtype_val).smul continuous_const).add
          (continuous_subtype_val.smul continuous_const)
        source' := by simp
        target' := by simp }, fun s => ?_⟩
      change 0 < b + inner ℝ w ((1 - (s : ℝ)) • y₀ + (s : ℝ) • y₁) /
        normScale D eps ((1 - (s : ℝ)) • y₀ + (s : ℝ) • y₁)
      have hinner_nn : 0 ≤ inner ℝ w ((1 - (s : ℝ)) • y₀ + (s : ℝ) • y₁) := by
        rw [inner_add_right, real_inner_smul_right, real_inner_smul_right]
        exact add_nonneg (mul_nonneg (sub_nonneg.mpr s.2.2) hy₀_nn) (mul_nonneg s.2.1 hy₁_nn)
      have hdiv_nn : 0 ≤ inner ℝ w ((1 - (s : ℝ)) • y₀ + (s : ℝ) • y₁) /
          normScale D eps ((1 - (s : ℝ)) • y₀ + (s : ℝ) • y₁) :=
        div_nonneg hinner_nn (normScale_pos hD heps ((1 - (s : ℝ)) • y₀ + (s : ℝ) • y₁)).le
      linarith
    exact (hjoin1.trans hjoin2).trans hjoin3.symm

/-- Universal path-connectedness of Pre-Norm negative regions across all bias regimes. -/
theorem prenorm_strict_neg_isPathConnected {D eps b : ℝ} {w : E}
    (hD : 0 < D) (heps : 0 < eps) (hw : w ≠ 0)
    (hne : {x : E | prenormRead D eps w b x < 0}.Nonempty) :
    IsPathConnected {x : E | prenormRead D eps w b x < 0} := by
  have hset : {x : E | prenormRead D eps w b x < 0} =
      {x : E | 0 < prenormRead D eps (-w) (-b) x} := by
    ext x; simp only [Set.mem_setOf_eq]; unfold prenormRead
    rw [inner_neg_left, neg_div]; constructor <;> intro h <;> linarith
  rw [hset] at hne ⊢
  exact prenorm_strict_pos_isPathConnected hD heps (neg_ne_zero.mpr hw) hne

end NormAndPreNorm

/-! ### 1B. Unit-Sum GLU Bilinear Operators, Coordinate Matrices & LoRA Firewall -/

section GLUBilinearAndLoRA

/-- A gate function `ψ : ℝ → ℝ` satisfies the unit-sum parity law `ψ z + ψ (-z) = 1`. -/
def UnitSumGate (ψ : ℝ → ℝ) : Prop :=
  ∀ z : ℝ, ψ z + ψ (-z) = 1

/-- Gated activation `z ↦ z * ψ z`. -/
def gatedAct (ψ : ℝ → ℝ) (z : ℝ) : ℝ :=
  z * ψ z

/-- Single GLU neuron write `x ↦ (act ⟨w, x⟩ * ⟨u, x⟩) • d`. -/
def gluWrite {U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    (act : ℝ → ℝ) (w u : U) (d : D) (x : U) : D :=
  (act (inner ℝ w x) * inner ℝ u x) • d

/-- Multi-neuron GLU MLP over a finite index set `s`. -/
def gluMLP {J U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    (s : Finset J) (act : ℝ → ℝ) (w u : J → U) (d : J → D) (x : U) : D :=
  ∑ j ∈ s, gluWrite act (w j) (u j) (d j) x

/-- Multi-neuron pure bilinear MLP `x ↦ ∑_j (⟨w_j, x⟩ * ⟨u_j, x⟩) • d_j`. -/
def bilinearMLP {J U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    (s : Finset J) (w u : J → U) (d : J → D) (x : U) : D :=
  ∑ j ∈ s, (inner ℝ (w j) x * inner ℝ (u j) x) • d j

theorem glu_even_eq_bilinear {J U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u : J → U) (d : J → D) (x : U) :
    gluMLP s (gatedAct ψ) w u d x + gluMLP s (gatedAct ψ) w u d (-x) =
      bilinearMLP s w u d x := by
  unfold gluMLP bilinearMLP
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun j _ => ?_
  unfold gluWrite gatedAct
  rw [inner_neg_right, inner_neg_right, ← add_smul]
  congr 1
  linear_combination (inner ℝ (w j) x * inner ℝ (u j) x) * hψ (inner ℝ (w j) x)

theorem bilinearMLP_smul {J U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    (s : Finset J) (w u : J → U) (d : J → D) (t : ℝ) (x : U) :
    bilinearMLP s w u d (t • x) = (t ^ 2) • bilinearMLP s w u d x := by
  unfold bilinearMLP
  rw [Finset.smul_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_right, real_inner_smul_right, smul_smul]; congr 1; ring

/-- Bias-free pre-norm normalized activation `x ↦ Γ (C x / σ(C x))`. -/
def prenormVec {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (x : E) : E :=
  Γ (normVec D eps (C x))

/-- Bias-free Pre-Norm GLU residual block `B(x) = x + GLU(Γ (C x / σ(C x)))`. -/
def prenormGLUResidual {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (s : Finset J)
    (act : ℝ → ℝ) (w u d : J → E) (x : E) : E :=
  x + gluMLP s act w u d (prenormVec D eps C Γ x)

/-- Symmetric bilinear interaction operator `H_v : E →ₗ[ℝ] E` associated to readout direction `v`:
`H_v(x) = (1/2) ∑_{j ∈ s} ⟨v, d_j⟩ (⟨w_j, x⟩ u_j + ⟨u_j, x⟩ w_j)`. -/
def bilinearOp {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (s : Finset J) (w u d : J → E) (v : E) : E →ₗ[ℝ] E :=
  ∑ j ∈ s, (inner ℝ v (d j) / 2) •
    ((innerSL ℝ (w j)).toLinearMap.smulRight (u j) +
      (innerSL ℝ (u j)).toLinearMap.smulRight (w j))

theorem bilinearOp_apply {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (s : Finset J) (w u d : J → E) (v x : E) :
    bilinearOp s w u d v x =
      ∑ j ∈ s, (inner ℝ v (d j) / 2) •
        (inner ℝ (w j) x • u j + inner ℝ (u j) x • w j) := by
  simp [bilinearOp, LinearMap.sum_apply, LinearMap.smul_apply, LinearMap.add_apply,
    LinearMap.smulRight_apply]

theorem bilinearOp_isSymmetric {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (s : Finset J) (w u d : J → E) (v : E) :
    (bilinearOp s w u d v).IsSymmetric := fun x y => by
  rw [bilinearOp_apply, bilinearOp_apply, sum_inner, inner_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_left, real_inner_smul_right, inner_add_left, inner_add_right,
    real_inner_smul_left, real_inner_smul_left, real_inner_smul_right, real_inner_smul_right,
    real_inner_comm (u j) x, real_inner_comm (w j) x]
  ring

theorem inner_bilinearMLP_eq_bilinearOp {J E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] (s : Finset J) (w u d : J → E) (v x : E) :
    inner ℝ v (bilinearMLP s w u d x) = inner ℝ x (bilinearOp s w u d v x) := by
  unfold bilinearMLP
  rw [bilinearOp_apply, inner_sum, inner_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_right, real_inner_smul_right, inner_add_right,
    real_inner_smul_right, real_inner_smul_right,
    real_inner_comm x (u j), real_inner_comm x (w j)]
  ring

theorem inner_glu_even_eq_bilinearOp {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (w u d : J → E) (v x : E) :
    inner ℝ v (gluMLP s (gatedAct ψ) w u d x + gluMLP s (gatedAct ψ) w u d (-x)) =
      inner ℝ x (bilinearOp s w u d v x) := by
  rw [glu_even_eq_bilinear s hψ, inner_bilinearMLP_eq_bilinearOp]

theorem inner_prenorm_antipodal_eq_bilinearOp {J E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps)
    (C Γ : E →ₗ[ℝ] E) (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → E) (v x : E) :
    inner ℝ v (prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d x +
        prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (-x)) =
      (eps + ‖C x‖ ^ 2 / D)⁻¹ * inner ℝ (Γ (C x)) (bilinearOp s w u d v (Γ (C x))) := by
  have hneg : prenormVec D eps C Γ (-x) = -prenormVec D eps C Γ x := by
    unfold prenormVec; rw [map_neg, normVec_neg, map_neg]
  have hscale : prenormVec D eps C Γ x = (normScale D eps (C x))⁻¹ • Γ (C x) := by
    unfold prenormVec normVec; rw [map_smul]
  have hskip :
      prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d x +
        prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (-x) =
      (eps + ‖C x‖ ^ 2 / D)⁻¹ • bilinearMLP s w u d (Γ (C x)) := by
    unfold prenormGLUResidual
    have h1 : (x + gluMLP s (gatedAct ψ) w u d (prenormVec D eps C Γ x)) +
        (-x + gluMLP s (gatedAct ψ) w u d (prenormVec D eps C Γ (-x))) =
      gluMLP s (gatedAct ψ) w u d (prenormVec D eps C Γ x) +
        gluMLP s (gatedAct ψ) w u d (-(prenormVec D eps C Γ x)) := by rw [hneg]; abel
    rw [h1, glu_even_eq_bilinear s hψ, hscale, bilinearMLP_smul, inv_pow, normScale_sq hD heps (C x)]
  rw [hskip, real_inner_smul_right, inner_bilinearMLP_eq_bilinearOp]

/-- Bias-free matrix GLU block `x ↦ W_d ((W_g x) ⊙ ψ(W_g x) ⊙ (W_u x))`. -/
def gluMatrix {m n p : ℕ} (ψ : ℝ → ℝ) (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) : Fin p → ℝ :=
  Wd.mulVec fun i => gatedAct ψ (Wg.mulVec x i) * Wu.mulVec x i

/-- Bias-free matrix pure bilinear block `x ↦ W_d ((W_g x) ⊙ (W_u x))`. -/
def bilinearMLPMatrix {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) : Fin p → ℝ :=
  Wd.mulVec (Wg.mulVec x * Wu.mulVec x)

/-- Symmetric coordinate bilinear interaction matrix `H_v ∈ ℝ^{n × n}`:
`(H_v)_{ab} = (1/2) ∑_i (vᵀ W_d)_i ((W_g)_{ia} (W_u)_{ib} + (W_u)_{ia} (W_g)_{ib})`. -/
def bilinearMatrix {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ) : Matrix (Fin n) (Fin n) ℝ :=
  Matrix.of fun a b =>
    (1 / 2 : ℝ) * ∑ i : Fin m,
      (∑ r : Fin p, v r * Wd r i) * (Wg i a * Wu i b + Wu i a * Wg i b)

theorem bilinearMatrix_isSymm {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ) :
    (bilinearMatrix Wg Wu Wd v).IsSymm := by
  ext a b
  simp only [Matrix.transpose_apply, bilinearMatrix, Matrix.of_apply]
  exact congrArg _ (Finset.sum_congr rfl fun _ _ => by ring)

theorem dotProduct_gluMatrix_even_eq_bilinearMatrix {m n p : ℕ} {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (v : Fin p → ℝ) (x : Fin n → ℝ) :
    dotProduct v (gluMatrix ψ Wg Wu Wd x + gluMatrix ψ Wg Wu Wd (-x)) =
      dotProduct x ((bilinearMatrix Wg Wu Wd v).mulVec x) := by
  have heven : gluMatrix ψ Wg Wu Wd x + gluMatrix ψ Wg Wu Wd (-x) =
      bilinearMLPMatrix Wg Wu Wd x := by
    unfold gluMatrix bilinearMLPMatrix
    rw [← Matrix.mulVec_add]; congr 1; funext i
    simp only [Pi.add_apply, Pi.mul_apply, Matrix.mulVec_neg, Pi.neg_apply, gatedAct]
    linear_combination (Wg.mulVec x i * Wu.mulVec x i) * hψ (Wg.mulVec x i)
  rw [heven]
  simp only [bilinearMLPMatrix, bilinearMatrix, dotProduct, Matrix.mulVec, Pi.mul_apply,
    Matrix.of_apply]
  have hlhs :
      ∑ r : Fin p, v r * ∑ i : Fin m, Wd r i *
          ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)) =
        ∑ i : Fin m, (∑ r : Fin p, v r * Wd r i) *
          ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)) := by
    have hpush : ∀ r : Fin p,
        v r * ∑ i : Fin m, Wd r i * ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)) =
          ∑ i : Fin m, v r * (Wd r i * ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b))) :=
      fun _ => Finset.mul_sum ..
    rw [Finset.sum_congr rfl fun r _ => hpush r, Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.sum_congr rfl fun r _ => (mul_assoc (v r) (Wd r i) _).symm, ← Finset.sum_mul]
  have hrhs :
      ∑ a : Fin n, x a * ∑ b : Fin n,
          ((1 / 2 : ℝ) * ∑ i : Fin m,
            (∑ r : Fin p, v r * Wd r i) * (Wg i a * Wu i b + Wu i a * Wg i b)) * x b =
        ∑ i : Fin m, (∑ r : Fin p, v r * Wd r i) *
          ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)) := by
    have hpull :
        ∑ a : Fin n, x a * ∑ b : Fin n,
            ((1 / 2 : ℝ) * ∑ i : Fin m,
              (∑ r : Fin p, v r * Wd r i) * (Wg i a * Wu i b + Wu i a * Wg i b)) * x b =
          ∑ a : Fin n, ∑ b : Fin n, ∑ i : Fin m,
            (1 / 2 : ℝ) * (∑ r : Fin p, v r * Wd r i) *
              ((Wg i a * x a) * (Wu i b * x b) + (Wu i a * x a) * (Wg i b * x b)) := by
      refine Finset.sum_congr rfl fun a _ => ?_
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun b _ => ?_
      rw [Finset.mul_sum, Finset.sum_mul, Finset.mul_sum]
      exact Finset.sum_congr rfl fun _ _ => by ring
    rw [hpull, Finset.sum_congr rfl fun _ _ => Finset.sum_comm, Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => ?_
    set c := ∑ r : Fin p, v r * Wd r i
    have hprod : ∀ (f g : Fin n → ℝ),
        (∑ a : Fin n, f a) * (∑ b : Fin n, g b) = ∑ a : Fin n, ∑ b : Fin n, f a * g b :=
      fun f g => by rw [Finset.sum_mul]; exact Finset.sum_congr rfl fun _ _ => Finset.mul_sum _ _ _
    have hfac :
        ∑ a : Fin n, ∑ b : Fin n, (1 / 2 : ℝ) * c *
            ((Wg i a * x a) * (Wu i b * x b) + (Wu i a * x a) * (Wg i b * x b)) =
          (1 / 2 : ℝ) * c *
            ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b) +
              (∑ a : Fin n, Wu i a * x a) * (∑ b : Fin n, Wg i b * x b)) := by
      rw [hprod, hprod, ← Finset.sum_add_distrib]
      simp_rw [← Finset.sum_add_distrib, Finset.mul_sum]
    rw [hfac]; ring
  rw [hlhs, hrhs]

/-- Rank-`≤ r` merged LoRA weight matrix `W + scale • (B * A)`. -/
def loraMerged {p r n : ℕ} (W : Matrix (Fin p) (Fin n) ℝ) (scale : ℝ)
    (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) : Matrix (Fin p) (Fin n) ℝ :=
  W + scale • (B * A)

/-- White-box `W_down` LoRA firewall: if `Bᵀ *ᵥ v = 0`, then `bilinearMatrix` is unchanged. -/
theorem bilinearMatrix_loraWd_firewall {m n p r : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (scale : ℝ)
    (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin m) ℝ)
    {v : Fin p → ℝ} (hker : Bᵀ.mulVec v = 0) :
    bilinearMatrix Wg Wu (loraMerged Wd scale B A) v = bilinearMatrix Wg Wu Wd v := by
  ext a b
  simp only [bilinearMatrix, loraMerged, Matrix.of_apply, Matrix.add_apply, Matrix.smul_apply,
    smul_eq_mul, Matrix.mul_apply]
  congr 1
  refine Finset.sum_congr rfl fun i _ => ?_
  congr 1
  have hzero : ∑ r' : Fin p, v r' * (scale * ∑ k : Fin r, B r' k * A k i) = 0 := by
    calc ∑ r' : Fin p, v r' * (scale * ∑ k : Fin r, B r' k * A k i)
        = ∑ r' : Fin p, ∑ k : Fin r, scale * (B r' k * v r' * A k i) := by
          refine Finset.sum_congr rfl fun r' _ => ?_
          rw [← mul_assoc, Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring
      _ = ∑ k : Fin r, ∑ r' : Fin p, scale * (B r' k * v r' * A k i) := Finset.sum_comm
      _ = scale * ∑ k : Fin r, (Bᵀ.mulVec v k) * A k i := by
          rw [Finset.mul_sum]
          refine Finset.sum_congr rfl fun k _ => ?_
          simp only [Matrix.mulVec, dotProduct, Matrix.transpose_apply, Finset.sum_mul,
            Finset.mul_sum]
      _ = 0 := by rw [hker]; simp
  calc ∑ r' : Fin p, v r' * (Wd r' i + scale * ∑ k : Fin r, B r' k * A k i)
      = (∑ r' : Fin p, v r' * Wd r' i) +
          ∑ r' : Fin p, v r' * (scale * ∑ k : Fin r, B r' k * A k i) := by
        rw [← Finset.sum_add_distrib]
        exact Finset.sum_congr rfl fun r' _ => by ring
    _ = ∑ r' : Fin p, v r' * Wd r' i := by rw [hzero, add_zero]

end GLUBilinearAndLoRA

/-! ### 1C. Lipschitz Margin Balls, Residual Homeomorphisms, Decision Cells & 2-Face Floors -/

section TopologyAndResidualPrereqs

/-- Any `L`-Lipschitz margin `M` stays positive on `closedBall x₀ r` whenever `L * r < M x₀`. -/
theorem lipschitz_margin_ball_slack_and_pos {E : Type*} [NormedAddCommGroup E]
    {M : E → ℝ} {L r : ℝ} {x₀ : E} (hL : 0 ≤ L)
    (hLip : ∀ u v : E, |M u - M v| ≤ L * ‖u - v‖) (hcert : L * r < M x₀)
    (x : E) (hx : x ∈ Metric.closedBall x₀ r) :
    M x₀ - L * r ≤ M x ∧ 0 < M x := by
  have hx' : ‖x - x₀‖ ≤ r := by simpa [Metric.mem_closedBall, dist_eq_norm] using hx
  have h1 : |M x - M x₀| ≤ L * r := (hLip x x₀).trans (mul_le_mul_of_nonneg_left hx' hL)
  have hlo : M x₀ - L * r ≤ M x := by linarith [(abs_le.mp h1).1]
  exact ⟨hlo, by linarith⟩

/-- Residual block `B(x) = x + f(x)`. -/
def resBlock {E : Type*} [NormedAddCommGroup E] (f : E → E) (x : E) : E :=
  x + f x

/-- Sequential composition of residual blocks `[f₁, …, f_d]`. -/
def evalResStack {E : Type*} [NormedAddCommGroup E] : List (E → E) → E → E
  | [], x => x
  | f :: fs, x => evalResStack fs (resBlock f x)

theorem resBlock_bilipschitz {E : Type*} [NormedAddCommGroup E] {f : E → E} {L : ℝ}
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) (x y : E) :
    (1 - L) * ‖x - y‖ ≤ ‖resBlock f x - resBlock f y‖ ∧
      ‖resBlock f x - resBlock f y‖ ≤ (1 + L) * ‖x - y‖ := by
  have hdiff : resBlock f x - resBlock f y = (x - y) + (f x - f y) := by unfold resBlock; abel
  rw [hdiff]
  have hf := hLip x y
  constructor
  · have htri : ‖x - y‖ - ‖f x - f y‖ ≤ ‖(x - y) + (f x - f y)‖ := by
      have h := norm_sub_norm_le (x - y) (-(f x - f y))
      rw [sub_neg_eq_add, norm_neg] at h; exact h
    linarith
  · linarith [norm_add_le (x - y) (f x - f y)]

theorem resBlock_bijective_of_complete {E : Type*} [NormedAddCommGroup E] [CompleteSpace E]
    {f : E → E} {L : ℝ} (hL0 : 0 ≤ L) (hL1 : L < 1)
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) :
    Function.Bijective (resBlock f) := by
  refine ⟨fun x y hxy => ?_, fun y => ?_⟩
  · have hlo := (resBlock_bilipschitz hLip x y).1
    rw [hxy, sub_self, norm_zero] at hlo
    have hnorm0 : ‖x - y‖ ≤ 0 := nonpos_of_mul_nonpos_right hlo (sub_pos.mpr hL1)
    exact sub_eq_zero.mp (norm_eq_zero.mp (le_antisymm hnorm0 (norm_nonneg _)))
  · let g : E → E := fun x => y - f x
    have hContr : ContractingWith ⟨L, hL0⟩ g :=
      ⟨hL1, LipschitzWith.of_dist_le_mul fun a b => by
        rw [dist_eq_norm, dist_eq_norm]
        show ‖(y - f a) - (y - f b)‖ ≤ L * ‖a - b‖
        rw [show (y - f a) - (y - f b) = -(f a - f b) by abel, norm_neg]; exact hLip a b⟩
    obtain ⟨x, hx_fix, _, _⟩ := hContr.exists_fixedPoint y (edist_ne_top y (g y))
    exact ⟨x, (sub_eq_iff_eq_add.mp hx_fix).symm⟩

def homeomorphOfBiLipschitz {E : Type*} [NormedAddCommGroup E] (F : E → E) {cLo cHi : ℝ}
    (hcLo : 0 < cLo) (hcHi : 0 ≤ cHi) (hbij : Function.Bijective F)
    (hbilip : ∀ x y : E, cLo * ‖x - y‖ ≤ ‖F x - F y‖ ∧ ‖F x - F y‖ ≤ cHi * ‖x - y‖) :
    E ≃ₜ E :=
  let e := Equiv.ofBijective F hbij
  { toEquiv := e
    continuous_toFun :=
      (LipschitzWith.of_dist_le_mul (K := ⟨cHi, hcHi⟩) fun x y => by
        rw [dist_eq_norm, dist_eq_norm]; exact (hbilip x y).2).continuous
    continuous_invFun :=
      (LipschitzWith.of_dist_le_mul (K := ⟨cLo⁻¹, inv_nonneg.mpr hcLo.le⟩) fun a b => by
        rw [dist_eq_norm, dist_eq_norm]
        change ‖e.symm a - e.symm b‖ ≤ cLo⁻¹ * ‖a - b‖
        have hlo := (hbilip (e.symm a) (e.symm b)).1
        have ha : F (e.symm a) = a := e.apply_symm_apply a
        have hb : F (e.symm b) = b := e.apply_symm_apply b
        rw [ha, hb] at hlo
        exact (le_inv_mul_iff₀ hcLo).mpr hlo).continuous }

def resBlockHomeomorph {E : Type*} [NormedAddCommGroup E] [CompleteSpace E] {f : E → E} {K : ℝ}
    (hK0 : 0 ≤ K) (hK1 : K < 1) (hLip : ∀ x y : E, ‖f x - f y‖ ≤ K * ‖x - y‖) :
    E ≃ₜ E :=
  homeomorphOfBiLipschitz (resBlock f) (sub_pos.mpr hK1) (by linarith)
    (resBlock_bijective_of_complete hK0 hK1 hLip) (resBlock_bilipschitz hLip)

def resBlockIterateHomeomorph {E : Type*} [NormedAddCommGroup E] [CompleteSpace E] {f : E → E}
    {K : ℝ} (hK0 : 0 ≤ K) (hK1 : K < 1) (hLip : ∀ x y : E, ‖f x - f y‖ ≤ K * ‖x - y‖) (d : ℕ) :
    E ≃ₜ E :=
  homeomorphOfBiLipschitz ((resBlock f)^[d]) (cLo := (1 - K) ^ d) (cHi := (1 + K) ^ d)
    (pow_pos (sub_pos.mpr hK1) d)
    (pow_nonneg (by linarith) d)
    (by
      have hbij := resBlock_bijective_of_complete hK0 hK1 hLip
      induction d with
      | zero => exact Function.bijective_id
      | succ k ih => rw [Function.iterate_succ']; exact hbij.comp ih)
    (by
      intro x y
      induction d with
      | zero => simp
      | succ k ih =>
        rw [Function.iterate_succ_apply', Function.iterate_succ_apply']
        obtain ⟨hlo, hhi⟩ := resBlock_bilipschitz hLip ((resBlock f)^[k] x) ((resBlock f)^[k] y)
        constructor
        · calc (1 - K) ^ (k + 1) * ‖x - y‖ = (1 - K) * ((1 - K) ^ k * ‖x - y‖) := by rw [pow_succ', mul_assoc]
            _ ≤ (1 - K) * ‖(resBlock f)^[k] x - (resBlock f)^[k] y‖ := mul_le_mul_of_nonneg_left ih.1 (sub_nonneg.mpr hK1.le)
            _ ≤ _ := hlo
        · calc _ ≤ (1 + K) * ‖(resBlock f)^[k] x - (resBlock f)^[k] y‖ := hhi
            _ ≤ (1 + K) * ((1 + K) ^ k * ‖x - y‖) := mul_le_mul_of_nonneg_left ih.2 (by linarith)
            _ = (1 + K) ^ (k + 1) * ‖x - y‖ := by rw [pow_succ', mul_assoc])

def evalResStackHomeomorph {E : Type*} [NormedAddCommGroup E] [CompleteSpace E] :
    (blocks : List ((E → E) × ℝ)) →
    (∀ b ∈ blocks, 0 ≤ b.2 ∧ b.2 < 1 ∧ ∀ x y : E, ‖b.1 x - b.1 y‖ ≤ b.2 * ‖x - y‖) →
    E ≃ₜ E
  | [], _ => Homeomorph.refl E
  | b :: bs, h =>
    let hb := h b List.mem_cons_self
    (resBlockHomeomorph hb.1 hb.2.1 hb.2.2).trans
      (evalResStackHomeomorph bs (fun c hc => h c (List.mem_cons_of_mem b hc)))

theorem evalResStackHomeomorph_apply {E : Type*} [NormedAddCommGroup E] [CompleteSpace E] :
    ∀ (blocks : List ((E → E) × ℝ))
      (h : ∀ b ∈ blocks, 0 ≤ b.2 ∧ b.2 < 1 ∧ ∀ x y : E, ‖b.1 x - b.1 y‖ ≤ b.2 * ‖x - y‖) (x : E),
      evalResStackHomeomorph blocks h x = evalResStack (blocks.map Prod.fst) x
  | [], _, _ => rfl
  | b :: bs, h, x => by
    simp only [evalResStackHomeomorph, Homeomorph.trans_apply, List.map_cons, evalResStack]
    rw [evalResStackHomeomorph_apply bs (fun c hc => h c (List.mem_cons_of_mem b hc))]; rfl

/-- Decision cell `C_y = {x | D x = y}`. -/
def DecisionCell {X L : Type*} (D : X → L) (y : L) : Set X :=
  {x | D x = y}

/-- Pullback of a downstream classifier `D` along an upstream encoder `F`. -/
def pullbackDecision {X Y L : Type*} (F : X → Y) (D : Y → L) : X → L :=
  D ∘ F

/-- Pre-composing with a contractive heterogeneous residual stack preserves cell path-connectedness. -/
theorem evalResStack_preserves_isPathConnected {E L : Type*} [NormedAddCommGroup E]
    [CompleteSpace E] (blocks : List ((E → E) × ℝ))
    (h : ∀ b ∈ blocks, 0 ≤ b.2 ∧ b.2 < 1 ∧ ∀ x y : E, ‖b.1 x - b.1 y‖ ≤ b.2 * ‖x - y‖)
    (D : E → L) (y : L) :
    IsPathConnected (DecisionCell (pullbackDecision (evalResStack (blocks.map Prod.fst)) D) y) ↔
      IsPathConnected (DecisionCell D y) := by
  let e : E ≃ₜ E := (evalResStackHomeomorph blocks h).symm
  have hset : DecisionCell (pullbackDecision (evalResStack (blocks.map Prod.fst)) D) y =
      e '' DecisionCell D y := by
    ext x
    simp only [DecisionCell, pullbackDecision, Function.comp_apply, Set.mem_setOf_eq, Set.mem_image]
    constructor
    · intro hx
      refine ⟨evalResStack (blocks.map Prod.fst) x, hx, ?_⟩
      change (evalResStackHomeomorph blocks h).symm (evalResStack (blocks.map Prod.fst) x) = x
      rw [← evalResStackHomeomorph_apply blocks h x]
      exact (evalResStackHomeomorph blocks h).symm_apply_apply x
    · rintro ⟨z, hz, rfl⟩
      have hinv : evalResStack (blocks.map Prod.fst) (e z) = z := by
        rw [← evalResStackHomeomorph_apply blocks h (e z)]
        exact (evalResStackHomeomorph blocks h).apply_symm_apply z
      rwa [hinv]
  rw [hset]
  constructor
  · intro hpc
    have hback := hpc.image e.symm.continuous
    have himg : e.symm '' (e '' DecisionCell D y) = DecisionCell D y := by ext x; simp
    rwa [himg] at hback
  · intro hpc; exact hpc.image e.continuous

/-- 2-face alternating curl of a set function `f : Finset ι → ℝ`. -/
def twoFaceCurl {ι : Type*} [DecidableEq ι] (f : Finset ι → ℝ) (S : Finset ι) (a b : ι) : ℝ :=
  f (insert a (insert b S)) - f (insert a S) - f (insert b S) + f S

/-- 4-corner affine parallelogram embedding `S ↦ x₀ + (0 ∈ S) v₀ + (1 ∈ S) v₁`. -/
def sliceParallelogram {E : Type*} [AddCommGroup E] (x₀ v₀ v₁ : E) (S : Finset (Fin 2)) : E :=
  x₀ + (if (0 : Fin 2) ∈ S then v₀ else 0) + (if (1 : Fin 2) ∈ S then v₁ else 0)

/-- Global `L²` and `L∞` impossibility floors for any global affine surrogate `c + ⟨w, ·⟩`
on a 2-D parallelogram carrying 2-face curl `R`. -/
theorem slice_twoFaceCurl_global_affine_floors
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (f : E → ℝ) (x₀ v₀ v₁ : E) (c : ℝ) (w : E) :
    let emb := sliceParallelogram x₀ v₀ v₁
    let R := twoFaceCurl (fun S => f (emb S)) ∅ (0 : Fin 2) (1 : Fin 2)
    R ^ 2 / 4 ≤
      (f (emb ∅) - (c + inner ℝ w (emb ∅))) ^ 2 +
      (f (emb {1}) - (c + inner ℝ w (emb {1}))) ^ 2 +
      (f (emb {0}) - (c + inner ℝ w (emb {0}))) ^ 2 +
      (f (emb {0, 1}) - (c + inner ℝ w (emb {0, 1}))) ^ 2 ∧
    ∃ U ∈ ({∅, {1}, {0}, {0, 1}} : Finset (Finset (Fin 2))),
      |R| / 4 ≤ |f (emb U) - (c + inner ℝ w (emb U))| := by
  intro emb R
  set e00 := f (emb ∅) - (c + inner ℝ w (emb ∅))
  set e01 := f (emb {1}) - (c + inner ℝ w (emb {1}))
  set e10 := f (emb {0}) - (c + inner ℝ w (emb {0}))
  set e11 := f (emb {0, 1}) - (c + inner ℝ w (emb {0, 1}))
  have haff0 :
      (c + inner ℝ w (emb {0, 1})) - (c + inner ℝ w (emb {0})) -
        (c + inner ℝ w (emb {1})) + (c + inner ℝ w (emb ∅)) = 0 := by
    dsimp only [emb, sliceParallelogram]
    have h01 : (0 : Fin 2) ∈ ({0, 1} : Finset (Fin 2)) := by decide
    have h11 : (1 : Fin 2) ∈ ({0, 1} : Finset (Fin 2)) := by decide
    have h00 : (0 : Fin 2) ∈ ({0} : Finset (Fin 2)) := by decide
    have h10 : (1 : Fin 2) ∉ ({0} : Finset (Fin 2)) := by decide
    have h02 : (0 : Fin 2) ∉ ({1} : Finset (Fin 2)) := by decide
    have h12 : (1 : Fin 2) ∈ ({1} : Finset (Fin 2)) := by decide
    simp only [h01, h11, h00, h10, h02, h12, Finset.notMem_empty, ↓reduceIte, add_zero,
      inner_add_right]
    ring
  have hR_eq : R = e11 - e10 - e01 + e00 := by
    have h1 : (insert (0 : Fin 2) (insert (1 : Fin 2) (∅ : Finset (Fin 2)))) = {0, 1} := rfl
    have h2 : (insert (0 : Fin 2) (∅ : Finset (Fin 2))) = {0} := rfl
    have h3 : (insert (1 : Fin 2) (∅ : Finset (Fin 2))) = {1} := rfl
    dsimp only [R, twoFaceCurl, e00, e01, e10, e11]
    rw [h1, h2, h3]; linarith
  refine ⟨?_, ?_⟩
  · rw [hR_eq]
    nlinarith [sq_nonneg (e11 + e10), sq_nonneg (e11 + e01), sq_nonneg (e11 - e00),
      sq_nonneg (e10 - e01), sq_nonneg (e10 + e00), sq_nonneg (e01 + e00)]
  · by_contra hno
    push Not at hno
    have h00 : |e00| < |R| / 4 := hno ∅ (by simp)
    have h01 : |e01| < |R| / 4 := hno {1} (by simp)
    have h10 : |e10| < |R| / 4 := hno {0} (by simp)
    have h11 : |e11| < |R| / 4 := hno {0, 1} (by simp)
    have htri : |R| ≤ |e11| + |e10| + |e01| + |e00| := by
      rw [hR_eq]
      have h1 := abs_add_le (e11 - e10 - e01) e00
      have h2 := abs_sub (e11 - e10) e01
      have h3 := abs_sub e11 e10
      linarith
    linarith

end TopologyAndResidualPrereqs

/-! ### 1D. Projected-Fan Flip Law & Higham Order-Independent Summation Rounding -/

section FanAndHighamPrereqs

def fanMargin {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ := ∑ i ∈ s, f i
def grossMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ := ∑ i ∈ s, |f i|
def posMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ := ∑ i ∈ s, max (f i) 0
def negMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ := ∑ i ∈ s, max (-f i) 0
def classShare {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ := posMass s f / fanMargin s f
def kappa {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ := grossMass s f / fanMargin s f
def flipRadius {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ := (kappa s f)⁻¹
def AdmissibleRel {ι : Type*} (s : Finset ι) (f : ι → ℝ) (ε : ℝ) (δ : ι → ℝ) : Prop :=
  ∀ i ∈ s, |δ i| ≤ ε * |f i|
def adversarialPert {ι : Type*} (f : ι → ℝ) (ε : ℝ) : ι → ℝ := fun i => -(ε * |f i|)

theorem grossMass_eq_posMass_add_negMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) :
    grossMass s f = posMass s f + negMass s f := by
  unfold grossMass posMass negMass
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  rcases le_total 0 (f i) with h | h
  · rw [abs_of_nonneg h, max_eq_left h, max_eq_right (by linarith), add_zero]
  · rw [abs_of_nonpos h, max_eq_right h, max_eq_left (by linarith), zero_add]

theorem fanMargin_eq_posMass_sub_negMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) :
    fanMargin s f = posMass s f - negMass s f := by
  unfold fanMargin posMass negMass
  rw [← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  rcases le_total 0 (f i) with h | h
  · rw [max_eq_left h, max_eq_right (by linarith), sub_zero]
  · rw [max_eq_right h, max_eq_left (by linarith)]; ring

theorem kappa_eq_two_classShare_sub_one {ι : Type*} {s : Finset ι} {f : ι → ℝ}
    (hM : fanMargin s f ≠ 0) :
    kappa s f = 2 * classShare s f - 1 := by
  unfold kappa classShare
  have h1 := grossMass_eq_posMass_add_negMass s f
  have h2 := fanMargin_eq_posMass_sub_negMass s f
  have hG : grossMass s f = 2 * posMass s f - fanMargin s f := by linarith
  rw [hG]; field_simp [hM]

theorem grossMass_pos_of_margin_pos {ι : Type*} {s : Finset ι} {f : ι → ℝ}
    (hM : 0 < fanMargin s f) : 0 < grossMass s f :=
  lt_of_lt_of_le hM (by
    unfold fanMargin grossMass
    exact Finset.sum_le_sum fun i _ => le_abs_self (f i))

theorem flipRadius_pos {ι : Type*} {s : Finset ι} {f : ι → ℝ}
    (hM : 0 < fanMargin s f) : 0 < flipRadius s f :=
  inv_pos.mpr (div_pos (grossMass_pos_of_margin_pos hM) hM)

theorem adversary_flips_of_gt_flipRadius {ι : Type*} {s : Finset ι} {f : ι → ℝ} {ε : ℝ}
    (hM : 0 < fanMargin s f) (hgt : flipRadius s f < ε) :
    AdmissibleRel s f ε (adversarialPert f ε) ∧
      fanMargin s (fun i => f i + adversarialPert f ε i) < 0 := by
  have hG : 0 < grossMass s f := grossMass_pos_of_margin_pos hM
  have hε : 0 < ε := lt_trans (flipRadius_pos hM) hgt
  refine ⟨fun i _ => ?_, ?_⟩
  · unfold adversarialPert; rw [abs_neg, abs_mul, abs_abs, abs_of_pos hε]
  · have hm : fanMargin s (fun i => f i + adversarialPert f ε i) = fanMargin s f - ε * grossMass s f := by
      unfold fanMargin grossMass adversarialPert
      rw [Finset.sum_add_distrib, Finset.mul_sum, Finset.sum_neg_distrib]; ring
    rw [hm]
    have hfr : flipRadius s f = fanMargin s f / grossMass s f := by
      unfold flipRadius kappa; rw [inv_div]
    rw [hfr, div_lt_iff₀ hG] at hgt; linarith

/-- Higham error factor `γ_n(u) = n u / (1 - n u)`. -/
def highamGamma (n : ℕ) (u : ℝ) : ℝ := (n : ℝ) * u / (1 - (n : ℝ) * u)

theorem higham_prod_bound : ∀ (n : ℕ) {u : ℝ}, 0 ≤ u → (n : ℝ) * u < 1 →
    (1 + u) ^ n * (1 - (n : ℝ) * u) ≤ 1
  | 0, _, _, _ => by simp
  | n + 1, u, hu, hnu => by
    have hnu_prev : (n : ℝ) * u < 1 := by
      have : ((n + 1 : ℕ) : ℝ) * u = (n : ℝ) * u + u := by push_cast; ring
      linarith
    have ih := higham_prod_bound n hu hnu_prev
    have hstep : (1 + u) * (1 - ((n + 1 : ℕ) : ℝ) * u) ≤ 1 - (n : ℝ) * u := by
      have hcast : ((n + 1 : ℕ) : ℝ) = (n : ℝ) + 1 := by push_cast; ring
      rw [hcast]; nlinarith [show 0 ≤ ((n : ℝ) + 1) * u ^ 2 by positivity]
    calc (1 + u) ^ (n + 1) * (1 - ((n + 1 : ℕ) : ℝ) * u)
        = (1 + u) ^ n * ((1 + u) * (1 - ((n + 1 : ℕ) : ℝ) * u)) := by rw [pow_succ]; ring
      _ ≤ (1 + u) ^ n * (1 - (n : ℝ) * u) := mul_le_mul_of_nonneg_left hstep (pow_nonneg (by linarith) n)
      _ ≤ 1 := ih

theorem higham_lemma_3_1 (n : ℕ) {u : ℝ} (hu : 0 ≤ u) (hnu : (n : ℝ) * u < 1) :
    (1 + u) ^ n - 1 ≤ highamGamma n u := by
  unfold highamGamma; rw [le_div_iff₀ (sub_pos.mpr hnu)]; linarith [higham_prod_bound n hu hnu]

/-- Arbitrary binary summation tree covering every sequential, pairwise, or parallel reduction. -/
inductive SumTree (α : Type*)
  | leaf (val : α)
  | add (left right : SumTree α)

def SumTree.depth {α : Type*} : SumTree α → ℕ
  | .leaf _ => 0
  | .add l r => max l.depth r.depth + 1

def SumTree.exactSum : SumTree ℝ → ℝ
  | .leaf x => x
  | .add l r => l.exactSum + r.exactSum

def SumTree.absSum : SumTree ℝ → ℝ
  | .leaf x => |x|
  | .add l r => l.absSum + r.absSum

theorem SumTree.absSum_nonneg : ∀ t : SumTree ℝ, 0 ≤ t.absSum
  | .leaf x => abs_nonneg x
  | .add l r => add_nonneg l.absSum_nonneg r.absSum_nonneg

/-- Standard IEEE-754 floating-point tree evaluation with per-addition relative rounding `≤ u`. -/
inductive RoundedEval (u : ℝ) : SumTree ℝ → ℝ → Prop
  | leaf (x : ℝ) : RoundedEval u (.leaf x) x
  | add {l r : SumTree ℝ} {vl vr v : ℝ}
      (hl : RoundedEval u l vl) (hr : RoundedEval u r vr)
      (hfl : |v - (vl + vr)| ≤ u * |vl + vr|) :
      RoundedEval u (.add l r) v

theorem roundedEval_abs_le {u : ℝ} (hu : 0 ≤ u) :
    ∀ {t : SumTree ℝ} {v : ℝ}, RoundedEval u t v → |v| ≤ (1 + u) ^ t.depth * t.absSum
  | _, _, .leaf x => by simp [SumTree.depth, SumTree.absSum]
  | _, _, .add (l := l) (r := r) (vl := vl) (vr := vr) (v := v) hl hr hfl => by
    have ihl := roundedEval_abs_le hu hl
    have ihr := roundedEval_abs_le hu hr
    have hvl : |vl| ≤ (1 + u) ^ max l.depth r.depth * l.absSum :=
      le_trans ihl (mul_le_mul_of_nonneg_right (pow_le_pow_right₀ (by linarith) (le_max_left _ _)) l.absSum_nonneg)
    have hvr : |vr| ≤ (1 + u) ^ max l.depth r.depth * r.absSum :=
      le_trans ihr (mul_le_mul_of_nonneg_right (pow_le_pow_right₀ (by linarith) (le_max_right _ _)) r.absSum_nonneg)
    have hv : |v| ≤ (1 + u) * |vl + vr| := by
      have htri : |v| ≤ |v - (vl + vr)| + |vl + vr| := by
        simpa [sub_add_cancel] using abs_add_le (v - (vl + vr)) (vl + vr)
      linarith
    have habs := abs_add_le vl vr
    simp only [SumTree.depth, SumTree.absSum, pow_succ]; nlinarith

theorem roundedEval_error_le_pow {u : ℝ} (hu : 0 ≤ u) :
    ∀ {t : SumTree ℝ} {v : ℝ}, RoundedEval u t v →
      |v - t.exactSum| ≤ ((1 + u) ^ t.depth - 1) * t.absSum
  | _, _, .leaf x => by simp [SumTree.depth, SumTree.exactSum, SumTree.absSum]
  | _, _, .add (l := l) (r := r) (vl := vl) (vr := vr) (v := v) hl hr hfl => by
    have ihl := roundedEval_error_le_pow hu hl
    have ihr := roundedEval_error_le_pow hu hr
    have habl := roundedEval_abs_le hu hl
    have habr := roundedEval_abs_le hu hr
    have hpl : (1 + u) ^ l.depth ≤ (1 + u) ^ max l.depth r.depth :=
      pow_le_pow_right₀ (by linarith) (le_max_left _ _)
    have hpr : (1 + u) ^ r.depth ≤ (1 + u) ^ max l.depth r.depth :=
      pow_le_pow_right₀ (by linarith) (le_max_right _ _)
    have hel : |vl - l.exactSum| ≤ ((1 + u) ^ max l.depth r.depth - 1) * l.absSum :=
      le_trans ihl (mul_le_mul_of_nonneg_right (by linarith) l.absSum_nonneg)
    have her : |vr - r.exactSum| ≤ ((1 + u) ^ max l.depth r.depth - 1) * r.absSum :=
      le_trans ihr (mul_le_mul_of_nonneg_right (by linarith) r.absSum_nonneg)
    have hvl : |vl| ≤ (1 + u) ^ max l.depth r.depth * l.absSum :=
      le_trans habl (mul_le_mul_of_nonneg_right hpl l.absSum_nonneg)
    have hvr : |vr| ≤ (1 + u) ^ max l.depth r.depth * r.absSum :=
      le_trans habr (mul_le_mul_of_nonneg_right hpr r.absSum_nonneg)
    have hsplit : |v - (l.exactSum + r.exactSum)| ≤
        |v - (vl + vr)| + |vl - l.exactSum| + |vr - r.exactSum| := by
      have h1 : v - (l.exactSum + r.exactSum) =
          (v - (vl + vr)) + ((vl - l.exactSum) + (vr - r.exactSum)) := by ring
      rw [h1]
      linarith [abs_add_le (v - (vl + vr)) ((vl - l.exactSum) + (vr - r.exactSum)),
        abs_add_le (vl - l.exactSum) (vr - r.exactSum)]
    have habs := abs_add_le vl vr
    simp only [SumTree.depth, SumTree.exactSum, SumTree.absSum, pow_succ]; nlinarith

theorem roundedEval_higham_bound {u : ℝ} (hu : 0 ≤ u) {t : SumTree ℝ} {v : ℝ}
    (hdu : (t.depth : ℝ) * u < 1) (heval : RoundedEval u t v) :
    |v - t.exactSum| ≤ highamGamma t.depth u * t.absSum :=
  le_trans (roundedEval_error_le_pow hu heval)
    (mul_le_mul_of_nonneg_right (higham_lemma_3_1 t.depth hu hdu) t.absSum_nonneg)

/-- Higham order-independent summation rounding envelope for fan `(s, f)` at rate `γ`. -/
def HighamSumBound {ι : Type*} (s : Finset ι) (f : ι → ℝ) (γ flSum : ℝ) : Prop :=
  |flSum - fanMargin s f| ≤ γ * grossMass s f

theorem rounding_only_safe_margin {ι : Type*} {s : Finset ι} {f : ι → ℝ} {γ flSum : ℝ}
    (hM : 0 < fanMargin s f) (hcond : γ * (2 * classShare s f - 1) < 1)
    (hfl : HighamSumBound s f γ flSum) :
    0 < flSum := by
  unfold HighamSumBound at hfl
  rw [← kappa_eq_two_classShare_sub_one hM.ne'] at hcond
  have h1 : fanMargin s f - γ * grossMass s f ≤ flSum := by
    linarith [neg_abs_le (flSum - fanMargin s f)]
  have h2 : fanMargin s f * (1 - γ * kappa s f) = fanMargin s f - γ * grossMass s f := by
    unfold kappa; field_simp [hM.ne']
  linarith [mul_pos hM (sub_pos.mpr hcond)]

theorem rounding_only_sharp_iff {ι : Type*} {s : Finset ι} {f : ι → ℝ}
    (hM : 0 < fanMargin s f) {γ : ℝ} (hγ : 0 ≤ γ) :
    (∀ flSum : ℝ, HighamSumBound s f γ flSum → 0 < flSum) ↔
      γ * (2 * classShare s f - 1) < 1 := by
  constructor
  · intro hall
    have hG : 0 < grossMass s f := grossMass_pos_of_margin_pos hM
    have hfl : HighamSumBound s f γ (fanMargin s f - γ * grossMass s f) := by
      unfold HighamSumBound
      have hsub : fanMargin s f - γ * grossMass s f - fanMargin s f = -(γ * grossMass s f) := by ring
      rw [hsub, abs_neg, abs_of_nonneg (mul_nonneg hγ hG.le)]
    have hpos := hall _ hfl
    rw [← kappa_eq_two_classShare_sub_one hM.ne']; unfold kappa
    have hmul : γ * (grossMass s f / fanMargin s f) = γ * grossMass s f / fanMargin s f := by ring
    rw [hmul, div_lt_one hM]; linarith
  · intro hcond flSum hfl; exact rounding_only_safe_margin hM hcond hfl

theorem tree_rounding_safe_margin {ι : Type*} {s : Finset ι} {f : ι → ℝ} {u : ℝ}
    {t : SumTree ℝ} {v : ℝ} (hu : 0 ≤ u) (hdu : (t.depth : ℝ) * u < 1)
    (hexact : t.exactSum = fanMargin s f) (habs : t.absSum = grossMass s f)
    (hM : 0 < fanMargin s f) (hcond : highamGamma t.depth u * (2 * classShare s f - 1) < 1)
    (heval : RoundedEval u t v) :
    0 < v := by
  have hb : HighamSumBound s f (highamGamma t.depth u) v := by
    unfold HighamSumBound; rw [← hexact, ← habs]; exact roundedEval_higham_bound hu hdu heval
  exact rounding_only_safe_margin hM hcond hb

end FanAndHighamPrereqs

end Prerequisites

/-! ## Section 2: Pre-RMSNorm Radial Saturation, Orthogonal Projection & Quadratic Bilinear Leakage -/

section SteeringVectorExactGeometry

section PreRMSNormSaturation

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Unit steering direction `ŝ = ‖s‖⁻¹ • s`. -/
def unitDir (s : E) : E :=
  ‖s‖⁻¹ • s

/-- Orthogonal component `x_⊥ = x - ⟨ŝ, x⟩ • ŝ` of `x` perpendicular to steering vector `s`. -/
def perpComponent (x s : E) : E :=
  x - inner ℝ (unitDir s) x • unitDir s

theorem norm_unitDir {s : E} (hs : s ≠ 0) : ‖unitDir s‖ = 1 := by
  have hpos : 0 < ‖s‖ := norm_pos_iff.mpr hs
  unfold unitDir
  rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hpos), inv_mul_cancel₀ hpos.ne']

theorem inner_unitDir_perpComponent (x : E) {s : E} (hs : s ≠ 0) :
    inner ℝ (unitDir s) (perpComponent x s) = 0 := by
  unfold perpComponent
  rw [inner_sub_right, real_inner_smul_right, real_inner_self_eq_norm_sq, norm_unitDir hs]
  ring

theorem steered_orth_decomp (x : E) {s : E} (hs : s ≠ 0) (α : ℝ) :
    x + α • s = (inner ℝ (unitDir s) x + α * ‖s‖) • unitDir s + perpComponent x s := by
  have hpos : 0 < ‖s‖ := norm_pos_iff.mpr hs
  have hs_eq : s = ‖s‖ • unitDir s := by
    unfold unitDir; rw [smul_smul, mul_inv_cancel₀ hpos.ne', one_smul]
  unfold perpComponent; rw [add_smul, mul_smul, ← hs_eq]; abel

theorem steered_norm_sq_split (x : E) {s : E} (hs : s ≠ 0) (α : ℝ) :
    ‖x + α • s‖ ^ 2 = (inner ℝ (unitDir s) x + α * ‖s‖) ^ 2 + ‖perpComponent x s‖ ^ 2 := by
  rw [steered_orth_decomp x hs α]
  have horth : inner ℝ ((inner ℝ (unitDir s) x + α * ‖s‖) • unitDir s) (perpComponent x s) = 0 := by
    rw [real_inner_smul_left, inner_unitDir_perpComponent x hs, mul_zero]
  have horth' : inner ℝ (perpComponent x s) ((inner ℝ (unitDir s) x + α * ‖s‖) • unitDir s) = 0 := by
    rw [real_inner_comm]; exact horth
  rw [← real_inner_self_eq_norm_sq, inner_add_left, inner_add_right, inner_add_right,
    horth, horth', add_zero, zero_add,
    real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq, norm_smul, Real.norm_eq_abs,
    norm_unitDir hs, mul_one, sq_abs]

/-- **Exact Pre-RMSNorm Norm Clamping (`eps = 0`):** `‖normVec D 0 z‖ = √D` for every `z ≠ 0`. -/
theorem rmsNorm_exact_norm_clamp {D : ℝ} (hD : 0 < D) {z : E} (hz : z ≠ 0) :
    ‖normVec D 0 z‖ = Real.sqrt D := by
  have hzn : 0 < ‖z‖ := norm_pos_iff.mpr hz
  unfold normVec normScale
  rw [zero_add, Real.sqrt_div (sq_nonneg ‖z‖) D, Real.sqrt_sq hzn.le, norm_smul, Real.norm_eq_abs,
    abs_of_pos (inv_pos.mpr (div_pos hzn (Real.sqrt_pos.mpr hD)))]
  field_simp [hzn.ne', (Real.sqrt_pos.mpr hD).ne']

/-- **Strict Pre-RMSNorm Sphere Cap (`eps > 0`):** `‖normVec D eps z‖ < √D` for every `z : E`. -/
theorem rmsNorm_eps_norm_lt_sqrt_dim {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (z : E) :
    ‖normVec D eps z‖ < Real.sqrt D := by
  have hsc : 0 < normScale D eps z := normScale_pos hD heps z
  have hnorm_eq : ‖normVec D eps z‖ = ‖z‖ / normScale D eps z := by
    unfold normVec
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hsc), inv_mul_eq_div]
  rw [hnorm_eq, div_lt_iff₀ hsc]
  have hsq : ‖z‖ ^ 2 < (Real.sqrt D * normScale D eps z) ^ 2 := by
    rw [mul_pow, Real.sq_sqrt hD.le, normScale_sq hD heps.le z]
    have hmul : D * (eps + ‖z‖ ^ 2 / D) = D * eps + ‖z‖ ^ 2 := by field_simp [hD.ne']
    rw [hmul]; nlinarith
  nlinarith [norm_nonneg z, show 0 ≤ Real.sqrt D * normScale D eps z by positivity,
    sq_nonneg (Real.sqrt D * normScale D eps z - ‖z‖)]

/-- Non-strict Pre-RMSNorm sphere cap `‖normVec D eps z‖ ≤ √D` for all `D > 0, eps ≥ 0`. -/
theorem rmsNorm_eps_norm_le_sqrt_dim {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps) (z : E) :
    ‖normVec D eps z‖ ≤ Real.sqrt D := by
  rcases eq_or_lt_of_le heps with rfl | hpos
  · by_cases hz : z = 0
    · subst hz; unfold normVec; rw [smul_zero, norm_zero]; exact Real.sqrt_nonneg D
    · rw [rmsNorm_exact_norm_clamp hD hz]
  · exact (rmsNorm_eps_norm_lt_sqrt_dim hD hpos z).le

/-- **Exact Closed-Form Steered Projection Formula:**
`⟨ŝ, normVec D eps (x + α • s)⟩ = √D * u / √(u² + R_⊥²)` where `u = ⟨ŝ, x⟩ + α ‖s‖` and
`R_⊥² = D ε + ‖x_⊥‖²`. -/
theorem rmsNorm_steered_projection_exact {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps)
    (x : E) {s : E} (hs : s ≠ 0) (α : ℝ) :
    inner ℝ (unitDir s) (normVec D eps (x + α • s)) =
      Real.sqrt D * (inner ℝ (unitDir s) x + α * ‖s‖) /
        Real.sqrt ((inner ℝ (unitDir s) x + α * ‖s‖) ^ 2 +
          (D * eps + ‖perpComponent x s‖ ^ 2)) := by
  set u : ℝ := inner ℝ (unitDir s) x + α * ‖s‖
  set Rsq : ℝ := D * eps + ‖perpComponent x s‖ ^ 2
  have hRsq_nn : 0 ≤ Rsq := add_nonneg (mul_nonneg hD.le heps) (sq_nonneg _)
  have hscale : normScale D eps (x + α • s) = Real.sqrt (u ^ 2 + Rsq) / Real.sqrt D := by
    unfold normScale; rw [steered_norm_sq_split x hs α]
    have harg : eps + (u ^ 2 + ‖perpComponent x s‖ ^ 2) / D = (u ^ 2 + Rsq) / D := by
      dsimp only [Rsq]; field_simp [hD.ne']; ring
    rw [harg, Real.sqrt_div (add_nonneg (sq_nonneg u) hRsq_nn) D]
  have hinner : inner ℝ (unitDir s) (x + α • s) = u := by
    rw [steered_orth_decomp x hs α, inner_add_right, real_inner_smul_right,
      real_inner_self_eq_norm_sq, norm_unitDir hs, inner_unitDir_perpComponent x hs]; ring
  unfold normVec; rw [real_inner_smul_right, hinner, hscale]
  rcases eq_or_lt_of_le (add_nonneg (sq_nonneg u) hRsq_nn) with hzero | hpos
  · have hu0 : u = 0 := by nlinarith
    simp [hu0]
  · field_simp [(Real.sqrt_pos.mpr hpos).ne', (Real.sqrt_pos.mpr hD).ne']

private theorem div_sqrt_sq_add_strictMono {c : ℝ} (hc : 0 < c) :
    StrictMono (fun t : ℝ => t / Real.sqrt (t ^ 2 + c)) := by
  have hpos_pair : ∀ a b : ℝ, 0 ≤ a → a < b →
      a / Real.sqrt (a ^ 2 + c) < b / Real.sqrt (b ^ 2 + c) := by
    intro a b ha hab
    have hra : 0 < Real.sqrt (a ^ 2 + c) := Real.sqrt_pos.mpr (by positivity)
    have hrb : 0 < Real.sqrt (b ^ 2 + c) := Real.sqrt_pos.mpr (by positivity)
    have hsq : (a / Real.sqrt (a ^ 2 + c)) ^ 2 < (b / Real.sqrt (b ^ 2 + c)) ^ 2 := by
      rw [div_pow, div_pow, Real.sq_sqrt (by positivity), Real.sq_sqrt (by positivity),
        div_lt_div_iff₀ (by positivity) (by positivity)]
      have hsq_lt : a ^ 2 < b ^ 2 := by nlinarith
      nlinarith
    nlinarith [div_nonneg ha hra.le, div_nonneg (by linarith : 0 ≤ b) hrb.le,
      sq_nonneg (b / Real.sqrt (b ^ 2 + c) - a / Real.sqrt (a ^ 2 + c))]
  intro t₁ t₂ h12
  by_cases h1 : 0 ≤ t₁
  · exact hpos_pair t₁ t₂ h1 h12
  · by_cases h2 : 0 < t₂
    · have hra : 0 < Real.sqrt (t₁ ^ 2 + c) := Real.sqrt_pos.mpr (by positivity)
      have hrb : 0 < Real.sqrt (t₂ ^ 2 + c) := Real.sqrt_pos.mpr (by positivity)
      linarith [div_neg_of_neg_of_pos (not_le.mp h1) hra, div_pos h2 hrb]
    · have hlt := hpos_pair (-t₂) (-t₁) (by linarith) (by linarith)
      have heq1 : (-t₁) ^ 2 = t₁ ^ 2 := by ring
      have heq2 : (-t₂) ^ 2 = t₂ ^ 2 := by ring
      rw [heq1, heq2, neg_div, neg_div] at hlt; linarith

/-- **Strict Monotonicity of Steered Pre-RMSNorm Alignment on all of `ℝ`.** -/
theorem rmsNorm_steered_projection_strictMono {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps)
    (x : E) {s : E} (hs : s ≠ 0) (hnondeg : 0 < D * eps + ‖perpComponent x s‖ ^ 2) :
    StrictMono (fun α : ℝ => inner ℝ (unitDir s) (normVec D eps (x + α • s))) := by
  intro α₁ α₂ h12; dsimp only
  rw [rmsNorm_steered_projection_exact hD heps x hs α₁,
    rmsNorm_steered_projection_exact hD heps x hs α₂]
  have hu_lt : inner ℝ (unitDir s) x + α₁ * ‖s‖ < inner ℝ (unitDir s) x + α₂ * ‖s‖ := by
    nlinarith [norm_pos_iff.mpr hs]
  simpa only [mul_div_assoc] using
    mul_lt_mul_of_pos_left (div_sqrt_sq_add_strictMono hnondeg hu_lt) (Real.sqrt_pos.mpr hD)

/-- **Exact `O(1 / α²)` Radial Saturation Identity and Two-Sided Floor/Ceiling.** -/
theorem rmsNorm_steered_saturation_exact_and_inv_sq_bounds {D eps : ℝ} (hD : 0 < D)
    (heps : 0 ≤ eps) (x : E) {s : E} (hs : s ≠ 0) {α : ℝ}
    (hu : 0 < inner ℝ (unitDir s) x + α * ‖s‖) :
    let u := inner ℝ (unitDir s) x + α * ‖s‖
    let Rsq := D * eps + ‖perpComponent x s‖ ^ 2
    let r := Real.sqrt (u ^ 2 + Rsq)
    (Real.sqrt D - inner ℝ (unitDir s) (normVec D eps (x + α • s)) =
        Real.sqrt D * Rsq / (r * (r + u))) ∧
      (Real.sqrt D * Rsq / (2 * (u ^ 2 + Rsq)) ≤
        Real.sqrt D - inner ℝ (unitDir s) (normVec D eps (x + α • s))) ∧
      (Real.sqrt D - inner ℝ (unitDir s) (normVec D eps (x + α • s)) ≤
        Real.sqrt D * Rsq / (2 * u ^ 2)) := by
  intro u Rsq r
  have hRsq_nn : 0 ≤ Rsq := add_nonneg (mul_nonneg hD.le heps) (sq_nonneg _)
  have hu2R_pos : 0 < u ^ 2 + Rsq := by positivity
  have hr_pos : 0 < r := Real.sqrt_pos.mpr hu2R_pos
  have hr_sq : r ^ 2 = u ^ 2 + Rsq := Real.sq_sqrt hu2R_pos.le
  have hu_le_r : u ≤ r := by nlinarith [sq_nonneg (r - u)]
  have hexact : Real.sqrt D - inner ℝ (unitDir s) (normVec D eps (x + α • s)) =
      Real.sqrt D * Rsq / (r * (r + u)) := by
    rw [rmsNorm_steered_projection_exact hD heps x hs α]
    have hru_pos : 0 < r + u := by linarith
    have hdiff : r - u = Rsq / (r + u) := by rw [eq_div_iff hru_pos.ne']; nlinarith
    calc Real.sqrt D - Real.sqrt D * u / r = Real.sqrt D * (r - u) / r := by field_simp [hr_pos.ne']
      _ = Real.sqrt D * (Rsq / (r + u)) / r := by rw [hdiff]
      _ = Real.sqrt D * Rsq / (r * (r + u)) := by field_simp [hr_pos.ne', hru_pos.ne']
  have hnum_nn : 0 ≤ Real.sqrt D * Rsq := mul_nonneg (Real.sqrt_nonneg D) hRsq_nn
  have hlo : Real.sqrt D * Rsq / (2 * (u ^ 2 + Rsq)) ≤ Real.sqrt D * Rsq / (r * (r + u)) :=
    div_le_div_of_nonneg_left hnum_nn (by positivity) (by nlinarith)
  have hhi : Real.sqrt D * Rsq / (r * (r + u)) ≤ Real.sqrt D * Rsq / (2 * u ^ 2) :=
    div_le_div_of_nonneg_left hnum_nn (by positivity) (by nlinarith)
  exact ⟨hexact, by linarith, by linarith⟩

/-- **Exact Asymptotic Vector Limit (`normVec D eps (x + α • s) → √D • ŝ` as `α → +∞`).** -/
theorem rmsNorm_steered_tendsto_ray_limit {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps)
    (x : E) {s : E} (hs : s ≠ 0) :
    Tendsto (fun α : ℝ => normVec D eps (x + α • s)) atTop (nhds (Real.sqrt D • unitDir s)) := by
  have hs_pos : 0 < ‖s‖ := norm_pos_iff.mpr hs
  set Rsq : ℝ := D * eps + ‖perpComponent x s‖ ^ 2
  have hRsq_nn : 0 ≤ Rsq := add_nonneg (mul_nonneg hD.le heps) (sq_nonneg _)
  let u : ℝ → ℝ := fun α => inner ℝ (unitDir s) x + α * ‖s‖
  have hu_atTop : Tendsto u atTop atTop :=
    tendsto_atTop_add_const_left atTop (inner ℝ (unitDir s) x)
      (tendsto_id.atTop_mul_const hs_pos)
  let bound : ℝ → ℝ := fun α =>
    Real.sqrt D * Rsq / (2 * (u α) ^ 2) + Real.sqrt D * ‖perpComponent x s‖ / u α
  have hbound_zero : Tendsto bound atTop (nhds 0) := by
    have h1 : Tendsto (fun α => Real.sqrt D * Rsq / (2 * (u α) ^ 2)) atTop (nhds 0) :=
      tendsto_const_nhds.div_atTop
        (Tendsto.const_mul_atTop (by norm_num : (0 : ℝ) < 2)
          ((tendsto_pow_atTop (by norm_num : (2 : ℕ) ≠ 0)).comp hu_atTop))
    have h2 : Tendsto (fun α => Real.sqrt D * ‖perpComponent x s‖ / u α) atTop (nhds 0) :=
      tendsto_const_nhds.div_atTop hu_atTop
    simpa only [add_zero] using h1.add h2
  have hev : ∀ᶠ α in atTop, ‖normVec D eps (x + α • s) - Real.sqrt D • unitDir s‖ ≤ bound α := by
    filter_upwards [hu_atTop.eventually_gt_atTop (0 : ℝ)] with α hu_pos
    set r : ℝ := Real.sqrt ((u α) ^ 2 + Rsq)
    have hr_pos : 0 < r := Real.sqrt_pos.mpr (by positivity)
    have hu_le_r : u α ≤ r := by
      have h : (u α) ^ 2 ≤ r ^ 2 := by rw [Real.sq_sqrt (by positivity)]; linarith
      nlinarith [sq_nonneg (r - u α)]
    have hscale : (normScale D eps (x + α • s))⁻¹ = Real.sqrt D / r := by
      unfold normScale; rw [steered_norm_sq_split x hs α]
      have harg : eps + ((u α) ^ 2 + ‖perpComponent x s‖ ^ 2) / D = ((u α) ^ 2 + Rsq) / D := by
        dsimp only [Rsq]; field_simp [hD.ne']; ring
      rw [harg, Real.sqrt_div (by positivity) D, inv_div]
    have hdiff : normVec D eps (x + α • s) - Real.sqrt D • unitDir s =
        (Real.sqrt D * u α / r - Real.sqrt D) • unitDir s +
          (Real.sqrt D / r) • perpComponent x s := by
      unfold normVec; rw [hscale, steered_orth_decomp x hs α, smul_add, smul_smul, sub_smul]
      rw [show (Real.sqrt D / r) * u α = Real.sqrt D * u α / r by ring]; abel
    have hterm1 : ‖(Real.sqrt D * u α / r - Real.sqrt D) • unitDir s‖ ≤
        Real.sqrt D * Rsq / (2 * (u α) ^ 2) := by
      rw [norm_smul, Real.norm_eq_abs, norm_unitDir hs, mul_one, abs_sub_comm]
      have hsat := rmsNorm_steered_saturation_exact_and_inv_sq_bounds hD heps x hs hu_pos
      have hproj := rmsNorm_steered_projection_exact hD heps x hs α
      have hnn : 0 ≤ Real.sqrt D - Real.sqrt D * u α / r := by
        have h1 : Real.sqrt D * u α / r ≤ Real.sqrt D * r / r :=
          div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left hu_le_r (Real.sqrt_nonneg D)) hr_pos.le
        rw [mul_div_cancel_right₀ _ hr_pos.ne'] at h1; linarith
      rw [abs_of_nonneg hnn]
      have hhi := hsat.2.2; rw [hproj] at hhi; exact hhi
    have hterm2 : ‖(Real.sqrt D / r) • perpComponent x s‖ ≤
        Real.sqrt D * ‖perpComponent x s‖ / u α := by
      rw [norm_smul, Real.norm_eq_abs,
        abs_of_nonneg (div_nonneg (Real.sqrt_nonneg D) hr_pos.le), div_mul_eq_mul_div]
      exact div_le_div_of_nonneg_left (mul_nonneg (Real.sqrt_nonneg D) (norm_nonneg _))
        hu_pos hu_le_r
    rw [hdiff]; exact le_trans (norm_add_le _ _) (add_le_add hterm1 hterm2)
  exact tendsto_iff_norm_sub_tendsto_zero.mpr
    (squeeze_zero' (Eventually.of_forall fun _ => norm_nonneg _) hev hbound_zero)

theorem rmsNorm_steered_norm_tendsto_sqrt_dim {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps)
    (x : E) {s : E} (hs : s ≠ 0) :
    Tendsto (fun α : ℝ => ‖normVec D eps (x + α • s)‖) atTop (nhds (Real.sqrt D)) := by
  have hlim := (rmsNorm_steered_tendsto_ray_limit hD heps x hs).norm
  have hnorm : ‖Real.sqrt D • unitDir s‖ = Real.sqrt D := by
    rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (Real.sqrt_nonneg D), norm_unitDir hs, mul_one]
  rwa [hnorm] at hlim

end PreRMSNormSaturation

section ZeroCollateralAndBilinearLeakage

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

theorem zero_linear_collateral_of_mem_orth (P : Submodule ℝ E) {w s : E}
    (hw : w ∈ P) (hs : s ∈ Pᗮ) (x : E) (α : ℝ) :
    inner ℝ w (x + α • s) = inner ℝ w x := by
  rw [inner_add_right, real_inner_smul_right,
    (Submodule.mem_orthogonal P s).mp hs w hw, mul_zero, add_zero]

/-- **Optimal Zero-Collateral Steering Projection:** `unitDir w_perp` uniquely maximizes target
margin gain per unit `‖s‖` over `Pᗮ`. -/
theorem orth_proj_maximizes_zero_collateral_gain (P : Submodule ℝ E)
    {w_target w_par w_perp : E} (hdecomp : w_target = w_par + w_perp)
    (hpar : w_par ∈ P) (hperp : w_perp ∈ Pᗮ) (hne : w_perp ≠ 0) :
    (∀ s ∈ Pᗮ, ‖s‖ ≤ 1 → inner ℝ w_target s ≤ ‖w_perp‖) ∧
      (unitDir w_perp ∈ Pᗮ ∧ ‖unitDir w_perp‖ = 1 ∧
        inner ℝ w_target (unitDir w_perp) = ‖w_perp‖) := by
  have hinner_eq : ∀ s ∈ Pᗮ, inner ℝ w_target s = inner ℝ w_perp s := fun s hs => by
    rw [hdecomp, inner_add_left, (Submodule.mem_orthogonal P s).mp hs w_par hpar, zero_add]
  have hstar_mem : unitDir w_perp ∈ Pᗮ := Pᗮ.smul_mem _ hperp
  refine ⟨fun s hs hnorm => ?_, hstar_mem, norm_unitDir hne, ?_⟩
  · rw [hinner_eq s hs]
    exact (real_inner_le_norm w_perp s).trans
      (by simpa only [mul_one] using mul_le_mul_of_nonneg_left hnorm (norm_nonneg w_perp))
  · rw [hinner_eq _ hstar_mem]; unfold unitDir
    rw [real_inner_smul_right, real_inner_self_eq_norm_sq]
    field_simp [(norm_pos_iff.mpr hne).ne']

theorem orth_proj_unique_unit_maximizer (P : Submodule ℝ E)
    {w_target w_par w_perp : E} (hdecomp : w_target = w_par + w_perp)
    (hpar : w_par ∈ P) (hperp : w_perp ∈ Pᗮ) (hne : w_perp ≠ 0)
    {s : E} (hs : s ∈ Pᗮ) (hnorm : ‖s‖ ≤ 1) :
    inner ℝ w_target s = ‖w_perp‖ ↔ s = unitDir w_perp := by
  have hopt := (orth_proj_maximizes_zero_collateral_gain P hdecomp hpar hperp hne).2
  refine ⟨fun heq => ?_, fun h => h ▸ hopt.2.2⟩
  have hinner_perp : inner ℝ w_perp s = ‖w_perp‖ := by
    rwa [hdecomp, inner_add_left, (Submodule.mem_orthogonal P s).mp hs w_par hpar, zero_add] at heq
  have hinner_star : inner ℝ (unitDir w_perp) s = 1 := by
    unfold unitDir; rw [real_inner_smul_left, hinner_perp, inv_mul_cancel₀ (norm_pos_iff.mpr hne).ne']
  have hdiff_sq : ‖s - unitDir w_perp‖ ^ 2 ≤ 0 := by
    rw [← real_inner_self_eq_norm_sq, inner_sub_left, inner_sub_right, inner_sub_right,
      real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq, norm_unitDir hne,
      real_inner_comm (unitDir w_perp) s, hinner_star]
    nlinarith [norm_nonneg s]
  exact sub_eq_zero.mp (norm_eq_zero.mp (by
    nlinarith [norm_nonneg (s - unitDir w_perp), sq_nonneg ‖s - unitDir w_perp‖]))

/-- **Exact Quadratic Shift of any Symmetric Operator Under Activation Steering:**
`⟨x + α s, H(x + α s)⟩ - ⟨x, H x⟩ = 2 α ⟨x, H s⟩ + α² ⟨s, H s⟩`. -/
theorem symOp_quadratic_shift_exact {H : E →ₗ[ℝ] E} (hH : H.IsSymmetric) (x s : E) (α : ℝ) :
    inner ℝ (x + α • s) (H (x + α • s)) - inner ℝ x (H x) =
      2 * α * inner ℝ x (H s) + α ^ 2 * inner ℝ s (H s) := by
  rw [map_add, map_smul, inner_add_left, inner_add_right, inner_add_right,
    real_inner_smul_left, real_inner_smul_left, real_inner_smul_right, real_inner_smul_right]
  have hsym : inner ℝ s (H x) = inner ℝ x (H s) := by
    rw [← real_inner_comm s (H x), hH x s]
  rw [hsym]; ring

/-- **Zero Quadratic Collateral Characterization (`↔`):**
zero shift for all `α` iff `⟨x, H s⟩ = 0 ∧ ⟨s, H s⟩ = 0`. -/
theorem symOp_quadratic_shift_zero_iff {H : E →ₗ[ℝ] E} (hH : H.IsSymmetric) (x s : E) :
    (∀ α : ℝ, inner ℝ (x + α • s) (H (x + α • s)) = inner ℝ x (H x)) ↔
      (inner ℝ x (H s) = 0 ∧ inner ℝ s (H s) = 0) := by
  constructor
  · intro hall
    have h1 := symOp_quadratic_shift_exact hH x s 1
    have hm1 := symOp_quadratic_shift_exact hH x s (-1)
    rw [hall 1, sub_self] at h1; rw [hall (-1), sub_self] at hm1
    exact ⟨by linarith, by linarith⟩
  · rintro ⟨h1, h2⟩ α
    have h := symOp_quadratic_shift_exact hH x s α
    rw [h1, h2] at h; linarith

theorem symOp_ker_zero_collateral {H : E →ₗ[ℝ] E} (hH : H.IsSymmetric) {s : E} (hker : H s = 0)
    (x : E) (α : ℝ) :
    inner ℝ (x + α • s) (H (x + α • s)) = inner ℝ x (H x) := by
  have h := symOp_quadratic_shift_exact hH x s α
  rw [hker, inner_zero_right, inner_zero_right] at h; linarith

theorem bilinear_quadratic_collateral_exact_and_zero_iff {J : Type*} (idx : Finset J)
    (w u d : J → E) (v x s : E) :
    (∀ α : ℝ, inner ℝ (x + α • s) (bilinearOp idx w u d v (x + α • s)) -
        inner ℝ x (bilinearOp idx w u d v x) =
      2 * α * inner ℝ x (bilinearOp idx w u d v s) +
        α ^ 2 * inner ℝ s (bilinearOp idx w u d v s)) ∧
    ((∀ α : ℝ, inner ℝ (x + α • s) (bilinearOp idx w u d v (x + α • s)) =
        inner ℝ x (bilinearOp idx w u d v x)) ↔
      (inner ℝ x (bilinearOp idx w u d v s) = 0 ∧
        inner ℝ s (bilinearOp idx w u d v s) = 0)) :=
  ⟨fun α => symOp_quadratic_shift_exact (bilinearOp_isSymmetric idx w u d v) x s α,
   symOp_quadratic_shift_zero_iff (bilinearOp_isSymmetric idx w u d v) x s⟩

theorem bilinear_ker_zero_collateral {J : Type*} (idx : Finset J) (w u d : J → E) (v : E)
    {s : E} (hker : bilinearOp idx w u d v s = 0) (x : E) (α : ℝ) :
    inner ℝ (x + α • s) (bilinearOp idx w u d v (x + α • s)) =
      inner ℝ x (bilinearOp idx w u d v x) :=
  symOp_ker_zero_collateral (bilinearOp_isSymmetric idx w u d v) hker x α

theorem glu_even_steered_collateral_eq_bilinear {J : Type*} (idx : Finset J) {ψ : ℝ → ℝ}
    (hψ : UnitSumGate ψ) (w u d : J → E) (v x s : E) (α : ℝ) :
    inner ℝ v (gluMLP idx (gatedAct ψ) w u d (x + α • s) +
        gluMLP idx (gatedAct ψ) w u d (-(x + α • s))) -
      inner ℝ v (gluMLP idx (gatedAct ψ) w u d x + gluMLP idx (gatedAct ψ) w u d (-x)) =
      2 * α * inner ℝ x (bilinearOp idx w u d v s) +
        α ^ 2 * inner ℝ s (bilinearOp idx w u d v s) := by
  rw [inner_glu_even_eq_bilinearOp idx hψ w u d v (x + α • s),
    inner_glu_even_eq_bilinearOp idx hψ w u d v x]
  exact symOp_quadratic_shift_exact (bilinearOp_isSymmetric idx w u d v) x s α

theorem prenorm_antipodal_steered_collateral_eq_bilinear {J : Type*} {D eps : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (C Γ : E →ₗ[ℝ] E) (idx : Finset J) {ψ : ℝ → ℝ}
    (hψ : UnitSumGate ψ) (w u d : J → E) (v x s : E) (α : ℝ) :
    (eps + ‖C (x + α • s)‖ ^ 2 / D) *
        inner ℝ v (prenormGLUResidual D eps C Γ idx (gatedAct ψ) w u d (x + α • s) +
          prenormGLUResidual D eps C Γ idx (gatedAct ψ) w u d (-(x + α • s))) -
      (eps + ‖C x‖ ^ 2 / D) *
        inner ℝ v (prenormGLUResidual D eps C Γ idx (gatedAct ψ) w u d x +
          prenormGLUResidual D eps C Γ idx (gatedAct ψ) w u d (-x)) =
      2 * α * inner ℝ (Γ (C x)) (bilinearOp idx w u d v (Γ (C s))) +
        α ^ 2 * inner ℝ (Γ (C s)) (bilinearOp idx w u d v (Γ (C s))) := by
  have hpos1 : 0 < eps + ‖C (x + α • s)‖ ^ 2 / D := by positivity
  have hpos2 : 0 < eps + ‖C x‖ ^ 2 / D := by positivity
  rw [inner_prenorm_antipodal_eq_bilinearOp hD heps.le C Γ idx hψ w u d v (x + α • s),
    inner_prenorm_antipodal_eq_bilinearOp hD heps.le C Γ idx hψ w u d v x,
    ← mul_assoc, mul_inv_cancel₀ hpos1.ne', one_mul,
    ← mul_assoc, mul_inv_cancel₀ hpos2.ne', one_mul,
    map_add, map_smul, map_add, map_smul]
  exact symOp_quadratic_shift_exact (bilinearOp_isSymmetric idx w u d v) (Γ (C x)) (Γ (C s)) α

/-- **Concrete Zero-Linear / Nonzero-Quadratic Bilinear Leakage Witness in `ℝ²`.** -/
theorem zero_linear_nonzero_quadratic_bilinear_witness :
    let e₀ : EuclideanSpace ℝ (Fin 2) := WithLp.toLp 2 ![1, 0]
    let e₁ : EuclideanSpace ℝ (Fin 2) := WithLp.toLp 2 ![0, 1]
    let w : Fin 1 → EuclideanSpace ℝ (Fin 2) := fun _ => e₁
    let u : Fin 1 → EuclideanSpace ℝ (Fin 2) := fun _ => e₁
    let d : Fin 1 → EuclideanSpace ℝ (Fin 2) := fun _ => e₀
    (∀ (x : EuclideanSpace ℝ (Fin 2)) (α : ℝ), inner ℝ e₀ (x + α • e₁) = inner ℝ e₀ x) ∧
      ∀ α : ℝ, α ≠ 0 →
        inner ℝ ((0 : EuclideanSpace ℝ (Fin 2)) + α • e₁)
          (bilinearOp Finset.univ w u d e₀ ((0 : EuclideanSpace ℝ (Fin 2)) + α • e₁)) -
        inner ℝ (0 : EuclideanSpace ℝ (Fin 2))
          (bilinearOp Finset.univ w u d e₀ 0) = α ^ 2 ∧
        α ^ 2 ≠ 0 := by
  intro e₀ e₁ w u d
  have h01 : inner ℝ e₀ e₁ = 0 := by
    rw [EuclideanSpace.inner_eq_star_dotProduct]; simp [e₀, e₁, dotProduct, Fin.sum_univ_two]
  have h00 : inner ℝ e₀ e₀ = 1 := by
    rw [EuclideanSpace.inner_eq_star_dotProduct]; simp [e₀, dotProduct, Fin.sum_univ_two]
  have h11 : inner ℝ e₁ e₁ = 1 := by
    rw [EuclideanSpace.inner_eq_star_dotProduct]; simp [e₁, dotProduct, Fin.sum_univ_two]
  refine ⟨fun x α => by rw [inner_add_right, real_inner_smul_right, h01, mul_zero, add_zero], ?_⟩
  intro α hα
  rw [symOp_quadratic_shift_exact (bilinearOp_isSymmetric Finset.univ w u d e₀) 0 e₁ α,
    inner_zero_left, mul_zero, zero_add, bilinearOp_apply]
  simp only [Finset.univ_unique, Fin.default_eq_zero, Finset.sum_singleton, w, u, d,
    h00, h11, one_smul, inner_add_right, real_inner_smul_right]
  exact ⟨by ring, pow_ne_zero 2 hα⟩

end ZeroCollateralAndBilinearLeakage

section SafeCorridorAndImpossibleCone

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

theorem linear_target_flip_threshold_iff {w_target x s : E} {b α : ℝ}
    (hgain : 0 < inner ℝ w_target s) :
    0 < inner ℝ w_target (x + α • s) + b ↔
      (-inner ℝ w_target x - b) / inner ℝ w_target s < α := by
  rw [inner_add_right, real_inner_smul_right, div_lt_iff₀ hgain]
  constructor <;> intro h <;> linarith

/-- Safe Lipschitz steering radius `min_{j ∈ S_prot} (M_j(x) / L_j)`. -/
def safeSteeringRadius {ι : Type*} (S_prot : Finset ι) (hS : S_prot.Nonempty)
    (M : ι → E → ℝ) (L : ι → ℝ) (x : E) : ℝ :=
  S_prot.inf' hS (fun j => M j x / L j)

/-- Safe steering magnitude ceiling `r_safe / ‖s‖`. -/
def safeSteeringCeiling {ι : Type*} (S_prot : Finset ι) (hS : S_prot.Nonempty)
    (M : ι → E → ℝ) (L : ι → ℝ) (x s : E) : ℝ :=
  safeSteeringRadius S_prot hS M L x / ‖s‖

omit [NormedAddCommGroup E] [InnerProductSpace ℝ E] in
theorem safeSteeringRadius_pos {ι : Type*} (S_prot : Finset ι) (hS : S_prot.Nonempty)
    (M : ι → E → ℝ) (L : ι → ℝ) (x : E)
    (hL : ∀ j ∈ S_prot, 0 < L j) (hM0 : ∀ j ∈ S_prot, 0 < M j x) :
    0 < safeSteeringRadius S_prot hS M L x := by
  unfold safeSteeringRadius; rw [Finset.lt_inf'_iff]; exact fun j hj => div_pos (hM0 j hj) (hL j hj)

omit [InnerProductSpace ℝ E] in
theorem safeSteeringCeiling_pos {ι : Type*} (S_prot : Finset ι) (hS : S_prot.Nonempty)
    (M : ι → E → ℝ) (L : ι → ℝ) (x : E) {s : E} (hs : s ≠ 0)
    (hL : ∀ j ∈ S_prot, 0 < L j) (hM0 : ∀ j ∈ S_prot, 0 < M j x) :
    0 < safeSteeringCeiling S_prot hS M L x s :=
  div_pos (safeSteeringRadius_pos S_prot hS M L x hL hM0) (norm_pos_iff.mpr hs)

/-- **Certified Safe Steering Corridor (`α_flip < α` and `|α| < α_max`):**
simultaneously flips the target linear readout positive and preserves every protected Lipschitz
margin ball. -/
theorem certified_safe_steering_corridor {ι : Type*} (w_target x : E) {s : E} (b : ℝ)
    (hs : s ≠ 0) (hgain : 0 < inner ℝ w_target s)
    (S_prot : Finset ι) (hS : S_prot.Nonempty)
    (M : ι → E → ℝ) (L : ι → ℝ)
    (hL : ∀ j ∈ S_prot, 0 < L j)
    (hLip : ∀ j ∈ S_prot, ∀ u v : E, |M j u - M j v| ≤ L j * ‖u - v‖)
    {α : ℝ}
    (hlo : (-inner ℝ w_target x - b) / inner ℝ w_target s < α)
    (hhi : |α| < safeSteeringCeiling S_prot hS M L x s) :
    0 < inner ℝ w_target (x + α • s) + b ∧
      ∀ j ∈ S_prot, 0 < M j (x + α • s) := by
  refine ⟨(linear_target_flip_threshold_iff hgain).mpr hlo, fun j hj => ?_⟩
  have hr_lt : |α| * ‖s‖ < safeSteeringRadius S_prot hS M L x :=
    (lt_div_iff₀ (norm_pos_iff.mpr hs)).mp hhi
  have hr_le_j : safeSteeringRadius S_prot hS M L x ≤ M j x / L j :=
    Finset.inf'_le (fun k => M k x / L k) hj
  have hcert : L j * (|α| * ‖s‖) < M j x := by
    have hmul := (lt_div_iff₀ (hL j hj)).mp (lt_of_lt_of_le hr_lt hr_le_j); linarith
  have hmem : x + α • s ∈ Metric.closedBall x (|α| * ‖s‖) := by
    rw [Metric.mem_closedBall, dist_eq_norm, add_sub_cancel_left, norm_smul, Real.norm_eq_abs]
  exact (lipschitz_margin_ball_slack_and_pos (hL j hj).le (hLip j hj) hcert (x + α • s) hmem).2

theorem certified_safe_steering_preserves_decisions {ι Y : Type*} (w_target x : E) {s : E} (b : ℝ)
    (hs : s ≠ 0) (hgain : 0 < inner ℝ w_target s)
    (S_prot : Finset ι) (hS : S_prot.Nonempty)
    (M : ι → E → ℝ) (L : ι → ℝ) (D_prot : ι → E → Y) (y_prot : ι → Y)
    (hL : ∀ j ∈ S_prot, 0 < L j)
    (hLip : ∀ j ∈ S_prot, ∀ u v : E, |M j u - M j v| ≤ L j * ‖u - v‖)
    (hD : ∀ j ∈ S_prot, ∀ z : E, 0 < M j z → D_prot j z = y_prot j)
    {α : ℝ}
    (hlo : (-inner ℝ w_target x - b) / inner ℝ w_target s < α)
    (hhi : |α| < safeSteeringCeiling S_prot hS M L x s) :
    0 < inner ℝ w_target (x + α • s) + b ∧
      ∀ j ∈ S_prot, D_prot j (x + α • s) = y_prot j := by
  have h := certified_safe_steering_corridor w_target x b hs hgain S_prot hS M L hL hLip hlo hhi
  exact ⟨h.1, fun j hj => hD j hj (x + α • s) (h.2 j hj)⟩

theorem linear_safe_steering_constraint_iff {w_prot x s : E} {c α : ℝ}
    (hneg : inner ℝ w_prot s < 0) :
    0 < inner ℝ w_prot (x + α • s) + c ↔
      α < (inner ℝ w_prot x + c) / (-inner ℝ w_prot s) := by
  rw [inner_add_right, real_inner_smul_right, lt_div_iff₀ (by linarith)]
  constructor <;> intro h <;> linarith

theorem impossible_steering_in_protected_span {ι : Type*} (S_prot : Finset ι)
    (w_prot : ι → E) (c : ι → ℝ) {w_target : E}
    (hspan : w_target = ∑ j ∈ S_prot, c j • w_prot j)
    {s : E} (hzero : ∀ j ∈ S_prot, inner ℝ (w_prot j) s = 0) :
    inner ℝ w_target s = 0 := by
  rw [hspan, sum_inner]
  exact Finset.sum_eq_zero fun j hj => by rw [real_inner_smul_left, hzero j hj, mul_zero]

theorem impossible_steering_conflicting_cone {ι : Type*} (S_prot : Finset ι)
    (w_prot : ι → E) (c : ι → ℝ) (hc : ∀ j ∈ S_prot, 0 ≤ c j)
    {w_target : E} (hcone : w_target = -(∑ j ∈ S_prot, c j • w_prot j))
    (s : E) (hgain : 0 < inner ℝ w_target s) :
    ∃ j ∈ S_prot, inner ℝ (w_prot j) s < 0 ∧
      ∀ (x : E) {α : ℝ}, 0 < α → inner ℝ (w_prot j) (x + α • s) < inner ℝ (w_prot j) x := by
  have hneg_sum : ∑ j ∈ S_prot, c j * inner ℝ (w_prot j) s < 0 := by
    rw [hcone, inner_neg_left, sum_inner] at hgain
    have hrew : ∑ j ∈ S_prot, inner ℝ (c j • w_prot j) s =
        ∑ j ∈ S_prot, c j * inner ℝ (w_prot j) s :=
      Finset.sum_congr rfl fun j _ => real_inner_smul_left _ _ _
    linarith
  by_contra hall
  push Not at hall
  have hnonneg : 0 ≤ ∑ j ∈ S_prot, c j * inner ℝ (w_prot j) s := by
    refine Finset.sum_nonneg fun j hj => ?_
    have hj_ge : 0 ≤ inner ℝ (w_prot j) s := by
      by_contra hlt; push Not at hlt
      rcases hall j hj hlt with ⟨x, α, hα, hge⟩
      rw [inner_add_right, real_inner_smul_right] at hge; nlinarith
    exact mul_nonneg (hc j hj) hj_ge
  linarith

end SafeCorridorAndImpossibleCone

end SteeringVectorExactGeometry

/-! ## Section 3: Indefinite Null-Cone Control, Sylvester Obstruction & LoRA Firewall -/

section IndefiniteNullConeControl

section SignatureDichotomy

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Nonlinear quadratic null cone `{s | ⟨s, H s⟩ = 0}`. -/
def quadNullCone (H : E →ₗ[ℝ] E) : Set E :=
  {s | inner ℝ s (H s) = 0}

/-- Exact zero-second-order-collateral cone at state `x`: `{s | ⟨x, H s⟩ = 0 ∧ ⟨s, H s⟩ = 0}`. -/
def zeroSecondOrderCone (H : E →ₗ[ℝ] E) (x : E) : Set E :=
  {s | inner ℝ x (H s) = 0 ∧ inner ℝ s (H s) = 0}

/-- Linear-safe + zero-cross-term steering subspace `W_protᗮ ∩ (H x)ᗮ`. -/
def linearAndCrossSubspace (W_prot : Submodule ℝ E) (H : E →ₗ[ℝ] E) (x : E) : Submodule ℝ E :=
  W_protᗮ ⊓ (Submodule.span ℝ {H x})ᗮ

def IsPosDefOn (H : E →ₗ[ℝ] E) (S : Submodule ℝ E) : Prop :=
  ∀ u ∈ S, u ≠ 0 → 0 < inner ℝ u (H u)

def IsNegDefOn (H : E →ₗ[ℝ] E) (S : Submodule ℝ E) : Prop :=
  ∀ u ∈ S, u ≠ 0 → inner ℝ u (H u) < 0

def IsStrictDefiniteOn (H : E →ₗ[ℝ] E) (S : Submodule ℝ E) : Prop :=
  IsPosDefOn H S ∨ IsNegDefOn H S

def IsIndefiniteOn (H : E →ₗ[ℝ] E) (S : Submodule ℝ E) : Prop :=
  (∃ u_pos ∈ S, 0 < inner ℝ u_pos (H u_pos)) ∧ (∃ u_neg ∈ S, inner ℝ u_neg (H u_neg) < 0)

/-- Diagonal symmetric operator on `EuclideanSpace ℝ (Fin N)`. -/
def diagOp {N : ℕ} (d : Fin N → ℝ) :
    EuclideanSpace ℝ (Fin N) →ₗ[ℝ] EuclideanSpace ℝ (Fin N) where
  toFun x := WithLp.toLp 2 (fun i => d i * x i)
  map_add' x y := by ext i; simp [mul_add]
  map_smul' c x := by ext i; simp [mul_left_comm]

theorem diagOp_inner {N : ℕ} (d : Fin N → ℝ) (x y : EuclideanSpace ℝ (Fin N)) :
    inner ℝ x (diagOp d y) = ∑ i : Fin N, d i * x i * y i := by
  rw [PiLp.inner_apply]; exact Finset.sum_congr rfl fun _ _ => by simp [diagOp]; ring

theorem diagOp_isSymmetric {N : ℕ} (d : Fin N → ℝ) : (diagOp d).IsSymmetric := fun x y => by
  rw [real_inner_comm y (diagOp d x), diagOp_inner, diagOp_inner]
  exact Finset.sum_congr rfl fun _ _ => by ring

theorem diagOp_quad {N : ℕ} (d : Fin N → ℝ) (x : EuclideanSpace ℝ (Fin N)) :
    inner ℝ x (diagOp d x) = ∑ i : Fin N, d i * (x i) ^ 2 := by
  rw [diagOp_inner]; exact Finset.sum_congr rfl fun _ _ => by ring

theorem quadForm_smul (H : E →ₗ[ℝ] E) (α : ℝ) (s : E) :
    inner ℝ (α • s) (H (α • s)) = α ^ 2 * inner ℝ s (H s) := by
  rw [map_smul, real_inner_smul_left, real_inner_smul_right]; ring

theorem quadNullCone_smul_closed {H : E →ₗ[ℝ] E} {s : E} (hs : s ∈ quadNullCone H) (α : ℝ) :
    α • s ∈ quadNullCone H := by
  change inner ℝ (α • s) (H (α • s)) = 0; rw [quadForm_smul, hs, mul_zero]

theorem zeroSecondOrderCone_smul_closed {H : E →ₗ[ℝ] E} {x s : E}
    (hs : s ∈ zeroSecondOrderCone H x) (α : ℝ) :
    α • s ∈ zeroSecondOrderCone H x :=
  ⟨by rw [map_smul, real_inner_smul_right, hs.1, mul_zero], by rw [quadForm_smul, hs.2, mul_zero]⟩

theorem zeroSecondOrderCone_iff_all_alpha_zero_collateral {H : E →ₗ[ℝ] E} (hSym : H.IsSymmetric)
    (x s : E) :
    s ∈ zeroSecondOrderCone H x ↔
      ∀ α : ℝ, inner ℝ (x + α • s) (H (x + α • s)) = inner ℝ x (H x) :=
  (symOp_quadratic_shift_zero_iff hSym x s).symm

theorem definite_bilinear_zero_collateral_impossible {H : E →ₗ[ℝ] E} {S : Submodule ℝ E}
    (hdef : IsStrictDefiniteOn H S) {s : E} (hs : s ∈ S) (h0 : inner ℝ s (H s) = 0) :
    s = 0 := by
  by_contra hne; rcases hdef with hpos | hneg
  · linarith [hpos s hs hne]
  · linarith [hneg s hs hne]

theorem zeroSecondOrderCone_iff_glu_even_zero_collateral {J : Type*} (idx : Finset J)
    {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (w u d : J → E) (v x s : E) :
    s ∈ zeroSecondOrderCone (bilinearOp idx w u d v) x ↔
      ∀ α : ℝ,
        inner ℝ v (gluMLP idx (gatedAct ψ) w u d (x + α • s) +
            gluMLP idx (gatedAct ψ) w u d (-(x + α • s))) =
          inner ℝ v (gluMLP idx (gatedAct ψ) w u d x + gluMLP idx (gatedAct ψ) w u d (-x)) := by
  rw [zeroSecondOrderCone_iff_all_alpha_zero_collateral (bilinearOp_isSymmetric idx w u d v) x s]
  refine forall_congr' fun α => ?_
  have hglu := glu_even_steered_collateral_eq_bilinear idx hψ w u d v x s α
  have hquad := symOp_quadratic_shift_exact (bilinearOp_isSymmetric idx w u d v) x s α
  constructor <;> intro h <;> linarith

theorem ker_subset_zeroSecondOrderCone {H : E →ₗ[ℝ] E} {x s : E} (hs : s ∈ LinearMap.ker H) :
    s ∈ zeroSecondOrderCone H x := by
  have h0 : H s = 0 := LinearMap.mem_ker.mp hs
  exact ⟨by rw [h0, inner_zero_right], by rw [h0, inner_zero_right]⟩

/-- **Strict Enlargement Beyond `ker H`:** `diag(1, -1)` has trivial kernel yet admits the nonzero
zero-collateral ray `s = (1, 1)`. -/
theorem zeroSecondOrderCone_strict_superset_of_ker_witness :
    let H : EuclideanSpace ℝ (Fin 2) →ₗ[ℝ] EuclideanSpace ℝ (Fin 2) := diagOp ![1, -1]
    let s : EuclideanSpace ℝ (Fin 2) := WithLp.toLp 2 ![1, 1]
    H.IsSymmetric ∧ LinearMap.ker H = ⊥ ∧ s ≠ 0 ∧ s ∈ zeroSecondOrderCone H s ∧
      ∀ α : ℝ, inner ℝ (s + α • s) (H (s + α • s)) = inner ℝ s (H s) := by
  intro H s
  have hSym : H.IsSymmetric := diagOp_isSymmetric ![1, -1]
  have hker : LinearMap.ker H = ⊥ := by
    rw [Submodule.eq_bot_iff]; intro v hv; ext i
    have hi := congrFun (congrArg WithLp.ofLp (LinearMap.mem_ker.mp hv)) i
    fin_cases i
    · simpa [H, diagOp] using hi
    · have h1 : -v.ofLp 1 = 0 := by simpa [H, diagOp] using hi
      change v.ofLp 1 = 0; linarith
  have hs_ne : s ≠ 0 := fun h0 => by
    have h := congrFun (congrArg WithLp.ofLp h0) 0; norm_num [s] at h
  have hquad : inner ℝ s (H s) = 0 := by rw [diagOp_quad, Fin.sum_univ_two]; norm_num [s]
  exact ⟨hSym, hker, hs_ne, ⟨hquad, hquad⟩,
    (zeroSecondOrderCone_iff_all_alpha_zero_collateral hSym s s).mp ⟨hquad, hquad⟩⟩

theorem mem_linearAndCrossSubspace_iff (W_prot : Submodule ℝ E) {H : E →ₗ[ℝ] E}
    (hSym : H.IsSymmetric) (x s : E) :
    s ∈ linearAndCrossSubspace W_prot H x ↔
      (∀ w ∈ W_prot, inner ℝ w s = 0) ∧ inner ℝ x (H s) = 0 := by
  unfold linearAndCrossSubspace
  rw [Submodule.mem_inf, Submodule.mem_orthogonal, Submodule.mem_orthogonal]
  refine ⟨fun ⟨hW, hH⟩ => ⟨hW, by
      have h0 := hH (H x) (Submodule.subset_span (Set.mem_singleton _)); rwa [hSym x s] at h0⟩,
    fun ⟨hW, hcross⟩ => ⟨hW, fun y hy => ?_⟩⟩
  rcases Submodule.mem_span_singleton.mp hy with ⟨c, rfl⟩
  rw [real_inner_smul_left, hSym x s, hcross, mul_zero]

theorem linearAndCrossSubspace_zero_linear_and_cross (W_prot : Submodule ℝ E) {H : E →ₗ[ℝ] E}
    (hSym : H.IsSymmetric) {x s : E} (hs : s ∈ linearAndCrossSubspace W_prot H x) (α : ℝ) :
    (∀ w ∈ W_prot, inner ℝ w (x + α • s) = inner ℝ w x) ∧
      inner ℝ (x + α • s) (H (x + α • s)) - inner ℝ x (H x) =
        α ^ 2 * inner ℝ s (H s) := by
  rcases (mem_linearAndCrossSubspace_iff W_prot hSym x s).mp hs with ⟨hW, hcross⟩
  exact ⟨fun w hw => by rw [inner_add_right, real_inner_smul_right, hW w hw, mul_zero, add_zero],
    by rw [symOp_quadratic_shift_exact hSym x s α, hcross]; ring⟩

theorem definite_on_linearAndCross_blocks_all_alpha_steering (W_prot : Submodule ℝ E)
    {H : E →ₗ[ℝ] E} (hSym : H.IsSymmetric) (x : E)
    (hdef : IsStrictDefiniteOn H (linearAndCrossSubspace W_prot H x))
    {s : E} (hs : s ∈ linearAndCrossSubspace W_prot H x)
    (hall : ∀ α : ℝ, inner ℝ (x + α • s) (H (x + α • s)) = inner ℝ x (H x)) :
    s = 0 :=
  definite_bilinear_zero_collateral_impossible hdef hs
    ((zeroSecondOrderCone_iff_all_alpha_zero_collateral hSym x s).mpr hall).2

theorem indefinite_pair_linearly_independent {H : E →ₗ[ℝ] E} {u_pos u_neg : E}
    (hpos : 0 < inner ℝ u_pos (H u_pos)) (hneg : inner ℝ u_neg (H u_neg) < 0) :
    (∀ c₁ c₂ : ℝ, c₁ • u_pos + c₂ • u_neg = 0 → c₁ = 0 ∧ c₂ = 0) ∧
      (∀ t : ℝ, u_pos + t • u_neg ≠ 0) := by
  have hu_neg_ne : u_neg ≠ 0 := fun h0 => by
    rw [h0, map_zero, inner_zero_right] at hneg; linarith
  have hind : ∀ c₁ c₂ : ℝ, c₁ • u_pos + c₂ • u_neg = 0 → c₁ = 0 ∧ c₂ = 0 := fun c₁ c₂ hlin => by
    have hc1 : c₁ = 0 := by
      by_contra hc1_ne
      have hu_pos_eq : u_pos = (-c₂ / c₁) • u_neg := calc
        u_pos = c₁⁻¹ • (c₁ • u_pos) := by rw [smul_smul, inv_mul_cancel₀ hc1_ne, one_smul]
        _ = c₁⁻¹ • ((-c₂) • u_neg) := by rw [neg_smul, eq_neg_of_add_eq_zero_left hlin]
        _ = (-c₂ / c₁) • u_neg := by rw [smul_smul]; congr 1; ring
      have hq : inner ℝ u_pos (H u_pos) = (-c₂ / c₁) ^ 2 * inner ℝ u_neg (H u_neg) := by
        conv_lhs => rw [hu_pos_eq]
        exact quadForm_smul H (-c₂ / c₁) u_neg
      linarith [mul_nonpos_of_nonneg_of_nonpos (sq_nonneg (-c₂ / c₁)) hneg.le]
    rw [hc1, zero_smul, zero_add] at hlin
    exact ⟨hc1, (smul_eq_zero.mp hlin).resolve_right hu_neg_ne⟩
  exact ⟨hind, fun t ht => by have := (hind 1 t (by simpa using ht)).1; norm_num at this⟩

/-- **Closed-Form Quadratic Null-Cone Line Intersection (`Δ = b² - a c ≥ 0`).** -/
theorem quadratic_line_intersection_closed_form {H : E →ₗ[ℝ] E} (hSym : H.IsSymmetric)
    (s₀ u : E) (hopp : inner ℝ s₀ (H s₀) * inner ℝ u (H u) ≤ 0)
    (ha : inner ℝ u (H u) ≠ 0) :
    let a : ℝ := inner ℝ u (H u)
    let b : ℝ := inner ℝ s₀ (H u)
    let c : ℝ := inner ℝ s₀ (H s₀)
    let Δ : ℝ := b ^ 2 - a * c
    let t_pos : ℝ := (-b + Real.sqrt Δ) / a
    let t_neg : ℝ := (-b - Real.sqrt Δ) / a
    0 ≤ Δ ∧
      inner ℝ (s₀ + t_pos • u) (H (s₀ + t_pos • u)) = 0 ∧
      inner ℝ (s₀ + t_neg • u) (H (s₀ + t_neg • u)) = 0 ∧
      t_pos * t_neg = c / a ∧
      ∃ t : ℝ, (t = t_pos ∨ t = t_neg) ∧
        inner ℝ (s₀ + t • u) (H (s₀ + t • u)) = 0 ∧
        t ^ 2 ≤ |c| / |a| := by
  intro a b c Δ t_pos t_neg
  have ha' : a ≠ 0 := ha
  have hΔ_nn : 0 ≤ Δ := by dsimp only [Δ]; nlinarith [sq_nonneg b, mul_comm c a]
  have hsq : Real.sqrt Δ ^ 2 = Δ := Real.sq_sqrt hΔ_nn
  have hquad_eval : ∀ t : ℝ, inner ℝ (s₀ + t • u) (H (s₀ + t • u)) = a * t ^ 2 + 2 * b * t + c :=
    fun t => by have := symOp_quadratic_shift_exact hSym s₀ u t; dsimp only [a, b, c]; linarith
  have hroot_plus : inner ℝ (s₀ + t_pos • u) (H (s₀ + t_pos • u)) = 0 := by
    rw [hquad_eval]
    calc a * t_pos ^ 2 + 2 * b * t_pos + c = (Real.sqrt Δ ^ 2 - (b ^ 2 - a * c)) / a := by
          dsimp only [t_pos]; field_simp [ha']; ring
      _ = 0 := by rw [hsq]; dsimp only [Δ]; simp
  have hroot_minus : inner ℝ (s₀ + t_neg • u) (H (s₀ + t_neg • u)) = 0 := by
    rw [hquad_eval]
    calc a * t_neg ^ 2 + 2 * b * t_neg + c = (Real.sqrt Δ ^ 2 - (b ^ 2 - a * c)) / a := by
          dsimp only [t_neg]; field_simp [ha']; ring
      _ = 0 := by rw [hsq]; dsimp only [Δ]; simp
  have hprod : t_pos * t_neg = c / a := by
    calc t_pos * t_neg = (b ^ 2 - Real.sqrt Δ ^ 2) / a ^ 2 := by dsimp only [t_pos, t_neg]; ring
      _ = c / a := by rw [hsq]; dsimp only [Δ]; field_simp [ha']; ring
  refine ⟨hΔ_nn, hroot_plus, hroot_minus, hprod, ?_⟩
  have hprod_sq : t_pos ^ 2 * t_neg ^ 2 = (|c| / |a|) ^ 2 := by
    calc t_pos ^ 2 * t_neg ^ 2 = (t_pos * t_neg) ^ 2 := by ring
      _ = c ^ 2 / a ^ 2 := by rw [hprod, div_pow]
      _ = (|c| / |a|) ^ 2 := by rw [← sq_abs c, ← sq_abs a, ← div_pow]
  have hratio_nn : 0 ≤ |c| / |a| := div_nonneg (abs_nonneg c) (abs_nonneg a)
  by_cases hcmp : t_pos ^ 2 ≤ t_neg ^ 2
  · exact ⟨t_pos, Or.inl rfl, hroot_plus, by nlinarith [sq_nonneg t_pos, sq_nonneg (|c| / |a| - t_pos ^ 2)]⟩
  · exact ⟨t_neg, Or.inr rfl, hroot_minus, by nlinarith [sq_nonneg t_neg, sq_nonneg (|c| / |a| - t_neg ^ 2)]⟩

/-- **Indefinite Null-Cone Nonzero Existence Theorem:** whenever `H` is indefinite on
`W_protᗮ ∩ (H x)ᗮ`, a nonzero vector in that subspace achieves all-`α` zero linear and quadratic
collateral. -/
theorem indefinite_null_cone_nonzero_exists (W_prot : Submodule ℝ E) {H : E →ₗ[ℝ] E}
    (hSym : H.IsSymmetric) (x : E)
    (hind : IsIndefiniteOn H (linearAndCrossSubspace W_prot H x)) :
    ∃ s ∈ linearAndCrossSubspace W_prot H x,
      s ≠ 0 ∧
      (∀ w ∈ W_prot, ∀ α : ℝ, inner ℝ w (x + α • s) = inner ℝ w x) ∧
      (∀ α : ℝ, inner ℝ (x + α • s) (H (x + α • s)) = inner ℝ x (H x)) := by
  set S := linearAndCrossSubspace W_prot H x
  rcases hind with ⟨⟨u_pos, hu_posS, hpos⟩, ⟨u_neg, hu_negS, hneg⟩⟩
  rcases (quadratic_line_intersection_closed_form hSym u_pos u_neg
    (mul_nonpos_of_nonneg_of_nonpos hpos.le hneg.le) hneg.ne).2.2.2.2 with ⟨t, _, hquad0, _⟩
  let s : E := u_pos + t • u_neg
  have hsS : s ∈ S := S.add_mem hu_posS (S.smul_mem t hu_negS)
  have hlc := linearAndCrossSubspace_zero_linear_and_cross W_prot hSym hsS
  exact ⟨s, hsS, (indefinite_pair_linearly_independent hpos hneg).2 t,
    fun w hw α => (hlc α).1 w hw, fun α => by have h := (hlc α).2; rw [hquad0, mul_zero] at h; linarith⟩

/-- **Codimension-`≤ 2` Indefinite Null-Cone Repair of Any First-Order Steerer `s₀`.** -/
theorem indefinite_null_cone_exact_solution (W_prot : Submodule ℝ E) {H : E →ₗ[ℝ] E}
    (hSym : H.IsSymmetric) (x : E) {s₀ u_pos u_neg : E}
    (hs₀ : s₀ ∈ linearAndCrossSubspace W_prot H x)
    (hu_pos : u_pos ∈ linearAndCrossSubspace W_prot H x)
    (hu_neg : u_neg ∈ linearAndCrossSubspace W_prot H x)
    (hpos : 0 < inner ℝ u_pos (H u_pos)) (hneg : inner ℝ u_neg (H u_neg) < 0) :
    ∃ u : E, (u = u_pos ∨ u = u_neg) ∧
      ∃ t : ℝ,
        s₀ + t • u ∈ linearAndCrossSubspace W_prot H x ∧
        t ^ 2 ≤ |inner ℝ s₀ (H s₀)| / |inner ℝ u (H u)| ∧
        (∀ w ∈ W_prot, ∀ α : ℝ, inner ℝ w (x + α • (s₀ + t • u)) = inner ℝ w x) ∧
        (∀ α : ℝ,
          inner ℝ (x + α • (s₀ + t • u)) (H (x + α • (s₀ + t • u))) = inner ℝ x (H x)) := by
  set S := linearAndCrossSubspace W_prot H x
  have hmk : ∀ {u : E}, u ∈ S → inner ℝ s₀ (H s₀) * inner ℝ u (H u) ≤ 0 → inner ℝ u (H u) ≠ 0 →
      ∃ t : ℝ, s₀ + t • u ∈ S ∧ t ^ 2 ≤ |inner ℝ s₀ (H s₀)| / |inner ℝ u (H u)| ∧
        (∀ w ∈ W_prot, ∀ α : ℝ, inner ℝ w (x + α • (s₀ + t • u)) = inner ℝ w x) ∧
        (∀ α : ℝ, inner ℝ (x + α • (s₀ + t • u)) (H (x + α • (s₀ + t • u))) = inner ℝ x (H x)) :=
    fun {u} huS hopp ha => by
      rcases (quadratic_line_intersection_closed_form hSym s₀ u hopp ha).2.2.2.2 with ⟨t, _, hquad0, ht_le⟩
      have hsS : s₀ + t • u ∈ S := S.add_mem hs₀ (S.smul_mem t huS)
      have hlc := linearAndCrossSubspace_zero_linear_and_cross W_prot hSym hsS
      exact ⟨t, hsS, ht_le, fun w hw α => (hlc α).1 w hw,
        fun α => by have h := (hlc α).2; rw [hquad0, mul_zero] at h; linarith⟩
  by_cases hc : 0 ≤ inner ℝ s₀ (H s₀)
  · exact ⟨u_neg, Or.inr rfl, hmk hu_neg (mul_nonpos_of_nonneg_of_nonpos hc hneg.le) hneg.ne⟩
  · exact ⟨u_pos, Or.inl rfl, hmk hu_pos (mul_nonpos_of_nonpos_of_nonneg (not_le.mp hc).le hpos.le) hpos.ne'⟩

theorem indefinite_null_cone_glu_zero_collateral (W_prot : Submodule ℝ E) {J : Type*}
    (idx : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (w u d : J → E) (v x : E)
    {s₀ u_pos u_neg : E}
    (hs₀ : s₀ ∈ linearAndCrossSubspace W_prot (bilinearOp idx w u d v) x)
    (hu_pos : u_pos ∈ linearAndCrossSubspace W_prot (bilinearOp idx w u d v) x)
    (hu_neg : u_neg ∈ linearAndCrossSubspace W_prot (bilinearOp idx w u d v) x)
    (hpos : 0 < inner ℝ u_pos (bilinearOp idx w u d v u_pos))
    (hneg : inner ℝ u_neg (bilinearOp idx w u d v u_neg) < 0) :
    ∃ s ∈ linearAndCrossSubspace W_prot (bilinearOp idx w u d v) x,
      (∀ w_p ∈ W_prot, ∀ α : ℝ, inner ℝ w_p (x + α • s) = inner ℝ w_p x) ∧
      (∀ α : ℝ,
        inner ℝ v (gluMLP idx (gatedAct ψ) w u d (x + α • s) +
            gluMLP idx (gatedAct ψ) w u d (-(x + α • s))) =
          inner ℝ v (gluMLP idx (gatedAct ψ) w u d x +
            gluMLP idx (gatedAct ψ) w u d (-x))) := by
  have hSym := bilinearOp_isSymmetric idx w u d v
  rcases indefinite_null_cone_exact_solution W_prot hSym x hs₀ hu_pos hu_neg hpos hneg with
    ⟨u_pick, _, t, hsS, _, hlin, hquad⟩
  exact ⟨s₀ + t • u_pick, hsS, hlin,
    (zeroSecondOrderCone_iff_glu_even_zero_collateral idx hψ w u d v x _).mp
      ((zeroSecondOrderCone_iff_all_alpha_zero_collateral hSym x _).mpr hquad)⟩

/-- **Exact Target-Efficiency Lower Bound for Unit Indefinite Null-Cone Steering.** -/
theorem indefinite_null_cone_target_gain_bound (W_prot : Submodule ℝ E) {H : E →ₗ[ℝ] E}
    (hSym : H.IsSymmetric) (x : E) {w_target w_blocked w_safe u : E}
    (hdecomp : w_target = w_blocked + w_safe)
    (hS : w_safe ∈ linearAndCrossSubspace W_prot H x)
    (hB : w_blocked ∈ (linearAndCrossSubspace W_prot H x)ᗮ)
    (hne : w_safe ≠ 0)
    (huS : u ∈ linearAndCrossSubspace W_prot H x) (hu1 : ‖u‖ = 1)
    (horth : inner ℝ (unitDir w_safe) u = 0)
    (hopp : inner ℝ (unitDir w_safe) (H (unitDir w_safe)) * inner ℝ u (H u) ≤ 0)
    (ha : inner ℝ u (H u) ≠ 0) :
    ∃ s_nc ∈ linearAndCrossSubspace W_prot H x,
      ‖s_nc‖ = 1 ∧
      (∀ w ∈ W_prot, ∀ α : ℝ, inner ℝ w (x + α • s_nc) = inner ℝ w x) ∧
      (∀ α : ℝ, inner ℝ (x + α • s_nc) (H (x + α • s_nc)) = inner ℝ x (H x)) ∧
      ‖w_safe‖ / Real.sqrt (1 + |inner ℝ (unitDir w_safe) (H (unitDir w_safe))| / |inner ℝ u (H u)|)
        ≤ inner ℝ w_target s_nc := by
  set S := linearAndCrossSubspace W_prot H x
  set s₀ := unitDir w_safe
  have hs₀S : s₀ ∈ S := S.smul_mem _ hS
  rcases (quadratic_line_intersection_closed_form hSym s₀ u hopp ha).2.2.2.2 with ⟨t, _, hquad0, ht_le⟩
  let v : E := s₀ + t • u
  have hvS : v ∈ S := S.add_mem hs₀S (S.smul_mem t huS)
  have hv_norm_sq : ‖v‖ ^ 2 = 1 + t ^ 2 := by
    dsimp only [v]
    rw [← real_inner_self_eq_norm_sq, inner_add_left, inner_add_right, inner_add_right,
      real_inner_self_eq_norm_sq, norm_unitDir hne, real_inner_smul_right, horth, mul_zero,
      real_inner_smul_left, real_inner_comm s₀ u, horth, mul_zero,
      real_inner_smul_left, real_inner_smul_right, real_inner_self_eq_norm_sq, hu1]; ring
  have hv_ne : v ≠ 0 := fun h0 => by rw [h0, norm_zero] at hv_norm_sq; nlinarith [sq_nonneg t]
  let s_nc : E := unitDir v
  have hs_ncS : s_nc ∈ S := S.smul_mem _ hvS
  have hs_nc_quad : inner ℝ s_nc (H s_nc) = 0 := by
    dsimp only [s_nc, unitDir]; rw [quadForm_smul, hquad0, mul_zero]
  have hlc := linearAndCrossSubspace_zero_linear_and_cross W_prot hSym hs_ncS
  have hwsafe_pos : 0 < ‖w_safe‖ := norm_pos_iff.mpr hne
  have hwu : inner ℝ w_safe u = 0 := by
    rw [show w_safe = ‖w_safe‖ • s₀ by
        dsimp only [s₀, unitDir]; rw [smul_smul, mul_inv_cancel₀ hwsafe_pos.ne', one_smul],
      real_inner_smul_left, horth, mul_zero]
  have hinner_v : inner ℝ w_target v = ‖w_safe‖ := by
    rw [hdecomp, inner_add_left, real_inner_comm v w_blocked,
      (Submodule.mem_orthogonal S w_blocked).mp hB v hvS, zero_add]
    dsimp only [v, s₀, unitDir]
    rw [inner_add_right, real_inner_smul_right, real_inner_smul_right, hwu, mul_zero, add_zero,
      real_inner_self_eq_norm_sq]
    field_simp [hwsafe_pos.ne']
  have hinner_nc : inner ℝ w_target s_nc = ‖w_safe‖ / Real.sqrt (1 + t ^ 2) := by
    dsimp only [s_nc, unitDir]
    rw [real_inner_smul_right, hinner_v, ← hv_norm_sq, Real.sqrt_sq (norm_nonneg v), inv_mul_eq_div]
  refine ⟨s_nc, hs_ncS, norm_unitDir hv_ne, fun w hw α => (hlc α).1 w hw,
    fun α => by have h := (hlc α).2; rw [hs_nc_quad, mul_zero] at h; linarith, ?_⟩
  rw [hinner_nc]
  exact div_le_div_of_nonneg_left (norm_nonneg w_safe) (Real.sqrt_pos.mpr (by positivity))
    (Real.sqrt_le_sqrt (by linarith))

theorem indefinite_null_cone_flip_amplitude_ratio {g₀ g_nc r M : ℝ}
    (hg₀ : 0 < g₀) (hr : 0 ≤ r) (hM : 0 < M)
    (heff : g₀ / Real.sqrt (1 + r) ≤ g_nc) :
    M / g_nc ≤ (M / g₀) * Real.sqrt (1 + r) ∧
      (M / g₀) * Real.sqrt (1 + r) ≤ (M / g₀) * (1 + r / 2) := by
  have hsqrt_pos : 0 < Real.sqrt (1 + r) := Real.sqrt_pos.mpr (by linarith)
  have h1 : M / g_nc ≤ (M / g₀) * Real.sqrt (1 + r) := calc
    M / g_nc ≤ M / (g₀ / Real.sqrt (1 + r)) := div_le_div_of_nonneg_left hM.le (div_pos hg₀ hsqrt_pos) heff
    _ = (M / g₀) * Real.sqrt (1 + r) := by field_simp [hg₀.ne', hsqrt_pos.ne']
  have hsqrt_lin : Real.sqrt (1 + r) ≤ 1 + r / 2 := calc
    Real.sqrt (1 + r) ≤ Real.sqrt ((1 + r / 2) ^ 2) := Real.sqrt_le_sqrt (by nlinarith [sq_nonneg r])
    _ = 1 + r / 2 := Real.sqrt_sq (by linarith)
  exact ⟨h1, mul_le_mul_of_nonneg_left hsqrt_lin (div_nonneg hM.le hg₀.le)⟩

end SignatureDichotomy

section SimultaneousSylvesterObstruction

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Weighted linear combination `∑_{j ∈ S_quad} lam_j • H_j`. -/
def weightedSumOp {κ : Type*} (S_quad : Finset κ) (lam : κ → ℝ)
    (H : κ → (E →ₗ[ℝ] E)) : E →ₗ[ℝ] E :=
  ∑ j ∈ S_quad, (lam j) • H j

theorem weightedSumOp_quadForm_eq {κ : Type*} (S_quad : Finset κ) (lam : κ → ℝ)
    (H : κ → (E →ₗ[ℝ] E)) (u : E) :
    inner ℝ u (weightedSumOp S_quad lam H u) = ∑ j ∈ S_quad, lam j * inner ℝ u (H j u) := by
  simp only [weightedSumOp, LinearMap.sum_apply, LinearMap.smul_apply, inner_sum, real_inner_smul_right]

theorem weightedSumOp_isSymmetric {κ : Type*} (S_quad : Finset κ) (lam : κ → ℝ)
    (H : κ → (E →ₗ[ℝ] E)) (hSym : ∀ j ∈ S_quad, (H j).IsSymmetric) :
    (weightedSumOp S_quad lam H).IsSymmetric := fun x y => by
  simp only [weightedSumOp, LinearMap.sum_apply, LinearMap.smul_apply, sum_inner, inner_sum]
  exact Finset.sum_congr rfl fun j hj => by rw [real_inner_smul_left, real_inner_smul_right, hSym j hj x y]

/-- **Multi-Contrast Simultaneous Null-Cone Sylvester Obstruction:** if any linear combination
`∑ lam_j H_j` is strictly definite on `S`, no nonzero `s ∈ S` lies in all quadratic null cones. -/
theorem simultaneous_null_cone_sylvester_obstruction {κ : Type*} (S_quad : Finset κ)
    (H : κ → (E →ₗ[ℝ] E)) (S : Submodule ℝ E) (lam : κ → ℝ)
    (hdef : IsStrictDefiniteOn (weightedSumOp S_quad lam H) S)
    {s : E} (hs : s ∈ S) (h0 : ∀ j ∈ S_quad, inner ℝ s (H j s) = 0) :
    s = 0 :=
  definite_bilinear_zero_collateral_impossible hdef hs <| by
    rw [weightedSumOp_quadForm_eq]; exact Finset.sum_eq_zero fun j hj => by rw [h0 j hj, mul_zero]

theorem simultaneous_nonneg_cone_sylvester_obstruction {κ : Type*} (S_quad : Finset κ)
    (H : κ → (E →ₗ[ℝ] E)) (S : Submodule ℝ E) (lam : κ → ℝ)
    (hlam : ∀ j ∈ S_quad, 0 ≤ lam j)
    (hneg : IsNegDefOn (weightedSumOp S_quad lam H) S)
    {s : E} (hs : s ∈ S) (hnn : ∀ j ∈ S_quad, 0 ≤ inner ℝ s (H j s)) :
    s = 0 := by
  by_contra hne
  have hge : 0 ≤ inner ℝ s (weightedSumOp S_quad lam H s) := by
    rw [weightedSumOp_quadForm_eq]; exact Finset.sum_nonneg fun j hj => mul_nonneg (hlam j hj) (hnn j hj)
  linarith [hneg s hs hne]

theorem simultaneous_bilinear_collateral_sylvester_obstruction (W_prot : Submodule ℝ E)
    {κ : Type*} (S_quad : Finset κ) (H : κ → (E →ₗ[ℝ] E))
    (hSym : ∀ j ∈ S_quad, (H j).IsSymmetric) (x : E) (lam : κ → ℝ)
    (hdef : IsStrictDefiniteOn (weightedSumOp S_quad lam H)
      (W_protᗮ ⊓ (⨅ j ∈ S_quad, (Submodule.span ℝ {H j x})ᗮ)))
    {s : E} (hs : s ∈ W_protᗮ ⊓ (⨅ j ∈ S_quad, (Submodule.span ℝ {H j x})ᗮ))
    (hall : ∀ j ∈ S_quad, ∀ α : ℝ,
      inner ℝ (x + α • s) (H j (x + α • s)) = inner ℝ x (H j x)) :
    s = 0 :=
  simultaneous_null_cone_sylvester_obstruction S_quad H _ lam hdef hs fun j hj =>
    ((zeroSecondOrderCone_iff_all_alpha_zero_collateral (hSym j hj) x s).mpr (hall j hj)).2

/-- **Sharp Multi-Contrast Obstruction Witness (`ℝ²`):** `diag(2, -1)` and `diag(-1, 2)` are each
indefinite yet sum to `I ≻ 0`, forcing zero common null cone. -/
theorem simultaneous_indefinite_pair_obstruction_witness :
    let H₁ : EuclideanSpace ℝ (Fin 2) →ₗ[ℝ] EuclideanSpace ℝ (Fin 2) := diagOp ![2, -1]
    let H₂ : EuclideanSpace ℝ (Fin 2) →ₗ[ℝ] EuclideanSpace ℝ (Fin 2) := diagOp ![-1, 2]
    H₁.IsSymmetric ∧ H₂.IsSymmetric ∧
      IsIndefiniteOn H₁ ⊤ ∧ IsIndefiniteOn H₂ ⊤ ∧
      IsPosDefOn (H₁ + H₂) ⊤ ∧
      ∀ s : EuclideanSpace ℝ (Fin 2),
        inner ℝ s (H₁ s) = 0 → inner ℝ s (H₂ s) = 0 → s = 0 := by
  intro H₁ H₂
  let e₀ : EuclideanSpace ℝ (Fin 2) := WithLp.toLp 2 ![1, 0]
  let e₁ : EuclideanSpace ℝ (Fin 2) := WithLp.toLp 2 ![0, 1]
  have hsum_pos : IsPosDefOn (H₁ + H₂) ⊤ := fun u _ hne => by
    rw [LinearMap.add_apply, inner_add_right, diagOp_quad, diagOp_quad, Fin.sum_univ_two, Fin.sum_univ_two]
    have hnorm_pos : 0 < ‖u‖ ^ 2 := sq_pos_of_pos (norm_pos_iff.mpr hne)
    rw [← real_inner_self_eq_norm_sq, PiLp.inner_apply, Fin.sum_univ_two] at hnorm_pos
    simp only [RCLike.inner_apply, conj_trivial] at hnorm_pos
    simp only [Matrix.cons_val_zero, Matrix.cons_val_one] at *
    nlinarith [sq_nonneg (u.ofLp 0), sq_nonneg (u.ofLp 1)]
  refine ⟨diagOp_isSymmetric _, diagOp_isSymmetric _,
    ⟨⟨e₀, trivial, by rw [diagOp_quad, Fin.sum_univ_two]; norm_num [e₀]⟩,
     ⟨e₁, trivial, by rw [diagOp_quad, Fin.sum_univ_two]; norm_num [e₁]⟩⟩,
    ⟨⟨e₁, trivial, by rw [diagOp_quad, Fin.sum_univ_two]; norm_num [e₁]⟩,
     ⟨e₀, trivial, by rw [diagOp_quad, Fin.sum_univ_two]; norm_num [e₀]⟩⟩,
    hsum_pos, fun s hs1 hs2 => definite_bilinear_zero_collateral_impossible (Or.inl hsum_pos) trivial <| by
      rw [LinearMap.add_apply, inner_add_right, hs1, hs2, add_zero]⟩

/-- **Contrasting Simultaneous Indefinite Solution Witness (`ℝ³`, Outside Both Kernels).** -/
theorem simultaneous_indefinite_solution_witness :
    let H₁ : EuclideanSpace ℝ (Fin 3) →ₗ[ℝ] EuclideanSpace ℝ (Fin 3) := diagOp ![1, -1, 0]
    let H₂ : EuclideanSpace ℝ (Fin 3) →ₗ[ℝ] EuclideanSpace ℝ (Fin 3) := diagOp ![1, 0, -1]
    let s : EuclideanSpace ℝ (Fin 3) := WithLp.toLp 2 ![1, 1, 1]
    H₁.IsSymmetric ∧ H₂.IsSymmetric ∧
      IsIndefiniteOn H₁ ⊤ ∧ IsIndefiniteOn H₂ ⊤ ∧
      s ≠ 0 ∧ H₁ s ≠ 0 ∧ H₂ s ≠ 0 ∧
      (∀ α : ℝ, inner ℝ (s + α • s) (H₁ (s + α • s)) = inner ℝ s (H₁ s)) ∧
      (∀ α : ℝ, inner ℝ (s + α • s) (H₂ (s + α • s)) = inner ℝ s (H₂ s)) := by
  intro H₁ H₂ s
  let e₀ : EuclideanSpace ℝ (Fin 3) := WithLp.toLp 2 ![1, 0, 0]
  let e₁ : EuclideanSpace ℝ (Fin 3) := WithLp.toLp 2 ![0, 1, 0]
  let e₂ : EuclideanSpace ℝ (Fin 3) := WithLp.toLp 2 ![0, 0, 1]
  have hSym1 := diagOp_isSymmetric (![1, -1, 0] : Fin 3 → ℝ)
  have hSym2 := diagOp_isSymmetric (![1, 0, -1] : Fin 3 → ℝ)
  have hq1 : inner ℝ s (H₁ s) = 0 := by rw [diagOp_quad, Fin.sum_univ_three]; simp [s, Fin.isValue]
  have hq2 : inner ℝ s (H₂ s) = 0 := by rw [diagOp_quad, Fin.sum_univ_three]; simp [s, Fin.isValue]
  exact ⟨hSym1, hSym2,
    ⟨⟨e₀, trivial, by rw [diagOp_quad, Fin.sum_univ_three]; simp [e₀, Fin.isValue]⟩,
     ⟨e₁, trivial, by rw [diagOp_quad, Fin.sum_univ_three]; simp [e₁, Fin.isValue]⟩⟩,
    ⟨⟨e₀, trivial, by rw [diagOp_quad, Fin.sum_univ_three]; simp [e₀, Fin.isValue]⟩,
     ⟨e₂, trivial, by rw [diagOp_quad, Fin.sum_univ_three]; simp [e₂, Fin.isValue]⟩⟩,
    fun h0 => by have h := congrFun (congrArg WithLp.ofLp h0) 0; norm_num [s] at h,
    fun h0 => by have h := congrFun (congrArg WithLp.ofLp h0) 0; norm_num [H₁, diagOp, s] at h,
    fun h0 => by have h := congrFun (congrArg WithLp.ofLp h0) 0; norm_num [H₂, diagOp, s] at h,
    (zeroSecondOrderCone_iff_all_alpha_zero_collateral hSym1 s s).mp ⟨hq1, hq1⟩,
    (zeroSecondOrderCone_iff_all_alpha_zero_collateral hSym2 s s).mp ⟨hq2, hq2⟩⟩

end SimultaneousSylvesterObstruction

section LoRAFirewallNullCone

/-- Coordinate-space nonlinear zero-second-order-collateral cone `{s | sᵀ H_v s = 0 ∧ xᵀ H_v s = 0}`. -/
def bilinearMatrixNullCone {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ) (x : Fin n → ℝ) : Set (Fin n → ℝ) :=
  {s | dotProduct s ((bilinearMatrix Wg Wu Wd v).mulVec s) = 0 ∧
       dotProduct x ((bilinearMatrix Wg Wu Wd v).mulVec s) = 0}

theorem bilinearMatrix_quad_shift_exact {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ) (x s : Fin n → ℝ) (α : ℝ) :
    dotProduct (x + α • s) ((bilinearMatrix Wg Wu Wd v).mulVec (x + α • s)) -
        dotProduct x ((bilinearMatrix Wg Wu Wd v).mulVec x) =
      2 * α * dotProduct x ((bilinearMatrix Wg Wu Wd v).mulVec s) +
        α ^ 2 * dotProduct s ((bilinearMatrix Wg Wu Wd v).mulVec s) := by
  set H := bilinearMatrix Wg Wu Wd v
  have hcross_comm : dotProduct s (H.mulVec x) = dotProduct x (H.mulVec s) := calc
    dotProduct s (H.mulVec x) = dotProduct (s ᵥ* H) x := Matrix.dotProduct_mulVec s H x
    _ = dotProduct (Hᵀ.mulVec s) x := by rw [Matrix.mulVec_transpose]
    _ = dotProduct (H.mulVec s) x := by rw [bilinearMatrix_isSymm Wg Wu Wd v]
    _ = dotProduct x (H.mulVec s) := dotProduct_comm _ _
  rw [Matrix.mulVec_add, Matrix.mulVec_smul, add_dotProduct, dotProduct_add, dotProduct_add,
    smul_dotProduct, dotProduct_smul, dotProduct_smul, smul_dotProduct, hcross_comm]
  simp only [smul_eq_mul]; ring

theorem bilinearMatrixNullCone_iff_all_alpha_zero_shift {m n p : ℕ}
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (v : Fin p → ℝ) (x s : Fin n → ℝ) :
    s ∈ bilinearMatrixNullCone Wg Wu Wd v x ↔
      ∀ α : ℝ,
        dotProduct (x + α • s) ((bilinearMatrix Wg Wu Wd v).mulVec (x + α • s)) =
          dotProduct x ((bilinearMatrix Wg Wu Wd v).mulVec x) := by
  refine ⟨fun ⟨hself, hcross⟩ α => ?_, fun hall => ?_⟩
  · have hshift := bilinearMatrix_quad_shift_exact Wg Wu Wd v x s α
    rw [hself, hcross] at hshift; linarith
  · have h1 := bilinearMatrix_quad_shift_exact Wg Wu Wd v x s 1
    have hm1 := bilinearMatrix_quad_shift_exact Wg Wu Wd v x s (-1)
    rw [hall 1, sub_self] at h1; rw [hall (-1), sub_self] at hm1
    exact ⟨by linarith, by linarith⟩

theorem lora_firewalled_bilinear_quadForm_eq {m n p r : ℕ}
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (scale : ℝ) (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin m) ℝ)
    {v : Fin p → ℝ} (hker : Bᵀ.mulVec v = 0) :
    (∀ s : Fin n → ℝ,
      dotProduct s ((bilinearMatrix Wg Wu (loraMerged Wd scale B A) v).mulVec s) =
        dotProduct s ((bilinearMatrix Wg Wu Wd v).mulVec s)) ∧
    (∀ x s : Fin n → ℝ,
      dotProduct x ((bilinearMatrix Wg Wu (loraMerged Wd scale B A) v).mulVec s) =
        dotProduct x ((bilinearMatrix Wg Wu Wd v).mulVec s)) := by
  have hH := bilinearMatrix_loraWd_firewall Wg Wu Wd scale B A hker
  exact ⟨fun _ => by rw [hH], fun _ _ => by rw [hH]⟩

theorem lora_firewalled_bilinear_null_cone_invariant {m n p r : ℕ}
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (scale : ℝ) (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin m) ℝ)
    {v : Fin p → ℝ} (hker : Bᵀ.mulVec v = 0) (x : Fin n → ℝ) :
    bilinearMatrixNullCone Wg Wu (loraMerged Wd scale B A) v x =
      bilinearMatrixNullCone Wg Wu Wd v x := by
  unfold bilinearMatrixNullCone; rw [bilinearMatrix_loraWd_firewall Wg Wu Wd scale B A hker]

theorem lora_firewalled_bilinear_signature_invariant {m n p r : ℕ}
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (scale : ℝ) (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin m) ℝ)
    {v : Fin p → ℝ} (hker : Bᵀ.mulVec v = 0) (S : Submodule ℝ (Fin n → ℝ)) :
    (((∀ u ∈ S, u ≠ 0 → 0 < dotProduct u ((bilinearMatrix Wg Wu (loraMerged Wd scale B A) v).mulVec u)) ∨
      (∀ u ∈ S, u ≠ 0 → dotProduct u ((bilinearMatrix Wg Wu (loraMerged Wd scale B A) v).mulVec u) < 0)) ↔
     ((∀ u ∈ S, u ≠ 0 → 0 < dotProduct u ((bilinearMatrix Wg Wu Wd v).mulVec u)) ∨
      (∀ u ∈ S, u ≠ 0 → dotProduct u ((bilinearMatrix Wg Wu Wd v).mulVec u) < 0))) ∧
    (((∃ u_pos ∈ S, 0 < dotProduct u_pos ((bilinearMatrix Wg Wu (loraMerged Wd scale B A) v).mulVec u_pos)) ∧
      (∃ u_neg ∈ S, dotProduct u_neg ((bilinearMatrix Wg Wu (loraMerged Wd scale B A) v).mulVec u_neg) < 0)) ↔
     ((∃ u_pos ∈ S, 0 < dotProduct u_pos ((bilinearMatrix Wg Wu Wd v).mulVec u_pos)) ∧
      (∃ u_neg ∈ S, dotProduct u_neg ((bilinearMatrix Wg Wu Wd v).mulVec u_neg) < 0))) := by
  rw [bilinearMatrix_loraWd_firewall Wg Wu Wd scale B A hker]; exact ⟨Iff.rfl, Iff.rfl⟩

theorem lora_firewalled_simultaneous_null_cone_invariant {m n p r : ℕ} {κ : Type*}
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (scale : ℝ) (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin m) ℝ)
    (S_quad : Finset κ) (v : κ → (Fin p → ℝ))
    (hker : ∀ j ∈ S_quad, Bᵀ.mulVec (v j) = 0) (x : Fin n → ℝ) :
    (⋂ j ∈ S_quad, bilinearMatrixNullCone Wg Wu (loraMerged Wd scale B A) (v j) x) =
      (⋂ j ∈ S_quad, bilinearMatrixNullCone Wg Wu Wd (v j) x) := by
  ext s; simp only [Set.mem_iInter]
  exact forall₂_congr fun j hj => by
    rw [lora_firewalled_bilinear_null_cone_invariant Wg Wu Wd scale B A (hker j hj) x]

theorem lora_firewalled_null_cone_preserves_gluMatrix_even {m n p r : ℕ} {ψ : ℝ → ℝ}
    (hψ : UnitSumGate ψ) (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (scale : ℝ) (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin m) ℝ)
    {v : Fin p → ℝ} (hker : Bᵀ.mulVec v = 0) {x s : Fin n → ℝ}
    (hs : s ∈ bilinearMatrixNullCone Wg Wu Wd v x) (α : ℝ) :
    dotProduct v
        (gluMatrix ψ Wg Wu (loraMerged Wd scale B A) (x + α • s) +
          gluMatrix ψ Wg Wu (loraMerged Wd scale B A) (-(x + α • s))) =
      dotProduct v
        (gluMatrix ψ Wg Wu (loraMerged Wd scale B A) x +
          gluMatrix ψ Wg Wu (loraMerged Wd scale B A) (-x)) := by
  rw [dotProduct_gluMatrix_even_eq_bilinearMatrix hψ, dotProduct_gluMatrix_even_eq_bilinearMatrix hψ]
  have hs_merged : s ∈ bilinearMatrixNullCone Wg Wu (loraMerged Wd scale B A) v x := by
    rwa [lora_firewalled_bilinear_null_cone_invariant Wg Wu Wd scale B A hker x]
  exact (bilinearMatrixNullCone_iff_all_alpha_zero_shift Wg Wu (loraMerged Wd scale B A) v x s).mp hs_merged α

end LoRAFirewallNullCone

end IndefiniteNullConeControl

/-! ## Section 4: Second-Order Joint Nullspace Control, Truncated Spectral Residual & Multi-Step Rollout -/

section SecondOrderBilinearNullspaceControl

section JointNullspaceControl

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Joint first+second-order safe steering subspace `P_linᗮ ∩ ⋂_{j ∈ S_quad} ker(H_j)`. -/
def jointSafeSubspace (P_lin : Submodule ℝ E) {κ : Type*} (S_quad : Finset κ)
    (H : κ → (E →ₗ[ℝ] E)) : Submodule ℝ E :=
  P_linᗮ ⊓ (⨅ j ∈ S_quad, LinearMap.ker (H j))

/-- Joint linear + bilinear quadratic safe steering subspace. -/
def jointBilinearSafeSubspace (P_lin : Submodule ℝ E) {J κ : Type*} (idx : Finset J)
    (w u d : J → E) (S_quad : Finset κ) (v : κ → E) : Submodule ℝ E :=
  jointSafeSubspace P_lin S_quad (fun j => bilinearOp idx w u d (v j))

theorem mem_jointSafeSubspace_iff (P_lin : Submodule ℝ E) {κ : Type*} (S_quad : Finset κ)
    (H : κ → (E →ₗ[ℝ] E)) (s : E) :
    s ∈ jointSafeSubspace P_lin S_quad H ↔ s ∈ P_linᗮ ∧ ∀ j ∈ S_quad, H j s = 0 := by
  unfold jointSafeSubspace; simp only [Submodule.mem_inf, Submodule.mem_iInf, LinearMap.mem_ker]

theorem jointSafeSubspace_zero_first_and_second_order (P_lin : Submodule ℝ E) {κ : Type*}
    (S_quad : Finset κ) (H : κ → (E →ₗ[ℝ] E)) (hSym : ∀ j ∈ S_quad, (H j).IsSymmetric)
    {s : E} (hs : s ∈ jointSafeSubspace P_lin S_quad H) (x : E) (α : ℝ) :
    (∀ w_p ∈ P_lin, inner ℝ w_p (x + α • s) = inner ℝ w_p x) ∧
      (∀ j ∈ S_quad, inner ℝ (x + α • s) (H j (x + α • s)) = inner ℝ x (H j x)) := by
  rcases (mem_jointSafeSubspace_iff P_lin S_quad H s).mp hs with ⟨hlin, hquad⟩
  exact ⟨fun w_p hw => zero_linear_collateral_of_mem_orth P_lin hw hlin x α,
    fun j hj => symOp_ker_zero_collateral (hSym j hj) (hquad j hj) x α⟩

theorem jointBilinearSafeSubspace_zero_glu_and_linear_collateral (P_lin : Submodule ℝ E)
    {J κ : Type*} (idx : Finset J) (w u d : J → E) (S_quad : Finset κ) (v : κ → E)
    {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    {s : E} (hs : s ∈ jointBilinearSafeSubspace P_lin idx w u d S_quad v) (x : E) (α : ℝ) :
    (∀ w_p ∈ P_lin, inner ℝ w_p (x + α • s) = inner ℝ w_p x) ∧
      (∀ j ∈ S_quad,
        inner ℝ (x + α • s) (bilinearOp idx w u d (v j) (x + α • s)) =
          inner ℝ x (bilinearOp idx w u d (v j) x)) ∧
      (∀ j ∈ S_quad,
        inner ℝ (v j) (gluMLP idx (gatedAct ψ) w u d (x + α • s) +
            gluMLP idx (gatedAct ψ) w u d (-(x + α • s))) =
          inner ℝ (v j) (gluMLP idx (gatedAct ψ) w u d x +
            gluMLP idx (gatedAct ψ) w u d (-x))) := by
  rcases (mem_jointSafeSubspace_iff P_lin S_quad (fun j => bilinearOp idx w u d (v j)) s).mp hs with
    ⟨hlin, hquad⟩
  refine ⟨fun w_p hw => zero_linear_collateral_of_mem_orth P_lin hw hlin x α,
    fun j hj => bilinear_ker_zero_collateral idx w u d (v j) (hquad j hj) x α, fun j hj => ?_⟩
  have hglu := glu_even_steered_collateral_eq_bilinear idx hψ w u d (v j) x s α
  rw [hquad j hj, inner_zero_right, inner_zero_right] at hglu; linarith

theorem jointSafeSubspace_optimal_unit_steerer (P_lin : Submodule ℝ E) {κ : Type*}
    (S_quad : Finset κ) (H : κ → (E →ₗ[ℝ] E))
    {w_target w_blocked w_safe : E} (hdecomp : w_target = w_blocked + w_safe)
    (hS : w_safe ∈ jointSafeSubspace P_lin S_quad H)
    (hB : w_blocked ∈ (jointSafeSubspace P_lin S_quad H)ᗮ) (hne : w_safe ≠ 0) :
    (∀ s ∈ jointSafeSubspace P_lin S_quad H, ‖s‖ ≤ 1 → inner ℝ w_target s ≤ ‖w_safe‖) ∧
      (unitDir w_safe ∈ jointSafeSubspace P_lin S_quad H ∧
        ‖unitDir w_safe‖ = 1 ∧ inner ℝ w_target (unitDir w_safe) = ‖w_safe‖) := by
  set S_safe := jointSafeSubspace P_lin S_quad H
  have hinner_eq : ∀ s ∈ S_safe, inner ℝ w_target s = inner ℝ w_safe s := fun s hs => by
    rw [hdecomp, inner_add_left, real_inner_comm s w_blocked,
      (Submodule.mem_orthogonal S_safe w_blocked).mp hB s hs, zero_add]
  have hstar_mem : unitDir w_safe ∈ S_safe := S_safe.smul_mem _ hS
  refine ⟨fun s hs hnorm => ?_, hstar_mem, norm_unitDir hne, ?_⟩
  · rw [hinner_eq s hs]
    exact (real_inner_le_norm w_safe s).trans
      (by simpa only [mul_one] using mul_le_mul_of_nonneg_left hnorm (norm_nonneg w_safe))
  · rw [hinner_eq _ hstar_mem]; unfold unitDir
    rw [real_inner_smul_right, real_inner_self_eq_norm_sq]
    field_simp [(norm_pos_iff.mpr hne).ne']

theorem jointSafeSubspace_unique_unit_steerer (P_lin : Submodule ℝ E) {κ : Type*}
    (S_quad : Finset κ) (H : κ → (E →ₗ[ℝ] E))
    {w_target w_blocked w_safe : E} (hdecomp : w_target = w_blocked + w_safe)
    (hS : w_safe ∈ jointSafeSubspace P_lin S_quad H)
    (hB : w_blocked ∈ (jointSafeSubspace P_lin S_quad H)ᗮ) (hne : w_safe ≠ 0)
    {s : E} (hs : s ∈ jointSafeSubspace P_lin S_quad H) (hnorm : ‖s‖ ≤ 1) :
    inner ℝ w_target s = ‖w_safe‖ ↔ s = unitDir w_safe := by
  set S_safe := jointSafeSubspace P_lin S_quad H
  have hopt := (jointSafeSubspace_optimal_unit_steerer P_lin S_quad H hdecomp hS hB hne).2
  refine ⟨fun heq => ?_, fun h => h ▸ hopt.2.2⟩
  have hinner_safe : inner ℝ w_safe s = ‖w_safe‖ := by
    rwa [hdecomp, inner_add_left, real_inner_comm s w_blocked,
      (Submodule.mem_orthogonal S_safe w_blocked).mp hB s hs, zero_add] at heq
  have hinner_star : inner ℝ (unitDir w_safe) s = 1 := by
    unfold unitDir; rw [real_inner_smul_left, hinner_safe, inv_mul_cancel₀ (norm_pos_iff.mpr hne).ne']
  have hdiff_sq : ‖s - unitDir w_safe‖ ^ 2 ≤ 0 := by
    rw [← real_inner_self_eq_norm_sq, inner_sub_left, inner_sub_right, inner_sub_right,
      real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq, norm_unitDir hne,
      real_inner_comm (unitDir w_safe) s, hinner_star]
    nlinarith [norm_nonneg s]
  exact sub_eq_zero.mp (norm_eq_zero.mp (by
    nlinarith [norm_nonneg (s - unitDir w_safe), sq_nonneg ‖s - unitDir w_safe‖]))

theorem jointSafeSubspace_finiteDim_optimal_exists [FiniteDimensional ℝ E]
    (P_lin : Submodule ℝ E) {κ : Type*} (S_quad : Finset κ) (H : κ → (E →ₗ[ℝ] E))
    (w_target : E)
    (hne : (jointSafeSubspace P_lin S_quad H).starProjection w_target ≠ 0) :
    let S_safe := jointSafeSubspace P_lin S_quad H
    let w_safe := S_safe.starProjection w_target
    w_safe ∈ S_safe ∧
      (∀ s ∈ S_safe, ‖s‖ ≤ 1 → inner ℝ w_target s ≤ ‖w_safe‖) ∧
      unitDir w_safe ∈ S_safe ∧
      ‖unitDir w_safe‖ = 1 ∧
      inner ℝ w_target (unitDir w_safe) = ‖w_safe‖ := by
  intro S_safe w_safe
  have hS := Submodule.starProjection_apply_mem S_safe w_target
  have hopt := jointSafeSubspace_optimal_unit_steerer P_lin S_quad H
    (by abel : w_target = (w_target - w_safe) + w_safe) hS
    (Submodule.sub_starProjection_mem_orthogonal w_target) hne
  exact ⟨hS, hopt.1, hopt.2.1, hopt.2.2.1, hopt.2.2.2⟩

theorem lora_firewalled_bilinear_nullspace_invariant {m n p r : ℕ}
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (scale : ℝ) (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin m) ℝ)
    {v : Fin p → ℝ} (hker : Bᵀ.mulVec v = 0) (s : Fin n → ℝ) :
    (bilinearMatrix Wg Wu (loraMerged Wd scale B A) v).mulVec s = 0 ↔
      (bilinearMatrix Wg Wu Wd v).mulVec s = 0 := by
  rw [bilinearMatrix_loraWd_firewall Wg Wu Wd scale B A hker]

end JointNullspaceControl

section TruncatedSpectralResidual

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Top-`r` orthogonal spectral projection onto the first `r` eigenmodes. -/
def topProj {N : ℕ} (e : Fin N → E) (r : ℕ) (x : E) : E :=
  ∑ k : Fin N, if k.1 < r then inner ℝ (e k) x • e k else 0

/-- Tail orthogonal spectral projection `P_{>r}(x) = x - topProj e r x`. -/
def tailProj {N : ℕ} (e : Fin N → E) (r : ℕ) (x : E) : E :=
  x - topProj e r x

/-- Finite-rank symmetric spectral operator `H(x) = ∑_k μ_k ⟨e_k, x⟩ e_k`. -/
def spectralOp {N : ℕ} (e : Fin N → E) (μ : Fin N → ℝ) : E →ₗ[ℝ] E :=
  ∑ k : Fin N, (μ k) • ((innerSL ℝ (e k)).toLinearMap.smulRight (e k))

theorem spectralOp_apply {N : ℕ} (e : Fin N → E) (μ : Fin N → ℝ) (x : E) :
    spectralOp e μ x = ∑ k : Fin N, (μ k * inner ℝ (e k) x) • e k := by
  simp only [spectralOp, LinearMap.sum_apply, LinearMap.smul_apply, LinearMap.smulRight_apply,
    ContinuousLinearMap.coe_coe, innerSL_apply_apply, smul_smul]

theorem spectralOp_isSymmetric {N : ℕ} (e : Fin N → E) (μ : Fin N → ℝ) :
    (spectralOp e μ).IsSymmetric := fun x y => by
  rw [spectralOp_apply, spectralOp_apply, sum_inner, inner_sum]
  exact Finset.sum_congr rfl fun k _ => by
    rw [real_inner_smul_left, real_inner_smul_right, real_inner_comm (e k) x]; ring

theorem inner_e_topProj {N : ℕ} {e : Fin N → E} (he : Orthonormal ℝ e) (r : ℕ) (x : E) (k : Fin N) :
    inner ℝ (e k) (topProj e r x) = if k.1 < r then inner ℝ (e k) x else 0 := by
  unfold topProj; rw [inner_sum, Finset.sum_eq_single k]
  · split_ifs
    · rw [real_inner_smul_right, real_inner_self_eq_norm_sq, he.1 k]; ring
    · exact inner_zero_right _
  · intro j _ hjk; split_ifs
    · rw [real_inner_smul_right, he.2 hjk.symm, mul_zero]
    · exact inner_zero_right _
  · intro h; exact absurd (Finset.mem_univ k) h

theorem inner_e_tailProj {N : ℕ} {e : Fin N → E} (he : Orthonormal ℝ e) (r : ℕ) (x : E) (k : Fin N) :
    inner ℝ (e k) (tailProj e r x) = if r ≤ k.1 then inner ℝ (e k) x else 0 := by
  unfold tailProj; rw [inner_sub_right, inner_e_topProj he r x k]
  by_cases hlt : k.1 < r
  · simp [hlt, not_le.mpr hlt]
  · simp [hlt, not_lt.mp hlt]

theorem inner_topProj_tailProj_zero {N : ℕ} {e : Fin N → E} (he : Orthonormal ℝ e) (r : ℕ)
    (x y : E) : inner ℝ (topProj e r x) (tailProj e r y) = 0 := by
  unfold topProj; rw [sum_inner]
  refine Finset.sum_eq_zero fun k _ => ?_
  split_ifs with hlt
  · rw [real_inner_smul_left, inner_e_tailProj he r y k]; simp [not_le.mpr hlt]
  · exact inner_zero_left _

theorem pythagorean_topProj_tailProj {N : ℕ} {e : Fin N → E} (he : Orthonormal ℝ e) (r : ℕ) (x : E) :
    ‖x‖ ^ 2 = ‖topProj e r x‖ ^ 2 + ‖tailProj e r x‖ ^ 2 := by
  conv_lhs => rw [show x = topProj e r x + tailProj e r x by unfold tailProj; abel]
  have horth := inner_topProj_tailProj_zero he r x x
  have horth' : inner ℝ (tailProj e r x) (topProj e r x) = 0 := by rw [real_inner_comm]; exact horth
  rw [← real_inner_self_eq_norm_sq, inner_add_left, inner_add_right, inner_add_right,
    horth, horth', add_zero, zero_add, real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq]

theorem tailProj_norm_le {N : ℕ} {e : Fin N → E} (he : Orthonormal ℝ e) (r : ℕ) (x : E) :
    ‖tailProj e r x‖ ≤ ‖x‖ := by
  have hsq : ‖tailProj e r x‖ ^ 2 ≤ ‖x‖ ^ 2 := by
    linarith [pythagorean_topProj_tailProj he r x, sq_nonneg ‖topProj e r x‖]
  nlinarith [norm_nonneg x, norm_nonneg (tailProj e r x), sq_nonneg (‖x‖ - ‖tailProj e r x‖)]

theorem tailProj_idempotent {N : ℕ} {e : Fin N → E} (he : Orthonormal ℝ e) (r : ℕ) (x : E) :
    tailProj e r (tailProj e r x) = tailProj e r x := by
  have htop0 : topProj e r (tailProj e r x) = 0 := by
    unfold topProj; refine Finset.sum_eq_zero fun k _ => ?_
    split_ifs with hlt
    · rw [inner_e_tailProj he r x k]; simp [not_le.mpr hlt]
    · rfl
  change tailProj e r x - topProj e r (tailProj e r x) = tailProj e r x
  rw [htop0, sub_zero]

private theorem norm_sq_topProj {N : ℕ} {e : Fin N → E} (he : Orthonormal ℝ e) (r : ℕ) (x : E) :
    ‖topProj e r x‖ ^ 2 = ∑ k : Fin N, if k.1 < r then (inner ℝ (e k) x) ^ 2 else 0 := by
  rw [← real_inner_self_eq_norm_sq]
  change inner ℝ (∑ k : Fin N, if k.1 < r then inner ℝ (e k) x • e k else 0) (topProj e r x) = _
  rw [sum_inner]; refine Finset.sum_congr rfl fun k _ => ?_
  split_ifs with hlt
  · rw [real_inner_smul_left, inner_e_topProj he r x k]; simp [hlt, sq]
  · exact inner_zero_left _

theorem tailProj_norm_sq_antitone {N : ℕ} {e : Fin N → E} (he : Orthonormal ℝ e)
    {r₁ r₂ : ℕ} (h12 : r₁ ≤ r₂) (x : E) :
    ‖tailProj e r₂ x‖ ^ 2 ≤ ‖tailProj e r₁ x‖ ^ 2 := by
  have htop_le : ‖topProj e r₁ x‖ ^ 2 ≤ ‖topProj e r₂ x‖ ^ 2 := by
    rw [norm_sq_topProj he r₁ x, norm_sq_topProj he r₂ x]
    refine Finset.sum_le_sum fun k _ => ?_
    split_ifs with h1 h2
    · exact le_rfl
    · exact absurd (lt_of_lt_of_le h1 h12) h2
    · exact sq_nonneg _
    · exact le_rfl
  linarith [pythagorean_topProj_tailProj he r₁ x, pythagorean_topProj_tailProj he r₂ x]

theorem tailProj_bessel_le_norm_sq {N : ℕ} {e : Fin N → E} (he : Orthonormal ℝ e) (r : ℕ) (x : E) :
    (∑ k : Fin N, if r ≤ k.1 then (inner ℝ (e k) x) ^ 2 else 0) ≤ ‖tailProj e r x‖ ^ 2 := by
  let v : E := ∑ k : Fin N, if r ≤ k.1 then inner ℝ (e k) x • e k else 0
  have hv_inner : inner ℝ (tailProj e r x) v = ∑ k : Fin N, if r ≤ k.1 then (inner ℝ (e k) x) ^ 2 else 0 := by
    dsimp only [v]; rw [inner_sum]; refine Finset.sum_congr rfl fun k _ => ?_
    split_ifs with hge
    · rw [real_inner_smul_right, real_inner_comm (e k) (tailProj e r x), inner_e_tailProj he r x k]
      simp [hge, sq]
    · exact inner_zero_right _
  have hv_sq : ‖v‖ ^ 2 = ∑ k : Fin N, if r ≤ k.1 then (inner ℝ (e k) x) ^ 2 else 0 := by
    rw [← real_inner_self_eq_norm_sq]; dsimp only [v]; rw [sum_inner]
    refine Finset.sum_congr rfl fun k _ => ?_
    split_ifs with hge
    · rw [real_inner_smul_left, inner_sum, Finset.sum_eq_single k]
      · simp only [hge, ↓reduceIte]; rw [real_inner_smul_right, real_inner_self_eq_norm_sq, he.1 k]; ring
      · intro j _ hjk; split_ifs
        · rw [real_inner_smul_right, he.2 hjk.symm, mul_zero]
        · exact inner_zero_right _
      · intro h; exact absurd (Finset.mem_univ k) h
    · exact inner_zero_left _
  have hnn : 0 ≤ ‖tailProj e r x - v‖ ^ 2 := sq_nonneg _
  rw [← real_inner_self_eq_norm_sq, inner_sub_left, inner_sub_right, inner_sub_right,
    real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq, real_inner_comm (tailProj e r x) v,
    hv_inner, hv_sq] at hnn
  linarith

theorem spectralOp_tailProj_eq {N : ℕ} {e : Fin N → E} (he : Orthonormal ℝ e) (μ : Fin N → ℝ)
    (r : ℕ) (s : E) :
    spectralOp e μ (tailProj e r s) =
      ∑ k : Fin N, if r ≤ k.1 then (μ k * inner ℝ (e k) s) • e k else 0 := by
  rw [spectralOp_apply]
  exact Finset.sum_congr rfl fun k _ => by rw [inner_e_tailProj he r s k]; split_ifs <;> simp

theorem spectralOp_tailProj_inner_eq {N : ℕ} {e : Fin N → E} (he : Orthonormal ℝ e)
    (μ : Fin N → ℝ) (r : ℕ) (x s : E) :
    inner ℝ x (spectralOp e μ (tailProj e r s)) =
      ∑ k : Fin N, if r ≤ k.1 then μ k * inner ℝ (e k) x * inner ℝ (e k) s else 0 := by
  rw [spectralOp_tailProj_eq he μ r s, inner_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  split_ifs
  · rw [real_inner_smul_right, real_inner_comm x (e k)]; ring
  · exact inner_zero_right _

theorem spectralOp_tailProj_quad_eq {N : ℕ} {e : Fin N → E} (he : Orthonormal ℝ e)
    (μ : Fin N → ℝ) (r : ℕ) (s : E) :
    inner ℝ (tailProj e r s) (spectralOp e μ (tailProj e r s)) =
      ∑ k : Fin N, if r ≤ k.1 then μ k * (inner ℝ (e k) s) ^ 2 else 0 := by
  rw [spectralOp_tailProj_inner_eq he μ r (tailProj e r s) s]
  refine Finset.sum_congr rfl fun k _ => ?_
  split_ifs with hge
  · rw [inner_e_tailProj he r s k]; simp [hge, sq]; ring
  · rfl

theorem spectralOp_tail_inner_bound {N : ℕ} {e : Fin N → E} (he : Orthonormal ℝ e)
    (μ : Fin N → ℝ) (r : ℕ) {σ : ℝ} (hσ : 0 ≤ σ)
    (htail : ∀ k : Fin N, r ≤ k.1 → |μ k| ≤ σ) (x s : E) :
    |inner ℝ x (spectralOp e μ (tailProj e r s))| ≤
      σ * ‖tailProj e r x‖ * ‖tailProj e r s‖ := by
  let ax : Fin N → ℝ := fun k => if r ≤ k.1 then |inner ℝ (e k) x| else 0
  let bs : Fin N → ℝ := fun k => if r ≤ k.1 then |inner ℝ (e k) s| else 0
  have h1 : |inner ℝ x (spectralOp e μ (tailProj e r s))| ≤ σ * ∑ k : Fin N, ax k * bs k := by
    rw [spectralOp_tailProj_inner_eq he μ r x s, Finset.mul_sum]
    refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun k _ => ?_)
    dsimp only [ax, bs]
    split_ifs with hge
    · rw [abs_mul, abs_mul, ← mul_assoc]
      exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right (htail k hge) (abs_nonneg _)) (abs_nonneg _)
    · simp
  have hsq_le : ∀ z : E, (∑ k : Fin N, (if r ≤ k.1 then |inner ℝ (e k) z| else 0) ^ 2) ≤ ‖tailProj e r z‖ ^ 2 := fun z => by
    rw [show (∑ k : Fin N, (if r ≤ k.1 then |inner ℝ (e k) z| else 0) ^ 2) =
      ∑ k : Fin N, if r ≤ k.1 then (inner ℝ (e k) z) ^ 2 else 0 from
        Finset.sum_congr rfl fun k _ => by split_ifs <;> simp [sq_abs]]
    exact tailProj_bessel_le_norm_sq he r z
  have hcs_sq : (∑ k : Fin N, ax k * bs k) ^ 2 ≤ (‖tailProj e r x‖ * ‖tailProj e r s‖) ^ 2 := by
    rw [mul_pow]
    exact (Finset.sum_mul_sq_le_sq_mul_sq Finset.univ ax bs).trans
      (mul_le_mul (hsq_le x) (hsq_le s) (Finset.sum_nonneg fun _ _ => sq_nonneg _) (sq_nonneg _))
  have hsum_nn : 0 ≤ ∑ k : Fin N, ax k * bs k :=
    Finset.sum_nonneg fun k _ => by dsimp only [ax, bs]; split_ifs <;> positivity
  have hcs_le : ∑ k : Fin N, ax k * bs k ≤ ‖tailProj e r x‖ * ‖tailProj e r s‖ := by
    nlinarith [mul_nonneg (norm_nonneg (tailProj e r x)) (norm_nonneg (tailProj e r s)),
      sq_nonneg (‖tailProj e r x‖ * ‖tailProj e r s‖ - ∑ k : Fin N, ax k * bs k)]
  linarith [mul_le_mul_of_nonneg_left hcs_le hσ]

theorem spectralOp_tail_quad_bound {N : ℕ} {e : Fin N → E} (he : Orthonormal ℝ e)
    (μ : Fin N → ℝ) (r : ℕ) {σ : ℝ} (hσ : 0 ≤ σ)
    (htail : ∀ k : Fin N, r ≤ k.1 → |μ k| ≤ σ) (s : E) :
    |inner ℝ (tailProj e r s) (spectralOp e μ (tailProj e r s))| ≤
      σ * ‖tailProj e r s‖ ^ 2 := by
  rw [spectralOp_tailProj_quad_eq he μ r s]
  calc |∑ k : Fin N, if r ≤ k.1 then μ k * (inner ℝ (e k) s) ^ 2 else 0|
      ≤ ∑ k : Fin N, |if r ≤ k.1 then μ k * (inner ℝ (e k) s) ^ 2 else 0| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ k : Fin N, if r ≤ k.1 then σ * (inner ℝ (e k) s) ^ 2 else 0 := Finset.sum_le_sum fun k _ => by
        split_ifs with hge
        · rw [abs_mul, abs_of_nonneg (sq_nonneg (inner ℝ (e k) s))]
          exact mul_le_mul_of_nonneg_right (htail k hge) (sq_nonneg _)
        · simp
    _ = σ * ∑ k : Fin N, if r ≤ k.1 then (inner ℝ (e k) s) ^ 2 else 0 := by
        rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun _ _ => by split_ifs <;> ring
    _ ≤ σ * ‖tailProj e r s‖ ^ 2 := mul_le_mul_of_nonneg_left (tailProj_bessel_le_norm_sq he r s) hσ

private theorem combine_quadratic_residual {c₁ c₂ b₁ b₂ α : ℝ}
    (h1 : |c₁| ≤ b₁) (h2 : |c₂| ≤ b₂) :
    |2 * α * c₁ + α ^ 2 * c₂| ≤ 2 * |α| * b₁ + α ^ 2 * b₂ := by
  have ht1 : |2 * α * c₁| ≤ 2 * |α| * b₁ := by
    rw [abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
    linarith [mul_le_mul_of_nonneg_left h1 (mul_nonneg (by norm_num : (0 : ℝ) ≤ 2) (abs_nonneg α))]
  have ht2 : |α ^ 2 * c₂| ≤ α ^ 2 * b₂ := by
    rw [abs_mul, abs_of_nonneg (sq_nonneg α)]; exact mul_le_mul_of_nonneg_left h2 (sq_nonneg α)
  exact (abs_add_le _ _).trans (add_le_add ht1 ht2)

/-- **Truncated Top-`r` Spectral-Projection Residual Law:**
projecting out top-`r` eigenmodes bounds steered quadratic collateral by
`2 |α| σ ‖P_{>r} x‖ ‖P_{>r} s‖ + α² σ ‖P_{>r} s‖²`. -/
theorem truncated_bilinear_collateral_residual_bound {N : ℕ} {e : Fin N → E} (he : Orthonormal ℝ e)
    (μ : Fin N → ℝ) (r : ℕ) {σ : ℝ} (hσ : 0 ≤ σ)
    (htail : ∀ k : Fin N, r ≤ k.1 → |μ k| ≤ σ) (x s : E) (α : ℝ) :
    |inner ℝ (x + α • tailProj e r s) (spectralOp e μ (x + α • tailProj e r s)) -
        inner ℝ x (spectralOp e μ x)| ≤
      2 * |α| * σ * ‖tailProj e r x‖ * ‖tailProj e r s‖ +
        α ^ 2 * σ * ‖tailProj e r s‖ ^ 2 := by
  rw [symOp_quadratic_shift_exact (spectralOp_isSymmetric e μ) x (tailProj e r s) α]
  have h := combine_quadratic_residual (α := α)
    (spectralOp_tail_inner_bound he μ r hσ htail x s) (spectralOp_tail_quad_bound he μ r hσ htail s)
  linarith

theorem truncated_bilinear_monotone_ceiling_reduction {N : ℕ} {e : Fin N → E} (he : Orthonormal ℝ e)
    {r₁ r₂ : ℕ} (h12 : r₁ ≤ r₂) {σ₁ σ₂ : ℝ} (hσ₂ : 0 ≤ σ₂) (hσ : σ₂ ≤ σ₁) (x s : E) (α : ℝ) :
    2 * |α| * σ₂ * ‖tailProj e r₂ x‖ * ‖tailProj e r₂ s‖ +
        α ^ 2 * σ₂ * ‖tailProj e r₂ s‖ ^ 2 ≤
      2 * |α| * σ₁ * ‖tailProj e r₁ x‖ * ‖tailProj e r₁ s‖ +
        α ^ 2 * σ₁ * ‖tailProj e r₁ s‖ ^ 2 := by
  have hx_le : ‖tailProj e r₂ x‖ ≤ ‖tailProj e r₁ x‖ := by
    nlinarith [tailProj_norm_sq_antitone he h12 x, norm_nonneg (tailProj e r₁ x),
      norm_nonneg (tailProj e r₂ x), sq_nonneg (‖tailProj e r₁ x‖ - ‖tailProj e r₂ x‖)]
  have hs_sq := tailProj_norm_sq_antitone he h12 s
  have hs_le : ‖tailProj e r₂ s‖ ≤ ‖tailProj e r₁ s‖ := by
    nlinarith [norm_nonneg (tailProj e r₁ s), norm_nonneg (tailProj e r₂ s),
      sq_nonneg (‖tailProj e r₁ s‖ - ‖tailProj e r₂ s‖)]
  have h1 := mul_le_mul_of_nonneg_left
    (mul_le_mul hσ (mul_le_mul hx_le hs_le (norm_nonneg _) (norm_nonneg _))
      (mul_nonneg (norm_nonneg _) (norm_nonneg _)) (le_trans hσ₂ hσ)) (show 0 ≤ 2 * |α| by positivity)
  have h2 := mul_le_mul_of_nonneg_left (mul_le_mul hσ hs_sq (sq_nonneg _) (le_trans hσ₂ hσ)) (sq_nonneg α)
  linarith

theorem truncated_bilinear_full_rank_zero {N : ℕ} {e : Fin N → E} (he : Orthonormal ℝ e)
    (μ : Fin N → ℝ) (x s : E) (α : ℝ) :
    inner ℝ (x + α • tailProj e N s) (spectralOp e μ (x + α • tailProj e N s)) =
      inner ℝ x (spectralOp e μ x) := by
  have hker : spectralOp e μ (tailProj e N s) = 0 := by
    rw [spectralOp_tailProj_eq he μ N s]
    exact Finset.sum_eq_zero fun k _ => by simp [not_le.mpr k.2]
  exact symOp_ker_zero_collateral (spectralOp_isSymmetric e μ) hker x α

theorem abstract_tail_projection_collateral_bound {H P : E →ₗ[ℝ] E}
    (hH : H.IsSymmetric) (hP_sym : P.IsSymmetric)
    (hP_comm : ∀ v : E, H (P v) = P (H (P v)))
    {σ : ℝ} (hbound : ∀ v : E, ‖H (P v)‖ ≤ σ * ‖P v‖) (x s : E) (α : ℝ) :
    |inner ℝ (x + α • P s) (H (x + α • P s)) - inner ℝ x (H x)| ≤
      2 * |α| * σ * ‖P x‖ * ‖P s‖ + α ^ 2 * σ * ‖P s‖ ^ 2 := by
  rw [symOp_quadratic_shift_exact hH x (P s) α]
  have h1 : |inner ℝ x (H (P s))| ≤ σ * ‖P x‖ * ‖P s‖ := by
    rw [hP_comm s, ← hP_sym x (H (P s))]
    calc |inner ℝ (P x) (H (P s))| ≤ ‖P x‖ * ‖H (P s)‖ := abs_real_inner_le_norm _ _
      _ ≤ ‖P x‖ * (σ * ‖P s‖) := mul_le_mul_of_nonneg_left (hbound s) (norm_nonneg _)
      _ = σ * ‖P x‖ * ‖P s‖ := by ring
  have h2 : |inner ℝ (P s) (H (P s))| ≤ σ * ‖P s‖ ^ 2 := calc
    |inner ℝ (P s) (H (P s))| ≤ ‖P s‖ * ‖H (P s)‖ := abs_real_inner_le_norm _ _
    _ ≤ ‖P s‖ * (σ * ‖P s‖) := mul_le_mul_of_nonneg_left (hbound s) (norm_nonneg _)
    _ = σ * ‖P s‖ ^ 2 := by ring
  linarith [combine_quadratic_residual (α := α) h1 h2]

end TruncatedSpectralResidual

section MultiStepRollout

variable {E : Type*} [NormedAddCommGroup E]

/-- Transient (step-1-only) steered rollout. -/
def transientRollout (step : E → E) (x₀ u : E) (t : ℕ) : E :=
  step^[t] (x₀ + u)

/-- Persistent steered rollout `z ↦ step z + u`. -/
def persistentRollout (step : E → E) (u x₀ : E) (t : ℕ) : E :=
  (fun z => step z + u)^[t] x₀

private theorem tendsto_of_geom_decay {f : ℕ → E} {xStar : E} {ρ C : ℝ}
    (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1) (hdec : ∀ t : ℕ, ‖f t - xStar‖ ≤ ρ ^ t * C) :
    Tendsto f atTop (nhds xStar) := by
  have hbound : Tendsto (fun t : ℕ => ρ ^ t * C) atTop (nhds 0) := by
    simpa only [zero_mul] using (tendsto_pow_atTop_nhds_zero_of_lt_one hρ0 hρ1).mul_const C
  exact tendsto_iff_norm_sub_tendsto_zero.mpr (squeeze_zero (fun _ => norm_nonneg _) hdec hbound)

theorem transient_rollout_mem_basin_and_exp_decay (step : E → E) (xStar : E)
    (hfix : step xStar = xStar) {R ρ : ℝ} (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1)
    (hcontr : ∀ x ∈ Metric.closedBall xStar R, ∀ y ∈ Metric.closedBall xStar R,
      ‖step x - step y‖ ≤ ρ * ‖x - y‖)
    {x₀ u : E} (hinit : x₀ + u ∈ Metric.closedBall xStar R) :
    ∀ t : ℕ,
      transientRollout step x₀ u t ∈ Metric.closedBall xStar R ∧
        ‖transientRollout step x₀ u t - xStar‖ ≤ ρ ^ t * ‖x₀ + u - xStar‖ := by
  have hinit_le : ‖x₀ + u - xStar‖ ≤ R := by simpa [Metric.mem_closedBall, dist_eq_norm] using hinit
  have hxStar_mem : xStar ∈ Metric.closedBall xStar R :=
    Metric.mem_closedBall_self (le_trans (norm_nonneg _) hinit_le)
  intro t
  induction t with
  | zero => simp [transientRollout, hinit]
  | succ k ih =>
    unfold transientRollout at ih ⊢; rw [Function.iterate_succ_apply']
    have hstep : ‖step (step^[k] (x₀ + u)) - xStar‖ ≤ ρ * ‖step^[k] (x₀ + u) - xStar‖ := by
      simpa only [hfix] using hcontr (step^[k] (x₀ + u)) ih.1 xStar hxStar_mem
    have hdecay : ‖step (step^[k] (x₀ + u)) - xStar‖ ≤ ρ ^ (k + 1) * ‖x₀ + u - xStar‖ := calc
      ‖step (step^[k] (x₀ + u)) - xStar‖ ≤ ρ * ‖step^[k] (x₀ + u) - xStar‖ := hstep
      _ ≤ ρ * (ρ ^ k * ‖x₀ + u - xStar‖) := mul_le_mul_of_nonneg_left ih.2 hρ0
      _ = ρ ^ (k + 1) * ‖x₀ + u - xStar‖ := by rw [pow_succ']; ring
    refine ⟨?_, hdecay⟩
    rw [Metric.mem_closedBall, dist_eq_norm]
    exact hdecay.trans ((mul_le_mul (pow_le_one₀ hρ0 hρ1.le) hinit_le (norm_nonneg _) zero_le_one).trans (one_mul R).le)

theorem transient_rollout_exponential_snapback (step : E → E) (xStar : E)
    (hfix : step xStar = xStar) {R ρ : ℝ} (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1)
    (hcontr : ∀ x ∈ Metric.closedBall xStar R, ∀ y ∈ Metric.closedBall xStar R,
      ‖step x - step y‖ ≤ ρ * ‖x - y‖)
    {x₀ u : E} (hinit : x₀ + u ∈ Metric.closedBall xStar R) :
    (∀ t : ℕ, ‖transientRollout step x₀ u t - xStar‖ ≤ ρ ^ t * ‖x₀ + u - xStar‖) ∧
      Tendsto (fun t : ℕ => transientRollout step x₀ u t) atTop (nhds xStar) :=
  have hdec := fun t => (transient_rollout_mem_basin_and_exp_decay step xStar hfix hρ0 hρ1 hcontr hinit t).2
  ⟨hdec, tendsto_of_geom_decay hρ0 hρ1 hdec⟩

theorem transient_snapback_margin_recovery (step : E → E) (xStar : E)
    (hfix : step xStar = xStar) {R ρ : ℝ} (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1)
    (hcontr : ∀ x ∈ Metric.closedBall xStar R, ∀ y ∈ Metric.closedBall xStar R,
      ‖step x - step y‖ ≤ ρ * ‖x - y‖)
    {x₀ u : E} (hinit : x₀ + u ∈ Metric.closedBall xStar R)
    {M : E → ℝ} {L : ℝ} (hL : 0 < L)
    (hLip : ∀ a b : E, |M a - M b| ≤ L * ‖a - b‖)
    {t : ℕ} (ht : ρ ^ t * ‖x₀ + u - xStar‖ < M xStar / L) :
    0 < M (transientRollout step x₀ u t) := by
  have hdev := (hLip _ _).trans (mul_le_mul_of_nonneg_left
    (transient_rollout_mem_basin_and_exp_decay step xStar hfix hρ0 hρ1 hcontr hinit t).2 hL.le)
  linarith [(abs_le.mp hdev).1, (lt_div_iff₀ hL).mp ht]

theorem persistent_rollout_unique_attractor_and_convergence [CompleteSpace E]
    (step : E → E) {ρ : ℝ} (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1)
    (hcontr : ∀ x y : E, ‖step x - step y‖ ≤ ρ * ‖x - y‖) (u : E) :
    ∃ xStar_u : E,
      step xStar_u + u = xStar_u ∧
      (∀ z : E, step z + u = z → z = xStar_u) ∧
      ∀ x₀ : E,
        (∀ t : ℕ, ‖persistentRollout step u x₀ t - xStar_u‖ ≤ ρ ^ t * ‖x₀ - xStar_u‖) ∧
          Tendsto (fun t : ℕ => persistentRollout step u x₀ t) atTop (nhds xStar_u) := by
  let g : E → E := fun z => step z + u
  have hg_contr : ∀ a b : E, ‖g a - g b‖ ≤ ρ * ‖a - b‖ := fun a b => by
    rw [show g a - g b = step a - step b by dsimp only [g]; abel]; exact hcontr a b
  have hContr_g : ContractingWith ⟨ρ, hρ0⟩ g :=
    ⟨hρ1, LipschitzWith.of_dist_le_mul fun a b => by
      rw [dist_eq_norm, dist_eq_norm]; exact hg_contr a b⟩
  obtain ⟨xStar_u, hfix, _, _⟩ := hContr_g.exists_fixedPoint 0 (edist_ne_top 0 (g 0))
  have huniq : ∀ z : E, g z = z → z = xStar_u := fun z hz => by
    have hle : ‖z - xStar_u‖ ≤ ρ * ‖z - xStar_u‖ := by
      have h := hg_contr z xStar_u; rw [hz, hfix] at h; exact h
    exact sub_eq_zero.mp (norm_eq_zero.mp (by nlinarith [norm_nonneg (z - xStar_u)]))
  refine ⟨xStar_u, hfix, huniq, fun x₀ => ?_⟩
  have hdec : ∀ t : ℕ, ‖persistentRollout step u x₀ t - xStar_u‖ ≤ ρ ^ t * ‖x₀ - xStar_u‖ := fun t => by
    induction t with
    | zero => simp [persistentRollout]
    | succ k ih =>
      unfold persistentRollout at ih ⊢; rw [Function.iterate_succ_apply']
      have hstep : ‖g (g^[k] x₀) - xStar_u‖ ≤ ρ * ‖g^[k] x₀ - xStar_u‖ := by
        have h := hg_contr (g^[k] x₀) xStar_u; rw [hfix] at h; exact h
      calc ‖g (g^[k] x₀) - xStar_u‖ ≤ ρ * ‖g^[k] x₀ - xStar_u‖ := hstep
        _ ≤ ρ * (ρ ^ k * ‖x₀ - xStar_u‖) := mul_le_mul_of_nonneg_left ih hρ0
        _ = ρ ^ (k + 1) * ‖x₀ - xStar_u‖ := by rw [pow_succ']; ring
  exact ⟨hdec, tendsto_of_geom_decay hρ0 hρ1 hdec⟩

theorem persistent_linear_contraction_exact_formula [NormedSpace ℝ E]
    {ρ : ℝ} (hρ1 : ρ < 1) (c u x₀ : E) (t : ℕ) :
    persistentRollout (fun z => ρ • z + c) u x₀ t =
      ρ ^ t • (x₀ - (1 - ρ)⁻¹ • c) + (1 - ρ)⁻¹ • c + ((1 - ρ ^ t) / (1 - ρ)) • u := by
  have h1ρ : 1 - ρ ≠ 0 := (sub_pos.mpr hρ1).ne'
  induction t with
  | zero => simp [persistentRollout]
  | succ k ih =>
    unfold persistentRollout at ih ⊢; rw [Function.iterate_succ_apply', ih]; dsimp only
    have hc_coeff : ρ * (1 - ρ)⁻¹ + 1 = (1 - ρ)⁻¹ := by field_simp [h1ρ]; ring
    have hu_coeff : ρ * ((1 - ρ ^ k) / (1 - ρ)) + 1 = (1 - ρ ^ (k + 1)) / (1 - ρ) := by
      rw [pow_succ']; field_simp [h1ρ]; ring
    rw [smul_add, smul_add, smul_smul, smul_smul, smul_smul, ← pow_succ']
    calc ρ ^ (k + 1) • (x₀ - (1 - ρ)⁻¹ • c) + (ρ * (1 - ρ)⁻¹) • c +
          (ρ * ((1 - ρ ^ k) / (1 - ρ))) • u + c + u
        = ρ ^ (k + 1) • (x₀ - (1 - ρ)⁻¹ • c) + (ρ * (1 - ρ)⁻¹ + 1) • c +
          (ρ * ((1 - ρ ^ k) / (1 - ρ)) + 1) • u := by rw [add_smul, add_smul, one_smul, one_smul]; abel
      _ = ρ ^ (k + 1) • (x₀ - (1 - ρ)⁻¹ • c) + (1 - ρ)⁻¹ • c + ((1 - ρ ^ (k + 1)) / (1 - ρ)) • u := by
          rw [hc_coeff, hu_coeff]

theorem persistent_linear_contraction_tendsto_shifted [NormedSpace ℝ E]
    {ρ : ℝ} (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1) (c u x₀ : E) :
    Tendsto (fun t : ℕ => persistentRollout (fun z => ρ • z + c) u x₀ t) atTop
      (nhds ((1 - ρ)⁻¹ • c + (1 - ρ)⁻¹ • u)) := by
  have hpow := tendsto_pow_atTop_nhds_zero_of_lt_one hρ0 hρ1
  have hterm1 : Tendsto (fun t : ℕ => ρ ^ t • (x₀ - (1 - ρ)⁻¹ • c)) atTop (nhds 0) := by
    simpa only [zero_smul] using hpow.smul_const (x₀ - (1 - ρ)⁻¹ • c)
  have hcoeff : Tendsto (fun t : ℕ => (1 - ρ ^ t) / (1 - ρ)) atTop (nhds (1 - ρ)⁻¹) := by
    simpa only [sub_zero, one_div] using ((tendsto_const_nhds (x := (1 : ℝ))).sub hpow).div_const (1 - ρ)
  have hsum := (hterm1.add (tendsto_const_nhds (x := (1 - ρ)⁻¹ • c))).add (hcoeff.smul_const u)
  simp only [zero_add] at hsum
  exact hsum.congr fun t => (persistent_linear_contraction_exact_formula hρ1 c u x₀ t).symm

theorem persistent_linear_contraction_lockin_threshold [InnerProductSpace ℝ E]
    {ρ : ℝ} (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1) (c w_target s x₀ : E) (b α : ℝ)
    (hgain : 0 < inner ℝ w_target s)
    (hamp : (1 - ρ) * (-inner ℝ w_target ((1 - ρ)⁻¹ • c) - b) / inner ℝ w_target s < α) :
    ∀ᶠ t in atTop,
      0 < inner ℝ w_target (persistentRollout (fun z => ρ • z + c) (α • s) x₀ t) + b := by
  have h1ρ : 0 < 1 - ρ := sub_pos.mpr hρ1
  have hlim_val : Tendsto (fun t : ℕ => inner ℝ w_target (persistentRollout (fun z => ρ • z + c) (α • s) x₀ t) + b)
      atTop (nhds (inner ℝ w_target ((1 - ρ)⁻¹ • c + (1 - ρ)⁻¹ • (α • s)) + b)) :=
    ((continuous_const.inner continuous_id).add continuous_const).continuousAt.tendsto.comp
      (persistent_linear_contraction_tendsto_shifted hρ0 hρ1 c (α • s) x₀)
  have hlim_pos : 0 < inner ℝ w_target ((1 - ρ)⁻¹ • c + (1 - ρ)⁻¹ • (α • s)) + b := by
    rw [inner_add_right, real_inner_smul_right, real_inner_smul_right, real_inner_smul_right]
    have hmul := mul_lt_mul_of_pos_left ((div_lt_iff₀ hgain).mp hamp) (inv_pos.mpr h1ρ)
    rw [← mul_assoc, inv_mul_cancel₀ h1ρ.ne', one_mul, real_inner_smul_right] at hmul
    linarith
  exact hlim_val.eventually (Ioi_mem_nhds hlim_pos)

theorem transient_vs_persistent_sharp_separation :
    let step : ℝ → ℝ := fun z => (1 / 2 : ℝ) * z
    let M : ℝ → ℝ := fun z => z - 3 / 2
    (∀ t : ℕ, M (transientRollout step 0 1 t) < 0) ∧
    Tendsto (fun t : ℕ => M (transientRollout step 0 1 t)) atTop (nhds (-(3 / 2 : ℝ))) ∧
    (∀ t : ℕ, 3 ≤ t → 0 < M (persistentRollout step 1 0 t)) ∧
    Tendsto (fun t : ℕ => M (persistentRollout step 1 0 t)) atTop (nhds (1 / 2 : ℝ)) := by
  intro step M
  have htr_eq : ∀ t : ℕ, transientRollout step 0 1 t = (1 / 2 : ℝ) ^ t := fun t => by
    induction t with
    | zero => simp [transientRollout]
    | succ k ih => unfold transientRollout at ih ⊢; rw [Function.iterate_succ_apply', ih, pow_succ']
  have hper_eq : ∀ t : ℕ, persistentRollout step 1 0 t = 2 * (1 - (1 / 2 : ℝ) ^ t) := fun t => by
    have h := persistent_linear_contraction_exact_formula (E := ℝ) (by norm_num : (1 / 2 : ℝ) < 1) 0 1 0 t
    rw [show (fun z : ℝ => (1 / 2 : ℝ) • z + 0) = step from funext fun z => by simp [step, smul_eq_mul]] at h
    rw [h]; simp only [smul_eq_mul, mul_one]; ring
  have hpow := tendsto_pow_atTop_nhds_zero_of_lt_one (r := (1 / 2 : ℝ)) (by norm_num) (by norm_num)
  have hlim_tr : Tendsto (fun t : ℕ => (1 / 2 : ℝ) ^ t - 3 / 2) atTop (nhds (-(3 / 2 : ℝ))) := by
    simpa only [zero_sub] using hpow.sub (tendsto_const_nhds (x := (3 / 2 : ℝ)))
  have hlim_per : Tendsto (fun t : ℕ => 2 * (1 - (1 / 2 : ℝ) ^ t) - 3 / 2) atTop (nhds (1 / 2 : ℝ)) := by
    simpa only [show (2 : ℝ) * (1 - 0) - 3 / 2 = 1 / 2 by norm_num] using
      (((tendsto_const_nhds (x := (1 : ℝ))).sub hpow).const_mul 2).sub (tendsto_const_nhds (x := (3 / 2 : ℝ)))
  refine ⟨fun t => by
      dsimp only [M]; rw [htr_eq t]
      linarith [pow_le_one₀ (n := t) (a := (1 / 2 : ℝ)) (by norm_num) (by norm_num)],
    hlim_tr.congr fun t => by dsimp only [M]; rw [htr_eq t],
    fun t ht => by
      dsimp only [M]; rw [hper_eq t]
      have hle : (1 / 2 : ℝ) ^ t ≤ (1 / 2 : ℝ) ^ 3 := pow_le_pow_of_le_one (by norm_num) (by norm_num) ht
      norm_num at hle; linarith,
    hlim_per.congr fun t => by dsimp only [M]; rw [hper_eq t]⟩

end MultiStepRollout

end SecondOrderBilinearNullspaceControl

/-! ## Section 5: Compositional 2-Face Hodge Curl Algebra & Curved-Yet-Unfolded Corridors -/

section CompositionalCurvatureCancellation

section QuadraticAndPreconditionedCurl

/-- Vector-valued 2-face alternating curl `f(x₀ + u + v) - f(x₀ + u) - f(x₀ + v) + f(x₀)`. -/
def vecCurl {E G : Type*} [AddCommGroup E] [AddCommGroup G] (f : E → G) (x₀ u v : E) : G :=
  f (x₀ + u + v) - f (x₀ + u) - f (x₀ + v) + f x₀

/-- Scalar 2-face alternating Hodge curl on parallelogram `(x₀, u, v)`. -/
def scalarCurl {E : Type*} [AddCommGroup E] (f : E → ℝ) (x₀ u v : E) : ℝ :=
  vecCurl f x₀ u v

theorem scalarCurl_eq_slice_twoFaceCurl {E : Type*} [AddCommGroup E]
    (f : E → ℝ) (x₀ u v : E) :
    scalarCurl f x₀ u v =
      twoFaceCurl (fun S => f (sliceParallelogram x₀ u v S)) ∅ (0 : Fin 2) (1 : Fin 2) := by
  unfold scalarCurl vecCurl twoFaceCurl sliceParallelogram
  have h01 : (0 : Fin 2) ∈ insert (0 : Fin 2) (insert (1 : Fin 2) (∅ : Finset (Fin 2))) := by decide
  have h11 : (1 : Fin 2) ∈ insert (0 : Fin 2) (insert (1 : Fin 2) (∅ : Finset (Fin 2))) := by decide
  have h00 : (0 : Fin 2) ∈ insert (0 : Fin 2) (∅ : Finset (Fin 2)) := by decide
  have h10 : (1 : Fin 2) ∉ insert (0 : Fin 2) (∅ : Finset (Fin 2)) := by decide
  have h02 : (0 : Fin 2) ∉ insert (1 : Fin 2) (∅ : Finset (Fin 2)) := by decide
  have h12 : (1 : Fin 2) ∈ insert (1 : Fin 2) (∅ : Finset (Fin 2)) := by decide
  simp only [h01, h11, h00, h10, h02, h12, Finset.notMem_empty, ↓reduceIte, add_zero]

theorem vecCurl_add {E G : Type*} [AddCommGroup E] [AddCommGroup G]
    (f g : E → G) (x₀ u v : E) :
    vecCurl (fun x => f x + g x) x₀ u v = vecCurl f x₀ u v + vecCurl g x₀ u v := by
  unfold vecCurl; simp only [sub_eq_add_neg, neg_add]; abel

theorem vecCurl_sub {E G : Type*} [AddCommGroup E] [AddCommGroup G]
    (f g : E → G) (x₀ u v : E) :
    vecCurl (fun x => f x - g x) x₀ u v = vecCurl f x₀ u v - vecCurl g x₀ u v := by
  unfold vecCurl; simp only [sub_eq_add_neg, neg_add, neg_neg]; abel

theorem vecCurl_smul {E G : Type*} [AddCommGroup E] [AddCommGroup G] [Module ℝ G]
    (c : ℝ) (f : E → G) (x₀ u v : E) :
    vecCurl (fun x => c • f x) x₀ u v = c • vecCurl f x₀ u v := by
  unfold vecCurl; simp only [smul_add, smul_sub]

theorem vecCurl_affine_zero {E G : Type*} [AddCommGroup E] [Module ℝ E]
    [AddCommGroup G] [Module ℝ G] (L : E →ₗ[ℝ] G) (b : G) (x₀ u v : E) :
    vecCurl (fun x => L x + b) x₀ u v = 0 := by
  unfold vecCurl; simp only [map_add]; abel

theorem scalarCurl_affine_add_eq {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (c : ℝ) (w : E) (g : E → ℝ) (x₀ u v : E) :
    scalarCurl (fun x => c + inner ℝ w x + g x) x₀ u v = scalarCurl g x₀ u v := by
  unfold scalarCurl vecCurl; simp only [inner_add_right]; ring

/-- **Exact Quadratic 2-Face Hodge Curl Identity (`Curl_{⟨·,H·⟩}(y₀; u, v) = 2 ⟨u, H v⟩`).** -/
theorem quadratic_twoFaceCurl_eq {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (H : E →ₗ[ℝ] E) (hSymm : H.IsSymmetric) (c : ℝ) (w y₀ u v : E) :
    scalarCurl (fun y => c + inner ℝ w y + inner ℝ y (H y)) y₀ u v = 2 * inner ℝ u (H v) := by
  rw [scalarCurl_affine_add_eq]
  unfold scalarCurl vecCurl
  have hsym : ∀ a b : E, inner ℝ b (H a) = inner ℝ a (H b) := fun a b => by
    rw [real_inner_comm (H a) b, hSymm a b]
  simp only [map_add, inner_add_left, inner_add_right]
  rw [hsym u v]; ring

/-- **Exact Bilinear / Unit-Sum GLU 2-Face Curl.** -/
theorem bilinear_twoFaceCurl_eq {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (w u d : J → E) (v y₀ δ₁ δ₂ : E) :
    scalarCurl (fun y =>
      inner ℝ v (gluMLP s (gatedAct ψ) w u d y + gluMLP s (gatedAct ψ) w u d (-y))) y₀ δ₁ δ₂ =
      2 * inner ℝ δ₁ (bilinearOp s w u d v δ₂) := by
  have hfun : (fun y =>
      inner ℝ v (gluMLP s (gatedAct ψ) w u d y + gluMLP s (gatedAct ψ) w u d (-y))) =
      (fun y => (0 : ℝ) + inner ℝ (0 : E) y + inner ℝ y (bilinearOp s w u d v y)) := by
    funext y
    rw [inner_glu_even_eq_bilinearOp s hψ w u d v y, inner_zero_left, zero_add, zero_add]
  rw [hfun]
  exact quadratic_twoFaceCurl_eq (bilinearOp s w u d v) (bilinearOp_isSymmetric s w u d v) 0 0 y₀ δ₁ δ₂

theorem affine_preconditioned_quadratic_twoFaceCurl_eq
    {E₁ E₂ : Type*} [NormedAddCommGroup E₁] [InnerProductSpace ℝ E₁]
    [NormedAddCommGroup E₂] [InnerProductSpace ℝ E₂]
    (A : E₁ →ₗ[ℝ] E₂) (b : E₂) (H : E₂ →ₗ[ℝ] E₂) (hSymm : H.IsSymmetric)
    (c : ℝ) (w : E₂) (x₀ δ₁ δ₂ : E₁) :
    scalarCurl ((fun y => c + inner ℝ w y + inner ℝ y (H y)) ∘ (fun x => A x + b)) x₀ δ₁ δ₂ =
      2 * inner ℝ (A δ₁) (H (A δ₂)) := by
  have hcomp :
      scalarCurl ((fun y => c + inner ℝ w y + inner ℝ y (H y)) ∘ (fun x => A x + b)) x₀ δ₁ δ₂ =
        scalarCurl (fun y => c + inner ℝ w y + inner ℝ y (H y)) (A x₀ + b) (A δ₁) (A δ₂) := by
    have h1 : A (x₀ + δ₁ + δ₂) + b = (A x₀ + b) + A δ₁ + A δ₂ := by simp only [map_add]; abel
    have h2 : A (x₀ + δ₁) + b = (A x₀ + b) + A δ₁ := by simp only [map_add]; abel
    have h3 : A (x₀ + δ₂) + b = (A x₀ + b) + A δ₂ := by simp only [map_add]; abel
    unfold scalarCurl vecCurl; simp only [Function.comp_apply, h1, h2, h3]
  rw [hcomp]
  exact quadratic_twoFaceCurl_eq H hSymm c w (A x₀ + b) (A δ₁) (A δ₂)

theorem matrix_preconditioned_quadratic_twoFaceCurl_eq {m n : ℕ}
    (A : Matrix (Fin m) (Fin n) ℝ) (b : Fin m → ℝ)
    (H : Matrix (Fin m) (Fin m) ℝ) (hH : Hᵀ = H)
    (c : ℝ) (w : Fin m → ℝ) (x₀ δ₁ δ₂ : Fin n → ℝ) :
    scalarCurl ((fun y => c + w ⬝ᵥ y + y ⬝ᵥ (H *ᵥ y)) ∘ (fun x => A *ᵥ x + b)) x₀ δ₁ δ₂ =
      2 * (δ₁ ⬝ᵥ ((Aᵀ * H * A) *ᵥ δ₂)) := by
  let ALin : EuclideanSpace ℝ (Fin n) →ₗ[ℝ] EuclideanSpace ℝ (Fin m) :=
    { toFun := fun x => WithLp.toLp 2 (A *ᵥ x.ofLp)
      map_add' := fun x y => by ext i; simp [Matrix.mulVec_add]
      map_smul' := fun r x => by ext i; simp [Matrix.mulVec_smul] }
  let HLin : EuclideanSpace ℝ (Fin m) →ₗ[ℝ] EuclideanSpace ℝ (Fin m) :=
    { toFun := fun y => WithLp.toLp 2 (H *ᵥ y.ofLp)
      map_add' := fun x y => by ext i; simp [Matrix.mulVec_add]
      map_smul' := fun r x => by ext i; simp [Matrix.mulVec_smul] }
  have hdot : ∀ u v : Fin m → ℝ, inner ℝ (WithLp.toLp 2 u) (WithLp.toLp 2 v) = u ⬝ᵥ v := fun u v => by
    rw [EuclideanSpace.inner_eq_star_dotProduct, star_trivial, dotProduct_comm]
  have hdotE : ∀ u v : EuclideanSpace ℝ (Fin m), inner ℝ u v = u.ofLp ⬝ᵥ v.ofLp := fun u v => by
    rw [EuclideanSpace.inner_eq_star_dotProduct, star_trivial, dotProduct_comm]
  have hSymm : HLin.IsSymmetric := fun x y => by
    rw [hdotE, hdotE]; change (H *ᵥ x.ofLp) ⬝ᵥ y.ofLp = x.ofLp ⬝ᵥ (H *ᵥ y.ofLp)
    rw [Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose, hH]
  have heq_lhs :
      scalarCurl ((fun y => c + w ⬝ᵥ y + y ⬝ᵥ (H *ᵥ y)) ∘ (fun x => A *ᵥ x + b)) x₀ δ₁ δ₂ =
        scalarCurl ((fun y => c + inner ℝ (WithLp.toLp 2 w) y + inner ℝ y (HLin y)) ∘
          (fun x => ALin x + WithLp.toLp 2 b))
          (WithLp.toLp 2 x₀) (WithLp.toLp 2 δ₁) (WithLp.toLp 2 δ₂) := by
    unfold scalarCurl vecCurl
    simp only [Function.comp_apply, ALin, HLin, LinearMap.coe_mk, AddHom.coe_mk, hdot]; rfl
  rw [heq_lhs, affine_preconditioned_quadratic_twoFaceCurl_eq ALin (WithLp.toLp 2 b) HLin hSymm c
    (WithLp.toLp 2 w)]
  have hrhs : inner ℝ (ALin (WithLp.toLp 2 δ₁)) (HLin (ALin (WithLp.toLp 2 δ₂))) =
      δ₁ ⬝ᵥ ((Aᵀ * H * A) *ᵥ δ₂) := by
    simp only [ALin, HLin, LinearMap.coe_mk, AddHom.coe_mk, hdot]
    rw [Matrix.mul_assoc, ← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec]
    symm; rw [Matrix.dotProduct_mulVec, Matrix.vecMul_transpose]
  rw [hrhs]

/-- **Exact `H`-Conjugacy Curl Cancellation (`⟨A δ₁, H (A δ₂)⟩ = 0 ↔ Curl = 0`).** -/
theorem h_conjugacy_curl_cancellation
    {E₁ E₂ : Type*} [NormedAddCommGroup E₁] [InnerProductSpace ℝ E₁]
    [NormedAddCommGroup E₂] [InnerProductSpace ℝ E₂]
    (A : E₁ →ₗ[ℝ] E₂) (b : E₂) (H : E₂ →ₗ[ℝ] E₂) (hSymm : H.IsSymmetric)
    (c : ℝ) (w : E₂) (x₀ δ₁ δ₂ : E₁) :
    scalarCurl ((fun y => c + inner ℝ w y + inner ℝ y (H y)) ∘ (fun x => A x + b)) x₀ δ₁ δ₂ = 0 ↔
      inner ℝ (A δ₁) (H (A δ₂)) = 0 := by
  rw [affine_preconditioned_quadratic_twoFaceCurl_eq A b H hSymm c w x₀ δ₁ δ₂]
  constructor
  · intro h; linarith
  · intro h; rw [h, mul_zero]

/-- **Eigenbasis Alignment Cancels Curl vs. Diagonal Bisector Amplification `2 (μ₁ - μ₂)`.** -/
theorem bilinear_eigenbasis_alignment_cancels_curl
    {E₁ E₂ : Type*} [NormedAddCommGroup E₁] [InnerProductSpace ℝ E₁]
    [NormedAddCommGroup E₂] [InnerProductSpace ℝ E₂]
    (A : E₁ →ₗ[ℝ] E₂) (b : E₂) (H : E₂ →ₗ[ℝ] E₂) (hSymm : H.IsSymmetric)
    (c : ℝ) (w : E₂) (x₀ : E₁) {e₁ e₂ : E₂} {μ₁ μ₂ : ℝ}
    (he₁ : ‖e₁‖ = 1) (he₂ : ‖e₂‖ = 1) (horth : inner ℝ e₁ e₂ = 0)
    (heig₁ : H e₁ = μ₁ • e₁) (heig₂ : H e₂ = μ₂ • e₂) :
    (∀ δ₁ δ₂ : E₁, ∀ α₁ α₂ : ℝ, A δ₁ = α₁ • e₁ → A δ₂ = α₂ • e₂ →
      scalarCurl ((fun y => c + inner ℝ w y + inner ℝ y (H y)) ∘ (fun x => A x + b)) x₀ δ₁ δ₂ = 0) ∧
    (∀ δ₁ δ₂ : E₁, A δ₁ = e₁ + e₂ → A δ₂ = e₁ - e₂ →
      scalarCurl ((fun y => c + inner ℝ w y + inner ℝ y (H y)) ∘ (fun x => A x + b)) x₀ δ₁ δ₂ =
        2 * (μ₁ - μ₂)) := by
  constructor
  · intro δ₁ δ₂ α₁ α₂ h1 h2
    rw [affine_preconditioned_quadratic_twoFaceCurl_eq A b H hSymm c w x₀ δ₁ δ₂,
      h1, h2, map_smul, heig₂, smul_smul, real_inner_smul_left, real_inner_smul_right, horth]; ring
  · intro δ₁ δ₂ h1 h2
    rw [affine_preconditioned_quadratic_twoFaceCurl_eq A b H hSymm c w x₀ δ₁ δ₂,
      h1, h2, map_sub, heig₁, heig₂, inner_add_left, inner_sub_right, inner_sub_right,
      real_inner_smul_right, real_inner_smul_right, real_inner_smul_right, real_inner_smul_right,
      real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq, he₁, he₂, horth,
      real_inner_comm e₁ e₂, horth]; ring

end QuadraticAndPreconditionedCurl

section NonlinearTwoLayerCancellation

/-- **General Nonlinear 2-Layer Residual Curl Decomposition.** -/
theorem residual_twoLayer_curl_decomposition
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (r₁ : E → E) (r₂ : E → ℝ) (c : ℝ) (w x₀ δ₁ δ₂ : E) :
    let g : E → ℝ := fun y => c + inner ℝ w y + r₂ y
    scalarCurl (g ∘ resBlock r₁) x₀ δ₁ δ₂ =
      inner ℝ w (vecCurl r₁ x₀ δ₁ δ₂) + scalarCurl (r₂ ∘ resBlock r₁) x₀ δ₁ δ₂ := by
  intro g; unfold scalarCurl vecCurl resBlock g
  simp only [Function.comp_apply, inner_add_right, inner_sub_right]; ring

theorem residual_twoLayer_exact_cancellation_iff
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (r₁ : E → E) (r₂ : E → ℝ) (c : ℝ) (w x₀ δ₁ δ₂ : E) :
    let g : E → ℝ := fun y => c + inner ℝ w y + r₂ y
    scalarCurl (g ∘ resBlock r₁) x₀ δ₁ δ₂ = 0 ↔
      inner ℝ w (vecCurl r₁ x₀ δ₁ δ₂) = -scalarCurl (r₂ ∘ resBlock r₁) x₀ δ₁ δ₂ := by
  intro g; rw [residual_twoLayer_curl_decomposition r₁ r₂ c w x₀ δ₁ δ₂]
  constructor <;> intro h <;> linarith

theorem quadratic_resBlock_curl_expansion
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (r₁ : E → E) (H : E →ₗ[ℝ] E) (hSymm : H.IsSymmetric) (x₀ δ₁ δ₂ : E) :
    scalarCurl ((fun y => inner ℝ y (H y)) ∘ resBlock r₁) x₀ δ₁ δ₂ =
      2 * inner ℝ δ₁ (H δ₂) +
        scalarCurl (fun x => 2 * inner ℝ x (H (r₁ x)) + inner ℝ (r₁ x) (H (r₁ x))) x₀ δ₁ δ₂ := by
  have hfun : ((fun y => inner ℝ y (H y)) ∘ resBlock r₁) =
      fun x => inner ℝ x (H x) + (2 * inner ℝ x (H (r₁ x)) + inner ℝ (r₁ x) (H (r₁ x))) := by
    funext x
    simp only [Function.comp_apply, resBlock, map_add, inner_add_left, inner_add_right]
    have hsym : inner ℝ (r₁ x) (H x) = inner ℝ x (H (r₁ x)) := by
      rw [real_inner_comm (H x) (r₁ x), hSymm x (r₁ x)]
    rw [hsym]; ring
  rw [hfun]
  have hadd : scalarCurl (fun x => inner ℝ x (H x) +
        (2 * inner ℝ x (H (r₁ x)) + inner ℝ (r₁ x) (H (r₁ x)))) x₀ δ₁ δ₂ =
      scalarCurl (fun x => inner ℝ x (H x)) x₀ δ₁ δ₂ +
        scalarCurl (fun x => 2 * inner ℝ x (H (r₁ x)) + inner ℝ (r₁ x) (H (r₁ x))) x₀ δ₁ δ₂ :=
    vecCurl_add _ _ x₀ δ₁ δ₂
  rw [hadd]
  have hq := quadratic_twoFaceCurl_eq H hSymm 0 0 x₀ δ₁ δ₂
  have hq' : scalarCurl (fun x => inner ℝ x (H x)) x₀ δ₁ δ₂ = 2 * inner ℝ δ₁ (H δ₂) := by
    simpa only [inner_zero_left, zero_add] using hq
  rw [hq']

/-- **Explicit Contractive Bi-Lipschitz 2-Layer Curl Cancellation Witness (`C → C'`, down to `0`).** -/
theorem two_layer_contractive_preconditioner_cancellation_witness {C C' : ℝ}
    (hC : 0 < C) (hC'0 : 0 ≤ C') (hC'lt : C' < C) :
    ∃ (r₁ : EuclideanSpace ℝ (Fin 2) → EuclideanSpace ℝ (Fin 2))
      (g : EuclideanSpace ℝ (Fin 2) → ℝ)
      (e₀ e₁ : EuclideanSpace ℝ (Fin 2)),
      (∀ x y : EuclideanSpace ℝ (Fin 2), ‖r₁ x - r₁ y‖ ≤ (1 / 2 : ℝ) * ‖x - y‖) ∧
      scalarCurl g 0 e₀ e₁ = C ∧
      (∀ x₀ : EuclideanSpace ℝ (Fin 2), scalarCurl (g ∘ resBlock r₁) x₀ e₀ e₁ = C') := by
  let t : ℝ := (1 - C' / C) / 2
  have ht_pos : 0 < t := by dsimp only [t]; linarith [(div_lt_one hC).mpr hC'lt]
  have ht_le : t ≤ 1 / 2 := by dsimp only [t]; linarith [div_nonneg hC'0 hC.le]
  let r₁ : EuclideanSpace ℝ (Fin 2) → EuclideanSpace ℝ (Fin 2) :=
    fun x => WithLp.toLp 2 ![-t * x.ofLp 1, 0]
  let g : EuclideanSpace ℝ (Fin 2) → ℝ :=
    fun y => C * (y.ofLp 0) ^ 2 + C * (y.ofLp 0) * (y.ofLp 1)
  let e₀ : EuclideanSpace ℝ (Fin 2) := WithLp.toLp 2 ![1, 0]
  let e₁ : EuclideanSpace ℝ (Fin 2) := WithLp.toLp 2 ![0, 1]
  refine ⟨r₁, g, e₀, e₁, ?_, ?_, ?_⟩
  · intro x y
    have hsq : ‖r₁ x - r₁ y‖ ^ 2 ≤ ((1 / 2 : ℝ) * ‖x - y‖) ^ 2 := by
      rw [mul_pow, EuclideanSpace.norm_sq_eq, EuclideanSpace.norm_sq_eq,
        Fin.sum_univ_two, Fin.sum_univ_two]
      simp only [r₁, WithLp.ofLp_sub, Pi.sub_apply, Matrix.cons_val_zero, Matrix.cons_val_one,
        Real.norm_eq_abs, sq_abs, sub_self, zero_pow (by norm_num : 2 ≠ 0), add_zero]
      have hfac : (-t * x.ofLp 1 - -t * y.ofLp 1) ^ 2 = t ^ 2 * (x.ofLp 1 - y.ofLp 1) ^ 2 := by ring
      rw [hfac]
      have ht2 : t ^ 2 ≤ (1 / 2 : ℝ) ^ 2 := by nlinarith
      nlinarith [sq_nonneg (x.ofLp 0 - y.ofLp 0), sq_nonneg (x.ofLp 1 - y.ofLp 1)]
    have hsqrt := Real.sqrt_le_sqrt hsq
    rwa [Real.sqrt_sq (norm_nonneg _),
      Real.sqrt_sq (mul_nonneg (by norm_num) (norm_nonneg _))] at hsqrt
  · unfold scalarCurl vecCurl g
    simp only [e₀, e₁, WithLp.ofLp_add, WithLp.ofLp_zero, Pi.add_apply, Pi.zero_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one]; ring
  · intro x₀
    unfold scalarCurl vecCurl g resBlock r₁
    simp only [Function.comp_apply, e₀, e₁, WithLp.ofLp_add, Pi.add_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one]
    have ht_eq : 1 - 2 * t = C' / C := by dsimp only [t]; ring
    calc C * (x₀.ofLp 0 + 1 + 0 + -t * (x₀.ofLp 1 + 0 + 1)) ^ 2 +
            C * (x₀.ofLp 0 + 1 + 0 + -t * (x₀.ofLp 1 + 0 + 1)) * (x₀.ofLp 1 + 0 + 1 + 0) -
          (C * (x₀.ofLp 0 + 1 + -t * (x₀.ofLp 1 + 0)) ^ 2 +
            C * (x₀.ofLp 0 + 1 + -t * (x₀.ofLp 1 + 0)) * (x₀.ofLp 1 + 0 + 0)) -
          (C * (x₀.ofLp 0 + 0 + -t * (x₀.ofLp 1 + 1)) ^ 2 +
            C * (x₀.ofLp 0 + 0 + -t * (x₀.ofLp 1 + 1)) * (x₀.ofLp 1 + 1 + 0)) +
          (C * (x₀.ofLp 0 + -t * x₀.ofLp 1) ^ 2 +
            C * (x₀.ofLp 0 + -t * x₀.ofLp 1) * (x₀.ofLp 1 + 0))
        = C * (1 - 2 * t) := by ring
      _ = C * (C' / C) := by rw [ht_eq]
      _ = C' := mul_div_cancel₀ C' hC.ne'

/-- **Explicit Nonlinear Residual-Add Exact Cancellation Witness in `ℝ³`.** -/
theorem two_layer_nonlinear_residual_exact_cancellation_witness (C : ℝ) :
    let r₁ : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3) :=
      fun x => WithLp.toLp 2 ![0, 0, -(C * x.ofLp 0 * x.ofLp 1)]
    let g : EuclideanSpace ℝ (Fin 3) → ℝ :=
      fun y => y.ofLp 2 + C * y.ofLp 0 * y.ofLp 1
    let e₀ : EuclideanSpace ℝ (Fin 3) := WithLp.toLp 2 ![1, 0, 0]
    let e₁ : EuclideanSpace ℝ (Fin 3) := WithLp.toLp 2 ![0, 1, 0]
    scalarCurl g 0 e₀ e₁ = C ∧
    (vecCurl r₁ 0 e₀ e₁).ofLp 2 = -C ∧
    (∀ x : EuclideanSpace ℝ (Fin 3), (g ∘ resBlock r₁) x = x.ofLp 2) ∧
    (∀ x₀ : EuclideanSpace ℝ (Fin 3), scalarCurl (g ∘ resBlock r₁) x₀ e₀ e₁ = 0) := by
  intro r₁ g e₀ e₁
  have hcomp : ∀ x : EuclideanSpace ℝ (Fin 3), (g ∘ resBlock r₁) x = x.ofLp 2 := fun x => by
    simp only [Function.comp_apply, g, resBlock, r₁, WithLp.ofLp_add, Pi.add_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.head_cons, Matrix.tail_cons]; ring
  refine ⟨?_, ?_, hcomp, ?_⟩
  · unfold scalarCurl vecCurl g
    simp only [e₀, e₁, WithLp.ofLp_add, WithLp.ofLp_zero, Pi.add_apply, Pi.zero_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.head_cons, Matrix.tail_cons]; ring
  · unfold vecCurl r₁
    simp only [e₀, e₁, WithLp.ofLp_add, WithLp.ofLp_sub, WithLp.ofLp_zero, Pi.add_apply,
      Pi.sub_apply, Pi.zero_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.head_cons, Matrix.tail_cons]; ring
  · intro x₀
    unfold scalarCurl vecCurl
    simp only [hcomp, WithLp.ofLp_add, Pi.add_apply, e₀, e₁, Matrix.cons_val_two,
      Matrix.head_cons, Matrix.tail_cons]; ring

end NonlinearTwoLayerCancellation

section CurvedYetUnfoldedCorridor

/-- **Closed-Form Pre-RMSNorm 2-Face Hodge Curl Identity (nonzero even at `b = 0`).** -/
theorem prenorm_exact_twoFaceCurl_formula
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {D eps b : ℝ} {w u : E} (hD : 0 < D) (heps : 0 < eps) (hw : w ≠ 0)
    (hu : ‖u‖ = 1) (hwu : inner ℝ w u = 0) :
    scalarCurl (prenormRead D eps w b) 0 ((‖w‖⁻¹) • w) u =
      ‖w‖ * ((Real.sqrt (eps + 2 / D))⁻¹ - (Real.sqrt (eps + 1 / D))⁻¹) ∧
    scalarCurl (prenormRead D eps w b) 0 ((‖w‖⁻¹) • w) u < 0 := by
  have hwn_pos : 0 < ‖w‖ := norm_pos_iff.mpr hw
  let wHat : E := (‖w‖⁻¹) • w
  have hwHat_norm : ‖wHat‖ = 1 := by
    dsimp only [wHat]
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hwn_pos), inv_mul_cancel₀ hwn_pos.ne']
  have hw_wHat : inner ℝ w wHat = ‖w‖ := by
    dsimp only [wHat]; rw [real_inner_smul_right, real_inner_self_eq_norm_sq]; field_simp [hwn_pos.ne']
  have hwHat_u : inner ℝ wHat u = 0 := by dsimp only [wHat]; rw [real_inner_smul_left, hwu, mul_zero]
  have hnorm_sum_sq : ‖wHat + u‖ ^ 2 = 2 := by
    rw [norm_add_sq_real, hwHat_norm, hu, hwHat_u]; norm_num
  have hread0 : prenormRead D eps w b 0 = b := by simp [prenormRead]
  have hread_u : prenormRead D eps w b u = b := by simp [prenormRead, hwu]
  have hread_wHat : prenormRead D eps w b wHat = b + ‖w‖ / Real.sqrt (eps + 1 / D) := by
    unfold prenormRead normScale; rw [hw_wHat, hwHat_norm, one_pow]
  have hread_sum : prenormRead D eps w b (wHat + u) = b + ‖w‖ / Real.sqrt (eps + 2 / D) := by
    unfold prenormRead normScale; rw [inner_add_right, hw_wHat, hwu, add_zero, hnorm_sum_sq]
  have hcurl : scalarCurl (prenormRead D eps w b) 0 wHat u =
      ‖w‖ * ((Real.sqrt (eps + 2 / D))⁻¹ - (Real.sqrt (eps + 1 / D))⁻¹) := by
    unfold scalarCurl vecCurl
    rw [zero_add, zero_add, hread_sum, hread_wHat, hread_u, hread0]; simp only [div_eq_mul_inv]; ring
  refine ⟨hcurl, ?_⟩
  rw [hcurl]
  have hs1_pos : 0 < Real.sqrt (eps + 1 / D) := Real.sqrt_pos.mpr (by positivity)
  have hs1_lt_s2 : Real.sqrt (eps + 1 / D) < Real.sqrt (eps + 2 / D) :=
    Real.sqrt_lt_sqrt (by positivity) (by linarith [div_lt_div_of_pos_right (by norm_num : (1 : ℝ) < 2) hD])
  exact mul_neg_of_pos_of_neg hwn_pos (sub_neg.mpr (inv_strictAnti₀ hs1_pos hs1_lt_s2))

/-- **General Bi-Lipschitz Curved-Yet-Unfolded Theorem:**
a contractive residual stack enforces global affine-surrogate impossibility floors `L² ≥ R² / 4`
and `L∞ ≥ |R| / 4` while preserving `IsPathConnected` (`β₀ = 1`). -/
theorem bilipschitz_stack_curved_yet_unfolded
    {E L : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [CompleteSpace E]
    (blocks : List ((E → E) × ℝ))
    (hblocks : ∀ b ∈ blocks, 0 ≤ b.2 ∧ b.2 < 1 ∧ ∀ x y : E, ‖b.1 x - b.1 y‖ ≤ b.2 * ‖x - y‖)
    (D : E → L) (y : L) (hpc : IsPathConnected (DecisionCell D y))
    (score : E → ℝ) (x₀ δ₁ δ₂ : E) :
    let F := evalResStack (blocks.map Prod.fst)
    let R := scalarCurl score x₀ δ₁ δ₂
    (∀ (c : ℝ) (w : E),
      let emb := sliceParallelogram x₀ δ₁ δ₂
      R ^ 2 / 4 ≤
        (score (emb ∅) - (c + inner ℝ w (emb ∅))) ^ 2 +
        (score (emb {1}) - (c + inner ℝ w (emb {1}))) ^ 2 +
        (score (emb {0}) - (c + inner ℝ w (emb {0}))) ^ 2 +
        (score (emb {0, 1}) - (c + inner ℝ w (emb {0, 1}))) ^ 2 ∧
      ∃ U ∈ ({∅, {1}, {0}, {0, 1}} : Finset (Finset (Fin 2))),
        |R| / 4 ≤ |score (emb U) - (c + inner ℝ w (emb U))|) ∧
    IsPathConnected (DecisionCell (pullbackDecision F D) y) := by
  intro F R
  refine ⟨fun c w => ?_, (evalResStack_preserves_isPathConnected blocks hblocks D y).mpr hpc⟩
  have hfl := slice_twoFaceCurl_global_affine_floors score x₀ δ₁ δ₂ c w
  dsimp only at hfl; rw [← scalarCurl_eq_slice_twoFaceCurl score x₀ δ₁ δ₂] at hfl; exact hfl

/-- **Concrete Pre-Conditioned Curved-Yet-Unfolded Corridor (`|R| ≥ M`, `β₀ = 1` at Arbitrary Depth `L`).** -/
theorem curved_yet_unfolded_residual_corridor (M : ℝ) (hM : 0 < M) (L : ℕ)
    {K : ℝ} (hK0 : 0 ≤ K) (hK1 : K < 1) :
    ∃ (f : EuclideanSpace ℝ (Fin 2) → EuclideanSpace ℝ (Fin 2))
      (score : EuclideanSpace ℝ (Fin 2) → ℝ)
      (x₀ δ₁ δ₂ : EuclideanSpace ℝ (Fin 2)),
      (∀ x y : EuclideanSpace ℝ (Fin 2), ‖f x - f y‖ ≤ K * ‖x - y‖) ∧
      M ≤ |scalarCurl (score ∘ (resBlock f)^[L]) x₀ δ₁ δ₂| ∧
      (∀ (c : ℝ) (w : EuclideanSpace ℝ (Fin 2)),
        let emb := sliceParallelogram x₀ δ₁ δ₂
        M ^ 2 / 4 ≤
          ((score ∘ (resBlock f)^[L]) (emb ∅) - (c + inner ℝ w (emb ∅))) ^ 2 +
          ((score ∘ (resBlock f)^[L]) (emb {1}) - (c + inner ℝ w (emb {1}))) ^ 2 +
          ((score ∘ (resBlock f)^[L]) (emb {0}) - (c + inner ℝ w (emb {0}))) ^ 2 +
          ((score ∘ (resBlock f)^[L]) (emb {0, 1}) - (c + inner ℝ w (emb {0, 1}))) ^ 2 ∧
        ∃ U ∈ ({∅, {1}, {0}, {0, 1}} : Finset (Finset (Fin 2))),
          M / 4 ≤ |(score ∘ (resBlock f)^[L]) (emb U) - (c + inner ℝ w (emb U))|) ∧
      IsPathConnected {x : EuclideanSpace ℝ (Fin 2) | 0 < score (((resBlock f)^[L]) x)} ∧
      IsPathConnected {x : EuclideanSpace ℝ (Fin 2) | score (((resBlock f)^[L]) x) < 0} := by
  let f : EuclideanSpace ℝ (Fin 2) → EuclideanSpace ℝ (Fin 2) := fun z => (-K) • z
  have hLip : ∀ x y : EuclideanSpace ℝ (Fin 2), ‖f x - f y‖ ≤ K * ‖x - y‖ := fun x y => by
    dsimp only [f]; rw [← smul_sub, norm_smul, Real.norm_eq_abs, abs_neg, abs_of_nonneg hK0]
  have hiter : ∀ (n : ℕ) (z : EuclideanSpace ℝ (Fin 2)), ((resBlock f)^[n]) z = (1 - K) ^ n • z := by
    intro n; induction n with
    | zero => intro z; simp
    | succ k ih =>
      intro z; rw [Function.iterate_succ_apply', ih z]
      unfold resBlock f; rw [smul_smul, ← add_smul, pow_succ']; congr 1; ring
  have hs_pos : 0 < (1 - K) ^ L := pow_pos (sub_pos.mpr hK1) L
  let s : ℝ := (1 - K) ^ L
  let e₀ : EuclideanSpace ℝ (Fin 2) := WithLp.toLp 2 ![1, 0]
  let e₁ : EuclideanSpace ℝ (Fin 2) := WithLp.toLp 2 ![0, 1]
  have he₀_norm : ‖e₀‖ = 1 := by
    have hsq : ‖e₀‖ ^ 2 = 1 := by rw [EuclideanSpace.norm_sq_eq, Fin.sum_univ_two]; simp [e₀]
    simpa only [Real.sqrt_sq (norm_nonneg _), Real.sqrt_one] using congrArg Real.sqrt hsq
  have he₁_norm : ‖e₁‖ = 1 := by
    have hsq : ‖e₁‖ ^ 2 = 1 := by rw [EuclideanSpace.norm_sq_eq, Fin.sum_univ_two]; simp [e₁]
    simpa only [Real.sqrt_sq (norm_nonneg _), Real.sqrt_one] using congrArg Real.sqrt hsq
  have he₀₁_orth : inner ℝ e₀ e₁ = 0 := by rw [PiLp.inner_apply, Fin.sum_univ_two]; simp [e₀, e₁]
  have hgap_pos : 0 < (Real.sqrt 2)⁻¹ - (Real.sqrt 3)⁻¹ :=
    sub_pos.mpr (inv_strictAnti₀ (Real.sqrt_pos.mpr (by norm_num)) (Real.sqrt_lt_sqrt (by norm_num) (by norm_num)))
  let α : ℝ := M / ((Real.sqrt 2)⁻¹ - (Real.sqrt 3)⁻¹)
  have hα_pos : 0 < α := div_pos hM hgap_pos
  let w0 : EuclideanSpace ℝ (Fin 2) := α • e₀
  have hw0_norm : ‖w0‖ = α := by
    dsimp only [w0]; rw [norm_smul, Real.norm_eq_abs, abs_of_pos hα_pos, he₀_norm, mul_one]
  have hw0_ne : w0 ≠ 0 := fun h0 => by rw [h0, norm_zero] at hw0_norm; linarith
  have hw0_e₁ : inner ℝ w0 e₁ = 0 := by dsimp only [w0]; rw [real_inner_smul_left, he₀₁_orth, mul_zero]
  have hw0_unit : (‖w0‖⁻¹) • w0 = e₀ := by
    rw [hw0_norm]; dsimp only [w0]; rw [smul_smul, inv_mul_cancel₀ hα_pos.ne', one_smul]
  let score : EuclideanSpace ℝ (Fin 2) → ℝ := prenormRead 1 1 w0 0
  let δ₁ : EuclideanSpace ℝ (Fin 2) := s⁻¹ • e₀
  let δ₂ : EuclideanSpace ℝ (Fin 2) := s⁻¹ • e₁
  have hcurl_eq : scalarCurl (score ∘ (resBlock f)^[L]) 0 δ₁ δ₂ = -M := by
    have hmap : ∀ z : EuclideanSpace ℝ (Fin 2), ((resBlock f)^[L]) z = s • z := hiter L
    have hs_ne : s ≠ 0 := hs_pos.ne'
    have hstep : scalarCurl (score ∘ (resBlock f)^[L]) 0 δ₁ δ₂ = scalarCurl score 0 e₀ e₁ := by
      unfold scalarCurl vecCurl
      simp only [Function.comp_apply, hmap, smul_add, smul_zero, δ₁, δ₂, smul_smul,
        mul_inv_cancel₀ hs_ne, one_smul]
    rw [hstep, ← hw0_unit]
    have hpre := (prenorm_exact_twoFaceCurl_formula (D := 1) (eps := 1) (b := 0) (w := w0) (u := e₁)
      zero_lt_one zero_lt_one hw0_ne he₁_norm hw0_e₁).1
    rw [hpre, hw0_norm, show (1 : ℝ) + 1 / 1 = 2 by norm_num, show (1 : ℝ) + 2 / 1 = 3 by norm_num]
    dsimp only [α]
    rw [show (Real.sqrt 3)⁻¹ - (Real.sqrt 2)⁻¹ = -((Real.sqrt 2)⁻¹ - (Real.sqrt 3)⁻¹) by ring,
      mul_neg, div_mul_cancel₀ M hgap_pos.ne']
  have habs_curl : |scalarCurl (score ∘ (resBlock f)^[L]) 0 δ₁ δ₂| = M := by
    rw [hcurl_eq, abs_neg, abs_of_pos hM]
  refine ⟨f, score, 0, δ₁, δ₂, hLip, habs_curl.ge, ?_, ?_, ?_⟩
  · intro c w
    have hfl := slice_twoFaceCurl_global_affine_floors (score ∘ (resBlock f)^[L]) 0 δ₁ δ₂ c w
    dsimp only at hfl
    rw [← scalarCurl_eq_slice_twoFaceCurl, hcurl_eq, neg_sq, abs_neg, abs_of_pos hM] at hfl
    exact hfl
  · let eHomeo : EuclideanSpace ℝ (Fin 2) ≃ₜ EuclideanSpace ℝ (Fin 2) :=
      (resBlockIterateHomeomorph hK0 hK1 hLip L).symm
    have hpos_ne : {x : EuclideanSpace ℝ (Fin 2) | 0 < score x}.Nonempty := by
      refine ⟨e₀, ?_⟩
      change 0 < prenormRead 1 1 w0 0 e₀; unfold prenormRead normScale; rw [zero_add]
      have hpos_in : 0 < inner ℝ w0 e₀ := by
        dsimp only [w0]; rw [real_inner_smul_left, real_inner_self_eq_norm_sq, he₀_norm, one_pow, mul_one]
        exact hα_pos
      exact div_pos hpos_in (Real.sqrt_pos.mpr (by positivity))
    have hpc_base : IsPathConnected {x : EuclideanSpace ℝ (Fin 2) | 0 < score x} :=
      prenorm_strict_pos_isPathConnected zero_lt_one zero_lt_one hw0_ne hpos_ne
    have hset : {x : EuclideanSpace ℝ (Fin 2) | 0 < score (((resBlock f)^[L]) x)} =
        eHomeo '' {x : EuclideanSpace ℝ (Fin 2) | 0 < score x} := by
      ext x; simp only [Set.mem_setOf_eq, Set.mem_image]
      exact ⟨fun hx => ⟨((resBlock f)^[L]) x, hx, eHomeo.apply_symm_apply x⟩,
        fun ⟨z, hz, hzx⟩ => by subst hzx; rwa [show ((resBlock f)^[L]) (eHomeo z) = z from eHomeo.symm_apply_apply z]⟩
    rw [hset]; exact hpc_base.image eHomeo.continuous
  · let eHomeo : EuclideanSpace ℝ (Fin 2) ≃ₜ EuclideanSpace ℝ (Fin 2) :=
      (resBlockIterateHomeomorph hK0 hK1 hLip L).symm
    have hneg_ne : {x : EuclideanSpace ℝ (Fin 2) | score x < 0}.Nonempty := by
      refine ⟨-e₀, ?_⟩
      change prenormRead 1 1 w0 0 (-e₀) < 0; unfold prenormRead normScale; rw [zero_add, inner_neg_right]
      have hpos_in : 0 < inner ℝ w0 e₀ := by
        dsimp only [w0]; rw [real_inner_smul_left, real_inner_self_eq_norm_sq, he₀_norm, one_pow, mul_one]
        exact hα_pos
      exact div_neg_of_neg_of_pos (neg_lt_zero.mpr hpos_in) (Real.sqrt_pos.mpr (by positivity))
    have hpc_base : IsPathConnected {x : EuclideanSpace ℝ (Fin 2) | score x < 0} :=
      prenorm_strict_neg_isPathConnected zero_lt_one zero_lt_one hw0_ne hneg_ne
    have hset : {x : EuclideanSpace ℝ (Fin 2) | score (((resBlock f)^[L]) x) < 0} =
        eHomeo '' {x : EuclideanSpace ℝ (Fin 2) | score x < 0} := by
      ext x; simp only [Set.mem_setOf_eq, Set.mem_image]
      exact ⟨fun hx => ⟨((resBlock f)^[L]) x, hx, eHomeo.apply_symm_apply x⟩,
        fun ⟨z, hz, hzx⟩ => by subst hzx; rwa [show ((resBlock f)^[L]) (eHomeo z) = z from eHomeo.symm_apply_apply z]⟩
    rw [hset]; exact hpc_base.image eHomeo.continuous

end CurvedYetUnfoldedCorridor

end CompositionalCurvatureCancellation

/-! ## Section 6: Hidden Compositional Cancellation Ratio, Unmasking & Paired Co-Scaling Rescue -/

section HiddenCancellationUnmasking

section CancelRatioAndUnmasking

/-- Compositional 2-layer curl cancellation condition number `κ_curl(c₁, c₂) = (|c₁| + |c₂|) / |c₁ + c₂|`. -/
def curlCancelRatio (c₁ c₂ : ℝ) : ℝ :=
  (|c₁| + |c₂|) / |c₁ + c₂|

/-- Relative 2-face curl unmasking drift `|c_pert - c_clean| / |c_clean|`. -/
def curlRelDrift (c_clean c_pert : ℝ) : ℝ :=
  |c_pert - c_clean| / |c_clean|

/-- Two-component signed compositional curl fan `![c₁, c₂]`. -/
def twoLayerCancelFan (c₁ c₂ : ℝ) : Fin 2 → ℝ :=
  ![c₁, c₂]

theorem curlCancelRatio_comm (c₁ c₂ : ℝ) :
    curlCancelRatio c₁ c₂ = curlCancelRatio c₂ c₁ := by
  unfold curlCancelRatio; rw [add_comm |c₁|, add_comm c₁ c₂]

theorem curlCancelRatio_neg (c₁ c₂ : ℝ) :
    curlCancelRatio (-c₁) (-c₂) = curlCancelRatio c₁ c₂ := by
  unfold curlCancelRatio
  rw [abs_neg, abs_neg, show -c₁ + -c₂ = -(c₁ + c₂) by ring, abs_neg]

theorem curlCancelRatio_ge_one {c₁ c₂ : ℝ} (hne : c₁ + c₂ ≠ 0) :
    1 ≤ curlCancelRatio c₁ c₂ := by
  unfold curlCancelRatio; rw [one_le_div (abs_pos.mpr hne)]; exact abs_add_le c₁ c₂

theorem curlCancelRatio_eq_one_iff {c₁ c₂ : ℝ} (hne : c₁ + c₂ ≠ 0) :
    curlCancelRatio c₁ c₂ = 1 ↔ 0 ≤ c₁ * c₂ := by
  unfold curlCancelRatio; rw [div_eq_one_iff_eq (abs_pos.mpr hne).ne']
  constructor
  · intro heq
    have hsq : (|c₁| + |c₂|) ^ 2 = |c₁ + c₂| ^ 2 := by rw [heq]
    rw [sq_abs] at hsq
    have hmul : |c₁ * c₂| = c₁ * c₂ := by
      rw [abs_mul]; nlinarith [sq_abs c₁, sq_abs c₂]
    rw [← hmul]; exact abs_nonneg _
  · intro hnn
    have hmul : |c₁| * |c₂| = c₁ * c₂ := by rw [← abs_mul, abs_of_nonneg hnn]
    have hsq : (|c₁| + |c₂|) ^ 2 = |c₁ + c₂| ^ 2 := by
      rw [sq_abs]; nlinarith [sq_abs c₁, sq_abs c₂]
    have hsqrt := congrArg Real.sqrt hsq
    rwa [Real.sqrt_sq (add_nonneg (abs_nonneg _) (abs_nonneg _)), Real.sqrt_sq (abs_nonneg _)] at hsqrt

theorem curlCancelRatio_eq_controlFlip_kappa {c₁ c₂ : ℝ} (hpos : 0 < c₁ + c₂) :
    curlCancelRatio c₁ c₂ = kappa Finset.univ (twoLayerCancelFan c₁ c₂) ∧
    kappa Finset.univ (twoLayerCancelFan c₁ c₂) =
      2 * classShare Finset.univ (twoLayerCancelFan c₁ c₂) - 1 := by
  have hmargin : fanMargin Finset.univ (twoLayerCancelFan c₁ c₂) = c₁ + c₂ := by
    unfold fanMargin twoLayerCancelFan; rw [Fin.sum_univ_two]; simp
  have hgross : grossMass Finset.univ (twoLayerCancelFan c₁ c₂) = |c₁| + |c₂| := by
    unfold grossMass twoLayerCancelFan; rw [Fin.sum_univ_two]; simp
  refine ⟨?_, kappa_eq_two_classShare_sub_one (by rw [hmargin]; exact hpos.ne')⟩
  unfold curlCancelRatio kappa; rw [hmargin, hgross, abs_of_pos hpos]

theorem curlCancelRatio_signed_eq_controlFlip_kappa {c₁ c₂ : ℝ} (hne : c₁ + c₂ ≠ 0) :
    let s : ℝ := if 0 < c₁ + c₂ then 1 else -1
    0 < fanMargin Finset.univ (twoLayerCancelFan (s * c₁) (s * c₂)) ∧
    curlCancelRatio c₁ c₂ = kappa Finset.univ (twoLayerCancelFan (s * c₁) (s * c₂)) ∧
    curlCancelRatio c₁ c₂ = 2 * classShare Finset.univ (twoLayerCancelFan (s * c₁) (s * c₂)) - 1 := by
  intro s
  rcases lt_or_gt_of_ne hne with hneg | hpos
  · have hs : s = -1 := if_neg (not_lt.mpr hneg.le)
    have hpos' : 0 < s * c₁ + s * c₂ := by rw [hs]; linarith
    have hmargin : fanMargin Finset.univ (twoLayerCancelFan (s * c₁) (s * c₂)) = s * c₁ + s * c₂ := by
      unfold fanMargin twoLayerCancelFan; rw [Fin.sum_univ_two]; simp
    have hbr := curlCancelRatio_eq_controlFlip_kappa hpos'
    have hrat : curlCancelRatio c₁ c₂ = curlCancelRatio (s * c₁) (s * c₂) := by
      rw [hs, neg_one_mul, neg_one_mul, curlCancelRatio_neg]
    exact ⟨by rw [hmargin]; exact hpos', by rw [hrat, hbr.1], by rw [hrat, hbr.1, hbr.2]⟩
  · have hs : s = 1 := if_pos hpos
    have hpos' : 0 < s * c₁ + s * c₂ := by rw [hs]; linarith
    have hmargin : fanMargin Finset.univ (twoLayerCancelFan (s * c₁) (s * c₂)) = s * c₁ + s * c₂ := by
      unfold fanMargin twoLayerCancelFan; rw [Fin.sum_univ_two]; simp
    have hbr := curlCancelRatio_eq_controlFlip_kappa hpos'
    have hrat : curlCancelRatio c₁ c₂ = curlCancelRatio (s * c₁) (s * c₂) := by
      rw [hs, one_mul, one_mul]
    exact ⟨by rw [hmargin]; exact hpos', by rw [hrat, hbr.1], by rw [hrat, hbr.1, hbr.2]⟩

theorem independent_layer1_unmasking_exact (c₁ c₂ ε : ℝ) :
    curlRelDrift (c₁ + c₂) ((1 - ε) * c₁ + c₂) = |ε| * (|c₁| / |c₁ + c₂|) := by
  unfold curlRelDrift
  rw [show ((1 - ε) * c₁ + c₂) - (c₁ + c₂) = -(ε * c₁) by ring, abs_neg, abs_mul, mul_div_assoc]

theorem independent_layer2_unmasking_exact (c₁ c₂ ε : ℝ) :
    curlRelDrift (c₁ + c₂) (c₁ + (1 - ε) * c₂) = |ε| * (|c₂| / |c₁ + c₂|) := by
  unfold curlRelDrift
  rw [show (c₁ + (1 - ε) * c₂) - (c₁ + c₂) = -(ε * c₂) by ring, abs_neg, abs_mul, mul_div_assoc]

theorem max_layer_sensitivity_ge_half_kappa {c₁ c₂ : ℝ} (hne : c₁ + c₂ ≠ 0) :
    curlCancelRatio c₁ c₂ / 2 ≤ max (|c₁| / |c₁ + c₂|) (|c₂| / |c₁ + c₂|) := by
  unfold curlCancelRatio
  have hpos : 0 < |c₁ + c₂| := abs_pos.mpr hne
  have hsum : (|c₁| + |c₂|) / |c₁ + c₂| / 2 = (|c₁| / |c₁ + c₂| + |c₂| / |c₁ + c₂|) / 2 := by
    field_simp [hpos.ne']
  rw [hsum]; linarith [le_max_left (|c₁| / |c₁ + c₂|) (|c₂| / |c₁ + c₂|),
    le_max_right (|c₁| / |c₁ + c₂|) (|c₂| / |c₁ + c₂|)]

/-- **Exact Opposite-Sign Max & Min Layer Sensitivity Law (`(κ_curl ± 1) / 2`).** -/
theorem opposite_sign_layer_sensitivities_exact {c₁ c₂ : ℝ}
    (hne : c₁ + c₂ ≠ 0) (hopp : c₁ * c₂ ≤ 0) :
    max (|c₁| / |c₁ + c₂|) (|c₂| / |c₁ + c₂|) = (curlCancelRatio c₁ c₂ + 1) / 2 ∧
    min (|c₁| / |c₁ + c₂|) (|c₂| / |c₁ + c₂|) = (curlCancelRatio c₁ c₂ - 1) / 2 ∧
    (∀ ε : ℝ, |ε| * ((curlCancelRatio c₁ c₂ - 1) / 2) ≤
        curlRelDrift (c₁ + c₂) ((1 - ε) * c₁ + c₂) ∧
      |ε| * ((curlCancelRatio c₁ c₂ - 1) / 2) ≤
        curlRelDrift (c₁ + c₂) (c₁ + (1 - ε) * c₂) ∧
      max (curlRelDrift (c₁ + c₂) ((1 - ε) * c₁ + c₂))
          (curlRelDrift (c₁ + c₂) (c₁ + (1 - ε) * c₂)) =
        |ε| * ((curlCancelRatio c₁ c₂ + 1) / 2)) := by
  have hpos : 0 < |c₁ + c₂| := abs_pos.mpr hne
  have hdiff : |(|c₁| - |c₂|)| = |c₁ + c₂| := by
    have hmul : |c₁| * |c₂| = -(c₁ * c₂) := by rw [← abs_mul, abs_of_nonpos hopp]
    have hsq : |(|c₁| - |c₂|)| ^ 2 = |c₁ + c₂| ^ 2 := by
      rw [sq_abs, sq_abs]; nlinarith [sq_abs c₁, sq_abs c₂]
    have hsqrt := congrArg Real.sqrt hsq
    rwa [Real.sqrt_sq (abs_nonneg _), Real.sqrt_sq (abs_nonneg _)] at hsqrt
  have hmax_abs : max |c₁| |c₂| = (|c₁| + |c₂| + |c₁ + c₂|) / 2 := by
    rw [← hdiff, max_def]; split_ifs with hle
    · rw [abs_of_nonpos (sub_nonpos.mpr hle)]; ring
    · rw [abs_of_nonneg (sub_nonneg.mpr (le_of_not_ge hle))]; ring
  have hmin_abs : min |c₁| |c₂| = (|c₁| + |c₂| - |c₁ + c₂|) / 2 := by
    rw [← hdiff, min_def]; split_ifs with hle
    · rw [abs_of_nonpos (sub_nonpos.mpr hle)]; ring
    · rw [abs_of_nonneg (sub_nonneg.mpr (le_of_not_ge hle))]; ring
  have hmax : max (|c₁| / |c₁ + c₂|) (|c₂| / |c₁ + c₂|) = (curlCancelRatio c₁ c₂ + 1) / 2 := by
    have hdiv : max (|c₁| / |c₁ + c₂|) (|c₂| / |c₁ + c₂|) = max |c₁| |c₂| / |c₁ + c₂| := by
      rcases le_total |c₁| |c₂| with hle | hle
      · rw [max_eq_right hle, max_eq_right (div_le_div_of_nonneg_right hle hpos.le)]
      · rw [max_eq_left hle, max_eq_left (div_le_div_of_nonneg_right hle hpos.le)]
    rw [hdiv, hmax_abs]; unfold curlCancelRatio; field_simp [hpos.ne']
  have hmin : min (|c₁| / |c₁ + c₂|) (|c₂| / |c₁ + c₂|) = (curlCancelRatio c₁ c₂ - 1) / 2 := by
    have hdiv : min (|c₁| / |c₁ + c₂|) (|c₂| / |c₁ + c₂|) = min |c₁| |c₂| / |c₁ + c₂| := by
      rcases le_total |c₁| |c₂| with hle | hle
      · rw [min_eq_left hle, min_eq_left (div_le_div_of_nonneg_right hle hpos.le)]
      · rw [min_eq_right hle, min_eq_right (div_le_div_of_nonneg_right hle hpos.le)]
    rw [hdiv, hmin_abs]; unfold curlCancelRatio; field_simp [hpos.ne']
  refine ⟨hmax, hmin, fun ε => ?_⟩
  rw [independent_layer1_unmasking_exact, independent_layer2_unmasking_exact]
  exact ⟨by rw [← hmin]; exact mul_le_mul_of_nonneg_left (min_le_left _ _) (abs_nonneg ε),
    by rw [← hmin]; exact mul_le_mul_of_nonneg_left (min_le_right _ _) (abs_nonneg ε),
    by rw [← mul_max_of_nonneg _ _ (abs_nonneg ε), hmax]⟩

theorem unmasking_sign_flip_iff (c₁ c₂ ε : ℝ) :
    (c₁ + c₂) * ((1 - ε) * c₁ + c₂) < 0 ↔ (c₁ + c₂) ^ 2 < ε * c₁ * (c₁ + c₂) := by
  rw [show (c₁ + c₂) * ((1 - ε) * c₁ + c₂) = (c₁ + c₂) ^ 2 - ε * c₁ * (c₁ + c₂) by ring, sub_lt_zero]

theorem residual_twoLayer_curl_unmasking_exact
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (r₁ : E → E) (r₂ : E → ℝ) (c : ℝ) (w x₀ δ₁ δ₂ : E) (ε : ℝ) :
    let g : E → ℝ := fun y => c + inner ℝ w y + r₂ y
    let c₁ : ℝ := inner ℝ w (vecCurl r₁ x₀ δ₁ δ₂)
    let c₂ : ℝ := scalarCurl (r₂ ∘ resBlock r₁) x₀ δ₁ δ₂
    curlRelDrift (scalarCurl (g ∘ resBlock r₁) x₀ δ₁ δ₂) ((1 - ε) * c₁ + c₂) =
      |ε| * (|c₁| / |scalarCurl (g ∘ resBlock r₁) x₀ δ₁ δ₂|) := by
  intro g c₁ c₂
  rw [residual_twoLayer_curl_decomposition r₁ r₂ c w x₀ δ₁ δ₂]
  exact independent_layer1_unmasking_exact c₁ c₂ ε

/-- **Sharp IEEE-754 Higham Rounding Compositional Curl Sign-Flip Characterization (`γ * κ_curl < 1`).** -/
theorem float_rounding_curl_flip_sharp_iff {c₁ c₂ γ : ℝ}
    (hpos : 0 < c₁ + c₂) (hγ : 0 ≤ γ) :
    ((∀ flCurl : ℝ, HighamSumBound Finset.univ (twoLayerCancelFan c₁ c₂) γ flCurl → 0 < flCurl) ↔
      γ * curlCancelRatio c₁ c₂ < 1) ∧
    (∀ {u v : ℝ}, 0 ≤ u → u < 1 →
      highamGamma 1 u * curlCancelRatio c₁ c₂ < 1 →
      RoundedEval u (.add (.leaf c₁) (.leaf c₂)) v → 0 < v) := by
  have hmargin : fanMargin Finset.univ (twoLayerCancelFan c₁ c₂) = c₁ + c₂ := by
    unfold fanMargin twoLayerCancelFan; rw [Fin.sum_univ_two]; simp
  have hgross : grossMass Finset.univ (twoLayerCancelFan c₁ c₂) = |c₁| + |c₂| := by
    unfold grossMass twoLayerCancelFan; rw [Fin.sum_univ_two]; simp
  have hM : 0 < fanMargin Finset.univ (twoLayerCancelFan c₁ c₂) := by rwa [hmargin]
  have hbr := curlCancelRatio_eq_controlFlip_kappa hpos
  have hcs : curlCancelRatio c₁ c₂ = 2 * classShare Finset.univ (twoLayerCancelFan c₁ c₂) - 1 :=
    hbr.1.trans hbr.2
  refine ⟨by rw [hcs]; exact rounding_only_sharp_iff hM hγ, fun hu hu1 hcond heval => ?_⟩
  have hdepth : (SumTree.add (.leaf c₁) (.leaf c₂)).depth = 1 := rfl
  have hexact : (SumTree.add (.leaf c₁) (.leaf c₂)).exactSum =
      fanMargin Finset.univ (twoLayerCancelFan c₁ c₂) := by rw [hmargin]; rfl
  have habs : (SumTree.add (.leaf c₁) (.leaf c₂)).absSum =
      grossMass Finset.univ (twoLayerCancelFan c₁ c₂) := by rw [hgross]; rfl
  rw [hcs] at hcond
  exact tree_rounding_safe_margin hu (by simpa [hdepth] using hu1) hexact habs hM
    (by simpa [hdepth] using hcond) heval

end CancelRatioAndUnmasking

section CleanForwardEquivFragility

theorem clean_forward_equiv_decisionCell_eq {X Y L : Type*}
    (F₁ F₂ : X → Y) (heq : ∀ x : X, F₁ x = F₂ x) (D : Y → L) (y : L) :
    DecisionCell (D ∘ F₁) y = DecisionCell (D ∘ F₂) y := by
  ext x; simp only [DecisionCell, Set.mem_setOf_eq, Function.comp_apply, heq x]

/-- **Clean Forward Equivalence vs. Arbitrary Perturbation Fragility:**
two clean-identical 2-layer residual networks on `ℝ³` where Network A has zero drift while
Network B has `κ_curl = 2 M + 1 ≥ M` and relative curl unmasking `M * |ε|`. -/
theorem clean_forward_equiv_arbitrary_fragility {δ₀ M : ℝ} (hδ₀ : 0 < δ₀) (hM : 0 < M) :
    ∃ (rA rB : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3))
      (gA gB : EuclideanSpace ℝ (Fin 3) → ℝ)
      (e₀ e₁ : EuclideanSpace ℝ (Fin 3)),
      (∀ x : EuclideanSpace ℝ (Fin 3), (gA ∘ resBlock rA) x = (gB ∘ resBlock rB) x) ∧
      (∀ (L : Type) (D : ℝ → L) (y : L),
        DecisionCell (D ∘ (gA ∘ resBlock rA)) y = DecisionCell (D ∘ (gB ∘ resBlock rB)) y) ∧
      scalarCurl (gA ∘ resBlock rA) 0 e₀ e₁ = δ₀ ∧
      scalarCurl (gB ∘ resBlock rB) 0 e₀ e₁ = δ₀ ∧
      M ≤ curlCancelRatio (-(M * δ₀)) (δ₀ + M * δ₀) ∧
      (∀ ε : ℝ,
        scalarCurl (gA ∘ resBlock (fun x => (1 - ε) • rA x)) 0 e₀ e₁ = δ₀ ∧
        curlRelDrift δ₀ (scalarCurl (gA ∘ resBlock (fun x => (1 - ε) • rA x)) 0 e₀ e₁) = 0) ∧
      (∀ ε : ℝ,
        scalarCurl (gB ∘ resBlock (fun x => (1 - ε) • rB x)) 0 e₀ e₁ = δ₀ + ε * (M * δ₀) ∧
        curlRelDrift δ₀ (scalarCurl (gB ∘ resBlock (fun x => (1 - ε) • rB x)) 0 e₀ e₁) =
          M * |ε| ∧
        ∀ x : EuclideanSpace ℝ (Fin 3),
          |(gB ∘ resBlock (fun z => (1 - ε) • rB z)) x - (gB ∘ resBlock rB) x| =
            |ε| * M * δ₀ * |x.ofLp 0 * x.ofLp 1|) := by
  let C : ℝ := M * δ₀
  let rA : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3) := fun _ => 0
  let gA : EuclideanSpace ℝ (Fin 3) → ℝ := fun y => y.ofLp 2 + δ₀ * y.ofLp 0 * y.ofLp 1
  let rB : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3) :=
    fun x => WithLp.toLp 2 ![0, 0, -(C * x.ofLp 0 * x.ofLp 1)]
  let gB : EuclideanSpace ℝ (Fin 3) → ℝ := fun y => y.ofLp 2 + (δ₀ + C) * y.ofLp 0 * y.ofLp 1
  let e₀ : EuclideanSpace ℝ (Fin 3) := WithLp.toLp 2 ![1, 0, 0]
  let e₁ : EuclideanSpace ℝ (Fin 3) := WithLp.toLp 2 ![0, 1, 0]
  have hfA : ∀ x : EuclideanSpace ℝ (Fin 3),
      (gA ∘ resBlock rA) x = x.ofLp 2 + δ₀ * x.ofLp 0 * x.ofLp 1 := fun x => by
    simp only [Function.comp_apply, gA, resBlock, rA, add_zero]
  have hfB : ∀ x : EuclideanSpace ℝ (Fin 3),
      (gB ∘ resBlock rB) x = x.ofLp 2 + δ₀ * x.ofLp 0 * x.ofLp 1 := fun x => by
    simp only [Function.comp_apply, gB, resBlock, rB, WithLp.ofLp_add, Pi.add_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.head_cons, Matrix.tail_cons]; ring
  have hclean : ∀ x : EuclideanSpace ℝ (Fin 3), (gA ∘ resBlock rA) x = (gB ∘ resBlock rB) x :=
    fun x => (hfA x).trans (hfB x).symm
  have hcurlA : scalarCurl (gA ∘ resBlock rA) 0 e₀ e₁ = δ₀ := by
    unfold scalarCurl vecCurl
    simp only [hfA, e₀, e₁, WithLp.ofLp_add, WithLp.ofLp_zero, Pi.add_apply, Pi.zero_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.head_cons, Matrix.tail_cons]; ring
  have hcurlB : scalarCurl (gB ∘ resBlock rB) 0 e₀ e₁ = δ₀ := by
    rw [show gB ∘ resBlock rB = gA ∘ resBlock rA from funext fun x => (hclean x).symm, hcurlA]
  have hkap : M ≤ curlCancelRatio (-(M * δ₀)) (δ₀ + M * δ₀) := by
    unfold curlCancelRatio
    have hCpos : 0 < M * δ₀ := mul_pos hM hδ₀
    rw [show -(M * δ₀) + (δ₀ + M * δ₀) = δ₀ by ring, abs_neg, abs_of_pos hCpos,
      abs_of_pos (by linarith : 0 < δ₀ + M * δ₀), abs_of_pos hδ₀,
      show (M * δ₀ + (δ₀ + M * δ₀)) / δ₀ = 2 * M + 1 by field_simp [hδ₀.ne']; ring]
    linarith
  refine ⟨rA, rB, gA, gB, e₀, e₁, hclean,
    fun L D y => clean_forward_equiv_decisionCell_eq _ _ hclean D y,
    hcurlA, hcurlB, hkap, ?_, ?_⟩
  · intro ε
    have hfun : (gA ∘ resBlock (fun x => (1 - ε) • rA x)) = (gA ∘ resBlock rA) :=
      funext fun x => by simp only [Function.comp_apply, resBlock, rA, smul_zero]
    rw [hfun, hcurlA]; refine ⟨rfl, ?_⟩; unfold curlRelDrift; simp
  · intro ε
    have hfBε : ∀ x : EuclideanSpace ℝ (Fin 3),
        (gB ∘ resBlock (fun z => (1 - ε) • rB z)) x =
          x.ofLp 2 + (δ₀ + ε * C) * x.ofLp 0 * x.ofLp 1 := fun x => by
      simp only [Function.comp_apply, gB, resBlock, rB, WithLp.ofLp_add, WithLp.ofLp_smul,
        Pi.add_apply, Pi.smul_apply, smul_eq_mul, Matrix.cons_val_zero, Matrix.cons_val_one,
        Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons]; ring
    have hcurlBε : scalarCurl (gB ∘ resBlock (fun x => (1 - ε) • rB x)) 0 e₀ e₁ = δ₀ + ε * C := by
      unfold scalarCurl vecCurl
      simp only [hfBε, e₀, e₁, WithLp.ofLp_add, WithLp.ofLp_zero, Pi.add_apply, Pi.zero_apply,
        Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
        Matrix.head_cons, Matrix.tail_cons]; ring
    refine ⟨hcurlBε, ?_, ?_⟩
    · rw [hcurlBε]; unfold curlRelDrift
      rw [show δ₀ + ε * C - δ₀ = ε * (M * δ₀) by dsimp only [C]; ring,
        abs_mul, abs_mul, abs_of_pos hM, abs_of_pos hδ₀]
      field_simp [hδ₀.ne']
    · intro x; rw [hfBε x, hfB x]
      rw [show x.ofLp 2 + (δ₀ + ε * C) * x.ofLp 0 * x.ofLp 1 -
          (x.ofLp 2 + δ₀ * x.ofLp 0 * x.ofLp 1) = ε * M * δ₀ * (x.ofLp 0 * x.ofLp 1) by dsimp only [C]; ring,
        abs_mul, abs_mul, abs_mul, abs_of_pos hM, abs_of_pos hδ₀]

theorem clean_forward_equiv_arbitrary_decision_flip {δ₀ ε : ℝ} (hδ₀ : 0 < δ₀) (hε : 0 < ε) :
    ∃ (rA rB : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3))
      (gA gB : EuclideanSpace ℝ (Fin 3) → ℝ)
      (xStar : EuclideanSpace ℝ (Fin 3)),
      (∀ x : EuclideanSpace ℝ (Fin 3), (gA ∘ resBlock rA) x = (gB ∘ resBlock rB) x) ∧
      (gA ∘ resBlock rA) xStar = δ₀ ∧
      (gB ∘ resBlock rB) xStar = δ₀ ∧
      0 < (gA ∘ resBlock (fun z => (1 + ε) • rA z)) xStar ∧
      (gB ∘ resBlock (fun z => (1 + ε) • rB z)) xStar < 0 := by
  let C : ℝ := 2 * δ₀ / ε
  let rA : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3) := fun _ => 0
  let gA : EuclideanSpace ℝ (Fin 3) → ℝ := fun y => y.ofLp 2 + δ₀ * y.ofLp 0 * y.ofLp 1
  let rB : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3) :=
    fun x => WithLp.toLp 2 ![0, 0, -(C * x.ofLp 0 * x.ofLp 1)]
  let gB : EuclideanSpace ℝ (Fin 3) → ℝ := fun y => y.ofLp 2 + (δ₀ + C) * y.ofLp 0 * y.ofLp 1
  let xStar : EuclideanSpace ℝ (Fin 3) := WithLp.toLp 2 ![1, 1, 0]
  have hfA : ∀ x : EuclideanSpace ℝ (Fin 3),
      (gA ∘ resBlock rA) x = x.ofLp 2 + δ₀ * x.ofLp 0 * x.ofLp 1 := fun x => by
    simp only [Function.comp_apply, gA, resBlock, rA, add_zero]
  have hfB : ∀ x : EuclideanSpace ℝ (Fin 3),
      (gB ∘ resBlock rB) x = x.ofLp 2 + δ₀ * x.ofLp 0 * x.ofLp 1 := fun x => by
    simp only [Function.comp_apply, gB, resBlock, rB, WithLp.ofLp_add, Pi.add_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.head_cons, Matrix.tail_cons]; ring
  refine ⟨rA, rB, gA, gB, xStar, fun x => (hfA x).trans (hfB x).symm, ?_, ?_, ?_, ?_⟩
  · rw [hfA]; simp only [xStar, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.head_cons, Matrix.tail_cons]; ring
  · rw [hfB]; simp only [xStar, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.head_cons, Matrix.tail_cons]; ring
  · simp only [Function.comp_apply, gA, resBlock, rA, smul_zero, add_zero, xStar,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.head_cons, Matrix.tail_cons]; linarith
  · simp only [Function.comp_apply, gB, resBlock, rB, WithLp.ofLp_add, WithLp.ofLp_smul,
      Pi.add_apply, Pi.smul_apply, smul_eq_mul, xStar, Matrix.cons_val_zero, Matrix.cons_val_one,
      Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons]
    have hεC : ε * C = 2 * δ₀ := by dsimp only [C]; field_simp [hε.ne']
    linarith

theorem unmasked_clean_linear_affine_floors (C : ℝ) :
    ∃ (r₁ : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3))
      (g : EuclideanSpace ℝ (Fin 3) → ℝ)
      (e₀ e₁ : EuclideanSpace ℝ (Fin 3)),
      (∀ x : EuclideanSpace ℝ (Fin 3), (g ∘ resBlock r₁) x = x.ofLp 2) ∧
      (∀ x₀ : EuclideanSpace ℝ (Fin 3), scalarCurl (g ∘ resBlock r₁) x₀ e₀ e₁ = 0) ∧
      (∀ (ε : ℝ),
        scalarCurl (g ∘ resBlock (fun x => (1 - ε) • r₁ x)) 0 e₀ e₁ = ε * C ∧
        ∀ (c : ℝ) (w : EuclideanSpace ℝ (Fin 3)),
          let fε := g ∘ resBlock (fun x => (1 - ε) • r₁ x)
          let emb := sliceParallelogram 0 e₀ e₁
          (ε * C) ^ 2 / 4 ≤
            (fε (emb ∅) - (c + inner ℝ w (emb ∅))) ^ 2 +
            (fε (emb {1}) - (c + inner ℝ w (emb {1}))) ^ 2 +
            (fε (emb {0}) - (c + inner ℝ w (emb {0}))) ^ 2 +
            (fε (emb {0, 1}) - (c + inner ℝ w (emb {0, 1}))) ^ 2 ∧
          ∃ U ∈ ({∅, {1}, {0}, {0, 1}} : Finset (Finset (Fin 2))),
            |ε * C| / 4 ≤ |fε (emb U) - (c + inner ℝ w (emb U))|) := by
  let r₁ : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3) :=
    fun x => WithLp.toLp 2 ![0, 0, -(C * x.ofLp 0 * x.ofLp 1)]
  let g : EuclideanSpace ℝ (Fin 3) → ℝ := fun y => y.ofLp 2 + C * y.ofLp 0 * y.ofLp 1
  let e₀ : EuclideanSpace ℝ (Fin 3) := WithLp.toLp 2 ![1, 0, 0]
  let e₁ : EuclideanSpace ℝ (Fin 3) := WithLp.toLp 2 ![0, 1, 0]
  have hw := two_layer_nonlinear_residual_exact_cancellation_witness C
  refine ⟨r₁, g, e₀, e₁, hw.2.2.1, hw.2.2.2, fun ε => ?_⟩
  have hfε : ∀ x : EuclideanSpace ℝ (Fin 3),
      (g ∘ resBlock (fun z => (1 - ε) • r₁ z)) x = x.ofLp 2 + (ε * C) * x.ofLp 0 * x.ofLp 1 := fun x => by
    simp only [Function.comp_apply, g, resBlock, r₁, WithLp.ofLp_add, WithLp.ofLp_smul,
      Pi.add_apply, Pi.smul_apply, smul_eq_mul, Matrix.cons_val_zero, Matrix.cons_val_one,
      Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons]; ring
  have hcurl : scalarCurl (g ∘ resBlock (fun x => (1 - ε) • r₁ x)) 0 e₀ e₁ = ε * C := by
    unfold scalarCurl vecCurl
    simp only [hfε, e₀, e₁, WithLp.ofLp_add, WithLp.ofLp_zero, Pi.add_apply, Pi.zero_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.head_cons, Matrix.tail_cons]; ring
  refine ⟨hcurl, fun c w => ?_⟩
  have hfl := slice_twoFaceCurl_global_affine_floors (g ∘ resBlock (fun x => (1 - ε) • r₁ x)) 0 e₀ e₁ c w
  dsimp only at hfl; rw [← scalarCurl_eq_slice_twoFaceCurl, hcurl] at hfl; exact hfl

end CleanForwardEquivFragility

section PairedCoscalingRescue

theorem curl_perturbation_common_diff_identity (c₁ c₂ ε₁ ε₂ : ℝ) :
    ((1 - ε₁) * c₁ + (1 - ε₂) * c₂) - (c₁ + c₂) =
      -((ε₁ + ε₂) / 2) * (c₁ + c₂) - ((ε₁ - ε₂) / 2) * (c₁ - c₂) := by ring

theorem curl_perturbation_common_diff_bound {c₁ c₂ : ℝ} (hne : c₁ + c₂ ≠ 0) (ε₁ ε₂ : ℝ) :
    curlRelDrift (c₁ + c₂) ((1 - ε₁) * c₁ + (1 - ε₂) * c₂) ≤
      |ε₁ + ε₂| / 2 + |ε₁ - ε₂| / 2 * curlCancelRatio c₁ c₂ := by
  have hpos : 0 < |c₁ + c₂| := abs_pos.mpr hne
  unfold curlRelDrift curlCancelRatio
  rw [curl_perturbation_common_diff_identity]
  have htri : |-((ε₁ + ε₂) / 2) * (c₁ + c₂) - ((ε₁ - ε₂) / 2) * (c₁ - c₂)| ≤
      |((ε₁ + ε₂) / 2) * (c₁ + c₂)| + |((ε₁ - ε₂) / 2) * (c₁ - c₂)| := by
    simpa only [neg_mul, abs_neg] using
      abs_sub (-((ε₁ + ε₂) / 2) * (c₁ + c₂)) (((ε₁ - ε₂) / 2) * (c₁ - c₂))
  have hterm1 : |((ε₁ + ε₂) / 2) * (c₁ + c₂)| = |ε₁ + ε₂| / 2 * |c₁ + c₂| := by
    rw [abs_mul, abs_div, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
  have hterm2 : |((ε₁ - ε₂) / 2) * (c₁ - c₂)| ≤ |ε₁ - ε₂| / 2 * (|c₁| + |c₂|) := by
    rw [abs_mul, abs_div, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
    exact mul_le_mul_of_nonneg_left (abs_sub c₁ c₂) (div_nonneg (abs_nonneg _) (by norm_num))
  rw [div_le_iff₀ hpos]
  have hrhs : (|ε₁ + ε₂| / 2 + |ε₁ - ε₂| / 2 * ((|c₁| + |c₂|) / |c₁ + c₂|)) * |c₁ + c₂| =
      |ε₁ + ε₂| / 2 * |c₁ + c₂| + |ε₁ - ε₂| / 2 * (|c₁| + |c₂|) := by field_simp [hpos.ne']
  linarith

theorem curl_perturbation_pure_diff_exact {c₁ c₂ : ℝ} (hopp : c₁ * c₂ ≤ 0) (ε : ℝ) :
    curlRelDrift (c₁ + c₂) ((1 - ε) * c₁ + (1 + ε) * c₂) = |ε| * curlCancelRatio c₁ c₂ := by
  have hdiff : |c₁ - c₂| = |c₁| + |c₂| := by
    have hmul : |c₁| * |c₂| = -(c₁ * c₂) := by rw [← abs_mul, abs_of_nonpos hopp]
    have hsq : |c₁ - c₂| ^ 2 = (|c₁| + |c₂|) ^ 2 := by rw [sq_abs]; nlinarith [sq_abs c₁, sq_abs c₂]
    have hsqrt := congrArg Real.sqrt hsq
    rwa [Real.sqrt_sq (abs_nonneg _), Real.sqrt_sq (add_nonneg (abs_nonneg _) (abs_nonneg _))] at hsqrt
  unfold curlRelDrift curlCancelRatio
  rw [show ((1 - ε) * c₁ + (1 + ε) * c₂) - (c₁ + c₂) = -(ε * (c₁ - c₂)) by ring,
    abs_neg, abs_mul, hdiff, mul_div_assoc]

/-- **Paired Co-Scaling Rescue Theorem (`ε₁ = ε₂ = ε`):**
locks relative curl drift to `|ε|` identically and preserves sign for every `ε < 1`. -/
theorem paired_coscaling_rescue {c₁ c₂ : ℝ} (hne : c₁ + c₂ ≠ 0) (ε : ℝ) :
    curlRelDrift (c₁ + c₂) ((1 - ε) * c₁ + (1 - ε) * c₂) = |ε| ∧
    (ε < 1 → 0 < ((1 - ε) * c₁ + (1 - ε) * c₂) * (c₁ + c₂)) := by
  have hpos : 0 < |c₁ + c₂| := abs_pos.mpr hne
  refine ⟨?_, fun hlt => ?_⟩
  · unfold curlRelDrift
    rw [show ((1 - ε) * c₁ + (1 - ε) * c₂) - (c₁ + c₂) = -(ε * (c₁ + c₂)) by ring,
      abs_neg, abs_mul, mul_div_cancel_right₀ _ hpos.ne']
  · rw [show ((1 - ε) * c₁ + (1 - ε) * c₂) * (c₁ + c₂) = (1 - ε) * (c₁ + c₂) ^ 2 by ring]
    exact mul_pos (sub_pos.mpr hlt) (sq_pos_of_ne_zero hne)

theorem independent_vs_coscaling_amplification_gap {c₁ c₂ ε : ℝ}
    (hne : c₁ + c₂ ≠ 0) (hopp : c₁ * c₂ ≤ 0) (hε : ε ≠ 0) :
    let d_coscale := curlRelDrift (c₁ + c₂) ((1 - ε) * c₁ + (1 - ε) * c₂)
    let d_ind1 := curlRelDrift (c₁ + c₂) ((1 - ε) * c₁ + c₂)
    let d_ind2 := curlRelDrift (c₁ + c₂) (c₁ + (1 - ε) * c₂)
    d_ind1 / d_coscale = |c₁| / |c₁ + c₂| ∧
    d_ind2 / d_coscale = |c₂| / |c₁ + c₂| ∧
    min (d_ind1 / d_coscale) (d_ind2 / d_coscale) = (curlCancelRatio c₁ c₂ - 1) / 2 ∧
    max (d_ind1 / d_coscale) (d_ind2 / d_coscale) = (curlCancelRatio c₁ c₂ + 1) / 2 := by
  intro d_coscale d_ind1 d_ind2
  have hcos : d_coscale = |ε| := (paired_coscaling_rescue hne ε).1
  have h1 : d_ind1 = |ε| * (|c₁| / |c₁ + c₂|) := independent_layer1_unmasking_exact c₁ c₂ ε
  have h2 : d_ind2 = |ε| * (|c₂| / |c₁ + c₂|) := independent_layer2_unmasking_exact c₁ c₂ ε
  have hεpos : |ε| ≠ 0 := (abs_pos.mpr hε).ne'
  have hr1 : d_ind1 / d_coscale = |c₁| / |c₁ + c₂| := by rw [h1, hcos, mul_div_cancel_left₀ _ hεpos]
  have hr2 : d_ind2 / d_coscale = |c₂| / |c₁ + c₂| := by rw [h2, hcos, mul_div_cancel_left₀ _ hεpos]
  have hopp_ex := opposite_sign_layer_sensitivities_exact hne hopp
  exact ⟨hr1, hr2, by rw [hr1, hr2, hopp_ex.2.1], by rw [hr1, hr2, hopp_ex.1]⟩

/-- **Explicit 2-Layer Neural Architecture Paired Co-Scaling Rescue Witness (`|ε| (C / δ₀) → |ε|`).** -/
theorem two_layer_coscaling_rescue_witness {δ₀ C : ℝ} (hδ₀ : 0 < δ₀) (hC : 0 < C) :
    let rB : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3) :=
      fun x => WithLp.toLp 2 ![0, 0, -(C * x.ofLp 0 * x.ofLp 1)]
    let gB : EuclideanSpace ℝ (Fin 3) → ℝ := fun y => y.ofLp 2 + (δ₀ + C) * y.ofLp 0 * y.ofLp 1
    let gB_coscale : ℝ → EuclideanSpace ℝ (Fin 3) → ℝ :=
      fun ε y => y.ofLp 2 + (1 - ε) * (δ₀ + C) * y.ofLp 0 * y.ofLp 1
    let e₀ : EuclideanSpace ℝ (Fin 3) := WithLp.toLp 2 ![1, 0, 0]
    let e₁ : EuclideanSpace ℝ (Fin 3) := WithLp.toLp 2 ![0, 1, 0]
    scalarCurl (gB ∘ resBlock rB) 0 e₀ e₁ = δ₀ ∧
    (∀ ε : ℝ,
      curlRelDrift δ₀ (scalarCurl (gB ∘ resBlock (fun x => (1 - ε) • rB x)) 0 e₀ e₁) =
        |ε| * (C / δ₀) ∧
      curlRelDrift δ₀ (scalarCurl (gB_coscale ε ∘ resBlock (fun x => (1 - ε) • rB x)) 0 e₀ e₁) =
        |ε| ∧
      (ε < 1 → 0 < scalarCurl (gB_coscale ε ∘ resBlock (fun x => (1 - ε) • rB x)) 0 e₀ e₁)) := by
  intro rB gB gB_coscale e₀ e₁
  have hf_clean : ∀ x : EuclideanSpace ℝ (Fin 3),
      (gB ∘ resBlock rB) x = x.ofLp 2 + δ₀ * x.ofLp 0 * x.ofLp 1 := fun x => by
    simp only [Function.comp_apply, gB, resBlock, rB, WithLp.ofLp_add, Pi.add_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.head_cons, Matrix.tail_cons]; ring
  have hcurl_clean : scalarCurl (gB ∘ resBlock rB) 0 e₀ e₁ = δ₀ := by
    unfold scalarCurl vecCurl
    simp only [hf_clean, e₀, e₁, WithLp.ofLp_add, WithLp.ofLp_zero, Pi.add_apply, Pi.zero_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.head_cons, Matrix.tail_cons]; ring
  refine ⟨hcurl_clean, fun ε => ?_⟩
  have hf_ind : ∀ x : EuclideanSpace ℝ (Fin 3),
      (gB ∘ resBlock (fun z => (1 - ε) • rB z)) x =
        x.ofLp 2 + (δ₀ + ε * C) * x.ofLp 0 * x.ofLp 1 := fun x => by
    simp only [Function.comp_apply, gB, resBlock, rB, WithLp.ofLp_add, WithLp.ofLp_smul,
      Pi.add_apply, Pi.smul_apply, smul_eq_mul, Matrix.cons_val_zero, Matrix.cons_val_one,
      Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons]; ring
  have hf_co : ∀ x : EuclideanSpace ℝ (Fin 3),
      (gB_coscale ε ∘ resBlock (fun z => (1 - ε) • rB z)) x =
        x.ofLp 2 + ((1 - ε) * δ₀) * x.ofLp 0 * x.ofLp 1 := fun x => by
    simp only [Function.comp_apply, gB_coscale, resBlock, rB, WithLp.ofLp_add, WithLp.ofLp_smul,
      Pi.add_apply, Pi.smul_apply, smul_eq_mul, Matrix.cons_val_zero, Matrix.cons_val_one,
      Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons]; ring
  have hcurl_ind : scalarCurl (gB ∘ resBlock (fun x => (1 - ε) • rB x)) 0 e₀ e₁ = δ₀ + ε * C := by
    unfold scalarCurl vecCurl
    simp only [hf_ind, e₀, e₁, WithLp.ofLp_add, WithLp.ofLp_zero, Pi.add_apply, Pi.zero_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.head_cons, Matrix.tail_cons]; ring
  have hcurl_co : scalarCurl (gB_coscale ε ∘ resBlock (fun x => (1 - ε) • rB x)) 0 e₀ e₁ =
      (1 - ε) * δ₀ := by
    unfold scalarCurl vecCurl
    simp only [hf_co, e₀, e₁, WithLp.ofLp_add, WithLp.ofLp_zero, Pi.add_apply, Pi.zero_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.head_cons, Matrix.tail_cons]; ring
  refine ⟨?_, ?_, fun hlt => by rw [hcurl_co]; exact mul_pos (sub_pos.mpr hlt) hδ₀⟩
  · rw [hcurl_ind]; unfold curlRelDrift
    rw [show δ₀ + ε * C - δ₀ = ε * C by ring, abs_mul, abs_of_pos hC, abs_of_pos hδ₀, mul_div_assoc]
  · rw [hcurl_co]; unfold curlRelDrift
    rw [show (1 - ε) * δ₀ - δ₀ = -(ε * δ₀) by ring, abs_neg, abs_mul, abs_of_pos hδ₀,
      mul_div_cancel_right₀ _ hδ₀.ne']

/-- **Direct Separation Against the Coordinatewise Adversarial Perturbation Box.** -/
theorem controlFlip_box_vs_coscaling_separation {c₁ c₂ ε : ℝ}
    (hpos : 0 < c₁ + c₂)
    (hgt : flipRadius Finset.univ (twoLayerCancelFan c₁ c₂) < ε)
    (hlt1 : ε < 1) :
    let f := twoLayerCancelFan c₁ c₂
    (AdmissibleRel Finset.univ f ε (adversarialPert f ε) ∧
      fanMargin Finset.univ (fun i => f i + adversarialPert f ε i) < 0) ∧
    (AdmissibleRel Finset.univ f ε (fun i => -(ε * f i)) ∧
      0 < fanMargin Finset.univ (fun i => f i + -(ε * f i)) ∧
      curlRelDrift (c₁ + c₂) (fanMargin Finset.univ (fun i => f i + -(ε * f i))) = |ε|) := by
  intro f
  have hmargin : fanMargin Finset.univ f = c₁ + c₂ := by
    unfold fanMargin f twoLayerCancelFan; rw [Fin.sum_univ_two]; simp
  have hM : 0 < fanMargin Finset.univ f := by rwa [hmargin]
  have hεpos : 0 < ε := lt_trans (flipRadius_pos hM) hgt
  have hadv := adversary_flips_of_gt_flipRadius hM hgt
  have hco_adm : AdmissibleRel Finset.univ f ε (fun i => -(ε * f i)) := fun i _ => by
    rw [abs_neg, abs_mul, abs_of_pos hεpos]
  have hco_margin : fanMargin Finset.univ (fun i => f i + -(ε * f i)) =
      (1 - ε) * c₁ + (1 - ε) * c₂ := by
    unfold fanMargin f twoLayerCancelFan; rw [Fin.sum_univ_two]
    simp only [Matrix.cons_val_zero, Matrix.cons_val_one]; ring
  refine ⟨hadv, hco_adm, ?_, ?_⟩
  · rw [hco_margin, show (1 - ε) * c₁ + (1 - ε) * c₂ = (1 - ε) * (c₁ + c₂) by ring]
    exact mul_pos (sub_pos.mpr hlt1) hpos
  · rw [hco_margin]; exact (paired_coscaling_rescue hpos.ne' ε).1

end PairedCoscalingRescue

end HiddenCancellationUnmasking

end
end StandaloneProofs.ModelEditingAndSafety.IndefiniteNullConeSteeringAndCancellationUnmasking
