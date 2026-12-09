import Mathlib

/-!
# Yakubovich's S-Lemma, Finsler's Lemma, Yuan's Alternative, Calabi's Theorem & Trust-Region Exactness

A self-contained Lean 4 formalization of the S-procedure and definite quadratic pencil theory on
real vector spaces and real inner product spaces: Yakubovich's homogeneous and inhomogeneous
S-lemma, zero duality gap for one quadratic constraint, Finsler's lemma, Yuan's alternative
(non-strict and strict), Calabi's theorem (`dim ≥ 3`), ball-constrained S-lemma and Gay /
Moré–Sorensen trust-region optimality, exact two-contrast operator converses of Sylvester
obstructions, completeness of one-constraint and finite-gain sector sum-of-squares certificates,
and sharp counterexamples for every dropped hypothesis (Slater point, two constraints, non-strict
Finsler, three forms, dimension 2, symmetry, zero radius/gain, and infinite dimension on `ℕ →₀ ℝ`).

## Contents

1. **Section 1 — Two-Root Inequality & Definite Quadratic Pencils:**
   - `two_point_scalar`, `quadForm_line`, `two_point_nonneg`, `finsler_nonstrict_of_indefinite`.
   - `normSqForm`, `quadForm_continuous`, `exists_pos_mul_norm_sq_le`, `exists_abs_le_mul_norm_sq`,
     `finsler_semidef_core`, `finsler_core`, `finsler_lemma`.
2. **Section 2 — Yakubovich's S-Lemma, Zero Duality Gap & Yuan's Alternative:**
   - `nonneg_of_forall_pos_quadratic`, `s_lemma_homogeneous`, `nonneg_of_slater_line`, `homogenize`,
     `s_lemma`, `s_lemma_zero_gap`, `yuan_nonstrict`.
   - Finite-dimensional strict forms: `yuan_core`, `yuan_alternative`, `s_lemma_strict`.
   - Sharpness witnesses: `s_lemma_slater_needed`, `s_lemma_homogeneous_slater_needed`,
     `s_procedure_two_constraints_lossy`, `finsler_nonstrict_fails`, `yuan_fails_for_three_forms`,
     and infinite-dimensional failures on `ℕ →₀ ℝ`: `finsler_lemma_fails_infinite_dim`,
     `yuan_alternative_fails_infinite_dim`, `s_lemma_strict_fails_infinite_dim`.
3. **Section 3 — Calabi's Theorem (`dim ≥ 3`) & Sharpness Witnesses:**
   - `quadForm_plane`, `quadForm_space`, `common_zero_of_null_plane`, `exists_not_mem_span_pair`,
     `calabi_common_zero`, `calabi`.
   - `calabi_fails_dim_two`, `calabi_fails_three_forms`, `calabi_fails_infinite_dim`.
4. **Section 4 — Quadratic Readouts on a Ball & Trust-Region Optimality:**
   - `opQuadForm`, `quadReadout`, `quadReadout_ball_threshold_iff`, `trust_region_isMinOn_iff`.
   - `trust_region_fails_without_symmetry`, `ball_threshold_fails_zero_radius`.
5. **Section 5 — Exact Two-Contrast Operator Converses of Sylvester Obstructions:**
   - `IsPosDefOn`, `IsNegDefOn`, `IsStrictDefiniteOn`, `weightedSumOp`, `zeroSecondOrderCone`,
     `restrictQuadForm`.
   - `two_contrast_s_lemma_iff`, `two_contrast_finsler_iff`, `two_contrast_nonneg_cone_iff`,
     `two_contrast_null_cone_iff`, `two_contrast_all_alpha_steering_iff`,
     `two_contrast_null_cone_fails_dim_two`.
6. **Section 6 — Completeness of One-Constraint & Sector Sum-of-Squares Certificates:**
   - `psd_sum_squares`, `homogenize_nonneg`, `one_constraint_certificate_exact`,
     `one_constraint_certificate_complete`, `sector_certificate_complete`.
   - `sector_certificate_fails_zero_gain`, `one_constraint_certificate_fails_of_not_finiteDimensional`,
     `finslerCounter_shift_posDef`, `one_constraint_certificate_fails_infinite_dim`.

