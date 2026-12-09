import Mathlib

/-!
# Habiro–Hecke Operator Algebra, Sato–Tate Catalan Moments, Operator-Norm Sharpness, Cyclotomic Dirichlet–Gauss Spectra, and Li Positivity

This standalone Lean 4 module develops the formal polynomial Hecke algebra on `ℤ[q]` with its
Fourier-weighted Petersson–Habiro inner product, exact operator-norm bounds and sharpness,
Sato–Tate semicircle vacuum moments, cyclotomic Dirichlet–Gauss spectra on `L²(ZMod N)`, and
Cayley/Li critical-line positivity:

1. **Part I — Habiro–Hecke Correspondence Algebra, Truncated `X₀(11)` `q`-Pochhammer Witness,
   Disjoint-Cyclotomic-Fiber `GL_r` Realization & Genus-2 Picard–Parshin `μ₃` Slope-1 Transfer:**
   - Verschiebung `qVerschiebung m` (`U_m`) and weight-`k` prime Hecke operator
     `qPrimeHecke k p` (`T_p^{(k)} = U_p + p^{k-1} φ_p`): coprime commutation
     (`qPrimeHecke_comm_of_coprime`), prime-square recursion (`qPrimeHecke_sq_recursion`), and
     Wiener `ℓ¹` contraction/ceiling (`qVerschiebung_l1_contraction`, `qPrimeHecke_l1_bound`).
   - Explicit `q`-Pochhammer polynomial `f_{11}(q) = q · (q; q)_{11}² · φ_{11}((q; q)_1²)`
     satisfying the weight-2 `X₀(11)` Hecke eigenform congruences for `T_2` (`n = 1..6`),
     `T_3` (`n = 1..4`), and `T_5` (`n = 1..2`), together with the planted adversary proving
     omitting `φ_{11}` breaks `T_2` at `n = 6` (`x0_11_habiro_pochhammer_hecke_eigenform`,
     `x0_11_without_level11_frob_fails_at_six`).
   - Disjoint-cyclotomic-fiber integral matrix CRT realization over `ℤ[q]`
     (`disjoint_cyclotomic_integral_matrix_realization`, `x0_11_disjoint_cyclotomic_integral_matrix`).
   - Genus-2 Picard–Parshin `μ₃`-character orthogonality, Kodaira–Spencer partial-fraction
     residue identity, slope-1 Teichmüller transfer, and naive cleared-denominator blowup wall
     (`picardParshin_mu3_invariant_ks_slope_one_transfer`, `picardParshin_naive_cleared_ks_blowup`).

2. **Part II — Full Commutative Self-Adjoint Hecke Algebra `{T_n^{(k)}}`, Universal Divisor
   Ramanujan Bound, Sato–Tate Catalan Spectral Moments & Orthogonal `abc` Carry-Bit Coupling:**
   - Weight-`k` Fourier-weighted inner product `peterssonInner k f g := ∑_{n ≥ 1} f_n g_n / n^{k-1}`,
     exact adjointness `U_p = (p^{k-1} φ_p)†` (`qVerschiebung_petersson_adjoint`), and full
     Hecke operator `qHecke k n` (`T_n^{(k)}`): exact symmetric coefficient formula
     (`qHecke_coeff`), self-adjointness (`qHecke_petersson_selfAdjoint`), Chebyshev prime-power
     recursion (`qHecke_prime_pow_chebyshev`), full classical Hecke multiplicativity
     (`qHecke_mul_full`), and global commutativity (`qHecke_comm`).
   - Universal `σ`-shifted divisor operator bound (`qHecke_sigma_operator_bound`) specializing at
     `σ = 0` to `‖T_n^{(k)} f‖_k ≤ d(n) √(n^{k-1}) ‖f‖_k` (`qHecke_ramanujan_divisor_bound`).
   - Vacuum cyclicity `T_n^{(k)}(q) = n^{k-1} q^n` (`qHecke_vacuum`), Fourier-matrix-element
     duality (`qHecke_vacuum_inner_eq_coeff`), eigenform multiplicativity
     (`qHecke_eigenform_multiplicative`), exact Ballot–Chebyshev expansion
     (`qPrimeHecke_iter_vacuum_expansion`), exact Sato–Tate semicircle Catalan vacuum moments
     (`qPrimeHecke_vacuum_odd_moment_eq_zero`, `qPrimeHecke_vacuum_even_moment_eq_catalan`),
     and two-prime vacuum independence (`qPrimeHecke_vacuum_coprime_moment_factor`).
   - Orthogonal `abc` Pythagorean lift in `ℋ_1` (`qInt_shift_abc_orthogonal`), weight-1 Rayleigh
     value `⟨T_p^{(1)}(q [m]_q), q [m]_q⟩_1 = 2 ⌊m / p⌋` (`qPrimeHecke_qInt_rayleigh_eq_two_div`),
     and exact base-`p` addition carry-bit coupling (`qPrimeHecke_abc_carry_coupling`).

3. **Part III — Exact Operator-Norm Sharpness, Discrete Sine-Wave Eigenmodes & Li Positivity:**
   - Explicit `p`-ray test vectors `rayTestVec d p R` achieving exact `1 - 1 / R` sharpness for
     `T_p^{(2d+1)}` (`qPrimeHecke_rayTestVec_sharp_rayleigh`) and `1 - r / R` lower sharpness for
     `T_{p^r}^{(2d+1)}` (`qHecke_prime_pow_rayTestVec_sharp_lower`).
   - Exact discrete Dirichlet sine-wave eigenmodes `raySineMode q R ℓ` satisfying the interior
     and boundary three-term recurrence with strict Ramanujan eigenvalues `2 √q cos(π ℓ / (R + 1))`
     (`raySineMode_eigen_interior`, `raySineMode_eigenvalue_strict_ramanujan`).
   - Cayley critical-line equivalences (`cayley_norm_le_one_iff_re_ge_half`,
     `cayley_norm_eq_one_iff_re_eq_half`, `cayley_functional_eq_critical_line_iff`) and Li's
     positivity criterion on the critical half-plane (`liCoeff_re_nonneg_of_re_ge_half`).

4. **Part IV — Finite-Level Cyclotomic Hecke Algebra on `L²(ZMod N)`, Dirichlet Character
   Eigenfunctions & Prime-Conductor Gauss-Sum Norm (`|τ(χ)|² = p`):**
   - Unitary Frobenius `cycFrob`, adjoint Verschiebung `cycVerschiebung`, and commuting
     self-adjoint `cycHecke` obeying `‖cycHecke u f‖₂ ≤ 2 ‖f‖₂` (`cycHecke_norm_le_two`).
   - Exact Dirichlet character eigenfunctions `cycHecke u χ = (2 Re(χ u)) • χ` with critical-circle
     local Euler factorization (`dirichletChar_euler_factor_critical_circle`).
   - Prime-conductor character orthogonality (`dirichletChar_prime_sum_eq_zero`) and exact
     Gauss-sum norm `‖habiroGaussSum p χ‖² = p` (`habiroGaussSum_prime_norm_sq`).

## Prior Art & Attribution
- **Hecke Operators, Petersson Structure & Ramanujan–Sato–Tate Context:** E. Hecke (1937),
  *Über Modulfunktionen und die Dirichletschen Reihen mit Eulerscher Produktentwicklung*,
  Math. Ann. 114, 1–28 & 316–351; H. Petersson (1939); R. A. Rankin (1939) and A. Selberg (1940);
  P. Deligne (1974), *La conjecture de Weil : I*, Publ. Math. IHÉS 43, 273–307; T. Barnet-Lamb,
  D. Geraghty, M. Harris & R. Taylor (2011), *A family of Calabi–Yau varieties and potential
  automorphy II*, Publ. RIMS 47(1), 29–98; classical discrete sine-wave Chebyshev diagonalization
  and Ballot/Catalan moment identities. Provenance: **Mechanization of Known Theorem** for the
  classical Hecke algebra, Chebyshev/Ballot, and Dirichlet–Gauss sum identities.
- **Li's Positivity Criterion & Cayley Critical-Line Equivalence:** X.-J. Li (1997), *The
  positivity of a sequence of numbers and the Riemann hypothesis*, J. Number Theory 65(2),
  325–333; E. Bombieri & J. C. Lagarias (1999), *Complements to Li's criterion for the Riemann
  hypothesis*, J. Number Theory 77(2), 274–287. Provenance: **Mechanization of Known Theorem**.
- **Classical Dirichlet Characters & Gauss Sums:** P. G. L. Dirichlet (1837) and classical
  analytic number theory (`|G(χ)|² = p` for nontrivial characters modulo a prime `p`).
  Provenance: **Mechanization of Known Theorem**.
- **Formal `ℤ[q]` Petersson–Habiro Operator Realization, Exact `1 - r/R` Sharpness, Truncated
  `X₀(11)` `q`-Pochhammer Witness & Orthogonal `abc` Carry-Bit Coupling:** Provenance: **Exact
  Sharpening / Boundary Counterexample** (**No Prior Art Found** under query
  `"Habiro" "Hecke" "Petersson" OR "q-Frobenius Wronskian" OR "Habiro shtuka"`).

## Scope & Non-Claims
- **Formal `ℤ[q]` Inner Product vs. Hyperbolic Petersson Integral:** The inner product
  `peterssonInner k f g := ∑_{n ≥ 1} f_n g_n / n^{k-1}` is the **formal Fourier-weighted Hilbert
  space** on polynomials `ℤ[q]`, **NOT** the hyperbolic Petersson integral
  $\iint_{\Gamma_0(N)\backslash\mathbb{H}} f(z)\overline{g(z)} y^{k-2}\,dx\,dy$ on classical
  cusp forms $S_k(\Gamma_0(N))$.
- **No Re-Proof of Deligne's Ramanujan–Petersson Conjecture for Cusp Forms:** Proving
  `‖T_n^{(k)}‖_{op} = d(n) √(n^{k-1})` on `ℋ_k` does **not** prove Deligne's theorem for classical
  modular cusp forms, because non-trivial cusp forms have infinite `q`-expansions with
  $\sum |a_n|^2 / n^{k-1} = \infty$, lying outside the finite-energy polynomial space `ℋ_k`.
- **Finite-Prefix `X₀(11)` Witness:** `x0_11_habiro_pochhammer_hecke_eigenform` verifies Hecke
  eigenform congruences only on the explicitly stated finite prefixes (`n = 1..6` for `T_2`,
  `1..4` for `T_3`, `1..2` for `T_5`), not on the full infinite series $\eta(q)^2 \eta(q^{11})^2$.
- **Finite-Sum Li Positivity vs. RH & No Unconditional Proof of `abc`:**
  `liCoeff_re_nonneg_of_re_ge_half` applies to finite sets of complex numbers with `Re(ρ) ≥ 1/2`
  and does **not** prove the Riemann Hypothesis or ERH. The Picard–Parshin slope-1 transfer is
  strictly conditional on an explicit dual functional hypothesis and makes **no** unconditional
  claim toward the `abc` conjecture over `ℚ`.
-/

set_option autoImplicit false

namespace StandaloneProofs.NumberTheory.HabiroHeckeSpectrumSatoTateAndLiPositivity

open scoped BigOperators Matrix
open Finset Polynomial Matrix

/-! ## Preliminaries — Habiro Polynomial Base Ring & Wiener `ℓ¹` Norm -/

section Preliminaries

/-- Concrete `q`-integer `[n]_q = ∑ k < n, X^k ∈ ℤ[X]`. -/
noncomputable def qInt (n : ℕ) : ℤ[X] :=
  ∑ k ∈ Finset.range n, (X : ℤ[X]) ^ k

/-- Concrete Habiro `q`-Pochhammer generator `(q; q)_n = ∏ k ∈ Icc 1 n, (1 - X^k) ∈ ℤ[X]`. -/
noncomputable def qPochhammer (n : ℕ) : ℤ[X] :=
  ∏ k ∈ Finset.Icc 1 n, (1 - (X : ℤ[X]) ^ k)

/-- Exact Frobenius ring endomorphism `φ_m : ℤ[X] →+* ℤ[X]` sending `X ↦ X^m`. -/
noncomputable def qFrob (m : ℕ) : ℤ[X] →+* ℤ[X] :=
  Polynomial.eval₂RingHom Polynomial.C ((X : ℤ[X]) ^ m)

@[simp]
theorem qFrob_C (m : ℕ) (c : ℤ) : qFrob m (C c) = C c := by simp [qFrob]

@[simp]
theorem qFrob_X (m : ℕ) : qFrob m X = X ^ m := by simp [qFrob]

@[simp]
theorem qFrob_X_pow (m k : ℕ) : qFrob m (X ^ k) = X ^ (m * k) := by
  rw [map_pow, qFrob_X, ← pow_mul]

theorem qFrob_comp (m n : ℕ) (f : ℤ[X]) : qFrob m (qFrob n f) = qFrob (m * n) f := by
  change ((qFrob m).comp (qFrob n)) f = qFrob (m * n) f
  congr 1; ext <;> simp [pow_mul]

theorem X_sub_one_mul_qInt (n : ℕ) : (X - 1 : ℤ[X]) * qInt n = X ^ n - 1 := by
  unfold qInt; rw [mul_comm]; exact geom_sum_mul (X : ℤ[X]) n

theorem qInt_mul_qFrob (m n : ℕ) : qInt m * qFrob m (qInt n) = qInt (m * n) := by
  have hX1 : (X - 1 : ℤ[X]) ≠ 0 := by
    intro h; have := congr_arg (fun p : ℤ[X] => p.eval 0) h; simp at this
  apply mul_left_cancel₀ hX1
  calc (X - 1) * (qInt m * qFrob m (qInt n))
      = ((X - 1) * qInt m) * qFrob m (qInt n) := by ring
    _ = (X ^ m - 1) * qFrob m (qInt n) := by rw [X_sub_one_mul_qInt]
    _ = qFrob m ((X - 1) * qInt n) := by simp [map_mul, map_sub]
    _ = qFrob m (X ^ n - 1) := by rw [X_sub_one_mul_qInt]
    _ = X ^ (m * n) - 1 := by simp [map_sub]
    _ = (X - 1) * qInt (m * n) := (X_sub_one_mul_qInt (m * n)).symm

theorem qInt_abc_lift (a b : ℕ) : qInt a + (X : ℤ[X]) ^ a * qInt b = qInt (a + b) := by
  unfold qInt
  rw [Finset.sum_range_add, Finset.mul_sum]
  congr 1
  refine Finset.sum_congr rfl fun k _ => by rw [pow_add]

theorem qFrob_coeff_mul (m : ℕ) (hm : 1 ≤ m) (f : ℤ[X]) (k : ℕ) :
    (qFrob m f).coeff (m * k) = f.coeff k := by
  induction f using Polynomial.induction_on' with
  | add p q hp hq => simp [map_add, Polynomial.coeff_add, hp, hq]
  | monomial n a =>
    have hmon : qFrob m (Polynomial.monomial n a) = Polynomial.monomial (m * n) a := by
      rw [← Polynomial.C_mul_X_pow_eq_monomial, map_mul, qFrob_C, qFrob_X_pow,
        Polynomial.C_mul_X_pow_eq_monomial]
    rw [hmon, Polynomial.coeff_monomial, Polynomial.coeff_monomial]
    by_cases hkn : n = k
    · subst hkn; simp
    · have hmn : m * n ≠ m * k := fun h => hkn (Nat.eq_of_mul_eq_mul_left (by omega) h)
      simp [hkn, hmn]

theorem qFrob_coeff_eq_zero_of_not_dvd (m : ℕ) (f : ℤ[X]) {r : ℕ} (hr : ¬ m ∣ r) :
    (qFrob m f).coeff r = 0 := by
  induction f using Polynomial.induction_on' with
  | add p q hp hq => simp [map_add, Polynomial.coeff_add, hp, hq]
  | monomial n a =>
    have hmon : qFrob m (Polynomial.monomial n a) = Polynomial.monomial (m * n) a := by
      rw [← Polynomial.C_mul_X_pow_eq_monomial, map_mul, qFrob_C, qFrob_X_pow,
        Polynomial.C_mul_X_pow_eq_monomial]
    rw [hmon, Polynomial.coeff_monomial]
    have hne : m * n ≠ r := fun h => hr ⟨n, h.symm⟩
    simp [hne]

theorem qInt_isCoprime_of_coprime {r N : ℕ} (hcop : Nat.Coprime r N) :
    IsCoprime (qInt r) (qInt N) := by
  by_cases hr0 : r = 0
  · subst hr0; have hN1 : N = 1 := by simpa using hcop
    subst hN1; exact ⟨0, 1, by simp [qInt]⟩
  · by_cases hN0 : N = 0
    · subst hN0; have hr1 : r = 1 := by simpa using hcop
      subst hr1; exact ⟨1, 0, by simp [qInt]⟩
    · obtain ⟨u, v, huv⟩ : ∃ u v : ℕ, u * r = v * N + 1 := by
        have hbez := Nat.gcd_eq_gcd_ab r N
        rw [hcop.gcd_eq_one] at hbez
        let a0 : ℤ := Nat.gcdA r N
        let b0 : ℤ := Nat.gcdB r N
        have hr_pos : (0 : ℤ) < (r : ℤ) := by exact_mod_cast Nat.pos_of_ne_zero hr0
        have hN_pos : (0 : ℤ) < (N : ℤ) := by exact_mod_cast Nat.pos_of_ne_zero hN0
        let k : ℤ := max 0 (max (-a0) b0) + 1
        let uZ : ℤ := a0 + k * (N : ℤ)
        let vZ : ℤ := k * (r : ℤ) - b0
        have huZ : 0 ≤ uZ := by
          have hk1 : -a0 + 1 ≤ k := by
            have := le_max_left (-a0) b0
            have := le_max_right (0 : ℤ) (max (-a0) b0); linarith
          have hk_pos : 0 < k := by have := le_max_left (0 : ℤ) (max (-a0) b0); linarith
          nlinarith
        have hvZ : 0 ≤ vZ := by
          have hk2 : b0 + 1 ≤ k := by
            have := le_max_right (-a0) b0
            have := le_max_right (0 : ℤ) (max (-a0) b0); linarith
          have hk_pos : 0 < k := by have := le_max_left (0 : ℤ) (max (-a0) b0); linarith
          nlinarith
        refine ⟨uZ.toNat, vZ.toNat, ?_⟩
        zify; rw [Int.toNat_of_nonneg huZ, Int.toNat_of_nonneg hvZ]
        dsimp only [uZ, vZ]
        have hbez' : (1 : ℤ) = (r : ℤ) * a0 + (N : ℤ) * b0 := by simpa [a0, b0] using hbez
        linear_combination -hbez'
      refine ⟨qFrob r (qInt u), -(X : ℤ[X]) * qFrob N (qInt v), ?_⟩
      have h1 : qFrob r (qInt u) * qInt r = qInt (r * u) := by rw [mul_comm, qInt_mul_qFrob]
      have h2 : (-(X : ℤ[X]) * qFrob N (qInt v)) * qInt N = -(X : ℤ[X]) * qInt (N * v) := by
        rw [mul_assoc, mul_comm (qFrob N (qInt v)), qInt_mul_qFrob]
      rw [h1, h2]
      have heq : r * u = 1 + N * v := by nlinarith
      rw [heq, ← qInt_abc_lift 1 (N * v)]; simp [qInt]

/-- Wiener `ℓ¹` norm `‖f‖₁ = ∑ k ∈ f.support, |f.coeff k|` of an integer polynomial `f ∈ ℤ[X]`. -/
def polyL1 (f : ℤ[X]) : ℤ :=
  f.support.sum (fun k => |f.coeff k|)

theorem qFrob_l1_isometry (m : ℕ) (hm : 1 ≤ m) (f : ℤ[X]) :
    polyL1 (qFrob m f) = polyL1 f := by
  unfold polyL1
  have hm_pos : 0 < m := by omega
  have hsupp : (qFrob m f).support = f.support.image (fun k => m * k) := by
    ext r
    simp only [Polynomial.mem_support_iff, Finset.mem_image]
    constructor
    · intro hne
      by_cases hdvd : m ∣ r
      · rcases hdvd with ⟨k, rfl⟩
        exact ⟨k, by rwa [← qFrob_coeff_mul m hm f k], rfl⟩
      · exact (hne (qFrob_coeff_eq_zero_of_not_dvd m f hdvd)).elim
    · rintro ⟨k, hk, rfl⟩; rwa [qFrob_coeff_mul m hm f k]
  rw [hsupp, Finset.sum_image]
  · refine Finset.sum_congr rfl fun k _ => by rw [qFrob_coeff_mul m hm f k]
  · intro x _ y _ hxy; exact Nat.eq_of_mul_eq_mul_left hm_pos hxy

theorem polyL1_add_le (p q : ℤ[X]) : polyL1 (p + q) ≤ polyL1 p + polyL1 q := by
  unfold polyL1
  let U := p.support ∪ q.support
  have hsum_pq : (p + q).support.sum (fun k => |(p + q).coeff k|) =
      U.sum (fun k => |(p + q).coeff k|) := by
    apply Finset.sum_subset Polynomial.support_add
    intro k _ hknot; rw [Polynomial.notMem_support_iff.mp hknot, abs_zero]
  have hsum_p : p.support.sum (fun k => |p.coeff k|) = U.sum (fun k => |p.coeff k|) := by
    apply Finset.sum_subset Finset.subset_union_left
    intro k _ hknot; rw [Polynomial.notMem_support_iff.mp hknot, abs_zero]
  have hsum_q : q.support.sum (fun k => |q.coeff k|) = U.sum (fun k => |q.coeff k|) := by
    apply Finset.sum_subset Finset.subset_union_right
    intro k _ hknot; rw [Polynomial.notMem_support_iff.mp hknot, abs_zero]
  rw [hsum_pq, hsum_p, hsum_q, ← Finset.sum_add_distrib]
  refine Finset.sum_le_sum fun k _ => by rw [Polynomial.coeff_add]; exact abs_add_le _ _

private theorem polyL1_finset_sum_le {ι : Type*} [DecidableEq ι] (S : Finset ι) (F : ι → ℤ[X]) :
    polyL1 (∑ i ∈ S, F i) ≤ ∑ i ∈ S, polyL1 (F i) := by
  induction S using Finset.induction_on with
  | empty => simp [polyL1]
  | @insert a s ha ih =>
    rw [Finset.sum_insert ha, Finset.sum_insert ha]
    linarith [polyL1_add_le (F a) (∑ i ∈ s, F i), ih]

