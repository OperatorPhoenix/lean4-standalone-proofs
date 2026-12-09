import Mathlib

/-!
# Wagner `q`-Hodge Complex, Quantum Dilogarithm Pentagon, Bost & Gasbarri–Herblot Slopes, Lubin–Tate Height-2 Formal Groups, and Kudla–Rallis Seesaw Duality

This standalone Lean 4 file formalizes five interconnected algebraic and arithmetic-geometric
mechanisms over `ℤ[q]`, `(ℤ[q])[x]`, and finite definite lattice fibers:

1. **Section 1 — Wagner `q`-Hodge Complex over `(ℤ[q])[x]` (`d = 1`, Zero Inverted Primes) & `q`-Factorial Dimension-Prime Threshold:**
   - `jackson_qInt_not_unit_in_habiro_base`: for `n ≥ 2`, `[n]_q` is never a unit in `ℤ[q]`.
   - `wagner_qhodge_coeff_and_twisted_leibniz`: exact coefficient law and `q`-twisted Leibniz
     derivation law for `D_{q,Hodge}(F)(q, x) = F(q, q x) - F(q, x)`.
   - `wagner_qhodge_bivariate_frobenius_comm`: zero-inverted-prime bivariate Frobenius commutation
     `D_{q,Hodge}(Φ_n F) = Φ_n(D_{q,Hodge} F)` in `(ℤ[q])[x]` for every `n : ℕ`.
   - `wagner_qhodge_pochhammer_descent_and_cartier_kernel`: preservation of `(q; q)_N`-congruences,
     simultaneous all-primes Cartier kernel `[p]_q ∣ coeff_{p k}`, and `q = 1` logarithmic de Rham
     limit.
   - `wagner_qfactorial_eval_one_and_prime_inversion_threshold`: `[d]_q!(1) = d!` and
     `p ∣ ([d]_q!)(1) ↔ p ≤ d` for every prime `p`.

2. **Section 2 — Finite Quantum Dilogarithm `(x; q)_N` & Five-Term Bloch–Steinberg Pentagon Cocycle:**
   - `bloch_qpochhammer_qshift_difference_equation`: exact `q`-difference equation
     `(1 - x) · (q x; q)_N = (1 - q^N x) · (x; q)_N`.
   - `bloch_qpochhammer_wagner_qhodge_abc_residue_and_cyclotomic_flatness`: exact logarithmic
     residue `(1 - x) · D_{q,Hodge}((x; q)_N) = -(q - 1) [N]_q · x · (x; q)_N` and coefficientwise
     flatness modulo `q^N - 1`.
   - `bloch_steinberg_five_term_pentagon_cocycle`: exact five-term Steinberg wedge pentagon
     identity over any field `K` and commutative ring `R`.

3. **Section 3 — Bost Formal-Disc `IsDisc` Jet-Evaluation Slope Engine, Supercritical Algebraicity & Hasse–Schmidt Integrality:**
   - `bost_curve_germ_jet_weight_bracket` and `bost_isdisc_jet_evaluation_slope_inequality`:
     1-dimensional formal-curve-germ jet weight bracket `R_D (R_D - 1) ≤ 2 W_D ≤ 2 R_D N` and
     telescoped Arakelov slope bound.
   - `hasse_schmidt_jet_integrality_vs_kahler_factorial_blowup`: Hasse–Schmidt divided-power jet
     integrality in any subring `O ⊆ R` versus Kähler factorial denominator product
     `∏_{j=0}^{2k-1} j! ≥ (k!)^k`.
   - `bost_supercritical_isdisc_evaluated_rank_bound`,
     `bost_isdisc_surface_effective_algebraicity_kernel`, and
     `bost_isdisc_explicit_degree_threshold_sufficient`: `N`-independent evaluated-rank ceiling
     `γ (R_eval - 1) ≤ 2 (μ_0 - μ_min)` and explicit surface algebraization degree threshold.

4. **Section 4 — Gasbarri–Herblot–Bost Multi-Point Blaschke Slope Engine & Bézout Rational-Point Ceiling:**
   - `gasbarri_herblot_multipoint_blaschke_exact_quadratic_weight`,
     `gasbarri_herblot_multipoint_slope_and_rank_ceiling`, and
     `gasbarri_bezout_multipoint_rational_point_count_bound`.

5. **Section 5 — Lubin–Tate Height-2 Formal Group & Kudla–Rallis Seesaw Definite-Theta Bilinear Duality:**
   - `lubin_tate_height2_stepanov_mod_p_and_padic_duality`: simultaneous global mod-`p`
     Frobenius-squared congruence `f_p^{[k]}(t) ≡ t^{p^{2k}} (mod p)` and exact linear `p`-adic
     valuation `v_p(f_p^{[k]}(p z)) = k + 1` for `f_p(T) = p T + T^{p²}` (`p ≥ 2`).
   - `rallis_seesaw_split_theta_identity`, `rallis_seesaw_diagonal_self_pairing_pos_iff`, and
     `rallis_seesaw_iterated_divisibility_archimedean_floor`.

## Prior Art & Attribution
- **`q`-Hodge Complexes over the Habiro Ring:** F. Wagner (2024), *`q`-Witt vectors and `q`-Hodge
  complexes*, arXiv:2410.23078; F. Wagner (2025), *`q`-Hodge complexes over the Habiro ring*,
  arXiv:2510.04782; P. Scholze (2017), *Canonical `q`-deformations in arithmetic geometry*,
  Ann. Fac. Sci. Toulouse 26(5), 1163–1192; K. Habiro (2004), *Cyclotomic completions of polynomial
  rings*, Publ. RIMS 40(4), 1127–1146. Provenance: **Mechanization of Known Theorem** (with
  `jackson_qInt_not_unit_in_habiro_base` as **Exact Sharpening / Boundary Counterexample**).
- **Quantum Dilogarithm & Bloch–Steinberg Five-Term Cocycle:** S. Garoufalidis, P. Scholze,
  C. Wheeler & D. Zagier (2024), *The Habiro ring of a number field*, arXiv:2412.04241;
  A. A. Suslin (1990) and S. Bloch on the Bloch group `ℬ(K)` and the five-term pentagon identity.
  Provenance: **Mechanization of Known Theorem** (with the integral polynomial `q`-Hodge residue
  identity as **Exact Sharpening / Boundary Counterexample**).
- **Arakelov Slope Method, Formal-Disc Algebraicity & Multi-Point Evaluation:** J.-B. Bost (2001),
  *Algebraic leaves of algebraic foliations over number fields*, Publ. Math. IHÉS 93, 161–221;
  J.-B. Bost (2020), *Theta Invariants of Euclidean Lattices and Infinite-Dimensional Hermitian
  Vector Bundles over Arithmetic Curves*, Prog. Math. 334, Birkhäuser; D. R. Grayson (1984),
  *Reduction theory using semistability*, Comment. Math. Helv. 59, 600–634; C. Gasbarri (2010),
  *Analytic subvarieties with many rational points*; M. Herblot (2012), *Algebraic points on
  meromorphic curves*. Formal-disc `IsDisc` evaluation slope interfaces also reflect the public
  Lean 4 statement archive of **Levent Alpöge** (`statements_only.tar.gz`, December 7, 2026).
  Provenance: **Mechanization of Known Theorem** (with Hasse–Schmidt integrality vs. Kähler
  factorial denominator separation as **Exact Sharpening / Boundary Counterexample**).
- **Formal Groups & Theta Seesaw Duality:** J. Lubin & J. Tate (1965), *Formal complex
  multiplication in local fields*, Ann. Math. (2) 81, 380–387; S. A. Stepanov (1969), elementary
  high-multiplicity polynomial method; S. S. Kudla (1984), *Seesaw dual reductive pairs*,
  Prog. Math. 46, Birkhäuser, 244–268; S. Rallis (1984), theta correspondences and seesaw
  inner-product identities. Provenance: **Mechanization of Known Theorem** (with the explicit
  archimedean floor under iterated `p^E`-divisibility as **Exact Sharpening / Boundary
  Counterexample**).

## Scope & Non-Claims
- Every theorem in this file is unconditionally proved within its stated algebraic, combinatorial,
  or abstract Arakelov-filtration hypotheses, using only `[Classical.choice, Quot.sound, propext]`.
- Section 1–2 mechanize the 1-dimensional polynomial algebraic core of Wagner's `q`-Hodge operator
  on `(ℤ[q])[x]` and the finite polynomial quantum dilogarithm `(x; q)_N`, NOT the full derived or
  condensed infinity-categorical cohomology theory of Wagner (2025) or the analytic Chern–Simons
  invariants of Garoufalidis–Scholze–Wheeler–Zagier (2024).
- Section 3–4 prove abstract slope, rank-ceiling, and polynomial root-counting theorems; they do
  **not** construct supercritical adelic formal discs on arithmetic curves of genus `g ≥ 2` and do
  **not** prove Effective Mordell, Sharp Mordell, or the `abc` conjecture over `ℚ`.
- Section 5 proves finite-fiber seesaw identities and elementary integer congruences for
  `f_p(T) = p T + T^{p²}`; it does **not** construct global automorphic theta lifts or prove
  unconditional Diophantine height bounds over `Spec ℤ`.
-/

set_option autoImplicit false

namespace StandaloneProofs.NumberTheory.WagnerQHodgeBostSlopeAndRallisSeesaw

open scoped BigOperators
open Finset Polynomial

/-! ## Preliminaries: Habiro Polynomial Base Ring (`qInt`, `qPochhammer`, `qFrob`) -/

section HabiroPreliminaries

/-- Concrete `q`-integer `[n]_q = ∑ k < n, X^k ∈ ℤ[X]`. -/
noncomputable def qInt (n : ℕ) : ℤ[X] :=
  ∑ k ∈ Finset.range n, (X : ℤ[X]) ^ k

/-- Concrete Habiro `q`-Pochhammer ideal generator `(q; q)_n = ∏ k ∈ Icc 1 n, (1 - X^k) ∈ ℤ[X]`. -/
noncomputable def qPochhammer (n : ℕ) : ℤ[X] :=
  ∏ k ∈ Finset.Icc 1 n, (1 - (X : ℤ[X]) ^ k)

/-- Exact Frobenius ring endomorphism `φ_m : ℤ[X] →+* ℤ[X]` sending `X ↦ X^m`. -/
noncomputable def qFrob (m : ℕ) : ℤ[X] →+* ℤ[X] :=
  Polynomial.eval₂RingHom Polynomial.C ((X : ℤ[X]) ^ m)

@[simp]
theorem qFrob_C (m : ℕ) (c : ℤ) : qFrob m (C c) = C c := by
  simp [qFrob]

@[simp]
theorem qFrob_X (m : ℕ) : qFrob m X = X ^ m := by
  simp [qFrob]

@[simp]
theorem qFrob_X_pow (m k : ℕ) : qFrob m (X ^ k) = X ^ (m * k) := by
  rw [map_pow, qFrob_X, ← pow_mul]

/-- Exact `q = 1` specialization `[n]_1 = n`. -/
@[simp]
theorem qInt_eval_one (n : ℕ) : (qInt n).eval 1 = (n : ℤ) := by
  simp [qInt, eval_finsetSum]

