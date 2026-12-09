import Mathlib

/-!
# Kruskal's Three-Way Tensor Uniqueness Theorem, Permutation Lemma & Gated-MLP Identifiability Corollaries

A self-contained Lean 4 formalization of Kruskal's (1977) uniqueness theorem for 3-way
canonical polyadic (CP) tensor decompositions over an arbitrary field `K` under the condition
`2 * R + 2 ≤ kA + kB + kC`, together with its Permutation Lemma, Sylvester-type slice-rank
bounds, Sidiropoulos–Bro Khatri–Rao Kruskal-rank bounds, exact real tensor/Waring rank
corollaries, Harshman–Jennrich uniqueness with its exact converse, sharpness at `(R, R, 1)`,
and identifiability of tied bias-free SwiGLU and Pre-Norm SwiGLU blocks from a single scalar
readout.

## Contents

1. **Section 1 — Kruskal Rank, Slice Maps, Khatri–Rao Injectivity & Permutation Lemma:**
   - `KRankGE`, `CPEq`, `sliceMap`, `krankGE_one_iff`, `krankGE_two_iff`.
   - `finrank_range_sliceMap_le`, `min_add_min_le_finrank_range_sliceMap`, and the sharpness
     witness `finrank_range_sliceMap_lt_min_witness`.
   - `cp_coeff_eq_zero_of_krank_of_support`, `cp_coeff_eq_zero_of_krank`, and
     `cp_coeff_eq_zero_of_krank_bound_sharp`.
   - `span_range_le_of_permCond`, `card_filter_mem_span_le_of_permCond`,
     `permutation_lemma_of_ne_zero`, `permutation_lemma`, and
     `permutation_lemma_zero_member_witness` (arbitrary field, no `[Infinite K]` needed).
2. **Section 2 — Kruskal's Uniqueness Theorem & Exact Tensor Rank (Arbitrary Field):**
   - `CPEq.symm`, `CPEq.rotate`, `CPEq.swap`, `span_range_le_of_cpEq`,
     `permutation_condition_of_kruskal`, `kruskal_mode_perm`, `kruskal_same_perm`.
   - `kruskal_uniqueness`, `perm_smul_unique_of_krankGE_two`, `essentially_equal_data_unique`,
     `kruskal_uniqueness_existsUnique`.
   - `kruskal_le_of_decomposition`, `kruskal_isLeast_decomposition_length`.
   - Tensor-product bridge: `tensor_eq_zero_of_forall_dualDistrib`, `sum_tmul_eq_sum_tmul_iff`,
     `cpEq_iff_sum_tmul_eq`, `kruskal_uniqueness_tmul`, `kruskal_isLeast_tensorRank`.
   - Diagonal non-vacuity for every field and every `R ≥ 2`: `krankGE_single`,
     `kruskal_uniqueness_diagonal`, `diagonal_isLeast_tensorRank`.
3. **Section 3 — Coordinate 3-Tensors, Vandermonde Families, Khatri–Rao & Strassen Restriction Rank:**
   - `KRankGE.smul`, `KRankGE.map`, `KRankGE.tmul`, `vandermonde_krankGE`,
     `exists_euclidean_krankGE`.
   - `kruskal_tensor_rank_exact`, `kruskal_uniqueness_applyLocal3`,
     `swigluCubicTensor3_rank_ge_of_krank`, `swigluCubicTensor3_rank_exact_of_krank`,
     `swigluCubicTensor3_identifiable`, `swigluCubicTensor3_vandermonde_rank_exact`.
   - `khatriRao_krankGE`, `exists_khatriRao_leftInverse_of_krank`,
     `khatriRao_jennrich_unique_atom_of_krank`, `exists_khatriRao_vandermonde_leftInverse`.
4. **Section 4 — Tied SwiGLU Cubic/Quintic Forms, Real Waring Rank & Single-Readout Identifiability:**
   - `tied_swiglu_cubic_identifiable`, `tied_swiglu_cubic_eq_iff`,
     `tied_swiglu_cubic_krank_one_witness`, `cubic_power_sum_isLeast_length`.
   - `quintic_power_sum_identifiable`, `tied_swiglu_quintic_identifiable`,
     `quintic_power_sum_isLeast_length`.
   - `tied_swiglu_readout_identifiable`, `tied_swiglu_readout_eq_iff`,
     `tied_prenorm_swiglu_readout_identifiable`, `tied_prenorm_swiglu_readout_eq_iff`.
5. **Section 5 — Harshman–Jennrich Exact Equivalence & Sharpness of Kruskal's Bound:**
   - `cpEq_of_parallel`, `add_smul_ne_smul_of_linearIndependent`, `jennrich_unique_iff`,
     `kruskal_bound_sharp` (`2 * R + 2` cannot be weakened to `2 * R + 1` over any field).

## Prior Art & Attribution

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Joseph B. Kruskal**, "Three-way arrays: rank and uniqueness of trilinear decompositions,
    with application to arithmetic complexity and statistics," *Linear Algebra and Its
    Applications* 18(2):95–138, 1977 (Kruskal's uniqueness theorem `2R + 2 ≤ k_A + k_B + k_C`
    and the Permutation Lemma).
  - **Richard A. Harshman**, "Foundations of the PARAFAC procedure: Models and conditions for
    an 'explanatory' multi-modal factor analysis," *UCLA Working Papers in Phonetics* 16:1–84,
    1970 (credits Robert Jennrich for the two-slice matrix-pencil algorithm); **S. E. Leurgans,
    R. T. Ross & R. B. Abel**, "A decomposition for three-way arrays," *SIAM J. Matrix Anal.
    Appl.* 14(4):1064–1083, 1993.
  - **C. G. Khatri & C. Radhakrishna Rao**, "Solutions to some functional equations and their
    applications to characterization of probability distributions," *Sankhyā: The Indian Journal
    of Statistics, Series A* 30(2):167–180, 1968.
  - **N. D. Sidiropoulos & R. Bro**, "On the uniqueness of multilinear decomposition of N-way
    arrays," *J. Chemometrics* 14(3):229–239, 2000 (Kruskal rank of Khatri–Rao products).
  - **T. Jiang & N. D. Sidiropoulos**, *IEEE Trans. Signal Process.* 52:2625–2636, 2004;
    **A. Stegeman & N. D. Sidiropoulos**, *Linear Algebra Appl.* 420:540–552, 2007;
    **J. A. Rhodes**, *Linear Algebra Appl.* 432:1818–1824, 2010; **H. Derksen**,
    *Linear Algebra Appl.* 438:708–712, 2013; **J. M. Landsberg**, *Tensors: Geometry and
    Applications*, AMS, 2012.
  - **Noam Shazeer**, "GLU Variants Improve Transformer," arXiv:2002.05202, 2020;
    **Michael T. Pearce, Thomas Dooms, Alice Rigg, Jose M. Oramas & Lee Sharkey**, "Bilinear
    MLPs enable weight-based mechanistic interpretability," *ICLR 2025*.

## Scope & Non-Claims

- **Exact algebraic uniqueness only:** No recovery algorithm, noise tolerance, or perturbation
  stability bound is proved here.
- **Arbitrary-field generality vs. real specialization:** The Permutation Lemma, Kruskal's
  uniqueness theorem (`kruskal_uniqueness`, `kruskal_uniqueness_existsUnique`,
  `kruskal_isLeast_tensorRank`), `jennrich_unique_iff`, and `kruskal_bound_sharp` hold over
  **every** field `K` (including finite fields; no `[Infinite K]` hypothesis is required).
  The coordinate 3-tensor, Khatri–Rao, Waring-rank, and SwiGLU corollaries are over `ℝ`.
- **Sufficiency and sharpness:** Kruskal's inequality `2 * R + 2 ≤ kA + kB + kC` is sufficient
  for uniqueness; `kruskal_bound_sharp` exhibits sharpness at `(R, R, 1)` (sum `2 * R + 1`)
  for every field and every `R ≥ 2`, while `tied_swiglu_cubic_krank_one_witness` shows the
  Kruskal-rank hypothesis cannot be dropped for tied cubic forms.
- **3-way finite-dimensional scope:** Only 3-way decompositions in finite-dimensional vector
  spaces are formalized (not `N`-way Sidiropoulos–Bro). The tensor-product bridge uses
  `(VA ⊗[K] VB) ⊗[K] VC`.
- **SwiGLU readout hypotheses:** `tied_swiglu_readout_identifiable` and its pre-norm version
  assume the logistic sigmoid gate, tied gate and value vectors (`w = u`), zero additive biases,
  nonvanishing readout weights `⟪v, d j⟫ ≠ 0`, equal neuron count `m`, and (for pre-norm)
  identical `D > 0`, `eps > 0`, `C`, `Γ` with `Γ ∘ₗ C` surjective. They identify `w` and
  `⟪v, d j⟫` up to neuron permutation (not the full down-projection vectors `d j`).
-/

set_option autoImplicit false

namespace StandaloneProofs.MechanisticInterpretability.KruskalThreeWayTensorUniqueness

open Module Finset

/-! ## Section 1: Kruskal Rank, Slice Maps, Khatri–Rao Injectivity & Permutation Lemma -/

/-- Kruskal rank at least `k`: every subfamily of `a` with at most `k` members is linearly
independent. -/
def KRankGE (K : Type*) [Field K] {V : Type*} [AddCommGroup V] [Module K V] {R : ℕ}
    (a : Fin R → V) (k : ℕ) : Prop :=
  ∀ s : Finset (Fin R), s.card ≤ k → LinearIndepOn K a (s : Set (Fin R))

