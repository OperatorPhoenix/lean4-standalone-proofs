import Mathlib

/-!
# Finite-Ray Hecke Spectral Trace Formula, Exact Converse of Li's Positivity Criterion, and Selberg Upper-Bound Sieve Quadratic Form

This standalone Lean 4 module proves three unconditional algebraic and analytic results:

1. **Part I — Discrete Sine Orthogonality & Exact Finite-Ray Hecke Spectral Trace Formula:**
   - Proves exact real Dirichlet cosine telescoping (`sum_cos_int_mul_pi_div`) and exact discrete
     orthogonality of Dirichlet sine eigenmodes `raySineMode q R (ℓ + 1)` (`discrete_sine_orthog`).
   - Proves exact weighted orthogonality and invertibility of the sine eigenbasis matrix
     `raySineMatrix q R` (`raySineMatrix_weighted_orthog`, `raySineMatrix_det_ne_zero`) and
     exact tridiagonal matrix diagonalization
     `rayHeckeMat q R * raySineMatrix q R = raySineMatrix q R * diagonal (rayEigenval q R)`
     (`rayHeckeMat_mul_raySineMatrix`).
   - Deduces the **Exact Finite-Ray Spectral Trace Formula** for every `q > 0` and `R, m : ℕ`:
     `Tr((rayHeckeMat q R)^m) = ∑_{ℓ=0}^{R-1} (2 √q cos(π (ℓ + 1) / (R + 1)))^m`
     (`rayHeckeMat_trace_pow`).

2. **Part II — Exact Converse of Li's Positivity Criterion & Symmetric-Pair Critical-Line Equivalence:**
   - Proves via elementary Dirichlet pigeonhole (`Fin 7 → Fin 6`) that for every `θ : ℝ` and
     `N ≥ 1`, there exists `n ∈ [N, 6 N]` with `1 / 2 ≤ cos(n θ)` (`exists_mul_cos_ge_half`).
   - Deduces that any single off-line point `Re(ρ) < 1/2` forces `(1 - (1 - ρ⁻¹)^n).re < -B`
     for arbitrarily large `B` (`liCoeff_single_offline_zero_unbounded_below`).
   - Combines with the critical-half-plane positivity direction (`liCoeff_re_nonneg_of_re_ge_half`)
     to prove the **exact biconditional** for every symmetric pair `{ρ, 1 - ρ}` (`ρ ≠ 0, 1`):
     `(∀ n : ℕ, 0 ≤ Re((1 - (1 - ρ⁻¹)^n) + (1 - (1 - (1 - ρ)⁻¹)^n))) ↔ ρ.re = 1 / 2`
     (`liCoeff_symmetric_pair_iff_critical_line`).

3. **Part III — Exact Selberg Upper-Bound Sieve Quadratic Form:**
   - Proves the pointwise Selberg majorant `1_{gcd(n, Q) = 1} ≤ (∑_{d ∣ Q, d ∣ n} lam d)²`
     whenever `lam 1 = 1` (`selberg_pointwise_upper_bound`).
   - Proves the full weighted Selberg quadratic upper bound for the prime-sieve projection
     `sieveProj S`:
     `∑_{n=1}^N w(n) (sieveProj S f n)² ≤ ∑_{d₁, d₂ ∣ Q} lam d₁ lam d₂ ∑_{lcm(d₁, d₂) ∣ n} w(n) f(n)²`
     (`selberg_sieve_upper_bound_quadratic`).

## Prior Art & Attribution
- **Finite-Ray Tridiagonal Hecke Matrix & Chebyshev Sine Spectral Trace Formula:** Classical
  discrete sine-wave diagonalization of tridiagonal Toeplitz / Chebyshev matrices; Hecke operator
  context from E. Hecke (1937), *Über Modulfunktionen und die Dirichletschen Reihen mit Eulerscher
  Produktentwicklung*, Math. Ann. 114, and H. Petersson (1939). Provenance: **Mechanization of
  Known Theorem**.
- **Li's Positivity Criterion (Forward & Converse Biconditional):** X.-J. Li (1997), *The
  positivity of a sequence of numbers and the Riemann hypothesis*, J. Number Theory 65(2),
  325–333; E. Bombieri & J. C. Lagarias (1999), *Complements to Li's criterion for the Riemann
  hypothesis*, J. Number Theory 77(2), 274–287. Provenance: **Mechanization of Known Theorem**.
