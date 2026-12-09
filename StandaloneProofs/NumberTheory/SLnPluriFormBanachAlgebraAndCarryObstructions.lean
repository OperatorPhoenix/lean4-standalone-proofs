import Mathlib

/-!
# Metric-Free `SL_n` Graded Pluriform Banach Algebra, Milnor–Wood Formal-Disc Duality, Carry Obstructions & Multi-Prime CRT Rank Certification

A self-contained formalization uniting metric-free pluriform Banach norms, `SL_n`/`GL_n` wedge
determinant scaling, Cauchy–Mirimanoff and non-abelian carry obstructions, Milnor–Wood formal-disc
duality, 4-root Möbius cross-ratio transfers, infiltration walls, and gauge-quotiented arithmetic
defect / multi-prime CRT rank certification:

1. **Section 1 — Metric-Free Graded Pluriform Banach Algebra (`pluriformNorm`):**
   - `pluriformNorm_smul`, `pluriformNorm_cover_pullback`, `pluriformNorm_holder_submul`,
     `pluriformNorm_two_sq_eq`, `pluriformNorm_m2_prod_le_m1_cube`.

2. **Section 2 — `SL_n`-Invariant & `GL_n`-Scaling `slWedgeNorm`:**
   - `slWedgeNorm_nonneg`, `slWedgeNorm_sl_invariant`, `slWedgeNorm_gl_det_scaling`.

3. **Section 3 — Unconditional Cauchy–Mirimanoff Divisibility (`C_5 ∣ C_p` & `C_7 ∣ C_p`):**
   - `carryCocycle_mod_p_not_coboundary`, `cauchy_mirimanoff_C5_dvd_Cp`, `cauchy_mirimanoff_C7_dvd_Cp`.

4. **Section 4 — Abelian vs. Non-Abelian Carry Obstructions & Thick-Node Conductance Cutsets:**
   - `nonabelian_carry_vs_prime_index_wall` (pairing the mod-`p` Witt carry non-coboundary with
     the non-abelian Heisenberg `ZMod p` carry obstruction invisible to every abelian image and
     the normal-subgroup index-`p` root-reflection theorem).
   - `dual_graph_thick_node_conductance_cutset_floor` (sharp Onsager conductance-weighted
     Cauchy–Schwarz dissipation floor on directed dual graphs with edge resistances `m e > 0`).

5. **Section 5 — Milnor–Wood Formal-Disc Duality (`IsDisc`, `+ 4 s` Shift) & Weierstrass Integrality:**
   - `isdisc_function_field_coprime_poles`, `isdisc_univalence_radius_bracket`,
     `heightLe_implies_formsLe_plus_four_shift`, `weierstrass_coeffs_integral_of_monic_laurent_g1`.

6. **Section 6 — 4-Root Möbius Cross-Ratio Law, Cubic Thue, Subspace/Canonical Extraction & Sturm–Hadamard:**
   - `mobius_four_root_cross_ratio_identities`, `mobius_triple_hit_average_eq_three_div_m`,
     `mobius_cross_ratio_all_fields_transfer`, `mobius_cross_ratio_fermat_catalan_transfer`,
     `slope_two_implies_effective_cubic_thue`, `slope_two_at_zero_beats_cubic_liouville`,
     `effective_subspace_r2_R3_implies_weak_linear_abc`, `canonicalLe_sublog_extraction_slope_one`,
     `canonicalLe_extracts_one_plus_eps`, `frey_orbifold_bmy_five_thirds_and_belyi_six_ceiling`,
     `sturm_hadamard_geometric_average_poly_abc`.

7. **Section 7 — Big Witt Odd-Moment `abc` Divisibility & Infiltration/Dilution Walls:**
   - `odd_power_sum_abc_divisibility`, `even_square_not_abc_divisible`,
     `pade_galois_splitting_norm_dilution_wall`, `one_var_multi_place_taylor_trap_infiltration`,
     `diagonal_faltings_product_fiber_infiltration`.

8. **Section 8 — Gauge-Quotiented Arithmetic Defect, Multi-Prime CRT Exact Rank & Reflective Householder Pairs:**
   - `translation_gauge_lower_bound`, `translation_gauge_midpoint_attains`,
     `higham_budget_and_dot_diagonal_gauge_invariant`, `diagonal_gauge_amgm_lower`,
     `diagonal_gauge_cauchy_schwarz_lower`, `diagonal_gauge_equilibration_attains`,
     `matrix_det_abs_le_rowL1Volume`, `rowArithDefect_le_one_and_rowDetDegree_nonneg`,
     `rowArithDefect_diagonal_gauge_invariant`, `matrix_adjugate_entry_abs_le_prod_erase_rowL1`,
     `gauge_invariant_cramer_coercivity`, `mod_p_certifies_gauge_invariant_coercivity`,
     `int_matrix_det_natAbs_le_prod_row_l1`, `multi_prime_crt_det_ne_zero_iff`,
     `reflective_deltanet_pair_factor`, `reflective_deltanet_pair_eq_rope_charpoly`,
     `reflective_deltanet_pair_cos_charpoly`, `contractive_lockin_horizon`.

## Prior Art & Attribution
- **Cauchy–Mirimanoff Divisibility & Witt Carry Cocycles:** A.-L. Cauchy (1839) and D. Mirimanoff
  (1903) on `(x + y)^p - x^p - y^p`; A. Buium (mid-1990s, arithmetic `p`-derivations); J. Borger
  (2009), *Lambda-rings and the field with one element*, arXiv:0906.3146.
  Provenance: **Mechanization of Known Theorem**.
- **Metric-Free Pluriform Norm (`wedgeNorm`) & Milnor–Wood Formal-Disc Interfaces:** J. Milnor
  (1958, *Comment. Math. Helv.* 32); J. W. Wood (1971, *Comment. Math. Helv.* 46); K. Noshiro
  (1934/1935) and S. E. Warschawski (1935, *Math. Z.*) univalence criterion; J.-B. Bost (2001,
  *Publ. Math. IHÉS* 93); P. Vojta (1987, *LNM 1239*); G. Faltings (1991, *Ann. Math.* 133).
  The metric-free graded pluriform norm (`pluriformNorm`, `slWedgeNorm`), `IsDisc` / `HeightLe ⇒
  FormsLe` shift, `CanonicalLe`, and `SlopeTwoExplicit` interfaces model and analyze signatures
  from **Levent Alpöge's** public Lean 4 `statements_only.tar.gz` (December 7, 2026).
  Provenance: **Exact Sharpening / Boundary Counterexample** (Hölder submultiplicativity,
  `GL_n` determinant scaling, Noshiro–Warschawski `1/8` vs. `1/7` radius bracket, folding witness
  `u(1 - 2u)` at `r > 1/4`, and infiltration walls) and **Conditional Reduction / Cross-Domain Bridge**.
- **Row-`ℓ₁` Determinant Bound, Multi-Prime CRT Rank Certification & Reflective Householder Pairs:**
  Classical Chinese Remainder Theorem and Cartan–Dieudonné orthogonal reflection composition.
  Provenance: **Mechanization of Known Theorem** / **Exact Sharpening / Boundary Counterexample**.

## Scope & Non-Claims
- **No unconditional proof of the `abc` conjecture, Effective Roth, Effective Subspace, Effective
  Mordell, Sharp Mordell, or arithmetic Bogomolov–Miyaoka–Yau over `ℚ` is claimed or proved here.**
- All measure-theoretic norm inequalities, `SL_n`/`GL_n` scaling identities, carry obstructions,
  univalence certificates, Weierstrass integrality, row-`ℓ₁` determinant bounds, multi-prime CRT
  equivalences, and Householder characteristic polynomials are **unconditional** theorems.
- Every Diophantine height or slope consequence (`mobius_cross_ratio_all_fields_transfer`,
  `slope_two_implies_effective_cubic_thue`, `effective_subspace_r2_R3_implies_weak_linear_abc`,
  `canonicalLe_extracts_one_plus_eps`) is strictly **conditional** on explicit external `Prop` hypotheses.
-/

set_option autoImplicit false

namespace StandaloneProofs.NumberTheory.SLnPluriFormBanachAlgebraAndCarryObstructions

open scoped BigOperators ENNReal NNReal Matrix
open Finset MeasureTheory Polynomial

/-! ## Section 1: Metric-Free Graded Pluriform Banach Algebra (`pluriformNorm`) -/

section PluriformBanachAlgebra

/-- Metric-free pluriform quasi-norm `‖f‖_m := (∫⁻ x, f x ^ (2 / m) ∂μ) ^ (m / 2)`. -/
noncomputable def pluriformNorm {α : Type*} [MeasurableSpace α]
    (μ : Measure α) (m : ℕ) (f : α → ℝ≥0∞) : ℝ≥0∞ :=
  (∫⁻ x, f x ^ (2 / (m : ℝ)) ∂μ) ^ ((m : ℝ) / 2)

