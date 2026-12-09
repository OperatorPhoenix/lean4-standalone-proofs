import Mathlib

/-!
# Weight-`k` Petersson–Habiro Adjointness, Bost–Connes / Deninger Ladder Algebra, Mellin–Petersson Flow, Behrend Zero-Carry Spheres, and Iterated Theta-Lift Amplification

This standalone Lean 4 file formalizes four closely connected operator-algebraic, analytic,
combinatorial, and lattice-geometric structures:

1. **Part I — Weight-`k` Petersson–Habiro Hilbert Space `ℋ_k`, Exact Adjointness, Deligne–Ramanujan Operator Bounds & Critical-Circle Root Locking:**
   - Formal Fourier-weighted inner product `⟨f, g⟩_k := ∑_{n ≥ 1} (f_n g_n) / n^{k - 1}` on `ℤ[q]`.
   - Exact Frobenius inner-product scaling `⟨φ_p f, φ_p g⟩_k = p^{-(k - 1)} ⟨f, g⟩_k`
     (`qFrob_peterssonInner_scaling`), exact Hilbert-space adjointness
     `⟨U_p f, g⟩_k = ⟨f, p^{k - 1} φ_p g⟩_k` (`qVerschiebung_petersson_adjoint`), and orthogonal
     projection `P_p = φ_p ∘ U_p` (`qFrob_comp_qVerschiebung_proj`).
   - Exact self-adjointness of `T_p^{(k)} = U_p + p^{k - 1} φ_p` (`qPrimeHecke_petersson_selfAdjoint`),
     sum-of-squares Rayleigh identity (`qPrimeHecke_ramanujan_rayleigh_sos`), strict Rayleigh bound
     for non-constant polynomials (`qPrimeHecke_ramanujan_rayleigh_strict`), `σ`-shifted
     Rankin–Selberg operator norm bound (`qPrimeHecke_sigma_operator_bound`), and critical-circle
     root locking `‖z‖² = q⁻¹` for `1 - λ z + q z² = 0` under `|λ| ≤ 2 √q`
     (`ramanujan_euler_factor_critical_circle`).

2. **Part II — Full `L²(S¹)` Gram-Matrix Frobenius Invariance & Bost–Grayson Harder–Narasimhan Slope Calculus:**
   - Exact Parseval inner-product and `r × r` Gram-matrix invariance under every Habiro Frobenius
     `φ_m` (`qFrob_l2Inner_isometry`, `qFrob_preserves_habiroGramMatrix`).
   - Unified Bost–Grayson Harder–Narasimhan slope additivity, morphism slope bound, filtration
     degree bound, and shtuka modification slope floor (`bost_hn_exact_seq_additivity`,
     `bost_hn_morphism_slope_bound`, `bost_hn_filtration_degree_bound`,
     `metrized_habiro_shtuka_modification_slope_floor`).

3. **Part III — Weight-2 Harmonic Height, Bost–Connes / Deninger Ladder Algebra & Commuting Euler-Sieve Projection:**
   - Weight-2 Petersson norm `‖q[m]_q‖_2² = H_m`, harmonic-log sandwich
     `log(m + 1) ≤ H_m ≤ 1 + log m`, exact inner product `⟨T_p^{(2)}(q[m]_q), q[m]_q⟩_2 = 2 H_{⌊m/p⌋}`,
     and two-sided prime-log defect sandwich (`qPrimeHecke_weightTwo_qInt_defect_log_sandwich`).
   - Exact Bost–Connes ladder relations `[D_log, φ_m] = +(log m) φ_m`, `[D_log, U_m] = -(log m) U_m`,
     `[D_log, [D_log, T_p^{(k)}]] = (log p)² T_p^{(k)}`, and exact weight-`k` unitary intertwining
     `e^{-((k-1)/2) D_log} ∘ T_p^{(k)} ∘ e^{+((k-1)/2) D_log} = √(p^{k-1}) · T_p^{(1)}`
     (`deningerExpFlow_intertwines_weight_k_hecke`).
   - Commuting Euler-sieve projection `Π_S` with idempotence, commutativity, single-prime
     factorization, weighted Pythagorean decomposition (`sieveProj_pythagorean`), and prime-set
     Möbius inclusion–exclusion (`sieveProj_inclusion_exclusion_finset`).

4. **Part IV — Continuous Mellin–Petersson Flow, Truncated Eigenform Telescoping, Behrend Zero-Carry Spheres & Iterated Theta-Lift Zero-Forcing Wall:**
   - Continuous multiplicative flow `(Φ_λ E)(t) = E(λ t)` on `deningerWave f`, integer sampling
     recovery of `φ_m`, and exact Mellin–Petersson Parseval identity
     `(Γ(s))⁻¹ ∫_0^∞ deningerWave(f, t) t^{s - 1} dt = ‖f‖_{k, σ}²`
     (`deningerWave_mellin_eq_peterssonNormSqShift`).
   - Single-`p`-ray Hecke telescoping (`hecke_single_ray_telescoping`) and sub-exponential
     energy Ramanujan characterization (`hecke_single_ray_subexp_implies_ramanujan`).
   - Behrend 3-AP-free zero-carry digit spheres and pigeonhole density lower bound
     (`behrend_sphere_zero_carry_ap3_free`, `behrend_sphere_pigeonhole_card`).
   - Iterated integer-matrix theta-lift linear `p^{∑ e_j}` divisibility, Frobenius submultiplicativity,
     two-step Gram-trace identity, `GL_r` gauge invariance, and zero-forcing wall
     (`iterated_lift_frobenius_submul`, `iterated_lift_zero_forcing_wall`).

## Prior Art & Attribution
- **Hecke Operators, Petersson Structure & Ramanujan–Sato–Tate Context:** E. Hecke (1937),
  *Über Modulfunktionen und die Dirichletschen Reihen mit Eulerscher Produktentwicklung*,
  Math. Ann. 114, 1–28 & 316–351; H. Petersson (1939); R. A. Rankin (1939) and A. Selberg (1940);
  P. Deligne (1974), *La conjecture de Weil : I*, Publ. Math. IHÉS 43, 273–307; T. Barnet-Lamb,
  D. Geraghty, M. Harris & R. Taylor (2011), *A family of Calabi–Yau varieties and potential
  automorphy II*, Publ. RIMS 47(1), 29–98. Provenance: **Mechanization of Known Theorem** for
  the classical algebraic identities and critical-circle root locking; **Exact Sharpening /
  Boundary Counterexample** (**No Prior Art Found** under query
  `"Habiro" "Hecke" "Petersson" OR "q-Frobenius Wronskian" OR "Habiro shtuka"`) for the formal
  `ℤ[q]` Petersson–Habiro Hilbert-space adjointness and strict polynomial Rayleigh bound.
- **Habiro Ring, Bost–Grayson Slopes, Bost–Connes Algebra & Deninger Flows:** K. Habiro (2004),
  *Cyclotomic completions of polynomial rings*, Publ. RIMS 40(4), 1127–1146; P. Scholze (2017),
  *Canonical `q`-deformations in arithmetic geometry*, Ann. Fac. Sci. Toulouse 26(5), 1163–1192;
  D. R. Grayson (1984), *Reduction theory using semistability*, Comment. Math. Helv. 59, 600–634;
  J.-B. Bost (2001, *Publ. Math. IHÉS* 93; 2020, *Prog. Math.* 334, Birkhäuser);
  J.-B. Bost & A. Connes (1995), *Hecke algebras, type III factors and phase transitions with
  spontaneous symmetry breaking in number theory*, Selecta Math. 1(3), 411–457; C. Deninger (1998),
  *Some analogies between number theory and dynamical systems on foliated spaces*, Proc. ICM
  Berlin 1998, Vol. I, 163–186. Provenance: **Mechanization of Known Theorem** (with exact
  weight-`k` unitary intertwining, weight-2 prime-log defect sandwich, and truncated eigenform
  telescoping as **Conditional Reduction / Cross-Domain Bridge**).
- **Additive Combinatorics & Iterated Matrix Lifts:** F. A. Behrend (1946), *On sets of integers
  which contain no three terms in arithmetical progression*, PNAS 32(12), 331–332. Provenance:
  **Mechanization of Known Theorem** (Behrend's 3-AP-free sphere construction) and **Exact
  Sharpening / Boundary Counterexample** (iterated Frobenius-norm zero-forcing wall).

## Scope & Non-Claims
- **Formal Hilbert Space vs. Classical Cusp Forms:** The inner product
  `⟨f, g⟩_k := ∑_{n ≥ 1} f_n g_n / n^{k - 1}` is the **formal Fourier-weighted Hilbert space** on
  polynomials `ℤ[q]`, **NOT** the hyperbolic Petersson integral
  `∬_{Γ_0(N)\ℍ} f(z) conj(g(z)) y^{k-2} dx dy` on cusp forms `S_k(Γ_0(N))`. Proving
  `‖T_p^{(k)}‖_op ≤ 2 √(p^{k - 1})` on `ℋ_k` does **not** reprove Deligne's Ramanujan–Petersson
  theorem for classical modular cusp forms (whose infinite `q`-expansions have divergent
  `∑ |a_n|² / n^{k - 1}`).
- The single-ray Ramanujan theorem (`hecke_single_ray_subexp_implies_ramanujan`) takes
  sub-exponential energy-ratio growth explicitly as a hypothesis.
- This file does **not** prove the Riemann Hypothesis, ERH, the `abc` conjecture over `ℚ`, or
  new asymptotic bounds for Roth's theorem on 3-term arithmetic progressions.
-/

set_option autoImplicit false

namespace StandaloneProofs.NumberTheory.PeterssonHabiroAdjointnessAndBostConnesLadder

open scoped BigOperators Matrix Polynomial
open Finset Polynomial MeasureTheory Set Matrix

/-! ## Preliminaries: Habiro Polynomial Operators (`qInt`, `qFrob`, `qVerschiebung`, `qPrimeHecke`) & Frobenius Gram -/

section Preliminaries

/-- Concrete `q`-integer `[n]_q = ∑ k < n, X^k ∈ ℤ[X]`. -/
noncomputable def qInt (n : ℕ) : ℤ[X] :=
  ∑ k ∈ Finset.range n, (X : ℤ[X]) ^ k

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

/-- Exact coefficient formula for `qFrob m f` (`m ≥ 1`). -/
theorem qFrob_coeff_mul (m : ℕ) (hm : 1 ≤ m) (f : ℤ[X]) (k : ℕ) :
    (qFrob m f).coeff (m * k) = f.coeff k := by
  induction f using Polynomial.induction_on' with
  | add p q hp hq =>
      simp [map_add, Polynomial.coeff_add, hp, hq]
  | monomial n a =>
      have hmon : qFrob m (Polynomial.monomial n a) = Polynomial.monomial (m * n) a := by
        rw [← Polynomial.C_mul_X_pow_eq_monomial, map_mul, qFrob_C, qFrob_X_pow,
          Polynomial.C_mul_X_pow_eq_monomial]
      rw [hmon, Polynomial.coeff_monomial, Polynomial.coeff_monomial]
      by_cases hkn : n = k
      · subst hkn; simp
      · have hmn : m * n ≠ m * k := fun h => hkn (Nat.eq_of_mul_eq_mul_left (by omega) h)
        simp [hkn, hmn]

/-- Every non-multiple-of-`m` coefficient of `qFrob m f` vanishes. -/
theorem qFrob_coeff_eq_zero_of_not_dvd (m : ℕ) (f : ℤ[X]) {r : ℕ} (hr : ¬ m ∣ r) :
    (qFrob m f).coeff r = 0 := by
  induction f using Polynomial.induction_on' with
  | add p q hp hq =>
      simp [map_add, Polynomial.coeff_add, hp, hq]
  | monomial n a =>
      have hmon : qFrob m (Polynomial.monomial n a) = Polynomial.monomial (m * n) a := by
        rw [← Polynomial.C_mul_X_pow_eq_monomial, map_mul, qFrob_C, qFrob_X_pow,
          Polynomial.C_mul_X_pow_eq_monomial]
      rw [hmon, Polynomial.coeff_monomial]
      have hne : m * n ≠ r := fun h => hr ⟨n, h.symm⟩
      simp [hne]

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

/-- Exact left-adjoint retraction `U_m ∘ φ_m = id` on `ℤ[q]`. -/
theorem qVerschiebung_qFrob_id (m : ℕ) (hm : 1 ≤ m) (f : ℤ[X]) :
    qVerschiebung m (qFrob m f) = f := by
  ext k
  rw [qVerschiebung_coeff m hm, qFrob_coeff_mul m hm]

/-- Weight-`k` prime Habiro–Hecke correspondence `T_p^{(k)} f = U_p f + p^{k-1} φ_p f` on `ℤ[q]`. -/
noncomputable def qPrimeHecke (k p : ℕ) (f : ℤ[X]) : ℤ[X] :=
  qVerschiebung p f + ((p ^ (k - 1) : ℕ) : ℤ) • qFrob p f

/-- Coefficient formula for the shifted Habiro `q`-integer `q · [m]_q = q + q² + ⋯ + q^m`. -/
theorem coeff_X_mul_qInt (m n : ℕ) :
    ((Polynomial.X : ℤ[X]) * qInt m).coeff n = if 1 ≤ n ∧ n ≤ m then 1 else 0 := by
  cases n with
  | zero => simp
  | succ k =>
    rw [Polynomial.coeff_X_mul]
    unfold qInt
    rw [Polynomial.finsetSum_coeff]
    simp_rw [Polynomial.coeff_X_pow]
    by_cases hkm : k < m
    · rw [Finset.sum_eq_single k]
      · simp only [↓reduceIte]; rw [if_pos (by omega)]
      · intro i _ hik; rw [if_neg hik.symm]
      · intro hnot; exfalso; exact hnot (Finset.mem_range.mpr hkm)
    · rw [Finset.sum_eq_zero]
      · rw [if_neg (by omega)]
      · intro i hi
        have him : i < m := Finset.mem_range.mp hi
        rw [if_neg (by omega : k ≠ i)]

/-- Squared Frobenius norm of a real finite matrix: `‖M‖_F² = ∑ i, ∑ j, (M i j)²`. -/
def frobSq {p q : ℕ} (M : Matrix (Fin p) (Fin q) ℝ) : ℝ :=
  ∑ i : Fin p, ∑ j : Fin q, (M i j) ^ 2

theorem frobSq_nonneg {p q : ℕ} (M : Matrix (Fin p) (Fin q) ℝ) : 0 ≤ frobSq M :=
  Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => sq_nonneg _

theorem frobSq_eq_trace_mul_transpose {p q : ℕ} (M : Matrix (Fin p) (Fin q) ℝ) :
    frobSq M = (M * M.transpose).trace := by
  unfold frobSq
  simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, Matrix.transpose_apply]
  exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring

/-- Gram-trace identity for matrix products: `‖B A‖_F² = tr((A Aᵀ)(Bᵀ B))`. -/
theorem frobSq_mul_eq_gram_trace {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ) :
    frobSq (B * A) = ((A * A.transpose) * (B.transpose * B)).trace := by
  rw [frobSq_eq_trace_mul_transpose, Matrix.transpose_mul]
  calc
    ((B * A) * (A.transpose * B.transpose)).trace
        = (B * ((A * A.transpose) * B.transpose)).trace := by simp only [Matrix.mul_assoc]
    _ = (((A * A.transpose) * B.transpose) * B).trace := Matrix.trace_mul_comm B _
    _ = ((A * A.transpose) * (B.transpose * B)).trace := by simp only [Matrix.mul_assoc]

/-- Exact `GL_r` intermediate-basis gauge invariance: `(B G)(G⁻¹ A) = B A`. -/
theorem gl_gauge_invariant {m r n : ℕ}
    (B : Matrix (Fin m) (Fin r) ℝ) (A : Matrix (Fin r) (Fin n) ℝ)
    (G : (Matrix (Fin r) (Fin r) ℝ)ˣ) :
    (B * G.val) * (G.inv * A) = B * A := by
  calc
    (B * G.val) * (G.inv * A) = B * ((G.val * G.inv) * A) := by simp only [Matrix.mul_assoc]
    _ = B * A := by rw [G.val_inv, Matrix.one_mul]

end Preliminaries

/-! ## Part I — Weight-`k` Petersson–Habiro Hilbert Space `ℋ_k`, Exact Adjointness & Ramanujan Operator Bounds -/

section PeterssonHabiroHilbert

/-- Weight-`k` Petersson–Habiro inner product on `ℤ[q]` (positive modes `n ≥ 1`):
`⟨f, g⟩_k = ∑_{n ≥ 1} (f_n * g_n) / n^(k - 1)`. -/
noncomputable def peterssonInner (k : ℕ) (f g : ℤ[X]) : ℝ :=
  ∑ n ∈ f.support.erase 0, ((f.coeff n : ℝ) * (g.coeff n : ℝ)) / (n : ℝ) ^ (k - 1)

/-- Weight-`k` Petersson–Habiro norm squared `‖f‖_k² = ⟨f, f⟩_k`. -/
noncomputable def peterssonNormSq (k : ℕ) (f : ℤ[X]) : ℝ :=
  peterssonInner k f f

/-- Any finite support superset `S` with `f.support.erase 0 ⊆ S` and `0 ∉ S` computes `peterssonInner`. -/
theorem peterssonInner_eq_sum_of_subset (k : ℕ) (f g : ℤ[X]) (S : Finset ℕ)
    (hsub : f.support.erase 0 ⊆ S) (h0 : 0 ∉ S) :
    peterssonInner k f g = ∑ n ∈ S, ((f.coeff n : ℝ) * (g.coeff n : ℝ)) / (n : ℝ) ^ (k - 1) := by
  unfold peterssonInner
  refine Finset.sum_subset hsub fun n hnS hnNot => ?_
  have hn0 : n ≠ 0 := fun h => h0 (h ▸ hnS)
  have hnot_supp : n ∉ f.support := fun h => hnNot (Finset.mem_erase.mpr ⟨hn0, h⟩)
  have hzero : f.coeff n = 0 := Polynomial.notMem_support_iff.mp hnot_supp
  simp [hzero]