## Prior Art & Attribution

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Paul Finsler**, "Über das Vorkommen definiter und semidefiniter Formen in Scharen quadratischer
    Formen," *Commentarii Mathematici Helvetici* 9:188–192, 1937 (Finsler's Lemma).
  - **Eugenio Calabi**, "Linear systems of real quadratic forms," *Proceedings of the American
    Mathematical Society* 15(5):844–846, 1964 (Calabi's theorem for `dim V ≥ 3`).
  - **Vladimir A. Yakubovich**, "S-procedure in nonlinear control theory," *Vestnik Leningrad
    University* 1:62–77, 1971 (Yakubovich's S-Lemma).
  - **Ya-xiang Yuan**, "On a subproblem of trust region algorithms for constrained optimization,"
    *Mathematical Programming* 47:53–63, 1990 (Yuan's alternative and trust-region optimality).
  - **D. M. Gay**, "Computing optimal locally constrained steps," *SIAM J. Sci. Stat. Comput.*
    2:186–197, 1981; and **J. J. Moré & D. C. Sorensen**, "Computing a trust region step,"
    *SIAM J. Sci. Stat. Comput.* 4:553–572, 1983 (trust-region optimality characterization).
  - **Imre Pólik & Tamás Terlaky**, "A Survey of the S-Lemma," *SIAM Review* 49(3):371–418, 2007.
- **Exact Contribution Beyond Literature:**
  - Mechanizes the entire S-procedure / Finsler / Yuan / Calabi / trust-region spine in Lean 4 using
    an elementary two-root inequality (`two_point_nonneg`) that avoids Dines's joint-range convexity
    theorem and hyperplane separation, so `s_lemma_homogeneous`, `s_lemma`, `s_lemma_zero_gap`,
    `yuan_nonstrict`, and `quadReadout_ball_threshold_iff` hold on arbitrary (possibly
    infinite-dimensional) real vector / inner-product spaces without symmetry assumptions on `A` in
    `quadReadout_ball_threshold_iff`.
  - Supplies constructive boundary counterexamples in Lean 4 for every dropped hypothesis:
    `calabi_fails_dim_two`, `calabi_fails_three_forms`, `calabi_fails_infinite_dim`,
    `s_lemma_slater_needed`, `s_lemma_homogeneous_slater_needed`, `s_procedure_two_constraints_lossy`,
    `finsler_nonstrict_fails`, `yuan_fails_for_three_forms`, `finsler_lemma_fails_infinite_dim`,
    `yuan_alternative_fails_infinite_dim`, `s_lemma_strict_fails_infinite_dim`,
    `two_contrast_null_cone_fails_dim_two`, `trust_region_fails_without_symmetry`,
    `ball_threshold_fails_zero_radius`, `sector_certificate_fails_zero_gain`, and
    `one_constraint_certificate_fails_infinite_dim`.

## Scope & Non-Claims

- `s_lemma` strictly requires the Slater condition `∃ x₀, 0 < Qg x₀ + ℓg x₀ + cg`; without a Slater
  point, lossless S-procedure duality can fail (`s_lemma_slater_needed`,
  `s_lemma_homogeneous_slater_needed`).
- `s_procedure_two_constraints_lossy` proves that the linear S-procedure is not complete for two or
  more constraints, even with a common Slater point.
- `finsler_lemma`, `yuan_alternative`, `s_lemma_strict`, `two_contrast_finsler_iff`,
  `two_contrast_nonneg_cone_iff`, and `one_constraint_certificate_complete` require finite
  dimensionality (witnessed to fail on `ℕ →₀ ℝ`); `calabi` strictly requires `3 ≤ finrank ℝ V`
  and at most two quadratic forms (`calabi_fails_dim_two`, `calabi_fails_three_forms`).
- Multipliers, pencil weights, and sum-of-squares decompositions are shown to exist nonconstructively;
  no algorithm or magnitude bound is provided, and `trust_region_isMinOn_iff` characterizes
  minimizers without asserting existence.
-/

set_option autoImplicit false

namespace StandaloneProofs.ModelEditingAndSafety.SLemmaFinslerAndCalabiQuadraticConvexity

open QuadraticMap

/-! ## Section 1: Two-Root Inequality & Definite Quadratic Pencils -/

/-- Scalar form of the two-root inequality. Let `q t = gx + t * b + t ^ 2 * gy` with `gx < 0 < gy`,
and suppose `fx + t * c + t ^ 2 * fy ≥ 0` at every real zero `t` of `q`. Then
`0 ≤ gy * fx - fy * gx`. -/
theorem two_point_scalar {fx fy c gx gy b : ℝ} (hx : gx < 0) (hy : 0 < gy)
    (hroot : ∀ t : ℝ, gx + t * b + t ^ 2 * gy = 0 → 0 ≤ fx + t * c + t ^ 2 * fy) :
    0 ≤ gy * fx - fy * gx := by
  have hDpos : 0 < b ^ 2 - 4 * gy * gx := by nlinarith [sq_nonneg b]
  obtain ⟨s, hs0, hs⟩ : ∃ s : ℝ, 0 ≤ s ∧ s * s = b ^ 2 - 4 * gy * gx :=
    ⟨Real.sqrt _, Real.sqrt_nonneg _, Real.mul_self_sqrt hDpos.le⟩
  have hbs : b < s := by nlinarith [sq_nonneg b]
  have hbs' : -b < s := by nlinarith [sq_nonneg b]
  have hgy2 : 0 < 2 * gy := by linarith
  obtain ⟨t₁, e₁⟩ : ∃ t₁ : ℝ, 2 * gy * t₁ = -b - s := ⟨(-b - s) / (2 * gy), by field_simp⟩
  obtain ⟨t₂, e₂⟩ : ∃ t₂ : ℝ, 2 * gy * t₂ = -b + s := ⟨(-b + s) / (2 * gy), by field_simp⟩
  have ht₁ : t₁ < 0 := by nlinarith
  have ht₂ : 0 < t₂ := by nlinarith
  have hq₁ : gx + t₁ * b + t₁ ^ 2 * gy = 0 := by
    have : 4 * gy * (gx + t₁ * b + t₁ ^ 2 * gy) = 0 := by
      linear_combination (2 * gy * t₁ + b - s) * e₁ + hs
    rcases mul_eq_zero.mp this with h | h
    · nlinarith
    · exact h
  have hq₂ : gx + t₂ * b + t₂ ^ 2 * gy = 0 := by
    have : 4 * gy * (gx + t₂ * b + t₂ ^ 2 * gy) = 0 := by
      linear_combination (2 * gy * t₂ + b + s) * e₂ + hs
    rcases mul_eq_zero.mp this with h | h
    · nlinarith
    · exact h
  have hf₁ := hroot t₁ hq₁
  have hf₂ := hroot t₂ hq₂
  have k₁ : gy * fx - fy * gx = gy * (fx + t₁ * c + t₁ ^ 2 * fy) - t₁ * (gy * c - fy * b)
      - fy * (gx + t₁ * b + t₁ ^ 2 * gy) := by ring
  have k₂ : gy * fx - fy * gx = gy * (fx + t₂ * c + t₂ ^ 2 * fy) - t₂ * (gy * c - fy * b)
      - fy * (gx + t₂ * b + t₂ ^ 2 * gy) := by ring
  rcases le_total 0 (gy * c - fy * b) with hr | hr
  · rw [k₁, hq₁, mul_zero, sub_zero]
    nlinarith [mul_nonneg hy.le hf₁, mul_nonpos_of_nonpos_of_nonneg ht₁.le hr]
  · rw [k₂, hq₂, mul_zero, sub_zero]
    nlinarith [mul_nonneg hy.le hf₂, mul_nonpos_of_nonneg_of_nonpos ht₂.le hr]

/-- A scalar limit: if `0 ≤ A + s * B + s ^ 2 * C` for every `s > 0`, then `0 ≤ A`. -/
theorem nonneg_of_forall_pos_quadratic {A B C : ℝ}
    (h : ∀ s : ℝ, 0 < s → 0 ≤ A + s * B + s ^ 2 * C) : 0 ≤ A := by
  refine le_of_not_gt fun hA => ?_
  have hM : 0 < |B| + |C| + 1 := by positivity
  obtain ⟨s, hs0, hs1, hs2⟩ : ∃ s : ℝ, 0 < s ∧ s ≤ 1 ∧ s * (2 * (|B| + |C| + 1)) ≤ -A := by
    refine ⟨min 1 (-A / (2 * (|B| + |C| + 1))),
      lt_min one_pos (div_pos (by linarith) (by linarith)), min_le_left _ _, ?_⟩
    calc min 1 (-A / (2 * (|B| + |C| + 1))) * (2 * (|B| + |C| + 1))
        ≤ -A / (2 * (|B| + |C| + 1)) * (2 * (|B| + |C| + 1)) :=
          mul_le_mul_of_nonneg_right (min_le_right _ _) (by positivity)
      _ = -A := div_mul_cancel₀ _ (by positivity)
  have h1 := h s hs0
  have hB : s * B ≤ s * |B| := mul_le_mul_of_nonneg_left (le_abs_self B) hs0.le
  have hC : s ^ 2 * C ≤ s * |C| := by
    calc s ^ 2 * C ≤ s ^ 2 * |C| := mul_le_mul_of_nonneg_left (le_abs_self C) (sq_nonneg s)
      _ ≤ s * |C| := by
        have hss : s ^ 2 ≤ s := by nlinarith
        exact mul_le_mul_of_nonneg_right hss (abs_nonneg C)
  nlinarith

section General

variable {V : Type*} [AddCommGroup V] [Module ℝ V]

/-- A quadratic form along a line: `f (x + t • y) = f x + t * polar f x y + t ^ 2 * f y`. -/
theorem quadForm_line (f : QuadraticForm ℝ V) (x y : V) (t : ℝ) :
    f (x + t • y) = f x + t * polar f x y + t ^ 2 * f y := by
  rw [QuadraticMap.map_add (⇑f) x (t • y), QuadraticMap.map_smul, polar_smul_right, smul_eq_mul,
    smul_eq_mul]
  ring

/-- The two-root inequality for quadratic forms. If `g x < 0 < g y` and `f` is nonnegative at
every zero of `t ↦ g (x + t • y)`, then `0 ≤ g y * f x - f y * g x`. -/
theorem two_point_nonneg (f g : QuadraticForm ℝ V) {x y : V} (hx : g x < 0) (hy : 0 < g y)
    (hroot : ∀ t : ℝ, g (x + t • y) = 0 → 0 ≤ f (x + t • y)) :
    0 ≤ g y * f x - f y * g x := by
  refine two_point_scalar (c := polar f x y) (b := polar g x y) hx hy fun t ht => ?_
  rw [← quadForm_line] at ht ⊢
  exact hroot t ht

/-- Non-strict Finsler lemma for an indefinite constraint, on any real vector space. If `g`
takes a positive and a negative value, then `f` is nonnegative on the zero set of `g` iff
`0 ≤ f x + μ * g x` for all `x`, for some real `μ`. -/
theorem finsler_nonstrict_of_indefinite (f g : QuadraticForm ℝ V) (hpos : ∃ y, 0 < g y)
    (hneg : ∃ x, g x < 0) :
    (∀ x, g x = 0 → 0 ≤ f x) ↔ ∃ μ : ℝ, ∀ x, 0 ≤ f x + μ * g x := by
  constructor
  · intro h
    obtain ⟨y₀, hy₀⟩ := hpos
    obtain ⟨x₀, hx₀⟩ := hneg
    haveI : Nonempty {y : V // 0 < g y} := ⟨⟨y₀, hy₀⟩⟩
    have key : ∀ x y, g x < 0 → 0 < g y → -f y / g y ≤ -f x / g x := by
      intro x y hx hy
      have k := two_point_nonneg f g hx hy fun t ht => h _ ht
      have e : -f x / g x - -f y / g y = (g y * f x - f y * g x) / (-(g x) * g y) := by
        have := hx.ne
        have := hy.ne'
        field_simp
        ring
      have hden : 0 < -(g x) * g y := mul_pos (neg_pos.mpr hx) hy
      have : 0 ≤ -f x / g x - -f y / g y := by rw [e]; exact div_nonneg k hden.le
      linarith
    have hbdd : BddAbove (Set.range fun y : {y : V // 0 < g y} => -f y / g y) :=
      ⟨-f x₀ / g x₀, by rintro _ ⟨y, rfl⟩; exact key x₀ y hx₀ y.2⟩
    refine ⟨⨆ y : {y : V // 0 < g y}, -f y / g y, fun x => ?_⟩
    rcases lt_trichotomy (g x) 0 with hx | hx | hx
    · have hle : (⨆ y : {y : V // 0 < g y}, -f y / g y) ≤ -f x / g x :=
        ciSup_le fun y => key x y hx y.2
      have := mul_le_mul_of_nonpos_right hle hx.le
      rw [div_mul_cancel₀ _ hx.ne] at this
      linarith
    · rw [hx, mul_zero, add_zero]
      exact h x hx
    · have hle : -f x / g x ≤ ⨆ y : {y : V // 0 < g y}, -f y / g y := le_ciSup hbdd ⟨x, hx⟩
      have := mul_le_mul_of_nonneg_right hle hx.le
      rw [div_mul_cancel₀ _ hx.ne'] at this
      linarith
  · rintro ⟨μ, hμ⟩ x hx
    simpa [hx] using hμ x

/-! ## Section 2: Yakubovich's S-Lemma, Zero Duality Gap & Yuan's Alternative -/

/-- Homogeneous S-lemma, on any real vector space. If `g` is positive somewhere, then `f` is
nonnegative wherever `g` is nonnegative iff `lam * g x ≤ f x` for all `x`, for some `lam ≥ 0`. -/
theorem s_lemma_homogeneous (f g : QuadraticForm ℝ V) (hslater : ∃ x₀, 0 < g x₀) :
    (∀ x, 0 ≤ g x → 0 ≤ f x) ↔ ∃ lam : ℝ, 0 ≤ lam ∧ ∀ x, lam * g x ≤ f x := by
  constructor
  · intro h
    obtain ⟨x₀, hx₀⟩ := hslater
    haveI : Nonempty {y : V // 0 < g y} := ⟨⟨x₀, hx₀⟩⟩
    have hbdd : BddBelow (Set.range fun y : {y : V // 0 < g y} => f y / g y) :=
      ⟨0, by rintro _ ⟨y, rfl⟩; exact div_nonneg (h y y.2.le) y.2.le⟩
    refine ⟨⨅ y : {y : V // 0 < g y}, f y / g y,
      le_ciInf fun y => div_nonneg (h y y.2.le) y.2.le, fun x => ?_⟩
    rcases lt_trichotomy (g x) 0 with hx | hx | hx
    · have hle : f x / g x ≤ ⨅ y : {y : V // 0 < g y}, f y / g y := by
        refine le_ciInf fun y => ?_
        have key := two_point_nonneg f g hx y.2 fun t ht => h _ ht.ge
        have hy := y.2
        have e : f y / g y - f x / g x = (g y * f x - f y * g x) / (-(g x) * g y) := by
          have := hx.ne
          have := hy.ne'
          field_simp
          ring
        have hden : 0 < -(g x) * g y := mul_pos (neg_pos.mpr hx) hy
        have : 0 ≤ f y / g y - f x / g x := by rw [e]; exact div_nonneg key hden.le
        linarith
      have := mul_le_mul_of_nonpos_right hle hx.le
      rw [div_mul_cancel₀ _ hx.ne] at this
      exact this
    · rw [hx, mul_zero]
      exact h x hx.ge
    · have hle : (⨅ y : {y : V // 0 < g y}, f y / g y) ≤ f x / g x := ciInf_le hbdd ⟨x, hx⟩
      have := mul_le_mul_of_nonneg_right hle hx.le
      rw [div_mul_cancel₀ _ hx.ne'] at this
      exact this
  · rintro ⟨lam, hlam, h⟩ x hx
    exact le_trans (mul_nonneg hlam hx) (h x)

/-- Closure along a direction `w` with `0 < G w`. Suppose `0 ≤ G z`, and suppose
`0 < G u → 0 ≤ F u` for every `u = z + s • w` with `s ≠ 0`. Then `0 ≤ F z`. -/
theorem nonneg_of_slater_line {W : Type*} [AddCommGroup W] [Module ℝ W]
    (F G : QuadraticForm ℝ W) {z w : W} (hw : 0 < G w) (hz : 0 ≤ G z)
    (h : ∀ s : ℝ, s ≠ 0 → 0 < G (z + s • w) → 0 ≤ F (z + s • w)) : 0 ≤ F z := by
  rcases le_total 0 (polar G z w) with hP | hP
  · refine nonneg_of_forall_pos_quadratic (B := polar F z w) (C := F w) fun s hs => ?_
    have hG : 0 < G (z + s • w) := by
      rw [quadForm_line]
      nlinarith [mul_nonneg hs.le hP, mul_pos (pow_pos hs 2) hw]
    have := h s hs.ne' hG
    rwa [quadForm_line] at this
  · refine nonneg_of_forall_pos_quadratic (B := -polar F z w) (C := F w) fun s hs => ?_
    have hG : 0 < G (z + (-s) • w) := by
      rw [quadForm_line, neg_sq]
      nlinarith [mul_nonneg hs.le (neg_nonneg.mpr hP), mul_pos (pow_pos hs 2) hw]
    have := h (-s) (neg_ne_zero.mpr hs.ne') hG
    rw [quadForm_line, neg_sq] at this
    linarith

/-- The homogenization of the quadratic function `x ↦ Q x + ℓ x + c`: the quadratic form
`(x, t) ↦ Q x + ℓ x * t + c * t ^ 2` on `V × ℝ`. -/
noncomputable def homogenize (Q : QuadraticForm ℝ V) (ℓ : V →ₗ[ℝ] ℝ) (c : ℝ) :
    QuadraticForm ℝ (V × ℝ) :=
  Q.comp (LinearMap.fst ℝ V ℝ) + linMulLin (ℓ.comp (LinearMap.fst ℝ V ℝ)) (LinearMap.snd ℝ V ℝ)
    + c • linMulLin (LinearMap.snd ℝ V ℝ) (LinearMap.snd ℝ V ℝ)

/-- Evaluation of the homogenization: `homogenize Q ℓ c (x, t) = Q x + ℓ x * t + c * t ^ 2`. -/
theorem homogenize_apply (Q : QuadraticForm ℝ V) (ℓ : V →ₗ[ℝ] ℝ) (c : ℝ) (x : V) (t : ℝ) :
    homogenize Q ℓ c (x, t) = Q x + ℓ x * t + c * t ^ 2 := by
  simp [homogenize, pow_two]

/-- On the slice `t = 1` the homogenization is the quadratic function itself. -/
theorem homogenize_apply_one (Q : QuadraticForm ℝ V) (ℓ : V →ₗ[ℝ] ℝ) (c : ℝ) (x : V) :
    homogenize Q ℓ c (x, 1) = Q x + ℓ x + c := by
  simp [homogenize_apply]

/-- On a slice `t ≠ 0`, `homogenize Q ℓ c (x, t) = t ^ 2 * (Q (t⁻¹ • x) + ℓ (t⁻¹ • x) + c)`. -/
theorem homogenize_apply_of_ne (Q : QuadraticForm ℝ V) (ℓ : V →ₗ[ℝ] ℝ) (c : ℝ) (x : V) {t : ℝ}
    (ht : t ≠ 0) :
    homogenize Q ℓ c (x, t) = t ^ 2 * (Q (t⁻¹ • x) + ℓ (t⁻¹ • x) + c) := by
  rw [homogenize_apply, QuadraticMap.map_smul, LinearMap.map_smul, smul_eq_mul, smul_eq_mul]
  field_simp

/-- Yakubovich's S-lemma, on any real vector space. Let `f = Qf + ℓf + cf` and
`g = Qg + ℓg + cg` be quadratic functions, and let `g` have a Slater point, `0 < g x₀`. Then
`f` is nonnegative wherever `g` is nonnegative iff `lam * g x ≤ f x` for all `x`, for some
`lam ≥ 0`. -/
theorem s_lemma (Qf Qg : QuadraticForm ℝ V) (ℓf ℓg : V →ₗ[ℝ] ℝ) (cf cg : ℝ)
    (hslater : ∃ x₀, 0 < Qg x₀ + ℓg x₀ + cg) :
    (∀ x, 0 ≤ Qg x + ℓg x + cg → 0 ≤ Qf x + ℓf x + cf) ↔
      ∃ lam : ℝ, 0 ≤ lam ∧ ∀ x, lam * (Qg x + ℓg x + cg) ≤ Qf x + ℓf x + cf := by
  constructor
  · intro h
    obtain ⟨x₀, hx₀⟩ := hslater
    have hG1 : 0 < homogenize Qg ℓg cg (x₀, 1) := by rwa [homogenize_apply_one]
    have hoff : ∀ z : V × ℝ, z.2 ≠ 0 → 0 ≤ homogenize Qg ℓg cg z →
        0 ≤ homogenize Qf ℓf cf z := by
      rintro ⟨x, t⟩ ht hG
      simp only at ht
      rw [homogenize_apply_of_ne _ _ _ _ ht] at hG ⊢
      have ht2 : 0 < t ^ 2 := by positivity
      exact mul_nonneg ht2.le (h _ ((mul_nonneg_iff_of_pos_left ht2).mp hG))
    have hall : ∀ z, 0 ≤ homogenize Qg ℓg cg z → 0 ≤ homogenize Qf ℓf cf z := by
      intro z hz
      by_cases ht : z.2 = 0
      · refine nonneg_of_slater_line _ _ hG1 hz fun s hs hGs => hoff _ ?_ hGs.le
        simp [ht, hs]
      · exact hoff z ht hz
    obtain ⟨lam, hlam, hle⟩ := (s_lemma_homogeneous _ _ ⟨_, hG1⟩).mp hall
    refine ⟨lam, hlam, fun x => ?_⟩
    have := hle (x, 1)
    rwa [homogenize_apply_one, homogenize_apply_one] at this
  · rintro ⟨lam, hlam, h⟩ x hx
    exact le_trans (mul_nonneg hlam hx) (h x)

/-- Zero duality gap for one quadratic constraint, on any real vector space. Under a Slater
point for `g`, if `γ ≤ f x` whenever `0 ≤ g x`, then `γ ≤ f x - lam * g x` for all `x`, for some
`lam ≥ 0`. -/
theorem s_lemma_zero_gap (Qf Qg : QuadraticForm ℝ V) (ℓf ℓg : V →ₗ[ℝ] ℝ) (cf cg : ℝ)
    (hslater : ∃ x₀, 0 < Qg x₀ + ℓg x₀ + cg) (γ : ℝ)
    (hγ : ∀ x, 0 ≤ Qg x + ℓg x + cg → γ ≤ Qf x + ℓf x + cf) :
    ∃ lam : ℝ, 0 ≤ lam ∧ ∀ x, γ ≤ Qf x + ℓf x + cf - lam * (Qg x + ℓg x + cg) := by
  obtain ⟨lam, hlam, h⟩ := (s_lemma Qf Qg ℓf ℓg (cf - γ) cg hslater).mp fun x hx => by
    linarith [hγ x hx]
  exact ⟨lam, hlam, fun x => by linarith [h x]⟩

/-- One case of the non-strict Yuan lemma, on any real vector space. If at every `x` one of
`f x`, `g x` is nonnegative, and `g x₀ < 0` for some `x₀`, then `0 ≤ f x + lam * g x` for all `x`,
for some `lam ≥ 0`. -/
theorem yuan_nonstrict_aux (f g : QuadraticForm ℝ V) (h : ∀ x, 0 ≤ f x ∨ 0 ≤ g x)
    (hg : ∃ x₀, g x₀ < 0) : ∃ lam : ℝ, 0 ≤ lam ∧ ∀ x, 0 ≤ f x + lam * g x := by
  obtain ⟨x₀, hx₀⟩ := hg
  have hw : 0 < (-g) x₀ := by
    rw [QuadraticMap.neg_apply]
    linarith
  have hyp : ∀ x, 0 ≤ (-g) x → 0 ≤ f x := by
    intro x hx
    rw [QuadraticMap.neg_apply] at hx
    rcases (neg_nonneg.mp hx).lt_or_eq with hlt | heq
    · exact (h x).resolve_right (not_le.mpr hlt)
    · refine nonneg_of_slater_line f (-g) hw (by rw [QuadraticMap.neg_apply, heq, neg_zero])
        fun s _ hs => ?_
      rw [QuadraticMap.neg_apply] at hs
      exact (h _).resolve_right (not_le.mpr (by linarith))
  obtain ⟨lam, hlam, hle⟩ := (s_lemma_homogeneous f (-g) ⟨x₀, hw⟩).mp hyp
  refine ⟨lam, hlam, fun x => ?_⟩
  have := hle x
  rw [QuadraticMap.neg_apply] at this
  linarith

/-- Yuan's lemma in its non-strict form, on any real vector space. At every `x`, `f x` or `g x`
is nonnegative, iff `0 ≤ a * f x + b * g x` for all `x`, for some `a, b ≥ 0` with `a + b = 1`. -/
theorem yuan_nonstrict (f g : QuadraticForm ℝ V) :
    (∀ x, 0 ≤ f x ∨ 0 ≤ g x) ↔
      ∃ a b : ℝ, 0 ≤ a ∧ 0 ≤ b ∧ a + b = 1 ∧ ∀ x, 0 ≤ a * f x + b * g x := by
  constructor
  · intro h
    by_cases hg : ∃ x₀, g x₀ < 0
    · obtain ⟨lam, hlam, hle⟩ := yuan_nonstrict_aux f g h hg
      have h1 : 0 < 1 + lam := by linarith
      refine ⟨1 / (1 + lam), lam / (1 + lam), by positivity, by positivity, by field_simp,
        fun x => ?_⟩
      have e : 1 / (1 + lam) * f x + lam / (1 + lam) * g x = (f x + lam * g x) / (1 + lam) := by
        field_simp
      rw [e]
      exact div_nonneg (hle x) h1.le
    · by_cases hf : ∃ x₀, f x₀ < 0
      · obtain ⟨lam, hlam, hle⟩ := yuan_nonstrict_aux g f (fun x => (h x).symm) hf
        have h1 : 0 < 1 + lam := by linarith
        refine ⟨lam / (1 + lam), 1 / (1 + lam), by positivity, by positivity,
          by field_simp; ring, fun x => ?_⟩
        have e : lam / (1 + lam) * f x + 1 / (1 + lam) * g x
            = (g x + lam * f x) / (1 + lam) := by
          field_simp
          ring
        rw [e]
        exact div_nonneg (hle x) h1.le
      · refine ⟨1, 0, zero_le_one, le_refl 0, by norm_num, fun x => ?_⟩
        have := not_lt.mp fun h' => hf ⟨x, h'⟩
        linarith
  · rintro ⟨a, b, ha, hb, hab, h⟩ x
    by_contra hcon
    rw [not_or, not_le, not_le] at hcon
    have hx := h x
    rcases le_total (f x) (g x) with hfg | hfg
    · nlinarith [mul_le_mul_of_nonneg_left hfg ha]
    · nlinarith [mul_le_mul_of_nonneg_left hfg hb]

end General

/-! ### Compactness & Finite-Dimensional Strict Forms -/

section InnerProduct

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- The squared norm `‖x‖ ^ 2` as a quadratic form. -/
noncomputable def normSqForm : QuadraticForm ℝ E := LinearMap.BilinMap.toQuadraticMap (innerₗ E)

/-- `normSqForm x = ‖x‖ ^ 2`. -/
theorem normSqForm_apply (x : E) : normSqForm x = ‖x‖ ^ 2 := by
  simp [normSqForm]

/-- Scaling to the unit sphere: `f x = ‖x‖ ^ 2 * f (‖x‖⁻¹ • x)` for `x ≠ 0`. -/
theorem quadForm_eq_norm_sq_mul (f : QuadraticForm ℝ E) {x : E} (hx : x ≠ 0) :
    f x = ‖x‖ ^ 2 * f (‖x‖⁻¹ • x) := by
  rw [QuadraticMap.map_smul, smul_eq_mul]
  have : ‖x‖ ≠ 0 := norm_ne_zero_iff.mpr hx
  field_simp

/-- `‖x‖⁻¹ • x` lies on the unit sphere for `x ≠ 0`. -/
theorem inv_norm_smul_mem_sphere {x : E} (hx : x ≠ 0) :
    ‖x‖⁻¹ • x ∈ Metric.sphere (0 : E) 1 := by
  rw [mem_sphere_zero_iff_norm, norm_smul, norm_inv, norm_norm,
    inv_mul_cancel₀ (norm_ne_zero_iff.mpr hx)]

variable [FiniteDimensional ℝ E]

/-- A quadratic form on a finite-dimensional real inner product space is continuous. -/
theorem quadForm_continuous (f : QuadraticForm ℝ E) : Continuous f := by
  let Φ : E →ₗ[ℝ] (E →L[ℝ] ℝ) :=
    (LinearMap.toContinuousLinearMap : (E →ₗ[ℝ] ℝ) ≃ₗ[ℝ] E →L[ℝ] ℝ).toLinearMap ∘ₗ polarBilin f
  have hΦ : Continuous Φ := LinearMap.continuous_of_finiteDimensional Φ
  have h2 : Continuous fun x => Φ x x := hΦ.clm_apply continuous_id
  have heq : (fun x => f x) = fun x => (1 / 2 : ℝ) * Φ x x := by
    funext x
    simp [Φ, polar_self]
  show Continuous fun x => f x
  rw [heq]
  exact continuous_const.mul h2

/-- Uniform margin on a closed cone. Let `C` be closed and invariant under scalar multiplication,
and let `f` be positive at the nonzero points of `C`. Then `ε * ‖x‖ ^ 2 ≤ f x` on `C` for some
`ε > 0`. -/
theorem exists_pos_mul_norm_sq_le (f : QuadraticForm ℝ E) {C : Set E} (hC : IsClosed C)
    (hcone : ∀ x ∈ C, ∀ t : ℝ, t • x ∈ C) (hpos : ∀ x ∈ C, x ≠ 0 → 0 < f x) :
    ∃ ε : ℝ, 0 < ε ∧ ∀ x ∈ C, ε * ‖x‖ ^ 2 ≤ f x := by
  have hK : IsCompact (Metric.sphere (0 : E) 1 ∩ C) := (isCompact_sphere 0 1).inter_right hC
  obtain ⟨ε, hε, hεK⟩ := hK.exists_forall_le' (quadForm_continuous f).continuousOn
    (a := 0) fun u hu => hpos u hu.2 (by
      rintro rfl
      have := hu.1
      rw [mem_sphere_zero_iff_norm, norm_zero] at this
      exact zero_ne_one this)
  refine ⟨ε, hε, fun x hx => ?_⟩
  rcases eq_or_ne x 0 with rfl | hx0
  · simp
  · have hu : ‖x‖⁻¹ • x ∈ Metric.sphere (0 : E) 1 ∩ C :=
      ⟨inv_norm_smul_mem_sphere hx0, hcone x hx _⟩
    have h1 := hεK _ hu
    rw [quadForm_eq_norm_sq_mul f hx0]
    have h2 : 0 < ‖x‖ ^ 2 := by positivity
    nlinarith

/-- A quadratic form on a finite-dimensional real inner product space satisfies
`|f x| ≤ M * ‖x‖ ^ 2` for some `M ≥ 0`. -/
theorem exists_abs_le_mul_norm_sq (f : QuadraticForm ℝ E) :
    ∃ M : ℝ, 0 ≤ M ∧ ∀ x, |f x| ≤ M * ‖x‖ ^ 2 := by
  obtain ⟨M, hM⟩ := (isCompact_sphere (0 : E) 1).exists_bound_of_continuousOn
    (quadForm_continuous f).continuousOn
  refine ⟨max M 0, le_max_right _ _, fun x => ?_⟩
  rcases eq_or_ne x 0 with rfl | hx0
  · simp
  · have h1 := hM _ (inv_norm_smul_mem_sphere hx0)
    rw [Real.norm_eq_abs] at h1
    rw [quadForm_eq_norm_sq_mul f hx0, abs_mul, abs_of_nonneg (by positivity)]
    have h2 : |f (‖x‖⁻¹ • x)| ≤ max M 0 := le_trans h1 (le_max_left _ _)
    exact (mul_le_mul_of_nonneg_left h2 (by positivity)).trans_eq (mul_comm _ _)

/-- Forward direction of Finsler's lemma when `0 ≤ g x` for all `x`, on a finite-dimensional real
inner product space. -/
theorem finsler_semidef_core (f g : QuadraticForm ℝ E) (hg : ∀ x, 0 ≤ g x)
    (h : ∀ x, x ≠ 0 → g x = 0 → 0 < f x) : ∃ μ : ℝ, (f + μ • g).PosDef := by
  obtain ⟨c, hc, hcg⟩ := exists_pos_mul_norm_sq_le g (C := {x | f x ≤ 0})
    (isClosed_le (quadForm_continuous f) continuous_const)
    (fun x hx t => by
      simp only [Set.mem_setOf_eq, QuadraticMap.map_smul, smul_eq_mul] at hx ⊢
      exact mul_nonpos_of_nonneg_of_nonpos (mul_self_nonneg t) hx)
    (fun x hx hx0 => by
      rcases (hg x).lt_or_eq with h1 | h1
      · exact h1
      · exact absurd (h x hx0 h1.symm) (not_lt.mpr hx))
  obtain ⟨M, hM0, hM⟩ := exists_abs_le_mul_norm_sq f
  refine ⟨(M + 1) / c, fun x hx0 => ?_⟩
  rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, smul_eq_mul]
  have hn : 0 < ‖x‖ ^ 2 := by
    have := norm_pos_iff.mpr hx0
    positivity
  have hμ : 0 ≤ (M + 1) / c := by positivity
  by_cases hfx : f x ≤ 0
  · have h1 := hcg x hfx
    have h3 : -(M * ‖x‖ ^ 2) ≤ f x := by
      have := neg_abs_le (f x)
      linarith [hM x]
    have h4 : (M + 1) / c * (c * ‖x‖ ^ 2) ≤ (M + 1) / c * g x := mul_le_mul_of_nonneg_left h1 hμ
    have h5 : (M + 1) / c * (c * ‖x‖ ^ 2) = (M + 1) * ‖x‖ ^ 2 := by field_simp
    nlinarith
  · have := mul_nonneg hμ (hg x)
    linarith [not_le.mp hfx]

/-- Finsler's lemma (forward direction) on a finite-dimensional real inner product space. -/
theorem finsler_core (f g : QuadraticForm ℝ E) (h : ∀ x, x ≠ 0 → g x = 0 → 0 < f x) :
    ∃ μ : ℝ, (f + μ • g).PosDef := by
  by_cases hneg : ∃ x, g x < 0
  · by_cases hpos : ∃ y, 0 < g y
    · obtain ⟨ε, hε, hεf⟩ := exists_pos_mul_norm_sq_le f (C := {x | g x = 0})
        (isClosed_eq (quadForm_continuous g) continuous_const)
        (fun x hx t => by
          simp only [Set.mem_setOf_eq, QuadraticMap.map_smul, smul_eq_mul] at hx ⊢
          rw [hx, mul_zero])
        (fun x hx hx0 => h x hx0 hx)
      obtain ⟨μ, hμ⟩ := (finsler_nonstrict_of_indefinite (f - ε • normSqForm) g hpos hneg).mp
        (fun x hx => by
          rw [QuadraticMap.sub_apply, QuadraticMap.smul_apply, smul_eq_mul, normSqForm_apply]
          linarith [hεf x hx])
      refine ⟨μ, fun x hx0 => ?_⟩
      have h1 := hμ x
      rw [QuadraticMap.sub_apply, QuadraticMap.smul_apply, smul_eq_mul, normSqForm_apply] at h1
      rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, smul_eq_mul]
      have : 0 < ‖x‖ ^ 2 := by
        have := norm_pos_iff.mpr hx0
        positivity
      nlinarith
    · have hle : ∀ x, 0 ≤ (-g) x := fun x => by
        rw [QuadraticMap.neg_apply]
        exact neg_nonneg.mpr (not_lt.mp fun hx => hpos ⟨x, hx⟩)
      obtain ⟨μ, hμ⟩ := finsler_semidef_core f (-g) hle
        (fun x hx0 hgx => h x hx0 (by rw [QuadraticMap.neg_apply] at hgx; linarith))
      refine ⟨-μ, fun x hx0 => ?_⟩
      have h1 := hμ x hx0
      rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, QuadraticMap.neg_apply,
        smul_eq_mul] at h1
      rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, smul_eq_mul]
      linarith
  · exact finsler_semidef_core f g (fun x => not_lt.mp fun hx => hneg ⟨x, hx⟩) h

/-- One case of Yuan's alternative on a finite-dimensional real inner product space: if
`g x₀ < 0` for some `x₀`, then `f + μ • g` is positive definite for some `μ ≥ 0`. -/
theorem yuan_aux_core (f g : QuadraticForm ℝ E) (h : ∀ x, x ≠ 0 → 0 < f x ∨ 0 < g x)
    (hg : ∃ x₀, g x₀ < 0) : ∃ μ : ℝ, 0 ≤ μ ∧ (f + μ • g).PosDef := by
  obtain ⟨ε, hε, hεf⟩ := exists_pos_mul_norm_sq_le f (C := {x | g x ≤ 0})
    (isClosed_le (quadForm_continuous g) continuous_const)
    (fun x hx t => by
      simp only [Set.mem_setOf_eq, QuadraticMap.map_smul, smul_eq_mul] at hx ⊢
      exact mul_nonpos_of_nonneg_of_nonpos (mul_self_nonneg t) hx)
    (fun x hx hx0 => (h x hx0).resolve_right (not_lt.mpr hx))
  obtain ⟨x₀, hx₀⟩ := hg
  obtain ⟨lam, hlam, hle⟩ := (s_lemma_homogeneous (f - ε • normSqForm) (-g)
    ⟨x₀, by rw [QuadraticMap.neg_apply]; linarith⟩).mp (fun x hx => by
      rw [QuadraticMap.neg_apply] at hx
      rw [QuadraticMap.sub_apply, QuadraticMap.smul_apply, smul_eq_mul, normSqForm_apply]
      have := hεf x (show g x ≤ 0 by linarith)
      linarith)
  refine ⟨lam, hlam, fun x hx0 => ?_⟩
  have h1 := hle x
  rw [QuadraticMap.sub_apply, QuadraticMap.smul_apply, QuadraticMap.neg_apply, smul_eq_mul,
    normSqForm_apply] at h1
  rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, smul_eq_mul]
  have : 0 < ‖x‖ ^ 2 := by
    have := norm_pos_iff.mpr hx0
    positivity
  nlinarith

/-- Yuan's alternative (forward direction) on a finite-dimensional real inner product space. -/
theorem yuan_core (f g : QuadraticForm ℝ E) (h : ∀ x, x ≠ 0 → 0 < f x ∨ 0 < g x) :
    ∃ a b : ℝ, 0 ≤ a ∧ 0 ≤ b ∧ (a • f + b • g).PosDef := by
  by_cases hg : ∃ x₀, g x₀ < 0
  · obtain ⟨μ, hμ, hpd⟩ := yuan_aux_core f g h hg
    refine ⟨1, μ, zero_le_one, hμ, fun x hx => ?_⟩
    have := hpd x hx
    rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, smul_eq_mul] at this
    rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, QuadraticMap.smul_apply, smul_eq_mul,
      smul_eq_mul]
    linarith
  · by_cases hf : ∃ x₀, f x₀ < 0
    · obtain ⟨μ, hμ, hpd⟩ := yuan_aux_core g f (fun x hx => (h x hx).symm) hf
      refine ⟨μ, 1, hμ, zero_le_one, fun x hx => ?_⟩
      have := hpd x hx
      rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, smul_eq_mul] at this
      rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, QuadraticMap.smul_apply, smul_eq_mul,
        smul_eq_mul]
      linarith
    · refine ⟨1, 1, zero_le_one, zero_le_one, fun x hx => ?_⟩
      have hf' : 0 ≤ f x := not_lt.mp fun h' => hf ⟨x, h'⟩
      have hg' : 0 ≤ g x := not_lt.mp fun h' => hg ⟨x, h'⟩
      rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, QuadraticMap.smul_apply, smul_eq_mul,
        smul_eq_mul]
      rcases h x hx with h1 | h1 <;> linarith

end InnerProduct

section FiniteDimensional

variable {V : Type*} [AddCommGroup V] [Module ℝ V] [FiniteDimensional ℝ V]

/-- Finsler's lemma, on a finite-dimensional real vector space. `f` is positive at every nonzero
zero of `g` iff `f + μ • g` is positive definite for some real `μ`. -/
theorem finsler_lemma (f g : QuadraticForm ℝ V) :
    (∀ x, x ≠ 0 → g x = 0 → 0 < f x) ↔ ∃ μ : ℝ, (f + μ • g).PosDef := by
  constructor
  · intro h
    let e : V ≃ₗ[ℝ] EuclideanSpace ℝ (Fin (Module.finrank ℝ V)) :=
      LinearEquiv.ofFinrankEq _ _ (by simp)
    obtain ⟨μ, hμ⟩ := finsler_core (f.comp e.symm.toLinearMap) (g.comp e.symm.toLinearMap)
      (fun y hy hgy => h _ (by simpa using hy) hgy)
    refine ⟨μ, fun x hx => ?_⟩
    have := hμ (e x) (by simpa using hx)
    simpa using this
  · rintro ⟨μ, hμ⟩ x hx hgx
    have := hμ x hx
    simpa [hgx] using this

/-- Yuan's alternative, on a finite-dimensional real vector space. At every nonzero `x`, `f x` or
`g x` is positive, iff `a • f + b • g` is positive definite for some `a, b ≥ 0`. -/
theorem yuan_alternative (f g : QuadraticForm ℝ V) :
    (∀ x, x ≠ 0 → 0 < f x ∨ 0 < g x) ↔ ∃ a b : ℝ, 0 ≤ a ∧ 0 ≤ b ∧ (a • f + b • g).PosDef := by
  constructor
  · intro h
    let e : V ≃ₗ[ℝ] EuclideanSpace ℝ (Fin (Module.finrank ℝ V)) :=
      LinearEquiv.ofFinrankEq _ _ (by simp)
    obtain ⟨a, b, ha, hb, hpd⟩ := yuan_core (f.comp e.symm.toLinearMap)
      (g.comp e.symm.toLinearMap) (fun y hy => h _ (by simpa using hy))
    refine ⟨a, b, ha, hb, fun x hx => ?_⟩
    have := hpd (e x) (by simpa using hx)
    simpa using this
  · rintro ⟨a, b, ha, hb, hpd⟩ x hx
    have h1 := hpd x hx
    rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, QuadraticMap.smul_apply, smul_eq_mul,
      smul_eq_mul] at h1
    by_contra hcon
    rw [not_or, not_lt, not_lt] at hcon
    nlinarith [mul_nonpos_of_nonneg_of_nonpos ha hcon.1, mul_nonpos_of_nonneg_of_nonpos hb hcon.2]

/-- Strict S-lemma, on a finite-dimensional real vector space, with no Slater point. `f` is
positive at every nonzero `x` with `0 ≤ g x` iff `f - lam • g` is positive definite for some
`lam ≥ 0`. -/
theorem s_lemma_strict (f g : QuadraticForm ℝ V) :
    (∀ x, x ≠ 0 → 0 ≤ g x → 0 < f x) ↔ ∃ lam : ℝ, 0 ≤ lam ∧ (f - lam • g).PosDef := by
  constructor
  · intro h
    by_cases hs : ∃ x₀, 0 < g x₀
    · obtain ⟨x₀, hx₀⟩ := hs
      obtain ⟨a, b, ha, hb, hpd⟩ := (yuan_alternative f (-g)).mp fun x hx => by
        by_cases hgx : 0 ≤ g x
        · exact Or.inl (h x hx hgx)
        · right
          rw [QuadraticMap.neg_apply]
          linarith [not_le.mp hgx]
      have hx₀0 : x₀ ≠ 0 := by
        rintro rfl
        simp at hx₀
      have ha0 : 0 < a := by
        rcases ha.lt_or_eq with ha' | ha'
        · exact ha'
        · exfalso
          have := hpd x₀ hx₀0
          rw [← ha', QuadraticMap.add_apply, QuadraticMap.smul_apply, QuadraticMap.smul_apply,
            QuadraticMap.neg_apply, smul_eq_mul, smul_eq_mul, zero_mul, zero_add] at this
          nlinarith [mul_nonneg hb hx₀.le]
      refine ⟨b / a, div_nonneg hb ha, fun x hx => ?_⟩
      have h1 := hpd x hx
      rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, QuadraticMap.smul_apply,
        QuadraticMap.neg_apply, smul_eq_mul, smul_eq_mul] at h1
      rw [QuadraticMap.sub_apply, QuadraticMap.smul_apply, smul_eq_mul]
      have e : f x - b / a * g x = (a * f x + b * -g x) / a := by
        field_simp
        ring
      rw [e]
      exact div_pos h1 ha0
    · have hg : ∀ x, g x ≤ 0 := fun x => not_lt.mp fun h' => hs ⟨x, h'⟩
      obtain ⟨μ, hμ⟩ := (finsler_lemma f g).mp fun x hx hgx => h x hx hgx.ge
      refine ⟨max (-μ) 0, le_max_right _ _, fun x hx => ?_⟩
      have h1 := hμ x hx
      rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, smul_eq_mul] at h1
      rw [QuadraticMap.sub_apply, QuadraticMap.smul_apply, smul_eq_mul]
      have hm : -μ ≤ max (-μ) 0 := le_max_left _ _
      nlinarith [hg x]
  · rintro ⟨lam, hlam, hpd⟩ x hx hgx
    have h1 := hpd x hx
    rw [QuadraticMap.sub_apply, QuadraticMap.smul_apply, smul_eq_mul] at h1
    nlinarith [mul_nonneg hlam hgx]

end FiniteDimensional

/-! ### Sharpness Witnesses for Section 2 -/

/-- Without a Slater point the S-lemma fails. For `g x = -x ^ 2` and `f x = x` on `ℝ`, `f` is
nonnegative wherever `g` is (only at `x = 0`), but no `lam ≥ 0` gives `lam * g ≤ f`. -/
theorem s_lemma_slater_needed :
    (∀ x : ℝ, 0 ≤ -x ^ 2 → 0 ≤ x) ∧ ¬ ∃ lam : ℝ, 0 ≤ lam ∧ ∀ x : ℝ, lam * (-x ^ 2) ≤ x := by
  refine ⟨fun x hx => ?_, ?_⟩
  · have : x = 0 := by nlinarith [sq_nonneg x]
    simp [this]
  · rintro ⟨lam, hlam, h⟩
    have h1 := h (-1 / (lam + 1))
    have hpos : 0 < lam + 1 := by linarith
    have : lam * (-(-1 / (lam + 1)) ^ 2) = -lam / (lam + 1) ^ 2 := by field_simp
    rw [this, div_le_div_iff₀ (by positivity) hpos] at h1
    nlinarith

/-- Without a Slater point the homogeneous S-lemma fails. On `ℝ × ℝ` take `g (u, v) = -u ^ 2` and
`f (u, v) = u * v`: `f` is nonnegative wherever `g` is, but no `lam ≥ 0` gives `lam * g ≤ f`. -/
theorem s_lemma_homogeneous_slater_needed :
    ∃ f g : QuadraticForm ℝ (ℝ × ℝ), (∀ x, 0 ≤ g x → 0 ≤ f x) ∧
      ¬ ∃ lam : ℝ, 0 ≤ lam ∧ ∀ x, lam * g x ≤ f x := by
  refine ⟨linMulLin (LinearMap.fst ℝ ℝ ℝ) (LinearMap.snd ℝ ℝ ℝ),
    -linMulLin (LinearMap.fst ℝ ℝ ℝ) (LinearMap.fst ℝ ℝ ℝ), fun x hx => ?_, ?_⟩
  · rw [QuadraticMap.neg_apply, linMulLin_apply] at hx
    rw [linMulLin_apply]
    have h0 : x.1 = 0 := mul_self_eq_zero.mp
      (le_antisymm (by simpa using hx) (mul_self_nonneg _))
    simp [h0]
  · rintro ⟨lam, hlam, h⟩
    have h1 := h (1, -lam - 1)
    rw [QuadraticMap.neg_apply, linMulLin_apply, linMulLin_apply] at h1
    simp only [LinearMap.fst_apply, LinearMap.snd_apply] at h1
    linarith

/-- With two constraints the linear S-procedure is lossy, even with a common Slater point. The
constraints `x ≥ 0` and `1 - x ≥ 0` hold strictly at `x = 1/2`, and `x - x ^ 2 ≥ 0` on the
feasible set, but no `l₁, l₂ ≥ 0` give `l₁ * x + l₂ * (1 - x) ≤ x - x ^ 2` for all `x`. -/
theorem s_procedure_two_constraints_lossy :
    (∃ x₀ : ℝ, 0 < x₀ ∧ 0 < 1 - x₀) ∧ (∀ x : ℝ, 0 ≤ x → 0 ≤ 1 - x → 0 ≤ x - x ^ 2) ∧
      ¬ ∃ l₁ l₂ : ℝ, 0 ≤ l₁ ∧ 0 ≤ l₂ ∧ ∀ x : ℝ, l₁ * x + l₂ * (1 - x) ≤ x - x ^ 2 := by
  refine ⟨⟨1 / 2, by norm_num, by norm_num⟩, fun x h0 h1 => by nlinarith, ?_⟩
  rintro ⟨l₁, l₂, h1, h2, h⟩
  have := h (l₁ + l₂ + 2)
  nlinarith

/-- The strict hypothesis of Finsler's lemma cannot be relaxed to `0 ≤ f` on the zero set of a
semidefinite `g`. For `g (x, y) = x ^ 2` and `f (x, y) = x * y`, `f = 0` on the zero set of `g`,
but `x * y + μ * x ^ 2` takes a negative value for every real `μ`. -/
theorem finsler_nonstrict_fails :
    (∀ x y : ℝ, x ^ 2 = 0 → 0 ≤ x * y) ∧ ¬ ∃ μ : ℝ, ∀ x y : ℝ, 0 ≤ x * y + μ * x ^ 2 := by
  refine ⟨fun x y h => ?_, ?_⟩
  · have : x = 0 := by simpa using h
    simp [this]
  · rintro ⟨μ, h⟩
    have := h 1 (-μ - 1)
    nlinarith

/-- Yuan's alternative is a statement about two forms. On `ℝ × ℝ` take
`f₁ = v ^ 2 - u ^ 2`, `f₂ = 3 u ^ 2 - 3 v ^ 2 - 8 u v` and `f₃ = 3 u ^ 2 - 3 v ^ 2 + 8 u v`. At every
nonzero point one of them is positive, but no real combination `a • f₁ + b • f₂ + c • f₃` is
positive definite, since each combination takes opposite values at `(1, 0)` and `(0, 1)`. -/
theorem yuan_fails_for_three_forms :
    ∃ f₁ f₂ f₃ : QuadraticForm ℝ (ℝ × ℝ), (∀ x, x ≠ 0 → 0 < f₁ x ∨ 0 < f₂ x ∨ 0 < f₃ x) ∧
      ¬ ∃ a b c : ℝ, (a • f₁ + b • f₂ + c • f₃).PosDef := by
  let p : QuadraticForm ℝ (ℝ × ℝ) := linMulLin (LinearMap.fst ℝ ℝ ℝ) (LinearMap.fst ℝ ℝ ℝ)
  let q : QuadraticForm ℝ (ℝ × ℝ) := linMulLin (LinearMap.snd ℝ ℝ ℝ) (LinearMap.snd ℝ ℝ ℝ)
  let r : QuadraticForm ℝ (ℝ × ℝ) := linMulLin (LinearMap.fst ℝ ℝ ℝ) (LinearMap.snd ℝ ℝ ℝ)
  have hp : ∀ u v : ℝ, p (u, v) = u * u := fun _ _ => rfl
  have hq : ∀ u v : ℝ, q (u, v) = v * v := fun _ _ => rfl
  have hr : ∀ u v : ℝ, r (u, v) = u * v := fun _ _ => rfl
  refine ⟨q - p, (3 : ℝ) • p - (3 : ℝ) • q - (8 : ℝ) • r, (3 : ℝ) • p - (3 : ℝ) • q + (8 : ℝ) • r,
    ?_, ?_⟩
  · rintro ⟨u, v⟩ hx
    simp only [QuadraticMap.sub_apply, QuadraticMap.add_apply, QuadraticMap.smul_apply, hp, hq,
      hr, smul_eq_mul]
    by_contra hcon
    simp only [not_or, not_lt] at hcon
    obtain ⟨h1, h2, h3⟩ := hcon
    have huv : u * u = v * v := by linarith
    have hr0 : u * v = 0 := by nlinarith
    have h4 : (u * u) * (u * u) = 0 := by
      calc (u * u) * (u * u) = (u * u) * (v * v) := by rw [huv]
        _ = (u * v) * (u * v) := by ring
        _ = 0 := by rw [hr0, mul_zero]
    have hu : u = 0 := mul_self_eq_zero.mp (mul_self_eq_zero.mp h4)
    have hv : v = 0 := mul_self_eq_zero.mp (by rw [← huv, hu, mul_zero])
    exact hx (by rw [hu, hv]; rfl)
  · rintro ⟨a, b, c, hpd⟩
    have h1 := hpd (1, 0) (by simp)
    have h2 := hpd (0, 1) (by simp)
    simp only [QuadraticMap.sub_apply, QuadraticMap.add_apply, QuadraticMap.smul_apply, hp, hq,
      hr, smul_eq_mul] at h1 h2
    nlinarith

/-- The bilinear form `(x, y) ↦ ∑ i, (i : ℝ)⁻¹ * x i * y i` on `ℕ →₀ ℝ`. -/
noncomputable def invWeightBilin : (ℕ →₀ ℝ) →ₗ[ℝ] (ℕ →₀ ℝ) →ₗ[ℝ] ℝ :=
  Finsupp.lsum ℝ fun i => LinearMap.smulRight LinearMap.id (((i : ℝ)⁻¹) • Finsupp.lapply i)

/-- `invWeightBilin (single i a) y = a * ((i : ℝ)⁻¹ * y i)`. -/
theorem invWeightBilin_single (i : ℕ) (a : ℝ) (y : ℕ →₀ ℝ) :
    invWeightBilin (Finsupp.single i a) y = a * ((i : ℝ)⁻¹ * y i) := by
  simp [invWeightBilin]

/-- `invWeightBilin x y` as a finite sum over the support of `x`. -/
theorem invWeightBilin_apply (x y : ℕ →₀ ℝ) :
    invWeightBilin x y = x.sum fun i a => a * ((i : ℝ)⁻¹ * y i) := by
  simp [invWeightBilin, Finsupp.lsum_apply, Finsupp.sum]

/-- The coordinate sum `x ↦ ∑ i, x i` on `ℕ →₀ ℝ`. -/
noncomputable def coordSum : (ℕ →₀ ℝ) →ₗ[ℝ] ℝ := Finsupp.lsum ℝ fun _ => LinearMap.id

/-- `coordSum (single i a) = a`. -/
theorem coordSum_single (i : ℕ) (a : ℝ) : coordSum (Finsupp.single i a) = a := by
  simp [coordSum]

/-- The constraint form `x ↦ ∑ i, (i : ℝ)⁻¹ * x i ^ 2` of the infinite-dimensional witness. -/
noncomputable def finslerCounterG : QuadraticForm ℝ (ℕ →₀ ℝ) :=
  LinearMap.BilinMap.toQuadraticMap invWeightBilin

/-- The objective form `x ↦ 2 * x 0 * ∑ i, x i - x 0 ^ 2` of the infinite-dimensional witness. -/
noncomputable def finslerCounterF : QuadraticForm ℝ (ℕ →₀ ℝ) :=
  (2 : ℝ) • linMulLin (Finsupp.lapply 0) coordSum - linMulLin (Finsupp.lapply 0) (Finsupp.lapply 0)

/-- Evaluation of `finslerCounterF`. -/
theorem finslerCounterF_apply (x : ℕ →₀ ℝ) :
    finslerCounterF x = 2 * (x 0 * coordSum x) - x 0 * x 0 := by
  simp [finslerCounterF]

/-- Evaluation of `finslerCounterG` as a finite sum over the support. -/
theorem finslerCounterG_apply (x : ℕ →₀ ℝ) :
    finslerCounterG x = x.sum fun i a => a * ((i : ℝ)⁻¹ * x i) :=
  invWeightBilin_apply x x

/-- Each summand of `finslerCounterG x` is nonnegative. -/
theorem finslerCounterG_term_nonneg (x : ℕ →₀ ℝ) (i : ℕ) : 0 ≤ x i * ((i : ℝ)⁻¹ * x i) := by
  have : 0 ≤ (i : ℝ)⁻¹ := by positivity
  nlinarith [mul_self_nonneg (x i)]

/-- `finslerCounterG` is positive semidefinite. -/
theorem finslerCounterG_nonneg (x : ℕ →₀ ℝ) : 0 ≤ finslerCounterG x := by
  rw [finslerCounterG_apply]
  exact Finset.sum_nonneg fun i _ => finslerCounterG_term_nonneg x i

/-- The zero set of `finslerCounterG` is the line through the first basis vector. -/
theorem finslerCounterG_eq_zero {x : ℕ →₀ ℝ} (h : finslerCounterG x = 0) :
    x = Finsupp.single 0 (x 0) := by
  rw [finslerCounterG_apply, Finsupp.sum] at h
  have hterm :=
    (Finset.sum_eq_zero_iff_of_nonneg fun i _ => finslerCounterG_term_nonneg x i).mp h
  ext i
  by_cases hi : i = 0
  · subst hi
    simp
  · rw [Finsupp.single_apply, if_neg (Ne.symm hi)]
    by_contra hxi
    have hi' : (i : ℝ)⁻¹ ≠ 0 := inv_ne_zero (Nat.cast_ne_zero.mpr hi)
    exact mul_ne_zero hxi (mul_ne_zero hi' hxi) (hterm i (Finsupp.mem_support_iff.mpr hxi))

/-- `finslerCounterF` is positive at every nonzero zero of `finslerCounterG`. -/
theorem finslerCounter_pos_on_null (x : ℕ →₀ ℝ) (hx : x ≠ 0) (hg : finslerCounterG x = 0) :
    0 < finslerCounterF x := by
  have hx' := finslerCounterG_eq_zero hg
  have h0 : x 0 ≠ 0 := by
    intro h
    apply hx
    rw [hx', h, Finsupp.single_zero]
  rw [hx', finslerCounterF_apply, coordSum_single, Finsupp.single_eq_same]
  have := mul_self_pos.mpr h0
  linarith

/-- No member `finslerCounterF + μ • finslerCounterG` of the pencil is positive definite. -/
theorem finslerCounter_not_posDef (μ : ℝ) : ¬ (finslerCounterF + μ • finslerCounterG).PosDef := by
  intro hpd
  rcases le_or_gt μ 0 with hμ | hμ
  · have h1 := hpd (Finsupp.single 1 1) (by simp)
    rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, smul_eq_mul, finslerCounterF_apply] at h1
    have hG : finslerCounterG (Finsupp.single 1 1) = 1 := by
      simp [finslerCounterG, invWeightBilin_single]
    rw [hG] at h1
    simp at h1
    linarith
  · obtain ⟨n, hn⟩ := exists_nat_gt μ
    have hn0 : n ≠ 0 := by
      rintro rfl
      simp at hn
      linarith
    have hnpos : (0 : ℝ) < n := by exact_mod_cast Nat.pos_of_ne_zero hn0
    have hx0 : Finsupp.single 0 (1 : ℝ) - Finsupp.single n 1 ≠ 0 := by
      intro h
      have := congrArg (fun y : ℕ →₀ ℝ => y 0) h
      simp [Ne.symm hn0] at this
    have hF : finslerCounterF (Finsupp.single 0 (1 : ℝ) - Finsupp.single n 1) = -1 := by
      rw [finslerCounterF_apply, map_sub, coordSum_single, coordSum_single]
      simp [Ne.symm hn0]
    have hG : finslerCounterG (Finsupp.single 0 (1 : ℝ) - Finsupp.single n 1) = (n : ℝ)⁻¹ := by
      simp [finslerCounterG, invWeightBilin_single, hn0, Ne.symm hn0]
    have h1 := hpd _ hx0
    rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, smul_eq_mul, hF, hG] at h1
    have : μ * (n : ℝ)⁻¹ < 1 := by
      rw [← div_eq_mul_inv, div_lt_one hnpos]
      exact hn
    linarith

/-- Finsler's lemma fails on the infinite-dimensional space `ℕ →₀ ℝ`. -/
theorem finsler_lemma_fails_infinite_dim :
    ∃ f g : QuadraticForm ℝ (ℕ →₀ ℝ), (∀ x, x ≠ 0 → g x = 0 → 0 < f x) ∧
      ¬ ∃ μ : ℝ, (f + μ • g).PosDef :=
  ⟨finslerCounterF, finslerCounterG, finslerCounter_pos_on_null,
    fun ⟨μ, hμ⟩ => finslerCounter_not_posDef μ hμ⟩

/-- Yuan's alternative fails on the infinite-dimensional space `ℕ →₀ ℝ`. -/
theorem yuan_alternative_fails_infinite_dim :
    ∃ f g : QuadraticForm ℝ (ℕ →₀ ℝ), (∀ x, x ≠ 0 → 0 < f x ∨ 0 < g x) ∧
      ¬ ∃ a b : ℝ, 0 ≤ a ∧ 0 ≤ b ∧ (a • f + b • g).PosDef := by
  refine ⟨finslerCounterF, finslerCounterG, fun x hx => ?_, ?_⟩
  · rcases (finslerCounterG_nonneg x).lt_or_eq with h | h
    · exact Or.inr h
    · exact Or.inl (finslerCounter_pos_on_null x hx h.symm)
  · rintro ⟨a, b, ha, hb, hpd⟩
    rcases ha.lt_or_eq with ha' | ha'
    · refine finslerCounter_not_posDef (b / a) fun x hx => ?_
      have h1 := hpd x hx
      rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, QuadraticMap.smul_apply, smul_eq_mul,
        smul_eq_mul] at h1
      rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, smul_eq_mul]
      have e : finslerCounterF x + b / a * finslerCounterG x
          = (a * finslerCounterF x + b * finslerCounterG x) / a := by
        field_simp
      rw [e]
      exact div_pos h1 ha'
    · have h1 := hpd (Finsupp.single 0 1) (by simp)
      have hG : finslerCounterG (Finsupp.single 0 1) = 0 := by
        simp [finslerCounterG, invWeightBilin_single]
      rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, QuadraticMap.smul_apply, smul_eq_mul,
        smul_eq_mul, hG, ← ha'] at h1
      simp at h1

/-- The strict S-lemma fails on the infinite-dimensional space `ℕ →₀ ℝ`. -/
theorem s_lemma_strict_fails_infinite_dim :
    ∃ f g : QuadraticForm ℝ (ℕ →₀ ℝ), (∀ x, x ≠ 0 → 0 ≤ g x → 0 < f x) ∧
      ¬ ∃ lam : ℝ, 0 ≤ lam ∧ (f - lam • g).PosDef := by
  refine ⟨finslerCounterF, -finslerCounterG, fun x hx hgx => ?_, ?_⟩
  · rw [QuadraticMap.neg_apply] at hgx
    exact finslerCounter_pos_on_null x hx
      (le_antisymm (by linarith) (finslerCounterG_nonneg x))
  · rintro ⟨lam, -, hpd⟩
    refine finslerCounter_not_posDef lam fun x hx => ?_
    have h1 := hpd x hx
    rw [QuadraticMap.sub_apply, QuadraticMap.smul_apply, QuadraticMap.neg_apply,
      smul_eq_mul] at h1
    rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, smul_eq_mul]
    linarith

/-! ## Section 3: Calabi's Theorem (`dim ≥ 3`) & Sharpness Witnesses -/

section Calabi

variable {V : Type*} [AddCommGroup V] [Module ℝ V]

/-- A quadratic form on the span of two vectors:
`f (a • x + b • y) = a ^ 2 * f x + b ^ 2 * f y + a * b * polar f x y`. -/
theorem quadForm_plane (f : QuadraticForm ℝ V) (x y : V) (a b : ℝ) :
    f (a • x + b • y) = a ^ 2 * f x + b ^ 2 * f y + a * b * polar f x y := by
  rw [QuadraticMap.map_add (⇑f) (a • x) (b • y), QuadraticMap.map_smul, QuadraticMap.map_smul,
    polar_smul_left, polar_smul_right]
  simp only [smul_eq_mul]
  ring

/-- A quadratic form on the span of three vectors: `f (a • x + b • y + c • z)` expanded in `f x`,
`f y`, `f z` and the polar values `polar f x y`, `polar f x z`, `polar f y z`. -/
theorem quadForm_space (f : QuadraticForm ℝ V) (x y z : V) (a b c : ℝ) :
    f (a • x + b • y + c • z) = a ^ 2 * f x + b ^ 2 * f y + c ^ 2 * f z + a * b * polar f x y
      + a * c * polar f x z + b * c * polar f y z := by
  rw [QuadraticMap.map_add (⇑f) (a • x + b • y) (c • z), quadForm_plane, QuadraticMap.map_smul,
    polar_add_left, polar_smul_left, polar_smul_right, polar_smul_left, polar_smul_right]
  simp only [smul_eq_mul]
  ring

/-- Common zero on a null plane. Suppose `g x = g y = 0` and `polar g x y = 0`, so that `g` vanishes
on the span of `x` and `y`. If `f x > 0 > f y`, then `f` and `g` have a common nonzero zero. -/
theorem common_zero_of_null_plane (f g : QuadraticForm ℝ V) {x y : V} (hgx : g x = 0)
    (hgy : g y = 0) (hxy : polar g x y = 0) (hfx : 0 < f x) (hfy : f y < 0) :
    ∃ v : V, v ≠ 0 ∧ f v = 0 ∧ g v = 0 := by
  have hdisc : 0 ≤ discrim (f x) (polar f x y) (f y) := by
    unfold discrim
    nlinarith [sq_nonneg (polar f x y)]
  obtain ⟨a, ha⟩ := exists_quadratic_eq_zero hfx.ne'
    ⟨Real.sqrt _, (Real.mul_self_sqrt hdisc).symm⟩
  refine ⟨a • x + (1 : ℝ) • y, fun h0 => ?_, ?_, ?_⟩
  · have hy : y = (-a) • x := by
      rw [one_smul] at h0
      rw [eq_neg_of_add_eq_zero_right h0, neg_smul]
    have : f y = a ^ 2 * f x := by
      rw [hy, QuadraticMap.map_smul, smul_eq_mul]
      ring
    nlinarith [sq_nonneg a]
  · rw [quadForm_plane]
    linear_combination ha
  · rw [quadForm_plane, hgx, hgy, hxy]
    ring

/-- In dimension at least three, two vectors do not span the space. -/
theorem exists_not_mem_span_pair (hV : 3 ≤ Module.finrank ℝ V) (x y : V) :
    ∃ w : V, w ∉ Submodule.span ℝ ({x, y} : Set V) := by
  classical
  by_contra hcon
  have htop : Submodule.span ℝ ({x, y} : Set V) = ⊤ :=
    Submodule.eq_top_iff'.mpr fun w => not_not.mp fun hw => hcon ⟨w, hw⟩
  have h1 : Set.finrank ℝ ((({x, y} : Finset V)) : Set V) ≤ ({x, y} : Finset V).card :=
    finrank_span_finset_le_card _
  have h2 : ({x, y} : Finset V).card ≤ 2 := Finset.card_le_two
  have h3 : Set.finrank ℝ ((({x, y} : Finset V)) : Set V) = Module.finrank ℝ V := by
    rw [Set.finrank, Finset.coe_pair, htop, finrank_top]
  omega

/-- Calabi's constant-sign lemma. Let `finrank ℝ V ≥ 3`. If `x` and `y` are zeros of `g` with
`f x > 0 > f y`, then `f` and `g` have a common nonzero zero. -/
theorem calabi_common_zero (hV : 3 ≤ Module.finrank ℝ V) (f g : QuadraticForm ℝ V) {x y : V}
    (hgx : g x = 0) (hgy : g y = 0) (hfx : 0 < f x) (hfy : f y < 0) :
    ∃ v : V, v ≠ 0 ∧ f v = 0 ∧ g v = 0 := by
  by_cases hβ : polar g x y = 0
  · exact common_zero_of_null_plane f g hgx hgy hβ hfx hfy
  obtain ⟨w, hw⟩ := exists_not_mem_span_pair hV x y
  obtain ⟨z, hzdef⟩ : ∃ z : V,
      z = w - (polar g w y / polar g x y) • x - (polar g w x / polar g x y) • y := ⟨_, rfl⟩
  have hgxx : polar g x x = 0 := by rw [polar_self, hgx, smul_zero]
  have hgyy : polar g y y = 0 := by rw [polar_self, hgy, smul_zero]
  have hzx : polar g z x = 0 := by
    rw [hzdef, polar_sub_left, polar_sub_left, polar_smul_left, polar_smul_left, hgxx,
      polar_comm (⇑g) y x]
    simp only [smul_eq_mul]
    field_simp
    ring
  have hzy : polar g z y = 0 := by
    rw [hzdef, polar_sub_left, polar_sub_left, polar_smul_left, polar_smul_left, hgyy]
    simp only [smul_eq_mul]
    field_simp
    ring
  have hxmem : x ∈ Submodule.span ℝ ({x, y} : Set V) := Submodule.subset_span (by simp)
  have hymem : y ∈ Submodule.span ℝ ({x, y} : Set V) := Submodule.subset_span (by simp)
  have hz : z ∉ Submodule.span ℝ ({x, y} : Set V) := by
    intro hzmem
    apply hw
    have hwz : w = z + (polar g w y / polar g x y) • x + (polar g w x / polar g x y) • y := by
      rw [hzdef]
      abel
    rw [hwz]
    exact Submodule.add_mem _ (Submodule.add_mem _ hzmem (Submodule.smul_mem _ _ hxmem))
      (Submodule.smul_mem _ _ hymem)
  have hz0 : z ≠ 0 := fun h => hz (h ▸ Submodule.zero_mem _)
  by_cases hγ : g z = 0
  · rcases lt_trichotomy (f z) 0 with h | h | h
    · exact common_zero_of_null_plane f g hgx hγ (by rw [polar_comm]; exact hzx) hfx h
    · exact ⟨z, hz0, h, hγ⟩
    · exact common_zero_of_null_plane f g hγ hgy hzy h hfy
  · obtain ⟨κ, hκ⟩ : ∃ κ : ℝ, κ = -(g z) / polar g x y := ⟨_, rfl⟩
    have hκ0 : κ ≠ 0 := by
      rw [hκ]
      exact div_ne_zero (neg_ne_zero.mpr hγ) hβ
    have hκβ : κ * polar g x y = -(g z) := by
      rw [hκ]
      field_simp
    obtain ⟨v, hv⟩ : ∃ v : ℝ → V,
        ∀ s, v s = (1 - s) ^ 2 • x + (κ * s ^ 2) • y + (s * (1 - s)) • z :=
      ⟨fun s => (1 - s) ^ 2 • x + (κ * s ^ 2) • y + (s * (1 - s)) • z, fun _ => rfl⟩
    have hgv : ∀ s, g (v s) = 0 := by
      intro s
      rw [hv, quadForm_space, hgx, hgy, polar_comm (⇑g) x z, hzx, polar_comm (⇑g) y z, hzy]
      linear_combination ((1 - s) ^ 2 * s ^ 2) * hκβ
    have hfv : (fun s => f (v s)) = fun s => ((1 - s) ^ 2) ^ 2 * f x + (κ * s ^ 2) ^ 2 * f y
        + (s * (1 - s)) ^ 2 * f z + (1 - s) ^ 2 * (κ * s ^ 2) * polar f x y
        + (1 - s) ^ 2 * (s * (1 - s)) * polar f x z + κ * s ^ 2 * (s * (1 - s)) * polar f y z := by
      funext s
      rw [hv, quadForm_space]
    have hcont : Continuous fun s => f (v s) := by
      rw [hfv]
      fun_prop
    have h0 : f (v 0) = f x := by
      have := congrFun hfv 0
      rw [this]
      ring
    have h1 : f (v 1) = κ ^ 2 * f y := by
      have := congrFun hfv 1
      rw [this]
      ring
    have hκ2 : 0 < κ ^ 2 := lt_of_le_of_ne (sq_nonneg κ) (Ne.symm (pow_ne_zero 2 hκ0))
    have h1neg : f (v 1) < 0 := by
      rw [h1]
      exact mul_neg_of_pos_of_neg hκ2 hfy
    obtain ⟨s, ⟨-, -⟩, hfs⟩ := intermediate_value_Icc' (zero_le_one' ℝ) hcont.continuousOn
      ⟨h1neg.le, by rw [h0]; exact hfx.le⟩
    simp only at hfs
    have hs0 : s ≠ 0 := by
      rintro rfl
      rw [h0] at hfs
      linarith
    have hs1 : s ≠ 1 := by
      rintro rfl
      linarith
    refine ⟨v s, fun hv0 => hz ?_, hfs, hgv s⟩
    have hc : s * (1 - s) ≠ 0 := mul_ne_zero hs0 (sub_ne_zero.mpr (Ne.symm hs1))
    rw [hv] at hv0
    have hcz : (s * (1 - s)) • z = -((1 - s) ^ 2 • x + (κ * s ^ 2) • y) :=
      eq_neg_of_add_eq_zero_right hv0
    rw [← Submodule.smul_mem_iff _ hc, hcz]
    exact Submodule.neg_mem _
      (Submodule.add_mem _ (Submodule.smul_mem _ _ hxmem) (Submodule.smul_mem _ _ hymem))

/-- Calabi's theorem (1964). Let `finrank ℝ V ≥ 3`. Then `f` and `g` have no common nonzero zero iff
`a • f + b • g` is positive definite for some real `a`, `b`. -/
theorem calabi (hV : 3 ≤ Module.finrank ℝ V) (f g : QuadraticForm ℝ V) :
    (∀ x, f x = 0 → g x = 0 → x = 0) ↔ ∃ a b : ℝ, (a • f + b • g).PosDef := by
  haveI : FiniteDimensional ℝ V := Module.finite_of_finrank_pos (by omega)
  constructor
  · intro h
    by_cases hpos : ∀ x, x ≠ 0 → g x = 0 → 0 < f x
    · obtain ⟨μ, hμ⟩ := (finsler_lemma f g).mp hpos
      exact ⟨1, μ, by rwa [one_smul]⟩
    · obtain ⟨x, hx0, hgx, hfx⟩ : ∃ x, x ≠ 0 ∧ g x = 0 ∧ f x ≤ 0 := by
        by_contra hcon
        apply hpos
        intro x hx0 hgx
        by_contra hfx
        exact hcon ⟨x, hx0, hgx, not_lt.mp hfx⟩
      have hfx' : f x < 0 := lt_of_le_of_ne hfx fun h0 => hx0 (h x h0 hgx)
      have hneg : ∀ y, y ≠ 0 → g y = 0 → 0 < (-f) y := by
        intro y hy0 hgy
        rw [QuadraticMap.neg_apply, neg_pos]
        rcases lt_trichotomy (f y) 0 with hlt | heq | hgt
        · exact hlt
        · exact absurd (h y heq hgy) hy0
        · obtain ⟨v, hv0, hfv, hgv⟩ := calabi_common_zero hV f g hgy hgx hgt hfx'
          exact absurd (h v hfv hgv) hv0
      obtain ⟨μ, hμ⟩ := (finsler_lemma (-f) g).mp hneg
      refine ⟨-1, μ, fun y hy => ?_⟩
      have h1 := hμ y hy
      rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, QuadraticMap.neg_apply] at h1
      rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, QuadraticMap.smul_apply]
      simp only [smul_eq_mul] at h1 ⊢
      linarith
  · rintro ⟨a, b, hpd⟩ x hfx hgx
    by_contra hx
    have := hpd x hx
    rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, QuadraticMap.smul_apply, hfx, hgx] at this
    simp at this

/-- Calabi's theorem fails in dimension two. On `Fin 2 → ℝ`, `f x = x 0 ^ 2 - x 1 ^ 2` and
`g x = x 0 * x 1` have no common nonzero zero, but no real combination `a • f + b • g` is positive
definite. -/
theorem calabi_fails_dim_two :
    ∃ f g : QuadraticForm ℝ (Fin 2 → ℝ), (∀ x, f x = 0 → g x = 0 → x = 0) ∧
      ¬ ∃ a b : ℝ, (a • f + b • g).PosDef := by
  let p : QuadraticForm ℝ (Fin 2 → ℝ) := linMulLin (LinearMap.proj 0) (LinearMap.proj 0)
  let q : QuadraticForm ℝ (Fin 2 → ℝ) := linMulLin (LinearMap.proj 1) (LinearMap.proj 1)
  let r : QuadraticForm ℝ (Fin 2 → ℝ) := linMulLin (LinearMap.proj 0) (LinearMap.proj 1)
  have hp : ∀ x, p x = x 0 * x 0 := fun _ => rfl
  have hq : ∀ x, q x = x 1 * x 1 := fun _ => rfl
  have hr : ∀ x, r x = x 0 * x 1 := fun _ => rfl
  refine ⟨p - q, r, fun x hf hg => ?_, ?_⟩
  · rw [QuadraticMap.sub_apply, hp, hq] at hf
    rw [hr] at hg
    have h4 : (x 0 * x 0) * (x 0 * x 0) = 0 := by
      calc (x 0 * x 0) * (x 0 * x 0) = (x 0 * x 0) * (x 1 * x 1) := by rw [sub_eq_zero.mp hf]
        _ = (x 0 * x 1) * (x 0 * x 1) := by ring
        _ = 0 := by rw [hg, mul_zero]
    have h0 : x 0 = 0 := mul_self_eq_zero.mp (mul_self_eq_zero.mp h4)
    have h1 : x 1 = 0 := mul_self_eq_zero.mp (by rw [← sub_eq_zero.mp hf, h0, mul_zero])
    funext i
    fin_cases i
    · exact h0
    · exact h1
  · rintro ⟨a, b, hpd⟩
    have e0 := hpd ![1, 0] (fun h => by simpa using congrFun h 0)
    have e1 := hpd ![0, 1] (fun h => by simpa using congrFun h 1)
    simp only [QuadraticMap.add_apply, QuadraticMap.smul_apply, QuadraticMap.sub_apply, hp, hq,
      hr, smul_eq_mul] at e0 e1
    norm_num at e0 e1
    linarith

/-- Calabi's theorem is a statement about two forms. On `Fin 3 → ℝ`, the three forms
`x 0 ^ 2 - x 1 ^ 2`, `x 0 * x 1` and `x 2 ^ 2` have no common nonzero zero, but no real combination
of them is positive definite. -/
theorem calabi_fails_three_forms :
    ∃ f g h : QuadraticForm ℝ (Fin 3 → ℝ), (∀ x, f x = 0 → g x = 0 → h x = 0 → x = 0) ∧
      ¬ ∃ a b c : ℝ, (a • f + b • g + c • h).PosDef := by
  let p : QuadraticForm ℝ (Fin 3 → ℝ) := linMulLin (LinearMap.proj 0) (LinearMap.proj 0)
  let q : QuadraticForm ℝ (Fin 3 → ℝ) := linMulLin (LinearMap.proj 1) (LinearMap.proj 1)
  let r : QuadraticForm ℝ (Fin 3 → ℝ) := linMulLin (LinearMap.proj 0) (LinearMap.proj 1)
  let u : QuadraticForm ℝ (Fin 3 → ℝ) := linMulLin (LinearMap.proj 2) (LinearMap.proj 2)
  have hp : ∀ x, p x = x 0 * x 0 := fun _ => rfl
  have hq : ∀ x, q x = x 1 * x 1 := fun _ => rfl
  have hr : ∀ x, r x = x 0 * x 1 := fun _ => rfl
  have hu : ∀ x, u x = x 2 * x 2 := fun _ => rfl
  refine ⟨p - q, r, u, fun x hf hg hh => ?_, ?_⟩
  · rw [QuadraticMap.sub_apply, hp, hq] at hf
    rw [hr] at hg
    rw [hu] at hh
    have h4 : (x 0 * x 0) * (x 0 * x 0) = 0 := by
      calc (x 0 * x 0) * (x 0 * x 0) = (x 0 * x 0) * (x 1 * x 1) := by rw [sub_eq_zero.mp hf]
        _ = (x 0 * x 1) * (x 0 * x 1) := by ring
        _ = 0 := by rw [hg, mul_zero]
    have h0 : x 0 = 0 := mul_self_eq_zero.mp (mul_self_eq_zero.mp h4)
    have h1 : x 1 = 0 := mul_self_eq_zero.mp (by rw [← sub_eq_zero.mp hf, h0, mul_zero])
    have h2 : x 2 = 0 := mul_self_eq_zero.mp hh
    funext i
    fin_cases i
    · exact h0
    · exact h1
    · exact h2
  · rintro ⟨a, b, c, hpd⟩
    have e0 := hpd ![1, 0, 0] (fun h => by simpa using congrFun h 0)
    have e1 := hpd ![0, 1, 0] (fun h => by simpa using congrFun h 1)
    simp only [QuadraticMap.add_apply, QuadraticMap.smul_apply, QuadraticMap.sub_apply, hp, hq,
      hr, hu, smul_eq_mul] at e0 e1
    simp at e0 e1
    linarith

/-- Calabi's theorem fails on an infinite-dimensional space. On `ℕ →₀ ℝ`, `finslerCounterF` and
`finslerCounterG` have no common nonzero zero, but no real combination of them is positive
definite. -/
theorem calabi_fails_infinite_dim :
    ∃ f g : QuadraticForm ℝ (ℕ →₀ ℝ), (∀ x, f x = 0 → g x = 0 → x = 0) ∧
      ¬ ∃ a b : ℝ, (a • f + b • g).PosDef := by
  refine ⟨finslerCounterF, finslerCounterG, fun x hf hg => ?_, ?_⟩
  · by_contra hx
    have := finslerCounter_pos_on_null x hx hg
    rw [hf] at this
    exact lt_irrefl 0 this
  · rintro ⟨a, b, hpd⟩
    have hF1 : finslerCounterF (Finsupp.single 0 1) = 1 := by
      rw [finslerCounterF_apply, coordSum_single]
      norm_num
    have hG1 : finslerCounterG (Finsupp.single 0 1) = 0 := by
      simp [finslerCounterG, invWeightBilin_single]
    have h1 := hpd (Finsupp.single 0 1) (by simp)
    rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, QuadraticMap.smul_apply, smul_eq_mul,
      smul_eq_mul, hF1, hG1] at h1
    have ha : 0 < a := by linarith
    refine finslerCounter_not_posDef (b / a) fun x hx => ?_
    have h2 := hpd x hx
    rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, QuadraticMap.smul_apply, smul_eq_mul,
      smul_eq_mul] at h2
    rw [QuadraticMap.add_apply, QuadraticMap.smul_apply, smul_eq_mul]
    have e : finslerCounterF x + b / a * finslerCounterG x
        = (a * finslerCounterF x + b * finslerCounterG x) / a := by
      field_simp
    rw [e]
    exact div_pos h2 ha

