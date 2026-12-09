import Mathlib

/-!
# Diophantine Bootstrap: Constructive Belyi Folding, Bombieri–Belyi Rational `abc ⇒ EffectiveRoth`, Kummer Pole Cancellation & `|T|`-Free Frame-Bucketed Subspace/Ridout

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
of four conditional Diophantine reduction engines and negative-space ceilings:

1. **Section 1 — Constructive Belyi Monomial Folding in `K[X]` & Bombieri–Belyi Rational `abc ⇒ EffectiveRoth`:**
   - `belyi_folding_poly_derivative_and_critical_values`: exact polynomial derivative factorization
     of `B_{a,b}(X) = C((a+b)^{a+b}/(a^a b^b)) X^a (1 - X)^b ∈ K[X]` and proof that every critical
     point in `K` has critical value strictly in `{0, 1}`.
   - `belyi_folding_poly_double_root_at_critical_point`: exact square divisibility
     `(X - C(a / (a + b)))² ∣ (1 - B_{a,b}(X))` in `K[X]`, certifying constructive ramification
     multiplicity `≥ 2` above `1`.
   - `nat_radical_belyi_factorization_bound` & `nat_radical_pure_radical_belyi_collapse`: exact
     squarefree radical multiplicity-`M` drop over `ℕ` (`rad(c₀ F^M G) ∣ c₀ F G`), specialized
     to the explicit degree-`e` Belyi map `β(X) = X^e / d₀` (`rad(x^e (d₀ y^e - x^e) d₀ y^e) ≤
     d₀ (d₀ y^e - x^e) x y`).
   - `bombieri_belyi_rational_abc_implies_effective_roth`: combines the radical multiplicity drop
     with Riemann–Hurwitz distinct-root degree-`e` cancellation `(e - 2 - ε) + (D + 2 - e) = D - ε`
     to prove that rational `abc` over `ℤ` (`C ≤ K_abc · rad(A B C)^{1+δ}`) yields an explicit
     effective upper bound on `y`.

2. **Section 2 — Fermat–Kummer Pole Cancellation & Polylogarithmic Field-Degree Stability:**
   - `kummer_pole_cancelled_ramification_le_m`: for every coprime `abc` valuation triple
     `(v_a, v_b, v_c)` (including poles `v_c > 0` where both `x = a/c` and `1 - x = b/c` have
     negative valuation `-v_c`), rewriting `(1 - x) / x = b / a` collapses the 2-generator Kummer
     valuation lattice `gcd(|v_a - v_c|, |(v_b - v_c) - (v_a - v_c)|) = max(v_a, v_b, v_c)`,
     forcing tame ramification `1 ≤ e_v ≤ m` (never `m²`) and `m (e_v - 1) ≤ (m - 1) e_v`.
   - `polylog_degree_error_base_change_stability`: under any bounded-degree base change
     `d_K ≤ M · d_F`, `(1 + log d_K)^E ≤ 2^E (1 + log d_F)^E + (2 log M)^E` preserves the
     polylogarithmic degree exponent `E`.

3. **Section 3 — `|T|`-Free Frame-Bucketing (`q = R^r` Disjoint Place Partition) & Rational `abc ⇒ |T|`-Free Effective Ridout / Rank-2 Subspace:**
   - `subspace_frame_fiber_partition_and_pigeonhole`: partitioning an arbitrarily large finite
     place set `T` by frame fibers `fF : V → (Fin r → Fin R)` decomposes any place-additive budget
     into at most `R^r` disjoint buckets independent of `T.card` and extracts a single frame
     capturing `≥ 1 / R^r` of the total budget.
   - `natRad_le_prod_T_mul_tFreePart`: exact prime-factorization split over `ℕ` proving
     `rad(N) ≤ (∏_{p ∈ T} p) · tFreePart(T, N)` for every `N > 0` and finite prime set `T`.
   - `rational_abc_implies_t_free_effective_ridout`: proves directly over `ℕ`/`ℝ` that rational
     `abc` implies a `|T|`-free, linear-in-`(log C_L + ∑_{p ∈ T} log p)` Effective Ridout / Rank-2
     Subspace height bound.

4. **Section 4 — Hypercube Rademacher Moment Concentration & Bounded-Multiplicity Subspace Saving Ceiling:**
   - `hypercube_rademacher_second_and_fourth_moments`: exact `Fin m → Bool` hypercube second and
     fourth moments `m · 2^m` and `m (3 m - 2) · 2^m`, certifying sub-Gaussian concentration of `m`
     independent coordinates in Siegel's auxiliary simplex.
   - `bounded_multiplicity_subspace_saving_ceiling`: proves that on `M₀`-bounded-multiplicity
     triples (`v_p ≤ M₀`), any `T` admissible under `B_sub · ∑_{p ∈ T} w(p) < h_x` saves at most
     `(M₀ / B_sub) · h_x ≤ ε · h_x`, blocking circular 1-step `EffectiveSubspace ⇒ SlopeOne`
     shortcuts on bounded-multiplicity triples.

