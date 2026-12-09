import Mathlib

/-!
# Landau's Mahler-Measure Inequality (`M(P) ≤ ‖P‖_{L²(S¹)}`) and Effective Diophantine Consequences of `abc`

Two self-contained, unconditional algebraic and analytic pillars:

1. **Part I — Radical-Power Collapse & Conditional Effective Diophantine Consequences of `abc`:**
   - `radNat_dvd`, `radNat_le`, `radNat_pow_mul_dvd`, `radNat_pow_mul_le`:
     for all `a, b, c ≥ 1` and `p, q, r : ℕ`, `rad(a^p b^q c^r) ∣ a b c` and `≤ a b c`.
   - **Effective Fermat–Catalan / Beal (`abc_implies_effective_fermat_catalan`):**
     under an effective `abc` hypothesis `c ≤ K · rad(a b c)^{1 + ε}`, every coprime positive
     solution `x^p + y^q = z^r` satisfies `(z^r)^{1 - (1 + ε)(1/p + 1/q + 1/r)} ≤ K`.
   - **Effective Bounded-Exponent Fermat (`abc_implies_effective_fermat_exponent_bound`):**
     for every coprime positive solution `x^n + y^n = z^n`, `z^{n - 3(1 + ε)} ≤ K`.
   - **Effective Hall's Conjecture (`abc_implies_effective_hall_conjecture`):**
     for every coprime positive pair `x, y ≥ 1` with `x^3 ≠ y^2`,
     `max(x^3, y^2)^{1 - (5/6)(1 + ε)} ≤ K · |x^3 - y^2|^{1 + ε}`.

2. **Part II — Blaschke-Reflection Proof of Landau's Mahler-Measure Inequality (`M(P) ≤ ‖P‖_{L²(S¹)}`):**
   - Defines the algebraic Mahler measure product `mahlerProd c roots := ‖c‖ * ∏_{α ∈ roots} max 1 ‖α‖`
     and the Blaschke-reflected polynomial `blaschkeReflect c roots` replacing each outer root factor
     `(X - C α)` (`1 < ‖α‖`) with `(1 - C (star α) * X)`.
   - Proves exact unit-circle pointwise isometry `‖(blaschkeReflect c roots).eval z‖ = ‖P.eval z‖`
     for every `z : ℂ` with `‖z‖ = 1` (`blaschkeFactor_unit_circle_norm_eq`,
     `blaschkeReflect_unit_circle_norm_eq`).
   - Proves exact top-degree coefficient norm `‖(blaschkeReflect c roots).coeff roots.card‖ = mahlerProd c roots`
     (`blaschkeReflect_degree_and_top_coeff`).
   - Proves the exact circle `L²(S¹)` Parseval identity (`circle_parseval_poly`) and derives
     **Landau's Mahler-Measure Inequality (`landau_mahler_le_l2_norm`):**
     `(mahlerProd c roots)² ≤ ∑ k ∈ P.support, ‖P.coeff k‖²`, its algebraically closed
     specialization for EVERY `P : ℂ[X]` (`landau_mahler_le_l2_norm_of_poly`), the converse
     Vieta–Binomial coefficient ceiling `‖P.coeff k‖ ≤ (roots.card.choose k) * mahlerProd c roots`
     (`poly_coeff_norm_le_choose_mul_mahler`), and the universal `√6` Mahler-measure corollary for
     the normalized 6-nomial `q`-Frobenius Wronskian `(q - 1)(q^R - 1) 𝒲_R(a, b)`
     (`qFrobWronskian_six_nomial_mahler_sq_le_six`).

## Prior Art & Attribution
- **Diophantine Conjectures & Classical Conditional Reductions:** D. Masser (1985) and J. Oesterlé
  (1988, *Séminaire Bourbaki* Exp. 694) on the `abc` conjecture; H. Darmon & A. Granville (1995),
  *On the equations `z^m = F(x, y)` and `Ax^p + By^q = Cz^r`*, Bull. London Math. Soc. 27, 513–543;
  A. Granville & T. J. Tucker (2002), *It's as easy as abc*, Notices AMS 49(10), 1224–1231;
  M. Hall Jr. (1971), *The Diophantine equation `x^3 - y^2 = k`*, in *Computers in Number Theory*
  (Atkin & Birch, eds.). Provenance: **Mechanization of Known Theorem** / **Conditional Reduction /
  Cross-Domain Bridge**.
- **Landau's Mahler-Measure Inequality (`M(P) ≤ ‖P‖_{L²(S¹)}`):** E. Landau (1905), *Sur quelques
  théorèmes de M. Petrovitch relatifs aux zéros des fonctions analytiques*, Bull. Soc. Math. France
  33, 251–261; K. Mahler (1962), *On some inequalities for polynomials in several variables*,
  J. London Math. Soc. s1-37(1), 341–344 (proved here via finite Blaschke-factor reflection and
  unit-circle Parseval). Provenance: **Mechanization of Known Theorem** (with the `q`-Frobenius
  Wronskian 6-nomial `M² ≤ 6` corollary as **Conditional Reduction / Cross-Domain Bridge**).

## Scope & Non-Claims
- **No unconditional proof of the `abc` conjecture, Fermat–Catalan / Beal, Fermat's Last Theorem,
  Hall's Conjecture, or Effective Mordell over `ℚ` is claimed or proved here.**
- Every Diophantine bound in Part I is strictly **conditional**: it accepts an explicit effective
  `abc` inequality `c ≤ K · rad(a b c)^{1 + ε}` as a Lean `Prop` hypothesis and derives the stated
  consequence.
- Landau's inequality (`landau_mahler_le_l2_norm`, `landau_mahler_le_l2_norm_of_poly`), the
  Vieta–Binomial coefficient bound, and the 6-nomial `q`-Frobenius Wronskian Mahler-measure bound
  in Part II are unconditional theorems for polynomials over `ℂ` and `ℤ`.
-/

set_option autoImplicit false

namespace StandaloneProofs.NumberTheory.LandauMahlerMeasureAndEffectiveAbcConsequences

open scoped BigOperators Polynomial
open Finset

/-! ## Part I — Radical-Power Collapse & Effective Fermat–Catalan / Beal / Hall Consequences -/

/-- Exact natural radical `rad(n) = ∏_{p ∈ n.primeFactors} p`. -/
def radNat (n : ℕ) : ℕ :=
  ∏ p ∈ n.primeFactors, p

/-- For every `n : ℕ`, `radNat n ∣ n`. -/
theorem radNat_dvd (n : ℕ) : radNat n ∣ n := by
  rcases eq_or_ne n 0 with rfl | hn
  · exact dvd_zero _
  · unfold radNat
    have hprod : ∏ p ∈ n.primeFactors, p ^ (n.factorization p) = n := by
      simpa [Finsupp.prod, Nat.support_factorization] using Nat.prod_factorization_pow_eq_self hn
    conv_rhs => rw [← hprod]
    refine Finset.prod_dvd_prod_of_dvd (fun p : ℕ => p) (fun p => p ^ (n.factorization p)) fun p hp => ?_
    have hpos : 1 ≤ n.factorization p := by
      have hmem : p ∈ n.factorization.support := by rwa [Nat.support_factorization]
      exact Nat.pos_of_ne_zero (Finsupp.mem_support_iff.mp hmem)
    exact dvd_pow_self p (by omega)

/-- For every `n ≥ 1`, `radNat n ≤ n`. -/
theorem radNat_le (n : ℕ) (hn : 1 ≤ n) : radNat n ≤ n :=
  Nat.le_of_dvd (by omega) (radNat_dvd n)

/-- Every prime-factor inclusion induces divisibility of radicals. -/
theorem radNat_dvd_of_primeFactors_subset {m n : ℕ}
    (hsub : m.primeFactors ⊆ n.primeFactors) : radNat m ∣ radNat n := by
  unfold radNat
  exact Finset.prod_dvd_prod_of_subset _ _ _ hsub

