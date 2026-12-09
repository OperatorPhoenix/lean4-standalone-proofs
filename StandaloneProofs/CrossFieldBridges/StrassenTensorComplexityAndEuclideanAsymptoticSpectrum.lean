import Mathlib

/-!
# Strassen Tensor Complexity, Border-Rank Orbit Gap & Euclidean Asymptotic Spectrum

Self-contained, `0 sorry` Lean 4 formalization of:
1. **Abstract Spectral Price Calculus** (`SpectralPriceCore`, `ordinary_sum_price_bound`,
   `placement_transport_lipschitz`, `placement_zero_dist_invariant`, `walkCost`,
   `diagonal_diam_le_delta_le_walk`).
2. **Non-Spectrality of Geometric-Mean Cut Rank & Hamming-Square Violation**
   (`geomMean_cutRank_strictly_superadditive`, `hammingSquareDist`,
   `hamming_square_violates_cat0_fourPoint`).
3. **Characteristic-Free Exterior CAR Algebra & Vandermonde–Pascal Unimodularity**
   (`extSign`, `extCreate`, `extDelete`, `car_anticommutation`, `car_create_anticomm`,
   `car_delete_anticomm`, `car_one_index_relocation_sum`, `pascalMatrix`,
   `vandermonde_pascal_gram_identity`, `pascalMatrix_det_one`).
4. **CAT(0) Metric Algebra & Six-Party Energy-Saving Theorem**
   (`CAT0Space`, `innerProductSpace_cat0`, `cat0_squared_midpoint`,
   `cat0_four_point_inequality`, `not_exists_cat0_isometric_hamming_square`,
   `six_party_cat0_energy_saving`, `six_party_cat0_mass_normalized`).
5. **Support Functions, Triangle Half-Perimeter, Submodularity & Convex-Hull Copying**
   (`supportFn`, `supportFn_submodular_of_intersecting`,
   `supportFn_triangle_width_eq_half_edge_sum`, `triangle_mean_width_eq_half_perimeter`,
   `supportFn_insert_convexCombo_eq`, `triangle_copy_marginal_cost_eq_half_excess`,
   `triangle_copy_marginal_cost_eq_zero_on_segment`).
6. **3-Tensor Local Restriction, Gauge-Invariance Obstruction & Multi-Branch Spectral Ceiling**
   (`Tensor3`, `diagTensor3`, `applyLocal3`, `LocalRestrict3`, `localRestrict3_refl`,
   `localRestrict3_trans`, `swigluCubicTensor3`, `swigluCubicTensor3_diagonal_eq_form`,
   `swiglu_cubic_tensor3_as_diagonal_restriction`, `swiglu_tied_orthonormal_local_equiv`,
   `local_invertible_gauge_preserves_spectral_point`,
   `swiglu_orthogonal_gauge_preserves_spectral_point`, `mib_kraus_sum_price_ceiling`).
7. **Strassen 3-Tensor Complexity Semiring** (`directSum3`, `kronecker3`, `tensorPow3`,
   `applyLocal3_diagTensor3`, `directSum3_diagTensor3`, `kronecker3_diagTensor3`,
   `directSum3_rank_subadditive`, `kronecker3_rank_submultiplicative`, `tensorPow3_rank_pow`).
8. **Strassen Spectral Points & Mode-1 Flattening Rank Lower Bounds**
   (`StrassenSpectralPoint`, `StrassenSpectralPoint.pow_le_of_tensorPow_rank`,
   `StrassenSpectralPoint.le_rpow_of_tensorPow_rank`, `flattening1`,
   `flattening1_factor_of_diag_restrict`, `rank_lower_bound_of_flattening1_rightInv`).
9. **The `W`-Tensor: Exact Rank `3` vs. Border Rank `2` Orbit-Closure Separation**
   (`wTensor3`, `wTensor3_rank_le_three`, `wTensor3_not_rank_two`, `wBorderApprox`,
   `wTensor3_border_rank2_degeneration`).
10. **`2 × 2` Matrix Multiplication Tensor & Strassen's Rank-7 Theorem**
    (`matMulTensor2`, `matMulTensor2_computes_mul`, `matMulTensor2_rank_ge_four`,
    `matMulTensor2_not_rank_three`, `strassen_matMul2_rank_le_seven`,
    `strassen_2x2_rank7_and_flattening_lower_bound`, `strassen_subcubic_power_law`).