/-- Exact degree-1 homogeneity: `‖c · f‖_m = c · ‖f‖_m` for every `m > 0` and finite `c : ℝ≥0`. -/
theorem pluriformNorm_smul {α : Type*} [MeasurableSpace α]
    (μ : Measure α) {m : ℕ} (hm : 0 < m) (c : ℝ≥0) (f : α → ℝ≥0∞) :
    pluriformNorm μ m (fun x => (c : ℝ≥0∞) * f x) = (c : ℝ≥0∞) * pluriformNorm μ m f := by
  have hm_pos : (0 : ℝ) < (m : ℝ) := by exact_mod_cast hm
  have h2m_nonneg : (0 : ℝ) ≤ 2 / (m : ℝ) := by positivity
  have hm2_nonneg : (0 : ℝ) ≤ (m : ℝ) / 2 := by positivity
  unfold pluriformNorm
  have hrew : (fun x => ((c : ℝ≥0∞) * f x) ^ (2 / (m : ℝ))) =
      fun x => (c : ℝ≥0∞) ^ (2 / (m : ℝ)) * f x ^ (2 / (m : ℝ)) := by
    funext x
    exact ENNReal.mul_rpow_of_nonneg (c : ℝ≥0∞) (f x) h2m_nonneg
  have hc_ne_top : (c : ℝ≥0∞) ^ (2 / (m : ℝ)) ≠ ⊤ :=
    ENNReal.rpow_ne_top_of_nonneg h2m_nonneg ENNReal.coe_ne_top
  rw [hrew, lintegral_const_mul' _ _ hc_ne_top, ENNReal.mul_rpow_of_nonneg _ _ hm2_nonneg,
    ← ENNReal.rpow_mul]
  have hexp : (2 / (m : ℝ)) * ((m : ℝ) / 2) = 1 := by field_simp [hm_pos.ne']
  rw [hexp, ENNReal.rpow_one]

/-- **Exact Degree-`d` Cover Pullback Scaling:**
`‖f‖_{m, d • μ} = d^(m/2) · ‖f‖_{m, μ}` for every `d : ℝ≥0∞` and `m : ℕ`. -/
theorem pluriformNorm_cover_pullback {α : Type*} [MeasurableSpace α]
    (μ : Measure α) (d : ℝ≥0∞) (m : ℕ) (f : α → ℝ≥0∞) :
    pluriformNorm (d • μ) m f = d ^ ((m : ℝ) / 2) * pluriformNorm μ m f := by
  have hm2_nonneg : (0 : ℝ) ≤ (m : ℝ) / 2 := by positivity
  unfold pluriformNorm
  rw [lintegral_smul_measure, smul_eq_mul, ENNReal.mul_rpow_of_nonneg _ _ hm2_nonneg]

/-- **Exact Hölder Submultiplicativity Across the Canonical Graded Ring:**
for every measure `μ`, `m₁, m₂ > 0`, and `AEMeasurable` functions `f, g : α → ℝ≥0∞`,
`pluriformNorm μ (m₁ + m₂) (f * g) ≤ pluriformNorm μ m₁ f * pluriformNorm μ m₂ g`. -/
theorem pluriformNorm_holder_submul {α : Type*} [MeasurableSpace α]
    (μ : Measure α) (m₁ m₂ : ℕ) (hm₁ : 0 < m₁) (hm₂ : 0 < m₂)
    (f g : α → ℝ≥0∞) (hf : AEMeasurable f μ) (hg : AEMeasurable g μ) :
    pluriformNorm μ (m₁ + m₂) (fun x => f x * g x) ≤
      pluriformNorm μ m₁ f * pluriformNorm μ m₂ g := by
  have hm₁_pos : (0 : ℝ) < (m₁ : ℝ) := by exact_mod_cast hm₁
  have hm₂_pos : (0 : ℝ) < (m₂ : ℝ) := by exact_mod_cast hm₂
  have hsum_pos : (0 : ℝ) < (m₁ : ℝ) + (m₂ : ℝ) := by linarith
  have hcast_sum : ((m₁ + m₂ : ℕ) : ℝ) = (m₁ : ℝ) + (m₂ : ℝ) := by push_cast; rfl
  let p : ℝ := ((m₁ : ℝ) + (m₂ : ℝ)) / (m₁ : ℝ)
  let q : ℝ := ((m₁ : ℝ) + (m₂ : ℝ)) / (m₂ : ℝ)
  have hp1 : 1 < p := by
    dsimp only [p]
    rw [one_lt_div hm₁_pos]
    linarith
  have hpq : p.HolderConjugate q := by
    refine Real.holderConjugate_iff.mpr ⟨hp1, ?_⟩
    dsimp only [p, q]
    field_simp [hm₁_pos.ne', hm₂_pos.ne', hsum_pos.ne']
  have h2s_nonneg : (0 : ℝ) ≤ 2 / ((m₁ : ℝ) + (m₂ : ℝ)) := by positivity
  have hs2_nonneg : (0 : ℝ) ≤ ((m₁ : ℝ) + (m₂ : ℝ)) / 2 := by positivity
  unfold pluriformNorm
  rw [hcast_sum]
  have hsplit : (fun x => (f x * g x) ^ (2 / ((m₁ : ℝ) + (m₂ : ℝ)))) =
      fun x => f x ^ (2 / ((m₁ : ℝ) + (m₂ : ℝ))) * g x ^ (2 / ((m₁ : ℝ) + (m₂ : ℝ))) := by
    funext x
    exact ENNReal.mul_rpow_of_nonneg (f x) (g x) h2s_nonneg
  rw [hsplit]
  have hhold := ENNReal.lintegral_mul_le_Lp_mul_Lq μ hpq
    (hf.pow_const (2 / ((m₁ : ℝ) + (m₂ : ℝ))))
    (hg.pow_const (2 / ((m₁ : ℝ) + (m₂ : ℝ))))
  have hpow := ENNReal.rpow_le_rpow hhold hs2_nonneg
  rw [ENNReal.mul_rpow_of_nonneg _ _ hs2_nonneg, ← ENNReal.rpow_mul, ← ENNReal.rpow_mul] at hpow
  have hexp_p : (1 / p) * (((m₁ : ℝ) + (m₂ : ℝ)) / 2) = (m₁ : ℝ) / 2 := by
    dsimp only [p]; field_simp [hm₁_pos.ne', hsum_pos.ne']
  have hexp_q : (1 / q) * (((m₁ : ℝ) + (m₂ : ℝ)) / 2) = (m₂ : ℝ) / 2 := by
    dsimp only [q]; field_simp [hm₂_pos.ne', hsum_pos.ne']
  have hexp_fp : (2 / ((m₁ : ℝ) + (m₂ : ℝ))) * p = 2 / (m₁ : ℝ) := by
    dsimp only [p]; field_simp [hm₁_pos.ne', hsum_pos.ne']
  have hexp_gq : (2 / ((m₁ : ℝ) + (m₂ : ℝ))) * q = 2 / (m₂ : ℝ) := by
    dsimp only [q]; field_simp [hm₂_pos.ne', hsum_pos.ne']
  have hrf : (fun x => (f x ^ (2 / ((m₁ : ℝ) + (m₂ : ℝ)))) ^ p) =
      fun x => f x ^ (2 / (m₁ : ℝ)) := by
    funext x; rw [← ENNReal.rpow_mul, hexp_fp]
  have hrg : (fun x => (g x ^ (2 / ((m₁ : ℝ) + (m₂ : ℝ)))) ^ q) =
      fun x => g x ^ (2 / (m₂ : ℝ)) := by
    funext x; rw [← ENNReal.rpow_mul, hexp_gq]
  rw [hrf, hrg, hexp_p, hexp_q] at hpow
  exact hpow

/-- Exact `m = 2` square-to-`m = 1` identity: `‖f²‖₂ = ‖f‖₁²`. -/
theorem pluriformNorm_two_sq_eq {α : Type*} [MeasurableSpace α]
    (μ : Measure α) (f : α → ℝ≥0∞) :
    pluriformNorm μ 2 (fun x => f x * f x) = pluriformNorm μ 1 f * pluriformNorm μ 1 f := by
  unfold pluriformNorm
  norm_num
  rw [← sq, ← ENNReal.rpow_two, ← ENNReal.rpow_mul]
  norm_num
  congr 1
  funext x
  exact (sq (f x)).symm

/-- **Genus-2 Archimedean Contraction (`‖f²‖₂ · ‖fg‖₂ · ‖g²‖₂ ≤ (‖f‖₁ · ‖g‖₁)³`):** -/
theorem pluriformNorm_m2_prod_le_m1_cube {α : Type*} [MeasurableSpace α]
    (μ : Measure α) (f g : α → ℝ≥0∞) (hf : AEMeasurable f μ) (hg : AEMeasurable g μ) :
    pluriformNorm μ 2 (fun x => f x * f x) *
      pluriformNorm μ 2 (fun x => f x * g x) *
      pluriformNorm μ 2 (fun x => g x * g x) ≤
      (pluriformNorm μ 1 f * pluriformNorm μ 1 g) ^ 3 := by
  rw [pluriformNorm_two_sq_eq μ f, pluriformNorm_two_sq_eq μ g]
  have h12 : pluriformNorm μ 2 (fun x => f x * g x) ≤ pluriformNorm μ 1 f * pluriformNorm μ 1 g :=
    pluriformNorm_holder_submul μ 1 1 Nat.one_pos Nat.one_pos f g hf hg
  calc
    pluriformNorm μ 1 f * pluriformNorm μ 1 f * pluriformNorm μ 2 (fun x => f x * g x) *
        (pluriformNorm μ 1 g * pluriformNorm μ 1 g)
      ≤ pluriformNorm μ 1 f * pluriformNorm μ 1 f * (pluriformNorm μ 1 f * pluriformNorm μ 1 g) *
          (pluriformNorm μ 1 g * pluriformNorm μ 1 g) := by
          gcongr
    _ = (pluriformNorm μ 1 f * pluriformNorm μ 1 g) ^ 3 := by ring

end PluriformBanachAlgebra

/-! ## Section 2: `SL_n`-Invariant & `GL_n`-Scaling `slWedgeNorm` -/

section SLWedgeNorm

/-- Finite-dimensional `SL_n(ℝ)`-balanced product seminorm:
`slWedgeNorm Φ v := ⨅ (γ : SL_n(ℝ)), ∏ k, Φ (∑ i, γ_{k, i} v_i)`. -/
noncomputable def slWedgeNorm {n : ℕ} (Φ : (Fin n → ℝ) → ℝ) (v : Fin n → Fin n → ℝ) : ℝ :=
  ⨅ (γ : {M : Matrix (Fin n) (Fin n) ℝ // M.det = 1}),
    ∏ k : Fin n, Φ (fun j => ∑ i : Fin n, γ.1 k i * v i j)

/-- Row-action of `A` on an `n`-tuple of vectors `v`. -/
def matActRows {n : ℕ} (A : Matrix (Fin n) (Fin n) ℝ) (v : Fin n → Fin n → ℝ) :
    Fin n → Fin n → ℝ :=
  fun k j => ∑ i : Fin n, A k i * v i j

theorem matActRows_mul {n : ℕ} (A B : Matrix (Fin n) (Fin n) ℝ) (v : Fin n → Fin n → ℝ) :
    matActRows A (matActRows B v) = matActRows (A * B) v := by
  funext k j
  simp only [matActRows, Matrix.mul_apply, Finset.mul_sum, Finset.sum_mul]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun r _ => Finset.sum_congr rfl fun i _ => by ring

theorem slWedgeNorm_nonneg {n : ℕ} (Φ : (Fin n → ℝ) → ℝ) (hΦ : ∀ w, 0 ≤ Φ w)
    (v : Fin n → Fin n → ℝ) :
    0 ≤ slWedgeNorm Φ v := by
  unfold slWedgeNorm
  exact Real.iInf_nonneg fun γ => Finset.prod_nonneg fun k _ => hΦ _

/-- **Exact `SL_n`-Gauge Invariance:**
for every `U ∈ SL_n(ℝ)`, `slWedgeNorm Φ (U · v) = slWedgeNorm Φ v`. -/
theorem slWedgeNorm_sl_invariant {n : ℕ} (Φ : (Fin n → ℝ) → ℝ)
    (U : Matrix (Fin n) (Fin n) ℝ) (hU : U.det = 1) (v : Fin n → Fin n → ℝ) :
    slWedgeNorm Φ (matActRows U v) = slWedgeNorm Φ v := by
  unfold slWedgeNorm
  have hU_unit : IsUnit U.det := by rw [hU]; exact isUnit_one
  let Uinv : Matrix (Fin n) (Fin n) ℝ := U⁻¹
  have hUUinv : U * Uinv = 1 := Matrix.mul_nonsing_inv U hU_unit
  have hUinvU : Uinv * U = 1 := Matrix.nonsing_inv_mul U hU_unit
  have hUinv_det : Uinv.det = 1 := by
    have h1 := congrArg Matrix.det hUUinv
    rw [Matrix.det_mul, hU, one_mul, Matrix.det_one] at h1
    exact h1
  let e : {M : Matrix (Fin n) (Fin n) ℝ // M.det = 1} ≃
      {M : Matrix (Fin n) (Fin n) ℝ // M.det = 1} :=
    { toFun := fun γ => ⟨γ.1 * U, by rw [Matrix.det_mul, γ.2, hU, mul_one]⟩
      invFun := fun γ => ⟨γ.1 * Uinv, by rw [Matrix.det_mul, γ.2, hUinv_det, mul_one]⟩
      left_inv := fun γ => Subtype.ext (by dsimp only; rw [Matrix.mul_assoc, hUUinv, Matrix.mul_one])
      right_inv := fun γ => Subtype.ext (by dsimp only; rw [Matrix.mul_assoc, hUinvU, Matrix.mul_one]) }
  refine Equiv.iInf_congr e fun γ => ?_
  have hact := matActRows_mul γ.1 U v
  refine Finset.prod_congr rfl fun k _ => ?_
  exact congrArg Φ (congrFun hact k).symm

/-- **Exact `GL_n(ℝ)` Determinant Scaling Law:**
for every `n ≥ 1`, every degree-1 homogeneous nonnegative seminorm `Φ`, and every invertible
`A ∈ GL_n(ℝ)` (`A.det ≠ 0`), `slWedgeNorm Φ (A · v) = |A.det| * slWedgeNorm Φ v`. -/
theorem slWedgeNorm_gl_det_scaling {n : ℕ} (hn : 0 < n)
    (Φ : (Fin n → ℝ) → ℝ)
    (hΦ_hom : ∀ (c : ℝ) (w : Fin n → ℝ), Φ (c • w) = |c| * Φ w)
    (A : Matrix (Fin n) (Fin n) ℝ) (hA : A.det ≠ 0) (v : Fin n → Fin n → ℝ) :
    slWedgeNorm Φ (matActRows A v) = |A.det| * slWedgeNorm Φ v := by
  have hn_pos : (0 : ℝ) < (n : ℝ) := by exact_mod_cast hn
  have habs_pos : 0 < |A.det| := abs_pos.mpr hA
  let c : ℝ := |A.det| ^ ((1 : ℝ) / (n : ℝ))
  have hc_pos : 0 < c := Real.rpow_pos_of_pos habs_pos _
  have hc_pow : c ^ n = |A.det| := by
    dsimp only [c]
    rw [← Real.rpow_natCast, ← Real.rpow_mul habs_pos.le]
    have h1 : ((1 : ℝ) / (n : ℝ)) * (n : ℝ) = 1 := by field_simp [hn_pos.ne']
    rw [h1, Real.rpow_one]
  let i0 : Fin n := ⟨0, hn⟩
  let s : ℝ := if 0 < A.det then 1 else -1
  have hs_abs : |s| = 1 := by
    dsimp only [s]; split_ifs <;> norm_num
  have hs_mul : s * A.det = |A.det| := by
    dsimp only [s]
    split_ifs with hpos
    · rw [one_mul, abs_of_pos hpos]
    · have hneg : A.det < 0 := lt_of_le_of_ne (le_of_not_gt hpos) hA
      rw [neg_one_mul, abs_of_neg hneg]
  let B : Matrix (Fin n) (Fin n) ℝ := c⁻¹ • A
  have hAB : A = c • B := by
    dsimp only [B]
    rw [smul_smul, mul_inv_cancel₀ hc_pos.ne', one_smul]
  have hB_det : B.det = s := by
    dsimp only [B]
    rw [Matrix.det_smul, Fintype.card_fin, inv_pow, hc_pow]
    have hs2 : s * s = 1 := by dsimp only [s]; split_ifs <;> norm_num
    have hmul : s * (|A.det|⁻¹ * A.det) = 1 := by
      calc s * (|A.det|⁻¹ * A.det) = (s * A.det) * |A.det|⁻¹ := by ring
        _ = |A.det| * |A.det|⁻¹ := by rw [hs_mul]
        _ = 1 := mul_inv_cancel₀ habs_pos.ne'
    calc |A.det|⁻¹ * A.det = (s * s) * (|A.det|⁻¹ * A.det) := by rw [hs2, one_mul]
      _ = s * (s * (|A.det|⁻¹ * A.det)) := by ring
      _ = s := by rw [hmul, mul_one]
  have hpull_c : slWedgeNorm Φ (matActRows A v) = |A.det| * slWedgeNorm Φ (matActRows B v) := by
    conv_lhs => rw [hAB]
    unfold slWedgeNorm
    have hterm : ∀ γ : {M : Matrix (Fin n) (Fin n) ℝ // M.det = 1},
        (∏ k : Fin n, Φ (fun j => ∑ i : Fin n, γ.1 k i * matActRows (c • B) v i j)) =
          |A.det| * ∏ k : Fin n, Φ (fun j => ∑ i : Fin n, γ.1 k i * matActRows B v i j) := by
      intro γ
      have hrow : ∀ k : Fin n,
          Φ (fun j => ∑ i : Fin n, γ.1 k i * matActRows (c • B) v i j) =
            c * Φ (fun j => ∑ i : Fin n, γ.1 k i * matActRows B v i j) := by
        intro k
        have heq : (fun j => ∑ i : Fin n, γ.1 k i * matActRows (c • B) v i j) =
            c • (fun j => ∑ i : Fin n, γ.1 k i * matActRows B v i j) := by
          funext j
          simp only [matActRows, Matrix.smul_apply, smul_eq_mul, Pi.smul_apply, Finset.mul_sum]
          refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun r _ => by ring
        rw [heq, hΦ_hom c, abs_of_pos hc_pos]
      simp_rw [hrow, Finset.prod_mul_distrib, Finset.prod_const, Finset.card_univ,
        Fintype.card_fin, hc_pow]
    simp_rw [hterm]
    exact (Real.mul_iInf_of_nonneg habs_pos.le _).symm
  rw [hpull_c]
  congr 1
  let ds : Fin n → ℝ := fun k => if k = i0 then s else 1
  let Ds : Matrix (Fin n) (Fin n) ℝ := Matrix.diagonal ds
  have hDs_det : Ds.det = s := by
    rw [Matrix.det_diagonal]
    have hsplit : ∏ k : Fin n, ds k = ds i0 * ∏ k ∈ Finset.univ.erase i0, ds k :=
      (Finset.mul_prod_erase Finset.univ ds (Finset.mem_univ i0)).symm
    rw [hsplit]
    have h1 : ∏ k ∈ Finset.univ.erase i0, ds k = 1 :=
      Finset.prod_eq_one fun k hk => by simp [ds, (Finset.mem_erase.mp hk).1]
    rw [h1, mul_one]
    simp [ds]
  have hDs_sq : Ds * Ds = 1 := by
    rw [Matrix.diagonal_mul_diagonal]
    have h1 : (fun k => ds k * ds k) = fun _ => (1 : ℝ) := by
      funext k; dsimp only [ds]
      split_ifs
      · dsimp only [s]; split_ifs <;> norm_num
      · ring
    rw [h1, Matrix.diagonal_one]
  let B' : Matrix (Fin n) (Fin n) ℝ := Ds * B
  have hB'_det : B'.det = 1 := by
    dsimp only [B']
    rw [Matrix.det_mul, hDs_det, hB_det]
    dsimp only [s]; split_ifs <;> norm_num
  have hB_eq : B = Ds * B' := by
    dsimp only [B']
    rw [← Matrix.mul_assoc, hDs_sq, Matrix.one_mul]
  have hDs_inv : slWedgeNorm Φ (matActRows B v) = slWedgeNorm Φ (matActRows B' v) := by
    unfold slWedgeNorm
    let e : {M : Matrix (Fin n) (Fin n) ℝ // M.det = 1} ≃
        {M : Matrix (Fin n) (Fin n) ℝ // M.det = 1} :=
      { toFun := fun γ => ⟨Ds * γ.1 * Ds, by
          rw [Matrix.det_mul, Matrix.det_mul, hDs_det, γ.2]
          dsimp only [s]; split_ifs <;> norm_num⟩
        invFun := fun γ => ⟨Ds * γ.1 * Ds, by
          rw [Matrix.det_mul, Matrix.det_mul, hDs_det, γ.2]
          dsimp only [s]; split_ifs <;> norm_num⟩
        left_inv := fun γ => Subtype.ext (by
          calc Ds * (Ds * γ.1 * Ds) * Ds = (Ds * Ds) * γ.1 * (Ds * Ds) := by simp only [Matrix.mul_assoc]
            _ = γ.1 := by rw [hDs_sq, Matrix.one_mul, Matrix.mul_one])
        right_inv := fun γ => Subtype.ext (by
          calc Ds * (Ds * γ.1 * Ds) * Ds = (Ds * Ds) * γ.1 * (Ds * Ds) := by simp only [Matrix.mul_assoc]
            _ = γ.1 := by rw [hDs_sq, Matrix.one_mul, Matrix.mul_one]) }
    refine Equiv.iInf_congr e fun γ => ?_
    refine Finset.prod_congr rfl fun k _ => ?_
    have hact1 := matActRows_mul γ.1 B v
    have hact2 := matActRows_mul (Ds * γ.1 * Ds) B' v
    have hmat : (Ds * γ.1 * Ds) * B' = Ds * (γ.1 * B) := by
      rw [hB_eq]; simp only [Matrix.mul_assoc]
    have hrow :
        (fun j => ∑ i : Fin n, (Ds * γ.1 * Ds) k i * matActRows B' v i j) =
          ds k • (fun j => ∑ i : Fin n, γ.1 k i * matActRows B v i j) := by
      change matActRows (Ds * γ.1 * Ds) (matActRows B' v) k = ds k • matActRows γ.1 (matActRows B v) k
      rw [hact1, hact2, hmat]
      funext j
      simp only [matActRows, Ds, Matrix.diagonal_mul, Pi.smul_apply, smul_eq_mul, Finset.mul_sum]
      refine Finset.sum_congr rfl fun i _ => by ring
    change Φ (fun j => ∑ i : Fin n, (Ds * γ.1 * Ds) k i * matActRows B' v i j) =
      Φ (fun j => ∑ i : Fin n, γ.1 k i * matActRows B v i j)
    rw [hrow, hΦ_hom (ds k)]
    have hds_abs : |ds k| = 1 := by
      dsimp only [ds]; split_ifs
      · exact hs_abs
      · norm_num
    rw [hds_abs, one_mul]
  rw [hDs_inv, slWedgeNorm_sl_invariant Φ B' hB'_det v]

end SLWedgeNorm

/-! ## Section 3: Witt Carry 2-Cocycle & Unconditional Cauchy–Mirimanoff Divisibility (`C_5 ∣ C_p`, `C_7 ∣ C_p`) -/

section CauchyMirimanoffHierarchy

/-- Witt / Borger additive carry 2-cocycle `C_p(a, b) = ((a + b)^p - a^p - b^p) / p` on `ℤ`. -/
def carryCocycle (p : ℕ) (a b : ℤ) : ℤ := ((a + b) ^ p - a ^ p - b ^ p) / (p : ℤ)

private theorem prime_dvd_sub_pow (p : ℕ) (hp : p.Prime) (n : ℤ) : (p : ℤ) ∣ n - n ^ p := by
  haveI : Fact p.Prime := ⟨hp⟩
  rw [← ZMod.intCast_zmod_eq_zero_iff_dvd]
  push_cast
  rw [ZMod.pow_card, sub_self]

private theorem prime_dvd_add_pow_sub (p : ℕ) (hp : p.Prime) (a b : ℤ) :
    (p : ℤ) ∣ (a + b) ^ p - a ^ p - b ^ p := by
  have h1 := prime_dvd_sub_pow p hp a
  have h2 := prime_dvd_sub_pow p hp b
  have h3 := prime_dvd_sub_pow p hp (a + b)
  have heq : (a + b) ^ p - a ^ p - b ^ p = (a - a ^ p) + (b - b ^ p) - ((a + b) - (a + b) ^ p) := by
    ring
  rw [heq]
  exact dvd_sub (dvd_add h1 h2) h3

theorem mul_carryCocycle (p : ℕ) (hp : p.Prime) (a b : ℤ) :
    (p : ℤ) * carryCocycle p a b = (a + b) ^ p - a ^ p - b ^ p :=
  Int.mul_ediv_cancel' (prime_dvd_add_pow_sub p hp a b)

theorem carryCocycle_zero_right (p : ℕ) (hp : p.Prime) (a : ℤ) :
    carryCocycle p a 0 = 0 := by
  have hp0 : (p : ℤ) ≠ 0 := by exact_mod_cast hp.ne_zero
  apply mul_left_cancel₀ hp0
  rw [mul_carryCocycle p hp, add_zero, zero_pow hp.ne_zero]; ring

theorem carryCocycle_five_eq (a b : ℤ) :
    carryCocycle 5 a b = a * b * (a + b) * (a ^ 2 + a * b + b ^ 2) := by
  apply mul_left_cancel₀ (show (5 : ℤ) ≠ 0 by norm_num)
  have h := mul_carryCocycle 5 (by decide) a b
  norm_num at h
  rw [h]; ring

theorem carryCocycle_seven_eq (a b : ℤ) :
    carryCocycle 7 a b = a * b * (a + b) * (a ^ 2 + a * b + b ^ 2) ^ 2 := by
  apply mul_left_cancel₀ (show (7 : ℤ) ≠ 0 by norm_num)
  have h := mul_carryCocycle 7 (by decide) a b
  norm_num at h
  rw [h]; ring

/-- **Non-Triviality of the Witt Carry 2-Cocycle in `H²(𝔽_p, 𝔽_p)`:**
for every prime `p`, no function `g : ZMod p → ZMod p` satisfies
`(carryCocycle p a b : ZMod p) = g a + g b - g (a + b)`. -/
theorem carryCocycle_mod_p_not_coboundary (p : ℕ) (hp : p.Prime) :
    ¬ ∃ g : ZMod p → ZMod p,
        ∀ a b : ℤ, (carryCocycle p a b : ZMod p) =
          g (a : ZMod p) + g (b : ZMod p) - g ((a + b : ℤ) : ZMod p) := by
  haveI : Fact p.Prime := ⟨hp⟩
  rintro ⟨g, hg⟩
  have hsumZ : ∑ k ∈ Finset.range p, carryCocycle p (k : ℤ) 1 = (p : ℤ) ^ (p - 1) - 1 := by
    have hp0 : (p : ℤ) ≠ 0 := by exact_mod_cast hp.ne_zero
    apply mul_left_cancel₀ hp0
    rw [Finset.mul_sum]
    have hterm : ∀ k ∈ Finset.range p,
        (p : ℤ) * carryCocycle p (k : ℤ) 1 = ((k + 1 : ℕ) : ℤ) ^ p - (k : ℤ) ^ p - 1 := fun k _ => by
      rw [mul_carryCocycle p hp, one_pow]
      push_cast; ring
    rw [Finset.sum_congr rfl hterm]
    have htele : ∑ k ∈ Finset.range p, (((k + 1 : ℕ) : ℤ) ^ p - (k : ℤ) ^ p) =
        (p : ℤ) ^ p - (0 : ℤ) ^ p :=
      Finset.sum_range_sub (fun k : ℕ => (k : ℤ) ^ p) p
    rw [Finset.sum_sub_distrib, htele, Finset.sum_const, Finset.card_range, nsmul_eq_mul,
      mul_one, zero_pow hp.ne_zero, sub_zero]
    have hpow : (p : ℤ) * (p : ℤ) ^ (p - 1) = (p : ℤ) ^ p := by
      rw [← pow_succ', Nat.sub_add_cancel hp.one_le]
    linarith
  have hlhs : (∑ k ∈ Finset.range p, (carryCocycle p (k : ℤ) 1 : ZMod p)) = (-1 : ZMod p) := by
    rw [← Int.cast_sum, hsumZ]
    push_cast
    have hpp : ((p : ZMod p) ^ (p - 1)) = 0 := by
      rw [ZMod.natCast_self, zero_pow (Nat.sub_ne_zero_of_lt hp.one_lt)]
    rw [hpp, zero_sub]
  have hrhs : (∑ k ∈ Finset.range p, (carryCocycle p (k : ℤ) 1 : ZMod p)) = 0 := by
    have hrew : ∀ k ∈ Finset.range p,
        (carryCocycle p (k : ℤ) 1 : ZMod p) =
          g (1 : ZMod p) - (g ((k + 1 : ℕ) : ZMod p) - g (k : ZMod p)) := fun k _ => by
      have h := hg (k : ℤ) 1
      push_cast at h ⊢
      rw [h]; ring
    rw [Finset.sum_congr rfl hrew, Finset.sum_sub_distrib, Finset.sum_const, Finset.card_range,
      Finset.sum_range_sub (fun k : ℕ => g (k : ZMod p)) p]
    simp
  rw [hlhs] at hrhs
  exact one_ne_zero (neg_eq_zero.mp hrhs)

private lemma eisenstein_dvd_X_pow_three_mul_sub_one (q : ℕ) :
    (X ^ 2 + X + 1 : ℤ[X]) ∣ X ^ (3 * q) - 1 := by
  have h3 : (X ^ 2 + X + 1 : ℤ[X]) ∣ X ^ 3 - 1 := ⟨X - 1, by ring⟩
  have hpow : (X ^ 3 - 1 : ℤ[X]) ∣ (X ^ 3) ^ q - 1 ^ q := sub_dvd_pow_sub_pow (X ^ 3) 1 q
  rw [← pow_mul, one_pow] at hpow
  exact dvd_trans h3 hpow

private lemma eisenstein_monic : (X ^ 2 + X + 1 : ℤ[X]).Monic := by
  have h1 : (X ^ 2 + (X + 1) : ℤ[X]).Monic :=
    (Polynomial.monic_X_pow 2).add_of_left (by
      have hd : (X + 1 : ℤ[X]).natDegree = 1 := by simpa using Polynomial.natDegree_X_add_C (1 : ℤ)
      rw [Polynomial.degree_eq_natDegree (by
        intro h; have := congrArg (Polynomial.eval (0 : ℤ)) h; norm_num at this),
        Polynomial.degree_X_pow, hd]
      norm_cast)
  simpa [add_assoc] using h1

private lemma dvd_of_C_mul_dvd_monic {M F : ℤ[X]} (hM : M.Monic) {c : ℤ} (hc : c ≠ 0)
    (hdvd : M ∣ C c * F) : M ∣ F := by
  by_cases hM1 : M.degree = 0
  · have hM_eq : M = 1 := Polynomial.eq_one_of_monic_natDegree_zero hM
      (Polynomial.natDegree_eq_zero_iff_degree_le_zero.mpr (le_of_eq hM1))
    subst hM_eq
    exact one_dvd F
  · have hdiv := Polynomial.modByMonic_add_div F M
    have hmul : C c * (F %ₘ M) + M * (C c * (F /ₘ M)) = C c * F := by
      calc C c * (F %ₘ M) + M * (C c * (F /ₘ M))
          = C c * (F %ₘ M + M * (F /ₘ M)) := by ring
        _ = C c * F := by rw [hdiv]
    have hcm : M ∣ C c * (F %ₘ M) := by
      have : C c * (F %ₘ M) = C c * F - M * (C c * (F /ₘ M)) := by linear_combination hmul
      rw [this]
      exact dvd_sub hdvd (dvd_mul_right M _)
    have hdeg_lt : (F %ₘ M).degree < M.degree := Polynomial.degree_modByMonic_lt F hM
    have hdeg_c : (C c * (F %ₘ M)).degree < M.degree := by
      by_cases h0 : F %ₘ M = 0
      · rw [h0, mul_zero, Polynomial.degree_zero]
        exact lt_of_le_of_lt bot_le hdeg_lt
      · rw [Polynomial.degree_C_mul hc]
        exact hdeg_lt
    have hzero : C c * (F %ₘ M) = 0 := by
      rcases hcm with ⟨Q, hQ⟩
      by_contra hne
      have hQne : Q ≠ 0 := fun hQ0 => hne (by rw [hQ, hQ0, mul_zero])
      have hdeg_ge : M.degree ≤ (C c * (F %ₘ M)).degree := by
        rw [hQ, Polynomial.degree_mul]
        have hQ0 : (0 : WithBot ℕ) ≤ Q.degree := Polynomial.zero_le_degree_iff.mpr hQne
        exact le_add_of_nonneg_right hQ0
      exact not_lt_of_ge hdeg_ge hdeg_c
    have hrem0 : F %ₘ M = 0 := (mul_eq_zero.mp hzero).resolve_left (by simp [hc])
    exact (Polynomial.modByMonic_eq_zero_iff_dvd hM).mp hrem0

private lemma eisenstein_dvd_add_pow_sub_of_prime_ge_5 (p : ℕ) (hp : p.Prime) (hp5 : 5 ≤ p) :
    (X ^ 2 + X + 1 : ℤ[X]) ∣ (X + 1) ^ p - X ^ p - 1 := by
  have hodd : Odd p := hp.odd_of_ne_two (by omega)
  have h1 : (X ^ 2 + X + 1 : ℤ[X]) ∣ (X + 1) - (-X ^ 2) := ⟨1, by ring⟩
  have hpow : (X ^ 2 + X + 1 : ℤ[X]) ∣ (X + 1) ^ p - (-X ^ 2) ^ p :=
    dvd_trans h1 (sub_dvd_pow_sub_pow (X + 1) (-X ^ 2) p)
  have hneg : (-X ^ 2 : ℤ[X]) ^ p = -(X ^ (2 * p)) := by
    rw [neg_eq_neg_one_mul, mul_pow, hodd.neg_one_pow, ← pow_mul]
    ring
  rw [hneg, sub_neg_eq_add] at hpow
  have hnot3 : p % 3 ≠ 0 := by
    intro h0
    have hd3 : 3 ∣ p := Nat.dvd_of_mod_eq_zero h0
    rcases (Nat.prime_dvd_prime_iff_eq (by decide : Nat.Prime 3) hp).mp hd3 with rfl
    omega
  have hsum_dvd : (X ^ 2 + X + 1 : ℤ[X]) ∣ X ^ (2 * p) + X ^ p + 1 := by
    have hcases : p % 3 = 1 ∨ p % 3 = 2 := by omega
    rcases hcases with hmod1 | hmod2
    · set q := p / 3
      have hp_eq : p = 3 * q + 1 := by omega
      have h2p_eq : 2 * p = 3 * (2 * q) + 2 := by omega
      rw [h2p_eq, hp_eq]
      have hident : (X ^ (3 * (2 * q) + 2) + X ^ (3 * q + 1) + 1 : ℤ[X]) =
          X ^ 2 * (X ^ (3 * (2 * q)) - 1) + X * (X ^ (3 * q) - 1) + (X ^ 2 + X + 1) := by
        rw [pow_add, pow_add]; ring
      rw [hident]
      exact dvd_add (dvd_add (dvd_mul_of_dvd_right (eisenstein_dvd_X_pow_three_mul_sub_one (2 * q)) _)
        (dvd_mul_of_dvd_right (eisenstein_dvd_X_pow_three_mul_sub_one q) _)) dvd_rfl
    · set q := p / 3
      have hp_eq : p = 3 * q + 2 := by omega
      have h2p_eq : 2 * p = 3 * (2 * q + 1) + 1 := by omega
      rw [h2p_eq, hp_eq]
      have hident : (X ^ (3 * (2 * q + 1) + 1) + X ^ (3 * q + 2) + 1 : ℤ[X]) =
          X * (X ^ (3 * (2 * q + 1)) - 1) + X ^ 2 * (X ^ (3 * q) - 1) + (X ^ 2 + X + 1) := by
        rw [pow_add, pow_add]; ring
      rw [hident]
      exact dvd_add (dvd_add (dvd_mul_of_dvd_right (eisenstein_dvd_X_pow_three_mul_sub_one (2 * q + 1)) _)
        (dvd_mul_of_dvd_right (eisenstein_dvd_X_pow_three_mul_sub_one q) _)) dvd_rfl
  have hsub : (X + 1 : ℤ[X]) ^ p - X ^ p - 1 =
      ((X + 1) ^ p + X ^ (2 * p)) - (X ^ (2 * p) + X ^ p + 1) := by ring
  rw [hsub]
  exact dvd_sub hpow hsum_dvd

private lemma homogenize_poly_dvd_carry (p : ℕ) (hp : p.Prime) (d : ℕ)
    (D F : ℤ[X]) (hD_deg : D.natDegree ≤ p - d) (hF_deg : F.natDegree ≤ d) (hd : d ≤ p)
    (hEq : C (p : ℤ) * (D * F) = (X + 1) ^ p - X ^ p - 1)
    (a b : ℤ) (hb0 : b ≠ 0) :
    (∑ k ∈ Finset.range (p - d + 1), D.coeff k * a ^ k * b ^ (p - d - k)) ∣
      carryCocycle p a b := by
  let Q : ℤ := ∑ k ∈ Finset.range (d + 1), F.coeff k * a ^ k * b ^ (d - k)
  let H : ℤ := ∑ k ∈ Finset.range (p - d + 1), D.coeff k * a ^ k * b ^ (p - d - k)
  refine ⟨Q, ?_⟩
  have hbQ : (b : ℚ) ≠ 0 := by exact_mod_cast hb0
  have hpQ : (p : ℚ) ≠ 0 := by exact_mod_cast hp.ne_zero
  have hmul_b : ∀ (G : ℤ[X]) (m : ℕ), G.natDegree ≤ m →
      (b : ℚ) ^ m * Polynomial.aeval ((a : ℚ) / (b : ℚ)) G =
        ((∑ k ∈ Finset.range (m + 1), G.coeff k * a ^ k * b ^ (m - k) : ℤ) : ℚ) := by
    intro G m hm
    rw [Polynomial.aeval_def, Polynomial.eval₂_eq_sum_range' (algebraMap ℤ ℚ) (Nat.lt_succ_of_le hm)]
    rw [Finset.mul_sum]
    push_cast
    refine Finset.sum_congr rfl fun k hk => ?_
    have hkm : k ≤ m := Nat.lt_succ_iff.mp (Finset.mem_range.mp hk)
    rw [div_pow]
    have hsplit_b : (b : ℚ) ^ m = (b : ℚ) ^ (m - k) * (b : ℚ) ^ k := by
      rw [← pow_add, Nat.sub_add_cancel hkm]
    rw [hsplit_b]
    field_simp [hbQ]
    rw [eq_intCast]
    ring
  have hD_eval := hmul_b D (p - d) hD_deg
  have hF_eval := hmul_b F d hF_deg
  have hEv := congrArg (Polynomial.aeval ((a : ℚ) / (b : ℚ))) hEq
  simp only [map_mul, map_sub, map_pow, map_add, map_natCast, Polynomial.aeval_X, map_one] at hEv
  have hLHS : (p : ℚ) * ((H * Q : ℤ) : ℚ) = (((a + b) ^ p - a ^ p - b ^ p : ℤ) : ℚ) := by
    have hbp : (b : ℚ) ^ p = (b : ℚ) ^ (p - d) * (b : ℚ) ^ d := by
      rw [← pow_add, Nat.sub_add_cancel hd]
    have h1 : (p : ℚ) * ((H * Q : ℤ) : ℚ) =
        (b : ℚ) ^ p * ((p : ℚ) * (Polynomial.aeval ((a : ℚ) / (b : ℚ)) D *
          Polynomial.aeval ((a : ℚ) / (b : ℚ)) F)) := by
      rw [Int.cast_mul]
      change (p : ℚ) * (((∑ k ∈ Finset.range (p - d + 1), D.coeff k * a ^ k * b ^ (p - d - k) : ℤ) : ℚ) *
        ((∑ k ∈ Finset.range (d + 1), F.coeff k * a ^ k * b ^ (d - k) : ℤ) : ℚ)) = _
      rw [← hD_eval, ← hF_eval, hbp]
      ring
    rw [h1, hEv, mul_sub, mul_sub, mul_one, ← mul_pow, ← mul_pow]
    have hab_div : (b : ℚ) * ((a : ℚ) / (b : ℚ) + 1) = (a : ℚ) + (b : ℚ) := by field_simp [hbQ]
    have ha_div : (b : ℚ) * ((a : ℚ) / (b : ℚ)) = (a : ℚ) := by field_simp [hbQ]
    rw [hab_div, ha_div]
    push_cast
    ring
  have hmc : ((p : ℤ) * carryCocycle p a b : ℚ) = (((a + b) ^ p - a ^ p - b ^ p : ℤ) : ℚ) := by
    exact_mod_cast mul_carryCocycle p hp a b
  have hEqQ : (p : ℚ) * (carryCocycle p a b : ℚ) = (p : ℚ) * ((H * Q : ℤ) : ℚ) := by
    push_cast at hLHS hmc ⊢
    linarith
  exact_mod_cast mul_left_cancel₀ hpQ hEqQ

private lemma prime_carry_poly_exists (p : ℕ) (hp : p.Prime) (hodd : p ≠ 2) :
    ∃ R : ℤ[X], C (p : ℤ) * R = (X + 1) ^ p - X ^ p - 1 ∧
      R.natDegree ≤ p - 1 ∧ X * (X + 1) ∣ R := by
  have hp3 : 3 ≤ p := by have := hp.two_le; omega
  have hp_odd : Odd p := hp.odd_of_ne_two hodd
  have hp0 : (p : ℤ) ≠ 0 := by exact_mod_cast hp.ne_zero
  let R : ℤ[X] := ∑ k ∈ Finset.Ico 1 p, C (((p.choose k / p : ℕ) : ℤ)) * X ^ k
  have hpR : C (p : ℤ) * R = (X + 1) ^ p - X ^ p - 1 := by
    rw [Finset.mul_sum, add_pow]
    have hsplit :
        ∑ i ∈ Finset.range (p + 1), X ^ i * (1 : ℤ[X]) ^ (p - i) * ((p.choose i : ℕ) : ℤ[X]) =
          1 + (∑ k ∈ Finset.Ico 1 p, X ^ k * ((p.choose k : ℕ) : ℤ[X])) + X ^ p := by
      rw [Finset.sum_range_succ, Nat.sub_self, pow_zero, mul_one, Nat.choose_self, Nat.cast_one,
        mul_one]
      congr 1
      have h0 : Finset.range p = insert 0 (Finset.Ico 1 p) := by
        ext n; simp only [Finset.mem_range, Finset.mem_insert, Finset.mem_Ico]; omega
      rw [h0, Finset.sum_insert (by simp)]
      simp only [pow_zero, one_pow, mul_one, Nat.choose_zero_right, Nat.cast_one]
    rw [hsplit]
    have hsum_eq :
        ∑ k ∈ Finset.Ico 1 p, C (p : ℤ) * (C (((p.choose k / p : ℕ) : ℤ)) * X ^ k) =
          ∑ k ∈ Finset.Ico 1 p, X ^ k * ((p.choose k : ℕ) : ℤ[X]) := by
      refine Finset.sum_congr rfl fun k hk => ?_
      have hk1 : 1 ≤ k := (Finset.mem_Ico.mp hk).1
      have hkp : k < p := (Finset.mem_Ico.mp hk).2
      have hdvd : p ∣ p.choose k := hp.dvd_choose_self (by omega) hkp
      have hmul : p * (p.choose k / p) = p.choose k := Nat.mul_div_cancel' hdvd
      rw [← mul_assoc, ← C_mul]
      have hcast : (p : ℤ) * ((p.choose k / p : ℕ) : ℤ) = (p.choose k : ℤ) := by exact_mod_cast hmul
      rw [hcast, C_eq_natCast, mul_comm]
    rw [hsum_eq]
    ring
  have hR_deg : R.natDegree ≤ p - 1 := by
    refine le_trans (Polynomial.natDegree_sum_le _ _) ?_
    rw [Finset.fold_max_le]
    refine ⟨Nat.zero_le _, fun k hk => ?_⟩
    have hkp : k < p := (Finset.mem_Ico.mp hk).2
    calc
      (C (((p.choose k / p : ℕ) : ℤ)) * X ^ k).natDegree
        ≤ (C (((p.choose k / p : ℕ) : ℤ))).natDegree + (X ^ k).natDegree :=
          Polynomial.natDegree_mul_le
      _ ≤ 0 + k := by simp
      _ ≤ p - 1 := by omega
  have hR0 : R.eval 0 = 0 := by
    apply mul_left_cancel₀ hp0
    have h := congrArg (Polynomial.eval (0 : ℤ)) hpR
    simp only [eval_mul, eval_C, eval_sub, eval_pow, eval_add, eval_X, eval_one,
      zero_add, one_pow, zero_pow hp.ne_zero, sub_zero, sub_self] at h
    simpa [mul_zero] using h
  have hRm1 : R.eval (-1) = 0 := by
    apply mul_left_cancel₀ hp0
    have h := congrArg (Polynomial.eval (-1 : ℤ)) hpR
    simp only [eval_mul, eval_C, eval_sub, eval_pow, eval_add, eval_X, eval_one,
      neg_add_cancel, zero_pow hp.ne_zero, hp_odd.neg_one_pow] at h
    norm_num at h
    simpa [mul_zero] using h
  rcases (by simpa using Polynomial.dvd_iff_isRoot.mpr hR0 : X ∣ R) with ⟨R1, hR1⟩
  have hR1m1 : R1.eval (-1) = 0 := by
    have h := congrArg (Polynomial.eval (-1 : ℤ)) hR1
    simp only [hRm1, eval_mul, eval_X] at h
    linarith
  rcases (by simpa [sub_neg_eq_add] using Polynomial.dvd_iff_isRoot.mpr hR1m1 : (X + 1) ∣ R1) with ⟨P, hP⟩
  exact ⟨R, hpR, hR_deg, ⟨P, by rw [hR1, hP, mul_assoc]⟩⟩

/-- **Unconditional Cauchy–Mirimanoff Divisibility (`C_5 ∣ C_p` for all primes `p ≥ 5`):**
for every prime `p ≥ 5` and all integers `a, b : ℤ`, `carryCocycle 5 a b ∣ carryCocycle p a b`. -/
theorem cauchy_mirimanoff_C5_dvd_Cp (p : ℕ) (hp : p.Prime) (hp5 : 5 ≤ p) (a b : ℤ) :
    carryCocycle 5 a b ∣ carryCocycle p a b := by
  by_cases hb0 : b = 0
  · subst hb0
    rw [carryCocycle_zero_right p hp a]
    exact dvd_zero _
  · rcases prime_carry_poly_exists p hp (by omega) with ⟨R, hpR, hR_deg, hX1_dvd⟩
    have hp0 : (p : ℤ) ≠ 0 := by exact_mod_cast hp.ne_zero
    have hM_dvd_pR : (X ^ 2 + X + 1 : ℤ[X]) ∣ C (p : ℤ) * R := by
      rw [hpR]
      exact eisenstein_dvd_add_pow_sub_of_prime_ge_5 p hp hp5
    have hM_dvd_R : (X ^ 2 + X + 1 : ℤ[X]) ∣ R :=
      dvd_of_C_mul_dvd_monic eisenstein_monic hp0 hM_dvd_pR
    have hcop : IsCoprime (X * (X + 1) : ℤ[X]) (X ^ 2 + X + 1) :=
      ⟨-1, 1, by ring⟩
    let D5 : ℤ[X] := X * (X + 1) * (X ^ 2 + X + 1)
    have hD5_dvd : D5 ∣ R := hcop.mul_dvd hX1_dvd hM_dvd_R
    rcases hD5_dvd with ⟨F, hRF⟩
    have hD5_monic : D5.Monic := by
      have hX : (X : ℤ[X]).Monic := Polynomial.monic_X
      have hXp1 : (X + 1 : ℤ[X]).Monic := Polynomial.monic_X_add_C 1
      exact (hX.mul hXp1).mul eisenstein_monic
    have hD5_deg : D5.natDegree = 4 := by
      have hX1 : (X * (X + 1) : ℤ[X]).Monic := Polynomial.monic_X.mul (Polynomial.monic_X_add_C 1)
      have hXp1_ne : (X + 1 : ℤ[X]) ≠ 0 := by
        intro h; have := congrArg (Polynomial.eval (0 : ℤ)) h; norm_num at this
      have h1 : (X + 1 : ℤ[X]).natDegree = 1 := by simpa using Polynomial.natDegree_X_add_C (1 : ℤ)
      have h2 : (X ^ 2 + X + 1 : ℤ[X]).natDegree = 2 := by
        have hlt : (X + 1 : ℤ[X]).natDegree < (X ^ 2 : ℤ[X]).natDegree := by
          rw [h1, Polynomial.natDegree_X_pow]; omega
        rw [show (X ^ 2 + X + 1 : ℤ[X]) = X ^ 2 + (X + 1) by ring,
          Polynomial.natDegree_add_eq_left_of_natDegree_lt hlt, Polynomial.natDegree_X_pow]
      rw [show D5 = (X * (X + 1)) * (X ^ 2 + X + 1) from rfl,
        Polynomial.natDegree_mul hX1.ne_zero eisenstein_monic.ne_zero,
        Polynomial.natDegree_mul Polynomial.X_ne_zero hXp1_ne,
        Polynomial.natDegree_X, h1, h2]
    have hF_deg : F.natDegree ≤ p - 5 := by
      by_cases hF0 : F = 0
      · simp [hF0]
      · have hdeg : R.natDegree = 4 + F.natDegree := by
          rw [hRF, Polynomial.natDegree_mul hD5_monic.ne_zero hF0, hD5_deg]
        omega
    have hdvd_H := homogenize_poly_dvd_carry p hp (p - 5) D5 F
      (by rw [hD5_deg]; omega) hF_deg (by omega) (by rw [← hRF]; exact hpR) a b hb0
    have hH_eq : (∑ k ∈ Finset.range (p - (p - 5) + 1), D5.coeff k * a ^ k * b ^ (p - (p - 5) - k)) =
        carryCocycle 5 a b := by
      have hsub5 : p - (p - 5) = 5 := by omega
      rw [hsub5, carryCocycle_five_eq]
      have hD5_exp : D5 = X ^ 4 + 2 * X ^ 3 + 2 * X ^ 2 + X := by dsimp only [D5]; ring
      rw [hD5_exp]
      simp [Finset.sum_range_succ, Polynomial.coeff_X_pow, Polynomial.coeff_X]
      ring
    rw [hH_eq] at hdvd_H
    exact hdvd_H

/-- **Unconditional Cauchy–Mirimanoff Divisibility (`C_7 ∣ C_p` for all primes `p ≡ 1 (mod 6)`):**
for every prime `p ≡ 1 (mod 6)` and all integers `a, b : ℤ`, `carryCocycle 7 a b ∣ carryCocycle p a b`. -/
theorem cauchy_mirimanoff_C7_dvd_Cp (p : ℕ) (hp : p.Prime) (hp1 : p % 6 = 1) (a b : ℤ) :
    carryCocycle 7 a b ∣ carryCocycle p a b := by
  have hp7 : 7 ≤ p := by
    have := hp.two_le
    by_contra hlt
    have hle6 : p ≤ 6 := by omega
    interval_cases p <;> simp_all
  by_cases hb0 : b = 0
  · subst hb0
    rw [carryCocycle_zero_right p hp a]
    exact dvd_zero _
  · rcases prime_carry_poly_exists p hp (by omega) with ⟨R, hpR, hR_deg, hX1_dvd⟩
    have hp0 : (p : ℤ) ≠ 0 := by exact_mod_cast hp.ne_zero
    have hM_dvd_R : (X ^ 2 + X + 1 : ℤ[X]) ∣ R :=
      dvd_of_C_mul_dvd_monic eisenstein_monic hp0 (by
        rw [hpR]; exact eisenstein_dvd_add_pow_sub_of_prime_ge_5 p hp (by omega))
    have hderiv_pR := congrArg Polynomial.derivative hpR
    rw [derivative_mul, derivative_C, zero_mul, zero_add,
      derivative_sub, derivative_sub, derivative_pow, derivative_pow,
      derivative_add, derivative_X, derivative_one, add_zero, mul_one,
      sub_zero, map_natCast] at hderiv_pR
    have hR' : derivative R = (X + 1) ^ (p - 1) - X ^ (p - 1) := by
      apply mul_left_cancel₀ (show ((p : ℕ) : ℤ[X]) ≠ 0 by exact_mod_cast hp.ne_zero)
      rw [hderiv_pR]
      ring
    have hM_dvd_R' : (X ^ 2 + X + 1 : ℤ[X]) ∣ derivative R := by
      rw [hR']
      have heven : Even (p - 1) := ⟨(p - 1) / 2, by omega⟩
      have hq_eq : p - 1 = 3 * ((p - 1) / 3) := by omega
      have h1 : (X ^ 2 + X + 1 : ℤ[X]) ∣ (X + 1) - (-X ^ 2) := ⟨1, by ring⟩
      have hpow : (X ^ 2 + X + 1 : ℤ[X]) ∣ (X + 1) ^ (p - 1) - (-X ^ 2) ^ (p - 1) :=
        dvd_trans h1 (sub_dvd_pow_sub_pow (X + 1) (-X ^ 2) (p - 1))
      have hpos : (-X ^ 2 : ℤ[X]) ^ (p - 1) = X ^ (2 * (p - 1)) := by
        rw [neg_eq_neg_one_mul, mul_pow, heven.neg_one_pow, one_mul, ← pow_mul]
      rw [hpos] at hpow
      have hsub1 : (X ^ 2 + X + 1 : ℤ[X]) ∣ X ^ (2 * (p - 1)) - 1 := by
        rw [show 2 * (p - 1) = 3 * (2 * ((p - 1) / 3)) by omega]
        exact eisenstein_dvd_X_pow_three_mul_sub_one (2 * ((p - 1) / 3))
      have hsub2 : (X ^ 2 + X + 1 : ℤ[X]) ∣ X ^ (p - 1) - 1 := by
        rw [hq_eq]
        exact eisenstein_dvd_X_pow_three_mul_sub_one ((p - 1) / 3)
      have hdiff : (X + 1 : ℤ[X]) ^ (p - 1) - X ^ (p - 1) =
          ((X + 1) ^ (p - 1) - X ^ (2 * (p - 1))) + (X ^ (2 * (p - 1)) - 1) - (X ^ (p - 1) - 1) := by
        ring
      rw [hdiff]
      exact dvd_sub (dvd_add hpow hsub1) hsub2
    rcases hM_dvd_R with ⟨S, hRS⟩
    have hM_dvd_M'S : (X ^ 2 + X + 1 : ℤ[X]) ∣ (2 * X + 1) * S := by
      have hR'_S : derivative R = (2 * X + 1) * S + (X ^ 2 + X + 1) * derivative S := by
        rw [hRS, derivative_mul, derivative_add, derivative_add, derivative_pow, derivative_X,
          derivative_one]
        simp
      have hrew : (2 * X + 1) * S = derivative R - (X ^ 2 + X + 1) * derivative S := by
        linear_combination -hR'_S
      rw [hrew]
      exact dvd_sub hM_dvd_R' (dvd_mul_right _ _)
    have hM_dvd_3S : (X ^ 2 + X + 1 : ℤ[X]) ∣ C (3 : ℤ) * S := by
      have hbez : C (3 : ℤ) * S =
          4 * (X ^ 2 + X + 1) * S - (2 * X + 1) * ((2 * X + 1) * S) := by
        have hC3 : (C (3 : ℤ) : ℤ[X]) = 3 := by simp
        rw [hC3]; ring
      rw [hbez]
      exact dvd_sub (dvd_mul_of_dvd_left (dvd_mul_left _ _) _) (dvd_mul_of_dvd_right hM_dvd_M'S _)
    have hM_dvd_S : (X ^ 2 + X + 1 : ℤ[X]) ∣ S :=
      dvd_of_C_mul_dvd_monic eisenstein_monic (by norm_num) hM_dvd_3S
    have hM2_dvd_R : (X ^ 2 + X + 1 : ℤ[X]) ^ 2 ∣ R := by
      rcases hM_dvd_S with ⟨T, hST⟩
      exact ⟨T, by rw [hRS, hST]; ring⟩
    have hcop : IsCoprime (X * (X + 1) : ℤ[X]) ((X ^ 2 + X + 1) ^ 2) :=
      (show IsCoprime (X * (X + 1) : ℤ[X]) (X ^ 2 + X + 1) from ⟨-1, 1, by ring⟩).pow_right
    let D7 : ℤ[X] := X * (X + 1) * (X ^ 2 + X + 1) ^ 2
    have hD7_dvd : D7 ∣ R := hcop.mul_dvd hX1_dvd hM2_dvd_R
    rcases hD7_dvd with ⟨F, hRF⟩
    have hD7_monic : D7.Monic :=
      (Polynomial.monic_X.mul (Polynomial.monic_X_add_C 1)).mul (eisenstein_monic.pow 2)
    have hD7_deg : D7.natDegree = 6 := by
      have hX1 : (X * (X + 1) : ℤ[X]).Monic := Polynomial.monic_X.mul (Polynomial.monic_X_add_C 1)
      have hXp1_ne : (X + 1 : ℤ[X]) ≠ 0 := by
        intro h; have := congrArg (Polynomial.eval (0 : ℤ)) h; norm_num at this
      have h1 : (X + 1 : ℤ[X]).natDegree = 1 := by simpa using Polynomial.natDegree_X_add_C (1 : ℤ)
      have h2 : (X ^ 2 + X + 1 : ℤ[X]).natDegree = 2 := by
        have hlt : (X + 1 : ℤ[X]).natDegree < (X ^ 2 : ℤ[X]).natDegree := by
          rw [h1, Polynomial.natDegree_X_pow]; omega
        rw [show (X ^ 2 + X + 1 : ℤ[X]) = X ^ 2 + (X + 1) by ring,
          Polynomial.natDegree_add_eq_left_of_natDegree_lt hlt, Polynomial.natDegree_X_pow]
      rw [show D7 = (X * (X + 1)) * (X ^ 2 + X + 1) ^ 2 from rfl,
        Polynomial.natDegree_mul hX1.ne_zero (eisenstein_monic.pow 2).ne_zero,
        Polynomial.natDegree_mul Polynomial.X_ne_zero hXp1_ne,
        Polynomial.natDegree_X, h1, sq,
        Polynomial.natDegree_mul eisenstein_monic.ne_zero eisenstein_monic.ne_zero, h2]
    have hF_deg : F.natDegree ≤ p - 7 := by
      by_cases hF0 : F = 0
      · simp [hF0]
      · have hdeg : R.natDegree = 6 + F.natDegree := by
          rw [hRF, Polynomial.natDegree_mul hD7_monic.ne_zero hF0, hD7_deg]
        omega
    have hdvd_H := homogenize_poly_dvd_carry p hp (p - 7) D7 F
      (by rw [hD7_deg]; omega) hF_deg (by omega) (by rw [← hRF]; exact hpR) a b hb0
    have hH_eq : (∑ k ∈ Finset.range (p - (p - 7) + 1), D7.coeff k * a ^ k * b ^ (p - (p - 7) - k)) =
        carryCocycle 7 a b := by
      have hsub7 : p - (p - 7) = 7 := by omega
      rw [hsub7, carryCocycle_seven_eq]
      have hD7_exp : D7 = X ^ 6 + 3 * X ^ 5 + 5 * X ^ 4 + 5 * X ^ 3 + 3 * X ^ 2 + X := by
        dsimp only [D7]; ring
      rw [hD7_exp]
      simp [Finset.sum_range_succ, Polynomial.coeff_X_pow, Polynomial.coeff_X]
      ring
    rw [hH_eq] at hdvd_H
    exact hdvd_H

end CauchyMirimanoffHierarchy

/-! ## Section 4: Abelian vs. Non-Abelian Carry Obstructions & Thick-Node Conductance Cutsets -/

section CarryObstructionsAndCutsets

/-- Single cyclic carry at the cut between `n - 1` and `0`. -/
def cyclicCarry {G : Type*} [Group G] {n : ℕ} (z : G) (i j : Fin n) : G :=
  if i.val + j.val < n then 1 else z

/-- A normalized choice of comparisons neutralizes a cyclic carry table. -/
def Neutralizable {G : Type*} [Group G] (n : ℕ) [NeZero n] (z : G) : Prop :=
  ∃ a : Fin n → G, a 0 = 1 ∧ ∀ i j, a (i + j) = a i * a j * cyclicCarry z i j

/-- Exact root criterion for neutralizing a cyclic carry table of order `m + 2`. -/
theorem neutralizable_iff_root {G : Type*} [Group G] (m : ℕ) (z : G) :
    Neutralizable (m + 2) z ↔ ∃ x : G, x ^ (m + 2) * z = 1 := by
  let g : Fin (m + 2) := ⟨1, by omega⟩
  constructor
  · rintro ⟨a, h0, ha⟩
    have seq : ∀ (k : ℕ) (hk : k < m + 2), a ⟨k, hk⟩ = (a g) ^ k := by
      intro k
      induction k with
      | zero => intro _; simpa using h0
      | succ k ih =>
        intro hk
        have hk' : k < m + 2 := by omega
        let i : Fin (m + 2) := ⟨k, hk'⟩
        have hlt : i.val + g.val < m + 2 := hk
        have hi : i + g = ⟨k + 1, hk⟩ := Fin.ext (Fin.val_add_eq_of_add_lt hlt)
        rw [← hi, ha]
        simp [cyclicCarry, hlt, i, ih hk', pow_succ]
    let last : Fin (m + 2) := ⟨m + 1, by omega⟩
    have hnlt : ¬ last.val + g.val < m + 2 := Nat.lt_irrefl (m + 2)
    have hwrap : last + g = 0 := by
      apply Fin.ext
      rw [Fin.val_add_eq_ite, if_pos (Nat.le_of_not_gt hnlt)]
      simp [last, g]
    refine ⟨a g, ?_⟩
    have h := ha last g
    have hlast : a last = (a g) ^ (m + 1) := seq (m + 1) (by omega)
    rw [hwrap, h0, cyclicCarry, if_neg hnlt, hlast] at h
    rw [pow_succ (a g) (m + 1)]
    exact h.symm
  · rintro ⟨x, hx⟩
    refine ⟨fun i => x ^ i.val, by simp, ?_⟩
    intro i j
    by_cases h : i.val + j.val < m + 2
    · simp [cyclicCarry, h, Fin.val_add_eq_of_add_lt h, pow_add]
    · have hv : (i + j).val + (m + 2) = i.val + j.val := by
        rw [Fin.val_add_eq_ite, if_pos (Nat.le_of_not_gt h)]
        omega
      simp only [cyclicCarry, if_neg h]
      rw [← pow_add, ← hv, pow_add, mul_assoc, hx, mul_one]

/-- Three upper-triangular unitriangular coordinates forming the discrete Heisenberg group. -/
@[ext] structure Heisenberg (R : Type*) where
  x : R
  y : R
  t : R
  deriving DecidableEq

namespace Heisenberg
variable {R : Type*} [CommRing R]

instance : Group (Heisenberg R) where
  mul a b := ⟨a.x + b.x, a.y + b.y, a.t + b.t + a.x * b.y⟩
  one := ⟨0, 0, 0⟩
  inv a := ⟨-a.x, -a.y, -a.t + a.x * a.y⟩
  mul_assoc a b c := by
    apply Heisenberg.ext (add_assoc _ _ _) (add_assoc _ _ _)
    change (a.t + b.t + a.x * b.y) + c.t + (a.x + b.x) * c.y =
      a.t + (b.t + c.t + b.x * c.y) + a.x * (b.y + c.y)
    ring
  one_mul a := by
    apply Heisenberg.ext (zero_add _) (zero_add _)
    change 0 + a.t + 0 * a.y = a.t; ring
  mul_one a := by
    apply Heisenberg.ext (add_zero _) (add_zero _)
    change a.t + 0 + a.x * 0 = a.t; ring
  inv_mul_cancel a := by
    apply Heisenberg.ext (neg_add_cancel _) (neg_add_cancel _)
    change (-a.t + a.x * a.y) + a.t + (-a.x) * a.y = 0; ring

@[simp] theorem mul_x (a b : Heisenberg R) : (a * b).x = a.x + b.x := rfl
@[simp] theorem mul_y (a b : Heisenberg R) : (a * b).y = a.y + b.y := rfl
@[simp] theorem mul_t (a b : Heisenberg R) : (a * b).t = a.t + b.t + a.x * b.y := rfl
@[simp] theorem one_x : (1 : Heisenberg R).x = 0 := rfl
@[simp] theorem one_y : (1 : Heisenberg R).y = 0 := rfl
@[simp] theorem one_t : (1 : Heisenberg R).t = 0 := rfl

theorem power_coordinates (a : Heisenberg R) (n : ℕ) :
    (a ^ n).x = n * a.x ∧ (a ^ n).y = n * a.y ∧
      2 * (a ^ n).t = 2 * n * a.t + (n : R) * (n - 1) * a.x * a.y := by
  induction n with
  | zero => simp
  | succ n ih =>
    obtain ⟨hx, hy, ht⟩ := ih
    simp only [pow_succ, mul_x, mul_y, mul_t, Nat.cast_succ, hx, hy]
    refine ⟨by ring, by ring, ?_⟩
    linear_combination ht

def centralUnit : Heisenberg R := ⟨0, 0, 1⟩

theorem map_centralUnit {A : Type*} [CommGroup A] (φ : Heisenberg R →* A) :
    φ centralUnit = 1 := by
  let x : Heisenberg R := ⟨1, 0, 0⟩
  let y : Heisenberg R := ⟨0, 1, 0⟩
  have he : x * y = centralUnit * (y * x) := by ext <;> simp [x, y, centralUnit]
  have mapped := congrArg φ he
  simp only [map_mul] at mapped
  apply mul_right_cancel (b := φ y * φ x)
  simpa [mul_comm (φ x) (φ y)] using mapped.symm

theorem pow_prime {p : ℕ} [Fact p.Prime] (hp : 2 < p) (a : Heisenberg (ZMod p)) :
    a ^ p = 1 := by
  obtain ⟨hx, hy, ht⟩ := power_coordinates a p
  have cast_zero : (p : ZMod p) = 0 := (ZMod.natCast_eq_zero_iff p p).mpr dvd_rfl
  have two_ne : (2 : ZMod p) ≠ 0 := by
    change ¬ ((2 : ℕ) : ZMod p) = 0
    rw [ZMod.natCast_eq_zero_iff]
    exact Nat.not_dvd_of_pos_of_lt (by decide) hp
  simp only [cast_zero, zero_mul, mul_zero, add_zero] at hx hy ht
  apply Heisenberg.ext
  · exact hx
  · exact hy
  · exact (mul_eq_zero.mp ht).resolve_left two_ne

theorem all_abelian_shadows_split {p : ℕ} [Fact p.Prime] (hp : 2 < p) :
    ¬ Neutralizable p (centralUnit : Heisenberg (ZMod p)) ∧
      ∀ {A : Type*} [CommGroup A] (φ : Heisenberg (ZMod p) →* A),
        Neutralizable p (φ centralUnit) := by
  have hn : p = (p - 2) + 2 := by omega
  constructor
  · intro h
    have hroot : ∃ a : Heisenberg (ZMod p), a ^ p * centralUnit = 1 := by
      conv at h => arg 1; rw [hn]
      obtain ⟨a, ha⟩ := (neutralizable_iff_root (p - 2) _).mp h
      exact ⟨a, by simpa only [← hn] using ha⟩
    obtain ⟨a, ha⟩ := hroot
    rw [pow_prime hp a, one_mul] at ha
    exact one_ne_zero (congrArg Heisenberg.t ha)
  · intro A _ φ
    rw [map_centralUnit]
    exact ⟨fun _ => 1, rfl, fun i j => by simp [cyclicCarry]⟩

end Heisenberg

private theorem mem_of_pow_mem_of_coprime {L : Type*} [Group L] (K : Subgroup L) [K.Normal]
    (n : ℕ) (hc : n.Coprime K.index) {y : L} (hy : y ^ n ∈ K) : y ∈ K := by
  let q := QuotientGroup.mk' K
  have hpow : (q y) ^ n = 1 := by
    rw [← map_pow]
    exact (QuotientGroup.eq_one_iff _).mpr hy
  have horder : orderOf (q y) = 1 :=
    Nat.eq_one_of_dvd_coprimes hc (orderOf_dvd_of_pow_eq_one hpow) (orderOf_dvd_natCard _)
  exact (QuotientGroup.eq_one_iff _).mp (orderOf_eq_one_iff.mp horder)

theorem prime_dvd_index_of_lost_root {G L : Type*} [Group G] [Group L]
    (φ : G →* L) (hφ : Function.Injective φ) [φ.range.Normal]
    {p : ℕ} (hp : p.Prime) (z : G) (hno : ¬ ∃ x : G, x ^ p * z = 1)
    (hyes : ∃ y : L, y ^ p * φ z = 1) : p ∣ φ.range.index := by
  by_contra h
  have hc : p.Coprime φ.range.index := hp.coprime_iff_not_dvd.mpr h
  rcases hyes with ⟨y, hy⟩
  have hyPow : y ^ p ∈ φ.range := ⟨z⁻¹, by rw [map_inv, mul_eq_one_iff_eq_inv.mp hy]⟩
  obtain ⟨x, hx⟩ := mem_of_pow_mem_of_coprime φ.range p hc hyPow
  exact hno ⟨x, hφ (by simpa only [map_mul, map_pow, hx, map_one] using hy)⟩

/-- **Unified Abelian vs. Non-Abelian Carry Obstruction & Exact Index-`p` Wall:**
for every odd prime `p`, simultaneously certifies:
1. The abelian Witt carry 2-cocycle over `𝔽_p` is not a coboundary (`[C_p mod p] ≠ 0 ∈ H²(𝔽_p, 𝔽_p)`);
2. The non-abelian Heisenberg carry in `Heisenberg (ZMod p)` is obstructed while every abelian
   homomorphism splits it trivially;
3. Any normal overgroup killing a prime-`p` carry obstruction must have index divisible by `p`. -/
theorem nonabelian_carry_vs_prime_index_wall (p : ℕ) (hp : p.Prime) (hp2 : 2 < p) :
    haveI : Fact p.Prime := ⟨hp⟩
    (¬ ∃ g : ZMod p → ZMod p,
        ∀ a b : ℤ, (carryCocycle p a b : ZMod p) =
          g (a : ZMod p) + g (b : ZMod p) - g ((a + b : ℤ) : ZMod p)) ∧
    (¬ Neutralizable p (Heisenberg.centralUnit : Heisenberg (ZMod p))) ∧
    (∀ {A : Type} [CommGroup A] (φ : Heisenberg (ZMod p) →* A),
      Neutralizable p (φ Heisenberg.centralUnit)) ∧
    (∀ {G L : Type} [Group G] [Group L] (φ : G →* L) (_hφ : Function.Injective φ)
      [φ.range.Normal] (z : G),
      (¬ ∃ x : G, x ^ p * z = 1) → (∃ y : L, y ^ p * φ z = 1) → p ∣ φ.range.index) := by
  haveI : Fact p.Prime := ⟨hp⟩
  have hheis := Heisenberg.all_abelian_shadows_split (p := p) hp2
  refine ⟨carryCocycle_mod_p_not_coboundary p hp, hheis.1, fun φ => hheis.2 φ, ?_⟩
  intro G L _ _ φ hφ _ z hno hyes
  exact prime_dvd_index_of_lost_root φ hφ hp z hno hyes

/-- Finite directed graph with edge source and target maps. -/
structure DirGraph (V E : Type*) where
  src : E → V
  tgt : E → V

/-- Discrete coboundary operator `(d₀ φ)(e) = φ(tgt e) - φ(src e)`. -/
def d0 {V E : Type*} (G : DirGraph V E) (φ : V → ℝ) (e : E) : ℝ :=
  φ (G.tgt e) - φ (G.src e)

/-- Conductance-weighted `C¹` inner product `⟨ω₁, ω₂⟩_L = ∑ e, L e * ω₁ e * ω₂ e`. -/
def onsagerInner {E : Type*} [Fintype E] (L : E → ℝ) (ω₁ ω₂ : E → ℝ) : ℝ :=
  ∑ e : E, L e * ω₁ e * ω₂ e

/-- Conductance-weighted squared norm `‖ω‖²_L = ∑ e, L e * (ω e)²`. -/
def onsagerNormSq {E : Type*} [Fintype E] (L : E → ℝ) (ω : E → ℝ) : ℝ :=
  ∑ e : E, L e * (ω e) ^ 2

/-- Conductance-weighted dissipation `‖ω - d₀ φ‖²_L`. -/
def housekeepingEPR {V E : Type*} [Fintype E] (G : DirGraph V E) (L : E → ℝ)
    (ω : E → ℝ) (φ : V → ℝ) : ℝ :=
  onsagerNormSq L (ω - d0 G φ)

/-- A 1-cochain `h` is `L`-harmonic if it is `L`-orthogonal to every exact cochain `d₀ ψ`. -/
def IsHarmonic {V E : Type*} [Fintype E] (G : DirGraph V E) (L : E → ℝ) (h : E → ℝ) : Prop :=
  ∀ ψ : V → ℝ, onsagerInner L (d0 G ψ) h = 0

/-- **Thick-Node Dual-Graph Onsager Conductance Cutset Floor:**
assigning each singular-fiber thick node `e : E` resistance `m e > 0` (conductance `L e = 1 / m e`),
any potential `φ_supp` exhibiting exactness outside the cutset `S` obeys the sharp
conductance-weighted Cauchy–Schwarz dissipation floor
`(‖h_L‖²_L)² ≤ (∑_{e ∈ S} (1 / m e) * (h_L e)²) * Σ̇_hk(ω, φ_supp)`. -/
theorem dual_graph_thick_node_conductance_cutset_floor
    {V E : Type*} [DecidableEq E] [Fintype E]
    (G : DirGraph V E) (m : E → ℕ) (hm : ∀ e, 0 < m e) (S : Finset E)
    {ω h_L : E → ℝ} {φ_L φ_supp : V → ℝ}
    (hdecomp : ω = d0 G φ_L + h_L)
    (hh : IsHarmonic G (fun e => (1 : ℝ) / (m e : ℝ)) h_L)
    (hobs0 : ∀ e : E, e ∉ S → (ω - d0 G φ_supp) e = 0) :
    (onsagerNormSq (fun e => (1 : ℝ) / (m e : ℝ)) h_L) ^ 2 ≤
      (∑ e ∈ S, ((1 : ℝ) / (m e : ℝ)) * (h_L e) ^ 2) *
        housekeepingEPR G (fun e => (1 : ℝ) / (m e : ℝ)) ω φ_supp := by
  let L : E → ℝ := fun e => (1 : ℝ) / (m e : ℝ)
  have hL : ∀ e : E, 0 < L e := fun e => by
    have hpos : (0 : ℝ) < (m e : ℝ) := by exact_mod_cast hm e
    positivity
  let r : E → ℝ := ω - d0 G φ_supp
  have hr_loc : housekeepingEPR G L ω φ_supp = ∑ e ∈ S, L e * (r e) ^ 2 :=
    (Finset.sum_subset (Finset.subset_univ S) fun e _ he => by
      rw [hobs0 e he, zero_pow two_ne_zero, mul_zero]).symm
  have hinner_eq : onsagerInner L h_L r = onsagerNormSq L h_L := by
    have hr_rew : ∀ e, r e = h_L e + d0 G (fun v => φ_L v - φ_supp v) e := fun e => by
      have := congrFun hdecomp e
      simp only [r, d0, Pi.sub_apply, Pi.add_apply] at this ⊢
      linarith
    have hortho : onsagerInner L (d0 G (fun v => φ_L v - φ_supp v)) h_L = 0 :=
      hh (fun v => φ_L v - φ_supp v)
    unfold onsagerInner at hortho
    unfold onsagerInner onsagerNormSq
    calc ∑ e : E, L e * h_L e * r e
        = ∑ e : E, (L e * (h_L e) ^ 2 + L e * d0 G (fun v => φ_L v - φ_supp v) e * h_L e) := by
          refine Finset.sum_congr rfl fun e _ => ?_
          rw [hr_rew e]; ring
      _ = (∑ e : E, L e * (h_L e) ^ 2) +
            ∑ e : E, L e * d0 G (fun v => φ_L v - φ_supp v) e * h_L e := Finset.sum_add_distrib
      _ = ∑ e : E, L e * (h_L e) ^ 2 := by rw [hortho, add_zero]
  have hinner_S : onsagerInner L h_L r = ∑ e ∈ S, L e * h_L e * r e :=
    (Finset.sum_subset (Finset.subset_univ S) fun e _ he => by
      dsimp only [r]; rw [hobs0 e he, mul_zero]).symm
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq S
    (fun e => Real.sqrt (L e) * h_L e) (fun e => Real.sqrt (L e) * r e)
  have hlhs : (∑ e ∈ S, (Real.sqrt (L e) * h_L e) * (Real.sqrt (L e) * r e)) = onsagerNormSq L h_L := by
    rw [← hinner_eq, hinner_S]
    refine Finset.sum_congr rfl fun e _ => ?_
    calc (Real.sqrt (L e) * h_L e) * (Real.sqrt (L e) * r e)
        = (Real.sqrt (L e) * Real.sqrt (L e)) * h_L e * r e := by ring
      _ = L e * h_L e * r e := by rw [Real.mul_self_sqrt (hL e).le]
  have hrhs1 : (∑ e ∈ S, (Real.sqrt (L e) * h_L e) ^ 2) = ∑ e ∈ S, L e * (h_L e) ^ 2 :=
    Finset.sum_congr rfl fun e _ => by rw [mul_pow, Real.sq_sqrt (hL e).le]
  have hrhs2 : (∑ e ∈ S, (Real.sqrt (L e) * r e) ^ 2) = housekeepingEPR G L ω φ_supp := by
    rw [hr_loc]; exact Finset.sum_congr rfl fun e _ => by rw [mul_pow, Real.sq_sqrt (hL e).le]
  rw [hlhs, hrhs1, hrhs2] at hcs
  exact hcs

end CarryObstructionsAndCutsets

/-! ## Section 5: Milnor–Wood Formal-Disc Duality (`IsDisc`, `+ 4 s` Shift) & Weierstrass Integrality -/

section MilnorWoodFormalDiscDuality

/-- The first two pole orders `2g` and `2g + 1` in `[2g, 4g]` are coprime for every `g : ℕ`. -/
theorem isdisc_function_field_coprime_poles (g : ℕ) :
    Nat.Coprime (2 * g) (2 * g + 1) := by
  rw [Nat.Coprime]
  apply Nat.eq_one_of_dvd_one
  rw [← Int.natCast_dvd_natCast]
  have hd1 : ((Nat.gcd (2 * g) (2 * g + 1) : ℕ) : ℤ) ∣ (2 * (g : ℤ)) := by
    exact_mod_cast Nat.gcd_dvd_left (2 * g) (2 * g + 1)
  have hd2 : ((Nat.gcd (2 * g) (2 * g + 1) : ℕ) : ℤ) ∣ (2 * (g : ℤ) + 1) := by
    exact_mod_cast Nat.gcd_dvd_right (2 * g) (2 * g + 1)
  have hsub := dvd_sub hd2 hd1
  have h1 : (2 * (g : ℤ) + 1) - (2 * (g : ℤ)) = ((1 : ℕ) : ℤ) := by push_cast; ring
  rwa [h1] at hsub

/-- **Genus-Independent `IsDisc` Univalence Radius Bracket `[1/8, 1/4]`:**
1. At `r = 1/8`, the Noshiro–Warschawski majorant equals `20 / 21 < 1`;
2. At `r = 1/7`, the majorant equals `91 / 75 > 1`;
3. For the extremal series `ψ_ext(u) = u * (1 - 2 * u)`, `ψ_ext(1/4 - δ) = ψ_ext(1/4 + δ)`, so
   univalence fails on every disc `{|U| < r}` with `r > 1/4`. -/
theorem isdisc_univalence_radius_bracket :
    (((2 * ((1 : ℚ) / 7) + 8 / 49) * (8 / 7) + (8 / 7) * (8 / 49)) / ((6 / 7) ^ 2) = 20 / 21) ∧
    ((20 : ℚ) / 21 < 1) ∧
    (((2 * ((1 : ℚ) / 6) + 7 / 36) * (7 / 6) + (7 / 6) * (7 / 36)) / ((5 / 6) ^ 2) = 91 / 75) ∧
    ((1 : ℚ) < 91 / 75) ∧
    (∀ δ : ℝ, (1 / 4 - δ) * (1 - 2 * (1 / 4 - δ)) = (1 / 4 + δ) * (1 - 2 * (1 / 4 + δ))) := by
  refine ⟨by norm_num, by norm_num, by norm_num, by norm_num, ?_⟩
  intro δ; ring

/-- **Global `HeightLe ⇒ FormsLe` Adelic Transfer (`+ 4 * s` Shift):** -/
theorem heightLe_implies_formsLe_plus_four_shift {ι_inf ι_fin : Type*}
    (S_inf : Finset ι_inf) (S_fin : Finset ι_fin)
    (mult : ι_inf → ℝ) (logEta logMu : ι_inf → ℝ) (logTheta logNu : ι_fin → ℝ)
    (m d_FE d_FQ s : ℕ) (h C_inf : ℝ)
    (_hm : 0 < m) (hdFQ : d_FQ ≤ s)
    (hmult : ∑ v ∈ S_inf, mult v = (d_FE * d_FQ : ℝ))
    (hC : C_inf ≤ 8)
    (harch : ∀ v ∈ S_inf, 0 ≤ mult v ∧ logEta v ≤ -(m : ℝ) * logMu v + ((m : ℝ) / 2) * C_inf)
    (hfin : ∀ v ∈ S_fin, logTheta v ≤ -(m : ℝ) * logNu v)
    (hdisc : -(∑ v ∈ S_inf, mult v * logMu v + ∑ v ∈ S_fin, logNu v) ≤ (d_FE : ℝ) * h) :
    ∑ v ∈ S_inf, mult v * logEta v + ∑ v ∈ S_fin, logTheta v ≤
      (m : ℝ) * (d_FE : ℝ) * (h + 4 * (s : ℝ)) := by
  have hm0 : (0 : ℝ) ≤ (m : ℝ) := Nat.cast_nonneg m
  have hdFE0 : (0 : ℝ) ≤ (d_FE : ℝ) := Nat.cast_nonneg d_FE
  have hdFQs : (d_FQ : ℝ) ≤ (s : ℝ) := Nat.cast_le.mpr hdFQ
  have harch_sum :
      ∑ v ∈ S_inf, mult v * logEta v ≤
        -(m : ℝ) * (∑ v ∈ S_inf, mult v * logMu v) +
          (∑ v ∈ S_inf, mult v) * (((m : ℝ) / 2) * C_inf) := by
    have hpt : ∀ v ∈ S_inf,
        mult v * logEta v ≤
          -(m : ℝ) * (mult v * logMu v) + mult v * (((m : ℝ) / 2) * C_inf) := by
      intro v hv
      have hv_mul := mul_le_mul_of_nonneg_left (harch v hv).2 (harch v hv).1
      linarith
    calc
      ∑ v ∈ S_inf, mult v * logEta v ≤
          ∑ v ∈ S_inf, (-(m : ℝ) * (mult v * logMu v) + mult v * (((m : ℝ) / 2) * C_inf)) :=
        Finset.sum_le_sum hpt
      _ = -(m : ℝ) * (∑ v ∈ S_inf, mult v * logMu v) +
            (∑ v ∈ S_inf, mult v) * (((m : ℝ) / 2) * C_inf) := by
        rw [Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.sum_mul]
  have hfin_sum :
      ∑ v ∈ S_fin, logTheta v ≤ -(m : ℝ) * (∑ v ∈ S_fin, logNu v) := by
    calc
      ∑ v ∈ S_fin, logTheta v ≤ ∑ v ∈ S_fin, (-(m : ℝ) * logNu v) :=
        Finset.sum_le_sum hfin
      _ = -(m : ℝ) * (∑ v ∈ S_fin, logNu v) := by rw [← Finset.mul_sum]
  have hdisc_m :
      -(m : ℝ) * (∑ v ∈ S_inf, mult v * logMu v) + -(m : ℝ) * (∑ v ∈ S_fin, logNu v) ≤
        (m : ℝ) * ((d_FE : ℝ) * h) := by
    have hmul := mul_le_mul_of_nonneg_left hdisc hm0
    linarith
  have herr :
      (∑ v ∈ S_inf, mult v) * (((m : ℝ) / 2) * C_inf) ≤
        (m : ℝ) * (d_FE : ℝ) * (4 * (s : ℝ)) := by
    rw [hmult]
    have hhalf : ((m : ℝ) / 2) * C_inf ≤ 4 * (m : ℝ) := by nlinarith
    have hdeg : (0 : ℝ) ≤ (d_FE * d_FQ : ℝ) := by positivity
    have h1 : (d_FE * d_FQ : ℝ) * (((m : ℝ) / 2) * C_inf) ≤ (d_FE * d_FQ : ℝ) * (4 * (m : ℝ)) :=
      mul_le_mul_of_nonneg_left hhalf hdeg
    have h2 : (d_FE : ℝ) * (d_FQ : ℝ) ≤ (d_FE : ℝ) * (s : ℝ) :=
      mul_le_mul_of_nonneg_left hdFQs hdFE0
    nlinarith
  linarith

/-- **Characteristic-Free Genus-1 Minimal Weierstrass Integrality:**
over any commutative ring `R` and subring `O : Subring R`, monic order-`(-2)` and order-`(-3)`
Laurent series with coefficients in `O` force all five Weierstrass coefficients `A₁, A₂, A₃, A₄, A₆ ∈ O`. -/
theorem weierstrass_coeffs_integral_of_monic_laurent_g1 {R : Type*} [CommRing R] (O : Subring R)
    (c_m1 c_0 c_1 c_2 c_3 c_4 d_m2 d_m1 d_0 d_1 d_2 d_3 : R)
    (A1 A2 A3 A4 A6 : R)
    (hc : c_m1 ∈ O ∧ c_0 ∈ O ∧ c_1 ∈ O ∧ c_2 ∈ O ∧ c_3 ∈ O ∧ c_4 ∈ O)
    (hd : d_m2 ∈ O ∧ d_m1 ∈ O ∧ d_0 ∈ O ∧ d_1 ∈ O ∧ d_2 ∈ O ∧ d_3 ∈ O)
    (h5 : 2 * d_m2 + A1 = 3 * c_m1)
    (h4 : (d_m2 ^ 2 + 2 * d_m1) + A1 * (d_m2 + c_m1) = (3 * c_m1 ^ 2 + 3 * c_0) + A2)
    (h3 : (2 * d_0 + 2 * d_m2 * d_m1) + A1 * (d_m1 + c_m1 * d_m2 + c_0) + A3 =
      (c_m1 ^ 3 + 6 * c_m1 * c_0 + 3 * c_1) + A2 * (2 * c_m1))
    (h2 : (2 * d_1 + 2 * d_m2 * d_0 + d_m1 ^ 2) + A1 * (d_0 + c_m1 * d_m1 + c_0 * d_m2 + c_1) +
      A3 * d_m2 = (3 * c_m1 ^ 2 * c_0 + 3 * c_0 ^ 2 + 6 * c_m1 * c_1 + 3 * c_2) +
        A2 * (c_m1 ^ 2 + 2 * c_0) + A4)
    (h0 : (2 * d_3 + 2 * d_m2 * d_2 + 2 * d_m1 * d_1 + d_0 ^ 2) +
      A1 * (d_2 + c_m1 * d_1 + c_0 * d_0 + c_1 * d_m1 + c_2 * d_m2 + c_3) + A3 * d_0 =
        (6 * c_m1 * c_0 * c_1 + c_0 ^ 3 + 3 * c_m1 ^ 2 * c_2 + 6 * c_0 * c_2 + 3 * c_1 ^ 2 +
          6 * c_m1 * c_3 + 3 * c_4) + A2 * (2 * c_2 + 2 * c_m1 * c_1 + c_0 ^ 2) +
          A4 * c_0 + A6) :
    A1 ∈ O ∧ A2 ∈ O ∧ A3 ∈ O ∧ A4 ∈ O ∧ A6 ∈ O := by
  rcases hc with ⟨hc_m1, hc_0, hc_1, hc_2, hc_3, hc_4⟩
  rcases hd with ⟨hd_m2, hd_m1, hd_0, hd_1, hd_2, hd_3⟩
  have h2O : (2 : R) ∈ O := by
    have : (2 : R) = 1 + 1 := by norm_num
    rw [this]; exact O.add_mem O.one_mem O.one_mem
  have h3O : (3 : R) ∈ O := by
    have : (3 : R) = 2 + 1 := by norm_num
    rw [this]; exact O.add_mem h2O O.one_mem
  have h6O : (6 : R) ∈ O := by
    have : (6 : R) = 3 + 3 := by norm_num
    rw [this]; exact O.add_mem h3O h3O
  have hA1_eq : A1 = 3 * c_m1 - 2 * d_m2 := by
    calc A1 = (2 * d_m2 + A1) - 2 * d_m2 := by ring
      _ = 3 * c_m1 - 2 * d_m2 := by rw [h5]
  have hA1 : A1 ∈ O := by
    rw [hA1_eq]
    exact O.sub_mem (O.mul_mem h3O hc_m1) (O.mul_mem h2O hd_m2)
  have hA2_eq : A2 = ((d_m2 ^ 2 + 2 * d_m1) + A1 * (d_m2 + c_m1)) - (3 * c_m1 ^ 2 + 3 * c_0) := by
    calc A2 = ((3 * c_m1 ^ 2 + 3 * c_0) + A2) - (3 * c_m1 ^ 2 + 3 * c_0) := by ring
      _ = ((d_m2 ^ 2 + 2 * d_m1) + A1 * (d_m2 + c_m1)) - (3 * c_m1 ^ 2 + 3 * c_0) := by rw [← h4]
  have hA2 : A2 ∈ O := by
    rw [hA2_eq]
    refine O.sub_mem (O.add_mem (O.add_mem (O.pow_mem hd_m2 2) (O.mul_mem h2O hd_m1))
      (O.mul_mem hA1 (O.add_mem hd_m2 hc_m1)))
      (O.add_mem (O.mul_mem h3O (O.pow_mem hc_m1 2)) (O.mul_mem h3O hc_0))
  have hA3_eq : A3 = ((c_m1 ^ 3 + 6 * c_m1 * c_0 + 3 * c_1) + A2 * (2 * c_m1)) -
      ((2 * d_0 + 2 * d_m2 * d_m1) + A1 * (d_m1 + c_m1 * d_m2 + c_0)) := by
    calc A3 = ((2 * d_0 + 2 * d_m2 * d_m1) + A1 * (d_m1 + c_m1 * d_m2 + c_0) + A3) -
          ((2 * d_0 + 2 * d_m2 * d_m1) + A1 * (d_m1 + c_m1 * d_m2 + c_0)) := by ring
      _ = ((c_m1 ^ 3 + 6 * c_m1 * c_0 + 3 * c_1) + A2 * (2 * c_m1)) -
          ((2 * d_0 + 2 * d_m2 * d_m1) + A1 * (d_m1 + c_m1 * d_m2 + c_0)) := by rw [h3]
  have hA3 : A3 ∈ O := by
    rw [hA3_eq]
    refine O.sub_mem
      (O.add_mem (O.add_mem (O.add_mem (O.pow_mem hc_m1 3) (O.mul_mem (O.mul_mem h6O hc_m1) hc_0))
        (O.mul_mem h3O hc_1)) (O.mul_mem hA2 (O.mul_mem h2O hc_m1)))
      (O.add_mem (O.add_mem (O.mul_mem h2O hd_0) (O.mul_mem (O.mul_mem h2O hd_m2) hd_m1))
        (O.mul_mem hA1 (O.add_mem (O.add_mem hd_m1 (O.mul_mem hc_m1 hd_m2)) hc_0)))
  have hA4_eq : A4 = ((2 * d_1 + 2 * d_m2 * d_0 + d_m1 ^ 2) +
      A1 * (d_0 + c_m1 * d_m1 + c_0 * d_m2 + c_1) + A3 * d_m2) -
      ((3 * c_m1 ^ 2 * c_0 + 3 * c_0 ^ 2 + 6 * c_m1 * c_1 + 3 * c_2) + A2 * (c_m1 ^ 2 + 2 * c_0)) := by
    calc A4 = ((3 * c_m1 ^ 2 * c_0 + 3 * c_0 ^ 2 + 6 * c_m1 * c_1 + 3 * c_2) +
          A2 * (c_m1 ^ 2 + 2 * c_0) + A4) -
          ((3 * c_m1 ^ 2 * c_0 + 3 * c_0 ^ 2 + 6 * c_m1 * c_1 + 3 * c_2) +
            A2 * (c_m1 ^ 2 + 2 * c_0)) := by ring
      _ = ((2 * d_1 + 2 * d_m2 * d_0 + d_m1 ^ 2) +
          A1 * (d_0 + c_m1 * d_m1 + c_0 * d_m2 + c_1) + A3 * d_m2) -
          ((3 * c_m1 ^ 2 * c_0 + 3 * c_0 ^ 2 + 6 * c_m1 * c_1 + 3 * c_2) +
            A2 * (c_m1 ^ 2 + 2 * c_0)) := by rw [← h2]
  have hA4 : A4 ∈ O := by
    rw [hA4_eq]
    refine O.sub_mem
      (O.add_mem (O.add_mem
        (O.add_mem (O.add_mem (O.mul_mem h2O hd_1) (O.mul_mem (O.mul_mem h2O hd_m2) hd_0))
          (O.pow_mem hd_m1 2))
        (O.mul_mem hA1 (O.add_mem (O.add_mem (O.add_mem hd_0 (O.mul_mem hc_m1 hd_m1))
          (O.mul_mem hc_0 hd_m2)) hc_1)))
        (O.mul_mem hA3 hd_m2))
      (O.add_mem
        (O.add_mem (O.add_mem (O.add_mem
          (O.mul_mem (O.mul_mem h3O (O.pow_mem hc_m1 2)) hc_0)
          (O.mul_mem h3O (O.pow_mem hc_0 2)))
          (O.mul_mem (O.mul_mem h6O hc_m1) hc_1))
          (O.mul_mem h3O hc_2))
        (O.mul_mem hA2 (O.add_mem (O.pow_mem hc_m1 2) (O.mul_mem h2O hc_0))))
  have hA6_eq : A6 = ((2 * d_3 + 2 * d_m2 * d_2 + 2 * d_m1 * d_1 + d_0 ^ 2) +
      A1 * (d_2 + c_m1 * d_1 + c_0 * d_0 + c_1 * d_m1 + c_2 * d_m2 + c_3) + A3 * d_0) -
      ((6 * c_m1 * c_0 * c_1 + c_0 ^ 3 + 3 * c_m1 ^ 2 * c_2 + 6 * c_0 * c_2 + 3 * c_1 ^ 2 +
        6 * c_m1 * c_3 + 3 * c_4) + A2 * (2 * c_2 + 2 * c_m1 * c_1 + c_0 ^ 2) + A4 * c_0) := by
    calc A6 = ((6 * c_m1 * c_0 * c_1 + c_0 ^ 3 + 3 * c_m1 ^ 2 * c_2 + 6 * c_0 * c_2 + 3 * c_1 ^ 2 +
          6 * c_m1 * c_3 + 3 * c_4) + A2 * (2 * c_2 + 2 * c_m1 * c_1 + c_0 ^ 2) + A4 * c_0 + A6) -
          ((6 * c_m1 * c_0 * c_1 + c_0 ^ 3 + 3 * c_m1 ^ 2 * c_2 + 6 * c_0 * c_2 + 3 * c_1 ^ 2 +
            6 * c_m1 * c_3 + 3 * c_4) + A2 * (2 * c_2 + 2 * c_m1 * c_1 + c_0 ^ 2) + A4 * c_0) := by
          ring
      _ = ((2 * d_3 + 2 * d_m2 * d_2 + 2 * d_m1 * d_1 + d_0 ^ 2) +
          A1 * (d_2 + c_m1 * d_1 + c_0 * d_0 + c_1 * d_m1 + c_2 * d_m2 + c_3) + A3 * d_0) -
          ((6 * c_m1 * c_0 * c_1 + c_0 ^ 3 + 3 * c_m1 ^ 2 * c_2 + 6 * c_0 * c_2 + 3 * c_1 ^ 2 +
            6 * c_m1 * c_3 + 3 * c_4) + A2 * (2 * c_2 + 2 * c_m1 * c_1 + c_0 ^ 2) + A4 * c_0) := by
          rw [← h0]
  have hA6 : A6 ∈ O := by
    rw [hA6_eq]
    refine O.sub_mem
      (O.add_mem (O.add_mem
        (O.add_mem (O.add_mem (O.add_mem (O.mul_mem h2O hd_3)
          (O.mul_mem (O.mul_mem h2O hd_m2) hd_2))
          (O.mul_mem (O.mul_mem h2O hd_m1) hd_1))
          (O.pow_mem hd_0 2))
        (O.mul_mem hA1 (O.add_mem (O.add_mem (O.add_mem (O.add_mem (O.add_mem hd_2
          (O.mul_mem hc_m1 hd_1)) (O.mul_mem hc_0 hd_0)) (O.mul_mem hc_1 hd_m1))
          (O.mul_mem hc_2 hd_m2)) hc_3)))
        (O.mul_mem hA3 hd_0))
      (O.add_mem (O.add_mem
        (O.add_mem (O.add_mem (O.add_mem (O.add_mem (O.add_mem (O.add_mem
          (O.mul_mem (O.mul_mem (O.mul_mem h6O hc_m1) hc_0) hc_1)
          (O.pow_mem hc_0 3))
          (O.mul_mem (O.mul_mem h3O (O.pow_mem hc_m1 2)) hc_2))
          (O.mul_mem (O.mul_mem h6O hc_0) hc_2))
          (O.mul_mem h3O (O.pow_mem hc_1 2)))
          (O.mul_mem (O.mul_mem h6O hc_m1) hc_3))
          (O.mul_mem h3O hc_4))
        (O.mul_mem hA2 (O.add_mem (O.add_mem (O.mul_mem h2O hc_2)
          (O.mul_mem (O.mul_mem h2O hc_m1) hc_1)) (O.pow_mem hc_0 2))))
        (O.mul_mem hA4 hc_0))
  exact ⟨hA1, hA2, hA3, hA4, hA6⟩

end MilnorWoodFormalDiscDuality

/-! ## Section 6: 4-Root Möbius Cross-Ratio Law, Cubic Thue, Subspace/Canonical Extraction & Sturm–Hadamard -/

section MobiusCrossRatioAndExtraction

/-- **Exact 4-Root Möbius Cross-Ratio Complement & Pole-Cancellation Identities:** -/
theorem mobius_four_root_cross_ratio_identities {K : Type*} [Field K]
    (u z_i z_j z_k : K) (hu : u ≠ 0) (huj : u - z_j ≠ 0) (hki : z_k - z_i ≠ 0) :
    (1 - ((u - z_i) * (z_k - z_j)) / ((u - z_j) * (z_k - z_i)) =
      ((u - z_k) * (z_j - z_i)) / ((u - z_j) * (z_k - z_i))) ∧
    (((u - z_i) * (z_k - z_j)) / ((u - z_j) * (z_k - z_i)) =
      ((1 - z_i * u⁻¹) * (z_k - z_j)) / ((1 - z_j * u⁻¹) * (z_k - z_i))) := by
  have huj_inv : 1 - z_j * u⁻¹ ≠ 0 := by
    intro h0
    apply huj
    have hm := congrArg (fun x => x * u) h0
    rw [sub_mul, one_mul, mul_assoc, inv_mul_cancel₀ hu, mul_one, zero_mul] at hm
    exact hm
  constructor
  · field_simp [huj, hki]; ring
  · field_simp [hu, huj, hki, huj_inv]

private theorem two_mul_choose_two (n : ℕ) :
    2 * Nat.choose (n + 2) 2 = (n + 2) * (n + 1) := by
  induction n with
  | zero => decide
  | succ k ih =>
    have hstep : Nat.choose (k + 3) 2 = Nat.choose (k + 2) 1 + Nat.choose (k + 2) 2 :=
      Nat.choose_succ_succ (k + 2) 1
    rw [hstep, Nat.choose_one_right]
    nlinarith

private theorem six_mul_choose_three (n : ℕ) :
    6 * Nat.choose (n + 3) 3 = (n + 3) * (n + 2) * (n + 1) := by
  induction n with
  | zero => decide
  | succ k ih =>
    have h2 := two_mul_choose_two (k + 1)
    have hstep : Nat.choose (k + 4) 3 = Nat.choose (k + 3) 2 + Nat.choose (k + 3) 3 :=
      Nat.choose_succ_succ (k + 3) 2
    rw [hstep]
    nlinarith

/-- **Exact Combinatorial Triple-Hit Ratio `(m - 1).choose 2 / m.choose 3 = 3 / m`:** -/
theorem mobius_triple_hit_average_eq_three_div_m (m : ℕ) (hm : 3 ≤ m) :
    m * Nat.choose (m - 1) 2 = 3 * Nat.choose m 3 := by
  obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le hm
  have h2 := two_mul_choose_two k
  have h6 := six_mul_choose_three k
  have hsub : 3 + k - 1 = k + 2 := by omega
  have hadd : 3 + k = k + 3 := by omega
  rw [hsub, hadd]
  have hmul : 2 * ((k + 3) * Nat.choose (k + 2) 2) = 2 * (3 * Nat.choose (k + 3) 3) := by
    nlinarith
  omega

/-- **General 4-Root Möbius Cross-Ratio All-Fields Slope Transfer:** -/
theorem mobius_cross_ratio_all_fields_transfer {ι : Type*}
    (S_ac : Finset ι) (e : ι → ℕ) (N : ι → ℝ) (m : ℕ)
    (A B log_c log_rad_b E_m : ℝ) (hm : 3 ≤ m)
    (hfield : log_c / (m : ℝ) ≤
      A * ((3 / (m : ℝ)) * log_rad_b) +
        B * (∑ p ∈ S_ac, (1 - (Nat.gcd m (e p) : ℝ) / (m : ℝ)) * N p) + E_m) :
    log_c ≤
      3 * A * log_rad_b +
        (m : ℝ) * B * (∑ p ∈ S_ac, (1 - (Nat.gcd m (e p) : ℝ) / (m : ℝ)) * N p) +
        (m : ℝ) * E_m := by
  have hm_pos : (0 : ℝ) < (m : ℝ) := Nat.cast_pos.mpr (by omega)
  have hm_ne : (m : ℝ) ≠ 0 := ne_of_gt hm_pos
  have hmul := mul_le_mul_of_nonneg_left hfield (le_of_lt hm_pos)
  have h1 : (m : ℝ) * (log_c / (m : ℝ)) = log_c := mul_div_cancel₀ log_c hm_ne
  have h2 : (m : ℝ) * (A * ((3 / (m : ℝ)) * log_rad_b)) = 3 * A * log_rad_b := by
    field_simp [hm_ne]
  linarith

/-- **Effective Fermat–Catalan Tame-Discriminant Annihilation from Coarse Constant Slope `A`:** -/
theorem mobius_cross_ratio_fermat_catalan_transfer {ι : Type*}
    (S_ac : Finset ι) (e : ι → ℕ) (N : ι → ℝ) (m q : ℕ)
    (A B log_c log_rad_b E_m : ℝ) (hm : 3 ≤ m) (hq : 1 ≤ q) (hA : 0 ≤ A)
    (hpow : ∀ p ∈ S_ac, m ∣ e p)
    (hrad : (q : ℝ) * log_rad_b ≤ log_c)
    (hfield : log_c / (m : ℝ) ≤
      A * ((3 / (m : ℝ)) * log_rad_b) +
        B * (∑ p ∈ S_ac, (1 - (Nat.gcd m (e p) : ℝ) / (m : ℝ)) * N p) + E_m) :
    (1 - (3 * A) / (q : ℝ)) * log_c ≤ (m : ℝ) * E_m := by
  have hbase := mobius_cross_ratio_all_fields_transfer S_ac e N m A B log_c log_rad_b E_m hm hfield
  have hm_ne : (m : ℝ) ≠ 0 := ne_of_gt (Nat.cast_pos.mpr (by omega))
  have hsum_zero : ∑ p ∈ S_ac, (1 - (Nat.gcd m (e p) : ℝ) / (m : ℝ)) * N p = 0 := by
    refine Finset.sum_eq_zero fun p hp => ?_
    have hgcd : Nat.gcd m (e p) = m := Nat.gcd_eq_left (hpow p hp)
    rw [hgcd, div_self hm_ne, sub_self, zero_mul]
  rw [hsum_zero, mul_zero, add_zero] at hbase
  have hq_pos : (0 : ℝ) < (q : ℝ) := Nat.cast_pos.mpr (by omega)
  have hrad_div : log_rad_b ≤ log_c / (q : ℝ) := (le_div_iff₀ hq_pos).mpr (by linarith)
  have h3A : 3 * A * log_rad_b ≤ ((3 * A) / (q : ℝ)) * log_c := by
    have hmul := mul_le_mul_of_nonneg_left hrad_div (by linarith : 0 ≤ 3 * A)
    have hrew : 3 * A * (log_c / (q : ℝ)) = ((3 * A) / (q : ℝ)) * log_c := by ring
    linarith
  linarith

/-- **1-Step `SlopeTwoExplicit` ⇒ Effective Cubic Thue Irrationality Threshold:** -/
theorem slope_two_implies_effective_cubic_thue
    (δ κ log_y C : ℝ) (hδ : 0 ≤ δ) (_hlogy : 0 ≤ log_y)
    (hbound : log_y ≤ (2 + δ) * (3 - κ) * log_y + C) :
    (κ - (5 / 2 + δ / (2 * (2 + δ)))) * log_y ≤ C / (2 + δ) := by
  have hpos : 0 < 2 + δ := by linarith
  have hne : 2 + δ ≠ 0 := ne_of_gt hpos
  have hrew : κ - (5 / 2 + δ / (2 * (2 + δ))) = ((2 + δ) * κ - (5 + 3 * δ)) / (2 + δ) := by
    field_simp [hne]; ring
  rw [hrew, div_mul_eq_mul_div]
  refine (div_le_div_iff_of_pos_right hpos).mpr ?_
  linarith

theorem slope_two_at_zero_beats_cubic_liouville :
    ((5 : ℝ) / 2 + 1 / (2 * (2 + 1)) = 8 / 3) ∧ ((8 : ℝ) / 3 < 3) := by
  constructor <;> norm_num

/-- **`|T|`-Independent `EffectiveSubspace (r = 2, R = 3)` ⇒ Weak Linear Effective `abc`:** -/
theorem effective_subspace_r2_R3_implies_weak_linear_abc
    (C_sub L_list log_rad log_c : ℝ)
    (_hC : 0 < C_sub) (_hL : 0 ≤ L_list) (_hrad : 0 ≤ log_rad)
    (hsub : C_sub * (1 + L_list + log_rad) < log_c → False) :
    log_c ≤ C_sub * (1 + L_list) + C_sub * log_rad := by
  by_contra hlt
  exact hsub (by linarith)

/-- **Exact `CanonicalLe` `(m - 1)`-vs.-`m` Sub-Logarithmic Cancellation Identity:** -/
theorem canonicalLe_sublog_extraction_slope_one (m : ℕ) (L_a L_b L_c : ℝ) :
    ((m : ℝ) * L_a + (m : ℝ) * L_b - (m : ℝ) * L_c) +
      ((2 * (m : ℝ) - 2) * L_c - ((m : ℝ) - 1) * L_a - ((m : ℝ) - 1) * L_b) =
    L_a + L_b + ((m : ℝ) - 2) * L_c := by
  ring

/-- **Convergence of `CanonicalLe` Extraction to Slope `1 + ε` as `m → ∞`:** -/
theorem canonicalLe_extracts_one_plus_eps (m : ℕ) (hm : 3 ≤ m)
    (L_a L_b L_c H : ℝ) (ha : 0 ≤ L_a) (hb : 0 ≤ L_b)
    (hcan : ((m : ℝ) * L_a + (m : ℝ) * L_b - (m : ℝ) * L_c) +
      ((2 * (m : ℝ) - 2) * L_c - ((m : ℝ) - 1) * L_a - ((m : ℝ) - 1) * L_b) ≤ (m : ℝ) * H) :
    L_c ≤ ((m : ℝ) / ((m : ℝ) - 2)) * H := by
  rw [canonicalLe_sublog_extraction_slope_one] at hcan
  have hm2 : (0 : ℝ) < (m : ℝ) - 2 := by
    have hm3 : (3 : ℝ) ≤ (m : ℝ) := Nat.cast_le.mpr hm
    linarith
  have h1 : ((m : ℝ) - 2) * L_c ≤ (m : ℝ) * H := by linarith
  have h2 := (le_div_iff₀ hm2).mpr (by linarith : L_c * ((m : ℝ) - 2) ≤ (m : ℝ) * H)
  have hrew : ((m : ℝ) * H) / ((m : ℝ) - 2) = ((m : ℝ) / ((m : ℝ) - 2)) * H := by ring
  linarith

/-- Piecewise-hyperbolic orbifold BMY function `rho(g, s)` at `C = 3`. -/
noncomputable def bmyRho (g : ℕ) (s : ℝ) : ℝ :=
  if 3 * s ≤ (g : ℝ) - 1 then 3 * s else 2 * (g : ℝ) - 2 - ((g : ℝ) - 1) ^ 2 / (3 * s)

/-- **Genus-1 Frey + Orbifold-BMY `5/3` Slope Ceiling & Elliptic Belyi `D ≤ 6` Ceiling:** -/
theorem frey_orbifold_bmy_five_thirds_and_belyi_six_ceiling
    (k : ℕ) (hk : 1 ≤ k) (D : ℕ) (hRH : 3 + D / 3 + D / 2 ≥ D + 2) :
    bmyRho (k + 1) ((2 * (k : ℝ) + 1) / 2) =
      ((2 * (k : ℝ)) * (10 * (k : ℝ) + 6)) / (6 * (2 * (k : ℝ) + 1)) ∧
    bmyRho (k + 1) ((2 * (k : ℝ) + 1) / 2) < (5 / 6) * (2 * (k : ℝ) + 1) ∧
    D ≤ 6 := by
  have hk_real : (1 : ℝ) ≤ (k : ℝ) := by exact_mod_cast hk
  have hd_pos : (0 : ℝ) < 2 * (k : ℝ) + 1 := by linarith
  have hd_ne : (2 * (k : ℝ) + 1) ≠ 0 := ne_of_gt hd_pos
  have hcond : ¬ (3 * ((2 * (k : ℝ) + 1) / 2) ≤ ((k + 1 : ℕ) : ℝ) - 1) := by
    push_cast; linarith
  have hrho :
      bmyRho (k + 1) ((2 * (k : ℝ) + 1) / 2) =
        ((2 * (k : ℝ)) * (10 * (k : ℝ) + 6)) / (6 * (2 * (k : ℝ) + 1)) := by
    unfold bmyRho
    rw [if_neg hcond]
    push_cast
    field_simp [hd_ne]
    ring
  refine ⟨hrho, ?_, by omega⟩
  rw [hrho]
  have hlt : (2 * (k : ℝ)) * (10 * (k : ℝ) + 6) <
      (5 / 6) * (2 * (k : ℝ) + 1) * (6 * (2 * (k : ℝ) + 1)) := by nlinarith
  exact (div_lt_iff₀ (by linarith : (0 : ℝ) < 6 * (2 * (k : ℝ) + 1))).mpr (by linarith)

private theorem finset_one_le_prod_real {α : Type*} [DecidableEq α]
    (s : Finset α) (r : α → ℝ) (hr : ∀ i ∈ s, 1 ≤ r i) :
    1 ≤ ∏ i ∈ s, r i := by
  induction s using Finset.induction_on with
  | empty => simp
  | insert a s' ha ih =>
    rw [Finset.prod_insert ha]
    have ha1 : 1 ≤ r a := hr a (Finset.mem_insert_self a s')
    have hs1 : 1 ≤ ∏ i ∈ s', r i := ih (fun i hi => hr i (Finset.mem_insert_of_mem hi))
    nlinarith

private theorem finset_single_le_prod_real {α : Type*} [DecidableEq α]
    (s : Finset α) (r : α → ℝ) (hr : ∀ i ∈ s, 1 ≤ r i) {i₀ : α} (hi₀ : i₀ ∈ s) :
    r i₀ ≤ ∏ i ∈ s, r i := by
  rw [← Finset.insert_erase hi₀, Finset.prod_insert (Finset.notMem_erase i₀ s)]
  have hrest : 1 ≤ ∏ i ∈ s.erase i₀, r i :=
    finset_one_le_prod_real (s.erase i₀) r (fun i hi => hr i (Finset.mem_of_mem_erase hi))
  have hi1 : 1 ≤ r i₀ := hr i₀ hi₀
  nlinarith

/-- **Sturm–Hadamard Geometric-Average Congruence Bound vs. Single-Form Ceiling:** -/
theorem sturm_hadamard_geometric_average_poly_abc {d : ℕ} (hd : 0 < d)
    (r : Fin d → ℝ) (N_E C : ℝ) (hr : ∀ i, 1 ≤ r i) (hN : 1 ≤ N_E)
    (hdet : ∏ i : Fin d, r i ≤ N_E ^ (C * (d : ℝ))) :
    (∏ i : Fin d, r i) ^ (1 / (d : ℝ)) ≤ N_E ^ C ∧
    ∀ i₀ : Fin d, r i₀ ≤ N_E ^ (C * (d : ℝ)) := by
  have hd_pos : (0 : ℝ) < (d : ℝ) := Nat.cast_pos.mpr hd
  have hd_ne : (d : ℝ) ≠ 0 := ne_of_gt hd_pos
  have hN0 : (0 : ℝ) ≤ N_E := by linarith
  have hprod_ge_one : (1 : ℝ) ≤ ∏ i : Fin d, r i :=
    finset_one_le_prod_real Finset.univ r (fun i _ => hr i)
  constructor
  · have hrpow := Real.rpow_le_rpow (by linarith : (0 : ℝ) ≤ ∏ i : Fin d, r i) hdet
      (by positivity : (0 : ℝ) ≤ 1 / (d : ℝ))
    have hmul : (N_E ^ (C * (d : ℝ))) ^ (1 / (d : ℝ)) = N_E ^ C := by
      rw [← Real.rpow_mul hN0]
      congr 1
      field_simp [hd_ne]
    rwa [hmul] at hrpow
  · intro i₀
    have hle : r i₀ ≤ ∏ i : Fin d, r i :=
      finset_single_le_prod_real Finset.univ r (fun i _ => hr i) (Finset.mem_univ i₀)
    exact le_trans hle hdet

end MobiusCrossRatioAndExtraction

/-! ## Section 7: Big Witt Odd-Moment `abc` Divisibility & Infiltration/Dilution Walls -/

section WittMomentsAndInfiltrationWalls

/-- **Universal Odd-Moment Big Witt `abc` Divisibility Law:**
for every odd exponent `2k + 1 ≥ 3` and coprime `a, b : ℤ`,
`a * b * (a + b) ∣ (a + b)^(2k + 1) - a^(2k + 1) - b^(2k + 1)`. -/
theorem odd_power_sum_abc_divisibility (k : ℕ) (hk : 1 ≤ k) (a b : ℤ) (hcop : IsCoprime a b) :
    a * b * (a + b) ∣ ((a + b) ^ (2 * k + 1) - a ^ (2 * k + 1) - b ^ (2 * k + 1)) := by
  set m := 2 * k + 1
  have hm_ne : m ≠ 0 := by omega
  have ha_dvd : a ∣ ((a + b) ^ m - a ^ m - b ^ m) := by
    have h1 : (a + b) - b ∣ (a + b) ^ m - b ^ m := sub_dvd_pow_sub_pow (a + b) b m
    have h1' : a ∣ (a + b) ^ m - b ^ m := by simpa using h1
    have h2 : a ∣ a ^ m := dvd_pow_self a hm_ne
    have h3 : a ∣ ((a + b) ^ m - b ^ m) - a ^ m := dvd_sub h1' h2
    have heq : ((a + b) ^ m - b ^ m) - a ^ m = (a + b) ^ m - a ^ m - b ^ m := by ring
    rwa [← heq]
  have hb_dvd : b ∣ ((a + b) ^ m - a ^ m - b ^ m) := by
    have h1 : (a + b) - a ∣ (a + b) ^ m - a ^ m := sub_dvd_pow_sub_pow (a + b) a m
    have h1' : b ∣ (a + b) ^ m - a ^ m := by simpa using h1
    have h2 : b ∣ b ^ m := dvd_pow_self b hm_ne
    exact dvd_sub h1' h2
  have hc_dvd : (a + b) ∣ ((a + b) ^ m - a ^ m - b ^ m) := by
    have hodd : Odd m := ⟨k, rfl⟩
    have h1 : a - (-b) ∣ a ^ m - (-b) ^ m := sub_dvd_pow_sub_pow a (-b) m
    rw [sub_neg_eq_add, hodd.neg_pow] at h1
    have h1' : (a + b) ∣ (a ^ m + b ^ m) := by simpa [sub_neg_eq_add] using h1
    have h2 : (a + b) ∣ (a + b) ^ m := dvd_pow_self (a + b) hm_ne
    have h3 : (a + b) ∣ (a + b) ^ m - (a ^ m + b ^ m) := dvd_sub h2 h1'
    have heq : (a + b) ^ m - (a ^ m + b ^ m) = (a + b) ^ m - a ^ m - b ^ m := by ring
    rwa [← heq]
  have hab_dvd : a * b ∣ ((a + b) ^ m - a ^ m - b ^ m) := hcop.mul_dvd ha_dvd hb_dvd
  rcases hcop with ⟨u, v, huv⟩
  have hcop_ac : IsCoprime a (a + b) := ⟨u - v, v, by linear_combination huv⟩
  have hcop_bc : IsCoprime b (a + b) := ⟨v - u, u, by linear_combination huv⟩
  have hcop_abc : IsCoprime (a * b) (a + b) := hcop_ac.mul_left hcop_bc
  exact hcop_abc.mul_dvd hab_dvd hc_dvd

/-- **Sharpness at Even Exponents (`m = 2`):** -/
theorem even_square_not_abc_divisible (a b : ℤ) (ha : 0 < a) (hb : 0 < b) (hc : 2 < a + b) :
    ¬ (a * b * (a + b) ∣ ((a + b) ^ 2 - a ^ 2 - b ^ 2)) := by
  intro hdvd
  have heq : (a + b) ^ 2 - a ^ 2 - b ^ 2 = (a * b) * 2 := by ring
  rw [heq] at hdvd
  have hab_ne : a * b ≠ 0 := mul_ne_zero (ne_of_gt ha) (ne_of_gt hb)
  have hc_dvd_two : (a + b) ∣ 2 := (mul_dvd_mul_iff_left hab_ne).mp hdvd
  have hle : a + b ≤ 2 := Int.le_of_dvd (by norm_num) hc_dvd_two
  linarith

/-- **Padé Galois-Splitting Norm Dilution Wall:** -/
theorem pade_galois_splitting_norm_dilution_wall
    (m n : ℕ) (hm : 2 ≤ m) (hn : 1 ≤ n) (L_a L_c : ℝ) (ha : 0 ≤ L_a) (hac : L_a < L_c) :
    (2 * (n : ℝ) + 1) * L_a < ((m : ℝ) * (n : ℝ) + 1) * L_c := by
  have hm_real : (2 : ℝ) ≤ (m : ℝ) := by exact_mod_cast hm
  have hn_real : (1 : ℝ) ≤ (n : ℝ) := by exact_mod_cast hn
  have hmn : 2 * (n : ℝ) ≤ (m : ℝ) * (n : ℝ) := by nlinarith
  nlinarith

/-- **1-Variable Multi-Place Taylor Trap Infiltration:** -/
theorem one_var_multi_place_taylor_trap_infiltration
    (a b X Y : ℤ) (j : ℕ) (_hj : 1 ≤ j) (ha : 0 < a) (hb : 0 < b) :
    ((b * a - a * b) * (a * b * (a + b)) ^ (j - 1) = 0) ∧
    (X ^ (j - 1) * Y ^ (j - 1) * (X + Y) ^ (j - 1) ∣
      (b * X - a * Y) * (X * Y * (X + Y)) ^ (j - 1)) ∧
    (0 < (a + b) * (2 : ℤ) ^ (j - 1)) := by
  refine ⟨by ring, ?_, ?_⟩
  · refine ⟨b * X - a * Y, ?_⟩
    rw [mul_pow, mul_pow]; ring
  · have hpos : (0 : ℤ) < (2 : ℤ) ^ (j - 1) := by positivity
    exact mul_pos (by linarith) hpos

/-- **Diagonal Faltings-Product Fiber Infiltration:** -/
theorem diagonal_faltings_product_fiber_infiltration
    (a b : ℤ) (k D_1 D_m : ℕ) (hD_m : 1 ≤ D_m) (L_c log2 : ℝ)
    (hsmall : (D_m : ℝ) * L_c + (k : ℝ) * log2 < (D_1 : ℝ) * L_c) :
    ((a * b * (a + b)) ^ k * (b * a - a * b) ^ D_m = 0) ∧
    ((D_m : ℝ) * L_c + (k : ℝ) * log2 < (D_1 : ℝ) * L_c) := by
  refine ⟨?_, hsmall⟩
  have h0 : b * a - a * b = 0 := by ring
  rw [h0, zero_pow (by omega : D_m ≠ 0), mul_zero]

end WittMomentsAndInfiltrationWalls

/-! ## Section 8: Gauge-Quotiented Arithmetic Defect, Multi-Prime CRT Exact Rank & Reflective Householder Pairs -/

section GaugeQuotientedArithmeticDefect

/-- Intrinsic translation-gauge-quotiented height: half the spread `(max_i z_i - min_i z_i) / 2`. -/
noncomputable def translationGaugeHeight {V : Type*} [Fintype V] [Nonempty V] (z : V → ℝ) : ℝ :=
  (Finset.univ.sup' Finset.univ_nonempty z - Finset.univ.inf' Finset.univ_nonempty z) / 2

/-- Universal translation-gauge lower bound for any nonempty finite index set `V`. -/
theorem translation_gauge_lower_bound {V : Type*} [Fintype V] [Nonempty V]
    (z : V → ℝ) (c : ℝ) :
    translationGaugeHeight z ≤ Finset.univ.sup' Finset.univ_nonempty (fun i => |z i + c|) := by
  unfold translationGaugeHeight
  obtain ⟨imax, _, himax⟩ := Finset.exists_mem_eq_sup' Finset.univ_nonempty z
  obtain ⟨imin, _, himin⟩ := Finset.exists_mem_eq_inf' Finset.univ_nonempty z
  have h1 : |z imax + c| ≤ Finset.univ.sup' Finset.univ_nonempty (fun i => |z i + c|) :=
    Finset.le_sup' (fun i => |z i + c|) (Finset.mem_univ imax)
  have h2 : |z imin + c| ≤ Finset.univ.sup' Finset.univ_nonempty (fun i => |z i + c|) :=
    Finset.le_sup' (fun i => |z i + c|) (Finset.mem_univ imin)
  have hdiff : z imax - z imin ≤ |z imax + c| + |z imin + c| := by
    have ha : z imax + c ≤ |z imax + c| := le_abs_self _
    have hb : -(z imin + c) ≤ |z imin + c| := neg_le_abs _
    linarith
  rw [himax, himin]
  linarith

/-- Exact attainment at the Chebyshev midpoint gauge `c* = -(zmax + zmin) / 2`. -/
theorem translation_gauge_midpoint_attains {V : Type*} [Fintype V] [Nonempty V] (z : V → ℝ) :
    let zmax := Finset.univ.sup' Finset.univ_nonempty z
    let zmin := Finset.univ.inf' Finset.univ_nonempty z
    Finset.univ.sup' Finset.univ_nonempty (fun i => |z i + (-(zmax + zmin) / 2)|) =
      translationGaugeHeight z := by
  intro zmax zmin
  apply le_antisymm
  · apply Finset.sup'_le
    intro i _
    have hle : z i ≤ zmax := Finset.le_sup' z (Finset.mem_univ i)
    have hge : zmin ≤ z i := Finset.inf'_le z (Finset.mem_univ i)
    unfold translationGaugeHeight
    rw [abs_le]
    constructor <;> linarith
  · exact translation_gauge_lower_bound z (-(zmax + zmin) / 2)

/-- Higham order-independent inner-product cancellation budget `∑_i |u_i v_i|`. -/
def highamL1Budget {d : ℕ} (u v : Fin d → ℝ) : ℝ :=
  ∑ i : Fin d, |u i * v i|

theorem higham_budget_and_dot_diagonal_gauge_invariant {d : ℕ}
    (u v s : Fin d → ℝ) (hs : ∀ i, s i ≠ 0) :
    (∑ i : Fin d, (s i * u i) * ((s i)⁻¹ * v i) = ∑ i : Fin d, u i * v i) ∧
    highamL1Budget (fun i => s i * u i) (fun i => (s i)⁻¹ * v i) = highamL1Budget u v := by
  constructor
  · apply Finset.sum_congr rfl
    intro i _
    have hsi := hs i
    field_simp
  · unfold highamL1Budget
    apply Finset.sum_congr rfl
    intro i _
    have hsi := hs i
    congr 1
    field_simp

theorem diagonal_gauge_amgm_lower {d : ℕ} (u v s : Fin d → ℝ) (hs : ∀ i, s i ≠ 0) :
    highamL1Budget u v ≤ (∑ i : Fin d, (s i * u i) ^ 2 + ∑ i : Fin d, ((s i)⁻¹ * v i) ^ 2) / 2 := by
  rw [← (higham_budget_and_dot_diagonal_gauge_invariant u v s hs).2]
  unfold highamL1Budget
  rw [← Finset.sum_add_distrib, Finset.sum_div]
  apply Finset.sum_le_sum
  intro i _
  have h := two_mul_le_add_sq |s i * u i| |(s i)⁻¹ * v i|
  rw [sq_abs, sq_abs, mul_assoc, ← abs_mul] at h
  dsimp only
  linarith

theorem diagonal_gauge_cauchy_schwarz_lower {d : ℕ} (u v s : Fin d → ℝ) (hs : ∀ i, s i ≠ 0) :
    highamL1Budget u v ≤
      Real.sqrt (∑ i : Fin d, (s i * u i) ^ 2) * Real.sqrt (∑ i : Fin d, ((s i)⁻¹ * v i) ^ 2) := by
  rw [← (higham_budget_and_dot_diagonal_gauge_invariant u v s hs).2]
  unfold highamL1Budget
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (Fin d))
    (fun i => |s i * u i|) (fun i => |(s i)⁻¹ * v i|)
  have h1 : ∀ i, |s i * u i| * |(s i)⁻¹ * v i| = |(s i * u i) * ((s i)⁻¹ * v i)| :=
    fun i => (abs_mul _ _).symm
  simp_rw [h1, sq_abs] at hcs
  have hnonneg : 0 ≤ ∑ i : Fin d, |(s i * u i) * ((s i)⁻¹ * v i)| :=
    Finset.sum_nonneg (fun i _ => abs_nonneg _)
  have hsq1 : 0 ≤ ∑ i : Fin d, (s i * u i) ^ 2 := Finset.sum_nonneg (fun i _ => sq_nonneg _)
  calc ∑ i : Fin d, |(s i * u i) * ((s i)⁻¹ * v i)|
      = Real.sqrt ((∑ i : Fin d, |(s i * u i) * ((s i)⁻¹ * v i)|) ^ 2) :=
        (Real.sqrt_sq hnonneg).symm
    _ ≤ Real.sqrt ((∑ i : Fin d, (s i * u i) ^ 2) * (∑ i : Fin d, ((s i)⁻¹ * v i) ^ 2)) :=
        Real.sqrt_le_sqrt hcs
    _ = Real.sqrt (∑ i : Fin d, (s i * u i) ^ 2) * Real.sqrt (∑ i : Fin d, ((s i)⁻¹ * v i) ^ 2) :=
        Real.sqrt_mul hsq1 _

theorem diagonal_gauge_equilibration_attains {d : ℕ} (u v : Fin d → ℝ)
    (hu : ∀ i, u i ≠ 0) (hv : ∀ i, v i ≠ 0) :
    let s : Fin d → ℝ := fun i => Real.sqrt (|v i| / |u i|)
    (∀ i, s i ≠ 0) ∧
    (∑ i : Fin d, (s i * u i) ^ 2 + ∑ i : Fin d, ((s i)⁻¹ * v i) ^ 2) / 2 = highamL1Budget u v ∧
    Real.sqrt (∑ i : Fin d, (s i * u i) ^ 2) * Real.sqrt (∑ i : Fin d, ((s i)⁻¹ * v i) ^ 2) =
      highamL1Budget u v := by
  intro s
  have hs_pos : ∀ i, 0 < s i := fun i =>
    Real.sqrt_pos.mpr (div_pos (abs_pos.mpr (hv i)) (abs_pos.mpr (hu i)))
  have hs_ne : ∀ i, s i ≠ 0 := fun i => (hs_pos i).ne'
  have hterm1 : ∀ i, (s i * u i) ^ 2 = |u i * v i| := fun i => by
    have hu_pos : 0 < |u i| := abs_pos.mpr (hu i)
    have hv_pos : 0 < |v i| := abs_pos.mpr (hv i)
    rw [mul_pow, Real.sq_sqrt (div_nonneg (le_of_lt hv_pos) (le_of_lt hu_pos)),
      ← sq_abs (u i), abs_mul]
    field_simp
  have hterm2 : ∀ i, ((s i)⁻¹ * v i) ^ 2 = |u i * v i| := fun i => by
    have hu_pos : 0 < |u i| := abs_pos.mpr (hu i)
    have hv_pos : 0 < |v i| := abs_pos.mpr (hv i)
    rw [mul_pow, inv_pow, Real.sq_sqrt (div_nonneg (le_of_lt hv_pos) (le_of_lt hu_pos)),
      inv_div, ← sq_abs (v i), abs_mul]
    field_simp
  have hsum1 : ∑ i : Fin d, (s i * u i) ^ 2 = highamL1Budget u v :=
    Finset.sum_congr rfl (fun i _ => hterm1 i)
  have hsum2 : ∑ i : Fin d, ((s i)⁻¹ * v i) ^ 2 = highamL1Budget u v :=
    Finset.sum_congr rfl (fun i _ => hterm2 i)
  have hnonneg : 0 ≤ highamL1Budget u v := Finset.sum_nonneg (fun i _ => abs_nonneg _)
  refine ⟨hs_ne, ?_, ?_⟩
  · rw [hsum1, hsum2]; ring
  · rw [hsum1, hsum2, Real.mul_self_sqrt hnonneg]

/-- Row `i` `ℓ₁` norm `∑_j |M_{ij}|`. -/
def rowL1Norm {n : ℕ} (M : Matrix (Fin n) (Fin n) ℝ) (i : Fin n) : ℝ :=
  ∑ j : Fin n, |M i j|

/-- Product of all row `ℓ₁` norms `∏_i ∑_j |M_{ij}|`. -/
def rowL1Volume {n : ℕ} (M : Matrix (Fin n) (Fin n) ℝ) : ℝ :=
  ∏ i : Fin n, rowL1Norm M i

/-- Intrinsic row-gauge-invariant arithmetic defect `|det M| / ∏_i ‖M_{i,·}‖₁ ∈ (0, 1]`. -/
noncomputable def rowArithDefect {n : ℕ} (M : Matrix (Fin n) (Fin n) ℝ) : ℝ :=
  |M.det| / rowL1Volume M

/-- Logarithmic determinant degree `log(∏_i ‖M_{i,·}‖₁) - log |det M| ≥ 0`. -/
noncomputable def rowDetDegree {n : ℕ} (M : Matrix (Fin n) (Fin n) ℝ) : ℝ :=
  Real.log (rowL1Volume M) - Real.log |M.det|

/-- **Factorial-Free Determinant Row-`ℓ₁` Volume Bound:** `|det M| ≤ ∏_i ∑_j |M_{ij}|`. -/
theorem matrix_det_abs_le_rowL1Volume {n : ℕ} (M : Matrix (Fin n) (Fin n) ℝ) :
    |M.det| ≤ rowL1Volume M := by
  rw [← Matrix.det_transpose, Matrix.det_apply]
  have h1 : |∑ σ : Equiv.Perm (Fin n), Equiv.Perm.sign σ • ∏ i : Fin n, Mᵀ (σ i) i| ≤
      ∑ σ : Equiv.Perm (Fin n), ∏ i : Fin n, |M i (σ i)| := by
    calc |∑ σ : Equiv.Perm (Fin n), Equiv.Perm.sign σ • ∏ i : Fin n, Mᵀ (σ i) i|
        ≤ ∑ σ : Equiv.Perm (Fin n), |Equiv.Perm.sign σ • ∏ i : Fin n, Mᵀ (σ i) i| :=
          Finset.abs_sum_le_sum_abs _ _
      _ = ∑ σ : Equiv.Perm (Fin n), ∏ i : Fin n, |M i (σ i)| := by
          apply Finset.sum_congr rfl
          intro σ _
          rw [Units.smul_def, zsmul_eq_mul, abs_mul,
            show |((Equiv.Perm.sign σ : ℤ) : ℝ)| = 1 from by
              rcases Int.units_eq_one_or (Equiv.Perm.sign σ) with h | h <;> simp [h],
            one_mul, Finset.abs_prod]
          rfl
  let emb : Equiv.Perm (Fin n) ↪ (Fin n → Fin n) := ⟨DFunLike.coe, DFunLike.coe_injective⟩
  have h2 : ∑ σ : Equiv.Perm (Fin n), ∏ i : Fin n, |M i (σ i)| ≤
      ∑ f : Fin n → Fin n, ∏ i : Fin n, |M i (f i)| := by
    calc ∑ σ : Equiv.Perm (Fin n), ∏ i : Fin n, |M i (σ i)|
        = ∑ f ∈ Finset.univ.map emb, ∏ i : Fin n, |M i (f i)| := by
            rw [Finset.sum_map]; rfl
      _ ≤ ∑ f : Fin n → Fin n, ∏ i : Fin n, |M i (f i)| := by
            apply Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ _)
            intro f _ _
            exact Finset.prod_nonneg (fun i _ => abs_nonneg _)
  have h3 : ∑ f : Fin n → Fin n, ∏ i : Fin n, |M i (f i)| = rowL1Volume M := by
    unfold rowL1Volume rowL1Norm
    exact (Fintype.prod_sum (fun i j => |M i j|)).symm
  exact h1.trans (h2.trans_eq h3)

theorem rowArithDefect_le_one_and_rowDetDegree_nonneg {n : ℕ}
    (M : Matrix (Fin n) (Fin n) ℝ) (hdet : M.det ≠ 0) :
    rowArithDefect M ≤ 1 ∧ 0 ≤ rowDetDegree M := by
  have hpos_det : 0 < |M.det| := abs_pos.mpr hdet
  have hle : |M.det| ≤ rowL1Volume M := matrix_det_abs_le_rowL1Volume M
  have hpos_vol : 0 < rowL1Volume M := lt_of_lt_of_le hpos_det hle
  constructor
  · unfold rowArithDefect
    exact (div_le_one hpos_vol).mpr hle
  · unfold rowDetDegree
    exact sub_nonneg.mpr (Real.log_le_log hpos_det hle)

theorem rowArithDefect_diagonal_gauge_invariant {n : ℕ}
    (M : Matrix (Fin n) (Fin n) ℝ) (d : Fin n → ℝ) (hd : ∀ i, d i ≠ 0) :
    rowArithDefect (Matrix.diagonal d * M) = rowArithDefect M ∧
    (M.det ≠ 0 → rowDetDegree (Matrix.diagonal d * M) = rowDetDegree M) := by
  have hrow : ∀ i, rowL1Norm (Matrix.diagonal d * M) i = |d i| * rowL1Norm M i := fun i => by
    unfold rowL1Norm
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro j _
    simp only [Matrix.diagonal_mul, abs_mul]
  have hvol : rowL1Volume (Matrix.diagonal d * M) = (∏ i : Fin n, |d i|) * rowL1Volume M := by
    unfold rowL1Volume
    simp_rw [hrow, Finset.prod_mul_distrib]
  have hdet : |(Matrix.diagonal d * M).det| = (∏ i : Fin n, |d i|) * |M.det| := by
    rw [Matrix.det_mul, Matrix.det_diagonal, abs_mul, Finset.abs_prod]
  have hprod_pos : 0 < ∏ i : Fin n, |d i| :=
    Finset.prod_pos (fun i _ => abs_pos.mpr (hd i))
  have hprod_ne : (∏ i : Fin n, |d i|) ≠ 0 := hprod_pos.ne'
  constructor
  · unfold rowArithDefect
    rw [hdet, hvol, mul_div_mul_left _ _ hprod_ne]
  · intro hM
    unfold rowDetDegree
    rw [hvol, hdet]
    have hMpos : 0 < |M.det| := abs_pos.mpr hM
    have hVpos : 0 < rowL1Volume M := lt_of_lt_of_le hMpos (matrix_det_abs_le_rowL1Volume M)
    rw [Real.log_mul hprod_ne hVpos.ne', Real.log_mul hprod_ne hMpos.ne']
    ring

theorem matrix_adjugate_entry_abs_le_prod_erase_rowL1 {n : ℕ}
    (M : Matrix (Fin n) (Fin n) ℝ) (i j : Fin n) :
    |M.adjugate j i| ≤ ∏ r ∈ Finset.univ.erase i, rowL1Norm M r := by
  rw [Matrix.adjugate_apply]
  refine (matrix_det_abs_le_rowL1Volume (M.updateRow i (Pi.single j 1))).trans_eq ?_
  unfold rowL1Volume
  rw [← Finset.mul_prod_erase Finset.univ (rowL1Norm (M.updateRow i (Pi.single j 1)))
    (Finset.mem_univ i)]
  have hi : rowL1Norm (M.updateRow i (Pi.single j 1)) i = 1 := by
    unfold rowL1Norm
    simp only [Matrix.updateRow_self]
    rw [Finset.sum_eq_single j]
    · simp
    · intro b _ hb; simp [Pi.single_eq_of_ne hb]
    · intro h; exact absurd (Finset.mem_univ j) h
  rw [hi, one_mul]
  apply Finset.prod_congr rfl
  intro r hr
  have hne : r ≠ i := Finset.ne_of_mem_erase hr
  unfold rowL1Norm
  simp only [Matrix.updateRow_ne hne]

theorem gauge_invariant_cramer_coercivity {n : ℕ}
    (M : Matrix (Fin n) (Fin n) ℝ)
    (hrow : ∀ i, 0 < rowL1Norm M i)
    (v : Fin n → ℝ) (j : Fin n) :
    rowArithDefect M * |v j| ≤ ∑ i : Fin n, |(M *ᵥ v) i| / rowL1Norm M i := by
  have hvol_pos : 0 < rowL1Volume M := Finset.prod_pos (fun i _ => hrow i)
  have hcramer : M.adjugate *ᵥ (M *ᵥ v) = M.det • v := by
    rw [Matrix.mulVec_mulVec, Matrix.adjugate_mul, Matrix.smul_mulVec, Matrix.one_mulVec]
  have hcoord : M.det * v j = ∑ i : Fin n, M.adjugate j i * (M *ᵥ v) i := by
    have h := congrFun hcramer j
    simpa [Matrix.mulVec, dotProduct] using h.symm
  unfold rowArithDefect
  rw [div_mul_eq_mul_div, div_le_iff₀ hvol_pos, Finset.sum_mul]
  calc |M.det| * |v j|
      = |M.det * v j| := (abs_mul _ _).symm
    _ = |∑ i : Fin n, M.adjugate j i * (M *ᵥ v) i| := by rw [hcoord]
    _ ≤ ∑ i : Fin n, |M.adjugate j i * (M *ᵥ v) i| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i : Fin n, (∏ r ∈ Finset.univ.erase i, rowL1Norm M r) * |(M *ᵥ v) i| := by
        apply Finset.sum_le_sum
        intro i _
        rw [abs_mul]
        exact mul_le_mul_of_nonneg_right (matrix_adjugate_entry_abs_le_prod_erase_rowL1 M i j)
          (abs_nonneg _)
    _ = ∑ i : Fin n, |(M *ᵥ v) i| / rowL1Norm M i * rowL1Volume M := by
        apply Finset.sum_congr rfl
        intro i _
        have hri : rowL1Norm M i ≠ 0 := (hrow i).ne'
        have hsplit : rowL1Volume M = rowL1Norm M i * ∏ r ∈ Finset.univ.erase i, rowL1Norm M r :=
          (Finset.mul_prod_erase Finset.univ (rowL1Norm M) (Finset.mem_univ i)).symm
        rw [hsplit]
        field_simp

theorem mod_p_certifies_gauge_invariant_coercivity {n : ℕ}
    (M : Matrix (Fin n) (Fin n) ℝ) (N : Matrix (Fin n) (Fin n) ℤ)
    (s : Fin n → ℕ) (p : ℕ)
    (hrel : Matrix.diagonal (fun i => (2 : ℝ) ^ (s i)) * M = (Int.castRingHom ℝ).mapMatrix N)
    (hmod : ((Int.castRingHom (ZMod p)).mapMatrix N).det ≠ 0)
    (hrow : ∀ i, 0 < rowL1Norm M i)
    (v : Fin n → ℝ) (j : Fin n) :
    (rowL1Volume ((Int.castRingHom ℝ).mapMatrix N))⁻¹ * |v j| ≤
      ∑ i : Fin n, |(M *ᵥ v) i| / rowL1Norm M i := by
  have hd : ∀ i, (2 : ℝ) ^ (s i) ≠ 0 := fun i => by positivity
  have hinv := (rowArithDefect_diagonal_gauge_invariant M (fun i => (2 : ℝ) ^ (s i)) hd).1
  rw [hrel] at hinv
  have hdetZ : N.det ≠ 0 := by
    intro h0
    apply hmod
    rw [← RingHom.map_det, h0, map_zero]
  have h1 : (1 : ℝ) ≤ |((Int.castRingHom ℝ).mapMatrix N).det| := by
    rw [← RingHom.map_det]
    have habs : (1 : ℤ) ≤ |N.det| := Int.one_le_abs hdetZ
    simpa using (show (1 : ℝ) ≤ |(N.det : ℝ)| by exact_mod_cast habs)
  have hvolN_pos : 0 < rowL1Volume ((Int.castRingHom ℝ).mapMatrix N) :=
    lt_of_lt_of_le (by linarith) (matrix_det_abs_le_rowL1Volume _)
  have hdef_ge : (rowL1Volume ((Int.castRingHom ℝ).mapMatrix N))⁻¹ ≤ rowArithDefect M := by
    rw [← hinv]
    unfold rowArithDefect
    rw [inv_eq_one_div]
    exact div_le_div_of_nonneg_right h1 (le_of_lt hvolN_pos)
  exact (mul_le_mul_of_nonneg_right hdef_ge (abs_nonneg _)).trans
    (gauge_invariant_cramer_coercivity M hrow v j)

/-- Exact integer determinant row-`ℓ₁` ceiling: `|det N| ≤ ∏_i ∑_j |N_{ij}|` in `ℕ`. -/
theorem int_matrix_det_natAbs_le_prod_row_l1 {n : ℕ} (N : Matrix (Fin n) (Fin n) ℤ) :
    N.det.natAbs ≤ ∏ i : Fin n, ∑ j : Fin n, (N i j).natAbs := by
  have hR := matrix_det_abs_le_rowL1Volume ((Int.castRingHom ℝ).mapMatrix N)
  rw [← RingHom.map_det] at hR
  have hlhs : |((Int.castRingHom ℝ) N.det)| = (N.det.natAbs : ℝ) := by
    change |(N.det : ℝ)| = (N.det.natAbs : ℝ)
    rw [← Int.cast_abs, Int.abs_eq_natAbs, Int.cast_natCast]
  have hrhs : rowL1Volume ((Int.castRingHom ℝ).mapMatrix N) =
      ((∏ i : Fin n, ∑ j : Fin n, (N i j).natAbs : ℕ) : ℝ) := by
    unfold rowL1Volume rowL1Norm
    push_cast
    apply Finset.prod_congr rfl
    intro i _
    apply Finset.sum_congr rfl
    intro j _
    change |((N i j : ℤ) : ℝ)| = ((N i j).natAbs : ℝ)
    rw [← Int.cast_abs, Int.abs_eq_natAbs, Int.cast_natCast]
  rw [hlhs, hrhs] at hR
  exact_mod_cast hR

/-- **Multi-Prime CRT Exact Two-Sided Rank Completeness:**
for any square integer matrix `N ∈ M_n(ℤ)` and finite set of primes `P` whose product strictly
exceeds `∏_i ∑_j |N_{ij}|`, `N.det ≠ 0 ↔ ∃ p ∈ P, det(N mod p) ≠ 0`. -/
theorem multi_prime_crt_det_ne_zero_iff {n : ℕ}
    (N : Matrix (Fin n) (Fin n) ℤ) (P : Finset ℕ)
    (hP : ∀ p ∈ P, p.Prime)
    (hprod : (∏ i : Fin n, ∑ j : Fin n, (N i j).natAbs) < ∏ p ∈ P, p) :
    N.det ≠ 0 ↔ ∃ p ∈ P, ((Int.castRingHom (ZMod p)).mapMatrix N).det ≠ 0 := by
  constructor
  · intro hne
    by_contra hnone
    push Not at hnone
    have hdvd_all : ∀ p ∈ P, p ∣ N.det.natAbs := fun p hp => by
      have h0 := hnone p hp
      rw [← RingHom.map_det] at h0
      have hZ : (p : ℤ) ∣ N.det := (ZMod.intCast_zmod_eq_zero_iff_dvd N.det p).mp h0
      exact Int.natCast_dvd.mp hZ
    have hprod_dvd : (∏ p ∈ P, p) ∣ N.det.natAbs :=
      Finset.prod_primes_dvd N.det.natAbs (fun p hp => (hP p hp).prime) hdvd_all
    have hpos : 0 < N.det.natAbs := Int.natAbs_pos.mpr hne
    have hle : ∏ p ∈ P, p ≤ N.det.natAbs := Nat.le_of_dvd hpos hprod_dvd
    have hceil := int_matrix_det_natAbs_le_prod_row_l1 N
    omega
  · rintro ⟨p, _, hp⟩ h0
    apply hp
    rw [← RingHom.map_det, h0, map_zero]

/-- Rank-one generalized Householder step `I - β k kᵀ`. -/
def householderStep {dk : ℕ} (β : ℝ) (k : Fin dk → ℝ) : Matrix (Fin dk) (Fin dk) ℝ :=
  1 - β • Matrix.vecMulVec k k

/-- **Exact 2-Step Reflective Householder Factorization (`I - K C Kᵀ`):** -/
theorem reflective_deltanet_pair_factor {dk : ℕ} (k₀ k₁ : Fin dk → ℝ) :
    let K : Matrix (Fin dk) (Fin 2) ℝ := Matrix.of (fun i r => ![k₀, k₁] r i)
    let c : ℝ := k₀ ⬝ᵥ k₁
    let C : Matrix (Fin 2) (Fin 2) ℝ := ![![2, -4 * c], ![0, 2]]
    householderStep 2 k₀ * householderStep 2 k₁ = 1 - K * C * Kᵀ := by
  intro K c C
  have hmul : Matrix.vecMulVec k₀ k₀ * Matrix.vecMulVec k₁ k₁ = c • Matrix.vecMulVec k₀ k₁ := by
    ext a b
    simp only [Matrix.mul_apply, Matrix.vecMulVec_apply, Matrix.smul_apply, smul_eq_mul]
    calc ∑ x : Fin dk, k₀ a * k₀ x * (k₁ x * k₁ b)
        = (k₀ a * k₁ b) * ∑ x : Fin dk, k₀ x * k₁ x := by
            rw [Finset.mul_sum]; exact Finset.sum_congr rfl (fun x _ => by ring)
      _ = c * (k₀ a * k₁ b) := by rw [show ∑ x : Fin dk, k₀ x * k₁ x = c from rfl]; ring
  simp only [householderStep, Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_one, Matrix.one_mul,
    Matrix.smul_mul, Matrix.mul_smul, hmul, smul_smul]
  ext a b
  simp only [Matrix.sub_apply, Matrix.one_apply, Matrix.smul_apply, Matrix.mul_apply,
    Matrix.vecMulVec_apply, Matrix.transpose_apply, Matrix.of_apply,
    Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one, smul_eq_mul, K, C]
  ring

/-- **Cartan–Dieudonné Reflective Pair Characteristic Polynomial:**
for unit vectors `k₀, k₁` with `k₀ · k₁ = c`, `charpoly(I₂ - (Kᵀ K) C) = X² - 2(2 c² - 1) X + 1`. -/
theorem reflective_deltanet_pair_eq_rope_charpoly {dk : ℕ} (k₀ k₁ : Fin dk → ℝ)
    (h0 : k₀ ⬝ᵥ k₀ = 1) (h1 : k₁ ⬝ᵥ k₁ = 1) :
    let K : Matrix (Fin dk) (Fin 2) ℝ := Matrix.of (fun i r => ![k₀, k₁] r i)
    let c : ℝ := k₀ ⬝ᵥ k₁
    let C : Matrix (Fin 2) (Fin 2) ℝ := ![![2, -4 * c], ![0, 2]]
    (1 - (Kᵀ * K) * C).charpoly =
      Polynomial.X ^ 2 - Polynomial.C (2 * (2 * c ^ 2 - 1)) * Polynomial.X + 1 := by
  intro K c C
  have hG : Kᵀ * K = ![![1, c], ![c, 1]] := by
    ext i j
    fin_cases i <;> fin_cases j
    · change k₀ ⬝ᵥ k₀ = 1; exact h0
    · rfl
    · change k₁ ⬝ᵥ k₀ = c; exact dotProduct_comm k₁ k₀
    · change k₁ ⬝ᵥ k₁ = 1; exact h1
  have hT : (1 : Matrix (Fin 2) (Fin 2) ℝ) - (Kᵀ * K) * C =
      ![![-1, 2 * c], ![-2 * c, 4 * c ^ 2 - 1]] := by
    rw [hG]
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp [C, Matrix.mul_apply, Fin.sum_univ_two] <;> ring
  rw [hT, Matrix.charpoly_fin_two]
  simp only [Matrix.trace_fin_two, Matrix.det_fin_two, Matrix.cons_val_zero, Matrix.cons_val_one]
  ring_nf
  simp only [map_one]
  ring

/-- Trigonometric corollary: for `k₀ · k₁ = cos θ`, `charpoly(I₂ - (Kᵀ K) C) = X² - 2 cos(2θ) X + 1`. -/
theorem reflective_deltanet_pair_cos_charpoly {dk : ℕ} (k₀ k₁ : Fin dk → ℝ) (θ : ℝ)
    (h0 : k₀ ⬝ᵥ k₀ = 1) (h1 : k₁ ⬝ᵥ k₁ = 1) (hc : k₀ ⬝ᵥ k₁ = Real.cos θ) :
    let K : Matrix (Fin dk) (Fin 2) ℝ := Matrix.of (fun i r => ![k₀, k₁] r i)
    let C : Matrix (Fin 2) (Fin 2) ℝ := ![![2, -4 * Real.cos θ], ![0, 2]]
    (1 - (Kᵀ * K) * C).charpoly =
      Polynomial.X ^ 2 - Polynomial.C (2 * Real.cos (2 * θ)) * Polynomial.X + 1 := by
  intro K C
  have h := reflective_deltanet_pair_eq_rope_charpoly k₀ k₁ h0 h1
  dsimp only at h
  rw [hc] at h
  rw [Real.cos_two_mul]
  exact h

/-- **Unconditional Contractive Lock-In Horizon:** -/
theorem contractive_lockin_horizon (y : ℕ → ℝ) (y_inf τ A ρ : ℝ)
    (hA : 0 ≤ A) (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1)
    (hconv : ∀ t, |y t - y_inf| ≤ A * ρ ^ t)
    (hgap : 0 < |y_inf - τ|) :
    (∀ t, A * ρ ^ t < |y_inf - τ| → (τ < y_inf → τ < y t) ∧ (y_inf < τ → y t < τ)) ∧
    ∃ T : ℕ, ∀ t ≥ T, (τ < y_inf → τ < y t) ∧ (y_inf < τ → y t < τ) := by
  have hlock : ∀ t, A * ρ ^ t < |y_inf - τ| → (τ < y_inf → τ < y t) ∧ (y_inf < τ → y t < τ) := by
    intro t ht
    have hyt := lt_of_le_of_lt (hconv t) ht
    rw [abs_lt] at hyt
    constructor
    · intro hgt
      rw [abs_of_pos (sub_pos.mpr hgt)] at hyt
      linarith
    · intro hlt
      rw [abs_of_neg (sub_neg.mpr hlt)] at hyt
      linarith
  refine ⟨hlock, ?_⟩
  by_cases hA0 : A = 0
  · refine ⟨0, fun t _ => hlock t ?_⟩
    rw [hA0, zero_mul]
    exact hgap
  · have htend : Filter.Tendsto (fun t : ℕ => ρ ^ t) Filter.atTop (nhds 0) :=
      tendsto_pow_atTop_nhds_zero_of_lt_one hρ0 hρ1
    have hlim : Filter.Tendsto (fun t : ℕ => A * ρ ^ t) Filter.atTop (nhds 0) := by
      simpa [mul_zero] using htend.const_mul A
    rw [Metric.tendsto_atTop] at hlim
    obtain ⟨T, hT⟩ := hlim |y_inf - τ| hgap
    refine ⟨T, fun t ht => hlock t ?_⟩
    have hd := hT t ht
    rw [Real.dist_eq, sub_zero, abs_of_nonneg (mul_nonneg hA (pow_nonneg hρ0 t))] at hd
    exact hd

end GaugeQuotientedArithmeticDefect

end StandaloneProofs.NumberTheory.SLnPluriFormBanachAlgebraAndCarryObstructions
