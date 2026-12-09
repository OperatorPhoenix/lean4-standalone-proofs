import Mathlib

/-!
# Polynomial Mason–Stothers (`K[X]` `abc`), Buium–Borger `p`-Derivations, Prime-Indexed Witt Carry `H²(𝔽_p, 𝔽_p)` & the `p`-Wronskian Multiplicity-Trap Wall

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
contrasting why the polynomial `abc` theorem (Mason–Stothers) succeeds unconditionally over `K[X]`
against the exact algebraic obstructions separating characteristic-0 integer arithmetic (`ℤ`) from
function-field differentiation, together with the Frey–Hellegouarch carry ratio, orbifold
Bogomolov–Miyaoka–Yau / Xiao slope anatomy, and the genus-2 Picard–Parshin curve scaling laws:

1. **Section 1 — Local-Only Finite-Prime No-Go, `ℤ`-Derivation No-Go & Polynomial Wronskian Anchor:**
   - `local_finite_primes_unbounded_multiplicity`: for any finite prime set `S` and exponent `e`,
     there exist coprime `a + b = c` with `∀ p ∈ S, p^e ∣ c`.
   - `int_derivation_eq_zero`: every `ℤ`-derivation `Derivation ℤ ℤ M` vanishes identically.
   - `poly_wronskian_abc_identity` & `poly_pow_dvd_derivative_and_wronskian`: over any `CommRing K`,
     `a + b = c` gives `a b' - a' b = a c' - a' c = c b' - c' b` and drops prime-power multiplicity
     for `a, b, c` simultaneously.

2. **Section 2 — Full Characteristic-Free Polynomial Mason–Stothers Theorem (`K[X]` `abc`):**
   - `poly_radical_gcd_dvd_wronskian`: over any field `K` (no `CharZero` hypothesis), pairwise-coprime
     `a + b = c` satisfies `gcd(abc, (abc)') ∣ gcd(a, a') * gcd(b, b') * gcd(c, c') ∣ W(a, b)`.
   - `poly_mason_stothers_degree_wall`: `max(deg a, deg b, deg c) + 1 ≤ deg(abc / gcd(abc, (abc)'))`
     whenever `W(a, b) ≠ 0`.
   - `poly_mason_stothers_sharp_witness`: explicit sharp equality witness `a = (X² - 1)²`,
     `b = 4 X²`, `c = (X² + 1)²` in `ℚ[X]`.

3. **Section 3 — Buium–Borger `p`-Derivations, Witt Carry 2-Cocycles & Frey–Hellegouarch Bridge:**
   - `pDerivation p n = (n - n^p) / p` satisfies `p * δ_p(n) = n - n^p`, multiplicity drop
     `p^e ∣ n → 2 ≤ e → p^(e-1) ∣ δ_p(n)`, and the `Λ`-ring multiplicative Leibniz law.
   - `carryCocycle p a b = ((a + b)^p - a^p - b^p) / p` is a normalized symmetric 2-cocycle,
     strictly non-coboundary mod `p` (`carryCocycle_mod_p_not_coboundary`), with archimedean blowup
     `a^(p-1) b ≤ C_p(a, b)`.
   - Exact `p = 2, 3, 5, 7` carry formulas, geometric progression `C_3 C_7 = C_5²`, Frey–Hellegouarch
     discriminant identity `c₄³ - c₆² = 1728 Δ`, exact carry ratio `j(E_{a,b}) = 256 C_5³ / C_3⁵`
     (`frey_jInv_eq_borger_carry_ratio`), and radical conservation `frey_delta_radical_dvd`.

4. **Section 4 — Prime-Indexed `H²(𝔽_p, 𝔽_p)` Group Cohomology & Odd-Prime Valuation Rigidity:**
   - `pow_add_prime_mul_mod_sq` & `carryCocycle_mod_p_well_defined`: mod-`p` descent to
     `carryCocycleZMod p : ZMod p → ZMod p → ZMod p`.
   - `borgerCarryFactor_isCocycle`, `borgerCarryFactor_not_coboundary`, and
     `borgerCarryH2Class_ne_zero`: infinite prime-indexed family of nontrivial 2-cohomology classes
     in Mathlib's `groupCohomology.H2`, recovering the nonsplit `1 → C₂ → C₄ → C₂ → 1` cocycle at
     `p = 2` (`borgerCarryFactor_two_eq_nonsplitC2Factor`).
   - `carryCocycle_odd_prime_factor`, `carryCocycle_odd_prime_dvd_abc`, and
     `carryCocycle_odd_prime_prime_pow_iff`: for every odd prime `p`, `C_p(a, b) = a b (a + b) Q_p(a, b)`
     with `p ∤ Q_p(a, b)` whenever `gcd(a, b) = 1` and `p ∣ a b (a + b)`, giving exact `p`-adic
     valuation conservation `p^e ∣ C_p(a, b) ↔ p^e ∣ a b (a + b)`.

5. **Section 5 — The Single-Prime `p`-Wronskian Multiplicity-Trap Wall:**
   - `borgerWronskian p a b = a^p δ_p(b) - b^p δ_p(a)` satisfies `p W_p(a, b) = a b (a^(p-1) - b^(p-1))`,
     carry-cocycle defect `W_p(a, a + b) - W_p(a, b) = -a C_p(a, b)`, and exact `p`-adic drop
     `borgerWronskian_exact_p_drop`.
   - `borgerWronskian_other_prime_no_drop`: for every odd prime `p` and every `q` coprime to `p`,
     `q^e ∣ a b (a + b) ⇒ q^e ∣ W_p(a, b)` — zero multiplicity drop at every other prime.

6. **Section 6 — Orbifold Bogomolov–Miyaoka–Yau `bmyRho`, Noether–Xiao Amplification & Genus-2 Picard–Parshin Anatomy:**
   - Variational characterization `bmyRho g s = min_{α ∈ [0, 1]} (2 (g - 1) (1 - α) + 3 s α²)`
     (`bmyRho_eq_min_orbifold_interp`, `bmyRho_bounds`, `bmyRho_monotone`).
   - `noether_xiao_implies_delta_bound` & `noether_xiao_bmy_delta_amplification`: Noether `12 λ = κ + δ`
     + Xiao `κ ≥ (4(g - 1)/g) λ` mechanically force `δ ≤ ((2g + 1)/(g - 1)) κ` and the `4g + 2`
     discriminant slope.
   - `picardParshin_vertical_wronskian_numerator`, `picardParshin_integral_detDegree_shift`, and
     `picardParshin_theta_orbifold_regime` for the genus-2 curve `Y³ = X²(X - c)(X - a)`.

## Prior Art & Attribution
- **Polynomial Mason–Stothers Theorem:** W. W. Stothers (1981), *Polynomial identities and
  Hauptmoduln*, Q. J. Math. 32(3), 349–370; R. C. Mason (1984), *Diophantine Equations over
  Function Fields*, LMS Lecture Note Series 96, Cambridge Univ. Press; elementary Wronskian/gcd
  proof following Noah Snyder (2000), *An alternate proof of Mason's theorem*, Elem. Math. 55(3),
  93–94. Provenance: **Mechanization of Known Theorem** (characteristic-free over any field `K`
  with nonzero Wronskian `W(a, b) ≠ 0`).
- **$p$-Derivations & $\Lambda$-Ring Carry Cocycles:** Alexandru Buium (mid-1990s, arithmetic
  $p$-derivations $\delta_p$ and arithmetic jet spaces); James Borger (2009), *Lambda-rings and
  the field with one element*, arXiv:0906.3146. Provenance: **Mechanization of Known Theorem**.
- **Cauchy–Mirimanoff Factorizations & Frey–Hellegouarch Curve:** A.-L. Cauchy (1839) and
  D. Mirimanoff (1903) on $(x + y)^p - x^p - y^p$; Y. Hellegouarch (1971), *Points d'ordre fini
  des variétés abéliennes de dimension un*; G. Frey (1986), *Links between stable elliptic curves
  and certain Diophantine equations*, Ann. Univ. Saraviensis 1(1), 1–40. Provenance: **Mechanization
  of Known Theorem** (with explicit ratio identity $j(E_{a,b}) = 256 C_5^3 / C_3^5$).
- **Single-Prime $p$-Wronskian Multiplicity Trap (`borgerWronskian_other_prime_no_drop`):**
  Proves that while $W_p(a, b) = a^p \delta_p(b) - b^p \delta_p(a)$ drops $p$-adic multiplicity by
  $1$, every coprime prime power $q^e \mid ab(a+b)$ divides $W_p(a, b)$ with zero drop.
  Provenance: **Exact Sharpening / Boundary Counterexample** (**No Prior Art Found** under query
  `"Borger" "p-derivation" "Wronskian" "abc" OR "Mason-Stothers"`).
- **Arithmetic BMY, Orbifold Euler Numbers & Xiao's Slope Inequality:** G. Xiao (1987), *Fibered
  algebraic surfaces with low slope*, Math. Ann. 276(3), 449–466; A. N. Parshin (1988), *The
  Bogomolov–Miyaoka–Yau inequality for arithmetical surfaces and its applications*, Prog. Math. 75,
  299–312; L. Moret-Bailly (1990), *Hauteurs et classes de Chern sur les surfaces arithmétiques*,
  Astérisque 183, 37–58; A. Langer (2003), *Logarithmic orbifold Euler numbers of surfaces with
  applications*, Proc. LMS (3) 86(2), 358–396. The piecewise-hyperbolic function `bmyRho` also
  analyzes the orbifold conductance-to-curvature formula appearing in **Levent Alpöge's** public
  Lean 4 `statements_only.tar.gz` (`BogomolovMiyaokaYau`, December 7, 2026). Provenance:
  **Mechanization of Known Theorem** / **Exact Sharpening / Boundary Counterexample**.

## Scope & Non-Claims
- All theorems in this file are unconditional over `K[X]`, `ℤ`, `ZMod p`, and `ℝ`.
- The polynomial Mason–Stothers theorem does **not** imply the integer `abc` conjecture over `ℚ`
  or Effective Mordell over `ℚ`: as formalized here, every `ℤ`-derivation on `ℤ` vanishes
  identically (`int_derivation_eq_zero`), finite-prime local tests fail unconditionally, and
  single-prime Buium–Borger `p`-Wronskians suffer zero multiplicity drop at all primes `q ≠ p`.
- The orbifold BMY / Noether–Xiao inequalities are purely algebraic/variational consequences of
  explicit slope hypotheses; this file does **not** prove the arithmetic Bogomolov–Miyaoka–Yau
  inequality or the `abc` conjecture over `ℚ`.
-/

set_option autoImplicit false

namespace StandaloneProofs.NumberTheory.PolynomialMasonStothersAndCarryWronskian

open scoped BigOperators
open Finset Polynomial CategoryTheory

/-! ## Section 1: Local-Only Finite-Prime No-Go, `ℤ`-Derivation No-Go & Polynomial Wronskian Anchor -/

section LocalAndDerivationNoGo

/-- **Local-Only Finite-Prime No-Go:**
For any finite set of primes `S` and any exponent `e : ℕ`, there exist coprime positive integers
`a + b = c` whose sum `c` is divisible by `p^e` for every `p ∈ S`.
Hence no purely finite-prime local test can bound `log c / log rad(abc)`. -/
theorem local_finite_primes_unbounded_multiplicity (S : Finset ℕ) (hS : ∀ p ∈ S, p.Prime) (e : ℕ) :
    ∃ a b c : ℕ, 0 < a ∧ 0 < b ∧ a.Coprime b ∧ a + b = c ∧ ∀ p ∈ S, p ^ e ∣ c := by
  let M : ℕ := 2 * (∏ p ∈ S, p) ^ e
  have hprod_pos : 0 < ∏ p ∈ S, p := Finset.prod_pos (fun p hp => (hS p hp).pos)
  have hM_ge2 : 2 ≤ M := by
    have h1 : 1 ≤ (∏ p ∈ S, p) ^ e := Nat.one_le_pow e _ hprod_pos
    omega
  refine ⟨1, M - 1, M, by omega, by omega, Nat.coprime_one_left _, by omega, ?_⟩
  intro p hp
  have hdvd_prod : p ∣ ∏ q ∈ S, q := Finset.dvd_prod_of_mem _ hp
  have hdvd_pow : p ^ e ∣ (∏ q ∈ S, q) ^ e := pow_dvd_pow_of_dvd hdvd_prod e
  exact dvd_mul_of_dvd_right hdvd_pow 2

/-- **`ℤ`-Derivation No-Go:**
Every additive Leibniz derivation `D : Derivation ℤ ℤ M` into any `ℤ`-module `M` is identically `0`. -/
theorem int_derivation_eq_zero (M : Type*) [AddCommGroup M] [Module ℤ M]
    (D : Derivation ℤ ℤ M) : D = 0 := by
  ext n
  have hmap : D n = D (n • (1 : ℤ)) := by simp
  rw [hmap, map_zsmul, D.map_one_eq_zero, Derivation.zero_apply]
  exact zsmul_zero n

/-- **Positive Anchor (`K[X]` Mason–Stothers Wronskian Identity):**
Over any commutative ring `K`, `a + b = c` forces the three-way Wronskian identity
`a b' - a' b = a c' - a' c = c b' - c' b`. -/
theorem poly_wronskian_abc_identity {K : Type*} [CommRing K] (a b c : K[X]) (hsum : a + b = c) :
    a * derivative b - derivative a * b = a * derivative c - derivative a * c ∧
    a * derivative b - derivative a * b = c * derivative b - derivative c * b := by
  have hd : derivative a + derivative b = derivative c := by rw [← map_add, hsum]
  constructor
  · rw [← hd, ← hsum]; ring
  · rw [← hd, ← hsum]; ring