end Calabi

/-! ## Section 4: Quadratic Readouts on a Ball & Trust-Region Optimality -/

section Ball

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- The quadratic form `x ↦ ⟪x, A x⟫` of a linear operator `A`. -/
noncomputable def opQuadForm (A : E →ₗ[ℝ] E) : QuadraticForm ℝ E :=
  LinearMap.BilinMap.toQuadraticMap ((innerₗ E).compl₂ A)

/-- `opQuadForm A x = ⟪x, A x⟫`. -/
theorem opQuadForm_apply (A : E →ₗ[ℝ] E) (x : E) : opQuadForm A x = inner ℝ x (A x) := by
  simp [opQuadForm]

/-- The quadratic readout margin `quadReadout A g κ x = ⟪x, A x⟫ + 2 * ⟪g, x⟫ + κ`. -/
noncomputable def quadReadout (A : E →ₗ[ℝ] E) (g : E) (κ : ℝ) (x : E) : ℝ :=
  inner ℝ x (A x) + 2 * inner ℝ g x + κ

/-- `quadReadout A g κ` as a quadratic function `Q x + ℓ x + κ`, with `Q = opQuadForm A` and
`ℓ = 2 ⟪g, ·⟫`. -/
theorem quadReadout_eq (A : E →ₗ[ℝ] E) (g : E) (κ : ℝ) (x : E) :
    quadReadout A g κ x = opQuadForm A x + ((2 : ℝ) • innerₗ E g) x + κ := by
  simp [quadReadout, opQuadForm_apply]