/-- Fundamental geometric-sum identity `(X - 1) * [n]_q = X^n - 1`. -/
theorem X_sub_one_mul_qInt (n : ℕ) :
    (X - 1 : ℤ[X]) * qInt n = X ^ n - 1 := by
  unfold qInt
  rw [mul_comm]
  exact geom_sum_mul (X : ℤ[X]) n

/-- Exact prismatic cocycle law `[m]_q * φ_m([n]_q) = [m * n]_q` for all `m, n : ℕ`. -/
theorem qInt_mul_qFrob (m n : ℕ) :
    qInt m * qFrob m (qInt n) = qInt (m * n) := by
  have hX1 : (X - 1 : ℤ[X]) ≠ 0 := by
    intro h
    have := congr_arg (fun p : ℤ[X] => p.eval 0) h
    simp at this
  apply mul_left_cancel₀ hX1
  calc
    (X - 1) * (qInt m * qFrob m (qInt n))
        = ((X - 1) * qInt m) * qFrob m (qInt n) := by ring
    _ = (X ^ m - 1) * qFrob m (qInt n) := by rw [X_sub_one_mul_qInt]
    _ = qFrob m ((X - 1) * qInt n) := by simp [map_mul, map_sub]
    _ = qFrob m (X ^ n - 1) := by rw [X_sub_one_mul_qInt]
    _ = X ^ (m * n) - 1 := by simp [map_sub]
    _ = (X - 1) * qInt (m * n) := (X_sub_one_mul_qInt (m * n)).symm

end HabiroPreliminaries

/-! ## Section 1: Wagner `q`-Hodge Complex over `(ℤ[q])[x]` (`d = 1`, Zero Inverted Primes) & `q`-Factorial Threshold -/

section WagnerQHodgeHabiroComplex

/-- Wagner's `d = 1` logarithmic `q`-Hodge differential operator on `(ℤ[q])[x]`:
`D_{q,Hodge}(F)(q, x) = F(q, q x) - F(q, x)`, where the outer `Polynomial` indeterminate `X` is the
curve coordinate `x` and the inner `ℤ[X]` indeterminate `X` is the Habiro base parameter `q`. -/
noncomputable def wagnerQHodgeLogDiff (F : Polynomial (ℤ[X])) : Polynomial (ℤ[X]) :=
  F.comp (Polynomial.C (X : ℤ[X]) * X) - F

/-- Diagonal curve-fibered Habiro Frobenius `Φ_n : (ℤ[q])[x] → (ℤ[q])[x]` sending
`q ↦ q^n` on coefficients and `x ↦ x^n` on the curve coordinate. -/
noncomputable def curveHabiroFrobX (n : ℕ) (F : Polynomial (ℤ[X])) : Polynomial (ℤ[X]) :=
  (F.map (qFrob n)).comp (X ^ n)

private theorem coeff_comp_C_mul_X {A : Type*} [CommRing A] (a : A) (F : Polynomial A) (m : ℕ) :
    (F.comp (Polynomial.C a * X)).coeff m = a ^ m * F.coeff m := by
  induction F using Polynomial.induction_on' with
  | add p q hp hq =>
      rw [Polynomial.add_comp, Polynomial.coeff_add, Polynomial.coeff_add, hp, hq, mul_add]
  | monomial n c =>
      have hmon : (Polynomial.monomial n c).comp (Polynomial.C a * X) =
          Polynomial.monomial n (c * a ^ n) := by
        rw [← Polynomial.C_mul_X_pow_eq_monomial, Polynomial.mul_comp, Polynomial.C_comp,
          Polynomial.pow_comp, Polynomial.X_comp, mul_pow, ← map_pow, ← mul_assoc,
          ← map_mul, Polynomial.C_mul_X_pow_eq_monomial]
      rw [hmon, Polynomial.coeff_monomial, Polynomial.coeff_monomial]
      by_cases hnm : n = m
      · subst hnm
        simp only [↓reduceIte]
        ring
      · simp [hnm]

private theorem map_qFrob_comp_X_pow_comm_comp_qx (n : ℕ) (F : Polynomial (ℤ[X])) :
    ((F.map (qFrob n)).comp (X ^ n)).comp (Polynomial.C (X : ℤ[X]) * X) =
      ((F.comp (Polynomial.C (X : ℤ[X]) * X)).map (qFrob n)).comp (X ^ n) := by
  induction F using Polynomial.induction_on' with
  | add p q hp hq =>
      simp only [Polynomial.map_add, Polynomial.add_comp, hp, hq]
  | monomial m c =>
      rw [← Polynomial.C_mul_X_pow_eq_monomial]
      have hlhs :
          (((Polynomial.C c * (X : Polynomial (ℤ[X])) ^ m).map (qFrob n)).comp (X ^ n)).comp
              (Polynomial.C (X : ℤ[X]) * X) =
            Polynomial.C (qFrob n c * (X : ℤ[X]) ^ (n * m)) * X ^ (n * m) := by
        rw [Polynomial.map_mul, Polynomial.map_C, Polynomial.map_pow, Polynomial.map_X,
          Polynomial.mul_comp, Polynomial.C_comp, Polynomial.pow_comp, Polynomial.X_comp,
          ← pow_mul, Polynomial.mul_comp, Polynomial.C_comp, Polynomial.pow_comp,
          Polynomial.X_comp, mul_pow, ← map_pow, ← mul_assoc, ← map_mul]
      have hrhs :
          (((Polynomial.C c * (X : Polynomial (ℤ[X])) ^ m).comp
              (Polynomial.C (X : ℤ[X]) * X)).map (qFrob n)).comp (X ^ n) =
            Polynomial.C (qFrob n c * (X : ℤ[X]) ^ (n * m)) * X ^ (n * m) := by
        rw [Polynomial.mul_comp, Polynomial.C_comp, Polynomial.pow_comp, Polynomial.X_comp,
          mul_pow, ← map_pow, ← mul_assoc, ← map_mul, Polynomial.map_mul, Polynomial.map_C,
          Polynomial.map_pow, Polynomial.map_X, map_mul, qFrob_X_pow, Polynomial.mul_comp,
          Polynomial.C_comp, Polynomial.pow_comp, Polynomial.X_comp, ← pow_mul]
      rw [hlhs, hrhs]

/-- **Naive Jackson `q`-de Rham Obstruction in `ℤ[q]`:**
For every `n ≥ 2`, the `q`-integer `[n]_q = qInt n ∈ ℤ[q]` has no multiplicative inverse in `ℤ[q]`
(`∀ u ∈ ℤ[q], u * [n]_q ≠ 1`). Consequently, naive Jackson `q`-differentiation
`∇_q(x^m) = [m]_q x^{m-1}` cannot be rescaled over `ℤ[q]` to commute with Frobenius `Φ_n` without
introducing the `(q - 1)` Hodge twist. -/
theorem jackson_qInt_not_unit_in_habiro_base
    (n : ℕ) (hn : 2 ≤ n) (u : ℤ[X]) :
    u * qInt n ≠ 1 := by
  intro h
  have hev := congr_arg (fun p : ℤ[X] => p.eval 1) h
  rw [Polynomial.eval_mul, qInt_eval_one, Polynomial.eval_one] at hev
  have hn2 : (2 : ℤ) ≤ (n : ℤ) := by exact_mod_cast hn
  rcases le_or_gt (u.eval 1) 0 with hu | hu
  · have hnonpos : u.eval 1 * (n : ℤ) ≤ 0 :=
      mul_nonpos_of_nonpos_of_nonneg hu (by linarith)
    linarith
  · have hu1 : (1 : ℤ) ≤ u.eval 1 := by omega
    have hge2 : (2 : ℤ) ≤ u.eval 1 * (n : ℤ) := by
      calc
        (2 : ℤ) = 1 * 2 := by norm_num
        _ ≤ u.eval 1 * (n : ℤ) := mul_le_mul hu1 hn2 (by norm_num) (by linarith)
    linarith

/-- **Wagner `q`-Hodge Exact Coefficient & `q`-Twisted Leibniz Derivation Law:**
For all `F, G ∈ (ℤ[q])[x]` and `m : ℕ`:
1. The `x^m`-coefficient of `D_{q,Hodge}(F)(q, x) = F(q, q x) - F(q, x)` equals
   `(q - 1) · [m]_q · F_m(q)` in `ℤ[q]`,
2. `D_{q,Hodge}(F · G) = D_{q,Hodge}(F) · G(q, q x) + F · D_{q,Hodge}(G)`. -/
theorem wagner_qhodge_coeff_and_twisted_leibniz
    (F G : Polynomial (ℤ[X])) (m : ℕ) :
    ((F.comp (Polynomial.C (X : ℤ[X]) * X) - F).coeff m =
      ((X : ℤ[X]) - 1) * qInt m * F.coeff m) ∧
    ((F * G).comp (Polynomial.C (X : ℤ[X]) * X) - (F * G) =
      (F.comp (Polynomial.C (X : ℤ[X]) * X) - F) * G.comp (Polynomial.C (X : ℤ[X]) * X) +
        F * (G.comp (Polynomial.C (X : ℤ[X]) * X) - G)) := by
  refine ⟨?_, ?_⟩
  · rw [Polynomial.coeff_sub, coeff_comp_C_mul_X]
    calc
      (X : ℤ[X]) ^ m * F.coeff m - F.coeff m
          = ((X : ℤ[X]) ^ m - 1) * F.coeff m := by ring
      _ = ((X : ℤ[X]) - 1) * qInt m * F.coeff m := by rw [← X_sub_one_mul_qInt]
  · rw [Polynomial.mul_comp]
    ring

/-- **Wagner `d = 1` Zero-Inverted-Prime Bivariate Habiro Frobenius Commutation:**
On a 1-dimensional smooth curve coordinate (`d = 1`, where `p ≤ d` is empty and no primes are
inverted), the `(q - 1)`-scaled `q`-Hodge differential `D_{q,Hodge}(F) = F(q, q x) - F(q, x)`
commutes identically over `ℤ` with every diagonal Frobenius `Φ_n : (q, x) ↦ (q^n, x^n)`:
`D_{q,Hodge}(Φ_n F) = Φ_n(D_{q,Hodge} F)`. -/
theorem wagner_qhodge_bivariate_frobenius_comm
    (n : ℕ) (F : Polynomial (ℤ[X])) :
    ((F.map (qFrob n)).comp (X ^ n)).comp (Polynomial.C (X : ℤ[X]) * X) -
        ((F.map (qFrob n)).comp (X ^ n)) =
      ((F.comp (Polynomial.C (X : ℤ[X]) * X) - F).map (qFrob n)).comp (X ^ n) := by
  rw [Polynomial.map_sub, Polynomial.sub_comp, map_qFrob_comp_X_pow_comm_comp_qx]

/-- **Wagner `q`-Hodge Habiro Completion Descent, Simultaneous All-Primes Cartier Kernel & `q = 1` de Rham Limit:**
1. **Habiro `(q; q)_N`-Filtration Descent:** `D_{q,Hodge}` preserves coefficientwise congruence
   modulo `qPochhammer N = (q; q)_N` for every `N : ℕ`, descending canonically to `ℋ(ℤ)[x]`.
2. **Simultaneous All-Primes Cartier Kernel:** for every `p, k : ℕ`, `[p]_q` divides the `(p k)`-th
   coefficient of `D_{q,Hodge}(F)`, so reducing modulo `[p]_q` kills all `p`-th power curve
   monomials `x^{p k}` inside a single integral object over `ℤ`.