/-- **Positive Anchor (`K[X]` Multiplicity Drop):**
If `f^(e + 1) ∣ a`, then `f^e ∣ derivative a` and `f^e ∣ a * derivative b - derivative a * b`. -/
theorem poly_pow_dvd_derivative_and_wronskian {K : Type*} [CommRing K]
    (f a b : K[X]) (e : ℕ) (hdvd : f ^ (e + 1) ∣ a) :
    f ^ e ∣ derivative a ∧ f ^ e ∣ (a * derivative b - derivative a * b) := by
  rcases hdvd with ⟨q, rfl⟩
  have hd : derivative (f ^ (e + 1) * q) =
      f ^ e * (((e + 1 : ℕ) : K[X]) * derivative f * q + f * derivative q) := by
    rw [derivative_mul, derivative_pow, Nat.add_sub_cancel, map_natCast, pow_succ]
    ring
  have h1 : f ^ e ∣ derivative (f ^ (e + 1) * q) := ⟨_, hd⟩
  have h2 : f ^ e ∣ f ^ (e + 1) * q := by
    rw [pow_succ]
    exact ⟨f * q, by ring⟩
  exact ⟨h1, dvd_sub (dvd_mul_of_dvd_left h2 _) (dvd_mul_of_dvd_left h1 _)⟩

end LocalAndDerivationNoGo

/-! ## Section 2: Full Characteristic-Free Polynomial Mason–Stothers (`abc` Over Any Field `K[X]`) -/

section PolynomialMasonStothers

variable {K : Type*} [Field K] [DecidableEq K]

private lemma wronskian_natDegree_le_add_sub_one (u v : K[X])
    (hw : u * derivative v - derivative u * v ≠ 0) :
    (u * derivative v - derivative u * v).natDegree + 1 ≤ u.natDegree + v.natDegree := by
  have hnot_both0 : ¬ (u.natDegree = 0 ∧ v.natDegree = 0) := by
    rintro ⟨hu, hv⟩
    have hdu : derivative u = 0 :=
      Polynomial.natDegree_eq_zero.mp hu |> fun ⟨c, hc⟩ => by rw [← hc, derivative_C]
    have hdv : derivative v = 0 :=
      Polynomial.natDegree_eq_zero.mp hv |> fun ⟨c, hc⟩ => by rw [← hc, derivative_C]
    exact hw (by simp [hdu, hdv])
  have h1 : (u * derivative v).natDegree + 1 ≤ u.natDegree + v.natDegree := by
    by_cases hdv : derivative v = 0
    · rw [hdv, mul_zero, Polynomial.natDegree_zero]
      omega
    · have hv_pos : 0 < v.natDegree := by
        by_contra h0
        have hv0' : v.natDegree = 0 := by omega
        rcases Polynomial.natDegree_eq_zero.mp hv0' with ⟨c, hc⟩
        exact hdv (by rw [← hc, derivative_C])
      have hdv_lt : (derivative v).natDegree < v.natDegree :=
        Polynomial.natDegree_derivative_lt hv_pos.ne'
      have hmul := Polynomial.natDegree_mul_le (p := u) (q := derivative v)
      omega
  have h2 : (derivative u * v).natDegree + 1 ≤ u.natDegree + v.natDegree := by
    by_cases hdu : derivative u = 0
    · rw [hdu, zero_mul, Polynomial.natDegree_zero]
      omega
    · have hu_pos : 0 < u.natDegree := by
        by_contra h0
        have hu0' : u.natDegree = 0 := by omega
        rcases Polynomial.natDegree_eq_zero.mp hu0' with ⟨c, hc⟩
        exact hdu (by rw [← hc, derivative_C])
      have hdu_lt : (derivative u).natDegree < u.natDegree :=
        Polynomial.natDegree_derivative_lt hu_pos.ne'
      have hmul := Polynomial.natDegree_mul_le (p := derivative u) (q := v)
      omega
  have hsub := Polynomial.natDegree_sub_le (u * derivative v) (derivative u * v)
  omega

/-- Exact pairwise-coprime radical-gcd factorization in `K[X]` (arbitrary characteristic):
`gcd(a b c, (a b c)') ∣ gcd(a, a') * gcd(b, b') * gcd(c, c') ∣ W(a, b)`. -/
theorem poly_radical_gcd_dvd_wronskian (a b c : K[X])
    (hsum : a + b = c) (hcop : IsCoprime a b) :
    EuclideanDomain.gcd (a * b * c) (derivative (a * b * c)) ∣
        EuclideanDomain.gcd a (derivative a) *
          EuclideanDomain.gcd b (derivative b) *
          EuclideanDomain.gcd c (derivative c) ∧
    EuclideanDomain.gcd a (derivative a) *
        EuclideanDomain.gcd b (derivative b) *
        EuclideanDomain.gcd c (derivative c) ∣
      (a * derivative b - derivative a * b) := by
  let ga := EuclideanDomain.gcd a (derivative a)
  let gb := EuclideanDomain.gcd b (derivative b)
  let gc := EuclideanDomain.gcd c (derivative c)
  have hcop_ac : IsCoprime a c := by
    rcases hcop with ⟨u, v, huv⟩
    exact ⟨u - v, v, by rw [← hsum]; linear_combination huv⟩
  have hcop_bc : IsCoprime b c := by
    rcases hcop with ⟨u, v, huv⟩
    exact ⟨v - u, u, by rw [← hsum]; linear_combination huv⟩
  have hga_a : ga ∣ a := EuclideanDomain.gcd_dvd_left a (derivative a)
  have hga_da : ga ∣ derivative a := EuclideanDomain.gcd_dvd_right a (derivative a)
  have hgb_b : gb ∣ b := EuclideanDomain.gcd_dvd_left b (derivative b)
  have hgb_db : gb ∣ derivative b := EuclideanDomain.gcd_dvd_right b (derivative b)
  have hgc_c : gc ∣ c := EuclideanDomain.gcd_dvd_left c (derivative c)
  have hgc_dc : gc ∣ derivative c := EuclideanDomain.gcd_dvd_right c (derivative c)
  have isCop_of_dvd : ∀ {x y x' y' : K[X]}, IsCoprime x y → x' ∣ x → y' ∣ y → IsCoprime x' y' := by
    intro x y x' y' h hx hy
    rcases h with ⟨u, v, huv⟩
    rcases hx with ⟨r, rfl⟩
    rcases hy with ⟨s, rfl⟩
    exact ⟨u * r, v * s, by linear_combination huv⟩
  have hcop_ga_gb : IsCoprime ga gb := isCop_of_dvd hcop hga_a hgb_b
  have hcop_ga_gc : IsCoprime ga gc := isCop_of_dvd hcop_ac hga_a hgc_c
  have hcop_gb_gc : IsCoprime gb gc := isCop_of_dvd hcop_bc hgb_b hgc_c
  have hcop_gab_gc : IsCoprime (ga * gb) gc := hcop_ga_gc.mul_left hcop_gb_gc
  constructor
  · let g := EuclideanDomain.gcd (a * b * c) (derivative (a * b * c))
    have hg_abc : g ∣ a * b * c := EuclideanDomain.gcd_dvd_left _ _
    have hg_dabc : g ∣ derivative (a * b * c) := EuclideanDomain.gcd_dvd_right _ _
    have hdabc : derivative (a * b * c) =
        derivative a * (b * c) + derivative b * (a * c) + derivative c * (a * b) := by
      rw [derivative_mul, derivative_mul]
      ring
    let da := EuclideanDomain.gcd g a
    let db := EuclideanDomain.gcd g b
    let dc := EuclideanDomain.gcd g c
    have hda_ga : da ∣ ga := by
      refine EuclideanDomain.dvd_gcd (EuclideanDomain.gcd_dvd_right g a) ?_
      have hda_dabc : da ∣ derivative (a * b * c) := dvd_trans (EuclideanDomain.gcd_dvd_left g a) hg_dabc
      have hda_a : da ∣ a := EuclideanDomain.gcd_dvd_right g a
      have hda_bc : da ∣ derivative a * (b * c) := by
        rw [hdabc] at hda_dabc
        have h2 : da ∣ derivative b * (a * c) := dvd_mul_of_dvd_right (dvd_mul_of_dvd_left hda_a c) _
        have h3 : da ∣ derivative c * (a * b) := dvd_mul_of_dvd_right (dvd_mul_of_dvd_left hda_a b) _
        have heq : derivative a * (b * c) =
            (derivative a * (b * c) + derivative b * (a * c) + derivative c * (a * b)) -
            derivative b * (a * c) - derivative c * (a * b) := by ring
        rw [heq]
        exact dvd_sub (dvd_sub hda_dabc h2) h3
      have hcop_da_bc : IsCoprime da (b * c) :=
        (isCop_of_dvd hcop hda_a dvd_rfl).mul_right (isCop_of_dvd hcop_ac hda_a dvd_rfl)
      exact hcop_da_bc.dvd_of_dvd_mul_right hda_bc
    have hdb_gb : db ∣ gb := by
      refine EuclideanDomain.dvd_gcd (EuclideanDomain.gcd_dvd_right g b) ?_
      have hdb_dabc : db ∣ derivative (a * b * c) := dvd_trans (EuclideanDomain.gcd_dvd_left g b) hg_dabc
      have hdb_b : db ∣ b := EuclideanDomain.gcd_dvd_right g b
      have hdb_ac : db ∣ derivative b * (a * c) := by
        rw [hdabc] at hdb_dabc
        have h1 : db ∣ derivative a * (b * c) := dvd_mul_of_dvd_right (dvd_mul_of_dvd_left hdb_b c) _
        have h3 : db ∣ derivative c * (a * b) := dvd_mul_of_dvd_right (dvd_mul_of_dvd_right hdb_b a) _
        have heq : derivative b * (a * c) =
            (derivative a * (b * c) + derivative b * (a * c) + derivative c * (a * b)) -
            derivative a * (b * c) - derivative c * (a * b) := by ring
        rw [heq]
        exact dvd_sub (dvd_sub hdb_dabc h1) h3
      have hcop_db_ac : IsCoprime db (a * c) :=
        (isCop_of_dvd hcop.symm hdb_b dvd_rfl).mul_right (isCop_of_dvd hcop_bc hdb_b dvd_rfl)
      exact hcop_db_ac.dvd_of_dvd_mul_right hdb_ac
    have hdc_gc : dc ∣ gc := by
      refine EuclideanDomain.dvd_gcd (EuclideanDomain.gcd_dvd_right g c) ?_
      have hdc_dabc : dc ∣ derivative (a * b * c) := dvd_trans (EuclideanDomain.gcd_dvd_left g c) hg_dabc
      have hdc_c : dc ∣ c := EuclideanDomain.gcd_dvd_right g c
      have hdc_ab : dc ∣ derivative c * (a * b) := by
        rw [hdabc] at hdc_dabc
        have h1 : dc ∣ derivative a * (b * c) := dvd_mul_of_dvd_right (dvd_mul_of_dvd_right hdc_c b) _
        have h2 : dc ∣ derivative b * (a * c) := dvd_mul_of_dvd_right (dvd_mul_of_dvd_right hdc_c a) _
        have heq : derivative c * (a * b) =
            (derivative a * (b * c) + derivative b * (a * c) + derivative c * (a * b)) -
            derivative a * (b * c) - derivative b * (a * c) := by ring
        rw [heq]
        exact dvd_sub (dvd_sub hdc_dabc h1) h2
      have hcop_dc_ab : IsCoprime dc (a * b) :=
        (isCop_of_dvd hcop_ac.symm hdc_c dvd_rfl).mul_right (isCop_of_dvd hcop_bc.symm hdc_c dvd_rfl)
      exact hcop_dc_ab.dvd_of_dvd_mul_right hdc_ab
    have hg_dvd_prod : g ∣ da * db * dc := by
      have hda_bez : ∃ u v : K[X], da = u * g + v * a :=
        ⟨EuclideanDomain.gcdA g a, EuclideanDomain.gcdB g a,
          by dsimp only [da]; rw [EuclideanDomain.gcd_eq_gcd_ab g a]; ring⟩
      have hdb_bez : ∃ u v : K[X], db = u * g + v * b :=
        ⟨EuclideanDomain.gcdA g b, EuclideanDomain.gcdB g b,
          by dsimp only [db]; rw [EuclideanDomain.gcd_eq_gcd_ab g b]; ring⟩
      have hdc_bez : ∃ u v : K[X], dc = u * g + v * c :=
        ⟨EuclideanDomain.gcdA g c, EuclideanDomain.gcdB g c,
          by dsimp only [dc]; rw [EuclideanDomain.gcd_eq_gcd_ab g c]; ring⟩
      rcases hda_bez with ⟨ua, va, hva⟩
      rcases hdb_bez with ⟨ub, vb, hvb⟩
      rcases hdc_bez with ⟨uc, vc, hvc⟩
      rw [hva, hvb, hvc]
      have hexp : (ua * g + va * a) * (ub * g + vb * b) * (uc * g + vc * c) =
          g * (ua * ub * uc * g ^ 2 + (ua * ub * vc * c + ua * vb * uc * b + va * ub * uc * a) * g +
            (ua * vb * vc * b * c + va * ub * vc * a * c + va * vb * uc * a * b)) +
          (va * vb * vc) * (a * b * c) := by ring
      rw [hexp]
      exact dvd_add (dvd_mul_right g _) (dvd_mul_of_dvd_right hg_abc _)
    exact dvd_trans hg_dvd_prod (mul_dvd_mul (mul_dvd_mul hda_ga hdb_gb) hdc_gc)
  · have hga_w : ga ∣ a * derivative b - derivative a * b :=
      dvd_sub (dvd_mul_of_dvd_left hga_a _) (dvd_mul_of_dvd_left hga_da _)
    have hgb_w : gb ∣ a * derivative b - derivative a * b :=
      dvd_sub (dvd_mul_of_dvd_right hgb_db _) (dvd_mul_of_dvd_right hgb_b _)
    have hgc_w : gc ∣ a * derivative b - derivative a * b := by
      rw [(poly_wronskian_abc_identity a b c hsum).1]
      exact dvd_sub (dvd_mul_of_dvd_right hgc_dc _) (dvd_mul_of_dvd_right hgc_c _)
    exact hcop_gab_gc.mul_dvd (hcop_ga_gb.mul_dvd hga_w hgb_w) hgc_w

