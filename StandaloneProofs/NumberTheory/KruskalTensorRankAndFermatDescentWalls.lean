import Mathlib

/-!
# Binary Fermat Tensor-Rank Rigidity, Cyclotomic UFD Polynomial Fermat Descent, 1-Point Effectivity Walls & Orbifold BMY Base-Change Envelopes

A self-contained formalization uniting derivative-free Fermat impossibility and identifiability,
1-point Diophantine effectivity barriers, orbifold Bogomolov–Miyaoka–Yau (BMY) slope envelopes,
arithmetic `A_{m-1}` quotient charts, and twisted-Fermat diagonal-quartic reductions:

1. **Section 1 — Derivative-Free Binary Fermat Rigidity & 3-Term Quintic Identifiability:**
   - Proves exact zero-derivative non-existence and uniqueness of binary cubic and quintic power
     sums via the homogeneous `3 × 4` Sylvester catalecticant / Vandermonde rank factorization
     (the binary specialization of Kruskal / Sidiropoulos–Bro tensor uniqueness):
     - `binary_fermat_quintic_impossibility_of_kruskal`: no nontrivial 3-term binary quintic
       identity `∑ j : Fin 3, c j * (a j * x + b j * y) ^ 5 = 0` for pairwise non-proportional
       binary linear forms `(a j, b j)` and nonzero `c j`.
     - `binary_fermat_cubic_impossibility_of_kruskal`: no nontrivial binary cubic identity
       `c₁ (a₁ x + b₁ y)³ + c₂ (a₂ x + b₂ y)³ = c₃ (a₃ x + b₃ y)³` for linearly independent
       `(a₁, b₁), (a₂, b₂)` and nonzero `c₁, c₂`.
     - `binary_quintic_three_term_identifiable_of_kruskal`: exact permutation-and-scaling rigidity
       of any 3-term binary quintic power sum.

2. **Section 2 — Derivative-Free Cyclotomic UFD Infinite Descent for Polynomial Fermat (`∀ N ≥ 3`):**
   - `poly_pow_sub_pow_eq_prod_roots`, `poly_exists_pow_of_isCoprime_mul_eq_pow`,
     `poly_exists_pow_of_pairwise_coprime_prod_eq_pow`, and `poly_fermat_derivative_free_descent`:
     over any algebraically closed field `K` containing a primitive `N`-th root of unity `ζ`
     (`N ≥ 3`), there is no non-constant coprime solution `a^N + b^N = c^N` in `K[X]`, proved
     purely by cyclotomic factorization and degree descent `d ↦ ≤ d / N < d`.

3. **Section 3 — The Three 1-Point Effectivity Walls (Roth, `abc` Pushforward, 1-Var Minkowski):**
   - `rational_map_roth_exponent_collapse`: `r (2 + ε) / D ≤ 1 + ε / 2` for `e ≥ 3, r ≥ 2, D ≥ e(r - 1) + 1`.
   - `pushforward_abc_quality_ceiling`: `D / (D - 1 + 1 / q) < q` and `< D / (D - 1) ≤ 2` for `D ≥ 2, q > 1`.
   - `minkowski_1var_threshold_collision` & `minkowski_trivial_power_infiltration`: `1 ≤ j k / (k + 1 - j)`
     and explicit vanishing/evaluation of `(y X - x)^j`.

4. **Section 4 — Thickness–Conductance Cauchy–Schwarz Duality & Asymptotic-Fermat Crush:**
   - `thickness_conductance_cauchy_schwarz`: `(∑ |E l| N_l)² ≤ δ · Σ_cond`.
   - `asymptotic_fermat_orbifold_crush`: `(mMin - M / mMin) * (∑ |E l| N_l) ≤ A`.

5. **Section 5 — Generalized Orbifold BMY Base-Change Envelope (`bmyRhoC`) & `C = 4` vs. `C = 3`:**
   - `bmyRhoC_three_eq_bmyRho`, `bmyRhoC_eq_min_orbifold_interp`, `bmyRhoC_base_change_envelope`,
     `orbifold_delta_cancellation_equiv`, `bogomolov_four_vs_miyaoka_three_slopes`.

6. **Section 6 — Arithmetic `A_{m-1}` Quotient Chart Over Any Commutative Ring (`R_m ↪ R_1` & `μ_m`):**
   - `aSingularity_quotient_poly_dvd`, `aSingularityQuotientMap`, `aSingularityMuAction`,
     `aSingularityQuotientMap_is_mu_invariant`.

7. **Section 7 — Tame Conservation of `rad_F(x) + d_F`, Fermat-Lift Slope Transfer & Graph Trap:**
   - `tame_rad_plus_disc_conservation`, `fermat_lift_slope_transfer`, `fermat_tower_graph_trap`.

8. **Section 8 — Twisted-Fermat Quartic → Triple-CM-Elliptic Factorization & Effective Mordell ⇒ `abc`:**
   - `twisted_fermat_quartic_triple_cm_elliptic`, `fourth_power_strip_exists`,
     `linear_mordell_diagonal_quartics_implies_abc`.

9. **Section 9 — The `d(p) = 0` Kähler Differential Collapse Wall & `FormsLe` Local-Global Mismatch:**
   - `kahler_int_pow_collapse`, `kahler_tame_different_annihilation`, `formsLe_local_global_mismatch`.

## Prior Art & Attribution
- **Binary Form Rigidity & Tensor Uniqueness:** J. J. Sylvester (1851), *An essay on canonical forms*
  (binary catalecticant rank & uniqueness); J. B. Kruskal (1977), *Three-way arrays: rank and
  uniqueness of trilinear decompositions, with application to arithmetic complexity and statistics*,
  Linear Algebra Appl. 18(2), 95–138; N. D. Sidiropoulos & R. Bro (2000), *On the uniqueness of
  multilinear decomposition of N-way arrays*, J. Chemometrics 14(3), 229–239.
  Provenance: **Conditional Reduction / Cross-Domain Bridge** / **Mechanization of Known Theorem**.
- **Cyclotomic Polynomial Fermat Descent:** Classical infinite-descent proof over algebraically
  closed `K[X]` using UFD principality and `Kˣ = (Kˣ)^N`. Provenance: **Mechanization of Known Theorem**.
- **Arithmetic BMY, Orbifold Euler Numbers, Xiao's Slope Inequality & Diagonal-Quartic Reductions:**
  G. Xiao (1987), *Fibered algebraic surfaces with low slope*, Math. Ann. 276(3), 449–466;
  A. N. Parshin (1988), *The Bogomolov–Miyaoka–Yau inequality for arithmetical surfaces and its
  applications*, Prog. Math. 75, Birkhäuser, 299–312; L. Moret-Bailly (1990), *Hauteurs et classes
  de Chern sur les surfaces arithmétiques*, Astérisque 183, 37–58; N. D. Elkies (1991),
  *ABC implies Mordell*, IMRN 1991(7), 99–109; A. Langer (2003), *Logarithmic orbifold Euler numbers
  of surfaces with applications*, Proc. LMS (3) 86(2), 358–396; P. Vojta (1987, *LNM 1239*).
  Provenance: **Mechanization of Known Theorem** / **Conditional Reduction / Cross-Domain Bridge**.
- **1-Point Effectivity Obstructions, Variational `bmyRhoC` Envelope & Interface Attribution:**
  The orbifold BMY conductance function `bmyRho`, `FormsLe` local-global comparison, and slope
  conventions model and analyze interfaces from **Levent Alpöge's** public Lean 4
  `statements_only.tar.gz` (December 7, 2026). Provenance: **Exact Sharpening / Boundary Counterexample**.

## Scope & Non-Claims
- **No unconditional proof of the `abc` conjecture, Effective Roth, Effective Mordell, arithmetic
  Bogomolov–Miyaoka–Yau, or Fermat's Last Theorem over `ℤ` or `ℚ` is claimed or proved here.**
- Polynomial Fermat descent (`poly_fermat_derivative_free_descent`) holds over algebraically closed
  polynomial rings `K[X]` and does not transfer directly to `ℤ[ζ_N]`, where nontrivial Dirichlet
  units and class groups obstruct descent.
- Every Diophantine height or slope bound (`fermat_lift_slope_transfer`,
  `linear_mordell_diagonal_quartics_implies_abc`, `asymptotic_fermat_orbifold_crush`) is strictly
  **conditional** on explicit external `Prop` hypotheses.
-/

set_option autoImplicit false

namespace StandaloneProofs.NumberTheory.KruskalTensorRankAndFermatDescentWalls

open scoped BigOperators Matrix
open Finset Polynomial

/-! ## Section 1: Derivative-Free Binary Fermat Rigidity & 3-Term Quintic Identifiability -/

section KruskalBinaryFermat

/-- Moment `M_k(a, b, c) = ∑ j, c j * a j ^ k * b j ^ (d - k)` of a degree-`d` binary power sum. -/
private def binMoment {m : ℕ} (d : ℕ) (a b c : Fin m → ℝ) (k : ℕ) : ℝ :=
  ∑ j : Fin m, c j * a j ^ k * b j ^ (d - k)

private lemma binary_power_sum_eq_moments {m : ℕ} (d : ℕ) (a b c : Fin m → ℝ) (x y : ℝ) :
    ∑ j : Fin m, c j * (a j * x + b j * y) ^ d =
      ∑ k ∈ Finset.range (d + 1),
        ((d.choose k : ℝ) * binMoment d a b c k) * x ^ k * y ^ (d - k) := by
  have hterm : ∀ j : Fin m, c j * (a j * x + b j * y) ^ d =
      ∑ k ∈ Finset.range (d + 1),
        (d.choose k : ℝ) * (c j * a j ^ k * b j ^ (d - k)) * x ^ k * y ^ (d - k) := by
    intro j
    rw [add_pow, Finset.mul_sum]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [mul_pow, mul_pow]
    ring
  simp_rw [hterm]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun k _ => ?_
  unfold binMoment
  rw [Finset.mul_sum, Finset.sum_mul, Finset.sum_mul]

