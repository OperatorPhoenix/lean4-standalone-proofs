import Mathlib

/-!
# Gauss–Radau Quadrature, Cauchy Inverse Row Certificates & Joint Horizon–Precision Memory Frontiers

A self-contained Lean 4 formalization establishing sharp matching lower and upper state-width
bounds (up to explicit universal constants) for finite-width real stationary linear-recurrence
approximations to the reciprocal trace `k ↦ 1 / (k + 1)` across both absolute (`2⁻ᵇ`) and relative
(`2⁻ᵇ / (k + 1)`) tolerances on finite and infinite horizons `0 ≤ k ≤ H`.

## Contents

1. **Section 1 — Self-Contained Preliminaries (Hankel Realization, Hilbert Matrix & Cauchy Nodes):**
   - Unary/switched linear realization Hankel minor width certificate (`wordMap`, `hankelResponse`,
     `hankelBlock`, `width_ge_of_invertible_block`), uniform reciprocal sequence (`needleOutput`,
     `needleOutput_eq`), shifted Hilbert matrix nonsingularity (`hilbert`, `hilbert_det_ne_zero`,
     `width_r_matches_two_r_outputs`, `least_width`), and robust inverse perturbation bounds
     (`det_ne_zero_of_inverse_budget`, `signed_rank_one_singular`, `width_ge_of_approximate_needle`,
     `alternating_hilbert_singular`).
   - Sparse rectangular integer Cauchy node grid (`node`, `node_pos`, `node_le`, `node_injective`,
     `node_ratio_product_le`).
2. **Section 2 — Sharp Hilbert Memory Radius & Checkerboard Inverse Singularity:**
   - `ordered_cauchy_det_pos`, `hilbert_inverse_checkerboard`, `inverseMass`, `inverseMass_pos`,
     `boundary_hilbert_singular`, `realizes_window_recurrence`, `endpoint_finite_linear_width`,
     `some_error_ge_radius`.
3. **Section 3 — Christoffel / Gauss–Radau Exterior-Node Quadrature & Root-Exponential Modes:**
   - `moment`, `interior_roots_of_orthogonal`, `positive_weights_of_radau_moments`,
     `positive_stable_endpoint`, `positive_exterior_rule`.
   - `affine_moment_error`, `positive_modes_geometric_panels`, `positive_modes_root_exponential`.
4. **Section 4 — Dyadic Panel Halving Quadrature (Absolute & Relative Upper Bounds):**
   - `rightMap`, `moment_halves`, `panel_envelope`, `joint_horizon_precision_upper`.
   - `joint_relative_upper`.
5. **Section 5 — Sparse Cauchy Inverse Formula, Row Certificates & All-Horizon Quadratic Frontier:**
   - `cauchy`, `ratioProduct`, `cauchy_inverse_abs`, `cauchy_inverse_mass_bound`,
     `width_of_integer_cauchy_samples`, `sparse_grid_inverse_budget`,
     `finite_horizon_width_obstruction`, `width_ge_of_dyadic_precision`, `dyadic_width_exists`,
     `minimum_width_dyadic_bounds`, `width_bounds_at_tolerance`.
   - `scaled_inverse_row_certificate`, `scale`, `node_bounds`, `normalized_row_sum`,
     `relative_precision_budget`, `geometric_offdiagonal_mass`.
6. **Section 6 — Finite-Horizon Joint Absolute Precision Frontier & Carathéodory Compression:**
   - `cauchy_inverse_mass_restriction`, `rectangular_sparse_lower`, `rows`, `scales`,
     `FitsAbsolute`, `finite_absolute_frontier_lower`, `minimum_width_is_least`,
     `frontierScale`, `frontier_scale_lower`, `compress_positive_moments`, `PositiveFit`,
     `positive_joint_frontier`, `joint_absolute_width`.
7. **Section 7 — Joint Horizon–Precision Relative Frontier:**
   - `geometric_horizon_obstruction`, `FitsRelative`, `one_le_tolerance_width_zero`,
     `minimumRelativeWidth`, `det_ne_of_row_budgets`, `relative_scaled_cauchy_det`,
     `relative_rectangular_width`, `relativeScale`, `relative_joint_lower`,
     `PositiveRelativeFit`, `positive_joint_relative_upper`, `geometric_outputs_realized`,
     `joint_relative_width`, `zero_bit_width`, `strict_unit_relative_least`,
     `real_relative_width`.

## Prior Art & Attribution

