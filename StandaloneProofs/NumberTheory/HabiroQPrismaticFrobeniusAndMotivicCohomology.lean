import Mathlib

/-!
# Habiro / `q`-Prismatic Frobenius Isometry, `q`-Frobenius Wronskian, All-Weights Motivic `H⁰`/`H¹` Classification, `GL₂` Specialization Rigidity, and Bivariate Curve-Fibered Shtukas

This standalone Lean 4 module constructs a concrete polynomial Habiro / `q`-prismatic absolute
shtuka framework over `ℤ[q]` and `ℤ[t][q]`, classifies its complete motivic cohomology `H⁰` and
`H¹` across all Tate weights `r ≥ 0`, and establishes both algebraic rigidity walls and bivariate
curve-fibered lifts:

1. **Part I — Habiro Base Ring, Commuting Frobenius `qFrob`, `L²(S¹)` Isometry, Rank-1/Rank-2
   Absolute Shtukas, `q`-Frobenius Wronskian & Teichmüller Dual Walls:**
   - Concrete `q`-integers `qInt n := ∑_{k < n} q^k`, Pochhammer generators `qPochhammer n`,
     and commuting Frobenius endomorphisms `qFrob m : ℤ[q] →+* ℤ[q]` (`q ↦ q^m`) obeying
     `qFrob_comp`, Habiro completion descent `qFrob_preserves_qPochhammer`, prismatic cocycle
     `qInt_mul_qFrob`, Frobenius-orbit unfolding `qInt_prime_pow_eq_frob_orbit`, and exact
     Parseval `L²(S¹)` isometry `qFrob_l2_isometry`.
   - Concrete `HabiroAbsoluteShtuka r` (`M_p * φ_p(M_l) = M_{p l}`), full gauge-equivalence
     relation (`isGaugeRelated_refl`, `isGaugeRelated_symm`, `isGaugeRelated_trans`) with `q = 1`
     determinant invariance (`eval_one_det_eq_of_isGaugeRelated`), rank-1 Tate twists
     (`habiroTateTwistShtuka`, `habiroTateWeightShtuka`), and provably non-split rank-2 Kummer
     shtukas attached to primes and positive rationals (`habiroKummerShtuka_not_split`,
     `habiroRationalKummerShtuka_not_split_of_ne`).
   - Exact `q`-`abc` lift (`qInt_abc_lift`), `ℤ[q]` Bézout coprimality (`qInt_isCoprime_of_coprime`),
     global radical-Frobenius Wronskian `qFrobWronskian R a b` with simultaneous multi-prime orbit
     drop (`qFrobWronskian_global_radical_drop_dvd`), base-leg cyclotomic residues
     (`qFrobWronskian_eval_primitiveRoot_of_dvd`), universal 6-nomial identity and exact `L²(S¹)`
     norm `= √6` (`qFrobWronskian_six_nomial_identity`, `qFrobWronskian_six_nomial_l2_sq_eq_six`),
     sparse fewnomial no-degree-ceiling wall (`sparse_fewnomial_no_degree_ceiling`), and
     Teichmüller/ERH polylog-drift & lattice-volume walls (`erh_chebotarev_polylog_degree_drift`,
     `theta_rad_lattice_volume_drowning`).

2. **Part II — Complete Motivic `H⁰`/`H¹` Classification (Weight 1), Missing-Prime Pochhammer
   Idempotents, Three-Level `GL₂` Hierarchy & Wiener `ℓ¹` Split-Radical Ceiling:**
   - Complete `H⁰` classification across all Tate weights `r ≥ 0` over any characteristic-0 field
     `K`: `H⁰(ℕ⁺, K[q](r)) = K · (q - 1)^r` (`habiro_H0_tate_weight_iff`).
   - Complete weight-1 polynomial `H¹` classification and unramified splitting
     (`habiro_H1_weight_one_complete_classification`, `habiro_unramified_weight_one_cocycle_splits`).
   - Missing-prime Pochhammer square non-triviality and coprime Frobenius invariance disconnecting
     `ℚ[q]/((q; q)_p)` whenever any prime `p` is omitted
     (`habiro_missing_prime_pochhammer_square_not_dvd`,
     `habiro_missing_prime_pochhammer_square_invariant`).
   - Three-level rank-2 `GL₂` hierarchy: `ℤ[i]` sum-of-squares obstruction at `p = 5`
     (`cm_elliptic_p5_no_gaussian_qInt_sum_of_squares`), non-equivariant `Mat₂(ℤ[q])` lift
     (`cm_elliptic_p5_non_equivariant_habiro_lift`), rational `2 × 2` centralizer discriminant
     rigidity (`mat2_comm_quadratic_discriminant_ratio_is_square`), and the non-CM `X₀(11)`
     no-go theorem for strict commuting polynomial shtukas (`non_cm_x0_11_no_strict_habiro_shtuka`).
   - Wiener `ℓ¹` Frobenius isometry, submultiplicativity, `polyL1_qInt`, and split-radical
     determinant ceiling `‖Δ‖₁ ≤ 2 a b` (`splitRadicalHabiroDet_l1_le_two_mul`).

3. **Part III — Universal All-Tate-Weights (`r ∈ ℕ`) Motivic `H¹` Classification, `(q; q)_n`-
   Completion Necessity & `IsDisc` Bergman → Picard–Parshin Slope-1 Bridge:**
   - Complete weight-0 (`habiro_H1_weight_zero_complete_classification`) and arbitrary Tate weight
     `r ∈ ℕ` (`habiro_H1_all_weights_complete_classification`) polynomial `H¹` classification,
     all-weights non-splitting (`habiro_kummer_all_weights_not_split`), and unramified polynomial
     vanishing (`habiro_H1_all_weights_unramified_vanishing`), proving why Borel's odd-weight
     `K_{2r-1}(ℤ) ⊗ ℚ` extensions require completion outside `ℚ[q]`.
   - Conditional `IsDisc` `{|U| < 1/8}` Bergman contraction to Picard–Parshin `(L₂^∨)^{μ₃}`
     slope-1 transfer (`isdisc_bergman_picardParshin_slope_one_bridge`).

4. **Part IV — Bivariate Curve-Fibered Habiro Absolute Shtukas over `ℤ[t][q]` & 3-Fiber
   Unification with the Witt/Borger Carry 2-Cocycle:**
   - Diagonal Frobenius `bivFrob` (`(t, q) ↦ (t^m, q^m)`), homogenized bivariate cocycle
     `qIntBiv m`, unit-torus `L²(T²)` energy `= m` (`qIntBiv_torus_l2_sq`), and exact 3-fiber
     unification recovering `[m]_q` at `t = 1`, `m q^{m-1}` on `t = q`, and the Witt/Borger carry
     2-cocycle `carryCocycle p a b` at `(t, q) = (a, -b)` and `(a + b, a)`
     (`qIntBiv_eval_t_one`, `qIntBiv_eval_diag`, `qIntBiv_unifies_borger_carry`,
     `qIntBiv_unifies_borger_carry_diff`).
   - Concrete non-abelian rank-2 curve-fibered shtuka `curveFiberedNonAbelianShtuka` constructively
     breaking point-fibered `q = 1` commutativity and CM discriminant rigidity at `(t, q) = (2, 1)`
     (`curveFiberedNonAbelianShtuka_breaks_commutativity_and_cm_wall`).

## Prior Art & Attribution
- **Habiro Ring & `q`-Prismatic Context:** K. Habiro (2004), *Cyclotomic completions of polynomial
  rings*, Publ. RIMS 40(4), 1127–1146; P. Scholze (2017), *Canonical `q`-deformations in arithmetic
  geometry*, Ann. Fac. Sci. Toulouse (6) 26(5), 1163–1192; S. Garoufalidis, P. Scholze, C. Wheeler
  & D. Zagier (2024), *The Habiro ring of a number field*, arXiv:2412.04241. Provenance:
  **Mechanization of Known Theorem** for the base `q`-integer, `q`-Pochhammer, and commuting
  Frobenius identities.
- **Shtukas, Algebraic `K`-Theory & Witt/Borger Carry Context:** V. G. Drinfeld (1977, elliptic
  modules and shtukas over function fields); A. Borel (1974, *Ann. Sci. ÉNS* 7, 235–272) and
  C. Soulé (1979, *Invent. Math.* 55, 251–295) on `K_{2r-1}(ℤ)`; A. Buium (mid-1990s) and
  J. Borger (2009), *Lambda-rings and the field with one element*, arXiv:0906.3146.
  Motivated independently by the broader absolute-shtuka program highlighted in **Levent Alpöge's**
  December 7, 2026 announcement (`statements_only.tar.gz`, including the formal-disc `IsDisc` and
  polylog-in-degree interface signatures), though this concrete polynomial `ℤ[q]` / `ℤ[t][q]` model
  is independent of Alpöge's forthcoming construction.
- **All-Weights Polynomial `H⁰`/`H¹` Classification, Unramified Completion-Necessity Vanishing,
  Missing-Prime Pochhammer Idempotents, `X₀(11)` Strict-Commutativity No-Go & Bivariate 3-Fiber
  Unification:** Provenance: **Exact Sharpening / Boundary Counterexample** (**No Prior Art Found**
  under query `"Habiro" "Hecke" "Petersson" OR "q-Frobenius Wronskian" OR "Habiro shtuka"`).

## Scope & Non-Claims
- **Polynomial Ring vs. Full Habiro Completion:** Every cohomology classification, non-splitting
  obstruction, `X₀(11)` no-go theorem, and bivariate lifting identity is an **unconditional**
  theorem over the polynomial rings `ℤ[q]`, `K[q]`, or `ℤ[t][q]`, **NOT** over the full Habiro
  completion `ℋ(ℤ)` or a geometric curve over `𝔽₁`.
- **Explicit Limitation of Uncompleted `ℚ[q]`:** `habiro_H1_all_weights_unramified_vanishing`
  explicitly demonstrates that uncompleted `ℚ[q]` cannot host odd-weight Borelian algebraic
  `K`-theory extensions without `(q; q)_n`-completion.
- **No Unconditional Proof of `abc`, Effective Mordell, or ERH:** The Teichmüller/Picard–Parshin
  and `isdisc_bergman_picardParshin_slope_one_bridge` inequalities are strictly **conditional**
  implications from explicit analytic dual-functional hypotheses; this file does **not** prove the
  `abc` conjecture, Effective Mordell, or ERH over `ℚ`.
-/

set_option autoImplicit false

namespace StandaloneProofs.NumberTheory.HabiroQPrismaticFrobeniusAndMotivicCohomology

open scoped BigOperators Matrix
open Finset Polynomial Matrix

/-! ## Part I — Habiro Base Ring, Commuting Frobenius `qFrob`, `L²(S¹)` Isometry,
    Concrete Absolute Shtukas, `q`-Frobenius Wronskian & Teichmüller Walls -/

section HabiroBaseRing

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
theorem qFrob_C (m : ℕ) (c : ℤ) : qFrob m (C c) = C c := by simp [qFrob]

@[simp]
theorem qFrob_X (m : ℕ) : qFrob m X = X ^ m := by simp [qFrob]

@[simp]
theorem qFrob_X_pow (m k : ℕ) : qFrob m (X ^ k) = X ^ (m * k) := by
  rw [map_pow, qFrob_X, ← pow_mul]

/-- Exact commuting Frobenius monoid law: `φ_m (φ_n f) = φ_{m * n} f`. -/
theorem qFrob_comp (m n : ℕ) (f : ℤ[X]) :
    qFrob m (qFrob n f) = qFrob (m * n) f := by
  change ((qFrob m).comp (qFrob n)) f = qFrob (m * n) f
  congr 1; ext <;> simp [pow_mul]

/-- Canonical Habiro completion descent: `(q; q)_n ∣ φ_m((q; q)_n)` for all `m ≥ 1`. -/
theorem qFrob_preserves_qPochhammer (m n : ℕ) (_hm : 1 ≤ m) :
    qPochhammer n ∣ qFrob m (qPochhammer n) := by
  unfold qPochhammer; rw [map_prod]
  refine Finset.prod_dvd_prod_of_dvd _ _ fun k _ => ?_
  rw [map_sub, map_one, qFrob_X_pow]
  have hfac : (1 - (X : ℤ[X]) ^ (m * k)) =
      (1 - (X : ℤ[X]) ^ k) * (∑ j ∈ Finset.range m, ((X : ℤ[X]) ^ k) ^ j) := by
    have hgeom := geom_sum_mul ((X : ℤ[X]) ^ k) m
    rw [← pow_mul, mul_comm k m] at hgeom
    calc (1 - (X : ℤ[X]) ^ (m * k))
        = -((X : ℤ[X]) ^ (m * k) - 1) := by ring
      _ = -((∑ j ∈ Finset.range m, ((X : ℤ[X]) ^ k) ^ j) * ((X : ℤ[X]) ^ k - 1)) := by
          rw [← hgeom]
      _ = (1 - (X : ℤ[X]) ^ k) * (∑ j ∈ Finset.range m, ((X : ℤ[X]) ^ k) ^ j) := by ring
  exact ⟨∑ j ∈ Finset.range m, ((X : ℤ[X]) ^ k) ^ j, hfac⟩

@[simp]
theorem qInt_eval_one (n : ℕ) : (qInt n).eval 1 = (n : ℤ) := by
  simp [qInt, eval_finsetSum]

theorem qInt_deriv_eval_one (n : ℕ) :
    2 * (Polynomial.derivative (qInt n)).eval 1 = (n : ℤ) * ((n : ℤ) - 1) := by
  induction n with
  | zero => simp [qInt]
  | succ k ih =>
    have hstep : qInt (k + 1) = qInt k + X ^ k := by simp [qInt, Finset.sum_range_succ]
    rw [hstep, map_add, Polynomial.eval_add, Polynomial.derivative_X_pow,
      Polynomial.eval_mul, Polynomial.eval_C, Polynomial.eval_pow, Polynomial.eval_X,
      one_pow, mul_one]
    push_cast; linarith

theorem X_sub_one_mul_qInt (n : ℕ) :
    (X - 1 : ℤ[X]) * qInt n = X ^ n - 1 := by
  unfold qInt; rw [mul_comm]; exact geom_sum_mul (X : ℤ[X]) n

/-- Exact prismatic cocycle law: `[m]_q * φ_m([n]_q) = [m * n]_q`. -/
theorem qInt_mul_qFrob (m n : ℕ) :
    qInt m * qFrob m (qInt n) = qInt (m * n) := by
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

/-- Exact Frobenius-orbit unfolding: `[p^e]_q = ∏_{j < e} φ_{p^j}([p]_q)`. -/
theorem qInt_prime_pow_eq_frob_orbit (p e : ℕ) :
    qInt (p ^ e) = ∏ j ∈ Finset.range e, qFrob (p ^ j) (qInt p) := by
  induction e with
  | zero => simp [qInt]
  | succ k ih => rw [Finset.prod_range_succ, ← ih, pow_succ, ← qInt_mul_qFrob (p ^ k) p]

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

/-- Exact Parseval `L²(S¹)` Frobenius isometry: `‖φ_m(f)‖₂² = ‖f‖₂²` for all `m ≥ 1`. -/
theorem qFrob_l2_isometry (m : ℕ) (hm : 1 ≤ m) (f : ℤ[X]) :
    (qFrob m f).support.sum (fun k => ((qFrob m f).coeff k) ^ 2) =
      f.support.sum (fun k => (f.coeff k) ^ 2) := by
  have hm_pos : 0 < m := by omega
  have hsupp : (qFrob m f).support = f.support.image (fun k => m * k) := by
    ext r; simp only [Polynomial.mem_support_iff, Finset.mem_image]
    constructor
    · intro hne
      by_cases hdvd : m ∣ r
      · rcases hdvd with ⟨k, rfl⟩; exact ⟨k, by rwa [← qFrob_coeff_mul m hm f k], rfl⟩
      · exact (hne (qFrob_coeff_eq_zero_of_not_dvd m f hdvd)).elim
    · rintro ⟨k, hk, rfl⟩; rwa [qFrob_coeff_mul m hm f k]
  rw [hsupp, Finset.sum_image]
  · refine Finset.sum_congr rfl fun k _ => by rw [qFrob_coeff_mul m hm f k]
  · intro x _ y _ hxy; exact Nat.eq_of_mul_eq_mul_left hm_pos hxy

end HabiroBaseRing

section ConcreteHabiroShtuka

/-- Concrete rank-`r` polynomial Habiro / `q`-prismatic absolute shtuka over `ℤ[q]`:
a multiplicative `ℕ⁺`-1-cocycle `M : ℕ → Matrix (Fin r) (Fin r) ℤ[X]` satisfying
`M 1 = 1` and `M p * (M l).map (qFrob p) = M (p * l)` for all `p, l ≥ 1`. -/
structure HabiroAbsoluteShtuka (r : ℕ) where
  frobMat : ℕ → Matrix (Fin r) (Fin r) ℤ[X]
  frobMat_one : frobMat 1 = 1
  frobMat_mul : ∀ p l : ℕ, 1 ≤ p → 1 ≤ l →
    frobMat p * (frobMat l).map (qFrob p) = frobMat (p * l)

theorem HabiroAbsoluteShtuka.commutes {r : ℕ} (S : HabiroAbsoluteShtuka r) (p l : ℕ)
    (hp : 1 ≤ p) (hl : 1 ≤ l) :
    S.frobMat p * (S.frobMat l).map (qFrob p) = S.frobMat l * (S.frobMat p).map (qFrob l) := by
  rw [S.frobMat_mul p l hp hl, S.frobMat_mul l p hl hp, mul_comm p l]

theorem HabiroAbsoluteShtuka.eval_one_mul {r : ℕ} (S : HabiroAbsoluteShtuka r) (p l : ℕ)
    (hp : 1 ≤ p) (hl : 1 ≤ l) :
    (S.frobMat p).map (Polynomial.eval 1) * (S.frobMat l).map (Polynomial.eval 1) =
      (S.frobMat (p * l)).map (Polynomial.eval 1) := by
  have heval_frob : ∀ m (f : ℤ[X]), (qFrob m f).eval 1 = f.eval 1 := fun m f => by
    change ((Polynomial.evalRingHom (1 : ℤ)).comp (qFrob m)) f = Polynomial.evalRingHom 1 f
    congr 1; ext <;> simp
  have h1 := congr_arg (Matrix.map · (Polynomial.evalRingHom (1 : ℤ))) (S.frobMat_mul p l hp hl)
  simp only [Matrix.map_mul, Matrix.map_map] at h1
  have hcomp : (⇑(Polynomial.evalRingHom (1 : ℤ)) ∘ ⇑(qFrob p)) = Polynomial.eval 1 := by
    funext f; exact heval_frob p f
  have hcoe : (⇑(Polynomial.evalRingHom (1 : ℤ))) = Polynomial.eval 1 := rfl
  rw [hcomp, hcoe] at h1
  exact h1

/-- Abelian `q = 1` specialization wall: for every strict commuting `HabiroAbsoluteShtuka r`,
the `q = 1` specializations commute in `Mat_r(ℤ)`. -/
theorem HabiroAbsoluteShtuka.eval_one_comm {r : ℕ} (S : HabiroAbsoluteShtuka r)
    (p l : ℕ) (hp : 1 ≤ p) (hl : 1 ≤ l) :
    (S.frobMat p).map (Polynomial.eval 1) * (S.frobMat l).map (Polynomial.eval 1) =
      (S.frobMat l).map (Polynomial.eval 1) * (S.frobMat p).map (Polynomial.eval 1) := by
  rw [S.eval_one_mul p l hp hl, S.eval_one_mul l p hl hp, mul_comm]

/-- Galois-semilinear cyclotomic-leg evaluation law at any `l`-th root of unity `ζ`. -/
theorem HabiroAbsoluteShtuka.cyclotomic_leg_semilinear {r : ℕ} {K : Type*} [CommRing K]
    (S : HabiroAbsoluteShtuka r) (p l : ℕ) (hp : 1 ≤ p) (hl : 1 ≤ l)
    (ζ : K) (hζl : ζ ^ l = 1) :
    (S.frobMat p).map (Polynomial.aeval ζ) * (S.frobMat l).map (Polynomial.aeval (ζ ^ p)) =
      (S.frobMat l).map (Polynomial.aeval ζ) * (S.frobMat p).map (Polynomial.aeval (1 : K)) := by
  have haeval_frob : ∀ m (f : ℤ[X]),
      Polynomial.aeval ζ (qFrob m f) = Polynomial.aeval (ζ ^ m) f := fun m f => by
    change ((Polynomial.aeval ζ).toRingHom.comp (qFrob m)) f = (Polynomial.aeval (ζ ^ m)).toRingHom f
    congr 1; ext <;> simp [qFrob]
  ext i j
  have h2 := congr_arg (Polynomial.aeval ζ) (congr_fun (congr_fun (S.commutes p l hp hl) i) j)
  simpa only [Matrix.mul_apply, Matrix.map_apply, map_sum, map_mul, haeval_frob, hζl] using h2

/-- Gauge equivalence of rank-`r` Habiro absolute shtukas via `U ∈ GL_r(ℤ[q])`. -/
def HabiroAbsoluteShtuka.IsGaugeRelated {r : ℕ} (S₁ S₂ : HabiroAbsoluteShtuka r) : Prop :=
  ∃ U : (Matrix (Fin r) (Fin r) ℤ[X])ˣ, ∀ p : ℕ, 1 ≤ p →
    S₂.frobMat p * (U.val).map (qFrob p) = U.val * S₁.frobMat p

theorem HabiroAbsoluteShtuka.isGaugeRelated_refl {r : ℕ} (S : HabiroAbsoluteShtuka r) :
    S.IsGaugeRelated S := by
  refine ⟨1, fun p _ => ?_⟩
  have h1 : (1 : Matrix (Fin r) (Fin r) ℤ[X]).map (qFrob p) = 1 := by
    ext i j; by_cases hij : i = j <;> simp [Matrix.one_apply, hij]
  simp [h1]

theorem isGaugeRelated_symm {r : ℕ} {S₁ S₂ : HabiroAbsoluteShtuka r}
    (h : S₁.IsGaugeRelated S₂) : S₂.IsGaugeRelated S₁ := by
  rcases h with ⟨U, hU⟩
  refine ⟨U⁻¹, fun p hp => ?_⟩
  have h2 : (U.val * U.inv).map (qFrob p) = 1 := by
    rw [U.val_inv]; apply Matrix.ext; intro i j
    by_cases hij : i = j <;> simp [Matrix.one_apply, hij]
  have hstep := congr_arg (fun M => U.inv * M * (U.inv).map (qFrob p)) (hU p hp)
  have hL : U.inv * (S₂.frobMat p * (U.val).map (qFrob p)) * (U.inv).map (qFrob p) =
      U.inv * S₂.frobMat p := by
    calc U.inv * (S₂.frobMat p * (U.val).map (qFrob p)) * (U.inv).map (qFrob p)
        = U.inv * S₂.frobMat p * ((U.val).map (qFrob p) * (U.inv).map (qFrob p)) := by
            simp only [Matrix.mul_assoc]
      _ = U.inv * S₂.frobMat p * (U.val * U.inv).map (qFrob p) := by rw [← Matrix.map_mul]
      _ = U.inv * S₂.frobMat p := by rw [h2, mul_one]
  have hR : U.inv * (U.val * S₁.frobMat p) * (U.inv).map (qFrob p) =
      S₁.frobMat p * (U.inv).map (qFrob p) := by
    calc U.inv * (U.val * S₁.frobMat p) * (U.inv).map (qFrob p)
        = (U.inv * U.val) * S₁.frobMat p * (U.inv).map (qFrob p) := by
            simp only [Matrix.mul_assoc]
      _ = S₁.frobMat p * (U.inv).map (qFrob p) := by rw [U.inv_val, one_mul]
  rw [hL, hR] at hstep; exact hstep.symm

theorem isGaugeRelated_trans {r : ℕ} {S₁ S₂ S₃ : HabiroAbsoluteShtuka r}
    (h12 : S₁.IsGaugeRelated S₂) (h23 : S₂.IsGaugeRelated S₃) :
    S₁.IsGaugeRelated S₃ := by
  rcases h12 with ⟨U, hU⟩; rcases h23 with ⟨V, hV⟩
  refine ⟨V * U, fun p hp => ?_⟩
  change S₃.frobMat p * (V.val * U.val).map (qFrob p) = (V.val * U.val) * S₁.frobMat p
  rw [Matrix.map_mul, ← Matrix.mul_assoc, hV p hp, Matrix.mul_assoc, hU p hp, Matrix.mul_assoc]

/-- `q = 1` determinant invariance under gauge equivalence. -/
theorem eval_one_det_eq_of_isGaugeRelated {r : ℕ} {S₁ S₂ : HabiroAbsoluteShtuka r}
    (h : S₁.IsGaugeRelated S₂) (p : ℕ) (hp : 1 ≤ p) :
    ((S₂.frobMat p).map (Polynomial.eval 1)).det =
      ((S₁.frobMat p).map (Polynomial.eval 1)).det := by
  rcases h with ⟨U, hU⟩
  have heval_frob : ∀ (f : ℤ[X]), (qFrob p f).eval 1 = f.eval 1 := fun f => by
    change ((Polynomial.evalRingHom (1 : ℤ)).comp (qFrob p)) f = Polynomial.evalRingHom 1 f
    congr 1; ext <;> simp
  have hmap_eq : ((U.val).map (qFrob p)).map (Polynomial.eval 1) = (U.val).map (Polynomial.eval 1) := by
    apply Matrix.ext; intro i j; simp [heval_frob]
  have h1 := congr_arg (Matrix.map · (Polynomial.evalRingHom (1 : ℤ))) (hU p hp)
  simp only [Matrix.map_mul] at h1
  have hcoe : (⇑(Polynomial.evalRingHom (1 : ℤ))) = Polynomial.eval 1 := rfl
  rw [hcoe, hmap_eq] at h1
  have hdet := congr_arg Matrix.det h1
  rw [Matrix.det_mul, Matrix.det_mul] at hdet
  have hU_inv := congr_arg (Matrix.map · (Polynomial.evalRingHom (1 : ℤ))) (Units.mul_inv U)
  simp only [Matrix.map_mul] at hU_inv
  have h1_map : (1 : Matrix (Fin r) (Fin r) ℤ[X]).map (Polynomial.evalRingHom (1 : ℤ)) = 1 := by
    apply Matrix.ext; intro i j; by_cases hij : i = j <;> simp [Matrix.one_apply, hij]
  rw [h1_map, hcoe] at hU_inv
  have hU_det_ne : ((U.val).map (Polynomial.eval 1)).det ≠ 0 := by
    intro h0; have hd := congr_arg Matrix.det hU_inv
    rw [Matrix.det_mul, Matrix.det_one, h0, zero_mul] at hd; exact zero_ne_one hd
  exact mul_right_cancel₀ hU_det_ne (by linarith)

/-- Concrete rank-1 Tate-twist absolute shtuka `ℋ(1)`: `M p = ![![[p]_q]]`. -/
noncomputable def habiroTateTwistShtuka : HabiroAbsoluteShtuka 1 where
  frobMat p := ![![qInt p]]
  frobMat_one := by ext i j; fin_cases i; fin_cases j; simp [qInt]
  frobMat_mul p l _ _ := by ext i j; fin_cases i; fin_cases j; simp [Matrix.mul_apply, qInt_mul_qFrob]

theorem habiroTateTwistShtuka_spec (p : ℕ) :
    (habiroTateTwistShtuka.frobMat p).det = qInt p ∧
    ((habiroTateTwistShtuka.frobMat p).det).eval 1 = (p : ℤ) := by
  simp [habiroTateTwistShtuka]

/-- Concrete rank-1 Tate-weight-`r` Habiro absolute shtuka `ℋ(r)`: `M p = ![![[p]_q^r]]`. -/
noncomputable def habiroTateWeightShtuka (r : ℕ) : HabiroAbsoluteShtuka 1 where
  frobMat p := ![![(qInt p) ^ r]]
  frobMat_one := by refine Matrix.ext fun i j => ?_; fin_cases i; fin_cases j; simp [qInt]
  frobMat_mul p l _ _ := by
    refine Matrix.ext fun i j => ?_; fin_cases i; fin_cases j
    simp [Matrix.mul_apply, map_pow, ← mul_pow, qInt_mul_qFrob]