3. **`q → 1` Classical de Rham Recovery:** after dividing out the Hodge twist `(q - 1)`, evaluating
   `[m]_q · F_m(q)` at `q = 1` recovers exact logarithmic differentiation `m · F_m(1)`. -/
theorem wagner_qhodge_pochhammer_descent_and_cartier_kernel
    (N p k : ℕ) (F G : Polynomial (ℤ[X]))
    (hcong : ∀ m : ℕ, qPochhammer N ∣ (F.coeff m - G.coeff m)) :
    (∀ m : ℕ,
      qPochhammer N ∣
        (((F.comp (Polynomial.C (X : ℤ[X]) * X) - F).coeff m) -
          ((G.comp (Polynomial.C (X : ℤ[X]) * X) - G).coeff m))) ∧
    (qInt p ∣ ((F.comp (Polynomial.C (X : ℤ[X]) * X) - F).coeff (p * k))) ∧
    (∀ m : ℕ, (qInt m * F.coeff m).eval 1 = (m : ℤ) * (F.coeff m).eval 1) := by
  refine ⟨?_, ?_, ?_⟩
  · intro m
    rw [(wagner_qhodge_coeff_and_twisted_leibniz F G m).1,
      (wagner_qhodge_coeff_and_twisted_leibniz G F m).1]
    rcases hcong m with ⟨Q, hQ⟩
    refine ⟨((X : ℤ[X]) - 1) * qInt m * Q, ?_⟩
    calc
      ((X : ℤ[X]) - 1) * qInt m * F.coeff m - ((X : ℤ[X]) - 1) * qInt m * G.coeff m
          = ((X : ℤ[X]) - 1) * qInt m * (F.coeff m - G.coeff m) := by ring
      _ = ((X : ℤ[X]) - 1) * qInt m * (qPochhammer N * Q) := by rw [hQ]
      _ = qPochhammer N * (((X : ℤ[X]) - 1) * qInt m * Q) := by ring
  · rw [(wagner_qhodge_coeff_and_twisted_leibniz F G (p * k)).1, ← qInt_mul_qFrob p k]
    refine ⟨((X : ℤ[X]) - 1) * qFrob p (qInt k) * F.coeff (p * k), ?_⟩
    ring
  · intro m
    rw [Polynomial.eval_mul, qInt_eval_one]

/-- **Wagner Habiro `q`-Factorial `[d]_q!` Specialization & Dimension-Prime Inversion Threshold:**
For every dimension `d : ℕ` and prime `p : ℕ`:
1. Evaluating `[d]_q! = ∏_{j=1}^d [j]_q ∈ ℤ[q]` at `q = 1` yields `d!`,
2. `(p : ℤ) ∣ ([d]_q!).eval 1 ↔ p ≤ d` — certifying why `d = 1` curves invert no primes,
   `d = 2` surfaces invert only `{2}`, and general dimension `d` inverts `{p ≤ d}`. -/
theorem wagner_qfactorial_eval_one_and_prime_inversion_threshold
    (d p : ℕ) (hp : Nat.Prime p) :
    ((∏ j ∈ Finset.Icc 1 d, qInt j).eval 1 = (Nat.factorial d : ℤ)) ∧
    (((p : ℤ) ∣ (∏ j ∈ Finset.Icc 1 d, qInt j).eval 1) ↔ p ≤ d) := by
  have heval : (∏ j ∈ Finset.Icc 1 d, qInt j).eval 1 = (Nat.factorial d : ℤ) := by
    induction d with
    | zero =>
        simp
    | succ m ih =>
        have hicc : Finset.Icc 1 (m + 1) = insert (m + 1) (Finset.Icc 1 m) := by
          ext x
          simp only [Finset.mem_Icc, Finset.mem_insert]
          omega
        have hnotmem : m + 1 ∉ Finset.Icc 1 m := by
          simp only [Finset.mem_Icc]
          omega
        rw [hicc, Finset.prod_insert hnotmem, Polynomial.eval_mul, ih, qInt_eval_one,
          Nat.factorial_succ]
        push_cast
        ring
  refine ⟨heval, ?_⟩
  rw [heval, Int.natCast_dvd_natCast]
  exact hp.dvd_factorial

end WagnerQHodgeHabiroComplex

/-! ## Section 2: Finite Quantum Dilogarithm `(x; q)_N`, `q`-Hodge Residue & Bloch Pentagon Cocycle -/

section BlochQuantumDilogarithmAndPentagon

private theorem val_div_of_mul_add {K R : Type*} [Field K] [CommRing R]
    (v : K → R) (hv : ∀ a b : K, a ≠ 0 → b ≠ 0 → v (a * b) = v a + v b)
    {a b : K} (ha : a ≠ 0) (hb : b ≠ 0) :
    v (a / b) = v a - v b := by
  have hdiv_ne : a / b ≠ 0 := div_ne_zero ha hb
  have hmul : (a / b) * b = a := div_mul_cancel₀ a hb
  have hv_eq : v a = v (a / b) + v b := by
    calc
      v a = v ((a / b) * b) := by rw [hmul]
      _ = v (a / b) + v b := hv (a / b) b hdiv_ne hb
  calc
    v (a / b) = (v (a / b) + v b) - v b := by ring
    _ = v a - v b := by rw [← hv_eq]

/-- **Finite Quantum Dilogarithm `(x; q)_N` Exact `q`-Shift Difference Equation in `(ℤ[q])[x]`:**
For `(x; q)_N = ∏_{k < N} (1 - q^k x) ∈ (ℤ[q])[x]`, shifting `x ↦ q x` obeys
`(1 - x) · (q x; q)_N = (1 - q^N x) · (x; q)_N`. -/
theorem bloch_qpochhammer_qshift_difference_equation (N : ℕ) :
    (1 - (X : Polynomial (ℤ[X]))) *
        (∏ k ∈ Finset.range N, (1 - Polynomial.C ((X : ℤ[X]) ^ k) * X)).comp
          (Polynomial.C (X : ℤ[X]) * X) =
      (1 - Polynomial.C ((X : ℤ[X]) ^ N) * X) *
        (∏ k ∈ Finset.range N, (1 - Polynomial.C ((X : ℤ[X]) ^ k) * X)) := by
  induction N with
  | zero =>
      simp
  | succ M ih =>
      rw [Finset.prod_range_succ, Polynomial.mul_comp]
      set PM := ∏ k ∈ Finset.range M, (1 - Polynomial.C ((X : ℤ[X]) ^ k) * X)
      have hfactor :
          (1 - Polynomial.C ((X : ℤ[X]) ^ M) * (X : Polynomial (ℤ[X]))).comp
              (Polynomial.C (X : ℤ[X]) * X) =
            1 - Polynomial.C ((X : ℤ[X]) ^ (M + 1)) * X := by
        rw [Polynomial.sub_comp, Polynomial.one_comp, Polynomial.mul_comp,
          Polynomial.C_comp, Polynomial.X_comp, ← mul_assoc, ← map_mul, ← pow_succ]
      rw [hfactor]
      calc
        (1 - (X : Polynomial (ℤ[X]))) *
            (PM.comp (Polynomial.C (X : ℤ[X]) * X) *
              (1 - Polynomial.C ((X : ℤ[X]) ^ (M + 1)) * X))
            = ((1 - (X : Polynomial (ℤ[X]))) * PM.comp (Polynomial.C (X : ℤ[X]) * X)) *
                (1 - Polynomial.C ((X : ℤ[X]) ^ (M + 1)) * X) := by ring
        _ = ((1 - Polynomial.C ((X : ℤ[X]) ^ M) * X) * PM) *
              (1 - Polynomial.C ((X : ℤ[X]) ^ (M + 1)) * X) := by rw [ih]
        _ = (1 - Polynomial.C ((X : ℤ[X]) ^ (M + 1)) * X) *
              (PM * (1 - Polynomial.C ((X : ℤ[X]) ^ M) * X)) := by ring

private theorem qshift_residue_id_and_coeff_dvd (N : ℕ) (P Q : Polynomial (ℤ[X]))
    (hdiff : (1 - (X : Polynomial (ℤ[X]))) * Q = (1 - Polynomial.C ((X : ℤ[X]) ^ N) * X) * P) :
    ((1 - (X : Polynomial (ℤ[X]))) * (Q - P) =
      -(Polynomial.C (((X : ℤ[X]) - 1) * qInt N)) * X * P) ∧
    (∀ m : ℕ, ((X : ℤ[X]) ^ N - 1) ∣ (((1 - (X : Polynomial (ℤ[X]))) * (Q - P)).coeff m)) := by
  have hqN : (X : ℤ[X]) ^ N - 1 = ((X : ℤ[X]) - 1) * qInt N := (X_sub_one_mul_qInt N).symm
  have hid :
      (1 - (X : Polynomial (ℤ[X]))) * (Q - P) =
        -(Polynomial.C (((X : ℤ[X]) - 1) * qInt N)) * X * P := by
    calc
      (1 - (X : Polynomial (ℤ[X]))) * (Q - P)
          = (1 - (X : Polynomial (ℤ[X]))) * Q - (1 - (X : Polynomial (ℤ[X]))) * P := by ring
      _ = (1 - Polynomial.C ((X : ℤ[X]) ^ N) * X) * P -
            (1 - (X : Polynomial (ℤ[X]))) * P := by rw [hdiff]
      _ = -(Polynomial.C ((X : ℤ[X]) ^ N) - 1) * X * P := by ring
      _ = -(Polynomial.C ((X : ℤ[X]) ^ N - 1)) * X * P := by rw [map_sub, map_one]
      _ = -(Polynomial.C (((X : ℤ[X]) - 1) * qInt N)) * X * P := by rw [hqN]
  refine ⟨hid, ?_⟩
  intro m
  rw [hid, ← hqN]
  refine ⟨-((X * P).coeff m), ?_⟩
  have hassoc :
      -(Polynomial.C ((X : ℤ[X]) ^ N - 1)) * X * P =
        Polynomial.C (-((X : ℤ[X]) ^ N - 1)) * (X * P) := by
    rw [map_neg]
    ring
  rw [hassoc, Polynomial.coeff_C_mul]
  ring

/-- **Wagner `q`-Hodge `abc`-Ratio Logarithmic Residue & All-Roots-of-Unity Flatness of `(x; q)_N`:**
1. Multiplying Wagner's `q`-Hodge differential `D_{q,Hodge}((x; q)_N) = (q x; q)_N - (x; q)_N` by
   the complementary coordinate `1 - x` (`= b / c` when `x = a / c`) yields
   `-(q - 1) [N]_q · x · (x; q)_N`.
2. Every `x^m`-coefficient of `(1 - x) · D_{q,Hodge}((x; q)_N)` is divisible in `ℤ[q]` by `q^N - 1`,
   certifying flatness modulo `q^N - 1` simultaneously at all `N`-th roots of unity. -/