/-- The ball constraint as a quadratic function:
`-‖x‖ ^ 2 + 2 ⟪x₀, x⟫ + (r ^ 2 - ‖x₀‖ ^ 2) = r ^ 2 - ‖x - x₀‖ ^ 2`. -/
theorem ball_constraint_eq (x₀ x : E) (r : ℝ) :
    (-normSqForm) x + ((2 : ℝ) • innerₗ E x₀) x + (r ^ 2 - ‖x₀‖ ^ 2) = r ^ 2 - ‖x - x₀‖ ^ 2 := by
  rw [QuadraticMap.neg_apply, normSqForm_apply, norm_sub_sq_real]
  simp [real_inner_comm]
  ring

omit [InnerProductSpace ℝ E] in
/-- Membership in a closed ball, squared: for `0 ≤ r`,
`x ∈ closedBall x₀ r ↔ ‖x - x₀‖ ^ 2 ≤ r ^ 2`. -/
theorem mem_closedBall_iff_sq {x₀ x : E} {r : ℝ} (hr : 0 ≤ r) :
    x ∈ Metric.closedBall x₀ r ↔ ‖x - x₀‖ ^ 2 ≤ r ^ 2 := by
  rw [Metric.mem_closedBall, dist_eq_norm, sq_le_sq₀ (norm_nonneg _) hr]