/-- Concrete rank-2 Kummer/valuation Habiro absolute shtuka `M p = ![![1, v p (X^p - 1)], ![0, [p]_q]]`. -/
noncomputable def habiroKummerShtuka (v : ℕ → ℤ) (hv1 : v 1 = 0)
    (hvmul : ∀ p l : ℕ, 1 ≤ p → 1 ≤ l → v (p * l) = v p + v l) : HabiroAbsoluteShtuka 2 where
  frobMat p := ![![1, C (v p) * ((X : ℤ[X]) ^ p - 1)], ![0, qInt p]]
  frobMat_one := by ext i j; fin_cases i <;> fin_cases j <;> simp [hv1, qInt]
  frobMat_mul p l hp hl := by
    apply Matrix.ext; intro i j; fin_cases i <;> fin_cases j
    · simp [Matrix.mul_apply, Fin.sum_univ_two]
    · simp only [Matrix.mul_apply, Fin.sum_univ_two, Matrix.map_apply]
      change (1 : ℤ[X]) * qFrob p (C (v l) * ((X : ℤ[X]) ^ l - 1)) +
        (C (v p) * ((X : ℤ[X]) ^ p - 1)) * qFrob p (qInt l) =
        C (v (p * l)) * ((X : ℤ[X]) ^ (p * l) - 1)
      have h1 : ((X : ℤ[X]) ^ p - 1) * qFrob p (qInt l) = (X : ℤ[X]) ^ (p * l) - 1 := by
        simpa [map_mul, map_sub, qFrob_X_pow] using congr_arg (qFrob p) (X_sub_one_mul_qInt l)
      rw [one_mul, map_mul, qFrob_C, map_sub, map_one, qFrob_X_pow, hvmul p l hp hl, map_add,
        mul_assoc, h1]; ring
    · simp [Matrix.mul_apply, Fin.sum_univ_two]
    · simp [Matrix.mul_apply, Fin.sum_univ_two, qInt_mul_qFrob]

noncomputable def habiroPrimeKummerShtuka (q₀ : ℕ) : HabiroAbsoluteShtuka 2 :=
  habiroKummerShtuka (fun n => (n.factorization q₀ : ℤ)) (by simp)
    (fun p l hp hl => by rw [Nat.factorization_mul (by omega) (by omega), Finsupp.add_apply, Nat.cast_add])

theorem habiroPrimeKummerShtuka_det (q₀ p : ℕ) :
    ((habiroPrimeKummerShtuka q₀).frobMat p).det = qInt p := by
  simp [habiroPrimeKummerShtuka, habiroKummerShtuka, Matrix.det_fin_two]

/-- Exact gauge-invariant non-splitting obstruction for `habiroKummerShtuka v`. -/
theorem habiroKummerShtuka_not_split (v : ℕ → ℤ) (p : ℕ) (hp : 1 ≤ p) (hvp : v p ≠ 0) :
    ¬ ∃ f : ℤ[X], C (v p) * ((X : ℤ[X]) ^ p - 1) = f * qInt p - qFrob p f := by
  have heval_frob : ∀ m (g : ℤ[X]), (qFrob m g).eval 1 = g.eval 1 := fun m g => by
    change ((Polynomial.evalRingHom (1 : ℤ)).comp (qFrob m)) g = Polynomial.evalRingHom 1 g
    congr 1; ext <;> simp
  have hderiv_frob : ∀ m (g : ℤ[X]),
      (Polynomial.derivative (qFrob m g)).eval 1 = (m : ℤ) * (Polynomial.derivative g).eval 1 := by
    intro m g
    induction g using Polynomial.induction_on' with
    | add g1 g2 hg1 hg2 => simp [map_add, hg1, hg2, mul_add]
    | monomial n c =>
      have hmon : qFrob m (Polynomial.monomial n c) = Polynomial.monomial (m * n) c := by
        rw [← Polynomial.C_mul_X_pow_eq_monomial, map_mul, qFrob_C, qFrob_X_pow,
          Polynomial.C_mul_X_pow_eq_monomial]
      rw [hmon, Polynomial.derivative_monomial, Polynomial.derivative_monomial]
      simp only [Polynomial.eval_monomial, one_pow, mul_one]; push_cast; ring
  rintro ⟨f, hf⟩
  have hval := congr_arg (Polynomial.eval 1) hf
  have hder := congr_arg (fun g : ℤ[X] => 2 * (Polynomial.derivative g).eval 1) hf
  simp only [Polynomial.eval_mul, Polynomial.eval_sub, Polynomial.eval_C, Polynomial.eval_pow,
    Polynomial.eval_X, Polynomial.eval_one, one_pow, sub_self, mul_zero,
    qInt_eval_one, heval_frob] at hval
  rw [Polynomial.derivative_mul, Polynomial.derivative_C, zero_mul, zero_add, map_sub,
    Polynomial.derivative_X_pow, Polynomial.derivative_one, sub_zero,
    map_sub, Polynomial.derivative_mul, Polynomial.eval_sub, Polynomial.eval_add,
    Polynomial.eval_mul, Polynomial.eval_mul, Polynomial.eval_mul, Polynomial.eval_mul,
    Polynomial.eval_C, Polynomial.eval_C, Polynomial.eval_pow, Polynomial.eval_X, one_pow, mul_one,
    qInt_eval_one, hderiv_frob] at hder
  have hqder := qInt_deriv_eval_one p
  have hpZ : (p : ℤ) ≠ 0 := by exact_mod_cast (by omega : p ≠ 0)
  have h0 : 2 * ((p : ℤ) * v p) = 0 := by
    linear_combination hder + f.eval 1 * hqder - (p : ℤ) * hval
  have : (p : ℤ) * v p = 0 := by omega
  exact hvp ((mul_eq_zero.mp this).resolve_left hpZ)

noncomputable def rationalValWeight (a c m : ℕ) : ℤ :=
  ∑ q₀ ∈ (a * c).primeFactors,
    (((a.factorization q₀ : ℤ) - (c.factorization q₀ : ℤ)) * (m.factorization q₀ : ℤ))