- **Provenance Badge:** `Mechanization of Known Theorem` +
  `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Augustin-Louis Cauchy**, "Mémoire sur les fonctions alternées et sur les sommes alternées,"
    *Exercices d'analyse et de physique mathématique* 2:151–159, 1841 (Cauchy matrix determinant
    and explicit inverse formula).
  - **Elwin Bruno Christoffel**, "Über die Gaußische Quadratur und eine Verallgemeinerung
    derselben," *Journal für die reine und angewandte Mathematik (Crelle)* 55:61–82, 1858
    (Gauss–Christoffel quadrature and positive weights).
  - **Rudolf Radau**, "Étude sur les formules d'approximation qui servent à calculer la valeur
    numérique d'une intégrale définie," *Journal de Mathématiques Pures et Appliquées* 6:283–336,
    1880 (Gauss–Radau quadrature with one prescribed boundary/exterior node).
  - **Walter Gautschi**, *Orthogonal Polynomials: Computation and Approximation*, Oxford
    University Press, 2004 (orthogonal-polynomial root interlacing and Christoffel quadrature).
  - **Lloyd N. Trefethen**, *Approximation Theory and Approximation Practice*, SIAM, 2013
    (rational/quadrature approximation of reciprocal kernels on panels).
  - **Leopold Kronecker**, *Monatsberichte der Königlich Preussischen Akademie der Wissenschaften
    zu Berlin*, pp. 535–600, 1881, and **Michel Fliess**, "Matrices de Hankel," *Journal de
    Mathématiques Pures et Appliquées* 53:197–222, 1974 (Hankel-matrix realization rank).
- **Exact Contribution Beyond Literature:**
  - Mechanizes Christoffel / Gauss–Radau quadrature with a prescribed exterior node at `-1` on the
    uniform measure on `[0, 1]` (`positive_exterior_rule`) whose weight attains the sharp
    reciprocal-response Hankel error radius (`endpoint_finite_linear_width`, `some_error_ge_radius`),
    then dyadically halves panels (`joint_horizon_precision_upper`, `joint_relative_upper`) to
    obtain matching constructive upper bounds and Cauchy-inverse rectangular lower bounds
    (`finite_absolute_frontier_lower`, `positive_joint_frontier`, `joint_absolute_width`,
    `relative_joint_lower`, `positive_joint_relative_upper`, `joint_relative_width`,
    `real_relative_width`) for approximating `1 / (k + 1)` across joint horizon `H` and bit
    precision `b`.

## Scope & Non-Claims

- Bounds concern finite-width positive/real linear-recurrence (exponential-sum) approximations to
  the reciprocal sequence `k ↦ 1 / (k + 1)` on `[0, H]` (or all `k ∈ ℕ`) under absolute and
  relative `ℓ_∞` tolerances.
- Lower bounds rely on non-singularity of scaled Cauchy / Hilbert submatrices
  (`det_ne_of_row_budgets`, `det_ne_zero_of_inverse_budget`) and apply to linear finite-rank
  state recurrences (not nonlinear adaptive memory mechanisms).
-/

set_option autoImplicit false

namespace StandaloneProofs.FloatingPointVerification.QuadratureMemoryFrontiersAndCauchyCertificates

open Polynomial Matrix Finset Set MeasureTheory
open scoped BigOperators Matrix Interval

noncomputable section

/-! ## Section 1: Self-Contained Preliminaries (Hankel Minors, Hilbert Matrices & Cauchy Grid) -/

section HankelAndHilbertPreliminaries

/-- Word transition map for a switched linear system `T : α → V →ₗ[K] V`. -/
def wordMap {K α : Type} [Field K] {V : Type*} [AddCommGroup V] [Module K V]
    (T : α → V →ₗ[K] V) : List α → (V →ₗ[K] V)
  | [] => LinearMap.id
  | a :: w => (wordMap T w).comp (T a)

private theorem wordMap_append {K α : Type} [Field K] {V : Type*} [AddCommGroup V] [Module K V]
    (T : α → V →ₗ[K] V) (u v : List α) (x : V) :
    wordMap T (u ++ v) x = wordMap T v (wordMap T u x) := by
  induction u generalizing x with
  | nil => rfl
  | cons a u ih => exact ih (T a x)

/-- Exact scalar output of a width-`r` linear machine after reading word `w`. -/
def hankelResponse {K α : Type} [Field K] {r : ℕ}
    (x : Fin r → K) (T : α → (Fin r → K) →ₗ[K] (Fin r → K)) (o : (Fin r → K) →ₗ[K] K)
    (w : List α) : K :=
  o (wordMap T w x)

/-- Square Hankel block indexed by suffixes `s` (rows) and prefixes `p` (columns). -/
def hankelBlock {K α : Type} [Field K] {r : ℕ}
    (f : List α → K) (p s : Fin r → List α) : Matrix (Fin r) (Fin r) K :=
  Matrix.of fun i j => f (p j ++ s i)

private def hankelObserve {K α : Type} [Field K] {r n : ℕ}
    (T : α → (Fin n → K) →ₗ[K] (Fin n → K)) (o : (Fin n → K) →ₗ[K] K)
    (s : Fin r → List α) : (Fin n → K) →ₗ[K] (Fin r → K) :=
  LinearMap.pi fun i => o.comp (wordMap T (s i))

private theorem hankelObserve_col {K α : Type} [Field K] {r n : ℕ}
    (x : Fin n → K) (T : α → (Fin n → K) →ₗ[K] (Fin n → K)) (o : (Fin n → K) →ₗ[K] K)
    (p s : Fin r → List α) (j : Fin r) :
    hankelObserve T o s (wordMap T (p j) x) = (hankelBlock (hankelResponse x T o) p s).col j := by
  funext i
  exact congrArg o (wordMap_append T (p j) (s i) x).symm

/-- An invertible `r × r` Hankel minor certifies hidden state dimension `r ≤ n`. -/
theorem width_ge_of_invertible_block {K α : Type} [Field K] {r n : ℕ}
    (x : Fin n → K) (T : α → (Fin n → K) →ₗ[K] (Fin n → K)) (o : (Fin n → K) →ₗ[K] K)
    (p s : Fin r → List α) (hd : (hankelBlock (hankelResponse x T o) p s).det ≠ 0) :
    r ≤ n := by
  have hstates : LinearIndependent K (fun i => wordMap T (p i) x) := by
    apply LinearIndependent.of_comp (hankelObserve T o s)
    simpa only [Function.comp_def, hankelObserve_col] using
      Matrix.linearIndependent_cols_of_det_ne_zero hd
  simpa using hstates.fintype_card_le_finrank

/-- Softmax weight distribution at inverse temperature `β`. -/
def softmax {n : ℕ} (β : ℝ) (l : Fin n → ℝ) (i : Fin n) : ℝ :=
  Real.exp (β * l i) / ∑ j : Fin n, Real.exp (β * l j)

/-- Uniform-logit single-needle attention output `1 / (k + 1)`. -/
def needleOutput (β : ℝ) (k : ℕ) : ℝ :=
  ∑ j : Fin (k + 1), softmax β (fun _ => 0) j * (if j = 0 then 1 else 0)

theorem needleOutput_eq (β : ℝ) (k : ℕ) : needleOutput β k = 1 / ((k : ℝ) + 1) := by
  simp [needleOutput, softmax, mul_ite]

/-- Shifted `r × r` Hilbert matrix `H_{i,j} = 1 / (i + a + j)`. -/
def hilbert (r : ℕ) (a : ℝ) : Matrix (Fin r) (Fin r) ℝ :=
  Matrix.of fun i j => 1 / ((i.val : ℝ) + (a + (j.val : ℝ)))

private def clearedTerm {r : ℕ} (a : ℝ) (c : Fin r → ℝ) (j : Fin r) : ℝ[X] :=
  Polynomial.C (c j) * ∏ k ∈ Finset.univ.erase j, (Polynomial.X + Polynomial.C (a + (k.val : ℝ)))

private theorem clearedTerm_eval {r : ℕ} (a : ℝ) (c : Fin r → ℝ) (j : Fin r) (t : ℝ) :
    (clearedTerm a c j).eval t = c j * ∏ k ∈ Finset.univ.erase j, (t + (a + (k.val : ℝ))) := by
  simp [clearedTerm, Polynomial.eval_prod]

private theorem clearedTerm_natDegree {r : ℕ} (a : ℝ) (c : Fin (r + 1) → ℝ) (j : Fin (r + 1)) :
    (clearedTerm a c j).natDegree ≤ r := by
  apply (Polynomial.natDegree_C_mul_le ..).trans
  apply (Polynomial.natDegree_prod_le ..).trans
  calc
    _ ≤ ∑ _k ∈ Finset.univ.erase j, 1 :=
      Finset.sum_le_sum fun k _ => (Polynomial.natDegree_add_le ..).trans (by simp)
    _ = r := by simp

theorem hilbert_det_ne_zero (r : ℕ) (a : ℝ) (ha : 0 < a) : (hilbert r a).det ≠ 0 := by
  cases r with
  | zero => simp
  | succ r =>
    apply isUnit_iff_ne_zero.mp
    apply (Matrix.isUnit_iff_isUnit_det _).mp
    apply Matrix.linearIndependent_cols_iff_isUnit.mp
    apply Matrix.mulVec_injective_iff.mp
    change Function.Injective (hilbert (r + 1) a).mulVecLin
    apply LinearMap.ker_eq_bot.mp
    rw [Matrix.ker_mulVecLin_eq_bot_iff]
    intro c hzero
    let P := ∑ j, clearedTerm a c j
    have hdeg : P.natDegree ≤ r :=
      Polynomial.natDegree_sum_le_of_forall_le _ _ (fun j _ => clearedTerm_natDegree a c j)
    have hev (i : Fin (r + 1)) : P.eval (i.val : ℝ) = 0 := by
      let d (j : Fin (r + 1)) := (i.val : ℝ) + (a + (j.val : ℝ))
      have hd (j : Fin (r + 1)) : d j ≠ 0 := by dsimp [d]; positivity
      have hsum : ∑ j, (1 / d j) * c j = 0 := congrFun hzero i
      change (∑ j, clearedTerm a c j).eval (i.val : ℝ) = 0
      rw [Polynomial.eval_finsetSum]
      calc
        _ = ∑ j, ((1 / d j) * c j) * ∏ k, d k := by
          apply Finset.sum_congr rfl
          intro j _
          rw [clearedTerm_eval, ← Finset.mul_prod_erase Finset.univ d (Finset.mem_univ j)]
          change c j * (∏ k ∈ Finset.univ.erase j, d k) = (1 / d j * c j) * (d j * _)
          field_simp [hd j]
        _ = 0 := by rw [← Finset.sum_mul, hsum, zero_mul]
    have hp : P = 0 := Polynomial.eq_zero_of_natDegree_lt_card_of_eval_eq_zero P
      (f := fun i : Fin (r + 1) => (i.val : ℝ))
      (fun _ _ h => Fin.ext (Nat.cast_injective h)) hev (by simpa using hdeg)
    funext j
    let pole := -(a + (j.val : ℝ))
    have hpol : P.eval pole = 0 := by rw [hp, Polynomial.eval_zero]
    change (∑ k, clearedTerm a c k).eval pole = 0 at hpol
    rw [Polynomial.eval_finsetSum, Finset.sum_eq_single j] at hpol
    · rw [clearedTerm_eval] at hpol
      apply (mul_eq_zero.mp hpol).resolve_right
      apply Finset.prod_ne_zero_iff.mpr
      intro k hk he
      have hne := (Finset.mem_erase.mp hk).1
      apply hne
      apply Fin.ext
      apply Nat.cast_injective (R := ℝ)
      dsimp [pole] at he
      linarith
    · intro k _ hkj
      rw [clearedTerm_eval]
      have hj : j ∈ Finset.univ.erase k := Finset.mem_erase.mpr ⟨Ne.symm hkj, Finset.mem_univ _⟩
      rw [Finset.prod_eq_zero hj (by dsimp [pole]; ring), mul_zero]
    · simp

private theorem unary_word_power {n : ℕ} (A : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ))
    (x : Fin n → ℝ) (k : ℕ) : wordMap (fun _ : Unit => A) (List.replicate k ()) x = (A ^ k) x := by
  induction k generalizing x with
  | zero => rfl
  | succ k ih =>
    rw [List.replicate_succ, pow_succ, Module.End.mul_apply]
    exact ih (A x)

private theorem width_ge_of_needle_prefix {n r : ℕ} (x : Fin n → ℝ)
    (A : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ) (β : ℝ)
    (h : ∀ k ≤ 2 * r - 2, o ((A ^ k) x) = needleOutput β k) : r ≤ n := by
  let p (i : Fin r) := List.replicate i.val ()
  apply width_ge_of_invertible_block x (fun _ : Unit => A) o p p
  have he : hankelBlock (hankelResponse x (fun _ : Unit => A) o) p p = hilbert r 1 := by
    ext i j
    change o (wordMap (fun _ : Unit => A) (List.replicate j.val () ++ List.replicate i.val ()) x) =
      1 / ((i.val : ℝ) + (1 + (j.val : ℝ)))
    rw [← List.replicate_add, unary_word_power, h _ (by have := i.isLt; have := j.isLt; omega),
      needleOutput_eq]
    push_cast
    ring
  rw [he]
  exact hilbert_det_ne_zero r 1 zero_lt_one

private def seqWindow {n : ℕ} (f : ℕ → ℝ) (k : ℕ) (i : Fin n) := f (k + i.val)

private theorem realizes_two_windows (r : ℕ) (hr : 0 < r) (f : ℕ → ℝ)
    (hi : LinearIndependent ℝ (fun j : Fin r => seqWindow (n := r) f j.val)) :
    ∃ (x : Fin r → ℝ) (A : (Fin r → ℝ) →ₗ[ℝ] (Fin r → ℝ)) (o : (Fin r → ℝ) →ₗ[ℝ] ℝ),
      ∀ k < 2 * r, o ((A ^ k) x) = f k := by
  let b := basisOfLinearIndependentOfCardEqFinrank' _ hi (by simp)
  have hb (i : Fin r) : b i = seqWindow f i.val :=
    congrFun (coe_basisOfLinearIndependentOfCardEqFinrank' _ hi (by simp)) i
  let A : (Fin r → ℝ) →ₗ[ℝ] (Fin r → ℝ) := b.constr ℝ (fun i => seqWindow f (i.val + 1))
  have hA (i : Fin r) : A (seqWindow f i.val) = seqWindow f (i.val + 1) := by
    rw [← hb]; exact b.constr_basis ..
  have hstate (k : ℕ) (hk : k ≤ r) : (A ^ k) (seqWindow f 0) = seqWindow f k := by
    induction k with
    | zero => rfl
    | succ k ih =>
      rw [pow_succ', Module.End.mul_apply, ih (by omega)]
      exact hA ⟨k, by omega⟩
  have hshift (i j : Fin r) (hij : i.val + 1 = j.val) (v : Fin r → ℝ) : A v i = v j := by
    suffices (LinearMap.proj i).comp A = LinearMap.proj j from LinearMap.congr_fun this v
    apply b.ext
    intro t
    change A (b t) i = b t j
    rw [hb, hA]
    simp only [seqWindow]
    congr 1
    omega
  have hread (k : ℕ) (i : Fin r) (hk : i.val + k < r) (v : Fin r → ℝ) :
      (A ^ k) v i = v ⟨i.val + k, hk⟩ := by
    induction k generalizing i with
    | zero => rfl
    | succ k ih =>
      rw [pow_succ', Module.End.mul_apply, hshift i ⟨i.val + 1, by omega⟩ rfl,
        ih _ (by dsimp; omega)]
      congr 1; apply Fin.ext; dsimp; omega
  let first : Fin r := ⟨0, hr⟩
  refine ⟨seqWindow f 0, A, LinearMap.proj first, fun k hk => ?_⟩
  change (A ^ k) (seqWindow f 0) first = f k
  by_cases hkr : k ≤ r
  · simp [hstate k hkr, seqWindow, first]
  · obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le (show r ≤ k by omega)
    rw [add_comm r d, pow_add, Module.End.mul_apply, hstate r le_rfl, hread d first
      (by dsimp [first]; omega)]
    simp [seqWindow, first, Nat.add_comm]

theorem width_r_matches_two_r_outputs (r : ℕ) (hr : 0 < r) (β : ℝ) :
    ∃ (x : Fin r → ℝ) (A : (Fin r → ℝ) →ₗ[ℝ] (Fin r → ℝ)) (o : (Fin r → ℝ) →ₗ[ℝ] ℝ),
      ∀ k < 2 * r, o ((A ^ k) x) = needleOutput β k := by
  apply realizes_two_windows r hr
  have hcol := Matrix.linearIndependent_cols_of_det_ne_zero (hilbert_det_ne_zero r 1 zero_lt_one)
  have heq : (fun j : Fin r => seqWindow (n := r) (needleOutput β) j.val) = (hilbert r 1).col := by
    funext j i
    change needleOutput β (j.val + i.val) = 1 / ((i.val : ℝ) + (1 + (j.val : ℝ)))
    rw [needleOutput_eq]; push_cast; ring
  rw [heq]; exact hcol

def FitsExactPrefix (L n : ℕ) (β : ℝ) : Prop :=
  ∃ (x : Fin n → ℝ) (A : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ),
    ∀ k < L, o ((A ^ k) x) = needleOutput β k

theorem least_width (L : ℕ) (hL : 0 < L) (β : ℝ) :
    IsLeast {n | FitsExactPrefix L n β} ((L + 1) / 2) := by
  let r := (L + 1) / 2
  have hr : 0 < r := by dsimp [r]; omega
  constructor
  · obtain ⟨x, A, o, h⟩ := width_r_matches_two_r_outputs r hr β
    exact ⟨x, A, o, fun k hk => h k (by dsimp [r]; omega)⟩
  · rintro n ⟨x, A, o, h⟩
    apply width_ge_of_needle_prefix x A o β
    intro k hk
    exact h k (by omega)

private theorem det_ne_zero_of_null {r : ℕ} (A : Matrix (Fin r) (Fin r) ℝ)
    (h : ∀ x, A *ᵥ x = 0 → x = 0) : A.det ≠ 0 := by
  apply isUnit_iff_ne_zero.mp
  apply (Matrix.isUnit_iff_isUnit_det _).mp
  apply Matrix.linearIndependent_cols_iff_isUnit.mp
  apply Matrix.mulVec_injective_iff.mp
  change Function.Injective A.mulVecLin
  exact LinearMap.ker_eq_bot.mp (Matrix.ker_mulVecLin_eq_bot_iff.mpr h)

private theorem abs_mulVec_le {r : ℕ} (M : Matrix (Fin r) (Fin r) ℝ) (x : Fin r → ℝ)
    (i : Fin r) : |(M *ᵥ x) i| ≤ ∑ j, |M i j| * |x j| := by
  simpa [Matrix.mulVec, dotProduct, abs_mul] using
    Finset.abs_sum_le_sum_abs (fun j => M i j * x j) Finset.univ

theorem det_ne_zero_of_inverse_budget {r : ℕ} (H R A : Matrix (Fin r) (Fin r) ℝ)
    (hR : R * H = 1) (δ : ℝ) (_hδ : 0 ≤ δ) (he : ∀ i j, |H i j - A i j| ≤ δ)
    (hsmall : δ * (∑ i, ∑ j, |R i j|) < 1) : A.det ≠ 0 := by
  apply det_ne_zero_of_null A
  intro x hx
  let L := ∑ j, |x j|
  have hy (i : Fin r) : |(H *ᵥ x) i| ≤ δ * L := by
    have hEq : (H - A) *ᵥ x = H *ᵥ x := by simp [Matrix.sub_mulVec, hx]
    rw [← hEq]
    refine (abs_mulVec_le _ _ i).trans ?_
    rw [show δ * L = ∑ j, δ * |x j| from Finset.mul_sum ..]
    exact Finset.sum_le_sum fun j _ => mul_le_mul_of_nonneg_right (he i j) (abs_nonneg _)
  have hxEq : R *ᵥ (H *ᵥ x) = x := by rw [Matrix.mulVec_mulVec, hR, Matrix.one_mulVec]
  have hL : L ≤ (∑ i, ∑ j, |R i j|) * (δ * L) := by
    rw [Finset.sum_mul]
    apply Finset.sum_le_sum
    intro i _
    rw [← congrFun hxEq i, Finset.sum_mul]
    exact (abs_mulVec_le _ _ i).trans (Finset.sum_le_sum fun j _ =>
      mul_le_mul_of_nonneg_left (hy j) (abs_nonneg _))
  have hzero : L ≤ 0 := by
    by_contra! hpos
    linarith [mul_lt_mul_of_pos_right hsmall hpos,
      show (∑ i, ∑ j, |R i j|) * (δ * L) = δ * (∑ i, ∑ j, |R i j|) * L by ring]
  funext i
  apply abs_nonpos_iff.mp
  exact (Finset.single_le_sum (fun j _ => abs_nonneg (x j)) (Finset.mem_univ i)).trans hzero

theorem signed_rank_one_singular {r : ℕ} (H R : Matrix (Fin r) (Fin r) ℝ)
    (s : Fin r → ℝ) (hR : H * R = 1)
    (hsg : ∀ i j, s i * R i j * s j = |R i j|) (hpos : 0 < ∑ i, ∑ j, |R i j|) :
    (H - ((∑ i, ∑ j, |R i j|)⁻¹) • Matrix.vecMulVec s s).det = 0 := by
  let S := ∑ i, ∑ j, |R i j|
  let u := R *ᵥ s
  have hsu : dotProduct s u = S := by
    unfold S u dotProduct Matrix.mulVec
    simp only [dotProduct, Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by
      simpa only [mul_assoc] using hsg i j
  have hu : u ≠ 0 := by
    intro h; rw [h, dotProduct_zero] at hsu; exact hpos.ne hsu
  have hHu : H *ᵥ u = s := by
    dsimp [u]; rw [Matrix.mulVec_mulVec, hR, Matrix.one_mulVec]
  have hout : (Matrix.vecMulVec s s) *ᵥ u = S • s := by
    ext i
    change (∑ j, (s i * s j) * u j) = S * s i
    rw [← hsu, mul_comm (dotProduct _ _) _, dotProduct, Finset.mul_sum]
    exact Finset.sum_congr rfl fun j _ => mul_assoc ..
  have hnull : (H - S⁻¹ • Matrix.vecMulVec s s) *ᵥ u = 0 := by
    rw [Matrix.sub_mulVec, Matrix.smul_mulVec, hout, smul_smul, inv_mul_cancel₀ hpos.ne',
      one_smul, hHu, sub_self]
  by_contra hdet
  have hinj := Matrix.mulVec_injective_iff.mpr (Matrix.linearIndependent_cols_of_det_ne_zero hdet)
  exact hu (hinj (hnull.trans (Matrix.mulVec_zero _).symm))

theorem width_ge_of_approximate_needle {n r : ℕ} (x : Fin n → ℝ)
    (T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ) (β δ : ℝ)
    (hδ : 0 ≤ δ) (hbudget : δ * (∑ i, ∑ j, |(hilbert r 1)⁻¹ i j|) < 1)
    (hfit : ∀ k ≤ 2 * r - 2, |needleOutput β k - o ((T ^ k) x)| ≤ δ) : r ≤ n := by
  let p (i : Fin r) := List.replicate i.val ()
  apply width_ge_of_invertible_block x (fun _ : Unit => T) o p p
  apply det_ne_zero_of_inverse_budget (hilbert r 1) (hilbert r 1)⁻¹ _
    (Matrix.nonsing_inv_mul _ (isUnit_iff_ne_zero.mpr (hilbert_det_ne_zero _ _ zero_lt_one)))
    δ hδ _ hbudget
  intro i j
  have h := hfit (j.val + i.val) (by have := i.isLt; have := j.isLt; omega)
  rw [needleOutput_eq] at h
  change |1 / ((i.val : ℝ) + (1 + (j.val : ℝ))) -
    o (wordMap (fun _ : Unit => T) (List.replicate j.val () ++ List.replicate i.val ()) x)| ≤ δ
  rw [← List.replicate_add, unary_word_power]
  simpa only [Nat.cast_add, add_comm, add_left_comm, add_assoc] using h

theorem alternating_hilbert_singular {r : ℕ} (R : Matrix (Fin r) (Fin r) ℝ)
    (hR : hilbert r 1 * R = 1)
    (hs : ∀ i j, (-1 : ℝ) ^ i.val * R i j * (-1) ^ j.val = |R i j|)
    (hp : 0 < ∑ i, ∑ j, |R i j|) :
    (Matrix.of fun i j : Fin r => hilbert r 1 i j -
      (-1 : ℝ) ^ (i.val + j.val) / (∑ i, ∑ j, |R i j|)).det = 0 := by
  have h := signed_rank_one_singular _ _ (fun i : Fin r => (-1 : ℝ) ^ i.val) hR hs hp
  convert h using 2
  ext i j
  simp [Matrix.vecMulVec, pow_add, div_eq_mul_inv, mul_comm]

end HankelAndHilbertPreliminaries

section RectangularCauchyNodeGrid

variable {L : ℕ}

/-- Sparse geometric-scale integer Cauchy node `4^s * (q + t)`. -/
def node (q : ℕ) (i : Fin L × Fin q) : ℕ := 4 ^ i.1.val * (q + i.2.val)

theorem node_pos (q : ℕ) (hq : 0 < q) (i : Fin L × Fin q) : 0 < node q i := by
  unfold node; positivity

theorem node_le (q : ℕ) (_hq : 0 < q) (i : Fin L × Fin q) : node q i ≤ 4 ^ L * (2 * q) :=
  Nat.mul_le_mul (Nat.pow_le_pow_right (by decide) i.1.isLt.le) (by have := i.2.isLt; omega)

private theorem scale_lt (q : ℕ) (_hq : 0 < q) {i j : Fin L × Fin q} (h : i.1 < j.1) :
    node q i < node q j := by
  have hp : 4 ^ (i.1.val + 1) ≤ 4 ^ j.1.val := Nat.pow_le_pow_right (by decide) h
  have hi := i.2.isLt
  calc node q i < 4 ^ i.1.val * (4 * q) := Nat.mul_lt_mul_of_pos_left (by omega) (by positivity)
       _ = 4 ^ (i.1.val + 1) * q := by rw [pow_succ]; ring
       _ ≤ node q j := Nat.mul_le_mul hp (by omega)

theorem node_injective (q : ℕ) (hq : 0 < q) : Function.Injective (node (L := L) q) := by
  rintro ⟨b, t⟩ ⟨c, u⟩ eq
  rcases lt_trichotomy b c with h | rfl | h
  · exact False.elim ((scale_lt q hq (i := (b, t)) (j := (c, u)) h).ne eq)
  · simp only [node, Nat.mul_right_inj (show (4 : ℕ) ^ b.val ≠ 0 by positivity),
      Nat.add_right_inj] at eq
    exact Prod.ext rfl (Fin.ext eq)
  · exact False.elim ((scale_lt q hq (i := (c, u)) (j := (b, t)) h).ne eq.symm)

private def profile (g : ℕ → ℝ) (t j : ℕ) : ℝ :=
  if j < t then g (t - 1 - j) else if t < j then g (j - 1 - t) else 1

private theorem profile_nonneg {g : ℕ → ℝ} (hg : ∀ k, 0 ≤ g k) (t j : ℕ) :
    0 ≤ profile g t j := by unfold profile; split_ifs <;> first | exact hg _ | norm_num

private theorem profile_prod {g : ℕ → ℝ} (hg : ∀ k, 0 ≤ g k) {q : ℕ} (t : Fin q) (M : ℝ)
    (hm : ∀ k ≤ q, (∏ j ∈ Finset.range k, g j) ≤ M) :
    (∏ j : Fin q, profile g t.val j.val) ≤ M ^ 2 := by
  let k := q - (t.val + 1)
  have eq : t.val + 1 + k = q := by dsimp [k]; omega
  have left : (∏ j ∈ Finset.range t.val, profile g t.val j) = ∏ j ∈ Finset.range t.val, g j := by
    rw [← Finset.prod_range_reflect g t.val]
    exact Finset.prod_congr rfl (fun j hj => by simp [profile, Finset.mem_range.mp hj])
  have right : (∏ j ∈ Finset.range k, profile g t.val (t.val + 1 + j)) = ∏ j ∈ Finset.range k, g j := by
    apply Finset.prod_congr rfl
    intro j _
    simp [profile, show ¬ t.val + 1 + j < t.val by omega, show t.val < t.val + 1 + j by omega]
  rw [Fin.prod_univ_eq_prod_range (profile g t.val), ← congrArg Finset.range eq,
    Finset.prod_range_add, Finset.prod_range_succ,
    left, right, show profile g t.val t.val = 1 by simp [profile], mul_one, pow_two]
  exact mul_le_mul (hm _ t.isLt.le) (hm k (by omega))
    (Finset.prod_nonneg (fun i _ => hg i))
    (le_trans (Finset.prod_nonneg (fun i _ => hg i)) (hm t.val t.isLt.le))

private def near (q k : ℕ) : ℝ := (4 * q + k + 1 : ℝ) / (k + 1)

private theorem near_product (q k : ℕ) :
    (∏ j ∈ Finset.range k, near q j) = ((4 * q + k).choose k : ℝ) := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [Finset.prod_range_succ, ih, near, ← mul_div_assoc]
    apply (div_eq_iff (by positivity)).mpr
    have h := Nat.add_one_mul_choose_eq (4 * q + k) k
    exact_mod_cast (by simpa [Nat.mul_comm] using h :
      (4 * q + k).choose k * (4 * q + k + 1) = (4 * q + k + 1).choose (k + 1) * (k + 1))

private theorem near_side (q k : ℕ) (hk : k ≤ q) :
    (∏ j ∈ Finset.range k, near q j) ≤ (2 : ℝ) ^ (5 * q) := by
  rw [near_product]
  exact_mod_cast (Nat.choose_le_two_pow (4 * q + k) k).trans (Nat.pow_le_pow_right (by decide) (by omega))

private def potential (k : ℕ) : ℝ := 1 - 2 / (4 : ℝ) ^ (k + 1)
private def far (k : ℕ) : ℝ := (potential (k + 1) / potential k) ^ 3

private theorem pow_four (k : ℕ) : 4 ≤ (4 : ℝ) ^ (k + 1) := by
  simpa using (pow_le_pow_right₀ (a := (4 : ℝ)) (by norm_num) (show 1 ≤ k + 1 by omega))

private theorem potential_pos (k : ℕ) : 0 < potential k := by
  have h := pow_four k
  unfold potential
  have := (div_lt_one (by positivity : (0 : ℝ) < 4 ^ (k + 1))).mpr (by linarith : (2 : ℝ) < 4 ^ (k + 1))
  linarith

private theorem far_side (k : ℕ) : (∏ j ∈ Finset.range k, far j) ≤ 8 := by
  have telescopes (l : ℕ) : (∏ j ∈ Finset.range l, far j) = (potential l / potential 0) ^ 3 := by
    induction l with
    | zero => simp [(potential_pos 0).ne']
    | succ l ih =>
      rw [Finset.prod_range_succ, ih, far, ← mul_pow]
      field_simp [(potential_pos l).ne', (potential_pos 0).ne']
  rw [telescopes]
  have hp : potential k ≤ 1 := sub_le_self _ (by positivity)
  have hzero : potential 0 = 1 / 2 := by norm_num [potential]
  rw [hzero]
  calc (potential k / (1 / 2)) ^ 3 ≤ (2 : ℝ) ^ 3 :=
        pow_le_pow_left₀ (by have := potential_pos k; positivity) (by linarith) 3
       _ = 8 := by norm_num

private def nodeRatio (q : ℕ) (i j : Fin L × Fin q) : ℝ :=
  ((node q i : ℝ) + (node q j : ℝ)) / |(node q i : ℝ) - (node q j : ℝ)|

private theorem nodeRatio_comm (q : ℕ) (i j : Fin L × Fin q) : nodeRatio q i j = nodeRatio q j i := by
  unfold nodeRatio; rw [add_comm, abs_sub_comm]

private theorem same_scale_ratio (q : ℕ) (b : Fin L) (t u : Fin q) (h : t < u) :
    nodeRatio q (b, t) (b, u) ≤ near q (u.val - 1 - t.val) := by
  let k := u.val - 1 - t.val
  have hu : (u.val : ℝ) = t.val + ((k : ℝ) + 1) := by
    exact_mod_cast (show u.val = t.val + (k + 1) by dsimp [k]; have := h; omega)
  have ht : (t.val : ℝ) ≤ q := by exact_mod_cast t.isLt.le
  have hA : 0 < (4 : ℝ) ^ b.val := by positivity
  have hk : 0 < (k : ℝ) + 1 := by positivity
  change ((node q (b, t) : ℝ) + (node q (b, u) : ℝ)) / |(node q (b, t) : ℝ) - (node q (b, u) : ℝ)| ≤ near q k
  simp only [node, Nat.cast_mul, Nat.cast_pow, Nat.cast_ofNat, Nat.cast_add, near]
  rw [hu, show (4 : ℝ) ^ b.val * (q + t.val) - 4 ^ b.val * (q + (t.val + (k + 1))) =
    -(4 ^ b.val * (k + 1)) by ring, abs_neg, abs_of_pos (mul_pos hA hk)]
  apply (div_le_div_iff₀ (mul_pos hA hk) hk).mpr
  have hh : 2 * ((q : ℝ) + t.val) ≤ 4 * q := by linarith
  have hmul := mul_le_mul_of_nonneg_left hh (mul_nonneg hA.le hk.le)
  linarith only [hmul]

private theorem far_scalar (k : ℕ) : let x := (4 : ℝ) ^ (k + 1); (x + 2) / (x - 2) ≤ far k := by
  let x := (4 : ℝ) ^ (k + 1)
  have hx : 4 ≤ x := pow_four k
  have hden : 0 < x - 2 := by linarith
  let z := (3 : ℝ) / (2 * (x - 2))
  have hz : 0 < z := by dsimp [z]; positivity
  have hpot : potential (k + 1) / potential k = 1 + z := by
    change (1 - 2 / ((4 : ℝ) ^ ((k + 1) + 1))) / (1 - 2 / x) = 1 + 3 / (2 * (x - 2))
    rw [pow_succ]
    change (1 - 2 / (x * 4)) / (1 - 2 / x) = _
    field_simp; ring
  change (x + 2) / (x - 2) ≤ (potential (k + 1) / potential k) ^ 3
  rw [hpot]
  have three : (x + 2) / (x - 2) ≤ 1 + 3 * z := by dsimp [z]; field_simp; linarith
  exact three.trans (by nlinarith [sq_nonneg z, pow_nonneg hz.le 3])

private theorem cross_scale_ratio (q : ℕ) (hq : 0 < q) (b c : Fin L) (t u : Fin q) (h : b < c) :
    nodeRatio q (b, t) (c, u) ≤ far (c.val - 1 - b.val) := by
  let k := c.val - 1 - b.val
  let x := (4 : ℝ) ^ (k + 1)
  let small : ℝ := node q (b, t)
  let big : ℝ := node q (c, u)
  have hgap : b.val + (k + 1) = c.val := by dsimp [k]; have := h; omega
  have hx : 4 ≤ x := pow_four k
  have hbig : small < big := by
    dsimp [small, big]; exact_mod_cast scale_lt q hq (i := (b, t)) (j := (c, u)) h
  have htwo : x * small ≤ 2 * big := by
    change (4 : ℝ) ^ (k + 1) * (node q (b, t) : ℝ) ≤ 2 * (node q (c, u) : ℝ)
    simp only [node, Nat.cast_mul, Nat.cast_pow, Nat.cast_ofNat, Nat.cast_add]
    rw [show (4 : ℝ) ^ c.val = 4 ^ b.val * 4 ^ (k + 1) by rw [← hgap, pow_add] ]
    have ht : (t.val : ℝ) ≤ q := by exact_mod_cast t.isLt.le
    have hu : (0 : ℝ) ≤ u.val := by positivity
    have hmul := mul_le_mul_of_nonneg_left (by linarith : (q : ℝ) + t.val ≤ 2 * (q + u.val))
      (show 0 ≤ (4 : ℝ) ^ b.val * 4 ^ (k + 1) by positivity)
    linarith only [hmul]
  apply le_trans _ (far_scalar k)
  change (small + big) / |small - big| ≤ (x + 2) / (x - 2)
  rw [abs_of_neg (sub_neg.mpr hbig)]
  apply (div_le_div_iff₀ (by linarith) (by linarith)).mpr
  linarith only [htwo]

/-- Uniform product control over any number of geometric scales carrying `q` offsets each. -/
theorem node_ratio_product_le (q : ℕ) (hq : 0 < q) (i : Fin L × Fin q) :
    (∏ j ∈ Finset.univ.erase i, (((node q i : ℝ) + (node q j : ℝ)) /
      |(node q i : ℝ) - (node q j : ℝ)|)) ≤ (2 : ℝ) ^ (18 * q) := by
  classical
  rcases i with ⟨b, t⟩
  let within (j : Fin L × Fin q) := if j.1 = b then profile (near q) t.val j.2.val else 1
  let apart (j : Fin L × Fin q) := profile far b.val j.1.val
  have hn (k : ℕ) : 0 ≤ near q k := by unfold near; positivity
  have hf (k : ℕ) : 0 ≤ far k := by
    unfold far; have := potential_pos k; have := potential_pos (k + 1); positivity
  have hA (j : Fin L × Fin q) : 0 ≤ apart j := profile_nonneg hf _ _
  have diag : within (b, t) * apart (b, t) = 1 := by simp [within, apart, profile]
  have entry (j : Fin L × Fin q) (hne : j ≠ (b, t)) : nodeRatio q (b, t) j ≤ within j * apart j := by
    rcases j with ⟨c, u⟩
    rcases lt_trichotomy b c with h | rfl | h
    · simpa [within, apart, profile, h.ne', h, not_lt_of_ge h.le] using cross_scale_ratio q hq b c t u h
    · have htu : t ≠ u := by intro e; exact hne (by rw [e])
      rcases lt_or_gt_of_ne htu with h | h
      · simpa [within, apart, profile, h, not_lt_of_ge h.le] using same_scale_ratio q b t u h
      · rw [nodeRatio_comm]
        simpa [within, apart, profile, h, not_lt_of_ge h.le] using same_scale_ratio q b u t h
    · rw [nodeRatio_comm]
      simpa [within, apart, profile, h.ne, h, not_lt_of_ge h.le] using cross_scale_ratio q hq c b u t h
  have fullW : (∏ j : Fin L × Fin q, within j) ≤ ((2 : ℝ) ^ (5 * q)) ^ 2 := by
    rw [Fintype.prod_prod_type]
    have row (c : Fin L) : (∏ u : Fin q, within (c, u)) =
        if c = b then ∏ u : Fin q, profile (near q) t.val u.val else 1 := by
      by_cases h : c = b <;> simp [within, h]
    simp_rw [row]
    simpa using profile_prod hn t ((2 : ℝ) ^ (5 * q)) (fun k h => near_side q k h)
  have fullA : (∏ j : Fin L × Fin q, apart j) ≤ ((8 : ℝ) ^ 2) ^ q := by
    rw [Fintype.prod_prod_type]
    simp only [apart, Fin.prod_const, Finset.prod_pow]
    exact pow_le_pow_left₀ (Finset.prod_nonneg fun i _ => profile_nonneg hf _ _)
      (profile_prod hf b 8 (fun k _ => far_side k)) q
  change (∏ j ∈ Finset.univ.erase (b, t), nodeRatio q (b, t) j) ≤ _
  calc
    _ ≤ ∏ j ∈ Finset.univ.erase (b, t), within j * apart j := by
      apply Finset.prod_le_prod
      · intro j _; unfold nodeRatio; positivity
      · intro j hj; exact entry j (Finset.mem_erase.mp hj).1
    _ = ∏ j : Fin L × Fin q, within j * apart j := by
      have h := Finset.prod_erase_mul (s := Finset.univ)
        (fun j => within j * apart j) (Finset.mem_univ (b, t))
      simpa only [diag, mul_one] using h
    _ = (∏ j : Fin L × Fin q, within j) * (∏ j : Fin L × Fin q, apart j) := Finset.prod_mul_distrib
    _ ≤ ((2 : ℝ) ^ (5 * q)) ^ 2 * ((8 : ℝ) ^ 2) ^ q :=
      mul_le_mul fullW fullA (Finset.prod_nonneg fun j _ => hA j) (by positivity)
    _ ≤ (2 : ℝ) ^ (18 * q) := by
      rw [show (8 : ℝ) = 2 ^ 3 by norm_num, ← pow_mul, ← pow_mul, ← pow_mul, ← pow_add]
      exact pow_le_pow_right₀ (by norm_num) (by omega)

end RectangularCauchyNodeGrid

/-! ## Section 2: Sharp Hilbert Memory Radius & Checkerboard Inverse Singularity -/

section SharpHilbertRadius

/-- Any square Cauchy minor on increasing nodes with positive denominators is positive. -/
theorem ordered_cauchy_det_pos {n : ℕ} (x y : Fin n → ℝ) (hx : StrictMono x)
    (hy : StrictMono y) (hp : ∀ i j, 0 < x i + y j) :
    0 < (Matrix.of fun i j => 1 / (x i + y j)).det := by
  induction n with
  | zero => simp
  | succ n ih =>
    let u (i : Fin n) := x i.castSucc
    let v (i : Fin n) := y i.castSucc
    let X := x (Fin.last n)
    let Y := y (Fin.last n)
    let A : Matrix (Fin n) (Fin n) ℝ := Matrix.of fun i j => 1 / (u i + v j)
    let B : Matrix (Fin n) (Fin 1) ℝ := Matrix.of fun i _ => 1 / (u i + Y)
    let C : Matrix (Fin 1) (Fin n) ℝ := Matrix.of fun _ j => 1 / (X + v j)
    let D : Matrix (Fin 1) (Fin 1) ℝ := Matrix.of fun _ _ => 1 / (X + Y)
    have hXY : 0 < X + Y := hp _ _
    let D' : Matrix (Fin 1) (Fin 1) ℝ := Matrix.of fun _ _ => X + Y
    letI : Invertible D :=
      ⟨D', by ext i j; fin_cases i; fin_cases j; simp [D', D, Matrix.mul_apply, hXY.ne'],
        by ext i j; fin_cases i; fin_cases j; simp [D', D, Matrix.mul_apply, hXY.ne']⟩
    have hd : 0 < D.det := by rw [Matrix.det_unique]; exact one_div_pos.mpr hXY
    have hA : 0 < A.det := ih u v (fun _ _ h => hx h) (fun _ _ h => hy h) (fun _ _ => hp _ _)
    let rowFactor (i : Fin n) := (X - u i) / (u i + Y)
    let colFactor (j : Fin n) := (Y - v j) / (X + v j)
    have hr (i : Fin n) : 0 < rowFactor i := div_pos (sub_pos.mpr (hx i.castSucc_lt_last)) (hp _ _)
    have hc (j : Fin n) : 0 < colFactor j := div_pos (sub_pos.mpr (hy j.castSucc_lt_last)) (hp _ _)
    have hs : A - B * ⅟D * C = diagonal rowFactor * A * diagonal colFactor := by
      ext i j
      change (A - B * D' * C) i j = _
      rw [Matrix.mul_diagonal, Matrix.diagonal_mul]
      simp only [Matrix.sub_apply, Matrix.mul_apply,
        Fin.sum_univ_one, Matrix.of_apply, A, B, C, D', rowFactor, colFactor]
      have h1 : u i + v j ≠ 0 := (hp _ _).ne'
      have h2 : u i + Y ≠ 0 := (hp _ _).ne'
      have h3 : X + v j ≠ 0 := (hp _ _).ne'
      field_simp; ring
    let M : Matrix (Fin (n + 1)) (Fin (n + 1)) ℝ := Matrix.of fun i j => 1 / (x i + y j)
    have hblock : M.submatrix finSumFinEquiv finSumFinEquiv = Matrix.fromBlocks A B C D := by
      ext i j
      rcases i with i | i <;> rcases j with j | j
      · rfl
      · fin_cases j; rfl
      · fin_cases i; rfl
      · fin_cases i; fin_cases j; rfl
    change 0 < M.det
    rw [← Matrix.det_submatrix_equiv_self finSumFinEquiv M, hblock, Matrix.det_fromBlocks₂₂, hs,
      Matrix.det_mul, Matrix.det_mul, Matrix.det_diagonal, Matrix.det_diagonal]
    exact mul_pos hd (mul_pos (mul_pos (Finset.prod_pos (fun _ _ => hr _)) hA)
      (Finset.prod_pos (fun _ _ => hc _)))

/-- Every signed inverse entry of `hilbert r 1` is strictly positive (checkerboard sign pattern). -/
theorem hilbert_inverse_checkerboard (r : ℕ) (i j : Fin r) :
    0 < (-1 : ℝ) ^ i.val * (hilbert r 1)⁻¹ i j * (-1 : ℝ) ^ j.val := by
  cases r with
  | zero => exact Fin.elim0 i
  | succ n =>
    have hH : 0 < (hilbert (n + 1) 1).det := by
      apply ordered_cauchy_det_pos (fun i : Fin (n + 1) => (i.val : ℝ)) (fun j => 1 + (j.val : ℝ))
      · intro i j hij; exact Nat.cast_lt.mpr (Fin.mk_lt_mk.mp hij)
      · intro i j hij; exact add_lt_add_right (Nat.cast_lt.mpr (Fin.mk_lt_mk.mp hij)) _
      · intro i j; positivity
    have hminor : 0 < ((hilbert (n + 1) 1).submatrix j.succAbove i.succAbove).det := by
      apply ordered_cauchy_det_pos (fun p : Fin n => ((j.succAbove p).val : ℝ))
        (fun p => 1 + ((i.succAbove p).val : ℝ))
      · intro a b hab; exact Nat.cast_lt.mpr (Fin.mk_lt_mk.mp (j.strictMono_succAbove hab))
      · intro a b hab; exact add_lt_add_right (Nat.cast_lt.mpr (Fin.mk_lt_mk.mp (i.strictMono_succAbove hab))) _
      · intro a b; positivity
    rw [Matrix.inv_def, Matrix.smul_apply, smul_eq_mul, Ring.inverse_eq_inv,
      Matrix.adjugate_fin_succ_eq_det_submatrix, pow_add]
    have oddSign (k : ℕ) : (-1 : ℝ) ^ k * (-1) ^ k = 1 := by rw [← mul_pow]; norm_num
    calc
      0 < (hilbert (n + 1) 1).det⁻¹ * ((hilbert (n + 1) 1).submatrix j.succAbove i.succAbove).det :=
        mul_pos (inv_pos.mpr hH) hminor
      _ = _ := by
        symm
        calc
          _ = ((-1 : ℝ) ^ i.val * (-1) ^ i.val) * ((-1 : ℝ) ^ j.val * (-1) ^ j.val) *
              ((hilbert (n + 1) 1).det⁻¹ *
                ((hilbert (n + 1) 1).submatrix j.succAbove i.succAbove).det) := by ring
          _ = _ := by rw [oddSign, oddSign, one_mul, one_mul]

/-- The positive denominator of the sharp max-error radius on a width-`m` comparison. -/
def inverseMass (m : ℕ) : ℝ := ∑ i, ∑ j, |(hilbert (m + 1) 1)⁻¹ i j|

private def altSign {r : ℕ} (i : Fin r) : ℝ := (-1) ^ i.val

private theorem signed_abs {r : ℕ} (i j : Fin r) :
    altSign i * (hilbert r 1)⁻¹ i j * altSign j = |(hilbert r 1)⁻¹ i j| := by
  unfold altSign
  rw [← abs_of_pos (hilbert_inverse_checkerboard r i j)]
  simp [abs_mul]

theorem inverseMass_pos (m : ℕ) : 0 < inverseMass m := by
  apply Finset.sum_pos _ Finset.univ_nonempty
  intro i _
  apply Finset.sum_pos _ Finset.univ_nonempty
  intro j _
  exact (signed_abs i j) ▸ hilbert_inverse_checkerboard (m + 1) i j

/-- The critical alternating perturbation is singular for every nonempty Hilbert block. -/
theorem boundary_hilbert_singular (m : ℕ) :
    (Matrix.of fun i j : Fin (m + 1) => hilbert (m + 1) 1 i j -
      (-1 : ℝ) ^ (i.val + j.val) / inverseMass m).det = 0 :=
  alternating_hilbert_singular _ (Matrix.mul_nonsing_inv _
    (isUnit_iff_ne_zero.mpr (hilbert_det_ne_zero _ 1 zero_lt_one))) signed_abs (inverseMass_pos m)

/-- A linear companion shift realizes a scalar sequence through its last verified recurrence. -/
theorem realizes_window_recurrence (m : ℕ) (hm : 0 < m) (g : ℕ → ℝ) (c : Fin m → ℝ)
    (hrec : ∀ k ≤ m, g (k + m) = ∑ j, c j * g (k + j.val)) :
    ∃ (x : Fin m → ℝ) (T : (Fin m → ℝ) →ₗ[ℝ] (Fin m → ℝ)) (o : (Fin m → ℝ) →ₗ[ℝ] ℝ),
      ∀ k ≤ 2 * m, o ((T ^ k) x) = g k := by
  let state (k : ℕ) (i : Fin m) := g (k + i.val)
  let T : (Fin m → ℝ) →ₗ[ℝ] (Fin m → ℝ) := LinearMap.pi fun i =>
    if h : i.val + 1 < m then LinearMap.proj ⟨i.val + 1, h⟩
    else ∑ j, c j • LinearMap.proj j
  have shift (i : Fin m) (h : i.val + 1 < m) (z : Fin m → ℝ) : T z i = z ⟨i.val + 1, h⟩ := by
    simp [T, LinearMap.pi_apply, h]
  have step (k : ℕ) (hk : k ≤ m) : T (state k) = state (k + 1) := by
    funext i
    by_cases hi : i.val + 1 < m
    · rw [shift i hi]
      change g (k + (i.val + 1)) = g (k + 1 + i.val)
      congr 1; omega
    · have hil : i.val + 1 = m := by have := i.isLt; omega
      simp only [T, LinearMap.pi_apply, dif_neg hi, LinearMap.sum_apply, LinearMap.smul_apply,
        LinearMap.proj_apply, smul_eq_mul, state]
      rw [show k + 1 + i.val = k + m by omega, hrec k hk]
  have states (k : ℕ) (hk : k ≤ m + 1) : (T ^ k) (state 0) = state k := by
    induction k with
    | zero => rfl
    | succ k ih => rw [pow_succ', Module.End.mul_apply, ih (by omega), step k (by omega)]
  have read (k : ℕ) (i : Fin m) (hk : i.val + k < m) (z : Fin m → ℝ) :
      (T ^ k) z i = z ⟨i.val + k, hk⟩ := by
    induction k generalizing i with
    | zero => rfl
    | succ k ih =>
      rw [pow_succ', Module.End.mul_apply, shift i (by omega), ih _ (by dsimp; omega)]
      congr 1; apply Fin.ext; dsimp; omega
  let first : Fin m := ⟨0, hm⟩
  refine ⟨state 0, T, LinearMap.proj first, fun k hk => ?_⟩
  change (T ^ k) (state 0) first = g k
  by_cases hk' : k ≤ m + 1
  · rw [states k hk']; simp [state, first]
  · obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le (show m + 1 ≤ k by omega)
    rw [add_comm (m + 1) d, pow_add, Module.End.mul_apply, states (m + 1) le_rfl,
      read d first (by dsimp [first]; omega)]
    simp [state, first, Nat.add_comm]

/-- The critical alternating perturbation of the first `2m + 1` outputs is realized by `m` states. -/
theorem endpoint_finite_linear_width (m : ℕ) (β : ℝ) :
    ∃ (x : Fin m → ℝ) (T : (Fin m → ℝ) →ₗ[ℝ] (Fin m → ℝ)) (o : (Fin m → ℝ) →ₗ[ℝ] ℝ),
      ∀ k ≤ 2 * m, o ((T ^ k) x) = needleOutput β k - (-1 : ℝ) ^ k / inverseMass m := by
  by_cases hm : 0 < m
  · let H := hilbert (m + 1) 1
    let R := H⁻¹
    let s : Fin (m + 1) → ℝ := altSign
    let u := R *ᵥ s
    let S := inverseMass m
    let g (k : ℕ) := needleOutput β k - (-1 : ℝ) ^ k / S
    have hsu : dotProduct s u = S := by
      unfold S inverseMass u dotProduct Matrix.mulVec
      simp only [dotProduct, Finset.mul_sum]
      exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by
        simpa only [mul_assoc] using signed_abs i j
    have hHu : H *ᵥ u = s := by
      dsimp only [u, R]
      rw [Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv _ (isUnit_iff_ne_zero.mpr
        (hilbert_det_ne_zero _ 1 zero_lt_one)), Matrix.one_mulVec]
    have hlast : u (Fin.last m) ≠ 0 := by
      have hs (i : Fin (m + 1)) : 0 < s i * u i := by
        change 0 < s i * ∑ j, R i j * s j
        rw [Finset.mul_sum]
        apply Finset.sum_pos _ Finset.univ_nonempty
        intro j _
        simpa only [s, altSign, R, H, mul_assoc] using hilbert_inverse_checkerboard (m + 1) i j
      exact (mul_ne_zero_iff.mp (hs (Fin.last m)).ne').2
    have hsum (i : Fin (m + 1)) : (∑ j : Fin (m + 1), g (i.val + j.val) * u j) = 0 := by
      have hentry (j : Fin (m + 1)) : g (i.val + j.val) = H i j - s i / S * s j := by
        simp only [g, needleOutput_eq, Nat.cast_add, H, hilbert, Matrix.of_apply, s, altSign, pow_add]
        ring
      simp only [hentry, sub_mul, Finset.sum_sub_distrib, mul_assoc]
      rw [← Finset.mul_sum]
      change (H *ᵥ u) i - s i / S * dotProduct s u = 0
      rw [hHu, hsu, div_mul_cancel₀ _ (inverseMass_pos m).ne', sub_self]
    let c (j : Fin m) := -(u j.castSucc) / u (Fin.last m)
    apply realizes_window_recurrence m hm g c
    intro k hk
    have h := hsum ⟨k, by omega⟩
    rw [Fin.sum_univ_castSucc] at h
    change (∑ j : Fin m, g (k + j.val) * u j.castSucc) + g (k + m) * u (Fin.last m) = 0 at h
    have eqSum : (∑ j : Fin m, c j * g (k + j.val)) =
        -(∑ j : Fin m, g (k + j.val) * u j.castSucc) / u (Fin.last m) := by
      rw [← Finset.sum_neg_distrib, Finset.sum_div]
      apply Finset.sum_congr rfl
      intro j _; dsimp [c]; ring
    rw [eqSum]
    apply (eq_div_iff hlast).mpr
    linarith
  · have hm0 : m = 0 := by omega
    subst m
    refine ⟨0, 0, 0, fun k hk => ?_⟩
    have hk0 : k = 0 := by omega
    subst k
    have h : hilbert 1 1 = 1 := by ext i j; fin_cases i; fin_cases j; norm_num [hilbert]
    simp [inverseMass, h, needleOutput_eq]

/-- Every width-`m` realization attains error at least `(inverseMass m)⁻¹` within the first `2m + 1`
outputs. Combined with `endpoint_finite_linear_width`, this gives the exact minimax error. -/
theorem some_error_ge_radius (m : ℕ) (x : Fin m → ℝ)
    (T : (Fin m → ℝ) →ₗ[ℝ] (Fin m → ℝ)) (o : (Fin m → ℝ) →ₗ[ℝ] ℝ) (β : ℝ) :
    ∃ k ≤ 2 * m, (inverseMass m)⁻¹ ≤ |needleOutput β k - o ((T ^ k) x)| := by
  let error (k : ℕ) := |needleOutput β k - o ((T ^ k) x)|
  let w := Finset.range (2 * m + 1)
  obtain ⟨k, hk, hmax⟩ := w.exists_max_image error ⟨0, Finset.mem_range.mpr (by omega)⟩
  have hk' : k ≤ 2 * m := by have := Finset.mem_range.mp hk; omega
  refine ⟨k, hk', ?_⟩
  by_contra! h
  have hbudget : error k * inverseMass m < 1 := by
    simpa only [inv_mul_cancel₀ (inverseMass_pos m).ne'] using
      mul_lt_mul_of_pos_right h (inverseMass_pos m)
  have hw := width_ge_of_approximate_needle (r := m + 1) x T o β (error k)
    (abs_nonneg _) hbudget (fun t ht => hmax t (Finset.mem_range.mpr (by omega)))
  omega

end SharpHilbertRadius

/-! ## Section 3: Christoffel / Gauss–Radau Quadrature & Root-Exponential Modes -/

section StableRadauQuadrature

/-- Uniform moment functional `p ↦ ∫₀¹ p(t) dt` on `ℝ[X]`. -/
def moment : ℝ[X] →ₗ[ℝ] ℝ where
  toFun p := ∫ t : ℝ in 0..1, p.eval t
  map_add' p q := by
    simp only [eval_add]
    exact intervalIntegral.integral_add (p.continuous.intervalIntegrable _ _)
      (q.continuous.intervalIntegrable _ _)
  map_smul' a p := by simp [Polynomial.eval_smul, intervalIntegral.integral_const_mul]

private theorem moment_pow (k : ℕ) : moment (X ^ k) = 1 / ((k : ℝ) + 1) := by
  simp [moment, integral_pow]

private theorem moment_pos {p : ℝ[X]} (hp : p ≠ 0)
    (hn : ∀ x ∈ Ioo (0 : ℝ) 1, 0 ≤ p.eval x) : 0 < moment p := by
  have hex : ∃ x ∈ Ioo (0 : ℝ) 1, p.eval x ≠ 0 := by
    by_contra! h
    exact hp (p.eq_zero_of_infinite_isRoot ((Set.Ioo_infinite (by norm_num : (0 : ℝ) < 1)).mono h))
  obtain ⟨c, hc, hcn⟩ := hex
  have hclos (x : ℝ) (hx : x ∈ Icc (0 : ℝ) 1) : 0 ≤ p.eval x := by
    apply le_on_closure hn continuousOn_const p.continuous.continuousOn
    rwa [closure_Ioo (by norm_num : (0 : ℝ) ≠ 1)]
  have h := intervalIntegral.integral_lt_integral_of_continuousOn_of_le_of_exists_lt
    (by norm_num : (0 : ℝ) < 1) continuousOn_const p.continuous.continuousOn
    (fun x hx => hclos x ⟨hx.1.le, hx.2⟩) ⟨c, ⟨hc.1.le, hc.2.le⟩, lt_of_le_of_ne (hn c hc) hcn.symm⟩
  simpa [moment] using h

/-- An orthogonal polynomial of degree `n` has `n` distinct zeros strictly inside `(0, 1)`. -/
theorem interior_roots_of_orthogonal (n : ℕ) (W P : ℝ[X]) (hW : W ≠ 0) (hP : P ≠ 0)
    (hnW : ∀ x ∈ Ioo (0 : ℝ) 1, 0 ≤ W.eval x) (hdeg : P.natDegree = n)
    (horth : ∀ b : ℝ[X], b.natDegree < n → moment (W * P * b) = 0) :
    ∃ q : Fin n → ℝ, Function.Injective q ∧ ∀ i, q i ∈ Ioo (0 : ℝ) 1 ∧ P.eval (q i) = 0 := by
  classical
  induction n generalizing W P with
  | zero => exact ⟨Fin.elim0, Function.injective_of_subsingleton _, fun i => i.elim0⟩
  | succ n ih =>
    have hzero : moment (W * P) = 0 := by simpa using horth 1 (by simp)
    have hneg : ∃ x ∈ Ioo (0 : ℝ) 1, P.eval x < 0 := by
      by_contra! h
      have hpos := moment_pos (mul_ne_zero hW hP)
        (fun x hx => by rw [eval_mul]; exact mul_nonneg (hnW x hx) (h x hx))
      linarith
    have hpos : ∃ x ∈ Ioo (0 : ℝ) 1, 0 < P.eval x := by
      by_contra! h
      have hp := moment_pos (neg_ne_zero.mpr (mul_ne_zero hW hP))
        (fun x hx => by simpa using neg_nonneg.mpr (mul_nonpos_of_nonneg_of_nonpos (hnW x hx) (h x hx)))
      rw [map_neg, hzero, neg_zero] at hp
      exact lt_irrefl _ hp
    obtain ⟨a, ha, ha'⟩ := hneg
    obtain ⟨b, hb, hb'⟩ := hpos
    obtain ⟨r, hr, hroot⟩ := isPreconnected_Ioo.intermediate_value ha hb P.continuous.continuousOn
      (show (0 : ℝ) ∈ Icc (P.eval a) (P.eval b) from ⟨ha'.le, hb'.le⟩)
    obtain ⟨Q, hQ⟩ := dvd_iff_isRoot.mpr hroot
    let L : ℝ[X] := X - C r
    have hL : L ≠ 0 := X_sub_C_ne_zero r
    have hQ0 : Q ≠ 0 := by intro hz; simp [hz] at hQ; exact hP hQ
    have hdQ : Q.natDegree = n := by
      rw [hQ, natDegree_mul hL hQ0, natDegree_X_sub_C] at hdeg; omega
    have Qorth (b : ℝ[X]) (hb : b.natDegree < n) : moment ((W * L ^ 2) * Q * b) = 0 := by
      have hd : (L * b).natDegree < n + 1 := by
        have := natDegree_mul_le (p := L) (q := b)
        change (X - C r).natDegree + b.natDegree ≥ _ at this
        rw [natDegree_X_sub_C] at this; omega
      have he : (W * L ^ 2) * Q * b = W * P * (L * b) := by rw [hQ]; dsimp [L]; ring
      rw [he, horth _ hd]
    obtain ⟨q, hqi, hqr⟩ := ih (W * L ^ 2) Q (mul_ne_zero hW (pow_ne_zero _ hL)) hQ0
      (fun x hx => by simp only [eval_mul, eval_pow]; exact mul_nonneg (hnW x hx) (sq_nonneg _)) hdQ Qorth
    have distinct : r ∉ Set.range q := by
      rintro ⟨i, hi⟩
      have hqr0 : Q.eval r = 0 := hi ▸ (hqr i).2
      obtain ⟨V, hV⟩ := dvd_iff_isRoot.mpr hqr0
      have hv : V ≠ 0 := by intro hz; simp [hz] at hV; exact hQ0 hV
      have hd : V.natDegree < n + 1 := by
        rw [hV, natDegree_mul hL hv, natDegree_X_sub_C] at hdQ; omega
      have hstrict := moment_pos (p := W * L ^ 2 * V ^ 2)
        (mul_ne_zero (mul_ne_zero hW (pow_ne_zero _ hL)) (pow_ne_zero _ hv))
        (fun x hx => by simp only [eval_mul, eval_pow]; positivity [hnW x hx])
      have he : W * L ^ 2 * V ^ 2 = W * P * V := by rw [hQ, hV]; dsimp [L]; ring
      rw [he, horth _ hd] at hstrict
      exact lt_irrefl _ hstrict
    refine ⟨Fin.cons r q, Fin.cons_injective_iff.mpr ⟨distinct, hqi⟩, ?_⟩
    intro i
    refine Fin.cases ⟨hr, hroot⟩ (fun j => ?_) i
    simp only [Fin.cons_succ]
    exact ⟨(hqr j).1, by rw [hQ, eval_mul, (hqr j).2, mul_zero]⟩

private theorem agree_of_powers {n : ℕ} (F G : ℝ[X] →ₗ[ℝ] ℝ)
    (h : ∀ k ≤ n, F (X ^ k) = G (X ^ k)) (p : ℝ[X]) (hp : p.natDegree ≤ n) : F p = G p := by
  have he := p.as_sum_range_C_mul_X_pow
  conv_lhs => rw [he]
  conv_rhs => rw [he]
  simp only [← smul_eq_C_mul, map_sum, map_smul, smul_eq_mul]
  apply Finset.sum_congr rfl
  intro j hj
  rw [h j (by have := Finset.mem_range.mp hj; omega)]

private theorem basis_eval {m : ℕ} (q : Fin m → ℝ) (hd : Function.Injective q)
    (i j : Fin m) : (Lagrange.basis univ q i).eval (q j) = if i = j then 1 else 0 := by
  by_cases h : i = j
  · subst j; simp [Lagrange.eval_basis_self hd.injOn]
  · simp [h, Lagrange.eval_basis_of_ne h (mem_univ _)]

/-- A degree-`2m` exterior-node quadrature has strictly positive internal coefficients. -/
theorem positive_weights_of_radau_moments {m : ℕ} (q : Fin m → ℝ)
    (hq : ∀ i, 0 < q i ∧ q i < 1) (hd : Function.Injective q) (w : Fin m → ℝ) (d : ℝ)
    (h : ∀ k ≤ 2 * m, 1 / ((k : ℝ) + 1) = d * (-1) ^ k + ∑ i, w i * q i ^ k) : ∀ i, 0 < w i := by
  classical
  let Q : ℝ[X] →ₗ[ℝ] ℝ := d • leval (-1) + ∑ i, w i • leval (q i)
  have exactQ (p : ℝ[X]) (hp : p.natDegree ≤ 2 * m) : moment p = Q p := by
    apply agree_of_powers _ _ _ p hp
    intro k hk
    simpa [Q, moment_pow, leval, LinearMap.sum_apply] using h k hk
  intro i
  let L := Lagrange.basis univ q i
  let W : ℝ[X] := X + C 1
  have hw : W ≠ 0 := by simpa only [W] using X_add_C_ne_zero (1 : ℝ)
  have hL := Lagrange.basis_ne_zero hd.injOn (mem_univ i)
  have hpos := moment_pos (p := W * L ^ 2) (mul_ne_zero hw (pow_ne_zero _ hL))
    (fun x hx => by simp only [W, eval_mul, eval_pow, eval_add, eval_X, eval_C]; positivity [hx.1])
  have hdeg : (W * L ^ 2).natDegree ≤ 2 * m := by
    have h1 := natDegree_mul_le (p := W) (q := L ^ 2)
    rw [show W.natDegree = 1 from natDegree_X_add_C _, natDegree_pow,
      show L.natDegree = m - 1 by simpa [L] using Lagrange.natDegree_basis hd.injOn (mem_univ i)] at h1
    have := i.isLt; omega
  rw [exactQ _ hdeg] at hpos
  simp [Q, W, L, leval, LinearMap.sum_apply, basis_eval q hd, Finset.sum_ite_eq] at hpos
  exact (mul_pos_iff_of_pos_right (by linarith [(hq i).1] : 0 < q i + 1)).mp hpos

private theorem quadrature_of_reproducer (m : ℕ) (hm : 0 < m) (K : ℝ[X]) (hK : K ≠ 0)
    (hdeg : K.natDegree = m) (hs : K.eval (-1) ≠ 0)
    (hrep : ∀ p : ℝ[X], p.natDegree ≤ m → moment (K * p) = p.eval (-1)) :
    ∃ w q : Fin m → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ Function.Injective q ∧
      ∀ k ≤ 2 * m, ∑ i, w i * q i ^ k = 1 / ((k : ℝ) + 1) - (-1 : ℝ) ^ k / K.eval (-1) := by
  classical
  let W : ℝ[X] := X + C 1
  have hw : W ≠ 0 := X_add_C_ne_zero _
  have horth (p : ℝ[X]) (hp : p.natDegree < m) : moment (W * K * p) = 0 := by
    rw [mul_comm W K, mul_assoc, hrep]
    · simp [W]
    · have := natDegree_mul_le (p := W) (q := p)
      rw [show W.natDegree = 1 from natDegree_X_add_C _] at this; omega
  obtain ⟨q, hd, hq⟩ := interior_roots_of_orthogonal m W K hw hK
    (fun x hx => by simp only [W, eval_add, eval_X, eval_C]; linarith [hx.1]) hdeg horth
  let F : ℝ[X] →ₗ[ℝ] ℝ := moment - (K.eval (-1))⁻¹ • leval (-1)
  let w (i : Fin m) := F (Lagrange.basis univ q i)
  have quadr (p : ℝ[X]) (hp : p.natDegree ≤ 2 * m) : F p = ∑ i, w i * p.eval (q i) := by
    let b := p % K
    let a := p / K
    have split : K * a + b = p := EuclideanDomain.div_add_mod p K
    have hb : b.natDegree < m := hdeg ▸ natDegree_mod_lt p (by omega : K.natDegree ≠ 0)
    have ha : a.natDegree ≤ m := by
      by_cases haz : a = 0
      · simp [haz]
      have hl : K * a = p - b := by rw [← split]; ring
      have h := natDegree_sub_le p b
      rw [← hl, natDegree_mul hK haz, hdeg] at h; omega
    have vanish : F (K * a) = 0 := by
      change moment (K * a) - (K.eval (-1))⁻¹ * (K * a).eval (-1) = 0
      rw [hrep _ ha, eval_mul]; field_simp; ring
    have interp := Lagrange.eq_interpolate (f := b) (s := univ) hd.injOn
      (by simpa using (degree_le_natDegree (p := b)).trans_lt (by exact_mod_cast hb))
    have fb : F b = ∑ i, w i * b.eval (q i) := by
      conv_lhs => rw [interp]
      simp only [Lagrange.interpolate_apply, ← smul_eq_C_mul, map_sum, map_smul, smul_eq_mul, w]
      exact Finset.sum_congr rfl fun _ _ => mul_comm ..
    rw [← split, map_add, vanish, zero_add, fb]
    apply Finset.sum_congr rfl
    intro i _; simp [(hq i).2]
  have fit (k : ℕ) (hk : k ≤ 2 * m) :
      ∑ i, w i * q i ^ k = 1 / ((k : ℝ) + 1) - (-1 : ℝ) ^ k / K.eval (-1) := by
    have h := quadr (X ^ k) (by simpa using hk)
    simpa [F, leval, moment_pow, div_eq_mul_inv, mul_comm] using h.symm
  have weight := positive_weights_of_radau_moments q (fun i => (hq i).1) hd w (K.eval (-1))⁻¹
    (fun k hk => by rw [fit k hk]; ring)
  exact ⟨w, q, fun i => ⟨weight i, (hq i).1⟩, hd, fit⟩

/-- The minimax error among arbitrary width-`m` stationary linear machines is attained with `m`
distinct decay rates strictly inside `(0, 1)` and strictly positive output weights. -/
theorem positive_stable_endpoint (m : ℕ) (β : ℝ) :
    ∃ w q : Fin m → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ Function.Injective q ∧
      ∀ k ≤ 2 * m, ∑ i, w i * q i ^ k = needleOutput β k - (-1 : ℝ) ^ k / inverseMass m := by
  classical
  by_cases hm : 0 < m
  · let H := hilbert (m + 1) 1
    let R := H⁻¹
    let s (i : Fin (m + 1)) := (-1 : ℝ) ^ i.val
    let u := R *ᵥ s
    let K := ofFn (m + 1) u
    have hHu : H *ᵥ u = s := by
      dsimp only [u, R]
      rw [Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv _
        (isUnit_iff_ne_zero.mpr (hilbert_det_ne_zero _ 1 zero_lt_one)), Matrix.one_mulVec]
    have hsg (i j : Fin (m + 1)) : s i * R i j * s j = |R i j| := by
      change (-1 : ℝ) ^ i.val * (hilbert (m + 1) 1)⁻¹ i j * (-1 : ℝ) ^ j.val = _
      rw [← abs_of_pos (hilbert_inverse_checkerboard _ i j)]
      simp [abs_mul, R, H]
    have hsu (i : Fin (m + 1)) : s i * u i = ∑ j, |R i j| := by
      change s i * (∑ j, R i j * s j) = _
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun j _ => by simpa only [mul_assoc] using hsg i j
    have hu : u (Fin.last m) ≠ 0 := by
      have hpos : 0 < s (Fin.last m) * u (Fin.last m) := by
        rw [hsu]
        apply Finset.sum_pos _ Finset.univ_nonempty
        intro j _
        rw [← hsg]
        exact hilbert_inverse_checkerboard _ _ _
      exact (mul_ne_zero_iff.mp hpos.ne').2
    have hcoeff : K.coeff m ≠ 0 := by
      rw [show K.coeff m = u (Fin.last m) from ofFn_coeff_eq_val_of_lt u (Nat.lt_succ_self m)]
      exact hu
    have hK : K ≠ 0 := by intro h; simp [h] at hcoeff
    have hdeg : K.natDegree = m :=
      le_antisymm (Nat.le_of_lt_succ (ofFn_natDegree_lt (by omega) u)) (le_natDegree_of_ne_zero hcoeff)
    have heval : K.eval (-1) = inverseMass m := by
      simp only [K, ofFn_eq_sum_monomial, eval_finsetSum, eval_monomial]
      change (∑ i, u i * s i) = ∑ i, ∑ j, |R i j|
      exact Finset.sum_congr rfl fun i _ => (mul_comm ..).trans (hsu i)
    have hrep (p : ℝ[X]) (hp : p.natDegree ≤ m) : moment (K * p) = p.eval (-1) := by
      change (moment.comp (LinearMap.mulLeft ℝ K)) p = (leval (-1)) p
      apply agree_of_powers _ _ _ p hp
      intro k hk
      let i : Fin (m + 1) := ⟨k, by omega⟩
      change moment (K * X ^ k) = (X ^ k).eval (-1)
      simp only [K, ofFn_eq_sum_monomial, Finset.sum_mul, map_sum,
        ← C_mul_X_pow_eq_monomial, smul_mul_assoc, ← pow_add, ← smul_eq_C_mul, map_smul, smul_eq_mul,
        moment_pow, eval_pow, eval_X]
      calc
        _ = (H *ᵥ u) i := by
          apply Finset.sum_congr rfl
          intro j _
          change u j * (1 / (((j.val + k : ℕ) : ℝ) + 1)) = 1 / ((k : ℝ) + (1 + (j.val : ℝ))) * u j
          push_cast; ring
        _ = _ := congrFun hHu i
    obtain ⟨w, q, hpos, hd, hfit⟩ := quadrature_of_reproducer m hm K hK hdeg
      (heval ▸ (inverseMass_pos m).ne') hrep
    exact ⟨w, q, hpos, hd, fun k hk => by simpa only [heval, needleOutput_eq] using hfit k hk⟩
  · have hm0 : m = 0 := by omega
    subst m
    refine ⟨Fin.elim0, Fin.elim0, fun i => i.elim0, Function.injective_of_subsingleton _, fun k hk => ?_⟩
    have hk0 : k = 0 := by omega
    subst k
    have h : hilbert 1 1 = 1 := by ext i j; fin_cases i; fin_cases j; norm_num [hilbert]
    simp [inverseMass, h, needleOutput_eq]

/-- The full exterior-node Gauss–Radau formula integrates every polynomial through degree `2m`
exactly. -/
theorem positive_exterior_rule (m : ℕ) :
    ∃ w q : Fin m → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ Function.Injective q ∧
      ∀ p : ℝ[X], p.natDegree ≤ 2 * m →
        moment p = (inverseMass m)⁻¹ * p.eval (-1) + ∑ i, w i * p.eval (q i) := by
  obtain ⟨w, q, hpos, hinj, hfit⟩ := positive_stable_endpoint m 0
  refine ⟨w, q, hpos, hinj, fun p hp => ?_⟩
  let F : ℝ[X] →ₗ[ℝ] ℝ := (inverseMass m)⁻¹ • leval (-1) + ∑ i, w i • leval (q i)
  suffices h : moment p = F p by simpa [F, leval, LinearMap.sum_apply] using h
  apply agree_of_powers _ _ _ p hp
  intro k hk
  simp only [F, LinearMap.add_apply, LinearMap.smul_apply, LinearMap.sum_apply, smul_eq_mul,
    leval, LinearMap.coe_mk, AddHom.coe_mk, eval_pow, eval_X, moment_pow]
  rw [hfit k hk, needleOutput_eq]; ring

private def leftThirdMap : ℝ[X] := C (1 / 3) - C (1 / 3) * X
private def rightThirdMap : ℝ[X] := C (1 / 3) + C (2 / 3) * X

private theorem moment_split_thirds (k : ℕ) : moment (X ^ k) =
    (1 / 3) * moment (leftThirdMap ^ k) + (2 / 3) * moment (rightThirdMap ^ k) := by
  have left := intervalIntegral.smul_integral_comp_sub_mul
    (a := (0 : ℝ)) (b := 1) (fun x : ℝ => x ^ k) (1 / 3) (1 / 3)
  have right := intervalIntegral.smul_integral_comp_add_mul
    (a := (0 : ℝ)) (b := 1) (fun x : ℝ => x ^ k) (2 / 3) (1 / 3)
  simp only [smul_eq_mul] at left right
  norm_num only [mul_zero, mul_one, sub_zero, sub_self, add_zero, add_div'] at left right
  simp only [moment, leftThirdMap, rightThirdMap, LinearMap.coe_mk, AddHom.coe_mk, eval_pow, eval_X,
    eval_sub, eval_add, eval_C, eval_mul]
  rw [left, right]; norm_num; ring

/-- Affine contraction preserves an absolute bound shared by every monomial moment error. -/
theorem affine_moment_error (F : ℝ[X] →ₗ[ℝ] ℝ) (ε a b : ℝ)
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hab : a + b = 1)
    (h : ∀ j : ℕ, |F (X ^ j)| ≤ ε) (k : ℕ) : |F ((C a + C b * X) ^ k)| ≤ ε := by
  let T := C a + C b * X
  have allP (n : ℕ) (j : ℕ) : |F (X ^ j * T ^ n)| ≤ ε := by
    induction n generalizing j with
    | zero => simpa using h j
    | succ n ih =>
      have split : X ^ j * T ^ (n + 1) = a • (X ^ j * T ^ n) + b • (X ^ (j + 1) * T ^ n) := by
        rw [pow_succ T, pow_succ X, smul_eq_C_mul, smul_eq_C_mul]; dsimp [T]; ring
      rw [split, map_add, map_smul, map_smul, smul_eq_mul, smul_eq_mul]
      refine (abs_add_le ..).trans ?_
      rw [abs_mul, abs_mul, abs_of_nonneg ha, abs_of_nonneg hb]
      exact (add_le_add (mul_le_mul_of_nonneg_left (ih j) ha)
        (mul_le_mul_of_nonneg_left (ih (j + 1)) hb)).trans_eq (by rw [← add_mul, hab, one_mul])
  simpa [T] using allP k 0

private theorem reflected_rule (p : ℕ) :
    ∃ w q : Fin (p + 1) → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i ≤ 2 / 3) ∧ (∑ i, w i) = 1 ∧
      ∀ k : ℕ, |moment (leftThirdMap ^ k) - ∑ i, w i * q i ^ k| ≤ (2 / 3 : ℝ) ^ (2 * p + 1) := by
  obtain ⟨u, t, ht, _, hex⟩ := positive_exterior_rule p
  let d := (inverseMass p)⁻¹
  let w : Fin (p + 1) → ℝ := Fin.cons d u
  let q : Fin (p + 1) → ℝ := Fin.cons (2 / 3 : ℝ) (fun i => 1 / 3 - (1 / 3) * t i)
  have hp (i : Fin (p + 1)) : 0 < w i ∧ 0 < q i ∧ q i ≤ 2 / 3 := by
    refine Fin.cases ⟨inv_pos.mpr (inverseMass_pos p), by norm_num [q], le_rfl⟩ (fun j => ?_) i
    simp only [w, q, Fin.cons_succ]
    obtain ⟨hu, ht0, ht1⟩ := ht j
    exact ⟨hu, by linarith, by linarith⟩
  have norm : (∑ i, w i) = 1 := by
    have h := hex (1 : ℝ[X]) (by simp)
    rw [Fin.sum_univ_succ]; simpa [w, d, moment] using h.symm
  refine ⟨w, q, hp, norm, fun k => ?_⟩
  by_cases hk : k ≤ 2 * p
  · have hdeg : (leftThirdMap ^ k).natDegree ≤ 2 * p := by
      have h1 : leftThirdMap.natDegree ≤ 1 := by apply (natDegree_sub_le ..).trans; simp
      rw [natDegree_pow]; simpa using (Nat.mul_le_mul_left k h1).trans (by simpa)
    have h := hex (leftThirdMap ^ k) hdeg
    rw [Fin.sum_univ_succ, h]; norm_num [w, q, d, leftThirdMap]
  · let B := (2 / 3 : ℝ) ^ k
    have HB : B ≤ (2 / 3 : ℝ) ^ (2 * p + 1) :=
      pow_le_pow_of_le_one (by norm_num) (by norm_num) (by omega)
    have bounds (v : ℝ) (h0 : 0 ≤ v) (h1 : v ≤ 2 / 3) : 0 ≤ v ^ k ∧ v ^ k ≤ B :=
      ⟨pow_nonneg h0 _, pow_le_pow_left₀ h0 h1 _⟩
    have ma : 0 ≤ moment (leftThirdMap ^ k) ∧ moment (leftThirdMap ^ k) ≤ B := by
      have he (x : ℝ) (hx : x ∈ Icc (0 : ℝ) 1) :
          0 ≤ (leftThirdMap ^ k).eval x ∧ (leftThirdMap ^ k).eval x ≤ B := by
        simp only [leftThirdMap, eval_pow, eval_sub, eval_C, eval_mul, eval_X]
        exact bounds _ (by linarith [hx.2]) (by linarith [hx.1])
      constructor
      · apply intervalIntegral.integral_nonneg zero_le_one (fun x hx => (he x hx).1)
      · have h := intervalIntegral.integral_mono_on (μ := volume) (a := (0 : ℝ)) (b := 1) zero_le_one
          ((leftThirdMap ^ k).continuous.intervalIntegrable _ _) (continuous_const.intervalIntegrable _ _)
          (fun x hx => (he x hx).2)
        simpa [moment] using h
    have mb : 0 ≤ ∑ i, w i * q i ^ k := Finset.sum_nonneg fun i _ =>
      mul_nonneg (hp i).1.le (pow_nonneg (hp i).2.1.le _)
    have mb' : (∑ i, w i * q i ^ k) ≤ B := by
      calc _ ≤ ∑ i, w i * B := Finset.sum_le_sum fun i _ =>
            mul_le_mul_of_nonneg_left (bounds _ (hp i).2.1.le (hp i).2.2).2 (hp i).1.le
        _ = B := by rw [← Finset.sum_mul, norm, one_mul]
    exact (abs_le.mpr ⟨by linarith [ma.1], by linarith [ma.2]⟩ : |_ - _| ≤ B).trans HB

private def UniformModes (n : ℕ) (ε : ℝ) : Prop :=
  ∃ w q : Fin n → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ (∑ i, w i) = 1 ∧
    ∀ k : ℕ, |1 / ((k : ℝ) + 1) - ∑ i, w i * q i ^ k| ≤ ε

theorem positive_modes_geometric_panels (p L : ℕ) :
    ∃ w q : Fin (L * (p + 1) + 1) → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ (∑ i, w i) = 1 ∧
      ∀ k : ℕ, |1 / ((k : ℝ) + 1) - ∑ i, w i * q i ^ k| ≤ (2 / 3 : ℝ) ^ (2 * p + 1) + (2 / 3 : ℝ) ^ L := by
  classical
  obtain ⟨u, t, ht, hn, he⟩ := reflected_rule p
  induction L with
  | zero =>
    refine ⟨fun _ => 1, fun _ => 1 / 2, fun _ => ⟨by norm_num, by norm_num, by norm_num⟩, by simp, ?_⟩
    intro k
    simp only [one_mul, pow_zero]
    have h1 : 0 ≤ 1 / ((k : ℝ) + 1) := by positivity
    have h2 : 1 / ((k : ℝ) + 1) ≤ 1 := by apply (div_le_iff₀ (by positivity)).mpr; simp
    have h3 : 0 ≤ (1 / 2 : ℝ) ^ k := by positivity
    have h4 : (1 / 2 : ℝ) ^ k ≤ 1 := pow_le_one₀ (by norm_num) (by norm_num)
    have herr : |1 / ((k : ℝ) + 1) - (1 / 2 : ℝ) ^ k| ≤ 1 := abs_le.mpr ⟨by linarith, by linarith⟩
    have hbound : 1 ≤ (2 / 3 : ℝ) ^ (2 * p + 1) + 1 := le_add_of_nonneg_left (by positivity)
    simpa using herr.trans hbound
  | succ L ih =>
    obtain ⟨w, q, hpos, hw, hfit⟩ := ih
    change UniformModes ((L + 1) * (p + 1) + 1) _
    rw [show (L + 1) * (p + 1) + 1 = (p + 1) + (L * (p + 1) + 1) by rw [Nat.succ_mul]; omega]
    unfold UniformModes
    let w' := Fin.append (fun i => (1 / 3 : ℝ) * u i) (fun j => (2 / 3 : ℝ) * w j)
    let q' := Fin.append t (fun j => (1 / 3 : ℝ) + (2 / 3) * q j)
    refine ⟨w', q', ?_, ?_, fun k => ?_⟩
    · intro i
      refine Fin.addCases (fun j => ?_) (fun j => ?_) i
      · simp only [w', q', Fin.append_left]
        exact ⟨by positivity [(ht j).1], (ht j).2.1, by linarith [(ht j).2.2]⟩
      · simp only [w', q', Fin.append_right]
        exact ⟨by positivity [(hpos j).1], by linarith [(hpos j).2.1], by linarith [(hpos j).2.2]⟩
    · simp only [w', Fin.sum_univ_add, Fin.append_left, Fin.append_right, ← Finset.mul_sum, hn, hw]
      norm_num
    · let F : ℝ[X] →ₗ[ℝ] ℝ := moment - ∑ j, w j • leval (q j)
      let E : ℝ := (2 / 3) ^ (2 * p + 1) + (2 / 3) ^ L
      have mono (j : ℕ) : |F (X ^ j)| ≤ E := by
        simpa [F, E, LinearMap.sum_apply, leval, moment_pow] using hfit j
      have affine := affine_moment_error F E (1 / 3) (2 / 3) (by norm_num) (by norm_num) (by norm_num) mono k
      have right : |moment (rightThirdMap ^ k) - ∑ j, w j * ((1 / 3 : ℝ) + (2 / 3) * q j) ^ k| ≤ E := by
        simpa [F, rightThirdMap, leval, LinearMap.sum_apply] using affine
      let leftError := moment (leftThirdMap ^ k) - ∑ i, u i * t i ^ k
      let rightError := moment (rightThirdMap ^ k) - ∑ j, w j * ((1 / 3 : ℝ) + (2 / 3) * q j) ^ k
      have eqError : 1 / ((k : ℝ) + 1) - ∑ i, w' i * q' i ^ k = (1 / 3) * leftError + (2 / 3) * rightError := by
        rw [← moment_pow, moment_split_thirds]
        simp only [w', q', Fin.sum_univ_add, Fin.append_left, Fin.append_right, mul_assoc,
          ← Finset.mul_sum, leftError, rightError]
        ring
      rw [eqError]
      refine (abs_add_le ..).trans ?_
      rw [abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 3),
        abs_of_pos (by norm_num : (0 : ℝ) < 2 / 3)]
      refine (add_le_add (mul_le_mul_of_nonneg_left (he k) (by norm_num))
        (mul_le_mul_of_nonneg_left right (by norm_num))).trans ?_
      dsimp [E]; rw [pow_succ (2 / 3 : ℝ) L]; linarith

theorem positive_modes_root_exponential (p : ℕ) :
    ∃ w q : Fin ((2 * p + 1) * (p + 1) + 1) → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ (∑ i, w i) = 1 ∧
      ∀ k : ℕ, |1 / ((k : ℝ) + 1) - ∑ i, w i * q i ^ k| ≤ 2 * (2 / 3 : ℝ) ^ (2 * p + 1) := by
  obtain ⟨w, q, hp, hw, he⟩ := positive_modes_geometric_panels p (2 * p + 1)
  exact ⟨w, q, hp, hw, fun k => by simpa only [two_mul] using he k⟩

end StableRadauQuadrature

/-! ## Section 4: Dyadic Panel Halving Quadrature (Absolute & Relative Upper Bounds) -/

section JointPanelQuadrature

private theorem terminal_rule (p : ℕ) :
    ∃ w q : Fin (p + 1) → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ (∑ i, w i) = 1 ∧
      ∀ k : ℕ, |1 / ((k : ℝ) + 1) - ∑ i, w i * q i ^ k| ≤ ((2 : ℝ) ^ (2 * p))⁻¹ * (2 + 2 ^ k) := by
  classical
  obtain ⟨u, t, ht, _, hex⟩ := positive_exterior_rule p
  let d := (inverseMass p)⁻¹
  let P : ℝ[X] := (1 - X) ^ (2 * p)
  have hpdeg : P.natDegree ≤ 2 * p := by
    have h : (1 - X : ℝ[X]).natDegree ≤ 1 := (natDegree_sub_le ..).trans (by simp)
    simpa [P, natDegree_pow] using Nat.mul_le_mul_left (2 * p) h
  have hm : moment P ≤ 1 := by
    have h := intervalIntegral.integral_mono_on (μ := volume) (a := (0 : ℝ)) (b := 1) zero_le_one
      (P.continuous.intervalIntegrable _ _) (continuous_const.intervalIntegrable _ _)
      (g := fun _ => (1 : ℝ)) (fun x hx => by
        simpa [P] using pow_le_one₀ (by linarith [hx.2] : 0 ≤ 1 - x) (by linarith [hx.1] : 1 - x ≤ 1) (n := 2 * p))
    simpa [moment] using h
  have hs : 0 ≤ ∑ i, u i * P.eval (t i) := Finset.sum_nonneg fun i _ => by
    simp only [P, eval_pow, eval_sub, eval_one, eval_X]
    exact mul_nonneg (ht i).1.le (pow_nonneg (by linarith [(ht i).2.2]) _)
  have hd : d ≤ ((2 : ℝ) ^ (2 * p))⁻¹ := by
    rw [← one_div, le_div_iff₀ (by positivity)]
    rw [hex P hpdeg] at hm
    have hh : P.eval (-1) = (2 : ℝ) ^ (2 * p) := by norm_num [P]
    rw [hh] at hm; dsimp [d]; linarith
  let w : Fin (p + 1) → ℝ := Fin.cons d u
  let q : Fin (p + 1) → ℝ := Fin.cons (1 / 2 : ℝ) t
  have pos (i : Fin (p + 1)) : 0 < w i ∧ 0 < q i ∧ q i < 1 :=
    Fin.cases ⟨inv_pos.mpr (inverseMass_pos p), by norm_num [q], by norm_num [q]⟩ (fun j => ht j) i
  have unit : (∑ i, w i) = 1 := by
    have h := hex (1 : ℝ[X]) (by simp)
    rw [Fin.sum_univ_succ]; simpa [w, d, moment] using h.symm
  refine ⟨w, q, pos, unit, fun k => ?_⟩
  let B := ((2 : ℝ) ^ (2 * p))⁻¹
  have hB : 0 < B := by dsimp [B]; positivity
  by_cases hk : k ≤ 2 * p
  · have h := hex (X ^ k) (by simpa)
    rw [moment_pow] at h
    simp only [eval_pow, eval_X] at h
    rw [h, Fin.sum_univ_succ]
    simp only [w, q, Fin.cons_succ, Fin.cons_zero]
    change |d * (-1 : ℝ) ^ k + _ - (d * (1 / 2 : ℝ) ^ k + _)| ≤ B * (2 + 2 ^ k)
    rw [show d * (-1 : ℝ) ^ k + (∑ i, u i * t i ^ k) - (d * (1 / 2 : ℝ) ^ k + ∑ i, u i * t i ^ k) =
      d * ((-1 : ℝ) ^ k - (1 / 2 : ℝ) ^ k) by ring, abs_mul, abs_of_pos (inv_pos.mpr (inverseMass_pos p))]
    have hsub : |(-1 : ℝ) ^ k - (1 / 2 : ℝ) ^ k| ≤ 2 := by
      have h0 : |(1 / 2 : ℝ) ^ k| ≤ 1 := by
        rw [abs_of_nonneg (by positivity)]; exact pow_le_one₀ (by norm_num) (by norm_num)
      have h1 : |(-1 : ℝ) ^ k| = 1 := by simp
      have ha := abs_add_le ((-1 : ℝ) ^ k) (-((1 / 2 : ℝ) ^ k))
      rw [abs_neg, ← sub_eq_add_neg] at ha
      linarith only [ha, h0, h1]
    calc _ ≤ d * 2 := mul_le_mul_of_nonneg_left hsub (inv_pos.mpr (inverseMass_pos p)).le
      _ ≤ B * 2 := mul_le_mul_of_nonneg_right hd (by norm_num)
      _ ≤ _ := mul_le_mul_of_nonneg_left (by linarith [pow_pos (by norm_num : (0 : ℝ) < 2) k]) hB.le
  · have happrox0 : 0 ≤ ∑ i, w i * q i ^ k :=
      Finset.sum_nonneg fun i _ => mul_nonneg (pos i).1.le (pow_nonneg (pos i).2.1.le _)
    have happrox1 : ∑ i, w i * q i ^ k ≤ 1 := by
      rw [← unit]
      exact Finset.sum_le_sum fun i _ => mul_le_of_le_one_right (pos i).1.le (pow_le_one₀ (pos i).2.1.le (pos i).2.2.le)
    have hr : 1 / ((k : ℝ) + 1) ≤ 1 := (div_le_iff₀ (by positivity)).mpr (by simp)
    have h : 1 ≤ B * (2 : ℝ) ^ k := calc
      1 = B * 2 ^ (2 * p) := by dsimp [B]; field_simp
      _ ≤ _ := mul_le_mul_of_nonneg_left (pow_le_pow_right₀ (by norm_num) (by omega)) hB.le
    exact (abs_le.mpr ⟨by linarith [show 0 ≤ 1 / ((k : ℝ) + 1) by positivity], by linarith⟩ :
      |1 / ((k : ℝ) + 1) - ∑ i, w i * q i ^ k| ≤ 1).trans (h.trans (by nlinarith))

private theorem affine_envelope (F : ℝ[X] →ₗ[ℝ] ℝ) (A B v : ℝ)
    (h : ∀ j : ℕ, |F (X ^ j)| ≤ A + B * v ^ j) (k : ℕ) :
    |F ((C (1 / 2 : ℝ) + C (1 / 2 : ℝ) * X) ^ k)| ≤ A + B * ((1 + v) / 2) ^ k := by
  let T : ℝ[X] := C (1 / 2) + C (1 / 2) * X
  have aux (n j : ℕ) : |F (X ^ j * T ^ n)| ≤ A + B * v ^ j * ((1 + v) / 2) ^ n := by
    induction n generalizing j with
    | zero => simpa using h j
    | succ n ih =>
      have decomp : X ^ j * T ^ (n + 1) = (1 / 2 : ℝ) • (X ^ j * T ^ n) + (1 / 2 : ℝ) • (X ^ (j + 1) * T ^ n) := by
        rw [pow_succ T, pow_succ X, smul_eq_C_mul, smul_eq_C_mul]; dsimp [T]; ring
      rw [decomp, map_add, map_smul, map_smul, smul_eq_mul, smul_eq_mul]
      refine (abs_add_le ..).trans ?_
      rw [abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2)]
      have h0 := ih j
      have h1 := ih (j + 1)
      rw [pow_succ v] at h1
      rw [pow_succ ((1 + v) / 2)]
      linarith only [h0, h1]
  simpa [T] using aux k 0

/-- Monomial substitution on the right half of the unit interval. -/
def rightMap : ℝ[X] := C (1 / 2) + C (1 / 2) * X

/-- Split a uniform moment into its two affine half-interval moments. -/
theorem moment_halves (k : ℕ) :
    moment (X ^ k) = (1 / 2) * (1 / 2) ^ k * moment (X ^ k) + (1 / 2) * moment (rightMap ^ k) := by
  have left := intervalIntegral.smul_integral_comp_mul_left (a := (0 : ℝ)) (b := 1)
    (fun x : ℝ => x ^ k) (1 / 2 : ℝ)
  have right := intervalIntegral.smul_integral_comp_add_mul
    (a := (0 : ℝ)) (b := 1) (fun x : ℝ => x ^ k) (1 / 2) (1 / 2)
  simp only [smul_eq_mul] at left right
  norm_num only [mul_zero, mul_one, add_zero, add_div'] at left right
  simp only [moment, rightMap, LinearMap.coe_mk, AddHom.coe_mk, eval_pow, eval_X, eval_add, eval_C, eval_mul]
  have add := intervalIntegral.integral_add_adjacent_intervals
    (μ := volume) (a := (0 : ℝ)) (b := 1 / 2) (c := 1) (f := fun x : ℝ => x ^ k)
    ((continuous_id.pow k).intervalIntegrable _ _) ((continuous_id.pow k).intervalIntegrable _ _)
  simp_rw [mul_pow, intervalIntegral.integral_const_mul] at left
  rw [← mul_assoc] at left
  simp only [one_div] at *
  linarith

private def PanelEnvelope (n : ℕ) (B v : ℝ) : Prop :=
  ∃ w q : Fin n → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ (∑ i, w i) = 1 ∧
    ∀ k : ℕ, |1 / ((k : ℝ) + 1) - ∑ i, w i * q i ^ k| ≤ B * (3 + v ^ k)

/-- Each halving panel reduces the growth of the terminal moment-error envelope. -/
theorem panel_envelope (p L : ℕ) :
    ∃ w q : Fin ((L + 1) * (p + 1)) → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ (∑ i, w i) = 1 ∧
      ∀ k : ℕ, |1 / ((k : ℝ) + 1) - ∑ i, w i * q i ^ k| ≤ ((2 : ℝ) ^ (2 * p))⁻¹ * (3 + (1 + ((2 : ℝ) ^ L)⁻¹) ^ k) := by
  classical
  let B := ((2 : ℝ) ^ (2 * p))⁻¹
  have hB : 0 < B := by dsimp [B]; positivity
  obtain ⟨u, t, ht, hu, he⟩ := terminal_rule p
  change PanelEnvelope ((L + 1) * (p + 1)) B (1 + ((2 : ℝ) ^ L)⁻¹)
  induction L with
  | zero =>
    rw [show (0 + 1) * (p + 1) = p + 1 by omega, pow_zero, inv_one]
    unfold PanelEnvelope
    refine ⟨u, t, ht, hu, fun k => (he k).trans ?_⟩
    norm_num only [one_add_one_eq_two]
    exact mul_le_mul_of_nonneg_left (by linarith) hB.le
  | succ L ih =>
    obtain ⟨w, q, hpos, hw, hfit⟩ := ih
    rw [show (L + 1 + 1) * (p + 1) = (p + 1) + ((L + 1) * (p + 1)) by rw [Nat.succ_mul]; omega]
    unfold PanelEnvelope
    let w' : Fin ((p + 1) + (L + 1) * (p + 1)) → ℝ :=
      Fin.append (fun i => (1 / 2 : ℝ) * u i) (fun i => (1 / 2 : ℝ) * w i)
    let q' : Fin ((p + 1) + (L + 1) * (p + 1)) → ℝ :=
      Fin.append (fun i => (1 / 2 : ℝ) * t i) (fun i => (1 / 2 : ℝ) + (1 / 2) * q i)
    refine ⟨w', q', ?_, ?_, fun k => ?_⟩
    · intro i
      refine Fin.addCases (fun j => ?_) (fun j => ?_) i
      · simp only [w', q', Fin.append_left]
        exact ⟨by linarith [(ht j).1], by linarith [(ht j).2.1], by linarith [(ht j).2.2]⟩
      · simp only [w', q', Fin.append_right]
        exact ⟨by linarith [(hpos j).1], by linarith [(hpos j).2.1], by linarith [(hpos j).2.2]⟩
    · simp only [w', Fin.sum_univ_add, Fin.append_left, Fin.append_right, ← Finset.mul_sum, hu, hw]
      norm_num
    · let v := 1 + ((2 : ℝ) ^ L)⁻¹
      let F : ℝ[X] →ₗ[ℝ] ℝ := moment - ∑ j, w j • leval (q j)
      have hmono (j : ℕ) : |F (X ^ j)| ≤ 3 * B + B * v ^ j := by
        have := hfit j
        calc _ ≤ B * (3 + v ^ j) := by simpa [F, B, v, moment_pow, leval, LinearMap.sum_apply] using this
          _ = _ := by ring
      have affine := affine_envelope F (3 * B) B v hmono k
      have right : |moment (rightMap ^ k) - ∑ i, w i * ((1 / 2 : ℝ) + (1 / 2) * q i) ^ k| ≤
          3 * B + B * ((1 + v) / 2) ^ k := by
        simpa [F, rightMap, leval, LinearMap.sum_apply] using affine
      let E := (1 / 2 : ℝ) ^ k * (1 / ((k : ℝ) + 1) - ∑ i, u i * t i ^ k)
      have left : |E| ≤ 3 * B := by
        dsimp [E]
        rw [abs_mul, abs_of_pos (pow_pos (by norm_num) _)]
        refine (mul_le_mul_of_nonneg_left (he k) (by positivity)).trans ?_
        change (1 / 2 : ℝ) ^ k * (B * (2 + 2 ^ k)) ≤ 3 * B
        have h0 := pow_le_one₀ (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num : (1 / 2 : ℝ) ≤ 1) (n := k)
        have h1 : (1 / 2 : ℝ) ^ k * 2 ^ k = 1 := by rw [← mul_pow]; norm_num
        nlinarith [mul_le_mul_of_nonneg_right h0 hB.le, congrArg (fun x : ℝ => B * x) h1]
      let G := moment (rightMap ^ k) - ∑ i, w i * ((1 / 2 : ℝ) + (1 / 2) * q i) ^ k
      have split : 1 / ((k : ℝ) + 1) - ∑ i, w' i * q' i ^ k = (1 / 2) * E + (1 / 2) * G := by
        have hm := moment_halves k
        rw [moment_pow] at hm
        rw [Fin.sum_univ_add]
        simp only [w', q', Fin.append_left, Fin.append_right, mul_pow, E, G]
        have hleft : (∑ i, (1 / 2 * u i) * ((1 / 2 : ℝ) ^ k * t i ^ k)) =
            (1 / 2) * (1 / 2 : ℝ) ^ k * (∑ i, u i * t i ^ k) := by
          rw [Finset.mul_sum]; apply Finset.sum_congr rfl; intro i _; ring
        rw [hleft]; simp_rw [mul_assoc, ← Finset.mul_sum]; linarith only [hm]
      rw [split]
      refine (abs_add_le ..).trans ?_
      rw [abs_mul (1 / 2 : ℝ) E, abs_mul (1 / 2 : ℝ) G, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2)]
      have hv : (1 + v) / 2 = 1 + ((2 : ℝ) ^ (L + 1))⁻¹ := by dsimp [v]; rw [pow_succ]; field_simp; ring
      rw [hv] at right
      change _ ≤ B * (3 + (1 + ((2 : ℝ) ^ (L + 1))⁻¹) ^ k)
      change |G| ≤ _ at right
      have hterm : 0 ≤ B * (1 + ((2 : ℝ) ^ (L + 1))⁻¹) ^ k := by positivity
      linarith

/-- Through any horizon at most `(b + 1) * 2^L`, `(L + 1) * (2b + 5)` positive stable modes give
strictly better than `b` bits of absolute accuracy. -/
theorem joint_horizon_precision_upper (b L H : ℕ) (h : H ≤ (b + 1) * 2 ^ L) :
    ∃ w q : Fin ((L + 1) * (2 * b + 5)) → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ (∑ i, w i) = 1 ∧
      ∀ k ≤ H, |1 / ((k : ℝ) + 1) - ∑ i, w i * q i ^ k| < ((2 : ℝ) ^ b)⁻¹ := by
  obtain ⟨w, q, hpos, hu, he⟩ := panel_envelope (2 * b + 4) L
  refine ⟨w, q, hpos, hu, fun k hk => (he k).trans_lt ?_⟩
  let t := ((2 : ℝ) ^ L)⁻¹
  have ht : 0 ≤ t := by dsimp [t]; positivity
  have hk' : (k : ℝ) ≤ (b + 1) * (2 : ℝ) ^ L := by exact_mod_cast hk.trans h
  have hkt : (k : ℝ) * t ≤ b + 1 := by
    dsimp [t]; rw [← div_eq_mul_inv]; exact (div_le_iff₀ (by positivity)).mpr hk'
  have hpow : (1 + t) ^ k ≤ (4 : ℝ) ^ (b + 1) := calc
    _ ≤ (Real.exp t) ^ k := pow_le_pow_left₀ (by positivity)
      (by simpa [add_comm] using Real.add_one_le_exp t) _
    _ = Real.exp (k * t) := (Real.exp_nat_mul ..).symm
    _ ≤ Real.exp ((b : ℝ) + 1) := Real.exp_le_exp.mpr hkt
    _ = (Real.exp 1) ^ (b + 1) := by rw [← Real.exp_nat_mul]; simp
    _ ≤ _ := pow_le_pow_left₀ (Real.exp_pos _).le (by linarith [Real.exp_one_lt_d9]) _
  have positive : 0 < (2 : ℝ) ^ b := by positivity
  have one : 1 ≤ (2 : ℝ) ^ b := one_le_pow₀ (by norm_num)
  have four : (4 : ℝ) ^ (b + 1) = 4 * ((2 : ℝ) ^ b) ^ 2 := by
    rw [pow_succ, show (4 : ℝ) = 2 ^ 2 by norm_num, ← pow_mul, Nat.mul_comm, pow_mul]; ring
  have exponent : (2 : ℝ) ^ (2 * (2 * b + 4)) = ((2 : ℝ) ^ b) ^ 4 * 256 := by
    rw [show 2 * (2 * b + 4) = b * 4 + 8 by omega, pow_add, pow_mul]; norm_num
  rw [four] at hpow
  rw [exponent, mul_comm, ← div_eq_mul_inv, ← one_div ((2 : ℝ) ^ b)]
  apply (div_lt_div_iff₀ (by positivity) positive).mpr
  change (3 + (1 + t) ^ k) * (2 : ℝ) ^ b < _
  have sq : 1 ≤ ((2 : ℝ) ^ b) ^ 2 := one_le_pow₀ one
  have cube : ((2 : ℝ) ^ b) ^ 3 ≤ ((2 : ℝ) ^ b) ^ 4 := pow_le_pow_right₀ one (by decide)
  nlinarith [mul_le_mul_of_nonneg_right hpow positive.le, mul_le_mul_of_nonneg_right sq positive.le]

private def tailFunctional : ℝ[X] →ₗ[ℝ] ℝ where
  toFun p := ∫ x : ℝ in (3 / 4)..1, p.eval x
  map_add' p q := by
    simp only [eval_add]
    exact intervalIntegral.integral_add (p.continuous.intervalIntegrable _ _)
      (q.continuous.intervalIntegrable _ _)
  map_smul' r p := by simp [smul_eq_C_mul, intervalIntegral.integral_const_mul]

private theorem tail_budget (k : ℕ) :
    (1 / 2 : ℝ) * (3 / 4) ^ k + (1 / 2) * 4 * tailFunctional (rightMap ^ k) ≤ 4 * tailFunctional (X ^ k) := by
  have lift := intervalIntegral.smul_integral_comp_add_mul
    (a := (3 / 4 : ℝ)) (b := 1) (fun x : ℝ => x ^ k) (1 / 2) (1 / 2)
  have joined := intervalIntegral.integral_add_adjacent_intervals
    (μ := volume) (a := (3 / 4 : ℝ)) (b := 7 / 8) (c := 1) (f := fun x : ℝ => x ^ k)
    ((continuous_id.pow k).intervalIntegrable _ _) ((continuous_id.pow k).intervalIntegrable _ _)
  have pay := intervalIntegral.integral_mono_on (μ := volume) (a := (3 / 4 : ℝ)) (b := 7 / 8) (by norm_num)
    (f := fun _ => (3 / 4 : ℝ) ^ k) (g := fun x => x ^ k)
    (continuous_const.intervalIntegrable _ _) ((continuous_id.pow k).intervalIntegrable _ _)
    (fun x hx => pow_le_pow_left₀ (by norm_num) hx.1 _)
  norm_num only [smul_eq_mul, intervalIntegral.integral_const,
    show (7 / 8 : ℝ) - 3 / 4 = 1 / 8 by norm_num, show (1 / 2 : ℝ) + 1 / 2 * (3 / 4) = 7 / 8 by norm_num,
    show (1 / 2 : ℝ) + 1 / 2 * 1 = 1 by norm_num] at pay lift
  simp only [tailFunctional, rightMap, LinearMap.coe_mk, AddHom.coe_mk, eval_pow, eval_X, eval_add, eval_C, eval_mul]
  linarith only [pay, lift, joined]

private theorem tail_bounds (k : ℕ) : 0 ≤ tailFunctional (X ^ k) ∧ tailFunctional (X ^ k) ≤ 1 / ((k : ℝ) + 1) := by
  change 0 ≤ ∫ x : ℝ in (3 / 4 : ℝ)..1, (X ^ k : ℝ[X]).eval x ∧ _
  simp only [eval_pow, eval_X]
  have h := intervalIntegral.integral_add_adjacent_intervals
    (μ := volume) (a := (0 : ℝ)) (b := 3 / 4) (c := 1) (f := fun x : ℝ => x ^ k)
    ((continuous_id.pow k).intervalIntegrable _ _) ((continuous_id.pow k).intervalIntegrable _ _)
  have nonneg (a b : ℝ) (h0 : 0 ≤ a) (hab : a ≤ b) : 0 ≤ ∫ x : ℝ in a..b, x ^ k :=
    intervalIntegral.integral_nonneg hab (fun x hx => pow_nonneg (h0.trans hx.1) _)
  refine ⟨nonneg _ _ (by norm_num) (by norm_num), ?_⟩
  have hh : (∫ x : ℝ in (0 : ℝ)..1, x ^ k) = 1 / ((k : ℝ) + 1) := by simp [integral_pow]
  simp only [tailFunctional, LinearMap.coe_mk, AddHom.coe_mk, eval_pow, eval_X]
  linarith only [h, hh, nonneg 0 (3 / 4) le_rfl (by norm_num)]

private theorem affine_domination (F M : ℝ[X] →ₗ[ℝ] ℝ)
    (h : ∀ j : ℕ, |F (X ^ j)| ≤ M (X ^ j)) (k : ℕ) :
    |F (rightMap ^ k)| ≤ M (rightMap ^ k) := by
  have aux (n j : ℕ) : |F (X ^ j * rightMap ^ n)| ≤ M (X ^ j * rightMap ^ n) := by
    induction n generalizing j with
    | zero => simpa using h j
    | succ n ih =>
      have hp : X ^ j * rightMap ^ (n + 1) = (1 / 2 : ℝ) • (X ^ j * rightMap ^ n) + (1 / 2 : ℝ) • (X ^ (j + 1) * rightMap ^ n) := by
        rw [pow_succ rightMap, pow_succ X, smul_eq_C_mul, smul_eq_C_mul]; dsimp [rightMap]; ring
      rw [hp, map_add, map_add, map_smul, map_smul, map_smul, map_smul]
      simp only [smul_eq_mul]
      refine (abs_add_le ..).trans ?_
      rw [abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2)]
      linarith only [ih j, ih (j + 1)]
  simpa using aux k 0

private def RelModes (n : ℕ) (e : ℕ → ℝ) : Prop :=
  ∃ w q : Fin n → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ (∑ i, w i) = 1 ∧
    ∀ k : ℕ, |1 / ((k : ℝ) + 1) - ∑ i, w i * q i ^ k| ≤ e k

private def relCoeff (p : ℕ) : ℝ := 4 * (2 / 3 : ℝ) ^ p

private theorem local_rel_rule (p : ℕ) : RelModes (p + 1) (fun k => relCoeff p * (3 / 2 : ℝ) ^ k) := by
  have raw := panel_envelope p 0
  change RelModes ((0 + 1) * (p + 1)) _ at raw
  rw [show (0 + 1) * (p + 1) = p + 1 by omega] at raw
  obtain ⟨w, q, hp, hw, he⟩ := raw
  refine ⟨w, q, hp, hw, fun k => ?_⟩
  by_cases hk : k ≤ p
  · have h := he k
    norm_num only [pow_zero, inv_one, one_add_one_eq_two] at h
    refine h.trans ?_
    have hk' : (2 : ℝ) ^ k ≤ 2 ^ p := pow_le_pow_right₀ (by norm_num) hk
    have h1 : 1 ≤ (2 : ℝ) ^ p := one_le_pow₀ (by norm_num)
    have ht : (1 / 2 : ℝ) ^ p ≤ (2 / 3 : ℝ) ^ p := pow_le_pow_left₀ (by norm_num) (by norm_num) _
    have H : ((2 : ℝ) ^ (2 * p))⁻¹ * (3 + 2 ^ k) ≤ 4 * (1 / 2 : ℝ) ^ p := by
      rw [Nat.mul_comm 2 p, pow_mul, one_div, inv_pow]; field_simp; nlinarith
    exact H.trans ((mul_le_mul_of_nonneg_left ht (by norm_num)).trans
      (le_mul_of_one_le_right (by positivity) (one_le_pow₀ (by norm_num))))
  · have pos : 0 ≤ ∑ i, w i * q i ^ k := Finset.sum_nonneg fun i _ =>
      mul_nonneg (hp i).1.le (pow_nonneg (hp i).2.1.le _)
    have bound : ∑ i, w i * q i ^ k ≤ 1 := by
      rw [← hw]; exact Finset.sum_le_sum fun i _ =>
        mul_le_of_le_one_right (hp i).1.le (pow_le_one₀ (hp i).2.1.le (hp i).2.2.le)
    have hr : 1 / ((k : ℝ) + 1) ≤ 1 := (div_le_iff₀ (by positivity)).mpr (by simp)
    have e : |1 / ((k : ℝ) + 1) - ∑ i, w i * q i ^ k| ≤ 1 := abs_le.mpr
      ⟨by linarith [show 0 ≤ 1 / ((k : ℝ) + 1) by positivity], by linarith⟩
    have hpk : (3 / 2 : ℝ) ^ p ≤ (3 / 2) ^ k := pow_le_pow_right₀ (by norm_num) (by omega)
    have unit : (2 / 3 : ℝ) ^ p * (3 / 2) ^ p = 1 := by rw [← mul_pow]; norm_num
    exact e.trans (by dsimp [relCoeff]; nlinarith [mul_le_mul_of_nonneg_left hpk (show 0 ≤ (2 / 3 : ℝ) ^ p by positivity)])

private def panelWidth (L : ℕ) : ℝ := (1 / 2) ^ L
private def panelOuter (L : ℕ) : ℝ := 1 + panelWidth L / 2

private theorem rel_majorant (p L : ℕ) : RelModes ((L + 1) * (p + 1))
    (fun k => relCoeff p * (4 * tailFunctional (X ^ k) + panelWidth L * (panelOuter L) ^ k)) := by
  classical
  obtain ⟨u, t, ht, hu, localFit⟩ := local_rel_rule p
  have cpos : 0 ≤ relCoeff p := by dsimp [relCoeff]; positivity
  induction L with
  | zero =>
    rw [show (0 + 1) * (p + 1) = p + 1 by omega]
    refine ⟨u, t, ht, hu, fun k => (localFit k).trans ?_⟩
    have hx : panelOuter 0 = (3 / 2 : ℝ) := by norm_num [panelOuter, panelWidth]
    change relCoeff p * (3 / 2 : ℝ) ^ k ≤ relCoeff p * (4 * tailFunctional (X ^ k) + panelWidth 0 * (panelOuter 0) ^ k)
    rw [hx, show panelWidth 0 = 1 by simp [panelWidth], one_mul]
    exact mul_le_mul_of_nonneg_left (by linarith [(tail_bounds k).1]) cpos
  | succ L ih =>
    obtain ⟨w, q, hpos, hw, hfit⟩ := ih
    rw [show (L + 1 + 1) * (p + 1) = (p + 1) + (L + 1) * (p + 1) by rw [Nat.succ_mul]; omega]
    let w' : Fin ((p + 1) + (L + 1) * (p + 1)) → ℝ :=
      Fin.append (fun i => (1 / 2 : ℝ) * u i) (fun i => (1 / 2 : ℝ) * w i)
    let q' : Fin ((p + 1) + (L + 1) * (p + 1)) → ℝ :=
      Fin.append (fun i => (1 / 2 : ℝ) * t i) (fun i => (1 / 2 : ℝ) + (1 / 2) * q i)
    refine ⟨w', q', ?_, ?_, fun k => ?_⟩
    · intro i
      refine Fin.addCases (fun j => ?_) (fun j => ?_) i
      · simp only [w', q', Fin.append_left]
        exact ⟨by linarith [(ht j).1], by linarith [(ht j).2.1], by linarith [(ht j).2.2]⟩
      · simp only [w', q', Fin.append_right]
        exact ⟨by linarith [(hpos j).1], by linarith [(hpos j).2.1], by linarith [(hpos j).2.2]⟩
    · simp only [w', Fin.sum_univ_add, Fin.append_left, Fin.append_right, ← Finset.mul_sum, hu, hw]
      norm_num
    · let F : ℝ[X] →ₗ[ℝ] ℝ := moment - ∑ j, w j • leval (q j)
      let M : ℝ[X] →ₗ[ℝ] ℝ := relCoeff p • ((4 : ℝ) • tailFunctional + panelWidth L • leval (panelOuter L))
      have mono (j : ℕ) : |F (X ^ j)| ≤ M (X ^ j) := by
        have hm : moment (X ^ j) = 1 / ((j : ℝ) + 1) := by simp [moment, integral_pow]
        simpa [F, M, hm, leval, LinearMap.sum_apply, mul_add] using hfit j
      have hout : (1 / 2 : ℝ) + (1 / 2) * panelOuter L = panelOuter (L + 1) := by
        simp [panelOuter, panelWidth, pow_succ]; ring
      let G := moment (rightMap ^ k) - ∑ i, w i * ((1 / 2 : ℝ) + (1 / 2) * q i) ^ k
      have right : |G| ≤ relCoeff p * (4 * tailFunctional (rightMap ^ k) + panelWidth L * (panelOuter (L + 1)) ^ k) := by
        have he := affine_domination F M mono k
        rw [← hout]
        simpa [G, F, M, leval, rightMap, LinearMap.sum_apply, mul_add] using he
      let E := (1 / 2 : ℝ) ^ k * (1 / ((k : ℝ) + 1) - ∑ i, u i * t i ^ k)
      have left : |E| ≤ relCoeff p * (3 / 4 : ℝ) ^ k := by
        dsimp [E]
        rw [abs_mul, abs_of_pos (pow_pos (by norm_num) _)]
        calc _ ≤ (1 / 2 : ℝ) ^ k * (relCoeff p * (3 / 2 : ℝ) ^ k) :=
              mul_le_mul_of_nonneg_left (localFit k) (by positivity)
          _ = _ := by rw [mul_left_comm, ← mul_pow]; norm_num
      have split : 1 / ((k : ℝ) + 1) - ∑ i, w' i * q' i ^ k = (1 / 2) * E + (1 / 2) * G := by
        have hm := moment_halves k
        have hp : moment (X ^ k) = 1 / ((k : ℝ) + 1) := by simp [moment, integral_pow]
        rw [hp] at hm
        rw [Fin.sum_univ_add]
        simp only [w', q', Fin.append_left, Fin.append_right, mul_pow, E, G]
        have hleft : (∑ i, (1 / 2 * u i) * ((1 / 2 : ℝ) ^ k * t i ^ k)) =
            (1 / 2) * (1 / 2 : ℝ) ^ k * (∑ i, u i * t i ^ k) := by
          rw [Finset.mul_sum]; apply Finset.sum_congr rfl; intro i _; ring
        rw [hleft]; simp_rw [mul_assoc, ← Finset.mul_sum]; linarith only [hm]
      rw [split]
      refine (abs_add_le ..).trans ?_
      rw [abs_mul (1 / 2 : ℝ) E, abs_mul (1 / 2 : ℝ) G, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2)]
      rw [show panelWidth (L + 1) = panelWidth L * (1 / 2) by simp [panelWidth, pow_succ] ]
      dsimp only
      linarith only [left, right, mul_le_mul_of_nonneg_left (tail_budget k) cpos]

private theorem parameter_linear_bound (b : ℕ) : (b : ℝ) + 2 ≤ 2 * (2 : ℝ) ^ b := by
  induction b with
  | zero => norm_num
  | succ b ih => push_cast; rw [pow_succ]; linarith only [ih, show 1 ≤ (2 : ℝ) ^ b from one_le_pow₀ (by norm_num)]

/-- Simultaneous finite-horizon and relative-precision upper bound with positive normalized weights
and all decay rates strictly inside `(0, 1)`. -/
theorem joint_relative_upper (b L H : ℕ) (h : H ≤ (b + 1) * 2 ^ L) :
    ∃ w q : Fin ((L + 1) * (8 * b + 25)) → ℝ, (∀ i, 0 < w i ∧ 0 < q i ∧ q i < 1) ∧ (∑ i, w i) = 1 ∧
      ∀ k ≤ H, ((k : ℝ) + 1) * |1 / ((k : ℝ) + 1) - ∑ i, w i * q i ^ k| < ((2 : ℝ) ^ b)⁻¹ := by
  obtain ⟨w, q, hpos, hw, he⟩ := rel_majorant (8 * b + 24) L
  refine ⟨w, q, hpos, hw, fun k hk => ?_⟩
  have hwpos : 0 < panelWidth L := by dsimp [panelWidth]; positivity
  have hwl : panelWidth L ≤ 1 := pow_le_one₀ (by norm_num) (by norm_num)
  have hab : panelWidth L = ((2 : ℝ) ^ L)⁻¹ := by simp [panelWidth, inv_pow]
  have hk' : (k : ℝ) ≤ (b + 1) * (2 : ℝ) ^ L := by exact_mod_cast hk.trans h
  have hkt : (k : ℝ) * panelWidth L ≤ b + 1 := by
    rw [hab, ← div_eq_mul_inv]; exact (div_le_iff₀ (by positivity)).mpr hk'
  have hk1 : ((k : ℝ) + 1) * panelWidth L ≤ b + 2 := by linarith
  have hexp : (panelOuter L) ^ k ≤ (4 : ℝ) ^ (b + 1) := calc
    _ ≤ (Real.exp (panelWidth L)) ^ k := pow_le_pow_left₀ (by dsimp [panelOuter]; positivity)
      (by dsimp [panelOuter]; linarith only [Real.add_one_le_exp (panelWidth L), hwpos]) _
    _ = Real.exp (k * panelWidth L) := (Real.exp_nat_mul ..).symm
    _ ≤ Real.exp ((b : ℝ) + 1) := Real.exp_le_exp.mpr hkt
    _ = (Real.exp 1) ^ (b + 1) := by rw [← Real.exp_nat_mul]; simp
    _ ≤ _ := pow_le_pow_left₀ (Real.exp_pos _).le (by linarith [Real.exp_one_lt_d9]) _
  have hbound : ((k : ℝ) + 1) * tailFunctional (X ^ k) ≤ 1 := by
    have := (le_div_iff₀ (show 0 < (k : ℝ) + 1 by positivity)).mp (tail_bounds k).2
    linarith
  have hrem := mul_le_mul hk1 hexp (show 0 ≤ (panelOuter L) ^ k by dsimp [panelOuter]; positivity)
    (show 0 ≤ (b : ℝ) + 2 by positivity)
  let R := (2 : ℝ) ^ b
  have hr : 1 ≤ R := one_le_pow₀ (by norm_num)
  have hpoly : (b : ℝ) + 2 ≤ 2 * R := parameter_linear_bound b
  have hfour : (4 : ℝ) ^ (b + 1) = 4 * R ^ 2 := by
    dsimp [R]; rw [pow_succ, show (4 : ℝ) = 2 ^ 2 by norm_num, ← pow_mul, Nat.mul_comm, pow_mul]; ring
  rw [hfour] at hrem
  have hall : ((k : ℝ) + 1) * (4 * tailFunctional (X ^ k) + panelWidth L * (panelOuter L) ^ k) ≤ 4 + 8 * R ^ 3 := by
    nlinarith only [hbound, hrem, mul_le_mul_of_nonneg_right hpoly (show 0 ≤ 4 * R ^ 2 by positivity)]
  have small : relCoeff (8 * b + 24) ≤ 4 * ((2 : ℝ) ^ (4 * b + 12))⁻¹ := by
    dsimp [relCoeff]
    rw [show 8 * b + 24 = 2 * (4 * b + 12) by omega, pow_mul, ← inv_pow]
    exact mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by norm_num) (by norm_num) _) (by norm_num)
  have denom : (2 : ℝ) ^ (4 * b + 12) = R ^ 4 * 4096 := by
    dsimp [R]; rw [pow_add, Nat.mul_comm 4 b, pow_mul]; norm_num
  have positive : 0 < R := by linarith
  have hC : 0 ≤ relCoeff (8 * b + 24) := by dsimp [relCoeff]; positivity
  calc
    _ ≤ ((k : ℝ) + 1) * (relCoeff (8 * b + 24) * (4 * tailFunctional (X ^ k) + panelWidth L * (panelOuter L) ^ k)) :=
      mul_le_mul_of_nonneg_left (he k) (by positivity)
    _ = relCoeff (8 * b + 24) * (((k : ℝ) + 1) * (4 * tailFunctional (X ^ k) + panelWidth L * (panelOuter L) ^ k)) := by ring
    _ ≤ relCoeff (8 * b + 24) * (4 + 8 * R ^ 3) := mul_le_mul_of_nonneg_left hall hC
    _ ≤ (4 * ((2 : ℝ) ^ (4 * b + 12))⁻¹) * (4 + 8 * R ^ 3) := mul_le_mul_of_nonneg_right small (by positivity)
    _ < _ := by
      rw [denom]
      change (4 * (R ^ 4 * 4096)⁻¹) * (4 + 8 * R ^ 3) < R⁻¹
      rw [← one_div R]; field_simp
      nlinarith only [one_le_pow₀ hr (n := 3)]

end JointPanelQuadrature

/-! ## Section 5: Sparse Cauchy Inverse Formula, Row Certificates & All-Horizon Quadratic Frontier -/

section SparseCauchyAndRowCertificates

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- Symmetric positive Cauchy matrix `C_{i,j} = 1 / (a_i + a_j)`. -/
def cauchy (a : ι → ℝ) : Matrix ι ι ℝ := Matrix.of fun i j => 1 / (a i + a j)

/-- Ratio product `∏_{l ≠ i} (a_i + a_l) / |a_i - a_l|`. -/
def ratioProduct (a : ι → ℝ) (i : ι) := ∏ l ∈ univ.erase i, (a i + a l) / |a i - a l|

private def cauchyDenom (a : ι → ℝ) (i : ι) := ∏ l, (a i + a l)
private def cauchyDiff (a : ι → ℝ) (i : ι) := ∏ l ∈ univ.erase i, (a l - a i)
private def cauchyLeftInverse (a : ι → ℝ) : Matrix ι ι ℝ :=
  Matrix.of fun j i => cauchyDenom a i * (Lagrange.basis univ a i).eval (-a j) / cauchyDiff a j

private theorem cauchyDiff_ne {a : ι → ℝ} (hinj : Function.Injective a) (j : ι) : cauchyDiff a j ≠ 0 := by
  apply Finset.prod_ne_zero_iff.mpr
  exact fun l hl => sub_ne_zero.mpr (hinj.ne (Finset.mem_erase.mp hl).1)

private theorem cauchyLeftInverse_mul {a : ι → ℝ} (ha : ∀ i, 0 < a i) (hinj : Function.Injective a) :
    cauchyLeftInverse a * cauchy a = 1 := by
  ext j k
  let P : ℝ[X] := ∏ l ∈ univ.erase k, (X + C (a l))
  have evalP (x : ℝ) : P.eval x = ∏ l ∈ univ.erase k, (x + a l) := by simp [P, eval_prod]
  have hdeg : P.degree < #(univ : Finset ι) := by
    apply degree_le_natDegree.trans_lt
    apply WithBot.coe_lt_coe.mpr
    refine (natDegree_prod_le ..).trans_lt ?_
    simpa [natDegree_X_add_C] using Finset.card_erase_lt_of_mem (mem_univ k)
  have hinterp := congrArg (Polynomial.eval (-a j)) (Lagrange.eq_interpolate hinj.injOn hdeg)
  simp only [Lagrange.interpolate_apply, eval_finsetSum, eval_mul, eval_C] at hinterp
  have hden (i : ι) : cauchyDenom a i / (a i + a k) = P.eval (a i) := by
    rw [evalP, eq_comm, eq_div_iff (add_pos (ha i) (ha k)).ne']
    exact Finset.prod_erase_mul _ _ (mem_univ k)
  have hmat : (cauchyLeftInverse a * cauchy a) j k = P.eval (-a j) / cauchyDiff a j := by
    rw [Matrix.mul_apply, hinterp, Finset.sum_div]
    apply Finset.sum_congr rfl
    intro i _
    simp only [cauchyLeftInverse, cauchy, Matrix.of_apply, ← hden]
    ring
  rw [hmat, Matrix.one_apply]
  by_cases hjk : j = k
  · subst k
    simp only [evalP]
    change (∏ l ∈ univ.erase j, (-a j + a l)) / cauchyDiff a j = 1
    simpa [cauchyDiff, sub_eq_neg_add] using div_self (cauchyDiff_ne hinj j)
  · rw [if_neg hjk, evalP]
    have hz : (∏ l ∈ univ.erase k, (-a j + a l)) = 0 := by
      apply Finset.prod_eq_zero (Finset.mem_erase.mpr ⟨hjk, mem_univ j⟩); ring
    rw [hz, zero_div]

/-- Exact absolute entry formula for the inverse of a symmetric positive Cauchy matrix. -/
theorem cauchy_inverse_abs {a : ι → ℝ} (ha : ∀ i, 0 < a i) (hinj : Function.Injective a) (j i : ι) :
    |(cauchy a)⁻¹ j i| = 4 * a j * a i / (a j + a i) * ratioProduct a j * ratioProduct a i := by
  let B (i : ι) := ∏ l ∈ univ.erase i, |a i - a l|
  let C' (i : ι) := ∏ l ∈ univ.erase i, (a i + a l)
  let U := ∏ l ∈ univ.erase i, (a j + a l)
  have hb (k : ι) : B k ≠ 0 := Finset.prod_ne_zero_iff.mpr fun l hl =>
    abs_ne_zero.mpr (sub_ne_zero.mpr (hinj.ne (Finset.mem_erase.mp hl).1.symm))
  have hd (k : ι) : cauchyDenom a k = (2 * a k) * C' k := by
    rw [cauchyDenom, ← univ.mul_prod_erase (fun l => a k + a l) (mem_univ k)]; ring
  have hU : U * (a j + a i) = cauchyDenom a j := Finset.prod_erase_mul _ _ (mem_univ i)
  have hr (k : ι) : ratioProduct a k = C' k / B k := Finset.prod_div_distrib _ _
  have habs (k : ι) : |cauchyDiff a k| = B k := by
    rw [cauchyDiff, Finset.abs_prod]
    exact Finset.prod_congr rfl fun l _ => abs_sub_comm _ _
  have hl : |(Lagrange.basis univ a i).eval (-a j)| = U / B i := by
    rw [Lagrange.basis, eval_prod, Finset.abs_prod, ← Finset.prod_div_distrib]
    apply Finset.prod_congr rfl
    intro l _
    simp only [Lagrange.basisDivisor, eval_mul, eval_C, eval_sub, eval_X, abs_mul, abs_inv]
    rw [show -a j - a l = -(a j + a l) by ring, abs_neg, abs_of_pos (add_pos (ha j) (ha l))]
    ring
  have hdpos : 0 < cauchyDenom a i := Finset.prod_pos fun l _ => add_pos (ha i) (ha l)
  rw [Matrix.inv_eq_left_inv (cauchyLeftInverse_mul ha hinj), cauchyLeftInverse, Matrix.of_apply,
    abs_div, abs_mul, abs_of_pos hdpos, hl, habs, hr, hr, hd]
  rw [hd] at hU
  have hs := (add_pos (ha j) (ha i)).ne'
  field_simp [hb, hs]
  linear_combination (2 * a i * C' i) * hU

/-- Componentwise Cauchy inverse mass bound from node ceiling `A` and ratio-product ceiling `P`. -/
theorem cauchy_inverse_mass_bound {a : ι → ℝ} (ha : ∀ i, 0 < a i) (hinj : Function.Injective a)
    (A P : ℝ) (hu : ∀ i, a i ≤ A) (hp : ∀ i, ratioProduct a i ≤ P) :
    (∑ i, ∑ j, |(cauchy a)⁻¹ i j|) ≤ (Fintype.card ι : ℝ) ^ 2 * (4 * A * P ^ 2) := by
  have hprod (i : ι) : 0 ≤ ratioProduct a i :=
    Finset.prod_nonneg fun j _ => div_nonneg (add_pos (ha i) (ha j)).le (abs_nonneg _)
  have each (i j : ι) : |(cauchy a)⁻¹ i j| ≤ 4 * A * P ^ 2 := by
    rw [cauchy_inverse_abs ha hinj]
    have hfrac : 4 * a i * a j / (a i + a j) ≤ 4 * A := by
      apply (div_le_iff₀ (add_pos (ha i) (ha j))).mpr
      have h1 := mul_le_mul_of_nonneg_right (hu i) (ha j).le
      have h2 := mul_nonneg (le_trans (ha i).le (hu i)) (ha i).le
      nlinarith
    have h4 : 0 ≤ 4 * A := by linarith [(ha i).le, hu i]
    calc
      _ ≤ (4 * A) * P * P := mul_le_mul (mul_le_mul hfrac (hp i) (hprod _) h4)
        (hp j) (hprod _) (mul_nonneg h4 ((hprod i).trans (hp i)))
      _ = _ := by ring
  calc
    _ ≤ ∑ _i : ι, ∑ _j : ι, 4 * A * P ^ 2 :=
      Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => each i j
    _ = _ := by simp only [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]; ring

/-- Integer Cauchy samples force full sample-block width whenever `δ * inverseMass < 1`. -/
theorem width_of_integer_cauchy_samples {n : ℕ} (a : ι → ℕ) (ha : ∀ i, 0 < a i)
    (hinj : Function.Injective a) (x : Fin n → ℝ)
    (T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ) (β δ : ℝ) (hδ : 0 ≤ δ)
    (hsmall : δ * (∑ i, ∑ j, |(cauchy (fun i => (a i : ℝ)))⁻¹ i j|) < 1)
    (hfit : ∀ i j, |needleOutput β (a j + (a i - 1)) - o ((T ^ (a j + (a i - 1))) x)| ≤ δ) :
    Fintype.card ι ≤ n := by
  let e := (Fintype.equivFin ι).symm
  let a' (i : ι) : ℝ := a i
  let H := cauchy a'
  let R := H⁻¹
  have hR : R * H = 1 := by
    have hp (i : ι) : 0 < a' i := Nat.cast_pos.mpr (ha i)
    have hj : Function.Injective a' := by intro i j he; exact hinj (Nat.cast_inj.mp he)
    change (cauchy a')⁻¹ * cauchy a' = 1
    rw [Matrix.inv_eq_left_inv (cauchyLeftInverse_mul hp hj), cauchyLeftInverse_mul hp hj]
  let p (i : Fin (Fintype.card ι)) := List.replicate (a (e i)) ()
  let s (i : Fin (Fintype.card ι)) := List.replicate (a (e i) - 1) ()
  apply width_ge_of_invertible_block x (fun _ : Unit => T) o p s
  apply det_ne_zero_of_inverse_budget (H.submatrix e e) (R.submatrix e e) _
    (by rw [Matrix.submatrix_mul_equiv, hR, Matrix.submatrix_one_equiv]) δ hδ
  · intro i j
    change |1 / ((a (e i) : ℝ) + (a (e j) : ℝ)) -
      o (wordMap (fun _ : Unit => T) (List.replicate (a (e j)) () ++ List.replicate (a (e i) - 1) ()) x)| ≤ δ
    rw [← List.replicate_add, unary_word_power]
    have h := hfit (e i) (e j)
    rw [needleOutput_eq, Nat.cast_add, Nat.cast_sub (by have := ha (e i); omega), Nat.cast_one] at h
    simpa only [show (a (e j) : ℝ) + ((a (e i) : ℝ) - 1) + 1 = (a (e i) : ℝ) + (a (e j) : ℝ) by ring] using h
  · change δ * (∑ i, ∑ j, |R (e i) (e j)|) < 1
    have hsum (i : ι) : (∑ j, |R i (e j)|) = ∑ j, |R i j| := e.sum_comp (fun j => |R i j|)
    simp only [hsum]
    rw [e.sum_comp (fun i => ∑ j, |R i j|)]
    exact hsmall

private theorem grid_budget (q : ℕ) (hq : 0 < q) (a : Fin q × Fin q → ℕ) (ha : ∀ i, 0 < a i)
    (hinj : Function.Injective a) (hu : ∀ i, a i ≤ 4 ^ q * (2 * q))
    (hratio : ∀ i, ratioProduct (fun i => (a i : ℝ)) i ≤ (2 : ℝ) ^ (18 * q)) :
    (∑ i, ∑ j, |(cauchy (fun i => (a i : ℝ)))⁻¹ i j|) ≤ (2 : ℝ) ^ (48 * q) := by
  let z : ℝ := 2 ^ q
  have hz : 2 ≤ z := by
    have h := pow_le_pow_right₀ (by norm_num : (1 : ℝ) ≤ 2) (show 1 ≤ q by omega)
    simpa [z] using h
  have hqz : (q : ℝ) ≤ z := by dsimp [z]; exact_mod_cast (Nat.lt_two_pow_self (n := q)).le
  have h0 : 0 ≤ z := by linarith
  have hu' (i) : (a i : ℝ) ≤ (4 : ℝ) ^ q * (2 * q) := by exact_mod_cast hu i
  have h := cauchy_inverse_mass_bound (fun i => Nat.cast_pos.mpr (ha i))
    (fun _ _ he => hinj (Nat.cast_inj.mp he)) _ _ hu' hratio
  refine h.trans ?_
  simp only [Fintype.card_prod, Fintype.card_fin, Nat.cast_mul]
  rw [show (4 : ℝ) ^ q = z ^ 2 by dsimp [z]; rw [← pow_mul, mul_comm]; norm_num [pow_mul],
    show (2 : ℝ) ^ (18 * q) = z ^ 18 by dsimp [z]; rw [← pow_mul, mul_comm],
    show (2 : ℝ) ^ (48 * q) = z ^ 48 by dsimp [z]; rw [← pow_mul, mul_comm] ]
  calc
    _ = 8 * (q : ℝ) ^ 5 * z ^ 38 := by ring
    _ ≤ z ^ 3 * z ^ 5 * z ^ 38 := by
      gcongr
      · nlinarith [pow_le_pow_left₀ (by norm_num : (0 : ℝ) ≤ 2) hz 3]
    _ = z ^ 46 := by ring
    _ ≤ z ^ 48 := pow_le_pow_right₀ (by linarith) (by decide)

private theorem finite_error_of_grid (q n : ℕ) (hn : n < q * q)
    (a : Fin q × Fin q → ℕ) (ha : ∀ i, 0 < a i) (hinj : Function.Injective a)
    (hu : ∀ i, a i ≤ 4 ^ q * (2 * q))
    (hmass : (∑ i, ∑ j, |(cauchy (fun i => (a i : ℝ)))⁻¹ i j|) ≤ (2 : ℝ) ^ (48 * q))
    (x : Fin n → ℝ) (T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ))
    (o : (Fin n → ℝ) →ₗ[ℝ] ℝ) (β : ℝ) :
    ∃ k ≤ 4 ^ q * (4 * q), ((2 : ℝ) ^ (48 * q))⁻¹ ≤ |needleOutput β k - o ((T ^ k) x)| := by
  let E (k : ℕ) := |needleOutput β k - o ((T ^ k) x)|
  let W := 4 ^ q * (4 * q)
  obtain ⟨k, hk, hmax⟩ := (Finset.range (W + 1)).exists_max_image E ⟨0, Finset.mem_range.mpr (by omega)⟩
  refine ⟨k, Nat.lt_succ_iff.mp (Finset.mem_range.mp hk), ?_⟩
  by_contra! h
  have hfit (i j) : E (a j + (a i - 1)) ≤ E k := by
    apply hmax _ (Finset.mem_range.mpr ?_)
    have hw : W = 4 ^ q * (2 * q) + 4 ^ q * (2 * q) := by dsimp [W]; ring
    have := hu i; have := hu j; omega
  have hsmall : E k * (∑ i, ∑ j, |(cauchy (fun i => (a i : ℝ)))⁻¹ i j|) < 1 := by
    have hp : 0 < (2 : ℝ) ^ (48 * q) := by positivity
    refine (mul_le_mul_of_nonneg_left hmass (abs_nonneg _)).trans_lt ?_
    exact (mul_lt_mul_of_pos_right h hp).trans_eq (inv_mul_cancel₀ hp.ne')
  have hwid := width_of_integer_cauchy_samples a ha hinj x T o β (E k) (abs_nonneg _) hsmall hfit
  simp only [Fintype.card_prod, Fintype.card_fin] at hwid
  omega

/-- Strict all-horizons absolute tolerance using a real stationary linear update. -/
def FitsAt (ε : ℝ) (n : ℕ) : Prop :=
  ∃ (x : Fin n → ℝ) (T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ),
    ∀ k : ℕ, |1 / ((k : ℝ) + 1) - o ((T ^ k) x)| < ε

/-- A `b`-bit absolute error threshold for the complete scalar output sequence. -/
def Fits (b n : ℕ) : Prop := FitsAt ((2 : ℝ) ^ b)⁻¹ n

/-- Absolute inverse mass for the explicit `q × q` grid of integer scales and offsets. -/
theorem sparse_grid_inverse_budget (q : ℕ) (hq : 0 < q) :
    (∑ i, ∑ j, |(cauchy (fun i : Fin q × Fin q => (node q i : ℝ)))⁻¹ i j|) ≤ (2 : ℝ) ^ (48 * q) :=
  grid_budget q hq (node q) (node_pos q hq) (node_injective q hq) (node_le q hq)
    (node_ratio_product_le q hq)

/-- Every stationary real linear response of width `< q²` incurs error `≥ 2^{-48q}` inside
`k ≤ 4^q * (4q)`. -/
theorem finite_horizon_width_obstruction (q n : ℕ) (hq : 0 < q) (hn : n < q * q)
    (x : Fin n → ℝ) (T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ))
    (o : (Fin n → ℝ) →ₗ[ℝ] ℝ) (β : ℝ) :
    ∃ k ≤ 4 ^ q * (4 * q), ((2 : ℝ) ^ (48 * q))⁻¹ ≤ |needleOutput β k - o ((T ^ k) x)| :=
  finite_error_of_grid q n hn (node q) (node_pos q hq) (node_injective q hq) (node_le q hq)
    (sparse_grid_inverse_budget q hq) x T o β

/-- Inverting the finite obstruction gives a quadratic lower bound in dyadic precision `b`. -/
theorem width_ge_of_dyadic_precision (b n : ℕ) (hfit : Fits b n) : (b / 48) ^ 2 ≤ n := by
  obtain ⟨x, T, o, h⟩ := hfit
  by_contra! hsmall
  let q := b / 48
  have hn : n < q * q := by simpa [q, pow_two] using hsmall
  have hq : 0 < q := by by_contra! hz; have := Nat.le_zero.mp hz; simp [this] at hn
  obtain ⟨k, _, he⟩ := finite_horizon_width_obstruction q n hq hn x T o 0
  rw [needleOutput_eq] at he
  have hqb : 48 * q ≤ b := by dsimp [q]; omega
  have hpow := pow_le_pow_right₀ (by norm_num : (1 : ℝ) ≤ 2) hqb
  exact (lt_irrefl _ <| (h k).trans_le ((inv_anti₀ (by positivity) hpow).trans he))

/-- Positive stable diagonal dynamics give the companion quadratic upper bound in `b`. -/
theorem dyadic_width_exists (b : ℕ) : Fits b ((2 * b + 3) * (b + 2) + 1) := by
  have heqn : (2 * (b + 1) + 1) * ((b + 1) + 1) + 1 = (2 * b + 3) * (b + 2) + 1 := by ring
  rw [← heqn]
  obtain ⟨w, q, _, _, he⟩ := positive_modes_root_exponential (b + 1)
  let n := (2 * (b + 1) + 1) * ((b + 1) + 1) + 1
  let T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ) := LinearMap.pi fun i => q i • LinearMap.proj i
  let o : (Fin n → ℝ) →ₗ[ℝ] ℝ := ∑ i, w i • LinearMap.proj i
  let x : Fin n → ℝ := fun _ => 1
  have hs (k : ℕ) (i : Fin n) : (T ^ k) x i = q i ^ k := by
    induction k with
    | zero => simp [x]
    | succ k ih =>
      rw [pow_succ' T, Module.End.mul_apply, pow_succ' (q i)]
      change q i * ((T ^ k) x i) = _; rw [ih]
  refine ⟨x, T, o, fun k => ?_⟩
  have hout : o ((T ^ k) x) = ∑ i, w i * q i ^ k := by
    simp only [o, LinearMap.sum_apply, LinearMap.smul_apply, LinearMap.proj_apply, smul_eq_mul, hs]
  rw [hout]
  refine (he k).trans_lt ?_
  have hp : (0 : ℝ) < (1 / 2 : ℝ) ^ b := by positivity
  calc
    2 * (2 / 3 : ℝ) ^ (2 * (b + 1) + 1) = (16 / 27) * (4 / 9 : ℝ) ^ b := by
      rw [pow_succ, pow_mul, pow_succ]; norm_num; ring
    _ ≤ (16 / 27) * (1 / 2 : ℝ) ^ b := mul_le_mul_of_nonneg_left
      (pow_le_pow_left₀ (by norm_num) (by norm_num) b) (by norm_num)
    _ < (1 / 2 : ℝ) ^ b := by linarith
    _ = ((2 : ℝ) ^ b)⁻¹ := by simp

private theorem exists_allHorizon_fit (b : ℕ) : ∃ n, Fits b n := ⟨_, dyadic_width_exists b⟩

/-- Minimum real stationary linear state width for strict absolute error `2⁻ᵇ` on all horizons. -/
def minimumAllHorizonWidth (b : ℕ) : ℕ := by
  classical
  exact Nat.find (exists_allHorizon_fit b)

/-- The minimum all-horizon width at `b` bits of absolute precision grows quadratically in `b`. -/
theorem minimum_width_dyadic_bounds (b : ℕ) :
    (b / 48) ^ 2 ≤ minimumAllHorizonWidth b ∧ minimumAllHorizonWidth b ≤ (2 * b + 3) * (b + 2) + 1 := by
  classical
  exact ⟨width_ge_of_dyadic_precision b _ (Nat.find_spec (exists_allHorizon_fit b)),
    Nat.find_min' (exists_allHorizon_fit b) (dyadic_width_exists b)⟩

/-- Every absolute tolerance in `(0, 1]` sits in a dyadic bracket with quadratic lower and upper bounds. -/
theorem width_bounds_at_tolerance (ε : ℝ) (hε : 0 < ε) (h1 : ε ≤ 1) :
    ∃ b : ℕ, ((2 : ℝ) ^ (b + 1))⁻¹ < ε ∧ ε ≤ ((2 : ℝ) ^ b)⁻¹ ∧
      (∀ n, FitsAt ε n → (b / 48) ^ 2 ≤ n) ∧ FitsAt ε ((2 * (b + 1) + 3) * ((b + 1) + 2) + 1) := by
  obtain ⟨b, hlo, hhi⟩ := exists_nat_pow_near_of_lt_one hε h1
    (by norm_num : (0 : ℝ) < 2⁻¹) (by norm_num : (2 : ℝ)⁻¹ < 1)
  rw [inv_pow] at hlo hhi
  refine ⟨b, hlo, hhi, fun n hn => ?_, ?_⟩
  · obtain ⟨x, T, o, h⟩ := hn
    exact width_ge_of_dyadic_precision b n ⟨x, T, o, fun k => (h k).trans_le hhi⟩
  · obtain ⟨x, T, o, h⟩ := dyadic_width_exists (b + 1)
    exact ⟨x, T, o, fun k => (h k).trans hlo⟩

private theorem inverse_cauchy_mul {a : ι → ℝ} (hp : ∀ i, 0 < a i) (hi : Function.Injective a) :
    (cauchy a)⁻¹ * cauchy a = 1 := by
  classical
  rcases isEmpty_or_nonempty ι with _ | h
  · exact Subsingleton.elim _ _
  apply Matrix.nonsing_inv_mul
  by_contra hu
  obtain ⟨i⟩ := h
  have hP : 0 < ratioProduct a i := prod_pos fun j hj => div_pos (add_pos (hp i) (hp j))
    (abs_pos.mpr (sub_ne_zero.mpr (hi.ne (mem_erase.mp hj).1.symm)))
  have pos : 0 < |(cauchy a)⁻¹ i i| := by
    rw [cauchy_inverse_abs hp hi]
    exact mul_pos (mul_pos (div_pos (mul_pos (mul_pos (by norm_num) (hp i)) (hp i))
      (add_pos (hp i) (hp i))) hP) hP
  simp [Matrix.nonsing_inv_apply_not_isUnit _ hu] at pos

private theorem diag_cancel (d : ι → ℝ) (hd : ∀ i, 0 < d i) :
    Matrix.diagonal (fun i => (d i)⁻¹) * Matrix.diagonal d = 1 := by
  rw [Matrix.diagonal_mul_diagonal]
  simp [(hd _).ne']

/-- Preconditioning the Cauchy kernel bounds each absolute inverse row sum. -/
theorem scaled_inverse_row_certificate (a d : ι → ℝ) (ha : ∀ i, 0 < a i) (hd : ∀ i, 0 < d i)
    (hi : Function.Injective a) (q P S : ℝ) (hq : 0 < q)
    (hu : ∀ i, a i ≤ 2 * q * (d i) ^ 2) (hP : ∀ i, ratioProduct a i ≤ P)
    (hS : ∀ i, ∑ j, q * d i * d j / (a i + a j) ≤ S) :
    ∃ R : Matrix ι ι ℝ,
      R * (Matrix.of fun i j => q * d i * d j / (a i + a j)) = 1 ∧ ∀ i, ∑ j, |R i j| ≤ 16 * P ^ 2 * S := by
  let l (i : ι) := q * d i
  let G := Matrix.diagonal l * cauchy a * Matrix.diagonal d
  let R := Matrix.diagonal (fun i => (d i)⁻¹) * (cauchy a)⁻¹ * Matrix.diagonal (fun i => (l i)⁻¹)
  have hl (i : ι) : 0 < l i := mul_pos hq (hd i)
  have lp := diag_cancel l hl
  have dp := diag_cancel d hd
  have inv : R * G = 1 := by
    dsimp only [R, G]
    calc
      _ = Matrix.diagonal (fun i => (d i)⁻¹) * ((cauchy a)⁻¹ *
        ((Matrix.diagonal (fun i => (l i)⁻¹) * Matrix.diagonal l) * cauchy a)) * Matrix.diagonal d := by
          simp only [Matrix.mul_assoc]
      _ = _ := by rw [lp, Matrix.one_mul, inverse_cauchy_mul ha hi, Matrix.mul_one, dp]
  have g (i j) : G i j = q * d i * d j / (a i + a j) := by
    simp only [G, Matrix.mul_diagonal, Matrix.diagonal_mul, cauchy, Matrix.of_apply, l]; ring
  have gp (i j) : 0 ≤ G i j := by
    rw [g]; exact (div_pos (mul_pos (hl i) (hd j)) (add_pos (ha i) (ha j))).le
  have rp (i) : 0 ≤ ratioProduct a i :=
    prod_nonneg fun j _ => div_nonneg (add_pos (ha i) (ha j)).le (abs_nonneg _)
  have boundR (i j) : |R i j| ≤ (16 * P ^ 2) * G i j := by
    have eq : |R i j| =
        ((4 * a i * a j / (a i + a j)) / (d i * (q * d j))) * ratioProduct a i * ratioProduct a j := by
      simp only [R, Matrix.mul_diagonal, Matrix.diagonal_mul, abs_mul, abs_inv,
        abs_of_pos (hd i), abs_of_pos (hl j), cauchy_inverse_abs ha hi, l]; ring
    have pref : (4 * a i * a j / (a i + a j)) / (d i * (q * d j)) ≤ 16 * G i j := by
      rw [g]
      apply (div_le_iff₀ (mul_pos (hd i) (hl j))).mpr
      have h := mul_le_mul (hu i) (hu j) (ha j).le (by positivity)
      field_simp [show 0 < a i + a j from add_pos (ha i) (ha j)]
      nlinarith only [h]
    rw [eq]
    calc
      _ ≤ (16 * G i j) * P * P := mul_le_mul
        (mul_le_mul pref (hP i) (rp _) (by linarith [gp i j])) (hP j) (rp _)
        (mul_nonneg (by linarith [gp i j]) ((rp _).trans (hP i)))
      _ = _ := by ring
  have Hsum (i : ι) : ∑ j, G i j ≤ S := by simpa only [g] using hS i
  have eq : G = Matrix.of fun i j => q * d i * d j / (a i + a j) := Matrix.ext g
  refine ⟨R, eq ▸ inv, fun i => (sum_le_sum (fun j _ => boundR i j)).trans ?_⟩
  rw [← Finset.mul_sum]
  exact mul_le_mul_of_nonneg_left (Hsum i) (by positivity)

private def decay (s t : ℕ) : ℝ := if t < s then (1 / 2 : ℝ) ^ (s - 1 - t + 1) else (1 / 2 : ℝ) ^ (t - s)

private theorem decay_sum {L : ℕ} (s : Fin L) : ∑ t : Fin L, decay s.val t.val ≤ 3 := by
  let g (k : ℕ) := (1 / 2 : ℝ) ^ (k + 1)
  have geo (n : ℕ) : ∑ j ∈ range n, g j ≤ 1 := by
    have he (m : ℕ) : (∑ j ∈ range m, g j) = 1 - (1 / 2 : ℝ) ^ m := by
      induction m with
      | zero => simp
      | succ m ih => rw [sum_range_succ, ih]; dsimp [g]; rw [pow_succ]; ring
    rw [he]; linarith [pow_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 2) n]
  let k := L - (s.val + 1)
  have eq : s.val + 1 + k = L := by dsimp [k]; omega
  have left : (∑ j ∈ range s.val, decay s.val j) = ∑ j ∈ range s.val, g j := by
    rw [← sum_range_reflect g s.val]
    exact sum_congr rfl fun j hj => by simp [decay, g, mem_range.mp hj]
  have right : (∑ j ∈ range k, decay s.val (s.val + 1 + j)) = ∑ j ∈ range k, g j := by
    apply sum_congr rfl
    intro j _
    simp [decay, g, show ¬ s.val + 1 + j < s.val by omega, show s.val + 1 + j - s.val = j + 1 by omega]
  rw [Fin.sum_univ_eq_sum_range (decay s.val), ← congrArg Finset.range eq, sum_range_add, sum_range_succ,
    left, right, show decay s.val s.val = 1 by simp [decay] ]
  linarith [geo s.val, geo k]

/-- Dyadic scale `2^s` associated to a rectangular grid index `(s, t)`. -/
def scale {L q : ℕ} (i : Fin L × Fin q) : ℝ := 2 ^ i.1.val

theorem node_bounds {L q : ℕ} (i : Fin L × Fin q) :
    (q : ℝ) * (scale i) ^ 2 ≤ node q i ∧ (node q i : ℝ) ≤ 2 * q * (scale i) ^ 2 := by
  have hp : (4 : ℝ) ^ i.1.val = (scale i) ^ 2 := by
    dsimp [scale]; rw [← pow_mul, Nat.mul_comm]; norm_num [pow_mul]
  simp only [node, Nat.cast_mul, Nat.cast_pow, Nat.cast_ofNat, Nat.cast_add, hp]
  have hi : (i.2.val : ℝ) ≤ q := by exact_mod_cast i.2.isLt.le
  have ha : 0 ≤ (i.2.val : ℝ) := by positivity
  constructor
  · nlinarith only [mul_nonneg (sq_nonneg (scale i)) ha]
  · nlinarith only [mul_le_mul_of_nonneg_left hi (sq_nonneg (scale i))]

theorem normalized_row_sum (q L : ℕ) (hq : 0 < q) (i : Fin L × Fin q) :
    (∑ j : Fin L × Fin q, (q : ℝ) * scale i * scale j / ((node q i : ℝ) + (node q j : ℝ))) ≤ 3 * q := by
  have hqr : (0 : ℝ) < q := by exact_mod_cast hq
  let K (i j : Fin L × Fin q) := (q : ℝ) * scale i * scale j / ((node q i : ℝ) + (node q j : ℝ))
  have sc (j : Fin L × Fin q) : 0 < scale j := by dsimp [scale]; positivity
  have pt (i j : Fin L × Fin q) : 0 < (node q i : ℝ) + (node q j : ℝ) :=
    add_pos (Nat.cast_pos.mpr (node_pos q hq i)) (Nat.cast_pos.mpr (node_pos q hq j))
  have ratio (i j : Fin L × Fin q) : K i j ≤ scale i / scale j := by
    apply (div_le_div_iff₀ (pt i j) (sc j)).mpr
    have hi : 0 ≤ (node q i : ℝ) := by positivity
    nlinarith only [mul_le_mul_of_nonneg_left (node_bounds j).1 (sc i).le, mul_nonneg (sc i).le hi]
  have swap (i j : Fin L × Fin q) : K i j = K j i := by dsimp [K]; ring
  have dec (i j : Fin L × Fin q) (h : i.1.val ≤ j.1.val) :
      scale i / scale j = (1 / 2 : ℝ) ^ (j.1.val - i.1.val) := by
    have hh : j.1.val = i.1.val + (j.1.val - i.1.val) := by omega
    have he : scale j = scale i * (2 : ℝ) ^ (j.1.val - i.1.val) :=
      (congrArg (fun m : ℕ => (2 : ℝ) ^ m) hh).trans (pow_add ..)
    rw [he, one_div, inv_pow]; field_simp [(sc i).ne']
  have bounded (j : Fin L × Fin q) : K i j ≤ decay i.1.val j.1.val := by
    by_cases h : j.1.val < i.1.val
    · rw [swap, decay, if_pos h, show i.1.val - 1 - j.1.val + 1 = i.1.val - j.1.val by omega, ← dec j i h.le]
      exact ratio j i
    · rw [decay, if_neg h, ← dec i j (by omega)]
      exact ratio i j
  calc
    _ ≤ ∑ j : Fin L × Fin q, decay i.1.val j.1.val := sum_le_sum fun j _ => bounded j
    _ = (q : ℝ) * (∑ t : Fin L, decay i.1.val t.val) := by rw [Fintype.sum_prod_type]; simp [Finset.mul_sum]
    _ ≤ _ := by simpa [mul_comm] using mul_le_mul_of_nonneg_left (decay_sum i.1) hqr.le

/-- The inverse and perturbation row budgets multiply to strictly less than `1`. -/
theorem relative_precision_budget (q : ℕ) (hq : 0 < q) :
    (16 * ((2 : ℝ) ^ (18 * q)) ^ 2 * (3 * q)) * (((2 : ℝ) ^ (48 * q))⁻¹ * (3 * q)) < 1 := by
  let P := (2 : ℝ) ^ (18 * q)
  have hp : 0 < (2 : ℝ) ^ (48 * q) := by positivity
  have hc : (144 : ℝ) ≤ (2 : ℝ) ^ (8 * q) :=
    (show (144 : ℝ) ≤ (2 : ℝ) ^ 8 by norm_num).trans (pow_le_pow_right₀ (by norm_num) (by omega))
  have hqr : (q : ℝ) ≤ (2 : ℝ) ^ q := by exact_mod_cast (Nat.lt_two_pow_self (n := q)).le
  have hq2 := pow_le_pow_left₀ (by positivity : 0 ≤ (q : ℝ)) hqr 2
  have hbound : 144 * (q : ℝ) ^ 2 * P ^ 2 < (2 : ℝ) ^ (48 * q) := calc
    _ ≤ (2 : ℝ) ^ (8 * q) * ((2 : ℝ) ^ q) ^ 2 * P ^ 2 :=
      mul_le_mul_of_nonneg_right (mul_le_mul hc hq2 (sq_nonneg _) (by positivity)) (sq_nonneg _)
    _ = (2 : ℝ) ^ (46 * q) := by dsimp [P]; rw [← pow_mul, ← pow_mul, ← pow_add, ← pow_add]; congr 1; omega
    _ < _ := pow_lt_pow_right₀ (by norm_num) (by omega)
  change (16 * P ^ 2 * (3 * (q : ℝ))) * (((2 : ℝ) ^ (48 * q))⁻¹ * (3 * q)) < 1
  calc
    _ = (144 * (q : ℝ) ^ 2 * P ^ 2) / ((2 : ℝ) ^ (48 * q)) := by ring
    _ < 1 := (div_lt_one hp).mpr hbound

private def geomGap (A : ℝ) (i j : ℕ) : ℝ :=
  if j < i then A⁻¹ ^ (i - 1 - j + 1) else if i < j then A⁻¹ ^ (j - 1 - i + 1) else 0

private theorem geomGap_sum {r : ℕ} (A : ℝ) (ha : 1 < A) (i : Fin r) :
    (∑ j ∈ univ.erase i, geomGap A i.val j.val) ≤ 2 / (A - 1) := by
  let g (j : ℕ) := A⁻¹ ^ (j + 1)
  have hpos : 0 < A := by linarith
  have geo (n : ℕ) : (∑ j ∈ range n, g j) ≤ 1 / (A - 1) := by
    have he (l : ℕ) : (∑ j ∈ range l, g j) * (A - 1) = 1 - A⁻¹ ^ l := by
      induction l with
      | zero => simp
      | succ l ih =>
        rw [sum_range_succ, add_mul, ih]; dsimp [g]; rw [pow_succ]; field_simp; ring
    apply (le_div_iff₀ (by linarith)).mpr
    rw [he]; linarith [pow_nonneg (inv_nonneg.mpr hpos.le) n]
  let k := r - (i.val + 1)
  have eq : i.val + 1 + k = r := by dsimp [k]; omega
  have left : (∑ j ∈ range i.val, geomGap A i.val j) = ∑ j ∈ range i.val, g j := by
    rw [← Finset.sum_range_reflect g i.val]
    exact Finset.sum_congr rfl fun j hj => by simp [geomGap, g, Finset.mem_range.mp hj]
  have right : (∑ j ∈ range k, geomGap A i.val (i.val + 1 + j)) = ∑ j ∈ range k, g j :=
    Finset.sum_congr rfl fun j _ => by
      simp [geomGap, g, show ¬ i.val + 1 + j < i.val by omega, show i.val < i.val + 1 + j by omega]
  rw [Finset.sum_erase_eq_sub (mem_univ i), show geomGap A i.val i.val = 0 by simp [geomGap], sub_zero,
    Fin.sum_univ_eq_sum_range (geomGap A i.val), ← congrArg Finset.range eq, Finset.sum_range_add,
    Finset.sum_range_succ, left, right, show geomGap A i.val i.val = 0 by simp [geomGap], add_zero]
  exact (add_le_add (geo i.val) (geo k)).trans_eq (by ring)

private theorem kernel_le_geomGap (A : ℝ) (ha : 1 < A) {i j : ℕ} (hne : i ≠ j) :
    A ^ i * A ^ j / (A ^ (2 * i) + A ^ (2 * j)) ≤ geomGap A i j := by
  have hA : 0 < A := by linarith
  have ordered (u v : ℕ) (huv : u < v) :
      A ^ u * A ^ v / (A ^ (2 * u) + A ^ (2 * v)) ≤ A⁻¹ ^ (v - 1 - u + 1) := by
    let d := v - 1 - u + 1
    have hv : v = u + d := by dsimp [d]; omega
    have rat : A⁻¹ ^ d = A ^ u / A ^ v := by
      have hepow : A ^ v = A ^ u * A ^ d := (congrArg (fun l : ℕ => A ^ l) hv).trans (pow_add ..)
      rw [hepow, inv_pow]; field_simp
    change _ ≤ A⁻¹ ^ d
    rw [rat, show A ^ (2 * u) = (A ^ u) ^ 2 by rw [← pow_mul, Nat.mul_comm],
      show A ^ (2 * v) = (A ^ v) ^ 2 by rw [← pow_mul, Nat.mul_comm] ]
    apply (div_le_div_iff₀ (by positivity) (by positivity)).mpr
    nlinarith [mul_nonneg (pow_nonneg hA.le u) (sq_nonneg (A ^ u))]
  by_cases hij : i < j
  · simpa [geomGap, hij, not_lt.mpr hij.le] using ordered i j hij
  · have hji : j < i := by omega
    simpa [geomGap, hji, hij, mul_comm, add_comm] using ordered j i hji

/-- Off-diagonal row mass of the symmetrically scaled geometric Cauchy matrix. -/
theorem geometric_offdiagonal_mass {r : ℕ} (A : ℝ) (hA : 1 < A) (i : Fin r) :
    (∑ j ∈ univ.erase i, A ^ i.val * A ^ j.val / (A ^ (2 * i.val) + A ^ (2 * j.val))) ≤ 2 / (A - 1) :=
  (sum_le_sum (fun _ hj => kernel_le_geomGap A hA
    (Fin.val_ne_of_ne (Finset.mem_erase.mp hj).1.symm))).trans (geomGap_sum A hA i)

end SparseCauchyAndRowCertificates

/-! ## Section 6: Finite-Horizon Joint Absolute Frontier & Carathéodory Compression -/

section JointAbsoluteFrontierSection

variable {ι κ : Type*} [Fintype ι] [DecidableEq ι] [Fintype κ] [DecidableEq κ]

private theorem ratio_restrict {a : κ → ℝ} (ha : ∀ i, 0 < a i) (hinj : Function.Injective a)
    (f : ι ↪ κ) (i : ι) : ratioProduct (a ∘ f) i ≤ ratioProduct a (f i) := by
  let R (j : κ) := (a (f i) + a j) / |a (f i) - a j|
  have hsub : (univ.erase i).map f ⊆ univ.erase (f i) := by
    intro j hj
    obtain ⟨k, hk, rfl⟩ := mem_map.mp hj
    exact mem_erase.mpr ⟨f.injective.ne (mem_erase.mp hk).1, mem_univ _⟩
  calc
    _ = ∏ j ∈ (univ.erase i).map f, R j := (prod_map (univ.erase i) f R).symm
    _ ≤ ∏ j ∈ univ.erase (f i), R j := by
      apply prod_le_prod_of_subset_of_one_le hsub
      · exact fun j _ => div_nonneg (add_pos (ha _) (ha j)).le (abs_nonneg _)
      · intro j hj _
        apply (one_le_div (abs_pos.mpr (sub_ne_zero.mpr (hinj.ne (mem_erase.mp hj).1.symm)))).mpr
        exact abs_le.mpr ⟨by linarith [ha (f i)], by linarith [ha j]⟩
    _ = _ := rfl

omit [DecidableEq ι] [DecidableEq κ] in
private theorem sum_embedding_le (f : ι ↪ κ) (g : κ → ℝ) (h : ∀ i, 0 ≤ g i) :
    ∑ i, g (f i) ≤ ∑ j, g j := calc
  _ = ∑ j ∈ univ.map f, g j := (sum_map _ _ _).symm
  _ ≤ _ := sum_le_sum_of_subset_of_nonneg (subset_univ _) (fun j _ _ => h j)

private theorem ratio_nonneg {a : ι → ℝ} (ha : ∀ i, 0 < a i) (i : ι) : 0 ≤ ratioProduct a i :=
  prod_nonneg fun j _ => div_nonneg (add_pos (ha _) (ha j)).le (abs_nonneg _)

/-- Removing any subset of positive distinct nodes decreases the total absolute inverse mass of
the symmetric Cauchy matrix. -/
theorem cauchy_inverse_mass_restriction {a : κ → ℝ} (ha : ∀ i, 0 < a i)
    (hinj : Function.Injective a) (f : ι ↪ κ) :
    (∑ i, ∑ j, |(cauchy (a ∘ f))⁻¹ i j|) ≤ ∑ u, ∑ v, |(cauchy a)⁻¹ u v| := by
  have entry (i j : ι) : |(cauchy (a ∘ f))⁻¹ i j| ≤ |(cauchy a)⁻¹ (f i) (f j)| := by
    rw [cauchy_inverse_abs (a := a ∘ f) (fun i => ha (f i)) (hinj.comp f.injective) i j,
      cauchy_inverse_abs ha hinj]
    simp only [Function.comp_apply]
    have hcoef : 0 ≤ 4 * a (f i) * a (f j) / (a (f i) + a (f j)) :=
      div_nonneg (mul_nonneg (mul_nonneg (by norm_num) (ha _).le) (ha _).le) (add_pos (ha _) (ha _)).le
    exact mul_le_mul (mul_le_mul_of_nonneg_left (ratio_restrict ha hinj f i) hcoef)
      (ratio_restrict ha hinj f j) (ratio_nonneg (a := a ∘ f) (fun i => ha (f i)) _)
      (mul_nonneg hcoef (ratio_nonneg ha _))
  calc
    _ ≤ ∑ i, ∑ j, |(cauchy a)⁻¹ (f i) (f j)| :=
      sum_le_sum fun i _ => sum_le_sum fun j _ => entry i j
    _ ≤ ∑ i, ∑ j, |(cauchy a)⁻¹ (f i) j| :=
      sum_le_sum fun i _ => sum_embedding_le f _ (fun _ => abs_nonneg _)
    _ ≤ _ := sum_embedding_le f _ (fun _ => sum_nonneg fun _ _ => abs_nonneg _)

/-- A `q × L` rectangular subset of the integer Cauchy grid supplies `qL` independent samples inside
a horizon determined by `L`. -/
theorem rectangular_sparse_lower (q L n : ℕ) (hq : 0 < q) (hs : L ≤ q) (hn : n < q * L)
    (x : Fin n → ℝ) (T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ)
    (β : ℝ) : ∃ k ≤ (4 * q) * 4 ^ L, ((2 : ℝ) ^ (48 * q))⁻¹ ≤ |needleOutput β k - o ((T ^ k) x)| := by
  let f : Fin L × Fin q ↪ Fin q × Fin q := (Fin.castLEEmb hs).prodMap (.refl _)
  let a := node (L := q) q ∘ f
  have ha (i) : 0 < a i := node_pos q hq (f i)
  have hinj : Function.Injective a := (node_injective q hq).comp f.injective
  have hu (i : Fin L × Fin q) : a i ≤ 4 ^ L * (2 * q) := by
    change 4 ^ i.1.val * (q + i.2.val) ≤ _
    exact Nat.mul_le_mul (Nat.pow_le_pow_right (by decide) i.1.isLt.le) (by have := i.2.isLt; omega)
  have hm : (∑ i, ∑ j, |(cauchy (fun i => (a i : ℝ)))⁻¹ i j|) ≤ (2 : ℝ) ^ (48 * q) :=
    (cauchy_inverse_mass_restriction (a := fun i : Fin q × Fin q => (node q i : ℝ))
      (fun i => Nat.cast_pos.mpr (node_pos q hq i))
      (fun _ _ h => node_injective q hq (Nat.cast_inj.mp h)) f).trans (sparse_grid_inverse_budget q hq)
  let E (k : ℕ) := |needleOutput β k - o ((T ^ k) x)|
  let W := (4 * q) * 4 ^ L
  obtain ⟨k, hk, hmax⟩ := (range (W + 1)).exists_max_image E ⟨0, mem_range.mpr (by omega)⟩
  refine ⟨k, Nat.lt_succ_iff.mp (mem_range.mp hk), ?_⟩
  by_contra! h
  have hfit (i j) : E (a j + (a i - 1)) ≤ E k := by
    apply hmax _ (mem_range.mpr ?_)
    have hw : W = 4 ^ L * (2 * q) + 4 ^ L * (2 * q) := by dsimp [W]; ring
    have := hu i; have := hu j; omega
  have hp : 0 < (2 : ℝ) ^ (48 * q) := by positivity
  have hb := (mul_le_mul_of_nonneg_left hm (show 0 ≤ E k from abs_nonneg _)).trans_lt
    ((mul_lt_mul_of_pos_right h hp).trans_eq (inv_mul_cancel₀ hp.ne'))
  have hw := width_of_integer_cauchy_samples a ha hinj x T o β (E k) (abs_nonneg _) hb hfit
  exact hn.not_ge (by simpa [Nat.mul_comm] using hw)

/-- Number of integer offsets per scale allowed by accuracy `b` and horizon `H`. -/
def rows (b H : ℕ) := min (b / 48) (H / 16)

/-- Number of retained scales after meeting the horizon and precision budgets. -/
def scales (b H : ℕ) := min (rows b H) (1 + Nat.log 4 (H / (16 * rows b H)))

/-- State width on a finite horizon `H` at strict absolute precision `2⁻ᵇ`. -/
def FitsAbsolute (b H n : ℕ) : Prop :=
  ∃ (x : Fin n → ℝ) (T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ),
    ∀ k ≤ H, |1 / ((k : ℝ) + 1) - o ((T ^ k) x)| < ((2 : ℝ) ^ b)⁻¹

/-- Inverting the rectangular witness gives a lower bound for every accuracy `b` and horizon `H`. -/
theorem finite_absolute_frontier_lower (b H n : ℕ) (hfit : FitsAbsolute b H n) :
    rows b H * scales b H ≤ n := by
  let q := rows b H
  let L := scales b H
  change q * L ≤ n
  by_contra! hn
  have hq : 0 < q := by by_contra! h; have := Nat.le_zero.mp h; simp [this] at hn
  have hqb : q ≤ b / 48 := min_le_left _ _
  have hqh : q ≤ H / 16 := min_le_right _ _
  have hH : 16 * q ≤ H := by omega
  have hd : 0 < H / (16 * q) := Nat.div_pos hH (by positivity)
  have hLq : L ≤ q := min_le_left _ _
  have hLD : L ≤ 1 + Nat.log 4 (H / (16 * q)) := min_le_right _ _
  have hw : (4 * q) * 4 ^ L ≤ H := calc
    _ ≤ (4 * q) * 4 ^ (1 + Nat.log 4 (H / (16 * q))) :=
      Nat.mul_le_mul_left _ (Nat.pow_le_pow_right (by decide) hLD)
    _ = (16 * q) * 4 ^ (Nat.log 4 (H / (16 * q))) := by rw [pow_add]; ring
    _ ≤ (16 * q) * (H / (16 * q)) := Nat.mul_le_mul_left _ (Nat.pow_log_le_self _ hd.ne')
    _ ≤ H := by simpa [Nat.mul_comm] using Nat.div_mul_le_self H (16 * q)
  obtain ⟨x, T, o, h⟩ := hfit
  obtain ⟨k, hk, he⟩ := rectangular_sparse_lower q L n hq hLq hn x T o 0
  rw [needleOutput_eq] at he
  have hb := pow_le_pow_right₀ (by norm_num : (1 : ℝ) ≤ 2) (show 48 * q ≤ b by omega)
  exact (h k (hk.trans hw)).not_ge ((inv_anti₀ (by positivity) hb).trans he)

private theorem exact_prefix_fit (b H : ℕ) : FitsAbsolute b H ((H + 2) / 2) := by
  obtain ⟨x, T, o, h⟩ := (least_width (H + 1) (by omega) 0).1
  refine ⟨x, T, o, fun k hk => ?_⟩
  have he := h k (by omega)
  rw [needleOutput_eq] at he
  rw [he, sub_self, abs_zero]
  positivity

private theorem exists_abs_fit (b H : ℕ) : ∃ n, FitsAbsolute b H n := ⟨_, exact_prefix_fit b H⟩

/-- Least real stationary width for finite absolute-error precision `2⁻ᵇ` through horizon `H`. -/
def minimumAbsoluteWidth (b H : ℕ) : ℕ := by
  classical
  exact Nat.find (exists_abs_fit b H)

theorem minimum_width_is_least (b H : ℕ) : IsLeast {n | FitsAbsolute b H n} (minimumAbsoluteWidth b H) := by
  classical
  exact ⟨Nat.find_spec _, fun _ => Nat.find_min' _⟩

/-- Constant-factor comparison scale `(rows b H + 1) * (scales b H + 1)`. -/
def frontierScale (b H : ℕ) := (rows b H + 1) * (scales b H + 1)

private theorem positive_abs_width (b H n : ℕ) (hf : FitsAbsolute b H n) : 0 < n := by
  by_contra! h
  have hz : n = 0 := by omega
  subst n
  obtain ⟨x, T, o, fit⟩ := hf
  have hx : x = 0 := Subsingleton.elim _ _
  have h := fit 0 (Nat.zero_le _)
  rw [hx, pow_zero, Module.End.one_apply, map_zero] at h
  norm_num at h
  have hp := one_le_pow₀ (by norm_num : (1 : ℝ) ≤ 2) (n := b)
  exact h.not_ge (inv_le_one_of_one_le₀ hp)

theorem frontier_scale_lower (b H n : ℕ) (hf : FitsAbsolute b H n) :
    frontierScale b H ≤ 4 * n := by
  let q := rows b H
  let L := scales b H
  have hl : q * L ≤ n := finite_absolute_frontier_lower b H n hf
  have hLq : L ≤ q := min_le_left _ _
  have hpos := positive_abs_width b H n hf
  change (q + 1) * (L + 1) ≤ 4 * n
  by_cases hq : q = 0
  · have : L = 0 := by omega
    simp [hq, this]; omega
  · have hL : 1 ≤ L := le_min (by omega) (by omega)
    calc _ ≤ (2 * q) * (2 * L) := Nat.mul_le_mul (by omega) (by omega)
      _ = 4 * (q * L) := by ring
      _ ≤ _ := Nat.mul_le_mul_left _ hl

private theorem modes_fit_abs {b H n : ℕ} (w r : Fin n → ℝ)
    (h : ∀ k ≤ H, |1 / ((k : ℝ) + 1) - ∑ i, w i * r i ^ k| < ((2 : ℝ) ^ b)⁻¹) : FitsAbsolute b H n := by
  let T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ) := LinearMap.pi fun i => r i • LinearMap.proj i
  let o : (Fin n → ℝ) →ₗ[ℝ] ℝ := ∑ i, w i • LinearMap.proj i
  let x : Fin n → ℝ := fun _ => 1
  have hs (k : ℕ) (i : Fin n) : (T ^ k) x i = r i ^ k := by
    induction k with
    | zero => simp [x]
    | succ k ih =>
      rw [pow_succ' T, Module.End.mul_apply, pow_succ' (r i)]
      change r i * ((T ^ k) x i) = _; rw [ih]
  refine ⟨x, T, o, fun k hk => ?_⟩
  simpa only [o, LinearMap.sum_apply, LinearMap.smul_apply, LinearMap.proj_apply, smul_eq_mul, hs] using h k hk

private theorem frontier_upper_from_panel_bound (b H : ℕ) (P : ℕ → Prop)
    (exactPrefix : ∃ n ≤ H + 1, P n) (global : P ((2 * b + 3) * (b + 2) + 1))
    (panel : ∀ J : ℕ, H ≤ (b + 1) * 2 ^ J → P ((J + 1) * (2 * b + 5))) :
    ∃ n ≤ 5000 * frontierScale b H, P n := by
  let q := rows b H
  let L := scales b H
  change ∃ n ≤ 5000 * ((q + 1) * (L + 1)), P n
  have hqH : q ≤ H / 16 := min_le_right _ _
  have hqb : q ≤ b / 48 := min_le_left _ _
  by_cases short : q = H / 16
  · obtain ⟨n, hn, hfit⟩ := exactPrefix
    refine ⟨n, hn.trans ?_, hfit⟩
    have h : H + 1 ≤ 16 * (q + 1) := by omega
    exact h.trans (by nlinarith [Nat.zero_le ((q + 1) * L)])
  have qeq : q = b / 48 := by dsimp [q, rows] at short ⊢; omega
  by_cases sat : L = q
  · rw [sat]
    refine ⟨_, ?_, global⟩
    have h1 : 2 * b + 3 ≤ 97 * (q + 1) := by omega
    have h2 : b + 2 ≤ 49 * (q + 1) := by omega
    have hp := Nat.mul_le_mul h1 h2
    nlinarith [Nat.zero_le (q * q)]
  have qpos : 0 < q := by
    have := min_le_left (rows b H) (1 + Nat.log 4 (H / (16 * rows b H)))
    change L ≤ q at this; omega
  have leq : L = 1 + Nat.log 4 (H / (16 * q)) := by
    change min q (1 + Nat.log 4 (H / (16 * q))) ≠ q at sat
    change min q (1 + Nat.log 4 (H / (16 * q))) = _
    omega
  have hpow : H / (16 * q) < 4 ^ L := by
    rw [leq, Nat.add_comm]; exact Nat.lt_pow_succ_log_self (by decide) _
  have hH : H ≤ (b + 1) * 2 ^ (2 * L) := by
    have h := (Nat.div_lt_iff_lt_mul (by positivity : 0 < 16 * q)).mp hpow
    calc H ≤ 4 ^ L * (16 * q) := h.le
      _ ≤ 4 ^ L * (b + 1) := Nat.mul_le_mul_left _ (by omega)
      _ = _ := by rw [pow_mul]; ring
  refine ⟨_, ?_, panel (2 * L) hH⟩
  have ht : 2 * b + 5 ≤ 99 * (q + 1) := by omega
  have h := Nat.mul_le_mul (show 2 * L + 1 ≤ 2 * (L + 1) by omega) ht
  nlinarith [Nat.zero_le (q * L)]

/-- Carathéodory compression on nonconstant moment coordinates: at most `H + 1` original rates
preserve all moments `0 ≤ k ≤ H` with positive normalized weights. -/
theorem compress_positive_moments (H n : ℕ) (w r : Fin n → ℝ)
    (hp : ∀ i, 0 < w i) (hw : (∑ i, w i) = 1) :
    ∃ m ≤ H + 1, ∃ (f : Fin m → Fin n) (v : Fin m → ℝ), (∀ i, 0 < v i) ∧
      (∑ i, v i) = 1 ∧ ∀ k ≤ H, (∑ i, v i * r (f i) ^ k) = ∑ i, w i * r i ^ k := by
  classical
  let A (i : Fin n) (j : Fin H) : ℝ := r i ^ (j.val + 1)
  let y := ∑ i, w i • A i
  have hy : y ∈ convexHull ℝ (Set.range A) :=
    mem_convexHull_of_exists_fintype w A (fun i => (hp i).le) hw (fun i => ⟨i, rfl⟩) rfl
  obtain ⟨τ, inst, z, v, hz, hi, hv, hn, he⟩ := eq_pos_convex_span_of_mem_convexHull hy
  letI : Fintype τ := inst
  have pick (i : τ) : ∃ j, A j = z i := hz ⟨i, rfl⟩
  choose f hf using pick
  let e := (Fintype.equivFin τ).symm
  have hcard := hi.card_le_finrank_succ.trans
    (Nat.add_le_add_right (vectorSpan ℝ (Set.range z)).finrank_le 1)
  refine ⟨Fintype.card τ, by simpa using hcard, f ∘ e, v ∘ e, fun i => hv _, ?_, ?_⟩
  · exact (e.sum_comp v).trans hn
  · intro k hk
    cases k with
    | zero => simp [e.sum_comp, hw, hn]
    | succ k =>
      let j : Fin H := ⟨k, by omega⟩
      have coord := congrFun he j
      simp only [y, Finset.sum_apply, Pi.smul_apply, smul_eq_mul] at coord
      calc
        _ = ∑ i, v i * r (f i) ^ (k + 1) := e.sum_comp (fun i => v i * r (f i) ^ (k + 1))
        _ = ∑ i, v i * z i j := Finset.sum_congr rfl fun i _ =>
          congrArg (v i * ·) (congrFun (hf i) j)
        _ = _ := coord

/-- Existence of positive normalized decays meeting all requested finite moments. -/
def PositiveFit (b H n : ℕ) : Prop :=
  ∃ w r : Fin n → ℝ, (∀ i, 0 < w i ∧ 0 < r i ∧ r i < 1) ∧ (∑ i, w i) = 1 ∧
      ∀ k ≤ H, |1 / ((k : ℝ) + 1) - ∑ i, w i * r i ^ k| < ((2 : ℝ) ^ b)⁻¹

private theorem global_positive_fit (b H : ℕ) : PositiveFit b H ((2 * b + 3) * (b + 2) + 1) := by
  have eqn : (2 * (b + 1) + 1) * ((b + 1) + 1) + 1 = (2 * b + 3) * (b + 2) + 1 := by ring
  rw [← eqn]
  obtain ⟨w, r, hp, hw, he⟩ := positive_modes_root_exponential (b + 1)
  refine ⟨w, r, hp, hw, fun k _ => (he k).trans_lt ?_⟩
  have hp' : (0 : ℝ) < (1 / 2 : ℝ) ^ b := by positivity
  calc
    2 * (2 / 3 : ℝ) ^ (2 * (b + 1) + 1) = (16 / 27) * (4 / 9 : ℝ) ^ b := by
      rw [pow_succ, pow_mul, pow_succ]; norm_num; ring
    _ ≤ (16 / 27) * (1 / 2 : ℝ) ^ b := mul_le_mul_of_nonneg_left
      (pow_le_pow_left₀ (by norm_num) (by norm_num) b) (by norm_num)
    _ < (1 / 2 : ℝ) ^ b := by linarith
    _ = ((2 : ℝ) ^ b)⁻¹ := by simp

private theorem short_positive_fit (b H : ℕ) : ∃ n ≤ H + 1, PositiveFit b H n := by
  obtain ⟨w, r, hp, hw, he⟩ := global_positive_fit b H
  obtain ⟨n, hn, f, v, hv, hv1, hm⟩ := compress_positive_moments H _ w r (fun i => (hp i).1) hw
  exact ⟨n, hn, v, r ∘ f, fun i => ⟨hv i, (hp _).2⟩, hv1, fun k hk => by
    simpa only [Function.comp_apply, hm k hk] using he k hk⟩

/-- A positive stable realization reaches the same joint scale at every finite horizon. -/
theorem positive_joint_frontier (b H : ℕ) :
    ∃ n ≤ 5000 * frontierScale b H, PositiveFit b H n :=
  frontier_upper_from_panel_bound b H _ (short_positive_fit b H) (global_positive_fit b H)
    (fun J h => joint_horizon_precision_upper b J H h)

/-- One constant-factor pair controls the minimum stationary width across all dyadic absolute
accuracies `b` and finite integer horizons `H`. -/
theorem joint_absolute_width (b H : ℕ) :
    frontierScale b H ≤ 4 * minimumAbsoluteWidth b H ∧
      minimumAbsoluteWidth b H ≤ 5000 * frontierScale b H := by
  have hl := minimum_width_is_least b H
  obtain ⟨n, hn, w, r, _, _, h⟩ := positive_joint_frontier b H
  exact ⟨frontier_scale_lower b H _ hl.1, (hl.2 (modes_fit_abs w r h)).trans hn⟩

end JointAbsoluteFrontierSection

/-! ## Section 7: Joint Horizon–Precision Relative Frontier -/

section JointRelativeFrontierSection

/-- A width-`n` stationary real response must exceed relative tolerance `δ` by horizon
`2 * A^(2n) - 1` whenever `4(1 + δ) < (1 - δ)(A - 1)`. -/
theorem geometric_horizon_obstruction (n A : ℕ) (hA : 1 < A) (δ : ℝ) (hδ : 0 ≤ δ)
    (hgap : 4 * (1 + δ) < (1 - δ) * ((A : ℝ) - 1)) (x : Fin n → ℝ)
    (T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ) :
    ∃ k ≤ 2 * A ^ (2 * n) - 1, δ / ((k : ℝ) + 1) < |1 / ((k : ℝ) + 1) - o ((T ^ k) x)| := by
  classical
  by_contra! hall
  let a (i : Fin (n + 1)) := A ^ (2 * i.val)
  let p (i : Fin (n + 1)) := List.replicate (a i) ()
  let s (i : Fin (n + 1)) := List.replicate (a i - 1) ()
  let M := hankelBlock (hankelResponse x (fun _ : Unit => T) o) p s
  let v (i : Fin (n + 1)) := (A : ℝ) ^ i.val
  let Z := Matrix.diagonal v * M * Matrix.diagonal v
  let H (i j : Fin (n + 1)) : ℝ := v i * v j / ((a i : ℝ) + a j)
  have hA' : 1 < (A : ℝ) := by exact_mod_cast hA
  have hA0 : 0 < (A : ℝ) := by linarith
  have apos (i) : 0 < a i := pow_pos (by omega) _
  have vpos (i) : 0 < v i := pow_pos hA0 _
  have ac (i) : (a i : ℝ) = (A : ℝ) ^ (2 * i.val) := by simp [a]
  have Zi (i j : Fin (n + 1)) : Z i j = (v i * v j) * M i j := by
    simp only [Z, Matrix.mul_diagonal, Matrix.diagonal_mul]; ring
  have Mij (i j) : M i j = o ((T ^ (a j + (a i - 1))) x) := by
    change o (wordMap (fun _ : Unit => T) (List.replicate (a j) () ++ List.replicate (a i - 1) ()) x) = _
    rw [← List.replicate_add, unary_word_power]
  have bounds (i j) : (1 - δ) * H i j ≤ Z i j ∧ Z i j ≤ (1 + δ) * H i j := by
    have hmax (k : Fin (n + 1)) : a k ≤ A ^ (2 * n) :=
      Nat.pow_le_pow_right (by omega) (by have := k.isLt; omega)
    have fit := hall (a j + (a i - 1)) (by have := hmax i; have := hmax j; have := apos i; omega)
    rw [Nat.cast_add, Nat.cast_sub (by have := apos i; omega), Nat.cast_one,
      show (a j : ℝ) + ((a i : ℝ) - 1) + 1 = (a i : ℝ) + (a j : ℝ) by ring, ← Mij] at fit
    obtain ⟨l, u⟩ := abs_le.mp fit
    have v0 := (mul_pos (vpos i) (vpos j)).le
    have l' := mul_le_mul_of_nonneg_left l v0
    have u' := mul_le_mul_of_nonneg_left u v0
    rw [Zi]; dsimp [H]; simp only [div_eq_mul_inv] at l' u' ⊢
    constructor <;> linarith only [l', u']
  have hδ1 : δ < 1 := by
    by_contra! h
    nlinarith [mul_nonpos_of_nonpos_of_nonneg (by linarith : 1 - δ ≤ 0) (by linarith : 0 ≤ (A : ℝ) - 1)]
  have zpos (i j) : 0 < Z i j := (mul_pos (sub_pos.mpr hδ1)
    (div_pos (mul_pos (vpos i) (vpos j)) (add_pos (Nat.cast_pos.mpr (apos i)) (Nat.cast_pos.mpr (apos j))))).trans_le (bounds i j).1
  have diagonal (i) : H i i = 1 / 2 := by
    simp only [H, v, ac, pow_mul]; field_simp; ring
  have detZ : Z.det ≠ 0 := by
    apply det_ne_zero_of_sum_row_lt_diag
    intro i
    simp only [Real.norm_eq_abs, abs_of_pos (zpos _ _)]
    calc
      _ ≤ ∑ j ∈ univ.erase i, (1 + δ) * geomGap (A : ℝ) i.val j.val := Finset.sum_le_sum fun j hj =>
        (bounds i j).2.trans (mul_le_mul_of_nonneg_left
          (by simpa only [H, v, ac] using (kernel_le_geomGap (A : ℝ) hA'
            (Fin.val_ne_of_ne (Finset.mem_erase.mp hj).1.symm)))
          (by linarith))
      _ ≤ (1 + δ) * (2 / ((A : ℝ) - 1)) := by
        rw [← Finset.mul_sum]
        exact mul_le_mul_of_nonneg_left (geomGap_sum _ hA' i) (by linarith)
      _ < (1 - δ) * (1 / 2) := by
        rw [← mul_div_assoc]; apply (div_lt_iff₀ (by linarith)).mpr; linarith
      _ ≤ _ := (diagonal i) ▸ (bounds i i).1
  have detM : M.det ≠ 0 := by intro hz; simp [Z, Matrix.det_mul, hz] at detZ
  have hbad := width_ge_of_invertible_block x (fun _ : Unit => T) o p s detM
  omega

/-- Fitting the first `H + 1` outputs to a non-strict relative tolerance `δ`. -/
def FitsRelative (δ : ℝ) (H n : ℕ) : Prop :=
  ∃ (x : Fin n → ℝ) (T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ),
    ∀ k ≤ H, |1 / ((k : ℝ) + 1) - o ((T ^ k) x)| ≤ δ / ((k : ℝ) + 1)

theorem one_le_tolerance_width_zero (δ : ℝ) (hδ : 1 ≤ δ) (H : ℕ) : FitsRelative δ H 0 := by
  refine ⟨0, 0, 0, fun k _ => ?_⟩
  simp only [LinearMap.zero_apply, sub_zero, abs_of_nonneg (by positivity : 0 ≤ 1 / ((k : ℝ) + 1))]
  exact div_le_div_of_nonneg_right hδ (by positivity)

private theorem exact_fits_relative (δ : ℝ) (hd : 0 ≤ δ) (H : ℕ) :
    ∃ n, FitsRelative δ H n := by
  obtain ⟨x, T, o, h⟩ := (least_width (H + 1) (by omega) 0).1
  refine ⟨_, x, T, o, fun k hk => ?_⟩
  have he := h k (by omega)
  rw [needleOutput_eq] at he
  rw [he, sub_self, abs_zero]
  exact div_nonneg hd (by positivity)

/-- Minimum state width for relative tolerance `δ` throughout `0 ≤ k ≤ H`. -/
def minimumRelativeWidth (δ : ℝ) (hd : 0 ≤ δ) (H : ℕ) : ℕ := by
  classical
  exact Nat.find (exact_fits_relative δ hd H)

section RowBudgetDet

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

omit [DecidableEq ι] in
private theorem abs_mulVec_bound (A : Matrix ι ι ℝ) (z : ι → ℝ) (i : ι) :
    |(A *ᵥ z) i| ≤ ∑ j, |A i j| * |z j| := by
  simpa [Matrix.mulVec, dotProduct, abs_mul] using
    Finset.abs_sum_le_sum_abs (fun j => A i j * z j) univ

/-- Row sums of a left inverse and of an additive error suffice for invertibility. -/
theorem det_ne_of_row_budgets (H R A : Matrix ι ι ℝ) (hR : R * H = 1) (r e : ℝ)
    (hr : ∀ i, ∑ j, |R i j| ≤ r) (he : ∀ i, ∑ j, |H i j - A i j| ≤ e)
    (hs : r * e < 1) : A.det ≠ 0 := by
  classical
  rcases isEmpty_or_nonempty ι with _ | _
  · simp
  apply isUnit_iff_ne_zero.mp
  apply (Matrix.isUnit_iff_isUnit_det _).mp
  apply Matrix.linearIndependent_cols_iff_isUnit.mp
  apply Matrix.mulVec_injective_iff.mp
  change Function.Injective A.mulVecLin
  apply LinearMap.ker_eq_bot.mp
  apply Matrix.ker_mulVecLin_eq_bot_iff.mpr
  intro x hx
  obtain ⟨i, _, hmax⟩ := univ.exists_max_image (fun i => |x i|) univ_nonempty
  let M := |x i|
  have M0 : 0 ≤ M := abs_nonneg _
  have em : 0 ≤ e := (sum_nonneg fun j _ => abs_nonneg _).trans (he i)
  have hy (j : ι) : |(H *ᵥ x) j| ≤ e * M := by
    have eq : (H - A) *ᵥ x = H *ᵥ x := by simp [Matrix.sub_mulVec, hx]
    rw [← eq]
    refine (abs_mulVec_bound _ _ _).trans ?_
    calc
      _ ≤ ∑ k, |H j k - A j k| * M := sum_le_sum fun k _ =>
        mul_le_mul_of_nonneg_left (hmax k (mem_univ _)) (abs_nonneg _)
      _ = (∑ k, |H j k - A j k|) * M := (sum_mul ..).symm
      _ ≤ _ := mul_le_mul_of_nonneg_right (he j) M0
  have hEq : R *ᵥ (H *ᵥ x) = x := by rw [Matrix.mulVec_mulVec, hR, Matrix.one_mulVec]
  have hm : M ≤ (r * e) * M := calc
    _ = |(R *ᵥ (H *ᵥ x)) i| := by rw [hEq]
    _ ≤ _ := abs_mulVec_bound _ _ _
    _ ≤ ∑ j, |R i j| * (e * M) := sum_le_sum fun j _ => mul_le_mul_of_nonneg_left (hy j) (abs_nonneg _)
    _ = (∑ j, |R i j|) * (e * M) := (sum_mul ..).symm
    _ ≤ r * (e * M) := mul_le_mul_of_nonneg_right (hr i) (mul_nonneg em M0)
    _ = _ := (mul_assoc ..).symm
  have hz : M ≤ 0 := by
    by_contra! hp
    have h := mul_lt_mul_of_pos_right hs hp
    linarith
  funext j
  exact abs_nonpos_iff.mp ((hmax j (mem_univ _)).trans hz)

/-- A row bound for the normalized Cauchy kernel controls every relative perturbation,
independent of the number of rows. -/
theorem relative_scaled_cauchy_det (a d : ι → ℝ) (ha : ∀ i, 0 < a i) (hd : ∀ i, 0 < d i)
    (hi : Function.Injective a) (q P S δ : ℝ) (hq : 0 < q) (hδ : 0 ≤ δ)
    (hu : ∀ i, a i ≤ 2 * q * (d i) ^ 2) (hP : ∀ i, ratioProduct a i ≤ P)
    (hS : ∀ i, ∑ j, q * d i * d j / (a i + a j) ≤ S)
    (hs : (16 * P ^ 2 * S) * (δ * S) < 1) (Y : Matrix ι ι ℝ)
    (hY : ∀ i j, |(cauchy a) i j - Y i j| ≤ δ * (cauchy a) i j) : Y.det ≠ 0 := by
  let l (i : ι) := q * d i
  let G := Matrix.diagonal l * cauchy a * Matrix.diagonal d
  let Z := Matrix.diagonal l * Y * Matrix.diagonal d
  have hl (i : ι) : 0 < l i := mul_pos hq (hd i)
  have g (i j) : G i j = q * d i * d j / (a i + a j) := by
    simp only [G, Matrix.mul_diagonal, Matrix.diagonal_mul, cauchy, Matrix.of_apply, l]; ring
  have eqG : G = Matrix.of fun i j => q * d i * d j / (a i + a j) := Matrix.ext g
  obtain ⟨R, hRG, hRrow⟩ := scaled_inverse_row_certificate a d ha hd hi q P S hq hu hP hS
  rw [← eqG] at hRG
  have boundE (i j) : |G i j - Z i j| ≤ δ * G i j := by
    have eq : G i j - Z i j = l i * ((cauchy a) i j - Y i j) * d j := by
      simp only [G, Z, Matrix.mul_diagonal, Matrix.diagonal_mul]; ring
    rw [eq, abs_mul, abs_mul, abs_of_pos (hl i), abs_of_pos (hd j)]
    calc
      _ ≤ (l i * (δ * (cauchy a) i j)) * d j :=
        mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left (hY i j) (hl i).le) (hd j).le
      _ = _ := by simp only [G, Matrix.mul_diagonal, Matrix.diagonal_mul]; ring
  have Hsum (i : ι) : ∑ j, G i j ≤ S := by simpa only [g] using hS i
  have detZ := det_ne_of_row_budgets G R Z hRG (16 * P ^ 2 * S) (δ * S) hRrow
    (fun i => (sum_le_sum (fun j _ => boundE i j)).trans (by
      rw [← Finset.mul_sum]; exact mul_le_mul_of_nonneg_left (Hsum i) hδ)) hs
  intro hz
  simp [Z, Matrix.det_mul, hz] at detZ

end RowBudgetDet

/-- Relative-precision lower bound on `q` offsets across `L` scales with no cap on `L`. -/
theorem relative_rectangular_width (q L n : ℕ) (hq : 0 < q) (hn : n < q * L)
    (x : Fin n → ℝ) (T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ) :
    ∃ k ≤ 4 * q * 4 ^ L, ((2 : ℝ) ^ (48 * q))⁻¹ / ((k : ℝ) + 1) < |1 / ((k : ℝ) + 1) - o ((T ^ k) x)| := by
  classical
  by_contra! hall
  let a : Fin L × Fin q → ℕ := node q
  let ar (i : Fin L × Fin q) := (a i : ℝ)
  let P := (2 : ℝ) ^ (18 * q)
  let δ := ((2 : ℝ) ^ (48 * q))⁻¹
  let Y : Matrix (Fin L × Fin q) (Fin L × Fin q) ℝ :=
    Matrix.of fun i j => o ((T ^ (a j + (a i - 1))) x)
  have ap (i) : 0 < a i := node_pos q hq i
  have apos (i) : 0 < ar i := Nat.cast_pos.mpr (ap i)
  have inj : Function.Injective ar := fun _ _ h => node_injective q hq (Nat.cast_inj.mp h)
  have dpos (i : Fin L × Fin q) : 0 < scale i := by dsimp [scale]; positivity
  have hY (i j) : |(cauchy ar) i j - Y i j| ≤ δ * (cauchy ar) i j := by
    have hi := node_le q hq i
    have hj := node_le q hq j
    change a i ≤ 4 ^ L * (2 * q) at hi
    change a j ≤ 4 ^ L * (2 * q) at hj
    have hw : 4 * q * 4 ^ L = 4 ^ L * (2 * q) + 4 ^ L * (2 * q) := by ring
    have h := hall (a j + (a i - 1)) (by omega)
    rw [Nat.cast_add, Nat.cast_sub (by have := ap i; omega), Nat.cast_one,
      show (a j : ℝ) + ((a i : ℝ) - 1) + 1 = ar i + ar j by dsimp [ar]; ring] at h
    simpa only [δ, Y, cauchy, Matrix.of_apply, div_eq_mul_inv, one_mul] using h
  have detY := relative_scaled_cauchy_det ar scale apos dpos inj q P (3 * q) δ
    (Nat.cast_pos.mpr hq) (by dsimp [δ]; positivity) (fun i => (node_bounds i).2)
    (fun i => node_ratio_product_le q hq i) (normalized_row_sum q L hq)
    (relative_precision_budget q hq) Y hY
  let e := (Fintype.equivFin (Fin L × Fin q)).symm
  let p (i : Fin (Fintype.card (Fin L × Fin q))) := List.replicate (a (e i)) ()
  let s (i : Fin (Fintype.card (Fin L × Fin q))) := List.replicate (a (e i) - 1) ()
  have eq : hankelBlock (hankelResponse x (fun _ : Unit => T) o) p s = Y.submatrix e e := by
    ext i j
    change o (wordMap (fun _ : Unit => T) (List.replicate (a (e j)) () ++
      List.replicate (a (e i) - 1) ()) x) = o ((T ^ _) x)
    rw [← List.replicate_add, unary_word_power]
  have width := width_ge_of_invertible_block x (fun _ : Unit => T) o p s
    (by rw [eq, Matrix.det_submatrix_equiv_self]; exact detY)
  exact hn.not_ge (by simpa [Nat.mul_comm] using width)

/-- Joint relative-precision scale `(q + 1) * (1 + log₄(H / (16 (q + 1))))`. -/
def relativeScale (b H : ℕ) :=
  let q := min (b / 48) (H / 16)
  (q + 1) * (1 + Nat.log 4 (H / (16 * (q + 1))))

private theorem half_log_bound (H n : ℕ) (fit : FitsRelative (1 / 2) H n) :
    1 + Nat.log 4 (H / 16) ≤ 6 * n := by
  obtain ⟨x, T, o, h⟩ := fit
  have hn : 0 < n := by
    by_contra! hz
    obtain rfl : n = 0 := by omega
    have hx : x = 0 := Subsingleton.elim _ _
    have h0 := h 0 (Nat.zero_le _)
    rw [hx, pow_zero, Module.End.one_apply, map_zero] at h0
    norm_num at h0
  obtain ⟨k, hk, he⟩ := geometric_horizon_obstruction n 16 (by decide) (1 / 2) (by norm_num)
    (by norm_num) x T o
  have hH : H < 2 * 16 ^ (2 * n) := by
    have : H < k := by by_contra! hle; exact he.not_ge (h k hle)
    omega
  have hpow : H / 16 < 4 ^ (4 * n + 1) := calc
    _ ≤ H := Nat.div_le_self _ _
    _ < 2 * 16 ^ (2 * n) := hH
    _ ≤ _ := by
      rw [show (16 : ℕ) = 4 ^ 2 by decide, ← pow_mul, show 2 * (2 * n) = 4 * n by ring, pow_succ]
      omega
  have := Nat.log_lt_of_lt_pow' (by omega : 4 * n + 1 ≠ 0) hpow
  omega

/-- Lower bound for every finite horizon `H` and positive dyadic precision `b > 0`. -/
theorem relative_joint_lower (b H n : ℕ) (hb : 0 < b) (fit : FitsRelative ((2 : ℝ) ^ b)⁻¹ H n) :
    relativeScale b H ≤ 6 * n := by
  let q := min (b / 48) (H / 16)
  let D := 1 + Nat.log 4 (H / (16 * (q + 1)))
  change (q + 1) * D ≤ 6 * n
  have hqb : q ≤ b / 48 := min_le_left _ _
  have hqH : q ≤ H / 16 := min_le_right _ _
  obtain ⟨x, T, o, h⟩ := fit
  by_cases hq : q = 0
  · have hh : ((2 : ℝ) ^ b)⁻¹ ≤ 1 / 2 := by
      have h2 : (2 : ℝ) ≤ 2 ^ b := by
        simpa using (pow_le_pow_right₀ (by norm_num : (1 : ℝ) ≤ 2) (show 1 ≤ b by omega))
      simpa only [one_div] using inv_anti₀ (by norm_num : (0 : ℝ) < 2) h2
    have lower := half_log_bound H n ⟨x, T, o, fun k hk =>
      (h k hk).trans (div_le_div_of_nonneg_right hh (by positivity))⟩
    simpa [D, hq] using lower
  have qpos : 0 < q := by omega
  let L := 1 + Nat.log 4 (H / (16 * q))
  have hH : 16 * q ≤ H := by omega
  have hd : 0 < H / (16 * q) := Nat.div_pos hH (by positivity)
  have hw : 4 * q * 4 ^ L ≤ H := calc
    _ = (16 * q) * 4 ^ (Nat.log 4 (H / (16 * q))) := by dsimp [L]; rw [pow_add]; ring
    _ ≤ (16 * q) * (H / (16 * q)) := Nat.mul_le_mul_left _ (Nat.pow_log_le_self _ hd.ne')
    _ ≤ _ := by simpa [Nat.mul_comm] using Nat.div_mul_le_self H (16 * q)
  have hwidth : q * L ≤ n := by
    by_contra! hn
    obtain ⟨k, hk, he⟩ := relative_rectangular_width q L n qpos hn x T o
    have hbits := inv_anti₀ (by positivity : 0 < (2 : ℝ) ^ (48 * q))
      (pow_le_pow_right₀ (by norm_num : (1 : ℝ) ≤ 2) (show 48 * q ≤ b by omega))
    exact he.not_ge ((h k (hk.trans hw)).trans (div_le_div_of_nonneg_right hbits (by positivity)))
  have hquot : H / (16 * (q + 1)) ≤ H / (16 * q) := Nat.div_le_div_left (by omega) (by positivity)
  have hDL : D ≤ L := Nat.add_le_add_left (Nat.log_mono_right hquot) _
  calc
    _ ≤ (2 * q) * L := Nat.mul_le_mul (by omega) hDL
    _ = 2 * (q * L) := by ring
    _ ≤ 2 * n := Nat.mul_le_mul_left _ hwidth
    _ ≤ _ := by omega

/-- Positive normalized stable modes achieving strict finite relative error `2⁻ᵇ / (k + 1)`. -/
def PositiveRelativeFit (b H n : ℕ) : Prop :=
  ∃ w r : Fin n → ℝ, (∀ i, 0 < w i ∧ 0 < r i ∧ r i < 1) ∧ (∑ i, w i) = 1 ∧
    ∀ k ≤ H, |1 / ((k : ℝ) + 1) - ∑ i, w i * r i ^ k| < ((2 : ℝ) ^ b)⁻¹ / ((k : ℝ) + 1)

private theorem positive_relative_frontier_of_panels (b H : ℕ)
    (panel : ∀ J : ℕ, H ≤ (b + 1) * 2 ^ J → PositiveRelativeFit b H ((J + 1) * (8 * b + 25))) :
    ∃ n ≤ 3000 * relativeScale b H, PositiveRelativeFit b H n := by
  let q := min (b / 48) (H / 16)
  let L := 1 + Nat.log 4 (H / (16 * (q + 1)))
  change ∃ n ≤ 3000 * ((q + 1) * L), PositiveRelativeFit b H n
  have hL : 0 < L := by dsimp [L]; omega
  by_cases short : q = H / 16
  · have hH : H ≤ (b + 1) * 2 ^ H := calc
      _ ≤ 2 ^ H := (Nat.lt_two_pow_self (n := H)).le
      _ ≤ _ := Nat.le_mul_of_pos_left _ (by omega)
    obtain ⟨w, r, hp, hw, he⟩ := panel H hH
    obtain ⟨n, hn, f, v, hv, hnorm, hk⟩ := compress_positive_moments H _ w r (fun i => (hp i).1) hw
    refine ⟨n, hn.trans ?_, v, r ∘ f, fun i => ⟨hv i, (hp _).2⟩, hnorm, fun k hkH => ?_⟩
    · have hshort : H + 1 ≤ 16 * (q + 1) := by omega
      exact hshort.trans (by nlinarith [Nat.mul_le_mul_left (q + 1) hL])
    · simpa only [Function.comp_apply, hk k hkH] using he k hkH
  have qeq : q = b / 48 := by dsimp [q] at short ⊢; omega
  have hpow : H / (16 * (q + 1)) < 4 ^ L := by
    simpa only [L, Nat.add_comm 1 (Nat.log 4 (H / (16 * (q + 1))))] using
      Nat.lt_pow_succ_log_self (by decide : 1 < 4) (H / (16 * (q + 1)))
  have hH : H ≤ (b + 1) * 2 ^ (4 + 2 * L) := calc
    _ ≤ 4 ^ L * (16 * (q + 1)) := ((Nat.div_lt_iff_lt_mul (by positivity)).mp hpow).le
    _ ≤ 4 ^ L * (16 * (b + 1)) := Nat.mul_le_mul_left _ (by omega)
    _ = _ := by rw [pow_add (2 : ℕ) 4 (2 * L), pow_mul (2 : ℕ) 2 L]; ring
  refine ⟨_, ?_, panel (4 + 2 * L) hH⟩
  have hcost := Nat.mul_le_mul (show 4 + 2 * L + 1 ≤ 7 * L by omega)
    (show 8 * b + 25 ≤ 401 * (q + 1) by omega)
  nlinarith only [hcost, Nat.zero_le ((q + 1) * L)]

/-- A normalized positive stable mixture achieves relative precision throughout the joint range,
at a universal multiple of `relativeScale b H`. -/
theorem positive_joint_relative_upper (b H : ℕ) :
    ∃ n ≤ 3000 * relativeScale b H, PositiveRelativeFit b H n := by
  apply positive_relative_frontier_of_panels b H
  intro J hJ
  obtain ⟨w, r, hp, hw, he⟩ := joint_relative_upper b J H hJ
  refine ⟨w, r, hp, hw, fun k hk => (lt_div_iff₀ (by positivity)).mpr ?_⟩
  simpa [mul_comm] using he k hk

/-- Any finite real weighted geometric mixture is realized by a diagonal stationary linear system
of the exact same width for all horizons. -/
theorem geometric_outputs_realized {n : ℕ} (w r : Fin n → ℝ) :
    ∃ (x : Fin n → ℝ) (T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ),
      ∀ k : ℕ, o ((T ^ k) x) = ∑ i, w i * r i ^ k := by
  let x : Fin n → ℝ := fun _ => 1
  let T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ) := LinearMap.pi fun i => r i • LinearMap.proj i
  let o : (Fin n → ℝ) →ₗ[ℝ] ℝ := ∑ i, w i • LinearMap.proj i
  have hs (k : ℕ) (i : Fin n) : (T ^ k) x i = r i ^ k := by
    induction k with
    | zero => simp [x]
    | succ k ih =>
      rw [pow_succ' T, Module.End.mul_apply, pow_succ' (r i)]
      change r i * ((T ^ k) x i) = _; rw [ih]
  exact ⟨x, T, o, fun k => by
    simp only [o, LinearMap.sum_apply, LinearMap.smul_apply, LinearMap.proj_apply, smul_eq_mul, hs]⟩

/-- Minimum stationary linear width at weak relative dyadic tolerance `2⁻ᵇ`. -/
def minimumDyadicRelativeWidth (b H : ℕ) := minimumRelativeWidth ((2 : ℝ) ^ b)⁻¹ (by positivity) H

private theorem minimum_rel_least (b H : ℕ) :
    IsLeast {n | FitsRelative ((2 : ℝ) ^ b)⁻¹ H n} (minimumDyadicRelativeWidth b H) := by
  classical
  exact ⟨Nat.find_spec _, fun _ => Nat.find_min' _⟩

/-- A single pair of universal constants characterizes minimum width for every positive dyadic
relative precision `b > 0` and horizon `H`. -/
theorem joint_relative_width (b H : ℕ) (hb : 0 < b) :
    relativeScale b H ≤ 6 * minimumDyadicRelativeWidth b H ∧
      minimumDyadicRelativeWidth b H ≤ 3000 * relativeScale b H := by
  have hl := minimum_rel_least b H
  obtain ⟨n, hn, w, r, _, _, he⟩ := positive_joint_relative_upper b H
  obtain ⟨x, T, o, hout⟩ := geometric_outputs_realized w r
  exact ⟨relative_joint_lower b H _ hb hl.1,
    (hl.2 ⟨x, T, o, fun k hk => by rw [hout]; exact (he k hk).le⟩).trans hn⟩

/-- Weak relative accuracy `1` is attained by the zero-dimensional response. -/
theorem zero_bit_width (H : ℕ) : minimumDyadicRelativeWidth 0 H = 0 := by
  apply Nat.eq_zero_of_le_zero
  apply (minimum_rel_least 0 H).2
  simpa using one_le_tolerance_width_zero 1 le_rfl H

/-- At strict relative tolerance `1`, a single decay works on the entire infinite sequence,
whereas width `0` already fails at `k = 0`. -/
theorem strict_unit_relative_least : IsLeast {n : ℕ | ∃ (x : Fin n → ℝ)
    (T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ)) (o : (Fin n → ℝ) →ₗ[ℝ] ℝ),
    ∀ k : ℕ, |1 / ((k : ℝ) + 1) - o ((T ^ k) x)| < 1 / ((k : ℝ) + 1)} 1 := by
  constructor
  · obtain ⟨x, T, o, hout⟩ := geometric_outputs_realized (n := 1) (fun _ => 1) (fun _ => 1 / 2)
    refine ⟨x, T, o, fun k => ?_⟩
    have hc : (k : ℝ) + 1 ≤ (2 : ℝ) ^ k := by exact_mod_cast Nat.lt_two_pow_self (n := k)
    have ha : (1 / 2 : ℝ) ^ k ≤ 1 / ((k : ℝ) + 1) := by
      simpa only [one_div, inv_pow] using inv_anti₀ (by positivity : 0 < (k : ℝ) + 1) hc
    rw [hout]
    simp only [Fin.sum_univ_one, one_mul]
    rw [abs_of_nonneg (sub_nonneg.mpr ha)]
    linarith [pow_pos (by norm_num : (0 : ℝ) < 1 / 2) k]
  · rintro n ⟨x, T, o, h⟩
    by_contra! hz
    obtain rfl : n = 0 := by omega
    have hx : x = 0 := Subsingleton.elim _ _
    have he := h 0
    rw [hx, pow_zero, Module.End.one_apply, map_zero] at he
    norm_num at he

private theorem scale_next (b H : ℕ) : relativeScale (b + 1) H ≤ 2 * relativeScale b H := by
  let q := min (b / 48) (H / 16)
  let r := min ((b + 1) / 48) (H / 16)
  have hr : q ≤ r := by dsimp [q, r]; omega
  have hr' : r ≤ q + 1 := by dsimp [q, r]; omega
  have hd : H / (16 * (r + 1)) ≤ H / (16 * (q + 1)) := Nat.div_le_div_left (by omega) (by positivity)
  have step := Nat.mul_le_mul (show r + 1 ≤ 2 * (q + 1) by omega)
    (Nat.add_le_add_left (Nat.log_mono_right (b := 4) hd) 1)
  exact step.trans_eq (by dsimp only [relativeScale]; ring)

/-- For every real relative tolerance `δ ∈ (0, 1/2]`, adjacent dyadic precisions bracket the
minimum width within universal constants. -/
theorem real_relative_width (δ : ℝ) (hd : 0 < δ) (hu : δ ≤ 1 / 2) (H : ℕ) :
    ∃ b : ℕ, 0 < b ∧ ((2 : ℝ) ^ (b + 1))⁻¹ < δ ∧ δ ≤ ((2 : ℝ) ^ b)⁻¹ ∧
      relativeScale b H ≤ 6 * minimumRelativeWidth δ hd.le H ∧
      minimumRelativeWidth δ hd.le H ≤ 6000 * relativeScale b H := by
  classical
  obtain ⟨b, lo, hi⟩ := exists_nat_pow_near_of_lt_one hd (by linarith : δ ≤ 1)
    (by norm_num : (0 : ℝ) < 2⁻¹) (by norm_num : (2 : ℝ)⁻¹ < 1)
  rw [inv_pow] at lo hi
  have hb : 0 < b := by
    by_contra! hz
    obtain rfl : b = 0 := by omega
    norm_num at lo; linarith
  have least : IsLeast {n | FitsRelative δ H n} (minimumRelativeWidth δ hd.le H) :=
    ⟨Nat.find_spec _, fun _ => Nat.find_min' _⟩
  obtain ⟨x, T, o, fit⟩ := least.1
  refine ⟨b, hb, lo, hi, relative_joint_lower b H _ hb ⟨x, T, o, fun k hk =>
    (fit k hk).trans (div_le_div_of_nonneg_right hi (by positivity))⟩, ?_⟩
  obtain ⟨n, hn, w, r, _, _, he⟩ := positive_joint_relative_upper (b + 1) H
  obtain ⟨x', T', o', hout⟩ := geometric_outputs_realized w r
  have realFit : FitsRelative δ H n := by
    refine ⟨x', T', o', fun k hk => ?_⟩
    rw [hout]
    exact (he k hk).le.trans (div_le_div_of_nonneg_right lo.le (by positivity))
  exact (least.2 realFit).trans <| hn.trans <| (Nat.mul_le_mul_left 3000 (scale_next b H)).trans_eq (by ring)

end JointRelativeFrontierSection

end

end StandaloneProofs.FloatingPointVerification.QuadratureMemoryFrontiersAndCauchyCertificates