/-- **Full Polynomial Mason–Stothers Theorem (`abc` Over Any Field `K[X]`):**
For every field `K` (arbitrary characteristic) and every coprime triple `a + b = c` in `K[X]`
with nonzero Wronskian `W(a, b) = a b' - a' b ≠ 0`:
`max(deg a, deg b, deg c) + 1 ≤ deg(a b c / gcd(a b c, (a b c)'))`. -/
theorem poly_mason_stothers_degree_wall (a b c : K[X])
    (ha : a ≠ 0) (hb : b ≠ 0) (hc : c ≠ 0)
    (hsum : a + b = c) (hcop : IsCoprime a b)
    (hw : a * derivative b - derivative a * b ≠ 0) :
    max a.natDegree (max b.natDegree c.natDegree) + 1 ≤
      (a * b * c / EuclideanDomain.gcd (a * b * c) (derivative (a * b * c))).natDegree := by
  set P := a * b * c
  set G := EuclideanDomain.gcd P (derivative P)
  have hP0 : P ≠ 0 := mul_ne_zero (mul_ne_zero ha hb) hc
  have hG_dvd_P : G ∣ P := EuclideanDomain.gcd_dvd_left P (derivative P)
  have hG0 : G ≠ 0 := fun h0 => hP0 (zero_dvd_iff.mp (h0 ▸ hG_dvd_P))
  have hG_dvd_W : G ∣ a * derivative b - derivative a * b := by
    have h := poly_radical_gcd_dvd_wronskian a b c hsum hcop
    exact dvd_trans h.1 h.2
  have hdeg_G_le_W : G.natDegree ≤ (a * derivative b - derivative a * b).natDegree :=
    Polynomial.natDegree_le_of_dvd hG_dvd_W hw
  have hdiv_eq : G * (P / G) = P := EuclideanDomain.mul_div_cancel' hG0 hG_dvd_P
  have hQ0 : P / G ≠ 0 := fun h0 => hP0 (by rw [← hdiv_eq, h0, mul_zero])
  have hdeg_P : P.natDegree = G.natDegree + (P / G).natDegree := by
    conv_lhs => rw [← hdiv_eq]
    rw [Polynomial.natDegree_mul hG0 hQ0]
  have hdeg_abc : P.natDegree = a.natDegree + b.natDegree + c.natDegree := by
    dsimp only [P]
    rw [Polynomial.natDegree_mul (mul_ne_zero ha hb) hc, Polynomial.natDegree_mul ha hb]
  have hw_ident := poly_wronskian_abc_identity a b c hsum
  have hW_ab : (a * derivative b - derivative a * b).natDegree + 1 ≤ a.natDegree + b.natDegree :=
    wronskian_natDegree_le_add_sub_one a b hw
  have hW_ac : (a * derivative b - derivative a * b).natDegree + 1 ≤ a.natDegree + c.natDegree := by
    rw [hw_ident.1] at hw ⊢
    exact wronskian_natDegree_le_add_sub_one a c hw
  have hW_cb : (a * derivative b - derivative a * b).natDegree + 1 ≤ c.natDegree + b.natDegree := by
    rw [hw_ident.2] at hw ⊢
    exact wronskian_natDegree_le_add_sub_one c b hw
  omega

/-- **Sharp Equality Witness for Mason–Stothers (`ℚ[X]`):**
`a = (X² - 1)²`, `b = 4 X²`, `c = (X² + 1)²` satisfies `a + b = c`, `IsCoprime a b`,
`max(deg a, deg b, deg c) + 1 = 5`, and `W(a, b) = -8 X (X² - 1)(X² + 1)`. -/
theorem poly_mason_stothers_sharp_witness :
    let a : ℚ[X] := (X ^ 2 - 1) ^ 2
    let b : ℚ[X] := 4 * X ^ 2
    let c : ℚ[X] := (X ^ 2 + 1) ^ 2
    a + b = c ∧ IsCoprime a b ∧ a.natDegree = 4 ∧ b.natDegree = 2 ∧ c.natDegree = 4 ∧
      (a * derivative b - derivative a * b) = -(8 : ℚ[X]) * X * (X ^ 2 - 1) * (X ^ 2 + 1) := by
  dsimp only
  refine ⟨by ring, ?_, ?_, ?_, ?_, ?_⟩
  · have h1 : IsCoprime (X ^ 2 - 1 : ℚ[X]) (4 * X ^ 2) := by
      refine ⟨-1, C (1 / 4 : ℚ), ?_⟩
      have h4 : (4 : ℚ[X]) = C 4 := (map_ofNat Polynomial.C 4).symm
      rw [h4, show C (1 / 4 : ℚ) * (C 4 * X ^ 2) = (C (1 / 4 : ℚ) * C 4) * X ^ 2 by ring,
        ← C_mul]
      norm_num
    exact h1.pow_left
  · compute_degree!
  · compute_degree!
  · compute_degree!
  · rw [derivative_pow, derivative_mul, derivative_sub, derivative_pow, derivative_X,
      derivative_one, derivative_ofNat]
    have hC2 : (C (2 : ℚ) : ℚ[X]) = 2 := map_ofNat Polynomial.C 2
    simp only [Nat.cast_ofNat, hC2]
    ring

end PolynomialMasonStothers

/-! ## Section 3: Buium–Borger `p`-Derivations, Witt Carry 2-Cocycles & Frey–Hellegouarch Bridge -/

section BorgerCarryAndFreyBridge

/-- Squarefree natural radical `rad(n) = ∏_{p ∈ n.primeFactors} p`. -/
def naturalRadical (n : ℕ) : ℕ :=
  ∏ p ∈ n.primeFactors, p

/-- Buium–Borger `p`-derivation / Fermat quotient `δ_p(n) = (n - n^p) / p` on `ℤ`. -/
def pDerivation (p : ℕ) (n : ℤ) : ℤ := (n - n ^ p) / (p : ℤ)

/-- Witt / Borger additive carry 2-cocycle `C_p(a, b) = ((a + b)^p - a^p - b^p) / p` on `ℤ`. -/
def carryCocycle (p : ℕ) (a b : ℤ) : ℤ := ((a + b) ^ p - a ^ p - b ^ p) / (p : ℤ)