private lemma binMoment_eq_of_power_sum_eq {m₁ m₂ : ℕ} (d : ℕ)
    (a b c : Fin m₁ → ℝ) (a' b' c' : Fin m₂ → ℝ)
    (hEq : ∀ x y : ℝ, ∑ j : Fin m₁, c j * (a j * x + b j * y) ^ d =
      ∑ j : Fin m₂, c' j * (a' j * x + b' j * y) ^ d)
    (k : ℕ) (hk : k ≤ d) :
    binMoment d a b c k = binMoment d a' b' c' k := by
  let P : ℝ[X] := ∑ i ∈ Finset.range (d + 1),
    Polynomial.C ((d.choose i : ℝ) * (binMoment d a b c i - binMoment d a' b' c' i)) *
      Polynomial.X ^ i
  have hP_eval : ∀ x : ℝ, P.eval x = 0 := by
    intro x
    have hxy := hEq x 1
    rw [binary_power_sum_eq_moments, binary_power_sum_eq_moments] at hxy
    simp only [one_pow, mul_one] at hxy
    dsimp only [P]
    rw [Polynomial.eval_finsetSum]
    have hsub : ∑ i ∈ Finset.range (d + 1),
        (Polynomial.C ((d.choose i : ℝ) * (binMoment d a b c i - binMoment d a' b' c' i)) *
          Polynomial.X ^ i).eval x =
        (∑ i ∈ Finset.range (d + 1), (d.choose i : ℝ) * binMoment d a b c i * x ^ i) -
        (∑ i ∈ Finset.range (d + 1), (d.choose i : ℝ) * binMoment d a' b' c' i * x ^ i) := by
      rw [← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl fun i _ => ?_
      simp only [Polynomial.eval_mul, Polynomial.eval_C, Polynomial.eval_pow, Polynomial.eval_X]
      ring
    rw [hsub, hxy, sub_self]
  have hP0 : P = 0 := Polynomial.funext fun x => by simpa using hP_eval x
  have hcoeff : P.coeff k = 0 := by rw [hP0, Polynomial.coeff_zero]
  dsimp only [P] at hcoeff
  rw [Polynomial.finsetSum_coeff] at hcoeff
  have hterm : ∀ i ∈ Finset.range (d + 1),
      (Polynomial.C ((d.choose i : ℝ) * (binMoment d a b c i - binMoment d a' b' c' i)) *
        Polynomial.X ^ i).coeff k =
        if k = i then (d.choose i : ℝ) * (binMoment d a b c i - binMoment d a' b' c' i) else 0 := by
    intro i _
    rw [Polynomial.coeff_C_mul, Polynomial.coeff_X_pow]
    split_ifs <;> ring
  rw [Finset.sum_congr rfl hterm] at hcoeff
  rw [Finset.sum_eq_single k] at hcoeff
  · simp only [↓reduceIte] at hcoeff
    have hch : (d.choose k : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.choose_pos hk).ne'
    have hdiff : binMoment d a b c k - binMoment d a' b' c' k = 0 :=
      (mul_eq_zero.mp hcoeff).resolve_left hch
    linarith
  · intro i _ hik
    rw [if_neg hik.symm]
  · intro hnot
    exact absurd (Finset.mem_range.mpr (Nat.lt_succ_of_le hk)) hnot

/-- The `3 × 3` homogeneous quadratic Vandermonde matrix `V_{j, r} = a_j^r b_j^{2-r}`. -/
private def quadVandermonde (a b : Fin 3 → ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  Matrix.of fun j r => a j ^ (r : ℕ) * b j ^ (2 - (r : ℕ))

private lemma quadVandermonde_det (a b : Fin 3 → ℝ) :
    (quadVandermonde a b).det =
      (a 1 * b 0 - a 0 * b 1) * (a 2 * b 0 - a 0 * b 2) * (a 2 * b 1 - a 1 * b 2) := by
  rw [Matrix.det_fin_three]
  simp only [quadVandermonde, Matrix.of_apply, Fin.val_zero, Fin.val_one, Fin.val_two]
  ring

private lemma quadVandermonde_det_ne_zero (a b : Fin 3 → ℝ)
    (hind : ∀ i j : Fin 3, i ≠ j → a i * b j - a j * b i ≠ 0) :
    (quadVandermonde a b).det ≠ 0 := by
  rw [quadVandermonde_det]
  refine mul_ne_zero (mul_ne_zero ?_ ?_) ?_
  · exact hind 1 0 (by decide)
  · exact hind 2 0 (by decide)
  · exact hind 2 1 (by decide)

/-- The `3 × 3` shifted Sylvester catalecticant matrix `H_t(r, s) = M_{r+s+1} + t M_{r+s}`. -/
private def shiftedCatalecticant (a b c : Fin 3 → ℝ) (t : ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  Matrix.of fun r s =>
    binMoment 5 a b c ((r : ℕ) + (s : ℕ) + 1) + t * binMoment 5 a b c ((r : ℕ) + (s : ℕ))

private lemma shiftedCatalecticant_factor (a b c : Fin 3 → ℝ) (t : ℝ) :
    shiftedCatalecticant a b c t =
      (quadVandermonde a b)ᵀ * Matrix.diagonal (fun j => c j * (a j + t * b j)) *
        quadVandermonde a b := by
  ext r s
  rw [Matrix.mul_apply]
  simp only [shiftedCatalecticant, Matrix.of_apply, binMoment, Matrix.mul_diagonal,
    Matrix.transpose_apply, quadVandermonde]
  rw [Finset.mul_sum, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun j _ => ?_
  have hr : (r : ℕ) ≤ 2 := by omega
  have hs : (s : ℕ) ≤ 2 := by omega
  have h5a : 5 - ((r : ℕ) + (s : ℕ) + 1) = (2 - (r : ℕ)) + (2 - (s : ℕ)) := by omega
  have h5b : 5 - ((r : ℕ) + (s : ℕ)) = (2 - (r : ℕ)) + (2 - (s : ℕ)) + 1 := by omega
  rw [h5a, h5b, pow_add, pow_add, pow_add, pow_add, pow_one, pow_add, pow_one]
  ring

private lemma exists_nonvanishing_shift (a b : Fin 3 → ℝ)
    (hne : ∀ j : Fin 3, a j ≠ 0 ∨ b j ≠ 0) :
    ∃ t : ℝ, ∀ j : Fin 3, a j + t * b j ≠ 0 := by
  by_contra hall
  push Not at hall
  have hroot : ∀ t : ℝ, ∃ j : Fin 3, a j + t * b j = 0 := hall
  let S : Finset ℝ := {0, 1, 2, 3}
  have hcardS : S.card = 4 := by
    dsimp only [S]
    rw [Finset.card_insert_of_notMem, Finset.card_insert_of_notMem,
        Finset.card_insert_of_notMem, Finset.card_singleton] <;> norm_num
  have hpigeon : ∃ t₁ ∈ S, ∃ t₂ ∈ S, t₁ ≠ t₂ ∧
      (Classical.choose (hroot t₁) = Classical.choose (hroot t₂)) := by
    by_contra hinj
    push Not at hinj
    have hle : S.card ≤ (Finset.univ : Finset (Fin 3)).card :=
      Finset.card_le_card_of_injOn (fun t => Classical.choose (hroot t))
        (fun _ _ => Finset.mem_univ _)
        (fun t₁ ht₁ t₂ ht₂ heq => by_contra fun hne' => hinj t₁ ht₁ t₂ ht₂ hne' heq)
    simp only [hcardS, Finset.card_univ, Fintype.card_fin] at hle
    omega
  rcases hpigeon with ⟨t₁, _, t₂, _, htne, hj⟩
  set j := Classical.choose (hroot t₁)
  have h1 : a j + t₁ * b j = 0 := Classical.choose_spec (hroot t₁)
  have h2 : a j + t₂ * b j = 0 := hj ▸ Classical.choose_spec (hroot t₂)
  have hsub : (t₁ - t₂) * b j = 0 := by linarith
  have hbj : b j = 0 := (mul_eq_zero.mp hsub).resolve_left (sub_ne_zero.mpr htne)
  have haj : a j = 0 := by rw [hbj, mul_zero, add_zero] at h1; exact h1
  rcases hne j with h | h
  · exact h haj
  · exact h hbj

/-- **Derivative-Free Binary Fermat Quintic Impossibility:**
for any three pairwise non-proportional binary linear forms `(a j, b j)` and nonzero scalars `c j`,
`∑ j : Fin 3, c j * (a j * x + b j * y) ^ 5` cannot vanish identically. -/
theorem binary_fermat_quintic_impossibility_of_kruskal (a b c : Fin 3 → ℝ)
    (hc : ∀ j, c j ≠ 0) (hind : ∀ i j : Fin 3, i ≠ j → a i * b j - a j * b i ≠ 0) :
    ¬ (∀ x y : ℝ, ∑ j : Fin 3, c j * (a j * x + b j * y) ^ 5 = 0) := by
  intro hzero
  have hne : ∀ j : Fin 3, a j ≠ 0 ∨ b j ≠ 0 := by
    intro j
    by_contra h0
    push Not at h0
    have ⟨k, hjk⟩ : ∃ k : Fin 3, j ≠ k := by
      fin_cases j
      · exact ⟨1, by decide⟩
      · exact ⟨0, by decide⟩
      · exact ⟨0, by decide⟩
    have := hind j k hjk
    rw [h0.1, h0.2] at this
    norm_num at this
  obtain ⟨t, ht⟩ := exists_nonvanishing_shift a b hne
  have hmom0 : ∀ k ≤ 5, binMoment 5 a b c k = 0 := by
    intro k hk
    have h := binMoment_eq_of_power_sum_eq 5 a b c (Fin.elim0 : Fin 0 → ℝ) Fin.elim0 Fin.elim0
      (fun x y => by simpa using hzero x y) k hk
    simpa [binMoment] using h
  have hH0 : shiftedCatalecticant a b c t = 0 := by
    ext r s
    simp only [shiftedCatalecticant, Matrix.of_apply, Matrix.zero_apply]
    rw [hmom0 ((r : ℕ) + (s : ℕ) + 1) (by omega), hmom0 ((r : ℕ) + (s : ℕ)) (by omega)]
    ring
  have hdet0 : (shiftedCatalecticant a b c t).det = 0 := by
    rw [hH0, Matrix.det_zero]
  rw [shiftedCatalecticant_factor, Matrix.det_mul, Matrix.det_mul, Matrix.det_transpose,
    Matrix.det_diagonal] at hdet0
  have hVne : (quadVandermonde a b).det ≠ 0 := quadVandermonde_det_ne_zero a b hind
  have hPne : ∏ j : Fin 3, c j * (a j + t * b j) ≠ 0 :=
    Finset.prod_ne_zero_iff.mpr fun j _ => mul_ne_zero (hc j) (ht j)
  exact mul_ne_zero (mul_ne_zero hVne hPne) hVne hdet0

/-- **Derivative-Free Binary Fermat Cubic Impossibility:**
for any two linearly independent binary linear forms `(a₁, b₁), (a₂, b₂)` and nonzero `c₁, c₂`,
no third binary linear form `(a₃, b₃)` satisfies
`c₁ (a₁ x + b₁ y)³ + c₂ (a₂ x + b₂ y)³ = c₃ (a₃ x + b₃ y)³` for all `x, y ∈ ℝ`. -/
theorem binary_fermat_cubic_impossibility_of_kruskal
    (a₁ b₁ a₂ b₂ a₃ b₃ c₁ c₂ c₃ : ℝ) (hc₁ : c₁ ≠ 0) (hc₂ : c₂ ≠ 0)
    (hind : a₁ * b₂ - a₂ * b₁ ≠ 0) :
    ¬ (∀ x y : ℝ, c₁ * (a₁ * x + b₁ * y) ^ 3 + c₂ * (a₂ * x + b₂ * y) ^ 3 =
        c₃ * (a₃ * x + b₃ * y) ^ 3) := by
  intro hEq
  set D := a₁ * b₂ - a₂ * b₁
  set α := (a₃ * b₂ - b₃ * a₂) / D
  set β := (a₁ * b₃ - b₁ * a₃) / D
  have hD : D ≠ 0 := hind
  have hsub : ∀ u v : ℝ, c₁ * u ^ 3 + c₂ * v ^ 3 = c₃ * (α * u + β * v) ^ 3 := by
    intro u v
    let x := (b₂ * u - b₁ * v) / D
    let y := (-a₂ * u + a₁ * v) / D
    have h1 : a₁ * x + b₁ * y = u := by
      dsimp only [x, y]; field_simp [hD]; dsimp only [D]; ring
    have h2 : a₂ * x + b₂ * y = v := by
      dsimp only [x, y]; field_simp [hD]; dsimp only [D]; ring
    have h3 : a₃ * x + b₃ * y = α * u + β * v := by
      dsimp only [x, y, α, β]; field_simp [hD]; ring
    have h := hEq x y
    rwa [h1, h2, h3] at h
  have hu := hsub 1 0
  have hv := hsub 0 1
  have h11 := hsub 1 1
  have h1m := hsub 1 (-1)
  have hc1_eq : c₁ = c₃ * α ^ 3 := by simpa using hu
  have hc2_eq : c₂ = c₃ * β ^ 3 := by simpa using hv
  have hc3_ne : c₃ ≠ 0 := fun h0 => hc₁ (by rw [hc1_eq, h0, zero_mul])
  have hα_ne : α ≠ 0 := fun h0 => hc₁ (by rw [hc1_eq, h0]; norm_num)
  have hβ_ne : β ≠ 0 := fun h0 => hc₂ (by rw [hc2_eq, h0]; norm_num)
  have hcomb : 6 * c₃ * α * β ^ 2 = 0 := by
    clear_value α β D
    linear_combination -h11 - h1m + 2 * hu
  exact mul_ne_zero (mul_ne_zero (mul_ne_zero (by norm_num) hc3_ne) hα_ne) (pow_ne_zero 2 hβ_ne) hcomb

/-- **Derivative-Free 3-Term Binary Quintic Identifiability:**
if two 3-term binary quintic sums agree for all `x, y ∈ ℝ` and the first triple is pairwise
non-proportional with nonzero weights, then the second triple is an exact permutation and
rescaling of the first. -/
theorem binary_quintic_three_term_identifiable_of_kruskal
    (a b c a' b' c' : Fin 3 → ℝ) (hc : ∀ j, c j ≠ 0)
    (hind : ∀ i j : Fin 3, i ≠ j → a i * b j - a j * b i ≠ 0)
    (hEq : ∀ x y : ℝ,
      ∑ j : Fin 3, c j * (a j * x + b j * y) ^ 5 =
        ∑ j : Fin 3, c' j * (a' j * x + b' j * y) ^ 5) :
    ∃ (σ : Equiv.Perm (Fin 3)) (μ : Fin 3 → ℝ),
      (∀ j, μ j ≠ 0) ∧
      (∀ j, a' j = μ j * a (σ j) ∧ b' j = μ j * b (σ j)) ∧
      (∀ j, μ j ^ 5 * c' j = c (σ j)) := by
  have hmom : ∀ k ≤ 5, binMoment 5 a b c k = binMoment 5 a' b' c' k :=
    binMoment_eq_of_power_sum_eq 5 a b c a' b' c' hEq
  have hne : ∀ j : Fin 3, a j ≠ 0 ∨ b j ≠ 0 := by
    intro j
    by_contra h0
    push Not at h0
    have ⟨k, hjk⟩ : ∃ k : Fin 3, j ≠ k := by
      fin_cases j
      · exact ⟨1, by decide⟩
      · exact ⟨0, by decide⟩
      · exact ⟨0, by decide⟩
    have := hind j k hjk
    rw [h0.1, h0.2] at this
    norm_num at this
  obtain ⟨t, ht⟩ := exists_nonvanishing_shift a b hne
  have hHt_eq : shiftedCatalecticant a b c t = shiftedCatalecticant a' b' c' t := by
    ext r s
    simp only [shiftedCatalecticant, Matrix.of_apply]
    rw [hmom ((r : ℕ) + (s : ℕ) + 1) (by omega), hmom ((r : ℕ) + (s : ℕ)) (by omega)]
  have hdet_ne : (shiftedCatalecticant a' b' c' t).det ≠ 0 := by
    rw [← hHt_eq, shiftedCatalecticant_factor, Matrix.det_mul, Matrix.det_mul,
      Matrix.det_transpose, Matrix.det_diagonal]
    exact mul_ne_zero (mul_ne_zero (quadVandermonde_det_ne_zero a b hind)
      (Finset.prod_ne_zero_iff.mpr fun j _ => mul_ne_zero (hc j) (ht j)))
      (quadVandermonde_det_ne_zero a b hind)
  rw [shiftedCatalecticant_factor, Matrix.det_mul, Matrix.det_mul,
    Matrix.det_transpose, Matrix.det_diagonal] at hdet_ne
  have hV'_ne : (quadVandermonde a' b').det ≠ 0 := fun h0 =>
    hdet_ne (by rw [h0, zero_mul, zero_mul])
  have hc'_ne : ∀ j : Fin 3, c' j ≠ 0 := by
    intro j h0
    apply hdet_ne
    have hp0 : ∏ i : Fin 3, c' i * (a' i + t * b' i) = 0 :=
      Finset.prod_eq_zero (Finset.mem_univ j) (by rw [h0, zero_mul])
    rw [hp0, mul_zero, zero_mul]
  have hind' : ∀ i j : Fin 3, i ≠ j → a' i * b' j - a' j * b' i ≠ 0 := by
    intro i j hij h0
    apply hV'_ne
    rw [quadVandermonde_det]
    fin_cases i <;> fin_cases j
    · exact (hij rfl).elim
    · have h : a' 1 * b' 0 - a' 0 * b' 1 = 0 := by dsimp at h0; linarith
      rw [h, zero_mul, zero_mul]
    · have h : a' 2 * b' 0 - a' 0 * b' 2 = 0 := by dsimp at h0; linarith
      rw [h, mul_zero, zero_mul]
    · have h : a' 1 * b' 0 - a' 0 * b' 1 = 0 := by dsimp at h0; linarith
      rw [h, zero_mul, zero_mul]
    · exact (hij rfl).elim
    · have h : a' 2 * b' 1 - a' 1 * b' 2 = 0 := by dsimp at h0; linarith
      rw [h, mul_zero]
    · have h : a' 2 * b' 0 - a' 0 * b' 2 = 0 := by dsimp at h0; linarith
      rw [h, mul_zero, zero_mul]
    · have h : a' 2 * b' 1 - a' 1 * b' 2 = 0 := by dsimp at h0; linarith
      rw [h, mul_zero]
    · exact (hij rfl).elim
  -- Cubic kernel polynomial Q(x, y) = ∏ k : Fin 3, (b k * x - a k * y)
  let v : Fin 4 → ℝ :=
    ![-(a 0 * a 1 * a 2),
      a 0 * a 1 * b 2 + a 0 * b 1 * a 2 + b 0 * a 1 * a 2,
      -(a 0 * b 1 * b 2 + b 0 * a 1 * b 2 + b 0 * b 1 * a 2),
      b 0 * b 1 * b 2]
  have hQ_eval : ∀ x y : ℝ,
      ∑ s : Fin 4, v s * x ^ (s : ℕ) * y ^ (3 - (s : ℕ)) =
        (b 0 * x - a 0 * y) * (b 1 * x - a 1 * y) * (b 2 * x - a 2 * y) := by
    intro x y
    rw [Fin.sum_univ_four]
    simp [v]
    ring
  have hker : ∀ r : Fin 3,
      ∑ s : Fin 4, binMoment 5 a' b' c' ((r : ℕ) + (s : ℕ)) * v s = 0 := by
    intro r
    have heq_s : ∀ s : Fin 4,
        binMoment 5 a' b' c' ((r : ℕ) + (s : ℕ)) = binMoment 5 a b c ((r : ℕ) + (s : ℕ)) :=
      fun s => (hmom ((r : ℕ) + (s : ℕ)) (by omega)).symm
    simp_rw [heq_s]
    unfold binMoment
    simp_rw [Finset.sum_mul]
    rw [Finset.sum_comm]
    refine Finset.sum_eq_zero fun j _ => ?_
    have hfactor : ∑ s : Fin 4, c j * a j ^ ((r : ℕ) + (s : ℕ)) * b j ^ (5 - ((r : ℕ) + (s : ℕ))) * v s =
        c j * (a j ^ (r : ℕ) * b j ^ (2 - (r : ℕ))) *
          (∑ s : Fin 4, v s * a j ^ (s : ℕ) * b j ^ (3 - (s : ℕ))) := by
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun s _ => ?_
      have h5 : 5 - ((r : ℕ) + (s : ℕ)) = (2 - (r : ℕ)) + (3 - (s : ℕ)) := by omega
      rw [h5, pow_add, pow_add]
      ring
    rw [hfactor, hQ_eval]
    fin_cases j
    · change c 0 * (a 0 ^ (r : ℕ) * b 0 ^ (2 - (r : ℕ))) *
        ((b 0 * a 0 - a 0 * b 0) * (b 1 * a 0 - a 1 * b 0) * (b 2 * a 0 - a 2 * b 0)) = 0
      ring
    · change c 1 * (a 1 ^ (r : ℕ) * b 1 ^ (2 - (r : ℕ))) *
        ((b 0 * a 1 - a 0 * b 1) * (b 1 * a 1 - a 1 * b 1) * (b 2 * a 1 - a 2 * b 1)) = 0
      ring
    · change c 2 * (a 2 ^ (r : ℕ) * b 2 ^ (2 - (r : ℕ))) *
        ((b 0 * a 2 - a 0 * b 2) * (b 1 * a 2 - a 1 * b 2) * (b 2 * a 2 - a 2 * b 2)) = 0
      ring
  have hvec_zero : (quadVandermonde a' b')ᵀ.mulVec
      (fun j => c' j * ((b 0 * a' j - a 0 * b' j) * (b 1 * a' j - a 1 * b' j) *
        (b 2 * a' j - a 2 * b' j))) = 0 := by
    ext r
    simp only [Matrix.mulVec, dotProduct, Matrix.transpose_apply, quadVandermonde,
      Matrix.of_apply, Pi.zero_apply]
    have hrewrite : ∑ j : Fin 3, a' j ^ (r : ℕ) * b' j ^ (2 - (r : ℕ)) *
          (c' j * ((b 0 * a' j - a 0 * b' j) * (b 1 * a' j - a 1 * b' j) *
            (b 2 * a' j - a 2 * b' j))) =
        ∑ s : Fin 4, binMoment 5 a' b' c' ((r : ℕ) + (s : ℕ)) * v s := by
      unfold binMoment
      simp_rw [Finset.sum_mul]
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [← hQ_eval (a' j) (b' j), Finset.mul_sum, Finset.mul_sum]
      refine Finset.sum_congr rfl fun s _ => ?_
      have h5 : 5 - ((r : ℕ) + (s : ℕ)) = (2 - (r : ℕ)) + (3 - (s : ℕ)) := by omega
      rw [h5, pow_add, pow_add]
      ring
    rw [hrewrite]
    exact hker r
  have hV'T_unit : IsUnit (quadVandermonde a' b')ᵀ.det := by
    rw [Matrix.det_transpose]
    exact isUnit_iff_ne_zero.mpr hV'_ne
  have hprod_zero : ∀ j : Fin 3,
      (b 0 * a' j - a 0 * b' j) * (b 1 * a' j - a 1 * b' j) * (b 2 * a' j - a 2 * b' j) = 0 := by
    intro j
    have hmul := congrArg (fun w => ((quadVandermonde a' b')ᵀ)⁻¹.mulVec w) hvec_zero
    rw [Matrix.mulVec_mulVec, Matrix.nonsing_inv_mul _ hV'T_unit, Matrix.one_mulVec,
      Matrix.mulVec_zero] at hmul
    have hj := congrFun hmul j
    exact (mul_eq_zero.mp hj).resolve_left (hc'_ne j)
  have hne' : ∀ j : Fin 3, a' j ≠ 0 ∨ b' j ≠ 0 := by
    intro j
    by_contra h0
    push Not at h0
    have ⟨k, hjk⟩ : ∃ k : Fin 3, j ≠ k := by
      fin_cases j
      · exact ⟨1, by decide⟩
      · exact ⟨0, by decide⟩
      · exact ⟨0, by decide⟩
    have := hind' j k hjk
    rw [h0.1, h0.2] at this
    norm_num at this
  have hmatch : ∀ j : Fin 3, ∃ (k : Fin 3) (μ : ℝ),
      μ ≠ 0 ∧ a' j = μ * a k ∧ b' j = μ * b k := by
    intro j
    have h0 := hprod_zero j
    have hex : ∃ k : Fin 3, b k * a' j - a k * b' j = 0 := by
      rcases mul_eq_zero.mp h0 with h01 | h2
      · rcases mul_eq_zero.mp h01 with h0' | h1'
        · exact ⟨0, h0'⟩
        · exact ⟨1, h1'⟩
      · exact ⟨2, h2⟩
    rcases hex with ⟨k, hk⟩
    rcases hne k with hak | hbk
    · refine ⟨k, a' j / a k, ?_, by field_simp [hak], by field_simp [hak]; linarith⟩
      intro hdiv0
      have ha'0 : a' j = 0 := (div_eq_zero_iff.mp hdiv0).resolve_right hak
      have hb'0 : b' j = 0 := by
        rw [ha'0, mul_zero, zero_sub, neg_eq_zero] at hk
        exact (mul_eq_zero.mp hk).resolve_left hak
      rcases hne' j with h | h <;> contradiction
    · refine ⟨k, b' j / b k, ?_, by field_simp [hbk]; linarith, by field_simp [hbk]⟩
      intro hdiv0
      have hb'0 : b' j = 0 := (div_eq_zero_iff.mp hdiv0).resolve_right hbk
      have ha'0 : a' j = 0 := by
        rw [hb'0, mul_zero, sub_zero] at hk
        exact (mul_eq_zero.mp hk).resolve_left hbk
      rcases hne' j with h | h <;> contradiction
  let f : Fin 3 → Fin 3 := fun j => Classical.choose (hmatch j)
  let μ : Fin 3 → ℝ := fun j => Classical.choose (Classical.choose_spec (hmatch j))
  have hμ_spec : ∀ j, μ j ≠ 0 ∧ a' j = μ j * a (f j) ∧ b' j = μ j * b (f j) :=
    fun j => Classical.choose_spec (Classical.choose_spec (hmatch j))
  have hf_inj : Function.Injective f := by
    intro i j hfeq
    by_contra hij
    have hdet := hind' i j hij
    rw [(hμ_spec i).2.1, (hμ_spec i).2.2, (hμ_spec j).2.1, (hμ_spec j).2.2, hfeq] at hdet
    exact hdet (by ring)
  let σ : Equiv.Perm (Fin 3) := Equiv.ofBijective f (Finite.injective_iff_bijective.mp hf_inj)
  have hσ_eq : ∀ j, σ j = f j := fun _ => rfl
  refine ⟨σ, μ, fun j => (hμ_spec j).1, fun j => (hμ_spec j).2, ?_⟩
  -- Deduce μ j ^ 5 * c' j = c (σ j) from the quintic identity via binary_fermat_quintic_impossibility
  have hdiff_zero : ∀ x y : ℝ,
      ∑ k : Fin 3, (c k - μ (σ.symm k) ^ 5 * c' (σ.symm k)) * (a k * x + b k * y) ^ 5 = 0 := by
    intro x y
    have hrhs : ∑ j : Fin 3, c' j * (a' j * x + b' j * y) ^ 5 =
        ∑ k : Fin 3, (μ (σ.symm k) ^ 5 * c' (σ.symm k)) * (a k * x + b k * y) ^ 5 := by
      rw [← Equiv.sum_comp σ.symm]
      refine Finset.sum_congr rfl fun k _ => ?_
      have h1 := (hμ_spec (σ.symm k)).2.1
      have h2 := (hμ_spec (σ.symm k)).2.2
      rw [← hσ_eq, Equiv.apply_symm_apply] at h1 h2
      rw [h1, h2]
      ring
    have h := hEq x y
    rw [hrhs] at h
    calc ∑ k : Fin 3, (c k - μ (σ.symm k) ^ 5 * c' (σ.symm k)) * (a k * x + b k * y) ^ 5
        = (∑ k : Fin 3, c k * (a k * x + b k * y) ^ 5) -
            (∑ k : Fin 3, (μ (σ.symm k) ^ 5 * c' (σ.symm k)) * (a k * x + b k * y) ^ 5) := by
          rw [← Finset.sum_sub_distrib]
          refine Finset.sum_congr rfl fun k _ => by ring
      _ = 0 := by rw [h, sub_self]
  let d : Fin 3 → ℝ := fun k => c k - μ (σ.symm k) ^ 5 * c' (σ.symm k)
  have hd_mom : ∀ k ≤ 5, binMoment 5 a b d k = 0 := by
    intro k hk
    have h := binMoment_eq_of_power_sum_eq 5 a b d (Fin.elim0 : Fin 0 → ℝ) Fin.elim0 Fin.elim0
      (fun x y => by simpa [d] using hdiff_zero x y) k hk
    simpa [binMoment] using h
  have hd_Ht0 : shiftedCatalecticant a b d t = 0 := by
    ext r s
    simp only [shiftedCatalecticant, Matrix.of_apply, Matrix.zero_apply]
    rw [hd_mom ((r : ℕ) + (s : ℕ) + 1) (by omega), hd_mom ((r : ℕ) + (s : ℕ)) (by omega)]
    ring
  rw [shiftedCatalecticant_factor] at hd_Ht0
  have hV_unit : IsUnit (quadVandermonde a b).det :=
    isUnit_iff_ne_zero.mpr (quadVandermonde_det_ne_zero a b hind)
  have hVT_unit : IsUnit (quadVandermonde a b)ᵀ.det := by
    rw [Matrix.det_transpose]; exact hV_unit
  have hD0 : Matrix.diagonal (fun k => d k * (a k + t * b k)) = 0 := by
    have h1 := congrArg (fun M => ((quadVandermonde a b)ᵀ)⁻¹ * M * (quadVandermonde a b)⁻¹) hd_Ht0
    simp only [Matrix.mul_zero, Matrix.zero_mul] at h1
    have h2 : ((quadVandermonde a b)ᵀ)⁻¹ *
        ((quadVandermonde a b)ᵀ * Matrix.diagonal (fun k => d k * (a k + t * b k)) *
          quadVandermonde a b) * (quadVandermonde a b)⁻¹ =
        Matrix.diagonal (fun k => d k * (a k + t * b k)) := by
      calc ((quadVandermonde a b)ᵀ)⁻¹ *
            ((quadVandermonde a b)ᵀ * Matrix.diagonal (fun k => d k * (a k + t * b k)) *
              quadVandermonde a b) * (quadVandermonde a b)⁻¹
          = (((quadVandermonde a b)ᵀ)⁻¹ * (quadVandermonde a b)ᵀ) *
              Matrix.diagonal (fun k => d k * (a k + t * b k)) *
              (quadVandermonde a b * (quadVandermonde a b)⁻¹) := by
            simp only [Matrix.mul_assoc]
        _ = Matrix.diagonal (fun k => d k * (a k + t * b k)) := by
            rw [Matrix.nonsing_inv_mul _ hVT_unit, Matrix.mul_nonsing_inv _ hV_unit,
              Matrix.one_mul, Matrix.mul_one]
    rwa [h2] at h1
  intro j
  have hdiag := congrFun (congrFun hD0 (σ j)) (σ j)
  simp only [Matrix.diagonal_apply_eq, Matrix.zero_apply] at hdiag
  have hdj : d (σ j) = 0 := (mul_eq_zero.mp hdiag).resolve_right (ht (σ j))
  dsimp only [d] at hdj
  rw [Equiv.symm_apply_apply] at hdj
  linarith

end KruskalBinaryFermat

/-! ## Section 2: Derivative-Free Cyclotomic UFD Infinite Descent for Polynomial Fermat (`∀ N ≥ 3`) -/

section CyclotomicPolynomialFermatDescent

/-- **Exact Cyclotomic Factorization in `K[X]`:**
for any primitive `N`-th root of unity `ζ ∈ K` (`N ≥ 1`) and polynomials `b, c ∈ K[X]`,
`c ^ N - b ^ N = ∏ k ∈ Finset.range N, (c - C (ζ ^ k) * b)`. -/
theorem poly_pow_sub_pow_eq_prod_roots {K : Type*} [Field K] (N : ℕ) (hN : 1 ≤ N)
    (ζ : K) (hζ : IsPrimitiveRoot ζ N) (b c : K[X]) :
    c ^ N - b ^ N = ∏ k ∈ Finset.range N, (c - C (ζ ^ k) * b) := by
  have hX : (X : K[X]) ^ N - 1 = ∏ k ∈ Finset.range N, (X - C (ζ ^ k)) := by
    have hdvd : (∏ k ∈ Finset.range N, (X - C (ζ ^ k))) ∣ (X : K[X]) ^ N - 1 := by
      refine Finset.prod_dvd_of_coprime ?_ ?_
      · intro i hi j hj hij
        refine Polynomial.isCoprime_X_sub_C_of_isUnit_sub ?_
        refine isUnit_iff_ne_zero.mpr (sub_ne_zero.mpr ?_)
        intro hEq
        exact hij (hζ.injOn_pow (Finset.mem_coe.mpr hi) (Finset.mem_coe.mpr hj) hEq)
      · intro k _
        rw [Polynomial.dvd_iff_isRoot, Polynomial.IsRoot.def, eval_sub, eval_pow, eval_X,
          eval_one, ← pow_mul, mul_comm, pow_mul, hζ.pow_eq_one, one_pow, sub_self]
    have hmonL : (∏ k ∈ Finset.range N, (X - C (ζ ^ k))).Monic :=
      Polynomial.monic_prod_of_monic _ _ fun _ _ => Polynomial.monic_X_sub_C _
    have hmonR : ((X : K[X]) ^ N - 1).Monic :=
      Polynomial.monic_X_pow_sub_C 1 (by omega)
    have hdegL : (∏ k ∈ Finset.range N, (X - C (ζ ^ k))).natDegree = N := by
      rw [Polynomial.natDegree_prod_of_monic _ _ fun _ _ => Polynomial.monic_X_sub_C _]
      have h1 : ∀ k, (X - C (ζ ^ k)).natDegree = 1 := fun k => Polynomial.natDegree_X_sub_C _
      simp only [h1, Finset.sum_const, Finset.card_range, smul_eq_mul, mul_one]
    have hdegR : ((X : K[X]) ^ N - 1).natDegree = N := Polynomial.natDegree_X_pow_sub_C
    rcases hdvd with ⟨q, hq⟩
    have hq_ne : q ≠ 0 := by
      rintro rfl
      rw [mul_zero] at hq
      have h1 := congr_arg Polynomial.leadingCoeff hq
      rw [hmonR.leadingCoeff, Polynomial.leadingCoeff_zero] at h1
      exact one_ne_zero h1
    have hdeg_add : N = N + q.natDegree := by
      calc
        N = ((X : K[X]) ^ N - 1).natDegree := hdegR.symm
        _ = ((∏ k ∈ Finset.range N, (X - C (ζ ^ k))) * q).natDegree := by rw [hq]
        _ = (∏ k ∈ Finset.range N, (X - C (ζ ^ k))).natDegree + q.natDegree :=
              Polynomial.natDegree_mul hmonL.ne_zero hq_ne
        _ = N + q.natDegree := by rw [hdegL]
    have hq0 : q.natDegree = 0 := by omega
    have hqC : q = C (q.coeff 0) := Polynomial.eq_C_of_natDegree_eq_zero hq0
    have hlc : q.leadingCoeff = 1 := by
      have h1 := congr_arg Polynomial.leadingCoeff hq
      rw [hmonR.leadingCoeff, Polynomial.leadingCoeff_mul, hmonL.leadingCoeff, one_mul] at h1
      exact h1.symm
    have hq1 : q = 1 := by
      rw [hqC]
      have hcoeff : q.coeff 0 = 1 := by
        simpa [Polynomial.leadingCoeff, hq0] using hlc
      rw [hcoeff, map_one]
    rw [hq, hq1, mul_one]
  by_cases hb : b = 0
  · subst hb
    simp [zero_pow (by omega : N ≠ 0)]
  · let F := FractionRing K[X]
    let ι : K[X] →+* F := algebraMap K[X] F
    have hinj : Function.Injective ι := IsFractionRing.injective K[X] F
    apply hinj
    have hιb : ι b ≠ 0 := fun h => hb (hinj (by simpa using h))
    have heval := congr_arg (Polynomial.eval₂ (ι.comp Polynomial.C) (ι c / ι b)) hX
    simp only [Polynomial.eval₂_sub, Polynomial.eval₂_pow, Polynomial.eval₂_X,
      Polynomial.eval₂_one, Polynomial.eval₂_finsetProd, Polynomial.eval₂_C,
      RingHom.comp_apply] at heval
    have hmul := congr_arg (fun z : F => z * (ι b) ^ N) heval
    have hlhs : ((ι c / ι b) ^ N - 1) * (ι b) ^ N = ι (c ^ N - b ^ N) := by
      rw [map_sub, map_pow, map_pow, sub_mul, div_pow, div_mul_cancel₀ _ (pow_ne_zero N hιb),
        one_mul]
    have hrhs : (∏ k ∈ Finset.range N, (ι c / ι b - ι (C (ζ ^ k)))) * (ι b) ^ N =
        ι (∏ k ∈ Finset.range N, (c - C (ζ ^ k) * b)) := by
      rw [show (ι b) ^ N = ∏ _k ∈ Finset.range N, ι b by simp, ← Finset.prod_mul_distrib, map_prod]
      refine Finset.prod_congr rfl fun k _ => ?_
      rw [map_sub, map_mul, sub_mul, div_mul_cancel₀ _ hιb]
    exact hlhs.symm.trans (hmul.trans hrhs)

/-- In `K[X]` over an algebraically closed field `K`, if `f * g = u ^ N` (`N ≠ 0`) with
`IsCoprime f g`, then `f` and `g` are each exact `N`-th powers in `K[X]`. -/
theorem poly_exists_pow_of_isCoprime_mul_eq_pow {K : Type*} [Field K] [IsAlgClosed K]
    (N : ℕ) (hN : N ≠ 0) {f g u : K[X]} (hcop : IsCoprime f g) (hmul : f * g = u ^ N) :
    (∃ p : K[X], f = p ^ N) ∧ (∃ q : K[X], g = q ^ N) := by
  classical
  have hNpos : 0 < N := Nat.pos_of_ne_zero hN
  have h1 : ∀ {x y : K[X]}, IsCoprime x y → x * y = u ^ N → ∃ p : K[X], x = p ^ N := by
    intro x y hxy hxy_eq
    have hgcd : IsUnit (GCDMonoid.gcd x y) :=
      hxy.isUnit_of_dvd' (GCDMonoid.gcd_dvd_left x y) (GCDMonoid.gcd_dvd_right x y)
    obtain ⟨p, hp⟩ := exists_associated_pow_of_mul_eq_pow hgcd hxy_eq
    rcases hp with ⟨v, hv⟩
    have hv_unit : IsUnit (v : K[X]) := v.isUnit
    rw [Polynomial.isUnit_iff] at hv_unit
    rcases hv_unit with ⟨r, _, hr⟩
    obtain ⟨s, hs⟩ := IsAlgClosed.exists_pow_nat_eq r hNpos
    refine ⟨p * C s, ?_⟩
    rw [mul_pow, ← map_pow, hs, hr, hv]
  exact ⟨h1 hcop hmul, h1 hcop.symm (by rw [mul_comm, hmul])⟩

/-- Generalization of `poly_exists_pow_of_isCoprime_mul_eq_pow` to any finite product of pairwise
coprime polynomials in `K[X]`. -/
theorem poly_exists_pow_of_pairwise_coprime_prod_eq_pow {K : Type*} [Field K] [IsAlgClosed K]
    {ι : Type*} [DecidableEq ι] (N : ℕ) (hN : N ≠ 0) (s : Finset ι) (f : ι → K[X]) :
    (∀ i ∈ s, ∀ j ∈ s, i ≠ j → IsCoprime (f i) (f j)) →
    (∃ u : K[X], ∏ i ∈ s, f i = u ^ N) →
    ∀ i ∈ s, ∃ p : K[X], f i = p ^ N := by
  induction s using Finset.induction_on with
  | empty =>
      intro _ _ i hi
      exact (Finset.notMem_empty i hi).elim
  | @insert a t hat ih =>
      intro hpair ⟨u, hu⟩
      rw [Finset.prod_insert hat] at hu
      have hcop_at : IsCoprime (f a) (∏ j ∈ t, f j) :=
        IsCoprime.prod_right fun j hj =>
          hpair a (Finset.mem_insert_self a t) j (Finset.mem_insert_of_mem hj) (fun h => hat (h ▸ hj))
      obtain ⟨⟨pa, hpa⟩, ⟨ut, hut⟩⟩ :=
        poly_exists_pow_of_isCoprime_mul_eq_pow N hN hcop_at hu
      have hpair_t : ∀ i ∈ t, ∀ j ∈ t, i ≠ j → IsCoprime (f i) (f j) :=
        fun i hi j hj hij => hpair i (Finset.mem_insert_of_mem hi) j (Finset.mem_insert_of_mem hj) hij
      have iht := ih hpair_t ⟨ut, hut⟩
      intro i hi
      rcases Finset.mem_insert.mp hi with rfl | hit
      · exact ⟨pa, hpa⟩
      · exact iht i hit

/-- **Derivative-Free Cyclotomic UFD Infinite Descent for Polynomial Fermat (`∀ N ≥ 3`):**
over any algebraically closed field `K` containing a primitive `N`-th root of unity `ζ` (`N ≥ 3`),
there is no non-constant coprime solution `a^N + b^N = c^N` in `K[X]`. Proved purely by cyclotomic
factorization and degree descent `d ↦ ≤ d / N < d`. -/
theorem poly_fermat_derivative_free_descent {K : Type*} [Field K] [IsAlgClosed K]
    (N : ℕ) (hN : 3 ≤ N) (ζ : K) (hζ : IsPrimitiveRoot ζ N)
    (a b c : K[X]) (hcop : IsCoprime b c) (hdeg : 1 ≤ max b.natDegree c.natDegree) :
    a ^ N + b ^ N ≠ c ^ N := by
  have hN0 : N ≠ 0 := by omega
  have hN1 : 1 ≤ N := by omega
  suffices hmain : ∀ d : ℕ, 1 ≤ d →
      ∀ a b c : K[X], IsCoprime b c → max b.natDegree c.natDegree = d → a ^ N + b ^ N ≠ c ^ N by
    exact hmain (max b.natDegree c.natDegree) hdeg a b c hcop rfl
  intro d
  induction d using Nat.strong_induction_on with
  | h d ih =>
      intro hd1 a b c hcop hdeg_eq hferm
      have hsub : c ^ N - b ^ N = a ^ N := by
        rw [← hferm]; ring
      have hprod : ∏ k ∈ Finset.range N, (c - C (ζ ^ k) * b) = a ^ N := by
        rw [← poly_pow_sub_pow_eq_prod_roots N hN1 ζ hζ b c, hsub]
      have hpair : ∀ i ∈ Finset.range N, ∀ j ∈ Finset.range N, i ≠ j →
          IsCoprime (c - C (ζ ^ i) * b) (c - C (ζ ^ j) * b) := by
        intro i hi j hj hij
        have hδ : ζ ^ j - ζ ^ i ≠ 0 := sub_ne_zero.mpr fun h =>
          hij (hζ.injOn_pow (Finset.mem_coe.mpr hi) (Finset.mem_coe.mpr hj) h.symm)
        rcases hcop with ⟨u, v, huv⟩
        refine ⟨C (ζ ^ j - ζ ^ i)⁻¹ * (u + v * C (ζ ^ j)),
          -C (ζ ^ j - ζ ^ i)⁻¹ * (u + v * C (ζ ^ i)), ?_⟩
        have h1 : C (ζ ^ j - ζ ^ i)⁻¹ * C (ζ ^ j - ζ ^ i) = (1 : K[X]) := by
          rw [← map_mul, inv_mul_cancel₀ hδ, map_one]
        calc
          C (ζ ^ j - ζ ^ i)⁻¹ * (u + v * C (ζ ^ j)) * (c - C (ζ ^ i) * b) +
              -C (ζ ^ j - ζ ^ i)⁻¹ * (u + v * C (ζ ^ i)) * (c - C (ζ ^ j) * b)
              = (C (ζ ^ j - ζ ^ i)⁻¹ * (C (ζ ^ j) - C (ζ ^ i))) * (u * b + v * c) := by ring
          _ = (C (ζ ^ j - ζ ^ i)⁻¹ * C (ζ ^ j - ζ ^ i)) * (u * b + v * c) := by rw [map_sub]
          _ = 1 * 1 := by rw [h1, huv]
          _ = 1 := one_mul 1
      have hpow_all := poly_exists_pow_of_pairwise_coprime_prod_eq_pow N hN0 (Finset.range N)
        (fun k => c - C (ζ ^ k) * b) hpair ⟨a, hprod⟩
      obtain ⟨u₀, hu₀⟩ := hpow_all 0 (Finset.mem_range.mpr (by omega))
      obtain ⟨u₁, hu₁⟩ := hpow_all 1 (Finset.mem_range.mpr (by omega))
      obtain ⟨u₂, hu₂⟩ := hpow_all 2 (Finset.mem_range.mpr (by omega))
      have hdeg_le : ∀ k : ℕ, ∀ u : K[X], c - C (ζ ^ k) * b = u ^ N → u.natDegree < d := by
        intro k u hu
        have h1 : N * u.natDegree ≤ d := by
          calc
            N * u.natDegree = (u ^ N).natDegree := (Polynomial.natDegree_pow u N).symm
            _ = (c - C (ζ ^ k) * b).natDegree := by rw [← hu]
            _ ≤ max c.natDegree (C (ζ ^ k) * b).natDegree := Polynomial.natDegree_sub_le _ _
            _ ≤ max c.natDegree b.natDegree := max_le_max_left _ (Polynomial.natDegree_C_mul_le _ _)
            _ = d := by rw [max_comm, hdeg_eq]
        nlinarith
      have hu₁_lt : u₁.natDegree < d := hdeg_le 1 u₁ hu₁
      have hu₂_lt : u₂.natDegree < d := hdeg_le 2 u₂ hu₂
      have h0mem : (0 : ℕ) ∈ (Finset.range N : Set ℕ) :=
        Finset.mem_coe.mpr (Finset.mem_range.mpr (by omega))
      have h1mem : (1 : ℕ) ∈ (Finset.range N : Set ℕ) :=
        Finset.mem_coe.mpr (Finset.mem_range.mpr (by omega))
      have h2mem : (2 : ℕ) ∈ (Finset.range N : Set ℕ) :=
        Finset.mem_coe.mpr (Finset.mem_range.mpr (by omega))
      have hc1_ne : ζ ^ 2 - 1 ≠ 0 := sub_ne_zero.mpr fun h => by
        have h20 : (2 : ℕ) = 0 :=
          hζ.injOn_pow h2mem h0mem (by simpa [pow_zero] using h)
        omega
      have hc2_ne : ζ - 1 ≠ 0 := sub_ne_zero.mpr fun h => by
        have h10 : (1 : ℕ) = 0 :=
          hζ.injOn_pow h1mem h0mem (by simpa [pow_one, pow_zero] using h)
        omega
      have helim : C (ζ - ζ ^ 2) * u₀ ^ N + C (ζ ^ 2 - 1) * u₁ ^ N = C (ζ - 1) * u₂ ^ N := by
        rw [← hu₀, ← hu₁, ← hu₂]
        simp only [pow_zero, pow_one, map_sub, map_one, map_pow]
        ring
      have hNpos : 0 < N := by omega
      obtain ⟨r₀, hr₀⟩ := IsAlgClosed.exists_pow_nat_eq (ζ - ζ ^ 2) hNpos
      obtain ⟨r₁, hr₁⟩ := IsAlgClosed.exists_pow_nat_eq (ζ ^ 2 - 1) hNpos
      obtain ⟨r₂, hr₂⟩ := IsAlgClosed.exists_pow_nat_eq (ζ - 1) hNpos
      have hr₁_ne : r₁ ≠ 0 := fun h => hc1_ne (by rw [← hr₁, h, zero_pow hN0])
      have hr₂_ne : r₂ ≠ 0 := fun h => hc2_ne (by rw [← hr₂, h, zero_pow hN0])
      let a' : K[X] := C r₀ * u₀
      let b' : K[X] := C r₁ * u₁
      let c' : K[X] := C r₂ * u₂
      have hferm' : a' ^ N + b' ^ N = c' ^ N := by
        dsimp only [a', b', c']
        rw [mul_pow, mul_pow, mul_pow, ← map_pow, ← map_pow, ← map_pow, hr₀, hr₁, hr₂]
        exact helim
      have hcop_u12 : IsCoprime u₁ u₂ := by
        have hpow_cop : IsCoprime (u₁ ^ N) (u₂ ^ N) := by
          rw [← hu₁, ← hu₂]
          exact hpair 1 (Finset.mem_range.mpr (by omega)) 2 (Finset.mem_range.mpr (by omega)) (by omega)
        rcases hpow_cop with ⟨s, t, hst⟩
        refine ⟨s * u₁ ^ (N - 1), t * u₂ ^ (N - 1), ?_⟩
        have h1 : u₁ ^ (N - 1) * u₁ = u₁ ^ N := by rw [← pow_succ, Nat.sub_add_cancel hN1]
        have h2 : u₂ ^ (N - 1) * u₂ = u₂ ^ N := by rw [← pow_succ, Nat.sub_add_cancel hN1]
        calc
          s * u₁ ^ (N - 1) * u₁ + t * u₂ ^ (N - 1) * u₂
              = s * (u₁ ^ (N - 1) * u₁) + t * (u₂ ^ (N - 1) * u₂) := by ring
          _ = s * u₁ ^ N + t * u₂ ^ N := by rw [h1, h2]
          _ = 1 := hst
      have hcop' : IsCoprime b' c' := by
        dsimp only [b', c']
        rcases hcop_u12 with ⟨s, t, hst⟩
        refine ⟨s * C r₁⁻¹, t * C r₂⁻¹, ?_⟩
        have h1 : C r₁⁻¹ * C r₁ = (1 : K[X]) := by rw [← map_mul, inv_mul_cancel₀ hr₁_ne, map_one]
        have h2 : C r₂⁻¹ * C r₂ = (1 : K[X]) := by rw [← map_mul, inv_mul_cancel₀ hr₂_ne, map_one]
        calc
          s * C r₁⁻¹ * (C r₁ * u₁) + t * C r₂⁻¹ * (C r₂ * u₂)
              = s * (C r₁⁻¹ * C r₁) * u₁ + t * (C r₂⁻¹ * C r₂) * u₂ := by ring
          _ = s * 1 * u₁ + t * 1 * u₂ := by rw [h1, h2]
          _ = s * u₁ + t * u₂ := by ring
          _ = 1 := hst
      have hb'_deg : b'.natDegree = u₁.natDegree := Polynomial.natDegree_C_mul hr₁_ne
      have hc'_deg : c'.natDegree = u₂.natDegree := Polynomial.natDegree_C_mul hr₂_ne
      have hdeg'_lt : max b'.natDegree c'.natDegree < d := by
        rw [hb'_deg, hc'_deg]
        exact max_lt hu₁_lt hu₂_lt
      have hdeg'_ge1 : 1 ≤ max b'.natDegree c'.natDegree := by
        by_contra hlt1
        have hb'0 : u₁.natDegree = 0 := by rw [hb'_deg, hc'_deg] at hlt1; omega
        have hc'0 : u₂.natDegree = 0 := by rw [hb'_deg, hc'_deg] at hlt1; omega
        have h1_0 : (c - C (ζ ^ 1) * b).natDegree = 0 := by
          rw [hu₁, Polynomial.natDegree_pow, hb'0, mul_zero]
        have h2_0 : (c - C (ζ ^ 2) * b).natDegree = 0 := by
          rw [hu₂, Polynomial.natDegree_pow, hc'0, mul_zero]
        have hδ12 : ζ ^ 2 - ζ ^ 1 ≠ 0 := sub_ne_zero.mpr fun h => by
          have h21 : (2 : ℕ) = 1 := hζ.injOn_pow h2mem h1mem h
          omega
        have hb_eq : b = C (ζ ^ 2 - ζ ^ 1)⁻¹ * ((c - C (ζ ^ 1) * b) - (c - C (ζ ^ 2) * b)) := by
          have hinv : C (ζ ^ 2 - ζ ^ 1)⁻¹ * C (ζ ^ 2 - ζ ^ 1) = (1 : K[X]) := by
            rw [← map_mul, inv_mul_cancel₀ hδ12, map_one]
          calc
            b = 1 * b := (one_mul b).symm
            _ = (C (ζ ^ 2 - ζ ^ 1)⁻¹ * C (ζ ^ 2 - ζ ^ 1)) * b := by rw [hinv]
            _ = C (ζ ^ 2 - ζ ^ 1)⁻¹ * ((c - C (ζ ^ 1) * b) - (c - C (ζ ^ 2) * b)) := by
                  rw [map_sub]; ring
        have hc_eq : c = C (ζ ^ 2 - ζ ^ 1)⁻¹ *
            (C (ζ ^ 2) * (c - C (ζ ^ 1) * b) - C (ζ ^ 1) * (c - C (ζ ^ 2) * b)) := by
          have hinv : C (ζ ^ 2 - ζ ^ 1)⁻¹ * C (ζ ^ 2 - ζ ^ 1) = (1 : K[X]) := by
            rw [← map_mul, inv_mul_cancel₀ hδ12, map_one]
          calc
            c = 1 * c := (one_mul c).symm
            _ = (C (ζ ^ 2 - ζ ^ 1)⁻¹ * C (ζ ^ 2 - ζ ^ 1)) * c := by rw [hinv]
            _ = C (ζ ^ 2 - ζ ^ 1)⁻¹ *
                  (C (ζ ^ 2) * (c - C (ζ ^ 1) * b) - C (ζ ^ 1) * (c - C (ζ ^ 2) * b)) := by
                  rw [map_sub]; ring
        have hb_deg0 : b.natDegree = 0 := by
          have hle0 : b.natDegree ≤ 0 := by
            rw [hb_eq]
            refine le_trans (Polynomial.natDegree_C_mul_le _ _) ?_
            refine le_trans (Polynomial.natDegree_sub_le _ _) ?_
            exact max_le (le_of_eq h1_0) (le_of_eq h2_0)
          omega
        have hc_deg0 : c.natDegree = 0 := by
          have hle0 : c.natDegree ≤ 0 := by
            rw [hc_eq]
            refine le_trans (Polynomial.natDegree_C_mul_le _ _) ?_
            refine le_trans (Polynomial.natDegree_sub_le _ _) ?_
            refine max_le (le_trans (Polynomial.natDegree_C_mul_le _ _) (by omega))
              (le_trans (Polynomial.natDegree_C_mul_le _ _) (by omega))
          omega
        have hd0 : d = 0 := by rw [← hdeg_eq, hb_deg0, hc_deg0]; norm_num
        omega
      exact ih (max b'.natDegree c'.natDegree) hdeg'_lt hdeg'_ge1 a' b' c' hcop' rfl hferm'

end CyclotomicPolynomialFermatDescent

/-! ## Section 3: The Three 1-Point Effectivity Walls (Roth, `abc` Pushforward, 1-Var Minkowski) -/

section OnePointEffectivityWalls

/-- **Rational-Map Roth Approximation Collapse:**
for every algebraic degree `e ≥ 3`, ramification order `r ≥ 2`, rational-map degree
`D ≥ e (r - 1) + 1`, and `ε ≥ 0`, the pushed-forward approximation exponent collapses to
`r (2 + ε) / D ≤ 1 + ε / 2` (strictly `< 2` for `ε < 2`). -/
theorem rational_map_roth_exponent_collapse (e r D : ℕ) (he : 3 ≤ e) (hr : 2 ≤ r)
    (hD : e * (r - 1) + 1 ≤ D) (ε : ℝ) (hε : 0 ≤ ε) :
    ((r : ℝ) * (2 + ε)) / (D : ℝ) ≤ 1 + ε / 2 := by
  have h2r_le_D : 2 * r ≤ D := by
    have : 3 * (r - 1) + 1 ≤ e * (r - 1) + 1 :=
      Nat.add_le_add_right (Nat.mul_le_mul_right (r - 1) he) 1
    omega
  have hD_pos : (0 : ℝ) < (D : ℝ) := by
    have : 0 < D := by omega
    exact_mod_cast this
  have h2r_real : 2 * (r : ℝ) ≤ (D : ℝ) := by exact_mod_cast h2r_le_D
  rw [div_le_iff₀ hD_pos]
  nlinarith

/-- **Riemann–Hurwitz `abc` Pushforward Quality Ceiling:**
for every rational map `ℙ¹ → ℙ¹` of degree `D ≥ 2` and every `abc` quality `q > 1`,
`D / (D - 1 + 1 / q) < q` and `< D / (D - 1) ≤ 2`. -/
theorem pushforward_abc_quality_ceiling (D : ℕ) (hD : 2 ≤ D) (q : ℝ) (hq : 1 < q) :
    (D : ℝ) / ((D : ℝ) - 1 + 1 / q) < q ∧
    (D : ℝ) / ((D : ℝ) - 1 + 1 / q) < (D : ℝ) / ((D : ℝ) - 1) ∧
    (D : ℝ) / ((D : ℝ) - 1) ≤ 2 := by
  have hD_real : (2 : ℝ) ≤ (D : ℝ) := by exact_mod_cast hD
  have hD1_pos : (0 : ℝ) < (D : ℝ) - 1 := by linarith
  have hq_pos : (0 : ℝ) < q := by linarith
  have hinv_pos : (0 : ℝ) < 1 / q := by positivity
  have hden_pos : (0 : ℝ) < (D : ℝ) - 1 + 1 / q := by linarith
  refine ⟨?_, ?_, ?_⟩
  · rw [div_lt_iff₀ hden_pos]
    have hmul : q * ((D : ℝ) - 1 + 1 / q) = ((D : ℝ) - 1) * q + 1 := by
      field_simp [hq_pos.ne']
    rw [hmul]
    nlinarith
  · exact div_lt_div_of_pos_left (by linarith) hD1_pos (by linarith)
  · rw [div_le_iff₀ hD1_pos]
    linarith

/-- **1-Variable Minkowski Threshold Collision:**
for every `1 ≤ j ≤ k`, `1 ≤ j * k / (k + 1 - j)`. -/
theorem minkowski_1var_threshold_collision (j k : ℕ) (hj : 1 ≤ j) (hjk : j ≤ k) :
    (1 : ℝ) ≤ ((j : ℝ) * (k : ℝ)) / ((k : ℝ) + 1 - (j : ℝ)) := by
  have hden_pos : (0 : ℝ) < (k : ℝ) + 1 - (j : ℝ) := by
    have : (j : ℝ) ≤ (k : ℝ) := by exact_mod_cast hjk
    linarith
  have hle : k + 1 - j ≤ j * k := by
    have h1 : k + 1 ≤ j * k + j := by
      have : 1 * (k + 1) ≤ j * (k + 1) := Nat.mul_le_mul_right (k + 1) hj
      linarith
    omega
  rw [le_div_iff₀ hden_pos, one_mul]
  have hreal : ((k + 1 - j : ℕ) : ℝ) ≤ ((j * k : ℕ) : ℝ) := by exact_mod_cast hle
  have hcast : ((k + 1 - j : ℕ) : ℝ) = (k : ℝ) + 1 - (j : ℝ) := by
    rw [Nat.cast_sub (by omega : j ≤ k + 1), Nat.cast_add, Nat.cast_one]
  simpa [hcast, Nat.cast_mul] using hreal

/-- **Trivial Power `(y X - x)^j` Infiltration Witness:**
for every `x, y, α ∈ ℝ` (`y ≠ 0`) and `j ≥ 1`, `Q(X) = (C y * X - C x)^j` vanishes at `x / y`
while evaluating at `α` to `y^j (α - x / y)^j`. -/
theorem minkowski_trivial_power_infiltration (x y α : ℝ) (hy : y ≠ 0) (j : ℕ) (hj : 1 ≤ j) :
    let Q : ℝ[X] := (C y * X - C x) ^ j
    Polynomial.eval (x / y) Q = 0 ∧
    |Polynomial.eval α Q| = |y| ^ j * |α - x / y| ^ j := by
  dsimp only
  constructor
  · simp [mul_div_cancel₀ _ hy, zero_pow (by omega : j ≠ 0)]
  · simp only [eval_pow, eval_sub, eval_mul, eval_C, eval_X, abs_pow]
    rw [← mul_pow, ← abs_mul]
    congr 1
    congr 1
    field_simp [hy]

end OnePointEffectivityWalls

/-! ## Section 4: Thickness–Conductance Cauchy–Schwarz Duality & Asymptotic-Fermat Crush -/

section ThicknessConductanceDuality

/-- **Global Thickness–Conductance Cauchy–Schwarz Duality:**
for every finite set of bad primes `S` with weights `N l ≥ 0`, node sets `E l`, and positive node
thicknesses `m l q > 0`, `(∑ |E l| N_l)² ≤ (∑ m_{l,q} N_l) · (∑ (1 / m_{l,q}) N_l)`. -/
theorem thickness_conductance_cauchy_schwarz {ι κ : Type*} (S : Finset ι) (E : ι → Finset κ)
    (N : ι → ℝ) (m : ι → κ → ℝ) (hN : ∀ l ∈ S, 0 ≤ N l)
    (hm : ∀ l ∈ S, ∀ q ∈ E l, 0 < m l q) :
    (∑ l ∈ S, ((E l).card : ℝ) * N l) ^ 2 ≤
      (∑ l ∈ S, ∑ q ∈ E l, m l q * N l) * (∑ l ∈ S, ∑ q ∈ E l, (1 / m l q) * N l) := by
  let T : Finset (Σ _ : ι, κ) := S.sigma E
  have h1 : ∑ l ∈ S, ((E l).card : ℝ) * N l =
      ∑ p ∈ T, Real.sqrt (m p.1 p.2 * N p.1) * Real.sqrt ((1 / m p.1 p.2) * N p.1) := by
    rw [Finset.sum_sigma]
    refine Finset.sum_congr rfl fun l hl => ?_
    have hNl : 0 ≤ N l := hN l hl
    have hinner : ∑ q ∈ E l, Real.sqrt (m l q * N l) * Real.sqrt ((1 / m l q) * N l) =
        ∑ _q ∈ E l, N l := by
      refine Finset.sum_congr rfl fun q hq => ?_
      have hmlq : 0 < m l q := hm l hl q hq
      rw [← Real.sqrt_mul (mul_nonneg hmlq.le hNl)]
      have hprod : m l q * N l * (1 / m l q * N l) = N l * N l := by
        field_simp [hmlq.ne']
      rw [hprod, Real.sqrt_mul_self hNl]
    rw [hinner, Finset.sum_const, nsmul_eq_mul]
  have h2 : ∑ l ∈ S, ∑ q ∈ E l, m l q * N l =
      ∑ p ∈ T, Real.sqrt (m p.1 p.2 * N p.1) ^ 2 := by
    rw [Finset.sum_sigma]
    refine Finset.sum_congr rfl fun l hl => Finset.sum_congr rfl fun q hq => ?_
    exact (Real.sq_sqrt (mul_nonneg (hm l hl q hq).le (hN l hl))).symm
  have h3 : ∑ l ∈ S, ∑ q ∈ E l, (1 / m l q) * N l =
      ∑ p ∈ T, Real.sqrt ((1 / m p.1 p.2) * N p.1) ^ 2 := by
    rw [Finset.sum_sigma]
    refine Finset.sum_congr rfl fun l hl => Finset.sum_congr rfl fun q hq => ?_
    have hmlq : 0 < m l q := hm l hl q hq
    have hinv : 0 ≤ 1 / m l q := by positivity
    exact (Real.sq_sqrt (mul_nonneg hinv (hN l hl))).symm
  rw [h1, h2, h3]
  exact Finset.sum_mul_sq_le_sq_mul_sq T
    (fun p => Real.sqrt (m p.1 p.2 * N p.1))
    (fun p => Real.sqrt ((1 / m p.1 p.2) * N p.1))

/-- **Asymptotic-Fermat Orbifold Crush:**
whenever every node has thickness `m l q ≥ mMin > 0` and orbifold BMY holds (`δ ≤ M · Σ_cond + A`),
`(mMin - M / mMin) * (∑ |E l| N_l) ≤ A`. -/
theorem asymptotic_fermat_orbifold_crush {ι κ : Type*} (S : Finset ι) (E : ι → Finset κ)
    (N : ι → ℝ) (m : ι → κ → ℝ) (mMin M A : ℝ) (hN : ∀ l ∈ S, 0 ≤ N l)
    (hmMin : 0 < mMin) (hM : 0 ≤ M) (hm : ∀ l ∈ S, ∀ q ∈ E l, mMin ≤ m l q)
    (hBMY : ∑ l ∈ S, ∑ q ∈ E l, m l q * N l ≤
      M * (∑ l ∈ S, ∑ q ∈ E l, (1 / m l q) * N l) + A) :
    (mMin - M / mMin) * (∑ l ∈ S, ((E l).card : ℝ) * N l) ≤ A := by
  have hlow : mMin * (∑ l ∈ S, ((E l).card : ℝ) * N l) ≤
      ∑ l ∈ S, ∑ q ∈ E l, m l q * N l := by
    rw [Finset.mul_sum]
    refine Finset.sum_le_sum fun l hl => ?_
    have hNl := hN l hl
    have hinner : mMin * (((E l).card : ℝ) * N l) = ∑ _q ∈ E l, mMin * N l := by
      rw [Finset.sum_const, nsmul_eq_mul]; ring
    rw [hinner]
    exact Finset.sum_le_sum fun q hq => mul_le_mul_of_nonneg_right (hm l hl q hq) hNl
  have hhigh : ∑ l ∈ S, ∑ q ∈ E l, (1 / m l q) * N l ≤
      (1 / mMin) * (∑ l ∈ S, ((E l).card : ℝ) * N l) := by
    rw [Finset.mul_sum]
    refine Finset.sum_le_sum fun l hl => ?_
    have hNl := hN l hl
    have hinner : (1 / mMin) * (((E l).card : ℝ) * N l) = ∑ _q ∈ E l, (1 / mMin) * N l := by
      rw [Finset.sum_const, nsmul_eq_mul]; ring
    rw [hinner]
    refine Finset.sum_le_sum fun q hq => mul_le_mul_of_nonneg_right ?_ hNl
    exact one_div_le_one_div_of_le hmMin (hm l hl q hq)
  have hMmul := mul_le_mul_of_nonneg_left hhigh hM
  have hrew :
      M * ((1 / mMin) * (∑ l ∈ S, ((E l).card : ℝ) * N l)) =
        (M / mMin) * (∑ l ∈ S, ((E l).card : ℝ) * N l) := by
    ring
  linarith

end ThicknessConductanceDuality

/-! ## Section 5: Generalized Orbifold Base-Change Envelope & Exact `C = 4` vs. `C = 3` `δ`-Cancellation -/

section OrbifoldBaseChangeEnvelope

/-- Piecewise-hyperbolic conductance-to-curvature function `rho(g, s)` of orbifold
Bogomolov–Miyaoka–Yau (`C = 3` Miyaoka–Langer). -/
noncomputable def bmyRho (g : ℕ) (s : ℝ) : ℝ :=
  if 3 * s ≤ (g : ℝ) - 1 then 3 * s else 2 * (g : ℝ) - 2 - ((g : ℝ) - 1) ^ 2 / (3 * s)

/-- Generalized orbifold Chern-ratio bound `rho_C(g, s)` for any Chern-ratio constant `C > 2`
(`C = 3` recovers Miyaoka–Langer `bmyRho`; `C = 4` gives Bogomolov `4 c₂^orb`). -/
noncomputable def bmyRhoC (C : ℝ) (g : ℕ) (s : ℝ) : ℝ :=
  if C * s ≤ (C - 2) * ((g : ℝ) - 1) then
    C * s
  else
    2 * (C - 2) * ((g : ℝ) - 1) - ((C - 2) * ((g : ℝ) - 1)) ^ 2 / (C * s)

/-- Exact specialization: at `C = 3`, `bmyRhoC 3 g s` equals `bmyRho g s`. -/
theorem bmyRhoC_three_eq_bmyRho (g : ℕ) (s : ℝ) :
    bmyRhoC 3 g s = bmyRho g s := by
  unfold bmyRhoC bmyRho
  have h1 : ((3 : ℝ) - 2) * ((g : ℝ) - 1) = (g : ℝ) - 1 := by ring
  rw [h1]
  split_ifs <;> ring

/-- **Exact Variational Characterization of `bmyRhoC C g s` for Every `C > 2`:**
`bmyRhoC C g s = min_{α ∈ [0, 1]} (2 (C - 2) (g - 1) (1 - α) + C s α²)`. -/
theorem bmyRhoC_eq_min_orbifold_interp (C : ℝ) (hC : 2 < C) (g : ℕ) (hg : 2 ≤ g)
    (s : ℝ) (hs : 0 < s) :
    (∀ α ∈ Set.Icc (0 : ℝ) 1,
      bmyRhoC C g s ≤ 2 * (C - 2) * ((g : ℝ) - 1) * (1 - α) + C * s * α ^ 2) ∧
    (∃ α ∈ Set.Icc (0 : ℝ) 1,
      bmyRhoC C g s = 2 * (C - 2) * ((g : ℝ) - 1) * (1 - α) + C * s * α ^ 2) := by
  have hC0 : 0 < C := by linarith
  have hC2 : 0 < C - 2 := by linarith
  have hg1 : (1 : ℝ) ≤ (g : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (g : ℝ) := by exact_mod_cast hg
    linarith
  have hM_pos : 0 < (C - 2) * ((g : ℝ) - 1) := by positivity
  have hK_pos : 0 < C * s := by positivity
  unfold bmyRhoC
  split_ifs with hle
  · refine ⟨fun α hα => ?_, ⟨1, ⟨by norm_num, le_rfl⟩, by ring⟩⟩
    have hdiff :
        (2 * (C - 2) * ((g : ℝ) - 1) * (1 - α) + C * s * α ^ 2) - C * s =
          (1 - α) * (2 * ((C - 2) * ((g : ℝ) - 1) - C * s) + C * s * (1 - α)) := by ring
    have h1a : 0 ≤ 1 - α := sub_nonneg.mpr hα.2
    have hinner : 0 ≤ 2 * ((C - 2) * ((g : ℝ) - 1) - C * s) + C * s * (1 - α) := by nlinarith
    linarith [mul_nonneg h1a hinner]
  · have hgt : (C - 2) * ((g : ℝ) - 1) < C * s := lt_of_not_ge hle
    refine ⟨fun α _ => ?_,
      ⟨((C - 2) * ((g : ℝ) - 1)) / (C * s),
        ⟨by positivity, (div_le_one hK_pos).mpr hgt.le⟩, ?_⟩⟩
    · have hcomp :
          (2 * (C - 2) * ((g : ℝ) - 1) * (1 - α) + C * s * α ^ 2) -
            (2 * (C - 2) * ((g : ℝ) - 1) - ((C - 2) * ((g : ℝ) - 1)) ^ 2 / (C * s)) =
          (C * s * α - (C - 2) * ((g : ℝ) - 1)) ^ 2 / (C * s) := by
        field_simp [hK_pos.ne']
        ring
      have hnn : 0 ≤ (C * s * α - (C - 2) * ((g : ℝ) - 1)) ^ 2 / (C * s) := by positivity
      linarith
    · field_simp [hK_pos.ne']
      ring

/-- **Base-Change Envelope Theorem:**
pulling back a pure no-boundary orbifold bound along a tame base change of local ramification
index `e ≥ 1` produces the `α = 1 / e` variational envelope of `bmyRhoC C g s`. -/
theorem bmyRhoC_base_change_envelope (C : ℝ) (hC : 2 < C) (g : ℕ) (hg : 2 ≤ g)
    (s : ℝ) (hs : 0 < s) (e : ℝ) (he : 1 ≤ e) :
    bmyRhoC C g s ≤
      (C - 2) * (2 * (g : ℝ) - 2) * (1 - 1 / e) + (1 / e) * (C * (s / e)) := by
  have he_pos : 0 < e := by linarith
  have hmem : (1 / e : ℝ) ∈ Set.Icc (0 : ℝ) 1 := ⟨by positivity, (div_le_one he_pos).mpr he⟩
  have hle := (bmyRhoC_eq_min_orbifold_interp C hC g hg s hs).1 (1 / e) hmem
  have hrew :
      2 * (C - 2) * ((g : ℝ) - 1) * (1 - 1 / e) + C * s * (1 / e) ^ 2 =
        (C - 2) * (2 * (g : ℝ) - 2) * (1 - 1 / e) + (1 / e) * (C * (s / e)) := by
    field_simp [he_pos.ne']
  linarith

/-- **Exact `δ`-Cancellation Equivalence Inside `c₁² ≤ C · c₂^orb`:**
the node-thickness sum `δ l` cancels identically between the minimal-resolution Euler number and
the `A_{m_q - 1}` orbifold saving `δ l - α l ^ 2 * s l`. -/
theorem orbifold_delta_cancellation_equiv {ι : Type*} (S : Finset ι) (C : ℝ) (g : ℕ) (κ Δ : ℝ)
    (N δ s α : ι → ℝ) :
    (κ + 4 * ((g : ℝ) - 1) * Δ + ∑ l ∈ S, 2 * (2 * (g : ℝ) - 2) * (1 - α l) * N l ≤
      C * ((2 * (g : ℝ) - 2) * Δ +
        ∑ l ∈ S, ((2 * (g : ℝ) - 2) * (1 - α l) + δ l - (δ l - α l ^ 2 * s l)) * N l)) ↔
    (κ ≤ (C - 2) * (2 * (g : ℝ) - 2) * Δ +
      ∑ l ∈ S, (2 * (C - 2) * ((g : ℝ) - 1) * (1 - α l) + C * s l * α l ^ 2) * N l) := by
  have hsum :
      C * (∑ l ∈ S, ((2 * (g : ℝ) - 2) * (1 - α l) + δ l - (δ l - α l ^ 2 * s l)) * N l) -
        ∑ l ∈ S, 2 * (2 * (g : ℝ) - 2) * (1 - α l) * N l =
      ∑ l ∈ S, (2 * (C - 2) * ((g : ℝ) - 1) * (1 - α l) + C * s l * α l ^ 2) * N l := by
    rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun l _ => ?_
    ring
  have hΔ :
      C * ((2 * (g : ℝ) - 2) * Δ) - 4 * ((g : ℝ) - 1) * Δ =
        (C - 2) * (2 * (g : ℝ) - 2) * Δ := by ring
  constructor <;> intro h <;> linarith

/-- **Bogomolov `C = 4` ⇒ Exact `SlopeTwo` vs. Miyaoka `C = 3` ⇒ Exact `SlopeOne`:**
specializing `orbifold_delta_cancellation_equiv` to `α = 0` separates `C = 4` (`2(2g - 2)`) from
`C = 3` (`2g - 2`). -/
theorem bogomolov_four_vs_miyaoka_three_slopes {ι : Type*} (S : Finset ι) (g : ℕ) (κ Δ : ℝ)
    (N δ s : ι → ℝ) :
    ((κ + 4 * ((g : ℝ) - 1) * Δ + ∑ l ∈ S, 2 * (2 * (g : ℝ) - 2) * N l ≤
        4 * ((2 * (g : ℝ) - 2) * Δ + ∑ l ∈ S, (2 * (g : ℝ) - 2) * N l)) ↔
      (κ ≤ 2 * (2 * (g : ℝ) - 2) * (Δ + ∑ l ∈ S, N l))) ∧
    ((κ + 4 * ((g : ℝ) - 1) * Δ + ∑ l ∈ S, 2 * (2 * (g : ℝ) - 2) * N l ≤
        3 * ((2 * (g : ℝ) - 2) * Δ + ∑ l ∈ S, (2 * (g : ℝ) - 2) * N l)) ↔
      (κ ≤ (2 * (g : ℝ) - 2) * (Δ + ∑ l ∈ S, N l))) := by
  have h4 := orbifold_delta_cancellation_equiv S 4 g κ Δ N δ s (fun _ => 0)
  have h3 := orbifold_delta_cancellation_equiv S 3 g κ Δ N δ s (fun _ => 0)
  have hsum4 :
      ∑ l ∈ S, (2 * ((4 : ℝ) - 2) * ((g : ℝ) - 1) * (1 - 0) + 4 * s l * 0 ^ 2) * N l =
        2 * (2 * (g : ℝ) - 2) * ∑ l ∈ S, N l := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun l _ => ?_
    ring
  have hsum3 :
      ∑ l ∈ S, (2 * ((3 : ℝ) - 2) * ((g : ℝ) - 1) * (1 - 0) + 3 * s l * 0 ^ 2) * N l =
        (2 * (g : ℝ) - 2) * ∑ l ∈ S, N l := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun l _ => ?_
    ring
  have hsimp_lhs :
      ∀ l, ((2 * (g : ℝ) - 2) * (1 - (0 : ℝ)) + δ l - (δ l - (0 : ℝ) ^ 2 * s l)) * N l =
        (2 * (g : ℝ) - 2) * N l := fun l => by ring
  have hsimp_2 :
      ∀ l, 2 * (2 * (g : ℝ) - 2) * (1 - (0 : ℝ)) * N l = 2 * (2 * (g : ℝ) - 2) * N l :=
    fun l => by ring
  simp only [hsimp_lhs, hsimp_2] at h4 h3
  rw [hsum4] at h4
  rw [hsum3] at h3
  constructor
  · simpa [show ((4 : ℝ) - 2) * (2 * (g : ℝ) - 2) * Δ + 2 * (2 * (g : ℝ) - 2) * ∑ l ∈ S, N l =
      2 * (2 * (g : ℝ) - 2) * (Δ + ∑ l ∈ S, N l) by ring] using h4
  · simpa [show ((3 : ℝ) - 2) * (2 * (g : ℝ) - 2) * Δ + (2 * (g : ℝ) - 2) * ∑ l ∈ S, N l =
      (2 * (g : ℝ) - 2) * (Δ + ∑ l ∈ S, N l) by ring] using h3

end OrbifoldBaseChangeEnvelope

/-! ## Section 6: Arithmetic `A_{m-1}` Quotient Chart Over Any Commutative Ring (`R_m ↪ R_1` & `μ_m`) -/

section ArithmeticASingularityChart

/-- The local thickness-`m` nodal ring `R[u, v] / (u v - p^m)` over an arbitrary commutative ring `R`. -/
abbrev NodeRingA (R : Type*) [CommRing R] (p : R) (m : ℕ) : Type _ :=
  MvPolynomial (Fin 2) R ⧸ Ideal.span {MvPolynomial.X (0 : Fin 2) * MvPolynomial.X 1 - MvPolynomial.C (p ^ m)}

/-- **Exact Algebraic Divisibility for the `A_{m-1}` Quotient Chart:**
over every commutative ring `R`, `(x y - p) ∣ (x^m y^m - p^m)`. -/
theorem aSingularity_quotient_poly_dvd (R : Type*) [CommRing R] (p : R) (m : ℕ) :
    (MvPolynomial.X (0 : Fin 2) * MvPolynomial.X 1 - MvPolynomial.C p) ∣
      (MvPolynomial.X (0 : Fin 2) ^ m * MvPolynomial.X 1 ^ m - MvPolynomial.C (p ^ m)) := by
  have hpow :
      MvPolynomial.X (0 : Fin 2) ^ m * MvPolynomial.X 1 ^ m - MvPolynomial.C (p ^ m) =
        (MvPolynomial.X (0 : Fin 2) * MvPolynomial.X 1) ^ m - (MvPolynomial.C p) ^ m := by
    rw [mul_pow, map_pow]
  rw [hpow]
  exact sub_dvd_pow_sub_pow _ _ m

/-- **Arithmetic `A_{m-1}` Quotient Map `R[u, v]/(u v - p^m) → R[x, y]/(x y - p)`:**
sends `u ↦ x^m`, `v ↦ y^m` directly over `R` without base change. -/
noncomputable def aSingularityQuotientMap (R : Type*) [CommRing R] (p : R) (m : ℕ) :
    NodeRingA R p m →ₐ[R] NodeRingA R p 1 := by
  let I1 : Ideal (MvPolynomial (Fin 2) R) :=
    Ideal.span {MvPolynomial.X (0 : Fin 2) * MvPolynomial.X 1 - MvPolynomial.C (p ^ 1)}
  let φ : MvPolynomial (Fin 2) R →ₐ[R] NodeRingA R p 1 :=
    (Ideal.Quotient.mkₐ R I1).comp
      (MvPolynomial.aeval (R := R) ![MvPolynomial.X (0 : Fin 2) ^ m, MvPolynomial.X (1 : Fin 2) ^ m])
  refine Ideal.Quotient.liftₐ
    (Ideal.span {MvPolynomial.X (0 : Fin 2) * MvPolynomial.X 1 - MvPolynomial.C (p ^ m)}) φ ?_
  intro f hf
  rw [Ideal.mem_span_singleton] at hf
  rcases hf with ⟨q, rfl⟩
  rw [map_mul]
  suffices hgen : φ (MvPolynomial.X (0 : Fin 2) * MvPolynomial.X 1 - MvPolynomial.C (p ^ m)) = 0 by
    rw [hgen, zero_mul]
  simp only [φ, AlgHom.comp_apply, map_sub, map_mul, MvPolynomial.aeval_X, MvPolynomial.aeval_C,
    Matrix.cons_val_zero, Matrix.cons_val_one, Ideal.Quotient.mkₐ_eq_mk]
  change Ideal.Quotient.mk I1
      (MvPolynomial.X (0 : Fin 2) ^ m * MvPolynomial.X 1 ^ m - MvPolynomial.C (p ^ m)) = 0
  rw [Ideal.Quotient.eq_zero_iff_mem, Ideal.mem_span_singleton]
  simpa [pow_one] using aSingularity_quotient_poly_dvd R p m

/-- **The `μ_m` Local Deck Transformation `(x, y) ↦ (ζ x, ζ^(m - 1) y)` on `R[x, y]/(x y - p)`:**
preserves `x y = p` identically whenever `ζ^m = 1` and `m ≥ 1`. -/
noncomputable def aSingularityMuAction (R : Type*) [CommRing R] (p : R) (m : ℕ) (hm : 1 ≤ m)
    (ζ : R) (hζ : ζ ^ m = 1) : NodeRingA R p 1 →ₐ[R] NodeRingA R p 1 := by
  let I1 : Ideal (MvPolynomial (Fin 2) R) :=
    Ideal.span {MvPolynomial.X (0 : Fin 2) * MvPolynomial.X 1 - MvPolynomial.C (p ^ 1)}
  let ψ : MvPolynomial (Fin 2) R →ₐ[R] NodeRingA R p 1 :=
    (Ideal.Quotient.mkₐ R I1).comp
      (MvPolynomial.aeval (R := R)
        ![MvPolynomial.C ζ * MvPolynomial.X (0 : Fin 2),
          MvPolynomial.C (ζ ^ (m - 1)) * MvPolynomial.X (1 : Fin 2)])
  refine Ideal.Quotient.liftₐ I1 ψ ?_
  intro f hf
  rw [Ideal.mem_span_singleton] at hf
  rcases hf with ⟨q, rfl⟩
  rw [map_mul]
  suffices hgen : ψ (MvPolynomial.X (0 : Fin 2) * MvPolynomial.X 1 - MvPolynomial.C (p ^ 1)) = 0 by
    rw [hgen, zero_mul]
  have hζ_mul : ζ * ζ ^ (m - 1) = 1 := by
    rw [← pow_succ', Nat.sub_add_cancel hm, hζ]
  simp only [ψ, AlgHom.comp_apply, map_sub, map_mul, MvPolynomial.aeval_X, MvPolynomial.aeval_C,
    Matrix.cons_val_zero, Matrix.cons_val_one, Ideal.Quotient.mkₐ_eq_mk]
  have hrew :
      (MvPolynomial.C ζ * MvPolynomial.X (0 : Fin 2)) *
          (MvPolynomial.C (ζ ^ (m - 1)) * MvPolynomial.X 1) - MvPolynomial.C (p ^ 1) =
        MvPolynomial.X (0 : Fin 2) * MvPolynomial.X 1 - MvPolynomial.C (p ^ 1) := by
    calc
      (MvPolynomial.C ζ * MvPolynomial.X (0 : Fin 2)) *
          (MvPolynomial.C (ζ ^ (m - 1)) * MvPolynomial.X 1) - MvPolynomial.C (p ^ 1)
          = (MvPolynomial.C ζ * MvPolynomial.C (ζ ^ (m - 1))) *
              (MvPolynomial.X (0 : Fin 2) * MvPolynomial.X 1) - MvPolynomial.C (p ^ 1) := by ring
      _ = MvPolynomial.C (ζ * ζ ^ (m - 1)) *
              (MvPolynomial.X (0 : Fin 2) * MvPolynomial.X 1) - MvPolynomial.C (p ^ 1) := by
            rw [← map_mul]
      _ = MvPolynomial.X (0 : Fin 2) * MvPolynomial.X 1 - MvPolynomial.C (p ^ 1) := by
            rw [hζ_mul, map_one, one_mul]
  change Ideal.Quotient.mk I1
      ((MvPolynomial.C ζ * MvPolynomial.X (0 : Fin 2)) *
          (MvPolynomial.C (ζ ^ (m - 1)) * MvPolynomial.X 1) - MvPolynomial.C (p ^ 1)) = 0
  rw [hrew, Ideal.Quotient.eq_zero_iff_mem]
  exact Ideal.subset_span rfl

/-- **Exact `μ_m`-Invariance of the Arithmetic `A_{m-1}` Quotient Chart:**
every element in the image of `R[u, v]/(u v - p^m) → R[x, y]/(x y - p)` is fixed pointwise by
`(x, y) ↦ (ζ x, ζ^(m - 1) y)` for every `m`-th root of unity `ζ ∈ R`. -/
theorem aSingularityQuotientMap_is_mu_invariant (R : Type*) [CommRing R] (p : R) (m : ℕ)
    (hm : 1 ≤ m) (ζ : R) (hζ : ζ ^ m = 1) (z : NodeRingA R p m) :
    aSingularityMuAction R p m hm ζ hζ (aSingularityQuotientMap R p m z) =
      aSingularityQuotientMap R p m z := by
  let Im : Ideal (MvPolynomial (Fin 2) R) :=
    Ideal.span {MvPolynomial.X (0 : Fin 2) * MvPolynomial.X 1 - MvPolynomial.C (p ^ m)}
  let I1 : Ideal (MvPolynomial (Fin 2) R) :=
    Ideal.span {MvPolynomial.X (0 : Fin 2) * MvPolynomial.X 1 - MvPolynomial.C (p ^ 1)}
  have hQmk : ∀ f : MvPolynomial (Fin 2) R,
      aSingularityQuotientMap R p m (Ideal.Quotient.mk Im f) =
        Ideal.Quotient.mk I1
          (MvPolynomial.aeval (R := R)
            ![MvPolynomial.X (0 : Fin 2) ^ m, MvPolynomial.X (1 : Fin 2) ^ m] f) := fun _ => rfl
  have hMmk : ∀ g : MvPolynomial (Fin 2) R,
      aSingularityMuAction R p m hm ζ hζ (Ideal.Quotient.mk I1 g) =
        Ideal.Quotient.mk I1
          (MvPolynomial.aeval (R := R)
            ![MvPolynomial.C ζ * MvPolynomial.X (0 : Fin 2),
              MvPolynomial.C (ζ ^ (m - 1)) * MvPolynomial.X (1 : Fin 2)] g) := fun _ => rfl
  let lhs : MvPolynomial (Fin 2) R →ₐ[R] NodeRingA R p 1 :=
    (aSingularityMuAction R p m hm ζ hζ).comp
      ((aSingularityQuotientMap R p m).comp (Ideal.Quotient.mkₐ R Im))
  let rhs : MvPolynomial (Fin 2) R →ₐ[R] NodeRingA R p 1 :=
    (aSingularityQuotientMap R p m).comp (Ideal.Quotient.mkₐ R Im)
  have hEq : lhs = rhs := by
    apply MvPolynomial.algHom_ext
    intro i
    fin_cases i
    · change aSingularityMuAction R p m hm ζ hζ
          (aSingularityQuotientMap R p m (Ideal.Quotient.mk Im (MvPolynomial.X (0 : Fin 2)))) =
        aSingularityQuotientMap R p m (Ideal.Quotient.mk Im (MvPolynomial.X (0 : Fin 2)))
      rw [hQmk, MvPolynomial.aeval_X, Matrix.cons_val_zero, hMmk, map_pow, MvPolynomial.aeval_X,
        Matrix.cons_val_zero, mul_pow, ← map_pow, hζ, map_one, one_mul]
    · change aSingularityMuAction R p m hm ζ hζ
          (aSingularityQuotientMap R p m (Ideal.Quotient.mk Im (MvPolynomial.X (1 : Fin 2)))) =
        aSingularityQuotientMap R p m (Ideal.Quotient.mk Im (MvPolynomial.X (1 : Fin 2)))
      have hζpow : (ζ ^ (m - 1)) ^ m = 1 := by
        rw [← pow_mul, mul_comm, pow_mul, hζ, one_pow]
      rw [hQmk, MvPolynomial.aeval_X, Matrix.cons_val_one, Matrix.cons_val_zero, hMmk, map_pow,
        MvPolynomial.aeval_X, Matrix.cons_val_one, Matrix.cons_val_zero, mul_pow, ← map_pow,
        hζpow, map_one, one_mul]
  rcases Ideal.Quotient.mk_surjective z with ⟨f, rfl⟩
  exact AlgHom.congr_fun hEq f

end ArithmeticASingularityChart

/-! ## Section 7: Tame Conservation of `rad_F(x) + d_F`, Fermat-Lift Slope Transfer & Graph Trap -/

section TameConservationAndFermatLift

/-- **Exact Tame Base-Change Conservation Law for `Φ(F, x) = rad_F(x) + d_F`:**
under any finite extension `E / F` tamely ramified above `v` with ramification indices `e w` and
residue degrees `f w` satisfying `∑ e w * f w = D`, the radical loss and discriminant gain sum
identically to `N`. -/
theorem tame_rad_plus_disc_conservation {ι : Type*} (W : Finset ι) (D N : ℝ) (hD : D ≠ 0)
    (e f : ι → ℝ) (hfund : ∑ w ∈ W, e w * f w = D) :
    (∑ w ∈ W, (f w / D)) * N + (∑ w ∈ W, (f w * (e w - 1) / D)) * N = N := by
  have hsum : ∑ w ∈ W, (f w / D) + ∑ w ∈ W, (f w * (e w - 1) / D) = 1 := by
    rw [← Finset.sum_add_distrib]
    have hterm : ∀ w, f w / D + f w * (e w - 1) / D = (e w * f w) / D := fun w => by ring
    simp only [hterm, ← Finset.sum_div, hfund, div_self hD]
  calc
    (∑ w ∈ W, (f w / D)) * N + (∑ w ∈ W, (f w * (e w - 1) / D)) * N
        = (∑ w ∈ W, (f w / D) + ∑ w ∈ W, (f w * (e w - 1) / D)) * N := by ring
    _ = 1 * N := by rw [hsum]
    _ = N := one_mul N

/-- **Exact Fermat-Lift Slope Transfer:**
for every `n ≥ 4` and slope `A ≥ 0`, a canonical height bound `((n - 3) / n) h_x ≤ A d_L + B`
combined with `d_L ≤ d_F + ((n - 1) / n) rad_x + W_n` yields `abc` with slope
`A (n - 1) / (n - 3)` on `rad_x` and `A n / (n - 3)` on `d_F`. -/
theorem fermat_lift_slope_transfer (n : ℕ) (hn : 4 ≤ n) (A hx radx dF dL Wn B : ℝ)
    (hA : 0 ≤ A)
    (hK : (((n : ℝ) - 3) / (n : ℝ)) * hx ≤ A * dL + B)
    (hD : dL ≤ dF + (((n : ℝ) - 1) / (n : ℝ)) * radx + Wn) :
    hx ≤ A * (((n : ℝ) - 1) / ((n : ℝ) - 3)) * radx +
      A * ((n : ℝ) / ((n : ℝ) - 3)) * dF + ((n : ℝ) / ((n : ℝ) - 3)) * (A * Wn + B) := by
  have hn_real : (4 : ℝ) ≤ (n : ℝ) := by exact_mod_cast hn
  have hn_pos : (0 : ℝ) < (n : ℝ) := by linarith
  have hn3_pos : (0 : ℝ) < (n : ℝ) - 3 := by linarith
  have h1 : (((n : ℝ) - 3) / (n : ℝ)) * hx ≤
      A * (dF + (((n : ℝ) - 1) / (n : ℝ)) * radx + Wn) + B := by
    have := mul_le_mul_of_nonneg_left hD hA
    linarith
  have hscale : 0 < (n : ℝ) / ((n : ℝ) - 3) := by positivity
  have h2 := mul_le_mul_of_nonneg_left h1 hscale.le
  have hlhs :
      ((n : ℝ) / ((n : ℝ) - 3)) * ((((n : ℝ) - 3) / (n : ℝ)) * hx) = hx := by
    field_simp [hn_pos.ne', hn3_pos.ne']
  have hrhs :
      ((n : ℝ) / ((n : ℝ) - 3)) * (A * (dF + (((n : ℝ) - 1) / (n : ℝ)) * radx + Wn) + B) =
        A * (((n : ℝ) - 1) / ((n : ℝ) - 3)) * radx +
          A * ((n : ℝ) / ((n : ℝ) - 3)) * dF + ((n : ℝ) / ((n : ℝ) - 3)) * (A * Wn + B) := by
    field_simp [hn_pos.ne', hn3_pos.ne']
    ring
  linarith

/-- **Fermat-Tower Self-Correspondence Graph Trap on `F_n × F_{kn}`:**
pulling back a point along `(u_m, v_m) ↦ (u_m^k, v_m^k)` traps `(P_n, P_m)` in the vanishing locus
of the graph ideal `⟨U_n - U_m^k, V_n - V_m^k⟩`. -/
theorem fermat_tower_graph_trap {K : Type*} [CommRing K] (k : ℕ) (un vn um vm : K)
    (hu : un = um ^ k) (hv : vn = vm ^ k) (P Q : MvPolynomial (Fin 4) K) :
    MvPolynomial.aeval ![un, vn, um, vm]
      (P * (MvPolynomial.X 0 - MvPolynomial.X 2 ^ k) +
        Q * (MvPolynomial.X 1 - MvPolynomial.X 3 ^ k)) = 0 := by
  simp [hu, hv]

end TameConservationAndFermatLift

/-! ## Section 8: Twisted-Fermat Quartic → Triple-CM-Elliptic Factorization & Effective Mordell ⇒ `abc` -/

section TwistedFermatQuarticAndTripleCM

/-- **Twisted-Fermat Quartic → Triple-CM-Elliptic Factorization & Hyperbolic Coupling Law:**
over any field `K`, every solution to `r₁ s₁⁴ + r₂ s₂⁴ = r₃ s₃⁴` with `s₁, s₂ ≠ 0` produces
explicit `K`-rational points `P₁, P₂, P₃` on three `j = 1728` CM elliptic curves linked by
`x(P₂) x(P₃) = r₂ r₃ x(P₁)`. -/
theorem twisted_fermat_quartic_triple_cm_elliptic {K : Type*} [Field K]
    (r1 r2 r3 s1 s2 s3 : K) (hs1 : s1 ≠ 0) (hs2 : s2 ≠ 0)
    (heq : r1 * s1 ^ 4 + r2 * s2 ^ 4 = r3 * s3 ^ 4) :
    let x1 := r1 * r3 * s3 ^ 2 / s2 ^ 2
    let y1 := r1 ^ 2 * r3 * s1 ^ 2 * s3 / s2 ^ 3
    let x2 := r2 * r3 * s3 ^ 2 / s1 ^ 2
    let y2 := r2 ^ 2 * r3 * s2 ^ 2 * s3 / s1 ^ 3
    let x3 := r1 * r3 * s1 ^ 2 / s2 ^ 2
    let y3 := r1 * r3 ^ 2 * s1 * s3 ^ 2 / s2 ^ 3
    y1 ^ 2 = x1 ^ 3 - (r1 ^ 2 * r2 * r3) * x1 ∧
    y2 ^ 2 = x2 ^ 3 - (r1 * r2 ^ 2 * r3) * x2 ∧
    y3 ^ 2 = x3 ^ 3 + (r1 * r2 * r3 ^ 2) * x3 ∧
    x2 * x3 = r2 * r3 * x1 := by
  dsimp only
  refine ⟨?_, ?_, ?_, ?_⟩
  · field_simp [hs2]
    linear_combination (r1 ^ 3 * r3 ^ 2 * s3 ^ 2) * heq
  · field_simp [hs1]
    linear_combination (r2 ^ 3 * r3 ^ 2 * s3 ^ 2) * heq
  · field_simp [hs2]
    linear_combination -(r1 ^ 2 * r3 ^ 3) * heq
  · field_simp [hs1, hs2]

/-- **Exact 4th-Power Stripping With Cube-of-Radical Ceiling:**
every positive integer `a > 0` factors as `a = r * s⁴` where `r > 0` is 4th-power-free and
satisfies `r ≤ (rad a)³`. -/
theorem fourth_power_strip_exists (a : ℕ) (ha : 0 < a) :
    ∃ r s : ℕ, 0 < r ∧ 0 < s ∧ a = r * s ^ 4 ∧
      (∀ p : ℕ, p.Prime → ¬ p ^ 4 ∣ r) ∧
      r ≤ (∏ p ∈ a.primeFactors, p) ^ 3 := by
  let r : ℕ := ∏ p ∈ a.primeFactors, p ^ (a.factorization p % 4)
  let s : ℕ := ∏ p ∈ a.primeFactors, p ^ (a.factorization p / 4)
  have hr_pos : 0 < r := Finset.prod_pos fun p hp =>
    pow_pos (Nat.prime_of_mem_primeFactors hp).pos _
  have hs_pos : 0 < s := Finset.prod_pos fun p hp =>
    pow_pos (Nat.prime_of_mem_primeFactors hp).pos _
  have hfac : a = r * s ^ 4 := by
    have hs4 : s ^ 4 = ∏ p ∈ a.primeFactors, p ^ (4 * (a.factorization p / 4)) := by
      dsimp only [s]
      rw [← Finset.prod_pow]
      refine Finset.prod_congr rfl fun p _ => ?_
      rw [← pow_mul, mul_comm]
    rw [hs4]
    dsimp only [r]
    rw [← Finset.prod_mul_distrib]
    have hprod :
        ∏ p ∈ a.primeFactors, p ^ (a.factorization p % 4) * p ^ (4 * (a.factorization p / 4)) =
          ∏ p ∈ a.primeFactors, p ^ (a.factorization p) := by
      refine Finset.prod_congr rfl fun p _ => ?_
      rw [← pow_add, Nat.mod_add_div]
    rw [hprod]
    exact Nat.prod_primeFactors_pow_factorization ha.ne'
  have hfree : ∀ p : ℕ, p.Prime → ¬ p ^ 4 ∣ r := by
    intro p hp hdvd
    have hle4 : 4 ≤ r.factorization p := (hp.pow_dvd_iff_le_factorization hr_pos.ne').mp hdvd
    have hr_fact : r.factorization p =
        ∑ q ∈ a.primeFactors, (q ^ (a.factorization q % 4)).factorization p := by
      dsimp only [r]
      rw [Nat.factorization_prod (fun q hq => pow_ne_zero _ (Nat.prime_of_mem_primeFactors hq).ne_zero)]
      simp
    rw [hr_fact] at hle4
    have hterm : ∀ q ∈ a.primeFactors,
        (q ^ (a.factorization q % 4)).factorization p =
          if q = p then a.factorization q % 4 else 0 := by
      intro q hq
      have hqp : q.Prime := Nat.prime_of_mem_primeFactors hq
      rw [Nat.factorization_pow, Finsupp.smul_apply, smul_eq_mul, hqp.factorization]
      by_cases hEq : q = p
      · subst hEq
        simp
      · simp [hEq]
    rw [Finset.sum_congr rfl hterm] at hle4
    by_cases hmem : p ∈ a.primeFactors
    · rw [Finset.sum_ite_eq' a.primeFactors p, if_pos hmem] at hle4
      have hlt4 : a.factorization p % 4 < 4 := Nat.mod_lt _ (by norm_num)
      omega
    · rw [Finset.sum_ite_eq' a.primeFactors p, if_neg hmem] at hle4
      omega
  have hr_le : r ≤ (∏ p ∈ a.primeFactors, p) ^ 3 := by
    rw [← Finset.prod_pow]
    refine Finset.prod_le_prod' fun p hp => ?_
    have hp1 : 1 ≤ p := (Nat.prime_of_mem_primeFactors hp).one_le
    have hmod3 : a.factorization p % 4 ≤ 3 := by
      have := Nat.mod_lt (a.factorization p) (by norm_num : 0 < 4)
      omega
    exact Nat.pow_le_pow_right hp1 hmod3
  exact ⟨r, s, hr_pos, hs_pos, hfac, hfree, hr_le⟩

/-- **Linear Effective Mordell on Primitive Diagonal Quartics ⇒ Effective `abc`:**
any linear height bound `log s₃ ≤ C log max(r₁, r₂, r₃) + B` on primitive coprime positive integer
solutions to `r₁ s₁⁴ + r₂ s₂⁴ = r₃ s₃⁴` unconditionally forces effective `abc` with explicit slope
`12 C + 3`: `log c ≤ (12 C + 3) log rad(a b c) + 4 B`. -/
theorem linear_mordell_diagonal_quartics_implies_abc (C B : ℝ) (hC : 0 ≤ C)
    (hMordell : ∀ r1 r2 r3 s1 s2 s3 : ℕ,
      0 < r1 → 0 < r2 → 0 < r3 → 0 < s1 → 0 < s2 → 0 < s3 →
      (∀ p : ℕ, p.Prime → ¬ p ^ 4 ∣ r1) →
      (∀ p : ℕ, p.Prime → ¬ p ^ 4 ∣ r2) →
      (∀ p : ℕ, p.Prime → ¬ p ^ 4 ∣ r3) →
      Nat.Coprime (r1 * s1 ^ 4) (r2 * s2 ^ 4) →
      r1 * s1 ^ 4 + r2 * s2 ^ 4 = r3 * s3 ^ 4 →
      Real.log (s3 : ℝ) ≤ C * Real.log ((max r1 (max r2 r3) : ℕ) : ℝ) + B)
    (a b c : ℕ) (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) (hcop : Nat.Coprime a b)
    (hab : a + b = c) :
    Real.log (c : ℝ) ≤
      (12 * C + 3) * Real.log ((∏ p ∈ (a * b * c).primeFactors, p : ℕ) : ℝ) + 4 * B := by
  rcases fourth_power_strip_exists a ha with ⟨r1, s1, hr1, hs1, ha_eq, hfree1, hr1_le⟩
  rcases fourth_power_strip_exists b hb with ⟨r2, s2, hr2, hs2, hb_eq, hfree2, hr2_le⟩
  rcases fourth_power_strip_exists c hc with ⟨r3, s3, hr3, hs3, hc_eq, hfree3, hr3_le⟩
  have hcop_q : Nat.Coprime (r1 * s1 ^ 4) (r2 * s2 ^ 4) := by
    rw [← ha_eq, ← hb_eq]
    exact hcop
  have hquartic : r1 * s1 ^ 4 + r2 * s2 ^ 4 = r3 * s3 ^ 4 := by
    rw [← ha_eq, ← hb_eq, ← hc_eq, hab]
  have hs3_bd := hMordell r1 r2 r3 s1 s2 s3 hr1 hr2 hr3 hs1 hs2 hs3
    hfree1 hfree2 hfree3 hcop_q hquartic
  let R : ℕ := ∏ p ∈ (a * b * c).primeFactors, p
  have hR_pos : 0 < R := Finset.prod_pos fun p hp =>
    (Nat.prime_of_mem_primeFactors hp).pos
  have hrad_le : ∀ x : ℕ, 0 < x → x ∣ a * b * c →
      ∏ p ∈ x.primeFactors, p ≤ R := by
    intro x hx hdvd
    have hsub : x.primeFactors ⊆ (a * b * c).primeFactors :=
      Nat.primeFactors_mono hdvd (by positivity)
    exact Finset.prod_le_prod_of_subset_of_one_le' hsub fun p hp _ =>
      (Nat.prime_of_mem_primeFactors hp).one_le
  have hrad_a : ∏ p ∈ a.primeFactors, p ≤ R :=
    hrad_le a ha ⟨b * c, by ring⟩
  have hrad_b : ∏ p ∈ b.primeFactors, p ≤ R :=
    hrad_le b hb ⟨a * c, by ring⟩
  have hrad_c : ∏ p ∈ c.primeFactors, p ≤ R :=
    hrad_le c hc ⟨a * b, by ring⟩
  have hr1_R : r1 ≤ R ^ 3 := le_trans hr1_le (Nat.pow_le_pow_left hrad_a 3)
  have hr2_R : r2 ≤ R ^ 3 := le_trans hr2_le (Nat.pow_le_pow_left hrad_b 3)
  have hr3_R : r3 ≤ R ^ 3 := le_trans hr3_le (Nat.pow_le_pow_left hrad_c 3)
  have hmax_R : max r1 (max r2 r3) ≤ R ^ 3 := max_le hr1_R (max_le hr2_R hr3_R)
  have hmax_pos : (0 : ℝ) < ((max r1 (max r2 r3) : ℕ) : ℝ) := by
    have : 0 < max r1 (max r2 r3) := lt_of_lt_of_le hr1 (le_max_left _ _)
    exact_mod_cast this
  have hr3_pos_real : (0 : ℝ) < (r3 : ℝ) := by exact_mod_cast hr3
  have hs3_pos_real : (0 : ℝ) < (s3 : ℝ) := by exact_mod_cast hs3
  have hlog_max : Real.log ((max r1 (max r2 r3) : ℕ) : ℝ) ≤ 3 * Real.log (R : ℝ) := by
    have h1 : Real.log ((max r1 (max r2 r3) : ℕ) : ℝ) ≤ Real.log ((R ^ 3 : ℕ) : ℝ) :=
      Real.log_le_log hmax_pos (by exact_mod_cast hmax_R)
    simpa [Nat.cast_pow, Real.log_pow] using h1
  have hlog_r3 : Real.log (r3 : ℝ) ≤ 3 * Real.log (R : ℝ) := by
    have h1 : Real.log (r3 : ℝ) ≤ Real.log ((R ^ 3 : ℕ) : ℝ) :=
      Real.log_le_log hr3_pos_real (by exact_mod_cast hr3_R)
    simpa [Nat.cast_pow, Real.log_pow] using h1
  have hlog_c : Real.log (c : ℝ) = Real.log (r3 : ℝ) + 4 * Real.log (s3 : ℝ) := by
    have hcast : (c : ℝ) = (r3 : ℝ) * (s3 : ℝ) ^ 4 := by exact_mod_cast hc_eq
    rw [hcast, Real.log_mul hr3_pos_real.ne' (pow_ne_zero 4 hs3_pos_real.ne'), Real.log_pow]
    ring
  have hCmul : C * Real.log ((max r1 (max r2 r3) : ℕ) : ℝ) ≤ C * (3 * Real.log (R : ℝ)) :=
    mul_le_mul_of_nonneg_left hlog_max hC
  linarith

end TwistedFermatQuarticAndTripleCM

/-! ## Section 9: The `d(p) = 0` Kähler Differential Collapse Wall & `FormsLe` Mismatch Identity -/

section KahlerCollapseAndFormsLeMismatch

/-- **Universal `d(p) = 0` Kähler Collapse Identity:**
for every commutative ring `A`, every `ℤ`-derivation `D : Derivation ℤ A M`, every integer `p : ℤ`,
exponent `q : ℕ`, and `α : A`: `D(p^q α) = p^q • D α`. -/
theorem kahler_int_pow_collapse {A : Type*} [CommRing A] {M : Type*} [AddCommGroup M]
    [Module A M] (D : Derivation ℤ A M) (p : ℤ) (q : ℕ) (α : A) :
    D ((p : A) ^ q * α) = (p : ℤ) ^ q • D α := by
  have hcast : (p : A) ^ q = algebraMap ℤ A (p ^ q) := by
    simp [map_pow]
  rw [hcast, D.leibniz, D.map_algebraMap, smul_zero, add_zero, algebraMap_smul]

/-- **Tame-Different Annihilation Corollary:**
whenever `p • D α = 0`, the differential `D(p^q α)` collapses identically to `0` for every `q ≥ 1`. -/
theorem kahler_tame_different_annihilation {A : Type*} [CommRing A] {M : Type*} [AddCommGroup M]
    [Module A M] (D : Derivation ℤ A M) (p : ℤ) (q : ℕ) (hq : 1 ≤ q) (α : A)
    (htame : p • D α = 0) :
    D ((p : A) ^ q * α) = 0 := by
  rw [kahler_int_pow_collapse]
  have hpow : p ^ q = p ^ (q - 1) * p := by
    rw [← pow_succ, Nat.sub_add_cancel hq]
  rw [hpow, mul_smul, htame, smul_zero]

/-- **Local-to-Global `FormsLe` Mismatch Identity on `ℙ¹ \ {0, 1, ∞}`:**
contrasts global single-form product-formula cancellation (`= 0`) against the local optimal
pluriform sum (`= m log max(a, b)`), sandwiched inside `[m (log c - log 2), m log c]`. -/
theorem formsLe_local_global_mismatch (a b c : ℝ) (ha : 0 < a) (hb : 0 < b)
    (hab : a + b = c) (m : ℕ) :
    (m : ℝ) * (2 * Real.log c - Real.log a - Real.log b) +
      (m : ℝ) * Real.log a + (m : ℝ) * Real.log b - 2 * (m : ℝ) * Real.log c = 0 ∧
    (m : ℝ) * Real.log (c / min a b) + (m : ℝ) * Real.log a + (m : ℝ) * Real.log b -
      (m : ℝ) * Real.log c = (m : ℝ) * Real.log (max a b) ∧
    (m : ℝ) * (Real.log c - Real.log 2) ≤ (m : ℝ) * Real.log (max a b) ∧
    (m : ℝ) * Real.log (max a b) ≤ (m : ℝ) * Real.log c := by
  have hc : 0 < c := by linarith
  have hmin_pos : 0 < min a b := lt_min ha hb
  have hmax_pos : 0 < max a b := lt_max_of_lt_left ha
  have hm_nn : (0 : ℝ) ≤ (m : ℝ) := Nat.cast_nonneg m
  have hprod : Real.log (min a b) + Real.log (max a b) = Real.log a + Real.log b := by
    by_cases h : a ≤ b
    · simp [min_eq_left h, max_eq_right h]
    · have h' : b ≤ a := le_of_not_ge h
      simp [min_eq_right h', max_eq_left h', add_comm]
  have hmid :
      (m : ℝ) * Real.log (c / min a b) + (m : ℝ) * Real.log a + (m : ℝ) * Real.log b -
        (m : ℝ) * Real.log c = (m : ℝ) * Real.log (max a b) := by
    rw [Real.log_div hc.ne' hmin_pos.ne']
    nlinarith
  have hhalf : c / 2 ≤ max a b := by
    have h1 : a ≤ max a b := le_max_left a b
    have h2 : b ≤ max a b := le_max_right a b
    linarith
  have hle_c : max a b ≤ c := max_le (by linarith) (by linarith)
  have hlow : Real.log c - Real.log 2 ≤ Real.log (max a b) := by
    have h1 := Real.log_le_log (by positivity : (0 : ℝ) < c / 2) hhalf
    rwa [Real.log_div hc.ne' (by norm_num : (2 : ℝ) ≠ 0)] at h1
  have hhigh : Real.log (max a b) ≤ Real.log c := Real.log_le_log hmax_pos hle_c
  refine ⟨by ring, hmid, mul_le_mul_of_nonneg_left hlow hm_nn,
    mul_le_mul_of_nonneg_left hhigh hm_nn⟩

end KahlerCollapseAndFormsLeMismatch

end StandaloneProofs.NumberTheory.KruskalTensorRankAndFermatDescentWalls
