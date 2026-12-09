import Mathlib

/-!
# Linear-Recurrence Skolem–Positivity Annihilators, Oscillating Escape-Time Brackets, Dyadic `S`-Unit / Ridout Collapse, Low-Rank Householder Recurrences & Fermat-Prime Modular Coercivity

Self-contained Lean 4 formalization (`import Mathlib` only, `0 sorry`, standard axioms
`{Classical.choice, Quot.sound, propext}`) uniting unconditional linear-algebra, shift-operator,
dyadic height, and modular-coercivity theorems with conditional Diophantine bridges:

1. **Part I — Damped-Rotation / Rotary Linear Recurrences, Separable Rational Rotations & Conditional Skolem–Positivity:**
   - `dampedRot2_cayley_hamilton` and `dampedRot2_second_order_recurrence`: exact order-2 linear
     recurrence `y(k + 2) = 2 r cos θ · y(k + 1) - r² · y(k)` for every scalar readout of a `2×2`
     damped rotation.
   - `rope_fourier_plane_recurrence` and `ropeLagPenalty_single_plane_recurrence`: unimodular
     order-2 and order-3 linear recurrences for single-plane rotary Fourier logits and half-angle
     lag penalties.
   - `intMat2_cayley_hamilton`, `intSSM2_satisfies_recurrence`, and
     `intRotSSM2_charpoly_separable_and_coeff0_ne_zero`: every `2×2` integer state-space block
     (and scaled rational-angle rotation `![![u, -v], ![v, u]]` with `v ≠ 0`) obeys an order-2
     integer recurrence whose characteristic polynomial `X² - 2 u X + (u² + v²)` is separable over
     `ℚ` with nonzero constant term.
   - Conditional finite-horizon equivalences under `SkolemFiniteHorizon` and `PositivityFiniteHorizon`
     (`intSSM2_tie_iff_bounded_of_skolem`, `intRotSSM2_infinite_margin_iff_finite_prefix`).

2. **Part II — Shift-Operator Polynomial Annihilator Algebra, Arbitrary-`m`-Plane Rotary Recurrences & Unconditional Oscillating Escape-Time Brackets:**
   - `evalShift`, `evalShift_mul`, `evalShift_zero_of_dvd`,
     `evalShift_monic_eq_zero_iff_recurrence`, and `intRecurrenceCharPoly_of_monic`: exact ring
     homomorphism from polynomials to forward-shift operators and exact correspondence with integer
     linear recurrences.
   - `multiplane_rope_fourier_annihilated`, `multiplane_ropeLagPenalty_annihilated`,
     `intRotQuad_map_irreducible`, `multiplane_intRotQuad_prod_properties`, and
     `multiplane_intRot_infinite_margin_iff_finite_prefix`: arbitrary-`m`-plane annihilators of
     degree `2m` / `2m + 1`, irreducibility and pairwise coprimality of distinct rational rotation
     factors over `ℚ`, and conditional finite-prefix positivity equivalence.
   - `trig_linear_abs_le_sqrt_sum_sq`, `rope_fourier_abs_le_amplitude_sum`,
     `oscillating_secular_escape_bracket`, and `oscillating_secular_guaranteed_crossing`:
     unconditional safe-horizon, permanent-lockout, and constructive crossing bounds for
     oscillating-plus-secular margins `m(k) = a - b k + osc(k)`.

3. **Part III — Dyadic `S`-Unit / Ridout Exponent Halving, Quantization Sum-Product Escapes, 4-Term Cancellation & Algebraic Decision Curves:**
   - `dyadic_two_adic_norm_product`, `dyadic_ridout_halves_exponent`, `nearest_dyadic_upper_bound`,
     and `apexRadius_root_of_intPoly`: exact `2`-adic product `‖x‖₂ · ‖2^k‖₂ = 2^{-k}`, conditional
     Ridout exponent halving `2 + ε → 1 + ε` at `S = {2}` with sharp nearest-dyadic converse
     `|α - x / 2^k| ≤ 2^{-k - 1}`, and quadratic integer-polynomial root reduction for hyperboloid
     apex radii.
   - `arithmetic_grid_small_sumset`, `geometric_grid_small_prodset`,
     `quantization_alphabet_escape_of_sum_product`, and
     `quantization_alphabet_forced_escape_of_erdosSzemeredi`: sumset vs. productset grid witnesses
     and conditional out-of-alphabet escape lower bounds `|A|^{2 - ε} - |A|`.
   - `four_term_rational_cancellation_height_ceiling`, `dyadic_logHeight₁_ge_bits`,
     `mordell_plane_curve_dyadic_precision_ceiling`, `quadric_steering_canonical_pos_iff`,
     `quadric_steering_genus_trichotomy`, and `dyadic_proj_height_ge_bits`: unconditional dyadic
     Weil height lower bounds `k log 2 ≤ h(x)` (affine and projective), quadric complete-intersection
     genus trichotomy `g = 0 → 1 → ≥ 5`, and conditional bit-width ceilings.
   - `dyadic_sunit_two_adic_product`, `sunit_cancellation_forms_linearIndependent`, and
     `dyadic_sunit_cancellation_forces_hyperplane`: `r`-wall dyadic `S`-unit product formula,
     cancellation-frame linear independence, and conditional low-height hyperplane collapse.

4. **Part IV — Arbitrary-Period `P`-Step Low-Rank Householder Recurrences, Fermat-Prime (`65537`) Modular Coercivity, Conditional `abc` Dyadic Power Walls & Polynomial-Value Rigidity:**
   - `deltaProj_sq_identity`, `deltaMemMatrixUpdate_two_step_identity`,
     `ungated_deltaNet_order2_recurrence`, `gated_deltaNet_order3_annihilated`,
     `cubic_distinct_nonzero_roots_separable`, `lowRank_intertwine_step`,
     `lowRank_intertwine_aeval`, `lowRank_charpoly_annihilates_transpose`,
     `householderPrefix_exists_factor`, `periodic_ungated_deltaNet_order_P_plus_1`, and
     `periodic_gated_deltaNet_order_P_plus_2`: dimension-independent order-`(P + 1)` / `(P + 2)`
     annihilation of arbitrary-period `P`-step rank-one Householder matrix updates via the `P × P`
     Gram–Schur characteristic polynomial.
   - `dyadic_matrix_det_abs_floor_of_mod_p`, `fermat_prime_65537_odd_prime`,
     `attention_modular_rank_65537_certifies_det_floor`, `dyadic_rowScaled_det_abs_floor_of_mod_p`,
     `matrix_det_abs_le_factorial_mul_pow`, `matrix_adjugate_entry_abs_le`, and
     `mod_p_certifies_dyadic_coercivity`: unconditional modular nonsingularity, heterogeneous
     row-scaled determinant floor `2^{-∑ s_i} ≤ |det M|`, Leibniz cofactor bounds, and
     preconditioner-free real `ℓ∞` coercivity certified directly from `det(N mod p) ≠ 0`.
   - `naturalRadical_dyadic_pow_le`, `dyadic_sum_perfect_power_ceiling_of_abc`,
     `dyadic_sum_square_rmsnorm_gap_ceiling_of_abc`, `gramEnergyPoly_bddBelow`,
     `gram_energy_integer_values_landau_sparse_of_fewValues`, and
     `activation_wedge_no_nonquadratic_or_irrational_packing_of_sectors`.

## Prior Art & Attribution
- **Classical Diophantine Foundations:** T. Skolem (1934), *Ein Verfahren zur Behandlung gewisser
  exponentialer Gleichungen*; K. Mahler (1935), *Eine arithmetische Eigenschaft der
  Taylor-Koeffizienten rationaler Funktionen*, Proc. Kon. Nederl. Akad. Wet. 38; C. Lech (1953),
  *A note on recurring series*, Ark. Mat. 2(5), 417–421; D. Ridout (1957), *The $p$-adic
  generalization of the Thue–Siegel–Roth theorem*, Mathematika 4; W. M. Schmidt (1972), *Norm form
  equations*, Ann. Math. 96; H. P. Schlickewei (1977) on the $p$-adic Subspace Theorem; P. Erdős &
  E. Szemerédi (1983), *On sums and products of integers*; R. Fueter & G. Pólya (1923), *Rationale
  Abzählung der Gitterpunkte*, Vierteljahrsschr. Naturforsch. Ges. Zürich 68, 380–386; D. Masser
  (1985) and J. Oesterlé (1988), *Séminaire Bourbaki* Exp. 694.
  Provenance: **Mechanization of Known Theorem** (classical algebraic/number-theoretic ingredients).
- **Interface Attribution (Levent Alpöge):** The conditional Diophantine corollaries explicitly
  accept formal hypotheses modeled on **Levent Alpöge's** public Lean 4 archive
  `statements_only.tar.gz` (`SkolemProblem`, `EffectiveRidout`, `EffectiveSubspace`,
  `EffectiveMordell`, `AbcInequalityRationals`, `ErdosSzemeredi`, `FourTermEquation`,
  `PolynomialValues`, December 7, 2026).
  Provenance: **Conditional Reduction / Cross-Domain Bridge**.
- **Unconditional Linear-Algebra, Shift-Operator, Escape-Bracket & Modular-Coercivity Core:**
  Dimension-independent `P`-step rank-one Householder Gram–Schur recurrence collapse, oscillating
  secular escape-time bracket, dyadic Weil height bit-width floors, row-scaled modular determinant
  floors, and preconditioner-free mod-`p` (`p = 65537`) real coercivity certification.
  Provenance: **Exact Sharpening / Boundary Counterexample**.

## Scope & Non-Claims
- All linear-recurrence extractions, shift-operator annihilators, oscillating escape-time brackets,
  dyadic `2`-adic product and Weil height lower bounds, quadric complete-intersection genus
  formulas, `P`-step Householder Gram–Schur collapses, modular determinant floors, and real
  coercivity bounds are **unconditional** theorems.
- Every Diophantine finiteness or height-ceiling corollary (Skolem/Positivity horizon bounds,
  dyadic Ridout margins, `EffectiveSubspace` hyperplane collapse, `EffectiveMordell` precision
  ceilings, `ErdosSzemeredi` alphabet-escape bounds, `FourTermEquation` height ceilings, `abc`
  dyadic square-root gap ceilings, and `PolynomialValues` sparsity/sector rigidity) is strictly
  **conditional** on an explicit external `Prop` hypothesis.
- **No unconditional proof of Frey's degree conjecture, the `abc` conjecture over `ℚ`, the
  Skolem/Positivity problem, Effective Ridout, Effective Subspace, Effective Mordell,
  Erdős–Szemerédi, or `PolynomialValues` is claimed or proved here.**
-/

set_option autoImplicit false

namespace StandaloneProofs.NumberTheory.LinearRecurrenceSkolemDiophantineAndDyadicRidout

open scoped BigOperators Matrix Pointwise
open Finset Matrix Polynomial

/-! ## Part I — Damped-Rotation / Rotary Linear Recurrences & Conditional Skolem–Positivity -/

section SSMRoPESkolemBridge

