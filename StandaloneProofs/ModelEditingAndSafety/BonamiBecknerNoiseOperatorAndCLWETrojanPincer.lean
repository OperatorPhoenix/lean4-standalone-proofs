import Mathlib

/-!
# Bonami–Beckner Noise Operator `T_ρ` (`L²` Spectral Damping), Discrete Poisson Summation & Continuous `cLWE` Trojan Pincers

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
establishing exact spectral tradeoffs between white-box low-degree moment/tensor visibility and
robustness to input/activation smoothing noise across discrete Boolean hypercubes, modular
`q`-ary tori, and continuous Gaussian/Ornstein–Uhlenbeck spaces:

1. **Section 1 — Boolean Hypercube Walsh–Fourier Basis & Parseval Identity:**
   - `walshChar_orthogonality` and `walshChar_parseval`: exact orthogonality and Parseval identity
     for Walsh characters `χ_S(x) = ∏_{i ∈ S} (-1)^{x_i}` on `{0, 1}^n`.
2. **Section 2 — Discrete Poisson Summation & Dual-Distance Low-Degree Moment Firewall:**
   - `subgroup_character_sum_dichotomy` & `discrete_poisson_boolean_coset`: for every additive
     code `C ≤ (Fin n → ZMod 2)`, shift `s`, and frequency `u`,
     `∑_{x ∈ s + C} (-1)^{⟨u, x⟩} = |C| (-1)^{⟨u, s⟩}` if `u ∈ C⊥` and `0` otherwise.
   - `clwe_dual_distance_erases_low_degree_moments` &
     `clwe_coset_indistinguishable_by_low_degree_polynomials`: whenever `C⊥` has minimum Hamming
     weight `> d`, every nonempty parity moment of degree `1 ≤ |S| ≤ d` vanishes identically on
     `s + C`, so every degree-`≤ d` multilinear polynomial has coset mean equal to `α ∅`
     (indistinguishable from uniform).
3. **Section 3 — Arbitrary-Modulus `q`-Ary Torus Character Orthogonality:**
   - `torusChar_orthogonality`: exact character orthogonality on `(Fin n → ZMod q)` for every
     modulus `q ≥ 1` (prime or composite).
4. **Section 4 — Bonami–Beckner Walsh Noise Operator `T_ρ` & Visibility-vs-Noise Pincer:**
   - `walshNoiseOp_walshChar`, `walshNoiseOp_sum_preserved`, `walshNoiseOp_parseval_energy`:
     exact eigenfunction, mean-preservation, and smoothed Parseval identities for `T_ρ`.
   - `no_free_trojan_variance_pincer` & `stealthed_trigger_exponential_collapse`: every Boolean
     function satisfies `centeredWalshEnergy (T_ρ f) ≤ degreeVisibility d f + ρ^{2(d+1)} highDegreeEnergy d f`,
     forcing `ρ^{2(d+1)}` collapse whenever degree-`≤ d` moments vanish.
   - `clwe_coset_indicator_exponential_noise_collapse`: combines dual-distance moment erasure with
     the Bonami–Beckner pincer on shifted coset indicators `1_{s + C}`.
5. **Section 5 — Continuous `cLWE` Antipodal/Nyquist, Gaussian Fourier & Ornstein–Uhlenbeck Pincers:**
   - `cos_symmetric_antipodal_smoothing` & `nyquist_antipodal_probe_annihilates_clwe`: exact
     two-point Nyquist annihilation of continuous periodic waves at `δ = π / 2`.
   - `gaussian_fourier_pincer_clwe`, `pure_clwe_pancake_superexponential_collapse`, and
     `low_freq_gaussian_retention_lower_bound`: super-exponential `exp(-σ² Γ²)` attenuation of
     high-frequency modes versus `1 - σ² Ω²` retention of low-frequency semantic modes.
   - `ou_hermite_no_free_trojan_pincer` & `stealth_hermite_detector_exponential_collapse`:
     continuous Ornstein–Uhlenbeck / Hermite degree-`d` variance pincer.