/-- Radical-power collapse: `rad(a^p * b^q * c^r) ∣ a * b * c` for all positive `a, b, c`. -/
theorem radNat_pow_mul_dvd (a b c p q r : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) (hc : 1 ≤ c) :
    radNat (a ^ p * b ^ q * c ^ r) ∣ a * b * c := by
  refine dvd_trans (radNat_dvd_of_primeFactors_subset ?_) (radNat_dvd (a * b * c))
  intro ℓ hℓ
  have hℓp : Nat.Prime ℓ := Nat.prime_of_mem_primeFactors hℓ
  have hdvd : ℓ ∣ a ^ p * b ^ q * c ^ r := Nat.dvd_of_mem_primeFactors hℓ
  have hdvd_abc : ℓ ∣ a * b * c := by
    rcases hℓp.dvd_mul.mp hdvd with h12 | h3
    · rcases hℓp.dvd_mul.mp h12 with h1 | h2
      · exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (hℓp.dvd_of_dvd_pow h1) b) c
      · exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right (hℓp.dvd_of_dvd_pow h2) a) c
    · exact dvd_mul_of_dvd_right (hℓp.dvd_of_dvd_pow h3) (a * b)
  exact Nat.mem_primeFactors.mpr ⟨hℓp, hdvd_abc, by positivity⟩

/-- Radical-power inequality: `rad(a^p * b^q * c^r) ≤ a * b * c` for all positive `a, b, c`. -/
theorem radNat_pow_mul_le (a b c p q r : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) (hc : 1 ≤ c) :
    radNat (a ^ p * b ^ q * c ^ r) ≤ a * b * c :=
  Nat.le_of_dvd (by positivity) (radNat_pow_mul_dvd a b c p q r ha hb hc)

