import Mathlib

/-!
# `|T|`-Free `EffectiveSubspace ⇒ Effective abc`, Arakelov–Tropical Height Sandwich & Cyclotomic Schreier Ramanujan–Cheeger Duality

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
of three cross-domain theorems uniting Diophantine geometry, Arakelov/tropical height theory, and
spectral graph theory:

1. **Part I — `|T|`-Free `EffectiveSubspace` at `(r = 2, R = 3)` ⟹ Effective Linear `abc`:**
   - Exact global Product Formula `∏_{p ∈ n.primeFactors} |n|_p = (n : ℝ)⁻¹`
     (`padicNormFactor_prod_eq_inv`).
   - Exact `(r = 2, R = 3)` Subspace product formula across `∞` and `T = (a b c).primeFactors` for
     every coprime `a + b = c`: the archimedean + `p`-adic linear-form product equals
     `(c * max(a, b)²)⁻¹ < max(a, b)⁻³` (`abc_subspace_exact_product_formula`,
     `abc_subspace_product_le_inv_cube`).
   - Primitive orthogonal hyperplane height wall: every nonzero `(y₀, y₁) ∈ ℤ²` with
     `y₀ a + y₁ b = 0` (`Nat.Coprime a b`) satisfies `max(a, b) ≤ max(|y₀|, |y₁|)`
     (`coprime_orthog_hyperplane_height_ge`).
   - Conditional implication: any `|T|`-free `EffectiveSubspace` theorem at `(r = 2, R = 3)` for
     `{x₀, x₁, x₀ + x₁}` implies effective linear `abc`
     (`t_free_effective_subspace_r2_R3_implies_effective_abc`).
   - Exact `r`-term Product-Formula generalization for any `r ≥ 1` positive integers
     `x : Fin r → ℕ` with sum `S = ∑ x_i` coprime to each `x_i`
     (`multi_term_subspace_exact_product_formula`).

2. **Part II — Arakelov–Tropical / Fubini–Study–Weil Height Sandwich:**
   - Defines `tropicalHeight x = max_i log |x i|` and `arakelovLpHeight p x = p⁻¹ log (∑ |x i|^p)`.
   - Proves the exact LogSumExp–Max sandwich `h_∞(x) ≤ h_{L^p}(x) ≤ h_∞(x) + log |ι| / p`
     (`arakelov_lp_tropical_height_sandwich`), the exact Fubini–Study–Weil sandwich at `p = 2`
     with gap `(1/2) log |ι|` (`arakelov_fubini_study_tropical_sandwich`), exact upper-equality iff
     all `|x i|` are equal (`arakelov_lp_height_eq_upper_iff_balanced`), and the tropical
     zero-temperature limit `h_{L^p}(x) → h_∞(x)` as `p → ∞` (`arakelov_lp_height_tendsto_tropical`).

3. **Part III — Cyclotomic Habiro–Hecke Schreier Graph & Two-Sided Ramanujan–Cheeger Duality:**
   - Self-contained weighted-graph Cheeger theory (`cheeger_upper_bound`,
     `cheeger_lower_bound_rayleigh` via finite threshold-sweep discrete coarea).
   - Universal weighted-graph Laplacian–adjacency identity
     `dirichletEnergy G W f = degNormSq G W f - 2 ∑_e W_e f(src e) f(tgt e)`
     (`dirichletEnergy_eq_degNormSq_sub_two_adj`) and two-sided spectral-gap ↔ conductance duality
     (`spectral_gap_implies_cheeger_conductance`, `cheeger_conductance_implies_spectral_bound`).
   - Constructs the 2-regular cyclotomic Schreier graph `cyclotomicSchreierGraph N u` on `ZMod N`
     and proves its graph Dirichlet energy equals `2 ‖f‖₂² - Re ⟨T_u^{(1)} f, f⟩`
     (`cyclotomicSchreierGraph_deg`, `cyclotomic_schreier_dirichlet_eq_hecke`).

## Prior Art & Attribution
- **Diophantine Subspace Theorem & `abc` Equivalences:** D. Masser (1985) and J. Oesterlé (1988,
  *Séminaire Bourbaki* Exp. 694); W. M. Schmidt (1972, *Ann. Math.* 96); H. P. Schlickewei (1977);
  J.-H. Evertse & H. P. Schlickewei (2002); P. Vojta (1987, *LNM 1239*); N. D. Elkies (1991,
  *IMRN*); E. Bombieri (1994, ETH Zürich Preprint); A. Granville & T. J. Tucker (2002,
  *Notices AMS*). Provenance: **Mechanization of Known Theorem** / **Conditional Reduction /
  Cross-Domain Bridge**.
- **Interface Attribution (Levent Alpöge):** The `|T|`-free `EffectiveSubspace` interface at
  `(r = 2, R = 3)` analyzed in Part I models the public Lean 4 statement interface released by
  **Levent Alpöge** (`statements_only.tar.gz`, December 7, 2026), clarifying the exact equivalence
  between `|T|`-free effective Subspace bounds and effective linear `abc` (as opposed to the
  classical `|T|`-dependent Schmidt–Schlickewei Subspace Theorem). Every implication takes the
  Subspace bound explicitly as a `Prop` hypothesis.
- **Arakelov / Fubini–Study–Weil Height Sandwich & Discrete Cheeger–Ramanujan Duality:** Standard
  archimedean local height comparison (`L^p` / Fubini–Study vs. Weil `L^∞`), J. Cheeger (1970)
  and N. Alon & V. D. Milman (1985) discrete Cheeger conductance–spectral gap inequality, and
  finite-level cyclotomic Hecke / Schreier operators on `L²(ZMod N)`. Provenance: **Mechanization
  of Known Theorem** / **Conditional Reduction / Cross-Domain Bridge**.

## Scope & Non-Claims
- **No unconditional proof of the `abc` conjecture over `ℚ`, Effective Subspace, Effective Roth,
  or Effective Mordell over `ℚ` is claimed or proved here.**
- `t_free_effective_subspace_r2_R3_implies_effective_abc` is strictly a **conditional** theorem:
  it assumes an explicit `|T|`-free `EffectiveSubspace` hypothesis as a Lean `Prop` parameter and
  derives effective linear `abc`.
- All product-formula identities, Arakelov–tropical height sandwiches, weighted-graph Cheeger
  bounds, and cyclotomic Schreier–Hecke Dirichlet identities are unconditional algebraic/analytic
  theorems over finite sets and finite graphs.
-/

set_option autoImplicit false

namespace StandaloneProofs.NumberTheory.EffectiveSubspaceAbcAndTropicalHeightEquivalence

open scoped BigOperators
open Finset

/-! ## Part I — `|T|`-Free `EffectiveSubspace` at `(r = 2, R = 3)` ⟹ Effective Linear `abc` -/

section EffectiveSubspaceToAbc

/-- Exact `p`-adic valuation factor `|n|_p = p^{-v_p(n)}` as a real number. -/
noncomputable def padicNormFactor (p n : ℕ) : ℝ :=
  (p : ℝ) ^ (-(n.factorization p : ℤ))

/-- Whenever `p ∉ n.primeFactors`, `|n|_p = 1`. -/
theorem padicNormFactor_eq_one_of_not_mem (p n : ℕ) (hp : p ∉ n.primeFactors) :
    padicNormFactor p n = 1 := by
  unfold padicNormFactor
  have h0 : n.factorization p = 0 := by
    by_contra hne
    have hmem : p ∈ n.factorization.support := Finsupp.mem_support_iff.mpr hne
    rw [Nat.support_factorization] at hmem
    exact hp hmem
  simp [h0]

/-- **Exact Global Product Formula on `ℚ` (`∏_{p ∈ n.primeFactors} |n|_p = n⁻¹`):** -/
theorem padicNormFactor_prod_eq_inv (n : ℕ) (hn : n ≠ 0) :
    (∏ p ∈ n.primeFactors, padicNormFactor p n) = ((n : ℝ))⁻¹ := by
  have hfac : ∏ p ∈ n.primeFactors, (p : ℝ) ^ (n.factorization p) = (n : ℝ) := by
    have hnat : ∏ p ∈ n.primeFactors, p ^ (n.factorization p) = n := by
      simpa [Finsupp.prod, Nat.support_factorization] using Nat.prod_factorization_pow_eq_self hn
    exact_mod_cast hnat
  have hprod :
      ∏ p ∈ n.primeFactors, padicNormFactor p n =
        (∏ p ∈ n.primeFactors, (p : ℝ) ^ (n.factorization p))⁻¹ := by
    rw [← Finset.prod_inv_distrib]
    refine Finset.prod_congr rfl fun p _ => ?_
    unfold padicNormFactor
    rw [zpow_neg, zpow_natCast]
  rw [hprod, hfac]

/-- Extending the Product Formula over any finite superset `S ⊇ n.primeFactors`. -/
theorem padicNormFactor_prod_superset (n : ℕ) (hn : n ≠ 0) (S : Finset ℕ)
    (hsub : n.primeFactors ⊆ S) :
    (∏ p ∈ S, padicNormFactor p n) = ((n : ℝ))⁻¹ := by
  rw [← Finset.prod_subset hsub (fun p _ hp => padicNormFactor_eq_one_of_not_mem p n hp)]
  exact padicNormFactor_prod_eq_inv n hn