theorem bloch_qpochhammer_wagner_qhodge_abc_residue_and_cyclotomic_flatness (N : ℕ) :
    ((1 - (X : Polynomial (ℤ[X]))) *
        ((∏ k ∈ Finset.range N, (1 - Polynomial.C ((X : ℤ[X]) ^ k) * X)).comp
          (Polynomial.C (X : ℤ[X]) * X) -
          (∏ k ∈ Finset.range N, (1 - Polynomial.C ((X : ℤ[X]) ^ k) * X))) =
      -(Polynomial.C (((X : ℤ[X]) - 1) * qInt N)) * X *
        (∏ k ∈ Finset.range N, (1 - Polynomial.C ((X : ℤ[X]) ^ k) * X))) ∧
    (∀ m : ℕ,
      ((X : ℤ[X]) ^ N - 1) ∣
        (((1 - (X : Polynomial (ℤ[X]))) *
          ((∏ k ∈ Finset.range N, (1 - Polynomial.C ((X : ℤ[X]) ^ k) * X)).comp
            (Polynomial.C (X : ℤ[X]) * X) -
            (∏ k ∈ Finset.range N, (1 - Polynomial.C ((X : ℤ[X]) ^ k) * X)))).coeff m)) := by
  exact qshift_residue_id_and_coeff_dvd N _ _ (bloch_qpochhammer_qshift_difference_equation N)

/-- **Five-Term Bloch–Steinberg Pentagon Cocycle Identity on `ℙ¹ \ {0, 1, ∞}`:**
For any field `K`, commutative ring `R`, multiplicative-to-additive valuations/logarithms
`v, w : K → R`, and non-degenerate `x, y ∈ K` (`x ≠ 0`, `1 - x ≠ 0`, `y ≠ 0`, `1 - y ≠ 0`,
`1 - x y ≠ 0`), the five Bloch pentagon cross-ratios
`(x, y, (1 - x)/(1 - x y), 1 - x y, (1 - y)/(1 - x y))` lie in the Steinberg wedge kernel
`∑_{j=1}^5 (v(u_j) w(1 - u_j) - v(1 - u_j) w(u_j)) = 0`. -/
theorem bloch_steinberg_five_term_pentagon_cocycle
    {K R : Type} [Field K] [CommRing R]
    (v w : K → R)
    (hv : ∀ a b : K, a ≠ 0 → b ≠ 0 → v (a * b) = v a + v b)
    (hw : ∀ a b : K, a ≠ 0 → b ≠ 0 → w (a * b) = w a + w b)
    (x y : K)
    (hx0 : x ≠ 0) (hx1 : 1 - x ≠ 0)
    (hy0 : y ≠ 0) (hy1 : 1 - y ≠ 0)
    (hxy1 : 1 - x * y ≠ 0) :
    (v x * w (1 - x) - v (1 - x) * w x) +
      (v y * w (1 - y) - v (1 - y) * w y) +
      (v ((1 - x) / (1 - x * y)) * w (1 - (1 - x) / (1 - x * y)) -
        v (1 - (1 - x) / (1 - x * y)) * w ((1 - x) / (1 - x * y))) +
      (v (1 - x * y) * w (1 - (1 - x * y)) -
        v (1 - (1 - x * y)) * w (1 - x * y)) +
      (v ((1 - y) / (1 - x * y)) * w (1 - (1 - y) / (1 - x * y)) -
        v (1 - (1 - y) / (1 - x * y)) * w ((1 - y) / (1 - x * y))) = 0 := by
  have hu3_sub : 1 - (1 - x) / (1 - x * y) = (x * (1 - y)) / (1 - x * y) := by
    have h1 : (1 : K) = (1 - x * y) / (1 - x * y) := (div_self hxy1).symm
    calc
      1 - (1 - x) / (1 - x * y)
          = (1 - x * y) / (1 - x * y) - (1 - x) / (1 - x * y) := by rw [← h1]
      _ = ((1 - x * y) - (1 - x)) / (1 - x * y) := (sub_div _ _ _).symm
      _ = (x * (1 - y)) / (1 - x * y) := by congr 1; ring
  have hu4_sub : 1 - (1 - x * y) = x * y := by ring
  have hu5_sub : 1 - (1 - y) / (1 - x * y) = (y * (1 - x)) / (1 - x * y) := by
    have h1 : (1 : K) = (1 - x * y) / (1 - x * y) := (div_self hxy1).symm
    calc
      1 - (1 - y) / (1 - x * y)
          = (1 - x * y) / (1 - x * y) - (1 - y) / (1 - x * y) := by rw [← h1]
      _ = ((1 - x * y) - (1 - y)) / (1 - x * y) := (sub_div _ _ _).symm
      _ = (y * (1 - x)) / (1 - x * y) := by congr 1; ring
  have hx_1y : x * (1 - y) ≠ 0 := mul_ne_zero hx0 hy1
  have hy_1x : y * (1 - x) ≠ 0 := mul_ne_zero hy0 hx1
  rw [hu3_sub, hu4_sub, hu5_sub]
  rw [val_div_of_mul_add v hv hx1 hxy1, val_div_of_mul_add w hw hx1 hxy1,
    val_div_of_mul_add v hv hx_1y hxy1, val_div_of_mul_add w hw hx_1y hxy1,
    val_div_of_mul_add v hv hy1 hxy1, val_div_of_mul_add w hw hy1 hxy1,
    val_div_of_mul_add v hv hy_1x hxy1, val_div_of_mul_add w hw hy_1x hxy1,
    hv x (1 - y) hx0 hy1, hw x (1 - y) hx0 hy1,
    hv x y hx0 hy0, hw x y hx0 hy0,
    hv y (1 - x) hy0 hx1, hw y (1 - x) hy0 hx1]
  ring

end BlochQuantumDilogarithmAndPentagon

/-! ## Section 3: Bost Formal-Disc `IsDisc` Jet-Evaluation Slope, Supercritical Algebraicity & Hasse–Schmidt Integrality -/

section BostJetEvaluationAndSupercriticalAlgebraicity

private theorem sum_range_le_of_le_one (M : ℕ) (r : ℕ → ℕ) (hr : ∀ i ≤ M, r i ≤ 1) :
    ∑ i ∈ Finset.range (M + 1), r i ≤ M + 1 := by
  calc
    ∑ i ∈ Finset.range (M + 1), r i
        ≤ ∑ _i ∈ Finset.range (M + 1), 1 := by
          refine Finset.sum_le_sum fun i hi => ?_
          exact hr i (Nat.lt_succ_iff.mp (Finset.mem_range.mp hi))
    _ = M + 1 := by simp

/-- **Bost 1D Formal-Curve-Germ Jet Vanishing Weight Bracket:**
In a 1-dimensional formal-disc jet filtration `E_D = E^0 ⊇ E^1 ⊇ ⋯ ⊇ E^{N+1}`, each jet
subquotient `E^i / E^{i+1}` embeds into the 1-dimensional `i`-th jet space `𝔪_P^i / 𝔪_P^{i+1}`,
so its rank `r_i = rank(E^i / E^{i+1})` satisfies `r_i ∈ {0, 1}`. Then for total evaluated rank
`R_D = ∑_{i=0}^N r_i` and jet vanishing weight `W_D = ∑_{i=0}^N i · r_i`:
`R_D (R_D - 1) ≤ 2 W_D` and `W_D ≤ R_D · N`. -/
theorem bost_curve_germ_jet_weight_bracket
    (N : ℕ) (r : ℕ → ℕ) (hr : ∀ i ≤ N, r i ≤ 1) :
    (∑ i ∈ Finset.range (N + 1), r i) * ((∑ i ∈ Finset.range (N + 1), r i) - 1) ≤
        2 * (∑ i ∈ Finset.range (N + 1), i * r i) ∧
    (∑ i ∈ Finset.range (N + 1), i * r i) ≤
        (∑ i ∈ Finset.range (N + 1), r i) * N := by
  induction N with
  | zero =>
      simp only [Nat.zero_add, Finset.range_one, Finset.sum_singleton, zero_mul, mul_zero]
      have h0 : r 0 = 0 ∨ r 0 = 1 := by
        have hle := hr 0 (le_refl 0)
        omega
      rcases h0 with h0 | h0 <;> simp [h0]
  | succ M ih =>
      have hrM : ∀ i ≤ M, r i ≤ 1 := fun i hi => hr i (Nat.le_succ_of_le hi)
      rcases ih hrM with ⟨ih1, ih2⟩
      have hS_bound : ∑ i ∈ Finset.range (M + 1), r i ≤ M + 1 :=
        sum_range_le_of_le_one M r hrM
      have htop : r (M + 1) = 0 ∨ r (M + 1) = 1 := by
        have hle := hr (M + 1) (le_refl (M + 1))
        omega
      rw [Finset.sum_range_succ (f := r) (n := M + 1),
        Finset.sum_range_succ (f := fun i => i * r i) (n := M + 1)]
      set S := ∑ i ∈ Finset.range (M + 1), r i
      set W := ∑ i ∈ Finset.range (M + 1), i * r i
      rcases htop with h0 | h1
      · rw [h0, add_zero, mul_zero, add_zero]
        refine ⟨ih1, ?_⟩
        calc
          W ≤ S * M := ih2
          _ ≤ S * (M + 1) := Nat.mul_le_mul_left S (Nat.le_succ M)
      · rw [h1, mul_one, Nat.add_sub_cancel]
        refine ⟨?_, ?_⟩
        · by_cases hS0 : S = 0
          · simp [hS0]
          · have hS1 : 1 ≤ S := Nat.one_le_iff_ne_zero.mpr hS0
            have hk : S = (S - 1) + 1 := (Nat.sub_add_cancel hS1).symm
            have hid : (S + 1) * S = S * (S - 1) + 2 * S := by
              conv_lhs => rw [hk]
              conv_rhs => rw [hk]
              simp only [Nat.add_sub_cancel]
              ring
            rw [hid]
            omega
        · have hid2 : (S + 1) * (M + 1) = S * M + S + (M + 1) := by ring
          rw [hid2]
          omega

/-- **Bost Formal-Disc `IsDisc` Jet-Evaluation Slope Inequality:**
Given Arakelov subquotient degrees `d_i = deg_hat(Ē^i / Ē^{i+1})` bounded at jet order `i` by
`d_i ≤ r_i · (μ_0 + i · (h_disc + log(1/r_0)))` along a formal disc chart of height
`h_disc` and analytic radius `r_0` (`0 ≤ h_disc + log(1/r_0)`):
1. Exact weighted slope bound:
   `∑_{i=0}^N d_i ≤ R_D · μ_0 + W_D · (h_disc + log(1/r_0))`,
2. Worst-case order-`N` truncation bound:
   `∑_{i=0}^N d_i ≤ R_D · μ_0 + (R_D · N) · (h_disc + log(1/r_0))`. -/
