import Mathlib

/-!
# Brandt Isotropic-Jordan Flags, Weighted Adjugate Divisibility, Galois–Frobenius Wronskians, Discrete Square Holonomy & Cyclotomic Habiro Resonance

Self-contained Lean 4 formalization (`import Mathlib` only, `0 sorry`, standard axioms
`{Classical.choice, Quot.sound, propext}`) uniting two complementary arithmetic-spectral engines:

1. **Part I — Weighted Self-Adjoint Matrices, Mod-`q` Isotropic-Jordan Flags & Adjugate-Trace Divisibility:**
   - Weighted bilinear form `weightedInner`, quadratic norm `weightedNormSq`, and exact
     self-adjointness `weightedSelfAdjoint_inner_mulVec`.
   - `weightedNormSq_dvd_iff_isotropic_zmod`: `(q : ℤ) ∣ ‖v‖_w² ↔ ‖v mod q‖_w² = 0` in `ZMod q`.
   - `isotropic_jordan_block_flag_of_simple_ker`, `jordan_chain_implies_isotropic`, and
     `commuting_family_simultaneous_isotropic_flag`: rank-independent non-semisimple isotropic
     flag `0 ⊂ span(v) ⊂ v^⊥ ⊂ (ZMod q)^h` across any commuting weighted self-adjoint family.
   - `weighted_adjugate_symm`, `primitive_int_vec_bezout`, `weighted_adjugate_trace_divisibility`,
     `unweighted_adjugate_trace_dvd`, and `commuting_family_adjugate_linear_comb_divisibility`:
     exact divisibility `‖v‖_w² ∣ (∏ i, w i) * tr(adj M)` across commuting weighted self-adjoint
     families.

2. **Part II — QUE Crest / IPR Sandwich, Arakelov–Tropical Height Defect, Parity Splits & Kronecker Spectral Leakage:**
   - `crest_ipr_universal_sandwich` and `crest_sq_le_dim`: exact `1 ≤ h * IPR(v) ≤ crest²(v) ≤ h`.
   - `arakelov_l2_height_eq_tropical_plus_crest_defect`: exact identity
     `h_{L²}(v) = h_trop(v) + (1/2) log h - (1/2) log(crest²(v))`.
   - `weightedNormSq_poly_height_transfer`: entrywise polynomial-height transfer
     `|v_i| ≤ C h^β ⟹ ‖v‖_w² ≤ W_max C² h^{2β + 1}`.
   - `ZMod 2` coordinate-involution parity split (`parityFiber_add_flipZMod2`,
     `parityEven_ortho_parityOdd_and_pythagoras`), `m`-fold Khatri–Rao Welch-coherence trace
     dictionary injectivity (`sym_m_eigenform_trace_dictionary_injective`), and Kronecker
     commuting-pair Perron spectral-gap leakage escaping the Ramanujan band
     (`kronecker_commuting_pair_norm_mul_and_eig`, `kronecker_perron_leakage_breaks_ramanujan`).

3. **Part III — Discrete `2 × 2` Square Holonomy, CM Galois–Frobenius Wronskians & Cubic Siegel Cross-Ratios:**
   - `hodge_square_holonomy_unifies_vertical_gauge_canonicalLe_and_habiro_excess`: exactness of
     additive vertical gauges, 4-cycle residue `+m L_c` and irreducible `L²` floor `(m L_c)² / 4`
     for per-place logarithmic-differential switches, and Habiro quotient 4-cycle residue.
   - `cm_galois_wronskian_inert_ramified_collapse_and_shtuka_inhabitation`: carry-free CM
     Galois–Frobenius Wronskian `W_σ(a, b) = a σ(b) - b σ(a)`, simultaneous `σ`-invariant ideal
     absorption `W_σ(a, b) ∈ I_a ⊓ I_b ⊓ I_c`, exact norm cancellation `Nc ≤ 2^d Na_sp Nb_sp Nc_sp`,
     and constructive inhabitation of `HorizontalArakelovShtuka.IsProductFormulaAdmissible`.
   - `galois_wronskian_brahmagupta_global_norm_and_longforms_completion`: constant-`1` archimedean
     global norm bound `∏_φ ‖τ_φ(W_σ(a, b))‖ ≤ ∏_φ (‖τ_φ a‖² + ‖τ_φ b‖²)` and auxiliary-basis
     completion cancellation.
   - `cubic_siegel_cross_ratio_squarefree_abc_and_roth_exponent_reduction`: division-free 3-root
     Siegel identity and conditional linear-`abc` irrationality exponent transfer `3 - 1/A`.

4. **Part IV — Reduced Habiro–Wronskian Quotient `Q̃_{a,b}(q)`, Composite-`2p` Cyclotomic Floor, Prime-Power `p^e` Resonance & Higham Cancellation Flip:**
   - `habiro_wronskian_reduced_quotient_exists_eval_one_and_neg_one`: exact factorization
     `𝒲_R(a, b) = (X - 1) D_{a,b} Q̃_{a,b}` in `ℤ[X]` with `2 Q̃_{a,b}(1) = R (R - 1)` and
     `2^{v_2(abc)} |Q̃_{a,b}(-1)| = even_member(a, b, c)`.
   - `habiro_quotient_composite_2p_cyclotomic_product_and_l1_floor`: `(ZMod p)ˣ` permutation
     cancellation yielding `∏_{1 ≤ j < p} ‖Q̃_{a,b}(-ω^j)‖ > c^{p-1} / 2` and the universal
     `R`-independent coefficient `ℓ¹` lower bound `‖Q̃_{a,b}‖₁ > c / √2`.
   - `habiro_quotient_prime_power_derivative_resonance_identity` and
     `habiro_quotient_prime_power_b_leg_derivative_resonance_identity`: polynomial-derivative
     cyclotomic resonance identities at primitive `p^e`-th roots of unity (`e ≥ 2`).
   - `habiro_quotient_higham_kappa_explosion_and_float_flip`: condition-number explosion
     `κ(Q̃_{a,b}) > √2 c / (R(R - 1))`, forced negative coefficients, and Higham summation-envelope
     sign-flip witness `flSum < 0`.

## Prior Art & Attribution
- **Quaternion Brandt Matrices, Congruences & Quantum Ergodicity Context:** H. Brandt (1943),
  *Zur Zahlentheorie der Quaternionen*, Jber. DMV 53, 23–57; M. Eichler (1955), *Zur
  Zahlentheorie der Quaternionen-Algebren*, J. Reine Angew. Math. 195, 127–151; J.-L. Waldspurger
  (1981), *J. Math. Pures Appl.* 60, 375–484; B. H. Gross (1987), *Heights and the special values
  of $L$-series*, CMS Conf. Proc. 7, 115–187; K. A. Ribet (1990), *Invent. Math.* 100, 431–476;
  Z. Rudnick & P. Sarnak (1994), *The Behaviour of Eigenstates of Arithmetic Hyperbolic Manifolds*,
  Commun. Math. Phys. 161, 195–213.
  Provenance: **Mechanization of Known Theorem** (contextual framework).
- **Mod-`q` Isotropic-Jordan Flag, Weighted Adjugate-Trace Divisibility, Crest/IPR Sandwich &
  Kronecker Perron Leakage:**
  Provenance: **Exact Sharpening / Boundary Counterexample** (**No Prior Art Found** for the
  weighted adjugate-trace divisibility and simultaneous isotropic Jordan-flag theorems under query
  `"Brandt matrix" "isotropic" "Jordan" OR "adjugate" "trace" divisibility`).
- **Habiro Ring, `q`-Prismatic Context & Higham Summation Conditioning:** K. Habiro (2004),
  *Cyclotomic completions of polynomial rings*, Publ. RIMS 40(4), 1127–1146; P. Scholze (2017),
  *Canonical $q$-deformations in arithmetic geometry*, Ann. Fac. Sci. Toulouse 26(5), 1163–1192;
  N. J. Higham (2002), *Accuracy and Stability of Numerical Algorithms*, 2nd ed., SIAM.
  Provenance: **Mechanization of Known Theorem** (base `q`-integer, Frobenius, and summation
  conditioning identities).
- **Horizontal Arakelov Shtuka & Diophantine Interface Attribution:** The `HorizontalArakelovShtuka`
  admissibility interface, `CanonicalLe` switch analysis, and conditional linear-`abc` transfer
  model formal interfaces in **Levent Alpöge's** public Lean 4 archive `statements_only.tar.gz`
  (December 7, 2026). Provenance: **Conditional Reduction / Cross-Domain Bridge**.
- **CM Galois–Frobenius Wronskian Collapse, Brahmagupta Global Norm & Reduced Habiro–Wronskian
  Cyclotomic Floor (`‖Q̃_{a,b}‖₁ > c / √2`) + Higham Cancellation Flip:**
  Provenance: **Exact Sharpening / Boundary Counterexample**.

## Scope & Non-Claims
- Every linear-algebra, weighted self-adjoint, discrete square-holonomy, CM Galois–Frobenius
  Wronskian, and cyclotomic Habiro–Wronskian theorem in this file is **unconditional** within its
  explicitly stated algebraic or analytic hypotheses.
- **No unconditional proof of Frey's degree conjecture, Quantum Unique Ergodicity, Effective
  Mordell, or the `abc` conjecture over `ℚ` is claimed or proved here.**
- While Part I–II is motivated by Brandt matrices of definite quaternion algebras, this file does
  **not** construct quaternion orders, Eichler–Selberg trace formulas, or subconvexity bounds for
  automorphic `L`-functions.
- In Part III, `cm_galois_wronskian_inert_ramified_collapse_and_shtuka_inhabitation` collapses
  only inert and ramified prime ideals (never split primes where `σ(𝔭) ≠ 𝔭`), and the cubic
  Siegel irrationality bound is strictly **conditional** on an explicit linear `abc` hypothesis.
-/

set_option autoImplicit false

namespace StandaloneProofs.NumberTheory.BrandtIsotropicFlagAndGaloisWronskianHolonomy

open scoped BigOperators Matrix Polynomial
open Finset Matrix Polynomial

/-! ## Part I — Rank-Independent Mod-`q` Isotropic Flag, Jordan-Block Law & Weighted Adjugate Divisibility -/

section WeightedIsotropicFlag

/-- Weighted symmetric bilinear form `⟨u, v⟩_w = ∑_i w_i u_i v_i`. -/
def weightedInner {R : Type*} [CommRing R] {h : ℕ} (w u v : Fin h → R) : R :=
  ∑ i : Fin h, w i * u i * v i

/-- Weighted quadratic norm squared `‖v‖_w² = ∑_i w_i v_i²`. -/
def weightedNormSq {R : Type*} [CommRing R] {h : ℕ} (w v : Fin h → R) : R :=
  ∑ i : Fin h, w i * (v i) ^ 2

theorem weightedInner_self {R : Type*} [CommRing R] {h : ℕ} (w v : Fin h → R) :
    weightedInner w v v = weightedNormSq w v := by
  unfold weightedInner weightedNormSq
  refine Finset.sum_congr rfl fun i _ => ?_
  ring

theorem weightedInner_comm {R : Type*} [CommRing R] {h : ℕ} (w u v : Fin h → R) :
    weightedInner w u v = weightedInner w v u := by
  unfold weightedInner
  refine Finset.sum_congr rfl fun i _ => ?_
  ring