/-- **Exact `(r = 2, R = 3)` `abc` Subspace Product-Formula Identity:**
For every coprime positive triple `a + b = c`, picking `(x₀, x₁)` at `∞` and `p ∣ a b` and
`(x₀, x₀ + x₁)` at `p ∣ c` across `T = (a b c).primeFactors` yields the exact product
`(c * max(a, b)²)⁻¹`. -/
theorem abc_subspace_exact_product_formula (a b c : ℕ) (ha : 0 < a) (hb : 0 < b)
    (habc : a + b = c) (hcop : Nat.Coprime a b) :
    ((a : ℝ) * (b : ℝ) / ((max a b : ℕ) : ℝ) ^ 2) *
      (∏ p ∈ (a * b * c).primeFactors,
        if p ∣ c then padicNormFactor p a * padicNormFactor p c
        else padicNormFactor p a * padicNormFactor p b) =
      ((c : ℝ) * ((max a b : ℕ) : ℝ) ^ 2)⁻¹ := by
  have hc : 0 < c := by omega
  have hcop_bc : Nat.Coprime b c := by
    rw [← habc]
    exact (Nat.coprime_add_self_right (m := b) (n := a)).mpr hcop.symm
  have hprod_split :
      (∏ p ∈ (a * b * c).primeFactors,
        if p ∣ c then padicNormFactor p a * padicNormFactor p c
        else padicNormFactor p a * padicNormFactor p b) =
      (∏ p ∈ (a * b * c).primeFactors, padicNormFactor p a) *
      (∏ p ∈ (a * b * c).primeFactors, padicNormFactor p b) *
      (∏ p ∈ (a * b * c).primeFactors, padicNormFactor p c) := by
    rw [← Finset.prod_mul_distrib, ← Finset.prod_mul_distrib]
    refine Finset.prod_congr rfl fun p hp => ?_
    have hp_prime : Nat.Prime p := Nat.prime_of_mem_primeFactors hp
    by_cases hpc : p ∣ c
    · rw [if_pos hpc]
      have hnb : ¬ p ∣ b := fun hpb => hp_prime.not_dvd_one (hcop_bc.gcd_eq_one ▸ Nat.dvd_gcd hpb hpc)
      have hnb_mem : p ∉ b.primeFactors := fun h => hnb (Nat.dvd_of_mem_primeFactors h)
      rw [padicNormFactor_eq_one_of_not_mem p b hnb_mem]
      ring
    · rw [if_neg hpc]
      have hnc_mem : p ∉ c.primeFactors := fun h => hpc (Nat.dvd_of_mem_primeFactors h)
      rw [padicNormFactor_eq_one_of_not_mem p c hnc_mem]
      ring
  have hsub_a : a.primeFactors ⊆ (a * b * c).primeFactors :=
    Nat.primeFactors_mono ⟨b * c, by ring⟩ (by positivity)
  have hsub_b : b.primeFactors ⊆ (a * b * c).primeFactors :=
    Nat.primeFactors_mono ⟨a * c, by ring⟩ (by positivity)
  have hsub_c : c.primeFactors ⊆ (a * b * c).primeFactors :=
    Nat.primeFactors_mono ⟨a * b, by ring⟩ (by positivity)
  rw [hprod_split,
      padicNormFactor_prod_superset a (by omega) _ hsub_a,
      padicNormFactor_prod_superset b (by omega) _ hsub_b,
      padicNormFactor_prod_superset c (by omega) _ hsub_c]
  have haR : (a : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  have hbR : (b : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  have hcR : (c : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  have hmR : ((max a b : ℕ) : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  field_simp [haR, hbR, hcR, hmR]

/-- Because `c = a + b > max(a, b)`, the exact `(r = 2, R = 3)` `abc` Subspace product is
strictly below `max(a, b)⁻³` — beating the Subspace exponent `-(2 + ε)` for every `ε < 1`. -/
theorem abc_subspace_product_le_inv_cube (a b c : ℕ) (ha : 0 < a) (hb : 0 < b)
    (habc : a + b = c) (hcop : Nat.Coprime a b) :
    ((a : ℝ) * (b : ℝ) / ((max a b : ℕ) : ℝ) ^ 2) *
      (∏ p ∈ (a * b * c).primeFactors,
        if p ∣ c then padicNormFactor p a * padicNormFactor p c
        else padicNormFactor p a * padicNormFactor p b) <
      (((max a b : ℕ) : ℝ) ^ 3)⁻¹ := by
  rw [abc_subspace_exact_product_formula a b c ha hb habc hcop]
  have hm_pos : (0 : ℝ) < ((max a b : ℕ) : ℝ) := Nat.cast_pos.mpr (by omega)
  have hmc : ((max a b : ℕ) : ℝ) < (c : ℝ) := by exact_mod_cast (show max a b < c by omega)
  have hden : ((max a b : ℕ) : ℝ) ^ 3 < (c : ℝ) * ((max a b : ℕ) : ℝ) ^ 2 := by
    nlinarith [sq_pos_of_pos hm_pos]
  exact inv_strictAnti₀ (pow_pos hm_pos 3) hden

/-- **Primitive Orthogonal Hyperplane Height Wall:**
Every nonzero integer covector `(y₀, y₁) ∈ ℤ²` orthogonal to coprime `(a, b)` (`y₀ a + y₁ b = 0`)
has projective height `max(|y₀|, |y₁|) ≥ max(a, b)`. -/
theorem coprime_orthog_hyperplane_height_ge (a b : ℕ) (ha : 0 < a) (hb : 0 < b)
    (hcop : Nat.Coprime a b) (y₀ y₁ : ℤ) (hne : y₀ ≠ 0 ∨ y₁ ≠ 0)
    (horth : y₀ * (a : ℤ) + y₁ * (b : ℤ) = 0) :
    max a b ≤ max y₀.natAbs y₁.natAbs := by
  have hy₀_ne : y₀ ≠ 0 := by
    intro h0; subst h0
    simp only [zero_mul, zero_add] at horth
    have hy1 : y₁ = 0 := (mul_eq_zero.mp horth).resolve_right (by exact_mod_cast (show b ≠ 0 by omega))
    rcases hne with h | h
    · exact h rfl
    · exact h hy1
  have hy₁_ne : y₁ ≠ 0 := by
    intro h0; subst h0
    simp only [zero_mul, add_zero] at horth
    have hy0 : y₀ = 0 := (mul_eq_zero.mp horth).resolve_right (by exact_mod_cast (show a ≠ 0 by omega))
    rcases hne with h | h
    · exact h hy0
    · exact h rfl
  have hdvd_a : a ∣ y₁.natAbs := by
    have h1 : (a : ℤ) ∣ y₁ * (b : ℤ) := ⟨-y₀, by linarith⟩
    have h2 : a ∣ y₁.natAbs * b := by
      have := Int.natAbs_dvd_natAbs.mpr h1
      simpa [Int.natAbs_mul] using this
    exact hcop.dvd_of_dvd_mul_right h2
  have hdvd_b : b ∣ y₀.natAbs := by
    have h1 : (b : ℤ) ∣ y₀ * (a : ℤ) := ⟨-y₁, by linarith⟩
    have h2 : b ∣ y₀.natAbs * a := by
      have := Int.natAbs_dvd_natAbs.mpr h1
      simpa [Int.natAbs_mul] using this
    exact hcop.symm.dvd_of_dvd_mul_right h2
  have ha_le : a ≤ y₁.natAbs := Nat.le_of_dvd (Int.natAbs_pos.mpr hy₁_ne) hdvd_a
  have hb_le : b ≤ y₀.natAbs := Nat.le_of_dvd (Int.natAbs_pos.mpr hy₀_ne) hdvd_b
  exact max_le (le_trans ha_le (le_max_right _ _)) (le_trans hb_le (le_max_left _ _))

/-- Exact natural radical `rad(n) = ∏_{p ∈ n.primeFactors} p`. -/
def radNat (n : ℕ) : ℕ :=
  ∏ p ∈ n.primeFactors, p

theorem log_radNat_eq_sum_log (n : ℕ) :
    Real.log (radNat n : ℝ) = ∑ p ∈ n.primeFactors, Real.log (p : ℝ) := by
  unfold radNat
  rw [Nat.cast_prod, Real.log_prod]
  intro p hp
  exact Nat.cast_ne_zero.mpr (Nat.prime_of_mem_primeFactors hp).ne_zero

/-- **`|T|`-Free `EffectiveSubspace` at `(r = 2, R = 3)` ⟹ Effective Linear `abc`:**
If a `|T|`-free `EffectiveSubspace` theorem holds for the single triple `{x₀, x₁, x₀ + x₁}`
with hyperplane ceiling `H_hyp ≥ 1` and linear prime-sum factor `K_sub`, then every coprime
`a + b = c` obeys effective linear `abc`:
`log c ≤ max (log (2 H_hyp)) (K_sub * log rad(abc) + log 2)`. -/
theorem t_free_effective_subspace_r2_R3_implies_effective_abc
    (H_hyp : ℕ) (K_sub : ℝ) (_hH : 1 ≤ H_hyp)
    (hSub : ∀ (a b c : ℕ), 0 < a → 0 < b → a + b = c → Nat.Coprime a b →
      ((a : ℝ) * (b : ℝ) / ((max a b : ℕ) : ℝ) ^ 2) *
        (∏ p ∈ (a * b * c).primeFactors,
          if p ∣ c then padicNormFactor p a * padicNormFactor p c
          else padicNormFactor p a * padicNormFactor p b) <
        (((max a b : ℕ) : ℝ) ^ 3)⁻¹ →
      (Real.log ((max a b : ℕ) : ℝ) ≤ K_sub * ∑ p ∈ (a * b * c).primeFactors, Real.log (p : ℝ)) ∨
        ∃ y₀ y₁ : ℤ, (y₀ ≠ 0 ∨ y₁ ≠ 0) ∧ y₀ * (a : ℤ) + y₁ * (b : ℤ) = 0 ∧
          max y₀.natAbs y₁.natAbs ≤ H_hyp)
    (a b c : ℕ) (ha : 0 < a) (hb : 0 < b) (habc : a + b = c) (hcop : Nat.Coprime a b) :
    Real.log (c : ℝ) ≤
      max (Real.log (2 * (H_hyp : ℝ))) (K_sub * Real.log (radNat (a * b * c) : ℝ) + Real.log 2) := by
  have hc_pos : (0 : ℝ) < (c : ℝ) := Nat.cast_pos.mpr (by omega)
  have hm_pos : (0 : ℝ) < ((max a b : ℕ) : ℝ) := Nat.cast_pos.mpr (by omega)
  have hc_le_2m : (c : ℝ) ≤ 2 * ((max a b : ℕ) : ℝ) := by
    have : c ≤ 2 * max a b := by omega
    exact_mod_cast this
  have hlogc : Real.log (c : ℝ) ≤ Real.log ((max a b : ℕ) : ℝ) + Real.log 2 := by
    have h1 := Real.log_le_log hc_pos hc_le_2m
    rw [Real.log_mul (by norm_num) hm_pos.ne'] at h1
    linarith
  rcases hSub a b c ha hb habc hcop (abc_subspace_product_le_inv_cube a b c ha hb habc hcop) with
    hlin | ⟨y₀, y₁, hne, horth, hyle⟩
  · rw [log_radNat_eq_sum_log]
    exact le_trans (by linarith) (le_max_right _ _)
  · have hm_le : max a b ≤ H_hyp :=
      le_trans (coprime_orthog_hyperplane_height_ge a b ha hb hcop y₀ y₁ hne horth) hyle
    have hc_le_2H : (c : ℝ) ≤ 2 * (H_hyp : ℝ) := by
      have : c ≤ 2 * H_hyp := by omega
      exact_mod_cast this
    exact le_trans (Real.log_le_log hc_pos hc_le_2H) (le_max_left _ _)

/-- **Exact `r`-Term Multi-Variable Subspace Product-Formula Identity (`r ≥ 1`):**
For any `r` and positive integers `x : Fin r → ℕ` with sum `S = ∑ i, x i` coprime to each `x i`,
the archimedean + `p`-adic Subspace product across `∞` and `T = (S * ∏ i, x i).primeFactors`
equals `(S * H^r)⁻¹`. -/
theorem multi_term_subspace_exact_product_formula {r : ℕ} (x : Fin r → ℕ)
    (hx : ∀ i, 0 < x i) (H : ℝ) (hH : H ≠ 0)
    (hcopS : ∀ i, Nat.Coprime (x i) (∑ j : Fin r, x j))
    (hS_pos : 0 < ∑ j : Fin r, x j) :
    ((∏ i : Fin r, (x i : ℝ)) / H ^ r) *
      (∏ p ∈ ((∑ j : Fin r, x j) * ∏ i : Fin r, x i).primeFactors,
        if p ∣ (∑ j : Fin r, x j) then padicNormFactor p (∑ j : Fin r, x j)
        else ∏ i : Fin r, padicNormFactor p (x i)) =
      (((∑ j : Fin r, x j : ℕ) : ℝ) * H ^ r)⁻¹ := by
  set S : ℕ := ∑ j : Fin r, x j
  set P : ℕ := ∏ i : Fin r, x i
  have hP_pos : 0 < P := Finset.prod_pos fun i _ => hx i
  have hprod_split :
      (∏ p ∈ (S * P).primeFactors,
        if p ∣ S then padicNormFactor p S
        else ∏ i : Fin r, padicNormFactor p (x i)) =
      (∏ p ∈ (S * P).primeFactors, padicNormFactor p S) *
      (∏ p ∈ (S * P).primeFactors, ∏ i : Fin r, padicNormFactor p (x i)) := by
    rw [← Finset.prod_mul_distrib]
    refine Finset.prod_congr rfl fun p hp => ?_
    have hp_prime : Nat.Prime p := Nat.prime_of_mem_primeFactors hp
    by_cases hpS : p ∣ S
    · rw [if_pos hpS]
      have hall1 : ∏ i : Fin r, padicNormFactor p (x i) = 1 := by
        refine Finset.prod_eq_one fun i _ => ?_
        have hnx : ¬ p ∣ x i := fun hpx =>
          hp_prime.not_dvd_one ((hcopS i).gcd_eq_one ▸ Nat.dvd_gcd hpx hpS)
        exact padicNormFactor_eq_one_of_not_mem p (x i) fun h => hnx (Nat.dvd_of_mem_primeFactors h)
      rw [hall1, mul_one]
    · rw [if_neg hpS]
      rw [padicNormFactor_eq_one_of_not_mem p S fun h => hpS (Nat.dvd_of_mem_primeFactors h), one_mul]
  rw [hprod_split, Finset.prod_comm]
  have hsubS : S.primeFactors ⊆ (S * P).primeFactors :=
    Nat.primeFactors_mono ⟨P, rfl⟩ (by positivity)
  rw [padicNormFactor_prod_superset S (by omega) _ hsubS]
  have hprod_x :
      (∏ i : Fin r, ∏ p ∈ (S * P).primeFactors, padicNormFactor p (x i)) =
        (∏ i : Fin r, ((x i : ℝ))⁻¹) := by
    refine Finset.prod_congr rfl fun i _ => ?_
    have hxi_dvd : x i ∣ P := Finset.dvd_prod_of_mem x (Finset.mem_univ i)
    have hsub_i : (x i).primeFactors ⊆ (S * P).primeFactors :=
      Nat.primeFactors_mono (dvd_mul_of_dvd_right hxi_dvd S) (by positivity)
    exact padicNormFactor_prod_superset (x i) (by have := hx i; omega) _ hsub_i
  rw [hprod_x, Finset.prod_inv_distrib]
  have hP_ne : (∏ i : Fin r, (x i : ℝ)) ≠ 0 := by
    refine Finset.prod_ne_zero_iff.mpr fun i _ => ?_
    exact Nat.cast_ne_zero.mpr (by have := hx i; omega)
  have hS_ne : (S : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  have hHr_ne : H ^ r ≠ 0 := pow_ne_zero r hH
  field_simp [hP_ne, hS_ne, hHr_ne]

end EffectiveSubspaceToAbc

/-! ## Part II — Arakelov–Tropical / Fubini–Study–Weil Height Sandwich -/

section ArakelovTropicalHeightSandwich

/-- Inverse-temperature-`β` LogSumExp tropical smoothing `β⁻¹ * log (∑_i exp (β * z i))`. -/
noncomputable def logSumExp {ι : Type*} [Fintype ι] (β : ℝ) (z : ι → ℝ) : ℝ :=
  β⁻¹ * Real.log (∑ i : ι, Real.exp (β * z i))

private theorem finset_lse_sandwich {α : Type*} (s : Finset α) (f : α → ℝ) {a₀ : α}
    (ha₀ : a₀ ∈ s) (hmax : ∀ a ∈ s, f a ≤ f a₀) {β : ℝ} (hβ : 0 < β) :
    f a₀ ≤ β⁻¹ * Real.log (∑ a ∈ s, Real.exp (β * f a)) ∧
      β⁻¹ * Real.log (∑ a ∈ s, Real.exp (β * f a)) ≤ f a₀ + Real.log (s.card : ℝ) / β := by
  have hs_pos : (0 : ℝ) < (s.card : ℝ) := Nat.cast_pos.mpr (Finset.card_pos.mpr ⟨a₀, ha₀⟩)
  have hden_pos : 0 < ∑ a ∈ s, Real.exp (β * f a) :=
    Finset.sum_pos (fun _ _ => Real.exp_pos _) ⟨a₀, ha₀⟩
  constructor
  · have hle : Real.exp (β * f a₀) ≤ ∑ a ∈ s, Real.exp (β * f a) :=
      Finset.single_le_sum (f := fun a => Real.exp (β * f a)) (fun _ _ => (Real.exp_pos _).le) ha₀
    have hlog : β * f a₀ ≤ Real.log (∑ a ∈ s, Real.exp (β * f a)) := by
      rw [← Real.log_exp (β * f a₀)]; exact Real.log_le_log (Real.exp_pos _) hle
    calc f a₀ = β⁻¹ * (β * f a₀) := by field_simp [hβ.ne']
      _ ≤ β⁻¹ * Real.log (∑ a ∈ s, Real.exp (β * f a)) :=
          mul_le_mul_of_nonneg_left hlog (inv_nonneg.mpr hβ.le)
  · have hsum_le : ∑ a ∈ s, Real.exp (β * f a) ≤ (s.card : ℝ) * Real.exp (β * f a₀) := by
      calc ∑ a ∈ s, Real.exp (β * f a)
          ≤ ∑ _a ∈ s, Real.exp (β * f a₀) :=
            Finset.sum_le_sum fun a ha => Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_left (hmax a ha) hβ.le)
        _ = (s.card : ℝ) * Real.exp (β * f a₀) := by simp
    have hlog : Real.log (∑ a ∈ s, Real.exp (β * f a)) ≤ Real.log (s.card : ℝ) + β * f a₀ := by
      calc Real.log (∑ a ∈ s, Real.exp (β * f a))
          ≤ Real.log ((s.card : ℝ) * Real.exp (β * f a₀)) := Real.log_le_log hden_pos hsum_le
        _ = Real.log (s.card : ℝ) + β * f a₀ := by
            rw [Real.log_mul hs_pos.ne' (Real.exp_pos _).ne', Real.log_exp]
    calc β⁻¹ * Real.log (∑ a ∈ s, Real.exp (β * f a))
        ≤ β⁻¹ * (Real.log (s.card : ℝ) + β * f a₀) :=
          mul_le_mul_of_nonneg_left hlog (inv_nonneg.mpr hβ.le)
      _ = f a₀ + Real.log (s.card : ℝ) / β := by field_simp [hβ.ne']; ring

/-- **Exact LogSumExp–Max Tropical Sandwich:**
For `β > 0` and `M = max_i z_i`, `M ≤ logSumExp β z ≤ M + log |ι| / β`. -/
theorem logSumExp_sandwich {ι : Type*} [Fintype ι] [Nonempty ι] {β : ℝ} (hβ : 0 < β) (z : ι → ℝ) :
    let M := Finset.univ.sup' Finset.univ_nonempty z
    M ≤ logSumExp β z ∧ logSumExp β z ≤ M + Real.log (Fintype.card ι : ℝ) / β := by
  intro M
  obtain ⟨i₀, hi₀_mem, hi₀⟩ := Finset.exists_mem_eq_sup' Finset.univ_nonempty z
  have h := finset_lse_sandwich Finset.univ z hi₀_mem
    (fun i hi => hi₀ ▸ Finset.le_sup' z hi) hβ
  simpa [logSumExp, M, hi₀] using h

/-- **Exact Upper-Bound Equality Characterization for `logSumExp`:**
`logSumExp β z = M + log |ι| / β` iff `z` is constant (`∀ i, z i = M`). -/
theorem logSumExp_eq_upper_iff_const {ι : Type*} [Fintype ι] [Nonempty ι] {β : ℝ} (hβ : 0 < β)
    (z : ι → ℝ) :
    let M := Finset.univ.sup' Finset.univ_nonempty z
    logSumExp β z = M + Real.log (Fintype.card ι : ℝ) / β ↔ ∀ i : ι, z i = M := by
  intro M
  have hden_pos : 0 < ∑ i : ι, Real.exp (β * z i) :=
    Finset.sum_pos (fun j _ => Real.exp_pos (β * z j)) Finset.univ_nonempty
  have hN_pos : (0 : ℝ) < (Fintype.card ι : ℝ) := Nat.cast_pos.mpr Fintype.card_pos
  constructor
  · intro heq
    have hlog_eq : Real.log (∑ i : ι, Real.exp (β * z i)) =
        Real.log ((Fintype.card ι : ℝ) * Real.exp (β * M)) := by
      rw [Real.log_mul hN_pos.ne' (Real.exp_pos _).ne', Real.log_exp]
      unfold logSumExp at heq
      have hmul := congrArg (fun t => β * t) heq
      have h1 : β * (β⁻¹ * Real.log (∑ i : ι, Real.exp (β * z i))) =
          Real.log (∑ i : ι, Real.exp (β * z i)) := by field_simp [hβ.ne']
      have h2 : β * (M + Real.log (Fintype.card ι : ℝ) / β) =
          Real.log (Fintype.card ι : ℝ) + β * M := by field_simp [hβ.ne']; ring
      linarith
    have hsum_eq : ∑ i : ι, Real.exp (β * z i) = ∑ _i : ι, Real.exp (β * M) := by
      simpa using Real.log_injOn_pos (Set.mem_Ioi.mpr hden_pos)
        (Set.mem_Ioi.mpr (mul_pos hN_pos (Real.exp_pos _))) hlog_eq
    have hpt := (Finset.sum_eq_sum_iff_of_le fun i _ =>
      Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_left (Finset.le_sup' z (Finset.mem_univ i)) hβ.le)).mp hsum_eq
    exact fun i => mul_left_cancel₀ hβ.ne' (Real.exp_injective (hpt i (Finset.mem_univ i)))
  · intro hconst
    unfold logSumExp
    have hsum : ∑ i : ι, Real.exp (β * z i) = (Fintype.card ι : ℝ) * Real.exp (β * M) := by simp [hconst]
    rw [hsum, Real.log_mul hN_pos.ne' (Real.exp_pos _).ne', Real.log_exp]
    field_simp [hβ.ne']; ring

/-- Tropical limit: `logSumExp β z → max_i z_i` as `β → ∞`. -/
theorem logSumExp_tendsto_max {ι : Type*} [Fintype ι] [Nonempty ι] (z : ι → ℝ) :
    Filter.Tendsto (fun β : ℝ => logSumExp β z) Filter.atTop
      (nhds (Finset.univ.sup' Finset.univ_nonempty z)) := by
  let M := Finset.univ.sup' Finset.univ_nonempty z
  have hupper : Filter.Tendsto (fun β : ℝ => M + Real.log (Fintype.card ι : ℝ) / β)
      Filter.atTop (nhds M) := by
    simpa [add_zero] using (tendsto_const_nhds (x := M)).add
      ((tendsto_const_nhds (x := Real.log (Fintype.card ι : ℝ))).div_atTop Filter.tendsto_id)
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hupper ?_ ?_
  · filter_upwards [Filter.eventually_gt_atTop (0 : ℝ)] with β hβ; exact (logSumExp_sandwich hβ z).1
  · filter_upwards [Filter.eventually_gt_atTop (0 : ℝ)] with β hβ; exact (logSumExp_sandwich hβ z).2

/-- Tropical / Weil local archimedean height `h_∞(x) = max_i log |x i|`. -/
noncomputable def tropicalHeight {ι : Type*} [Fintype ι] [Nonempty ι] (x : ι → ℝ) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty (fun i => Real.log |x i|)

/-- Arakelov `L^p` local archimedean height `h_{L^p}(x) = p⁻¹ * log (∑_i |x i|^p)` (`p > 0`).
At `p = 2`, this is the exact Hermitian Fubini–Study local height `log ‖x‖₂`. -/
noncomputable def arakelovLpHeight {ι : Type*} [Fintype ι] (p : ℝ) (x : ι → ℝ) : ℝ :=
  p⁻¹ * Real.log (∑ i : ι, |x i| ^ p)

/-- Exact identification of Arakelov `L^p` height with `logSumExp` on `i ↦ log |x i|`. -/
theorem arakelovLpHeight_eq_logSumExp {ι : Type*} [Fintype ι] (p : ℝ) (x : ι → ℝ)
    (hx : ∀ i, x i ≠ 0) :
    arakelovLpHeight p x = logSumExp p (fun i => Real.log |x i|) := by
  unfold arakelovLpHeight logSumExp
  congr 2
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Real.rpow_def_of_pos (abs_pos.mpr (hx i)), mul_comm]

/-- **Exact Arakelov–Tropical Height Sandwich:**
For every `p > 0` and every nonzero coordinate tuple `x : ι → ℝ`:
`h_∞(x) ≤ h_{L^p}(x) ≤ h_∞(x) + log |ι| / p`. -/
theorem arakelov_lp_tropical_height_sandwich {ι : Type*} [Fintype ι] [Nonempty ι]
    {p : ℝ} (hp : 0 < p) (x : ι → ℝ) (hx : ∀ i, x i ≠ 0) :
    tropicalHeight x ≤ arakelovLpHeight p x ∧
      arakelovLpHeight p x ≤ tropicalHeight x + Real.log (Fintype.card ι : ℝ) / p := by
  rw [arakelovLpHeight_eq_logSumExp p x hx]
  exact logSumExp_sandwich hp (fun i => Real.log |x i|)

/-- **Exact Hermitian Fubini–Study vs. Weil Height Gap (`p = 2`):**
`h_∞(x) ≤ (1 / 2) log (∑ |x i|²) ≤ h_∞(x) + (1 / 2) log |ι|`. -/
theorem arakelov_fubini_study_tropical_sandwich {ι : Type*} [Fintype ι] [Nonempty ι]
    (x : ι → ℝ) (hx : ∀ i, x i ≠ 0) :
    tropicalHeight x ≤ (2 : ℝ)⁻¹ * Real.log (∑ i : ι, |x i| ^ 2) ∧
      (2 : ℝ)⁻¹ * Real.log (∑ i : ι, |x i| ^ 2) ≤
        tropicalHeight x + Real.log (Fintype.card ι : ℝ) / 2 := by
  have h := arakelov_lp_tropical_height_sandwich (p := (2 : ℝ)) (by norm_num) x hx
  have hsq : ∀ i : ι, |x i| ^ (2 : ℝ) = |x i| ^ (2 : ℕ) := fun i => Real.rpow_two |x i|
  simpa [arakelovLpHeight, hsq] using h

/-- **Exact Equality Characterization (`h_{L^p}(x) = h_∞(x) + log |ι| / p` iff all `|x i|` are equal):**
Attained iff all homogeneous coordinates lie on the same sphere. -/
theorem arakelov_lp_height_eq_upper_iff_balanced {ι : Type*} [Fintype ι] [Nonempty ι]
    {p : ℝ} (hp : 0 < p) (x : ι → ℝ) (hx : ∀ i, x i ≠ 0) :
    arakelovLpHeight p x = tropicalHeight x + Real.log (Fintype.card ι : ℝ) / p ↔
      ∀ i j : ι, |x i| = |x j| := by
  rw [arakelovLpHeight_eq_logSumExp p x hx]
  have hiff : logSumExp p (fun i => Real.log |x i|) =
      tropicalHeight x + Real.log (Fintype.card ι : ℝ) / p ↔
      ∀ i : ι, Real.log |x i| = tropicalHeight x :=
    logSumExp_eq_upper_iff_const hp (fun i => Real.log |x i|)
  rw [hiff]
  constructor
  · intro hconst i j
    have hij : Real.log |x i| = Real.log |x j| := (hconst i).trans (hconst j).symm
    exact Real.log_injOn_pos (Set.mem_Ioi.mpr (abs_pos.mpr (hx i)))
      (Set.mem_Ioi.mpr (abs_pos.mpr (hx j))) hij
  · intro heq i
    obtain ⟨j₀, _, hj₀⟩ := Finset.exists_mem_eq_sup' Finset.univ_nonempty (fun j => Real.log |x j|)
    change Real.log |x i| = Finset.univ.sup' Finset.univ_nonempty (fun j => Real.log |x j|)
    rw [hj₀, heq i j₀]

/-- **Tropical Zero-Temperature Limit (`h_{L^p}(x) → h_∞(x)` as `p → ∞`):** -/
theorem arakelov_lp_height_tendsto_tropical {ι : Type*} [Fintype ι] [Nonempty ι]
    (x : ι → ℝ) (hx : ∀ i, x i ≠ 0) :
    Filter.Tendsto (fun p : ℝ => arakelovLpHeight p x) Filter.atTop (nhds (tropicalHeight x)) := by
  have heq : (fun p : ℝ => arakelovLpHeight p x) =
      (fun p : ℝ => logSumExp p (fun i => Real.log |x i|)) :=
    funext fun p => arakelovLpHeight_eq_logSumExp p x hx
  rw [heq]
  exact logSumExp_tendsto_max (fun i => Real.log |x i|)

end ArakelovTropicalHeightSandwich

/-! ## Part III — Cyclotomic Habiro–Hecke Schreier Graph & Two-Sided Ramanujan–Cheeger Duality -/

section WeightedGraphCheegerCore

/-- A finite directed multigraph with vertex type `V`, edge type `E`, and incidence maps `src`, `tgt`. -/
structure DirGraph (V E : Type*) where
  src : E → V
  tgt : E → V

variable {V E : Type*} [Fintype V] [DecidableEq V] [Fintype E]

/-- Weighted vertex degree on a `DirGraph V E`: each edge `e` contributes `W e` to both `src e`
and `tgt e`. -/
def deg (G : DirGraph V E) (W : E → ℝ) (v : V) : ℝ :=
  ∑ e : E, ((if G.src e = v then W e else 0) + (if G.tgt e = v then W e else 0))

/-- Weighted volume of a vertex subset `S`: `vol(S) = ∑_{v ∈ S} deg(v)`. -/
def vol (G : DirGraph V E) (W : E → ℝ) (S : Finset V) : ℝ :=
  ∑ v ∈ S, deg G W v

/-- Total weighted cut crossing between `S` and `Sᶜ`. -/
def cut (G : DirGraph V E) (W : E → ℝ) (S : Finset V) : ℝ :=
  ∑ e : E, if (G.src e ∈ S ∧ G.tgt e ∉ S) ∨ (G.tgt e ∈ S ∧ G.src e ∉ S) then W e else 0

/-- Conductance (Cheeger ratio) `φ(S) = cut(S) / min(vol(S), vol(Sᶜ))`. -/
noncomputable def conductance (G : DirGraph V E) (W : E → ℝ) (S : Finset V) : ℝ :=
  cut G W S / min (vol G W S) (vol G W Sᶜ)

/-- Finite set of nontrivial cuts `0 < vol(S) < vol(V)`. -/
noncomputable def nontrivialCuts (G : DirGraph V E) (W : E → ℝ) : Finset (Finset V) :=
  by
    classical
    exact Finset.univ.filter (fun S : Finset V => 0 < vol G W S ∧ vol G W S < vol G W Finset.univ)

/-- Discrete Cheeger constant (graph conductance) `h_G = min_{0 < vol(S) < vol(V)} φ(S)`. -/
noncomputable def cheegerConst (G : DirGraph V E) (W : E → ℝ)
    (hne : (nontrivialCuts G W).Nonempty) : ℝ :=
  (nontrivialCuts G W).inf' hne (conductance G W)

/-- Weighted graph Dirichlet energy `E(f) = ∑_e W_e (f(tgt e) - f(src e))²`. -/
def dirichletEnergy (G : DirGraph V E) (W : E → ℝ) (f : V → ℝ) : ℝ :=
  ∑ e : E, W e * (f (G.tgt e) - f (G.src e)) ^ 2

/-- Degree-weighted `L²` norm squared `‖f‖²_deg = ∑_v deg(v) f(v)²`. -/
def degNormSq (G : DirGraph V E) (W : E → ℝ) (f : V → ℝ) : ℝ :=
  ∑ v : V, deg G W v * (f v) ^ 2

/-- Degree-weighted inner product `⟨f, g⟩_deg = ∑_v deg(v) f(v) g(v)`. -/
def degInner (G : DirGraph V E) (W : E → ℝ) (f g : V → ℝ) : ℝ :=
  ∑ v : V, deg G W v * f v * g v

/-- Normalized graph Laplacian Rayleigh quotient `R(f) = E(f) / ‖f‖²_deg`. -/
noncomputable def rayleigh (G : DirGraph V E) (W : E → ℝ) (f : V → ℝ) : ℝ :=
  dirichletEnergy G W f / degNormSq G W f

omit [Fintype V] in
private theorem deg_nonneg (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e) (v : V) :
    0 ≤ deg G W v :=
  Finset.sum_nonneg fun e _ => add_nonneg (by split_ifs <;> [exact hW e; exact le_rfl])
    (by split_ifs <;> [exact hW e; exact le_rfl])

omit [Fintype V] in
private theorem vol_nonneg (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e) (S : Finset V) :
    0 ≤ vol G W S :=
  Finset.sum_nonneg fun v _ => deg_nonneg G hW v

omit [Fintype V] in
private theorem vol_mono (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e) {S T : Finset V}
    (hsub : S ⊆ T) : vol G W S ≤ vol G W T :=
  Finset.sum_le_sum_of_subset_of_nonneg hsub fun v _ _ => deg_nonneg G hW v

omit [Fintype V] in
private theorem cut_nonneg (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e) (S : Finset V) :
    0 ≤ cut G W S :=
  Finset.sum_nonneg fun e _ => by split_ifs <;> [exact hW e; exact le_rfl]

omit [Fintype V] [DecidableEq V] in
private theorem dirichletEnergy_nonneg (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e) (f : V → ℝ) :
    0 ≤ dirichletEnergy G W f :=
  Finset.sum_nonneg fun e _ => mul_nonneg (hW e) (sq_nonneg _)

private theorem degNormSq_nonneg (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e) (f : V → ℝ) :
    0 ≤ degNormSq G W f :=
  Finset.sum_nonneg fun v _ => mul_nonneg (deg_nonneg G hW v) (sq_nonneg _)

/-- Degree–edge incidence summation identity: `∑_v deg(v) h(v) = ∑_e W_e (h(src e) + h(tgt e))`. -/
theorem sum_deg_mul_eq_sum_edges (G : DirGraph V E) (W : E → ℝ) (h : V → ℝ) :
    (∑ v : V, deg G W v * h v) = ∑ e : E, W e * (h (G.src e) + h (G.tgt e)) := by
  unfold deg; simp_rw [Finset.sum_mul]; rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun e _ => ?_
  simp only [add_mul, Finset.sum_add_distrib, ite_mul, zero_mul, Finset.sum_ite_eq,
    Finset.mem_univ, ↓reduceIte]; ring

private theorem vol_add_vol_compl (G : DirGraph V E) (W : E → ℝ) (S : Finset V) :
    vol G W S + vol G W Sᶜ = vol G W Finset.univ :=
  Finset.sum_add_sum_compl S (deg G W)

private theorem conductance_nonneg (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e) (S : Finset V) :
    0 ≤ conductance G W S :=
  div_nonneg (cut_nonneg G hW S) (le_min (vol_nonneg G hW S) (vol_nonneg G hW Sᶜ))

private theorem cheegerConst_nonneg (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    (hne : (nontrivialCuts G W).Nonempty) :
    0 ≤ cheegerConst G W hne :=
  Finset.le_inf'_iff _ _ |>.mpr fun S _ => conductance_nonneg G hW S

private theorem cheegerConst_le_conductance (G : DirGraph V E) (W : E → ℝ)
    (hne : (nontrivialCuts G W).Nonempty) {S : Finset V}
    (hS1 : 0 < vol G W S) (hS2 : vol G W S < vol G W Finset.univ) :
    cheegerConst G W hne ≤ conductance G W S :=
  Finset.inf'_le (conductance G W) (Finset.mem_filter.mpr ⟨Finset.mem_univ S, hS1, hS2⟩)

private def cutTestFn (G : DirGraph V E) (W : E → ℝ) (S : Finset V) (v : V) : ℝ :=
  if v ∈ S then vol G W Sᶜ else -vol G W S

private theorem cutTestFn_deg_ortho (G : DirGraph V E) (W : E → ℝ) (S : Finset V) :
    degInner G W (cutTestFn G W S) (fun _ => 1) = 0 := by
  unfold degInner cutTestFn
  rw [← Finset.sum_add_sum_compl S]
  have h1 : ∑ v ∈ S, deg G W v * (if v ∈ S then vol G W Sᶜ else -vol G W S) * 1 =
      vol G W S * vol G W Sᶜ := by
    unfold vol; rw [Finset.sum_mul]; exact Finset.sum_congr rfl fun v hv => by simp [hv]
  have h2 : ∑ v ∈ Sᶜ, deg G W v * (if v ∈ S then vol G W Sᶜ else -vol G W S) * 1 =
      -(vol G W Sᶜ * vol G W S) := by
    calc ∑ v ∈ Sᶜ, deg G W v * (if v ∈ S then vol G W Sᶜ else -vol G W S) * 1
        = ∑ v ∈ Sᶜ, -(deg G W v * vol G W S) :=
          Finset.sum_congr rfl fun v hv => by simp [Finset.mem_compl.mp hv]
      _ = -(vol G W Sᶜ * vol G W S) := by unfold vol; rw [Finset.sum_neg_distrib, Finset.sum_mul]
  rw [h1, h2]; ring

private theorem cutTestFn_degNormSq (G : DirGraph V E) (W : E → ℝ) (S : Finset V) :
    degNormSq G W (cutTestFn G W S) = vol G W S * vol G W Sᶜ * vol G W Finset.univ := by
  unfold degNormSq cutTestFn
  rw [← Finset.sum_add_sum_compl S]
  have h1 : ∑ v ∈ S, deg G W v * (if v ∈ S then vol G W Sᶜ else -vol G W S) ^ 2 =
      vol G W S * (vol G W Sᶜ) ^ 2 := by
    unfold vol; rw [Finset.sum_mul]; exact Finset.sum_congr rfl fun v hv => by simp [hv]
  have h2 : ∑ v ∈ Sᶜ, deg G W v * (if v ∈ S then vol G W Sᶜ else -vol G W S) ^ 2 =
      vol G W Sᶜ * (vol G W S) ^ 2 := by
    unfold vol; rw [Finset.sum_mul]
    exact Finset.sum_congr rfl fun v hv => by simp [Finset.mem_compl.mp hv]
  rw [h1, h2, ← vol_add_vol_compl G W S]; ring

private theorem cutTestFn_dirichletEnergy (G : DirGraph V E) (W : E → ℝ) (S : Finset V) :
    dirichletEnergy G W (cutTestFn G W S) = cut G W S * (vol G W Finset.univ) ^ 2 := by
  unfold dirichletEnergy cut cutTestFn
  rw [Finset.sum_mul]
  refine Finset.sum_congr rfl fun e _ => ?_
  have hsum := vol_add_vol_compl G W S
  by_cases hs : G.src e ∈ S <;> by_cases ht : G.tgt e ∈ S
  · simp [hs, ht]
  · simp only [hs, ht, not_false_eq_true, and_self, true_or, ↓reduceIte]; rw [← hsum]; ring
  · simp only [hs, ht, not_false_eq_true, and_self, or_true, ↓reduceIte]; rw [← hsum]; ring
  · simp [hs, ht]

private theorem cutTestFn_rayleigh_le_two_conductance (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    (S : Finset V) (hS1 : 0 < vol G W S) (hS2 : 0 < vol G W Sᶜ) :
    rayleigh G W (cutTestFn G W S) ≤ 2 * conductance G W S := by
  have hray : rayleigh G W (cutTestFn G W S) = cut G W S * (1 / vol G W S + 1 / vol G W Sᶜ) := by
    unfold rayleigh
    rw [cutTestFn_dirichletEnergy, cutTestFn_degNormSq, ← vol_add_vol_compl G W S]
    field_simp [hS1.ne', hS2.ne', (by linarith : vol G W S + vol G W Sᶜ ≠ 0)]; ring
  rw [hray]; unfold conductance
  have hmin : 0 < min (vol G W S) (vol G W Sᶜ) := lt_min hS1 hS2
  have hsum : 1 / vol G W S + 1 / vol G W Sᶜ ≤ 2 / min (vol G W S) (vol G W Sᶜ) :=
    calc 1 / vol G W S + 1 / vol G W Sᶜ
        ≤ 1 / min (vol G W S) (vol G W Sᶜ) + 1 / min (vol G W S) (vol G W Sᶜ) :=
          add_le_add (one_div_le_one_div_of_le hmin (min_le_left _ _))
            (one_div_le_one_div_of_le hmin (min_le_right _ _))
      _ = 2 / min (vol G W S) (vol G W Sᶜ) := by ring
  calc cut G W S * (1 / vol G W S + 1 / vol G W Sᶜ)
      ≤ cut G W S * (2 / min (vol G W S) (vol G W Sᶜ)) := mul_le_mul_of_nonneg_left hsum (cut_nonneg G hW S)
    _ = 2 * (cut G W S / min (vol G W S) (vol G W Sᶜ)) := by ring

/-- **Easy Half of Discrete Cheeger (`λ₂ ≤ 2 h_G`):** -/
theorem cheeger_upper_bound (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    (hne : (nontrivialCuts G W).Nonempty) {lam2 : ℝ}
    (hspec : ∀ f : V → ℝ, degInner G W f (fun _ => 1) = 0 →
      lam2 * degNormSq G W f ≤ dirichletEnergy G W f) :
    lam2 ≤ 2 * cheegerConst G W hne := by
  obtain ⟨S, hS_mem, hS_eq⟩ := Finset.exists_mem_eq_inf' hne (conductance G W)
  have hS_vol : 0 < vol G W S ∧ vol G W S < vol G W Finset.univ := (Finset.mem_filter.mp hS_mem).2
  have hS_compl : 0 < vol G W Sᶜ := by linarith [vol_add_vol_compl G W S]
  have hnorm_pos : 0 < degNormSq G W (cutTestFn G W S) := by
    rw [cutTestFn_degNormSq]; exact mul_pos (mul_pos hS_vol.1 hS_compl) (lt_trans hS_vol.1 hS_vol.2)
  have hle_ray : lam2 ≤ rayleigh G W (cutTestFn G W S) :=
    (le_div_iff₀ hnorm_pos).mpr (hspec _ (cutTestFn_deg_ortho G W S))
  rw [show cheegerConst G W hne = conductance G W S from hS_eq]
  exact le_trans hle_ray (cutTestFn_rayleigh_le_two_conductance G hW S hS_vol.1 hS_compl)

private theorem exists_vol_median (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    (htot : 0 < vol G W Finset.univ) (f : V → ℝ) :
    ∃ m : ℝ,
      vol G W (Finset.univ.filter fun v => m < f v) ≤ vol G W Finset.univ / 2 ∧
      vol G W (Finset.univ.filter fun v => f v < m) ≤ vol G W Finset.univ / 2 := by
  classical
  have hneV : (Finset.univ : Finset V).Nonempty := by
    by_contra hempty
    rw [Finset.not_nonempty_iff_eq_empty] at hempty
    unfold vol at htot; rw [hempty, Finset.sum_empty] at htot; exact lt_irrefl 0 htot
  let vals : Finset ℝ := Finset.univ.image f
  let C : Finset ℝ := vals.filter fun c =>
    vol G W Finset.univ / 2 ≤ vol G W (Finset.univ.filter fun v => f v ≤ c)
  have hC_ne : C.Nonempty := by
    obtain ⟨v0, _, hv0⟩ := Finset.exists_mem_eq_sup' hneV f
    refine ⟨Finset.univ.sup' hneV f, Finset.mem_filter.mpr
      ⟨Finset.mem_image.mpr ⟨v0, Finset.mem_univ v0, hv0.symm⟩, ?_⟩⟩
    rw [show Finset.univ.filter (fun v => f v ≤ Finset.univ.sup' hneV f) = Finset.univ by
      ext v; simp only [Finset.mem_filter, Finset.mem_univ, true_and, iff_true]
      exact Finset.le_sup' f (Finset.mem_univ v)]
    linarith
  let m : ℝ := C.min' hC_ne
  have hm_ge : vol G W Finset.univ / 2 ≤ vol G W (Finset.univ.filter fun v => f v ≤ m) :=
    (Finset.mem_filter.mp (Finset.min'_mem C hC_ne)).2
  refine ⟨m, ?_, ?_⟩
  · rw [show (Finset.univ.filter fun v => m < f v) = (Finset.univ.filter fun v => f v ≤ m)ᶜ by
      ext v; simp [not_le]]
    linarith [vol_add_vol_compl G W (Finset.univ.filter fun v => f v ≤ m)]
  · set L : Finset V := Finset.univ.filter fun v => f v < m
    by_cases hL : L.Nonempty
    · set cprev : ℝ := L.sup' hL f
      obtain ⟨v1, hv1_mem, hv1_eq⟩ := Finset.exists_mem_eq_sup' hL f
      have hcprev_lt : cprev < m := by
        dsimp only [cprev]; rw [hv1_eq]; exact (Finset.mem_filter.mp hv1_mem).2
      have hvol_lt : vol G W (Finset.univ.filter fun v => f v ≤ cprev) < vol G W Finset.univ / 2 := by
        by_contra hge
        exact not_le_of_gt hcprev_lt <| Finset.min'_le C cprev <|
          Finset.mem_filter.mpr ⟨Finset.mem_image.mpr ⟨v1, Finset.mem_univ v1, hv1_eq.symm⟩, not_lt.mp hge⟩
      exact le_trans (vol_mono G hW fun v hv => Finset.mem_filter.mpr ⟨Finset.mem_univ v, Finset.le_sup' f hv⟩)
        hvol_lt.le
    · have hvol0 : vol G W L = 0 := by rw [Finset.not_nonempty_iff_eq_empty.mp hL]; simp [vol]
      linarith

private theorem dirichletEnergy_split_pos_neg (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    (h : V → ℝ) :
    let gp : V → ℝ := fun v => max (h v) 0
    let gm : V → ℝ := fun v => max (-h v) 0
    degNormSq G W h = degNormSq G W gp + degNormSq G W gm ∧
    dirichletEnergy G W gp + dirichletEnergy G W gm ≤ dirichletEnergy G W h := by
  intro gp gm
  constructor
  · unfold degNormSq; rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun v _ => ?_
    dsimp only [gp, gm]
    rcases le_total 0 (h v) with hv | hv
    · rw [max_eq_left hv, max_eq_right (by linarith)]; ring
    · rw [max_eq_right hv, max_eq_left (by linarith)]; ring
  · unfold dirichletEnergy; rw [← Finset.sum_add_distrib]
    refine Finset.sum_le_sum fun e _ => ?_
    have hpt : ∀ a b : ℝ, (max a 0 - max b 0) ^ 2 + (max (-a) 0 - max (-b) 0) ^ 2 ≤ (a - b) ^ 2 := by
      intro a b
      rcases le_total 0 a with ha | ha <;> rcases le_total 0 b with hb | hb
      · rw [max_eq_left ha, max_eq_left hb, max_eq_right (by linarith), max_eq_right (by linarith)]; ring_nf; exact le_rfl
      · rw [max_eq_left ha, max_eq_right hb, max_eq_right (by linarith), max_eq_left (by linarith)]; nlinarith
      · rw [max_eq_right ha, max_eq_left hb, max_eq_left (by linarith), max_eq_right (by linarith)]; nlinarith
      · rw [max_eq_right ha, max_eq_right hb, max_eq_left (by linarith), max_eq_left (by linarith)]; ring_nf; exact le_rfl
    have := mul_le_mul_of_nonneg_left (hpt (h (G.tgt e)) (h (G.src e))) (hW e)
    dsimp only [gp, gm]; linarith

private theorem coarea_cauchy_schwarz (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    {g : V → ℝ} (hg : ∀ v, 0 ≤ g v) :
    (∑ e : E, W e * |(g (G.tgt e)) ^ 2 - (g (G.src e)) ^ 2|) ^ 2 ≤
      2 * degNormSq G W g * dirichletEnergy G W g := by
  let a : E → ℝ := fun e => Real.sqrt (W e) * |g (G.tgt e) - g (G.src e)|
  let b : E → ℝ := fun e => Real.sqrt (W e) * (g (G.tgt e) + g (G.src e))
  have hprod : ∀ e : E, W e * |(g (G.tgt e)) ^ 2 - (g (G.src e)) ^ 2| = a e * b e := fun e => by
    dsimp only [a, b]
    rw [show (g (G.tgt e)) ^ 2 - (g (G.src e)) ^ 2 = (g (G.tgt e) - g (G.src e)) * (g (G.tgt e) + g (G.src e)) by ring,
      abs_mul, abs_of_nonneg (add_nonneg (hg _) (hg _))]
    conv_lhs => rw [← Real.mul_self_sqrt (hW e)]
    ring
  have ha_sq : (∑ e : E, (a e) ^ 2) = dirichletEnergy G W g :=
    Finset.sum_congr rfl fun e _ => by dsimp only [a]; rw [mul_pow, Real.sq_sqrt (hW e), sq_abs]
  have hb_sq : (∑ e : E, (b e) ^ 2) ≤ 2 * degNormSq G W g := by
    unfold degNormSq; rw [sum_deg_mul_eq_sum_edges, Finset.mul_sum]
    refine Finset.sum_le_sum fun e _ => ?_
    dsimp only [b]; rw [mul_pow, Real.sq_sqrt (hW e)]
    have := mul_le_mul_of_nonneg_left
      (show (g (G.tgt e) + g (G.src e)) ^ 2 ≤ 2 * ((g (G.src e)) ^ 2 + (g (G.tgt e)) ^ 2) by
        nlinarith [sq_nonneg (g (G.tgt e) - g (G.src e))]) (hW e)
    linarith
  simp_rw [hprod]
  calc (∑ e : E, a e * b e) ^ 2
      ≤ (∑ e : E, (a e) ^ 2) * (∑ e : E, (b e) ^ 2) := Finset.sum_mul_sq_le_sq_mul_sq _ a b
    _ = dirichletEnergy G W g * (∑ e : E, (b e) ^ 2) := by rw [ha_sq]
    _ ≤ dirichletEnergy G W g * (2 * degNormSq G W g) :=
        mul_le_mul_of_nonneg_left hb_sq (dirichletEnergy_nonneg G hW g)
    _ = 2 * degNormSq G W g * dirichletEnergy G W g := by ring

private noncomputable def thresholdSum (F : Finset V → ℝ) (q : V → ℝ) : List ℝ → ℝ
  | [] => 0
  | [_] => 0
  | t₀ :: t₁ :: rest =>
      by
        classical
        exact (t₁ - t₀) * F (Finset.univ.filter fun v => t₁ ≤ q v) + thresholdSum F q (t₁ :: rest)

private noncomputable def thresholdSumPt (x : ℝ) : List ℝ → ℝ
  | [] => 0
  | [_] => 0
  | t₀ :: t₁ :: rest =>
      (t₁ - t₀) * (if t₁ ≤ x then (1 : ℝ) else 0) + thresholdSumPt x (t₁ :: rest)

private noncomputable def thresholdSumCross (a b : ℝ) : List ℝ → ℝ
  | [] => 0
  | [_] => 0
  | t₀ :: t₁ :: rest =>
      (t₁ - t₀) * (if (t₁ ≤ a ∧ ¬ t₁ ≤ b) ∨ (t₁ ≤ b ∧ ¬ t₁ ≤ a) then (1 : ℝ) else 0) +
        thresholdSumCross a b (t₁ :: rest)

private theorem thresholdSumPt_eq_zero_of_le (x : ℝ) :
    ∀ (t₀ : ℝ) (ts : List ℝ), (t₀ :: ts).Pairwise (· < ·) → x ≤ t₀ →
      thresholdSumPt x (t₀ :: ts) = 0 := by
  intro t₀ ts
  induction ts generalizing t₀ with
  | nil => intro _ _; rfl
  | cons t₁ rest ih =>
    intro hpair hle
    have ht01 : t₀ < t₁ := (List.pairwise_cons.mp hpair).1 t₁ (by simp)
    unfold thresholdSumPt
    rw [if_neg (not_le.mpr (lt_of_le_of_lt hle ht01)), mul_zero, zero_add]
    exact ih t₁ (List.pairwise_cons.mp hpair).2 (le_trans hle ht01.le)

private theorem thresholdSumPt_eq_sub_of_mem (x : ℝ) :
    ∀ (t₀ : ℝ) (ts : List ℝ), (t₀ :: ts).Pairwise (· < ·) → x ∈ t₀ :: ts →
      thresholdSumPt x (t₀ :: ts) = x - t₀ := by
  intro t₀ ts
  induction ts generalizing t₀ with
  | nil => intro _ hmem; rw [List.mem_singleton.mp hmem]; simp [thresholdSumPt]
  | cons t₁ rest ih =>
    intro hpair hmem
    have ht01 : t₀ < t₁ := (List.pairwise_cons.mp hpair).1 t₁ (by simp)
    have hrest := (List.pairwise_cons.mp hpair).2
    rcases List.mem_cons.mp hmem with rfl | hmem_tail
    · unfold thresholdSumPt
      rw [if_neg (not_le.mpr ht01), mul_zero, zero_add, thresholdSumPt_eq_zero_of_le x t₁ rest hrest ht01.le]; ring
    · have ht1_le : t₁ ≤ x := by
        rcases List.mem_cons.mp hmem_tail with rfl | hrest_mem
        · exact le_rfl
        · exact ((List.pairwise_cons.mp hrest).1 x hrest_mem).le
      unfold thresholdSumPt; rw [if_pos ht1_le, mul_one, ih t₁ hrest hmem_tail]; ring

private theorem thresholdSumCross_eq_sub_of_le {a b : ℝ} (hab : a ≤ b) :
    ∀ ts : List ℝ, thresholdSumCross a b ts = thresholdSumPt b ts - thresholdSumPt a ts
  | [] => by simp [thresholdSumCross, thresholdSumPt]
  | [_] => by simp [thresholdSumCross, thresholdSumPt]
  | t₀ :: t₁ :: rest => by
    unfold thresholdSumCross thresholdSumPt
    rw [thresholdSumCross_eq_sub_of_le hab (t₁ :: rest)]
    by_cases ha : t₁ ≤ a
    · simp [ha, le_trans ha hab]
    · by_cases hb : t₁ ≤ b
      · simp [ha, hb]; ring
      · simp [ha, hb]

private theorem thresholdSumCross_comm (a b : ℝ) :
    ∀ ts : List ℝ, thresholdSumCross a b ts = thresholdSumCross b a ts
  | [] => rfl
  | [_] => rfl
  | t₀ :: t₁ :: rest => by
    unfold thresholdSumCross; rw [thresholdSumCross_comm a b (t₁ :: rest)]
    have hiff : ((t₁ ≤ a ∧ ¬ t₁ ≤ b) ∨ (t₁ ≤ b ∧ ¬ t₁ ≤ a)) ↔
        ((t₁ ≤ b ∧ ¬ t₁ ≤ a) ∨ (t₁ ≤ a ∧ ¬ t₁ ≤ b)) := by tauto
    simp only [hiff]

private theorem thresholdSumCross_eq_abs_sub {a b : ℝ} {t₀ : ℝ} {ts : List ℝ}
    (hpair : (t₀ :: ts).Pairwise (· < ·)) (ha : a ∈ t₀ :: ts) (hb : b ∈ t₀ :: ts) :
    thresholdSumCross a b (t₀ :: ts) = |b - a| := by
  rcases le_total a b with hab | hba
  · rw [thresholdSumCross_eq_sub_of_le hab, thresholdSumPt_eq_sub_of_mem b t₀ ts hpair hb,
      thresholdSumPt_eq_sub_of_mem a t₀ ts hpair ha, abs_of_nonneg (sub_nonneg.mpr hab)]; ring
  · rw [thresholdSumCross_comm, thresholdSumCross_eq_sub_of_le hba,
      thresholdSumPt_eq_sub_of_mem a t₀ ts hpair ha, thresholdSumPt_eq_sub_of_mem b t₀ ts hpair hb,
      abs_of_nonpos (sub_nonpos.mpr hba)]; ring

private theorem thresholdSum_vol_eq (G : DirGraph V E) (W : E → ℝ) (q : V → ℝ) :
    ∀ ts : List ℝ, thresholdSum (vol G W) q ts = ∑ v : V, deg G W v * thresholdSumPt (q v) ts
  | [] => by simp [thresholdSum, thresholdSumPt]
  | [_] => by simp [thresholdSum, thresholdSumPt]
  | t₀ :: t₁ :: rest => by
    unfold thresholdSum; rw [thresholdSum_vol_eq G W q (t₁ :: rest)]
    simp only [thresholdSumPt, mul_add, Finset.sum_add_distrib]
    congr 1; unfold vol; rw [Finset.mul_sum, Finset.sum_filter]
    exact Finset.sum_congr rfl fun v _ => by
      by_cases hv : t₁ ≤ q v
      · simp [hv]; ring
      · simp [hv]

private theorem thresholdSum_cut_eq (G : DirGraph V E) (W : E → ℝ) (q : V → ℝ) :
    ∀ ts : List ℝ, thresholdSum (cut G W) q ts =
      ∑ e : E, W e * thresholdSumCross (q (G.src e)) (q (G.tgt e)) ts
  | [] => by simp [thresholdSum, thresholdSumCross]
  | [_] => by simp [thresholdSum, thresholdSumCross]
  | t₀ :: t₁ :: rest => by
    unfold thresholdSum; rw [thresholdSum_cut_eq G W q (t₁ :: rest)]
    simp only [thresholdSumCross, mul_add, Finset.sum_add_distrib]
    congr 1; unfold cut; rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun e _ => ?_
    have hiff : ((G.src e ∈ Finset.univ.filter (fun v => t₁ ≤ q v) ∧ G.tgt e ∉ Finset.univ.filter (fun v => t₁ ≤ q v)) ∨
        (G.tgt e ∈ Finset.univ.filter (fun v => t₁ ≤ q v) ∧ G.src e ∉ Finset.univ.filter (fun v => t₁ ≤ q v))) ↔
      ((t₁ ≤ q (G.src e) ∧ ¬ t₁ ≤ q (G.tgt e)) ∨ (t₁ ≤ q (G.tgt e) ∧ ¬ t₁ ≤ q (G.src e))) := by simp
    simp only [hiff]; split_ifs <;> ring

private theorem thresholdSum_le_of_pointwise (G : DirGraph V E) (W : E → ℝ) (q : V → ℝ) (hG : ℝ) :
    ∀ ts : List ℝ, ts.Pairwise (· < ·) →
      (∀ t ∈ ts.tail, hG * vol G W (Finset.univ.filter fun v => t ≤ q v) ≤
        cut G W (Finset.univ.filter fun v => t ≤ q v)) →
      hG * thresholdSum (vol G W) q ts ≤ thresholdSum (cut G W) q ts
  | [], _, _ => by simp [thresholdSum]
  | [_], _, _ => by simp [thresholdSum]
  | t₀ :: t₁ :: rest, hpair, hstep => by
    have ht01 : t₀ < t₁ := (List.pairwise_cons.mp hpair).1 t₁ (by simp)
    have ih := thresholdSum_le_of_pointwise G W q hG (t₁ :: rest) (List.pairwise_cons.mp hpair).2
      (fun t ht => hstep t (List.mem_cons_of_mem t₁ ht))
    have hmul := mul_le_mul_of_nonneg_left (hstep t₁ (by simp)) (sub_pos.mpr ht01).le
    unfold thresholdSum; rw [mul_add]; linarith

private theorem pairwise_lt_of_le_and_nodup :
    ∀ l : List ℝ, l.Pairwise (· ≤ ·) → l.Nodup → l.Pairwise (· < ·)
  | [], _, _ => List.Pairwise.nil
  | a :: rest, hle, hnd => by
    rw [List.pairwise_cons] at hle ⊢; rw [List.nodup_cons] at hnd
    exact ⟨fun b hb => lt_of_le_of_ne (hle.1 b hb) (fun heq => hnd.1 (heq ▸ hb)),
      pairwise_lt_of_le_and_nodup rest hle.2 hnd.2⟩

private theorem cheeger_lower_bound_nonneg_half_vol (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    {hG : ℝ} (hh : 0 ≤ hG)
    (hcond : ∀ S : Finset V, 0 < vol G W S → vol G W S ≤ vol G W Finset.univ / 2 →
      hG * vol G W S ≤ cut G W S)
    {g : V → ℝ} (hg : ∀ v, 0 ≤ g v)
    (hhalf : vol G W (Finset.univ.filter fun v => 0 < g v) ≤ vol G W Finset.univ / 2) :
    hG * degNormSq G W g ≤ ∑ e : E, W e * |(g (G.tgt e)) ^ 2 - (g (G.src e)) ^ 2| ∧
    (hG ^ 2 / 2) * degNormSq G W g ≤ dirichletEnergy G W g := by
  classical
  let q : V → ℝ := fun v => (g v) ^ 2
  let vals : Finset ℝ := insert 0 (Finset.univ.image q)
  let ts : List ℝ := vals.sort (· ≤ ·)
  have hts_lt : ts.Pairwise (· < ·) :=
    pairwise_lt_of_le_and_nodup ts (Finset.pairwise_sort vals (· ≤ ·)) (Finset.sort_nodup vals (· ≤ ·))
  have h0_mem : (0 : ℝ) ∈ ts := by rw [Finset.mem_sort]; exact Finset.mem_insert_self 0 _
  cases hts_eq : ts with
  | nil => rw [hts_eq] at h0_mem; exact False.elim (List.not_mem_nil h0_mem)
  | cons t₀ rest =>
    rw [hts_eq] at hts_lt h0_mem
    have ht0_zero : t₀ = 0 := by
      have ht0_mem : t₀ ∈ vals := by
        rw [← Finset.mem_sort (r := (· ≤ ·))]; change t₀ ∈ ts; rw [hts_eq]; exact List.mem_cons_self
      have ht0_nn : 0 ≤ t₀ := by
        rcases Finset.mem_insert.mp ht0_mem with rfl | himg
        · exact le_rfl
        · obtain ⟨v, _, rfl⟩ := Finset.mem_image.mp himg; exact sq_nonneg (g v)
      rcases List.mem_cons.mp h0_mem with h0 | h0_rest
      · exact h0.symm
      · linarith [(List.pairwise_cons.mp hts_lt).1 0 h0_rest]
    subst ht0_zero
    have hq_mem : ∀ v : V, q v ∈ (0 : ℝ) :: rest := fun v => by
      rw [← hts_eq, Finset.mem_sort]
      exact Finset.mem_insert_of_mem (Finset.mem_image_of_mem q (Finset.mem_univ v))
    have hvol_id : thresholdSum (vol G W) q ((0 : ℝ) :: rest) = degNormSq G W g := by
      rw [thresholdSum_vol_eq]; unfold degNormSq
      exact Finset.sum_congr rfl fun v _ => by rw [thresholdSumPt_eq_sub_of_mem (q v) 0 rest hts_lt (hq_mem v), sub_zero]
    have hcut_id : thresholdSum (cut G W) q ((0 : ℝ) :: rest) =
        ∑ e : E, W e * |(g (G.tgt e)) ^ 2 - (g (G.src e)) ^ 2| := by
      rw [thresholdSum_cut_eq]
      exact Finset.sum_congr rfl fun e _ => by rw [thresholdSumCross_eq_abs_sub hts_lt (hq_mem (G.src e)) (hq_mem (G.tgt e))]
    have hstep : ∀ t ∈ ((0 : ℝ) :: rest).tail,
        hG * vol G W (Finset.univ.filter fun v => t ≤ q v) ≤ cut G W (Finset.univ.filter fun v => t ≤ q v) := by
      intro t ht
      have ht_pos : 0 < t := (List.pairwise_cons.mp hts_lt).1 t ht
      let St : Finset V := Finset.univ.filter fun v => t ≤ q v
      have hSt_half : vol G W St ≤ vol G W Finset.univ / 2 := le_trans (vol_mono G hW fun v hv => by
        have hqv : t ≤ (g v) ^ 2 := (Finset.mem_filter.mp hv).2
        refine Finset.mem_filter.mpr ⟨Finset.mem_univ v, ?_⟩
        rcases eq_or_lt_of_le (hg v) with h0 | hpos
        · rw [← h0, zero_pow two_ne_zero] at hqv; linarith
        · exact hpos) hhalf
      rcases eq_or_lt_of_le (vol_nonneg G hW St) with hvol0 | hvol_pos
      · rw [← hvol0, mul_zero]; exact cut_nonneg G hW St
      · exact hcond St hvol_pos hSt_half
    have hcoarea : hG * degNormSq G W g ≤ ∑ e : E, W e * |(g (G.tgt e)) ^ 2 - (g (G.src e)) ^ 2| := by
      rw [← hvol_id, ← hcut_id]
      exact thresholdSum_le_of_pointwise G W q hG ((0 : ℝ) :: rest) hts_lt hstep
    refine ⟨hcoarea, ?_⟩
    have hnorm_nn := degNormSq_nonneg G hW g
    have hsq_le : (hG * degNormSq G W g) ^ 2 ≤ 2 * degNormSq G W g * dirichletEnergy G W g :=
      le_trans (pow_le_pow_left₀ (mul_nonneg hh hnorm_nn) hcoarea 2) (coarea_cauchy_schwarz G hW hg)
    rcases eq_or_lt_of_le hnorm_nn with h0 | hpos
    · rw [← h0, mul_zero]; exact dirichletEnergy_nonneg G hW g
    · exact le_of_mul_le_mul_right (by nlinarith) (by linarith : 0 < 2 * degNormSq G W g)

private theorem cheeger_lower_bound (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    {hG : ℝ} (hh : 0 ≤ hG)
    (hcond : ∀ S : Finset V, 0 < vol G W S → vol G W S ≤ vol G W Finset.univ / 2 →
      hG * vol G W S ≤ cut G W S)
    (f : V → ℝ) (hortho : degInner G W f (fun _ => 1) = 0) :
    (hG ^ 2 / 2) * degNormSq G W f ≤ dirichletEnergy G W f := by
  rcases eq_or_lt_of_le (vol_nonneg G hW Finset.univ) with hvol0 | hvol_pos
  · have hdeg0 := (Finset.sum_eq_zero_iff_of_nonneg (fun v _ => deg_nonneg G hW v)).mp hvol0.symm
    rw [show degNormSq G W f = 0 from Finset.sum_eq_zero fun v hv => by rw [hdeg0 v hv, zero_mul], mul_zero]
    exact dirichletEnergy_nonneg G hW f
  · obtain ⟨m, hpos_half, hneg_half⟩ := exists_vol_median G hW hvol_pos f
    let h : V → ℝ := fun v => f v - m
    let gp : V → ℝ := fun v => max (h v) 0
    let gm : V → ℝ := fun v => max (-h v) 0
    have hdir_shift : dirichletEnergy G W h = dirichletEnergy G W f :=
      Finset.sum_congr rfl fun e _ => by dsimp only [h]; ring
    have hnorm_shift : degNormSq G W f ≤ degNormSq G W h := by
      have hexp : degNormSq G W h =
          degNormSq G W f - 2 * m * degInner G W f (fun _ => 1) + m ^ 2 * vol G W Finset.univ := by
        unfold degNormSq degInner vol
        rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
        exact Finset.sum_congr rfl fun v _ => by dsimp only [h]; ring
      rw [hexp, hortho, mul_zero, sub_zero]; nlinarith [sq_nonneg m]
    have hsplit := dirichletEnergy_split_pos_neg G hW h
    have hgp_supp : (Finset.univ.filter fun v => 0 < gp v) = Finset.univ.filter fun v => m < f v := by
      ext v; simp [gp, h]
    have hgm_supp : (Finset.univ.filter fun v => 0 < gm v) = Finset.univ.filter fun v => f v < m := by
      ext v; simp [gm, h]
    have hgp_b := (cheeger_lower_bound_nonneg_half_vol G hW hh hcond (fun v => le_max_right _ 0) (by rwa [hgp_supp])).2
    have hgm_b := (cheeger_lower_bound_nonneg_half_vol G hW hh hcond (fun v => le_max_right _ 0) (by rwa [hgm_supp])).2
    calc (hG ^ 2 / 2) * degNormSq G W f
        ≤ (hG ^ 2 / 2) * degNormSq G W h := mul_le_mul_of_nonneg_left hnorm_shift (by positivity)
      _ = (hG ^ 2 / 2) * degNormSq G W gp + (hG ^ 2 / 2) * degNormSq G W gm := by rw [hsplit.1]; ring
      _ ≤ dirichletEnergy G W gp + dirichletEnergy G W gm := add_le_add hgp_b hgm_b
      _ ≤ dirichletEnergy G W h := hsplit.2
      _ = dirichletEnergy G W f := hdir_shift

/-- **Hard Half of Discrete Cheeger (`h_G² / 2 ≤ R(f)` for `f ⊥_deg 1`):** -/
theorem cheeger_lower_bound_rayleigh (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    (hne : (nontrivialCuts G W).Nonempty)
    {f : V → ℝ} (hortho : degInner G W f (fun _ => 1) = 0)
    (hpos : 0 < degNormSq G W f) :
    (cheegerConst G W hne) ^ 2 / 2 ≤ rayleigh G W f := by
  unfold rayleigh; rw [le_div_iff₀ hpos]
  refine cheeger_lower_bound G hW (cheegerConst_nonneg G hW hne) (fun S hS1 hS2 => ?_) f hortho
  have hcheeg := cheegerConst_le_conductance G W hne hS1 (by linarith)
  unfold conductance at hcheeg
  rwa [min_eq_left (by linarith [vol_add_vol_compl G W S]), le_div_iff₀ hS1] at hcheeg

end WeightedGraphCheegerCore

section CyclotomicSchreierRamanujanCheeger

/-- Standard `L²(ZMod N)` Hermitian inner product `⟨f, g⟩ = ∑ x, f x * star (g x)`. -/
def cycInner {N : ℕ} [NeZero N] (f g : ZMod N → ℂ) : ℂ :=
  ∑ x : ZMod N, f x * star (g x)

/-- Squared `L²(ZMod N)` norm `‖f‖₂² = ∑ x, ‖f x‖²`. -/
noncomputable def cycNormSq {N : ℕ} [NeZero N] (f : ZMod N → ℂ) : ℝ :=
  ∑ x : ZMod N, ‖f x‖ ^ 2

/-- Finite-level cyclotomic Frobenius `φ_u` on `L²(ZMod N)`: `(φ_u f)(x) = f(u⁻¹ x)`. -/
def cycFrob {N : ℕ} (u : (ZMod N)ˣ) (f : ZMod N → ℂ) : ZMod N → ℂ :=
  fun x => f (((u⁻¹ : (ZMod N)ˣ) : ZMod N) * x)

/-- Finite-level cyclotomic Verschiebung `U_u` on `L²(ZMod N)`: `(U_u f)(x) = f(u x)`. -/
def cycVerschiebung {N : ℕ} (u : (ZMod N)ˣ) (f : ZMod N → ℂ) : ZMod N → ℂ :=
  fun x => f ((u : ZMod N) * x)

/-- Finite-level weight-1 cyclotomic Hecke operator `T_u^{(1)} = U_u + φ_u` on `L²(ZMod N)`. -/
def cycHecke {N : ℕ} (u : (ZMod N)ˣ) (f : ZMod N → ℂ) : ZMod N → ℂ :=
  fun x => cycVerschiebung u f x + cycFrob u f x

/-- Bijection `x ↦ u * x` on `ZMod N` induced by any unit `u : (ZMod N)ˣ`. -/
def unitMulEquiv {N : ℕ} (u : (ZMod N)ˣ) : ZMod N ≃ ZMod N where
  toFun x := (u : ZMod N) * x
  invFun x := ((u⁻¹ : (ZMod N)ˣ) : ZMod N) * x
  left_inv x := by
    dsimp only
    rw [← mul_assoc]
    have h : (((u⁻¹ : (ZMod N)ˣ) : ZMod N) * (u : ZMod N)) = 1 := by exact_mod_cast u.inv_mul
    rw [h, one_mul]
  right_inv x := by
    dsimp only
    rw [← mul_assoc]
    have h : ((u : ZMod N) * ((u⁻¹ : (ZMod N)ˣ) : ZMod N)) = 1 := by exact_mod_cast u.mul_inv
    rw [h, one_mul]

/-- **Universal Weighted-Graph Laplacian–Adjacency Identity:**
For every finite weighted directed graph `G : DirGraph V E`,
`dirichletEnergy G W f = degNormSq G W f - 2 ∑_e W_e f(src e) f(tgt e)`. -/
theorem dirichletEnergy_eq_degNormSq_sub_two_adj {V E : Type*} [Fintype V] [DecidableEq V] [Fintype E]
    (G : DirGraph V E) (W : E → ℝ) (f : V → ℝ) :
    dirichletEnergy G W f =
      degNormSq G W f - 2 * ∑ e : E, W e * f (G.src e) * f (G.tgt e) := by
  unfold dirichletEnergy degNormSq
  rw [sum_deg_mul_eq_sum_edges G W (fun v => (f v) ^ 2)]
  rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun e _ => ?_
  ring

/-- **Ramanujan/Hecke Spectral Gap ⟹ Cheeger Conductance:**
If a weighted graph obeys the nontrivial adjacency bound
`2 ∑_e W_e f(src e) f(tgt e) ≤ μ * degNormSq G W f` for all `f ⊥_deg 1`, then
`(1 - μ) / 2 ≤ cheegerConst G W hne`. -/
theorem spectral_gap_implies_cheeger_conductance {V E : Type*} [Fintype V] [DecidableEq V] [Fintype E]
    (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    (hne : (nontrivialCuts G W).Nonempty) {μ : ℝ}
    (hspec : ∀ f : V → ℝ, degInner G W f (fun _ => 1) = 0 →
      2 * ∑ e : E, W e * f (G.src e) * f (G.tgt e) ≤ μ * degNormSq G W f) :
    (1 - μ) / 2 ≤ cheegerConst G W hne := by
  have hcheeg : (1 - μ) ≤ 2 * cheegerConst G W hne := by
    refine cheeger_upper_bound G hW hne (lam2 := 1 - μ) fun f hortho => ?_
    rw [dirichletEnergy_eq_degNormSq_sub_two_adj G W f]
    linarith [hspec f hortho]
  linarith

/-- **Cheeger Conductance ⟹ Hecke/Adjacency Spectral Ceiling:**
Conversely, for every `f ⊥_deg 1` with `degNormSq G W f > 0`,
`2 ∑_e W_e f(src e) f(tgt e) ≤ (1 - (cheegerConst G W hne)² / 2) * degNormSq G W f`. -/
theorem cheeger_conductance_implies_spectral_bound {V E : Type*} [Fintype V] [DecidableEq V] [Fintype E]
    (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    (hne : (nontrivialCuts G W).Nonempty)
    {f : V → ℝ} (hortho : degInner G W f (fun _ => 1) = 0)
    (hpos : 0 < degNormSq G W f) :
    2 * ∑ e : E, W e * f (G.src e) * f (G.tgt e) ≤
      (1 - (cheegerConst G W hne) ^ 2 / 2) * degNormSq G W f := by
  have hray := cheeger_lower_bound_rayleigh G hW hne hortho hpos
  unfold rayleigh at hray
  have hdir : (cheegerConst G W hne) ^ 2 / 2 * degNormSq G W f ≤ dirichletEnergy G W f :=
    (le_div_iff₀ hpos).mp hray
  rw [dirichletEnergy_eq_degNormSq_sub_two_adj G W f] at hdir
  linarith

/-- The 2-regular cyclotomic Schreier graph on `ZMod N` generated by a unit `u : (ZMod N)ˣ`:
each edge `e : ZMod N` connects `e` to `u * e`. -/
def cyclotomicSchreierGraph (N : ℕ) (u : (ZMod N)ˣ) : DirGraph (ZMod N) (ZMod N) where
  src e := e
  tgt e := (u : ZMod N) * e

/-- Every vertex of `cyclotomicSchreierGraph N u` has exact unweighted degree `2`. -/
theorem cyclotomicSchreierGraph_deg (N : ℕ) [NeZero N] (u : (ZMod N)ˣ) (x : ZMod N) :
    deg (cyclotomicSchreierGraph N u) (fun _ => 1) x = 2 := by
  unfold deg cyclotomicSchreierGraph
  dsimp only
  rw [Finset.sum_add_distrib]
  have h1 : (∑ e : ZMod N, if e = x then (1 : ℝ) else 0) = 1 := by simp
  have h2 : (∑ e : ZMod N, if (u : ZMod N) * e = x then (1 : ℝ) else 0) = 1 := by
    have hbij :
        (∑ e : ZMod N, if (u : ZMod N) * e = x then (1 : ℝ) else 0) =
          (∑ y : ZMod N, if y = x then (1 : ℝ) else 0) :=
      Fintype.sum_equiv (unitMulEquiv u) _ _ fun e => rfl
    rw [hbij]; simp
  rw [h1, h2]; norm_num

/-- **Exact Cyclotomic Hecke–Schreier Dirichlet Energy Identity:**
For every `N ≥ 1`, unit `u : (ZMod N)ˣ`, and real observable `f : ZMod N → ℝ`,
the graph Dirichlet energy on `cyclotomicSchreierGraph N u` equals
`2 ‖f‖₂² - Re ⟨T_u^{(1)} f, f⟩`. -/
theorem cyclotomic_schreier_dirichlet_eq_hecke (N : ℕ) [NeZero N] (u : (ZMod N)ˣ)
    (f : ZMod N → ℝ) :
    dirichletEnergy (cyclotomicSchreierGraph N u) (fun _ => 1) f =
      2 * cycNormSq (fun x => (f x : ℂ)) -
        (cycInner (cycHecke u (fun x => (f x : ℂ))) (fun x => (f x : ℂ))).re := by
  rw [dirichletEnergy_eq_degNormSq_sub_two_adj]
  have hnorm : degNormSq (cyclotomicSchreierGraph N u) (fun _ => 1) f =
      2 * cycNormSq (fun x => (f x : ℂ)) := by
    unfold degNormSq cycNormSq
    simp_rw [cyclotomicSchreierGraph_deg N u, Complex.norm_real, Real.norm_eq_abs, sq_abs]
    rw [Finset.mul_sum]
  have hadj : 2 * (∑ e : ZMod N, (1 : ℝ) * f ((cyclotomicSchreierGraph N u).src e) *
        f ((cyclotomicSchreierGraph N u).tgt e)) =
      (cycInner (cycHecke u (fun x => (f x : ℂ))) (fun x => (f x : ℂ))).re := by
    unfold cycInner cycHecke cycVerschiebung cycFrob cyclotomicSchreierGraph
    dsimp only
    rw [Complex.re_sum]
    have hterm : ∀ x : ZMod N,
        ((((f ((u : ZMod N) * x) : ℂ) + (f (((u⁻¹ : (ZMod N)ˣ) : ZMod N) * x) : ℂ)) *
          star (f x : ℂ))).re =
        f ((u : ZMod N) * x) * f x + f (((u⁻¹ : (ZMod N)ˣ) : ZMod N) * x) * f x := by
      intro x
      rw [Complex.star_def, Complex.conj_ofReal, ← Complex.ofReal_add, ← Complex.ofReal_mul,
          Complex.ofReal_re, add_mul]
    simp_rw [hterm]
    rw [Finset.sum_add_distrib]
    have hshift :
        (∑ x : ZMod N, f (((u⁻¹ : (ZMod N)ˣ) : ZMod N) * x) * f x) =
          (∑ e : ZMod N, f e * f ((u : ZMod N) * e)) := by
      refine Fintype.sum_equiv (unitMulEquiv u⁻¹) _ _ fun x => ?_
      change f (((u⁻¹ : (ZMod N)ˣ) : ZMod N) * x) * f x =
        f (((u⁻¹ : (ZMod N)ˣ) : ZMod N) * x) * f ((u : ZMod N) * (((u⁻¹ : (ZMod N)ˣ) : ZMod N) * x))
      rw [← mul_assoc]
      have h1 : ((u : ZMod N) * ((u⁻¹ : (ZMod N)ˣ) : ZMod N)) = 1 := by exact_mod_cast u.mul_inv
      rw [h1, one_mul]
    rw [hshift]
    have hcomm : (∑ x : ZMod N, f ((u : ZMod N) * x) * f x) =
        (∑ e : ZMod N, f e * f ((u : ZMod N) * e)) :=
      Finset.sum_congr rfl fun _ _ => mul_comm _ _
    rw [hcomm]
    simp only [one_mul]
    ring
  rw [hnorm, hadj]

end CyclotomicSchreierRamanujanCheeger

end StandaloneProofs.NumberTheory.EffectiveSubspaceAbcAndTropicalHeightEquivalence