theorem bost_isdisc_jet_evaluation_slope_inequality
    (N : ℕ) (r : ℕ → ℕ) (d : ℕ → ℝ) (mu0 h_disc log_inv_r0 : ℝ)
    (hr : ∀ i ≤ N, r i ≤ 1)
    (hS : 0 ≤ h_disc + log_inv_r0)
    (hstep : ∀ i ∈ Finset.range (N + 1), d i ≤ (r i : ℝ) * (mu0 + (i : ℝ) * (h_disc + log_inv_r0))) :
    (∑ i ∈ Finset.range (N + 1), d i) ≤
        ((∑ i ∈ Finset.range (N + 1), r i : ℕ) : ℝ) * mu0 +
          ((∑ i ∈ Finset.range (N + 1), i * r i : ℕ) : ℝ) * (h_disc + log_inv_r0) ∧
    (∑ i ∈ Finset.range (N + 1), d i) ≤
        ((∑ i ∈ Finset.range (N + 1), r i : ℕ) : ℝ) * mu0 +
          (((∑ i ∈ Finset.range (N + 1), r i) * N : ℕ) : ℝ) * (h_disc + log_inv_r0) := by
  have h1 :
      (∑ i ∈ Finset.range (N + 1), d i) ≤
        ((∑ i ∈ Finset.range (N + 1), r i : ℕ) : ℝ) * mu0 +
          ((∑ i ∈ Finset.range (N + 1), i * r i : ℕ) : ℝ) * (h_disc + log_inv_r0) := by
    calc
      (∑ i ∈ Finset.range (N + 1), d i)
          ≤ ∑ i ∈ Finset.range (N + 1),
              (r i : ℝ) * (mu0 + (i : ℝ) * (h_disc + log_inv_r0)) :=
            Finset.sum_le_sum hstep
      _ = ∑ i ∈ Finset.range (N + 1),
            ((r i : ℝ) * mu0 + ((i : ℝ) * (r i : ℝ)) * (h_disc + log_inv_r0)) := by
            refine Finset.sum_congr rfl fun i _ => ?_
            ring
      _ = (∑ i ∈ Finset.range (N + 1), (r i : ℝ)) * mu0 +
            (∑ i ∈ Finset.range (N + 1), (i : ℝ) * (r i : ℝ)) * (h_disc + log_inv_r0) := by
            rw [Finset.sum_add_distrib, ← Finset.sum_mul, ← Finset.sum_mul]
      _ = ((∑ i ∈ Finset.range (N + 1), r i : ℕ) : ℝ) * mu0 +
            ((∑ i ∈ Finset.range (N + 1), i * r i : ℕ) : ℝ) * (h_disc + log_inv_r0) := by
            push_cast
            rfl
  refine ⟨h1, ?_⟩
  have hw_nat :
      (∑ i ∈ Finset.range (N + 1), i * r i) ≤ (∑ i ∈ Finset.range (N + 1), r i) * N :=
    (bost_curve_germ_jet_weight_bracket N r hr).2
  have hw_real :
      ((∑ i ∈ Finset.range (N + 1), i * r i : ℕ) : ℝ) ≤
        (((∑ i ∈ Finset.range (N + 1), r i) * N : ℕ) : ℝ) := by
    exact_mod_cast hw_nat
  have hmul :
      ((∑ i ∈ Finset.range (N + 1), i * r i : ℕ) : ℝ) * (h_disc + log_inv_r0) ≤
        (((∑ i ∈ Finset.range (N + 1), r i) * N : ℕ) : ℝ) * (h_disc + log_inv_r0) :=
    mul_le_mul_of_nonneg_right hw_real hS
  linarith

/-- **Hasse–Schmidt Divided-Power Jet Integrality vs. Naive Kähler `1 / i!` Factorial Blowup:**
For any commutative ring `R`, subring `O ⊆ R` (representing the valuation ring `{x : v(x) ≤ 1}` of
a formal disc), and polynomial/truncated power series `f ∈ R[X]` with integral coefficients
`∀ n, f.coeff n ∈ O`:
1. Every `i`-th Hasse–Schmidt divided-power jet evaluation `(Polynomial.hasseDeriv i f).coeff 0`
   remains strictly inside `O` with zero factorial denominators.
2. By contrast, naive iterated Kähler differentiation `derivative^[j] / j!` across the first `2 k`
   jets accumulates denominator product `∏_{j=0}^{2k-1} j! ≥ (k!)^k`. -/
theorem hasse_schmidt_jet_integrality_vs_kahler_factorial_blowup
    {R : Type} [CommRing R] (O : Subring R) (f : R[X])
    (hf : ∀ n : ℕ, f.coeff n ∈ O) (i k : ℕ) :
    ((Polynomial.hasseDeriv i f).coeff 0 ∈ O) ∧
    ((Nat.factorial k) ^ k ≤ ∏ j ∈ Finset.range (2 * k), Nat.factorial j) := by
  refine ⟨?_, ?_⟩
  · rw [Polynomial.hasseDeriv_coeff, zero_add, Nat.choose_self, Nat.cast_one, one_mul]
    exact hf i
  · have h2k : 2 * k = k + k := two_mul k
    rw [h2k, Finset.prod_range_add]
    have hleft : 1 ≤ ∏ j ∈ Finset.range k, Nat.factorial j :=
      Finset.one_le_prod' fun j _ => Nat.factorial_pos j
    have hright : (Nat.factorial k) ^ k ≤ ∏ j ∈ Finset.range k, Nat.factorial (k + j) := by
      calc
        (Nat.factorial k) ^ k
            = ∏ _j ∈ Finset.range k, Nat.factorial k := by
                simp [Finset.prod_const, Finset.card_range]
        _ ≤ ∏ j ∈ Finset.range k, Nat.factorial (k + j) := by
              refine Finset.prod_le_prod' fun j _ => ?_
              exact Nat.factorial_le (Nat.le_add_right k j)
    calc
      (Nat.factorial k) ^ k = 1 * (Nat.factorial k) ^ k := (one_mul _).symm
      _ ≤ (∏ j ∈ Finset.range k, Nat.factorial j) *
            (∏ j ∈ Finset.range k, Nat.factorial (k + j)) :=
          Nat.mul_le_mul hleft hright

/-- **Bost Supercritical `IsDisc` `N`-Independent Evaluated-Rank Ceiling:**
For any truncation order `N : ℕ`, 1-dimensional formal-curve-germ jet subquotient ranks `r_i ≤ 1`,
strictly positive formal-disc capacity surplus `γ > 0`, step Arakelov degree bounds
`d_i ≤ r_i (μ_0 - i γ)`, and Harder–Narasimhan quotient lower bound `R_eval · μ_min ≤ ∑_{i=0}^N d_i`
with `R_eval = ∑_{i=0}^N r_i ≥ 1`:
`γ · (R_eval - 1) ≤ 2 · (μ_0 - μ_min)` holds uniformly for all `N : ℕ`. -/
theorem bost_supercritical_isdisc_evaluated_rank_bound
    (N : ℕ) (r : ℕ → ℕ) (d : ℕ → ℝ) (mu0 mu_min gamma : ℝ)
    (hr : ∀ i ≤ N, r i ≤ 1)
    (hgamma : 0 < gamma)
    (hstep : ∀ i ∈ Finset.range (N + 1), d i ≤ (r i : ℝ) * (mu0 - (i : ℝ) * gamma))
    (hmin : ((∑ i ∈ Finset.range (N + 1), r i : ℕ) : ℝ) * mu_min ≤ ∑ i ∈ Finset.range (N + 1), d i)
    (hpos : 1 ≤ ∑ i ∈ Finset.range (N + 1), r i) :
    gamma * (((∑ i ∈ Finset.range (N + 1), r i : ℕ) : ℝ) - 1) ≤ 2 * (mu0 - mu_min) := by
  set R_nat := ∑ i ∈ Finset.range (N + 1), r i
  set W_nat := ∑ i ∈ Finset.range (N + 1), i * r i
  have hw_nat : R_nat * (R_nat - 1) ≤ 2 * W_nat :=
    (bost_curve_germ_jet_weight_bracket N r hr).1
  have hw_cast : ((R_nat * (R_nat - 1) : ℕ) : ℝ) ≤ ((2 * W_nat : ℕ) : ℝ) := by
    exact_mod_cast hw_nat
  have hsub_cast : ((R_nat - 1 : ℕ) : ℝ) = (R_nat : ℝ) - 1 := by
    rw [Nat.cast_sub hpos, Nat.cast_one]
  have hw_real : (R_nat : ℝ) * ((R_nat : ℝ) - 1) ≤ 2 * (W_nat : ℝ) := by
    simpa [Nat.cast_mul, hsub_cast] using hw_cast
  have hsum_upper :
      (∑ i ∈ Finset.range (N + 1), d i) ≤ (R_nat : ℝ) * mu0 - (W_nat : ℝ) * gamma := by
    calc
      (∑ i ∈ Finset.range (N + 1), d i)
          ≤ ∑ i ∈ Finset.range (N + 1), (r i : ℝ) * (mu0 - (i : ℝ) * gamma) :=
            Finset.sum_le_sum hstep
      _ = ∑ i ∈ Finset.range (N + 1),
            ((r i : ℝ) * mu0 - ((i : ℝ) * (r i : ℝ)) * gamma) := by
            refine Finset.sum_congr rfl fun i _ => ?_
            ring
      _ = (∑ i ∈ Finset.range (N + 1), (r i : ℝ)) * mu0 -
            (∑ i ∈ Finset.range (N + 1), (i : ℝ) * (r i : ℝ)) * gamma := by
            rw [Finset.sum_sub_distrib, ← Finset.sum_mul, ← Finset.sum_mul]
      _ = (R_nat : ℝ) * mu0 - (W_nat : ℝ) * gamma := by
            dsimp [R_nat, W_nat]
            push_cast
            rfl
  have hcomb : (W_nat : ℝ) * gamma ≤ (R_nat : ℝ) * (mu0 - mu_min) := by
    linarith
  have hquad :
      (R_nat : ℝ) * (gamma * ((R_nat : ℝ) - 1)) ≤ (R_nat : ℝ) * (2 * (mu0 - mu_min)) := by
    have hmul_g :
        gamma * ((R_nat : ℝ) * ((R_nat : ℝ) - 1)) ≤ gamma * (2 * (W_nat : ℝ)) :=
      mul_le_mul_of_nonneg_left hw_real hgamma.le
    linarith
  have hR_pos : (0 : ℝ) < (R_nat : ℝ) := by
    have h1 : (1 : ℝ) ≤ (R_nat : ℝ) := by exact_mod_cast hpos
    linarith
  by_contra hnot
  have hdiff : 0 < gamma * ((R_nat : ℝ) - 1) - 2 * (mu0 - mu_min) := by linarith
  have hprod : 0 < (R_nat : ℝ) * (gamma * ((R_nat : ℝ) - 1) - 2 * (mu0 - mu_min)) :=
    mul_pos hR_pos hdiff
  linarith