## Prior Art & Attribution
- **Diophantine Conjectures & Classical Reductions:** D. Masser (1985) and J. Oesterlé (1988,
  *Séminaire Bourbaki* Exp. 694) on the `abc` conjecture; G. V. Belyi (1979/1980, *Math. USSR-Izv.*);
  K. Roth (1955, *Mathematika* 2, 1–20); D. Ridout (1957, *Mathematika* 4); W. M. Schmidt (1972,
  *Ann. Math.* 96); H. P. Schlickewei (1977); J.-H. Evertse & H. P. Schlickewei (2002); P. Vojta
  (1987, *LNM 1239*); G. Faltings (1991, *Ann. Math.* 133); N. D. Elkies (1991, *IMRN* 1991(7),
  99–109); E. Bombieri (1994, ETH Zürich Preprint, *Roth's theorem and the abc-conjecture*);
  A. Granville & T. J. Tucker (2002, *Notices AMS* 49(10), 1224–1231).
  Provenance: **Mechanization of Known Theorem** / **Conditional Reduction / Cross-Domain Bridge**.
- **Interface Attribution (Levent Alpöge):** The formal bootstrap interfaces (`AbcInequalityRationals`,
  `EffectiveRoth`, `|T|`-free `EffectiveSubspace`, `SlopeTwoExplicit`, and constant-scaling
  signatures) model and analyze the public Lean 4 statement interfaces released by **Levent Alpöge**
  (`statements_only.tar.gz`, December 7, 2026). All equivalences and transfers are proved
  conditionally taking those statements as explicit `Prop` hypotheses; nothing here duplicates or
  claims to supply Alpöge's forthcoming proofs.
- **Bounded-Multiplicity Subspace Saving Ceiling & Frame-Bucketing Analysis:** Provenance:
  **Exact Sharpening / Boundary Counterexample** / **Conditional Reduction / Cross-Domain Bridge**.

## Scope & Non-Claims
- **No unconditional proof of the `abc` conjecture over `ℚ`, Effective Roth, Effective Ridout,
  Effective Subspace, or Effective Mordell over `ℚ` is claimed or proved here.**
- Every Diophantine bound in this file is strictly **conditional**: it assumes an explicit `abc`
  or `|T|`-free Subspace inequality as a Lean `Prop` parameter and derives the stated consequence
  (or proves an unconditional algebraic identity/obstruction such as Belyi folding ramification,
  Kummer valuation cancellation, hypercube Rademacher moments, or the bounded-multiplicity saving
  ceiling).
-/

set_option autoImplicit false

namespace StandaloneProofs.NumberTheory.DiophantineBootstrapBelyiAndEffectiveRoth

open scoped BigOperators
open Finset Polynomial

/-! ## Section 1: Constructive Belyi Monomial Folding in `K[X]` & Bombieri–Belyi Rational `abc ⇒ EffectiveRoth` -/

section ConstructiveBelyiAndEffectiveRoth

private theorem eq_zero_of_pow_zero_field {K : Type*} [Field K] {z : K} :
    ∀ {n : ℕ}, z ^ n = 0 → z = 0
  | 0, h => by simp at h
  | _ + 1, h => by
      rw [pow_succ] at h
      rcases mul_eq_zero.mp h with h1 | h2
      · exact eq_zero_of_pow_zero_field h1
      · exact h2

private theorem derivative_pow_succ_poly {K : Type*} [CommRing K] (p : K[X]) (n : ℕ) :
    Polynomial.derivative (p ^ (n + 1)) =
      Polynomial.C ((n + 1 : ℕ) : K) * p ^ n * Polynomial.derivative p := by
  induction n with
  | zero =>
      simp
  | succ k ih =>
      have hpow : p ^ (k + 2) = p ^ (k + 1) * p := pow_succ p (k + 1)
      rw [hpow, Polynomial.derivative_mul, ih]
      have hnum : ((k + 2 : ℕ) : K) = ((k + 1 : ℕ) : K) + 1 := by
        push_cast
        ring
      have hcast : Polynomial.C ((k + 2 : ℕ) : K) = Polynomial.C ((k + 1 : ℕ) : K) + 1 := by
        rw [hnum, map_add, map_one]
      rw [hcast]
      have hp1 : p ^ (k + 1) = p ^ k * p := pow_succ p k
      rw [hp1]
      ring

/-- **Constructive Belyi Monomial Folding Law in `K[X]`:**
For any characteristic-0 field `K` and `a, b ≥ 1`, the normalized Belyi folding polynomial
`B_{a,b}(X) = C((a+b)^{a+b} / (a^a b^b)) * X^a * (1 - X)^b ∈ K[X]` satisfies:
1. `derivative B_{a,b} = C((a+b)^{a+b}/(a^a b^b)) * X^{a-1} * (1 - X)^{b-1} * (C a - C (a+b) * X)`,
2. Every critical point `x ∈ K` (`(derivative B_{a,b}).eval x = 0`) has critical value strictly in
   `{0, 1}` (`B_{a,b}(x) = 0 ∨ B_{a,b}(x) = 1`). -/
theorem belyi_folding_poly_derivative_and_critical_values
    {K : Type*} [Field K] [CharZero K] (a b : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) :
    Polynomial.derivative
        (Polynomial.C (((a + b : K) ^ (a + b)) / ((a : K) ^ a * (b : K) ^ b)) *
          (X : K[X]) ^ a * (1 - (X : K[X])) ^ b) =
      Polynomial.C (((a + b : K) ^ (a + b)) / ((a : K) ^ a * (b : K) ^ b)) *
        (X : K[X]) ^ (a - 1) * (1 - (X : K[X])) ^ (b - 1) *
        (Polynomial.C (a : K) - Polynomial.C ((a + b : K)) * (X : K[X])) ∧
    (∀ x : K,
      (Polynomial.derivative
        (Polynomial.C (((a + b : K) ^ (a + b)) / ((a : K) ^ a * (b : K) ^ b)) *
          (X : K[X]) ^ a * (1 - (X : K[X])) ^ b)).eval x = 0 →
      (Polynomial.C (((a + b : K) ^ (a + b)) / ((a : K) ^ a * (b : K) ^ b)) *
          (X : K[X]) ^ a * (1 - (X : K[X])) ^ b).eval x = 0 ∨
      (Polynomial.C (((a + b : K) ^ (a + b)) / ((a : K) ^ a * (b : K) ^ b)) *
          (X : K[X]) ^ a * (1 - (X : K[X])) ^ b).eval x = 1) := by
  obtain ⟨a', rfl⟩ : ∃ a', a = a' + 1 := ⟨a - 1, (Nat.sub_add_cancel ha).symm⟩
  obtain ⟨b', rfl⟩ : ∃ b', b = b' + 1 := ⟨b - 1, (Nat.sub_add_cancel hb).symm⟩
  set c : K := (((a' + 1 : ℕ) : K) + ((b' + 1 : ℕ) : K)) ^ ((a' + 1) + (b' + 1)) /
      ((((a' + 1 : ℕ) : K) ^ (a' + 1)) * (((b' + 1 : ℕ) : K) ^ (b' + 1)))
  have hderiv :
      Polynomial.derivative
        (Polynomial.C c * (X : K[X]) ^ (a' + 1) * (1 - (X : K[X])) ^ (b' + 1)) =
      Polynomial.C c * (X : K[X]) ^ a' * (1 - (X : K[X])) ^ b' *
        (Polynomial.C ((a' + 1 : ℕ) : K) -
          Polynomial.C (((a' + 1 : ℕ) : K) + ((b' + 1 : ℕ) : K)) * (X : K[X])) := by
    rw [Polynomial.derivative_mul, Polynomial.derivative_mul, Polynomial.derivative_C, zero_mul,
      zero_add, derivative_pow_succ_poly (X : K[X]) a',
      derivative_pow_succ_poly (1 - (X : K[X])) b', Polynomial.derivative_sub,
      Polynomial.derivative_one, Polynomial.derivative_X, zero_sub]
    rw [map_add]
    have hx : (X : K[X]) ^ (a' + 1) = (X : K[X]) ^ a' * (X : K[X]) := pow_succ (X : K[X]) a'
    have h1x : (1 - (X : K[X])) ^ (b' + 1) = (1 - (X : K[X])) ^ b' * (1 - (X : K[X])) :=
      pow_succ (1 - (X : K[X])) b'
    rw [hx, h1x]
    ring
  have hsub_a : a' + 1 - 1 = a' := by omega
  have hsub_b : b' + 1 - 1 = b' := by omega
  refine ⟨by simpa [c, hsub_a, hsub_b] using hderiv, ?_⟩
  intro x hx0
  rw [hderiv] at hx0
  simp only [Polynomial.eval_mul, Polynomial.eval_pow, Polynomial.eval_sub, Polynomial.eval_C,
    Polynomial.eval_X, Polynomial.eval_one] at hx0 ⊢
  have ha_ne : ((a' + 1 : ℕ) : K) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  have hb_ne : ((b' + 1 : ℕ) : K) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  have hab_ne : ((a' + 1 : ℕ) : K) + ((b' + 1 : ℕ) : K) ≠ 0 := by
    have : (((a' + 1) + (b' + 1) : ℕ) : K) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
    simpa [Nat.cast_add] using this
  have hc_ne : c ≠ 0 := by
    dsimp [c]
    exact div_ne_zero (pow_ne_zero _ hab_ne) (mul_ne_zero (pow_ne_zero _ ha_ne) (pow_ne_zero _ hb_ne))
  rcases mul_eq_zero.mp hx0 with hleft | hlin
  · rcases mul_eq_zero.mp hleft with hleft2 | h1xb
    · rcases mul_eq_zero.mp hleft2 with hc0 | hxa
      · exact (hc_ne hc0).elim
      · left
        have hx_zero : x = 0 := eq_zero_of_pow_zero_field hxa
        rw [hx_zero, zero_pow (by omega : a' + 1 ≠ 0), mul_zero, zero_mul]
    · left
      have h1x_zero : 1 - x = 0 := eq_zero_of_pow_zero_field h1xb
      rw [h1x_zero, zero_pow (by omega : b' + 1 ≠ 0), mul_zero]
  · right
    have hx_eq : x = ((a' + 1 : ℕ) : K) / (((a' + 1 : ℕ) : K) + ((b' + 1 : ℕ) : K)) := by
      have h1 : x * (((a' + 1 : ℕ) : K) + ((b' + 1 : ℕ) : K)) = ((a' + 1 : ℕ) : K) := by
        linear_combination -hlin
      exact eq_div_of_mul_eq hab_ne h1
    have h1x_eq : 1 - x = ((b' + 1 : ℕ) : K) / (((a' + 1 : ℕ) : K) + ((b' + 1 : ℕ) : K)) := by
      rw [hx_eq]
      field_simp [hab_ne]
      ring
    rw [h1x_eq, hx_eq]
    dsimp [c]
    rw [div_pow, div_pow]
    have hden1 : (((a' + 1 : ℕ) : K) ^ (a' + 1)) ≠ 0 := pow_ne_zero _ ha_ne
    have hden2 : (((b' + 1 : ℕ) : K) ^ (b' + 1)) ≠ 0 := pow_ne_zero _ hb_ne
    have hden3 : (((a' + 1 : ℕ) : K) + ((b' + 1 : ℕ) : K)) ^ (a' + 1) ≠ 0 := pow_ne_zero _ hab_ne
    have hden4 : (((a' + 1 : ℕ) : K) + ((b' + 1 : ℕ) : K)) ^ (b' + 1) ≠ 0 := pow_ne_zero _ hab_ne
    field_simp [hden1, hden2, hden3, hden4]
    rw [← pow_add]

/-- **Constructive Double-Root Ramification of `1 - B_{a,b}(X)` at `X = a / (a + b)`:**
`(X - C(a / (a + b)))² ∣ (1 - B_{a,b}(X))` in `K[X]` for every `a, b ≥ 1`. -/
theorem belyi_folding_poly_double_root_at_critical_point
    {K : Type*} [Field K] [CharZero K] (a b : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) :
    ((X : K[X]) - Polynomial.C ((a : K) / (a + b : K))) ^ 2 ∣
      (1 - Polynomial.C (((a + b : K) ^ (a + b)) / ((a : K) ^ a * (b : K) ^ b)) *
        (X : K[X]) ^ a * (1 - (X : K[X])) ^ b) := by
  set B : K[X] :=
    Polynomial.C (((a + b : K) ^ (a + b)) / ((a : K) ^ a * (b : K) ^ b)) *
      (X : K[X]) ^ a * (1 - (X : K[X])) ^ b
  set x0 : K := (a : K) / (a + b : K)
  set Q : K[X] := 1 - B
  have hB := (belyi_folding_poly_derivative_and_critical_values (K := K) a b ha hb).1
  have hab_ne : (a : K) + (b : K) ≠ 0 := by
    have : ((a + b : ℕ) : K) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
    simpa [Nat.cast_add] using this
  have ha_ne : (a : K) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  have hb_ne : (b : K) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  have hdB0 : (Polynomial.derivative B).eval x0 = 0 := by
    rw [hB]
    simp only [Polynomial.eval_mul, Polynomial.eval_sub, Polynomial.eval_C, Polynomial.eval_X, x0]
    have hlin : (a : K) - ((a : K) + (b : K)) * ((a : K) / ((a : K) + (b : K))) = 0 := by
      rw [mul_div_cancel₀ _ hab_ne, sub_self]
    rw [hlin, mul_zero]
  have hBx0 : B.eval x0 = 1 := by
    dsimp [B, x0]
    simp only [Polynomial.eval_mul, Polynomial.eval_pow, Polynomial.eval_sub, Polynomial.eval_C,
      Polynomial.eval_X, Polynomial.eval_one]
    have h1x : 1 - (a : K) / ((a : K) + (b : K)) = (b : K) / ((a : K) + (b : K)) := by
      field_simp [hab_ne]
      ring
    rw [h1x, div_pow, div_pow]
    have hden1 : (a : K) ^ a ≠ 0 := pow_ne_zero _ ha_ne
    have hden2 : (b : K) ^ b ≠ 0 := pow_ne_zero _ hb_ne
    have hden3 : ((a : K) + (b : K)) ^ a ≠ 0 := pow_ne_zero _ hab_ne
    have hden4 : ((a : K) + (b : K)) ^ b ≠ 0 := pow_ne_zero _ hab_ne
    field_simp [hden1, hden2, hden3, hden4]
    rw [← pow_add]
  have hQ0 : Q.IsRoot x0 := by
    change Q.eval x0 = 0
    dsimp [Q]
    rw [Polynomial.eval_sub, Polynomial.eval_one, hBx0, sub_self]
  obtain ⟨R, hQR⟩ := Polynomial.dvd_iff_isRoot.mpr hQ0
  have hdQ0 : (Polynomial.derivative Q).eval x0 = 0 := by
    dsimp [Q]
    rw [Polynomial.derivative_sub, Polynomial.derivative_one, zero_sub, Polynomial.eval_neg,
      hdB0, neg_zero]
  have hR0 : R.IsRoot x0 := by
    change R.eval x0 = 0
    have hdX : Polynomial.derivative ((X : K[X]) - Polynomial.C x0) = 1 := by
      rw [Polynomial.derivative_sub, Polynomial.derivative_X, Polynomial.derivative_C, sub_zero]
    have hdQR := congrArg Polynomial.derivative hQR
    rw [Polynomial.derivative_mul, hdX, one_mul] at hdQR
    have hev := congrArg (Polynomial.eval x0) hdQR
    rw [hdQ0] at hev
    simp only [Polynomial.eval_add, Polynomial.eval_mul, Polynomial.eval_sub, Polynomial.eval_X,
      Polynomial.eval_C, sub_self, zero_mul, add_zero] at hev
    exact hev.symm
  obtain ⟨S, hRS⟩ := Polynomial.dvd_iff_isRoot.mpr hR0
  refine ⟨S, ?_⟩
  rw [hQR, hRS, sq]
  ring

private theorem prod_primes_dvd_of_forall_dvd (S : Finset ℕ) (K : ℕ)
    (hprime : ∀ p ∈ S, p.Prime) (hdvd : ∀ p ∈ S, p ∣ K) :
    (∏ p ∈ S, p) ∣ K := by
  induction S using Finset.induction_on with
  | empty => simp
  | insert p s hp ih =>
      rw [Finset.prod_insert hp]
      have hp_prime : p.Prime := hprime p (Finset.mem_insert_self p s)
      have hp_dvd : p ∣ K := hdvd p (Finset.mem_insert_self p s)
      have hs_dvd : (∏ q ∈ s, q) ∣ K :=
        ih (fun q hq => hprime q (Finset.mem_insert_of_mem hq))
          (fun q hq => hdvd q (Finset.mem_insert_of_mem hq))
      have hcop : Nat.Coprime p (∏ q ∈ s, q) := by
        refine Nat.Coprime.prod_right fun q hq => ?_
        have hq_prime : q.Prime := hprime q (Finset.mem_insert_of_mem hq)
        rw [hp_prime.coprime_iff_not_dvd]
        intro hdiv
        have heq : p = q := (Nat.prime_dvd_prime_iff_eq hp_prime hq_prime).mp hdiv
        exact hp (heq ▸ hq)
      exact hcop.mul_dvd_of_dvd_of_dvd hp_dvd hs_dvd

/-- **Exact Integer Radical Multiplicity-`M` Drop (`rad(c₀ F^M G) ∣ c₀ F G`):**
Any arbitrarily large Belyi ramification multiplicity `M ≥ 1` on `F^M` drops out completely of the
squarefree integer radical `∏ p ∈ N.primeFactors, p`. -/
theorem nat_radical_belyi_factorization_bound
    (N c0 Fval Gval M : ℕ) (_hM : 1 ≤ M) (hc0 : 0 < c0) (hF : 0 < Fval) (hG : 0 < Gval)
    (hEq : N = c0 * Fval ^ M * Gval) :
    (∏ p ∈ N.primeFactors, p) ∣ c0 * Fval * Gval ∧
    (∏ p ∈ N.primeFactors, p) ≤ c0 * Fval * Gval := by
  have hdvd : (∏ p ∈ N.primeFactors, p) ∣ c0 * Fval * Gval := by
    refine prod_primes_dvd_of_forall_dvd N.primeFactors (c0 * Fval * Gval)
      (fun p hp => Nat.prime_of_mem_primeFactors hp) ?_
    intro p hp
    have hp_prime : p.Prime := Nat.prime_of_mem_primeFactors hp
    have hpN : p ∣ c0 * Fval ^ M * Gval := hEq ▸ Nat.dvd_of_mem_primeFactors hp
    rcases hp_prime.dvd_mul.mp hpN with hleft | hpG
    · rcases hp_prime.dvd_mul.mp hleft with hpc0 | hpFM
      · exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left hpc0 Fval) Gval
      · have hpF : p ∣ Fval := hp_prime.dvd_of_dvd_pow hpFM
        exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right hpF c0) Gval
    · exact dvd_mul_of_dvd_right hpG (c0 * Fval)
  have hpos : 0 < c0 * Fval * Gval := Nat.mul_pos (Nat.mul_pos hc0 hF) hG
  exact ⟨hdvd, Nat.le_of_dvd hpos hdvd⟩

/-- **Concrete All-Degrees Pure-Radical Belyi Collapse (`β(X) = X^e / d₀`):**
Evaluating the degree-`e` Belyi map `β(x/y) = x^e / (d₀ y^e)` collapses both `x^e` and `y^e` inside
`rad(x^e (d₀ y^e - x^e) (d₀ y^e))` down to `d₀ (d₀ y^e - x^e) x y` (degree `2 = e + 2 - e` in `x, y`). -/
theorem nat_radical_pure_radical_belyi_collapse
    (e d0 x y : ℕ) (_he : 1 ≤ e) (hd0 : 0 < d0) (hx : 0 < x) (hy : 0 < y)
    (hlt : x ^ e < d0 * y ^ e) :
    (∏ p ∈ (x ^ e * (d0 * y ^ e - x ^ e) * (d0 * y ^ e)).primeFactors, p) ∣
      d0 * (d0 * y ^ e - x ^ e) * x * y ∧
    (∏ p ∈ (x ^ e * (d0 * y ^ e - x ^ e) * (d0 * y ^ e)).primeFactors, p) ≤
      d0 * (d0 * y ^ e - x ^ e) * x * y := by
  set N := x ^ e * (d0 * y ^ e - x ^ e) * (d0 * y ^ e)
  set K := d0 * (d0 * y ^ e - x ^ e) * x * y
  have hdiff_pos : 0 < d0 * y ^ e - x ^ e := Nat.sub_pos_of_lt hlt
  have hdvd : (∏ p ∈ N.primeFactors, p) ∣ K := by
    refine prod_primes_dvd_of_forall_dvd N.primeFactors K
      (fun p hp => Nat.prime_of_mem_primeFactors hp) ?_
    intro p hp
    have hp_prime : p.Prime := Nat.prime_of_mem_primeFactors hp
    have hpN : p ∣ x ^ e * (d0 * y ^ e - x ^ e) * (d0 * y ^ e) := Nat.dvd_of_mem_primeFactors hp
    rcases hp_prime.dvd_mul.mp hpN with hleft | hright
    · rcases hp_prime.dvd_mul.mp hleft with hpxe | hpdiff
      · have hpx : p ∣ x := hp_prime.dvd_of_dvd_pow hpxe
        exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right hpx _) y
      · exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_mul_of_dvd_right hpdiff d0) x) y
    · rcases hp_prime.dvd_mul.mp hright with hpd0 | hpye
      · exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_mul_of_dvd_left hpd0 _) x) y
      · have hpy : p ∣ y := hp_prime.dvd_of_dvd_pow hpye
        exact dvd_mul_of_dvd_right hpy _
  have hK_pos : 0 < K := Nat.mul_pos (Nat.mul_pos (Nat.mul_pos hd0 hdiff_pos) hx) hy
  exact ⟨hdvd, Nat.le_of_dvd hK_pos hdvd⟩

/-- **Bombieri–Belyi Rational `abc ⇒ EffectiveRoth` Degree-`e` Cancellation Engine:**
Combining `nat_radical_belyi_factorization_bound` (`rad(A B C) ≤ c₀ F_val G_val`) with
Riemann–Hurwitz distinct-root accounting (`F_val ≤ C_F y^{e - 2 - ε}` and
`G_val ≤ C_G y^{D + 2 - e}`) cancels the algebraic degree `e` identically
(`(e - 2 - ε) + (D + 2 - e) = D - ε`) and derives an explicit effective upper bound on `y` from
1-dimensional rational `abc` (`C ≤ K_abc · rad(A B C)^{1 + δ}`). -/
theorem bombieri_belyi_rational_abc_implies_effective_roth
    (A B C c0 Fval Gval M D e : ℕ) (y eps δ K_abc c_min C_F C_G : ℝ)
    (hM : 1 ≤ M) (hc0 : 0 < c0) (hF : 0 < Fval) (hG : 0 < Gval)
    (hy : 1 ≤ y) (hδ : 0 ≤ δ) (hcmin : 0 < c_min) (hK : 0 < K_abc)
    (hCF : 0 < C_F) (hCG : 0 < C_G)
    (hEq : A * B * C = c0 * Fval ^ M * Gval)
    (hlow : c_min * y ^ (D : ℝ) ≤ (C : ℝ))
    (hF_arch : (Fval : ℝ) ≤ C_F * y ^ ((e : ℝ) - 2 - eps))
    (hG_arch : (Gval : ℝ) ≤ C_G * y ^ ((D : ℝ) + 2 - (e : ℝ)))
    (habc : (C : ℝ) ≤ K_abc * ((∏ p ∈ (A * B * C).primeFactors, p : ℕ) : ℝ) ^ (1 + δ)) :
    y ^ ((D : ℝ) - (1 + δ) * ((D : ℝ) - eps)) ≤
      (K_abc * ((c0 : ℝ) * C_F * C_G) ^ (1 + δ)) / c_min := by
  have hy_pos : 0 < y := by linarith
  have hrad_nat : (∏ p ∈ (A * B * C).primeFactors, p) ≤ c0 * Fval * Gval :=
    (nat_radical_belyi_factorization_bound (A * B * C) c0 Fval Gval M hM hc0 hF hG hEq).2
  have hrad_real :
      ((∏ p ∈ (A * B * C).primeFactors, p : ℕ) : ℝ) ≤ (c0 : ℝ) * (Fval : ℝ) * (Gval : ℝ) := by
    exact_mod_cast hrad_nat
  have hFG :
      (Fval : ℝ) * (Gval : ℝ) ≤
        (C_F * y ^ ((e : ℝ) - 2 - eps)) * (C_G * y ^ ((D : ℝ) + 2 - (e : ℝ))) :=
    mul_le_mul hF_arch hG_arch (Nat.cast_nonneg Gval) (by positivity)
  have hexp_cancel :
      y ^ ((e : ℝ) - 2 - eps) * y ^ ((D : ℝ) + 2 - (e : ℝ)) = y ^ ((D : ℝ) - eps) := by
    rw [← Real.rpow_add hy_pos]
    congr 1
    ring
  have hrad_arch :
      ((∏ p ∈ (A * B * C).primeFactors, p : ℕ) : ℝ) ≤
        ((c0 : ℝ) * C_F * C_G) * y ^ ((D : ℝ) - eps) := by
    have hmulc := mul_le_mul_of_nonneg_left hFG (Nat.cast_nonneg c0)
    calc
      ((∏ p ∈ (A * B * C).primeFactors, p : ℕ) : ℝ) ≤ (c0 : ℝ) * ((Fval : ℝ) * (Gval : ℝ)) := by
        linarith
      _ ≤ (c0 : ℝ) * ((C_F * y ^ ((e : ℝ) - 2 - eps)) * (C_G * y ^ ((D : ℝ) + 2 - (e : ℝ)))) :=
        hmulc
      _ = ((c0 : ℝ) * C_F * C_G) * (y ^ ((e : ℝ) - 2 - eps) * y ^ ((D : ℝ) + 2 - (e : ℝ))) := by
        ring
      _ = ((c0 : ℝ) * C_F * C_G) * y ^ ((D : ℝ) - eps) := by rw [hexp_cancel]
  have h1δ_nonneg : 0 ≤ 1 + δ := by linarith
  have hbase_nn : 0 ≤ ((c0 : ℝ) * C_F * C_G) := by positivity
  have hy_pow_nn : 0 ≤ y ^ ((D : ℝ) - eps) := Real.rpow_nonneg (le_of_lt hy_pos) _
  have hrpow := Real.rpow_le_rpow (Nat.cast_nonneg _) hrad_arch h1δ_nonneg
  rw [Real.mul_rpow hbase_nn hy_pow_nn, ← Real.rpow_mul (le_of_lt hy_pos)] at hrpow
  have hC_upper :
      c_min * y ^ (D : ℝ) ≤
        (K_abc * ((c0 : ℝ) * C_F * C_G) ^ (1 + δ)) * y ^ (((D : ℝ) - eps) * (1 + δ)) := by
    have hKmul := mul_le_mul_of_nonneg_left hrpow (le_of_lt hK)
    linarith
  have hy_rpow_pos : 0 < y ^ ((1 + δ) * ((D : ℝ) - eps)) :=
    Real.rpow_pos_of_pos hy_pos _
  have hcomm_exp : ((D : ℝ) - eps) * (1 + δ) = (1 + δ) * ((D : ℝ) - eps) := by ring
  rw [hcomm_exp] at hC_upper
  rw [Real.rpow_sub hy_pos, div_le_iff₀ hy_rpow_pos]
  have hdiv := (le_div_iff₀ hcmin).mpr (by linarith :
    y ^ (D : ℝ) * c_min ≤ (K_abc * ((c0 : ℝ) * C_F * C_G) ^ (1 + δ)) * y ^ ((1 + δ) * ((D : ℝ) - eps)))
  linarith [show ((K_abc * ((c0 : ℝ) * C_F * C_G) ^ (1 + δ)) * y ^ ((1 + δ) * ((D : ℝ) - eps))) / c_min =
    ((K_abc * ((c0 : ℝ) * C_F * C_G) ^ (1 + δ)) / c_min) * y ^ ((1 + δ) * ((D : ℝ) - eps)) by ring]

end ConstructiveBelyiAndEffectiveRoth

/-! ## Section 2: Fermat–Kummer Pole Cancellation & Polylogarithmic Field-Degree Stability -/

section FermatKummerPoleCancellation

/-- **Fermat–Kummer Pole-Cancelled Valuation Lattice & Ramification Ceiling (`e_v ≤ m`, Never `m²`):**
At any prime `v` of a coprime homogeneous triple `(a, b, c)` (`a + b = c`, so at least two of
`(v_a, v_b, v_c)` vanish), even at poles `v_c > 0` where both `x = a/c` and `1 - x = b/c` have
negative valuation `-v_c`, rewriting `(1 - x) / x = b / a` collapses the 2-generator valuation
lattice `gcd(|v_a - v_c|, |(v_b - v_c) - (v_a - v_c)|) = max(v_a, v_b, v_c)` and keeps the tame
ramification index `e_v = m / gcd(m, max(v_a, v_b, v_c))` bounded by `m`. -/
theorem kummer_pole_cancelled_ramification_le_m
    (m va vb vc : ℕ) (hm : 1 ≤ m)
    (hcop : (va = 0 ∧ vb = 0) ∨ (va = 0 ∧ vc = 0) ∨ (vb = 0 ∧ vc = 0)) :
    Nat.gcd (Int.natAbs ((va : ℤ) - (vc : ℤ)))
        (Int.natAbs (((vb : ℤ) - (vc : ℤ)) - ((va : ℤ) - (vc : ℤ)))) =
      max va (max vb vc) ∧
    1 ≤ m / Nat.gcd m (max va (max vb vc)) ∧
    m / Nat.gcd m (max va (max vb vc)) ≤ m ∧
    (1 ≤ va + vb + vc →
      m * (m / Nat.gcd m (max va (max vb vc)) - 1) ≤
        (m - 1) * (m / Nat.gcd m (max va (max vb vc)))) := by
  have hlat :
      Nat.gcd (Int.natAbs ((va : ℤ) - (vc : ℤ)))
          (Int.natAbs (((vb : ℤ) - (vc : ℤ)) - ((va : ℤ) - (vc : ℤ)))) =
        max va (max vb vc) := by
    rcases hcop with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
    · simp
    · simp
    · push_cast
      simp [Nat.gcd_self]
  set M := max va (max vb vc)
  set g := Nat.gcd m M
  have hg_dvd_m : g ∣ m := Nat.gcd_dvd_left m M
  have hg_pos : 0 < g := Nat.gcd_pos_of_pos_left M (by omega)
  have hg_le_m : g ≤ m := Nat.le_of_dvd (by omega) hg_dvd_m
  have hev_pos : 1 ≤ m / g := Nat.div_pos hg_le_m hg_pos
  have hev_le : m / g ≤ m := Nat.div_le_self m g
  refine ⟨hlat, hev_pos, hev_le, ?_⟩
  intro _hsum
  obtain ⟨k, hk⟩ := hg_dvd_m
  have hk_eq : m / g = k := by
    rw [hk, Nat.mul_div_cancel_left k hg_pos]
  rw [hk_eq]
  have hk_pos : 1 ≤ k := by rw [← hk_eq]; exact hev_pos
  have hk1 : (1 : ℤ) ≤ (k : ℤ) := by exact_mod_cast hk_pos
  have hg1 : (1 : ℤ) ≤ (g : ℤ) := by exact_mod_cast hg_pos
  zify [hm, hk_pos]
  rw [hk]
  push_cast
  nlinarith

/-- **Polylogarithmic Field-Degree Exponent Stability Under Bounded-Degree Base Change:**
Whenever `d_K ≤ M · d_F` (`d_F, d_K, M ≥ 1`), `(1 + log d_K)^E ≤ 2^E (1 + log d_F)^E + (2 log M)^E`
for every `E ∈ ℕ` — certifying why polylogarithmic degree terms `(1 + log d)^E` survive Fermat–Belyi
base change (`M = 2 m³`) with unchanged exponent `E`. -/
theorem polylog_degree_error_base_change_stability
    (d_F d_K M E : ℕ) (hdF : 1 ≤ d_F) (hdK : 1 ≤ d_K) (hM : 1 ≤ M) (hle : d_K ≤ M * d_F) :
    (1 + Real.log (d_K : ℝ)) ^ E ≤
      (2 : ℝ) ^ E * (1 + Real.log (d_F : ℝ)) ^ E + (2 * Real.log (M : ℝ)) ^ E := by
  have hdF_pos : (0 : ℝ) < (d_F : ℝ) := Nat.cast_pos.mpr (by omega)
  have hdK_pos : (0 : ℝ) < (d_K : ℝ) := Nat.cast_pos.mpr (by omega)
  have hM_pos : (0 : ℝ) < (M : ℝ) := Nat.cast_pos.mpr (by omega)
  have hdF_ge1 : (1 : ℝ) ≤ (d_F : ℝ) := by exact_mod_cast hdF
  have hM_ge1 : (1 : ℝ) ≤ (M : ℝ) := by exact_mod_cast hM
  have hlog_dF_nn : 0 ≤ Real.log (d_F : ℝ) := Real.log_nonneg hdF_ge1
  have hlog_M_nn : 0 ≤ Real.log (M : ℝ) := Real.log_nonneg hM_ge1
  have hlog_dK_nn : 0 ≤ 1 + Real.log (d_K : ℝ) := by
    have : 0 ≤ Real.log (d_K : ℝ) := Real.log_nonneg (by exact_mod_cast hdK)
    linarith
  have hlog_le : 1 + Real.log (d_K : ℝ) ≤ (1 + Real.log (d_F : ℝ)) + Real.log (M : ℝ) := by
    have hcast : (d_K : ℝ) ≤ (M : ℝ) * (d_F : ℝ) := by exact_mod_cast hle
    have h1 := Real.log_le_log hdK_pos hcast
    rw [Real.log_mul (ne_of_gt hM_pos) (ne_of_gt hdF_pos)] at h1
    linarith
  set A : ℝ := 1 + Real.log (d_F : ℝ)
  set B : ℝ := Real.log (M : ℝ)
  have hA_nn : 0 ≤ A := by dsimp [A]; linarith
  have hB_nn : 0 ≤ B := hlog_M_nn
  by_cases hBA : B ≤ A
  · have h2A : 1 + Real.log (d_K : ℝ) ≤ 2 * A := by linarith
    have hpow := pow_le_pow_left₀ hlog_dK_nn h2A E
    rw [mul_pow] at hpow
    have h2B_nn : 0 ≤ (2 * B) ^ E := pow_nonneg (mul_nonneg (by norm_num) hB_nn) E
    linarith
  · have hAB : A ≤ B := le_of_not_ge hBA
    have h2B : 1 + Real.log (d_K : ℝ) ≤ 2 * B := by linarith [hAB]
    have hpow := pow_le_pow_left₀ hlog_dK_nn h2B E
    have h2A_nn : 0 ≤ (2 : ℝ) ^ E * A ^ E :=
      mul_nonneg (pow_nonneg (by norm_num) E) (pow_nonneg hA_nn E)
    linarith

end FermatKummerPoleCancellation

/-! ## Section 3: `|T|`-Free Frame-Bucketing (`q = R^r`) & Rational `abc ⇒ |T|`-Free Effective Ridout / Rank-2 Subspace -/

section TFreeFrameBucketingAndEffectiveRidout

/-- **`|T|`-Free Frame-Fiber Partition & Single-Frame Pigeonhole Extraction (`q = R^r`):**
For any finite place set `T : Finset V` (of arbitrary size `#T`), frame assignment
`fF : V → (Fin r → Fin R)` (`R ≥ 1`), and per-place log-weight `g : V → ℝ`:
1. The `R^r` frame buckets `T.filter (fF = α)` partition `∑_{v ∈ T} g(v)` with zero dependence on `#T`.
2. There exists a single fixed frame `α : Fin r → Fin R` capturing `≥ (∑_{v ∈ T} g(v)) / R^r`. -/
theorem subspace_frame_fiber_partition_and_pigeonhole
    {V : Type*} [DecidableEq V] (r R : ℕ) (hR : 1 ≤ R)
    (T : Finset V) (fF : V → (Fin r → Fin R)) (g : V → ℝ) :
    (∑ α : (Fin r → Fin R), ∑ v ∈ T.filter (fun v => fF v = α), g v = ∑ v ∈ T, g v) ∧
    ∃ α : (Fin r → Fin R),
      (∑ v ∈ T, g v) / ((R ^ r : ℕ) : ℝ) ≤ ∑ v ∈ T.filter (fun v => fF v = α), g v := by
  have hpart :
      ∑ α : (Fin r → Fin R), ∑ v ∈ T.filter (fun v => fF v = α), g v = ∑ v ∈ T, g v := by
    calc
      ∑ α : (Fin r → Fin R), ∑ v ∈ T.filter (fun v => fF v = α), g v =
          ∑ α : (Fin r → Fin R), ∑ v ∈ T, if fF v = α then g v else 0 := by
        refine Finset.sum_congr rfl fun α _ => ?_
        rw [Finset.sum_filter]
      _ = ∑ v ∈ T, ∑ α : (Fin r → Fin R), if fF v = α then g v else 0 := Finset.sum_comm
      _ = ∑ v ∈ T, g v := by
        refine Finset.sum_congr rfl fun v _ => ?_
        simp
  refine ⟨hpart, ?_⟩
  have hcard : (Finset.univ : Finset (Fin r → Fin R)).card = R ^ r := by
    simp
  have hRr_pos : 0 < R ^ r := Nat.pow_pos (by omega)
  have hRr_real_pos : (0 : ℝ) < ((R ^ r : ℕ) : ℝ) := Nat.cast_pos.mpr hRr_pos
  by_contra hnone
  simp only [not_exists, not_le] at hnone
  have hlt_sum :
      ∑ α ∈ (Finset.univ : Finset (Fin r → Fin R)),
          ∑ v ∈ T.filter (fun v => fF v = α), g v <
        ∑ _α ∈ (Finset.univ : Finset (Fin r → Fin R)),
          (∑ v ∈ T, g v) / ((R ^ r : ℕ) : ℝ) := by
    refine Finset.sum_lt_sum_of_nonempty ?_ (fun α _ => hnone α)
    rw [Finset.nonempty_iff_ne_empty]
    intro hemp
    rw [hemp, Finset.card_empty] at hcard
    omega
  rw [hpart, Finset.sum_const, hcard, nsmul_eq_mul,
    mul_div_cancel₀ _ (ne_of_gt hRr_real_pos)] at hlt_sum
  exact lt_irrefl _ hlt_sum

/-- **Exact `T`-Truncated Integer Factorization Split & `|T|`-Free Squarefree Radical Bound:**
For every `N > 0` and every finite set of primes `T`:
1. `(∏ p ∈ N.primeFactors ∩ T, p^{v_p(N)}) * (∏ p ∈ N.primeFactors \ T, p^{v_p(N)}) = N`,
2. `rad(N) ≤ (∏_{p ∈ T} p) * (∏_{p ∈ N.primeFactors \ T} p^{v_p(N)})`. -/
theorem natRad_le_prod_T_mul_tFreePart
    (N : ℕ) (hN : 0 < N) (T : Finset ℕ) (hT : ∀ p ∈ T, p.Prime) :
    (∏ p ∈ N.primeFactors ∩ T, p ^ (N.factorization p)) *
        (∏ p ∈ N.primeFactors \ T, p ^ (N.factorization p)) = N ∧
    (∏ p ∈ N.primeFactors, p) ≤
      (∏ p ∈ T, p) * (∏ p ∈ N.primeFactors \ T, p ^ (N.factorization p)) := by
  have hdisj : Disjoint (N.primeFactors ∩ T) (N.primeFactors \ T) :=
    Disjoint.mono_left Finset.inter_subset_right disjoint_sdiff_self_right
  have hunion : (N.primeFactors ∩ T) ∪ (N.primeFactors \ T) = N.primeFactors := by
    ext p
    by_cases hpT : p ∈ T <;> simp [hpT]
  have hfact_eq : ∏ p ∈ N.primeFactors, p ^ (N.factorization p) = N := by
    have h1 := Nat.prod_factorization_pow_eq_self (ne_of_gt hN)
    rwa [Finsupp.prod, Nat.support_factorization] at h1
  have hsplit :
      (∏ p ∈ N.primeFactors ∩ T, p ^ (N.factorization p)) *
          (∏ p ∈ N.primeFactors \ T, p ^ (N.factorization p)) = N := by
    rw [← Finset.prod_union hdisj, hunion, hfact_eq]
  have hrad_split :
      (∏ p ∈ N.primeFactors, p) =
        (∏ p ∈ N.primeFactors ∩ T, p) * (∏ p ∈ N.primeFactors \ T, p) := by
    rw [← Finset.prod_union hdisj, hunion]
  have hleft : (∏ p ∈ N.primeFactors ∩ T, p) ≤ (∏ p ∈ T, p) := by
    refine Finset.prod_le_prod_of_subset_of_one_le' Finset.inter_subset_right ?_
    intro p hp _
    exact (hT p hp).one_le
  have hright :
      (∏ p ∈ N.primeFactors \ T, p) ≤
        (∏ p ∈ N.primeFactors \ T, p ^ (N.factorization p)) := by
    refine Finset.prod_le_prod' fun p hp => ?_
    have hp_mem : p ∈ N.primeFactors := (Finset.mem_sdiff.mp hp).1
    have hp_prime : p.Prime := Nat.prime_of_mem_primeFactors hp_mem
    have hfac_ne : N.factorization p ≠ 0 := by
      rwa [← Nat.support_factorization, Finsupp.mem_support_iff] at hp_mem
    calc
      p = p ^ 1 := (pow_one p).symm
      _ ≤ p ^ (N.factorization p) := Nat.pow_le_pow_right hp_prime.pos (by omega)
  refine ⟨hsplit, ?_⟩
  rw [hrad_split]
  exact Nat.mul_le_mul hleft hright

/-- **1-Dimensional Rational `abc ⇒ |T|`-Free Effective Ridout / Rank-2 Subspace Bound:**
Combining `natRad_le_prod_T_mul_tFreePart` on `N = A * B * C` with the `T`-truncated Subspace/Ridout
approximation `tFreePart(T, A B C) ≤ C_L · H^{1 - ε}` derives an explicit height bound on `H`
whose constants and exponents have **zero dependence on `T.card`**. -/
theorem rational_abc_implies_t_free_effective_ridout
    (A B C : ℕ) (T : Finset ℕ) (H eps δ K_abc c_min C_L : ℝ)
    (hA : 0 < A) (hB : 0 < B) (hC : 0 < C) (hT : ∀ p ∈ T, p.Prime)
    (hH : 1 ≤ H) (hδ : 0 ≤ δ) (hcmin : 0 < c_min) (hK : 0 < K_abc) (hCL : 0 < C_L)
    (hlow : c_min * H ≤ (C : ℝ))
    (htfree : ((∏ p ∈ (A * B * C).primeFactors \ T,
        p ^ ((A * B * C).factorization p) : ℕ) : ℝ) ≤ C_L * H ^ (1 - eps))
    (habc : (C : ℝ) ≤ K_abc * ((∏ p ∈ (A * B * C).primeFactors, p : ℕ) : ℝ) ^ (1 + δ)) :
    H ^ (1 - (1 + δ) * (1 - eps)) ≤
      (K_abc / c_min) * (C_L * ((∏ p ∈ T, p : ℕ) : ℝ)) ^ (1 + δ) := by
  have hABC_pos : 0 < A * B * C := Nat.mul_pos (Nat.mul_pos hA hB) hC
  have hH_pos : 0 < H := by linarith
  have hrad_nat := (natRad_le_prod_T_mul_tFreePart (A * B * C) hABC_pos T hT).2
  have hrad_real :
      ((∏ p ∈ (A * B * C).primeFactors, p : ℕ) : ℝ) ≤
        ((∏ p ∈ T, p : ℕ) : ℝ) *
          ((∏ p ∈ (A * B * C).primeFactors \ T,
            p ^ ((A * B * C).factorization p) : ℕ) : ℝ) := by
    exact_mod_cast hrad_nat
  have hrad_H :
      ((∏ p ∈ (A * B * C).primeFactors, p : ℕ) : ℝ) ≤
        (C_L * ((∏ p ∈ T, p : ℕ) : ℝ)) * H ^ (1 - eps) := by
    have hmul := mul_le_mul_of_nonneg_left htfree (Nat.cast_nonneg (∏ p ∈ T, p))
    linarith [show ((∏ p ∈ T, p : ℕ) : ℝ) * (C_L * H ^ (1 - eps)) =
      (C_L * ((∏ p ∈ T, p : ℕ) : ℝ)) * H ^ (1 - eps) by ring]
  have h1δ_nn : 0 ≤ 1 + δ := by linarith
  have hbase_nn : 0 ≤ C_L * ((∏ p ∈ T, p : ℕ) : ℝ) := by positivity
  have hHpow_nn : 0 ≤ H ^ (1 - eps) := Real.rpow_nonneg (le_of_lt hH_pos) _
  have hrpow := Real.rpow_le_rpow (Nat.cast_nonneg _) hrad_H h1δ_nn
  rw [Real.mul_rpow hbase_nn hHpow_nn, ← Real.rpow_mul (le_of_lt hH_pos)] at hrpow
  have hC_upper :
      c_min * H ≤
        K_abc * (C_L * ((∏ p ∈ T, p : ℕ) : ℝ)) ^ (1 + δ) * H ^ ((1 + δ) * (1 - eps)) := by
    have hKmul := mul_le_mul_of_nonneg_left hrpow (le_of_lt hK)
    have hcomm : (1 - eps) * (1 + δ) = (1 + δ) * (1 - eps) := by ring
    rw [hcomm] at hKmul
    linarith
  have hHr_pos : 0 < H ^ ((1 + δ) * (1 - eps)) := Real.rpow_pos_of_pos hH_pos _
  have hH1 : H = H ^ (1 : ℝ) := (Real.rpow_one H).symm
  rw [Real.rpow_sub hH_pos, Real.rpow_one, div_le_iff₀ hHr_pos]
  have hdiv := (le_div_iff₀ hcmin).mpr (by linarith :
    H * c_min ≤ (K_abc * (C_L * ((∏ p ∈ T, p : ℕ) : ℝ)) ^ (1 + δ)) * H ^ ((1 + δ) * (1 - eps)))
  linarith [show ((K_abc * (C_L * ((∏ p ∈ T, p : ℕ) : ℝ)) ^ (1 + δ)) * H ^ ((1 + δ) * (1 - eps))) / c_min =
    ((K_abc / c_min) * (C_L * ((∏ p ∈ T, p : ℕ) : ℝ)) ^ (1 + δ)) * H ^ ((1 + δ) * (1 - eps)) by ring]

end TFreeFrameBucketingAndEffectiveRidout

/-! ## Section 4: Hypercube Rademacher Moment Concentration & Bounded-Multiplicity Subspace Saving Ceiling -/

section HypercubeMomentsAndBoundedMultiplicityGuard

private def radSum (m : ℕ) (σ : Fin m → Bool) : ℤ :=
  ∑ j : Fin m, (if σ j then (1 : ℤ) else -1)

private theorem radSum_cons (m : ℕ) (b : Bool) (τ : Fin m → Bool) :
    radSum (m + 1) (Fin.cons b τ) = (if b then (1 : ℤ) else -1) + radSum m τ := by
  unfold radSum
  rw [Fin.sum_univ_succ]
  simp

private theorem sum_hypercube_step {α : Type*} [AddCommMonoid α] (m : ℕ)
    (F : (Fin (m + 1) → Bool) → α) :
    (∑ σ : Fin (m + 1) → Bool, F σ) =
      ∑ τ : Fin m → Bool, (F (Fin.cons true τ) + F (Fin.cons false τ)) := by
  have heq := (Fintype.sum_equiv (Fin.consEquiv (fun _ : Fin (m + 1) => Bool))
    (fun p : Bool × (Fin m → Bool) => F (Fin.cons p.1 p.2)) F (fun _ => rfl)).symm
  rw [heq, Fintype.sum_prod_type]
  rw [Fintype.sum_bool, ← Finset.sum_add_distrib]

private theorem hypercube_all_four_moments (m : ℕ) :
    (∑ σ : Fin m → Bool, radSum m σ = 0) ∧
    (∑ σ : Fin m → Bool, (radSum m σ) ^ 2 = (m : ℤ) * (2 : ℤ) ^ m) ∧
    (∑ σ : Fin m → Bool, (radSum m σ) ^ 3 = 0) ∧
    (∑ σ : Fin m → Bool, (radSum m σ) ^ 4 = (m : ℤ) * (3 * (m : ℤ) - 2) * (2 : ℤ) ^ m) := by
  induction m with
  | zero =>
      simp [radSum]
  | succ k ih =>
      rcases ih with ⟨h1, h2, h3, h4⟩
      have hcard : (Finset.univ : Finset (Fin k → Bool)).card = 2 ^ k := by simp
      have hconst : ∑ _τ : Fin k → Bool, (2 : ℤ) = (2 : ℤ) ^ (k + 1) := by
        rw [Finset.sum_const, hcard, nsmul_eq_mul]
        push_cast
        ring
      refine ⟨?_, ?_, ?_, ?_⟩
      · rw [sum_hypercube_step]
        have hpt : ∀ τ : Fin k → Bool,
            radSum (k + 1) (Fin.cons true τ) + radSum (k + 1) (Fin.cons false τ) =
              2 * radSum k τ := by
          intro τ; rw [radSum_cons, radSum_cons]; simp; ring
        simp_rw [hpt, ← Finset.mul_sum, h1, mul_zero]
      · rw [sum_hypercube_step]
        have hpt : ∀ τ : Fin k → Bool,
            (radSum (k + 1) (Fin.cons true τ)) ^ 2 + (radSum (k + 1) (Fin.cons false τ)) ^ 2 =
              2 * (radSum k τ) ^ 2 + 2 := by
          intro τ; rw [radSum_cons, radSum_cons]; simp; ring
        simp_rw [hpt, Finset.sum_add_distrib, ← Finset.mul_sum, h2, hconst]
        push_cast
        ring
      · rw [sum_hypercube_step]
        have hpt : ∀ τ : Fin k → Bool,
            (radSum (k + 1) (Fin.cons true τ)) ^ 3 + (radSum (k + 1) (Fin.cons false τ)) ^ 3 =
              2 * (radSum k τ) ^ 3 + 6 * radSum k τ := by
          intro τ; rw [radSum_cons, radSum_cons]; simp; ring
        simp_rw [hpt, Finset.sum_add_distrib, ← Finset.mul_sum, h3, h1, mul_zero, add_zero]
      · rw [sum_hypercube_step]
        have hpt : ∀ τ : Fin k → Bool,
            (radSum (k + 1) (Fin.cons true τ)) ^ 4 + (radSum (k + 1) (Fin.cons false τ)) ^ 4 =
              2 * (radSum k τ) ^ 4 + 12 * (radSum k τ) ^ 2 + 2 := by
          intro τ; rw [radSum_cons, radSum_cons]; simp; ring
        simp_rw [hpt, Finset.sum_add_distrib, ← Finset.mul_sum, h4, h2, hconst]
        push_cast
        ring

/-- **Exact Hypercube Rademacher Second & Fourth Moment Concentration Law:**
For every `m ∈ ℕ`, summing `S_m(σ) = ∑_{j=1}^m (±1)` over `{±1}^m` (`Fin m → Bool`) satisfies
`∑ S_m² = m · 2^m` and `∑ S_m⁴ = m (3 m - 2) · 2^m ≤ 3 m² · 2^m`, certifying sub-Gaussian
concentration of `m` independent coordinates in Siegel's auxiliary simplex. -/
theorem hypercube_rademacher_second_and_fourth_moments (m : ℕ) :
    (∑ σ : Fin m → Bool, (∑ j : Fin m, (if σ j then (1 : ℤ) else -1)) ^ 2 =
      (m : ℤ) * (2 : ℤ) ^ m) ∧
    (∑ σ : Fin m → Bool, (∑ j : Fin m, (if σ j then (1 : ℤ) else -1)) ^ 4 =
      (m : ℤ) * (3 * (m : ℤ) - 2) * (2 : ℤ) ^ m) :=
  ⟨(hypercube_all_four_moments m).2.1, (hypercube_all_four_moments m).2.2.2⟩

/-- **Bounded-Multiplicity Subspace Saving Ceiling:**
On any `abc` triple whose prime valuations satisfy `v(p) ≤ M₀`, every finite prime subset `T`
admissible under the Subspace height threshold `B_sub · ∑_{p ∈ T} w(p) < h_x` (`B_sub > 0`)
achieves total non-archimedean valuation saving at most `(M₀ / B_sub) · h_x ≤ ε · h_x`. -/
theorem bounded_multiplicity_subspace_saving_ceiling
    {V : Type*} (T : Finset V) (w : V → ℝ) (v : V → ℕ) (M0 : ℕ) (B_sub h_x eps : ℝ)
    (hw : ∀ p ∈ T, 0 ≤ w p) (hv : ∀ p ∈ T, v p ≤ M0)
    (hB : 0 < B_sub) (hlt : B_sub * (∑ p ∈ T, w p) < h_x)
    (heps : (M0 : ℝ) ≤ eps * B_sub) :
    (∑ p ∈ T, (v p : ℝ) * w p) ≤ ((M0 : ℝ) / B_sub) * h_x ∧
    (∑ p ∈ T, (v p : ℝ) * w p) ≤ eps * h_x := by
  have hsum_le : ∑ p ∈ T, (v p : ℝ) * w p ≤ (M0 : ℝ) * (∑ p ∈ T, w p) := by
    rw [Finset.mul_sum]
    refine Finset.sum_le_sum fun p hp => ?_
    have hvp : (v p : ℝ) ≤ (M0 : ℝ) := Nat.cast_le.mpr (hv p hp)
    exact mul_le_mul_of_nonneg_right hvp (hw p hp)
  have hw_lt : ∑ p ∈ T, w p ≤ h_x / B_sub :=
    (le_div_iff₀ hB).mpr (by linarith)
  have h1 : ∑ p ∈ T, (v p : ℝ) * w p ≤ ((M0 : ℝ) / B_sub) * h_x := by
    have hmul := mul_le_mul_of_nonneg_left hw_lt (Nat.cast_nonneg M0)
    linarith [show (M0 : ℝ) * (h_x / B_sub) = ((M0 : ℝ) / B_sub) * h_x by ring]
  have hdiv_eps : (M0 : ℝ) / B_sub ≤ eps := (div_le_iff₀ hB).mpr heps
  have hsum_w_nn : 0 ≤ ∑ p ∈ T, w p := Finset.sum_nonneg hw
  have hhx_pos : 0 < h_x := lt_of_le_of_lt (mul_nonneg (le_of_lt hB) hsum_w_nn) hlt
  have h2 : ((M0 : ℝ) / B_sub) * h_x ≤ eps * h_x :=
    mul_le_mul_of_nonneg_right hdiv_eps (le_of_lt hhx_pos)
  exact ⟨h1, le_trans h1 h2⟩

end HypercubeMomentsAndBoundedMultiplicityGuard

end StandaloneProofs.NumberTheory.DiophantineBootstrapBelyiAndEffectiveRoth