/-- Two `R`-term CP decompositions give the same 3-tensor: the sums
`∑ r, φ (a r) * ψ (b r) * χ (c r)` and `∑ r, φ (a' r) * ψ (b' r) * χ (c' r)` agree for every
triple of linear functionals `(φ, ψ, χ)`. -/
def CPEq (K : Type*) [Field K] {VA VB VC : Type*} [AddCommGroup VA] [Module K VA]
    [AddCommGroup VB] [Module K VB] [AddCommGroup VC] [Module K VC] {R : ℕ}
    (a a' : Fin R → VA) (b b' : Fin R → VB) (c c' : Fin R → VC) : Prop :=
  ∀ (φ : Module.Dual K VA) (ψ : Module.Dual K VB) (χ : Module.Dual K VC),
    ∑ r, φ (a r) * ψ (b r) * χ (c r) = ∑ r, φ (a' r) * ψ (b' r) * χ (c' r)

/-- The slice map `ψ ↦ ∑ r, (y r * ψ (b r)) • a r`, i.e. the matrix `A diag(y) Bᵀ` as a linear map
from `Module.Dual K VB` to `VA`. -/
def sliceMap (K : Type*) [Field K] {VA VB : Type*} [AddCommGroup VA] [Module K VA]
    [AddCommGroup VB] [Module K VB] {R : ℕ} (a : Fin R → VA) (b : Fin R → VB) (y : Fin R → K) :
    Module.Dual K VB →ₗ[K] VA :=
  ∑ r, y r • LinearMap.smulRight (Module.Dual.eval K VB (b r)) (a r)

/-- `sliceMap K a b y ψ = ∑ r, (y r * ψ (b r)) • a r`. -/
theorem sliceMap_apply (K : Type*) [Field K] {VA VB : Type*} [AddCommGroup VA] [Module K VA]
    [AddCommGroup VB] [Module K VB] {R : ℕ} (a : Fin R → VA) (b : Fin R → VB) (y : Fin R → K)
    (ψ : Module.Dual K VB) :
    sliceMap K a b y ψ = ∑ r, (y r * ψ (b r)) • a r := by
  simp [sliceMap, LinearMap.sum_apply, mul_smul]

/-- A Kruskal-rank bound `k` implies every smaller bound. -/
theorem KRankGE.mono {K : Type*} [Field K] {V : Type*} [AddCommGroup V] [Module K V] {R : ℕ}
    {a : Fin R → V} {k k' : ℕ} (h : KRankGE K a k) (hk : k' ≤ k) : KRankGE K a k' :=
  fun s hs => h s (hs.trans hk)

/-- A family with Kruskal rank at least `k ≥ 1` has no zero member. -/
theorem KRankGE.ne_zero {K : Type*} [Field K] {V : Type*} [AddCommGroup V] [Module K V] {R : ℕ}
    {a : Fin R → V} {k : ℕ} (h : KRankGE K a k) (hk : 1 ≤ k) (r : Fin R) : a r ≠ 0 :=
  (h {r} (by simpa using hk)).ne_zero (by simp)

/-- A linearly independent family has Kruskal rank at least `k` for every `k`. -/
theorem KRankGE.of_linearIndependent {K : Type*} [Field K] {V : Type*} [AddCommGroup V]
    [Module K V] {R : ℕ} {a : Fin R → V} (h : LinearIndependent K a) (k : ℕ) : KRankGE K a k :=
  fun _ _ => h.linearIndepOn _

/-- Kruskal rank at least 1 means that no member is zero. -/
theorem krankGE_one_iff {K : Type*} [Field K] {V : Type*} [AddCommGroup V] [Module K V] {R : ℕ}
    {a : Fin R → V} : KRankGE K a 1 ↔ ∀ r, a r ≠ 0 := by
  refine ⟨fun h => h.ne_zero le_rfl, fun h s hs => ?_⟩
  rcases Nat.le_one_iff_eq_zero_or_eq_one.mp hs with h0 | h1
  · rw [Finset.card_eq_zero.mp h0, Finset.coe_empty]
    exact linearIndepOn_empty K a
  · obtain ⟨r, rfl⟩ := Finset.card_eq_one.mp h1
    rw [Finset.coe_singleton]
    exact LinearIndepOn.singleton (h r)

/-- Kruskal rank at least 2 means that no member is zero and no member is a scalar multiple of
another member. -/
theorem krankGE_two_iff {K : Type*} [Field K] {V : Type*} [AddCommGroup V] [Module K V] {R : ℕ}
    {a : Fin R → V} :
    KRankGE K a 2 ↔ (∀ r, a r ≠ 0) ∧ ∀ r t, r ≠ t → ∀ α : K, α • a r ≠ a t := by
  constructor
  · intro h
    refine ⟨h.ne_zero (by norm_num), fun r t hrt => ?_⟩
    have h2 := h {r, t} Finset.card_le_two
    rw [Finset.coe_insert, Finset.coe_singleton] at h2
    exact (linearIndepOn_pair_iff a hrt (h.ne_zero (by norm_num) r)).mp h2
  · rintro ⟨h0, h2⟩ s hs
    rcases Nat.lt_or_ge s.card 2 with hlt | hge
    · have h1 : KRankGE K a 1 := krankGE_one_iff.mpr h0
      exact h1 s (by omega)
    · obtain ⟨r, t, hrt, rfl⟩ := Finset.card_eq_two.mp (show s.card = 2 by omega)
      rw [Finset.coe_insert, Finset.coe_singleton]
      exact (linearIndepOn_pair_iff a hrt (h0 r)).mpr (h2 r t hrt)

/-- Slices of equal decompositions agree: if `CPEq K a a' b b' c c'`, then for every functional
`χ` on `VC`, `sliceMap K a b (χ ∘ c) = sliceMap K a' b' (χ ∘ c')`. -/
theorem sliceMap_eq_of_cpEq (K : Type*) [Field K] {VA VB VC : Type*} [AddCommGroup VA]
    [Module K VA] [AddCommGroup VB] [Module K VB] [AddCommGroup VC] [Module K VC] {R : ℕ}
    {a a' : Fin R → VA} {b b' : Fin R → VB} {c c' : Fin R → VC} (hT : CPEq K a a' b b' c c')
    (χ : Module.Dual K VC) :
    sliceMap K a b (fun r => χ (c r)) = sliceMap K a' b' (fun r => χ (c' r)) := by
  ext ψ
  rw [← sub_eq_zero, ← Module.forall_dual_apply_eq_zero_iff K]
  intro φ
  rw [map_sub, sub_eq_zero, sliceMap_apply, sliceMap_apply, map_sum, map_sum]
  simp only [map_smul, smul_eq_mul]
  calc ∑ r, χ (c r) * ψ (b r) * φ (a r) = ∑ r, φ (a r) * ψ (b r) * χ (c r) :=
        Finset.sum_congr rfl fun r _ => by ring
    _ = ∑ r, φ (a' r) * ψ (b' r) * χ (c' r) := hT φ ψ χ
    _ = ∑ r, χ (c' r) * ψ (b' r) * φ (a' r) := Finset.sum_congr rfl fun r _ => by ring

/-- Upper bound on slice ranks: the range of `sliceMap K a b y` has dimension at most the number
of indices `r` with `y r ≠ 0`. -/
theorem finrank_range_sliceMap_le (K : Type*) [Field K] [DecidableEq K] {VA VB : Type*}
    [AddCommGroup VA] [Module K VA] [AddCommGroup VB] [Module K VB] {R : ℕ}
    (a : Fin R → VA) (b : Fin R → VB) (y : Fin R → K) :
    finrank K (LinearMap.range (sliceMap K a b y)) ≤ (univ.filter fun r => y r ≠ 0).card := by
  classical
  set U := univ.filter fun r => y r ≠ 0 with hU
  have hle : LinearMap.range (sliceMap K a b y) ≤
      Submodule.span K ((U.image a : Finset VA) : Set VA) := by
    rintro _ ⟨ψ, rfl⟩
    rw [sliceMap_apply]
    refine Submodule.sum_mem _ fun r _ => ?_
    by_cases hr : y r = 0
    · simp [hr]
    · exact Submodule.smul_mem _ _ (Submodule.subset_span
        (Finset.mem_coe.mpr (Finset.mem_image_of_mem a (by simp [U, hr]))))
  calc finrank K (LinearMap.range (sliceMap K a b y))
      ≤ finrank K (Submodule.span K ((U.image a : Finset VA) : Set VA)) :=
        Submodule.finrank_mono hle
    _ ≤ (U.image a).card := finrank_span_finset_le_card _
    _ ≤ U.card := card_image_le

/-- Sylvester-type lower bound on slice ranks: with `w = #{r | y r ≠ 0}`, if `a` has Kruskal rank
at least `kA` and `b` has Kruskal rank at least `kB`, then
`min w kA + min w kB ≤ w + finrank (range (sliceMap K a b y))`. -/
theorem min_add_min_le_finrank_range_sliceMap (K : Type*) [Field K] [DecidableEq K]
    {VA VB : Type*} [AddCommGroup VA] [Module K VA] [FiniteDimensional K VA] [AddCommGroup VB]
    [Module K VB] [FiniteDimensional K VB] {R : ℕ} {a : Fin R → VA} {b : Fin R → VB} {kA kB : ℕ}
    (hA : KRankGE K a kA) (hB : KRankGE K b kB) (y : Fin R → K) :
    min (univ.filter fun r => y r ≠ 0).card kA + min (univ.filter fun r => y r ≠ 0).card kB ≤
      (univ.filter fun r => y r ≠ 0).card + finrank K (LinearMap.range (sliceMap K a b y)) := by
  classical
  set U := univ.filter fun r => y r ≠ 0 with hU
  set S := sliceMap K a b y with hS
  obtain ⟨UB, hUB, hUBcard⟩ := Finset.exists_subset_card_eq (min_le_left U.card kB)
  obtain ⟨UA, hUA, hUAcard⟩ := Finset.exists_subset_card_eq (min_le_left U.card kA)
  have hbind : LinearIndepOn K b (UB : Set (Fin R)) := hB UB (hUBcard ▸ min_le_right _ _)
  have haind : LinearIndepOn K a (UA : Set (Fin R)) := hA UA (hUAcard ▸ min_le_right _ _)
  set Q : Submodule K VA := Submodule.span K ((((U \ UB).image a : Finset VA)) : Set VA) with hQ
  have hkey : Submodule.span K ((U.image a : Finset VA) : Set VA) ≤ LinearMap.range S ⊔ Q := by
    rw [Submodule.span_le]
    intro v hv
    simp only [Finset.coe_image, Set.mem_image, Finset.mem_coe] at hv
    obtain ⟨s, hsU, rfl⟩ := hv
    by_cases hsB : s ∈ UB
    · have hins : (UB : Set (Fin R)) =
          insert s ((UB.erase s : Finset (Fin R)) : Set (Fin R)) := by
        rw [← Finset.coe_insert, Finset.insert_erase hsB]
      have hnot : b s ∉ Submodule.span K (b '' ((UB.erase s : Finset (Fin R)) : Set (Fin R))) := by
        have h := hbind
        rw [hins, linearIndepOn_insert (by simp)] at h
        exact h.2
      obtain ⟨ψ, hψs, hψ0⟩ := Submodule.exists_dual_map_eq_bot_of_notMem hnot inferInstance
      have hψ : ∀ t ∈ UB, t ≠ s → ψ (b t) = 0 := by
        intro t ht hts
        have hmem : ψ (b t) ∈ (Submodule.span K (b '' ((UB.erase s : Finset (Fin R)) :
            Set (Fin R)))).map ψ :=
          Submodule.mem_map_of_mem (Submodule.subset_span ⟨t, by simp [ht, hts], rfl⟩)
        rw [hψ0] at hmem
        exact (Submodule.mem_bot K).mp hmem
      have hys : y s ≠ 0 := by simpa [U] using hsU
      have hrest : S ψ - (y s * ψ (b s)) • a s ∈ Q := by
        rw [hS, sliceMap_apply, ← Finset.add_sum_erase _ _ (Finset.mem_univ s),
          add_sub_cancel_left]
        refine Submodule.sum_mem _ fun t ht => ?_
        have hts : t ≠ s := Finset.ne_of_mem_erase ht
        by_cases hyt : y t = 0
        · simp [hyt]
        by_cases htB : t ∈ UB
        · simp [hψ t htB hts]
        · exact Submodule.smul_mem _ _ (Submodule.subset_span
            (Finset.mem_coe.mpr (Finset.mem_image_of_mem a (by simp [U, hyt, htB]))))
      have hne : y s * ψ (b s) ≠ 0 := mul_ne_zero hys hψs
      have hmem : (y s * ψ (b s)) • a s ∈ LinearMap.range S ⊔ Q := by
        have h1 : S ψ ∈ LinearMap.range S ⊔ Q := Submodule.mem_sup_left ⟨ψ, rfl⟩
        have h2 : S ψ - (y s * ψ (b s)) • a s ∈ LinearMap.range S ⊔ Q :=
          Submodule.mem_sup_right hrest
        have h3 := Submodule.sub_mem _ h1 h2
        rwa [sub_sub_cancel] at h3
      have h4 := Submodule.smul_mem _ (y s * ψ (b s))⁻¹ hmem
      rwa [smul_smul, inv_mul_cancel₀ hne, one_smul] at h4
    · exact Submodule.mem_sup_right (Submodule.subset_span
        (Finset.mem_coe.mpr (Finset.mem_image_of_mem a (by simp [hsU, hsB]))))
  have h1 : finrank K (Submodule.span K (a '' (UA : Set (Fin R)))) = UA.card := by
    have h := finrank_span_eq_card (R := K) haind
    rw [← Set.image_eq_range] at h
    rw [h]
    simp
  have h2 : Submodule.span K (a '' (UA : Set (Fin R))) ≤
      Submodule.span K ((U.image a : Finset VA) : Set VA) := by
    apply Submodule.span_mono
    rw [Finset.coe_image]
    exact Set.image_mono (Finset.coe_subset.mpr hUA)
  have h3 : finrank K Q ≤ (U \ UB).card :=
    (finrank_span_finset_le_card _).trans card_image_le
  have h4 := Submodule.finrank_add_le_finrank_add_finrank (LinearMap.range S) Q
  have h5 := Submodule.finrank_mono hkey
  have h6 := Submodule.finrank_mono h2
  have h7 : (U \ UB).card = U.card - UB.card := Finset.card_sdiff_of_subset hUB
  have h8 : UB.card ≤ U.card := Finset.card_le_card hUB
  omega

/-- The naive bound `min w (kA + kB - w) ≤ finrank (range (sliceMap K a b y))` (with
`w = #{r | y r ≠ 0}`) is false in general, while `min_add_min_le_finrank_range_sliceMap` holds:
for `a` the standard basis of `ℚ⁴`, `b r = (1, r) ∈ ℚ²`, and `y = (1, 1, 1, 0)`, the slice
has rank at most `2 < min 3 (4 + 2 - 3) = 3`. -/
theorem finrank_range_sliceMap_lt_min_witness :
    ∃ (a : Fin 4 → Fin 4 → ℚ) (b : Fin 4 → Fin 2 → ℚ) (y : Fin 4 → ℚ),
      KRankGE ℚ a 4 ∧ KRankGE ℚ b 2 ∧
      finrank ℚ (LinearMap.range (sliceMap ℚ a b y)) <
        min (univ.filter fun r => y r ≠ 0).card (4 + 2 - (univ.filter fun r => y r ≠ 0).card) := by
  refine ⟨Pi.basisFun ℚ (Fin 4), fun r => ![1, ((r : ℕ) : ℚ)], ![1, 1, 1, 0],
    KRankGE.of_linearIndependent (Pi.basisFun ℚ (Fin 4)).linearIndependent 4, ?_, ?_⟩
  · rw [krankGE_two_iff]
    refine ⟨fun r h => ?_, fun r t hrt α h => ?_⟩
    · have h0 := congrFun h 0
      simp at h0
    · have h0 := congrFun h 0
      have h1 := congrFun h 1
      simp only [Pi.smul_apply, Matrix.cons_val_zero, Matrix.cons_val_one, smul_eq_mul,
        mul_one] at h0 h1
      rw [h0, one_mul] at h1
      exact hrt (Fin.ext (by exact_mod_cast h1))
  · have hcard : (univ.filter fun r => (![1, 1, 1, 0] : Fin 4 → ℚ) r ≠ 0).card = 3 := by
      simp [Finset.card_filter, Fin.sum_univ_four]
    have hle : finrank ℚ (LinearMap.range (sliceMap ℚ (Pi.basisFun ℚ (Fin 4))
        (fun r : Fin 4 => ![(1 : ℚ), ((r : ℕ) : ℚ)]) ![1, 1, 1, 0])) ≤ 2 := by
      refine (LinearMap.finrank_range_le _).trans ?_
      rw [Subspace.dual_finrank_eq, Module.finrank_fin_fun]
    rw [hcard]
    omega

/-- Khatri–Rao injectivity (support form): let `a` have Kruskal rank at least `kA ≥ 1` and `b`
Kruskal rank at least `kB ≥ 1`. If `z` vanishes outside a set `s` with `#s + 1 ≤ kA + kB` and
`∑ r, z r * φ (a r) * ψ (b r) = 0` for all functionals `φ`, `ψ`, then `z = 0`. -/
theorem cp_coeff_eq_zero_of_krank_of_support (K : Type*) [Field K] {VA VB : Type*}
    [AddCommGroup VA] [Module K VA] [FiniteDimensional K VA] [AddCommGroup VB] [Module K VB]
    [FiniteDimensional K VB] {R : ℕ} {a : Fin R → VA} {b : Fin R → VB} {kA kB : ℕ}
    (hA : KRankGE K a kA) (hB : KRankGE K b kB) (hA1 : 1 ≤ kA) (hB1 : 1 ≤ kB)
    (z : Fin R → K) (s : Finset (Fin R)) (hzs : ∀ r ∉ s, z r = 0) (hs : s.card + 1 ≤ kA + kB)
    (hz : ∀ (φ : Module.Dual K VA) (ψ : Module.Dual K VB), ∑ r, z r * φ (a r) * ψ (b r) = 0) :
    z = 0 := by
  classical
  have hS : sliceMap K a b z = 0 := by
    ext ψ
    rw [LinearMap.zero_apply, ← Module.forall_dual_apply_eq_zero_iff K]
    intro φ
    rw [sliceMap_apply, map_sum]
    simp only [map_smul, smul_eq_mul]
    rw [← hz φ ψ]
    exact Finset.sum_congr rfl fun r _ => by ring
  have hge := min_add_min_le_finrank_range_sliceMap K hA hB z
  rw [hS, LinearMap.range_zero, finrank_bot] at hge
  have hsub : (univ.filter fun r => z r ≠ 0) ⊆ s := by
    intro r hr
    by_contra hrs
    simp [hzs r hrs] at hr
  have hcard := Finset.card_le_card hsub
  have hw : (univ.filter fun r => z r ≠ 0).card = 0 := by omega
  rw [Finset.card_eq_zero, Finset.filter_eq_empty_iff] at hw
  funext r
  simpa using hw (Finset.mem_univ r)

/-- Khatri–Rao injectivity (Sidiropoulos–Bro 2000): if `a` has Kruskal rank at least `kA ≥ 1`,
`b` has Kruskal rank at least `kB ≥ 1`, `R + 1 ≤ kA + kB`, and
`∑ r, z r * φ (a r) * ψ (b r) = 0` for all functionals `φ`, `ψ`, then `z = 0`. -/
theorem cp_coeff_eq_zero_of_krank (K : Type*) [Field K] {VA VB : Type*} [AddCommGroup VA]
    [Module K VA] [FiniteDimensional K VA] [AddCommGroup VB] [Module K VB]
    [FiniteDimensional K VB] {R : ℕ} {a : Fin R → VA} {b : Fin R → VB} {kA kB : ℕ}
    (hA : KRankGE K a kA) (hB : KRankGE K b kB) (hA1 : 1 ≤ kA) (hB1 : 1 ≤ kB)
    (hk : R + 1 ≤ kA + kB) (z : Fin R → K)
    (hz : ∀ (φ : Module.Dual K VA) (ψ : Module.Dual K VB), ∑ r, z r * φ (a r) * ψ (b r) = 0) :
    z = 0 :=
  cp_coeff_eq_zero_of_krank_of_support K hA hB hA1 hB1 z univ
    (fun r hr => absurd (Finset.mem_univ r) hr) (by simpa using hk) hz

/-- Sharpness of `R + 1 ≤ kA + kB` in `cp_coeff_eq_zero_of_krank` at `R = 2, kA = kB = 1`. -/
theorem cp_coeff_eq_zero_of_krank_bound_sharp (K : Type*) [Field K] :
    ∃ a b z : Fin 2 → K, KRankGE K a 1 ∧ KRankGE K b 1 ∧
      (∀ (φ ψ : Module.Dual K K), ∑ r, z r * φ (a r) * ψ (b r) = 0) ∧ z ≠ 0 := by
  refine ⟨fun _ => 1, fun _ => 1, ![1, -1], krankGE_one_iff.mpr fun _ => one_ne_zero,
    krankGE_one_iff.mpr fun _ => one_ne_zero, fun φ ψ => ?_, fun h => ?_⟩
  · simp only [Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one]
    ring
  · have h0 := congrFun h 0
    simp at h0

section PermutationLemma

variable {K : Type*} [Field K] {V : Type*} [AddCommGroup V] [Module K V] {R : ℕ}

/-- First consequence of the permutation-lemma hypothesis: `span (range c) ≤ span (range c')`. -/
theorem span_range_le_of_permCond [DecidableEq K] (c c' : Fin R → V)
    (hcond : ∀ χ : Module.Dual K V, (univ.filter fun r => χ (c' r) ≠ 0).card +
        finrank K (Submodule.span K (Set.range c')) ≤ R + 1 →
      (univ.filter fun r => χ (c r) ≠ 0).card ≤ (univ.filter fun r => χ (c' r) ≠ 0).card) :
    Submodule.span K (Set.range c) ≤ Submodule.span K (Set.range c') := by
  rw [Submodule.span_le]
  rintro _ ⟨r, rfl⟩
  by_contra hr
  obtain ⟨χ, hχr, hχ0⟩ := Submodule.exists_dual_map_eq_bot_of_notMem hr inferInstance
  have hχ : ∀ t, χ (c' t) = 0 := fun t => by
    have hmem : χ (c' t) ∈ (Submodule.span K (Set.range c')).map χ :=
      Submodule.mem_map_of_mem (Submodule.subset_span ⟨t, rfl⟩)
    rw [hχ0] at hmem
    exact (Submodule.mem_bot K).mp hmem
  have h0 : (univ.filter fun t => χ (c' t) ≠ 0) = ∅ := by
    ext t
    simp [hχ t]
  have hρ : finrank K (Submodule.span K (Set.range c')) ≤ R := by
    have := finrank_range_le_card (R := K) c'
    simp only [Fintype.card_fin] at this
    exact this
  have h1 := hcond χ (by rw [h0, Finset.card_empty]; omega)
  rw [h0, Finset.card_empty, Nat.le_zero, Finset.card_eq_zero] at h1
  have h2 : r ∈ (univ.filter fun t => χ (c t) ≠ 0) := by simp [hχr]
  rw [h1] at h2
  exact Finset.notMem_empty r h2

open Classical in
private theorem permCount_base [DecidableEq K] [FiniteDimensional K V] (c c' : Fin R → V)
    (hcond : ∀ χ : Module.Dual K V, (univ.filter fun r => χ (c' r) ≠ 0).card +
        finrank K (Submodule.span K (Set.range c')) ≤ R + 1 →
      (univ.filter fun r => χ (c r) ≠ 0).card ≤ (univ.filter fun r => χ (c' r) ≠ 0).card)
    (hspan : Submodule.span K (Set.range c) ≤ Submodule.span K (Set.range c'))
    (s : Finset (Fin R))
    (hdim : finrank K (Submodule.span K (c' '' (s : Set (Fin R)))) + 1 =
      finrank K (Submodule.span K (Set.range c'))) :
    (univ.filter fun r => c' r ∈ Submodule.span K (c' '' (s : Set (Fin R)))).card ≤
      (univ.filter fun r => c r ∈ Submodule.span K (c' '' (s : Set (Fin R)))).card := by
  set P := Submodule.span K (c' '' (s : Set (Fin R))) with hP
  set W' := Submodule.span K (Set.range c') with hW'
  have hc'W : ∀ r, c' r ∈ W' := fun r => Submodule.subset_span ⟨r, rfl⟩
  have hcW : ∀ r, c r ∈ W' := fun r => hspan (Submodule.subset_span ⟨r, rfl⟩)
  have hPW : P ≤ W' := Submodule.span_mono (Set.image_subset_range _ _)
  obtain ⟨j, hj⟩ : ∃ j, c' j ∉ P := by
    by_contra h
    push Not at h
    have h1 : W' ≤ P := Submodule.span_le.mpr (by rintro _ ⟨j, rfl⟩; exact h j)
    have h2 := Submodule.finrank_mono h1
    omega
  obtain ⟨χ, hχj, hχ0⟩ := Submodule.exists_dual_map_eq_bot_of_notMem hj inferInstance
  have hχP : ∀ v ∈ P, χ v = 0 := fun v hv => by
    have hmem : χ v ∈ P.map χ := Submodule.mem_map_of_mem hv
    rw [hχ0] at hmem
    exact (Submodule.mem_bot K).mp hmem
  have hW'eq : P ⊔ Submodule.span K {c' j} = W' := by
    apply Submodule.eq_of_le_of_finrank_eq
    · exact sup_le hPW ((Submodule.span_singleton_le_iff_mem _ _).mpr (hc'W j))
    · rw [Submodule.finrank_sup_span_singleton hj]
      omega
  have hiff : ∀ v ∈ W', χ v = 0 ↔ v ∈ P := by
    intro v hv
    refine ⟨fun h0 => ?_, hχP v⟩
    rw [← hW'eq, Submodule.mem_sup] at hv
    obtain ⟨p, hp, w, hw, rfl⟩ := hv
    obtain ⟨t, rfl⟩ := Submodule.mem_span_singleton.mp hw
    rw [map_add, hχP p hp, zero_add, map_smul, smul_eq_mul] at h0
    have ht : t = 0 := (mul_eq_zero.mp h0).resolve_right hχj
    simp [ht, hp]
  have e1 : (univ.filter fun r => χ (c' r) ≠ 0) = univ.filter fun r => c' r ∉ P :=
    Finset.filter_congr fun r _ => by rw [Ne, hiff _ (hc'W r)]
  have e2 : (univ.filter fun r => χ (c r) ≠ 0) = univ.filter fun r => c r ∉ P :=
    Finset.filter_congr fun r _ => by rw [Ne, hiff _ (hcW r)]
  have hs1 : finrank K P ≤ s.card := by
    have h := finrank_span_finset_le_card (R := K) (s.image c')
    rw [Finset.coe_image] at h
    exact h.trans card_image_le
  have hs2 : s ⊆ univ.filter fun r => c' r ∈ P := fun r hr => by
    simp only [Finset.mem_filter, Finset.mem_univ, true_and]
    exact Submodule.subset_span ⟨r, hr, rfl⟩
  have hs3 := Finset.card_le_card hs2
  have hsplit' := Finset.card_filter_add_card_filter_not (s := univ) (fun r => c' r ∈ P)
  have hsplit := Finset.card_filter_add_card_filter_not (s := univ) (fun r => c r ∈ P)
  rw [Finset.card_univ, Fintype.card_fin] at hsplit hsplit'
  have h := hcond χ (by rw [e1]; omega)
  rw [e1, e2] at h
  omega

open Classical in
private theorem permCount_step [FiniteDimensional K V] (c c' : Fin R → V) (k : ℕ)
    (IH : ∀ s : Finset (Fin R),
        finrank K (Submodule.span K (c' '' (s : Set (Fin R)))) + 1 + k =
          finrank K (Submodule.span K (Set.range c')) →
        (univ.filter fun r => c' r ∈ Submodule.span K (c' '' (s : Set (Fin R)))).card ≤
          (univ.filter fun r => c r ∈ Submodule.span K (c' '' (s : Set (Fin R)))).card)
    (s : Finset (Fin R))
    (hdim : finrank K (Submodule.span K (c' '' (s : Set (Fin R)))) + 1 + (k + 1) =
        finrank K (Submodule.span K (Set.range c'))) :
    (univ.filter fun r => c' r ∈ Submodule.span K (c' '' (s : Set (Fin R)))).card ≤
      (univ.filter fun r => c r ∈ Submodule.span K (c' '' (s : Set (Fin R)))).card := by
  set P := Submodule.span K (c' '' (s : Set (Fin R))) with hP
  set W' := Submodule.span K (Set.range c') with hW'
  set T := univ.filter fun r => c' r ∉ P with hT
  set 𝒲 : Finset (Submodule K V) := T.image fun r => P ⊔ Submodule.span K {c' r} with h𝒲
  have hspanned : ∀ r, P ⊔ Submodule.span K {c' r} =
      Submodule.span K (c' '' ((insert r s : Finset (Fin R)) : Set (Fin R))) := by
    intro r
    rw [Finset.coe_insert, Set.image_insert_eq, Submodule.span_insert, sup_comm]
  have hdimW : ∀ r ∈ T, finrank K (P ⊔ Submodule.span K {c' r} : Submodule K V) =
      finrank K P + 1 := by
    intro r hr
    exact Submodule.finrank_sup_span_singleton (Finset.mem_filter.mp hr).2
  have hPle : ∀ W ∈ 𝒲, P ≤ W := by
    intro W hW
    obtain ⟨r, _, rfl⟩ := Finset.mem_image.mp hW
    exact le_sup_left
  have huniq : ∀ W ∈ 𝒲, ∀ v ∈ W, v ∉ P → W = P ⊔ Submodule.span K {v} := by
    intro W hW v hvW hvP
    obtain ⟨r, hr, rfl⟩ := Finset.mem_image.mp hW
    symm
    apply Submodule.eq_of_le_of_finrank_eq
    · exact sup_le le_sup_left ((Submodule.span_singleton_le_iff_mem _ _).mpr hvW)
    · rw [Submodule.finrank_sup_span_singleton hvP, hdimW r hr]
  have hcover : ∀ r, c' r ∉ P → P ⊔ Submodule.span K {c' r} ∈ 𝒲 := by
    intro r hr
    exact Finset.mem_image_of_mem _ (Finset.mem_filter.mpr ⟨Finset.mem_univ r, hr⟩)
  have hself : ∀ v : V, v ∈ P ⊔ Submodule.span K {v} := fun v =>
    Submodule.mem_sup_right (Submodule.mem_span_singleton_self v)
  have hIH : ∀ W ∈ 𝒲,
      (univ.filter fun r => c' r ∈ W).card ≤ (univ.filter fun r => c r ∈ W).card := by
    intro W hW
    obtain ⟨r, hr, rfl⟩ := Finset.mem_image.mp hW
    rw [hspanned r]
    apply IH
    rw [← hspanned r, hdimW r hr]
    omega
  have hm : 2 ≤ 𝒲.card := by
    by_contra hlt
    obtain ⟨j, hj⟩ : ∃ j, c' j ∉ P := by
      by_contra h
      push Not at h
      have h1 : W' ≤ P := Submodule.span_le.mpr (by rintro _ ⟨j, rfl⟩; exact h j)
      have h2 := Submodule.finrank_mono h1
      omega
    have hall : ∀ r, c' r ∈ P ⊔ Submodule.span K {c' j} := by
      intro r
      by_cases hr : c' r ∈ P
      · exact Submodule.mem_sup_left hr
      · have h1 := hcover r hr
        have h2 := hcover j hj
        have h3 : P ⊔ Submodule.span K {c' r} = P ⊔ Submodule.span K {c' j} :=
          Finset.card_le_one.mp (by omega) _ h1 _ h2
        rw [← h3]
        exact hself _
    have h1 : W' ≤ P ⊔ Submodule.span K {c' j} :=
      Submodule.span_le.mpr (by rintro _ ⟨r, rfl⟩; exact hall r)
    have h3 := Submodule.finrank_mono h1
    have h4 := hdimW j (Finset.mem_filter.mpr ⟨Finset.mem_univ j, hj⟩)
    omega
  have hswap : ∀ u : Fin R → V, ∑ W ∈ 𝒲, (univ.filter fun r => u r ∈ W).card =
      ∑ r, (𝒲.filter fun W => u r ∈ W).card := by
    intro u
    simp only [Finset.card_filter]
    exact Finset.sum_comm
  have hupper : ∀ r, (𝒲.filter fun W => c r ∈ W).card ≤ if c r ∈ P then 𝒲.card else 1 := by
    intro r
    split_ifs with hr
    · exact Finset.card_filter_le _ _
    · refine Finset.card_le_one.mpr fun W1 h1 W2 h2 => ?_
      rw [Finset.mem_filter] at h1 h2
      rw [huniq W1 h1.1 _ h1.2 hr, huniq W2 h2.1 _ h2.2 hr]
  have hlower : ∀ r, (if c' r ∈ P then 𝒲.card else 1) ≤ (𝒲.filter fun W => c' r ∈ W).card := by
    intro r
    split_ifs with hr
    · rw [Finset.filter_true_of_mem fun W hW => hPle W hW hr]
    · exact Finset.card_pos.mpr ⟨_, Finset.mem_filter.mpr ⟨hcover r hr, hself _⟩⟩
  have hsum : ∀ u : Fin R → V, ∑ r, (if u r ∈ P then 𝒲.card else 1) =
      𝒲.card * (univ.filter fun r => u r ∈ P).card + (univ.filter fun r => u r ∉ P).card := by
    intro u
    rw [Finset.sum_ite, Finset.sum_const, Finset.sum_const, smul_eq_mul, smul_eq_mul, mul_one,
      mul_comm]
  have hchain : 𝒲.card * (univ.filter fun r => c' r ∈ P).card +
        (univ.filter fun r => c' r ∉ P).card ≤
      𝒲.card * (univ.filter fun r => c r ∈ P).card + (univ.filter fun r => c r ∉ P).card := by
    rw [← hsum, ← hsum]
    calc ∑ r, (if c' r ∈ P then 𝒲.card else 1)
        ≤ ∑ r, (𝒲.filter fun W => c' r ∈ W).card := Finset.sum_le_sum fun r _ => hlower r
      _ = ∑ W ∈ 𝒲, (univ.filter fun r => c' r ∈ W).card := (hswap c').symm
      _ ≤ ∑ W ∈ 𝒲, (univ.filter fun r => c r ∈ W).card := Finset.sum_le_sum hIH
      _ = ∑ r, (𝒲.filter fun W => c r ∈ W).card := hswap c
      _ ≤ ∑ r, (if c r ∈ P then 𝒲.card else 1) := Finset.sum_le_sum fun r _ => hupper r
  have hs1 := Finset.card_filter_add_card_filter_not (s := univ) (fun r => c' r ∈ P)
  have hs2 := Finset.card_filter_add_card_filter_not (s := univ) (fun r => c r ∈ P)
  nlinarith

open Classical in
private theorem permCount_aux [DecidableEq K] [FiniteDimensional K V] (c c' : Fin R → V)
    (hcond : ∀ χ : Module.Dual K V, (univ.filter fun r => χ (c' r) ≠ 0).card +
        finrank K (Submodule.span K (Set.range c')) ≤ R + 1 →
      (univ.filter fun r => χ (c r) ≠ 0).card ≤ (univ.filter fun r => χ (c' r) ≠ 0).card)
    (hspan : Submodule.span K (Set.range c) ≤ Submodule.span K (Set.range c'))
    (k : ℕ) (s : Finset (Fin R))
    (hdim : finrank K (Submodule.span K (c' '' (s : Set (Fin R)))) + 1 + k =
      finrank K (Submodule.span K (Set.range c'))) :
    (univ.filter fun r => c' r ∈ Submodule.span K (c' '' (s : Set (Fin R)))).card ≤
      (univ.filter fun r => c r ∈ Submodule.span K (c' '' (s : Set (Fin R)))).card := by
  induction k generalizing s with
  | zero => exact permCount_base c c' hcond hspan s (by omega)
  | succ k ih => exact permCount_step c c' k ih s hdim

open Classical in
/-- The counting step of Kruskal's permutation lemma: every proper subspace
`P = span (c' '' s)` of `span (range c')` contains at least as many members of `c` as of `c'`. -/
theorem card_filter_mem_span_le_of_permCond [DecidableEq K] [FiniteDimensional K V]
    (c c' : Fin R → V)
    (hcond : ∀ χ : Module.Dual K V, (univ.filter fun r => χ (c' r) ≠ 0).card +
        finrank K (Submodule.span K (Set.range c')) ≤ R + 1 →
      (univ.filter fun r => χ (c r) ≠ 0).card ≤ (univ.filter fun r => χ (c' r) ≠ 0).card)
    (s : Finset (Fin R))
    (hs : finrank K (Submodule.span K (c' '' (s : Set (Fin R)))) <
      finrank K (Submodule.span K (Set.range c'))) :
    (univ.filter fun r => c' r ∈ Submodule.span K (c' '' (s : Set (Fin R)))).card ≤
      (univ.filter fun r => c r ∈ Submodule.span K (c' '' (s : Set (Fin R)))).card :=
  permCount_aux c c' hcond (span_range_le_of_permCond c c' hcond)
    (finrank K (Submodule.span K (Set.range c')) -
      finrank K (Submodule.span K (c' '' (s : Set (Fin R)))) - 1) s (by omega)

end PermutationLemma

/-- Kruskal's permutation lemma for a family `c` without zero members (Kruskal rank at least 1),
over an arbitrary field. -/
theorem permutation_lemma_of_ne_zero (K : Type*) [Field K] [DecidableEq K] {V : Type*}
    [AddCommGroup V] [Module K V] [FiniteDimensional K V] {R : ℕ} (c c' : Fin R → V)
    (hc : ∀ r, c r ≠ 0)
    (hcond : ∀ χ : Module.Dual K V, (univ.filter fun r => χ (c' r) ≠ 0).card +
        finrank K (Submodule.span K (Set.range c')) ≤ R + 1 →
      (univ.filter fun r => χ (c r) ≠ 0).card ≤ (univ.filter fun r => χ (c' r) ≠ 0).card) :
    ∃ (σ : Equiv.Perm (Fin R)) (μ : Fin R → K), (∀ r, μ r ≠ 0) ∧ ∀ r, c' r = μ r • c (σ r) := by
  classical
  have hspan := span_range_le_of_permCond c c' hcond
  rcases Nat.eq_zero_or_pos R with hR | hR
  · subst hR
    exact ⟨1, fun _ => 1, fun r => r.elim0, fun r => r.elim0⟩
  set ρ := finrank K (Submodule.span K (Set.range c')) with hρ
  have hcW : ∀ t, c t ∈ Submodule.span K (Set.range c') := fun t =>
    hspan (Submodule.subset_span ⟨t, rfl⟩)
  have hc'W : ∀ t, c' t ∈ Submodule.span K (Set.range c') := fun t =>
    Submodule.subset_span ⟨t, rfl⟩
  have hρ1 : 1 ≤ ρ := by
    by_contra h
    have h0 : Submodule.span K (Set.range c') = ⊥ := Submodule.finrank_eq_zero.mp (by omega)
    have h1 := hcW ⟨0, hR⟩
    rw [h0, Submodule.mem_bot] at h1
    exact hc _ h1
  have hc'0 : ∀ r, c' r ≠ 0 := by
    have hbot : finrank K
        (Submodule.span K (c' '' ((∅ : Finset (Fin R)) : Set (Fin R)))) = 0 := by
      simp
    have h := card_filter_mem_span_le_of_permCond c c' hcond ∅ (by rw [hbot]; omega)
    have hz : (univ.filter fun t => c t ∈
        Submodule.span K (c' '' ((∅ : Finset (Fin R)) : Set (Fin R)))).card = 0 := by
      rw [Finset.card_eq_zero, Finset.filter_eq_empty_iff]
      intro t _
      simpa using hc t
    rw [hz, Nat.le_zero, Finset.card_eq_zero, Finset.filter_eq_empty_iff] at h
    intro r hr
    exact h (Finset.mem_univ r) (by simp [hr])
  have hlineiff : ∀ v w : V, v ≠ 0 → w ≠ 0 →
      (w ∈ Submodule.span K {v} ↔ Submodule.span K {w} = Submodule.span K {v}) := by
    intro v w hv hw
    constructor
    · intro h
      apply Submodule.eq_of_le_of_finrank_eq ((Submodule.span_singleton_le_iff_mem _ _).mpr h)
      rw [finrank_span_singleton hv, finrank_span_singleton hw]
    · intro h
      rw [← h]
      exact Submodule.mem_span_singleton_self w
  have hfib : ∀ L : Submodule K V, (univ.filter fun r => Submodule.span K {c' r} = L).card =
      (univ.filter fun t => Submodule.span K {c t} = L).card := by
    rcases Nat.lt_or_ge ρ 2 with hρ2 | hρ2
    · have hlin : ∀ v ∈ Submodule.span K (Set.range c'), v ≠ 0 →
          Submodule.span K {v} = Submodule.span K (Set.range c') := fun v hv hv0 =>
        Submodule.eq_of_le_of_finrank_eq ((Submodule.span_singleton_le_iff_mem _ _).mpr hv)
          (by rw [finrank_span_singleton hv0]; omega)
      intro L
      by_cases hL : Submodule.span K (Set.range c') = L
      · rw [Finset.filter_true_of_mem fun r _ => (hlin _ (hc'W r) (hc'0 r)).trans hL,
          Finset.filter_true_of_mem fun t _ => (hlin _ (hcW t) (hc t)).trans hL]
      · rw [Finset.filter_false_of_mem fun r _ h => hL ((hlin _ (hc'W r) (hc'0 r)).symm.trans h),
          Finset.filter_false_of_mem fun t _ h => hL ((hlin _ (hcW t) (hc t)).symm.trans h)]
    · have hline : ∀ r, (univ.filter fun t => c' t ∈ Submodule.span K {c' r}).card ≤
          (univ.filter fun t => c t ∈ Submodule.span K {c' r}).card := by
        intro r
        have h := card_filter_mem_span_le_of_permCond c c' hcond {r} (by
          rw [Finset.coe_singleton, Set.image_singleton, finrank_span_singleton (hc'0 r)]
          omega)
        rwa [Finset.coe_singleton, Set.image_singleton] at h
      set 𝓛 : Finset (Submodule K V) := univ.image fun r => Submodule.span K {c' r} with h𝓛
      have hle : ∀ L ∈ 𝓛, (univ.filter fun r => Submodule.span K {c' r} = L).card ≤
          (univ.filter fun t => Submodule.span K {c t} = L).card := by
        intro L hL
        obtain ⟨r, _, rfl⟩ := Finset.mem_image.mp hL
        have e1 : (univ.filter fun t => Submodule.span K {c' t} = Submodule.span K {c' r}) =
            univ.filter fun t => c' t ∈ Submodule.span K {c' r} :=
          Finset.filter_congr fun t _ => (hlineiff _ _ (hc'0 r) (hc'0 t)).symm
        have e2 : (univ.filter fun t => Submodule.span K {c t} = Submodule.span K {c' r}) =
            univ.filter fun t => c t ∈ Submodule.span K {c' r} :=
          Finset.filter_congr fun t _ => (hlineiff _ _ (hc'0 r) (hc t)).symm
        rw [e1, e2]
        exact hline r
      have hsum' : ∑ L ∈ 𝓛, (univ.filter fun r => Submodule.span K {c' r} = L).card = R := by
        rw [h𝓛, ← Finset.card_eq_sum_card_image, Finset.card_univ, Fintype.card_fin]
      have hsum : ∑ L ∈ 𝓛, (univ.filter fun t => Submodule.span K {c t} = L).card =
          (univ.filter fun t => Submodule.span K {c t} ∈ 𝓛).card :=
        Finset.sum_card_fiberwise_eq_card_filter _ _ _
      have hR' : (univ.filter fun t => Submodule.span K {c t} ∈ 𝓛).card ≤ R := by
        have h := Finset.card_filter_le (univ : Finset (Fin R))
          fun t => Submodule.span K {c t} ∈ 𝓛
        rwa [Finset.card_univ, Fintype.card_fin] at h
      have hmono := Finset.sum_le_sum hle
      have hsumeq : ∑ L ∈ 𝓛, (univ.filter fun r => Submodule.span K {c' r} = L).card =
          ∑ L ∈ 𝓛, (univ.filter fun t => Submodule.span K {c t} = L).card := by
        omega
      have heq := (Finset.sum_eq_sum_iff_of_le hle).mp hsumeq
      have hcov : ∀ t, Submodule.span K {c t} ∈ 𝓛 := by
        have h1 : (univ.filter fun t => Submodule.span K {c t} ∈ 𝓛) = univ :=
          Finset.eq_univ_of_card _ (by rw [Fintype.card_fin]; omega)
        intro t
        have ht := Finset.mem_univ t
        rw [← h1] at ht
        exact (Finset.mem_filter.mp ht).2
      intro L
      by_cases hL : L ∈ 𝓛
      · exact heq L hL
      · have hL1 : ∀ r, Submodule.span K {c' r} ≠ L := by
          intro r h
          apply hL
          rw [← h]
          exact Finset.mem_image_of_mem _ (Finset.mem_univ r)
        have hL2 : ∀ t, Submodule.span K {c t} ≠ L := by
          intro t h
          apply hL
          rw [← h]
          exact hcov t
        rw [Finset.filter_false_of_mem fun r _ => hL1 r,
          Finset.filter_false_of_mem fun t _ => hL2 t]
  let e : ∀ L : Submodule K V,
      {r // Submodule.span K {c' r} = L} ≃ {t // Submodule.span K {c t} = L} := fun L =>
    Fintype.equivOfCardEq (by rw [Fintype.card_subtype, Fintype.card_subtype]; exact hfib L)
  have hσ : ∀ r, Submodule.span K {c (Equiv.ofFiberEquiv e r)} = Submodule.span K {c' r} :=
    fun r => Equiv.ofFiberEquiv_map e r
  have hμ : ∀ r, ∃ μ : K, μ ≠ 0 ∧ c' r = μ • c (Equiv.ofFiberEquiv e r) := by
    intro r
    have h1 : c (Equiv.ofFiberEquiv e r) ∈ Submodule.span K {c' r} := by
      rw [← hσ r]
      exact Submodule.mem_span_singleton_self _
    obtain ⟨α, hα⟩ := Submodule.mem_span_singleton.mp h1
    have hα0 : α ≠ 0 := by
      rintro rfl
      exact hc _ (by rw [← hα, zero_smul])
    exact ⟨α⁻¹, inv_ne_zero hα0, by rw [← hα, smul_smul, inv_mul_cancel₀ hα0, one_smul]⟩
  choose μ hμ0 hμe using hμ
  exact ⟨Equiv.ofFiberEquiv e, μ, hμ0, hμe⟩

/-- Kruskal's permutation lemma (Kruskal 1977), over an arbitrary field: specialization of
`permutation_lemma_of_ne_zero` to `KRankGE K c 2`. -/
theorem permutation_lemma (K : Type*) [Field K] [DecidableEq K] {V : Type*} [AddCommGroup V]
    [Module K V] [FiniteDimensional K V] {R : ℕ} (c c' : Fin R → V) (hc : KRankGE K c 2)
    (hcond : ∀ χ : Module.Dual K V, (univ.filter fun r => χ (c' r) ≠ 0).card +
        finrank K (Submodule.span K (Set.range c')) ≤ R + 1 →
      (univ.filter fun r => χ (c r) ≠ 0).card ≤ (univ.filter fun r => χ (c' r) ≠ 0).card) :
    ∃ (σ : Equiv.Perm (Fin R)) (μ : Fin R → K), (∀ r, μ r ≠ 0) ∧ ∀ r, c' r = μ r • c (σ r) :=
  permutation_lemma_of_ne_zero K c c' (hc.ne_zero (by norm_num)) hcond

/-- Boundary counterexample: the no-zero-member hypothesis of `permutation_lemma_of_ne_zero`
cannot be dropped (`c = (0, 1)`, `c' = (1, 1)`). -/
theorem permutation_lemma_zero_member_witness (K : Type*) [Field K] [DecidableEq K] :
    ∃ c c' : Fin 2 → K, (∀ χ : Module.Dual K K, (univ.filter fun r => χ (c' r) ≠ 0).card +
        finrank K (Submodule.span K (Set.range c')) ≤ 2 + 1 →
        (univ.filter fun r => χ (c r) ≠ 0).card ≤ (univ.filter fun r => χ (c' r) ≠ 0).card) ∧
      ¬ ∃ (σ : Equiv.Perm (Fin 2)) (μ : Fin 2 → K), (∀ r, μ r ≠ 0) ∧
        ∀ r, c' r = μ r • c (σ r) := by
  refine ⟨![0, 1], fun _ => 1, fun χ _ => ?_, ?_⟩
  · apply Finset.card_le_card
    intro r hr
    simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hr ⊢
    intro h1
    apply hr
    have h2 : (![0, 1] : Fin 2 → K) r = (![0, 1] : Fin 2 → K) r • (1 : K) := by
      rw [smul_eq_mul, mul_one]
    rw [h2, map_smul, h1, smul_zero]
  · rintro ⟨σ, μ, -, h⟩
    have h1 := h (σ.symm 0)
    simp at h1

/-! ## Section 2: Kruskal's Uniqueness Theorem & Exact Tensor Rank (Arbitrary Field) -/

section Symmetry

variable {K : Type*} [Field K] {VA VB VC : Type*} [AddCommGroup VA] [Module K VA]
  [AddCommGroup VB] [Module K VB] [AddCommGroup VC] [Module K VC] {R : ℕ}
  {a a' : Fin R → VA} {b b' : Fin R → VB} {c c' : Fin R → VC}

/-- `CPEq` is symmetric in the two decompositions. -/
theorem CPEq.symm (h : CPEq K a a' b b' c c') : CPEq K a' a b' b c' c :=
  fun φ ψ χ => (h φ ψ χ).symm

/-- `CPEq` is invariant under cyclic permutation of the three modes. -/
theorem CPEq.rotate (h : CPEq K a a' b b' c c') : CPEq K b b' c c' a a' := by
  intro ψ χ φ
  calc ∑ r, ψ (b r) * χ (c r) * φ (a r) = ∑ r, φ (a r) * ψ (b r) * χ (c r) :=
        Finset.sum_congr rfl fun r _ => by ring
    _ = ∑ r, φ (a' r) * ψ (b' r) * χ (c' r) := h φ ψ χ
    _ = ∑ r, ψ (b' r) * χ (c' r) * φ (a' r) := Finset.sum_congr rfl fun r _ => by ring

/-- `CPEq` is invariant under exchanging the first two modes. -/
theorem CPEq.swap (h : CPEq K a a' b b' c c') : CPEq K b b' a a' c c' := by
  intro ψ φ χ
  calc ∑ r, ψ (b r) * φ (a r) * χ (c r) = ∑ r, φ (a r) * ψ (b r) * χ (c r) :=
        Finset.sum_congr rfl fun r _ => by ring
    _ = ∑ r, φ (a' r) * ψ (b' r) * χ (c' r) := h φ ψ χ
    _ = ∑ r, ψ (b' r) * φ (a' r) * χ (c' r) := Finset.sum_congr rfl fun r _ => by ring

end Symmetry

/-- The range of `sliceMap K a b y` lies in every subspace containing the active `a r`. -/
theorem range_sliceMap_le {K : Type*} [Field K] {VA VB : Type*} [AddCommGroup VA] [Module K VA]
    [AddCommGroup VB] [Module K VB] {R : ℕ} {a : Fin R → VA} {b : Fin R → VB} {y : Fin R → K}
    {M : Submodule K VA} (h : ∀ r, y r ≠ 0 → a r ∈ M) :
    LinearMap.range (sliceMap K a b y) ≤ M := by
  rintro _ ⟨ψ, rfl⟩
  rw [sliceMap_apply]
  refine Submodule.sum_mem _ fun r _ => ?_
  by_cases hr : y r = 0
  · simp [hr]
  · exact Submodule.smul_mem _ _ (h r hr)

/-- A family with Kruskal rank at least `k ≤ R` spans a subspace of dimension at least `k`. -/
theorem KRankGE.le_finrank_span {K : Type*} [Field K] {V : Type*} [AddCommGroup V] [Module K V]
    [FiniteDimensional K V] {R : ℕ} {a : Fin R → V} {k : ℕ} (h : KRankGE K a k) (hk : k ≤ R) :
    k ≤ finrank K (Submodule.span K (Set.range a)) := by
  obtain ⟨s, -, hs⟩ := Finset.exists_subset_card_eq (s := (univ : Finset (Fin R))) (n := k)
    (by rw [card_univ, Fintype.card_fin]; exact hk)
  have hind := h s hs.le
  have h1 : finrank K (Submodule.span K (a '' (s : Set (Fin R)))) = k := by
    have h2 := finrank_span_eq_card (R := K) hind
    rw [← Set.image_eq_range] at h2
    rw [h2, ← hs]
    simp
  rw [← h1]
  exact Submodule.finrank_mono (Submodule.span_mono (Set.image_subset_range _ _))

/-- Under `R + 1 ≤ kA + kB` (`1 ≤ kA, kB`), `CPEq` implies `span (range c) ≤ span (range c')`. -/
theorem span_range_le_of_cpEq (K : Type*) [Field K] {VA VB VC : Type*}
    [AddCommGroup VA] [Module K VA] [FiniteDimensional K VA]
    [AddCommGroup VB] [Module K VB] [FiniteDimensional K VB]
    [AddCommGroup VC] [Module K VC] [FiniteDimensional K VC]
    {R : ℕ} {a a' : Fin R → VA} {b b' : Fin R → VB} {c c' : Fin R → VC} {kA kB : ℕ}
    (hA : KRankGE K a kA) (hB : KRankGE K b kB) (hA1 : 1 ≤ kA) (hB1 : 1 ≤ kB)
    (hk : R + 1 ≤ kA + kB) (hT : CPEq K a a' b b' c c') :
    Submodule.span K (Set.range c) ≤ Submodule.span K (Set.range c') := by
  rw [Submodule.span_le]
  rintro _ ⟨r, rfl⟩
  by_contra hr
  obtain ⟨χ, hχr, hχ0⟩ := Submodule.exists_dual_map_eq_bot_of_notMem hr inferInstance
  have hχ : ∀ t, χ (c' t) = 0 := fun t => by
    have hmem : χ (c' t) ∈ (Submodule.span K (Set.range c')).map χ :=
      Submodule.mem_map_of_mem (Submodule.subset_span ⟨t, rfl⟩)
    rw [hχ0] at hmem
    exact (Submodule.mem_bot K).mp hmem
  have hz := cp_coeff_eq_zero_of_krank K hA hB hA1 hB1 hk (fun t => χ (c t)) (by
    intro φ ψ
    have h1 := hT φ ψ χ
    simp only [hχ, mul_zero, Finset.sum_const_zero] at h1
    rw [← h1]
    exact Finset.sum_congr rfl fun t _ => by ring)
  exact hχr (congrFun hz r)

/-- Under Kruskal's condition the counting hypothesis of `permutation_lemma` holds for `(c, c')`. -/
theorem permutation_condition_of_kruskal (K : Type*) [Field K] [DecidableEq K] {VA VB VC : Type*}
    [AddCommGroup VA] [Module K VA] [FiniteDimensional K VA]
    [AddCommGroup VB] [Module K VB] [FiniteDimensional K VB]
    [AddCommGroup VC] [Module K VC] [FiniteDimensional K VC]
    {R : ℕ} {a a' : Fin R → VA} {b b' : Fin R → VB} {c c' : Fin R → VC} {kA kB kC : ℕ}
    (hA : KRankGE K a kA) (hB : KRankGE K b kB) (hC : KRankGE K c kC)
    (hkA : kA ≤ R) (hkB : kB ≤ R) (hkC : kC ≤ R) (hK : 2 * R + 2 ≤ kA + kB + kC)
    (hT : CPEq K a a' b b' c c') :
    ∀ χ : Module.Dual K VC, (univ.filter fun r => χ (c' r) ≠ 0).card +
        finrank K (Submodule.span K (Set.range c')) ≤ R + 1 →
      (univ.filter fun r => χ (c r) ≠ 0).card ≤ (univ.filter fun r => χ (c' r) ≠ 0).card := by
  intro χ hχ
  have h1 := finrank_range_sliceMap_le K a' b' (fun r => χ (c' r))
  have h2 := min_add_min_le_finrank_range_sliceMap K hA hB (fun r => χ (c r))
  rw [sliceMap_eq_of_cpEq K hT χ] at h2
  have h3 : kC ≤ finrank K (Submodule.span K (Set.range c')) :=
    (hC.le_finrank_span hkC).trans (Submodule.finrank_mono
      (span_range_le_of_cpEq K hA hB (by omega) (by omega) (by omega) hT))
  have h4 : (univ.filter fun r => χ (c r) ≠ 0).card ≤ R := by
    simpa using Finset.card_filter_le (univ : Finset (Fin R)) (fun r => χ (c r) ≠ 0)
  omega

/-- One mode of Kruskal's theorem: under Kruskal's condition, `c'` is `c` permuted and rescaled by
nonzero scalars. -/
theorem kruskal_mode_perm (K : Type*) [Field K] {VA VB VC : Type*}
    [AddCommGroup VA] [Module K VA] [FiniteDimensional K VA]
    [AddCommGroup VB] [Module K VB] [FiniteDimensional K VB]
    [AddCommGroup VC] [Module K VC] [FiniteDimensional K VC]
    {R : ℕ} {a a' : Fin R → VA} {b b' : Fin R → VB} {c c' : Fin R → VC} {kA kB kC : ℕ}
    (hA : KRankGE K a kA) (hB : KRankGE K b kB) (hC : KRankGE K c kC)
    (hkA : kA ≤ R) (hkB : kB ≤ R) (hkC : kC ≤ R) (hK : 2 * R + 2 ≤ kA + kB + kC)
    (hT : CPEq K a a' b b' c c') :
    ∃ (σ : Equiv.Perm (Fin R)) (γ : Fin R → K), (∀ r, γ r ≠ 0) ∧ ∀ r, c' r = γ r • c (σ r) := by
  classical
  exact permutation_lemma K c c' (hC.mono (by omega))
    (permutation_condition_of_kruskal K hA hB hC hkA hkB hkC hK hT)

/-- The same permutation in two modes under Kruskal's condition. -/
theorem kruskal_same_perm (K : Type*) [Field K] {VA VB VC : Type*}
    [AddCommGroup VA] [Module K VA] [FiniteDimensional K VA]
    [AddCommGroup VB] [Module K VB] [FiniteDimensional K VB]
    [AddCommGroup VC] [Module K VC] [FiniteDimensional K VC]
    {R : ℕ} {a a' : Fin R → VA} {b b' : Fin R → VB} {c c' : Fin R → VC} {kA kB kC : ℕ}
    (hA : KRankGE K a kA) (hB : KRankGE K b kB) (hC : KRankGE K c kC)
    (hkA : kA ≤ R) (hkB : kB ≤ R) (hkC : kC ≤ R) (hK : 2 * R + 2 ≤ kA + kB + kC)
    (hT : CPEq K a a' b b' c c') {σA σC : Equiv.Perm (Fin R)} {α γ : Fin R → K}
    (ha' : ∀ r, a' r = α r • a (σA r)) (hc' : ∀ r, c' r = γ r • c (σC r)) : σA = σC := by
  classical
  by_contra hne
  obtain ⟨r₀, hr₀⟩ : ∃ r, σA r ≠ σC r := by
    by_contra h
    push Not at h
    exact hne (Equiv.ext h)
  set s := σC r₀ with hs
  set s' := σA r₀ with hs'
  obtain ⟨S, hS1, hS2, hScard⟩ := Finset.exists_subsuperset_card_eq
    (s := {s'}) (t := univ.erase s) (n := kC - 1)
    (by simpa using hr₀)
    (by rw [card_singleton]; omega)
    (by rw [card_erase_of_mem (mem_univ s), card_univ, Fintype.card_fin]; omega)
  have hsS : s ∉ S := fun h => by simpa using hS2 h
  have hs'S : s' ∈ S := hS1 (mem_singleton_self s')
  have hind : LinearIndepOn K c (insert s (S : Set (Fin R))) := by
    have h := hC (insert s S) (by rw [card_insert_of_notMem hsS]; omega)
    rwa [coe_insert] at h
  have hnot : c s ∉ Submodule.span K (c '' (S : Set (Fin R))) :=
    ((linearIndepOn_insert (by simpa using hsS)).mp hind).2
  obtain ⟨χ, hχs, hχS⟩ := Submodule.exists_dual_map_eq_bot_of_notMem hnot inferInstance
  have hχS' : ∀ t ∈ S, χ (c t) = 0 := by
    intro t ht
    have hmem : χ (c t) ∈ (Submodule.span K (c '' (S : Set (Fin R)))).map χ :=
      Submodule.mem_map_of_mem (Submodule.subset_span ⟨t, ht, rfl⟩)
    rw [hχS] at hmem
    exact (Submodule.mem_bot K).mp hmem
  set U := univ.filter fun t => χ (c t) ≠ 0 with hU
  have hsU : s ∈ U := by simp [U, hχs]
  have hs'U : s' ∉ U := by simp [U, hχS' s' hs'S]
  have hUS : U ⊆ univ \ S := by
    intro t ht
    simp only [mem_sdiff, mem_univ, true_and]
    intro htS
    simp [U, hχS' t htS] at ht
  have hUcard : U.card + (kC - 1) ≤ R := by
    have h := card_le_card hUS
    rw [card_sdiff_of_subset (subset_univ S), card_univ, Fintype.card_fin, hScard] at h
    omega
  set π : Equiv.Perm (Fin R) := σC.symm.trans σA with hπ
  have hπs : π s = s' := by simp [π, s, s']
  set M : Submodule K VA :=
    Submodule.span K ((((U.image π).image a : Finset VA)) : Set VA) with hM
  have hrange' : LinearMap.range (sliceMap K a' b' (fun r => χ (c' r))) ≤ M := by
    apply range_sliceMap_le
    intro r hr
    have hr' : χ (c (σC r)) ≠ 0 := by
      intro h0
      apply hr
      rw [hc' r, map_smul, h0, smul_zero]
    rw [ha' r]
    refine Submodule.smul_mem _ _ (Submodule.subset_span (Finset.mem_coe.mpr
      (Finset.mem_image_of_mem a (Finset.mem_image.mpr ⟨σC r, by simp [U, hr'], by simp [π]⟩))))
  have hrange : LinearMap.range (sliceMap K a b (fun r => χ (c r))) ≤
      Submodule.span K (a '' (U : Set (Fin R))) := by
    apply range_sliceMap_le
    intro r hr
    exact Submodule.subset_span ⟨r, by simp [U, hr], rfl⟩
  have hge := min_add_min_le_finrank_range_sliceMap K hA hB (fun r => χ (c r))
  rw [← hU] at hge
  have hMle : finrank K M ≤ U.card :=
    (finrank_span_finset_le_card _).trans (card_image_le.trans card_image_le)
  have heq : LinearMap.range (sliceMap K a b (fun r => χ (c r))) = M := by
    rw [sliceMap_eq_of_cpEq K hT χ] at hge ⊢
    apply Submodule.eq_of_le_of_finrank_le hrange'
    omega
  have has' : a s' ∈ Submodule.span K (a '' (U : Set (Fin R))) := by
    apply hrange
    rw [heq]
    exact Submodule.subset_span (Finset.mem_coe.mpr
      (Finset.mem_image_of_mem a (Finset.mem_image.mpr ⟨s, hsU, hπs⟩)))
  have hind' : LinearIndepOn K a (insert s' (U : Set (Fin R))) := by
    have h := hA (insert s' U) (by rw [card_insert_of_notMem hs'U]; omega)
    rwa [coe_insert] at h
  exact ((linearIndepOn_insert (by simpa using hs'U)).mp hind').2 has'

/-- **Kruskal's Uniqueness Theorem (Kruskal 1977), over an arbitrary field:**
if `a`, `b`, `c` have Kruskal ranks at least `kA`, `kB`, `kC` (each at most `R`) with
`2 * R + 2 ≤ kA + kB + kC`, then every equal `R`-term decomposition `(a', b', c')` is a common
permutation `σ` of `(a, b, c)` with rescaled factors `α r * β r * γ r = 1`. -/
theorem kruskal_uniqueness (K : Type*) [Field K] {VA VB VC : Type*}
    [AddCommGroup VA] [Module K VA] [FiniteDimensional K VA]
    [AddCommGroup VB] [Module K VB] [FiniteDimensional K VB]
    [AddCommGroup VC] [Module K VC] [FiniteDimensional K VC]
    {R : ℕ} {a a' : Fin R → VA} {b b' : Fin R → VB} {c c' : Fin R → VC} {kA kB kC : ℕ}
    (hA : KRankGE K a kA) (hB : KRankGE K b kB) (hC : KRankGE K c kC)
    (hkA : kA ≤ R) (hkB : kB ≤ R) (hkC : kC ≤ R) (hK : 2 * R + 2 ≤ kA + kB + kC)
    (hT : CPEq K a a' b b' c c') :
    ∃ (σ : Equiv.Perm (Fin R)) (α β γ : Fin R → K),
      (∀ r, α r * β r * γ r = 1) ∧ (∀ r, a' r = α r • a (σ r)) ∧
      (∀ r, b' r = β r • b (σ r)) ∧ (∀ r, c' r = γ r • c (σ r)) := by
  obtain ⟨σC, γ, -, hγ⟩ := kruskal_mode_perm K hA hB hC hkA hkB hkC hK hT
  obtain ⟨σA, α, -, hα⟩ := kruskal_mode_perm K hB hC hA hkB hkC hkA (by omega) hT.rotate
  obtain ⟨σB, β, -, hβ⟩ :=
    kruskal_mode_perm K hC hA hB hkC hkA hkB (by omega) hT.rotate.rotate
  have hAC : σA = σC := kruskal_same_perm K hA hB hC hkA hkB hkC hK hT hα hγ
  have hBC : σB = σC := kruskal_same_perm K hB hA hC hkB hkA hkC (by omega) hT.swap hβ hγ
  rw [hAC] at hα
  rw [hBC] at hβ
  refine ⟨σC, α, β, γ, fun r => ?_, hα, hβ, hγ⟩
  have hc0 : c (σC r) ≠ 0 := hC.ne_zero (by omega) (σC r)
  obtain ⟨χ, hχ⟩ : ∃ χ : Module.Dual K VC, χ (c (σC r)) ≠ 0 := by
    by_contra h
    push Not at h
    exact hc0 ((Module.forall_dual_apply_eq_zero_iff K _).mp h)
  set G : Fin R → K := fun t => α (σC.symm t) * β (σC.symm t) * γ (σC.symm t) with hG
  have hz := cp_coeff_eq_zero_of_krank K hA hB (by omega) (by omega) (by omega)
    (fun t => (1 - G t) * χ (c t)) (by
      intro φ ψ
      have h1 := hT φ ψ χ
      have h2 : ∑ r, φ (a' r) * ψ (b' r) * χ (c' r) =
          ∑ t, G t * (φ (a t) * ψ (b t) * χ (c t)) := by
        calc ∑ r, φ (a' r) * ψ (b' r) * χ (c' r)
            = ∑ r, G (σC r) * (φ (a (σC r)) * ψ (b (σC r)) * χ (c (σC r))) :=
              Finset.sum_congr rfl fun r _ => by
                simp only [hα, hβ, hγ, map_smul, smul_eq_mul, G, Equiv.symm_apply_apply]
                ring
          _ = ∑ t, G t * (φ (a t) * ψ (b t) * χ (c t)) :=
              Equiv.sum_comp σC (fun t => G t * (φ (a t) * ψ (b t) * χ (c t)))
      calc ∑ t, (1 - G t) * χ (c t) * φ (a t) * ψ (b t)
          = ∑ t, φ (a t) * ψ (b t) * χ (c t) - ∑ t, G t * (φ (a t) * ψ (b t) * χ (c t)) := by
            rw [← Finset.sum_sub_distrib]
            exact Finset.sum_congr rfl fun t _ => by ring
        _ = 0 := by rw [← h2, ← h1, sub_self])
  have h3 := congrFun hz (σC r)
  simp only [Pi.zero_apply, mul_eq_zero, hχ, or_false, G, Equiv.symm_apply_apply,
    sub_eq_zero] at h3
  exact h3.symm

/-- Under `KRankGE K a 2`, the permutation and nonzero scalars in `r ↦ α r • a (σ r)` are unique. -/
theorem perm_smul_unique_of_krankGE_two {K : Type*} [Field K] {V : Type*} [AddCommGroup V]
    [Module K V] {R : ℕ} {a : Fin R → V} (ha : KRankGE K a 2) {σ σ' : Equiv.Perm (Fin R)}
    {α α' : Fin R → K} (hα : ∀ r, α r ≠ 0) (h : ∀ r, α r • a (σ r) = α' r • a (σ' r)) :
    σ = σ' ∧ α = α' := by
  obtain ⟨h0, h2⟩ := krankGE_two_iff.mp ha
  have hσ : ∀ r, σ r = σ' r := by
    intro r
    by_contra hne
    apply h2 (σ' r) (σ r) (Ne.symm hne) ((α r)⁻¹ * α' r)
    rw [mul_smul, ← h r, smul_smul, inv_mul_cancel₀ (hα r), one_smul]
  refine ⟨Equiv.ext hσ, funext fun r => ?_⟩
  have h3 := h r
  rw [hσ r, ← sub_eq_zero, ← sub_smul, smul_eq_zero] at h3
  exact sub_eq_zero.mp (h3.resolve_right (h0 _))

/-- Uniqueness of the permutation and scaling factors in `kruskal_uniqueness`. -/
theorem essentially_equal_data_unique {K : Type*} [Field K] {VA VB VC : Type*}
    [AddCommGroup VA] [Module K VA] [AddCommGroup VB] [Module K VB] [AddCommGroup VC]
    [Module K VC] {R : ℕ} {a a' : Fin R → VA} {b b' : Fin R → VB} {c c' : Fin R → VC}
    (hA : KRankGE K a 2) (hB : ∀ r, b r ≠ 0) (hC : ∀ r, c r ≠ 0)
    {σ σ' : Equiv.Perm (Fin R)} {α β γ α' β' γ' : Fin R → K}
    (h : ∀ r, α r * β r * γ r = 1) (ha : ∀ r, a' r = α r • a (σ r))
    (hb : ∀ r, b' r = β r • b (σ r)) (hc : ∀ r, c' r = γ r • c (σ r))
    (ha' : ∀ r, a' r = α' r • a (σ' r)) (hb' : ∀ r, b' r = β' r • b (σ' r))
    (hc' : ∀ r, c' r = γ' r • c (σ' r)) :
    σ = σ' ∧ α = α' ∧ β = β' ∧ γ = γ' := by
  have hα : ∀ r, α r ≠ 0 := fun r h0 => by simpa [h0] using h r
  obtain ⟨rfl, rfl⟩ :=
    perm_smul_unique_of_krankGE_two hA hα fun r => (ha r).symm.trans (ha' r)
  refine ⟨rfl, rfl, funext fun r => ?_, funext fun r => ?_⟩
  · have h3 := (hb r).symm.trans (hb' r)
    rw [← sub_eq_zero, ← sub_smul, smul_eq_zero] at h3
    exact sub_eq_zero.mp (h3.resolve_right (hB _))
  · have h3 := (hc r).symm.trans (hc' r)
    rw [← sub_eq_zero, ← sub_smul, smul_eq_zero] at h3
    exact sub_eq_zero.mp (h3.resolve_right (hC _))

/-- Kruskal's theorem with a unique permutation (`∃! σ`). -/
theorem kruskal_uniqueness_existsUnique (K : Type*) [Field K] {VA VB VC : Type*}
    [AddCommGroup VA] [Module K VA] [FiniteDimensional K VA]
    [AddCommGroup VB] [Module K VB] [FiniteDimensional K VB]
    [AddCommGroup VC] [Module K VC] [FiniteDimensional K VC]
    {R : ℕ} {a a' : Fin R → VA} {b b' : Fin R → VB} {c c' : Fin R → VC} {kA kB kC : ℕ}
    (hA : KRankGE K a kA) (hB : KRankGE K b kB) (hC : KRankGE K c kC)
    (hkA : kA ≤ R) (hkB : kB ≤ R) (hkC : kC ≤ R) (hK : 2 * R + 2 ≤ kA + kB + kC)
    (hT : CPEq K a a' b b' c c') :
    ∃! σ : Equiv.Perm (Fin R), ∃ α β γ : Fin R → K,
      (∀ r, α r * β r * γ r = 1) ∧ (∀ r, a' r = α r • a (σ r)) ∧
      (∀ r, b' r = β r • b (σ r)) ∧ (∀ r, c' r = γ r • c (σ r)) := by
  obtain ⟨σ, α, β, γ, h, ha, hb, hc⟩ := kruskal_uniqueness K hA hB hC hkA hkB hkC hK hT
  refine ⟨σ, ⟨α, β, γ, h, ha, hb, hc⟩, ?_⟩
  rintro σ' ⟨α', β', γ', -, ha', hb', hc'⟩
  exact (essentially_equal_data_unique (hA.mono (by omega)) (hB.ne_zero (by omega))
    (hC.ne_zero (by omega)) h ha hb hc ha' hb' hc').1.symm

/-- Under Kruskal's condition every decomposition of the same tensor has at least `R` terms. -/
theorem kruskal_le_of_decomposition (K : Type*) [Field K] {VA VB VC : Type*}
    [AddCommGroup VA] [Module K VA] [FiniteDimensional K VA]
    [AddCommGroup VB] [Module K VB] [FiniteDimensional K VB]
    [AddCommGroup VC] [Module K VC] [FiniteDimensional K VC]
    {R : ℕ} {a : Fin R → VA} {b : Fin R → VB} {c : Fin R → VC} {kA kB kC : ℕ}
    (hA : KRankGE K a kA) (hB : KRankGE K b kB) (hC : KRankGE K c kC)
    (hkA : kA ≤ R) (hkB : kB ≤ R) (hkC : kC ≤ R) (hK : 2 * R + 2 ≤ kA + kB + kC)
    {q : ℕ} (a'' : Fin q → VA) (b'' : Fin q → VB) (c'' : Fin q → VC)
    (h : ∀ (φ : Module.Dual K VA) (ψ : Module.Dual K VB) (χ : Module.Dual K VC),
      ∑ r, φ (a r) * ψ (b r) * χ (c r) = ∑ j, φ (a'' j) * ψ (b'' j) * χ (c'' j)) :
    R ≤ q := by
  by_contra hq
  push Not at hq
  set e : Fin q → Fin R := Fin.castLE hq.le with he_def
  have he : Function.Injective e := Fin.castLE_injective hq.le
  set a' : Fin R → VA := Function.extend e a'' 0 with ha'_def
  set b' : Fin R → VB := Function.extend e b'' 0 with hb'_def
  set c' : Fin R → VC := Function.extend e c'' 0 with hc'_def
  have hT : CPEq K a a' b b' c c' := by
    intro φ ψ χ
    rw [h φ ψ χ]
    refine Fintype.sum_of_injective e he _ _ (fun r hr => ?_) (fun j => ?_)
    · simp [a', Function.extend_apply' _ _ _ hr]
    · simp [a', b', c', he.extend_apply]
  obtain ⟨σ, α, β, γ, hαβγ, hα, -, -⟩ := kruskal_uniqueness K hA hB hC hkA hkB hkC hK hT
  have hr : ¬ ∃ j, e j = ⟨q, hq⟩ := by
    rintro ⟨j, hj⟩
    have h1 := congrArg Fin.val hj
    simp [e] at h1
    omega
  have h0 : a' ⟨q, hq⟩ = 0 := by simp [a', Function.extend_apply' _ _ _ hr]
  rw [hα] at h0
  have hα0 : α ⟨q, hq⟩ ≠ 0 := fun h1 => by simpa [h1] using hαβγ ⟨q, hq⟩
  exact hA.ne_zero (by omega) _ ((smul_eq_zero.mp h0).resolve_left hα0)

/-- Under Kruskal's condition, `R` is the least decomposition length. -/
theorem kruskal_isLeast_decomposition_length (K : Type*) [Field K] {VA VB VC : Type*}
    [AddCommGroup VA] [Module K VA] [FiniteDimensional K VA]
    [AddCommGroup VB] [Module K VB] [FiniteDimensional K VB]
    [AddCommGroup VC] [Module K VC] [FiniteDimensional K VC]
    {R : ℕ} {a : Fin R → VA} {b : Fin R → VB} {c : Fin R → VC} {kA kB kC : ℕ}
    (hA : KRankGE K a kA) (hB : KRankGE K b kB) (hC : KRankGE K c kC)
    (hkA : kA ≤ R) (hkB : kB ≤ R) (hkC : kC ≤ R) (hK : 2 * R + 2 ≤ kA + kB + kC) :
    IsLeast {q : ℕ | ∃ (a'' : Fin q → VA) (b'' : Fin q → VB) (c'' : Fin q → VC),
      ∀ (φ : Module.Dual K VA) (ψ : Module.Dual K VB) (χ : Module.Dual K VC),
        ∑ r, φ (a r) * ψ (b r) * χ (c r) = ∑ j, φ (a'' j) * ψ (b'' j) * χ (c'' j)} R :=
  ⟨⟨a, b, c, fun _ _ _ => rfl⟩, fun _ ⟨a'', b'', c'', h⟩ =>
    kruskal_le_of_decomposition K hA hB hC hkA hkB hkC hK a'' b'' c'' h⟩

section TensorProductBridge

open scoped TensorProduct

/-- In finite dimension, a tensor in `M ⊗[K] N` vanishes if every product functional vanishes on it. -/
theorem tensor_eq_zero_of_forall_dualDistrib {K : Type*} [Field K] {M N : Type*}
    [AddCommGroup M] [Module K M] [FiniteDimensional K M] [AddCommGroup N] [Module K N]
    [FiniteDimensional K N] (t : M ⊗[K] N)
    (h : ∀ (φ : Module.Dual K M) (ψ : Module.Dual K N),
      TensorProduct.dualDistrib K M N (φ ⊗ₜ ψ) t = 0) :
    t = 0 := by
  rw [← Module.forall_dual_apply_eq_zero_iff K t]
  intro f
  obtain ⟨w, rfl⟩ := (TensorProduct.dualDistribEquiv K M N).surjective f
  change TensorProduct.dualDistrib K M N w t = 0
  induction w using TensorProduct.induction_on with
  | zero => simp
  | tmul φ ψ => exact h φ ψ
  | add x y hx hy => rw [map_add, LinearMap.add_apply, hx, hy, add_zero]

/-- Equality of two sums of pure tensors in `(VA ⊗[K] VB) ⊗[K] VC` is equivalent to agreement on
every triple of linear functionals. -/
theorem sum_tmul_eq_sum_tmul_iff {K : Type*} [Field K] {VA VB VC : Type*}
    [AddCommGroup VA] [Module K VA] [FiniteDimensional K VA]
    [AddCommGroup VB] [Module K VB] [FiniteDimensional K VB]
    [AddCommGroup VC] [Module K VC] [FiniteDimensional K VC]
    {ι κ : Type*} [Fintype ι] [Fintype κ] (a : ι → VA) (b : ι → VB) (c : ι → VC)
    (a' : κ → VA) (b' : κ → VB) (c' : κ → VC) :
    ∑ i, (a i ⊗ₜ[K] b i) ⊗ₜ[K] c i = ∑ j, (a' j ⊗ₜ[K] b' j) ⊗ₜ[K] c' j ↔
      ∀ (φ : Module.Dual K VA) (ψ : Module.Dual K VB) (χ : Module.Dual K VC),
        ∑ i, φ (a i) * ψ (b i) * χ (c i) = ∑ j, φ (a' j) * ψ (b' j) * χ (c' j) := by
  constructor
  · intro h φ ψ χ
    have h1 := congrArg (TensorProduct.dualDistrib K (VA ⊗[K] VB) VC
      (TensorProduct.dualDistrib K VA VB (φ ⊗ₜ ψ) ⊗ₜ χ)) h
    simpa only [map_sum, TensorProduct.dualDistrib_apply] using h1
  · intro h
    rw [← sub_eq_zero]
    apply tensor_eq_zero_of_forall_dualDistrib
    intro Φ χ
    obtain ⟨w, rfl⟩ := (TensorProduct.dualDistribEquiv K VA VB).surjective Φ
    change TensorProduct.dualDistrib K (VA ⊗[K] VB) VC
      (TensorProduct.dualDistrib K VA VB w ⊗ₜ χ) _ = 0
    induction w using TensorProduct.induction_on with
    | zero => simp
    | tmul φ ψ =>
      rw [map_sub, sub_eq_zero]
      simpa only [map_sum, TensorProduct.dualDistrib_apply] using h φ ψ χ
    | add x y hx hy =>
      rw [map_add, TensorProduct.add_tmul, map_add, LinearMap.add_apply, hx, hy, add_zero]

/-- `CPEq` is equivalent to equality of the pure-tensor sums in `(VA ⊗[K] VB) ⊗[K] VC`. -/
theorem cpEq_iff_sum_tmul_eq {K : Type*} [Field K] {VA VB VC : Type*}
    [AddCommGroup VA] [Module K VA] [FiniteDimensional K VA]
    [AddCommGroup VB] [Module K VB] [FiniteDimensional K VB]
    [AddCommGroup VC] [Module K VC] [FiniteDimensional K VC]
    {R : ℕ} {a a' : Fin R → VA} {b b' : Fin R → VB} {c c' : Fin R → VC} :
    CPEq K a a' b b' c c' ↔
      ∑ r, (a r ⊗ₜ[K] b r) ⊗ₜ[K] c r = ∑ r, (a' r ⊗ₜ[K] b' r) ⊗ₜ[K] c' r :=
  (sum_tmul_eq_sum_tmul_iff a b c a' b' c').symm

/-- Kruskal's uniqueness theorem stated directly in `(VA ⊗[K] VB) ⊗[K] VC`. -/
theorem kruskal_uniqueness_tmul (K : Type*) [Field K] {VA VB VC : Type*}
    [AddCommGroup VA] [Module K VA] [FiniteDimensional K VA]
    [AddCommGroup VB] [Module K VB] [FiniteDimensional K VB]
    [AddCommGroup VC] [Module K VC] [FiniteDimensional K VC]
    {R : ℕ} {a a' : Fin R → VA} {b b' : Fin R → VB} {c c' : Fin R → VC} {kA kB kC : ℕ}
    (hA : KRankGE K a kA) (hB : KRankGE K b kB) (hC : KRankGE K c kC)
    (hkA : kA ≤ R) (hkB : kB ≤ R) (hkC : kC ≤ R) (hK : 2 * R + 2 ≤ kA + kB + kC)
    (hT : ∑ r, (a r ⊗ₜ[K] b r) ⊗ₜ[K] c r = ∑ r, (a' r ⊗ₜ[K] b' r) ⊗ₜ[K] c' r) :
    ∃ (σ : Equiv.Perm (Fin R)) (α β γ : Fin R → K),
      (∀ r, α r * β r * γ r = 1) ∧ (∀ r, a' r = α r • a (σ r)) ∧
      (∀ r, b' r = β r • b (σ r)) ∧ (∀ r, c' r = γ r • c (σ r)) :=
  kruskal_uniqueness K hA hB hC hkA hkB hkC hK (cpEq_iff_sum_tmul_eq.mpr hT)

/-- Tensor rank under Kruskal's condition: `∑ r, (a r ⊗ₜ b r) ⊗ₜ c r` has exact tensor rank `R`. -/
theorem kruskal_isLeast_tensorRank (K : Type*) [Field K] {VA VB VC : Type*}
    [AddCommGroup VA] [Module K VA] [FiniteDimensional K VA]
    [AddCommGroup VB] [Module K VB] [FiniteDimensional K VB]
    [AddCommGroup VC] [Module K VC] [FiniteDimensional K VC]
    {R : ℕ} {a : Fin R → VA} {b : Fin R → VB} {c : Fin R → VC} {kA kB kC : ℕ}
    (hA : KRankGE K a kA) (hB : KRankGE K b kB) (hC : KRankGE K c kC)
    (hkA : kA ≤ R) (hkB : kB ≤ R) (hkC : kC ≤ R) (hK : 2 * R + 2 ≤ kA + kB + kC) :
    IsLeast {q : ℕ | ∃ (a'' : Fin q → VA) (b'' : Fin q → VB) (c'' : Fin q → VC),
      ∑ j, (a'' j ⊗ₜ[K] b'' j) ⊗ₜ[K] c'' j = ∑ r, (a r ⊗ₜ[K] b r) ⊗ₜ[K] c r} R :=
  ⟨⟨a, b, c, rfl⟩, fun _ ⟨a'', b'', c'', h⟩ =>
    kruskal_le_of_decomposition K hA hB hC hkA hkB hkC hK a'' b'' c''
      ((sum_tmul_eq_sum_tmul_iff a b c a'' b'' c'').mp h.symm)⟩

end TensorProductBridge

section Diagonal

open scoped TensorProduct

/-- The standard basis `r ↦ Pi.single r 1` of `Fin R → K` has Kruskal rank at least `R`. -/
theorem krankGE_single (K : Type*) [Field K] (R : ℕ) :
    KRankGE K (fun r : Fin R => (Pi.single r 1 : Fin R → K)) R := by
  have h : LinearIndependent K (fun r : Fin R => (Pi.single r 1 : Fin R → K)) := by
    convert (Pi.basisFun K (Fin R)).linearIndependent using 1
    funext r
    simp
  exact KRankGE.of_linearIndependent h R

/-- Non-vacuity witness for every field and every `R ≥ 2`: the diagonal tensor
`∑ r, e r ⊗ e r ⊗ e r` has essentially unique `R`-term decompositions. -/
theorem kruskal_uniqueness_diagonal (K : Type*) [Field K] {R : ℕ} (hR : 2 ≤ R)
    {a' b' c' : Fin R → Fin R → K}
    (hT : CPEq K (fun r => Pi.single r 1) a' (fun r => Pi.single r 1) b'
      (fun r => Pi.single r 1) c') :
    ∃ (σ : Equiv.Perm (Fin R)) (α β γ : Fin R → K),
      (∀ r, α r * β r * γ r = 1) ∧ (∀ r, a' r = α r • Pi.single (σ r) 1) ∧
      (∀ r, b' r = β r • Pi.single (σ r) 1) ∧ (∀ r, c' r = γ r • Pi.single (σ r) 1) :=
  kruskal_uniqueness K (krankGE_single K R) (krankGE_single K R) (krankGE_single K R)
    le_rfl le_rfl le_rfl (by omega) hT

/-- Over every field, the diagonal tensor `∑ r, (e r ⊗ₜ e r) ⊗ₜ e r` (`R ≥ 2`) has exact tensor
rank `R`. -/
theorem diagonal_isLeast_tensorRank (K : Type*) [Field K] {R : ℕ} (hR : 2 ≤ R) :
    IsLeast {q : ℕ | ∃ (a'' b'' c'' : Fin q → Fin R → K),
      ∑ j, (a'' j ⊗ₜ[K] b'' j) ⊗ₜ[K] c'' j =
        ∑ r : Fin R, ((Pi.single r 1 : Fin R → K) ⊗ₜ[K] (Pi.single r 1 : Fin R → K)) ⊗ₜ[K]
          (Pi.single r 1 : Fin R → K)} R :=
  kruskal_isLeast_tensorRank K (krankGE_single K R) (krankGE_single K R) (krankGE_single K R)
    le_rfl le_rfl le_rfl (by omega)

end Diagonal

/-! ## Section 3: Inlined 3-Tensor, Khatri–Rao & Gated-MLP Definitions for Corollaries -/

section StandaloneHelpers

open scoped BigOperators Matrix
open Filter Topology

noncomputable section

/-- 3-mode real tensor of shape `(d₁, d₂, d₃)`. -/
abbrev Tensor3 (d₁ d₂ d₃ : ℕ) := Fin d₁ → Fin d₂ → Fin d₃ → ℝ

/-- Rank-`r` shared-label 3-mode unit diagonal tensor. -/
def diagTensor3 (r : ℕ) : Tensor3 r r r :=
  fun i j k => if i = j ∧ j = k then 1 else 0

/-- Local linear 3-mode action `((A ⊗ B ⊗ C) T)_{a,b,c}`. -/
def applyLocal3 {d₁ d₂ d₃ m₁ m₂ m₃ : ℕ}
    (A : Matrix (Fin m₁) (Fin d₁) ℝ) (B : Matrix (Fin m₂) (Fin d₂) ℝ)
    (C : Matrix (Fin m₃) (Fin d₃) ℝ) (T : Tensor3 d₁ d₂ d₃) : Tensor3 m₁ m₂ m₃ :=
  fun a b c => ∑ i : Fin d₁, ∑ j : Fin d₂, ∑ k : Fin d₃,
    A a i * B b j * C c k * T i j k

/-- Concrete Strassen local restriction preorder `X ≤ Y` on 3-tensors. -/
def LocalRestrict3 {d₁ d₂ d₃ m₁ m₂ m₃ : ℕ}
    (X : Tensor3 m₁ m₂ m₃) (Y : Tensor3 d₁ d₂ d₃) : Prop :=
  ∃ (A : Matrix (Fin m₁) (Fin d₁) ℝ) (B : Matrix (Fin m₂) (Fin d₂) ℝ)
    (C : Matrix (Fin m₃) (Fin d₃) ℝ), X = applyLocal3 A B C Y

/-- Evaluating `applyLocal3 A B C` on `diagTensor3 r` collapses to the CP sum. -/
theorem applyLocal3_diagTensor3 {m₁ m₂ m₃ r : ℕ}
    (A : Matrix (Fin m₁) (Fin r) ℝ) (B : Matrix (Fin m₂) (Fin r) ℝ)
    (C : Matrix (Fin m₃) (Fin r) ℝ) (a : Fin m₁) (b : Fin m₂) (c : Fin m₃) :
    applyLocal3 A B C (diagTensor3 r) a b c = ∑ i : Fin r, A a i * B b i * C c i := by
  unfold applyLocal3 diagTensor3
  refine Finset.sum_congr rfl fun i _ => ?_
  have hj :
      (∑ j : Fin r, ∑ k : Fin r, A a i * B b j * C c k * (if i = j ∧ j = k then 1 else 0)) =
      ∑ j : Fin r, if i = j then A a i * B b j * C c j else 0 := by
    refine Finset.sum_congr rfl fun j _ => ?_
    by_cases hij : i = j
    · subst hij
      have hk : (∑ k : Fin r, A a i * B b i * C c k * (if i = i ∧ i = k then 1 else 0)) =
          ∑ k : Fin r, if i = k then A a i * B b i * C c k else 0 :=
        Finset.sum_congr rfl fun k _ => by by_cases hik : i = k <;> simp [hik]
      rw [hk, Finset.sum_ite_eq]
      simp
    · simp [hij]
  rw [hj, Finset.sum_ite_eq]
  simp

/-- 3-mode asymmetric SwiGLU odd-part cubic tensor `𝒯_{a,b,k} = ∑ j, c_j w_j(a) w_j(b) u_j(k)`. -/
def swigluCubicTensor3 {r d : ℕ} (w u : Fin r → Fin d → ℝ) (c : Fin r → ℝ) : Tensor3 d d d :=
  fun a b k => ∑ j : Fin r, c j * w j a * w j b * u j k

/-- Every rank-`r` SwiGLU odd-part cubic tensor is a restriction of `diagTensor3 r`. -/
theorem swiglu_cubic_tensor3_as_diagonal_restriction {r d : ℕ}
    (w u : Fin r → Fin d → ℝ) (c : Fin r → ℝ) :
    LocalRestrict3 (swigluCubicTensor3 w u c) (diagTensor3 r) := by
  refine ⟨Matrix.of fun a i => w i a, Matrix.of fun b j => w j b,
    Matrix.of fun k l => c l * u l k, ?_⟩
  funext a b k
  unfold swigluCubicTensor3 applyLocal3 diagTensor3
  refine Finset.sum_congr rfl fun i _ => ?_
  simp only [Matrix.of_apply]
  trans (∑ j : Fin r, if i = j then w i a * w j b * (c j * u j k) else 0)
  · rw [Finset.sum_ite_eq]
    simp only [Finset.mem_univ, ↓reduceIte]
    ring
  · refine Finset.sum_congr rfl fun j _ => ?_
    by_cases hij : i = j
    · subst hij
      simp only [true_and, ↓reduceIte]
      have hinner : (∑ x : Fin r, w i a * w i b * (c x * u x k) * if i = x then 1 else 0) =
          ∑ x : Fin r, if i = x then w i a * w i b * (c x * u x k) else 0 :=
        Finset.sum_congr rfl fun x _ => by split_ifs <;> ring
      rw [hinner, Finset.sum_ite_eq]
      simp
    · simp [hij]

/-- Columnwise Kronecker (Khatri–Rao) product `A ⊙ B : ℝ^{(d₁ × d₂) × k}`. -/
def khatriRao {d₁ d₂ k : Type*} (A : Matrix d₁ k ℝ) (B : Matrix d₂ k ℝ) :
    Matrix (d₁ × d₂) k ℝ :=
  Matrix.of fun pq i => A pq.1 i * B pq.2 i

@[simp] theorem khatriRao_apply {d₁ d₂ k : Type*} (A : Matrix d₁ k ℝ) (B : Matrix d₂ k ℝ)
    (pq : d₁ × d₂) (i : k) :
    khatriRao A B pq i = A pq.1 i * B pq.2 i := rfl

private theorem diag_eigenvec_unique_atom {k : Type*} [Fintype k] [DecidableEq k]
    (ρ : k → ℝ) (hdist : Function.Injective ρ) {w : k → ℝ} (hw : w ≠ 0) {μ : ℝ}
    (heig : Matrix.diagonal ρ *ᵥ w = μ • w) :
    ∃! i₀ : k, ∃ c : ℝ, c ≠ 0 ∧ w = c • (fun r => (1 : Matrix k k ℝ) r i₀) := by
  have hcoord : ∀ j : k, ρ j * w j = μ * w j := fun j => by
    have hj := congrFun heig j
    simpa [Matrix.mulVec, dotProduct, Matrix.diagonal_apply, Pi.smul_apply, smul_eq_mul] using hj
  obtain ⟨i₀, hi₀⟩ : ∃ i₀ : k, w i₀ ≠ 0 := Function.ne_iff.mp hw
  have hμ : ρ i₀ = μ := by
    have h0 : (ρ i₀ - μ) * w i₀ = 0 := by linear_combination hcoord i₀
    exact sub_eq_zero.mp ((mul_eq_zero.mp h0).resolve_right hi₀)
  have hw_other : ∀ j : k, j ≠ i₀ → w j = 0 := fun j hj => by
    have h0 : (ρ j - ρ i₀) * w j = 0 := by rw [hμ]; linear_combination hcoord j
    have hne : ρ j - ρ i₀ ≠ 0 := sub_ne_zero.mpr (fun heq => hj (hdist heq))
    exact (mul_eq_zero.mp h0).resolve_left hne
  refine ⟨i₀, ⟨w i₀, hi₀, ?_⟩, ?_⟩
  · ext r
    by_cases hr : r = i₀
    · subst hr; simp [Matrix.one_apply]
    · simp [hw_other r hr, Matrix.one_apply, hr]
  · intro i₁ ⟨c₁, _, hv₁⟩
    by_contra hne
    have h := congrFun hv₁ i₀
    simp [Matrix.one_apply, Ne.symm hne] at h
    exact hi₀ h

/-- Overcomplete Khatri–Rao lifted Jennrich atom uniqueness given a left inverse `LA`. -/
theorem khatriRao_jennrich_overcomplete_unique_atom {d k : Type*}
    [Fintype d] [Fintype k] [DecidableEq k]
    (A : Matrix d k ℝ) (LA : Matrix k (d × d) ℝ)
    (hLA : LA * khatriRao A A = 1)
    (ρ : k → ℝ) (hdist : Function.Injective ρ)
    {w : k → ℝ} (hw : w ≠ 0) {μ : ℝ}
    (heig : Matrix.diagonal ρ *ᵥ w = μ • w) :
    ∃! i₀ : k, ∃ c : ℝ, c ≠ 0 ∧
      khatriRao A A *ᵥ w = c • (fun pq : d × d => A pq.1 i₀ * A pq.2 i₀) := by
  obtain ⟨i₀, ⟨c, hc, hw_eq⟩, huniq⟩ := diag_eigenvec_unique_atom ρ hdist hw heig
  refine ⟨i₀, ⟨c, hc, ?_⟩, ?_⟩
  · rw [hw_eq, Matrix.mulVec_smul]
    congr 1
    ext pq
    simp [Matrix.mulVec, dotProduct, Matrix.one_apply, khatriRao_apply]
  · intro i₁ ⟨c₁, hc₁, hv₁⟩
    apply huniq i₁
    refine ⟨c₁, hc₁, ?_⟩
    have hmul := congrArg (LA *ᵥ ·) hv₁
    rw [Matrix.mulVec_mulVec, hLA, Matrix.one_mulVec, Matrix.mulVec_smul] at hmul
    rw [hmul]
    congr 1
    ext j
    have hcol : (LA * khatriRao A A) j i₁ = (1 : Matrix k k ℝ) j i₁ :=
      congrFun (congrFun hLA j) i₁
    simpa [Matrix.mul_apply, Matrix.mulVec, dotProduct, khatriRao_apply, Matrix.one_apply,
      eq_comm] using hcol

/-- Unit-sum parity predicate `ψ z + ψ (-z) = 1`. -/
def UnitSumGate (ψ : ℝ → ℝ) : Prop := ∀ z : ℝ, ψ z + ψ (-z) = 1

/-- Gated activation `z ↦ z * ψ z`. -/
def gatedAct (ψ : ℝ → ℝ) (z : ℝ) : ℝ := z * ψ z

/-- Odd-part gate factor `2 ψ z - 1`. -/
def oddGateFactor (ψ : ℝ → ℝ) (z : ℝ) : ℝ := 2 * ψ z - 1

/-- Logistic sigmoid `σ(z) = (1 + exp(-z))⁻¹`. -/
def sigmoid (z : ℝ) : ℝ := (1 + Real.exp (-z))⁻¹

theorem unitSumGate_sigmoid : UnitSumGate sigmoid := by
  intro z
  unfold sigmoid
  rw [neg_neg, Real.exp_neg]
  have he : Real.exp z ≠ 0 := Real.exp_ne_zero z
  have h1 : 1 + Real.exp z ≠ 0 := by positivity
  have h2 : 1 + (Real.exp z)⁻¹ ≠ 0 := by positivity
  field_simp
  ring

private theorem unitSumGate_zero {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) : ψ 0 = 1 / 2 := by
  have h := hψ 0
  rw [neg_zero] at h
  linarith

private theorem hasDerivAt_sigmoid (z : ℝ) :
    HasDerivAt sigmoid (sigmoid z * (1 - sigmoid z)) z := by
  have hden : 0 < 1 + Real.exp (-z) := by positivity
  have h1 : HasDerivAt (fun t : ℝ => 1 + Real.exp (-t)) (-Real.exp (-z)) z := by
    simpa [mul_neg_one] using ((Real.hasDerivAt_exp (-z)).comp z (hasDerivAt_id z).neg).const_add 1
  have hinv := h1.inv hden.ne'
  rwa [show -(-Real.exp (-z)) / (1 + Real.exp (-z)) ^ 2 = sigmoid z * (1 - sigmoid z) by
    unfold sigmoid; field_simp [hden.ne']; ring] at hinv

private theorem hasDerivAt_sigmoid_zero : HasDerivAt sigmoid (1 / 4 : ℝ) 0 := by
  have h := hasDerivAt_sigmoid 0
  rw [unitSumGate_zero unitSumGate_sigmoid] at h
  convert h using 1; norm_num

variable {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Single bias-free gated unit write `x ↦ (act ⟨w, x⟩ * ⟨u, x⟩) • d`. -/
def gluWrite (act : ℝ → ℝ) (w u d : E) (x : E) : E :=
  (act (inner ℝ w x) * inner ℝ u x) • d

/-- Multi-neuron bias-free gated linear unit MLP. -/
def gluMLP (s : Finset J) (act : ℝ → ℝ) (w u d : J → E) (x : E) : E :=
  ∑ j ∈ s, gluWrite act (w j) (u j) (d j) x

/-- Symmetric even-bilinear operator `H_v(x) = (1/2) ∑ ⟨v, d_j⟩ (⟨w_j, x⟩ u_j + ⟨u_j, x⟩ w_j)`. -/
def bilinearOp (s : Finset J) (w u d : J → E) (v : E) : E →ₗ[ℝ] E :=
  ∑ j ∈ s, (inner ℝ v (d j) / 2) •
    ((innerSL ℝ (w j)).toLinearMap.smulRight (u j) +
      (innerSL ℝ (u j)).toLinearMap.smulRight (w j))

theorem bilinearOp_apply (s : Finset J) (w u d : J → E) (v x : E) :
    bilinearOp s w u d v x =
      ∑ j ∈ s, (inner ℝ v (d j) / 2) •
        (inner ℝ (w j) x • u j + inner ℝ (u j) x • w j) := by
  simp [bilinearOp, LinearMap.sum_apply, LinearMap.smul_apply, LinearMap.add_apply,
    LinearMap.smulRight_apply]

/-- Asymmetric degree-3 cubic form `T_v(x) = (1/4) ∑ ⟨v, d_j⟩ ⟨w_j, x⟩² ⟨u_j, x⟩`. -/
def swigluCubicForm (s : Finset J) (w u d : J → E) (v x : E) : ℝ :=
  (1 / 4 : ℝ) * ∑ j ∈ s, inner ℝ v (d j) * (inner ℝ (w j) x) ^ 2 * inner ℝ (u j) x

/-- Asymmetric degree-5 quintic form `Q_v(x) = -(1/48) ∑ ⟨v, d_j⟩ ⟨w_j, x⟩⁴ ⟨u_j, x⟩`. -/
def swigluQuinticForm (s : Finset J) (w u d : J → E) (v x : E) : ℝ :=
  -(1 / 48 : ℝ) * ∑ j ∈ s, inner ℝ v (d j) * (inner ℝ (w j) x) ^ 4 * inner ℝ (u j) x

/-- RMS/LayerNorm denominator `σ(z) = √(ε + ‖z‖² / D)`. -/
def normScale (D eps : ℝ) (z : E) : ℝ := Real.sqrt (eps + ‖z‖ ^ 2 / D)

/-- Pre-norm normalized vector `x ↦ Γ (σ(C x)⁻¹ • C x)`. -/
def prenormVec (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (x : E) : E :=
  Γ ((normScale D eps (C x))⁻¹ • C x)

/-- Bias-free Pre-Norm GLU residual block `B(x) = x + GLU(prenormVec D eps C Γ x)`. -/
def prenormGLUResidual (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (s : Finset J)
    (act : ℝ → ℝ) (w u d : J → E) (x : E) : E :=
  x + gluMLP s act w u d (prenormVec D eps C Γ x)

private theorem inner_glu_even_eq_bilinearOp (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → E) (v x : E) :
    inner ℝ v (gluMLP s (gatedAct ψ) w u d x + gluMLP s (gatedAct ψ) w u d (-x)) =
      inner ℝ x (bilinearOp s w u d v x) := by
  unfold gluMLP gluWrite gatedAct
  rw [inner_add_right, inner_sum, inner_sum, ← Finset.sum_add_distrib, bilinearOp_apply, inner_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_right, real_inner_smul_right, inner_neg_right, inner_neg_right,
    real_inner_smul_right, inner_add_right, real_inner_smul_right, real_inner_smul_right,
    real_inner_comm (u j) x, real_inner_comm (w j) x]
  linear_combination (inner ℝ (w j) x * inner ℝ (u j) x * inner ℝ v (d j)) * hψ (inner ℝ (w j) x)

private theorem prenormVec_eq_inv_scale_smul (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (x : E) :
    prenormVec D eps C Γ x = (normScale D eps (C x))⁻¹ • Γ (C x) := by
  unfold prenormVec
  rw [map_smul]

omit [InnerProductSpace ℝ E] in
private theorem normScale_neg (D eps : ℝ) (z : E) : normScale D eps (-z) = normScale D eps z := by
  unfold normScale
  rw [norm_neg]

private theorem prenormVec_neg (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (x : E) :
    prenormVec D eps C Γ (-x) = -prenormVec D eps C Γ x := by
  unfold prenormVec
  rw [map_neg, normScale_neg, smul_neg, map_neg]

private theorem inner_prenorm_antipodal_eq_bilinearOp {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps)
    (C Γ : E →ₗ[ℝ] E) (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → E) (v x : E) :
    inner ℝ v (prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d x +
        prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (-x)) =
      (eps + ‖C x‖ ^ 2 / D)⁻¹ * inner ℝ (Γ (C x)) (bilinearOp s w u d v (Γ (C x))) := by
  unfold prenormGLUResidual
  have hskip :
      (x + gluMLP s (gatedAct ψ) w u d (prenormVec D eps C Γ x)) +
        (-x + gluMLP s (gatedAct ψ) w u d (prenormVec D eps C Γ (-x))) =
      gluMLP s (gatedAct ψ) w u d (prenormVec D eps C Γ x) +
        gluMLP s (gatedAct ψ) w u d (-(prenormVec D eps C Γ x)) := by
    rw [prenormVec_neg]; abel
  rw [hskip, inner_glu_even_eq_bilinearOp s hψ, prenormVec_eq_inv_scale_smul, map_smul,
    real_inner_smul_left, real_inner_smul_right, ← mul_assoc, ← sq, inv_pow,
    show (normScale D eps (C x)) ^ 2 = eps + ‖C x‖ ^ 2 / D from
      Real.sq_sqrt (add_nonneg heps (div_nonneg (sq_nonneg _) hD.le))]

private theorem glu_odd_inner (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → E) (v x : E) :
    inner ℝ v (gluMLP s (gatedAct ψ) w u d x - gluMLP s (gatedAct ψ) w u d (-x)) =
      ∑ j ∈ s, (inner ℝ (w j) x * inner ℝ (u j) x * (2 * ψ (inner ℝ (w j) x) - 1)) *
        inner ℝ v (d j) := by
  unfold gluMLP gluWrite gatedAct
  rw [inner_sub_right, inner_sum, inner_sum, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_right, real_inner_smul_right, inner_neg_right, inner_neg_right]
  linear_combination
    -(inner ℝ (w j) x * inner ℝ (u j) x * inner ℝ v (d j)) * hψ (inner ℝ (w j) x)

private theorem swiglu_odd_div_cube_tendsto_cubicForm (s : Finset J) (w u d : J → E) (v x : E) :
    Tendsto
      (fun t : ℝ =>
        (inner ℝ v (gluMLP s (gatedAct sigmoid) w u d (t • x) -
            gluMLP s (gatedAct sigmoid) w u d (-(t • x))) / 2) / t ^ 3)
      (nhdsWithin 0 ({0} : Set ℝ)ᶜ)
      (nhds (swigluCubicForm s w u d v x)) := by
  have htarget : swigluCubicForm s w u d v x =
      ∑ j ∈ s, inner ℝ v (d j) * (inner ℝ (w j) x * inner ℝ (u j) x) *
        (inner ℝ (w j) x / 4) := by
    unfold swigluCubicForm; rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun j _ => by ring
  rw [htarget]
  have hlim : Tendsto
      (fun t : ℝ => ∑ j ∈ s, inner ℝ v (d j) * (inner ℝ (w j) x * inner ℝ (u j) x) *
        ((sigmoid (t * inner ℝ (w j) x) - sigmoid 0) / t))
      (nhdsWithin 0 ({0} : Set ℝ)ᶜ)
      (nhds (∑ j ∈ s, inner ℝ v (d j) * (inner ℝ (w j) x * inner ℝ (u j) x) *
        (inner ℝ (w j) x / 4))) := by
    refine tendsto_finsetSum s fun j _ => tendsto_const_nhds.mul ?_
    have h0 : HasDerivAt sigmoid (1 / 4 : ℝ) (0 * inner ℝ (w j) x) := by
      simpa using hasDerivAt_sigmoid_zero
    have hcomp : HasDerivAt (sigmoid ∘ fun t : ℝ => t * inner ℝ (w j) x)
        ((1 / 4 : ℝ) * inner ℝ (w j) x) 0 :=
      h0.comp (0 : ℝ) (by simpa using (hasDerivAt_id (0 : ℝ)).mul_const (inner ℝ (w j) x))
    rw [show inner ℝ (w j) x / 4 = (1 / 4 : ℝ) * inner ℝ (w j) x by ring]
    exact hcomp.tendsto_slope_zero.congr fun t => by simp [smul_eq_mul, div_eq_inv_mul]
  refine hlim.congr' ?_
  filter_upwards [self_mem_nhdsWithin] with t ht
  rw [glu_odd_inner s unitSumGate_sigmoid, Finset.sum_div, Finset.sum_div]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_right, real_inner_smul_right, unitSumGate_zero unitSumGate_sigmoid]
  field_simp [ht]

private theorem prenorm_swiglu_odd_div_cube_tendsto_cubicForm {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (C Γ : E →ₗ[ℝ] E) (s : Finset J) (w u d : J → E) (v x : E) :
    Tendsto
      (fun t : ℝ =>
        (inner ℝ v (prenormGLUResidual D eps C Γ s (gatedAct sigmoid) w u d (t • x) -
            prenormGLUResidual D eps C Γ s (gatedAct sigmoid) w u d (-(t • x))) / 2 -
          t * inner ℝ v x) / t ^ 3)
      (nhdsWithin 0 ({0} : Set ℝ)ᶜ)
      (nhds ((Real.sqrt eps)⁻¹ ^ 3 * swigluCubicForm s w u d v (Γ (C x)))) := by
  let r : ℝ → ℝ := fun t => (normScale D eps (C (t • x)))⁻¹
  have hr_pos : ∀ t : ℝ, 0 < r t := fun t => by
    dsimp only [r, normScale]
    exact inv_pos.mpr (Real.sqrt_pos.mpr (by positivity))
  have hpre_smul : ∀ t : ℝ, prenormVec D eps C Γ (t • x) = (t * r t) • Γ (C x) := fun t => by
    rw [prenormVec_eq_inv_scale_smul]
    dsimp only [r]
    rw [map_smul, map_smul, smul_smul, mul_comm t]
  have hpre_neg : ∀ t : ℝ, prenormVec D eps C Γ (-(t • x)) = -((t * r t) • Γ (C x)) := fun t => by
    rw [← hpre_smul t, prenormVec_neg]
  have hr_tend : Tendsto r (nhdsWithin 0 ({0} : Set ℝ)ᶜ) (nhds (Real.sqrt eps)⁻¹) := by
    have hcont : Continuous r := by
      dsimp only [r, normScale]
      have harg : Continuous fun t : ℝ => eps + ‖C (t • x)‖ ^ 2 / D := by
        have heq : (fun t : ℝ => eps + ‖C (t • x)‖ ^ 2 / D) = fun t : ℝ => eps + ‖t • C x‖ ^ 2 / D :=
          funext fun t => by rw [map_smul]
        rw [heq]
        exact continuous_const.add ((((continuous_id.smul continuous_const).norm).pow 2).div_const D)
      exact (Real.continuous_sqrt.comp harg).inv₀ fun t =>
        (Real.sqrt_pos.mpr (by positivity)).ne'
    have hr0 : r 0 = (Real.sqrt eps)⁻¹ := by simp [r, normScale]
    rw [← hr0]; exact hcont.continuousAt.tendsto.mono_left nhdsWithin_le_nhds
  have htr_tend : Tendsto (fun t : ℝ => t * r t)
      (nhdsWithin 0 ({0} : Set ℝ)ᶜ) (nhdsWithin 0 ({0} : Set ℝ)ᶜ) :=
    tendsto_nhdsWithin_iff.mpr
      ⟨by simpa using (continuous_id.continuousAt.tendsto.mono_left nhdsWithin_le_nhds).mul hr_tend,
       by filter_upwards [self_mem_nhdsWithin] with t ht; exact mul_ne_zero ht (hr_pos t).ne'⟩
  refine ((hr_tend.pow 3).mul
    ((swiglu_odd_div_cube_tendsto_cubicForm s w u d v (Γ (C x))).comp htr_tend)).congr' ?_
  filter_upwards [self_mem_nhdsWithin] with t ht
  dsimp only [Function.comp_apply]
  unfold prenormGLUResidual
  rw [hpre_smul t, hpre_neg t]
  have hdiff :
      (t • x + gluMLP s (gatedAct sigmoid) w u d ((t * r t) • Γ (C x))) -
        (-(t • x) + gluMLP s (gatedAct sigmoid) w u d (-((t * r t) • Γ (C x)))) =
      (2 * t) • x + (gluMLP s (gatedAct sigmoid) w u d ((t * r t) • Γ (C x)) -
        gluMLP s (gatedAct sigmoid) w u d (-((t * r t) • Γ (C x)))) := by
    rw [two_mul, add_smul]; abel
  rw [hdiff, inner_add_right, real_inner_smul_right]
  have hrt : r t ≠ 0 := (hr_pos t).ne'
  field_simp [ht, hrt]; ring

private def sigNumRes (z : ℝ) : ℝ :=
  2 - 2 * Real.exp (-z) - z - z * Real.exp (-z) + (1 / 6 : ℝ) * z ^ 3

private def sigNumRes' (z : ℝ) : ℝ :=
  (1 + z) * Real.exp (-z) - 1 + (1 / 2 : ℝ) * z ^ 2

private def sigNumRes'' (z : ℝ) : ℝ := z * (1 - Real.exp (-z))

private lemma hasDerivAt_exp_neg (z : ℝ) :
    HasDerivAt (fun t : ℝ => Real.exp (-t)) (-Real.exp (-z)) z := by
  exact (hasDerivAt_id z).neg.exp.congr_deriv (by dsimp; ring)

private lemma hasDerivAt_sigNumRes (z : ℝ) : HasDerivAt sigNumRes (sigNumRes' z) z := by
  unfold sigNumRes sigNumRes'
  have hid : HasDerivAt (fun t : ℝ => t) 1 z := hasDerivAt_id z
  have hexp := hasDerivAt_exp_neg z
  have h1 : HasDerivAt (fun t : ℝ => 2 - 2 * Real.exp (-t)) (0 - 2 * (-Real.exp (-z))) z :=
    (hasDerivAt_const z 2).sub (hexp.const_mul 2)
  have h2 : HasDerivAt (fun t : ℝ => t * Real.exp (-t))
      (1 * Real.exp (-z) + z * (-Real.exp (-z))) z := hid.mul hexp
  have h3 : HasDerivAt (fun t : ℝ => (1 / 6 : ℝ) * t ^ 3)
      ((1 / 6 : ℝ) * ((3 : ℕ) * z ^ (3 - 1))) z :=
    (hasDerivAt_pow 3 z).const_mul (1 / 6 : ℝ)
  exact (((h1.sub hid).sub h2).add h3).congr_deriv (by push_cast; ring)

private lemma hasDerivAt_sigNumRes' (z : ℝ) : HasDerivAt sigNumRes' (sigNumRes'' z) z := by
  unfold sigNumRes' sigNumRes''
  have hid : HasDerivAt (fun t : ℝ => t) 1 z := hasDerivAt_id z
  have hexp := hasDerivAt_exp_neg z
  have h1 : HasDerivAt (fun t : ℝ => (1 + t) * Real.exp (-t))
      (1 * Real.exp (-z) + (1 + z) * (-Real.exp (-z))) z :=
    (hid.const_add 1).mul hexp
  have h2 : HasDerivAt (fun t : ℝ => (1 / 2 : ℝ) * t ^ 2)
      ((1 / 2 : ℝ) * ((2 : ℕ) * z ^ (2 - 1))) z :=
    (hasDerivAt_pow 2 z).const_mul (1 / 2 : ℝ)
  exact ((h1.sub_const 1).add h2).congr_deriv (by push_cast; ring)

private lemma sigNumRes''_bounds {z : ℝ} (hz : |z| ≤ 1 / 2) :
    0 ≤ sigNumRes'' z ∧ sigNumRes'' z ≤ 2 * z ^ 2 := by
  unfold sigNumRes''
  obtain ⟨hlo, hhi⟩ := abs_le.mp hz
  rcases le_total 0 z with hnn | hnp
  · have hexp_ge : 1 - z ≤ Real.exp (-z) := by linarith [Real.add_one_le_exp (-z)]
    have hexp_le : Real.exp (-z) ≤ 1 := Real.exp_le_one_iff.mpr (by linarith)
    refine ⟨mul_nonneg hnn (by linarith), ?_⟩
    have hmul := mul_le_mul_of_nonneg_left (show 1 - Real.exp (-z) ≤ z by linarith) hnn
    nlinarith
  · set u := -z
    have hu0 : 0 ≤ u := by dsimp [u]; linarith
    have hu_half : u ≤ 1 / 2 := by dsimp [u]; linarith
    have hexp_ge1 : 1 ≤ Real.exp u := Real.one_le_exp hu0
    have h1mu_pos : 0 < 1 - u := by linarith
    have hexp_neg : 1 - u ≤ Real.exp (-u) := by linarith [Real.add_one_le_exp (-u)]
    have hprod_le1 : (1 - u) * Real.exp u ≤ 1 := by
      have hmul := mul_le_mul_of_nonneg_right hexp_neg (Real.exp_pos u).le
      rwa [← Real.exp_add, neg_add_cancel, Real.exp_zero] at hmul
    have hexp_le_2u : Real.exp u ≤ 1 + 2 * u := by
      have hquad : 1 ≤ (1 - u) * (1 + 2 * u) := by nlinarith
      exact le_of_mul_le_mul_left (le_trans hprod_le1 hquad) h1mu_pos
    have hrewrite : z * (1 - Real.exp (-z)) = u * (Real.exp u - 1) := by dsimp [u]; ring
    rw [hrewrite]
    refine ⟨mul_nonneg hu0 (by linarith), ?_⟩
    have hmul := mul_le_mul_of_nonneg_left (show Real.exp u - 1 ≤ 2 * u by linarith) hu0
    have hsq : u * (2 * u) = 2 * z ^ 2 := by dsimp [u]; ring
    linarith

private lemma sigNumRes_abs_le {z : ℝ} (hz : |z| ≤ 1 / 2) :
    |sigNumRes z| ≤ (1 / 6 : ℝ) * z ^ 4 := by
  have hI : Convex ℝ (Set.Icc (-(1 / 2 : ℝ)) (1 / 2)) := convex_Icc _ _
  have hz_mem : z ∈ Set.Icc (-(1 / 2 : ℝ)) (1 / 2) := abs_le.mp hz
  have h0_mem : (0 : ℝ) ∈ Set.Icc (-(1 / 2 : ℝ)) (1 / 2) := by norm_num
  have hmono_d1 : MonotoneOn sigNumRes' (Set.Icc (-(1 / 2 : ℝ)) (1 / 2)) := by
    refine monotoneOn_of_deriv_nonneg hI
      (fun x _ => (hasDerivAt_sigNumRes' x).continuousAt.continuousWithinAt)
      (fun x _ => (hasDerivAt_sigNumRes' x).differentiableAt.differentiableWithinAt) ?_
    intro x hx; rw [interior_Icc] at hx; rw [(hasDerivAt_sigNumRes' x).deriv]
    exact (sigNumRes''_bounds (abs_le.mpr ⟨le_of_lt hx.1, le_of_lt hx.2⟩)).1
  let gap1 : ℝ → ℝ := fun x => (2 / 3 : ℝ) * x ^ 3 - sigNumRes' x
  have hderiv_gap1 : ∀ x : ℝ, HasDerivAt gap1 (2 * x ^ 2 - sigNumRes'' x) x := fun x => by
    have hp : HasDerivAt (fun t : ℝ => (2 / 3 : ℝ) * t ^ 3) (2 * x ^ 2) x :=
      ((hasDerivAt_pow 3 x).const_mul (2 / 3 : ℝ)).congr_deriv (by push_cast; ring)
    exact hp.sub (hasDerivAt_sigNumRes' x)
  have hmono_gap1 : MonotoneOn gap1 (Set.Icc (-(1 / 2 : ℝ)) (1 / 2)) := by
    refine monotoneOn_of_deriv_nonneg hI
      (fun x _ => (hderiv_gap1 x).continuousAt.continuousWithinAt)
      (fun x _ => (hderiv_gap1 x).differentiableAt.differentiableWithinAt) ?_
    intro x hx; rw [interior_Icc] at hx; rw [(hderiv_gap1 x).deriv]
    linarith [(sigNumRes''_bounds (abs_le.mpr ⟨le_of_lt hx.1, le_of_lt hx.2⟩)).2]
  have hd1_zero : sigNumRes' 0 = 0 := by simp [sigNumRes']
  have hgap1_zero : gap1 0 = 0 := by simp [gap1, hd1_zero]
  have hres_zero : sigNumRes 0 = 0 := by simp [sigNumRes]
  let gap0 : ℝ → ℝ := fun x => (1 / 6 : ℝ) * x ^ 4 - sigNumRes x
  have hderiv_gap0 : ∀ x : ℝ, HasDerivAt gap0 (gap1 x) x := fun x => by
    have hp : HasDerivAt (fun t : ℝ => (1 / 6 : ℝ) * t ^ 4) ((2 / 3 : ℝ) * x ^ 3) x :=
      ((hasDerivAt_pow 4 x).const_mul (1 / 6 : ℝ)).congr_deriv (by push_cast; ring)
    exact hp.sub (hasDerivAt_sigNumRes x)
  have hgap0_zero : gap0 0 = 0 := by simp [gap0, hres_zero]
  rcases le_total 0 z with hnn | hnp
  · have hI_pos : Convex ℝ (Set.Icc (0 : ℝ) (1 / 2)) := convex_Icc _ _
    have hz_pos : z ∈ Set.Icc (0 : ℝ) (1 / 2) := ⟨hnn, hz_mem.2⟩
    have h0_pos : (0 : ℝ) ∈ Set.Icc (0 : ℝ) (1 / 2) := ⟨le_rfl, by norm_num⟩
    have hmono_res_pos : MonotoneOn sigNumRes (Set.Icc (0 : ℝ) (1 / 2)) := by
      refine monotoneOn_of_deriv_nonneg hI_pos
        (fun x _ => (hasDerivAt_sigNumRes x).continuousAt.continuousWithinAt)
        (fun x _ => (hasDerivAt_sigNumRes x).differentiableAt.differentiableWithinAt) ?_
      intro x hx; rw [interior_Icc] at hx; rw [(hasDerivAt_sigNumRes x).deriv]
      have hxI : x ∈ Set.Icc (-(1 / 2 : ℝ)) (1 / 2) := ⟨by linarith [hx.1], le_of_lt hx.2⟩
      linarith [hmono_d1 h0_mem hxI (le_of_lt hx.1)]
    have hmono_gap0_pos : MonotoneOn gap0 (Set.Icc (0 : ℝ) (1 / 2)) := by
      refine monotoneOn_of_deriv_nonneg hI_pos
        (fun x _ => (hderiv_gap0 x).continuousAt.continuousWithinAt)
        (fun x _ => (hderiv_gap0 x).differentiableAt.differentiableWithinAt) ?_
      intro x hx; rw [interior_Icc] at hx; rw [(hderiv_gap0 x).deriv]
      have hxI : x ∈ Set.Icc (-(1 / 2 : ℝ)) (1 / 2) := ⟨by linarith [hx.1], le_of_lt hx.2⟩
      linarith [hmono_gap1 h0_mem hxI (le_of_lt hx.1)]
    have hge0 : 0 ≤ sigNumRes z := by linarith [hmono_res_pos h0_pos hz_pos hnn]
    have hle4 : sigNumRes z ≤ (1 / 6 : ℝ) * z ^ 4 := by
      have := hmono_gap0_pos h0_pos hz_pos hnn; dsimp [gap0] at this; linarith
    rwa [abs_of_nonneg hge0]
  · have hI_neg : Convex ℝ (Set.Icc (-(1 / 2 : ℝ)) 0) := convex_Icc _ _
    have hz_neg : z ∈ Set.Icc (-(1 / 2 : ℝ)) 0 := ⟨hz_mem.1, hnp⟩
    have h0_neg : (0 : ℝ) ∈ Set.Icc (-(1 / 2 : ℝ)) 0 := ⟨by norm_num, le_rfl⟩
    have hanti_res : AntitoneOn sigNumRes (Set.Icc (-(1 / 2 : ℝ)) 0) := by
      refine antitoneOn_of_deriv_nonpos hI_neg
        (fun x _ => (hasDerivAt_sigNumRes x).continuousAt.continuousWithinAt)
        (fun x _ => (hasDerivAt_sigNumRes x).differentiableAt.differentiableWithinAt) ?_
      intro x hx; rw [interior_Icc] at hx; rw [(hasDerivAt_sigNumRes x).deriv]
      have hxI : x ∈ Set.Icc (-(1 / 2 : ℝ)) (1 / 2) := ⟨le_of_lt hx.1, by linarith [hx.2]⟩
      linarith [hmono_d1 hxI h0_mem (le_of_lt hx.2)]
    have hanti_gap0 : AntitoneOn gap0 (Set.Icc (-(1 / 2 : ℝ)) 0) := by
      refine antitoneOn_of_deriv_nonpos hI_neg
        (fun x _ => (hderiv_gap0 x).continuousAt.continuousWithinAt)
        (fun x _ => (hderiv_gap0 x).differentiableAt.differentiableWithinAt) ?_
      intro x hx; rw [interior_Icc] at hx; rw [(hderiv_gap0 x).deriv]
      have hxI : x ∈ Set.Icc (-(1 / 2 : ℝ)) (1 / 2) := ⟨le_of_lt hx.1, by linarith [hx.2]⟩
      linarith [hmono_gap1 hxI h0_mem (le_of_lt hx.2)]
    have hge0 : 0 ≤ sigNumRes z := by linarith [hanti_res hz_neg h0_neg hnp]
    have hle4 : sigNumRes z ≤ (1 / 6 : ℝ) * z ^ 4 := by
      have := hanti_gap0 hz_neg h0_neg hnp; dsimp [gap0] at this; linarith
    rwa [abs_of_nonneg hge0]

private theorem sigmoid_cubic_remainder_div_cube_tendsto :
    Tendsto (fun z : ℝ => (sigmoid z - 1 / 2 - z / 4) / z ^ 3)
      (nhdsWithin 0 ({0} : Set ℝ)ᶜ) (nhds (-(1 / 48 : ℝ))) := by
  have hsplit : ∀ {z : ℝ}, z ≠ 0 →
      (sigmoid z - 1 / 2 - z / 4) / z ^ 3 =
        sigNumRes z / (4 * (1 + Real.exp (-z)) * z ^ 3) - 1 / (24 * (1 + Real.exp (-z))) := by
    intro z hz
    have hden : 1 + Real.exp (-z) ≠ 0 := by positivity
    unfold sigmoid sigNumRes
    field_simp [hz, hden]
    ring
  have hterm1 : Tendsto (fun z : ℝ => sigNumRes z / (4 * (1 + Real.exp (-z)) * z ^ 3))
      (nhdsWithin 0 ({0} : Set ℝ)ᶜ) (nhds 0) := by
    have hupper : Tendsto (fun z : ℝ => (1 / 24 : ℝ) * |z|)
        (nhdsWithin 0 ({0} : Set ℝ)ᶜ) (nhds 0) := by
      have hc : Continuous (fun z : ℝ => (1 / 24 : ℝ) * |z|) :=
        continuous_const.mul continuous_abs
      rw [show nhds (0 : ℝ) = nhds ((1 / 24 : ℝ) * |(0 : ℝ)|) by congr 1; norm_num]
      exact (hc.continuousAt (x := 0)).tendsto.mono_left nhdsWithin_le_nhds
    refine squeeze_zero_norm' ?_ hupper
    have hball : Set.Ioo (-(1 / 2 : ℝ)) (1 / 2) ∈ nhds (0 : ℝ) :=
      Ioo_mem_nhds (by norm_num) (by norm_num)
    filter_upwards [nhdsWithin_le_nhds hball, self_mem_nhdsWithin] with z hzI hzne
    have hz_abs : |z| ≤ 1 / 2 := abs_le.mpr ⟨le_of_lt hzI.1, le_of_lt hzI.2⟩
    have hz_pos : 0 < |z| := abs_pos.mpr hzne
    have hden_ge : 4 ≤ 4 * (1 + Real.exp (-z)) := by linarith [Real.exp_pos (-z)]
    have hres := sigNumRes_abs_le hz_abs
    rw [Real.norm_eq_abs, abs_div, abs_mul, abs_pow,
      abs_of_pos (by positivity : 0 < 4 * (1 + Real.exp (-z)))]
    have hz4 : z ^ 4 = |z| ^ 4 := by
      calc z ^ 4 = (z ^ 2) ^ 2 := by ring
        _ = (|z| ^ 2) ^ 2 := by rw [sq_abs]
        _ = |z| ^ 4 := by ring
    rw [hz4] at hres
    calc |sigNumRes z| / (4 * (1 + Real.exp (-z)) * |z| ^ 3)
        ≤ ((1 / 6 : ℝ) * |z| ^ 4) / (4 * |z| ^ 3) := by
          apply div_le_div₀ (by positivity) hres (by positivity)
          exact mul_le_mul_of_nonneg_right hden_ge (by positivity)
      _ = (1 / 24 : ℝ) * |z| := by field_simp [hz_pos.ne']; ring
  have hterm2 : Tendsto (fun z : ℝ => 1 / (24 * (1 + Real.exp (-z))))
      (nhdsWithin 0 ({0} : Set ℝ)ᶜ) (nhds (1 / 48 : ℝ)) := by
    have hcont : ContinuousAt (fun z : ℝ => 1 / (24 * (1 + Real.exp (-z)))) 0 := by
      refine continuousAt_const.div ?_ (by positivity)
      exact continuousAt_const.mul
        (continuousAt_const.add (Real.continuous_exp.comp continuous_neg).continuousAt)
    have hval : (1 / 48 : ℝ) = 1 / (24 * (1 + Real.exp (-(0 : ℝ)))) := by norm_num
    rw [hval]
    exact hcont.tendsto.mono_left nhdsWithin_le_nhds
  have hsub := hterm1.sub hterm2
  rw [zero_sub] at hsub
  refine hsub.congr' ?_
  filter_upwards [self_mem_nhdsWithin] with z hz
  exact (hsplit hz).symm

private lemma sigmoid_scaled_remainder_tendsto (a : ℝ) :
    Tendsto (fun t : ℝ => (sigmoid (t * a) - 1 / 2 - (t * a) / 4) / t ^ 3)
      (nhdsWithin 0 ({0} : Set ℝ)ᶜ) (nhds (-(1 / 48 : ℝ) * a ^ 3)) := by
  by_cases ha : a = 0
  · subst ha
    have h0 : -(1 / 48 : ℝ) * (0 : ℝ) ^ 3 = 0 := by norm_num
    rw [h0]
    refine tendsto_const_nhds.congr' ?_
    filter_upwards [self_mem_nhdsWithin] with t _
    rw [mul_zero, unitSumGate_zero unitSumGate_sigmoid]
    norm_num
  · have hmap : Tendsto (fun t : ℝ => t * a) (nhdsWithin 0 ({0} : Set ℝ)ᶜ)
        (nhdsWithin 0 ({0} : Set ℝ)ᶜ) := by
      refine tendsto_nhdsWithin_iff.mpr ⟨?_, ?_⟩
      · have hc : Continuous (fun t : ℝ => t * a) := continuous_id.mul continuous_const
        rw [show nhds (0 : ℝ) = nhds ((0 : ℝ) * a) by congr 1; ring]
        exact (hc.continuousAt (x := 0)).tendsto.mono_left nhdsWithin_le_nhds
      · filter_upwards [self_mem_nhdsWithin] with t ht
        exact mul_ne_zero ht ha
    have hcomp := (sigmoid_cubic_remainder_div_cube_tendsto.comp hmap).mul_const (a ^ 3)
    refine hcomp.congr' ?_
    filter_upwards [self_mem_nhdsWithin] with t ht
    dsimp only [Function.comp_apply]
    field_simp [ht, ha]

private theorem swiglu_odd_sub_cubic_div_pow5_tendsto_quinticForm
    (s : Finset J) (w u d : J → E) (v x : E) :
    Tendsto
      (fun t : ℝ =>
        ((inner ℝ v (gluMLP s (gatedAct sigmoid) w u d (t • x) -
            gluMLP s (gatedAct sigmoid) w u d (-(t • x))) / 2) -
          t ^ 3 * swigluCubicForm s w u d v x) / t ^ 5)
      (nhdsWithin 0 ({0} : Set ℝ)ᶜ)
      (nhds (swigluQuinticForm s w u d v x)) := by
  have htarget :
      swigluQuinticForm s w u d v x =
        ∑ j ∈ s, inner ℝ v (d j) * (inner ℝ (w j) x * inner ℝ (u j) x) *
          (-(1 / 48 : ℝ) * (inner ℝ (w j) x) ^ 3) := by
    unfold swigluQuinticForm
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun j _ => by ring
  rw [htarget]
  have hlim : Tendsto
      (fun t : ℝ => ∑ j ∈ s, inner ℝ v (d j) * (inner ℝ (w j) x * inner ℝ (u j) x) *
        ((sigmoid (t * inner ℝ (w j) x) - 1 / 2 - (t * inner ℝ (w j) x) / 4) / t ^ 3))
      (nhdsWithin 0 ({0} : Set ℝ)ᶜ)
      (nhds (∑ j ∈ s, inner ℝ v (d j) * (inner ℝ (w j) x * inner ℝ (u j) x) *
        (-(1 / 48 : ℝ) * (inner ℝ (w j) x) ^ 3))) :=
    tendsto_finsetSum s fun j _ =>
      tendsto_const_nhds.mul (sigmoid_scaled_remainder_tendsto (inner ℝ (w j) x))
  refine hlim.congr' ?_
  filter_upwards [self_mem_nhdsWithin] with t ht
  rw [glu_odd_inner s unitSumGate_sigmoid]
  unfold swigluCubicForm
  rw [Finset.sum_div, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib, Finset.sum_div]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_right, real_inner_smul_right]
  field_simp [ht]

end

end StandaloneHelpers

/-! ## Section 4: Coordinate 3-Tensors, Kruskal-Rank Bounds, Tensor Rank & Khatri–Rao -/

section Coordinates

variable {K : Type*} [Field K]

/-- A linear functional on `Fin m → K` expanded in the standard basis. -/
theorem dual_apply_eq_sum_coord {m : ℕ} (φ : Module.Dual K (Fin m → K)) (v : Fin m → K) :
    φ v = ∑ i, v i * φ (fun j => if i = j then 1 else 0) := by
  rw [LinearMap.pi_apply_eq_sum_univ φ v]
  simp only [smul_eq_mul]

private theorem sum4_comm {ι : Type*} [Fintype ι] {m₁ m₂ m₃ : ℕ}
    (F : ι → Fin m₁ → Fin m₂ → Fin m₃ → K) :
    ∑ r, ∑ x, ∑ y, ∑ z, F r x y z = ∑ x, ∑ y, ∑ z, ∑ r, F r x y z :=
  calc ∑ r, ∑ x, ∑ y, ∑ z, F r x y z = ∑ x, ∑ r, ∑ y, ∑ z, F r x y z := Finset.sum_comm
    _ = ∑ x, ∑ y, ∑ r, ∑ z, F r x y z := Finset.sum_congr rfl fun _ _ => Finset.sum_comm
    _ = ∑ x, ∑ y, ∑ z, ∑ r, F r x y z :=
        Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => Finset.sum_comm

private theorem sum_triple_expand {ι : Type*} [Fintype ι] {m₁ m₂ m₃ : ℕ}
    (a : ι → Fin m₁ → K) (b : ι → Fin m₂ → K) (c : ι → Fin m₃ → K)
    (f : Fin m₁ → K) (g : Fin m₂ → K) (h : Fin m₃ → K) :
    ∑ r, (∑ x, a r x * f x) * (∑ y, b r y * g y) * (∑ z, c r z * h z) =
      ∑ x, ∑ y, ∑ z, (∑ r, a r x * b r y * c r z) * (f x * g y * h z) := by
  have h1 : ∀ r, (∑ x, a r x * f x) * (∑ y, b r y * g y) * (∑ z, c r z * h z) =
      ∑ x, ∑ y, ∑ z, a r x * b r y * c r z * (f x * g y * h z) := by
    intro r
    rw [Finset.sum_mul_sum, Finset.sum_mul]
    refine Finset.sum_congr rfl fun x _ => ?_
    rw [Finset.sum_mul]
    refine Finset.sum_congr rfl fun y _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun z _ => ?_
    ring
  rw [Finset.sum_congr rfl fun r _ => h1 r, sum4_comm]
  simp only [Finset.sum_mul]

/-- The value of a coordinate CP sum on a triple of functionals, expanded in coordinates. -/
theorem sum_dual_triple_eq_coord {ι : Type*} [Fintype ι] {m₁ m₂ m₃ : ℕ}
    (a : ι → Fin m₁ → K) (b : ι → Fin m₂ → K) (c : ι → Fin m₃ → K)
    (φ : Module.Dual K (Fin m₁ → K)) (ψ : Module.Dual K (Fin m₂ → K))
    (χ : Module.Dual K (Fin m₃ → K)) :
    ∑ r, φ (a r) * ψ (b r) * χ (c r) =
      ∑ x, ∑ y, ∑ z, (∑ r, a r x * b r y * c r z) *
        (φ (fun j => if x = j then 1 else 0) * ψ (fun j => if y = j then 1 else 0) *
          χ (fun j => if z = j then 1 else 0)) := by
  rw [← sum_triple_expand]
  refine Finset.sum_congr rfl fun r _ => ?_
  rw [dual_apply_eq_sum_coord φ (a r), dual_apply_eq_sum_coord ψ (b r),
    dual_apply_eq_sum_coord χ (c r)]

/-- Coordinate CP sums with equal entries agree on every triple of functionals. -/
theorem sum_dual_triple_eq_of_coord_eq {ι κ : Type*} [Fintype ι] [Fintype κ] {m₁ m₂ m₃ : ℕ}
    {a : ι → Fin m₁ → K} {b : ι → Fin m₂ → K} {c : ι → Fin m₃ → K}
    {a' : κ → Fin m₁ → K} {b' : κ → Fin m₂ → K} {c' : κ → Fin m₃ → K}
    (h : ∀ x y z, ∑ r, a r x * b r y * c r z = ∑ j, a' j x * b' j y * c' j z)
    (φ : Module.Dual K (Fin m₁ → K)) (ψ : Module.Dual K (Fin m₂ → K))
    (χ : Module.Dual K (Fin m₃ → K)) :
    ∑ r, φ (a r) * ψ (b r) * χ (c r) = ∑ j, φ (a' j) * ψ (b' j) * χ (c' j) := by
  rw [sum_dual_triple_eq_coord, sum_dual_triple_eq_coord]
  simp only [h]

private theorem sum_pair_expand {ι : Type*} [Fintype ι] {m₁ m₂ : ℕ} (z : ι → K)
    (a : ι → Fin m₁ → K) (b : ι → Fin m₂ → K) (f : Fin m₁ → K) (g : Fin m₂ → K) :
    ∑ r, z r * (∑ x, a r x * f x) * (∑ y, b r y * g y) =
      ∑ x, ∑ y, (∑ r, z r * a r x * b r y) * (f x * g y) := by
  have h1 : ∀ r, z r * (∑ x, a r x * f x) * (∑ y, b r y * g y) =
      ∑ x, ∑ y, z r * a r x * b r y * (f x * g y) := by
    intro r
    rw [mul_assoc, Finset.sum_mul_sum, Finset.mul_sum]
    refine Finset.sum_congr rfl fun x _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun y _ => ?_
    ring
  rw [Finset.sum_congr rfl fun r _ => h1 r]
  calc ∑ r, ∑ x, ∑ y, z r * a r x * b r y * (f x * g y)
      = ∑ x, ∑ r, ∑ y, z r * a r x * b r y * (f x * g y) := Finset.sum_comm
    _ = ∑ x, ∑ y, ∑ r, z r * a r x * b r y * (f x * g y) :=
        Finset.sum_congr rfl fun _ _ => Finset.sum_comm
    _ = ∑ x, ∑ y, (∑ r, z r * a r x * b r y) * (f x * g y) := by
        simp only [Finset.sum_mul]

/-- A weighted bilinear sum expanded in coordinates. -/
theorem sum_dual_pair_eq_coord {ι : Type*} [Fintype ι] {m₁ m₂ : ℕ} (z : ι → K)
    (a : ι → Fin m₁ → K) (b : ι → Fin m₂ → K)
    (φ : Module.Dual K (Fin m₁ → K)) (ψ : Module.Dual K (Fin m₂ → K)) :
    ∑ r, z r * φ (a r) * ψ (b r) =
      ∑ x, ∑ y, (∑ r, z r * a r x * b r y) *
        (φ (fun j => if x = j then 1 else 0) * ψ (fun j => if y = j then 1 else 0)) := by
  rw [← sum_pair_expand]
  refine Finset.sum_congr rfl fun r _ => ?_
  rw [dual_apply_eq_sum_coord φ (a r), dual_apply_eq_sum_coord ψ (b r)]

end Coordinates

section KruskalRankBounds

open scoped TensorProduct

/-- Rescaling by nonzero scalars preserves every Kruskal-rank bound. -/
theorem KRankGE.smul {K : Type*} [Field K] {V : Type*} [AddCommGroup V] [Module K V] {R : ℕ}
    {a : Fin R → V} {k : ℕ} (h : KRankGE K a k) {μ : Fin R → K} (hμ : ∀ r, μ r ≠ 0) :
    KRankGE K (fun r => μ r • a r) k := by
  intro s hs
  exact LinearIndependent.units_smul (h s hs) (fun x : (s : Set (Fin R)) => Units.mk0 (μ x) (hμ x))

/-- An injective linear map preserves every Kruskal-rank bound. -/
theorem KRankGE.map {K : Type*} [Field K] {V W : Type*} [AddCommGroup V] [Module K V]
    [AddCommGroup W] [Module K W] {R : ℕ} {a : Fin R → V} {k : ℕ} (h : KRankGE K a k)
    (f : V →ₗ[K] W) (hf : LinearMap.ker f = ⊥) : KRankGE K (fun r => f (a r)) k :=
  fun s hs => (h s hs).map' f hf

/-- Kruskal rank of pure tensors (Sidiropoulos–Bro, coordinate-free): `r ↦ a r ⊗ₜ b r` has
Kruskal rank at least `kA + kB - 1`. -/
theorem KRankGE.tmul {K : Type*} [Field K] {VA VB : Type*} [AddCommGroup VA] [Module K VA]
    [FiniteDimensional K VA] [AddCommGroup VB] [Module K VB] [FiniteDimensional K VB] {R : ℕ}
    {a : Fin R → VA} {b : Fin R → VB} {kA kB : ℕ} (hA : KRankGE K a kA) (hB : KRankGE K b kB)
    (hA1 : 1 ≤ kA) (hB1 : 1 ≤ kB) : KRankGE K (fun r => a r ⊗ₜ[K] b r) (kA + kB - 1) := by
  intro s hs
  rw [linearIndepOn_iff]
  intro l hl hcomb
  have hsupp : ∀ r ∉ s, l r = 0 := fun r hr =>
    Finsupp.notMem_support_iff.mp fun h => hr ((Finsupp.mem_supported K l).mp hl h)
  rw [Finsupp.linearCombination_apply_of_mem_supported K hl] at hcomb
  have hz : (fun r => l r) = 0 :=
    cp_coeff_eq_zero_of_krank_of_support K hA hB hA1 hB1 (fun r => l r) s hsupp (by omega)
      (fun φ ψ => by
        have h1 := congrArg (TensorProduct.dualDistrib K VA VB (φ ⊗ₜ ψ)) hcomb
        rw [map_sum, map_zero] at h1
        simp only [map_smul, TensorProduct.dualDistrib_apply, smul_eq_mul] at h1
        rw [← h1, ← Finset.sum_subset (Finset.subset_univ s) (fun r _ hr => by simp [hsupp r hr])]
        exact Finset.sum_congr rfl fun r _ => by ring)
  ext r
  exact congrFun hz r

/-- Induction principle for linear functionals on `M ⊗[K] N` in finite dimension. -/
theorem dual_tensorProduct_induction {K : Type*} [Field K] {M N : Type*} [AddCommGroup M]
    [Module K M] [FiniteDimensional K M] [AddCommGroup N] [Module K N] [FiniteDimensional K N]
    {P : Module.Dual K (M ⊗[K] N) → Prop} (h0 : P 0)
    (hadd : ∀ Φ Φ', P Φ → P Φ' → P (Φ + Φ'))
    (htmul : ∀ (φ : Module.Dual K M) (ψ : Module.Dual K N),
      P (TensorProduct.dualDistrib K M N (φ ⊗ₜ ψ)))
    (Φ : Module.Dual K (M ⊗[K] N)) : P Φ := by
  obtain ⟨t, rfl⟩ := (TensorProduct.dualDistribEquiv K M N).surjective Φ
  induction t using TensorProduct.induction_on with
  | zero => rw [map_zero]; exact h0
  | tmul φ ψ => exact htmul φ ψ
  | add x y hx hy => rw [map_add]; exact hadd _ _ hx hy

/-- Vandermonde moment vectors with distinct nodes have Kruskal rank at least `n`. -/
theorem vandermonde_krankGE (K : Type*) [Field K] {m n : ℕ} (t : Fin m → K)
    (ht : Function.Injective t) :
    KRankGE K (fun j : Fin m => fun i : Fin n => t j ^ (i : ℕ)) n := by
  intro s hs
  rw [linearIndepOn_iff]
  intro l hl hcomb
  have hsupp : ∀ r ∉ s, l r = 0 := fun r hr =>
    Finsupp.notMem_support_iff.mp fun h => hr ((Finsupp.mem_supported K l).mp hl h)
  rw [Finsupp.linearCombination_apply_of_mem_supported K hl] at hcomb
  set e : Fin s.card ≃ s := s.equivFin.symm with he
  have hf : Function.Injective (fun a : Fin s.card => t (e a)) :=
    fun a b hab => e.injective (Subtype.ext (ht hab))
  have hv : (fun a : Fin s.card => l (e a)) = 0 := by
    apply Matrix.eq_zero_of_forall_pow_sum_mul_pow_eq_zero hf
    intro i
    have h1 := congrFun hcomb (Fin.castLE hs i)
    rw [Finset.sum_apply] at h1
    simp only [Pi.smul_apply, smul_eq_mul, Fin.val_castLE, Pi.zero_apply] at h1
    rw [← h1, ← Finset.sum_coe_sort s]
    exact Equiv.sum_comp e (fun x : s => l x * t x ^ (i : ℕ))
  ext j
  by_cases hj : j ∈ s
  · have := congrFun hv (e.symm ⟨j, hj⟩)
    simpa using this
  · simpa using hsupp j hj

/-- Existence of `m` vectors in `EuclideanSpace ℝ (Fin n)` with Kruskal rank at least `n`. -/
theorem exists_euclidean_krankGE (m n : ℕ) :
    ∃ w : Fin m → EuclideanSpace ℝ (Fin n), KRankGE ℝ w n := by
  have ht : Function.Injective (fun j : Fin m => (j : ℝ)) :=
    fun a b h => Fin.ext (by simpa using h)
  exact ⟨_, (vandermonde_krankGE ℝ (fun j : Fin m => (j : ℝ)) ht (n := n)).map
    (WithLp.linearEquiv 2 ℝ (Fin n → ℝ)).symm.toLinearMap (LinearEquiv.ker _)⟩

end KruskalRankBounds

section TensorRank

/-- Under Kruskal's condition, a real 3-tensor `T` is a restriction of `diagTensor3 q` only if `R ≤ q`. -/
theorem le_of_localRestrict3_diagTensor3 {m₁ m₂ m₃ R : ℕ} {a : Fin R → Fin m₁ → ℝ}
    {b : Fin R → Fin m₂ → ℝ} {c : Fin R → Fin m₃ → ℝ} {kA kB kC : ℕ}
    (hA : KRankGE ℝ a kA) (hB : KRankGE ℝ b kB) (hC : KRankGE ℝ c kC)
    (hkA : kA ≤ R) (hkB : kB ≤ R) (hkC : kC ≤ R) (hK : 2 * R + 2 ≤ kA + kB + kC)
    {T : Tensor3 m₁ m₂ m₃} (hT : ∀ x y z, T x y z = ∑ r, a r x * b r y * c r z) {q : ℕ}
    (hq : LocalRestrict3 T (diagTensor3 q)) : R ≤ q := by
  obtain ⟨A', B', C', hT'⟩ := hq
  refine kruskal_le_of_decomposition ℝ hA hB hC hkA hkB hkC hK (fun j i => A' i j)
    (fun j i => B' i j) (fun j i => C' i j) (sum_dual_triple_eq_of_coord_eq fun x y z => ?_)
  rw [← hT x y z, hT', applyLocal3_diagTensor3]

/-- Exact Strassen-restriction tensor rank under Kruskal's condition. -/
theorem kruskal_tensor_rank_exact {m₁ m₂ m₃ R : ℕ} (A : Matrix (Fin m₁) (Fin R) ℝ)
    (B : Matrix (Fin m₂) (Fin R) ℝ) (C : Matrix (Fin m₃) (Fin R) ℝ) {kA kB kC : ℕ}
    (hA : KRankGE ℝ (fun j i => A i j) kA) (hB : KRankGE ℝ (fun j i => B i j) kB)
    (hC : KRankGE ℝ (fun j i => C i j) kC) (hkA : kA ≤ R) (hkB : kB ≤ R) (hkC : kC ≤ R)
    (hK : 2 * R + 2 ≤ kA + kB + kC) :
    LocalRestrict3 (applyLocal3 A B C (diagTensor3 R)) (diagTensor3 R) ∧
      ∀ q : ℕ, LocalRestrict3 (applyLocal3 A B C (diagTensor3 R)) (diagTensor3 q) → R ≤ q :=
  ⟨⟨A, B, C, rfl⟩, fun _ hq => le_of_localRestrict3_diagTensor3 hA hB hC hkA hkB hkC hK
    (fun x y z => applyLocal3_diagTensor3 A B C x y z) hq⟩

/-- Kruskal uniqueness in `applyLocal3` coordinate form. -/
theorem kruskal_uniqueness_applyLocal3 {m₁ m₂ m₃ R : ℕ} (A A' : Matrix (Fin m₁) (Fin R) ℝ)
    (B B' : Matrix (Fin m₂) (Fin R) ℝ) (C C' : Matrix (Fin m₃) (Fin R) ℝ) {kA kB kC : ℕ}
    (hA : KRankGE ℝ (fun j i => A i j) kA) (hB : KRankGE ℝ (fun j i => B i j) kB)
    (hC : KRankGE ℝ (fun j i => C i j) kC) (hkA : kA ≤ R) (hkB : kB ≤ R) (hkC : kC ≤ R)
    (hK : 2 * R + 2 ≤ kA + kB + kC)
    (hT : applyLocal3 A B C (diagTensor3 R) = applyLocal3 A' B' C' (diagTensor3 R)) :
    ∃ (σ : Equiv.Perm (Fin R)) (α β γ : Fin R → ℝ), (∀ j, α j * β j * γ j = 1) ∧
      (∀ i j, A' i j = α j * A i (σ j)) ∧ (∀ i j, B' i j = β j * B i (σ j)) ∧
      (∀ i j, C' i j = γ j * C i (σ j)) := by
  have hCP : CPEq ℝ (fun j i => A i j) (fun j i => A' i j) (fun j i => B i j)
      (fun j i => B' i j) (fun j i => C i j) (fun j i => C' i j) :=
    sum_dual_triple_eq_of_coord_eq fun x y z => by
      rw [← applyLocal3_diagTensor3, ← applyLocal3_diagTensor3, hT]
  obtain ⟨σ, α, β, γ, hαβγ, ha, hb, hc⟩ := kruskal_uniqueness ℝ hA hB hC hkA hkB hkC hK hCP
  exact ⟨σ, α, β, γ, hαβγ, fun i j => congrFun (ha j) i, fun i j => congrFun (hb j) i,
    fun i j => congrFun (hc j) i⟩

/-- Rank lower bound for the asymmetric SwiGLU cubic 3-tensor under Kruskal's condition. -/
theorem swigluCubicTensor3_rank_ge_of_krank {r d : ℕ} (w u : Fin r → Fin d → ℝ) (c : Fin r → ℝ)
    (hc : ∀ j, c j ≠ 0) {kw ku : ℕ} (hw : KRankGE ℝ w kw) (hu : KRankGE ℝ u ku) (hkw : kw ≤ r)
    (hku : ku ≤ r) (hK : 2 * r + 2 ≤ 2 * kw + ku) (q : ℕ)
    (hq : LocalRestrict3 (swigluCubicTensor3 w u c) (diagTensor3 q)) : r ≤ q :=
  le_of_localRestrict3_diagTensor3 hw hw (hu.smul hc) hkw hkw hku (by omega)
    (fun x y z => by
      simp only [swigluCubicTensor3, Pi.smul_apply, smul_eq_mul]
      exact Finset.sum_congr rfl fun j _ => by ring) hq

/-- Exact tensor rank of the asymmetric SwiGLU cubic 3-tensor. -/
theorem swigluCubicTensor3_rank_exact_of_krank {r d : ℕ} (w u : Fin r → Fin d → ℝ)
    (c : Fin r → ℝ) (hc : ∀ j, c j ≠ 0) {kw ku : ℕ} (hw : KRankGE ℝ w kw)
    (hu : KRankGE ℝ u ku) (hkw : kw ≤ r) (hku : ku ≤ r) (hK : 2 * r + 2 ≤ 2 * kw + ku) :
    LocalRestrict3 (swigluCubicTensor3 w u c) (diagTensor3 r) ∧
      ∀ q : ℕ, LocalRestrict3 (swigluCubicTensor3 w u c) (diagTensor3 q) → r ≤ q :=
  ⟨swiglu_cubic_tensor3_as_diagonal_restriction w u c,
    fun q hq => swigluCubicTensor3_rank_ge_of_krank w u c hc hw hu hkw hku hK q hq⟩

/-- Uniqueness of the asymmetric SwiGLU cubic 3-tensor under Kruskal's condition. -/
theorem swigluCubicTensor3_identifiable {r d : ℕ} {w u w' u' : Fin r → Fin d → ℝ}
    {c c' : Fin r → ℝ} (hc : ∀ j, c j ≠ 0) {kw ku : ℕ} (hw : KRankGE ℝ w kw)
    (hu : KRankGE ℝ u ku) (hkw : kw ≤ r) (hku : ku ≤ r) (hK : 2 * r + 2 ≤ 2 * kw + ku)
    (hT : swigluCubicTensor3 w u c = swigluCubicTensor3 w' u' c') :
    ∃ (σ : Equiv.Perm (Fin r)) (μ : Fin r → ℝ), (∀ j, μ j ≠ 0) ∧
      (∀ j, w' j = μ j • w (σ j)) ∧ ∀ j, (μ j ^ 2 * c' j) • u' j = c (σ j) • u (σ j) := by
  have hentry : ∀ (w u : Fin r → Fin d → ℝ) (c : Fin r → ℝ) (x y z : Fin d),
      swigluCubicTensor3 w u c x y z = ∑ j, w j x * w j y * (c j • u j) z := by
    intro w u c x y z
    simp only [swigluCubicTensor3, Pi.smul_apply, smul_eq_mul]
    exact Finset.sum_congr rfl fun j _ => by ring
  have hCP : CPEq ℝ w w' w w' (fun j => c j • u j) (fun j => c' j • u' j) :=
    sum_dual_triple_eq_of_coord_eq fun x y z => by rw [← hentry, ← hentry, hT]
  obtain ⟨σ, α, β, γ, hαβγ, ha, hb, hcu⟩ :=
    kruskal_uniqueness ℝ hw hw (hu.smul hc) hkw hkw hku (by omega) hCP
  have hw0 : ∀ j, w j ≠ 0 := hw.ne_zero (by omega)
  have hαβ : ∀ j, α j = β j := fun j =>
    smul_left_injective ℝ (hw0 (σ j)) ((ha j).symm.trans (hb j))
  refine ⟨σ, α, fun j h0 => ?_, ha, fun j => ?_⟩
  · have := hαβγ j
    rw [h0] at this
    simp at this
  · have h1 := hcu j
    have h2 : α j * β j * γ j = 1 := hαβγ j
    rw [← hαβ j] at h2
    rw [mul_smul, h1, smul_smul, pow_two, h2, one_smul]

/-- Overcomplete Vandermonde witness (`d ≤ r` and `2 * r + 2 ≤ 3 * d`, e.g. `d = 4, r = 5`). -/
theorem swigluCubicTensor3_vandermonde_rank_exact {r d : ℕ} (hdr : d ≤ r)
    (h3 : 2 * r + 2 ≤ 3 * d) (t : Fin r → ℝ) (ht : Function.Injective t) (c : Fin r → ℝ)
    (hc : ∀ j, c j ≠ 0) :
    LocalRestrict3 (swigluCubicTensor3 (fun (j : Fin r) (i : Fin d) => t j ^ (i : ℕ))
        (fun (j : Fin r) (i : Fin d) => t j ^ (i : ℕ)) c) (diagTensor3 r) ∧
      ∀ q : ℕ, LocalRestrict3 (swigluCubicTensor3 (fun (j : Fin r) (i : Fin d) => t j ^ (i : ℕ))
        (fun (j : Fin r) (i : Fin d) => t j ^ (i : ℕ)) c) (diagTensor3 q) → r ≤ q :=
  swigluCubicTensor3_rank_exact_of_krank _ _ c hc (vandermonde_krankGE ℝ t ht)
    (vandermonde_krankGE ℝ t ht) hdr hdr (by omega)

end TensorRank

section KhatriRao

open scoped Matrix

/-- Kruskal rank of a Khatri–Rao product (Sidiropoulos–Bro). -/
theorem khatriRao_krankGE {d₁ d₂ k κA κB : ℕ} (A : Matrix (Fin d₁) (Fin k) ℝ)
    (B : Matrix (Fin d₂) (Fin k) ℝ) (hA : KRankGE ℝ (fun j i => A i j) κA)
    (hB : KRankGE ℝ (fun j i => B i j) κB) (hA1 : 1 ≤ κA) (hB1 : 1 ≤ κB) :
    KRankGE ℝ (fun j : Fin k => fun pq : Fin d₁ × Fin d₂ => khatriRao A B pq j)
      (min (κA + κB - 1) k) := by
  intro s hs
  have hs' : s.card ≤ κA + κB - 1 := hs.trans (min_le_left _ _)
  rw [linearIndepOn_iff]
  intro l hl hcomb
  have hsupp : ∀ r ∉ s, l r = 0 := fun r hr =>
    Finsupp.notMem_support_iff.mp fun h => hr ((Finsupp.mem_supported ℝ l).mp hl h)
  rw [Finsupp.linearCombination_apply_of_mem_supported ℝ hl] at hcomb
  have hcoord : ∀ p q, ∑ j, l j * A p j * B q j = 0 := by
    intro p q
    have h1 := congrFun hcomb (p, q)
    rw [Finset.sum_apply] at h1
    simp only [Pi.smul_apply, khatriRao_apply, smul_eq_mul, Pi.zero_apply] at h1
    rw [← h1, ← Finset.sum_subset (Finset.subset_univ s) (fun j _ hj => by simp [hsupp j hj])]
    exact Finset.sum_congr rfl fun j _ => by ring
  have hz : (fun j => l j) = 0 :=
    cp_coeff_eq_zero_of_krank_of_support ℝ hA hB hA1 hB1 (fun j => l j) s hsupp (by omega)
      (fun φ ψ => by
        rw [sum_dual_pair_eq_coord]
        simp only [hcoord, zero_mul, Finset.sum_const_zero])
  ext j
  exact congrFun hz j

/-- Existence of a left inverse for `khatriRao A B` whenever `k + 1 ≤ κA + κB`. -/
theorem exists_khatriRao_leftInverse_of_krank {d₁ d₂ k κA κB : ℕ}
    (A : Matrix (Fin d₁) (Fin k) ℝ) (B : Matrix (Fin d₂) (Fin k) ℝ)
    (hA : KRankGE ℝ (fun j i => A i j) κA) (hB : KRankGE ℝ (fun j i => B i j) κB)
    (hA1 : 1 ≤ κA) (hB1 : 1 ≤ κB) (hk : k + 1 ≤ κA + κB) :
    ∃ L : Matrix (Fin k) (Fin d₁ × Fin d₂) ℝ, L * khatriRao A B = 1 := by
  have hli : LinearIndependent ℝ (khatriRao A B).col := by
    have h := khatriRao_krankGE A B hA hB hA1 hB1 Finset.univ
      (by rw [Finset.card_univ, Fintype.card_fin]; exact le_min (by omega) le_rfl)
    rw [Finset.coe_univ] at h
    exact linearIndepOn_univ_iff.mp h
  have hker : LinearMap.ker (Matrix.mulVecLin (khatriRao A B)) = ⊥ :=
    LinearMap.ker_eq_bot.mpr (Matrix.mulVec_injective_iff.mpr hli)
  obtain ⟨g, hg⟩ := LinearMap.exists_leftInverse_of_injective _ hker
  refine ⟨LinearMap.toMatrix' g, ?_⟩
  have h1 := congrArg LinearMap.toMatrix' hg
  rwa [LinearMap.toMatrix'_comp, LinearMap.toMatrix'_id, ← Matrix.toLin'_apply',
    LinearMap.toMatrix'_toLin'] at h1

/-- Overcomplete Khatri–Rao Jennrich atom uniqueness derived from a Kruskal-rank bound `k + 1 ≤ 2κ`. -/
theorem khatriRao_jennrich_unique_atom_of_krank {d k κ : ℕ} (A : Matrix (Fin d) (Fin k) ℝ)
    (hA : KRankGE ℝ (fun j i => A i j) κ) (hk : k + 1 ≤ 2 * κ) (ρ : Fin k → ℝ)
    (hdist : Function.Injective ρ) {w : Fin k → ℝ} (hw : w ≠ 0) {μ : ℝ}
    (heig : Matrix.diagonal ρ *ᵥ w = μ • w) :
    ∃! i₀ : Fin k, ∃ c : ℝ, c ≠ 0 ∧
      khatriRao A A *ᵥ w = c • (fun pq : Fin d × Fin d => A pq.1 i₀ * A pq.2 i₀) := by
  obtain ⟨LA, hLA⟩ :=
    exists_khatriRao_leftInverse_of_krank A A hA hA (by omega) (by omega) (by omega)
  exact khatriRao_jennrich_overcomplete_unique_atom A LA hLA ρ hdist hw heig

/-- Overcomplete Vandermonde Khatri–Rao left-invertibility up to `k ≤ 2 * d - 1`. -/
theorem exists_khatriRao_vandermonde_leftInverse {d k : ℕ} (hk : k + 1 ≤ 2 * d)
    (t : Fin k → ℝ) (ht : Function.Injective t) :
    ∃ LA : Matrix (Fin k) (Fin d × Fin d) ℝ,
      LA * khatriRao (Matrix.of fun (i : Fin d) (j : Fin k) => t j ^ (i : ℕ))
        (Matrix.of fun (i : Fin d) (j : Fin k) => t j ^ (i : ℕ)) = 1 := by
  have hV : KRankGE ℝ (fun j i => (Matrix.of fun (i : Fin d) (j : Fin k) => t j ^ (i : ℕ)) i j) d :=
    vandermonde_krankGE ℝ t ht
  exact exists_khatriRao_leftInverse_of_krank _ _ hV hV (by omega) (by omega) (by omega)

end KhatriRao

/-! ## Section 5: Tied SwiGLU Cubic/Quintic Forms, Waring Rank & Single-Readout Identifiability -/

section TiedForms

open scoped TensorProduct

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Algebraic Riesz representation on a finite-dimensional real inner-product space. -/
theorem exists_inner_eq_dual [FiniteDimensional ℝ E] (φ : Module.Dual ℝ E) :
    ∃ x : E, ∀ y, φ y = inner ℝ x y :=
  ⟨(InnerProductSpace.toDual ℝ E).symm (LinearMap.toContinuousLinearMap φ), fun y => by
    rw [InnerProductSpace.toDual_symm_apply]
    rfl⟩

private theorem polarize_cubic {ι : Type*} [Fintype ι] (lam : ι → ℝ) (w : ι → E) (x y z : E) :
    6 * ∑ j, lam j * inner ℝ (w j) x * inner ℝ (w j) y * inner ℝ (w j) z =
      (∑ j, lam j * inner ℝ (w j) (x + y + z) ^ 2 * inner ℝ (w j) (x + y + z)) -
      (∑ j, lam j * inner ℝ (w j) (x + y) ^ 2 * inner ℝ (w j) (x + y)) -
      (∑ j, lam j * inner ℝ (w j) (x + z) ^ 2 * inner ℝ (w j) (x + z)) -
      (∑ j, lam j * inner ℝ (w j) (y + z) ^ 2 * inner ℝ (w j) (y + z)) +
      (∑ j, lam j * inner ℝ (w j) x ^ 2 * inner ℝ (w j) x) +
      (∑ j, lam j * inner ℝ (w j) y ^ 2 * inner ℝ (w j) y) +
      (∑ j, lam j * inner ℝ (w j) z ^ 2 * inner ℝ (w j) z) := by
  simp only [inner_add_right]
  rw [Finset.mul_sum, ← Finset.sum_sub_distrib, ← Finset.sum_sub_distrib,
    ← Finset.sum_sub_distrib, ← Finset.sum_add_distrib, ← Finset.sum_add_distrib,
    ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun j _ => ?_
  ring

/-- Polarization of cubic power sums. -/
theorem sum_trilinear_eq_of_sum_cube_eq {ι κ : Type*} [Fintype ι] [Fintype κ]
    (lam : ι → ℝ) (w : ι → E) (lam' : κ → ℝ) (w' : κ → E)
    (h : ∀ x : E, ∑ j, lam j * inner ℝ (w j) x ^ 2 * inner ℝ (w j) x =
      ∑ j, lam' j * inner ℝ (w' j) x ^ 2 * inner ℝ (w' j) x) (x y z : E) :
    ∑ j, lam j * inner ℝ (w j) x * inner ℝ (w j) y * inner ℝ (w j) z =
      ∑ j, lam' j * inner ℝ (w' j) x * inner ℝ (w' j) y * inner ℝ (w' j) z := by
  have h6 := polarize_cubic lam w x y z
  rw [h, h, h, h, h, h, h, ← polarize_cubic lam' w' x y z] at h6
  linarith

/-- Equal cubic power sums induce equal functional evaluations of `∑ (lam j • w j) ⊗ w j ⊗ w j`. -/
theorem sum_dual_triple_eq_of_sum_cube_eq [FiniteDimensional ℝ E] {ι κ : Type*} [Fintype ι]
    [Fintype κ] (lam : ι → ℝ) (w : ι → E) (lam' : κ → ℝ) (w' : κ → E)
    (h : ∀ x : E, ∑ j, lam j * inner ℝ (w j) x ^ 2 * inner ℝ (w j) x =
      ∑ j, lam' j * inner ℝ (w' j) x ^ 2 * inner ℝ (w' j) x)
    (φ ψ χ : Module.Dual ℝ E) :
    ∑ j, φ (lam j • w j) * ψ (w j) * χ (w j) = ∑ j, φ (lam' j • w' j) * ψ (w' j) * χ (w' j) := by
  obtain ⟨x, hx⟩ := exists_inner_eq_dual φ
  obtain ⟨y, hy⟩ := exists_inner_eq_dual ψ
  obtain ⟨z, hz⟩ := exists_inner_eq_dual χ
  have e : ∀ (μ : ℝ) (u : E), φ (μ • u) * ψ u * χ u =
      μ * inner ℝ u x * inner ℝ u y * inner ℝ u z := by
    intro μ u
    rw [hx, hy, hz, real_inner_smul_right, real_inner_comm u x, real_inner_comm u y,
      real_inner_comm u z]
  simp only [e]
  exact sum_trilinear_eq_of_sum_cube_eq lam w lam' w' h x y z

/-- Equal cubic power sums give `CPEq` for `(lam • w, w, w)`. -/
theorem cpEq_of_sum_cube_eq [FiniteDimensional ℝ E] {m : ℕ} (lam lam' : Fin m → ℝ)
    (w w' : Fin m → E)
    (h : ∀ x : E, ∑ j, lam j * inner ℝ (w j) x ^ 2 * inner ℝ (w j) x =
      ∑ j, lam' j * inner ℝ (w' j) x ^ 2 * inner ℝ (w' j) x) :
    CPEq ℝ (fun j => lam j • w j) (fun j => lam' j • w' j) w w' w w' :=
  fun φ ψ χ => sum_dual_triple_eq_of_sum_cube_eq lam w lam' w' h φ ψ χ

/-- Tied SwiGLU identifiability from the cubic form under `2 * m + 2 ≤ 3 * k`. -/
theorem tied_swiglu_cubic_identifiable [FiniteDimensional ℝ E] {m k : ℕ}
    {w w' d d' : Fin m → E} {v : E} (hd : ∀ j, inner ℝ v (d j) ≠ 0) (hw : KRankGE ℝ w k)
    (hkm : k ≤ m) (h3 : 2 * m + 2 ≤ 3 * k)
    (hcubic : ∀ x : E, swigluCubicForm Finset.univ w w d v x =
      swigluCubicForm Finset.univ w' w' d' v x) :
    ∃ (σ : Equiv.Perm (Fin m)) (μ : Fin m → ℝ), (∀ j, μ j ≠ 0) ∧
      (∀ j, w' j = μ j • w (σ j)) ∧ (∀ j, μ j ^ 3 * inner ℝ v (d' j) = inner ℝ v (d (σ j))) := by
  have hP : ∀ x : E, ∑ j, inner ℝ v (d j) * inner ℝ (w j) x ^ 2 * inner ℝ (w j) x =
      ∑ j, inner ℝ v (d' j) * inner ℝ (w' j) x ^ 2 * inner ℝ (w' j) x := by
    intro x
    have h := hcubic x
    simp only [swigluCubicForm] at h
    linarith
  have hCP := cpEq_of_sum_cube_eq (fun j => inner ℝ v (d j)) (fun j => inner ℝ v (d' j)) w w' hP
  obtain ⟨σ, α, β, γ, hαβγ, ha, hb, hc⟩ :=
    kruskal_uniqueness ℝ (hw.smul hd) hw hw hkm hkm hkm (by omega) hCP
  have hw0 : ∀ j, w j ≠ 0 := hw.ne_zero (by omega)
  have hβγ : ∀ j, β j = γ j := fun j =>
    smul_left_injective ℝ (hw0 (σ j)) ((hb j).symm.trans (hc j))
  refine ⟨σ, β, fun j h0 => ?_, hb, fun j => ?_⟩
  · have := hαβγ j
    rw [h0] at this
    simp at this
  · have h1 : inner ℝ v (d' j) * β j = α j * inner ℝ v (d (σ j)) := by
      have := ha j
      rw [hb j, smul_smul, smul_smul] at this
      exact smul_left_injective ℝ (hw0 (σ j)) this
    have h2 : α j * β j * β j = 1 := by
      have := hαβγ j
      rwa [← hβγ j] at this
    linear_combination (β j) ^ 2 * h1 + inner ℝ v (d (σ j)) * h2

/-- Gauge invariance of the tied cubic form under `(w, d) ↦ (μ • w ∘ σ, d')` with `μ³ ⟨v, d'⟩ = ⟨v, d ∘ σ⟩`. -/
theorem swigluCubicForm_tied_perm_smul {m : ℕ} (w d d' : Fin m → E) (v : E)
    (σ : Equiv.Perm (Fin m)) (μ : Fin m → ℝ)
    (hμ : ∀ j, μ j ^ 3 * inner ℝ v (d' j) = inner ℝ v (d (σ j))) (x : E) :
    swigluCubicForm Finset.univ (fun j => μ j • w (σ j)) (fun j => μ j • w (σ j)) d' v x =
      swigluCubicForm Finset.univ w w d v x := by
  simp only [swigluCubicForm]
  congr 1
  rw [← Equiv.sum_comp σ (fun j => inner ℝ v (d j) * inner ℝ (w j) x ^ 2 * inner ℝ (w j) x)]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_left, ← hμ j]
  ring

/-- Exact `iff` characterization of equal tied SwiGLU cubic forms under `2 * m + 2 ≤ 3 * k`. -/
theorem tied_swiglu_cubic_eq_iff [FiniteDimensional ℝ E] {m k : ℕ} {w w' d d' : Fin m → E}
    {v : E} (hd : ∀ j, inner ℝ v (d j) ≠ 0) (hw : KRankGE ℝ w k) (hkm : k ≤ m)
    (h3 : 2 * m + 2 ≤ 3 * k) :
    (∀ x : E, swigluCubicForm Finset.univ w w d v x =
      swigluCubicForm Finset.univ w' w' d' v x) ↔
      ∃ (σ : Equiv.Perm (Fin m)) (μ : Fin m → ℝ), (∀ j, μ j ≠ 0) ∧
        (∀ j, w' j = μ j • w (σ j)) ∧
        (∀ j, μ j ^ 3 * inner ℝ v (d' j) = inner ℝ v (d (σ j))) := by
  refine ⟨tied_swiglu_cubic_identifiable hd hw hkm h3, ?_⟩
  rintro ⟨σ, μ, -, hw', hμ⟩ x
  have : w' = fun j => μ j • w (σ j) := funext hw'
  subst this
  exact (swigluCubicForm_tied_perm_smul w d d' v σ μ hμ x).symm

/-- Boundary witness: dropping Kruskal rank to `1` breaks `tied_swiglu_cubic_identifiable`. -/
theorem tied_swiglu_cubic_krank_one_witness :
    ∃ (w d d' : Fin 2 → ℝ) (v : ℝ), (∀ j, inner ℝ v (d j) ≠ 0) ∧ KRankGE ℝ w 1 ∧
      (∀ x : ℝ, swigluCubicForm Finset.univ w w d v x = swigluCubicForm Finset.univ w w d' v x) ∧
      ¬ ∃ (σ : Equiv.Perm (Fin 2)) (μ : Fin 2 → ℝ), (∀ j, μ j ≠ 0) ∧
        (∀ j, w j = μ j • w (σ j)) ∧ (∀ j, μ j ^ 3 * inner ℝ v (d' j) = inner ℝ v (d (σ j))) := by
  refine ⟨fun _ => 1, fun _ => 1, ![3, -1], 1, fun j => by simp,
    krankGE_one_iff.mpr fun _ => one_ne_zero, fun x => ?_, ?_⟩
  · simp only [swigluCubicForm, Fin.sum_univ_two, RCLike.inner_apply, conj_trivial,
      Matrix.cons_val_zero, Matrix.cons_val_one]
    ring
  · rintro ⟨σ, μ, -, hw, hμ⟩
    have h1 : μ 0 = 1 := by
      have := hw 0
      simp only [smul_eq_mul, mul_one] at this
      exact this.symm
    have := hμ 0
    simp only [RCLike.inner_apply, conj_trivial, h1, Matrix.cons_val_zero] at this
    norm_num at this

/-- Waring-type lower bound on the length of a real cubic power-sum representation. -/
theorem cubic_power_sum_length_ge [FiniteDimensional ℝ E] {m k : ℕ} {lam : Fin m → ℝ}
    {w : Fin m → E} (hlam : ∀ j, lam j ≠ 0) (hw : KRankGE ℝ w k) (hkm : k ≤ m)
    (h3 : 2 * m + 2 ≤ 3 * k) {q : ℕ} (lam' : Fin q → ℝ) (w' : Fin q → E)
    (h : ∀ x : E, ∑ j, lam j * inner ℝ (w j) x ^ 3 = ∑ i, lam' i * inner ℝ (w' i) x ^ 3) :
    m ≤ q := by
  have h' : ∀ x : E, ∑ j, lam j * inner ℝ (w j) x ^ 2 * inner ℝ (w j) x =
      ∑ i, lam' i * inner ℝ (w' i) x ^ 2 * inner ℝ (w' i) x := by
    intro x
    calc ∑ j, lam j * inner ℝ (w j) x ^ 2 * inner ℝ (w j) x
        = ∑ j, lam j * inner ℝ (w j) x ^ 3 := Finset.sum_congr rfl fun j _ => by ring
      _ = ∑ i, lam' i * inner ℝ (w' i) x ^ 3 := h x
      _ = ∑ i, lam' i * inner ℝ (w' i) x ^ 2 * inner ℝ (w' i) x :=
          Finset.sum_congr rfl fun i _ => by ring
  exact kruskal_le_of_decomposition ℝ (hw.smul hlam) hw hw hkm hkm hkm (by omega)
    (fun i => lam' i • w' i) w' w' (sum_dual_triple_eq_of_sum_cube_eq lam w lam' w' h')

/-- Exact real Waring rank `m` for cubic power sums under `2 * m + 2 ≤ 3 * k`. -/
theorem cubic_power_sum_isLeast_length [FiniteDimensional ℝ E] {m k : ℕ} {lam : Fin m → ℝ}
    {w : Fin m → E} (hlam : ∀ j, lam j ≠ 0) (hw : KRankGE ℝ w k) (hkm : k ≤ m)
    (h3 : 2 * m + 2 ≤ 3 * k) :
    IsLeast {q : ℕ | ∃ (lam' : Fin q → ℝ) (w' : Fin q → E), ∀ x : E,
      ∑ j, lam j * inner ℝ (w j) x ^ 3 = ∑ i, lam' i * inner ℝ (w' i) x ^ 3} m :=
  ⟨⟨lam, w, fun _ => rfl⟩, fun _ ⟨lam', w', h⟩ =>
    cubic_power_sum_length_ge hlam hw hkm h3 lam' w' h⟩

private def fdiff (F : E → ℝ) (y : E) : E → ℝ := fun x => F (x + y) - F x

private theorem polarize_quintic {ι : Type*} [Fintype ι] (lam : ι → ℝ) (w : ι → E)
    (x₁ x₂ x₃ x₄ x₅ : E) :
    120 * ∑ j, lam j * inner ℝ (w j) x₁ * inner ℝ (w j) x₂ * inner ℝ (w j) x₃ *
        inner ℝ (w j) x₄ * inner ℝ (w j) x₅ =
      fdiff (fdiff (fdiff (fdiff (fdiff (fun x => ∑ j, lam j * inner ℝ (w j) x ^ 5) x₁) x₂) x₃)
        x₄) x₅ 0 := by
  simp only [fdiff, ← Finset.sum_sub_distrib]
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  simp only [inner_add_right, inner_zero_right]
  ring

/-- Polarization of quintic power sums via 5th iterated finite differences. -/
theorem sum_five_linear_eq_of_sum_quintic_eq {ι κ : Type*} [Fintype ι] [Fintype κ]
    (lam : ι → ℝ) (w : ι → E) (lam' : κ → ℝ) (w' : κ → E)
    (h : ∀ x : E, ∑ j, lam j * inner ℝ (w j) x ^ 5 = ∑ j, lam' j * inner ℝ (w' j) x ^ 5)
    (x₁ x₂ x₃ x₄ x₅ : E) :
    ∑ j, lam j * inner ℝ (w j) x₁ * inner ℝ (w j) x₂ * inner ℝ (w j) x₃ * inner ℝ (w j) x₄ *
        inner ℝ (w j) x₅ =
      ∑ j, lam' j * inner ℝ (w' j) x₁ * inner ℝ (w' j) x₂ * inner ℝ (w' j) x₃ *
        inner ℝ (w' j) x₄ * inner ℝ (w' j) x₅ := by
  have h120 := polarize_quintic lam w x₁ x₂ x₃ x₄ x₅
  rw [show (fun x => ∑ j, lam j * inner ℝ (w j) x ^ 5) =
      (fun x => ∑ j, lam' j * inner ℝ (w' j) x ^ 5) from funext h,
    ← polarize_quintic lam' w' x₁ x₂ x₃ x₄ x₅] at h120
  linarith

/-- Equal quintic power sums give equal functional evaluations on `(E ⊗ E, E ⊗ E, E)`. -/
theorem sum_dual_triple_eq_of_sum_quintic_eq [FiniteDimensional ℝ E] {ι κ : Type*} [Fintype ι]
    [Fintype κ] (lam : ι → ℝ) (w : ι → E) (lam' : κ → ℝ) (w' : κ → E)
    (h : ∀ x : E, ∑ j, lam j * inner ℝ (w j) x ^ 5 = ∑ j, lam' j * inner ℝ (w' j) x ^ 5)
    (Φ Ψ : Module.Dual ℝ (E ⊗[ℝ] E)) (χ : Module.Dual ℝ E) :
    ∑ j, Φ (lam j • w j ⊗ₜ[ℝ] w j) * Ψ (w j ⊗ₜ[ℝ] w j) * χ (w j) =
      ∑ j, Φ (lam' j • w' j ⊗ₜ[ℝ] w' j) * Ψ (w' j ⊗ₜ[ℝ] w' j) * χ (w' j) := by
  obtain ⟨z₅, hz₅⟩ := exists_inner_eq_dual χ
  revert Ψ
  refine dual_tensorProduct_induction (P := fun Φ => ∀ Ψ : Module.Dual ℝ (E ⊗[ℝ] E),
    ∑ j, Φ (lam j • w j ⊗ₜ[ℝ] w j) * Ψ (w j ⊗ₜ[ℝ] w j) * χ (w j) =
      ∑ j, Φ (lam' j • w' j ⊗ₜ[ℝ] w' j) * Ψ (w' j ⊗ₜ[ℝ] w' j) * χ (w' j)) ?_ ?_ ?_ Φ
  · intro Ψ
    simp
  · intro Φ Φ' h1 h2 Ψ
    simp only [LinearMap.add_apply, add_mul, Finset.sum_add_distrib, h1 Ψ, h2 Ψ]
  · intro φ₁ φ₂ Ψ
    refine dual_tensorProduct_induction (P := fun Ψ =>
      ∑ j, TensorProduct.dualDistrib ℝ E E (φ₁ ⊗ₜ φ₂) (lam j • w j ⊗ₜ[ℝ] w j) *
          Ψ (w j ⊗ₜ[ℝ] w j) * χ (w j) =
        ∑ j, TensorProduct.dualDistrib ℝ E E (φ₁ ⊗ₜ φ₂) (lam' j • w' j ⊗ₜ[ℝ] w' j) *
          Ψ (w' j ⊗ₜ[ℝ] w' j) * χ (w' j)) ?_ ?_ ?_ Ψ
    · simp
    · intro Ψ Ψ' h1 h2
      simp only [LinearMap.add_apply, mul_add, add_mul, Finset.sum_add_distrib, h1, h2]
    · intro ψ₁ ψ₂
      obtain ⟨z₁, hz₁⟩ := exists_inner_eq_dual φ₁
      obtain ⟨z₂, hz₂⟩ := exists_inner_eq_dual φ₂
      obtain ⟨z₃, hz₃⟩ := exists_inner_eq_dual ψ₁
      obtain ⟨z₄, hz₄⟩ := exists_inner_eq_dual ψ₂
      have e : ∀ (μ : ℝ) (u : E),
          TensorProduct.dualDistrib ℝ E E (φ₁ ⊗ₜ φ₂) (μ • u ⊗ₜ[ℝ] u) *
            TensorProduct.dualDistrib ℝ E E (ψ₁ ⊗ₜ ψ₂) (u ⊗ₜ[ℝ] u) * χ u =
          μ * inner ℝ u z₁ * inner ℝ u z₂ * inner ℝ u z₃ * inner ℝ u z₄ * inner ℝ u z₅ := by
        intro μ u
        rw [map_smul, TensorProduct.dualDistrib_apply, TensorProduct.dualDistrib_apply, hz₁, hz₂,
          hz₃, hz₄, hz₅, real_inner_comm u z₁, real_inner_comm u z₂, real_inner_comm u z₃,
          real_inner_comm u z₄, real_inner_comm u z₅, smul_eq_mul]
        ring
      simp only [e]
      exact sum_five_linear_eq_of_sum_quintic_eq lam w lam' w' h z₁ z₂ z₃ z₄ z₅

/-- Equal quintic power sums give `CPEq` on `(E ⊗ E, E ⊗ E, E)`. -/
theorem cpEq_of_sum_quintic_eq [FiniteDimensional ℝ E] {m : ℕ} (lam lam' : Fin m → ℝ)
    (w w' : Fin m → E)
    (h : ∀ x : E, ∑ j, lam j * inner ℝ (w j) x ^ 5 = ∑ j, lam' j * inner ℝ (w' j) x ^ 5) :
    CPEq ℝ (fun j => lam j • w j ⊗ₜ[ℝ] w j) (fun j => lam' j • w' j ⊗ₜ[ℝ] w' j)
      (fun j => w j ⊗ₜ[ℝ] w j) (fun j => w' j ⊗ₜ[ℝ] w' j) w w' :=
  fun Φ Ψ χ => sum_dual_triple_eq_of_sum_quintic_eq lam w lam' w' h Φ Ψ χ

/-- Identifiability from quintic power sums up to `m ≤ 2 * k - 1`. -/
theorem quintic_power_sum_identifiable [FiniteDimensional ℝ E] {m k : ℕ} {w w' : Fin m → E}
    {lam lam' : Fin m → ℝ} (hlam : ∀ j, lam j ≠ 0) (hw : KRankGE ℝ w k) (hk2 : 2 ≤ k)
    (hkm : k ≤ m) (hm : m + 1 ≤ 2 * k)
    (h : ∀ x : E, ∑ j, lam j * inner ℝ (w j) x ^ 5 = ∑ j, lam' j * inner ℝ (w' j) x ^ 5) :
    ∃ (σ : Equiv.Perm (Fin m)) (μ : Fin m → ℝ), (∀ j, μ j ≠ 0) ∧
      (∀ j, w' j = μ j • w (σ j)) ∧ (∀ j, μ j ^ 5 * lam' j = lam (σ j)) := by
  have hww : KRankGE ℝ (fun j => w j ⊗ₜ[ℝ] w j) m :=
    (hw.tmul hw (by omega) (by omega)).mono (by omega)
  obtain ⟨σ, α, β, γ, hαβγ, ha, hb, hc⟩ :=
    kruskal_uniqueness ℝ (hww.smul hlam) hww hw le_rfl le_rfl hkm (by omega)
      (cpEq_of_sum_quintic_eq lam lam' w w' h)
  have hww0 : ∀ j, w j ⊗ₜ[ℝ] w j ≠ 0 := hww.ne_zero (by omega)
  have hβ : ∀ j, γ j * γ j = β j := by
    intro j
    have h1 := hb j
    rw [hc j, TensorProduct.smul_tmul_smul] at h1
    exact smul_left_injective ℝ (hww0 (σ j)) h1
  refine ⟨σ, γ, fun j h0 => ?_, hc, fun j => ?_⟩
  · have := hαβγ j
    rw [h0] at this
    simp at this
  · have h1 : lam' j * (γ j * γ j) = α j * lam (σ j) := by
      have := ha j
      rw [hc j, TensorProduct.smul_tmul_smul, smul_smul, smul_smul] at this
      exact smul_left_injective ℝ (hww0 (σ j)) this
    have h2 : α j * (γ j * γ j) * γ j = 1 := by
      rw [hβ j]
      exact hαβγ j
    linear_combination (γ j) ^ 3 * h1 + lam (σ j) * h2

/-- Equal tied quintic forms give equal quintic power sums. -/
theorem sum_pow_five_eq_of_quinticForm_eq {m : ℕ} {w w' d d' : Fin m → E} {v x : E}
    (h : swigluQuinticForm Finset.univ w w d v x = swigluQuinticForm Finset.univ w' w' d' v x) :
    ∑ j, inner ℝ v (d j) * inner ℝ (w j) x ^ 5 = ∑ j, inner ℝ v (d' j) * inner ℝ (w' j) x ^ 5 := by
  simp only [swigluQuinticForm] at h
  have e1 : ∑ j, inner ℝ v (d j) * inner ℝ (w j) x ^ 4 * inner ℝ (w j) x =
      ∑ j, inner ℝ v (d j) * inner ℝ (w j) x ^ 5 :=
    Finset.sum_congr rfl fun j _ => by ring
  have e2 : ∑ j, inner ℝ v (d' j) * inner ℝ (w' j) x ^ 4 * inner ℝ (w' j) x =
      ∑ j, inner ℝ v (d' j) * inner ℝ (w' j) x ^ 5 :=
    Finset.sum_congr rfl fun j _ => by ring
  rw [e1, e2] at h
  linarith

/-- Tied SwiGLU identifiability from the quintic form up to `m ≤ 2 * k - 1`. -/
theorem tied_swiglu_quintic_identifiable [FiniteDimensional ℝ E] {m k : ℕ}
    {w w' d d' : Fin m → E} {v : E} (hd : ∀ j, inner ℝ v (d j) ≠ 0) (hw : KRankGE ℝ w k)
    (hk2 : 2 ≤ k) (hkm : k ≤ m) (hm : m + 1 ≤ 2 * k)
    (hquintic : ∀ x : E, swigluQuinticForm Finset.univ w w d v x =
      swigluQuinticForm Finset.univ w' w' d' v x) :
    ∃ (σ : Equiv.Perm (Fin m)) (μ : Fin m → ℝ), (∀ j, μ j ≠ 0) ∧
      (∀ j, w' j = μ j • w (σ j)) ∧ (∀ j, μ j ^ 5 * inner ℝ v (d' j) = inner ℝ v (d (σ j))) :=
  quintic_power_sum_identifiable hd hw hk2 hkm hm fun x =>
    sum_pow_five_eq_of_quinticForm_eq (hquintic x)

/-- Waring-type lower bound on the length of a real quintic power-sum representation. -/
theorem quintic_power_sum_length_ge [FiniteDimensional ℝ E] {m k : ℕ} {lam : Fin m → ℝ}
    {w : Fin m → E} (hlam : ∀ j, lam j ≠ 0) (hw : KRankGE ℝ w k) (hk2 : 2 ≤ k) (hkm : k ≤ m)
    (hm : m + 1 ≤ 2 * k) {q : ℕ} (lam' : Fin q → ℝ) (w' : Fin q → E)
    (h : ∀ x : E, ∑ j, lam j * inner ℝ (w j) x ^ 5 = ∑ i, lam' i * inner ℝ (w' i) x ^ 5) :
    m ≤ q := by
  have hww : KRankGE ℝ (fun j => w j ⊗ₜ[ℝ] w j) m :=
    (hw.tmul hw (by omega) (by omega)).mono (by omega)
  exact kruskal_le_of_decomposition ℝ (hww.smul hlam) hww hw le_rfl le_rfl hkm (by omega)
    (fun i => lam' i • w' i ⊗ₜ[ℝ] w' i) (fun i => w' i ⊗ₜ[ℝ] w' i) w'
    (sum_dual_triple_eq_of_sum_quintic_eq lam w lam' w' h)

/-- Exact real Waring rank `m` for quintic power sums under `m + 1 ≤ 2 * k`. -/
theorem quintic_power_sum_isLeast_length [FiniteDimensional ℝ E] {m k : ℕ} {lam : Fin m → ℝ}
    {w : Fin m → E} (hlam : ∀ j, lam j ≠ 0) (hw : KRankGE ℝ w k) (hk2 : 2 ≤ k) (hkm : k ≤ m)
    (hm : m + 1 ≤ 2 * k) :
    IsLeast {q : ℕ | ∃ (lam' : Fin q → ℝ) (w' : Fin q → E), ∀ x : E,
      ∑ j, lam j * inner ℝ (w j) x ^ 5 = ∑ i, lam' i * inner ℝ (w' i) x ^ 5} m :=
  ⟨⟨lam, w, fun _ => rfl⟩, fun _ ⟨lam', w', h⟩ =>
    quintic_power_sum_length_ge hlam hw hk2 hkm hm lam' w' h⟩

end TiedForms

section TiedSwiGLUReadout

open Filter Topology

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Readout of a tied bias-free GLU block. -/
theorem inner_gluMLP_tied {J : Type*} (s : Finset J) (act : ℝ → ℝ) (w d : J → E) (v y : E) :
    inner ℝ v (gluMLP s act w w d y) =
      ∑ j ∈ s, act (inner ℝ (w j) y) * inner ℝ (w j) y * inner ℝ v (d j) := by
  unfold gluMLP gluWrite
  rw [inner_sum]
  exact Finset.sum_congr rfl fun j _ => by rw [real_inner_smul_right]

/-- Quadratic form of the symmetric even-bilinear operator for a tied block. -/
theorem inner_bilinearOp_tied {J : Type*} (s : Finset J) (w d : J → E) (v x : E) :
    inner ℝ x (bilinearOp s w w d v x) = ∑ j ∈ s, inner ℝ v (d j) * inner ℝ (w j) x ^ 2 := by
  rw [bilinearOp_apply, inner_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_right, inner_add_right, real_inner_smul_right, real_inner_comm (w j) x]
  ring

/-- Equal readouts of two bias-free sigmoid GLU blocks give equal even-bilinear quadratic forms. -/
theorem bilinearOp_quadratic_eq_of_readout_eq {J₁ J₂ : Type*} (s₁ : Finset J₁) (s₂ : Finset J₂)
    (w₁ u₁ d₁ : J₁ → E) (w₂ u₂ d₂ : J₂ → E) (v : E)
    (hf : ∀ y : E, inner ℝ v (gluMLP s₁ (gatedAct sigmoid) w₁ u₁ d₁ y) =
      inner ℝ v (gluMLP s₂ (gatedAct sigmoid) w₂ u₂ d₂ y)) (x : E) :
    inner ℝ x (bilinearOp s₁ w₁ u₁ d₁ v x) = inner ℝ x (bilinearOp s₂ w₂ u₂ d₂ v x) := by
  rw [← inner_glu_even_eq_bilinearOp s₁ unitSumGate_sigmoid,
    ← inner_glu_even_eq_bilinearOp s₂ unitSumGate_sigmoid, inner_add_right, inner_add_right, hf, hf]

/-- Equal readouts of two bias-free sigmoid GLU blocks give equal cubic forms. -/
theorem swigluCubicForm_eq_of_readout_eq {J₁ J₂ : Type*} (s₁ : Finset J₁) (s₂ : Finset J₂)
    (w₁ u₁ d₁ : J₁ → E) (w₂ u₂ d₂ : J₂ → E) (v : E)
    (hf : ∀ y : E, inner ℝ v (gluMLP s₁ (gatedAct sigmoid) w₁ u₁ d₁ y) =
      inner ℝ v (gluMLP s₂ (gatedAct sigmoid) w₂ u₂ d₂ y)) (x : E) :
    swigluCubicForm s₁ w₁ u₁ d₁ v x = swigluCubicForm s₂ w₂ u₂ d₂ v x :=
  tendsto_nhds_unique (swiglu_odd_div_cube_tendsto_cubicForm s₁ w₁ u₁ d₁ v x)
    ((swiglu_odd_div_cube_tendsto_cubicForm s₂ w₂ u₂ d₂ v x).congr fun t => by
      rw [inner_sub_right, inner_sub_right, hf, hf])

/-- Equal readouts of two bias-free sigmoid GLU blocks give equal quintic forms. -/
theorem swigluQuinticForm_eq_of_readout_eq {J₁ J₂ : Type*} (s₁ : Finset J₁) (s₂ : Finset J₂)
    (w₁ u₁ d₁ : J₁ → E) (w₂ u₂ d₂ : J₂ → E) (v : E)
    (hf : ∀ y : E, inner ℝ v (gluMLP s₁ (gatedAct sigmoid) w₁ u₁ d₁ y) =
      inner ℝ v (gluMLP s₂ (gatedAct sigmoid) w₂ u₂ d₂ y)) (x : E) :
    swigluQuinticForm s₁ w₁ u₁ d₁ v x = swigluQuinticForm s₂ w₂ u₂ d₂ v x :=
  tendsto_nhds_unique (swiglu_odd_sub_cubic_div_pow5_tendsto_quinticForm s₁ w₁ u₁ d₁ v x)
    ((swiglu_odd_sub_cubic_div_pow5_tendsto_quinticForm s₂ w₂ u₂ d₂ v x).congr fun t => by
      rw [inner_sub_right, inner_sub_right, hf, hf,
        swigluCubicForm_eq_of_readout_eq s₁ s₂ w₁ u₁ d₁ w₂ u₂ d₂ v hf x])

/-- Equal readouts of two pre-norm residual blocks give equal quadratic forms at `Γ (C x)`. -/
theorem prenorm_bilinearOp_quadratic_eq_of_readout_eq {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (C Γ : E →ₗ[ℝ] E) {J₁ J₂ : Type*} (s₁ : Finset J₁) (s₂ : Finset J₂)
    (w₁ u₁ d₁ : J₁ → E) (w₂ u₂ d₂ : J₂ → E) (v : E)
    (hf : ∀ y : E, inner ℝ v (prenormGLUResidual D eps C Γ s₁ (gatedAct sigmoid) w₁ u₁ d₁ y) =
      inner ℝ v (prenormGLUResidual D eps C Γ s₂ (gatedAct sigmoid) w₂ u₂ d₂ y)) (x : E) :
    inner ℝ (Γ (C x)) (bilinearOp s₁ w₁ u₁ d₁ v (Γ (C x))) =
      inner ℝ (Γ (C x)) (bilinearOp s₂ w₂ u₂ d₂ v (Γ (C x))) := by
  have h1 := inner_prenorm_antipodal_eq_bilinearOp hD heps.le C Γ s₁ unitSumGate_sigmoid
    w₁ u₁ d₁ v x
  have h2 := inner_prenorm_antipodal_eq_bilinearOp hD heps.le C Γ s₂ unitSumGate_sigmoid
    w₂ u₂ d₂ v x
  rw [inner_add_right, hf, hf, ← inner_add_right, h2] at h1
  have hpos : (eps + ‖C x‖ ^ 2 / D)⁻¹ ≠ 0 := inv_ne_zero (by positivity)
  exact (mul_left_cancel₀ hpos h1).symm

/-- Equal readouts of two pre-norm residual blocks give equal cubic forms at `Γ (C x)`. -/
theorem prenorm_swigluCubicForm_eq_of_readout_eq {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (C Γ : E →ₗ[ℝ] E) {J₁ J₂ : Type*} (s₁ : Finset J₁) (s₂ : Finset J₂)
    (w₁ u₁ d₁ : J₁ → E) (w₂ u₂ d₂ : J₂ → E) (v : E)
    (hf : ∀ y : E, inner ℝ v (prenormGLUResidual D eps C Γ s₁ (gatedAct sigmoid) w₁ u₁ d₁ y) =
      inner ℝ v (prenormGLUResidual D eps C Γ s₂ (gatedAct sigmoid) w₂ u₂ d₂ y)) (x : E) :
    swigluCubicForm s₁ w₁ u₁ d₁ v (Γ (C x)) = swigluCubicForm s₂ w₂ u₂ d₂ v (Γ (C x)) := by
  have h := tendsto_nhds_unique
    (prenorm_swiglu_odd_div_cube_tendsto_cubicForm hD heps C Γ s₁ w₁ u₁ d₁ v x)
    ((prenorm_swiglu_odd_div_cube_tendsto_cubicForm hD heps C Γ s₂ w₂ u₂ d₂ v x).congr
      fun t => by rw [inner_sub_right, inner_sub_right, hf, hf])
  have hne : (Real.sqrt eps)⁻¹ ^ 3 ≠ 0 :=
    pow_ne_zero 3 (inv_ne_zero (Real.sqrt_pos.mpr heps).ne')
  exact mul_left_cancel₀ hne h

/-- Equal readouts of two pre-norm residual blocks give equal quintic forms at `Γ (C x)`. -/
theorem prenorm_swigluQuinticForm_eq_of_readout_eq {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (C Γ : E →ₗ[ℝ] E) {J₁ J₂ : Type*} (s₁ : Finset J₁) (s₂ : Finset J₂)
    (w₁ u₁ d₁ : J₁ → E) (w₂ u₂ d₂ : J₂ → E) (v : E)
    (hf : ∀ y : E, inner ℝ v (prenormGLUResidual D eps C Γ s₁ (gatedAct sigmoid) w₁ u₁ d₁ y) =
      inner ℝ v (prenormGLUResidual D eps C Γ s₂ (gatedAct sigmoid) w₂ u₂ d₂ y)) (x : E) :
    swigluQuinticForm s₁ w₁ u₁ d₁ v (Γ (C x)) = swigluQuinticForm s₂ w₂ u₂ d₂ v (Γ (C x)) := by
  obtain ⟨r, hr⟩ : ∃ r : ℝ → ℝ, r = fun t => (normScale D eps (C (t • x)))⁻¹ := ⟨_, rfl⟩
  have hr_pos : ∀ t, 0 < r t := fun t => by
    rw [hr]
    exact inv_pos.mpr (Real.sqrt_pos.mpr (by positivity))
  have hpv : ∀ t : ℝ, prenormVec D eps C Γ (t • x) = (t * r t) • Γ (C x) := fun t => by
    simp only [hr]
    rw [prenormVec_eq_inv_scale_smul,
      show Γ (C (t • x)) = t • Γ (C x) by rw [map_smul, map_smul], smul_smul, mul_comm]
  have hpvn : ∀ t : ℝ, prenormVec D eps C Γ (-(t • x)) = -((t * r t) • Γ (C x)) := fun t => by
    rw [← hpv t, prenormVec_neg]
  have hG : ∀ y : E, inner ℝ v (gluMLP s₁ (gatedAct sigmoid) w₁ u₁ d₁ (prenormVec D eps C Γ y)) =
      inner ℝ v (gluMLP s₂ (gatedAct sigmoid) w₂ u₂ d₂ (prenormVec D eps C Γ y)) := by
    intro y
    have h := hf y
    unfold prenormGLUResidual at h
    rw [inner_add_right, inner_add_right] at h
    linarith
  have hcont : Continuous r := by
    rw [hr]
    simp only [normScale]
    have harg : Continuous fun t : ℝ => eps + ‖C (t • x)‖ ^ 2 / D := by
      have heq : (fun t : ℝ => eps + ‖C (t • x)‖ ^ 2 / D) = fun t : ℝ => eps + ‖t • C x‖ ^ 2 / D :=
        funext fun t => by rw [map_smul]
      rw [heq]
      exact continuous_const.add ((((continuous_id.smul continuous_const).norm).pow 2).div_const D)
    exact (Real.continuous_sqrt.comp harg).inv₀ fun t => (Real.sqrt_pos.mpr (by positivity)).ne'
  have hs : Tendsto (fun t : ℝ => t * r t) (nhdsWithin 0 ({0} : Set ℝ)ᶜ)
      (nhdsWithin 0 ({0} : Set ℝ)ᶜ) := by
    refine tendsto_nhdsWithin_iff.mpr ⟨?_, ?_⟩
    · have hc' : Continuous (fun t : ℝ => t * r t) := continuous_id.mul hcont
      have h0 : Tendsto (fun t : ℝ => t * r t) (𝓝 0) (𝓝 (0 * r 0)) := hc'.tendsto 0
      rw [zero_mul] at h0
      exact h0.mono_left nhdsWithin_le_nhds
    · filter_upwards [self_mem_nhdsWithin] with t ht
      exact mul_ne_zero ht (hr_pos t).ne'
  have hcub := prenorm_swigluCubicForm_eq_of_readout_eq hD heps C Γ s₁ s₂ w₁ u₁ d₁ w₂ u₂ d₂ v hf x
  refine tendsto_nhds_unique
    ((swiglu_odd_sub_cubic_div_pow5_tendsto_quinticForm s₁ w₁ u₁ d₁ v (Γ (C x))).comp hs)
    (((swiglu_odd_sub_cubic_div_pow5_tendsto_quinticForm s₂ w₂ u₂ d₂ v (Γ (C x))).comp hs).congr
      fun t => ?_)
  simp only [Function.comp_apply]
  rw [← hpvn t, ← hpv t, inner_sub_right, inner_sub_right, hG, hG, hcub]

/-- Squares of linear forms with `m + 1 ≤ 2 * k` are linearly independent functions. -/
theorem sum_sq_coeff_eq_zero_of_krank [FiniteDimensional ℝ E] {m k : ℕ} {w : Fin m → E}
    (hw : KRankGE ℝ w k) (hk1 : 1 ≤ k) (hm : m + 1 ≤ 2 * k) {c : Fin m → ℝ}
    (h : ∀ x : E, ∑ j, c j * inner ℝ (w j) x ^ 2 = 0) : c = 0 := by
  refine cp_coeff_eq_zero_of_krank ℝ hw hw hk1 hk1 (by omega) c fun φ ψ => ?_
  obtain ⟨x, hx⟩ := exists_inner_eq_dual φ
  obtain ⟨y, hy⟩ := exists_inner_eq_dual ψ
  have hpol : 2 * ∑ j, c j * inner ℝ (w j) x * inner ℝ (w j) y =
      ∑ j, c j * inner ℝ (w j) (x + y) ^ 2 - ∑ j, c j * inner ℝ (w j) x ^ 2 -
        ∑ j, c j * inner ℝ (w j) y ^ 2 := by
    simp only [inner_add_right]
    rw [Finset.mul_sum, ← Finset.sum_sub_distrib, ← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun j _ => by ring
  rw [h, h, h] at hpol
  calc ∑ r, c r * φ (w r) * ψ (w r) = ∑ j, c j * inner ℝ (w j) x * inner ℝ (w j) y :=
        Finset.sum_congr rfl fun r _ => by
          rw [hx, hy, real_inner_comm (w r) x, real_inner_comm (w r) y]
    _ = 0 := by linarith

/-- Matching quadratic coefficients after a rescaled permutation. -/
theorem quadratic_coeff_eq_of_perm_smul [FiniteDimensional ℝ E] {m k : ℕ} {w w' : Fin m → E}
    {lam lam' : Fin m → ℝ} (hw : KRankGE ℝ w k) (hk1 : 1 ≤ k) (hm : m + 1 ≤ 2 * k)
    {σ : Equiv.Perm (Fin m)} {μ : Fin m → ℝ} (hw' : ∀ j, w' j = μ j • w (σ j))
    (hsq : ∀ x : E, ∑ j, lam j * inner ℝ (w j) x ^ 2 = ∑ j, lam' j * inner ℝ (w' j) x ^ 2)
    (j : Fin m) : lam (σ j) = lam' j * μ j ^ 2 := by
  have hc := sum_sq_coeff_eq_zero_of_krank hw hk1 hm
    (c := fun i => lam i - lam' (σ.symm i) * μ (σ.symm i) ^ 2)
    (fun x => by
      have h2 : ∑ j, lam' j * inner ℝ (w' j) x ^ 2 =
          ∑ i, lam' (σ.symm i) * μ (σ.symm i) ^ 2 * inner ℝ (w i) x ^ 2 := by
        rw [← Equiv.sum_comp σ (fun i => lam' (σ.symm i) * μ (σ.symm i) ^ 2 * inner ℝ (w i) x ^ 2)]
        refine Finset.sum_congr rfl fun j _ => ?_
        rw [Equiv.symm_apply_apply, hw' j, real_inner_smul_left]
        ring
      simp only [sub_mul, Finset.sum_sub_distrib, hsq x, h2, sub_self])
  have := congrFun hc (σ j)
  simp only [Equiv.symm_apply_apply, Pi.zero_apply, sub_eq_zero] at this
  exact this

/-- Equal quadratic and quintic power sums fix `(lam, w)` up to permutation with no scaling ambiguity. -/
theorem perm_of_quadratic_quintic_eq [FiniteDimensional ℝ E] {m k : ℕ} {w w' : Fin m → E}
    {lam lam' : Fin m → ℝ} (hlam : ∀ j, lam j ≠ 0) (hw : KRankGE ℝ w k) (hk2 : 2 ≤ k)
    (hkm : k ≤ m) (hm : m + 1 ≤ 2 * k)
    (hsq : ∀ x : E, ∑ j, lam j * inner ℝ (w j) x ^ 2 = ∑ j, lam' j * inner ℝ (w' j) x ^ 2)
    (hquin : ∀ x : E, ∑ j, lam j * inner ℝ (w j) x ^ 5 = ∑ j, lam' j * inner ℝ (w' j) x ^ 5) :
    ∃ σ : Equiv.Perm (Fin m), (∀ j, w' j = w (σ j)) ∧ (∀ j, lam' j = lam (σ j)) := by
  obtain ⟨σ, μ, hμ0, hw', hμ5⟩ := quintic_power_sum_identifiable hlam hw hk2 hkm hm hquin
  have hsq' := quadratic_coeff_eq_of_perm_smul hw (by omega) hm hw' hsq
  have hμ1 : ∀ j, μ j = 1 := by
    intro j
    have hl' : lam' j ≠ 0 := fun h0 => hlam (σ j) (by rw [hsq' j, h0, zero_mul])
    have h3 : μ j ^ 2 * lam' j * (μ j ^ 3 - 1) = 0 := by
      linear_combination hμ5 j + hsq' j
    have h4 : μ j ^ 3 = 1 := by
      have hne : μ j ^ 2 * lam' j ≠ 0 := mul_ne_zero (pow_ne_zero 2 (hμ0 j)) hl'
      have := (mul_eq_zero.mp h3).resolve_left hne
      linarith
    have h0 : (μ j - 1) * ((μ j + 1 / 2) ^ 2 + 3 / 4) = 0 := by linear_combination h4
    rcases mul_eq_zero.mp h0 with h | h
    · linarith
    · nlinarith [sq_nonneg (μ j + 1 / 2)]
  refine ⟨σ, fun j => by rw [hw' j, hμ1 j, one_smul], fun j => ?_⟩
  rw [hsq' j, hμ1 j]
  ring

/-- Identifiability of a tied SwiGLU block from one scalar readout up to pure neuron permutation. -/
theorem tied_swiglu_readout_identifiable [FiniteDimensional ℝ E] {m k : ℕ}
    {w w' d d' : Fin m → E} {v : E} (hd : ∀ j, inner ℝ v (d j) ≠ 0) (hw : KRankGE ℝ w k)
    (hk2 : 2 ≤ k) (hkm : k ≤ m) (hm : m + 1 ≤ 2 * k)
    (hf : ∀ y : E, inner ℝ v (gluMLP Finset.univ (gatedAct sigmoid) w w d y) =
      inner ℝ v (gluMLP Finset.univ (gatedAct sigmoid) w' w' d' y)) :
    ∃ σ : Equiv.Perm (Fin m), (∀ j, w' j = w (σ j)) ∧
      (∀ j, inner ℝ v (d' j) = inner ℝ v (d (σ j))) := by
  refine perm_of_quadratic_quintic_eq (lam := fun j => inner ℝ v (d j))
    (lam' := fun j => inner ℝ v (d' j)) hd hw hk2 hkm hm (fun x => ?_) (fun x => ?_)
  · show ∑ j, inner ℝ v (d j) * inner ℝ (w j) x ^ 2 = ∑ j, inner ℝ v (d' j) * inner ℝ (w' j) x ^ 2
    rw [← inner_bilinearOp_tied, ← inner_bilinearOp_tied]
    exact bilinearOp_quadratic_eq_of_readout_eq _ _ w w d w' w' d' v hf x
  · exact sum_pow_five_eq_of_quinticForm_eq
      (swigluQuinticForm_eq_of_readout_eq _ _ w w d w' w' d' v hf x)

/-- Exact `iff` readout identifiability for a tied bias-free SwiGLU block. -/
theorem tied_swiglu_readout_eq_iff [FiniteDimensional ℝ E] {m k : ℕ} {w w' d d' : Fin m → E}
    {v : E} (hd : ∀ j, inner ℝ v (d j) ≠ 0) (hw : KRankGE ℝ w k) (hk2 : 2 ≤ k) (hkm : k ≤ m)
    (hm : m + 1 ≤ 2 * k) :
    (∀ y : E, inner ℝ v (gluMLP Finset.univ (gatedAct sigmoid) w w d y) =
      inner ℝ v (gluMLP Finset.univ (gatedAct sigmoid) w' w' d' y)) ↔
      ∃ σ : Equiv.Perm (Fin m), (∀ j, w' j = w (σ j)) ∧
        (∀ j, inner ℝ v (d' j) = inner ℝ v (d (σ j))) := by
  refine ⟨tied_swiglu_readout_identifiable hd hw hk2 hkm hm, ?_⟩
  rintro ⟨σ, hw', hd'⟩ y
  rw [inner_gluMLP_tied, inner_gluMLP_tied, ← Equiv.sum_comp σ]
  exact Finset.sum_congr rfl fun j _ => by rw [hw' j, hd' j]

/-- Identifiability of a tied Pre-Norm SwiGLU residual block from one scalar readout. -/
theorem tied_prenorm_swiglu_readout_identifiable [FiniteDimensional ℝ E] {D eps : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (C Γ : E →ₗ[ℝ] E) (hCΓ : Function.Surjective (Γ ∘ₗ C))
    {m k : ℕ} {w w' d d' : Fin m → E} {v : E} (hd : ∀ j, inner ℝ v (d j) ≠ 0)
    (hw : KRankGE ℝ w k) (hk2 : 2 ≤ k) (hkm : k ≤ m) (hm : m + 1 ≤ 2 * k)
    (hf : ∀ y : E,
      inner ℝ v (prenormGLUResidual D eps C Γ Finset.univ (gatedAct sigmoid) w w d y) =
        inner ℝ v (prenormGLUResidual D eps C Γ Finset.univ (gatedAct sigmoid) w' w' d' y)) :
    ∃ σ : Equiv.Perm (Fin m), (∀ j, w' j = w (σ j)) ∧
      (∀ j, inner ℝ v (d' j) = inner ℝ v (d (σ j))) := by
  refine perm_of_quadratic_quintic_eq (lam := fun j => inner ℝ v (d j))
    (lam' := fun j => inner ℝ v (d' j)) hd hw hk2 hkm hm (fun z => ?_) (fun z => ?_)
  · show ∑ j, inner ℝ v (d j) * inner ℝ (w j) z ^ 2 = ∑ j, inner ℝ v (d' j) * inner ℝ (w' j) z ^ 2
    obtain ⟨x, rfl⟩ := hCΓ z
    rw [LinearMap.comp_apply, ← inner_bilinearOp_tied, ← inner_bilinearOp_tied]
    exact prenorm_bilinearOp_quadratic_eq_of_readout_eq hD heps C Γ _ _ w w d w' w' d' v hf x
  · obtain ⟨x, rfl⟩ := hCΓ z
    exact sum_pow_five_eq_of_quinticForm_eq
      (prenorm_swigluQuinticForm_eq_of_readout_eq hD heps C Γ _ _ w w d w' w' d' v hf x)

/-- Exact `iff` readout identifiability for a tied Pre-Norm SwiGLU residual block. -/
theorem tied_prenorm_swiglu_readout_eq_iff [FiniteDimensional ℝ E] {D eps : ℝ}
    (hD : 0 < D) (heps : 0 < eps) (C Γ : E →ₗ[ℝ] E) (hCΓ : Function.Surjective (Γ ∘ₗ C))
    {m k : ℕ} {w w' d d' : Fin m → E} {v : E} (hd : ∀ j, inner ℝ v (d j) ≠ 0)
    (hw : KRankGE ℝ w k) (hk2 : 2 ≤ k) (hkm : k ≤ m) (hm : m + 1 ≤ 2 * k) :
    (∀ y : E,
      inner ℝ v (prenormGLUResidual D eps C Γ Finset.univ (gatedAct sigmoid) w w d y) =
        inner ℝ v (prenormGLUResidual D eps C Γ Finset.univ (gatedAct sigmoid) w' w' d' y)) ↔
      ∃ σ : Equiv.Perm (Fin m), (∀ j, w' j = w (σ j)) ∧
        (∀ j, inner ℝ v (d' j) = inner ℝ v (d (σ j))) := by
  refine ⟨tied_prenorm_swiglu_readout_identifiable hD heps C Γ hCΓ hd hw hk2 hkm hm, ?_⟩
  rintro ⟨σ, hw', hd'⟩ y
  unfold prenormGLUResidual
  rw [inner_add_right, inner_add_right, inner_gluMLP_tied, inner_gluMLP_tied, ← Equiv.sum_comp σ]
  congr 1
  exact Finset.sum_congr rfl fun j _ => by rw [hw' j, hd' j]

end TiedSwiGLUReadout

/-! ## Section 6: Harshman–Jennrich Exact Equivalence & Sharpness of Kruskal's Bound -/

section JennrichConverse

variable {K : Type*} [Field K] {VA VB VC : Type*} [AddCommGroup VA] [Module K VA]
  [AddCommGroup VB] [Module K VB] [AddCommGroup VC] [Module K VC] {R : ℕ}

/-- Parallel-column shearing identity: if `c s = μ • c r` (`r ≠ s`), terms `r, s` can be mixed
into an alternative `R`-term decomposition of the exact same 3-tensor. -/
theorem cpEq_of_parallel (a : Fin R → VA) (b : Fin R → VB) (c : Fin R → VC) {r s : Fin R}
    (hrs : r ≠ s) {μ : K} (hcs : c s = μ • c r) :
    CPEq K a (Function.update (Function.update a r (a r + μ • a s)) s (a r)) b
      (Function.update (Function.update b r (b s)) s (b r - b s)) c
      (Function.update c s (c r)) := by
  intro φ ψ χ
  rw [← sub_eq_zero, ← Finset.sum_sub_distrib, Fintype.sum_eq_add r s hrs]
  · simp only [Function.update_self, Function.update_of_ne hrs, hcs, map_add, map_sub, map_smul,
      smul_eq_mul]
    ring
  · rintro t ⟨htr, hts⟩
    simp only [Function.update_of_ne htr, Function.update_of_ne hts, sub_self]

/-- For linearly independent `a`, `r ≠ s`, and `μ ≠ 0`, `a r + μ • a s` is no multiple of any `a t`. -/
theorem add_smul_ne_smul_of_linearIndependent {a : Fin R → VA} (ha : LinearIndependent K a)
    {r s : Fin R} (hrs : r ≠ s) {μ : K} (hμ : μ ≠ 0) (t : Fin R) (α : K) :
    a r + μ • a s ≠ α • a t := by
  intro h
  have h1 : Finsupp.linearCombination K a (Finsupp.single r 1 + Finsupp.single s μ) =
      Finsupp.linearCombination K a (Finsupp.single t α) := by
    rw [map_add, Finsupp.linearCombination_single, Finsupp.linearCombination_single,
      Finsupp.linearCombination_single, one_smul, h]
  have h2 := ha h1
  have hr := congrArg (fun f : Fin R →₀ K => f r) h2
  have hs := congrArg (fun f : Fin R →₀ K => f s) h2
  simp only [Finsupp.add_apply, Finsupp.single_apply] at hr hs
  by_cases htr : t = r
  · subst htr
    simp [hrs] at hs
    exact hμ hs
  · simp [htr, hrs.symm] at hr

end JennrichConverse

/-- **Harshman–Jennrich Exact Equivalence (over an arbitrary field):**
for `R ≥ 2`, linearly independent `a`, `b`, and nonvanishing `c`, essential uniqueness of
`∑ r, a r ⊗ b r ⊗ c r` holds **if and only if** every two members of `c` are linearly independent. -/
theorem jennrich_unique_iff (K : Type*) [Field K] {VA VB VC : Type*}
    [AddCommGroup VA] [Module K VA] [FiniteDimensional K VA]
    [AddCommGroup VB] [Module K VB] [FiniteDimensional K VB]
    [AddCommGroup VC] [Module K VC] [FiniteDimensional K VC]
    {R : ℕ} (hR : 2 ≤ R) {a : Fin R → VA} {b : Fin R → VB} {c : Fin R → VC}
    (ha : LinearIndependent K a) (hb : LinearIndependent K b) (hc0 : ∀ r, c r ≠ 0) :
    (∀ (a' : Fin R → VA) (b' : Fin R → VB) (c' : Fin R → VC), CPEq K a a' b b' c c' →
      ∃ (σ : Equiv.Perm (Fin R)) (α β γ : Fin R → K), (∀ r, α r * β r * γ r = 1) ∧
        (∀ r, a' r = α r • a (σ r)) ∧ (∀ r, b' r = β r • b (σ r)) ∧
        (∀ r, c' r = γ r • c (σ r))) ↔
      ∀ r s : Fin R, r ≠ s → LinearIndependent K ![c r, c s] := by
  constructor
  · intro huniq r s hrs
    by_contra hdep
    rw [LinearIndependent.pair_iff' (hc0 r)] at hdep
    simp only [not_forall, not_not] at hdep
    obtain ⟨μ, hμ⟩ := hdep
    have hμ0 : μ ≠ 0 := by
      rintro rfl
      exact hc0 s (by rw [← hμ, zero_smul])
    obtain ⟨σ, α, β, γ, -, hα, -, -⟩ := huniq _ _ _ (cpEq_of_parallel a b c hrs hμ.symm)
    have h := hα r
    rw [Function.update_of_ne hrs, Function.update_self] at h
    exact add_smul_ne_smul_of_linearIndependent ha hrs hμ0 (σ r) (α r) h
  · intro hpair a' b' c' hT
    have hC : KRankGE K c 2 := krankGE_two_iff.mpr
      ⟨hc0, fun r t hrt α => (LinearIndependent.pair_iff' (hc0 r)).mp (hpair r t hrt) α⟩
    exact kruskal_uniqueness K (KRankGE.of_linearIndependent ha R)
      (KRankGE.of_linearIndependent hb R) hC le_rfl le_rfl hR (by omega) hT

/-- **Sharpness of Kruskal's Bound at `(R, R, 1)` (over every field, every `R ≥ 2`):**
`kA + kB + kC = 2 * R + 1` admits non-equivalent decompositions, so `2 * R + 2` cannot be weakened
to `2 * R + 1` in `kruskal_uniqueness`. -/
theorem kruskal_bound_sharp (K : Type*) [Field K] {R : ℕ} (hR : 2 ≤ R) :
    ∃ (a a' b b' : Fin R → Fin R → K) (c c' : Fin R → K), KRankGE K a R ∧ KRankGE K b R ∧
      KRankGE K c 1 ∧ CPEq K a a' b b' c c' ∧
      ¬ ∃ (σ : Equiv.Perm (Fin R)) (α β γ : Fin R → K), (∀ r, α r * β r * γ r = 1) ∧
        (∀ r, a' r = α r • a (σ r)) ∧ (∀ r, b' r = β r • b (σ r)) ∧
        (∀ r, c' r = γ r • c (σ r)) := by
  have hrs : (⟨0, by omega⟩ : Fin R) ≠ ⟨1, by omega⟩ := by simp [Fin.ext_iff]
  have he : LinearIndependent K (fun i : Fin R => (Pi.single i 1 : Fin R → K)) := by
    convert (Pi.basisFun K (Fin R)).linearIndependent using 1
    funext i
    simp
  refine ⟨fun i => Pi.single i 1, _, fun i => Pi.single i 1, _, fun _ => (1 : K), _,
    krankGE_single K R, krankGE_single K R, krankGE_one_iff.mpr fun _ => one_ne_zero,
    cpEq_of_parallel (fun i => Pi.single i 1) (fun i => Pi.single i 1) (fun _ => (1 : K)) hrs
      (μ := (1 : K)) (by simp), ?_⟩
  rintro ⟨σ, α, β, γ, -, hα, -, -⟩
  have h := hα ⟨0, by omega⟩
  rw [Function.update_of_ne hrs, Function.update_self] at h
  exact add_smul_ne_smul_of_linearIndependent he hrs one_ne_zero (σ _) (α _) h

end StandaloneProofs.MechanisticInterpretability.KruskalThreeWayTensorUniqueness