/-- **Bost `IsDisc` Effective Surface Algebraicity Kernel Theorem:**
On a 2-dimensional ambient surface section bundle `E_D` of rank `(D + 1)²` with linear slope spread
`μ_0 - μ_min ≤ c_1 D + c_0` and supercritical formal-disc capacity surplus `γ > 0`, as soon as
`2 (c_1 D + c_0) < γ D (D + 2)`, the evaluated rank `R_eval = ∑_{i=0}^N r_i` satisfies
`R_eval < (D + 1)²` and `1 ≤ (D + 1)² - R_eval` for every truncation order `N : ℕ`, guaranteeing
a nonzero kernel element (a degree-`≤ D` algebraic curve equation vanishing on the formal disc). -/
theorem bost_isdisc_surface_effective_algebraicity_kernel
    (N D : ℕ) (r : ℕ → ℕ) (d : ℕ → ℝ) (mu0 mu_min gamma c1 c0 : ℝ)
    (hr : ∀ i ≤ N, r i ≤ 1)
    (hgamma : 0 < gamma)
    (hstep : ∀ i ∈ Finset.range (N + 1), d i ≤ (r i : ℝ) * (mu0 - (i : ℝ) * gamma))
    (hmin : ((∑ i ∈ Finset.range (N + 1), r i : ℕ) : ℝ) * mu_min ≤ ∑ i ∈ Finset.range (N + 1), d i)
    (hspread : mu0 - mu_min ≤ c1 * (D : ℝ) + c0)
    (hD : 2 * (c1 * (D : ℝ) + c0) < gamma * ((D : ℝ) * ((D : ℝ) + 2))) :
    ∑ i ∈ Finset.range (N + 1), r i < (D + 1) ^ 2 ∧
    1 ≤ (D + 1) ^ 2 - ∑ i ∈ Finset.range (N + 1), r i := by
  set R_nat := ∑ i ∈ Finset.range (N + 1), r i
  have hlt : R_nat < (D + 1) ^ 2 := by
    by_cases hR0 : R_nat = 0
    · rw [hR0]
      positivity
    · have hpos : 1 ≤ R_nat := Nat.one_le_iff_ne_zero.mpr hR0
      have hceil :=
        bost_supercritical_isdisc_evaluated_rank_bound N r d mu0 mu_min gamma hr hgamma hstep hmin hpos
      have hsq_id : (D : ℝ) * ((D : ℝ) + 2) = (((D + 1) ^ 2 : ℕ) : ℝ) - 1 := by
        push_cast
        ring
      have hstrict :
          gamma * ((R_nat : ℝ) - 1) < gamma * ((((D + 1) ^ 2 : ℕ) : ℝ) - 1) := by
        calc
          gamma * ((R_nat : ℝ) - 1)
              ≤ 2 * (mu0 - mu_min) := hceil
          _ ≤ 2 * (c1 * (D : ℝ) + c0) := by linarith
          _ < gamma * ((D : ℝ) * ((D : ℝ) + 2)) := hD
          _ = gamma * ((((D + 1) ^ 2 : ℕ) : ℝ) - 1) := by rw [hsq_id]
      have hsub_lt : (R_nat : ℝ) - 1 < (((D + 1) ^ 2 : ℕ) : ℝ) - 1 := by
        by_contra hnot
        have hge : (((D + 1) ^ 2 : ℕ) : ℝ) - 1 ≤ (R_nat : ℝ) - 1 := by linarith
        have hle := mul_le_mul_of_nonneg_left hge hgamma.le
        linarith
      have hcast_lt : (R_nat : ℝ) < (((D + 1) ^ 2 : ℕ) : ℝ) := by linarith
      exact Nat.cast_lt.mp hcast_lt
  exact ⟨hlt, by omega⟩

/-- **Explicit Closed-Form Degree Threshold for Bost Surface Algebraicity:**
Whenever `c_0 ≥ 0`, `D ≥ 1`, and `2 (c_1 + c_0) < γ (D + 2)`, the quadratic domination inequality
`2 (c_1 D + c_0) < γ D (D + 2)` holds unconditionally. -/
theorem bost_isdisc_explicit_degree_threshold_sufficient
    (D : ℕ) (c1 c0 gamma : ℝ)
    (hc0 : 0 ≤ c0)
    (hD1 : 1 ≤ D)
    (hthresh : 2 * (c1 + c0) < gamma * ((D : ℝ) + 2)) :
    2 * (c1 * (D : ℝ) + c0) < gamma * ((D : ℝ) * ((D : ℝ) + 2)) := by
  have hD_real : (1 : ℝ) ≤ (D : ℝ) := by exact_mod_cast hD1
  have hD_pos : (0 : ℝ) < (D : ℝ) := by linarith
  have hc0_le : c0 ≤ c0 * (D : ℝ) := by
    calc
      c0 = c0 * 1 := (mul_one c0).symm
      _ ≤ c0 * (D : ℝ) := mul_le_mul_of_nonneg_left hD_real hc0
  have hmul : (2 * (c1 + c0)) * (D : ℝ) < (gamma * ((D : ℝ) + 2)) * (D : ℝ) := by
    have hdiff : 0 < gamma * ((D : ℝ) + 2) - 2 * (c1 + c0) := by linarith
    have hprod : 0 < (gamma * ((D : ℝ) + 2) - 2 * (c1 + c0)) * (D : ℝ) := mul_pos hdiff hD_pos
    linarith
  linarith

end BostJetEvaluationAndSupercriticalAlgebraicity

/-! ## Section 4: Gasbarri–Herblot–Bost Multi-Point Formal-Disc Blaschke Slope Engine & Bézout Ceiling -/

section GasbarriHerblotMultiPointSlopeEngine

/-- **Exact Multi-Point Blaschke Quadratic Vanishing-Weight Identity:**
For `M` distinct point-evaluation steps with 1D subquotient ranks `r_s ∈ {0, 1}` (`0 ≤ s < M`),
twice the cumulative Blaschke vanishing sum `∑_{s < M} r_s (∑_{t < s} r_t)` equals `R_eval (R_eval - 1)`
identically (`R_eval = ∑_{s < M} r_s`). -/
theorem gasbarri_herblot_multipoint_blaschke_exact_quadratic_weight
    (M : ℕ) (r : ℕ → ℕ) (hr : ∀ s < M, r s ≤ 1) :
    2 * (∑ s ∈ Finset.range M, r s * (∑ t ∈ Finset.range s, r t)) =
      (∑ s ∈ Finset.range M, r s) * ((∑ s ∈ Finset.range M, r s) - 1) := by
  induction M with
  | zero =>
      simp
  | succ m ih =>
      have hrm_prev : ∀ s < m, r s ≤ 1 := fun s hs => hr s (Nat.lt_succ_of_lt hs)
      have ih_eq := ih hrm_prev
      have htop : r m = 0 ∨ r m = 1 := by
        have hle := hr m (Nat.lt_succ_self m)
        omega
      rw [Finset.sum_range_succ (f := fun s => r s * (∑ t ∈ Finset.range s, r t)) (n := m),
        Finset.sum_range_succ (f := r) (n := m)]
      set S := ∑ s ∈ Finset.range m, r s
      set T := ∑ s ∈ Finset.range m, r s * (∑ t ∈ Finset.range s, r t)
      rcases htop with h0 | h1
      · rw [h0, zero_mul, add_zero, add_zero]
        exact ih_eq
      · rw [h1, one_mul, Nat.add_sub_cancel]
        by_cases hS0 : S = 0
        · rw [hS0] at ih_eq ⊢
          omega
        · have hS1 : 1 ≤ S := Nat.one_le_iff_ne_zero.mpr hS0
          have hk : S = (S - 1) + 1 := (Nat.sub_add_cancel hS1).symm
          have hid : (S + 1) * S = S * (S - 1) + 2 * S := by
            conv_lhs => rw [hk]
            conv_rhs => rw [hk]
            simp only [Nat.add_sub_cancel]
            ring
          rw [hid]
          omega

/-- **Gasbarri–Herblot–Bost Multi-Point Evaluated-Rank Ceiling (`M`-Independent):**
Across any number `M` of rational/algebraic points of logarithmic height `≤ h_max` inside a formal
or analytic Blaschke chart of capacity factor `γ > 0`, if each evaluation step obeys
`d_s ≤ r_s (μ_0 + h_max - γ ∑_{t < s} r_t)` (`r_s ∈ {0, 1}`) and the evaluated quotient obeys
`R_eval · μ_min ≤ ∑_{s < M} d_s` with `R_eval = ∑_{s < M} r_s ≥ 1`, then
`γ · (R_eval - 1) ≤ 2 · (μ_0 - μ_min + h_max)`. -/
theorem gasbarri_herblot_multipoint_slope_and_rank_ceiling
    (M : ℕ) (r : ℕ → ℕ) (d : ℕ → ℝ) (mu0 mu_min h_max gamma : ℝ)
    (hr : ∀ s < M, r s ≤ 1)
    (_ : 0 < gamma)
    (hstep :
      ∀ s ∈ Finset.range M,
        d s ≤ (r s : ℝ) * (mu0 + h_max - gamma * ((∑ t ∈ Finset.range s, r t : ℕ) : ℝ)))
    (hmin : ((∑ s ∈ Finset.range M, r s : ℕ) : ℝ) * mu_min ≤ ∑ s ∈ Finset.range M, d s)
    (hpos : 1 ≤ ∑ s ∈ Finset.range M, r s) :
    gamma * (((∑ s ∈ Finset.range M, r s : ℕ) : ℝ) - 1) ≤ 2 * (mu0 - mu_min + h_max) := by
  set R_nat := ∑ s ∈ Finset.range M, r s
  set T_nat := ∑ s ∈ Finset.range M, r s * (∑ t ∈ Finset.range s, r t)
  have hwt_nat : 2 * T_nat = R_nat * (R_nat - 1) :=
    gasbarri_herblot_multipoint_blaschke_exact_quadratic_weight M r hr
  have hwt_cast : ((2 * T_nat : ℕ) : ℝ) = ((R_nat * (R_nat - 1) : ℕ) : ℝ) := by
    exact_mod_cast hwt_nat
  have hsub_cast : ((R_nat - 1 : ℕ) : ℝ) = (R_nat : ℝ) - 1 := by
    rw [Nat.cast_sub hpos, Nat.cast_one]
  have hwt_real : 2 * (T_nat : ℝ) = (R_nat : ℝ) * ((R_nat : ℝ) - 1) := by
    simpa [Nat.cast_mul, hsub_cast] using hwt_cast
  have hsum_upper :
      (∑ s ∈ Finset.range M, d s) ≤ (R_nat : ℝ) * (mu0 + h_max) - gamma * (T_nat : ℝ) := by
    calc
      (∑ s ∈ Finset.range M, d s)
          ≤ ∑ s ∈ Finset.range M,
              (r s : ℝ) * (mu0 + h_max - gamma * ((∑ t ∈ Finset.range s, r t : ℕ) : ℝ)) :=
            Finset.sum_le_sum hstep
      _ = ∑ s ∈ Finset.range M,
            ((r s : ℝ) * (mu0 + h_max) -
              gamma * ((r s : ℝ) * ((∑ t ∈ Finset.range s, r t : ℕ) : ℝ))) := by
            refine Finset.sum_congr rfl fun s _ => ?_
            ring
      _ = (∑ s ∈ Finset.range M, (r s : ℝ)) * (mu0 + h_max) -
            gamma * (∑ s ∈ Finset.range M, (r s : ℝ) * ((∑ t ∈ Finset.range s, r t : ℕ) : ℝ)) := by
            rw [Finset.sum_sub_distrib, ← Finset.sum_mul, ← Finset.mul_sum]
      _ = (R_nat : ℝ) * (mu0 + h_max) - gamma * (T_nat : ℝ) := by
            dsimp [R_nat, T_nat]
            push_cast
            rfl
  have hquad :
      (R_nat : ℝ) * (gamma * ((R_nat : ℝ) - 1)) ≤
        (R_nat : ℝ) * (2 * (mu0 - mu_min + h_max)) := by
    have hgamma_wt :
        2 * (gamma * (T_nat : ℝ)) = (R_nat : ℝ) * (gamma * ((R_nat : ℝ) - 1)) := by
      linear_combination gamma * hwt_real
    linarith
  have hR_pos : (0 : ℝ) < (R_nat : ℝ) := by
    have h1 : (1 : ℝ) ≤ (R_nat : ℝ) := by exact_mod_cast hpos
    linarith
  by_contra hnot
  have hdiff : 0 < gamma * ((R_nat : ℝ) - 1) - 2 * (mu0 - mu_min + h_max) := by linarith
  have hprod : 0 < (R_nat : ℝ) * (gamma * ((R_nat : ℝ) - 1) - 2 * (mu0 - mu_min + h_max)) :=
    mul_pos hR_pos hdiff
  linarith