- **Selberg Upper-Bound Sieve Quadratic Form:** A. Selberg (1947), *On an elementary method in
  the theory of primes*, Norske Vid. Selsk. Forh. (Selberg's $\Lambda^2$ upper-bound sieve).
  Provenance: **Mechanization of Known Theorem**.

## Scope & Non-Claims
- Every theorem in this file is unconditional over finite matrices, finite sums, and complex
  numbers.
- **No claim of the Riemann Hypothesis, ERH, or Ramanujan–Petersson for classical cusp forms:**
  - `rayHeckeMat q R` is the finite `R × R` truncated single-prime ray matrix (formal tridiagonal
    shift operator), **not** a Hecke operator acting on classical hyperbolic cusp forms
    $S_k(\Gamma_0(N))$ with the hyperbolic Petersson integral.
  - Li's biconditional `liCoeff_symmetric_pair_iff_critical_line` is proved for **finite symmetric
    pairs** `{ρ, 1 - ρ}` (and finite sums thereof), **not** connected to the infinite zero multiset
    of $\zeta(s)$ or any automorphic $L$-function.
  - No unconditional proof of the `abc` conjecture over `ℚ` or any open sieve conjecture is claimed.
-/

set_option autoImplicit false

namespace StandaloneProofs.NumberTheory.FiniteRayHeckeTraceLiConverseAndSelbergSieve

open scoped BigOperators Matrix
open Finset

/-! ## Part I — Discrete Sine Orthogonality & Exact Finite-Ray Hecke Spectral Trace Formula -/

/-- Exact discrete sine-wave eigenmode on a truncated `p`-ray of depth `R`:
`v_ℓ(j) = (√q)^j · sin(π ℓ (j + 1) / (R + 1))`. -/
noncomputable def raySineMode (q : ℝ) (R ℓ j : ℕ) : ℝ :=
  (Real.sqrt q) ^ j * Real.sin (Real.pi * (ℓ : ℝ) * ((j + 1 : ℕ) : ℝ) / ((R + 1 : ℕ) : ℝ))

/-- Exact interior eigenvalue identity for `raySineMode`:
`v_ℓ(j + 2) + q · v_ℓ(j) = (2 √q cos(π ℓ / (R + 1))) · v_ℓ(j + 1)`. -/
theorem raySineMode_eigen_interior (q : ℝ) (hq : 0 ≤ q) (R ℓ j : ℕ) :
    raySineMode q R ℓ (j + 2) + q * raySineMode q R ℓ j =
      (2 * Real.sqrt q * Real.cos (Real.pi * (ℓ : ℝ) / ((R + 1 : ℕ) : ℝ))) *
        raySineMode q R ℓ (j + 1) := by
  unfold raySineMode
  set θ : ℝ := Real.pi * (ℓ : ℝ) / ((R + 1 : ℕ) : ℝ)
  have harg : ∀ m : ℕ, Real.pi * (ℓ : ℝ) * ((m : ℕ) : ℝ) / ((R + 1 : ℕ) : ℝ) = (m : ℝ) * θ := by
    intro m; dsimp only [θ]; ring
  rw [harg (j + 3), harg (j + 1), harg (j + 2)]
  have hsin : Real.sin (((j + 3 : ℕ) : ℝ) * θ) + Real.sin (((j + 1 : ℕ) : ℝ) * θ) =
      2 * Real.sin (((j + 2 : ℕ) : ℝ) * θ) * Real.cos θ := by
    have h1 : ((j + 3 : ℕ) : ℝ) * θ = ((j + 2 : ℕ) : ℝ) * θ + θ := by push_cast; ring
    have h2 : ((j + 1 : ℕ) : ℝ) * θ = ((j + 2 : ℕ) : ℝ) * θ - θ := by push_cast; ring
    rw [h1, h2, Real.sin_add, Real.sin_sub]
    ring
  have hsq : Real.sqrt q * Real.sqrt q = q := Real.mul_self_sqrt hq
  calc
    Real.sqrt q ^ (j + 2) * Real.sin (((j + 3 : ℕ) : ℝ) * θ) +
        q * (Real.sqrt q ^ j * Real.sin (((j + 1 : ℕ) : ℝ) * θ))
      = Real.sqrt q ^ (j + 2) *
          (Real.sin (((j + 3 : ℕ) : ℝ) * θ) + Real.sin (((j + 1 : ℕ) : ℝ) * θ)) := by
        have hpow2 : Real.sqrt q ^ (j + 2) = q * Real.sqrt q ^ j := by
          rw [pow_succ, pow_succ]
          linarith [mul_comm (Real.sqrt q ^ j * Real.sqrt q) (Real.sqrt q),
            show Real.sqrt q ^ j * Real.sqrt q * Real.sqrt q = q * Real.sqrt q ^ j by
              rw [mul_assoc, hsq, mul_comm]]
        rw [hpow2]; ring
    _ = Real.sqrt q ^ (j + 2) * (2 * Real.sin (((j + 2 : ℕ) : ℝ) * θ) * Real.cos θ) := by
        rw [hsin]
    _ = (2 * Real.sqrt q * Real.cos θ) *
          (Real.sqrt q ^ (j + 1) * Real.sin (((j + 2 : ℕ) : ℝ) * θ)) := by
        rw [pow_succ]; ring

/-- Exact left-boundary (`j = 0`) eigenvalue identity:
`v_ℓ(1) = (2 √q cos(π ℓ / (R + 1))) · v_ℓ(0)`. -/
theorem raySineMode_eigen_left_boundary (q : ℝ) (R ℓ : ℕ) :
    raySineMode q R ℓ 1 =
      (2 * Real.sqrt q * Real.cos (Real.pi * (ℓ : ℝ) / ((R + 1 : ℕ) : ℝ))) *
        raySineMode q R ℓ 0 := by
  unfold raySineMode
  set θ : ℝ := Real.pi * (ℓ : ℝ) / ((R + 1 : ℕ) : ℝ)
  have h1 : Real.pi * (ℓ : ℝ) * ((1 + 1 : ℕ) : ℝ) / ((R + 1 : ℕ) : ℝ) = 2 * θ := by
    dsimp only [θ]; push_cast; ring
  have h0 : Real.pi * (ℓ : ℝ) * ((0 + 1 : ℕ) : ℝ) / ((R + 1 : ℕ) : ℝ) = θ := by
    dsimp only [θ]; push_cast; ring
  rw [h1, h0, pow_one, pow_zero, one_mul, Real.sin_two_mul]
  ring

/-- Exact right-boundary (`j = R`) vanishing: `raySineMode q R ℓ R = 0`. -/
theorem raySineMode_vanishes_at_right_boundary (q : ℝ) (R ℓ : ℕ) :
    raySineMode q R ℓ R = 0 := by
  unfold raySineMode
  have hne : ((R + 1 : ℕ) : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  have harg : Real.pi * (ℓ : ℝ) * ((R + 1 : ℕ) : ℝ) / ((R + 1 : ℕ) : ℝ) = (ℓ : ℝ) * Real.pi := by
    field_simp [hne]
  rw [harg, Real.sin_nat_mul_pi, mul_zero]

/-- Exact Dirichlet cosine telescoping sum for `a : ℤ` with `0 < |a| < 2 M` (`M ≥ 1`):
`∑_{t=0}^{M-1} cos(a π t / M) = (1 - (-1)^a) / 2`. -/
theorem sum_cos_int_mul_pi_div (M : ℕ) (hM : 1 ≤ M) (a : ℤ) (ha0 : a ≠ 0)
    (ha_lt : |a| < 2 * (M : ℤ)) :
    ∑ t ∈ Finset.range M, Real.cos ((a : ℝ) * Real.pi * (t : ℝ) / (M : ℝ)) =
      (1 - (-1 : ℝ) ^ a.natAbs) / 2 := by
  set α : ℝ := (a : ℝ) * Real.pi / (M : ℝ)
  have hM_pos : (0 : ℝ) < (M : ℝ) := Nat.cast_pos.mpr (by omega)
  have hhalf_ne : Real.sin (α / 2) ≠ 0 := by
    have habs_pos : (0 : ℝ) < |α / 2| := by
      dsimp only [α]
      rw [abs_div, abs_div, abs_mul, abs_of_pos Real.pi_pos, abs_of_pos hM_pos,
          abs_of_pos (by norm_num : (0 : ℝ) < 2)]
      have ha_pos : (0 : ℝ) < |(a : ℝ)| := abs_pos.mpr (Int.cast_ne_zero.mpr ha0)
      positivity
    have habs_lt : |α / 2| < Real.pi := by
      dsimp only [α]
      rw [abs_div, abs_div, abs_mul, abs_of_pos Real.pi_pos, abs_of_pos hM_pos,
          abs_of_pos (by norm_num : (0 : ℝ) < 2)]
      have haR : |(a : ℝ)| < 2 * (M : ℝ) := by exact_mod_cast ha_lt
      rw [div_lt_iff₀ (by norm_num : (0 : ℝ) < 2), div_lt_iff₀ hM_pos]
      nlinarith [Real.pi_pos]
    intro hsin0
    have hsin_abs : Real.sin |α / 2| = 0 := by
      rcases le_or_gt 0 (α / 2) with h | h
      · rwa [abs_of_nonneg h]
      · rw [abs_of_neg h, Real.sin_neg, hsin0, neg_zero]
    exact ne_of_gt (Real.sin_pos_of_pos_of_lt_pi habs_pos habs_lt) hsin_abs
  have htele :
      (2 * Real.sin (α / 2)) * ∑ t ∈ Finset.range M, Real.cos ((t : ℝ) * α) =
        Real.sin (((M : ℝ) - 1 / 2) * α) - Real.sin (-(α / 2)) := by
    rw [Finset.mul_sum]
    have hstep : ∀ t : ℕ,
        (2 * Real.sin (α / 2)) * Real.cos ((t : ℝ) * α) =
          Real.sin (((t + 1 : ℕ) : ℝ) * α - α / 2) - Real.sin ((t : ℝ) * α - α / 2) := by
      intro t
      have h1 : ((t + 1 : ℕ) : ℝ) * α - α / 2 = (t : ℝ) * α + α / 2 := by push_cast; ring
      rw [h1, Real.sin_add, Real.sin_sub]
      ring
    simp_rw [hstep]
    rw [Finset.sum_range_sub (fun t : ℕ => Real.sin ((t : ℝ) * α - α / 2)) M]
    have hM_arg : (M : ℝ) * α - α / 2 = ((M : ℝ) - 1 / 2) * α := by ring
    have h0_arg : ((0 : ℕ) : ℝ) * α - α / 2 = -(α / 2) := by simp
    rw [hM_arg, h0_arg]
  have hMa : (M : ℝ) * α = (a : ℝ) * Real.pi := by
    dsimp only [α]; field_simp [hM_pos.ne']
  have hsin_end : Real.sin (((M : ℝ) - 1 / 2) * α) = -((-1 : ℝ) ^ a.natAbs) * Real.sin (α / 2) := by
    have harg : ((M : ℝ) - 1 / 2) * α = (a : ℝ) * Real.pi - α / 2 := by
      have : ((M : ℝ) - 1 / 2) * α = (M : ℝ) * α - α / 2 := by ring
      rw [this, hMa]
    rw [harg, Real.sin_sub, Real.sin_int_mul_pi, Real.cos_int_mul_pi]
    have hpow : (-1 : ℝ) ^ a = (-1 : ℝ) ^ a.natAbs := by
      rcases Int.natAbs_eq a with h | h
      · conv_lhs => rw [h]
        rw [zpow_natCast]
      · conv_lhs => rw [h]
        rw [zpow_neg, zpow_natCast, ← inv_pow, inv_neg, inv_one]
    rw [hpow]; ring
  have hsum_eq : ∑ t ∈ Finset.range M, Real.cos ((a : ℝ) * Real.pi * (t : ℝ) / (M : ℝ)) =
      ∑ t ∈ Finset.range M, Real.cos ((t : ℝ) * α) := by
    refine Finset.sum_congr rfl fun t _ => ?_
    congr 1; dsimp only [α]; ring
  rw [hsum_eq]
  rw [hsin_end, Real.sin_neg] at htele
  have h2ne : 2 * Real.sin (α / 2) ≠ 0 := mul_ne_zero (by norm_num) hhalf_ne
  apply mul_left_cancel₀ h2ne
  rw [htele]
  ring

/-- **Exact Discrete Orthogonality of Dirichlet Sine Modes:**
for `1 ≤ ℓ ≤ R` and `1 ≤ m ≤ R`:
`∑_{j=0}^{R-1} sin(π ℓ (j+1)/(R+1)) sin(π m (j+1)/(R+1)) = if ℓ = m then (R + 1) / 2 else 0`. -/
theorem discrete_sine_orthog (R ℓ m : ℕ) (hℓ1 : 1 ≤ ℓ) (hℓR : ℓ ≤ R)
    (hm1 : 1 ≤ m) (hmR : m ≤ R) :
    ∑ j : Fin R,
        Real.sin (Real.pi * (ℓ : ℝ) * ((j.val + 1 : ℕ) : ℝ) / ((R + 1 : ℕ) : ℝ)) *
        Real.sin (Real.pi * (m : ℝ) * ((j.val + 1 : ℕ) : ℝ) / ((R + 1 : ℕ) : ℝ)) =
      if ℓ = m then ((R + 1 : ℕ) : ℝ) / 2 else 0 := by
  set M : ℕ := R + 1
  have hprod : ∀ j : Fin R,
      Real.sin (Real.pi * (ℓ : ℝ) * ((j.val + 1 : ℕ) : ℝ) / (M : ℝ)) *
        Real.sin (Real.pi * (m : ℝ) * ((j.val + 1 : ℕ) : ℝ) / (M : ℝ)) =
      (1 / 2 : ℝ) *
        (Real.cos ((((ℓ : ℤ) - (m : ℤ) : ℤ) : ℝ) * Real.pi * ((j.val + 1 : ℕ) : ℝ) / (M : ℝ)) -
         Real.cos ((((ℓ : ℤ) + (m : ℤ) : ℤ) : ℝ) * Real.pi * ((j.val + 1 : ℕ) : ℝ) / (M : ℝ))) := by
    intro j
    set A : ℝ := Real.pi * (ℓ : ℝ) * ((j.val + 1 : ℕ) : ℝ) / (M : ℝ)
    set B : ℝ := Real.pi * (m : ℝ) * ((j.val + 1 : ℕ) : ℝ) / (M : ℝ)
    have hAB1 : (((ℓ : ℤ) - (m : ℤ) : ℤ) : ℝ) * Real.pi * ((j.val + 1 : ℕ) : ℝ) / (M : ℝ) =
        A - B := by
      dsimp only [A, B]; push_cast; ring
    have hAB2 : (((ℓ : ℤ) + (m : ℤ) : ℤ) : ℝ) * Real.pi * ((j.val + 1 : ℕ) : ℝ) / (M : ℝ) =
        A + B := by
      dsimp only [A, B]; push_cast; ring
    rw [hAB1, hAB2, Real.cos_sub, Real.cos_add]
    ring
  simp_rw [hprod, ← Finset.mul_sum]
  have hshift :
      ∑ j : Fin R,
          (Real.cos ((((ℓ : ℤ) - (m : ℤ) : ℤ) : ℝ) * Real.pi * ((j.val + 1 : ℕ) : ℝ) / (M : ℝ)) -
            Real.cos ((((ℓ : ℤ) + (m : ℤ) : ℤ) : ℝ) * Real.pi * ((j.val + 1 : ℕ) : ℝ) / (M : ℝ))) =
      ∑ t ∈ Finset.range M,
          (Real.cos ((((ℓ : ℤ) - (m : ℤ) : ℤ) : ℝ) * Real.pi * (t : ℝ) / (M : ℝ)) -
            Real.cos ((((ℓ : ℤ) + (m : ℤ) : ℤ) : ℝ) * Real.pi * (t : ℝ) / (M : ℝ))) := by
    rw [Fin.sum_univ_eq_sum_range (fun j =>
      Real.cos ((((ℓ : ℤ) - (m : ℤ) : ℤ) : ℝ) * Real.pi * ((j + 1 : ℕ) : ℝ) / (M : ℝ)) -
        Real.cos ((((ℓ : ℤ) + (m : ℤ) : ℤ) : ℝ) * Real.pi * ((j + 1 : ℕ) : ℝ) / (M : ℝ))) R]
    rw [Finset.sum_range_succ' _ R]
    simp
  rw [hshift, Finset.sum_sub_distrib]
  have hsum_plus :
      ∑ t ∈ Finset.range M,
          Real.cos ((((ℓ : ℤ) + (m : ℤ) : ℤ) : ℝ) * Real.pi * (t : ℝ) / (M : ℝ)) =
        (1 - (-1 : ℝ) ^ ((ℓ : ℤ) + (m : ℤ)).natAbs) / 2 :=
    sum_cos_int_mul_pi_div M (by omega) ((ℓ : ℤ) + (m : ℤ)) (by omega) (by
      rw [abs_of_nonneg (by omega : (0 : ℤ) ≤ (ℓ : ℤ) + (m : ℤ))]; omega)
  by_cases hlm : ℓ = m
  · subst hlm
    rw [if_pos rfl, hsum_plus]
    have h0 : ∑ t ∈ Finset.range M,
        Real.cos ((((ℓ : ℤ) - (ℓ : ℤ) : ℤ) : ℝ) * Real.pi * (t : ℝ) / (M : ℝ)) = (M : ℝ) := by
      simp
    have heven : ((ℓ : ℤ) + (ℓ : ℤ)).natAbs = 2 * ℓ := by omega
    rw [h0, heven, pow_mul]
    norm_num
    ring
  · rw [if_neg hlm, hsum_plus]
    have hsum_minus :
        ∑ t ∈ Finset.range M,
            Real.cos ((((ℓ : ℤ) - (m : ℤ) : ℤ) : ℝ) * Real.pi * (t : ℝ) / (M : ℝ)) =
          (1 - (-1 : ℝ) ^ ((ℓ : ℤ) - (m : ℤ)).natAbs) / 2 :=
      sum_cos_int_mul_pi_div M (by omega) ((ℓ : ℤ) - (m : ℤ)) (by omega) (by
        rw [abs_lt]; constructor <;> omega)
    rw [hsum_minus]
    have hpar : (-1 : ℝ) ^ ((ℓ : ℤ) - (m : ℤ)).natAbs = (-1 : ℝ) ^ ((ℓ : ℤ) + (m : ℤ)).natAbs := by
      have hmod : ((ℓ : ℤ) - (m : ℤ)).natAbs % 2 = ((ℓ : ℤ) + (m : ℤ)).natAbs % 2 := by omega
      have h1 : ∀ k : ℕ, (-1 : ℝ) ^ k = if k % 2 = 0 then 1 else -1 := by
        intro k
        rcases Nat.even_or_odd' k with ⟨c, rfl | rfl⟩
        · rw [pow_mul]; norm_num
        · rw [pow_succ, pow_mul]; norm_num
      rw [h1, h1, hmod]
    rw [hpar]
    ring

/-- The `R × R` truncated `p`-ray Hecke matrix (`1` on superdiagonal, `q` on subdiagonal). -/
def rayHeckeMat (q : ℝ) (R : ℕ) : Matrix (Fin R) (Fin R) ℝ :=
  Matrix.of fun i j =>
    if j.val = i.val + 1 then 1
    else if i.val = j.val + 1 then q
    else 0

/-- The `R × R` Dirichlet sine eigenbasis matrix `P_{j, ℓ} = raySineMode q R (ℓ + 1) j`. -/
noncomputable def raySineMatrix (q : ℝ) (R : ℕ) : Matrix (Fin R) (Fin R) ℝ :=
  Matrix.of fun j ℓ => raySineMode q R (ℓ.val + 1) j.val

/-- The exact truncated `p`-ray eigenvalue vector `λ_ℓ = 2 √q cos(π (ℓ + 1) / (R + 1))`. -/
noncomputable def rayEigenval (q : ℝ) (R : ℕ) (ℓ : Fin R) : ℝ :=
  2 * Real.sqrt q * Real.cos (Real.pi * ((ℓ.val + 1 : ℕ) : ℝ) / ((R + 1 : ℕ) : ℝ))

/-- **Exact Truncated-Ray Matrix Eigenvalue Equation:**
`rayHeckeMat q R * raySineMatrix q R = raySineMatrix q R * diagonal (rayEigenval q R)`. -/
theorem rayHeckeMat_mul_raySineMatrix (q : ℝ) (hq : 0 ≤ q) (R : ℕ) :
    rayHeckeMat q R * raySineMatrix q R =
      raySineMatrix q R * Matrix.diagonal (rayEigenval q R) := by
  ext i ℓ
  rw [Matrix.mul_apply, Matrix.mul_diagonal]
  simp only [rayHeckeMat, raySineMatrix, Matrix.of_apply, rayEigenval]
  have hrow :
      ∑ j : Fin R,
          (if j.val = i.val + 1 then (1 : ℝ) else if i.val = j.val + 1 then q else 0) *
            raySineMode q R (ℓ.val + 1) j.val =
        (if hup : i.val + 1 < R then raySineMode q R (ℓ.val + 1) (i.val + 1) else 0) +
        (if hdn : 1 ≤ i.val then q * raySineMode q R (ℓ.val + 1) (i.val - 1) else 0) := by
    have hsplit : ∀ j : Fin R,
        (if j.val = i.val + 1 then (1 : ℝ) else if i.val = j.val + 1 then q else 0) *
          raySineMode q R (ℓ.val + 1) j.val =
        (if j.val = i.val + 1 then raySineMode q R (ℓ.val + 1) j.val else 0) +
        (if i.val = j.val + 1 then q * raySineMode q R (ℓ.val + 1) j.val else 0) := by
      intro j
      by_cases h1 : j.val = i.val + 1
      · have h2 : i.val ≠ j.val + 1 := by omega
        rw [if_pos h1, if_pos h1, if_neg h2]; ring
      · by_cases h2 : i.val = j.val + 1
        · rw [if_neg h1, if_neg h1, if_pos h2, if_pos h2]; ring
        · rw [if_neg h1, if_neg h1, if_neg h2, if_neg h2]; ring
    simp_rw [hsplit]
    rw [Finset.sum_add_distrib]
    congr 1
    · by_cases hup : i.val + 1 < R
      · rw [dif_pos hup, Finset.sum_eq_single ⟨i.val + 1, hup⟩]
        · simp
        · intro j _ hj
          rw [if_neg (fun heq => hj (Fin.ext heq))]
        · intro hnot; exact absurd (Finset.mem_univ _) hnot
      · rw [dif_neg hup]
        refine Finset.sum_eq_zero fun j _ => ?_
        rw [if_neg (by omega)]
    · by_cases hdn : 1 ≤ i.val
      · rw [dif_pos hdn, Finset.sum_eq_single ⟨i.val - 1, by omega⟩]
        · have hsub : i.val = i.val - 1 + 1 := by omega
          rw [if_pos hsub]
        · intro j _ hj
          have hne : i.val ≠ j.val + 1 := by
            intro heq; apply hj; apply Fin.ext; dsimp only; omega
          rw [if_neg hne]
        · intro hnot; exact absurd (Finset.mem_univ _) hnot
      · rw [dif_neg hdn]
        refine Finset.sum_eq_zero fun j _ => ?_
        rw [if_neg (by omega)]
  rw [hrow]
  by_cases hi0 : i.val = 0
  · have hdn0 : ¬ 1 ≤ i.val := by omega
    rw [dif_neg hdn0, add_zero, hi0]
    by_cases hup : 0 + 1 < R
    · rw [dif_pos hup, raySineMode_eigen_left_boundary q R (ℓ.val + 1)]
      ring
    · rw [dif_neg hup]
      have hR1 : R = 1 := by omega
      subst hR1
      have h0 : raySineMode q 1 (ℓ.val + 1) 1 = 0 :=
        raySineMode_vanishes_at_right_boundary q 1 (ℓ.val + 1)
      have h1 := raySineMode_eigen_left_boundary q 1 (ℓ.val + 1)
      linarith
  · have hdn : 1 ≤ i.val := by omega
    rw [dif_pos hdn]
    obtain ⟨j, hj⟩ : ∃ j : ℕ, i.val = j + 1 := ⟨i.val - 1, by omega⟩
    have hj_sub : i.val - 1 = j := by omega
    rw [hj_sub]
    by_cases hup : i.val + 1 < R
    · rw [dif_pos hup, hj]
      have he := raySineMode_eigen_interior q hq R (ℓ.val + 1) j
      linarith
    · rw [dif_neg hup, zero_add]
      have hiR : i.val + 1 = R := by omega
      have hvan : raySineMode q R (ℓ.val + 1) (j + 2) = 0 := by
        have : j + 2 = R := by omega
        rw [this]
        exact raySineMode_vanishes_at_right_boundary q R (ℓ.val + 1)
      have he := raySineMode_eigen_interior q hq R (ℓ.val + 1) j
      rw [hvan, zero_add] at he
      rw [hj]
      linarith

/-- **Exact Weighted Orthogonality Matrix Identity:**
`Pᵀ * diagonal(q⁻¹ ^ j) * P = ((R + 1) / 2) • I_R`. -/
theorem raySineMatrix_weighted_orthog (q : ℝ) (hq : 0 < q) (R : ℕ) :
    (raySineMatrix q R)ᵀ * Matrix.diagonal (fun j : Fin R => (q ^ j.val)⁻¹) *
        raySineMatrix q R =
      (((R + 1 : ℕ) : ℝ) / 2) • (1 : Matrix (Fin R) (Fin R) ℝ) := by
  ext ℓ m
  rw [Matrix.mul_assoc, Matrix.mul_apply]
  simp only [Matrix.diagonal_mul, Matrix.transpose_apply, raySineMatrix, Matrix.of_apply,
    Matrix.smul_apply, Matrix.one_apply, smul_eq_mul, mul_ite, mul_one, mul_zero]
  have hterm : ∀ j : Fin R,
      raySineMode q R (ℓ.val + 1) j.val * ((q ^ j.val)⁻¹ * raySineMode q R (m.val + 1) j.val) =
        Real.sin (Real.pi * ((ℓ.val + 1 : ℕ) : ℝ) * ((j.val + 1 : ℕ) : ℝ) / ((R + 1 : ℕ) : ℝ)) *
        Real.sin (Real.pi * ((m.val + 1 : ℕ) : ℝ) * ((j.val + 1 : ℕ) : ℝ) / ((R + 1 : ℕ) : ℝ)) := by
    intro j
    unfold raySineMode
    set s₁ := Real.sin (Real.pi * ((ℓ.val + 1 : ℕ) : ℝ) * ((j.val + 1 : ℕ) : ℝ) / ((R + 1 : ℕ) : ℝ))
    set s₂ := Real.sin (Real.pi * ((m.val + 1 : ℕ) : ℝ) * ((j.val + 1 : ℕ) : ℝ) / ((R + 1 : ℕ) : ℝ))
    have hsq : Real.sqrt q ^ j.val * Real.sqrt q ^ j.val = q ^ j.val := by
      rw [← mul_pow, Real.mul_self_sqrt hq.le]
    have hqne : q ^ j.val ≠ 0 := pow_ne_zero j.val hq.ne'
    calc (Real.sqrt q ^ j.val * s₁) * ((q ^ j.val)⁻¹ * (Real.sqrt q ^ j.val * s₂))
        = (Real.sqrt q ^ j.val * Real.sqrt q ^ j.val * (q ^ j.val)⁻¹) * (s₁ * s₂) := by ring
      _ = (q ^ j.val * (q ^ j.val)⁻¹) * (s₁ * s₂) := by rw [hsq]
      _ = s₁ * s₂ := by rw [mul_inv_cancel₀ hqne, one_mul]
  simp_rw [hterm]
  rw [discrete_sine_orthog R (ℓ.val + 1) (m.val + 1) (by omega) (by omega) (by omega) (by omega)]
  by_cases hlm : ℓ = m
  · subst hlm; simp
  · have hne : ℓ.val + 1 ≠ m.val + 1 := fun h => hlm (Fin.ext (by omega))
    rw [if_neg hne, if_neg hlm]

/-- Invertibility of the Dirichlet sine eigenbasis matrix `raySineMatrix q R` for all `q > 0`. -/
theorem raySineMatrix_det_ne_zero (q : ℝ) (hq : 0 < q) (R : ℕ) :
    (raySineMatrix q R).det ≠ 0 := by
  have hdet := congrArg Matrix.det (raySineMatrix_weighted_orthog q hq R)
  rw [Matrix.det_mul, Matrix.det_mul, Matrix.det_transpose, Matrix.det_smul, Matrix.det_one,
      mul_one, Fintype.card_fin] at hdet
  intro h0
  rw [h0, zero_mul, mul_zero] at hdet
  have hpos : (0 : ℝ) < (((R + 1 : ℕ) : ℝ) / 2) ^ R := by positivity
  exact hpos.ne' hdet.symm

/-- **Exact Finite-Ray Hecke Spectral Trace Formula:**
for every `q > 0` and every `R, m : ℕ`:
`Tr((rayHeckeMat q R)^m) = ∑_{ℓ=0}^{R-1} (2 √q cos(π (ℓ + 1) / (R + 1)))^m`. -/
theorem rayHeckeMat_trace_pow (q : ℝ) (hq : 0 < q) (R m : ℕ) :
    Matrix.trace ((rayHeckeMat q R) ^ m) =
      ∑ ℓ : Fin R, (rayEigenval q R ℓ) ^ m := by
  set A := rayHeckeMat q R
  set P := raySineMatrix q R
  set D := Matrix.diagonal (rayEigenval q R)
  have hAP : A * P = P * D := rayHeckeMat_mul_raySineMatrix q hq.le R
  have hpow : ∀ k : ℕ, A ^ k * P = P * D ^ k := by
    intro k
    induction k with
    | zero => simp
    | succ k ih =>
      rw [pow_succ, pow_succ, Matrix.mul_assoc, hAP, ← Matrix.mul_assoc, ih, Matrix.mul_assoc]
  have hunit : IsUnit P.det := isUnit_iff_ne_zero.mpr (raySineMatrix_det_ne_zero q hq R)
  have hAm : A ^ m = P * D ^ m * P⁻¹ := by
    calc A ^ m = A ^ m * (P * P⁻¹) := by rw [Matrix.mul_nonsing_inv P hunit, Matrix.mul_one]
      _ = (A ^ m * P) * P⁻¹ := by rw [Matrix.mul_assoc]
      _ = P * D ^ m * P⁻¹ := by rw [hpow m]
  rw [hAm, Matrix.trace_mul_cycle, Matrix.nonsing_inv_mul P hunit, Matrix.one_mul]
  have hDm : D ^ m = Matrix.diagonal (fun ℓ : Fin R => (rayEigenval q R ℓ) ^ m) := by
    dsimp only [D]
    rw [Matrix.diagonal_pow]
    rfl
  rw [hDm, Matrix.trace_diagonal]

/-! ## Part II — Exact Converse of Li's Positivity Criterion & Symmetric-Pair Equivalence -/

/-- Exact Cayley half-plane equivalence: for every nonzero `ρ ∈ ℂ`,
`‖1 - ρ⁻¹‖ ≤ 1 ↔ 1 / 2 ≤ ρ.re`. -/
theorem cayley_norm_le_one_iff_re_ge_half (ρ : ℂ) (h0 : ρ ≠ 0) :
    ‖1 - ρ⁻¹‖ ≤ 1 ↔ (1 / 2 : ℝ) ≤ ρ.re := by
  have hnorm_pos : 0 < ‖ρ‖ := norm_pos_iff.mpr h0
  have hmul : 1 - ρ⁻¹ = (ρ - 1) / ρ := by field_simp [h0]
  rw [hmul, norm_div, div_le_one hnorm_pos]
  have hsq_iff : ‖ρ - 1‖ ≤ ‖ρ‖ ↔ ‖ρ - 1‖ ^ 2 ≤ ‖ρ‖ ^ 2 := by
    constructor
    · intro h; exact sq_le_sq' (by linarith [norm_nonneg (ρ - 1), norm_nonneg ρ]) h
    · intro h; nlinarith [norm_nonneg (ρ - 1), norm_nonneg ρ]
  rw [hsq_iff, Complex.sq_norm, Complex.sq_norm, Complex.normSq_apply, Complex.normSq_apply]
  simp only [Complex.sub_re, Complex.one_re, Complex.sub_im, Complex.one_im, sub_zero]
  constructor <;> intro h <;> linarith

/-- Li's positivity theorem on the critical half-plane:
if every `ρ i` (`i ∈ s`) satisfies `1 / 2 ≤ (ρ i).re`, then Li's `n`-th sum
`∑ i ∈ s, (1 - (1 - (ρ i)⁻¹)^n)` has non-negative real part for every `n : ℕ`. -/
theorem liCoeff_re_nonneg_of_re_ge_half {ι : Type*} (s : Finset ι) (ρ : ι → ℂ)
    (h0 : ∀ i ∈ s, ρ i ≠ 0) (hre : ∀ i ∈ s, (1 / 2 : ℝ) ≤ (ρ i).re) (n : ℕ) :
    0 ≤ (∑ i ∈ s, (1 - (1 - (ρ i)⁻¹) ^ n)).re := by
  rw [Complex.re_sum]
  refine Finset.sum_nonneg fun i hi => ?_
  rw [Complex.sub_re, Complex.one_re]
  have hnorm : ‖1 - (ρ i)⁻¹‖ ≤ 1 := (cayley_norm_le_one_iff_re_ge_half (ρ i) (h0 i hi)).mpr (hre i hi)
  have hpow : ‖(1 - (ρ i)⁻¹) ^ n‖ ≤ 1 := by
    rw [norm_pow]
    exact pow_le_one₀ (norm_nonneg _) hnorm
  have hle := le_trans (Complex.re_le_norm ((1 - (ρ i)⁻¹) ^ n)) hpow
  linarith

/-- **Dirichlet Pigeonhole Cosine Return Lemma:**
for every angle `θ : ℝ` and every `N ≥ 1`, there exists `n ∈ [N, 6 N]` such that
`1 / 2 ≤ Real.cos (n * θ)`. -/
theorem exists_mul_cos_ge_half (θ : ℝ) (N : ℕ) (hN : 1 ≤ N) :
    ∃ n : ℕ, N ≤ n ∧ n ≤ 6 * N ∧ (1 / 2 : ℝ) ≤ Real.cos ((n : ℝ) * θ) := by
  let x : Fin 7 → ℝ := fun j => (j.val : ℝ) * ((N : ℝ) * θ / (2 * Real.pi))
  let bucket : Fin 7 → Fin 6 := fun j =>
    ⟨Int.toNat ⌊6 * Int.fract (x j)⌋, by
      have h0 : 0 ≤ 6 * Int.fract (x j) := mul_nonneg (by norm_num) (Int.fract_nonneg _)
      have hlt : 6 * Int.fract (x j) < 6 := by nlinarith [Int.fract_lt_one (x j)]
      have hf0 : 0 ≤ ⌊6 * Int.fract (x j)⌋ := Int.floor_nonneg.mpr h0
      have hflt : ⌊6 * Int.fract (x j)⌋ < 6 := Int.floor_lt.mpr (by exact_mod_cast hlt)
      omega⟩
  have hcard : Fintype.card (Fin 6) < Fintype.card (Fin 7) := by simp
  obtain ⟨i, j, hij, heq⟩ := Fintype.exists_ne_map_eq_of_card_lt bucket hcard
  obtain ⟨a, b, hab, hbe⟩ : ∃ a b : Fin 7, a.val < b.val ∧ bucket a = bucket b := by
    rcases lt_or_gt_of_ne (Fin.val_ne_of_ne hij) with h | h
    · exact ⟨i, j, h, heq⟩
    · exact ⟨j, i, h, heq.symm⟩
  have hfl_eq : ⌊6 * Int.fract (x a)⌋ = ⌊6 * Int.fract (x b)⌋ := by
    have hval : (bucket a).val = (bucket b).val := congrArg Fin.val hbe
    have h0a : 0 ≤ ⌊6 * Int.fract (x a)⌋ :=
      Int.floor_nonneg.mpr (mul_nonneg (by norm_num) (Int.fract_nonneg _))
    have h0b : 0 ≤ ⌊6 * Int.fract (x b)⌋ :=
      Int.floor_nonneg.mpr (mul_nonneg (by norm_num) (Int.fract_nonneg _))
    dsimp only [bucket] at hval
    omega
  have hfr_diff : |Int.fract (x b) - Int.fract (x a)| ≤ 1 / 6 := by
    have ha1 := Int.floor_le (6 * Int.fract (x a))
    have ha2 := Int.lt_floor_add_one (6 * Int.fract (x a))
    have hb1 := Int.floor_le (6 * Int.fract (x b))
    have hb2 := Int.lt_floor_add_one (6 * Int.fract (x b))
    rw [hfl_eq] at ha1 ha2
    rw [abs_le]
    constructor <;> linarith
  set n : ℕ := (b.val - a.val) * N
  set k : ℤ := ⌊x b⌋ - ⌊x a⌋
  set δ : ℝ := (n : ℝ) * θ - (k : ℝ) * (2 * Real.pi)
  have hδ_eq : δ = (Int.fract (x b) - Int.fract (x a)) * (2 * Real.pi) := by
    have hxb : x b = (⌊x b⌋ : ℝ) + Int.fract (x b) := by
      unfold Int.fract; ring
    have hxa : x a = (⌊x a⌋ : ℝ) + Int.fract (x a) := by
      unfold Int.fract; ring
    have hsub_x : (x b - x a) * (2 * Real.pi) = (n : ℝ) * θ := by
      dsimp only [x, n]
      have hcast : ((b.val - a.val : ℕ) : ℝ) = (b.val : ℝ) - (a.val : ℝ) :=
        Nat.cast_sub (le_of_lt hab)
      rw [Nat.cast_mul, hcast]
      have h2pi : (2 * Real.pi : ℝ) ≠ 0 := by positivity
      field_simp [h2pi]
    dsimp only [δ, k]
    push_cast
    linear_combination -hsub_x + (2 * Real.pi) * (hxb - hxa)
  have hδ_abs : |δ| ≤ Real.pi / 3 := by
    rw [hδ_eq, abs_mul, abs_of_pos (by positivity : (0 : ℝ) < 2 * Real.pi)]
    nlinarith [Real.pi_pos]
  have hcos_eq : Real.cos ((n : ℝ) * θ) = Real.cos δ := by
    have harg : (n : ℝ) * θ = δ + (k : ℝ) * (2 * Real.pi) := by dsimp only [δ]; ring
    rw [harg, Real.cos_add_int_mul_two_pi]
  have hcos_ge : (1 / 2 : ℝ) ≤ Real.cos δ := by
    have habs_cos : Real.cos δ = Real.cos |δ| := (Real.cos_abs δ).symm
    rw [habs_cos, ← Real.cos_pi_div_three]
    exact Real.cos_le_cos_of_nonneg_of_le_pi (abs_nonneg δ)
      (by linarith [Real.pi_pos]) hδ_abs
  refine ⟨n, ?_, ?_, by rwa [hcos_eq]⟩
  · dsimp only [n]
    have h1 : 1 ≤ b.val - a.val := by omega
    nlinarith
  · dsimp only [n]
    have h6 : b.val - a.val ≤ 6 := by omega
    nlinarith

/-- **Exact Off-Line Zero Unbounded Negativity (Converse of Li's Criterion):**
if `ρ ∈ ℂ \ {0}` lies strictly left of the critical line (`ρ.re < 1 / 2`), then for every
`B : ℝ` there exists `n ≥ 1` with `Re(1 - (1 - ρ⁻¹)^n) < -B`. -/
theorem liCoeff_single_offline_zero_unbounded_below (ρ : ℂ) (h0 : ρ ≠ 0)
    (hre : ρ.re < 1 / 2) (B : ℝ) :
    ∃ n : ℕ, 1 ≤ n ∧ (1 - (1 - ρ⁻¹) ^ n).re < -B := by
  set w : ℂ := 1 - ρ⁻¹
  have hr_gt1 : 1 < ‖w‖ := by
    by_contra hle
    push Not at hle
    exact (not_le_of_gt hre) ((cayley_norm_le_one_iff_re_ge_half ρ h0).mp hle)
  have hr_pos : 0 < ‖w‖ := by linarith
  obtain ⟨N₀, hN₀⟩ :=
    ((tendsto_pow_atTop_atTop_of_one_lt hr_gt1).eventually_gt_atTop (2 * (max B 0 + 2))).exists
  set N : ℕ := max N₀ 1
  have hN1 : 1 ≤ N := le_max_right _ _
  have hpowN : 2 * (max B 0 + 2) < ‖w‖ ^ N :=
    lt_of_lt_of_le hN₀ (pow_le_pow_right₀ hr_gt1.le (le_max_left _ _))
  obtain ⟨n, hnN, _, hcos⟩ := exists_mul_cos_ge_half (Complex.arg w) N hN1
  have hn1 : 1 ≤ n := le_trans hN1 hnN
  have hw_re : (w ^ n).re = ‖w‖ ^ n * Real.cos ((n : ℝ) * Complex.arg w) := by
    have hpol := (Complex.norm_mul_cos_add_sin_mul_I w).symm
    conv_lhs => rw [hpol]
    rw [mul_pow, Complex.cos_add_sin_mul_I_pow, ← Complex.ofReal_pow, Complex.re_ofReal_mul]
    have harg : (n : ℂ) * (Complex.arg w : ℂ) = (((n : ℝ) * Complex.arg w : ℝ) : ℂ) := by
      push_cast; rfl
    rw [harg, ← Complex.ofReal_cos, ← Complex.ofReal_sin, Complex.add_re, Complex.mul_re,
        Complex.ofReal_re, Complex.ofReal_im, Complex.I_re, Complex.I_im]
    ring
  have hpow_n : ‖w‖ ^ N ≤ ‖w‖ ^ n := pow_le_pow_right₀ hr_gt1.le hnN
  have hre_ge : ‖w‖ ^ n / 2 ≤ (w ^ n).re := by
    rw [hw_re]
    nlinarith [pow_pos hr_pos n]
  refine ⟨n, hn1, ?_⟩
  rw [Complex.sub_re, Complex.one_re]
  have hB : B ≤ max B 0 := le_max_left _ _
  linarith

/-- **Exact Symmetric-Pair Li Positivity Criterion (`↔ Re(ρ) = 1 / 2`):**
for every `ρ ∈ ℂ` (`ρ ≠ 0, ρ ≠ 1`), the symmetric pair `{ρ, 1 - ρ}` has non-negative Li
coefficients for all `n : ℕ` **if and only if** `ρ.re = 1 / 2`. -/
theorem liCoeff_symmetric_pair_iff_critical_line (ρ : ℂ) (h0 : ρ ≠ 0) (h1 : ρ ≠ 1) :
    (∀ n : ℕ, 0 ≤ ((1 - (1 - ρ⁻¹) ^ n) + (1 - (1 - (1 - ρ)⁻¹) ^ n)).re) ↔ ρ.re = 1 / 2 := by
  have h10 : 1 - ρ ≠ 0 := sub_ne_zero.mpr h1.symm
  constructor
  · intro hall
    by_contra hne
    rcases lt_or_gt_of_ne hne with hlt | hgt
    · have hother_re : (1 / 2 : ℝ) ≤ (1 - ρ).re := by
        rw [Complex.sub_re, Complex.one_re]; linarith
      have hother_norm : ‖1 - (1 - ρ)⁻¹‖ ≤ 1 :=
        (cayley_norm_le_one_iff_re_ge_half (1 - ρ) h10).mpr hother_re
      obtain ⟨n, _, hneg⟩ := liCoeff_single_offline_zero_unbounded_below ρ h0 hlt 3
      have hother_le : (1 - (1 - (1 - ρ)⁻¹) ^ n).re ≤ 2 := by
        rw [Complex.sub_re, Complex.one_re]
        have h1' : -((1 - (1 - ρ)⁻¹) ^ n).re ≤ ‖(1 - (1 - ρ)⁻¹) ^ n‖ :=
          le_trans (neg_le_abs _) (Complex.abs_re_le_norm _)
        have h2' : ‖(1 - (1 - ρ)⁻¹) ^ n‖ ≤ 1 := by
          rw [norm_pow]; exact pow_le_one₀ (norm_nonneg _) hother_norm
        linarith
      have hsum := hall n
      rw [Complex.add_re] at hsum
      linarith
    · have hother_lt : (1 - ρ).re < 1 / 2 := by
        rw [Complex.sub_re, Complex.one_re]; linarith
      have hrho_norm : ‖1 - ρ⁻¹‖ ≤ 1 :=
        (cayley_norm_le_one_iff_re_ge_half ρ h0).mpr (le_of_lt hgt)
      obtain ⟨n, _, hneg⟩ := liCoeff_single_offline_zero_unbounded_below (1 - ρ) h10 hother_lt 3
      have hrho_le : (1 - (1 - ρ⁻¹) ^ n).re ≤ 2 := by
        rw [Complex.sub_re, Complex.one_re]
        have h1' : -((1 - ρ⁻¹) ^ n).re ≤ ‖(1 - ρ⁻¹) ^ n‖ :=
          le_trans (neg_le_abs _) (Complex.abs_re_le_norm _)
        have h2' : ‖(1 - ρ⁻¹) ^ n‖ ≤ 1 := by
          rw [norm_pow]; exact pow_le_one₀ (norm_nonneg _) hrho_norm
        linarith
      have hsum := hall n
      rw [Complex.add_re] at hsum
      linarith
  · intro hhalf n
    rw [Complex.add_re]
    have hA : 0 ≤ (1 - (1 - ρ⁻¹) ^ n).re := by
      have h := liCoeff_re_nonneg_of_re_ge_half ({(0 : Fin 1)} : Finset (Fin 1)) (fun _ => ρ)
        (fun _ _ => h0) (fun _ _ => le_of_eq hhalf.symm) n
      simpa using h
    have hB : 0 ≤ (1 - (1 - (1 - ρ)⁻¹) ^ n).re := by
      have hre1 : (1 / 2 : ℝ) ≤ (1 - ρ).re := by
        rw [Complex.sub_re, Complex.one_re]; linarith
      have h := liCoeff_re_nonneg_of_re_ge_half ({(0 : Fin 1)} : Finset (Fin 1)) (fun _ => 1 - ρ)
        (fun _ _ => h10) (fun _ _ => hre1) n
      simpa using h
    linarith

/-! ## Part III — Exact Selberg Upper-Bound Sieve Quadratic Form -/

/-- Prime-sieve orthogonal projection `Π_S`: zeroes every index divisible by any `p ∈ S`. -/
def sieveProj (S : Finset ℕ) (f : ℕ → ℝ) (n : ℕ) : ℝ :=
  if ∀ p ∈ S, ¬ p ∣ n then f n else 0

/-- **Pointwise Selberg Sieve Majorant:**
for any `Q ≥ 1`, any `n : ℕ`, and any real sieve weights `lam : ℕ → ℝ` with `lam 1 = 1`:
`1_{gcd(n, Q) = 1} ≤ (∑_{d ∣ Q, d ∣ n} lam d)²`. -/
theorem selberg_pointwise_upper_bound (Q n : ℕ) (hQ : 1 ≤ Q) (lam : ℕ → ℝ) (hlam : lam 1 = 1) :
    (if Nat.Coprime n Q then (1 : ℝ) else 0) ≤
      (∑ d ∈ Q.divisors, if d ∣ n then lam d else 0) ^ 2 := by
  by_cases hcop : Nat.Coprime n Q
  · rw [if_pos hcop]
    have hsum1 : ∑ d ∈ Q.divisors, (if d ∣ n then lam d else 0) = 1 := by
      rw [Finset.sum_eq_single 1]
      · simp [hlam]
      · intro d hd hd1
        have hdQ : d ∣ Q := Nat.dvd_of_mem_divisors hd
        have hnd : ¬ d ∣ n := fun hdn =>
          hd1 (Nat.eq_one_of_dvd_one (hcop.gcd_eq_one ▸ Nat.dvd_gcd hdn hdQ))
        rw [if_neg hnd]
      · intro hnot
        exact absurd (Nat.one_mem_divisors.mpr (by omega)) hnot
    rw [hsum1]; norm_num
  · rw [if_neg hcop]
    exact sq_nonneg _

/-- **Exact Weighted Selberg Upper-Bound Sieve Quadratic Form:**
for any finite prime set `S` (`Q = ∏_{p ∈ S} p`), non-negative weights `w : ℕ → ℝ`, observable
`f : ℕ → ℝ`, cutoff `N : ℕ`, and Selberg weights `lam : ℕ → ℝ` with `lam 1 = 1`:
`∑_{n=1}^N w(n) (sieveProj S f n)² ≤ ∑_{d₁, d₂ ∣ Q} lam d₁ lam d₂ ∑_{lcm(d₁, d₂) ∣ n} w(n) f(n)²`. -/
theorem selberg_sieve_upper_bound_quadratic (S : Finset ℕ) (hS : ∀ p ∈ S, Nat.Prime p)
    (w f lam : ℕ → ℝ) (hw : ∀ n, 0 ≤ w n) (hlam : lam 1 = 1) (N : ℕ) :
    ∑ n ∈ Finset.Icc 1 N, w n * (sieveProj S f n) ^ 2 ≤
      ∑ d₁ ∈ (∏ p ∈ S, p).divisors, ∑ d₂ ∈ (∏ p ∈ S, p).divisors,
        lam d₁ * lam d₂ *
          ∑ n ∈ Finset.Icc 1 N, if Nat.lcm d₁ d₂ ∣ n then w n * (f n) ^ 2 else 0 := by
  set Q : ℕ := ∏ p ∈ S, p
  have hQ_pos : 1 ≤ Q := Finset.prod_pos fun p hp => (hS p hp).pos
  have hcop_iff : ∀ n : ℕ, (∀ p ∈ S, ¬ p ∣ n) ↔ Nat.Coprime n Q := by
    intro n
    rw [Nat.coprime_prod_right_iff]
    refine ⟨fun h p hp => ((hS p hp).coprime_iff_not_dvd.mpr (h p hp)).symm,
            fun h p hp => (hS p hp).coprime_iff_not_dvd.mp (h p hp).symm⟩
  have hpt : ∀ n ∈ Finset.Icc 1 N,
      w n * (sieveProj S f n) ^ 2 ≤
        w n * (f n) ^ 2 * (∑ d ∈ Q.divisors, if d ∣ n then lam d else 0) ^ 2 := by
    intro n _
    have hsieve : (sieveProj S f n) ^ 2 = (f n) ^ 2 * (if Nat.Coprime n Q then (1 : ℝ) else 0) := by
      unfold sieveProj
      by_cases hc : Nat.Coprime n Q
      · rw [if_pos hc, if_pos ((hcop_iff n).mpr hc), mul_one]
      · rw [if_neg hc, if_neg (fun h => hc ((hcop_iff n).mp h))]; ring
    rw [hsieve, ← mul_assoc]
    exact mul_le_mul_of_nonneg_left (selberg_pointwise_upper_bound Q n hQ_pos lam hlam)
      (mul_nonneg (hw n) (sq_nonneg (f n)))
  refine le_trans (Finset.sum_le_sum hpt) ?_
  have hexp : ∀ n : ℕ,
      w n * (f n) ^ 2 * (∑ d ∈ Q.divisors, if d ∣ n then lam d else 0) ^ 2 =
        ∑ d₁ ∈ Q.divisors, ∑ d₂ ∈ Q.divisors,
          lam d₁ * lam d₂ * (if Nat.lcm d₁ d₂ ∣ n then w n * (f n) ^ 2 else 0) := by
    intro n
    have hsq : (∑ d ∈ Q.divisors, if d ∣ n then lam d else 0) ^ 2 =
        (∑ d ∈ Q.divisors, if d ∣ n then lam d else 0) *
          (∑ d ∈ Q.divisors, if d ∣ n then lam d else 0) := sq _
    rw [hsq, Finset.sum_mul, Finset.mul_sum]
    refine Finset.sum_congr rfl fun d₁ _ => ?_
    rw [Finset.mul_sum, Finset.mul_sum]
    refine Finset.sum_congr rfl fun d₂ _ => ?_
    by_cases h1 : d₁ ∣ n
    · by_cases h2 : d₂ ∣ n
      · rw [if_pos h1, if_pos h2, if_pos (Nat.lcm_dvd h1 h2)]; ring
      · have hnl : ¬ Nat.lcm d₁ d₂ ∣ n := fun h => h2 (dvd_trans (Nat.dvd_lcm_right d₁ d₂) h)
        rw [if_pos h1, if_neg h2, if_neg hnl]; ring
    · have hnl : ¬ Nat.lcm d₁ d₂ ∣ n := fun h => h1 (dvd_trans (Nat.dvd_lcm_left d₁ d₂) h)
      rw [if_neg h1, if_neg hnl]; ring
  simp_rw [hexp]
  rw [Finset.sum_comm]
  refine le_of_eq (Finset.sum_congr rfl fun d₁ _ => ?_)
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun d₂ _ => ?_
  rw [← Finset.mul_sum]

end StandaloneProofs.NumberTheory.FiniteRayHeckeTraceLiConverseAndSelbergSieve