/-- Exact divisibility `p ∣ n - n^p` for every prime `p` (Fermat's Little Theorem). -/
theorem prime_dvd_sub_pow (p : ℕ) (hp : p.Prime) (n : ℤ) : (p : ℤ) ∣ n - n ^ p := by
  haveI : Fact p.Prime := ⟨hp⟩
  rw [← ZMod.intCast_zmod_eq_zero_iff_dvd]
  push_cast
  rw [ZMod.pow_card, sub_self]

/-- Exact clearing of the denominator: `p * δ_p(n) = n - n^p`. -/
theorem mul_pDerivation (p : ℕ) (hp : p.Prime) (n : ℤ) :
    (p : ℤ) * pDerivation p n = n - n ^ p :=
  Int.mul_ediv_cancel' (prime_dvd_sub_pow p hp n)

/-- Exact divisibility `p ∣ (a + b)^p - a^p - b^p` for every prime `p`. -/
theorem prime_dvd_add_pow_sub (p : ℕ) (hp : p.Prime) (a b : ℤ) :
    (p : ℤ) ∣ (a + b) ^ p - a ^ p - b ^ p := by
  have h1 := prime_dvd_sub_pow p hp a
  have h2 := prime_dvd_sub_pow p hp b
  have h3 := prime_dvd_sub_pow p hp (a + b)
  have heq : (a + b) ^ p - a ^ p - b ^ p = (a - a ^ p) + (b - b ^ p) - ((a + b) - (a + b) ^ p) := by
    ring
  rw [heq]
  exact dvd_sub (dvd_add h1 h2) h3

/-- Exact clearing of the denominator: `p * C_p(a, b) = (a + b)^p - a^p - b^p`. -/
theorem mul_carryCocycle (p : ℕ) (hp : p.Prime) (a b : ℤ) :
    (p : ℤ) * carryCocycle p a b = (a + b) ^ p - a ^ p - b ^ p :=
  Int.mul_ediv_cancel' (prime_dvd_add_pow_sub p hp a b)

/-- **Exact Multiplicity Drop of `δ_p`:**
If `p^e ∣ n` with `2 ≤ e`, then `p^(e - 1) ∣ δ_p(n)`. -/
theorem pDerivation_pow_dvd_drop (p : ℕ) (hp : p.Prime) (n : ℤ) (e : ℕ)
    (he : 2 ≤ e) (hdvd : (p : ℤ) ^ e ∣ n) :
    (p : ℤ) ^ (e - 1) ∣ pDerivation p n := by
  have hp0 : (p : ℤ) ≠ 0 := by exact_mod_cast hp.ne_zero
  have he_eq : e = (e - 1) + 1 := by omega
  have hdvd_p : (p : ℤ) ^ e ∣ n - n ^ p := by
    rcases hdvd with ⟨q, rfl⟩
    have hge : e ≤ e * p := by
      have hp1 : 1 ≤ p := hp.one_le
      nlinarith
    have hpow : (p : ℤ) ^ e ∣ ((p : ℤ) ^ e * q) ^ p := by
      rw [mul_pow, ← pow_mul]
      exact dvd_mul_of_dvd_left (pow_dvd_pow (p : ℤ) hge) _
    exact dvd_sub ⟨q, rfl⟩ hpow
  rw [← mul_pDerivation p hp n] at hdvd_p
  rcases hdvd_p with ⟨r, hr⟩
  rw [he_eq, pow_succ', mul_assoc] at hr
  have hcancel : pDerivation p n = (p : ℤ) ^ (e - 1) * r := mul_left_cancel₀ hp0 hr
  exact ⟨r, hcancel⟩

/-- **Exact `Λ`-Ring Multiplicative Leibniz Law:**
`δ_p(a * b) = a^p * δ_p(b) + b^p * δ_p(a) + p * δ_p(a) * δ_p(b)`. -/
theorem pDerivation_mul_leibniz (p : ℕ) (hp : p.Prime) (a b : ℤ) :
    pDerivation p (a * b) =
      a ^ p * pDerivation p b + b ^ p * pDerivation p a +
        (p : ℤ) * pDerivation p a * pDerivation p b := by
  have hp0 : (p : ℤ) ≠ 0 := by exact_mod_cast hp.ne_zero
  apply mul_left_cancel₀ hp0
  have ha := mul_pDerivation p hp a
  have hb := mul_pDerivation p hp b
  have hab := mul_pDerivation p hp (a * b)
  rw [hab, mul_pow]
  have hap : a ^ p = a - (p : ℤ) * pDerivation p a := by linarith
  have hbp : b ^ p = b - (p : ℤ) * pDerivation p b := by linarith
  rw [hap, hbp]
  ring

/-- **Exact Additive Carry-Defect Law on `a + b`:**
`δ_p(a + b) = δ_p(a) + δ_p(b) - C_p(a, b)`. -/
theorem pDerivation_add_carry_defect (p : ℕ) (hp : p.Prime) (a b : ℤ) :
    pDerivation p (a + b) = pDerivation p a + pDerivation p b - carryCocycle p a b := by
  have hp0 : (p : ℤ) ≠ 0 := by exact_mod_cast hp.ne_zero
  apply mul_left_cancel₀ hp0
  rw [mul_sub, mul_add, mul_pDerivation p hp, mul_pDerivation p hp,
    mul_pDerivation p hp, mul_carryCocycle p hp]
  ring

/-- **Normalized Symmetric 2-Cocycle Laws for `carryCocycle`:**
`C_p(a, 0) = 0`, `C_p(0, b) = 0`, `C_p(a, b) = C_p(b, a)`, and
`C_p(a, b) + C_p(a + b, c) = C_p(a, b + c) + C_p(b, c)`. -/
theorem carryCocycle_is_normalized_symm_two_cocycle (p : ℕ) (hp : p.Prime) (a b c : ℤ) :
    carryCocycle p a 0 = 0 ∧
    carryCocycle p 0 b = 0 ∧
    carryCocycle p a b = carryCocycle p b a ∧
    carryCocycle p a b + carryCocycle p (a + b) c =
      carryCocycle p a (b + c) + carryCocycle p b c := by
  have hp0 : (p : ℤ) ≠ 0 := by exact_mod_cast hp.ne_zero
  have hp1 : p ≠ 0 := hp.ne_zero
  refine ⟨?_, ?_, ?_, ?_⟩
  · apply mul_left_cancel₀ hp0
    rw [mul_carryCocycle p hp, add_zero, zero_pow hp1]; ring
  · apply mul_left_cancel₀ hp0
    rw [mul_carryCocycle p hp, zero_add, zero_pow hp1]; ring
  · apply mul_left_cancel₀ hp0
    rw [mul_carryCocycle p hp, mul_carryCocycle p hp]; ring
  · apply mul_left_cancel₀ hp0
    rw [mul_add, mul_add, mul_carryCocycle p hp, mul_carryCocycle p hp,
      mul_carryCocycle p hp, mul_carryCocycle p hp]
    ring

/-- **Non-Triviality of the Witt Carry 2-Cocycle in `H²(𝔽_p, 𝔽_p)`:**
For every prime `p`, no function `g : ZMod p → ZMod p` satisfies
`∀ a b : ℤ, (carryCocycle p a b : ZMod p) = g a + g b - g (a + b)`. -/
theorem carryCocycle_mod_p_not_coboundary (p : ℕ) (hp : p.Prime) :
    ¬ ∃ g : ZMod p → ZMod p,
        ∀ a b : ℤ, (carryCocycle p a b : ZMod p) = g (a : ZMod p) + g (b : ZMod p) - g ((a + b : ℤ) : ZMod p) := by
  haveI : Fact p.Prime := ⟨hp⟩
  rintro ⟨g, hg⟩
  have hsumZ : ∑ k ∈ Finset.range p, carryCocycle p (k : ℤ) 1 = (p : ℤ) ^ (p - 1) - 1 := by
    have hp0 : (p : ℤ) ≠ 0 := by exact_mod_cast hp.ne_zero
    apply mul_left_cancel₀ hp0
    rw [Finset.mul_sum]
    have hterm : ∀ k ∈ Finset.range p,
        (p : ℤ) * carryCocycle p (k : ℤ) 1 = ((k + 1 : ℕ) : ℤ) ^ p - (k : ℤ) ^ p - 1 := fun k _ => by
      rw [mul_carryCocycle p hp, one_pow]
      push_cast
      ring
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
      rw [h]
      ring
    rw [Finset.sum_congr rfl hrew, Finset.sum_sub_distrib, Finset.sum_const, Finset.card_range,
      Finset.sum_range_sub (fun k : ℕ => g (k : ZMod p)) p]
    simp
  rw [hlhs] at hrhs
  have h10 : (1 : ZMod p) = 0 := neg_eq_zero.mp hrhs
  exact one_ne_zero h10

/-- **Exact Exponential Archimedean Carry Blowup:**
For every prime `p` and `a b : ℕ`, `a^(p - 1) * b ≤ ((a + b)^p - a^p - b^p) / p`. -/
theorem carryCocycle_archimedean_blowup (p : ℕ) (hp : p.Prime) (a b : ℕ) :
    a ^ (p - 1) * b ≤ ((a + b) ^ p - a ^ p - b ^ p) / p := by
  have hp_pos : 0 < p := hp.pos
  rw [Nat.le_div_iff_mul_le hp_pos]
  have h1 : 1 ≤ p := hp.one_le
  have h2 : 2 ≤ p := hp.two_le
  have hbin : (a + b) ^ p = ∑ k ∈ Finset.range (p + 1), a ^ k * b ^ (p - k) * p.choose k :=
    add_pow a b p
  have hmem0 : (0 : ℕ) ∈ Finset.range (p + 1) := Finset.mem_range.mpr (by omega)
  have hmemp : p ∈ Finset.range (p + 1) := Finset.mem_range.mpr (by omega)
  have hmemm : p - 1 ∈ Finset.range (p + 1) := Finset.mem_range.mpr (by omega)
  have hsub : ({0, p - 1, p} : Finset ℕ) ⊆ Finset.range (p + 1) := by
    intro x hx
    simp only [Finset.mem_insert, Finset.mem_singleton] at hx
    rcases hx with rfl | rfl | rfl <;> assumption
  have hle := Finset.sum_le_sum_of_subset (f := fun k => a ^ k * b ^ (p - k) * p.choose k) hsub
  have h0ne : (0 : ℕ) ≠ p - 1 := by omega
  have h0nep : (0 : ℕ) ≠ p := by omega
  have hmnep : p - 1 ≠ p := by omega
  rw [Finset.sum_insert (by simp [h0ne, h0nep]),
    Finset.sum_insert (by simp [hmnep]),
    Finset.sum_singleton] at hle
  have ht0 : a ^ 0 * b ^ (p - 0) * p.choose 0 = b ^ p := by simp
  have htp : a ^ p * b ^ (p - p) * p.choose p = a ^ p := by simp
  have htm : a ^ (p - 1) * b ^ (p - (p - 1)) * p.choose (p - 1) = a ^ (p - 1) * b * p := by
    have hsub1 : p - (p - 1) = 1 := by omega
    rw [hsub1, pow_one, Nat.choose_symm h1, Nat.choose_one_right]
  rw [ht0, htp, htm, ← hbin] at hle
  omega

/-- Exact `p = 2` carry cocycle: `C_2(a, b) = a * b`. -/
theorem carryCocycle_two_eq (a b : ℤ) :
    carryCocycle 2 a b = a * b := by
  apply mul_left_cancel₀ (show (2 : ℤ) ≠ 0 by norm_num)
  have h := mul_carryCocycle 2 (by decide) a b
  norm_num at h
  rw [h]
  ring

/-- Exact `p = 3` carry cocycle: `C_3(a, b) = a * b * (a + b)`. -/
theorem carryCocycle_three_eq (a b : ℤ) :
    carryCocycle 3 a b = a * b * (a + b) := by
  apply mul_left_cancel₀ (show (3 : ℤ) ≠ 0 by norm_num)
  have h := mul_carryCocycle 3 (by decide) a b
  norm_num at h
  rw [h]
  ring

/-- Exact `p = 5` carry cocycle: `C_5(a, b) = a * b * (a + b) * (a² + a*b + b²)`. -/
theorem carryCocycle_five_eq (a b : ℤ) :
    carryCocycle 5 a b = a * b * (a + b) * (a ^ 2 + a * b + b ^ 2) := by
  apply mul_left_cancel₀ (show (5 : ℤ) ≠ 0 by norm_num)
  have h := mul_carryCocycle 5 (by decide) a b
  norm_num at h
  rw [h]
  ring

/-- Exact `p = 7` carry cocycle: `C_7(a, b) = a * b * (a + b) * (a² + a*b + b²)²`. -/
theorem carryCocycle_seven_eq (a b : ℤ) :
    carryCocycle 7 a b = a * b * (a + b) * (a ^ 2 + a * b + b ^ 2) ^ 2 := by
  apply mul_left_cancel₀ (show (7 : ℤ) ≠ 0 by norm_num)
  have h := mul_carryCocycle 7 (by decide) a b
  norm_num at h
  rw [h]
  ring

/-- **Exact Geometric Progression of the `p = 3, 5, 7` Carry 2-Cocycles:**
`C_3(a, b) * C_7(a, b) = C_5(a, b)²` identically for all `a, b : ℤ`. -/
theorem carryCocycle_3_5_7_geom_prog (a b : ℤ) :
    carryCocycle 3 a b * carryCocycle 7 a b = carryCocycle 5 a b ^ 2 := by
  rw [carryCocycle_three_eq, carryCocycle_five_eq, carryCocycle_seven_eq]
  ring

/-- Frey–Hellegouarch elliptic curve `E_{a,b} : y² = x(x - a)(x + b)` Weierstrass invariants `c₄, c₆, Δ`. -/
def freyC4 (a b : ℤ) : ℤ := 16 * (a ^ 2 + a * b + b ^ 2)
def freyC6 (a b : ℤ) : ℤ := -32 * (a - b) * (2 * a + b) * (a + 2 * b)
def freyDelta (a b : ℤ) : ℤ := 16 * a ^ 2 * b ^ 2 * (a + b) ^ 2

/-- **Exact Frey–Hellegouarch Weierstrass Discriminant Identity:**
`c₄(E_{a,b})³ - c₆(E_{a,b})² = 1728 * Δ(E_{a,b})`. -/
theorem frey_weierstrass_discriminant_identity (a b : ℤ) :
    freyC4 a b ^ 3 - freyC6 a b ^ 2 = 1728 * freyDelta a b := by
  unfold freyC4 freyC6 freyDelta
  ring

/-- **Exact Frey `j`-Invariant = Carry Ratio (`C_5³ / C_3⁵`):**
`freyC4(a, b)³ * C_3(a, b)⁵ = 256 * freyDelta(a, b) * C_5(a, b)³`. -/
theorem frey_jInv_eq_borger_carry_ratio (a b : ℤ) :
    freyC4 a b ^ 3 * carryCocycle 3 a b ^ 5 =
      256 * freyDelta a b * carryCocycle 5 a b ^ 3 := by
  unfold freyC4 freyDelta
  rw [carryCocycle_three_eq, carryCocycle_five_eq]
  ring

/-- **Exact Frey Discriminant Radical Conservation:**
`rad(16 * a² b² (a+b)²) ∣ 2 * rad(a * b * (a+b))` for all positive `a, b`. -/
theorem frey_delta_radical_dvd (a b : ℕ) (ha : 0 < a) (hb : 0 < b) :
    naturalRadical (16 * a ^ 2 * b ^ 2 * (a + b) ^ 2) ∣
      2 * naturalRadical (a * b * (a + b)) := by
  unfold naturalRadical
  apply Finset.prod_primes_dvd
  · intro p hp
    exact (Nat.prime_of_mem_primeFactors hp).prime
  · intro p hp
    have hprime : p.Prime := Nat.prime_of_mem_primeFactors hp
    have hdvd : p ∣ 16 * a ^ 2 * b ^ 2 * (a + b) ^ 2 := Nat.dvd_of_mem_primeFactors hp
    have hpos_abc : a * b * (a + b) ≠ 0 := by positivity
    rcases hprime.dvd_mul.mp hdvd with h1 | hcsq
    · rcases hprime.dvd_mul.mp h1 with h2 | hbsq
      · rcases hprime.dvd_mul.mp h2 with h16 | hasq
        · have h2p : p ∣ 2 := hprime.dvd_of_dvd_pow (show p ∣ 2 ^ 4 by simpa using h16)
          exact dvd_mul_of_dvd_left h2p _
        · have hpa : p ∣ a := hprime.dvd_of_dvd_pow hasq
          have hp_mem : p ∈ (a * b * (a + b)).primeFactors :=
            Nat.mem_primeFactors.mpr ⟨hprime, dvd_mul_of_dvd_left (dvd_mul_of_dvd_left hpa b) _, hpos_abc⟩
          exact dvd_mul_of_dvd_right (Finset.dvd_prod_of_mem _ hp_mem) 2
      · have hpb : p ∣ b := hprime.dvd_of_dvd_pow hbsq
        have hp_mem : p ∈ (a * b * (a + b)).primeFactors :=
          Nat.mem_primeFactors.mpr ⟨hprime, dvd_mul_of_dvd_left (dvd_mul_of_dvd_right hpb a) _, hpos_abc⟩
        exact dvd_mul_of_dvd_right (Finset.dvd_prod_of_mem _ hp_mem) 2
    · have hpc : p ∣ a + b := hprime.dvd_of_dvd_pow hcsq
      have hp_mem : p ∈ (a * b * (a + b)).primeFactors :=
        Nat.mem_primeFactors.mpr ⟨hprime, dvd_mul_of_dvd_right hpc _, hpos_abc⟩
      exact dvd_mul_of_dvd_right (Finset.dvd_prod_of_mem _ hp_mem) 2

end BorgerCarryAndFreyBridge

/-! ## Section 4: Prime-Indexed `H²(𝔽_p, 𝔽_p)` Group Cohomology & Odd-Prime Valuation Rigidity -/

section PrimeIndexedCarryH2AndOddPrimeRigidity

/-- **Key `p²`-Congruence for Prime Powers:**
For every prime `p` and integers `x, k : ℤ`, `(p : ℤ)^2 ∣ (x + p * k)^p - x^p`. -/
theorem pow_add_prime_mul_mod_sq (p : ℕ) (hp : p.Prime) (x k : ℤ) :
    (p : ℤ) ^ 2 ∣ (x + (p : ℤ) * k) ^ p - x ^ p := by
  rw [add_pow, Finset.sum_range_succ, Nat.sub_self, pow_zero, mul_one, Nat.choose_self,
    Nat.cast_one, mul_one, add_sub_cancel_right]
  refine Finset.dvd_sum fun i hi => ?_
  have hip : i < p := Finset.mem_range.mp hi
  by_cases hi1 : i = p - 1
  · subst hi1
    have hsub : p - (p - 1) = 1 := by have := hp.one_le; omega
    have hch : p.choose (p - 1) = p := by
      rw [Nat.choose_symm hp.one_le, Nat.choose_one_right]
    rw [hsub, pow_one, hch]
    refine ⟨x ^ (p - 1) * k, ?_⟩
    ring
  · have hge2 : 2 ≤ p - i := by omega
    have hdvd_pow : (p : ℤ) ^ 2 ∣ ((p : ℤ) * k) ^ (p - i) := by
      rw [mul_pow]
      exact dvd_mul_of_dvd_left (pow_dvd_pow (p : ℤ) hge2) _
    exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right hdvd_pow _) _

/-- **Mod-`p` Well-Definedness of the Witt Carry 2-Cocycle:**
`C_p(a + p k, b + p m) ≡ C_p(a, b) (mod p)` for every prime `p` and all `a, b, k, m : ℤ`. -/
theorem carryCocycle_mod_p_well_defined (p : ℕ) (hp : p.Prime) (a b k m : ℤ) :
    ((carryCocycle p (a + (p : ℤ) * k) (b + (p : ℤ) * m) : ℤ) : ZMod p) =
      ((carryCocycle p a b : ℤ) : ZMod p) := by
  have hp0 : (p : ℤ) ≠ 0 := by exact_mod_cast hp.ne_zero
  have hdvd_p2 : (p : ℤ) ^ 2 ∣
      (p : ℤ) * (carryCocycle p (a + (p : ℤ) * k) (b + (p : ℤ) * m) - carryCocycle p a b) := by
    rw [mul_sub, mul_carryCocycle p hp, mul_carryCocycle p hp]
    have h1 := pow_add_prime_mul_mod_sq p hp (a + b) (k + m)
    have h2 := pow_add_prime_mul_mod_sq p hp a k
    have h3 := pow_add_prime_mul_mod_sq p hp b m
    have hrew : ((a + (p : ℤ) * k + (b + (p : ℤ) * m)) ^ p -
          (a + (p : ℤ) * k) ^ p - (b + (p : ℤ) * m) ^ p) -
        ((a + b) ^ p - a ^ p - b ^ p) =
        (((a + b) + (p : ℤ) * (k + m)) ^ p - (a + b) ^ p) -
        ((a + (p : ℤ) * k) ^ p - a ^ p) -
        ((b + (p : ℤ) * m) ^ p - b ^ p) := by ring
    rw [hrew]
    exact dvd_sub (dvd_sub h1 h2) h3
  have hdvd_p : (p : ℤ) ∣ carryCocycle p (a + (p : ℤ) * k) (b + (p : ℤ) * m) - carryCocycle p a b := by
    rcases hdvd_p2 with ⟨r, hr⟩
    rw [sq, mul_assoc] at hr
    exact ⟨r, mul_left_cancel₀ hp0 hr⟩
  have hzero : ((carryCocycle p (a + (p : ℤ) * k) (b + (p : ℤ) * m) - carryCocycle p a b : ℤ) : ZMod p) = 0 :=
    (ZMod.intCast_zmod_eq_zero_iff_dvd _ p).mpr hdvd_p
  push_cast at hzero
  exact sub_eq_zero.mp hzero

/-- Descended Witt carry 2-cocycle `C_p mod p : ZMod p → ZMod p → ZMod p`. -/
def carryCocycleZMod (p : ℕ) (x y : ZMod p) : ZMod p :=
  ((carryCocycle p (x.val : ℤ) (y.val : ℤ) : ℤ) : ZMod p)

/-- Compatibility of `carryCocycleZMod` with integer reduction mod `p`. -/
theorem carryCocycleZMod_intCast (p : ℕ) (hp : p.Prime) (a b : ℤ) :
    carryCocycleZMod p (a : ZMod p) (b : ZMod p) = ((carryCocycle p a b : ℤ) : ZMod p) := by
  haveI : NeZero p := ⟨hp.ne_zero⟩
  have ha_dvd : (p : ℤ) ∣ a - (((a : ZMod p).val : ℕ) : ℤ) := by
    rw [← ZMod.intCast_zmod_eq_zero_iff_dvd]
    push_cast
    rw [ZMod.natCast_zmod_val, sub_self]
  have hb_dvd : (p : ℤ) ∣ b - (((b : ZMod p).val : ℕ) : ℤ) := by
    rw [← ZMod.intCast_zmod_eq_zero_iff_dvd]
    push_cast
    rw [ZMod.natCast_zmod_val, sub_self]
  rcases ha_dvd with ⟨k, hk⟩
  rcases hb_dvd with ⟨m, hm⟩
  have ha_eq : a = (((a : ZMod p).val : ℕ) : ℤ) + (p : ℤ) * k := by linarith
  have hb_eq : b = (((b : ZMod p).val : ℕ) : ℤ) + (p : ℤ) * m := by linarith
  unfold carryCocycleZMod
  conv_rhs => rw [ha_eq, hb_eq]
  exact (carryCocycle_mod_p_well_defined p hp _ _ k m).symm

/-- Acting cyclic group `𝔽_p = Multiplicative (ZMod p)`. -/
abbrev BorgerActing (p : ℕ) : Type := Multiplicative (ZMod p)

/-- Type-distinct coefficient group `ULift (Multiplicative (ZMod p))` for trivial-action `H²(𝔽_p, 𝔽_p)`. -/
abbrev BorgerBand (p : ℕ) : Type := ULift.{0, 0} (Multiplicative (ZMod p))

/-- Explicitly declared trivial action of `BorgerActing p` on `BorgerBand p`. -/
instance borgerTrivialSMul (p : ℕ) : SMul (BorgerActing p) (BorgerBand p) where
  smul _ a := a

/-- The trivial action preserves the coefficient group multiplication. -/
instance borgerTrivialMulDistribMulAction (p : ℕ) :
    MulDistribMulAction (BorgerActing p) (BorgerBand p) where
  one_smul _ := rfl
  mul_smul _ _ _ := rfl
  smul_one _ := rfl
  smul_mul _ _ _ := rfl

/-- Multiplicative form of the Witt carry 2-cocycle on `BorgerActing p × BorgerActing p → BorgerBand p`. -/
def borgerCarryFactor (p : ℕ) (xy : BorgerActing p × BorgerActing p) : BorgerBand p :=
  ULift.up (Multiplicative.ofAdd (carryCocycleZMod p (Multiplicative.toAdd xy.1) (Multiplicative.toAdd xy.2)))

theorem borgerCarryFactor_one_left (p : ℕ) (hp : p.Prime) (g : BorgerActing p) :
    borgerCarryFactor p (1, g) = 1 := by
  haveI : NeZero p := ⟨hp.ne_zero⟩
  unfold borgerCarryFactor carryCocycleZMod
  have h0 : (Multiplicative.toAdd (1 : BorgerActing p)).val = 0 := by simp
  rw [h0, Nat.cast_zero, (carryCocycle_is_normalized_symm_two_cocycle p hp 0 _ 0).2.1]
  apply ULift.ext
  simp

theorem borgerCarryFactor_one_right (p : ℕ) (hp : p.Prime) (g : BorgerActing p) :
    borgerCarryFactor p (g, 1) = 1 := by
  haveI : NeZero p := ⟨hp.ne_zero⟩
  unfold borgerCarryFactor carryCocycleZMod
  have h0 : (Multiplicative.toAdd (1 : BorgerActing p)).val = 0 := by simp
  rw [h0, Nat.cast_zero, (carryCocycle_is_normalized_symm_two_cocycle p hp _ 0 0).1]
  apply ULift.ext
  simp

/-- `borgerCarryFactor p` is a genuine multiplicative 2-cocycle for every prime `p`. -/
theorem borgerCarryFactor_isCocycle (p : ℕ) (hp : p.Prime) :
    groupCohomology.IsMulCocycle₂ (borgerCarryFactor p) := by
  intro x y z
  haveI : NeZero p := ⟨hp.ne_zero⟩
  let a : ℤ := ((Multiplicative.toAdd x).val : ℤ)
  let b : ℤ := ((Multiplicative.toAdd y).val : ℤ)
  let c : ℤ := ((Multiplicative.toAdd z).val : ℤ)
  have hax : (a : ZMod p) = Multiplicative.toAdd x := by simp [a]
  have hby : (b : ZMod p) = Multiplicative.toAdd y := by simp [b]
  have hcz : (c : ZMod p) = Multiplicative.toAdd z := by simp [c]
  have hcocZ := (carryCocycle_is_normalized_symm_two_cocycle p hp a b c).2.2.2
  have hcocMod :
      ((carryCocycle p a b : ℤ) : ZMod p) + ((carryCocycle p (a + b) c : ℤ) : ZMod p) =
        ((carryCocycle p a (b + c) : ℤ) : ZMod p) + ((carryCocycle p b c : ℤ) : ZMod p) := by
    have := congrArg (Int.cast (R := ZMod p)) hcocZ
    simpa [Int.cast_add] using this
  have h1 : carryCocycleZMod p (Multiplicative.toAdd x) (Multiplicative.toAdd y) =
      ((carryCocycle p a b : ℤ) : ZMod p) := by
    rw [← hax, ← hby, carryCocycleZMod_intCast p hp]
  have h2 : carryCocycleZMod p (Multiplicative.toAdd (x * y)) (Multiplicative.toAdd z) =
      ((carryCocycle p (a + b) c : ℤ) : ZMod p) := by
    rw [toAdd_mul, ← hax, ← hby, ← hcz, ← Int.cast_add, carryCocycleZMod_intCast p hp]
  have h3 : carryCocycleZMod p (Multiplicative.toAdd y) (Multiplicative.toAdd z) =
      ((carryCocycle p b c : ℤ) : ZMod p) := by
    rw [← hby, ← hcz, carryCocycleZMod_intCast p hp]
  have h4 : carryCocycleZMod p (Multiplicative.toAdd x) (Multiplicative.toAdd (y * z)) =
      ((carryCocycle p a (b + c) : ℤ) : ZMod p) := by
    rw [toAdd_mul, ← hax, ← hby, ← hcz, ← Int.cast_add, carryCocycleZMod_intCast p hp]
  change borgerCarryFactor p (x * y, z) * borgerCarryFactor p (x, y) =
    borgerCarryFactor p (y, z) * borgerCarryFactor p (x, y * z)
  apply ULift.ext
  apply Multiplicative.toAdd.injective
  change Multiplicative.toAdd
      (Multiplicative.ofAdd (carryCocycleZMod p (Multiplicative.toAdd (x * y)) (Multiplicative.toAdd z)) *
       Multiplicative.ofAdd (carryCocycleZMod p (Multiplicative.toAdd x) (Multiplicative.toAdd y))) =
    Multiplicative.toAdd
      (Multiplicative.ofAdd (carryCocycleZMod p (Multiplicative.toAdd y) (Multiplicative.toAdd z)) *
       Multiplicative.ofAdd (carryCocycleZMod p (Multiplicative.toAdd x) (Multiplicative.toAdd (y * z))))
  rw [h1, h2, h3, h4, toAdd_mul, toAdd_mul, toAdd_ofAdd, toAdd_ofAdd, toAdd_ofAdd, toAdd_ofAdd]
  linear_combination hcocMod

/-- `borgerCarryFactor p` is never a multiplicative 2-coboundary for any prime `p`. -/
theorem borgerCarryFactor_not_coboundary (p : ℕ) (hp : p.Prime) :
    ¬ groupCohomology.IsMulCoboundary₂ (borgerCarryFactor p) := by
  rintro ⟨ψ, hψ⟩
  apply carryCocycle_mod_p_not_coboundary p hp
  refine ⟨fun u => Multiplicative.toAdd (ψ (Multiplicative.ofAdd u)).down, fun a b => ?_⟩
  have h := hψ (Multiplicative.ofAdd (a : ZMod p)) (Multiplicative.ofAdd (b : ZMod p))
  have hval : Multiplicative.toAdd (borgerCarryFactor p
      (Multiplicative.ofAdd (a : ZMod p), Multiplicative.ofAdd (b : ZMod p))).down =
      ((carryCocycle p a b : ℤ) : ZMod p) := by
    simp only [borgerCarryFactor, toAdd_ofAdd]
    exact carryCocycleZMod_intCast p hp a b
  have hlhs := congrArg (fun u : BorgerBand p => Multiplicative.toAdd u.down) h
  rw [hval] at hlhs
  have hmul : Multiplicative.ofAdd (a : ZMod p) * Multiplicative.ofAdd (b : ZMod p) =
      Multiplicative.ofAdd (((a + b : ℤ) : ZMod p)) := by
    rw [← ofAdd_add, Int.cast_add]
  have htriv : ∀ (g : BorgerActing p) (u : BorgerBand p), g • u = u := fun _ _ => rfl
  rw [htriv, hmul, div_eq_mul_inv] at hlhs
  have hexpand :
      Multiplicative.toAdd
        ((ψ (Multiplicative.ofAdd (b : ZMod p)) *
          (ψ (Multiplicative.ofAdd (((a + b : ℤ) : ZMod p))))⁻¹) *
          ψ (Multiplicative.ofAdd (a : ZMod p))).down =
      Multiplicative.toAdd (ψ (Multiplicative.ofAdd (b : ZMod p))).down -
        Multiplicative.toAdd (ψ (Multiplicative.ofAdd (((a + b : ℤ) : ZMod p)))).down +
        Multiplicative.toAdd (ψ (Multiplicative.ofAdd (a : ZMod p))).down := by
    change Multiplicative.toAdd
        ((ψ (Multiplicative.ofAdd (b : ZMod p))).down *
          ((ψ (Multiplicative.ofAdd (((a + b : ℤ) : ZMod p)))).down)⁻¹ *
          (ψ (Multiplicative.ofAdd (a : ZMod p))).down) = _
    rw [toAdd_mul, toAdd_mul, toAdd_inv, sub_eq_add_neg]
  rw [hexpand] at hlhs
  linear_combination -hlhs

/-- The group-cohomology class `[C_p mod p] ∈ H²(𝔽_p, 𝔽_p)` in Mathlib's `groupCohomology.H2`. -/
noncomputable def borgerCarryH2Class (p : ℕ) (hp : p.Prime) :
    groupCohomology.H2 (Rep.ofMulDistribMulAction (BorgerActing p) (BorgerBand p)) :=
  groupCohomology.H2π (Rep.ofMulDistribMulAction (BorgerActing p) (BorgerBand p))
    (groupCohomology.cocyclesOfIsMulCocycle₂ (borgerCarryFactor_isCocycle p hp))

/-- **Prime-Indexed Nontriviality in `groupCohomology.H2`:**
For every prime `p`, the Witt carry class `[C_p mod p] ∈ H²(𝔽_p, 𝔽_p)` is strictly nonzero. -/
theorem borgerCarryH2Class_ne_zero (p : ℕ) (hp : p.Prime) :
    borgerCarryH2Class p hp ≠ 0 := by
  intro h0
  rw [borgerCarryH2Class, groupCohomology.H2π_eq_zero_iff] at h0
  have hcob := groupCohomology.isMulCoboundary₂_of_mem_coboundaries₂ (borgerCarryFactor p) h0
  exact borgerCarryFactor_not_coboundary p hp hcob

/-- Canonical nonsplit `C₂` 2-cocycle (`1 → C₂ → C₄ → C₂ → 1`), nontrivial only on `(gen, gen)`. -/
def nonsplitC2Factor (xy : BorgerActing 2 × BorgerActing 2) : BorgerBand 2 :=
  if xy.1 = Multiplicative.ofAdd (1 : ZMod 2) ∧ xy.2 = Multiplicative.ofAdd (1 : ZMod 2) then
    ULift.up (Multiplicative.ofAdd (1 : ZMod 2))
  else
    1

/-- At `p = 2`, `borgerCarryFactor 2` coincides literally with the nonsplit `1 → C₂ → C₄ → C₂ → 1` cocycle. -/
theorem borgerCarryFactor_two_eq_nonsplitC2Factor :
    borgerCarryFactor 2 = nonsplitC2Factor := by
  funext ⟨x, y⟩
  rcases (show x = 1 ∨ x = Multiplicative.ofAdd (1 : ZMod 2) by
    fin_cases x
    · exact Or.inl rfl
    · exact Or.inr rfl) with rfl | rfl <;>
  rcases (show y = 1 ∨ y = Multiplicative.ofAdd (1 : ZMod 2) by
    fin_cases y
    · exact Or.inl rfl
    · exact Or.inr rfl) with rfl | rfl <;>
  decide

/-- **Exact Odd-Prime Carry Factorization & Coprime Non-Vanishing Mod `p`:**
For every odd prime `p`, there exists a homogeneous integer form `Q_p(a, b)` such that
`C_p(a, b) = a * b * (a + b) * Q_p(a, b)` for all `a, b : ℤ`, and whenever `gcd(a, b) = 1`
and `p ∣ a * b * (a + b)`, `¬ (p : ℤ) ∣ Q_p(a, b)`. -/
theorem carryCocycle_odd_prime_factor (p : ℕ) (hp : p.Prime) (hodd : p ≠ 2) :
    ∃ Q : ℤ → ℤ → ℤ,
      (∀ a b : ℤ, carryCocycle p a b = a * b * (a + b) * Q a b) ∧
      (∀ a b : ℤ, Int.gcd a b = 1 → (p : ℤ) ∣ a * b * (a + b) → ¬ (p : ℤ) ∣ Q a b) := by
  have hp3 : 3 ≤ p := by
    have := hp.two_le
    omega
  have hp_odd : Odd p := hp.odd_of_ne_two hodd
  let R : ℤ[X] := ∑ k ∈ Finset.Ico 1 p, C (((p.choose k / p : ℕ) : ℤ)) * X ^ k
  have hpR : C (p : ℤ) * R = (X + 1) ^ p - X ^ p - 1 := by
    rw [Finset.mul_sum, add_pow]
    have hsplit :
        ∑ i ∈ Finset.range (p + 1), X ^ i * (1 : ℤ[X]) ^ (p - i) * ((p.choose i : ℕ) : ℤ[X]) =
          1 + (∑ k ∈ Finset.Ico 1 p, X ^ k * ((p.choose k : ℕ) : ℤ[X])) + X ^ p := by
      rw [Finset.sum_range_succ, Nat.sub_self, pow_zero, mul_one, Nat.choose_self, Nat.cast_one,
        mul_one]
      congr 1
      have hpos : 0 < p := hp.pos
      have h0 : Finset.range p = insert 0 (Finset.Ico 1 p) := by
        ext n
        simp only [Finset.mem_range, Finset.mem_insert, Finset.mem_Ico]
        omega
      rw [h0, Finset.sum_insert (by simp)]
      simp only [pow_zero, one_pow, mul_one, Nat.choose_zero_right, Nat.cast_one]
    rw [hsplit]
    have hsum_eq :
        ∑ k ∈ Finset.Ico 1 p, C (p : ℤ) * (C (((p.choose k / p : ℕ) : ℤ)) * X ^ k) =
          ∑ k ∈ Finset.Ico 1 p, X ^ k * ↑(p.choose k) := by
      refine Finset.sum_congr rfl fun k hk => ?_
      have hk1 : 1 ≤ k := (Finset.mem_Ico.mp hk).1
      have hkp : k < p := (Finset.mem_Ico.mp hk).2
      have hdvd : p ∣ p.choose k := hp.dvd_choose_self (by omega) hkp
      have hmul : p * (p.choose k / p) = p.choose k := Nat.mul_div_cancel' hdvd
      rw [← mul_assoc, ← C_mul]
      have hcast : (p : ℤ) * ((p.choose k / p : ℕ) : ℤ) = (p.choose k : ℤ) := by
        exact_mod_cast hmul
      rw [hcast, C_eq_natCast, mul_comm]
    rw [hsum_eq]
    ring
  have hp0 : (p : ℤ) ≠ 0 := by exact_mod_cast hp.ne_zero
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
  have hX_dvd : X ∣ R := by
    have := Polynomial.dvd_iff_isRoot.mpr hR0
    simpa using this
  rcases hX_dvd with ⟨R1, hR1⟩
  have hR1m1 : R1.eval (-1) = 0 := by
    have h := congrArg (Polynomial.eval (-1 : ℤ)) hR1
    simp only [hRm1, eval_mul, eval_X] at h
    linarith
  have hXp1_dvd : (X + 1) ∣ R1 := by
    have := Polynomial.dvd_iff_isRoot.mpr hR1m1
    simpa [sub_neg_eq_add] using this
  rcases hXp1_dvd with ⟨P, hP⟩
  have hRP : R = X * (X + 1) * P := by rw [hR1, hP, mul_assoc]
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
  have hP_deg : P.natDegree ≤ p - 3 := by
    by_cases hP0 : P = 0
    · simp [hP0]
    · have hX1_ne : (X * (X + 1) : ℤ[X]) ≠ 0 := by
        intro h
        have := congrArg (Polynomial.eval (1 : ℤ)) h
        norm_num at this
      have hX1_deg : (X * (X + 1) : ℤ[X]).natDegree = 2 := by
        have hmon : (X + 1 : ℤ[X]).Monic := Polynomial.monic_X_add_C 1
        have hdeg1 : (X + 1 : ℤ[X]).natDegree = 1 := by
          simpa using Polynomial.natDegree_X_add_C (1 : ℤ)
        rw [Polynomial.natDegree_mul (Polynomial.X_ne_zero) hmon.ne_zero,
          Polynomial.natDegree_X, hdeg1]
      have hdeg_eq : R.natDegree = 2 + P.natDegree := by
        rw [hRP, Polynomial.natDegree_mul hX1_ne hP0, hX1_deg]
      omega
  let d : ℕ := p - 3
  let Q : ℤ → ℤ → ℤ := fun a b => ∑ k ∈ Finset.range (d + 1), P.coeff k * a ^ k * b ^ (d - k)
  have hQ_hom : ∀ a b : ℤ, carryCocycle p a b = a * b * (a + b) * Q a b := by
    intro a b
    by_cases hb0 : b = 0
    · subst hb0
      rw [(carryCocycle_is_normalized_symm_two_cocycle p hp a 0 0).1]
      ring
    · have hbQ : (b : ℚ) ≠ 0 := by exact_mod_cast hb0
      have hpQ : (p : ℚ) ≠ 0 := by exact_mod_cast hp.ne_zero
      have hmul_b : ∀ (F : ℤ[X]) (m : ℕ), F.natDegree ≤ m →
          (b : ℚ) ^ m * Polynomial.aeval ((a : ℚ) / (b : ℚ)) F =
            ((∑ k ∈ Finset.range (m + 1), F.coeff k * a ^ k * b ^ (m - k) : ℤ) : ℚ) := by
        intro F m hm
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
      have hP_eval := hmul_b P d hP_deg
      have hR_eval : (p : ℚ) * ((b : ℚ) ^ p * Polynomial.aeval ((a : ℚ) / (b : ℚ)) R) =
          (((a + b) ^ p - a ^ p - b ^ p : ℤ) : ℚ) := by
        have h := congrArg (Polynomial.aeval ((a : ℚ) / (b : ℚ))) hpR
        simp only [map_mul, map_sub, map_pow, map_add, map_natCast,
          Polynomial.aeval_X, map_one] at h
        have h1 : (p : ℚ) * ((b : ℚ) ^ p * Polynomial.aeval ((a : ℚ) / (b : ℚ)) R) =
            (b : ℚ) ^ p * ((p : ℚ) * Polynomial.aeval ((a : ℚ) / (b : ℚ)) R) := by ring
        rw [h1, h, mul_sub, mul_sub, mul_one, ← mul_pow, ← mul_pow]
        have hab_div : (b : ℚ) * ((a : ℚ) / (b : ℚ) + 1) = (a : ℚ) + (b : ℚ) := by
          field_simp [hbQ]
        have ha_div : (b : ℚ) * ((a : ℚ) / (b : ℚ)) = (a : ℚ) := by
          field_simp [hbQ]
        rw [hab_div, ha_div]
        push_cast
        ring
      have hRP_eval :
          (b : ℚ) ^ p * Polynomial.aeval ((a : ℚ) / (b : ℚ)) R =
            ((a * b * (a + b) * Q a b : ℤ) : ℚ) := by
        have h := congrArg (Polynomial.aeval ((a : ℚ) / (b : ℚ))) hRP
        simp only [map_mul, map_add, Polynomial.aeval_X, map_one] at h
        rw [h]
        have hbp : (b : ℚ) ^ p = (b : ℚ) ^ 3 * (b : ℚ) ^ d := by
          rw [← pow_add]; congr 1; omega
        rw [hbp]
        have hfactor :
            (b : ℚ) ^ 3 * (b : ℚ) ^ d * (((a : ℚ) / (b : ℚ)) * (((a : ℚ) / (b : ℚ)) + 1) *
              Polynomial.aeval ((a : ℚ) / (b : ℚ)) P) =
            ((a : ℚ) * (b : ℚ) * ((a : ℚ) + (b : ℚ))) *
              ((b : ℚ) ^ d * Polynomial.aeval ((a : ℚ) / (b : ℚ)) P) := by
          field_simp [hbQ]
        rw [hfactor, hP_eval]
        simp [Q]
      rw [hRP_eval] at hR_eval
      have hmc : ((p : ℤ) * carryCocycle p a b : ℚ) =
          (((a + b) ^ p - a ^ p - b ^ p : ℤ) : ℚ) := by
        exact_mod_cast mul_carryCocycle p hp a b
      have hEqQ : (p : ℚ) * (carryCocycle p a b : ℚ) =
          (p : ℚ) * ((a * b * (a + b) * Q a b : ℤ) : ℚ) := by
        push_cast at hR_eval hmc ⊢
        linarith
      have hEqQ' : (carryCocycle p a b : ℚ) = ((a * b * (a + b) * Q a b : ℤ) : ℚ) :=
        mul_left_cancel₀ hpQ hEqQ
      exact_mod_cast hEqQ'
  have hR_coeff1 : R.coeff 1 = 1 := by
    apply mul_left_cancel₀ hp0
    have h := congrArg (fun F : ℤ[X] => F.coeff 1) hpR
    rw [Polynomial.coeff_C_mul] at h
    have hrhs : (((X + 1 : ℤ[X]) ^ p - X ^ p - 1).coeff 1) = (p : ℤ) := by
      rw [Polynomial.coeff_sub, Polynomial.coeff_sub, Polynomial.coeff_X_pow,
        if_neg (by omega), Polynomial.coeff_one, if_neg (by omega), sub_zero, sub_zero]
      rw [add_pow, Polynomial.finsetSum_coeff]
      rw [Finset.sum_eq_single 1]
      · simp
      · intro k _ hk1
        rw [one_pow, mul_one, mul_comm, ← Polynomial.C_eq_natCast, Polynomial.coeff_C_mul,
          Polynomial.coeff_X_pow, if_neg (Ne.symm hk1), mul_zero]
      · intro h1; exfalso; exact h1 (Finset.mem_range.mpr (by omega))
    linarith
  have hP_coeff0 : P.coeff 0 = 1 := by
    have h := congrArg (fun F : ℤ[X] => F.coeff 1) hRP
    have hX1 : (X * (X + 1) : ℤ[X]) = X ^ 2 + X := by ring
    rw [hX1, add_mul, Polynomial.coeff_add, Polynomial.coeff_X_pow_mul', if_neg (by omega),
      zero_add, Polynomial.coeff_X_mul] at h
    simpa [hR_coeff1] using h.symm
  have hR_coeff_top : R.coeff (p - 1) = 1 := by
    apply mul_left_cancel₀ hp0
    have h := congrArg (fun F : ℤ[X] => F.coeff (p - 1)) hpR
    rw [Polynomial.coeff_C_mul] at h
    have hrhs : (((X + 1 : ℤ[X]) ^ p - X ^ p - 1).coeff (p - 1)) = (p : ℤ) := by
      rw [Polynomial.coeff_sub, Polynomial.coeff_sub, Polynomial.coeff_X_pow,
        if_neg (by omega), Polynomial.coeff_one, if_neg (by omega), sub_zero, sub_zero]
      rw [add_pow, Polynomial.finsetSum_coeff]
      rw [Finset.sum_eq_single (p - 1)]
      · simp [Nat.choose_symm hp.one_le]
      · intro k _ hk1
        rw [one_pow, mul_one, mul_comm, ← Polynomial.C_eq_natCast, Polynomial.coeff_C_mul,
          Polynomial.coeff_X_pow, if_neg (Ne.symm hk1), mul_zero]
      · intro h1; exfalso; exact h1 (Finset.mem_range.mpr (by omega))
    linarith
  have hP_coeff_d : P.coeff d = 1 := by
    have h := congrArg (fun F : ℤ[X] => F.coeff (p - 1)) hRP
    have hX1 : (X * (X + 1) : ℤ[X]) = X ^ 2 + X := by ring
    rw [hX1, add_mul, Polynomial.coeff_add] at h
    have hsub2 : p - 1 - 2 = d := by omega
    have hge2 : 2 ≤ p - 1 := by omega
    rw [Polynomial.coeff_X_pow_mul', if_pos hge2, hsub2] at h
    have hP_p2 : P.coeff (p - 2) = 0 := Polynomial.coeff_eq_zero_of_natDegree_lt (by omega)
    have hXmul : (X * P).coeff (p - 1) = P.coeff (p - 2) := by
      have : p - 1 = (p - 2) + 1 := by omega
      rw [this, Polynomial.coeff_X_mul]
    rw [hXmul, hP_p2, add_zero] at h
    linarith
  have hP_eval_m1 : P.eval (-1) = 1 := by
    have hderiv_pR := congrArg Polynomial.derivative hpR
    rw [derivative_mul, derivative_C, zero_mul, zero_add,
      derivative_sub, derivative_sub, derivative_pow, derivative_pow,
      derivative_add, derivative_X, derivative_one, add_zero, mul_one,
      sub_zero, map_natCast] at hderiv_pR
    have hR' : derivative R = (X + 1) ^ (p - 1) - X ^ (p - 1) := by
      apply mul_left_cancel₀ (show ((p : ℕ) : ℤ[X]) ≠ 0 by exact_mod_cast hp.ne_zero)
      rw [hderiv_pR]
      ring
    have hR'_RP : derivative R = (2 * X + 1) * P + X * (X + 1) * derivative P := by
      rw [hRP, derivative_mul, derivative_mul, derivative_X, derivative_add, derivative_X,
        derivative_one]
      ring
    have hAtM1 := congrArg (Polynomial.eval (-1 : ℤ)) (hR'.symm.trans hR'_RP)
    have heven : Even (p - 1) := by
      rcases hp_odd with ⟨m, rfl⟩
      exact ⟨m, by omega⟩
    simp only [eval_sub, eval_pow, eval_add, eval_X, eval_one, eval_mul, eval_ofNat,
      neg_add_cancel, zero_pow (by omega : p - 1 ≠ 0), heven.neg_one_pow] at hAtM1
    linarith
  refine ⟨Q, hQ_hom, fun a b hgcd hp_dvd => ?_⟩
  haveI : Fact p.Prime := ⟨hp⟩
  have hQ_mod : ∀ a' b' : ℤ,
      ((Q a' b' : ℤ) : ZMod p) =
        ∑ k ∈ Finset.range (d + 1), (P.coeff k : ZMod p) * (a' : ZMod p) ^ k * (b' : ZMod p) ^ (d - k) := by
    intro a' b'
    simp [Q]
  have h_not_both : ¬ ((a : ZMod p) = 0 ∧ (b : ZMod p) = 0) := by
    rintro ⟨ha0, hb0⟩
    have ha_dvd : (p : ℤ) ∣ a := (ZMod.intCast_zmod_eq_zero_iff_dvd a p).mp ha0
    have hb_dvd : (p : ℤ) ∣ b := (ZMod.intCast_zmod_eq_zero_iff_dvd b p).mp hb0
    have hpa : p ∣ a.natAbs := Int.natCast_dvd.mp ha_dvd
    have hpb : p ∣ b.natAbs := Int.natCast_dvd.mp hb_dvd
    have hpg : p ∣ Int.gcd a b := Nat.dvd_gcd hpa hpb
    rw [hgcd] at hpg
    exact hp.not_dvd_one hpg
  have hp_zmod : ((a * b * (a + b) : ℤ) : ZMod p) = 0 :=
    (ZMod.intCast_zmod_eq_zero_iff_dvd _ p).mpr hp_dvd
  push_cast at hp_zmod
  have hcases : (a : ZMod p) = 0 ∨ (b : ZMod p) = 0 ∨ ((a : ZMod p) + (b : ZMod p)) = 0 := by
    rcases mul_eq_zero.mp hp_zmod with hab | hc
    · rcases mul_eq_zero.mp hab with ha | hb
      · exact Or.inl ha
      · exact Or.inr (Or.inl hb)
    · exact Or.inr (Or.inr hc)
  intro hpQ
  have hQ0 : ((Q a b : ℤ) : ZMod p) = 0 := (ZMod.intCast_zmod_eq_zero_iff_dvd _ p).mpr hpQ
  rw [hQ_mod] at hQ0
  rcases hcases with ha0 | hb0 | hc0
  · have hb_ne : (b : ZMod p) ≠ 0 := fun hb0 => h_not_both ⟨ha0, hb0⟩
    rw [Finset.sum_eq_single 0] at hQ0
    · simp only [hP_coeff0, Int.cast_one, pow_zero, mul_one, one_mul, Nat.sub_zero] at hQ0
      exact pow_ne_zero d hb_ne hQ0
    · intro k _ hk0
      rw [ha0, zero_pow hk0, mul_zero, zero_mul]
    · intro h0; exfalso; exact h0 (Finset.mem_range.mpr (Nat.succ_pos d))
  · have ha_ne : (a : ZMod p) ≠ 0 := fun ha0 => h_not_both ⟨ha0, hb0⟩
    rw [Finset.sum_eq_single d] at hQ0
    · simp only [hP_coeff_d, Int.cast_one, one_mul, Nat.sub_self, pow_zero, mul_one] at hQ0
      exact pow_ne_zero d ha_ne hQ0
    · intro k hk hkd
      have hsub_ne : d - k ≠ 0 := by
        have := Finset.mem_range.mp hk
        omega
      rw [hb0, zero_pow hsub_ne, mul_zero]
    · intro hd; exfalso; exact hd (Finset.mem_range.mpr (Nat.lt_succ_self d))
  · have hb_eq : (b : ZMod p) = -(a : ZMod p) := eq_neg_of_add_eq_zero_right hc0
    have ha_ne : (a : ZMod p) ≠ 0 := fun ha0 => h_not_both ⟨ha0, by rw [hb_eq, ha0, neg_zero]⟩
    have hd_even : Even d := by
      rcases hp_odd with ⟨m, rfl⟩
      exact ⟨m - 1, by omega⟩
    have hsum_eval :
        (∑ k ∈ Finset.range (d + 1),
            (P.coeff k : ZMod p) * (a : ZMod p) ^ k * (-(a : ZMod p)) ^ (d - k)) =
          (a : ZMod p) ^ d * ((P.eval (-1) : ℤ) : ZMod p) := by
      rw [Polynomial.eval_eq_sum_range' (Nat.lt_succ_of_le hP_deg)]
      push_cast
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun k hk => ?_
      have hkd : k ≤ d := Nat.lt_succ_iff.mp (Finset.mem_range.mp hk)
      rw [neg_eq_neg_one_mul, mul_pow]
      have hpow_a : (a : ZMod p) ^ k * (a : ZMod p) ^ (d - k) = (a : ZMod p) ^ d := by
        rw [← pow_add, Nat.add_sub_of_le hkd]
      have hsign : (-1 : ZMod p) ^ (d - k) = (-1 : ZMod p) ^ k := by
        have hmul1 : (-1 : ZMod p) ^ (d - k) * (-1 : ZMod p) ^ k = 1 := by
          rw [← pow_add, Nat.sub_add_cancel hkd, hd_even.neg_one_pow]
        have hsq1 : (-1 : ZMod p) ^ k * (-1 : ZMod p) ^ k = 1 := by
          rw [← pow_add, ← two_mul, Even.neg_one_pow (even_two_mul k)]
        calc
          (-1 : ZMod p) ^ (d - k)
            = (-1 : ZMod p) ^ (d - k) * ((-1 : ZMod p) ^ k * (-1 : ZMod p) ^ k) := by
                rw [hsq1, mul_one]
          _ = ((-1 : ZMod p) ^ (d - k) * (-1 : ZMod p) ^ k) * (-1 : ZMod p) ^ k := by ring
          _ = (-1 : ZMod p) ^ k := by rw [hmul1, one_mul]
      calc
        (P.coeff k : ZMod p) * (a : ZMod p) ^ k * ((-1 : ZMod p) ^ (d - k) * (a : ZMod p) ^ (d - k))
          = ((a : ZMod p) ^ k * (a : ZMod p) ^ (d - k)) * ((P.coeff k : ZMod p) * (-1 : ZMod p) ^ (d - k)) := by
              ring
        _ = (a : ZMod p) ^ d * ((P.coeff k : ZMod p) * (-1 : ZMod p) ^ k) := by
              rw [hpow_a, hsign]
    rw [hb_eq, hsum_eval, hP_eval_m1, Int.cast_one, mul_one] at hQ0
    exact pow_ne_zero d ha_ne hQ0

/-- **Universal Odd-Prime Divisibility (`C_3 ∣ C_p`):**
For every odd prime `p` and all integers `a, b : ℤ`, `a * b * (a + b) ∣ carryCocycle p a b`. -/
theorem carryCocycle_odd_prime_dvd_abc (p : ℕ) (hp : p.Prime) (hodd : p ≠ 2) (a b : ℤ) :
    a * b * (a + b) ∣ carryCocycle p a b := by
  rcases carryCocycle_odd_prime_factor p hp hodd with ⟨Q, hQ, _⟩
  exact ⟨Q a b, hQ a b⟩

/-- **Exact Odd-Prime Valuation Conservation:**
For every odd prime `p`, coprime `a, b : ℤ` with `p ∣ a b (a + b)`, and every exponent `e : ℕ`,
`p^e ∣ carryCocycle p a b ↔ p^e ∣ a * b * (a + b)`. -/
theorem carryCocycle_odd_prime_prime_pow_iff (p : ℕ) (hp : p.Prime) (hodd : p ≠ 2)
    (a b : ℤ) (hgcd : Int.gcd a b = 1) (hp_dvd : (p : ℤ) ∣ a * b * (a + b)) (e : ℕ) :
    (p : ℤ) ^ e ∣ carryCocycle p a b ↔ (p : ℤ) ^ e ∣ a * b * (a + b) := by
  rcases carryCocycle_odd_prime_factor p hp hodd with ⟨Q, hQ, hQcop⟩
  rw [hQ a b]
  constructor
  · intro h
    have hcop : IsCoprime ((p : ℤ) ^ e) (Q a b) := by
      have hp_prime : Prime (p : ℤ) := Nat.prime_iff_prime_int.mp hp
      have hcop1 : IsCoprime (p : ℤ) (Q a b) :=
        hp_prime.coprime_iff_not_dvd.mpr (hQcop a b hgcd hp_dvd)
      exact hcop1.pow_left
    exact hcop.dvd_of_dvd_mul_right h
  · intro h
    exact dvd_mul_of_dvd_left h (Q a b)

end PrimeIndexedCarryH2AndOddPrimeRigidity

/-! ## Section 5: The Single-Prime `p`-Wronskian & Multiplicity-Trap Wall -/

section BorgerWronskianTrap

/-- Single-prime `p`-Wronskian `W_p(a, b) := a^p * δ_p(b) - b^p * δ_p(a)` on `ℤ`. -/
def borgerWronskian (p : ℕ) (a b : ℤ) : ℤ :=
  a ^ p * pDerivation p b - b ^ p * pDerivation p a

/-- **Exact Integer Identity for the `p`-Wronskian:**
`p * W_p(a, b) = a * b * (a^(p - 1) - b^(p - 1))`. -/
theorem mul_borgerWronskian (p : ℕ) (hp : p.Prime) (a b : ℤ) :
    (p : ℤ) * borgerWronskian p a b = a * b * (a ^ (p - 1) - b ^ (p - 1)) := by
  unfold borgerWronskian
  have h1 : (p : ℤ) * (a ^ p * pDerivation p b - b ^ p * pDerivation p a) =
      a ^ p * ((p : ℤ) * pDerivation p b) - b ^ p * ((p : ℤ) * pDerivation p a) := by ring
  rw [h1, mul_pDerivation p hp b, mul_pDerivation p hp a]
  have ha : a ^ p = a * a ^ (p - 1) := by
    rw [← pow_succ', Nat.sub_add_cancel hp.one_le]
  have hb : b ^ p = b * b ^ (p - 1) := by
    rw [← pow_succ', Nat.sub_add_cancel hp.one_le]
  calc
    a ^ p * (b - b ^ p) - b ^ p * (a - a ^ p) = a ^ p * b - b ^ p * a := by ring
    _ = (a * a ^ (p - 1)) * b - (b * b ^ (p - 1)) * a := by rw [ha, hb]
    _ = a * b * (a ^ (p - 1) - b ^ (p - 1)) := by ring

/-- **Exact Carry-Cocycle Deformation of Three-Way Wronskian Symmetry:**
`W_p(a, a + b) - W_p(a, b) = -a * C_p(a, b)` and `W_p(a + b, b) - W_p(a, b) = b * C_p(a, b)`. -/
theorem borgerWronskian_abc_defect (p : ℕ) (hp : p.Prime) (a b : ℤ) :
    borgerWronskian p a (a + b) - borgerWronskian p a b = -a * carryCocycle p a b ∧
    borgerWronskian p (a + b) b - borgerWronskian p a b = b * carryCocycle p a b := by
  have hp0 : (p : ℤ) ≠ 0 := by exact_mod_cast hp.ne_zero
  have ha : a ^ p = a * a ^ (p - 1) := by rw [← pow_succ', Nat.sub_add_cancel hp.one_le]
  have hb : b ^ p = b * b ^ (p - 1) := by rw [← pow_succ', Nat.sub_add_cancel hp.one_le]
  have hab : (a + b) ^ p = (a + b) * (a + b) ^ (p - 1) := by
    rw [← pow_succ', Nat.sub_add_cancel hp.one_le]
  constructor
  · apply mul_left_cancel₀ hp0
    rw [mul_sub, mul_borgerWronskian p hp, mul_borgerWronskian p hp,
      show (p : ℤ) * (-a * carryCocycle p a b) = -a * ((p : ℤ) * carryCocycle p a b) by ring,
      mul_carryCocycle p hp, ha, hb, hab]
    ring
  · apply mul_left_cancel₀ hp0
    rw [mul_sub, mul_borgerWronskian p hp, mul_borgerWronskian p hp,
      show (p : ℤ) * (b * carryCocycle p a b) = b * ((p : ℤ) * carryCocycle p a b) by ring,
      mul_carryCocycle p hp, ha, hb, hab]
    ring

/-- **Universal Odd-Prime Divisibility `a b (a + b) ∣ p * W_p(a, b)`:**
Because `p - 1` is even for every odd prime `p`, `(a + b) ∣ (a² - b²) ∣ (a^(p-1) - b^(p-1))`. -/
theorem borgerWronskian_abc_dvd_mul (p : ℕ) (hp : p.Prime) (hodd : p ≠ 2) (a b : ℤ) :
    a * b * (a + b) ∣ (p : ℤ) * borgerWronskian p a b := by
  rw [mul_borgerWronskian p hp]
  have heven : Even (p - 1) := by
    rcases hp.odd_of_ne_two hodd with ⟨m, rfl⟩
    exact ⟨m, by omega⟩
  rcases heven with ⟨k, hk⟩
  have hpow : a ^ (p - 1) - b ^ (p - 1) = (a ^ 2) ^ k - (b ^ 2) ^ k := by
    rw [← pow_mul, ← pow_mul, show 2 * k = p - 1 by omega]
  have hdvd2 : (a + b) ∣ a ^ 2 - b ^ 2 := ⟨a - b, by ring⟩
  have hdvd_k : (a ^ 2 - b ^ 2) ∣ (a ^ 2) ^ k - (b ^ 2) ^ k := sub_dvd_pow_sub_pow (a ^ 2) (b ^ 2) k
  rw [hpow]
  exact mul_dvd_mul_left (a * b) (dvd_trans hdvd2 hdvd_k)

/-- **Exact Single-Prime Multiplicity Drop at `p`:**
For every odd prime `p`, if `p^e ∣ a b (a + b)` (`e ≥ 1`), then `p^(e - 1) ∣ W_p(a, b)`. -/
theorem borgerWronskian_exact_p_drop (p : ℕ) (hp : p.Prime) (hodd : p ≠ 2)
    (a b : ℤ) (e : ℕ) (he : 1 ≤ e) (hdvd : (p : ℤ) ^ e ∣ a * b * (a + b)) :
    (p : ℤ) ^ (e - 1) ∣ borgerWronskian p a b := by
  have hp0 : (p : ℤ) ≠ 0 := by exact_mod_cast hp.ne_zero
  have hdvd_pw : (p : ℤ) ^ e ∣ (p : ℤ) * borgerWronskian p a b :=
    dvd_trans hdvd (borgerWronskian_abc_dvd_mul p hp hodd a b)
  rcases hdvd_pw with ⟨r, hr⟩
  have heq : (p : ℤ) ^ e = (p : ℤ) * (p : ℤ) ^ (e - 1) := by
    rw [← pow_succ', Nat.sub_add_cancel he]
  rw [heq, mul_assoc] at hr
  exact ⟨r, mul_left_cancel₀ hp0 hr⟩

/-- **The Single-Prime `p`-Wronskian Multiplicity-Trap Wall:**
For every odd prime `p` and every `q` coprime to `p` (in particular every other prime `q ≠ p`),
`q^e ∣ a * b * (a + b) ⇒ q^e ∣ W_p(a, b)`.
Unlike `d/dX` over `K[X]` (which drops all irreducible factors simultaneously), `W_p` drops only
the single prime `p` and leaves every coprime prime power `q^e` completely intact. -/
theorem borgerWronskian_other_prime_no_drop (p : ℕ) (hp : p.Prime) (hodd : p ≠ 2)
    (q : ℕ) (hcop : Nat.Coprime p q) (a b : ℤ) (e : ℕ)
    (hdvd : (q : ℤ) ^ e ∣ a * b * (a + b)) :
    (q : ℤ) ^ e ∣ borgerWronskian p a b := by
  have hdvd_pw : (q : ℤ) ^ e ∣ (p : ℤ) * borgerWronskian p a b :=
    dvd_trans hdvd (borgerWronskian_abc_dvd_mul p hp hodd a b)
  have hcopZ : IsCoprime ((q : ℤ) ^ e) (p : ℤ) :=
    (Int.isCoprime_iff_nat_coprime.mpr (by simpa using hcop.symm)).pow_left
  exact hcopZ.dvd_of_dvd_mul_left hdvd_pw

end BorgerWronskianTrap

/-! ## Section 6: Orbifold Bogomolov–Miyaoka–Yau `bmyRho`, Noether–Xiao Amplification & Genus-2 Picard–Parshin Anatomy -/

section OrbifoldBMYAndPicardParshin

/-- Piecewise-hyperbolic conductance-to-curvature function `rho(g, s)` of orbifold
Bogomolov–Miyaoka–Yau. -/
noncomputable def bmyRho (g : ℕ) (s : ℝ) : ℝ :=
  if 3 * s ≤ (g : ℝ) - 1 then 3 * s else 2 * (g : ℝ) - 2 - ((g : ℝ) - 1) ^ 2 / (3 * s)

/-- **Exact Legendre / Cauchy–Schwarz Excess Identity:**
`3 s - (2 (g - 1) - (g - 1)² / (3 s)) = (3 s - (g - 1))² / (3 s) ≥ 0`. -/
theorem bmyRho_excess_eq_sq (g : ℕ) (s : ℝ) (hs : 0 < s) :
    3 * s - (2 * ((g : ℝ) - 1) - ((g : ℝ) - 1) ^ 2 / (3 * s)) =
      (3 * s - ((g : ℝ) - 1)) ^ 2 / (3 * s) := by
  have h3s : 3 * s ≠ 0 := by linarith
  field_simp [h3s]
  ring

/-- **Exact Variational Characterization of Orbifold BMY `rho(g, s)`:**
For every genus `g ≥ 2` and conductance `s > 0`,
`bmyRho g s = min_{α ∈ [0, 1]} (2 (g - 1) (1 - α) + 3 s α²)`. -/
theorem bmyRho_eq_min_orbifold_interp (g : ℕ) (hg : 2 ≤ g) (s : ℝ) (hs : 0 < s) :
    (∀ α ∈ Set.Icc (0 : ℝ) 1, bmyRho g s ≤ 2 * ((g : ℝ) - 1) * (1 - α) + 3 * s * α ^ 2) ∧
    (∃ α ∈ Set.Icc (0 : ℝ) 1, bmyRho g s = 2 * ((g : ℝ) - 1) * (1 - α) + 3 * s * α ^ 2) := by
  have hg1 : (1 : ℝ) ≤ (g : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (g : ℝ) := by exact_mod_cast hg
    linarith
  have h3s_pos : 0 < 3 * s := by linarith
  unfold bmyRho
  split_ifs with hle
  · refine ⟨fun α hα => ?_, ⟨1, ⟨by norm_num, le_rfl⟩, by ring⟩⟩
    have hdiff :
        (2 * ((g : ℝ) - 1) * (1 - α) + 3 * s * α ^ 2) - 3 * s =
          (1 - α) * (2 * (((g : ℝ) - 1) - 3 * s) + 3 * s * (1 - α)) := by ring
    have h1a : 0 ≤ 1 - α := sub_nonneg.mpr hα.2
    have hinner : 0 ≤ 2 * (((g : ℝ) - 1) - 3 * s) + 3 * s * (1 - α) := by nlinarith
    linarith [mul_nonneg h1a hinner]
  · have hgt : (g : ℝ) - 1 < 3 * s := lt_of_not_ge hle
    refine ⟨fun α _ => ?_, ⟨((g : ℝ) - 1) / (3 * s), ⟨by positivity, (div_le_one h3s_pos).mpr hgt.le⟩, ?_⟩⟩
    · have hcomp :
          (2 * ((g : ℝ) - 1) * (1 - α) + 3 * s * α ^ 2) -
            (2 * (g : ℝ) - 2 - ((g : ℝ) - 1) ^ 2 / (3 * s)) =
          (3 * s * α - ((g : ℝ) - 1)) ^ 2 / (3 * s) := by
        field_simp [h3s_pos.ne']
        ring
      have hnn : 0 ≤ (3 * s * α - ((g : ℝ) - 1)) ^ 2 / (3 * s) := by positivity
      linarith
    · field_simp [h3s_pos.ne']
      ring

/-- Universal bounds on `bmyRho g s`: `0 < bmyRho g s`, `bmyRho g s ≤ 3 s`, and `bmyRho g s < 2g - 2`. -/
theorem bmyRho_bounds (g : ℕ) (hg : 2 ≤ g) (s : ℝ) (hs : 0 < s) :
    0 < bmyRho g s ∧ bmyRho g s ≤ 3 * s ∧ bmyRho g s < 2 * (g : ℝ) - 2 := by
  have hg1 : (1 : ℝ) ≤ (g : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (g : ℝ) := by exact_mod_cast hg
    linarith
  have h3s_pos : 0 < 3 * s := by linarith
  have hmin := (bmyRho_eq_min_orbifold_interp g hg s hs).1
  have hle3s : bmyRho g s ≤ 3 * s := by
    simpa using hmin 1 ⟨by norm_num, le_rfl⟩
  unfold bmyRho
  split_ifs with hle
  · refine ⟨by linarith, le_rfl, by linarith⟩
  · have hgt : (g : ℝ) - 1 < 3 * s := lt_of_not_ge hle
    have hfrac_pos : 0 < ((g : ℝ) - 1) ^ 2 / (3 * s) := by positivity
    have hfrac_lt : ((g : ℝ) - 1) ^ 2 / (3 * s) < (g : ℝ) - 1 := by
      rw [div_lt_iff₀ h3s_pos]
      nlinarith
    have hle' : 2 * (g : ℝ) - 2 - ((g : ℝ) - 1) ^ 2 / (3 * s) ≤ 3 * s := by
      simpa [bmyRho, hle] using hle3s
    exact ⟨by linarith, hle', by linarith⟩

/-- Monotonicity of `bmyRho g s` in the conductance `s > 0`. -/
theorem bmyRho_monotone (g : ℕ) (hg : 2 ≤ g) {s₁ s₂ : ℝ} (hs₁ : 0 < s₁) (hle : s₁ ≤ s₂) :
    bmyRho g s₁ ≤ bmyRho g s₂ := by
  have hs₂ : 0 < s₂ := lt_of_lt_of_le hs₁ hle
  rcases (bmyRho_eq_min_orbifold_interp g hg s₂ hs₂).2 with ⟨α, hα, hEq⟩
  have h1 := (bmyRho_eq_min_orbifold_interp g hg s₁ hs₁).1 α hα
  rw [hEq]
  have hsq : 0 ≤ α ^ 2 := sq_nonneg α
  nlinarith

/-- **Noether + Xiao Slope Inequality ⇒ Exact `δ ≤ ((2g + 1) / (g - 1)) κ` Bound:**
Unconditionally derives the exact singular-fiber multiplier `(2g + 1) / (g - 1)` from
Noether's formula `12 λ = κ + δ` and Xiao's slope inequality `κ ≥ (4 (g - 1) / g) λ`. -/
theorem noether_xiao_implies_delta_bound (g : ℕ) (hg : 2 ≤ g) (lam kappa delta : ℝ)
    (hNoether : 12 * lam = kappa + delta)
    (hXiao : (4 * ((g : ℝ) - 1) / (g : ℝ)) * lam ≤ kappa) :
    delta ≤ ((2 * (g : ℝ) + 1) / ((g : ℝ) - 1)) * kappa := by
  have hg_pos : (0 : ℝ) < (g : ℝ) := by
    have : (2 : ℝ) ≤ (g : ℝ) := by exact_mod_cast hg
    linarith
  have hg1_pos : (0 : ℝ) < (g : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (g : ℝ) := by exact_mod_cast hg
    linarith
  have h1 : 4 * ((g : ℝ) - 1) * lam ≤ (g : ℝ) * kappa := by
    have := mul_le_mul_of_nonneg_left hXiao hg_pos.le
    have hsimp : (g : ℝ) * ((4 * ((g : ℝ) - 1) / (g : ℝ)) * lam) = 4 * ((g : ℝ) - 1) * lam := by
      field_simp [hg_pos.ne']
    linarith
  have h2 : ((g : ℝ) - 1) * (kappa + delta) ≤ 3 * (g : ℝ) * kappa := by
    nlinarith
  have h3 : ((g : ℝ) - 1) * delta ≤ (2 * (g : ℝ) + 1) * kappa := by linarith
  rw [div_mul_eq_mul_div, le_div_iff₀ hg1_pos]
  linarith

/-- **Exact BMY `κ → δ` Amplification:**
Substituting `κ ≤ (2g - 2 + ε) Δ + τ` into `noether_xiao_implies_delta_bound` produces the exact
`4g + 2` discriminant slope and `(2g + 1) / (g - 1)` bad-fiber multiplier. -/
theorem noether_xiao_bmy_delta_amplification (g : ℕ) (hg : 2 ≤ g) (lam kappa delta Δ τ ε : ℝ)
    (hNoether : 12 * lam = kappa + delta)
    (hXiao : (4 * ((g : ℝ) - 1) / (g : ℝ)) * lam ≤ kappa)
    (hBMY : kappa ≤ (2 * (g : ℝ) - 2 + ε) * Δ + τ) :
    delta ≤ (4 * (g : ℝ) + 2 + ((2 * (g : ℝ) + 1) / ((g : ℝ) - 1)) * ε) * Δ +
      ((2 * (g : ℝ) + 1) / ((g : ℝ) - 1)) * τ := by
  have hg1_pos : (0 : ℝ) < (g : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (g : ℝ) := by exact_mod_cast hg
    linarith
  have hmult_nonneg : 0 ≤ (2 * (g : ℝ) + 1) / ((g : ℝ) - 1) := by positivity
  have hd := noether_xiao_implies_delta_bound g hg lam kappa delta hNoether hXiao
  have hscale := mul_le_mul_of_nonneg_left hBMY hmult_nonneg
  have hident :
      ((2 * (g : ℝ) + 1) / ((g : ℝ) - 1)) * ((2 * (g : ℝ) - 2 + ε) * Δ + τ) =
        (4 * (g : ℝ) + 2 + ((2 * (g : ℝ) + 1) / ((g : ℝ) - 1)) * ε) * Δ +
          ((2 * (g : ℝ) + 1) / ((g : ℝ) - 1)) * τ := by
    field_simp [hg1_pos.ne']
    ring
  linarith

/-- **Vertical Wronskian Weierstrass Midpoint Identity:**
On `C_λ : y³ = x² (x - 1)(x - λ)`, the derivative of `(x / y)³ = x / ((x - 1)(x - λ))` has
exact numerator `(x - 1)(x - λ) - x((x - 1) + (x - λ)) = λ - x²`, certifying that
`W(ω₁, ω₂)` vanishes at the collar midpoint `x² = λ`. -/
theorem picardParshin_vertical_wronskian_numerator {R : Type*} [CommRing R] (x lam : R) :
    (x - 1) * (x - lam) - x * ((x - 1) + (x - lam)) = lam - x ^ 2 := by
  ring

/-- **Exact Integral Scaling Shift (`+2 log c`) on `Y³ = X²(X - c)(X - a)`:**
Under `X = c x, Y = c^(4/3) y`, `ω₁ = dX/Y` scales by `c^(-1/3)` and `ω₂ = X dX/Y²` scales by
`c^(-2/3)`, so `det H⁰(ω¹)` scales by `c⁻¹`, `det H⁰(ω²)` scales by `c⁻³`, and the net shift
in `detDegree(2) - detDegree(1)` is identically `2 * log c`. -/
theorem picardParshin_integral_detDegree_shift {c : ℝ} (hc : 0 < c) :
    (c ^ (-(1 / 3 : ℝ)) * c ^ (-(2 / 3 : ℝ)) = c⁻¹) ∧
    (c ^ (-(2 / 3 : ℝ)) * c ^ (-(1 : ℝ)) * c ^ (-(4 / 3 : ℝ)) = c ^ (-(3 : ℝ))) ∧
    (-(Real.log (c ^ (-(3 : ℝ)))) - (-(Real.log c⁻¹)) = 2 * Real.log c) := by
  refine ⟨?_, ?_, ?_⟩
  · rw [← Real.rpow_add hc]
    norm_num
    exact Real.rpow_neg_one c
  · rw [← Real.rpow_add hc, ← Real.rpow_add hc]
    norm_num
  · rw [Real.log_rpow hc, Real.log_inv]
    ring

/-- **Theta-Graph Special-Fiber Orbifold Compression Regime (`e ≥ 9`):**
At a tame bad prime `p^e ∥ a` or `p^e ∥ c`, `Y³ = X²(X - c)(X - a)` has a semistable Theta-graph
special fiber with `3` parallel nodes of thickness `e` (conductance `s_p = 3 / e`). For every
`e ≥ 9`, `bmyRho 2 (3 / e)` drops strictly into the linear orbifold regime `9 / e ≤ 1 < 2 = 2g - 2`. -/
theorem picardParshin_theta_orbifold_regime (e : ℕ) (he : 9 ≤ e) :
    bmyRho 2 (3 / (e : ℝ)) = 9 / (e : ℝ) ∧ bmyRho 2 (3 / (e : ℝ)) ≤ 1 := by
  have he_pos : (0 : ℝ) < (e : ℝ) := by
    have : (9 : ℝ) ≤ (e : ℝ) := by exact_mod_cast he
    linarith
  have he9 : (9 : ℝ) ≤ (e : ℝ) := by exact_mod_cast he
  have h3s : 3 * (3 / (e : ℝ)) ≤ ((2 : ℕ) : ℝ) - 1 := by
    have hmul : 3 * (3 / (e : ℝ)) = 9 / (e : ℝ) := by ring
    rw [hmul]
    norm_num
    exact (div_le_one he_pos).mpr he9
  unfold bmyRho
  rw [if_pos h3s]
  have h9e : 3 * (3 / (e : ℝ)) = 9 / (e : ℝ) := by ring
  rw [h9e]
  exact ⟨rfl, (div_le_one he_pos).mpr he9⟩

end OrbifoldBMYAndPicardParshin

end StandaloneProofs.NumberTheory.PolynomialMasonStothersAndCarryWronskian