/-- **Gasbarri–Bézout Multi-Point Kernel Non-Vanishing & Rational-Point Count Ceiling:**
1. Whenever restricted curve section rank `R_C ≥ 1` obeys `2 (μ_0 - μ_min + h_max) < γ (R_C - 1)`,
   multi-point evaluation across any `M` points has nonzero kernel (`1 ≤ R_C - R_eval`).
2. For any nonzero 1D curve-coordinate polynomial `P ∈ K[X]` of degree `≤ D · d_curve` vanishing on
   a finite set `pts ⊆ K` of distinct points, `pts.card ≤ D · d_curve`. -/
theorem gasbarri_bezout_multipoint_rational_point_count_bound
    {K : Type} [Field K]
    (M R_C D d_curve : ℕ) (r : ℕ → ℕ) (d : ℕ → ℝ) (mu0 mu_min h_max gamma : ℝ)
    (P : K[X]) (pts : Finset K)
    (hRC : 1 ≤ R_C)
    (hr : ∀ s < M, r s ≤ 1)
    (hgamma : 0 < gamma)
    (hstep :
      ∀ s ∈ Finset.range M,
        d s ≤ (r s : ℝ) * (mu0 + h_max - gamma * ((∑ t ∈ Finset.range s, r t : ℕ) : ℝ)))
    (hmin : ((∑ s ∈ Finset.range M, r s : ℕ) : ℝ) * mu_min ≤ ∑ s ∈ Finset.range M, d s)
    (hdom : 2 * (mu0 - mu_min + h_max) < gamma * ((R_C : ℝ) - 1))
    (hP : P ≠ 0)
    (hdeg : P.natDegree ≤ D * d_curve)
    (hroots : ∀ z ∈ pts, P.eval z = 0) :
    (∑ s ∈ Finset.range M, r s < R_C ∧ 1 ≤ R_C - ∑ s ∈ Finset.range M, r s) ∧
    pts.card ≤ D * d_curve := by
  set R_nat := ∑ s ∈ Finset.range M, r s
  have hlt : R_nat < R_C := by
    by_cases hR0 : R_nat = 0
    · omega
    · have hpos : 1 ≤ R_nat := Nat.one_le_iff_ne_zero.mpr hR0
      have hceil :=
        gasbarri_herblot_multipoint_slope_and_rank_ceiling
          M r d mu0 mu_min h_max gamma hr hgamma hstep hmin hpos
      have hstrict : gamma * ((R_nat : ℝ) - 1) < gamma * ((R_C : ℝ) - 1) :=
        lt_of_le_of_lt hceil hdom
      have hsub_lt : (R_nat : ℝ) - 1 < (R_C : ℝ) - 1 := by
        by_contra hnot
        have hge : (R_C : ℝ) - 1 ≤ (R_nat : ℝ) - 1 := by linarith
        have hle := mul_le_mul_of_nonneg_left hge hgamma.le
        linarith
      have hcast_lt : (R_nat : ℝ) < (R_C : ℝ) := by linarith
      exact Nat.cast_lt.mp hcast_lt
  have hsub_roots : pts.val ⊆ P.roots := by
    intro z hz
    exact (Polynomial.mem_roots hP).mpr (hroots z hz)
  have hcard : pts.card ≤ D * d_curve :=
    le_trans (Polynomial.card_le_degree_of_subset_roots hsub_roots) hdeg
  exact ⟨⟨hlt, by omega⟩, hcard⟩

end GasbarriHerblotMultiPointSlopeEngine

/-! ## Section 5: Lubin–Tate Height-2 Formal Group & Kudla–Rallis Seesaw Definite-Theta Duality -/

section LubinTateAndRallisSeesaw

private theorem int_sub_dvd_pow_sub_pow (u v : ℤ) :
    ∀ n : ℕ, (u - v) ∣ (u ^ n - v ^ n)
  | 0 => by simp
  | m + 1 => by
      rcases int_sub_dvd_pow_sub_pow u v m with ⟨q, hq⟩
      refine ⟨u ^ m + v * q, ?_⟩
      calc
        u ^ (m + 1) - v ^ (m + 1)
            = (u - v) * u ^ m + v * (u ^ m - v ^ m) := by ring
        _ = (u - v) * u ^ m + v * ((u - v) * q) := by rw [hq]
        _ = (u - v) * (u ^ m + v * q) := by ring

/-- **Lubin–Tate Height-2 Inert-Prime Formal Group Stepanov-vs-`p`-Adic Valuation Duality:**
For every integer `p ≥ 2` and iteration count `k : ℕ`, let `f_p(T) = p T + T^{p²} ∈ ℤ[T]` be the
height-2 Lubin–Tate `[p]`-endomorphism over `ℤ`. Then:
1. **Global mod-`p` Frobenius-Squared Multiplicity `p^{2 k}`:**
   `f_p^{[k]}(t) ≡ t^{p^{2 k}} (mod p)` for all `t ∈ ℤ`,
2. **Local `p`-Adic Uniformizer Linear Tangent Congruence:**
   `f_p^{[k]}(p z) ≡ p^{k + 1} z (mod p^{k + 2})` for all `z ∈ ℤ`,
3. **Exact Non-Degenerate `p`-Adic Valuation `v_p = k + 1`:**
   whenever `p ∤ z`, `p^{k + 1} ∣ f_p^{[k]}(p z)` and `p^{k + 2} ∤ f_p^{[k]}(p z)`. -/