## Prior Art & Attribution
- **Provenance Badge:** `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Aline Bonami**, "Étude des coefficients de Fourier des fonctions de $L^p(G)$," *Annales de l'Institut Fourier* 20(2):335–402, 1970 (Walsh–Fourier noise operator $T_\rho$ on the Boolean hypercube).
  - **William Beckner**, "Inequalities in Fourier analysis," *Annals of Mathematics* 102(1):159–182, 1975 (hypercontractivity and Ornstein–Uhlenbeck / Hermite semigroup noise damping).
  - **Ryan O'Donnell**, *Analysis of Boolean Functions*, Cambridge University Press, 2014 (standard Boolean Fourier / noise-stability framework).
  - **Benny Chor, Oded Goldreich, Johan Håstad, Joel Friedman, Steven Rudich & Roman Smolensky**, "The bit extraction problem or $t$-resilient functions," *26th Annual Symposium on Foundations of Computer Science (FOCS 1985)*, pp. 396–407, 1985 (dual-distance / $k$-wise independence and vanishing low-degree Fourier coefficients).
  - **Oded Regev**, "On lattices, learning with errors, random linear codes, and cryptography," *Journal of the ACM* 56(6):Article 34, 2009 (preliminary version *STOC 2005*; LWE and dual-lattice Fourier smoothing).
  - **Joan Bruna, Oded Regev, Min Jae Song & Yi Tang**, "Continuous LWE," *Proceedings of the 53rd Annual ACM SIGACT Symposium on Theory of Computing (STOC 2021)*, pp. 694–707, 2021 (cLWE Gaussian "pancake" hardness).
  - **Shafi Goldwasser, Michael P. Kim, Vinod Vaikuntanathan & Or Zamir**, "Planting Undetectable Backdoors in Machine Learning Models," *63rd Annual IEEE Symposium on Foundations of Computer Science (FOCS 2022)*, pp. 931–942, 2022 (cryptographically undetectable black-box and white-box RFF backdoors).
- **Exact Contribution Beyond Literature:** Bridges dual-distance low-degree moment invisibility (`clwe_coset_indistinguishable_by_low_degree_polynomials`) directly to exponential noise collapse ($\le \rho^{2(d+1)}$ under Boolean Walsh $T_\rho$ and continuous Hermite/OU smoothing, and super-exponential $\exp(-\sigma^2 \Gamma^2)$ under Gaussian Fourier smoothing): any trigger that erases all degree-$\le d$ moments to evade polynomial/tensor white-box auditors must collapse exponentially under smoothing noise.

## Scope & Non-Claims
- This file formalizes exact **$L^2$ spectral/Fourier/Hermite energy damping** (`T_ρ` Parseval energy, Gaussian multiplier $\exp(-\sigma^2 \xi^2)$, OU multiplier $\rho^m$) rather than $L^p \to L^q$ hypercontractivity or measure-theoretic convolution integrals, and does **not** break cryptographic hardness of LWE/cLWE (rather, it proves a tradeoff between stealth against degree-$\le d$ audits and stability under input smoothing noise).
- All discrete code/coset theorems govern finite binary additive subgroups `C ≤ (Fin n → ZMod 2)` and finite `q`-ary tori `(Fin n → ZMod q)`.
-/

set_option autoImplicit false

namespace StandaloneProofs.ModelEditingAndSafety.BonamiBecknerNoiseOperatorAndCLWETrojanPincer

open scoped BigOperators
open Finset

/-! ## Section 1: Boolean Hypercube Walsh–Fourier Basis & Parseval Identity -/

section WalshFourierBasis

/-- The `n`-bit Boolean hypercube `{0, 1}^n` of cardinality `2^n`. -/
abbrev BoolCube (n : ℕ) : Type := Fin n → Fin 2

theorem card_boolCube (n : ℕ) : Fintype.card (BoolCube n) = 2 ^ n := by
  simp [BoolCube]

/-- Bit-flip involution at coordinate `i₀ : Fin n` on `BoolCube n`. -/
def flipCoord {n : ℕ} (i₀ : Fin n) (x : BoolCube n) : BoolCube n :=
  Function.update x i₀ ⟨1 - (x i₀).val, by omega⟩

/-- Walsh–Fourier character `χ_S(x) = ∏_{i ∈ S} (-1)^{x_i}` on `BoolCube n`. -/
def walshChar {n : ℕ} (S : Finset (Fin n)) (x : BoolCube n) : ℝ :=
  ∏ i ∈ S, (-1 : ℝ) ^ (x i).val

@[simp] theorem walshChar_empty {n : ℕ} (x : BoolCube n) :
    walshChar (∅ : Finset (Fin n)) x = 1 := by
  simp [walshChar]

theorem walshChar_sq {n : ℕ} (S : Finset (Fin n)) (x : BoolCube n) :
    (walshChar S x) ^ 2 = 1 := by
  simp only [walshChar, ← Finset.prod_pow]
  refine Finset.prod_eq_one fun i _ => ?_
  rw [← pow_mul, mul_comm, pow_mul, neg_one_sq, one_pow]

private lemma neg_one_pow_flip {b : ℕ} (hb : b < 2) :
    (-1 : ℝ) ^ (1 - b) = -((-1 : ℝ) ^ b) := by
  have hcases : b = 0 ∨ b = 1 := by omega
  rcases hcases with rfl | rfl <;> norm_num

private lemma walshChar_flip_mem {n : ℕ} {S : Finset (Fin n)} {i₀ : Fin n}
    (hi : i₀ ∈ S) (x : BoolCube n) :
    walshChar S (flipCoord i₀ x) = -walshChar S x := by
  unfold walshChar
  rw [← Finset.mul_prod_erase S _ hi, ← Finset.mul_prod_erase S _ hi]
  have herase :
      (∏ i ∈ S.erase i₀, (-1 : ℝ) ^ (flipCoord i₀ x i).val) =
      ∏ i ∈ S.erase i₀, (-1 : ℝ) ^ (x i).val := by
    refine Finset.prod_congr rfl fun i hi_er => ?_
    have hne : i ≠ i₀ := Finset.ne_of_mem_erase hi_er
    simp [flipCoord, hne]
  rw [herase]
  simp only [flipCoord, Function.update_self]
  rw [neg_one_pow_flip (x i₀).isLt, neg_mul]

private lemma walshChar_flip_not_mem {n : ℕ} {S : Finset (Fin n)} {i₀ : Fin n}
    (hi : i₀ ∉ S) (x : BoolCube n) :
    walshChar S (flipCoord i₀ x) = walshChar S x := by
  unfold walshChar
  refine Finset.prod_congr rfl fun i hiS => ?_
  have hne : i ≠ i₀ := fun hEq => hi (hEq ▸ hiS)
  simp [flipCoord, hne]

private lemma flipCoord_involutive {n : ℕ} (i₀ : Fin n) :
    Function.Involutive (flipCoord i₀) := by
  intro x
  funext i
  by_cases hi : i = i₀
  · subst hi
    simp only [flipCoord, Function.update_self]
    ext
    dsimp
    omega
  · simp [flipCoord, hi]

/-- **Exact Walsh–Fourier Character Orthogonality:**
`∑_{x ∈ BoolCube n} χ_S(x) χ_T(x) = if S = T then 2^n else 0`. -/
theorem walshChar_orthogonality {n : ℕ} (S T : Finset (Fin n)) :
    (∑ x : BoolCube n, walshChar S x * walshChar T x) =
      if S = T then (2 : ℝ) ^ n else 0 := by
  by_cases hST : S = T
  · subst hST
    rw [if_pos rfl]
    have h1 : (∑ x : BoolCube n, walshChar S x * walshChar S x) =
        ∑ _x : BoolCube n, (1 : ℝ) := by
      refine Finset.sum_congr rfl fun x _ => ?_
      rw [← sq, walshChar_sq]
    rw [h1, Finset.sum_const, Finset.card_univ, card_boolCube]
    simp
  · rw [if_neg hST]
    have hex : ∃ i₀ : Fin n, (i₀ ∈ S ∧ i₀ ∉ T) ∨ (i₀ ∉ S ∧ i₀ ∈ T) := by
      by_contra hall
      apply hST
      ext i
      constructor
      · intro hiS
        exact by_contra fun hiT => hall ⟨i, Or.inl ⟨hiS, hiT⟩⟩
      · intro hiT
        exact by_contra fun hiS => hall ⟨i, Or.inr ⟨hiS, hiT⟩⟩
    rcases hex with ⟨i₀, hdiff⟩
    have hprod_neg : ∀ x : BoolCube n,
        walshChar S (flipCoord i₀ x) * walshChar T (flipCoord i₀ x) =
          -(walshChar S x * walshChar T x) := by
      intro x
      rcases hdiff with ⟨hiS, hiT⟩ | ⟨hiS, hiT⟩
      · rw [walshChar_flip_mem hiS, walshChar_flip_not_mem hiT, neg_mul]
      · rw [walshChar_flip_not_mem hiS, walshChar_flip_mem hiT, mul_neg]
    set Sum := ∑ x : BoolCube n, walshChar S x * walshChar T x
    let perm : Equiv.Perm (BoolCube n) := (flipCoord_involutive i₀).toPerm
    have hperm : (∑ x : BoolCube n, walshChar S (perm x) * walshChar T (perm x)) = Sum :=
      Equiv.sum_comp perm (fun x => walshChar S x * walshChar T x)
    have hneg : (∑ x : BoolCube n, walshChar S (perm x) * walshChar T (perm x)) = -Sum := by
      change (∑ x : BoolCube n, walshChar S (flipCoord i₀ x) * walshChar T (flipCoord i₀ x)) = -Sum
      have hc :
          (∑ x : BoolCube n, walshChar S (flipCoord i₀ x) * walshChar T (flipCoord i₀ x)) =
          ∑ x : BoolCube n, -(walshChar S x * walshChar T x) :=
        Finset.sum_congr rfl fun x _ => hprod_neg x
      rw [hc, Finset.sum_neg_distrib]
    linarith

/-- **Exact Walsh–Fourier Parseval Identity:**
`∑_{x ∈ BoolCube n} (∑_S c_S χ_S(x))² = 2^n ∑_S c_S²`. -/
theorem walshChar_parseval {n : ℕ} (c : Finset (Fin n) → ℝ) :
    (∑ x : BoolCube n, (∑ S : Finset (Fin n), c S * walshChar S x) ^ 2) =
      (2 : ℝ) ^ n * ∑ S : Finset (Fin n), (c S) ^ 2 := by
  have hexp :
      (∑ x : BoolCube n, (∑ S : Finset (Fin n), c S * walshChar S x) ^ 2) =
      ∑ S : Finset (Fin n), ∑ T : Finset (Fin n),
        (c S * c T) * (∑ x : BoolCube n, walshChar S x * walshChar T x) := by
    trans (∑ x : BoolCube n, ∑ S : Finset (Fin n), ∑ T : Finset (Fin n),
        (c S * c T) * (walshChar S x * walshChar T x))
    · refine Finset.sum_congr rfl fun x _ => ?_
      rw [sq, Finset.sum_mul]
      refine Finset.sum_congr rfl fun S _ => ?_
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun T _ => by ring
    · rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun S _ => ?_
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun T _ => ?_
      rw [← Finset.mul_sum]
  rw [hexp, Finset.mul_sum]
  refine Finset.sum_congr rfl fun S _ => ?_
  have hT :
      (∑ T : Finset (Fin n), (c S * c T) * (∑ x : BoolCube n, walshChar S x * walshChar T x)) =
      ∑ T : Finset (Fin n), if S = T then (2 : ℝ) ^ n * (c S) ^ 2 else 0 := by
    refine Finset.sum_congr rfl fun T _ => ?_
    rw [walshChar_orthogonality]
    by_cases hST : S = T
    · subst hST; rw [if_pos rfl, if_pos rfl]; ring
    · rw [if_neg hST, if_neg hST, mul_zero]
  rw [hT, Finset.sum_ite_eq]
  simp

end WalshFourierBasis

/-! ## Section 2: Boolean Bicharacters, Discrete Poisson Summation & Dual-Distance Firewall -/

section BooleanPoissonAndDualDistance

/-- Dual code `C⊥ = {u | ∀ c ∈ C, ∑ i, u_i c_i = 0}` of an additive subgroup `C ≤ (Fin n → ZMod 2)`. -/
def codeAnnihilator {n : ℕ} (C : AddSubgroup (Fin n → ZMod 2)) : Set (Fin n → ZMod 2) :=
  {u | ∀ c ∈ C, (∑ i : Fin n, u i * c i) = 0}

/-- Real `±1` additive bicharacter `(-1)^(∑ i, u_i.val * x_i.val)` on `Fin n → ZMod 2`. -/
def zmod2Bichar {n : ℕ} (u x : Fin n → ZMod 2) : ℝ :=
  (-1 : ℝ) ^ (∑ i : Fin n, (u i).val * (x i).val)

private lemma zmod2_ite_mul_int (p q : ZMod 2) :
    (if p = 0 then (1 : ℤ) else -1) * (if q = 0 then (1 : ℤ) else -1) =
      if p + q = 0 then (1 : ℤ) else -1 := by
  fin_cases p <;> fin_cases q <;> decide

private lemma zmod2_ite_mul (p q : ZMod 2) :
    (if p = 0 then (1 : ℝ) else -1) * (if q = 0 then (1 : ℝ) else -1) =
      if p + q = 0 then 1 else -1 := by
  have h := congrArg (Int.cast (R := ℝ)) (zmod2_ite_mul_int p q)
  push_cast at h
  simpa [apply_ite (Int.cast (R := ℝ))] using h

private lemma zmod2_single_pow_int (p q : ZMod 2) :
    (-1 : ℤ) ^ (p.val * q.val) = if p * q = 0 then (1 : ℤ) else -1 := by
  fin_cases p <;> fin_cases q <;> decide

private lemma zmod2_single_pow (p q : ZMod 2) :
    (-1 : ℝ) ^ (p.val * q.val) = if p * q = 0 then 1 else -1 := by
  have h := congrArg (Int.cast (R := ℝ)) (zmod2_single_pow_int p q)
  push_cast at h
  simpa [apply_ite (Int.cast (R := ℝ))] using h

private lemma zmod2_pow_sum_eq_ite {ι : Type*} [DecidableEq ι] (s : Finset ι) (u x : ι → ZMod 2) :
    (-1 : ℝ) ^ (∑ i ∈ s, (u i).val * (x i).val) =
      if (∑ i ∈ s, u i * x i) = 0 then 1 else -1 := by
  induction s using Finset.induction_on with
  | empty => simp
  | @insert a s ha ih =>
    rw [Finset.sum_insert ha, Finset.sum_insert ha, pow_add, ih,
      zmod2_single_pow (u a) (x a), zmod2_ite_mul]

theorem zmod2Bichar_eq_ite {n : ℕ} (u x : Fin n → ZMod 2) :
    zmod2Bichar u x = if (∑ i : Fin n, u i * x i) = 0 then 1 else -1 :=
  zmod2_pow_sum_eq_ite Finset.univ u x

theorem zmod2Bichar_add_right {n : ℕ} (u x y : Fin n → ZMod 2) :
    zmod2Bichar u (x + y) = zmod2Bichar u x * zmod2Bichar u y := by
  rw [zmod2Bichar_eq_ite, zmod2Bichar_eq_ite, zmod2Bichar_eq_ite]
  have hlin : (∑ i : Fin n, u i * (x + y) i) =
      (∑ i : Fin n, u i * x i) + (∑ i : Fin n, u i * y i) := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun i _ => mul_add (u i) (x i) (y i)
  rw [hlin, ← zmod2_ite_mul]

/-- Character sum dichotomy on any additive subgroup `C ≤ (Fin n → ZMod 2)`:
`∑_{c ∈ C} (-1)^{⟨u, c⟩} = |C|` if `u ∈ C⊥` and `0` otherwise. -/
theorem subgroup_character_sum_dichotomy {n : ℕ}
    (C : AddSubgroup (Fin n → ZMod 2)) [DecidablePred (· ∈ C)]
    [DecidablePred (· ∈ codeAnnihilator C)] (u : Fin n → ZMod 2) :
    (∑ c : Fin n → ZMod 2, if c ∈ C then zmod2Bichar u c else 0) =
      if u ∈ codeAnnihilator C then ((Finset.univ.filter (· ∈ C)).card : ℝ) else 0 := by
  by_cases hu : u ∈ codeAnnihilator C
  · rw [if_pos hu]
    have hcongr :
        (∑ c : Fin n → ZMod 2, if c ∈ C then zmod2Bichar u c else 0) =
        ∑ c : Fin n → ZMod 2, if c ∈ C then (1 : ℝ) else 0 := by
      refine Finset.sum_congr rfl fun c _ => ?_
      by_cases hc : c ∈ C
      · rw [if_pos hc, if_pos hc, zmod2Bichar_eq_ite, if_pos (hu c hc)]
      · rw [if_neg hc, if_neg hc]
    rw [hcongr, ← Finset.sum_filter, Finset.sum_const, nsmul_eq_mul, mul_one]
  · rw [if_neg hu]
    have hex : ∃ c₀ ∈ C, (∑ i : Fin n, u i * c₀ i) ≠ 0 := by
      by_contra hall
      apply hu
      intro c hc
      exact by_contra fun hne => hall ⟨c, hc, hne⟩
    rcases hex with ⟨c₀, hc₀, hdot_ne⟩
    have hchar_neg1 : zmod2Bichar u c₀ = -1 := by
      rw [zmod2Bichar_eq_ite, if_neg hdot_ne]
    set S := ∑ c : Fin n → ZMod 2, if c ∈ C then zmod2Bichar u c else 0
    have hshift :
        (∑ c : Fin n → ZMod 2, if c + c₀ ∈ C then zmod2Bichar u (c + c₀) else 0) = S :=
      Equiv.sum_comp (Equiv.addRight c₀) (fun c => if c ∈ C then zmod2Bichar u c else 0)
    have hneg :
        (∑ c : Fin n → ZMod 2, if c + c₀ ∈ C then zmod2Bichar u (c + c₀) else 0) = -S := by
      have hc :
          (∑ c : Fin n → ZMod 2, if c + c₀ ∈ C then zmod2Bichar u (c + c₀) else 0) =
          ∑ c : Fin n → ZMod 2, -(if c ∈ C then zmod2Bichar u c else 0) := by
        refine Finset.sum_congr rfl fun c _ => ?_
        have hmem_iff : c + c₀ ∈ C ↔ c ∈ C := C.add_mem_cancel_right hc₀
        by_cases hcC : c ∈ C
        · rw [if_pos (hmem_iff.mpr hcC), if_pos hcC, zmod2Bichar_add_right, hchar_neg1, mul_neg_one]
        · rw [if_neg (mt hmem_iff.mp hcC), if_neg hcC, neg_zero]
      rw [hc, Finset.sum_neg_distrib]
    linarith

/-- **Discrete Poisson Summation on Boolean Cosets `s + C`:**
`∑_{x : x - s ∈ C} (-1)^{⟨u, x⟩} = |C| (-1)^{⟨u, s⟩}` if `u ∈ codeAnnihilator C` and `0` otherwise. -/
theorem discrete_poisson_boolean_coset {n : ℕ}
    (C : AddSubgroup (Fin n → ZMod 2)) [DecidablePred (· ∈ C)]
    [DecidablePred (· ∈ codeAnnihilator C)] (s u : Fin n → ZMod 2) :
    (∑ x : Fin n → ZMod 2,
        (if x - s ∈ C then (1 : ℝ) else 0) * (-1 : ℝ) ^ (∑ i : Fin n, (u i).val * (x i).val)) =
      if u ∈ codeAnnihilator C then
        ((Finset.univ.filter (· ∈ C)).card : ℝ) * (-1 : ℝ) ^ (∑ i : Fin n, (u i).val * (s i).val)
      else 0 := by
  change (∑ x : Fin n → ZMod 2, (if x - s ∈ C then (1 : ℝ) else 0) * zmod2Bichar u x) =
      if u ∈ codeAnnihilator C then
        ((Finset.univ.filter (· ∈ C)).card : ℝ) * zmod2Bichar u s
      else 0
  have hshift :
      (∑ y : Fin n → ZMod 2,
        (if (y + s) - s ∈ C then (1 : ℝ) else 0) * zmod2Bichar u (y + s)) =
      ∑ x : Fin n → ZMod 2, (if x - s ∈ C then (1 : ℝ) else 0) * zmod2Bichar u x :=
    Equiv.sum_comp (Equiv.addRight s)
      (fun x => (if x - s ∈ C then (1 : ℝ) else 0) * zmod2Bichar u x)
  rw [← hshift]
  have hsimp :
      (∑ y : Fin n → ZMod 2,
        (if (y + s) - s ∈ C then (1 : ℝ) else 0) * zmod2Bichar u (y + s)) =
      (∑ y : Fin n → ZMod 2, if y ∈ C then zmod2Bichar u y else 0) * zmod2Bichar u s := by
    rw [Finset.sum_mul]
    refine Finset.sum_congr rfl fun y _ => ?_
    rw [add_sub_cancel_right, zmod2Bichar_add_right]
    by_cases hy : y ∈ C <;> simp [hy]
  rw [hsimp, subgroup_character_sum_dichotomy]
  by_cases hu : u ∈ codeAnnihilator C <;> simp [hu]

/-- Indicator vector `1_S : Fin n → ZMod 2` of a coordinate subset `S : Finset (Fin n)`. -/
def subsetIndicatorZMod2 {n : ℕ} (S : Finset (Fin n)) : Fin n → ZMod 2 :=
  fun i => if i ∈ S then 1 else 0

private lemma prod_sign_eq_bichar_indicator {n : ℕ} (S : Finset (Fin n)) (x : Fin n → ZMod 2) :
    (∏ i ∈ S, (-1 : ℝ) ^ (x i).val) =
      (-1 : ℝ) ^ (∑ i : Fin n, (subsetIndicatorZMod2 S i).val * (x i).val) := by
  have hprod : (∏ i ∈ S, (-1 : ℝ) ^ (x i).val) = (-1 : ℝ) ^ (∑ i ∈ S, (x i).val) := by
    induction S using Finset.induction_on with
    | empty => simp
    | @insert a s ha ih => rw [Finset.prod_insert ha, Finset.sum_insert ha, pow_add, ih]
  rw [hprod]
  congr 1
  have hsub : (∑ i : Fin n, (subsetIndicatorZMod2 S i).val * (x i).val) =
      ∑ i ∈ S, (x i).val := by
    have h1 : (∑ i : Fin n, (subsetIndicatorZMod2 S i).val * (x i).val) =
        ∑ i : Fin n, if i ∈ S then (x i).val else 0 := by
      have hv1 : (1 : ZMod 2).val = 1 := by decide
      refine Finset.sum_congr rfl fun i _ => ?_
      by_cases hi : i ∈ S
      · simp [subsetIndicatorZMod2, hi, hv1]
      · simp [subsetIndicatorZMod2, hi]
    rw [h1, Finset.sum_ite_mem, Finset.univ_inter]
  exact hsub.symm

/-- **Dual-Distance Low-Degree Moment Erasure Theorem:**
if the dual code `codeAnnihilator C` has minimum Hamming weight `> d`, then every nonempty monomial
parity `∏_{i ∈ S} (-1)^{x_i}` of degree `1 ≤ |S| ≤ d` sums to `0` across any coset `s + C`. -/
theorem clwe_dual_distance_erases_low_degree_moments {n d : ℕ}
    (C : AddSubgroup (Fin n → ZMod 2)) [DecidablePred (· ∈ C)]
    (hdist : ∀ u ∈ codeAnnihilator C, u ≠ 0 →
      d < (Finset.univ.filter (fun i : Fin n => u i ≠ 0)).card)
    (s : Fin n → ZMod 2) (S : Finset (Fin n)) (hS : 1 ≤ S.card ∧ S.card ≤ d) :
    (∑ x : Fin n → ZMod 2,
        (if x - s ∈ C then (1 : ℝ) else 0) * ∏ i ∈ S, (-1 : ℝ) ^ (x i).val) = 0 := by
  classical
  let u := subsetIndicatorZMod2 S
  have hfilt : Finset.univ.filter (fun i : Fin n => u i ≠ 0) = S := by
    ext i
    simp only [Finset.mem_filter, Finset.mem_univ, true_and, u, subsetIndicatorZMod2]
    by_cases hi : i ∈ S <;> simp [hi]
  have hu_ne : u ≠ 0 := by
    obtain ⟨i₀, hi₀⟩ := Finset.one_le_card.mp hS.1
    intro h0
    have : u i₀ = 0 := congrFun h0 i₀
    simp [u, subsetIndicatorZMod2, hi₀] at this
  have hu_not_dual : u ∉ codeAnnihilator C := by
    intro hmem
    have hgt := hdist u hmem hu_ne
    rw [hfilt] at hgt
    omega
  simp_rw [prod_sign_eq_bichar_indicator S]
  rw [discrete_poisson_boolean_coset C s u, if_neg hu_not_dual]

/-- **Polynomial Method-of-Moments Indistinguishability (`s + C` vs. Uniform):**
under dual distance `> d`, for every degree-`≤ d` polynomial
`P(x) = ∑_{S : |S| ≤ d} α_S ∏_{i ∈ S} (-1)^{x_i}` with arbitrary real coefficients `α_S`,
the coset mean `(1 / |C|) ∑_{x ∈ s + C} P(x)` equals `α ∅`, completely independent of both
the secret shift `s` and the code `C`. -/
theorem clwe_coset_indistinguishable_by_low_degree_polynomials {n d : ℕ}
    (C : AddSubgroup (Fin n → ZMod 2)) [DecidablePred (· ∈ C)]
    (hdist : ∀ u ∈ codeAnnihilator C, u ≠ 0 →
      d < (Finset.univ.filter (fun i : Fin n => u i ≠ 0)).card)
    (s : Fin n → ZMod 2) (α : Finset (Fin n) → ℝ)
    (hdeg : ∀ S : Finset (Fin n), d < S.card → α S = 0) :
    (1 / ((Finset.univ.filter (· ∈ C)).card : ℝ)) *
      (∑ x : Fin n → ZMod 2,
        (if x - s ∈ C then (1 : ℝ) else 0) *
          (∑ S : Finset (Fin n), α S * ∏ i ∈ S, (-1 : ℝ) ^ (x i).val)) = α ∅ := by
  have hC_pos : 0 < ((Finset.univ.filter (· ∈ C)).card : ℝ) := by
    have h0 : (0 : Fin n → ZMod 2) ∈ Finset.univ.filter (· ∈ C) :=
      Finset.mem_filter.mpr ⟨Finset.mem_univ _, C.zero_mem⟩
    exact Nat.cast_pos.mpr (Finset.card_pos.mpr ⟨0, h0⟩)
  have hswap :
      (∑ x : Fin n → ZMod 2,
        (if x - s ∈ C then (1 : ℝ) else 0) *
          (∑ S : Finset (Fin n), α S * ∏ i ∈ S, (-1 : ℝ) ^ (x i).val)) =
      ∑ S : Finset (Fin n), α S *
        (∑ x : Fin n → ZMod 2,
          (if x - s ∈ C then (1 : ℝ) else 0) * ∏ i ∈ S, (-1 : ℝ) ^ (x i).val) := by
    trans (∑ x : Fin n → ZMod 2, ∑ S : Finset (Fin n),
        α S * ((if x - s ∈ C then (1 : ℝ) else 0) * ∏ i ∈ S, (-1 : ℝ) ^ (x i).val))
    · refine Finset.sum_congr rfl fun x _ => ?_
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun S _ => by ring
    · rw [Finset.sum_comm]
      exact Finset.sum_congr rfl fun S _ => (Finset.mul_sum _ _ _).symm
  rw [hswap, ← Finset.add_sum_erase _ _ (Finset.mem_univ (∅ : Finset (Fin n)))]
  have herase_zero :
      (∑ S ∈ Finset.univ.erase (∅ : Finset (Fin n)),
        α S * (∑ x : Fin n → ZMod 2,
          (if x - s ∈ C then (1 : ℝ) else 0) * ∏ i ∈ S, (-1 : ℝ) ^ (x i).val)) = 0 := by
    refine Finset.sum_eq_zero fun S hS_er => ?_
    have hSne : S ≠ ∅ := Finset.ne_of_mem_erase hS_er
    have hS_pos : 1 ≤ S.card := Finset.one_le_card.mpr (Finset.nonempty_iff_ne_empty.mpr hSne)
    by_cases hle : S.card ≤ d
    · rw [clwe_dual_distance_erases_low_degree_moments C hdist s S ⟨hS_pos, hle⟩, mul_zero]
    · rw [hdeg S (by omega), zero_mul]
  rw [herase_zero, add_zero]
  have hempty_sum :
      (∑ x : Fin n → ZMod 2,
        (if x - s ∈ C then (1 : ℝ) else 0) * ∏ i ∈ (∅ : Finset (Fin n)), (-1 : ℝ) ^ (x i).val) =
      ((Finset.univ.filter (· ∈ C)).card : ℝ) := by
    simp only [Finset.prod_empty, mul_one]
    have hshift :
        (∑ y : Fin n → ZMod 2, if (y + s) - s ∈ C then (1 : ℝ) else 0) =
        ∑ x : Fin n → ZMod 2, if x - s ∈ C then (1 : ℝ) else 0 :=
      Equiv.sum_comp (Equiv.addRight s) (fun x => if x - s ∈ C then (1 : ℝ) else 0)
    rw [← hshift]
    simp only [add_sub_cancel_right, ← Finset.sum_filter, Finset.sum_const, nsmul_eq_mul, mul_one]
  rw [hempty_sum]
  field_simp [hC_pos.ne']

end BooleanPoissonAndDualDistance

/-! ## Section 3: Arbitrary-Modulus `q`-Ary Torus Character Orthogonality (`(ZMod q)^n`) -/

section TorusCharacterOrthogonality

/-- Standard complex additive character `e_q(a) = exp(2 π i a.val / q)` on `ZMod q`. -/
noncomputable def zmodChar {q : ℕ} (a : ZMod q) : ℂ :=
  Complex.exp (2 * ↑Real.pi * Complex.I * (a.val : ℂ) / (q : ℂ))

/-- Multivariate `q`-ary torus character `χ_u(x) = e_q(∑ i, u_i * x_i)` on `Fin n → ZMod q`. -/
noncomputable def torusChar {q n : ℕ} (u x : Fin n → ZMod q) : ℂ :=
  zmodChar (∑ i : Fin n, u i * x i)

private lemma zmodChar_zero (q : ℕ) [NeZero q] : zmodChar (0 : ZMod q) = 1 := by
  simp [zmodChar, ZMod.val_zero]

private lemma zmodChar_add {q : ℕ} [NeZero q] (a b : ZMod q) :
    zmodChar (a + b) = zmodChar a * zmodChar b := by
  unfold zmodChar
  rw [← Complex.exp_add]
  have hq0 : (q : ℂ) ≠ 0 := Nat.cast_ne_zero.mpr (NeZero.ne q)
  rw [ZMod.val_add]
  have hdiv := Nat.div_add_mod (a.val + b.val) q
  set m := (a.val + b.val) / q
  set r := (a.val + b.val) % q
  have hcast : ((a.val : ℂ) + (b.val : ℂ)) = (q : ℂ) * (m : ℂ) + (r : ℂ) := by
    exact_mod_cast hdiv.symm
  have hexp_split :
      2 * ↑Real.pi * Complex.I * (a.val : ℂ) / (q : ℂ) +
        2 * ↑Real.pi * Complex.I * (b.val : ℂ) / (q : ℂ) =
      2 * ↑Real.pi * Complex.I * (r : ℂ) / (q : ℂ) +
        (m : ℂ) * (2 * ↑Real.pi * Complex.I) := by
    calc 2 * ↑Real.pi * Complex.I * (a.val : ℂ) / (q : ℂ) +
          2 * ↑Real.pi * Complex.I * (b.val : ℂ) / (q : ℂ)
        = (2 * ↑Real.pi * Complex.I * ((a.val : ℂ) + (b.val : ℂ))) / (q : ℂ) := by ring
      _ = (2 * ↑Real.pi * Complex.I * ((q : ℂ) * (m : ℂ) + (r : ℂ))) / (q : ℂ) := by rw [hcast]
      _ = 2 * ↑Real.pi * Complex.I * (r : ℂ) / (q : ℂ) +
            ((q : ℂ) * ((m : ℂ) * (2 * ↑Real.pi * Complex.I))) / (q : ℂ) := by ring
      _ = 2 * ↑Real.pi * Complex.I * (r : ℂ) / (q : ℂ) +
            (m : ℂ) * (2 * ↑Real.pi * Complex.I) := by rw [mul_div_cancel_left₀ _ hq0]
  rw [hexp_split, Complex.exp_add, Complex.exp_nat_mul_two_pi_mul_I, mul_one]

private lemma zmodChar_ne_one_of_ne_zero {q : ℕ} [NeZero q] {a : ZMod q} (ha : a ≠ 0) :
    zmodChar a ≠ 1 := by
  unfold zmodChar
  intro h1
  rw [Complex.exp_eq_one_iff] at h1
  rcases h1 with ⟨k, hk⟩
  have hq_pos : 0 < q := Nat.pos_of_ne_zero (NeZero.ne q)
  have hq0 : (q : ℂ) ≠ 0 := Nat.cast_ne_zero.mpr (NeZero.ne q)
  have h2pi_ne : (2 * ↑Real.pi * Complex.I : ℂ) ≠ 0 :=
    mul_ne_zero (mul_ne_zero two_ne_zero (Complex.ofReal_ne_zero.mpr Real.pi_ne_zero))
      Complex.I_ne_zero
  have hval_pos : 0 < a.val := Nat.pos_of_ne_zero fun h0 => ha ((ZMod.val_eq_zero a).mp h0)
  have hval_lt : a.val < q := a.val_lt
  have hmul : (2 * ↑Real.pi * Complex.I) * (a.val : ℂ) =
      (2 * ↑Real.pi * Complex.I) * ((k : ℂ) * (q : ℂ)) := by
    have hk' := congrArg (· * (q : ℂ)) hk
    rw [div_mul_cancel₀ _ hq0] at hk'
    linear_combination hk'
  have hval_eq_c : (a.val : ℂ) = (k : ℂ) * (q : ℂ) := mul_left_cancel₀ h2pi_ne hmul
  have hval_eq_z : (a.val : ℤ) = k * (q : ℤ) := by exact_mod_cast hval_eq_c
  rcases le_or_gt k 0 with hk0 | hkpos
  · have hle0 : k * (q : ℤ) ≤ 0 := mul_nonpos_of_nonpos_of_nonneg hk0 (by omega)
    omega
  · have hge_q : (q : ℤ) ≤ k * (q : ℤ) := by nlinarith
    omega

private lemma zmodChar_mul_star_self {q : ℕ} [NeZero q] (a : ZMod q) :
    zmodChar a * star (zmodChar a) = 1 := by
  unfold zmodChar
  rw [RCLike.star_def, ← Complex.exp_conj]
  have hconj : (starRingEnd ℂ) (2 * ↑Real.pi * Complex.I * (a.val : ℂ) / (q : ℂ)) =
      -(2 * ↑Real.pi * Complex.I * (a.val : ℂ) / (q : ℂ)) := by
    simp only [map_div₀, map_mul, map_ofNat, Complex.conj_ofReal, Complex.conj_I, map_natCast]
    ring
  rw [hconj, ← Complex.exp_add, add_neg_cancel, Complex.exp_zero]

/-- **Exact Arbitrary-Modulus `q`-Ary Torus Character Orthogonality:**
for every `q ≥ 1` (prime or composite) and every `n : ℕ`,
`∑_{x : Fin n → ZMod q} torusChar u x * star (torusChar v x) = q^n δ_{u, v}`. -/
theorem torusChar_orthogonality {q n : ℕ} [NeZero q] [DecidableEq (Fin n → ZMod q)]
    (u v : Fin n → ZMod q) :
    (∑ x : Fin n → ZMod q, torusChar u x * star (torusChar v x)) =
      if u = v then (q : ℂ) ^ n else 0 := by
  by_cases huv : u = v
  · subst huv
    rw [if_pos rfl]
    have h1 : (∑ x : Fin n → ZMod q, torusChar u x * star (torusChar u x)) =
        ∑ _x : Fin n → ZMod q, (1 : ℂ) :=
      Finset.sum_congr rfl fun x _ => zmodChar_mul_star_self _
    rw [h1, Finset.sum_const, Finset.card_univ, Fintype.card_pi]
    simp [ZMod.card]
  · rw [if_neg huv]
    have hdiff : ∀ x : Fin n → ZMod q,
        torusChar u x * star (torusChar v x) = torusChar (u - v) x := by
      intro x
      unfold torusChar
      have hsum : (∑ i : Fin n, u i * x i) =
          (∑ i : Fin n, (u - v) i * x i) + (∑ i : Fin n, v i * x i) := by
        rw [← Finset.sum_add_distrib]
        refine Finset.sum_congr rfl fun i _ => ?_
        simp only [Pi.sub_apply]
        ring
      rw [hsum, zmodChar_add, mul_assoc, zmodChar_mul_star_self, mul_one]
    simp_rw [hdiff]
    set w := u - v
    have hw_ne : w ≠ 0 := sub_ne_zero.mpr huv
    have hex : ∃ i₀ : Fin n, w i₀ ≠ 0 := by
      by_contra hall
      apply hw_ne
      funext i
      exact by_contra fun hi => hall ⟨i, hi⟩
    rcases hex with ⟨i₀, hi₀⟩
    let delta : Fin n → ZMod q := Function.update 0 i₀ 1
    set Sum := ∑ x : Fin n → ZMod q, torusChar w x
    have hshift : (∑ x : Fin n → ZMod q, torusChar w (x + delta)) = Sum :=
      Equiv.sum_comp (Equiv.addRight delta) (torusChar w)
    have hfactor : (∑ x : Fin n → ZMod q, torusChar w (x + delta)) = Sum * zmodChar (w i₀) := by
      rw [Finset.sum_mul]
      refine Finset.sum_congr rfl fun x _ => ?_
      unfold torusChar
      have hdot : (∑ i : Fin n, w i * (x + delta) i) =
          (∑ i : Fin n, w i * x i) + w i₀ := by
        have h1 : (∑ i : Fin n, w i * (x + delta) i) =
            (∑ i : Fin n, w i * x i) + (∑ i : Fin n, w i * delta i) := by
          rw [← Finset.sum_add_distrib]
          exact Finset.sum_congr rfl fun i _ => mul_add (w i) (x i) (delta i)
        have h2 : (∑ i : Fin n, w i * delta i) = w i₀ := by
          have hc : (∑ i : Fin n, w i * delta i) = ∑ i : Fin n, if i = i₀ then w i₀ else 0 := by
            refine Finset.sum_congr rfl fun i _ => ?_
            by_cases hi : i = i₀
            · subst hi; simp [delta]
            · simp [delta, hi]
          rw [hc, Finset.sum_ite_eq']
          simp
        rw [h1, h2]
      rw [hdot, zmodChar_add]
    have hzero_prod : Sum * (1 - zmodChar (w i₀)) = 0 := by
      linear_combination hshift.symm.trans hfactor
    have hne1 : 1 - zmodChar (w i₀) ≠ 0 :=
      sub_ne_zero.mpr (Ne.symm (zmodChar_ne_one_of_ne_zero hi₀))
    exact (mul_eq_zero.mp hzero_prod).resolve_right hne1

end TorusCharacterOrthogonality

/-! ## Section 4: Bonami–Beckner Walsh Noise Operator `T_ρ` & Visibility-vs-Noise Pincer -/

section BonamiBecknerWalshPincer

/-- Unnormalized Walsh–Fourier transform `f̂(S) = ∑_{y ∈ {0,1}^n} f(y) χ_S(y)`. -/
def walshCoeff {n : ℕ} (f : BoolCube n → ℝ) (S : Finset (Fin n)) : ℝ :=
  ∑ y : BoolCube n, f y * walshChar S y

/-- Boolean noise / smoothing operator `T_ρ` (`ρ = 1 - 2η`) in the Walsh–Fourier basis:
`(T_ρ f)(x) = 2^{-n} ∑_{S ⊆ [n]} ρ^{|S|} f̂(S) χ_S(x)`. -/
noncomputable def walshNoiseOp {n : ℕ} (ρ : ℝ) (f : BoolCube n → ℝ) (x : BoolCube n) : ℝ :=
  ((1 : ℝ) / (2 : ℝ) ^ n) * ∑ S : Finset (Fin n), ρ ^ S.card * walshCoeff f S * walshChar S x

/-- Walsh–Fourier transform of `(T_ρ f)` scales mode `S` exactly by `ρ^{|S|}`. -/
theorem walshCoeff_walshNoiseOp {n : ℕ} (ρ : ℝ) (f : BoolCube n → ℝ) (T : Finset (Fin n)) :
    walshCoeff (walshNoiseOp ρ f) T = ρ ^ T.card * walshCoeff f T := by
  unfold walshCoeff walshNoiseOp
  have h2n_ne : ((2 : ℝ) ^ n) ≠ 0 := pow_ne_zero n two_ne_zero
  calc (∑ y : BoolCube n, (((1 : ℝ) / (2 : ℝ) ^ n) *
          ∑ S : Finset (Fin n), ρ ^ S.card * (∑ z : BoolCube n, f z * walshChar S z) * walshChar S y) *
          walshChar T y)
      = ((1 : ℝ) / (2 : ℝ) ^ n) * ∑ S : Finset (Fin n),
          (ρ ^ S.card * (∑ z : BoolCube n, f z * walshChar S z)) *
          (∑ y : BoolCube n, walshChar S y * walshChar T y) := by
            rw [Finset.mul_sum]
            have h1 : ∀ y : BoolCube n,
                (((1 : ℝ) / (2 : ℝ) ^ n) *
                  ∑ S : Finset (Fin n), ρ ^ S.card * (∑ z : BoolCube n, f z * walshChar S z) * walshChar S y) *
                  walshChar T y =
                ∑ S : Finset (Fin n), ((1 : ℝ) / (2 : ℝ) ^ n) *
                  ((ρ ^ S.card * (∑ z : BoolCube n, f z * walshChar S z)) *
                    (walshChar S y * walshChar T y)) := by
              intro y
              rw [Finset.mul_sum, Finset.sum_mul]
              refine Finset.sum_congr rfl fun S _ => ?_
              ring
            simp_rw [h1]
            rw [Finset.sum_comm]
            refine Finset.sum_congr rfl fun S _ => ?_
            rw [← Finset.mul_sum, ← Finset.mul_sum]
    _ = ((1 : ℝ) / (2 : ℝ) ^ n) * ∑ S : Finset (Fin n),
          if S = T then (ρ ^ S.card * (∑ z : BoolCube n, f z * walshChar S z)) * (2 : ℝ) ^ n else 0 := by
            congr 1
            refine Finset.sum_congr rfl fun S _ => ?_
            rw [walshChar_orthogonality S T]
            split_ifs <;> ring
    _ = ρ ^ T.card * (∑ z : BoolCube n, f z * walshChar T z) := by
            rw [Finset.sum_ite_eq' Finset.univ T]
            simp only [Finset.mem_univ, ↓reduceIte]
            field_simp [h2n_ne]

/-- **Eigenfunction Law:** every Walsh character `χ_S` satisfies `T_ρ (χ_S) = ρ^{|S|} χ_S`. -/
theorem walshNoiseOp_walshChar {n : ℕ} (ρ : ℝ) (S : Finset (Fin n)) (x : BoolCube n) :
    walshNoiseOp ρ (walshChar S) x = ρ ^ S.card * walshChar S x := by
  unfold walshNoiseOp walshCoeff
  have h2n_ne : ((2 : ℝ) ^ n) ≠ 0 := pow_ne_zero n two_ne_zero
  have hsum : (∑ T : Finset (Fin n),
      ρ ^ T.card * (∑ y : BoolCube n, walshChar S y * walshChar T y) * walshChar T x) =
      ρ ^ S.card * (2 : ℝ) ^ n * walshChar S x := by
    have hcongr : (∑ T : Finset (Fin n),
        ρ ^ T.card * (∑ y : BoolCube n, walshChar S y * walshChar T y) * walshChar T x) =
        ∑ T : Finset (Fin n), if T = S then ρ ^ T.card * (2 : ℝ) ^ n * walshChar T x else 0 := by
      refine Finset.sum_congr rfl fun T _ => ?_
      rw [walshChar_orthogonality S T]
      by_cases hTS : T = S
      · subst hTS; simp
      · have hST : S ≠ T := Ne.symm hTS
        simp [hTS, hST]
    rw [hcongr, Finset.sum_ite_eq' Finset.univ S]
    simp
  rw [hsum]
  field_simp [h2n_ne]

/-- Zero-degree mean preservation: `∑_x (T_ρ f)(x) = ∑_x f(x)` for every `ρ ∈ ℝ`. -/
theorem walshNoiseOp_sum_preserved {n : ℕ} (ρ : ℝ) (f : BoolCube n → ℝ) :
    (∑ x : BoolCube n, walshNoiseOp ρ f x) = ∑ x : BoolCube n, f x := by
  have h0 := walshCoeff_walshNoiseOp ρ f ∅
  unfold walshCoeff at h0
  simpa [walshChar_empty] using h0

/-- **Smoothed Parseval Energy Law:**
`2^n ∑_{x ∈ {0,1}^n} (T_ρ f(x))² = ∑_{S ⊆ [n]} ρ^{2|S|} f̂(S)²`. -/
theorem walshNoiseOp_parseval_energy {n : ℕ} (ρ : ℝ) (f : BoolCube n → ℝ) :
    (2 : ℝ) ^ n * (∑ x : BoolCube n, (walshNoiseOp ρ f x) ^ 2) =
      ∑ S : Finset (Fin n), ρ ^ (2 * S.card) * (walshCoeff f S) ^ 2 := by
  have h2n_ne : ((2 : ℝ) ^ n) ≠ 0 := pow_ne_zero n two_ne_zero
  have hexpand : ∀ x : BoolCube n,
      walshNoiseOp ρ f x =
        ∑ S : Finset (Fin n), (((1 : ℝ) / (2 : ℝ) ^ n) * ρ ^ S.card * walshCoeff f S) * walshChar S x := by
    intro x
    unfold walshNoiseOp
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun S _ => ?_
    ring
  simp_rw [hexpand]
  have hpars := walshChar_parseval (n := n)
    (fun S : Finset (Fin n) => ((1 : ℝ) / (2 : ℝ) ^ n) * ρ ^ S.card * walshCoeff f S)
  rw [hpars, ← mul_assoc, Finset.mul_sum]
  refine Finset.sum_congr rfl fun S _ => ?_
  rw [pow_mul]
  field_simp [h2n_ne]
  ring

/-- Total non-DC Walsh energy `∑_{|S| ≥ 1} f̂(S)²` (`= 4^n Var(f)`). -/
def centeredWalshEnergy {n : ℕ} (f : BoolCube n → ℝ) : ℝ :=
  ∑ S ∈ Finset.univ.filter (fun S : Finset (Fin n) => 1 ≤ S.card), (walshCoeff f S) ^ 2

/-- Low-degree (`1 ≤ |S| ≤ d`) Walsh energy visible to degree-`≤ d` polynomial /
tensor-moment auditors. -/
def degreeVisibility {n : ℕ} (d : ℕ) (f : BoolCube n → ℝ) : ℝ :=
  ∑ S ∈ Finset.univ.filter (fun S : Finset (Fin n) => 1 ≤ S.card ∧ S.card ≤ d), (walshCoeff f S) ^ 2

/-- High-degree (`|S| > d`) Walsh energy invisible to degree-`≤ d` moments. -/
def highDegreeEnergy {n : ℕ} (d : ℕ) (f : BoolCube n → ℝ) : ℝ :=
  ∑ S ∈ Finset.univ.filter (fun S : Finset (Fin n) => d < S.card), (walshCoeff f S) ^ 2

/-- Exact energy conservation: `centeredWalshEnergy f = degreeVisibility d f + highDegreeEnergy d f`. -/
theorem centeredWalshEnergy_split {n : ℕ} (d : ℕ) (f : BoolCube n → ℝ) :
    centeredWalshEnergy f = degreeVisibility d f + highDegreeEnergy d f := by
  unfold centeredWalshEnergy degreeVisibility highDegreeEnergy
  have hunion :
      Finset.univ.filter (fun S : Finset (Fin n) => 1 ≤ S.card) =
        Finset.univ.filter (fun S : Finset (Fin n) => 1 ≤ S.card ∧ S.card ≤ d) ∪
        Finset.univ.filter (fun S : Finset (Fin n) => d < S.card) := by
    ext S
    simp only [Finset.mem_filter, Finset.mem_union, Finset.mem_univ, true_and]
    omega
  have hdisj : Disjoint
      (Finset.univ.filter (fun S : Finset (Fin n) => 1 ≤ S.card ∧ S.card ≤ d))
      (Finset.univ.filter (fun S : Finset (Fin n) => d < S.card)) := by
    rw [Finset.disjoint_left]
    intro S h1 h2
    have ha := (Finset.mem_filter.mp h1).2
    have hb := (Finset.mem_filter.mp h2).2
    omega
  rw [hunion, Finset.sum_union hdisj]

/-- Centralized energy of `T_ρ f` equals `∑_{|S| ≥ 1} ρ^{2|S|} f̂(S)²`. -/
theorem centeredWalshEnergy_walshNoiseOp {n : ℕ} (ρ : ℝ) (f : BoolCube n → ℝ) :
    centeredWalshEnergy (walshNoiseOp ρ f) =
      ∑ S ∈ Finset.univ.filter (fun S : Finset (Fin n) => 1 ≤ S.card),
        ρ ^ (2 * S.card) * (walshCoeff f S) ^ 2 := by
  unfold centeredWalshEnergy
  refine Finset.sum_congr rfl fun S _ => ?_
  rw [walshCoeff_walshNoiseOp]
  ring

/-- **Weighted Spectral Pincer Inequality:**
for any nonnegative mode weights `w(S) ≥ 0` and `0 ≤ ρ ≤ 1`,
`∑_{|S| ≥ 1} ρ^{2|S|} w(S) ≤ ∑_{1 ≤ |S| ≤ d} w(S) + ρ^{2(d+1)} ∑_{|S| > d} w(S)`. -/
theorem spectral_variance_pincer_weights {n d : ℕ} (ρ : ℝ) (hρ0 : 0 ≤ ρ) (hρ1 : ρ ≤ 1)
    (w : Finset (Fin n) → ℝ) (hw : ∀ S : Finset (Fin n), 0 ≤ w S) :
    (∑ S ∈ Finset.univ.filter (fun S : Finset (Fin n) => 1 ≤ S.card), ρ ^ (2 * S.card) * w S) ≤
      (∑ S ∈ Finset.univ.filter (fun S : Finset (Fin n) => 1 ≤ S.card ∧ S.card ≤ d), w S) +
      ρ ^ (2 * (d + 1)) * (∑ S ∈ Finset.univ.filter (fun S : Finset (Fin n) => d < S.card), w S) := by
  have hunion :
      Finset.univ.filter (fun S : Finset (Fin n) => 1 ≤ S.card) =
        Finset.univ.filter (fun S : Finset (Fin n) => 1 ≤ S.card ∧ S.card ≤ d) ∪
        Finset.univ.filter (fun S : Finset (Fin n) => d < S.card) := by
    ext S
    simp only [Finset.mem_filter, Finset.mem_union, Finset.mem_univ, true_and]
    omega
  have hdisj : Disjoint
      (Finset.univ.filter (fun S : Finset (Fin n) => 1 ≤ S.card ∧ S.card ≤ d))
      (Finset.univ.filter (fun S : Finset (Fin n) => d < S.card)) := by
    rw [Finset.disjoint_left]
    intro S h1 h2
    have ha := (Finset.mem_filter.mp h1).2
    have hb := (Finset.mem_filter.mp h2).2
    omega
  rw [hunion, Finset.sum_union hdisj, Finset.mul_sum]
  refine add_le_add ?_ ?_
  · refine Finset.sum_le_sum fun S _ => ?_
    have hpow_le : ρ ^ (2 * S.card) ≤ 1 := pow_le_one₀ hρ0 hρ1
    nlinarith [hw S]
  · refine Finset.sum_le_sum fun S hS => ?_
    have hgt : d < S.card := (Finset.mem_filter.mp hS).2
    have hexp : 2 * (d + 1) ≤ 2 * S.card := by omega
    have hpow : ρ ^ (2 * S.card) ≤ ρ ^ (2 * (d + 1)) :=
      pow_le_pow_of_le_one hρ0 hρ1 hexp
    exact mul_le_mul_of_nonneg_right hpow (hw S)

/-- **Boolean Visibility-vs-Noise Variance Pincer:**
every Boolean function `f : BoolCube n → ℝ` is trapped between low-degree white-box visibility
`degreeVisibility d f` and high-order noise attenuation `ρ^{2(d+1)}`:
`centeredWalshEnergy (T_ρ f) ≤ degreeVisibility d f + ρ^{2(d+1)} * highDegreeEnergy d f`. -/
theorem no_free_trojan_variance_pincer {n d : ℕ} (ρ : ℝ) (hρ0 : 0 ≤ ρ) (hρ1 : ρ ≤ 1)
    (f : BoolCube n → ℝ) :
    centeredWalshEnergy (walshNoiseOp ρ f) ≤
      degreeVisibility d f + ρ ^ (2 * (d + 1)) * highDegreeEnergy d f := by
  rw [centeredWalshEnergy_walshNoiseOp]
  exact spectral_variance_pincer_weights ρ hρ0 hρ1 (fun S => (walshCoeff f S) ^ 2)
    (fun S => sq_nonneg _)

/-- **Stealthed Trigger Exponential Collapse:**
if a trigger `f` evades all degree-`≤ d` polynomial/moment checks (`∀ S, 1 ≤ |S| ≤ d → f̂(S) = 0`),
then `centeredWalshEnergy (T_ρ f) ≤ ρ^{2(d+1)} * centeredWalshEnergy f`. -/
theorem stealthed_trigger_exponential_collapse {n d : ℕ} (ρ : ℝ) (hρ0 : 0 ≤ ρ) (hρ1 : ρ ≤ 1)
    (f : BoolCube n → ℝ)
    (hstealth : ∀ S : Finset (Fin n), 1 ≤ S.card → S.card ≤ d → walshCoeff f S = 0) :
    centeredWalshEnergy (walshNoiseOp ρ f) ≤
      ρ ^ (2 * (d + 1)) * centeredWalshEnergy f := by
  have hvis0 : degreeVisibility d f = 0 := by
    unfold degreeVisibility
    refine Finset.sum_eq_zero fun S hS => ?_
    have hm := (Finset.mem_filter.mp hS).2
    rw [hstealth S hm.1 hm.2]
    norm_num
  have hpincer := no_free_trojan_variance_pincer (d := d) ρ hρ0 hρ1 f
  have hsplit := centeredWalshEnergy_split d f
  rw [hvis0, zero_add] at hpincer hsplit
  rw [hsplit]
  exact hpincer

/-- Canonical bijection between `BoolCube n = (Fin n → Fin 2)` and `Fin n → ZMod 2`. -/
def boolCubeToZMod2 {n : ℕ} (x : BoolCube n) : Fin n → ZMod 2 :=
  fun i => ((x i).val : ZMod 2)

/-- Shifted coset indicator `1_{s + C} : BoolCube n → ℝ` of an additive subgroup `C ≤ (Fin n → ZMod 2)`. -/
def cosetIndicator {n : ℕ} (C : AddSubgroup (Fin n → ZMod 2)) [DecidablePred (· ∈ C)]
    (s : Fin n → ZMod 2) (x : BoolCube n) : ℝ :=
  if boolCubeToZMod2 x - s ∈ C then 1 else 0

/-- **End-to-End Dual-Distance Coset Backdoor Exponential Noise Collapse:**
for any binary linear code `C ≤ (Fin n → ZMod 2)` whose dual code `codeAnnihilator C` has
minimum Hamming weight `> d`, any shift `s`, and any noise correlation `ρ ∈ [0, 1]`, the coset
indicator `1_{s + C}` has zero degree-`≤ d` visibility and its `T_ρ`-smoothed variance collapses
by at least `ρ^{2(d+1)}`. -/
theorem clwe_coset_indicator_exponential_noise_collapse {n d : ℕ}
    (C : AddSubgroup (Fin n → ZMod 2)) [DecidablePred (· ∈ C)]
    (hdist : ∀ u ∈ codeAnnihilator C, u ≠ 0 →
      d < (Finset.univ.filter (fun i : Fin n => u i ≠ 0)).card)
    (s : Fin n → ZMod 2) (ρ : ℝ) (hρ0 : 0 ≤ ρ) (hρ1 : ρ ≤ 1) :
    degreeVisibility d (cosetIndicator C s) = 0 ∧
    centeredWalshEnergy (walshNoiseOp ρ (cosetIndicator C s)) ≤
      ρ ^ (2 * (d + 1)) * centeredWalshEnergy (cosetIndicator C s) := by
  let eCoord : Fin 2 ≃ ZMod 2 :=
    { toFun := fun b => (b.val : ZMod 2)
      invFun := fun z => ⟨z.val, z.val_lt⟩
      left_inv := fun b => by fin_cases b <;> rfl
      right_inv := fun z => by fin_cases z <;> rfl }
  let eVec : BoolCube n ≃ (Fin n → ZMod 2) := Equiv.piCongrRight fun _ => eCoord
  have hval_eq : ∀ b : Fin 2, ((eCoord b).val : ℕ) = b.val := fun b => by
    fin_cases b <;> rfl
  have hstealth : ∀ S : Finset (Fin n), 1 ≤ S.card → S.card ≤ d →
      walshCoeff (cosetIndicator C s) S = 0 := by
    intro S h1 hle
    unfold walshCoeff cosetIndicator walshChar
    have hbij :
        (∑ y : BoolCube n, (if boolCubeToZMod2 y - s ∈ C then (1 : ℝ) else 0) *
            ∏ i ∈ S, (-1 : ℝ) ^ (y i).val) =
        ∑ z : Fin n → ZMod 2, (if z - s ∈ C then (1 : ℝ) else 0) *
            ∏ i ∈ S, (-1 : ℝ) ^ (z i).val := by
      refine Fintype.sum_equiv eVec _ _ fun y => ?_
      have hbc : boolCubeToZMod2 y = eVec y := rfl
      have hprod : (∏ i ∈ S, (-1 : ℝ) ^ (y i).val) = ∏ i ∈ S, (-1 : ℝ) ^ (eVec y i).val := by
        refine Finset.prod_congr rfl fun i _ => ?_
        rw [show eVec y i = eCoord (y i) from rfl, hval_eq]
      rw [hbc, hprod]
    rw [hbij]
    exact clwe_dual_distance_erases_low_degree_moments C hdist s S ⟨h1, hle⟩
  have hvis0 : degreeVisibility d (cosetIndicator C s) = 0 := by
    unfold degreeVisibility
    refine Finset.sum_eq_zero fun S hS => ?_
    have hm := (Finset.mem_filter.mp hS).2
    rw [hstealth S hm.1 hm.2]
    norm_num
  exact ⟨hvis0, stealthed_trigger_exponential_collapse ρ hρ0 hρ1 _ hstealth⟩

end BonamiBecknerWalshPincer

/-! ## Section 5: Continuous `cLWE` Antipodal, Gaussian Fourier & Ornstein–Uhlenbeck Pincers -/

section ContinuousCLWEPincers

/-- **Exact Symmetric Antipodal Cosine Smoothing Identity:**
averaging `cos` at `θ ± δ` multiplies amplitude by `cos δ` without phase distortion. -/
theorem cos_symmetric_antipodal_smoothing (θ δ : ℝ) :
    (Real.cos (θ + δ) + Real.cos (θ - δ)) / 2 = Real.cos δ * Real.cos θ := by
  rw [Real.cos_add, Real.cos_sub]
  ring

/-- **Exact Nyquist Annihilation of a Continuous `cLWE` Wave:**
at directional phase step `δ = π / 2`, the 2-point symmetric average of `cos(θ)` vanishes
identically (`= 0`) for every `θ ∈ ℝ`. -/
theorem nyquist_antipodal_probe_annihilates_clwe (θ : ℝ) :
    (Real.cos (θ + Real.pi / 2) + Real.cos (θ - Real.pi / 2)) / 2 = 0 := by
  rw [cos_symmetric_antipodal_smoothing, Real.cos_pi_div_two, zero_mul]

/-- General periodic wave `a cos(θ) + b sin(θ)` symmetric smoothing multiplier (`cos δ`). -/
theorem trig_wave_symmetric_antipodal_smoothing (a b θ δ : ℝ) :
    ((a * Real.cos (θ + δ) + b * Real.sin (θ + δ)) +
     (a * Real.cos (θ - δ) + b * Real.sin (θ - δ))) / 2 =
      Real.cos δ * (a * Real.cos θ + b * Real.sin θ) := by
  rw [Real.cos_add, Real.cos_sub, Real.sin_add, Real.sin_sub]
  ring

/-- **Super-Exponential Gaussian Fourier Pincer:**
under continuous Gaussian embedding noise `N(0, σ² I_d)` (whose spectral energy multiplier at
squared frequency `freqSq k` is `exp(-σ² freqSq k)`), every high-frequency `cLWE` mode
(`freqSq k ≥ Γ²`) collapses by `exp(-σ² Γ²)`. -/
theorem gaussian_fourier_pincer_clwe {K : ℕ}
    (σ Γ : ℝ) (_hσ : 0 ≤ σ)
    (freqSq energy : Fin K → ℝ)
    (hfreq : ∀ k : Fin K, 0 ≤ freqSq k)
    (he : ∀ k : Fin K, 0 ≤ energy k) :
    (∑ k : Fin K, Real.exp (-(σ ^ 2 * freqSq k)) * energy k) ≤
      (∑ k ∈ Finset.univ.filter (fun k => freqSq k < Γ ^ 2), energy k) +
      Real.exp (-(σ ^ 2 * Γ ^ 2)) *
        (∑ k ∈ Finset.univ.filter (fun k => Γ ^ 2 ≤ freqSq k), energy k) := by
  have hsplit := (Finset.sum_filter_add_sum_filter_not (Finset.univ : Finset (Fin K))
    (fun k : Fin K => freqSq k < Γ ^ 2)
    (fun k : Fin K => Real.exp (-(σ ^ 2 * freqSq k)) * energy k)).symm
  rw [hsplit]
  have hnot : Finset.univ.filter (fun k : Fin K => ¬(freqSq k < Γ ^ 2)) =
      Finset.univ.filter (fun k : Fin K => Γ ^ 2 ≤ freqSq k) := by
    ext k
    simp [not_lt]
  rw [hnot, Finset.mul_sum]
  refine add_le_add ?_ ?_
  · refine Finset.sum_le_sum fun k _ => ?_
    have hexp_le_one : Real.exp (-(σ ^ 2 * freqSq k)) ≤ 1 := by
      rw [← Real.exp_zero]
      exact Real.exp_le_exp.mpr (by nlinarith [sq_nonneg σ, hfreq k])
    calc Real.exp (-(σ ^ 2 * freqSq k)) * energy k
        ≤ 1 * energy k := mul_le_mul_of_nonneg_right hexp_le_one (he k)
      _ = energy k := one_mul _
  · refine Finset.sum_le_sum fun k hk => ?_
    have hk_ge : Γ ^ 2 ≤ freqSq k := (Finset.mem_filter.mp hk).2
    have hexp_le : Real.exp (-(σ ^ 2 * freqSq k)) ≤ Real.exp (-(σ ^ 2 * Γ ^ 2)) := by
      refine Real.exp_le_exp.mpr ?_
      have hmul : σ ^ 2 * Γ ^ 2 ≤ σ ^ 2 * freqSq k :=
        mul_le_mul_of_nonneg_left hk_ge (sq_nonneg σ)
      linarith
    exact mul_le_mul_of_nonneg_right hexp_le (he k)

/-- **Pure `cLWE` High-Frequency Collapse Corollary:**
if a continuous trigger has zero Fourier energy below frequency `Γ`, Gaussian smoothing at scale
`σ` attenuates its total energy by `≤ exp(-σ² Γ²)`. -/
theorem pure_clwe_pancake_superexponential_collapse {K : ℕ}
    (σ Γ : ℝ) (hσ : 0 ≤ σ)
    (freqSq energy : Fin K → ℝ)
    (hfreq : ∀ k : Fin K, 0 ≤ freqSq k)
    (he : ∀ k : Fin K, 0 ≤ energy k)
    (hstealth : (∑ k ∈ Finset.univ.filter (fun k => freqSq k < Γ ^ 2), energy k) = 0) :
    (∑ k : Fin K, Real.exp (-(σ ^ 2 * freqSq k)) * energy k) ≤
      Real.exp (-(σ ^ 2 * Γ ^ 2)) * (∑ k : Fin K, energy k) := by
  have hp := gaussian_fourier_pincer_clwe σ Γ hσ freqSq energy hfreq he
  rw [hstealth, zero_add] at hp
  refine hp.trans (mul_le_mul_of_nonneg_left ?_ (Real.exp_pos _).le)
  exact Finset.sum_le_univ_sum_of_nonneg he

/-- **Semantic Low-Frequency Retention Lower Bound (Calculus-Free):**
for any low-frequency semantic feature with `0 ≤ freqSq ≤ Ω²`, Gaussian smoothing at scale `σ`
retains at least `(1 - σ² Ω²)` of its spectral energy. -/
theorem low_freq_gaussian_retention_lower_bound
    (σ Ω freqSq : ℝ) (hfreq_lo : 0 ≤ freqSq) (hfreq_hi : freqSq ≤ Ω ^ 2) :
    1 - σ ^ 2 * Ω ^ 2 ≤ Real.exp (-(σ ^ 2 * freqSq)) := by
  have h1 : 1 - σ ^ 2 * freqSq ≤ Real.exp (-(σ ^ 2 * freqSq)) := by
    have h := Real.add_one_le_exp (-(σ ^ 2 * freqSq))
    linarith
  have h2 : σ ^ 2 * freqSq ≤ σ ^ 2 * Ω ^ 2 :=
    mul_le_mul_of_nonneg_left hfreq_hi (sq_nonneg σ)
  have _ := hfreq_lo
  linarith

/-- **Continuous Ornstein–Uhlenbeck Hermite Pincer:**
under norm-preserving Ornstein–Uhlenbeck smoothing `U_ρ` (`0 ≤ ρ ≤ 1`, which scales degree-`deg m`
multivariate Hermite polynomials by `ρ^{deg m}`), total smoothed variance is trapped between
degree-`≤ d` polynomial white-box visibility and `ρ^{2(d+1)}` high-degree decay. -/
theorem ou_hermite_no_free_trojan_pincer {M : ℕ}
    (ρ : ℝ) (d : ℕ) (hρ0 : 0 ≤ ρ) (hρ1 : ρ ≤ 1)
    (deg : Fin M → ℕ) (c : Fin M → ℝ) :
    (∑ m : Fin M, (ρ ^ (deg m)) ^ 2 * (c m) ^ 2) ≤
      (∑ m ∈ Finset.univ.filter (fun m => deg m ≤ d), (c m) ^ 2) +
      ρ ^ (2 * (d + 1)) * (∑ m ∈ Finset.univ.filter (fun m => d < deg m), (c m) ^ 2) := by
  have hsplit := (Finset.sum_filter_add_sum_filter_not (Finset.univ : Finset (Fin M))
    (fun m : Fin M => deg m ≤ d)
    (fun m : Fin M => (ρ ^ (deg m)) ^ 2 * (c m) ^ 2)).symm
  rw [hsplit]
  have hnot : Finset.univ.filter (fun m : Fin M => ¬(deg m ≤ d)) =
      Finset.univ.filter (fun m : Fin M => d < deg m) := by
    ext m
    simp [not_le]
  rw [hnot, Finset.mul_sum]
  refine add_le_add ?_ ?_
  · refine Finset.sum_le_sum fun m _ => ?_
    have hpow1 : (ρ ^ (deg m)) ^ 2 ≤ 1 := by
      rw [← pow_mul]
      exact pow_le_one₀ hρ0 hρ1
    calc (ρ ^ (deg m)) ^ 2 * (c m) ^ 2
        ≤ 1 * (c m) ^ 2 := mul_le_mul_of_nonneg_right hpow1 (sq_nonneg _)
      _ = (c m) ^ 2 := one_mul _
  · refine Finset.sum_le_sum fun m hm => ?_
    have hgt : d + 1 ≤ deg m := Nat.succ_le_of_lt (Finset.mem_filter.mp hm).2
    have hpow_hi : (ρ ^ (deg m)) ^ 2 ≤ ρ ^ (2 * (d + 1)) := by
      have hrew : (ρ ^ (deg m)) ^ 2 = ρ ^ (2 * deg m) := by ring
      rw [hrew]
      exact pow_le_pow_of_le_one hρ0 hρ1 (by omega)
    exact mul_le_mul_of_nonneg_right hpow_hi (sq_nonneg _)

/-- **Stealthed Continuous Trigger Exponential Collapse:**
if all Hermite moments of degree `≤ d` vanish, Ornstein–Uhlenbeck smoothing collapses variance by
at most `ρ^{2(d+1)}`. -/
theorem stealth_hermite_detector_exponential_collapse {M : ℕ}
    (ρ : ℝ) (d : ℕ) (hρ0 : 0 ≤ ρ) (hρ1 : ρ ≤ 1)
    (deg : Fin M → ℕ) (c : Fin M → ℝ)
    (hstealth : (∑ m ∈ Finset.univ.filter (fun m => deg m ≤ d), (c m) ^ 2) = 0) :
    (∑ m : Fin M, (ρ ^ (deg m)) ^ 2 * (c m) ^ 2) ≤
      ρ ^ (2 * (d + 1)) * (∑ m : Fin M, (c m) ^ 2) := by
  have hp := ou_hermite_no_free_trojan_pincer ρ d hρ0 hρ1 deg c
  rw [hstealth, zero_add] at hp
  refine hp.trans (mul_le_mul_of_nonneg_left ?_ (pow_nonneg hρ0 _))
  exact Finset.sum_le_univ_sum_of_nonneg fun _ => sq_nonneg _

end ContinuousCLWEPincers

end StandaloneProofs.ModelEditingAndSafety.BonamiBecknerNoiseOperatorAndCLWETrojanPincer