/-- **Effective Fermat–Catalan / Beal Height Ceiling from Effective `abc`:**
for any effective `abc` bound `c ≤ K · rad(a b c)^{1 + ε}` (`K > 0, ε ≥ 0`) and any coprime
positive solution `x^p + y^q = z^r`,
`(z^r)^{1 - (1 + ε)(1/p + 1/q + 1/r)} ≤ K`. -/
theorem abc_implies_effective_fermat_catalan (K ε : ℝ) (_hK : 0 < K) (hε : 0 ≤ ε)
    (habc : ∀ a b c : ℕ, 0 < a → 0 < b → a + b = c → Nat.Coprime a b →
      (c : ℝ) ≤ K * (radNat (a * b * c) : ℝ) ^ (1 + ε))
    (x y z p q r : ℕ) (hx : 1 ≤ x) (hy : 1 ≤ y) (hz : 1 ≤ z)
    (hp : 1 ≤ p) (hq : 1 ≤ q) (hr : 1 ≤ r)
    (hcop : Nat.Coprime x y) (heq : x ^ p + y ^ q = z ^ r) :
    ((z ^ r : ℕ) : ℝ) ^ (1 - (1 + ε) * ((p : ℝ)⁻¹ + (q : ℝ)⁻¹ + (r : ℝ)⁻¹)) ≤ K := by
  have hxp_pos : 0 < x ^ p := pow_pos (by omega) p
  have hyq_pos : 0 < y ^ q := pow_pos (by omega) q
  have hzr_pos : 0 < z ^ r := pow_pos (by omega) r
  have hcop_pow : Nat.Coprime (x ^ p) (y ^ q) := (hcop.pow_left p).pow_right q
  have h1 := habc (x ^ p) (y ^ q) (z ^ r) hxp_pos hyq_pos heq hcop_pow
  have hrad_le : (radNat (x ^ p * y ^ q * z ^ r) : ℝ) ≤ (x : ℝ) * (y : ℝ) * (z : ℝ) := by
    exact_mod_cast radNat_pow_mul_le x y z p q r hx hy hz
  set Z : ℝ := ((z ^ r : ℕ) : ℝ)
  have hZ_pos : 0 < Z := Nat.cast_pos.mpr hzr_pos
  have hx_pos : (0 : ℝ) < (x : ℝ) := Nat.cast_pos.mpr (by omega)
  have hy_pos : (0 : ℝ) < (y : ℝ) := Nat.cast_pos.mpr (by omega)
  have hz_pos : (0 : ℝ) < (z : ℝ) := Nat.cast_pos.mpr (by omega)
  have hp_pos : (0 : ℝ) < (p : ℝ) := Nat.cast_pos.mpr (by omega)
  have hq_pos : (0 : ℝ) < (q : ℝ) := Nat.cast_pos.mpr (by omega)
  have hr_pos : (0 : ℝ) < (r : ℝ) := Nat.cast_pos.mpr (by omega)
  have hx_le : (x : ℝ) ≤ Z ^ (p : ℝ)⁻¹ := by
    have hxp_le : (x : ℝ) ^ (p : ℝ) ≤ Z := by
      rw [Real.rpow_natCast]
      have : x ^ p ≤ z ^ r := by omega
      dsimp only [Z]
      exact_mod_cast this
    have h2 := Real.rpow_le_rpow (by positivity) hxp_le (inv_nonneg.mpr hp_pos.le)
    rw [← Real.rpow_mul hx_pos.le, mul_inv_cancel₀ hp_pos.ne', Real.rpow_one] at h2
    exact h2
  have hy_le : (y : ℝ) ≤ Z ^ (q : ℝ)⁻¹ := by
    have hyq_le : (y : ℝ) ^ (q : ℝ) ≤ Z := by
      rw [Real.rpow_natCast]
      have : y ^ q ≤ z ^ r := by omega
      dsimp only [Z]
      exact_mod_cast this
    have h2 := Real.rpow_le_rpow (by positivity) hyq_le (inv_nonneg.mpr hq_pos.le)
    rw [← Real.rpow_mul hy_pos.le, mul_inv_cancel₀ hq_pos.ne', Real.rpow_one] at h2
    exact h2
  have hz_eq : (z : ℝ) = Z ^ (r : ℝ)⁻¹ := by
    have hzr_eq : (z : ℝ) ^ (r : ℝ) = Z := by
      rw [Real.rpow_natCast]; dsimp only [Z]; push_cast; rfl
    rw [← hzr_eq, ← Real.rpow_mul hz_pos.le, mul_inv_cancel₀ hr_pos.ne', Real.rpow_one]
  have hxyz_le : (x : ℝ) * (y : ℝ) * (z : ℝ) ≤ Z ^ ((p : ℝ)⁻¹ + (q : ℝ)⁻¹ + (r : ℝ)⁻¹) := by
    rw [Real.rpow_add hZ_pos, Real.rpow_add hZ_pos, ← hz_eq]
    exact mul_le_mul_of_nonneg_right
      (mul_le_mul hx_le hy_le hy_pos.le (Real.rpow_nonneg hZ_pos.le _)) hz_pos.le
  have hrad_Z : (radNat (x ^ p * y ^ q * z ^ r) : ℝ) ^ (1 + ε) ≤
      Z ^ ((1 + ε) * ((p : ℝ)⁻¹ + (q : ℝ)⁻¹ + (r : ℝ)⁻¹)) := by
    have hcomb := le_trans hrad_le hxyz_le
    have hrpow := Real.rpow_le_rpow (Nat.cast_nonneg _) hcomb (by linarith : (0 : ℝ) ≤ 1 + ε)
    rwa [← Real.rpow_mul hZ_pos.le, mul_comm ((p : ℝ)⁻¹ + (q : ℝ)⁻¹ + (r : ℝ)⁻¹) (1 + ε)] at hrpow
  have hZ_le : Z ≤ K * Z ^ ((1 + ε) * ((p : ℝ)⁻¹ + (q : ℝ)⁻¹ + (r : ℝ)⁻¹)) :=
    le_trans h1 (mul_le_mul_of_nonneg_left hrad_Z _hK.le)
  have hsplit : Z ^ (1 - (1 + ε) * ((p : ℝ)⁻¹ + (q : ℝ)⁻¹ + (r : ℝ)⁻¹)) *
      Z ^ ((1 + ε) * ((p : ℝ)⁻¹ + (q : ℝ)⁻¹ + (r : ℝ)⁻¹)) = Z := by
    rw [← Real.rpow_add hZ_pos, sub_add_cancel, Real.rpow_one]
  have hpos_r : 0 < Z ^ ((1 + ε) * ((p : ℝ)⁻¹ + (q : ℝ)⁻¹ + (r : ℝ)⁻¹)) :=
    Real.rpow_pos_of_pos hZ_pos _
  exact le_of_mul_le_mul_right (by rwa [hsplit]) hpos_r

/-- **Effective Bounded-Exponent Fermat's Last Theorem from Effective `abc`:**
for every coprime positive solution `x^n + y^n = z^n` (`n ≥ 1`), `(z : ℝ)^(n - 3(1 + ε)) ≤ K`. -/
theorem abc_implies_effective_fermat_exponent_bound (K ε : ℝ) (hK : 0 < K) (hε : 0 ≤ ε)
    (habc : ∀ a b c : ℕ, 0 < a → 0 < b → a + b = c → Nat.Coprime a b →
      (c : ℝ) ≤ K * (radNat (a * b * c) : ℝ) ^ (1 + ε))
    (x y z n : ℕ) (hx : 1 ≤ x) (hy : 1 ≤ y) (hz : 1 ≤ z) (hn : 1 ≤ n)
    (hcop : Nat.Coprime x y) (heq : x ^ n + y ^ n = z ^ n) :
    (z : ℝ) ^ ((n : ℝ) - 3 * (1 + ε)) ≤ K := by
  have h := abc_implies_effective_fermat_catalan K ε hK hε habc x y z n n n hx hy hz hn hn hn hcop heq
  have hz_pos : (0 : ℝ) < (z : ℝ) := Nat.cast_pos.mpr (by omega)
  have hn_ne : (n : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  have hpow : ((z ^ n : ℕ) : ℝ) ^ (1 - (1 + ε) * ((n : ℝ)⁻¹ + (n : ℝ)⁻¹ + (n : ℝ)⁻¹)) =
      (z : ℝ) ^ ((n : ℝ) - 3 * (1 + ε)) := by
    rw [Nat.cast_pow, ← Real.rpow_natCast (z : ℝ) n, ← Real.rpow_mul hz_pos.le]
    congr 1
    field_simp [hn_ne]
    ring
  rwa [hpow] at h

/-- **Effective Hall's Conjecture from Effective `abc`:**
for every coprime positive pair `x, y ≥ 1` with `x^3 ≠ y^2`,
`max(x^3, y^2)^{1 - (5/6)(1 + ε)} ≤ K · |x^3 - y^2|^{1 + ε}`. -/
theorem abc_implies_effective_hall_conjecture (K ε : ℝ) (hK : 0 < K) (hε : 0 ≤ ε)
    (habc : ∀ a b c : ℕ, 0 < a → 0 < b → a + b = c → Nat.Coprime a b →
      (c : ℝ) ≤ K * (radNat (a * b * c) : ℝ) ^ (1 + ε))
    (x y : ℕ) (hx : 1 ≤ x) (hy : 1 ≤ y) (hcop : Nat.Coprime x y) (hne : x ^ 3 ≠ y ^ 2) :
    ((max (x ^ 3) (y ^ 2) : ℕ) : ℝ) ^ (1 - (5 / 6 : ℝ) * (1 + ε)) ≤
      K * (((Int.natAbs ((x : ℤ) ^ 3 - (y : ℤ) ^ 2) : ℕ) : ℝ) ^ (1 + ε)) := by
  set d : ℕ := Int.natAbs ((x : ℤ) ^ 3 - (y : ℤ) ^ 2)
  have hd_pos : 0 < d := by
    apply Int.natAbs_pos.mpr
    intro h0
    have heqZ : (x : ℤ) ^ 3 = (y : ℤ) ^ 2 := sub_eq_zero.mp h0
    exact hne (by exact_mod_cast heqZ)
  set M : ℝ := ((max (x ^ 3) (y ^ 2) : ℕ) : ℝ)
  have hM_pos : 0 < M := Nat.cast_pos.mpr (by positivity)
  have hx_pos : (0 : ℝ) < (x : ℝ) := Nat.cast_pos.mpr (by omega)
  have hy_pos : (0 : ℝ) < (y : ℝ) := Nat.cast_pos.mpr (by omega)
  have hcop32 : Nat.Coprime (x ^ 3) (y ^ 2) := (hcop.pow_left 3).pow_right 2
  have hM_le_rad : M ≤ K * (radNat (x ^ 3 * y ^ 2 * d) : ℝ) ^ (1 + ε) := by
    rcases lt_or_gt_of_ne hne with hlt | hgt
    · have hmax : max (x ^ 3) (y ^ 2) = y ^ 2 := max_eq_right hlt.le
      have hsum : x ^ 3 + d = y ^ 2 := by
        have hd_eq : d = y ^ 2 - x ^ 3 := by
          dsimp only [d]
          have hsub : ((y ^ 2 - x ^ 3 : ℕ) : ℤ) = (y : ℤ) ^ 2 - (x : ℤ) ^ 3 := by
            rw [Nat.cast_sub hlt.le]; push_cast; rfl
          have hneg : (x : ℤ) ^ 3 - (y : ℤ) ^ 2 = -((y ^ 2 - x ^ 3 : ℕ) : ℤ) := by linarith
          rw [hneg, Int.natAbs_neg, Int.natAbs_natCast]
        omega
      have hcop_xd : Nat.Coprime (x ^ 3) d := by
        have : Nat.Coprime (x ^ 3) (x ^ 3 + d) := by rwa [hsum]
        exact (Nat.coprime_self_add_right (m := x ^ 3) (n := d)).mp this
      have h1 := habc (x ^ 3) d (y ^ 2) (by positivity) hd_pos hsum hcop_xd
      have hmul_eq : x ^ 3 * d * y ^ 2 = x ^ 3 * y ^ 2 * d := by ring
      rw [hmul_eq] at h1
      have hM_eq : M = ((y ^ 2 : ℕ) : ℝ) := by dsimp only [M]; rw [hmax]
      rw [hM_eq]; exact h1
    · have hmax : max (x ^ 3) (y ^ 2) = x ^ 3 := max_eq_left hgt.le
      have hsum : y ^ 2 + d = x ^ 3 := by
        have hd_eq : d = x ^ 3 - y ^ 2 := by
          dsimp only [d]
          have hsub : ((x ^ 3 - y ^ 2 : ℕ) : ℤ) = (x : ℤ) ^ 3 - (y : ℤ) ^ 2 := by
            rw [Nat.cast_sub hgt.le]; push_cast; rfl
          rw [← hsub, Int.natAbs_natCast]
        omega
      have hcop_yd : Nat.Coprime (y ^ 2) d := by
        have : Nat.Coprime (y ^ 2) (y ^ 2 + d) := by rw [hsum]; exact hcop32.symm
        exact (Nat.coprime_self_add_right (m := y ^ 2) (n := d)).mp this
      have h1 := habc (y ^ 2) d (x ^ 3) (by positivity) hd_pos hsum hcop_yd
      have hmul_eq : y ^ 2 * d * x ^ 3 = x ^ 3 * y ^ 2 * d := by ring
      rw [hmul_eq] at h1
      have hM_eq : M = ((x ^ 3 : ℕ) : ℝ) := by dsimp only [M]; rw [hmax]
      rw [hM_eq]; exact h1
  have hrad_le : (radNat (x ^ 3 * y ^ 2 * d) : ℝ) ≤ (x : ℝ) * (y : ℝ) * (d : ℝ) := by
    have := radNat_pow_mul_le x y d 3 2 1 hx hy hd_pos
    simpa [pow_one] using (show (radNat (x ^ 3 * y ^ 2 * d ^ 1) : ℝ) ≤ (x : ℝ) * (y : ℝ) * (d : ℝ) from by
      exact_mod_cast this)
  have hx_le : (x : ℝ) ≤ M ^ ((1 / 3 : ℝ)) := by
    have h3 : (x : ℝ) ^ (3 : ℝ) ≤ M := by
      rw [Real.rpow_ofNat]
      have : x ^ 3 ≤ max (x ^ 3) (y ^ 2) := le_max_left _ _
      dsimp only [M]
      exact_mod_cast this
    have h2 := Real.rpow_le_rpow (by positivity) h3 (by norm_num : (0 : ℝ) ≤ 1 / 3)
    rw [← Real.rpow_mul hx_pos.le] at h2
    norm_num at h2
    exact h2
  have hy_le : (y : ℝ) ≤ M ^ ((1 / 2 : ℝ)) := by
    have h2' : (y : ℝ) ^ (2 : ℝ) ≤ M := by
      rw [Real.rpow_ofNat]
      have : y ^ 2 ≤ max (x ^ 3) (y ^ 2) := le_max_right _ _
      dsimp only [M]
      exact_mod_cast this
    have h2 := Real.rpow_le_rpow (by positivity) h2' (by norm_num : (0 : ℝ) ≤ 1 / 2)
    rw [← Real.rpow_mul hy_pos.le] at h2
    norm_num at h2
    exact h2
  have hxy_le : (x : ℝ) * (y : ℝ) ≤ M ^ ((5 / 6 : ℝ)) := by
    have h56 : (5 / 6 : ℝ) = (1 / 3 : ℝ) + (1 / 2 : ℝ) := by norm_num
    rw [h56, Real.rpow_add hM_pos]
    exact mul_le_mul hx_le hy_le hy_pos.le (Real.rpow_nonneg hM_pos.le _)
  have hrad_M : (radNat (x ^ 3 * y ^ 2 * d) : ℝ) ^ (1 + ε) ≤
      M ^ ((5 / 6 : ℝ) * (1 + ε)) * (d : ℝ) ^ (1 + ε) := by
    have hcomb : (radNat (x ^ 3 * y ^ 2 * d) : ℝ) ≤ M ^ (5 / 6 : ℝ) * (d : ℝ) :=
      le_trans hrad_le (mul_le_mul_of_nonneg_right hxy_le (Nat.cast_nonneg d))
    have hr := Real.rpow_le_rpow (Nat.cast_nonneg _) hcomb (by linarith : (0 : ℝ) ≤ 1 + ε)
    rw [Real.mul_rpow (Real.rpow_nonneg hM_pos.le _) (Nat.cast_nonneg d),
        ← Real.rpow_mul hM_pos.le] at hr
    exact hr
  have hM_le : M ≤ K * (M ^ ((5 / 6 : ℝ) * (1 + ε)) * (d : ℝ) ^ (1 + ε)) :=
    le_trans hM_le_rad (mul_le_mul_of_nonneg_left hrad_M hK.le)
  have hsplit : M ^ (1 - (5 / 6 : ℝ) * (1 + ε)) * M ^ ((5 / 6 : ℝ) * (1 + ε)) = M := by
    rw [← Real.rpow_add hM_pos, sub_add_cancel, Real.rpow_one]
  have hpos_m : 0 < M ^ ((5 / 6 : ℝ) * (1 + ε)) := Real.rpow_pos_of_pos hM_pos _
  refine le_of_mul_le_mul_right ?_ hpos_m
  rw [hsplit]
  calc M ≤ K * (M ^ ((5 / 6 : ℝ) * (1 + ε)) * (d : ℝ) ^ (1 + ε)) := hM_le
    _ = K * (d : ℝ) ^ (1 + ε) * M ^ ((5 / 6 : ℝ) * (1 + ε)) := by ring

/-! ## Part II — Circle Parseval Identity & Blaschke-Reflection Proof of Landau's Inequality -/

/-- Exact circle Fourier orthogonality on `[0, 2π]` for every integer frequency `n : ℤ`. -/
theorem integral_exp_int_mul_I_zero_two_pi (n : ℤ) :
    ∫ θ in (0 : ℝ)..(2 * Real.pi), Complex.exp ((n : ℂ) * (θ : ℂ) * Complex.I) =
      if n = 0 then (2 * Real.pi : ℂ) else 0 := by
  by_cases hn : n = 0
  · subst hn
    simp
  · rw [if_neg hn]
    have hc : (n : ℂ) * Complex.I ≠ 0 :=
      mul_ne_zero (Int.cast_ne_zero.mpr hn) Complex.I_ne_zero
    have heq : (fun θ : ℝ => Complex.exp ((n : ℂ) * (θ : ℂ) * Complex.I)) =
        (fun θ : ℝ => Complex.exp (((n : ℂ) * Complex.I) * (θ : ℂ))) := by
      funext θ; congr 1; ring
    rw [heq, integral_exp_mul_complex hc]
    have hexp : Complex.exp (((n : ℂ) * Complex.I) * ((2 * Real.pi : ℝ) : ℂ)) = 1 := by
      have harg : ((n : ℂ) * Complex.I) * ((2 * Real.pi : ℝ) : ℂ) =
          (n : ℂ) * (2 * Real.pi * Complex.I) := by push_cast; ring
      rw [harg]
      exact Complex.exp_int_mul_two_pi_mul_I n
    push_cast at hexp
    simp [hexp]

private theorem eval_poly_circle_eq_sum (P : ℂ[X]) (r θ : ℝ) :
    P.eval ((r : ℂ) * Complex.exp ((θ : ℂ) * Complex.I)) =
      ∑ n ∈ P.support, P.coeff n * ((r : ℂ) ^ n) *
        Complex.exp ((n : ℂ) * (θ : ℂ) * Complex.I) := by
  rw [Polynomial.eval_eq_sum]
  refine Finset.sum_congr rfl fun n _ => ?_
  dsimp only
  rw [mul_pow, ← Complex.exp_nat_mul]
  have harg : (n : ℂ) * ((θ : ℂ) * Complex.I) = (n : ℂ) * (θ : ℂ) * Complex.I := by ring
  rw [harg]; ring

/-- **Exact Circle `L²` Parseval Identity** for every complex polynomial `P : ℂ[X]` and `r : ℝ`. -/
theorem circle_parseval_poly (P : ℂ[X]) (r : ℝ) :
    ∫ θ in (0 : ℝ)..(2 * Real.pi), ‖P.eval ((r : ℂ) * Complex.exp ((θ : ℂ) * Complex.I))‖ ^ 2 =
      (2 * Real.pi) * ∑ n ∈ P.support, ‖P.coeff n‖ ^ 2 * r ^ (2 * n) := by
  have hnorm : ∀ θ : ℝ,
      ‖P.eval ((r : ℂ) * Complex.exp ((θ : ℂ) * Complex.I))‖ ^ 2 =
        (∑ n ∈ P.support, ∑ m ∈ P.support,
          P.coeff n * star (P.coeff m) * ((r : ℂ) ^ (n + m)) *
            Complex.exp ((((n : ℤ) - (m : ℤ) : ℤ) : ℂ) * (θ : ℂ) * Complex.I)).re := by
    intro θ
    set z : ℂ := P.eval ((r : ℂ) * Complex.exp ((θ : ℂ) * Complex.I))
    have h1 : ‖z‖ ^ 2 = (z * star z).re := by
      rw [Complex.star_def, Complex.mul_conj', ← Complex.ofReal_pow, Complex.ofReal_re]
    rw [h1]
    congr 1
    dsimp only [z]
    rw [eval_poly_circle_eq_sum, star_sum, Finset.sum_mul]
    refine Finset.sum_congr rfl fun n _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun m _ => ?_
    simp only [star_mul, star_pow, Complex.star_def, Complex.conj_ofReal]
    have hconj : (starRingEnd ℂ) (Complex.exp ((m : ℂ) * (θ : ℂ) * Complex.I)) =
        Complex.exp (-((m : ℂ) * (θ : ℂ) * Complex.I)) := by
      rw [← Complex.exp_conj]
      congr 1
      simp [Complex.conj_I]
    rw [hconj]
    have hexp :
        Complex.exp ((n : ℂ) * (θ : ℂ) * Complex.I) *
          Complex.exp (-((m : ℂ) * (θ : ℂ) * Complex.I)) =
        Complex.exp ((((n : ℤ) - (m : ℤ) : ℤ) : ℂ) * (θ : ℂ) * Complex.I) := by
      rw [← Complex.exp_add]
      congr 1
      push_cast; ring
    calc
      P.coeff n * (r : ℂ) ^ n * Complex.exp ((n : ℂ) * (θ : ℂ) * Complex.I) *
          (Complex.exp (-((m : ℂ) * (θ : ℂ) * Complex.I)) *
            ((r : ℂ) ^ m * (starRingEnd ℂ) (P.coeff m)))
          = P.coeff n * star (P.coeff m) * ((r : ℂ) ^ n * (r : ℂ) ^ m) *
              (Complex.exp ((n : ℂ) * (θ : ℂ) * Complex.I) *
                Complex.exp (-((m : ℂ) * (θ : ℂ) * Complex.I))) := by
            rw [Complex.star_def]; ring
      _ = P.coeff n * star (P.coeff m) * (r : ℂ) ^ (n + m) *
            Complex.exp ((((n : ℤ) - (m : ℤ) : ℤ) : ℂ) * (θ : ℂ) * Complex.I) := by
            rw [← pow_add, hexp]
  simp_rw [hnorm]
  have hint_c : IntervalIntegrable
      (fun θ : ℝ => ∑ n ∈ P.support, ∑ m ∈ P.support,
        P.coeff n * star (P.coeff m) * ((r : ℂ) ^ (n + m)) *
          Complex.exp ((((n : ℤ) - (m : ℤ) : ℤ) : ℂ) * (θ : ℂ) * Complex.I))
      MeasureTheory.volume 0 (2 * Real.pi) :=
    (Continuous.intervalIntegrable (by fun_prop) _ _)
  change (∫ θ in (0 : ℝ)..(2 * Real.pi),
      Complex.reCLM (∑ n ∈ P.support, ∑ m ∈ P.support,
        P.coeff n * star (P.coeff m) * ((r : ℂ) ^ (n + m)) *
          Complex.exp ((((n : ℤ) - (m : ℤ) : ℤ) : ℂ) * (θ : ℂ) * Complex.I))) = _
  rw [ContinuousLinearMap.intervalIntegral_comp_comm Complex.reCLM hint_c]
  rw [intervalIntegral.integral_finsetSum]
  · simp only [Complex.reCLM_apply, Complex.re_sum, Finset.mul_sum]
    refine Finset.sum_congr rfl fun n hn => ?_
    rw [intervalIntegral.integral_finsetSum]
    · rw [Finset.sum_eq_single n]
      · simp only [sub_self, Int.cast_zero, zero_mul, Complex.exp_zero,
            intervalIntegral.integral_const, sub_zero]
        have hre : ((2 * Real.pi : ℝ) •
            (P.coeff n * star (P.coeff n) * (r : ℂ) ^ (n + n))).re =
            (2 * Real.pi) * (‖P.coeff n‖ ^ 2 * r ^ (2 * n)) := by
          rw [Complex.real_smul, Complex.star_def, Complex.mul_conj', ← Complex.ofReal_pow,
              ← Complex.ofReal_pow, ← Complex.ofReal_mul, ← Complex.ofReal_mul, Complex.ofReal_re]
          have h2 : n + n = 2 * n := by omega
          rw [h2]
        simpa [Complex.real_smul] using hre
      · intro m _ hmn
        rw [intervalIntegral.integral_const_mul]
        have hsub : (n : ℤ) - (m : ℤ) ≠ 0 := by omega
        rw [integral_exp_int_mul_I_zero_two_pi ((n : ℤ) - (m : ℤ)), if_neg hsub, mul_zero]
      · intro hnot; exact absurd hn hnot
    · intro m _; exact Continuous.intervalIntegrable (by fun_prop) _ _
  · intro n _; exact Continuous.intervalIntegrable (by fun_prop) _ _

/-- Algebraic Mahler measure product `M(c, roots) = ‖c‖ · ∏_{α ∈ roots} max(1, ‖α‖)`. -/
noncomputable def mahlerProd (c : ℂ) (roots : Multiset ℂ) : ℝ :=
  ‖c‖ * (roots.map (fun α : ℂ => max 1 ‖α‖)).prod

/-- The split polynomial `C c * ∏_{α ∈ roots} (X - C α)`. -/
noncomputable def splitPoly (c : ℂ) (roots : Multiset ℂ) : ℂ[X] :=
  Polynomial.C c * (roots.map (fun α : ℂ => Polynomial.X - Polynomial.C α)).prod

/-- Blaschke factor of a single root `α`: keeps `(X - C α)` when `‖α‖ ≤ 1`, and reflects
outer roots (`1 < ‖α‖`) to `(1 - C (star α) * X)`. -/
noncomputable def blaschkeFactor (α : ℂ) : ℂ[X] :=
  if ‖α‖ ≤ 1 then Polynomial.X - Polynomial.C α else 1 - Polynomial.C (star α) * Polynomial.X

/-- Full Blaschke-reflected polynomial `C c * ∏_{α ∈ roots} blaschkeFactor α`. -/
noncomputable def blaschkeReflect (c : ℂ) (roots : Multiset ℂ) : ℂ[X] :=
  Polynomial.C c * (roots.map blaschkeFactor).prod

/-- **Unit-Circle Pointwise Isometry of a Single Blaschke Reflection:**
for every `α, z : ℂ` with `‖z‖ = 1`, `‖(blaschkeFactor α).eval z‖ = ‖z - α‖`. -/
theorem blaschkeFactor_unit_circle_norm_eq (α z : ℂ) (hz : ‖z‖ = 1) :
    ‖(blaschkeFactor α).eval z‖ = ‖z - α‖ := by
  unfold blaschkeFactor
  split_ifs with hα
  · simp
  · simp only [Polynomial.eval_sub, Polynomial.eval_one, Polynomial.eval_mul, Polynomial.eval_C,
      Polynomial.eval_X]
    have hsq : ‖1 - star α * z‖ ^ 2 = ‖z - α‖ ^ 2 := by
      have h1 : ∀ w : ℂ, ‖w‖ ^ 2 = (w * star w).re := fun w => by
        rw [Complex.star_def, Complex.mul_conj', ← Complex.ofReal_pow, Complex.ofReal_re]
      have hzz : z * star z = 1 := by
        rw [Complex.star_def, Complex.mul_conj', hz]; norm_num
      rw [h1, h1]
      congr 1
      simp only [star_sub, star_one, star_mul, star_star]
      calc (1 - star α * z) * (1 - star z * α)
          = 1 - star α * z - star z * α + (star α * α) * (z * star z) := by ring
        _ = (z * star z) - star α * z - star z * α + (star α * α) * 1 := by rw [hzz]
        _ = (z - α) * (star z - star α) := by ring
    nlinarith [norm_nonneg (1 - star α * z), norm_nonneg (z - α)]

/-- **Unit-Circle Pointwise Isometry of Full Blaschke Reflection:**
for every `c : ℂ`, `roots : Multiset ℂ`, and `z : ℂ` with `‖z‖ = 1`,
`‖(blaschkeReflect c roots).eval z‖ = ‖(splitPoly c roots).eval z‖`. -/
theorem blaschkeReflect_unit_circle_norm_eq (c : ℂ) (roots : Multiset ℂ) (z : ℂ) (hz : ‖z‖ = 1) :
    ‖(blaschkeReflect c roots).eval z‖ = ‖(splitPoly c roots).eval z‖ := by
  unfold blaschkeReflect splitPoly
  rw [Polynomial.eval_mul, Polynomial.eval_mul, Polynomial.eval_C,
      norm_mul, norm_mul]
  congr 1
  induction roots using Multiset.induction_on with
  | empty => simp
  | cons α s ih =>
    simp only [Multiset.map_cons, Multiset.prod_cons, Polynomial.eval_mul, norm_mul]
    rw [blaschkeFactor_unit_circle_norm_eq α z hz, ih]
    simp

/-- Degree upper bound and exact top-degree coefficient of `blaschkeReflect`:
`natDegree ≤ roots.card` and `‖(blaschkeReflect c roots).coeff roots.card‖ = mahlerProd c roots`. -/
theorem blaschkeReflect_degree_and_top_coeff (c : ℂ) (roots : Multiset ℂ) :
    (∀ k, Multiset.card roots < k → (blaschkeReflect c roots).coeff k = 0) ∧
      ‖(blaschkeReflect c roots).coeff (Multiset.card roots)‖ = mahlerProd c roots := by
  unfold blaschkeReflect mahlerProd
  have hcore : ∀ (s : Multiset ℂ),
      (∀ k, s.card < k → (s.map blaschkeFactor).prod.coeff k = 0) ∧
      ‖(s.map blaschkeFactor).prod.coeff s.card‖ = (s.map (fun α : ℂ => max 1 ‖α‖)).prod := by
    intro s
    induction s using Multiset.induction_on with
    | empty =>
      refine ⟨fun k hk => ?_, by simp⟩
      simp only [Multiset.card_zero] at hk
      simp [Polynomial.coeff_one, Nat.ne_of_gt hk]
    | cons α s ih =>
      rcases ih with ⟨hdeg_s, htop_s⟩
      have hbf_deg : ∀ k, 1 < k → (blaschkeFactor α).coeff k = 0 := by
        intro k hk
        unfold blaschkeFactor
        split_ifs
        · simp [Polynomial.coeff_X, Polynomial.coeff_C, show 1 ≠ k by omega, show k ≠ 0 by omega]
        · rw [Polynomial.coeff_sub, Polynomial.coeff_one, Polynomial.coeff_C_mul, Polynomial.coeff_X]
          simp [show k ≠ 0 by omega, show 1 ≠ k by omega]
      have hbf_top : ‖(blaschkeFactor α).coeff 1‖ = max 1 ‖α‖ := by
        unfold blaschkeFactor
        split_ifs with hα
        · simp [max_eq_left hα]
        · push Not at hα
          rw [Polynomial.coeff_sub, Polynomial.coeff_one, Polynomial.coeff_C_mul, Polynomial.coeff_X]
          simp [max_eq_right hα.le]
      simp only [Multiset.map_cons, Multiset.prod_cons, Multiset.card_cons]
      constructor
      · intro k hk
        rw [Polynomial.coeff_mul]
        refine Finset.sum_eq_zero fun ab hab => ?_
        have hsum : ab.1 + ab.2 = k := by simpa using hab
        by_cases h1 : 1 < ab.1
        · rw [hbf_deg ab.1 h1, zero_mul]
        · have h2 : s.card < ab.2 := by omega
          rw [hdeg_s ab.2 h2, mul_zero]
      · rw [Polynomial.coeff_mul]
        rw [Finset.sum_eq_single (1, s.card)]
        · rw [norm_mul, hbf_top, htop_s]
        · intro ab hab hne
          have hsum : ab.1 + ab.2 = s.card + 1 := by simpa using hab
          by_cases h1 : 1 < ab.1
          · rw [hbf_deg ab.1 h1, zero_mul]
          · have h2 : s.card < ab.2 := by
              have : ab.1 ≠ 1 := fun h => hne (Prod.ext h (by omega))
              omega
            rw [hdeg_s ab.2 h2, mul_zero]
        · intro hnot
          exfalso
          apply hnot
          simp [Nat.add_comm]
  rcases hcore roots with ⟨hdeg, htop⟩
  constructor
  · intro k hk
    rw [Polynomial.coeff_C_mul, hdeg k hk, mul_zero]
  · rw [Polynomial.coeff_C_mul, norm_mul, htop]

/-- **Landau's Mahler-Measure Inequality (`M(P)² ≤ ‖P‖_{L²(S¹)}²`) via Blaschke Reflection & Parseval:**
for every leading coefficient `c : ℂ` and root multiset `roots : Multiset ℂ`,
`(‖c‖ · ∏_{α ∈ roots} max(1, ‖α‖))² ≤ ∑ k ∈ P.support, ‖P.coeff k‖²`. -/
theorem landau_mahler_le_l2_norm (c : ℂ) (roots : Multiset ℂ) :
    (mahlerProd c roots) ^ 2 ≤
      ∑ k ∈ (splitPoly c roots).support, ‖(splitPoly c roots).coeff k‖ ^ 2 := by
  set P := splitPoly c roots
  set Q := blaschkeReflect c roots
  have hl2_eq :
      ∑ k ∈ Q.support, ‖Q.coeff k‖ ^ 2 = ∑ k ∈ P.support, ‖P.coeff k‖ ^ 2 := by
    have hP := circle_parseval_poly P 1
    have hQ := circle_parseval_poly Q 1
    have hint_eq :
        ∫ θ in (0 : ℝ)..(2 * Real.pi), ‖Q.eval ((1 : ℂ) * Complex.exp ((θ : ℂ) * Complex.I))‖ ^ 2 =
        ∫ θ in (0 : ℝ)..(2 * Real.pi), ‖P.eval ((1 : ℂ) * Complex.exp ((θ : ℂ) * Complex.I))‖ ^ 2 := by
      refine intervalIntegral.integral_congr fun θ _ => ?_
      have hz1 : ‖(1 : ℂ) * Complex.exp ((θ : ℂ) * Complex.I)‖ = 1 := by
        rw [one_mul, Complex.norm_exp_ofReal_mul_I]
      rw [blaschkeReflect_unit_circle_norm_eq c roots _ hz1]
    simp only [one_pow, mul_one, Complex.ofReal_one] at hP hQ
    rw [hQ, hP] at hint_eq
    exact mul_left_cancel₀ (by positivity : (2 * Real.pi : ℝ) ≠ 0) hint_eq
  rw [← hl2_eq, ← (blaschkeReflect_degree_and_top_coeff c roots).2]
  by_cases hmem : Multiset.card roots ∈ Q.support
  · exact Finset.single_le_sum (f := fun k => ‖Q.coeff k‖ ^ 2) (fun _ _ => sq_nonneg _) hmem
  · have hc0 : Q.coeff (Multiset.card roots) = 0 := by
      simpa [Polynomial.mem_support_iff] using hmem
    rw [hc0, norm_zero, zero_pow (by omega)]
    exact Finset.sum_nonneg fun _ _ => sq_nonneg _

/-- **Landau's Mahler-Measure Inequality for Every Complex Polynomial `P : ℂ[X]`:**
`(‖P.leadingCoeff‖ · ∏_{α ∈ P.roots} max(1, ‖α‖))² ≤ ∑ k ∈ P.support, ‖P.coeff k‖²`. -/
theorem landau_mahler_le_l2_norm_of_poly (P : ℂ[X]) :
    (mahlerProd P.leadingCoeff P.roots) ^ 2 ≤
      ∑ k ∈ P.support, ‖P.coeff k‖ ^ 2 := by
  have hsplit : splitPoly P.leadingCoeff P.roots = P := by
    unfold splitPoly
    exact Polynomial.C_leadingCoeff_mul_prod_multiset_X_sub_C
      (IsAlgClosed.splits P).natDegree_eq_card_roots.symm
  have h := landau_mahler_le_l2_norm P.leadingCoeff P.roots
  rwa [hsplit] at h

/-- **Converse Vieta–Binomial Coefficient Bound (`‖P.coeff k‖ ≤ (roots.card.choose k) * M(P)`):** -/
theorem poly_coeff_norm_le_choose_mul_mahler (c : ℂ) (roots : Multiset ℂ) (k : ℕ) :
    ‖(splitPoly c roots).coeff k‖ ≤ ((Multiset.card roots).choose k : ℝ) * mahlerProd c roots := by
  unfold splitPoly mahlerProd
  rw [Polynomial.coeff_C_mul, norm_mul]
  have hmul : ((Multiset.card roots).choose k : ℝ) * (‖c‖ * (roots.map (fun α : ℂ => max 1 ‖α‖)).prod) =
      ‖c‖ * (((Multiset.card roots).choose k : ℝ) * (roots.map (fun α : ℂ => max 1 ‖α‖)).prod) := by
    ring
  rw [hmul]
  clear hmul
  refine mul_le_mul_of_nonneg_left ?_ (norm_nonneg c)
  induction roots using Multiset.induction_on generalizing k with
  | empty =>
    cases k with
    | zero => simp
    | succ k' => simp [Polynomial.coeff_one]
  | cons α s ih =>
    simp only [Multiset.map_cons, Multiset.prod_cons, Multiset.card_cons]
    set P := (s.map (fun β : ℂ => Polynomial.X - Polynomial.C β)).prod
    set M := (s.map (fun β : ℂ => max 1 ‖β‖)).prod
    have hM_nn : 0 ≤ M := Multiset.prod_nonneg fun x hx => by
      rcases Multiset.mem_map.mp hx with ⟨β, _, rfl⟩
      exact le_trans zero_le_one (le_max_left 1 ‖β‖)
    have h1_le : (1 : ℝ) ≤ max 1 ‖α‖ := le_max_left 1 ‖α‖
    have hα_le : ‖α‖ ≤ max 1 ‖α‖ := le_max_right 1 ‖α‖
    cases k with
    | zero =>
      rw [sub_mul, Polynomial.coeff_sub, Polynomial.mul_coeff_zero, Polynomial.coeff_X_zero,
          zero_mul, zero_sub, norm_neg, Polynomial.coeff_C_mul, norm_mul, Nat.choose_zero_right,
          Nat.cast_one, one_mul]
      have h0 := ih 0
      simp only [Nat.choose_zero_right, Nat.cast_one, one_mul] at h0
      calc ‖α‖ * ‖P.coeff 0‖ ≤ (max 1 ‖α‖) * M :=
        mul_le_mul hα_le h0 (norm_nonneg _) (le_trans zero_le_one h1_le)
    | succ k' =>
      rw [sub_mul, Polynomial.coeff_sub, Polynomial.coeff_X_mul, Polynomial.coeff_C_mul]
      have htri := norm_sub_le (P.coeff k') (α * P.coeff (k' + 1))
      rw [norm_mul] at htri
      have hA := ih k'
      have hB := ih (k' + 1)
      have hch : ((s.card + 1).choose (k' + 1) : ℝ) =
          (s.card.choose k' : ℝ) + (s.card.choose (k' + 1) : ℝ) := by
        rw [Nat.choose_succ_succ]; push_cast; ring
      rw [hch]
      calc ‖P.coeff k' - α * P.coeff (k' + 1)‖
          ≤ ‖P.coeff k'‖ + ‖α‖ * ‖P.coeff (k' + 1)‖ := htri
        _ ≤ (s.card.choose k' : ℝ) * M + ‖α‖ * ((s.card.choose (k' + 1) : ℝ) * M) :=
            add_le_add hA (mul_le_mul_of_nonneg_left hB (norm_nonneg α))
        _ ≤ (s.card.choose k' : ℝ) * (max 1 ‖α‖ * M) +
              (s.card.choose (k' + 1) : ℝ) * (max 1 ‖α‖ * M) := by
            refine add_le_add ?_ ?_
            · have : M ≤ max 1 ‖α‖ * M := by nlinarith
              exact mul_le_mul_of_nonneg_left this (Nat.cast_nonneg _)
            · have h2 : ‖α‖ * M ≤ max 1 ‖α‖ * M := mul_le_mul_of_nonneg_right hα_le hM_nn
              have h3 : (s.card.choose (k' + 1) : ℝ) * (‖α‖ * M) ≤
                  (s.card.choose (k' + 1) : ℝ) * (max 1 ‖α‖ * M) :=
                mul_le_mul_of_nonneg_left h2 (Nat.cast_nonneg _)
              linarith
        _ = ((s.card.choose k' : ℝ) + (s.card.choose (k' + 1) : ℝ)) * (max 1 ‖α‖ * M) := by ring

/-! ## Part III — Universal `√6` Mahler-Measure Bound for the 6-Nomial `q`-Frobenius Wronskian -/

/-- Concrete `q`-integer `[n]_q = ∑ k < n, X^k ∈ ℤ[X]`. -/
noncomputable def qInt (n : ℕ) : ℤ[X] :=
  ∑ k ∈ Finset.range n, (Polynomial.X : ℤ[X]) ^ k

/-- Frobenius polynomial endomorphism `φ_m : ℤ[X] →+* ℤ[X]` sending `X ↦ X^m`. -/
noncomputable def qFrob (m : ℕ) : ℤ[X] →+* ℤ[X] :=
  Polynomial.eval₂RingHom Polynomial.C ((Polynomial.X : ℤ[X]) ^ m)

/-- The `q`-Frobenius Wronskian `𝒲_R(a, b)(q) = [a]_q φ_R([a + b]_q) - φ_R([a]_q) [a + b]_q ∈ ℤ[X]`. -/
noncomputable def qFrobWronskian (R a b : ℕ) : ℤ[X] :=
  qInt a * qFrob R (qInt (a + b)) - qFrob R (qInt a) * qInt (a + b)

private theorem X_sub_one_mul_qInt (n : ℕ) :
    (Polynomial.X - 1 : ℤ[X]) * qInt n = Polynomial.X ^ n - 1 := by
  unfold qInt
  rw [mul_comm]
  exact geom_sum_mul (Polynomial.X : ℤ[X]) n

/-- **Universal 6-Nomial Identity for the `q`-Frobenius Wronskian:**
`(q - 1)(q^R - 1) 𝒲_R(a, b) = q^{R(a+b)+a} - q^{Ra+(a+b)} - q^{R(a+b)} + q^{Ra} + q^{a+b} - q^a`. -/
theorem qFrobWronskian_six_nomial_identity (R a b : ℕ) :
    ((Polynomial.X : ℤ[X]) - 1) * ((Polynomial.X : ℤ[X]) ^ R - 1) * qFrobWronskian R a b =
      (Polynomial.X : ℤ[X]) ^ (R * (a + b) + a) - (Polynomial.X : ℤ[X]) ^ (R * a + (a + b)) -
      (Polynomial.X : ℤ[X]) ^ (R * (a + b)) + (Polynomial.X : ℤ[X]) ^ (R * a) +
      (Polynomial.X : ℤ[X]) ^ (a + b) - (Polynomial.X : ℤ[X]) ^ a := by
  have hmul : ∀ n : ℕ, ((Polynomial.X : ℤ[X]) ^ R - 1) * qFrob R (qInt n) =
      (Polynomial.X : ℤ[X]) ^ (R * n) - 1 := by
    intro n
    have h := congr_arg (qFrob R) (X_sub_one_mul_qInt n)
    simpa [qFrob, map_mul, map_sub, map_one, ← pow_mul] using h
  unfold qFrobWronskian
  calc ((Polynomial.X : ℤ[X]) - 1) * ((Polynomial.X : ℤ[X]) ^ R - 1) *
        (qInt a * qFrob R (qInt (a + b)) - qFrob R (qInt a) * qInt (a + b))
      = (((Polynomial.X : ℤ[X]) - 1) * qInt a) * (((Polynomial.X : ℤ[X]) ^ R - 1) * qFrob R (qInt (a + b))) -
        (((Polynomial.X : ℤ[X]) - 1) * qInt (a + b)) * (((Polynomial.X : ℤ[X]) ^ R - 1) * qFrob R (qInt a)) := by
          ring
    _ = ((Polynomial.X : ℤ[X]) ^ a - 1) * ((Polynomial.X : ℤ[X]) ^ (R * (a + b)) - 1) -
        ((Polynomial.X : ℤ[X]) ^ (a + b) - 1) * ((Polynomial.X : ℤ[X]) ^ (R * a) - 1) := by
          rw [X_sub_one_mul_qInt, X_sub_one_mul_qInt, hmul, hmul]
    _ = (Polynomial.X : ℤ[X]) ^ (R * (a + b) + a) - (Polynomial.X : ℤ[X]) ^ (R * a + (a + b)) -
        (Polynomial.X : ℤ[X]) ^ (R * (a + b)) + (Polynomial.X : ℤ[X]) ^ (R * a) +
        (Polynomial.X : ℤ[X]) ^ (a + b) - (Polynomial.X : ℤ[X]) ^ a := by
          simp only [pow_add]
          ring

/-- **Exact `L²(S¹)` Parseval Norm `= √6` for the Normalized `q`-Frobenius Wronskian:**
whenever `a, b ≥ 1`, `R ≥ 2`, `R * a ≠ a + b`, and `R * b ≠ a + b`, all 6 exponents are pairwise
distinct and the squared `L²(S¹)` norm of `(q - 1)(q^R - 1) 𝒲_R(a, b)` equals `6`. -/
theorem qFrobWronskian_six_nomial_l2_sq_eq_six (R a b : ℕ)
    (ha : 1 ≤ a) (hb : 1 ≤ b) (hR : 2 ≤ R)
    (hne1 : R * a ≠ a + b) (hne2 : R * b ≠ a + b) :
    let P : ℤ[X] := ((Polynomial.X : ℤ[X]) - 1) * ((Polynomial.X : ℤ[X]) ^ R - 1) * qFrobWronskian R a b
    P.support.sum (fun d => (P.coeff d) ^ 2) = 6 := by
  intro P
  set e0 : ℕ := R * (a + b) + a
  set e1 : ℕ := R * a + (a + b)
  set e2 : ℕ := R * (a + b)
  set e3 : ℕ := R * a
  set e4 : ℕ := a + b
  set e5 : ℕ := a
  have hP : P = (Polynomial.X : ℤ[X]) ^ e0 - (Polynomial.X : ℤ[X]) ^ e1 - (Polynomial.X : ℤ[X]) ^ e2 +
      (Polynomial.X : ℤ[X]) ^ e3 + (Polynomial.X : ℤ[X]) ^ e4 - (Polynomial.X : ℤ[X]) ^ e5 :=
    qFrobWronskian_six_nomial_identity R a b
  have h01 : e0 ≠ e1 := by dsimp [e0, e1]; nlinarith
  have h02 : e0 ≠ e2 := by dsimp [e0, e2]; omega
  have h03 : e0 ≠ e3 := by dsimp [e0, e3]; nlinarith
  have h04 : e0 ≠ e4 := by dsimp [e0, e4]; nlinarith
  have h05 : e0 ≠ e5 := by dsimp [e0, e5]; nlinarith
  have h12 : e1 ≠ e2 := by
    dsimp [e1, e2]
    intro h
    apply hne2
    have hdist : R * (a + b) = R * a + R * b := by ring
    omega
  have h13 : e1 ≠ e3 := by dsimp [e1, e3]; omega
  have h14 : e1 ≠ e4 := by dsimp [e1, e4]; nlinarith
  have h15 : e1 ≠ e5 := by dsimp [e1, e5]; nlinarith
  have h23 : e2 ≠ e3 := by dsimp [e2, e3]; nlinarith
  have h24 : e2 ≠ e4 := by dsimp [e2, e4]; nlinarith
  have h25 : e2 ≠ e5 := by dsimp [e2, e5]; nlinarith
  have h34 : e3 ≠ e4 := by dsimp [e3, e4]; exact hne1
  have h35 : e3 ≠ e5 := by dsimp [e3, e5]; nlinarith
  have h45 : e4 ≠ e5 := by dsimp [e4, e5]; omega
  clear_value e0 e1 e2 e3 e4 e5
  let S : Finset ℕ := {e0, e1, e2, e3, e4, e5}
  have hcoeff : ∀ d : ℕ, P.coeff d =
      (if d = e0 then (1 : ℤ) else 0) - (if d = e1 then 1 else 0) -
      (if d = e2 then 1 else 0) + (if d = e3 then 1 else 0) +
      (if d = e4 then 1 else 0) - (if d = e5 then 1 else 0) := by
    intro d
    rw [hP]
    simp [Polynomial.coeff_X_pow]
  have hsupp : P.support = S := by
    ext d
    simp only [Polynomial.mem_support_iff, hcoeff d, S, Finset.mem_insert, Finset.mem_singleton]
    by_cases h0 : d = e0
    · subst h0; simp [h01, h02, h03, h04, h05]
    · by_cases h1 : d = e1
      · subst h1; simp [h01.symm, h12, h13, h14, h15]
      · by_cases h2 : d = e2
        · subst h2; simp [h02.symm, h12.symm, h23, h24, h25]
        · by_cases h3 : d = e3
          · subst h3; simp [h03.symm, h13.symm, h23.symm, h34, h35]
          · by_cases h4 : d = e4
            · subst h4; simp [h04.symm, h14.symm, h24.symm, h34.symm, h45]
            · by_cases h5 : d = e5
              · subst h5; simp [h05.symm, h15.symm, h25.symm, h35.symm, h45.symm]
              · simp [h0, h1, h2, h3, h4, h5]
  rw [hsupp]
  have hsq : ∀ d ∈ S, (P.coeff d) ^ 2 = (1 : ℤ) := by
    intro d hd
    simp only [S, Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl | rfl | rfl | rfl
    · simp [hcoeff, h01, h02, h03, h04, h05]
    · simp [hcoeff, h01.symm, h12, h13, h14, h15]
    · simp [hcoeff, h02.symm, h12.symm, h23, h24, h25]
    · simp [hcoeff, h03.symm, h13.symm, h23.symm, h34, h35]
    · simp [hcoeff, h04.symm, h14.symm, h24.symm, h34.symm, h45]
    · simp [hcoeff, h05.symm, h15.symm, h25.symm, h35.symm, h45.symm]
  rw [Finset.sum_congr rfl hsq, Finset.sum_const, nsmul_eq_mul, mul_one]
  have hcard : S.card = 6 := by
    dsimp only [S]
    rw [Finset.card_insert_of_notMem, Finset.card_insert_of_notMem,
        Finset.card_insert_of_notMem, Finset.card_insert_of_notMem,
        Finset.card_insert_of_notMem, Finset.card_singleton]
    all_goals simp [h01, h02, h03, h04, h05, h12, h13, h14, h15, h23, h24, h25, h34, h35, h45]
  exact_mod_cast hcard

/-- **Universal `√6` Mahler-Measure Bound for the Normalized `q`-Frobenius Wronskian:**
for every `R ≥ 2`, `a, b ≥ 1` with `R * a ≠ a + b` and `R * b ≠ a + b`, the normalized
`q`-Frobenius Wronskian `P := ((q - 1)(q^R - 1) 𝒲_R(a, b)).map (Int.castRingHom ℂ)` satisfies
`(mahlerProd P.leadingCoeff P.roots)² ≤ 6`, independent of `a, b, R`. -/
theorem qFrobWronskian_six_nomial_mahler_sq_le_six (R a b : ℕ)
    (ha : 1 ≤ a) (hb : 1 ≤ b) (hR : 2 ≤ R)
    (hne1 : R * a ≠ a + b) (hne2 : R * b ≠ a + b) :
    let P : ℂ[X] := ((Polynomial.X - 1) * (Polynomial.X ^ R - 1) * qFrobWronskian R a b).map (Int.castRingHom ℂ)
    (mahlerProd P.leadingCoeff P.roots) ^ 2 ≤ 6 := by
  intro P
  have hlandau := landau_mahler_le_l2_norm_of_poly P
  have hZ := qFrobWronskian_six_nomial_l2_sq_eq_six R a b ha hb hR hne1 hne2
  set Q : ℤ[X] := (Polynomial.X - 1) * (Polynomial.X ^ R - 1) * qFrobWronskian R a b
  have hP_eq : P = Q.map (Int.castRingHom ℂ) := rfl
  have hsum_eq : (∑ k ∈ P.support, ‖P.coeff k‖ ^ 2) = (∑ k ∈ Q.support, (Q.coeff k : ℝ) ^ 2) := by
    have hsupp : P.support = Q.support := by
      ext k
      rw [hP_eq, Polynomial.mem_support_iff, Polynomial.mem_support_iff, Polynomial.coeff_map,
        eq_intCast, Int.cast_ne_zero]
    rw [hsupp]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [hP_eq, Polynomial.coeff_map, eq_intCast, Complex.norm_intCast, sq_abs]
  have hZ_R : (∑ k ∈ Q.support, (Q.coeff k : ℝ) ^ 2) = 6 := by
    have h1 : (∑ k ∈ Q.support, (Q.coeff k : ℤ) ^ 2 : ℤ) = 6 := hZ
    exact_mod_cast h1
  linarith [hlandau, hsum_eq, hZ_R]

end StandaloneProofs.NumberTheory.LandauMahlerMeasureAndEffectiveAbcConsequences