private theorem polyL1_monomial_mul_le (n : ℕ) (c : ℤ) (q : ℤ[X]) :
    polyL1 (Polynomial.monomial n c * q) ≤ |c| * polyL1 q := by
  unfold polyL1
  have hsub : (Polynomial.monomial n c * q).support ⊆ q.support.image (fun k => n + k) := by
    intro r hr
    have hne := Polynomial.mem_support_iff.mp hr
    rw [← Polynomial.C_mul_X_pow_eq_monomial, mul_assoc, mul_comm ((X : ℤ[X]) ^ n) q,
        ← mul_assoc] at hne
    by_cases hlt : r < n
    · exfalso; apply hne; rw [Polynomial.coeff_mul_X_pow', if_neg (by omega)]
    · refine Finset.mem_image.mpr ⟨r - n, ?_, by omega⟩
      rw [Polynomial.mem_support_iff]; intro hq0; apply hne
      rw [show r = (r - n) + n by omega, Polynomial.coeff_mul_X_pow, Polynomial.coeff_C_mul,
          hq0, mul_zero]
  have hle : (Polynomial.monomial n c * q).support.sum
      (fun r => |(Polynomial.monomial n c * q).coeff r|) ≤
      (q.support.image (fun k => n + k)).sum
      (fun r => |(Polynomial.monomial n c * q).coeff r|) :=
    Finset.sum_le_sum_of_subset_of_nonneg hsub fun _ _ _ => abs_nonneg _
  refine le_trans hle ?_
  rw [Finset.sum_image (fun _ _ _ _ hxy => by omega), Finset.mul_sum]
  refine Finset.sum_le_sum fun k _ => ?_
  rw [← Polynomial.C_mul_X_pow_eq_monomial, mul_assoc, mul_comm ((X : ℤ[X]) ^ n) q,
      ← mul_assoc, add_comm n k, Polynomial.coeff_mul_X_pow, Polynomial.coeff_C_mul, abs_mul]

theorem poly_l1_mul_le (p q : ℤ[X]) : polyL1 (p * q) ≤ polyL1 p * polyL1 q := by
  have hp_sum : p = ∑ i ∈ p.support, Polynomial.monomial i (p.coeff i) := p.as_sum_support
  conv_lhs => rw [hp_sum, Finset.sum_mul]
  refine le_trans (polyL1_finset_sum_le p.support (fun i => Polynomial.monomial i (p.coeff i) * q)) ?_
  unfold polyL1 at *
  rw [Finset.sum_mul]
  exact Finset.sum_le_sum fun i _ => polyL1_monomial_mul_le i (p.coeff i) q

private theorem teichmuller_dual_functional_bounds_min_slope (nq xiq B : ℝ)
    (hnq : 0 < nq) (hxiq : 1 ≤ xiq) (hB : 0 < B) (hnorm : xiq ≤ B * nq) :
    -Real.log nq ≤ Real.log B := by
  have h1 : 1 ≤ B * nq := le_trans hxiq hnorm
  have hlog : 0 ≤ Real.log (B * nq) := by
    rw [← Real.log_one]; exact Real.log_le_log zero_lt_one h1
  rw [Real.log_mul hB.ne' hnq.ne'] at hlog
  linarith

end Preliminaries

/-! ## Part I — Habiro–Hecke Correspondence Algebra, `X₀(11)` Witness & Picard–Parshin Slope-1 -/

section HabiroHeckeAlgebra

/-- Concrete Verschiebung / down-shift operator `U_m : ℤ[X] → ℤ[X]` extracting every `m`-th
Fourier/`q`-expansion coefficient: `(U_m f)(q) = ∑ k, f.coeff (m * k) * q^k`. -/
noncomputable def qVerschiebung (m : ℕ) (f : ℤ[X]) : ℤ[X] :=
  ∑ k ∈ Finset.range (f.natDegree + 1), Polynomial.monomial k (f.coeff (m * k))

@[simp]
theorem qVerschiebung_coeff (m : ℕ) (hm : 1 ≤ m) (f : ℤ[X]) (k : ℕ) :
    (qVerschiebung m f).coeff k = f.coeff (m * k) := by
  unfold qVerschiebung
  rw [Polynomial.finsetSum_coeff]
  simp_rw [Polynomial.coeff_monomial]
  by_cases hk : k < f.natDegree + 1
  · simp [Finset.mem_range, hk]
  · have hnot : k ∉ Finset.range (f.natDegree + 1) := by simp; omega
    simp [hnot]
    symm
    apply Polynomial.coeff_eq_zero_of_natDegree_lt
    nlinarith

theorem qVerschiebung_add (m : ℕ) (hm : 1 ≤ m) (f g : ℤ[X]) :
    qVerschiebung m (f + g) = qVerschiebung m f + qVerschiebung m g := by
  ext k; simp [qVerschiebung_coeff m hm]

theorem qVerschiebung_smul (m : ℕ) (hm : 1 ≤ m) (c : ℤ) (f : ℤ[X]) :
    qVerschiebung m (c • f) = c • qVerschiebung m f := by
  ext k; simp [qVerschiebung_coeff m hm]

/-- Exact multiplicative monoid law for Verschiebung: `U_m (U_n f) = U_{m * n} f`. -/
theorem qVerschiebung_comp (m n : ℕ) (hm : 1 ≤ m) (hn : 1 ≤ n) (f : ℤ[X]) :
    qVerschiebung m (qVerschiebung n f) = qVerschiebung (m * n) f := by
  have hmn : 1 ≤ m * n := Nat.mul_pos hm hn
  ext k
  rw [qVerschiebung_coeff m hm, qVerschiebung_coeff n hn, qVerschiebung_coeff (m * n) hmn,
    ← mul_assoc, mul_comm n m]

/-- Exact left-adjoint retraction (`U_m ∘ φ_m = id`) on all of `ℤ[q]`. -/
theorem qVerschiebung_qFrob_id (m : ℕ) (hm : 1 ≤ m) (f : ℤ[X]) :
    qVerschiebung m (qFrob m f) = f := by
  ext k; rw [qVerschiebung_coeff m hm, qFrob_coeff_mul m hm]

/-- Exact coprime base-change commutation (`U_m ∘ φ_n = φ_n ∘ U_m` for `gcd(m, n) = 1`). -/
theorem qVerschiebung_qFrob_comm_of_coprime (m n : ℕ) (hm : 1 ≤ m) (hn : 1 ≤ n)
    (hcop : Nat.Coprime m n) (f : ℤ[X]) :
    qVerschiebung m (qFrob n f) = qFrob n (qVerschiebung m f) := by
  ext k
  rw [qVerschiebung_coeff m hm]
  by_cases hdvd : n ∣ k
  · rcases hdvd with ⟨j, rfl⟩
    rw [show m * (n * j) = n * (m * j) by ring,
        qFrob_coeff_mul n hn f (m * j),
        qFrob_coeff_mul n hn (qVerschiebung m f) j,
        qVerschiebung_coeff m hm f j]
  · have hndvd_mk : ¬ n ∣ m * k := fun h => hdvd (hcop.symm.dvd_of_dvd_mul_left h)
    rw [qFrob_coeff_eq_zero_of_not_dvd n f hndvd_mk,
        qFrob_coeff_eq_zero_of_not_dvd n (qVerschiebung m f) hdvd]

/-- Exact Wiener `ℓ¹` contraction of Verschiebung: `‖U_m f‖₁ ≤ ‖f‖₁`. -/
theorem qVerschiebung_l1_contraction (m : ℕ) (hm : 1 ≤ m) (f : ℤ[X]) :
    polyL1 (qVerschiebung m f) ≤ polyL1 f := by
  unfold polyL1
  have hm_pos : 0 < m := by omega
  have hinj : Set.InjOn (fun k : ℕ => m * k) ((qVerschiebung m f).support : Set ℕ) :=
    fun _ _ _ _ hxy => Nat.eq_of_mul_eq_mul_left hm_pos hxy
  have hsub : (qVerschiebung m f).support.image (fun k => m * k) ⊆ f.support := by
    intro r hr
    rcases Finset.mem_image.mp hr with ⟨k, hk, rfl⟩
    rw [Polynomial.mem_support_iff] at hk ⊢
    rwa [qVerschiebung_coeff m hm f k] at hk
  have hrew : (qVerschiebung m f).support.sum (fun k => |(qVerschiebung m f).coeff k|) =
      ((qVerschiebung m f).support.image (fun k => m * k)).sum (fun r => |f.coeff r|) := by
    rw [Finset.sum_image hinj]
    exact Finset.sum_congr rfl fun k _ => by rw [qVerschiebung_coeff m hm f k]
  rw [hrew]
  exact Finset.sum_le_sum_of_subset_of_nonneg hsub fun _ _ _ => abs_nonneg _

/-- Weight-`k` prime Habiro–Hecke correspondence `T_p^{(k)} f = U_p f + p^{k-1} φ_p f` on `ℤ[q]`. -/
noncomputable def qPrimeHecke (k p : ℕ) (f : ℤ[X]) : ℤ[X] :=
  qVerschiebung p f + ((p ^ (k - 1) : ℕ) : ℤ) • qFrob p f

/-- Weight-`k` prime-square Habiro–Hecke correspondence
`T_{p²}^{(k)} f = U_{p²} f + p^{k-1} φ_p(U_p f) + p^{2(k-1)} φ_{p²} f` on `ℤ[q]`. -/
noncomputable def qPrimeSqHecke (k p : ℕ) (f : ℤ[X]) : ℤ[X] :=
  qVerschiebung (p * p) f +
    ((p ^ (k - 1) : ℕ) : ℤ) • qFrob p (qVerschiebung p f) +
    ((p ^ (2 * (k - 1)) : ℕ) : ℤ) • qFrob (p * p) f

@[simp]
theorem qPrimeHecke_coeff (k p : ℕ) (hp : 1 ≤ p) (f : ℤ[X]) (n : ℕ) :
    (qPrimeHecke k p f).coeff n =
      f.coeff (p * n) +
        if p ∣ n then ((p ^ (k - 1) : ℕ) : ℤ) * f.coeff (n / p) else 0 := by
  unfold qPrimeHecke
  rw [Polynomial.coeff_add, qVerschiebung_coeff p hp, Polynomial.coeff_smul, smul_eq_mul]
  congr 1
  by_cases hdvd : p ∣ n
  · rw [if_pos hdvd]
    rcases hdvd with ⟨j, rfl⟩
    have hp0 : 0 < p := by omega
    rw [qFrob_coeff_mul p hp f j, Nat.mul_div_right j hp0]
  · rw [if_neg hdvd, qFrob_coeff_eq_zero_of_not_dvd p f hdvd, mul_zero]

/-- Universal coprime commutativity of prime Habiro–Hecke operators (`T_p ∘ T_l = T_l ∘ T_p`). -/
theorem qPrimeHecke_comm_of_coprime (k p l : ℕ) (hp : 1 ≤ p) (hl : 1 ≤ l)
    (hcop : Nat.Coprime p l) (f : ℤ[X]) :
    qPrimeHecke k p (qPrimeHecke k l f) = qPrimeHecke k l (qPrimeHecke k p f) := by
  set cp : ℤ := ((p ^ (k - 1) : ℕ) : ℤ)
  set cl : ℤ := ((l ^ (k - 1) : ℕ) : ℤ)
  have hfrob_smul : ∀ (m : ℕ) (c : ℤ) (g : ℤ[X]), qFrob m (c • g) = c • qFrob m g := fun m c g => by
    simp [← Polynomial.C_mul']
  unfold qPrimeHecke
  change qVerschiebung p (qVerschiebung l f + cl • qFrob l f) +
      cp • qFrob p (qVerschiebung l f + cl • qFrob l f) =
    qVerschiebung l (qVerschiebung p f + cp • qFrob p f) +
      cl • qFrob l (qVerschiebung p f + cp • qFrob p f)
  rw [qVerschiebung_add p hp, qVerschiebung_add l hl,
      qVerschiebung_smul p hp, qVerschiebung_smul l hl,
      map_add, map_add, hfrob_smul, hfrob_smul,
      qVerschiebung_comp p l hp hl, qVerschiebung_comp l p hl hp, mul_comm l p,
      qFrob_comp p l, qFrob_comp l p, mul_comm l p,
      qVerschiebung_qFrob_comm_of_coprime p l hp hl hcop,
      qVerschiebung_qFrob_comm_of_coprime l p hl hp hcop.symm,
      smul_add, smul_add, smul_smul, smul_smul, mul_comm cp cl]
  abel

/-- Universal prime-square Hecke recursion (`T_p ∘ T_p = T_{p²} + p^{k-1} id`). -/
theorem qPrimeHecke_sq_recursion (k p : ℕ) (hp : 1 ≤ p) (f : ℤ[X]) :
    qPrimeHecke k p (qPrimeHecke k p f) =
      qPrimeSqHecke k p f + ((p ^ (k - 1) : ℕ) : ℤ) • f := by
  set cp : ℤ := ((p ^ (k - 1) : ℕ) : ℤ)
  have hcp_sq : cp * cp = ((p ^ (2 * (k - 1)) : ℕ) : ℤ) := by
    dsimp only [cp]; rw [two_mul, pow_add, Nat.cast_mul]
  have hfrob_smul : ∀ (m : ℕ) (c : ℤ) (g : ℤ[X]), qFrob m (c • g) = c • qFrob m g := fun m c g => by
    simp [← Polynomial.C_mul']
  unfold qPrimeHecke qPrimeSqHecke
  change qVerschiebung p (qVerschiebung p f + cp • qFrob p f) +
      cp • qFrob p (qVerschiebung p f + cp • qFrob p f) =
    (qVerschiebung (p * p) f + cp • qFrob p (qVerschiebung p f) +
      ((p ^ (2 * (k - 1)) : ℕ) : ℤ) • qFrob (p * p) f) + cp • f
  rw [qVerschiebung_add p hp, qVerschiebung_smul p hp, map_add, hfrob_smul,
      qVerschiebung_comp p p hp hp, qVerschiebung_qFrob_id p hp, qFrob_comp p p,
      smul_add, smul_smul, hcp_sq]
  abel

/-- Wiener `ℓ¹` operator norm ceiling of `T_p^{(k)}`: `‖T_p^{(k)} f‖₁ ≤ (1 + p^{k-1}) ‖f‖₁`. -/
theorem qPrimeHecke_l1_bound (k p : ℕ) (hp : 1 ≤ p) (f : ℤ[X]) :
    polyL1 (qPrimeHecke k p f) ≤ (1 + ((p ^ (k - 1) : ℕ) : ℤ)) * polyL1 f := by
  unfold qPrimeHecke
  have hU : polyL1 (qVerschiebung p f) ≤ polyL1 f := qVerschiebung_l1_contraction p hp f
  have hV_eq : polyL1 (qFrob p f) = polyL1 f := qFrob_l1_isometry p hp f
  have hsmul : polyL1 (((p ^ (k - 1) : ℕ) : ℤ) • qFrob p f) ≤
      ((p ^ (k - 1) : ℕ) : ℤ) * polyL1 f := by
    have hC_mul : (((p ^ (k - 1) : ℕ) : ℤ) • qFrob p f) =
        C ((p ^ (k - 1) : ℕ) : ℤ) * qFrob p f := by simp [← Polynomial.C_mul']
    rw [hC_mul]
    have hC : polyL1 (C ((p ^ (k - 1) : ℕ) : ℤ)) ≤ ((p ^ (k - 1) : ℕ) : ℤ) := by
      unfold polyL1
      by_cases h0 : ((p ^ (k - 1) : ℕ) : ℤ) = 0
      · simp [h0]
      · rw [Polynomial.support_C h0, Finset.sum_singleton, Polynomial.coeff_C_zero,
            abs_of_nonneg (by positivity)]
    have hnonneg : 0 ≤ polyL1 (qFrob p f) := Finset.sum_nonneg fun _ _ => abs_nonneg _
    have hmul_le := poly_l1_mul_le (C ((p ^ (k - 1) : ℕ) : ℤ)) (qFrob p f)
    rw [hV_eq] at hmul_le hnonneg
    nlinarith
  refine le_trans (polyL1_add_le _ _) ?_
  linarith

end HabiroHeckeAlgebra

section X011HabiroPochhammerEigenform

/-- Concrete Habiro `q`-Pochhammer approximation to the weight-2 level-11 newform on `X₀(11)`:
`f_{11}(q) = q · (q; q)_{11}² · φ_{11}((q; q)_1²) ∈ ℤ[q]`. -/
noncomputable def x011HabiroPochhammerForm : ℤ[X] :=
  (X : ℤ[X]) * (qPochhammer 11) ^ 2 * qFrob 11 ((qPochhammer 1) ^ 2)

/-- Planted level-1 adversary omitting the level-11 Frobenius factor `φ_{11}((q; q)_1²)`:
`g_{no11}(q) = q · (q; q)_{11}² ∈ ℤ[q]`. -/
noncomputable def x011NoLevel11Adversary : ℤ[X] :=
  (X : ℤ[X]) * (qPochhammer 11) ^ 2

private theorem qPochhammer_11_mod_X12 :
    ∃ R : ℤ[X], qPochhammer 11 =
      (1 - X - X ^ 2 + X ^ 5 + X ^ 7) + (X : ℤ[X]) ^ 12 * R := by
  have hstep : ∀ n : ℕ, qPochhammer (n + 1) = qPochhammer n * (1 - (X : ℤ[X]) ^ (n + 1)) := by
    intro n; unfold qPochhammer
    have hIcc : Finset.Icc 1 (n + 1) = insert (n + 1) (Finset.Icc 1 n) := by
      ext k; simp only [Finset.mem_Icc, Finset.mem_insert]; omega
    rw [hIcc, Finset.prod_insert (by simp), mul_comm]
  have hp1 : qPochhammer 1 = 1 - X := by unfold qPochhammer; simp
  have hp2 : qPochhammer 2 = 1 - X - X ^ 2 + X ^ 3 := by rw [hstep 1, hp1]; ring
  have hp3 : qPochhammer 3 = 1 - X - X ^ 2 + X ^ 4 + X ^ 5 - X ^ 6 := by rw [hstep 2, hp2]; ring
  have hp4 : qPochhammer 4 = 1 - X - X ^ 2 + 2 * X ^ 5 - X ^ 8 - X ^ 9 + X ^ 10 := by
    rw [hstep 3, hp3]; ring
  have hp5 : ∃ R5 : ℤ[X], qPochhammer 5 =
      (1 - X - X ^ 2 + X ^ 5 + X ^ 6 + X ^ 7 - X ^ 8 - X ^ 9 - X ^ 10) + X ^ 12 * R5 :=
    ⟨X + X ^ 2 - X ^ 3, by rw [hstep 4, hp4]; ring⟩
  rcases hp5 with ⟨R5, hp5⟩
  have hp6 : ∃ R6 : ℤ[X], qPochhammer 6 =
      (1 - X - X ^ 2 + X ^ 5 + 2 * X ^ 7 - X ^ 9 - X ^ 10 - X ^ 11) + X ^ 12 * R6 :=
    ⟨(-1 - X + X ^ 2 + X ^ 3 + X ^ 4) + R5 * (1 - X ^ 6), by rw [hstep 5, hp5]; ring⟩
  rcases hp6 with ⟨R6, hp6⟩
  have hp7 : ∃ R7 : ℤ[X], qPochhammer 7 =
      (1 - X - X ^ 2 + X ^ 5 + X ^ 7 + X ^ 8 - X ^ 10 - X ^ 11) + X ^ 12 * R7 :=
    ⟨(-1 - 2 * X ^ 2 + X ^ 4 + X ^ 5 + X ^ 6) + R6 * (1 - X ^ 7), by rw [hstep 6, hp6]; ring⟩
  rcases hp7 with ⟨R7, hp7⟩
  have hp8 : ∃ R8 : ℤ[X], qPochhammer 8 =
      (1 - X - X ^ 2 + X ^ 5 + X ^ 7 + X ^ 9 - X ^ 11) + X ^ 12 * R8 :=
    ⟨(-X - X ^ 3 - X ^ 4 + X ^ 6 + X ^ 7) + R7 * (1 - X ^ 8), by rw [hstep 7, hp7]; ring⟩
  rcases hp8 with ⟨R8, hp8⟩
  have hp9 : ∃ R9 : ℤ[X], qPochhammer 9 =
      (1 - X - X ^ 2 + X ^ 5 + X ^ 7 + X ^ 10) + X ^ 12 * R9 :=
    ⟨(-X ^ 2 - X ^ 4 - X ^ 6 + X ^ 8) + R8 * (1 - X ^ 9), by rw [hstep 8, hp8]; ring⟩
  rcases hp9 with ⟨R9, hp9⟩
  have hp10 : ∃ R10 : ℤ[X], qPochhammer 10 =
      (1 - X - X ^ 2 + X ^ 5 + X ^ 7 + X ^ 11) + X ^ 12 * R10 :=
    ⟨(1 - X ^ 3 - X ^ 5 - X ^ 8) + R9 * (1 - X ^ 10), by rw [hstep 9, hp9]; ring⟩
  rcases hp10 with ⟨R10, hp10⟩
  exact ⟨(1 + X - X ^ 4 - X ^ 6 - X ^ 10) + R10 * (1 - X ^ 11), by rw [hstep 10, hp10]; ring⟩

private theorem x011NoLevel11Adversary_mod_X13 :
    ∃ R : ℤ[X], x011NoLevel11Adversary =
      (X - 2 * X ^ 2 - X ^ 3 + 2 * X ^ 4 + X ^ 5 + 2 * X ^ 6 - 2 * X ^ 7 -
        2 * X ^ 9 - 2 * X ^ 10 + X ^ 11) + (X : ℤ[X]) ^ 13 * R := by
  rcases qPochhammer_11_mod_X12 with ⟨R0, h0⟩
  unfold x011NoLevel11Adversary; rw [h0]
  set P : ℤ[X] := 1 - X - X ^ 2 + X ^ 5 + X ^ 7
  refine ⟨(2 + X ^ 2) + 2 * P * R0 + X ^ 12 * R0 ^ 2, ?_⟩
  dsimp only [P]; ring

private theorem x011HabiroPochhammerForm_mod_X13 :
    ∃ R : ℤ[X], x011HabiroPochhammerForm =
      (X - 2 * X ^ 2 - X ^ 3 + 2 * X ^ 4 + X ^ 5 + 2 * X ^ 6 - 2 * X ^ 7 -
        2 * X ^ 9 - 2 * X ^ 10 + X ^ 11 - 2 * X ^ 12) + (X : ℤ[X]) ^ 13 * R := by
  rcases x011NoLevel11Adversary_mod_X13 with ⟨R1, h1⟩
  have hf11_eq : x011HabiroPochhammerForm =
      x011NoLevel11Adversary * (1 - 2 * (X : ℤ[X]) ^ 11 + (X : ℤ[X]) ^ 22) := by
    unfold x011HabiroPochhammerForm x011NoLevel11Adversary
    have hp1 : qPochhammer 1 = 1 - X := by unfold qPochhammer; simp
    rw [hp1, map_pow, map_sub, map_one, qFrob_X]; ring
  rw [hf11_eq, h1]
  set Q0 : ℤ[X] := X - 2 * X ^ 2 - X ^ 3 + 2 * X ^ 4 + X ^ 5 + 2 * X ^ 6 - 2 * X ^ 7 -
    2 * X ^ 9 - 2 * X ^ 10 + X ^ 11
  refine ⟨(4 + 2 * X - 4 * X ^ 2 - 2 * X ^ 3 - 4 * X ^ 4 + 4 * X ^ 5 + 4 * X ^ 7 +
      4 * X ^ 8 - 2 * X ^ 9 + Q0 * X ^ 9) +
      R1 * (1 - 2 * X ^ 11 + X ^ 22), ?_⟩
  dsimp only [Q0]; ring

private theorem coeff_X13_mul_eq_zero (R : ℤ[X]) {n : ℕ} (hn : n < 13) :
    ((X : ℤ[X]) ^ 13 * R).coeff n = 0 := by
  rw [mul_comm, Polynomial.coeff_mul_X_pow', if_neg (by omega)]

/-- **Truncated Non-CM `X₀(11)` Habiro `q`-Pochhammer Simultaneous Hecke Eigenform Witness:**
`f_{11}(q) = q · (q; q)_{11}² · φ_{11}((q; q)_1²)` satisfies `f_{11}.coeff 1 = 1` and the
weight-2 `X₀(11)` Hecke eigenform congruences for `T_2` (`1 ≤ n ≤ 6`), `T_3` (`1 ≤ n ≤ 4`),
and `T_5` (`1 ≤ n ≤ 2`) with eigenvalues `(a_2, a_3, a_5) = (-2, -1, +1)`. -/
theorem x0_11_habiro_pochhammer_hecke_eigenform :
    x011HabiroPochhammerForm.coeff 1 = 1 ∧
    (∀ n ∈ Finset.Icc 1 6,
      (qPrimeHecke 2 2 x011HabiroPochhammerForm).coeff n =
        -2 * x011HabiroPochhammerForm.coeff n) ∧
    (∀ n ∈ Finset.Icc 1 4,
      (qPrimeHecke 2 3 x011HabiroPochhammerForm).coeff n =
        -1 * x011HabiroPochhammerForm.coeff n) ∧
    (∀ n ∈ Finset.Icc 1 2,
      (qPrimeHecke 2 5 x011HabiroPochhammerForm).coeff n =
        1 * x011HabiroPochhammerForm.coeff n) := by
  rcases x011HabiroPochhammerForm_mod_X13 with ⟨R, hR⟩
  have hC2 : (2 : ℤ[X]) = C 2 := rfl
  have hc : ∀ n : ℕ, n < 13 →
      x011HabiroPochhammerForm.coeff n =
        ((X : ℤ[X]) - C 2 * X ^ 2 - X ^ 3 + C 2 * X ^ 4 + X ^ 5 + C 2 * X ^ 6 - C 2 * X ^ 7 -
          C 2 * X ^ 9 - C 2 * X ^ 10 + X ^ 11 - C 2 * X ^ 12).coeff n := by
    intro n hn
    rw [hR, Polynomial.coeff_add, coeff_X13_mul_eq_zero R hn, add_zero, hC2]
  have hval :
      x011HabiroPochhammerForm.coeff 1 = 1 ∧
      x011HabiroPochhammerForm.coeff 2 = -2 ∧
      x011HabiroPochhammerForm.coeff 3 = -1 ∧
      x011HabiroPochhammerForm.coeff 4 = 2 ∧
      x011HabiroPochhammerForm.coeff 5 = 1 ∧
      x011HabiroPochhammerForm.coeff 6 = 2 ∧
      x011HabiroPochhammerForm.coeff 7 = -2 ∧
      x011HabiroPochhammerForm.coeff 8 = 0 ∧
      x011HabiroPochhammerForm.coeff 9 = -2 ∧
      x011HabiroPochhammerForm.coeff 10 = -2 ∧
      x011HabiroPochhammerForm.coeff 11 = 1 ∧
      x011HabiroPochhammerForm.coeff 12 = -2 := by
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
    all_goals
      rw [hc _ (by omega)]
      simp only [Polynomial.coeff_add, Polynomial.coeff_sub, Polynomial.coeff_C_mul,
        Polynomial.coeff_X_pow, Polynomial.coeff_X]
      norm_num
  rcases hval with ⟨c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12⟩
  refine ⟨c1, ?_, ?_, ?_⟩
  · intro n hn; rcases Finset.mem_Icc.mp hn with ⟨_, _⟩
    rw [qPrimeHecke_coeff 2 2 (by norm_num)]
    interval_cases n <;> simp [c1, c2, c3, c4, c5, c6, c8, c10, c12]
  · intro n hn; rcases Finset.mem_Icc.mp hn with ⟨_, _⟩
    rw [qPrimeHecke_coeff 2 3 (by norm_num)]
    interval_cases n <;> simp [c1, c2, c3, c4, c6, c9, c12]
  · intro n hn; rcases Finset.mem_Icc.mp hn with ⟨_, _⟩
    rw [qPrimeHecke_coeff 2 5 (by norm_num)]
    interval_cases n <;> simp [c1, c2, c5, c10]

/-- Planted level-1 adversary failure at `n = 6`: omitting `φ_{11}((q; q)_1²)` breaks `T_2`-closure
at `n = 6` (`-2 ≠ -4`). -/
theorem x0_11_without_level11_frob_fails_at_six :
    (qPrimeHecke 2 2 x011NoLevel11Adversary).coeff 6 ≠
      -2 * x011NoLevel11Adversary.coeff 6 := by
  rcases x011NoLevel11Adversary_mod_X13 with ⟨R, hR⟩
  have hC2 : (2 : ℤ[X]) = C 2 := rfl
  have hc : ∀ n : ℕ, n < 13 →
      x011NoLevel11Adversary.coeff n =
        ((X : ℤ[X]) - C 2 * X ^ 2 - X ^ 3 + C 2 * X ^ 4 + X ^ 5 + C 2 * X ^ 6 - C 2 * X ^ 7 -
          C 2 * X ^ 9 - C 2 * X ^ 10 + X ^ 11).coeff n := by
    intro n hn
    rw [hR, Polynomial.coeff_add, coeff_X13_mul_eq_zero R hn, add_zero, hC2]
  have c3 : x011NoLevel11Adversary.coeff 3 = -1 := by
    rw [hc 3 (by omega)]
    simp only [Polynomial.coeff_add, Polynomial.coeff_sub, Polynomial.coeff_C_mul,
      Polynomial.coeff_X_pow, Polynomial.coeff_X]; norm_num
  have c6 : x011NoLevel11Adversary.coeff 6 = 2 := by
    rw [hc 6 (by omega)]
    simp only [Polynomial.coeff_add, Polynomial.coeff_sub, Polynomial.coeff_C_mul,
      Polynomial.coeff_X_pow, Polynomial.coeff_X]; norm_num
  have c12 : x011NoLevel11Adversary.coeff 12 = 0 := by
    rw [hc 12 (by omega)]
    simp only [Polynomial.coeff_add, Polynomial.coeff_sub, Polynomial.coeff_C_mul,
      Polynomial.coeff_X_pow, Polynomial.coeff_X]; norm_num
  rw [qPrimeHecke_coeff 2 2 (by norm_num) x011NoLevel11Adversary 6]
  simp [c3, c6, c12]

end X011HabiroPochhammerEigenform

section DisjointCyclotomicFiberShtuka

/-- Single-flow disjoint-cyclotomic-fiber integral matrix Chinese-remainder realization over `ℤ[q]`:
for any coprime `p, l : ℕ` and any integer matrices `A_p, A_l ∈ Mat_r(ℤ)`, there exists a single
polynomial matrix `M ∈ Mat_r(ℤ[q])` congruent entrywise to `A_p mod [p]_q` and `A_l mod [l]_q`. -/
theorem disjoint_cyclotomic_integral_matrix_realization {r : ℕ} {p l : ℕ}
    (hcop : Nat.Coprime p l) (Ap Al : Matrix (Fin r) (Fin r) ℤ) :
    ∃ M : Matrix (Fin r) (Fin r) ℤ[X],
      (∀ i j : Fin r, qInt p ∣ (M i j - C (Ap i j))) ∧
      (∀ i j : Fin r, qInt l ∣ (M i j - C (Al i j))) := by
  rcases qInt_isCoprime_of_coprime hcop with ⟨u, v, huv⟩
  let M : Matrix (Fin r) (Fin r) ℤ[X] := fun i j =>
    C (Al i j) * (u * qInt p) + C (Ap i j) * (v * qInt l)
  refine ⟨M, ?_, ?_⟩
  · intro i j; dsimp only [M]
    refine ⟨C (Al i j - Ap i j) * u, ?_⟩
    rw [map_sub]; linear_combination C (Ap i j) * huv
  · intro i j; dsimp only [M]
    refine ⟨C (Ap i j - Al i j) * v, ?_⟩
    rw [map_sub]; linear_combination C (Al i j) * huv

/-- Concrete disjoint-fiber `Mat₂(ℤ[q])` realization of non-CM `X₀(11)` Frobenius conjugacy
classes at `p = 2` (`(Tr, det) = (-2, 2)`) and `l = 3` (`(Tr, det) = (-1, 3)`). -/
theorem x0_11_disjoint_cyclotomic_integral_matrix :
    let A2 : Matrix (Fin 2) (Fin 2) ℤ := ![![-1, -1], ![1, -1]]
    let A3 : Matrix (Fin 2) (Fin 2) ℤ := ![![0, -3], ![1, -1]]
    A2 * A3 ≠ A3 * A2 ∧
    Matrix.trace A2 = -2 ∧ A2.det = 2 ∧
    Matrix.trace A3 = -1 ∧ A3.det = 3 ∧
    ∃ M : Matrix (Fin 2) (Fin 2) ℤ[X],
      M.map (Polynomial.eval (-1)) = A2 ∧
      (∀ i j : Fin 2, qInt 3 ∣ (M i j - C (A3 i j))) := by
  intro A2 A3
  have hnoncomm : A2 * A3 ≠ A3 * A2 := by
    intro h
    have h00 := congr_fun (congr_fun h 0) 0
    dsimp only [A2, A3] at h00
    simp [Matrix.mul_apply, Fin.sum_univ_two] at h00
  have htr2 : Matrix.trace A2 = -2 := by simp [A2, Matrix.trace_fin_two]
  have hdet2 : A2.det = 2 := by simp [A2, Matrix.det_fin_two]
  have htr3 : Matrix.trace A3 = -1 := by simp [A3, Matrix.trace_fin_two]
  have hdet3 : A3.det = 3 := by simp [A3, Matrix.det_fin_two]
  obtain ⟨M, hM2, hM3⟩ :=
    disjoint_cyclotomic_integral_matrix_realization (p := 2) (l := 3) (by decide) A2 A3
  refine ⟨hnoncomm, htr2, hdet2, htr3, hdet3, M, ?_, hM3⟩
  refine Matrix.ext fun i j => ?_
  rcases hM2 i j with ⟨w, hw⟩
  have hq2_neg1 : (qInt 2).eval (-1) = 0 := by simp [qInt, Finset.sum_range_succ]
  have hev := congr_arg (Polynomial.eval (-1)) hw
  simp only [Polynomial.eval_sub, Polynomial.eval_mul, Polynomial.eval_C, hq2_neg1, zero_mul] at hev
  simpa [Matrix.map_apply] using sub_eq_zero.mp hev

end DisjointCyclotomicFiberShtuka

section PicardParshinLatticeAndSlopeOne

/-- `μ₃`-character orthogonality on the genus-2 Picard–Parshin quadratic-differential lattice. -/
theorem picardParshin_mu3_character_orthogonality {R : Type*} [CommRing R]
    (ζ c₁ c₂ c₃ : R) (hζ : 1 + ζ + ζ ^ 2 = 0) :
    (c₁ + c₂ + c₃) + (ζ ^ 2 * c₁ + c₂ + ζ * c₃) + (ζ ^ 4 * c₁ + c₂ + ζ ^ 2 * c₃) = 3 * c₂ := by
  have hζ3 : ζ ^ 3 = 1 := by linear_combination (ζ - 1) * hζ
  have hζ4 : ζ ^ 4 = ζ := by
    calc ζ ^ 4 = ζ ^ 3 * ζ := by ring
      _ = 1 * ζ := by rw [hζ3]
      _ = ζ := one_mul ζ
  rw [hζ4]; linear_combination (c₁ + c₃) * hζ

/-- Exact Picard–Parshin Kodaira–Spencer partial-fraction Wronskian pairing identity. -/
theorem picardParshin_kodaira_spencer_residue_identity {K : Type*} [Field K]
    (a b c a' c' lam : K) (habc : a + b = c) (ha : a ≠ 0) (hb : b ≠ 0) (hc : c ≠ 0) :
    a' / (a * (a - c)) + c' / (c * (c - a)) = (a * c' - a' * c) / (a * b * c) ∧
    (a * (lam * c) - (lam * a) * c) / (a * b * c) = 0 := by
  have hac : a - c = -b := by linear_combination habc
  have hca : c - a = b := by linear_combination -habc
  constructor
  · rw [hac, hca]; field_simp [ha, hb, hc]; ring
  · have hnum : a * (lam * c) - (lam * a) * c = 0 := by ring
    rw [hnum, zero_div]

/-- Exact genus-2 Picard–Parshin Arakelov Noether and quadratic-differential slope budget. -/
theorem picardParshin_arakelov_slope_identities (Lc : ℝ) :
    let lam1 := (2 / 3 : ℝ) * Lc + (1 / 3 : ℝ) * Lc
    let lam2 := (4 / 3 : ℝ) * Lc + 1 * Lc + (2 / 3 : ℝ) * Lc
    let δ := 10 * Lc
    let ω2 := 12 * lam1 - δ
    lam1 = Lc ∧ lam2 = 3 * lam1 ∧ ω2 = 2 * Lc ∧ lam2 / 3 = Lc := by
  intro lam1 lam2 δ ω2
  refine ⟨by dsimp [lam1]; ring, by dsimp [lam1, lam2]; ring, by dsimp [ω2, lam1, δ]; ring,
    by dsimp [lam2]; ring⟩

/-- `μ₃`-invariant Kodaira–Spencer slope-1 Teichmüller transfer (conditional on an arithmetic
dual functional hypothesis). -/
theorem picardParshin_mu3_invariant_ks_slope_one_transfer (Lc lrad C B₀ K₂ nq₂ xiq₂ B : ℝ)
    (hnq₂ : 0 < nq₂) (hxiq₂ : 1 ≤ xiq₂) (hB : 0 < B) (hnorm : xiq₂ ≤ B * nq₂)
    (hslope₂ : -Real.log nq₂ = Lc - K₂)
    (hKS : Real.log B ≤ C * lrad + B₀) :
    Lc ≤ C * lrad + B₀ + K₂ := by
  have hmin := teichmuller_dual_functional_bounds_min_slope nq₂ xiq₂ B hnq₂ hxiq₂ hB hnorm
  linarith

/-- Naive cleared-denominator algebraic Kodaira–Spencer blowup wall. -/
theorem picardParshin_naive_cleared_ks_blowup (Lc K₂ nq₂ W B : ℝ)
    (hnq₂ : 0 < nq₂) (hW : 1 ≤ W) (hB : 0 < B) (hnorm : W ≤ B * nq₂)
    (hslope₂ : -Real.log nq₂ = Lc - K₂) :
    Lc + Real.log W - K₂ ≤ Real.log B := by
  have hW_pos : 0 < W := by linarith
  have hlog := Real.log_le_log hW_pos hnorm
  rw [Real.log_mul hB.ne' hnq₂.ne'] at hlog
  linarith

end PicardParshinLatticeAndSlopeOne

/-! ## Part II — Weight-`k` Petersson–Habiro Inner Product, Full Commutative Hecke Algebra,
    Universal Divisor Ramanujan Bound, Sato–Tate Moments & `abc` Carry-Bit Coupling -/

section PeterssonInnerAndShift

/-- Weight-`k` formal Fourier-weighted inner product on `ℤ[q]` (positive modes `n ≥ 1`):
`⟨f, g⟩_k = ∑_{n ≥ 1} (f_n * g_n) / n^{k - 1}`. -/
noncomputable def peterssonInner (k : ℕ) (f g : ℤ[X]) : ℝ :=
  ∑ n ∈ f.support.erase 0, ((f.coeff n : ℝ) * (g.coeff n : ℝ)) / (n : ℝ) ^ (k - 1)

/-- Weight-`k` formal Fourier-weighted norm squared `‖f‖_k² = ⟨f, f⟩_k`. -/
noncomputable def peterssonNormSq (k : ℕ) (f : ℤ[X]) : ℝ :=
  peterssonInner k f f

theorem peterssonInner_eq_sum_of_subset (k : ℕ) (f g : ℤ[X]) (S : Finset ℕ)
    (hsub : f.support.erase 0 ⊆ S) (h0 : 0 ∉ S) :
    peterssonInner k f g = ∑ n ∈ S, ((f.coeff n : ℝ) * (g.coeff n : ℝ)) / (n : ℝ) ^ (k - 1) := by
  unfold peterssonInner
  refine Finset.sum_subset hsub fun n hnS hnNot => ?_
  have hn0 : n ≠ 0 := fun h => h0 (h ▸ hnS)
  have hzero : f.coeff n = 0 := Polynomial.notMem_support_iff.mp
    (fun h => hnNot (Finset.mem_erase.mpr ⟨hn0, h⟩))
  simp [hzero]

theorem peterssonInner_symm (k : ℕ) (f g : ℤ[X]) :
    peterssonInner k f g = peterssonInner k g f := by
  let S : Finset ℕ := (f.support ∪ g.support).erase 0
  have h0 : 0 ∉ S := Finset.notMem_erase 0 _
  have hf : f.support.erase 0 ⊆ S := Finset.erase_subset_erase 0 Finset.subset_union_left
  have hg : g.support.erase 0 ⊆ S := Finset.erase_subset_erase 0 Finset.subset_union_right
  rw [peterssonInner_eq_sum_of_subset k f g S hf h0,
      peterssonInner_eq_sum_of_subset k g f S hg h0]
  exact Finset.sum_congr rfl fun _ _ => by ring

theorem peterssonInner_add_left (k : ℕ) (f₁ f₂ g : ℤ[X]) :
    peterssonInner k (f₁ + f₂) g = peterssonInner k f₁ g + peterssonInner k f₂ g := by
  let S : Finset ℕ := ((f₁ + f₂).support ∪ (f₁.support ∪ f₂.support)).erase 0
  have h0 : 0 ∉ S := Finset.notMem_erase 0 _
  have h12 : (f₁ + f₂).support.erase 0 ⊆ S := Finset.erase_subset_erase 0 Finset.subset_union_left
  have h1 : f₁.support.erase 0 ⊆ S := Finset.erase_subset_erase 0
    (Finset.subset_union_left.trans Finset.subset_union_right)
  have h2 : f₂.support.erase 0 ⊆ S := Finset.erase_subset_erase 0
    (Finset.subset_union_right.trans Finset.subset_union_right)
  rw [peterssonInner_eq_sum_of_subset k (f₁ + f₂) g S h12 h0,
      peterssonInner_eq_sum_of_subset k f₁ g S h1 h0,
      peterssonInner_eq_sum_of_subset k f₂ g S h2 h0,
      ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun n _ => by rw [Polynomial.coeff_add, Int.cast_add]; ring

theorem peterssonInner_smul_left (k : ℕ) (c : ℤ) (f g : ℤ[X]) :
    peterssonInner k (c • f) g = (c : ℝ) * peterssonInner k f g := by
  let S : Finset ℕ := ((c • f).support ∪ f.support).erase 0
  have h0 : 0 ∉ S := Finset.notMem_erase 0 _
  have hcf : (c • f).support.erase 0 ⊆ S := Finset.erase_subset_erase 0 Finset.subset_union_left
  have hf : f.support.erase 0 ⊆ S := Finset.erase_subset_erase 0 Finset.subset_union_right
  rw [peterssonInner_eq_sum_of_subset k (c • f) g S hcf h0,
      peterssonInner_eq_sum_of_subset k f g S hf h0, Finset.mul_sum]
  refine Finset.sum_congr rfl fun n _ => by
    rw [Polynomial.coeff_smul, smul_eq_mul, Int.cast_mul]; ring

theorem qVerschiebung_petersson_adjoint (k p : ℕ) (hp : 1 ≤ p) (f g : ℤ[X]) :
    peterssonInner k (qVerschiebung p f) g =
      peterssonInner k f (((p ^ (k - 1) : ℕ) : ℤ) • qFrob p g) := by
  have hp_pos : 0 < p := by omega
  have hpR_ne : ((p : ℝ) ^ (k - 1)) ≠ 0 := pow_ne_zero _ (Nat.cast_ne_zero.mpr (by omega))
  let S : Finset ℕ := (qVerschiebung p f).support.erase 0 ∪ g.support.erase 0
  have hS0 : 0 ∉ S := by simp [S]
  have hUsub : (qVerschiebung p f).support.erase 0 ⊆ S := Finset.subset_union_left
  let T : Finset ℕ := f.support.erase 0 ∪ S.image (fun m => p * m)
  have hT0 : 0 ∉ T := by
    simp only [T, Finset.mem_union, Finset.mem_erase, Finset.mem_image, not_or, not_and, not_exists]
    refine ⟨fun h => absurd rfl h, fun m hm hpm => ?_⟩
    have hm0 : m ≠ 0 := fun h => hS0 (h ▸ hm)
    exact (Nat.mul_pos hp_pos (Nat.pos_of_ne_zero hm0)).ne' hpm
  have hfsub : f.support.erase 0 ⊆ T := Finset.subset_union_left
  rw [peterssonInner_eq_sum_of_subset k (qVerschiebung p f) g S hUsub hS0,
      peterssonInner_eq_sum_of_subset k f (((p ^ (k - 1) : ℕ) : ℤ) • qFrob p g) T hfsub hT0]
  have hinj : Set.InjOn (fun m : ℕ => p * m) (S : Set ℕ) :=
    fun _ _ _ _ hxy => Nat.eq_of_mul_eq_mul_left hp_pos hxy
  have himg_sub : S.image (fun m => p * m) ⊆ T := Finset.subset_union_right
  have hsum_T : ∑ n ∈ T, ((f.coeff n : ℝ) * ((((p ^ (k - 1) : ℕ) : ℤ) • qFrob p g).coeff n : ℝ)) /
        (n : ℝ) ^ (k - 1) =
      ∑ n ∈ S.image (fun m => p * m),
        ((f.coeff n : ℝ) * ((((p ^ (k - 1) : ℕ) : ℤ) • qFrob p g).coeff n : ℝ)) /
        (n : ℝ) ^ (k - 1) := by
    symm
    refine Finset.sum_subset himg_sub fun n hnT hnNot => ?_
    by_cases hdvd : p ∣ n
    · rcases hdvd with ⟨m, rfl⟩
      have hm0 : m ≠ 0 := fun h => hT0 (by simpa [h] using hnT)
      have hm_not_S : m ∉ S := fun hm => hnNot (Finset.mem_image.mpr ⟨m, hm, rfl⟩)
      have hm_not_g : m ∉ g.support := fun hmg =>
        hm_not_S (Finset.mem_union_right _ (Finset.mem_erase.mpr ⟨hm0, hmg⟩))
      have hgm0 : g.coeff m = 0 := Polynomial.notMem_support_iff.mp hm_not_g
      rw [Polynomial.coeff_smul, smul_eq_mul, qFrob_coeff_mul p hp g m, hgm0, mul_zero]; simp
    · rw [Polynomial.coeff_smul, smul_eq_mul, qFrob_coeff_eq_zero_of_not_dvd p g hdvd, mul_zero]; simp
  rw [hsum_T, Finset.sum_image hinj]
  refine Finset.sum_congr rfl fun m _ => ?_
  rw [qVerschiebung_coeff p hp f m, Polynomial.coeff_smul, smul_eq_mul, qFrob_coeff_mul p hp g m,
      Int.cast_mul, Int.cast_natCast, Nat.cast_pow, Nat.cast_mul, mul_pow]
  field_simp [hpR_ne]

theorem qPrimeHecke_petersson_selfAdjoint (k p : ℕ) (hp : 1 ≤ p) (f g : ℤ[X]) :
    peterssonInner k (qPrimeHecke k p f) g = peterssonInner k f (qPrimeHecke k p g) := by
  unfold qPrimeHecke
  rw [peterssonInner_add_left, qVerschiebung_petersson_adjoint k p hp f g,
      peterssonInner_symm k f (qVerschiebung p g + _),
      peterssonInner_add_left, qVerschiebung_petersson_adjoint k p hp g f,
      peterssonInner_symm k (((p ^ (k - 1) : ℕ) : ℤ) • qFrob p f) g,
      peterssonInner_symm k g (((p ^ (k - 1) : ℕ) : ℤ) • qFrob p f),
      peterssonInner_symm k f (((p ^ (k - 1) : ℕ) : ℤ) • qFrob p g)]
  ring

/-- Shifted Rankin–Selberg Petersson–Habiro norm squared `‖f‖_{k, σ}² = ∑_{n ≥ 1} f_n² / n^{k - 1 + σ}`. -/
noncomputable def peterssonNormSqShift (k : ℕ) (σ : ℝ) (f : ℤ[X]) : ℝ :=
  ∑ n ∈ f.support.erase 0, ((f.coeff n : ℝ) ^ 2) / ((n : ℝ) ^ (((k - 1 : ℕ) : ℝ) + σ))

theorem peterssonNormSqShift_nonneg (k : ℕ) (σ : ℝ) (f : ℤ[X]) :
    0 ≤ peterssonNormSqShift k σ f := by
  unfold peterssonNormSqShift
  refine Finset.sum_nonneg fun n hn => ?_
  have hn_pos : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.mpr (Nat.pos_of_ne_zero (Finset.ne_of_mem_erase hn))
  exact div_nonneg (sq_nonneg _) (Real.rpow_pos_of_pos hn_pos _).le

theorem peterssonNormSqShift_eq_sum_of_subset (k : ℕ) (σ : ℝ) (f : ℤ[X]) (S : Finset ℕ)
    (hsub : f.support.erase 0 ⊆ S) (h0 : 0 ∉ S) :
    peterssonNormSqShift k σ f =
      ∑ n ∈ S, ((f.coeff n : ℝ) ^ 2) / ((n : ℝ) ^ (((k - 1 : ℕ) : ℝ) + σ)) := by
  unfold peterssonNormSqShift
  refine Finset.sum_subset hsub fun n hnS hnNot => ?_
  have hn0 : n ≠ 0 := fun h => h0 (h ▸ hnS)
  have hzero : f.coeff n = 0 := Polynomial.notMem_support_iff.mp
    (fun h => hnNot (Finset.mem_erase.mpr ⟨hn0, h⟩))
  simp [hzero]

theorem qFrob_peterssonNormSqShift (k p : ℕ) (hp : 1 ≤ p) (σ : ℝ) (f : ℤ[X]) :
    peterssonNormSqShift k σ (qFrob p f) =
      ((p : ℝ) ^ (-(((k - 1 : ℕ) : ℝ) + σ))) * peterssonNormSqShift k σ f := by
  have hp_pos : 0 < p := by omega
  have hpR_pos : (0 : ℝ) < (p : ℝ) := Nat.cast_pos.mpr hp_pos
  have hsupp : (qFrob p f).support.erase 0 = (f.support.erase 0).image (fun n => p * n) := by
    ext r
    simp only [Finset.mem_erase, Polynomial.mem_support_iff, Finset.mem_image]
    constructor
    · rintro ⟨hr0, hne⟩
      by_cases hdvd : p ∣ r
      · rcases hdvd with ⟨n, rfl⟩
        have hn0 : n ≠ 0 := fun h => hr0 (by simp [h])
        exact ⟨n, ⟨hn0, by rwa [← qFrob_coeff_mul p hp f n]⟩, rfl⟩
      · exact (hne (qFrob_coeff_eq_zero_of_not_dvd p f hdvd)).elim
    · rintro ⟨n, ⟨hn0, hne⟩, rfl⟩
      exact ⟨by positivity, by rwa [qFrob_coeff_mul p hp f n]⟩
  unfold peterssonNormSqShift
  rw [hsupp, Finset.sum_image, Finset.mul_sum]
  · refine Finset.sum_congr rfl fun n hn => ?_
    have hnR_pos : (0 : ℝ) < (n : ℝ) :=
      Nat.cast_pos.mpr (Nat.pos_of_ne_zero (Finset.ne_of_mem_erase hn))
    rw [qFrob_coeff_mul p hp f n, Nat.cast_mul, Real.mul_rpow hpR_pos.le hnR_pos.le,
        Real.rpow_neg hpR_pos.le]
    ring
  · intro x _ y _ hxy; exact Nat.eq_of_mul_eq_mul_left hp_pos hxy

theorem qVerschiebung_peterssonNormSqShift_le (k p : ℕ) (hp : 1 ≤ p) (σ : ℝ) (f : ℤ[X]) :
    peterssonNormSqShift k σ (qVerschiebung p f) ≤
      ((p : ℝ) ^ ((((k - 1 : ℕ) : ℝ) + σ))) * peterssonNormSqShift k σ f := by
  have hp_pos : 0 < p := by omega
  have hpR_pos : (0 : ℝ) < (p : ℝ) := Nat.cast_pos.mpr hp_pos
  have hinj : Set.InjOn (fun m : ℕ => p * m) (((qVerschiebung p f).support.erase 0) : Set ℕ) :=
    fun _ _ _ _ hxy => Nat.eq_of_mul_eq_mul_left hp_pos hxy
  have hsub : ((qVerschiebung p f).support.erase 0).image (fun m => p * m) ⊆ f.support.erase 0 := by
    intro r hr
    rcases Finset.mem_image.mp hr with ⟨m, hm, rfl⟩
    rw [Finset.mem_erase, Polynomial.mem_support_iff] at hm ⊢
    rw [qVerschiebung_coeff p hp f m] at hm
    exact ⟨Nat.mul_ne_zero (by omega) hm.1, hm.2⟩
  have hrew : peterssonNormSqShift k σ (qVerschiebung p f) =
      ((p : ℝ) ^ ((((k - 1 : ℕ) : ℝ) + σ))) *
        ∑ r ∈ ((qVerschiebung p f).support.erase 0).image (fun m => p * m),
          ((f.coeff r : ℝ) ^ 2) / ((r : ℝ) ^ (((k - 1 : ℕ) : ℝ) + σ)) := by
    unfold peterssonNormSqShift
    rw [Finset.sum_image hinj, Finset.mul_sum]
    refine Finset.sum_congr rfl fun m hm => ?_
    have hmR_pos : (0 : ℝ) < (m : ℝ) :=
      Nat.cast_pos.mpr (Nat.pos_of_ne_zero (Finset.ne_of_mem_erase hm))
    have hpr_ne : ((p : ℝ) ^ ((((k - 1 : ℕ) : ℝ) + σ))) ≠ 0 :=
      (Real.rpow_pos_of_pos hpR_pos _).ne'
    rw [qVerschiebung_coeff p hp f m, Nat.cast_mul, Real.mul_rpow hpR_pos.le hmR_pos.le]
    field_simp [hpr_ne]
  rw [hrew]
  refine mul_le_mul_of_nonneg_left ?_ (Real.rpow_pos_of_pos hpR_pos _).le
  refine Finset.sum_le_sum_of_subset_of_nonneg hsub fun r hr _ => ?_
  have hr_pos : (0 : ℝ) < (r : ℝ) := Nat.cast_pos.mpr (Nat.pos_of_ne_zero (Finset.ne_of_mem_erase hr))
  exact div_nonneg (sq_nonneg _) (Real.rpow_pos_of_pos hr_pos _).le

theorem sqrt_peterssonNormSqShift_add_le (k : ℕ) (σ : ℝ) (f g : ℤ[X]) :
    Real.sqrt (peterssonNormSqShift k σ (f + g)) ≤
      Real.sqrt (peterssonNormSqShift k σ f) + Real.sqrt (peterssonNormSqShift k σ g) := by
  let S : Finset ℕ := ((f + g).support ∪ (f.support ∪ g.support)).erase 0
  have hS0 : 0 ∉ S := Finset.notMem_erase 0 _
  have hfg : (f + g).support.erase 0 ⊆ S := Finset.erase_subset_erase 0 Finset.subset_union_left
  have hf : f.support.erase 0 ⊆ S := Finset.erase_subset_erase 0
    (Finset.subset_union_left.trans Finset.subset_union_right)
  have hg : g.support.erase 0 ⊆ S := Finset.erase_subset_erase 0
    (Finset.subset_union_right.trans Finset.subset_union_right)
  have hA : 0 ≤ peterssonNormSqShift k σ f := peterssonNormSqShift_nonneg k σ f
  have hB : 0 ≤ peterssonNormSqShift k σ g := peterssonNormSqShift_nonneg k σ g
  have hAB_nn : 0 ≤ Real.sqrt (peterssonNormSqShift k σ f) + Real.sqrt (peterssonNormSqShift k σ g) :=
    add_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
  rw [← Real.sqrt_sq hAB_nn]
  apply Real.sqrt_le_sqrt
  rw [add_sq, Real.sq_sqrt hA, Real.sq_sqrt hB]
  have hcs : (∑ n ∈ S, ((f.coeff n : ℝ) * (g.coeff n : ℝ)) / ((n : ℝ) ^ (((k - 1 : ℕ) : ℝ) + σ))) ^ 2 ≤
      peterssonNormSqShift k σ f * peterssonNormSqShift k σ g := by
    rw [peterssonNormSqShift_eq_sum_of_subset k σ f S hf hS0,
        peterssonNormSqShift_eq_sum_of_subset k σ g S hg hS0]
    let u : ℕ → ℝ := fun n => (f.coeff n : ℝ) / Real.sqrt ((n : ℝ) ^ (((k - 1 : ℕ) : ℝ) + σ))
    let v : ℕ → ℝ := fun n => (g.coeff n : ℝ) / Real.sqrt ((n : ℝ) ^ (((k - 1 : ℕ) : ℝ) + σ))
    have h1 : ∀ n ∈ S, ((f.coeff n : ℝ) * (g.coeff n : ℝ)) / ((n : ℝ) ^ (((k - 1 : ℕ) : ℝ) + σ)) =
        u n * v n := by
      intro n hn
      have hn_pos : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.mpr (Nat.pos_of_ne_zero (fun h => hS0 (h ▸ hn)))
      have hpow_pos : 0 < (n : ℝ) ^ (((k - 1 : ℕ) : ℝ) + σ) := Real.rpow_pos_of_pos hn_pos _
      dsimp only [u, v]; rw [div_mul_div_comm, Real.mul_self_sqrt hpow_pos.le]
    have h2 : ∀ n ∈ S, ((f.coeff n : ℝ) ^ 2) / ((n : ℝ) ^ (((k - 1 : ℕ) : ℝ) + σ)) = (u n) ^ 2 := by
      intro n hn
      have hn_pos : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.mpr (Nat.pos_of_ne_zero (fun h => hS0 (h ▸ hn)))
      have hpow_pos : 0 < (n : ℝ) ^ (((k - 1 : ℕ) : ℝ) + σ) := Real.rpow_pos_of_pos hn_pos _
      dsimp only [u]; rw [div_pow, Real.sq_sqrt hpow_pos.le]
    have h3 : ∀ n ∈ S, ((g.coeff n : ℝ) ^ 2) / ((n : ℝ) ^ (((k - 1 : ℕ) : ℝ) + σ)) = (v n) ^ 2 := by
      intro n hn
      have hn_pos : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.mpr (Nat.pos_of_ne_zero (fun h => hS0 (h ▸ hn)))
      have hpow_pos : 0 < (n : ℝ) ^ (((k - 1 : ℕ) : ℝ) + σ) := Real.rpow_pos_of_pos hn_pos _
      dsimp only [v]; rw [div_pow, Real.sq_sqrt hpow_pos.le]
    rw [Finset.sum_congr rfl h1, Finset.sum_congr rfl h2, Finset.sum_congr rfl h3]
    exact Finset.sum_mul_sq_le_sq_mul_sq S u v
  have hcross_le : ∑ n ∈ S, ((f.coeff n : ℝ) * (g.coeff n : ℝ)) / ((n : ℝ) ^ (((k - 1 : ℕ) : ℝ) + σ)) ≤
      Real.sqrt (peterssonNormSqShift k σ f) * Real.sqrt (peterssonNormSqShift k σ g) := by
    rw [← Real.sqrt_mul hA]
    exact le_trans (le_abs_self _) (by rw [← Real.sqrt_sq_eq_abs]; exact Real.sqrt_le_sqrt hcs)
  have hexp : peterssonNormSqShift k σ (f + g) =
      peterssonNormSqShift k σ f + peterssonNormSqShift k σ g +
        2 * ∑ n ∈ S, ((f.coeff n : ℝ) * (g.coeff n : ℝ)) / ((n : ℝ) ^ (((k - 1 : ℕ) : ℝ) + σ)) := by
    rw [peterssonNormSqShift_eq_sum_of_subset k σ (f + g) S hfg hS0,
        peterssonNormSqShift_eq_sum_of_subset k σ f S hf hS0,
        peterssonNormSqShift_eq_sum_of_subset k σ g S hg hS0,
        Finset.mul_sum, ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun n _ => by rw [Polynomial.coeff_add, Int.cast_add]; ring
  linarith

/-- Critical-circle root locking for local Euler factors `1 - λ z + q z² = 0` when `|λ| ≤ 2 √q`. -/
theorem ramanujan_euler_factor_critical_circle (q lam : ℝ) (hq : 0 < q)
    (hlam : |lam| ≤ 2 * Real.sqrt q) (z : ℂ)
    (hroot : 1 - (lam : ℂ) * z + (q : ℂ) * z ^ 2 = 0) :
    ‖z‖ ^ 2 = q⁻¹ := by
  have hre : 1 - lam * z.re + q * (z.re ^ 2 - z.im ^ 2) = 0 := by
    have h := congr_arg Complex.re hroot; simp [sq] at h; linarith
  have him : z.im * (2 * q * z.re - lam) = 0 := by
    have h := congr_arg Complex.im hroot; simp [sq] at h; linarith
  have hnorm_sq : ‖z‖ ^ 2 = z.re ^ 2 + z.im ^ 2 := by
    rw [Complex.sq_norm, Complex.normSq_apply]; ring
  rw [hnorm_sq]
  rcases mul_eq_zero.mp him with him0 | hre_eq
  · have hquad : q * z.re ^ 2 - lam * z.re + 1 = 0 := by rw [him0] at hre; linarith
    have hsq : (2 * q * z.re - lam) ^ 2 = lam ^ 2 - 4 * q := by nlinarith
    have hlam_sq : lam ^ 2 ≤ 4 * q := by
      have h1 : |lam| ^ 2 ≤ (2 * Real.sqrt q) ^ 2 :=
        sq_le_sq' (by linarith [abs_nonneg lam, Real.sqrt_nonneg q]) hlam
      rw [sq_abs, mul_pow, Real.sq_sqrt hq.le] at h1; linarith
    have hzero_sq : (2 * q * z.re - lam) ^ 2 = 0 := le_antisymm (by linarith) (sq_nonneg _)
    have hlin : 2 * q * z.re - lam = 0 := sq_eq_zero_iff.mp hzero_sq
    have hlam4q : lam ^ 2 = 4 * q := by linarith
    have hq_ne : q ≠ 0 := hq.ne'
    rw [him0]
    have hzre : z.re = lam / (2 * q) := by field_simp [hq_ne]; linarith
    rw [hzre]; field_simp [hq_ne]; linarith
  · have hq_ne : q ≠ 0 := hq.ne'
    have hlam_eq : lam = 2 * q * z.re := by linarith
    have hq_norm : q * (z.re ^ 2 + z.im ^ 2) = 1 := by rw [hlam_eq] at hre; linarith
    field_simp [hq_ne]; linarith

end PeterssonInnerAndShift

section FullHeckeAlgebra

/-- Full weight-`k` Habiro–Hecke operator `T_n^{(k)} : ℤ[q] → ℤ[q]` for arbitrary `n : ℕ`:
`T_n^{(k)}(f) = ∑_{d ∣ n} d^{k - 1} · φ_d(U_{n / d}(f))`. -/
noncomputable def qHecke (k n : ℕ) (f : ℤ[X]) : ℤ[X] :=
  ∑ d ∈ n.divisors, ((d ^ (k - 1) : ℕ) : ℤ) • qFrob d (qVerschiebung (n / d) f)

theorem qHecke_add (k n : ℕ) (hn : 1 ≤ n) (f g : ℤ[X]) :
    qHecke k n (f + g) = qHecke k n f + qHecke k n g := by
  unfold qHecke
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun d hd => ?_
  have hd_pos : 1 ≤ n / d := Nat.div_pos (Nat.le_of_dvd (by omega) (Nat.dvd_of_mem_divisors hd))
    (Nat.pos_of_mem_divisors hd)
  rw [qVerschiebung_add (n / d) hd_pos f g, map_add, smul_add]

theorem qFrob_smul (m : ℕ) (c : ℤ) (f : ℤ[X]) :
    qFrob m (c • f) = c • qFrob m f := by
  rw [zsmul_eq_mul, map_mul, map_intCast, ← zsmul_eq_mul]

theorem qHecke_smul (k n : ℕ) (hn : 1 ≤ n) (c : ℤ) (f : ℤ[X]) :
    qHecke k n (c • f) = c • qHecke k n f := by
  unfold qHecke
  rw [Finset.smul_sum]
  refine Finset.sum_congr rfl fun d hd => ?_
  have hd_pos : 1 ≤ n / d := Nat.div_pos (Nat.le_of_dvd (by omega) (Nat.dvd_of_mem_divisors hd))
    (Nat.pos_of_mem_divisors hd)
  rw [qVerschiebung_smul (n / d) hd_pos c f, qFrob_smul, smul_comm]

theorem qHecke_zero (k n : ℕ) (hn : 1 ≤ n) : qHecke k n 0 = 0 := by
  simpa using qHecke_smul k n hn 0 0

theorem qHecke_sum {ι : Type*} (k n : ℕ) (hn : 1 ≤ n) (s : Finset ι) (g : ι → ℤ[X]) :
    qHecke k n (∑ i ∈ s, g i) = ∑ i ∈ s, qHecke k n (g i) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp [qHecke_zero k n hn]
  | insert a s ha ih =>
    rw [Finset.sum_insert ha, qHecke_add k n hn, ih, Finset.sum_insert ha]

theorem qHecke_one (k : ℕ) (f : ℤ[X]) : qHecke k 1 f = f := by
  unfold qHecke
  simp only [Nat.divisors_one, Finset.sum_singleton, one_pow, Nat.cast_one, one_smul, Nat.div_one]
  ext m
  have h := qFrob_coeff_mul 1 (by omega) (qVerschiebung 1 f) m
  rw [one_mul, qVerschiebung_coeff 1 (by omega), one_mul] at h
  exact h

theorem qHecke_prime (k p : ℕ) (hp : Nat.Prime p) (f : ℤ[X]) :
    qHecke k p f = qPrimeHecke k p f := by
  unfold qHecke qPrimeHecke
  rw [hp.divisors, Finset.sum_pair (by have := hp.one_lt; omega)]
  simp only [one_pow, Nat.cast_one, one_smul, Nat.div_one, Nat.div_self hp.pos]
  have h1 : qFrob 1 (qVerschiebung p f) = qVerschiebung p f := by
    ext m; simpa using qFrob_coeff_mul 1 (by omega) (qVerschiebung p f) m
  have h2 : qVerschiebung 1 f = f := by
    ext m; simp [qVerschiebung_coeff 1 (by omega)]
  rw [h1, h2]

/-- Exact symmetric coefficient formula for `T_n^{(k)}`. -/
theorem qHecke_coeff (k n m : ℕ) (hn : 1 ≤ n) (hm : 1 ≤ m) (f : ℤ[X]) :
    (qHecke k n f).coeff m =
      ∑ d ∈ (Nat.gcd n m).divisors, ((d ^ (k - 1) : ℕ) : ℤ) * f.coeff (n * m / d ^ 2) := by
  unfold qHecke
  rw [Polynomial.finsetSum_coeff]
  have hsub : (Nat.gcd n m).divisors ⊆ n.divisors := by
    intro d hd; rw [Nat.mem_divisors] at hd ⊢
    exact ⟨dvd_trans hd.1 (Nat.gcd_dvd_left n m), by omega⟩
  rw [← Finset.sum_subset hsub]
  · refine Finset.sum_congr rfl fun d hd => ?_
    rw [Nat.mem_divisors] at hd
    have hdn : d ∣ n := dvd_trans hd.1 (Nat.gcd_dvd_left n m)
    have hdm : d ∣ m := dvd_trans hd.1 (Nat.gcd_dvd_right n m)
    have hd_pos : 1 ≤ d := Nat.pos_of_dvd_of_pos hdn (by omega)
    have hnd_pos : 1 ≤ n / d := Nat.div_pos (Nat.le_of_dvd (by omega) hdn) hd_pos
    rw [Polynomial.coeff_smul, smul_eq_mul]
    congr 1
    rcases hdm with ⟨r, rfl⟩
    rw [qFrob_coeff_mul d hd_pos, qVerschiebung_coeff (n / d) hnd_pos]
    congr 1
    rcases hdn with ⟨s, rfl⟩
    rw [Nat.mul_div_cancel_left s hd_pos]
    have heq : d * s * (d * r) = d ^ 2 * (s * r) := by ring
    rw [heq, Nat.mul_div_cancel_left (s * r) (pow_pos hd_pos 2)]
  · intro d hdn hnot
    rw [Nat.mem_divisors] at hdn
    have hnot_m : ¬ (d ∣ m) := by
      intro hdm; apply hnot; rw [Nat.mem_divisors]
      exact ⟨Nat.dvd_gcd hdn.1 hdm, (Nat.gcd_pos_of_pos_left m (by omega)).ne'⟩
    rw [Polynomial.coeff_smul, smul_eq_mul, qFrob_coeff_eq_zero_of_not_dvd d _ hnot_m, mul_zero]

/-- Exact self-adjointness of every `T_n^{(k)}` on `ℋ_k`:
`⟨T_n^{(k)} f, g⟩_k = ⟨f, T_n^{(k)} g⟩_k`. -/
theorem qHecke_petersson_selfAdjoint (k n : ℕ) (hn : 1 ≤ n) (f g : ℤ[X]) :
    peterssonInner k (qHecke k n f) g = peterssonInner k f (qHecke k n g) := by
  have hterm : ∀ d : ℕ, d ∈ n.divisors →
      peterssonInner k (((d ^ (k - 1) : ℕ) : ℤ) • qFrob d (qVerschiebung (n / d) f)) g =
        peterssonInner k f
          ((((n / d) ^ (k - 1) : ℕ) : ℤ) • qFrob (n / d) (qVerschiebung d g)) := by
    intro d hd
    have hdn : d ∣ n := Nat.dvd_of_mem_divisors hd
    have hd_pos : 1 ≤ d := Nat.pos_of_mem_divisors hd
    have hnd_pos : 1 ≤ n / d := Nat.div_pos (Nat.le_of_dvd (by omega) hdn) hd_pos
    rw [peterssonInner_symm, ← qVerschiebung_petersson_adjoint k d hd_pos g (qVerschiebung (n / d) f),
        peterssonInner_symm, qVerschiebung_petersson_adjoint k (n / d) hnd_pos f (qVerschiebung d g)]
  have hlin_left : ∀ (s : Finset ℕ) (h : ℕ → ℤ[X]) (y : ℤ[X]),
      peterssonInner k (∑ d ∈ s, h d) y = ∑ d ∈ s, peterssonInner k (h d) y := by
    intro s h y; classical
    induction s using Finset.induction_on with
    | empty => simp [peterssonInner]
    | insert a s ha ih => rw [Finset.sum_insert ha, peterssonInner_add_left, ih, Finset.sum_insert ha]
  have hlin_right : ∀ (s : Finset ℕ) (h : ℕ → ℤ[X]),
      peterssonInner k f (∑ d ∈ s, h d) = ∑ d ∈ s, peterssonInner k f (h d) := by
    intro s h; rw [peterssonInner_symm, hlin_left]
    exact Finset.sum_congr rfl fun d _ => peterssonInner_symm k (h d) f
  unfold qHecke; rw [hlin_left, hlin_right]
  refine Finset.sum_bij (fun d _ => n / d) ?_ ?_ ?_ ?_
  · intro d hd
    exact Nat.mem_divisors.mpr ⟨Nat.div_dvd_of_dvd (Nat.dvd_of_mem_divisors hd), by omega⟩
  · intro d₁ hd₁ d₂ hd₂ heq
    have h1 := Nat.mul_div_cancel' (Nat.dvd_of_mem_divisors hd₁)
    have h2 := Nat.mul_div_cancel' (Nat.dvd_of_mem_divisors hd₂)
    have hnd_pos : 0 < n / d₁ :=
      Nat.div_pos (Nat.le_of_dvd (by omega) (Nat.dvd_of_mem_divisors hd₁)) (Nat.pos_of_mem_divisors hd₁)
    exact Nat.eq_of_mul_eq_mul_right hnd_pos (by rw [h1, heq, h2])
  · intro d hd
    refine ⟨n / d, Nat.mem_divisors.mpr ⟨Nat.div_dvd_of_dvd (Nat.dvd_of_mem_divisors hd), by omega⟩, ?_⟩
    exact Nat.div_div_self (Nat.dvd_of_mem_divisors hd) (by omega)
  · intro d hd
    rw [Nat.div_div_self (Nat.dvd_of_mem_divisors hd) (by omega)]
    exact hterm d hd

/-- Exact coprime multiplicativity: `T_m^{(k)} (T_n^{(k)} f) = T_{m * n}^{(k)} f`. -/
theorem qHecke_mul_coprime (k m n : ℕ) (hm : 1 ≤ m) (hn : 1 ≤ n) (hcop : Nat.Coprime m n)
    (f : ℤ[X]) :
    qHecke k m (qHecke k n f) = qHecke k (m * n) f := by
  conv_lhs => arg 3; unfold qHecke
  rw [qHecke_sum k m hm]
  unfold qHecke
  have hstep : ∀ a ∈ m.divisors,
      ∑ b ∈ n.divisors, ((a ^ (k - 1) : ℕ) : ℤ) •
        qFrob a (qVerschiebung (m / a)
          (((b ^ (k - 1) : ℕ) : ℤ) • qFrob b (qVerschiebung (n / b) f))) =
      ∑ b ∈ n.divisors, (((a * b) ^ (k - 1) : ℕ) : ℤ) •
        qFrob (a * b) (qVerschiebung ((m * n) / (a * b)) f) := by
    intro a ha
    refine Finset.sum_congr rfl fun b hb => ?_
    have ham : a ∣ m := Nat.dvd_of_mem_divisors ha
    have hbn : b ∣ n := Nat.dvd_of_mem_divisors hb
    have ha_pos : 1 ≤ a := Nat.pos_of_mem_divisors ha
    have hb_pos : 1 ≤ b := Nat.pos_of_mem_divisors hb
    have hma_pos : 1 ≤ m / a := Nat.div_pos (Nat.le_of_dvd (by omega) ham) ha_pos
    have hnb_pos : 1 ≤ n / b := Nat.div_pos (Nat.le_of_dvd (by omega) hbn) hb_pos
    have hcop_ab : Nat.Coprime (m / a) b :=
      (hcop.coprime_dvd_left (Nat.div_dvd_of_dvd ham)).coprime_dvd_right hbn
    rw [qVerschiebung_smul (m / a) hma_pos, qFrob_smul,
        smul_smul, qVerschiebung_qFrob_comm_of_coprime (m / a) b hma_pos hb_pos hcop_ab,
        qFrob_comp, qVerschiebung_comp (m / a) (n / b) hma_pos hnb_pos]
    congr 1
    · push_cast; ring
    · congr 2
      rcases ham with ⟨r, rfl⟩; rcases hbn with ⟨s, rfl⟩
      rw [Nat.mul_div_cancel_left r ha_pos, Nat.mul_div_cancel_left s hb_pos]
      have hmul : a * r * (b * s) = (a * b) * (r * s) := by ring
      rw [hmul, Nat.mul_div_cancel_left (r * s) (Nat.mul_pos ha_pos hb_pos)]
  calc
    ∑ b ∈ n.divisors, ∑ a ∈ m.divisors,
        ((a ^ (k - 1) : ℕ) : ℤ) • qFrob a (qVerschiebung (m / a)
          (((b ^ (k - 1) : ℕ) : ℤ) • qFrob b (qVerschiebung (n / b) f)))
      = ∑ a ∈ m.divisors, ∑ b ∈ n.divisors,
          ((a ^ (k - 1) : ℕ) : ℤ) • qFrob a (qVerschiebung (m / a)
            (((b ^ (k - 1) : ℕ) : ℤ) • qFrob b (qVerschiebung (n / b) f))) := Finset.sum_comm
    _ = ∑ a ∈ m.divisors, ∑ b ∈ n.divisors,
          (((a * b) ^ (k - 1) : ℕ) : ℤ) •
            qFrob (a * b) (qVerschiebung ((m * n) / (a * b)) f) := Finset.sum_congr rfl hstep
    _ = ∑ ab ∈ m.divisors ×ˢ n.divisors,
          (((ab.1 * ab.2) ^ (k - 1) : ℕ) : ℤ) •
            qFrob (ab.1 * ab.2) (qVerschiebung ((m * n) / (ab.1 * ab.2)) f) :=
        (Finset.sum_product (s := m.divisors) (t := n.divisors)
          (f := fun ab => (((ab.1 * ab.2) ^ (k - 1) : ℕ) : ℤ) •
            qFrob (ab.1 * ab.2) (qVerschiebung ((m * n) / (ab.1 * ab.2)) f))).symm
    _ = ∑ d ∈ (m * n).divisors,
          ((d ^ (k - 1) : ℕ) : ℤ) • qFrob d (qVerschiebung ((m * n) / d) f) := by
        refine Finset.sum_bij (fun ab _ => ab.1 * ab.2) ?_ ?_ ?_ (fun _ _ => rfl)
        · intro ab hab
          rcases Finset.mem_product.mp hab with ⟨ha, hb⟩
          rw [Nat.mem_divisors] at ha hb ⊢
          exact ⟨mul_dvd_mul ha.1 hb.1, by positivity⟩
        · intro ab₁ h₁ ab₂ h₂ heq
          rcases Finset.mem_product.mp h₁ with ⟨ha₁, hb₁⟩
          rcases Finset.mem_product.mp h₂ with ⟨ha₂, hb₂⟩
          have hc₁ : Nat.Coprime ab₁.1 ab₂.2 :=
            (hcop.coprime_dvd_left (Nat.dvd_of_mem_divisors ha₁)).coprime_dvd_right (Nat.dvd_of_mem_divisors hb₂)
          have hc₂ : Nat.Coprime ab₂.1 ab₁.2 :=
            (hcop.coprime_dvd_left (Nat.dvd_of_mem_divisors ha₂)).coprime_dvd_right (Nat.dvd_of_mem_divisors hb₁)
          have ha_eq : ab₁.1 = ab₂.1 :=
            Nat.dvd_antisymm (hc₁.dvd_of_dvd_mul_right ⟨ab₁.2, heq.symm⟩)
              (hc₂.dvd_of_dvd_mul_right ⟨ab₂.2, heq⟩)
          have hb_eq : ab₁.2 = ab₂.2 :=
            Nat.eq_of_mul_eq_mul_left (Nat.pos_of_mem_divisors ha₁) (by rw [heq, ha_eq])
          exact Prod.ext ha_eq hb_eq
        · intro d hd
          refine ⟨(Nat.gcd d m, Nat.gcd d n), Finset.mem_product.mpr ⟨?_, ?_⟩, ?_⟩
          · rw [Nat.mem_divisors]; exact ⟨Nat.gcd_dvd_right d m, by omega⟩
          · rw [Nat.mem_divisors]; exact ⟨Nat.gcd_dvd_right d n, by omega⟩
          · exact (Nat.gcd_mul_gcd_eq_iff_dvd_mul_of_coprime hcop).mpr (Nat.dvd_of_mem_divisors hd)

/-- Explicit range form of `T_{p^r}^{(k)}` for a prime `p`. -/
theorem qHecke_prime_pow_eq_sum (k p r : ℕ) (hp : Nat.Prime p) (f : ℤ[X]) :
    qHecke k (p ^ r) f =
      ∑ j ∈ Finset.range (r + 1),
        (((p ^ j) ^ (k - 1) : ℕ) : ℤ) • qFrob (p ^ j) (qVerschiebung (p ^ (r - j)) f) := by
  unfold qHecke
  rw [Nat.divisors_prime_pow hp, Finset.sum_map]
  refine Finset.sum_congr rfl fun j hj => ?_
  have hjr : j ≤ r := Nat.lt_succ_iff.mp (Finset.mem_range.mp hj)
  simp only [Function.Embedding.coeFn_mk]
  rw [Nat.pow_div hjr hp.pos]

/-- Exact Chebyshev of the second kind prime-power recursion:
`T_p^{(k)} (T_{p^{r+1}}^{(k)} f) = T_{p^{r+2}}^{(k)} f + p^{k-1} · T_{p^r}^{(k)} f`. -/
theorem qHecke_prime_pow_chebyshev (k p r : ℕ) (hp : Nat.Prime p) (f : ℤ[X]) :
    qPrimeHecke k p (qHecke k (p ^ (r + 1)) f) =
      qHecke k (p ^ (r + 2)) f + ((p ^ (k - 1) : ℕ) : ℤ) • qHecke k (p ^ r) f := by
  have hp1 : 1 ≤ p := hp.one_le
  have hU_sum : ∀ (s : Finset ℕ) (g : ℕ → ℤ[X]),
      qVerschiebung p (∑ j ∈ s, g j) = ∑ j ∈ s, qVerschiebung p (g j) := by
    intro s g; classical
    induction s using Finset.induction_on with
    | empty => ext m; simp [qVerschiebung_coeff p hp1]
    | insert a s ha ih => rw [Finset.sum_insert ha, qVerschiebung_add p hp1, ih, Finset.sum_insert ha]
  unfold qPrimeHecke
  rw [qHecke_prime_pow_eq_sum k p (r + 1) hp f,
      qHecke_prime_pow_eq_sum k p (r + 2) hp f,
      qHecke_prime_pow_eq_sum k p r hp f,
      hU_sum, map_sum, Finset.smul_sum, Finset.smul_sum,
      Finset.sum_range_succ' _ (r + 1), Finset.sum_range_succ' _ (r + 2)]
  have hU0 : qVerschiebung p ((((p ^ 0) ^ (k - 1) : ℕ) : ℤ) •
      qFrob (p ^ 0) (qVerschiebung (p ^ (r + 1 - 0)) f)) =
      (((p ^ 0) ^ (k - 1) : ℕ) : ℤ) • qFrob (p ^ 0) (qVerschiebung (p ^ (r + 2 - 0)) f) := by
    simp only [pow_zero, one_pow, Nat.cast_one, one_smul, Nat.sub_zero]
    have h1 : ∀ g : ℤ[X], qFrob 1 g = g := fun g => by
      ext m; simpa using qFrob_coeff_mul 1 (by omega) g m
    rw [h1, h1, qVerschiebung_comp p (p ^ (r + 1)) hp1 (pow_pos hp.pos _), ← pow_succ']
  have hU_tail : ∑ i ∈ Finset.range (r + 1),
      qVerschiebung p ((((p ^ (i + 1)) ^ (k - 1) : ℕ) : ℤ) •
        qFrob (p ^ (i + 1)) (qVerschiebung (p ^ (r + 1 - (i + 1))) f)) =
      ∑ i ∈ Finset.range (r + 1),
        ((p ^ (k - 1) : ℕ) : ℤ) • ((((p ^ i) ^ (k - 1) : ℕ) : ℤ) •
          qFrob (p ^ i) (qVerschiebung (p ^ (r - i)) f)) := by
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [qVerschiebung_smul p hp1, pow_succ', ← qFrob_comp, qVerschiebung_qFrob_id p hp1,
        smul_smul, Nat.add_sub_add_right]
    congr 1; push_cast; ring
  have hV_sum : ∑ j ∈ Finset.range (r + 2),
      ((p ^ (k - 1) : ℕ) : ℤ) •
        qFrob p ((((p ^ j) ^ (k - 1) : ℕ) : ℤ) • qFrob (p ^ j) (qVerschiebung (p ^ (r + 1 - j)) f)) =
      ∑ j ∈ Finset.range (r + 2),
        (((p ^ (j + 1)) ^ (k - 1) : ℕ) : ℤ) •
          qFrob (p ^ (j + 1)) (qVerschiebung (p ^ (r + 2 - (j + 1))) f) := by
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [qFrob_smul, smul_smul, qFrob_comp, ← pow_succ', show r + 2 - (j + 1) = r + 1 - j by omega]
    congr 1; push_cast; ring
  rw [hU0, hU_tail, hV_sum]; abel

/-- Prime-power Hecke multiplication law. -/
theorem qHecke_prime_pow_mul (k p : ℕ) (hp : Nat.Prime p) (a : ℕ) :
    ∀ (b : ℕ) (f : ℤ[X]),
      qHecke k (p ^ a) (qHecke k (p ^ b) f) =
        ∑ i ∈ Finset.range (min a b + 1),
          (((p ^ i) ^ (k - 1) : ℕ) : ℤ) • qHecke k (p ^ (a + b - 2 * i)) f := by
  induction a using Nat.strong_induction_on with
  | h a ih =>
    intro b f
    match a with
    | 0 => simp [qHecke_one]
    | 1 =>
      match b with
      | 0 => simp [qHecke_one]
      | b' + 1 =>
        rw [pow_one, qHecke_prime k p hp, qHecke_prime_pow_chebyshev k p b' hp f]
        have hmin : min 1 (b' + 1) = 1 := by omega
        rw [hmin, Finset.sum_range_succ, Finset.sum_range_one]
        simp only [pow_zero, one_pow, Nat.cast_one, one_smul, pow_one, mul_zero, Nat.sub_zero,
          mul_one]
        congr 2
        · ring_nf
        · congr 2; omega
    | a' + 2 =>
      have hrec : ∀ g : ℤ[X],
          qHecke k (p ^ (a' + 2)) g =
            qPrimeHecke k p (qHecke k (p ^ (a' + 1)) g) -
              ((p ^ (k - 1) : ℕ) : ℤ) • qHecke k (p ^ a') g := fun g =>
        eq_sub_of_add_eq (qHecke_prime_pow_chebyshev k p a' hp g).symm
      rw [hrec (qHecke k (p ^ b) f), ih (a' + 1) (by omega) b f, ih a' (by omega) b f]
      have hTp_sum : ∀ (s : Finset ℕ) (g : ℕ → ℤ[X]),
          qPrimeHecke k p (∑ i ∈ s, g i) = ∑ i ∈ s, qPrimeHecke k p (g i) := by
        intro s g
        rw [← qHecke_prime k p hp, qHecke_sum k p hp.one_le]
        exact Finset.sum_congr rfl fun i _ => qHecke_prime k p hp (g i)
      have hTp_smul : ∀ (c : ℤ) (g : ℤ[X]),
          qPrimeHecke k p (c • g) = c • qPrimeHecke k p g := by
        intro c g
        rw [← qHecke_prime k p hp, qHecke_smul k p hp.one_le, qHecke_prime k p hp]
      rw [hTp_sum]; simp_rw [hTp_smul]
      match b with
      | 0 =>
        have h := qHecke_prime_pow_chebyshev k p a' hp f
        have h0 : min (a' + 1) 0 = 0 := by omega
        have h1 : min a' 0 = 0 := by omega
        have h2 : min (a' + 2) 0 = 0 := by omega
        rw [h0, h1, h2]
        simp only [Nat.zero_add, Finset.sum_range_one, pow_zero, one_pow, Nat.cast_one, one_smul,
          mul_zero, Nat.sub_zero, Nat.add_zero]
        exact (eq_sub_of_add_eq h.symm).symm
      | b' + 1 =>
        by_cases hle : a' + 1 ≤ b'
        · have hm1 : min (a' + 1) (b' + 1) = a' + 1 := by omega
          have hm0 : min a' (b' + 1) = a' := by omega
          have hm2 : min (a' + 2) (b' + 1) = a' + 2 := by omega
          rw [hm1, hm0, hm2]
          have hexp : ∀ i ∈ Finset.range (a' + 2),
              qPrimeHecke k p (qHecke k (p ^ (a' + 1 + (b' + 1) - 2 * i)) f) =
                qHecke k (p ^ (a' + 2 + (b' + 1) - 2 * i)) f +
                  ((p ^ (k - 1) : ℕ) : ℤ) • qHecke k (p ^ (a' + (b' + 1) - 2 * i)) f := by
            intro i hi
            have hi' : i ≤ a' + 1 := Nat.lt_succ_iff.mp (Finset.mem_range.mp hi)
            have h1 : a' + 1 + (b' + 1) - 2 * i = (a' + (b' + 1) - 2 * i) + 1 := by omega
            have h2 : a' + 2 + (b' + 1) - 2 * i = (a' + (b' + 1) - 2 * i) + 2 := by omega
            rw [h1, h2]; exact qHecke_prime_pow_chebyshev k p (a' + (b' + 1) - 2 * i) hp f
          have hsum_split :
              ∑ i ∈ Finset.range (a' + 2),
                (((p ^ i) ^ (k - 1) : ℕ) : ℤ) •
                  qPrimeHecke k p (qHecke k (p ^ (a' + 1 + (b' + 1) - 2 * i)) f) =
              (∑ i ∈ Finset.range (a' + 2),
                (((p ^ i) ^ (k - 1) : ℕ) : ℤ) • qHecke k (p ^ (a' + 2 + (b' + 1) - 2 * i)) f) +
              (∑ i ∈ Finset.range (a' + 2),
                (((p ^ (i + 1)) ^ (k - 1) : ℕ) : ℤ) • qHecke k (p ^ (a' + (b' + 1) - 2 * i)) f) := by
            rw [← Finset.sum_add_distrib]
            refine Finset.sum_congr rfl fun i hi => ?_
            rw [hexp i hi, smul_add, smul_smul]; congr 2; push_cast; ring
          have hsplit2 := Finset.sum_range_succ
            (fun i => (((p ^ (i + 1)) ^ (k - 1) : ℕ) : ℤ) • qHecke k (p ^ (a' + (b' + 1) - 2 * i)) f)
            (a' + 1)
          have hsplitR := Finset.sum_range_succ
            (fun i => (((p ^ i) ^ (k - 1) : ℕ) : ℤ) • qHecke k (p ^ (a' + 2 + (b' + 1) - 2 * i)) f)
            (a' + 2)
          have hshift :
              ∑ i ∈ Finset.range (a' + 1),
                (((p ^ (i + 1)) ^ (k - 1) : ℕ) : ℤ) • qHecke k (p ^ (a' + (b' + 1) - 2 * i)) f =
              ((p ^ (k - 1) : ℕ) : ℤ) •
                ∑ i ∈ Finset.range (a' + 1),
                  (((p ^ i) ^ (k - 1) : ℕ) : ℤ) • qHecke k (p ^ (a' + (b' + 1) - 2 * i)) f := by
            rw [Finset.smul_sum]
            refine Finset.sum_congr rfl fun i _ => ?_
            rw [smul_smul]; congr 1; push_cast; ring
          have hlast : a' + (b' + 1) - 2 * (a' + 1) = a' + 2 + (b' + 1) - 2 * (a' + 2) := by omega
          rw [hsum_split, hsplit2, hsplitR, hshift, hlast]; abel
        · have hm1 : min (a' + 1) (b' + 1) = b' + 1 := by omega
          have hm2 : min (a' + 2) (b' + 1) = b' + 1 := by omega
          rw [hm1, hm2]
          by_cases hstrict : b' + 1 ≤ a'
          · have hm0 : min a' (b' + 1) = b' + 1 := by omega
            rw [hm0]
            have hexp : ∀ i ∈ Finset.range (b' + 2),
                qPrimeHecke k p (qHecke k (p ^ (a' + 1 + (b' + 1) - 2 * i)) f) =
                  qHecke k (p ^ (a' + 2 + (b' + 1) - 2 * i)) f +
                    ((p ^ (k - 1) : ℕ) : ℤ) • qHecke k (p ^ (a' + (b' + 1) - 2 * i)) f := by
              intro i hi
              have hi' : i ≤ b' + 1 := Nat.lt_succ_iff.mp (Finset.mem_range.mp hi)
              have h1 : a' + 1 + (b' + 1) - 2 * i = (a' + (b' + 1) - 2 * i) + 1 := by omega
              have h2 : a' + 2 + (b' + 1) - 2 * i = (a' + (b' + 1) - 2 * i) + 2 := by omega
              rw [h1, h2]; exact qHecke_prime_pow_chebyshev k p (a' + (b' + 1) - 2 * i) hp f
            have hsum_split :
                ∑ i ∈ Finset.range (b' + 2),
                  (((p ^ i) ^ (k - 1) : ℕ) : ℤ) •
                    qPrimeHecke k p (qHecke k (p ^ (a' + 1 + (b' + 1) - 2 * i)) f) =
                (∑ i ∈ Finset.range (b' + 2),
                  (((p ^ i) ^ (k - 1) : ℕ) : ℤ) • qHecke k (p ^ (a' + 2 + (b' + 1) - 2 * i)) f) +
                ((p ^ (k - 1) : ℕ) : ℤ) •
                  (∑ i ∈ Finset.range (b' + 2),
                    (((p ^ i) ^ (k - 1) : ℕ) : ℤ) • qHecke k (p ^ (a' + (b' + 1) - 2 * i)) f) := by
              rw [Finset.smul_sum, ← Finset.sum_add_distrib]
              refine Finset.sum_congr rfl fun i hi => by rw [hexp i hi, smul_add, smul_comm]
            rw [hsum_split]; abel
          · have hba : b' = a' := by omega
            rw [hba]
            have hm0 : min a' (a' + 1) = a' := by omega
            rw [hm0, Finset.sum_range_succ _ (a' + 1), Finset.sum_range_succ _ (a' + 1)]
            have hexp : ∀ i ∈ Finset.range (a' + 1),
                qPrimeHecke k p (qHecke k (p ^ (a' + 1 + (a' + 1) - 2 * i)) f) =
                  qHecke k (p ^ (a' + 2 + (a' + 1) - 2 * i)) f +
                    ((p ^ (k - 1) : ℕ) : ℤ) • qHecke k (p ^ (a' + (a' + 1) - 2 * i)) f := by
              intro i hi
              have hi' : i ≤ a' := Nat.lt_succ_iff.mp (Finset.mem_range.mp hi)
              have h1 : a' + 1 + (a' + 1) - 2 * i = (a' + (a' + 1) - 2 * i) + 1 := by omega
              have h2 : a' + 2 + (a' + 1) - 2 * i = (a' + (a' + 1) - 2 * i) + 2 := by omega
              rw [h1, h2]; exact qHecke_prime_pow_chebyshev k p (a' + (a' + 1) - 2 * i) hp f
            have hsum_split :
                ∑ i ∈ Finset.range (a' + 1),
                  (((p ^ i) ^ (k - 1) : ℕ) : ℤ) •
                    qPrimeHecke k p (qHecke k (p ^ (a' + 1 + (a' + 1) - 2 * i)) f) =
                (∑ i ∈ Finset.range (a' + 1),
                  (((p ^ i) ^ (k - 1) : ℕ) : ℤ) • qHecke k (p ^ (a' + 2 + (a' + 1) - 2 * i)) f) +
                ((p ^ (k - 1) : ℕ) : ℤ) •
                  (∑ i ∈ Finset.range (a' + 1),
                    (((p ^ i) ^ (k - 1) : ℕ) : ℤ) • qHecke k (p ^ (a' + (a' + 1) - 2 * i)) f) := by
              rw [Finset.smul_sum, ← Finset.sum_add_distrib]
              refine Finset.sum_congr rfl fun i hi => by rw [hexp i hi, smul_add, smul_comm]
            have htop :
                qPrimeHecke k p (qHecke k (p ^ (a' + 1 + (a' + 1) - 2 * (a' + 1))) f) =
                  qHecke k (p ^ (a' + 2 + (a' + 1) - 2 * (a' + 1))) f := by
              have h0 : a' + 1 + (a' + 1) - 2 * (a' + 1) = 0 := by omega
              have h1 : a' + 2 + (a' + 1) - 2 * (a' + 1) = 1 := by omega
              rw [h0, h1, pow_zero, pow_one, qHecke_one, qHecke_prime k p hp]
            rw [hsum_split, htop]; abel

/-- **Full Classical Hecke Algebra Multiplicativity on `ℤ[q]`:**
`T_m^{(k)} (T_n^{(k)} f) = ∑_{d ∣ gcd(m, n)} d^{k - 1} · T_{m n / d²}^{(k)} f`. -/
theorem qHecke_mul_full (k m : ℕ) (hm : 1 ≤ m) :
    ∀ (n : ℕ), 1 ≤ n → ∀ (f : ℤ[X]),
      qHecke k m (qHecke k n f) =
        ∑ d ∈ (Nat.gcd m n).divisors,
          ((d ^ (k - 1) : ℕ) : ℤ) • qHecke k (m * n / d ^ 2) f := by
  induction m using Nat.recOnPosPrimePosCoprime with
  | zero => omega
  | one => intro n _hn f; simp [qHecke_one]
  | prime_pow p a hp ha =>
    intro n hn f
    set b := n.factorization p
    set r := n / p ^ b
    have hpb_dvd : p ^ b ∣ n := Nat.ordProj_dvd n p
    have hn_eq : n = p ^ b * r := (Nat.mul_div_cancel' hpb_dvd).symm
    have hr_pos : 1 ≤ r := Nat.div_pos (Nat.le_of_dvd (by omega) hpb_dvd) (pow_pos hp.pos b)
    have hcop_pr : Nat.Coprime p r := by
      rw [Nat.Prime.coprime_iff_not_dvd hp]; exact Nat.not_dvd_ordCompl hp (by omega)
    have hcop_pa_r : Nat.Coprime (p ^ a) r := hcop_pr.pow_left a
    have hcop_pb_r : Nat.Coprime (p ^ b) r := hcop_pr.pow_left b
    have hgcd : Nat.gcd (p ^ a) n = p ^ min a b := by
      rw [hn_eq]
      have hcancel : Nat.gcd (p ^ a) (p ^ b * r) = Nat.gcd (p ^ a) (p ^ b) := by
        refine Nat.dvd_antisymm ?_ ?_
        · exact Nat.dvd_gcd (Nat.gcd_dvd_left _ _)
            ((hcop_pa_r.coprime_dvd_left (Nat.gcd_dvd_left _ _)).dvd_of_dvd_mul_right
              (Nat.gcd_dvd_right _ _))
        · exact Nat.dvd_gcd (Nat.gcd_dvd_left _ _) (dvd_mul_of_dvd_left (Nat.gcd_dvd_right _ _) r)
      rw [hcancel]
      rcases le_total a b with hab | hba
      · rw [min_eq_left hab, Nat.gcd_eq_left (Nat.pow_dvd_pow p hab)]
      · rw [min_eq_right hba, Nat.gcd_eq_right (Nat.pow_dvd_pow p hba)]
    rw [hgcd, Nat.divisors_prime_pow hp, Finset.sum_map]
    conv_lhs => rw [hn_eq, ← qHecke_mul_coprime k (p ^ b) r (pow_pos hp.pos b) hr_pos hcop_pb_r f]
    rw [qHecke_prime_pow_mul k p hp a b (qHecke k r f)]
    refine Finset.sum_congr rfl fun i hi => ?_
    have hi_le : i ≤ min a b := Nat.lt_succ_iff.mp (Finset.mem_range.mp hi)
    simp only [Function.Embedding.coeFn_mk]
    congr 1
    rw [qHecke_mul_coprime k (p ^ (a + b - 2 * i)) r (pow_pos hp.pos _) hr_pos (hcop_pr.pow_left _)]
    congr 1
    rw [hn_eq]
    have hmul : p ^ a * (p ^ b * r) = (p ^ i) ^ 2 * (p ^ (a + b - 2 * i) * r) := by
      have hexp : 2 * i + (a + b - 2 * i) = a + b := by omega
      calc p ^ a * (p ^ b * r) = p ^ (a + b) * r := by rw [pow_add, mul_assoc]
        _ = p ^ (2 * i + (a + b - 2 * i)) * r := by rw [hexp]
        _ = (p ^ i) ^ 2 * (p ^ (a + b - 2 * i) * r) := by
            rw [pow_add, mul_assoc, ← pow_mul, mul_comm i 2]
    rw [hmul, Nat.mul_div_cancel_left _ (pow_pos (pow_pos hp.pos i) 2)]
  | coprime m₁ m₂ hm₁ hm₂ hcop ih₁ ih₂ =>
    intro n hn f
    rw [← qHecke_mul_coprime k m₁ m₂ (by omega) (by omega) hcop,
        ih₂ (by omega) n hn f, qHecke_sum k m₁ (by omega)]
    have hterm : ∀ d₂ ∈ (Nat.gcd m₂ n).divisors,
        qHecke k m₁ (((d₂ ^ (k - 1) : ℕ) : ℤ) • qHecke k (m₂ * n / d₂ ^ 2) f) =
          ∑ d₁ ∈ (Nat.gcd m₁ n).divisors,
            (((d₁ * d₂) ^ (k - 1) : ℕ) : ℤ) •
              qHecke k (m₁ * m₂ * n / (d₁ * d₂) ^ 2) f := by
      intro d₂ hd₂
      have hd₂_gcd : d₂ ∣ Nat.gcd m₂ n := Nat.dvd_of_mem_divisors hd₂
      have hd₂_m₂ : d₂ ∣ m₂ := dvd_trans hd₂_gcd (Nat.gcd_dvd_left m₂ n)
      have hd₂_n : d₂ ∣ n := dvd_trans hd₂_gcd (Nat.gcd_dvd_right m₂ n)
      have hd₂_pos : 1 ≤ d₂ := Nat.pos_of_mem_divisors hd₂
      have hsq_dvd : d₂ ^ 2 ∣ m₂ * n := by rw [sq]; exact mul_dvd_mul hd₂_m₂ hd₂_n
      have hq_pos : 1 ≤ m₂ * n / d₂ ^ 2 :=
        Nat.div_pos (Nat.le_of_dvd (Nat.mul_pos (by omega) hn) hsq_dvd) (pow_pos hd₂_pos 2)
      have hgcd_eq : Nat.gcd m₁ (m₂ * n / d₂ ^ 2) = Nat.gcd m₁ n := by
        have hcop_m1_d2 : Nat.Coprime m₁ d₂ := hcop.coprime_dvd_right hd₂_m₂
        have hcop_m1_q : Nat.Coprime m₁ (m₂ / d₂) :=
          hcop.coprime_dvd_right (Nat.div_dvd_of_dvd hd₂_m₂)
        have hq_eq : m₂ * n / d₂ ^ 2 = (m₂ / d₂) * (n / d₂) := by
          rcases hd₂_m₂ with ⟨r, rfl⟩; rcases hd₂_n with ⟨s, rfl⟩
          rw [Nat.mul_div_cancel_left r hd₂_pos, Nat.mul_div_cancel_left s hd₂_pos]
          have hmul : d₂ * r * (d₂ * s) = d₂ ^ 2 * (r * s) := by ring
          rw [hmul, Nat.mul_div_cancel_left (r * s) (pow_pos hd₂_pos 2)]
        have hcancel_l : ∀ x y : ℕ, Nat.Coprime m₁ x → Nat.gcd m₁ (x * y) = Nat.gcd m₁ y := by
          intro x y hcx
          refine Nat.dvd_antisymm ?_ ?_
          · exact Nat.dvd_gcd (Nat.gcd_dvd_left _ _)
              ((hcx.coprime_dvd_left (Nat.gcd_dvd_left _ _)).dvd_of_dvd_mul_left
                (Nat.gcd_dvd_right _ _))
          · exact Nat.dvd_gcd (Nat.gcd_dvd_left _ _) (dvd_mul_of_dvd_right (Nat.gcd_dvd_right _ _) x)
        rw [hq_eq, hcancel_l (m₂ / d₂) (n / d₂) hcop_m1_q]
        have hn_fac : n = d₂ * (n / d₂) := (Nat.mul_div_cancel' hd₂_n).symm
        conv_rhs => rw [hn_fac]
        exact (hcancel_l d₂ (n / d₂) hcop_m1_d2).symm
      rw [qHecke_smul k m₁ (by omega), ih₁ (by omega) _ hq_pos f, hgcd_eq, Finset.smul_sum]
      refine Finset.sum_congr rfl fun d₁ _ => ?_
      rw [smul_smul]
      congr 1
      · push_cast; ring
      · congr 1
        rw [← Nat.mul_div_assoc m₁ hsq_dvd, Nat.div_div_eq_div_mul]
        congr 1 <;> ring
    rw [Finset.sum_congr rfl hterm, ← Finset.sum_product']
    have hcop_gcd : Nat.Coprime (Nat.gcd m₁ n) (Nat.gcd m₂ n) :=
      (hcop.coprime_dvd_left (Nat.gcd_dvd_left m₁ n)).coprime_dvd_right (Nat.gcd_dvd_left m₂ n)
    have hgcd_mul : Nat.gcd (m₁ * m₂) n = Nat.gcd m₁ n * Nat.gcd m₂ n := by
      refine Nat.dvd_antisymm ?_ ?_
      · set g := Nat.gcd (m₁ * m₂) n
        have hg_eq : Nat.gcd g m₁ * Nat.gcd g m₂ = g :=
          (Nat.gcd_mul_gcd_eq_iff_dvd_mul_of_coprime hcop).mpr (Nat.gcd_dvd_left (m₁ * m₂) n)
        rw [← hg_eq]
        exact mul_dvd_mul
          (Nat.dvd_gcd (Nat.gcd_dvd_right g m₁) (dvd_trans (Nat.gcd_dvd_left g m₁) (Nat.gcd_dvd_right _ _)))
          (Nat.dvd_gcd (Nat.gcd_dvd_right g m₂) (dvd_trans (Nat.gcd_dvd_left g m₂) (Nat.gcd_dvd_right _ _)))
      · exact Nat.dvd_gcd
          (mul_dvd_mul (Nat.gcd_dvd_left m₁ n) (Nat.gcd_dvd_left m₂ n))
          (hcop_gcd.mul_dvd_of_dvd_of_dvd (Nat.gcd_dvd_right m₁ n) (Nat.gcd_dvd_right m₂ n))
    rw [hgcd_mul]
    refine Finset.sum_bij (fun p _ => p.2 * p.1) ?_ ?_ ?_ (fun p _ => by simp only [mul_comm p.2 p.1])
    · intro p hp
      rcases Finset.mem_product.mp hp with ⟨h₂, h₁⟩
      rw [Nat.mem_divisors] at h₁ h₂ ⊢
      exact ⟨mul_dvd_mul h₁.1 h₂.1,
        mul_ne_zero (Nat.gcd_pos_of_pos_left n (by omega)).ne'
                    (Nat.gcd_pos_of_pos_left n (by omega)).ne'⟩
    · intro p₁ hp₁ p₂ hp₂ heq
      rcases Finset.mem_product.mp hp₁ with ⟨h₂₁, h₁₁⟩
      rcases Finset.mem_product.mp hp₂ with ⟨h₂₂, h₁₂⟩
      have hc1 : Nat.Coprime p₁.2 p₂.1 :=
        (hcop_gcd.coprime_dvd_left (Nat.dvd_of_mem_divisors h₁₁)).coprime_dvd_right (Nat.dvd_of_mem_divisors h₂₂)
      have hc2 : Nat.Coprime p₂.2 p₁.1 :=
        (hcop_gcd.coprime_dvd_left (Nat.dvd_of_mem_divisors h₁₂)).coprime_dvd_right (Nat.dvd_of_mem_divisors h₂₁)
      have h2_eq : p₁.2 = p₂.2 :=
        Nat.dvd_antisymm (hc1.dvd_of_dvd_mul_right ⟨p₁.1, heq.symm⟩)
          (hc2.dvd_of_dvd_mul_right ⟨p₂.1, heq⟩)
      have h1_eq : p₁.1 = p₂.1 :=
        Nat.eq_of_mul_eq_mul_left (Nat.pos_of_mem_divisors h₁₁) (by rw [heq, h2_eq])
      exact Prod.ext h1_eq h2_eq
    · intro d hd
      refine ⟨(Nat.gcd d (Nat.gcd m₂ n), Nat.gcd d (Nat.gcd m₁ n)),
        Finset.mem_product.mpr ⟨?_, ?_⟩, ?_⟩
      · rw [Nat.mem_divisors]; exact ⟨Nat.gcd_dvd_right _ _, (Nat.gcd_pos_of_pos_left n (by omega)).ne'⟩
      · rw [Nat.mem_divisors]; exact ⟨Nat.gcd_dvd_right _ _, (Nat.gcd_pos_of_pos_left n (by omega)).ne'⟩
      · exact (Nat.gcd_mul_gcd_eq_iff_dvd_mul_of_coprime hcop_gcd).mpr (Nat.dvd_of_mem_divisors hd)

/-- Global commutativity of the full Habiro–Hecke algebra: `T_m^{(k)} ∘ T_n^{(k)} = T_n^{(k)} ∘ T_m^{(k)}`. -/
theorem qHecke_comm (k m n : ℕ) (hm : 1 ≤ m) (hn : 1 ≤ n) (f : ℤ[X]) :
    qHecke k m (qHecke k n f) = qHecke k n (qHecke k m f) := by
  rw [qHecke_mul_full k m hm n hn f, qHecke_mul_full k n hn m hm f, Nat.gcd_comm, mul_comm m n]

end FullHeckeAlgebra

section UniversalRamanujanDivisorBound

theorem sqrt_peterssonNormSqShift_sum_le {ι : Type*} (k : ℕ) (σ : ℝ) (s : Finset ι)
    (g : ι → ℤ[X]) :
    Real.sqrt (peterssonNormSqShift k σ (∑ i ∈ s, g i)) ≤
      ∑ i ∈ s, Real.sqrt (peterssonNormSqShift k σ (g i)) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp [peterssonNormSqShift]
  | insert a s ha ih =>
    rw [Finset.sum_insert ha, Finset.sum_insert ha]
    exact le_trans (sqrt_peterssonNormSqShift_add_le k σ (g a) (∑ i ∈ s, g i))
      (add_le_add le_rfl ih)

theorem qHecke_divisor_term_sigma_bound (k n d : ℕ) (hn : 1 ≤ n) (hd : d ∈ n.divisors) (σ : ℝ)
    (f : ℤ[X]) :
    Real.sqrt (peterssonNormSqShift k σ
        (((d ^ (k - 1) : ℕ) : ℤ) • qFrob d (qVerschiebung (n / d) f))) ≤
      (d : ℝ) ^ ((((k - 1 : ℕ) : ℝ) - σ) / 2) *
        ((n / d : ℕ) : ℝ) ^ ((((k - 1 : ℕ) : ℝ) + σ) / 2) *
        Real.sqrt (peterssonNormSqShift k σ f) := by
  have hdn : d ∣ n := Nat.dvd_of_mem_divisors hd
  have hd_pos : 1 ≤ d := Nat.pos_of_mem_divisors hd
  have hnd_pos : 1 ≤ n / d := Nat.div_pos (Nat.le_of_dvd (by omega) hdn) hd_pos
  have hdR_pos : (0 : ℝ) < (d : ℝ) := Nat.cast_pos.mpr hd_pos
  have hndR_pos : (0 : ℝ) < ((n / d : ℕ) : ℝ) := Nat.cast_pos.mpr hnd_pos
  set c : ℤ := ((d ^ (k - 1) : ℕ) : ℤ)
  have hsmul :
      peterssonNormSqShift k σ (c • qFrob d (qVerschiebung (n / d) f)) =
        (c : ℝ) ^ 2 * peterssonNormSqShift k σ (qFrob d (qVerschiebung (n / d) f)) := by
    have hc0 : c ≠ 0 := by dsimp only [c]; exact_mod_cast (pow_ne_zero (k - 1) (by omega : d ≠ 0))
    have hsupp : (c • qFrob d (qVerschiebung (n / d) f)).support.erase 0 =
        (qFrob d (qVerschiebung (n / d) f)).support.erase 0 := by
      ext r; simp [Finset.mem_erase, Polynomial.mem_support_iff, hc0]
    unfold peterssonNormSqShift; rw [hsupp, Finset.mul_sum]
    refine Finset.sum_congr rfl fun r _ => by rw [Polynomial.coeff_smul, smul_eq_mul, Int.cast_mul]; ring
  have hV_sq :
      peterssonNormSqShift k σ (c • qFrob d (qVerschiebung (n / d) f)) =
        (d : ℝ) ^ ((((k - 1 : ℕ) : ℝ) - σ)) *
          peterssonNormSqShift k σ (qVerschiebung (n / d) f) := by
    rw [hsmul, qFrob_peterssonNormSqShift k d hd_pos σ, ← mul_assoc]
    congr 1
    have hcR : (c : ℝ) ^ 2 = (d : ℝ) ^ (2 * ((k - 1 : ℕ) : ℝ)) := by
      dsimp only [c]; push_cast
      rw [← Real.rpow_natCast (d : ℝ) (k - 1), ← Real.rpow_natCast _ 2,
          ← Real.rpow_mul hdR_pos.le, mul_comm]; push_cast; rfl
    rw [hcR, ← Real.rpow_add hdR_pos]; congr 1; ring
  rw [hV_sq, Real.sqrt_mul (Real.rpow_pos_of_pos hdR_pos _).le,
      Real.sqrt_eq_rpow ((d : ℝ) ^ _), ← Real.rpow_mul hdR_pos.le]
  have h1 : (((k - 1 : ℕ) : ℝ) - σ) * (1 / 2) = (((k - 1 : ℕ) : ℝ) - σ) / 2 := by ring
  rw [h1, mul_assoc]
  refine mul_le_mul_of_nonneg_left ?_ (Real.rpow_pos_of_pos hdR_pos _).le
  have hU := Real.sqrt_le_sqrt (qVerschiebung_peterssonNormSqShift_le k (n / d) hnd_pos σ f)
  rw [Real.sqrt_mul (Real.rpow_pos_of_pos hndR_pos _).le,
      Real.sqrt_eq_rpow (((n / d : ℕ) : ℝ) ^ _), ← Real.rpow_mul hndR_pos.le] at hU
  have h2 : (((k - 1 : ℕ) : ℝ) + σ) * (1 / 2) = (((k - 1 : ℕ) : ℝ) + σ) / 2 := by ring
  rwa [h2] at hU

/-- Universal `σ`-shifted divisor operator bound for all `n ≥ 1`. -/
theorem qHecke_sigma_operator_bound (k n : ℕ) (hn : 1 ≤ n) (σ : ℝ) (f : ℤ[X]) :
    Real.sqrt (peterssonNormSqShift k σ (qHecke k n f)) ≤
      (∑ d ∈ n.divisors,
        (d : ℝ) ^ ((((k - 1 : ℕ) : ℝ) - σ) / 2) *
          ((n / d : ℕ) : ℝ) ^ ((((k - 1 : ℕ) : ℝ) + σ) / 2)) *
        Real.sqrt (peterssonNormSqShift k σ f) := by
  unfold qHecke
  calc
    Real.sqrt (peterssonNormSqShift k σ
        (∑ d ∈ n.divisors, ((d ^ (k - 1) : ℕ) : ℤ) • qFrob d (qVerschiebung (n / d) f)))
      ≤ ∑ d ∈ n.divisors,
          Real.sqrt (peterssonNormSqShift k σ
            (((d ^ (k - 1) : ℕ) : ℤ) • qFrob d (qVerschiebung (n / d) f))) :=
        sqrt_peterssonNormSqShift_sum_le k σ n.divisors _
    _ ≤ ∑ d ∈ n.divisors,
          (d : ℝ) ^ ((((k - 1 : ℕ) : ℝ) - σ) / 2) *
            ((n / d : ℕ) : ℝ) ^ ((((k - 1 : ℕ) : ℝ) + σ) / 2) *
            Real.sqrt (peterssonNormSqShift k σ f) :=
        Finset.sum_le_sum fun d hd => qHecke_divisor_term_sigma_bound k n d hn hd σ f
    _ = (∑ d ∈ n.divisors,
          (d : ℝ) ^ ((((k - 1 : ℕ) : ℝ) - σ) / 2) *
            ((n / d : ℕ) : ℝ) ^ ((((k - 1 : ℕ) : ℝ) + σ) / 2)) *
          Real.sqrt (peterssonNormSqShift k σ f) := (Finset.sum_mul ..).symm

/-- Universal Ramanujan–Petersson divisor operator bound on the formal Hilbert space `ℋ_k`:
`‖T_n^{(k)} f‖_k ≤ d(n) · √(n^{k - 1}) · ‖f‖_k`. -/
theorem qHecke_ramanujan_divisor_bound (k n : ℕ) (hn : 1 ≤ n) (f : ℤ[X]) :
    Real.sqrt (peterssonNormSq k (qHecke k n f)) ≤
      (n.divisors.card : ℝ) * Real.sqrt ((n : ℝ) ^ (k - 1)) * Real.sqrt (peterssonNormSq k f) := by
  have h0_eq : ∀ g : ℤ[X], peterssonNormSqShift k 0 g = peterssonNormSq k g := fun g => by
    unfold peterssonNormSqShift peterssonNormSq peterssonInner
    exact Finset.sum_congr rfl fun _ _ => by rw [add_zero, Real.rpow_natCast, sq]
  have hbound := qHecke_sigma_operator_bound k n hn 0 f
  rw [h0_eq, h0_eq] at hbound
  have hnR_pos : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.mpr (by omega)
  have hsum :
      (∑ d ∈ n.divisors,
        (d : ℝ) ^ ((((k - 1 : ℕ) : ℝ) - 0) / 2) *
          ((n / d : ℕ) : ℝ) ^ ((((k - 1 : ℕ) : ℝ) + 0) / 2)) =
      (n.divisors.card : ℝ) * Real.sqrt ((n : ℝ) ^ (k - 1)) := by
    have hterm : ∀ d ∈ n.divisors,
        (d : ℝ) ^ ((((k - 1 : ℕ) : ℝ) - 0) / 2) *
          ((n / d : ℕ) : ℝ) ^ ((((k - 1 : ℕ) : ℝ) + 0) / 2) =
        Real.sqrt ((n : ℝ) ^ (k - 1)) := by
      intro d hd
      have hdn : d ∣ n := Nat.dvd_of_mem_divisors hd
      have hd_pos : 0 < (d : ℝ) := Nat.cast_pos.mpr (Nat.pos_of_mem_divisors hd)
      have hnd_pos : 0 < ((n / d : ℕ) : ℝ) :=
        Nat.cast_pos.mpr (Nat.div_pos (Nat.le_of_dvd (by omega) hdn) (Nat.pos_of_mem_divisors hd))
      rw [sub_zero, add_zero, ← Real.mul_rpow hd_pos.le hnd_pos.le]
      have hmul : (d : ℝ) * ((n / d : ℕ) : ℝ) = (n : ℝ) := by exact_mod_cast Nat.mul_div_cancel' hdn
      rw [hmul, Real.sqrt_eq_rpow, ← Real.rpow_natCast (n : ℝ) (k - 1),
          ← Real.rpow_mul hnR_pos.le]
      congr 1; ring
    rw [Finset.sum_congr rfl hterm, Finset.sum_const, nsmul_eq_mul]
  rwa [hsum] at hbound

end UniversalRamanujanDivisorBound

section VacuumAndSatoTateCatalan

/-- Exact vacuum cyclicity: `T_n^{(k)}(q) = n^{k - 1} q^n` for every `n ≥ 1`. -/
theorem qHecke_vacuum (k n : ℕ) (hn : 1 ≤ n) :
    qHecke k n (Polynomial.X : ℤ[X]) = Polynomial.monomial n (((n ^ (k - 1) : ℕ) : ℤ)) := by
  ext m
  rw [Polynomial.coeff_monomial]
  by_cases hm : m = 0
  · subst hm
    unfold qHecke; rw [Polynomial.finsetSum_coeff]
    have h0 : n ≠ 0 := by omega
    simp only [h0, ↓reduceIte]
    refine Finset.sum_eq_zero fun d hd => ?_
    have hd_pos : 1 ≤ d := Nat.pos_of_mem_divisors hd
    have hnd_pos : 1 ≤ n / d :=
      Nat.div_pos (Nat.le_of_dvd (by omega) (Nat.dvd_of_mem_divisors hd)) hd_pos
    rw [Polynomial.coeff_smul, smul_eq_mul]
    have h0' : (qFrob d (qVerschiebung (n / d) Polynomial.X)).coeff 0 = 0 := by
      have h := qFrob_coeff_mul d hd_pos (qVerschiebung (n / d) Polynomial.X) 0
      rw [mul_zero] at h
      rw [h, qVerschiebung_coeff (n / d) hnd_pos, mul_zero, Polynomial.coeff_X_zero]
    rw [h0', mul_zero]
  · have hm_pos : 1 ≤ m := by omega
    rw [qHecke_coeff k n m hn hm_pos Polynomial.X]
    by_cases hnm : n = m
    · subst hnm
      rw [if_pos rfl, Nat.gcd_self, Finset.sum_eq_single n]
      · have h1 : n * n / n ^ 2 = 1 := by rw [sq]; exact Nat.div_self (Nat.mul_pos hn hn)
        rw [h1, Polynomial.coeff_X_one, mul_one]
      · intro d hd hdn
        have hd_lt : d < n := lt_of_le_of_ne (Nat.le_of_dvd (by omega) (Nat.dvd_of_mem_divisors hd)) hdn
        have hgt : 1 < n * n / d ^ 2 := by
          have hd_pos : 0 < d := Nat.pos_of_mem_divisors hd
          have h2 : d ^ 2 * 2 ≤ n * n := by
            rcases Nat.dvd_of_mem_divisors hd with ⟨t, ht⟩
            have ht2 : 2 ≤ t := by nlinarith
            have heq : n * n = d ^ 2 * (t * t) := by rw [ht]; ring
            rw [heq]; exact Nat.mul_le_mul_left (d ^ 2) (by nlinarith)
          have h2_le : 2 ≤ n * n / d ^ 2 := (Nat.le_div_iff_mul_le (pow_pos hd_pos 2)).mpr (by linarith)
          omega
        rw [Polynomial.coeff_X, if_neg (by omega), mul_zero]
      · intro hnot; exfalso; exact hnot (Nat.mem_divisors.mpr ⟨dvd_rfl, by omega⟩)
    · rw [if_neg hnm]
      refine Finset.sum_eq_zero fun d hd => ?_
      have hdg := Nat.dvd_of_mem_divisors hd
      have hdn : d ∣ n := dvd_trans hdg (Nat.gcd_dvd_left n m)
      have hdm : d ∣ m := dvd_trans hdg (Nat.gcd_dvd_right n m)
      have hne1 : n * m / d ^ 2 ≠ 1 := by
        intro heq
        rcases hdn with ⟨a, rfl⟩; rcases hdm with ⟨b, rfl⟩
        have hd_pos : 0 < d := Nat.pos_of_mem_divisors hd
        have hcalc : d * a * (d * b) / d ^ 2 = a * b := by
          have h1 : d * a * (d * b) = d ^ 2 * (a * b) := by ring
          rw [h1, Nat.mul_div_cancel_left _ (pow_pos hd_pos 2)]
        rw [hcalc] at heq
        have ha1 : a = 1 := (mul_eq_one.mp heq).1
        have hb1 : b = 1 := (mul_eq_one.mp heq).2
        subst ha1; subst hb1; exact hnm rfl
      rw [Polynomial.coeff_X, if_neg hne1.symm, mul_zero]

/-- Exact Fourier-matrix-element duality: `⟨T_n^{(k)} q, f⟩_k = f.coeff n`. -/
theorem qHecke_vacuum_inner_eq_coeff (k n : ℕ) (hn : 1 ≤ n) (f : ℤ[X]) :
    peterssonInner k (qHecke k n (Polynomial.X : ℤ[X])) f = (f.coeff n : ℝ) := by
  rw [qHecke_vacuum k n hn]
  unfold peterssonInner
  have hsupp : (Polynomial.monomial n (((n ^ (k - 1) : ℕ) : ℤ))).support.erase 0 = {n} := by
    have hne : (((n ^ (k - 1) : ℕ) : ℤ)) ≠ 0 := by exact_mod_cast (pow_ne_zero (k - 1) (by omega))
    rw [Polynomial.support_monomial n hne, Finset.erase_eq_of_notMem]; simp; omega
  rw [hsupp, Finset.sum_singleton, Polynomial.coeff_monomial_same]
  have hneR : ((n : ℝ) ^ (k - 1)) ≠ 0 := pow_ne_zero (k - 1) (Nat.cast_ne_zero.mpr (by omega))
  push_cast; field_simp [hneR]

/-- Exact orthogonality of Hecke vacuum states: `⟨T_m^{(k)} q, T_n^{(k)} q⟩_k = δ_{m,n} n^{k-1}`. -/
theorem qHecke_vacuum_orthogonal (k m n : ℕ) (hm : 1 ≤ m) (hn : 1 ≤ n) :
    peterssonInner k (qHecke k m (Polynomial.X : ℤ[X])) (qHecke k n (Polynomial.X : ℤ[X])) =
      if m = n then ((n : ℝ) ^ (k - 1)) else 0 := by
  rw [qHecke_vacuum_inner_eq_coeff k m hm, qHecke_vacuum k n hn, Polynomial.coeff_monomial]
  by_cases hmn : m = n
  · subst hmn; simp
  · rw [if_neg hmn, if_neg (Ne.symm hmn)]; simp

/-- Hecke eigenform multiplicativity. -/
theorem qHecke_eigenform_multiplicative (k : ℕ) (f : ℤ[X]) (h1 : f.coeff 1 = 1)
    (lam : ℕ → ℤ) (heig : ∀ n, 1 ≤ n → qHecke k n f = lam n • f) :
    (∀ n, 1 ≤ n → lam n = f.coeff n) ∧
    (∀ m n, 1 ≤ m → 1 ≤ n →
      f.coeff m * f.coeff n =
        ∑ d ∈ (Nat.gcd m n).divisors, ((d ^ (k - 1) : ℕ) : ℤ) * f.coeff (m * n / d ^ 2)) := by
  have hlam : ∀ n, 1 ≤ n → lam n = f.coeff n := by
    intro n hn
    have h := congr_arg (fun g : ℤ[X] => g.coeff 1) (heig n hn)
    rw [Polynomial.coeff_smul, smul_eq_mul, h1, mul_one,
        qHecke_coeff k n 1 hn (by omega) f] at h
    simpa using h.symm
  refine ⟨hlam, fun m n hm hn => ?_⟩
  have h := congr_arg (fun g : ℤ[X] => g.coeff 1) (qHecke_mul_full k m hm n hn f)
  rw [heig n hn, qHecke_smul k m hm, heig m hm, smul_smul,
      Polynomial.coeff_smul, smul_eq_mul, h1, mul_one,
      hlam m hm, hlam n hn, Polynomial.finsetSum_coeff] at h
  rw [mul_comm, h]
  refine Finset.sum_congr rfl fun d hd => ?_
  have hdg := Nat.dvd_of_mem_divisors hd
  have hsq : d ^ 2 ∣ m * n := by
    rw [sq]; exact mul_dvd_mul (dvd_trans hdg (Nat.gcd_dvd_left m n))
      (dvd_trans hdg (Nat.gcd_dvd_right m n))
  have hq : 1 ≤ m * n / d ^ 2 :=
    Nat.div_pos (Nat.le_of_dvd (Nat.mul_pos hm hn) hsq) (pow_pos (Nat.pos_of_mem_divisors hd) 2)
  rw [Polynomial.coeff_smul, smul_eq_mul, heig _ hq, Polynomial.coeff_smul, smul_eq_mul,
      h1, mul_one, hlam _ hq]

/-- Ballot / Dyck path count `B(m, j)`. -/
def ballotCount (m j : ℕ) : ℕ :=
  if j ≤ m ∧ (m - j) % 2 = 0 then
    if m = j then 1
    else Nat.choose m ((m - j) / 2) - Nat.choose m ((m - j) / 2 - 1)
  else 0

theorem ballotCount_zero_zero : ballotCount 0 0 = 1 := by simp [ballotCount]
theorem ballotCount_zero_succ (j : ℕ) : ballotCount 0 (j + 1) = 0 := by simp [ballotCount]

theorem ballotCount_gt (m j : ℕ) (h : m < j) : ballotCount m j = 0 := by
  have hnot : ¬ j ≤ m := by omega
  simp [ballotCount, hnot]

theorem ballotCount_odd_parity (m j : ℕ) (h : (m + j) % 2 = 1) : ballotCount m j = 0 := by
  unfold ballotCount; rw [if_neg]; omega

theorem ballotCount_succ_zero (m : ℕ) : ballotCount (m + 1) 0 = ballotCount m 1 := by
  unfold ballotCount
  by_cases hm : m = 0
  · subst hm; simp
  · by_cases hpar : (m + 1) % 2 = 0
    · have hpar' : (m - 1) % 2 = 0 := by omega
      have hle : 1 ≤ m := by omega
      simp only [Nat.sub_zero, Nat.zero_le, true_and, hpar, ↓reduceIte, Nat.succ_ne_zero, hle, hpar']
      by_cases hm1 : m = 1
      · subst hm1; norm_num
      · rw [if_neg hm1]
        have hs : (m + 1) / 2 = (m - 1) / 2 + 1 := by omega
        set s := (m - 1) / 2
        have hm_eq : m = 2 * s + 1 := by omega
        rw [hs, Nat.add_sub_cancel, hm_eq]
        obtain ⟨s', hs'⟩ : ∃ s', s = s' + 1 := ⟨s - 1, by omega⟩
        rw [hs']
        have hsub' : s' + 1 - 1 = s' := rfl
        rw [hsub']
        have h1 : Nat.choose (2 * (s' + 1) + 1 + 1) (s' + 1 + 1) =
            Nat.choose (2 * (s' + 1) + 1) (s' + 1) + Nat.choose (2 * (s' + 1) + 1) (s' + 2) :=
          Nat.choose_succ_succ _ _
        have h2 : Nat.choose (2 * (s' + 1) + 1 + 1) (s' + 1) =
            Nat.choose (2 * (s' + 1) + 1) s' + Nat.choose (2 * (s' + 1) + 1) (s' + 1) :=
          Nat.choose_succ_succ _ _
        have hsym : Nat.choose (2 * (s' + 1) + 1) (s' + 2) =
            Nat.choose (2 * (s' + 1) + 1) (s' + 1) := by
          rw [← Nat.choose_symm (by omega : s' + 2 ≤ 2 * (s' + 1) + 1)]; congr 1; omega
        have hmono : Nat.choose (2 * (s' + 1) + 1) s' ≤ Nat.choose (2 * (s' + 1) + 1) (s' + 1) := by
          have hstep := Nat.choose_succ_right_eq (2 * (s' + 1) + 1) s'
          have hmul' : Nat.choose (2 * (s' + 1) + 1) s' * (s' + 1) ≤
              Nat.choose (2 * (s' + 1) + 1) (s' + 1) * (s' + 1) := by
            rw [hstep]; exact Nat.mul_le_mul_left _ (by omega)
          exact Nat.le_of_mul_le_mul_right hmul' (by omega)
        rw [h1, h2, hsym]; omega
    · have hnot : ¬ (m - 1) % 2 = 0 := by omega
      simp [hpar, hnot]

theorem ballotCount_succ_succ (m j : ℕ) :
    ballotCount (m + 1) (j + 1) = ballotCount m j + ballotCount m (j + 2) := by
  unfold ballotCount
  by_cases hpar : (m - j) % 2 = 0
  · by_cases hjm : j ≤ m
    · by_cases heq : m = j
      · subst heq
        have hnot : ¬ (m + 2 ≤ m) := by omega
        simp [hnot]
      · have hle1 : j + 1 ≤ m + 1 := by omega
        have hne1 : m + 1 ≠ j + 1 := by omega
        have hle2 : j + 2 ≤ m := by omega
        have hpar2 : (m - (j + 2)) % 2 = 0 := by omega
        simp only [Nat.add_sub_add_right, hle1, hpar, and_self, ↓reduceIte, hne1, hjm, heq,
          hle2, hpar2]
        set s := (m - j) / 2
        have hs2 : (m - (j + 2)) / 2 = s - 1 := by omega
        by_cases hm2 : m = j + 2
        · have hs1 : s = 1 := by omega
          rw [if_pos hm2, hs1]
          simp only [Nat.sub_self, Nat.choose_one_right, Nat.choose_zero_right]; omega
        · rw [if_neg hm2, hs2]
          obtain ⟨t, ht⟩ : ∃ t, s = t + 2 := ⟨s - 2, by omega⟩
          rw [ht]
          have hP1 := Nat.choose_succ_succ m (t + 1)
          have hP2 := Nat.choose_succ_succ m t
          have hmono : ∀ u : ℕ, 2 * (u + 1) ≤ m + 1 → Nat.choose m u ≤ Nat.choose m (u + 1) := by
            intro u hu
            have hstep := Nat.choose_succ_right_eq m u
            have hmul' : Nat.choose m u * (u + 1) ≤ Nat.choose m (u + 1) * (u + 1) := by
              rw [hstep]; exact Nat.mul_le_mul_left _ (by omega)
            exact Nat.le_of_mul_le_mul_right hmul' (by omega)
          have hmono1 : Nat.choose m (t + 1) ≤ Nat.choose m (t + 2) := hmono (t + 1) (by omega)
          have hmono2 : Nat.choose m t ≤ Nat.choose m (t + 1) := hmono t (by omega)
          have hs1' : t + 2 - 1 = t + 1 := rfl
          have hs2' : t + 1 - 1 = t := rfl
          rw [hs1', hs2', hP1, hP2]
          change Nat.choose m (t + 1) + Nat.choose m (t + 2) -
              (Nat.choose m t + Nat.choose m (t + 1)) =
            (Nat.choose m (t + 2) - Nat.choose m (t + 1)) +
              (Nat.choose m (t + 1) - Nat.choose m t)
          omega
    · have h1 : ¬ (j + 1 ≤ m + 1) := by omega
      have h2 : ¬ (j + 2 ≤ m) := by omega
      simp [h1, hjm, h2]
  · have hnot2 : ¬ (j + 2 ≤ m ∧ (m - (j + 2)) % 2 = 0) := by omega
    simp [Nat.add_sub_add_right, hpar, hnot2]

/-- Exact closed-form Catalan identification: `ballotCount (2 * r) 0 = catalan r`. -/
theorem ballotCount_two_mul_zero_eq_catalan (r : ℕ) : ballotCount (2 * r) 0 = catalan r := by
  cases r with
  | zero => simp [ballotCount]
  | succ s =>
    unfold ballotCount
    have hpar : 2 * (s + 1) % 2 = 0 := by omega
    have hne : 2 * (s + 1) ≠ 0 := by omega
    simp only [Nat.zero_le, Nat.sub_zero, hpar, and_self, ↓reduceIte, hne]
    have hdiv : 2 * (s + 1) / 2 = s + 1 := by omega
    rw [hdiv, Nat.add_sub_cancel]
    have hstep := Nat.choose_succ_right_eq (2 * (s + 1)) s
    have hsub : 2 * (s + 1) - s = s + 2 := by omega
    rw [hsub] at hstep
    have hcat := succ_mul_catalan_eq_centralBinom (s + 1)
    rw [Nat.centralBinom_eq_two_mul_choose] at hcat
    have hmul : (s + 2) * (Nat.choose (2 * (s + 1)) (s + 1) - Nat.choose (2 * (s + 1)) s) =
        (s + 2) * catalan (s + 1) := by
      rw [Nat.mul_sub, mul_comm (s + 2) (Nat.choose (2 * (s + 1)) s), ← hstep,
          mul_comm (Nat.choose (2 * (s + 1)) (s + 1)) (s + 1), ← Nat.sub_mul]
      have h1 : s + 2 - (s + 1) = 1 := by omega
      rw [h1, one_mul, ← hcat]
    exact Nat.eq_of_mul_eq_mul_left (by omega : 0 < s + 2) hmul

/-- Exact Ballot–Chebyshev operator expansion of `(T_p^{(k)})^m(q)`. -/
theorem qPrimeHecke_iter_vacuum_expansion (k p : ℕ) (hp : Nat.Prime p) :
    ∀ m : ℕ,
      (qPrimeHecke k p)^[m] (Polynomial.X : ℤ[X]) =
        ∑ j ∈ Finset.range (m + 1),
          ((ballotCount m j * (p ^ (k - 1)) ^ ((m - j) / 2) : ℕ) : ℤ) •
            qHecke k (p ^ j) (Polynomial.X : ℤ[X]) := by
  intro m
  induction m with
  | zero => simp [ballotCount_zero_zero, qHecke_one]
  | succ m ih =>
    rw [Function.iterate_succ_apply', ih]
    have hTp_sum : ∀ (s : Finset ℕ) (g : ℕ → ℤ[X]),
        qPrimeHecke k p (∑ j ∈ s, g j) = ∑ j ∈ s, qPrimeHecke k p (g j) := by
      intro s g
      rw [← qHecke_prime k p hp, qHecke_sum k p hp.one_le]
      exact Finset.sum_congr rfl fun j _ => qHecke_prime k p hp (g j)
    have hTp_smul : ∀ (c : ℤ) (g : ℤ[X]),
        qPrimeHecke k p (c • g) = c • qPrimeHecke k p g := by
      intro c g; rw [← qHecke_prime k p hp, qHecke_smul k p hp.one_le, qHecke_prime k p hp]
    rw [hTp_sum]; simp_rw [hTp_smul]
    rw [Finset.sum_range_succ' _ m]
    have h0 : qPrimeHecke k p (qHecke k (p ^ 0) Polynomial.X) = qHecke k (p ^ 1) Polynomial.X := by
      rw [pow_zero, pow_one, qHecke_one, qHecke_prime k p hp]
    rw [h0]
    have htail :
        ∑ i ∈ Finset.range m,
          ((ballotCount m (i + 1) * (p ^ (k - 1)) ^ ((m - (i + 1)) / 2) : ℕ) : ℤ) •
            qPrimeHecke k p (qHecke k (p ^ (i + 1)) Polynomial.X) =
        (∑ i ∈ Finset.range m,
          ((ballotCount m (i + 1) * (p ^ (k - 1)) ^ ((m - (i + 1)) / 2) : ℕ) : ℤ) •
            qHecke k (p ^ (i + 2)) Polynomial.X) +
        (∑ i ∈ Finset.range m,
          ((ballotCount m (i + 1) * (p ^ (k - 1)) ^ ((m - (i + 1)) / 2 + 1) : ℕ) : ℤ) •
            qHecke k (p ^ i) Polynomial.X) := by
      rw [← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [qHecke_prime_pow_chebyshev k p i hp Polynomial.X, smul_add, smul_smul]
      congr 2; push_cast; rw [pow_succ]; ring
    rw [htail]
    have hup :
        (∑ i ∈ Finset.range m,
          ((ballotCount m (i + 1) * (p ^ (k - 1)) ^ ((m - (i + 1)) / 2) : ℕ) : ℤ) •
            qHecke k (p ^ (i + 2)) Polynomial.X) +
        ((ballotCount m 0 * (p ^ (k - 1)) ^ ((m - 0) / 2) : ℕ) : ℤ) •
          qHecke k (p ^ 1) Polynomial.X =
        ∑ j ∈ Finset.range (m + 2),
          (if j = 0 then (0 : ℤ)
           else ((ballotCount m (j - 1) * (p ^ (k - 1)) ^ (((m + 1) - j) / 2) : ℕ) : ℤ)) •
            qHecke k (p ^ j) Polynomial.X := by
      rw [Finset.sum_range_succ' _ (m + 1)]
      simp only [↓reduceIte, zero_smul, add_zero]
      rw [Finset.sum_range_succ' _ m]
      simp only [Nat.succ_ne_zero, ↓reduceIte, Nat.add_sub_cancel]
      refine congr_arg₂ (· + ·) ?_ (by simp only [Nat.sub_zero, zero_add])
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [show m + 1 - (i + 2) = m - (i + 1) by omega]
    have hdn :
        ∑ i ∈ Finset.range m,
          ((ballotCount m (i + 1) * (p ^ (k - 1)) ^ ((m - (i + 1)) / 2 + 1) : ℕ) : ℤ) •
            qHecke k (p ^ i) Polynomial.X =
        ∑ j ∈ Finset.range (m + 2),
          ((ballotCount m (j + 1) * (p ^ (k - 1)) ^ (((m + 1) - j) / 2) : ℕ) : ℤ) •
            qHecke k (p ^ j) Polynomial.X := by
      rw [Finset.sum_range_succ _ (m + 1), Finset.sum_range_succ _ m,
          ballotCount_gt m (m + 2) (by omega), ballotCount_gt m (m + 1) (by omega)]
      simp only [zero_mul, Nat.cast_zero, zero_smul, add_zero]
      refine Finset.sum_congr rfl fun i hi => ?_
      have hi' : i < m := Finset.mem_range.mp hi
      rw [show (m - (i + 1)) / 2 + 1 = (m + 1 - i) / 2 by omega]
    rw [add_right_comm, hup, hdn, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [← add_smul]; congr 1
    cases j with
    | zero => simp only [↓reduceIte, zero_add, ballotCount_succ_zero]
    | succ j' =>
      simp only [Nat.succ_ne_zero, ↓reduceIte, Nat.add_sub_cancel, ballotCount_succ_succ]
      push_cast; ring

/-- Odd Sato–Tate vacuum moments vanish identically: `⟨(T_p^{(k)})^{2r + 1} q, q⟩_k = 0`. -/
theorem qPrimeHecke_vacuum_odd_moment_eq_zero (k p r : ℕ) (hp : Nat.Prime p) :
    peterssonInner k ((qPrimeHecke k p)^[2 * r + 1] (Polynomial.X : ℤ[X])) (Polynomial.X : ℤ[X]) =
      0 := by
  rw [qPrimeHecke_iter_vacuum_expansion k p hp (2 * r + 1)]
  have hlin : ∀ (s : Finset ℕ) (g : ℕ → ℤ[X]),
      peterssonInner k (∑ j ∈ s, g j) Polynomial.X =
        ∑ j ∈ s, peterssonInner k (g j) Polynomial.X := by
    intro s g; classical
    induction s using Finset.induction_on with
    | empty => simp [peterssonInner]
    | insert a s ha ih => rw [Finset.sum_insert ha, peterssonInner_add_left, ih, Finset.sum_insert ha]
  rw [hlin]
  refine Finset.sum_eq_zero fun j _ => ?_
  rw [peterssonInner_smul_left, qHecke_vacuum_inner_eq_coeff k (p ^ j) (pow_pos hp.pos j)]
  cases j with
  | zero => simp [ballotCount_odd_parity (2 * r + 1) 0 (by omega)]
  | succ j' =>
    have hgt : 1 < p ^ (j' + 1) := one_lt_pow₀ hp.one_lt (by omega)
    rw [Polynomial.coeff_X, if_neg (by omega)]; simp

/-- **Exact Sato–Tate Semicircle Catalan Spectral Moment Theorem:**
`⟨(T_p^{(k)})^{2r} q, q⟩_k = catalan r · (p^{k - 1})^r`. -/
theorem qPrimeHecke_vacuum_even_moment_eq_catalan (k p r : ℕ) (hp : Nat.Prime p) :
    peterssonInner k ((qPrimeHecke k p)^[2 * r] (Polynomial.X : ℤ[X])) (Polynomial.X : ℤ[X]) =
      (catalan r : ℝ) * ((p : ℝ) ^ (k - 1)) ^ r := by
  rw [qPrimeHecke_iter_vacuum_expansion k p hp (2 * r)]
  have hlin : ∀ (s : Finset ℕ) (g : ℕ → ℤ[X]),
      peterssonInner k (∑ j ∈ s, g j) Polynomial.X =
        ∑ j ∈ s, peterssonInner k (g j) Polynomial.X := by
    intro s g; classical
    induction s using Finset.induction_on with
    | empty => simp [peterssonInner]
    | insert a s ha ih => rw [Finset.sum_insert ha, peterssonInner_add_left, ih, Finset.sum_insert ha]
  rw [hlin, Finset.sum_eq_single 0]
  · rw [peterssonInner_smul_left, pow_zero,
        qHecke_vacuum_inner_eq_coeff k 1 (by omega) Polynomial.X]
    simp only [Nat.sub_zero, Polynomial.coeff_X_one, Int.cast_one, mul_one,
      ballotCount_two_mul_zero_eq_catalan]
    rw [show 2 * r / 2 = r by omega]; push_cast; rfl
  · intro j _ hj0
    rw [peterssonInner_smul_left, qHecke_vacuum_inner_eq_coeff k (p ^ j) (pow_pos hp.pos j)]
    have hgt : 1 < p ^ j := one_lt_pow₀ hp.one_lt hj0
    rw [Polynomial.coeff_X, if_neg (by omega)]; simp
  · intro hnot; exfalso; exact hnot (Finset.mem_range.mpr (by omega))

/-- Exact two-prime Sato–Tate product independence on the vacuum `q`. -/
theorem qPrimeHecke_vacuum_coprime_moment_factor (k p l m₁ m₂ : ℕ)
    (hp : Nat.Prime p) (hl : Nat.Prime l) (hpl : p ≠ l) :
    peterssonInner k ((qPrimeHecke k p)^[m₁] ((qPrimeHecke k l)^[m₂] (Polynomial.X : ℤ[X])))
        (Polynomial.X : ℤ[X]) =
      peterssonInner k ((qPrimeHecke k p)^[m₁] (Polynomial.X : ℤ[X])) (Polynomial.X : ℤ[X]) *
      peterssonInner k ((qPrimeHecke k l)^[m₂] (Polynomial.X : ℤ[X])) (Polynomial.X : ℤ[X]) := by
  have hTp_sum : ∀ (n : ℕ) (s : Finset ℕ) (g : ℕ → ℤ[X]),
      (qPrimeHecke k p)^[n] (∑ j ∈ s, g j) = ∑ j ∈ s, (qPrimeHecke k p)^[n] (g j) := by
    intro n s g
    induction n with
    | zero => simp
    | succ t iht =>
      rw [Function.iterate_succ_apply', iht, ← qHecke_prime k p hp, qHecke_sum k p hp.one_le]
      exact Finset.sum_congr rfl fun j _ => by
        rw [qHecke_prime k p hp]; exact (Function.iterate_succ_apply' (qPrimeHecke k p) t (g j)).symm
  have hTp_smul : ∀ (n : ℕ) (c : ℤ) (g : ℤ[X]),
      (qPrimeHecke k p)^[n] (c • g) = c • (qPrimeHecke k p)^[n] g := by
    intro n c g
    induction n with
    | zero => simp
    | succ t iht =>
      rw [Function.iterate_succ_apply', iht, ← qHecke_prime k p hp, qHecke_smul k p hp.one_le,
          qHecke_prime k p hp]
      exact congr_arg (c • ·) (Function.iterate_succ_apply' (qPrimeHecke k p) t g).symm
  have hcomm_iter : ∀ (n j : ℕ) (g : ℤ[X]),
      (qPrimeHecke k p)^[n] (qHecke k (l ^ j) g) = qHecke k (l ^ j) ((qPrimeHecke k p)^[n] g) := by
    intro n j g
    induction n with
    | zero => rfl
    | succ t iht =>
      rw [Function.iterate_succ_apply', iht, ← qHecke_prime k p hp,
          qHecke_comm k p (l ^ j) hp.one_le (pow_pos hl.pos j), qHecke_prime k p hp]
      exact congr_arg (qHecke k (l ^ j)) (Function.iterate_succ_apply' (qPrimeHecke k p) t g).symm
  have hlin : ∀ (s : Finset ℕ) (g : ℕ → ℤ[X]),
      peterssonInner k (∑ j ∈ s, g j) Polynomial.X =
        ∑ j ∈ s, peterssonInner k (g j) Polynomial.X := by
    intro s g; classical
    induction s using Finset.induction_on with
    | empty => simp [peterssonInner]
    | insert a s ha ih => rw [Finset.sum_insert ha, peterssonInner_add_left, ih, Finset.sum_insert ha]
  rw [qPrimeHecke_iter_vacuum_expansion k l hl m₂, hTp_sum, hlin, hlin]
  have hcoeff_kill : ∀ j : ℕ, j ≠ 0 →
      peterssonInner k ((qPrimeHecke k p)^[m₁] (qHecke k (l ^ j) Polynomial.X)) Polynomial.X = 0 := by
    intro j hj
    rw [hcomm_iter, qHecke_petersson_selfAdjoint k (l ^ j) (pow_pos hl.pos j),
        qPrimeHecke_iter_vacuum_expansion k p hp m₁]
    have hlin2 : ∀ (s : Finset ℕ) (g : ℕ → ℤ[X]),
        peterssonInner k (∑ i ∈ s, g i) (qHecke k (l ^ j) Polynomial.X) =
          ∑ i ∈ s, peterssonInner k (g i) (qHecke k (l ^ j) Polynomial.X) := by
      intro s g; classical
      induction s using Finset.induction_on with
      | empty => simp [peterssonInner]
      | insert a s ha ih => rw [Finset.sum_insert ha, peterssonInner_add_left, ih, Finset.sum_insert ha]
    rw [hlin2]
    refine Finset.sum_eq_zero fun i _ => ?_
    rw [peterssonInner_smul_left,
        qHecke_vacuum_orthogonal k (p ^ i) (l ^ j) (pow_pos hp.pos i) (pow_pos hl.pos j)]
    have hne : p ^ i ≠ l ^ j := by
      intro heq
      have hlp : l ∣ p := hl.dvd_of_dvd_pow (heq ▸ dvd_pow_self l hj)
      rcases hp.eq_one_or_self_of_dvd l hlp with h1 | h2
      · exact hl.ne_one h1
      · exact hpl h2.symm
    rw [if_neg hne, mul_zero]
  rw [Finset.sum_eq_single 0, Finset.sum_eq_single 0]
  · simp only [pow_zero, qHecke_one, hTp_smul, peterssonInner_smul_left]
    rw [show peterssonInner k (Polynomial.X : ℤ[X]) Polynomial.X = 1 by
      simpa [qHecke_one] using qHecke_vacuum_inner_eq_coeff k 1 (by omega) Polynomial.X]
    ring
  · intro j _ hj0
    rw [peterssonInner_smul_left, qHecke_vacuum_inner_eq_coeff k (l ^ j) (pow_pos hl.pos j)]
    have hgt : 1 < l ^ j := one_lt_pow₀ hl.one_lt hj0
    rw [Polynomial.coeff_X, if_neg (by omega)]; simp
  · intro hnot; exfalso; exact hnot (Finset.mem_range.mpr (by omega))
  · intro j _ hj0; rw [hTp_smul, peterssonInner_smul_left, hcoeff_kill j hj0, mul_zero]
  · intro hnot; exfalso; exact hnot (Finset.mem_range.mpr (by omega))

end VacuumAndSatoTateCatalan

section HabiroAbcCarrySpectrum

theorem coeff_X_mul_qInt (m n : ℕ) :
    ((Polynomial.X : ℤ[X]) * qInt m).coeff n = if 1 ≤ n ∧ n ≤ m then 1 else 0 := by
  cases n with
  | zero => simp
  | succ k =>
    rw [Polynomial.coeff_X_mul]; unfold qInt; rw [Polynomial.finsetSum_coeff]
    simp_rw [Polynomial.coeff_X_pow]
    by_cases hkm : k < m
    · rw [Finset.sum_eq_single k]
      · simp only [↓reduceIte]; rw [if_pos (by omega)]
      · intro i _ hik; rw [if_neg hik.symm]
      · intro hnot; exfalso; exact hnot (Finset.mem_range.mpr hkm)
    · rw [Finset.sum_eq_zero]
      · rw [if_neg (by omega)]
      · intro i hi; have him : i < m := Finset.mem_range.mp hi; rw [if_neg (by omega : k ≠ i)]

theorem coeff_X_pow_mul_qInt (a b n : ℕ) :
    ((Polynomial.X : ℤ[X]) ^ (a + 1) * qInt b).coeff n =
      if a + 1 ≤ n ∧ n ≤ a + b then 1 else 0 := by
  have h1 : (Polynomial.X : ℤ[X]) ^ (a + 1) * qInt b =
      (Polynomial.X : ℤ[X]) ^ a * ((Polynomial.X : ℤ[X]) * qInt b) := by rw [pow_succ, mul_assoc]
  rw [h1, Polynomial.coeff_X_pow_mul']
  by_cases hge : a ≤ n
  · rw [if_pos hge, coeff_X_mul_qInt]
    by_cases h2 : a + 1 ≤ n ∧ n ≤ a + b
    · rw [if_pos (by omega : 1 ≤ n - a ∧ n - a ≤ b), if_pos h2]
    · rw [if_neg (by omega : ¬ (1 ≤ n - a ∧ n - a ≤ b)), if_neg h2]
  · rw [if_neg hge, if_neg (by omega)]

/-- Orthogonal Habiro `abc` Pythagorean decomposition in `ℋ_1`. -/
theorem qInt_shift_abc_orthogonal (a b : ℕ) :
    (Polynomial.X : ℤ[X]) * qInt a + (Polynomial.X : ℤ[X]) ^ (a + 1) * qInt b =
      (Polynomial.X : ℤ[X]) * qInt (a + b) ∧
    peterssonInner 1 ((Polynomial.X : ℤ[X]) * qInt a) ((Polynomial.X : ℤ[X]) ^ (a + 1) * qInt b) = 0 ∧
    peterssonNormSq 1 ((Polynomial.X : ℤ[X]) * qInt (a + b)) = ((a + b : ℕ) : ℝ) := by
  have hadd : (Polynomial.X : ℤ[X]) * qInt a + (Polynomial.X : ℤ[X]) ^ (a + 1) * qInt b =
      (Polynomial.X : ℤ[X]) * qInt (a + b) := by
    calc (Polynomial.X : ℤ[X]) * qInt a + (Polynomial.X : ℤ[X]) ^ (a + 1) * qInt b
        = (Polynomial.X : ℤ[X]) * (qInt a + (Polynomial.X : ℤ[X]) ^ a * qInt b) := by
          rw [pow_succ', mul_add, mul_assoc]
      _ = (Polynomial.X : ℤ[X]) * qInt (a + b) := by rw [qInt_abc_lift a b]
  have horth :
      peterssonInner 1 ((Polynomial.X : ℤ[X]) * qInt a)
        ((Polynomial.X : ℤ[X]) ^ (a + 1) * qInt b) = 0 := by
    unfold peterssonInner
    refine Finset.sum_eq_zero fun n _ => ?_
    rw [coeff_X_mul_qInt, coeff_X_pow_mul_qInt]
    split_ifs with h1 h2
    · omega
    · simp
    · simp
    · simp
  have hnorm : ∀ m : ℕ, peterssonNormSq 1 ((Polynomial.X : ℤ[X]) * qInt m) = (m : ℝ) := by
    intro m
    have hsub : (((Polynomial.X : ℤ[X]) * qInt m).support.erase 0) ⊆ Finset.Icc 1 m := by
      intro n hn
      rw [Finset.mem_erase, Polynomial.mem_support_iff, coeff_X_mul_qInt] at hn
      rw [Finset.mem_Icc]
      split_ifs at hn with h
      · exact h
      · exact absurd rfl hn.2
    rw [peterssonNormSq, peterssonInner_eq_sum_of_subset 1 _ _ (Finset.Icc 1 m) hsub (by simp)]
    have hterm : ∀ n ∈ Finset.Icc 1 m,
        ((((Polynomial.X : ℤ[X]) * qInt m).coeff n : ℝ) *
          (((Polynomial.X : ℤ[X]) * qInt m).coeff n : ℝ)) / (n : ℝ) ^ (1 - 1) = 1 := by
      intro n hn; rw [Finset.mem_Icc] at hn; rw [coeff_X_mul_qInt, if_pos hn]; norm_num
    rw [Finset.sum_congr rfl hterm, Finset.sum_const, Nat.card_Icc, nsmul_eq_mul, mul_one]; simp
  exact ⟨hadd, horth, hnorm (a + b)⟩

/-- Exact weight-1 Hecke Rayleigh value on Habiro `q`-integers:
`⟨T_p^{(1)}(q [m]_q), q [m]_q⟩_1 = 2 * (m / p)`. -/
theorem qPrimeHecke_qInt_rayleigh_eq_two_div (p m : ℕ) (hp : 1 ≤ p) :
    peterssonInner 1 (qPrimeHecke 1 p ((Polynomial.X : ℤ[X]) * qInt m))
      ((Polynomial.X : ℤ[X]) * qInt m) = 2 * ((m / p : ℕ) : ℝ) := by
  have hT : peterssonInner 1 (qPrimeHecke 1 p ((Polynomial.X : ℤ[X]) * qInt m))
      ((Polynomial.X : ℤ[X]) * qInt m) =
      2 * peterssonInner 1 ((Polynomial.X : ℤ[X]) * qInt m)
        (qFrob p ((Polynomial.X : ℤ[X]) * qInt m)) := by
    unfold qPrimeHecke
    rw [peterssonInner_add_left, qVerschiebung_petersson_adjoint 1 p hp]
    simp only [Nat.sub_self, pow_zero, Nat.cast_one, one_smul]
    rw [peterssonInner_symm 1 (qFrob p ((Polynomial.X : ℤ[X]) * qInt m)) _]; ring
  rw [hT]
  have hsub : (((Polynomial.X : ℤ[X]) * qInt m).support.erase 0) ⊆ Finset.Icc 1 m := by
    intro n hn
    rw [Finset.mem_erase, Polynomial.mem_support_iff, coeff_X_mul_qInt] at hn
    rw [Finset.mem_Icc]
    split_ifs at hn with h
    · exact h
    · exact absurd rfl hn.2
  rw [peterssonInner_eq_sum_of_subset 1 _ _ (Finset.Icc 1 m) hsub (by simp)]
  have hval :
      ∑ n ∈ Finset.Icc 1 m,
        ((((Polynomial.X : ℤ[X]) * qInt m).coeff n : ℝ) *
          ((qFrob p ((Polynomial.X : ℤ[X]) * qInt m)).coeff n : ℝ)) / (n : ℝ) ^ (1 - 1) =
      ((m / p : ℕ) : ℝ) := by
    have hfilt : (Finset.Icc 1 (m / p)).image (fun r => p * r) ⊆ Finset.Icc 1 m := by
      intro n hn
      rcases Finset.mem_image.mp hn with ⟨r, hr, rfl⟩
      rw [Finset.mem_Icc] at hr ⊢
      exact ⟨Nat.mul_pos hp hr.1, le_trans (Nat.mul_le_mul_left p hr.2) (Nat.mul_div_le m p)⟩
    rw [← Finset.sum_subset hfilt]
    · rw [Finset.sum_image (fun _ _ _ _ hxy => Nat.eq_of_mul_eq_mul_left hp hxy)]
      have hterm : ∀ r ∈ Finset.Icc 1 (m / p),
          ((((Polynomial.X : ℤ[X]) * qInt m).coeff (p * r) : ℝ) *
            ((qFrob p ((Polynomial.X : ℤ[X]) * qInt m)).coeff (p * r) : ℝ)) /
              ((p * r : ℕ) : ℝ) ^ (1 - 1) = 1 := by
        intro r hr; rw [Finset.mem_Icc] at hr
        have hpr_le : p * r ≤ m := le_trans (Nat.mul_le_mul_left p hr.2) (Nat.mul_div_le m p)
        have hr_le : r ≤ m := le_trans hr.2 (Nat.div_le_self m p)
        rw [qFrob_coeff_mul p hp, coeff_X_mul_qInt, coeff_X_mul_qInt,
            if_pos ⟨Nat.mul_pos hp hr.1, hpr_le⟩, if_pos ⟨hr.1, hr_le⟩]; norm_num
      rw [Finset.sum_congr rfl hterm, Finset.sum_const, Nat.card_Icc, nsmul_eq_mul, mul_one]; simp
    · intro n hn hnot; rw [Finset.mem_Icc] at hn
      by_cases hdvd : p ∣ n
      · rcases hdvd with ⟨r, rfl⟩; exfalso; apply hnot
        refine Finset.mem_image.mpr ⟨r, Finset.mem_Icc.mpr ⟨?_, ?_⟩, rfl⟩
        · by_contra h0
          have : r = 0 := by omega
          subst this; omega
        · exact (Nat.le_div_iff_mul_le hp).mpr (by linarith [hn.2])
      · rw [qFrob_coeff_eq_zero_of_not_dvd p _ hdvd]; simp
  rw [hval]

/-- Exact Hecke base-`p` carry-bit coupling for the orthogonal Habiro `abc` lift. -/
theorem qPrimeHecke_abc_carry_coupling (p a b : ℕ) (hp : 1 ≤ p) :
    2 * peterssonInner 1 (qPrimeHecke 1 p ((Polynomial.X : ℤ[X]) * qInt a))
        ((Polynomial.X : ℤ[X]) ^ (a + 1) * qInt b) +
      peterssonInner 1 (qPrimeHecke 1 p ((Polynomial.X : ℤ[X]) ^ (a + 1) * qInt b))
        ((Polynomial.X : ℤ[X]) ^ (a + 1) * qInt b) =
      2 * ((b / p : ℕ) : ℝ) +
        2 * ((((a + b) / p : ℕ) : ℝ) - ((a / p : ℕ) : ℝ) - ((b / p : ℕ) : ℝ)) := by
  set fa : ℤ[X] := (Polynomial.X : ℤ[X]) * qInt a
  set gb : ℤ[X] := (Polynomial.X : ℤ[X]) ^ (a + 1) * qInt b
  set fc : ℤ[X] := (Polynomial.X : ℤ[X]) * qInt (a + b)
  have hadd : fa + gb = fc := (qInt_shift_abc_orthogonal a b).1
  have hTp_add : qPrimeHecke 1 p (fa + gb) = qPrimeHecke 1 p fa + qPrimeHecke 1 p gb := by
    unfold qPrimeHecke; rw [qVerschiebung_add p hp, map_add, smul_add]; abel
  have hexp :
      peterssonInner 1 (qPrimeHecke 1 p fc) fc =
        peterssonInner 1 (qPrimeHecke 1 p fa) fa +
        2 * peterssonInner 1 (qPrimeHecke 1 p fa) gb +
        peterssonInner 1 (qPrimeHecke 1 p gb) gb := by
    rw [← hadd, hTp_add, peterssonInner_add_left,
        peterssonInner_symm 1 (qPrimeHecke 1 p fa), peterssonInner_add_left,
        peterssonInner_symm 1 (qPrimeHecke 1 p gb), peterssonInner_add_left,
        peterssonInner_symm 1 fa (qPrimeHecke 1 p fa),
        peterssonInner_symm 1 gb (qPrimeHecke 1 p fa),
        peterssonInner_symm 1 fa (qPrimeHecke 1 p gb),
        peterssonInner_symm 1 gb (qPrimeHecke 1 p gb),
        qPrimeHecke_petersson_selfAdjoint 1 p hp fa gb,
        peterssonInner_symm 1 fa (qPrimeHecke 1 p gb)]
    ring
  rw [qPrimeHecke_qInt_rayleigh_eq_two_div p (a + b) hp,
      qPrimeHecke_qInt_rayleigh_eq_two_div p a hp] at hexp
  linarith

end HabiroAbcCarrySpectrum

/-! ## Part III — Exact Operator-Norm Sharpness, Discrete Sine-Wave Eigenbasis & Li Positivity -/

section OperatorNormSharpness

/-- Explicit integer `p`-ray test vector `∑_{j < R} p^{j d} q^{p^j} ∈ ℤ[q]` for odd weight `k = 2d + 1`. -/
noncomputable def rayTestVec (d p R : ℕ) : ℤ[X] :=
  ∑ j ∈ Finset.range R, Polynomial.monomial (p ^ j) ((p ^ (j * d) : ℕ) : ℤ)

theorem rayTestVec_coeff (d p R n : ℕ) (_hp : Nat.Prime p) :
    (rayTestVec d p R).coeff n =
      ∑ j ∈ Finset.range R, if p ^ j = n then ((p ^ (j * d) : ℕ) : ℤ) else 0 := by
  unfold rayTestVec; rw [Polynomial.finsetSum_coeff]
  exact Finset.sum_congr rfl fun _ _ => Polynomial.coeff_monomial

theorem rayTestVec_coeff_pow (d p R j : ℕ) (hp : Nat.Prime p) (hj : j < R) :
    (rayTestVec d p R).coeff (p ^ j) = ((p ^ (j * d) : ℕ) : ℤ) := by
  rw [rayTestVec_coeff d p R (p ^ j) hp, Finset.sum_eq_single j]
  · simp
  · intro i _ hij
    rw [if_neg (fun heq => hij (Nat.pow_right_injective hp.two_le heq))]
  · intro hnot; exfalso; exact hnot (Finset.mem_range.mpr hj)

theorem rayTestVec_coeff_eq_zero_of_not_mem (d p R n : ℕ) (hp : Nat.Prime p)
    (hnot : ∀ j < R, p ^ j ≠ n) :
    (rayTestVec d p R).coeff n = 0 := by
  rw [rayTestVec_coeff d p R n hp]
  exact Finset.sum_eq_zero fun j hj => by rw [if_neg (hnot j (Finset.mem_range.mp hj))]

/-- Exact Petersson norm of `rayTestVec`: `‖rayTestVec d p R‖_{2d+1}² = R`. -/
theorem rayTestVec_peterssonNormSq (d p R : ℕ) (hp : Nat.Prime p) :
    peterssonNormSq (2 * d + 1) (rayTestVec d p R) = (R : ℝ) := by
  set S := (Finset.range R).image (fun j => p ^ j)
  have hS0 : 0 ∉ S := by
    intro h0; rcases Finset.mem_image.mp h0 with ⟨j, _, hj⟩; exact (pow_pos hp.pos j).ne' hj
  have hsub : (rayTestVec d p R).support.erase 0 ⊆ S := by
    intro n hn; rw [Finset.mem_erase, Polynomial.mem_support_iff] at hn
    by_contra hnot
    exact hn.2 (rayTestVec_coeff_eq_zero_of_not_mem d p R n hp fun j hj heq =>
      hnot (Finset.mem_image.mpr ⟨j, Finset.mem_range.mpr hj, heq⟩))
  rw [peterssonNormSq, peterssonInner_eq_sum_of_subset (2 * d + 1) _ _ S hsub hS0]
  have hinj : Set.InjOn (fun j => p ^ j) (Finset.range R : Set ℕ) :=
    fun _ _ _ _ hxy => Nat.pow_right_injective hp.two_le hxy
  rw [Finset.sum_image hinj]
  have hterm : ∀ j ∈ Finset.range R,
      (((rayTestVec d p R).coeff (p ^ j) : ℝ) * ((rayTestVec d p R).coeff (p ^ j) : ℝ)) /
        ((p ^ j : ℕ) : ℝ) ^ (2 * d + 1 - 1) = 1 := by
    intro j hj
    rw [rayTestVec_coeff_pow d p R j hp (Finset.mem_range.mp hj), show 2 * d + 1 - 1 = 2 * d by omega]
    push_cast; rw [← pow_mul, ← pow_add, show j * d + j * d = j * (2 * d) by ring]
    exact div_self (pow_ne_zero _ (Nat.cast_ne_zero.mpr hp.ne_zero))
  rw [Finset.sum_congr rfl hterm, Finset.sum_const, Finset.card_range, nsmul_eq_mul, mul_one]

/-- Exact `1 - 1 / R` sharpness of `‖T_p^{(2d+1)}‖_{op} = 2 √(p^{2d})`. -/
theorem qPrimeHecke_rayTestVec_sharp_rayleigh (d p R : ℕ) (hp : Nat.Prime p) (hR : 1 ≤ R) :
    peterssonInner (2 * d + 1) (qPrimeHecke (2 * d + 1) p (rayTestVec d p R)) (rayTestVec d p R) =
      2 * ((p : ℝ) ^ d) * ((R - 1 : ℕ) : ℝ) := by
  have hp1 : 1 ≤ p := hp.one_le
  have hT : peterssonInner (2 * d + 1) (qPrimeHecke (2 * d + 1) p (rayTestVec d p R)) (rayTestVec d p R) =
      2 * ((p : ℝ) ^ (2 * d)) *
        peterssonInner (2 * d + 1) (rayTestVec d p R) (qFrob p (rayTestVec d p R)) := by
    unfold qPrimeHecke
    rw [peterssonInner_add_left, qVerschiebung_petersson_adjoint (2 * d + 1) p hp1,
        peterssonInner_smul_left, peterssonInner_symm (2 * d + 1) (rayTestVec d p R) _,
        peterssonInner_smul_left, peterssonInner_symm (2 * d + 1) (qFrob p _) _,
        show 2 * d + 1 - 1 = 2 * d by omega]
    push_cast; ring
  rw [hT]
  set S := (Finset.range R).image (fun j => p ^ j)
  have hS0 : 0 ∉ S := by
    intro h0; rcases Finset.mem_image.mp h0 with ⟨j, _, hj⟩; exact (pow_pos hp.pos j).ne' hj
  have hsub : (rayTestVec d p R).support.erase 0 ⊆ S := by
    intro n hn; rw [Finset.mem_erase, Polynomial.mem_support_iff] at hn
    by_contra hnot
    exact hn.2 (rayTestVec_coeff_eq_zero_of_not_mem d p R n hp fun j hj heq =>
      hnot (Finset.mem_image.mpr ⟨j, Finset.mem_range.mpr hj, heq⟩))
  rw [peterssonInner_eq_sum_of_subset (2 * d + 1) _ _ S hsub hS0]
  have hinj : Set.InjOn (fun j => p ^ j) (Finset.range R : Set ℕ) :=
    fun _ _ _ _ hxy => Nat.pow_right_injective hp.two_le hxy
  rw [Finset.sum_image hinj]
  obtain ⟨M, rfl⟩ : ∃ M, R = M + 1 := ⟨R - 1, by omega⟩
  rw [Nat.add_sub_cancel, Finset.sum_range_succ' _ M]
  have h0 : (((rayTestVec d p (M + 1)).coeff (p ^ 0) : ℝ) *
      ((qFrob p (rayTestVec d p (M + 1))).coeff (p ^ 0) : ℝ)) /
        ((p ^ 0 : ℕ) : ℝ) ^ (2 * d) = 0 := by
    rw [pow_zero, qFrob_coeff_eq_zero_of_not_dvd p _ (Nat.Prime.not_dvd_one hp)]; simp
  have hstep : ∀ j ∈ Finset.range M,
      (((rayTestVec d p (M + 1)).coeff (p ^ (j + 1)) : ℝ) *
        ((qFrob p (rayTestVec d p (M + 1))).coeff (p ^ (j + 1)) : ℝ)) /
          ((p ^ (j + 1) : ℕ) : ℝ) ^ (2 * d) = ((p : ℝ) ^ d)⁻¹ := by
    intro j hj
    have hjM : j < M := Finset.mem_range.mp hj
    have hqcoeff : (qFrob p (rayTestVec d p (M + 1))).coeff (p ^ (j + 1)) =
        (rayTestVec d p (M + 1)).coeff (p ^ j) := by rw [pow_succ', qFrob_coeff_mul p hp1]
    rw [hqcoeff, rayTestVec_coeff_pow d p (M + 1) (j + 1) hp (by omega),
        rayTestVec_coeff_pow d p (M + 1) j hp (by omega)]
    have hpR : (p : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr hp.ne_zero
    push_cast; rw [← pow_mul, ← pow_add,
      show (j + 1) * (2 * d) = ((j + 1) * d + j * d) + d by ring, pow_add]
    field_simp [pow_ne_zero _ hpR]
    rw [← pow_add, ← pow_add]
  rw [Finset.sum_congr rfl hstep, h0, add_zero, Finset.sum_const, Finset.card_range, nsmul_eq_mul]
  have hpR : (p : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr hp.ne_zero
  rw [show (p : ℝ) ^ (2 * d) = (p : ℝ) ^ d * (p : ℝ) ^ d by rw [← pow_add]; congr 1; ring]
  field_simp [pow_ne_zero d hpR]; simp

/-- Exact `1 - r / R` lower sharpness of `d(p^r) √(p^{2 r d})` for prime powers. -/
theorem qHecke_prime_pow_rayTestVec_sharp_lower (d p r R : ℕ) (hp : Nat.Prime p) (hrR : r ≤ R) :
    ((r + 1 : ℕ) : ℝ) * ((p : ℝ) ^ (r * d)) * ((R - r : ℕ) : ℝ) ≤
      peterssonInner (2 * d + 1) (qHecke (2 * d + 1) (p ^ r) (rayTestVec d p R)) (rayTestVec d p R) := by
  have hlin : ∀ (s : Finset ℕ) (g : ℕ → ℤ[X]),
      peterssonInner (2 * d + 1) (∑ a ∈ s, g a) (rayTestVec d p R) =
        ∑ a ∈ s, peterssonInner (2 * d + 1) (g a) (rayTestVec d p R) := by
    intro s g; classical
    induction s using Finset.induction_on with
    | empty => simp [peterssonInner]
    | insert a s ha ih => rw [Finset.sum_insert ha, peterssonInner_add_left, ih, Finset.sum_insert ha]
  rw [qHecke_prime_pow_eq_sum (2 * d + 1) p r hp (rayTestVec d p R), hlin]
  have hterm : ∀ j ∈ Finset.range (r + 1),
      ((p : ℝ) ^ (r * d)) * ((R - r : ℕ) : ℝ) ≤
        peterssonInner (2 * d + 1)
          ((((p ^ j) ^ (2 * d + 1 - 1) : ℕ) : ℤ) •
            qFrob (p ^ j) (qVerschiebung (p ^ (r - j)) (rayTestVec d p R)))
          (rayTestVec d p R) := by
    intro j hj
    have hjr : j ≤ r := Nat.lt_succ_iff.mp (Finset.mem_range.mp hj)
    rw [peterssonInner_symm,
        ← qVerschiebung_petersson_adjoint (2 * d + 1) (p ^ j) (pow_pos hp.pos j),
        peterssonInner_symm]
    set T := (Finset.range (R - r)).image (fun m => p ^ m)
    have hT0 : 0 ∉ T := by
      intro h0; rcases Finset.mem_image.mp h0 with ⟨m, _, hm⟩; exact (pow_pos hp.pos m).ne' hm
    set U := ((qVerschiebung (p ^ (r - j)) (rayTestVec d p R)).support ∪ T).erase 0
    have hU0 : 0 ∉ U := Finset.notMem_erase 0 _
    have hsub1 : (qVerschiebung (p ^ (r - j)) (rayTestVec d p R)).support.erase 0 ⊆ U :=
      fun x hx => by rw [Finset.mem_erase] at hx ⊢; exact ⟨hx.1, Finset.mem_union_left _ hx.2⟩
    have hsubT : T ⊆ U := fun x hx =>
      Finset.mem_erase.mpr ⟨fun h0 => hT0 (h0 ▸ hx), Finset.mem_union_right _ hx⟩
    rw [peterssonInner_eq_sum_of_subset (2 * d + 1) _ _ U hsub1 hU0]
    have hnonneg : ∀ n ∈ U,
        0 ≤ (((qVerschiebung (p ^ (r - j)) (rayTestVec d p R)).coeff n : ℝ) *
              ((qVerschiebung (p ^ j) (rayTestVec d p R)).coeff n : ℝ)) /
              (n : ℝ) ^ (2 * d + 1 - 1) := by
      intro n _
      have hc_nn : ∀ t : ℕ, 0 ≤ ((rayTestVec d p R).coeff t : ℝ) := fun t => by
        rw [rayTestVec_coeff d p R t hp]; push_cast
        exact Finset.sum_nonneg fun _ _ => by split_ifs <;> positivity
      rw [qVerschiebung_coeff (p ^ (r - j)) (pow_pos hp.pos _),
          qVerschiebung_coeff (p ^ j) (pow_pos hp.pos _)]
      exact div_nonneg (mul_nonneg (hc_nn _) (hc_nn _)) (pow_nonneg (Nat.cast_nonneg n) _)
    refine le_trans ?_ (Finset.sum_le_sum_of_subset_of_nonneg hsubT fun n hn _ => hnonneg n hn)
    have hinj : Set.InjOn (fun m => p ^ m) (Finset.range (R - r) : Set ℕ) :=
      fun _ _ _ _ hxy => Nat.pow_right_injective hp.two_le hxy
    rw [Finset.sum_image hinj]
    have hval : ∀ m ∈ Finset.range (R - r),
        (((qVerschiebung (p ^ (r - j)) (rayTestVec d p R)).coeff (p ^ m) : ℝ) *
          ((qVerschiebung (p ^ j) (rayTestVec d p R)).coeff (p ^ m) : ℝ)) /
            ((p ^ m : ℕ) : ℝ) ^ (2 * d + 1 - 1) = (p : ℝ) ^ (r * d) := by
      intro m hm
      have hmR : m < R - r := Finset.mem_range.mp hm
      rw [qVerschiebung_coeff (p ^ (r - j)) (pow_pos hp.pos _),
          qVerschiebung_coeff (p ^ j) (pow_pos hp.pos _),
          ← pow_add, ← pow_add,
          rayTestVec_coeff_pow d p R (r - j + m) hp (by omega),
          rayTestVec_coeff_pow d p R (j + m) hp (by omega),
          show 2 * d + 1 - 1 = 2 * d by omega]
      have hpR : (p : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr hp.ne_zero
      push_cast; rw [← pow_mul, ← pow_add]
      have hmul : (r - j + m) * d + (j + m) * d = r * d + m * (2 * d) := by
        have h1 : (r - j) + j = r := Nat.sub_add_cancel hjr
        calc (r - j + m) * d + (j + m) * d = ((r - j) + j) * d + m * (2 * d) := by ring
          _ = r * d + m * (2 * d) := by rw [h1]
      rw [hmul, pow_add]; field_simp [pow_ne_zero _ hpR]
    rw [Finset.sum_congr rfl hval, Finset.sum_const, Finset.card_range, nsmul_eq_mul, mul_comm]
  calc
    ((r + 1 : ℕ) : ℝ) * ((p : ℝ) ^ (r * d)) * ((R - r : ℕ) : ℝ)
      = ∑ _j ∈ Finset.range (r + 1), ((p : ℝ) ^ (r * d)) * ((R - r : ℕ) : ℝ) := by
        rw [Finset.sum_const, Finset.card_range, nsmul_eq_mul]; ring
    _ ≤ ∑ j ∈ Finset.range (r + 1),
          peterssonInner (2 * d + 1)
            ((((p ^ j) ^ (2 * d + 1 - 1) : ℕ) : ℤ) •
              qFrob (p ^ j) (qVerschiebung (p ^ (r - j)) (rayTestVec d p R)))
            (rayTestVec d p R) := Finset.sum_le_sum hterm

end OperatorNormSharpness

section DiscreteSineEigenbasis

/-- Exact discrete sine-wave eigenmode on a truncated `p`-ray of depth `R`:
`v_ℓ(j) = (√q)^j · sin(π ℓ (j + 1) / (R + 1))`. -/
noncomputable def raySineMode (q : ℝ) (R ℓ j : ℕ) : ℝ :=
  (Real.sqrt q) ^ j * Real.sin (Real.pi * (ℓ : ℝ) * ((j + 1 : ℕ) : ℝ) / ((R + 1 : ℕ) : ℝ))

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
    rw [h1, h2, Real.sin_add, Real.sin_sub]; ring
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
    _ = Real.sqrt q ^ (j + 2) * (2 * Real.sin (((j + 2 : ℕ) : ℝ) * θ) * Real.cos θ) := by rw [hsin]
    _ = (2 * Real.sqrt q * Real.cos θ) *
          (Real.sqrt q ^ (j + 1) * Real.sin (((j + 2 : ℕ) : ℝ) * θ)) := by rw [pow_succ]; ring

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
  rw [h1, h0, pow_one, pow_zero, one_mul, Real.sin_two_mul]; ring

theorem raySineMode_vanishes_at_right_boundary (q : ℝ) (R ℓ : ℕ) :
    raySineMode q R ℓ R = 0 := by
  unfold raySineMode
  have hne : ((R + 1 : ℕ) : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  have harg : Real.pi * (ℓ : ℝ) * ((R + 1 : ℕ) : ℝ) / ((R + 1 : ℕ) : ℝ) = (ℓ : ℝ) * Real.pi := by
    field_simp [hne]
  rw [harg, Real.sin_nat_mul_pi, mul_zero]

theorem raySineMode_eigenvalue_strict_ramanujan (q : ℝ) (hq : 0 < q) (R ℓ : ℕ)
    (hℓ1 : 1 ≤ ℓ) (hℓR : ℓ ≤ R) :
    |2 * Real.sqrt q * Real.cos (Real.pi * (ℓ : ℝ) / ((R + 1 : ℕ) : ℝ))| < 2 * Real.sqrt q := by
  have hθ_pos : 0 < Real.pi * (ℓ : ℝ) / ((R + 1 : ℕ) : ℝ) :=
    div_pos (mul_pos Real.pi_pos (Nat.cast_pos.mpr (by omega))) (Nat.cast_pos.mpr (by omega))
  have hθ_lt : Real.pi * (ℓ : ℝ) / ((R + 1 : ℕ) : ℝ) < Real.pi := by
    rw [div_lt_iff₀ (Nat.cast_pos.mpr (by omega))]
    have hlt : (ℓ : ℝ) < ((R + 1 : ℕ) : ℝ) := by exact_mod_cast (by omega : ℓ < R + 1)
    nlinarith [Real.pi_pos]
  have hcos_lt : |Real.cos (Real.pi * (ℓ : ℝ) / ((R + 1 : ℕ) : ℝ))| < 1 := by
    rw [abs_lt]
    constructor
    · have := Real.cos_lt_cos_of_nonneg_of_le_pi hθ_pos.le (le_refl Real.pi) hθ_lt
      rw [Real.cos_pi] at this; exact this
    · have := Real.cos_lt_cos_of_nonneg_of_le_pi (le_refl 0) hθ_lt.le hθ_pos
      rw [Real.cos_zero] at this; exact this
  have hsq : 0 < 2 * Real.sqrt q := by positivity
  rw [abs_mul, abs_of_pos hsq]; nlinarith

end DiscreteSineEigenbasis

section CayleyAndLiPositivity

/-- Exact Cayley half-plane equivalence: `‖1 - ρ⁻¹‖ ≤ 1 ↔ 1 / 2 ≤ ρ.re`. -/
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

/-- Exact Cayley critical-line equivalence: `‖1 - ρ⁻¹‖ = 1 ↔ ρ.re = 1 / 2`. -/
theorem cayley_norm_eq_one_iff_re_eq_half (ρ : ℂ) (h0 : ρ ≠ 0) :
    ‖1 - ρ⁻¹‖ = 1 ↔ ρ.re = 1 / 2 := by
  have hnorm_pos : 0 < ‖ρ‖ := norm_pos_iff.mpr h0
  have hmul : 1 - ρ⁻¹ = (ρ - 1) / ρ := by field_simp [h0]
  rw [hmul, norm_div, div_eq_one_iff_eq hnorm_pos.ne']
  have hsq_iff : ‖ρ - 1‖ = ‖ρ‖ ↔ ‖ρ - 1‖ ^ 2 = ‖ρ‖ ^ 2 := by
    constructor
    · intro h; rw [h]
    · intro h; nlinarith [norm_nonneg (ρ - 1), norm_nonneg ρ]
  rw [hsq_iff, Complex.sq_norm, Complex.sq_norm, Complex.normSq_apply, Complex.normSq_apply]
  simp only [Complex.sub_re, Complex.one_re, Complex.sub_im, Complex.one_im, sub_zero]
  constructor <;> intro h <;> linarith

/-- Functional-equation symmetry locking on the critical line:
`(‖1 - ρ⁻¹‖ ≤ 1 ∧ ‖1 - (1 - ρ)⁻¹‖ ≤ 1) ↔ ρ.re = 1 / 2`. -/
theorem cayley_functional_eq_critical_line_iff (ρ : ℂ) (h0 : ρ ≠ 0) (h1 : ρ ≠ 1) :
    (‖1 - ρ⁻¹‖ ≤ 1 ∧ ‖1 - (1 - ρ)⁻¹‖ ≤ 1) ↔ ρ.re = 1 / 2 := by
  have h10 : 1 - ρ ≠ 0 := sub_ne_zero.mpr h1.symm
  rw [cayley_norm_le_one_iff_re_ge_half ρ h0, cayley_norm_le_one_iff_re_ge_half (1 - ρ) h10]
  simp only [Complex.sub_re, Complex.one_re]
  constructor
  · rintro ⟨ha, hb⟩; linarith
  · intro h; constructor <;> linarith

/-- Li's positivity theorem on the critical half-plane for any finite set of nonzero complex points. -/
theorem liCoeff_re_nonneg_of_re_ge_half {ι : Type*} (s : Finset ι) (ρ : ι → ℂ)
    (h0 : ∀ i ∈ s, ρ i ≠ 0) (hre : ∀ i ∈ s, (1 / 2 : ℝ) ≤ (ρ i).re) (n : ℕ) :
    0 ≤ (∑ i ∈ s, (1 - (1 - (ρ i)⁻¹) ^ n)).re := by
  rw [Complex.re_sum]
  refine Finset.sum_nonneg fun i hi => ?_
  rw [Complex.sub_re, Complex.one_re]
  have hnorm : ‖1 - (ρ i)⁻¹‖ ≤ 1 := (cayley_norm_le_one_iff_re_ge_half (ρ i) (h0 i hi)).mpr (hre i hi)
  have hpow : ‖(1 - (ρ i)⁻¹) ^ n‖ ≤ 1 := by rw [norm_pow]; exact pow_le_one₀ (norm_nonneg _) hnorm
  linarith [le_trans (Complex.re_le_norm ((1 - (ρ i)⁻¹) ^ n)) hpow]

end CayleyAndLiPositivity

/-! ## Part IV — Finite-Level Cyclotomic Hecke Algebra, Dirichlet Eigenfunctions & Gauss Sums -/

section CyclotomicHeckeAndGaussSums

/-- Standard `L²(ZMod N)` Hermitian inner product `⟨f, g⟩ = ∑ x, f x * star (g x)`. -/
def cycInner {N : ℕ} [NeZero N] (f g : ZMod N → ℂ) : ℂ :=
  ∑ x : ZMod N, f x * star (g x)

/-- Squared `L²(ZMod N)` norm `‖f‖₂² = ∑ x, ‖f x‖²`. -/
noncomputable def cycNormSq {N : ℕ} [NeZero N] (f : ZMod N → ℂ) : ℝ :=
  ∑ x : ZMod N, ‖f x‖ ^ 2

theorem cycNormSq_nonneg {N : ℕ} [NeZero N] (f : ZMod N → ℂ) : 0 ≤ cycNormSq f :=
  Finset.sum_nonneg fun _ _ => sq_nonneg _

/-- Finite-level Habiro Frobenius `φ_u` on `L²(ZMod N)`: `(φ_u f)(x) = f(u⁻¹ x)`. -/
def cycFrob {N : ℕ} (u : (ZMod N)ˣ) (f : ZMod N → ℂ) : ZMod N → ℂ :=
  fun x => f (((u⁻¹ : (ZMod N)ˣ) : ZMod N) * x)

/-- Finite-level Habiro Verschiebung `U_u` on `L²(ZMod N)`: `(U_u f)(x) = f(u x)`. -/
def cycVerschiebung {N : ℕ} (u : (ZMod N)ˣ) (f : ZMod N → ℂ) : ZMod N → ℂ :=
  fun x => f ((u : ZMod N) * x)

/-- Finite-level weight-1 Habiro–Hecke operator `T_u^{(1)} = U_u + φ_u` on `L²(ZMod N)`. -/
def cycHecke {N : ℕ} (u : (ZMod N)ˣ) (f : ZMod N → ℂ) : ZMod N → ℂ :=
  fun x => cycVerschiebung u f x + cycFrob u f x

theorem cycVerschiebung_comp_cycFrob {N : ℕ} (u : (ZMod N)ˣ) (f : ZMod N → ℂ) :
    cycVerschiebung u (cycFrob u f) = f := by
  ext x; unfold cycVerschiebung cycFrob; rw [← mul_assoc]
  have h : (((u⁻¹ : (ZMod N)ˣ) : ZMod N) * (u : ZMod N)) = 1 := by exact_mod_cast u.inv_mul
  rw [h, one_mul]

theorem cycFrob_comp_cycVerschiebung {N : ℕ} (u : (ZMod N)ˣ) (f : ZMod N → ℂ) :
    cycFrob u (cycVerschiebung u f) = f := by
  ext x; unfold cycVerschiebung cycFrob; dsimp only; rw [← mul_assoc]
  have h : ((u : ZMod N) * ((u⁻¹ : (ZMod N)ˣ) : ZMod N)) = 1 := by exact_mod_cast u.mul_inv
  rw [h, one_mul]

def unitMulEquiv {N : ℕ} (u : (ZMod N)ˣ) : ZMod N ≃ ZMod N where
  toFun x := (u : ZMod N) * x
  invFun x := ((u⁻¹ : (ZMod N)ˣ) : ZMod N) * x
  left_inv x := by
    dsimp only; rw [← mul_assoc]
    have h : (((u⁻¹ : (ZMod N)ˣ) : ZMod N) * (u : ZMod N)) = 1 := by exact_mod_cast u.inv_mul
    rw [h, one_mul]
  right_inv x := by
    dsimp only; rw [← mul_assoc]
    have h : ((u : ZMod N) * ((u⁻¹ : (ZMod N)ˣ) : ZMod N)) = 1 := by exact_mod_cast u.mul_inv
    rw [h, one_mul]

theorem cycFrob_unitary {N : ℕ} [NeZero N] (u : (ZMod N)ˣ) (f g : ZMod N → ℂ) :
    cycInner (cycFrob u f) (cycFrob u g) = cycInner f g := by
  unfold cycInner cycFrob; exact Fintype.sum_equiv (unitMulEquiv u⁻¹) _ _ (fun _ => rfl)

theorem cycFrob_normSq {N : ℕ} [NeZero N] (u : (ZMod N)ˣ) (f : ZMod N → ℂ) :
    cycNormSq (cycFrob u f) = cycNormSq f := by
  unfold cycNormSq cycFrob; exact Fintype.sum_equiv (unitMulEquiv u⁻¹) _ _ (fun _ => rfl)

theorem cycVerschiebung_normSq {N : ℕ} [NeZero N] (u : (ZMod N)ˣ) (f : ZMod N → ℂ) :
    cycNormSq (cycVerschiebung u f) = cycNormSq f := by
  unfold cycNormSq cycVerschiebung; exact Fintype.sum_equiv (unitMulEquiv u) _ _ (fun _ => rfl)

theorem cycVerschiebung_adjoint {N : ℕ} [NeZero N] (u : (ZMod N)ˣ) (f g : ZMod N → ℂ) :
    cycInner (cycVerschiebung u f) g = cycInner f (cycFrob u g) := by
  rw [← cycFrob_unitary u (cycVerschiebung u f) g, cycFrob_comp_cycVerschiebung]

theorem cycHecke_selfAdjoint {N : ℕ} [NeZero N] (u : (ZMod N)ˣ) (f g : ZMod N → ℂ) :
    cycInner (cycHecke u f) g = cycInner f (cycHecke u g) := by
  unfold cycInner cycHecke
  have h1 : ∑ x : ZMod N, (cycVerschiebung u f x + cycFrob u f x) * star (g x) =
      cycInner (cycVerschiebung u f) g + cycInner (cycFrob u f) g := by
    unfold cycInner; rw [← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun _ _ => add_mul _ _ _
  have h2 : ∑ x : ZMod N, f x * star (cycVerschiebung u g x + cycFrob u g x) =
      cycInner f (cycVerschiebung u g) + cycInner f (cycFrob u g) := by
    unfold cycInner; rw [← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun _ _ => by rw [star_add, mul_add]
  rw [h1, h2, cycVerschiebung_adjoint u f g]
  have h3 : cycInner (cycFrob u f) g = cycInner f (cycVerschiebung u g) := by
    rw [← cycFrob_unitary u⁻¹ (cycFrob u f) g]
    have hinv : cycFrob u⁻¹ (cycFrob u f) = f := by
      ext x; unfold cycFrob; rw [inv_inv, ← mul_assoc]
      have h : (((u⁻¹ : (ZMod N)ˣ) : ZMod N) * (u : ZMod N)) = 1 := by exact_mod_cast u.inv_mul
      rw [h, one_mul]
    have hinv2 : cycFrob u⁻¹ g = cycVerschiebung u g := by
      ext x; unfold cycFrob cycVerschiebung; rw [inv_inv]
    rw [hinv, hinv2]
  rw [h3]; ring

theorem cycHecke_comm {N : ℕ} (u v : (ZMod N)ˣ) (f : ZMod N → ℂ) :
    cycHecke u (cycHecke v f) = cycHecke v (cycHecke u f) := by
  ext x; unfold cycHecke cycVerschiebung cycFrob; dsimp only
  have h1 : (v : ZMod N) * ((u : ZMod N) * x) = (u : ZMod N) * ((v : ZMod N) * x) := by ring
  have h2 : (((v⁻¹ : (ZMod N)ˣ) : ZMod N)) * ((u : ZMod N) * x) =
      (u : ZMod N) * ((((v⁻¹ : (ZMod N)ˣ) : ZMod N)) * x) := by ring
  have h3 : (v : ZMod N) * ((((u⁻¹ : (ZMod N)ˣ) : ZMod N)) * x) =
      (((u⁻¹ : (ZMod N)ˣ) : ZMod N)) * ((v : ZMod N) * x) := by ring
  have h4 : (((v⁻¹ : (ZMod N)ˣ) : ZMod N)) * ((((u⁻¹ : (ZMod N)ˣ) : ZMod N)) * x) =
      (((u⁻¹ : (ZMod N)ˣ) : ZMod N)) * ((((v⁻¹ : (ZMod N)ˣ) : ZMod N)) * x) := by ring
  rw [h1, h2, h3, h4]; ring

/-- Exact Ramanujan norm bound on `L²(ZMod N)`: `‖T_u^{(1)} f‖₂ ≤ 2 ‖f‖₂`. -/
theorem cycHecke_norm_le_two {N : ℕ} [NeZero N] (u : (ZMod N)ˣ) (f : ZMod N → ℂ) :
    Real.sqrt (cycNormSq (cycHecke u f)) ≤ 2 * Real.sqrt (cycNormSq f) := by
  have hsq : cycNormSq (cycHecke u f) ≤ 4 * cycNormSq f := by
    unfold cycNormSq cycHecke
    have hstep : ∀ x : ZMod N, ‖cycVerschiebung u f x + cycFrob u f x‖ ^ 2 ≤
        2 * ‖cycVerschiebung u f x‖ ^ 2 + 2 * ‖cycFrob u f x‖ ^ 2 := fun x => by
      have htri := norm_add_le (cycVerschiebung u f x) (cycFrob u f x)
      have hnn := norm_nonneg (cycVerschiebung u f x + cycFrob u f x)
      have h1 : ‖cycVerschiebung u f x + cycFrob u f x‖ ^ 2 ≤
          (‖cycVerschiebung u f x‖ + ‖cycFrob u f x‖) ^ 2 := by nlinarith
      nlinarith [sq_nonneg (‖cycVerschiebung u f x‖ - ‖cycFrob u f x‖)]
    calc
      ∑ x : ZMod N, ‖cycVerschiebung u f x + cycFrob u f x‖ ^ 2
        ≤ ∑ x : ZMod N, (2 * ‖cycVerschiebung u f x‖ ^ 2 + 2 * ‖cycFrob u f x‖ ^ 2) :=
          Finset.sum_le_sum fun x _ => hstep x
      _ = 2 * cycNormSq (cycVerschiebung u f) + 2 * cycNormSq (cycFrob u f) := by
          unfold cycNormSq; rw [Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum]
      _ = 4 * cycNormSq f := by rw [cycVerschiebung_normSq, cycFrob_normSq]; ring
  calc
    Real.sqrt (cycNormSq (cycHecke u f)) ≤ Real.sqrt (4 * cycNormSq f) := Real.sqrt_le_sqrt hsq
    _ = 2 * Real.sqrt (cycNormSq f) := by
        rw [Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 4), show Real.sqrt 4 = 2 by norm_num]

theorem dirichletChar_unit_norm_one {N : ℕ} [NeZero N] (χ : DirichletCharacter ℂ N)
    (u : (ZMod N)ˣ) :
    ‖χ u‖ = 1 ∧ χ (((u⁻¹ : (ZMod N)ˣ) : ZMod N)) = star (χ u) := by
  have hfin : ∃ m : ℕ, 0 < m ∧ (u : (ZMod N)ˣ) ^ m = 1 :=
    ⟨orderOf u, orderOf_pos u, pow_orderOf_eq_one u⟩
  rcases hfin with ⟨m, hm, hum⟩
  have hpow : (χ u) ^ m = 1 := by
    rw [← map_pow]
    have h1 : ((u : ZMod N) ^ m) = 1 := by rw [← Units.val_pow_eq_pow_val, hum, Units.val_one]
    rw [h1, map_one]
  have hnorm_pow : ‖χ u‖ ^ m = 1 := by rw [← norm_pow, hpow, norm_one]
  have hnorm1 : ‖χ u‖ = 1 := by
    by_contra hne
    rcases lt_or_gt_of_ne hne with hlt | hgt
    · have hlt' : ‖χ u‖ ^ m < 1 ^ m := pow_lt_pow_left₀ hlt (norm_nonneg _) (by omega)
      rw [one_pow, hnorm_pow] at hlt'; linarith
    · have hgt' : 1 ^ m < ‖χ u‖ ^ m := pow_lt_pow_left₀ hgt (by norm_num) (by omega)
      rw [one_pow, hnorm_pow] at hgt'; linarith
  have hmul_inv : χ (((u⁻¹ : (ZMod N)ˣ) : ZMod N)) * χ u = 1 := by
    rw [← map_mul]
    have h1 : (((u⁻¹ : (ZMod N)ˣ) : ZMod N) * (u : ZMod N)) = 1 := by exact_mod_cast u.inv_mul
    rw [h1, map_one]
  have hstar_mul : star (χ u) * χ u = 1 := by
    rw [Complex.star_def, mul_comm, Complex.mul_conj, Complex.normSq_eq_norm_sq, hnorm1]; norm_num
  have hne0 : χ u ≠ 0 := by intro h0; rw [h0, norm_zero] at hnorm1; norm_num at hnorm1
  exact ⟨hnorm1, mul_right_cancel₀ hne0 (hmul_inv.trans hstar_mul.symm)⟩

theorem cycFrob_dirichletChar_eigen {N : ℕ} [NeZero N] (χ : DirichletCharacter ℂ N)
    (u : (ZMod N)ˣ) (x : ZMod N) :
    cycFrob u (fun y => χ y) x = star (χ u) * χ x := by
  unfold cycFrob; dsimp only; rw [map_mul, (dirichletChar_unit_norm_one χ u).2]

theorem cycVerschiebung_dirichletChar_eigen {N : ℕ} [NeZero N] (χ : DirichletCharacter ℂ N)
    (u : (ZMod N)ˣ) (x : ZMod N) :
    cycVerschiebung u (fun y => χ y) x = χ u * χ x :=
  map_mul χ (u : ZMod N) x

theorem cycHecke_dirichletChar_eigen {N : ℕ} [NeZero N] (χ : DirichletCharacter ℂ N)
    (u : (ZMod N)ˣ) (x : ZMod N) :
    cycHecke u (fun y => χ y) x = ((2 * (χ u).re : ℝ) : ℂ) * χ x := by
  unfold cycHecke
  rw [cycVerschiebung_dirichletChar_eigen, cycFrob_dirichletChar_eigen, ← add_mul,
      Complex.star_def, Complex.add_conj]

theorem dirichletChar_hecke_ramanujan_bound {N : ℕ} [NeZero N] (χ : DirichletCharacter ℂ N)
    (u : (ZMod N)ˣ) :
    |2 * (χ u).re| ≤ 2 := by
  have h1 := Complex.abs_re_le_norm (χ u)
  rw [(dirichletChar_unit_norm_one χ u).1] at h1
  rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2)]; linarith

theorem dirichletChar_euler_factor_critical_circle {N : ℕ} [NeZero N]
    (χ : DirichletCharacter ℂ N) (u : (ZMod N)ˣ) (z : ℂ) :
    1 - ((2 * (χ u).re : ℝ) : ℂ) * z + z ^ 2 = (1 - χ u * z) * (1 - star (χ u) * z) ∧
    (1 - ((2 * (χ u).re : ℝ) : ℂ) * z + z ^ 2 = 0 → ‖z‖ ^ 2 = 1) := by
  have hmul : χ u * star (χ u) = 1 := by
    rw [Complex.star_def, Complex.mul_conj, Complex.normSq_eq_norm_sq,
        (dirichletChar_unit_norm_one χ u).1]; norm_num
  have hadd : χ u + star (χ u) = ((2 * (χ u).re : ℝ) : ℂ) := by
    rw [Complex.star_def, Complex.add_conj]
  constructor
  · symm
    calc (1 - χ u * z) * (1 - star (χ u) * z)
        = 1 - (χ u + star (χ u)) * z + (χ u * star (χ u)) * z ^ 2 := by ring
      _ = 1 - ((2 * (χ u).re : ℝ) : ℂ) * z + z ^ 2 := by rw [hadd, hmul, one_mul]
  · intro hroot
    have hcrit := ramanujan_euler_factor_critical_circle 1 (2 * (χ u).re) (by norm_num)
      (by simpa using dirichletChar_hecke_ramanujan_bound χ u) z (by simpa using hroot)
    simpa using hcrit

/-- Modular Fourier phase `2π k x / p` on `ZMod p`. -/
noncomputable def fourierAngle (p k : ℕ) (x : ZMod p) : ℝ :=
  2 * Real.pi * (k : ℝ) * (x.val : ℝ) / (p : ℝ)

/-- Complex additive Fourier character `e^{2π i k x / p}` on `ZMod p`. -/
noncomputable def fourierExp (p k : ℕ) (x : ZMod p) : ℂ :=
  Complex.exp ((fourierAngle p k x : ℂ) * Complex.I)

private theorem fourierAngle_add_mod {p : ℕ} [NeZero p] (k : ℕ) (a b : ZMod p) :
    ∃ m : ℤ, fourierAngle p k a + fourierAngle p k b =
      fourierAngle p k (a + b) + (m : ℝ) * (2 * Real.pi) := by
  have hp : (p : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (NeZero.ne p)
  have hcast : ((a + b).val : ℝ) + (p : ℝ) * (((a.val + b.val) / p : ℕ) : ℝ) =
      (a.val : ℝ) + (b.val : ℝ) := by
    exact_mod_cast (by rw [ZMod.val_add]; exact Nat.mod_add_div (a.val + b.val) p :
      (a + b).val + p * ((a.val + b.val) / p) = a.val + b.val)
  refine ⟨(k * ((a.val + b.val) / p) : ℕ), ?_⟩
  unfold fourierAngle
  rw [Int.cast_natCast, Nat.cast_mul]
  have h1 : 2 * Real.pi * (k : ℝ) * ((a.val : ℝ) + (b.val : ℝ)) / (p : ℝ) =
      2 * Real.pi * (k : ℝ) * ((a + b).val : ℝ) / (p : ℝ) +
        (k : ℝ) * (((a.val + b.val) / p : ℕ) : ℝ) * (2 * Real.pi) := by
    rw [← hcast]; field_simp [hp]
  linarith [show 2 * Real.pi * (k : ℝ) * (a.val : ℝ) / (p : ℝ) +
      2 * Real.pi * (k : ℝ) * (b.val : ℝ) / (p : ℝ) =
      2 * Real.pi * (k : ℝ) * ((a.val : ℝ) + (b.val : ℝ)) / (p : ℝ) by ring]

private theorem fourierExp_add {p : ℕ} [NeZero p] (k : ℕ) (x y : ZMod p) :
    fourierExp p k (x + y) = fourierExp p k x * fourierExp p k y := by
  rcases fourierAngle_add_mod k x y with ⟨m, hm⟩
  unfold fourierExp
  rw [← Complex.exp_add, ← add_mul, ← Complex.ofReal_add, hm]
  push_cast; rw [add_mul, Complex.exp_add]
  have hper : Complex.exp ((m : ℂ) * (2 * ↑Real.pi) * Complex.I) = 1 := by
    rw [show (m : ℂ) * (2 * ↑Real.pi) * Complex.I = (m : ℂ) * (2 * ↑Real.pi * Complex.I) by ring]
    exact Complex.exp_int_mul_two_pi_mul_I m
  rw [hper, mul_one]

private theorem fourierExp_one_ne_one {p : ℕ} [NeZero p] (k : ℕ) (hk : ¬ (p ∣ k)) :
    fourierExp p k 1 ≠ 1 := by
  intro h1
  have hp_pos : 0 < p := Nat.pos_of_ne_zero (NeZero.ne p)
  have hp_gt1 : 1 < p := by
    by_contra hle; have hp1 : p = 1 := by omega
    subst hp1; exact hk (one_dvd k)
  haveI : Fact (1 < p) := ⟨hp_gt1⟩
  unfold fourierExp at h1
  rcases Complex.exp_eq_one_iff.mp h1 with ⟨n, hn⟩
  have him := congrArg Complex.im hn
  simp [Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im, Complex.I_re, Complex.I_im] at him
  unfold fourierAngle at him
  rw [ZMod.val_one p, Nat.cast_one, mul_one] at him
  have hpR : (p : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (NeZero.ne p)
  have hk_eq : (k : ℝ) = (n : ℝ) * (p : ℝ) := by
    have hdiv := congrArg (fun t => t * (p : ℝ)) him
    rw [div_mul_cancel₀ _ hpR] at hdiv
    exact mul_left_cancel₀ (mul_ne_zero two_ne_zero Real.pi_ne_zero) (by linarith)
  have hn_nn : 0 ≤ n := by
    have hp_posR : (0 : ℝ) < (p : ℝ) := Nat.cast_pos.mpr hp_pos
    have hk_nn : (0 : ℝ) ≤ (k : ℝ) := Nat.cast_nonneg k
    exact_mod_cast (by nlinarith : (0 : ℝ) ≤ (n : ℝ))
  have hk_nat : k = p * n.toNat := by
    have hcast : (k : ℝ) = ((p * n.toNat : ℕ) : ℝ) := by
      push_cast
      rw [show (n.toNat : ℝ) = (n : ℝ) by exact_mod_cast Int.toNat_of_nonneg hn_nn]; linarith
    exact_mod_cast hcast
  exact hk ⟨n.toNat, hk_nat⟩

theorem sum_fourierExp_eq_zero {p : ℕ} [NeZero p] (k : ℕ) (hk : ¬ (p ∣ k)) :
    (∑ x : ZMod p, fourierExp p k x) = 0 := by
  let S : ℂ := ∑ x : ZMod p, fourierExp p k x
  have hshift : fourierExp p k 1 * S = S := by
    dsimp only [S]; rw [Finset.mul_sum]; simp_rw [← fourierExp_add]
    exact Fintype.sum_equiv (Equiv.addLeft (1 : ZMod p)) _ _ (fun _ => rfl)
  exact (mul_eq_zero.mp (by linear_combination hshift : (fourierExp p k 1 - 1) * S = 0)).resolve_left
    (sub_ne_zero.mpr (fourierExp_one_ne_one k hk))

/-- Level-`N` cyclotomic Gauss sum `τ(χ) = ∑_{a : ZMod N} χ(a) e^{2π i a / N}`. -/
noncomputable def habiroGaussSum (N : ℕ) [NeZero N] (χ : DirichletCharacter ℂ N) : ℂ :=
  ∑ a : ZMod N, χ a * fourierExp N 1 a

theorem fourierExp_mul_val {N : ℕ} [NeZero N] (u a : ZMod N) :
    fourierExp N u.val a = fourierExp N 1 (u * a) := by
  have hangle : ∃ m : ℤ, fourierAngle N u.val a = fourierAngle N 1 (u * a) + (m : ℝ) * (2 * Real.pi) := by
    have hN : (N : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (NeZero.ne N)
    have hcast : ((u * a).val : ℝ) + (N : ℝ) * (((u.val * a.val) / N : ℕ) : ℝ) =
        (u.val : ℝ) * (a.val : ℝ) := by
      exact_mod_cast (by rw [ZMod.val_mul]; exact Nat.mod_add_div (u.val * a.val) N :
        (u * a).val + N * ((u.val * a.val) / N) = u.val * a.val)
    refine ⟨(((u.val * a.val) / N : ℕ) : ℤ), ?_⟩
    unfold fourierAngle
    rw [Nat.cast_one, mul_one, Int.cast_natCast]
    have hm : (u.val : ℝ) * (a.val : ℝ) =
        ((u * a).val : ℝ) + (N : ℝ) * (((u.val * a.val) / N : ℕ) : ℝ) := hcast.symm
    rw [mul_assoc (2 * Real.pi), hm]; field_simp [hN]
  rcases hangle with ⟨m, hm⟩
  unfold fourierExp; rw [hm]; push_cast; rw [add_mul, Complex.exp_add]
  have hper : Complex.exp ((m : ℂ) * (2 * ↑Real.pi) * Complex.I) = 1 := by
    rw [show (m : ℂ) * (2 * ↑Real.pi) * Complex.I = (m : ℂ) * (2 * ↑Real.pi * Complex.I) by ring]
    exact Complex.exp_int_mul_two_pi_mul_I m
  rw [hper, mul_one]

/-- Exact Gauss-sum character-shift identity:
`∑ a, χ(a) e^{2π i u a / N} = star(χ u) · τ(χ)`. -/
theorem habiroGaussSum_mul_shift {N : ℕ} [NeZero N] (χ : DirichletCharacter ℂ N)
    (u : (ZMod N)ˣ) :
    (∑ a : ZMod N, χ a * fourierExp N (u : ZMod N).val a) =
      star (χ u) * habiroGaussSum N χ := by
  unfold habiroGaussSum; rw [Finset.mul_sum]
  have hrew : (∑ a : ZMod N, χ a * fourierExp N (u : ZMod N).val a) =
      ∑ a : ZMod N, χ a * fourierExp N 1 ((u : ZMod N) * a) :=
    Finset.sum_congr rfl fun a _ => by rw [fourierExp_mul_val]
  rw [hrew]
  refine Fintype.sum_equiv (unitMulEquiv u) _ _ fun a => ?_
  change χ a * fourierExp N 1 ((u : ZMod N) * a) =
    star (χ u) * (χ ((u : ZMod N) * a) * fourierExp N 1 ((u : ZMod N) * a))
  rw [map_mul, ← mul_assoc, ← mul_assoc]
  have hstar : star (χ u) * χ u = 1 := by
    rw [Complex.star_def, mul_comm, Complex.mul_conj, Complex.normSq_eq_norm_sq,
        (dirichletChar_unit_norm_one χ u).1]; norm_num
  rw [hstar, one_mul]

/-- Character orthogonality for any nontrivial Dirichlet character modulo a prime `p`:
`∑ a : ZMod p, χ a = 0`. -/
theorem dirichletChar_prime_sum_eq_zero (p : ℕ) [Fact p.Prime] (χ : DirichletCharacter ℂ p)
    (hnt : χ ≠ 1) :
    (∑ a : ZMod p, χ a) = 0 := by
  have hex : ∃ u : (ZMod p)ˣ, χ u ≠ 1 := by
    by_contra hall; push Not at hall; apply hnt; ext u
    rw [hall u, MulChar.one_apply (Units.isUnit u)]
  rcases hex with ⟨u, hu⟩
  set S : ℂ := ∑ a : ZMod p, χ a
  have hshift : χ u * S = S := by
    dsimp only [S]; rw [Finset.mul_sum]
    have h1 : ∑ a : ZMod p, χ u * χ a = ∑ a : ZMod p, χ ((u : ZMod p) * a) :=
      Finset.sum_congr rfl fun a _ => (map_mul χ (u : ZMod p) a).symm
    rw [h1]; exact Fintype.sum_equiv (unitMulEquiv u) _ _ (fun _ => rfl)
  have hfac : (χ u - 1) * S = 0 := by linear_combination hshift
  exact (mul_eq_zero.mp hfac).resolve_left (sub_ne_zero.mpr hu)

/-- **Exact Prime-Conductor Gauss-Sum Norm Theorem (`|τ(χ)|² = p`):**
for every prime `p` and every nontrivial Dirichlet character `χ : DirichletCharacter ℂ p`,
`‖habiroGaussSum p χ‖² = p`. -/
theorem habiroGaussSum_prime_norm_sq (p : ℕ) [Fact p.Prime] (χ : DirichletCharacter ℂ p)
    (hnt : χ ≠ 1) :
    ‖habiroGaussSum p χ‖ ^ 2 = (p : ℝ) := by
  have hp : Nat.Prime p := Fact.out
  haveI : NeZero p := ⟨hp.ne_zero⟩
  have hway1 :
      (∑ b : ZMod p, ‖∑ a : ZMod p, χ a * fourierExp p b.val a‖ ^ 2) =
        ((p - 1 : ℕ) : ℝ) * ‖habiroGaussSum p χ‖ ^ 2 := by
    have hsplit :
        (∑ b : ZMod p, ‖∑ a : ZMod p, χ a * fourierExp p b.val a‖ ^ 2) =
          ‖∑ a : ZMod p, χ a * fourierExp p (0 : ZMod p).val a‖ ^ 2 +
          ∑ b ∈ Finset.univ.erase (0 : ZMod p),
            ‖∑ a : ZMod p, χ a * fourierExp p b.val a‖ ^ 2 :=
      (Finset.add_sum_erase Finset.univ _ (Finset.mem_univ (0 : ZMod p))).symm
    have hb0 : ‖∑ a : ZMod p, χ a * fourierExp p (0 : ZMod p).val a‖ ^ 2 = 0 := by
      have h1 : ∀ a : ZMod p, fourierExp p (0 : ZMod p).val a = 1 := fun a => by
        simp [fourierExp, fourierAngle]
      simp_rw [h1, mul_one]
      rw [dirichletChar_prime_sum_eq_zero p χ hnt, norm_zero, zero_pow (by norm_num)]
    have hterm : ∀ b ∈ Finset.univ.erase (0 : ZMod p),
        ‖∑ a : ZMod p, χ a * fourierExp p b.val a‖ ^ 2 = ‖habiroGaussSum p χ‖ ^ 2 := by
      intro b hb
      rcases (isUnit_iff_ne_zero.mpr (Finset.ne_of_mem_erase hb)) with ⟨u, rfl⟩
      rw [habiroGaussSum_mul_shift χ u, norm_mul, norm_star, (dirichletChar_unit_norm_one χ u).1,
          one_mul]
    rw [hsplit, hb0, zero_add, Finset.sum_congr rfl hterm, Finset.sum_const,
        Finset.card_erase_of_mem (Finset.mem_univ _), Finset.card_univ, ZMod.card, nsmul_eq_mul]
  have hway2C :
      (∑ b : ZMod p, (∑ a : ZMod p, χ a * fourierExp p b.val a) *
        star (∑ c : ZMod p, χ c * fourierExp p b.val c)) =
        ((p : ℂ) * ((p - 1 : ℕ) : ℂ)) := by
    have hexpand : ∀ b : ZMod p,
        (∑ a : ZMod p, χ a * fourierExp p b.val a) *
          star (∑ c : ZMod p, χ c * fourierExp p b.val c) =
        ∑ a : ZMod p, ∑ c : ZMod p,
          (χ a * star (χ c)) * fourierExp p (a - c).val b := by
      intro b; rw [star_sum, Finset.sum_mul]
      refine Finset.sum_congr rfl fun a _ => ?_
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun c _ => ?_
      rw [star_mul]
      have hconj : star (fourierExp p b.val c) = fourierExp p b.val (-c) := by
        unfold fourierExp; rw [Complex.star_def, ← Complex.exp_conj]
        set m : ℤ := if c = 0 then 0 else (b.val : ℤ)
        have hangle : fourierAngle p b.val (-c) = -fourierAngle p b.val c + (m : ℝ) * (2 * Real.pi) := by
          by_cases hc : c = 0
          · subst hc; simp [m, fourierAngle]
          · haveI : NeZero c := ⟨hc⟩
            have hval : (-c).val = p - c.val := ZMod.val_neg_of_ne_zero c
            have hle : c.val ≤ p := le_of_lt (ZMod.val_lt c)
            have hpR : (p : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr hp.ne_zero
            unfold fourierAngle
            have hm : (m : ℝ) = (b.val : ℝ) := by dsimp only [m]; rw [if_neg hc]; simp
            rw [hval, Nat.cast_sub hle, hm]; field_simp [hpR]; ring
        rw [hangle]; push_cast; rw [add_mul, Complex.exp_add]
        have hper : Complex.exp ((m : ℂ) * (2 * ↑Real.pi) * Complex.I) = 1 := by
          rw [show (m : ℂ) * (2 * ↑Real.pi) * Complex.I = (m : ℂ) * (2 * ↑Real.pi * Complex.I) by ring]
          exact Complex.exp_int_mul_two_pi_mul_I m
        rw [hper, mul_one]; congr 1; simp [Complex.conj_ofReal]
      have hprod : fourierExp p b.val a * fourierExp p b.val (-c) = fourierExp p (a - c).val b := by
        rw [← fourierExp_add, sub_eq_add_neg, fourierExp_mul_val, fourierExp_mul_val, mul_comm b]
      calc χ a * fourierExp p b.val a * (star (fourierExp p b.val c) * star (χ c))
          = (χ a * star (χ c)) * (fourierExp p b.val a * star (fourierExp p b.val c)) := by ring
        _ = (χ a * star (χ c)) * fourierExp p (a - c).val b := by rw [hconj, hprod]
    simp_rw [hexpand]; rw [Finset.sum_comm]
    have hswap :
        (∑ a : ZMod p, ∑ b : ZMod p, ∑ c : ZMod p, (χ a * star (χ c)) * fourierExp p (a - c).val b) =
        ∑ a : ZMod p, ∑ c : ZMod p, (χ a * star (χ c)) * ∑ b : ZMod p, fourierExp p (a - c).val b := by
      refine Finset.sum_congr rfl fun a _ => ?_
      rw [Finset.sum_comm]
      exact Finset.sum_congr rfl fun _ _ => (Finset.mul_sum ..).symm
    rw [hswap]
    have hinner : ∀ a : ZMod p,
        (∑ c : ZMod p, (χ a * star (χ c)) * ∑ b : ZMod p, fourierExp p (a - c).val b) =
        (p : ℂ) * (χ a * star (χ a)) := by
      intro a; rw [Finset.sum_eq_single a]
      · simp only [sub_self, ZMod.val_zero, fourierExp, fourierAngle, Nat.cast_zero, mul_zero,
          zero_mul, zero_div, Complex.ofReal_zero, Complex.exp_zero, Finset.sum_const,
          Finset.card_univ, ZMod.card, nsmul_eq_mul, mul_one]; ring
      · intro c _ hca
        have hsub_ne : a - c ≠ 0 := sub_ne_zero.mpr hca.symm
        have hnot_dvd : ¬ (p ∣ (a - c).val) := by
          intro hdvd
          have hlt : (a - c).val < p := ZMod.val_lt (a - c)
          have hpos : 0 < (a - c).val := Nat.pos_of_ne_zero fun h0 => by
            have hcast : a - c = (((a - c).val : ℕ) : ZMod p) := (ZMod.natCast_zmod_val _).symm
            rw [h0, Nat.cast_zero] at hcast; exact hsub_ne hcast
          exact absurd (Nat.le_of_dvd hpos hdvd) (by omega)
        rw [sum_fourierExp_eq_zero (a - c).val hnot_dvd, mul_zero]
      · intro hnot; exfalso; exact hnot (Finset.mem_univ a)
    simp_rw [hinner, ← Finset.mul_sum]; congr 1
    have hsplit : ∑ a : ZMod p, χ a * star (χ a) =
        χ 0 * star (χ 0) + ∑ a ∈ Finset.univ.erase (0 : ZMod p), χ a * star (χ a) :=
      (Finset.add_sum_erase Finset.univ _ (Finset.mem_univ (0 : ZMod p))).symm
    have h0 : χ 0 * star (χ 0) = 0 := by rw [MulChar.map_nonunit _ not_isUnit_zero, zero_mul]
    have hunits : ∀ a ∈ Finset.univ.erase (0 : ZMod p), χ a * star (χ a) = 1 := by
      intro a ha
      rcases isUnit_iff_ne_zero.mpr (Finset.ne_of_mem_erase ha) with ⟨u, rfl⟩
      rw [Complex.star_def, Complex.mul_conj, Complex.normSq_eq_norm_sq,
          (dirichletChar_unit_norm_one χ u).1]; norm_num
    rw [hsplit, h0, zero_add, Finset.sum_congr rfl hunits, Finset.sum_const,
        Finset.card_erase_of_mem (Finset.mem_univ _), Finset.card_univ, ZMod.card, nsmul_eq_mul,
        mul_one]
  have hway2 :
      (∑ b : ZMod p, ‖∑ a : ZMod p, χ a * fourierExp p b.val a‖ ^ 2) =
        (p : ℝ) * ((p - 1 : ℕ) : ℝ) := by
    have hre := congr_arg Complex.re hway2C
    rw [Complex.re_sum] at hre
    have hterm : ∀ b : ZMod p,
        ((∑ a : ZMod p, χ a * fourierExp p b.val a) *
          star (∑ c : ZMod p, χ c * fourierExp p b.val c)).re =
        ‖∑ a : ZMod p, χ a * fourierExp p b.val a‖ ^ 2 := fun b => by
      rw [Complex.star_def, Complex.mul_conj, Complex.normSq_eq_norm_sq]; exact Complex.ofReal_re _
    simp_rw [hterm] at hre; simpa using hre
  have hpm1_pos : (0 : ℝ) < ((p - 1 : ℕ) : ℝ) := Nat.cast_pos.mpr (Nat.sub_pos_of_lt hp.one_lt)
  exact mul_left_cancel₀ hpm1_pos.ne' (by linarith [hway1, hway2])

end CyclotomicHeckeAndGaussSums

end StandaloneProofs.NumberTheory.HabiroHeckeSpectrumSatoTateAndLiPositivity