theorem peterssonInner_symm (k : ℕ) (f g : ℤ[X]) :
    peterssonInner k f g = peterssonInner k g f := by
  let S : Finset ℕ := (f.support ∪ g.support).erase 0
  have h0 : 0 ∉ S := Finset.notMem_erase 0 _
  have hf : f.support.erase 0 ⊆ S := Finset.erase_subset_erase 0 Finset.subset_union_left
  have hg : g.support.erase 0 ⊆ S := Finset.erase_subset_erase 0 Finset.subset_union_right
  rw [peterssonInner_eq_sum_of_subset k f g S hf h0,
      peterssonInner_eq_sum_of_subset k g f S hg h0]
  refine Finset.sum_congr rfl fun n _ => by ring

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
  refine Finset.sum_congr rfl fun n _ => ?_
  rw [Polynomial.coeff_add, Int.cast_add]
  ring

theorem peterssonInner_smul_left (k : ℕ) (c : ℤ) (f g : ℤ[X]) :
    peterssonInner k (c • f) g = (c : ℝ) * peterssonInner k f g := by
  let S : Finset ℕ := ((c • f).support ∪ f.support).erase 0
  have h0 : 0 ∉ S := Finset.notMem_erase 0 _
  have hcf : (c • f).support.erase 0 ⊆ S := Finset.erase_subset_erase 0 Finset.subset_union_left
  have hf : f.support.erase 0 ⊆ S := Finset.erase_subset_erase 0 Finset.subset_union_right
  rw [peterssonInner_eq_sum_of_subset k (c • f) g S hcf h0,
      peterssonInner_eq_sum_of_subset k f g S hf h0, Finset.mul_sum]
  refine Finset.sum_congr rfl fun n _ => ?_
  rw [Polynomial.coeff_smul, smul_eq_mul, Int.cast_mul]
  ring

theorem peterssonNormSq_nonneg (k : ℕ) (f : ℤ[X]) : 0 ≤ peterssonNormSq k f := by
  unfold peterssonNormSq peterssonInner
  refine Finset.sum_nonneg fun n _ => ?_
  exact div_nonneg (mul_self_nonneg _) (pow_nonneg (Nat.cast_nonneg n) _)

/-- **Exact Weight-`k` Habiro Frobenius Inner-Product Scaling:**
`⟨φ_p f, φ_p g⟩_k = p^{-(k - 1)} ⟨f, g⟩_k` (exact inner-product isometry at `k = 1`). -/
theorem qFrob_peterssonInner_scaling (k p : ℕ) (hp : 1 ≤ p) (f g : ℤ[X]) :
    peterssonInner k (qFrob p f) (qFrob p g) =
      ((p : ℝ) ^ (k - 1))⁻¹ * peterssonInner k f g := by
  have hp_pos : 0 < p := by omega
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
  unfold peterssonInner
  rw [hsupp, Finset.sum_image, Finset.mul_sum]
  · refine Finset.sum_congr rfl fun n _ => ?_
    rw [qFrob_coeff_mul p hp f n, qFrob_coeff_mul p hp g n, Nat.cast_mul, mul_pow]
    ring
  · intro x _ y _ hxy
    exact Nat.eq_of_mul_eq_mul_left hp_pos hxy

theorem qFrob_peterssonNormSq_scaling (k p : ℕ) (hp : 1 ≤ p) (f : ℤ[X]) :
    peterssonNormSq k (qFrob p f) = ((p : ℝ) ^ (k - 1))⁻¹ * peterssonNormSq k f :=
  qFrob_peterssonInner_scaling k p hp f f

/-- **Exact Hilbert-Space Adjointness (`U_p = (p^{k - 1} φ_p)†` on `ℋ_k`):**
for all weights `k`, all `p ≥ 1`, and all `f, g ∈ ℤ[q]`,
`⟨U_p f, g⟩_k = ⟨f, p^{k - 1} φ_p g⟩_k`. -/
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
  have hinj : Set.InjOn (fun m : ℕ => p * m) (S : Set ℕ) := by
    intro x _ y _ hxy
    exact Nat.eq_of_mul_eq_mul_left hp_pos hxy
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
      rw [Polynomial.coeff_smul, smul_eq_mul, qFrob_coeff_mul p hp g m, hgm0, mul_zero]
      simp
    · rw [Polynomial.coeff_smul, smul_eq_mul, qFrob_coeff_eq_zero_of_not_dvd p g hdvd, mul_zero]
      simp
  rw [hsum_T, Finset.sum_image hinj]
  refine Finset.sum_congr rfl fun m _ => ?_
  rw [qVerschiebung_coeff p hp f m, Polynomial.coeff_smul, smul_eq_mul, qFrob_coeff_mul p hp g m,
      Int.cast_mul, Int.cast_natCast, Nat.cast_pow, Nat.cast_mul, mul_pow]
  field_simp [hpR_ne]

/-- **Exact Orthogonal Projection `P_p := φ_p ∘ U_p` on `ℋ_k`:**
`P_p` is idempotent (`P_p (P_p f) = P_p f`) and self-adjoint (`⟨P_p f, g⟩_k = ⟨f, P_p g⟩_k`). -/
theorem qFrob_comp_qVerschiebung_proj (k p : ℕ) (hp : 1 ≤ p) (f g : ℤ[X]) :
    qFrob p (qVerschiebung p (qFrob p (qVerschiebung p f))) = qFrob p (qVerschiebung p f) ∧
    peterssonInner k (qFrob p (qVerschiebung p f)) g =
      peterssonInner k f (qFrob p (qVerschiebung p g)) := by
  constructor
  · rw [qVerschiebung_qFrob_id p hp]
  · have hpR_ne : ((p : ℝ) ^ (k - 1)) ≠ 0 := pow_ne_zero _ (Nat.cast_ne_zero.mpr (by omega))
    have h1 := qVerschiebung_petersson_adjoint k p hp g (qVerschiebung p f)
    have h2 := qVerschiebung_petersson_adjoint k p hp f (qVerschiebung p g)
    rw [peterssonInner_symm k g _, peterssonInner_smul_left] at h1
    rw [peterssonInner_symm k f _, peterssonInner_smul_left] at h2
    have h1' : peterssonInner k (qVerschiebung p f) (qVerschiebung p g) =
        ((p : ℝ) ^ (k - 1)) * peterssonInner k (qFrob p (qVerschiebung p f)) g := by
      rw [peterssonInner_symm] at h1
      simpa [Int.cast_natCast, Nat.cast_pow] using h1
    have h2' : peterssonInner k (qVerschiebung p f) (qVerschiebung p g) =
        ((p : ℝ) ^ (k - 1)) * peterssonInner k (qFrob p (qVerschiebung p g)) f := by
      simpa [Int.cast_natCast, Nat.cast_pow] using h2
    have heq : ((p : ℝ) ^ (k - 1)) * peterssonInner k (qFrob p (qVerschiebung p f)) g =
        ((p : ℝ) ^ (k - 1)) * peterssonInner k f (qFrob p (qVerschiebung p g)) := by
      rw [peterssonInner_symm k (qFrob p (qVerschiebung p g)) f] at h2'
      linarith
    exact mul_left_cancel₀ hpR_ne heq

/-- **Exact Self-Adjointness of Habiro–Hecke `T_p^{(k)}` on `ℋ_k`:**
for all weights `k`, all `p ≥ 1`, and all `f, g ∈ ℤ[q]`,
`⟨T_p^{(k)} f, g⟩_k = ⟨f, T_p^{(k)} g⟩_k`. -/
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