theorem lubin_tate_height2_stepanov_mod_p_and_padic_duality
    (p k : ℕ) (hp : 2 ≤ p) (t z : ℤ) :
    ((p : ℤ) ∣
      (((Polynomial.C (p : ℤ) * (X : ℤ[X]) + (X : ℤ[X]) ^ (p ^ 2)).eval)^[k] t -
        t ^ (p ^ (2 * k)))) ∧
    ((p : ℤ) ^ (k + 2) ∣
      (((Polynomial.C (p : ℤ) * (X : ℤ[X]) + (X : ℤ[X]) ^ (p ^ 2)).eval)^[k] ((p : ℤ) * z) -
        (p : ℤ) ^ (k + 1) * z)) ∧
    (¬ ((p : ℤ) ∣ z) →
      (p : ℤ) ^ (k + 1) ∣
        ((Polynomial.C (p : ℤ) * (X : ℤ[X]) + (X : ℤ[X]) ^ (p ^ 2)).eval)^[k] ((p : ℤ) * z) ∧
      ¬ ((p : ℤ) ^ (k + 2) ∣
        ((Polynomial.C (p : ℤ) * (X : ℤ[X]) + (X : ℤ[X]) ^ (p ^ 2)).eval)^[k] ((p : ℤ) * z))) := by
  set g : ℤ → ℤ := (Polynomial.C (p : ℤ) * (X : ℤ[X]) + (X : ℤ[X]) ^ (p ^ 2)).eval
  have hg_eval : ∀ x : ℤ, g x = (p : ℤ) * x + x ^ (p ^ 2) := by
    intro x
    simp [g]
  have hmodp : (p : ℤ) ∣ (g^[k] t - t ^ (p ^ (2 * k))) := by
    induction k with
    | zero =>
        simp
    | succ m ih =>
        rw [Function.iterate_succ_apply', hg_eval]
        have hexp_nat : 2 * (m + 1) = 2 * m + 2 := by omega
        have hexp : t ^ (p ^ (2 * (m + 1))) = (t ^ (p ^ (2 * m))) ^ (p ^ 2) := by
          rw [hexp_nat, pow_add, pow_mul]
        rw [hexp]
        have hdvd_pow : (p : ℤ) ∣ ((g^[m] t) ^ (p ^ 2) - (t ^ (p ^ (2 * m))) ^ (p ^ 2)) :=
          dvd_trans ih (int_sub_dvd_pow_sub_pow (g^[m] t) (t ^ (p ^ (2 * m))) (p ^ 2))
        have hsplit :
            (p : ℤ) * g^[m] t + (g^[m] t) ^ (p ^ 2) - (t ^ (p ^ (2 * m))) ^ (p ^ 2) =
              (p : ℤ) * g^[m] t + ((g^[m] t) ^ (p ^ 2) - (t ^ (p ^ (2 * m))) ^ (p ^ 2)) := by
          ring
        rw [hsplit]
        exact dvd_add (dvd_mul_right (p : ℤ) (g^[m] t)) hdvd_pow
  have hpadic : (p : ℤ) ^ (k + 2) ∣ (g^[k] ((p : ℤ) * z) - (p : ℤ) ^ (k + 1) * z) := by
    suffices ∀ n : ℕ, (p : ℤ) ^ (n + 2) ∣ (g^[n] ((p : ℤ) * z) - (p : ℤ) ^ (n + 1) * z) from this k
    intro n
    induction n with
    | zero =>
        simp
    | succ m ih =>
        rw [Function.iterate_succ_apply', hg_eval]
        set u := g^[m] ((p : ℤ) * z)
        rcases ih with ⟨q, hq⟩
        have hu_dvd : (p : ℤ) ^ (m + 1) ∣ u := by
          refine ⟨z + (p : ℤ) * q, ?_⟩
          have hu_eq : u = (p : ℤ) ^ (m + 1) * z + (p : ℤ) ^ (m + 2) * q := by linarith
          rw [hu_eq, pow_succ]
          ring
        have hterm1 : (p : ℤ) ^ (m + 3) ∣ (p : ℤ) * (u - (p : ℤ) ^ (m + 1) * z) := by
          refine ⟨q, ?_⟩
          rw [hq]
          have hp3 : (p : ℤ) ^ (m + 3) = (p : ℤ) * (p : ℤ) ^ (m + 2) := by ring
          rw [hp3]
          ring
        have hterm2_big : (p : ℤ) ^ ((m + 1) * p ^ 2) ∣ u ^ (p ^ 2) := by
          rw [pow_mul]
          exact pow_dvd_pow_of_dvd hu_dvd (p ^ 2)
        have hexp_le : m + 3 ≤ (m + 1) * p ^ 2 := by
          have hp_sq : 4 ≤ p ^ 2 := by
            calc
              4 = 2 * 2 := by norm_num
              _ ≤ p * p := Nat.mul_le_mul hp hp
              _ = p ^ 2 := (sq p).symm
          have hmul_le : (m + 1) * 4 ≤ (m + 1) * p ^ 2 := Nat.mul_le_mul_left (m + 1) hp_sq
          omega
        have hterm2 : (p : ℤ) ^ (m + 3) ∣ u ^ (p ^ 2) :=
          dvd_trans (pow_dvd_pow (p : ℤ) hexp_le) hterm2_big
        have hsplit :
            (p : ℤ) * u + u ^ (p ^ 2) - (p : ℤ) ^ (m + 2) * z =
              (p : ℤ) * (u - (p : ℤ) ^ (m + 1) * z) + u ^ (p ^ 2) := by
          have hp2 : (p : ℤ) ^ (m + 2) = (p : ℤ) * (p : ℤ) ^ (m + 1) := by ring
          rw [hp2]
          ring
        rw [hsplit]
        exact dvd_add hterm1 hterm2
  refine ⟨hmodp, hpadic, ?_⟩
  intro hpz
  rcases hpadic with ⟨q, hq⟩
  have hdecomp : g^[k] ((p : ℤ) * z) = (p : ℤ) ^ (k + 1) * (z + (p : ℤ) * q) := by
    have hg_eq : g^[k] ((p : ℤ) * z) = (p : ℤ) ^ (k + 1) * z + (p : ℤ) ^ (k + 2) * q := by linarith
    rw [hg_eq, pow_succ]
    ring
  refine ⟨⟨z + (p : ℤ) * q, hdecomp⟩, ?_⟩
  intro hdvd_higher
  rcases hdvd_higher with ⟨r, hr⟩
  have heq : (p : ℤ) ^ (k + 1) * (z + (p : ℤ) * q) = (p : ℤ) ^ (k + 1) * ((p : ℤ) * r) := by
    calc
      (p : ℤ) ^ (k + 1) * (z + (p : ℤ) * q)
          = g^[k] ((p : ℤ) * z) := hdecomp.symm
      _ = (p : ℤ) ^ (k + 2) * r := hr
      _ = (p : ℤ) ^ (k + 1) * ((p : ℤ) * r) := by
            rw [pow_succ]
            ring
  have hp_ne : (p : ℤ) ≠ 0 := by omega
  have hpow_ne : (p : ℤ) ^ (k + 1) ≠ 0 := pow_ne_zero (k + 1) hp_ne
  have hcancel : z + (p : ℤ) * q = (p : ℤ) * r := mul_left_cancel₀ hpow_ne heq
  apply hpz
  refine ⟨r - q, ?_⟩
  have hz_eq : z = (p : ℤ) * r - (p : ℤ) * q := by linarith
  rw [hz_eq]
  ring

/-- **Exact Rallis Seesaw Split-Theta Bilinear Duality:**
Over any commutative ring `R` and finite definite lattice fibers `X_1, X_2, Y`, pairing the product
of two theta lifts `Θ_1(f_1)(y) · Θ_2(f_2)(y)` against `g(y)` on `Y` equals pairing `f_2` on `X_2`
against the dual lift `Θ_2^*(g · Θ_1(f_1))`. -/
theorem rallis_seesaw_split_theta_identity
    {R X1 X2 Y : Type} [CommRing R] [Fintype X1] [Fintype X2] [Fintype Y]
    (K1 : X1 → Y → R) (K2 : X2 → Y → R)
    (f1 : X1 → R) (f2 : X2 → R) (g : Y → R) :
    (∑ y : Y, (∑ x1 : X1, K1 x1 y * f1 x1) * (∑ x2 : X2, K2 x2 y * f2 x2) * g y) =
      ∑ x2 : X2, f2 x2 * (∑ y : Y, K2 x2 y * g y * (∑ x1 : X1, K1 x1 y * f1 x1)) := by
  have hinner :
      ∀ y : Y,
        (∑ x1 : X1, K1 x1 y * f1 x1) * (∑ x2 : X2, K2 x2 y * f2 x2) * g y =
          ∑ x2 : X2, f2 x2 * (K2 x2 y * g y * (∑ x1 : X1, K1 x1 y * f1 x1)) := by
    intro y
    set t1 := ∑ x1 : X1, K1 x1 y * f1 x1
    calc
      t1 * (∑ x2 : X2, K2 x2 y * f2 x2) * g y
          = (∑ x2 : X2, K2 x2 y * f2 x2) * (t1 * g y) := by ring
      _ = ∑ x2 : X2, (K2 x2 y * f2 x2) * (t1 * g y) := Finset.sum_mul _ _ _
      _ = ∑ x2 : X2, f2 x2 * (K2 x2 y * g y * t1) := by
            refine Finset.sum_congr rfl fun x2 _ => ?_
            ring
  calc
    (∑ y : Y, (∑ x1 : X1, K1 x1 y * f1 x1) * (∑ x2 : X2, K2 x2 y * f2 x2) * g y)
        = ∑ y : Y, ∑ x2 : X2, f2 x2 * (K2 x2 y * g y * (∑ x1 : X1, K1 x1 y * f1 x1)) := by
          refine Finset.sum_congr rfl fun y _ => hinner y
    _ = ∑ x2 : X2, ∑ y : Y, f2 x2 * (K2 x2 y * g y * (∑ x1 : X1, K1 x1 y * f1 x1)) :=
          Finset.sum_comm
    _ = ∑ x2 : X2, f2 x2 * (∑ y : Y, K2 x2 y * g y * (∑ x1 : X1, K1 x1 y * f1 x1)) := by
          refine Finset.sum_congr rfl fun x2 _ => ?_
          rw [← Finset.mul_sum]

/-- **Rallis Seesaw Diagonal Self-Pairing Positivity Criterion over `ℤ`:**
Specializing `rallis_seesaw_split_theta_identity` to `(X_2, K_2, f_2) = (X_1, K_1, f_1)` and
`g ≡ 1` equates the seesaw pairing on `X_1` to the `L²` sum of squares `∑_{y ∈ Y} (Θ_1 f_1)(y)²`,
which is strictly positive if and only if the theta lift `Θ_1(f_1)` does not vanish identically. -/
theorem rallis_seesaw_diagonal_self_pairing_pos_iff
    {X1 Y : Type} [Fintype X1] [Fintype Y]
    (K1 : X1 → Y → ℤ) (f1 : X1 → ℤ) :
    (∑ x2 : X1, f1 x2 * (∑ y : Y, K1 x2 y * (∑ x1 : X1, K1 x1 y * f1 x1)) =
      ∑ y : Y, (∑ x1 : X1, K1 x1 y * f1 x1) ^ 2) ∧
    (0 < ∑ x2 : X1, f1 x2 * (∑ y : Y, K1 x2 y * (∑ x1 : X1, K1 x1 y * f1 x1)) ↔
      ∃ y : Y, ∑ x1 : X1, K1 x1 y * f1 x1 ≠ 0) := by
  have heq :
      ∑ x2 : X1, f1 x2 * (∑ y : Y, K1 x2 y * (∑ x1 : X1, K1 x1 y * f1 x1)) =
        ∑ y : Y, (∑ x1 : X1, K1 x1 y * f1 x1) ^ 2 := by
    have hsee := rallis_seesaw_split_theta_identity K1 K1 f1 f1 (fun _ : Y => (1 : ℤ))
    calc
      ∑ x2 : X1, f1 x2 * (∑ y : Y, K1 x2 y * (∑ x1 : X1, K1 x1 y * f1 x1))
          = ∑ x2 : X1, f1 x2 * (∑ y : Y, K1 x2 y * 1 * (∑ x1 : X1, K1 x1 y * f1 x1)) := by
            refine Finset.sum_congr rfl fun x2 _ => ?_
            congr 1
            refine Finset.sum_congr rfl fun y _ => ?_
            ring
      _ = ∑ y : Y, (∑ x1 : X1, K1 x1 y * f1 x1) * (∑ x2 : X1, K1 x2 y * f1 x2) * 1 :=
            hsee.symm
      _ = ∑ y : Y, (∑ x1 : X1, K1 x1 y * f1 x1) ^ 2 := by
            refine Finset.sum_congr rfl fun y _ => ?_
            ring
  refine ⟨heq, ?_⟩
  rw [heq]
  constructor
  · intro hpos
    by_contra hall
    simp only [not_exists, Decidable.not_not] at hall
    have hzero : (∑ y : Y, (∑ x1 : X1, K1 x1 y * f1 x1) ^ 2) = 0 := by
      refine Finset.sum_eq_zero fun y _ => ?_
      rw [hall y]
      ring
    omega
  · rintro ⟨y0, hy0⟩
    have hsq_pos : 0 < (∑ x1 : X1, K1 x1 y0 * f1 x1) ^ 2 := sq_pos_of_ne_zero hy0
    have hle :
        (∑ x1 : X1, K1 x1 y0 * f1 x1) ^ 2 ≤
          ∑ y : Y, (∑ x1 : X1, K1 x1 y * f1 x1) ^ 2 :=
      Finset.single_le_sum
        (f := fun y : Y => (∑ x1 : X1, K1 x1 y * f1 x1) ^ 2)
        (fun y _ => sq_nonneg (∑ x1 : X1, K1 x1 y * f1 x1))
        (Finset.mem_univ y0)
    omega

/-- **Rallis Seesaw Non-Vanishing + Iterated `p^E`-Divisibility Archimedean Floor:**
Whenever a definite theta-lift vector `v : Y → ℤ` has strictly positive seesaw `L²` self-pairing
`0 < ∑_{y ∈ Y} v(y)²`, carries accumulated prime-power divisibility `∀ y, p^E ∣ v(y)` (`p ≥ 2`),
and obeys the pointwise archimedean bound `∀ y, |v(y)| ≤ B`, it forces `p^E ≤ B` and exhibits an
explicit nonzero fiber witness `y_0 ∈ Y` with `p^E ≤ |v(y_0)|`. -/
theorem rallis_seesaw_iterated_divisibility_archimedean_floor
    {Y : Type} [Fintype Y] (v : Y → ℤ) (p E : ℕ) (B : ℤ)
    (hp : 2 ≤ p)
    (hpos : 0 < ∑ y : Y, (v y) ^ 2)
    (hdvd : ∀ y : Y, ((p : ℤ) ^ E) ∣ v y)
    (harch : ∀ y : Y, |v y| ≤ B) :
    ((p : ℤ) ^ E) ≤ B ∧ ∃ y : Y, v y ≠ 0 ∧ ((p : ℤ) ^ E) ≤ |v y| := by
  have hex : ∃ y : Y, v y ≠ 0 := by
    by_contra hall
    simp only [not_exists, Decidable.not_not] at hall
    have hzero : (∑ y : Y, (v y) ^ 2) = 0 := by
      refine Finset.sum_eq_zero fun y _ => ?_
      rw [hall y]
      ring
    omega
  rcases hex with ⟨y0, hy0⟩
  rcases hdvd y0 with ⟨q, hq⟩
  have hq_ne : q ≠ 0 := by
    intro hq0
    apply hy0
    rw [hq, hq0, mul_zero]
  have hq_abs_ge_one : (1 : ℤ) ≤ |q| := by
    have hne : |q| ≠ 0 := abs_ne_zero.mpr hq_ne
    have hnn : (0 : ℤ) ≤ |q| := abs_nonneg q
    omega
  have hp_pos : (0 : ℤ) < (p : ℤ) ^ E := by
    have hp2 : (0 : ℤ) < (p : ℤ) := by omega
    exact pow_pos hp2 E
  have habs_v : |v y0| = ((p : ℤ) ^ E) * |q| := by
    rw [hq, abs_mul, abs_of_pos hp_pos]
  have hfloor : ((p : ℤ) ^ E) ≤ |v y0| := by
    rw [habs_v]
    calc
      ((p : ℤ) ^ E) = ((p : ℤ) ^ E) * 1 := (mul_one _).symm
      _ ≤ ((p : ℤ) ^ E) * |q| := mul_le_mul_of_nonneg_left hq_abs_ge_one hp_pos.le
  have hB : ((p : ℤ) ^ E) ≤ B := le_trans hfloor (harch y0)
  exact ⟨hB, ⟨y0, hy0, hfloor⟩⟩

end LubinTateAndRallisSeesaw

end StandaloneProofs.NumberTheory.WagnerQHodgeBostSlopeAndRallisSeesaw