theorem weightedInner_sub_left {R : Type*} [CommRing R] {h : ℕ} (w u₁ u₂ v : Fin h → R) :
    weightedInner w (u₁ - u₂) v = weightedInner w u₁ v - weightedInner w u₂ v := by
  unfold weightedInner
  rw [← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  simp only [Pi.sub_apply]
  ring

theorem weightedInner_add_left {R : Type*} [CommRing R] {h : ℕ} (w u₁ u₂ v : Fin h → R) :
    weightedInner w (u₁ + u₂) v = weightedInner w u₁ v + weightedInner w u₂ v := by
  unfold weightedInner
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  simp only [Pi.add_apply]
  ring

theorem weightedInner_smul_left {R : Type*} [CommRing R] {h : ℕ} (w : Fin h → R)
    (c : R) (u v : Fin h → R) :
    weightedInner w (c • u) v = c * weightedInner w u v := by
  unfold weightedInner
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  simp only [Pi.smul_apply, smul_eq_mul]
  ring

theorem weightedInner_smul_right {R : Type*} [CommRing R] {h : ℕ} (w : Fin h → R)
    (c : R) (u v : Fin h → R) :
    weightedInner w u (c • v) = c * weightedInner w u v := by
  rw [weightedInner_comm, weightedInner_smul_left, weightedInner_comm]

/-- **Exact `W`-Self-Adjointness:** if `w_i B_{i,j} = w_j B_{j,i}` for all `i, j`, then
`⟨B u, v⟩_w = ⟨u, B v⟩_w` over any commutative ring `R`. -/
theorem weightedSelfAdjoint_inner_mulVec {R : Type*} [CommRing R] {h : ℕ}
    (w : Fin h → R) (B : Matrix (Fin h) (Fin h) R)
    (hsym : ∀ i j, w i * B i j = w j * B j i) (u v : Fin h → R) :
    weightedInner w (B *ᵥ u) v = weightedInner w u (B *ᵥ v) := by
  unfold weightedInner
  simp only [Matrix.mulVec, dotProduct]
  calc ∑ i : Fin h, w i * (∑ j : Fin h, B i j * u j) * v i
      = ∑ i : Fin h, ∑ j : Fin h, (w i * B i j) * u j * v i := by
        refine Finset.sum_congr rfl fun i _ => ?_
        rw [Finset.mul_sum, Finset.sum_mul]
        refine Finset.sum_congr rfl fun j _ => by ring
    _ = ∑ j : Fin h, ∑ i : Fin h, (w j * B j i) * u j * v i := by
        rw [Finset.sum_comm]
        refine Finset.sum_congr rfl fun j _ => Finset.sum_congr rfl fun i _ => ?_
        rw [hsym i j]
    _ = ∑ j : Fin h, w j * u j * (∑ i : Fin h, B j i * v i) := by
        refine Finset.sum_congr rfl fun j _ => ?_
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun i _ => by ring

/-- **Isotropic Image Orthogonality:** for any `w`-self-adjoint matrix `B` over any
commutative ring `R` with eigenvector `B *ᵥ v = a • v`, the entire image `Im(B - a I)` is
`w`-orthogonal to `v`. -/
theorem weightedSelfAdjoint_image_ortho_eigenvector {R : Type*} [CommRing R] {h : ℕ}
    (w : Fin h → R) (B : Matrix (Fin h) (Fin h) R) (a : R) (v : Fin h → R)
    (hsym : ∀ i j, w i * B i j = w j * B j i)
    (heig : B *ᵥ v = a • v) (u : Fin h → R) :
    weightedInner w ((B - a • (1 : Matrix (Fin h) (Fin h) R)) *ᵥ u) v = 0 := by
  have hsub : (B - a • (1 : Matrix (Fin h) (Fin h) R)) *ᵥ u = B *ᵥ u - a • u := by
    rw [Matrix.sub_mulVec, Matrix.smul_mulVec, Matrix.one_mulVec]
  rw [hsub, weightedInner_sub_left, weightedSelfAdjoint_inner_mulVec w B hsym u v,
      heig, weightedInner_smul_right, weightedInner_smul_left, sub_self]

/-- **Exact Congruence-Prime / Mod-`q` Isotropicity Equivalence:**
`(q : ℤ) ∣ ‖v‖_w²` iff the reduction `v mod q` is `w`-isotropic in `(ZMod q)^h`. -/
theorem weightedNormSq_dvd_iff_isotropic_zmod {h : ℕ} (q : ℕ) (w v : Fin h → ℤ) :
    ((q : ℤ) ∣ weightedNormSq w v) ↔
      weightedNormSq (fun i => (w i : ZMod q)) (fun i => (v i : ZMod q)) = 0 := by
  rw [← ZMod.intCast_zmod_eq_zero_iff_dvd]
  unfold weightedNormSq
  push_cast
  rfl

/-- **Rank-Independent Mod-`q` Isotropic Flag & Non-Semisimple Jordan-Block Law:**
whenever `v` is a `w`-isotropic eigenvector of `B` over `ZMod q`, `u` is a `w`-dual (`⟨u, v⟩_w = 1`),
`ker(B - a I) = span(v)`, and `1 ≠ 0` in `ZMod q`, the shifted vector `(B - a I) u` is
simultaneously nonzero AND lies inside `v^⊥`. -/
theorem isotropic_jordan_block_flag_of_simple_ker {h q : ℕ}
    (w : Fin h → ZMod q) (B : Matrix (Fin h) (Fin h) (ZMod q)) (a : ZMod q)
    (v u : Fin h → ZMod q)
    (hsym : ∀ i j, w i * B i j = w j * B j i)
    (heig : B *ᵥ v = a • v)
    (hiso : weightedNormSq w v = 0)
    (hdual : weightedInner w u v = 1)
    (hker : ∀ x, (B - a • (1 : Matrix (Fin h) (Fin h) (ZMod q))) *ᵥ x = 0 → ∃ c : ZMod q, x = c • v)
    (hq : (1 : ZMod q) ≠ 0) :
    (B - a • (1 : Matrix (Fin h) (Fin h) (ZMod q))) *ᵥ u ≠ 0 ∧
      weightedInner w ((B - a • (1 : Matrix (Fin h) (Fin h) (ZMod q))) *ᵥ u) v = 0 := by
  refine ⟨?_, weightedSelfAdjoint_image_ortho_eigenvector w B a v hsym heig u⟩
  intro hzero
  rcases hker u hzero with ⟨c, rfl⟩
  rw [weightedInner_smul_left, weightedInner_self, hiso, mul_zero] at hdual
  exact hq hdual.symm

/-- **Converse — Length-2 Jordan Chain Forces Isotropicity:**
if `B` is `w`-self-adjoint with eigenvector `B *ᵥ v = a • v` and generalized eigenvector
`(B - a I) *ᵥ u = v`, then `(B - a I)^2 *ᵥ u = 0` and `v` is automatically `w`-isotropic
(`‖v‖_w² = 0`). -/
theorem jordan_chain_implies_isotropic {R : Type*} [CommRing R] {h : ℕ}
    (w : Fin h → R) (B : Matrix (Fin h) (Fin h) R) (a : R) (v u : Fin h → R)
    (hsym : ∀ i j, w i * B i j = w j * B j i)
    (heig : B *ᵥ v = a • v)
    (hchain : (B - a • (1 : Matrix (Fin h) (Fin h) R)) *ᵥ u = v) :
    ((B - a • (1 : Matrix (Fin h) (Fin h) R)) ^ 2) *ᵥ u = 0 ∧
      weightedNormSq w v = 0 := by
  constructor
  · rw [sq, ← Matrix.mulVec_mulVec, hchain, Matrix.sub_mulVec, Matrix.smul_mulVec,
        Matrix.one_mulVec, heig, sub_self]
  · rw [← weightedInner_self]
    conv_lhs => arg 2; rw [← hchain]
    exact weightedSelfAdjoint_image_ortho_eigenvector w B a v hsym heig u

/-- **Simultaneous Isotropic Flag Across a Commuting `W`-Self-Adjoint Family:**
every operator `B ℓ` sharing an isotropic eigenvector `v` maps `u` into `v^⊥`, and every operator
with simple kernel `ker(B ℓ - a ℓ I) = span(v)` maps `u` strictly into `v^⊥ \ {0}`. -/
theorem commuting_family_simultaneous_isotropic_flag {ι : Type*} {h q : ℕ}
    (w : Fin h → ZMod q)
    (B : ι → Matrix (Fin h) (Fin h) (ZMod q))
    (a : ι → ZMod q) (v u : Fin h → ZMod q)
    (hsym : ∀ ℓ i j, w i * B ℓ i j = w j * B ℓ j i)
    (heig : ∀ ℓ, B ℓ *ᵥ v = a ℓ • v)
    (hiso : weightedNormSq w v = 0)
    (hdual : weightedInner w u v = 1)
    (hq : (1 : ZMod q) ≠ 0) :
    (∀ ℓ, weightedInner w ((B ℓ - a ℓ • (1 : Matrix (Fin h) (Fin h) (ZMod q))) *ᵥ u) v = 0) ∧
    (∀ ℓ, (∀ x, (B ℓ - a ℓ • (1 : Matrix (Fin h) (Fin h) (ZMod q))) *ᵥ x = 0 →
        ∃ c : ZMod q, x = c • v) →
      (B ℓ - a ℓ • (1 : Matrix (Fin h) (Fin h) (ZMod q))) *ᵥ u ≠ 0) := by
  refine ⟨fun ℓ => weightedSelfAdjoint_image_ortho_eigenvector w (B ℓ) (a ℓ) v (hsym ℓ) (heig ℓ) u,
          fun ℓ hker => (isotropic_jordan_block_flag_of_simple_ker w (B ℓ) (a ℓ) v u
            (hsym ℓ) (heig ℓ) hiso hdual hker hq).1⟩

end WeightedIsotropicFlag

section WeightedAdjugateDivisibility

/-- **Weighted Self-Adjointness of the Adjugate Matrix:**
over any integral domain `R`, if `w_i ≠ 0` for all `i` and `w_i M_{i,j} = w_j M_{j,i}`, then the
classical adjugate matrix `M.adjugate` is also `w`-self-adjoint:
`w_i (adj M)_{i,j} = w_j (adj M)_{j,i}`. -/
theorem weighted_adjugate_symm {R : Type*} [CommRing R] [IsDomain R] {h : ℕ}
    (w : Fin h → R) (hw : ∀ i, w i ≠ 0)
    (M : Matrix (Fin h) (Fin h) R)
    (hsym : ∀ i j, w i * M i j = w j * M j i) :
    ∀ i j, w i * M.adjugate i j = w j * M.adjugate j i := by
  set D : Matrix (Fin h) (Fin h) R := Matrix.diagonal w
  have hDM : D * M = Mᵀ * D := by
    ext i j
    simp only [D, Matrix.diagonal_mul, Matrix.mul_diagonal, Matrix.transpose_apply]
    simpa [mul_comm] using hsym i j
  have hadj : M.adjugate * D.adjugate = D.adjugate * (M.adjugate)ᵀ := by
    have h1 := congrArg Matrix.adjugate hDM
    rw [Matrix.adjugate_mul_distrib, Matrix.adjugate_mul_distrib, ← Matrix.adjugate_transpose] at h1
    exact h1
  have hleft_right : D * (M.adjugate * D.adjugate) * D = D * (D.adjugate * (M.adjugate)ᵀ) * D := by
    rw [hadj]
  have hdet_eq : D.det • (D * M.adjugate) = D.det • ((M.adjugate)ᵀ * D) := by
    calc D.det • (D * M.adjugate)
        = (D * M.adjugate) * (D.det • (1 : Matrix (Fin h) (Fin h) R)) := by
          rw [Matrix.mul_smul, Matrix.mul_one]
      _ = (D * M.adjugate) * (D.adjugate * D) := by rw [Matrix.adjugate_mul]
      _ = D * (M.adjugate * D.adjugate) * D := by simp only [Matrix.mul_assoc]
      _ = D * (D.adjugate * (M.adjugate)ᵀ) * D := hleft_right
      _ = (D * D.adjugate) * ((M.adjugate)ᵀ * D) := by simp only [Matrix.mul_assoc]
      _ = (D.det • (1 : Matrix (Fin h) (Fin h) R)) * ((M.adjugate)ᵀ * D) := by
          rw [Matrix.mul_adjugate]
      _ = D.det • ((M.adjugate)ᵀ * D) := by rw [Matrix.smul_mul, Matrix.one_mul]
  have hdet_ne : D.det ≠ 0 := by
    rw [show D = Matrix.diagonal w from rfl, Matrix.det_diagonal]
    exact Finset.prod_ne_zero_iff.mpr fun i _ => hw i
  intro i j
  have hij := congrFun (congrFun hdet_eq i) j
  simp only [Matrix.smul_apply, smul_eq_mul, D, Matrix.diagonal_mul, Matrix.mul_diagonal,
             Matrix.transpose_apply] at hij
  have hcancel := mul_left_cancel₀ hdet_ne hij
  simpa [mul_comm] using hcancel

/-- Any finite integer tuple `v : Fin h → ℤ` has a nonnegative integer common divisor `g`
expressible as an integer linear combination `∑ i, u i * v i = g`. -/
private lemma int_vec_gcd_combination : ∀ (h : ℕ) (v : Fin h → ℤ),
    ∃ (g : ℕ) (u : Fin h → ℤ), (∀ i, (g : ℤ) ∣ v i) ∧ ∑ i : Fin h, u i * v i = (g : ℤ)
  | 0, _ => ⟨0, Fin.elim0, fun i => Fin.elim0 i, by simp⟩
  | n + 1, v => by
      obtain ⟨g', u', hg', hsum'⟩ := int_vec_gcd_combination n (fun i => v i.succ)
      set a : ℤ := Int.gcdA (v 0) (g' : ℤ)
      set b : ℤ := Int.gcdB (v 0) (g' : ℤ)
      set g : ℕ := Int.gcd (v 0) (g' : ℤ)
      refine ⟨g, Fin.cons a (fun i => b * u' i), ?_, ?_⟩
      · intro i
        refine Fin.cases ?_ ?_ i
        · exact Int.gcd_dvd_left (v 0) (g' : ℤ)
        · intro j
          exact dvd_trans (Int.gcd_dvd_right (v 0) (g' : ℤ)) (hg' j)
      · rw [Fin.sum_univ_succ]
        simp only [Fin.cons_zero, Fin.cons_succ]
        have htail : ∑ i : Fin n, b * u' i * v i.succ = b * (g' : ℤ) := by
          calc ∑ i : Fin n, b * u' i * v i.succ
              = ∑ i : Fin n, b * (u' i * v i.succ) :=
                Finset.sum_congr rfl fun i _ => by ring
            _ = b * ∑ i : Fin n, u' i * v i.succ := (Finset.mul_sum _ _ _).symm
            _ = b * (g' : ℤ) := by rw [hsum']
        rw [htail]
        have hbez := Int.gcd_eq_gcd_ab (v 0) (g' : ℤ)
        dsimp only [g, a, b]
        linarith

/-- **Primitive Integer Vector Bézout Combination:**
if `v : Fin h → ℤ` is primitive (`∀ d, (∀ i, d ∣ v i) → IsUnit d`), then there exist integers
`u : Fin h → ℤ` with `∑ i, u i * v i = 1`. -/
theorem primitive_int_vec_bezout {h : ℕ} (v : Fin h → ℤ)
    (hprim : ∀ d : ℤ, (∀ i, d ∣ v i) → IsUnit d) :
    ∃ u : Fin h → ℤ, ∑ i : Fin h, u i * v i = 1 := by
  obtain ⟨g, u, hg, hsum⟩ := int_vec_gcd_combination h v
  have hunit : IsUnit (g : ℤ) := hprim (g : ℤ) hg
  have hg1 : (g : ℤ) = 1 := by
    rcases Int.isUnit_iff.mp hunit with h1 | hm1
    · exact h1
    · omega
  exact ⟨u, hsum.trans hg1⟩

/-- **Exact Weighted Adjugate-Trace Divisibility Law:**
for any nonzero integer weights `w : Fin h → ℤ`, any `w`-self-adjoint integer matrix `M`, and any
primitive integer vector `v` spanning every column of `M.adjugate`, the weighted norm squared
`‖v‖_w²` divides `(∏ i, w i) * tr(adj M)`. -/
theorem weighted_adjugate_trace_divisibility {h : ℕ}
    (w : Fin h → ℤ) (hw : ∀ i, w i ≠ 0)
    (M : Matrix (Fin h) (Fin h) ℤ)
    (hsym : ∀ i j, w i * M i j = w j * M j i)
    (v : Fin h → ℤ)
    (hprim : ∀ d : ℤ, (∀ i, d ∣ v i) → IsUnit d)
    (hcol : ∀ j, ∃ c : ℤ, ∀ i, M.adjugate i j = c * v i) :
    weightedNormSq w v ∣ (∏ i : Fin h, w i) * Matrix.trace M.adjugate := by
  classical
  choose c hc using hcol
  obtain ⟨u, hu⟩ := primitive_int_vec_bezout v hprim
  have hadj_sym := weighted_adjugate_symm w hw M hsym
  set P : ℤ := ∏ k : Fin h, w k
  let W : Fin h → ℤ := fun i => ∏ k ∈ Finset.univ.erase i, w k
  have hWmul : ∀ i : Fin h, W i * w i = P := fun i => by
    dsimp only [W, P]
    rw [mul_comm, Finset.mul_prod_erase Finset.univ w (Finset.mem_univ i)]
  set K : ℤ := ∑ i : Fin h, u i * W i * c i
  have hPc : ∀ j : Fin h, P * c j = K * (w j * v j) := fun j => by
    have hsum_eq :
        ∑ i : Fin h, u i * W i * (w i * (c j * v i)) =
          ∑ i : Fin h, u i * W i * (w j * (c i * v j)) := by
      refine Finset.sum_congr rfl fun i _ => ?_
      have hsym_ij := hadj_sym i j
      rw [hc j i, hc i j] at hsym_ij
      rw [hsym_ij]
    have hlhs : ∑ i : Fin h, u i * W i * (w i * (c j * v i)) = P * c j := by
      calc ∑ i : Fin h, u i * W i * (w i * (c j * v i))
          = ∑ i : Fin h, (P * c j) * (u i * v i) := by
            refine Finset.sum_congr rfl fun i _ => ?_
            have hwi := hWmul i
            calc u i * W i * (w i * (c j * v i))
                = (W i * w i) * c j * (u i * v i) := by ring
              _ = (P * c j) * (u i * v i) := by rw [hwi]
        _ = (P * c j) * ∑ i : Fin h, u i * v i := (Finset.mul_sum _ _ _).symm
        _ = P * c j := by rw [hu, mul_one]
    have hrhs : ∑ i : Fin h, u i * W i * (w j * (c i * v j)) = K * (w j * v j) := by
      calc ∑ i : Fin h, u i * W i * (w j * (c i * v j))
          = ∑ i : Fin h, (u i * W i * c i) * (w j * v j) := by
            refine Finset.sum_congr rfl fun i _ => by ring
        _ = (∑ i : Fin h, u i * W i * c i) * (w j * v j) := (Finset.sum_mul _ _ _).symm
        _ = K * (w j * v j) := rfl
    exact hlhs.symm.trans (hsum_eq.trans hrhs)
  refine ⟨K, ?_⟩
  rw [Matrix.trace]
  simp only [Matrix.diag_apply]
  calc P * ∑ j : Fin h, M.adjugate j j
      = ∑ j : Fin h, P * (c j * v j) := by
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun j _ => by rw [hc j j]
    _ = ∑ j : Fin h, (P * c j) * v j := by
        refine Finset.sum_congr rfl fun j _ => by ring
    _ = ∑ j : Fin h, (K * (w j * v j)) * v j := by
        refine Finset.sum_congr rfl fun j _ => by rw [hPc j]
    _ = ∑ j : Fin h, (w j * (v j) ^ 2) * K := by
        refine Finset.sum_congr rfl fun j _ => by ring
    _ = weightedNormSq w v * K := by
        unfold weightedNormSq
        rw [Finset.sum_mul]

/-- **Unweighted Exact Adjugate-Trace Divisibility (`w ≡ 1`):**
for any symmetric integer matrix `M` whose adjugate columns all lie in `ℤ v` for a primitive
integer vector `v`, `∑ i, (v i)² ∣ Matrix.trace M.adjugate`. -/
theorem unweighted_adjugate_trace_dvd {h : ℕ}
    (M : Matrix (Fin h) (Fin h) ℤ)
    (hsym : ∀ i j, M i j = M j i)
    (v : Fin h → ℤ)
    (hprim : ∀ d : ℤ, (∀ i, d ∣ v i) → IsUnit d)
    (hcol : ∀ j, ∃ c : ℤ, ∀ i, M.adjugate i j = c * v i) :
    (∑ i : Fin h, (v i) ^ 2) ∣ Matrix.trace M.adjugate := by
  have h1 := weighted_adjugate_trace_divisibility (fun _ => (1 : ℤ)) (fun _ => one_ne_zero)
    M (fun i j => by simpa using hsym i j) v hprim hcol
  simpa [weightedNormSq] using h1

/-- **Multi-Operator Adjugate Pencil Divisibility:**
for any finite family `{M ℓ}_{ℓ ∈ S}` of `w`-self-adjoint integer matrices whose adjugate columns
lie in `ℤ v` (e.g. `M ℓ = B ℓ - a ℓ I` across Hecke primes `ℓ`), `‖v‖_w²` divides every integer
linear combination `∑ ℓ ∈ S, α ℓ * ((∏ i, w i) * tr(adj (M ℓ)))`. -/
theorem commuting_family_adjugate_linear_comb_divisibility {ι : Type*} {h : ℕ}
    (S : Finset ι) (w : Fin h → ℤ) (hw : ∀ i, w i ≠ 0)
    (M : ι → Matrix (Fin h) (Fin h) ℤ)
    (hsym : ∀ ℓ ∈ S, ∀ i j, w i * M ℓ i j = w j * M ℓ j i)
    (v : Fin h → ℤ)
    (hprim : ∀ d : ℤ, (∀ i, d ∣ v i) → IsUnit d)
    (hcol : ∀ ℓ ∈ S, ∀ j, ∃ c : ℤ, ∀ i, (M ℓ).adjugate i j = c * v i)
    (α : ι → ℤ) :
    weightedNormSq w v ∣
      ∑ ℓ ∈ S, α ℓ * ((∏ i : Fin h, w i) * Matrix.trace (M ℓ).adjugate) := by
  refine Finset.dvd_sum fun ℓ hℓ => ?_
  exact dvd_mul_of_dvd_right
    (weighted_adjugate_trace_divisibility w hw (M ℓ) (hsym ℓ hℓ) v hprim (hcol ℓ hℓ)) (α ℓ)

end WeightedAdjugateDivisibility

/-! ## Part II — QUE Crest / IPR Sandwich, Arakelov–Tropical Height Defect, Parity Splits & Kronecker Spectral Leakage -/

section CrestAndArakelovBridge

/-- Tropical / Weil local archimedean height `h_∞(x) = max_i log |x i|`. -/
noncomputable def tropicalHeight {ι : Type*} [Fintype ι] [Nonempty ι] (x : ι → ℝ) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty (fun i => Real.log |x i|)

/-- Arakelov `L^p` local archimedean height `h_{L^p}(x) = p⁻¹ * log (∑_i |x i|^p)` (`p > 0`).
At `p = 2`, this is the Hermitian Fubini–Study local height `log ‖x‖₂`. -/
noncomputable def arakelovLpHeight {ι : Type*} [Fintype ι] (p : ℝ) (x : ι → ℝ) : ℝ :=
  p⁻¹ * Real.log (∑ i : ι, |x i| ^ p)

/-- **Universal QUE Crest-Factor / IPR Sandwich:**
for every nonzero vector `v : Fin h → ℝ` bounded entrywise by `|v i| ≤ M`,
`1 ≤ h * (∑ v_i⁴) / (∑ v_i²)² ≤ h * M² / (∑ v_i²)`. -/
theorem crest_ipr_universal_sandwich {h : ℕ} (v : Fin h → ℝ) (M : ℝ)
    (hv : 0 < ∑ i : Fin h, (v i) ^ 2)
    (hM : ∀ i, |v i| ≤ M) :
    1 ≤ (h : ℝ) * (∑ i : Fin h, (v i) ^ 4) / (∑ i : Fin h, (v i) ^ 2) ^ 2 ∧
      (h : ℝ) * (∑ i : Fin h, (v i) ^ 4) / (∑ i : Fin h, (v i) ^ 2) ^ 2 ≤
        (h : ℝ) * M ^ 2 / (∑ i : Fin h, (v i) ^ 2) := by
  have hsq_pos : 0 < (∑ i : Fin h, (v i) ^ 2) ^ 2 := pow_pos hv 2
  have hh_nn : (0 : ℝ) ≤ (h : ℝ) := Nat.cast_nonneg h
  constructor
  · rw [one_le_div hsq_pos]
    have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (Fin h))
      (fun _ => (1 : ℝ)) (fun i => (v i) ^ 2)
    have h1 : (∑ _i : Fin h, (1 : ℝ) ^ 2) = (h : ℝ) := by simp
    have h2 : (∑ i : Fin h, ((v i) ^ 2) ^ 2) = ∑ i : Fin h, (v i) ^ 4 := by
      refine Finset.sum_congr rfl fun i _ => by ring
    have h3 : (∑ i : Fin h, (1 : ℝ) * (v i) ^ 2) = ∑ i : Fin h, (v i) ^ 2 := by simp
    rw [h1, h2, h3] at hcs
    exact hcs
  · have hl4 : ∑ i : Fin h, (v i) ^ 4 ≤ M ^ 2 * ∑ i : Fin h, (v i) ^ 2 := by
      rw [Finset.mul_sum]
      refine Finset.sum_le_sum fun i _ => ?_
      have hvi_sq : (v i) ^ 2 ≤ M ^ 2 := by
        have h1 := mul_le_mul (hM i) (hM i) (abs_nonneg (v i)) (le_trans (abs_nonneg (v i)) (hM i))
        simpa [sq, abs_mul_abs_self] using h1
      have hnn : 0 ≤ (v i) ^ 2 := sq_nonneg (v i)
      calc (v i) ^ 4 = (v i) ^ 2 * (v i) ^ 2 := by ring
        _ ≤ M ^ 2 * (v i) ^ 2 := mul_le_mul_of_nonneg_right hvi_sq hnn
    have hmul : (h : ℝ) * ∑ i : Fin h, (v i) ^ 4 ≤
        (h : ℝ) * M ^ 2 * ∑ i : Fin h, (v i) ^ 2 := by
      calc (h : ℝ) * ∑ i : Fin h, (v i) ^ 4
          ≤ (h : ℝ) * (M ^ 2 * ∑ i : Fin h, (v i) ^ 2) := mul_le_mul_of_nonneg_left hl4 hh_nn
        _ = (h : ℝ) * M ^ 2 * ∑ i : Fin h, (v i) ^ 2 := by ring
    rw [div_le_div_iff₀ hsq_pos hv]
    nlinarith

/-- **Upper Crest Ceiling (`crest² ≤ h`):** whenever the sup bound `M` is attained at some
coordinate `i₀` (`M = |v i₀|`), `h * M² / ∑ v_i² ≤ h`. -/
theorem crest_sq_le_dim {h : ℕ} (v : Fin h → ℝ) (i₀ : Fin h)
    (hv : 0 < ∑ i : Fin h, (v i) ^ 2) :
    (h : ℝ) * |v i₀| ^ 2 / (∑ i : Fin h, (v i) ^ 2) ≤ (h : ℝ) := by
  have hle : |v i₀| ^ 2 ≤ ∑ i : Fin h, (v i) ^ 2 := by
    rw [sq_abs]
    exact Finset.single_le_sum (fun i _ => sq_nonneg (v i)) (Finset.mem_univ i₀)
  rw [div_le_iff₀ hv]
  exact mul_le_mul_of_nonneg_left hle (Nat.cast_nonneg h)

/-- **Arakelov–Tropical Height Defect = Exact Crest-Factor Formula:**
for any nonempty tuple of nonzero reals `v : Fin h → ℝ` with `M = max_i |v i|`,
`h_{L²}(v) = h_trop(v) + (1/2) log h - (1/2) log(h * M² / ‖v‖₂²)`,
identifying the QUE crest factor `crest² = h * M² / ‖v‖₂²` as the exact exponential defect inside
the Arakelov–Tropical height comparison. -/
theorem arakelov_l2_height_eq_tropical_plus_crest_defect {h : ℕ} [NeZero h]
    (v : Fin h → ℝ) (hv : ∀ i, v i ≠ 0) :
    let M := Finset.univ.sup' Finset.univ_nonempty (fun i => |v i|)
    arakelovLpHeight 2 v =
      tropicalHeight v +
        (2 : ℝ)⁻¹ * Real.log (h : ℝ) -
        (2 : ℝ)⁻¹ * Real.log ((h : ℝ) * M ^ 2 / ∑ i : Fin h, (v i) ^ 2) := by
  dsimp only
  set M := Finset.univ.sup' Finset.univ_nonempty (fun i => |v i|)
  have hh_pos : (0 : ℝ) < (h : ℝ) := Nat.cast_pos.mpr (NeZero.pos h)
  obtain ⟨i₀, _, hi₀⟩ := Finset.exists_mem_eq_sup' Finset.univ_nonempty (fun i => |v i|)
  have hM_eq : M = |v i₀| := hi₀
  have hM_pos : 0 < M := by
    rw [hM_eq]
    exact abs_pos.mpr (hv i₀)
  have hsum_pos : 0 < ∑ i : Fin h, (v i) ^ 2 :=
    Finset.sum_pos (fun i _ => sq_pos_of_ne_zero (hv i)) Finset.univ_nonempty
  have hlogM : Real.log M = tropicalHeight v := by
    unfold tropicalHeight
    apply le_antisymm
    · rw [hM_eq]
      exact Finset.le_sup' (f := fun i => Real.log |v i|) (Finset.mem_univ i₀)
    · refine Finset.sup'_le _ _ fun i _ => ?_
      exact Real.log_le_log (abs_pos.mpr (hv i))
        (Finset.le_sup' (f := fun j => |v j|) (Finset.mem_univ i))
  have hsum_abs : (∑ i : Fin h, |v i| ^ (2 : ℝ)) = ∑ i : Fin h, (v i) ^ 2 := by
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Real.rpow_two, sq_abs]
  unfold arakelovLpHeight
  rw [hsum_abs, ← hlogM]
  have hdiv : Real.log ((h : ℝ) * M ^ 2 / ∑ i : Fin h, (v i) ^ 2) =
      Real.log (h : ℝ) + 2 * Real.log M - Real.log (∑ i : Fin h, (v i) ^ 2) := by
    rw [Real.log_div (mul_pos hh_pos (pow_pos hM_pos 2)).ne' hsum_pos.ne',
        Real.log_mul hh_pos.ne' (pow_pos hM_pos 2).ne',
        Real.log_pow]
    push_cast
    ring
  rw [hdiv]
  ring

/-- **Polynomial-Height Exponent Transfer:**
if `|v_i| ≤ C * h^β` and `0 ≤ w_i ≤ W_max` for all `i : Fin h` (`h > 0`), then
`‖v‖_w² ≤ W_max * C² * h^(2β + 1)`. At `β = 1/2 + ε`, this yields `‖v‖_w² ≤ W_max C² h^(2 + 2ε)`. -/
theorem weightedNormSq_poly_height_transfer {h : ℕ} (hh : 0 < h)
    (w v : Fin h → ℝ) (W_max C β : ℝ)
    (hW : ∀ i, 0 ≤ w i ∧ w i ≤ W_max) (hW_nn : 0 ≤ W_max) (hC_nn : 0 ≤ C)
    (hbound : ∀ i, |v i| ≤ C * (h : ℝ) ^ β) :
    weightedNormSq w v ≤ W_max * C ^ 2 * (h : ℝ) ^ (2 * β + 1) := by
  have hh_pos : (0 : ℝ) < (h : ℝ) := Nat.cast_pos.mpr hh
  have hterm : ∀ i : Fin h, w i * (v i) ^ 2 ≤ W_max * (C * (h : ℝ) ^ β) ^ 2 := fun i => by
    have hvi : (v i) ^ 2 ≤ (C * (h : ℝ) ^ β) ^ 2 := by
      have hpos : 0 ≤ C * (h : ℝ) ^ β := mul_nonneg hC_nn (Real.rpow_nonneg hh_pos.le β)
      have h1 := mul_le_mul (hbound i) (hbound i) (abs_nonneg (v i)) hpos
      simpa [sq, abs_mul_abs_self] using h1
    exact mul_le_mul (hW i).2 hvi (sq_nonneg (v i)) hW_nn
  unfold weightedNormSq
  calc ∑ i : Fin h, w i * (v i) ^ 2
      ≤ ∑ _i : Fin h, (W_max * (C * (h : ℝ) ^ β) ^ 2) := Finset.sum_le_sum fun i _ => hterm i
    _ = (h : ℝ) * (W_max * (C * (h : ℝ) ^ β) ^ 2) := by
        rw [Finset.sum_const, Finset.card_fin, nsmul_eq_mul]
    _ = W_max * C ^ 2 * (((h : ℝ) ^ β) ^ 2 * (h : ℝ)) := by ring
    _ = W_max * C ^ 2 * (h : ℝ) ^ (2 * β + 1) := by
        congr 1
        rw [← Real.rpow_natCast ((h : ℝ) ^ β) 2, ← Real.rpow_mul hh_pos.le,
            Real.rpow_add hh_pos, Real.rpow_one]
        push_cast
        ring_nf

end CrestAndArakelovBridge

section ParityKhatriRaoAndKroneckerLeakage

/-- Canonical involution on `ZMod 2`: `m ↦ 1 - m`. -/
def flipZMod2 (m : ZMod 2) : ZMod 2 :=
  1 - m

/-- Even parity projection `(v_i + v_{σ i}) / 2` under a coordinate involution `σ`. -/
noncomputable def parityEven {h : ℕ} (σ : Equiv.Perm (Fin h)) (v : Fin h → ℝ) : Fin h → ℝ :=
  fun i => (v i + v (σ i)) / 2

/-- Odd parity projection `(v_i - v_{σ i}) / 2` under a coordinate involution `σ`. -/
noncomputable def parityOdd {h : ℕ} (σ : Equiv.Perm (Fin h)) (v : Fin h → ℝ) : Fin h → ℝ :=
  fun i => (v i - v (σ i)) / 2

/-- `ZMod 2`-indexed parity fiber. -/
noncomputable def parityFiber {h : ℕ} (σ : Equiv.Perm (Fin h)) (v : Fin h → ℝ) (m : ZMod 2) :
    Fin h → ℝ :=
  if m = 0 then parityEven σ v else parityOdd σ v

/-- **Exact `ZMod 2` Parity-Fiber Decomposition:**
for every `m : ZMod 2`, summing the fiber at `m` and its `1 - m` partner recovers `v`. -/
theorem parityFiber_add_flipZMod2 {h : ℕ} (σ : Equiv.Perm (Fin h)) (v : Fin h → ℝ) (m : ZMod 2) :
    parityFiber σ v m + parityFiber σ v (flipZMod2 m) = v := by
  have h10 : (1 : ZMod 2) ≠ 0 := by decide
  have hm : m = 0 ∨ m = 1 := by
    fin_cases m
    · exact Or.inl rfl
    · exact Or.inr rfl
  rcases hm with rfl | rfl
  · ext i
    simp only [parityFiber, flipZMod2, sub_zero, Pi.add_apply, h10, ite_true, ite_false,
               parityEven, parityOdd]
    ring
  · ext i
    simp only [parityFiber, flipZMod2, sub_self, Pi.add_apply, h10, ite_true, ite_false,
               parityEven, parityOdd]
    ring

/-- **Exact `W`-Orthogonality of Involution Parity Eigenspaces (Frobenius / Atkin–Lehner Split):**
for any weight-preserving involution `σ` (`σ (σ i) = i` and `w (σ i) = w i`),
`⟨v_+, v_-⟩_w = 0` and `‖v‖_w² = ‖v_+‖_w² + ‖v_-‖_w²`. -/
theorem parityEven_ortho_parityOdd_and_pythagoras {h : ℕ}
    (σ : Equiv.Perm (Fin h)) (hinv : Function.Involutive σ)
    (w : Fin h → ℝ) (hw : ∀ i, w (σ i) = w i) (v : Fin h → ℝ) :
    weightedInner w (parityEven σ v) (parityOdd σ v) = 0 ∧
      weightedNormSq w v = weightedNormSq w (parityEven σ v) + weightedNormSq w (parityOdd σ v) := by
  have hortho : weightedInner w (parityEven σ v) (parityOdd σ v) = 0 := by
    have hneg : weightedInner w (parityEven σ v) (parityOdd σ v) =
        -weightedInner w (parityEven σ v) (parityOdd σ v) := by
      unfold weightedInner parityEven parityOdd
      rw [← Finset.sum_neg_distrib]
      refine Equiv.sum_comp σ (fun i => w i * ((v i + v (σ i)) / 2) * ((v i - v (σ i)) / 2)) |>.symm.trans ?_
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [hw i, hinv i]
      ring
    linarith
  refine ⟨hortho, ?_⟩
  have hv : v = parityEven σ v + parityOdd σ v := by
    ext i
    simp only [Pi.add_apply, parityEven, parityOdd]
    ring
  set vE := parityEven σ v
  set vO := parityOdd σ v
  calc weightedNormSq w v
      = weightedInner w (vE + vO) (vE + vO) := by rw [← weightedInner_self, hv]
    _ = weightedInner w vE (vE + vO) + weightedInner w vO (vE + vO) :=
        weightedInner_add_left w vE vO (vE + vO)
    _ = (weightedInner w vE vE + weightedInner w vO vE) +
          (weightedInner w vE vO + weightedInner w vO vO) := by
        rw [weightedInner_comm w vE (vE + vO), weightedInner_add_left,
            weightedInner_comm w vO (vE + vO), weightedInner_add_left]
    _ = weightedNormSq w vE + weightedNormSq w vO := by
        rw [weightedInner_self, weightedInner_self, weightedInner_comm w vO vE, hortho]
        ring

/-- `m`-fold self-Khatri–Rao lifted matrix `(K_m A)_{α, i} = ∏ t : Fin m, A (α t) i`. -/
noncomputable def mfoldKhatriRao {d k : Type*} (m : ℕ) (A : Matrix d k ℝ) :
    Matrix (Fin m → d) k ℝ :=
  Matrix.of fun α i => ∏ t : Fin m, A (α t) i

/-- **Exact `m`-Fold Gram–Hadamard Power Law:**
`((K_m A)ᵀ * (K_m A))_{i, j} = ((Aᵀ * A)_{i, j})^m`. -/
theorem mfoldKhatriRao_gram_eq_hadamard_pow {d k : Type*} [Fintype d]
    (m : ℕ) (A : Matrix d k ℝ) (i j : k) :
    ((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i j = ((Aᵀ * A) i j) ^ m := by
  simp only [Matrix.mul_apply, Matrix.transpose_apply, mfoldKhatriRao, Matrix.of_apply]
  calc (∑ α : Fin m → d, (∏ t : Fin m, A (α t) i) * (∏ t : Fin m, A (α t) j))
      = ∑ α : Fin m → d, ∏ t : Fin m, (A (α t) i * A (α t) j) := by
        refine Finset.sum_congr rfl fun α _ => (Finset.prod_mul_distrib).symm
    _ = ∏ _t : Fin m, (∑ p : d, A p i * A p j) :=
        (Fintype.prod_sum (fun (_ : Fin m) (p : d) => A p i * A p j)).symm
    _ = (∑ p : d, A p i * A p j) ^ m := by
        simp [Finset.prod_const, Fintype.card_fin]

/-- **Welch Coherence `m`-Fold Gram Injectivity:**
if unit columns of `A` satisfy pairwise coherence `|⟨a_i, a_j⟩| ≤ μ` (`i ≠ j`) with
`(k - 1) * μ^m < 1`, then `(K_m A)ᵀ * K_m A` is strictly diagonally dominant and hence injective. -/
theorem welch_coherence_mfold_gram_injective {d k m : ℕ}
    (A : Matrix (Fin d) (Fin k) ℝ) (μ : ℝ)
    (hμ : 0 ≤ μ)
    (hunit : ∀ i : Fin k, (Aᵀ * A) i i = 1)
    (hcoh : ∀ i j : Fin k, i ≠ j → |(Aᵀ * A) i j| ≤ μ)
    (hwelch : ((k - 1 : ℕ) : ℝ) * μ ^ m < 1) :
    Function.Injective ((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A).mulVec := by
  intro u v huv
  have hsub : ((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) *ᵥ (u - v) = 0 := by
    rw [Matrix.mulVec_sub, huv, sub_self]
  suffices hz : u - v = 0 by exact sub_eq_zero.mp hz
  set w : Fin k → ℝ := u - v
  by_contra hne
  have hex : ∃ i₀ : Fin k, w i₀ ≠ 0 := by
    by_contra hall
    push Not at hall
    exact hne (funext hall)
  have hkpos : Nonempty (Fin k) := ⟨hex.choose⟩
  obtain ⟨i₀, _, hi₀max⟩ := Finset.exists_max_image (Finset.univ : Finset (Fin k))
    (fun i => |w i|) Finset.univ_nonempty
  have hw0 : 0 < |w i₀| := by
    rcases hex with ⟨j, hj⟩
    exact lt_of_lt_of_le (abs_pos.mpr hj) (hi₀max j (Finset.mem_univ j))
  have hrow := congrFun hsub i₀
  simp only [Matrix.mulVec, dotProduct, Pi.zero_apply] at hrow
  have hsplit :
      ((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i₀ i₀ * w i₀ +
        ∑ j ∈ Finset.univ.erase i₀,
          ((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i₀ j * w j = 0 := by
    have hadd := Finset.add_sum_erase (Finset.univ : Finset (Fin k))
      (fun j => ((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i₀ j * w j) (Finset.mem_univ i₀)
    exact hadd.trans hrow
  have hdiag : ((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i₀ i₀ = 1 := by
    rw [mfoldKhatriRao_gram_eq_hadamard_pow, hunit i₀, one_pow]
  rw [hdiag, one_mul] at hsplit
  have hwi₀_eq : w i₀ = -(∑ j ∈ Finset.univ.erase i₀,
      ((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i₀ j * w j) := by linarith
  have habs_le : |w i₀| ≤
      ∑ j ∈ Finset.univ.erase i₀,
        |((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i₀ j| * |w j| := by
    rw [hwi₀_eq, abs_neg]
    calc |∑ j ∈ Finset.univ.erase i₀,
            ((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i₀ j * w j|
        ≤ ∑ j ∈ Finset.univ.erase i₀,
            |((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i₀ j * w j| :=
          Finset.abs_sum_le_sum_abs _ _
      _ = ∑ j ∈ Finset.univ.erase i₀,
            |((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i₀ j| * |w j| := by
          refine Finset.sum_congr rfl fun j _ => abs_mul _ _
  have hoff : ∑ j ∈ Finset.univ.erase i₀,
      |((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i₀ j| * |w j| ≤
      ((k - 1 : ℕ) : ℝ) * μ ^ m * |w i₀| := by
    calc ∑ j ∈ Finset.univ.erase i₀,
            |((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i₀ j| * |w j|
        ≤ ∑ _j ∈ Finset.univ.erase i₀, (μ ^ m * |w i₀|) := by
          refine Finset.sum_le_sum fun j hj => ?_
          have hne_ji : i₀ ≠ j := (Finset.mem_erase.mp hj).1.symm
          have hg : |((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i₀ j| ≤ μ ^ m := by
            rw [mfoldKhatriRao_gram_eq_hadamard_pow, abs_pow]
            exact pow_le_pow_left₀ (abs_nonneg _) (hcoh i₀ j hne_ji) m
          have hwm : |w j| ≤ |w i₀| := hi₀max j (Finset.mem_univ j)
          exact mul_le_mul hg hwm (abs_nonneg _) (pow_nonneg hμ m)
      _ = ((Finset.univ.erase i₀).card : ℝ) * (μ ^ m * |w i₀|) := by
          rw [Finset.sum_const, nsmul_eq_mul]
      _ = ((k - 1 : ℕ) : ℝ) * μ ^ m * |w i₀| := by
          rw [Finset.card_erase_of_mem (Finset.mem_univ i₀), Finset.card_fin]
          ring
  have hlt : ((k - 1 : ℕ) : ℝ) * μ ^ m * |w i₀| < 1 * |w i₀| :=
    mul_lt_mul_of_pos_right hwelch hw0
  linarith

/-- **`Sym^m` Khatri–Rao Eigenform Trace Dictionary Injectivity:**
if `k` unit-normalized eigenform trace columns of `A : Matrix (Fin d) (Fin k) ℝ` satisfy pairwise
coherence `|(Aᵀ * A) i j| ≤ μ` with `(k - 1) * μ^m < 1`, then the `m`-fold Khatri–Rao lifted map
`mfoldKhatriRao m A` is itself injective (`ker = 0`), separating all `k` forms even when `k > d`. -/
theorem sym_m_eigenform_trace_dictionary_injective {d k m : ℕ}
    (A : Matrix (Fin d) (Fin k) ℝ) (μ : ℝ)
    (hμ : 0 ≤ μ)
    (hunit : ∀ i : Fin k, (Aᵀ * A) i i = 1)
    (hcoh : ∀ i j : Fin k, i ≠ j → |(Aᵀ * A) i j| ≤ μ)
    (hwelch : ((k - 1 : ℕ) : ℝ) * μ ^ m < 1) :
    Function.Injective (mfoldKhatriRao m A).mulVec := by
  have hgram := welch_coherence_mfold_gram_injective A μ hμ hunit hcoh hwelch
  intro u v huv
  apply hgram
  rw [← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec, huv]

/-- Kronecker sum `G₁ ⊗ I + I ⊗ G₂` over `ℤ`. -/
def kronSum {h₁ h₂ : ℕ}
    (G₁ : Matrix (Fin h₁) (Fin h₁) ℤ) (G₂ : Matrix (Fin h₂) (Fin h₂) ℤ) :
    Matrix (Fin h₁ × Fin h₂) (Fin h₁ × Fin h₂) ℤ :=
  Matrix.kroneckerMap (· * ·) G₁ (1 : Matrix (Fin h₂) (Fin h₂) ℤ) +
    Matrix.kroneckerMap (· * ·) (1 : Matrix (Fin h₁) (Fin h₁) ℤ) G₂

/-- Kronecker product `G₁ ⊗ G₂` over `ℤ`. -/
def kronProd {h₁ h₂ : ℕ}
    (G₁ : Matrix (Fin h₁) (Fin h₁) ℤ) (G₂ : Matrix (Fin h₂) (Fin h₂) ℤ) :
    Matrix (Fin h₁ × Fin h₂) (Fin h₁ × Fin h₂) ℤ :=
  Matrix.kroneckerMap (· * ·) G₁ G₂

/-- Tensor product vector `(v₁ ⊗ v₂)(i, j) = v₁ i * v₂ j`. -/
def vecKron {h₁ h₂ : ℕ} (v₁ : Fin h₁ → ℤ) (v₂ : Fin h₂ → ℤ) : Fin h₁ × Fin h₂ → ℤ :=
  fun p => v₁ p.1 * v₂ p.2

/-- Exact Kronecker product action on a pure tensor `(A ⊗ B)(v₁ ⊗ v₂) = (A v₁) ⊗ (B v₂)`. -/
theorem kronProd_mulVec_vecKron_general {h₁ h₂ : ℕ}
    (A : Matrix (Fin h₁) (Fin h₁) ℤ) (B : Matrix (Fin h₂) (Fin h₂) ℤ)
    (v₁ : Fin h₁ → ℤ) (v₂ : Fin h₂ → ℤ) :
    kronProd A B *ᵥ vecKron v₁ v₂ = vecKron (A *ᵥ v₁) (B *ᵥ v₂) := by
  ext ⟨i, j⟩
  simp only [kronProd, vecKron, Matrix.mulVec, dotProduct, Matrix.kroneckerMap_apply]
  rw [Fintype.sum_prod_type]
  calc ∑ a : Fin h₁, ∑ b : Fin h₂, A i a * B j b * (v₁ a * v₂ b)
      = ∑ a : Fin h₁, (A i a * v₁ a) * (∑ b : Fin h₂, B j b * v₂ b) := by
        refine Finset.sum_congr rfl fun a _ => ?_
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun b _ => by ring
    _ = (∑ a : Fin h₁, A i a * v₁ a) * (∑ b : Fin h₂, B j b * v₂ b) :=
        (Finset.sum_mul _ _ _).symm

/-- **Kronecker Commuting Pair, Joint Eigenvector & Multiplicative Norm:**
for any two integer matrices `G₁, G₂` with eigenvectors `G₁ v₁ = λ₁ v₁` and `G₂ v₂ = λ₂ v₂`:
1. `A₁ = G₁ ⊗ I + I ⊗ G₂` and `A₂ = G₁ ⊗ G₂` commute (`A₁ * A₂ = A₂ * A₁`);
2. `v₁ ⊗ v₂` is a simultaneous eigenvector with eigenvalues `λ₁ + λ₂` and `λ₁ * λ₂`;
3. `‖v₁ ⊗ v₂‖₂² = ‖v₁‖₂² * ‖v₂‖₂²`. -/
theorem kronecker_commuting_pair_norm_mul_and_eig {h₁ h₂ : ℕ}
    (G₁ : Matrix (Fin h₁) (Fin h₁) ℤ) (G₂ : Matrix (Fin h₂) (Fin h₂) ℤ)
    (v₁ : Fin h₁ → ℤ) (v₂ : Fin h₂ → ℤ) (lam₁ lam₂ : ℤ)
    (h1 : G₁ *ᵥ v₁ = lam₁ • v₁) (h2 : G₂ *ᵥ v₂ = lam₂ • v₂) :
    kronSum G₁ G₂ * kronProd G₁ G₂ = kronProd G₁ G₂ * kronSum G₁ G₂ ∧
      kronSum G₁ G₂ *ᵥ vecKron v₁ v₂ = (lam₁ + lam₂) • vecKron v₁ v₂ ∧
      kronProd G₁ G₂ *ᵥ vecKron v₁ v₂ = (lam₁ * lam₂) • vecKron v₁ v₂ ∧
      (∑ p : Fin h₁ × Fin h₂, (vecKron v₁ v₂ p) ^ 2) =
        (∑ i : Fin h₁, (v₁ i) ^ 2) * (∑ j : Fin h₂, (v₂ j) ^ 2) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · unfold kronSum kronProd
    rw [add_mul, mul_add,
        ← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul,
        ← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul,
        Matrix.one_mul, Matrix.mul_one, Matrix.one_mul, Matrix.mul_one]
  · unfold kronSum
    rw [Matrix.add_mulVec]
    have hA := kronProd_mulVec_vecKron_general G₁ 1 v₁ v₂
    have hB := kronProd_mulVec_vecKron_general 1 G₂ v₁ v₂
    unfold kronProd at hA hB
    rw [hA, hB, h1, h2, Matrix.one_mulVec, Matrix.one_mulVec]
    ext ⟨i, j⟩
    simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul, vecKron]
    ring
  · rw [kronProd_mulVec_vecKron_general, h1, h2]
    ext ⟨i, j⟩
    simp only [Pi.smul_apply, smul_eq_mul, vecKron]
    ring
  · rw [Fintype.sum_prod_type]
    calc ∑ i : Fin h₁, ∑ j : Fin h₂, (vecKron v₁ v₂ (i, j)) ^ 2
        = ∑ i : Fin h₁, (v₁ i) ^ 2 * ∑ j : Fin h₂, (v₂ j) ^ 2 := by
          refine Finset.sum_congr rfl fun i _ => ?_
          rw [Finset.mul_sum]
          refine Finset.sum_congr rfl fun j _ => by
            dsimp only [vecKron]
            ring
      _ = (∑ i : Fin h₁, (v₁ i) ^ 2) * (∑ j : Fin h₂, (v₂ j) ^ 2) :=
          (Finset.sum_mul _ _ _).symm

/-- **Kronecker Perron Spectral-Gap Leakage:**
if `G₁` is `d₁`-regular (`G₁ *ᵥ 1 = d₁ • 1`) and `G₂ *ᵥ u = μ • u`, then `1 ⊗ u` is a joint
eigenvector of `(A₁, A₂)` with eigenvalues `(d₁ + μ, d₁ * μ)`; whenever `d₁² μ² > 4 (d₁ d₂ - 1)`,
the Kronecker product `G₁ ⊗ G₂` escapes the `(d₁ d₂)`-regular Ramanujan spectral bound. -/
theorem kronecker_perron_leakage_breaks_ramanujan {h₁ h₂ : ℕ}
    (G₁ : Matrix (Fin h₁) (Fin h₁) ℤ) (G₂ : Matrix (Fin h₂) (Fin h₂) ℤ)
    (d₁ d₂ μ : ℤ) (u : Fin h₂ → ℤ)
    (hreg : G₁ *ᵥ (fun _ => (1 : ℤ)) = d₁ • (fun _ => (1 : ℤ)))
    (hu : G₂ *ᵥ u = μ • u)
    (hgap : 4 * (d₁ * d₂ - 1) < d₁ ^ 2 * μ ^ 2) :
    kronSum G₁ G₂ *ᵥ vecKron (fun _ => (1 : ℤ)) u =
        (d₁ + μ) • vecKron (fun _ => (1 : ℤ)) u ∧
      kronProd G₁ G₂ *ᵥ vecKron (fun _ => (1 : ℤ)) u =
        (d₁ * μ) • vecKron (fun _ => (1 : ℤ)) u ∧
      (4 * ((d₁ : ℝ) * (d₂ : ℝ) - 1) < ((d₁ * μ : ℤ) : ℝ) ^ 2) := by
  have hkr := kronecker_commuting_pair_norm_mul_and_eig G₁ G₂ (fun _ => (1 : ℤ)) u d₁ μ hreg hu
  refine ⟨hkr.2.1, hkr.2.2.1, ?_⟩
  have hcast : (4 * (d₁ * d₂ - 1) : ℝ) < ((d₁ ^ 2 * μ ^ 2 : ℤ) : ℝ) := by
    exact_mod_cast hgap
  push_cast at hcast ⊢
  nlinarith

end ParityKhatriRaoAndKroneckerLeakage

/-! ## Part III — Discrete `2 × 2` Square Holonomy, CM Galois–Frobenius Wronskians & Cubic Siegel Cross-Ratios -/

section HodgeSquareHolonomyBridge

/-- A directed multigraph with vertex type `V`, edge type `E`, and incidence maps `src`, `tgt`. -/
structure DirGraph (V E : Type*) where
  src : E → V
  tgt : E → V

/-- Discrete 0-to-1 coboundary (graph gradient): `(d₀ φ)(e) = φ(tgt e) - φ(src e)`. -/
def d0 {V E : Type*} (G : DirGraph V E) (φ : V → ℝ) (e : E) : ℝ :=
  φ (G.tgt e) - φ (G.src e)

/-- A 1-cochain `ω : E → ℝ` is exact if it is the coboundary of some 0-cochain `φ : V → ℝ`. -/
def IsExact {V E : Type*} (G : DirGraph V E) (ω : E → ℝ) : Prop :=
  ∃ φ : V → ℝ, ω = d0 G φ

/-- Signed evaluation of a 1-cochain `ω` on an oriented step. -/
def stepEval {E : Type*} (ω : E → ℝ) (s : E × Bool) : ℝ :=
  if s.2 then ω s.1 else -ω s.1

/-- Line integral / circulation `∮_w ω` of a 1-cochain `ω` along an oriented walk `w`. -/
def walkSum {E : Type*} (ω : E → ℝ) : List (E × Bool) → ℝ
  | [] => 0
  | s :: ws => stepEval ω s + walkSum ω ws

/-- The directed 4-cycle graph on the `2 × 2` square:
`0 : (0,0) → (0,1)`, `1 : (0,1) → (1,1)`, `2 : (1,1) → (1,0)`, `3 : (1,0) → (0,0)`. -/
def squareGraph : DirGraph (Fin 2 × Fin 2) (Fin 4) where
  src
    | ⟨0, _⟩ => (0, 0)
    | ⟨1, _⟩ => (0, 1)
    | ⟨2, _⟩ => (1, 1)
    | ⟨3, _⟩ => (1, 0)
  tgt
    | ⟨0, _⟩ => (0, 1)
    | ⟨1, _⟩ => (1, 1)
    | ⟨2, _⟩ => (1, 0)
    | ⟨3, _⟩ => (0, 0)

/-- The canonical closed 4-cycle `(0,0) → (0,1) → (1,1) → (1,0) → (0,0)`. -/
def squareCycle : List (Fin 4 × Bool) :=
  [(0, true), (1, true), (2, true), (3, true)]

/-- Alternating 1-cochain on the `2 × 2` square 4-cycle induced by `h : Fin 2 → Fin 2 → ℝ`. -/
def squareCochain (h : Fin 2 → Fin 2 → ℝ) : Fin 4 → ℝ
  | ⟨0, _⟩ => h 0 0
  | ⟨1, _⟩ => -h 0 1
  | ⟨2, _⟩ => h 1 1
  | ⟨3, _⟩ => -h 1 0

/-- The 4-cycle residue equals the alternating four-corner interaction. -/
theorem squareCycle_residue_eq_four_corner (h : Fin 2 → Fin 2 → ℝ) :
    walkSum (squareCochain h) squareCycle = h 1 1 - h 0 1 - h 1 0 + h 0 0 := by
  simp only [squareCycle, walkSum, stepEval, ↓reduceIte, squareCochain]
  ring

/-- Explicit 0-cochain potential witnessing that every additive field `l i + r j` is exact. -/
def additiveSquarePotential (l r : Fin 2 → ℝ) : Fin 2 × Fin 2 → ℝ
  | (0, 0) => 0
  | (0, 1) => l 0 + r 0
  | (1, 1) => r 0 - r 1
  | (1, 0) => l 1 + r 0

theorem additive_squareCochain_exact (l r : Fin 2 → ℝ) :
    IsExact squareGraph (squareCochain (fun i j => l i + r j)) := by
  refine ⟨additiveSquarePotential l r, ?_⟩
  funext e
  fin_cases e <;> simp [squareCochain, d0, squareGraph, additiveSquarePotential] <;> ring

/-- Quantitative `L²` obstruction on the `2 × 2` square: any additive approximation `l i + r j`
pays squared error at least `(h 1 1 - h 0 1 - h 1 0 + h 0 0)² / 4`. -/
theorem squareCochain_min_l2_lower (h : Fin 2 → Fin 2 → ℝ) (l r : Fin 2 → ℝ) :
    (h 1 1 - h 0 1 - h 1 0 + h 0 0) ^ 2 / 4 ≤
      (h 0 0 - (l 0 + r 0)) ^ 2 + (h 0 1 - (l 0 + r 1)) ^ 2 +
      (h 1 0 - (l 1 + r 0)) ^ 2 + (h 1 1 - (l 1 + r 1)) ^ 2 := by
  set a := h 0 0 - (l 0 + r 0)
  set b := -(h 0 1 - (l 0 + r 1))
  set c := h 1 1 - (l 1 + r 1)
  set d := -(h 1 0 - (l 1 + r 0))
  have hsum : h 1 1 - h 0 1 - h 1 0 + h 0 0 = a + b + c + d := by
    dsimp [a, b, c, d]; ring
  rw [hsum]
  have hsq : (h 0 0 - (l 0 + r 0)) ^ 2 + (h 0 1 - (l 0 + r 1)) ^ 2 +
      (h 1 0 - (l 1 + r 0)) ^ 2 + (h 1 1 - (l 1 + r 1)) ^ 2 =
      a ^ 2 + b ^ 2 + c ^ 2 + d ^ 2 := by
    dsimp [a, b, c, d]; ring
  rw [hsq]
  nlinarith [sq_nonneg (a - b), sq_nonneg (a - c), sq_nonneg (a - d),
    sq_nonneg (b - c), sq_nonneg (b - d), sq_nonneg (c - d)]

/-- **Discrete Hodge `2 × 2` Square Holonomy Unification:**
1. Any additively separable vertical jet-plus-twist gauge `h_vert i j = jetWeight i + twistShift j`
   induces an exact 1-cochain on `squareGraph` with vanishing 4-cycle residue.
2. The per-place logarithmic-differential switch `h_can` (`m (L_a + L_b)` at `i = 0` vs `-2 m L_c`
   and `-m L_c` at `i = 1`) carries 4-cycle residue `m L_c` and forces every additive gauge
   `l i + r j` to pay squared `L²` error at least `(m L_c)² / 4`.
3. The Habiro–Wronskian `(q = 1 vs q = -ω_p) × (log|D|, log|Q̃|)` square carries 4-cycle residue
   `log_Q_cyc + log_abc_div_R - log_R_pair`. -/
theorem hodge_square_holonomy_unifies_vertical_gauge_canonicalLe_and_habiro_excess
    (jetWeight twistShift l r : Fin 2 → ℝ) (m : ℕ)
    (L_a L_b L_c log_abc_div_R log_R_pair log_Q_cyc : ℝ) :
    let h_vert : Fin 2 → Fin 2 → ℝ := fun i j => jetWeight i + twistShift j
    let h_can : Fin 2 → Fin 2 → ℝ := fun i j =>
      if i = 0 then (m : ℝ) * (L_a + L_b)
      else if j = 0 then -2 * (m : ℝ) * L_c else -(m : ℝ) * L_c
    let h_hab : Fin 2 → Fin 2 → ℝ := fun i j =>
      if i = 0 then (if j = 0 then log_abc_div_R else log_R_pair)
      else (if j = 0 then 0 else log_Q_cyc)
    IsExact squareGraph (squareCochain h_vert) ∧
      walkSum (squareCochain h_vert) squareCycle = 0 ∧
      walkSum (squareCochain h_can) squareCycle = (m : ℝ) * L_c ∧
      ((m : ℝ) * L_c) ^ 2 / 4 ≤
        (h_can 0 0 - (l 0 + r 0)) ^ 2 + (h_can 0 1 - (l 0 + r 1)) ^ 2 +
          (h_can 1 0 - (l 1 + r 0)) ^ 2 + (h_can 1 1 - (l 1 + r 1)) ^ 2 ∧
      walkSum (squareCochain h_hab) squareCycle = log_Q_cyc + log_abc_div_R - log_R_pair := by
  intro h_vert h_can h_hab
  have hex_vert : IsExact squareGraph (squareCochain h_vert) :=
    additive_squareCochain_exact jetWeight twistShift
  have hres_vert : walkSum (squareCochain h_vert) squareCycle = 0 := by
    rw [squareCycle_residue_eq_four_corner]
    dsimp [h_vert]
    ring
  have hres_can_raw : h_can 1 1 - h_can 0 1 - h_can 1 0 + h_can 0 0 = (m : ℝ) * L_c := by
    have h01 : (1 : Fin 2) ≠ 0 := by decide
    simp only [h_can, h01, ↓reduceIte]
    ring
  have hres_can : walkSum (squareCochain h_can) squareCycle = (m : ℝ) * L_c := by
    rw [squareCycle_residue_eq_four_corner, hres_can_raw]
  have hl2_can : ((m : ℝ) * L_c) ^ 2 / 4 ≤
      (h_can 0 0 - (l 0 + r 0)) ^ 2 + (h_can 0 1 - (l 0 + r 1)) ^ 2 +
        (h_can 1 0 - (l 1 + r 0)) ^ 2 + (h_can 1 1 - (l 1 + r 1)) ^ 2 := by
    have hlow := squareCochain_min_l2_lower h_can l r
    rwa [hres_can_raw] at hlow
  have hres_hab : walkSum (squareCochain h_hab) squareCycle =
      log_Q_cyc + log_abc_div_R - log_R_pair := by
    have h01 : (1 : Fin 2) ≠ 0 := by decide
    rw [squareCycle_residue_eq_four_corner]
    simp only [h_hab, h01, ↓reduceIte]
    ring
  exact ⟨hex_vert, hres_vert, hres_can, hl2_can, hres_hab⟩

end HodgeSquareHolonomyBridge

section GaloisWronskianAndCubicSiegel

/-- **Horizontal Arakelov Shtuka Datum (Non-Tautological Raw Invariants Only):**
Records the numerical invariants of a rank-2 Arakelov bundle equipped with a horizontal
modification over `k` finite places of norms `legNorms i ≥ 1` and a non-vanishing integral
intersection determinant `intersectionDet ≥ 1`. No slope inequality is baked into the record. -/
structure HorizontalArakelovShtuka (k : ℕ) where
  baseDegree : ℝ
  hnMaxSlope : ℝ
  archimedeanShift : ℝ
  legNorms : Fin k → ℝ
  intersectionDet : ℝ
  baseDegree_pos : 0 < baseDegree
  legNorms_ge_one : ∀ i : Fin k, 1 ≤ legNorms i
  intersectionDet_ge_one : 1 ≤ intersectionDet

/-- Product-formula log-volume admissibility of a horizontal Arakelov shtuka modification on a
unimodular rank-2 bundle (`-2 * μ(L)` from pairing `L` against its quotient of slope `-μ(L)`). -/
def HorizontalArakelovShtuka.IsProductFormulaAdmissible {k : ℕ}
    (S : HorizontalArakelovShtuka k) : Prop :=
  Real.log S.intersectionDet ≤
    S.baseDegree * (-2 * S.hnMaxSlope + S.archimedeanShift) +
      ∑ i : Fin k, Real.log (S.legNorms i)

/-- **Concrete CM Galois–Frobenius Wronskian Inert/Ramified Collapse & `HorizontalArakelovShtuka` Inhabitation:**
1. *Carry-free 3-way symmetry:* `a σ(a + b) - (a + b) σ(a) = a σ(b) - b σ(a)`.
2. *Simultaneous `σ`-invariant ideal absorption:* if `I_a, I_b, I_c` are `σ`-invariant ideals with
   `a ∈ I_a`, `b ∈ I_b`, `a + b ∈ I_c`, then `a σ(b) - b σ(a) ∈ I_a ⊓ I_b ⊓ I_c`.
3. *Exact CM norm cancellation:* cancelling `Na * Nb` between
   `(Na / Na_sp)(Nb / Nb_sp)(Nc / Nc_sp) ≤ NW` and `NW ≤ 2^d Na Nb` yields
   `Nc ≤ 2^d Na_sp Nb_sp Nc_sp` (`Nc ≤ 2^d` when all prime factors are inert/ramified) and
   constructively inhabits `HorizontalArakelovShtuka.IsProductFormulaAdmissible`. -/
theorem cm_galois_wronskian_inert_ramified_collapse_and_shtuka_inhabitation
    {R : Type} [CommRing R] (σ : R →+* R) (I_a I_b I_c : Ideal R) (a b : R)
    (hIa : ∀ x ∈ I_a, σ x ∈ I_a) (hIb : ∀ x ∈ I_b, σ x ∈ I_b) (hIc : ∀ x ∈ I_c, σ x ∈ I_c)
    (ha : a ∈ I_a) (hb : b ∈ I_b) (hc : a + b ∈ I_c)
    (d : ℕ) (Na Nb Nc Na_sp Nb_sp Nc_sp NW : ℝ)
    (hd : 0 < d) (hNa : 0 < Na) (hNb : 0 < Nb) (hNc : 0 < Nc)
    (hNa_sp : 1 ≤ Na_sp) (hNb_sp : 1 ≤ Nb_sp) (hNc_sp : 1 ≤ Nc_sp)
    (hdiv : (Na / Na_sp) * (Nb / Nb_sp) * (Nc / Nc_sp) ≤ NW)
    (harch : NW ≤ (2 : ℝ) ^ d * Na * Nb) :
    (a * σ (a + b) - (a + b) * σ a = a * σ b - b * σ a) ∧
      (a * σ b - b * σ a ∈ I_a ⊓ I_b ⊓ I_c) ∧
      (Nc ≤ (2 : ℝ) ^ d * Na_sp * Nb_sp * Nc_sp) ∧
      (∃ S : HorizontalArakelovShtuka 3,
        S.baseDegree = (d : ℝ) ∧
        S.hnMaxSlope = Real.log Nc / (2 * (d : ℝ)) ∧
        S.archimedeanShift = Real.log 2 ∧
        S.IsProductFormulaAdmissible) := by
  have hsymm : a * σ (a + b) - (a + b) * σ a = a * σ b - b * σ a := by
    rw [map_add]
    ring
  have hmem_a : a * σ b - b * σ a ∈ I_a :=
    I_a.sub_mem (I_a.mul_mem_right (σ b) ha) (I_a.mul_mem_left b (hIa a ha))
  have hmem_b : a * σ b - b * σ a ∈ I_b :=
    I_b.sub_mem (I_b.mul_mem_left a (hIb b hb)) (I_b.mul_mem_right (σ a) hb)
  have hmem_c : a * σ b - b * σ a ∈ I_c := by
    rw [← hsymm]
    exact I_c.sub_mem (I_c.mul_mem_left a (hIc (a + b) hc)) (I_c.mul_mem_right (σ a) hc)
  have hNa_sp_pos : 0 < Na_sp := lt_of_lt_of_le zero_lt_one hNa_sp
  have hNb_sp_pos : 0 < Nb_sp := lt_of_lt_of_le zero_lt_one hNb_sp
  have hNc_sp_pos : 0 < Nc_sp := lt_of_lt_of_le zero_lt_one hNc_sp
  have hsp_pos : 0 < Na_sp * Nb_sp * Nc_sp := by positivity
  have hNaNb_pos : 0 < Na * Nb := mul_pos hNa hNb
  have hchain : (Na / Na_sp) * (Nb / Nb_sp) * (Nc / Nc_sp) ≤ (2 : ℝ) ^ d * Na * Nb :=
    le_trans hdiv harch
  have hNc_bound : Nc ≤ (2 : ℝ) ^ d * Na_sp * Nb_sp * Nc_sp := by
    have hmul_sp := mul_le_mul_of_nonneg_right hchain (le_of_lt hsp_pos)
    have hlhs : (Na / Na_sp) * (Nb / Nb_sp) * (Nc / Nc_sp) * (Na_sp * Nb_sp * Nc_sp) =
        Nc * (Na * Nb) := by
      field_simp [ne_of_gt hNa_sp_pos, ne_of_gt hNb_sp_pos, ne_of_gt hNc_sp_pos]
    have hrhs : (2 : ℝ) ^ d * Na * Nb * (Na_sp * Nb_sp * Nc_sp) =
        ((2 : ℝ) ^ d * Na_sp * Nb_sp * Nc_sp) * (Na * Nb) := by ring
    rw [hlhs, hrhs] at hmul_sp
    exact le_of_mul_le_mul_right hmul_sp hNaNb_pos
  refine ⟨hsymm, ⟨⟨hmem_a, hmem_b⟩, hmem_c⟩, hNc_bound, ?_⟩
  set inv_prod : ℝ := (Na / Na_sp) * (Nb / Nb_sp) * (Nc / Nc_sp)
  have hinv_pos : 0 < inv_prod := by
    dsimp [inv_prod]
    positivity
  set det_int : ℝ := NW / inv_prod
  have hdet_ge : 1 ≤ det_int := (one_le_div hinv_pos).mpr hdiv
  have hdet_pos : 0 < det_int := lt_of_lt_of_le zero_lt_one hdet_ge
  let legVec : Fin 3 → ℝ := ![Na_sp, Nb_sp, Nc_sp]
  have hlegs_ge : ∀ i : Fin 3, 1 ≤ legVec i := by
    intro i
    fin_cases i <;> simpa [legVec]
  have hd_pos : (0 : ℝ) < (d : ℝ) := Nat.cast_pos.mpr hd
  let S_cm : HorizontalArakelovShtuka 3 := {
    baseDegree := (d : ℝ)
    hnMaxSlope := Real.log Nc / (2 * (d : ℝ))
    archimedeanShift := Real.log 2
    legNorms := legVec
    intersectionDet := det_int
    baseDegree_pos := hd_pos
    legNorms_ge_one := hlegs_ge
    intersectionDet_ge_one := hdet_ge
  }
  refine ⟨S_cm, rfl, rfl, rfl, ?_⟩
  unfold HorizontalArakelovShtuka.IsProductFormulaAdmissible
  dsimp [S_cm]
  have hdet_le : det_int ≤ ((2 : ℝ) ^ d * Na_sp * Nb_sp * Nc_sp) / Nc := by
    dsimp [det_int, inv_prod]
    rw [div_le_iff₀ hinv_pos]
    have heq : (((2 : ℝ) ^ d * Na_sp * Nb_sp * Nc_sp) / Nc) *
        ((Na / Na_sp) * (Nb / Nb_sp) * (Nc / Nc_sp)) = (2 : ℝ) ^ d * Na * Nb := by
      field_simp [ne_of_gt hNc, ne_of_gt hNa_sp_pos, ne_of_gt hNb_sp_pos, ne_of_gt hNc_sp_pos]
    rw [heq]
    exact harch
  have hlog_le : Real.log det_int ≤ Real.log (((2 : ℝ) ^ d * Na_sp * Nb_sp * Nc_sp) / Nc) :=
    Real.log_le_log hdet_pos hdet_le
  have hnum_pos : 0 < (2 : ℝ) ^ d * Na_sp * Nb_sp * Nc_sp := by positivity
  have hlog_expand : Real.log (((2 : ℝ) ^ d * Na_sp * Nb_sp * Nc_sp) / Nc) =
      (d : ℝ) * Real.log 2 + Real.log Na_sp + Real.log Nb_sp + Real.log Nc_sp - Real.log Nc := by
    rw [Real.log_div (ne_of_gt hnum_pos) (ne_of_gt hNc),
      Real.log_mul (by positivity) (ne_of_gt hNc_sp_pos),
      Real.log_mul (by positivity) (ne_of_gt hNb_sp_pos),
      Real.log_mul (by positivity) (ne_of_gt hNa_sp_pos),
      Real.log_pow]
  have hsum3 : (∑ i : Fin 3, Real.log (legVec i)) =
      Real.log Na_sp + Real.log Nb_sp + Real.log Nc_sp := by
    rw [Fin.sum_univ_three]
    simp [legVec, add_assoc]
  have hbase_cancel : (d : ℝ) * (-2 * (Real.log Nc / (2 * (d : ℝ))) + Real.log 2) =
      -Real.log Nc + (d : ℝ) * Real.log 2 := by
    field_simp [ne_of_gt hd_pos]
  rw [hsum3, hbase_cancel]
  linarith

/-- **Constant-`1` Brahmagupta Global Galois–Wronskian Norm Bound & Auxiliary-Basis `4/b² × b²` Completion:**
1. For any ring endomorphism `σ` permuting complex place norms along `π : Φ ≃ Φ`,
   `∏_φ ‖τ_φ(a) τ_φ(σ b) - τ_φ(b) τ_φ(σ a)‖ ≤ ∏_φ (‖τ_φ(a)‖² + ‖τ_φ(b)‖²)`.
2. Completing `n ≥ (1 - 4/b²) d_T` short forms to `d_T = n + n'` with `n'` auxiliary forms of cost
   `2 x₁² b² + b` incurs total cost at most `d_T (8 x₁² + 4 / b)`. -/
theorem galois_wronskian_brahmagupta_global_norm_and_longforms_completion
    {R Φ : Type} [CommRing R] [Fintype Φ] (σ : R →+* R) (τ : Φ → R → ℂ) (π : Φ ≃ Φ)
    (hperm : ∀ (φ : Φ) (x : R), ‖τ φ (σ x)‖ = ‖τ (π φ) x‖) (a b : R)
    (d_T n n' : ℕ) (b_scale x1 : ℝ) (hb_pos : 0 < b_scale) (hdim : d_T = n + n')
    (hspan : (1 - 4 / b_scale ^ 2) * (d_T : ℝ) ≤ (n : ℝ)) :
    (∏ φ : Φ, ‖τ φ a * τ φ (σ b) - τ φ b * τ φ (σ a)‖ ≤
      ∏ φ : Φ, (‖τ φ a‖ ^ 2 + ‖τ φ b‖ ^ 2)) ∧
    ((n' : ℝ) * (2 * x1 ^ 2 * b_scale ^ 2 + b_scale) ≤
      (d_T : ℝ) * (8 * x1 ^ 2 + 4 / b_scale)) := by
  refine ⟨?_, ?_⟩
  · have hlocal_sq : ∀ φ : Φ,
        ‖τ φ a * τ φ (σ b) - τ φ b * τ φ (σ a)‖ ^ 2 ≤
          (‖τ φ a‖ ^ 2 + ‖τ φ b‖ ^ 2) * (‖τ (π φ) a‖ ^ 2 + ‖τ (π φ) b‖ ^ 2) := by
      intro φ
      have htri : ‖τ φ a * τ φ (σ b) - τ φ b * τ φ (σ a)‖ ≤
          ‖τ φ a‖ * ‖τ (π φ) b‖ + ‖τ φ b‖ * ‖τ (π φ) a‖ := by
        calc
          ‖τ φ a * τ φ (σ b) - τ φ b * τ φ (σ a)‖
              ≤ ‖τ φ a * τ φ (σ b)‖ + ‖τ φ b * τ φ (σ a)‖ := norm_sub_le _ _
          _ = ‖τ φ a‖ * ‖τ φ (σ b)‖ + ‖τ φ b‖ * ‖τ φ (σ a)‖ := by rw [norm_mul, norm_mul]
          _ = ‖τ φ a‖ * ‖τ (π φ) b‖ + ‖τ φ b‖ * ‖τ (π φ) a‖ := by rw [hperm φ b, hperm φ a]
      have hsq1 : ‖τ φ a * τ φ (σ b) - τ φ b * τ φ (σ a)‖ ^ 2 ≤
          (‖τ φ a‖ * ‖τ (π φ) b‖ + ‖τ φ b‖ * ‖τ (π φ) a‖) ^ 2 :=
        pow_le_pow_left₀ (norm_nonneg _) htri 2
      have hcs : (‖τ φ a‖ * ‖τ (π φ) b‖ + ‖τ φ b‖ * ‖τ (π φ) a‖) ^ 2 ≤
          (‖τ φ a‖ ^ 2 + ‖τ φ b‖ ^ 2) * (‖τ (π φ) a‖ ^ 2 + ‖τ (π φ) b‖ ^ 2) := by
        nlinarith [sq_nonneg (‖τ φ a‖ * ‖τ (π φ) a‖ - ‖τ φ b‖ * ‖τ (π φ) b‖)]
      exact le_trans hsq1 hcs
    set P_lhs : ℝ := ∏ φ : Φ, ‖τ φ a * τ φ (σ b) - τ φ b * τ φ (σ a)‖
    set P_rhs : ℝ := ∏ φ : Φ, (‖τ φ a‖ ^ 2 + ‖τ φ b‖ ^ 2)
    have hP_lhs_nonneg : 0 ≤ P_lhs := Finset.prod_nonneg (fun _ _ => norm_nonneg _)
    have hP_rhs_nonneg : 0 ≤ P_rhs := Finset.prod_nonneg (fun _ _ => by positivity)
    have hprod_sq : P_lhs ^ 2 ≤ P_rhs ^ 2 := by
      calc
        P_lhs ^ 2 = ∏ φ : Φ, ‖τ φ a * τ φ (σ b) - τ φ b * τ φ (σ a)‖ ^ 2 :=
          (Finset.prod_pow _ 2 _).symm
        _ ≤ ∏ φ : Φ, ((‖τ φ a‖ ^ 2 + ‖τ φ b‖ ^ 2) * (‖τ (π φ) a‖ ^ 2 + ‖τ (π φ) b‖ ^ 2)) :=
          Finset.prod_le_prod (fun _ _ => sq_nonneg _) (fun φ _ => hlocal_sq φ)
        _ = P_rhs * ∏ φ : Φ, (‖τ (π φ) a‖ ^ 2 + ‖τ (π φ) b‖ ^ 2) := Finset.prod_mul_distrib
        _ = P_rhs * P_rhs := by
          rw [Equiv.prod_comp π (fun φ => ‖τ φ a‖ ^ 2 + ‖τ φ b‖ ^ 2)]
        _ = P_rhs ^ 2 := (sq P_rhs).symm
    nlinarith
  · have hb_ne : b_scale ≠ 0 := ne_of_gt hb_pos
    have hdimR : (d_T : ℝ) = (n : ℝ) + (n' : ℝ) := by exact_mod_cast hdim
    have hn'_le : (n' : ℝ) ≤ (4 / b_scale ^ 2) * (d_T : ℝ) := by linarith
    have hcost_nonneg : 0 ≤ 2 * x1 ^ 2 * b_scale ^ 2 + b_scale := by positivity
    calc
      (n' : ℝ) * (2 * x1 ^ 2 * b_scale ^ 2 + b_scale)
          ≤ ((4 / b_scale ^ 2) * (d_T : ℝ)) * (2 * x1 ^ 2 * b_scale ^ 2 + b_scale) :=
            mul_le_mul_of_nonneg_right hn'_le hcost_nonneg
      _ = (d_T : ℝ) * (8 * x1 ^ 2 + 4 / b_scale) := by
            field_simp [hb_ne]
            ring

/-- **Cubic 3-Root Siegel Cross-Ratio Identity & Squarefree `abc ⟹` Effective Irrationality Exponent Transfer:**
1. Over any commutative ring `R`, `(α₃ - α₁)(x - y α₂) + (α₂ - α₃)(x - y α₁) = (α₂ - α₁)(x - y α₃)`.
2. Any linear `abc` inequality `h_x ≤ A · rad_K + B` (`A > 0`) on the resulting cross-ratio (where
   `h_x ≥ log_y - C₀` and `rad_K ≤ (3 - κ) log_y + C₁`, even when `x, y, y³ f(x/y)` are squarefree)
   bounds `(κ - (3 - 1 / A)) log_y ≤ (B + A C₁ + C₀) / A`. -/
theorem cubic_siegel_cross_ratio_squarefree_abc_and_roth_exponent_reduction
    {R : Type} [CommRing R] (α₁ α₂ α₃ x y : R)
    (A B C₀ C₁ h_x rad_K log_y kappa : ℝ)
    (hA : 0 < A) (_hy : 0 < log_y)
    (hh : log_y - C₀ ≤ h_x) (hrad : rad_K ≤ (3 - kappa) * log_y + C₁)
    (habc : h_x ≤ A * rad_K + B) :
    ((α₃ - α₁) * (x - y * α₂) + (α₂ - α₃) * (x - y * α₁) = (α₂ - α₁) * (x - y * α₃)) ∧
      (kappa - (3 - 1 / A)) * log_y ≤ (B + A * C₁ + C₀) / A := by
  have hA_ne : A ≠ 0 := ne_of_gt hA
  refine ⟨by ring, ?_⟩
  have hArad : A * rad_K ≤ A * ((3 - kappa) * log_y + C₁) :=
    mul_le_mul_of_nonneg_left hrad (le_of_lt hA)
  have hmul : ((kappa - (3 - 1 / A)) * log_y) * A ≤ ((B + A * C₁ + C₀) / A) * A := by
    have hl : ((kappa - (3 - 1 / A)) * log_y) * A = (A * kappa - (3 * A - 1)) * log_y := by
      field_simp [hA_ne]
    have hr : ((B + A * C₁ + C₀) / A) * A = B + A * C₁ + C₀ := div_mul_cancel₀ _ hA_ne
    linarith
  exact le_of_mul_le_mul_right hmul hA

end GaloisWronskianAndCubicSiegel

/-! ## Part IV — Reduced Habiro–Wronskian Quotient `Q̃_{a,b}(q)`, Composite-`2p` Cyclotomic Floor, Prime-Power `p^e` Resonance & Higham Flip -/

section HabiroQFrobeniusCore

/-- Concrete `q`-integer `[n]_q = ∑ k < n, X^k ∈ ℤ[X]`. -/
noncomputable def qInt (n : ℕ) : ℤ[X] :=
  ∑ k ∈ Finset.range n, (X : ℤ[X]) ^ k

/-- Exact Frobenius ring endomorphism `φ_m : ℤ[X] →+* ℤ[X]` sending `X ↦ X^m`. -/
noncomputable def qFrob (m : ℕ) : ℤ[X] →+* ℤ[X] :=
  Polynomial.eval₂RingHom Polynomial.C ((X : ℤ[X]) ^ m)

@[simp] theorem qFrob_C (m : ℕ) (c : ℤ) : qFrob m (C c) = C c := by
  simp [qFrob]

@[simp] theorem qFrob_X (m : ℕ) : qFrob m X = X ^ m := by
  simp [qFrob]

@[simp] theorem qFrob_X_pow (m k : ℕ) : qFrob m (X ^ k) = X ^ (m * k) := by
  rw [map_pow, qFrob_X, ← pow_mul]

theorem qFrob_comp (m n : ℕ) (f : ℤ[X]) :
    qFrob m (qFrob n f) = qFrob (m * n) f := by
  change ((qFrob m).comp (qFrob n)) f = qFrob (m * n) f
  congr 1
  ext
  · simp
  · simp [pow_mul]

@[simp] theorem qInt_eval_one (n : ℕ) : (qInt n).eval 1 = (n : ℤ) := by
  simp [qInt, eval_finsetSum]

theorem qInt_deriv_eval_one (n : ℕ) :
    2 * (Polynomial.derivative (qInt n)).eval 1 = (n : ℤ) * ((n : ℤ) - 1) := by
  induction n with
  | zero => simp [qInt]
  | succ k ih =>
      have hstep : qInt (k + 1) = qInt k + X ^ k := by
        simp [qInt, Finset.sum_range_succ]
      rw [hstep, map_add, Polynomial.eval_add, Polynomial.derivative_X_pow,
        Polynomial.eval_mul, Polynomial.eval_C, Polynomial.eval_pow, Polynomial.eval_X,
        one_pow, mul_one]
      push_cast
      linarith

theorem X_sub_one_mul_qInt (n : ℕ) :
    (X - 1 : ℤ[X]) * qInt n = X ^ n - 1 := by
  unfold qInt
  rw [mul_comm]
  exact geom_sum_mul (X : ℤ[X]) n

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

theorem qInt_abc_lift (a b : ℕ) :
    qInt a + (X : ℤ[X]) ^ a * qInt b = qInt (a + b) := by
  unfold qInt
  rw [Finset.sum_range_add, Finset.mul_sum]
  congr 1
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [pow_add]

/-- The `q`-Frobenius Wronskian `𝒲_p(a, b)(q) = [a]_q φ_p([a + b]_q) - φ_p([a]_q) [a + b]_q ∈ ℤ[X]`. -/
noncomputable def qFrobWronskian (p a b : ℕ) : ℤ[X] :=
  qInt a * qFrob p (qInt (a + b)) - qFrob p (qInt a) * qInt (a + b)

theorem qFrobWronskian_three_way (p a b : ℕ) :
    qFrobWronskian p a b =
      (X : ℤ[X]) ^ (p * a) * qInt a * qFrob p (qInt b) -
        (X : ℤ[X]) ^ a * qFrob p (qInt a) * qInt b := by
  unfold qFrobWronskian
  rw [← qInt_abc_lift a b, map_add, map_mul, qFrob_X_pow]
  ring

private theorem eval_one_qFrob (m : ℕ) (f : ℤ[X]) : (qFrob m f).eval 1 = f.eval 1 := by
  change ((Polynomial.evalRingHom (1 : ℤ)).comp (qFrob m)) f = Polynomial.evalRingHom 1 f
  congr 1
  ext <;> simp

private theorem eval_neg_one_qFrob (m : ℕ) (f : ℤ[X]) :
    (qFrob m f).eval (-1) = f.eval ((-1 : ℤ) ^ m) := by
  change ((Polynomial.evalRingHom (-1 : ℤ)).comp (qFrob m)) f =
    Polynomial.evalRingHom ((-1 : ℤ) ^ m) f
  congr 1
  ext <;> simp

theorem qFrobWronskian_eval_one (p a b : ℕ) :
    (qFrobWronskian p a b).eval 1 = 0 := by
  simp [qFrobWronskian, eval_one_qFrob]

private theorem deriv_qFrob_eval_one (p : ℕ) (f : ℤ[X]) :
    (Polynomial.derivative (qFrob p f)).eval 1 = (p : ℤ) * (Polynomial.derivative f).eval 1 := by
  induction f using Polynomial.induction_on' with
  | add g h hg hh =>
      simp [map_add, hg, hh, mul_add]
  | monomial n c =>
      have hmon : qFrob p (Polynomial.monomial n c) = Polynomial.monomial (p * n) c := by
        rw [← Polynomial.C_mul_X_pow_eq_monomial, map_mul, qFrob_C, qFrob_X_pow,
          Polynomial.C_mul_X_pow_eq_monomial]
      rw [hmon, Polynomial.derivative_monomial, Polynomial.derivative_monomial]
      simp only [Polynomial.eval_monomial, one_pow, mul_one]
      push_cast
      ring

theorem qFrobWronskian_deriv_eval_one (p a b : ℕ) :
    2 * (Polynomial.derivative (qFrobWronskian p a b)).eval 1 =
      ((p : ℤ) - 1) * (a : ℤ) * (b : ℤ) * ((a : ℤ) + (b : ℤ)) := by
  unfold qFrobWronskian
  rw [map_sub, Polynomial.eval_sub, Polynomial.derivative_mul, Polynomial.derivative_mul,
    Polynomial.eval_add, Polynomial.eval_add, Polynomial.eval_mul, Polynomial.eval_mul,
    Polynomial.eval_mul, Polynomial.eval_mul, eval_one_qFrob, eval_one_qFrob,
    deriv_qFrob_eval_one, deriv_qFrob_eval_one, qInt_eval_one, qInt_eval_one]
  have hda := qInt_deriv_eval_one a
  have hdc := qInt_deriv_eval_one (a + b)
  push_cast at hdc ⊢
  linear_combination (a : ℤ) * ((p : ℤ) - 1) * hdc - ((a : ℤ) + (b : ℤ)) * ((p : ℤ) - 1) * hda

private theorem qInt_dvd_of_dvd {d n : ℕ} (h : d ∣ n) : qInt d ∣ qInt n := by
  rcases h with ⟨k, rfl⟩
  exact ⟨qFrob d (qInt k), (qInt_mul_qFrob d k).symm⟩

private theorem qInt_isCoprime_of_coprime {r N : ℕ} (hcop : Nat.Coprime r N) :
    IsCoprime (qInt r) (qInt N) := by
  by_cases hr0 : r = 0
  · subst hr0
    have hN1 : N = 1 := by simpa using hcop
    subst hN1
    refine ⟨0, 1, ?_⟩
    simp [qInt]
  · by_cases hN0 : N = 0
    · subst hN0
      have hr1 : r = 1 := by simpa using hcop
      subst hr1
      refine ⟨1, 0, ?_⟩
      simp [qInt]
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
            have : -a0 ≤ max (-a0) b0 := le_max_left _ _
            have : max (-a0) b0 ≤ max 0 (max (-a0) b0) := le_max_right _ _
            linarith
          have hk_pos : 0 < k := by
            have : (0 : ℤ) ≤ max 0 (max (-a0) b0) := le_max_left _ _
            linarith
          nlinarith
        have hvZ : 0 ≤ vZ := by
          have hk2 : b0 + 1 ≤ k := by
            have : b0 ≤ max (-a0) b0 := le_max_right _ _
            have : max (-a0) b0 ≤ max 0 (max (-a0) b0) := le_max_right _ _
            linarith
          have hk_pos : 0 < k := by
            have : (0 : ℤ) ≤ max 0 (max (-a0) b0) := le_max_left _ _
            linarith
          nlinarith
        refine ⟨uZ.toNat, vZ.toNat, ?_⟩
        zify
        rw [Int.toNat_of_nonneg huZ, Int.toNat_of_nonneg hvZ]
        dsimp only [uZ, vZ]
        have hbez' : (1 : ℤ) = (r : ℤ) * a0 + (N : ℤ) * b0 := by simpa [a0, b0] using hbez
        linear_combination -hbez'
      refine ⟨qFrob r (qInt u), -(X : ℤ[X]) * qFrob N (qInt v), ?_⟩
      have h1 : qFrob r (qInt u) * qInt r = qInt (r * u) := by
        rw [mul_comm, qInt_mul_qFrob]
      have h2 : (-(X : ℤ[X]) * qFrob N (qInt v)) * qInt N = -(X : ℤ[X]) * qInt (N * v) := by
        rw [mul_assoc, mul_comm (qFrob N (qInt v)), qInt_mul_qFrob]
      rw [h1, h2]
      have heq : r * u = 1 + N * v := by nlinarith
      rw [heq, ← qInt_abc_lift 1 (N * v)]
      simp [qInt]

private theorem qInt_dvd_qFrob_of_coprime {r N : ℕ} (hcop : Nat.Coprime r N) :
    qInt N ∣ qFrob r (qInt N) := by
  have hdvd : qInt N ∣ qInt r * qFrob r (qInt N) := by
    rw [qInt_mul_qFrob, mul_comm]
    exact qInt_dvd_of_dvd (dvd_mul_right N r)
  exact (qInt_isCoprime_of_coprime hcop).symm.dvd_of_dvd_mul_left hdvd

private theorem qFrobWronskian_orbit_drop_dvd_of_mul (p r e a b : ℕ) (he : 1 ≤ e)
    (hcop : Nat.Coprime r p) (hdvd : p ^ e ∣ a ∨ p ^ e ∣ b ∨ p ^ e ∣ (a + b)) :
    qFrob p (qInt (p ^ (e - 1))) ∣ qFrobWronskian (p * r) a b := by
  have hstep : qFrob p (qInt (p ^ (e - 1))) ∣ qInt (p ^ e) := by
    have hpow : p ^ e = p * p ^ (e - 1) := by
      conv_lhs => rw [show e = (e - 1) + 1 by omega, pow_succ, mul_comm]
    rw [hpow, ← qInt_mul_qFrob p (p ^ (e - 1))]
    exact dvd_mul_left _ _
  have hcop_pow : Nat.Coprime r (p ^ (e - 1)) := hcop.pow_right (e - 1)
  have hinv : qInt (p ^ (e - 1)) ∣ qFrob r (qInt (p ^ (e - 1))) :=
    qInt_dvd_qFrob_of_coprime hcop_pow
  have hfrob_step : qFrob p (qInt (p ^ (e - 1))) ∣ qFrob (p * r) (qInt (p ^ (e - 1))) := by
    have h1 := map_dvd (qFrob p) hinv
    rwa [qFrob_comp] at h1
  have hpe1 : p ^ (e - 1) ∣ p ^ e := pow_dvd_pow p (by omega)
  rcases hdvd with ha | hb | hc
  · have h1 : qFrob p (qInt (p ^ (e - 1))) ∣ qInt a := hstep.trans (qInt_dvd_of_dvd ha)
    have h2 : qFrob p (qInt (p ^ (e - 1))) ∣ qFrob (p * r) (qInt a) :=
      hfrob_step.trans (map_dvd (qFrob (p * r)) (qInt_dvd_of_dvd (hpe1.trans ha)))
    unfold qFrobWronskian
    exact dvd_sub (dvd_mul_of_dvd_left h1 _) (dvd_mul_of_dvd_left h2 _)
  · have h1 : qFrob p (qInt (p ^ (e - 1))) ∣ qInt b := hstep.trans (qInt_dvd_of_dvd hb)
    have h2 : qFrob p (qInt (p ^ (e - 1))) ∣ qFrob (p * r) (qInt b) :=
      hfrob_step.trans (map_dvd (qFrob (p * r)) (qInt_dvd_of_dvd (hpe1.trans hb)))
    rw [qFrobWronskian_three_way]
    exact dvd_sub (dvd_mul_of_dvd_right h2 _) (dvd_mul_of_dvd_right h1 _)
  · have h1 : qFrob p (qInt (p ^ (e - 1))) ∣ qInt (a + b) := hstep.trans (qInt_dvd_of_dvd hc)
    have h2 : qFrob p (qInt (p ^ (e - 1))) ∣ qFrob (p * r) (qInt (a + b)) :=
      hfrob_step.trans (map_dvd (qFrob (p * r)) (qInt_dvd_of_dvd (hpe1.trans hc)))
    unfold qFrobWronskian
    exact dvd_sub (dvd_mul_of_dvd_right h2 _) (dvd_mul_of_dvd_right h1 _)

/-- **Global Radical-Frobenius Wronskian Simultaneous Multi-Prime Drop:**
for every coprime `a, b > 0` with `c = a + b` and squarefree radical
`R = ∏ p ∈ (a * b * c).primeFactors, p`, the single composite Frobenius Wronskian
`𝒲_R(a, b)(q)` is simultaneously divisible in `ℤ[q]` by
`∏ p ∈ (a * b * c).primeFactors, φ_p([p^{v_p(a b c) - 1}]_q)`. -/
theorem qFrobWronskian_global_radical_drop_dvd (a b : ℕ) (ha : 0 < a) (hb : 0 < b)
    (hcop : Nat.Coprime a b) :
    let c := a + b
    let S := (a * b * c).primeFactors
    let R := ∏ p ∈ S, p
    (∏ p ∈ S, qFrob p (qInt (p ^ ((a * b * c).factorization p - 1)))) ∣
      qFrobWronskian R a b := by
  intro c S R
  have hc : 0 < c := by omega
  have habc_ne : a * b * c ≠ 0 := by positivity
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
      rw [hpow, ← qInt_mul_qFrob]
      exact dvd_mul_left _ _
    have hl_dvd : qFrob l (qInt (l ^ ((a * b * c).factorization l - 1))) ∣
        qInt (l ^ ((a * b * c).factorization l)) := by
      have hpow : l ^ ((a * b * c).factorization l) =
          l * l ^ ((a * b * c).factorization l - 1) := by
        conv_lhs => rw [show (a * b * c).factorization l =
          ((a * b * c).factorization l - 1) + 1 by omega, pow_succ, mul_comm]
      rw [hpow, ← qInt_mul_qFrob]
      exact dvd_mul_left _ _
    have hcop_pow : Nat.Coprime (p ^ ((a * b * c).factorization p))
        (l ^ ((a * b * c).factorization l)) :=
      ((Nat.coprime_primes hpp hlp).mpr hpl).pow _ _
    rcases qInt_isCoprime_of_coprime hcop_pow with ⟨u, v, huv⟩
    rcases hp_dvd with ⟨kp, hkp⟩
    rcases hl_dvd with ⟨kl, hkl⟩
    exact ⟨u * kp, v * kl, by linear_combination huv - u * hkp - v * hkl⟩
  · intro p hp
    have hpp : p.Prime := Nat.prime_of_mem_primeFactors hp
    have hpe : 1 ≤ (a * b * c).factorization p :=
      Nat.pos_of_ne_zero (Finsupp.mem_support_iff.mp (Nat.support_factorization (a * b * c) ▸ hp))
    let r : ℕ := ∏ l ∈ S.erase p, l
    have hR_eq : R = p * r := (Finset.mul_prod_erase S (fun x => x) hp).symm
    have hcop_rp : Nat.Coprime r p := by
      dsimp only [r]
      refine Nat.Coprime.prod_left fun l hl => ?_
      have hlp : l.Prime := Nat.prime_of_mem_primeFactors (Finset.mem_of_mem_erase hl)
      have hne : l ≠ p := Finset.ne_of_mem_erase hl
      exact (Nat.coprime_primes hlp hpp).mpr hne
    set e : ℕ := (a * b * c).factorization p
    have hpow_dvd_abc : p ^ e ∣ a * b * c :=
      Nat.ordProj_dvd (a * b * c) p
    have hcop_ac : Nat.Coprime a c := by
      simpa [c] using Nat.coprime_self_add_right.mpr hcop
    have hcop_bc : Nat.Coprime b c := by
      have : Nat.Coprime b (b + a) := Nat.coprime_self_add_right.mpr hcop.symm
      simpa [c, add_comm] using this
    have hdvd_one : p ^ e ∣ a ∨ p ^ e ∣ b ∨ p ^ e ∣ c := by
      by_cases hpa : p ∣ a
      · left
        have hnb : ¬ p ∣ b := fun hpb => hpp.not_dvd_one (hcop.gcd_eq_one ▸ Nat.dvd_gcd hpa hpb)
        have hnc : ¬ p ∣ c := fun hpc => hpp.not_dvd_one (hcop_ac.gcd_eq_one ▸ Nat.dvd_gcd hpa hpc)
        have hcop_p_bc : Nat.Coprime (p ^ e) (b * c) :=
          ((hpp.coprime_iff_not_dvd.mpr hnb).mul_right
            (hpp.coprime_iff_not_dvd.mpr hnc)).pow_left e
        have hmul_eq : a * b * c = (b * c) * a := by ring
        rw [hmul_eq] at hpow_dvd_abc
        exact hcop_p_bc.dvd_of_dvd_mul_left hpow_dvd_abc
      · by_cases hpb : p ∣ b
        · right; left
          have hnc : ¬ p ∣ c := fun hpc => hpp.not_dvd_one (hcop_bc.gcd_eq_one ▸ Nat.dvd_gcd hpb hpc)
          have hcop_p_ac : Nat.Coprime (p ^ e) (a * c) :=
            ((hpp.coprime_iff_not_dvd.mpr hpa).mul_right
              (hpp.coprime_iff_not_dvd.mpr hnc)).pow_left e
          have hmul_eq : a * b * c = (a * c) * b := by ring
          rw [hmul_eq] at hpow_dvd_abc
          exact hcop_p_ac.dvd_of_dvd_mul_left hpow_dvd_abc
        · right; right
          have hcop_p_ab : Nat.Coprime (p ^ e) (a * b) :=
            ((hpp.coprime_iff_not_dvd.mpr hpa).mul_right
              (hpp.coprime_iff_not_dvd.mpr hpb)).pow_left e
          exact hcop_p_ab.dvd_of_dvd_mul_left hpow_dvd_abc
    rw [hR_eq]
    exact qFrobWronskian_orbit_drop_dvd_of_mul p r e a b hpe hcop_rp hdvd_one

end HabiroQFrobeniusCore

section CyclotomicHabiroResonanceAndHighamFlip

private theorem qInt_eval_neg_one_of_odd {m : ℕ} (hm : Odd m) :
    (qInt m).eval (-1) = 1 := by
  have h1 := congrArg (Polynomial.eval (-1 : ℤ)) (X_sub_one_mul_qInt m)
  simp only [Polynomial.eval_mul, Polynomial.eval_sub, Polynomial.eval_X, Polynomial.eval_one,
    Polynomial.eval_pow, hm.neg_one_pow] at h1
  linarith

/-- **Exact Factorization, Universal `R(R - 1)/2` Value at `q = 1` & Odd-Part Value at `q = -1`
of the Reduced Habiro–Wronskian Quotient `Q̃_{a,b}(q) ∈ ℤ[q]`:**
For every coprime `a, b > 0` (`c = a + b`, `R = rad(abc)`), `(X - 1) D_{a,b}` divides `𝒲_R(a, b)`
in `ℤ[X]` with quotient `Q̃_{a,b}` satisfying `R · D_{a,b}(1) = a b c`,
`2 Q̃_{a,b}(1) = R (R - 1)` (independent of `a, b, c`), and
`2^{v_2(abc)} |Q̃_{a,b}(-1)| = even_member(a, b, c)`. -/
theorem habiro_wronskian_reduced_quotient_exists_eval_one_and_neg_one
    (a b : ℕ) (ha : 0 < a) (hb : 0 < b) (hcop : Nat.Coprime a b) :
    let c := a + b
    let S := (a * b * c).primeFactors
    let R := ∏ p ∈ S, p
    let D : ℤ[X] := ∏ p ∈ S, qFrob p (qInt (p ^ ((a * b * c).factorization p - 1)))
    ∃ Q_tilde : ℤ[X],
      qFrobWronskian R a b = (X - 1) * D * Q_tilde ∧
      (R : ℤ) * D.eval 1 = ((a * b * c : ℕ) : ℤ) ∧
      2 * Q_tilde.eval 1 = (R : ℤ) * ((R : ℤ) - 1) ∧
      2 ^ ((a * b * c).factorization 2) * |Q_tilde.eval (-1)| =
        if Even a then (a : ℤ) else if Even b then (b : ℤ) else (c : ℤ) := by
  intro c S R D
  have hc : 0 < c := by omega
  have habc_pos : 0 < a * b * c := by positivity
  have habc_ne : a * b * c ≠ 0 := ne_of_gt habc_pos
  have hRD1 : (R : ℤ) * D.eval 1 = ((a * b * c : ℕ) : ℤ) := by
    have hD1 : D.eval 1 = ∏ p ∈ S, ((p ^ ((a * b * c).factorization p - 1) : ℕ) : ℤ) := by
      dsimp [D]
      rw [Polynomial.eval_prod]
      refine Finset.prod_congr rfl fun p _ => ?_
      rw [eval_one_qFrob, qInt_eval_one]
      push_cast
      rfl
    have hRcast : (R : ℤ) = ∏ p ∈ S, (p : ℤ) := by
      dsimp [R]
      push_cast
      rfl
    rw [hRcast, hD1, ← Finset.prod_mul_distrib]
    have hprod_nat : ∏ p ∈ S, (p * p ^ ((a * b * c).factorization p - 1)) = a * b * c := by
      calc
        ∏ p ∈ S, (p * p ^ ((a * b * c).factorization p - 1))
            = ∏ p ∈ S, p ^ ((a * b * c).factorization p) := by
              refine Finset.prod_congr rfl fun p hp => ?_
              have hpos : 1 ≤ (a * b * c).factorization p :=
                Nat.pos_of_ne_zero
                  (Finsupp.mem_support_iff.mp (Nat.support_factorization (a * b * c) ▸ hp))
              conv_rhs => rw [show (a * b * c).factorization p =
                ((a * b * c).factorization p - 1) + 1 by omega, pow_succ']
        _ = a * b * c := by
              simpa [S, Finsupp.prod, Nat.support_factorization] using
                Nat.prod_factorization_pow_eq_self habc_ne
    exact_mod_cast hprod_nat
  obtain ⟨Q₀, hQ₀⟩ := qFrobWronskian_global_radical_drop_dvd a b ha hb hcop
  change qFrobWronskian R a b = D * Q₀ at hQ₀
  have hD1_ne : D.eval 1 ≠ 0 := by
    intro h0
    rw [h0, mul_zero] at hRD1
    exact habc_ne (by exact_mod_cast hRD1.symm)
  have hQ₀_root : Q₀.IsRoot 1 := by
    have hev := congrArg (Polynomial.eval 1) hQ₀
    rw [qFrobWronskian_eval_one, Polynomial.eval_mul] at hev
    exact (mul_eq_zero.mp hev.symm).resolve_left hD1_ne
  obtain ⟨Q_tilde, hQt⟩ : ((X : ℤ[X]) - 1) ∣ Q₀ := by
    simpa using Polynomial.dvd_iff_isRoot.mpr hQ₀_root
  have hfact : qFrobWronskian R a b = (X - 1) * D * Q_tilde := by
    rw [hQ₀, hQt]
    ring
  have hQt1 : 2 * Q_tilde.eval 1 = (R : ℤ) * ((R : ℤ) - 1) := by
    have hW_eq : qFrobWronskian R a b = (X - 1) * (D * Q_tilde) := by
      rw [hfact]; ring
    have hder := congrArg (fun P : ℤ[X] => (Polynomial.derivative P).eval 1) hW_eq
    rw [Polynomial.derivative_mul, Polynomial.derivative_sub, Polynomial.derivative_X,
      Polynomial.derivative_one, sub_zero, one_mul] at hder
    simp only [Polynomial.eval_add, Polynomial.eval_mul, Polynomial.eval_sub,
      Polynomial.eval_X, Polynomial.eval_one, sub_self, zero_mul, add_zero] at hder
    have hw_der := qFrobWronskian_deriv_eval_one R a b
    have hmulR : ((a * b * c : ℕ) : ℤ) * (2 * Q_tilde.eval 1) =
        ((a * b * c : ℕ) : ℤ) * ((R : ℤ) * ((R : ℤ) - 1)) := by
      have h1 : (R : ℤ) * (2 * (Polynomial.derivative (qFrobWronskian R a b)).eval 1) =
          (R : ℤ) * (2 * (D.eval 1 * Q_tilde.eval 1)) := by rw [hder]
      rw [hw_der] at h1
      have habc_cast : ((a * b * c : ℕ) : ℤ) = (a : ℤ) * (b : ℤ) * ((a : ℤ) + (b : ℤ)) := by
        exact_mod_cast (rfl : a * b * c = a * b * (a + b))
      calc
        ((a * b * c : ℕ) : ℤ) * (2 * Q_tilde.eval 1)
            = ((R : ℤ) * D.eval 1) * (2 * Q_tilde.eval 1) := by rw [hRD1]
        _ = (R : ℤ) * (2 * (D.eval 1 * Q_tilde.eval 1)) := by ring
        _ = (R : ℤ) * (((R : ℤ) - 1) * (a : ℤ) * (b : ℤ) * ((a : ℤ) + (b : ℤ))) := by rw [← h1]
        _ = ((a : ℤ) * (b : ℤ) * ((a : ℤ) + (b : ℤ))) * ((R : ℤ) * ((R : ℤ) - 1)) := by ring
        _ = ((a * b * c : ℕ) : ℤ) * ((R : ℤ) * ((R : ℤ) - 1)) := by rw [← habc_cast]
    exact mul_left_cancel₀ (by exact_mod_cast habc_ne) hmulR
  refine ⟨Q_tilde, hfact, hRD1, hQt1, ?_⟩
  have h2_dvd_abc : 2 ∣ a * b * c := by
    by_cases ha_ev : Even a
    · rcases ha_ev with ⟨k, rfl⟩
      exact ⟨k * b * c, by ring⟩
    · by_cases hb_ev : Even b
      · rcases hb_ev with ⟨k, rfl⟩
        exact ⟨a * k * c, by ring⟩
      · have ha_odd : Odd a := Nat.not_even_iff_odd.mp ha_ev
        have hb_odd : Odd b := Nat.not_even_iff_odd.mp hb_ev
        rcases ha_odd.add_odd hb_odd with ⟨k, hk⟩
        have hc_eq : c = 2 * k := by dsimp [c]; omega
        rw [hc_eq]
        exact ⟨a * b * k, by ring⟩
  have h2S : 2 ∈ S := Nat.mem_primeFactors.mpr ⟨Nat.prime_two, h2_dvd_abc, habc_ne⟩
  have h2_dvd_R : 2 ∣ R := Finset.dvd_prod_of_mem _ h2S
  have hR_even : Even R := even_iff_two_dvd.mpr h2_dvd_R
  have he2_pos : 1 ≤ (a * b * c).factorization 2 :=
    Nat.pos_of_ne_zero (Finsupp.mem_support_iff.mp (Nat.support_factorization (a * b * c) ▸ h2S))
  have hD_neg1 : D.eval (-1) = (2 : ℤ) ^ ((a * b * c).factorization 2 - 1) := by
    dsimp [D]
    rw [Polynomial.eval_prod, ← Finset.mul_prod_erase S _ h2S]
    have h2_term : (qFrob 2 (qInt (2 ^ ((a * b * c).factorization 2 - 1)))).eval (-1) =
        (2 : ℤ) ^ ((a * b * c).factorization 2 - 1) := by
      rw [eval_neg_one_qFrob, show (-1 : ℤ) ^ 2 = 1 by norm_num, qInt_eval_one]
      push_cast
      rfl
    have hrest_one : ∏ p ∈ S.erase 2,
        (qFrob p (qInt (p ^ ((a * b * c).factorization p - 1)))).eval (-1) = 1 := by
      refine Finset.prod_eq_one fun p hp => ?_
      have hpS : p ∈ S := Finset.mem_of_mem_erase hp
      have hp_ne2 : p ≠ 2 := Finset.ne_of_mem_erase hp
      have hpp : p.Prime := Nat.prime_of_mem_primeFactors hpS
      have hp_odd : Odd p := hpp.odd_of_ne_two hp_ne2
      rw [eval_neg_one_qFrob, hp_odd.neg_one_pow]
      exact qInt_eval_neg_one_of_odd (hp_odd.pow)
    rw [h2_term, hrest_one, mul_one]
  have hlhs_neg1 : (((X : ℤ[X]) - 1) * qFrobWronskian R a b).eval (-1) =
      ((-1 : ℤ) ^ a - 1) * (c : ℤ) - (a : ℤ) * ((-1 : ℤ) ^ c - 1) := by
    have hmulW : ((X : ℤ[X]) - 1) * qFrobWronskian R a b =
        ((X - 1) * qInt a) * qFrob R (qInt c) - qFrob R (qInt a) * ((X - 1) * qInt c) := by
      unfold qFrobWronskian
      dsimp [c]
      ring
    rw [hmulW, X_sub_one_mul_qInt a, X_sub_one_mul_qInt c,
      Polynomial.eval_sub, Polynomial.eval_mul, Polynomial.eval_mul,
      eval_neg_one_qFrob R (qInt c), eval_neg_one_qFrob R (qInt a),
      hR_even.neg_one_pow, qInt_eval_one, qInt_eval_one]
    simp
  have hrhs_neg1 : (((X : ℤ[X]) - 1) * qFrobWronskian R a b).eval (-1) =
      2 * (2 : ℤ) ^ ((a * b * c).factorization 2) * Q_tilde.eval (-1) := by
    rw [hfact]
    simp only [Polynomial.eval_mul, Polynomial.eval_sub, Polynomial.eval_X, Polynomial.eval_one,
      hD_neg1]
    have hpow2 : (2 : ℤ) * (2 : ℤ) ^ ((a * b * c).factorization 2 - 1) =
        (2 : ℤ) ^ ((a * b * c).factorization 2) := by
      conv_rhs => rw [show (a * b * c).factorization 2 =
        ((a * b * c).factorization 2 - 1) + 1 by omega, pow_succ']
    linear_combination 2 * Q_tilde.eval (-1) * hpow2
  have habs_lhs : |(((X : ℤ[X]) - 1) * qFrobWronskian R a b).eval (-1)| =
      2 * (if Even a then (a : ℤ) else if Even b then (b : ℤ) else (c : ℤ)) := by
    rw [hlhs_neg1]
    by_cases ha_ev : Even a
    · have hb_not_ev : ¬ Even b := by
        intro hb_ev
        have h2a : 2 ∣ a := even_iff_two_dvd.mp ha_ev
        have h2b : 2 ∣ b := even_iff_two_dvd.mp hb_ev
        have h21 : 2 ∣ 1 := hcop.gcd_eq_one ▸ Nat.dvd_gcd h2a h2b
        omega
      have hc_odd : Odd c := ha_ev.add_odd (Nat.not_even_iff_odd.mp hb_not_ev)
      rw [if_pos ha_ev, ha_ev.neg_one_pow, hc_odd.neg_one_pow]
      have hval : (1 - 1) * (c : ℤ) - (a : ℤ) * (-1 - 1) = 2 * (a : ℤ) := by ring
      rw [hval, abs_of_nonneg (by positivity)]
    · have ha_odd : Odd a := Nat.not_even_iff_odd.mp ha_ev
      by_cases hb_ev : Even b
      · have hc_odd : Odd c := ha_odd.add_even hb_ev
        rw [if_neg ha_ev, if_pos hb_ev, ha_odd.neg_one_pow, hc_odd.neg_one_pow]
        have hval : (-1 - 1) * (c : ℤ) - (a : ℤ) * (-1 - 1) = -(2 * (b : ℤ)) := by
          dsimp [c]; omega
        rw [hval, abs_neg, abs_of_nonneg (by positivity)]
      · have hb_odd : Odd b := Nat.not_even_iff_odd.mp hb_ev
        have hc_ev : Even c := ha_odd.add_odd hb_odd
        rw [if_neg ha_ev, if_neg hb_ev, ha_odd.neg_one_pow, hc_ev.neg_one_pow]
        have hval : (-1 - 1) * (c : ℤ) - (a : ℤ) * (1 - 1) = -(2 * (c : ℤ)) := by ring
        rw [hval, abs_neg, abs_of_nonneg (by positivity)]
  have habs_rhs : |(((X : ℤ[X]) - 1) * qFrobWronskian R a b).eval (-1)| =
      2 * ((2 : ℤ) ^ ((a * b * c).factorization 2) * |Q_tilde.eval (-1)|) := by
    rw [hrhs_neg1, abs_mul, abs_of_nonneg (by positivity : (0 : ℤ) ≤ 2 * (2 : ℤ) ^ _), mul_assoc]
  linarith

/-! ### Cyclotomic Helpers for Composite-`2p` Product & `ℓ¹` Lower Bound -/

private noncomputable def primOmega (p : ℕ) : ℂ :=
  Complex.exp (2 * (Real.pi : ℂ) * Complex.I / (p : ℂ))

private theorem primOmega_pow_p {p : ℕ} (hp : p.Prime) :
    (primOmega p) ^ p = 1 := by
  unfold primOmega
  rw [← Complex.exp_nat_mul]
  have hp_ne : (p : ℂ) ≠ 0 := Nat.cast_ne_zero.mpr hp.ne_zero
  have hexp : (p : ℂ) * (2 * (Real.pi : ℂ) * Complex.I / (p : ℂ)) =
      2 * (Real.pi : ℂ) * Complex.I := by
    field_simp [hp_ne]
  rw [hexp, Complex.exp_two_pi_mul_I]

private theorem primOmega_pow_ne_one {p j : ℕ} (hp : p.Prime) (hj1 : 1 ≤ j) (hjp : j < p) :
    (primOmega p) ^ j ≠ 1 := by
  unfold primOmega
  rw [← Complex.exp_nat_mul]
  intro h1
  rw [Complex.exp_eq_one_iff] at h1
  rcases h1 with ⟨n, hn⟩
  have hp_ne : (p : ℂ) ≠ 0 := Nat.cast_ne_zero.mpr hp.ne_zero
  have h2pi_ne : 2 * (Real.pi : ℂ) * Complex.I ≠ 0 :=
    mul_ne_zero (mul_ne_zero two_ne_zero (Complex.ofReal_ne_zero.mpr Real.pi_ne_zero))
      Complex.I_ne_zero
  have hmul : (j : ℂ) * (2 * (Real.pi : ℂ) * Complex.I) =
      ((n : ℂ) * (p : ℂ)) * (2 * (Real.pi : ℂ) * Complex.I) := by
    have h2 := congrArg (fun z : ℂ => z * (p : ℂ)) hn
    have hl : (j : ℂ) * (2 * (Real.pi : ℂ) * Complex.I / (p : ℂ)) * (p : ℂ) =
        (j : ℂ) * (2 * (Real.pi : ℂ) * Complex.I) := by
      field_simp [hp_ne]
    rw [hl] at h2
    linear_combination h2
  have hjeq : (j : ℂ) = (n : ℂ) * (p : ℂ) := mul_right_cancel₀ h2pi_ne hmul
  have hjZ : (j : ℤ) = n * (p : ℤ) := by exact_mod_cast hjeq
  have hdvdZ : (p : ℤ) ∣ (j : ℤ) := ⟨n, by linarith⟩
  have hdvdN : p ∣ j := Int.ofNat_dvd.mp hdvdZ
  exact Nat.not_dvd_of_pos_of_lt hj1 hjp hdvdN

private theorem primOmega_ne_zero (p : ℕ) : primOmega p ≠ 0 :=
  Complex.exp_ne_zero _

private theorem prod_X_sub_primOmega_pow {p : ℕ} (hp : p.Prime) :
    ∏ j ∈ Finset.Ico 1 p, ((X : ℂ[X]) - Polynomial.C ((primOmega p) ^ j)) =
      ∑ k ∈ Finset.range p, (X : ℂ[X]) ^ k := by
  let g : Fin p → ℂ := fun i => (primOmega p) ^ (i : ℕ)
  have hg_inj : Function.Injective g := by
    intro i₁ i₂ heq
    by_contra hne
    rcases lt_or_gt_of_ne (Fin.val_ne_of_ne hne) with hlt | hgt
    · have hpow : (primOmega p) ^ (i₁ : ℕ) * (primOmega p) ^ ((i₂ : ℕ) - (i₁ : ℕ)) =
          (primOmega p) ^ (i₁ : ℕ) * 1 := by
        rw [← pow_add, Nat.add_sub_of_le (le_of_lt hlt), mul_one]
        exact heq.symm
      have h1 := mul_left_cancel₀ (pow_ne_zero _ (primOmega_ne_zero p)) hpow
      exact primOmega_pow_ne_one hp (by omega) (by omega) h1
    · have hpow : (primOmega p) ^ (i₂ : ℕ) * (primOmega p) ^ ((i₁ : ℕ) - (i₂ : ℕ)) =
          (primOmega p) ^ (i₂ : ℕ) * 1 := by
        rw [← pow_add, Nat.add_sub_of_le (le_of_lt hgt), mul_one]
        exact heq
      have h1 := mul_left_cancel₀ (pow_ne_zero _ (primOmega_ne_zero p)) hpow
      exact primOmega_pow_ne_one hp (by omega) (by omega) h1
  let P_all : ℂ[X] := ∏ i : Fin p, ((X : ℂ[X]) - Polynomial.C (g i))
  have hP_monic : P_all.Monic :=
    Polynomial.monic_prod_of_monic _ _ (fun _ _ => Polynomial.monic_X_sub_C _)
  have hP_deg : P_all.natDegree = p := by
    dsimp [P_all]
    rw [Polynomial.natDegree_prod_of_monic _ _ (fun _ _ => Polynomial.monic_X_sub_C _)]
    simp
  have hP_dvd : P_all ∣ ((X : ℂ[X]) ^ p - 1) := by
    refine Finset.prod_dvd_of_coprime ?_ ?_
    · intro i _ j _ hij
      have hdiff_ne : g j - g i ≠ 0 := sub_ne_zero.mpr (hg_inj.ne hij.symm)
      refine ⟨Polynomial.C ((g j - g i)⁻¹), -Polynomial.C ((g j - g i)⁻¹), ?_⟩
      calc
        Polynomial.C ((g j - g i)⁻¹) * ((X : ℂ[X]) - Polynomial.C (g i)) +
            (-Polynomial.C ((g j - g i)⁻¹)) * ((X : ℂ[X]) - Polynomial.C (g j))
            = Polynomial.C ((g j - g i)⁻¹) * (Polynomial.C (g j) - Polynomial.C (g i)) := by ring
        _ = Polynomial.C ((g j - g i)⁻¹ * (g j - g i)) := by rw [← map_sub, ← map_mul]
        _ = 1 := by rw [inv_mul_cancel₀ hdiff_ne, map_one]
    · intro i _
      rw [Polynomial.dvd_iff_isRoot, Polynomial.IsRoot.def, Polynomial.eval_sub,
        Polynomial.eval_pow, Polynomial.eval_X, Polynomial.eval_one]
      dsimp [g]
      rw [pow_right_comm, primOmega_pow_p hp, one_pow, sub_self]
  rcases hP_dvd with ⟨R_quo, hR_quo⟩
  have hQ_monic : ((X : ℂ[X]) ^ p - 1).Monic := by
    simpa using Polynomial.monic_X_pow_sub_C (1 : ℂ) hp.ne_zero
  have hQ_deg : ((X : ℂ[X]) ^ p - 1).natDegree = p := by
    simpa using Polynomial.natDegree_X_pow_sub_C (n := p) (r := (1 : ℂ))
  have hR_ne : R_quo ≠ 0 := by
    intro h0
    rw [h0, mul_zero] at hR_quo
    exact hQ_monic.ne_zero hR_quo
  have hR_deg : R_quo.natDegree = 0 := by
    have hdeg_mul := Polynomial.natDegree_mul hP_monic.ne_zero hR_ne
    rw [← hR_quo, hQ_deg, hP_deg] at hdeg_mul
    omega
  have hR_eq_one : R_quo = 1 := by
    rw [Polynomial.eq_C_of_natDegree_eq_zero hR_deg] at hR_quo ⊢
    have hlead := congrArg Polynomial.leadingCoeff hR_quo
    rw [hQ_monic.leadingCoeff, Polynomial.leadingCoeff_mul, hP_monic.leadingCoeff, one_mul,
      Polynomial.leadingCoeff_C] at hlead
    rw [← hlead, map_one]
  have hP_eq : P_all = (X : ℂ[X]) ^ p - 1 := by
    rw [hR_quo, hR_eq_one, mul_one]
  have hsplit_P : P_all =
      ((X : ℂ[X]) - 1) * ∏ j ∈ Finset.Ico 1 p, ((X : ℂ[X]) - Polynomial.C ((primOmega p) ^ j)) := by
    dsimp [P_all, g]
    rw [Fin.prod_univ_eq_prod_range (fun j => (X : ℂ[X]) - Polynomial.C ((primOmega p) ^ j)) p]
    have hrange : Finset.range p = insert 0 (Finset.Ico 1 p) := by
      ext j
      simp only [Finset.mem_range, Finset.mem_insert, Finset.mem_Ico]
      have hp1 : 1 ≤ p := hp.one_le
      omega
    rw [hrange, Finset.prod_insert (by simp), pow_zero, map_one]
  have hgeom : ((X : ℂ[X]) - 1) * (∑ k ∈ Finset.range p, (X : ℂ[X]) ^ k) = (X : ℂ[X]) ^ p - 1 := by
    have hZ := congrArg (Polynomial.map (Int.castRingHom ℂ)) (X_sub_one_mul_qInt p)
    unfold qInt at hZ
    simpa [Polynomial.map_sum] using hZ
  have hmul_eq : ((X : ℂ[X]) - 1) *
      (∏ j ∈ Finset.Ico 1 p, ((X : ℂ[X]) - Polynomial.C ((primOmega p) ^ j))) =
      ((X : ℂ[X]) - 1) * (∑ k ∈ Finset.range p, (X : ℂ[X]) ^ k) := by
    rw [← hsplit_P, hP_eq, hgeom]
  have hX1_ne : ((X : ℂ[X]) - 1) ≠ 0 := by
    simpa using Polynomial.X_sub_C_ne_zero (1 : ℂ)
  exact mul_left_cancel₀ hX1_ne hmul_eq

private theorem prod_alpha_sub_beta_primOmega {p : ℕ} (hp : p.Prime) (α β : ℂ) (hβ : β ≠ 0) :
    (α - β) * (∏ j ∈ Finset.Ico 1 p, (α - β * (primOmega p) ^ j)) = α ^ p - β ^ p := by
  have h1 := congrArg (Polynomial.eval (α / β)) (prod_X_sub_primOmega_pow hp)
  rw [Polynomial.eval_prod, Polynomial.eval_finsetSum] at h1
  simp only [Polynomial.eval_sub, Polynomial.eval_X, Polynomial.eval_C, Polynomial.eval_pow] at h1
  have hscale : (∏ j ∈ Finset.Ico 1 p, (α - β * (primOmega p) ^ j)) =
      β ^ (p - 1) * (∏ j ∈ Finset.Ico 1 p, (α / β - (primOmega p) ^ j)) := by
    have hcard : (Finset.Ico 1 p).card = p - 1 := by simp
    rw [← hcard, ← Finset.prod_const, ← Finset.prod_mul_distrib]
    refine Finset.prod_congr rfl fun j _ => ?_
    field_simp [hβ]
  have hgeom : (α / β - 1) * (∑ k ∈ Finset.range p, (α / β) ^ k) = (α / β) ^ p - 1 := by
    have hZ := congrArg (Polynomial.aeval (α / β)) (X_sub_one_mul_qInt p)
    unfold qInt at hZ
    simpa [map_sum] using hZ
  rw [hscale, h1]
  have hp1 : p - 1 + 1 = p := Nat.sub_add_cancel hp.one_le
  calc
    (α - β) * (β ^ (p - 1) * ∑ k ∈ Finset.range p, (α / β) ^ k)
        = (β * β ^ (p - 1)) * ((α / β - 1) * ∑ k ∈ Finset.range p, (α / β) ^ k) := by
          field_simp [hβ]
    _ = β ^ p * ((α / β) ^ p - 1) := by rw [← pow_succ', hp1, hgeom]
    _ = α ^ p - β ^ p := by
          rw [div_pow]
          field_simp [pow_ne_zero p hβ]

private theorem prod_neg_primOmega_sub_one {p : ℕ} (hp : p.Prime) (hodd : Odd p) :
    ∏ j ∈ Finset.Ico 1 p, (-((primOmega p) ^ j) - 1) = 1 := by
  have h := prod_alpha_sub_beta_primOmega hp (-1 : ℂ) (1 : ℂ) one_ne_zero
  simp only [one_mul, one_pow, hodd.neg_one_pow] at h
  have hrew : ∀ j ∈ Finset.Ico 1 p, (-1 : ℂ) - (primOmega p) ^ j = -((primOmega p) ^ j) - 1 :=
    fun _ _ => by ring
  rw [Finset.prod_congr rfl hrew] at h
  have h2ne : (-2 : ℂ) ≠ 0 := by norm_num
  apply mul_left_cancel₀ h2ne
  linear_combination h

private theorem prod_primOmega_pow_coprime {p m : ℕ} (hp : p.Prime) (hcop : Nat.Coprime m p)
    (f : ℂ → ℂ) :
    ∏ j ∈ Finset.Ico 1 p, f (((primOmega p) ^ j) ^ m) =
      ∏ j ∈ Finset.Ico 1 p, f ((primOmega p) ^ j) := by
  let S_ico := Finset.Ico 1 p
  have hmaps : ∀ j ∈ S_ico, (m * j) % p ∈ S_ico := by
    intro j hj
    have hj_mem := Finset.mem_Ico.mp hj
    rw [Finset.mem_Ico]
    refine ⟨?_, Nat.mod_lt _ hp.pos⟩
    by_contra hle
    have h0 : (m * j) % p = 0 := by omega
    have hdvd : p ∣ m * j := Nat.dvd_of_mod_eq_zero h0
    have hcop' : Nat.Coprime p m := hcop.symm
    exact Nat.not_dvd_of_pos_of_lt hj_mem.1 hj_mem.2 (hcop'.dvd_of_dvd_mul_left hdvd)
  have hinj : Set.InjOn (fun j => (m * j) % p) (S_ico : Set ℕ) := by
    intro j₁ hj₁ j₂ hj₂ heq
    have h1 := Finset.mem_Ico.mp hj₁
    have h2 := Finset.mem_Ico.mp hj₂
    by_contra hne
    rcases lt_or_gt_of_ne hne with hlt | hgt
    · have hmod : (m * j₁) % p = (m * j₂) % p := heq
      have hdvd : p ∣ m * j₂ - m * j₁ := by
        have hle_mul : m * j₁ ≤ m * j₂ := Nat.mul_le_mul_left m (le_of_lt hlt)
        have hdiv1 := Nat.div_add_mod (m * j₁) p
        have hdiv2 := Nat.div_add_mod (m * j₂) p
        refine ⟨m * j₂ / p - m * j₁ / p, ?_⟩
        rw [Nat.mul_sub_left_distrib]
        omega
      rw [← Nat.mul_sub_left_distrib] at hdvd
      exact Nat.not_dvd_of_pos_of_lt (by omega) (by omega)
        (hcop.symm.dvd_of_dvd_mul_left hdvd)
    · have hmod : (m * j₂) % p = (m * j₁) % p := heq.symm
      have hdvd : p ∣ m * j₁ - m * j₂ := by
        have hle_mul : m * j₂ ≤ m * j₁ := Nat.mul_le_mul_left m (le_of_lt hgt)
        have hdiv1 := Nat.div_add_mod (m * j₁) p
        have hdiv2 := Nat.div_add_mod (m * j₂) p
        refine ⟨m * j₁ / p - m * j₂ / p, ?_⟩
        rw [Nat.mul_sub_left_distrib]
        omega
      rw [← Nat.mul_sub_left_distrib] at hdvd
      exact Nat.not_dvd_of_pos_of_lt (by omega) (by omega)
        (hcop.symm.dvd_of_dvd_mul_left hdvd)
  have himg : S_ico.image (fun j => (m * j) % p) = S_ico := by
    apply Finset.eq_of_subset_of_card_le
    · intro x hx
      rcases Finset.mem_image.mp hx with ⟨j, hj, rfl⟩
      exact hmaps j hj
    · rw [Finset.card_image_of_injOn hinj]
  symm
  calc
    ∏ k ∈ S_ico, f ((primOmega p) ^ k)
        = ∏ k ∈ S_ico.image (fun j => (m * j) % p), f ((primOmega p) ^ k) := by rw [himg]
    _ = ∏ j ∈ S_ico, f ((primOmega p) ^ ((m * j) % p)) := Finset.prod_image hinj
    _ = ∏ j ∈ S_ico, f (((primOmega p) ^ j) ^ m) := by
        refine Finset.prod_congr rfl fun j _ => ?_
        congr 1
        rw [← pow_mul, mul_comm j m]
        conv_rhs => rw [← Nat.div_add_mod (m * j) p, pow_add, pow_mul, primOmega_pow_p hp,
          one_pow, one_mul]

private theorem real_pow_sub_gt_half {p : ℕ} (hp3 : 3 ≤ p) (hodd : Odd p)
    {a b : ℝ} (ha : 0 < a) (hb : 0 < b) :
    b * (a + b) ^ (p - 1) < (a + b) ^ p - (a - b) ^ p := by
  set c := a + b
  have hc : 0 < c := by linarith
  by_cases hab : a ≤ b
  · have hneg : a - b ≤ 0 := by linarith
    have hpow_nonpos : (a - b) ^ p ≤ 0 := Odd.pow_nonpos hodd hneg
    have hbc : b * c ^ (p - 1) < c * c ^ (p - 1) :=
      mul_lt_mul_of_pos_right (by dsimp [c]; linarith) (pow_pos hc _)
    have hcp : c * c ^ (p - 1) = c ^ p := by
      rw [← pow_succ', Nat.sub_add_cancel (by omega : 1 ≤ p)]
    linarith
  · have hba : 0 < a - b := by linarith
    set u := a - b
    have hcu : c - u = 2 * b := by dsimp [c, u]; ring
    have hgeom : c ^ p - u ^ p = (c - u) * ∑ k ∈ Finset.range p, c ^ (p - 1 - k) * u ^ k := by
      have hZ : (c / u - 1) * (∑ k ∈ Finset.range p, (c / u) ^ k) = (c / u) ^ p - 1 := by
        have hZ0 := congrArg (Polynomial.aeval (c / u)) (X_sub_one_mul_qInt p)
        unfold qInt at hZ0
        simpa [map_sum] using hZ0
      have hu_ne : u ≠ 0 := ne_of_gt hba
      have hsum_scale : u ^ (p - 1) * (∑ k ∈ Finset.range p, (c / u) ^ k) =
          ∑ k ∈ Finset.range p, c ^ k * u ^ (p - 1 - k) := by
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun k hk => ?_
        have hkp : k ≤ p - 1 := by
          have := Finset.mem_range.mp hk
          omega
        rw [div_pow]
        have hu_split : u ^ (p - 1) = u ^ k * u ^ (p - 1 - k) := by
          rw [← pow_add, Nat.add_sub_of_le hkp]
        rw [hu_split]
        field_simp [pow_ne_zero k hu_ne]
      have hrefl : ∑ k ∈ Finset.range p, c ^ k * u ^ (p - 1 - k) =
          ∑ k ∈ Finset.range p, c ^ (p - 1 - k) * u ^ k := by
        conv_lhs => rw [← Finset.sum_range_reflect (fun k => c ^ k * u ^ (p - 1 - k)) p]
        refine Finset.sum_congr rfl fun k hk => ?_
        have hkp : k ≤ p - 1 := by
          have := Finset.mem_range.mp hk
          omega
        rw [Nat.sub_sub_self hkp]
      rw [← hrefl, ← hsum_scale]
      have hp1 : p - 1 + 1 = p := by omega
      calc
        c ^ p - u ^ p = u ^ p * ((c / u) ^ p - 1) := by
          rw [div_pow]; field_simp [pow_ne_zero p hu_ne]
        _ = (u * u ^ (p - 1)) * ((c / u - 1) * ∑ k ∈ Finset.range p, (c / u) ^ k) := by
          rw [← pow_succ', hp1, hZ]
        _ = (c - u) * (u ^ (p - 1) * ∑ k ∈ Finset.range p, (c / u) ^ k) := by
          field_simp [hu_ne]
    have h0_mem : 0 ∈ Finset.range p := Finset.mem_range.mpr (by omega)
    have hsum_ge : c ^ (p - 1) ≤ ∑ k ∈ Finset.range p, c ^ (p - 1 - k) * u ^ k := by
      have hsingle := Finset.single_le_sum
        (f := fun k => c ^ (p - 1 - k) * u ^ k)
        (fun k _ => by positivity) h0_mem
      simpa using hsingle
    have h2b : 2 * b * c ^ (p - 1) ≤ c ^ p - u ^ p := by
      rw [hgeom, hcu]
      exact mul_le_mul_of_nonneg_left hsum_ge (by positivity)
    have hb_pos_pow : 0 < b * c ^ (p - 1) := mul_pos hb (pow_pos hc _)
    linarith

/-- **Composite-`2p` Cyclotomic-Unit Product Cancellation & Universal `‖Q̃_{a,b}‖₁ > c / √2` Floor:**
For every coprime positive triple `a + b = c` with `3 ≤ c` and reduced Habiro–Wronskian quotient
`Q̃_{a,b} ∈ ℤ[X]`, there exists an odd prime `p ∣ a b c` such that across the `p - 1` primitive
`2p`-th roots of unity `-exp(2πi j / p)` (`1 ≤ j < p`), `∏_j ‖Q̃_{a,b}(-ω^j)‖ > c^{p - 1} / 2`,
forcing the universal `R`-independent coefficient `ℓ¹` lower bound `‖Q̃_{a,b}‖₁ > c / √2`. -/
theorem habiro_quotient_composite_2p_cyclotomic_product_and_l1_floor
    (a b : ℕ) (ha : 0 < a) (hb : 0 < b) (hcop : Nat.Coprime a b) (hc3 : 3 ≤ a + b)
    (Q_tilde : ℤ[X])
    (hfact : qFrobWronskian (∏ p ∈ (a * b * (a + b)).primeFactors, p) a b =
      (X - 1) * (∏ p ∈ (a * b * (a + b)).primeFactors,
        qFrob p (qInt (p ^ ((a * b * (a + b)).factorization p - 1)))) * Q_tilde) :
    (∃ p ∈ (a * b * (a + b)).primeFactors, p ≠ 2 ∧
      (((a + b : ℕ) : ℝ) ^ (p - 1)) / 2 <
        ∏ j ∈ Finset.Ico 1 p,
          ‖Polynomial.aeval (-(Complex.exp (2 * Real.pi * Complex.I / (p : ℂ)) ^ j)) Q_tilde‖) ∧
    (((a + b : ℕ) : ℝ) / Real.sqrt 2 < ∑ k ∈ Q_tilde.support, |(Q_tilde.coeff k : ℝ)|) := by
  set c := a + b
  set S := (a * b * c).primeFactors
  set R := ∏ p ∈ S, p
  set D : ℤ[X] := ∏ p ∈ S, qFrob p (qInt (p ^ ((a * b * c).factorization p - 1)))
  have hc_pos : 0 < c := by omega
  have habc_ne : a * b * c ≠ 0 := by positivity
  have hcop_ac : Nat.Coprime a c := by simpa [c] using Nat.coprime_self_add_right.mpr hcop
  have h2_dvd_abc : 2 ∣ a * b * c := by
    by_cases ha_ev : Even a
    · rcases ha_ev with ⟨k, rfl⟩; exact ⟨k * b * c, by ring⟩
    · by_cases hb_ev : Even b
      · rcases hb_ev with ⟨k, rfl⟩; exact ⟨a * k * c, by ring⟩
      · rcases (Nat.not_even_iff_odd.mp ha_ev).add_odd (Nat.not_even_iff_odd.mp hb_ev) with ⟨k, hk⟩
        have hceq : c = 2 * k := by dsimp [c]; omega
        rw [hceq]; exact ⟨a * b * k, by ring⟩
  have h2S : 2 ∈ S := Nat.mem_primeFactors.mpr ⟨Nat.prime_two, h2_dvd_abc, habc_ne⟩
  have hprod_D_one : ∀ p ∈ S, p.Prime → p ≠ 2 →
      ∏ j ∈ Finset.Ico 1 p, Polynomial.aeval (-((primOmega p) ^ j)) D = 1 := by
    intro p _ hpp hp2
    have hodd_p : Odd p := hpp.odd_of_ne_two hp2
    dsimp [D]
    simp_rw [map_prod]
    rw [Finset.prod_comm]
    refine Finset.prod_eq_one fun ℓ hℓS => ?_
    have hℓp : ℓ.Prime := Nat.prime_of_mem_primeFactors hℓS
    set eℓ := (a * b * c).factorization ℓ
    have heℓ_pos : 1 ≤ eℓ :=
      Nat.pos_of_ne_zero (Finsupp.mem_support_iff.mp (Nat.support_factorization (a * b * c) ▸ hℓS))
    have hfrob_eval : ∀ j : ℕ,
        Polynomial.aeval (-((primOmega p) ^ j)) (qFrob ℓ (qInt (ℓ ^ (eℓ - 1)))) =
          Polynomial.aeval ((-((primOmega p) ^ j)) ^ ℓ) (qInt (ℓ ^ (eℓ - 1))) := by
      intro j
      unfold qFrob qInt
      simp [map_sum, map_pow, ← pow_mul]
    simp_rw [hfrob_eval]
    by_cases hℓ_eq_p : ℓ = p
    · subst hℓ_eq_p
      refine Finset.prod_eq_one fun j _ => ?_
      have hneg1 : (-((primOmega ℓ) ^ j)) ^ ℓ = -1 := by
        rw [hodd_p.neg_pow, pow_right_comm, primOmega_pow_p hpp, one_pow]
      rw [hneg1]
      have hZ := congrArg (Polynomial.aeval (-1 : ℂ))
        (X_sub_one_mul_qInt (ℓ ^ (eℓ - 1)))
      simp only [map_mul, map_sub, Polynomial.aeval_X, map_one, map_pow,
        (hodd_p.pow (n := eℓ - 1)).neg_one_pow] at hZ
      have h2ne : (-2 : ℂ) ≠ 0 := by norm_num
      apply mul_left_cancel₀ h2ne
      linear_combination hZ
    · by_cases hℓ_eq_2 : ℓ = 2
      · subst hℓ_eq_2
        by_cases he2_one : eℓ = 1
        · simp [he2_one, qInt]
        · have hcop2 : Nat.Coprime 2 p := (Nat.coprime_primes Nat.prime_two hpp).mpr hp2.symm
          have hcop2e : Nat.Coprime (2 ^ eℓ) p := hcop2.pow_left eℓ
          have hterm_eq : ∀ j ∈ Finset.Ico 1 p,
              (((primOmega p) ^ j) ^ 2 - 1) *
                Polynomial.aeval ((-((primOmega p) ^ j)) ^ 2) (qInt (2 ^ (eℓ - 1))) =
                (((primOmega p) ^ j) ^ (2 ^ eℓ) - 1) := by
            intro j _
            rw [neg_sq]
            have hZ := congrArg (Polynomial.aeval (((primOmega p) ^ j) ^ 2))
              (X_sub_one_mul_qInt (2 ^ (eℓ - 1)))
            simp only [map_mul, map_sub, Polynomial.aeval_X, map_one, map_pow] at hZ
            rw [hZ, ← pow_mul, show 2 * 2 ^ (eℓ - 1) = 2 ^ eℓ by
              conv_rhs => rw [show eℓ = (eℓ - 1) + 1 by omega, pow_succ']]
          have hprod_mul : (∏ j ∈ Finset.Ico 1 p, (((primOmega p) ^ j) ^ 2 - 1)) *
              (∏ j ∈ Finset.Ico 1 p,
                Polynomial.aeval ((-((primOmega p) ^ j)) ^ 2) (qInt (2 ^ (eℓ - 1)))) =
              ∏ j ∈ Finset.Ico 1 p, (((primOmega p) ^ j) ^ (2 ^ eℓ) - 1) := by
            rw [← Finset.prod_mul_distrib]
            exact Finset.prod_congr rfl hterm_eq
          rw [prod_primOmega_pow_coprime hpp hcop2 (fun z => z - 1),
            prod_primOmega_pow_coprime hpp hcop2e (fun z => z - 1)] at hprod_mul
          have hbase_ne : (∏ j ∈ Finset.Ico 1 p, ((primOmega p) ^ j - 1)) ≠ 0 := by
            rw [Finset.prod_ne_zero_iff]
            intro j hj
            have h1 := Finset.mem_Ico.mp hj
            exact sub_ne_zero.mpr (primOmega_pow_ne_one hpp h1.1 h1.2)
          exact mul_left_cancel₀ hbase_ne (by rw [hprod_mul, mul_one])
      · have hodd_ℓ : Odd ℓ := hℓp.odd_of_ne_two hℓ_eq_2
        have hcop_ℓ : Nat.Coprime ℓ p := (Nat.coprime_primes hℓp hpp).mpr hℓ_eq_p
        have hcop_ℓe : Nat.Coprime (ℓ ^ eℓ) p := hcop_ℓ.pow_left eℓ
        have hterm_eq : ∀ j ∈ Finset.Ico 1 p,
            (-(((primOmega p) ^ j) ^ ℓ) - 1) *
              Polynomial.aeval ((-((primOmega p) ^ j)) ^ ℓ) (qInt (ℓ ^ (eℓ - 1))) =
              (-(((primOmega p) ^ j) ^ (ℓ ^ eℓ)) - 1) := by
          intro j _
          rw [hodd_ℓ.neg_pow]
          have hZ := congrArg (Polynomial.aeval (-(((primOmega p) ^ j) ^ ℓ)))
            (X_sub_one_mul_qInt (ℓ ^ (eℓ - 1)))
          simp only [map_mul, map_sub, Polynomial.aeval_X, map_one, map_pow] at hZ
          rw [hZ, (hodd_ℓ.pow (n := eℓ - 1)).neg_pow, ← pow_mul,
            show ℓ * ℓ ^ (eℓ - 1) = ℓ ^ eℓ by
              conv_rhs => rw [show eℓ = (eℓ - 1) + 1 by omega, pow_succ']]
        have hprod_mul : (∏ j ∈ Finset.Ico 1 p, (-(((primOmega p) ^ j) ^ ℓ) - 1)) *
            (∏ j ∈ Finset.Ico 1 p,
              Polynomial.aeval ((-((primOmega p) ^ j)) ^ ℓ) (qInt (ℓ ^ (eℓ - 1)))) =
            ∏ j ∈ Finset.Ico 1 p, (-(((primOmega p) ^ j) ^ (ℓ ^ eℓ)) - 1) := by
          rw [← Finset.prod_mul_distrib]
          exact Finset.prod_congr rfl hterm_eq
        rw [prod_primOmega_pow_coprime hpp hcop_ℓ (fun z => -z - 1),
          prod_primOmega_pow_coprime hpp hcop_ℓe (fun z => -z - 1),
          prod_neg_primOmega_sub_one hpp hodd_p] at hprod_mul
        simpa using hprod_mul
  have hprod_Qt : ∀ p ∈ S, p.Prime → p ≠ 2 →
      ∏ j ∈ Finset.Ico 1 p, Polynomial.aeval (-((primOmega p) ^ j)) Q_tilde =
        ∏ j ∈ Finset.Ico 1 p,
          ((c : ℂ) * ((-((primOmega p) ^ j)) ^ a - 1) -
            (a : ℂ) * ((-((primOmega p) ^ j)) ^ c - 1)) := by
    intro p hpS hpp hp2
    have hodd_p : Odd p := hpp.odd_of_ne_two hp2
    have h2p_dvd_R : 2 * p ∣ R := by
      have hcop2p : Nat.Coprime 2 p := (Nat.coprime_primes Nat.prime_two hpp).mpr hp2.symm
      exact hcop2p.mul_dvd_of_dvd_of_dvd (Finset.dvd_prod_of_mem _ h2S)
        (Finset.dvd_prod_of_mem _ hpS)
    have hzR_one : ∀ j : ℕ, (-((primOmega p) ^ j)) ^ R = 1 := by
      intro j
      rcases h2p_dvd_R with ⟨k, hk⟩
      rw [hk, show 2 * p * k = 2 * (p * k) by ring, pow_mul, neg_sq,
        ← pow_mul, ← pow_mul, show j * (2 * (p * k)) = p * (2 * j * k) by ring,
        pow_mul, primOmega_pow_p hpp, one_pow]
    have hpt_eq : ∀ j ∈ Finset.Ico 1 p,
        (-((primOmega p) ^ j) - 1) ^ 2 * Polynomial.aeval (-((primOmega p) ^ j)) D *
          Polynomial.aeval (-((primOmega p) ^ j)) Q_tilde =
          (c : ℂ) * ((-((primOmega p) ^ j)) ^ a - 1) -
            (a : ℂ) * ((-((primOmega p) ^ j)) ^ c - 1) := by
      intro j _
      set z : ℂ := -((primOmega p) ^ j)
      have hmulW : ((X : ℤ[X]) - 1) * qFrobWronskian R a b =
          ((X - 1) * qInt a) * qFrob R (qInt c) - qFrob R (qInt a) * ((X - 1) * qInt c) := by
        unfold qFrobWronskian; dsimp [c]; ring
      have hev_lhs : Polynomial.aeval z (((X : ℤ[X]) - 1) * qFrobWronskian R a b) =
          (z - 1) ^ 2 * Polynomial.aeval z D * Polynomial.aeval z Q_tilde := by
        rw [hfact]
        simp only [map_mul, map_sub, Polynomial.aeval_X, map_one]
        ring
      have hfrobR : ∀ n : ℕ, Polynomial.aeval z (qFrob R (qInt n)) = (n : ℂ) := by
        intro n
        have hcomp : Polynomial.aeval z (qFrob R (qInt n)) = Polynomial.aeval (z ^ R) (qInt n) := by
          unfold qFrob qInt; simp [map_sum, map_pow, ← pow_mul]
        rw [hcomp, hzR_one j]
        unfold qInt
        simp [map_sum]
      have hev_rhs : Polynomial.aeval z (((X : ℤ[X]) - 1) * qFrobWronskian R a b) =
          (c : ℂ) * (z ^ a - 1) - (a : ℂ) * (z ^ c - 1) := by
        rw [hmulW, X_sub_one_mul_qInt a, X_sub_one_mul_qInt c,
          map_sub, map_mul, map_mul, hfrobR c, hfrobR a]
        simp only [map_sub, map_pow, Polynomial.aeval_X, map_one]
        ring
      rw [← hev_lhs, hev_rhs]
    have hprod_all := Finset.prod_congr (rfl : Finset.Ico 1 p = Finset.Ico 1 p) hpt_eq
    rw [Finset.prod_mul_distrib, Finset.prod_mul_distrib,
      Finset.prod_pow, prod_neg_primOmega_sub_one hpp hodd_p, one_pow, one_mul,
      hprod_D_one p hpS hpp hp2, one_mul] at hprod_all
    exact hprod_all
  have hex_p : ∃ p ∈ S, p ≠ 2 ∧
      (((c : ℕ) : ℝ) ^ (p - 1)) / 2 <
        ∏ j ∈ Finset.Ico 1 p, ‖Polynomial.aeval (-((primOmega p) ^ j)) Q_tilde‖ := by
    by_cases hc_ev : Even c
    · have ha_not_ev : ¬ Even a := fun ha_ev => by
        have h2b : 2 ∣ b := by
          have h2a := even_iff_two_dvd.mp ha_ev
          have h2c := even_iff_two_dvd.mp hc_ev
          have : b = c - a := by omega
          rw [this]; exact Nat.dvd_sub h2c h2a
        have h21 : 2 ∣ 1 := hcop.gcd_eq_one ▸ Nat.dvd_gcd (even_iff_two_dvd.mp ha_ev) h2b
        omega
      have ha_odd : Odd a := Nat.not_even_iff_odd.mp ha_not_ev
      have hb_odd : Odd b := by
        by_contra hb_not_odd
        have hb_ev : Even b := Nat.not_odd_iff_even.mp hb_not_odd
        have hc_odd : Odd c := ha_odd.add_even hb_ev
        exact (Nat.not_even_iff_odd.mpr hc_odd) hc_ev
      have hab_ge3 : 3 ≤ a ∨ 3 ≤ b := by
        rcases ha_odd with ⟨ka, hka⟩
        rcases hb_odd with ⟨kb, hkb⟩
        have hc4 : 4 ≤ c := by
          rcases hc_ev with ⟨kc, hkc⟩
          omega
        omega
      rcases hab_ge3 with ha3 | hb3
      · obtain ⟨p, hpp, hpa⟩ := Nat.exists_prime_and_dvd (by omega : a ≠ 1)
        have hp2 : p ≠ 2 := by
          intro h2; subst h2
          exact ha_not_ev (even_iff_two_dvd.mpr hpa)
        have hodd_p : Odd p := hpp.odd_of_ne_two hp2
        have hpS : p ∈ S := Nat.mem_primeFactors.mpr
          ⟨hpp, dvd_mul_of_dvd_left (dvd_mul_of_dvd_left hpa b) c, habc_ne⟩
        have hcop_bp : Nat.Coprime b p :=
          (hpp.coprime_iff_not_dvd.mpr fun hpb =>
            hpp.not_dvd_one (hcop.gcd_eq_one ▸ Nat.dvd_gcd hpa hpb)).symm
        refine ⟨p, hpS, hp2, ?_⟩
        rw [← norm_prod, hprod_Qt p hpS hpp hp2]
        have hterm : ∀ j ∈ Finset.Ico 1 p,
            (c : ℂ) * ((-((primOmega p) ^ j)) ^ a - 1) - (a : ℂ) * ((-((primOmega p) ^ j)) ^ c - 1) =
              -(((c + b : ℕ) : ℂ)) - (a : ℂ) * ((primOmega p) ^ j) ^ b := by
          intro j _
          have hza : (-((primOmega p) ^ j)) ^ a = -1 := by
            rw [ha_odd.neg_pow]
            rcases hpa with ⟨ka, hka⟩
            rw [← pow_mul, hka, show j * (p * ka) = p * (j * ka) by ring,
              pow_mul, primOmega_pow_p hpp, one_pow]
          have hzc : (-((primOmega p) ^ j)) ^ c = ((primOmega p) ^ j) ^ b := by
            rw [hc_ev.neg_pow]
            rcases hpa with ⟨ka, hka⟩
            have hceq : c = p * ka + b := by dsimp [c]; omega
            rw [hceq, pow_add, ← pow_mul, show j * (p * ka) = p * (j * ka) by ring,
              pow_mul, primOmega_pow_p hpp, one_pow, one_mul]
          rw [hza, hzc]
          dsimp [c]; push_cast; ring
        rw [Finset.prod_congr rfl hterm,
          prod_primOmega_pow_coprime hpp hcop_bp (fun z => -(((c + b : ℕ) : ℂ)) - (a : ℂ) * z)]
        have hαβ : (-(((c + b : ℕ) : ℂ)) - (a : ℂ)) = -(2 * (c : ℂ)) := by
          dsimp [c]; push_cast; ring
        have hval := prod_alpha_sub_beta_primOmega hpp (-(((c + b : ℕ) : ℂ))) (a : ℂ)
          (Nat.cast_ne_zero.mpr (by omega))
        rw [hαβ, hodd_p.neg_pow] at hval
        have hnorm := congrArg norm hval
        rw [norm_mul, norm_neg, Complex.norm_mul, Complex.norm_two, Complex.norm_natCast] at hnorm
        have hrhs_norm : ‖-(((c + b : ℕ) : ℂ) ^ p) - (a : ℂ) ^ p‖ =
            ((c + b : ℕ) : ℝ) ^ p + (a : ℝ) ^ p := by
          have hcast : -(((c + b : ℕ) : ℂ) ^ p) - (a : ℂ) ^ p =
              -((((c + b : ℕ) : ℝ) ^ p + (a : ℝ) ^ p : ℝ) : ℂ) := by push_cast; ring
          rw [hcast, norm_neg, Complex.norm_of_nonneg (by positivity)]
        rw [hrhs_norm] at hnorm
        have hgt : 2 * (c : ℝ) * (((c : ℝ) ^ (p - 1)) / 2) <
            2 * (c : ℝ) * ‖∏ j ∈ Finset.Ico 1 p,
              (-(((c + b : ℕ) : ℂ)) - (a : ℂ) * (primOmega p) ^ j)‖ := by
          rw [hnorm]
          have h1 : 2 * (c : ℝ) * (((c : ℝ) ^ (p - 1)) / 2) = (c : ℝ) ^ p := by
            have : (c : ℝ) * (c : ℝ) ^ (p - 1) = (c : ℝ) ^ p := by
              rw [← pow_succ', Nat.sub_add_cancel hpp.one_le]
            linarith
          rw [h1]
          have hcb_ge : (c : ℝ) ^ p ≤ ((c + b : ℕ) : ℝ) ^ p :=
            pow_le_pow_left₀ (by positivity) (by exact_mod_cast Nat.le_add_right c b) p
          have ha_pos_p : (0 : ℝ) < (a : ℝ) ^ p := pow_pos (Nat.cast_pos.mpr ha) p
          linarith
        exact lt_of_mul_lt_mul_left hgt (by positivity)
      · obtain ⟨p, hpp, hpb⟩ := Nat.exists_prime_and_dvd (by omega : b ≠ 1)
        have hp2 : p ≠ 2 := by
          intro h2; subst h2
          exact (Nat.not_even_iff_odd.mpr hb_odd) (even_iff_two_dvd.mpr hpb)
        have hodd_p : Odd p := hpp.odd_of_ne_two hp2
        have hpS : p ∈ S := Nat.mem_primeFactors.mpr
          ⟨hpp, dvd_mul_of_dvd_left (dvd_mul_of_dvd_right hpb a) c, habc_ne⟩
        have hcop_ap : Nat.Coprime a p :=
          (hpp.coprime_iff_not_dvd.mpr fun hpa =>
            hpp.not_dvd_one (hcop.gcd_eq_one ▸ Nat.dvd_gcd hpa hpb)).symm
        refine ⟨p, hpS, hp2, ?_⟩
        rw [← norm_prod, hprod_Qt p hpS hpp hp2]
        have hterm : ∀ j ∈ Finset.Ico 1 p,
            (c : ℂ) * ((-((primOmega p) ^ j)) ^ a - 1) - (a : ℂ) * ((-((primOmega p) ^ j)) ^ c - 1) =
              -(b : ℂ) - (((c + a : ℕ) : ℂ)) * ((primOmega p) ^ j) ^ a := by
          intro j _
          have hza : (-((primOmega p) ^ j)) ^ a = -(((primOmega p) ^ j) ^ a) := ha_odd.neg_pow _
          have hzc : (-((primOmega p) ^ j)) ^ c = ((primOmega p) ^ j) ^ a := by
            rw [hc_ev.neg_pow]
            rcases hpb with ⟨kb, hkb⟩
            have hceq : c = a + p * kb := by dsimp [c]; omega
            rw [hceq, pow_add, pow_mul, pow_right_comm _ _ p, primOmega_pow_p hpp, one_pow,
              one_pow, mul_one]
          rw [hza, hzc]
          dsimp [c]; push_cast; ring
        rw [Finset.prod_congr rfl hterm,
          prod_primOmega_pow_coprime hpp hcop_ap (fun z => -(b : ℂ) - (((c + a : ℕ) : ℂ)) * z)]
        have hαβ : (-(b : ℂ) - (((c + a : ℕ) : ℂ))) = -(2 * (c : ℂ)) := by
          dsimp [c]; push_cast; ring
        have hval := prod_alpha_sub_beta_primOmega hpp (-(b : ℂ)) (((c + a : ℕ) : ℂ))
          (Nat.cast_ne_zero.mpr (by omega))
        rw [hαβ, hodd_p.neg_pow] at hval
        have hnorm := congrArg norm hval
        rw [norm_mul, norm_neg, Complex.norm_mul, Complex.norm_two, Complex.norm_natCast] at hnorm
        have hrhs_norm : ‖-((b : ℂ) ^ p) - ((c + a : ℕ) : ℂ) ^ p‖ =
            (b : ℝ) ^ p + ((c + a : ℕ) : ℝ) ^ p := by
          have hcast : -((b : ℂ) ^ p) - ((c + a : ℕ) : ℂ) ^ p =
              -(((b : ℝ) ^ p + ((c + a : ℕ) : ℝ) ^ p : ℝ) : ℂ) := by push_cast; ring
          rw [hcast, norm_neg, Complex.norm_of_nonneg (by positivity)]
        rw [hrhs_norm] at hnorm
        have hgt : 2 * (c : ℝ) * (((c : ℝ) ^ (p - 1)) / 2) <
            2 * (c : ℝ) * ‖∏ j ∈ Finset.Ico 1 p,
              (-(b : ℂ) - (((c + a : ℕ) : ℂ)) * (primOmega p) ^ j)‖ := by
          rw [hnorm]
          have h1 : 2 * (c : ℝ) * (((c : ℝ) ^ (p - 1)) / 2) = (c : ℝ) ^ p := by
            have : (c : ℝ) * (c : ℝ) ^ (p - 1) = (c : ℝ) ^ p := by
              rw [← pow_succ', Nat.sub_add_cancel hpp.one_le]
            linarith
          rw [h1]
          have hca_ge : (c : ℝ) ^ p ≤ ((c + a : ℕ) : ℝ) ^ p :=
            pow_le_pow_left₀ (by positivity) (by exact_mod_cast Nat.le_add_right c a) p
          have hb_pos_p : (0 : ℝ) < (b : ℝ) ^ p := pow_pos (Nat.cast_pos.mpr hb) p
          linarith
        exact lt_of_mul_lt_mul_left hgt (by positivity)
    · have hc_odd : Odd c := Nat.not_even_iff_odd.mp hc_ev
      obtain ⟨p, hpp, hpc⟩ := Nat.exists_prime_and_dvd (by omega : c ≠ 1)
      have hp2 : p ≠ 2 := by
        intro h2; subst h2
        exact hc_ev (even_iff_two_dvd.mpr hpc)
      have hp3 : 3 ≤ p := by
        have := hpp.two_le
        omega
      have hodd_p : Odd p := hpp.odd_of_ne_two hp2
      have hpS : p ∈ S := Nat.mem_primeFactors.mpr ⟨hpp, dvd_mul_of_dvd_right hpc (a * b), habc_ne⟩
      have hcop_ap : Nat.Coprime a p :=
        (hpp.coprime_iff_not_dvd.mpr fun hpa =>
          hpp.not_dvd_one (hcop_ac.gcd_eq_one ▸ Nat.dvd_gcd hpa hpc)).symm
      refine ⟨p, hpS, hp2, ?_⟩
      rw [← norm_prod, hprod_Qt p hpS hpp hp2]
      have hzc_all : ∀ j : ℕ, (-((primOmega p) ^ j)) ^ c = -1 := by
        intro j
        rw [hc_odd.neg_pow]
        rcases hpc with ⟨kc, hkc⟩
        rw [← pow_mul, hkc, show j * (p * kc) = p * (j * kc) by ring,
          pow_mul, primOmega_pow_p hpp, one_pow]
      by_cases ha_ev : Even a
      · have hterm : ∀ j ∈ Finset.Ico 1 p,
            (c : ℂ) * ((-((primOmega p) ^ j)) ^ a - 1) - (a : ℂ) * ((-((primOmega p) ^ j)) ^ c - 1) =
              ((a : ℂ) - (b : ℂ)) - (-(c : ℂ)) * ((primOmega p) ^ j) ^ a := by
          intro j _
          rw [ha_ev.neg_pow, hzc_all j]
          dsimp [c]; push_cast; ring
        rw [Finset.prod_congr rfl hterm,
          prod_primOmega_pow_coprime hpp hcop_ap (fun z => ((a : ℂ) - (b : ℂ)) - (-(c : ℂ)) * z)]
        have hαβ : (((a : ℂ) - (b : ℂ)) - (-(c : ℂ))) = 2 * (a : ℂ) := by
          dsimp [c]; push_cast; ring
        have hval := prod_alpha_sub_beta_primOmega hpp ((a : ℂ) - (b : ℂ)) (-(c : ℂ))
          (neg_ne_zero.mpr (Nat.cast_ne_zero.mpr (by omega)))
        rw [hαβ, hodd_p.neg_pow] at hval
        have hnorm := congrArg norm hval
        rw [norm_mul, Complex.norm_mul, Complex.norm_two, Complex.norm_natCast] at hnorm
        have hsub_pos := real_pow_sub_gt_half hp3 hodd_p (Nat.cast_pos.mpr hb) (Nat.cast_pos.mpr ha)
        have hba_eq : ((b : ℝ) + (a : ℝ)) = (c : ℝ) := by dsimp [c]; push_cast; ring
        rw [hba_eq] at hsub_pos
        have hrhs_norm : ‖((a : ℂ) - (b : ℂ)) ^ p - -((c : ℂ) ^ p)‖ =
            (c : ℝ) ^ p - ((b : ℝ) - (a : ℝ)) ^ p := by
          have hodd_neg : ((a : ℝ) - (b : ℝ)) ^ p = -(((b : ℝ) - (a : ℝ)) ^ p) := by
            have : (a : ℝ) - (b : ℝ) = -((b : ℝ) - (a : ℝ)) := by ring
            rw [this, hodd_p.neg_pow]
          have hcast : ((a : ℂ) - (b : ℂ)) ^ p - -((c : ℂ) ^ p) =
              (((c : ℝ) ^ p - ((b : ℝ) - (a : ℝ)) ^ p : ℝ) : ℂ) := by
            push_cast
            have h1 := congrArg (fun x : ℝ => (x : ℂ)) hodd_neg
            push_cast at h1
            linear_combination h1
          have hpos_rhs : 0 ≤ (c : ℝ) ^ p - ((b : ℝ) - (a : ℝ)) ^ p := by
            have : 0 < (a : ℝ) * (c : ℝ) ^ (p - 1) := by positivity
            linarith
          rw [hcast, Complex.norm_of_nonneg hpos_rhs]
        rw [hrhs_norm] at hnorm
        have hgt : 2 * (a : ℝ) * (((c : ℝ) ^ (p - 1)) / 2) <
            2 * (a : ℝ) * ‖∏ j ∈ Finset.Ico 1 p,
              (((a : ℂ) - (b : ℂ)) - (-(c : ℂ)) * (primOmega p) ^ j)‖ := by
          rw [hnorm]
          linarith
        exact lt_of_mul_lt_mul_left hgt (by positivity)
      · have ha_odd : Odd a := Nat.not_even_iff_odd.mp ha_ev
        have hterm : ∀ j ∈ Finset.Ico 1 p,
            (c : ℂ) * ((-((primOmega p) ^ j)) ^ a - 1) - (a : ℂ) * ((-((primOmega p) ^ j)) ^ c - 1) =
              ((a : ℂ) - (b : ℂ)) - (c : ℂ) * ((primOmega p) ^ j) ^ a := by
          intro j _
          rw [ha_odd.neg_pow, hzc_all j]
          dsimp [c]; push_cast; ring
        rw [Finset.prod_congr rfl hterm,
          prod_primOmega_pow_coprime hpp hcop_ap (fun z => ((a : ℂ) - (b : ℂ)) - (c : ℂ) * z)]
        have hαβ : (((a : ℂ) - (b : ℂ)) - (c : ℂ)) = -(2 * (b : ℂ)) := by
          dsimp [c]; push_cast; ring
        have hval := prod_alpha_sub_beta_primOmega hpp ((a : ℂ) - (b : ℂ)) (c : ℂ)
          (Nat.cast_ne_zero.mpr (by omega))
        rw [hαβ] at hval
        have hnorm := congrArg norm hval
        rw [norm_mul, norm_neg, Complex.norm_mul, Complex.norm_two, Complex.norm_natCast] at hnorm
        have hsub_pos := real_pow_sub_gt_half hp3 hodd_p (Nat.cast_pos.mpr ha) (Nat.cast_pos.mpr hb)
        have hab_eq : ((a : ℝ) + (b : ℝ)) = (c : ℝ) := by dsimp [c]; push_cast; ring
        rw [hab_eq] at hsub_pos
        have hrhs_norm : ‖((a : ℂ) - (b : ℂ)) ^ p - (c : ℂ) ^ p‖ =
            (c : ℝ) ^ p - ((a : ℝ) - (b : ℝ)) ^ p := by
          have hcast : ((a : ℂ) - (b : ℂ)) ^ p - (c : ℂ) ^ p =
              -((((c : ℝ) ^ p - ((a : ℝ) - (b : ℝ)) ^ p : ℝ)) : ℂ) := by push_cast; ring
          have hpos_rhs : 0 ≤ (c : ℝ) ^ p - ((a : ℝ) - (b : ℝ)) ^ p := by
            have : 0 < (b : ℝ) * (c : ℝ) ^ (p - 1) := by positivity
            linarith
          rw [hcast, norm_neg, Complex.norm_of_nonneg hpos_rhs]
        rw [hrhs_norm] at hnorm
        have hgt : 2 * (b : ℝ) * (((c : ℝ) ^ (p - 1)) / 2) <
            2 * (b : ℝ) * ‖∏ j ∈ Finset.Ico 1 p,
              (((a : ℂ) - (b : ℂ)) - (c : ℂ) * (primOmega p) ^ j)‖ := by
          rw [hnorm]
          linarith
        exact lt_of_mul_lt_mul_left hgt (by positivity)
  refine ⟨?_, ?_⟩
  · rcases hex_p with ⟨p, hpS, hp2, hp_bound⟩
    refine ⟨p, hpS, hp2, ?_⟩
    simpa [primOmega] using hp_bound
  · rcases hex_p with ⟨p, hpS, hp2, hp_bound⟩
    have hpp : p.Prime := Nat.prime_of_mem_primeFactors hpS
    have hp3 : 3 ≤ p := by have := hpp.two_le; omega
    set L1 : ℝ := ∑ k ∈ Q_tilde.support, |(Q_tilde.coeff k : ℝ)|
    have hL1_nonneg : 0 ≤ L1 := Finset.sum_nonneg (fun _ _ => abs_nonneg _)
    have hunit_bound : ∀ j ∈ Finset.Ico 1 p,
        ‖Polynomial.aeval (-((primOmega p) ^ j)) Q_tilde‖ ≤ L1 := by
      intro j _
      have hz_norm : ‖-((primOmega p) ^ j)‖ = 1 := by
        rw [norm_neg, norm_pow]
        unfold primOmega
        have hexp_im : 2 * (Real.pi : ℂ) * Complex.I / (p : ℂ) =
            (((2 * Real.pi / (p : ℝ) : ℝ) : ℂ) * Complex.I) := by
          push_cast; ring
        rw [hexp_im, Complex.norm_exp_ofReal_mul_I, one_pow]
      have haev : Polynomial.aeval (-((primOmega p) ^ j)) Q_tilde =
          ∑ k ∈ Q_tilde.support, (Q_tilde.coeff k : ℂ) * (-((primOmega p) ^ j)) ^ k := by
        rw [Polynomial.aeval_def, Polynomial.eval₂_eq_sum]
        rfl
      rw [haev]
      calc
        ‖∑ k ∈ Q_tilde.support, (Q_tilde.coeff k : ℂ) * (-((primOmega p) ^ j)) ^ k‖
            ≤ ∑ k ∈ Q_tilde.support, ‖(Q_tilde.coeff k : ℂ) * (-((primOmega p) ^ j)) ^ k‖ :=
              norm_sum_le _ _
        _ = L1 := by
            dsimp [L1]
            refine Finset.sum_congr rfl fun k _ => ?_
            rw [norm_mul, norm_pow, hz_norm, one_pow, mul_one, ← Complex.ofReal_intCast,
              Complex.norm_real, Real.norm_eq_abs]
    have hprod_le_L1 : ∏ j ∈ Finset.Ico 1 p,
        ‖Polynomial.aeval (-((primOmega p) ^ j)) Q_tilde‖ ≤ L1 ^ (p - 1) := by
      calc
        ∏ j ∈ Finset.Ico 1 p, ‖Polynomial.aeval (-((primOmega p) ^ j)) Q_tilde‖
            ≤ ∏ _j ∈ Finset.Ico 1 p, L1 :=
              Finset.prod_le_prod (fun _ _ => norm_nonneg _) hunit_bound
        _ = L1 ^ (p - 1) := by simp
    have hpow_lt : ((c : ℝ) ^ (p - 1)) / 2 < L1 ^ (p - 1) := lt_of_lt_of_le hp_bound hprod_le_L1
    by_contra hnot_gt
    have hle_div : L1 ≤ (c : ℝ) / Real.sqrt 2 := not_lt.mp hnot_gt
    have hL1_pow_le : L1 ^ (p - 1) ≤ ((c : ℝ) / Real.sqrt 2) ^ (p - 1) :=
      pow_le_pow_left₀ hL1_nonneg hle_div (p - 1)
    have hsqrt_ge1 : 1 ≤ Real.sqrt 2 := by
      rw [Real.le_sqrt zero_le_one (by norm_num)]
      norm_num
    have hsqrt_pow : (2 : ℝ) ≤ (Real.sqrt 2) ^ (p - 1) := by
      calc
        (2 : ℝ) = (Real.sqrt 2) ^ 2 := (Real.sq_sqrt (by norm_num)).symm
        _ ≤ (Real.sqrt 2) ^ (p - 1) := pow_le_pow_right₀ hsqrt_ge1 (by omega)
    have hdiv_le : ((c : ℝ) / Real.sqrt 2) ^ (p - 1) ≤ ((c : ℝ) ^ (p - 1)) / 2 := by
      rw [div_pow]
      exact div_le_div_of_nonneg_left (by positivity) (by norm_num) hsqrt_pow
    linarith

/-- **Prime-Power `p^e` (`e ≥ 2`) Polynomial-Derivative Cyclotomic Resonance Identity:**
At any root `ζ ∈ K` (`[IsDomain K]`) satisfying `ζ^{p^e} = 1` and `ζ^p ≠ 1` where `p^e ∣ (a + b)`
and `p ∣ R`, differentiating `𝒲_R(a, b) = (X - 1) (φ_p([p^{e-1}]_q) D_rest) Q̃_{a,b}` in `ℤ[X]`
proves the exact cleared-denominator resonance identity
`(ζ - 1)² (ζ^R - 1) D_rest(ζ) Q̃_{a,b}(ζ) · p^e = (a + b) (ζ^p - 1) (R (ζ^a - 1) - (ζ^{R a} - 1))`. -/
theorem habiro_quotient_prime_power_derivative_resonance_identity
    {K : Type} [CommRing K] [IsDomain K] (p e R a b : ℕ)
    (D_rest Q_tilde : ℤ[X]) (ζ : K)
    (he : 2 ≤ e) (hpc : p ^ e ∣ (a + b)) (_hpR : p ∣ R)
    (hζ_pe : ζ ^ (p ^ e) = 1) (hζ_p : ζ ^ p ≠ 1)
    (hfact : qFrobWronskian R a b =
      (X - 1) * (qFrob p (qInt (p ^ (e - 1))) * D_rest) * Q_tilde) :
    ((ζ - 1) ^ 2 * (ζ ^ R - 1) * Polynomial.aeval ζ D_rest * Polynomial.aeval ζ Q_tilde) *
        ((p ^ e : ℕ) : K) =
      (((a + b : ℕ) : K)) * (ζ ^ p - 1) * (((R : ℕ) : K) * (ζ ^ a - 1) - (ζ ^ (R * a) - 1)) := by
  have hp_pos : 1 ≤ p := by
    by_contra hp0
    have h0 : p = 0 := by omega
    subst h0
    simp at hζ_p
  have hpe_pos : 1 ≤ p ^ e := Nat.one_le_pow e p hp_pos
  set D_p : ℤ[X] := qFrob p (qInt (p ^ (e - 1)))
  set c : ℕ := a + b
  have hDp_mul : ((X : ℤ[X]) ^ p - 1) * D_p = (X : ℤ[X]) ^ (p ^ e) - 1 := by
    have h1 := congrArg (qFrob p) (X_sub_one_mul_qInt (p ^ (e - 1)))
    simp only [map_mul, map_sub, qFrob_X, map_one, qFrob_X_pow] at h1
    dsimp [D_p]
    rw [h1, show p * p ^ (e - 1) = p ^ e by
      conv_rhs => rw [show e = (e - 1) + 1 by omega, pow_succ']]
  have hDp_zero : Polynomial.aeval ζ D_p = 0 := by
    have hev := congrArg (Polynomial.aeval ζ) hDp_mul
    simp only [map_mul, map_sub, map_pow, Polynomial.aeval_X, map_one, hζ_pe, sub_self] at hev
    exact (mul_eq_zero.mp hev).resolve_left (sub_ne_zero.mpr hζ_p)
  have hW_zero : Polynomial.aeval ζ (qFrobWronskian R a b) = 0 := by
    rw [hfact]
    simp only [map_mul, hDp_zero, mul_zero, zero_mul]
  have hDp_der : ζ * (ζ ^ p - 1) * Polynomial.aeval ζ (Polynomial.derivative D_p) =
      ((p ^ e : ℕ) : K) := by
    have hder := congrArg (fun P : ℤ[X] => Polynomial.aeval ζ (Polynomial.derivative P)) hDp_mul
    rw [Polynomial.derivative_mul, Polynomial.derivative_sub, Polynomial.derivative_X_pow,
      Polynomial.derivative_one, sub_zero, Polynomial.derivative_sub, Polynomial.derivative_X_pow,
      Polynomial.derivative_one, sub_zero] at hder
    simp only [map_add, map_mul, hDp_zero, mul_zero, zero_add, Polynomial.aeval_C,
      map_sub, map_pow, Polynomial.aeval_X, map_one] at hder
    have hm := congrArg (fun x : K => ζ * x) hder
    dsimp at hm
    push_cast at hm
    rw [← mul_assoc] at hm
    rw [hm]
    have h1 : ζ * ζ ^ (p ^ e - 1) = 1 := by
      rw [← pow_succ', Nat.sub_add_cancel hpe_pos, hζ_pe]
    calc
      ζ * ((p : K) ^ e * ζ ^ (p ^ e - 1))
          = (p : K) ^ e * (ζ * ζ ^ (p ^ e - 1)) := by ring
      _ = ((p ^ e : ℕ) : K) := by rw [h1, mul_one]; push_cast; rfl
  have hW_der : Polynomial.aeval ζ (Polynomial.derivative (qFrobWronskian R a b)) =
      (ζ - 1) * Polynomial.aeval ζ D_rest * Polynomial.aeval ζ Q_tilde *
        Polynomial.aeval ζ (Polynomial.derivative D_p) := by
    have hrew : qFrobWronskian R a b = ((X - 1) * D_rest * Q_tilde) * D_p := by
      rw [hfact]; dsimp [D_p]; ring
    have hder := congrArg (fun P : ℤ[X] => Polynomial.aeval ζ (Polynomial.derivative P)) hrew
    rw [Polynomial.derivative_mul] at hder
    simp only [map_add, map_mul, map_sub, Polynomial.aeval_X, map_one, hDp_zero, mul_zero,
      zero_add] at hder
    exact hder
  have hsix_id : ((X : ℤ[X]) - 1) * ((X : ℤ[X]) ^ R - 1) * qFrobWronskian R a b =
      ((X : ℤ[X]) ^ a - 1) * ((X : ℤ[X]) ^ (R * c) - 1) -
        ((X : ℤ[X]) ^ c - 1) * ((X : ℤ[X]) ^ (R * a) - 1) := by
    have hfrobR : ∀ n : ℕ, ((X : ℤ[X]) ^ R - 1) * qFrob R (qInt n) = (X : ℤ[X]) ^ (R * n) - 1 := by
      intro n
      have h1 := congrArg (qFrob R) (X_sub_one_mul_qInt n)
      simpa [map_mul, map_sub, qFrob_X, map_one, qFrob_X_pow] using h1
    calc
      ((X : ℤ[X]) - 1) * ((X : ℤ[X]) ^ R - 1) * qFrobWronskian R a b
          = (((X - 1) * qInt a) * ((X ^ R - 1) * qFrob R (qInt c))) -
              (((X - 1) * qInt c) * ((X ^ R - 1) * qFrob R (qInt a))) := by
            unfold qFrobWronskian; dsimp [c]; ring
      _ = ((X : ℤ[X]) ^ a - 1) * ((X : ℤ[X]) ^ (R * c) - 1) -
            ((X : ℤ[X]) ^ c - 1) * ((X : ℤ[X]) ^ (R * a) - 1) := by
            rw [X_sub_one_mul_qInt a, X_sub_one_mul_qInt c, hfrobR c, hfrobR a]
  have hζ_c : ζ ^ c = 1 := by
    rcases hpc with ⟨k, hk⟩
    rw [hk, pow_mul, hζ_pe, one_pow]
  have hζ_Rc : ζ ^ (R * c) = 1 := by
    rw [mul_comm, pow_mul, hζ_c, one_pow]
  by_cases hc0 : c = 0
  · have ha0 : a = 0 := by dsimp [c] at hc0; omega
    have hb0 : b = 0 := by dsimp [c] at hc0; omega
    subst ha0 hb0
    have hW0 : qFrobWronskian R 0 0 = 0 := by simp [qFrobWronskian, qInt]
    rw [hW0, Polynomial.derivative_zero, map_zero] at hW_der
    calc
      ((ζ - 1) ^ 2 * (ζ ^ R - 1) * Polynomial.aeval ζ D_rest * Polynomial.aeval ζ Q_tilde) *
          ((p ^ e : ℕ) : K)
          = ((ζ - 1) * (ζ ^ R - 1) * (ζ * (ζ ^ p - 1))) *
              ((ζ - 1) * Polynomial.aeval ζ D_rest * Polynomial.aeval ζ Q_tilde *
                Polynomial.aeval ζ (Polynomial.derivative D_p)) := by
            rw [← hDp_der]; ring
      _ = 0 := by rw [← hW_der, mul_zero]
      _ = (((0 + 0 : ℕ) : K)) * (ζ ^ p - 1) * (((R : ℕ) : K) * (ζ ^ 0 - 1) - (ζ ^ (R * 0) - 1)) := by
            simp
  · by_cases hR0 : R = 0
    · subst hR0
      simp
    · have hc_ge1 : 1 ≤ c := Nat.pos_of_ne_zero hc0
      have hRc_ge1 : 1 ≤ R * c := Nat.mul_pos (Nat.pos_of_ne_zero hR0) hc_ge1
      have hsix_der := congrArg (fun P : ℤ[X] => Polynomial.aeval ζ (Polynomial.derivative P)) hsix_id
      simp only [Polynomial.derivative_mul,
        Polynomial.derivative_X_pow, Polynomial.derivative_X, Polynomial.derivative_one,
        map_add, map_sub, map_mul, map_pow, Polynomial.aeval_X, map_one, map_zero,
        Polynomial.aeval_C] at hsix_der
      rw [hW_zero, hζ_c, hζ_Rc] at hsix_der
      have hsix_clean : (ζ - 1) * (ζ ^ R - 1) *
          Polynomial.aeval ζ (Polynomial.derivative (qFrobWronskian R a b)) =
          (ζ ^ a - 1) * (((R : K) * (c : K)) * ζ ^ (R * c - 1)) -
            ((c : K) * ζ ^ (c - 1)) * (ζ ^ (R * a) - 1) := by
        push_cast at hsix_der ⊢
        linear_combination hsix_der
      have hm := congrArg (fun x : K => ζ * (ζ ^ p - 1) * x) hsix_clean
      have hpow_c : ζ * ζ ^ (c - 1) = 1 := by
        rw [← pow_succ', Nat.sub_add_cancel hc_ge1, hζ_c]
      have hpow_Rc : ζ * ζ ^ (R * c - 1) = 1 := by
        rw [← pow_succ', Nat.sub_add_cancel hRc_ge1, hζ_Rc]
      have hlhs_m : ζ * (ζ ^ p - 1) * ((ζ - 1) * (ζ ^ R - 1) *
          Polynomial.aeval ζ (Polynomial.derivative (qFrobWronskian R a b))) =
          ((ζ - 1) ^ 2 * (ζ ^ R - 1) * Polynomial.aeval ζ D_rest * Polynomial.aeval ζ Q_tilde) *
            ((p ^ e : ℕ) : K) := by
        rw [hW_der, ← hDp_der]
        ring
      have hrhs_m : ζ * (ζ ^ p - 1) *
          ((ζ ^ a - 1) * (((R : K) * (c : K)) * ζ ^ (R * c - 1)) -
            ((c : K) * ζ ^ (c - 1)) * (ζ ^ (R * a) - 1)) =
          ((c : ℕ) : K) * (ζ ^ p - 1) * (((R : ℕ) : K) * (ζ ^ a - 1) - (ζ ^ (R * a) - 1)) := by
        calc
          ζ * (ζ ^ p - 1) *
              ((ζ ^ a - 1) * (((R : K) * (c : K)) * ζ ^ (R * c - 1)) -
                ((c : K) * ζ ^ (c - 1)) * (ζ ^ (R * a) - 1))
              = (c : K) * (ζ ^ p - 1) *
                  ((R : K) * (ζ ^ a - 1) * (ζ * ζ ^ (R * c - 1)) -
                    (ζ * ζ ^ (c - 1)) * (ζ ^ (R * a) - 1)) := by ring
          _ = (c : K) * (ζ ^ p - 1) * ((R : K) * (ζ ^ a - 1) - (ζ ^ (R * a) - 1)) := by
                rw [hpow_Rc, hpow_c, mul_one, one_mul]
      rw [← hlhs_m, hm, hrhs_m]

/-- **Three-Way `b`-Leg Prime-Power `p^e` (`e ≥ 2`) Polynomial-Derivative Resonance Identity:**
By `qFrobWronskian_three_way`, when the high prime power divides an additive summand `p^e ∣ b`
rather than `a + b`, differentiating `(X - 1)(X^R - 1) 𝒲_R(a, b)` in `ℤ[X]` at any root `ζ ∈ K`
satisfying `ζ^{p^e} = 1` and `ζ^p ≠ 1` proves
`(ζ - 1)² (ζ^R - 1) D_rest(ζ) Q̃_{a,b}(ζ) · p^e = b (ζ^p - 1) (R ζ^{R a} (ζ^a - 1) - ζ^a (ζ^{R a} - 1))`. -/
theorem habiro_quotient_prime_power_b_leg_derivative_resonance_identity
    {K : Type} [CommRing K] [IsDomain K] (p e R a b : ℕ)
    (D_rest Q_tilde : ℤ[X]) (ζ : K)
    (he : 2 ≤ e) (hpb : p ^ e ∣ b) (_hpR : p ∣ R)
    (hζ_pe : ζ ^ (p ^ e) = 1) (hζ_p : ζ ^ p ≠ 1)
    (hfact : qFrobWronskian R a b =
      (X - 1) * (qFrob p (qInt (p ^ (e - 1))) * D_rest) * Q_tilde) :
    ((ζ - 1) ^ 2 * (ζ ^ R - 1) * Polynomial.aeval ζ D_rest * Polynomial.aeval ζ Q_tilde) *
        ((p ^ e : ℕ) : K) =
      ((b : ℕ) : K) * (ζ ^ p - 1) *
        (((R : ℕ) : K) * ζ ^ (R * a) * (ζ ^ a - 1) - ζ ^ a * (ζ ^ (R * a) - 1)) := by
  have hp_pos : 1 ≤ p := by
    by_contra hp0
    have h0 : p = 0 := by omega
    subst h0
    simp at hζ_p
  have hpe_pos : 1 ≤ p ^ e := Nat.one_le_pow e p hp_pos
  set D_p : ℤ[X] := qFrob p (qInt (p ^ (e - 1)))
  have hDp_mul : ((X : ℤ[X]) ^ p - 1) * D_p = (X : ℤ[X]) ^ (p ^ e) - 1 := by
    have h1 := congrArg (qFrob p) (X_sub_one_mul_qInt (p ^ (e - 1)))
    simp only [map_mul, map_sub, qFrob_X, map_one, qFrob_X_pow] at h1
    dsimp [D_p]
    rw [h1, show p * p ^ (e - 1) = p ^ e by
      conv_rhs => rw [show e = (e - 1) + 1 by omega, pow_succ']]
  have hDp_zero : Polynomial.aeval ζ D_p = 0 := by
    have hev := congrArg (Polynomial.aeval ζ) hDp_mul
    simp only [map_mul, map_sub, map_pow, Polynomial.aeval_X, map_one, hζ_pe, sub_self] at hev
    exact (mul_eq_zero.mp hev).resolve_left (sub_ne_zero.mpr hζ_p)
  have hW_zero : Polynomial.aeval ζ (qFrobWronskian R a b) = 0 := by
    rw [hfact]
    simp only [map_mul, hDp_zero, mul_zero, zero_mul]
  have hDp_der : ζ * (ζ ^ p - 1) * Polynomial.aeval ζ (Polynomial.derivative D_p) =
      ((p ^ e : ℕ) : K) := by
    have hder := congrArg (fun P : ℤ[X] => Polynomial.aeval ζ (Polynomial.derivative P)) hDp_mul
    rw [Polynomial.derivative_mul, Polynomial.derivative_sub, Polynomial.derivative_X_pow,
      Polynomial.derivative_one, sub_zero, Polynomial.derivative_sub, Polynomial.derivative_X_pow,
      Polynomial.derivative_one, sub_zero] at hder
    simp only [map_add, map_mul, hDp_zero, mul_zero, zero_add, Polynomial.aeval_C,
      map_sub, map_pow, Polynomial.aeval_X, map_one] at hder
    have hm := congrArg (fun x : K => ζ * x) hder
    dsimp at hm
    push_cast at hm
    rw [← mul_assoc] at hm
    rw [hm]
    have h1 : ζ * ζ ^ (p ^ e - 1) = 1 := by
      rw [← pow_succ', Nat.sub_add_cancel hpe_pos, hζ_pe]
    calc
      ζ * ((p : K) ^ e * ζ ^ (p ^ e - 1))
          = (p : K) ^ e * (ζ * ζ ^ (p ^ e - 1)) := by ring
      _ = ((p ^ e : ℕ) : K) := by rw [h1, mul_one]; push_cast; rfl
  have hW_der : Polynomial.aeval ζ (Polynomial.derivative (qFrobWronskian R a b)) =
      (ζ - 1) * Polynomial.aeval ζ D_rest * Polynomial.aeval ζ Q_tilde *
        Polynomial.aeval ζ (Polynomial.derivative D_p) := by
    have hrew : qFrobWronskian R a b = ((X - 1) * D_rest * Q_tilde) * D_p := by
      rw [hfact]; dsimp [D_p]; ring
    have hder := congrArg (fun P : ℤ[X] => Polynomial.aeval ζ (Polynomial.derivative P)) hrew
    rw [Polynomial.derivative_mul] at hder
    simp only [map_add, map_mul, map_sub, Polynomial.aeval_X, map_one, hDp_zero, mul_zero,
      zero_add] at hder
    exact hder
  have hthree_id : ((X : ℤ[X]) - 1) * ((X : ℤ[X]) ^ R - 1) * qFrobWronskian R a b =
      ((X : ℤ[X]) ^ (R * a) * ((X : ℤ[X]) ^ a - 1)) * ((X : ℤ[X]) ^ (R * b) - 1) -
        ((X : ℤ[X]) ^ a * ((X : ℤ[X]) ^ (R * a) - 1)) * ((X : ℤ[X]) ^ b - 1) := by
    have hfrobR : ∀ n : ℕ, ((X : ℤ[X]) ^ R - 1) * qFrob R (qInt n) = (X : ℤ[X]) ^ (R * n) - 1 := by
      intro n
      have h1 := congrArg (qFrob R) (X_sub_one_mul_qInt n)
      simpa [map_mul, map_sub, qFrob_X, map_one, qFrob_X_pow] using h1
    calc
      ((X : ℤ[X]) - 1) * ((X : ℤ[X]) ^ R - 1) * qFrobWronskian R a b
          = (X : ℤ[X]) ^ (R * a) * ((X - 1) * qInt a) * ((X ^ R - 1) * qFrob R (qInt b)) -
              (X : ℤ[X]) ^ a * ((X ^ R - 1) * qFrob R (qInt a)) * ((X - 1) * qInt b) := by
            rw [qFrobWronskian_three_way]; ring
      _ = ((X : ℤ[X]) ^ (R * a) * ((X : ℤ[X]) ^ a - 1)) * ((X : ℤ[X]) ^ (R * b) - 1) -
            ((X : ℤ[X]) ^ a * ((X : ℤ[X]) ^ (R * a) - 1)) * ((X : ℤ[X]) ^ b - 1) := by
            rw [X_sub_one_mul_qInt a, X_sub_one_mul_qInt b, hfrobR b, hfrobR a]
  have hζ_b : ζ ^ b = 1 := by
    rcases hpb with ⟨k, hk⟩
    rw [hk, pow_mul, hζ_pe, one_pow]
  have hζ_Rb : ζ ^ (R * b) = 1 := by
    rw [mul_comm, pow_mul, hζ_b, one_pow]
  by_cases hb0 : b = 0
  · subst hb0
    have hW0 : qFrobWronskian R a 0 = 0 := by simp [qFrobWronskian, mul_comm]
    rw [hW0, Polynomial.derivative_zero, map_zero] at hW_der
    calc
      ((ζ - 1) ^ 2 * (ζ ^ R - 1) * Polynomial.aeval ζ D_rest * Polynomial.aeval ζ Q_tilde) *
          ((p ^ e : ℕ) : K)
          = ((ζ - 1) * (ζ ^ R - 1) * (ζ * (ζ ^ p - 1))) *
              ((ζ - 1) * Polynomial.aeval ζ D_rest * Polynomial.aeval ζ Q_tilde *
                Polynomial.aeval ζ (Polynomial.derivative D_p)) := by
            rw [← hDp_der]; ring
      _ = 0 := by rw [← hW_der, mul_zero]
      _ = ((0 : ℕ) : K) * (ζ ^ p - 1) *
            (((R : ℕ) : K) * ζ ^ (R * a) * (ζ ^ a - 1) - ζ ^ a * (ζ ^ (R * a) - 1)) := by
            simp
  · by_cases hR0 : R = 0
    · subst hR0
      simp
    · have hb_ge1 : 1 ≤ b := Nat.pos_of_ne_zero hb0
      have hRb_ge1 : 1 ≤ R * b := Nat.mul_pos (Nat.pos_of_ne_zero hR0) hb_ge1
      have hthree_der := congrArg (fun P : ℤ[X] => Polynomial.aeval ζ (Polynomial.derivative P)) hthree_id
      simp only [Polynomial.derivative_mul,
        Polynomial.derivative_X_pow, Polynomial.derivative_X, Polynomial.derivative_one,
        map_add, map_sub, map_mul, map_pow, Polynomial.aeval_X, map_one, map_zero,
        Polynomial.aeval_C] at hthree_der
      rw [hW_zero, hζ_b, hζ_Rb] at hthree_der
      have hthree_clean : (ζ - 1) * (ζ ^ R - 1) *
          Polynomial.aeval ζ (Polynomial.derivative (qFrobWronskian R a b)) =
          (ζ ^ (R * a) * (ζ ^ a - 1)) * (((R : K) * (b : K)) * ζ ^ (R * b - 1)) -
            (ζ ^ a * (ζ ^ (R * a) - 1)) * ((b : K) * ζ ^ (b - 1)) := by
        push_cast at hthree_der ⊢
        linear_combination hthree_der
      have hm := congrArg (fun x : K => ζ * (ζ ^ p - 1) * x) hthree_clean
      have hpow_b : ζ * ζ ^ (b - 1) = 1 := by
        rw [← pow_succ', Nat.sub_add_cancel hb_ge1, hζ_b]
      have hpow_Rb : ζ * ζ ^ (R * b - 1) = 1 := by
        rw [← pow_succ', Nat.sub_add_cancel hRb_ge1, hζ_Rb]
      have hlhs_m : ζ * (ζ ^ p - 1) * ((ζ - 1) * (ζ ^ R - 1) *
          Polynomial.aeval ζ (Polynomial.derivative (qFrobWronskian R a b))) =
          ((ζ - 1) ^ 2 * (ζ ^ R - 1) * Polynomial.aeval ζ D_rest * Polynomial.aeval ζ Q_tilde) *
            ((p ^ e : ℕ) : K) := by
        rw [hW_der, ← hDp_der]
        ring
      have hrhs_m : ζ * (ζ ^ p - 1) *
          ((ζ ^ (R * a) * (ζ ^ a - 1)) * (((R : K) * (b : K)) * ζ ^ (R * b - 1)) -
            (ζ ^ a * (ζ ^ (R * a) - 1)) * ((b : K) * ζ ^ (b - 1))) =
          ((b : ℕ) : K) * (ζ ^ p - 1) *
            (((R : ℕ) : K) * ζ ^ (R * a) * (ζ ^ a - 1) - ζ ^ a * (ζ ^ (R * a) - 1)) := by
        calc
          ζ * (ζ ^ p - 1) *
              ((ζ ^ (R * a) * (ζ ^ a - 1)) * (((R : K) * (b : K)) * ζ ^ (R * b - 1)) -
                (ζ ^ a * (ζ ^ (R * a) - 1)) * ((b : K) * ζ ^ (b - 1)))
              = (b : K) * (ζ ^ p - 1) *
                  ((R : K) * ζ ^ (R * a) * (ζ ^ a - 1) * (ζ * ζ ^ (R * b - 1)) -
                    ζ ^ a * (ζ ^ (R * a) - 1) * (ζ * ζ ^ (b - 1))) := by ring
          _ = (b : K) * (ζ ^ p - 1) *
                ((R : K) * ζ ^ (R * a) * (ζ ^ a - 1) - ζ ^ a * (ζ ^ (R * a) - 1)) := by
                rw [hpow_Rb, hpow_b, mul_one, mul_one]
      rw [← hlhs_m, hm, hrhs_m]

/-! ### Signed-Sum Conditioning & Higham Summation Rounding Envelope -/

/-- Net signed sum `M = ∑_{i ∈ s} f_i`. -/
def sumMargin {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, f i

/-- Positive mass `P = ∑_{i ∈ s} max(f_i, 0)`. -/
def posMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, max (f i) 0

/-- Negative mass `N = ∑_{i ∈ s} max(-f_i, 0)`. -/
def negMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, max (-f i) 0

/-- Gross absolute mass `G = ∑_{i ∈ s} |f_i|`. -/
def grossMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, |f i|

/-- Gross-to-net summation condition number `κ = G / M`. -/
noncomputable def sumConditionNumber {ι : Type*} (s : Finset ι) (f : ι → ℝ) : ℝ :=
  grossMass s f / sumMargin s f

/-- Higham order-independent summation rounding envelope `|flSum - M| ≤ γ * G`. -/
def HighamSumBound {ι : Type*} (s : Finset ι) (f : ι → ℝ) (γ flSum : ℝ) : Prop :=
  |flSum - sumMargin s f| ≤ γ * grossMass s f

private theorem posMass_sub_negMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) :
    posMass s f - negMass s f = sumMargin s f := by
  unfold posMass negMass sumMargin
  rw [← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  rcases le_total 0 (f i) with hx | hx
  · rw [max_eq_left hx, max_eq_right (neg_nonpos.mpr hx), sub_zero]
  · rw [max_eq_right hx, max_eq_left (neg_nonneg.mpr hx)]; ring

private theorem posMass_add_negMass {ι : Type*} (s : Finset ι) (f : ι → ℝ) :
    posMass s f + negMass s f = grossMass s f := by
  unfold posMass negMass grossMass
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  rcases le_total 0 (f i) with hx | hx
  · rw [max_eq_left hx, max_eq_right (neg_nonpos.mpr hx), add_zero, abs_of_nonneg hx]
  · rw [max_eq_right hx, max_eq_left (neg_nonneg.mpr hx), zero_add, abs_of_nonpos hx]

private theorem sumConditionNumber_eq_one_iff_nonneg {ι : Type*} {s : Finset ι} {f : ι → ℝ}
    (hM : 0 < sumMargin s f) :
    sumConditionNumber s f = 1 ↔ ∀ i ∈ s, 0 ≤ f i := by
  unfold sumConditionNumber
  rw [div_eq_one_iff_eq hM.ne']
  have hdiff : grossMass s f - sumMargin s f = 2 * negMass s f := by
    linarith [posMass_sub_negMass s f, posMass_add_negMass s f]
  constructor
  · intro heq i hi
    have hN : negMass s f = 0 := by linarith
    have hzero : max (-f i) 0 = 0 :=
      (Finset.sum_eq_zero_iff_of_nonneg fun j _ => le_max_right (-f j) 0).mp hN i hi
    have hle : -f i ≤ 0 := by
      have := le_max_left (-f i) 0
      linarith
    linarith
  · intro hnn
    have hN : negMass s f = 0 := by
      unfold negMass
      exact Finset.sum_eq_zero fun i hi => max_eq_right (neg_nonpos.mpr (hnn i hi))
    linarith

private theorem rounding_only_flip_of_kappa_gt {ι : Type*} {s : Finset ι} {f : ι → ℝ} {γ : ℝ}
    (hM : 0 < sumMargin s f) (hgt : 1 < γ * sumConditionNumber s f) :
    ∃ flSum : ℝ, HighamSumBound s f γ flSum ∧ flSum < 0 := by
  have hG : 0 < grossMass s f := by
    have hnn : 0 ≤ negMass s f := Finset.sum_nonneg fun _ _ => le_max_right _ _
    linarith [posMass_sub_negMass s f, posMass_add_negMass s f]
  have hγG : sumMargin s f < γ * grossMass s f := by
    unfold sumConditionNumber at hgt
    have hmul : γ * (grossMass s f / sumMargin s f) = γ * grossMass s f / sumMargin s f := by ring
    rw [hmul, one_lt_div hM] at hgt
    exact hgt
  refine ⟨sumMargin s f - γ * grossMass s f, ?_, by linarith⟩
  unfold HighamSumBound
  have hγ : 0 ≤ γ := by nlinarith
  have hsub : sumMargin s f - γ * grossMass s f - sumMargin s f = -(γ * grossMass s f) := by ring
  rw [hsub, abs_neg, abs_of_nonneg (mul_nonneg hγ hG.le)]

/-- **Higham Condition-Number Explosion (`κ > √2 c / (R(R - 1))`), Forced Negative Coefficients &
Floating-Point Summation Sign-Flip Bridge:**
1. `κ(Q̃_{a,b}) > √2 c / (R (R - 1))`;
2. Whenever `R (R - 1) ≤ √2 c`, `Q̃_{a,b}` is forced to have at least one strictly negative
   coefficient `Q̃_{a,b}.coeff k < 0`;
3. Whenever the rounding envelope `γ ≥ 0` satisfies `R (R - 1) ≤ √2 γ c`, the Higham summation
   envelope `HighamSumBound` admits a strictly negative rounded sum `flSum < 0` despite
   `Q̃_{a,b}(1) = R (R - 1) / 2 > 0`. -/
theorem habiro_quotient_higham_kappa_explosion_and_float_flip
    (Q_tilde : ℤ[X]) (R c : ℕ) (γ : ℝ)
    (hR : 2 ≤ R) (hc : 3 ≤ c)
    (heval1 : 2 * Q_tilde.eval 1 = (R : ℤ) * ((R : ℤ) - 1))
    (hl1 : (c : ℝ) / Real.sqrt 2 < ∑ k ∈ Q_tilde.support, |(Q_tilde.coeff k : ℝ)|) :
    let fQ : ℕ → ℝ := fun k => (Q_tilde.coeff k : ℝ)
    (Real.sqrt 2 * (c : ℝ)) / ((R : ℝ) * ((R : ℝ) - 1)) < sumConditionNumber Q_tilde.support fQ ∧
      ((R : ℝ) * ((R : ℝ) - 1) ≤ Real.sqrt 2 * (c : ℝ) →
        ∃ k ∈ Q_tilde.support, Q_tilde.coeff k < 0) ∧
      (0 ≤ γ → (R : ℝ) * ((R : ℝ) - 1) ≤ Real.sqrt 2 * γ * (c : ℝ) →
        ∃ flSum : ℝ, HighamSumBound Q_tilde.support fQ γ flSum ∧ flSum < 0) := by
  intro fQ
  have hR_real : (2 : ℝ) ≤ (R : ℝ) := by exact_mod_cast hR
  have hc_pos : (0 : ℝ) < (c : ℝ) := Nat.cast_pos.mpr (by omega)
  have hRR_pos : (0 : ℝ) < (R : ℝ) * ((R : ℝ) - 1) := by nlinarith
  have hmargin_eq : sumMargin Q_tilde.support fQ = ((R : ℝ) * ((R : ℝ) - 1)) / 2 := by
    unfold sumMargin
    let q1 : ℤ := Polynomial.eval (1 : ℤ) Q_tilde
    have hev_int : q1 = ∑ k ∈ Q_tilde.support, Q_tilde.coeff k := by
      dsimp [q1]
      rw [Polynomial.eval_eq_sum]
      simp [Polynomial.sum_def]
    have hev_sum : (q1 : ℝ) = ∑ k ∈ Q_tilde.support, (Q_tilde.coeff k : ℝ) := by
      rw [hev_int]
      push_cast
      rfl
    have hevR : 2 * (q1 : ℝ) = (R : ℝ) * ((R : ℝ) - 1) := by
      dsimp [q1]
      exact_mod_cast heval1
    dsimp [fQ]
    linarith
  have hM_pos : 0 < sumMargin Q_tilde.support fQ := by
    rw [hmargin_eq]; positivity
  have hgross_gt : (c : ℝ) / Real.sqrt 2 < grossMass Q_tilde.support fQ := hl1
  have hkappa_gt : (Real.sqrt 2 * (c : ℝ)) / ((R : ℝ) * ((R : ℝ) - 1)) <
      sumConditionNumber Q_tilde.support fQ := by
    unfold sumConditionNumber
    rw [hmargin_eq]
    have hsqrt_pos : (0 : ℝ) < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
    have hrew : ((c : ℝ) / Real.sqrt 2) / (((R : ℝ) * ((R : ℝ) - 1)) / 2) =
        (Real.sqrt 2 * (c : ℝ)) / ((R : ℝ) * ((R : ℝ) - 1)) := by
      field_simp [ne_of_gt hsqrt_pos, ne_of_gt hRR_pos]
      rw [Real.sq_sqrt (by norm_num)]
    rw [← hrew]
    exact div_lt_div_of_pos_right hgross_gt (by positivity)
  refine ⟨hkappa_gt, ?_, ?_⟩
  · intro hthresh
    have h1_le : 1 ≤ (Real.sqrt 2 * (c : ℝ)) / ((R : ℝ) * ((R : ℝ) - 1)) :=
      (one_le_div hRR_pos).mpr hthresh
    have hkappa_ne1 : sumConditionNumber Q_tilde.support fQ ≠ 1 :=
      ne_of_gt (lt_of_le_of_lt h1_le hkappa_gt)
    have hnot_nonneg : ¬ (∀ k ∈ Q_tilde.support, 0 ≤ fQ k) :=
      fun hall => hkappa_ne1 ((sumConditionNumber_eq_one_iff_nonneg hM_pos).mpr hall)
    by_contra hno_neg
    apply hnot_nonneg
    intro k hk
    by_contra hlt
    have hneg_int : Q_tilde.coeff k < 0 := by
      have hltR : (Q_tilde.coeff k : ℝ) < 0 := not_le.mp hlt
      exact_mod_cast hltR
    exact hno_neg ⟨k, hk, hneg_int⟩
  · intro hγ hγ_thresh
    have hγ_pos : 0 < γ := by
      by_contra hle0
      have h0 : γ = 0 := le_antisymm (not_lt.mp hle0) hγ
      rw [h0] at hγ_thresh
      linarith
    have h1_lt : 1 < γ * sumConditionNumber Q_tilde.support fQ := by
      have h1_le : 1 ≤ γ * ((Real.sqrt 2 * (c : ℝ)) / ((R : ℝ) * ((R : ℝ) - 1))) := by
        have hrew : γ * ((Real.sqrt 2 * (c : ℝ)) / ((R : ℝ) * ((R : ℝ) - 1))) =
            (Real.sqrt 2 * γ * (c : ℝ)) / ((R : ℝ) * ((R : ℝ) - 1)) := by ring
        rw [hrew]
        exact (one_le_div hRR_pos).mpr hγ_thresh
      exact lt_of_le_of_lt h1_le (mul_lt_mul_of_pos_left hkappa_gt hγ_pos)
    exact rounding_only_flip_of_kappa_gt hM_pos h1_lt

end CyclotomicHabiroResonanceAndHighamFlip

end StandaloneProofs.NumberTheory.BrandtIsotropicFlagAndGaloisWronskianHolonomy