/-- Standard `2 × 2` planar rotation matrix `R(θ)`. -/
noncomputable def rot2 (θ : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![Real.cos θ, -Real.sin θ; Real.sin θ, Real.cos θ]

/-- `2 × 2` damped planar rotation transition block `A(r, θ) = r • rot2 θ`. -/
noncomputable def dampedRot2 (r θ : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  r • rot2 θ

/-- Squared Euclidean norm of the 2-D rotary plane `a` of `q : Fin m × Fin 2 → ℝ`. -/
def planeNormSq {m : ℕ} (q : Fin m × Fin 2 → ℝ) (a : Fin m) : ℝ :=
  (q (a, 0)) ^ 2 + (q (a, 1)) ^ 2

/-- Half-angle rotary self-dot lag penalty at relative offset `τ : ℤ`:
`2 * ∑ a, sin(τ * ω_a / 2)² * (q_{a,0}² + q_{a,1}²)`. -/
noncomputable def ropeLagPenalty {m : ℕ} (ω : Fin m → ℝ) (q : Fin m × Fin 2 → ℝ) (τ : ℤ) : ℝ :=
  2 * ∑ a : Fin m, (Real.sin ((τ : ℝ) * ω a / 2)) ^ 2 * planeNormSq q a

/-- Exact `2 × 2` Cayley–Hamilton matrix identity for `dampedRot2 r θ`:
`A² = (2 r cos θ) • A - r² • I`. -/
theorem dampedRot2_cayley_hamilton (r θ : ℝ) :
    (dampedRot2 r θ) ^ 2 = (2 * r * Real.cos θ) • dampedRot2 r θ - (r ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ) := by
  ext i j
  have htrig : Real.cos θ ^ 2 + Real.sin θ ^ 2 = 1 := Real.cos_sq_add_sin_sq θ
  fin_cases i <;> fin_cases j <;>
    simp [pow_two, dampedRot2, rot2, Matrix.mul_apply, Fin.sum_univ_two] <;>
    nlinarith [htrig]

/-- **Exact Order-2 Linear Recurrence of `dampedRot2 r θ` Readouts:**
for every decay `r`, angle `θ`, initial state `x0`, readout `c`, and lag `k : ℕ`,
`y(k + 2) = (2 r cos θ) y(k + 1) - r² y(k)`. -/
theorem dampedRot2_second_order_recurrence (r θ : ℝ) (x0 c : Fin 2 → ℝ) (k : ℕ) :
    c ⬝ᵥ (((dampedRot2 r θ) ^ (k + 2)).mulVec x0) =
      (2 * r * Real.cos θ) * (c ⬝ᵥ (((dampedRot2 r θ) ^ (k + 1)).mulVec x0)) -
        r ^ 2 * (c ⬝ᵥ (((dampedRot2 r θ) ^ k).mulVec x0)) := by
  have hpow : (dampedRot2 r θ) ^ (k + 2) =
      (2 * r * Real.cos θ) • (dampedRot2 r θ) ^ (k + 1) - (r ^ 2) • (dampedRot2 r θ) ^ k := by
    calc (dampedRot2 r θ) ^ (k + 2)
        = (dampedRot2 r θ) ^ 2 * (dampedRot2 r θ) ^ k := by rw [add_comm, pow_add]
      _ = ((2 * r * Real.cos θ) • dampedRot2 r θ - (r ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) *
            (dampedRot2 r θ) ^ k := by rw [dampedRot2_cayley_hamilton]
      _ = (2 * r * Real.cos θ) • (dampedRot2 r θ * (dampedRot2 r θ) ^ k) -
            (r ^ 2) • (1 * (dampedRot2 r θ) ^ k) := by
          rw [sub_mul, Matrix.smul_mul, Matrix.smul_mul]
      _ = (2 * r * Real.cos θ) • (dampedRot2 r θ) ^ (k + 1) - (r ^ 2) • (dampedRot2 r θ) ^ k := by
          rw [← pow_succ', Matrix.one_mul]
  rw [hpow, Matrix.sub_mulVec, Matrix.smul_mulVec, Matrix.smul_mulVec,
    dotProduct_sub, dotProduct_smul, dotProduct_smul, smul_eq_mul, smul_eq_mul]

/-- **Exact Unimodular Linear Recurrence of a Single Rotary Fourier Plane:**
every single rotary plane `A cos(k ω) + B sin(k ω)` satisfies
`s(k + 2) = 2 cos(ω) s(k + 1) - s(k)`. -/
theorem rope_fourier_plane_recurrence (A B ω : ℝ) (k : ℕ) :
    (A * Real.cos (((k + 2 : ℕ) : ℝ) * ω) + B * Real.sin (((k + 2 : ℕ) : ℝ) * ω)) =
      (2 * Real.cos ω) * (A * Real.cos (((k + 1 : ℕ) : ℝ) * ω) + B * Real.sin (((k + 1 : ℕ) : ℝ) * ω)) -
        (A * Real.cos ((k : ℝ) * ω) + B * Real.sin ((k : ℝ) * ω)) := by
  have hc2 : Real.cos (((k + 2 : ℕ) : ℝ) * ω) =
      Real.cos (((k + 1 : ℕ) : ℝ) * ω) * Real.cos ω - Real.sin (((k + 1 : ℕ) : ℝ) * ω) * Real.sin ω := by
    have harg : (((k + 2 : ℕ) : ℝ) * ω) = (((k + 1 : ℕ) : ℝ) * ω) + ω := by push_cast; ring
    rw [harg, Real.cos_add]
  have hs2 : Real.sin (((k + 2 : ℕ) : ℝ) * ω) =
      Real.sin (((k + 1 : ℕ) : ℝ) * ω) * Real.cos ω + Real.cos (((k + 1 : ℕ) : ℝ) * ω) * Real.sin ω := by
    have harg : (((k + 2 : ℕ) : ℝ) * ω) = (((k + 1 : ℕ) : ℝ) * ω) + ω := by push_cast; ring
    rw [harg, Real.sin_add]
  have hc0 : Real.cos ((k : ℝ) * ω) =
      Real.cos (((k + 1 : ℕ) : ℝ) * ω) * Real.cos ω + Real.sin (((k + 1 : ℕ) : ℝ) * ω) * Real.sin ω := by
    have harg : ((k : ℝ) * ω) = (((k + 1 : ℕ) : ℝ) * ω) - ω := by push_cast; ring
    rw [harg, Real.cos_sub]
  have hs0 : Real.sin ((k : ℝ) * ω) =
      Real.sin (((k + 1 : ℕ) : ℝ) * ω) * Real.cos ω - Real.cos (((k + 1 : ℕ) : ℝ) * ω) * Real.sin ω := by
    have harg : ((k : ℝ) * ω) = (((k + 1 : ℕ) : ℝ) * ω) - ω := by push_cast; ring
    rw [harg, Real.sin_sub]
  rw [hc2, hs2, hc0, hs0]
  ring

/-- **Single-Plane Half-Angle Rotary Lag Penalty Order-3 Homogeneous Recurrence:**
the half-angle rotary lag penalty `δ(k) = 2 sin²(k ω / 2) · ‖q‖²` obeys an exact order-3
constant-coefficient linear recurrence in integer lag `k : ℕ`. -/
theorem ropeLagPenalty_single_plane_recurrence (ω : Fin 1 → ℝ) (q : Fin 1 × Fin 2 → ℝ) (k : ℕ) :
    ropeLagPenalty ω q ((k + 3 : ℕ) : ℤ) =
      (2 * Real.cos (ω 0) + 1) * ropeLagPenalty ω q ((k + 2 : ℕ) : ℤ) -
        (2 * Real.cos (ω 0) + 1) * ropeLagPenalty ω q ((k + 1 : ℕ) : ℤ) +
          ropeLagPenalty ω q (k : ℤ) := by
  have hpen : ∀ m : ℕ, ropeLagPenalty ω q (m : ℤ) =
      planeNormSq q 0 * (1 - Real.cos ((m : ℝ) * ω 0)) := by
    intro m
    unfold ropeLagPenalty
    rw [Fin.sum_univ_one]
    have hcos : Real.cos ((m : ℝ) * ω 0) = 1 - 2 * (Real.sin ((m : ℝ) * ω 0 / 2)) ^ 2 := by
      have h1 : Real.cos ((m : ℝ) * ω 0) = Real.cos (2 * ((m : ℝ) * ω 0 / 2)) := by ring_nf
      rw [h1, Real.cos_two_mul]
      linarith [Real.sin_sq_add_cos_sq ((m : ℝ) * ω 0 / 2)]
    simp only [Int.cast_natCast]
    rw [hcos]
    ring
  rw [hpen (k + 3), hpen (k + 2), hpen (k + 1), hpen k]
  have hr1 := rope_fourier_plane_recurrence 1 0 (ω 0) (k + 1)
  have hr0 := rope_fourier_plane_recurrence 1 0 (ω 0) k
  simp only [one_mul, zero_mul, add_zero] at hr1 hr0
  have hcast3 : (((k + 3 : ℕ) : ℝ) * ω 0) = (((k + 1 + 2 : ℕ) : ℝ) * ω 0) := by push_cast; ring
  have hcast2 : (((k + 2 : ℕ) : ℝ) * ω 0) = (((k + 1 + 1 : ℕ) : ℝ) * ω 0) := by push_cast; ring
  rw [hcast3, hr1]
  rw [← hcast2, hr0]
  ring

/-- Integer linear-recurrence predicate matching `SkolemProblem.IsLinearRecurrence`. -/
def IsIntLinearRecurrence {k : ℕ} (a : Fin k → ℤ) (u : ℕ → ℤ) : Prop :=
  ∀ m : ℕ, u (m + k) = ∑ i : Fin k, a i * u (m + i.val)

/-- Characteristic polynomial matching `SkolemProblem.recurrenceCharPoly`. -/
noncomputable def intRecurrenceCharPoly {k : ℕ} (a : Fin k → ℤ) : Polynomial ℚ :=
  Polynomial.X ^ k - ∑ i : Fin k, Polynomial.C (a i : ℚ) * Polynomial.X ^ (i : ℕ)

/-- Simple-recurrence predicate matching `SkolemProblem.IsSimpleRecurrence`. -/
def IsSimpleIntRecurrence (k H : ℕ) (a : Fin k → ℤ) (u : ℕ → ℤ) : Prop :=
  IsIntLinearRecurrence a u ∧
    (intRecurrenceCharPoly a).Separable ∧
    (intRecurrenceCharPoly a).coeff 0 ≠ 0 ∧
    (∀ i, |a i| ≤ H) ∧
    (∀ i < k, |u i| ≤ H)

/-- Skolem finite-horizon interface matching `SkolemProblem.SkolemBound`. -/
def SkolemFiniteHorizon (B : ℕ → ℕ → ℕ) : Prop :=
  ∀ (k M : ℕ) (a : Fin k → ℤ) (u : ℕ → ℤ),
    IsIntLinearRecurrence a u →
    (∀ i, |a i| ≤ M) →
    (∀ i < k, |u i| ≤ M) →
    (∃ m, u m = 0) → ∃ m ≤ B k M, u m = 0

/-- Positivity finite-prefix interface matching `SkolemProblem.PositivityFiniteWith`. -/
def PositivityFiniteHorizon (N : ℕ → ℕ → ℕ) : Prop :=
  ∀ (k H : ℕ) (a : Fin k → ℤ) (u : ℕ → ℤ),
    IsSimpleIntRecurrence k H a u →
    (∀ m ≤ N k H, 0 ≤ u m) → ∀ m, 0 ≤ u m

/-- Exact `2 × 2` integer Cayley–Hamilton identity: `M² = tr(M) • M - det(M) • I`. -/
theorem intMat2_cayley_hamilton (M : Matrix (Fin 2) (Fin 2) ℤ) :
    M ^ 2 = M.trace • M - M.det • (1 : Matrix (Fin 2) (Fin 2) ℤ) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp only [pow_two, Matrix.sub_apply, Matrix.smul_apply, smul_eq_mul, Matrix.mul_apply,
      Matrix.trace, Matrix.diag, Matrix.det_fin_two, Matrix.one_apply, Fin.sum_univ_two,
      Fin.isValue, Fin.zero_eta, Fin.mk_one, ↓reduceIte,
      show (0 : Fin 2) ≠ 1 by decide, show (1 : Fin 2) ≠ 0 by decide] <;>
    ring

/-- **Integer `2 × 2` Linear Recurrence Extraction:**
for any integer transition matrix `M`, initial state `x0`, and readout `c`,
`y(m) = c ⬝ᵥ (M^m *ᵥ x0)` satisfies `IsIntLinearRecurrence ![-M.det, M.trace] y`. -/
theorem intSSM2_satisfies_recurrence (M : Matrix (Fin 2) (Fin 2) ℤ) (x0 c : Fin 2 → ℤ) :
    IsIntLinearRecurrence ![-M.det, M.trace] (fun m => c ⬝ᵥ ((M ^ m).mulVec x0)) := by
  intro m
  dsimp only
  change c ⬝ᵥ ((M ^ (m + 2)).mulVec x0) = _
  have hpow : M ^ (m + 2) = M.trace • M ^ (m + 1) - M.det • M ^ m := by
    calc M ^ (m + 2) = M ^ 2 * M ^ m := by rw [add_comm, pow_add]
      _ = (M.trace • M - M.det • (1 : Matrix (Fin 2) (Fin 2) ℤ)) * M ^ m := by
            rw [intMat2_cayley_hamilton]
      _ = M.trace • (M * M ^ m) - M.det • (1 * M ^ m) := by
            rw [sub_mul, Matrix.smul_mul, Matrix.smul_mul]
      _ = M.trace • M ^ (m + 1) - M.det • M ^ m := by
            rw [← pow_succ', Matrix.one_mul]
  rw [hpow, Matrix.sub_mulVec, Matrix.smul_mulVec, Matrix.smul_mulVec,
    dotProduct_sub, dotProduct_smul, dotProduct_smul, smul_eq_mul, smul_eq_mul]
  rw [Fin.sum_univ_two]
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Fin.val_zero, Fin.val_one, add_zero]
  ring

/-- Scaled integer rotation-damping block `![![u, -v], ![v, u]]` representing a rational-angle
rotation after clearing denominators. -/
def intRotSSM2 (u v : ℤ) : Matrix (Fin 2) (Fin 2) ℤ :=
  !![u, -v; v, u]

/-- **Separability & Non-Degeneracy of Non-Trivial Rational-Angle Rotation Blocks:**
whenever `v ≠ 0`, the characteristic polynomial `X² - 2 u X + (u² + v²)` of `intRotSSM2 u v`
is separable over `ℚ` (via an explicit Bézout identity) with nonzero constant term `u² + v² > 0`. -/
theorem intRotSSM2_charpoly_separable_and_coeff0_ne_zero (u v : ℤ) (hv : v ≠ 0) :
    let a : Fin 2 → ℤ := ![-(intRotSSM2 u v).det, (intRotSSM2 u v).trace]
    (intRecurrenceCharPoly a).Separable ∧ (intRecurrenceCharPoly a).coeff 0 ≠ 0 := by
  intro a
  have hdet : (intRotSSM2 u v).det = u ^ 2 + v ^ 2 := by
    simp [intRotSSM2, Matrix.det_fin_two]; ring
  have htr : (intRotSSM2 u v).trace = 2 * u := by
    simp [intRotSSM2, Matrix.trace, Fin.sum_univ_two]; ring
  have hP : intRecurrenceCharPoly a =
      Polynomial.X ^ 2 - Polynomial.C (2 * (u : ℚ)) * Polynomial.X +
        Polynomial.C ((u : ℚ) ^ 2 + (v : ℚ) ^ 2) := by
    unfold intRecurrenceCharPoly
    rw [Fin.sum_univ_two]
    simp only [a, Matrix.cons_val_zero, Matrix.cons_val_one, hdet, htr,
      Fin.val_zero, Fin.val_one, pow_zero, mul_one, pow_one]
    push_cast
    rw [show Polynomial.C (-((u : ℚ) ^ 2 + (v : ℚ) ^ 2)) = -Polynomial.C ((u : ℚ) ^ 2 + (v : ℚ) ^ 2)
      from map_neg _ _]
    ring
  have hvq : (v : ℚ) ≠ 0 := by exact_mod_cast hv
  have hv2 : (v : ℚ) ^ 2 ≠ 0 := pow_ne_zero 2 hvq
  constructor
  · rw [hP]
    rw [Polynomial.Separable]
    refine ⟨Polynomial.C (((v : ℚ) ^ 2)⁻¹),
      -Polynomial.C ((2 * (v : ℚ) ^ 2)⁻¹) * (Polynomial.X - Polynomial.C (u : ℚ)), ?_⟩
    have hderiv : Polynomial.derivative
        (Polynomial.X ^ 2 - Polynomial.C (2 * (u : ℚ)) * Polynomial.X +
          Polynomial.C ((u : ℚ) ^ 2 + (v : ℚ) ^ 2)) =
        Polynomial.C (2 : ℚ) * Polynomial.X - Polynomial.C (2 * (u : ℚ)) := by
      simp [Polynomial.derivative_add, Polynomial.derivative_sub, Polynomial.derivative_pow]
    rw [hderiv]
    have h1 : (Polynomial.C (2 : ℚ) * Polynomial.X - Polynomial.C (2 * (u : ℚ))) =
        Polynomial.C (2 : ℚ) * (Polynomial.X - Polynomial.C (u : ℚ)) := by
      rw [mul_sub, ← Polynomial.C_mul]
    rw [h1]
    have h2 : -Polynomial.C ((2 * (v : ℚ) ^ 2)⁻¹) * (Polynomial.X - Polynomial.C (u : ℚ)) *
        (Polynomial.C (2 : ℚ) * (Polynomial.X - Polynomial.C (u : ℚ))) =
        -Polynomial.C (((v : ℚ) ^ 2)⁻¹) * (Polynomial.X - Polynomial.C (u : ℚ)) ^ 2 := by
      have hc : -Polynomial.C ((2 * (v : ℚ) ^ 2)⁻¹) * Polynomial.C (2 : ℚ) =
          -Polynomial.C (((v : ℚ) ^ 2)⁻¹) := by
        rw [neg_mul, ← Polynomial.C_mul]
        congr 1
        field_simp
      calc -Polynomial.C ((2 * (v : ℚ) ^ 2)⁻¹) * (Polynomial.X - Polynomial.C (u : ℚ)) *
            (Polynomial.C (2 : ℚ) * (Polynomial.X - Polynomial.C (u : ℚ)))
          = (-Polynomial.C ((2 * (v : ℚ) ^ 2)⁻¹) * Polynomial.C (2 : ℚ)) *
              (Polynomial.X - Polynomial.C (u : ℚ)) ^ 2 := by ring
        _ = -Polynomial.C (((v : ℚ) ^ 2)⁻¹) * (Polynomial.X - Polynomial.C (u : ℚ)) ^ 2 := by
              rw [hc]
    rw [h2]
    have h3 : (Polynomial.X ^ 2 - Polynomial.C (2 * (u : ℚ)) * Polynomial.X +
        Polynomial.C ((u : ℚ) ^ 2 + (v : ℚ) ^ 2)) - (Polynomial.X - Polynomial.C (u : ℚ)) ^ 2 =
        Polynomial.C ((v : ℚ) ^ 2) := by
      have hsq : (Polynomial.X - Polynomial.C (u : ℚ)) ^ 2 =
          Polynomial.X ^ 2 - Polynomial.C (2 * (u : ℚ)) * Polynomial.X +
            Polynomial.C ((u : ℚ) ^ 2) := by
        rw [sub_sq, ← Polynomial.C_pow]
        have h2u : Polynomial.C (2 * (u : ℚ)) = 2 * Polynomial.C (u : ℚ) := by
          rw [Polynomial.C_mul, map_ofNat]
        rw [h2u]; ring
      rw [hsq, Polynomial.C_add]
      ring
    calc Polynomial.C (((v : ℚ) ^ 2)⁻¹) *
            (Polynomial.X ^ 2 - Polynomial.C (2 * (u : ℚ)) * Polynomial.X +
              Polynomial.C ((u : ℚ) ^ 2 + (v : ℚ) ^ 2)) +
          -Polynomial.C (((v : ℚ) ^ 2)⁻¹) * (Polynomial.X - Polynomial.C (u : ℚ)) ^ 2
        = Polynomial.C (((v : ℚ) ^ 2)⁻¹) *
            ((Polynomial.X ^ 2 - Polynomial.C (2 * (u : ℚ)) * Polynomial.X +
              Polynomial.C ((u : ℚ) ^ 2 + (v : ℚ) ^ 2)) -
              (Polynomial.X - Polynomial.C (u : ℚ)) ^ 2) := by ring
      _ = Polynomial.C (((v : ℚ) ^ 2)⁻¹) * Polynomial.C ((v : ℚ) ^ 2) := by rw [h3]
      _ = Polynomial.C (((v : ℚ) ^ 2)⁻¹ * (v : ℚ) ^ 2) := by rw [← Polynomial.C_mul]
      _ = 1 := by rw [inv_mul_cancel₀ hv2, map_one]
  · rw [hP]
    simp only [Polynomial.coeff_add, Polynomial.coeff_sub, Polynomial.coeff_X_pow,
      Polynomial.coeff_C_mul, Polynomial.coeff_X, Polynomial.coeff_C,
      show (0 : ℕ) ≠ 2 by decide, show (1 : ℕ) ≠ 0 by decide, ↓reduceIte]
    have hpos : (0 : ℚ) < (u : ℚ) ^ 2 + (v : ℚ) ^ 2 := by
      nlinarith [sq_nonneg (u : ℚ), sq_pos_of_ne_zero hvq]
    linarith

/-- **Conditional Unbounded-Lag Tie Detection:**
under `SkolemFiniteHorizon B`, an integer `2 × 2` linear recurrence hits an exact zero `y(m) = 0`
at some lag `m : ℕ` if and only if it hits a zero within the finite horizon `m ≤ B 2 H`. -/
theorem intSSM2_tie_iff_bounded_of_skolem {B : ℕ → ℕ → ℕ}
    (hSkolem : SkolemFiniteHorizon B)
    (M : Matrix (Fin 2) (Fin 2) ℤ) (x0 c : Fin 2 → ℤ) (H : ℕ)
    (hdet : |M.det| ≤ H) (htr : |M.trace| ≤ H)
    (hy0 : |c ⬝ᵥ x0| ≤ H) (hy1 : |c ⬝ᵥ (M.mulVec x0)| ≤ H) :
    (∃ m : ℕ, c ⬝ᵥ ((M ^ m).mulVec x0) = 0) ↔
      ∃ m ≤ B 2 H, c ⬝ᵥ ((M ^ m).mulVec x0) = 0 := by
  constructor
  · intro hex
    refine hSkolem 2 H ![-M.det, M.trace] (fun m => c ⬝ᵥ ((M ^ m).mulVec x0))
      (intSSM2_satisfies_recurrence M x0 c) ?_ ?_ hex
    · intro i
      fin_cases i
      · simpa [abs_neg] using hdet
      · simpa using htr
    · intro i hi
      interval_cases i
      · simpa using hy0
      · simpa using hy1
  · rintro ⟨m, _, hm⟩
    exact ⟨m, hm⟩

/-- **Conditional Unbounded-Lag Rational-Rotation Margin Safety:**
under `PositivityFiniteHorizon N`, a non-degenerate scaled rational-angle rotation
`intRotSSM2 u v` (`v ≠ 0`) preserves `0 ≤ y(m)` across all unbounded lags if and only if it stays
nonnegative on the finite prefix `m ≤ N 2 H`. -/
theorem intRotSSM2_infinite_margin_iff_finite_prefix {N : ℕ → ℕ → ℕ}
    (hPos : PositivityFiniteHorizon N)
    (u v : ℤ) (hv : v ≠ 0) (x0 c : Fin 2 → ℤ) (H : ℕ)
    (hdet : |(intRotSSM2 u v).det| ≤ H) (htr : |(intRotSSM2 u v).trace| ≤ H)
    (hy0 : |c ⬝ᵥ x0| ≤ H) (hy1 : |c ⬝ᵥ ((intRotSSM2 u v).mulVec x0)| ≤ H) :
    (∀ m : ℕ, 0 ≤ c ⬝ᵥ (((intRotSSM2 u v) ^ m).mulVec x0)) ↔
      (∀ m ≤ N 2 H, 0 ≤ c ⬝ᵥ (((intRotSSM2 u v) ^ m).mulVec x0)) := by
  constructor
  · intro hall m _
    exact hall m
  · intro hfin
    obtain ⟨hsep, hc0⟩ := intRotSSM2_charpoly_separable_and_coeff0_ne_zero u v hv
    refine hPos 2 H ![-(intRotSSM2 u v).det, (intRotSSM2 u v).trace]
      (fun m => c ⬝ᵥ (((intRotSSM2 u v) ^ m).mulVec x0)) ⟨?_, hsep, hc0, ?_, ?_⟩ hfin
    · exact intSSM2_satisfies_recurrence (intRotSSM2 u v) x0 c
    · intro i
      fin_cases i
      · simpa [abs_neg] using hdet
      · simpa using htr
    · intro i hi
      interval_cases i
      · simpa using hy0
      · simpa using hy1

end SSMRoPESkolemBridge

/-! ## Part II — Shift-Operator Polynomial Annihilator Algebra, Multi-Plane Rotary Recurrences & Oscillating Escape-Time Brackets -/

section ShiftOperatorAlgebra

variable {R : Type*} [CommRing R]

/-- Action of a polynomial `P : Polynomial R` via the forward shift operator `(S u)(k) = u(k + 1)`:
`(evalShift P u) k = ∑ i ∈ P.support, P.coeff i * u (k + i)`. -/
def evalShift (P : Polynomial R) (u : ℕ → R) (k : ℕ) : R :=
  ∑ i ∈ P.support, P.coeff i * u (k + i)

theorem evalShift_eq_sum_of_subset {P : Polynomial R} {s : Finset ℕ} (hs : P.support ⊆ s)
    (u : ℕ → R) (k : ℕ) :
    evalShift P u k = ∑ i ∈ s, P.coeff i * u (k + i) := by
  unfold evalShift
  refine Finset.sum_subset hs fun i _ hi => ?_
  rw [Polynomial.notMem_support_iff.mp hi, zero_mul]

@[simp]
theorem evalShift_zero (u : ℕ → R) (k : ℕ) : evalShift (0 : Polynomial R) u k = 0 := by
  simp [evalShift]

@[simp]
theorem evalShift_one (u : ℕ → R) (k : ℕ) : evalShift (1 : Polynomial R) u k = u k := by
  rw [evalShift_eq_sum_of_subset (s := {0}) (by
    intro i hi
    have hle := Polynomial.le_natDegree_of_mem_supp i hi
    simp only [Polynomial.natDegree_one, Nat.le_zero] at hle
    simp [hle])]
  simp

@[simp]
theorem evalShift_C (c : R) (u : ℕ → R) (k : ℕ) :
    evalShift (Polynomial.C c) u k = c * u k := by
  rw [evalShift_eq_sum_of_subset (s := {0}) (by
    intro i hi
    have hle := Polynomial.le_natDegree_of_mem_supp i hi
    simp only [Polynomial.natDegree_C, Nat.le_zero] at hle
    simp [hle])]
  simp

@[simp]
theorem evalShift_X (u : ℕ → R) (k : ℕ) :
    evalShift (Polynomial.X : Polynomial R) u k = u (k + 1) := by
  rw [evalShift_eq_sum_of_subset (s := {1}) (by
    intro i hi
    rw [Polynomial.mem_support_iff, Polynomial.coeff_X] at hi
    by_cases h : 1 = i
    · simp [h]
    · simp [h] at hi)]
  simp

theorem evalShift_add (P Q : Polynomial R) (u : ℕ → R) (k : ℕ) :
    evalShift (P + Q) u k = evalShift P u k + evalShift Q u k := by
  let s := P.support ∪ Q.support
  have hPQ : (P + Q).support ⊆ s := Polynomial.support_add
  rw [evalShift_eq_sum_of_subset hPQ, evalShift_eq_sum_of_subset Finset.subset_union_left,
    evalShift_eq_sum_of_subset Finset.subset_union_right, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Polynomial.coeff_add, add_mul]

theorem evalShift_sub (P Q : Polynomial R) (u : ℕ → R) (k : ℕ) :
    evalShift (P - Q) u k = evalShift P u k - evalShift Q u k := by
  let s := P.support ∪ Q.support
  have hPQ : (P - Q).support ⊆ s := by
    intro i hi
    rw [Polynomial.mem_support_iff, Polynomial.coeff_sub] at hi
    by_contra hnot
    rw [Finset.mem_union, not_or, Polynomial.notMem_support_iff, Polynomial.notMem_support_iff] at hnot
    simp [hnot.1, hnot.2] at hi
  rw [evalShift_eq_sum_of_subset hPQ, evalShift_eq_sum_of_subset Finset.subset_union_left,
    evalShift_eq_sum_of_subset Finset.subset_union_right, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Polynomial.coeff_sub, sub_mul]

theorem evalShift_C_mul (c : R) (P : Polynomial R) (u : ℕ → R) (k : ℕ) :
    evalShift (Polynomial.C c * P) u k = c * evalShift P u k := by
  have hsub : (Polynomial.C c * P).support ⊆ P.support := by
    intro i hi
    rw [Polynomial.mem_support_iff, Polynomial.coeff_C_mul] at hi
    rw [Polynomial.mem_support_iff]
    intro h0
    simp [h0] at hi
  rw [evalShift_eq_sum_of_subset hsub, evalShift, Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Polynomial.coeff_C_mul, mul_assoc]

theorem evalShift_X_mul (P : Polynomial R) (u : ℕ → R) (k : ℕ) :
    evalShift (Polynomial.X * P) u k = evalShift P u (k + 1) := by
  let s := P.support.image (· + 1)
  have hsub : (Polynomial.X * P).support ⊆ s := by
    intro i hi
    rw [Polynomial.mem_support_iff] at hi
    cases i with
    | zero => simp at hi
    | succ j =>
      rw [Polynomial.coeff_X_mul] at hi
      exact Finset.mem_image.mpr ⟨j, Polynomial.mem_support_iff.mpr hi, rfl⟩
  rw [evalShift_eq_sum_of_subset hsub, Finset.sum_image (fun a _ b _ h => Nat.succ.inj h), evalShift]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [Polynomial.coeff_X_mul, show k + (j + 1) = k + 1 + j by omega]

/-- **Fundamental Shift-Operator Homomorphism:**
`evalShift (P * Q) u k = evalShift P (evalShift Q u) k` for every commutative ring `R` and
polynomials `P, Q : Polynomial R`. -/
theorem evalShift_mul (P Q : Polynomial R) (u : ℕ → R) :
    ∀ k : ℕ, evalShift (P * Q) u k = evalShift P (evalShift Q u) k := by
  induction P using Polynomial.induction_on' with
  | add p q hp hq =>
    intro k
    rw [add_mul, evalShift_add, evalShift_add, hp k, hq k]
  | monomial n a =>
    induction n with
    | zero =>
      intro k
      rw [Polynomial.monomial_zero_left, evalShift_C_mul, evalShift_C]
    | succ n ih =>
      intro k
      have hmon : Polynomial.monomial (n + 1) a = Polynomial.X * Polynomial.monomial n a := by
        rw [Polynomial.X_mul_monomial, add_comm]
      rw [hmon, mul_assoc, evalShift_X_mul, evalShift_X_mul, ih (k + 1)]

/-- Annihilator ideal closure: if `Q ∣ P` and `Q` annihilates `u`, then `P` annihilates `u`. -/
theorem evalShift_zero_of_dvd {P Q : Polynomial R} {u : ℕ → R}
    (hdvd : Q ∣ P) (hQ : ∀ k, evalShift Q u k = 0) (k : ℕ) :
    evalShift P u k = 0 := by
  rcases hdvd with ⟨T, rfl⟩
  rw [mul_comm, evalShift_mul]
  change ∑ i ∈ T.support, T.coeff i * evalShift Q u (k + i) = 0
  refine Finset.sum_eq_zero fun i _ => ?_
  rw [hQ (k + i), mul_zero]

/-- Linearity of `evalShift P` over finite sums of sequences. -/
theorem evalShift_finset_sum {ι : Type*} (s : Finset ι) (P : Polynomial R)
    (f : ι → ℕ → R) (k : ℕ) :
    evalShift P (fun n => ∑ r ∈ s, f r n) k = ∑ r ∈ s, evalShift P (f r) k := by
  unfold evalShift
  simp_rw [Finset.mul_sum]
  exact Finset.sum_comm

/-- **Monic Integer Annihilator ↔ `IsIntLinearRecurrence` Equivalence:**
a monic degree-`d` polynomial `P : Polynomial ℤ` annihilates `u : ℕ → ℤ` iff `u` satisfies
`IsIntLinearRecurrence (fun i : Fin d => -P.coeff i.val) u`. -/
theorem evalShift_monic_eq_zero_iff_recurrence {d : ℕ} (P : Polynomial ℤ)
    (hmon : P.Monic) (hdeg : P.natDegree = d) (u : ℕ → ℤ) :
    (∀ k, evalShift P u k = 0) ↔
      IsIntLinearRecurrence (fun i : Fin d => -P.coeff i.val) u := by
  have hsub : P.support ⊆ Finset.range (d + 1) := by
    intro i hi
    rw [Finset.mem_range]
    have := Polynomial.le_natDegree_of_mem_supp i hi
    omega
  have hlead : P.coeff d = 1 := by
    rw [← hdeg]
    exact hmon.leadingCoeff
  constructor
  · intro hall m
    have hm := hall m
    rw [evalShift_eq_sum_of_subset hsub, Finset.sum_range_succ, hlead, one_mul] at hm
    have hfin : (∑ i : Fin d, (-P.coeff i.val) * u (m + i.val)) =
        -(∑ i ∈ Finset.range d, P.coeff i * u (m + i)) := by
      rw [Fin.sum_univ_eq_sum_range (fun i => (-P.coeff i) * u (m + i))]
      simp only [neg_mul, Finset.sum_neg_distrib]
    rw [hfin]
    linarith
  · intro hrec m
    rw [evalShift_eq_sum_of_subset hsub, Finset.sum_range_succ, hlead, one_mul]
    have hm := hrec m
    rw [Fin.sum_univ_eq_sum_range (fun i => (-P.coeff i) * u (m + i))] at hm
    simp only [neg_mul, Finset.sum_neg_distrib] at hm
    linarith

theorem intRecurrenceCharPoly_of_monic {d : ℕ} (P : Polynomial ℤ)
    (hmon : P.Monic) (hdeg : P.natDegree = d) :
    intRecurrenceCharPoly (fun i : Fin d => -P.coeff i.val) = P.map (Int.castRingHom ℚ) := by
  ext n
  unfold intRecurrenceCharPoly
  rw [Polynomial.coeff_sub, Polynomial.coeff_X_pow, Polynomial.finsetSum_coeff,
    Polynomial.coeff_map, Int.coe_castRingHom]
  by_cases hlt : n < d
  · have hne : n ≠ d := hlt.ne
    rw [if_neg hne, zero_sub]
    have hsum : (∑ i : Fin d, (Polynomial.C ((-P.coeff i.val : ℤ) : ℚ) * Polynomial.X ^ (i : ℕ)).coeff n) =
        -(P.coeff n : ℚ) := by
      rw [Finset.sum_eq_single (⟨n, hlt⟩ : Fin d)]
      · simp
      · intro b _ hbn
        have hval : b.val ≠ n := fun h => hbn (Fin.ext h)
        simp [Ne.symm hval]
      · intro hnot; exact absurd (Finset.mem_univ _) hnot
    rw [hsum, neg_neg]
  · have hsum0 : (∑ i : Fin d, (Polynomial.C ((-P.coeff i.val : ℤ) : ℚ) * Polynomial.X ^ (i : ℕ)).coeff n) = 0 := by
      refine Finset.sum_eq_zero fun b _ => ?_
      have hne : n ≠ b.val := by omega
      simp [hne]
    rw [hsum0, sub_zero]
    by_cases heq : n = d
    · subst heq
      rw [if_pos rfl, ← hdeg]
      change (1 : ℚ) = ((P.coeff P.natDegree : ℤ) : ℚ)
      rw [Polynomial.coeff_natDegree, hmon.leadingCoeff, Int.cast_one]
    · rw [if_neg heq]
      have hgt : P.natDegree < n := by omega
      change (0 : ℚ) = ((P.coeff n : ℤ) : ℚ)
      rw [Polynomial.coeff_eq_zero_of_natDegree_lt hgt, Int.cast_zero]

end ShiftOperatorAlgebra

section MultiPlaneRoPE

/-- Quadratic unimodular annihilator `X² - 2 cos(ω) X + 1` for a single rotary frequency `ω`. -/
noncomputable def ropePlanePoly (ω : ℝ) : Polynomial ℝ :=
  Polynomial.X ^ 2 - Polynomial.C (2 * Real.cos ω) * Polynomial.X + 1

theorem evalShift_ropePlanePoly_eq_zero (A B ω : ℝ) (k : ℕ) :
    evalShift (ropePlanePoly ω)
      (fun n => A * Real.cos ((n : ℝ) * ω) + B * Real.sin ((n : ℝ) * ω)) k = 0 := by
  unfold ropePlanePoly
  rw [evalShift_add, evalShift_sub, pow_two, evalShift_mul, evalShift_X, evalShift_X,
    evalShift_C_mul, evalShift_X, evalShift_one]
  have hr := rope_fourier_plane_recurrence A B ω k
  have h2 : ((k + 1 + 1 : ℕ) : ℝ) = ((k + 2 : ℕ) : ℝ) := by push_cast; ring
  rw [h2]
  linarith

/-- **Arbitrary-`m`-Plane Rotary Lag-Fourier Annihilator:**
for any number of rotary planes `m`, frequencies `ω : Fin m → ℝ`, and amplitudes `A, B`, the full
multi-plane rotary lag-Fourier series is annihilated by the monic degree-`2m` product
`∏ r : Fin m, (X² - 2 cos(ω r) X + 1)`. -/
theorem multiplane_rope_fourier_annihilated {m : ℕ} (ω A B : Fin m → ℝ) (k : ℕ) :
    evalShift (∏ r : Fin m, ropePlanePoly (ω r))
      (fun n => ∑ r : Fin m, (A r * Real.cos ((n : ℝ) * ω r) + B r * Real.sin ((n : ℝ) * ω r))) k = 0 := by
  rw [evalShift_finset_sum]
  refine Finset.sum_eq_zero fun r _ => ?_
  have hdvd : ropePlanePoly (ω r) ∣ ∏ j : Fin m, ropePlanePoly (ω j) :=
    Finset.dvd_prod_of_mem _ (Finset.mem_univ r)
  exact evalShift_zero_of_dvd hdvd (evalShift_ropePlanePoly_eq_zero (A r) (B r) (ω r)) k

/-- **Arbitrary-`m`-Plane Half-Angle Rotary Lag Penalty Annihilator:**
the full `m`-plane half-angle lag penalty `δ(k) = 2 ∑ r, sin²(k ω r / 2) ‖q_r‖²` is annihilated by
`(X - 1) * ∏ r : Fin m, (X² - 2 cos(ω r) X + 1)`. -/
theorem multiplane_ropeLagPenalty_annihilated {m : ℕ} (ω : Fin m → ℝ)
    (q : Fin m × Fin 2 → ℝ) (k : ℕ) :
    evalShift ((Polynomial.X - 1) * ∏ r : Fin m, ropePlanePoly (ω r))
      (fun n => ropeLagPenalty ω q (n : ℤ)) k = 0 := by
  have hpen : (fun n : ℕ => ropeLagPenalty ω q (n : ℤ)) =
      (fun n : ℕ => (∑ r : Fin m, planeNormSq q r) +
        ∑ r : Fin m, ((-planeNormSq q r) * Real.cos ((n : ℝ) * ω r) + 0 * Real.sin ((n : ℝ) * ω r))) := by
    funext n
    unfold ropeLagPenalty
    rw [Finset.mul_sum, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun r _ => ?_
    have hcos : Real.cos ((n : ℝ) * ω r) = 1 - 2 * (Real.sin ((n : ℝ) * ω r / 2)) ^ 2 := by
      have h1 : Real.cos ((n : ℝ) * ω r) = Real.cos (2 * ((n : ℝ) * ω r / 2)) := by ring_nf
      rw [h1, Real.cos_two_mul]
      linarith [Real.sin_sq_add_cos_sq ((n : ℝ) * ω r / 2)]
    simp only [Int.cast_natCast, zero_mul, add_zero]
    rw [hcos]
    ring
  rw [hpen]
  have hlin : ∀ (P : Polynomial ℝ) (f g : ℕ → ℝ) (j : ℕ),
      evalShift P (fun n => f n + g n) j = evalShift P f j + evalShift P g j := by
    intro P f g j
    unfold evalShift
    simp_rw [mul_add]
    exact Finset.sum_add_distrib
  rw [hlin]
  have hconst : evalShift ((Polynomial.X - 1) * ∏ r : Fin m, ropePlanePoly (ω r))
      (fun _ => ∑ r : Fin m, planeNormSq q r) k = 0 := by
    refine evalShift_zero_of_dvd (dvd_mul_right _ _) (fun j => ?_) k
    rw [evalShift_sub, evalShift_X, evalShift_one, sub_self]
  have hosc : evalShift ((Polynomial.X - 1) * ∏ r : Fin m, ropePlanePoly (ω r))
      (fun n => ∑ r : Fin m, ((-planeNormSq q r) * Real.cos ((n : ℝ) * ω r) + 0 * Real.sin ((n : ℝ) * ω r))) k = 0 := by
    refine evalShift_zero_of_dvd (dvd_mul_left _ _) (fun j => ?_) k
    exact multiplane_rope_fourier_annihilated ω (fun r => -planeNormSq q r) (fun _ => 0) j
  rw [hconst, hosc, add_zero]

/-- Monic quadratic integer polynomial `X² - 2 u X + (u² + v²)` of a scaled integer rotation
block `intRotSSM2 u v`. -/
noncomputable def intRotQuad (u v : ℤ) : Polynomial ℤ :=
  Polynomial.X ^ 2 - Polynomial.C (2 * u) * Polynomial.X + Polynomial.C (u ^ 2 + v ^ 2)

theorem intRotQuad_monic (u v : ℤ) : (intRotQuad u v).Monic := by
  unfold intRotQuad
  have h1 : (Polynomial.X ^ 2 - Polynomial.C (2 * u) * Polynomial.X : Polynomial ℤ).Monic := by
    refine (Polynomial.monic_X_pow 2).sub_of_left ?_
    calc (Polynomial.C (2 * u) * Polynomial.X : Polynomial ℤ).degree
        ≤ (Polynomial.C (2 * u) : Polynomial ℤ).degree + (Polynomial.X : Polynomial ℤ).degree :=
          Polynomial.degree_mul_le _ _
      _ ≤ 0 + 1 := add_le_add Polynomial.degree_C_le (by simp)
      _ < (Polynomial.X ^ 2 : Polynomial ℤ).degree := by simp
  refine h1.add_of_left ?_
  have hdeg : (Polynomial.X ^ 2 - Polynomial.C (2 * u) * Polynomial.X : Polynomial ℤ).degree = 2 := by
    rw [Polynomial.degree_sub_eq_left_of_degree_lt]
    · simp
    · calc (Polynomial.C (2 * u) * Polynomial.X : Polynomial ℤ).degree
          ≤ (Polynomial.C (2 * u) : Polynomial ℤ).degree + (Polynomial.X : Polynomial ℤ).degree :=
            Polynomial.degree_mul_le _ _
        _ ≤ 0 + 1 := add_le_add Polynomial.degree_C_le (by simp)
        _ < (Polynomial.X ^ 2 : Polynomial ℤ).degree := by simp
  rw [hdeg]
  exact lt_of_le_of_lt Polynomial.degree_C_le (by decide)

theorem intRotQuad_natDegree (u v : ℤ) : (intRotQuad u v).natDegree = 2 := by
  have hdeg : (intRotQuad u v).degree = 2 := by
    unfold intRotQuad
    have hlt1 : (Polynomial.C (2 * u) * Polynomial.X : Polynomial ℤ).degree <
        (Polynomial.X ^ 2 : Polynomial ℤ).degree := by
      calc (Polynomial.C (2 * u) * Polynomial.X : Polynomial ℤ).degree
          ≤ (Polynomial.C (2 * u) : Polynomial ℤ).degree + (Polynomial.X : Polynomial ℤ).degree :=
            Polynomial.degree_mul_le _ _
        _ ≤ 0 + 1 := add_le_add Polynomial.degree_C_le (by simp)
        _ < (Polynomial.X ^ 2 : Polynomial ℤ).degree := by simp
    have hsub : (Polynomial.X ^ 2 - Polynomial.C (2 * u) * Polynomial.X : Polynomial ℤ).degree = 2 := by
      rw [Polynomial.degree_sub_eq_left_of_degree_lt hlt1]; simp
    rw [Polynomial.degree_add_eq_left_of_degree_lt]
    · exact hsub
    · rw [hsub]; exact lt_of_le_of_lt Polynomial.degree_C_le (by decide)
  exact Polynomial.natDegree_eq_of_degree_eq_some hdeg

theorem intRotQuad_map_eq (u v : ℤ) :
    (intRotQuad u v).map (Int.castRingHom ℚ) =
      Polynomial.X ^ 2 - Polynomial.C (2 * (u : ℚ)) * Polynomial.X +
        Polynomial.C ((u : ℚ) ^ 2 + (v : ℚ) ^ 2) := by
  unfold intRotQuad
  rw [Polynomial.map_add, Polynomial.map_sub, Polynomial.map_mul, Polynomial.map_pow,
    Polynomial.map_C, Polynomial.map_C, Polynomial.map_X]
  simp only [Int.coe_castRingHom, Int.cast_mul, Int.cast_add, Int.cast_pow, Int.cast_ofNat]

/-- **Irreducibility of Every Non-Degenerate Rational Rotation Factor Over `ℚ`:**
whenever `v ≠ 0`, `X² - 2 u X + (u² + v²) = (X - u)² + v²` has strictly positive value on `ℚ`,
hence no rational root, and therefore is irreducible of degree `2` in `ℚ[X]`. -/
theorem intRotQuad_map_irreducible (u v : ℤ) (hv : v ≠ 0) :
    Irreducible ((intRotQuad u v).map (Int.castRingHom ℚ)) := by
  set Q : Polynomial ℚ := (intRotQuad u v).map (Int.castRingHom ℚ)
  have hmon : Q.Monic := (intRotQuad_monic u v).map _
  have hdeg : Q.natDegree = 2 := by
    rw [Polynomial.natDegree_map_eq_of_injective (RingHom.injective_int (Int.castRingHom ℚ)),
      intRotQuad_natDegree]
  have hnoroot : ∀ x : ℚ, Q.eval x ≠ 0 := by
    intro x
    have hvq : (v : ℚ) ≠ 0 := by exact_mod_cast hv
    have hev : Q.eval x = (x - (u : ℚ)) ^ 2 + (v : ℚ) ^ 2 := by
      rw [show Q = Polynomial.X ^ 2 - Polynomial.C (2 * (u : ℚ)) * Polynomial.X +
          Polynomial.C ((u : ℚ) ^ 2 + (v : ℚ) ^ 2) from intRotQuad_map_eq u v]
      simp only [Polynomial.eval_add, Polynomial.eval_sub, Polynomial.eval_mul,
        Polynomial.eval_pow, Polynomial.eval_X, Polynomial.eval_C]
      ring
    rw [hev]
    have hpos : (0 : ℚ) < (x - (u : ℚ)) ^ 2 + (v : ℚ) ^ 2 := by
      nlinarith [sq_nonneg (x - (u : ℚ)), sq_pos_of_ne_zero hvq]
    exact hpos.ne'
  refine ⟨?_, ?_⟩
  · intro hu
    have := Polynomial.natDegree_eq_zero_of_isUnit hu
    omega
  · intro a b hab
    have ha0 : a ≠ 0 := fun h0 => hmon.ne_zero (by rw [hab, h0, zero_mul])
    have hb0 : b ≠ 0 := fun h0 => hmon.ne_zero (by rw [hab, h0, mul_zero])
    have hsum : a.natDegree + b.natDegree = 2 := by
      rw [← Polynomial.natDegree_mul ha0 hb0, ← hab, hdeg]
    by_cases ha1 : a.natDegree = 0
    · left
      exact Polynomial.isUnit_iff_degree_eq_zero.mpr
        (Polynomial.degree_eq_natDegree ha0 |>.trans (by simp [ha1]))
    · by_cases hb1 : b.natDegree = 0
      · right
        exact Polynomial.isUnit_iff_degree_eq_zero.mpr
          (Polynomial.degree_eq_natDegree hb0 |>.trans (by simp [hb1]))
      · exfalso
        have hda : a.natDegree = 1 := by omega
        have hlead : a.leadingCoeff ≠ 0 := Polynomial.leadingCoeff_ne_zero.mpr ha0
        let r : ℚ := -(a.coeff 0) / a.leadingCoeff
        have har : a.eval r = 0 := by
          have haeq : a = Polynomial.C a.leadingCoeff * Polynomial.X + Polynomial.C (a.coeff 0) := by
            have h1 := Polynomial.eq_X_add_C_of_degree_le_one (p := a) (by
              rw [Polynomial.degree_eq_natDegree ha0, hda]; exact le_rfl)
            rw [← hda, Polynomial.coeff_natDegree] at h1
            exact h1
          rw [haeq]
          simp only [Polynomial.eval_add, Polynomial.eval_mul, Polynomial.eval_C, Polynomial.eval_X, r]
          field_simp [hlead]
          ring
        have hQr : Q.eval r = 0 := by rw [hab, Polynomial.eval_mul, har, zero_mul]
        exact hnoroot r hQr

/-- **Arbitrary-`m`-Plane Pairwise-Coprime Separability:**
for any `m : ℕ` pairwise-distinct non-degenerate rational rotation planes `(u r, v r : ℤ)`
(`v r ≠ 0`, `(u r, v r²) ≠ (u s, v s²)` for `r ≠ s`), the product `P = ∏ r, intRotQuad (u r) (v r)`
is monic of degree `2 * m`, separable over `ℚ`, and has nonzero constant term. -/
theorem multiplane_intRotQuad_prod_properties {m : ℕ} (u v : Fin m → ℤ)
    (hv : ∀ r, v r ≠ 0)
    (hdist : ∀ r s, r ≠ s → u r ≠ u s ∨ (v r) ^ 2 ≠ (v s) ^ 2) :
    let P : Polynomial ℤ := ∏ r : Fin m, intRotQuad (u r) (v r)
    P.Monic ∧ P.natDegree = 2 * m ∧
      (P.map (Int.castRingHom ℚ)).Separable ∧
      (P.map (Int.castRingHom ℚ)).coeff 0 ≠ 0 := by
  intro P
  have hmon : P.Monic := Polynomial.monic_prod_of_monic _ _ fun r _ => intRotQuad_monic (u r) (v r)
  have hdeg : P.natDegree = 2 * m := by
    rw [Polynomial.natDegree_prod_of_monic _ _ (fun r _ => intRotQuad_monic (u r) (v r))]
    simp [intRotQuad_natDegree, mul_comm]
  have hmap : P.map (Int.castRingHom ℚ) =
      ∏ r : Fin m, (intRotQuad (u r) (v r)).map (Int.castRingHom ℚ) := by
    simp [P, Polynomial.map_prod]
  have hsep : (P.map (Int.castRingHom ℚ)).Separable := by
    rw [hmap]
    refine Polynomial.separable_prod' ?_ ?_
    · intro r _ s _ hrs
      have hirr_r := intRotQuad_map_irreducible (u r) (v r) (hv r)
      have hirr_s := intRotQuad_map_irreducible (u s) (v s) (hv s)
      refine (hirr_r.isCoprime_or_dvd _).resolve_right fun hdvd => ?_
      have hassoc : Associated ((intRotQuad (u r) (v r)).map (Int.castRingHom ℚ))
          ((intRotQuad (u s) (v s)).map (Int.castRingHom ℚ)) :=
        hirr_r.associated_of_dvd hirr_s hdvd
      have heq : (intRotQuad (u r) (v r)).map (Int.castRingHom ℚ) =
          (intRotQuad (u s) (v s)).map (Int.castRingHom ℚ) :=
        Polynomial.eq_of_monic_of_associated ((intRotQuad_monic _ _).map _)
          ((intRotQuad_monic _ _).map _) hassoc
      have hc1 := congrArg (fun p : Polynomial ℚ => p.coeff 1) heq
      have hc0 := congrArg (fun p : Polynomial ℚ => p.coeff 0) heq
      rw [intRotQuad_map_eq, intRotQuad_map_eq] at hc1 hc0
      simp only [Polynomial.coeff_add, Polynomial.coeff_sub, Polynomial.coeff_X_pow,
        Polynomial.coeff_C_mul, Polynomial.coeff_X, Polynomial.coeff_C,
        show (1 : ℕ) ≠ 2 by decide, show (0 : ℕ) ≠ 2 by decide,
        show (1 : ℕ) ≠ 0 by decide, ↓reduceIte] at hc1 hc0
      have hu_eq : u r = u s := by
        have : (u r : ℚ) = (u s : ℚ) := by linarith
        exact_mod_cast this
      have hv_eq : (v r) ^ 2 = (v s) ^ 2 := by
        have : ((v r : ℚ) ^ 2) = ((v s : ℚ) ^ 2) := by
          have huq : (u r : ℚ) = (u s : ℚ) := by exact_mod_cast hu_eq
          rw [huq] at hc0
          linarith
        exact_mod_cast this
      rcases hdist r s hrs with hne | hne
      · exact hne hu_eq
      · exact hne hv_eq
    · intro r _
      exact (intRotQuad_map_irreducible (u r) (v r) (hv r)).separable
  have hc0 : (P.map (Int.castRingHom ℚ)).coeff 0 ≠ 0 := by
    rw [hmap, Polynomial.coeff_zero_eq_eval_zero, Polynomial.eval_prod]
    refine Finset.prod_ne_zero_iff.mpr fun r _ => ?_
    rw [intRotQuad_map_eq]
    simp only [Polynomial.eval_add, Polynomial.eval_sub, Polynomial.eval_mul, Polynomial.eval_pow,
      Polynomial.eval_X, Polynomial.eval_C, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true,
      zero_pow, mul_zero, sub_self, zero_add]
    have hvq : (v r : ℚ) ≠ 0 := by exact_mod_cast hv r
    have hpos : (0 : ℚ) < (u r : ℚ) ^ 2 + (v r : ℚ) ^ 2 := by
      nlinarith [sq_nonneg (u r : ℚ), sq_pos_of_ne_zero hvq]
    exact hpos.ne'
  exact ⟨hmon, hdeg, hsep, hc0⟩

theorem evalShift_intRotQuad_eq_zero (u v : ℤ) (x0 c : Fin 2 → ℤ) (k : ℕ) :
    evalShift (intRotQuad u v) (fun n => c ⬝ᵥ (((intRotSSM2 u v) ^ n).mulVec x0)) k = 0 := by
  have hrec := intSSM2_satisfies_recurrence (intRotSSM2 u v) x0 c
  have hdet : (intRotSSM2 u v).det = u ^ 2 + v ^ 2 := by
    simp [intRotSSM2, Matrix.det_fin_two]; ring
  have htr : (intRotSSM2 u v).trace = 2 * u := by
    simp [intRotSSM2, Matrix.trace, Fin.sum_univ_two]; ring
  have hiff := evalShift_monic_eq_zero_iff_recurrence (intRotQuad u v)
    (intRotQuad_monic u v) (intRotQuad_natDegree u v)
    (fun n => c ⬝ᵥ (((intRotSSM2 u v) ^ n).mulVec x0))
  refine hiff.mpr (fun m => ?_) k
  have hm := hrec m
  dsimp only at hm ⊢
  rw [Fin.sum_univ_two] at hm
  rw [Fin.sum_univ_two]
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Fin.val_zero, Fin.val_one,
    hdet, htr] at hm ⊢
  have hq0 : (intRotQuad u v).coeff 0 = u ^ 2 + v ^ 2 := by
    simp only [intRotQuad, Polynomial.coeff_add, Polynomial.coeff_sub, Polynomial.coeff_X_pow,
      Polynomial.coeff_C_mul, Polynomial.coeff_X, Polynomial.coeff_C,
      show (0 : ℕ) ≠ 2 by decide, show (1 : ℕ) ≠ 0 by decide, ↓reduceIte]
    ring
  have hq1 : (intRotQuad u v).coeff 1 = -(2 * u) := by
    simp only [intRotQuad, Polynomial.coeff_add, Polynomial.coeff_sub, Polynomial.coeff_X_pow,
      Polynomial.coeff_C_mul, Polynomial.coeff_X, Polynomial.coeff_C,
      show (1 : ℕ) ≠ 2 by decide, show (1 : ℕ) ≠ 0 by decide, ↓reduceIte]
    ring
  rw [hq0, hq1]
  linarith

/-- **Conditional Multi-Plane Rational-Rotation Finite-Prefix Positivity Equivalence:**
for any `m` pairwise-distinct non-degenerate rational rotation planes `(u r, v r : ℤ)` and any
initial states `x0 r` and readouts `c r`, the combined multi-plane trajectory
`y(n) = ∑ r, c_r ⬝ᵥ ((intRotSSM2 (u r) (v r))^n *ᵥ x0_r)` is an order-`2m` simple integer linear
recurrence; hence under `PositivityFiniteHorizon N`, `∀ n, 0 ≤ y n` is equivalent to
`∀ n ≤ N (2 * m) H, 0 ≤ y n`. -/
theorem multiplane_intRot_infinite_margin_iff_finite_prefix {N : ℕ → ℕ → ℕ}
    (hPos : PositivityFiniteHorizon N)
    {m : ℕ} (u v : Fin m → ℤ) (hv : ∀ r, v r ≠ 0)
    (hdist : ∀ r s, r ≠ s → u r ≠ u s ∨ (v r) ^ 2 ≠ (v s) ^ 2)
    (x0 c : Fin m → Fin 2 → ℤ) (H : ℕ)
    (hcoeff : ∀ i : Fin (2 * m), |(∏ r : Fin m, intRotQuad (u r) (v r)).coeff i.val| ≤ H)
    (hinit : ∀ i < 2 * m, |∑ r : Fin m, c r ⬝ᵥ (((intRotSSM2 (u r) (v r)) ^ i).mulVec (x0 r))| ≤ H) :
    (∀ n : ℕ, 0 ≤ ∑ r : Fin m, c r ⬝ᵥ (((intRotSSM2 (u r) (v r)) ^ n).mulVec (x0 r))) ↔
      (∀ n ≤ N (2 * m) H, 0 ≤ ∑ r : Fin m, c r ⬝ᵥ (((intRotSSM2 (u r) (v r)) ^ n).mulVec (x0 r))) := by
  constructor
  · intro hall n _; exact hall n
  · intro hfin
    let P : Polynomial ℤ := ∏ r : Fin m, intRotQuad (u r) (v r)
    let y : ℕ → ℤ := fun n => ∑ r : Fin m, c r ⬝ᵥ (((intRotSSM2 (u r) (v r)) ^ n).mulVec (x0 r))
    obtain ⟨hmon, hdeg, hsep, hc0⟩ := multiplane_intRotQuad_prod_properties u v hv hdist
    have hann : ∀ k, evalShift P y k = 0 := by
      intro k
      dsimp only [y]
      rw [evalShift_finset_sum]
      refine Finset.sum_eq_zero fun r _ => ?_
      have hdvd : intRotQuad (u r) (v r) ∣ P := Finset.dvd_prod_of_mem _ (Finset.mem_univ r)
      exact evalShift_zero_of_dvd hdvd (evalShift_intRotQuad_eq_zero (u r) (v r) (x0 r) (c r)) k
    have hrec : IsIntLinearRecurrence (fun i : Fin (2 * m) => -P.coeff i.val) y :=
      (evalShift_monic_eq_zero_iff_recurrence P hmon hdeg y).mp hann
    have hchar : intRecurrenceCharPoly (fun i : Fin (2 * m) => -P.coeff i.val) =
        P.map (Int.castRingHom ℚ) :=
      intRecurrenceCharPoly_of_monic P hmon hdeg
    refine hPos (2 * m) H (fun i : Fin (2 * m) => -P.coeff i.val) y
      ⟨hrec, hchar ▸ hsep, hchar ▸ hc0, fun i => by simpa [abs_neg] using hcoeff i, hinit⟩ hfin

end MultiPlaneRoPE

section OscillatingEscapeBracket

/-- **Single-Plane Cauchy–Schwarz / Brahmagupta–Fibonacci Amplitude Envelope:**
`|A cos θ + B sin θ| ≤ √(A² + B²)` for all `A, B, θ : ℝ`. -/
theorem trig_linear_abs_le_sqrt_sum_sq (A B θ : ℝ) :
    |A * Real.cos θ + B * Real.sin θ| ≤ Real.sqrt (A ^ 2 + B ^ 2) := by
  have hsq : (A * Real.cos θ + B * Real.sin θ) ^ 2 ≤ A ^ 2 + B ^ 2 := by
    have h1 := Real.cos_sq_add_sin_sq θ
    have h2 : (A * Real.sin θ - B * Real.cos θ) ^ 2 ≥ 0 := sq_nonneg _
    nlinarith
  have hle : |A * Real.cos θ + B * Real.sin θ| ^ 2 ≤ (Real.sqrt (A ^ 2 + B ^ 2)) ^ 2 := by
    rw [sq_abs, Real.sq_sqrt (by positivity)]
    exact hsq
  nlinarith [abs_nonneg (A * Real.cos θ + B * Real.sin θ), Real.sqrt_nonneg (A ^ 2 + B ^ 2)]

/-- **Multi-Plane Rotary Fourier Uniform Oscillation Envelope:**
across `m` rotary planes, the relative-lag oscillation is uniformly bounded by
`∑ r, √(A r² + B r²)` at every lag `k : ℕ`. -/
theorem rope_fourier_abs_le_amplitude_sum {m : ℕ} (ω A B : Fin m → ℝ) (k : ℕ) :
    |∑ r : Fin m, (A r * Real.cos ((k : ℝ) * ω r) + B r * Real.sin ((k : ℝ) * ω r))| ≤
      ∑ r : Fin m, Real.sqrt ((A r) ^ 2 + (B r) ^ 2) := by
  refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
  exact Finset.sum_le_sum fun r _ => trig_linear_abs_le_sqrt_sum_sq (A r) (B r) ((k : ℝ) * ω r)

/-- **Unconditional Oscillating + Secular-Drift Escape-Time Bracket:**
for any margin `m(k) = a - b * k + osc(k)` with secular drift `b > 0` and oscillation envelope
`∀ k, |osc k| ≤ M`:
1. Safe zone: `k * b < a - M → 0 < m(k)` (no flip possible before `(a - M) / b`);
2. Permanent lockout zone: `a + M < k * b → m(k) < 0` (flip guaranteed & irreversible after
   `(a + M) / b`). -/
theorem oscillating_secular_escape_bracket (a b M : ℝ) (osc : ℕ → ℝ)
    (hosc : ∀ k, |osc k| ≤ M) :
    (∀ k : ℕ, (k : ℝ) * b < a - M → 0 < a - b * (k : ℝ) + osc k) ∧
    (∀ k : ℕ, a + M < (k : ℝ) * b → a - b * (k : ℝ) + osc k < 0) := by
  constructor
  · intro k hk
    have hlo : -M ≤ osc k := (abs_le.mp (hosc k)).1
    linarith
  · intro k hk
    have hhi : osc k ≤ M := (abs_le.mp (hosc k)).2
    linarith

/-- **Constructive Finite Escape-Time Window Existence (No Monotonicity Required):**
for any secular drift `b > 0` and bounded oscillation `|osc k| ≤ M`, an exact negative crossing
is guaranteed to occur at or before `K_max = ⌊max 0 ((a + M) / b)⌋ + 1`. -/
theorem oscillating_secular_guaranteed_crossing (a b M : ℝ) (hb : 0 < b) (osc : ℕ → ℝ)
    (hosc : ∀ k, |osc k| ≤ M) :
    ∃ k ≤ Nat.floor (max 0 ((a + M) / b)) + 1, a - b * (k : ℝ) + osc k < 0 := by
  let K := Nat.floor (max 0 ((a + M) / b)) + 1
  refine ⟨K, le_rfl, (oscillating_secular_escape_bracket a b M osc hosc).2 K ?_⟩
  have hlt : max 0 ((a + M) / b) < (K : ℝ) := by
    dsimp [K]
    exact_mod_cast Nat.lt_floor_add_one (max 0 ((a + M) / b))
  have hdiv : (a + M) / b < (K : ℝ) := lt_of_le_of_lt (le_max_right _ _) hlt
  exact (div_lt_iff₀ hb).mp hdiv

end OscillatingEscapeBracket

/-! ## Part III — Dyadic `S`-Unit / Ridout Collapse, Sum-Product Escapes, 4-Term Cancellation & Algebraic Decision Curves -/

section DyadicRidoutAndSubspaceCorners

private instance : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩

/-- Minimum-norm apex radius `r_min = |b| √(ε D) / √(D ‖w‖² - b²)` of a normalized quadratic
hyperboloid sheet. -/
noncomputable def apexRadius {E : Type*} [NormedAddCommGroup E] (D eps : ℝ) (w : E) (b : ℝ) : ℝ :=
  |b| * Real.sqrt (eps * D) / Real.sqrt (D * ‖w‖ ^ 2 - b ^ 2)

/-- Coefficient `ℓ¹` norm of an integer polynomial, matching `EffectiveRidout.coefficientNorm`. -/
noncomputable def polyCoeffL1Norm (f : Polynomial ℤ) : ℝ :=
  ∑ i ∈ f.support, |(f.coeff i : ℝ)|

/-- `EffectiveRidout.RidoutBound` interface. -/
def RidoutBoundProp (d : ℕ) (ε C : ℝ) : Prop :=
  ∀ f : Polynomial ℤ, f.natDegree = d → Irreducible (f.map (Int.castRingHom ℚ)) →
    ∀ α : ℝ, Polynomial.aeval α f = 0 → ∀ S : Finset ℕ, (∀ l ∈ S, l.Prime) →
      ∀ x y : ℤ, x ≠ 0 → 0 < y → IsCoprime x y →
        C * (1 + Real.log (polyCoeffL1Norm f) + ∑ l ∈ S, Real.log l) ≤ Real.log y →
        (y : ℝ) ^ (-2 - ε) <
          |α - (x : ℝ) / (y : ℝ)| *
            ∏ l ∈ S, ((padicNorm l (x : ℚ) * padicNorm l (y : ℚ) : ℚ) : ℝ)

/-- **Exact `2`-Adic Norm Product for Odd-Mantissa Dyadic Rationals:**
for any odd integer `x : ℤ` and exponent `k : ℕ`, `‖x‖₂ · ‖2^k‖₂ = (2^k)⁻¹`. -/
theorem dyadic_two_adic_norm_product (x : ℤ) (k : ℕ) (hodd : ¬ (2 : ℤ) ∣ x) :
    (padicNorm 2 (x : ℚ) : ℝ) * (padicNorm 2 ((2 ^ k : ℤ) : ℚ) : ℝ) = ((2 : ℝ) ^ k)⁻¹ := by
  have hx0 : (x : ℚ) ≠ 0 := by
    intro h0
    have hxint : x = 0 := by exact_mod_cast h0
    exact hodd (hxint ▸ dvd_zero 2)
  have hx_val : padicValInt 2 x = 0 := by
    exact padicValInt.eq_zero_of_not_dvd hodd
  have hx_norm : padicNorm 2 (x : ℚ) = 1 := by
    rw [padicNorm.eq_zpow_of_nonzero hx0, padicValRat.of_int, hx_val]
    simp
  have hpow_norm : padicNorm 2 ((2 ^ k : ℤ) : ℚ) = ((2 : ℚ) ^ k)⁻¹ := by
    induction k with
    | zero => simp
    | succ m ih =>
      have hcast : ((2 ^ (m + 1) : ℤ) : ℚ) = ((2 ^ m : ℤ) : ℚ) * ((2 : ℕ) : ℚ) := by
        push_cast [pow_succ]; ring
      rw [hcast, padicNorm.mul, ih, padicNorm.padicNorm_p (by decide : 1 < 2), pow_succ, mul_inv]
      norm_num
  rw [hx_norm, hpow_norm]
  push_cast
  ring

/-- **Conditional Dyadic Ridout Exponent-Halving Law (`S = {2}`):**
specializing `RidoutBoundProp d ε C` to `S = {2}` and arbitrary-precision dyadic rationals
`x / 2^k` (`x` odd) halves the Diophantine exponent from `2 + ε` to `1 + ε`:
`2^{-(1 + ε) k} < |α - x / 2^k|`. -/
theorem dyadic_ridout_halves_exponent {d : ℕ} {ε C : ℝ}
    (hRidout : RidoutBoundProp d ε C)
    (f : Polynomial ℤ) (hdeg : f.natDegree = d)
    (hirr : Irreducible (f.map (Int.castRingHom ℚ)))
    (α : ℝ) (hα : Polynomial.aeval α f = 0)
    (x : ℤ) (k : ℕ) (hodd : ¬ (2 : ℤ) ∣ x)
    (hC : C * (1 + Real.log (polyCoeffL1Norm f) + Real.log 2) ≤ (k : ℝ) * Real.log 2) :
    (2 : ℝ) ^ (-(1 + ε) * (k : ℝ)) < |α - (x : ℝ) / (2 : ℝ) ^ k| := by
  have hx0 : x ≠ 0 := fun h0 => hodd (h0 ▸ dvd_zero 2)
  have hy_pos : (0 : ℤ) < (2 : ℤ) ^ k := by positivity
  have hcop : IsCoprime x ((2 : ℤ) ^ k) := by
    refine IsCoprime.pow_right ?_
    exact (Prime.coprime_iff_not_dvd Int.prime_two).mpr hodd |>.symm
  have hlog_y : Real.log (((2 : ℤ) ^ k : ℤ) : ℝ) = (k : ℝ) * Real.log 2 := by
    push_cast
    rw [Real.log_pow]
  have hS : ∀ l ∈ ({2} : Finset ℕ), l.Prime := by
    intro l hl
    simp only [Finset.mem_singleton] at hl
    exact hl ▸ Nat.prime_two
  have hbound := hRidout f hdeg hirr α hα {2} hS x ((2 : ℤ) ^ k) hx0 hy_pos hcop (by
    simpa [hlog_y] using hC)
  simp only [Finset.prod_singleton, Rat.cast_mul] at hbound
  rw [dyadic_two_adic_norm_product x k hodd] at hbound
  have h2k_pos : (0 : ℝ) < (2 : ℝ) ^ k := by positivity
  have hcast_y : (((2 : ℤ) ^ k : ℤ) : ℝ) = (2 : ℝ) ^ k := by push_cast; rfl
  rw [hcast_y] at hbound
  have hlhs : ((2 : ℝ) ^ k) ^ (-2 - ε) * (2 : ℝ) ^ k = (2 : ℝ) ^ (-(1 + ε) * (k : ℝ)) := by
    rw [← Real.rpow_natCast (2 : ℝ) k, ← Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 2),
      ← Real.rpow_add (by norm_num : (0 : ℝ) < 2)]
    congr 1
    ring
  have hmul := mul_lt_mul_of_pos_right hbound h2k_pos
  rw [hlhs, mul_assoc, inv_mul_cancel₀ h2k_pos.ne', mul_one] at hmul
  exact hmul

/-- **Asymptotic Sharpness Converse (Nearest Binary Rational Upper Bound):**
for every real target `α : ℝ` and precision `k : ℕ`, nearest-dyadic rounding attains
`|α - x / 2^k| ≤ 2^{-k - 1}`, proving Ridout's dyadic exponent `1 + ε` is asymptotically sharp. -/
theorem nearest_dyadic_upper_bound (α : ℝ) (k : ℕ) :
    ∃ x : ℤ, |α - (x : ℝ) / (2 : ℝ) ^ k| ≤ (2 : ℝ) ^ (-(k : ℤ) - 1) := by
  let x : ℤ := round (α * (2 : ℝ) ^ k)
  refine ⟨x, ?_⟩
  have h2k_pos : (0 : ℝ) < (2 : ℝ) ^ k := by positivity
  have hround : |α * (2 : ℝ) ^ k - (x : ℝ)| ≤ 1 / 2 := by
    simpa [x, abs_sub_comm] using abs_sub_round (α * (2 : ℝ) ^ k)
  have hdiv : |α - (x : ℝ) / (2 : ℝ) ^ k| = |α * (2 : ℝ) ^ k - (x : ℝ)| / (2 : ℝ) ^ k := by
    have hsub : α - (x : ℝ) / (2 : ℝ) ^ k = (α * (2 : ℝ) ^ k - (x : ℝ)) / (2 : ℝ) ^ k := by
      field_simp
    rw [hsub, abs_div, abs_of_pos h2k_pos]
  rw [hdiv]
  have hstep : |α * (2 : ℝ) ^ k - (x : ℝ)| / (2 : ℝ) ^ k ≤ (1 / 2) / (2 : ℝ) ^ k :=
    div_le_div_of_nonneg_right hround h2k_pos.le
  refine hstep.trans_eq ?_
  rw [sub_eq_add_neg, zpow_add₀ (by norm_num : (2 : ℝ) ≠ 0), _root_.zpow_neg, zpow_natCast,
    _root_.zpow_neg_one]
  ring

/-- **Hyperboloid Apex Radius Quadratic Polynomial Reduction:**
whenever the squared-radius ratio satisfies `(b² * eps * D) / (D * ‖w‖² - b²) = p / q`,
`apexRadius D eps w b` is an exact real root of `q X² - p`. -/
theorem apexRadius_root_of_intPoly {E : Type*} [NormedAddCommGroup E]
    (D eps b : ℝ) (w : E) (p q : ℤ)
    (hD : 0 < D) (heps : 0 < eps) (hact : b ^ 2 < D * ‖w‖ ^ 2)
    (hrat : (q : ℝ) * (b ^ 2 * (eps * D)) = (p : ℝ) * (D * ‖w‖ ^ 2 - b ^ 2)) :
    Polynomial.aeval (apexRadius D eps w b)
      (Polynomial.C q * Polynomial.X ^ 2 - Polynomial.C p) = 0 := by
  have hden_pos : 0 < D * ‖w‖ ^ 2 - b ^ 2 := sub_pos.mpr hact
  have hsq : (apexRadius D eps w b) ^ 2 = (b ^ 2 * (eps * D)) / (D * ‖w‖ ^ 2 - b ^ 2) := by
    unfold apexRadius
    rw [div_pow, mul_pow, sq_abs, Real.sq_sqrt (by positivity), Real.sq_sqrt hden_pos.le]
  rw [map_sub, map_mul, map_pow, Polynomial.aeval_C, Polynomial.aeval_C, Polynomial.aeval_X,
    eq_intCast, eq_intCast, hsq]
  have hgoal : (q : ℝ) * ((b ^ 2 * (eps * D)) / (D * ‖w‖ ^ 2 - b ^ 2)) = (p : ℝ) := by
    rw [← mul_div_assoc, div_eq_iff hden_pos.ne']
    exact hrat
  linarith

/-- **Additive Grid Witness:** the uniform linear grid `{1, ..., N}` has sumset size at most
`2 N - 1`. -/
theorem arithmetic_grid_small_sumset (N : ℕ) (hN : 1 ≤ N) :
    let A : Finset ℚ := (Finset.Icc 1 N).image (fun m : ℕ => (m : ℚ))
    (A + A).card ≤ 2 * N - 1 := by
  intro A
  have hsub : A + A ⊆ (Finset.Icc 2 (2 * N)).image (fun m : ℕ => (m : ℚ)) := by
    intro z hz
    rw [Finset.mem_add] at hz
    rcases hz with ⟨a, ha, b, hb, rfl⟩
    rw [Finset.mem_image] at ha hb ⊢
    rcases ha with ⟨i, hi, rfl⟩
    rcases hb with ⟨j, hj, rfl⟩
    rw [Finset.mem_Icc] at hi hj
    refine ⟨i + j, ?_, by push_cast; rfl⟩
    rw [Finset.mem_Icc]
    omega
  calc (A + A).card
      ≤ ((Finset.Icc 2 (2 * N)).image (fun m : ℕ => (m : ℚ))).card := Finset.card_le_card hsub
    _ ≤ (Finset.Icc 2 (2 * N)).card := Finset.card_image_le
    _ = 2 * N - 1 := by simp only [Nat.card_Icc]; omega

/-- **Multiplicative Log-Scale Grid Witness:** the dyadic power grid `{2^0, ..., 2^(N-1)}` has
productset size at most `2 N - 1`. -/
theorem geometric_grid_small_prodset (N : ℕ) (hN : 1 ≤ N) :
    let A : Finset ℚ := (Finset.range N).image (fun m : ℕ => (2 : ℚ) ^ m)
    (A * A).card ≤ 2 * N - 1 := by
  intro A
  have hsub : A * A ⊆ (Finset.range (2 * N - 1)).image (fun m : ℕ => (2 : ℚ) ^ m) := by
    intro z hz
    rw [Finset.mem_mul] at hz
    rcases hz with ⟨a, ha, b, hb, rfl⟩
    rw [Finset.mem_image] at ha hb ⊢
    rcases ha with ⟨i, hi, rfl⟩
    rcases hb with ⟨j, hj, rfl⟩
    rw [Finset.mem_range] at hi hj
    refine ⟨i + j, ?_, by rw [pow_add]⟩
    rw [Finset.mem_range]
    omega
  calc (A * A).card
      ≤ ((Finset.range (2 * N - 1)).image (fun m : ℕ => (2 : ℚ) ^ m)).card :=
          Finset.card_le_card hsub
    _ ≤ (Finset.range (2 * N - 1)).card := Finset.card_image_le
    _ = 2 * N - 1 := Finset.card_range _

/-- **Mandatory Out-of-Alphabet Escape Under Sum-Product Growth:**
any finite rational alphabet `A : Finset ℚ` satisfying the sum-product growth bound emits strictly
more than `|A|^{2 - ε} - |A|` out-of-alphabet values under either `A + A` or `A * A`. -/
theorem quantization_alphabet_escape_of_sum_product (A : Finset ℚ) (ε : ℝ)
    (hsp : (A.card : ℝ) ^ (2 - ε) < ((A + A).card : ℝ) ∨
           (A.card : ℝ) ^ (2 - ε) < ((A * A).card : ℝ)) :
    (A.card : ℝ) ^ (2 - ε) - (A.card : ℝ) < (((A + A) \ A).card : ℝ) ∨
      (A.card : ℝ) ^ (2 - ε) - (A.card : ℝ) < (((A * A) \ A).card : ℝ) := by
  have hdiff : ∀ B : Finset ℚ, (B.card : ℝ) ≤ ((B \ A).card : ℝ) + (A.card : ℝ) := by
    intro B
    have hsub : B ⊆ (B \ A) ∪ A := fun x hx => by
      by_cases hxa : x ∈ A
      · exact Finset.mem_union_right _ hxa
      · exact Finset.mem_union_left _ (Finset.mem_sdiff.mpr ⟨hx, hxa⟩)
    have hnat : B.card ≤ (B \ A).card + A.card :=
      (Finset.card_le_card hsub).trans (Finset.card_union_le _ _)
    exact_mod_cast hnat
  rcases hsp with hadd | hmul
  · left; linarith [hdiff (A + A)]
  · right; linarith [hdiff (A * A)]

/-- Rational specialization of `ErdosSzemeredi.SumProductWith`. -/
def RatSumProductWith (N₀ : ℕ → ℕ) : Prop :=
  ∀ (n : ℕ) (A : Finset ℚ), A.Nonempty → (0 : ℚ) ∉ A → N₀ n ≤ A.card →
    ((A.card : ℝ) * (A.card : ℝ)) * (A.card : ℝ) ^ (-(1 / ((n : ℝ) + 1))) < ((A + A).card : ℝ) ∨
      ((A.card : ℝ) * (A.card : ℝ)) * (A.card : ℝ) ^ (-(1 / ((n : ℝ) + 1))) < ((A * A).card : ℝ)

/-- **Conditional Out-of-Alphabet Escape Under Erdős–Szemerédi:**
under `RatSumProductWith N₀`, every finite nonzero rational alphabet `A` of size `N ≥ N₀ n` forces
superlinear out-of-alphabet escape under either `+` or `*`. -/
theorem quantization_alphabet_forced_escape_of_erdosSzemeredi {N₀ : ℕ → ℕ}
    (hES : RatSumProductWith N₀) (n : ℕ) (A : Finset ℚ)
    (hne : A.Nonempty) (h0 : (0 : ℚ) ∉ A) (hN : N₀ n ≤ A.card) :
    (A.card : ℝ) ^ (2 - 1 / ((n : ℝ) + 1)) - (A.card : ℝ) < (((A + A) \ A).card : ℝ) ∨
      (A.card : ℝ) ^ (2 - 1 / ((n : ℝ) + 1)) - (A.card : ℝ) < (((A * A) \ A).card : ℝ) := by
  have hpos : (0 : ℝ) < (A.card : ℝ) := by exact_mod_cast hne.card_pos
  have hrpow : (A.card : ℝ) ^ (2 - 1 / ((n : ℝ) + 1)) =
      ((A.card : ℝ) * (A.card : ℝ)) * (A.card : ℝ) ^ (-(1 / ((n : ℝ) + 1))) := by
    rw [sub_eq_add_neg, Real.rpow_add hpos, Real.rpow_two, sq]
  apply quantization_alphabet_escape_of_sum_product
  rw [hrpow]
  exact hES n A hne h0 hN

/-- Rational specialization interface for `FourTermEquation.OffLines`. -/
def RatFourTermHeightBound (B : (Fin 4 → ℚ) → ℝ) : Prop :=
  ∀ (N : ℕ), 7 ≤ N → N ≠ 8 → ∀ c x : Fin 4 → ℚ,
    (∀ i, c i ≠ 0) →
    (∑ i : Fin 4, c i * x i ^ N = 0) →
    (∀ i j, i ≠ j → c i * x i ^ N + c j * x j ^ N ≠ 0) →
    (N : ℝ) * Height.logHeight x ≤ B c

/-- **Conditional High-Order 4-Term Rational Cancellation Height Ceiling:**
under `RatFourTermHeightBound B`, for every degree `N ≥ 7` (`N ≠ 8`), every non-pairwise-canceling
rational solution `x : Fin 4 → ℚ` has logarithmic height bounded by `B c / N`. -/
theorem four_term_rational_cancellation_height_ceiling {B : (Fin 4 → ℚ) → ℝ}
    (hFT : RatFourTermHeightBound B) (N : ℕ) (hN7 : 7 ≤ N) (hN8 : N ≠ 8)
    (c x : Fin 4 → ℚ) (hc : ∀ i, c i ≠ 0)
    (hsum : ∑ i : Fin 4, c i * x i ^ N = 0)
    (hnp : ∀ i j, i ≠ j → c i * x i ^ N + c j * x j ^ N ≠ 0) :
    Height.logHeight x ≤ B c / (N : ℝ) := by
  have hNpos : (0 : ℝ) < (N : ℝ) := by exact_mod_cast (by omega : 0 < N)
  rw [le_div_iff₀ hNpos, mul_comm]
  exact hFT N hN7 hN8 c x hc hsum hnp

/-- **Unconditional Dyadic Height-to-Bit-Width Lower Bound:**
for every odd integer `x : ℤ` and binary exponent `k : ℕ`, the logarithmic Weil height
`Height.logHeight₁ (x / 2^k)` is at least `k * Real.log 2`. -/
theorem dyadic_logHeight₁_ge_bits (x : ℤ) (k : ℕ) (hodd : ¬ (2 : ℤ) ∣ x) :
    (k : ℝ) * Real.log 2 ≤ Height.logHeight₁ ((x : ℚ) / (2 : ℚ) ^ k) := by
  let q : ℚ := (x : ℚ) / (2 : ℚ) ^ k
  have hcop : Nat.Coprime (2 ^ k) x.natAbs := by
    refine Nat.Coprime.pow_left k ?_
    exact (Nat.Prime.coprime_iff_not_dvd Nat.prime_two).mpr fun hd =>
      hodd (Int.natCast_dvd.mpr hd)
  have hmul : (q.num : ℚ) * (2 : ℚ) ^ k = (x : ℚ) * (q.den : ℚ) := by
    have hqdef : q * (2 : ℚ) ^ k = (x : ℚ) := div_mul_cancel₀ _ (by positivity)
    have hnd : (q.num : ℚ) = q * (q.den : ℚ) := (Rat.mul_den_eq_num q).symm
    calc (q.num : ℚ) * (2 : ℚ) ^ k = (q * (q.den : ℚ)) * (2 : ℚ) ^ k := by rw [hnd]
      _ = (q * (2 : ℚ) ^ k) * (q.den : ℚ) := by ring
      _ = (x : ℚ) * (q.den : ℚ) := by rw [hqdef]
  have hint : q.num * ((2 ^ k : ℕ) : ℤ) = x * (q.den : ℤ) := by
    exact_mod_cast hmul
  have hdvd_nat : 2 ^ k ∣ x.natAbs * q.den := by
    have h1 : ((2 ^ k : ℕ) : ℤ) ∣ x * (q.den : ℤ) := ⟨q.num, by linarith⟩
    have h2 := Int.natCast_dvd.mp h1
    simpa [Int.natAbs_mul] using h2
  have hden_ge : 2 ^ k ≤ q.den :=
    Nat.le_of_dvd q.pos (hcop.dvd_of_dvd_mul_left hdvd_nat)
  have hmax_ge : ((2 ^ k : ℕ) : ℝ) ≤ ((max q.num.natAbs q.den : ℕ) : ℝ) := by
    exact_mod_cast (hden_ge.trans (le_max_right _ _))
  rw [show (x : ℚ) / (2 : ℚ) ^ k = q from rfl, Rat.logHeight₁_eq_log_max]
  have h2k_pos : (0 : ℝ) < ((2 ^ k : ℕ) : ℝ) := by positivity
  calc (k : ℝ) * Real.log 2 = Real.log ((2 : ℝ) ^ k) := by rw [Real.log_pow]
    _ = Real.log ((2 ^ k : ℕ) : ℝ) := by push_cast; rfl
    _ ≤ Real.log ((max q.num.natAbs q.den : ℕ) : ℝ) := Real.log_le_log h2k_pos hmax_ge

/-- Rational specialization interface for `EffectiveMordell.Plane`:
every rational point `P : Fin 2 → ℚ` on `G(x, y) = 0` has coordinate heights bounded by `B`. -/
def RatPlaneCurveHeightBound (G : MvPolynomial (Fin 2) ℚ) (B : ℝ) : Prop :=
  ∀ P : Fin 2 → ℚ, MvPolynomial.eval P G = 0 → ∀ j : Fin 2, Height.logHeight₁ (P j) ≤ B

/-- **Conditional Binary-Float Precision Ceiling on Algebraic Curves (`EffectiveMordell` Bridge):**
under `RatPlaneCurveHeightBound G B`, no odd-mantissa dyadic point `(x₀ / 2^k₀, x₁ / 2^k₁)` with
bit-width `k₀ > B / Real.log 2` or `k₁ > B / Real.log 2` lies on `G(x, y) = 0`. -/
theorem mordell_plane_curve_dyadic_precision_ceiling
    {G : MvPolynomial (Fin 2) ℚ} {B : ℝ}
    (hMordell : RatPlaneCurveHeightBound G B)
    (x₀ x₁ : ℤ) (k₀ k₁ : ℕ) (hodd₀ : ¬ (2 : ℤ) ∣ x₀) (hodd₁ : ¬ (2 : ℤ) ∣ x₁)
    (hprec : B / Real.log 2 < (k₀ : ℝ) ∨ B / Real.log 2 < (k₁ : ℝ)) :
    MvPolynomial.eval ![(x₀ : ℚ) / (2 : ℚ) ^ k₀, (x₁ : ℚ) / (2 : ℚ) ^ k₁] G ≠ 0 := by
  intro heval
  have hlog2 : (0 : ℝ) < Real.log 2 := Real.log_pos (by norm_num)
  rcases hprec with hk0 | hk1
  · have hb := hMordell _ heval 0
    simp only [Matrix.cons_val_zero] at hb
    have hge := dyadic_logHeight₁_ge_bits x₀ k₀ hodd₀
    have hlt : B < (k₀ : ℝ) * Real.log 2 := (div_lt_iff₀ hlog2).mp hk0
    linarith
  · have hb := hMordell _ heval 1
    simp only [Matrix.cons_val_one, Matrix.cons_val_zero] at hb
    have hge := dyadic_logHeight₁_ge_bits x₁ k₁ hodd₁
    have hlt : B < (k₁ : ℝ) * Real.log 2 := (div_lt_iff₀ hlog2).mp hk1
    linarith

/-- **Exact `2`-Adic Product of a Dyadic `S`-Unit Vector:**
for any exponent tuple `e : Fin r → ℕ`, `∏ i, ‖2^(e i)‖₂ = (2^(∑ i, e i))⁻¹`. -/
theorem dyadic_sunit_two_adic_product {r : ℕ} (e : Fin r → ℕ) :
    (∏ i : Fin r, (padicNorm 2 ((2 : ℚ) ^ (e i)) : ℝ)) =
      ((2 : ℝ) ^ (∑ i : Fin r, e i))⁻¹ := by
  have hsingle : ∀ m : ℕ, (padicNorm 2 ((2 : ℚ) ^ m) : ℝ) = ((2 : ℝ) ^ m)⁻¹ := by
    intro m
    have h1 := dyadic_two_adic_norm_product 1 m (by decide)
    have hnorm1 : (padicNorm 2 ((1 : ℤ) : ℚ) : ℝ) = 1 := by simp
    rw [hnorm1, one_mul] at h1
    simpa using h1
  simp_rw [hsingle]
  rw [Finset.prod_inv_distrib, Finset.prod_pow_eq_pow_sum]

/-- **Linear Independence of Coordinate Walls + Cancellation Functional (`S`-Unit Frame):**
for `r = n + 1` and any vector `c : Fin (n + 1) → ℚ` with `c (Fin.last n) ≠ 0`, the `n + 1` forms
`e_0, ..., e_{n-1}, c` are linearly independent over `ℚ`. -/
theorem sunit_cancellation_forms_linearIndependent {n : ℕ} (c : Fin (n + 1) → ℚ)
    (hc : c (Fin.last n) ≠ 0) :
    let L : Fin (n + 1) → Fin (n + 1) → ℚ :=
      Fin.snoc (fun i : Fin n => Pi.single i.castSucc (1 : ℚ)) c
    LinearIndependent ℚ L := by
  intro L
  rw [Fintype.linearIndependent_iff]
  intro g hsum
  have hlast_eval : (∑ i : Fin (n + 1), g i • L i) (Fin.last n) = 0 := congrFun hsum (Fin.last n)
  rw [Finset.sum_apply, Fin.sum_univ_castSucc] at hlast_eval
  have hcast0 : (∑ i : Fin n, (g i.castSucc • L i.castSucc) (Fin.last n)) = 0 := by
    refine Finset.sum_eq_zero fun i _ => ?_
    simp only [L, Fin.snoc_castSucc, Pi.smul_apply, smul_eq_mul, Pi.single_apply,
      (Fin.castSucc_lt_last i).ne', ↓reduceIte, mul_zero]
  rw [hcast0, zero_add] at hlast_eval
  simp only [L, Fin.snoc_last, Pi.smul_apply, smul_eq_mul] at hlast_eval
  have hglast : g (Fin.last n) = 0 := (mul_eq_zero.mp hlast_eval).resolve_right hc
  intro i
  refine Fin.lastCases hglast (fun j => ?_) i
  have hj_eval : (∑ k : Fin (n + 1), g k • L k) j.castSucc = 0 := congrFun hsum j.castSucc
  rw [Finset.sum_apply, Fin.sum_univ_castSucc, hglast, zero_smul, Pi.zero_apply, add_zero] at hj_eval
  rw [Finset.sum_eq_single j] at hj_eval
  · simpa [L, Fin.snoc_castSucc, Pi.single_apply] using hj_eval
  · intro b _ hbj
    have hne : j.castSucc ≠ b.castSucc := fun h => hbj (Fin.castSucc_inj.mp h).symm
    simp [L, Fin.snoc_castSucc, hne]
  · intro hnot; exact absurd (Finset.mem_univ j) hnot

/-- Rational specialization interface for `EffectiveSubspace` at `T = {2}`. -/
def RatTwoAdicSubspaceBound (r : ℕ) (L : Fin r → Fin r → ℚ) (ε H₀ B_y : ℝ) : Prop :=
  LinearIndependent ℚ L →
  ∀ x : Fin r → ℚ, x ≠ 0 →
    let infNorm : ℝ := ⨆ i : Fin r, |(x i : ℝ)|
    let twoNorm : ℝ := ⨆ i : Fin r, (padicNorm 2 (x i) : ℝ)
    let lhs : ℝ :=
      (∏ i : Fin r, |(L i ⬝ᵥ x : ℚ)| / infNorm) *
        (∏ i : Fin r, (padicNorm 2 (L i ⬝ᵥ x) : ℝ) / twoNorm)
    lhs ≤ Real.exp (-(r + ε) * Height.logHeight x) →
    H₀ < Height.logHeight x →
    ∃ y : Fin r → ℚ, y ≠ 0 ∧ y ⬝ᵥ x = 0 ∧ Height.logHeight y ≤ B_y

/-- **Conditional Higher-Dimensional `S`-Unit Cancellation Hyperplane Collapse:**
for an `(n + 1)`-term dyadic power vector `x i = 2^(e i)` with cancellation functional `c`
(`c (Fin.last n) ≠ 0`), `RatTwoAdicSubspaceBound` forces any abnormally tight high-exponent
cancellation onto a low-height rational dependence `∑ i, y i * 2^(e i) = 0`. -/
theorem dyadic_sunit_cancellation_forces_hyperplane {n : ℕ}
    (c : Fin (n + 1) → ℚ) (hc : c (Fin.last n) ≠ 0)
    (ε H₀ B_y : ℝ)
    (hSub : RatTwoAdicSubspaceBound (n + 1)
      (Fin.snoc (fun i : Fin n => Pi.single i.castSucc (1 : ℚ)) c) ε H₀ B_y)
    (e : Fin (n + 1) → ℕ)
    (hle :
      let L := Fin.snoc (fun i : Fin n => Pi.single i.castSucc (1 : ℚ)) c
      let x : Fin (n + 1) → ℚ := fun i => (2 : ℚ) ^ (e i)
      (∏ i : Fin (n + 1), |(L i ⬝ᵥ x : ℚ)| / (⨆ j : Fin (n + 1), |(x j : ℝ)|)) *
        (∏ i : Fin (n + 1), (padicNorm 2 (L i ⬝ᵥ x) : ℝ) / (⨆ j : Fin (n + 1), (padicNorm 2 (x j) : ℝ))) ≤
        Real.exp (-(((n + 1 : ℕ) : ℝ) + ε) * Height.logHeight x))
    (hlt : H₀ < Height.logHeight (fun i : Fin (n + 1) => (2 : ℚ) ^ (e i))) :
    ∃ y : Fin (n + 1) → ℚ, y ≠ 0 ∧
      (∑ i : Fin (n + 1), y i * (2 : ℚ) ^ (e i) = 0) ∧
      Height.logHeight y ≤ B_y := by
  have hx0 : (fun i : Fin (n + 1) => (2 : ℚ) ^ (e i)) ≠ 0 := by
    intro h0
    have h := congrFun h0 0
    exact (pow_ne_zero (e 0) (by norm_num : (2 : ℚ) ≠ 0)) h
  obtain ⟨y, hy0, hyx, hyh⟩ := hSub (sunit_cancellation_forms_linearIndependent c hc)
    (fun i => (2 : ℚ) ^ (e i)) hx0 hle hlt
  exact ⟨y, hy0, hyx, hyh⟩

/-- Canonical bundle degree `2m - d` of a smooth complete intersection of `m` quadrics in `ℙ^{d-1}`. -/
def quadricSteeringCanonicalDeg (d m : ℕ) : ℤ :=
  2 * (m : ℤ) - (d : ℤ)

/-- Genus of a smooth complete-intersection curve of `m` quadrics in `ℙ^{m+1}` (`d = m + 2`,
degree `2^m`, `2g - 2 = (m - 2) 2^m`, valid for `m ≥ 2`; at `m = 1`, genus is `0`). -/
def quadricCurveGenus (m : ℕ) : ℕ :=
  if m ≤ 1 then 0 else 1 + (m - 2) * 2 ^ (m - 1)

/-- The canonical bundle of `m` quadrics in `ℙ^{d-1}` is ample iff `d < 2 * m`. -/
theorem quadric_steering_canonical_pos_iff (d m : ℕ) :
    0 < quadricSteeringCanonicalDeg d m ↔ d < 2 * m := by
  unfold quadricSteeringCanonicalDeg
  omega

/-- **Exact Genus `0 → 1 → 5` Complete-Intersection Quadric Trichotomy:**
- `m = 1` in `ℙ²`: genus `0` (rational conic);
- `m = 2` in `ℙ³`: genus `1` (elliptic curve);
- `m ≥ 3` in `ℙ^{m+1}`: genus `≥ 5` (hyperbolic regime). -/
theorem quadric_steering_genus_trichotomy :
    quadricCurveGenus 1 = 0 ∧
    quadricCurveGenus 2 = 1 ∧
    quadricCurveGenus 3 = 5 ∧
    (∀ m : ℕ, 3 ≤ m → 5 ≤ quadricCurveGenus m) := by
  refine ⟨by decide, by decide, by decide, fun m hm => ?_⟩
  unfold quadricCurveGenus
  rw [if_neg (by omega)]
  have h1 : 1 ≤ m - 2 := by omega
  have h2 : 4 ≤ 2 ^ (m - 1) := by
    have : 2 ≤ m - 1 := by omega
    calc 4 = 2 ^ 2 := by norm_num
      _ ≤ 2 ^ (m - 1) := Nat.pow_le_pow_right (by norm_num) this
  nlinarith

/-- **Unconditional Projective Dyadic Height Lower Bound (`ℙ^{r-1}(ℚ)`):**
for any projective rational vector `x : Fin r → ℚ` normalized with a unit coordinate `x i₀ = 1`
and an odd-mantissa dyadic coordinate `x i₁ = u / 2^k`,
`k * Real.log 2 ≤ Height.logHeight x`. -/
theorem dyadic_proj_height_ge_bits {r : ℕ} (x : Fin r → ℚ) (i₀ i₁ : Fin r)
    (h0 : x i₀ = 1) (u : ℤ) (k : ℕ) (hodd : ¬ (2 : ℤ) ∣ u)
    (h1 : x i₁ = (u : ℚ) / (2 : ℚ) ^ k) :
    (k : ℝ) * Real.log 2 ≤ Height.logHeight x := by
  have hcomp : x ∘ ![i₁, i₀] = ![x i₁, (1 : ℚ)] := by
    ext j
    fin_cases j
    · rfl
    · simp [h0]
  have hle1 : Height.logHeight₁ (x i₁) ≤ Height.logHeight x := by
    have h := Height.logHeight_comp_le ![i₁, i₀] x
    rw [hcomp] at h
    rw [Height.logHeight₁_eq_log_mulHeight₁, Height.mulHeight₁_eq_mulHeight]
    rwa [Height.logHeight_eq_log_mulHeight] at h
  exact (dyadic_logHeight₁_ge_bits u k hodd).trans (h1 ▸ hle1)

end DyadicRidoutAndSubspaceCorners

/-! ## Part IV — Arbitrary-Period `P`-Step Low-Rank Householder Recurrences, Fermat-Prime Modular Coercivity, `abc` Dyadic Power Walls & Polynomial-Value Rigidity -/

section PeriodicDeltaNetCollapse

/-- Explicit rank-one gated Householder matrix state update
`S' = α • S * (1 - β • (k ⊗ k)) + β • (val ⊗ k)`. -/
def deltaMemMatrixUpdate {dv dk : ℕ} (α β : ℝ) (k : Fin dk → ℝ) (val : Fin dv → ℝ)
    (S : Matrix (Fin dv) (Fin dk) ℝ) : Matrix (Fin dv) (Fin dk) ℝ :=
  (α • S) * (1 - β • Matrix.vecMulVec k k) + β • Matrix.vecMulVec val k

private theorem vecMulVec_mul_vecMulVec_eq {dv dk : ℕ}
    (u : Fin dv → ℝ) (k : Fin dk → ℝ) :
    Matrix.vecMulVec u k * Matrix.vecMulVec k k = (k ⬝ᵥ k) • Matrix.vecMulVec u k := by
  ext i j
  simp only [Matrix.mul_apply, Matrix.vecMulVec_apply, Matrix.smul_apply, smul_eq_mul, dotProduct]
  calc ∑ t : Fin dk, u i * k t * (k t * k j)
      = ∑ t : Fin dk, (k t * k t) * (u i * k j) :=
        Finset.sum_congr rfl fun t _ => by ring
    _ = (∑ t : Fin dk, k t * k t) * (u i * k j) := (Finset.sum_mul _ _ _).symm

/-- Exact rank-1 quadratic minimal identity for `P = 1 - β (k ⊗ k)`:
`P² = (2 - β ‖k‖²) • P - (1 - β ‖k‖²) • 1` in arbitrary dimension `dk`. -/
theorem deltaProj_sq_identity {dk : ℕ} (β : ℝ) (k : Fin dk → ℝ) :
    let P : Matrix (Fin dk) (Fin dk) ℝ := 1 - β • Matrix.vecMulVec k k
    let lam : ℝ := β * (k ⬝ᵥ k)
    P * P = (2 - lam) • P - (1 - lam) • (1 : Matrix (Fin dk) (Fin dk) ℝ) := by
  intro P lam
  have hkk : Matrix.vecMulVec k k * Matrix.vecMulVec k k = (k ⬝ᵥ k) • Matrix.vecMulVec k k :=
    vecMulVec_mul_vecMulVec_eq k k
  ext i j
  simp only [P, lam, sub_mul, mul_sub, one_mul, mul_one, Matrix.smul_mul, Matrix.mul_smul,
    hkk, smul_smul, Matrix.sub_apply, Matrix.smul_apply, Matrix.one_apply, smul_eq_mul]
  ring

/-- **Dimension-Independent 2-Step Matrix Identity for `deltaMemMatrixUpdate`:**
`S(t + 2) = α(2 - λ) S(t + 1) - α²(1 - λ) S(t) + (1 - α) β (val ⊗ k)`. -/
theorem deltaMemMatrixUpdate_two_step_identity {dv dk : ℕ}
    (α β : ℝ) (k : Fin dk → ℝ) (val : Fin dv → ℝ) (S0 : Matrix (Fin dv) (Fin dk) ℝ) (t : ℕ) :
    let S := fun n => (deltaMemMatrixUpdate α β k val)^[n] S0
    let lam := β * (k ⬝ᵥ k)
    S (t + 2) = (α * (2 - lam)) • S (t + 1) - (α ^ 2 * (1 - lam)) • S t +
      ((1 - α) * β) • Matrix.vecMulVec val k := by
  intro S lam
  set P : Matrix (Fin dk) (Fin dk) ℝ := 1 - β • Matrix.vecMulVec k k
  set B : Matrix (Fin dv) (Fin dk) ℝ := β • Matrix.vecMulVec val k
  have hS1 : S (t + 1) = (α • S t) * P + B := by
    simp only [S, Function.iterate_succ_apply', deltaMemMatrixUpdate, P, B]
  have hS2 : S (t + 2) = (α • S (t + 1)) * P + B := by
    simp only [S, Function.iterate_succ_apply', deltaMemMatrixUpdate, P, B]
  have hBP : B * P = (1 - lam) • B := by
    have hvk := vecMulVec_mul_vecMulVec_eq val k
    simp only [B, P, lam, Matrix.smul_mul, Matrix.mul_sub, Matrix.mul_one, Matrix.mul_smul,
      hvk, smul_smul]
    ext i j
    simp only [Matrix.sub_apply, Matrix.smul_apply, smul_eq_mul]
    ring
  have hP2 : P * P = (2 - lam) • P - (1 - lam) • (1 : Matrix (Fin dk) (Fin dk) ℝ) :=
    deltaProj_sq_identity β k
  simp only [hS2, hS1, smul_add, Matrix.add_mul, Matrix.smul_mul, Matrix.mul_assoc, hP2, hBP]
  ext i j
  simp only [Matrix.add_apply, Matrix.sub_apply, Matrix.smul_apply, Matrix.mul_sub,
    Matrix.mul_smul, Matrix.mul_one, smul_eq_mul, B]
  ring

/-- **Ungated (`α = 1`) Dimension-Independent Order-2 Recurrence:**
the write term cancels identically and `y(t) = c ⬝ᵥ (S(t) *ᵥ q)` obeys
`y(t + 2) = (2 - λ) y(t + 1) - (1 - λ) y(t)` (`λ = β (k ⬝ᵥ k)`). -/
theorem ungated_deltaNet_order2_recurrence {dv dk : ℕ}
    (β : ℝ) (k q : Fin dk → ℝ) (val c : Fin dv → ℝ) (S0 : Matrix (Fin dv) (Fin dk) ℝ) (t : ℕ) :
    let S := fun n => (deltaMemMatrixUpdate 1 β k val)^[n] S0
    let lam := β * (k ⬝ᵥ k)
    c ⬝ᵥ ((S (t + 2)).mulVec q) =
      (2 - lam) * (c ⬝ᵥ ((S (t + 1)).mulVec q)) - (1 - lam) * (c ⬝ᵥ ((S t).mulVec q)) := by
  intro S lam
  have hmat := deltaMemMatrixUpdate_two_step_identity 1 β k val S0 t
  dsimp only at hmat
  simp only [sub_self, zero_mul, zero_smul, add_zero, one_mul, one_pow] at hmat
  dsimp only [S, lam]
  rw [hmat, Matrix.sub_mulVec, Matrix.smul_mulVec, Matrix.smul_mulVec,
    dotProduct_sub, dotProduct_smul, dotProduct_smul, smul_eq_mul, smul_eq_mul]

/-- **Gated (Arbitrary `α : ℝ`) Dimension-Independent Order-3 Annihilator:**
`y(t) = c ⬝ᵥ (S(t) *ᵥ q)` is annihilated by
`(X - 1) * (X - C α) * (X - C (α * (1 - β (k ⬝ᵥ k))))`. -/
theorem gated_deltaNet_order3_annihilated {dv dk : ℕ}
    (α β : ℝ) (k q : Fin dk → ℝ) (val c : Fin dv → ℝ) (S0 : Matrix (Fin dv) (Fin dk) ℝ) (t : ℕ) :
    let lam := β * (k ⬝ᵥ k)
    let P : Polynomial ℝ :=
      (Polynomial.X - 1) * (Polynomial.X - Polynomial.C α) *
        (Polynomial.X - Polynomial.C (α * (1 - lam)))
    evalShift P (fun n => c ⬝ᵥ (((deltaMemMatrixUpdate α β k val)^[n] S0).mulVec q)) t = 0 := by
  intro lam P
  set y : ℕ → ℝ := fun n => c ⬝ᵥ (((deltaMemMatrixUpdate α β k val)^[n] S0).mulVec q)
  set Q : Polynomial ℝ :=
    Polynomial.X ^ 2 - Polynomial.C (α * (2 - lam)) * Polynomial.X +
      Polynomial.C (α ^ 2 * (1 - lam))
  have hP : P = (Polynomial.X - 1) * Q := by
    dsimp only [P, Q]
    rw [mul_assoc]
    congr 1
    have h1 : Polynomial.C (α * (2 - lam)) = Polynomial.C α + Polynomial.C (α * (1 - lam)) := by
      rw [← map_add]; congr 1; ring
    have h2 : Polynomial.C (α ^ 2 * (1 - lam)) = Polynomial.C α * Polynomial.C (α * (1 - lam)) := by
      rw [← map_mul]; congr 1; ring
    rw [h1, h2]
    ring
  have hQy : ∀ n : ℕ, evalShift Q y n = ((1 - α) * β) * (c ⬝ᵥ ((Matrix.vecMulVec val k).mulVec q)) := by
    intro n
    dsimp only [Q]
    rw [evalShift_add, evalShift_sub, pow_two, evalShift_mul, evalShift_X, evalShift_X,
      evalShift_C_mul, evalShift_X, evalShift_C]
    have hmat := deltaMemMatrixUpdate_two_step_identity α β k val S0 n
    dsimp only at hmat
    have hy2 : y (n + 1 + 1) =
        (α * (2 - lam)) * y (n + 1) - (α ^ 2 * (1 - lam)) * y n +
          ((1 - α) * β) * (c ⬝ᵥ ((Matrix.vecMulVec val k).mulVec q)) := by
      have harg : n + 1 + 1 = n + 2 := by omega
      dsimp only [y, lam]
      rw [harg, hmat, Matrix.add_mulVec, Matrix.sub_mulVec, Matrix.smul_mulVec,
        Matrix.smul_mulVec, Matrix.smul_mulVec, dotProduct_add, dotProduct_sub,
        dotProduct_smul, dotProduct_smul, dotProduct_smul, smul_eq_mul, smul_eq_mul, smul_eq_mul]
    rw [hy2]
    ring
  rw [hP, evalShift_mul, evalShift_sub, evalShift_X, evalShift_one, hQy (t + 1), hQy t, sub_self]

/-- **Separability of Distinct-Eigenvalue Order-3 Linear Factors:**
three pairwise-distinct nonzero rational roots `r₀, r₁, r₂` yield a separable monic cubic with
nonzero constant term. -/
theorem cubic_distinct_nonzero_roots_separable (r₀ r₁ r₂ : ℚ)
    (h01 : r₀ ≠ r₁) (h02 : r₀ ≠ r₂) (h12 : r₁ ≠ r₂)
    (hz0 : r₀ ≠ 0) (hz1 : r₁ ≠ 0) (hz2 : r₂ ≠ 0) :
    let P : Polynomial ℚ :=
      (Polynomial.X - Polynomial.C r₀) * (Polynomial.X - Polynomial.C r₁) *
        (Polynomial.X - Polynomial.C r₂)
    P.Separable ∧ P.coeff 0 ≠ 0 := by
  intro P
  have hcop : ∀ a b : ℚ, a ≠ b →
      IsCoprime (Polynomial.X - Polynomial.C a) (Polynomial.X - Polynomial.C b) := by
    intro a b hab
    refine ⟨Polynomial.C ((b - a)⁻¹), -Polynomial.C ((b - a)⁻¹), ?_⟩
    have hba : b - a ≠ 0 := sub_ne_zero.mpr hab.symm
    calc Polynomial.C (b - a)⁻¹ * (Polynomial.X - Polynomial.C a) +
          -Polynomial.C (b - a)⁻¹ * (Polynomial.X - Polynomial.C b)
        = Polynomial.C (b - a)⁻¹ * (Polynomial.C b - Polynomial.C a) := by ring
      _ = Polynomial.C (b - a)⁻¹ * Polynomial.C (b - a) := by rw [← map_sub]
      _ = Polynomial.C ((b - a)⁻¹ * (b - a)) := by rw [← map_mul]
      _ = 1 := by rw [inv_mul_cancel₀ hba, map_one]
  have hsep_lin : ∀ a : ℚ, (Polynomial.X - Polynomial.C a).Separable :=
    fun a => Polynomial.separable_X_sub_C
  constructor
  · dsimp only [P]
    refine ((hsep_lin r₀).mul (hsep_lin r₁) (hcop r₀ r₁ h01)).mul (hsep_lin r₂) ?_
    exact (hcop r₀ r₂ h02).mul_left (hcop r₁ r₂ h12)
  · dsimp only [P]
    rw [Polynomial.coeff_zero_eq_eval_zero]
    simp only [Polynomial.eval_mul, Polynomial.eval_sub, Polynomial.eval_X, Polynomial.eval_C,
      zero_sub]
    exact mul_ne_zero (mul_ne_zero (neg_ne_zero.mpr hz0) (neg_ne_zero.mpr hz1))
      (neg_ne_zero.mpr hz2)

/-- **Core Intertwining Identity:** for `M = I - K * C * Kᵀ` and reduced `P × P` cycle operator
`T' = aBar • (I_P - (Kᵀ * K) * C)`, left multiplication by `Kᵀ` intertwines `aBar • M` with `T'`. -/
theorem lowRank_intertwine_step {dk P : ℕ} (aBar : ℝ)
    (K : Matrix (Fin dk) (Fin P) ℝ) (C : Matrix (Fin P) (Fin P) ℝ) :
    Kᵀ * (aBar • ((1 : Matrix (Fin dk) (Fin dk) ℝ) - K * C * Kᵀ)) =
      (aBar • ((1 : Matrix (Fin P) (Fin P) ℝ) - (Kᵀ * K) * C)) * Kᵀ := by
  simp only [Matrix.mul_smul, Matrix.smul_mul, Matrix.mul_sub, Matrix.sub_mul,
    Matrix.mul_one, Matrix.one_mul, Matrix.mul_assoc]

/-- Power intertwining `Kᵀ * (aBar • M)^n = (T')^n * Kᵀ` for every `n : ℕ`. -/
theorem lowRank_intertwine_pow {dk P : ℕ} (aBar : ℝ)
    (K : Matrix (Fin dk) (Fin P) ℝ) (C : Matrix (Fin P) (Fin P) ℝ) (n : ℕ) :
    Kᵀ * (aBar • ((1 : Matrix (Fin dk) (Fin dk) ℝ) - K * C * Kᵀ)) ^ n =
      (aBar • ((1 : Matrix (Fin P) (Fin P) ℝ) - (Kᵀ * K) * C)) ^ n * Kᵀ := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [pow_succ, pow_succ, ← Matrix.mul_assoc, ih, Matrix.mul_assoc,
      lowRank_intertwine_step, ← Matrix.mul_assoc]

/-- Polynomial intertwining `Kᵀ * aeval (aBar • M) p = aeval T' p * Kᵀ` for every `p : ℝ[X]`. -/
theorem lowRank_intertwine_aeval {dk P : ℕ} (aBar : ℝ)
    (K : Matrix (Fin dk) (Fin P) ℝ) (C : Matrix (Fin P) (Fin P) ℝ) (p : ℝ[X]) :
    Kᵀ * Polynomial.aeval (aBar • ((1 : Matrix (Fin dk) (Fin dk) ℝ) - K * C * Kᵀ)) p =
      Polynomial.aeval (aBar • ((1 : Matrix (Fin P) (Fin P) ℝ) - (Kᵀ * K) * C)) p * Kᵀ := by
  refine Polynomial.induction_on' p (fun p q hp hq => ?_) (fun n a => ?_)
  · simp only [map_add, Matrix.mul_add, Matrix.add_mul, hp, hq]
  · simp only [Polynomial.aeval_monomial, Algebra.algebraMap_eq_smul_one,
      Matrix.smul_mul, Matrix.mul_smul, Matrix.one_mul,
      lowRank_intertwine_pow]

/-- **Master Low-Rank Characteristic Annihilation Theorem:**
the degree-`P` monic characteristic polynomial of the `P × P` Gram–Schur matrix
`T' = aBar • (I_P - (Kᵀ * K) * C)` annihilates `Kᵀ` under `aBar • M = aBar • (I - K C Kᵀ)`,
independently of the ambient key dimension `dk`. -/
theorem lowRank_charpoly_annihilates_transpose {dk P : ℕ} (aBar : ℝ)
    (K : Matrix (Fin dk) (Fin P) ℝ) (C : Matrix (Fin P) (Fin P) ℝ) :
    let M : Matrix (Fin dk) (Fin dk) ℝ := 1 - K * C * Kᵀ
    let T' : Matrix (Fin P) (Fin P) ℝ := aBar • (1 - (Kᵀ * K) * C)
    Kᵀ * Polynomial.aeval (aBar • M) T'.charpoly = 0 := by
  intro M T'
  rw [lowRank_intertwine_aeval, Matrix.aeval_self_charpoly, Matrix.zero_mul]

private theorem evalShift_monomial_eq {R : Type*} [CommRing R] (n : ℕ) (a : R) (f : ℕ → R) (t : ℕ) :
    evalShift (Polynomial.monomial n a) f t = a * f (t + n) := by
  rw [← Polynomial.C_mul_X_pow_eq_monomial, evalShift_mul, evalShift_C]
  congr 1
  induction n generalizing t with
  | zero => simp [evalShift_one]
  | succ k ih =>
    rw [pow_succ', evalShift_mul, evalShift_X, ih]
    ring_nf

/-- Shift-operator evaluation on any right-linear matrix orbit `W (t + 1) = W t * A`
matches matrix polynomial evaluation `aeval A p` on the right. -/
theorem evalShift_matrix_orbit {dv dk : ℕ}
    (W : ℕ → Matrix (Fin dv) (Fin dk) ℝ) (A : Matrix (Fin dk) (Fin dk) ℝ)
    (hstep : ∀ t, W (t + 1) = W t * A) (c : Fin dv → ℝ) (q : Fin dk → ℝ)
    (p : ℝ[X]) :
    ∀ t, evalShift p (fun n => c ⬝ᵥ ((W n).mulVec q)) t =
      c ⬝ᵥ ((W t * Polynomial.aeval A p).mulVec q) := by
  have hpow : ∀ k t, W (t + k) = W t * A ^ k := by
    intro k
    induction k with
    | zero => intro t; simp
    | succ k ih =>
      intro t
      rw [← Nat.add_assoc, hstep, ih, pow_succ, Matrix.mul_assoc]
  refine Polynomial.induction_on' p (fun p₁ p₂ hp₁ hp₂ t => ?_) (fun n a t => ?_)
  · rw [evalShift_add, map_add, Matrix.mul_add, Matrix.add_mulVec, dotProduct_add, hp₁, hp₂]
  · rw [evalShift_monomial_eq, Polynomial.aeval_monomial, Algebra.algebraMap_eq_smul_one,
      Matrix.smul_mul, Matrix.one_mul, Matrix.mul_smul, ← hpow n t, Matrix.smul_mulVec,
      dotProduct_smul, smul_eq_mul]

/-- Rank-one Householder step `I - β k kᵀ`. -/
def householderStep {dk : ℕ} (β : ℝ) (k : Fin dk → ℝ) : Matrix (Fin dk) (Fin dk) ℝ :=
  1 - β • Matrix.vecMulVec k k

/-- Partial product of the first `m` steps (`m ≤ P`) of a `P`-step periodic Householder cycle. -/
def householderPrefix {dk P : ℕ} (β : Fin P → ℝ) (k : Fin P → Fin dk → ℝ) :
    ∀ m : ℕ, m ≤ P → Matrix (Fin dk) (Fin dk) ℝ
  | 0, _ => 1
  | m + 1, hm =>
      householderPrefix β k m (Nat.le_of_succ_le hm) *
        householderStep (β ⟨m, hm⟩) (k ⟨m, hm⟩)

theorem vecMulVec_eq_K_single_KT {dk P : ℕ} (k : Fin P → Fin dk → ℝ) (j : Fin P) :
    let K : Matrix (Fin dk) (Fin P) ℝ := Matrix.of (fun i r => k r i)
    Matrix.vecMulVec (k j) (k j) = K * Matrix.single j j (1 : ℝ) * Kᵀ := by
  intro K
  ext a b
  simp only [Matrix.vecMulVec_apply, Matrix.mul_apply, Matrix.transpose_apply,
    Matrix.of_apply, Matrix.single, K]
  rw [Finset.sum_eq_single j]
  · rw [Finset.sum_eq_single j]
    · simp
    · intro r _ hr; simp [hr.symm]
    · intro h; exact absurd (Finset.mem_univ j) h
  · intro r _ hr
    simp [hr.symm]
  · intro h; exact absurd (Finset.mem_univ j) h

/-- Every `m`-step Householder prefix (`m ≤ P`) factors as `1 - K * C * Kᵀ` for some `P × P` matrix `C`. -/
theorem householderPrefix_exists_factor {dk P : ℕ} (β : Fin P → ℝ) (k : Fin P → Fin dk → ℝ) :
    ∀ (m : ℕ) (hm : m ≤ P),
      let K : Matrix (Fin dk) (Fin P) ℝ := Matrix.of (fun i r => k r i)
      ∃ C : Matrix (Fin P) (Fin P) ℝ, householderPrefix β k m hm = 1 - K * C * Kᵀ := by
  intro m
  induction m with
  | zero =>
    intro _
    refine ⟨0, ?_⟩
    simp [householderPrefix]
  | succ m ih =>
    intro hm
    rcases ih (Nat.le_of_succ_le hm) with ⟨C, hC⟩
    let K : Matrix (Fin dk) (Fin P) ℝ := Matrix.of (fun i r => k r i)
    let j : Fin P := ⟨m, hm⟩
    let E : Matrix (Fin P) (Fin P) ℝ := β j • Matrix.single j j (1 : ℝ)
    refine ⟨C + E - C * (Kᵀ * K) * E, ?_⟩
    show householderPrefix β k m (Nat.le_of_succ_le hm) * householderStep (β j) (k j) =
      1 - K * (C + E - C * (Kᵀ * K) * E) * Kᵀ
    rw [hC, householderStep, vecMulVec_eq_K_single_KT k j]
    simp only [K, E, Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_add, Matrix.add_mul,
      Matrix.mul_one, Matrix.one_mul, Matrix.mul_smul, Matrix.smul_mul, Matrix.mul_assoc]
    ext a b
    simp only [Matrix.sub_apply, Matrix.add_apply, Matrix.smul_apply, smul_eq_mul]
    ring

/-- **Arbitrary-Period `P`-Step Ungated Collapse (Order `P + 1`, Independent of `dv, dk`):**
for any dimensions `dv × dk`, any `P`-step Householder cycle `M = 1 - K C Kᵀ`, and any cycle write
bias `B = U * Kᵀ`, the cycle-sampled readout `y(t) = cᵀ S_t q` is annihilated by the monic
degree-`(P + 1)` polynomial `T'.charpoly * (X - 1)`, where `T' = I_P - (Kᵀ K) C`. -/
theorem periodic_ungated_deltaNet_order_P_plus_1 {dv dk P : ℕ}
    (K : Matrix (Fin dk) (Fin P) ℝ) (C : Matrix (Fin P) (Fin P) ℝ)
    (U : Matrix (Fin dv) (Fin P) ℝ) (S0 : Matrix (Fin dv) (Fin dk) ℝ)
    (c : Fin dv → ℝ) (q : Fin dk → ℝ) :
    let M : Matrix (Fin dk) (Fin dk) ℝ := 1 - K * C * Kᵀ
    let B : Matrix (Fin dv) (Fin dk) ℝ := U * Kᵀ
    let S : ℕ → Matrix (Fin dv) (Fin dk) ℝ := fun n => (fun X => X * M + B)^[n] S0
    let y : ℕ → ℝ := fun n => c ⬝ᵥ ((S n).mulVec q)
    let T' : Matrix (Fin P) (Fin P) ℝ := 1 - (Kᵀ * K) * C
    let ann : ℝ[X] := T'.charpoly * (Polynomial.X - 1)
    ann.Monic ∧ ann.natDegree = P + 1 ∧ ∀ t, evalShift ann y t = 0 := by
  intro M B S y T' ann
  have hX1 : (Polynomial.X - (1 : ℝ[X])).Monic := by
    rw [← map_one Polynomial.C]
    exact Polynomial.monic_X_sub_C 1
  have hmon : ann.Monic := (Matrix.charpoly_monic T').mul hX1
  have hdeg : ann.natDegree = P + 1 := by
    dsimp only [ann]
    rw [Polynomial.natDegree_mul (Matrix.charpoly_monic T').ne_zero hX1.ne_zero,
      Matrix.charpoly_natDegree_eq_dim T', Fintype.card_fin,
      ← map_one Polynomial.C, Polynomial.natDegree_X_sub_C]
  refine ⟨hmon, hdeg, fun t => ?_⟩
  let W : ℕ → Matrix (Fin dv) (Fin dk) ℝ := fun n => S (n + 1) - S n
  have hSsucc : ∀ n, S (n + 1) = S n * M + B := fun n => by
    simp only [S, Function.iterate_succ_apply']
  have hWstep : ∀ n, W (n + 1) = W n * M := fun n => by
    dsimp only [W]
    rw [hSsucc (n + 1), hSsucc n]
    simp only [Matrix.sub_mul, add_sub_add_right_eq_sub]
  have hWfac : ∀ n, W n = (U - S n * K * C) * Kᵀ := fun n => by
    dsimp only [W]
    rw [hSsucc n]
    simp only [M, B, Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_one, Matrix.mul_assoc]
    abel
  have hshift1 : evalShift (Polynomial.X - 1) y = fun n => c ⬝ᵥ ((W n).mulVec q) := by
    funext n
    rw [evalShift_sub, evalShift_X, evalShift_one]
    simp only [y, W, Matrix.sub_mulVec, dotProduct_sub]
  dsimp only [ann]
  rw [evalShift_mul, hshift1]
  have horb := evalShift_matrix_orbit W M hWstep c q T'.charpoly t
  rw [horb, hWfac t, Matrix.mul_assoc]
  have hann := lowRank_charpoly_annihilates_transpose (1 : ℝ) K C
  simp only [one_smul] at hann
  rw [hann, Matrix.mul_zero, Matrix.zero_mulVec, dotProduct_zero]

/-- **Arbitrary-Period `P`-Step Gated Collapse (Order `P + 2`, Independent of `dv, dk`):**
for any dimensions `dv × dk`, any scalar cycle gate product `aBar : ℝ`, any `P`-step Householder
cycle `M = 1 - K C Kᵀ`, and any bias matrix `B`, every scalar readout `y(t) = cᵀ S_t q` is
annihilated by the monic degree-`(P + 2)` polynomial `T'.charpoly * (X - C aBar) * (X - 1)`,
where `T' = aBar • (I_P - (Kᵀ K) C)`. -/
theorem periodic_gated_deltaNet_order_P_plus_2 {dv dk P : ℕ}
    (aBar : ℝ) (K : Matrix (Fin dk) (Fin P) ℝ) (C : Matrix (Fin P) (Fin P) ℝ)
    (B S0 : Matrix (Fin dv) (Fin dk) ℝ)
    (c : Fin dv → ℝ) (q : Fin dk → ℝ) :
    let M : Matrix (Fin dk) (Fin dk) ℝ := 1 - K * C * Kᵀ
    let S : ℕ → Matrix (Fin dv) (Fin dk) ℝ := fun n => (fun X => (aBar • X) * M + B)^[n] S0
    let y : ℕ → ℝ := fun n => c ⬝ᵥ ((S n).mulVec q)
    let T' : Matrix (Fin P) (Fin P) ℝ := aBar • (1 - (Kᵀ * K) * C)
    let ann : ℝ[X] := T'.charpoly * (Polynomial.X - Polynomial.C aBar) * (Polynomial.X - 1)
    ann.Monic ∧ ann.natDegree = P + 2 ∧ ∀ t, evalShift ann y t = 0 := by
  intro M S y T' ann
  have hX1 : (Polynomial.X - (1 : ℝ[X])).Monic := by
    rw [← map_one Polynomial.C]
    exact Polynomial.monic_X_sub_C 1
  have hmon1 : (T'.charpoly * (Polynomial.X - Polynomial.C aBar)).Monic :=
    (Matrix.charpoly_monic T').mul (Polynomial.monic_X_sub_C aBar)
  have hmon : ann.Monic := hmon1.mul hX1
  have hdeg : ann.natDegree = P + 2 := by
    dsimp only [ann]
    rw [Polynomial.natDegree_mul hmon1.ne_zero hX1.ne_zero,
      Polynomial.natDegree_mul (Matrix.charpoly_monic T').ne_zero
        (Polynomial.monic_X_sub_C aBar).ne_zero,
      Matrix.charpoly_natDegree_eq_dim T', Fintype.card_fin,
      Polynomial.natDegree_X_sub_C, ← map_one Polynomial.C, Polynomial.natDegree_X_sub_C]
  refine ⟨hmon, hdeg, fun t => ?_⟩
  let A : Matrix (Fin dk) (Fin dk) ℝ := aBar • M
  let D : ℕ → Matrix (Fin dv) (Fin dk) ℝ := fun n => S (n + 1) - S n
  let W : ℕ → Matrix (Fin dv) (Fin dk) ℝ := fun n => D (n + 1) - aBar • D n
  have hSsucc : ∀ n, S (n + 1) = S n * A + B := fun n => by
    simp only [S, A, Function.iterate_succ_apply', Matrix.smul_mul, Matrix.mul_smul]
  have hDstep : ∀ n, D (n + 1) = D n * A := fun n => by
    dsimp only [D]
    rw [hSsucc (n + 1), hSsucc n]
    simp only [Matrix.sub_mul, add_sub_add_right_eq_sub]
  have hWstep : ∀ n, W (n + 1) = W n * A := fun n => by
    dsimp only [W]
    rw [Matrix.sub_mul, Matrix.smul_mul, hDstep (n + 1), hDstep n]
  have hWfac : ∀ n, W n = (-(aBar • (D n * K * C))) * Kᵀ := fun n => by
    dsimp only [W]
    rw [hDstep n]
    simp only [A, M, Matrix.mul_smul, Matrix.mul_sub, Matrix.mul_one,
      Matrix.neg_mul, Matrix.smul_mul, Matrix.mul_assoc, smul_sub, sub_sub_cancel_left]
  have hshift1 : evalShift (Polynomial.X - 1) y = fun n => c ⬝ᵥ ((D n).mulVec q) := by
    funext n
    rw [evalShift_sub, evalShift_X, evalShift_one]
    simp only [y, D, Matrix.sub_mulVec, dotProduct_sub]
  have hshift2 : evalShift (Polynomial.X - Polynomial.C aBar)
      (fun n => c ⬝ᵥ ((D n).mulVec q)) = fun n => c ⬝ᵥ ((W n).mulVec q) := by
    funext n
    rw [evalShift_sub, evalShift_X, evalShift_C]
    simp only [W, Matrix.sub_mulVec, Matrix.smul_mulVec, dotProduct_sub, dotProduct_smul,
      smul_eq_mul]
  dsimp only [ann]
  rw [evalShift_mul, hshift1, evalShift_mul, hshift2]
  have horb := evalShift_matrix_orbit W A hWstep c q T'.charpoly t
  rw [horb, hWfac t, Matrix.mul_assoc]
  have hann := lowRank_charpoly_annihilates_transpose aBar K C
  dsimp only [A, M, T'] at *
  rw [hann, Matrix.mul_zero, Matrix.zero_mulVec, dotProduct_zero]

end PeriodicDeltaNetCollapse

section ModularCoercivity

/-- **Good-Reduction Modular Nonsingularity & Exact Real Determinant Floor:**
for any `n × n` integer numerator matrix `N`, binary shift `s : ℕ`, and modulus `p : ℕ`,
a nonzero reduced determinant `det(N mod p) ≠ 0` in `ZMod p` certifies that the real dyadic
matrix `A = 2^(-s) • N` satisfies `2^(-(n * s)) ≤ |det A|`. -/
theorem dyadic_matrix_det_abs_floor_of_mod_p {n : ℕ}
    (N : Matrix (Fin n) (Fin n) ℤ) (s p : ℕ)
    (hmod : ((Int.castRingHom (ZMod p)).mapMatrix N).det ≠ 0) :
    ((2 : ℝ) ^ (n * s))⁻¹ ≤ |(((2 : ℝ) ^ s)⁻¹ • (Int.castRingHom ℝ).mapMatrix N).det| := by
  have hdet_ne : N.det ≠ 0 := by
    intro h0
    apply hmod
    rw [← RingHom.map_det, h0, map_zero]
  have habs_ge : (1 : ℝ) ≤ |(N.det : ℝ)| := by
    have hint : (1 : ℤ) ≤ |N.det| := Int.one_le_abs hdet_ne
    exact_mod_cast hint
  have hdet_real : (((2 : ℝ) ^ s)⁻¹ • (Int.castRingHom ℝ).mapMatrix N).det =
      ((2 : ℝ) ^ (n * s))⁻¹ * (N.det : ℝ) := by
    rw [Matrix.det_smul, Fintype.card_fin, inv_pow, ← pow_mul, mul_comm s n, ← RingHom.map_det]
    rfl
  rw [hdet_real, abs_mul, abs_of_pos (by positivity : (0 : ℝ) < ((2 : ℝ) ^ (n * s))⁻¹)]
  calc ((2 : ℝ) ^ (n * s))⁻¹ = ((2 : ℝ) ^ (n * s))⁻¹ * 1 := (mul_one _).symm
    _ ≤ ((2 : ℝ) ^ (n * s))⁻¹ * |(N.det : ℝ)| :=
        mul_le_mul_of_nonneg_left habs_ge (by positivity)

theorem dyadic_matrix_det_ne_zero_of_mod_p {n : ℕ}
    (N : Matrix (Fin n) (Fin n) ℤ) (s p : ℕ)
    (hmod : ((Int.castRingHom (ZMod p)).mapMatrix N).det ≠ 0) :
    (((2 : ℝ) ^ s)⁻¹ • (Int.castRingHom ℝ).mapMatrix N).det ≠ 0 := by
  have hfl := dyadic_matrix_det_abs_floor_of_mod_p N s p hmod
  have hpos : (0 : ℝ) < |(((2 : ℝ) ^ s)⁻¹ • (Int.castRingHom ℝ).mapMatrix N).det| :=
    lt_of_lt_of_le (by positivity) hfl
  exact abs_pos.mp hpos

/-- **Fermat Prime `F_4 = 65537`:** `65537` is an odd prime, so `2` is invertible in `ZMod 65537`. -/
theorem fermat_prime_65537_odd_prime : Nat.Prime 65537 ∧ 65537 ≠ 2 := by
  constructor
  · norm_num
  · decide

/-- Specialization to the Fermat prime `65537`:
nonzero reduced minor mod `65537` certifies `2^(-(n * s)) ≤ |det(2^(-s) N)|` over `ℝ`. -/
theorem attention_modular_rank_65537_certifies_det_floor {n : ℕ}
    (N : Matrix (Fin n) (Fin n) ℤ) (s : ℕ)
    (hmod : ((Int.castRingHom (ZMod 65537)).mapMatrix N).det ≠ 0) :
    ((2 : ℝ) ^ (n * s))⁻¹ ≤ |(((2 : ℝ) ^ s)⁻¹ • (Int.castRingHom ℝ).mapMatrix N).det| :=
  dyadic_matrix_det_abs_floor_of_mod_p N s 65537 hmod

/-- **Row-Scaled Dyadic Modular Determinant Floor:**
if row `i` of a real matrix `M` has dyadic denominator `2^(s i)` (so `diag(2^(s i)) * M = N ∈ M_n(ℤ)`)
and `det(N mod p) ≠ 0`, then `2^(-∑ i, s i) ≤ |det(M)|`. -/
theorem dyadic_rowScaled_det_abs_floor_of_mod_p {n : ℕ}
    (M : Matrix (Fin n) (Fin n) ℝ) (N : Matrix (Fin n) (Fin n) ℤ)
    (s : Fin n → ℕ) (p : ℕ)
    (hrel : Matrix.diagonal (fun i => (2 : ℝ) ^ (s i)) * M = (Int.castRingHom ℝ).mapMatrix N)
    (hmod : ((Int.castRingHom (ZMod p)).mapMatrix N).det ≠ 0) :
    ((2 : ℝ) ^ (∑ i : Fin n, s i))⁻¹ ≤ |M.det| := by
  have hdetZ : N.det ≠ 0 := by
    intro h0
    apply hmod
    rw [← RingHom.map_det, h0, map_zero]
  have h1 : (1 : ℝ) ≤ |(N.det : ℝ)| := by
    have habs : (1 : ℤ) ≤ |N.det| := Int.one_le_abs hdetZ
    exact_mod_cast habs
  have hdet_eq : (2 : ℝ) ^ (∑ i : Fin n, s i) * M.det = (N.det : ℝ) := by
    have h := congrArg Matrix.det hrel
    rw [Matrix.det_mul, Matrix.det_diagonal, Finset.prod_pow_eq_pow_sum,
      ← RingHom.map_det] at h
    exact h
  have hpos : (0 : ℝ) < (2 : ℝ) ^ (∑ i : Fin n, s i) := by positivity
  rw [inv_le_iff_one_le_mul₀ hpos]
  calc (1 : ℝ) ≤ |(N.det : ℝ)| := h1
    _ = |(2 : ℝ) ^ (∑ i : Fin n, s i) * M.det| := by rw [hdet_eq]
    _ = (2 : ℝ) ^ (∑ i : Fin n, s i) * |M.det| := by
        rw [abs_mul, abs_of_pos hpos]
    _ = |M.det| * (2 : ℝ) ^ (∑ i : Fin n, s i) := mul_comm _ _

/-- **Leibniz Determinant Entry-Bound:** for any `n × n` real matrix `A` with `|A i j| ≤ B`,
`|det A| ≤ n! * B^n`. -/
theorem matrix_det_abs_le_factorial_mul_pow {n : ℕ} (A : Matrix (Fin n) (Fin n) ℝ)
    (B : ℝ) (hA : ∀ i j, |A i j| ≤ B) :
    |A.det| ≤ (n.factorial : ℝ) * B ^ n := by
  rw [Matrix.det_apply]
  calc |∑ σ : Equiv.Perm (Fin n), Equiv.Perm.sign σ • ∏ i : Fin n, A (σ i) i|
      ≤ ∑ σ : Equiv.Perm (Fin n), |Equiv.Perm.sign σ • ∏ i : Fin n, A (σ i) i| :=
        Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ _σ : Equiv.Perm (Fin n), B ^ n := by
        apply Finset.sum_le_sum
        intro σ _
        rw [Units.smul_def, zsmul_eq_mul, abs_mul,
          show |((Equiv.Perm.sign σ : ℤ) : ℝ)| = 1 from by
            rcases Int.units_eq_one_or (Equiv.Perm.sign σ) with h | h <;> simp [h],
          one_mul, Finset.abs_prod]
        calc ∏ i : Fin n, |A (σ i) i|
            ≤ ∏ _i : Fin n, B := Finset.prod_le_prod (fun i _ => abs_nonneg _) (fun i _ => hA _ _)
          _ = B ^ n := by simp
    _ = (n.factorial : ℝ) * B ^ n := by
        rw [Finset.sum_const, Finset.card_univ, Fintype.card_perm, Fintype.card_fin, nsmul_eq_mul]

/-- Entrywise bound on `Matrix.adjugate M`: `|M.adjugate i j| ≤ n! * (max B 1)^n`. -/
theorem matrix_adjugate_entry_abs_le {n : ℕ} (M : Matrix (Fin n) (Fin n) ℝ)
    (B : ℝ) (hM : ∀ i j, |M i j| ≤ B) (i j : Fin n) :
    |M.adjugate i j| ≤ (n.factorial : ℝ) * (max B 1) ^ n := by
  rw [Matrix.adjugate_apply]
  apply matrix_det_abs_le_factorial_mul_pow
  intro a b
  by_cases ha : a = j
  · subst ha
    rw [Matrix.updateRow_self]
    by_cases hb : b = i
    · subst hb; simp
    · simp [Pi.single_eq_of_ne hb]
  · rw [Matrix.updateRow_ne ha]
    exact le_trans (hM a b) (le_max_left B 1)

/-- **Preconditioner-Free Mod-`p` Real Coercivity Certificate:**
for any dyadic matrix `M = 2^(-s) • N` with `det(N mod p) ≠ 0`, entry bound `|M a b| ≤ B`, vector
`v`, and output bound `∀ j, |(M *ᵥ v) j| ≤ Y`, every coordinate of `v` satisfies
`2^(-(n * s)) * |v i| ≤ n * n! * (max B 1)^n * Y`. -/
theorem mod_p_certifies_dyadic_coercivity {n : ℕ}
    (N : Matrix (Fin n) (Fin n) ℤ) (s p : ℕ)
    (hmod : ((Int.castRingHom (ZMod p)).mapMatrix N).det ≠ 0)
    (B Y : ℝ)
    (v : Fin n → ℝ)
    (hB : ∀ a b, |(((2 : ℝ) ^ s)⁻¹ • (Int.castRingHom ℝ).mapMatrix N) a b| ≤ B)
    (hMv : ∀ j, |((((2 : ℝ) ^ s)⁻¹ • (Int.castRingHom ℝ).mapMatrix N) *ᵥ v) j| ≤ Y)
    (i : Fin n) :
    ((2 : ℝ) ^ (n * s))⁻¹ * |v i| ≤ (n : ℝ) * (n.factorial : ℝ) * (max B 1) ^ n * Y := by
  set M : Matrix (Fin n) (Fin n) ℝ := ((2 : ℝ) ^ s)⁻¹ • (Int.castRingHom ℝ).mapMatrix N
  have hfl : ((2 : ℝ) ^ (n * s))⁻¹ ≤ |M.det| :=
    dyadic_matrix_det_abs_floor_of_mod_p N s p hmod
  have hcramer : M.adjugate *ᵥ (M *ᵥ v) = M.det • v := by
    rw [Matrix.mulVec_mulVec, Matrix.adjugate_mul, Matrix.smul_mulVec, Matrix.one_mulVec]
  have hcoord : M.det * v i = ∑ j : Fin n, M.adjugate i j * (M *ᵥ v) j := by
    have h := congrFun hcramer i
    simpa [Matrix.mulVec, dotProduct] using h.symm
  calc ((2 : ℝ) ^ (n * s))⁻¹ * |v i|
      ≤ |M.det| * |v i| := mul_le_mul_of_nonneg_right hfl (abs_nonneg _)
    _ = |M.det * v i| := (abs_mul _ _).symm
    _ = |∑ j : Fin n, M.adjugate i j * (M *ᵥ v) j| := by rw [hcoord]
    _ ≤ ∑ j : Fin n, |M.adjugate i j * (M *ᵥ v) j| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ _j : Fin n, ((n.factorial : ℝ) * (max B 1) ^ n) * Y := by
        apply Finset.sum_le_sum
        intro j _
        rw [abs_mul]
        exact mul_le_mul (matrix_adjugate_entry_abs_le M B hB i j) (hMv j)
          (abs_nonneg _) (by positivity)
    _ = (n : ℝ) * (n.factorial : ℝ) * (max B 1) ^ n * Y := by
        rw [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
        ring

end ModularCoercivity

section AbcDyadicPowerWall

/-- Radical `∏_{p ∣ m} p` matching `AbcInequalityRationals.AbcStatement.naturalRadical`. -/
def naturalRadical (m : ℕ) : ℕ := ∏ p ∈ m.primeFactors, p

/-- Rational `abc` inequality at `(ε, K)` matching `AbcInequalityRationals.AbcStatement.NaturalInequalityAt`. -/
def AbcNaturalInequalityAt (ε K : ℝ) : Prop :=
  ∀ a b c : ℕ, 0 < a → 0 < b → a.Coprime b → a + b = c →
    (c : ℝ) ≤ K * (naturalRadical (a * b * c) : ℝ) ^ (1 + ε)

/-- Unconditional upper bound: the radical of `u₁ * 2^k * u₂ * m^d` collapses the entire `2^k`
power to a single factor of `2` and the `d`-th power `m^d` to `m`. -/
theorem naturalRadical_dyadic_pow_le (u₁ u₂ k m d : ℕ)
    (hu₁ : 0 < u₁) (hu₂ : 0 < u₂) (hm : 0 < m) :
    naturalRadical (u₁ * 2 ^ k * u₂ * m ^ d) ≤ 2 * u₁ * u₂ * m := by
  have hposM : 0 < 2 * u₁ * u₂ * m := by positivity
  apply Nat.le_of_dvd hposM
  unfold naturalRadical
  apply Finset.prod_primes_dvd
  · intro p hp
    exact (Nat.prime_of_mem_primeFactors hp).prime
  · intro p hp
    have hprime : p.Prime := Nat.prime_of_mem_primeFactors hp
    have hdvd : p ∣ u₁ * 2 ^ k * u₂ * m ^ d := Nat.dvd_of_mem_primeFactors hp
    rcases hprime.dvd_mul.mp hdvd with h123 | hmd
    · rcases hprime.dvd_mul.mp h123 with h12 | hu2d
      · rcases hprime.dvd_mul.mp h12 with hu1d | h2k
        · exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_mul_of_dvd_right hu1d 2) u₂) m
        · have h2 : p ∣ 2 := hprime.dvd_of_dvd_pow h2k
          exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_mul_of_dvd_left h2 u₁) u₂) m
      · exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right hu2d (2 * u₁)) m
    · exact dvd_mul_of_dvd_right (hprime.dvd_of_dvd_pow hmd) (2 * u₁ * u₂)

/-- **Conditional Dyadic Sum Perfect-`d`-th-Power Ceiling Under `abc`:**
if two coprime odd-mantissa dyadic terms `u₁ * 2^k` and `u₂` sum to an exact `d`-th power `m^d`,
then under `AbcNaturalInequalityAt ε K` with `0 ≤ ε`, `m^(d - 1 - ε) ≤ K * (2 u₁ u₂)^(1 + ε)`. -/
theorem dyadic_sum_perfect_power_ceiling_of_abc {ε K : ℝ} (hε : 0 ≤ ε) (hK : 0 ≤ K)
    (habc : AbcNaturalInequalityAt ε K)
    (u₁ u₂ k m d : ℕ) (hu₁ : 0 < u₁) (hu₂ : 0 < u₂) (hm : 0 < m)
    (hcop : u₁.Coprime u₂) (hodd : Odd u₂)
    (hsum : u₁ * 2 ^ k + u₂ = m ^ d) :
    (m : ℝ) ^ ((d : ℝ) - (1 + ε)) ≤ K * ((2 * u₁ * u₂ : ℕ) : ℝ) ^ (1 + ε) := by
  have ha : 0 < u₁ * 2 ^ k := by positivity
  have h2cop : (2 : ℕ).Coprime u₂ := Nat.coprime_two_left.mpr hodd
  have hcop_ab : (u₁ * 2 ^ k).Coprime u₂ := hcop.mul_left (h2cop.pow_left k)
  have hrad_le : (naturalRadical (u₁ * 2 ^ k * u₂ * m ^ d) : ℝ) ≤ ((2 * u₁ * u₂ : ℕ) : ℝ) * (m : ℝ) := by
    have h := naturalRadical_dyadic_pow_le u₁ u₂ k m d hu₁ hu₂ hm
    have hR : (naturalRadical (u₁ * 2 ^ k * u₂ * m ^ d) : ℝ) ≤ ((2 * u₁ * u₂ * m : ℕ) : ℝ) := by
      exact_mod_cast h
    simpa [Nat.cast_mul, mul_assoc] using hR
  have h1e : 0 ≤ 1 + ε := by linarith
  have hineq := habc (u₁ * 2 ^ k) u₂ (m ^ d) ha hu₂ hcop_ab hsum
  have hbound : ((m ^ d : ℕ) : ℝ) ≤ K * (((2 * u₁ * u₂ : ℕ) : ℝ) * (m : ℝ)) ^ (1 + ε) := by
    calc ((m ^ d : ℕ) : ℝ)
        ≤ K * (naturalRadical (u₁ * 2 ^ k * u₂ * m ^ d) : ℝ) ^ (1 + ε) := hineq
      _ ≤ K * (((2 * u₁ * u₂ : ℕ) : ℝ) * (m : ℝ)) ^ (1 + ε) := by
          apply mul_le_mul_of_nonneg_left _ hK
          exact Real.rpow_le_rpow (Nat.cast_nonneg _) hrad_le h1e
  have hm_pos : (0 : ℝ) < (m : ℝ) := Nat.cast_pos.mpr hm
  have hsplit : (((2 * u₁ * u₂ : ℕ) : ℝ) * (m : ℝ)) ^ (1 + ε) =
      ((2 * u₁ * u₂ : ℕ) : ℝ) ^ (1 + ε) * (m : ℝ) ^ (1 + ε) :=
    Real.mul_rpow (Nat.cast_nonneg _) (le_of_lt hm_pos)
  rw [hsplit, Nat.cast_pow, ← Real.rpow_natCast] at hbound
  have hm_rpow_pos : (0 : ℝ) < (m : ℝ) ^ (1 + ε) := Real.rpow_pos_of_pos hm_pos _
  rw [Real.rpow_sub hm_pos, div_le_iff₀ hm_rpow_pos]
  linarith [hbound]

/-- **Conditional Dyadic Square-Root Exponent-Gap Ceiling (`d = 2, ε = 1/3`):**
under `AbcNaturalInequalityAt (1 / 3) K`, if two coprime odd-mantissa dyadic numbers `u₁ * 2^k`
and `u₂` sum to a perfect square `m²`, then `u₁ * 2^k + u₂ ≤ K³ * (2 u₁ u₂)⁴`. -/
theorem dyadic_sum_square_rmsnorm_gap_ceiling_of_abc {K : ℝ} (hK : 0 ≤ K)
    (habc : AbcNaturalInequalityAt (1 / 3) K)
    (u₁ u₂ k m : ℕ) (hu₁ : 0 < u₁) (hu₂ : 0 < u₂) (hm : 0 < m)
    (hcop : u₁.Coprime u₂) (hodd : Odd u₂)
    (hsum : u₁ * 2 ^ k + u₂ = m ^ 2) :
    ((u₁ * 2 ^ k + u₂ : ℕ) : ℝ) ≤ K ^ 3 * ((2 * u₁ * u₂ : ℕ) : ℝ) ^ 4 := by
  have hcore := dyadic_sum_perfect_power_ceiling_of_abc (by norm_num) hK habc
    u₁ u₂ k m 2 hu₁ hu₂ hm hcop hodd hsum
  have hm_pos : (0 : ℝ) < (m : ℝ) := Nat.cast_pos.mpr hm
  have hB_pos : (0 : ℝ) < ((2 * u₁ * u₂ : ℕ) : ℝ) := by positivity
  have hpow3 : ((m : ℝ) ^ ((2 : ℝ) - (1 + 1 / 3))) ^ (3 : ℕ) ≤
      (K * ((2 * u₁ * u₂ : ℕ) : ℝ) ^ (1 + (1 : ℝ) / 3)) ^ (3 : ℕ) :=
    pow_le_pow_left₀ (by positivity) hcore 3
  have hlhs : ((m : ℝ) ^ ((2 : ℝ) - (1 + 1 / 3))) ^ (3 : ℕ) = ((m ^ 2 : ℕ) : ℝ) := by
    rw [← Real.rpow_natCast ((m : ℝ) ^ _), ← Real.rpow_mul (le_of_lt hm_pos)]
    have hexp : ((2 : ℝ) - (1 + 1 / 3)) * (3 : ℕ) = (2 : ℕ) := by norm_num
    rw [hexp, Real.rpow_natCast, Nat.cast_pow]
  have hrhs : (K * ((2 * u₁ * u₂ : ℕ) : ℝ) ^ (1 + (1 : ℝ) / 3)) ^ (3 : ℕ) =
      K ^ 3 * ((2 * u₁ * u₂ : ℕ) : ℝ) ^ 4 := by
    rw [mul_pow, ← Real.rpow_natCast (((2 * u₁ * u₂ : ℕ) : ℝ) ^ _),
      ← Real.rpow_mul (le_of_lt hB_pos)]
    have hexp : (1 + (1 : ℝ) / 3) * (3 : ℕ) = (4 : ℕ) := by norm_num
    rw [hexp, Real.rpow_natCast]
  rw [hsum, ← hlhs, ← hrhs]
  exact hpow3

end AbcDyadicPowerWall

section PolynomialValuesBridges

/-- Binary rational polynomial evaluation on `ℤ × ℤ`, matching `PolynomialValues.integerEvaluation`. -/
noncomputable def binaryIntEval (f : MvPolynomial (Fin 2) ℚ) (z : ℤ × ℤ) : ℚ :=
  MvPolynomial.eval ![(z.1 : ℚ), (z.2 : ℚ)] f

/-- Landau sparsity `|T| ≤ C N / √(log N)`, matching `PolynomialValues.LandauFew`. -/
def LandauFewProp (f : MvPolynomial (Fin 2) ℚ) : Prop :=
  ∃ C : ℝ, ∀ N : ℝ, 2 ≤ N → ∀ T : Finset ℚ,
    (∀ r ∈ T, r ∈ Set.range (binaryIntEval f) ∧ |(r : ℝ)| ≤ N) →
      (T.card : ℝ) ≤ C * N / Real.sqrt (Real.log N)

/-- `FewValues` hypothesis matching `PolynomialValues.FewValues`. -/
def PolynomialFewValuesProp : Prop :=
  ∀ f : MvPolynomial (Fin 2) ℚ, BddBelow (Set.range (binaryIntEval f)) → LandauFewProp f

/-- `SectorPacking` hypothesis matching `PolynomialValues` sector-packing rigidity. -/
def SectorPackingProp : Prop :=
  ∀ (α : ℝ) (f : MvPolynomial (Fin 2) ℝ), 0 < α →
    Set.BijOn (fun z : ℕ × ℕ => MvPolynomial.eval ![(z.1 : ℝ), (z.2 : ℝ)] f)
      {z | (z.2 : ℝ) ≤ α * z.1} (Set.range (Nat.cast : ℕ → ℝ)) →
      f.totalDegree = 2 ∧ ¬ Irrational α

/-- 2D rational Gram-energy / squared-residual polynomial `∑_i (u_i x + v_i y + w_i)²`. -/
noncomputable def gramEnergyPoly {d : ℕ} (u v w : Fin d → ℚ) : MvPolynomial (Fin 2) ℚ :=
  ∑ i : Fin d, (MvPolynomial.C (u i) * MvPolynomial.X 0 +
    MvPolynomial.C (v i) * MvPolynomial.X 1 + MvPolynomial.C (w i)) ^ 2

/-- Exact integer-lattice evaluation of `gramEnergyPoly`. -/
theorem gramEnergyPoly_intEval {d : ℕ} (u v w : Fin d → ℚ) (z : ℤ × ℤ) :
    binaryIntEval (gramEnergyPoly u v w) z =
      ∑ i : Fin d, (u i * (z.1 : ℚ) + v i * (z.2 : ℚ) + w i) ^ 2 := by
  unfold binaryIntEval gramEnergyPoly
  simp [map_sum, map_pow, map_add, map_mul, MvPolynomial.eval_C, MvPolynomial.eval_X]

/-- **Unconditional Lower Boundedness:** every 2D rational Gram-energy / squared-residual readout
is nonnegative on `ℤ²`, hence bounded below by `0`. -/
theorem gramEnergyPoly_bddBelow {d : ℕ} (u v w : Fin d → ℚ) :
    BddBelow (Set.range (binaryIntEval (gramEnergyPoly u v w))) := by
  refine ⟨0, ?_⟩
  rintro _ ⟨z, rfl⟩
  rw [gramEnergyPoly_intEval]
  exact Finset.sum_nonneg (fun i _ => sq_nonneg _)

/-- **Conditional 2D Gram-Energy Landau Sparsity (`PolynomialValues.FewValues`):**
under `PolynomialFewValuesProp`, every 2D rational squared-norm readout
`q(x, y) = ∑_i (u_i x + v_i y + w_i)²` on `ℤ²` attains at most `C N / √(log N)` distinct values in
`[-N, N]`. -/
theorem gram_energy_integer_values_landau_sparse_of_fewValues
    (hfew : PolynomialFewValuesProp) {d : ℕ} (u v w : Fin d → ℚ) :
    LandauFewProp (gramEnergyPoly u v w) :=
  hfew (gramEnergyPoly u v w) (gramEnergyPoly_bddBelow u v w)

/-- **Conditional Activation-Wedge Bijective Polynomial Packing Rigidity:**
under `SectorPackingProp`, no polynomial `f ∈ ℝ[x, y]` of degree `≠ 2` can bijectively encode a
2D integer cone `{y ≤ α x} ⊂ ℕ²` onto `ℕ`, and no irrational-slope wedge admits any polynomial
bijection onto `ℕ`. -/
theorem activation_wedge_no_nonquadratic_or_irrational_packing_of_sectors
    (hsec : SectorPackingProp) (α : ℝ) (hα : 0 < α) (f : MvPolynomial (Fin 2) ℝ)
    (hbij : Set.BijOn (fun z : ℕ × ℕ => MvPolynomial.eval ![(z.1 : ℝ), (z.2 : ℝ)] f)
      {z | (z.2 : ℝ) ≤ α * z.1} (Set.range (Nat.cast : ℕ → ℝ))) :
    f.totalDegree = 2 ∧ ¬ Irrational α :=
  hsec α f hα hbij

end PolynomialValuesBridges

end StandaloneProofs.NumberTheory.LinearRecurrenceSkolemDiophantineAndDyadicRidout