/-- The S-lemma on a ball, in any real inner product space. For `r > 0`, `c ≤ quadReadout A g κ`
on the closed ball `B(x₀, r)` iff `c ≤ quadReadout A g κ x + μ * (‖x - x₀‖ ^ 2 - r ^ 2)` for all
`x`, for some `μ ≥ 0`. Neither symmetry of `A` nor finite dimension is assumed. -/
theorem quadReadout_ball_threshold_iff (A : E →ₗ[ℝ] E) (g x₀ : E) (κ c : ℝ) {r : ℝ}
    (hr : 0 < r) :
    (∀ x ∈ Metric.closedBall x₀ r, c ≤ quadReadout A g κ x) ↔
      ∃ μ : ℝ, 0 ≤ μ ∧ ∀ x : E, c ≤ quadReadout A g κ x + μ * (‖x - x₀‖ ^ 2 - r ^ 2) := by
  constructor
  · intro h
    have hslater : ∃ x', 0 < (-normSqForm) x' + ((2 : ℝ) • innerₗ E x₀) x' + (r ^ 2 - ‖x₀‖ ^ 2) :=
      ⟨x₀, by
        rw [ball_constraint_eq, sub_self, norm_zero, zero_pow two_ne_zero, sub_zero]
        exact pow_pos hr 2⟩
    obtain ⟨lam, hlam, hle⟩ := (s_lemma (opQuadForm A) (-normSqForm) ((2 : ℝ) • innerₗ E g)
      ((2 : ℝ) • innerₗ E x₀) (κ - c) (r ^ 2 - ‖x₀‖ ^ 2) hslater).mp fun x hx => by
        rw [ball_constraint_eq] at hx
        have := h x ((mem_closedBall_iff_sq hr.le).mpr (by linarith))
        rw [quadReadout_eq] at this
        linarith
    refine ⟨lam, hlam, fun x => ?_⟩
    have := hle x
    rw [ball_constraint_eq] at this
    rw [quadReadout_eq]
    linarith
  · rintro ⟨μ, hμ, h⟩ x hx
    have hx' := (mem_closedBall_iff_sq hr.le).mp hx
    have := h x
    nlinarith [mul_nonneg hμ (sub_nonneg.mpr hx')]

/-- Expansion of `quadReadout` around a point, for symmetric `A`:
`quadReadout A g κ (xs + d) = quadReadout A g κ xs + 2 * ⟪d, A xs + g⟫ + ⟪d, A d⟫`. -/
theorem quadReadout_add (A : E →ₗ[ℝ] E) (hA : A.IsSymmetric) (g : E) (κ : ℝ) (xs d : E) :
    quadReadout A g κ (xs + d) =
      quadReadout A g κ xs + 2 * inner ℝ d (A xs + g) + inner ℝ d (A d) := by
  have h1 : inner ℝ xs (A d) = inner ℝ d (A xs) := by
    rw [← hA xs d, real_inner_comm]
  have h2 : inner ℝ g d = inner ℝ d g := real_inner_comm _ _
  simp only [quadReadout, map_add, inner_add_left, inner_add_right]
  rw [h1, h2]
  ring

/-- A scalar lemma: if `0 ≤ 2 * t * b + t ^ 2 * a` for every real `t`, then `b = 0` and `0 ≤ a`. -/
theorem linear_coeff_eq_zero_of_forall {a b : ℝ} (h : ∀ t : ℝ, 0 ≤ 2 * t * b + t ^ 2 * a) :
    b = 0 ∧ 0 ≤ a := by
  have ha : 0 ≤ a := by
    have h1 := h 1
    have h2 := h (-1)
    nlinarith
  refine ⟨?_, ha⟩
  by_contra hb
  have hpos : 0 < a + 1 := by linarith
  have h3 := h (-b / (a + 1))
  have key : 2 * (-b / (a + 1)) * b + (-b / (a + 1)) ^ 2 * a
      = -(b ^ 2 * (a + 2)) / (a + 1) ^ 2 := by
    field_simp
    ring
  rw [key] at h3
  have hb2 : 0 < b ^ 2 * (a + 2) :=
    mul_pos (lt_of_le_of_ne (sq_nonneg b) (Ne.symm (pow_ne_zero 2 hb))) (by linarith)
  have : -(b ^ 2 * (a + 2)) / (a + 1) ^ 2 < 0 :=
    div_neg_of_neg_of_pos (by linarith) (by positivity)
  linarith

/-- Trust-region optimality (Gay 1981; Moré and Sorensen 1983), in any real inner product space.
Let `A` be symmetric, `r > 0` and `‖xs‖ ≤ r`. Then `xs` minimizes `quadReadout A g κ` on the
closed ball `B(0, r)` iff some `μ ≥ 0` satisfies `A xs + g = -(μ • xs)`,
`μ * (r ^ 2 - ‖xs‖ ^ 2) = 0` and `0 ≤ ⟪d, A d⟫ + μ * ‖d‖ ^ 2` for every `d`. -/
theorem trust_region_isMinOn_iff (A : E →ₗ[ℝ] E) (hA : A.IsSymmetric) (g : E) (κ : ℝ) {r : ℝ}
    (hr : 0 < r) {xs : E} (hxs : ‖xs‖ ≤ r) :
    IsMinOn (quadReadout A g κ) (Metric.closedBall 0 r) xs ↔
      ∃ μ : ℝ, 0 ≤ μ ∧ A xs + g = -(μ • xs) ∧ μ * (r ^ 2 - ‖xs‖ ^ 2) = 0 ∧
        ∀ d : E, 0 ≤ inner ℝ d (A d) + μ * ‖d‖ ^ 2 := by
  have hxs2 : ‖xs‖ ^ 2 ≤ r ^ 2 := pow_le_pow_left₀ (norm_nonneg _) hxs 2
  constructor
  · intro hmin
    obtain ⟨μ, hμ, hcert⟩ := (quadReadout_ball_threshold_iff A g 0 κ (quadReadout A g κ xs) hr).mp
      fun x hx => isMinOn_iff.mp hmin x hx
    simp only [sub_zero] at hcert
    have hslack : μ * (r ^ 2 - ‖xs‖ ^ 2) = 0 := by
      have := hcert xs
      nlinarith [mul_nonneg hμ (sub_nonneg.mpr hxs2)]
    have hglob : ∀ d : E, ∀ t : ℝ,
        0 ≤ 2 * t * inner ℝ d (A xs + g + μ • xs) + t ^ 2 * (inner ℝ d (A d) + μ * ‖d‖ ^ 2) := by
      intro d t
      have h1 := hcert (xs + t • d)
      rw [quadReadout_add A hA, norm_add_sq_real] at h1
      have e1 : inner ℝ (t • d) (A xs + g) = t * inner ℝ d (A xs + g) := real_inner_smul_left _ _ _
      have e2 : inner ℝ (t • d) (A (t • d)) = t ^ 2 * inner ℝ d (A d) := by
        rw [map_smul, real_inner_smul_left, real_inner_smul_right]
        ring
      have e3 : inner ℝ xs (t • d) = t * inner ℝ d xs := by
        rw [real_inner_smul_right, real_inner_comm]
      have e4 : ‖t • d‖ ^ 2 = t ^ 2 * ‖d‖ ^ 2 := by
        rw [norm_smul, mul_pow, Real.norm_eq_abs, sq_abs]
      have e5 : inner ℝ d (A xs + g + μ • xs) = inner ℝ d (A xs + g) + μ * inner ℝ d xs := by
        rw [inner_add_right, real_inner_smul_right]
      rw [e1, e2, e3, e4] at h1
      rw [e5]
      nlinarith
    obtain ⟨hw0, -⟩ := linear_coeff_eq_zero_of_forall (hglob (A xs + g + μ • xs))
    have hw : A xs + g + μ • xs = 0 := inner_self_eq_zero.mp hw0
    refine ⟨μ, hμ, ?_, hslack, fun d => (linear_coeff_eq_zero_of_forall (hglob d)).2⟩
    rw [eq_neg_iff_add_eq_zero]
    exact hw
  · rintro ⟨μ, hμ, hstat, hslack, hpsd⟩
    refine isMinOn_iff.mpr fun x hx => ?_
    have hx2 : ‖x‖ ^ 2 ≤ r ^ 2 := by
      rw [mem_closedBall_zero_iff] at hx
      exact pow_le_pow_left₀ (norm_nonneg _) hx 2
    have hxd : xs + (x - xs) = x := by abel
    have hexp := quadReadout_add A hA g κ xs (x - xs)
    rw [hxd, hstat, inner_neg_right, real_inner_smul_right] at hexp
    have hn := norm_add_sq_real xs (x - xs)
    rw [hxd] at hn
    have h1 := hpsd (x - xs)
    have hc : inner ℝ xs (x - xs) = inner ℝ (x - xs) xs := real_inner_comm _ _
    nlinarith [mul_nonneg hμ (sub_nonneg.mpr hx2)]

/-- The rotation `(s 0, s 1) ↦ (s 1, -s 0)` on `EuclideanSpace ℝ (Fin 2)`. -/
noncomputable def rotOp : EuclideanSpace ℝ (Fin 2) →ₗ[ℝ] EuclideanSpace ℝ (Fin 2) where
  toFun x := WithLp.toLp 2 ![x 1, -x 0]
  map_add' x y := by
    ext i
    fin_cases i <;> simp
    ring
  map_smul' c x := by
    ext i
    fin_cases i <;> simp

/-- `⟪x, rotOp x⟫ = 0`. -/
theorem rotOp_inner_self (x : EuclideanSpace ℝ (Fin 2)) : inner ℝ x (rotOp x) = 0 := by
  rw [PiLp.inner_apply, Fin.sum_univ_two]
  simp [rotOp]
  ring

/-- Symmetry cannot be dropped from `trust_region_isMinOn_iff`. For the rotation `rotOp`, `g = 0`
and `κ = 0`, the readout `quadReadout rotOp 0 0` vanishes identically, so `xs = (1, 0)` minimizes
it on the closed unit ball; but no `μ` satisfies `rotOp xs = -(μ • xs)`. -/
theorem trust_region_fails_without_symmetry :
    ∃ (A : EuclideanSpace ℝ (Fin 2) →ₗ[ℝ] EuclideanSpace ℝ (Fin 2)) (xs : EuclideanSpace ℝ (Fin 2)),
      ‖xs‖ ≤ 1 ∧ IsMinOn (quadReadout A 0 0) (Metric.closedBall 0 1) xs ∧
        ¬ ∃ μ : ℝ, 0 ≤ μ ∧ A xs + 0 = -(μ • xs) ∧ μ * (1 ^ 2 - ‖xs‖ ^ 2) = 0 ∧
          ∀ d, 0 ≤ inner ℝ d (A d) + μ * ‖d‖ ^ 2 := by
  refine ⟨rotOp, WithLp.toLp 2 ![1, 0], ?_, ?_, ?_⟩
  · rw [EuclideanSpace.norm_eq, Fin.sum_univ_two]
    simp
  · refine isMinOn_iff.mpr fun x _ => ?_
    simp [quadReadout, rotOp_inner_self]
  · rintro ⟨μ, -, hstat, -⟩
    have := congrArg (fun v : EuclideanSpace ℝ (Fin 2) => v 1) hstat
    simp [rotOp] at this

/-- The hypothesis `0 < r` of `quadReadout_ball_threshold_iff` cannot be relaxed to `r = 0`. On `ℝ`
with `A = 0`, `g = 1 / 2` and `κ = 0`, the readout is `x`, which is `0` on `closedBall 0 0`; but
`x + μ * x ^ 2` is negative at `x = -1 / (μ + 1)` for every `μ ≥ 0`. -/
theorem ball_threshold_fails_zero_radius :
    (∀ x ∈ Metric.closedBall (0 : ℝ) 0, (0 : ℝ) ≤ quadReadout (0 : ℝ →ₗ[ℝ] ℝ) (1 / 2) 0 x) ∧
      ¬ ∃ μ : ℝ, 0 ≤ μ ∧ ∀ x : ℝ,
        0 ≤ quadReadout (0 : ℝ →ₗ[ℝ] ℝ) (1 / 2) 0 x + μ * (‖x - 0‖ ^ 2 - 0 ^ 2) := by
  have hq : ∀ x : ℝ, quadReadout (0 : ℝ →ₗ[ℝ] ℝ) (1 / 2) 0 x = x := by
    intro x
    simp [quadReadout]
    ring
  refine ⟨fun x hx => ?_, ?_⟩
  · rw [Metric.mem_closedBall, dist_zero_right, norm_le_zero_iff] at hx
    rw [hq, hx]
  · rintro ⟨μ, hμ, h⟩
    have h1 := h (-1 / (μ + 1))
    rw [hq, sub_zero, Real.norm_eq_abs, sq_abs] at h1
    have hpos : 0 < μ + 1 := by linarith
    have e : -1 / (μ + 1) + μ * ((-1 / (μ + 1)) ^ 2 - 0 ^ 2) = -1 / (μ + 1) ^ 2 := by
      field_simp
      ring
    rw [e] at h1
    have : -1 / (μ + 1) ^ 2 < 0 := div_neg_of_neg_of_pos (by norm_num) (by positivity)
    linarith

end Ball

/-! ## Section 5: Exact Two-Contrast Operator Converses of Sylvester Obstructions -/

section TwoContrast

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Exact quadratic shift of any symmetric operator under additive steering. -/
theorem symOp_quadratic_shift_exact {H : E →ₗ[ℝ] E} (hH : H.IsSymmetric) (x s : E) (α : ℝ) :
    inner ℝ (x + α • s) (H (x + α • s)) - inner ℝ x (H x) =
      2 * α * inner ℝ x (H s) + α ^ 2 * inner ℝ s (H s) := by
  rw [map_add, map_smul, inner_add_left, inner_add_right, inner_add_right,
    real_inner_smul_left, real_inner_smul_left, real_inner_smul_right, real_inner_smul_right]
  have hsym : inner ℝ s (H x) = inner ℝ x (H s) := by
    rw [← real_inner_comm s (H x), hH x s]
  rw [hsym]
  ring

/-- Zero quadratic collateral holds for all `α : ℝ` iff both cross and self terms vanish. -/
theorem symOp_quadratic_shift_zero_iff {H : E →ₗ[ℝ] E} (hH : H.IsSymmetric) (x s : E) :
    (∀ α : ℝ, inner ℝ (x + α • s) (H (x + α • s)) = inner ℝ x (H x)) ↔
      (inner ℝ x (H s) = 0 ∧ inner ℝ s (H s) = 0) := by
  constructor
  · intro hall
    have h1 := symOp_quadratic_shift_exact hH x s 1
    have hm1 := symOp_quadratic_shift_exact hH x s (-1)
    rw [hall 1, sub_self] at h1
    rw [hall (-1), sub_self] at hm1
    exact ⟨by linarith, by linarith⟩
  · rintro ⟨h1, h2⟩ α
    have h := symOp_quadratic_shift_exact hH x s α
    rw [h1, h2] at h
    linarith

/-- Exact zero-second-order-collateral cone at state `x`: `{s | ⟪x, H s⟫ = 0 ∧ ⟪s, H s⟫ = 0}`. -/
def zeroSecondOrderCone (H : E →ₗ[ℝ] E) (x : E) : Set E :=
  {s | inner ℝ x (H s) = 0 ∧ inner ℝ s (H s) = 0}

theorem zeroSecondOrderCone_iff_all_alpha_zero_collateral {H : E →ₗ[ℝ] E} (hSym : H.IsSymmetric)
    (x s : E) :
    s ∈ zeroSecondOrderCone H x ↔
      ∀ α : ℝ, inner ℝ (x + α • s) (H (x + α • s)) = inner ℝ x (H x) :=
  (symOp_quadratic_shift_zero_iff hSym x s).symm

/-- `H` is strictly positive definite on subspace `S`: `⟪u, H u⟫ > 0` for every nonzero `u ∈ S`. -/
def IsPosDefOn (H : E →ₗ[ℝ] E) (S : Submodule ℝ E) : Prop :=
  ∀ u ∈ S, u ≠ 0 → 0 < inner ℝ u (H u)

/-- `H` is strictly negative definite on subspace `S`: `⟪u, H u⟫ < 0` for every nonzero `u ∈ S`. -/
def IsNegDefOn (H : E →ₗ[ℝ] E) (S : Submodule ℝ E) : Prop :=
  ∀ u ∈ S, u ≠ 0 → inner ℝ u (H u) < 0

/-- `H` is strictly definite (either positive definite or negative definite) on subspace `S`. -/
def IsStrictDefiniteOn (H : E →ₗ[ℝ] E) (S : Submodule ℝ E) : Prop :=
  IsPosDefOn H S ∨ IsNegDefOn H S

/-- Weighted linear combination `∑_{j ∈ S_quad} lam j • H j` of linear operators. -/
noncomputable def weightedSumOp {κ : Type*} (S_quad : Finset κ) (lam : κ → ℝ)
    (H : κ → (E →ₗ[ℝ] E)) : E →ₗ[ℝ] E :=
  ∑ j ∈ S_quad, (lam j) • H j

theorem weightedSumOp_quadForm_eq {κ : Type*} (S_quad : Finset κ) (lam : κ → ℝ)
    (H : κ → (E →ₗ[ℝ] E)) (u : E) :
    inner ℝ u (weightedSumOp S_quad lam H u) = ∑ j ∈ S_quad, lam j * inner ℝ u (H j u) := by
  simp only [weightedSumOp, LinearMap.sum_apply, LinearMap.smul_apply, inner_sum,
    real_inner_smul_right]

/-- If `H` is strictly definite on `S`, no nonzero `s ∈ S` lies in `{s | ⟪s, H s⟫ = 0}`. -/
theorem definite_zero_collateral_impossible {H : E →ₗ[ℝ] E} {S : Submodule ℝ E}
    (hdef : IsStrictDefiniteOn H S) {s : E} (hs : s ∈ S) (h0 : inner ℝ s (H s) = 0) :
    s = 0 := by
  by_contra hne
  rcases hdef with hpos | hneg
  · linarith [hpos s hs hne]
  · linarith [hneg s hs hne]

/-- Multi-contrast simultaneous null-cone Sylvester obstruction: if any real combination
`∑ lam j • H j` is strictly definite on `S`, then `0` is the only simultaneous null vector in `S`. -/
theorem simultaneous_null_cone_sylvester_obstruction {κ : Type*} (S_quad : Finset κ)
    (H : κ → (E →ₗ[ℝ] E)) (S : Submodule ℝ E) (lam : κ → ℝ)
    (hdef : IsStrictDefiniteOn (weightedSumOp S_quad lam H) S)
    {s : E} (hs : s ∈ S) (h0 : ∀ j ∈ S_quad, inner ℝ s (H j s) = 0) :
    s = 0 :=
  definite_zero_collateral_impossible hdef hs <| by
    rw [weightedSumOp_quadForm_eq]
    exact Finset.sum_eq_zero fun j hj => by rw [h0 j hj, mul_zero]

/-- Multi-contrast simultaneous nonnegative-cone Sylvester obstruction: if a nonnegative combination
`∑ lam j • H j` is strictly negative definite on `S`, then no nonzero `s ∈ S` has `0 ≤ ⟪s, H j s⟫`
for all `j`. -/
theorem simultaneous_nonneg_cone_sylvester_obstruction {κ : Type*} (S_quad : Finset κ)
    (H : κ → (E →ₗ[ℝ] E)) (S : Submodule ℝ E) (lam : κ → ℝ)
    (hlam : ∀ j ∈ S_quad, 0 ≤ lam j)
    (hneg : IsNegDefOn (weightedSumOp S_quad lam H) S)
    {s : E} (hs : s ∈ S) (hnn : ∀ j ∈ S_quad, 0 ≤ inner ℝ s (H j s)) :
    s = 0 := by
  by_contra hne
  have hlt := hneg s hs hne
  rw [weightedSumOp_quadForm_eq] at hlt
  have hge : 0 ≤ ∑ j ∈ S_quad, lam j * inner ℝ s (H j s) :=
    Finset.sum_nonneg fun j hj => mul_nonneg (hlam j hj) (hnn j hj)
  linarith

/-- The quadratic form `s ↦ ⟪s, H s⟫` restricted to a subspace `S`. -/
noncomputable def restrictQuadForm (H : E →ₗ[ℝ] E) (S : Submodule ℝ E) : QuadraticForm ℝ S :=
  (opQuadForm H).comp S.subtype

/-- `restrictQuadForm H S s = ⟪s, H s⟫`. -/
theorem restrictQuadForm_apply (H : E →ₗ[ℝ] E) (S : Submodule ℝ E) (s : S) :
    restrictQuadForm H S s = inner ℝ (s : E) (H s) := by
  simp [restrictQuadForm, opQuadForm_apply]

/-- A two-term pencil of restricted forms is the restricted form of the weighted operator:
`(a • q₀ + b • q₁) s = ⟪s, weightedSumOp univ ![a, b] H s⟫`. -/
theorem restrictQuadForm_pencil_apply (H : Fin 2 → (E →ₗ[ℝ] E)) (S : Submodule ℝ E) (a b : ℝ)
    (s : S) :
    (a • restrictQuadForm (H 0) S + b • restrictQuadForm (H 1) S) s =
      inner ℝ (s : E) (weightedSumOp Finset.univ ![a, b] H s) := by
  rw [weightedSumOp_quadForm_eq, Fin.sum_univ_two]
  simp [restrictQuadForm_apply]

/-- The S-lemma in operator form on a subspace `S` of any dimension (no symmetry assumed). If
`0 < ⟪s₀, H 1 s₀⟫` for some `s₀ ∈ S`, then `0 ≤ ⟪s, H 0 s⟫` at every `s ∈ S` with
`0 ≤ ⟪s, H 1 s⟫` iff `μ * ⟪s, H 1 s⟫ ≤ ⟪s, H 0 s⟫` for all `s ∈ S`, for some `μ ≥ 0`. -/
theorem two_contrast_s_lemma_iff (S : Submodule ℝ E) (H : Fin 2 → (E →ₗ[ℝ] E))
    (hslater : ∃ s₀ ∈ S, 0 < inner ℝ s₀ (H 1 s₀)) :
    (∀ s ∈ S, 0 ≤ inner ℝ s (H 1 s) → 0 ≤ inner ℝ s (H 0 s)) ↔
      ∃ μ : ℝ, 0 ≤ μ ∧ ∀ s ∈ S, μ * inner ℝ s (H 1 s) ≤ inner ℝ s (H 0 s) := by
  obtain ⟨s₀, hs₀, hpos⟩ := hslater
  have key := s_lemma_homogeneous (restrictQuadForm (H 0) S) (restrictQuadForm (H 1) S)
    ⟨⟨s₀, hs₀⟩, by rw [restrictQuadForm_apply]; exact hpos⟩
  simp only [restrictQuadForm_apply] at key
  constructor
  · intro h
    obtain ⟨μ, hμ, hle⟩ := key.mp fun x hx => h x x.2 hx
    exact ⟨μ, hμ, fun s hs => hle ⟨s, hs⟩⟩
  · rintro ⟨μ, hμ, hle⟩ s hs h1
    nlinarith [hle s hs, mul_nonneg hμ h1]

/-- Finsler's lemma in operator form on a finite-dimensional subspace `S` (no symmetry assumed).
`0 < ⟪s, H 0 s⟫` at every nonzero `s ∈ S` with `⟪s, H 1 s⟫ = 0` iff
`weightedSumOp univ ![1, μ] H` is positive definite on `S` for some real `μ`. -/
theorem two_contrast_finsler_iff (S : Submodule ℝ E) [FiniteDimensional ℝ S]
    (H : Fin 2 → (E →ₗ[ℝ] E)) :
    (∀ s ∈ S, s ≠ 0 → inner ℝ s (H 1 s) = 0 → 0 < inner ℝ s (H 0 s)) ↔
      ∃ μ : ℝ, IsPosDefOn (weightedSumOp Finset.univ ![1, μ] H) S := by
  constructor
  · intro h
    obtain ⟨μ, hμ⟩ := (finsler_lemma (restrictQuadForm (H 0) S) (restrictQuadForm (H 1) S)).mp
      fun x hx h1 => by
        rw [restrictQuadForm_apply] at h1 ⊢
        exact h x x.2 (fun h0 => hx ((Submodule.coe_eq_zero).mp h0)) h1
    refine ⟨μ, fun u hu hu0 => ?_⟩
    have h1 := hμ ⟨u, hu⟩ fun h => hu0 (congrArg Subtype.val h)
    have h2 := restrictQuadForm_pencil_apply H S 1 μ ⟨u, hu⟩
    simp only [QuadraticMap.add_apply, QuadraticMap.smul_apply, smul_eq_mul, one_mul] at h1 h2
    linarith
  · rintro ⟨μ, hμ⟩ s hs hs0 h1
    have h2 := hμ s hs hs0
    rw [weightedSumOp_quadForm_eq, Fin.sum_univ_two] at h2
    simp only [Matrix.cons_val_zero, Matrix.cons_val_one, one_mul] at h2
    rw [h1, mul_zero, add_zero] at h2
    exact h2

/-- Exact converse of `simultaneous_nonneg_cone_sylvester_obstruction` for two contrasts, on a
finite-dimensional subspace `S` of any dimension (no symmetry assumed). A nonzero `s ∈ S` with
`0 ≤ ⟪s, H j s⟫` for both `j` exists iff no nonnegative combination `weightedSumOp univ lam H` is
negative definite on `S`. -/
theorem two_contrast_nonneg_cone_iff (S : Submodule ℝ E) [FiniteDimensional ℝ S]
    (H : Fin 2 → (E →ₗ[ℝ] E)) :
    (∃ s ∈ S, s ≠ 0 ∧ ∀ j, 0 ≤ inner ℝ s (H j s)) ↔
      ¬ ∃ lam : Fin 2 → ℝ, (∀ j, 0 ≤ lam j) ∧ IsNegDefOn (weightedSumOp Finset.univ lam H) S := by
  constructor
  · rintro ⟨s, hs, hs0, hnn⟩ ⟨lam, hlam, hneg⟩
    exact hs0 (simultaneous_nonneg_cone_sylvester_obstruction Finset.univ H S lam
      (fun j _ => hlam j) hneg hs fun j _ => hnn j)
  · intro hno
    by_contra hcon
    apply hno
    obtain ⟨a, b, ha, hb, hpd⟩ := (yuan_alternative (-restrictQuadForm (H 0) S)
      (-restrictQuadForm (H 1) S)).mp fun s hs => by
        by_contra hboth
        rw [not_or, not_lt, not_lt, QuadraticMap.neg_apply, QuadraticMap.neg_apply, neg_nonpos,
          neg_nonpos] at hboth
        refine hcon ⟨s, s.2, fun h => hs ((Submodule.coe_eq_zero).mp h), fun j => ?_⟩
        fin_cases j
        · simpa [restrictQuadForm_apply] using hboth.1
        · simpa [restrictQuadForm_apply] using hboth.2
    refine ⟨![a, b], fun j => by fin_cases j <;> simpa, fun u hu hu0 => ?_⟩
    have h1 := hpd ⟨u, hu⟩ fun h => hu0 (congrArg Subtype.val h)
    have h2 := restrictQuadForm_pencil_apply H S a b ⟨u, hu⟩
    simp only [QuadraticMap.add_apply, QuadraticMap.smul_apply, QuadraticMap.neg_apply,
      smul_eq_mul] at h1 h2
    linarith

/-- Exact converse of `simultaneous_null_cone_sylvester_obstruction` for two contrasts. Let `S` be a
subspace with `finrank ℝ S ≥ 3` and `H 0`, `H 1` linear operators (no symmetry assumed). A nonzero
`s ∈ S` with `⟪s, H j s⟫ = 0` for both `j` exists iff no real combination
`weightedSumOp univ lam H` is strictly definite on `S`. -/
theorem two_contrast_null_cone_iff (S : Submodule ℝ E) (hS : 3 ≤ Module.finrank ℝ S)
    (H : Fin 2 → (E →ₗ[ℝ] E)) :
    (∃ s ∈ S, s ≠ 0 ∧ ∀ j, inner ℝ s (H j s) = 0) ↔
      ¬ ∃ lam : Fin 2 → ℝ, IsStrictDefiniteOn (weightedSumOp Finset.univ lam H) S := by
  constructor
  · rintro ⟨s, hs, hs0, hnull⟩ ⟨lam, hdef⟩
    exact hs0 (simultaneous_null_cone_sylvester_obstruction Finset.univ H S lam hdef hs
      fun j _ => hnull j)
  · intro hno
    by_contra hcon
    apply hno
    obtain ⟨a, b, hpd⟩ := (calabi hS (restrictQuadForm (H 0) S) (restrictQuadForm (H 1) S)).mp
      fun s h0 h1 => by
        by_contra hs
        refine hcon ⟨s, s.2, fun h => hs ((Submodule.coe_eq_zero).mp h), fun j => ?_⟩
        fin_cases j
        · simpa [restrictQuadForm_apply] using h0
        · simpa [restrictQuadForm_apply] using h1
    refine ⟨![a, b], Or.inl fun u hu hu0 => ?_⟩
    have := hpd ⟨u, hu⟩ fun h => hu0 (congrArg Subtype.val h)
    rwa [restrictQuadForm_pencil_apply] at this

/-- Steering form of the two-contrast converse. Let `H 0`, `H 1` be symmetric and let
`S' = W_protᗮ ⊓ ⨅ j, (span {H j x})ᗮ` have `finrank ℝ S' ≥ 3`. A nonzero `s ∈ S'` with
`⟪x + α • s, H j (x + α • s)⟫ = ⟪x, H j x⟫` for both `j` and every real `α` exists iff no real
combination `weightedSumOp univ lam H` is strictly definite on `S'`. -/
theorem two_contrast_all_alpha_steering_iff (W_prot : Submodule ℝ E) (H : Fin 2 → (E →ₗ[ℝ] E))
    (hSym : ∀ j, (H j).IsSymmetric) (x : E)
    (hS : 3 ≤ Module.finrank ℝ ↥(W_protᗮ ⊓
      (⨅ j ∈ (Finset.univ : Finset (Fin 2)), (Submodule.span ℝ {H j x})ᗮ))) :
    (∃ s ∈ W_protᗮ ⊓ (⨅ j ∈ (Finset.univ : Finset (Fin 2)), (Submodule.span ℝ {H j x})ᗮ),
        s ≠ 0 ∧ ∀ (j : Fin 2) (α : ℝ),
          inner ℝ (x + α • s) (H j (x + α • s)) = inner ℝ x (H j x)) ↔
      ¬ ∃ lam : Fin 2 → ℝ, IsStrictDefiniteOn (weightedSumOp Finset.univ lam H)
        (W_protᗮ ⊓ (⨅ j ∈ (Finset.univ : Finset (Fin 2)), (Submodule.span ℝ {H j x})ᗮ)) := by
  rw [← two_contrast_null_cone_iff _ hS H]
  refine exists_congr fun s => and_congr_right fun hs => and_congr_right fun _ =>
    forall_congr' fun j => ?_
  have hI := (Submodule.mem_inf.mp hs).2
  have hj : s ∈ (Submodule.span ℝ {H j x})ᗮ :=
    (Submodule.mem_iInf _).mp ((Submodule.mem_iInf _).mp hI j) (Finset.mem_univ j)
  have hcross : inner ℝ x (H j s) = 0 := by
    rw [← hSym j x s]
    exact Submodule.mem_orthogonal_singleton_iff_inner_right.mp hj
  rw [← zeroSecondOrderCone_iff_all_alpha_zero_collateral (hSym j) x s]
  simp only [zeroSecondOrderCone, Set.mem_setOf_eq]
  exact ⟨fun h => h.2, fun h => ⟨hcross, h⟩⟩

/-- Diagonal symmetric linear operator on `EuclideanSpace ℝ (Fin N)` with eigenvalues `d`. -/
noncomputable def diagOp {N : ℕ} (d : Fin N → ℝ) :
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

/-- The coordinate swap `(s 0, s 1) ↦ (s 1, s 0)` on `EuclideanSpace ℝ (Fin 2)`. -/
noncomputable def swapOp : EuclideanSpace ℝ (Fin 2) →ₗ[ℝ] EuclideanSpace ℝ (Fin 2) where
  toFun x := WithLp.toLp 2 ![x 1, x 0]
  map_add' x y := by
    ext i
    fin_cases i <;> simp
  map_smul' c x := by
    ext i
    fin_cases i <;> simp

/-- `⟪x, swapOp y⟫ = x 0 * y 1 + x 1 * y 0`. -/
theorem swapOp_inner (x y : EuclideanSpace ℝ (Fin 2)) :
    inner ℝ x (swapOp y) = x 0 * y 1 + x 1 * y 0 := by
  rw [PiLp.inner_apply, Fin.sum_univ_two]
  simp [swapOp]
  ring

/-- `swapOp` is symmetric. -/
theorem swapOp_isSymmetric : swapOp.IsSymmetric := fun x y => by
  rw [real_inner_comm y (swapOp x), swapOp_inner, swapOp_inner]
  ring

/-- The hypothesis `3 ≤ finrank ℝ S` of `two_contrast_null_cone_iff` cannot be dropped. On
`EuclideanSpace ℝ (Fin 2)`, the symmetric operators `diagOp ![1, -1]` and `swapOp` have no common
nonzero null vector, and no real combination of them is strictly definite on the whole space. -/
theorem two_contrast_null_cone_fails_dim_two :
    ∃ H : Fin 2 → (EuclideanSpace ℝ (Fin 2) →ₗ[ℝ] EuclideanSpace ℝ (Fin 2)),
      (∀ j, (H j).IsSymmetric) ∧ (∀ s, (∀ j, inner ℝ s (H j s) = 0) → s = 0) ∧
        ¬ ∃ lam : Fin 2 → ℝ, IsStrictDefiniteOn (weightedSumOp Finset.univ lam H) ⊤ := by
  refine ⟨![diagOp ![1, -1], swapOp], fun j => ?_, fun s hs => ?_, ?_⟩
  · fin_cases j
    · exact diagOp_isSymmetric _
    · exact swapOp_isSymmetric
  · have h0 := hs 0
    have h1 := hs 1
    simp only [Matrix.cons_val_zero, Matrix.cons_val_one] at h0 h1
    rw [diagOp_quad, Fin.sum_univ_two] at h0
    rw [swapOp_inner] at h1
    simp only [Matrix.cons_val_zero, Matrix.cons_val_one] at h0
    have hsq : s 0 ^ 2 = s 1 ^ 2 := by linarith
    have hprod : s 0 * s 1 = 0 := by linarith
    have h4 : s 0 ^ 4 = 0 := by
      calc s 0 ^ 4 = s 0 ^ 2 * s 1 ^ 2 := by rw [← hsq]; ring
        _ = (s 0 * s 1) ^ 2 := by ring
        _ = 0 := by rw [hprod]; ring
    have hs0 : s 0 = 0 := pow_eq_zero_iff (by norm_num) |>.mp h4
    have hs1 : s 1 = 0 := by
      have : s 1 ^ 2 = 0 := by rw [← hsq, hs0]; ring
      exact pow_eq_zero_iff (by norm_num) |>.mp this
    ext i
    fin_cases i
    · exact hs0
    · exact hs1
  · rintro ⟨lam, hdef⟩
    have hval : ∀ u : EuclideanSpace ℝ (Fin 2),
        inner ℝ u (weightedSumOp Finset.univ lam ![diagOp ![1, -1], swapOp] u)
          = lam 0 * (u 0 ^ 2 - u 1 ^ 2) + lam 1 * (2 * (u 0 * u 1)) := by
      intro u
      rw [weightedSumOp_quadForm_eq, Fin.sum_univ_two]
      simp only [Matrix.cons_val_zero, Matrix.cons_val_one]
      rw [diagOp_quad, Fin.sum_univ_two, swapOp_inner]
      simp only [Matrix.cons_val_zero, Matrix.cons_val_one]
      ring
    let e₀ : EuclideanSpace ℝ (Fin 2) := WithLp.toLp 2 ![1, 0]
    let e₁ : EuclideanSpace ℝ (Fin 2) := WithLp.toLp 2 ![0, 1]
    have he₀ : e₀ ≠ 0 := fun h => by
      have := congrArg (fun v : EuclideanSpace ℝ (Fin 2) => v 0) h
      simp [e₀] at this
    have he₁ : e₁ ≠ 0 := fun h => by
      have := congrArg (fun v : EuclideanSpace ℝ (Fin 2) => v 1) h
      simp [e₁] at this
    have v₀ : inner ℝ e₀ (weightedSumOp Finset.univ lam ![diagOp ![1, -1], swapOp] e₀) = lam 0 := by
      rw [hval]
      simp [e₀]
    have v₁ : inner ℝ e₁ (weightedSumOp Finset.univ lam ![diagOp ![1, -1], swapOp] e₁)
        = -lam 0 := by
      rw [hval]
      simp [e₁]
    rcases hdef with hpos | hneg
    · have a₀ := hpos e₀ trivial he₀
      have a₁ := hpos e₁ trivial he₁
      rw [v₀] at a₀
      rw [v₁] at a₁
      linarith
    · have a₀ := hneg e₀ trivial he₀
      have a₁ := hneg e₁ trivial he₁
      rw [v₀] at a₀
      rw [v₁] at a₁
      linarith

end TwoContrast

/-! ## Section 6: Completeness of One-Constraint & Sector Sum-of-Squares Certificates -/

section Certificate

/-- Exact algebraic equivalence between the finite-gain sector `v = k * d + r` (`0 ≤ k ≤ L`) and
the quadratic inequality `0 ≤ (v - r) * (L * d - (v - r))`. -/
theorem finite_sector_iff (d v r L : ℝ) (hL : 0 ≤ L) :
    (∃ k : ℝ, 0 ≤ k ∧ k ≤ L ∧ v = k * d + r) ↔ 0 ≤ (v - r) * (L * d - (v - r)) := by
  constructor
  · rintro ⟨k, hk, hkL, hv⟩
    have hpos : 0 ≤ k * (L - k) * d ^ 2 :=
      mul_nonneg (mul_nonneg hk (sub_nonneg.mpr hkL)) (sq_nonneg d)
    rw [hv]
    nlinarith
  · intro h
    by_cases hd : d = 0
    · subst hd
      have hvr : v - r = 0 := by nlinarith [sq_nonneg (v - r)]
      exact ⟨0, le_refl 0, hL, by linarith⟩
    · refine ⟨(v - r) / d, ?_, ?_, by field_simp; ring⟩
      · have hprod : 0 ≤ ((v - r) / d) * (L - (v - r) / d) := by
          have hd2 : 0 < d ^ 2 := sq_pos_of_ne_zero hd
          have heq : ((v - r) / d) * (L - (v - r) / d) * d ^ 2 = (v - r) * (L * d - (v - r)) := by
            field_simp
          nlinarith
        by_contra hlt
        push Not at hlt
        nlinarith
      · have hprod : 0 ≤ ((v - r) / d) * (L - (v - r) / d) := by
          have hd2 : 0 < d ^ 2 := sq_pos_of_ne_zero hd
          have heq : ((v - r) / d) * (L - (v - r) / d) * d ^ 2 = (v - r) * (L * d - (v - r)) := by
            field_simp
          nlinarith
        by_contra hgt
        push Not at hgt
        nlinarith

/-- Soundness of a weighted sum-of-squares + nonnegative inequality + free equality certificate. -/
theorem complete_sos_certificate {A I J : Type*}
    (sa : Finset A) (si : Finset I) (sj : Finset J)
    (d read : A → ℝ) (q lam : I → ℝ) (e nu : J → ℝ) (target : ℝ)
    (identity : target = (∑ a ∈ sa, d a * (read a) ^ 2) +
      (∑ i ∈ si, lam i * q i) + (∑ j ∈ sj, nu j * e j))
    (hd : ∀ a ∈ sa, 0 ≤ d a) (hq : ∀ i ∈ si, 0 ≤ q i)
    (hl : ∀ i ∈ si, 0 ≤ lam i) (he : ∀ j ∈ sj, e j = 0) : 0 ≤ target := by
  rw [identity]
  have h1 : 0 ≤ ∑ a ∈ sa, d a * (read a) ^ 2 :=
    Finset.sum_nonneg fun a ha => mul_nonneg (hd a ha) (sq_nonneg _)
  have h2 : 0 ≤ ∑ i ∈ si, lam i * q i :=
    Finset.sum_nonneg fun i hi => mul_nonneg (hl i hi) (hq i hi)
  have h3 : ∑ j ∈ sj, nu j * e j = 0 :=
    Finset.sum_eq_zero fun j hj => by rw [he j hj, mul_zero]
  linarith

/-- A positive semidefinite quadratic form on a finite-dimensional real vector space `W` is a sum
of `finrank ℝ W` squares of linear functionals. -/
theorem psd_sum_squares {W : Type*} [AddCommGroup W] [Module ℝ W] [FiniteDimensional ℝ W]
    (P : QuadraticForm ℝ W) (hP : ∀ z, 0 ≤ P z) :
    ∃ L : Fin (Module.finrank ℝ W) → W →ₗ[ℝ] ℝ, ∀ z, P z = ∑ i, (L i z) ^ 2 := by
  obtain ⟨w, ⟨e⟩⟩ := QuadraticForm.equivalent_weightedSumSquares P
  have hw : ∀ i, 0 ≤ w i := by
    intro i
    have h1 := hP (e.symm (Pi.single i 1))
    rw [← e.map_app (e.symm (Pi.single i 1))] at h1
    simpa [weightedSumSquares_apply, Pi.single_apply] using h1
  refine ⟨fun i => Real.sqrt (w i) • ((LinearMap.proj i).comp e.toLinearEquiv.toLinearMap),
    fun z => ?_⟩
  rw [← e.map_app z, weightedSumSquares_apply]
  refine Finset.sum_congr rfl fun i _ => ?_
  simp only [LinearMap.smul_apply, LinearMap.comp_apply, LinearMap.proj_apply, smul_eq_mul]
  rw [mul_pow, Real.sq_sqrt (hw i)]
  have hez : e.toLinearEquiv z = e z := rfl
  simp only [LinearEquiv.coe_coe, hez]
  ring

/-- `psd_sum_squares` with the number of squares given by any `n = finrank ℝ W`. -/
theorem psd_sum_squares_of_finrank_eq {W : Type*} [AddCommGroup W] [Module ℝ W]
    [FiniteDimensional ℝ W] (P : QuadraticForm ℝ W) (hP : ∀ z, 0 ≤ P z) {n : ℕ}
    (hn : Module.finrank ℝ W = n) :
    ∃ L : Fin n → W →ₗ[ℝ] ℝ, ∀ z, P z = ∑ i, (L i z) ^ 2 := by
  subst hn
  exact psd_sum_squares P hP

variable {V : Type*} [AddCommGroup V] [Module ℝ V]

/-- If the quadratic function `Q + ℓ + c` is nonnegative on all of `V`, then its homogenization
is positive semidefinite on `V × ℝ`. -/
theorem homogenize_nonneg (Q : QuadraticForm ℝ V) (ℓ : V →ₗ[ℝ] ℝ) (c : ℝ)
    (h : ∀ x, 0 ≤ Q x + ℓ x + c) (z : V × ℝ) : 0 ≤ homogenize Q ℓ c z := by
  obtain ⟨x, t⟩ := z
  have hoff : ∀ s : ℝ, s ≠ 0 → 0 ≤ homogenize Q ℓ c (x, s) := fun s hs => by
    rw [homogenize_apply_of_ne _ _ _ _ hs]
    exact mul_nonneg (sq_nonneg s) (h _)
  by_cases ht : t = 0
  · subst ht
    have hQ : 0 ≤ Q x := nonneg_of_forall_pos_quadratic (B := ℓ x) (C := c) fun s hs => by
      have := hoff s hs.ne'
      rw [homogenize_apply] at this
      linarith
    rw [homogenize_apply]
    simpa using hQ
  · exact hoff t ht

/-- The one-constraint certificate with exactly `n = finrank ℝ V + 1` affine squares. Under a Slater
point, if `f = Qf + ℓf + cf` is nonnegative wherever `g = Qg + ℓg + cg` is, then
`f x = lam * g x + ∑ a, (L a x + e a) ^ 2` for some `lam ≥ 0`, linear `L a` and reals `e a`. -/
theorem one_constraint_certificate_exact [FiniteDimensional ℝ V] (Qf Qg : QuadraticForm ℝ V)
    (ℓf ℓg : V →ₗ[ℝ] ℝ) (cf cg : ℝ) (hslater : ∃ x₀, 0 < Qg x₀ + ℓg x₀ + cg)
    (h : ∀ x, 0 ≤ Qg x + ℓg x + cg → 0 ≤ Qf x + ℓf x + cf) {n : ℕ}
    (hn : Module.finrank ℝ V + 1 = n) :
    ∃ lam : ℝ, 0 ≤ lam ∧ ∃ (L : Fin n → V →ₗ[ℝ] ℝ) (e : Fin n → ℝ),
      ∀ x, Qf x + ℓf x + cf = lam * (Qg x + ℓg x + cg) + ∑ a, (L a x + e a) ^ 2 := by
  obtain ⟨lam, hlam, hle⟩ := (s_lemma Qf Qg ℓf ℓg cf cg hslater).mp h
  have hp : ∀ x, 0 ≤ (Qf - lam • Qg) x + (ℓf - lam • ℓg) x + (cf - lam * cg) := fun x => by
    simp only [QuadraticMap.sub_apply, QuadraticMap.smul_apply, LinearMap.sub_apply,
      LinearMap.smul_apply, smul_eq_mul]
    linarith [hle x]
  have hfin : Module.finrank ℝ (V × ℝ) = n := by
    rw [Module.finrank_prod, Module.finrank_self]
    exact hn
  obtain ⟨L, hL⟩ := psd_sum_squares_of_finrank_eq _ (homogenize_nonneg _ _ _ hp) hfin
  refine ⟨lam, hlam, fun a => (L a).comp (LinearMap.inl ℝ V ℝ), fun a => L a (0, 1), fun x => ?_⟩
  have h1 := hL (x, 1)
  rw [homogenize_apply_one] at h1
  have hsplit : ∀ a, L a (x, 1) = (L a).comp (LinearMap.inl ℝ V ℝ) x + L a (0, 1) := fun a => by
    rw [LinearMap.comp_apply, LinearMap.inl_apply, ← map_add, Prod.mk_add_mk, add_zero, zero_add]
  simp only [hsplit] at h1
  simp only [QuadraticMap.sub_apply, QuadraticMap.smul_apply, LinearMap.sub_apply,
    LinearMap.smul_apply, smul_eq_mul] at h1
  linarith

/-- Completeness of the one-constraint sum-of-squares certificate language on a finite-dimensional
real vector space. Under a Slater point `0 < g x₀`, `f = Qf + ℓf + cf` is nonnegative wherever
`g = Qg + ℓg + cg` is iff `f x = lam * g x + ∑ a, (L a x + e a) ^ 2` for some `lam ≥ 0`, some
`m ≤ finrank ℝ V + 1`, linear functionals `L a` and reals `e a`. -/
theorem one_constraint_certificate_complete [FiniteDimensional ℝ V] (Qf Qg : QuadraticForm ℝ V)
    (ℓf ℓg : V →ₗ[ℝ] ℝ) (cf cg : ℝ) (hslater : ∃ x₀, 0 < Qg x₀ + ℓg x₀ + cg) :
    (∀ x, 0 ≤ Qg x + ℓg x + cg → 0 ≤ Qf x + ℓf x + cf) ↔
      ∃ lam : ℝ, 0 ≤ lam ∧ ∃ (m : ℕ) (L : Fin m → V →ₗ[ℝ] ℝ) (e : Fin m → ℝ),
        m ≤ Module.finrank ℝ V + 1 ∧
          ∀ x, Qf x + ℓf x + cf = lam * (Qg x + ℓg x + cg) + ∑ a, (L a x + e a) ^ 2 := by
  constructor
  · intro h
    obtain ⟨lam, hlam, L, e, hid⟩ :=
      one_constraint_certificate_exact Qf Qg ℓf ℓg cf cg hslater h rfl
    exact ⟨lam, hlam, _, L, e, le_refl _, hid⟩
  · rintro ⟨lam, hlam, m, L, e, -, hid⟩ x hx
    refine complete_sos_certificate
      (Finset.univ : Finset (Fin m)) (Finset.univ : Finset Unit) (∅ : Finset Unit)
      (fun _ => 1) (fun a => L a x + e a) (fun _ => Qg x + ℓg x + cg) (fun _ => lam)
      (fun _ => 0) (fun _ => 0) (Qf x + ℓf x + cf) ?_ (fun _ _ => zero_le_one) (fun _ _ => hx)
      (fun _ _ => hlam) (fun _ _ => rfl)
    rw [hid x]
    simp
    ring

/-- Completeness of the finite-gain sector certificate. For `L > 0`, a quadratic function of `(d, v)`
is nonnegative on the sector `{∃ k ∈ [0, L], v = k * d + r}` iff it equals
`σ * ((v - r) * (L * d - (v - r)))` plus three squares of affine forms, for some `σ ≥ 0`. -/
theorem sector_certificate_complete (L r a₁ a₂ a₃ b₁ b₂ c : ℝ) (hL : 0 < L) :
    (∀ d v : ℝ, (∃ k : ℝ, 0 ≤ k ∧ k ≤ L ∧ v = k * d + r) →
        0 ≤ a₁ * d ^ 2 + a₂ * d * v + a₃ * v ^ 2 + b₁ * d + b₂ * v + c) ↔
      ∃ σ : ℝ, 0 ≤ σ ∧ ∃ p q e : Fin 3 → ℝ, ∀ d v : ℝ,
        a₁ * d ^ 2 + a₂ * d * v + a₃ * v ^ 2 + b₁ * d + b₂ * v + c =
          σ * ((v - r) * (L * d - (v - r))) + ∑ i, (p i * d + q i * v + e i) ^ 2 := by
  let Qf : QuadraticForm ℝ (ℝ × ℝ) :=
    a₁ • linMulLin (LinearMap.fst ℝ ℝ ℝ) (LinearMap.fst ℝ ℝ ℝ)
      + a₂ • linMulLin (LinearMap.fst ℝ ℝ ℝ) (LinearMap.snd ℝ ℝ ℝ)
      + a₃ • linMulLin (LinearMap.snd ℝ ℝ ℝ) (LinearMap.snd ℝ ℝ ℝ)
  let ℓf : ℝ × ℝ →ₗ[ℝ] ℝ := b₁ • LinearMap.fst ℝ ℝ ℝ + b₂ • LinearMap.snd ℝ ℝ ℝ
  let Qg : QuadraticForm ℝ (ℝ × ℝ) :=
    L • linMulLin (LinearMap.fst ℝ ℝ ℝ) (LinearMap.snd ℝ ℝ ℝ)
      - linMulLin (LinearMap.snd ℝ ℝ ℝ) (LinearMap.snd ℝ ℝ ℝ)
  let ℓg : ℝ × ℝ →ₗ[ℝ] ℝ := (-(L * r)) • LinearMap.fst ℝ ℝ ℝ + (2 * r) • LinearMap.snd ℝ ℝ ℝ
  have hf : ∀ d v : ℝ, Qf (d, v) + ℓf (d, v) + c
      = a₁ * d ^ 2 + a₂ * d * v + a₃ * v ^ 2 + b₁ * d + b₂ * v + c := by
    intro d v
    simp [Qf, ℓf]
    ring
  have hg : ∀ d v : ℝ, Qg (d, v) + ℓg (d, v) + -r ^ 2 = (v - r) * (L * d - (v - r)) := by
    intro d v
    simp [Qg, ℓg]
    ring
  constructor
  · intro h
    have hslater : ∃ x₀, 0 < Qg x₀ + ℓg x₀ + -r ^ 2 := ⟨(2 / L, r + 1), by
      rw [hg]
      have hL2 : L * (2 / L) = 2 := by field_simp
      rw [hL2]
      norm_num⟩
    obtain ⟨σ, hσ, Lf, e, hid⟩ := one_constraint_certificate_exact Qf Qg ℓf ℓg c (-r ^ 2) hslater
      (fun x hx => by
        obtain ⟨d, v⟩ := x
        rw [hg] at hx
        rw [hf]
        exact h d v ((finite_sector_iff d v r L hL.le).mpr hx))
      (n := 3) (by simp)
    refine ⟨σ, hσ, fun i => Lf i (1, 0), fun i => Lf i (0, 1), e, fun d v => ?_⟩
    have hdv := hid (d, v)
    rw [hf, hg] at hdv
    rw [hdv]
    congr 1
    refine Finset.sum_congr rfl fun i _ => ?_
    have hlin : Lf i (d, v) = d * Lf i (1, 0) + v * Lf i (0, 1) := by
      have hsum : ((d, v) : ℝ × ℝ) = d • ((1 : ℝ), (0 : ℝ)) + v • ((0 : ℝ), (1 : ℝ)) := by simp
      rw [hsum, map_add, map_smul, map_smul, smul_eq_mul, smul_eq_mul]
    rw [hlin]
    ring
  · rintro ⟨σ, hσ, p, q, e, hid⟩ d v hsec
    have hg0 := (finite_sector_iff d v r L hL.le).mp hsec
    rw [hid d v]
    have hsq : 0 ≤ ∑ i, (p i * d + q i * v + e i) ^ 2 :=
      Finset.sum_nonneg fun i _ => sq_nonneg _
    nlinarith [mul_nonneg hσ hg0]

/-- The hypothesis `0 < L` of `sector_certificate_complete` cannot be relaxed to `L = 0`. -/
theorem sector_certificate_fails_zero_gain :
    (∀ d v : ℝ, (∃ k : ℝ, 0 ≤ k ∧ k ≤ 0 ∧ v = k * d + 0) →
        0 ≤ 0 * d ^ 2 + 0 * d * v + 0 * v ^ 2 + 0 * d + 1 * v + 0) ∧
      ¬ ∃ σ : ℝ, 0 ≤ σ ∧ ∃ p q e : Fin 3 → ℝ, ∀ d v : ℝ,
        0 * d ^ 2 + 0 * d * v + 0 * v ^ 2 + 0 * d + 1 * v + 0 =
          σ * ((v - 0) * (0 * d - (v - 0))) + ∑ i, (p i * d + q i * v + e i) ^ 2 := by
  refine ⟨fun d v ⟨k, hk0, hk, hv⟩ => ?_, ?_⟩
  · have : k = 0 := le_antisymm hk hk0
    subst this
    simp [hv]
  · rintro ⟨σ, hσ, p, q, e, h⟩
    have h1 := h 0 (-1 / (σ + 1))
    have hsq : 0 ≤ ∑ i, (p i * 0 + q i * (-1 / (σ + 1)) + e i) ^ 2 :=
      Finset.sum_nonneg fun i _ => sq_nonneg _
    have hpos : 0 < σ + 1 := by linarith
    have e1 : σ * ((-1 / (σ + 1) - 0) * (0 * 0 - (-1 / (σ + 1) - 0))) = -σ / (σ + 1) ^ 2 := by
      field_simp
      ring
    have e2 : 0 * (0 : ℝ) ^ 2 + 0 * 0 * (-1 / (σ + 1)) + 0 * (-1 / (σ + 1)) ^ 2 + 0 * 0
        + 1 * (-1 / (σ + 1)) + 0 = -(σ + 1) / (σ + 1) ^ 2 := by
      field_simp
      ring
    rw [e1, e2] at h1
    have : -(σ + 1) / (σ + 1) ^ 2 < -σ / (σ + 1) ^ 2 :=
      div_lt_div_of_pos_right (by linarith) (by positivity)
    linarith

/-- On a real vector space that is not finite-dimensional, finitely many linear functionals have a
common nonzero zero. -/
theorem exists_ne_zero_forall_eq_zero {W : Type*} [AddCommGroup W] [Module ℝ W]
    (hW : ¬ FiniteDimensional ℝ W) {m : ℕ} (L : Fin m → W →ₗ[ℝ] ℝ) :
    ∃ x : W, x ≠ 0 ∧ ∀ a, L a x = 0 := by
  by_contra hcon
  apply hW
  refine Module.Finite.of_injective (LinearMap.pi L) fun x y hxy => ?_
  by_contra hne
  apply hcon
  refine ⟨x - y, sub_ne_zero.mpr hne, fun a => ?_⟩
  have := congrFun hxy a
  rw [LinearMap.pi_apply, LinearMap.pi_apply] at this
  rw [map_sub, this, sub_self]

/-- The finite-dimension hypothesis of `one_constraint_certificate_complete` cannot be dropped. -/
theorem one_constraint_certificate_fails_of_not_finiteDimensional {W : Type*} [AddCommGroup W]
    [Module ℝ W] (hW : ¬ FiniteDimensional ℝ W) (Q : QuadraticForm ℝ W) (hQ : Q.PosDef) :
    (∃ x₀ : W, 0 < (0 : QuadraticForm ℝ W) x₀ + (0 : W →ₗ[ℝ] ℝ) x₀ + 1) ∧
      (∀ x : W, 0 ≤ (0 : QuadraticForm ℝ W) x + (0 : W →ₗ[ℝ] ℝ) x + 1 →
        0 ≤ Q x + (0 : W →ₗ[ℝ] ℝ) x + 0) ∧
      ¬ ∃ lam : ℝ, 0 ≤ lam ∧ ∃ (m : ℕ) (L : Fin m → W →ₗ[ℝ] ℝ) (e : Fin m → ℝ),
        ∀ x, Q x + (0 : W →ₗ[ℝ] ℝ) x + 0 =
          lam * ((0 : QuadraticForm ℝ W) x + (0 : W →ₗ[ℝ] ℝ) x + 1) + ∑ a, (L a x + e a) ^ 2 := by
  have hQnn : ∀ x, 0 ≤ Q x := fun x => by
    rcases eq_or_ne x 0 with rfl | hx
    · simp
    · exact (hQ x hx).le
  refine ⟨⟨0, by simp⟩, fun x _ => by simpa using hQnn x, ?_⟩
  rintro ⟨lam, hlam, m, L, e, hid⟩
  have hid' : ∀ x, Q x = lam + ∑ a, (L a x + e a) ^ 2 := fun x => by
    have := hid x
    simpa using this
  have h0 := hid' 0
  simp only [map_zero, zero_add] at h0
  have hsum : 0 ≤ ∑ a, e a ^ 2 := Finset.sum_nonneg fun a _ => sq_nonneg _
  have hlam0 : lam = 0 := by linarith
  have hs : ∑ a, e a ^ 2 = 0 := by linarith
  have he : ∀ a, e a = 0 := fun a =>
    pow_eq_zero_iff two_ne_zero |>.mp
      ((Finset.sum_eq_zero_iff_of_nonneg fun a _ => sq_nonneg (e a)).mp hs a (Finset.mem_univ a))
  obtain ⟨x, hx0, hLx⟩ := exists_ne_zero_forall_eq_zero hW L
  have hx := hid' x
  simp only [hLx, he, hlam0, add_zero, zero_add] at hx
  have hpos := hQ x hx0
  simp at hx
  linarith

/-- `ℕ →₀ ℝ` is not finite-dimensional over `ℝ`. -/
theorem not_finiteDimensional_finsupp_nat : ¬ FiniteDimensional ℝ (ℕ →₀ ℝ) := by
  intro h
  have := Module.rank_lt_aleph0 ℝ (ℕ →₀ ℝ)
  rw [rank_finsupp_self] at this
  simp at this

/-- The form `x ↦ x 0 * x 0 + finslerCounterG x` is positive definite on `ℕ →₀ ℝ`. -/
theorem finslerCounter_shift_posDef :
    (linMulLin (Finsupp.lapply 0) (Finsupp.lapply 0) + finslerCounterG :
      QuadraticForm ℝ (ℕ →₀ ℝ)).PosDef := by
  intro x hx
  rw [QuadraticMap.add_apply, linMulLin_apply]
  simp only [Finsupp.lapply_apply]
  have hG := finslerCounterG_nonneg x
  by_contra hle
  rw [not_lt] at hle
  have hG0 : finslerCounterG x = 0 := le_antisymm (by nlinarith [mul_self_nonneg (x 0)]) hG
  have hx0 : x 0 * x 0 = 0 := le_antisymm (by linarith) (mul_self_nonneg _)
  apply hx
  rw [finslerCounterG_eq_zero hG0, mul_self_eq_zero.mp hx0, Finsupp.single_zero]

/-- A positive definite form `Q` on `ℕ →₀ ℝ` with no finite affine-squares S-procedure
certificate. -/
theorem one_constraint_certificate_fails_infinite_dim :
    ∃ Q : QuadraticForm ℝ (ℕ →₀ ℝ), Q.PosDef ∧
      ¬ ∃ lam : ℝ, 0 ≤ lam ∧ ∃ (m : ℕ) (L : Fin m → (ℕ →₀ ℝ) →ₗ[ℝ] ℝ) (e : Fin m → ℝ),
        ∀ x, Q x = lam + ∑ a, (L a x + e a) ^ 2 := by
  refine ⟨_, finslerCounter_shift_posDef, ?_⟩
  rintro ⟨lam, hlam, m, L, e, hid⟩
  refine (one_constraint_certificate_fails_of_not_finiteDimensional
    not_finiteDimensional_finsupp_nat _ finslerCounter_shift_posDef).2.2
    ⟨lam, hlam, m, L, e, fun x => ?_⟩
  simpa using hid x

end Certificate

end StandaloneProofs.ModelEditingAndSafety.SLemmaFinslerAndCalabiQuadraticConvexity