/-- **Exact Sum-of-Squares Deligne–Ramanujan–Petersson Rayleigh Identity:**
for every `k, p ≥ 1`, `f ∈ ℤ[q]`, and sign `ε ∈ {-1, 1}`,
`√(p^{k-1}) (2 √(p^{k-1}) ‖f‖_k² - ε ⟨T_p^{(k)} f, f⟩_k) = ∑_{n ≥ 1} (√(p^{k-1}) f_n - ε p^{k-1} (φ_p f)_n)² / n^{k-1}`. -/
theorem qPrimeHecke_ramanujan_rayleigh_sos (k p : ℕ) (hp : 1 ≤ p) (f : ℤ[X]) (ε : ℝ)
    (hε : ε ^ 2 = 1) :
    let s : ℝ := Real.sqrt ((p : ℝ) ^ (k - 1))
    let S : Finset ℕ := (f.support ∪ (qFrob p f).support).erase 0
    s * (2 * s * peterssonNormSq k f - ε * peterssonInner k (qPrimeHecke k p f) f) =
      ∑ n ∈ S, ((s * (f.coeff n : ℝ) - ε * ((p : ℝ) ^ (k - 1)) * ((qFrob p f).coeff n : ℝ)) ^ 2) /
        (n : ℝ) ^ (k - 1) := by
  intro s S
  have hp_pos : (0 : ℝ) < (p : ℝ) := Nat.cast_pos.mpr (by omega)
  have hpk_pos : (0 : ℝ) < (p : ℝ) ^ (k - 1) := pow_pos hp_pos (k - 1)
  have hs_sq : s ^ 2 = (p : ℝ) ^ (k - 1) := Real.sq_sqrt hpk_pos.le
  have hS0 : 0 ∉ S := Finset.notMem_erase 0 _
  have hf_sub : f.support.erase 0 ⊆ S := Finset.erase_subset_erase 0 Finset.subset_union_left
  have hφ_sub : (qFrob p f).support.erase 0 ⊆ S := Finset.erase_subset_erase 0 Finset.subset_union_right
  have hT_eq : peterssonInner k (qPrimeHecke k p f) f =
      2 * ((p : ℝ) ^ (k - 1)) * peterssonInner k f (qFrob p f) := by
    unfold qPrimeHecke
    rw [peterssonInner_add_left, qVerschiebung_petersson_adjoint k p hp f f,
        peterssonInner_symm k (((p ^ (k - 1) : ℕ) : ℤ) • qFrob p f) f,
        peterssonInner_symm k f (((p ^ (k - 1) : ℕ) : ℤ) • qFrob p f),
        peterssonInner_smul_left, peterssonInner_symm k (qFrob p f) f]
    simp [Int.cast_natCast, Nat.cast_pow]
    ring
  have hφ_norm : ((p : ℝ) ^ (k - 1)) ^ 2 * peterssonNormSq k (qFrob p f) =
      ((p : ℝ) ^ (k - 1)) * peterssonNormSq k f := by
    rw [qFrob_peterssonNormSq_scaling k p hp f]
    have hne : ((p : ℝ) ^ (k - 1)) ≠ 0 := hpk_pos.ne'
    field_simp [hne]
  have hf_sum : peterssonNormSq k f = ∑ n ∈ S, ((f.coeff n : ℝ) * (f.coeff n : ℝ)) / (n : ℝ) ^ (k - 1) :=
    peterssonInner_eq_sum_of_subset k f f S hf_sub hS0
  have hφ_sum : peterssonNormSq k (qFrob p f) =
      ∑ n ∈ S, (((qFrob p f).coeff n : ℝ) * ((qFrob p f).coeff n : ℝ)) / (n : ℝ) ^ (k - 1) :=
    peterssonInner_eq_sum_of_subset k (qFrob p f) (qFrob p f) S hφ_sub hS0
  have hcross_sum : peterssonInner k f (qFrob p f) =
      ∑ n ∈ S, ((f.coeff n : ℝ) * ((qFrob p f).coeff n : ℝ)) / (n : ℝ) ^ (k - 1) :=
    peterssonInner_eq_sum_of_subset k f (qFrob p f) S hf_sub hS0
  have hR : ∑ n ∈ S,
      ((s * (f.coeff n : ℝ) - ε * ((p : ℝ) ^ (k - 1)) * ((qFrob p f).coeff n : ℝ)) ^ 2) /
        (n : ℝ) ^ (k - 1) =
      s ^ 2 * peterssonNormSq k f +
      ε ^ 2 * (((p : ℝ) ^ (k - 1)) ^ 2 * peterssonNormSq k (qFrob p f)) -
      2 * s * ε * ((p : ℝ) ^ (k - 1)) * peterssonInner k f (qFrob p f) := by
    rw [hf_sum, hφ_sum, hcross_sum, Finset.mul_sum, Finset.mul_sum, Finset.mul_sum,
        Finset.mul_sum, ← Finset.sum_add_distrib, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun n _ => by ring
  rw [hR, hT_eq, hφ_norm, hε, one_mul]
  calc
    s * (2 * s * peterssonNormSq k f -
        ε * (2 * (p : ℝ) ^ (k - 1) * peterssonInner k f (qFrob p f)))
      = 2 * s ^ 2 * peterssonNormSq k f -
          2 * s * ε * (p : ℝ) ^ (k - 1) * peterssonInner k f (qFrob p f) := by ring
    _ = s ^ 2 * peterssonNormSq k f + (p : ℝ) ^ (k - 1) * peterssonNormSq k f -
          2 * s * ε * (p : ℝ) ^ (k - 1) * peterssonInner k f (qFrob p f) := by rw [hs_sq]; ring

/-- **Deligne–Ramanujan–Petersson Rayleigh Bound on `ℋ_k`:**
`|⟨T_p^{(k)} f, f⟩_k| ≤ 2 √(p^{k - 1}) ‖f‖_k²` for all `k, p ≥ 1` and all `f ∈ ℤ[q]`. -/
theorem qPrimeHecke_ramanujan_rayleigh_bound (k p : ℕ) (hp : 1 ≤ p) (f : ℤ[X]) :
    |peterssonInner k (qPrimeHecke k p f) f| ≤
      2 * Real.sqrt ((p : ℝ) ^ (k - 1)) * peterssonNormSq k f := by
  have hp_pos : (0 : ℝ) < (p : ℝ) := Nat.cast_pos.mpr (by omega)
  have hs_pos : 0 < Real.sqrt ((p : ℝ) ^ (k - 1)) := Real.sqrt_pos.mpr (pow_pos hp_pos (k - 1))
  have hpos_eps : ∀ ε : ℝ, ε ^ 2 = 1 →
      0 ≤ 2 * Real.sqrt ((p : ℝ) ^ (k - 1)) * peterssonNormSq k f -
        ε * peterssonInner k (qPrimeHecke k p f) f := by
    intro ε hε
    have hsos := qPrimeHecke_ramanujan_rayleigh_sos k p hp f ε hε
    have hnn : 0 ≤ Real.sqrt ((p : ℝ) ^ (k - 1)) *
        (2 * Real.sqrt ((p : ℝ) ^ (k - 1)) * peterssonNormSq k f -
          ε * peterssonInner k (qPrimeHecke k p f) f) := by
      rw [hsos]
      refine Finset.sum_nonneg fun n _ => div_nonneg (sq_nonneg _) (pow_nonneg (Nat.cast_nonneg n) _)
    exact nonneg_of_mul_nonneg_right hnn hs_pos
  have h1 := hpos_eps 1 (by norm_num)
  have hm1 := hpos_eps (-1) (by norm_num)
  rw [abs_le]
  constructor <;> linarith

/-- **Strict Ramanujan–Petersson Inequality for Non-Constant Polynomials (`p ≥ 2`):**
for every `p ≥ 2` and every `f ∈ ℤ[q]` with a nonzero positive-degree coefficient,
`|⟨T_p^{(k)} f, f⟩_k| < 2 √(p^{k - 1}) ‖f‖_k²` strictly (the highest mode `p * deg(f)` cannot cancel). -/
theorem qPrimeHecke_ramanujan_rayleigh_strict (k p : ℕ) (hp : 2 ≤ p) (f : ℤ[X])
    (hpos_deg : ∃ n : ℕ, 1 ≤ n ∧ f.coeff n ≠ 0) :
    |peterssonInner k (qPrimeHecke k p f) f| <
      2 * Real.sqrt ((p : ℝ) ^ (k - 1)) * peterssonNormSq k f := by
  have hp1 : 1 ≤ p := by omega
  have hp_pos : (0 : ℝ) < (p : ℝ) := Nat.cast_pos.mpr (by omega)
  have hpk_pos : (0 : ℝ) < (p : ℝ) ^ (k - 1) := pow_pos hp_pos (k - 1)
  have hs_pos : 0 < Real.sqrt ((p : ℝ) ^ (k - 1)) := Real.sqrt_pos.mpr hpk_pos
  rcases hpos_deg with ⟨n0, hn0_ge, hn0_ne⟩
  have hdeg_pos : 1 ≤ f.natDegree := by
    have hle := Polynomial.le_natDegree_of_ne_zero hn0_ne
    omega
  set d : ℕ := f.natDegree
  have hd_ne : f.coeff d ≠ 0 := by
    have hf0 : f ≠ 0 := fun h => hn0_ne (by simp [h])
    exact Polynomial.leadingCoeff_ne_zero.mpr hf0
  have hpd_gt : d < p * d := by nlinarith
  have hf_pd_zero : f.coeff (p * d) = 0 := Polynomial.coeff_eq_zero_of_natDegree_lt hpd_gt
  have hφ_pd_ne : (qFrob p f).coeff (p * d) ≠ 0 := by
    rwa [qFrob_coeff_mul p hp1 f d]
  have hpd_mem : p * d ∈ (f.support ∪ (qFrob p f).support).erase 0 := by
    rw [Finset.mem_erase]
    exact ⟨by nlinarith, Finset.mem_union_right _ (Polynomial.mem_support_iff.mpr hφ_pd_ne)⟩
  have hstrict_eps : ∀ ε : ℝ, ε ^ 2 = 1 →
      0 < 2 * Real.sqrt ((p : ℝ) ^ (k - 1)) * peterssonNormSq k f -
        ε * peterssonInner k (qPrimeHecke k p f) f := by
    intro ε hε
    have hsos := qPrimeHecke_ramanujan_rayleigh_sos k p hp1 f ε hε
    have hterm_pos : 0 < ((Real.sqrt ((p : ℝ) ^ (k - 1)) * (f.coeff (p * d) : ℝ) -
        ε * ((p : ℝ) ^ (k - 1)) * ((qFrob p f).coeff (p * d) : ℝ)) ^ 2) /
        ((p * d : ℕ) : ℝ) ^ (k - 1) := by
      rw [hf_pd_zero, Int.cast_zero, mul_zero, zero_sub]
      have hnum_ne : -(ε * ((p : ℝ) ^ (k - 1)) * ((qFrob p f).coeff (p * d) : ℝ)) ≠ 0 := by
        have hε_ne : ε ≠ 0 := fun h => by rw [h] at hε; norm_num at hε
        have hφR_ne : ((qFrob p f).coeff (p * d) : ℝ) ≠ 0 := Int.cast_ne_zero.mpr hφ_pd_ne
        exact neg_ne_zero.mpr (mul_ne_zero (mul_ne_zero hε_ne hpk_pos.ne') hφR_ne)
      have hden_pos : (0 : ℝ) < ((p * d : ℕ) : ℝ) ^ (k - 1) :=
        pow_pos (Nat.cast_pos.mpr (by nlinarith)) (k - 1)
      exact div_pos (sq_pos_of_ne_zero hnum_ne) hden_pos
    have hsum_pos : 0 < Real.sqrt ((p : ℝ) ^ (k - 1)) *
        (2 * Real.sqrt ((p : ℝ) ^ (k - 1)) * peterssonNormSq k f -
          ε * peterssonInner k (qPrimeHecke k p f) f) := by
      rw [hsos]
      exact Finset.sum_pos' (fun n _ => div_nonneg (sq_nonneg _) (pow_nonneg (Nat.cast_nonneg n) _))
        ⟨p * d, hpd_mem, hterm_pos⟩
    exact pos_of_mul_pos_right hsum_pos hs_pos.le
  have h1 := hstrict_eps 1 (by norm_num)
  have hm1 := hstrict_eps (-1) (by norm_num)
  rw [abs_lt]
  constructor <;> linarith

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

/-- Exact `σ`-shifted Frobenius scaling: `‖φ_p f‖_{k, σ}² = p^{-((k - 1) + σ)} ‖f‖_{k, σ}²`. -/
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
  · intro x _ y _ hxy
    exact Nat.eq_of_mul_eq_mul_left hp_pos hxy

/-- Exact `σ`-shifted Verschiebung bound: `‖U_p f‖_{k, σ}² ≤ p^{(k - 1) + σ} ‖f‖_{k, σ}²`. -/
theorem qVerschiebung_peterssonNormSqShift_le (k p : ℕ) (hp : 1 ≤ p) (σ : ℝ) (f : ℤ[X]) :
    peterssonNormSqShift k σ (qVerschiebung p f) ≤
      ((p : ℝ) ^ ((((k - 1 : ℕ) : ℝ) + σ))) * peterssonNormSqShift k σ f := by
  have hp_pos : 0 < p := by omega
  have hpR_pos : (0 : ℝ) < (p : ℝ) := Nat.cast_pos.mpr hp_pos
  have hinj : Set.InjOn (fun m : ℕ => p * m) (((qVerschiebung p f).support.erase 0) : Set ℕ) := by
    intro x _ y _ hxy
    exact Nat.eq_of_mul_eq_mul_left hp_pos hxy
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

/-- Minkowski / triangle inequality for `√(peterssonNormSqShift k σ)`. -/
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
      dsimp only [u, v]
      rw [div_mul_div_comm, Real.mul_self_sqrt hpow_pos.le]
    have h2 : ∀ n ∈ S, ((f.coeff n : ℝ) ^ 2) / ((n : ℝ) ^ (((k - 1 : ℕ) : ℝ) + σ)) = (u n) ^ 2 := by
      intro n hn
      have hn_pos : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.mpr (Nat.pos_of_ne_zero (fun h => hS0 (h ▸ hn)))
      have hpow_pos : 0 < (n : ℝ) ^ (((k - 1 : ℕ) : ℝ) + σ) := Real.rpow_pos_of_pos hn_pos _
      dsimp only [u]
      rw [div_pow, Real.sq_sqrt hpow_pos.le]
    have h3 : ∀ n ∈ S, ((g.coeff n : ℝ) ^ 2) / ((n : ℝ) ^ (((k - 1 : ℕ) : ℝ) + σ)) = (v n) ^ 2 := by
      intro n hn
      have hn_pos : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.mpr (Nat.pos_of_ne_zero (fun h => hS0 (h ▸ hn)))
      have hpow_pos : 0 < (n : ℝ) ^ (((k - 1 : ℕ) : ℝ) + σ) := Real.rpow_pos_of_pos hn_pos _
      dsimp only [v]
      rw [div_pow, Real.sq_sqrt hpow_pos.le]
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
    refine Finset.sum_congr rfl fun n _ => ?_
    rw [Polynomial.coeff_add, Int.cast_add]
    ring
  linarith

/-- **Universal `σ`-Shifted Rankin–Selberg / Deligne–Ramanujan–Petersson Operator Norm Bound:**
for every weight `k`, `p ≥ 1`, real shift `σ : ℝ`, and `f ∈ ℤ[q]`:
`‖T_p^{(k)} f‖_{k, σ} ≤ (p^{((k - 1) + σ) / 2} + p^{((k - 1) - σ) / 2}) * ‖f‖_{k, σ}`. -/
theorem qPrimeHecke_sigma_operator_bound (k p : ℕ) (hp : 1 ≤ p) (σ : ℝ) (f : ℤ[X]) :
    Real.sqrt (peterssonNormSqShift k σ (qPrimeHecke k p f)) ≤
      ((p : ℝ) ^ ((((k - 1 : ℕ) : ℝ) + σ) / 2) + (p : ℝ) ^ ((((k - 1 : ℕ) : ℝ) - σ) / 2)) *
        Real.sqrt (peterssonNormSqShift k σ f) := by
  have hpR_pos : (0 : ℝ) < (p : ℝ) := Nat.cast_pos.mpr (by omega)
  unfold qPrimeHecke
  have htri := sqrt_peterssonNormSqShift_add_le k σ (qVerschiebung p f)
    (((p ^ (k - 1) : ℕ) : ℤ) • qFrob p f)
  have hU : Real.sqrt (peterssonNormSqShift k σ (qVerschiebung p f)) ≤
      (p : ℝ) ^ ((((k - 1 : ℕ) : ℝ) + σ) / 2) * Real.sqrt (peterssonNormSqShift k σ f) := by
    have hle := qVerschiebung_peterssonNormSqShift_le k p hp σ f
    calc Real.sqrt (peterssonNormSqShift k σ (qVerschiebung p f))
        ≤ Real.sqrt (((p : ℝ) ^ ((((k - 1 : ℕ) : ℝ) + σ))) * peterssonNormSqShift k σ f) :=
            Real.sqrt_le_sqrt hle
      _ = Real.sqrt ((p : ℝ) ^ ((((k - 1 : ℕ) : ℝ) + σ))) *
            Real.sqrt (peterssonNormSqShift k σ f) :=
            Real.sqrt_mul (Real.rpow_pos_of_pos hpR_pos _).le _
      _ = (p : ℝ) ^ ((((k - 1 : ℕ) : ℝ) + σ) / 2) * Real.sqrt (peterssonNormSqShift k σ f) := by
            congr 1
            rw [Real.sqrt_eq_rpow, ← Real.rpow_mul hpR_pos.le]
            congr 1; ring
  have hV_sq : peterssonNormSqShift k σ (((p ^ (k - 1) : ℕ) : ℤ) • qFrob p f) =
      (p : ℝ) ^ ((((k - 1 : ℕ) : ℝ) - σ)) * peterssonNormSqShift k σ f := by
    let c : ℤ := ((p ^ (k - 1) : ℕ) : ℤ)
    have hsmul : peterssonNormSqShift k σ (c • qFrob p f) =
        (c : ℝ) ^ 2 * peterssonNormSqShift k σ (qFrob p f) := by
      have hsupp : (c • qFrob p f).support = (qFrob p f).support := by
        ext n
        simp only [Polynomial.mem_support_iff, Polynomial.coeff_smul, smul_eq_mul, mul_ne_zero_iff]
        have hc0 : c ≠ 0 := by
          dsimp only [c]
          exact_mod_cast (pow_ne_zero (k - 1) (by omega : p ≠ 0))
        simp [hc0]
      unfold peterssonNormSqShift
      rw [hsupp, Finset.mul_sum]
      refine Finset.sum_congr rfl fun n _ => ?_
      rw [Polynomial.coeff_smul, smul_eq_mul, Int.cast_mul]
      ring
    rw [hsmul, qFrob_peterssonNormSqShift k p hp σ f, ← mul_assoc]
    congr 1
    have hcR : (c : ℝ) ^ 2 = (p : ℝ) ^ (2 * ((k - 1 : ℕ) : ℝ)) := by
      dsimp only [c]
      push_cast
      rw [← Real.rpow_natCast (p : ℝ) (k - 1), ← Real.rpow_natCast _ 2,
          ← Real.rpow_mul hpR_pos.le, mul_comm]
      push_cast; rfl
    rw [hcR, ← Real.rpow_add hpR_pos]
    congr 1; ring
  have hV : Real.sqrt (peterssonNormSqShift k σ (((p ^ (k - 1) : ℕ) : ℤ) • qFrob p f)) =
      (p : ℝ) ^ ((((k - 1 : ℕ) : ℝ) - σ) / 2) * Real.sqrt (peterssonNormSqShift k σ f) := by
    rw [hV_sq, Real.sqrt_mul (Real.rpow_pos_of_pos hpR_pos _).le,
        Real.sqrt_eq_rpow, ← Real.rpow_mul hpR_pos.le]
    congr 2; ring
  linarith

/-- **Exact Deligne–Ramanujan–Petersson Operator Norm Corollary (`σ = 0`):**
`‖T_p^{(k)} f‖_k ≤ 2 √(p^{k - 1}) ‖f‖_k` for all `k, p ≥ 1` and all `f ∈ ℤ[q]`. -/
theorem qPrimeHecke_ramanujan_operator_bound (k p : ℕ) (hp : 1 ≤ p) (f : ℤ[X]) :
    Real.sqrt (peterssonNormSq k (qPrimeHecke k p f)) ≤
      2 * Real.sqrt ((p : ℝ) ^ (k - 1)) * Real.sqrt (peterssonNormSq k f) := by
  have h0_eq : ∀ g : ℤ[X], peterssonNormSqShift k 0 g = peterssonNormSq k g := by
    intro g
    unfold peterssonNormSqShift peterssonNormSq peterssonInner
    refine Finset.sum_congr rfl fun n _ => ?_
    rw [add_zero, Real.rpow_natCast, sq]
  have hpR_pos : (0 : ℝ) < (p : ℝ) := Nat.cast_pos.mpr (by omega)
  have hbound := qPrimeHecke_sigma_operator_bound k p hp 0 f
  rw [h0_eq, h0_eq, add_zero, sub_zero] at hbound
  have hsqrt : (p : ℝ) ^ (((k - 1 : ℕ) : ℝ) / 2) = Real.sqrt ((p : ℝ) ^ (k - 1)) := by
    rw [Real.sqrt_eq_rpow, ← Real.rpow_natCast (p : ℝ) (k - 1), ← Real.rpow_mul hpR_pos.le]
    congr 1; ring
  rw [hsqrt] at hbound
  linarith

/-- **Local Critical-Circle Root-Locking Theorem:**
for every `q > 0` and every real eigenvalue `λ` obeying `|λ| ≤ 2 √q`, every complex root `z ∈ ℂ`
of the local Euler factor `1 - λ z + q z² = 0` satisfies `‖z‖² = q⁻¹`. -/
theorem ramanujan_euler_factor_critical_circle (q lam : ℝ) (hq : 0 < q)
    (hlam : |lam| ≤ 2 * Real.sqrt q) (z : ℂ)
    (hroot : 1 - (lam : ℂ) * z + (q : ℂ) * z ^ 2 = 0) :
    ‖z‖ ^ 2 = q⁻¹ := by
  have hre : 1 - lam * z.re + q * (z.re ^ 2 - z.im ^ 2) = 0 := by
    have h := congr_arg Complex.re hroot
    simp [sq] at h
    linarith
  have him : z.im * (2 * q * z.re - lam) = 0 := by
    have h := congr_arg Complex.im hroot
    simp [sq] at h
    linarith
  have hnorm_sq : ‖z‖ ^ 2 = z.re ^ 2 + z.im ^ 2 := by
    rw [Complex.sq_norm, Complex.normSq_apply]
    ring
  rw [hnorm_sq]
  rcases mul_eq_zero.mp him with him0 | hre_eq
  · have hquad : q * z.re ^ 2 - lam * z.re + 1 = 0 := by
      rw [him0] at hre; linarith
    have hsq : (2 * q * z.re - lam) ^ 2 = lam ^ 2 - 4 * q := by nlinarith
    have hlam_sq : lam ^ 2 ≤ 4 * q := by
      have h1 : |lam| ^ 2 ≤ (2 * Real.sqrt q) ^ 2 :=
        sq_le_sq' (by linarith [abs_nonneg lam, Real.sqrt_nonneg q]) hlam
      rw [sq_abs, mul_pow, Real.sq_sqrt hq.le] at h1
      linarith
    have hzero_sq : (2 * q * z.re - lam) ^ 2 = 0 := le_antisymm (by linarith) (sq_nonneg _)
    have hlin : 2 * q * z.re - lam = 0 := sq_eq_zero_iff.mp hzero_sq
    have hlam4q : lam ^ 2 = 4 * q := by linarith
    have hq_ne : q ≠ 0 := hq.ne'
    rw [him0]
    have hzre : z.re = lam / (2 * q) := by field_simp [hq_ne]; linarith
    rw [hzre]
    field_simp [hq_ne]
    linarith
  · have hq_ne : q ≠ 0 := hq.ne'
    have hlam_eq : lam = 2 * q * z.re := by linarith
    have hq_norm : q * (z.re ^ 2 + z.im ^ 2) = 1 := by
      rw [hlam_eq] at hre
      linarith
    field_simp [hq_ne]
    linarith

end PeterssonHabiroHilbert

/-! ## Part II — Full `L²(S¹)` Gram-Matrix Frobenius Invariance & Bost–Grayson HN Slope Calculus -/

section GramAndBostSlopeEngine

/-- Full `L²(S¹)` Parseval inner product on `ℤ[q]` (including constant term `n = 0`):
`⟨f, g⟩_{L²(S¹)} = ∑ n, f_n * g_n`. -/
noncomputable def l2Inner (f g : ℤ[X]) : ℤ :=
  ∑ n ∈ f.support, f.coeff n * g.coeff n

/-- **Exact Full `L²(S¹)` Inner-Product Isometry Under Habiro Frobenius:**
for every `m ≥ 1` and all `f, g ∈ ℤ[q]`, `⟨φ_m f, φ_m g⟩_{L²(S¹)} = ⟨f, g⟩_{L²(S¹)}`. -/
theorem qFrob_l2Inner_isometry (m : ℕ) (hm : 1 ≤ m) (f g : ℤ[X]) :
    l2Inner (qFrob m f) (qFrob m g) = l2Inner f g := by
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
    · rintro ⟨k, hk, rfl⟩
      rwa [qFrob_coeff_mul m hm f k]
  unfold l2Inner
  rw [hsupp, Finset.sum_image]
  · refine Finset.sum_congr rfl fun k _ => ?_
    rw [qFrob_coeff_mul m hm f k, qFrob_coeff_mul m hm g k]
  · intro x _ y _ hxy
    exact Nat.eq_of_mul_eq_mul_left hm_pos hxy

/-- Exact `r × r` `L²(S¹)` Gram matrix of a rank-`r` Habiro bundle basis `v : Fin r → Fin n → ℤ[q]`. -/
noncomputable def habiroGramMatrix {r n : ℕ} (v : Fin r → Fin n → ℤ[X]) : Matrix (Fin r) (Fin r) ℤ :=
  Matrix.of fun i j => ∑ k : Fin n, l2Inner (v i k) (v j k)

/-- **Exact Gram-Matrix Invariance Under Habiro Frobenius:**
applying `φ_m` (`m ≥ 1`) to every vector of a rank-`r` Habiro bundle leaves its entire
`r × r` Gram matrix identically unchanged. -/
theorem qFrob_preserves_habiroGramMatrix {r n : ℕ} (m : ℕ) (hm : 1 ≤ m)
    (v : Fin r → Fin n → ℤ[X]) :
    habiroGramMatrix (fun i k => qFrob m (v i k)) = habiroGramMatrix v := by
  apply Matrix.ext
  intro i j
  simp only [habiroGramMatrix, Matrix.of_apply]
  refine Finset.sum_congr rfl fun k _ => qFrob_l2Inner_isometry m hm (v i k) (v j k)

/-- Unified rank/degree/slope interface for a metrized Arakelov–Habiro bundle. -/
structure MetrizedHabiroBundle where
  rk : ℕ
  rk_pos : 0 < rk
  deg : ℝ
  muMax : ℝ
  muMin : ℝ
  slope_sandwich : muMin ≤ deg / (rk : ℝ) ∧ deg / (rk : ℝ) ≤ muMax

/-- Average slope `μ(E) = deg(E) / rk(E)`. -/
noncomputable def MetrizedHabiroBundle.slope (E : MetrizedHabiroBundle) : ℝ :=
  E.deg / (E.rk : ℝ)

/-- **Exact Short-Exact-Sequence Additivity & Convex Slope Combination:**
for `0 → F → E → Q → 0` with `rk(E) = rk(F) + rk(Q)` and `deg(E) = deg(F) + deg(Q)`,
`μ(E)` is the exact rank-weighted convex combination of `μ(F)` and `μ(Q)`, and
`μ(F) ≤ μ(E) ↔ μ(F) ≤ μ(Q)`. -/
theorem bost_hn_exact_seq_additivity (F E Q : MetrizedHabiroBundle)
    (hrk : E.rk = F.rk + Q.rk) (hdeg : E.deg = F.deg + Q.deg) :
    E.slope = ((F.rk : ℝ) / (E.rk : ℝ)) * F.slope + ((Q.rk : ℝ) / (E.rk : ℝ)) * Q.slope ∧
    (F.slope ≤ E.slope ↔ F.slope ≤ Q.slope) := by
  have hF_pos : (0 : ℝ) < (F.rk : ℝ) := Nat.cast_pos.mpr F.rk_pos
  have hQ_pos : (0 : ℝ) < (Q.rk : ℝ) := Nat.cast_pos.mpr Q.rk_pos
  have hE_pos : (0 : ℝ) < (E.rk : ℝ) := Nat.cast_pos.mpr E.rk_pos
  have hrkR : (E.rk : ℝ) = (F.rk : ℝ) + (Q.rk : ℝ) := by exact_mod_cast hrk
  constructor
  · unfold MetrizedHabiroBundle.slope
    rw [hdeg]
    field_simp [hF_pos.ne', hQ_pos.ne', hE_pos.ne']
  · unfold MetrizedHabiroBundle.slope
    rw [div_le_div_iff₀ hF_pos hE_pos, div_le_div_iff₀ hF_pos hQ_pos, hdeg, hrkR]
    constructor <;> intro h <;> nlinarith

/-- **Bost–Grayson Harder–Narasimhan Morphism Slope Inequality:**
if a morphism `ψ : E → G` satisfies `μ_min(E) ≤ μ(I) + log ‖ψ‖_op` and `μ(I) ≤ μ_max(G)`, then
`μ_min(E) ≤ μ_max(G) + log ‖ψ‖_op`. -/
theorem bost_hn_morphism_slope_bound (E G : MetrizedHabiroBundle) (muImg logOp : ℝ)
    (hquot : E.muMin ≤ muImg + logOp) (hsub : muImg ≤ G.muMax) :
    E.muMin ≤ G.muMax + logOp := by
  linarith

/-- **Bost Filtration Degree Bound:**
if each graded piece `i` satisfies `deg i ≤ rk i * (muMax i + logOp i)`, then
`∑ deg i ≤ ∑ rk i * (muMax i + logOp i)`. -/
theorem bost_hn_filtration_degree_bound {N : ℕ} (rk deg muMax logOp : Fin N → ℝ)
    (hstep : ∀ i, deg i ≤ rk i * (muMax i + logOp i)) :
    (∑ i : Fin N, deg i) ≤ ∑ i : Fin N, rk i * (muMax i + logOp i) :=
  Finset.sum_le_sum fun i _ => hstep i

/-- **Metrized Habiro Shtuka Modification Slope Floor:**
combining semistability `E.slope = E.muMin` with a leg modification bound
`E.muMin - L_p / rk(E) ≤ μ_max(G) + logOp` gives `E.slope ≤ μ_max(G) + logOp + L_p / rk(E)`. -/
theorem metrized_habiro_shtuka_modification_slope_floor (E G : MetrizedHabiroBundle)
    (Lp logOp : ℝ) (hss : E.slope = E.muMin)
    (hmod : E.muMin - Lp / (E.rk : ℝ) ≤ G.muMax + logOp) :
    E.slope ≤ G.muMax + logOp + Lp / (E.rk : ℝ) := by
  linarith

end GramAndBostSlopeEngine

/-! ## Part III — Weight-2 Harmonic Height, Bost–Connes / Deninger Ladder Algebra & Euler-Sieve Projection -/

section WeightTwoHeightAndBostConnesLadder

/-- Exact harmonic number `H_m = ∑_{n=1}^m 1 / n`. -/
noncomputable def harmonicNum (m : ℕ) : ℝ :=
  ∑ n ∈ Finset.Icc 1 m, ((n : ℝ))⁻¹

theorem harmonicNum_zero : harmonicNum 0 = 0 := by
  simp [harmonicNum]

theorem harmonicNum_succ (m : ℕ) :
    harmonicNum (m + 1) = harmonicNum m + ((m + 1 : ℕ) : ℝ)⁻¹ := by
  unfold harmonicNum
  have hIcc : Finset.Icc 1 (m + 1) = insert (m + 1) (Finset.Icc 1 m) := by
    ext n; simp only [Finset.mem_Icc, Finset.mem_insert]; omega
  rw [hIcc, Finset.sum_insert (by simp)]
  ring

/-- **Exact Weight-2 Petersson–Habiro Norm of `q[m]_q`:**
`‖q[m]_q‖_2² = H_m = ∑_{n=1}^m 1/n`. -/
theorem peterssonNormSq_weightTwo_qInt (m : ℕ) :
    peterssonNormSq 2 (Polynomial.X * qInt m) = harmonicNum m := by
  unfold peterssonNormSq peterssonInner harmonicNum
  have hsupp : (Polynomial.X * qInt m).support.erase 0 = Finset.Icc 1 m := by
    ext n
    simp only [Finset.mem_erase, Polynomial.mem_support_iff, Finset.mem_Icc, coeff_X_mul_qInt]
    split_ifs with h
    · constructor <;> intro _ <;> omega
    · simp only [ne_eq, not_true_eq_false, and_false, false_iff]
      intro hle; exact h hle
  rw [hsupp]
  refine Finset.sum_congr rfl fun n hn => ?_
  have hle : 1 ≤ n ∧ n ≤ m := Finset.mem_Icc.mp hn
  rw [coeff_X_mul_qInt, if_pos hle]
  simp [div_eq_mul_inv]

/-- Elementary single-step harmonic–logarithm lower bound: `log((n + 1)/n) ≤ 1/n` for `n ≥ 1`. -/
theorem log_step_le_inv (n : ℕ) (hn : 1 ≤ n) :
    Real.log (((n + 1 : ℕ) : ℝ) / (n : ℝ)) ≤ ((n : ℝ))⁻¹ := by
  have hn_pos : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.mpr (by omega)
  have hdiv_pos : (0 : ℝ) < ((n + 1 : ℕ) : ℝ) / (n : ℝ) := by positivity
  have h1 := Real.log_le_sub_one_of_pos hdiv_pos
  have hsub : ((n + 1 : ℕ) : ℝ) / (n : ℝ) - 1 = ((n : ℝ))⁻¹ := by
    push_cast; field_simp [hn_pos.ne']; ring
  rwa [hsub] at h1

/-- Elementary single-step harmonic–logarithm upper bound: `1/n ≤ log(n/(n - 1))` for `n ≥ 2`. -/
theorem inv_le_log_step (n : ℕ) (hn : 2 ≤ n) :
    ((n : ℝ))⁻¹ ≤ Real.log ((n : ℝ) / ((n - 1 : ℕ) : ℝ)) := by
  have hn_pos : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.mpr (by omega)
  have hnm1_pos : (0 : ℝ) < ((n - 1 : ℕ) : ℝ) := Nat.cast_pos.mpr (by omega)
  have hratio_pos : (0 : ℝ) < ((n - 1 : ℕ) : ℝ) / (n : ℝ) := by positivity
  have h1 := Real.log_le_sub_one_of_pos hratio_pos
  have hsub : ((n - 1 : ℕ) : ℝ) / (n : ℝ) - 1 = -((n : ℝ))⁻¹ := by
    have hcast : ((n - 1 : ℕ) : ℝ) = (n : ℝ) - 1 := by
      have : n - 1 + 1 = n := by omega
      have h' : (((n - 1 : ℕ) : ℝ) + 1) = (n : ℝ) := by exact_mod_cast this
      linarith
    rw [hcast]; field_simp [hn_pos.ne']; ring
  have hneg : Real.log ((n : ℝ) / ((n - 1 : ℕ) : ℝ)) = -Real.log (((n - 1 : ℕ) : ℝ) / (n : ℝ)) := by
    rw [Real.log_div hn_pos.ne' hnm1_pos.ne', Real.log_div hnm1_pos.ne' hn_pos.ne']
    ring
  rw [hneg]
  linarith

/-- **Exact Logarithmic Sandwich for Harmonic Numbers (`log(m + 1) ≤ H_m ≤ 1 + log m`):**
identifies the weight-2 Petersson–Habiro norm `‖q[m]_q‖_2²` with the logarithmic height `log m`
up to an additive constant in `[0, 1]`. -/
theorem harmonic_log_sandwich (m : ℕ) (hm : 1 ≤ m) :
    Real.log ((m + 1 : ℕ) : ℝ) ≤ harmonicNum m ∧ harmonicNum m ≤ 1 + Real.log (m : ℝ) := by
  induction m with
  | zero => omega
  | succ m ih =>
    cases m with
    | zero =>
      simp only [harmonicNum_succ, harmonicNum_zero, zero_add, Nat.cast_one, inv_one,
        Real.log_one, add_zero]
      constructor
      · have h := log_step_le_inv 1 (by omega)
        simpa using h
      · exact le_rfl
    | succ m' =>
      have ⟨hlo, hhi⟩ := ih (by omega)
      rw [harmonicNum_succ]
      constructor
      · have hstep := log_step_le_inv (m' + 2) (by omega)
        have hpos1 : (0 : ℝ) < ((m' + 2 : ℕ) : ℝ) := by positivity
        have hpos2 : (0 : ℝ) < ((m' + 3 : ℕ) : ℝ) := by positivity
        rw [Real.log_div hpos2.ne' hpos1.ne'] at hstep
        linarith
      · have hstep := inv_le_log_step (m' + 2) (by omega)
        have hpos1 : (0 : ℝ) < ((m' + 1 : ℕ) : ℝ) := by positivity
        have hpos2 : (0 : ℝ) < ((m' + 2 : ℕ) : ℝ) := by positivity
        have hsub : m' + 2 - 1 = m' + 1 := by omega
        rw [hsub, Real.log_div hpos2.ne' hpos1.ne'] at hstep
        linarith

/-- **Exact Weight-2 Habiro–Hecke Inner Product on `q[m]_q`:**
`⟨T_p^{(2)}(q[m]_q), q[m]_q⟩_2 = 2 H_{⌊m / p⌋}` for every `p ≥ 1` and `m : ℕ`. -/
theorem qPrimeHecke_weightTwo_qInt_inner (p m : ℕ) (hp : 1 ≤ p) :
    peterssonInner 2 (qPrimeHecke 2 p (Polynomial.X * qInt m)) (Polynomial.X * qInt m) =
      2 * harmonicNum (m / p) := by
  unfold qPrimeHecke
  rw [peterssonInner_add_left, qVerschiebung_petersson_adjoint 2 p hp,
      peterssonInner_symm 2 (Polynomial.X * qInt m), ← two_mul]
  congr 1
  unfold peterssonInner harmonicNum
  have hsmul : ∀ n : ℕ,
      (((p ^ (2 - 1) : ℕ) : ℤ) • qFrob p (Polynomial.X * qInt m)).coeff n =
        if p ∣ n then (p : ℤ) * (Polynomial.X * qInt m).coeff (n / p) else 0 := by
    intro n
    rw [Polynomial.coeff_smul, zsmul_eq_mul]
    simp only [Nat.reduceSub, pow_one]
    by_cases hpn : p ∣ n
    · rw [if_pos hpn]
      rcases hpn with ⟨d, rfl⟩
      rw [qFrob_coeff_mul p hp (Polynomial.X * qInt m) d, Nat.mul_div_cancel_left d (by omega)]
      simp
    · rw [if_neg hpn, qFrob_coeff_eq_zero_of_not_dvd p (Polynomial.X * qInt m) hpn, mul_zero]
  have hsupp : (((((p ^ (2 - 1) : ℕ) : ℤ) • qFrob p (Polynomial.X * qInt m)).support.erase 0)) =
      (Finset.Icc 1 m).image (fun d => p * d) := by
    ext n
    simp only [Finset.mem_erase, Polynomial.mem_support_iff, hsmul, Finset.mem_image, Finset.mem_Icc]
    constructor
    · rintro ⟨hn0, hne⟩
      by_cases hpn : p ∣ n
      · rw [if_pos hpn] at hne
        rcases hpn with ⟨d, rfl⟩
        rw [Nat.mul_div_cancel_left d (by omega), coeff_X_mul_qInt] at hne
        split_ifs at hne with hd
        · exact ⟨d, hd, rfl⟩
        · simp at hne
      · rw [if_neg hpn] at hne; exact absurd rfl hne
    · rintro ⟨d, hd, rfl⟩
      refine ⟨by nlinarith, ?_⟩
      rw [if_pos ⟨d, rfl⟩, Nat.mul_div_cancel_left d (by omega), coeff_X_mul_qInt, if_pos hd, mul_one]
      exact_mod_cast (show p ≠ 0 by omega)
  rw [hsupp, Finset.sum_image (fun a _ b _ h => Nat.eq_of_mul_eq_mul_left (by omega) h)]
  have hsub : Finset.Icc 1 (m / p) ⊆ Finset.Icc 1 m :=
    Finset.Icc_subset_Icc_right (Nat.div_le_self m p)
  rw [← Finset.sum_subset hsub]
  · refine Finset.sum_congr rfl fun d hd => ?_
    have hd_mem : 1 ≤ d ∧ d ≤ m / p := Finset.mem_Icc.mp hd
    have hdm : 1 ≤ d ∧ d ≤ m := ⟨hd_mem.1, le_trans hd_mem.2 (Nat.div_le_self m p)⟩
    have hpd : 1 ≤ p * d ∧ p * d ≤ m :=
      ⟨by nlinarith, le_trans (Nat.mul_le_mul_left p hd_mem.2) (Nat.mul_div_le m p)⟩
    rw [hsmul (p * d), if_pos ⟨d, rfl⟩, Nat.mul_div_cancel_left d (by omega),
        coeff_X_mul_qInt, if_pos hdm, coeff_X_mul_qInt, if_pos hpd]
    have hpR : (p : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
    have hdR : (d : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
    simp only [Nat.reduceSub, pow_one, mul_one, Int.cast_natCast, Int.cast_one, Nat.cast_mul]
    field_simp [hpR, hdR]
  · intro d hd hnot
    have hgt : m / p < d := by
      simp only [Finset.mem_Icc] at hd hnot; omega
    have hpd_gt : m < p * d := by
      have : m / p + 1 ≤ d := hgt
      have hlt : m < p * (m / p + 1) := by
        have hdm := Nat.div_add_mod m p
        have hmod := Nat.mod_lt m (by omega : 0 < p)
        nlinarith
      exact lt_of_lt_of_le hlt (Nat.mul_le_mul_left p this)
    rw [coeff_X_mul_qInt, if_neg (by omega)]
    simp

/-- **Exact Two-Sided Prime-Log Sandwich for the Weight-2 Habiro–Hecke Spectral Defect:**
for every `1 ≤ p ≤ m`,
`log((m + 1)/(⌊m/p⌋ + 1)) ≤ ‖q[m]_q‖_2² - (1/2) ⟨T_p^{(2)}(q[m]_q), q[m]_q⟩_2 ≤ log(m / ⌊m/p⌋)`. -/
theorem qPrimeHecke_weightTwo_qInt_defect_log_sandwich (p m : ℕ) (hp : 1 ≤ p) (hpm : p ≤ m) :
    let defect := peterssonNormSq 2 (Polynomial.X * qInt m) -
      (1 / 2 : ℝ) * peterssonInner 2 (qPrimeHecke 2 p (Polynomial.X * qInt m)) (Polynomial.X * qInt m)
    Real.log (((m + 1 : ℕ) : ℝ) / (((m / p : ℕ) + 1 : ℕ) : ℝ)) ≤ defect ∧
      defect ≤ Real.log ((m : ℝ) / ((m / p : ℕ) : ℝ)) := by
  intro defect
  have hdef : defect = harmonicNum m - harmonicNum (m / p) := by
    dsimp only [defect]
    rw [peterssonNormSq_weightTwo_qInt, qPrimeHecke_weightTwo_qInt_inner p m hp]
    ring
  rw [hdef]
  set r := m / p
  have hr_pos : 1 ≤ r := Nat.div_pos hpm (by omega)
  have hr_le : r ≤ m := Nat.div_le_self m p
  suffices hgen : ∀ k : ℕ,
      Real.log (((r + k + 1 : ℕ) : ℝ) / ((r + 1 : ℕ) : ℝ)) ≤ harmonicNum (r + k) - harmonicNum r ∧
      harmonicNum (r + k) - harmonicNum r ≤ Real.log (((r + k : ℕ) : ℝ) / (r : ℝ)) by
    have hk := hgen (m - r)
    rwa [Nat.add_sub_of_le hr_le] at hk
  intro k
  induction k with
  | zero =>
    have hrR : (0 : ℝ) < (r : ℝ) := Nat.cast_pos.mpr (by omega)
    simp [div_self hrR.ne']
  | succ k ih =>
    have hstep_lo := log_step_le_inv (r + k + 1) (by omega)
    have hstep_hi := inv_le_log_step (r + k + 1) (by omega)
    have hr0 : (0 : ℝ) < (r : ℝ) := Nat.cast_pos.mpr (by omega)
    have hr1 : (0 : ℝ) < ((r + 1 : ℕ) : ℝ) := by positivity
    have ha : (0 : ℝ) < ((r + k : ℕ) : ℝ) := by positivity
    have hb : (0 : ℝ) < ((r + k + 1 : ℕ) : ℝ) := by positivity
    have hc : (0 : ℝ) < ((r + k + 2 : ℕ) : ℝ) := by positivity
    have hsub : r + k + 1 - 1 = r + k := by omega
    rw [hsub, Real.log_div hb.ne' ha.ne'] at hstep_hi
    rw [Real.log_div hc.ne' hb.ne'] at hstep_lo
    have hsucc : r + (k + 1) = r + k + 1 := by omega
    rw [hsucc, harmonicNum_succ]
    constructor
    · rw [Real.log_div hc.ne' hr1.ne']
      rw [Real.log_div hb.ne' hr1.ne'] at ih
      linarith [ih.1]
    · rw [Real.log_div hb.ne' hr0.ne']
      rw [Real.log_div ha.ne' hr0.ne'] at ih
      linarith [ih.2]

/-- Sequence-level Habiro Frobenius `φ_m` on `ℕ → ℝ`: `(φ_m f)(n) = f(n / m)` if `m ∣ n`, else `0`. -/
def frobFun (m : ℕ) (f : ℕ → ℝ) (n : ℕ) : ℝ :=
  if m ∣ n then f (n / m) else 0

/-- Sequence-level Habiro Verschiebung `U_m` on `ℕ → ℝ`: `(U_m f)(n) = f(m * n)`. -/
def vershFun (m : ℕ) (f : ℕ → ℝ) (n : ℕ) : ℝ :=
  f (m * n)

/-- Sequence-level weight-`k` prime Habiro–Hecke operator `T_p^{(k)} = p^{k-1} φ_p + U_p`. -/
def heckeFun (k p : ℕ) (f : ℕ → ℝ) (n : ℕ) : ℝ :=
  ((p : ℝ) ^ (k - 1)) * frobFun p f n + vershFun p f n

/-- Infinitesimal generator of the Deninger `ℝ_{≥ 1}`-flow: `(D_log f)(n) = (log n) f(n)`. -/
noncomputable def deningerGen (f : ℕ → ℝ) (n : ℕ) : ℝ :=
  Real.log (n : ℝ) * f n

/-- Exponential Deninger scaling flow: `(e^{t D_log} f)(n) = n^t f(n)`. -/
noncomputable def deningerExpFlow (t : ℝ) (f : ℕ → ℝ) (n : ℕ) : ℝ :=
  (n : ℝ) ^ t * f n

/-- **Exact Bost–Connes Creation Commutation Relation:** `[D_log, φ_m] = +(log m) φ_m`. -/
theorem deningerGen_comm_frob (m n : ℕ) (hm : 1 ≤ m) (hn : 1 ≤ n) (f : ℕ → ℝ) :
    deningerGen (frobFun m f) n - frobFun m (deningerGen f) n =
      Real.log (m : ℝ) * frobFun m f n := by
  unfold deningerGen frobFun
  by_cases hmn : m ∣ n
  · rw [if_pos hmn, if_pos hmn]
    rcases hmn with ⟨d, rfl⟩
    have hd : 1 ≤ d := by
      rcases Nat.eq_zero_or_pos d with rfl | hpos
      · simp at hn
      · exact hpos
    rw [Nat.mul_div_cancel_left d (by omega), Nat.cast_mul,
        Real.log_mul (Nat.cast_ne_zero.mpr (by omega)) (Nat.cast_ne_zero.mpr (by omega))]
    ring
  · rw [if_neg hmn, if_neg hmn]; ring

/-- **Exact Bost–Connes Annihilation Commutation Relation:** `[D_log, U_m] = -(log m) U_m`. -/
theorem deningerGen_comm_versh (m n : ℕ) (hm : 1 ≤ m) (hn : 1 ≤ n) (f : ℕ → ℝ) :
    deningerGen (vershFun m f) n - vershFun m (deningerGen f) n =
      -(Real.log (m : ℝ)) * vershFun m f n := by
  unfold deningerGen vershFun
  dsimp only
  rw [Nat.cast_mul, Real.log_mul (Nat.cast_ne_zero.mpr (by omega)) (Nat.cast_ne_zero.mpr (by omega))]
  ring

/-- **Exact First Commutator with `T_p^{(k)}`:**
`[D_log, T_p^{(k)}] = (log p) (p^{k-1} φ_p - U_p)`. -/
theorem deningerGen_comm_hecke (k p n : ℕ) (hp : 1 ≤ p) (hn : 1 ≤ n) (f : ℕ → ℝ) :
    deningerGen (heckeFun k p f) n - heckeFun k p (deningerGen f) n =
      Real.log (p : ℝ) * (((p : ℝ) ^ (k - 1)) * frobFun p f n - vershFun p f n) := by
  unfold heckeFun
  have hf := deningerGen_comm_frob p n hp hn f
  have hv := deningerGen_comm_versh p n hp hn f
  unfold deningerGen at hf hv ⊢
  dsimp only
  linear_combination ((p : ℝ) ^ (k - 1)) * hf + hv

/-- **Exact Second Commutator Eigen-Equation:** `[D_log, [D_log, T_p^{(k)}]] = (log p)² T_p^{(k)}`. -/
theorem deningerGen_double_comm_hecke (k p n : ℕ) (hp : 1 ≤ p) (hn : 1 ≤ n) (f : ℕ → ℝ) :
    deningerGen (fun m => deningerGen (heckeFun k p f) m - heckeFun k p (deningerGen f) m) n -
      (deningerGen (heckeFun k p (deningerGen f)) n -
        heckeFun k p (deningerGen (deningerGen f)) n) =
      (Real.log (p : ℝ)) ^ 2 * heckeFun k p f n := by
  have h1 := deningerGen_comm_hecke k p n hp hn f
  have h2 := deningerGen_comm_hecke k p n hp hn (deningerGen f)
  have hf := deningerGen_comm_frob p n hp hn f
  have hv := deningerGen_comm_versh p n hp hn f
  unfold deningerGen at h1 h2 hf hv ⊢
  unfold heckeFun at h1 h2 ⊢
  have hdiff : Real.log (n : ℝ) * (Real.log (n : ℝ) * (((p : ℝ) ^ (k - 1)) * frobFun p f n + vershFun p f n) -
      (((p : ℝ) ^ (k - 1)) * frobFun p (fun m => Real.log (m : ℝ) * f m) n +
        vershFun p (fun m => Real.log (m : ℝ) * f m) n)) =
      Real.log (n : ℝ) * (Real.log (p : ℝ) * (((p : ℝ) ^ (k - 1)) * frobFun p f n - vershFun p f n)) := by
    rw [h1]
  rw [hdiff, h2]
  linear_combination (Real.log (p : ℝ) * ((p : ℝ) ^ (k - 1))) * hf - (Real.log (p : ℝ)) * hv

/-- **Exact Exponential Conjugation of Frobenius:** `e^{t D_log} φ_m e^{-t D_log} = m^t φ_m`. -/
theorem deningerExpFlow_conj_frob (t : ℝ) (m n : ℕ) (hm : 1 ≤ m) (hn : 1 ≤ n) (f : ℕ → ℝ) :
    deningerExpFlow t (frobFun m (deningerExpFlow (-t) f)) n = (m : ℝ) ^ t * frobFun m f n := by
  unfold deningerExpFlow frobFun
  by_cases hmn : m ∣ n
  · rw [if_pos hmn, if_pos hmn]
    rcases hmn with ⟨d, rfl⟩
    have hd : 1 ≤ d := by
      rcases Nat.eq_zero_or_pos d with rfl | hpos
      · simp at hn
      · exact hpos
    rw [Nat.mul_div_cancel_left d (by omega), Nat.cast_mul,
        Real.mul_rpow (Nat.cast_nonneg m) (Nat.cast_nonneg d)]
    have hd_pos : (0 : ℝ) < (d : ℝ) := Nat.cast_pos.mpr (by omega)
    have hcancel : (d : ℝ) ^ t * (d : ℝ) ^ (-t) = 1 := by
      rw [← Real.rpow_add hd_pos, add_neg_cancel, Real.rpow_zero]
    calc ((m : ℝ) ^ t * (d : ℝ) ^ t) * ((d : ℝ) ^ (-t) * f d)
        = (m : ℝ) ^ t * ((d : ℝ) ^ t * (d : ℝ) ^ (-t)) * f d := by ring
      _ = (m : ℝ) ^ t * f d := by rw [hcancel, mul_one]
  · rw [if_neg hmn, if_neg hmn]; ring

/-- **Exact Exponential Conjugation of Verschiebung:** `e^{t D_log} U_m e^{-t D_log} = m^{-t} U_m`. -/
theorem deningerExpFlow_conj_versh (t : ℝ) (m n : ℕ) (_hm : 1 ≤ m) (hn : 1 ≤ n) (f : ℕ → ℝ) :
    deningerExpFlow t (vershFun m (deningerExpFlow (-t) f)) n = (m : ℝ) ^ (-t) * vershFun m f n := by
  unfold deningerExpFlow vershFun
  dsimp only
  rw [Nat.cast_mul, Real.mul_rpow (Nat.cast_nonneg m) (Nat.cast_nonneg n)]
  have hn_pos : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.mpr (by omega)
  have hcancel : (n : ℝ) ^ t * (n : ℝ) ^ (-t) = 1 := by
    rw [← Real.rpow_add hn_pos, add_neg_cancel, Real.rpow_zero]
  calc (n : ℝ) ^ t * (((m : ℝ) ^ (-t) * (n : ℝ) ^ (-t)) * f (m * n))
      = (m : ℝ) ^ (-t) * ((n : ℝ) ^ t * (n : ℝ) ^ (-t)) * f (m * n) := by ring
    _ = (m : ℝ) ^ (-t) * f (m * n) := by rw [hcancel, mul_one]

/-- **Exact Weight-`k` Unitary Intertwining Law:**
`e^{-((k-1)/2) D_log} ∘ T_p^{(k)} ∘ e^{+((k-1)/2) D_log} = √(p^{k-1}) · T_p^{(1)}`
for every weight `k`, integer `p ≥ 1`, mode `n ≥ 1`, and sequence `f : ℕ → ℝ`. -/
theorem deningerExpFlow_intertwines_weight_k_hecke (k p n : ℕ) (f : ℕ → ℝ)
    (hp : 1 ≤ p) (hn : 1 ≤ n) :
    deningerExpFlow (-(((k - 1 : ℕ) : ℝ) / 2))
      (heckeFun k p (deningerExpFlow ((((k - 1 : ℕ) : ℝ) / 2)) f)) n =
      Real.sqrt ((p : ℝ) ^ (k - 1)) * heckeFun 1 p f n := by
  set t : ℝ := (((k - 1 : ℕ) : ℝ) / 2)
  have hnt : -(-t) = t := neg_neg t
  have hf := deningerExpFlow_conj_frob (-t) p n hp hn f
  have hv := deningerExpFlow_conj_versh (-t) p n hp hn f
  rw [hnt] at hf hv
  have hp_pos : (0 : ℝ) < (p : ℝ) := Nat.cast_pos.mpr (by omega)
  have hsqrt : Real.sqrt ((p : ℝ) ^ (k - 1)) = (p : ℝ) ^ t := by
    rw [Real.sqrt_eq_rpow, ← Real.rpow_natCast (p : ℝ) (k - 1),
        ← Real.rpow_mul hp_pos.le]
    congr 1; dsimp only [t]; ring
  have hmul_p : (p : ℝ) ^ (k - 1) * (p : ℝ) ^ (-t) = (p : ℝ) ^ t := by
    rw [← Real.rpow_natCast (p : ℝ) (k - 1), ← Real.rpow_add hp_pos]
    congr 1; dsimp only [t]; ring
  unfold heckeFun at ⊢
  simp only [Nat.sub_self, pow_zero, one_mul]
  change (n : ℝ) ^ (-t) * (((p : ℝ) ^ (k - 1)) * frobFun p (deningerExpFlow t f) n +
      vershFun p (deningerExpFlow t f) n) = _
  rw [mul_add, ← mul_assoc, mul_comm ((n : ℝ) ^ (-t)) ((p : ℝ) ^ (k - 1)), mul_assoc]
  have h1 : (n : ℝ) ^ (-t) * frobFun p (deningerExpFlow t f) n = (p : ℝ) ^ (-t) * frobFun p f n := hf
  have h2 : (n : ℝ) ^ (-t) * vershFun p (deningerExpFlow t f) n = (p : ℝ) ^ t * vershFun p f n := hv
  rw [h1, h2, ← mul_assoc, hmul_p, hsqrt]
  ring

/-- Prime-sieve orthogonal projection `Π_S`: zeroes every Fourier mode divisible by any `p ∈ S`. -/
def sieveProj (S : Finset ℕ) (f : ℕ → ℝ) (n : ℕ) : ℝ :=
  if ∀ p ∈ S, ¬ p ∣ n then f n else 0

/-- Exact idempotence `Π_S ∘ Π_S = Π_S`. -/
theorem sieveProj_idempotent (S : Finset ℕ) (f : ℕ → ℝ) :
    sieveProj S (sieveProj S f) = sieveProj S f := by
  ext n
  unfold sieveProj
  split_ifs <;> rfl

/-- Exact commutativity `Π_{S₁} ∘ Π_{S₂} = Π_{S₂} ∘ Π_{S₁}`. -/
theorem sieveProj_comm (S₁ S₂ : Finset ℕ) (f : ℕ → ℝ) :
    sieveProj S₁ (sieveProj S₂ f) = sieveProj S₂ (sieveProj S₁ f) := by
  ext n
  unfold sieveProj
  split_ifs <;> rfl

/-- Single-prime factorization `Π_{insert p S} = (I - P_p) ∘ Π_S` where `P_p = φ_p ∘ U_p`. -/
theorem sieveProj_insert (p : ℕ) (_hp : 1 ≤ p) (S : Finset ℕ) (f : ℕ → ℝ) (n : ℕ) :
    sieveProj (insert p S) f n =
      sieveProj S f n - frobFun p (vershFun p (sieveProj S f)) n := by
  unfold sieveProj frobFun vershFun
  by_cases hpn : p ∣ n
  · rw [if_pos hpn, Nat.mul_div_cancel' hpn]
    have hnot : ¬ ∀ q ∈ insert p S, ¬ q ∣ n := fun h => h p (Finset.mem_insert_self p S) hpn
    rw [if_neg hnot, sub_self]
  · rw [if_neg hpn, sub_zero]
    have hiff : (∀ q ∈ insert p S, ¬ q ∣ n) ↔ (∀ q ∈ S, ¬ q ∣ n) := by
      simp [hpn]
    by_cases hS : ∀ q ∈ S, ¬ q ∣ n
    · rw [if_pos (hiff.mpr hS), if_pos hS]
    · rw [if_neg (fun h => hS (hiff.mp h)), if_neg hS]

/-- **Exact Weighted Pythagorean Sieve Identity on Any Finite Cutoff `N` and Weight `w : ℕ → ℝ`:**
`∑_{n=1}^N w(n) (Π_S f)(n)² + ∑_{n=1}^N w(n) (f(n) - (Π_S f)(n))² = ∑_{n=1}^N w(n) f(n)²`. -/
theorem sieveProj_pythagorean (S : Finset ℕ) (w f : ℕ → ℝ) (N : ℕ) :
    (∑ n ∈ Finset.Icc 1 N, w n * (sieveProj S f n) ^ 2) +
      (∑ n ∈ Finset.Icc 1 N, w n * (f n - sieveProj S f n) ^ 2) =
      ∑ n ∈ Finset.Icc 1 N, w n * (f n) ^ 2 := by
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun n _ => ?_
  unfold sieveProj
  split_ifs <;> ring

private theorem prime_coprime_prod_of_not_mem (p : ℕ) (hp : Nat.Prime p) (T : Finset ℕ)
    (hT : ∀ q ∈ T, Nat.Prime q) (hpT : p ∉ T) :
    Nat.Coprime p (∏ q ∈ T, q) := by
  refine Nat.Coprime.prod_right fun q hq => ?_
  have hne : p ≠ q := fun h => hpT (h ▸ hq)
  exact (Nat.coprime_primes hp (hT q hq)).mpr hne

/-- **Exact Prime-Set Euler-Sieve Möbius Inclusion–Exclusion Formula:**
for any finite set `S` of primes,
`Π_S f n = ∑_{T ⊆ S} (-1)^{|T|} (if (∏_{p ∈ T} p) ∣ n then f n else 0)`. -/
theorem sieveProj_inclusion_exclusion_finset (S : Finset ℕ) (f : ℕ → ℝ) (n : ℕ)
    (hS : ∀ p ∈ S, Nat.Prime p) :
    sieveProj S f n =
      ∑ T ∈ S.powerset, ((-1 : ℝ) ^ T.card) * (if (∏ p ∈ T, p) ∣ n then f n else 0) := by
  classical
  induction S using Finset.induction_on with
  | empty =>
    simp [sieveProj]
  | insert p S hpS ih =>
    have hp : Nat.Prime p := hS p (Finset.mem_insert_self p S)
    have hS' : ∀ q ∈ S, Nat.Prime q := fun q hq => hS q (Finset.mem_insert_of_mem hq)
    rw [Finset.powerset_insert, Finset.sum_union]
    · rw [Finset.sum_image]
      · have hsecond :
            ∑ T ∈ S.powerset,
              ((-1 : ℝ) ^ (insert p T).card) * (if (∏ q ∈ insert p T, q) ∣ n then f n else 0) =
            -(if p ∣ n then
                ∑ T ∈ S.powerset, ((-1 : ℝ) ^ T.card) * (if (∏ q ∈ T, q) ∣ n then f n else 0)
              else 0) := by
          by_cases hpn : p ∣ n
          · rw [if_pos hpn, ← Finset.sum_neg_distrib]
            refine Finset.sum_congr rfl fun T hT => ?_
            have hTsub : T ⊆ S := Finset.mem_powerset.mp hT
            have hpT : p ∉ T := fun h => hpS (hTsub h)
            have hcop := prime_coprime_prod_of_not_mem p hp T (fun q hq => hS' q (hTsub hq)) hpT
            have hmul_iff : (p * ∏ q ∈ T, q) ∣ n ↔ (∏ q ∈ T, q) ∣ n :=
              ⟨fun h => dvd_trans (dvd_mul_left _ p) h,
               fun h => hcop.mul_dvd_of_dvd_of_dvd hpn h⟩
            rw [Finset.card_insert_of_notMem hpT, Finset.prod_insert hpT, pow_succ]
            simp only [hmul_iff]
            ring
          · rw [if_neg hpn, neg_zero]
            refine Finset.sum_eq_zero fun T hT => ?_
            have hTsub : T ⊆ S := Finset.mem_powerset.mp hT
            have hpT : p ∉ T := fun h => hpS (hTsub h)
            rw [Finset.prod_insert hpT]
            have hndvd : ¬ (p * ∏ q ∈ T, q) ∣ n := fun h => hpn (dvd_trans (dvd_mul_right p _) h)
            rw [if_neg hndvd, mul_zero]
        rw [hsecond, ← ih hS']
        rw [sieveProj_insert p hp.one_le S f n]
        unfold frobFun vershFun
        by_cases hpn : p ∣ n
        · rw [if_pos hpn, if_pos hpn, Nat.mul_div_cancel' hpn]; ring
        · rw [if_neg hpn, if_neg hpn]; ring
      · intro T₁ hT₁ T₂ hT₂ heq
        have hp1 : p ∉ T₁ := fun h => hpS (Finset.mem_powerset.mp hT₁ h)
        have hp2 : p ∉ T₂ := fun h => hpS (Finset.mem_powerset.mp hT₂ h)
        ext x
        have hmem := Finset.ext_iff.mp heq x
        simp only [Finset.mem_insert] at hmem
        constructor <;> intro hx
        · have hne : x ≠ p := fun h => hp1 (h ▸ hx)
          exact (hmem.mp (Or.inr hx)).resolve_left hne
        · have hne : x ≠ p := fun h => hp2 (h ▸ hx)
          exact (hmem.mpr (Or.inr hx)).resolve_left hne
    · rw [Finset.disjoint_left]
      intro T hT1 hT2
      rcases Finset.mem_image.mp hT2 with ⟨U, _, rfl⟩
      exact hpS (Finset.mem_powerset.mp hT1 (Finset.mem_insert_self p U))

end WeightTwoHeightAndBostConnesLadder

/-! ## Part IV — Continuous Mellin–Petersson Flow, Eigenform Telescoping, Behrend Spheres & Iterated Theta-Lift Wall -/

section DeningerMellinFlow

/-- Archimedean Deninger wave associated to `f ∈ ℤ[q]`:
`deningerWave f t = ∑_{n ≥ 1} f_n² e^{-n t}`. -/
noncomputable def deningerWave (f : ℤ[X]) (t : ℝ) : ℝ :=
  ∑ n ∈ f.support.erase 0, (f.coeff n : ℝ) ^ 2 * Real.exp (-(n : ℝ) * t)

/-- Continuous multiplicative `ℝ_{> 0}`-flow on waves: `(Φ_λ E)(t) = E(λ t)`. -/
def deningerFlow (lam : ℝ) (E : ℝ → ℝ) (t : ℝ) : ℝ := E (lam * t)

/-- Continuous multiplicative semigroup law: `Φ_{λ₁} (Φ_{λ₂} E) = Φ_{λ₁ λ₂} E`. -/
theorem deningerFlow_comp (lam₁ lam₂ : ℝ) (E : ℝ → ℝ) (t : ℝ) :
    deningerFlow lam₁ (deningerFlow lam₂ E) t = deningerFlow (lam₁ * lam₂) E t := by
  unfold deningerFlow
  congr 1; ring

theorem deningerFlow_one (E : ℝ → ℝ) : deningerFlow 1 E = E := by
  ext t; simp [deningerFlow]

/-- **Exact Integer Sampling Recovers Habiro Frobenius `φ_m`:**
for every integer `m ≥ 1` and `f ∈ ℤ[q]`, `deningerWave (qFrob m f) = Φ_m (deningerWave f)`. -/
theorem deningerWave_qFrob_eq_deningerFlow (m : ℕ) (hm : 1 ≤ m) (f : ℤ[X]) (t : ℝ) :
    deningerWave (qFrob m f) t = deningerFlow (m : ℝ) (deningerWave f) t := by
  have hm_pos : 0 < m := by omega
  have hinj : Set.InjOn (fun n : ℕ => m * n) ((f.support.erase 0) : Set ℕ) := by
    intro x _ y _ hxy
    exact Nat.eq_of_mul_eq_mul_left hm_pos hxy
  have hsupp : (qFrob m f).support.erase 0 = (f.support.erase 0).image (fun n => m * n) := by
    ext r
    simp only [Finset.mem_erase, Polynomial.mem_support_iff, Finset.mem_image]
    constructor
    · rintro ⟨hr0, hrc⟩
      by_cases hdvd : m ∣ r
      · rcases hdvd with ⟨n, rfl⟩
        rw [qFrob_coeff_mul m hm f n] at hrc
        refine ⟨n, ⟨?_, hrc⟩, rfl⟩
        intro hn0; subst hn0; simp at hr0
      · exfalso
        exact hrc (qFrob_coeff_eq_zero_of_not_dvd m f hdvd)
    · rintro ⟨n, ⟨hn0, hnc⟩, rfl⟩
      exact ⟨Nat.mul_ne_zero (by omega) hn0, by rwa [qFrob_coeff_mul m hm f n]⟩
  unfold deningerWave deningerFlow
  rw [hsupp, Finset.sum_image hinj]
  refine Finset.sum_congr rfl fun n _ => ?_
  rw [qFrob_coeff_mul m hm f n, Nat.cast_mul]
  congr 2
  ring

/-- Exact continuous `λ^{-s}` Mellin scaling under the Deninger flow `Φ_λ` (`λ > 0`). -/
theorem deningerFlow_mellin_scaling (lam s : ℝ) (hlam : 0 < lam) (E : ℝ → ℝ) :
    (∫ t in Set.Ioi (0 : ℝ), deningerFlow lam E t * t ^ (s - 1)) =
      lam ^ (-s) * ∫ u in Set.Ioi (0 : ℝ), E u * u ^ (s - 1) := by
  have hcomp := MeasureTheory.integral_comp_mul_left_Ioi
    (fun u : ℝ => E u * u ^ (s - 1)) 0 hlam
  rw [mul_zero, smul_eq_mul] at hcomp
  have hrew : (∫ x in Set.Ioi (0 : ℝ), E (lam * x) * (lam * x) ^ (s - 1)) =
      lam ^ (s - 1) * ∫ x in Set.Ioi (0 : ℝ), deningerFlow lam E x * x ^ (s - 1) := by
    rw [← MeasureTheory.integral_const_mul]
    refine MeasureTheory.setIntegral_congr_fun measurableSet_Ioi fun x hx => ?_
    have hx_pos : (0 : ℝ) < x := hx
    unfold deningerFlow
    rw [Real.mul_rpow hlam.le hx_pos.le]
    ring
  rw [hrew] at hcomp
  have hne : lam ^ (s - 1) ≠ 0 := (Real.rpow_pos_of_pos hlam _).ne'
  have hexp : lam ^ (-s) = (lam ^ (s - 1))⁻¹ * lam⁻¹ := by
    rw [← Real.rpow_neg hlam.le, ← Real.rpow_neg_one lam, ← Real.rpow_add hlam]
    congr 1; ring
  calc
    ∫ t in Set.Ioi (0 : ℝ), deningerFlow lam E t * t ^ (s - 1)
      = (lam ^ (s - 1))⁻¹ * (lam ^ (s - 1) *
          ∫ t in Set.Ioi (0 : ℝ), deningerFlow lam E t * t ^ (s - 1)) := by
        rw [inv_mul_cancel_left₀ hne]
    _ = (lam ^ (s - 1))⁻¹ * (lam⁻¹ * ∫ u in Set.Ioi (0 : ℝ), E u * u ^ (s - 1)) := by
        rw [hcomp]
    _ = lam ^ (-s) * ∫ u in Set.Ioi (0 : ℝ), E u * u ^ (s - 1) := by
        rw [hexp, mul_assoc]

/-- Exact single-mode Mellin–Gamma integral: for `a > 0` and `s > 0`,
`∫_0^∞ exp(-a t) t^{s - 1} dt = Γ(s) / a^s`. -/
theorem integral_exp_neg_mul_rpow_Ioi (a s : ℝ) (ha : 0 < a) (hs : 0 < s) :
    (∫ t in Set.Ioi (0 : ℝ), Real.exp (-a * t) * t ^ (s - 1)) = Real.Gamma s / a ^ s := by
  have hscale := deningerFlow_mellin_scaling a s ha (fun u => Real.exp (-u))
  have hlam : (fun t => deningerFlow a (fun u => Real.exp (-u)) t * t ^ (s - 1)) =
      (fun t => Real.exp (-a * t) * t ^ (s - 1)) := by
    ext t; simp only [deningerFlow, neg_mul]
  rw [hlam, ← Real.Gamma_eq_integral hs, Real.rpow_neg ha.le] at hscale
  rw [hscale, div_eq_mul_inv, mul_comm]

/-- Integrability of a single exponential mode `exp(-a t) t^{s - 1}` on `(0, ∞)` for `a, s > 0`. -/
theorem integrableOn_exp_neg_mul_rpow_Ioi (a s : ℝ) (ha : 0 < a) (hs : 0 < s) :
    IntegrableOn (fun t : ℝ => Real.exp (-a * t) * t ^ (s - 1)) (Set.Ioi 0) := by
  have hG := Real.GammaIntegral_convergent hs
  have hcomp : IntegrableOn (fun t : ℝ => Real.exp (-(a * t)) * (a * t) ^ (s - 1)) (Set.Ioi 0) := by
    have h0 := (MeasureTheory.integrableOn_Ioi_comp_mul_left_iff
      (fun u : ℝ => Real.exp (-u) * u ^ (s - 1)) 0 ha).mpr (by simpa [mul_zero] using hG)
    exact h0
  have hconst := hcomp.const_mul (a ^ (-(s - 1)))
  refine hconst.congr (MeasureTheory.ae_restrict_of_forall_mem measurableSet_Ioi fun t ht => ?_)
  dsimp only
  have ht_pos : (0 : ℝ) < t := ht
  rw [Real.mul_rpow ha.le ht_pos.le]
  have hne : a ^ (s - 1) ≠ 0 := (Real.rpow_pos_of_pos ha _).ne'
  have hcancel : a ^ (-(s - 1)) * a ^ (s - 1) = 1 := by
    rw [Real.rpow_neg ha.le, inv_mul_cancel₀ hne]
  have hneg : -(a * t) = -a * t := by ring
  rw [hneg]
  calc
    a ^ (-(s - 1)) * (Real.exp (-a * t) * (a ^ (s - 1) * t ^ (s - 1)))
      = (a ^ (-(s - 1)) * a ^ (s - 1)) * (Real.exp (-a * t) * t ^ (s - 1)) := by ring
    _ = Real.exp (-a * t) * t ^ (s - 1) := by rw [hcancel, one_mul]

/-- **Exact Mellin–Petersson Parseval Identity:**
for every weight `k : ℕ`, shift `σ : ℝ` with `s = (k - 1) + σ > 0`, and `f ∈ ℤ[q]`:
`(Γ(s))⁻¹ ∫_0^∞ deningerWave(f, t) · t^{s - 1} dt = ‖f‖_{k, σ}²`. -/
theorem deningerWave_mellin_eq_peterssonNormSqShift (k : ℕ) (σ : ℝ)
    (hs : 0 < ((k - 1 : ℕ) : ℝ) + σ) (f : ℤ[X]) :
    (Real.Gamma (((k - 1 : ℕ) : ℝ) + σ))⁻¹ *
      (∫ t in Set.Ioi (0 : ℝ), deningerWave f t * t ^ ((((k - 1 : ℕ) : ℝ) + σ) - 1)) =
      peterssonNormSqShift k σ f := by
  set s : ℝ := ((k - 1 : ℕ) : ℝ) + σ
  have hGpos : 0 < Real.Gamma s := Real.Gamma_pos_of_pos hs
  have hGne : Real.Gamma s ≠ 0 := hGpos.ne'
  have hfun : (fun t : ℝ => deningerWave f t * t ^ (s - 1)) =
      (fun t : ℝ => ∑ n ∈ f.support.erase 0,
        (f.coeff n : ℝ) ^ 2 * (Real.exp (-(n : ℝ) * t) * t ^ (s - 1))) := by
    ext t
    unfold deningerWave
    rw [Finset.sum_mul]
    refine Finset.sum_congr rfl fun n _ => by ring
  rw [hfun, MeasureTheory.integral_finsetSum]
  · rw [Finset.mul_sum]
    unfold peterssonNormSqShift
    refine Finset.sum_congr rfl fun n hn => ?_
    have hn_pos : (0 : ℝ) < (n : ℝ) :=
      Nat.cast_pos.mpr (Nat.pos_of_ne_zero (Finset.ne_of_mem_erase hn))
    rw [MeasureTheory.integral_const_mul, integral_exp_neg_mul_rpow_Ioi (n : ℝ) s hn_pos hs]
    have hmul : (Real.Gamma s)⁻¹ * ((f.coeff n : ℝ) ^ 2 * (Real.Gamma s / (n : ℝ) ^ s)) =
        (f.coeff n : ℝ) ^ 2 / (n : ℝ) ^ s := by
      field_simp [hGne]
    exact hmul
  · intro n hn
    have hn_pos : (0 : ℝ) < (n : ℝ) :=
      Nat.cast_pos.mpr (Nat.pos_of_ne_zero (Finset.ne_of_mem_erase hn))
    exact (integrableOn_exp_neg_mul_rpow_Ioi (n : ℝ) s hn_pos hs).const_mul _

end DeningerMellinFlow

section EigenformTelescoping

/-- **Exact Single-`p`-Ray Telescoping Identity:**
for any real Hecke recurrence `λ a_0 = a_1`, `λ a_{j+1} = a_{j+2} + q a_j` (`q > 0`) and `R ≥ 1`,
`R(R) + R(R - 1) = λ · E(R)` where `R(M) = ∑_{j < M} a_j a_{j+1} / q^j` and
`E(M) = ∑_{j < M} a_j² / q^j`. -/
theorem hecke_single_ray_telescoping (q lam : ℝ) (hq : 0 < q) (a : ℕ → ℝ)
    (h0 : lam * a 0 = a 1) (hrec : ∀ j : ℕ, lam * a (j + 1) = a (j + 2) + q * a j) :
    ∀ R : ℕ, 1 ≤ R →
      (∑ j ∈ Finset.range R, a j * a (j + 1) / q ^ j) +
      (∑ j ∈ Finset.range (R - 1), a j * a (j + 1) / q ^ j) =
        lam * ∑ j ∈ Finset.range R, (a j) ^ 2 / q ^ j := by
  intro R hR
  obtain ⟨M, rfl⟩ : ∃ M, R = M + 1 := ⟨R - 1, by omega⟩
  rw [Nat.add_sub_cancel, Finset.sum_range_succ' _ M, Finset.sum_range_succ' _ M]
  have hq_ne : q ≠ 0 := hq.ne'
  have hstep : ∀ j ∈ Finset.range M,
      a (j + 1) * a (j + 2) / q ^ (j + 1) + a j * a (j + 1) / q ^ j =
        lam * ((a (j + 1)) ^ 2 / q ^ (j + 1)) := by
    intro j _
    have hqpow' : q ^ j ≠ 0 := pow_ne_zero j hq_ne
    have hr : a (j + 2) = lam * a (j + 1) - q * a j := by linarith [hrec j]
    rw [hr, pow_succ]
    field_simp [hq_ne, hqpow']
    ring
  have hbase : a 0 * a 1 / q ^ 0 = lam * ((a 0) ^ 2 / q ^ 0) := by
    simp only [pow_zero, div_one]
    rw [← h0]; ring
  rw [mul_add, Finset.mul_sum]
  calc
    (∑ j ∈ Finset.range M, a (j + 1) * a (j + 2) / q ^ (j + 1)) + a 0 * a 1 / q ^ 0 +
        ∑ j ∈ Finset.range M, a j * a (j + 1) / q ^ j
      = (∑ j ∈ Finset.range M,
          (a (j + 1) * a (j + 2) / q ^ (j + 1) + a j * a (j + 1) / q ^ j)) +
        a 0 * a 1 / q ^ 0 := by
          rw [Finset.sum_add_distrib]; ring
    _ = (∑ j ∈ Finset.range M, lam * ((a (j + 1)) ^ 2 / q ^ (j + 1))) +
        lam * ((a 0) ^ 2 / q ^ 0) := by
          rw [Finset.sum_congr rfl hstep, hbase]

/-- Cauchy–Schwarz bound for the cross-sum `|∑_{j < M} a_j a_{j+1} / q^j| ≤ √q √(E(M)) √(E(M + 1))`. -/
theorem hecke_single_ray_cross_le (q : ℝ) (hq : 0 < q) (a : ℕ → ℝ) (M : ℕ) :
    |∑ j ∈ Finset.range M, a j * a (j + 1) / q ^ j| ≤
      Real.sqrt q *
        Real.sqrt (∑ j ∈ Finset.range M, (a j) ^ 2 / q ^ j) *
        Real.sqrt (∑ j ∈ Finset.range (M + 1), (a j) ^ 2 / q ^ j) := by
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.range M)
    (fun j => |a j| / Real.sqrt (q ^ j))
    (fun j => |a (j + 1)| / Real.sqrt (q ^ j))
  have hS1 : ∑ j ∈ Finset.range M, (|a j| / Real.sqrt (q ^ j)) ^ 2 =
      ∑ j ∈ Finset.range M, (a j) ^ 2 / q ^ j := by
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [div_pow, sq_abs, Real.sq_sqrt (pow_pos hq j).le]
  have hS2 : ∑ j ∈ Finset.range M, (|a (j + 1)| / Real.sqrt (q ^ j)) ^ 2 ≤
      q * ∑ j ∈ Finset.range (M + 1), (a j) ^ 2 / q ^ j := by
    rw [Finset.sum_range_succ' _ M, mul_add, Finset.mul_sum]
    have h0_nn : 0 ≤ q * ((a 0) ^ 2 / q ^ 0) := by positivity
    suffices h : ∑ j ∈ Finset.range M, (|a (j + 1)| / Real.sqrt (q ^ j)) ^ 2 =
        ∑ j ∈ Finset.range M, q * ((a (j + 1)) ^ 2 / q ^ (j + 1)) by linarith
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [div_pow, sq_abs, Real.sq_sqrt (pow_pos hq j).le, pow_succ]
    have hq_ne : q ≠ 0 := hq.ne'
    have hqj_ne : q ^ j ≠ 0 := pow_ne_zero j hq_ne
    field_simp [hq_ne, hqj_ne]
    ring
  have hE1_nn : 0 ≤ ∑ j ∈ Finset.range M, (a j) ^ 2 / q ^ j :=
    Finset.sum_nonneg fun j _ => div_nonneg (sq_nonneg _) (pow_pos hq j).le
  have hE2_nn : 0 ≤ ∑ j ∈ Finset.range (M + 1), (a j) ^ 2 / q ^ j :=
    Finset.sum_nonneg fun j _ => div_nonneg (sq_nonneg _) (pow_pos hq j).le
  have habs_le : |∑ j ∈ Finset.range M, a j * a (j + 1) / q ^ j| ≤
      ∑ j ∈ Finset.range M, (|a j| / Real.sqrt (q ^ j)) * (|a (j + 1)| / Real.sqrt (q ^ j)) := by
    refine le_trans (Finset.abs_sum_le_sum_abs _ _) (Finset.sum_le_sum fun j _ => ?_)
    rw [abs_div, abs_mul, abs_of_pos (pow_pos hq j)]
    have hmul : Real.sqrt (q ^ j) * Real.sqrt (q ^ j) = q ^ j :=
      Real.mul_self_sqrt (pow_pos hq j).le
    rw [div_mul_div_comm, hmul]
  have hprod_nn : 0 ≤ ∑ j ∈ Finset.range M,
      (|a j| / Real.sqrt (q ^ j)) * (|a (j + 1)| / Real.sqrt (q ^ j)) :=
    Finset.sum_nonneg fun j _ => mul_nonneg (div_nonneg (abs_nonneg _) (Real.sqrt_nonneg _))
      (div_nonneg (abs_nonneg _) (Real.sqrt_nonneg _))
  have hsq : (∑ j ∈ Finset.range M,
      (|a j| / Real.sqrt (q ^ j)) * (|a (j + 1)| / Real.sqrt (q ^ j))) ^ 2 ≤
      (Real.sqrt q * Real.sqrt (∑ j ∈ Finset.range M, (a j) ^ 2 / q ^ j) *
        Real.sqrt (∑ j ∈ Finset.range (M + 1), (a j) ^ 2 / q ^ j)) ^ 2 := by
    rw [hS1] at hcs
    calc
      (∑ j ∈ Finset.range M,
          (|a j| / Real.sqrt (q ^ j)) * (|a (j + 1)| / Real.sqrt (q ^ j))) ^ 2
        ≤ (∑ j ∈ Finset.range M, (a j) ^ 2 / q ^ j) *
            (∑ j ∈ Finset.range M, (|a (j + 1)| / Real.sqrt (q ^ j)) ^ 2) := hcs
      _ ≤ (∑ j ∈ Finset.range M, (a j) ^ 2 / q ^ j) *
            (q * ∑ j ∈ Finset.range (M + 1), (a j) ^ 2 / q ^ j) :=
          mul_le_mul_of_nonneg_left hS2 hE1_nn
      _ = (Real.sqrt q * Real.sqrt (∑ j ∈ Finset.range M, (a j) ^ 2 / q ^ j) *
            Real.sqrt (∑ j ∈ Finset.range (M + 1), (a j) ^ 2 / q ^ j)) ^ 2 := by
          rw [mul_pow, mul_pow, Real.sq_sqrt hq.le, Real.sq_sqrt hE1_nn, Real.sq_sqrt hE2_nn]
          ring
  refine le_trans habs_le ?_
  have hrhs_nn : 0 ≤ Real.sqrt q * Real.sqrt (∑ j ∈ Finset.range M, (a j) ^ 2 / q ^ j) *
      Real.sqrt (∑ j ∈ Finset.range (M + 1), (a j) ^ 2 / q ^ j) := by positivity
  nlinarith [sq_nonneg ((∑ j ∈ Finset.range M,
      (|a j| / Real.sqrt (q ^ j)) * (|a (j + 1)| / Real.sqrt (q ^ j))) -
      (Real.sqrt q * Real.sqrt (∑ j ∈ Finset.range M, (a j) ^ 2 / q ^ j) *
        Real.sqrt (∑ j ∈ Finset.range (M + 1), (a j) ^ 2 / q ^ j)))]

/-- **Exact Single-`p`-Ray Cauchy–Schwarz Deligne–Ramanujan Bound:**
for every real Hecke recurrence (`q > 0`, `R ≥ 2`, `E(R) > 0`):
`|λ| ≤ √q · (√(E(R + 1)) / √(E(R)) + √(E(R - 1)) / √(E(R)))`. -/
theorem hecke_single_ray_cauchy_schwarz_ramanujan_bound (q lam : ℝ) (hq : 0 < q) (R : ℕ)
    (hR : 2 ≤ R) (a : ℕ → ℝ) (h0 : lam * a 0 = a 1)
    (hrec : ∀ j : ℕ, lam * a (j + 1) = a (j + 2) + q * a j)
    (hpos : 0 < ∑ j ∈ Finset.range R, (a j) ^ 2 / q ^ j) :
    |lam| ≤ Real.sqrt q *
      (Real.sqrt (∑ j ∈ Finset.range (R + 1), (a j) ^ 2 / q ^ j) /
        Real.sqrt (∑ j ∈ Finset.range R, (a j) ^ 2 / q ^ j) +
       Real.sqrt (∑ j ∈ Finset.range (R - 1), (a j) ^ 2 / q ^ j) /
        Real.sqrt (∑ j ∈ Finset.range R, (a j) ^ 2 / q ^ j)) := by
  have htel := hecke_single_ray_telescoping q lam hq a h0 hrec R (by omega)
  have hcs1 := hecke_single_ray_cross_le q hq a R
  have hcs2 := hecke_single_ray_cross_le q hq a (R - 1)
  have hRsub : R - 1 + 1 = R := by omega
  rw [hRsub] at hcs2
  set ER := ∑ j ∈ Finset.range R, (a j) ^ 2 / q ^ j
  set ERp := ∑ j ∈ Finset.range (R + 1), (a j) ^ 2 / q ^ j
  set ERm := ∑ j ∈ Finset.range (R - 1), (a j) ^ 2 / q ^ j
  have hsER : 0 < Real.sqrt ER := Real.sqrt_pos.mpr hpos
  have habs : |lam| * ER ≤
      Real.sqrt q * Real.sqrt ER * (Real.sqrt ERp + Real.sqrt ERm) := by
    have h1 : |lam| * ER = |lam * ER| := by rw [abs_mul, abs_of_pos hpos]
    rw [h1, ← htel]
    calc
      |(∑ j ∈ Finset.range R, a j * a (j + 1) / q ^ j) +
          ∑ j ∈ Finset.range (R - 1), a j * a (j + 1) / q ^ j|
        ≤ |∑ j ∈ Finset.range R, a j * a (j + 1) / q ^ j| +
          |∑ j ∈ Finset.range (R - 1), a j * a (j + 1) / q ^ j| := abs_add_le _ _
      _ ≤ Real.sqrt q * Real.sqrt ER * Real.sqrt ERp +
          Real.sqrt q * Real.sqrt ERm * Real.sqrt ER := add_le_add hcs1 hcs2
      _ = Real.sqrt q * Real.sqrt ER * (Real.sqrt ERp + Real.sqrt ERm) := by ring
  have hsqER : Real.sqrt ER * Real.sqrt ER = ER := Real.mul_self_sqrt hpos.le
  conv_lhs at habs => rw [← hsqER]
  have hdiv : |lam| * Real.sqrt ER ≤ Real.sqrt q * (Real.sqrt ERp + Real.sqrt ERm) := by
    refine le_of_mul_le_mul_right ?_ hsER
    calc
      (|lam| * Real.sqrt ER) * Real.sqrt ER = |lam| * (Real.sqrt ER * Real.sqrt ER) := by ring
      _ ≤ Real.sqrt q * Real.sqrt ER * (Real.sqrt ERp + Real.sqrt ERm) := habs
      _ = Real.sqrt q * (Real.sqrt ERp + Real.sqrt ERm) * Real.sqrt ER := by ring
  have hne : Real.sqrt ER ≠ 0 := hsER.ne'
  calc
    |lam| = (|lam| * Real.sqrt ER) / Real.sqrt ER := by field_simp [hne]
    _ ≤ (Real.sqrt q * (Real.sqrt ERp + Real.sqrt ERm)) / Real.sqrt ER :=
        div_le_div_of_nonneg_right hdiv hsER.le
    _ = Real.sqrt q * (Real.sqrt ERp / Real.sqrt ER + Real.sqrt ERm / Real.sqrt ER) := by
        field_simp [hne]

/-- **Sub-Exponential Single-Ray Energy Implies Exact Deligne–Ramanujan–Petersson (`|λ| ≤ 2 √q`):**
if for every `ε > 0` there exists `R ≥ 2` with `E(R) > 0` and `E(R + 1) ≤ (1 + ε)² E(R)`,
then `|λ| ≤ 2 √q`. -/
theorem hecke_single_ray_subexp_implies_ramanujan (q lam : ℝ) (hq : 0 < q) (a : ℕ → ℝ)
    (h0 : lam * a 0 = a 1) (hrec : ∀ j : ℕ, lam * a (j + 1) = a (j + 2) + q * a j)
    (hsub : ∀ ε : ℝ, 0 < ε → ∃ R : ℕ, 2 ≤ R ∧
      0 < (∑ j ∈ Finset.range R, (a j) ^ 2 / q ^ j) ∧
      (∑ j ∈ Finset.range (R + 1), (a j) ^ 2 / q ^ j) ≤
        (1 + ε) ^ 2 * (∑ j ∈ Finset.range R, (a j) ^ 2 / q ^ j)) :
    |lam| ≤ 2 * Real.sqrt q := by
  by_contra hgt
  push Not at hgt
  set δ := (|lam| - 2 * Real.sqrt q) / Real.sqrt q
  have hsq : 0 < Real.sqrt q := Real.sqrt_pos.mpr hq
  have hδ : 0 < δ := div_pos (by linarith) hsq
  rcases hsub (δ / 2) (by linarith) with ⟨R, hR, hpos, hle⟩
  have hbd := hecke_single_ray_cauchy_schwarz_ramanujan_bound q lam hq R hR a h0 hrec hpos
  set ER := ∑ j ∈ Finset.range R, (a j) ^ 2 / q ^ j
  set ERp := ∑ j ∈ Finset.range (R + 1), (a j) ^ 2 / q ^ j
  set ERm := ∑ j ∈ Finset.range (R - 1), (a j) ^ 2 / q ^ j
  have hsER : 0 < Real.sqrt ER := Real.sqrt_pos.mpr hpos
  have hERm_le : ERm ≤ ER := by
    refine Finset.sum_le_sum_of_subset_of_nonneg (Finset.range_mono (by omega)) fun j _ _ =>
      div_nonneg (sq_nonneg _) (pow_pos hq j).le
  have hr1 : Real.sqrt ERm / Real.sqrt ER ≤ 1 :=
    (div_le_one hsER).mpr (Real.sqrt_le_sqrt hERm_le)
  have hr2 : Real.sqrt ERp / Real.sqrt ER ≤ 1 + δ / 2 := by
    rw [div_le_iff₀ hsER]
    have hsqrt := Real.sqrt_le_sqrt hle
    rw [Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq (by linarith)] at hsqrt
    exact hsqrt
  have hcomb : |lam| ≤ Real.sqrt q * (2 + δ / 2) := by
    calc
      |lam| ≤ Real.sqrt q * (Real.sqrt ERp / Real.sqrt ER + Real.sqrt ERm / Real.sqrt ER) := hbd
      _ ≤ Real.sqrt q * ((1 + δ / 2) + 1) := mul_le_mul_of_nonneg_left (add_le_add hr2 hr1) hsq.le
      _ = Real.sqrt q * (2 + δ / 2) := by ring
  have hδ_eq : Real.sqrt q * δ = |lam| - 2 * Real.sqrt q := by
    dsimp only [δ]; field_simp [hsq.ne']
  linarith

end EigenformTelescoping

section BehrendZeroCarrySphere

/-- Base-`B` integer evaluation of a length-`m` digit vector `u : Fin m → ℕ`. -/
def baseVal (B : ℕ) {m : ℕ} (u : Fin m → ℕ) : ℕ :=
  ∑ i : Fin m, u i * B ^ (i : ℕ)

/-- Uniqueness of base-`B` digit representations (`u i, v i < B`). -/
theorem baseVal_injective_of_lt (B : ℕ) :
    ∀ {m : ℕ} (u v : Fin m → ℕ),
      (∀ i, u i < B) → (∀ i, v i < B) → baseVal B u = baseVal B v → u = v := by
  intro m
  induction m with
  | zero =>
    intro u v _ _ _
    exact Subsingleton.elim u v
  | succ m ih =>
    intro u v hu hv heq
    have hB : 0 < B := lt_of_le_of_lt (Nat.zero_le _) (hu 0)
    have hsplit : ∀ w : Fin (m + 1) → ℕ,
        baseVal B w = w 0 + B * baseVal B (fun i : Fin m => w i.succ) := by
      intro w
      unfold baseVal
      rw [Fin.sum_univ_succ, Fin.val_zero, pow_zero, mul_one, Finset.mul_sum]
      congr 1
      refine Finset.sum_congr rfl fun i _ => ?_
      simp only [Fin.val_succ, pow_succ']
      ring
    rw [hsplit u, hsplit v] at heq
    have hmod : u 0 = v 0 := by
      have h1 := congr_arg (· % B) heq
      rw [Nat.add_mul_mod_self_left, Nat.add_mul_mod_self_left,
          Nat.mod_eq_of_lt (hu 0), Nat.mod_eq_of_lt (hv 0)] at h1
      exact h1
    have htail_eq : baseVal B (fun i : Fin m => u i.succ) =
        baseVal B (fun i : Fin m => v i.succ) := by
      have hmul : B * baseVal B (fun i : Fin m => u i.succ) =
          B * baseVal B (fun i : Fin m => v i.succ) := by omega
      exact Nat.eq_of_mul_eq_mul_left hB hmul
    have htail := ih (fun i => u i.succ) (fun i => v i.succ)
      (fun i => hu i.succ) (fun i => hv i.succ) htail_eq
    funext i
    refine Fin.cases hmod (fun j => congr_fun htail j) i

/-- **Zero-Carry Digit Additivity:** `baseVal B u + baseVal B v = baseVal B (u + v)`. -/
theorem baseVal_add_zero_carry (B m : ℕ) (u v : Fin m → ℕ) :
    baseVal B u + baseVal B v = baseVal B (fun i => u i + v i) := by
  unfold baseVal
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => by ring

/-- **Behrend Zero-Carry Sphere-Digit 3-AP-Free Theorem:**
for any base `B`, dimension `m`, digit ceiling `M` with `2 * M ≤ B`, and radius `R`,
any three digit vectors `u, v, w ∈ {0, ..., M - 1}^m` lying on the Euclidean sphere
`∑ u_i² = ∑ v_i² = ∑ w_i² = R` whose base-`B` values satisfy
`baseVal B u + baseVal B w = 2 * baseVal B v` must satisfy `u = v ∧ v = w`. -/
theorem behrend_sphere_zero_carry_ap3_free (B m M R : ℕ) (hBM : 2 * M ≤ B)
    (u v w : Fin m → ℕ) (hu : ∀ i, u i < M) (hv : ∀ i, v i < M) (hw : ∀ i, w i < M)
    (hRu : ∑ i : Fin m, (u i) ^ 2 = R) (hRv : ∑ i : Fin m, (v i) ^ 2 = R)
    (hRw : ∑ i : Fin m, (w i) ^ 2 = R)
    (hap : baseVal B u + baseVal B w = 2 * baseVal B v) :
    u = v ∧ v = w := by
  have h2v : 2 * baseVal B v = baseVal B (fun i => 2 * v i) := by
    unfold baseVal
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => by ring
  rw [baseVal_add_zero_carry, h2v] at hap
  have hdigit : (fun i => u i + w i) = (fun i => 2 * v i) :=
    baseVal_injective_of_lt B _ _
      (fun i => by have := hu i; have := hw i; omega)
      (fun i => by have := hv i; omega) hap
  have hsq_zero : ∑ i : Fin m, ((u i : ℤ) - (w i : ℤ)) ^ 2 = 0 := by
    have hZ : ∀ i : Fin m, ((u i : ℤ) - (w i : ℤ)) ^ 2 =
        2 * (u i : ℤ) ^ 2 + 2 * (w i : ℤ) ^ 2 - 4 * (v i : ℤ) ^ 2 := by
      intro i
      have hi : (u i : ℤ) + (w i : ℤ) = 2 * (v i : ℤ) := by
        exact_mod_cast congr_fun hdigit i
      nlinarith
    simp_rw [hZ, Finset.sum_sub_distrib, Finset.sum_add_distrib, ← Finset.mul_sum]
    have hRuZ : ∑ i : Fin m, (u i : ℤ) ^ 2 = (R : ℤ) := by exact_mod_cast hRu
    have hRvZ : ∑ i : Fin m, (v i : ℤ) ^ 2 = (R : ℤ) := by exact_mod_cast hRv
    have hRwZ : ∑ i : Fin m, (w i : ℤ) ^ 2 = (R : ℤ) := by exact_mod_cast hRw
    rw [hRuZ, hRvZ, hRwZ]
    ring
  have huw : u = w := by
    funext i
    have hterm : ((u i : ℤ) - (w i : ℤ)) ^ 2 = 0 := by
      have hge := Finset.single_le_sum (f := fun j : Fin m => ((u j : ℤ) - (w j : ℤ)) ^ 2)
        (fun j _ => sq_nonneg _) (Finset.mem_univ i)
      linarith [sq_nonneg ((u i : ℤ) - (w i : ℤ))]
    have hdiff : (u i : ℤ) - (w i : ℤ) = 0 := sq_eq_zero_iff.mp hterm
    omega
  subst huw
  have huv : u = v := by
    funext i
    have hi := congr_fun hdigit i
    omega
  exact ⟨huv, huv.symm⟩

/-- **Exact Behrend Pigeonhole Density Lower Bound:**
among all `M^m` digit vectors `u : Fin m → Fin M`, there exists a sphere radius
`R ≤ m * (M - 1)²` satisfying `M^m ≤ (m * (M - 1)² + 1) * |S_R|`. -/
theorem behrend_sphere_pigeonhole_card (m M : ℕ) :
    ∃ R ∈ Finset.range (m * (M - 1) ^ 2 + 1),
      M ^ m ≤ (m * (M - 1) ^ 2 + 1) *
        (Finset.univ.filter (fun u : Fin m → Fin M => ∑ i : Fin m, ((u i : ℕ)) ^ 2 = R)).card := by
  set K := m * (M - 1) ^ 2 + 1
  have hmaps : ∀ u : Fin m → Fin M, (∑ i : Fin m, ((u i : ℕ)) ^ 2) ∈ Finset.range K := by
    intro u
    rw [Finset.mem_range]
    have hle : ∑ i : Fin m, ((u i : ℕ)) ^ 2 ≤ ∑ _i : Fin m, (M - 1) ^ 2 := by
      refine Finset.sum_le_sum fun i _ => Nat.pow_le_pow_left (by have := (u i).isLt; omega) 2
    rw [Finset.sum_const, Finset.card_univ, Fintype.card_fin, smul_eq_mul] at hle
    omega
  have hcard_total :
      ∑ R ∈ Finset.range K,
        (Finset.univ.filter (fun u : Fin m → Fin M => ∑ i : Fin m, ((u i : ℕ)) ^ 2 = R)).card =
      M ^ m := by
    rw [← Finset.card_biUnion]
    · have huniv : (Finset.range K).biUnion
          (fun R => Finset.univ.filter (fun u : Fin m → Fin M => ∑ i : Fin m, ((u i : ℕ)) ^ 2 = R)) =
          Finset.univ := by
        ext u
        simp only [Finset.mem_biUnion, Finset.mem_filter, Finset.mem_univ, true_and, iff_true]
        exact ⟨∑ i : Fin m, ((u i : ℕ)) ^ 2, hmaps u, rfl⟩
      rw [huniv, Finset.card_univ, Fintype.card_fun, Fintype.card_fin, Fintype.card_fin]
    · intro R₁ _ R₂ _ hne
      change Disjoint _ _
      rw [Finset.disjoint_left]
      intro u h1 h2
      rw [Finset.mem_filter] at h1 h2
      exact hne (h1.2.symm.trans h2.2)
  have hK_nonempty : (Finset.range K).Nonempty := ⟨0, Finset.mem_range.mpr (by omega)⟩
  rcases Finset.exists_max_image (Finset.range K)
      (fun R => (Finset.univ.filter (fun u : Fin m → Fin M => ∑ i : Fin m, ((u i : ℕ)) ^ 2 = R)).card)
      hK_nonempty with ⟨R₀, hR₀, hmax⟩
  refine ⟨R₀, hR₀, ?_⟩
  calc
    M ^ m = ∑ R ∈ Finset.range K,
        (Finset.univ.filter (fun u : Fin m → Fin M => ∑ i : Fin m, ((u i : ℕ)) ^ 2 = R)).card :=
        hcard_total.symm
    _ ≤ ∑ _R ∈ Finset.range K,
        (Finset.univ.filter (fun u : Fin m → Fin M => ∑ i : Fin m, ((u i : ℕ)) ^ 2 = R₀)).card :=
        Finset.sum_le_sum fun R hR => hmax R hR
    _ = K * (Finset.univ.filter (fun u : Fin m → Fin M => ∑ i : Fin m, ((u i : ℕ)) ^ 2 = R₀)).card := by
        rw [Finset.sum_const, Finset.card_range, smul_eq_mul]

end BehrendZeroCarrySphere

section IteratedThetaLiftAmplification

/-- Squared Frobenius norm of an integral matrix `A ∈ Mat_r(ℤ)`. -/
def matFrobNormSq {r : ℕ} (A : Matrix (Fin r) (Fin r) ℤ) : ℝ :=
  frobSq (A.map (Int.cast : ℤ → ℝ))

/-- Frobenius norm `‖A‖_F = √(∑_{a, b} A_{a, b}²)` of `A ∈ Mat_r(ℤ)`. -/
noncomputable def matFrobNorm {r : ℕ} (A : Matrix (Fin r) (Fin r) ℤ) : ℝ :=
  Real.sqrt (matFrobNormSq A)

theorem matFrobNormSq_eq_sum {r : ℕ} (A : Matrix (Fin r) (Fin r) ℤ) :
    matFrobNormSq A = ∑ a : Fin r, ∑ b : Fin r, (A a b : ℝ) ^ 2 := rfl

theorem matFrobNormSq_nonneg {r : ℕ} (A : Matrix (Fin r) (Fin r) ℤ) : 0 ≤ matFrobNormSq A :=
  frobSq_nonneg (A.map (Int.cast : ℤ → ℝ))

/-- **Two-Step Iterated Lift Gram-Trace Identity:**
`‖B * A‖_F² = tr((A_ℝ A_ℝᵀ)(B_ℝᵀ B_ℝ))`. -/
theorem iterated_lift_two_step_gram_trace {r : ℕ} (B A : Matrix (Fin r) (Fin r) ℤ) :
    matFrobNormSq (B * A) =
      (((A.map (Int.cast : ℤ → ℝ)) * (A.map (Int.cast : ℤ → ℝ)).transpose) *
       ((B.map (Int.cast : ℤ → ℝ)).transpose * (B.map (Int.cast : ℤ → ℝ)))).trace := by
  have hmap : (B * A).map (Int.cast : ℤ → ℝ) =
      (B.map (Int.cast : ℤ → ℝ)) * (A.map (Int.cast : ℤ → ℝ)) := by
    ext i j
    simp [Matrix.mul_apply]
  unfold matFrobNormSq
  rw [hmap]
  exact frobSq_mul_eq_gram_trace (B.map (Int.cast : ℤ → ℝ)) (A.map (Int.cast : ℤ → ℝ))

/-- **Exact `GL_r` Intermediate-Basis Gauge Invariance of Two-Step Iterated Lifts:** -/
theorem iterated_lift_gl_gauge_invariant {r : ℕ} (B A : Matrix (Fin r) (Fin r) ℤ)
    (G : (Matrix (Fin r) (Fin r) ℝ)ˣ) :
    ((B.map (Int.cast : ℤ → ℝ)) * G.val) * (G.inv * (A.map (Int.cast : ℤ → ℝ))) =
      (B * A).map (Int.cast : ℤ → ℝ) := by
  have hmap : (B * A).map (Int.cast : ℤ → ℝ) =
      (B.map (Int.cast : ℤ → ℝ)) * (A.map (Int.cast : ℤ → ℝ)) := by
    ext i j
    simp [Matrix.mul_apply]
  rw [hmap]
  exact gl_gauge_invariant (B.map (Int.cast : ℤ → ℝ)) (A.map (Int.cast : ℤ → ℝ)) G

/-- Exact Frobenius norm submultiplicativity: `‖A * B‖_F ≤ ‖A‖_F * ‖B‖_F`. -/
theorem matFrobNorm_mul_le {r : ℕ} (A B : Matrix (Fin r) (Fin r) ℤ) :
    matFrobNorm (A * B) ≤ matFrobNorm A * matFrobNorm B := by
  unfold matFrobNorm
  rw [← Real.sqrt_mul (matFrobNormSq_nonneg A)]
  refine Real.sqrt_le_sqrt ?_
  rw [matFrobNormSq_eq_sum, matFrobNormSq_eq_sum, matFrobNormSq_eq_sum]
  calc
    ∑ a : Fin r, ∑ b : Fin r, ((A * B) a b : ℝ) ^ 2
      ≤ ∑ a : Fin r, ∑ b : Fin r,
          (∑ c : Fin r, (A a c : ℝ) ^ 2) * (∑ c : Fin r, (B c b : ℝ) ^ 2) := by
        refine Finset.sum_le_sum fun a _ => Finset.sum_le_sum fun b _ => ?_
        have hmul : ((A * B) a b : ℝ) = ∑ c : Fin r, (A a c : ℝ) * (B c b : ℝ) := by
          rw [Matrix.mul_apply]; push_cast; rfl
        rw [hmul]
        exact Finset.sum_mul_sq_le_sq_mul_sq Finset.univ (fun c => (A a c : ℝ)) (fun c => (B c b : ℝ))
    _ = (∑ a : Fin r, ∑ c : Fin r, (A a c : ℝ) ^ 2) *
        (∑ c : Fin r, ∑ b : Fin r, (B c b : ℝ) ^ 2) := by
        simp_rw [← Finset.mul_sum, ← Finset.sum_mul]
        congr 1
        exact Finset.sum_comm

/-- Single-step entrywise divisibility preservation under matrix multiplication:
`d₁ ∣ A` and `d₂ ∣ B` implies `d₁ * d₂ ∣ A * B` entrywise. -/
theorem mat_mul_entry_dvd {r : ℕ} (d₁ d₂ : ℤ) (A B : Matrix (Fin r) (Fin r) ℤ)
    (hA : ∀ a b, d₁ ∣ A a b) (hB : ∀ a b, d₂ ∣ B a b) :
    ∀ a b, d₁ * d₂ ∣ (A * B) a b := by
  intro a b
  rw [Matrix.mul_apply]
  refine Finset.dvd_sum fun c _ => mul_dvd_mul (hA a c) (hB c b)

/-- **Linear Divisibility Amplification Across `L` Iterated Lifts (`p^{∑ e_j} ∣ ∏ M_j`):**
if each lift matrix `M_j` has entrywise divisibility `p^{e_j} ∣ M_j`, then the product of all `L`
lifts has entrywise divisibility `p^{∑ e_j} ∣ (List.ofFn M).prod`. -/
theorem iterated_lift_linear_divisibility (r : ℕ) :
    ∀ (L p : ℕ) (M : Fin L → Matrix (Fin r) (Fin r) ℤ) (e : Fin L → ℕ),
      (∀ j a b, ((p ^ e j : ℕ) : ℤ) ∣ M j a b) →
      ∀ a b, ((p ^ (∑ j : Fin L, e j) : ℕ) : ℤ) ∣ ((List.ofFn M).prod) a b := by
  intro L
  induction L with
  | zero =>
    intro p M e _ a b
    simp only [Finset.univ_eq_empty, Finset.sum_empty, pow_zero, Nat.cast_one, one_dvd]
  | succ L ih =>
    intro p M e hdvd a b
    rw [List.ofFn_succ, List.prod_cons, Fin.sum_univ_succ, pow_add, Nat.cast_mul]
    exact mat_mul_entry_dvd _ _ (M 0) (List.ofFn (fun j : Fin L => M j.succ)).prod
      (hdvd 0) (ih p (fun j => M j.succ) (fun j => e j.succ) (fun j => hdvd j.succ)) a b

/-- **Submultiplicative Frobenius Norm Ceiling Across `L` Iterated Lifts (`L ≥ 1`):**
`‖(List.ofFn M).prod‖_F ≤ ∏ j, ‖M_j‖_F`. -/
theorem iterated_lift_frobenius_submul (r : ℕ) :
    ∀ (L : ℕ), 1 ≤ L → ∀ (M : Fin L → Matrix (Fin r) (Fin r) ℤ),
      matFrobNorm (List.ofFn M).prod ≤ ∏ j : Fin L, matFrobNorm (M j) := by
  intro L
  induction L with
  | zero => intro hL; omega
  | succ L ih =>
    intro _ M
    cases L with
    | zero =>
      simp [List.ofFn_succ]
    | succ L' =>
      rw [List.ofFn_succ, List.prod_cons, Fin.prod_univ_succ]
      exact le_trans (matFrobNorm_mul_le (M 0) _)
        (mul_le_mul_of_nonneg_left (ih (by omega) (fun j => M j.succ)) (Real.sqrt_nonneg _))

/-- **Exact Iterated-Lift Zero-Forcing Contradiction Wall:**
for any `r, L, p ≥ 1`, matrices `M : Fin L → Mat_r(ℤ)`, exponents `e : Fin L → ℕ`, and Frobenius
norm bounds `C : Fin L → ℝ` (`0 ≤ C j`): if `p^{e_j} ∣ M_j` entrywise, `‖M_j‖_F ≤ C_j`, and
`∏ C_j < p^{∑ e_j}`, then `(List.ofFn M).prod = 0`. -/
theorem iterated_lift_zero_forcing_wall (r L p : ℕ) (_hp : 1 ≤ p)
    (M : Fin L → Matrix (Fin r) (Fin r) ℤ) (e : Fin L → ℕ) (C : Fin L → ℝ)
    (_hC : ∀ j, 0 ≤ C j)
    (hdvd : ∀ j a b, ((p ^ e j : ℕ) : ℤ) ∣ M j a b)
    (hnorm : ∀ j, matFrobNorm (M j) ≤ C j)
    (hgap : (∏ j : Fin L, C j) < ((p : ℝ) ^ (∑ j : Fin L, e j))) :
    (List.ofFn M).prod = 0 := by
  cases L with
  | zero =>
    simp only [Finset.univ_eq_empty, Finset.prod_empty, Finset.sum_empty, pow_zero] at hgap
    linarith
  | succ L' =>
    by_contra hne
    have hex : ∃ a b : Fin r, ((List.ofFn M).prod) a b ≠ 0 := by
      by_contra hall
      push Not at hall
      apply hne
      ext a b
      exact hall a b
    rcases hex with ⟨a, b, hab⟩
    have hd := iterated_lift_linear_divisibility r (L' + 1) p M e hdvd a b
    set D : ℕ := p ^ (∑ j : Fin (L' + 1), e j)
    have hD_le : (D : ℝ) ≤ |(((List.ofFn M).prod) a b : ℝ)| := by
      rcases hd with ⟨k, hk⟩
      have hk0 : k ≠ 0 := by
        intro h0; subst h0; rw [mul_zero] at hk; exact hab hk
      have habs_k : (1 : ℝ) ≤ |(k : ℝ)| := by
        have h1 : (1 : ℤ) ≤ |k| := Int.one_le_abs hk0
        exact_mod_cast h1
      have hR : (((List.ofFn M).prod) a b : ℝ) = (D : ℝ) * (k : ℝ) := by exact_mod_cast hk
      rw [hR, abs_mul, abs_of_nonneg (Nat.cast_nonneg D)]
      nlinarith [Nat.cast_nonneg (α := ℝ) D]
    have hentry_le : |(((List.ofFn M).prod) a b : ℝ)| ≤ matFrobNorm (List.ofFn M).prod := by
      unfold matFrobNorm
      rw [matFrobNormSq_eq_sum, ← Real.sqrt_sq_eq_abs]
      refine Real.sqrt_le_sqrt ?_
      have hinner : (((List.ofFn M).prod) a b : ℝ) ^ 2 ≤
          ∑ b' : Fin r, (((List.ofFn M).prod) a b' : ℝ) ^ 2 :=
        Finset.single_le_sum (f := fun b' : Fin r => (((List.ofFn M).prod) a b' : ℝ) ^ 2)
          (fun b' _ => sq_nonneg _) (Finset.mem_univ b)
      have houter : (∑ b' : Fin r, (((List.ofFn M).prod) a b' : ℝ) ^ 2) ≤
          ∑ a' : Fin r, ∑ b' : Fin r, (((List.ofFn M).prod) a' b' : ℝ) ^ 2 :=
        Finset.single_le_sum
          (f := fun a' : Fin r => ∑ b' : Fin r, (((List.ofFn M).prod) a' b' : ℝ) ^ 2)
          (fun a' _ => Finset.sum_nonneg fun _ _ => sq_nonneg _) (Finset.mem_univ a)
      exact le_trans hinner houter
    have hprod_le : matFrobNorm (List.ofFn M).prod ≤ ∏ j : Fin (L' + 1), C j :=
      le_trans (iterated_lift_frobenius_submul r (L' + 1) (by omega) M)
        (Finset.prod_le_prod (fun j _ => Real.sqrt_nonneg _) (fun j _ => hnorm j))
    have hD_eq : (D : ℝ) = (p : ℝ) ^ (∑ j : Fin (L' + 1), e j) := by
      dsimp only [D]; push_cast; rfl
    linarith

end IteratedThetaLiftAmplification

end StandaloneProofs.NumberTheory.PeterssonHabiroAdjointnessAndBostConnesLadder