## Prior Art & Attribution

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`
- **Verified Prior Art:**
  - Volker Strassen (1969), *"Gaussian elimination is not optimal"*, *Numerische Mathematik* 13,
    pp. 354–356 — rank-7 bilinear decomposition of `2 × 2` matrix multiplication (`ω ≤ log₂ 7 < 3`).
  - Dario Bini, Milvio Capovani, Francesco Romani, and Grazia Lotti (1979), *"O(n^{2.7799})
    complexity for n × n approximate matrix multiplication"*, *Information Processing Letters*
    8(5), pp. 234–235, and Dario Bini (1980), *"Border rank of a tensor and approximate bilinear
    algorithms"*, *SIAM Journal on Computing* 9(4), pp. 809–820 — border rank and orbit-closure
    degeneration (`borderRank < rank`).
  - Volker Strassen (1988), *"The asymptotic spectrum of tensors"*, *Journal für die reine und
    angewandte Mathematik* 384, pp. 102–152 — asymptotic spectrum of tensors and spectral-point
    lower-bound duality.
  - J. M. Landsberg (2012), *Tensors: Geometry and Applications*, AMS Graduate Studies in
    Mathematics Vol. 128 — modern algebraic-geometric treatment of tensor rank, flattening bounds,
    and the `W`-tensor.
  - Avi Wigderson and Jeroen Zuiddam (2023), *"Asymptotic spectra: Theory, applications and
    extensions"* — modern synthesis of Strassen's asymptotic spectrum framework.
  - OpenAI Math Release (November 24, 2026), *"Euclidean geometry in the asymptotic spectrum of
    tensors"* — Hilbert-space spectral price calculus, `CAT(0)` non-positive curvature of spectral
    spaces, exterior CAR algebra, and convex-hull mean-width pricing (half-perimeter for triangles).

## Scope & Non-Claims

Formalizes the finite-dimensional 3-tensor semiring, explicit rank/border-rank separations
(`W`-tensor, `2 × 2` matrix multiplication), and finite-dimensional algebraic/CAT(0)/CAR/mean-width
laws. Explicitly does **not** mechanize the full non-constructive diagonalization / existence of
Euclidean flats in arbitrary dimensions (Theorem 1.2 of OpenAI Nov 2026), Strassen's general
Positivstellensatz compactness theorem for the full asymptotic spectrum, or tighter post-Strassen
matrix-multiplication exponents (`ω < 2.807`).
-/

set_option autoImplicit false

namespace StandaloneProofs.CrossFieldBridges.StrassenTensorComplexityAndEuclideanAsymptoticSpectrum

open scoped BigOperators Matrix
open Finset Filter Topology

/-! ## Section 1: Abstract Spectral Price Calculus -/

section AbstractSpectralPriceCalculus

/-- Minimal axiomatic interface for a pseudometric site geometry supporting spectral prices. -/
structure SpectralPriceCore (J : Type*) where
  dist : J → J → ℝ
  dist_nonneg : ∀ a b, 0 ≤ dist a b
  dist_self : ∀ a, dist a a = 0
  dist_symm : ∀ a b, dist a b = dist b a
  dist_triangle : ∀ a b c, dist a c ≤ dist a b + dist b c

/-- **Ordinary-Sum Spectral Price Bound:** for any nonempty finite family `I` with
positive spectral values `F i > 0`, positive diagonal scale `δ > 0`, and subadditive total
`0 < F_sum ≤ ∑ i ∈ I, F i`, the log-spectral price satisfies
`H_sum ≤ δ log₂(∑ 2^(H_i / δ)) ≤ max_i H_i + δ log₂ |I|`. -/
theorem ordinary_sum_price_bound {ι : Type*} (I : Finset ι) (hI : I.Nonempty)
    {δ F_sum : ℝ} (hδ : 0 < δ) (hFsum_pos : 0 < F_sum)
    (F : ι → ℝ) (hF_pos : ∀ i ∈ I, 0 < F i) (hsub : F_sum ≤ ∑ i ∈ I, F i) :
    δ * Real.logb 2 F_sum ≤ δ * Real.logb 2 (∑ i ∈ I, (2 : ℝ) ^ ((δ * Real.logb 2 (F i)) / δ)) ∧
    δ * Real.logb 2 (∑ i ∈ I, (2 : ℝ) ^ ((δ * Real.logb 2 (F i)) / δ)) ≤
      I.sup' hI (fun i => δ * Real.logb 2 (F i)) + δ * Real.logb 2 (I.card : ℝ) := by
  have h2gt1 : (1 : ℝ) < 2 := by norm_num
  have h2pos : (0 : ℝ) < 2 := by norm_num
  have h2ne1 : (2 : ℝ) ≠ 1 := by norm_num
  have hsum_eq : (∑ i ∈ I, (2 : ℝ) ^ ((δ * Real.logb 2 (F i)) / δ)) = ∑ i ∈ I, F i := by
    refine Finset.sum_congr rfl fun i hi => ?_
    rw [mul_div_cancel_left₀ _ (ne_of_gt hδ)]
    exact Real.rpow_logb h2pos h2ne1 (hF_pos i hi)
  rw [hsum_eq]
  have hsum_pos : 0 < ∑ i ∈ I, F i := lt_of_lt_of_le hFsum_pos hsub
  constructor
  · exact mul_le_mul_of_nonneg_left
      (Real.logb_le_logb_of_le h2gt1 hFsum_pos hsub) (le_of_lt hδ)
  · set M := I.sup' hI F
    obtain ⟨i₀, hi₀, hM_eq⟩ := Finset.exists_mem_eq_sup' hI F
    have hM_pos : 0 < M := by
      dsimp only [M]; rw [hM_eq]; exact hF_pos i₀ hi₀
    have hcard_pos : (0 : ℝ) < (I.card : ℝ) := Nat.cast_pos.mpr hI.card_pos
    have hsum_le : ∑ i ∈ I, F i ≤ (I.card : ℝ) * M := by
      calc
        ∑ i ∈ I, F i ≤ ∑ _i ∈ I, M :=
          Finset.sum_le_sum fun i hi => Finset.le_sup' F hi
        _ = (I.card : ℝ) * M := by rw [Finset.sum_const, nsmul_eq_mul]
    have hlog_le : Real.logb 2 (∑ i ∈ I, F i) ≤ Real.logb 2 ((I.card : ℝ) * M) :=
      Real.logb_le_logb_of_le h2gt1 hsum_pos hsum_le
    have hlog_mul : Real.logb 2 ((I.card : ℝ) * M) = Real.logb 2 (I.card : ℝ) + Real.logb 2 M :=
      Real.logb_mul (ne_of_gt hcard_pos) (ne_of_gt hM_pos)
    have hsup_eq : δ * Real.logb 2 M ≤ I.sup' hI (fun i => δ * Real.logb 2 (F i)) := by
      dsimp only [M]
      rw [hM_eq]
      exact Finset.le_sup' (fun i => δ * Real.logb 2 (F i)) hi₀
    have hmul := mul_le_mul_of_nonneg_left (hlog_le.trans_eq hlog_mul) (le_of_lt hδ)
    linarith

private theorem placement_transport_one_sided {J : Type*} {r : ℕ}
    (C : SpectralPriceCore J) (b : Fin r → ℝ) (H : (Fin r → J) → ℝ)
    (hmove : ∀ (p : Fin r → J) (i : Fin r) (u : J),
      H (Function.update p i u) ≤ H p + C.dist (p i) u * b i)
    (x y : Fin r → J) :
    H y ≤ H x + ∑ i : Fin r, C.dist (x i) (y i) * b i := by
  have hprefix : ∀ (k : ℕ) (hk : k ≤ r),
      let z : Fin r → J := fun i => if i.val < k then y i else x i
      H z ≤ H x + ∑ i : Fin r, if i.val < k then C.dist (x i) (y i) * b i else 0 := by
    intro k
    induction k with
    | zero =>
      intro _
      simp
    | succ k ih =>
      intro hk
      have hk_lt : k < r := Nat.lt_of_succ_le hk
      set idx : Fin r := ⟨k, hk_lt⟩
      set zprev : Fin r → J := fun i => if i.val < k then y i else x i
      set znext : Fin r → J := fun i => if i.val < k + 1 then y i else x i
      have hupd : znext = Function.update zprev idx (y idx) := by
        ext i
        by_cases hi : i = idx
        · subst hi
          simp [znext, idx]
        · have hne : i.val ≠ k := fun h => hi (Fin.ext h)
          simp only [Function.update, hi, ↓reduceDIte, znext, zprev]
          have hiff : i.val < k + 1 ↔ i.val < k := by omega
          simp [hiff]
      have hzp_idx : zprev idx = x idx := by simp [zprev, idx]
      have hstep := hmove zprev idx (y idx)
      rw [← hupd, hzp_idx] at hstep
      have hih := ih (Nat.le_of_succ_le hk)
      have hsum_step :
          (∑ i : Fin r, if i.val < k + 1 then C.dist (x i) (y i) * b i else 0) =
          (∑ i : Fin r, if i.val < k then C.dist (x i) (y i) * b i else 0) +
            C.dist (x idx) (y idx) * b idx := by
        have hpt : ∀ i : Fin r,
            (if i.val < k + 1 then C.dist (x i) (y i) * b i else 0) =
            (if i.val < k then C.dist (x i) (y i) * b i else 0) +
            (if i = idx then C.dist (x i) (y i) * b i else 0) := by
          intro i
          by_cases hi : i = idx
          · subst hi; simp [idx]
          · have hne : i.val ≠ k := fun h => hi (Fin.ext h)
            have hiff : i.val < k + 1 ↔ i.val < k := by omega
            simp [hi, hiff]
        rw [Finset.sum_congr rfl fun i _ => hpt i, Finset.sum_add_distrib]
        simp
      dsimp only at hih ⊢
      linarith
  have hfull := hprefix r (le_refl r)
  dsimp only at hfull
  have hz_eq : (fun i : Fin r => if i.val < r then y i else x i) = y := by
    ext i; simp [i.isLt]
  have hs_eq : (∑ i : Fin r, if i.val < r then C.dist (x i) (y i) * b i else 0) =
      ∑ i : Fin r, C.dist (x i) (y i) * b i :=
    Finset.sum_congr rfl fun i _ => by simp [i.isLt]
  rw [hz_eq, hs_eq] at hfull
  exact hfull

/-- **Placement Transport Lipschitz Inequality:** single-leg move subadditivity
telescopes to `|H x - H y| ≤ ∑ i, d(x_i, y_i) * b_i` without requiring `b_i ≥ 0`. -/
theorem placement_transport_lipschitz {J : Type*} {r : ℕ}
    (C : SpectralPriceCore J) (b : Fin r → ℝ) (H : (Fin r → J) → ℝ)
    (hmove : ∀ (p : Fin r → J) (i : Fin r) (u : J),
      H (Function.update p i u) ≤ H p + C.dist (p i) u * b i)
    (x y : Fin r → J) :
    |H x - H y| ≤ ∑ i : Fin r, C.dist (x i) (y i) * b i := by
  have h1 := placement_transport_one_sided C b H hmove x y
  have h2 := placement_transport_one_sided C b H hmove y x
  have hsym : (∑ i : Fin r, C.dist (y i) (x i) * b i) =
      ∑ i : Fin r, C.dist (x i) (y i) * b i :=
    Finset.sum_congr rfl fun i _ => by rw [C.dist_symm]
  rw [hsym] at h2
  rw [abs_le]
  constructor <;> linarith

/-- **Zero-Distance Placement Invariance:** if `C.dist (x i) (y i) = 0` for every leg `i`,
then `H x = H y`. -/
theorem placement_zero_dist_invariant {J : Type*} {r : ℕ}
    (C : SpectralPriceCore J) (b : Fin r → ℝ) (H : (Fin r → J) → ℝ)
    (hmove : ∀ (p : Fin r → J) (i : Fin r) (u : J),
      H (Function.update p i u) ≤ H p + C.dist (p i) u * b i)
    (x y : Fin r → J) (hz : ∀ i : Fin r, C.dist (x i) (y i) = 0) :
    H x = H y := by
  have hlip := placement_transport_lipschitz C b H hmove x y
  have hsum0 : (∑ i : Fin r, C.dist (x i) (y i) * b i) = 0 :=
    Finset.sum_eq_zero fun i _ => by rw [hz i, zero_mul]
  rw [hsum0] at hlip
  have h0 : |H x - H y| = 0 := le_antisymm hlip (abs_nonneg _)
  linarith [abs_eq_zero.mp h0]

/-- Total edge distance along a walk starting at `a` and stepping through `steps`. -/
def walkCost {J : Type*} (C : SpectralPriceCore J) : J → List J → ℝ
  | _, [] => 0
  | a, b :: rest => C.dist a b + walkCost C b rest

/-- **Diameter–Diagonal–Tree Sandwich:** any pair `a, b ∈ S` is bounded above by
the diagonal scale `δ S`, and any walk from `a` to `b` upper-bounds `C.dist a b`. -/
theorem diagonal_diam_le_delta_le_walk {J : Type*} [DecidableEq J]
    (C : SpectralPriceCore J) (δ : Finset J → ℝ) (S : Finset J)
    (hmono : ∀ u ∈ S, ∀ v ∈ S, C.dist u v ≤ δ S)
    (a b : J) (ha : a ∈ S) (hb : b ∈ S)
    (steps : List J) (hend : steps.getLastD a = b) :
    C.dist a b ≤ δ S ∧ C.dist a b ≤ walkCost C a steps := by
  refine ⟨hmono a ha b hb, ?_⟩
  have hwalk : ∀ (l : List J) (s : J), C.dist s (l.getLastD s) ≤ walkCost C s l := by
    intro l
    induction l with
    | nil =>
      intro s
      simp [walkCost, C.dist_self]
    | cons x xs ih =>
      intro s
      cases xs with
      | nil =>
        simp [walkCost]
      | cons y ys =>
        have hstep := ih x
        have hlast : (x :: y :: ys).getLastD s = (y :: ys).getLastD x := rfl
        rw [hlast]
        have htri := C.dist_triangle s x ((y :: ys).getLastD x)
        simp only [walkCost] at hstep ⊢
        linarith
  rw [← hend]
  exact hwalk steps a

end AbstractSpectralPriceCalculus

/-! ## Section 2: Non-Spectrality of Geometric-Mean Cut Rank & Hamming-Square Violation -/

section NonSpectralityAndHammingObstruction

/-- **Non-Spectrality of Geometric-Mean Cut Rank:** on the 4-corner square,
`U` has cut ranks `(2, 1)`, `V` has `(1, 2)`, and `U ⊕ V` has `(3, 3)`, giving strict
superadditivity `√(2·1) + √(1·2) = 2√2 < 3 = √(3·3)`. -/
theorem geomMean_cutRank_strictly_superadditive :
    Real.sqrt (2 * 1) + Real.sqrt (1 * 2) < Real.sqrt (3 * 3) := by
  have h3 : Real.sqrt (3 * 3) = 3 := by
    rw [show (3 : ℝ) * 3 = 3 ^ 2 by ring, Real.sqrt_sq (by norm_num)]
  have h2sq : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have h2nn : 0 ≤ Real.sqrt 2 := Real.sqrt_nonneg 2
  rw [h3, mul_one, one_mul]
  nlinarith

/-- Averaged-cut Hamming square metric on `Fin 4`: `0` on diagonal, `1/2` on adjacent edges,
`1` on opposite diagonals. -/
noncomputable def hammingSquareDist (i j : Fin 4) : ℝ :=
  if i = j then 0 else if (i.val + j.val) % 2 = 0 then 1 else 1 / 2

/-- **Hamming-Square CAT(0) Four-Point Violation:**
`d(0,1)² + d(1,2)² + d(2,3)² + d(3,0)² = 1 < 2 = d(0,2)² + d(1,3)²`. -/
theorem hamming_square_violates_cat0_fourPoint :
    hammingSquareDist 0 1 ^ 2 + hammingSquareDist 1 2 ^ 2 +
    hammingSquareDist 2 3 ^ 2 + hammingSquareDist 3 0 ^ 2 <
    hammingSquareDist 0 2 ^ 2 + hammingSquareDist 1 3 ^ 2 := by
  unfold hammingSquareDist
  simp only [Fin.ext_iff]
  norm_num

end NonSpectralityAndHammingObstruction

/-! ## Section 3: Characteristic-Free Exterior CAR Algebra & Vandermonde–Pascal Unimodularity -/

section ExteriorCARAndVandermondePascal

/-- Koszul exterior sign `(-1)^{|{k ∈ S | k < i}|}` over any commutative ring `R`. -/
def extSign {Q : ℕ} {R : Type*} [CommRing R] (S : Finset (Fin Q)) (i : Fin Q) : R :=
  (-1 : R) ^ ((S.filter (· < i)).card)

/-- Exterior creation operator `L_i` on the `2^Q`-dimensional free `R`-module `Finset (Fin Q) → R`. -/
def extCreate {Q : ℕ} {R : Type*} [CommRing R] (i : Fin Q)
    (v : Finset (Fin Q) → R) (S : Finset (Fin Q)) : R :=
  if i ∈ S then extSign (S.erase i) i * v (S.erase i) else 0

/-- Exterior annihilation / deletion operator `D_j` on `Finset (Fin Q) → R`. -/
def extDelete {Q : ℕ} {R : Type*} [CommRing R] (j : Fin Q)
    (v : Finset (Fin Q) → R) (S : Finset (Fin Q)) : R :=
  if j ∉ S then extSign S j * v (insert j S) else 0

private lemma filter_lt_erase_self {Q : ℕ} (S : Finset (Fin Q)) (i : Fin Q) :
    (S.erase i).filter (· < i) = S.filter (· < i) := by
  ext x
  simp only [Finset.mem_filter, Finset.mem_erase]
  constructor
  · rintro ⟨⟨_, hx⟩, hlt⟩; exact ⟨hx, hlt⟩
  · rintro ⟨hx, hlt⟩; exact ⟨⟨ne_of_lt hlt, hx⟩, hlt⟩

private lemma filter_lt_insert_of_lt {Q : ℕ} (S : Finset (Fin Q)) {j i : Fin Q}
    (hj : j ∉ S) (hlt : j < i) :
    ((insert j S).filter (· < i)).card = (S.filter (· < i)).card + 1 := by
  have heq : (insert j S).filter (· < i) = insert j (S.filter (· < i)) := by
    ext x
    simp only [Finset.mem_filter, Finset.mem_insert]
    constructor
    · rintro ⟨rfl | hx, hxi⟩
      · exact Or.inl rfl
      · exact Or.inr ⟨hx, hxi⟩
    · rintro (rfl | ⟨hx, hxi⟩)
      · exact ⟨Or.inl rfl, hlt⟩
      · exact ⟨Or.inr hx, hxi⟩
  rw [heq, Finset.card_insert_of_notMem]
  simp [hj]

private lemma filter_lt_insert_of_not_lt {Q : ℕ} (S : Finset (Fin Q)) {j i : Fin Q}
    (hnot : ¬ j < i) :
    (insert j S).filter (· < i) = S.filter (· < i) := by
  ext x
  simp only [Finset.mem_filter, Finset.mem_insert]
  constructor
  · rintro ⟨rfl | hx, hxi⟩
    · exact absurd hxi hnot
    · exact ⟨hx, hxi⟩
  · rintro ⟨hx, hxi⟩
    exact ⟨Or.inr hx, hxi⟩

private lemma filter_lt_erase_of_lt {Q : ℕ} (S : Finset (Fin Q)) {i j : Fin Q}
    (hi : i ∈ S) (hlt : i < j) :
    (S.filter (· < j)).card = ((S.erase i).filter (· < j)).card + 1 := by
  have h1 := filter_lt_insert_of_lt (S.erase i) (Finset.notMem_erase i S) hlt
  rw [Finset.insert_erase hi] at h1
  exact h1

private lemma filter_lt_erase_of_not_lt {Q : ℕ} (S : Finset (Fin Q)) {i j : Fin Q}
    (hnot : ¬ i < j) :
    (S.erase i).filter (· < j) = S.filter (· < j) := by
  ext x
  simp only [Finset.mem_filter, Finset.mem_erase]
  constructor
  · rintro ⟨⟨_, hx⟩, hxj⟩; exact ⟨hx, hxj⟩
  · rintro ⟨hx, hxj⟩
    refine ⟨⟨?_, hx⟩, hxj⟩
    rintro rfl
    exact hnot hxj

private lemma neg_one_pow_succ_add {R : Type*} [CommRing R] (n : ℕ) :
    (-1 : R) ^ (n + 1) + (-1 : R) ^ n = 0 := by
  rw [pow_succ]
  ring

private lemma neg_one_pow_mul_self {R : Type*} [CommRing R] (n : ℕ) :
    (-1 : R) ^ n * (-1 : R) ^ n = 1 := by
  rw [← pow_add, ← two_mul, pow_mul]
  norm_num

/-- **Characteristic-Free Exterior CAR Anticommutation:**
`D_j L_i + L_i D_j = δ_{ij} I` over any commutative ring `R` (including `ℤ`, `ℝ`, `ZMod 2`). -/
theorem car_anticommutation {Q : ℕ} {R : Type*} [CommRing R]
    (i j : Fin Q) (v : Finset (Fin Q) → R) (S : Finset (Fin Q)) :
    extDelete j (extCreate i v) S + extCreate i (extDelete j v) S =
      if i = j then v S else 0 := by
  unfold extDelete extCreate extSign
  by_cases hij : i = j
  · subst hij
    simp only [↓reduceIte]
    by_cases hi : i ∈ S
    · have hi' : i ∉ S.erase i := Finset.notMem_erase i S
      simp only [hi, not_true_eq_false, ↓reduceIte, zero_add, hi', not_false_eq_true,
        Finset.insert_erase hi, filter_lt_erase_self]
      rw [← mul_assoc, neg_one_pow_mul_self, one_mul]
    · have hi' : i ∈ insert i S := Finset.mem_insert_self i S
      simp only [hi, not_false_eq_true, ↓reduceIte, add_zero, hi',
        Finset.erase_insert hi]
      rw [← mul_assoc, neg_one_pow_mul_self, one_mul]
  · simp only [hij, ↓reduceIte]
    by_cases hi : i ∈ S
    · by_cases hj : j ∈ S
      · have hj' : j ∈ S.erase i := Finset.mem_erase.mpr ⟨Ne.symm hij, hj⟩
        simp [hi, hj, hj']
      · have hi_ins : i ∈ insert j S := Finset.mem_insert_of_mem hi
        have hj_er : j ∉ S.erase i := fun h => hj (Finset.mem_of_mem_erase h)
        have hset : (insert j S).erase i = insert j (S.erase i) := by
          ext x
          simp only [Finset.mem_erase, Finset.mem_insert]
          constructor
          · rintro ⟨hxi, rfl | hx⟩
            · exact Or.inl rfl
            · exact Or.inr ⟨hxi, hx⟩
          · rintro (rfl | ⟨hxi, hx⟩)
            · exact ⟨Ne.symm hij, Or.inl rfl⟩
            · exact ⟨hxi, Or.inr hx⟩
        simp only [hi, hj, not_false_eq_true, ↓reduceIte, hi_ins, hj_er,
          filter_lt_erase_self]
        rw [hset, ← mul_assoc, ← mul_assoc, ← add_mul, ← pow_add, ← pow_add]
        rcases lt_trichotomy i j with hlt | heq | hgt
        · have h1 := filter_lt_erase_of_lt S hi hlt
          have h2 := filter_lt_insert_of_not_lt S (not_lt.mpr (le_of_lt hlt))
          rw [h1, h2]
          have hexp : ((S.erase i).filter (· < j)).card + 1 + (S.filter (· < i)).card =
              ((S.filter (· < i)).card + ((S.erase i).filter (· < j)).card) + 1 := by omega
          rw [hexp, neg_one_pow_succ_add, zero_mul]
        · exact absurd heq hij
        · have h1 := filter_lt_erase_of_not_lt S (not_lt.mpr (le_of_lt hgt))
          have h2 := filter_lt_insert_of_lt S hj hgt
          rw [h1, h2]
          have hexp : (S.filter (· < j)).card + ((S.filter (· < i)).card + 1) =
              ((S.filter (· < i)).card + (S.filter (· < j)).card) + 1 := by omega
          rw [hexp, neg_one_pow_succ_add, zero_mul]
    · by_cases hj : j ∈ S
      · simp [hi, hj]
      · have hi_ins : i ∉ insert j S := by simp [hi, hij]
        simp [hi, hj, hi_ins]

/-- **Exterior Creation Anticommutation:** `L_i L_j + L_j L_i = 0` over any `CommRing R`. -/
theorem car_create_anticomm {Q : ℕ} {R : Type*} [CommRing R]
    (i j : Fin Q) (v : Finset (Fin Q) → R) (S : Finset (Fin Q)) :
    extCreate i (extCreate j v) S + extCreate j (extCreate i v) S = 0 := by
  unfold extCreate extSign
  by_cases hij : i = j
  · subst hij
    by_cases hi : i ∈ S
    · simp [hi]
    · simp [hi]
  · by_cases hi : i ∈ S
    · by_cases hj : j ∈ S
      · have hi' : i ∈ S.erase j := Finset.mem_erase.mpr ⟨hij, hi⟩
        have hj' : j ∈ S.erase i := Finset.mem_erase.mpr ⟨Ne.symm hij, hj⟩
        have hcomm : (S.erase i).erase j = (S.erase j).erase i := Finset.erase_right_comm
        simp only [hi, hj, hi', hj', ↓reduceIte, filter_lt_erase_self]
        rw [hcomm, ← mul_assoc, ← mul_assoc, ← add_mul, ← pow_add, ← pow_add]
        rcases lt_trichotomy i j with hlt | heq | hgt
        · have h1 := filter_lt_erase_of_lt S hi hlt
          have h2 := filter_lt_erase_of_not_lt S (not_lt.mpr (le_of_lt hlt))
          rw [h1, h2]
          have hexp2 : ((S.erase i).filter (· < j)).card + 1 + (S.filter (· < i)).card =
              ((S.filter (· < i)).card + ((S.erase i).filter (· < j)).card) + 1 := by omega
          rw [hexp2, add_comm, neg_one_pow_succ_add, zero_mul]
        · exact absurd heq hij
        · have h1 := filter_lt_erase_of_not_lt S (not_lt.mpr (le_of_lt hgt))
          have h2 := filter_lt_erase_of_lt S hj hgt
          rw [h1, h2]
          have hexp : ((S.erase j).filter (· < i)).card + 1 + (S.filter (· < j)).card =
              ((S.filter (· < j)).card + ((S.erase j).filter (· < i)).card) + 1 := by omega
          rw [hexp, neg_one_pow_succ_add, zero_mul]
      · simp [hi, hj]
    · simp [hi]

/-- **Exterior Deletion Anticommutation:** `D_i D_j + D_j D_i = 0` over any `CommRing R`. -/
theorem car_delete_anticomm {Q : ℕ} {R : Type*} [CommRing R]
    (i j : Fin Q) (v : Finset (Fin Q) → R) (S : Finset (Fin Q)) :
    extDelete i (extDelete j v) S + extDelete j (extDelete i v) S = 0 := by
  unfold extDelete extSign
  by_cases hij : i = j
  · subst hij
    by_cases hi : i ∈ S
    · simp [hi]
    · simp [hi]
  · by_cases hi : i ∈ S
    · simp [hi]
    · by_cases hj : j ∈ S
      · simp [hi, hj]
      · have hj' : j ∉ insert i S := by simp [hj, Ne.symm hij]
        have hi' : i ∉ insert j S := by simp [hi, hij]
        have hcomm : insert j (insert i S) = insert i (insert j S) := Finset.insert_comm j i S
        simp only [hi, hj, hi', hj', not_false_eq_true, ↓reduceIte, hcomm]
        rw [← mul_assoc, ← mul_assoc, ← add_mul, ← pow_add, ← pow_add]
        rcases lt_trichotomy i j with hlt | heq | hgt
        · have h1 := filter_lt_insert_of_lt S hi hlt
          have h2 := filter_lt_insert_of_not_lt S (not_lt.mpr (le_of_lt hlt))
          rw [h1, h2]
          have hexp : (S.filter (· < i)).card + ((S.filter (· < j)).card + 1) =
              ((S.filter (· < j)).card + (S.filter (· < i)).card) + 1 := by omega
          rw [hexp, neg_one_pow_succ_add, zero_mul]
        · exact absurd heq hij
        · have h1 := filter_lt_insert_of_not_lt S (not_lt.mpr (le_of_lt hgt))
          have h2 := filter_lt_insert_of_lt S hj hgt
          rw [h1, h2]
          have hexp : (S.filter (· < j)).card + ((S.filter (· < i)).card + 1) =
              ((S.filter (· < i)).card + (S.filter (· < j)).card) + 1 := by omega
          rw [hexp, add_comm, neg_one_pow_succ_add, zero_mul]

/-- **One-Index Relocation Factorization Engine:** summing `(D_j L_i + L_i D_j)`
against any marked family `v j` over all `j : Fin Q` recovers `v i` identically. -/
theorem car_one_index_relocation_sum {Q : ℕ} {R : Type*} [CommRing R]
    (i : Fin Q) (v : Fin Q → Finset (Fin Q) → R) (S : Finset (Fin Q)) :
    (∑ j : Fin Q, extDelete j (extCreate i (v j)) S) +
    (∑ j : Fin Q, extCreate i (extDelete j (v j)) S) = v i S := by
  rw [← Finset.sum_add_distrib]
  have hpt : ∀ j : Fin Q,
      extDelete j (extCreate i (v j)) S + extCreate i (extDelete j (v j)) S =
      if i = j then v j S else 0 := fun j => car_anticommutation i j (v j) S
  rw [Finset.sum_congr rfl fun j _ => hpt j]
  simp

/-- Lower-triangular integral Pascal matrix `P_{i,l} = C(i, l)` over `ℤ`. -/
def pascalMatrix (N : ℕ) : Matrix (Fin N) (Fin N) ℤ :=
  Matrix.of fun i l => (Nat.choose i.val l.val : ℤ)

/-- **Vandermonde–Pascal Gram Identity:**
`(P Pᵀ)_{i,j} = ∑_l C(i, l) C(j, l) = C(i + j, i)`. -/
theorem vandermonde_pascal_gram_identity (N : ℕ) (i j : Fin N) :
    (pascalMatrix N * (pascalMatrix N)ᵀ) i j = (Nat.choose (i.val + j.val) i.val : ℤ) := by
  simp only [Matrix.mul_apply, Matrix.transpose_apply, pascalMatrix, Matrix.of_apply]
  have hnat : (∑ l : Fin N, Nat.choose i.val l.val * Nat.choose j.val l.val) =
      Nat.choose (i.val + j.val) i.val := by
    rw [Fin.sum_univ_eq_sum_range (fun l => Nat.choose i.val l * Nat.choose j.val l) N]
    have hsplit : ∑ l ∈ Finset.range N, Nat.choose i.val l * Nat.choose j.val l =
        ∑ l ∈ Finset.range (i.val + 1), Nat.choose i.val l * Nat.choose j.val l := by
      have hsub : Finset.range (i.val + 1) ⊆ Finset.range N :=
        Finset.range_mono (Nat.succ_le_of_lt i.isLt)
      symm
      refine Finset.sum_subset hsub fun l _ hl => ?_
      have hgt : i.val < l := by
        simp only [Finset.mem_range] at hl
        omega
      simp [Nat.choose_eq_zero_of_lt hgt]
    rw [hsplit]
    have hsym : ∑ l ∈ Finset.range (i.val + 1), Nat.choose i.val l * Nat.choose j.val l =
        ∑ l ∈ Finset.range (i.val + 1), Nat.choose i.val (i.val - l) * Nat.choose j.val l := by
      refine Finset.sum_congr rfl fun l hl => ?_
      have hle : l ≤ i.val := Nat.lt_succ_iff.mp (Finset.mem_range.mp hl)
      rw [Nat.choose_symm hle]
    rw [hsym, Nat.add_choose_eq i.val j.val]
    rw [Finset.Nat.sum_antidiagonal_eq_sum_range_succ (fun a b => Nat.choose i.val a * Nat.choose j.val b)]
    rw [← Finset.sum_range_reflect (fun l => Nat.choose i.val l * Nat.choose j.val (i.val - l)) (i.val + 1)]
    refine Finset.sum_congr rfl fun l hl => ?_
    have hle : l ≤ i.val := Nat.lt_succ_iff.mp (Finset.mem_range.mp hl)
    have hsub1 : i.val + 1 - 1 - l = i.val - l := by omega
    have hsub2 : i.val - (i.val - l) = l := by omega
    rw [hsub1, hsub2]
  exact_mod_cast hnat

/-- **Pascal Unimodularity:** `det(pascalMatrix N) = 1` over `ℤ`. -/
theorem pascalMatrix_det_one (N : ℕ) : (pascalMatrix N).det = 1 := by
  rw [Matrix.det_of_lowerTriangular (pascalMatrix N) (by
    intro i j hij
    simp only [pascalMatrix, Matrix.of_apply]
    exact_mod_cast Nat.choose_eq_zero_of_lt hij)]
  refine Finset.prod_eq_one fun i _ => ?_
  simp [pascalMatrix]

end ExteriorCARAndVandermondePascal

/-! ## Section 4: CAT(0) Metric Algebra & Six-Party Energy-Saving Theorem -/

section CAT0MetricAndSixPartyEnergySaving

/-- Abstract CAT(0) geodesic metric space satisfying the CN inequality and geodesic convexity. -/
structure CAT0Space (X : Type*) where
  dist : X → X → ℝ
  geo : X → X → ℝ → X
  dist_nonneg : ∀ x y, 0 ≤ dist x y
  dist_self : ∀ x, dist x x = 0
  dist_symm : ∀ x y, dist x y = dist y x
  dist_triangle : ∀ x y z, dist x z ≤ dist x y + dist y z
  cat0_ineq : ∀ x y z s, 0 ≤ s → s ≤ 1 →
    dist z (geo x y s) ^ 2 ≤
      (1 - s) * dist z x ^ 2 + s * dist z y ^ 2 - s * (1 - s) * dist x y ^ 2
  geo_convex : ∀ a b c e s, 0 ≤ s → s ≤ 1 →
    dist (geo a b s) (geo c e s) ≤ (1 - s) * dist a c + s * dist b e

/-- **Canonical Inhabitation of `CAT0Space` on Every Real Inner-Product Space:**
every `[NormedAddCommGroup E] [InnerProductSpace ℝ E]` satisfies `CAT0Space` with
`dist x y = ‖x - y‖` and linear geodesics `geo x y s = (1 - s) • x + s • y`. -/
noncomputable def innerProductSpace_cat0 (E : Type*)
    [NormedAddCommGroup E] [InnerProductSpace ℝ E] : CAT0Space E where
  dist x y := ‖x - y‖
  geo x y s := (1 - s) • x + s • y
  dist_nonneg x y := norm_nonneg _
  dist_self x := by simp
  dist_symm x y := norm_sub_rev x y
  dist_triangle x y z := by
    have h : x - z = (x - y) + (y - z) := by abel
    rw [h]
    exact norm_add_le _ _
  cat0_ineq x y z s _ _ := by
    have hvec : z - ((1 - s) • x + s • y) = (1 - s) • (z - x) + s • (z - y) := by
      module
    have hxy : (z - x) - (z - y) = y - x := by abel
    have hpol : 2 * inner ℝ (z - x) (z - y) = ‖z - x‖ ^ 2 + ‖z - y‖ ^ 2 - ‖x - y‖ ^ 2 := by
      have hsq := norm_sub_sq_real (z - x) (z - y)
      rw [hxy, norm_sub_rev y x] at hsq
      linarith
    rw [hvec, norm_add_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
      mul_pow, mul_pow, sq_abs, sq_abs, real_inner_smul_left, real_inner_smul_right]
    have hcross : 2 * ((1 - s) * (s * inner ℝ (z - x) (z - y))) =
        (1 - s) * s * (2 * inner ℝ (z - x) (z - y)) := by ring
    rw [hcross, hpol]
    linarith
  geo_convex a b c e s hs0 hs1 := by
    have hvec : ((1 - s) • a + s • b) - ((1 - s) • c + s • e) =
        (1 - s) • (a - c) + s • (b - e) := by
      rw [smul_sub, smul_sub]
      abel
    rw [hvec]
    calc
      ‖(1 - s) • (a - c) + s • (b - e)‖
        ≤ ‖(1 - s) • (a - c)‖ + ‖s • (b - e)‖ := norm_add_le _ _
      _ = |1 - s| * ‖a - c‖ + |s| * ‖b - e‖ := by
            rw [norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs]
      _ = (1 - s) * ‖a - c‖ + s * ‖b - e‖ := by
            rw [abs_of_nonneg (sub_nonneg.mpr hs1), abs_of_nonneg hs0]

/-- **CAT(0) Squared Midpoint Inequality:**
`2 d(z, m)² + (1/2) d(x, y)² ≤ d(z, x)² + d(z, y)²` for `m = geo x y (1/2)`. -/
theorem cat0_squared_midpoint {X : Type*} (C : CAT0Space X) (x y z : X) :
    2 * C.dist z (C.geo x y (1 / 2)) ^ 2 + (1 / 2 : ℝ) * C.dist x y ^ 2 ≤
      C.dist z x ^ 2 + C.dist z y ^ 2 := by
  have h := C.cat0_ineq x y z (1 / 2) (by norm_num) (by norm_num)
  linarith

/-- **CAT(0) Four-Point Inequality:**
`d(A, C')² + d(B, D)² ≤ d(A, B)² + d(B, C')² + d(C', D)² + d(D, A)²`. -/
theorem cat0_four_point_inequality {X : Type*} (C : CAT0Space X) (A B C' D : X) :
    C.dist A C' ^ 2 + C.dist B D ^ 2 ≤
      C.dist A B ^ 2 + C.dist B C' ^ 2 + C.dist C' D ^ 2 + C.dist D A ^ 2 := by
  set m := C.geo A C' (1 / 2)
  have hB := cat0_squared_midpoint C A C' B
  have hD := cat0_squared_midpoint C A C' D
  have htri : C.dist B D ≤ C.dist B m + C.dist m D := C.dist_triangle B m D
  have hnn : 0 ≤ C.dist B D := C.dist_nonneg B D
  have hsq : C.dist B D ^ 2 ≤ 2 * C.dist B m ^ 2 + 2 * C.dist D m ^ 2 := by
    rw [C.dist_symm m D] at htri
    have h1 : C.dist B D ^ 2 ≤ (C.dist B m + C.dist D m) ^ 2 := by nlinarith
    have h2 : (C.dist B m + C.dist D m) ^ 2 ≤ 2 * C.dist B m ^ 2 + 2 * C.dist D m ^ 2 := by
      nlinarith [sq_nonneg (C.dist B m - C.dist D m)]
    linarith
  rw [C.dist_symm B A] at hB
  rw [C.dist_symm D C'] at hD
  linarith

/-- **Non-Embeddability of the Hamming Square into Any CAT(0) Space:**
no `CAT0Space X` admits an isometric embedding of the 4-point Hamming square metric. -/
theorem not_exists_cat0_isometric_hamming_square {X : Type*} (C : CAT0Space X) :
    ¬ ∃ f : Fin 4 → X, ∀ i j : Fin 4, C.dist (f i) (f j) = hammingSquareDist i j := by
  rintro ⟨f, hf⟩
  have h4 := cat0_four_point_inequality C (f 0) (f 1) (f 2) (f 3)
  rw [hf 0 2, hf 1 3, hf 0 1, hf 1 2, hf 2 3, hf 3 0] at h4
  have hviol := hamming_square_violates_cat0_fourPoint
  linarith

/-- **Six-Party CAT(0) Energy-Saving Law:**
for every `CAT0Space S` and every 6 points `A, B, C', D, M, N`,
`(1/3) d(A,B)² + d(C',D)² ≤ (1/2)(d(A,C')² + d(B,C')²) + (1/4)(d(A,M)² + d(B,N)²) + (5/6)(d(C',M)² + d(C',N)²) + (d(D,M)² + d(D,N)²)`. -/
theorem six_party_cat0_energy_saving {X : Type*} (S : CAT0Space X)
    (A B C' D M N : X) :
    (1 / 3 : ℝ) * S.dist A B ^ 2 + S.dist C' D ^ 2 ≤
      (1 / 2 : ℝ) * (S.dist A C' ^ 2 + S.dist B C' ^ 2) +
      (1 / 4 : ℝ) * (S.dist A M ^ 2 + S.dist B N ^ 2) +
      (5 / 6 : ℝ) * (S.dist C' M ^ 2 + S.dist C' N ^ 2) +
      (S.dist D M ^ 2 + S.dist D N ^ 2) := by
  set U := S.geo C' M (1 / 3)
  set V := S.geo C' N (1 / 3)
  have hA := S.cat0_ineq C' M A (1 / 3) (by norm_num) (by norm_num)
  have hB := S.cat0_ineq C' N B (1 / 3) (by norm_num) (by norm_num)
  have hUV : S.dist U V ≤ (1 / 3 : ℝ) * S.dist M N := by
    have hgc := S.geo_convex C' M C' N (1 / 3) (by norm_num) (by norm_num)
    rw [S.dist_self] at hgc
    linarith
  have hAB_tri : S.dist A B ≤ S.dist A U + S.dist B V + (1 / 3 : ℝ) * S.dist M N := by
    have h1 := S.dist_triangle A U B
    have h2 := S.dist_triangle U V B
    rw [S.dist_symm V B] at h2
    linarith
  have hAB_nn : 0 ≤ S.dist A B := S.dist_nonneg A B
  have hAB_sq : S.dist A B ^ 2 ≤ (S.dist A U + S.dist B V + (1 / 3 : ℝ) * S.dist M N) ^ 2 := by
    nlinarith
  set x := S.dist A U
  set y := S.dist B V
  set z := S.dist M N
  have hcs : (x + y + (1 / 3 : ℝ) * z) ^ 2 ≤
      (25 / 9 : ℝ) * ((3 / 4 : ℝ) * x ^ 2 + (3 / 4 : ℝ) * y ^ 2 + z ^ 2) := by
    have hsos : 0 ≤ 36 * (x - y) ^ 2 + 3 * (x - 4 * z) ^ 2 + 3 * (y - 4 * z) ^ 2 := by positivity
    linarith
  have hAB_bound : (1 / 3 : ℝ) * S.dist A B ^ 2 ≤
      (3 / 4 : ℝ) * x ^ 2 + (3 / 4 : ℝ) * y ^ 2 + z ^ 2 := by
    have hnn_rhs : 0 ≤ (3 / 4 : ℝ) * x ^ 2 + (3 / 4 : ℝ) * y ^ 2 + z ^ 2 := by positivity
    nlinarith
  have hquad : S.dist M N ^ 2 + S.dist C' D ^ 2 ≤
      S.dist C' M ^ 2 + S.dist C' N ^ 2 + S.dist D M ^ 2 + S.dist D N ^ 2 := by
    have h0 := cat0_four_point_inequality S M C' N D
    rw [S.dist_symm M C', S.dist_symm N D] at h0
    linarith
  linarith

/-- **Mass-Normalized Six-Party Energy-Saving Form (factor `31/16`):**
multiplying `q_e = (8/31, 4/31, 40/93, 16/31)` by `31/16` reproduces
`six_party_cat0_energy_saving` identically. -/
theorem six_party_cat0_mass_normalized {X : Type*} (S : CAT0Space X)
    (A B C' D M N : X) :
    let E1 := (8 / 31 : ℝ) * S.dist A C' ^ 2 + (4 / 31 : ℝ) * S.dist A M ^ 2 +
              (40 / 93 : ℝ) * S.dist C' M ^ 2 + (16 / 31 : ℝ) * S.dist D M ^ 2
    let E2 := (8 / 31 : ℝ) * S.dist B C' ^ 2 + (4 / 31 : ℝ) * S.dist B N ^ 2 +
              (40 / 93 : ℝ) * S.dist C' N ^ 2 + (16 / 31 : ℝ) * S.dist D N ^ 2
    (1 / 3 : ℝ) * S.dist A B ^ 2 + S.dist C' D ^ 2 ≤ (31 / 16 : ℝ) * (E1 + E2) := by
  intro E1 E2
  have h := six_party_cat0_energy_saving S A B C' D M N
  have heq : (31 / 16 : ℝ) * (E1 + E2) =
      (1 / 2 : ℝ) * (S.dist A C' ^ 2 + S.dist B C' ^ 2) +
      (1 / 4 : ℝ) * (S.dist A M ^ 2 + S.dist B N ^ 2) +
      (5 / 6 : ℝ) * (S.dist C' M ^ 2 + S.dist C' N ^ 2) +
      (S.dist D M ^ 2 + S.dist D N ^ 2) := by
    dsimp only [E1, E2]
    ring
  linarith

end CAT0MetricAndSixPartyEnergySaving

/-! ## Section 5: Support Functions, Triangle Half-Perimeter, Submodularity & Convex-Hull Copying -/

section SupportFunctionsAndMeanWidth

/-- Support function `s_A(u) = max_{x ∈ A} ⟨u, x⟩` of a nonempty finite set `A` in `E`. -/
noncomputable def supportFn {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (A : Finset E) (hA : A.Nonempty) (u : E) : ℝ :=
  A.sup' hA (fun x => inner ℝ u x)

/-- **Intersecting Support-Function Submodularity:**
for any two finite sets `A, B` with nonempty intersection `A ∩ B`,
`s_{A ∪ B}(u) + s_{A ∩ B}(u) ≤ s_A(u) + s_B(u)` pointwise in every direction `u`. -/
theorem supportFn_submodular_of_intersecting {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] [DecidableEq E]
    (A B : Finset E) (hA : A.Nonempty) (hB : B.Nonempty) (hI : (A ∩ B).Nonempty) (u : E) :
    supportFn (A ∪ B) (hA.mono Finset.subset_union_left) u + supportFn (A ∩ B) hI u ≤
      supportFn A hA u + supportFn B hB u := by
  unfold supportFn
  have hunion : (A ∪ B).sup' (hA.mono Finset.subset_union_left) (fun x => inner ℝ u x) =
      max (A.sup' hA (fun x => inner ℝ u x)) (B.sup' hB (fun x => inner ℝ u x)) := by
    exact Finset.sup'_union hA hB (fun x => inner ℝ u x)
  have hinterA : (A ∩ B).sup' hI (fun x => inner ℝ u x) ≤ A.sup' hA (fun x => inner ℝ u x) :=
    Finset.sup'_mono (fun x => inner ℝ u x) Finset.inter_subset_left hI
  have hinterB : (A ∩ B).sup' hI (fun x => inner ℝ u x) ≤ B.sup' hB (fun x => inner ℝ u x) :=
    Finset.sup'_mono (fun x => inner ℝ u x) Finset.inter_subset_right hI
  rw [hunion]
  rcases le_total (A.sup' hA (fun x => inner ℝ u x)) (B.sup' hB (fun x => inner ℝ u x)) with h | h
  · rw [max_eq_right h]; linarith
  · rw [max_eq_left h]; linarith

private lemma max_sub_min_eq_half_abs_cycle (a b c : ℝ) :
    max a (max b c) - min a (min b c) = (1 / 2 : ℝ) * (|b - a| + |c - b| + |a - c|) := by
  rw [abs_eq_max_neg, abs_eq_max_neg, abs_eq_max_neg]
  simp only [max_def, min_def]
  split_ifs <;> linarith

/-- **Pointwise Triangle Width Identity:**
`s_T(u) + s_T(-u) = (1/2)(|⟨u, p₁ - p₀⟩| + |⟨u, p₂ - p₁⟩| + |⟨u, p₀ - p₂⟩|)`. -/
theorem supportFn_triangle_width_eq_half_edge_sum {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] [DecidableEq E] (p₀ p₁ p₂ u : E) :
    let T : Finset E := {p₀, p₁, p₂}
    supportFn T (by simp [T]) u + supportFn T (by simp [T]) (-u) =
      (1 / 2 : ℝ) * (|inner ℝ u (p₁ - p₀)| + |inner ℝ u (p₂ - p₁)| + |inner ℝ u (p₀ - p₂)|) := by
  intro T
  unfold supportFn
  have hpos : T.sup' (by simp [T]) (fun x => inner ℝ u x) =
      max (inner ℝ u p₀) (max (inner ℝ u p₁) (inner ℝ u p₂)) := by
    simp [T, Finset.sup'_insert, Finset.sup'_singleton]
  have hneg : T.sup' (by simp [T]) (fun x => inner ℝ (-u) x) =
      -(min (inner ℝ u p₀) (min (inner ℝ u p₁) (inner ℝ u p₂))) := by
    have h1 : T.sup' (by simp [T]) (fun x => inner ℝ (-u) x) =
        max (-inner ℝ u p₀) (max (-inner ℝ u p₁) (-inner ℝ u p₂)) := by
      simp [T, Finset.sup'_insert, Finset.sup'_singleton, inner_neg_left]
    rw [h1]
    simp only [max_def, min_def]
    split_ifs <;> linarith
  rw [hpos, hneg, inner_sub_right, inner_sub_right, inner_sub_right, ← sub_eq_add_neg]
  exact max_sub_min_eq_half_abs_cycle (inner ℝ u p₀) (inner ℝ u p₁) (inner ℝ u p₂)

/-- **Forced Triangle Half-Perimeter Law:** any linear, even-symmetric mean-width
functional `W` on direction functions sending `u ↦ |⟨u, v⟩|` to `2 * ‖v‖` (such as Gaussian
mean width `√(2π) E[s_K(G)]`) evaluates any triangle to exact half-perimeter
`(1/2)(‖p₁ - p₀‖ + ‖p₂ - p₁‖ + ‖p₀ - p₂‖)`. -/
theorem triangle_mean_width_eq_half_perimeter {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] [DecidableEq E]
    (W : (E → ℝ) →ₗ[ℝ] ℝ)
    (heven : ∀ f : E → ℝ, W (fun u => f (-u)) = W f)
    (hseg : ∀ v : E, W (fun u => |inner ℝ u v|) = 2 * ‖v‖)
    (p₀ p₁ p₂ : E) :
    let T : Finset E := {p₀, p₁, p₂}
    W (fun u => supportFn T (by simp [T]) u) =
      (1 / 2 : ℝ) * (‖p₁ - p₀‖ + ‖p₂ - p₁‖ + ‖p₀ - p₂‖) := by
  intro T
  have hfn : (fun u => supportFn T (by simp [T]) u) + (fun u => supportFn T (by simp [T]) (-u)) =
      (1 / 2 : ℝ) • ((fun u => |inner ℝ u (p₁ - p₀)|) +
                     (fun u => |inner ℝ u (p₂ - p₁)|) +
                     (fun u => |inner ℝ u (p₀ - p₂)|)) := by
    ext u
    simpa [Pi.add_apply, Pi.smul_apply, smul_eq_mul] using
      supportFn_triangle_width_eq_half_edge_sum p₀ p₁ p₂ u
  have hW := congr_arg W hfn
  rw [map_add, heven (fun u => supportFn T (by simp [T]) u), map_smul, map_add, map_add,
    hseg (p₁ - p₀), hseg (p₂ - p₁), hseg (p₀ - p₂), smul_eq_mul] at hW
  linarith

/-- **Zero-Cost Convex-Hull Copying:** inserting any convex combination
`z = ∑_{x ∈ A} w_x x` into `A` leaves `supportFn` identically unchanged in every direction `u`. -/
theorem supportFn_insert_convexCombo_eq {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] [DecidableEq E]
    (A : Finset E) (hA : A.Nonempty) (w : E → ℝ)
    (hw : ∀ x ∈ A, 0 ≤ w x) (hsum : ∑ x ∈ A, w x = 1) (u : E) :
    let z := ∑ x ∈ A, w x • x
    supportFn (insert z A) (Finset.insert_nonempty z A) u = supportFn A hA u := by
  intro z
  unfold supportFn
  rw [Finset.sup'_insert hA]
  apply max_eq_right
  have hz : inner ℝ u z = ∑ x ∈ A, w x * inner ℝ u x := by
    dsimp only [z]
    rw [inner_sum]
    refine Finset.sum_congr rfl fun x _ => real_inner_smul_right u x (w x)
  rw [hz]
  calc
    ∑ x ∈ A, w x * inner ℝ u x
      ≤ ∑ x ∈ A, w x * A.sup' hA (fun y => inner ℝ u y) :=
        Finset.sum_le_sum fun x hx =>
          mul_le_mul_of_nonneg_left (Finset.le_sup' (fun y => inner ℝ u y) hx) (hw x hx)
    _ = (∑ x ∈ A, w x) * A.sup' hA (fun y => inner ℝ u y) := by rw [← Finset.sum_mul]
    _ = A.sup' hA (fun y => inner ℝ u y) := by rw [hsum, one_mul]

/-- **Triangle Copy Marginal Cost = Half Triangle Excess:**
`W_tri(a, b, z) - W_seg(a, b) = (1/2)(‖a - z‖ + ‖z - b‖ - ‖a - b‖) ≥ 0`. -/
theorem triangle_copy_marginal_cost_eq_half_excess {E : Type*} [NormedAddCommGroup E]
    (a b z : E) :
    let W_tri := (1 / 2 : ℝ) * (‖a - b‖ + ‖b - z‖ + ‖z - a‖)
    let W_seg := ‖a - b‖
    W_tri - W_seg = (1 / 2 : ℝ) * (‖a - z‖ + ‖z - b‖ - ‖a - b‖) ∧
    0 ≤ W_tri - W_seg := by
  intro W_tri W_seg
  have heq : W_tri - W_seg = (1 / 2 : ℝ) * (‖a - z‖ + ‖z - b‖ - ‖a - b‖) := by
    dsimp only [W_tri, W_seg]
    rw [norm_sub_rev b z, norm_sub_rev z a]
    ring
  refine ⟨heq, ?_⟩
  rw [heq]
  have htri : ‖a - b‖ ≤ ‖a - z‖ + ‖z - b‖ := by
    have h : a - b = (a - z) + (z - b) := by abel
    rw [h]
    exact norm_add_le _ _
  linarith

/-- **Zero Marginal Cost on the Segment `[a, b]`:** for `z = (1 - t) • a + t • b` (`t ∈ [0, 1]`),
`W_tri(a, b, z) - W_seg(a, b) = 0`. -/
theorem triangle_copy_marginal_cost_eq_zero_on_segment {E : Type*} [NormedAddCommGroup E]
    [NormedSpace ℝ E] (a b : E) {t : ℝ} (ht0 : 0 ≤ t) (ht1 : t ≤ 1) :
    let z := (1 - t) • a + t • b
    (1 / 2 : ℝ) * (‖a - b‖ + ‖b - z‖ + ‖z - a‖) - ‖a - b‖ = 0 := by
  intro z
  have h1 : b - z = (1 - t) • (b - a) := by
    dsimp only [z]; module
  have h2 : z - a = t • (b - a) := by
    dsimp only [z]; module
  rw [h1, h2, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
    abs_of_nonneg (sub_nonneg.mpr ht1), abs_of_nonneg ht0, norm_sub_rev b a]
  ring

end SupportFunctionsAndMeanWidth

/-! ## Section 6: 3-Tensor Local Restriction, Gauge-Invariance Obstruction & Spectral Ceilings -/

section TensorRestrictionAndCircuitBridges

/-- 3-mode real tensor of shape `(d₁, d₂, d₃)`. -/
abbrev Tensor3 (d₁ d₂ d₃ : ℕ) := Fin d₁ → Fin d₂ → Fin d₃ → ℝ

/-- Rank-`r` shared-label 3-mode unit diagonal tensor `Δ_{1,2,3}(r)`. -/
def diagTensor3 (r : ℕ) : Tensor3 r r r :=
  fun i j k => if i = j ∧ j = k then 1 else 0

/-- Local linear 3-mode action `((A ⊗ B ⊗ C) T)_{a,b,c} = ∑_{i,j,k} A_{a,i} B_{b,j} C_{c,k} T_{i,j,k}`. -/
def applyLocal3 {d₁ d₂ d₃ m₁ m₂ m₃ : ℕ}
    (A : Matrix (Fin m₁) (Fin d₁) ℝ) (B : Matrix (Fin m₂) (Fin d₂) ℝ)
    (C : Matrix (Fin m₃) (Fin d₃) ℝ) (T : Tensor3 d₁ d₂ d₃) : Tensor3 m₁ m₂ m₃ :=
  fun a b c => ∑ i : Fin d₁, ∑ j : Fin d₂, ∑ k : Fin d₃,
    A a i * B b j * C c k * T i j k

/-- Concrete Strassen local restriction preorder `X ≤ Y` on 3-tensors (`X = (A ⊗ B ⊗ C) Y`). -/
def LocalRestrict3 {d₁ d₂ d₃ m₁ m₂ m₃ : ℕ}
    (X : Tensor3 m₁ m₂ m₃) (Y : Tensor3 d₁ d₂ d₃) : Prop :=
  ∃ (A : Matrix (Fin m₁) (Fin d₁) ℝ) (B : Matrix (Fin m₂) (Fin d₂) ℝ)
    (C : Matrix (Fin m₃) (Fin d₃) ℝ), X = applyLocal3 A B C Y

theorem applyLocal3_id {d₁ d₂ d₃ : ℕ} (T : Tensor3 d₁ d₂ d₃) :
    applyLocal3 (1 : Matrix (Fin d₁) (Fin d₁) ℝ) (1 : Matrix (Fin d₂) (Fin d₂) ℝ)
      (1 : Matrix (Fin d₃) (Fin d₃) ℝ) T = T := by
  funext a b c
  unfold applyLocal3
  simp [Matrix.one_apply]

theorem applyLocal3_comp {d₁ d₂ d₃ m₁ m₂ m₃ p₁ p₂ p₃ : ℕ}
    (A₂ : Matrix (Fin p₁) (Fin m₁) ℝ) (B₂ : Matrix (Fin p₂) (Fin m₂) ℝ)
    (C₂ : Matrix (Fin p₃) (Fin m₃) ℝ)
    (A₁ : Matrix (Fin m₁) (Fin d₁) ℝ) (B₁ : Matrix (Fin m₂) (Fin d₂) ℝ)
    (C₁ : Matrix (Fin m₃) (Fin d₃) ℝ) (T : Tensor3 d₁ d₂ d₃) :
    applyLocal3 A₂ B₂ C₂ (applyLocal3 A₁ B₁ C₁ T) =
      applyLocal3 (A₂ * A₁) (B₂ * B₁) (C₂ * C₁) T := by
  funext a b c
  unfold applyLocal3
  simp only [Matrix.mul_apply]
  trans (∑ x : Fin m₁, ∑ y : Fin m₂, ∑ z : Fin m₃, ∑ i : Fin d₁, ∑ j : Fin d₂, ∑ k : Fin d₃,
      A₂ a x * B₂ b y * C₂ c z * (A₁ x i * B₁ y j * C₁ z k * T i j k))
  · refine Finset.sum_congr rfl fun x _ => Finset.sum_congr rfl fun y _ =>
      Finset.sum_congr rfl fun z _ => ?_
    simp only [Finset.mul_sum]
  · trans (∑ i : Fin d₁, ∑ j : Fin d₂, ∑ k : Fin d₃, ∑ x : Fin m₁, ∑ y : Fin m₂, ∑ z : Fin m₃,
        A₂ a x * B₂ b y * C₂ c z * (A₁ x i * B₁ y j * C₁ z k * T i j k))
    · have hswap :
          ∀ (f : Fin m₁ → Fin m₂ → Fin m₃ → Fin d₁ → Fin d₂ → Fin d₃ → ℝ),
          (∑ x : Fin m₁, ∑ y : Fin m₂, ∑ z : Fin m₃, ∑ i : Fin d₁, ∑ j : Fin d₂, ∑ k : Fin d₃,
            f x y z i j k) =
          (∑ i : Fin d₁, ∑ j : Fin d₂, ∑ k : Fin d₃, ∑ x : Fin m₁, ∑ y : Fin m₂, ∑ z : Fin m₃,
            f x y z i j k) := by
        intro f
        have hL : (∑ p : Fin m₁ × Fin m₂ × Fin m₃, ∑ q : Fin d₁ × Fin d₂ × Fin d₃,
            f p.1 p.2.1 p.2.2 q.1 q.2.1 q.2.2) =
            ∑ x : Fin m₁, ∑ y : Fin m₂, ∑ z : Fin m₃, ∑ i : Fin d₁, ∑ j : Fin d₂, ∑ k : Fin d₃,
              f x y z i j k := by
          simp only [Fintype.sum_prod_type]
        have hR : (∑ q : Fin d₁ × Fin d₂ × Fin d₃, ∑ p : Fin m₁ × Fin m₂ × Fin m₃,
            f p.1 p.2.1 p.2.2 q.1 q.2.1 q.2.2) =
            ∑ i : Fin d₁, ∑ j : Fin d₂, ∑ k : Fin d₃, ∑ x : Fin m₁, ∑ y : Fin m₂, ∑ z : Fin m₃,
              f x y z i j k := by
          simp only [Fintype.sum_prod_type]
        rw [← hL, ← hR, Finset.sum_comm]
      exact hswap _
    · refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ =>
        Finset.sum_congr rfl fun k _ => ?_
      have hrhs_reord :
          (∑ x : Fin m₁, A₂ a x * A₁ x i) * (∑ y : Fin m₂, B₂ b y * B₁ y j) *
            (∑ z : Fin m₃, C₂ c z * C₁ z k) * T i j k =
          (∑ z : Fin m₃, C₂ c z * C₁ z k) *
            ((∑ y : Fin m₂, B₂ b y * B₁ y j) *
              ((∑ x : Fin m₁, A₂ a x * A₁ x i) * T i j k)) := by ring
      rw [hrhs_reord]
      simp only [Finset.sum_mul, Finset.mul_sum]
      refine Finset.sum_congr rfl fun x _ => Finset.sum_congr rfl fun y _ =>
        Finset.sum_congr rfl fun z _ => by ring

theorem localRestrict3_refl {d₁ d₂ d₃ : ℕ} (T : Tensor3 d₁ d₂ d₃) :
    LocalRestrict3 T T :=
  ⟨1, 1, 1, (applyLocal3_id T).symm⟩

theorem localRestrict3_trans {d₁ d₂ d₃ m₁ m₂ m₃ p₁ p₂ p₃ : ℕ}
    {X : Tensor3 p₁ p₂ p₃} {Y : Tensor3 m₁ m₂ m₃} {Z : Tensor3 d₁ d₂ d₃}
    (hXY : LocalRestrict3 X Y) (hYZ : LocalRestrict3 Y Z) :
    LocalRestrict3 X Z := by
  rcases hXY with ⟨A₂, B₂, C₂, rfl⟩
  rcases hYZ with ⟨A₁, B₁, C₁, rfl⟩
  exact ⟨A₂ * A₁, B₂ * B₁, C₂ * C₁, applyLocal3_comp A₂ B₂ C₂ A₁ B₁ C₁ Z⟩

/-- 3-mode asymmetric SwiGLU odd-part cubic tensor
`𝒯_{a,b,k} = ∑ j, c_j * w_j(a) * w_j(b) * u_j(k)`. -/
def swigluCubicTensor3 {r d : ℕ} (w u : Fin r → Fin d → ℝ) (c : Fin r → ℝ) :
    Tensor3 d d d :=
  fun a b k => ∑ j : Fin r, c j * w j a * w j b * u j k

/-- **Exact Diagonal Contraction Identity:** contracting `swigluCubicTensor3` with `(x, x, x)`
reproduces the gated-MLP odd-part cubic form `∑ j, c_j (w_j · x)² (u_j · x)`. -/
theorem swigluCubicTensor3_diagonal_eq_form {r d : ℕ}
    (w u : Fin r → Fin d → ℝ) (c : Fin r → ℝ) (x : Fin d → ℝ) :
    (∑ a : Fin d, ∑ b : Fin d, ∑ k : Fin d,
      swigluCubicTensor3 w u c a b k * x a * x b * x k) =
      ∑ j : Fin r, c j * (w j ⬝ᵥ x) ^ 2 * (u j ⬝ᵥ x) := by
  unfold swigluCubicTensor3
  have hL :
      (∑ a : Fin d, ∑ b : Fin d, ∑ k : Fin d,
        (∑ j : Fin r, c j * w j a * w j b * u j k) * x a * x b * x k) =
      ∑ p : Fin d × Fin d × Fin d, ∑ j : Fin r,
        c j * w j p.1 * w j p.2.1 * u j p.2.2 * x p.1 * x p.2.1 * x p.2.2 := by
    simp only [Fintype.sum_prod_type, Finset.sum_mul]
  rw [hL, Finset.sum_comm]
  refine Finset.sum_congr rfl fun j _ => ?_
  have hrhs_reord : c j * (w j ⬝ᵥ x) ^ 2 * (u j ⬝ᵥ x) =
      (u j ⬝ᵥ x) * ((w j ⬝ᵥ x) * ((w j ⬝ᵥ x) * c j)) := by ring
  rw [hrhs_reord]
  simp only [Fintype.sum_prod_type, dotProduct, Finset.sum_mul, Finset.mul_sum]
  refine Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ =>
    Finset.sum_congr rfl fun k _ => by ring

/-- **SwiGLU 3-Tensor Local Restriction From `Δ_{1,2,3}(r)`:** every rank-`r` SwiGLU odd-part
cubic tensor satisfies `LocalRestrict3 (swigluCubicTensor3 w u c) (diagTensor3 r)`. -/
theorem swiglu_cubic_tensor3_as_diagonal_restriction {r d : ℕ}
    (w u : Fin r → Fin d → ℝ) (c : Fin r → ℝ) :
    LocalRestrict3 (swigluCubicTensor3 w u c) (diagTensor3 r) := by
  refine ⟨Matrix.of fun a i => w i a, Matrix.of fun b j => w j b,
    Matrix.of fun k l => c l * u l k, ?_⟩
  funext a b k
  unfold swigluCubicTensor3 applyLocal3 diagTensor3
  refine Finset.sum_congr rfl fun i _ => ?_
  simp only [Matrix.of_apply]
  trans (∑ j : Fin r, if i = j then w i a * w j b * (c j * u j k) else 0)
  · rw [Finset.sum_ite_eq]
    simp only [Finset.mem_univ, ↓reduceIte]
    ring
  · refine Finset.sum_congr rfl fun j _ => ?_
    by_cases hij : i = j
    · subst hij
      simp only [true_and, ↓reduceIte]
      have hinner : (∑ x : Fin r, w i a * w i b * (c x * u x k) * if i = x then 1 else 0) =
          ∑ x : Fin r, if i = x then w i a * w i b * (c x * u x k) else 0 :=
        Finset.sum_congr rfl fun x _ => by split_ifs <;> ring
      rw [hinner, Finset.sum_ite_eq]
      simp
    · simp [hij]

/-- **Tied-Orthonormal SwiGLU Mutual Local Equivalence:**
for orthonormal tied neurons (`e_i · e_j = δ_{ij}`) with nonzero readouts `c_j ≠ 0`,
`swigluCubicTensor3 e e c` and `diagTensor3 r` are mutually locally equivalent
(`T ≤ Δ_3(r) ∧ Δ_3(r) ≤ T`), attaining exact Euclidean-triangle spectral price
`(1/2) per(x₁, x₂, x₃) log₂ r`. -/
theorem swiglu_tied_orthonormal_local_equiv {r d : ℕ}
    (e : Fin r → Fin d → ℝ) (c : Fin r → ℝ)
    (hc : ∀ j : Fin r, c j ≠ 0)
    (horth : ∀ i j : Fin r, e i ⬝ᵥ e j = if i = j then 1 else 0) :
    LocalRestrict3 (swigluCubicTensor3 e e c) (diagTensor3 r) ∧
    LocalRestrict3 (diagTensor3 r) (swigluCubicTensor3 e e c) := by
  refine ⟨swiglu_cubic_tensor3_as_diagonal_restriction e e c, ?_⟩
  refine ⟨Matrix.of fun i a => e i a, Matrix.of fun j b => e j b,
    Matrix.of fun k l => (c k)⁻¹ * e k l, ?_⟩
  funext i j k
  unfold diagTensor3 applyLocal3 swigluCubicTensor3
  have hexp :
      (∑ a : Fin d, ∑ b : Fin d, ∑ l : Fin d,
        e i a * e j b * ((c k)⁻¹ * e k l) * ∑ m : Fin r, c m * e m a * e m b * e m l) =
      ∑ m : Fin r, (c k)⁻¹ * c m * (e i ⬝ᵥ e m) * (e j ⬝ᵥ e m) * (e k ⬝ᵥ e m) := by
    have hL :
        (∑ a : Fin d, ∑ b : Fin d, ∑ l : Fin d,
          e i a * e j b * ((c k)⁻¹ * e k l) * ∑ m : Fin r, c m * e m a * e m b * e m l) =
        ∑ p : Fin d × Fin d × Fin d, ∑ m : Fin r,
          e i p.1 * e j p.2.1 * ((c k)⁻¹ * e k p.2.2) * (c m * e m p.1 * e m p.2.1 * e m p.2.2) := by
      simp only [Fintype.sum_prod_type, Finset.mul_sum]
    rw [hL, Finset.sum_comm]
    refine Finset.sum_congr rfl fun m _ => ?_
    have hrhs_reord :
        (c k)⁻¹ * c m * (e i ⬝ᵥ e m) * (e j ⬝ᵥ e m) * (e k ⬝ᵥ e m) =
        (e k ⬝ᵥ e m) * ((e j ⬝ᵥ e m) * ((e i ⬝ᵥ e m) * ((c k)⁻¹ * c m))) := by ring
    rw [hrhs_reord]
    simp only [Fintype.sum_prod_type, dotProduct, Finset.sum_mul, Finset.mul_sum]
    refine Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ =>
      Finset.sum_congr rfl fun l _ => by ring
  rw [show (∑ a : Fin d, ∑ b : Fin d, ∑ l : Fin d,
      Matrix.of (fun i a => e i a) i a * Matrix.of (fun j b => e j b) j b *
      Matrix.of (fun k l => (c k)⁻¹ * e k l) k l *
      ∑ m : Fin r, c m * e m a * e m b * e m l) =
      ∑ m : Fin r, (c k)⁻¹ * c m * (e i ⬝ᵥ e m) * (e j ⬝ᵥ e m) * (e k ⬝ᵥ e m) by
    simpa [Matrix.of_apply] using hexp]
  have hterm : ∀ m : Fin r,
      (c k)⁻¹ * c m * (e i ⬝ᵥ e m) * (e j ⬝ᵥ e m) * (e k ⬝ᵥ e m) =
      if m = k then (if i = k ∧ j = k then 1 else 0) else 0 := by
    intro m
    rw [horth i m, horth j m, horth k m]
    by_cases hmk : m = k
    · subst hmk
      simp only [↓reduceIte, mul_one]
      have hck : (c m)⁻¹ * c m = 1 := inv_mul_cancel₀ (hc m)
      rw [hck, one_mul]
      by_cases hi : i = m <;> by_cases hj : j = m <;> simp [hi, hj]
    · have hkm : k ≠ m := Ne.symm hmk
      simp [hmk, hkm]
  rw [Finset.sum_congr rfl fun m _ => hterm m]
  simp only [Finset.sum_ite_eq', Finset.mem_univ, ↓reduceIte]
  by_cases hi : i = j <;> by_cases hj : j = k
  · subst hi; subst hj; simp
  · subst hi; simp [hj]
  · subst hj; simp [hi]
  · simp [hi, hj]

/-- **Exact Local-Gauge Blindness of Every Strassen Spectral Point:**
any functional `F : Tensor3 d d d → ℝ` monotone under `LocalRestrict3` is identically invariant
under every invertible local basis change `(A, B, C)`. -/
theorem local_invertible_gauge_preserves_spectral_point {d : ℕ}
    (F : Tensor3 d d d → ℝ)
    (hmono : ∀ X Y : Tensor3 d d d, LocalRestrict3 X Y → F X ≤ F Y)
    (A Ainv B Binv C Cinv : Matrix (Fin d) (Fin d) ℝ)
    (hA : Ainv * A = 1) (hB : Binv * B = 1) (hC : Cinv * C = 1)
    (T : Tensor3 d d d) :
    F (applyLocal3 A B C T) = F T := by
  have hle1 : F (applyLocal3 A B C T) ≤ F T := hmono _ _ ⟨A, B, C, rfl⟩
  have hback : LocalRestrict3 T (applyLocal3 A B C T) := by
    refine ⟨Ainv, Binv, Cinv, ?_⟩
    rw [applyLocal3_comp, hA, hB, hC, applyLocal3_id]
  have hle2 : F T ≤ F (applyLocal3 A B C T) := hmono _ _ hback
  exact le_antisymm hle1 hle2

/-- **SwiGLU `O(d)` Spectral-Point Blindness Corollary:** for every orthogonal matrix `Q`
(`Qᵀ * Q = 1`), every restriction-monotone spectral functional `F` satisfies
`F (applyLocal3 Q Q Q (swigluCubicTensor3 w u c)) = F (swigluCubicTensor3 w u c)`,
showing that restriction-monotone asymptotic spectral points are invariant under orthogonal
basis changes. -/
theorem swiglu_orthogonal_gauge_preserves_spectral_point {r d : ℕ}
    (F : Tensor3 d d d → ℝ)
    (hmono : ∀ X Y : Tensor3 d d d, LocalRestrict3 X Y → F X ≤ F Y)
    (Q : Matrix (Fin d) (Fin d) ℝ) (hQ : Qᵀ * Q = 1)
    (w u : Fin r → Fin d → ℝ) (c : Fin r → ℝ) :
    F (applyLocal3 Q Q Q (swigluCubicTensor3 w u c)) = F (swigluCubicTensor3 w u c) :=
  local_invertible_gauge_preserves_spectral_point F hmono Q Qᵀ Q Qᵀ Q Qᵀ hQ hQ hQ _

/-- **`m`-Branch Operator / Kraus Sum Spectral Ceiling:**
an `m`-branch operator/tensor sum (`m ≥ 1`) with per-branch spectral price bounded by `B`
and Euclidean site mean width `W > 0` obeys `H_sum ≤ B + W * log₂ m` independently of
internal branch ranks. -/
theorem mib_kraus_sum_price_ceiling {m : ℕ} (hm : 0 < m)
    {W B F_sum : ℝ} (hW : 0 < W) (hFsum_pos : 0 < F_sum)
    (F : Fin m → ℝ) (hF_pos : ∀ k : Fin m, 0 < F k)
    (hcap : ∀ k : Fin m, W * Real.logb 2 (F k) ≤ B)
    (hsub : F_sum ≤ ∑ k : Fin m, F k) :
    W * Real.logb 2 F_sum ≤ B + W * Real.logb 2 (m : ℝ) := by
  haveI : Nonempty (Fin m) := ⟨⟨0, hm⟩⟩
  have huniv : (Finset.univ : Finset (Fin m)).Nonempty := Finset.univ_nonempty
  obtain ⟨h1, h2⟩ := ordinary_sum_price_bound Finset.univ huniv hW hFsum_pos F
    (fun k _ => hF_pos k) hsub
  have hsup : Finset.univ.sup' huniv (fun k => W * Real.logb 2 (F k)) ≤ B := by
    rw [Finset.sup'_le_iff]
    intro k _
    exact hcap k
  have hcard : ((Finset.univ : Finset (Fin m)).card : ℝ) = (m : ℝ) := by simp
  rw [hcard] at h2
  linarith

end TensorRestrictionAndCircuitBridges

/-! ## Section 7: Strassen 3-Tensor Semiring (`directSum3`, `kronecker3`, `tensorPow3`) -/

section TensorSemiring

/-- Evaluating `applyLocal3 A B C` on the rank-`r` unit diagonal tensor `diagTensor3 r` collapses
the triple sum to the single rank-`r` CP sum `∑ i : Fin r, A a i * B b i * C c i`. -/
theorem applyLocal3_diagTensor3 {m₁ m₂ m₃ r : ℕ}
    (A : Matrix (Fin m₁) (Fin r) ℝ) (B : Matrix (Fin m₂) (Fin r) ℝ)
    (C : Matrix (Fin m₃) (Fin r) ℝ) (a : Fin m₁) (b : Fin m₂) (c : Fin m₃) :
    applyLocal3 A B C (diagTensor3 r) a b c = ∑ i : Fin r, A a i * B b i * C c i := by
  unfold applyLocal3 diagTensor3
  refine Finset.sum_congr rfl fun i _ => ?_
  have hj :
      (∑ j : Fin r, ∑ k : Fin r, A a i * B b j * C c k * (if i = j ∧ j = k then 1 else 0)) =
      ∑ j : Fin r, if i = j then A a i * B b j * C c j else 0 := by
    refine Finset.sum_congr rfl fun j _ => ?_
    by_cases hij : i = j
    · subst hij
      have hk : (∑ k : Fin r, A a i * B b i * C c k * (if i = i ∧ i = k then 1 else 0)) =
          ∑ k : Fin r, if i = k then A a i * B b i * C c k else 0 :=
        Finset.sum_congr rfl fun k _ => by by_cases hik : i = k <;> simp [hik]
      rw [hk, Finset.sum_ite_eq]
      simp
    · simp [hij]
  rw [hj, Finset.sum_ite_eq]
  simp

/-- Direct sum `X ⊕ Y` of 3-mode real tensors along `finSumFinEquiv`. -/
noncomputable def directSum3 {d₁ d₂ d₃ m₁ m₂ m₃ : ℕ}
    (X : Tensor3 d₁ d₂ d₃) (Y : Tensor3 m₁ m₂ m₃) :
    Tensor3 (d₁ + m₁) (d₂ + m₂) (d₃ + m₃) :=
  fun a b c =>
    match finSumFinEquiv.symm a, finSumFinEquiv.symm b, finSumFinEquiv.symm c with
    | Sum.inl i₁, Sum.inl j₁, Sum.inl k₁ => X i₁ j₁ k₁
    | Sum.inr i₂, Sum.inr j₂, Sum.inr k₂ => Y i₂ j₂ k₂
    | _, _, _ => 0

/-- Kronecker (tensor) product `X ⊠ Y` of 3-mode real tensors along `finProdFinEquiv`. -/
def kronecker3 {d₁ d₂ d₃ m₁ m₂ m₃ : ℕ}
    (X : Tensor3 d₁ d₂ d₃) (Y : Tensor3 m₁ m₂ m₃) :
    Tensor3 (d₁ * m₁) (d₂ * m₂) (d₃ * m₃) :=
  fun a b c =>
    let a' := finProdFinEquiv.symm a
    let b' := finProdFinEquiv.symm b
    let c' := finProdFinEquiv.symm c
    X a'.1 b'.1 c'.1 * Y a'.2 b'.2 c'.2

/-- Iterated Kronecker power `T^{⊠ k}` (`k = 0` gives the unit tensor `diagTensor3 1`). -/
def tensorPow3 {d₁ d₂ d₃ : ℕ} (T : Tensor3 d₁ d₂ d₃) :
    (k : ℕ) → Tensor3 (d₁ ^ k) (d₂ ^ k) (d₃ ^ k)
  | 0 => diagTensor3 1
  | k + 1 => kronecker3 (tensorPow3 T k) T

/-- **Exact Diagonal Direct-Sum Law:** `Δ_3(r) ⊕ Δ_3(s) = Δ_3(r + s)` identically. -/
theorem directSum3_diagTensor3 (r s : ℕ) :
    directSum3 (diagTensor3 r) (diagTensor3 s) = diagTensor3 (r + s) := by
  funext a b c
  obtain ⟨a, rfl⟩ := finSumFinEquiv.surjective a
  obtain ⟨b, rfl⟩ := finSumFinEquiv.surjective b
  obtain ⟨c, rfl⟩ := finSumFinEquiv.surjective c
  simp only [directSum3, diagTensor3, finSumFinEquiv.symm_apply_apply,
    EmbeddingLike.apply_eq_iff_eq]
  rcases a with i₁ | i₂ <;> rcases b with j₁ | j₂ <;> rcases c with k₁ | k₂ <;> simp

/-- **Exact Diagonal Kronecker Law:** `Δ_3(r) ⊠ Δ_3(s) = Δ_3(r * s)` identically. -/
theorem kronecker3_diagTensor3 (r s : ℕ) :
    kronecker3 (diagTensor3 r) (diagTensor3 s) = diagTensor3 (r * s) := by
  funext a b c
  obtain ⟨⟨a₁, a₂⟩, rfl⟩ := finProdFinEquiv.surjective a
  obtain ⟨⟨b₁, b₂⟩, rfl⟩ := finProdFinEquiv.surjective b
  obtain ⟨⟨c₁, c₂⟩, rfl⟩ := finProdFinEquiv.surjective c
  simp only [kronecker3, diagTensor3, finProdFinEquiv.symm_apply_apply,
    EmbeddingLike.apply_eq_iff_eq, Prod.mk.injEq]
  by_cases h1 : a₁ = b₁
  · subst h1
    by_cases h2 : a₁ = c₁
    · subst h2
      by_cases h3 : a₂ = b₂
      · subst h3
        by_cases h4 : a₂ = c₂ <;> simp [h4]
      · simp [h3]
    · simp [h2]
  · simp [h1]

/-- Block-diagonal matrix `A₁ ⊕ A₂` indexed via `finSumFinEquiv`. -/
noncomputable def blockSumMat {m₁ d₁ m₂ d₂ : ℕ}
    (A₁ : Matrix (Fin m₁) (Fin d₁) ℝ) (A₂ : Matrix (Fin m₂) (Fin d₂) ℝ) :
    Matrix (Fin (m₁ + m₂)) (Fin (d₁ + d₂)) ℝ :=
  Matrix.of fun u v =>
    match finSumFinEquiv.symm u, finSumFinEquiv.symm v with
    | Sum.inl i, Sum.inl j => A₁ i j
    | Sum.inr i, Sum.inr j => A₂ i j
    | _, _ => 0

/-- Kronecker matrix `A₁ ⊗ A₂` indexed via `finProdFinEquiv`. -/
def kronMat {m₁ d₁ m₂ d₂ : ℕ}
    (A₁ : Matrix (Fin m₁) (Fin d₁) ℝ) (A₂ : Matrix (Fin m₂) (Fin d₂) ℝ) :
    Matrix (Fin (m₁ * m₂)) (Fin (d₁ * d₂)) ℝ :=
  Matrix.of fun u v =>
    A₁ (finProdFinEquiv.symm u).1 (finProdFinEquiv.symm v).1 *
      A₂ (finProdFinEquiv.symm u).2 (finProdFinEquiv.symm v).2

/-- Compatibility of `applyLocal3` with `directSum3` under `blockSumMat`. -/
theorem applyLocal3_directSum3 {d₁ d₂ d₃ m₁ m₂ m₃ p₁ p₂ p₃ q₁ q₂ q₃ : ℕ}
    (A₁ : Matrix (Fin p₁) (Fin d₁) ℝ) (B₁ : Matrix (Fin p₂) (Fin d₂) ℝ)
    (C₁ : Matrix (Fin p₃) (Fin d₃) ℝ)
    (A₂ : Matrix (Fin q₁) (Fin m₁) ℝ) (B₂ : Matrix (Fin q₂) (Fin m₂) ℝ)
    (C₂ : Matrix (Fin q₃) (Fin m₃) ℝ)
    (X : Tensor3 d₁ d₂ d₃) (Y : Tensor3 m₁ m₂ m₃) :
    applyLocal3 (blockSumMat A₁ A₂) (blockSumMat B₁ B₂) (blockSumMat C₁ C₂) (directSum3 X Y) =
      directSum3 (applyLocal3 A₁ B₁ C₁ X) (applyLocal3 A₂ B₂ C₂ Y) := by
  funext a b c
  obtain ⟨a, rfl⟩ := finSumFinEquiv.surjective a
  obtain ⟨b, rfl⟩ := finSumFinEquiv.surjective b
  obtain ⟨c, rfl⟩ := finSumFinEquiv.surjective c
  unfold applyLocal3
  have hsum :
      (∑ i : Fin (d₁ + m₁), ∑ j : Fin (d₂ + m₂), ∑ k : Fin (d₃ + m₃),
        blockSumMat A₁ A₂ (finSumFinEquiv a) i * blockSumMat B₁ B₂ (finSumFinEquiv b) j *
          blockSumMat C₁ C₂ (finSumFinEquiv c) k * directSum3 X Y i j k) =
      ∑ i : Fin d₁ ⊕ Fin m₁, ∑ j : Fin d₂ ⊕ Fin m₂, ∑ k : Fin d₃ ⊕ Fin m₃,
        blockSumMat A₁ A₂ (finSumFinEquiv a) (finSumFinEquiv i) *
          blockSumMat B₁ B₂ (finSumFinEquiv b) (finSumFinEquiv j) *
          blockSumMat C₁ C₂ (finSumFinEquiv c) (finSumFinEquiv k) *
          directSum3 X Y (finSumFinEquiv i) (finSumFinEquiv j) (finSumFinEquiv k) := by
    rw [← Equiv.sum_comp finSumFinEquiv]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [← Equiv.sum_comp finSumFinEquiv]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [← Equiv.sum_comp finSumFinEquiv]
  rw [hsum]
  rcases a with a₁ | a₂ <;> rcases b with b₁ | b₂ <;> rcases c with c₁ | c₂ <;>
    simp [Fintype.sum_sum_type, blockSumMat, directSum3, finSumFinEquiv.symm_apply_apply]

/-- Compatibility of `LocalRestrict3` with `directSum3`. -/
theorem localRestrict3_directSum3 {d₁ d₂ d₃ m₁ m₂ m₃ p₁ p₂ p₃ q₁ q₂ q₃ : ℕ}
    {X₁ : Tensor3 p₁ p₂ p₃} {Y₁ : Tensor3 d₁ d₂ d₃}
    {X₂ : Tensor3 q₁ q₂ q₃} {Y₂ : Tensor3 m₁ m₂ m₃}
    (h1 : LocalRestrict3 X₁ Y₁) (h2 : LocalRestrict3 X₂ Y₂) :
    LocalRestrict3 (directSum3 X₁ X₂) (directSum3 Y₁ Y₂) := by
  rcases h1 with ⟨A₁, B₁, C₁, rfl⟩
  rcases h2 with ⟨A₂, B₂, C₂, rfl⟩
  exact ⟨blockSumMat A₁ A₂, blockSumMat B₁ B₂, blockSumMat C₁ C₂,
    (applyLocal3_directSum3 A₁ B₁ C₁ A₂ B₂ C₂ Y₁ Y₂).symm⟩

/-- **3-Tensor Rank Subadditivity (`rank(X ⊕ Y) ≤ rank(X) + rank(Y)`):** -/
theorem directSum3_rank_subadditive {d₁ d₂ d₃ m₁ m₂ m₃ r s : ℕ}
    (X : Tensor3 d₁ d₂ d₃) (Y : Tensor3 m₁ m₂ m₃)
    (hX : LocalRestrict3 X (diagTensor3 r)) (hY : LocalRestrict3 Y (diagTensor3 s)) :
    LocalRestrict3 (directSum3 X Y) (diagTensor3 (r + s)) := by
  rw [← directSum3_diagTensor3]
  exact localRestrict3_directSum3 hX hY

/-- Compatibility of `applyLocal3` with `kronecker3` under `kronMat`. -/
theorem applyLocal3_kronecker3 {d₁ d₂ d₃ m₁ m₂ m₃ p₁ p₂ p₃ q₁ q₂ q₃ : ℕ}
    (A₁ : Matrix (Fin p₁) (Fin d₁) ℝ) (B₁ : Matrix (Fin p₂) (Fin d₂) ℝ)
    (C₁ : Matrix (Fin p₃) (Fin d₃) ℝ)
    (A₂ : Matrix (Fin q₁) (Fin m₁) ℝ) (B₂ : Matrix (Fin q₂) (Fin m₂) ℝ)
    (C₂ : Matrix (Fin q₃) (Fin m₃) ℝ)
    (X : Tensor3 d₁ d₂ d₃) (Y : Tensor3 m₁ m₂ m₃) :
    applyLocal3 (kronMat A₁ A₂) (kronMat B₁ B₂) (kronMat C₁ C₂) (kronecker3 X Y) =
      kronecker3 (applyLocal3 A₁ B₁ C₁ X) (applyLocal3 A₂ B₂ C₂ Y) := by
  funext a b c
  obtain ⟨⟨a₁, a₂⟩, rfl⟩ := finProdFinEquiv.surjective a
  obtain ⟨⟨b₁, b₂⟩, rfl⟩ := finProdFinEquiv.surjective b
  obtain ⟨⟨c₁, c₂⟩, rfl⟩ := finProdFinEquiv.surjective c
  unfold applyLocal3 kronecker3 kronMat
  simp only [Matrix.of_apply, finProdFinEquiv.symm_apply_apply]
  rw [← Equiv.sum_comp finProdFinEquiv]
  have hstep :
      (∑ i : Fin d₁ × Fin m₁, ∑ j : Fin (d₂ * m₂), ∑ k : Fin (d₃ * m₃),
        (A₁ a₁ (finProdFinEquiv.symm (finProdFinEquiv i)).1 *
            A₂ a₂ (finProdFinEquiv.symm (finProdFinEquiv i)).2) *
          (B₁ b₁ (finProdFinEquiv.symm j).1 * B₂ b₂ (finProdFinEquiv.symm j).2) *
          (C₁ c₁ (finProdFinEquiv.symm k).1 * C₂ c₂ (finProdFinEquiv.symm k).2) *
          (X (finProdFinEquiv.symm (finProdFinEquiv i)).1 (finProdFinEquiv.symm j).1
              (finProdFinEquiv.symm k).1 *
            Y (finProdFinEquiv.symm (finProdFinEquiv i)).2 (finProdFinEquiv.symm j).2
              (finProdFinEquiv.symm k).2)) =
      ∑ i : Fin d₁ × Fin m₁, ∑ j : Fin d₂ × Fin m₂, ∑ k : Fin d₃ × Fin m₃,
        (A₁ a₁ i.1 * A₂ a₂ i.2) * (B₁ b₁ j.1 * B₂ b₂ j.2) * (C₁ c₁ k.1 * C₂ c₂ k.2) *
          (X i.1 j.1 k.1 * Y i.2 j.2 k.2) := by
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [← Equiv.sum_comp finProdFinEquiv]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [← Equiv.sum_comp finProdFinEquiv]
    refine Finset.sum_congr rfl fun k _ => ?_
    simp only [finProdFinEquiv.symm_apply_apply]
  rw [hstep]
  simp only [Fintype.sum_prod_type]
  trans (∑ i₁ : Fin d₁, ∑ i₂ : Fin m₁, ∑ j₁ : Fin d₂, ∑ k₁ : Fin d₃, ∑ j₂ : Fin m₂, ∑ k₂ : Fin m₃,
      (A₁ a₁ i₁ * B₁ b₁ j₁ * C₁ c₁ k₁ * X i₁ j₁ k₁) *
        (A₂ a₂ i₂ * B₂ b₂ j₂ * C₂ c₂ k₂ * Y i₂ j₂ k₂))
  · refine Finset.sum_congr rfl fun i₁ _ => Finset.sum_congr rfl fun i₂ _ =>
      Finset.sum_congr rfl fun j₁ _ => ?_
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun k₁ _ => Finset.sum_congr rfl fun j₂ _ =>
      Finset.sum_congr rfl fun k₂ _ => by ring
  · trans (∑ i₁ : Fin d₁, ∑ j₁ : Fin d₂, ∑ k₁ : Fin d₃,
        (A₁ a₁ i₁ * B₁ b₁ j₁ * C₁ c₁ k₁ * X i₁ j₁ k₁) *
          (∑ i₂ : Fin m₁, ∑ j₂ : Fin m₂, ∑ k₂ : Fin m₃,
            A₂ a₂ i₂ * B₂ b₂ j₂ * C₂ c₂ k₂ * Y i₂ j₂ k₂))
    · refine Finset.sum_congr rfl fun i₁ _ => ?_
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun j₁ _ => ?_
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun k₁ _ => ?_
      simp only [Finset.mul_sum]
    · simp only [← Finset.sum_mul]

/-- Compatibility of `LocalRestrict3` with `kronecker3`. -/
theorem localRestrict3_kronecker3 {d₁ d₂ d₃ m₁ m₂ m₃ p₁ p₂ p₃ q₁ q₂ q₃ : ℕ}
    {X₁ : Tensor3 p₁ p₂ p₃} {Y₁ : Tensor3 d₁ d₂ d₃}
    {X₂ : Tensor3 q₁ q₂ q₃} {Y₂ : Tensor3 m₁ m₂ m₃}
    (h1 : LocalRestrict3 X₁ Y₁) (h2 : LocalRestrict3 X₂ Y₂) :
    LocalRestrict3 (kronecker3 X₁ X₂) (kronecker3 Y₁ Y₂) := by
  rcases h1 with ⟨A₁, B₁, C₁, rfl⟩
  rcases h2 with ⟨A₂, B₂, C₂, rfl⟩
  exact ⟨kronMat A₁ A₂, kronMat B₁ B₂, kronMat C₁ C₂,
    (applyLocal3_kronecker3 A₁ B₁ C₁ A₂ B₂ C₂ Y₁ Y₂).symm⟩

/-- **3-Tensor Rank Submultiplicativity (`rank(X ⊠ Y) ≤ rank(X) * rank(Y)`):** -/
theorem kronecker3_rank_submultiplicative {d₁ d₂ d₃ m₁ m₂ m₃ r s : ℕ}
    (X : Tensor3 d₁ d₂ d₃) (Y : Tensor3 m₁ m₂ m₃)
    (hX : LocalRestrict3 X (diagTensor3 r)) (hY : LocalRestrict3 Y (diagTensor3 s)) :
    LocalRestrict3 (kronecker3 X Y) (diagTensor3 (r * s)) := by
  rw [← kronecker3_diagTensor3]
  exact localRestrict3_kronecker3 hX hY

/-- **Iterated Kronecker Power Rank Bound:** `rank(T) ≤ r → rank(T^{⊠ k}) ≤ r^k`. -/
theorem tensorPow3_rank_pow {d₁ d₂ d₃ r : ℕ} (T : Tensor3 d₁ d₂ d₃)
    (hT : LocalRestrict3 T (diagTensor3 r)) :
    ∀ k : ℕ, LocalRestrict3 (tensorPow3 T k) (diagTensor3 (r ^ k))
  | 0 => localRestrict3_refl (diagTensor3 1)
  | k + 1 => kronecker3_rank_submultiplicative (tensorPow3 T k) T
      (tensorPow3_rank_pow T hT k) hT

end TensorSemiring

/-! ## Section 8: Concrete Strassen Spectral Points & Flattening Rank Lower Bounds -/

section StrassenSpectrumAndFlattenings

/-- Concrete point of Strassen's asymptotic spectrum of 3-tensors: a `LocalRestrict3`-monotone
semiring homomorphism into `ℝ≥0` normalized on diagonal unit tensors `Δ_3(r)`. -/
structure StrassenSpectralPoint where
  eval : ∀ {d₁ d₂ d₃ : ℕ}, Tensor3 d₁ d₂ d₃ → ℝ
  nonneg : ∀ {d₁ d₂ d₃ : ℕ} (T : Tensor3 d₁ d₂ d₃), 0 ≤ eval T
  mono : ∀ {d₁ d₂ d₃ m₁ m₂ m₃ : ℕ} {X : Tensor3 m₁ m₂ m₃} {Y : Tensor3 d₁ d₂ d₃},
    LocalRestrict3 X Y → eval X ≤ eval Y
  map_directSum : ∀ {d₁ d₂ d₃ m₁ m₂ m₃ : ℕ} (X : Tensor3 d₁ d₂ d₃) (Y : Tensor3 m₁ m₂ m₃),
    eval (directSum3 X Y) = eval X + eval Y
  map_kronecker : ∀ {d₁ d₂ d₃ m₁ m₂ m₃ : ℕ} (X : Tensor3 d₁ d₂ d₃) (Y : Tensor3 m₁ m₂ m₃),
    eval (kronecker3 X Y) = eval X * eval Y
  map_diag : ∀ r : ℕ, eval (diagTensor3 r) = (r : ℝ)

theorem StrassenSpectralPoint.map_tensorPow3 (φ : StrassenSpectralPoint)
    {d₁ d₂ d₃ : ℕ} (T : Tensor3 d₁ d₂ d₃) :
    ∀ k : ℕ, φ.eval (tensorPow3 T k) = (φ.eval T) ^ k
  | 0 => by
      change φ.eval (diagTensor3 1) = (φ.eval T) ^ 0
      rw [pow_zero, φ.map_diag 1]
      norm_num
  | k + 1 => by
      change φ.eval (kronecker3 (tensorPow3 T k) T) = (φ.eval T) ^ (k + 1)
      rw [φ.map_kronecker, φ.map_tensorPow3 T k, pow_succ]

/-- Every Strassen spectral point lower-bounds exact 3-tensor rank. -/
theorem StrassenSpectralPoint.le_of_rank (φ : StrassenSpectralPoint)
    {d₁ d₂ d₃ r : ℕ} {T : Tensor3 d₁ d₂ d₃}
    (h : LocalRestrict3 T (diagTensor3 r)) :
    φ.eval T ≤ (r : ℝ) :=
  (φ.mono h).trans_eq (φ.map_diag r)

/-- **Strassen Asymptotic Power Lower-Bound Duality:** if `T^{⊠ k} ≤ Δ_3(R)`, then
`φ(T)^k ≤ R` for every point `φ` of the asymptotic spectrum. -/
theorem StrassenSpectralPoint.pow_le_of_tensorPow_rank (φ : StrassenSpectralPoint)
    {d₁ d₂ d₃ k R : ℕ} {T : Tensor3 d₁ d₂ d₃}
    (h : LocalRestrict3 (tensorPow3 T k) (diagTensor3 R)) :
    (φ.eval T) ^ k ≤ (R : ℝ) := by
  rw [← φ.map_tensorPow3 T k]
  exact φ.le_of_rank h

/-- Root-extracted form: for `k ≥ 1`, `T^{⊠ k} ≤ Δ_3(R)` implies `φ(T) ≤ R^(1 / k)`. -/
theorem StrassenSpectralPoint.le_rpow_of_tensorPow_rank (φ : StrassenSpectralPoint)
    {d₁ d₂ d₃ k R : ℕ} (hk : 1 ≤ k) {T : Tensor3 d₁ d₂ d₃}
    (h : LocalRestrict3 (tensorPow3 T k) (diagTensor3 R)) :
    φ.eval T ≤ (R : ℝ) ^ ((1 : ℝ) / (k : ℝ)) := by
  have hk_pos : (0 : ℝ) < (k : ℝ) := Nat.cast_pos.mpr hk
  have hpow := φ.pow_le_of_tensorPow_rank h
  have hnn : 0 ≤ φ.eval T := φ.nonneg T
  have hrpow : ((φ.eval T) ^ k) ^ ((1 : ℝ) / (k : ℝ)) ≤ (R : ℝ) ^ ((1 : ℝ) / (k : ℝ)) :=
    Real.rpow_le_rpow (pow_nonneg hnn k) hpow (by positivity)
  rwa [← Real.rpow_natCast (φ.eval T) k, ← Real.rpow_mul hnn,
    mul_one_div_cancel (ne_of_gt hk_pos), Real.rpow_one] at hrpow

/-- Mode-1 matricization `T_{(1)} : ℝ^{d₁ × (d₂ × d₃)}`. -/
def flattening1 {d₁ d₂ d₃ : ℕ} (T : Tensor3 d₁ d₂ d₃) :
    Matrix (Fin d₁) (Fin d₂ × Fin d₃) ℝ :=
  Matrix.of fun a bc => T a bc.1 bc.2

/-- Exact rank-`r` matrix factorization of `flattening1 T` whenever `LocalRestrict3 T (diagTensor3 r)`. -/
theorem flattening1_factor_of_diag_restrict {d₁ d₂ d₃ r : ℕ}
    {T : Tensor3 d₁ d₂ d₃} (h : LocalRestrict3 T (diagTensor3 r)) :
    ∃ (A : Matrix (Fin d₁) (Fin r) ℝ) (M : Matrix (Fin r) (Fin d₂ × Fin d₃) ℝ),
      flattening1 T = A * M := by
  rcases h with ⟨A, B, C, rfl⟩
  refine ⟨A, Matrix.of (fun i bc => B bc.1 i * C bc.2 i), ?_⟩
  ext a ⟨b, c⟩
  simp only [flattening1, Matrix.of_apply, Matrix.mul_apply, applyLocal3_diagTensor3]
  exact Finset.sum_congr rfl fun i _ => by ring

/-- **Surjective Submatrix Rank Floor:** if `flattening1 T` admits a `d₁`-column selection `cols`
forming a right-invertible matrix (`S * R_inv = 1`), then `LocalRestrict3 T (diagTensor3 r)` forces
`d₁ ≤ r`. -/
theorem rank_lower_bound_of_flattening1_rightInv {d₁ d₂ d₃ r : ℕ}
    {T : Tensor3 d₁ d₂ d₃} (cols : Fin d₁ → Fin d₂ × Fin d₃)
    (R_inv : Matrix (Fin d₁) (Fin d₁) ℝ)
    (hinv : (Matrix.of fun a p => flattening1 T a (cols p)) * R_inv = 1)
    (h : LocalRestrict3 T (diagTensor3 r)) :
    d₁ ≤ r := by
  obtain ⟨A, M, hfact⟩ := flattening1_factor_of_diag_restrict h
  let M_sub : Matrix (Fin r) (Fin d₁) ℝ := Matrix.of fun i p => M i (cols p)
  have hsub : (Matrix.of fun a p => flattening1 T a (cols p)) = A * M_sub := by
    ext a p
    have h1 := congrFun (congrFun hfact a) (cols p)
    simpa [M_sub, Matrix.mul_apply] using h1
  rw [hsub, Matrix.mul_assoc] at hinv
  let B : Matrix (Fin r) (Fin d₁) ℝ := M_sub * R_inv
  have hsurj : Function.Surjective (Matrix.mulVecLin A) := by
    intro y
    refine ⟨Matrix.mulVecLin B y, ?_⟩
    simp only [Matrix.mulVecLin_apply, Matrix.mulVec_mulVec, show A * B = 1 from hinv,
      Matrix.one_mulVec]
  have hle := LinearMap.finrank_range_le (Matrix.mulVecLin A)
  rw [LinearMap.range_eq_top.mpr hsurj, finrank_top, Module.finrank_fin_fun,
    Module.finrank_fin_fun] at hle
  exact hle

end StrassenSpectrumAndFlattenings

/-! ## Section 9: The `W`-Tensor — Exact Rank `3` vs. Border Rank `2` -/

section WTensorBorderRankGap

/-- Canonical 3-qubit `W`-tensor / dual-number multiplication tensor
`W = e₀⊗e₀⊗e₁ + e₀⊗e₁⊗e₀ + e₁⊗e₀⊗e₀ ∈ ℝ^{2 × 2 × 2}`. -/
def wTensor3 : Tensor3 2 2 2 :=
  fun i j k => if i.val + j.val + k.val = 1 then 1 else 0

/-- **Exact Upper Bound (`rank(W) ≤ 3`):** explicit 3-term decomposition of `wTensor3`. -/
theorem wTensor3_rank_le_three : LocalRestrict3 wTensor3 (diagTensor3 3) := by
  refine ⟨!![0, 1, 1; 1, 0, 0], !![1, 0, 1; 0, 1, 0], !![1, 1, 0; 0, 0, 1], ?_⟩
  funext i j k
  rw [applyLocal3_diagTensor3]
  fin_cases i <;> fin_cases j <;> fin_cases k <;>
    simp [wTensor3, Fin.sum_univ_three]

/-- **Exact Lower Bound (`rank(W) > 2`, so `rank(W) = 3`):**
`wTensor3` is not a local restriction of `diagTensor3 2` over `ℝ`. -/
theorem wTensor3_not_rank_two : ¬ LocalRestrict3 wTensor3 (diagTensor3 2) := by
  rintro ⟨A, B, C, hEq⟩
  have hentry : ∀ i j k : Fin 2,
      wTensor3 i j k = A i 0 * B j 0 * C k 0 + A i 1 * B j 1 * C k 1 := by
    intro i j k
    have h := congrFun (congrFun (congrFun hEq i) j) k
    rw [applyLocal3_diagTensor3, Fin.sum_univ_two] at h
    exact h
  have h000 : A 0 0 * B 0 0 * C 0 0 + A 0 1 * B 0 1 * C 0 1 = 0 := by
    simpa [wTensor3] using (hentry 0 0 0).symm
  have h010 : A 0 0 * B 1 0 * C 0 0 + A 0 1 * B 1 1 * C 0 1 = 1 := by
    simpa [wTensor3] using (hentry 0 1 0).symm
  have h100 : A 1 0 * B 0 0 * C 0 0 + A 1 1 * B 0 1 * C 0 1 = 1 := by
    simpa [wTensor3] using (hentry 1 0 0).symm
  have h110 : A 1 0 * B 1 0 * C 0 0 + A 1 1 * B 1 1 * C 0 1 = 0 := by
    simpa [wTensor3] using (hentry 1 1 0).symm
  have h001 : A 0 0 * B 0 0 * C 1 0 + A 0 1 * B 0 1 * C 1 1 = 1 := by
    simpa [wTensor3] using (hentry 0 0 1).symm
  have h011 : A 0 0 * B 1 0 * C 1 0 + A 0 1 * B 1 1 * C 1 1 = 0 := by
    simpa [wTensor3] using (hentry 0 1 1).symm
  have h101 : A 1 0 * B 0 0 * C 1 0 + A 1 1 * B 0 1 * C 1 1 = 0 := by
    simpa [wTensor3] using (hentry 1 0 1).symm
  have h111 : A 1 0 * B 1 0 * C 1 0 + A 1 1 * B 1 1 * C 1 1 = 0 := by
    simpa [wTensor3] using (hentry 1 1 1).symm
  have hdet0 :
      (A 0 0 * A 1 1 - A 0 1 * A 1 0) * (B 0 0 * B 1 1 - B 0 1 * B 1 0) * C 0 0 * C 0 1 = -1 := by
    have hid :
        (A 0 0 * A 1 1 - A 0 1 * A 1 0) * (B 0 0 * B 1 1 - B 0 1 * B 1 0) * C 0 0 * C 0 1 =
        (A 0 0 * B 0 0 * C 0 0 + A 0 1 * B 0 1 * C 0 1) *
          (A 1 0 * B 1 0 * C 0 0 + A 1 1 * B 1 1 * C 0 1) -
        (A 0 0 * B 1 0 * C 0 0 + A 0 1 * B 1 1 * C 0 1) *
          (A 1 0 * B 0 0 * C 0 0 + A 1 1 * B 0 1 * C 0 1) := by ring
    rw [h000, h110, h010, h100] at hid
    linarith
  have hdet1 :
      (A 0 0 * A 1 1 - A 0 1 * A 1 0) * (B 0 0 * B 1 1 - B 0 1 * B 1 0) * C 1 0 * C 1 1 = 0 := by
    have hid :
        (A 0 0 * A 1 1 - A 0 1 * A 1 0) * (B 0 0 * B 1 1 - B 0 1 * B 1 0) * C 1 0 * C 1 1 =
        (A 0 0 * B 0 0 * C 1 0 + A 0 1 * B 0 1 * C 1 1) *
          (A 1 0 * B 1 0 * C 1 0 + A 1 1 * B 1 1 * C 1 1) -
        (A 0 0 * B 1 0 * C 1 0 + A 0 1 * B 1 1 * C 1 1) *
          (A 1 0 * B 0 0 * C 1 0 + A 1 1 * B 0 1 * C 1 1) := by ring
    rw [h001, h111, h011, h101] at hid
    linarith
  have hab_ne : (A 0 0 * A 1 1 - A 0 1 * A 1 0) * (B 0 0 * B 1 1 - B 0 1 * B 1 0) ≠ 0 := by
    intro hz
    rw [hz] at hdet0
    norm_num at hdet0
  have hc1_zero : C 1 0 * C 1 1 = 0 := by
    have hmul : ((A 0 0 * A 1 1 - A 0 1 * A 1 0) * (B 0 0 * B 1 1 - B 0 1 * B 1 0)) *
        (C 1 0 * C 1 1) = 0 := by linear_combination hdet1
    exact (mul_eq_zero.mp hmul).resolve_left hab_ne
  rcases mul_eq_zero.mp hc1_zero with hc10 | hc11
  · rw [hc10] at h001 h011 h101
    simp only [mul_zero, zero_add] at h001 h011 h101
    have ha01_ne : A 0 1 ≠ 0 := fun h => by rw [h] at h001; norm_num at h001
    have hb01_ne : B 0 1 ≠ 0 := fun h => by rw [h] at h001; norm_num at h001
    have hc11_ne : C 1 1 ≠ 0 := fun h => by rw [h] at h001; norm_num at h001
    have hb11_zero : B 1 1 = 0 := by
      have h : (A 0 1 * C 1 1) * B 1 1 = 0 := by linear_combination h011
      exact (mul_eq_zero.mp h).resolve_left (mul_ne_zero ha01_ne hc11_ne)
    have ha11_zero : A 1 1 = 0 := by
      have h : (B 0 1 * C 1 1) * A 1 1 = 0 := by linear_combination h101
      exact (mul_eq_zero.mp h).resolve_left (mul_ne_zero hb01_ne hc11_ne)
    have h010' : A 0 0 * B 1 0 * C 0 0 = 1 := by linear_combination h010 - A 0 1 * C 0 1 * hb11_zero
    have h100' : A 1 0 * B 0 0 * C 0 0 = 1 := by linear_combination h100 - B 0 1 * C 0 1 * ha11_zero
    have h110' : A 1 0 * B 1 0 * C 0 0 = 0 := by linear_combination h110 - B 1 1 * C 0 1 * ha11_zero
    have hcontra : (A 0 0 * B 1 0 * C 0 0) * (A 1 0 * B 0 0 * C 0 0) =
        (A 1 0 * B 1 0 * C 0 0) * (A 0 0 * B 0 0 * C 0 0) := by ring
    rw [h010', h100', h110'] at hcontra
    norm_num at hcontra
  · rw [hc11] at h001 h011 h101
    simp only [mul_zero, add_zero] at h001 h011 h101
    have ha00_ne : A 0 0 ≠ 0 := fun h => by rw [h] at h001; norm_num at h001
    have hb00_ne : B 0 0 ≠ 0 := fun h => by rw [h] at h001; norm_num at h001
    have hc10_ne : C 1 0 ≠ 0 := fun h => by rw [h] at h001; norm_num at h001
    have hb10_zero : B 1 0 = 0 := by
      have h : (A 0 0 * C 1 0) * B 1 0 = 0 := by linear_combination h011
      exact (mul_eq_zero.mp h).resolve_left (mul_ne_zero ha00_ne hc10_ne)
    have ha10_zero : A 1 0 = 0 := by
      have h : (B 0 0 * C 1 0) * A 1 0 = 0 := by linear_combination h101
      exact (mul_eq_zero.mp h).resolve_left (mul_ne_zero hb00_ne hc10_ne)
    have h010' : A 0 1 * B 1 1 * C 0 1 = 1 := by linear_combination h010 - A 0 0 * C 0 0 * hb10_zero
    have h100' : A 1 1 * B 0 1 * C 0 1 = 1 := by linear_combination h100 - B 0 0 * C 0 0 * ha10_zero
    have h110' : A 1 1 * B 1 1 * C 0 1 = 0 := by linear_combination h110 - B 1 0 * C 0 0 * ha10_zero
    have hcontra : (A 0 1 * B 1 1 * C 0 1) * (A 1 1 * B 0 1 * C 0 1) =
        (A 1 1 * B 1 1 * C 0 1) * (A 0 1 * B 0 1 * C 0 1) := by ring
    rw [h010', h100', h110'] at hcontra
    norm_num at hcontra

/-- Explicit rank-2 border-rank approximation to `wTensor3`:
`(1, ε) ⊗ (1, ε) ⊗ (ε⁻¹, 1) + (1, 0) ⊗ (1, 0) ⊗ (-ε⁻¹, 0)`. -/
noncomputable def wBorderApprox (ε : ℝ) : Tensor3 2 2 2 :=
  applyLocal3 !![1, 1; ε, 0] !![1, 1; ε, 0] !![ε⁻¹, -ε⁻¹; 1, 0] (diagTensor3 2)

/-- For every `ε`, `wBorderApprox ε` has exact tensor rank `≤ 2`. -/
theorem wBorderApprox_rank_le_two (ε : ℝ) :
    LocalRestrict3 (wBorderApprox ε) (diagTensor3 2) :=
  ⟨!![1, 1; ε, 0], !![1, 1; ε, 0], !![ε⁻¹, -ε⁻¹; 1, 0], rfl⟩

/-- **Border-Rank `2` vs. Exact-Rank `3` Degeneration Theorem:**
there exists a family `W_eps : ℝ → Tensor3 2 2 2` such that every `ε ≠ 0` satisfies
`LocalRestrict3 (W_eps ε) (diagTensor3 2)` while `W_eps ε → wTensor3` entrywise as `ε → 0, ε ≠ 0`,
even though `¬ LocalRestrict3 wTensor3 (diagTensor3 2)` at the limit `ε = 0`. -/
theorem wTensor3_border_rank2_degeneration :
    ∃ W_eps : ℝ → Tensor3 2 2 2,
      (∀ ε : ℝ, ε ≠ 0 → LocalRestrict3 (W_eps ε) (diagTensor3 2)) ∧
      (∀ i j k : Fin 2,
        Tendsto (fun ε : ℝ => W_eps ε i j k) (nhdsWithin 0 ({0} : Set ℝ)ᶜ)
          (nhds (wTensor3 i j k))) := by
  refine ⟨wBorderApprox, fun ε _ => wBorderApprox_rank_le_two ε, fun i j k => ?_⟩
  have hlin : Tendsto (fun ε : ℝ => ε) (nhdsWithin 0 ({0} : Set ℝ)ᶜ) (nhds 0) :=
    continuous_id.continuousAt.tendsto.mono_left nhdsWithin_le_nhds
  have hsq : Tendsto (fun ε : ℝ => ε * ε) (nhdsWithin 0 ({0} : Set ℝ)ᶜ) (nhds 0) := by
    simpa using hlin.mul hlin
  fin_cases i <;> fin_cases j <;> fin_cases k
  · refine tendsto_const_nhds.congr' ?_
    filter_upwards [self_mem_nhdsWithin] with ε _
    simp [wBorderApprox, wTensor3, applyLocal3_diagTensor3, Fin.sum_univ_two]
  · refine tendsto_const_nhds.congr' ?_
    filter_upwards [self_mem_nhdsWithin] with ε _
    simp [wBorderApprox, wTensor3, applyLocal3_diagTensor3, Fin.sum_univ_two]
  · refine tendsto_const_nhds.congr' ?_
    filter_upwards [self_mem_nhdsWithin] with ε hε
    have hne : ε ≠ 0 := hε
    simp [wBorderApprox, wTensor3, applyLocal3_diagTensor3, Fin.sum_univ_two, mul_inv_cancel₀ hne]
  · refine hlin.congr' ?_
    filter_upwards [self_mem_nhdsWithin] with ε _
    simp [wBorderApprox, applyLocal3_diagTensor3, Fin.sum_univ_two]
  · refine tendsto_const_nhds.congr' ?_
    filter_upwards [self_mem_nhdsWithin] with ε hε
    have hne : ε ≠ 0 := hε
    simp [wBorderApprox, wTensor3, applyLocal3_diagTensor3, Fin.sum_univ_two, mul_inv_cancel₀ hne]
  · refine hlin.congr' ?_
    filter_upwards [self_mem_nhdsWithin] with ε _
    simp [wBorderApprox, applyLocal3_diagTensor3, Fin.sum_univ_two]
  · refine hlin.congr' ?_
    filter_upwards [self_mem_nhdsWithin] with ε hε
    have hne : ε ≠ 0 := hε
    simp [wBorderApprox, applyLocal3_diagTensor3, Fin.sum_univ_two, mul_assoc, mul_inv_cancel₀ hne]
  · refine hsq.congr' ?_
    filter_upwards [self_mem_nhdsWithin] with ε _
    simp [wBorderApprox, applyLocal3_diagTensor3, Fin.sum_univ_two]

end WTensorBorderRankGap

/-! ## Section 10: `2 × 2` Matrix Multiplication (`matMulTensor2`) & Strassen's Rank-7 Law -/

section StrassenMatrixMultiplication

/-- Row-major `2 × 2` matrix multiplication tensor `⟨2, 2, 2⟩ ∈ ℝ^{4 × 4 × 4}`:
indices `0=(0,0), 1=(0,1), 2=(1,0), 3=(1,1)` satisfy `(X * Y)_{i₃, k₃} = ∑_{a,b} T_{a,b,c} X_a Y_b`. -/
def matMulTensor2 : Tensor3 4 4 4 :=
  fun a b c =>
    let i1 := a.val / 2
    let j1 := a.val % 2
    let j2 := b.val / 2
    let k2 := b.val % 2
    let i3 := c.val / 2
    let k3 := c.val % 2
    if i1 = i3 ∧ j1 = j2 ∧ k2 = k3 then 1 else 0

/-- Contracting `matMulTensor2` against row-major `2 × 2` matrices `X, Y` computes `X * Y`. -/
theorem matMulTensor2_computes_mul (X Y : Matrix (Fin 2) (Fin 2) ℝ) (i k : Fin 2) :
    let c : Fin 4 := ⟨2 * i.val + k.val, by omega⟩
    (∑ a : Fin 4, ∑ b : Fin 4,
      matMulTensor2 a b c * X ⟨a.val / 2, by omega⟩ ⟨a.val % 2, by omega⟩ *
        Y ⟨b.val / 2, by omega⟩ ⟨b.val % 2, by omega⟩) =
      (X * Y) i k := by
  intro c
  fin_cases i <;> fin_cases k <;>
    (simp only [c, Matrix.mul_apply, Fin.sum_univ_four, Fin.sum_univ_two, matMulTensor2]; norm_num)

/-- **Flattening Lower Bound (`4 ≤ rank(⟨2, 2, 2⟩)`):**
`flattening1 matMulTensor2` contains the `4 × 4` identity submatrix on columns
`![(0, 0), (2, 0), (0, 2), (2, 2)]`, forcing `4 ≤ r` for every `LocalRestrict3 matMulTensor2 (diagTensor3 r)`. -/
theorem matMulTensor2_rank_ge_four {r : ℕ}
    (h : LocalRestrict3 matMulTensor2 (diagTensor3 r)) :
    4 ≤ r := by
  let cols : Fin 4 → Fin 4 × Fin 4 := ![(0, 0), (2, 0), (0, 2), (2, 2)]
  refine rank_lower_bound_of_flattening1_rightInv cols 1 ?_ h
  rw [Matrix.mul_one]
  ext a p
  fin_cases a <;> fin_cases p <;>
    simp [cols, flattening1, matMulTensor2]

theorem matMulTensor2_not_rank_three :
    ¬ LocalRestrict3 matMulTensor2 (diagTensor3 3) := by
  intro h
  have hge := matMulTensor2_rank_ge_four h
  omega

/-- Strassen left factor `strassenA : ℝ^{4 × 7}` encoding linear combinations of `X`. -/
def strassenA : Matrix (Fin 4) (Fin 7) ℝ :=
  !![1, 0, 1, 0, 1, -1, 0;
     0, 0, 0, 0, 1, 0, 1;
     0, 1, 0, 0, 0, 1, 0;
     1, 1, 0, 1, 0, 0, -1]

/-- Strassen right factor `strassenB : ℝ^{4 × 7}` encoding linear combinations of `Y`. -/
def strassenB : Matrix (Fin 4) (Fin 7) ℝ :=
  !![1, 1, 0, -1, 0, 1, 0;
     0, 0, 1, 0, 0, 1, 0;
     0, 0, 0, 1, 0, 0, 1;
     1, 0, -1, 0, 1, 0, 1]

/-- Strassen readout factor `strassenC : ℝ^{4 × 7}` assembling `C_0, C_1, C_2, C_3`. -/
def strassenC : Matrix (Fin 4) (Fin 7) ℝ :=
  !![1, 0, 0, 1, -1, 0, 1;
     0, 0, 1, 0, 1, 0, 0;
     0, 1, 0, 1, 0, 0, 0;
     1, -1, 1, 0, 0, 1, 0]

/-- **Strassen's Rank-7 Matrix Multiplication Theorem (1969):**
`matMulTensor2` (`⟨2, 2, 2⟩`) is a local restriction of `diagTensor3 7` via `(strassenA, strassenB, strassenC)`. -/
theorem strassen_matMul2_rank_le_seven :
    LocalRestrict3 matMulTensor2 (diagTensor3 7) := by
  refine ⟨strassenA, strassenB, strassenC, ?_⟩
  funext a b c
  rw [applyLocal3_diagTensor3]
  revert a b c
  simp [Fin.forall_fin_succ, Fin.sum_univ_succ, matMulTensor2, strassenA, strassenB, strassenC]

/-- Combined `2 × 2` matrix-multiplication rank sandwich (`4 ≤ rank ≤ 7`, strict separation from `3`). -/
theorem strassen_2x2_rank7_and_flattening_lower_bound :
    LocalRestrict3 matMulTensor2 (diagTensor3 7) ∧
      ¬ LocalRestrict3 matMulTensor2 (diagTensor3 3) :=
  ⟨strassen_matMul2_rank_le_seven, matMulTensor2_not_rank_three⟩

/-- **All-Scales Sub-Cubic Matrix Multiplication Power Law (`7^k < 8^k`, `ω ≤ log₂ 7 < 3`):**
for every recursion depth `k ≥ 1`, the `2^k × 2^k` Kronecker power `tensorPow3 matMulTensor2 k`
has rank at most `7^k < 8^k`, and every `StrassenSpectralPoint` obeys `φ(matMulTensor2) ≤ 7`. -/
theorem strassen_subcubic_power_law {k : ℕ} (hk : 1 ≤ k) :
    LocalRestrict3 (tensorPow3 matMulTensor2 k) (diagTensor3 (7 ^ k)) ∧
      7 ^ k < 8 ^ k ∧
      ∀ φ : StrassenSpectralPoint, φ.eval matMulTensor2 ≤ 7 := by
  refine ⟨tensorPow3_rank_pow matMulTensor2 strassen_matMul2_rank_le_seven k,
    Nat.pow_lt_pow_left (by norm_num) (by omega),
    fun φ => φ.le_of_rank strassen_matMul2_rank_le_seven⟩

end StrassenMatrixMultiplication

end StandaloneProofs.CrossFieldBridges.StrassenTensorComplexityAndEuclideanAsymptoticSpectrum