noncomputable def habiroRationalKummerShtuka (a c : ℕ) : HabiroAbsoluteShtuka 2 :=
  habiroKummerShtuka (rationalValWeight a c) (by simp [rationalValWeight])
    (fun p l hp hl => by
      unfold rationalValWeight; rw [← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun q₀ _ => ?_
      rw [Nat.factorization_mul (by omega) (by omega), Finsupp.add_apply, Nat.cast_add]; ring)

theorem habiroRationalKummerShtuka_not_split_of_ne (a c : ℕ) (ha : 1 ≤ a) (hc : 1 ≤ c)
    (hne : a ≠ c) :
    ∃ p : ℕ, 1 ≤ p ∧
      ¬ ∃ f : ℤ[X],
        C (rationalValWeight a c p) * ((X : ℤ[X]) ^ p - 1) = f * qInt p - qFrob p f := by
  have hfac_ne : a.factorization ≠ c.factorization := fun h => hne (by
    rw [← Nat.prod_factorization_pow_eq_self (by omega : a ≠ 0),
        ← Nat.prod_factorization_pow_eq_self (by omega : c ≠ 0), h])
  obtain ⟨p, hp_ne⟩ : ∃ p : ℕ, a.factorization p ≠ c.factorization p := by
    by_contra hall; push Not at hall; exact hfac_ne (Finsupp.ext hall)
  have hpp : p.Prime := by
    by_cases hpa : a.factorization p ≠ 0
    · exact Nat.prime_of_mem_primeFactors (Nat.support_factorization a ▸ Finsupp.mem_support_iff.mpr hpa)
    · push Not at hpa; have hpc : c.factorization p ≠ 0 := by omega
      exact Nat.prime_of_mem_primeFactors (Nat.support_factorization c ▸ Finsupp.mem_support_iff.mpr hpc)
  have hp_mem : p ∈ (a * c).primeFactors := by
    rw [Nat.mem_primeFactors]; refine ⟨hpp, ?_, by positivity⟩
    by_cases hpa : a.factorization p ≠ 0
    · exact dvd_mul_of_dvd_left
        (Nat.dvd_of_mem_primeFactors (Nat.support_factorization a ▸ Finsupp.mem_support_iff.mpr hpa)) c
    · push Not at hpa; have hpc : c.factorization p ≠ 0 := by omega
      exact dvd_mul_of_dvd_right
        (Nat.dvd_of_mem_primeFactors (Nat.support_factorization c ▸ Finsupp.mem_support_iff.mpr hpc)) a
  have hval : rationalValWeight a c p = (a.factorization p : ℤ) - (c.factorization p : ℤ) := by
    unfold rationalValWeight; rw [Finset.sum_eq_single p]
    · rw [hpp.factorization_self]; ring
    · intro q₀ _ hqp; have hqp0 : p.factorization q₀ = 0 := by
        rw [hpp.factorization, Finsupp.single_eq_of_ne hqp]
      simp [hqp0]
    · intro hnot; exact absurd hp_mem hnot
  have hvne : rationalValWeight a c p ≠ 0 := by rw [hval]; intro h0; apply hp_ne; omega
  exact ⟨p, hpp.one_le, habiroKummerShtuka_not_split (rationalValWeight a c) p hpp.one_le hvne⟩

end ConcreteHabiroShtuka

section QFrobWronskian

theorem qInt_abc_lift (a b : ℕ) : qInt a + (X : ℤ[X]) ^ a * qInt b = qInt (a + b) := by
  unfold qInt; rw [Finset.sum_range_add, Finset.mul_sum]; congr 1
  exact Finset.sum_congr rfl fun _ _ => by rw [pow_add]

/-- The `q`-Frobenius Wronskian `𝒲_p(a, b)(q) = [a]_q φ_p([a + b]_q) - φ_p([a]_q) [a + b]_q ∈ ℤ[X]`. -/
noncomputable def qFrobWronskian (p a b : ℕ) : ℤ[X] :=
  qInt a * qFrob p (qInt (a + b)) - qFrob p (qInt a) * qInt (a + b)

theorem qFrobWronskian_three_way (p a b : ℕ) :
    qFrobWronskian p a b =
      (X : ℤ[X]) ^ (p * a) * qInt a * qFrob p (qInt b) -
        (X : ℤ[X]) ^ a * qFrob p (qInt a) * qInt b := by
  unfold qFrobWronskian; rw [← qInt_abc_lift a b, map_add, map_mul, qFrob_X_pow]; ring

theorem qFrobWronskian_eval_one (p a b : ℕ) : (qFrobWronskian p a b).eval 1 = 0 := by
  have heval_frob : ∀ m (f : ℤ[X]), (qFrob m f).eval 1 = f.eval 1 := fun m f => by
    change ((Polynomial.evalRingHom (1 : ℤ)).comp (qFrob m)) f = Polynomial.evalRingHom 1 f
    congr 1; ext <;> simp
  simp [qFrobWronskian, heval_frob]

theorem deriv_qFrob_eval_one (p : ℕ) (f : ℤ[X]) :
    (Polynomial.derivative (qFrob p f)).eval 1 = (p : ℤ) * (Polynomial.derivative f).eval 1 := by
  induction f using Polynomial.induction_on' with
  | add g h hg hh => simp [map_add, hg, hh, mul_add]
  | monomial n c =>
    have hmon : qFrob p (Polynomial.monomial n c) = Polynomial.monomial (p * n) c := by
      rw [← Polynomial.C_mul_X_pow_eq_monomial, map_mul, qFrob_C, qFrob_X_pow,
        Polynomial.C_mul_X_pow_eq_monomial]
    rw [hmon, Polynomial.derivative_monomial, Polynomial.derivative_monomial]
    simp only [Polynomial.eval_monomial, one_pow, mul_one]; push_cast; ring

theorem qFrobWronskian_deriv_eval_one (p a b : ℕ) :
    2 * (Polynomial.derivative (qFrobWronskian p a b)).eval 1 =
      ((p : ℤ) - 1) * (a : ℤ) * (b : ℤ) * ((a : ℤ) + (b : ℤ)) := by
  have heval_frob : ∀ m (f : ℤ[X]), (qFrob m f).eval 1 = f.eval 1 := fun m f => by
    change ((Polynomial.evalRingHom (1 : ℤ)).comp (qFrob m)) f = Polynomial.evalRingHom 1 f
    congr 1; ext <;> simp
  unfold qFrobWronskian
  rw [map_sub, Polynomial.eval_sub, Polynomial.derivative_mul, Polynomial.derivative_mul,
    Polynomial.eval_add, Polynomial.eval_add, Polynomial.eval_mul, Polynomial.eval_mul,
    Polynomial.eval_mul, Polynomial.eval_mul, heval_frob, heval_frob,
    deriv_qFrob_eval_one, deriv_qFrob_eval_one, qInt_eval_one, qInt_eval_one]
  have hda := qInt_deriv_eval_one a
  have hdc := qInt_deriv_eval_one (a + b)
  push_cast at hdc ⊢
  linear_combination (a : ℤ) * ((p : ℤ) - 1) * hdc - ((a : ℤ) + (b : ℤ)) * ((p : ℤ) - 1) * hda

theorem qInt_dvd_of_dvd {d n : ℕ} (h : d ∣ n) : qInt d ∣ qInt n := by
  rcases h with ⟨k, rfl⟩; exact ⟨qFrob d (qInt k), (qInt_mul_qFrob d k).symm⟩

/-- Exact `ℤ[q]` Bézout coprimality of `q`-integers. -/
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
            have := le_max_left (-a0) b0; have := le_max_right (0 : ℤ) (max (-a0) b0); linarith
          have hk_pos : 0 < k := by have := le_max_left (0 : ℤ) (max (-a0) b0); linarith
          nlinarith
        have hvZ : 0 ≤ vZ := by
          have hk2 : b0 + 1 ≤ k := by
            have := le_max_right (-a0) b0; have := le_max_right (0 : ℤ) (max (-a0) b0); linarith
          have hk_pos : 0 < k := by have := le_max_left (0 : ℤ) (max (-a0) b0); linarith
          nlinarith
        refine ⟨uZ.toNat, vZ.toNat, ?_⟩
        zify; rw [Int.toNat_of_nonneg huZ, Int.toNat_of_nonneg hvZ]; dsimp only [uZ, vZ]
        have hbez' : (1 : ℤ) = (r : ℤ) * a0 + (N : ℤ) * b0 := by simpa [a0, b0] using hbez
        linear_combination -hbez'
      refine ⟨qFrob r (qInt u), -(X : ℤ[X]) * qFrob N (qInt v), ?_⟩
      have h1 : qFrob r (qInt u) * qInt r = qInt (r * u) := by rw [mul_comm, qInt_mul_qFrob]
      have h2 : (-(X : ℤ[X]) * qFrob N (qInt v)) * qInt N = -(X : ℤ[X]) * qInt (N * v) := by
        rw [mul_assoc, mul_comm (qFrob N (qInt v)), qInt_mul_qFrob]
      rw [h1, h2]
      have heq : r * u = 1 + N * v := by nlinarith
      rw [heq, ← qInt_abc_lift 1 (N * v)]; simp [qInt]

theorem qInt_dvd_qFrob_of_coprime {r N : ℕ} (hcop : Nat.Coprime r N) :
    qInt N ∣ qFrob r (qInt N) := by
  have hdvd : qInt N ∣ qInt r * qFrob r (qInt N) := by
    rw [qInt_mul_qFrob, mul_comm]; exact qInt_dvd_of_dvd (dvd_mul_right N r)
  exact (qInt_isCoprime_of_coprime hcop).symm.dvd_of_dvd_mul_left hdvd

theorem qFrobWronskian_orbit_drop_dvd_of_mul (p r e a b : ℕ) (he : 1 ≤ e)
    (hcop : Nat.Coprime r p) (hdvd : p ^ e ∣ a ∨ p ^ e ∣ b ∨ p ^ e ∣ (a + b)) :
    qFrob p (qInt (p ^ (e - 1))) ∣ qFrobWronskian (p * r) a b := by
  have hstep : qFrob p (qInt (p ^ (e - 1))) ∣ qInt (p ^ e) := by
    have hpow : p ^ e = p * p ^ (e - 1) := by
      conv_lhs => rw [show e = (e - 1) + 1 by omega, pow_succ, mul_comm]
    rw [hpow, ← qInt_mul_qFrob p (p ^ (e - 1))]; exact dvd_mul_left _ _
  have hfrob_step : qFrob p (qInt (p ^ (e - 1))) ∣ qFrob (p * r) (qInt (p ^ (e - 1))) := by
    have h1 := map_dvd (qFrob p) (qInt_dvd_qFrob_of_coprime (hcop.pow_right (e - 1)))
    rwa [qFrob_comp] at h1
  have hpe1 : p ^ (e - 1) ∣ p ^ e := pow_dvd_pow p (by omega)
  rcases hdvd with ha | hb | hc
  · unfold qFrobWronskian
    exact dvd_sub (dvd_mul_of_dvd_left (hstep.trans (qInt_dvd_of_dvd ha)) _)
      (dvd_mul_of_dvd_left (hfrob_step.trans (map_dvd (qFrob (p * r)) (qInt_dvd_of_dvd (hpe1.trans ha)))) _)
  · rw [qFrobWronskian_three_way]
    exact dvd_sub (dvd_mul_of_dvd_right (hfrob_step.trans (map_dvd (qFrob (p * r)) (qInt_dvd_of_dvd (hpe1.trans hb)))) _)
      (dvd_mul_of_dvd_right (hstep.trans (qInt_dvd_of_dvd hb)) _)
  · unfold qFrobWronskian
    exact dvd_sub (dvd_mul_of_dvd_right (hfrob_step.trans (map_dvd (qFrob (p * r)) (qInt_dvd_of_dvd (hpe1.trans hc)))) _)
      (dvd_mul_of_dvd_right (hstep.trans (qInt_dvd_of_dvd hc)) _)

/-- Global radical-Frobenius Wronskian simultaneous multi-prime drop in `ℤ[q]`. -/
theorem qFrobWronskian_global_radical_drop_dvd (a b : ℕ) (ha : 0 < a) (hb : 0 < b)
    (hcop : Nat.Coprime a b) :
    let c := a + b
    let S := (a * b * c).primeFactors
    let R := ∏ p ∈ S, p
    (∏ p ∈ S, qFrob p (qInt (p ^ ((a * b * c).factorization p - 1)))) ∣
      qFrobWronskian R a b := by
  intro c S R
  have hc : 0 < c := by omega
  refine Finset.prod_dvd_of_coprime ?_ ?_
  · intro p hp l hl hpl
    have hpp : p.Prime := Nat.prime_of_mem_primeFactors hp
    have hlp : l.Prime := Nat.prime_of_mem_primeFactors hl
    have hpe : 1 ≤ (a * b * c).factorization p :=
      Nat.pos_of_ne_zero (Finsupp.mem_support_iff.mp (Nat.support_factorization (a * b * c) ▸ hp))
    have hle : 1 ≤ (a * b * c).factorization l :=
      Nat.pos_of_ne_zero (Finsupp.mem_support_iff.mp (Nat.support_factorization (a * b * c) ▸ hl))
    have hp_dvd : qFrob p (qInt (p ^ ((a * b * c).factorization p - 1))) ∣
        qInt (p ^ ((a * b * c).factorization p)) := by
      have hpow : p ^ ((a * b * c).factorization p) =
          p * p ^ ((a * b * c).factorization p - 1) := by
        conv_lhs => rw [show (a * b * c).factorization p =
          ((a * b * c).factorization p - 1) + 1 by omega, pow_succ, mul_comm]
      rw [hpow, ← qInt_mul_qFrob]; exact dvd_mul_left _ _
    have hl_dvd : qFrob l (qInt (l ^ ((a * b * c).factorization l - 1))) ∣
        qInt (l ^ ((a * b * c).factorization l)) := by
      have hpow : l ^ ((a * b * c).factorization l) =
          l * l ^ ((a * b * c).factorization l - 1) := by
        conv_lhs => rw [show (a * b * c).factorization l =
          ((a * b * c).factorization l - 1) + 1 by omega, pow_succ, mul_comm]
      rw [hpow, ← qInt_mul_qFrob]; exact dvd_mul_left _ _
    rcases qInt_isCoprime_of_coprime (((Nat.coprime_primes hpp hlp).mpr hpl).pow _ _) with ⟨u, v, huv⟩
    rcases hp_dvd with ⟨kp, hkp⟩; rcases hl_dvd with ⟨kl, hkl⟩
    exact ⟨u * kp, v * kl, by linear_combination huv - u * hkp - v * hkl⟩
  · intro p hp
    have hpp : p.Prime := Nat.prime_of_mem_primeFactors hp
    have hpe : 1 ≤ (a * b * c).factorization p :=
      Nat.pos_of_ne_zero (Finsupp.mem_support_iff.mp (Nat.support_factorization (a * b * c) ▸ hp))
    let r : ℕ := ∏ l ∈ S.erase p, l
    have hR_eq : R = p * r := (Finset.mul_prod_erase S (fun x => x) hp).symm
    have hcop_rp : Nat.Coprime r p := Nat.Coprime.prod_left fun l hl =>
      (Nat.coprime_primes (Nat.prime_of_mem_primeFactors (Finset.mem_of_mem_erase hl)) hpp).mpr
        (Finset.ne_of_mem_erase hl)
    set e : ℕ := (a * b * c).factorization p
    have hpow_dvd_abc : p ^ e ∣ a * b * c := Nat.ordProj_dvd (a * b * c) p
    have hcop_ac : Nat.Coprime a c := by simpa [c] using Nat.coprime_self_add_right.mpr hcop
    have hcop_bc : Nat.Coprime b c := by
      simpa [c, add_comm] using Nat.coprime_self_add_right.mpr hcop.symm
    have hdvd_one : p ^ e ∣ a ∨ p ^ e ∣ b ∨ p ^ e ∣ c := by
      by_cases hpa : p ∣ a
      · left
        have hnb : ¬ p ∣ b := fun hpb => hpp.not_dvd_one (hcop.gcd_eq_one ▸ Nat.dvd_gcd hpa hpb)
        have hnc : ¬ p ∣ c := fun hpc => hpp.not_dvd_one (hcop_ac.gcd_eq_one ▸ Nat.dvd_gcd hpa hpc)
        have hcop_p_bc : Nat.Coprime (p ^ e) (b * c) :=
          ((hpp.coprime_iff_not_dvd.mpr hnb).mul_right (hpp.coprime_iff_not_dvd.mpr hnc)).pow_left e
        rw [show a * b * c = (b * c) * a by ring] at hpow_dvd_abc
        exact hcop_p_bc.dvd_of_dvd_mul_left hpow_dvd_abc
      · by_cases hpb : p ∣ b
        · right; left
          have hnc : ¬ p ∣ c := fun hpc => hpp.not_dvd_one (hcop_bc.gcd_eq_one ▸ Nat.dvd_gcd hpb hpc)
          have hcop_p_ac : Nat.Coprime (p ^ e) (a * c) :=
            ((hpp.coprime_iff_not_dvd.mpr hpa).mul_right (hpp.coprime_iff_not_dvd.mpr hnc)).pow_left e
          rw [show a * b * c = (a * c) * b by ring] at hpow_dvd_abc
          exact hcop_p_ac.dvd_of_dvd_mul_left hpow_dvd_abc
        · right; right
          have hcop_p_ab : Nat.Coprime (p ^ e) (a * b) :=
            ((hpp.coprime_iff_not_dvd.mpr hpa).mul_right (hpp.coprime_iff_not_dvd.mpr hpb)).pow_left e
          exact hcop_p_ab.dvd_of_dvd_mul_left hpow_dvd_abc
    rw [hR_eq]
    exact qFrobWronskian_orbit_drop_dvd_of_mul p r e a b hpe hcop_rp hdvd_one

theorem qFrobWronskian_orbit_drop_dvd (p e a b : ℕ) (he : 1 ≤ e)
    (hdvd : p ^ e ∣ a ∨ p ^ e ∣ b ∨ p ^ e ∣ (a + b)) :
    qFrob p (qInt (p ^ (e - 1))) ∣ qFrobWronskian p a b := by
  simpa using qFrobWronskian_orbit_drop_dvd_of_mul p 1 e a b he (Nat.coprime_one_left p) hdvd

/-- Exact Habiro base-leg cyclotomic residue law at a primitive `p`-th root of unity `ζ`. -/
theorem qFrobWronskian_eval_primitiveRoot_of_dvd {K : Type*} [CommRing K] [IsDomain K]
    (p R a b e : ℕ) (ζ : K) (hζp : ζ ^ p = 1) (hζ1 : ζ ≠ 1)
    (hpR : p ∣ R) (hpc : p ∣ (a + b)) :
    Polynomial.aeval ζ (qFrobWronskian R a b) =
      (((a + b : ℕ) : K)) * Polynomial.aeval ζ (qInt a) ∧
    Polynomial.aeval ζ (qFrob p (qInt (p ^ (e - 1)))) = ((p ^ (e - 1) : ℕ) : K) := by
  have hζR : ζ ^ R = 1 := by rcases hpR with ⟨k, rfl⟩; rw [pow_mul, hζp, one_pow]
  have hζc : ζ ^ (a + b) = 1 := by rcases hpc with ⟨k, hk⟩; rw [hk, pow_mul, hζp, one_pow]
  have hqInt_frob : ∀ m n : ℕ, ζ ^ m = 1 → Polynomial.aeval ζ (qFrob m (qInt n)) = (n : K) := by
    intro m n hm
    have hcomp : Polynomial.aeval ζ (qFrob m (qInt n)) = Polynomial.aeval (ζ ^ m) (qInt n) := by
      unfold qFrob qInt; simp [map_sum, map_pow, ← pow_mul]
    rw [hcomp, hm]; simp [qInt, map_sum]
  have hqInt_c : Polynomial.aeval ζ (qInt (a + b)) = 0 := by
    have h1 := congr_arg (Polynomial.aeval ζ) (X_sub_one_mul_qInt (a + b))
    simp only [map_mul, map_sub, map_pow, map_one, Polynomial.aeval_X, hζc, sub_self] at h1
    exact (mul_eq_zero.mp h1).resolve_left (sub_ne_zero.mpr hζ1)
  constructor
  · unfold qFrobWronskian
    rw [map_sub, map_mul, map_mul, hqInt_frob R (a + b) hζR, hqInt_c, mul_zero, sub_zero, mul_comm]
  · exact hqInt_frob p (p ^ (e - 1)) hζp

/-- Sparse-fewnomial no-degree-ceiling wall: `F(1) = K`, `‖F‖₂² = K`, yet `deg F = N - 1`. -/
theorem sparse_fewnomial_no_degree_ceiling (K N : ℕ) (hK : 2 ≤ K) (hKN : K ≤ N) :
    let F : ℤ[X] := 1 + ∑ j ∈ Finset.Icc 1 (K - 1), (X : ℤ[X]) ^ (N - j)
    F.eval 1 = (K : ℤ) ∧
    F.support.sum (fun d => (F.coeff d) ^ 2) = (K : ℤ) ∧
    F.natDegree = N - 1 := by
  intro F
  have hinj : Set.InjOn (fun j : ℕ => N - j) (Finset.Icc 1 (K - 1) : Set ℕ) := by
    intro i hi j hj hij
    have hi' := Finset.mem_Icc.mp (Finset.mem_coe.mp hi)
    have hj' := Finset.mem_Icc.mp (Finset.mem_coe.mp hj)
    dsimp only at hij; omega
  have h0_not_mem : (0 : ℕ) ∉ (Finset.Icc 1 (K - 1)).image (fun j => N - j) := by
    simp only [Finset.mem_image, Finset.mem_Icc, not_exists, not_and]; intro j hj; omega
  have hF_eq : F = ∑ d ∈ insert 0 ((Finset.Icc 1 (K - 1)).image (fun j => N - j)),
      (X : ℤ[X]) ^ d := by
    dsimp only [F]; rw [Finset.sum_insert h0_not_mem, pow_zero, Finset.sum_image hinj]
  have hcoeff : ∀ d : ℕ, F.coeff d =
      if d ∈ insert 0 ((Finset.Icc 1 (K - 1)).image (fun j => N - j)) then 1 else 0 := by
    intro d; rw [hF_eq, Polynomial.finsetSum_coeff]; simp_rw [Polynomial.coeff_X_pow]
    by_cases hd : d ∈ insert 0 ((Finset.Icc 1 (K - 1)).image (fun j => N - j))
    · rw [if_pos hd, Finset.sum_ite_eq _ d, if_pos hd]
    · rw [if_neg hd, Finset.sum_ite_eq _ d, if_neg hd]
  have hsupp : F.support = insert 0 ((Finset.Icc 1 (K - 1)).image (fun j => N - j)) := by
    ext d; simp only [Polynomial.mem_support_iff, hcoeff d]; split_ifs with h <;> simp [h]
  have hcard : (insert 0 ((Finset.Icc 1 (K - 1)).image (fun j => N - j))).card = K := by
    rw [Finset.card_insert_of_notMem h0_not_mem, Finset.card_image_of_injOn hinj, Nat.card_Icc]; omega
  refine ⟨?_, ?_, ?_⟩
  · dsimp only [F]
    rw [Polynomial.eval_add, Polynomial.eval_one, Polynomial.eval_finsetSum]
    simp only [Polynomial.eval_pow, Polynomial.eval_X, one_pow, Finset.sum_const, Nat.card_Icc,
      nsmul_eq_mul, mul_one]
    rw [show K - 1 + 1 - 1 = K - 1 by omega]; omega
  · rw [hsupp]
    have h1 : ∀ d ∈ insert 0 ((Finset.Icc 1 (K - 1)).image (fun j => N - j)),
        (F.coeff d) ^ 2 = (1 : ℤ) := fun d hd => by simp [hcoeff d, hd]
    rw [Finset.sum_congr rfl h1, Finset.sum_const, hcard, nsmul_eq_mul, mul_one]
  · apply le_antisymm
    · rw [Polynomial.natDegree_le_iff_coeff_eq_zero]; intro d hd
      rw [hcoeff d, if_neg]
      simp only [Finset.mem_insert, Finset.mem_image, Finset.mem_Icc, not_or, not_exists, not_and]
      exact ⟨by omega, fun j hj => by omega⟩
    · apply Polynomial.le_natDegree_of_ne_zero
      have hmem : N - 1 ∈ insert 0 ((Finset.Icc 1 (K - 1)).image (fun j => N - j)) :=
        Finset.mem_insert_of_mem (Finset.mem_image.mpr ⟨1, Finset.mem_Icc.mpr ⟨le_rfl, by omega⟩, rfl⟩)
      rw [hcoeff (N - 1), if_pos hmem]; norm_num

/-- Exact universal 6-nomial identity for `(q - 1)(q^R - 1) 𝒲_R(a, b)(q)`. -/
theorem qFrobWronskian_six_nomial_identity (R a b : ℕ) :
    ((X : ℤ[X]) - 1) * ((X : ℤ[X]) ^ R - 1) * qFrobWronskian R a b =
      (X : ℤ[X]) ^ (R * (a + b) + a) - (X : ℤ[X]) ^ (R * a + (a + b)) -
      (X : ℤ[X]) ^ (R * (a + b)) + (X : ℤ[X]) ^ (R * a) +
      (X : ℤ[X]) ^ (a + b) - (X : ℤ[X]) ^ a := by
  have hmul : ∀ n : ℕ, ((X : ℤ[X]) ^ R - 1) * qFrob R (qInt n) = (X : ℤ[X]) ^ (R * n) - 1 := fun n => by
    simpa [map_mul, map_sub, map_one, qFrob_X_pow] using congr_arg (qFrob R) (X_sub_one_mul_qInt n)
  unfold qFrobWronskian
  calc ((X : ℤ[X]) - 1) * ((X : ℤ[X]) ^ R - 1) *
        (qInt a * qFrob R (qInt (a + b)) - qFrob R (qInt a) * qInt (a + b))
      = (((X : ℤ[X]) - 1) * qInt a) * (((X : ℤ[X]) ^ R - 1) * qFrob R (qInt (a + b))) -
        (((X : ℤ[X]) - 1) * qInt (a + b)) * (((X : ℤ[X]) ^ R - 1) * qFrob R (qInt a)) := by ring
    _ = ((X : ℤ[X]) ^ a - 1) * ((X : ℤ[X]) ^ (R * (a + b)) - 1) -
        ((X : ℤ[X]) ^ (a + b) - 1) * ((X : ℤ[X]) ^ (R * a) - 1) := by
          rw [X_sub_one_mul_qInt, X_sub_one_mul_qInt, hmul, hmul]
    _ = (X : ℤ[X]) ^ (R * (a + b) + a) - (X : ℤ[X]) ^ (R * a + (a + b)) -
        (X : ℤ[X]) ^ (R * (a + b)) + (X : ℤ[X]) ^ (R * a) +
        (X : ℤ[X]) ^ (a + b) - (X : ℤ[X]) ^ a := by simp only [pow_add]; ring

/-- Exact Parseval `L²(S¹)` norm squared `= 6` for `(q - 1)(q^R - 1) 𝒲_R(a, b)(q)`. -/
theorem qFrobWronskian_six_nomial_l2_sq_eq_six (R a b : ℕ)
    (ha : 1 ≤ a) (hb : 1 ≤ b) (hR : 2 ≤ R)
    (hne1 : R * a ≠ a + b) (hne2 : R * b ≠ a + b) :
    let P : ℤ[X] := ((X : ℤ[X]) - 1) * ((X : ℤ[X]) ^ R - 1) * qFrobWronskian R a b
    P.support.sum (fun d => (P.coeff d) ^ 2) = 6 := by
  intro P
  set e0 : ℕ := R * (a + b) + a
  set e1 : ℕ := R * a + (a + b)
  set e2 : ℕ := R * (a + b)
  set e3 : ℕ := R * a
  set e4 : ℕ := a + b
  set e5 : ℕ := a
  have hP : P = (X : ℤ[X]) ^ e0 - (X : ℤ[X]) ^ e1 - (X : ℤ[X]) ^ e2 +
      (X : ℤ[X]) ^ e3 + (X : ℤ[X]) ^ e4 - (X : ℤ[X]) ^ e5 :=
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
      (if d = e4 then 1 else 0) - (if d = e5 then 1 else 0) := fun d => by
    rw [hP]; simp [Polynomial.coeff_X_pow]
  have hsupp : P.support = S := by
    ext d; simp only [Polynomial.mem_support_iff, hcoeff d, S, Finset.mem_insert, Finset.mem_singleton]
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
    intro d hd; simp only [S, Finset.mem_insert, Finset.mem_singleton] at hd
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

end QFrobWronskian

section Rank2ExtensionAndTeichmullerWalls

theorem rank2_extension_chern_ratio_equiv (x2 xy δ C : ℝ) :
    (x2 + 2 * xy ≤ C * (xy + δ)) ↔ (x2 ≤ (C - 2) * xy + C * δ) := by
  constructor <;> intro h <;> linarith

theorem rank2_extension_killing_divisor_floor (x y D : ℝ) :
    (x - D ≤ (x + y) / 2) ↔ (x - y ≤ 2 * D) := by
  constructor <;> intro h <;> linarith

theorem teichmuller_dual_functional_bounds_min_slope (nq xiq B : ℝ)
    (hnq : 0 < nq) (hxiq : 1 ≤ xiq) (hB : 0 < B) (hnorm : xiq ≤ B * nq) :
    -Real.log nq ≤ Real.log B := by
  have h1 : 1 ≤ B * nq := le_trans hxiq hnorm
  have hlog : 0 ≤ Real.log (B * nq) := by
    rw [← Real.log_one]; exact Real.log_le_log zero_lt_one h1
  rw [Real.log_mul hB.ne' hnq.ne'] at hlog; linarith

theorem picardParshin_teichmuller_dual_gives_abc (lc lrad C B₀ K₀ nq xiq B : ℝ)
    (hnq : 0 < nq) (hxiq : 1 ≤ xiq) (hB : 0 < B) (hnorm : xiq ≤ B * nq)
    (hslope : -Real.log nq = (2 / 3 : ℝ) * lc - K₀)
    (hKS : Real.log B ≤ C * lrad + B₀) :
    lc ≤ (3 / 2 : ℝ) * C * lrad + (3 / 2 : ℝ) * (B₀ + K₀) := by
  have hmin := teichmuller_dual_functional_bounds_min_slope nq xiq B hnq hxiq hB hnorm
  linarith

/-- ERH effective Chebotarev polylog-in-degree drift bound. -/
theorem erh_chebotarev_polylog_degree_drift (d dK A : ℝ)
    (hd : 1 ≤ d) (hdK : 0 ≤ dK) (hA : 0 ≤ A) :
    Real.log ((d * (1 + dK)) ^ A) ≤ A * Real.log d + A * dK := by
  have hd_pos : 0 < d := by linarith
  have h1dK_pos : 0 < 1 + dK := by linarith
  rw [Real.log_rpow (mul_pos hd_pos h1dK_pos), Real.log_mul hd_pos.ne' h1dK_pos.ne']
  have hlog_le : Real.log (1 + dK) ≤ dK := by linarith [Real.log_le_sub_one_of_pos h1dK_pos]
  nlinarith

/-- Radical-only lattice volume drowning: for `R > 1, q > 1`, `(R^q)^2 / R > R > 1`. -/
theorem theta_rad_lattice_volume_drowning (R q : ℝ) (hR : 1 < R) (hq : 1 < q) :
    R < (R ^ q) ^ 2 / R ∧ 1 < (R ^ q) ^ 2 / R := by
  have hR_pos : 0 < R := by linarith
  have h2q : (R ^ q) ^ 2 = R ^ (2 * q) := by
    rw [← Real.rpow_natCast (R ^ q) 2, ← Real.rpow_mul hR_pos.le]; ring_nf
  have hdiv : (R ^ q) ^ 2 / R = R ^ (2 * q - 1) := by rw [h2q, ← Real.rpow_sub_one hR_pos.ne']
  rw [hdiv]
  have hlt : R ^ (1 : ℝ) < R ^ (2 * q - 1) := Real.rpow_lt_rpow_of_exponent_lt hR (by linarith)
  rw [Real.rpow_one] at hlt
  exact ⟨hlt, lt_trans hR hlt⟩

end Rank2ExtensionAndTeichmullerWalls

/-! ## Part II — Motivic `H⁰`/`H¹` Classification (Weight 1), Missing-Prime Pochhammer Idempotents,
    Three-Level `GL₂` Hierarchy & Wiener `ℓ¹` Split-Radical Ceiling -/

section MotivicCohomologyClassification

/-- Field-generic `q`-integer `[n]_q = ∑ k < n, X^k ∈ K[X]`. -/
noncomputable def qIntK (K : Type*) [CommRing K] (n : ℕ) : K[X] :=
  ∑ k ∈ Finset.range n, (X : K[X]) ^ k

/-- Field-generic Frobenius endomorphism `φ_m : K[X] →+* K[X]` sending `X ↦ X^m`. -/
noncomputable def qFrobK (K : Type*) [CommRing K] (m : ℕ) : K[X] →+* K[X] :=
  Polynomial.eval₂RingHom Polynomial.C ((X : K[X]) ^ m)

@[simp]
theorem qFrobK_C {K : Type*} [CommRing K] (m : ℕ) (c : K) : qFrobK K m (C c) = C c := by
  simp [qFrobK]

@[simp]
theorem qFrobK_X {K : Type*} [CommRing K] (m : ℕ) : qFrobK K m X = X ^ m := by
  simp [qFrobK]

@[simp]
theorem qFrobK_X_pow {K : Type*} [CommRing K] (m k : ℕ) : qFrobK K m (X ^ k) = X ^ (m * k) := by
  rw [map_pow, qFrobK_X, ← pow_mul]

theorem qFrobK_comp {K : Type*} [CommRing K] (m n : ℕ) (f : K[X]) :
    qFrobK K m (qFrobK K n f) = qFrobK K (m * n) f := by
  change ((qFrobK K m).comp (qFrobK K n)) f = qFrobK K (m * n) f
  congr 1; ext <;> simp [pow_mul]

theorem X_sub_one_mul_qIntK {K : Type*} [CommRing K] (n : ℕ) :
    ((X : K[X]) - 1) * qIntK K n = (X : K[X]) ^ n - 1 := by
  unfold qIntK; rw [mul_comm]; exact geom_sum_mul (X : K[X]) n

theorem qIntK_mul_qFrobK {K : Type*} [CommRing K] [IsDomain K] (m n : ℕ) :
    qIntK K m * qFrobK K m (qIntK K n) = qIntK K (m * n) := by
  have hX1 : ((X : K[X]) - 1) ≠ 0 := by
    intro h; have := congr_arg (fun p : K[X] => p.eval 0) h; simp at this
  apply mul_left_cancel₀ hX1
  calc (X - 1) * (qIntK K m * qFrobK K m (qIntK K n))
      = ((X - 1) * qIntK K m) * qFrobK K m (qIntK K n) := by ring
    _ = (X ^ m - 1) * qFrobK K m (qIntK K n) := by rw [X_sub_one_mul_qIntK]
    _ = qFrobK K m ((X - 1) * qIntK K n) := by simp [map_mul, map_sub]
    _ = qFrobK K m (X ^ n - 1) := by rw [X_sub_one_mul_qIntK]
    _ = X ^ (m * n) - 1 := by simp [map_sub]
    _ = (X - 1) * qIntK K (m * n) := (X_sub_one_mul_qIntK (m * n)).symm

@[simp]
theorem qIntK_eval_one {K : Type*} [CommRing K] (n : ℕ) : (qIntK K n).eval 1 = (n : K) := by
  simp [qIntK, eval_finsetSum]

theorem qIntK_deriv_eval_one {K : Type*} [CommRing K] (n : ℕ) :
    (2 : K) * (Polynomial.derivative (qIntK K n)).eval 1 = (n : K) * ((n : K) - 1) := by
  induction n with
  | zero => simp [qIntK]
  | succ k ih =>
    have hstep : qIntK K (k + 1) = qIntK K k + X ^ k := by simp [qIntK, Finset.sum_range_succ]
    rw [hstep, map_add, Polynomial.eval_add, Polynomial.derivative_X_pow,
      Polynomial.eval_mul, Polynomial.eval_C, Polynomial.eval_pow, Polynomial.eval_X,
      one_pow, mul_one, Nat.cast_succ]
    linear_combination ih

theorem qFrobK_eval_one {K : Type*} [CommRing K] (m : ℕ) (f : K[X]) :
    (qFrobK K m f).eval 1 = f.eval 1 := by
  change ((Polynomial.evalRingHom (1 : K)).comp (qFrobK K m)) f = Polynomial.evalRingHom 1 f
  congr 1; ext <;> simp

theorem qFrobK_deriv_eval_one {K : Type*} [CommRing K] (m : ℕ) (f : K[X]) :
    (Polynomial.derivative (qFrobK K m f)).eval 1 = (m : K) * (Polynomial.derivative f).eval 1 := by
  induction f using Polynomial.induction_on' with
  | add g h hg hh => simp [map_add, hg, hh, mul_add]
  | monomial n c =>
    have hmon : qFrobK K m (Polynomial.monomial n c) = Polynomial.monomial (m * n) c := by
      rw [← Polynomial.C_mul_X_pow_eq_monomial, map_mul, qFrobK_C, qFrobK_X_pow,
        Polynomial.C_mul_X_pow_eq_monomial]
    rw [hmon, Polynomial.derivative_monomial, Polynomial.derivative_monomial]
    simp only [Polynomial.eval_monomial, one_pow, mul_one, Nat.cast_mul]; ring

theorem qFrobK_coeff_mul {K : Type*} [CommRing K] (m : ℕ) (hm : 1 ≤ m) (f : K[X]) (k : ℕ) :
    (qFrobK K m f).coeff (m * k) = f.coeff k := by
  induction f using Polynomial.induction_on' with
  | add p q hp hq => simp [map_add, Polynomial.coeff_add, hp, hq]
  | monomial n a =>
    have hmon : qFrobK K m (Polynomial.monomial n a) = Polynomial.monomial (m * n) a := by
      rw [← Polynomial.C_mul_X_pow_eq_monomial, map_mul, qFrobK_C, qFrobK_X_pow,
        Polynomial.C_mul_X_pow_eq_monomial]
    rw [hmon, Polynomial.coeff_monomial, Polynomial.coeff_monomial]
    by_cases hkn : n = k
    · subst hkn; simp
    · have hmn : m * n ≠ m * k := fun h => hkn (Nat.eq_of_mul_eq_mul_left (by omega) h)
      simp [hkn, hmn]

theorem qFrobK_coeff_eq_zero_of_not_dvd {K : Type*} [CommRing K] (m : ℕ) (f : K[X]) {r : ℕ}
    (hr : ¬ m ∣ r) :
    (qFrobK K m f).coeff r = 0 := by
  induction f using Polynomial.induction_on' with
  | add p q hp hq => simp [map_add, Polynomial.coeff_add, hp, hq]
  | monomial n a =>
    have hmon : qFrobK K m (Polynomial.monomial n a) = Polynomial.monomial (m * n) a := by
      rw [← Polynomial.C_mul_X_pow_eq_monomial, map_mul, qFrobK_C, qFrobK_X_pow,
        Polynomial.C_mul_X_pow_eq_monomial]
    rw [hmon, Polynomial.coeff_monomial]
    have hne : m * n ≠ r := fun h => hr ⟨n, h.symm⟩
    simp [hne]

theorem qFrobK_natDegree {K : Type*} [CommRing K] (m : ℕ) (hm : 1 ≤ m) (f : K[X]) :
    (qFrobK K m f).natDegree = m * f.natDegree := by
  by_cases hf : f = 0
  · subst hf; simp
  · apply le_antisymm
    · rw [Polynomial.natDegree_le_iff_coeff_eq_zero]; intro r hr
      by_cases hdvd : m ∣ r
      · rcases hdvd with ⟨k, rfl⟩
        rw [qFrobK_coeff_mul m hm f k]
        exact Polynomial.coeff_eq_zero_of_natDegree_lt (Nat.lt_of_mul_lt_mul_left hr)
      · exact qFrobK_coeff_eq_zero_of_not_dvd m f hdvd
    · apply Polynomial.le_natDegree_of_ne_zero
      rw [qFrobK_coeff_mul m hm f f.natDegree]
      exact Polynomial.leadingCoeff_ne_zero.mpr hf

/-- **Complete Motivic `H⁰` Classification Across All Tate Weights (`r ≥ 0`):**
over any characteristic-0 field `K`, `f * [2]_q^r = φ_2(f) ↔ ∃ c : K, f = C c * (X - 1)^r`. -/
theorem habiro_H0_tate_weight_iff {K : Type*} [Field K] [CharZero K] (r : ℕ) (f : K[X]) :
    f * (∑ k ∈ Finset.range 2, (X : K[X]) ^ k) ^ r =
      Polynomial.eval₂RingHom Polynomial.C ((X : K[X]) ^ 2) f ↔
    ∃ c : K, f = Polynomial.C c * ((X : K[X]) - 1) ^ r := by
  change f * (qIntK K 2) ^ r = qFrobK K 2 f ↔ ∃ c : K, f = C c * ((X : K[X]) - 1) ^ r
  have hq2 : qIntK K 2 = 1 + X := by simp [qIntK, Finset.sum_range_succ]
  constructor
  · induction r generalizing f with
    | zero =>
      intro hf; simp only [pow_zero, mul_one] at hf
      by_cases h0 : f = 0
      · exact ⟨0, by simp [h0]⟩
      · have hdeg := congr_arg Polynomial.natDegree hf
        rw [qFrobK_natDegree 2 (by norm_num) f] at hdeg
        exact ⟨f.coeff 0, by simpa using Polynomial.eq_C_of_natDegree_eq_zero (by omega : f.natDegree = 0)⟩
    | succ k ih =>
      intro hf
      have hval := congr_arg (Polynomial.eval 1) hf
      rw [Polynomial.eval_mul, Polynomial.eval_pow, qIntK_eval_one, qFrobK_eval_one] at hval
      have hpow_ne : ((2 : ℕ) : K) ^ (k + 1) ≠ 1 := by
        have hnat : (1 : ℕ) < 2 ^ (k + 1) := by
          have : 2 ^ 1 ≤ 2 ^ (k + 1) := Nat.pow_le_pow_right (by norm_num) (by omega); omega
        intro h1; exact (ne_of_gt hnat) (Nat.cast_injective (by simpa using h1 : ((2 ^ (k + 1) : ℕ) : K) = ((1 : ℕ) : K)))
      have hroot : Polynomial.IsRoot f 1 := by
        change f.eval 1 = 0
        exact (mul_eq_zero.mp (by linear_combination hval : f.eval 1 * (((2 : ℕ) : K) ^ (k + 1) - 1) = 0)).resolve_right
          (sub_ne_zero.mpr hpow_ne)
      obtain ⟨g, rfl⟩ : ((X : K[X]) - 1) ∣ f := by simpa using Polynomial.dvd_iff_isRoot.mpr hroot
      have hX2_ne : ((X : K[X]) ^ 2 - 1) ≠ 0 := by
        intro h; have := congr_arg (fun p : K[X] => p.eval 0) h; simp at this
      have hg : g * (qIntK K 2) ^ k = qFrobK K 2 g := by
        apply mul_left_cancel₀ hX2_ne
        have hstep : ((X : K[X]) ^ 2 - 1) * (g * (qIntK K 2) ^ k) =
            ((X - 1) * g) * (qIntK K 2) ^ (k + 1) := by
          calc ((X : K[X]) ^ 2 - 1) * (g * (qIntK K 2) ^ k)
              = ((X - 1) * qIntK K 2) * (g * (qIntK K 2) ^ k) := by rw [X_sub_one_mul_qIntK 2]
            _ = ((X - 1) * g) * ((qIntK K 2) ^ k * qIntK K 2) := by ring
            _ = ((X - 1) * g) * (qIntK K 2) ^ (k + 1) := by rw [← pow_succ]
        have hfrob : ((X : K[X]) ^ 2 - 1) * qFrobK K 2 g = qFrobK K 2 ((X - 1) * g) := by
          simp [map_mul, map_sub]
        rw [hstep, hf, hfrob]
      obtain ⟨c, rfl⟩ := ih g hg
      exact ⟨c, by rw [pow_succ]; ring⟩
  · rintro ⟨c, rfl⟩
    rw [hq2]
    have hmul : ((X : K[X]) - 1) ^ r * (1 + X) ^ r = ((X : K[X]) ^ 2 - 1) ^ r := by
      rw [← mul_pow]; congr 1; ring
    calc C c * (X - 1) ^ r * (1 + X) ^ r
        = C c * ((X - 1) ^ r * (1 + X) ^ r) := by ring
      _ = C c * (X ^ 2 - 1) ^ r := by rw [hmul]
      _ = qFrobK K 2 (C c * (X - 1) ^ r) := by simp [map_mul, map_pow, map_sub]

/-- Weight-1 polynomial Habiro coboundary `(δ g)(m) = g * [m]_q - φ_m(g)`. -/
noncomputable def habiroCoboundary {K : Type*} [CommRing K] (g : K[X]) (m : ℕ) : K[X] :=
  g * qIntK K m - qFrobK K m g

private theorem habiroCoboundary_add {K : Type*} [CommRing K] (g₁ g₂ : K[X]) (m : ℕ) :
    habiroCoboundary (g₁ + g₂) m = habiroCoboundary g₁ m + habiroCoboundary g₂ m := by
  unfold habiroCoboundary; rw [map_add]; ring

private theorem habiroCoboundary_one {K : Type*} [CommRing K] (g : K[X]) :
    habiroCoboundary g 1 = 0 := by
  have h1 : qFrobK K 1 g = g := by
    change (qFrobK K 1) g = (RingHom.id K[X]) g; congr 1; ext <;> simp
  unfold habiroCoboundary; simp [qIntK, h1]

private theorem habiroCoboundary_mul {K : Type*} [CommRing K] [IsDomain K] (g : K[X]) (m n : ℕ) :
    habiroCoboundary g (m * n) =
      qFrobK K m (habiroCoboundary g n) + habiroCoboundary g m * qFrobK K m (qIntK K n) := by
  unfold habiroCoboundary; rw [map_sub, map_mul, qFrobK_comp, ← qIntK_mul_qFrobK]; ring

private theorem exists_gauge_even_ge_four_and_deg_one_zero {K : Type*} [CommRing K] (h : K[X]) :
    ∃ g : K[X],
      (h - habiroCoboundary g 2).coeff 1 = 0 ∧
      ∀ k : ℕ, 2 ≤ k → (h - habiroCoboundary g 2).coeff (2 * k) = 0 := by
  have hq2 : qIntK K 2 = 1 + X := by simp [qIntK, Finset.sum_range_succ]
  have heven : ∀ N : ℕ, ∀ p : K[X], (∀ j : ℕ, N < j → p.coeff (2 * j) = 0) →
      ∃ g : K[X], ∀ k : ℕ, 2 ≤ k → (p - habiroCoboundary g 2).coeff (2 * k) = 0 := by
    intro N
    induction N with
    | zero =>
      intro p hp; refine ⟨0, fun k hk => ?_⟩
      have h0 : habiroCoboundary (0 : K[X]) 2 = 0 := by simp [habiroCoboundary]
      rw [h0, sub_zero]; exact hp k (by omega)
    | succ M ih =>
      intro p hp
      by_cases hM : M = 0
      · subst hM; refine ⟨0, fun k hk => ?_⟩
        have h0 : habiroCoboundary (0 : K[X]) 2 = 0 := by simp [habiroCoboundary]
        rw [h0, sub_zero]; exact hp k (by omega)
      · let c : K := p.coeff (2 * (M + 1))
        let g₀ : K[X] := -C c * (X : K[X]) ^ (M + 1)
        have hcob₀ : habiroCoboundary g₀ 2 =
            C c * (X : K[X]) ^ (2 * (M + 1)) - C c * (X : K[X]) ^ (M + 1) -
            C c * (X : K[X]) ^ (M + 2) := by
          unfold habiroCoboundary; rw [hq2]; dsimp only [g₀]
          simp only [map_mul, map_neg, qFrobK_C, qFrobK_X_pow]
          rw [show M + 2 = (M + 1) + 1 by omega, pow_succ]; ring
        let p₁ : K[X] := p - habiroCoboundary g₀ 2
        have hp₁ : ∀ j : ℕ, M < j → p₁.coeff (2 * j) = 0 := by
          intro j hj; dsimp only [p₁]
          rw [Polynomial.coeff_sub, hcob₀, Polynomial.coeff_sub, Polynomial.coeff_sub]
          simp only [Polynomial.coeff_C_mul, Polynomial.coeff_X_pow]
          by_cases hjeq : j = M + 1
          · subst hjeq
            have hne1 : 2 * (M + 1) ≠ M + 1 := by omega
            have hne2 : 2 * (M + 1) ≠ M + 2 := by omega
            simp [hne1, hne2, c]
          · have hgt : M + 1 < j := by omega
            have hne0 : 2 * j ≠ 2 * (M + 1) := by omega
            have hne1 : 2 * j ≠ M + 1 := by omega
            have hne2 : 2 * j ≠ M + 2 := by omega
            simp [hne0, hne1, hne2, hp j hgt]
        obtain ⟨g₁, hg₁⟩ := ih p₁ hp₁
        refine ⟨g₀ + g₁, fun k hk => ?_⟩
        rw [habiroCoboundary_add, ← sub_sub]; exact hg₁ k hk
  obtain ⟨g_ev, hg_ev⟩ := heven h.natDegree h (fun j hj =>
    Polynomial.coeff_eq_zero_of_natDegree_lt (by omega))
  let h' : K[X] := h - habiroCoboundary g_ev 2
  let g_lin : K[X] := C (h'.coeff 1)
  have hcob_lin : habiroCoboundary g_lin 2 = C (h'.coeff 1) * X := by
    unfold habiroCoboundary; rw [hq2]; dsimp only [g_lin]; simp only [qFrobK_C]; ring
  refine ⟨g_ev + g_lin, ?_, ?_⟩
  · rw [habiroCoboundary_add, ← sub_sub]
    change (h' - habiroCoboundary g_lin 2).coeff 1 = 0
    rw [hcob_lin, Polynomial.coeff_sub, Polynomial.coeff_C_mul, Polynomial.coeff_X_one, mul_one, sub_self]
  · intro k hk; rw [habiroCoboundary_add, ← sub_sub]
    change (h' - habiroCoboundary g_lin 2).coeff (2 * k) = 0
    rw [hcob_lin, Polynomial.coeff_sub, Polynomial.coeff_C_mul, Polynomial.coeff_X]
    have hne : (1 : ℕ) ≠ 2 * k := by omega
    simp [hne]; exact hg_ev k hk

private theorem twisted_comm_2_3_forces_kummer {K : Type*} [CommRing K] (u₂ u₃ : K[X])
    (hcomm : u₃ * qFrobK K 3 (qIntK K 2) - qFrobK K 2 u₃ =
             u₂ * qFrobK K 2 (qIntK K 3) - qFrobK K 3 u₂)
    (hc1 : u₂.coeff 1 = 0)
    (hcev : ∀ k : ℕ, 2 ≤ k → u₂.coeff (2 * k) = 0) :
    u₂ = C (u₂.coeff 2) * ((X : K[X]) ^ 2 - 1) := by
  have hq32 : qFrobK K 3 (qIntK K 2) = 1 + (X : K[X]) ^ 3 := by simp [qIntK, Finset.sum_range_succ]
  have hq23 : qFrobK K 2 (qIntK K 3) = 1 + (X : K[X]) ^ 2 + (X : K[X]) ^ 4 := by
    simp [qIntK, Finset.sum_range_succ]
  rw [hq32, hq23] at hcomm
  have hdeg3 : u₃.natDegree ≤ 3 := by
    by_contra hgt; have hd3 : 4 ≤ u₃.natDegree := by omega
    set d₃ := u₃.natDegree
    have hu3_ne : u₃ ≠ 0 := by intro h0; subst h0; simp [d₃] at hd3
    have hlc3 : u₃.coeff d₃ ≠ 0 := Polynomial.leadingCoeff_ne_zero.mpr hu3_ne
    have heq := congr_arg (fun p : K[X] => p.coeff (2 * d₃)) hcomm
    have hlhs : (u₃ * (1 + (X : K[X]) ^ 3) - qFrobK K 2 u₃).coeff (2 * d₃) = -u₃.coeff d₃ := by
      have hmul3 : (u₃ * (1 + (X : K[X]) ^ 3)).coeff (2 * d₃) =
          u₃.coeff (2 * d₃) + u₃.coeff (2 * d₃ - 3) := by
        rw [mul_add, mul_one, Polynomial.coeff_add]
        have hshift : 2 * d₃ = (2 * d₃ - 3) + 3 := by omega
        conv_lhs => rhs; rw [hshift, Polynomial.coeff_mul_X_pow]
      rw [Polynomial.coeff_sub, hmul3, qFrobK_coeff_mul 2 (by norm_num) u₃ d₃,
        Polynomial.coeff_eq_zero_of_natDegree_lt (show d₃ < 2 * d₃ by omega),
        Polynomial.coeff_eq_zero_of_natDegree_lt (show d₃ < 2 * d₃ - 3 by omega)]; ring
    have hrhs : (u₂ * (1 + (X : K[X]) ^ 2 + (X : K[X]) ^ 4) - qFrobK K 3 u₂).coeff (2 * d₃) = 0 := by
      have hmul2 : (u₂ * (1 + (X : K[X]) ^ 2 + (X : K[X]) ^ 4)).coeff (2 * d₃) =
          u₂.coeff (2 * d₃) + u₂.coeff (2 * (d₃ - 1)) + u₂.coeff (2 * (d₃ - 2)) := by
        rw [mul_add, mul_add, mul_one, Polynomial.coeff_add, Polynomial.coeff_add]
        have hs1 : 2 * d₃ = 2 * (d₃ - 1) + 2 := by omega
        have hs2 : 2 * d₃ = 2 * (d₃ - 2) + 4 := by omega
        conv_lhs => lhs; rhs; rw [hs1, Polynomial.coeff_mul_X_pow]
        conv_lhs => rhs; rw [hs2, Polynomial.coeff_mul_X_pow]
      have hfrob3 : (qFrobK K 3 u₂).coeff (2 * d₃) = 0 := by
        by_cases hdvd : 3 ∣ 2 * d₃
        · rcases hdvd with ⟨r, hr⟩
          have hr_ev : 2 ∣ r := (by decide : Nat.Coprime 2 3).dvd_of_dvd_mul_left ⟨d₃, hr.symm⟩
          rcases hr_ev with ⟨k, rfl⟩
          rw [hr, qFrobK_coeff_mul 3 (by norm_num) u₂ (2 * k), hcev k (by omega)]
        · exact qFrobK_coeff_eq_zero_of_not_dvd 3 u₂ hdvd
      rw [Polynomial.coeff_sub, hmul2, hfrob3,
        hcev d₃ (by omega), hcev (d₃ - 1) (by omega), hcev (d₃ - 2) (by omega)]; ring
    rw [hlhs, hrhs] at heq; exact hlc3 (neg_eq_zero.mp heq)
  have hdeg2 : u₂.natDegree ≤ 2 := by
    by_contra hgt; have hd2 : 3 ≤ u₂.natDegree := by omega
    set d₂ := u₂.natDegree
    have hu2_ne : u₂ ≠ 0 := by intro h0; subst h0; simp [d₂] at hd2
    have hlc2 : u₂.coeff d₂ ≠ 0 := Polynomial.leadingCoeff_ne_zero.mpr hu2_ne
    have heq := congr_arg (fun p : K[X] => p.coeff (3 * d₂)) hcomm
    have hlhs : (u₃ * (1 + (X : K[X]) ^ 3) - qFrobK K 2 u₃).coeff (3 * d₂) = 0 := by
      have hmul3 : (u₃ * (1 + (X : K[X]) ^ 3)).coeff (3 * d₂) =
          u₃.coeff (3 * d₂) + u₃.coeff (3 * d₂ - 3) := by
        rw [mul_add, mul_one, Polynomial.coeff_add]
        have hshift : 3 * d₂ = (3 * d₂ - 3) + 3 := by omega
        conv_lhs => rhs; rw [hshift, Polynomial.coeff_mul_X_pow]
      have hfrob2 : (qFrobK K 2 u₃).coeff (3 * d₂) = 0 := by
        by_cases hdvd : 2 ∣ 3 * d₂
        · rcases hdvd with ⟨k, hk⟩
          rw [hk, qFrobK_coeff_mul 2 (by norm_num) u₃ k]
          exact Polynomial.coeff_eq_zero_of_natDegree_lt (by omega)
        · exact qFrobK_coeff_eq_zero_of_not_dvd 2 u₃ hdvd
      rw [Polynomial.coeff_sub, hmul3, hfrob2,
        Polynomial.coeff_eq_zero_of_natDegree_lt (by omega),
        Polynomial.coeff_eq_zero_of_natDegree_lt (by omega)]; ring
    have hrhs : (u₂ * (1 + (X : K[X]) ^ 2 + (X : K[X]) ^ 4) - qFrobK K 3 u₂).coeff (3 * d₂) =
        -u₂.coeff d₂ := by
      have hmul2 : (u₂ * (1 + (X : K[X]) ^ 2 + (X : K[X]) ^ 4)).coeff (3 * d₂) =
          u₂.coeff (3 * d₂) + u₂.coeff (3 * d₂ - 2) + u₂.coeff (3 * d₂ - 4) := by
        rw [mul_add, mul_add, mul_one, Polynomial.coeff_add, Polynomial.coeff_add]
        have hs1 : 3 * d₂ = (3 * d₂ - 2) + 2 := by omega
        have hs2 : 3 * d₂ = (3 * d₂ - 4) + 4 := by omega
        conv_lhs => lhs; rhs; rw [hs1, Polynomial.coeff_mul_X_pow]
        conv_lhs => rhs; rw [hs2, Polynomial.coeff_mul_X_pow]
      rw [Polynomial.coeff_sub, hmul2, qFrobK_coeff_mul 3 (by norm_num) u₂ d₂,
        Polynomial.coeff_eq_zero_of_natDegree_lt (show d₂ < 3 * d₂ by omega),
        Polynomial.coeff_eq_zero_of_natDegree_lt (show d₂ < 3 * d₂ - 2 by omega),
        Polynomial.coeff_eq_zero_of_natDegree_lt (show d₂ < 3 * d₂ - 4 by omega)]; ring
    rw [hlhs, hrhs] at heq; exact hlc2 (neg_eq_zero.mp heq.symm)
  have hc_deg1 : u₃.coeff 1 = 0 := by
    have h1 := congr_arg (fun p : K[X] => p.coeff 1) hcomm
    have hl1 : (u₃ * (1 + (X : K[X]) ^ 3) - qFrobK K 2 u₃).coeff 1 = u₃.coeff 1 := by
      rw [Polynomial.coeff_sub, mul_add, mul_one, Polynomial.coeff_add,
        qFrobK_coeff_eq_zero_of_not_dvd 2 u₃ (by omega), Polynomial.coeff_mul_X_pow']; simp
    have hr1 : (u₂ * (1 + (X : K[X]) ^ 2 + (X : K[X]) ^ 4) - qFrobK K 3 u₂).coeff 1 = 0 := by
      rw [Polynomial.coeff_sub, mul_add, mul_add, mul_one, Polynomial.coeff_add, Polynomial.coeff_add,
        qFrobK_coeff_eq_zero_of_not_dvd 3 u₂ (by omega),
        Polynomial.coeff_mul_X_pow', Polynomial.coeff_mul_X_pow']; simp [hc1]
    rw [hl1, hr1] at h1; exact h1
  have hc_deg5 : u₃.coeff 2 = 0 := by
    have h5 := congr_arg (fun p : K[X] => p.coeff 5) hcomm
    have hl5 : (u₃ * (1 + (X : K[X]) ^ 3) - qFrobK K 2 u₃).coeff 5 = u₃.coeff 2 := by
      rw [Polynomial.coeff_sub, mul_add, mul_one, Polynomial.coeff_add,
        qFrobK_coeff_eq_zero_of_not_dvd 2 u₃ (by omega),
        show (5 : ℕ) = 2 + 3 by rfl, Polynomial.coeff_mul_X_pow,
        Polynomial.coeff_eq_zero_of_natDegree_lt (show u₃.natDegree < 5 by omega)]; ring
    have hr5 : (u₂ * (1 + (X : K[X]) ^ 2 + (X : K[X]) ^ 4) - qFrobK K 3 u₂).coeff 5 = 0 := by
      rw [Polynomial.coeff_sub, mul_add, mul_add, mul_one, Polynomial.coeff_add, Polynomial.coeff_add,
        qFrobK_coeff_eq_zero_of_not_dvd 3 u₂ (by omega)]
      have h53 : (u₂ * (X : K[X]) ^ 2).coeff 5 = u₂.coeff 3 := Polynomial.coeff_mul_X_pow u₂ 2 3
      have h51 : (u₂ * (X : K[X]) ^ 4).coeff 5 = u₂.coeff 1 := Polynomial.coeff_mul_X_pow u₂ 4 1
      rw [h53, h51, hc1,
        Polynomial.coeff_eq_zero_of_natDegree_lt (show u₂.natDegree < 5 by omega),
        Polynomial.coeff_eq_zero_of_natDegree_lt (show u₂.natDegree < 3 by omega)]; ring
    rw [hl5, hr5] at h5; exact h5
  have hc_deg2 : u₂.coeff 2 + u₂.coeff 0 = 0 := by
    have h2 := congr_arg (fun p : K[X] => p.coeff 2) hcomm
    have hl2 : (u₃ * (1 + (X : K[X]) ^ 3) - qFrobK K 2 u₃).coeff 2 = 0 := by
      rw [Polynomial.coeff_sub, mul_add, mul_one, Polynomial.coeff_add,
        show (2 : ℕ) = 2 * 1 by rfl, qFrobK_coeff_mul 2 (by norm_num) u₃ 1,
        Polynomial.coeff_mul_X_pow']; simp [hc_deg1, hc_deg5]
    have hr2 : (u₂ * (1 + (X : K[X]) ^ 2 + (X : K[X]) ^ 4) - qFrobK K 3 u₂).coeff 2 =
        u₂.coeff 2 + u₂.coeff 0 := by
      rw [Polynomial.coeff_sub, mul_add, mul_add, mul_one, Polynomial.coeff_add, Polynomial.coeff_add,
        qFrobK_coeff_eq_zero_of_not_dvd 3 u₂ (by omega)]
      have h20 : (u₂ * (X : K[X]) ^ 2).coeff 2 = u₂.coeff 0 := Polynomial.coeff_mul_X_pow u₂ 2 0
      rw [h20, Polynomial.coeff_mul_X_pow']; simp
    rw [hl2, hr2] at h2; exact h2.symm
  ext d
  rw [mul_sub, mul_one, Polynomial.coeff_sub, Polynomial.coeff_C_mul, Polynomial.coeff_X_pow,
    Polynomial.coeff_C]
  rcases d with _ | _ | _ | d'
  · simp; linear_combination hc_deg2
  · simp [hc1]
  · simp
  · rw [Polynomial.coeff_eq_zero_of_natDegree_lt (by omega : u₂.natDegree < d' + 3)]; simp

private theorem poly_eq_kummer_of_mul_one_add_X_pow {K : Type*} [Field K] (m : ℕ) (hm : 1 ≤ m)
    (P : K[X]) (hP : P * (1 + (X : K[X]) ^ m) = qFrobK K 2 P) :
    P = C (P.coeff m) * ((X : K[X]) ^ m - 1) := by
  let Q : K[X] := P - C (P.coeff m) * ((X : K[X]) ^ m - 1)
  have hQm : Q.coeff m = 0 := by
    dsimp only [Q]
    rw [mul_sub, mul_one, Polynomial.coeff_sub, Polynomial.coeff_sub, Polynomial.coeff_C_mul,
      Polynomial.coeff_X_pow, if_pos rfl, mul_one, Polynomial.coeff_C]
    have hm0 : m ≠ 0 := by omega
    simp [hm0]
  have hQ_eq : Q * (1 + (X : K[X]) ^ m) = qFrobK K 2 Q := by
    dsimp only [Q]; rw [sub_mul, map_sub]
    have hbase : C (P.coeff m) * ((X : K[X]) ^ m - 1) * (1 + (X : K[X]) ^ m) =
        qFrobK K 2 (C (P.coeff m) * ((X : K[X]) ^ m - 1)) := by
      simp only [map_mul, map_sub, map_one, qFrobK_C, qFrobK_X_pow]
      rw [show 2 * m = m + m by omega, pow_add]; ring
    rw [hP, hbase]
  have hQ0 : Q = 0 := by
    by_contra hQne
    have h1Xm_deg : (1 + (X : K[X]) ^ m).natDegree = m := by
      apply le_antisymm
      · rw [Polynomial.natDegree_le_iff_coeff_eq_zero]; intro N hN
        rw [Polynomial.coeff_add, Polynomial.coeff_one, Polynomial.coeff_X_pow]
        have hN0 : N ≠ 0 := by omega
        have hNm : N ≠ m := by omega
        simp [hN0, hNm]
      · apply Polynomial.le_natDegree_of_ne_zero
        rw [Polynomial.coeff_add, Polynomial.coeff_one, Polynomial.coeff_X_pow, if_pos rfl]
        have hm0 : m ≠ 0 := by omega
        simp [hm0]
    have h1Xm_ne : (1 + (X : K[X]) ^ m) ≠ 0 := by
      intro h0; rw [h0] at h1Xm_deg; simp at h1Xm_deg; omega
    have hdeg := congr_arg Polynomial.natDegree hQ_eq
    rw [Polynomial.natDegree_mul hQne h1Xm_ne, h1Xm_deg, qFrobK_natDegree 2 (by norm_num) Q] at hdeg
    have hlc : Q.leadingCoeff = 0 := by rw [Polynomial.leadingCoeff, show Q.natDegree = m by omega, hQm]
    exact hQne (Polynomial.leadingCoeff_eq_zero.mp hlc)
  exact sub_eq_zero.mp hQ0

/-- Complete motivic `H¹` classification of weight-1 polynomial Habiro absolute shtukas. -/
theorem habiro_H1_weight_one_complete_classification {K : Type*} [Field K] [CharZero K]
    (u : ℕ → K[X]) (hu1 : u 1 = 0)
    (humul : ∀ m n : ℕ, 1 ≤ m → 1 ≤ n →
      u (m * n) = Polynomial.eval₂RingHom Polynomial.C ((X : K[X]) ^ m) (u n) +
        u m * Polynomial.eval₂RingHom Polynomial.C ((X : K[X]) ^ m)
          (∑ k ∈ Finset.range n, (X : K[X]) ^ k)) :
    ∃ (v : ℕ → K) (g : K[X]),
      v 1 = 0 ∧
      (∀ m n : ℕ, 1 ≤ m → 1 ≤ n → v (m * n) = v m + v n) ∧
      (∀ m : ℕ, 1 ≤ m →
        u m = Polynomial.C (v m) * ((X : K[X]) ^ m - 1) +
          (g * (∑ k ∈ Finset.range m, (X : K[X]) ^ k) -
            Polynomial.eval₂RingHom Polynomial.C ((X : K[X]) ^ m) g)) := by
  have humul' : ∀ m n : ℕ, 1 ≤ m → 1 ≤ n →
      u (m * n) = qFrobK K m (u n) + u m * qFrobK K m (qIntK K n) := humul
  obtain ⟨g, hc1, hcev⟩ := exists_gauge_even_ge_four_and_deg_one_zero (u 2)
  let u' : ℕ → K[X] := fun m => u m - habiroCoboundary g m
  have hu'1 : u' 1 = 0 := by dsimp only [u']; rw [hu1, habiroCoboundary_one, sub_zero]
  have hu'_mul : ∀ m n : ℕ, 1 ≤ m → 1 ≤ n →
      u' (m * n) = qFrobK K m (u' n) + u' m * qFrobK K m (qIntK K n) := by
    intro m n hm hn; dsimp only [u']; rw [humul' m n hm hn, habiroCoboundary_mul g m n, map_sub]; ring
  have hu'_comm : ∀ m n : ℕ, 1 ≤ m → 1 ≤ n →
      u' n * qFrobK K n (qIntK K m) - qFrobK K m (u' n) =
      u' m * qFrobK K m (qIntK K n) - qFrobK K n (u' m) := by
    intro m n hm hn
    have hmn := hu'_mul m n hm hn
    have hnm := hu'_mul n m hn hm
    rw [mul_comm n m] at hnm
    calc u' n * qFrobK K n (qIntK K m) - qFrobK K m (u' n)
        = (qFrobK K n (u' m) + u' n * qFrobK K n (qIntK K m)) -
            qFrobK K m (u' n) - qFrobK K n (u' m) := by ring
      _ = (qFrobK K m (u' n) + u' m * qFrobK K m (qIntK K n)) -
            qFrobK K m (u' n) - qFrobK K n (u' m) := by rw [← hnm, ← hmn]
      _ = u' m * qFrobK K m (qIntK K n) - qFrobK K n (u' m) := by ring
  have hu'2 : u' 2 = C ((u' 2).coeff 2) * ((X : K[X]) ^ 2 - 1) :=
    twisted_comm_2_3_forces_kummer (u' 2) (u' 3)
      (hu'_comm 2 3 (by norm_num) (by norm_num)) hc1 hcev
  let v : ℕ → K := fun m => if m ≤ 1 then 0 else (u' m).coeff m
  have hv_all : ∀ m : ℕ, 1 ≤ m → u' m = C (v m) * ((X : K[X]) ^ m - 1) := by
    intro m hm
    by_cases hm1 : m = 1
    · subst hm1; simp [v, hu'1]
    · have hnot1 : ¬ m ≤ 1 := by omega
      dsimp only [v]; rw [if_neg hnot1]
      have hcomm2m := hu'_comm 2 m (by norm_num) hm
      have hrhs0 : u' 2 * qFrobK K 2 (qIntK K m) - qFrobK K m (u' 2) = 0 := by
        rw [hu'2]
        have hxm := congr_arg (qFrobK K 2) (X_sub_one_mul_qIntK (K := K) m)
        simp only [map_mul, map_sub, map_one, qFrobK_X, qFrobK_X_pow] at hxm
        calc C ((u' 2).coeff 2) * (X ^ 2 - 1) * qFrobK K 2 (qIntK K m) -
              qFrobK K m (C ((u' 2).coeff 2) * (X ^ 2 - 1))
            = C ((u' 2).coeff 2) * ((X ^ 2 - 1) * qFrobK K 2 (qIntK K m)) -
              C ((u' 2).coeff 2) * (X ^ (m * 2) - 1) := by simp [map_mul, map_sub, mul_assoc]
          _ = C ((u' 2).coeff 2) * (X ^ (2 * m) - 1) -
              C ((u' 2).coeff 2) * (X ^ (m * 2) - 1) := by rw [hxm]
          _ = 0 := by rw [mul_comm 2 m]; ring
      rw [hrhs0, sub_eq_zero] at hcomm2m
      have hq2m : qFrobK K m (qIntK K 2) = 1 + (X : K[X]) ^ m := by simp [qIntK, Finset.sum_range_succ]
      rw [hq2m] at hcomm2m
      exact poly_eq_kummer_of_mul_one_add_X_pow m hm (u' m) hcomm2m
  refine ⟨v, g, by simp [v], ?_, ?_⟩
  · intro m n hm hn
    by_cases hmn1 : m * n = 1
    · have hm1 : m = 1 := by nlinarith
      have hn1 : n = 1 := by nlinarith
      subst hm1; subst hn1; simp [v]
    · have hstep := hu'_mul m n hm hn
      rw [hv_all (m * n) (Nat.mul_pos hm hn), hv_all m hm, hv_all n hn] at hstep
      have hxm := congr_arg (qFrobK K m) (X_sub_one_mul_qIntK (K := K) n)
      simp only [map_mul, map_sub, map_one, qFrobK_X, qFrobK_X_pow] at hxm
      have hsimp : qFrobK K m (C (v n) * ((X : K[X]) ^ n - 1)) +
          C (v m) * ((X : K[X]) ^ m - 1) * qFrobK K m (qIntK K n) =
          C (v m + v n) * ((X : K[X]) ^ (m * n) - 1) := by
        calc qFrobK K m (C (v n) * ((X : K[X]) ^ n - 1)) +
              C (v m) * ((X : K[X]) ^ m - 1) * qFrobK K m (qIntK K n)
            = C (v n) * ((X : K[X]) ^ (m * n) - 1) +
              C (v m) * (((X : K[X]) ^ m - 1) * qFrobK K m (qIntK K n)) := by
                simp [map_mul, map_sub, mul_assoc]
          _ = C (v n) * ((X : K[X]) ^ (m * n) - 1) +
              C (v m) * ((X : K[X]) ^ (m * n) - 1) := by rw [hxm]
          _ = C (v m + v n) * ((X : K[X]) ^ (m * n) - 1) := by rw [map_add]; ring
      rw [hsimp] at hstep
      have hcoeff := congr_arg (fun p : K[X] => p.coeff (m * n)) hstep
      simp only [mul_sub, mul_one, Polynomial.coeff_sub, Polynomial.coeff_C_mul,
        Polynomial.coeff_X_pow, Polynomial.coeff_C] at hcoeff
      have hne0 : m * n ≠ 0 := by positivity
      simp [hne0] at hcoeff; exact hcoeff
  · intro m hm
    have h1 := hv_all m hm
    dsimp only [u', habiroCoboundary] at h1
    exact eq_add_of_sub_eq h1

/-- Everywhere-unramified weight-1 polynomial 1-cocycles split globally as coboundaries. -/
theorem habiro_unramified_weight_one_cocycle_splits {K : Type*} [Field K] [CharZero K]
    (u : ℕ → K[X]) (hu1 : u 1 = 0)
    (humul : ∀ m n : ℕ, 1 ≤ m → 1 ≤ n →
      u (m * n) = Polynomial.eval₂RingHom Polynomial.C ((X : K[X]) ^ m) (u n) +
        u m * Polynomial.eval₂RingHom Polynomial.C ((X : K[X]) ^ m)
          (∑ k ∈ Finset.range n, (X : K[X]) ^ k))
    (hunr : ∀ p : ℕ, p.Prime →
      (2 : K) * (Polynomial.derivative (u p)).eval 1 - (p : K) * (u p).eval 1 = 0) :
    ∃ g : K[X], ∀ m : ℕ, 1 ≤ m →
      u m = g * (∑ k ∈ Finset.range m, (X : K[X]) ^ k) -
        Polynomial.eval₂RingHom Polynomial.C ((X : K[X]) ^ m) g := by
  obtain ⟨v, g, hv1, hvmul, hu_eq⟩ := habiro_H1_weight_one_complete_classification u hu1 humul
  have hv_prime : ∀ p : ℕ, p.Prime → v p = 0 := by
    intro p hp
    have hp_eq : u p = C (v p) * ((X : K[X]) ^ p - 1) + (g * qIntK K p - qFrobK K p g) :=
      hu_eq p hp.one_le
    have hval := congr_arg (Polynomial.eval 1) hp_eq
    have hder := congr_arg (fun f : K[X] => (2 : K) * (Polynomial.derivative f).eval 1) hp_eq
    simp only [Polynomial.eval_add, Polynomial.eval_sub, Polynomial.eval_mul, Polynomial.eval_C,
      Polynomial.eval_pow, Polynomial.eval_X, Polynomial.eval_one, one_pow, sub_self, mul_zero,
      zero_add, qIntK_eval_one, qFrobK_eval_one] at hval
    rw [map_add, Polynomial.derivative_mul, Polynomial.derivative_C, zero_mul, zero_add,
      map_sub, Polynomial.derivative_X_pow, Polynomial.derivative_one, sub_zero,
      map_sub, Polynomial.derivative_mul, Polynomial.eval_add, Polynomial.eval_sub,
      Polynomial.eval_add, Polynomial.eval_mul, Polynomial.eval_mul, Polynomial.eval_mul,
      Polynomial.eval_mul, Polynomial.eval_C, Polynomial.eval_C, Polynomial.eval_pow,
      Polynomial.eval_X, one_pow, mul_one, qIntK_eval_one, qFrobK_deriv_eval_one] at hder
    have hqder := qIntK_deriv_eval_one (K := K) p
    have hres : (2 : K) * (p : K) * v p = 0 := by
      linear_combination (hunr p hp) - hder - g.eval 1 * hqder + (p : K) * hval
    exact (mul_eq_zero.mp hres).resolve_left (mul_ne_zero two_ne_zero (Nat.cast_ne_zero.mpr hp.ne_zero))
  have hv_zero : ∀ m : ℕ, 1 ≤ m → v m = 0 := by
    intro m
    induction m using Nat.strong_induction_on with
    | h m ih =>
      intro hm
      by_cases hm1 : m = 1
      · subst hm1; exact hv1
      · obtain ⟨p, hp, k, rfl⟩ := Nat.exists_prime_and_dvd (by omega : m ≠ 1)
        have hk_pos : 1 ≤ k := by
          by_contra hk0
          have : k = 0 := by omega
          subst this; simp at hm
        have hk_lt : k < p * k := by have := hp.two_le; nlinarith
        rw [hvmul p k hp.one_le hk_pos, hv_prime p hp, ih k hk_lt hk_pos, add_zero]
  refine ⟨g, fun m hm => ?_⟩
  rw [hu_eq m hm, hv_zero m hm, map_zero, zero_mul, zero_add]

end MotivicCohomologyClassification

section MissingPrimePochhammerIdempotent

private theorem isCoprime_qIntQ_qPochhammer_pred (p : ℕ) (hp : p.Prime) :
    IsCoprime (qIntK ℚ p)
      ((∏ k ∈ Finset.Icc 1 (p - 1), (1 - (X : ℚ[X]) ^ k)) * (1 - (X : ℚ[X]))) := by
  have hp_pos : (p : ℚ) ≠ 0 := Nat.cast_ne_zero.mpr hp.ne_zero
  have h1X : IsCoprime (qIntK ℚ p) (1 - (X : ℚ[X])) := by
    have hroot : Polynomial.IsRoot (qIntK ℚ p - C (p : ℚ)) 1 := by
      change (qIntK ℚ p - C (p : ℚ)).eval 1 = 0; simp
    obtain ⟨Q, hQ⟩ : ((X : ℚ[X]) - 1) ∣ (qIntK ℚ p - C (p : ℚ)) := by
      simpa using Polynomial.dvd_iff_isRoot.mpr hroot
    refine ⟨C ((p : ℚ)⁻¹), C ((p : ℚ)⁻¹) * Q, ?_⟩
    have hsub : qIntK ℚ p + Q * (1 - (X : ℚ[X])) = C (p : ℚ) := by linear_combination hQ
    calc C ((p : ℚ)⁻¹) * qIntK ℚ p + C ((p : ℚ)⁻¹) * Q * (1 - X)
        = C ((p : ℚ)⁻¹) * (qIntK ℚ p + Q * (1 - X)) := by ring
      _ = C ((p : ℚ)⁻¹) * C (p : ℚ) := by rw [hsub]
      _ = 1 := by rw [← map_mul, inv_mul_cancel₀ hp_pos, map_one]
  refine IsCoprime.mul_right ?_ h1X
  refine IsCoprime.prod_right fun k hk => ?_
  have hk_bounds := Finset.mem_Icc.mp hk
  have hcop_pk : Nat.Coprime p k :=
    hp.coprime_iff_not_dvd.mpr (Nat.not_dvd_of_pos_of_lt hk_bounds.1 (by omega))
  rcases qInt_isCoprime_of_coprime hcop_pk with ⟨uZ, vZ, huvZ⟩
  let φQ : ℤ[X] →+* ℚ[X] := Polynomial.mapRingHom (Int.castRingHom ℚ)
  have hmap_qInt : ∀ n : ℕ, φQ (qInt n) = qIntK ℚ n := fun n => by
    unfold qInt qIntK; simp [φQ, map_sum]
  have hcop_qIntQ : IsCoprime (qIntK ℚ p) (qIntK ℚ k) :=
    ⟨φQ uZ, φQ vZ, by simpa [map_add, map_mul, hmap_qInt] using congr_arg φQ huvZ⟩
  have hfac : (1 - (X : ℚ[X]) ^ k) = (1 - (X : ℚ[X])) * qIntK ℚ k := by
    linear_combination X_sub_one_mul_qIntK (K := ℚ) k
  rw [hfac]; exact IsCoprime.mul_right h1X hcop_qIntQ

private theorem finset_dvd_prod_sub_prod {R : Type*} [CommRing R] {ι : Type*} [DecidableEq ι]
    (S : Finset ι) (A B : ι → R) (d : R) (hd : ∀ i ∈ S, d ∣ (A i - B i)) :
    d ∣ (∏ i ∈ S, A i - ∏ i ∈ S, B i) := by
  induction S using Finset.induction_on with
  | empty => simp
  | @insert a s ha ih =>
    rw [Finset.prod_insert ha, Finset.prod_insert ha]
    have h1 : d ∣ (A a - B a) := hd a (Finset.mem_insert_self a s)
    have h2 : d ∣ (∏ i ∈ s, A i - ∏ i ∈ s, B i) :=
      ih (fun i hi => hd i (Finset.mem_insert_of_mem hi))
    have hid : A a * ∏ i ∈ s, A i - B a * ∏ i ∈ s, B i =
        (A a - B a) * ∏ i ∈ s, A i + B a * (∏ i ∈ s, A i - ∏ i ∈ s, B i) := by ring
    rw [hid]; exact dvd_add (dvd_mul_of_dvd_left h1 _) (dvd_mul_of_dvd_right h2 _)

/-- Missing-prime Pochhammer square non-triviality: `(q; q)_p ∤ ((q; q)_{p-1})²` in `ℚ[q]`. -/
theorem habiro_missing_prime_pochhammer_square_not_dvd (p : ℕ) (hp : p.Prime) :
    ¬ ((∏ k ∈ Finset.Icc 1 p, (1 - (X : ℚ[X]) ^ k)) ∣
      (∏ k ∈ Finset.Icc 1 (p - 1), (1 - (X : ℚ[X]) ^ k)) ^ 2) := by
  intro hdvd
  have h1Xp_dvd : (1 - (X : ℚ[X]) ^ p) ∣ ∏ k ∈ Finset.Icc 1 p, (1 - (X : ℚ[X]) ^ k) :=
    Finset.dvd_prod_of_mem _ (Finset.mem_Icc.mpr ⟨hp.one_le, le_rfl⟩)
  have hqInt_dvd_1Xp : qIntK ℚ p ∣ (1 - (X : ℚ[X]) ^ p) :=
    ⟨1 - (X : ℚ[X]), by linear_combination X_sub_one_mul_qIntK (K := ℚ) p⟩
  have hqInt_dvd : qIntK ℚ p ∣ (∏ k ∈ Finset.Icc 1 (p - 1), (1 - (X : ℚ[X]) ^ k)) ^ 2 :=
    (hqInt_dvd_1Xp.trans h1Xp_dvd).trans hdvd
  have hcop_base : IsCoprime (qIntK ℚ p) (∏ k ∈ Finset.Icc 1 (p - 1), (1 - (X : ℚ[X]) ^ k)) :=
    (isCoprime_qIntQ_qPochhammer_pred p hp).of_mul_right_left
  have hcop_sq : IsCoprime (qIntK ℚ p) ((∏ k ∈ Finset.Icc 1 (p - 1), (1 - (X : ℚ[X]) ^ k)) ^ 2) := by
    rw [sq]; exact hcop_base.mul_right hcop_base
  rcases hcop_sq with ⟨u, v, huv⟩; rcases hqInt_dvd with ⟨w, hw⟩
  have hone : qIntK ℚ p * (u + v * w) = 1 := by linear_combination huv - v * hw
  have hqp_ne : qIntK ℚ p ≠ 0 := by intro h0; rw [h0, zero_mul] at hone; exact zero_ne_one hone
  have huw_ne : u + v * w ≠ 0 := by intro h0; rw [h0, mul_zero] at hone; exact zero_ne_one hone
  have hdeg0 : (qIntK ℚ p).natDegree = 0 := by
    have hd := congr_arg Polynomial.natDegree hone
    rw [Polynomial.natDegree_mul hqp_ne huw_ne, Polynomial.natDegree_one] at hd; omega
  have hdeg_ge : p - 1 ≤ (qIntK ℚ p).natDegree := by
    apply Polynomial.le_natDegree_of_ne_zero; unfold qIntK
    rw [Polynomial.finsetSum_coeff]; simp_rw [Polynomial.coeff_X_pow]
    rw [Finset.sum_ite_eq _ (p - 1), if_pos (Finset.mem_range.mpr (Nat.sub_lt hp.pos zero_lt_one))]
    exact one_ne_zero
  have hp2 := hp.two_le; omega

/-- Missing-prime Pochhammer square invariance under all coprime Frobenius endomorphisms `φ_m`. -/
theorem habiro_missing_prime_pochhammer_square_invariant (p m : ℕ) (hp : p.Prime)
    (_hm : 1 ≤ m) (hcop : Nat.Coprime m p) :
    (∏ k ∈ Finset.Icc 1 p, (1 - (X : ℚ[X]) ^ k)) ∣
      (Polynomial.eval₂RingHom Polynomial.C ((X : ℚ[X]) ^ m)
        ((∏ k ∈ Finset.Icc 1 (p - 1), (1 - (X : ℚ[X]) ^ k)) ^ 2) -
        (∏ k ∈ Finset.Icc 1 (p - 1), (1 - (X : ℚ[X]) ^ k)) ^ 2) := by
  let E : ℚ[X] := ∏ k ∈ Finset.Icc 1 (p - 1), (1 - (X : ℚ[X]) ^ k)
  change (∏ k ∈ Finset.Icc 1 p, (1 - (X : ℚ[X]) ^ k)) ∣ (qFrobK ℚ m (E ^ 2) - E ^ 2)
  have hp2 := hp.two_le
  have hpoch_split : (∏ k ∈ Finset.Icc 1 p, (1 - (X : ℚ[X]) ^ k)) =
      (E * (1 - (X : ℚ[X]))) * qIntK ℚ p := by
    have hIcc : Finset.Icc 1 p = insert p (Finset.Icc 1 (p - 1)) := by
      ext k; simp only [Finset.mem_Icc, Finset.mem_insert]; omega
    rw [hIcc, Finset.prod_insert (by simp; omega)]
    have h1Xp : (1 - (X : ℚ[X]) ^ p) = (1 - (X : ℚ[X])) * qIntK ℚ p := by
      linear_combination X_sub_one_mul_qIntK (K := ℚ) p
    rw [h1Xp]; dsimp only [E]; ring
  rw [hpoch_split]
  refine IsCoprime.mul_dvd (isCoprime_qIntQ_qPochhammer_pred p hp).symm ?_ ?_
  · have h1_mem : 1 ∈ Finset.Icc 1 (p - 1) := Finset.mem_Icc.mpr ⟨le_rfl, by omega⟩
    have h1X_dvd_E : (1 - (X : ℚ[X])) ∣ E := by
      simpa using Finset.dvd_prod_of_mem (fun k => (1 - (X : ℚ[X]) ^ k)) h1_mem
    have hE_dvd_frobE : E ∣ qFrobK ℚ m E := by
      dsimp only [E]; rw [map_prod]
      refine Finset.prod_dvd_prod_of_dvd _ _ fun k _ => ?_
      rw [map_sub, map_one, qFrobK_X_pow]
      refine ⟨∑ j ∈ Finset.range m, ((X : ℚ[X]) ^ k) ^ j, ?_⟩
      have hgeom := geom_sum_mul ((X : ℚ[X]) ^ k) m
      rw [← pow_mul, mul_comm k m] at hgeom; linear_combination hgeom
    exact dvd_sub (by rw [map_pow, sq]; exact mul_dvd_mul hE_dvd_frobE (h1X_dvd_E.trans hE_dvd_frobE))
      (by rw [sq]; exact mul_dvd_mul_left E h1X_dvd_E)
  · let S := Finset.Icc 1 (p - 1)
    let f : ℕ → ℕ := fun k => (m * k) % p
    have hf_maps : ∀ k ∈ S, f k ∈ S := by
      intro k hk; have hk_b := Finset.mem_Icc.mp hk; dsimp only [f]
      refine Finset.mem_Icc.mpr ⟨?_, by have := Nat.mod_lt (m * k) hp.pos; omega⟩
      by_contra h0
      have hdvd_k : p ∣ k := hcop.symm.dvd_of_dvd_mul_left (Nat.dvd_of_mod_eq_zero (by omega))
      exact Nat.not_dvd_of_pos_of_lt hk_b.1 (by omega) hdvd_k
    have hf_inj : Set.InjOn f (S : Set ℕ) := by
      intro a ha b hb hab
      have ha_b := Finset.mem_Icc.mp (Finset.mem_coe.mp ha)
      have hb_b := Finset.mem_Icc.mp (Finset.mem_coe.mp hb)
      have hle_case : ∀ x y : ℕ, 1 ≤ x → x ≤ p - 1 → 1 ≤ y → y ≤ p - 1 → x ≤ y →
          (m * x) % p = (m * y) % p → x = y := by
        intro x y hx1 hxp hy1 hyp hxy hmod
        have hdvd_diff : p ∣ (m * y - m * x) := by
          have h1 := Nat.div_add_mod (m * y) p; have h2 := Nat.div_add_mod (m * x) p
          refine ⟨(m * y) / p - (m * x) / p, ?_⟩
          rw [Nat.mul_sub_left_distrib]; omega
        rw [← Nat.mul_sub_left_distrib] at hdvd_diff
        have hdvd_yx : p ∣ (y - x) := hcop.symm.dvd_of_dvd_mul_left hdvd_diff
        by_cases heq : y - x = 0
        · omega
        · exact absurd hdvd_yx (Nat.not_dvd_of_pos_of_lt (by omega) (by omega))
      rcases le_total a b with h | h
      · exact hle_case a b ha_b.1 ha_b.2 hb_b.1 hb_b.2 h hab
      · exact (hle_case b a hb_b.1 hb_b.2 ha_b.1 ha_b.2 h hab.symm).symm
    have himg : S.image f = S := by
      apply Finset.eq_of_subset_of_card_le
      · intro y hy; rcases Finset.mem_image.mp hy with ⟨k, hk, rfl⟩; exact hf_maps k hk
      · rw [Finset.card_image_of_injOn hf_inj]
    have hprod_perm : (∏ k ∈ S, (1 - (X : ℚ[X]) ^ (f k))) = E := by
      dsimp only [E]
      calc (∏ k ∈ S, (1 - (X : ℚ[X]) ^ (f k)))
          = ∏ j ∈ S.image f, (1 - (X : ℚ[X]) ^ j) :=
              (Finset.prod_image (f := fun j : ℕ => (1 - (X : ℚ[X]) ^ j)) hf_inj).symm
        _ = ∏ j ∈ S, (1 - (X : ℚ[X]) ^ j) := by rw [himg]
    have hdvd_E : qIntK ℚ p ∣ (qFrobK ℚ m E - E) := by
      have hfrobE : qFrobK ℚ m E = ∏ k ∈ S, (1 - (X : ℚ[X]) ^ (m * k)) := by
        dsimp only [E, S]; rw [map_prod]; exact Finset.prod_congr rfl fun _ _ => by simp
      rw [hfrobE, ← hprod_perm]
      refine finset_dvd_prod_sub_prod S (fun k => 1 - (X : ℚ[X]) ^ (m * k))
        (fun k => 1 - (X : ℚ[X]) ^ (f k)) (qIntK ℚ p) fun k _ => ?_
      have hdivmod : m * k = p * ((m * k) / p) + f k := (Nat.div_add_mod (m * k) p).symm
      have hdiff : (1 - (X : ℚ[X]) ^ (m * k)) - (1 - (X : ℚ[X]) ^ (f k)) =
          -(X : ℚ[X]) ^ (f k) * ((X : ℚ[X]) ^ (p * ((m * k) / p)) - 1) := by
        conv_lhs => lhs; rhs; rw [hdivmod, pow_add]
        ring
      rw [hdiff, ← X_sub_one_mul_qIntK (p * ((m * k) / p))]
      have hq_dvd : qIntK ℚ p ∣ qIntK ℚ (p * ((m * k) / p)) :=
        ⟨qFrobK ℚ p (qIntK ℚ ((m * k) / p)), (qIntK_mul_qFrobK p ((m * k) / p)).symm⟩
      exact dvd_mul_of_dvd_right (dvd_mul_of_dvd_right hq_dvd _) _
    rw [map_pow, show (qFrobK ℚ m E) ^ 2 - E ^ 2 = (qFrobK ℚ m E - E) * (qFrobK ℚ m E + E) by ring]
    exact dvd_mul_of_dvd_left hdvd_E _

end MissingPrimePochhammerIdempotent

section Gl2HabiroHierarchy

private theorem rat_sq_ne_prime_div_const (p c : ℕ) (hp : p.Prime) (hc : c ≠ 0)
    (hcfac : c.factorization p = 0) (r : ℚ) :
    (c : ℚ) * r ^ 2 ≠ (p : ℚ) := by
  intro heq
  have hr0 : r ≠ 0 := by
    intro h0; rw [h0, zero_pow (by norm_num), mul_zero] at heq
    exact Nat.cast_ne_zero.mpr hp.ne_zero heq.symm
  have hnum_ne : r.num.natAbs ≠ 0 := Int.natAbs_ne_zero.mpr (Rat.num_ne_zero.mpr hr0)
  have hden_ne : r.den ≠ 0 := r.den_nz
  have hmul_q : (c : ℚ) * (r * (r.den : ℚ)) ^ 2 = (p : ℚ) * (r.den : ℚ) ^ 2 := by
    linear_combination (r.den : ℚ) ^ 2 * heq
  rw [Rat.mul_den_eq_num] at hmul_q
  have hnum_sq : (r.num : ℚ) ^ 2 = ((r.num.natAbs ^ 2 : ℕ) : ℚ) := by
    have hsq_int : r.num ^ 2 = ((r.num.natAbs ^ 2 : ℕ) : ℤ) := by rw [Nat.cast_pow, Int.natAbs_sq]
    rw [← Int.cast_pow, hsq_int, Int.cast_natCast]
  rw [hnum_sq] at hmul_q
  have hnat : c * r.num.natAbs ^ 2 = p * r.den ^ 2 := by exact_mod_cast hmul_q
  have hfac := congr_arg (fun n : ℕ => n.factorization p) hnat
  rw [Nat.factorization_mul hc (pow_ne_zero 2 hnum_ne),
      Nat.factorization_mul hp.ne_zero (pow_ne_zero 2 hden_ne),
      Finsupp.add_apply, Finsupp.add_apply, Nat.factorization_pow, Nat.factorization_pow,
      Finsupp.smul_apply, Finsupp.smul_apply, hp.factorization_self, hcfac] at hfac
  simp only [smul_eq_mul] at hfac; omega

private theorem poly_sq_coeff_two_mul {K : Type*} [CommRing K] (p : K[X]) (d : ℕ)
    (hd : p.natDegree ≤ d) :
    (p ^ 2).coeff (2 * d) = (p.coeff d) ^ 2 := by
  rw [sq, Polynomial.coeff_mul, Finset.sum_eq_single (d, d)]
  · ring
  · rintro ⟨i, j⟩ hij hne
    have hsum : i + j = 2 * d := by simpa using hij
    by_cases hi : d < i
    · rw [Polynomial.coeff_eq_zero_of_natDegree_lt (lt_of_le_of_lt hd hi), zero_mul]
    · have hj : d < j := by
        by_cases hid : i = d
        · exfalso; apply hne; ext <;> omega
        · omega
      rw [Polynomial.coeff_eq_zero_of_natDegree_lt (lt_of_le_of_lt hd hj), mul_zero]
  · intro hnot; exfalso; apply hnot; simp [two_mul]

/-- `ℤ[i]`-equivariant CM sum-of-squares obstruction at `p = 5`: `[5]_q` is not a sum of two
squares in `ℚ[q]`. -/
theorem cm_elliptic_p5_no_gaussian_qInt_sum_of_squares :
    ¬ ∃ u v : ℚ[X], u ^ 2 + v ^ 2 = ∑ k ∈ Finset.range 5, (X : ℚ[X]) ^ k := by
  rintro ⟨u, v, huv⟩
  have hrhs_deg : ∀ N : ℕ, 5 ≤ N → (∑ k ∈ Finset.range 5, (X : ℚ[X]) ^ k).coeff N = 0 := by
    intro N hN; rw [Polynomial.finsetSum_coeff]; simp_rw [Polynomial.coeff_X_pow]
    refine Finset.sum_eq_zero fun k hk => ?_
    have hk5 := Finset.mem_range.mp hk; simp [show N ≠ k by omega]
  have hmax_le : max u.natDegree v.natDegree ≤ 2 := by
    by_contra hgt
    let d : ℕ := max u.natDegree v.natDegree
    have hd3 : 3 ≤ d := by omega
    have htop := congr_arg (fun p : ℚ[X] => p.coeff (2 * d)) huv
    rw [Polynomial.coeff_add, poly_sq_coeff_two_mul u d (le_max_left _ _),
        poly_sq_coeff_two_mul v d (le_max_right _ _), hrhs_deg (2 * d) (by omega)] at htop
    have hu_d : u.coeff d = 0 := by nlinarith [sq_nonneg (u.coeff d), sq_nonneg (v.coeff d)]
    have hv_d : v.coeff d = 0 := by nlinarith [sq_nonneg (u.coeff d), sq_nonneg (v.coeff d)]
    rcases max_choice u.natDegree v.natDegree with hdu | hdv
    · have hd_eq : d = u.natDegree := hdu
      have hu_ne : u ≠ 0 := by intro h0; rw [h0, Polynomial.natDegree_zero] at hd_eq; omega
      exact Polynomial.leadingCoeff_ne_zero.mpr hu_ne (by rw [Polynomial.leadingCoeff, ← hd_eq, hu_d])
    · have hd_eq : d = v.natDegree := hdv
      have hv_ne : v ≠ 0 := by intro h0; rw [h0, Polynomial.natDegree_zero] at hd_eq; omega
      exact Polynomial.leadingCoeff_ne_zero.mpr hv_ne (by rw [Polynomial.leadingCoeff, ← hd_eq, hv_d])
  have hu_le : u.natDegree ≤ 2 := le_trans (le_max_left _ _) hmax_le
  have hv_le : v.natDegree ≤ 2 := le_trans (le_max_right _ _) hmax_le
  have hu_expand : u = C (u.coeff 0) + C (u.coeff 1) * X + C (u.coeff 2) * X ^ 2 := by
    ext n; rcases n with _ | _ | _ | n'
    · simp
    · simp
    · simp
    · rw [Polynomial.coeff_eq_zero_of_natDegree_lt (by omega : u.natDegree < n' + 3)]; simp
  have hv_expand : v = C (v.coeff 0) + C (v.coeff 1) * X + C (v.coeff 2) * X ^ 2 := by
    ext n; rcases n with _ | _ | _ | n'
    · simp
    · simp
    · simp
    · rw [Polynomial.coeff_eq_zero_of_natDegree_lt (by omega : v.natDegree < n' + 3)]; simp
  let u0 := u.coeff 0; let u1 := u.coeff 1; let u2 := u.coeff 2
  let v0 := v.coeff 0; let v1 := v.coeff 1; let v2 := v.coeff 2
  have hquad_sq : ∀ a0 a1 a2 : ℚ,
      (C a0 + C a1 * (X : ℚ[X]) + C a2 * X ^ 2) ^ 2 =
      C (a0 ^ 2) + C (2 * a0 * a1) * X + C (2 * a0 * a2 + a1 ^ 2) * X ^ 2 +
      C (2 * a1 * a2) * X ^ 3 + C (a2 ^ 2) * X ^ 4 := fun a0 a1 a2 => by
    simp only [map_add, map_mul, map_pow, map_ofNat]; ring
  have huv_exp :
      C (u0 ^ 2 + v0 ^ 2) + C (2 * u0 * u1 + 2 * v0 * v1) * (X : ℚ[X]) +
        C (2 * u0 * u2 + u1 ^ 2 + 2 * v0 * v2 + v1 ^ 2) * X ^ 2 +
        C (2 * u1 * u2 + 2 * v1 * v2) * X ^ 3 + C (u2 ^ 2 + v2 ^ 2) * X ^ 4 =
      1 + X + X ^ 2 + X ^ 3 + X ^ 4 := by
    have h := huv
    rw [hu_expand, hv_expand, hquad_sq, hquad_sq,
        show (∑ k ∈ Finset.range 5, (X : ℚ[X]) ^ k) = 1 + X + X ^ 2 + X ^ 3 + X ^ 4 by
          simp [Finset.sum_range_succ]] at h
    calc C (u0 ^ 2 + v0 ^ 2) + C (2 * u0 * u1 + 2 * v0 * v1) * (X : ℚ[X]) +
          C (2 * u0 * u2 + u1 ^ 2 + 2 * v0 * v2 + v1 ^ 2) * X ^ 2 +
          C (2 * u1 * u2 + 2 * v1 * v2) * X ^ 3 + C (u2 ^ 2 + v2 ^ 2) * X ^ 4
        = (C (u0 ^ 2) + C (2 * u0 * u1) * X + C (2 * u0 * u2 + u1 ^ 2) * X ^ 2 +
            C (2 * u1 * u2) * X ^ 3 + C (u2 ^ 2) * X ^ 4) +
          (C (v0 ^ 2) + C (2 * v0 * v1) * X + C (2 * v0 * v2 + v1 ^ 2) * X ^ 2 +
            C (2 * v1 * v2) * X ^ 3 + C (v2 ^ 2) * X ^ 4) := by simp only [map_add]; ring
      _ = 1 + X + X ^ 2 + X ^ 3 + X ^ 4 := h
  have hc0 : u0 ^ 2 + v0 ^ 2 = 1 := by
    have h := congr_arg (fun p : ℚ[X] => p.coeff 0) huv_exp
    simp only [Polynomial.coeff_add, Polynomial.coeff_C_mul, Polynomial.coeff_C,
      Polynomial.coeff_one, Polynomial.coeff_X_pow, Polynomial.coeff_X] at h; norm_num at h; exact h
  have hc1 : 2 * u0 * u1 + 2 * v0 * v1 = 1 := by
    have h := congr_arg (fun p : ℚ[X] => p.coeff 1) huv_exp
    simp only [Polynomial.coeff_add, Polynomial.coeff_C_mul, Polynomial.coeff_C,
      Polynomial.coeff_one, Polynomial.coeff_X_pow, Polynomial.coeff_X] at h; norm_num at h; exact h
  have hc2 : 2 * u0 * u2 + u1 ^ 2 + 2 * v0 * v2 + v1 ^ 2 = 1 := by
    have h := congr_arg (fun p : ℚ[X] => p.coeff 2) huv_exp
    simp only [Polynomial.coeff_add, Polynomial.coeff_C_mul, Polynomial.coeff_C,
      Polynomial.coeff_one, Polynomial.coeff_X_pow, Polynomial.coeff_X] at h; norm_num at h; exact h
  have hc3 : 2 * u1 * u2 + 2 * v1 * v2 = 1 := by
    have h := congr_arg (fun p : ℚ[X] => p.coeff 3) huv_exp
    simp only [Polynomial.coeff_add, Polynomial.coeff_C_mul, Polynomial.coeff_C,
      Polynomial.coeff_one, Polynomial.coeff_X_pow, Polynomial.coeff_X] at h; norm_num at h; exact h
  have hc4 : u2 ^ 2 + v2 ^ 2 = 1 := by
    have h := congr_arg (fun p : ℚ[X] => p.coeff 4) huv_exp
    simp only [Polynomial.coeff_add, Polynomial.coeff_C_mul, Polynomial.coeff_C,
      Polynomial.coeff_one, Polynomial.coeff_X_pow, Polynomial.coeff_X] at h; norm_num at h; exact h
  have hdiff13 : u1 * (u0 - u2) + v1 * (v0 - v2) = 0 := by
    linear_combination (1 / 2 : ℚ) * hc1 - (1 / 2 : ℚ) * hc3
  have hsum13 : u1 * (u0 + u2) + v1 * (v0 + v2) = 1 := by
    linear_combination (1 / 2 : ℚ) * hc1 + (1 / 2 : ℚ) * hc3
  let s : ℚ := u0 * u2 + v0 * v2
  let w : ℚ := u1 * (v0 + v2) - v1 * (u0 + u2)
  have hsw : 2 * (1 - s) * w = 0 := by
    dsimp only [s, w]
    linear_combination
      ((u0 - u2) * (v0 + v2) - (v0 - v2) * (u0 + u2)) * hdiff13 +
      (u1 * (v0 - v2) - v1 * (u0 - u2)) * hc0 -
      (u1 * (v0 - v2) - v1 * (u0 - u2)) * hc4 -
      (u1 * (v0 + v2) - v1 * (u0 + u2)) * hc0 -
      (u1 * (v0 + v2) - v1 * (u0 + u2)) * hc4
  have hs_ne1 : 1 - s ≠ 0 := by
    intro hs1; have hs_eq : s = 1 := by linarith
    have : u1 ^ 2 + v1 ^ 2 = -1 := by dsimp only [s] at hs_eq; linear_combination hc2 - 2 * hs_eq
    nlinarith [sq_nonneg u1, sq_nonneg v1]
  have hw0 : w = 0 := (mul_eq_zero.mp hsw).resolve_left (mul_ne_zero two_ne_zero hs_ne1)
  have hnorm_a : (u0 + u2) ^ 2 + (v0 + v2) ^ 2 = 2 * (1 + s) := by dsimp only [s]; linear_combination hc0 + hc4
  have hnorm_p : u1 ^ 2 + v1 ^ 2 = 1 - 2 * s := by dsimp only [s]; linear_combination hc2
  have hlag_id : (u1 * (u0 + u2) + v1 * (v0 + v2)) ^ 2 + w ^ 2 =
      (u1 ^ 2 + v1 ^ 2) * ((u0 + u2) ^ 2 + (v0 + v2) ^ 2) := by dsimp only [w]; ring
  rw [hsum13, hnorm_p, hnorm_a] at hlag_id
  have hlagrange : (4 * s + 1) ^ 2 + 4 * w ^ 2 = 5 := by linear_combination 4 * hlag_id
  rw [hw0] at hlagrange
  have h5 : ((1 : ℕ) : ℚ) * (4 * s + 1) ^ 2 = ((5 : ℕ) : ℚ) := by push_cast; linarith
  exact rat_sq_ne_prime_div_const 5 1 (by decide) (by decide) (by simp) (4 * s + 1) h5

/-- Non-`ℤ[i]`-equivariant CM elliptic Frobenius lift at `p = 5` over `Mat₂(ℤ[q])`. -/
theorem cm_elliptic_p5_non_equivariant_habiro_lift :
    ∃ M : Matrix (Fin 2) (Fin 2) ℤ[X],
      M.det = (∑ k ∈ Finset.range 5, (X : ℤ[X]) ^ k) ∧
      M.map (Polynomial.eval 1) = ![![(-1 : ℤ), -2], ![2, -1]] := by
  refine ⟨![![-(X : ℤ[X]) ^ 2, -(1 + (X : ℤ[X]) ^ 3)], ![1 + (X : ℤ[X]), -1]], ?_, ?_⟩
  · rw [Matrix.det_fin_two]
    simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Finset.sum_range_succ, Finset.sum_range_zero]
    ring
  · ext i j; fin_cases i <;> fin_cases j <;> simp

/-- `2 × 2` rational centralizer quadratic-discriminant rigidity. -/
theorem mat2_comm_quadratic_discriminant_ratio_is_square
    (A B : Matrix (Fin 2) (Fin 2) ℚ) (hcomm : A * B = B * A)
    (hnsq : ¬ ∃ r : ℚ, r ^ 2 = (Matrix.trace A) ^ 2 - 4 * A.det) :
    ∃ α β : ℚ,
      B = α • (1 : Matrix (Fin 2) (Fin 2) ℚ) + β • A ∧
      (Matrix.trace B) ^ 2 - 4 * B.det = β ^ 2 * ((Matrix.trace A) ^ 2 - 4 * A.det) := by
  have ha01 : A 0 1 ≠ 0 := by
    intro h0; apply hnsq; refine ⟨A 0 0 - A 1 1, ?_⟩
    simp only [Matrix.trace_fin_two, Matrix.det_fin_two, h0, zero_mul, sub_zero]; ring
  let β : ℚ := B 0 1 / A 0 1
  let α : ℚ := B 0 0 - β * A 0 0
  have hb01 : B 0 1 = β * A 0 1 := (div_mul_cancel₀ (B 0 1) ha01).symm
  have h00 := congr_fun (congr_fun hcomm 0) 0
  simp only [Matrix.mul_apply, Fin.sum_univ_two] at h00
  have hb10 : B 1 0 = β * A 1 0 := mul_left_cancel₀ ha01 (by linear_combination h00 + hb01 * A 1 0)
  have h01 := congr_fun (congr_fun hcomm 0) 1
  simp only [Matrix.mul_apply, Fin.sum_univ_two] at h01
  have hb11 : B 1 1 = α + β * A 1 1 :=
    mul_left_cancel₀ ha01 (by dsimp only [α]; linear_combination h01 - hb01 * (A 0 0 - A 1 1))
  have hB_eq : B = α • (1 : Matrix (Fin 2) (Fin 2) ℚ) + β • A := by
    ext i j; fin_cases i <;> fin_cases j
    · simp [α]
    · simp [hb01]
    · simp [hb10]
    · simp [hb11]
  refine ⟨α, β, hB_eq, ?_⟩
  rw [hB_eq]
  simp only [Matrix.trace_fin_two, Matrix.det_fin_two, Matrix.add_apply, Matrix.smul_apply,
    Matrix.one_apply, smul_eq_mul]
  norm_num; ring

/-- Non-CM elliptic curve `X₀(11)` strict `q = 1` polynomial Habiro absolute shtuka no-go theorem. -/
theorem non_cm_x0_11_no_strict_habiro_shtuka :
    ¬ ∃ S : HabiroAbsoluteShtuka 2,
      Matrix.trace ((S.frobMat 2).map (Polynomial.eval 1)) = -2 ∧
      ((S.frobMat 2).map (Polynomial.eval 1)).det = 2 ∧
      Matrix.trace ((S.frobMat 3).map (Polynomial.eval 1)) = -1 ∧
      ((S.frobMat 3).map (Polynomial.eval 1)).det = 3 := by
  rintro ⟨S, htr2, hdet2, htr3, hdet3⟩
  let A_Z := (S.frobMat 2).map (Polynomial.eval 1)
  let B_Z := (S.frobMat 3).map (Polynomial.eval 1)
  have hcommZ : A_Z * B_Z = B_Z * A_Z := S.eval_one_comm 2 3 (by norm_num) (by norm_num)
  let A : Matrix (Fin 2) (Fin 2) ℚ := A_Z.map (Int.castRingHom ℚ)
  let B : Matrix (Fin 2) (Fin 2) ℚ := B_Z.map (Int.castRingHom ℚ)
  have hcommQ : A * B = B * A := by
    let φM : Matrix (Fin 2) (Fin 2) ℤ →+* Matrix (Fin 2) (Fin 2) ℚ :=
      RingHom.mapMatrix (Int.castRingHom ℚ)
    simpa [φM, A, B, map_mul] using congr_arg φM hcommZ
  have hdiscA : (Matrix.trace A) ^ 2 - 4 * A.det = -4 := by
    have htrA : Matrix.trace A = ((Matrix.trace A_Z : ℤ) : ℚ) := by simp [A, Matrix.trace_fin_two]
    have hdetA : A.det = ((A_Z.det : ℤ) : ℚ) := by simp [A, Matrix.det_fin_two]
    rw [htrA, hdetA, htr2, hdet2]; norm_num
  have hdiscB : (Matrix.trace B) ^ 2 - 4 * B.det = -11 := by
    have htrB : Matrix.trace B = ((Matrix.trace B_Z : ℤ) : ℚ) := by simp [B, Matrix.trace_fin_two]
    have hdetB : B.det = ((B_Z.det : ℤ) : ℚ) := by simp [B, Matrix.det_fin_two]
    rw [htrB, hdetB, htr3, hdet3]; norm_num
  have hnsqA : ¬ ∃ r : ℚ, r ^ 2 = (Matrix.trace A) ^ 2 - 4 * A.det := by
    rw [hdiscA]; rintro ⟨r, hr⟩; nlinarith [sq_nonneg r]
  obtain ⟨_, β, _, hratio⟩ := mat2_comm_quadratic_discriminant_ratio_is_square A B hcommQ hnsqA
  rw [hdiscA, hdiscB] at hratio
  have h11 : ((4 : ℕ) : ℚ) * β ^ 2 = ((11 : ℕ) : ℚ) := by push_cast; linarith
  exact rat_sq_ne_prime_div_const 11 4 (by decide) (by decide)
    (Nat.factorization_eq_zero_of_not_dvd (by decide : ¬ (11 : ℕ) ∣ 4)) β h11

end Gl2HabiroHierarchy

section WienerL1SplitRadical

/-- Wiener `ℓ¹` norm `‖f‖₁ = ∑ k ∈ f.support, |f.coeff k|` of an integer polynomial `f ∈ ℤ[X]`. -/
def polyL1 (f : ℤ[X]) : ℤ :=
  f.support.sum (fun k => |f.coeff k|)

theorem qFrob_l1_isometry (m : ℕ) (hm : 1 ≤ m) (f : ℤ[X]) :
    (qFrob m f).support.sum (fun k => |((qFrob m f).coeff k)|) =
      f.support.sum (fun k => |f.coeff k|) := by
  have hm_pos : 0 < m := by omega
  have hsupp : (qFrob m f).support = f.support.image (fun k => m * k) := by
    ext r; simp only [Polynomial.mem_support_iff, Finset.mem_image]
    constructor
    · intro hne
      by_cases hdvd : m ∣ r
      · rcases hdvd with ⟨k, rfl⟩; exact ⟨k, by rwa [← qFrob_coeff_mul m hm f k], rfl⟩
      · exact (hne (qFrob_coeff_eq_zero_of_not_dvd m f hdvd)).elim
    · rintro ⟨k, hk, rfl⟩; rwa [qFrob_coeff_mul m hm f k]
  rw [hsupp, Finset.sum_image]
  · exact Finset.sum_congr rfl fun k _ => by rw [qFrob_coeff_mul m hm f k]
  · intro x _ y _ hxy; exact Nat.eq_of_mul_eq_mul_left hm_pos hxy

theorem polyL1_add_le (p q : ℤ[X]) : polyL1 (p + q) ≤ polyL1 p + polyL1 q := by
  unfold polyL1; let U := p.support ∪ q.support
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
  exact Finset.sum_le_sum fun k _ => by rw [Polynomial.coeff_add]; exact abs_add_le _ _

theorem polyL1_neg (p : ℤ[X]) : polyL1 (-p) = polyL1 p := by
  unfold polyL1; rw [Polynomial.support_neg]
  exact Finset.sum_congr rfl fun _ _ => by rw [Polynomial.coeff_neg, abs_neg]

theorem polyL1_sub_le (p q : ℤ[X]) : polyL1 (p - q) ≤ polyL1 p + polyL1 q := by
  rw [sub_eq_add_neg, ← polyL1_neg q]; exact polyL1_add_le p (-q)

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
    intro r hr; have hne := Polynomial.mem_support_iff.mp hr
    rw [← Polynomial.C_mul_X_pow_eq_monomial, mul_assoc, mul_comm ((X : ℤ[X]) ^ n) q, ← mul_assoc] at hne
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
  unfold polyL1 at *; rw [Finset.sum_mul]
  exact Finset.sum_le_sum fun i _ => polyL1_monomial_mul_le i (p.coeff i) q

theorem polyL1_qInt (n : ℕ) : polyL1 (qInt n) = (n : ℤ) := by
  unfold polyL1
  have hcoeff : ∀ k : ℕ, (qInt n).coeff k = if k < n then 1 else 0 := by
    intro k; unfold qInt; rw [Polynomial.finsetSum_coeff]; simp_rw [Polynomial.coeff_X_pow]
    by_cases hk : k < n
    · rw [if_pos hk, Finset.sum_ite_eq _ k, if_pos (Finset.mem_range.mpr hk)]
    · rw [if_neg hk, Finset.sum_ite_eq _ k, if_neg (by simpa using hk)]
  have hsupp : (qInt n).support = Finset.range n := by
    ext k; simp only [Polynomial.mem_support_iff, Finset.mem_range, hcoeff k]
    split_ifs with h <;> simp [h]
  rw [hsupp]
  have h1 : ∀ k ∈ Finset.range n, |(qInt n).coeff k| = (1 : ℤ) := fun k hk => by
    rw [hcoeff k, if_pos (Finset.mem_range.mp hk)]; norm_num
  rw [Finset.sum_congr rfl h1]; simp

/-- Split-radical Habiro determinant Wiener `ℓ¹` ceiling `‖Δ‖₁ ≤ 2 a b` and `q = 1` derivative. -/
theorem splitRadicalHabiroDet_l1_le_two_mul (M1 M2 a b : ℕ) (h1 : 1 ≤ M1) (h2 : 1 ≤ M2) :
    let Δ : ℤ[X] :=
      qFrob M1 (qInt a) * qFrob M2 (qInt (a + b)) -
        qFrob M2 (qInt a) * qFrob M1 (qInt (a + b))
    Δ.support.sum (fun k => |Δ.coeff k|) ≤ 2 * (a : ℤ) * (b : ℤ) ∧
    2 * (Polynomial.derivative Δ).eval 1 =
      ((M2 : ℤ) - (M1 : ℤ)) * (a : ℤ) * (b : ℤ) * ((a : ℤ) + (b : ℤ)) := by
  intro Δ
  have hthree : Δ =
      (X : ℤ[X]) ^ (M2 * a) * (qFrob M1 (qInt a) * qFrob M2 (qInt b)) -
        (X : ℤ[X]) ^ (M1 * a) * (qFrob M2 (qInt a) * qFrob M1 (qInt b)) := by
    dsimp only [Δ]
    rw [← qInt_abc_lift a b, map_add, map_add, map_mul, map_mul, qFrob_X_pow, qFrob_X_pow]; ring
  have hX_l1 : ∀ k : ℕ, polyL1 ((X : ℤ[X]) ^ k) ≤ 1 := by
    intro k
    have hmon : (X : ℤ[X]) ^ k = Polynomial.monomial k 1 * 1 := by
      rw [mul_one, ← Polynomial.C_mul_X_pow_eq_monomial, map_one, one_mul]
    rw [hmon]
    have h1_l1 : polyL1 (1 : ℤ[X]) = 1 := by
      unfold polyL1; rw [show (1 : ℤ[X]) = C 1 by rfl, Polynomial.support_C one_ne_zero]; simp
    refine le_trans (polyL1_monomial_mul_le k 1 1) ?_; rw [h1_l1]; norm_num
  constructor
  · change polyL1 Δ ≤ 2 * (a : ℤ) * (b : ℤ)
    rw [hthree]
    have hterm1 : polyL1 ((X : ℤ[X]) ^ (M2 * a) * (qFrob M1 (qInt a) * qFrob M2 (qInt b))) ≤
        (a : ℤ) * (b : ℤ) := by
      have hm1 : polyL1 (qFrob M1 (qInt a)) = (a : ℤ) := by
        unfold polyL1; rw [qFrob_l1_isometry M1 h1]; exact polyL1_qInt a
      have hm2 : polyL1 (qFrob M2 (qInt b)) = (b : ℤ) := by
        unfold polyL1; rw [qFrob_l1_isometry M2 h2]; exact polyL1_qInt b
      have hprod : polyL1 (qFrob M1 (qInt a) * qFrob M2 (qInt b)) ≤ (a : ℤ) * (b : ℤ) := by
        simpa [hm1, hm2] using poly_l1_mul_le (qFrob M1 (qInt a)) (qFrob M2 (qInt b))
      have hnonneg : 0 ≤ polyL1 (qFrob M1 (qInt a) * qFrob M2 (qInt b)) :=
        Finset.sum_nonneg fun _ _ => abs_nonneg _
      refine le_trans (poly_l1_mul_le _ _) ?_; nlinarith [hX_l1 (M2 * a)]
    have hterm2 : polyL1 ((X : ℤ[X]) ^ (M1 * a) * (qFrob M2 (qInt a) * qFrob M1 (qInt b))) ≤
        (a : ℤ) * (b : ℤ) := by
      have hm2 : polyL1 (qFrob M2 (qInt a)) = (a : ℤ) := by
        unfold polyL1; rw [qFrob_l1_isometry M2 h2]; exact polyL1_qInt a
      have hm1 : polyL1 (qFrob M1 (qInt b)) = (b : ℤ) := by
        unfold polyL1; rw [qFrob_l1_isometry M1 h1]; exact polyL1_qInt b
      have hprod : polyL1 (qFrob M2 (qInt a) * qFrob M1 (qInt b)) ≤ (a : ℤ) * (b : ℤ) := by
        simpa [hm2, hm1] using poly_l1_mul_le (qFrob M2 (qInt a)) (qFrob M1 (qInt b))
      have hnonneg : 0 ≤ polyL1 (qFrob M2 (qInt a) * qFrob M1 (qInt b)) :=
        Finset.sum_nonneg fun _ _ => abs_nonneg _
      refine le_trans (poly_l1_mul_le _ _) ?_; nlinarith [hX_l1 (M1 * a)]
    refine le_trans (polyL1_sub_le _ _) ?_; linarith
  · have heval_frob : ∀ m (f : ℤ[X]), (qFrob m f).eval 1 = f.eval 1 := fun m f => by
      change ((Polynomial.evalRingHom (1 : ℤ)).comp (qFrob m)) f = Polynomial.evalRingHom 1 f
      congr 1; ext <;> simp
    dsimp only [Δ]
    rw [map_sub, Polynomial.eval_sub, Polynomial.derivative_mul, Polynomial.derivative_mul,
      Polynomial.eval_add, Polynomial.eval_add, Polynomial.eval_mul, Polynomial.eval_mul,
      Polynomial.eval_mul, Polynomial.eval_mul, heval_frob, heval_frob, heval_frob, heval_frob,
      deriv_qFrob_eval_one, deriv_qFrob_eval_one, deriv_qFrob_eval_one, deriv_qFrob_eval_one,
      qInt_eval_one, qInt_eval_one]
    have hda := qInt_deriv_eval_one a
    have hdc := qInt_deriv_eval_one (a + b)
    push_cast at hdc ⊢
    linear_combination
      (a : ℤ) * ((M2 : ℤ) - (M1 : ℤ)) * hdc - ((a : ℤ) + (b : ℤ)) * ((M2 : ℤ) - (M1 : ℤ)) * hda

end WienerL1SplitRadical

/-! ## Part III — Universal All-Weights (`r ∈ ℕ`) Motivic `H¹` Classification,
    `(q; q)_n`-Completion Necessity & `IsDisc` Bergman → Picard–Parshin Slope-1 Bridge -/

section WeightZeroClassification

private noncomputable def cobZero {K : Type*} [CommRing K] (h : K[X]) (m : ℕ) : K[X] :=
  h - qFrobK K m h

private theorem cobZero_add {K : Type*} [CommRing K] (h₁ h₂ : K[X]) (m : ℕ) :
    cobZero (h₁ + h₂) m = cobZero h₁ m + cobZero h₂ m := by
  unfold cobZero; rw [map_add]; ring

private theorem cobZero_one {K : Type*} [CommRing K] (h : K[X]) :
    cobZero h 1 = 0 := by
  have h1 : qFrobK K 1 h = h := by
    change (qFrobK K 1) h = (RingHom.id K[X]) h; congr 1; ext <;> simp
  unfold cobZero; rw [h1, sub_self]

private theorem cobZero_mul {K : Type*} [CommRing K] (h : K[X]) (m n : ℕ) :
    cobZero h (m * n) = qFrobK K m (cobZero h n) + cobZero h m := by
  unfold cobZero; rw [map_sub, qFrobK_comp]; ring

private theorem exists_weight_zero_gauge_even_pos_zero {K : Type*} [CommRing K] (p : K[X]) :
    ∃ h : K[X], ∀ k : ℕ, 1 ≤ k → (p - cobZero h 2).coeff (2 * k) = 0 := by
  have heven : ∀ N : ℕ, ∀ f : K[X], (∀ j : ℕ, N < j → f.coeff (2 * j) = 0) →
      ∃ h : K[X], ∀ k : ℕ, 1 ≤ k → (f - cobZero h 2).coeff (2 * k) = 0 := by
    intro N
    induction N with
    | zero =>
      intro f hf; refine ⟨0, fun k hk => ?_⟩
      have h0 : cobZero (0 : K[X]) 2 = 0 := by simp [cobZero]
      rw [h0, sub_zero]; exact hf k (by omega)
    | succ M ih =>
      intro f hf
      let c : K := f.coeff (2 * (M + 1))
      let h₀ : K[X] := -C c * (X : K[X]) ^ (M + 1)
      have hcob₀ : cobZero h₀ 2 =
          C c * (X : K[X]) ^ (2 * (M + 1)) - C c * (X : K[X]) ^ (M + 1) := by
        unfold cobZero; dsimp only [h₀]
        simp only [map_mul, map_neg, qFrobK_C, qFrobK_X_pow]; ring
      let f₁ : K[X] := f - cobZero h₀ 2
      have hf₁ : ∀ j : ℕ, M < j → f₁.coeff (2 * j) = 0 := by
        intro j hj; dsimp only [f₁]
        rw [Polynomial.coeff_sub, hcob₀, Polynomial.coeff_sub,
            Polynomial.coeff_C_mul, Polynomial.coeff_C_mul,
            Polynomial.coeff_X_pow, Polynomial.coeff_X_pow]
        by_cases hjeq : j = M + 1
        · subst hjeq
          have hne : 2 * (M + 1) ≠ M + 1 := by omega
          simp [hne, c]
        · have hgt : M + 1 < j := by omega
          have hne1 : 2 * j ≠ 2 * (M + 1) := by omega
          have hne2 : 2 * j ≠ M + 1 := by omega
          simp [hne1, hne2, hf j hgt]
      obtain ⟨h₁, hh₁⟩ := ih f₁ hf₁
      refine ⟨h₀ + h₁, fun k hk => ?_⟩
      rw [cobZero_add, ← sub_sub]; exact hh₁ k hk
  exact heven p.natDegree p (fun j hj => Polynomial.coeff_eq_zero_of_natDegree_lt (by omega))

/-- Complete weight-0 polynomial Habiro `H¹` classification over any field `K`. -/
theorem habiro_H1_weight_zero_complete_classification {K : Type*} [Field K]
    (z : ℕ → K[X]) (hz1 : z 1 = 0)
    (hzmul : ∀ m n : ℕ, 1 ≤ m → 1 ≤ n →
      z (m * n) = Polynomial.eval₂RingHom Polynomial.C ((X : K[X]) ^ m) (z n) + z m) :
    ∃ (v : ℕ → K) (h : K[X]),
      v 1 = 0 ∧
      (∀ m n : ℕ, 1 ≤ m → 1 ≤ n → v (m * n) = v m + v n) ∧
      (∀ m : ℕ, 1 ≤ m →
        z m = Polynomial.C (v m) +
          (h - Polynomial.eval₂RingHom Polynomial.C ((X : K[X]) ^ m) h)) := by
  have hzmul' : ∀ m n : ℕ, 1 ≤ m → 1 ≤ n → z (m * n) = qFrobK K m (z n) + z m := hzmul
  obtain ⟨h, hcev⟩ := exists_weight_zero_gauge_even_pos_zero (z 2)
  let z' : ℕ → K[X] := fun m => z m - cobZero h m
  have hz'1 : z' 1 = 0 := by dsimp only [z']; rw [hz1, cobZero_one, sub_zero]
  have hz'_mul : ∀ m n : ℕ, 1 ≤ m → 1 ≤ n → z' (m * n) = qFrobK K m (z' n) + z' m := by
    intro m n hm hn; dsimp only [z']; rw [hzmul' m n hm hn, cobZero_mul h m n, map_sub]; ring
  have hz'_comm : ∀ m n : ℕ, 1 ≤ m → 1 ≤ n →
      z' n - qFrobK K m (z' n) = z' m - qFrobK K n (z' m) := by
    intro m n hm hn
    have hmn := hz'_mul m n hm hn
    have hnm := hz'_mul n m hn hm
    rw [mul_comm n m] at hnm
    calc z' n - qFrobK K m (z' n)
        = (qFrobK K n (z' m) + z' n) - qFrobK K m (z' n) - qFrobK K n (z' m) := by ring
      _ = (qFrobK K m (z' n) + z' m) - qFrobK K m (z' n) - qFrobK K n (z' m) := by rw [← hnm, ← hmn]
      _ = z' m - qFrobK K n (z' m) := by ring
  have hdeg3 : (z' 3).natDegree = 0 := by
    by_contra hgt; have hd3 : 1 ≤ (z' 3).natDegree := by omega
    let d₃ : ℕ := (z' 3).natDegree
    have hz3_ne : z' 3 ≠ 0 := by intro h0; rw [h0, Polynomial.natDegree_zero] at hd3; omega
    have hlc3 : (z' 3).coeff d₃ ≠ 0 := Polynomial.leadingCoeff_ne_zero.mpr hz3_ne
    have heq := congr_arg (fun p : K[X] => p.coeff (2 * d₃)) (hz'_comm 2 3 (by norm_num) (by norm_num))
    have hlhs : (z' 3 - qFrobK K 2 (z' 3)).coeff (2 * d₃) = -(z' 3).coeff d₃ := by
      rw [Polynomial.coeff_sub, qFrobK_coeff_mul 2 (by norm_num) (z' 3) d₃,
          Polynomial.coeff_eq_zero_of_natDegree_lt (show (z' 3).natDegree < 2 * d₃ by omega), zero_sub]
    have hrhs : (z' 2 - qFrobK K 3 (z' 2)).coeff (2 * d₃) = 0 := by
      have hfrob3 : (qFrobK K 3 (z' 2)).coeff (2 * d₃) = 0 := by
        by_cases hdvd : 3 ∣ 2 * d₃
        · rcases hdvd with ⟨t, ht⟩
          have ht_ev : 2 ∣ t := (by decide : Nat.Coprime 2 3).dvd_of_dvd_mul_left ⟨d₃, ht.symm⟩
          rcases ht_ev with ⟨k, rfl⟩
          rw [ht, qFrobK_coeff_mul 3 (by norm_num) (z' 2) (2 * k), hcev k (by omega)]
        · exact qFrobK_coeff_eq_zero_of_not_dvd 3 (z' 2) hdvd
      rw [Polynomial.coeff_sub, hcev d₃ hd3, hfrob3, sub_zero]
    rw [hlhs, hrhs] at heq; exact hlc3 (neg_eq_zero.mp heq)
  have hz'3_C : z' 3 = C ((z' 3).coeff 0) := Polynomial.eq_C_of_natDegree_eq_zero hdeg3
  have hz'2_C : z' 2 = C ((z' 2).coeff 0) := by
    have hc23 := hz'_comm 2 3 (by norm_num) (by norm_num)
    rw [hz'3_C, qFrobK_C, sub_self] at hc23
    have hd := congr_arg Polynomial.natDegree (sub_eq_zero.mp hc23.symm)
    rw [qFrobK_natDegree 3 (by norm_num)] at hd
    exact Polynomial.eq_C_of_natDegree_eq_zero (by omega)
  have hz'm_C : ∀ m : ℕ, 1 ≤ m → z' m = C ((z' m).coeff 0) := by
    intro m hm
    have hc2m := hz'_comm 2 m (by norm_num) hm
    rw [hz'2_C, qFrobK_C, sub_self] at hc2m
    have hd := congr_arg Polynomial.natDegree (sub_eq_zero.mp hc2m)
    rw [qFrobK_natDegree 2 (by norm_num)] at hd
    exact Polynomial.eq_C_of_natDegree_eq_zero (by omega)
  let v : ℕ → K := fun m => (z' m).coeff 0
  refine ⟨v, h, ?_, ?_, ?_⟩
  · dsimp only [v]; rw [hz'1]; simp
  · intro m n hm hn
    have hstep := hz'_mul m n hm hn
    rw [hz'm_C (m * n) (Nat.mul_pos hm hn), hz'm_C n hn, hz'm_C m hm, qFrobK_C] at hstep
    have hc0 := congr_arg (fun p : K[X] => p.coeff 0) hstep
    simp only [Polynomial.coeff_add, Polynomial.coeff_C_zero] at hc0
    dsimp only [v]; rw [hc0, add_comm]
  · intro m hm
    have h1 := hz'm_C m hm; dsimp only [z', cobZero, v] at h1 ⊢; exact eq_add_of_sub_eq h1

end WeightZeroClassification

section AllWeightsMotivicClassification

private theorem biweight_descent_to_equal_weight {K : Type*} [Field K] [CharZero K]
    (r : ℕ) :
    ∀ (k : ℕ) (_ : k ≤ r) (w : ℕ → K[X]),
      w 1 = 0 →
      (∀ m n : ℕ, 1 ≤ m → 1 ≤ n →
        w (m * n) = (qIntK K m) ^ (r - k) * qFrobK K m (w n) +
          w m * qFrobK K m ((qIntK K n) ^ r)) →
      ∃ (g : K[X]) (w_r : ℕ → K[X]),
        w_r 1 = 0 ∧
        (∀ m n : ℕ, 1 ≤ m → 1 ≤ n →
          w_r (m * n) = (qIntK K m) ^ r * qFrobK K m (w_r n) +
            w_r m * qFrobK K m ((qIntK K n) ^ r)) ∧
        (∀ m : ℕ, 1 ≤ m →
          w m - (g * (qIntK K m) ^ r - (qIntK K m) ^ (r - k) * qFrobK K m g) =
            ((X : K[X]) - 1) ^ k * w_r m) := by
  intro k
  induction k with
  | zero => intro _ w hw1 hwmul; exact ⟨0, w, hw1, by simpa using hwmul, fun _ _ => by simp⟩
  | succ k ih =>
    intro hk w hw1 hwmul
    set a : ℕ := r - (k + 1)
    have ha_lt : a < r := by omega
    have hnext_a : a + 1 = r - k := by omega
    have h2_ne : ((2 : K) ^ r - (2 : K) ^ a) ≠ 0 := by
      apply sub_ne_zero.mpr
      have hlt_nat : (2 : ℕ) ^ a < (2 : ℕ) ^ r := Nat.pow_lt_pow_right (by norm_num) ha_lt
      intro heq
      exact (ne_of_gt hlt_nat) (Nat.cast_injective (by simpa using heq : (((2 ^ r : ℕ) : K)) = (((2 ^ a : ℕ) : K))))
    let c : K := (w 2).eval 1 / ((2 : K) ^ r - (2 : K) ^ a)
    let w_sh : ℕ → K[X] := fun m => w m - C c * ((qIntK K m) ^ r - (qIntK K m) ^ a)
    have hw_sh_root : ∀ m : ℕ, 1 ≤ m → ((X : K[X]) - 1) ∣ w_sh m := by
      intro m hm
      have h2m := hwmul 2 m (by norm_num) hm
      have hm2 := hwmul m 2 hm (by norm_num)
      rw [mul_comm m 2] at hm2
      have hev := congr_arg (Polynomial.eval 1) (h2m.symm.trans hm2)
      simp only [Polynomial.eval_add, Polynomial.eval_mul, Polynomial.eval_pow,
        qIntK_eval_one, qFrobK_eval_one] at hev
      have hwm1 : (w m).eval 1 = c * ((m : K) ^ r - (m : K) ^ a) := by
        dsimp only [c]; apply mul_left_cancel₀ h2_ne
        have hcancel : ((2 : K) ^ r - (2 : K) ^ a) *
            ((w 2).eval 1 / ((2 : K) ^ r - (2 : K) ^ a) * ((m : K) ^ r - (m : K) ^ a)) =
            (w 2).eval 1 * ((m : K) ^ r - (m : K) ^ a) := by
          rw [← mul_assoc, mul_div_cancel₀ _ h2_ne]
        rw [hcancel]; linear_combination -hev
      have hroot : Polynomial.IsRoot (w_sh m) 1 := by
        change (w_sh m).eval 1 = 0; dsimp only [w_sh]; simp [hwm1]
      simpa using Polynomial.dvd_iff_isRoot.mpr hroot
    let w_next : ℕ → K[X] := fun m => if hm : 1 ≤ m then (hw_sh_root m hm).choose else 0
    have hw_next_spec : ∀ m : ℕ, 1 ≤ m → w_sh m = ((X : K[X]) - 1) * w_next m := fun m hm => by
      dsimp only [w_next]; rw [dif_pos hm]; exact (hw_sh_root m hm).choose_spec
    have hX1_ne : ((X : K[X]) - 1) ≠ 0 := by
      intro h0; have := congr_arg (fun p : K[X] => p.eval 0) h0; simp at this
    have hw_next_1 : w_next 1 = 0 := by
      apply mul_left_cancel₀ hX1_ne
      rw [← hw_next_spec 1 le_rfl, mul_zero]; dsimp only [w_sh]
      have hq1 : qIntK K 1 = 1 := by simp [qIntK]
      simp [hw1, hq1]
    have hw_next_mul : ∀ m n : ℕ, 1 ≤ m → 1 ≤ n →
        w_next (m * n) = (qIntK K m) ^ (r - k) * qFrobK K m (w_next n) +
          w_next m * qFrobK K m ((qIntK K n) ^ r) := by
      intro m n hm hn
      apply mul_left_cancel₀ hX1_ne
      have hsh_mul : w_sh (m * n) =
          (qIntK K m) ^ a * qFrobK K m (w_sh n) + w_sh m * qFrobK K m ((qIntK K n) ^ r) := by
        dsimp only [w_sh]
        rw [hwmul m n hm hn, map_sub, map_mul, qFrobK_C, map_sub, map_pow, map_pow]
        have hqr : (qIntK K (m * n)) ^ r = (qIntK K m) ^ r * (qFrobK K m (qIntK K n)) ^ r := by
          rw [← qIntK_mul_qFrobK m n, mul_pow]
        have hqa : (qIntK K (m * n)) ^ a = (qIntK K m) ^ a * (qFrobK K m (qIntK K n)) ^ a := by
          rw [← qIntK_mul_qFrobK m n, mul_pow]
        rw [hqr, hqa]; ring
      rw [← hw_next_spec (m * n) (Nat.mul_pos hm hn), hsh_mul, hw_next_spec n hn, hw_next_spec m hm,
          map_mul, map_sub, map_one, qFrobK_X, ← X_sub_one_mul_qIntK m, ← hnext_a, pow_succ]; ring
    obtain ⟨g₁, w_r, hwr1, hwrmul, hwr_eq⟩ := ih (by omega) w_next hw_next_1 hw_next_mul
    refine ⟨C c + ((X : K[X]) - 1) * g₁, w_r, hwr1, hwrmul, fun m hm => ?_⟩
    have hstep := congr_arg (fun p : K[X] => ((X : K[X]) - 1) * p) (hwr_eq m hm)
    rw [mul_sub, ← hw_next_spec m hm] at hstep; dsimp only [w_sh] at hstep
    have hga_cob :
        (C c + ((X : K[X]) - 1) * g₁) * (qIntK K m) ^ r -
          (qIntK K m) ^ a * qFrobK K m (C c + ((X : K[X]) - 1) * g₁) =
        C c * ((qIntK K m) ^ r - (qIntK K m) ^ a) +
          ((X : K[X]) - 1) *
            (g₁ * (qIntK K m) ^ r - (qIntK K m) ^ (r - k) * qFrobK K m g₁) := by
      rw [map_add, qFrobK_C, map_mul, map_sub, map_one, qFrobK_X,
          ← X_sub_one_mul_qIntK m, ← hnext_a, pow_succ]; ring
    change w m - ((C c + (X - 1) * g₁) * (qIntK K m) ^ r -
        (qIntK K m) ^ a * qFrobK K m (C c + (X - 1) * g₁)) =
      (X - 1) ^ (k + 1) * w_r m
    rw [hga_cob, pow_succ']; linear_combination hstep

private theorem dvd_pow_sub_pow_of_dvd_sub {R : Type*} [CommRing R] {d x y : R}
    (h : d ∣ (x - y)) (n : ℕ) : d ∣ (x ^ n - y ^ n) := by
  induction n with
  | zero => simp
  | succ k ih =>
    have hid : x ^ (k + 1) - y ^ (k + 1) = (x - y) * x ^ k + y * (x ^ k - y ^ k) := by
      rw [pow_succ', pow_succ']; ring
    rw [hid]; exact dvd_add (dvd_mul_of_dvd_left h _) (dvd_mul_of_dvd_right ih _)

private theorem equal_weight_cocycle_dvd_qIntK_pow {K : Type*} [Field K] [CharZero K]
    (r : ℕ) (w : ℕ → K[X])
    (hwmul : ∀ m n : ℕ, 1 ≤ m → 1 ≤ n →
      w (m * n) = (qIntK K m) ^ r * qFrobK K m (w n) + w m * qFrobK K m ((qIntK K n) ^ r))
    (m : ℕ) (hm : 1 ≤ m) :
    (qIntK K m) ^ r ∣ w m := by
  have hqm_ne : qIntK K m ≠ 0 := by
    intro h0; have hev := congr_arg (Polynomial.eval 1) h0
    simp only [qIntK_eval_one, Polynomial.eval_zero] at hev
    exact Nat.cast_ne_zero.mpr (by omega) hev
  have hmod_succ : qIntK K m ∣ (qIntK K (m + 1) - 1) := by
    refine ⟨X, ?_⟩; unfold qIntK
    rw [Finset.sum_range_succ', pow_zero, Finset.sum_mul]
    rw [show (∑ k ∈ Finset.range m, (X : K[X]) ^ (k + 1)) =
        ∑ k ∈ Finset.range m, (X : K[X]) ^ k * X from Finset.sum_congr rfl fun _ _ => pow_succ _ _]
    ring
  have hmod_frob_m : qIntK K m ∣
      (qFrobK K m (qIntK K (m + 1)) - C (((m + 1 : ℕ) : K))) := by
    have hq_succ : qIntK K (m + 1) = ∑ i ∈ Finset.range (m + 1), (X : K[X]) ^ i := rfl
    have hcast : C (((m + 1 : ℕ) : K)) = ∑ _i ∈ Finset.range (m + 1), (1 : K[X]) := by simp
    rw [hq_succ, map_sum, hcast, ← Finset.sum_sub_distrib]
    refine Finset.dvd_sum fun i _ => ?_
    rw [qFrobK_X_pow, ← X_sub_one_mul_qIntK (m * i), ← qIntK_mul_qFrobK m i]
    exact ⟨(X - 1) * qFrobK K m (qIntK K i), by ring⟩
  have hmod_frob_succ : ∀ f : K[X], qIntK K m ∣ (qFrobK K (m + 1) f - f) := by
    intro f
    induction f using Polynomial.induction_on' with
    | add p q hp hq => rw [map_add, add_sub_add_comm]; exact dvd_add hp hq
    | monomial d c =>
      have hmon : qFrobK K (m + 1) (Polynomial.monomial d c) - Polynomial.monomial d c =
          C c * (X : K[X]) ^ d * ((X : K[X]) ^ (m * d) - 1) := by
        rw [← Polynomial.C_mul_X_pow_eq_monomial, map_mul, qFrobK_C, qFrobK_X_pow,
            show (m + 1) * d = d + m * d by ring, pow_add]; ring
      rw [hmon, ← X_sub_one_mul_qIntK (m * d), ← qIntK_mul_qFrobK m d]
      exact ⟨C c * X ^ d * (X - 1) * qFrobK K m (qIntK K d), by ring⟩
  have hfrob_succ_qm_dvd : qIntK K m ∣ qFrobK K (m + 1) (qIntK K m) := by
    rcases hmod_frob_succ (qIntK K m) with ⟨u, hu⟩; exact ⟨u + 1, by linear_combination hu⟩
  have hind : ∀ j : ℕ, j ≤ r → (qIntK K m) ^ j ∣ w m := by
    intro j
    induction j with
    | zero => intro _; simp
    | succ j ih =>
      intro hj
      obtain ⟨q₀, hwm⟩ := ih (by omega)
      have hcomm :
          (qIntK K m) ^ r * qFrobK K m (w (m + 1)) + w m * qFrobK K m ((qIntK K (m + 1)) ^ r) =
          (qIntK K (m + 1)) ^ r * qFrobK K (m + 1) (w m) + w (m + 1) * qFrobK K (m + 1) ((qIntK K m) ^ r) := by
        have h1 := hwmul m (m + 1) hm (by omega)
        have h2 := hwmul (m + 1) m (by omega) hm
        rw [mul_comm (m + 1) m] at h2; exact h1.symm.trans h2
      rcases hfrob_succ_qm_dvd with ⟨Um, hUm⟩
      have hpow_split : r = (r - j) + j := by omega
      have hterm_rhs1 :
          (qIntK K (m + 1)) ^ r * qFrobK K (m + 1) (w m) =
          (qIntK K m) ^ j *
            ((qIntK K (m + 1)) ^ (r - j) * (qFrobK K m (qIntK K (m + 1))) ^ j * qFrobK K (m + 1) q₀) := by
        have hcoc : qIntK K (m + 1) * qFrobK K (m + 1) (qIntK K m) =
            qIntK K m * qFrobK K m (qIntK K (m + 1)) := by
          rw [qIntK_mul_qFrobK, qIntK_mul_qFrobK, mul_comm]
        rw [hwm, map_mul, map_pow]
        conv_lhs => lhs; rw [hpow_split, pow_add]
        calc (qIntK K (m + 1)) ^ (r - j) * (qIntK K (m + 1)) ^ j *
              ((qFrobK K (m + 1) (qIntK K m)) ^ j * qFrobK K (m + 1) q₀)
            = (qIntK K (m + 1)) ^ (r - j) *
                ((qIntK K (m + 1) * qFrobK K (m + 1) (qIntK K m)) ^ j) *
                qFrobK K (m + 1) q₀ := by rw [mul_pow]; ring
          _ = (qIntK K (m + 1)) ^ (r - j) *
                ((qIntK K m * qFrobK K m (qIntK K (m + 1))) ^ j) *
                qFrobK K (m + 1) q₀ := by rw [hcoc]
          _ = (qIntK K m) ^ j *
                ((qIntK K (m + 1)) ^ (r - j) * (qFrobK K m (qIntK K (m + 1))) ^ j *
                  qFrobK K (m + 1) q₀) := by rw [mul_pow]; ring
      have hr_split : (qIntK K m) ^ r =
          (qIntK K m) ^ j * qIntK K m * (qIntK K m) ^ (r - (j + 1)) := by
        rw [← pow_succ, ← pow_add, show j + 1 + (r - (j + 1)) = r by omega]
      have hterm_rhs2 :
          w (m + 1) * qFrobK K (m + 1) ((qIntK K m) ^ r) =
          (qIntK K m) ^ j *
            (qIntK K m * ((qIntK K m) ^ (r - (j + 1)) * w (m + 1) * Um ^ r)) := by
        rw [map_pow, hUm, mul_pow, hr_split]; ring
      have hterm_lhs1 :
          (qIntK K m) ^ r * qFrobK K m (w (m + 1)) =
          (qIntK K m) ^ j *
            (qIntK K m * ((qIntK K m) ^ (r - (j + 1)) * qFrobK K m (w (m + 1)))) := by
        rw [hr_split]; ring
      rw [hterm_lhs1, hterm_rhs1, hterm_rhs2, hwm, map_pow] at hcomm
      have hcancel :
          qIntK K m * ((qIntK K m) ^ (r - (j + 1)) * qFrobK K m (w (m + 1))) +
            q₀ * (qFrobK K m (qIntK K (m + 1))) ^ r =
          (qIntK K (m + 1)) ^ (r - j) * (qFrobK K m (qIntK K (m + 1))) ^ j * qFrobK K (m + 1) q₀ +
            qIntK K m * ((qIntK K m) ^ (r - (j + 1)) * w (m + 1) * Um ^ r) :=
        mul_left_cancel₀ (pow_ne_zero j hqm_ne) (by linear_combination hcomm)
      have hdvd_diff : qIntK K m ∣
          (q₀ * (qFrobK K m (qIntK K (m + 1))) ^ r -
            (qIntK K (m + 1)) ^ (r - j) * (qFrobK K m (qIntK K (m + 1))) ^ j * qFrobK K (m + 1) q₀) :=
        ⟨(qIntK K m) ^ (r - (j + 1)) * w (m + 1) * Um ^ r -
            (qIntK K m) ^ (r - (j + 1)) * qFrobK K m (w (m + 1)), by linear_combination hcancel⟩
      set A := qFrobK K m (qIntK K (m + 1))
      set B := qIntK K (m + 1)
      set cm : K[X] := C (((m + 1 : ℕ) : K))
      have hdA_r : qIntK K m ∣ (A ^ r - cm ^ r) := dvd_pow_sub_pow_of_dvd_sub hmod_frob_m r
      have hdA_j : qIntK K m ∣ (A ^ j - cm ^ j) := dvd_pow_sub_pow_of_dvd_sub hmod_frob_m j
      have hdB : qIntK K m ∣ (B ^ (r - j) - 1) := by simpa using dvd_pow_sub_pow_of_dvd_sub hmod_succ (r - j)
      have hdq₀ : qIntK K m ∣ (qFrobK K (m + 1) q₀ - q₀) := hmod_frob_succ q₀
      have hlin_id :
          (cm ^ r - cm ^ j) * q₀ =
          (q₀ * A ^ r - B ^ (r - j) * A ^ j * qFrobK K (m + 1) q₀) -
            q₀ * (A ^ r - cm ^ r) +
            (B ^ (r - j) - 1) * A ^ j * qFrobK K (m + 1) q₀ +
            (A ^ j - cm ^ j) * qFrobK K (m + 1) q₀ +
            cm ^ j * (qFrobK K (m + 1) q₀ - q₀) := by ring
      have hdvd_scalar_q₀ : qIntK K m ∣ (cm ^ r - cm ^ j) * q₀ := by
        rw [hlin_id]
        exact dvd_add (dvd_add (dvd_add (dvd_sub hdvd_diff (dvd_mul_of_dvd_right hdA_r q₀))
          (dvd_mul_of_dvd_left (dvd_mul_of_dvd_left hdB _) _)) (dvd_mul_of_dvd_left hdA_j _))
          (dvd_mul_of_dvd_right hdq₀ _)
      have hscalar_eq : cm ^ r - cm ^ j = C ((((m + 1 : ℕ) : K) ^ r - ((m + 1 : ℕ) : K) ^ j)) := by
        dsimp only [cm]; rw [map_sub, map_pow, map_pow]
      rw [hscalar_eq] at hdvd_scalar_q₀
      have hsc_ne : (((m + 1 : ℕ) : K) ^ r - ((m + 1 : ℕ) : K) ^ j) ≠ 0 := by
        apply sub_ne_zero.mpr
        have hlt_nat : (m + 1) ^ j < (m + 1) ^ r := Nat.pow_lt_pow_right (by omega) (by omega)
        intro heq
        exact (ne_of_gt hlt_nat) (Nat.cast_injective
          (by simpa using heq : ((((m + 1) ^ r : ℕ) : K)) = ((((m + 1) ^ j : ℕ) : K))))
      rcases hdvd_scalar_q₀ with ⟨W, hW⟩
      have hq₀_dvd : qIntK K m ∣ q₀ := by
        refine ⟨C ((((m + 1 : ℕ) : K) ^ r - ((m + 1 : ℕ) : K) ^ j)⁻¹) * W, ?_⟩
        have hmul := congr_arg
          (fun p : K[X] => C ((((m + 1 : ℕ) : K) ^ r - ((m + 1 : ℕ) : K) ^ j)⁻¹) * p) hW
        have hC1 : C ((((m + 1 : ℕ) : K) ^ r - ((m + 1 : ℕ) : K) ^ j)⁻¹) *
            (C (((m + 1 : ℕ) : K) ^ r - ((m + 1 : ℕ) : K) ^ j) * q₀) = q₀ := by
          rw [← mul_assoc, ← map_mul, inv_mul_cancel₀ hsc_ne, map_one, one_mul]
        rw [hC1] at hmul; rw [hmul]; ring
      rcases hq₀_dvd with ⟨q₁, rfl⟩
      exact ⟨q₁, by rw [hwm, pow_succ]; ring⟩
  exact hind r le_rfl

/-- **Universal All-Tate-Weights (`r ∈ ℕ`) Motivic `H¹` Classification:**
over any characteristic-0 field `K` and every Tate weight `r ≥ 0`, every polynomial 1-cocycle
decomposes as `u m = C (v m) * (X^m - 1)^r + (g * [m]_q^r - φ_m(g))`. -/
theorem habiro_H1_all_weights_complete_classification {K : Type*} [Field K] [CharZero K]
    (r : ℕ) (u : ℕ → K[X]) (hu1 : u 1 = 0)
    (humul : ∀ m n : ℕ, 1 ≤ m → 1 ≤ n →
      u (m * n) = Polynomial.eval₂RingHom Polynomial.C ((X : K[X]) ^ m) (u n) +
        u m * Polynomial.eval₂RingHom Polynomial.C ((X : K[X]) ^ m)
          ((∑ k ∈ Finset.range n, (X : K[X]) ^ k) ^ r)) :
    ∃ (v : ℕ → K) (g : K[X]),
      v 1 = 0 ∧
      (∀ m n : ℕ, 1 ≤ m → 1 ≤ n → v (m * n) = v m + v n) ∧
      (∀ m : ℕ, 1 ≤ m →
        u m = Polynomial.C (v m) * ((X : K[X]) ^ m - 1) ^ r +
          (g * (∑ k ∈ Finset.range m, (X : K[X]) ^ k) ^ r -
            Polynomial.eval₂RingHom Polynomial.C ((X : K[X]) ^ m) g)) := by
  have humul' : ∀ m n : ℕ, 1 ≤ m → 1 ≤ n →
      u (m * n) = (qIntK K m) ^ (r - r) * qFrobK K m (u n) +
        u m * qFrobK K m ((qIntK K n) ^ r) := fun m n hm hn => by
    rw [Nat.sub_self, pow_zero, one_mul]; exact humul m n hm hn
  obtain ⟨g₀, w_r, hwr1, hwrmul, hwr_eq⟩ := biweight_descent_to_equal_weight r r le_rfl u hu1 humul'
  have hdvd : ∀ m : ℕ, 1 ≤ m → (qIntK K m) ^ r ∣ w_r m :=
    fun m hm => equal_weight_cocycle_dvd_qIntK_pow r w_r hwrmul m hm
  let z : ℕ → K[X] := fun m => if hm : 1 ≤ m then (hdvd m hm).choose else 0
  have hz_spec : ∀ m : ℕ, 1 ≤ m → w_r m = (qIntK K m) ^ r * z m := fun m hm => by
    dsimp only [z]; rw [dif_pos hm]; exact (hdvd m hm).choose_spec
  have hq1_ne : ((qIntK K 1) ^ r) ≠ 0 := by
    have hq1 : qIntK K 1 = 1 := by simp [qIntK]
    rw [hq1, one_pow]; exact one_ne_zero
  have hz1 : z 1 = 0 := mul_left_cancel₀ hq1_ne (by rw [← hz_spec 1 le_rfl, hwr1, mul_zero])
  have hzmul : ∀ m n : ℕ, 1 ≤ m → 1 ≤ n → z (m * n) = qFrobK K m (z n) + z m := by
    intro m n hm hn
    have hmn_pos : 1 ≤ m * n := Nat.mul_pos hm hn
    have hqmn_ne : ((qIntK K (m * n)) ^ r) ≠ 0 := by
      apply pow_ne_zero r; intro h0; have hev := congr_arg (Polynomial.eval 1) h0
      simp only [qIntK_eval_one, Polynomial.eval_zero] at hev
      exact Nat.cast_ne_zero.mpr (by omega) hev
    apply mul_left_cancel₀ hqmn_ne
    have hstep := hwrmul m n hm hn
    rw [hz_spec (m * n) hmn_pos, hz_spec n hn, hz_spec m hm, map_mul, map_pow] at hstep
    have hqmn_pow : (qIntK K (m * n)) ^ r = (qIntK K m) ^ r * (qFrobK K m (qIntK K n)) ^ r := by
      rw [← qIntK_mul_qFrobK m n, mul_pow]
    rw [hstep, hqmn_pow]; ring
  obtain ⟨v, h, hv1, hvmul, hz_eq⟩ := habiro_H1_weight_zero_complete_classification z hz1 hzmul
  refine ⟨v, g₀ + ((X : K[X]) - 1) ^ r * h, hv1, hvmul, fun m hm => ?_⟩
  have hu_step := hwr_eq m hm; simp only [Nat.sub_self, pow_zero, one_mul] at hu_step
  change u m = C (v m) * ((X : K[X]) ^ m - 1) ^ r +
    ((g₀ + (X - 1) ^ r * h) * (qIntK K m) ^ r - qFrobK K m (g₀ + (X - 1) ^ r * h))
  have hXm_pow : ((X : K[X]) - 1) ^ r * (qIntK K m) ^ r = ((X : K[X]) ^ m - 1) ^ r := by
    rw [← mul_pow, X_sub_one_mul_qIntK]
  have hfrob_Xh : qFrobK K m (((X : K[X]) - 1) ^ r * h) =
      ((X : K[X]) ^ m - 1) ^ r * qFrobK K m h := by simp [map_mul, map_pow, map_sub]
  have hwr_expand : ((X : K[X]) - 1) ^ r * w_r m =
      C (v m) * ((X : K[X]) ^ m - 1) ^ r +
        (((X : K[X]) - 1) ^ r * h * (qIntK K m) ^ r - qFrobK K m (((X : K[X]) - 1) ^ r * h)) := by
    rw [hz_spec m hm, hz_eq m hm]
    change ((X : K[X]) - 1) ^ r * ((qIntK K m) ^ r * (C (v m) + (h - qFrobK K m h))) = _
    rw [hfrob_Xh]
    calc ((X : K[X]) - 1) ^ r * ((qIntK K m) ^ r * (C (v m) + (h - qFrobK K m h)))
        = (((X : K[X]) - 1) ^ r * (qIntK K m) ^ r) * (C (v m) - qFrobK K m h) +
            ((X : K[X]) - 1) ^ r * h * (qIntK K m) ^ r := by ring
      _ = ((X : K[X]) ^ m - 1) ^ r * (C (v m) - qFrobK K m h) +
            ((X : K[X]) - 1) ^ r * h * (qIntK K m) ^ r := by rw [hXm_pow]
      _ = C (v m) * ((X : K[X]) ^ m - 1) ^ r +
            (((X : K[X]) - 1) ^ r * h * (qIntK K m) ^ r -
              ((X : K[X]) ^ m - 1) ^ r * qFrobK K m h) := by ring
  rw [map_add]; linear_combination hu_step + hwr_expand

/-- All-weights non-splitting theorem: `C c * (X^m - 1)^r` is never a weight-`r` coboundary
for `m ≥ 2` and `c ≠ 0`. -/
theorem habiro_kummer_all_weights_not_split {K : Type*} [Field K] [CharZero K]
    (r m : ℕ) (hm : 2 ≤ m) (c : K) (hc : c ≠ 0) :
    ¬ ∃ g : K[X],
      Polynomial.C c * ((X : K[X]) ^ m - 1) ^ r =
        g * (∑ k ∈ Finset.range m, (X : K[X]) ^ k) ^ r -
          Polynomial.eval₂RingHom Polynomial.C ((X : K[X]) ^ m) g := by
  change ¬ ∃ g : K[X], C c * ((X : K[X]) ^ m - 1) ^ r = g * (qIntK K m) ^ r - qFrobK K m g
  induction r with
  | zero =>
    rintro ⟨g, hg⟩
    have hev := congr_arg (Polynomial.eval 1) hg
    simp only [pow_zero, mul_one, Polynomial.eval_C, Polynomial.eval_sub, qFrobK_eval_one, sub_self] at hev
    exact hc hev
  | succ r ih =>
    rintro ⟨g, hg⟩
    have hev := congr_arg (Polynomial.eval 1) hg
    simp only [Polynomial.eval_mul, Polynomial.eval_C, Polynomial.eval_pow, Polynomial.eval_sub,
      Polynomial.eval_X, Polynomial.eval_one, one_pow, sub_self,
      zero_pow (Nat.succ_ne_zero r), mul_zero, qIntK_eval_one, qFrobK_eval_one] at hev
    have hm_pow_ne : ((m : K) ^ (r + 1) - 1) ≠ 0 := by
      apply sub_ne_zero.mpr
      have hlt : (1 : ℕ) < m ^ (r + 1) := by
        have : 2 ^ 1 ≤ m ^ (r + 1) :=
          le_trans (Nat.pow_le_pow_left hm 1) (Nat.pow_le_pow_right (by omega) (by omega)); omega
      intro h1
      exact (ne_of_gt hlt) (Nat.cast_injective (by simpa using h1 : (((m ^ (r + 1) : ℕ) : K)) = (((1 : ℕ) : K))))
    have hroot : Polynomial.IsRoot g 1 := by
      change g.eval 1 = 0
      exact (mul_eq_zero.mp (by linear_combination -hev : g.eval 1 * ((m : K) ^ (r + 1) - 1) = 0)).resolve_right hm_pow_ne
    obtain ⟨g₁, rfl⟩ : ((X : K[X]) - 1) ∣ g := by simpa using Polynomial.dvd_iff_isRoot.mpr hroot
    have hXm_ne : ((X : K[X]) ^ m - 1) ≠ 0 := by
      intro h0; have := congr_arg (fun p : K[X] => p.eval 0) h0
      rw [Polynomial.eval_sub, Polynomial.eval_pow, Polynomial.eval_X, Polynomial.eval_one,
          zero_pow (by omega)] at this; simp at this
    apply ih; refine ⟨g₁, mul_left_cancel₀ hXm_ne ?_⟩
    have hlhs : ((X : K[X]) ^ m - 1) * (C c * ((X : K[X]) ^ m - 1) ^ r) =
        C c * ((X : K[X]) ^ m - 1) ^ (r + 1) := by rw [pow_succ']; ring
    have hrhs : ((X : K[X]) ^ m - 1) * (g₁ * (qIntK K m) ^ r - qFrobK K m g₁) =
        ((X - 1) * g₁) * (qIntK K m) ^ (r + 1) - qFrobK K m ((X - 1) * g₁) := by
      rw [map_mul, map_sub, map_one, qFrobK_X, pow_succ']
      calc ((X : K[X]) ^ m - 1) * (g₁ * (qIntK K m) ^ r - qFrobK K m g₁)
          = ((X : K[X]) ^ m - 1) * (g₁ * (qIntK K m) ^ r) -
              ((X : K[X]) ^ m - 1) * qFrobK K m g₁ := by ring
        _ = (((X : K[X]) - 1) * qIntK K m) * (g₁ * (qIntK K m) ^ r) -
              ((X : K[X]) ^ m - 1) * qFrobK K m g₁ := by rw [X_sub_one_mul_qIntK]
        _ = (X - 1) * g₁ * (qIntK K m * (qIntK K m) ^ r) -
              (X ^ m - 1) * qFrobK K m g₁ := by ring
    rw [hlhs, hg, hrhs]

/-- **All-Weights Polynomial Unramified Vanishing (`(q; q)_n`-Completion Necessity):**
any weight-`r` polynomial 1-cocycle that splits locally at every prime `p` splits globally. -/
theorem habiro_H1_all_weights_unramified_vanishing {K : Type*} [Field K] [CharZero K]
    (r : ℕ) (u : ℕ → K[X]) (hu1 : u 1 = 0)
    (humul : ∀ m n : ℕ, 1 ≤ m → 1 ≤ n →
      u (m * n) = Polynomial.eval₂RingHom Polynomial.C ((X : K[X]) ^ m) (u n) +
        u m * Polynomial.eval₂RingHom Polynomial.C ((X : K[X]) ^ m)
          ((∑ k ∈ Finset.range n, (X : K[X]) ^ k) ^ r))
    (hlocal : ∀ p : ℕ, p.Prime →
      ∃ gp : K[X],
        u p = gp * (∑ k ∈ Finset.range p, (X : K[X]) ^ k) ^ r -
          Polynomial.eval₂RingHom Polynomial.C ((X : K[X]) ^ p) gp) :
    ∃ g : K[X], ∀ m : ℕ, 1 ≤ m →
      u m = g * (∑ k ∈ Finset.range m, (X : K[X]) ^ k) ^ r -
        Polynomial.eval₂RingHom Polynomial.C ((X : K[X]) ^ m) g := by
  obtain ⟨v, g, hv1, hvmul, hu_eq⟩ := habiro_H1_all_weights_complete_classification r u hu1 humul
  have hv_prime : ∀ p : ℕ, p.Prime → v p = 0 := by
    intro p hp; by_contra hvp
    obtain ⟨gp, hgp⟩ := hlocal p hp
    have heq_p := hu_eq p hp.one_le; rw [hgp] at heq_p
    apply habiro_kummer_all_weights_not_split r p hp.two_le (v p) hvp
    refine ⟨gp - g, ?_⟩
    change C (v p) * ((X : K[X]) ^ p - 1) ^ r = (gp - g) * (qIntK K p) ^ r - qFrobK K p (gp - g)
    change gp * (qIntK K p) ^ r - qFrobK K p gp =
      C (v p) * ((X : K[X]) ^ p - 1) ^ r + (g * (qIntK K p) ^ r - qFrobK K p g) at heq_p
    rw [map_sub]; linear_combination -heq_p
  have hv_zero : ∀ m : ℕ, 1 ≤ m → v m = 0 := by
    intro m
    induction m using Nat.strong_induction_on with
    | h m ih =>
      intro hm
      by_cases hm1 : m = 1
      · subst hm1; exact hv1
      · obtain ⟨p, hp, k, rfl⟩ := Nat.exists_prime_and_dvd (by omega : m ≠ 1)
        have hk_pos : 1 ≤ k := by
          by_contra hk0
          have : k = 0 := by omega
          subst this; simp at hm
        have hk_lt : k < p * k := by have := hp.two_le; nlinarith
        rw [hvmul p k hp.one_le hk_pos, hv_prime p hp, ih k hk_lt hk_pos, add_zero]
  refine ⟨g, fun m hm => ?_⟩
  rw [hu_eq m hm, hv_zero m hm, map_zero, zero_mul, zero_add]

end AllWeightsMotivicClassification

section FormalDiscPicardParshinBridge

/-- Conditional `IsDisc` `{|U| < 1/8}` Bergman contraction → Picard–Parshin slope-1 bridge. -/
theorem isdisc_bergman_picardParshin_slope_one_bridge
    (Lc lrad C B0 K2 logNu nq2 theta0 : ℝ)
    (hnq2 : 0 < nq2)
    (hjet : 1 ≤ Real.exp (2 * logNu) * theta0)
    (hbergman : theta0 ≤ (64 / Real.pi) * nq2)
    (hslope2 : -Real.log nq2 = Lc - K2)
    (hnu : 2 * logNu ≤ C * lrad + B0) :
    Lc ≤ C * lrad + B0 + K2 + 4 := by
  have hpi_gt3 : (3 : ℝ) < Real.pi := Real.pi_gt_three
  have hpi_pos : 0 < Real.pi := by linarith
  have h64_pi_pos : 0 < (64 : ℝ) / Real.pi := div_pos (by norm_num) hpi_pos
  have h64_lt_exp4 : (64 : ℝ) / Real.pi < Real.exp 4 := by
    have hdiv_lt : (64 : ℝ) / Real.pi < 64 / 3 :=
      div_lt_div_of_pos_left (by norm_num) (by norm_num) hpi_gt3
    have hexp_half : (3 / 2 : ℝ) ≤ Real.exp (1 / 2) := by linarith [Real.add_one_le_exp (1 / 2 : ℝ)]
    have hpow8 : ((3 / 2 : ℝ)) ^ 8 ≤ (Real.exp (1 / 2)) ^ 8 :=
      pow_le_pow_left₀ (by norm_num) hexp_half 8
    have hexp4 : (Real.exp (1 / 2)) ^ 8 = Real.exp 4 := by rw [← Real.exp_nat_mul]; norm_num
    rw [hexp4] at hpow8
    have hnum : (64 : ℝ) / 3 < (3 / 2 : ℝ) ^ 8 := by norm_num
    linarith
  have hlog_64_pi : Real.log ((64 : ℝ) / Real.pi) ≤ 4 := by
    have h := Real.log_le_log h64_pi_pos (le_of_lt h64_lt_exp4)
    rwa [Real.log_exp] at h
  let B : ℝ := Real.exp (2 * logNu) * (64 / Real.pi)
  have hB_pos : 0 < B := mul_pos (Real.exp_pos _) h64_pi_pos
  have hnorm : Real.exp (2 * logNu) * theta0 ≤ B * nq2 := by
    dsimp only [B]
    calc Real.exp (2 * logNu) * theta0
        ≤ Real.exp (2 * logNu) * ((64 / Real.pi) * nq2) :=
          mul_le_mul_of_nonneg_left hbergman (le_of_lt (Real.exp_pos _))
      _ = Real.exp (2 * logNu) * (64 / Real.pi) * nq2 := by ring
  have hlogB : Real.log B ≤ C * lrad + B0 + 4 := by
    dsimp only [B]
    rw [Real.log_mul (ne_of_gt (Real.exp_pos _)) (ne_of_gt h64_pi_pos), Real.log_exp]; linarith
  have hmin := teichmuller_dual_functional_bounds_min_slope nq2 (Real.exp (2 * logNu) * theta0) B
    hnq2 hjet hB_pos hnorm
  linarith

end FormalDiscPicardParshinBridge

/-! ## Part IV — Bivariate Curve-Fibered Habiro Shtukas & 3-Fiber Unification with Carry Cocycles -/

section BivariateCurveFiberedShtuka

/-- Witt/Borger additive carry 2-cocycle `C_p(a, b) = ((a + b)^p - a^p - b^p) / p` on `ℤ`. -/
def carryCocycle (p : ℕ) (a b : ℤ) : ℤ := ((a + b) ^ p - a ^ p - b ^ p) / (p : ℤ)

private theorem prime_dvd_sub_pow (p : ℕ) (hp : p.Prime) (n : ℤ) : (p : ℤ) ∣ n - n ^ p := by
  haveI : Fact p.Prime := ⟨hp⟩
  rw [← ZMod.intCast_zmod_eq_zero_iff_dvd]; push_cast; rw [ZMod.pow_card, sub_self]

theorem mul_carryCocycle (p : ℕ) (hp : p.Prime) (a b : ℤ) :
    (p : ℤ) * carryCocycle p a b = (a + b) ^ p - a ^ p - b ^ p := by
  refine Int.mul_ediv_cancel' ?_
  have h1 := prime_dvd_sub_pow p hp a
  have h2 := prime_dvd_sub_pow p hp b
  have h3 := prime_dvd_sub_pow p hp (a + b)
  rw [show (a + b) ^ p - a ^ p - b ^ p = (a - a ^ p) + (b - b ^ p) - ((a + b) - (a + b) ^ p) by ring]
  exact dvd_sub (dvd_add h1 h2) h3

/-- The bivariate polynomial ring `ℤ[t][q]`: outer variable `X` is `q`, inner `C X` is `t`. -/
abbrev BivPoly := Polynomial (Polynomial ℤ)

/-- Diagonal Frobenius endomorphism `Φ_m : ℤ[t][q] →+* ℤ[t][q]` sending `(t, q) ↦ (t^m, q^m)`. -/
noncomputable def bivFrob (m : ℕ) : BivPoly →+* BivPoly :=
  Polynomial.eval₂RingHom (Polynomial.C.comp (qFrob m)) ((X : BivPoly) ^ m)

@[simp]
theorem bivFrob_C (m : ℕ) (p : ℤ[X]) : bivFrob m (C p) = C (qFrob m p) := by simp [bivFrob]

@[simp]
theorem bivFrob_X (m : ℕ) : bivFrob m (X : BivPoly) = (X : BivPoly) ^ m := by simp [bivFrob]

@[simp]
theorem bivFrob_X_pow (m k : ℕ) : bivFrob m ((X : BivPoly) ^ k) = (X : BivPoly) ^ (m * k) := by
  rw [map_pow, bivFrob_X, ← pow_mul]

/-- Exact bivariate commuting Frobenius monoid law: `Φ_m (Φ_n f) = Φ_{m * n} f`. -/
theorem bivFrob_comp (m n : ℕ) (f : BivPoly) :
    bivFrob m (bivFrob n f) = bivFrob (m * n) f := by
  change ((bivFrob m).comp (bivFrob n)) f = bivFrob (m * n) f
  congr 1; apply Polynomial.ringHom_ext'
  · apply Polynomial.ringHom_ext'
    · ext; simp
    · simp [← pow_mul]
  · simp [pow_mul]

/-- Homogenized bivariate `q`-integer `[m]_{t, q} = ∑ j < m, t^j * q^(m - 1 - j) ∈ ℤ[t][q]`. -/
noncomputable def qIntBiv (m : ℕ) : BivPoly :=
  ∑ j ∈ Finset.range m, C ((X : ℤ[X]) ^ j) * (X : BivPoly) ^ (m - 1 - j)

theorem t_sub_q_mul_qIntBiv (m : ℕ) :
    (C (X : ℤ[X]) - (X : BivPoly)) * qIntBiv m = C ((X : ℤ[X]) ^ m) - (X : BivPoly) ^ m := by
  have hgeom := Commute.mul_geom_sum₂ (Commute.all (C (X : ℤ[X]) : BivPoly) (X : BivPoly)) m
  have hsum : (∑ i ∈ Finset.range m, (C (X : ℤ[X]) : BivPoly) ^ i * (X : BivPoly) ^ (m - 1 - i)) =
      qIntBiv m := by
    unfold qIntBiv; exact Finset.sum_congr rfl fun _ _ => by rw [map_pow]
  rw [hsum, ← map_pow] at hgeom; exact hgeom

theorem qIntBiv_mul_bivFrob (m n : ℕ) :
    qIntBiv m * bivFrob m (qIntBiv n) = qIntBiv (m * n) := by
  have hne : (C (X : ℤ[X]) - (X : BivPoly)) ≠ 0 := by
    intro h; have h0 := congr_arg (fun f : BivPoly => f.eval 0) h
    simp only [Polynomial.eval_sub, Polynomial.eval_C, Polynomial.eval_X, sub_zero,
      Polynomial.eval_zero] at h0
    have h1 := congr_arg (fun p : ℤ[X] => p.eval 1) h0; simp at h1
  apply mul_left_cancel₀ hne
  calc (C (X : ℤ[X]) - (X : BivPoly)) * (qIntBiv m * bivFrob m (qIntBiv n))
      = ((C (X : ℤ[X]) - (X : BivPoly)) * qIntBiv m) * bivFrob m (qIntBiv n) := by ring
    _ = (C ((X : ℤ[X]) ^ m) - (X : BivPoly) ^ m) * bivFrob m (qIntBiv n) := by rw [t_sub_q_mul_qIntBiv]
    _ = bivFrob m ((C (X : ℤ[X]) - (X : BivPoly)) * qIntBiv n) := by simp [map_mul, map_sub]
    _ = bivFrob m (C ((X : ℤ[X]) ^ n) - (X : BivPoly) ^ n) := by rw [t_sub_q_mul_qIntBiv]
    _ = C ((X : ℤ[X]) ^ (m * n)) - (X : BivPoly) ^ (m * n) := by simp [map_sub, ← pow_mul]
    _ = (C (X : ℤ[X]) - (X : BivPoly)) * qIntBiv (m * n) := (t_sub_q_mul_qIntBiv (m * n)).symm

/-- Base fiber `t = 1` recovers the univariate Habiro `q`-integer `[m]_q`. -/
theorem qIntBiv_eval_t_one (m : ℕ) :
    Polynomial.map (Polynomial.evalRingHom (1 : ℤ)) (qIntBiv m) = qInt m := by
  unfold qIntBiv qInt; rw [Polynomial.map_sum]
  have hterm : ∀ j ∈ Finset.range m,
      Polynomial.map (Polynomial.evalRingHom (1 : ℤ))
        (C ((X : ℤ[X]) ^ j) * (X : BivPoly) ^ (m - 1 - j)) = (X : ℤ[X]) ^ (m - 1 - j) := by
    intro j _; simp
  rw [Finset.sum_congr rfl hterm]
  exact Finset.sum_range_reflect (fun k => (X : ℤ[X]) ^ k) m

/-- Diagonal fiber `t = q` recovers `m * q^{m - 1}`. -/
theorem qIntBiv_eval_diag (m : ℕ) :
    Polynomial.eval₂ (RingHom.id ℤ[X]) (X : ℤ[X]) (qIntBiv m) =
      C (m : ℤ) * (X : ℤ[X]) ^ (m - 1) := by
  unfold qIntBiv; rw [Polynomial.eval₂_finsetSum]
  have hterm : ∀ j ∈ Finset.range m,
      Polynomial.eval₂ (RingHom.id ℤ[X]) (X : ℤ[X])
        (C ((X : ℤ[X]) ^ j) * (X : BivPoly) ^ (m - 1 - j)) = (X : ℤ[X]) ^ (m - 1) := by
    intro j hj; have hjm : j < m := Finset.mem_range.mp hj
    simp only [Polynomial.eval₂_mul, Polynomial.eval₂_C, Polynomial.eval₂_X_pow, RingHom.id_apply, ← pow_add]
    congr 1; omega
  rw [Finset.sum_congr rfl hterm, Finset.sum_const, Finset.card_range, nsmul_eq_mul, Polynomial.C_eq_natCast]

/-- Arithmetic `abc` fiber `(t, q) = (a, -b)` recovers the Witt/Borger carry 2-cocycle. -/
theorem qIntBiv_unifies_borger_carry (p : ℕ) (hp : p.Prime) (hodd : p ≠ 2) (a b : ℤ) :
    (a + b) * Polynomial.eval₂ (Polynomial.evalRingHom a) (-b) (qIntBiv p) =
      (a + b) ^ p - (p : ℤ) * carryCocycle p a b := by
  have hneg : (-b) ^ p = -(b ^ p) := (hp.odd_of_ne_two hodd).neg_pow b
  have hspec := congr_arg (Polynomial.eval₂ (Polynomial.evalRingHom a) (-b)) (t_sub_q_mul_qIntBiv p)
  simp only [Polynomial.eval₂_mul, Polynomial.eval₂_sub, Polynomial.eval₂_C, Polynomial.eval₂_X,
    Polynomial.eval₂_X_pow, Polynomial.coe_evalRingHom, Polynomial.eval_X, Polynomial.eval_pow,
    sub_neg_eq_add, hneg] at hspec
  linarith [mul_carryCocycle p hp a b]

/-- Second `abc` fiber `(t, q) = (a + b, a)` recovers the Witt/Borger carry 2-cocycle for all primes. -/
theorem qIntBiv_unifies_borger_carry_diff (p : ℕ) (hp : p.Prime) (a b : ℤ) :
    b * Polynomial.eval₂ (Polynomial.evalRingHom (a + b)) a (qIntBiv p) =
      b ^ p + (p : ℤ) * carryCocycle p a b := by
  have hspec := congr_arg (Polynomial.eval₂ (Polynomial.evalRingHom (a + b)) a) (t_sub_q_mul_qIntBiv p)
  simp only [Polynomial.eval₂_mul, Polynomial.eval₂_sub, Polynomial.eval₂_C, Polynomial.eval₂_X,
    Polynomial.eval₂_X_pow, Polynomial.coe_evalRingHom, Polynomial.eval_X, Polynomial.eval_pow,
    add_sub_cancel_left] at hspec
  linarith [mul_carryCocycle p hp a b]

/-- Exact unit-torus `L²(T²)` Parseval energy of `[m]_{t, q}` equals `m`. -/
theorem qIntBiv_torus_l2_sq (m : ℕ) :
    (qIntBiv m).support.sum (fun k =>
      ((qIntBiv m).coeff k).support.sum (fun j => (((qIntBiv m).coeff k).coeff j) ^ 2)) = (m : ℤ) := by
  have hcoeff : ∀ k : ℕ, (qIntBiv m).coeff k = if k < m then (X : ℤ[X]) ^ (m - 1 - k) else 0 := by
    intro k; unfold qIntBiv; rw [Polynomial.finsetSum_coeff]
    simp_rw [Polynomial.coeff_C_mul, Polynomial.coeff_X_pow]
    by_cases hkm : k < m
    · rw [if_pos hkm, Finset.sum_eq_single (m - 1 - k)]
      · simp [show m - 1 - (m - 1 - k) = k by omega]
      · intro j hj hne; have hjm : j < m := Finset.mem_range.mp hj; simp [show k ≠ m - 1 - j by omega]
      · intro hnot; exact absurd (Finset.mem_range.mpr (by omega)) hnot
    · rw [if_neg hkm]
      refine Finset.sum_eq_zero fun j hj => ?_
      have hjm : j < m := Finset.mem_range.mp hj; simp [show k ≠ m - 1 - j by omega]
  have hsupp : (qIntBiv m).support = Finset.range m := by
    ext k; simp only [Polynomial.mem_support_iff, hcoeff k, Finset.mem_range]
    by_cases hkm : k < m
    · rw [if_pos hkm]; exact ⟨fun _ => hkm, fun _ => pow_ne_zero _ (Polynomial.X_ne_zero (R := ℤ))⟩
    · simp [hkm]
  rw [hsupp]
  have hterm : ∀ k ∈ Finset.range m,
      ((qIntBiv m).coeff k).support.sum (fun j => (((qIntBiv m).coeff k).coeff j) ^ 2) = 1 := by
    intro k hk; have hkm : k < m := Finset.mem_range.mp hk
    rw [hcoeff k, if_pos hkm]
    have hsupp_mono : ((X : ℤ[X]) ^ (m - 1 - k)).support = {m - 1 - k} := by
      ext j; simp only [Polynomial.mem_support_iff, Polynomial.coeff_X_pow, Finset.mem_singleton]
      by_cases hjk : j = m - 1 - k <;> simp [hjk]
    rw [hsupp_mono, Finset.sum_singleton, Polynomial.coeff_X_pow_self]; norm_num
  rw [Finset.sum_congr rfl hterm, Finset.sum_const, Finset.card_range, nsmul_eq_mul, mul_one]

/-- Concrete rank-`r` curve-fibered Habiro absolute shtuka over `ℤ[t][q]`. -/
structure CurveFiberedHabiroShtuka (r : ℕ) where
  frobMat : ℕ → Matrix (Fin r) (Fin r) BivPoly
  frobMat_one : frobMat 1 = 1
  frobMat_mul : ∀ p l : ℕ, 1 ≤ p → 1 ≤ l →
    frobMat p * (frobMat l).map (bivFrob p) = frobMat (p * l)

noncomputable def embedQ : ℤ[X] →+* BivPoly := Polynomial.mapRingHom Polynomial.C

theorem bivFrob_embedQ (m : ℕ) (f : ℤ[X]) : bivFrob m (embedQ f) = embedQ (qFrob m f) := by
  change ((bivFrob m).comp embedQ) f = (embedQ.comp (qFrob m)) f
  congr 1; apply Polynomial.ringHom_ext'
  · ext; simp [embedQ]
  · simp [embedQ]

noncomputable def curveTwistU (k : ℕ) : Matrix (Fin 2) (Fin 2) BivPoly :=
  ![![1, C ((X : ℤ[X]) ^ k)], ![C ((X : ℤ[X]) ^ k), 1 + C ((X : ℤ[X]) ^ (2 * k))]]

noncomputable def curveTwistUInv (k : ℕ) : Matrix (Fin 2) (Fin 2) BivPoly :=
  ![![1 + C ((X : ℤ[X]) ^ (2 * k)), -C ((X : ℤ[X]) ^ k)], ![-C ((X : ℤ[X]) ^ k), 1]]

theorem curveTwistUInv_mul_curveTwistU (k : ℕ) : curveTwistUInv k * curveTwistU k = 1 := by
  apply Matrix.ext; intro i j
  fin_cases i <;> fin_cases j <;>
    simp only [curveTwistUInv, curveTwistU, Matrix.mul_apply, Fin.sum_univ_two,
      Matrix.one_apply, Fin.isValue]
  · change (1 + C ((X : ℤ[X]) ^ (2 * k))) * 1 + (-C ((X : ℤ[X]) ^ k)) * C ((X : ℤ[X]) ^ k) = 1
    have hsq : C ((X : ℤ[X]) ^ k) * C ((X : ℤ[X]) ^ k) = C ((X : ℤ[X]) ^ (2 * k)) := by
      rw [← map_mul, ← pow_add, show k + k = 2 * k by omega]
    linear_combination -hsq
  · change (1 + C ((X : ℤ[X]) ^ (2 * k))) * C ((X : ℤ[X]) ^ k) +
      (-C ((X : ℤ[X]) ^ k)) * (1 + C ((X : ℤ[X]) ^ (2 * k))) = 0; ring
  · change (-C ((X : ℤ[X]) ^ k)) * 1 + 1 * C ((X : ℤ[X]) ^ k) = 0; ring
  · change (-C ((X : ℤ[X]) ^ k)) * C ((X : ℤ[X]) ^ k) + 1 * (1 + C ((X : ℤ[X]) ^ (2 * k))) = 1
    have hsq : C ((X : ℤ[X]) ^ k) * C ((X : ℤ[X]) ^ k) = C ((X : ℤ[X]) ^ (2 * k)) := by
      rw [← map_mul, ← pow_add, show k + k = 2 * k by omega]
    linear_combination -hsq

theorem curveTwistU_det (k : ℕ) : (curveTwistU k).det = 1 := by
  simp only [curveTwistU, Matrix.det_fin_two, Matrix.cons_val_zero, Matrix.cons_val_one]
  have hsq : C ((X : ℤ[X]) ^ k) * C ((X : ℤ[X]) ^ k) = C ((X : ℤ[X]) ^ (2 * k)) := by
    rw [← map_mul, ← pow_add, show k + k = 2 * k by omega]
  linear_combination -hsq

theorem curveTwistUInv_det (k : ℕ) : (curveTwistUInv k).det = 1 := by
  simp only [curveTwistUInv, Matrix.det_fin_two, Matrix.cons_val_zero, Matrix.cons_val_one]
  have hsq : C ((X : ℤ[X]) ^ k) * C ((X : ℤ[X]) ^ k) = C ((X : ℤ[X]) ^ (2 * k)) := by
    rw [← map_mul, ← pow_add, show k + k = 2 * k by omega]
  linear_combination -hsq

theorem curveTwistU_map_bivFrob (p k : ℕ) : (curveTwistU k).map (bivFrob p) = curveTwistU (p * k) := by
  apply Matrix.ext; intro i j; fin_cases i <;> fin_cases j <;>
    simp [curveTwistU, map_add, map_one, bivFrob_C, ← pow_mul, mul_left_comm]

theorem curveTwistUInv_map_bivFrob (p k : ℕ) :
    (curveTwistUInv k).map (bivFrob p) = curveTwistUInv (p * k) := by
  apply Matrix.ext; intro i j; fin_cases i <;> fin_cases j <;>
    simp [curveTwistUInv, map_add, map_neg, map_one, bivFrob_C, ← pow_mul, mul_left_comm]

noncomputable def curveTwistShtuka (S : HabiroAbsoluteShtuka 2) : CurveFiberedHabiroShtuka 2 where
  frobMat p := curveTwistU 1 * (S.frobMat p).map embedQ * curveTwistUInv p
  frobMat_one := by
    have h1 : (1 : Matrix (Fin 2) (Fin 2) ℤ[X]).map embedQ = 1 := by
      apply Matrix.ext; intro i j; by_cases hij : i = j <;> simp [Matrix.one_apply, hij]
    rw [S.frobMat_one, h1, mul_one]
    apply Matrix.ext; intro i j
    fin_cases i <;> fin_cases j <;>
      simp only [curveTwistU, curveTwistUInv, Matrix.mul_apply, Fin.sum_univ_two,
        Matrix.one_apply, Fin.isValue]
    · change 1 * (1 + C ((X : ℤ[X]) ^ (2 * 1))) + C ((X : ℤ[X]) ^ 1) * (-C ((X : ℤ[X]) ^ 1)) = 1
      have hsq : C ((X : ℤ[X]) ^ 1) * C ((X : ℤ[X]) ^ 1) = C ((X : ℤ[X]) ^ (2 * 1)) := by
        rw [← map_mul, ← pow_add]
      linear_combination -hsq
    · change 1 * (-C ((X : ℤ[X]) ^ 1)) + C ((X : ℤ[X]) ^ 1) * 1 = 0; ring
    · change C ((X : ℤ[X]) ^ 1) * (1 + C ((X : ℤ[X]) ^ (2 * 1))) +
        (1 + C ((X : ℤ[X]) ^ (2 * 1))) * (-C ((X : ℤ[X]) ^ 1)) = 0; ring
    · change C ((X : ℤ[X]) ^ 1) * (-C ((X : ℤ[X]) ^ 1)) +
        (1 + C ((X : ℤ[X]) ^ (2 * 1))) * 1 = 1
      have hsq : C ((X : ℤ[X]) ^ 1) * C ((X : ℤ[X]) ^ 1) = C ((X : ℤ[X]) ^ (2 * 1)) := by
        rw [← map_mul, ← pow_add]
      linear_combination -hsq
  frobMat_mul p l hp hl := by
    rw [Matrix.map_mul, Matrix.map_mul, curveTwistU_map_bivFrob, mul_one, curveTwistUInv_map_bivFrob]
    have hmid : ((S.frobMat l).map embedQ).map (bivFrob p) =
        ((S.frobMat l).map (qFrob p)).map embedQ := by
      apply Matrix.ext; intro i j; simp [bivFrob_embedQ]
    rw [hmid]
    calc
      (curveTwistU 1 * (S.frobMat p).map embedQ * curveTwistUInv p) *
          (curveTwistU p * ((S.frobMat l).map (qFrob p)).map embedQ * curveTwistUInv (p * l))
          = curveTwistU 1 * (S.frobMat p).map embedQ * (curveTwistUInv p * curveTwistU p) *
              ((S.frobMat l).map (qFrob p)).map embedQ * curveTwistUInv (p * l) := by
            simp only [Matrix.mul_assoc]
      _ = curveTwistU 1 * ((S.frobMat p).map embedQ * ((S.frobMat l).map (qFrob p)).map embedQ) *
            curveTwistUInv (p * l) := by
            rw [curveTwistUInv_mul_curveTwistU p, mul_one]; simp only [Matrix.mul_assoc]
      _ = curveTwistU 1 * (S.frobMat (p * l)).map embedQ * curveTwistUInv (p * l) := by
            rw [← Matrix.map_mul, S.frobMat_mul p l hp hl]

theorem curveTwistShtuka_det (S : HabiroAbsoluteShtuka 2) (p : ℕ) :
    ((curveTwistShtuka S).frobMat p).det = embedQ (S.frobMat p).det := by
  simp only [curveTwistShtuka, Matrix.det_mul, curveTwistU_det, curveTwistUInv_det, one_mul, mul_one]
  exact (RingHom.map_det embedQ (S.frobMat p)).symm

noncomputable def curveFiberedNonAbelianShtuka : CurveFiberedHabiroShtuka 2 :=
  curveTwistShtuka (habiroPrimeKummerShtuka 2)

noncomputable def evalBiv (t₀ q₀ : ℤ) : BivPoly →+* ℤ :=
  Polynomial.eval₂RingHom (Polynomial.evalRingHom t₀) q₀

theorem evalBiv_embedQ (t₀ q₀ : ℤ) (f : ℤ[X]) : evalBiv t₀ q₀ (embedQ f) = f.eval q₀ := by
  change ((evalBiv t₀ q₀).comp embedQ) f = (Polynomial.evalRingHom q₀) f
  congr 1; apply Polynomial.ringHom_ext'
  · ext; simp [evalBiv, embedQ]
  · simp [evalBiv, embedQ]

/-- Constructive breaking of the point-fibered abelian `q = 1` / CM rigidity wall at `(t, q) = (2, 1)`. -/
theorem curveFiberedNonAbelianShtuka_breaks_commutativity_and_cm_wall :
    let M2 := (curveFiberedNonAbelianShtuka.frobMat 2).map (evalBiv 2 1)
    let M3 := (curveFiberedNonAbelianShtuka.frobMat 3).map (evalBiv 2 1)
    M2 = ![![1, 0], ![-6, 2]] ∧
    M3 = ![![17, -2], ![10, -1]] ∧
    M2 * M3 ≠ M3 * M2 ∧
    (Matrix.trace M2) ^ 2 - 4 * M2.det = 1 ∧
    (Matrix.trace M3) ^ 2 - 4 * M3.det = 244 ∧
    ¬ ∃ k : ℤ, k ^ 2 = 244 := by
  have hM2 : (curveFiberedNonAbelianShtuka.frobMat 2).map (evalBiv 2 1) = ![![1, 0], ![-6, 2]] := by
    simp only [curveFiberedNonAbelianShtuka, curveTwistShtuka, Matrix.map_mul]
    have hU1 : (curveTwistU 1).map (evalBiv 2 1) = ![![1, 2], ![2, 5]] := by
      apply Matrix.ext; intro i j; fin_cases i <;> fin_cases j <;> simp [curveTwistU, evalBiv]
    have hU2 : (curveTwistUInv 2).map (evalBiv 2 1) = ![![17, -4], ![-4, 1]] := by
      apply Matrix.ext; intro i j; fin_cases i <;> fin_cases j <;> simp [curveTwistUInv, evalBiv]
    have hS2 : (((habiroPrimeKummerShtuka 2).frobMat 2).map embedQ).map (evalBiv 2 1) =
        ![![1, 0], ![0, 2]] := by
      apply Matrix.ext; intro i j; fin_cases i <;> fin_cases j <;>
        simp [habiroPrimeKummerShtuka, habiroKummerShtuka, evalBiv_embedQ, qInt_eval_one]
    rw [hU1, hU2, hS2]; decide
  have hM3 : (curveFiberedNonAbelianShtuka.frobMat 3).map (evalBiv 2 1) = ![![17, -2], ![10, -1]] := by
    simp only [curveFiberedNonAbelianShtuka, curveTwistShtuka, Matrix.map_mul]
    have hU1 : (curveTwistU 1).map (evalBiv 2 1) = ![![1, 2], ![2, 5]] := by
      apply Matrix.ext; intro i j; fin_cases i <;> fin_cases j <;> simp [curveTwistU, evalBiv]
    have hU3 : (curveTwistUInv 3).map (evalBiv 2 1) = ![![65, -8], ![-8, 1]] := by
      apply Matrix.ext; intro i j; fin_cases i <;> fin_cases j <;> simp [curveTwistUInv, evalBiv]
    have hS3 : (((habiroPrimeKummerShtuka 2).frobMat 3).map embedQ).map (evalBiv 2 1) =
        ![![1, 0], ![0, 3]] := by
      apply Matrix.ext; intro i j; fin_cases i <;> fin_cases j <;>
        simp [habiroPrimeKummerShtuka, habiroKummerShtuka, evalBiv_embedQ, qInt_eval_one]
    rw [hU1, hU3, hS3]; decide
  refine ⟨hM2, hM3, ?_, ?_, ?_, ?_⟩
  · rw [hM2, hM3]; decide
  · rw [hM2]; decide
  · rw [hM3]; decide
  · rintro ⟨k, hk⟩
    rcases le_or_gt k (-16) with h | h
    · nlinarith
    · rcases le_or_gt k 15 with h2 | h2
      · nlinarith
      · nlinarith

end BivariateCurveFiberedShtuka

end StandaloneProofs.NumberTheory.HabiroQPrismaticFrobeniusAndMotivicCohomology
