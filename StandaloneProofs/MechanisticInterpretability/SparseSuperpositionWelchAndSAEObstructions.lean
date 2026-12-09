import Mathlib

/-!
# Sparse Superposition, Welch Coherence Interference, SAE Obstructions, Circuit Identifiability & Group-Fourier Exact Reads

Self-contained Lean 4 mechanization of five interconnected mathematical pillars in sparse
superposition, sparse autoencoder (SAE) recovery, bilinear circuit identifiability, and
discrete cyclic-group Fourier representations:

1. **Part I — Eigenvalue-Free Welch Bound, ETF Exactness, Cancellation Floor & Farkas Preservation Wall:**
   - Eigenvalue-free proof of the squared frame-potential excess
     `tr((F Fᵀ)²) = M² / d + ∑_{a,b} ((F Fᵀ)_{a,b} - (M / d) δ_{a,b})²` and off-diagonal
     Welch floor `∃ i ≠ j, √((M - d) / (d (M - 1))) ≤ |⟨f_i, f_j⟩|` (`welch_coherence_abs_floor`),
     with exact `iff` Equiangular Tight Frame (ETF) characterization (`welch_equality_iff_etf`).
   - Direct quantitative coupling into signed-contributor cancellation condition number
     `κ = 2 · CS - 1` and flip radius `r* = 1 / κ` (`superposition_fan_kappa_floor`,
     `welch_forces_superposition_cancellation`, `welch_forces_superposition_flip`).
   - Exact Farkas zero-leakage preservation wall (`tight_frame_farkas_preservation_wall`,
     `etf_superposition_editability_tradeoff`): every Welch-optimal ETF admits no nonzero edit
     preserving all `M` features while achieving positive margin on any target direction.

2. **Part II — Sparse Autoencoder (SAE) Top-`k` / JumpReLU Support Recovery, Universal Sharpness & Feature Absorption:**
   - Exact active/inactive encoder pre-activation bounds and Top-`k` / JumpReLU support recovery
     under `(2 |S| - 1) μ c_max < c_min` (`sae_topk_exact_support_recovery`,
     `sae_topk_noisy_support_recovery`, `sae_jumprelu_exact_support_recovery`,
     `sae_jumprelu_window_nonempty_iff`, `sae_true_preact_controlFlip`).
   - Constructive universal sharpness witness (`sae_coherence_threshold_sharp`): for EVERY `k ≥ 1`,
     an explicit `(k + 1)`-atom unit dictionary attaining mutual coherence `μ = 1 / (2k - 1)`
     where both Top-`k` and every JumpReLU threshold fail to recover `S`.
   - Algebraic Feature-Absorption Theorem (`absorbed_sq_gap_identity`, `strict_l1_absorption_gap`,
     `feature_absorption_strictly_dominates_l0_and_l1`, `multi_atom_l1_absorption_strict`):
     at identical zero reconstruction error, a single absorbed unit atom strictly lowers both
     `ℓ₀` and `ℓ₁` sparsity penalties whenever two co-occurring unit features are non-identical.

3. **Part III — Coherence-Based `2k`-Sparse Injectivity, Gram-Inverse Debiasing, Welch Sparsity Ceiling & Dynamic-Range-Free Signed OMP:**
   - Mutual-coherence restricted Gram Gershgorin/RIP bounds (`gram_submatrix_gershgorin_bounds`,
     `matrix_gram_gershgorin_bounds`), restricted Gram nonsingularity (`subGram_isUnit_det`),
     and Donoho–Elad `2k`-sparse uniqueness (`sparse_representation_unique_of_coherence`,
     `matrix_sparse_representation_unique`).
   - Stage-2 Gram-inverse debiasing (`gram_debiasing_exact_recovery`,
     `gram_debiasing_normal_equations`, `gram_debiasing_pythagorean_optimality`,
     `gram_debiasing_noisy_l2_bound`, `jumprelu_debiasing_exact_full_recovery`,
     `jumprelu_dynamic_range_window_iff`, `raw_correlation_bias_eq_zero_iff`).
   - Welch sparsity ceiling `(2k - 1)² (M - d) < d (M - 1)` and `O(√d)` wall
     (`welch_uniqueness_sparsity_ceiling`, `welch_high_oversubscription_sqrt_d_wall`), universal
     `∀ k ≥ 1` signed Simplex ETF collision witness at `(2k - 1) μ = 1`
     (`simplex_etf_sharp_uniqueness_failure`), and universal oversubscribed / collinear converses
     (`oversubscribed_nonnegative_collision`, `collinear_k1_collision_witness`).
   - Dynamic-range-free `|S|`-step signed Orthogonal Matching Pursuit (`omp_exact_support_recovery`,
     `omp_exact_full_coeff_recovery`, `omp_exact_residual_zero`, `omp_step_strict_energy_decrease`,
     `jumprelu_window_empty_above_dynamic_range`) under `(2 |S| - 1) μ < 1` with zero dependence
     on `c_max / c_min` or sign pattern.

4. **Part IV — Bilinear MLP Symmetric Operator/Matrix Identifiability, Degenerate `O(k)` Ambiguity & Odd-Part Breaking:**
   - Symmetric bilinear interaction operator `bilinearOp` and coordinate matrix `bilinearMatrix`
     with antipodal unit-sum GLU and Pre-Norm collapse (`inner_glu_even_eq_bilinearOp`,
     `inner_prenorm_antipodal_eq_bilinearOp`, `prenorm_antipodal_identifies_bilinearOp`,
     `dotProduct_gluMatrix_even_eq_bilinearMatrix`).
   - Simple-spectrum unique `±1` eigenvector identifiability & Rayleigh spectral-gap lower bound
     (`simple_eigenvalue_unique_up_to_sign`, `simple_top_eigenvalue_rayleigh_gap`).
   - Degenerate-eigenspace exact `O(k)` rotational ambiguity (`degenerate_eigenspace_orthogonal_ambiguity`,
     `degenerate_2d_rotation_continuum_witness`) and sharp finite-dimensional biconditional
     `bilinear_eigenvector_identifiable_iff_simple`.
   - Neuron gauge/permutation/swap invariance (`bilinearOp_gauge_perm_invariant`,
     `bilinearOp_swap_w_u`), rank-1 and rank-2 bisector simple-eigenspace splitting, and the
     2-neuron `π/4`-rotated SwiGLU witness strictly separated by the nonlinear odd gate `tanh(z / 2)`
     (`two_neuron_swiglu_degenerate_nonuniqueness_and_odd_break`).

5. **Part V — Finite Cyclic-Group (`ZMod p`) Discrete Fourier Exact Reads, Parseval Equiangularity & Complete-Spectrum Simplex ETF:**
   - Exact modular Fourier characters (`cosChar`, `sinChar`), rank-2 bilinear & unit-sum GLU
     realization (`freqBilinear_eq_rotVec`, `freqGLU_even_eq_rotVec`,
     `freqSwiGLU_even_readout_eq_cosChar`), orthogonality & Parseval (`fourierLogit_parseval`).
   - Complete-spectrum uniform margin, exact wrong-class variance & Morwani-style equiangularity
     dichotomy (`equiangular_wrong_logits_iff_complete_nyquist`, `fourierLogit_sparse_wrong_lower`),
     zero-cancellation optimality (`CS = 1, κ = 1, r* = 1`; `fourier_positive_weight_zero_cancellation`),
     and proof that the complete-Nyquist Fourier unembedding is a Welch-optimal Simplex ETF obeying
     the full Farkas preservation wall (`fourierUnembed_is_welch_etf`,
     `fourierUnembed_farkas_preservation_wall`).

## Prior Art & Attribution

- **Welch Superposition Interference Floor, Sparse Autoencoder (SAE) Exact Support Recovery,
  Dynamic-Range-Free Signed OMP & Algebraic Feature Absorption:**
  - *Provenance Badge:* `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
  - **Lloyd R. Welch**, "Lower bounds on the maximum cross correlation of signals,"
    *IEEE Transactions on Information Theory* 20(3):397–399, 1974 (`μ ≥ √((M - d) / (d (M - 1)))`).
  - **David L. Donoho & Michael Elad**, "Optimally sparse representation in general (nonorthogonal)
    dictionaries via ℓ¹ minimization," *PNAS* 100(5):2197–2202, 2003 (`2k`-sparse uniqueness under
    `(2k - 1) μ < 1`).
  - **Joel A. Tropp**, "Greed is good: Algorithmic results for sparse approximation,"
    *IEEE Transactions on Information Theory* 50(10):2231–2242, 2004 (exact recovery condition
    `μ < 1 / (2k - 1)` for Orthogonal Matching Pursuit).
  - **Nelson Elhage, Tristan Hume, Catherine Olsson, Nicholas Schiefer, Tom Henighan, Shauna Kravec,
    Zac Hatfield-Dodds, Robert Lasenby, Dawn Drain, Carol Chen, Roger Grosse, Sam McCandlish,
    Jared Kaplan, Dario Amodei, Martin Wattenberg & Christopher Olah**, "Toy Models of Superposition,"
    *Transformer Circuits Thread*, arXiv:2209.10652, 2022.
  - **Trenton Bricken et al.**, "Towards Monosemanticity: Decomposing Language Models With Dictionary
    Learning," *Transformer Circuits Thread*, 2023; **Hoagy Cunningham, Aidan Ewart, Logan Riggs,
    Robert Huben & Lee Sharkey**, "Sparse Autoencoders Find Highly Interpretable Features in Language
    Models," *ICLR 2024* (arXiv:2309.08600, 2023).
  - **Leo Gao et al.**, "Scaling and Evaluating Sparse Autoencoders," arXiv:2406.04093, 2024 (TopK SAEs);
    **Senthooran Rajamanoharan et al.**, "Jumping Ahead: Improving Reconstruction Fidelity with
    JumpReLU Sparse Autoencoders," arXiv:2407.14435, 2024 (JumpReLU SAEs);
    **David Chanin, James Wilken-Smith, Tomáš Dulka, Hardik Bhatnagar, Satvik Golechha & Joseph Bloom**,
    "A is for Absorption: Studying Feature Splitting and Absorption in Sparse Autoencoders,"
    arXiv:2409.14507, 2024 (feature absorption in SAEs).
  - **Gyula (Julius) Farkas**, "Theorie der einfachen Ungleichungen," *J. Reine Angew. Math.*
    124:1–27, 1902 (Farkas's Lemma certifying the tight-frame zero-leakage preservation wall).
- **Bilinear MLP Symmetric Interaction Operators & Circuit Identifiability:**
  - *Provenance Badge:* `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
  - **Noam Shazeer**, "GLU Variants Improve Transformer," arXiv:2002.05202, 2020.
  - **Michael T. Pearce, Thomas Dooms, Alice Rigg, Jose M. Oramas & Lee Sharkey**, "Bilinear MLPs
    enable weight-based mechanistic interpretability," *ICLR 2025* (weight-based spectral analysis of
    bilinear MLPs via symmetric interaction matrices `H_v`).
- **Cyclic-Group Discrete Fourier Circuits & Complete-Spectrum Simplex ETF:**
  - *Provenance Badge:* `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
  - **Neel Nanda, Lawrence Chan, Tom Lieberum, Jess Smith & Jacob Steinhardt**, "Progress measures
    for grokking via mechanistic interpretability," *ICLR 2023* (discrete Fourier character circuits
    for modular addition).
  - **Vardan Papyan, X. Y. Han & David L. Donoho**, "Prevalence of neural collapse during the terminal
    phase of deep learning training," *PNAS* 117(40):24652–24663, 2020 (Simplex ETF geometry).

## Scope & Non-Claims

- Exact support-recovery guarantees (`sae_topk_exact_support_recovery`,
  `sae_jumprelu_exact_support_recovery`, `omp_exact_support_recovery`,
  `jumprelu_debiasing_exact_full_recovery`) assume exact (or norm-bounded noise) sparse linear
  combinations over a unit dictionary of known mutual coherence `μ`; they do not claim real LLM
  activations satisfy a strict `k`-sparse generative model.
- The Farkas zero-leakage preservation wall (`tight_frame_farkas_preservation_wall`) rules out
  exact zero-leakage edits (`Fᵀ w = 0`) on spanning tight frames; it does not preclude approximate
  low-leakage edits with nonzero residual `‖Fᵀ w‖ > 0`.
- Bilinear MLP antipodal collapse (`inner_prenorm_antipodal_eq_bilinearOp`) requires bias-free
  linear projections and a gate satisfying `ψ(z) + ψ(-z) = 1`; additive biases break exact
  antipodal cancellation. Eigenvector identifiability up to `±1` requires a simple eigenspace
  (`finrank = 1`); degenerate eigenspaces admit continuous `O(k)` ambiguity broken only by
  higher-order odd terms (`two_neuron_swiglu_degenerate_nonuniqueness_and_odd_break`).
- Part V establishes pure algebraic, Parseval, and Simplex ETF properties of exact discrete Fourier
  representations on `ZMod p` for arbitrary moduli `p`; it makes no empirical claim about SGD or
  grokking training dynamics.
-/

set_option autoImplicit false

namespace StandaloneProofs.MechanisticInterpretability.SparseSuperpositionWelchAndSAEObstructions

open scoped BigOperators Matrix
open Finset Matrix

/-! ## Part 0 — Self-Contained Foundational Primitives -/

section Foundations

/-- Cyclic Frobenius trace identity: `tr((R D)(R D)ᵀ) = tr((D Dᵀ)(Rᵀ R))`. -/
theorem coupling_fro (m1 m2 d : ℕ) (R : Matrix (Fin m2) (Fin d) ℝ) (D : Matrix (Fin d) (Fin m1) ℝ) :
    ((R * D) * (R * D).transpose).trace = ((D * D.transpose) * (R.transpose * R)).trace := by
  rw [Matrix.transpose_mul, Matrix.mul_assoc, Matrix.trace_mul_comm R]
  simp only [Matrix.mul_assoc]

/-- Rectangular Farkas infeasibility certificate: nonnegative multipliers `lam ≥ 0` in the left
kernel (`lam G = 0`) with `lam ⬝ᵥ b < 0` certify that `G z + b ≥ 0` has no real solution `z`. -/
theorem farkas_rect (K n : ℕ) (G : Matrix (Fin K) (Fin n) ℝ) (b lam : Fin K → ℝ)
    (hpos : ∀ k, 0 ≤ lam k) (hker : Matrix.vecMul lam G = 0) (hneg : lam ⬝ᵥ b < 0) :
    ¬ ∃ z : Fin n → ℝ, ∀ k, 0 ≤ G.mulVec z k + b k := by
  rintro ⟨z, hz⟩
  have hsum_nn : 0 ≤ ∑ k : Fin K, lam k * (G.mulVec z k + b k) :=
    Finset.sum_nonneg fun k _ => mul_nonneg (hpos k) (hz k)
  have hsum_eq : ∑ k : Fin K, lam k * (G.mulVec z k + b k) = lam ⬝ᵥ b := by
    have h1 : ∑ k : Fin K, lam k * (G.mulVec z k + b k) =
        lam ⬝ᵥ (G.mulVec z) + lam ⬝ᵥ b := by
      simp only [dotProduct, mul_add, Finset.sum_add_distrib]
    rw [h1, Matrix.dotProduct_mulVec, hker, zero_dotProduct, zero_add]
  linarith

section FixedFanPrimitives

variable {ι : Type*}

/-- Signed margin `M = ∑_{i ∈ s} f_i` of a contributor fan on `s`. -/
def fanMargin (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, f i

/-- Positive contributing mass `P = ∑_{i ∈ s} max(f_i, 0)`. -/
def posMass (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, max (f i) 0

/-- Opposing (negative) mass `N = ∑_{i ∈ s} max(-f_i, 0)`. -/
def negMass (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, max (-f i) 0

/-- Gross fan mass `G = ∑_{i ∈ s} |f_i|`. -/
def grossMass (s : Finset ι) (f : ι → ℝ) : ℝ :=
  ∑ i ∈ s, |f i|

/-- Cancellation ratio / class share `CS = P / M`. -/
noncomputable def classShare (s : Finset ι) (f : ι → ℝ) : ℝ :=
  posMass s f / fanMargin s f

/-- Gross-to-net condition number `κ = G / M`. -/
noncomputable def kappa (s : Finset ι) (f : ι → ℝ) : ℝ :=
  grossMass s f / fanMargin s f

/-- Sharp coordinatewise-relative no-flip radius `r* = κ⁻¹ = M / G`. -/
noncomputable def flipRadius (s : Finset ι) (f : ι → ℝ) : ℝ :=
  (kappa s f)⁻¹

/-- Coordinatewise-relative perturbation class: `|δ_i| ≤ ε |f_i|` for every `i ∈ s`. -/
def AdmissibleRel (s : Finset ι) (f : ι → ℝ) (ε : ℝ) (δ : ι → ℝ) : Prop :=
  ∀ i ∈ s, |δ i| ≤ ε * |f i|

private theorem max_zero_sub_max_neg_zero (x : ℝ) : max x 0 - max (-x) 0 = x := by
  rcases le_total 0 x with hx | hx
  · rw [max_eq_left hx, max_eq_right (neg_nonpos.mpr hx), sub_zero]
  · rw [max_eq_right hx, max_eq_left (neg_nonneg.mpr hx)]; ring

private theorem max_zero_add_max_neg_zero (x : ℝ) : max x 0 + max (-x) 0 = |x| := by
  rcases le_total 0 x with hx | hx
  · rw [max_eq_left hx, max_eq_right (neg_nonpos.mpr hx), add_zero, abs_of_nonneg hx]
  · rw [max_eq_right hx, max_eq_left (neg_nonneg.mpr hx), zero_add, abs_of_nonpos hx]

theorem negMass_nonneg (s : Finset ι) (f : ι → ℝ) : 0 ≤ negMass s f :=
  Finset.sum_nonneg fun _ _ => le_max_right _ _

theorem posMass_sub_negMass (s : Finset ι) (f : ι → ℝ) :
    posMass s f - negMass s f = fanMargin s f := by
  unfold posMass negMass fanMargin
  rw [← Finset.sum_sub_distrib]
  exact Finset.sum_congr rfl fun i _ => max_zero_sub_max_neg_zero (f i)

theorem posMass_add_negMass (s : Finset ι) (f : ι → ℝ) :
    posMass s f + negMass s f = grossMass s f := by
  unfold posMass negMass grossMass
  rw [← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun i _ => max_zero_add_max_neg_zero (f i)

theorem grossMass_eq_two_posMass_sub_margin (s : Finset ι) (f : ι → ℝ) :
    grossMass s f = 2 * posMass s f - fanMargin s f := by
  linarith [posMass_sub_negMass s f, posMass_add_negMass s f]

theorem fanMargin_le_grossMass (s : Finset ι) (f : ι → ℝ) :
    fanMargin s f ≤ grossMass s f := by
  linarith [posMass_sub_negMass s f, posMass_add_negMass s f, negMass_nonneg s f]

theorem grossMass_pos_of_margin_pos {s : Finset ι} {f : ι → ℝ} (hM : 0 < fanMargin s f) :
    0 < grossMass s f :=
  lt_of_lt_of_le hM (fanMargin_le_grossMass s f)

theorem kappa_eq_two_classShare_sub_one {s : Finset ι} {f : ι → ℝ} (hM : fanMargin s f ≠ 0) :
    kappa s f = 2 * classShare s f - 1 := by
  unfold kappa classShare
  rw [grossMass_eq_two_posMass_sub_margin]
  field_simp [hM]

theorem flipRadius_eq_margin_div_grossMass (s : Finset ι) (f : ι → ℝ) :
    flipRadius s f = fanMargin s f / grossMass s f := by
  unfold flipRadius kappa
  rw [inv_div]

theorem kappa_eq_one_iff_nonneg {s : Finset ι} {f : ι → ℝ} (hM : 0 < fanMargin s f) :
    kappa s f = 1 ↔ ∀ i ∈ s, 0 ≤ f i := by
  unfold kappa
  rw [div_eq_one_iff_eq hM.ne']
  have hdiff : grossMass s f - fanMargin s f = 2 * negMass s f := by
    linarith [posMass_sub_negMass s f, posMass_add_negMass s f]
  constructor
  · intro heq i hi
    have hN : negMass s f = 0 := by linarith
    have hzero : max (-f i) 0 = 0 :=
      (Finset.sum_eq_zero_iff_of_nonneg fun j _ => le_max_right (-f j) 0).mp hN i hi
    have hle : -f i ≤ 0 := by linarith [le_max_left (-f i) 0]
    linarith
  · intro hnn
    have hN : negMass s f = 0 := by
      unfold negMass
      exact Finset.sum_eq_zero fun i hi => max_eq_right (neg_nonpos.mpr (hnn i hi))
    linarith

theorem flipRadius_eq_one_iff_nonneg {s : Finset ι} {f : ι → ℝ} (hM : 0 < fanMargin s f) :
    flipRadius s f = 1 ↔ ∀ i ∈ s, 0 ≤ f i := by
  unfold flipRadius
  rw [inv_eq_one]
  exact kappa_eq_one_iff_nonneg hM

theorem perturbed_margin_lower_bound {s : Finset ι} {f δ : ι → ℝ} {ε : ℝ}
    (hadm : AdmissibleRel s f ε δ) :
    fanMargin s f - ε * grossMass s f ≤ fanMargin s (fun i => f i + δ i) := by
  unfold fanMargin grossMass
  rw [Finset.sum_add_distrib, Finset.mul_sum, sub_eq_add_neg, ← Finset.sum_neg_distrib]
  apply add_le_add_right
  exact Finset.sum_le_sum fun i hi => neg_le_of_abs_le (hadm i hi)

theorem no_flip_of_lt_flipRadius {s : Finset ι} {f δ : ι → ℝ} {ε : ℝ}
    (hM : 0 < fanMargin s f) (hε : ε < flipRadius s f) (hadm : AdmissibleRel s f ε δ) :
    0 < fanMargin s (fun i => f i + δ i) := by
  have hG : 0 < grossMass s f := grossMass_pos_of_margin_pos hM
  rw [flipRadius_eq_margin_div_grossMass, lt_div_iff₀ hG] at hε
  linarith [perturbed_margin_lower_bound hadm]

end FixedFanPrimitives

section TopKConePrimitives

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
variable {ι : Type*}

/-- Strict Top-`k` routing region: every selected atom `i ∈ S` strictly outscores every `j ∉ S`. -/
def TopKCone (W : ι → V) (S : Finset ι) : Set V :=
  {x : V | ∀ i ∈ S, ∀ j ∉ S, 0 < inner ℝ (W i - W j) x}

/-- Cross-boundary pairs `(i, j)` with `i ∈ S` and `j ∉ S`. -/
def wallPairs [Fintype ι] [DecidableEq ι] (S : Finset ι) : Finset (ι × ι) :=
  S ×ˢ Sᶜ

theorem mem_wallPairs_iff [Fintype ι] [DecidableEq ι] (S : Finset ι) (p : ι × ι) :
    p ∈ wallPairs S ↔ p.1 ∈ S ∧ p.2 ∉ S := by
  simp [wallPairs]

theorem wallPairs_nonempty_iff [Fintype ι] [DecidableEq ι] (S : Finset ι) :
    (wallPairs S).Nonempty ↔ S.Nonempty ∧ Sᶜ.Nonempty :=
  ⟨fun ⟨⟨i, j⟩, hij⟩ => by
      rw [mem_wallPairs_iff] at hij; exact ⟨⟨i, hij.1⟩, ⟨j, Finset.mem_compl.mpr hij.2⟩⟩,
   fun ⟨⟨i, hi⟩, ⟨j, hj⟩⟩ => ⟨(i, j), (mem_wallPairs_iff S (i, j)).mpr ⟨hi, Finset.mem_compl.mp hj⟩⟩⟩

/-- Signed Euclidean distance from `x` to the wall hyperplane `⟨W_{p.1} - W_{p.2}, ·⟩ = 0`. -/
noncomputable def wallDist (W : ι → V) (x : V) (p : ι × ι) : ℝ :=
  inner ℝ (W p.1 - W p.2) x / ‖W p.1 - W p.2‖

/-- Exact Euclidean margin radius `r*(x, S) = min_{i ∈ S, j ∉ S} ⟨W_i - W_j, x⟩ / ‖W_i - W_j‖`. -/
noncomputable def topKRadius [Fintype ι] [DecidableEq ι] (W : ι → V) (S : Finset ι)
    (hwall : (wallPairs S).Nonempty) (x : V) : ℝ :=
  (wallPairs S).inf' hwall (wallDist W x)

theorem wallNormal_ne_zero_of_mem_topKCone {W : ι → V} {S : Finset ι} {x : V}
    (hx : x ∈ TopKCone W S) {i j : ι} (hi : i ∈ S) (hj : j ∉ S) :
    W i - W j ≠ 0 := fun hzero => by
  have hpos := hx i hi j hj; rw [hzero, inner_zero_left] at hpos; exact lt_irrefl 0 hpos

theorem wallNormal_norm_pos_of_mem_topKCone {W : ι → V} {S : Finset ι} {x : V}
    (hx : x ∈ TopKCone W S) {i j : ι} (hi : i ∈ S) (hj : j ∉ S) :
    0 < ‖W i - W j‖ :=
  norm_pos_iff.mpr (wallNormal_ne_zero_of_mem_topKCone hx hi hj)

theorem mem_topKCone_of_norm_lt_topKRadius [Fintype ι] [DecidableEq ι] {W : ι → V} {S : Finset ι}
    (hwall : (wallPairs S).Nonempty) {x δ : V} (hx : x ∈ TopKCone W S)
    (hδ : ‖δ‖ < topKRadius W S hwall x) :
    x + δ ∈ TopKCone W S := by
  intro i hi j hj
  have hp : (i, j) ∈ wallPairs S := (mem_wallPairs_iff S (i, j)).mpr ⟨hi, hj⟩
  have hnorm : 0 < ‖W i - W j‖ := wallNormal_norm_pos_of_mem_topKCone hx hi hj
  have hlt_wall : ‖δ‖ < inner ℝ (W i - W j) x / ‖W i - W j‖ :=
    lt_of_lt_of_le hδ (Finset.inf'_le (wallDist W x) hp)
  have hmul := (lt_div_iff₀ hnorm).mp hlt_wall
  have hneg : -inner ℝ (W i - W j) δ ≤ ‖W i - W j‖ * ‖δ‖ :=
    le_trans (neg_le_abs _) (abs_real_inner_le_norm (W i - W j) δ)
  rw [inner_add_right]; linarith

end TopKConePrimitives

section OneDimOLSPrimitives

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- One-dimensional ordinary least-squares projection coefficient `⟨x, y⟩ / ‖y‖²`. -/
noncomputable def olsAlpha (x y : E) : ℝ :=
  inner ℝ x y / ‖y‖ ^ 2

/-- Exact excess squared norm identity for 1-D least squares. -/
theorem ols_excess (x y : E) (t : ℝ) :
    ‖x - t • y‖ ^ 2 = ‖x - olsAlpha x y • y‖ ^ 2 + (t - olsAlpha x y) ^ 2 * ‖y‖ ^ 2 := by
  by_cases h : y = 0
  · simp [h]
  have hy : ‖y‖ ^ 2 ≠ 0 := pow_ne_zero 2 (norm_ne_zero_iff.mpr h)
  rw [norm_sub_sq_real, norm_sub_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
    mul_pow, mul_pow, sq_abs, sq_abs, real_inner_smul_right, real_inner_smul_right]
  unfold olsAlpha
  field_simp [hy]
  ring

end OneDimOLSPrimitives

section GLUAndPreNormPrimitives

/-- SiLU activation `z / (1 + exp(-z))`. -/
noncomputable def silu (t : ℝ) : ℝ :=
  t / (1 + Real.exp (-t))

/-- Logistic sigmoid gate `(1 + exp(-z))⁻¹`. -/
noncomputable def sigmoid (z : ℝ) : ℝ :=
  (1 + Real.exp (-z))⁻¹

/-- A gate function `ψ : ℝ → ℝ` satisfies the unit-sum parity law `ψ z + ψ (-z) = 1`. -/
def UnitSumGate (ψ : ℝ → ℝ) : Prop :=
  ∀ z : ℝ, ψ z + ψ (-z) = 1

/-- Gated activation `z ↦ z * ψ z`. -/
def gatedAct (ψ : ℝ → ℝ) (z : ℝ) : ℝ :=
  z * ψ z

/-- Odd-part gate factor `2 ψ z - 1`. -/
def oddGateFactor (ψ : ℝ → ℝ) (z : ℝ) : ℝ :=
  2 * ψ z - 1

theorem unitSumGate_sigmoid : UnitSumGate sigmoid := by
  intro z
  unfold sigmoid
  rw [neg_neg, Real.exp_neg]
  have he : Real.exp z ≠ 0 := Real.exp_ne_zero z
  have h1 : 1 + Real.exp z ≠ 0 := by positivity
  have h2 : 1 + (Real.exp z)⁻¹ ≠ 0 := by positivity
  field_simp
  ring

theorem gatedAct_sigmoid_eq_silu : gatedAct sigmoid = silu := by
  funext z
  simp [gatedAct, sigmoid, silu, div_eq_mul_inv]

theorem oddGateFactor_sigmoid_eq_tanh (z : ℝ) :
    oddGateFactor sigmoid z = Real.tanh (z / 2) := by
  unfold oddGateFactor sigmoid
  rw [Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq]
  have hden1 : 1 + Real.exp (-z) ≠ 0 := by positivity
  have hden2 : Real.exp (z / 2) + Real.exp (-(z / 2)) ≠ 0 := by positivity
  have hmul : Real.exp (-z) * Real.exp (z / 2) = Real.exp (-(z / 2)) := by
    rw [← Real.exp_add]; congr 1; ring
  field_simp
  linear_combination -2 * hmul

theorem unitSumGate_sub_neg {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (z : ℝ) :
    ψ z - ψ (-z) = oddGateFactor ψ z := by
  unfold oddGateFactor
  linarith [hψ z]

section VectorGLU

variable {J U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
  [NormedAddCommGroup D] [NormedSpace ℝ D]

/-- Single gated-linear-unit write `(act ⟨w, x⟩ * ⟨u, x⟩) • d`. -/
def gluWrite (act : ℝ → ℝ) (w u : U) (d : D) (x : U) : D :=
  (act (inner ℝ w x) * inner ℝ u x) • d

/-- Single SwiGLU write `(silu ⟨w, x⟩ * ⟨u, x⟩) • d`. -/
noncomputable def swigluWrite (w u : U) (d : D) (x : U) : D :=
  gluWrite silu w u d x

/-- Single pure bilinear neuron `(⟨w, x⟩ * ⟨u, x⟩) • d`. -/
def bilinearUnit (w u : U) (d : D) (x : U) : D :=
  (inner ℝ w x * inner ℝ u x) • d

/-- Multi-neuron gated MLP over a finite index set `s`. -/
def gluMLP (s : Finset J) (act : ℝ → ℝ) (w u : J → U) (d : J → D) (x : U) : D :=
  ∑ j ∈ s, gluWrite act (w j) (u j) (d j) x

/-- Multi-neuron pure bilinear MLP over a finite index set `s`. -/
def bilinearMLP (s : Finset J) (w u : J → U) (d : J → D) (x : U) : D :=
  ∑ j ∈ s, bilinearUnit (w j) (u j) (d j) x

/-- Single-unit odd-part write of a unit-sum GLU neuron. -/
def gluOddWrite (ψ : ℝ → ℝ) (w u : U) (d : D) (x : U) : D :=
  ((inner ℝ w x * inner ℝ u x) * oddGateFactor ψ (inner ℝ w x)) • d

/-- Multi-neuron odd-part write of a unit-sum GLU MLP. -/
def gluOddMLP (s : Finset J) (ψ : ℝ → ℝ) (w u : J → U) (d : J → D) (x : U) : D :=
  ∑ j ∈ s, gluOddWrite ψ (w j) (u j) (d j) x

/-- Symmetric bilinear tensor `(x, y) ↦ ∑_j ((⟨w_j, x⟩⟨u_j, y⟩ + ⟨w_j, y⟩⟨u_j, x⟩) / 2) • d_j`. -/
noncomputable def symBilinearTensor (s : Finset J) (w u : J → U) (d : J → D) (x y : U) : D :=
  ∑ j ∈ s, (((inner ℝ (w j) x * inner ℝ (u j) y) +
    (inner ℝ (w j) y * inner ℝ (u j) x)) / 2) • d j

theorem symBilinearTensor_diag (s : Finset J) (w u : J → U) (d : J → D) (x : U) :
    symBilinearTensor s w u d x x = bilinearMLP s w u d x := by
  unfold symBilinearTensor bilinearMLP bilinearUnit
  refine Finset.sum_congr rfl fun j _ => ?_
  congr 1; ring

theorem gluWrite_even_eq_bilinear {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) (w u : U) (d : D) (x : U) :
    gluWrite (gatedAct ψ) w u d x + gluWrite (gatedAct ψ) w u d (-x) = bilinearUnit w u d x := by
  unfold gluWrite gatedAct bilinearUnit
  rw [inner_neg_right, inner_neg_right, ← add_smul]
  congr 1
  linear_combination (inner ℝ w x * inner ℝ u x) * hψ (inner ℝ w x)

theorem glu_even_eq_bilinear (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u : J → U) (d : J → D) (x : U) :
    gluMLP s (gatedAct ψ) w u d x + gluMLP s (gatedAct ψ) w u d (-x) = bilinearMLP s w u d x := by
  unfold gluMLP bilinearMLP
  rw [← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun j _ => gluWrite_even_eq_bilinear hψ (w j) (u j) (d j) x

theorem swiglu_even_eq_bilinear (s : Finset J) (w u : J → U) (d : J → D) (x : U) :
    (∑ j ∈ s, swigluWrite (w j) (u j) (d j) x) +
      (∑ j ∈ s, swigluWrite (w j) (u j) (d j) (-x)) =
      bilinearMLP s w u d x := by
  have h := glu_even_eq_bilinear s unitSumGate_sigmoid w u d x
  simpa only [gluMLP, gatedAct_sigmoid_eq_silu, swigluWrite] using h

theorem bilinearMLP_smul (s : Finset J) (w u : J → U) (d : J → D) (t : ℝ) (x : U) :
    bilinearMLP s w u d (t • x) = (t ^ 2) • bilinearMLP s w u d x := by
  unfold bilinearMLP bilinearUnit
  rw [Finset.smul_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_right, real_inner_smul_right, smul_smul]
  congr 1; ring

theorem gluMLP_gauge_invariant (s : Finset J) (act : ℝ → ℝ) (w u : J → U) (d : J → D)
    (α : J → ℝ) (hα : ∀ j ∈ s, α j ≠ 0) (x : U) :
    gluMLP s act w (fun j => α j • u j) (fun j => (α j)⁻¹ • d j) x =
      gluMLP s act w u d x := by
  unfold gluMLP gluWrite
  refine Finset.sum_congr rfl fun j hj => ?_
  have hne := hα j hj
  rw [real_inner_smul_left, smul_smul]
  congr 1; field_simp [hne]

end VectorGLU

/-- Bias-free matrix GLU block `x ↦ W_d ((W_g x) ⊙ ψ(W_g x) ⊙ (W_u x))`. -/
def gluMatrix {m n p : ℕ} (ψ : ℝ → ℝ) (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) : Fin p → ℝ :=
  Wd.mulVec fun i => gatedAct ψ (Wg.mulVec x i) * Wu.mulVec x i

/-- Bias-free matrix bilinear block `x ↦ W_d ((W_g x) ⊙ (W_u x))`. -/
def bilinearMLPMatrix {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) : Fin p → ℝ :=
  Wd.mulVec (Wg.mulVec x * Wu.mulVec x)

theorem gluMatrix_even_eq_bilinear {m n p : ℕ} {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) :
    gluMatrix ψ Wg Wu Wd x + gluMatrix ψ Wg Wu Wd (-x) = bilinearMLPMatrix Wg Wu Wd x := by
  unfold gluMatrix bilinearMLPMatrix
  rw [← Matrix.mulVec_add]
  congr 1; funext i
  simp only [Pi.add_apply, Pi.mul_apply, Matrix.mulVec_neg, Pi.neg_apply, gatedAct]
  linear_combination (Wg.mulVec x i * Wu.mulVec x i) * hψ (Wg.mulVec x i)

section PreNormResidual

variable {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- RMSNorm / LayerNorm scale denominator `σ(z) = √(ε + ‖z‖² / D)`. -/
noncomputable def normScale (D eps : ℝ) (z : E) : ℝ :=
  Real.sqrt (eps + ‖z‖ ^ 2 / D)

/-- Normalized vector `z / σ(z)`. -/
noncomputable def normVec (D eps : ℝ) (z : E) : E :=
  (normScale D eps z)⁻¹ • z

/-- Bias-free pre-norm normalized activation `Γ (C x / σ(C x))`. -/
noncomputable def prenormVec (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (x : E) : E :=
  Γ (normVec D eps (C x))

/-- Pre-norm GLU residual block `B(x) = x + GLU(Γ (C x / σ(C x)))`. -/
noncomputable def prenormGLUResidual (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (s : Finset J)
    (act : ℝ → ℝ) (w u d : J → E) (x : E) : E :=
  x + gluMLP s act w u d (prenormVec D eps C Γ x)

theorem prenorm_glu_residual_antipodal_collapse {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps)
    (C Γ : E →ₗ[ℝ] E) (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → E) (x : E) :
    prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d x +
        prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (-x) =
      (eps + ‖C x‖ ^ 2 / D)⁻¹ • bilinearMLP s w u d (Γ (C x)) := by
  have hneg : prenormVec D eps C Γ (-x) = -prenormVec D eps C Γ x := by
    unfold prenormVec normVec normScale
    rw [map_neg, norm_neg, smul_neg, map_neg]
  unfold prenormGLUResidual
  have hskip :
      (x + gluMLP s (gatedAct ψ) w u d (prenormVec D eps C Γ x)) +
        (-x + gluMLP s (gatedAct ψ) w u d (prenormVec D eps C Γ (-x))) =
      gluMLP s (gatedAct ψ) w u d (prenormVec D eps C Γ x) +
        gluMLP s (gatedAct ψ) w u d (-(prenormVec D eps C Γ x)) := by
    rw [hneg]; abel
  have hsq : (normScale D eps (C x)) ^ 2 = eps + ‖C x‖ ^ 2 / D :=
    Real.sq_sqrt (by positivity)
  rw [hskip, glu_even_eq_bilinear s hψ]
  unfold prenormVec normVec
  rw [map_smul, bilinearMLP_smul, inv_pow, hsq]

end PreNormResidual

end GLUAndPreNormPrimitives

section CanonicalSimplexETFPrimitive

/-- Optimal pairwise inner product `-1 / (K - 1)` of a `K`-class Simplex ETF. -/
noncomputable def simplexCoherence (K : ℕ) : ℝ :=
  -(1 / ((K : ℝ) - 1))

/-- Explicit canonical Simplex ETF realization in `ℝ^K` (living in the `(K - 1)`-dimensional
zero-sum hyperplane): `v_i = √(K / (K - 1)) (e_i - (1/K) ∑_j e_j)`. -/
noncomputable def canonicalSimplexETF (K : ℕ) (i : Fin K) : EuclideanSpace ℝ (Fin K) :=
  Real.sqrt ((K : ℝ) / ((K : ℝ) - 1)) •
    (EuclideanSpace.single i (1 : ℝ) -
      ((K : ℝ)⁻¹) • ∑ j : Fin K, EuclideanSpace.single j (1 : ℝ))

private theorem inner_single_one {K : ℕ} (i j : Fin K) :
    inner ℝ (EuclideanSpace.single i (1 : ℝ)) (EuclideanSpace.single j (1 : ℝ)) =
      if i = j then (1 : ℝ) else 0 := by
  rw [EuclideanSpace.inner_single_left]
  simp [PiLp.single_apply]

private theorem inner_single_sum_ones {K : ℕ} (i : Fin K) :
    inner ℝ (EuclideanSpace.single i (1 : ℝ)) (∑ j : Fin K, EuclideanSpace.single j (1 : ℝ)) = 1 := by
  rw [inner_sum]; simp_rw [inner_single_one]; simp

private theorem inner_sum_ones_self (K : ℕ) :
    inner ℝ (∑ j : Fin K, EuclideanSpace.single j (1 : ℝ))
      (∑ l : Fin K, EuclideanSpace.single l (1 : ℝ)) = (K : ℝ) := by
  rw [sum_inner]; simp_rw [inner_single_sum_ones]; simp

theorem canonicalSimplexETF_inner {K : ℕ} (hK : 2 ≤ K) (i j : Fin K) :
    inner ℝ (canonicalSimplexETF K i) (canonicalSimplexETF K j) =
      if i = j then 1 else simplexCoherence K := by
  unfold canonicalSimplexETF simplexCoherence
  have hKpos : (0 : ℝ) < (K : ℝ) := Nat.cast_pos.mpr (by omega)
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (K : ℝ) := Nat.ofNat_le_cast.mpr hK; linarith
  let s : EuclideanSpace ℝ (Fin K) := ∑ l : Fin K, EuclideanSpace.single l (1 : ℝ)
  have h1 : inner ℝ (EuclideanSpace.single i (1 : ℝ)) s = 1 := inner_single_sum_ones i
  have h2 : inner ℝ s (EuclideanSpace.single j (1 : ℝ)) = 1 := by
    rw [real_inner_comm]; exact inner_single_sum_ones j
  have h3 : inner ℝ s s = (K : ℝ) := inner_sum_ones_self K
  rw [real_inner_smul_left, real_inner_smul_right]
  have hscale :
      Real.sqrt ((K : ℝ) / ((K : ℝ) - 1)) * Real.sqrt ((K : ℝ) / ((K : ℝ) - 1)) =
        (K : ℝ) / ((K : ℝ) - 1) :=
    Real.mul_self_sqrt (div_nonneg hKpos.le hKm1.le)
  have hexp :
      inner ℝ (EuclideanSpace.single i (1 : ℝ) - (K : ℝ)⁻¹ • s)
        (EuclideanSpace.single j (1 : ℝ) - (K : ℝ)⁻¹ • s) =
        (if i = j then (1 : ℝ) else 0) - (K : ℝ)⁻¹ := by
    rw [inner_sub_left, inner_sub_right, inner_sub_right,
      real_inner_smul_left, real_inner_smul_right, real_inner_smul_left, real_inner_smul_right,
      inner_single_one, h1, h2, h3]
    field_simp [hKpos.ne']; ring
  change Real.sqrt ((K : ℝ) / ((K : ℝ) - 1)) *
      (Real.sqrt ((K : ℝ) / ((K : ℝ) - 1)) *
        inner ℝ (EuclideanSpace.single i (1 : ℝ) - (K : ℝ)⁻¹ • s)
          (EuclideanSpace.single j (1 : ℝ) - (K : ℝ)⁻¹ • s)) = _
  rw [← mul_assoc, hscale, hexp]
  split_ifs with hij
  · field_simp [hKpos.ne', hKm1.ne']
  · field_simp [hKpos.ne', hKm1.ne']; ring

theorem canonicalSimplexETF_norm_eq_one {K : ℕ} (hK : 2 ≤ K) (i : Fin K) :
    ‖canonicalSimplexETF K i‖ = 1 := by
  have hsq : ‖canonicalSimplexETF K i‖ ^ 2 = 1 := by
    rw [← real_inner_self_eq_norm_sq, canonicalSimplexETF_inner hK i i, if_pos rfl]
  nlinarith [norm_nonneg (canonicalSimplexETF K i)]

theorem canonicalSimplexETF_sum_zero {K : ℕ} (hK : 2 ≤ K) :
    ∑ i : Fin K, canonicalSimplexETF K i = 0 := by
  have hKpos : (0 : ℝ) < (K : ℝ) := Nat.cast_pos.mpr (by omega)
  unfold canonicalSimplexETF
  rw [← Finset.smul_sum, Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ,
    Fintype.card_fin, ← Nat.cast_smul_eq_nsmul ℝ, smul_smul, mul_inv_cancel₀ hKpos.ne',
    one_smul, sub_self, smul_zero]

end CanonicalSimplexETFPrimitive

end Foundations

/-! ## Part I — Eigenvalue-Free Welch Bound, ETF Exactness, Cancellation Floor & Preservation Wall -/

section WelchBound

/-- Feature Gram matrix `G = Fᵀ * F` (`G i j = ⟨f_i, f_j⟩`). -/
def gram {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ) : Matrix (Fin M) (Fin M) ℝ :=
  F.transpose * F

/-- Frame operator `S = F * Fᵀ` on `ℝᵈ`. -/
def frameOp {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ) : Matrix (Fin d) (Fin d) ℝ :=
  F * F.transpose

/-- A dictionary of `M` unit-norm feature columns in `ℝᵈ`: `∀ j, (Fᵀ F) j j = 1`. -/
def IsUnitDictionary {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ) : Prop :=
  ∀ j : Fin M, gram F j j = 1

/-- Squared Welch coherence threshold `μ_W² = (M - d) / (d * (M - 1))`. -/
noncomputable def welchSq (d M : ℕ) : ℝ :=
  ((M : ℝ) - (d : ℝ)) / ((d : ℝ) * ((M : ℝ) - 1))

/-- Welch coherence threshold `μ_W = √((M - d) / (d * (M - 1)))`. -/
noncomputable def welchBound (d M : ℕ) : ℝ :=
  Real.sqrt (welchSq d M)

theorem welchSq_pos {d M : ℕ} (hd : 0 < d) (hM : d < M) : 0 < welchSq d M := by
  unfold welchSq
  have hd_pos : (0 : ℝ) < (d : ℝ) := Nat.cast_pos.mpr hd
  have hM_gt : (d : ℝ) < (M : ℝ) := Nat.cast_lt.mpr hM
  have hM1_pos : (0 : ℝ) < (M : ℝ) - 1 := by
    have : (1 : ℝ) < (M : ℝ) := by exact_mod_cast (show 1 < M by omega)
    linarith
  exact div_pos (sub_pos.mpr hM_gt) (mul_pos hd_pos hM1_pos)

theorem welchBound_pos {d M : ℕ} (hd : 0 < d) (hM : d < M) : 0 < welchBound d M :=
  Real.sqrt_pos.mpr (welchSq_pos hd hM)

/-- Equality of squared Frobenius norms `tr(G²) = tr(S²)` for `G = Fᵀ F` and `S = F Fᵀ`. -/
theorem trace_gram_sq_eq_trace_frameOp_sq {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ) :
    (gram F * gram F).trace = (frameOp F * frameOp F).trace := by
  have h := coupling_fro d d M F F.transpose
  have hS : (F * F.transpose).transpose = F * F.transpose := by
    rw [Matrix.transpose_mul, Matrix.transpose_transpose]
  rw [hS, Matrix.transpose_transpose] at h
  exact h.symm

/-- Trace of the frame operator equals `M` for any unit-norm dictionary. -/
theorem trace_frameOp_eq_card {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ)
    (hunit : IsUnitDictionary F) :
    (frameOp F).trace = (M : ℝ) := by
  unfold frameOp
  rw [Matrix.trace_mul_comm]
  change (gram F).trace = (M : ℝ)
  simp only [Matrix.trace, Matrix.diag]
  rw [Finset.sum_congr rfl (fun j _ => hunit j)]
  simp

theorem trace_sq_of_symm {k : ℕ} (S : Matrix (Fin k) (Fin k) ℝ) (hsym : S.transpose = S) :
    (S * S).trace = ∑ a : Fin k, ∑ b : Fin k, (S a b) ^ 2 := by
  simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply]
  apply Finset.sum_congr rfl
  intro a _
  apply Finset.sum_congr rfl
  intro b _
  have hab : S b a = S a b := by
    have := congrFun (congrFun hsym a) b
    simpa [Matrix.transpose_apply] using this
  rw [hab, sq]

theorem frameOp_transpose {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ) :
    (frameOp F).transpose = frameOp F := by
  unfold frameOp; rw [Matrix.transpose_mul, Matrix.transpose_transpose]

theorem gram_transpose {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ) :
    (gram F).transpose = gram F := by
  unfold gram; rw [Matrix.transpose_mul, Matrix.transpose_transpose]

/-- **Exact Frame-Potential Excess Identity (Zero Eigenvalues Required):**
For any unit dictionary `F` in `ℝᵈ` (`d > 0`),
`tr(S²) = M² / d + ∑_{a, b} (S a b - (M / d) δ_{ab})²`. -/
theorem frameOp_sq_trace_exact_excess {d M : ℕ} (hd : 0 < d)
    (F : Matrix (Fin d) (Fin M) ℝ) (hunit : IsUnitDictionary F) :
    (frameOp F * frameOp F).trace =
      (M : ℝ) ^ 2 / (d : ℝ) +
        ∑ a : Fin d, ∑ b : Fin d,
          (frameOp F a b - ((M : ℝ) / (d : ℝ)) * (1 : Matrix (Fin d) (Fin d) ℝ) a b) ^ 2 := by
  let c : ℝ := (M : ℝ) / (d : ℝ)
  let D : Matrix (Fin d) (Fin d) ℝ := frameOp F - c • (1 : Matrix (Fin d) (Fin d) ℝ)
  have hDsym : D.transpose = D := by
    dsimp only [D]
    rw [Matrix.transpose_sub, Matrix.transpose_smul, Matrix.transpose_one, frameOp_transpose]
  have hDsum : (D * D).trace =
      ∑ a : Fin d, ∑ b : Fin d,
        (frameOp F a b - c * (1 : Matrix (Fin d) (Fin d) ℝ) a b) ^ 2 := by
    rw [trace_sq_of_symm D hDsym]
    apply Finset.sum_congr rfl
    intro a _
    apply Finset.sum_congr rfl
    intro b _
    simp [D, smul_eq_mul]
  have hDexpand : (D * D).trace = (frameOp F * frameOp F).trace - (M : ℝ) ^ 2 / (d : ℝ) := by
    have hd_ne : (d : ℝ) ≠ 0 := ne_of_gt (Nat.cast_pos.mpr hd)
    dsimp only [D]
    simp only [Matrix.sub_mul, Matrix.mul_sub, Matrix.smul_mul, Matrix.mul_smul,
      Matrix.one_mul, Matrix.mul_one, Matrix.trace_sub, Matrix.trace_smul,
      trace_frameOp_eq_card F hunit]
    have htr1 : (1 : Matrix (Fin d) (Fin d) ℝ).trace = (d : ℝ) := by simp [Matrix.trace]
    rw [htr1]
    simp only [smul_eq_mul, c]
    field_simp [hd_ne]
    ring
  linarith [hDsum, hDexpand]

/-- **Exact Off-Diagonal Coherence Excess Identity:**
`∑_{i ≠ j} ⟨f_i, f_j⟩² = M (M - d) / d + ∑_{a, b} (S a b - (M / d) δ_{ab})²`. -/
theorem welch_offdiag_sum_exact_excess {d M : ℕ} (hd : 0 < d)
    (F : Matrix (Fin d) (Fin M) ℝ) (hunit : IsUnitDictionary F) :
    (∑ i : Fin M, ∑ j ∈ Finset.univ.erase i, (gram F i j) ^ 2) =
      (M : ℝ) * ((M : ℝ) - (d : ℝ)) / (d : ℝ) +
        ∑ a : Fin d, ∑ b : Fin d,
          (frameOp F a b - ((M : ℝ) / (d : ℝ)) * (1 : Matrix (Fin d) (Fin d) ℝ) a b) ^ 2 := by
  have hG : (gram F * gram F).trace =
      (M : ℝ) + ∑ i : Fin M, ∑ j ∈ Finset.univ.erase i, (gram F i j) ^ 2 := by
    rw [trace_sq_of_symm (gram F) (gram_transpose F)]
    have hsplit : ∀ i : Fin M,
        (∑ j : Fin M, (gram F i j) ^ 2) =
          (1 : ℝ) + ∑ j ∈ Finset.univ.erase i, (gram F i j) ^ 2 := by
      intro i
      rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i), hunit i, one_pow]
    simp_rw [hsplit, Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ,
      Fintype.card_fin, nsmul_eq_mul, mul_one]
  have hS := frameOp_sq_trace_exact_excess hd F hunit
  have heq := trace_gram_sq_eq_trace_frameOp_sq F
  have hd_ne : (d : ℝ) ≠ 0 := ne_of_gt (Nat.cast_pos.mpr hd)
  have halg : (M : ℝ) ^ 2 / (d : ℝ) - (M : ℝ) = (M : ℝ) * ((M : ℝ) - (d : ℝ)) / (d : ℝ) := by
    field_simp [hd_ne]
  linarith

/-- **Sum-of-Squares Welch Lower Bound:** `M (M - d) / d ≤ ∑_{i ≠ j} ⟨f_i, f_j⟩²`. -/
theorem welch_offdiag_sum_ge {d M : ℕ} (hd : 0 < d)
    (F : Matrix (Fin d) (Fin M) ℝ) (hunit : IsUnitDictionary F) :
    (M : ℝ) * ((M : ℝ) - (d : ℝ)) / (d : ℝ) ≤
      ∑ i : Fin M, ∑ j ∈ Finset.univ.erase i, (gram F i j) ^ 2 := by
  rw [welch_offdiag_sum_exact_excess hd F hunit]
  have hnn : 0 ≤ ∑ a : Fin d, ∑ b : Fin d,
      (frameOp F a b - ((M : ℝ) / (d : ℝ)) * (1 : Matrix (Fin d) (Fin d) ℝ) a b) ^ 2 :=
    Finset.sum_nonneg (fun _ _ => Finset.sum_nonneg (fun _ _ => sq_nonneg _))
  linarith

/-- **Tight-Frame Equality Characterization:**
The off-diagonal coherence sum attains `M (M - d) / d` **if and only if** `F Fᵀ = (M / d) • 1`. -/
theorem welch_offdiag_sum_eq_iff_tight {d M : ℕ} (hd : 0 < d)
    (F : Matrix (Fin d) (Fin M) ℝ) (hunit : IsUnitDictionary F) :
    (∑ i : Fin M, ∑ j ∈ Finset.univ.erase i, (gram F i j) ^ 2) =
        (M : ℝ) * ((M : ℝ) - (d : ℝ)) / (d : ℝ) ↔
      frameOp F = ((M : ℝ) / (d : ℝ)) • (1 : Matrix (Fin d) (Fin d) ℝ) := by
  rw [welch_offdiag_sum_exact_excess hd F hunit, add_eq_left]
  constructor
  · intro hz
    have h1 := (Finset.sum_eq_zero_iff_of_nonneg
      (fun a (_ : a ∈ Finset.univ) => Finset.sum_nonneg (fun b _ => sq_nonneg _))).mp hz
    ext a b
    have h2 := (Finset.sum_eq_zero_iff_of_nonneg
      (fun b (_ : b ∈ Finset.univ) => sq_nonneg _)).mp (h1 a (Finset.mem_univ a))
    have hab := sq_eq_zero_iff.mp (h2 b (Finset.mem_univ b))
    simp only [Matrix.smul_apply, smul_eq_mul]
    linarith
  · intro htight
    apply Finset.sum_eq_zero
    intro a _
    apply Finset.sum_eq_zero
    intro b _
    have hab := congrFun (congrFun htight a) b
    simp only [Matrix.smul_apply, smul_eq_mul] at hab
    rw [hab, sub_self, zero_pow two_ne_zero]

private theorem sum_offdiag_const {M : ℕ} (hM : 1 ≤ M) (c : ℝ) :
    (∑ i : Fin M, ∑ _j ∈ Finset.univ.erase i, c) = (M : ℝ) * ((M : ℝ) - 1) * c := by
  have hinner : ∀ i : Fin M, (∑ _j ∈ Finset.univ.erase i, c) = ((M : ℝ) - 1) * c := by
    intro i
    rw [Finset.sum_const, Finset.card_erase_of_mem (Finset.mem_univ i), Finset.card_univ,
      Fintype.card_fin, nsmul_eq_mul, Nat.cast_sub hM, Nat.cast_one]
  simp_rw [hinner, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  ring

/-- **Sharp Welch Coherence Floor (Squared Form):**
For EVERY oversubscribed unit dictionary (`0 < d < M`), there exists a distinct feature pair
`i ≠ j` with `(M - d) / (d (M - 1)) ≤ ⟨f_i, f_j⟩²`. -/
theorem welch_coherence_sq_floor {d M : ℕ} (hd : 0 < d) (hM : d < M)
    (F : Matrix (Fin d) (Fin M) ℝ) (hunit : IsUnitDictionary F) :
    ∃ i j : Fin M, i ≠ j ∧ welchSq d M ≤ (gram F i j) ^ 2 := by
  by_contra hnone
  push Not at hnone
  have hM1 : 1 ≤ M := by omega
  have hM_gt1 : 1 < M := by omega
  have hstrict : (∑ i : Fin M, ∑ j ∈ Finset.univ.erase i, (gram F i j) ^ 2) <
      ∑ i : Fin M, ∑ _j ∈ Finset.univ.erase i, welchSq d M := by
    apply Finset.sum_lt_sum
    · intro i _
      apply Finset.sum_le_sum
      intro j hj
      exact (hnone i j (Finset.ne_of_mem_erase hj).symm).le
    · refine ⟨⟨0, by omega⟩, Finset.mem_univ _, ?_⟩
      apply Finset.sum_lt_sum
      · intro j hj
        exact (hnone ⟨0, by omega⟩ j (Finset.ne_of_mem_erase hj).symm).le
      · refine ⟨⟨1, by omega⟩, Finset.mem_erase.mpr ⟨by simp [Fin.ext_iff], Finset.mem_univ _⟩, ?_⟩
        exact hnone ⟨0, by omega⟩ ⟨1, by omega⟩ (by simp [Fin.ext_iff])
  rw [sum_offdiag_const hM1] at hstrict
  have hM1_ne : (M : ℝ) - 1 ≠ 0 := by
    have : (1 : ℝ) < (M : ℝ) := Nat.one_lt_cast.mpr hM_gt1
    linarith
  have hd_ne : (d : ℝ) ≠ 0 := ne_of_gt (Nat.cast_pos.mpr hd)
  have hprod : (M : ℝ) * ((M : ℝ) - 1) * welchSq d M =
      (M : ℝ) * ((M : ℝ) - (d : ℝ)) / (d : ℝ) := by
    unfold welchSq; field_simp [hM1_ne, hd_ne]
  have hge := welch_offdiag_sum_ge hd F hunit
  linarith

/-- **Sharp Welch Coherence Floor (Absolute Inner-Product Form):**
For EVERY oversubscribed unit dictionary (`0 < d < M`), there exists a distinct feature pair
`i ≠ j` with `√((M - d) / (d (M - 1))) ≤ |⟨f_i, f_j⟩|`. -/
theorem welch_coherence_abs_floor {d M : ℕ} (hd : 0 < d) (hM : d < M)
    (F : Matrix (Fin d) (Fin M) ℝ) (hunit : IsUnitDictionary F) :
    ∃ i j : Fin M, i ≠ j ∧ welchBound d M ≤ |gram F i j| := by
  rcases welch_coherence_sq_floor hd hM F hunit with ⟨i, j, hij, hsq⟩
  refine ⟨i, j, hij, ?_⟩
  unfold welchBound
  rw [← Real.sqrt_sq (abs_nonneg (gram F i j)), sq_abs]
  exact Real.sqrt_le_sqrt hsq

/-- **Exact Equiangular Tight Frame (ETF) Characterization:**
An oversubscribed unit dictionary (`0 < d < M`) attains the Welch coherence bound
(`∀ i ≠ j, ⟨f_i, f_j⟩² ≤ μ_W²`) **if and only if** it is an Equiangular Tight Frame
(`F Fᵀ = (M / d) • 1` AND `∀ i ≠ j, ⟨f_i, f_j⟩² = μ_W²`). -/
theorem welch_equality_iff_etf {d M : ℕ} (hd : 0 < d) (hM : d < M)
    (F : Matrix (Fin d) (Fin M) ℝ) (hunit : IsUnitDictionary F) :
    (∀ i j : Fin M, i ≠ j → (gram F i j) ^ 2 ≤ welchSq d M) ↔
      (frameOp F = ((M : ℝ) / (d : ℝ)) • (1 : Matrix (Fin d) (Fin d) ℝ) ∧
        ∀ i j : Fin M, i ≠ j → (gram F i j) ^ 2 = welchSq d M) := by
  constructor
  · intro hle
    have hM1 : 1 ≤ M := by omega
    have hM1_ne : (M : ℝ) - 1 ≠ 0 := by
      have : (1 : ℝ) < (M : ℝ) := Nat.one_lt_cast.mpr (by omega)
      linarith
    have hd_ne : (d : ℝ) ≠ 0 := ne_of_gt (Nat.cast_pos.mpr hd)
    have hsum_le : (∑ i : Fin M, ∑ j ∈ Finset.univ.erase i, (gram F i j) ^ 2) ≤
        (M : ℝ) * ((M : ℝ) - (d : ℝ)) / (d : ℝ) := by
      have h1 : (∑ i : Fin M, ∑ j ∈ Finset.univ.erase i, (gram F i j) ^ 2) ≤
          ∑ i : Fin M, ∑ _j ∈ Finset.univ.erase i, welchSq d M := by
        apply Finset.sum_le_sum
        intro i _
        apply Finset.sum_le_sum
        intro j hj
        exact hle i j (Finset.ne_of_mem_erase hj).symm
      rw [sum_offdiag_const hM1] at h1
      have hprod : (M : ℝ) * ((M : ℝ) - 1) * welchSq d M =
          (M : ℝ) * ((M : ℝ) - (d : ℝ)) / (d : ℝ) := by
        unfold welchSq; field_simp [hM1_ne, hd_ne]
      linarith
    have hsum_eq : (∑ i : Fin M, ∑ j ∈ Finset.univ.erase i, (gram F i j) ^ 2) =
        (M : ℝ) * ((M : ℝ) - (d : ℝ)) / (d : ℝ) :=
      le_antisymm hsum_le (welch_offdiag_sum_ge hd F hunit)
    have htight : frameOp F = ((M : ℝ) / (d : ℝ)) • (1 : Matrix (Fin d) (Fin d) ℝ) :=
      (welch_offdiag_sum_eq_iff_tight hd F hunit).mp hsum_eq
    refine ⟨htight, fun i j hij => ?_⟩
    by_contra hneq
    have hlt : (gram F i j) ^ 2 < welchSq d M := lt_of_le_of_ne (hle i j hij) hneq
    have hsum_lt : (∑ a : Fin M, ∑ b ∈ Finset.univ.erase a, (gram F a b) ^ 2) <
        ∑ a : Fin M, ∑ _b ∈ Finset.univ.erase a, welchSq d M := by
      apply Finset.sum_lt_sum
      · intro a _
        apply Finset.sum_le_sum
        intro b hb
        exact hle a b (Finset.ne_of_mem_erase hb).symm
      · refine ⟨i, Finset.mem_univ i, ?_⟩
        apply Finset.sum_lt_sum
        · intro b hb
          exact hle i b (Finset.ne_of_mem_erase hb).symm
        · exact ⟨j, Finset.mem_erase.mpr ⟨hij.symm, Finset.mem_univ j⟩, hlt⟩
    rw [sum_offdiag_const hM1] at hsum_lt
    have hprod : (M : ℝ) * ((M : ℝ) - 1) * welchSq d M =
        (M : ℝ) * ((M : ℝ) - (d : ℝ)) / (d : ℝ) := by
      unfold welchSq; field_simp [hM1_ne, hd_ne]
    linarith
  · rintro ⟨_, heq⟩ i j hij
    exact (heq i j hij).le

/-- Feature readout fan of a superposition `x = f_{i₀} + ∑_{j ∈ s} c_j f_j` evaluated along
unit feature `f_{i₀}`. -/
def superpositionFan {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ) (i₀ : Fin M)
    (c : Fin M → ℝ) (k : Fin M) : ℝ :=
  if k = i₀ then gram F i₀ i₀ else c k * gram F i₀ k

/-- **General Multi-Feature Superposition Cancellation Floor:**
For any active interfering feature set `s` (`i₀ ∉ s`) with total opposing interference
`I_neg := ∑_{j ∈ s} max (-(c j * ⟨f_{i₀}, f_j⟩)) 0` and net positive readout margin `M_net > 0`:
`1 + 2 * I_neg / M_net ≤ kappa` and `flipRadius ≤ M_net / (M_net + 2 * I_neg)`. -/
theorem superposition_fan_kappa_floor {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ)
    (hunit : IsUnitDictionary F) (i₀ : Fin M) (s : Finset (Fin M)) (hi₀ : i₀ ∉ s)
    (c : Fin M → ℝ)
    (hpos : 0 < fanMargin (insert i₀ s) (superpositionFan F i₀ c)) :
    let fan := superpositionFan F i₀ c
    let M_net := fanMargin (insert i₀ s) fan
    let I_neg := ∑ j ∈ s, max (-(c j * gram F i₀ j)) 0
    1 + 2 * I_neg / M_net ≤ kappa (insert i₀ s) fan ∧
      flipRadius (insert i₀ s) fan ≤ M_net / (M_net + 2 * I_neg) := by
  intro fan M_net I_neg
  have hN_eq : negMass (insert i₀ s) fan = I_neg := by
    unfold negMass
    rw [Finset.sum_insert hi₀]
    have hi0_val : max (-fan i₀) 0 = 0 := by
      have : fan i₀ = 1 := by simp [fan, superpositionFan, hunit i₀]
      rw [this]; norm_num
    rw [hi0_val, zero_add]
    apply Finset.sum_congr rfl
    intro j hj
    have hji : j ≠ i₀ := fun h => hi₀ (h ▸ hj)
    simp [fan, superpositionFan, hji]
  have hG_eq : grossMass (insert i₀ s) fan = M_net + 2 * I_neg := by
    have h1 := posMass_sub_negMass (insert i₀ s) fan
    have h2 := posMass_add_negMass (insert i₀ s) fan
    rw [hN_eq] at h1 h2
    dsimp only [M_net]; linarith
  have hM_ne : M_net ≠ 0 := ne_of_gt hpos
  have hkappa : kappa (insert i₀ s) fan = 1 + 2 * I_neg / M_net := by
    unfold kappa
    change grossMass (insert i₀ s) fan / M_net = 1 + 2 * I_neg / M_net
    rw [hG_eq, add_div, div_self hM_ne]
  have hrad : flipRadius (insert i₀ s) fan = M_net / (M_net + 2 * I_neg) := by
    unfold flipRadius kappa
    change (grossMass (insert i₀ s) fan / M_net)⁻¹ = M_net / (M_net + 2 * I_neg)
    rw [hG_eq, inv_div]
  exact ⟨hkappa.ge, hrad.le⟩

/-- **Welch-Forced Superposition Cancellation & `flipRadius` Ceiling:**
For EVERY oversubscribed unit dictionary `F` (`0 < d < M`) and EVERY opposing amplitude `α > 0`
with `α * μ_W < 1`, there exists a pair `i ≠ j` and sign `σ ∈ {+1, -1}` such that the 2-feature
superposition either already flips sign or suffers `classShare ≥ 1 / (1 - α μ_W)`,
`kappa ≥ (1 + α μ_W) / (1 - α μ_W)`, and `flipRadius ≤ (1 - α μ_W) / (1 + α μ_W) < 1`. -/
theorem welch_forces_superposition_cancellation {d M : ℕ} (hd : 0 < d) (hM : d < M)
    (F : Matrix (Fin d) (Fin M) ℝ) (hunit : IsUnitDictionary F)
    {α : ℝ} (hα : 0 < α) (hαlt : α * welchBound d M < 1) :
    ∃ (i j : Fin M) (σ : ℝ),
      i ≠ j ∧ (σ = 1 ∨ σ = -1) ∧
      let fan := superpositionFan F i (fun _ => σ * α)
      fanMargin {i, j} fan ≤ 0 ∨
        (0 < fanMargin {i, j} fan ∧
          1 / (1 - α * welchBound d M) ≤ classShare {i, j} fan ∧
          (1 + α * welchBound d M) / (1 - α * welchBound d M) ≤ kappa {i, j} fan ∧
          flipRadius {i, j} fan ≤ (1 - α * welchBound d M) / (1 + α * welchBound d M) ∧
          flipRadius {i, j} fan < 1) := by
  rcases welch_coherence_abs_floor hd hM F hunit with ⟨i, j, hij, hcoh⟩
  let σ : ℝ := if 0 ≤ gram F i j then -1 else 1
  have hσ : σ = 1 ∨ σ = -1 := by dsimp only [σ]; split_ifs <;> [right; left] <;> rfl
  refine ⟨i, j, σ, hij, hσ, ?_⟩
  intro fan
  have hj_val : fan j = -(α * |gram F i j|) := by
    simp only [fan, superpositionFan, Ne.symm hij, ↓reduceIte, σ]
    split_ifs with hnonneg
    · rw [abs_of_nonneg hnonneg]; ring
    · rw [abs_of_neg (lt_of_not_ge hnonneg)]; ring
  have hi_val : fan i = 1 := by simp [fan, superpositionFan, hunit i]
  have hnotmem : i ∉ ({j} : Finset (Fin M)) := by simp [hij]
  have hmargin : fanMargin {i, j} fan = 1 - α * |gram F i j| := by
    unfold fanMargin
    rw [Finset.sum_insert hnotmem, Finset.sum_singleton, hi_val, hj_val]; ring
  by_cases hm : fanMargin {i, j} fan ≤ 0
  · exact Or.inl hm
  · right
    have hm_pos : 0 < fanMargin {i, j} fan := lt_of_not_ge hm
    set q : ℝ := α * |gram F i j|
    set q0 : ℝ := α * welchBound d M
    have hq_ge : q0 ≤ q := mul_le_mul_of_nonneg_left hcoh hα.le
    have hq0_pos : 0 < q0 := mul_pos hα (welchBound_pos hd hM)
    have hq_pos : 0 < q := lt_of_lt_of_le hq0_pos hq_ge
    have hpos_eq : posMass {i, j} fan = 1 := by
      unfold posMass
      rw [Finset.sum_insert hnotmem, Finset.sum_singleton, hi_val, hj_val]
      have h1 : max (1 : ℝ) 0 = 1 := max_eq_left zero_le_one
      have h2 : max (-q) 0 = 0 := max_eq_right (by linarith)
      rw [h1, h2, add_zero]
    have hgross_eq : grossMass {i, j} fan = 1 + q := by
      unfold grossMass
      rw [Finset.sum_insert hnotmem, Finset.sum_singleton, hi_val, hj_val,
        abs_one, abs_neg, abs_of_pos hq_pos]
    have hCS_eq : classShare {i, j} fan = 1 / (1 - q) := by unfold classShare; rw [hpos_eq, hmargin]
    have hK_eq : kappa {i, j} fan = (1 + q) / (1 - q) := by unfold kappa; rw [hgross_eq, hmargin]
    have hR_eq : flipRadius {i, j} fan = (1 - q) / (1 + q) := by unfold flipRadius; rw [hK_eq, inv_div]
    have hCS_ge : 1 / (1 - q0) ≤ 1 / (1 - q) := one_div_le_one_div_of_le (by linarith) (by linarith)
    have hK_ge : (1 + q0) / (1 - q0) ≤ (1 + q) / (1 - q) := by
      rw [div_le_div_iff₀ (by linarith) (by linarith)]; nlinarith
    have hR_le : (1 - q) / (1 + q) ≤ (1 - q0) / (1 + q0) := by
      rw [div_le_div_iff₀ (by linarith) (by linarith)]; nlinarith
    have hR_lt1 : (1 - q) / (1 + q) < 1 := by rw [div_lt_one (by linarith)]; linarith
    exact ⟨hm_pos, hCS_eq ▸ hCS_ge, hK_eq ▸ hK_ge, hR_eq ▸ hR_le, hR_eq ▸ hR_lt1⟩

/-- **Welch-Forced Outright Sign Flip (`α * μ_W ≥ 1`):**
Once opposing amplitude reaches `α * μ_W ≥ 1`, EVERY oversubscribed unit dictionary admits a
2-feature superposition whose readout margin flips nonpositive (`fanMargin ≤ 0`). -/
theorem welch_forces_superposition_flip {d M : ℕ} (hd : 0 < d) (hM : d < M)
    (F : Matrix (Fin d) (Fin M) ℝ) (hunit : IsUnitDictionary F)
    {α : ℝ} (hα : 0 < α) (hαge : 1 ≤ α * welchBound d M) :
    ∃ (i j : Fin M) (σ : ℝ),
      i ≠ j ∧ (σ = 1 ∨ σ = -1) ∧
      fanMargin {i, j} (superpositionFan F i (fun _ => σ * α)) ≤ 0 := by
  rcases welch_coherence_abs_floor hd hM F hunit with ⟨i, j, hij, hcoh⟩
  let σ : ℝ := if 0 ≤ gram F i j then -1 else 1
  have hσ : σ = 1 ∨ σ = -1 := by dsimp only [σ]; split_ifs <;> [right; left] <;> rfl
  refine ⟨i, j, σ, hij, hσ, ?_⟩
  have hnotmem : i ∉ ({j} : Finset (Fin M)) := by simp [hij]
  have hi_val : superpositionFan F i (fun _ => σ * α) i = 1 := by simp [superpositionFan, hunit i]
  have hj_val : superpositionFan F i (fun _ => σ * α) j = -(α * |gram F i j|) := by
    simp only [superpositionFan, Ne.symm hij, ↓reduceIte, σ]
    split_ifs with hnonneg
    · rw [abs_of_nonneg hnonneg]; ring
    · rw [abs_of_neg (lt_of_not_ge hnonneg)]; ring
  unfold fanMargin
  rw [Finset.sum_insert hnotmem, Finset.sum_singleton, hi_val, hj_val]
  have hmul : α * welchBound d M ≤ α * |gram F i j| := mul_le_mul_of_nonneg_left hcoh hα.le
  linarith

/-- **Pigeonhole Linear Dependence of Every Oversubscribed Dictionary (`d < M`):**
Whenever `M > d`, the `M` feature vectors in `ℝᵈ` are linearly dependent. -/
theorem oversubscribed_exists_nonzero_kernel {d M : ℕ} (hM : d < M)
    (F : Matrix (Fin d) (Fin M) ℝ) :
    ∃ α : Fin M → ℝ, α ≠ 0 ∧ F.mulVec α = 0 := by
  have hrk := LinearMap.finrank_range_add_finrank_ker (Matrix.toLin' F)
  have hrange : Module.finrank ℝ (LinearMap.range (Matrix.toLin' F)) ≤ d := by
    have hle : Module.finrank ℝ (LinearMap.range (Matrix.toLin' F)) ≤
        Module.finrank ℝ (Fin d → ℝ) := Submodule.finrank_le _
    simpa using hle
  have hdom : Module.finrank ℝ (Fin M → ℝ) = M := by simp
  have hker_pos : 0 < Module.finrank ℝ (LinearMap.ker (Matrix.toLin' F)) := by omega
  have hne_bot : LinearMap.ker (Matrix.toLin' F) ≠ ⊥ := by
    intro hbot; rw [hbot, finrank_bot] at hker_pos; omega
  rcases Submodule.exists_mem_ne_zero_of_ne_bot hne_bot with ⟨α, hmem, hne⟩
  exact ⟨α, hne, LinearMap.mem_ker.mp hmem⟩

/-- If `F` spans `ℝᵈ`, then ZERO nonzero edits preserve all `M` features (`Fᵀ w = 0 → w = 0`). -/
theorem spanning_zero_leakage_only_zero {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ)
    (hspan : LinearMap.range (Matrix.toLin' F) = ⊤) (w : Fin d → ℝ)
    (hzero : F.transpose.mulVec w = 0) : w = 0 := by
  have hdot : ∀ v : Fin d → ℝ, v ⬝ᵥ w = 0 := by
    intro v
    have hv : v ∈ LinearMap.range (Matrix.toLin' F) := by rw [hspan]; trivial
    rcases hv with ⟨α, rfl⟩
    change F.mulVec α ⬝ᵥ w = 0
    rw [dotProduct_comm, Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose,
      hzero, zero_dotProduct]
  funext i
  have hi := hdot (Pi.single i (1 : ℝ))
  simpa [dotProduct, Pi.single_apply] using hi

/-- Every tight frame (`F * Fᵀ = c • 1`, `c ≠ 0`) admits NO nonzero zero-leakage edit. -/
theorem tight_frame_zero_leakage_only_zero {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ)
    (c : ℝ) (hc : c ≠ 0) (htight : frameOp F = c • (1 : Matrix (Fin d) (Fin d) ℝ))
    (w : Fin d → ℝ) (hzero : F.transpose.mulVec w = 0) : w = 0 := by
  have hmul : (F * F.transpose).mulVec w = 0 := by
    rw [← Matrix.mulVec_mulVec, hzero, Matrix.mulVec_zero]
  change frameOp F *ᵥ w = 0 at hmul
  rw [htight, Matrix.smul_mulVec, Matrix.one_mulVec] at hmul
  exact (smul_eq_zero.mp hmul).resolve_left hc

/-- **Tight-Frame Farkas Preservation Wall:**
For ANY tight frame `F` (`F Fᵀ = c • 1`, `c ≠ 0`), ANY target direction `a : Fin d → ℝ`, and
ANY positive margin `τ > 0`, Farkas's Lemma explicitly certifies that NO edit `w` satisfies
`Fᵀ w = 0 ∧ τ ≤ a ⬝ᵥ w`. -/
theorem tight_frame_farkas_preservation_wall {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ)
    (c : ℝ) (hc : c ≠ 0) (htight : frameOp F = c • (1 : Matrix (Fin d) (Fin d) ℝ))
    (a : Fin d → ℝ) (τ : ℝ) (hτ : 0 < τ) :
    ¬ ∃ w : Fin d → ℝ, F.transpose.mulVec w = 0 ∧ τ ≤ a ⬝ᵥ w := by
  let α : Fin M → ℝ := c⁻¹ • (F.transpose.mulVec a)
  have hα_repr : F.mulVec α = a := by
    dsimp only [α]
    rw [Matrix.mulVec_smul, Matrix.mulVec_mulVec]
    change c⁻¹ • (frameOp F).mulVec a = a
    rw [htight, Matrix.smul_mulVec, Matrix.one_mulVec, smul_smul, inv_mul_cancel₀ hc, one_smul]
  let K : ℕ := M + M + 1
  let G : Matrix (Fin K) (Fin d) ℝ := fun k j =>
    if h1 : k.1 < M then F j ⟨k.1, h1⟩
    else if h2 : k.1 < M + M then -F j ⟨k.1 - M, by omega⟩
    else a j
  let b : Fin K → ℝ := fun k => if k.1 < M + M then 0 else -τ
  let lam : Fin K → ℝ := fun k =>
    if h1 : k.1 < M then max (-α ⟨k.1, h1⟩) 0
    else if h2 : k.1 < M + M then max (α ⟨k.1 - M, by omega⟩) 0
    else 1
  have hpos : ∀ k : Fin K, 0 ≤ lam k := by
    intro k; dsimp only [lam]
    split_ifs <;> [exact le_max_right _ _; exact le_max_right _ _; exact zero_le_one]
  have hker : Matrix.vecMul lam G = 0 := by
    funext j
    simp only [Matrix.vecMul, dotProduct, Pi.zero_apply]
    rw [Fin.sum_univ_castSucc]
    have hlast : lam (Fin.last (M + M)) * G (Fin.last (M + M)) j = a j := by
      have h1 : ¬ (M + M < M) := by omega
      simp [lam, G, h1]
    rw [hlast]
    have hfirst : (∑ i : Fin (M + M), lam i.castSucc * G i.castSucc j) = -F.mulVec α j := by
      rw [Fin.sum_univ_add]
      have hpart1 : (∑ i : Fin M, lam (Fin.castAdd M i).castSucc * G (Fin.castAdd M i).castSucc j) =
          ∑ i : Fin M, max (-α i) 0 * F j i := by
        apply Finset.sum_congr rfl; intro i _; have hi : i.1 < M := i.2; simp [lam, G, hi]
      have hpart2 : (∑ i : Fin M, lam (Fin.natAdd M i).castSucc * G (Fin.natAdd M i).castSucc j) =
          ∑ i : Fin M, -(max (α i) 0 * F j i) := by
        apply Finset.sum_congr rfl; intro i _
        have h1 : ¬ (M + i.1 < M) := by omega
        have h2 : M + i.1 < M + M := by omega
        change (if h1' : M + i.1 < M then max (-α ⟨M + i.1, h1'⟩) 0
          else if h2' : M + i.1 < M + M then max (α ⟨M + i.1 - M, by omega⟩) 0 else 1) *
          (if h1' : M + i.1 < M then F j ⟨M + i.1, h1'⟩
          else if h2' : M + i.1 < M + M then -F j ⟨M + i.1 - M, by omega⟩ else a j) =
          -(max (α i) 0 * F j i)
        simp only [h1, h2, ↓reduceDIte]
        have hsub : (⟨M + i.1 - M, by omega⟩ : Fin M) = i :=
          Fin.ext (Nat.add_sub_cancel_left M i.1)
        rw [hsub]; ring
      rw [hpart1, hpart2, ← Finset.sum_add_distrib]
      have hcomb : ∀ i : Fin M,
          max (-α i) 0 * F j i + -(max (α i) 0 * F j i) = -(F j i * α i) := by
        intro i
        have hsplit := max_zero_sub_max_neg_zero (α i)
        calc
          max (-α i) 0 * F j i + -(max (α i) 0 * F j i)
              = -(F j i * (max (α i) 0 - max (-α i) 0)) := by ring
          _ = -(F j i * α i) := by rw [hsplit]
      simp_rw [hcomb, Finset.sum_neg_distrib]; rfl
    rw [hfirst, hα_repr]; ring
  have hneg : lam ⬝ᵥ b < 0 := by
    simp only [dotProduct]
    rw [Fin.sum_univ_castSucc]
    have hzero_sum : (∑ i : Fin (M + M), lam i.castSucc * b i.castSucc) = 0 := by
      apply Finset.sum_eq_zero; intro i _; have hi : i.1 < M + M := i.2; simp [b, hi]
    have hlast : lam (Fin.last (M + M)) * b (Fin.last (M + M)) = -τ := by
      have h1 : ¬ (M + M < M) := by omega
      simp [lam, b, h1]
    rw [hzero_sum, hlast, zero_add]; linarith
  have hfarkas := farkas_rect K d G b lam hpos hker hneg
  rintro ⟨w, hzw, htw⟩
  apply hfarkas
  refine ⟨w, fun k => ?_⟩
  by_cases h1 : k.1 < M
  · have h12 : k.1 < M + M := by omega
    have hG_row : G.mulVec w k = (F.transpose.mulVec w) ⟨k.1, h1⟩ := by
      simp only [Matrix.mulVec, dotProduct, G, h1, ↓reduceDIte, Matrix.transpose_apply]
    have hb_k : b k = 0 := by simp [b, h12]
    rw [hG_row, hb_k, congrFun hzw ⟨k.1, h1⟩, Pi.zero_apply, add_zero]
  · by_cases h2 : k.1 < M + M
    · have hG_row : G.mulVec w k = -(F.transpose.mulVec w) ⟨k.1 - M, by omega⟩ := by
        simp only [Matrix.mulVec, dotProduct, G, h1, h2, ↓reduceDIte, Matrix.transpose_apply,
          neg_mul, Finset.sum_neg_distrib]
      have hb_k : b k = 0 := by simp [b, h2]
      rw [hG_row, hb_k, congrFun hzw ⟨k.1 - M, by omega⟩, Pi.zero_apply, neg_zero, add_zero]
    · have hG_row : G.mulVec w k = a ⬝ᵥ w := by
        simp only [Matrix.mulVec, dotProduct, G, h1, h2, ↓reduceDIte]
      have hb_k : b k = -τ := by simp [b, h2]
      rw [hG_row, hb_k]; linarith

/-- **Superposition–Editability Tradeoff Theorem:**
Every Welch-optimal Equiangular Tight Frame (`0 < d < M`) minimizes worst-case superposition
coherence yet admits NO zero-leakage edit achieving positive margin on any target direction. -/
theorem etf_superposition_editability_tradeoff {d M : ℕ} (hd : 0 < d) (hM : d < M)
    (F : Matrix (Fin d) (Fin M) ℝ) (hunit : IsUnitDictionary F)
    (hwelch : ∀ i j : Fin M, i ≠ j → (gram F i j) ^ 2 ≤ welchSq d M)
    (a : Fin d → ℝ) (τ : ℝ) (hτ : 0 < τ) :
    (frameOp F = ((M : ℝ) / (d : ℝ)) • (1 : Matrix (Fin d) (Fin d) ℝ) ∧
      ∀ i j : Fin M, i ≠ j → (gram F i j) ^ 2 = welchSq d M) ∧
    (¬ ∃ w : Fin d → ℝ, F.transpose.mulVec w = 0 ∧ τ ≤ a ⬝ᵥ w) := by
  have hetf := (welch_equality_iff_etf hd hM F hunit).mp hwelch
  have hc_ne : ((M : ℝ) / (d : ℝ)) ≠ 0 :=
    ne_of_gt (div_pos (Nat.cast_pos.mpr (by omega)) (Nat.cast_pos.mpr hd))
  exact ⟨hetf, tight_frame_farkas_preservation_wall F ((M : ℝ) / (d : ℝ)) hc_ne hetf.1 a τ hτ⟩

end WelchBound

/-! ## Part II — SAE Support Recovery, Universal `∀ k ≥ 1` Sharpness & Feature Absorption -/

section SAESupportAndAbsorption

section PreActivationAndSupport

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
variable {ι : Type*}

/-- Every dictionary atom has unit Euclidean norm. -/
def IsUnitDict (D : ι → E) : Prop :=
  ∀ i : ι, ‖D i‖ = 1

/-- Pairwise mutual coherence bound `|⟨D_i, D_j⟩| ≤ μ` for all distinct atoms `i ≠ j`. -/
def MutualCoherence (D : ι → E) (μ : ℝ) : Prop :=
  ∀ i j : ι, i ≠ j → |inner ℝ (D i) (D j)| ≤ μ

/-- `k`-sparse signal `x = ∑_{l ∈ S} c_l • D_l`. -/
def sparseSignal (D : ι → E) (S : Finset ι) (c : ι → ℝ) : E :=
  ∑ l ∈ S, c l • D l

private theorem sum_abs_cross_le {D : ι → E} {T : Finset ι} {μ c_max : ℝ} {c : ι → ℝ} {i : ι}
    (hcoh : MutualCoherence D μ) (hc : ∀ l ∈ T, |c l| ≤ c_max) (hne : ∀ l ∈ T, i ≠ l) :
    ∑ l ∈ T, |c l * inner ℝ (D i) (D l)| ≤ (T.card : ℝ) * μ * c_max := by
  calc ∑ l ∈ T, |c l * inner ℝ (D i) (D l)|
      ≤ ∑ _l ∈ T, μ * c_max := Finset.sum_le_sum fun l hl => by
        rw [abs_mul, mul_comm]
        exact mul_le_mul (hcoh i l (hne l hl)) (hc l hl) (abs_nonneg _)
          (le_trans (abs_nonneg _) (hcoh i l (hne l hl)))
    _ = (T.card : ℝ) * μ * c_max := by simp [mul_assoc]

theorem encoder_true_preact_eq [DecidableEq ι] {D : ι → E} (S : Finset ι) (c : ι → ℝ)
    {i : ι} (hi : i ∈ S) (hunit : ‖D i‖ = 1) :
    inner ℝ (D i) (sparseSignal D S c) =
      c i + ∑ l ∈ S.erase i, c l * inner ℝ (D i) (D l) := by
  unfold sparseSignal
  rw [inner_sum, ← Finset.add_sum_erase _ _ hi, real_inner_smul_right,
    real_inner_self_eq_norm_sq, hunit]
  simp only [one_pow, mul_one, real_inner_smul_right]

theorem encoder_false_preact_eq (D : ι → E) (S : Finset ι) (c : ι → ℝ) (j : ι) :
    inner ℝ (D j) (sparseSignal D S c) = ∑ l ∈ S, c l * inner ℝ (D j) (D l) := by
  unfold sparseSignal; rw [inner_sum]
  exact Finset.sum_congr rfl fun _ _ => real_inner_smul_right _ _ _

/-- **Active-Atom Pre-Activation Lower Bound:** `c_min - (|S| - 1) μ c_max ≤ ⟨D_i, x⟩`. -/
theorem encoder_true_preact_lower [DecidableEq ι] {D : ι → E} {S : Finset ι} {μ c_min c_max : ℝ}
    {c : ι → ℝ} (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (hc : ∀ l ∈ S, c_min ≤ c l ∧ |c l| ≤ c_max) {i : ι} (hi : i ∈ S) :
    c_min - ((S.card - 1 : ℕ) : ℝ) * μ * c_max ≤ inner ℝ (D i) (sparseSignal D S c) := by
  rw [encoder_true_preact_eq S c hi (hunit i)]
  have hbound : |∑ l ∈ S.erase i, c l * inner ℝ (D i) (D l)| ≤
      ((S.card - 1 : ℕ) : ℝ) * μ * c_max := by
    have h := le_trans (Finset.abs_sum_le_sum_abs _ _)
      (sum_abs_cross_le (T := S.erase i) (i := i) hcoh
        (fun l hl => (hc l (Finset.mem_erase.mp hl).2).2)
        (fun l hl => (Finset.mem_erase.mp hl).1.symm))
    rwa [Finset.card_erase_of_mem hi] at h
  linarith [(hc i hi).1, (abs_le.mp hbound).1]

/-- **Inactive-Atom Pre-Activation Upper Bound:** `|⟨D_j, x⟩| ≤ |S| μ c_max`. -/
theorem encoder_false_preact_abs_upper {D : ι → E} {S : Finset ι} {μ c_max : ℝ} {c : ι → ℝ}
    (hcoh : MutualCoherence D μ) (hc : ∀ l ∈ S, |c l| ≤ c_max) {j : ι} (hj : j ∉ S) :
    |inner ℝ (D j) (sparseSignal D S c)| ≤ (S.card : ℝ) * μ * c_max := by
  rw [encoder_false_preact_eq]
  exact le_trans (Finset.abs_sum_le_sum_abs _ _)
    (sum_abs_cross_le hcoh hc fun l hl hEq => hj (hEq ▸ hl))

/-- **Pairwise True-vs-False Pre-Activation Gap Lower Bound:**
`c_min - (2 |S| - 1) μ c_max ≤ ⟨D_i - D_j, x⟩`. -/
theorem encoder_true_false_gap_lower [DecidableEq ι] {D : ι → E} {S : Finset ι} (hS : S.Nonempty)
    {μ c_min c_max : ℝ} {c : ι → ℝ} (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (hc : ∀ l ∈ S, c_min ≤ c l ∧ |c l| ≤ c_max)
    {i j : ι} (hi : i ∈ S) (hj : j ∉ S) :
    c_min - (2 * (S.card : ℝ) - 1) * μ * c_max ≤ inner ℝ (D i - D j) (sparseSignal D S c) := by
  have htrue := encoder_true_preact_lower hunit hcoh hc hi
  have hfalse := (abs_le.mp (encoder_false_preact_abs_upper hcoh (fun l hl => (hc l hl).2) hj)).2
  rw [Nat.cast_sub (Finset.card_pos.mpr hS), Nat.cast_one] at htrue
  rw [inner_sub_left]; linarith

/-- **Exact Top-`k` SAE Support Recovery:** `(2 |S| - 1) μ c_max < c_min → x ∈ TopKCone D S`. -/
theorem sae_topk_exact_support_recovery [DecidableEq ι] {D : ι → E} {S : Finset ι} (hS : S.Nonempty)
    {μ c_min c_max : ℝ} {c : ι → ℝ} (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (hc : ∀ l ∈ S, c_min ≤ c l ∧ |c l| ≤ c_max)
    (hthresh : (2 * (S.card : ℝ) - 1) * μ * c_max < c_min) :
    sparseSignal D S c ∈ TopKCone D S :=
  fun _ hi _ hj => lt_of_lt_of_le (by linarith) (encoder_true_false_gap_lower hS hunit hcoh hc hi hj)

/-- Lower bound on `topKRadius` for a coherent `k`-sparse signal. -/
theorem sae_topk_radius_ge [Fintype ι] [DecidableEq ι] {D : ι → E} {S : Finset ι}
    (hwall : (wallPairs S).Nonempty) {μ c_min c_max : ℝ} {c : ι → ℝ}
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (hc : ∀ l ∈ S, c_min ≤ c l ∧ |c l| ≤ c_max)
    (hthresh : (2 * (S.card : ℝ) - 1) * μ * c_max < c_min) :
    (c_min - (2 * (S.card : ℝ) - 1) * μ * c_max) / 2 ≤
      topKRadius D S hwall (sparseSignal D S c) := by
  have hS : S.Nonempty := ((wallPairs_nonempty_iff S).mp hwall).1
  have hx := sae_topk_exact_support_recovery hS hunit hcoh hc hthresh
  rw [topKRadius, Finset.le_inf'_iff]
  intro p hp
  rw [mem_wallPairs_iff] at hp
  have hgap := encoder_true_false_gap_lower hS hunit hcoh hc hp.1 hp.2
  have hnorm_pos := wallNormal_norm_pos_of_mem_topKCone hx hp.1 hp.2
  have hnorm_le : ‖D p.1 - D p.2‖ ≤ 2 := by
    have := norm_sub_le (D p.1) (D p.2); rw [hunit p.1, hunit p.2] at this; linarith
  unfold wallDist
  rw [div_le_div_iff₀ (by norm_num : (0 : ℝ) < 2) hnorm_pos]
  nlinarith

/-- **Certified Noisy Top-`k` SAE Support Recovery:** -/
theorem sae_topk_noisy_support_recovery [Fintype ι] [DecidableEq ι] {D : ι → E} {S : Finset ι}
    (hwall : (wallPairs S).Nonempty) {μ c_min c_max : ℝ} {c : ι → ℝ} {η : E}
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (hc : ∀ l ∈ S, c_min ≤ c l ∧ |c l| ≤ c_max)
    (hthresh : (2 * (S.card : ℝ) - 1) * μ * c_max < c_min)
    (hη : ‖η‖ < (c_min - (2 * (S.card : ℝ) - 1) * μ * c_max) / 2) :
    sparseSignal D S c + η ∈ TopKCone D S :=
  mem_topKCone_of_norm_lt_topKRadius hwall
    (sae_topk_exact_support_recovery ((wallPairs_nonempty_iff S).mp hwall).1 hunit hcoh hc hthresh)
    (lt_of_lt_of_le hη (sae_topk_radius_ge hwall hunit hcoh hc hthresh))

/-- JumpReLU SAE active support: all atoms whose pre-activation strictly exceeds threshold `θ`. -/
noncomputable def jumpReLUSupport [Fintype ι] (D : ι → E) (θ : ℝ) (x : E) : Finset ι :=
  letI := Classical.decPred (fun i : ι => θ < inner ℝ (D i) x)
  Finset.univ.filter (fun i : ι => θ < inner ℝ (D i) x)

/-- **Exact JumpReLU SAE Support Recovery:** every `θ ∈ (k μ c_max, c_min - (k - 1) μ c_max)`
recovers `S` identically. -/
theorem sae_jumprelu_exact_support_recovery [Fintype ι] [DecidableEq ι] {D : ι → E} {S : Finset ι}
    {μ c_min c_max θ : ℝ} {c : ι → ℝ} (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (hc : ∀ l ∈ S, c_min ≤ c l ∧ |c l| ≤ c_max)
    (hθ_lo : (S.card : ℝ) * μ * c_max < θ)
    (hθ_hi : θ < c_min - ((S.card - 1 : ℕ) : ℝ) * μ * c_max) :
    jumpReLUSupport D θ (sparseSignal D S c) = S := by
  ext i
  simp only [jumpReLUSupport, Finset.mem_filter, Finset.mem_univ, true_and]
  exact ⟨fun hlt => by_contra fun hi => by
    linarith [(abs_le.mp (encoder_false_preact_abs_upper hcoh (fun l hl => (hc l hl).2) hi)).2],
    fun hi => lt_of_lt_of_le hθ_hi (encoder_true_preact_lower hunit hcoh hc hi)⟩

/-- **JumpReLU Threshold Window Nonemptiness `iff`:** -/
theorem sae_jumprelu_window_nonempty_iff {S : Finset ι} (hS : S.Nonempty) (μ c_min c_max : ℝ) :
    (∃ θ : ℝ, (S.card : ℝ) * μ * c_max < θ ∧ θ < c_min - ((S.card - 1 : ℕ) : ℝ) * μ * c_max) ↔
      (2 * (S.card : ℝ) - 1) * μ * c_max < c_min := by
  rw [Nat.cast_sub (Finset.card_pos.mpr hS), Nat.cast_one]
  exact ⟨fun ⟨_, hlo, hhi⟩ => by linarith,
    fun hlt => ⟨((S.card : ℝ) * μ * c_max + (c_min - ((S.card : ℝ) - 1) * μ * c_max)) / 2,
      by linarith, by linarith⟩⟩

/-- **Condition-Number Bridge for Active-Atom Interference Fans:** -/
theorem sae_true_preact_controlFlip [DecidableEq ι] {D : ι → E} {S : Finset ι}
    {μ c_min c_max : ℝ} {c : ι → ℝ} (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (hc : ∀ l ∈ S, c_min ≤ c l ∧ |c l| ≤ c_max)
    (hpos_margin : ((S.card - 1 : ℕ) : ℝ) * μ * c_max < c_min) {i : ι} (hi : i ∈ S) :
    let f : ι → ℝ := fun l => c l * inner ℝ (D i) (D l)
    fanMargin S f = inner ℝ (D i) (sparseSignal D S c) ∧
      grossMass S f ≤ c_max + ((S.card - 1 : ℕ) : ℝ) * μ * c_max ∧
      (c_min - ((S.card - 1 : ℕ) : ℝ) * μ * c_max) /
        (c_max + ((S.card - 1 : ℕ) : ℝ) * μ * c_max) ≤ flipRadius S f := by
  intro f
  have hmargin_eq : fanMargin S f = inner ℝ (D i) (sparseSignal D S c) :=
    (encoder_false_preact_eq D S c i).symm
  have hM_ge : c_min - ((S.card - 1 : ℕ) : ℝ) * μ * c_max ≤ fanMargin S f :=
    hmargin_eq ▸ encoder_true_preact_lower hunit hcoh hc hi
  have hG_le : grossMass S f ≤ c_max + ((S.card - 1 : ℕ) : ℝ) * μ * c_max := by
    unfold grossMass
    rw [← Finset.add_sum_erase _ _ hi]
    have hfi : |f i| ≤ c_max := by
      simpa [f, real_inner_self_eq_norm_sq, hunit i] using (hc i hi).2
    have hrest := sum_abs_cross_le (T := S.erase i) (i := i) hcoh
      (fun l hl => (hc l (Finset.mem_erase.mp hl).2).2)
      (fun l hl => (Finset.mem_erase.mp hl).1.symm)
    rw [Finset.card_erase_of_mem hi] at hrest
    linarith
  have hG_pos := grossMass_pos_of_margin_pos (lt_of_lt_of_le (by linarith) hM_ge)
  have hden_pos : 0 < c_max + ((S.card - 1 : ℕ) : ℝ) * μ * c_max := lt_of_lt_of_le hG_pos hG_le
  refine ⟨hmargin_eq, hG_le, ?_⟩
  rw [flipRadius_eq_margin_div_grossMass, div_le_div_iff₀ hden_pos hG_pos]
  nlinarith

end PreActivationAndSupport

/-- **Universal `∀ k ≥ 1` Coherence-Threshold Sharpness Witness:**
Constructs an explicit `(k + 1)`-atom unit dictionary in `EuclideanSpace ℝ (Fin (k + 1))` with
mutual coherence `μ = 1 / (2k - 1)` where `x = ∑_{l ∈ S} D_l` ties the false atom `D (Fin.last k)`,
proving `(2k - 1) μ < 1` is unimprovable for every `k ≥ 1`. -/
theorem sae_coherence_threshold_sharp (k : ℕ) (hk : 1 ≤ k) :
    ∃ (D : Fin (k + 1) → EuclideanSpace ℝ (Fin (k + 1))) (S : Finset (Fin (k + 1))),
      S.card = k ∧
      IsUnitDict D ∧
      MutualCoherence D (1 / (2 * (k : ℝ) - 1)) ∧
      (∑ l ∈ S, D l) ∉ TopKCone D S ∧
      ∀ θ : ℝ, jumpReLUSupport D θ (∑ l ∈ S, D l) ≠ S := by
  let μ : ℝ := 1 / (2 * (k : ℝ) - 1)
  have hk_real : (1 : ℝ) ≤ (k : ℝ) := Nat.one_le_cast.mpr hk
  have h2k_pos : (0 : ℝ) < 2 * (k : ℝ) - 1 := by linarith
  have hμ_pos : 0 < μ := div_pos zero_lt_one h2k_pos
  have hμ_mul : μ * (2 * (k : ℝ) - 1) = 1 := one_div_mul_cancel h2k_pos.ne'
  have hμ2_mul : μ ^ 2 * (2 * (k : ℝ) - 1) ^ 2 = 1 := by rw [← mul_pow, hμ_mul, one_pow]
  have h0_ne_last : (0 : Fin (k + 1)) ≠ Fin.last k := fun h => by
    have := congrArg Fin.val h; simp at this; omega
  let S : Finset (Fin (k + 1)) := Finset.univ.erase (Fin.last k)
  let s_bulk : Finset (Fin (k + 1)) := S.erase 0
  have hS_card : S.card = k := by simp [S]
  have h0_mem_S : (0 : Fin (k + 1)) ∈ S := Finset.mem_erase.mpr ⟨h0_ne_last, Finset.mem_univ _⟩
  have hbulk_card_real : (s_bulk.card : ℝ) = (k : ℝ) - 1 := by
    rw [Finset.card_erase_of_mem h0_mem_S, hS_card, Nat.cast_sub hk, Nat.cast_one]
  let q : ℝ := 1 - ((k : ℝ) - 1) * μ ^ 2
  have hq_pos : 0 < q := by
    have hmul : q * (2 * (k : ℝ) - 1) ^ 2 = 4 * (k : ℝ) ^ 2 - 5 * (k : ℝ) + 2 := by
      dsimp [q]; linear_combination -((k : ℝ) - 1) * hμ2_mul
    nlinarith [sq_pos_of_pos h2k_pos]
  let r0 : ℝ := Real.sqrt q
  have hr0_pos : 0 < r0 := Real.sqrt_pos.mpr hq_pos
  have hr0_sq : r0 ^ 2 = q := Real.sq_sqrt hq_pos.le
  let a : ℝ := (μ + ((k : ℝ) - 1) * μ ^ 2) / r0
  let b_sq : ℝ := q - a ^ 2
  have hbsq_nonneg : 0 ≤ b_sq := by
    have hqb : q * b_sq = (1 - μ - 2 * ((k : ℝ) - 1) * μ ^ 2) * (1 + μ) := by
      have har : a ^ 2 * q = (μ + ((k : ℝ) - 1) * μ ^ 2) ^ 2 := by
        dsimp [a]; rw [div_pow, hr0_sq, div_mul_cancel₀ _ hq_pos.ne']
      dsimp [b_sq]; linear_combination -har
    have hfac : (1 - μ - 2 * ((k : ℝ) - 1) * μ ^ 2) * (2 * (k : ℝ) - 1) ^ 2 =
        4 * ((k : ℝ) - 1) ^ 2 := by
      linear_combination -(2 * (k : ℝ) - 1) * hμ_mul - 2 * ((k : ℝ) - 1) * hμ2_mul
    have hfac_nn : 0 ≤ 1 - μ - 2 * ((k : ℝ) - 1) * μ ^ 2 := by
      nlinarith [sq_pos_of_pos h2k_pos, sq_nonneg ((k : ℝ) - 1)]
    nlinarith [mul_nonneg hfac_nn (show 0 ≤ 1 + μ by linarith)]
  let b : ℝ := Real.sqrt b_sq
  have hb_sq : b ^ 2 = b_sq := Real.sq_sqrt hbsq_nonneg
  let e : Fin (k + 1) → EuclideanSpace ℝ (Fin (k + 1)) := fun i => EuclideanSpace.single i (1 : ℝ)
  have he_inner : ∀ i j, inner ℝ (e i) (e j) = if i = j then (1 : ℝ) else 0 := fun i j => by
    simp only [e, EuclideanSpace.inner_single_left, PiLp.single_apply, conj_trivial, one_mul]
  let bulkSum : EuclideanSpace ℝ (Fin (k + 1)) := ∑ l ∈ s_bulk, e l
  have hbulk_e : ∀ i, inner ℝ bulkSum (e i) = if i ∈ s_bulk then (1 : ℝ) else 0 := fun i => by
    dsimp [bulkSum]; rw [sum_inner]; simp_rw [he_inner]
    by_cases hi : i ∈ s_bulk
    · rw [Finset.sum_eq_single i (fun l _ h => if_neg h) (fun h => (h hi).elim)]; simp [hi]
    · rw [Finset.sum_eq_zero fun l hl => if_neg (fun (h : l = i) => hi (h ▸ hl))]; simp [hi]
  have hbulk_sq : inner ℝ bulkSum bulkSum = (k : ℝ) - 1 := by
    dsimp [bulkSum]; rw [inner_sum]
    rw [Finset.sum_congr rfl fun l hl => by simpa [hl] using hbulk_e l]
    simpa using hbulk_card_real
  have h0_nb : (0 : Fin (k + 1)) ∉ s_bulk := by simp [s_bulk]
  have hk_nb : Fin.last k ∉ s_bulk := by simp [s_bulk, S]
  have hlin_inner : ∀ c1 c2 c3 d1 d2 d3 : ℝ,
      inner ℝ (c1 • bulkSum + c2 • e 0 + c3 • e (Fin.last k))
        (d1 • bulkSum + d2 • e 0 + d3 • e (Fin.last k)) =
      c1 * d1 * ((k : ℝ) - 1) + c2 * d2 + c3 * d3 := by
    intro c1 c2 c3 d1 d2 d3
    have h1 := hbulk_e 0; have h2 := hbulk_e (Fin.last k); have h3 := he_inner 0 (Fin.last k)
    simp only [h0_nb, hk_nb, h0_ne_last, ↓reduceIte] at h1 h2 h3
    have h1' : inner ℝ (e 0) bulkSum = 0 := by rw [real_inner_comm, h1]
    have h2' : inner ℝ (e (Fin.last k)) bulkSum = 0 := by rw [real_inner_comm, h2]
    have h3' : inner ℝ (e (Fin.last k)) (e 0) = 0 := by rw [real_inner_comm, h3]
    simp only [inner_add_left, inner_add_right, real_inner_smul_left, real_inner_smul_right,
      hbulk_sq, h1, h2, h3, h1', h2', h3', he_inner 0 0, he_inner (Fin.last k) (Fin.last k),
      ↓reduceIte]; ring
  have hlin_bulk : ∀ (c1 c2 c3 : ℝ) {l : Fin (k + 1)}, l ∈ s_bulk →
      inner ℝ (c1 • bulkSum + c2 • e 0 + c3 • e (Fin.last k)) (e l) = c1 := by
    intro c1 c2 c3 l hl
    have hl0 : (0 : Fin (k + 1)) ≠ l := fun h => h0_nb (h ▸ hl)
    have hlk : Fin.last k ≠ l := fun h => hk_nb (h ▸ hl)
    simp only [inner_add_left, real_inner_smul_left, hbulk_e l, he_inner 0 l,
      he_inner (Fin.last k) l, hl, hl0, hlk, ↓reduceIte]; ring
  let d0 := (-μ) • bulkSum + r0 • e 0 + (0 : ℝ) • e (Fin.last k)
  let dk := μ • bulkSum + a • e 0 + b • e (Fin.last k)
  let D : Fin (k + 1) → EuclideanSpace ℝ (Fin (k + 1)) :=
    fun i => if i = 0 then d0 else if i = Fin.last k then dk else e i
  have hD0 : D 0 = d0 := by simp [D]
  have hDk : D (Fin.last k) = dk := by simp [D, h0_ne_last.symm]
  have hDl : ∀ l ∈ s_bulk, D l = e l := fun l hl => by
    simp [D, show l ≠ 0 from fun h => h0_nb (h ▸ hl), show l ≠ Fin.last k from fun h => hk_nb (h ▸ hl)]
  have hd0_sq : inner ℝ d0 d0 = 1 := by rw [hlin_inner]; linear_combination hr0_sq
  have hdk_sq : inner ℝ dk dk = 1 := by rw [hlin_inner]; linear_combination hb_sq
  have hdk_d0 : inner ℝ dk d0 = μ := by
    rw [hlin_inner]
    have har0 : a * r0 = μ + ((k : ℝ) - 1) * μ ^ 2 := by dsimp [a]; field_simp [hr0_pos.ne']
    linarith
  have hunit : IsUnitDict D := fun i => by
    have hsq : ‖D i‖ ^ 2 = 1 := by
      rw [← real_inner_self_eq_norm_sq]
      by_cases hi0 : i = 0
      · subst hi0; rw [hD0, hd0_sq]
      · by_cases hik : i = Fin.last k
        · subst hik; rw [hDk, hdk_sq]
        · have hb_mem : i ∈ s_bulk := by simp [s_bulk, S, hi0, hik]
          rw [hDl i hb_mem, he_inner i i, if_pos rfl]
    simpa [Real.sqrt_sq (norm_nonneg _)] using congrArg Real.sqrt hsq
  have hcoh : MutualCoherence D μ := fun i j hij => by
    by_cases hi0 : i = 0
    · subst hi0; rw [hD0]
      by_cases hjk : j = Fin.last k
      · subst hjk; rw [hDk, real_inner_comm, hdk_d0, abs_of_pos hμ_pos]
      · have hj : j ∈ s_bulk := by simp [s_bulk, S, hij.symm, hjk]
        rw [hDl j hj, hlin_bulk _ _ _ hj, abs_neg, abs_of_pos hμ_pos]
    · by_cases hik : i = Fin.last k
      · subst hik; rw [hDk]
        by_cases hj0 : j = 0
        · subst hj0; rw [hD0, hdk_d0, abs_of_pos hμ_pos]
        · have hj : j ∈ s_bulk := by simp [s_bulk, S, hj0, hij.symm]
          rw [hDl j hj, hlin_bulk _ _ _ hj, abs_of_pos hμ_pos]
      · have hi : i ∈ s_bulk := by simp [s_bulk, S, hi0, hik]
        rw [hDl i hi]
        by_cases hj0 : j = 0
        · subst hj0; rw [hD0, real_inner_comm, hlin_bulk _ _ _ hi, abs_neg, abs_of_pos hμ_pos]
        · by_cases hjk : j = Fin.last k
          · subst hjk; rw [hDk, real_inner_comm, hlin_bulk _ _ _ hi, abs_of_pos hμ_pos]
          · have hj : j ∈ s_bulk := by simp [s_bulk, S, hj0, hjk]
            rw [hDl j hj, he_inner]; simp [hij, hμ_pos.le]
  have hx_d0 : inner ℝ (D 0) (∑ l ∈ S, D l) = 1 - ((k : ℝ) - 1) * μ := by
    rw [← Finset.add_sum_erase _ _ h0_mem_S, inner_add_right, hD0, hd0_sq, inner_sum,
      Finset.sum_congr rfl fun l hl => by rw [hDl l hl, hlin_bulk _ _ _ hl],
      Finset.sum_const, nsmul_eq_mul, hbulk_card_real]; ring
  have hx_dk : inner ℝ (D (Fin.last k)) (∑ l ∈ S, D l) = (k : ℝ) * μ := by
    rw [← Finset.add_sum_erase _ _ h0_mem_S, inner_add_right, hDk, hD0, hdk_d0, inner_sum,
      Finset.sum_congr rfl fun l hl => by rw [hDl l hl, hlin_bulk _ _ _ hl],
      Finset.sum_const, nsmul_eq_mul, hbulk_card_real]; ring
  have htie : inner ℝ (D 0) (∑ l ∈ S, D l) = inner ℝ (D (Fin.last k)) (∑ l ∈ S, D l) := by
    rw [hx_d0, hx_dk]
    exact mul_right_cancel₀ h2k_pos.ne' (by linear_combination -((k : ℝ) - 1) * hμ_mul - (k : ℝ) * hμ_mul)
  refine ⟨D, S, hS_card, hunit, hcoh, ?_, ?_⟩
  · intro hmem
    have hpos := hmem 0 h0_mem_S (Fin.last k) (by simp [S])
    rw [inner_sub_left] at hpos; linarith
  · intro θ hEq
    have h0_in : (0 : Fin (k + 1)) ∈ jumpReLUSupport D θ (∑ l ∈ S, D l) := hEq.symm ▸ h0_mem_S
    have hk_not : Fin.last k ∉ jumpReLUSupport D θ (∑ l ∈ S, D l) := by rw [hEq]; simp [S]
    simp only [jumpReLUSupport, Finset.mem_filter, Finset.mem_univ, true_and] at h0_in hk_not
    linarith

/-- **Eigenvalue-Free Welch Coherence Lower Bound (Column-Norm Form):**
For any `M > d > 0` unit columns `F : Matrix (Fin d) (Fin M) ℝ` with mutual coherence `μ`,
`(M - d) / (d (M - 1)) ≤ μ²`. -/
theorem welch_coherence_sq_ge {d M : ℕ} (hd : 0 < d) (hdM : d < M)
    (F : Matrix (Fin d) (Fin M) ℝ) {μ : ℝ}
    (hunit : ∀ j : Fin M, ∑ a : Fin d, (F a j) ^ 2 = 1)
    (hcoh : ∀ i j : Fin M, i ≠ j → |∑ a : Fin d, F a i * F a j| ≤ μ) :
    ((M : ℝ) - (d : ℝ)) / ((d : ℝ) * ((M : ℝ) - 1)) ≤ μ ^ 2 := by
  have hunit' : IsUnitDictionary F := fun j => by
    simp only [gram, Matrix.mul_apply, Matrix.transpose_apply, ← sq]; exact hunit j
  obtain ⟨i, j, hij, hfloor⟩ := welch_coherence_sq_floor hd hdM F hunit'
  have habs : |gram F i j| ≤ μ := by
    simpa [gram, Matrix.mul_apply, Matrix.transpose_apply] using hcoh i j hij
  have hsq_le : (gram F i j) ^ 2 ≤ μ ^ 2 := by
    rw [← sq_abs]; exact sq_le_sq' (by linarith [abs_nonneg (gram F i j)]) habs
  exact le_trans hfloor hsq_le

/-- **Welch Oversubscription Sparsity Ceiling:** -/
theorem sae_welch_sparsity_ceiling {d M k : ℕ} (hd : 0 < d) (hdM : d < M) (hk : 1 ≤ k)
    (F : Matrix (Fin d) (Fin M) ℝ) {μ c_min c_max : ℝ}
    (hunit : ∀ j : Fin M, ∑ a : Fin d, (F a j) ^ 2 = 1)
    (hcoh : ∀ i j : Fin M, i ≠ j → |∑ a : Fin d, F a i * F a j| ≤ μ)
    (hcmax : 0 < c_max) (hthresh : (2 * (k : ℝ) - 1) * μ * c_max < c_min) :
    (2 * (k : ℝ) - 1) * Real.sqrt (((M : ℝ) - (d : ℝ)) / ((d : ℝ) * ((M : ℝ) - 1))) <
      c_min / c_max := by
  have hμ_nn : 0 ≤ μ := le_trans (abs_nonneg _) (hcoh ⟨0, by omega⟩ ⟨1, by omega⟩ (by simp))
  have hsqrt_le : Real.sqrt (((M : ℝ) - (d : ℝ)) / ((d : ℝ) * ((M : ℝ) - 1))) ≤ μ :=
    (Real.sqrt_le_sqrt (welch_coherence_sq_ge hd hdM F hunit hcoh)).trans_eq (Real.sqrt_sq hμ_nn)
  have h2k_pos : (0 : ℝ) < 2 * (k : ℝ) - 1 := by
    have : (1 : ℝ) ≤ (k : ℝ) := Nat.one_le_cast.mpr hk; linarith
  exact lt_of_le_of_lt (mul_le_mul_of_nonneg_left hsqrt_le h2k_pos.le)
    ((lt_div_iff₀ hcmax).mpr hthresh)

section FeatureAbsorption

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Absorbed activation `a_abs = ‖a_p • d_p + a_c • d_c‖`. -/
noncomputable def absorbedAct (a_p a_c : ℝ) (d_p d_c : E) : ℝ :=
  ‖a_p • d_p + a_c • d_c‖

/-- Absorbed unit dictionary atom `d_abs = (a_abs)⁻¹ • (a_p • d_p + a_c • d_c)`. -/
noncomputable def absorbedAtom (a_p a_c : ℝ) (d_p d_c : E) : E :=
  (absorbedAct a_p a_c d_p d_c)⁻¹ • (a_p • d_p + a_c • d_c)

theorem inner_lt_one_iff_ne_of_unit {d_p d_c : E} (hp : ‖d_p‖ = 1) (hc : ‖d_c‖ = 1) :
    inner ℝ d_p d_c < 1 ↔ d_p ≠ d_c := by
  have hnorm_sub : ‖d_p - d_c‖ ^ 2 = 2 * (1 - inner ℝ d_p d_c) := by
    rw [norm_sub_sq_real, hp, hc]; ring
  exact ⟨fun hlt hEq => by subst hEq; rw [real_inner_self_eq_norm_sq, hp] at hlt; linarith,
    fun hne => by
      have : 0 < ‖d_p - d_c‖ ^ 2 := sq_pos_of_pos (norm_pos_iff.mpr (sub_ne_zero.mpr hne))
      linarith⟩

/-- **Exact Squared `L₁`-vs-Absorbed Gap Identity:**
`(a_p + a_c)² - ‖a_p • d_p + a_c • d_c‖² = 2 a_p a_c (1 - ⟨d_p, d_c⟩)`. -/
theorem absorbed_sq_gap_identity {d_p d_c : E} (hp : ‖d_p‖ = 1) (hc : ‖d_c‖ = 1) (a_p a_c : ℝ) :
    (a_p + a_c) ^ 2 - (absorbedAct a_p a_c d_p d_c) ^ 2 =
      2 * a_p * a_c * (1 - inner ℝ d_p d_c) := by
  unfold absorbedAct
  rw [norm_add_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs, hp, hc,
    mul_one, mul_one, sq_abs, sq_abs, real_inner_smul_left, real_inner_smul_right]; ring

theorem absorbedAct_pos_of_inner_gt_neg_one {d_p d_c : E} (hp : ‖d_p‖ = 1) (hc : ‖d_c‖ = 1)
    {a_p a_c : ℝ} (hap : 0 < a_p) (hac : 0 < a_c) (hgt : -1 < inner ℝ d_p d_c) :
    0 < absorbedAct a_p a_c d_p d_c := by
  have hsq : 0 < (absorbedAct a_p a_c d_p d_c) ^ 2 := by
    have hid := absorbed_sq_gap_identity hp hc a_p a_c
    have hgt' : 0 < 1 + inner ℝ d_p d_c := by linarith
    nlinarith [sq_nonneg (a_p - a_c), mul_pos hap hac]
  exact (norm_nonneg (a_p • d_p + a_c • d_c)).lt_of_ne' (sq_pos_iff.mp hsq)

theorem absorbedAtom_norm_eq_one {d_p d_c : E} {a_p a_c : ℝ}
    (hpos : 0 < absorbedAct a_p a_c d_p d_c) :
    ‖absorbedAtom a_p a_c d_p d_c‖ = 1 := by
  unfold absorbedAtom; unfold absorbedAct at hpos ⊢
  rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hpos), inv_mul_cancel₀ hpos.ne']

theorem absorbed_zero_reconstruction_error {d_p d_c : E} {a_p a_c : ℝ}
    (hpos : 0 < absorbedAct a_p a_c d_p d_c) :
    absorbedAct a_p a_c d_p d_c • absorbedAtom a_p a_c d_p d_c = a_p • d_p + a_c • d_c := by
  unfold absorbedAtom; rw [smul_smul, mul_inv_cancel₀ hpos.ne', one_smul]

/-- **Strict `L₁` Absorption Gap:** `a_abs < a_p + a_c` whenever `⟨d_p, d_c⟩ < 1` and `a_p, a_c > 0`. -/
theorem strict_l1_absorption_gap {d_p d_c : E} (hp : ‖d_p‖ = 1) (hc : ‖d_c‖ = 1)
    (hlt : inner ℝ d_p d_c < 1) {a_p a_c : ℝ} (hap : 0 < a_p) (hac : 0 < a_c) :
    absorbedAct a_p a_c d_p d_c < a_p + a_c := by
  have hid := absorbed_sq_gap_identity hp hc a_p a_c
  have hsq_lt : (absorbedAct a_p a_c d_p d_c) ^ 2 < (a_p + a_c) ^ 2 := by nlinarith [mul_pos hap hac]
  have hnn : 0 ≤ absorbedAct a_p a_c d_p d_c := norm_nonneg _
  have hsqrt := Real.sqrt_lt_sqrt (sq_nonneg _) hsq_lt
  rwa [Real.sqrt_sq hnn, Real.sqrt_sq (by linarith)] at hsqrt

theorem strict_l1_absorption_gap_exact {d_p d_c : E} (hp : ‖d_p‖ = 1) (hc : ‖d_c‖ = 1)
    {a_p a_c : ℝ} (hap : 0 < a_p) (hac : 0 < a_c) :
    (a_p + a_c) - absorbedAct a_p a_c d_p d_c =
      2 * a_p * a_c * (1 - inner ℝ d_p d_c) / ((a_p + a_c) + absorbedAct a_p a_c d_p d_c) := by
  have hnn : 0 ≤ absorbedAct a_p a_c d_p d_c := norm_nonneg _
  have hden_pos : 0 < (a_p + a_c) + absorbedAct a_p a_c d_p d_c := by linarith
  rw [eq_div_iff hden_pos.ne']
  linarith [absorbed_sq_gap_identity hp hc a_p a_c]

/-- **Algebraic Feature-Absorption Theorem:**
At zero reconstruction error, the single absorbed unit atom strictly beats clean parent–child
splitting on both `L₀` (`1 < 2`) and `L₁` (`a_abs < a_p + a_c`). -/
theorem feature_absorption_strictly_dominates_l0_and_l1 {d_p d_c : E} (hp : ‖d_p‖ = 1)
    (hc : ‖d_c‖ = 1) (hgt : -1 < inner ℝ d_p d_c) (hlt : inner ℝ d_p d_c < 1)
    {a_p a_c lam0 lam1 : ℝ} (hap : 0 < a_p) (hac : 0 < a_c)
    (hl0 : 0 ≤ lam0) (hl1 : 0 ≤ lam1) (hlpos : 0 < lam0 + lam1) :
    ‖absorbedAtom a_p a_c d_p d_c‖ = 1 ∧
      absorbedAct a_p a_c d_p d_c • absorbedAtom a_p a_c d_p d_c = a_p • d_p + a_c • d_c ∧
      absorbedAct a_p a_c d_p d_c < a_p + a_c ∧
      lam0 * 1 + lam1 * absorbedAct a_p a_c d_p d_c < lam0 * 2 + lam1 * (a_p + a_c) := by
  have hpos := absorbedAct_pos_of_inner_gt_neg_one hp hc hap hac hgt
  have hl1_lt := strict_l1_absorption_gap hp hc hlt hap hac
  refine ⟨absorbedAtom_norm_eq_one hpos, absorbed_zero_reconstruction_error hpos, hl1_lt, ?_⟩
  rcases eq_or_lt_of_le hl0 with rfl | hl0_pos <;> nlinarith

/-- **Multi-Atom Hierarchical Absorption Corollary:** -/
theorem multi_atom_l1_absorption_strict {ι : Type*} [DecidableEq ι] {D : ι → E} {S : Finset ι}
    {a : ι → ℝ} (hunit : ∀ i ∈ S, ‖D i‖ = 1) (ha : ∀ i ∈ S, 0 < a i)
    {p q : ι} (hp : p ∈ S) (hq : q ∈ S) (hdne : D p ≠ D q) :
    ‖∑ i ∈ S, a i • D i‖ < ∑ i ∈ S, a i := by
  have hq_mem : q ∈ S.erase p := Finset.mem_erase.mpr ⟨fun h => hdne (h ▸ rfl), hq⟩
  let T : Finset ι := (S.erase p).erase q
  rw [← Finset.add_sum_erase _ _ hp, ← Finset.add_sum_erase _ _ hq_mem, ← add_assoc,
    ← Finset.add_sum_erase _ _ hp, ← Finset.add_sum_erase _ _ hq_mem, ← add_assoc]
  have hlt_pair : ‖a p • D p + a q • D q‖ < a p + a q :=
    strict_l1_absorption_gap (hunit p hp) (hunit q hq)
      ((inner_lt_one_iff_ne_of_unit (hunit p hp) (hunit q hq)).mpr hdne) (ha p hp) (ha q hq)
  have hrest_le : ‖∑ i ∈ T, a i • D i‖ ≤ ∑ i ∈ T, a i :=
    (norm_sum_le _ _).trans_eq (Finset.sum_congr rfl fun i hi => by
      have hiS : i ∈ S := (Finset.mem_erase.mp (Finset.mem_erase.mp hi).2).2
      rw [norm_smul, Real.norm_eq_abs, abs_of_pos (ha i hiS), hunit i hiS, mul_one])
  exact (norm_add_le _ _).trans_lt (add_lt_add_of_lt_of_le hlt_pair hrest_le)

end FeatureAbsorption

end SAESupportAndAbsorption

/-! ## Part III — `2k`-Sparse Injectivity, Gram Debiasing, Welch Sparsity Ceiling & Dynamic-Range-Free Signed OMP -/

section CoherenceInjectivity

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
variable {ι : Type*}

/-- Restricted Gram matrix `G_S` on a finite support `S : Finset ι`: `(G_S)_{i,j} = ⟨D_i, D_j⟩`. -/
def subGram (D : ι → E) (S : Finset ι) : Matrix S S ℝ :=
  fun i j => inner ℝ (D i.1) (D j.1)

/-- Support of a coefficient vector `a : ι → ℝ` (indices with `a i ≠ 0`). -/
noncomputable def coeffSupport [Fintype ι] (a : ι → ℝ) : Finset ι :=
  letI := Classical.decPred (fun i : ι => a i ≠ 0)
  Finset.univ.filter (fun i => a i ≠ 0)

theorem mem_coeffSupport [Fintype ι] {a : ι → ℝ} {i : ι} :
    i ∈ coeffSupport a ↔ a i ≠ 0 := by
  simp [coeffSupport]

theorem sparseSignal_eq_univ_sum [Fintype ι] (D : ι → E) {S : Finset ι} (a : ι → ℝ)
    (hoff : ∀ i ∉ S, a i = 0) :
    sparseSignal D S a = ∑ i : ι, a i • D i :=
  Finset.sum_subset (Finset.subset_univ S) fun i _ hi => by rw [hoff i hi, zero_smul]

/-- Exact quadratic-form identity: `‖sparseSignal D S v‖² = v_Sᵀ G_S v_S`. -/
theorem sparseSignal_norm_sq_eq_subGram_quad (D : ι → E) (S : Finset ι) (v : ι → ℝ) :
    ‖sparseSignal D S v‖ ^ 2 =
      (fun i : S => v i.1) ⬝ᵥ (subGram D S *ᵥ (fun i : S => v i.1)) := by
  rw [← real_inner_self_eq_norm_sq, sparseSignal, sum_inner]
  have hlhs :
      ∑ i ∈ S, inner ℝ (v i • D i) (∑ j ∈ S, v j • D j) =
        ∑ i ∈ S, ∑ j ∈ S, v i * (inner ℝ (D i) (D j) * v j) :=
    Finset.sum_congr rfl fun i _ => by
      rw [inner_sum]
      exact Finset.sum_congr rfl fun j _ => by
        rw [real_inner_smul_left, real_inner_smul_right]; ring
  rw [hlhs]
  simp only [dotProduct, Matrix.mulVec, subGram, Finset.mul_sum]
  rw [Finset.sum_coe_sort S (fun i => ∑ j : S, v i * (inner ℝ (D i) (D j.1) * v j.1))]
  exact Finset.sum_congr rfl fun i _ =>
    (Finset.sum_coe_sort S (fun j => v i * (inner ℝ (D i) (D j) * v j))).symm

/-- Exact diagonal + off-diagonal expansion of `‖sparseSignal D S v‖²` for unit atoms. -/
theorem sparseSignal_norm_sq_expand [DecidableEq ι] {D : ι → E} (hunit : IsUnitDict D)
    (S : Finset ι) (v : ι → ℝ) :
    ‖sparseSignal D S v‖ ^ 2 =
      (∑ i ∈ S, (v i) ^ 2) +
        ∑ i ∈ S, ∑ j ∈ S.erase i, v i * v j * inner ℝ (D i) (D j) := by
  rw [← real_inner_self_eq_norm_sq, sparseSignal, sum_inner]
  have hterm : ∀ i ∈ S,
      inner ℝ (v i • D i) (∑ j ∈ S, v j • D j) =
        (v i) ^ 2 + ∑ j ∈ S.erase i, v i * v j * inner ℝ (D i) (D j) := fun i hi => by
    rw [inner_sum, ← Finset.add_sum_erase _ _ hi, real_inner_smul_left, real_inner_smul_right,
      real_inner_self_eq_norm_sq, hunit i]
    congr 1
    · ring
    · exact Finset.sum_congr rfl fun j _ => by
        rw [real_inner_smul_left, real_inner_smul_right]; ring
  rw [Finset.sum_congr rfl hterm, Finset.sum_add_distrib]

/-- **Mutual-Coherence Gram Submatrix Gershgorin / RIP Bounds (`δ_s = (s - 1) μ`):**
`(1 - (|S| - 1) μ) ∑_{i ∈ S} v_i² ≤ ‖∑_{i ∈ S} v_i D_i‖² ≤ (1 + (|S| - 1) μ) ∑_{i ∈ S} v_i²`. -/
theorem gram_submatrix_gershgorin_bounds [DecidableEq ι] {D : ι → E} {μ : ℝ}
    (S : Finset ι) (v : ι → ℝ)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ) :
    (1 - ((S.card - 1 : ℕ) : ℝ) * μ) * (∑ i ∈ S, (v i) ^ 2) ≤ ‖sparseSignal D S v‖ ^ 2 ∧
      ‖sparseSignal D S v‖ ^ 2 ≤ (1 + ((S.card - 1 : ℕ) : ℝ) * μ) * (∑ i ∈ S, (v i) ^ 2) := by
  by_cases hS : S = ∅
  · subst hS; simp [sparseSignal]
  have hcard_ge1 : 1 ≤ S.card := Finset.card_pos.mpr (Finset.nonempty_iff_ne_empty.mpr hS)
  have hcard_cast : ((S.card - 1 : ℕ) : ℝ) = (S.card : ℝ) - 1 := by
    rw [Nat.cast_sub hcard_ge1, Nat.cast_one]
  rw [sparseSignal_norm_sq_expand hunit S v]
  have hstep1 :
      |∑ i ∈ S, ∑ j ∈ S.erase i, v i * v j * inner ℝ (D i) (D j)| ≤
        ∑ i ∈ S, ∑ j ∈ S.erase i, |v i * v j * inner ℝ (D i) (D j)| :=
    le_trans (Finset.abs_sum_le_sum_abs _ _)
      (Finset.sum_le_sum fun _ _ => Finset.abs_sum_le_sum_abs _ _)
  have hstep2 :
      ∑ i ∈ S, ∑ j ∈ S.erase i, |v i * v j * inner ℝ (D i) (D j)| ≤
        ∑ i ∈ S, ∑ j ∈ S.erase i, μ * (((v i) ^ 2 + (v j) ^ 2) / 2) := by
    refine Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j hj => ?_
    have hμ_ij : |inner ℝ (D i) (D j)| ≤ μ := hcoh i j (Finset.mem_erase.mp hj).1.symm
    have hamgm : |v i| * |v j| ≤ ((v i) ^ 2 + (v j) ^ 2) / 2 := by
      nlinarith [sq_nonneg (|v i| - |v j|), sq_abs (v i), sq_abs (v j)]
    calc |v i * v j * inner ℝ (D i) (D j)|
        = |inner ℝ (D i) (D j)| * (|v i| * |v j|) := by rw [abs_mul, abs_mul]; ring
      _ ≤ μ * (((v i) ^ 2 + (v j) ^ 2) / 2) :=
          mul_le_mul hμ_ij hamgm (mul_nonneg (abs_nonneg _) (abs_nonneg _))
            (le_trans (abs_nonneg _) hμ_ij)
  have hsum_eval :
      ∑ i ∈ S, ∑ j ∈ S.erase i, μ * (((v i) ^ 2 + (v j) ^ 2) / 2) =
        ((S.card - 1 : ℕ) : ℝ) * μ * (∑ i ∈ S, (v i) ^ 2) := by
    have hsplit : ∀ i ∈ S,
        ∑ j ∈ S.erase i, μ * (((v i) ^ 2 + (v j) ^ 2) / 2) =
          (μ / 2) * (((S.card : ℝ) - 1) * (v i) ^ 2 + ((∑ j ∈ S, (v j) ^ 2) - (v i) ^ 2)) :=
      fun i hi => by
        rw [Finset.sum_congr rfl (fun j _ => show μ * (((v i) ^ 2 + (v j) ^ 2) / 2) =
              (μ / 2) * ((v i) ^ 2 + (v j) ^ 2) by ring),
          ← Finset.mul_sum, Finset.sum_add_distrib, Finset.sum_const, Finset.card_erase_of_mem hi,
          nsmul_eq_mul, hcard_cast, Finset.sum_erase_eq_sub hi]
    rw [Finset.sum_congr rfl hsplit, ← Finset.mul_sum, Finset.sum_add_distrib,
      ← Finset.mul_sum, Finset.sum_sub_distrib, Finset.sum_const, nsmul_eq_mul, hcard_cast]; ring
  have habs := abs_le.mp (le_trans hstep1 (le_trans hstep2 hsum_eval.le))
  constructor <;> linarith

/-- **Restricted Gram Quadratic-Form Lower Bound:**
`wᵀ G_S w ≥ (1 - (|S| - 1) μ) (wᵀ w)` for every vector `w : S → ℝ`. -/
theorem subGram_quad_lower_bound [DecidableEq ι] {D : ι → E} {μ : ℝ}
    (S : Finset ι) (w : S → ℝ)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ) :
    (1 - ((S.card - 1 : ℕ) : ℝ) * μ) * (w ⬝ᵥ w) ≤ w ⬝ᵥ (subGram D S *ᵥ w) := by
  let v : ι → ℝ := fun i => if h : i ∈ S then w ⟨i, h⟩ else 0
  have hv_eq : (fun i : S => v i.1) = w := funext fun i => by simp [v, i.2]
  have hnorm_eq : ‖sparseSignal D S v‖ ^ 2 = w ⬝ᵥ (subGram D S *ᵥ w) := by
    rw [sparseSignal_norm_sq_eq_subGram_quad, hv_eq]
  have hsum_eq : ∑ i ∈ S, (v i) ^ 2 = w ⬝ᵥ w := by
    rw [← Finset.sum_coe_sort S (fun i => (v i) ^ 2)]
    exact Finset.sum_congr rfl fun i _ => by simp [v, i.2, sq]
  rw [← hnorm_eq, ← hsum_eq]
  exact (gram_submatrix_gershgorin_bounds S v hunit hcoh).1

theorem subGram_mulVec_injective [DecidableEq ι] {D : ι → E} {μ : ℝ} (S : Finset ι)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (hdom : ((S.card - 1 : ℕ) : ℝ) * μ < 1) :
    Function.Injective (subGram D S).mulVec := by
  intro w₁ w₂ hEq
  let u : S → ℝ := w₁ - w₂
  have hquad := subGram_quad_lower_bound S u hunit hcoh
  rw [show subGram D S *ᵥ u = 0 by simp [u, Matrix.mulVec_sub, hEq], dotProduct_zero] at hquad
  have hdot_ge : 0 ≤ u ⬝ᵥ u := Finset.sum_nonneg fun i _ => mul_self_nonneg (u i)
  have hdot_zero : ∑ i : S, (u i) ^ 2 = 0 := by
    simpa only [dotProduct, sq] using le_antisymm (by nlinarith : u ⬝ᵥ u ≤ 0) hdot_ge
  funext i
  exact sub_eq_zero.mp (sq_eq_zero_iff.mp
    ((Finset.sum_eq_zero_iff_of_nonneg fun j _ => sq_nonneg (u j)).mp hdot_zero i (Finset.mem_univ i)))

/-- **Strict Nonsingularity of Coherent Gram Submatrices:**
Whenever `(|S| - 1) μ < 1`, the restricted Gram matrix `G_S` is invertible (`IsUnit (subGram D S).det`). -/
theorem subGram_isUnit_det [DecidableEq ι] {D : ι → E} {μ : ℝ} (S : Finset ι)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (hdom : ((S.card - 1 : ℕ) : ℝ) * μ < 1) :
    IsUnit (subGram D S).det := by
  have hinj : Function.Injective (Matrix.toLin' (subGram D S)) :=
    subGram_mulVec_injective S hunit hcoh hdom
  let e := LinearEquiv.ofBijective (Matrix.toLin' (subGram D S))
    ⟨hinj, LinearMap.injective_iff_surjective.mp hinj⟩
  let B : Matrix S S ℝ := Matrix.toLin'.symm e.symm.toLinearMap
  refine Matrix.isUnit_det_of_left_inverse (B := B) ?_
  apply Matrix.toLin'.injective
  rw [Matrix.toLin'_mul, Matrix.toLin'_one]
  refine LinearMap.ext fun v => ?_
  rw [LinearMap.comp_apply, Matrix.toLin'.apply_symm_apply]
  exact e.symm_apply_apply v

private theorem sub_eq_zero_off_union_coeffSupport [Fintype ι] [DecidableEq ι]
    (a b : ι → ℝ) {i : ι} (hi : i ∉ coeffSupport a ∪ coeffSupport b) : a i - b i = 0 := by
  have hna : a i = 0 := not_not.mp (mem_coeffSupport.not.mp fun h => hi (Finset.mem_union_left _ h))
  have hnb : b i = 0 := not_not.mp (mem_coeffSupport.not.mp fun h => hi (Finset.mem_union_right _ h))
  rw [hna, hnb, sub_self]

private theorem card_union_sub_one_le [Fintype ι] [DecidableEq ι] {k : ℕ} (a b : ι → ℝ)
    (hk : 1 ≤ k) (ha : (coeffSupport a).card ≤ k) (hb : (coeffSupport b).card ≤ k) :
    (((coeffSupport a ∪ coeffSupport b).card - 1 : ℕ) : ℝ) ≤ 2 * (k : ℝ) - 1 := by
  have hS_le : (coeffSupport a ∪ coeffSupport b).card ≤ 2 * k :=
    le_trans (Finset.card_union_le _ _) (by omega)
  have hcast : (((coeffSupport a ∪ coeffSupport b).card - 1 : ℕ) : ℝ) ≤ ((2 * k - 1 : ℕ) : ℝ) :=
    Nat.cast_le.mpr (Nat.sub_le_sub_right hS_le 1)
  rw [Nat.cast_sub (by omega : 1 ≤ 2 * k), Nat.cast_mul, Nat.cast_ofNat, Nat.cast_one] at hcast
  exact hcast

/-- **Quantitative `2k`-Sparse Stability Lower Bound:** -/
theorem sparse_difference_norm_sq_lower [Fintype ι] [DecidableEq ι] {D : ι → E} {μ : ℝ} {k : ℕ}
    (a b : ι → ℝ) (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (hμ : 0 ≤ μ) (hk : 1 ≤ k)
    (ha : (coeffSupport a).card ≤ k) (hb : (coeffSupport b).card ≤ k) :
    (1 - (2 * (k : ℝ) - 1) * μ) * (∑ i : ι, (a i - b i) ^ 2) ≤
      ‖(∑ i : ι, a i • D i) - (∑ i : ι, b i • D i)‖ ^ 2 := by
  let S : Finset ι := coeffSupport a ∪ coeffSupport b
  have hoff : ∀ i ∉ S, a i - b i = 0 := fun _ hi => sub_eq_zero_off_union_coeffSupport a b hi
  have hsig : (∑ i : ι, a i • D i) - (∑ i : ι, b i • D i) =
      sparseSignal D S (fun i => a i - b i) := by
    rw [← Finset.sum_sub_distrib]
    simp_rw [← sub_smul]
    exact (sparseSignal_eq_univ_sum D (fun i => a i - b i) hoff).symm
  have hsum : ∑ i : ι, (a i - b i) ^ 2 = ∑ i ∈ S, (a i - b i) ^ 2 :=
    (Finset.sum_subset (Finset.subset_univ S) fun i _ hi => by
      rw [hoff i hi, zero_pow two_ne_zero]).symm
  have hcoeff_le : 1 - (2 * (k : ℝ) - 1) * μ ≤ 1 - ((S.card - 1 : ℕ) : ℝ) * μ := by
    nlinarith [card_union_sub_one_le a b hk ha hb]
  rw [hsig, hsum]
  exact le_trans
    (mul_le_mul_of_nonneg_right hcoeff_le (Finset.sum_nonneg fun _ _ => sq_nonneg _))
    (gram_submatrix_gershgorin_bounds S (fun i => a i - b i) hunit hcoh).1

/-- **Donoho–Elad `2k`-Sparse Uniqueness / Injectivity Theorem (`(2k - 1) μ < 1`):** -/
theorem sparse_representation_unique_of_coherence [Fintype ι] [DecidableEq ι] {D : ι → E} {μ : ℝ}
    {k : ℕ} (a b : ι → ℝ) (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (hk : 1 ≤ k) (hbound : (2 * (k : ℝ) - 1) * μ < 1)
    (ha : (coeffSupport a).card ≤ k) (hb : (coeffSupport b).card ≤ k)
    (heq : (∑ i : ι, a i • D i) = (∑ i : ι, b i • D i)) :
    a = b := by
  let S : Finset ι := coeffSupport a ∪ coeffSupport b
  have hoff : ∀ i ∉ S, a i - b i = 0 := fun _ hi => sub_eq_zero_off_union_coeffSupport a b hi
  have hsig_zero : sparseSignal D S (fun i => a i - b i) = 0 := by
    rw [sparseSignal_eq_univ_sum D (fun i => a i - b i) hoff]
    simp_rw [sub_smul, Finset.sum_sub_distrib, heq, sub_self]
  have hdom : ((S.card - 1 : ℕ) : ℝ) * μ < 1 := by
    by_cases hle1 : S.card ≤ 1
    · rw [show S.card - 1 = 0 by omega]; norm_num
    · obtain ⟨i, _, j, _, hij⟩ := Finset.one_lt_card.mp (by omega : 1 < S.card)
      have hμ_nn : 0 ≤ μ := le_trans (abs_nonneg _) (hcoh i j hij)
      nlinarith [card_union_sub_one_le a b hk ha hb]
  have hgersh := (gram_submatrix_gershgorin_bounds S (fun i => a i - b i) hunit hcoh).1
  rw [hsig_zero, norm_zero, zero_pow two_ne_zero] at hgersh
  have hsum_zero : ∑ i ∈ S, (a i - b i) ^ 2 = 0 :=
    le_antisymm (by nlinarith) (Finset.sum_nonneg fun _ _ => sq_nonneg _)
  funext i
  by_cases hi : i ∈ S
  · exact sub_eq_zero.mp (sq_eq_zero_iff.mp
      ((Finset.sum_eq_zero_iff_of_nonneg fun j _ => sq_nonneg (a j - b j)).mp hsum_zero i hi))
  · exact sub_eq_zero.mp (hoff i hi)

/-- Column dictionary embedding a matrix `F : Matrix (Fin d) (Fin M) ℝ` into `ℝᵈ`. -/
def colDict {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ) (j : Fin M) : EuclideanSpace ℝ (Fin d) :=
  WithLp.toLp 2 (fun a : Fin d => F a j)

theorem colDict_inner_eq_gram {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ) (i j : Fin M) :
    inner ℝ (colDict F i) (colDict F j) = gram F i j := by
  simp only [colDict, gram, Matrix.mul_apply, Matrix.transpose_apply,
    EuclideanSpace.inner_eq_star_dotProduct, star_trivial, dotProduct]
  exact Finset.sum_congr rfl fun _ _ => mul_comm _ _

theorem colDict_isUnitDict {d M : ℕ} {F : Matrix (Fin d) (Fin M) ℝ}
    (hunit : IsUnitDictionary F) : IsUnitDict (colDict F) := fun j => by
  have hsq : ‖colDict F j‖ ^ 2 = 1 := by
    rw [← real_inner_self_eq_norm_sq, colDict_inner_eq_gram]; exact hunit j
  nlinarith [norm_nonneg (colDict F j)]

theorem colDict_mutualCoherence {d M : ℕ} {F : Matrix (Fin d) (Fin M) ℝ} {μ : ℝ}
    (hcoh : ∀ i j : Fin M, i ≠ j → |gram F i j| ≤ μ) : MutualCoherence (colDict F) μ :=
  fun i j hij => by rw [colDict_inner_eq_gram]; exact hcoh i j hij

theorem colDict_sum_eq_mulVec {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ) (a : Fin M → ℝ) :
    ∑ i : Fin M, a i • colDict F i = WithLp.toLp 2 (F.mulVec a) := by
  ext r
  simp only [colDict, Matrix.mulVec, dotProduct]
  rw [WithLp.ofLp_sum]
  simp only [Finset.sum_apply, WithLp.ofLp_smul, Pi.smul_apply, smul_eq_mul]
  exact Finset.sum_congr rfl fun _ _ => mul_comm _ _

/-- **Matrix-Form Gram Submatrix Gershgorin Bounds:** -/
theorem matrix_gram_gershgorin_bounds {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ) {μ : ℝ}
    (S : Finset (Fin M)) (v : Fin M → ℝ)
    (hunit : IsUnitDictionary F)
    (hcoh : ∀ i j : Fin M, i ≠ j → |gram F i j| ≤ μ)
    (hoff : ∀ i ∉ S, v i = 0) :
    (1 - ((S.card - 1 : ℕ) : ℝ) * μ) * (∑ i ∈ S, (v i) ^ 2) ≤ (F.mulVec v) ⬝ᵥ (F.mulVec v) ∧
      (F.mulVec v) ⬝ᵥ (F.mulVec v) ≤ (1 + ((S.card - 1 : ℕ) : ℝ) * μ) * (∑ i ∈ S, (v i) ^ 2) := by
  have hnorm : ‖sparseSignal (colDict F) S v‖ ^ 2 = (F.mulVec v) ⬝ᵥ (F.mulVec v) := by
    rw [sparseSignal_eq_univ_sum (colDict F) v hoff, colDict_sum_eq_mulVec,
      ← real_inner_self_eq_norm_sq, EuclideanSpace.inner_eq_star_dotProduct]
    simp [star_trivial]
  rw [← hnorm]
  exact gram_submatrix_gershgorin_bounds S v (colDict_isUnitDict hunit)
    (colDict_mutualCoherence hcoh)

/-- **Matrix-Form `2k`-Sparse Injectivity:** -/
theorem matrix_sparse_representation_unique {d M k : ℕ} (F : Matrix (Fin d) (Fin M) ℝ) {μ : ℝ}
    (a b : Fin M → ℝ) (hunit : IsUnitDictionary F)
    (hcoh : ∀ i j : Fin M, i ≠ j → |gram F i j| ≤ μ)
    (hk : 1 ≤ k) (hbound : (2 * (k : ℝ) - 1) * μ < 1)
    (ha : (coeffSupport a).card ≤ k) (hb : (coeffSupport b).card ≤ k)
    (heq : F.mulVec a = F.mulVec b) :
    a = b := by
  apply sparse_representation_unique_of_coherence (D := colDict F) (μ := μ) (k := k) a b
    (colDict_isUnitDict hunit) (colDict_mutualCoherence hcoh) hk hbound ha hb
  rw [colDict_sum_eq_mulVec, colDict_sum_eq_mulVec, heq]

end CoherenceInjectivity

section GramDebiasing

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
variable {ι : Type*}

/-- Restricted encoder correlation vector `D_Sᵀ y` on support `S`: `i ↦ ⟨D_i, y⟩`. -/
def corrOn (D : ι → E) (S : Finset ι) (y : E) : S → ℝ :=
  fun i => inner ℝ (D i.1) y

/-- Stage-2 Gram-debiased coefficients restricted to support `S`: `G_S⁻¹ (D_Sᵀ y)`. -/
noncomputable def debiasedOn [DecidableEq ι] (D : ι → E) (S : Finset ι) (y : E) : S → ℝ :=
  (subGram D S)⁻¹.mulVec (corrOn D S y)

/-- Full-space Gram-debiased coefficient vector: `G_S⁻¹ (D_Sᵀ y)` on `S`, and `0` outside `S`. -/
noncomputable def debiasedCoeff [DecidableEq ι] (D : ι → E) (S : Finset ι) (y : E) (i : ι) : ℝ :=
  if h : i ∈ S then debiasedOn D S y ⟨i, h⟩ else 0

theorem corrOn_sparseSignal_eq_subGram_mulVec (D : ι → E) (S : Finset ι) (c : ι → ℝ) :
    corrOn D S (sparseSignal D S c) = subGram D S *ᵥ (fun i : S => c i.1) := by
  funext i
  simp only [corrOn, sparseSignal, Matrix.mulVec, dotProduct, subGram, inner_sum]
  rw [← Finset.sum_coe_sort S (fun l => inner ℝ (D i.1) (c l • D l))]
  exact Finset.sum_congr rfl fun _ _ => by rw [real_inner_smul_right, mul_comm]

theorem corrOn_add (D : ι → E) (S : Finset ι) (y₁ y₂ : E) :
    corrOn D S (y₁ + y₂) = corrOn D S y₁ + corrOn D S y₂ :=
  funext fun i => by simp [corrOn, inner_add_right]

/-- **Exact Zero-Error Gram Debiasing on Known Support `S`:** -/
theorem gram_debiasing_exact_recovery [DecidableEq ι] {D : ι → E} {μ : ℝ}
    (S : Finset ι) (c : ι → ℝ)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (hdom : ((S.card - 1 : ℕ) : ℝ) * μ < 1) :
    (∀ i ∈ S, debiasedCoeff D S (sparseSignal D S c) i = c i) ∧
      (∀ i ∉ S, debiasedCoeff D S (sparseSignal D S c) i = 0) ∧
      sparseSignal D S (debiasedCoeff D S (sparseSignal D S c)) = sparseSignal D S c := by
  have hinv := Matrix.nonsing_inv_mul (subGram D S) (subGram_isUnit_det S hunit hcoh hdom)
  have hdebiased : debiasedOn D S (sparseSignal D S c) = fun i : S => c i.1 := by
    unfold debiasedOn
    rw [corrOn_sparseSignal_eq_subGram_mulVec, Matrix.mulVec_mulVec, hinv, Matrix.one_mulVec]
  have hon : ∀ i ∈ S, debiasedCoeff D S (sparseSignal D S c) i = c i := fun i hi => by
    simp only [debiasedCoeff, hi, ↓reduceDIte, hdebiased]
  exact ⟨hon, fun i hi => by simp only [debiasedCoeff, hi, ↓reduceDIte],
    Finset.sum_congr rfl fun i hi => by rw [hon i hi]⟩

/-- **Exact Least-Squares Normal Equations for Arbitrary / Noisy Observations:** -/
theorem gram_debiasing_normal_equations [DecidableEq ι] {D : ι → E} {μ : ℝ}
    (S : Finset ι) (y : E)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (hdom : ((S.card - 1 : ℕ) : ℝ) * μ < 1) :
    ∀ i ∈ S, inner ℝ (D i) (y - sparseSignal D S (debiasedCoeff D S y)) = 0 := by
  have hmul := Matrix.mul_nonsing_inv (subGram D S) (subGram_isUnit_det S hunit hcoh hdom)
  have hcorr : corrOn D S (sparseSignal D S (debiasedCoeff D S y)) = corrOn D S y := by
    rw [corrOn_sparseSignal_eq_subGram_mulVec,
      show (fun i : S => debiasedCoeff D S y i.1) = debiasedOn D S y from
        funext fun i => by simp [debiasedCoeff, i.2],
      debiasedOn, Matrix.mulVec_mulVec, hmul, Matrix.one_mulVec]
  intro i hi
  rw [inner_sub_right]
  have hi_eq := congrFun hcorr ⟨i, hi⟩
  simp only [corrOn] at hi_eq
  linarith

/-- **Pythagorean Least-Squares Optimality of Gram Debiasing:** -/
theorem gram_debiasing_pythagorean_optimality [DecidableEq ι] {D : ι → E} {μ : ℝ}
    (S : Finset ι) (y : E) (w : ι → ℝ)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (hdom : ((S.card - 1 : ℕ) : ℝ) * μ < 1) :
    ‖y - sparseSignal D S w‖ ^ 2 =
      ‖y - sparseSignal D S (debiasedCoeff D S y)‖ ^ 2 +
        ‖sparseSignal D S (fun i => w i - debiasedCoeff D S y i)‖ ^ 2 := by
  let a_hat := debiasedCoeff D S y
  have hdiff : y - sparseSignal D S w =
      (y - sparseSignal D S a_hat) - sparseSignal D S (fun i => w i - a_hat i) := by
    unfold sparseSignal
    have hsub : (∑ l ∈ S, (w l - a_hat l) • D l) =
        (∑ l ∈ S, w l • D l) - ∑ l ∈ S, a_hat l • D l := by
      rw [← Finset.sum_sub_distrib]; exact Finset.sum_congr rfl fun _ _ => sub_smul _ _ _
    rw [hsub]; abel
  have horth :
      inner ℝ (y - sparseSignal D S a_hat) (sparseSignal D S (fun i => w i - a_hat i)) = 0 := by
    change inner ℝ (y - sparseSignal D S a_hat) (∑ i ∈ S, (w i - a_hat i) • D i) = 0
    rw [inner_sum]
    exact Finset.sum_eq_zero fun i hi => by
      rw [real_inner_smul_right, real_inner_comm,
        gram_debiasing_normal_equations S y hunit hcoh hdom i hi, mul_zero]
  rw [hdiff, norm_sub_sq_real, horth]; ring

/-- **Certified `ℓ₂` Noise-Stability of Gram Debiasing:** -/
theorem gram_debiasing_noisy_l2_bound [DecidableEq ι] {D : ι → E} {μ : ℝ}
    (S : Finset ι) (c : ι → ℝ) (η : E)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (hdom : ((S.card - 1 : ℕ) : ℝ) * μ < 1) :
    (1 - ((S.card - 1 : ℕ) : ℝ) * μ) ^ 2 *
        (∑ i ∈ S, (debiasedCoeff D S (sparseSignal D S c + η) i - c i) ^ 2) ≤
      ∑ i ∈ S, (inner ℝ (D i) η) ^ 2 := by
  have hmul := Matrix.mul_nonsing_inv (subGram D S) (subGram_isUnit_det S hunit hcoh hdom)
  let e : S → ℝ := fun i => debiasedCoeff D S (sparseSignal D S c + η) i.1 - c i.1
  have he_eq : subGram D S *ᵥ e = corrOn D S η := by
    rw [show e = debiasedOn D S (sparseSignal D S c + η) - (fun i : S => c i.1) from
        funext fun i => by simp [e, debiasedCoeff],
      Matrix.mulVec_sub, debiasedOn, Matrix.mulVec_mulVec, hmul, Matrix.one_mulVec,
      corrOn_add, corrOn_sparseSignal_eq_subGram_mulVec, add_sub_cancel_left]
  have hquad := subGram_quad_lower_bound S e hunit hcoh
  rw [he_eq] at hquad
  have hcs : (e ⬝ᵥ corrOn D S η) ^ 2 ≤ (e ⬝ᵥ e) * (corrOn D S η ⬝ᵥ corrOn D S η) := by
    simpa only [dotProduct, sq] using
      Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset S) e (corrOn D S η)
  have he_nn : 0 ≤ e ⬝ᵥ e := Finset.sum_nonneg fun i _ => mul_self_nonneg (e i)
  have hsq_le : ((1 - ((S.card - 1 : ℕ) : ℝ) * μ) * (e ⬝ᵥ e)) ^ 2 ≤
      (e ⬝ᵥ e) * (corrOn D S η ⬝ᵥ corrOn D S η) :=
    le_trans (pow_le_pow_left₀ (mul_nonneg (by linarith) he_nn) hquad 2) hcs
  have hdot_e : e ⬝ᵥ e = ∑ i ∈ S, (debiasedCoeff D S (sparseSignal D S c + η) i - c i) ^ 2 := by
    rw [← Finset.sum_coe_sort S (fun i => (debiasedCoeff D S (sparseSignal D S c + η) i - c i) ^ 2)]
    simp only [dotProduct, e, sq]
  have hdot_η : corrOn D S η ⬝ᵥ corrOn D S η = ∑ i ∈ S, (inner ℝ (D i) η) ^ 2 := by
    rw [← Finset.sum_coe_sort S (fun i => (inner ℝ (D i) η) ^ 2)]
    simp only [dotProduct, corrOn, sq]
  rw [← hdot_e, ← hdot_η]
  by_cases hz : e ⬝ᵥ e = 0
  · rw [hz, mul_zero]; exact Finset.sum_nonneg fun i _ => mul_self_nonneg (corrOn D S η i)
  · exact le_of_mul_le_mul_right (by linarith [hsq_le]) (lt_of_le_of_ne he_nn (Ne.symm hz))

/-- Worst-case Euclidean noise bound for Stage-2 Gram debiasing. -/
theorem gram_debiasing_noisy_norm_bound [DecidableEq ι] {D : ι → E} {μ : ℝ}
    (S : Finset ι) (c : ι → ℝ) (η : E)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (hdom : ((S.card - 1 : ℕ) : ℝ) * μ < 1) :
    (1 - ((S.card - 1 : ℕ) : ℝ) * μ) ^ 2 *
        (∑ i ∈ S, (debiasedCoeff D S (sparseSignal D S c + η) i - c i) ^ 2) ≤
      (S.card : ℝ) * ‖η‖ ^ 2 := by
  refine le_trans (gram_debiasing_noisy_l2_bound S c η hunit hcoh hdom) ?_
  calc ∑ i ∈ S, (inner ℝ (D i) η) ^ 2
      ≤ ∑ _i ∈ S, ‖η‖ ^ 2 := Finset.sum_le_sum fun i _ => by
        have hcs : |inner ℝ (D i) η| ≤ ‖η‖ := by
          simpa [hunit i] using abs_real_inner_le_norm (D i) η
        rw [← sq_abs]
        exact sq_le_sq' (by linarith [abs_nonneg (inner ℝ (D i) η)]) hcs
    _ = (S.card : ℝ) * ‖η‖ ^ 2 := by simp

/-- **End-to-End 2-Stage JumpReLU + Gram-Debiasing Exact Full Recovery:** -/
theorem jumprelu_debiasing_exact_full_recovery [Fintype ι] [DecidableEq ι] {D : ι → E}
    {μ c_min c_max τ : ℝ} {S : Finset ι} (a : ι → ℝ)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (ha_off : ∀ i ∉ S, a i = 0)
    (ha_on : ∀ i ∈ S, c_min ≤ a i ∧ |a i| ≤ c_max)
    (hc_min_pos : 0 < c_min)
    (hlo : (S.card : ℝ) * μ * c_max < τ)
    (hhi : τ < c_min - ((S.card - 1 : ℕ) : ℝ) * μ * c_max) :
    let y := ∑ i : ι, a i • D i
    let S_hat := jumpReLUSupport D τ y
    let a_hat := debiasedCoeff D S_hat y
    S_hat = S ∧ a_hat = a ∧ (∑ i : ι, a_hat i • D i) = y := by
  intro y S_hat a_hat
  have hy_eq : y = sparseSignal D S a := (sparseSignal_eq_univ_sum D a ha_off).symm
  have hS_hat : S_hat = S := by
    dsimp only [S_hat]; rw [hy_eq]
    exact sae_jumprelu_exact_support_recovery hunit hcoh ha_on hlo hhi
  have hdom : ((S.card - 1 : ℕ) : ℝ) * μ < 1 := by
    by_cases hle1 : S.card ≤ 1
    · rw [show S.card - 1 = 0 by omega]; norm_num
    · obtain ⟨i₀, hi₀⟩ := Finset.card_pos.mp (by omega : 0 < S.card)
      have hcmin_le_cmax : c_min ≤ c_max :=
        le_trans (ha_on i₀ hi₀).1 (le_trans (le_abs_self (a i₀)) (ha_on i₀ hi₀).2)
      have hcmax_pos : 0 < c_max := lt_of_lt_of_le hc_min_pos hcmin_le_cmax
      obtain ⟨i, _, j, _, hij⟩ := Finset.one_lt_card.mp (by omega : 1 < S.card)
      have hμ_nn : 0 ≤ μ := le_trans (abs_nonneg _) (hcoh i j hij)
      have hS_nn : (0 : ℝ) ≤ (S.card : ℝ) := Nat.cast_nonneg S.card
      have hmul_lt : ((S.card - 1 : ℕ) : ℝ) * μ * c_max < 1 * c_max := by
        nlinarith [mul_nonneg hμ_nn hcmax_pos.le]
      exact lt_of_mul_lt_mul_right hmul_lt hcmax_pos.le
  have hdeb := gram_debiasing_exact_recovery S a hunit hcoh hdom
  have ha_hat : a_hat = a := by
    funext i; dsimp only [a_hat]; rw [hS_hat, hy_eq]
    by_cases hi : i ∈ S
    · exact hdeb.1 i hi
    · rw [hdeb.2.1 i hi, ha_off i hi]
  exact ⟨hS_hat, ha_hat, by rw [ha_hat]⟩

/-- **Exact Dynamic-Range Corridor `iff` (`(2k - 1) μ R < 1`):** -/
theorem jumprelu_dynamic_range_window_iff {S : Finset ι} (hS : S.Nonempty)
    (μ c_min c_max : ℝ) (hc_min_pos : 0 < c_min) :
    (∃ τ : ℝ, (S.card : ℝ) * μ * c_max < τ ∧ τ < c_min - ((S.card - 1 : ℕ) : ℝ) * μ * c_max) ↔
      (2 * (S.card : ℝ) - 1) * μ * (c_max / c_min) < 1 := by
  rw [sae_jumprelu_window_nonempty_iff hS μ c_min c_max, mul_div_assoc', div_lt_one hc_min_pos]

/-- **Necessity of Stage-2 Debiasing:** raw 1-step encoder correlation equals `c_i` iff
cross-atom interference vanishes. -/
theorem raw_correlation_bias_eq_zero_iff [DecidableEq ι] {D : ι → E} (S : Finset ι) (c : ι → ℝ)
    {i : ι} (hi : i ∈ S) (hunit : ‖D i‖ = 1) :
    inner ℝ (D i) (sparseSignal D S c) = c i ↔
      ∑ l ∈ S.erase i, c l * inner ℝ (D i) (D l) = 0 := by
  rw [encoder_true_preact_eq S c hi hunit]
  constructor <;> intro h <;> linarith

end GramDebiasing

section WelchCeilingAndConverses

/-- **Welch-Bound Maximum Sparsity Ceiling:**
`(2k - 1) * welchBound d M < 1`, equivalently `(2k - 1)² (M - d) < d (M - 1)`. -/
theorem welch_uniqueness_sparsity_ceiling {d M k : ℕ} (F : Matrix (Fin d) (Fin M) ℝ) {μ : ℝ}
    (hd : 0 < d) (hM : d < M) (hk : 1 ≤ k)
    (hunit : IsUnitDictionary F)
    (hcoh : ∀ i j : Fin M, i ≠ j → |gram F i j| ≤ μ)
    (hbound : (2 * (k : ℝ) - 1) * μ < 1) :
    (2 * (k : ℝ) - 1) * welchBound d M < 1 ∧
      (2 * (k : ℝ) - 1) ^ 2 * ((M : ℝ) - (d : ℝ)) < (d : ℝ) * ((M : ℝ) - 1) := by
  obtain ⟨i, j, hij, hfloor⟩ := welch_coherence_abs_floor hd hM F hunit
  have h2k_pos : (0 : ℝ) < 2 * (k : ℝ) - 1 := by
    have : (1 : ℝ) ≤ (k : ℝ) := Nat.one_le_cast.mpr hk; linarith
  have hpart1 : (2 * (k : ℝ) - 1) * welchBound d M < 1 :=
    lt_of_le_of_lt (mul_le_mul_of_nonneg_left (le_trans hfloor (hcoh i j hij)) h2k_pos.le) hbound
  have hsq_lt : ((2 * (k : ℝ) - 1) * welchBound d M) ^ 2 < 1 := by
    nlinarith [mul_pos h2k_pos (welchBound_pos hd hM)]
  have hwb_sq : (welchBound d M) ^ 2 = welchSq d M := Real.sq_sqrt (welchSq_pos hd hM).le
  rw [mul_pow, hwb_sq] at hsq_lt
  have hden_pos : (0 : ℝ) < (d : ℝ) * ((M : ℝ) - 1) :=
    mul_pos (Nat.cast_pos.mpr hd) (by have : (1 : ℝ) < (M : ℝ) := Nat.one_lt_cast.mpr (by omega); linarith)
  unfold welchSq at hsq_lt
  rw [mul_div_assoc', div_lt_one hden_pos] at hsq_lt
  exact ⟨hpart1, hsq_lt⟩

/-- **High-Oversubscription `O(√d)` Welch Sparsity Wall (`M ≥ 2 d`):** -/
theorem welch_high_oversubscription_sqrt_d_wall {d M k : ℕ} (F : Matrix (Fin d) (Fin M) ℝ) {μ : ℝ}
    (hd : 0 < d) (hM : 2 * d ≤ M) (hk : 1 ≤ k)
    (hunit : IsUnitDictionary F)
    (hcoh : ∀ i j : Fin M, i ≠ j → |gram F i j| ≤ μ)
    (hbound : (2 * (k : ℝ) - 1) * μ < 1) :
    1 / (2 * (d : ℝ)) < welchSq d M ∧ (2 * (k : ℝ) - 1) ^ 2 < 2 * (d : ℝ) := by
  have hceil := welch_uniqueness_sparsity_ceiling F hd (by omega : d < M) hk hunit hcoh hbound
  have hd_pos : (0 : ℝ) < (d : ℝ) := Nat.cast_pos.mpr hd
  have hM_ge : 2 * (d : ℝ) ≤ (M : ℝ) := by exact_mod_cast hM
  have hM1_pos : (0 : ℝ) < (M : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (M : ℝ) := by exact_mod_cast (show 2 ≤ M by omega)
    linarith
  have hwelch_gt : 1 / (2 * (d : ℝ)) < welchSq d M := by
    unfold welchSq
    rw [div_lt_div_iff₀ (mul_pos two_pos hd_pos) (mul_pos hd_pos hM1_pos)]
    nlinarith
  have h2k_sq_lt : (2 * (k : ℝ) - 1) ^ 2 < 2 * (d : ℝ) :=
    lt_of_mul_lt_mul_right
      (lt_trans hceil.2 (by nlinarith : (d : ℝ) * ((M : ℝ) - 1) < 2 * (d : ℝ) * ((M : ℝ) - (d : ℝ))))
      (by linarith : (0 : ℝ) ≤ (M : ℝ) - (d : ℝ))
  exact ⟨hwelch_gt, h2k_sq_lt⟩

/-- Signed Simplex ETF dictionary of `2k` unit atoms in the `(2k - 1)`-dimensional zero-sum
hyperplane of `ℝ^(2k)`. -/
noncomputable def signedSimplexETF (k : ℕ) (i : Fin (2 * k)) : EuclideanSpace ℝ (Fin (2 * k)) :=
  if i.1 < k then canonicalSimplexETF (2 * k) i else -(canonicalSimplexETF (2 * k) i)

private theorem canonicalSimplexETF_coord_sum_zero {n : ℕ} (hn : 0 < n) (i : Fin n) :
    ∑ c : Fin n, (canonicalSimplexETF n i) c = 0 := by
  have hn_pos : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.mpr hn
  unfold canonicalSimplexETF
  set s : ℝ := Real.sqrt ((n : ℝ) / ((n : ℝ) - 1))
  have hterm : ∀ c : Fin n,
      (s • (EuclideanSpace.single i (1 : ℝ) -
        ((n : ℝ)⁻¹) • ∑ j : Fin n, EuclideanSpace.single j (1 : ℝ))) c =
        s * ((if c = i then (1 : ℝ) else 0) - (n : ℝ)⁻¹) := fun c => by
    have hones : (∑ j : Fin n, EuclideanSpace.single j (1 : ℝ)) c = 1 := by
      change (WithLp.ofLp (∑ j : Fin n, EuclideanSpace.single j (1 : ℝ))) c = 1
      rw [WithLp.ofLp_sum, Finset.sum_apply]; simp [PiLp.single_apply]
    change s * ((EuclideanSpace.single i (1 : ℝ)) c -
      (n : ℝ)⁻¹ * (∑ j : Fin n, EuclideanSpace.single j (1 : ℝ)) c) = _
    rw [hones, mul_one, PiLp.single_apply 2 ℝ i (1 : ℝ) c]
  rw [Finset.sum_congr rfl (fun c _ => hterm c), ← Finset.mul_sum, Finset.sum_sub_distrib,
    Finset.sum_ite_eq', if_pos (Finset.mem_univ i), Finset.sum_const, Finset.card_univ,
    Fintype.card_fin, nsmul_eq_mul, mul_inv_cancel₀ hn_pos.ne', sub_self, mul_zero]

private theorem card_filter_lt_k (k : ℕ) :
    (Finset.univ.filter (fun i : Fin (2 * k) => i.1 < k)).card = k := by
  have hbij : Finset.univ.filter (fun i : Fin (2 * k) => i.1 < k) =
      Finset.univ.image (fun j : Fin k => (⟨j.1, by omega⟩ : Fin (2 * k))) := by
    ext i; simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_image]
    exact ⟨fun hi => ⟨⟨i.1, hi⟩, Fin.ext rfl⟩, fun ⟨j, hj⟩ => hj ▸ j.2⟩
  rw [hbij, Finset.card_image_of_injective]
  · simp
  · intro _ _ h; have hv := congrArg Fin.val h; dsimp only at hv; exact Fin.ext hv

private theorem card_filter_ge_k (k : ℕ) :
    (Finset.univ.filter (fun i : Fin (2 * k) => k ≤ i.1)).card = k := by
  have hbij : Finset.univ.filter (fun i : Fin (2 * k) => k ≤ i.1) =
      Finset.univ.image (fun j : Fin k => (⟨k + j.1, by omega⟩ : Fin (2 * k))) := by
    ext i; simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_image]
    exact ⟨fun hi => ⟨⟨i.1 - k, by omega⟩, Fin.ext (by dsimp only; omega)⟩,
      fun ⟨j, hj⟩ => by subst hj; dsimp only; omega⟩
  rw [hbij, Finset.card_image_of_injective]
  · simp
  · intro _ _ h; have hv := congrArg Fin.val h; dsimp only at hv; exact Fin.ext (by omega)

/-- **Exact `∀ k ≥ 1` Welch-Optimal Nonnegative `k`-Sparse Collision Witness at `(2k - 1) μ = 1`:**
Constructs `2k` unit atoms in the `(2k - 1)`-dimensional zero-sum hyperplane attaining exact
Welch coherence `|⟨D_i, D_j⟩| = 1 / (2k - 1)` with two distinct disjoint nonnegative `k`-sparse
vectors producing the identical signal. -/
theorem simplex_etf_sharp_uniqueness_failure (k : ℕ) (hk : 1 ≤ k) :
    ∃ (a b : Fin (2 * k) → ℝ),
      IsUnitDict (signedSimplexETF k) ∧
      (∀ i j : Fin (2 * k), i ≠ j →
        |inner ℝ (signedSimplexETF k i) (signedSimplexETF k j)| = 1 / (2 * (k : ℝ) - 1)) ∧
      (∀ i : Fin (2 * k), ∑ c : Fin (2 * k), (signedSimplexETF k i) c = 0) ∧
      (∀ i : Fin (2 * k), 0 ≤ a i ∧ 0 ≤ b i) ∧
      (coeffSupport a).card = k ∧
      (coeffSupport b).card = k ∧
      Disjoint (coeffSupport a) (coeffSupport b) ∧
      a ≠ b ∧
      (∑ i : Fin (2 * k), a i • signedSimplexETF k i) =
        (∑ i : Fin (2 * k), b i • signedSimplexETF k i) := by
  have h2k : 2 ≤ 2 * k := by omega
  have h2k1_pos : (0 : ℝ) < 2 * (k : ℝ) - 1 := by
    have : (1 : ℝ) ≤ (k : ℝ) := Nat.one_le_cast.mpr hk; linarith
  have hunit : IsUnitDict (signedSimplexETF k) := fun i => by
    unfold signedSimplexETF; split_ifs
    · exact canonicalSimplexETF_norm_eq_one h2k i
    · rw [norm_neg]; exact canonicalSimplexETF_norm_eq_one h2k i
  have hcoh : ∀ i j : Fin (2 * k), i ≠ j →
      |inner ℝ (signedSimplexETF k i) (signedSimplexETF k j)| = 1 / (2 * (k : ℝ) - 1) :=
    fun i j hij => by
      have hinner_abs :
          |inner ℝ (signedSimplexETF k i) (signedSimplexETF k j)| =
            |inner ℝ (canonicalSimplexETF (2 * k) i) (canonicalSimplexETF (2 * k) j)| := by
        unfold signedSimplexETF; split_ifs <;> simp [inner_neg_left, inner_neg_right, abs_neg]
      rw [hinner_abs, canonicalSimplexETF_inner h2k i j, if_neg hij]
      unfold simplexCoherence
      rw [show ((2 * k : ℕ) : ℝ) - 1 = 2 * (k : ℝ) - 1 by push_cast; ring,
        abs_neg, abs_of_pos (div_pos one_pos h2k1_pos)]
  have hcoord_sum : ∀ i : Fin (2 * k), ∑ c : Fin (2 * k), (signedSimplexETF k i) c = 0 := fun i => by
    unfold signedSimplexETF; split_ifs
    · exact canonicalSimplexETF_coord_sum_zero (by omega) i
    · simp_rw [show ∀ c : Fin (2 * k), (-(canonicalSimplexETF (2 * k) i)) c =
          -((canonicalSimplexETF (2 * k) i) c) from fun _ => rfl,
        Finset.sum_neg_distrib, canonicalSimplexETF_coord_sum_zero (by omega) i, neg_zero]
  let a : Fin (2 * k) → ℝ := fun i => if i.1 < k then 1 else 0
  let b : Fin (2 * k) → ℝ := fun i => if k ≤ i.1 then 1 else 0
  have hsupp_a : coeffSupport a = Finset.univ.filter (fun i : Fin (2 * k) => i.1 < k) := by
    ext i; simp [mem_coeffSupport, a]
  have hsupp_b : coeffSupport b = Finset.univ.filter (fun i : Fin (2 * k) => k ≤ i.1) := by
    ext i; simp [mem_coeffSupport, b]
  refine ⟨a, b, hunit, hcoh, hcoord_sum,
    fun i => by dsimp only [a, b]; constructor <;> split_ifs <;> norm_num,
    by rw [hsupp_a, card_filter_lt_k],
    by rw [hsupp_b, card_filter_ge_k],
    by rw [hsupp_a, hsupp_b, Finset.disjoint_filter]; intro _ _ _ _; omega,
    fun hEq => by
      have h0 := congrFun hEq ⟨0, by omega⟩
      have hlt : (0 : ℕ) < k := by omega
      have hnotge : ¬ k ≤ 0 := by omega
      simp [a, b, hlt, hnotge] at h0,
    sub_eq_zero.mp ?_⟩
  rw [← Finset.sum_sub_distrib]
  have hterm : ∀ i : Fin (2 * k),
      a i • signedSimplexETF k i - b i • signedSimplexETF k i =
        canonicalSimplexETF (2 * k) i := fun i => by
    dsimp only [a, b, signedSimplexETF]
    by_cases hi : i.1 < k
    · simp [hi, show ¬ k ≤ i.1 by omega]
    · simp [hi, show k ≤ i.1 by omega]
  simp_rw [hterm]
  exact canonicalSimplexETF_sum_zero h2k

/-- **Exact Welch Attainment of `signedSimplexETF k`:**
`1 / (2k - 1) = welchBound (2k - 1) (2k)`. -/
theorem signedSimplexETF_coherence_eq_welch (k : ℕ) (hk : 1 ≤ k) :
    1 / (2 * (k : ℝ) - 1) = welchBound (2 * k - 1) (2 * k) := by
  have h2k1_pos : (0 : ℝ) < 2 * (k : ℝ) - 1 := by
    have : (1 : ℝ) ≤ (k : ℝ) := Nat.one_le_cast.mpr hk; linarith
  have hsq : (1 / (2 * (k : ℝ) - 1)) ^ 2 = welchSq (2 * k - 1) (2 * k) := by
    unfold welchSq
    rw [Nat.cast_sub (by omega : 1 ≤ 2 * k), Nat.cast_mul, Nat.cast_ofNat, Nat.cast_one]
    field_simp [h2k1_pos.ne']; ring
  unfold welchBound
  rw [← hsq, Real.sqrt_sq (div_nonneg zero_le_one h2k1_pos.le)]

/-- **Universal Oversubscribed Nonnegative Collision Converse:**
For EVERY oversubscribed matrix `F : Matrix (Fin d) (Fin M) ℝ` (`d < M`), there exist distinct
disjoint nonnegative vectors `a, b ≥ 0` with `F *ᵥ a = F *ᵥ b`. -/
theorem oversubscribed_nonnegative_collision {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ)
    (hM : d < M) :
    ∃ (a b : Fin M → ℝ),
      (∀ i : Fin M, 0 ≤ a i ∧ 0 ≤ b i) ∧
      Disjoint (coeffSupport a) (coeffSupport b) ∧
      a ≠ b ∧
      F.mulVec a = F.mulVec b := by
  obtain ⟨α, hα_ne, hα_ker⟩ := oversubscribed_exists_nonzero_kernel hM F
  let a : Fin M → ℝ := fun i => max (α i) 0
  let b : Fin M → ℝ := fun i => max (-α i) 0
  have hsub : a - b = α := funext fun i => by
    dsimp only [Pi.sub_apply, a, b]; exact max_zero_sub_max_neg_zero (α i)
  refine ⟨a, b, fun _ => ⟨le_max_right _ _, le_max_right _ _⟩,
    Finset.disjoint_left.mpr fun i ha hb => ?_,
    fun hEq => hα_ne (by rw [← hsub, hEq, sub_self]),
    sub_eq_zero.mp (by rw [← Matrix.mulVec_sub, hsub, hα_ker])⟩
  rw [mem_coeffSupport] at ha hb; dsimp only [a, b] at ha hb
  rcases le_total 0 (α i) with h | h
  · rw [max_eq_right (neg_nonpos.mpr h)] at hb; exact hb rfl
  · rw [max_eq_right h] at ha; exact ha rfl

/-- **Explicit Collinear `k = 1` Collision Witness:** -/
theorem collinear_k1_collision_witness {d M : ℕ} (hd : 0 < d) (hM : 2 ≤ M) :
    ∃ (F : Matrix (Fin d) (Fin M) ℝ) (a b : Fin M → ℝ),
      IsUnitDictionary F ∧
      (∀ i : Fin M, 0 ≤ a i ∧ 0 ≤ b i) ∧
      (coeffSupport a).card = 1 ∧
      (coeffSupport b).card = 1 ∧
      a ≠ b ∧
      F.mulVec a = F.mulVec b := by
  let F : Matrix (Fin d) (Fin M) ℝ := fun r _ => if r.1 = 0 then (1 : ℝ) else 0
  let i0 : Fin M := ⟨0, by omega⟩
  let i1 : Fin M := ⟨1, by omega⟩
  let a : Fin M → ℝ := Pi.single i0 (1 : ℝ)
  let b : Fin M → ℝ := Pi.single i1 (1 : ℝ)
  have hunit : IsUnitDictionary F := fun _ => by
    simp only [gram, Matrix.mul_apply, Matrix.transpose_apply, F]
    rw [Finset.sum_eq_single (⟨0, hd⟩ : Fin d)]
    · simp
    · intro r _ hr; simp [show r.1 ≠ 0 from fun hz => hr (Fin.ext hz)]
    · intro hnot; exact (hnot (Finset.mem_univ _)).elim
  have hsupp : ∀ j : Fin M, coeffSupport (Pi.single j (1 : ℝ)) = {j} := fun j => by
    ext i; simp only [mem_coeffSupport, Finset.mem_singleton, Pi.single_apply]
    by_cases h : i = j <;> simp [h]
  refine ⟨F, a, b, hunit,
    fun i => by dsimp only [a, b]; simp only [Pi.single_apply]; constructor <;> split_ifs <;> norm_num,
    by rw [hsupp i0, Finset.card_singleton],
    by rw [hsupp i1, Finset.card_singleton],
    fun hEq => by
      have h0 := congrFun hEq i0
      have h01 : i0 ≠ i1 := fun h => by have hv := congrArg Fin.val h; simp [i0, i1] at hv
      simp [a, b, h01] at h0,
    funext fun r => ?_⟩
  simp only [Matrix.mulVec, dotProduct, a, b, Pi.single_apply]
  rw [Finset.sum_eq_single i0 (fun _ _ hj => by simp [hj]) (fun h => (h (Finset.mem_univ _)).elim),
    Finset.sum_eq_single i1 (fun _ _ hj => by simp [hj]) (fun h => (h (Finset.mem_univ _)).elim)]
  simp [F]

end WelchCeilingAndConverses

section DynamicRangeFreeSignedOMP

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
variable {ι : Type*}

/-- Orthogonal projection residual after Stage-2 Gram-inverse debiasing on support `K`:
`r_K(y) = y - D_K (G_K⁻¹ D_Kᵀ y)`. -/
noncomputable def gramResidual [DecidableEq ι] (D : ι → E) (K : Finset ι) (y : E) : E :=
  y - sparseSignal D K (debiasedCoeff D K y)

/-- Any tie-breaking-free greedy signed-OMP selection rule: chooses an atom maximizing
absolute correlation `|⟨D_j, r⟩|` with the current residual `r`. -/
def IsValidOMPSelector [Fintype ι] (D : ι → E) (sel : E → ι) : Prop :=
  ∀ (r : E) (j : ι), |inner ℝ (D j) r| ≤ |inner ℝ (D (sel r)) r|

/-- One step of signed Orthogonal Matching Pursuit. -/
noncomputable def ompStep [DecidableEq ι] (D : ι → E) (sel : E → ι) (y : E) (K : Finset ι) :
    Finset ι :=
  insert (sel (gramResidual D K y)) K

/-- `t`-step signed Orthogonal Matching Pursuit support starting from `∅`. -/
noncomputable def ompSupport [DecidableEq ι] (D : ι → E) (sel : E → ι) (y : E) (t : ℕ) :
    Finset ι :=
  (ompStep D sel y)^[t] ∅

/-- Non-vacuity: every finite nonempty dictionary admits a valid greedy signed-OMP selector. -/
theorem exists_valid_omp_selector [Fintype ι] [Nonempty ι] (D : ι → E) :
    ∃ sel : E → ι, IsValidOMPSelector D sel := by
  classical
  have hne : (Finset.univ : Finset ι).Nonempty := Finset.univ_nonempty
  refine ⟨fun r => Classical.choose (Finset.exists_max_image Finset.univ (fun j => |inner ℝ (D j) r|) hne),
    fun r j => (Classical.choose_spec (Finset.exists_max_image Finset.univ
      (fun j => |inner ℝ (D j) r|) hne)).2 j (Finset.mem_univ j)⟩

theorem gramResidual_empty [DecidableEq ι] (D : ι → E) (y : E) :
    gramResidual D ∅ y = y := by
  simp [gramResidual, sparseSignal]

theorem debiasedCoeff_add [DecidableEq ι] (D : ι → E) (K : Finset ι) (y₁ y₂ : E) (i : ι) :
    debiasedCoeff D K (y₁ + y₂) i = debiasedCoeff D K y₁ i + debiasedCoeff D K y₂ i := by
  by_cases hi : i ∈ K
  · simp only [debiasedCoeff, hi, ↓reduceDIte, debiasedOn, corrOn_add, Matrix.mulVec_add,
      Pi.add_apply]
  · simp [debiasedCoeff, hi]

theorem gramResidual_add [DecidableEq ι] (D : ι → E) (K : Finset ι) (y₁ y₂ : E) :
    gramResidual D K (y₁ + y₂) = gramResidual D K y₁ + gramResidual D K y₂ := by
  unfold gramResidual sparseSignal
  have hsum :
      ∑ l ∈ K, debiasedCoeff D K (y₁ + y₂) l • D l =
        (∑ l ∈ K, debiasedCoeff D K y₁ l • D l) + ∑ l ∈ K, debiasedCoeff D K y₂ l • D l := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun l _ => by rw [debiasedCoeff_add, add_smul]
  rw [hsum]; abel

theorem gramResidual_orthogonal [DecidableEq ι] {D : ι → E} {μ : ℝ} (K : Finset ι) (y : E)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (hdom : ((K.card - 1 : ℕ) : ℝ) * μ < 1) {i : ι} (hi : i ∈ K) :
    inner ℝ (D i) (gramResidual D K y) = 0 :=
  gram_debiasing_normal_equations K y hunit hcoh hdom i hi

/-- Exact singleton Gram-debiasing ↔ 1-D OLS coefficient identity. -/
theorem debiasedCoeff_singleton_eq_olsAlpha [DecidableEq ι] (D : ι → E) (i₀ : ι) (y : E) :
    debiasedCoeff D {i₀} y i₀ = olsAlpha y (D i₀) := by
  have hmem : i₀ ∈ ({i₀} : Finset ι) := Finset.mem_singleton_self i₀
  simp only [debiasedCoeff, hmem, ↓reduceDIte, debiasedOn]
  by_cases h0 : D i₀ = 0
  · have hcorr : corrOn D {i₀} y = 0 := by
      funext a; have ha : a.1 = i₀ := Finset.mem_singleton.mp a.2; simp [corrOn, ha, h0]
    rw [hcorr, Matrix.mulVec_zero, Pi.zero_apply, h0, olsAlpha, inner_zero_right, zero_div]
  · have hnorm_ne : ‖D i₀‖ ^ 2 ≠ 0 := pow_ne_zero 2 (norm_ne_zero_iff.mpr h0)
    let B : Matrix ({i₀} : Finset ι) ({i₀} : Finset ι) ℝ := fun _ _ => (‖D i₀‖ ^ 2)⁻¹
    have hmul : subGram D {i₀} * B = 1 := by
      ext a b
      have ha : a.1 = i₀ := Finset.mem_singleton.mp a.2
      have hb : b.1 = i₀ := Finset.mem_singleton.mp b.2
      have hab : a = b := Subtype.ext (ha.trans hb.symm)
      subst hab
      rw [Matrix.mul_apply, Matrix.one_apply_eq]
      have huniv : (Finset.univ : Finset ({i₀} : Finset ι)) = {a} := by
        ext k; simp only [Finset.mem_univ, Finset.mem_singleton, true_iff]
        exact Subtype.ext ((Finset.mem_singleton.mp k.2).trans ha.symm)
      rw [huniv, Finset.sum_singleton]
      simp only [subGram, B, ha, real_inner_self_eq_norm_sq]
      exact mul_inv_cancel₀ hnorm_ne
    have hinv : (subGram D {i₀})⁻¹ = B := Matrix.inv_eq_right_inv hmul
    rw [hinv]
    simp only [Matrix.mulVec, dotProduct, B]
    have huniv : (Finset.univ : Finset ({i₀} : Finset ι)) = {⟨i₀, hmem⟩} := by
      ext k; simp only [Finset.mem_univ, Finset.mem_singleton, true_iff]
      exact Subtype.ext (Finset.mem_singleton.mp k.2)
    rw [huniv, Finset.sum_singleton]
    simp only [corrOn, olsAlpha, real_inner_comm (D i₀) y, div_eq_inv_mul]

theorem gramResidual_singleton_eq_ols [DecidableEq ι] (D : ι → E) (i₀ : ι) (y : E) :
    gramResidual D {i₀} y = y - olsAlpha y (D i₀) • D i₀ := by
  simp only [gramResidual, sparseSignal, Finset.sum_singleton, debiasedCoeff_singleton_eq_olsAlpha]

theorem gramResidual_singleton_norm_sq_drop [DecidableEq ι] (D : ι → E) (i₀ : ι) (y : E) :
    ‖gramResidual D {i₀} y‖ ^ 2 = ‖y‖ ^ 2 - (olsAlpha y (D i₀)) ^ 2 * ‖D i₀‖ ^ 2 := by
  rw [gramResidual_singleton_eq_ols]
  have hex := ols_excess y (D i₀) 0
  simp only [zero_smul, sub_zero, zero_sub, neg_sq] at hex
  linarith

/-- **Per-Step Residual Energy Drop:** adjoining any unit atom `i ∉ K` drops squared residual
energy by at least `⟨D_i, r_K⟩²`. -/
theorem gramResidual_insert_norm_sq_drop [DecidableEq ι] {D : ι → E} {μ : ℝ} (K : Finset ι) (y : E)
    {i : ι} (hi : i ∉ K) (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (hdom : (((insert i K).card - 1 : ℕ) : ℝ) * μ < 1) :
    ‖gramResidual D (insert i K) y‖ ^ 2 ≤
      ‖gramResidual D K y‖ ^ 2 - (inner ℝ (D i) (gramResidual D K y)) ^ 2 := by
  let rK := gramResidual D K y
  let α := olsAlpha rK (D i)
  let w : ι → ℝ := fun l => if l = i then α else debiasedCoeff D K y l
  have hsig : sparseSignal D (insert i K) w =
      α • D i + sparseSignal D K (debiasedCoeff D K y) := by
    unfold sparseSignal
    rw [Finset.sum_insert hi]; simp only [w, ↓reduceIte]; congr 1
    exact Finset.sum_congr rfl fun l hl => by
      have hne : l ≠ i := fun hEq => hi (hEq ▸ hl); simp [hne]
  have hdiff : y - sparseSignal D (insert i K) w = rK - α • D i := by
    rw [hsig]; simp only [rK, gramResidual]; abel
  have hpyth := gram_debiasing_pythagorean_optimality (insert i K) y w hunit hcoh hdom
  have hle : ‖gramResidual D (insert i K) y‖ ^ 2 ≤ ‖rK - α • D i‖ ^ 2 := by
    have hnn : 0 ≤ ‖sparseSignal D (insert i K)
        (fun l => w l - debiasedCoeff D (insert i K) y l)‖ ^ 2 := sq_nonneg _
    rw [hdiff] at hpyth
    change ‖y - sparseSignal D (insert i K) (debiasedCoeff D (insert i K) y)‖ ^ 2 ≤ _
    linarith
  have hex := ols_excess rK (D i) 0
  simp only [zero_smul, sub_zero, zero_sub, neg_sq] at hex
  have hα : α = inner ℝ (D i) rK := by simp [α, olsAlpha, hunit i, real_inner_comm]
  have heq : ‖rK - α • D i‖ ^ 2 = ‖rK‖ ^ 2 - (inner ℝ (D i) rK) ^ 2 := by
    have h1 : ‖D i‖ ^ 2 = 1 := by rw [hunit i]; norm_num
    rw [h1, mul_one] at hex; rw [← hα]; linarith
  exact hle.trans heq.le

private theorem dom_of_subset {S T : Finset ι} {μ : ℝ} (hST : S ⊆ T) (hμ : 0 ≤ μ)
    (hdom : ((T.card - 1 : ℕ) : ℝ) * μ < 1) :
    ((S.card - 1 : ℕ) : ℝ) * μ < 1 := by
  have hcard : ((S.card - 1 : ℕ) : ℝ) ≤ ((T.card - 1 : ℕ) : ℝ) :=
    Nat.cast_le.mpr (Nat.sub_le_sub_right (Finset.card_le_card hST) 1)
  nlinarith

private theorem sparseSignal_split [DecidableEq ι] (D : ι → E) {S K : Finset ι} (hKS : K ⊆ S)
    (c : ι → ℝ) :
    sparseSignal D S c = sparseSignal D K c + sparseSignal D (S \ K) c := by
  unfold sparseSignal
  have hunion : K ∪ (S \ K) = S := Finset.union_sdiff_of_subset hKS
  have hdisj : Disjoint K (S \ K) := disjoint_sdiff_self_right
  rw [← hunion, Finset.sum_union hdisj, hunion]

theorem gramResidual_eq_zero_of_subset [DecidableEq ι] {D : ι → E} {μ : ℝ} {S K : Finset ι}
    (hSK : S ⊆ K) (c : ι → ℝ) (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (hdomK : ((K.card - 1 : ℕ) : ℝ) * μ < 1) :
    gramResidual D K (sparseSignal D S c) = 0 := by
  let c_ext : ι → ℝ := fun i => if i ∈ S then c i else 0
  have hsig : sparseSignal D S c = sparseSignal D K c_ext := by
    unfold sparseSignal
    rw [← Finset.sum_subset hSK (fun i _ hi => by simp [c_ext, hi])]
    exact Finset.sum_congr rfl fun i hi => by simp [c_ext, hi]
  rw [hsig, gramResidual, (gram_debiasing_exact_recovery K c_ext hunit hcoh hdomK).2.2, sub_self]

theorem gramResidual_eq_missed_support [DecidableEq ι] {D : ι → E} {μ : ℝ} {S K : Finset ι}
    (hKS : K ⊆ S) (c : ι → ℝ) (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (hdomK : ((K.card - 1 : ℕ) : ℝ) * μ < 1) :
    gramResidual D K (sparseSignal D S c) = gramResidual D K (sparseSignal D (S \ K) c) := by
  rw [sparseSignal_split D hKS c, gramResidual_add,
    gramResidual_eq_zero_of_subset Finset.Subset.rfl c hunit hcoh hdomK, zero_add]

/-- **Exact Zero-Residual Stopping Law:**
`gramResidual D K (sparseSignal D S c) = 0 ↔ S ⊆ K`. -/
theorem gramResidual_zero_iff_support_subset [DecidableEq ι] {D : ι → E} {μ : ℝ} (S K : Finset ι)
    (c : ι → ℝ) (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ) (hμ : 0 ≤ μ)
    (hdom : (((S ∪ K).card - 1 : ℕ) : ℝ) * μ < 1) (hc_nz : ∀ i ∈ S, c i ≠ 0) :
    gramResidual D K (sparseSignal D S c) = 0 ↔ S ⊆ K := by
  constructor
  · intro hzero i hi
    by_contra hiK
    let a_hat := debiasedCoeff D K (sparseSignal D S c)
    let d : ι → ℝ := fun l => (if l ∈ S then c l else 0) - (if l ∈ K then a_hat l else 0)
    have hsig_S : sparseSignal D S c = sparseSignal D (S ∪ K) (fun l => if l ∈ S then c l else 0) := by
      unfold sparseSignal
      rw [← Finset.sum_subset Finset.subset_union_left (fun l _ hl => by simp [hl])]
      exact Finset.sum_congr rfl fun l hl => by simp [hl]
    have hsig_K : sparseSignal D K a_hat =
        sparseSignal D (S ∪ K) (fun l => if l ∈ K then a_hat l else 0) := by
      unfold sparseSignal
      rw [← Finset.sum_subset Finset.subset_union_right (fun l _ hl => by simp [hl])]
      exact Finset.sum_congr rfl fun l hl => by simp [hl]
    have hsig_d : sparseSignal D (S ∪ K) d = gramResidual D K (sparseSignal D S c) := by
      rw [gramResidual]
      change sparseSignal D (S ∪ K) d = sparseSignal D S c - sparseSignal D K a_hat
      rw [hsig_S, hsig_K]; unfold sparseSignal; rw [← Finset.sum_sub_distrib]
      exact Finset.sum_congr rfl fun l _ => by simp [d, sub_smul]
    have hgersh := (gram_submatrix_gershgorin_bounds (S ∪ K) d hunit hcoh).1
    rw [hsig_d, hzero, norm_zero, zero_pow two_ne_zero] at hgersh
    have hsum_zero : ∑ l ∈ S ∪ K, (d l) ^ 2 = 0 :=
      le_antisymm (by nlinarith) (Finset.sum_nonneg fun _ _ => sq_nonneg _)
    have hdi_sq : (d i) ^ 2 = 0 :=
      (Finset.sum_eq_zero_iff_of_nonneg fun l _ => sq_nonneg (d l)).mp hsum_zero i
        (Finset.mem_union_left K hi)
    have hdi : d i = 0 := sq_eq_zero_iff.mp hdi_sq
    simp only [d, hi, hiK, ↓reduceIte, sub_zero] at hdi
    exact hc_nz i hi hdi
  · intro hSK
    exact gramResidual_eq_zero_of_subset hSK c hunit hcoh
      (dom_of_subset Finset.subset_union_right hμ hdom)

/-- **Missed-Support Energy Lower Sandwich:** -/
theorem gramResidual_missed_support_energy_lower [DecidableEq ι] {D : ι → E} {μ : ℝ}
    {S K : Finset ι} (hKS : K ⊆ S) (c : ι → ℝ)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (hdom : ((S.card - 1 : ℕ) : ℝ) * μ < 1) :
    (1 - ((S.card - 1 : ℕ) : ℝ) * μ) * (∑ j ∈ S \ K, (c j) ^ 2) ≤
      ‖gramResidual D K (sparseSignal D S c)‖ ^ 2 := by
  let a_hat := debiasedCoeff D K (sparseSignal D S c)
  let e : ι → ℝ := fun l => c l - if l ∈ K then a_hat l else 0
  have hsig_K : sparseSignal D K a_hat = sparseSignal D S (fun l => if l ∈ K then a_hat l else 0) := by
    unfold sparseSignal
    rw [← Finset.sum_subset hKS (fun l _ hl => by simp [hl])]
    exact Finset.sum_congr rfl fun l hl => by simp [hl]
  have hres_eq : gramResidual D K (sparseSignal D S c) = sparseSignal D S e := by
    rw [gramResidual, hsig_K]; unfold sparseSignal; rw [← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun l _ => by simp [e, sub_smul]
  have hsum_le : ∑ j ∈ S \ K, (c j) ^ 2 ≤ ∑ l ∈ S, (e l) ^ 2 := by
    calc ∑ j ∈ S \ K, (c j) ^ 2
        = ∑ j ∈ S \ K, (e j) ^ 2 := Finset.sum_congr rfl fun j hj => by
            have hjK : j ∉ K := (Finset.mem_sdiff.mp hj).2; simp [e, hjK]
      _ ≤ ∑ l ∈ S, (e l) ^ 2 :=
            Finset.sum_le_sum_of_subset_of_nonneg Finset.sdiff_subset fun _ _ _ => sq_nonneg _
  rw [hres_eq]
  exact le_trans
    (mul_le_mul_of_nonneg_left hsum_le (by linarith))
    (gram_submatrix_gershgorin_bounds S e hunit hcoh).1

/-- **Missed-Support Energy Upper Sandwich:** -/
theorem gramResidual_missed_support_energy_upper [DecidableEq ι] {D : ι → E} {μ : ℝ}
    {S K : Finset ι} (hKS : K ⊆ S) (c : ι → ℝ)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ) (hμ : 0 ≤ μ)
    (hdom : ((S.card - 1 : ℕ) : ℝ) * μ < 1) :
    ‖gramResidual D K (sparseSignal D S c)‖ ^ 2 ≤
      (1 + (((S \ K).card - 1 : ℕ) : ℝ) * μ) * (∑ j ∈ S \ K, (c j) ^ 2) := by
  have hdomK : ((K.card - 1 : ℕ) : ℝ) * μ < 1 := dom_of_subset hKS hμ hdom
  have hpyth := gram_debiasing_pythagorean_optimality K (sparseSignal D S c) c hunit hcoh hdomK
  have hle_miss : ‖gramResidual D K (sparseSignal D S c)‖ ^ 2 ≤
      ‖sparseSignal D S c - sparseSignal D K c‖ ^ 2 := by
    have hnn : 0 ≤ ‖sparseSignal D K
        (fun i => c i - debiasedCoeff D K (sparseSignal D S c) i)‖ ^ 2 := sq_nonneg _
    change ‖sparseSignal D S c - sparseSignal D K (debiasedCoeff D K (sparseSignal D S c))‖ ^ 2 ≤ _
    linarith
  have hdiff : sparseSignal D S c - sparseSignal D K c = sparseSignal D (S \ K) c := by
    rw [sparseSignal_split D hKS c, add_sub_cancel_left]
  rw [hdiff] at hle_miss
  exact hle_miss.trans (gram_submatrix_gershgorin_bounds (S \ K) c hunit hcoh).2

/-- **Uniform `ℓ_∞` Bound on Debiased Projection Coefficients of the Missed Support:** -/
theorem gramResidual_missed_debias_coeff_bound [DecidableEq ι] {D : ι → E} {μ M : ℝ}
    {S K : Finset ι} (c : ι → ℝ) (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ)
    (hdomK : ((K.card - 1 : ℕ) : ℝ) * μ < 1) (hc : ∀ l ∈ S \ K, |c l| ≤ M)
    {i : ι} (hi : i ∈ K) :
    (1 - ((K.card - 1 : ℕ) : ℝ) * μ) *
        |debiasedCoeff D K (sparseSignal D (S \ K) c) i| ≤
      ((S \ K).card : ℝ) * μ * M := by
  let y_miss := sparseSignal D (S \ K) c
  let b := debiasedCoeff D K y_miss
  have hK_ne : K.Nonempty := ⟨i, hi⟩
  obtain ⟨i₀, hi₀, hmax⟩ := Finset.exists_max_image K (fun l => |b l|) hK_ne
  have hnorm_eq := gram_debiasing_normal_equations K y_miss hunit hcoh hdomK i₀ hi₀
  have hcorr_eq : inner ℝ (D i₀) (sparseSignal D K b) = inner ℝ (D i₀) y_miss := by
    rw [inner_sub_right] at hnorm_eq; linarith
  rw [encoder_true_preact_eq K b hi₀ (hunit i₀)] at hcorr_eq
  have hbi₀_eq : b i₀ = inner ℝ (D i₀) y_miss -
      ∑ l ∈ K.erase i₀, b l * inner ℝ (D i₀) (D l) := by linarith
  have hi₀_not_miss : i₀ ∉ S \ K := fun h => (Finset.mem_sdiff.mp h).2 hi₀
  have hmiss_bd : |inner ℝ (D i₀) y_miss| ≤ ((S \ K).card : ℝ) * μ * M :=
    encoder_false_preact_abs_upper hcoh hc hi₀_not_miss
  have hoff_bd : |∑ l ∈ K.erase i₀, b l * inner ℝ (D i₀) (D l)| ≤
      ((K.card - 1 : ℕ) : ℝ) * μ * |b i₀| := by
    have h := le_trans (Finset.abs_sum_le_sum_abs _ _)
      (sum_abs_cross_le (T := K.erase i₀) (i := i₀) hcoh
        (fun l hl => hmax l (Finset.mem_erase.mp hl).2)
        (fun l hl => (Finset.mem_erase.mp hl).1.symm))
    rwa [Finset.card_erase_of_mem hi₀] at h
  have htri : |b i₀| ≤ |inner ℝ (D i₀) y_miss| +
      |∑ l ∈ K.erase i₀, b l * inner ℝ (D i₀) (D l)| := by
    rw [hbi₀_eq]; exact abs_sub _ _
  have hbd_max : (1 - ((K.card - 1 : ℕ) : ℝ) * μ) * |b i₀| ≤ ((S \ K).card : ℝ) * μ * M := by
    nlinarith
  exact le_trans (mul_le_mul_of_nonneg_left (hmax i hi) (by linarith)) hbd_max

/-- **Dynamic-Range Contraction Lemma:** projecting the missed signal onto `K` never amplifies
its `ℓ_∞` scale. -/
theorem gramResidual_missed_debias_abs_le_max [DecidableEq ι] {D : ι → E} {μ M : ℝ}
    {S K : Finset ι} (hKS : K ⊆ S) (c : ι → ℝ)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ) (hμ : 0 ≤ μ)
    (hdomS : ((S.card - 1 : ℕ) : ℝ) * μ < 1)
    (hM : 0 ≤ M) (hc : ∀ l ∈ S \ K, |c l| ≤ M) {i : ι} (hi : i ∈ K) :
    |debiasedCoeff D K (sparseSignal D (S \ K) c) i| ≤ M := by
  have hdomK : ((K.card - 1 : ℕ) : ℝ) * μ < 1 := dom_of_subset hKS hμ hdomS
  have hbd := gramResidual_missed_debias_coeff_bound c hunit hcoh hdomK hc hi
  have hK_pos : 1 ≤ K.card := Finset.card_pos.mpr ⟨i, hi⟩
  have hcard_split : (S \ K).card + (K.card - 1) = S.card - 1 := by
    have hsdiff : (S \ K).card = S.card - K.card := by
      rw [Finset.card_sdiff, Finset.inter_eq_left.mpr hKS]
    have hKle : K.card ≤ S.card := Finset.card_le_card hKS
    omega
  have hcard_real : ((S \ K).card : ℝ) + ((K.card - 1 : ℕ) : ℝ) = ((S.card - 1 : ℕ) : ℝ) := by
    exact_mod_cast hcard_split
  have hcoeff_le : ((S \ K).card : ℝ) * μ ≤ 1 - ((K.card - 1 : ℕ) : ℝ) * μ := by nlinarith
  have hmul_le : (1 - ((K.card - 1 : ℕ) : ℝ) * μ) *
      |debiasedCoeff D K (sparseSignal D (S \ K) c) i| ≤
      (1 - ((K.card - 1 : ℕ) : ℝ) * μ) * M :=
    le_trans hbd (by rw [mul_assoc]; nlinarith)
  exact le_of_mul_le_mul_left hmul_le (by linarith)

/-- **Lower Bound on Maximal Missed-Atom Residual Correlation:** -/
theorem omp_residual_max_corr_lower [DecidableEq ι] {D : ι → E} {μ : ℝ} {S K : Finset ι}
    (hKS : K ⊆ S) (c : ι → ℝ) (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ) (hμ : 0 ≤ μ)
    (hdomS : ((S.card - 1 : ℕ) : ℝ) * μ < 1)
    {i_star : ι} (hi_star : i_star ∈ S \ K) (hmax : ∀ i ∈ S \ K, |c i| ≤ |c i_star|) :
    (1 - ((S.card - 1 : ℕ) : ℝ) * μ) * |c i_star| ≤
      |inner ℝ (D i_star) (gramResidual D K (sparseSignal D S c))| := by
  have hiS : i_star ∈ S := (Finset.mem_sdiff.mp hi_star).1
  have hi_not_K : i_star ∉ K := (Finset.mem_sdiff.mp hi_star).2
  have hdomK : ((K.card - 1 : ℕ) : ℝ) * μ < 1 := dom_of_subset hKS hμ hdomS
  let b := debiasedCoeff D K (sparseSignal D (S \ K) c)
  let e : ι → ℝ := fun l => if l ∈ K then -b l else c l
  have hrK_eq : gramResidual D K (sparseSignal D S c) = sparseSignal D S e := by
    rw [gramResidual_eq_missed_support hKS c hunit hcoh hdomK, gramResidual, sparseSignal_split D hKS e]
    have hK_part : sparseSignal D K e = -sparseSignal D K b := by
      unfold sparseSignal; rw [← Finset.sum_neg_distrib]
      exact Finset.sum_congr rfl fun l hl => by simp [e, hl]
    have hSK_part : sparseSignal D (S \ K) e = sparseSignal D (S \ K) c := by
      unfold sparseSignal
      exact Finset.sum_congr rfl fun l hl => by
        have hlK : l ∉ K := (Finset.mem_sdiff.mp hl).2; simp [e, hlK]
    rw [hK_part, hSK_part]; abel
  have he_bd : ∀ l ∈ S, |e l| ≤ |c i_star| := fun l hl => by
    by_cases hlK : l ∈ K
    · simp only [e, hlK, ↓reduceIte, abs_neg]
      exact gramResidual_missed_debias_abs_le_max hKS c hunit hcoh hμ hdomS (abs_nonneg _) hmax hlK
    · simp only [e, hlK, ↓reduceIte]; exact hmax l (Finset.mem_sdiff.mpr ⟨hl, hlK⟩)
  rw [hrK_eq, encoder_true_preact_eq S e hiS (hunit i_star)]
  have hei : e i_star = c i_star := by simp [e, hi_not_K]
  rw [hei]
  have hoff_bd : |∑ l ∈ S.erase i_star, e l * inner ℝ (D i_star) (D l)| ≤
      ((S.card - 1 : ℕ) : ℝ) * μ * |c i_star| := by
    have h := le_trans (Finset.abs_sum_le_sum_abs _ _)
      (sum_abs_cross_le (T := S.erase i_star) (i := i_star) hcoh
        (fun l hl => he_bd l (Finset.mem_erase.mp hl).2)
        (fun l hl => (Finset.mem_erase.mp hl).1.symm))
    rwa [Finset.card_erase_of_mem hiS] at h
  have hrev : |c i_star| - |∑ l ∈ S.erase i_star, e l * inner ℝ (D i_star) (D l)| ≤
      |c i_star + ∑ l ∈ S.erase i_star, e l * inner ℝ (D i_star) (D l)| := by
    have hsub := abs_sub_abs_le_abs_sub (c i_star)
      (-(∑ l ∈ S.erase i_star, e l * inner ℝ (D i_star) (D l)))
    rw [abs_neg, sub_neg_eq_add] at hsub; exact hsub
  linarith

/-- **Dynamic-Range-Free Residual Correlation Gap (Pointwise Maximizer Form):** -/
theorem omp_residual_correlation_gap_at_max [DecidableEq ι] {D : ι → E} {μ : ℝ} {S K : Finset ι}
    (hKS : K ⊆ S) (c : ι → ℝ) (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ) (hμ : 0 ≤ μ)
    (hbound : (2 * (S.card : ℝ) - 1) * μ < 1)
    {i_star : ι} (hi_star : i_star ∈ S \ K) (hmax : ∀ i ∈ S \ K, |c i| ≤ |c i_star|)
    {j : ι} (hj : j ∉ S \ K) :
    |inner ℝ (D j) (gramResidual D K (sparseSignal D S c))| +
        (1 - (2 * (S.card : ℝ) - 1) * μ) * |c i_star| ≤
      |inner ℝ (D i_star) (gramResidual D K (sparseSignal D S c))| := by
  have hiS : i_star ∈ S := (Finset.mem_sdiff.mp hi_star).1
  have hS_pos : 1 ≤ S.card := Finset.card_pos.mpr ⟨i_star, hiS⟩
  have hS_sub : ((S.card - 1 : ℕ) : ℝ) = (S.card : ℝ) - 1 := by
    rw [Nat.cast_sub hS_pos, Nat.cast_one]
  have hdomS : ((S.card - 1 : ℕ) : ℝ) * μ < 1 := by
    have hS_ge1 : (1 : ℝ) ≤ (S.card : ℝ) := Nat.one_le_cast.mpr hS_pos
    rw [hS_sub]; nlinarith
  have hdomK : ((K.card - 1 : ℕ) : ℝ) * μ < 1 := dom_of_subset hKS hμ hdomS
  have htrue_lower := omp_residual_max_corr_lower hKS c hunit hcoh hμ hdomS hi_star hmax
  let b := debiasedCoeff D K (sparseSignal D (S \ K) c)
  let e : ι → ℝ := fun l => if l ∈ K then -b l else c l
  have hrK_eq : gramResidual D K (sparseSignal D S c) = sparseSignal D S e := by
    rw [gramResidual_eq_missed_support hKS c hunit hcoh hdomK, gramResidual, sparseSignal_split D hKS e]
    have hK_part : sparseSignal D K e = -sparseSignal D K b := by
      unfold sparseSignal; rw [← Finset.sum_neg_distrib]
      exact Finset.sum_congr rfl fun l hl => by simp [e, hl]
    have hSK_part : sparseSignal D (S \ K) e = sparseSignal D (S \ K) c := by
      unfold sparseSignal
      exact Finset.sum_congr rfl fun l hl => by
        have hlK : l ∉ K := (Finset.mem_sdiff.mp hl).2; simp [e, hlK]
    rw [hK_part, hSK_part]; abel
  have he_bd : ∀ l ∈ S, |e l| ≤ |c i_star| := fun l hl => by
    by_cases hlK : l ∈ K
    · simp only [e, hlK, ↓reduceIte, abs_neg]
      exact gramResidual_missed_debias_abs_le_max hKS c hunit hcoh hμ hdomS (abs_nonneg _) hmax hlK
    · simp only [e, hlK, ↓reduceIte]; exact hmax l (Finset.mem_sdiff.mpr ⟨hl, hlK⟩)
  have hfalse_upper :
      |inner ℝ (D j) (gramResidual D K (sparseSignal D S c))| ≤
        (S.card : ℝ) * μ * |c i_star| := by
    by_cases hjK : j ∈ K
    · rw [gramResidual_orthogonal K (sparseSignal D S c) hunit hcoh hdomK hjK, abs_zero]
      exact mul_nonneg (mul_nonneg (Nat.cast_nonneg _) hμ) (abs_nonneg _)
    · have hjS : j ∉ S := fun hjS => hj (Finset.mem_sdiff.mpr ⟨hjS, hjK⟩)
      rw [hrK_eq]; exact encoder_false_preact_abs_upper hcoh he_bd hjS
  rw [hS_sub] at htrue_lower; linarith

/-- **Dynamic-Range-Free Residual Correlation Gap (Existential Form):** -/
theorem omp_residual_correlation_gap [Fintype ι] [DecidableEq ι] {D : ι → E} {μ : ℝ}
    {S K : Finset ι} (hKS : K ⊂ S) (c : ι → ℝ)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ) (hμ : 0 ≤ μ)
    (hbound : (2 * (S.card : ℝ) - 1) * μ < 1) :
    let hSK : (S \ K).Nonempty := Finset.sdiff_nonempty.mpr hKS.2
    let rK := gramResidual D K (sparseSignal D S c)
    ∃ i_star ∈ S \ K,
      |c i_star| = (S \ K).sup' hSK (fun i => |c i|) ∧
      ∀ j : ι, j ∉ S \ K →
        |inner ℝ (D j) rK| + (1 - (2 * (S.card : ℝ) - 1) * μ) * |c i_star| ≤
          |inner ℝ (D i_star) rK| := by
  intro hSK rK
  obtain ⟨i_star, hi_star, hsup⟩ := Finset.exists_mem_eq_sup' hSK (fun i => |c i|)
  refine ⟨i_star, hi_star, hsup.symm, fun j hj => ?_⟩
  have hmax : ∀ i ∈ S \ K, |c i| ≤ |c i_star| := fun i hi => by
    rw [← hsup]; exact Finset.le_sup' (fun l => |c l|) hi
  exact omp_residual_correlation_gap_at_max hKS.subset c hunit hcoh hμ hbound hi_star hmax hj

theorem ompStep_mem_sdiff_of_ssubset [Fintype ι] [DecidableEq ι] {D : ι → E} {μ : ℝ}
    {S K : Finset ι} (hKS : K ⊂ S) (c : ι → ℝ) (sel : E → ι)
    (hsel : IsValidOMPSelector D sel)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ) (hμ : 0 ≤ μ)
    (hbound : (2 * (S.card : ℝ) - 1) * μ < 1) (hc_nz : ∀ i ∈ S, c i ≠ 0) :
    sel (gramResidual D K (sparseSignal D S c)) ∈ S \ K := by
  obtain ⟨i_star, hi_star, _, hgap⟩ := omp_residual_correlation_gap hKS c hunit hcoh hμ hbound
  by_contra hnot
  have hle := hgap (sel (gramResidual D K (sparseSignal D S c))) hnot
  have hsel_ge := hsel (gramResidual D K (sparseSignal D S c)) i_star
  have hci_pos : 0 < |c i_star| := abs_pos.mpr (hc_nz i_star (Finset.mem_sdiff.mp hi_star).1)
  have hmargin_pos : 0 < (1 - (2 * (S.card : ℝ) - 1) * μ) * |c i_star| :=
    mul_pos (by linarith) hci_pos
  linarith

private theorem ompSupport_invariant [Fintype ι] [DecidableEq ι] {D : ι → E} {μ : ℝ}
    (S : Finset ι) (c : ι → ℝ) (sel : E → ι)
    (hsel : IsValidOMPSelector D sel)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ) (hμ : 0 ≤ μ)
    (hbound : (2 * (S.card : ℝ) - 1) * μ < 1) (hc_nz : ∀ i ∈ S, c i ≠ 0) :
    ∀ t : ℕ, t ≤ S.card →
      ompSupport D sel (sparseSignal D S c) t ⊆ S ∧
      (ompSupport D sel (sparseSignal D S c) t).card = t := by
  intro t
  induction t with
  | zero => intro _; simp [ompSupport]
  | succ t ih =>
    intro ht
    obtain ⟨hsub, hcard⟩ := ih (Nat.le_of_succ_le ht)
    have hssub : ompSupport D sel (sparseSignal D S c) t ⊂ S :=
      Finset.ssubset_iff_subset_ne.mpr ⟨hsub, fun hEq => by
        have hce := congrArg Finset.card hEq; omega⟩
    have hmem := ompStep_mem_sdiff_of_ssubset hssub c sel hsel hunit hcoh hμ hbound hc_nz
    have hmemS : sel (gramResidual D (ompSupport D sel (sparseSignal D S c) t)
        (sparseSignal D S c)) ∈ S := (Finset.mem_sdiff.mp hmem).1
    have hnotK : sel (gramResidual D (ompSupport D sel (sparseSignal D S c) t)
        (sparseSignal D S c)) ∉ ompSupport D sel (sparseSignal D S c) t :=
      (Finset.mem_sdiff.mp hmem).2
    have hstep : ompSupport D sel (sparseSignal D S c) (t + 1) =
        insert (sel (gramResidual D (ompSupport D sel (sparseSignal D S c) t)
          (sparseSignal D S c))) (ompSupport D sel (sparseSignal D S c) t) := by
      simp [ompSupport, ompStep, Function.iterate_succ_apply']
    rw [hstep]
    exact ⟨Finset.insert_subset hmemS hsub, by rw [Finset.card_insert_of_notMem hnotK, hcard]⟩

theorem ompSupport_subset_of_le [Fintype ι] [DecidableEq ι] {D : ι → E} {μ : ℝ}
    (S : Finset ι) (c : ι → ℝ) (sel : E → ι) (hsel : IsValidOMPSelector D sel)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ) (hμ : 0 ≤ μ)
    (hbound : (2 * (S.card : ℝ) - 1) * μ < 1) (hc_nz : ∀ i ∈ S, c i ≠ 0)
    {t : ℕ} (ht : t ≤ S.card) :
    ompSupport D sel (sparseSignal D S c) t ⊆ S :=
  (ompSupport_invariant S c sel hsel hunit hcoh hμ hbound hc_nz t ht).1

theorem ompSupport_card_eq_of_le [Fintype ι] [DecidableEq ι] {D : ι → E} {μ : ℝ}
    (S : Finset ι) (c : ι → ℝ) (sel : E → ι) (hsel : IsValidOMPSelector D sel)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ) (hμ : 0 ≤ μ)
    (hbound : (2 * (S.card : ℝ) - 1) * μ < 1) (hc_nz : ∀ i ∈ S, c i ≠ 0)
    {t : ℕ} (ht : t ≤ S.card) :
    (ompSupport D sel (sparseSignal D S c) t).card = t :=
  (ompSupport_invariant S c sel hsel hunit hcoh hμ hbound hc_nz t ht).2

/-- **Dynamic-Range-Free `|S|`-Step Signed OMP Exact Support Recovery:**
Under `(2 |S| - 1) μ < 1` (with zero dependence on sign pattern or `c_max / c_min`), any valid
greedy signed-OMP selector recovers `S` in exactly `|S|` steps. -/
theorem omp_exact_support_recovery [Fintype ι] [DecidableEq ι] {D : ι → E} {μ : ℝ}
    (S : Finset ι) (c : ι → ℝ) (sel : E → ι) (hsel : IsValidOMPSelector D sel)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ) (hμ : 0 ≤ μ)
    (hbound : (2 * (S.card : ℝ) - 1) * μ < 1) (hc_nz : ∀ i ∈ S, c i ≠ 0) :
    ompSupport D sel (sparseSignal D S c) S.card = S :=
  Finset.eq_of_subset_of_card_le
    (ompSupport_subset_of_le S c sel hsel hunit hcoh hμ hbound hc_nz le_rfl)
    (by rw [ompSupport_card_eq_of_le S c sel hsel hunit hcoh hμ hbound hc_nz le_rfl])

private theorem dom_S_of_two_S_bound {S : Finset ι} {μ : ℝ} (hμ : 0 ≤ μ)
    (hbound : (2 * (S.card : ℝ) - 1) * μ < 1) :
    ((S.card - 1 : ℕ) : ℝ) * μ < 1 := by
  by_cases h0 : S.card = 0
  · simp [h0]
  · have hpos : 1 ≤ S.card := Nat.pos_of_ne_zero h0
    have hge1 : (1 : ℝ) ≤ (S.card : ℝ) := Nat.one_le_cast.mpr hpos
    rw [Nat.cast_sub hpos, Nat.cast_one]; nlinarith

theorem omp_exact_coeff_recovery_on [Fintype ι] [DecidableEq ι] {D : ι → E} {μ : ℝ}
    (S : Finset ι) (c : ι → ℝ) (sel : E → ι) (hsel : IsValidOMPSelector D sel)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ) (hμ : 0 ≤ μ)
    (hbound : (2 * (S.card : ℝ) - 1) * μ < 1) (hc_nz : ∀ i ∈ S, c i ≠ 0)
    {i : ι} (hi : i ∈ S) :
    debiasedCoeff D (ompSupport D sel (sparseSignal D S c) S.card)
      (sparseSignal D S c) i = c i := by
  rw [omp_exact_support_recovery S c sel hsel hunit hcoh hμ hbound hc_nz]
  exact (gram_debiasing_exact_recovery S c hunit hcoh (dom_S_of_two_S_bound hμ hbound)).1 i hi

theorem omp_exact_coeff_recovery_off [Fintype ι] [DecidableEq ι] {D : ι → E} {μ : ℝ}
    (S : Finset ι) (c : ι → ℝ) (sel : E → ι) (hsel : IsValidOMPSelector D sel)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ) (hμ : 0 ≤ μ)
    (hbound : (2 * (S.card : ℝ) - 1) * μ < 1) (hc_nz : ∀ i ∈ S, c i ≠ 0)
    {i : ι} (hi : i ∉ S) :
    debiasedCoeff D (ompSupport D sel (sparseSignal D S c) S.card)
      (sparseSignal D S c) i = 0 := by
  rw [omp_exact_support_recovery S c sel hsel hunit hcoh hμ hbound hc_nz]
  exact (gram_debiasing_exact_recovery S c hunit hcoh (dom_S_of_two_S_bound hμ hbound)).2.1 i hi

/-- **Exact Full Coefficient Vector Recovery after `|S|` Steps of Signed OMP:** -/
theorem omp_exact_full_coeff_recovery [Fintype ι] [DecidableEq ι] {D : ι → E} {μ : ℝ}
    (S : Finset ι) (c : ι → ℝ) (sel : E → ι) (hsel : IsValidOMPSelector D sel)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ) (hμ : 0 ≤ μ)
    (hbound : (2 * (S.card : ℝ) - 1) * μ < 1)
    (hc_nz : ∀ i ∈ S, c i ≠ 0) (hc_off : ∀ i ∉ S, c i = 0) :
    debiasedCoeff D (ompSupport D sel (sparseSignal D S c) S.card)
      (sparseSignal D S c) = c := by
  funext i
  by_cases hi : i ∈ S
  · exact omp_exact_coeff_recovery_on S c sel hsel hunit hcoh hμ hbound hc_nz hi
  · rw [omp_exact_coeff_recovery_off S c sel hsel hunit hcoh hμ hbound hc_nz hi, hc_off i hi]

theorem omp_exact_residual_zero [Fintype ι] [DecidableEq ι] {D : ι → E} {μ : ℝ}
    (S : Finset ι) (c : ι → ℝ) (sel : E → ι) (hsel : IsValidOMPSelector D sel)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ) (hμ : 0 ≤ μ)
    (hbound : (2 * (S.card : ℝ) - 1) * μ < 1) (hc_nz : ∀ i ∈ S, c i ≠ 0) :
    gramResidual D (ompSupport D sel (sparseSignal D S c) S.card)
      (sparseSignal D S c) = 0 := by
  rw [omp_exact_support_recovery S c sel hsel hunit hcoh hμ hbound hc_nz]
  exact gramResidual_eq_zero_of_subset Finset.Subset.rfl c hunit hcoh
    (dom_S_of_two_S_bound hμ hbound)

/-- **Exact Early-Stopping Certificate (`t < |S|`):** -/
theorem omp_residual_ne_zero_before_support [Fintype ι] [DecidableEq ι] {D : ι → E} {μ : ℝ}
    (S : Finset ι) (c : ι → ℝ) (sel : E → ι) (hsel : IsValidOMPSelector D sel)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ) (hμ : 0 ≤ μ)
    (hbound : (2 * (S.card : ℝ) - 1) * μ < 1) (hc_nz : ∀ i ∈ S, c i ≠ 0)
    {t : ℕ} (ht : t < S.card) :
    gramResidual D (ompSupport D sel (sparseSignal D S c) t) (sparseSignal D S c) ≠ 0 := by
  intro hzero
  have hsub := ompSupport_subset_of_le S c sel hsel hunit hcoh hμ hbound hc_nz ht.le
  have hcard := ompSupport_card_eq_of_le S c sel hsel hunit hcoh hμ hbound hc_nz ht.le
  have hunion : S ∪ ompSupport D sel (sparseSignal D S c) t = S := Finset.union_eq_left.mpr hsub
  have hdom : (((S ∪ ompSupport D sel (sparseSignal D S c) t).card - 1 : ℕ) : ℝ) * μ < 1 := by
    rw [hunion]; exact dom_S_of_two_S_bound hμ hbound
  have hSsub := (gramResidual_zero_iff_support_subset S
    (ompSupport D sel (sparseSignal D S c) t) c hunit hcoh hμ hdom hc_nz).mp hzero
  have hle := Finset.card_le_card hSsub; omega

/-- **Strict Per-Step Residual Energy Decrease (`t < |S|`):** -/
theorem omp_step_strict_energy_decrease [Fintype ι] [DecidableEq ι] {D : ι → E} {μ : ℝ}
    (S : Finset ι) (c : ι → ℝ) (sel : E → ι) (hsel : IsValidOMPSelector D sel)
    (hunit : IsUnitDict D) (hcoh : MutualCoherence D μ) (hμ : 0 ≤ μ)
    (hbound : (2 * (S.card : ℝ) - 1) * μ < 1) (hc_nz : ∀ i ∈ S, c i ≠ 0)
    {t : ℕ} (ht : t < S.card) :
    ‖gramResidual D (ompSupport D sel (sparseSignal D S c) (t + 1)) (sparseSignal D S c)‖ ^ 2 <
      ‖gramResidual D (ompSupport D sel (sparseSignal D S c) t) (sparseSignal D S c)‖ ^ 2 := by
  let y := sparseSignal D S c
  let K := ompSupport D sel y t
  have hsub : K ⊆ S := ompSupport_subset_of_le S c sel hsel hunit hcoh hμ hbound hc_nz ht.le
  have hcard : K.card = t := ompSupport_card_eq_of_le S c sel hsel hunit hcoh hμ hbound hc_nz ht.le
  have hssub : K ⊂ S := Finset.ssubset_iff_subset_ne.mpr ⟨hsub, fun hEq => by
    have hce := congrArg Finset.card hEq; omega⟩
  have hmem := ompStep_mem_sdiff_of_ssubset hssub c sel hsel hunit hcoh hμ hbound hc_nz
  let i_next := sel (gramResidual D K y)
  have hi_not_K : i_next ∉ K := (Finset.mem_sdiff.mp hmem).2
  have hsub_next : insert i_next K ⊆ S := Finset.insert_subset (Finset.mem_sdiff.mp hmem).1 hsub
  have hdom_next : (((insert i_next K).card - 1 : ℕ) : ℝ) * μ < 1 :=
    dom_of_subset hsub_next hμ (dom_S_of_two_S_bound hμ hbound)
  have hdrop := gramResidual_insert_norm_sq_drop K y hi_not_K hunit hcoh hdom_next
  have hSK : (S \ K).Nonempty := Finset.sdiff_nonempty.mpr hssub.2
  obtain ⟨i_star, hi_star, hsup⟩ := Finset.exists_mem_eq_sup' hSK (fun i => |c i|)
  have hmax : ∀ i ∈ S \ K, |c i| ≤ |c i_star| := fun i hi => by
    rw [← hsup]; exact Finset.le_sup' (fun l => |c l|) hi
  have hdomS : ((S.card - 1 : ℕ) : ℝ) * μ < 1 := dom_S_of_two_S_bound hμ hbound
  have hlow := omp_residual_max_corr_lower hsub c hunit hcoh hμ hdomS hi_star hmax
  have hsel_ge := hsel (gramResidual D K y) i_star
  have hci_pos : 0 < |c i_star| := abs_pos.mpr (hc_nz i_star (Finset.mem_sdiff.mp hi_star).1)
  have hcorr_pos : 0 < |inner ℝ (D i_next) (gramResidual D K y)| :=
    lt_of_lt_of_le (mul_pos (by linarith) hci_pos) (hlow.trans hsel_ge)
  have hsq_pos : 0 < (inner ℝ (D i_next) (gramResidual D K y)) ^ 2 := by
    rw [← sq_abs]; exact sq_pos_of_pos hcorr_pos
  have hstep : ompSupport D sel y (t + 1) = insert i_next K := by
    simp [ompSupport, ompStep, K, i_next, Function.iterate_succ_apply']
  rw [hstep]; linarith

/-- **Explicit Separation from One-Shot JumpReLU Thresholding:**
Whenever `(2 |S| - 1) μ (c_max / c_min) ≥ 1`, no single-shot JumpReLU threshold window exists
even when `(2 |S| - 1) μ < 1` (where signed OMP still recovers `S` and `c` with zero error). -/
theorem jumprelu_window_empty_above_dynamic_range {S : Finset ι} (hS : S.Nonempty)
    {μ c_min c_max : ℝ} (hc_min_pos : 0 < c_min)
    (hdyn : 1 ≤ (2 * (S.card : ℝ) - 1) * μ * (c_max / c_min)) :
    ¬ ∃ τ : ℝ, (S.card : ℝ) * μ * c_max < τ ∧
        τ < c_min - ((S.card - 1 : ℕ) : ℝ) * μ * c_max := by
  rw [jumprelu_dynamic_range_window_iff hS μ c_min c_max hc_min_pos]; linarith

end DynamicRangeFreeSignedOMP

/-! ## Part IV — Bilinear MLP Symmetric Operator/Matrix Identifiability, `O(k)` Ambiguity & Odd-Part Breaking -/

section BilinearCircuitIdentifiability

section BilinearOperatorForm

variable {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Symmetric bilinear interaction operator `H_v : E →ₗ[ℝ] E` associated to readout direction `v`:
`H_v(x) = (1/2) ∑_{j ∈ s} ⟨v, d_j⟩ (⟨w_j, x⟩ u_j + ⟨u_j, x⟩ w_j)`. -/
noncomputable def bilinearOp (s : Finset J) (w u d : J → E) (v : E) : E →ₗ[ℝ] E :=
  ∑ j ∈ s, (inner ℝ v (d j) / 2) •
    ((innerSL ℝ (w j)).toLinearMap.smulRight (u j) +
      (innerSL ℝ (u j)).toLinearMap.smulRight (w j))

theorem bilinearOp_apply (s : Finset J) (w u d : J → E) (v x : E) :
    bilinearOp s w u d v x =
      ∑ j ∈ s, (inner ℝ v (d j) / 2) •
        (inner ℝ (w j) x • u j + inner ℝ (u j) x • w j) := by
  simp [bilinearOp, LinearMap.sum_apply, LinearMap.smul_apply, LinearMap.add_apply,
    LinearMap.smulRight_apply]

/-- **Exact Symmetry of the Bilinear Interaction Operator (`H_vᵀ = H_v`):** -/
theorem bilinearOp_isSymmetric (s : Finset J) (w u d : J → E) (v : E) :
    (bilinearOp s w u d v).IsSymmetric := fun x y => by
  rw [bilinearOp_apply, bilinearOp_apply, sum_inner, inner_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_left, real_inner_smul_right, inner_add_left, inner_add_right,
    real_inner_smul_left, real_inner_smul_left, real_inner_smul_right, real_inner_smul_right,
    real_inner_comm (u j) x, real_inner_comm (w j) x]; ring

theorem inner_symBilinearTensor_eq_bilinearOp (s : Finset J) (w u d : J → E) (v x y : E) :
    inner ℝ v (symBilinearTensor s w u d x y) = inner ℝ x (bilinearOp s w u d v y) := by
  unfold symBilinearTensor
  rw [bilinearOp_apply, inner_sum, inner_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_right, real_inner_smul_right, inner_add_right,
    real_inner_smul_right, real_inner_smul_right,
    real_inner_comm x (u j), real_inner_comm x (w j)]; ring

theorem inner_bilinearMLP_eq_bilinearOp (s : Finset J) (w u d : J → E) (v x : E) :
    inner ℝ v (bilinearMLP s w u d x) = inner ℝ x (bilinearOp s w u d v x) := by
  rw [← symBilinearTensor_diag, inner_symBilinearTensor_eq_bilinearOp]

/-- **Antipodal Unit-Sum GLU Readout = Exact Bilinear Quadratic Form:** -/
theorem inner_glu_even_eq_bilinearOp (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → E) (v x : E) :
    inner ℝ v (gluMLP s (gatedAct ψ) w u d x + gluMLP s (gatedAct ψ) w u d (-x)) =
      inner ℝ x (bilinearOp s w u d v x) := by
  rw [glu_even_eq_bilinear s hψ, inner_bilinearMLP_eq_bilinearOp]

/-- **Pre-Norm Residual Block Antipodal Readout = Exact Scaled Bilinear Quadratic Form:** -/
theorem inner_prenorm_antipodal_eq_bilinearOp {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps)
    (C Γ : E →ₗ[ℝ] E) (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → E) (v x : E) :
    inner ℝ v (prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d x +
        prenormGLUResidual D eps C Γ s (gatedAct ψ) w u d (-x)) =
      (eps + ‖C x‖ ^ 2 / D)⁻¹ * inner ℝ (Γ (C x)) (bilinearOp s w u d v (Γ (C x))) := by
  rw [prenorm_glu_residual_antipodal_collapse hD heps C Γ s hψ,
    real_inner_smul_right, inner_bilinearMLP_eq_bilinearOp]

/-- **Polarization Uniqueness of Symmetric Operators:** -/
theorem symmetric_operator_unique_of_quadratic_eq {H₁ H₂ : E →ₗ[ℝ] E}
    (h₁ : H₁.IsSymmetric) (h₂ : H₂.IsSymmetric)
    (hquad : ∀ x : E, inner ℝ x (H₁ x) = inner ℝ x (H₂ x)) :
    H₁ = H₂ := by
  ext y
  have hbilin : ∀ x : E, inner ℝ x (H₁ y) = inner ℝ x (H₂ y) := fun x => by
    have hexp : ∀ (H : E →ₗ[ℝ] E), H.IsSymmetric →
        inner ℝ (x + y) (H (x + y)) = inner ℝ x (H x) + 2 * inner ℝ x (H y) + inner ℝ y (H y) :=
      fun H hH => by
        rw [map_add, inner_add_left, inner_add_right, inner_add_right,
          show inner ℝ y (H x) = inner ℝ x (H y) by rw [real_inner_comm (H x) y, hH x y]]; ring
    have hxy := hquad (x + y)
    rw [hexp H₁ h₁, hexp H₂ h₂, hquad x, hquad y] at hxy; linarith
  exact sub_eq_zero.mp ((inner_self_eq_zero (𝕜 := ℝ)).mp
    (by rw [inner_sub_right, hbilin (H₁ y - H₂ y), sub_self]))

/-- **Pre-RMSNorm Antipodal Probing Uniquely Recovers the Symmetric Bilinear Operator:** -/
theorem prenorm_antipodal_identifies_bilinearOp {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    {J₁ J₂ : Type*} (s₁ : Finset J₁) (s₂ : Finset J₂)
    {ψ₁ ψ₂ : ℝ → ℝ} (hψ₁ : UnitSumGate ψ₁) (hψ₂ : UnitSumGate ψ₂)
    (w₁ u₁ d₁ : J₁ → E) (w₂ u₂ d₂ : J₂ → E) (v : E)
    (hobs : ∀ x : E,
      inner ℝ v (prenormGLUResidual D eps LinearMap.id LinearMap.id s₁ (gatedAct ψ₁) w₁ u₁ d₁ x +
          prenormGLUResidual D eps LinearMap.id LinearMap.id s₁ (gatedAct ψ₁) w₁ u₁ d₁ (-x)) =
      inner ℝ v (prenormGLUResidual D eps LinearMap.id LinearMap.id s₂ (gatedAct ψ₂) w₂ u₂ d₂ x +
          prenormGLUResidual D eps LinearMap.id LinearMap.id s₂ (gatedAct ψ₂) w₂ u₂ d₂ (-x))) :
    bilinearOp s₁ w₁ u₁ d₁ v = bilinearOp s₂ w₂ u₂ d₂ v := by
  refine symmetric_operator_unique_of_quadratic_eq
    (bilinearOp_isSymmetric s₁ w₁ u₁ d₁ v) (bilinearOp_isSymmetric s₂ w₂ u₂ d₂ v) fun x => ?_
  have h := hobs x
  rw [inner_prenorm_antipodal_eq_bilinearOp hD heps.le LinearMap.id LinearMap.id s₁ hψ₁,
    inner_prenorm_antipodal_eq_bilinearOp hD heps.le LinearMap.id LinearMap.id s₂ hψ₂] at h
  simp only [LinearMap.id_apply] at h
  exact mul_left_cancel₀ (inv_ne_zero (by positivity : (0 : ℝ) < eps + ‖x‖ ^ 2 / D).ne') h

end BilinearOperatorForm

section BilinearMatrixForm

/-- Explicit coordinate symmetric bilinear interaction matrix `H_v ∈ ℝ^{n × n}`:
`(H_v)_{ab} = (1/2) ∑_i (vᵀ W_d)_i ((W_g)_{ia} (W_u)_{ib} + (W_u)_{ia} (W_g)_{ib})`. -/
noncomputable def bilinearMatrix {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ) : Matrix (Fin n) (Fin n) ℝ :=
  Matrix.of fun a b =>
    (1 / 2 : ℝ) * ∑ i : Fin m,
      (∑ r : Fin p, v r * Wd r i) * (Wg i a * Wu i b + Wu i a * Wg i b)

theorem bilinearMatrix_isSymm {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ) :
    (bilinearMatrix Wg Wu Wd v).IsSymm := by
  ext a b
  simp only [Matrix.transpose_apply, bilinearMatrix, Matrix.of_apply]
  exact congrArg _ (Finset.sum_congr rfl fun _ _ => by ring)

theorem dotProduct_bilinearMLPMatrix_eq_bilinearMatrix {m n p : ℕ}
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (v : Fin p → ℝ) (x : Fin n → ℝ) :
    dotProduct v (bilinearMLPMatrix Wg Wu Wd x) =
      dotProduct x ((bilinearMatrix Wg Wu Wd v).mulVec x) := by
  simp only [bilinearMLPMatrix, bilinearMatrix, dotProduct, Matrix.mulVec, Pi.mul_apply, Matrix.of_apply]
  have hlhs :
      ∑ r : Fin p, v r * ∑ i : Fin m, Wd r i *
          ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)) =
        ∑ i : Fin m, (∑ r : Fin p, v r * Wd r i) *
          ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)) := by
    have hpush : ∀ r : Fin p,
        v r * ∑ i : Fin m, Wd r i * ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)) =
          ∑ i : Fin m, v r * (Wd r i * ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b))) :=
      fun _ => Finset.mul_sum ..
    rw [Finset.sum_congr rfl fun r _ => hpush r, Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.sum_congr rfl fun r _ => (mul_assoc (v r) (Wd r i) _).symm, ← Finset.sum_mul]
  have hrhs :
      ∑ a : Fin n, x a * ∑ b : Fin n,
          ((1 / 2 : ℝ) * ∑ i : Fin m,
            (∑ r : Fin p, v r * Wd r i) * (Wg i a * Wu i b + Wu i a * Wg i b)) * x b =
        ∑ i : Fin m, (∑ r : Fin p, v r * Wd r i) *
          ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)) := by
    have hpull :
        ∑ a : Fin n, x a * ∑ b : Fin n,
            ((1 / 2 : ℝ) * ∑ i : Fin m,
              (∑ r : Fin p, v r * Wd r i) * (Wg i a * Wu i b + Wu i a * Wg i b)) * x b =
          ∑ a : Fin n, ∑ b : Fin n, ∑ i : Fin m,
            (1 / 2 : ℝ) * (∑ r : Fin p, v r * Wd r i) *
              ((Wg i a * x a) * (Wu i b * x b) + (Wu i a * x a) * (Wg i b * x b)) := by
      refine Finset.sum_congr rfl fun a _ => ?_
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun b _ => ?_
      rw [Finset.mul_sum, Finset.sum_mul, Finset.mul_sum]
      exact Finset.sum_congr rfl fun _ _ => by ring
    rw [hpull, Finset.sum_congr rfl fun _ _ => Finset.sum_comm, Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => ?_
    set c := ∑ r : Fin p, v r * Wd r i
    have hprod : ∀ (f g : Fin n → ℝ),
        (∑ a : Fin n, f a) * (∑ b : Fin n, g b) = ∑ a : Fin n, ∑ b : Fin n, f a * g b :=
      fun f g => by rw [Finset.sum_mul]; exact Finset.sum_congr rfl fun _ _ => Finset.mul_sum _ _ _
    have hfac :
        ∑ a : Fin n, ∑ b : Fin n, (1 / 2 : ℝ) * c *
            ((Wg i a * x a) * (Wu i b * x b) + (Wu i a * x a) * (Wg i b * x b)) =
          (1 / 2 : ℝ) * c *
            ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b) +
              (∑ a : Fin n, Wu i a * x a) * (∑ b : Fin n, Wg i b * x b)) := by
      rw [hprod, hprod, ← Finset.sum_add_distrib]
      simp_rw [← Finset.sum_add_distrib, Finset.mul_sum]
    rw [hfac]; ring
  rw [hlhs, hrhs]

/-- **Matrix-Form Antipodal GLU Readout = Exact Bilinear Matrix Quadratic Form:** -/
theorem dotProduct_gluMatrix_even_eq_bilinearMatrix {m n p : ℕ} {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (v : Fin p → ℝ) (x : Fin n → ℝ) :
    dotProduct v (gluMatrix ψ Wg Wu Wd x + gluMatrix ψ Wg Wu Wd (-x)) =
      dotProduct x ((bilinearMatrix Wg Wu Wd v).mulVec x) := by
  rw [gluMatrix_even_eq_bilinear hψ, dotProduct_bilinearMLPMatrix_eq_bilinearMatrix]

/-- **Matrix Polarization Uniqueness:** -/
theorem symmetric_matrix_unique_of_quadratic_eq {n : ℕ} {H₁ H₂ : Matrix (Fin n) (Fin n) ℝ}
    (h₁ : H₁.IsSymm) (h₂ : H₂.IsSymm)
    (hquad : ∀ x : Fin n → ℝ, dotProduct x (H₁.mulVec x) = dotProduct x (H₂.mulVec x)) :
    H₁ = H₂ := by
  have hdiag : ∀ a : Fin n, H₁ a a = H₂ a a := fun a => by
    simpa [dotProduct, Matrix.mulVec, Pi.single_apply] using hquad (Pi.single a (1 : ℝ))
  ext a b
  have hexp : ∀ (H : Matrix (Fin n) (Fin n) ℝ), H.IsSymm →
      dotProduct (Pi.single a (1 : ℝ) + Pi.single b (1 : ℝ))
        (H.mulVec (Pi.single a (1 : ℝ) + Pi.single b (1 : ℝ))) =
      H a a + 2 * H a b + H b b := fun H hH => by
    rw [Matrix.mulVec_add, add_dotProduct, dotProduct_add, dotProduct_add]
    have hba : H b a = H a b := by simpa [Matrix.transpose_apply] using congrFun (congrFun hH a) b
    simp [dotProduct, Matrix.mulVec, Pi.single_apply, hba]; ring
  have hsum := hquad (Pi.single a (1 : ℝ) + Pi.single b (1 : ℝ))
  rw [hexp H₁ h₁, hexp H₂ h₂, hdiag a, hdiag b] at hsum; linarith

end BilinearMatrixForm

section SimpleAndDegenerateSpectrum

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- **Simple-Spectrum Unique `±1` Eigenvector Identifiability:** -/
theorem simple_eigenvalue_unique_up_to_sign (H : E →ₗ[ℝ] E) (μ : ℝ)
    (hsimple : Module.finrank ℝ (Module.End.eigenspace H μ) = 1)
    {u₁ u₂ : E} (hu₁ : H u₁ = μ • u₁) (hu₂ : H u₂ = μ • u₂)
    (hn₁ : ‖u₁‖ = 1) (hn₂ : ‖u₂‖ = 1) :
    u₁ = u₂ ∨ u₁ = -u₂ := by
  haveI : FiniteDimensional ℝ (Module.End.eigenspace H μ) := Module.finite_of_finrank_pos (by omega)
  let b := Module.finBasisOfFinrankEq ℝ (Module.End.eigenspace H μ) hsimple
  let v : Module.End.eigenspace H μ := b 0
  have hspan : ∀ w : Module.End.eigenspace H μ, ∃ c : ℝ, c • v = w := fun w =>
    ⟨b.repr w 0, by simpa [v] using b.sum_repr w⟩
  obtain ⟨c₁, hc₁⟩ := hspan ⟨u₁, Module.End.mem_eigenspace_iff.mpr hu₁⟩
  obtain ⟨c₂, hc₂⟩ := hspan ⟨u₂, Module.End.mem_eigenspace_iff.mpr hu₂⟩
  have h1 : c₁ • (v : E) = u₁ := congrArg Subtype.val hc₁
  have h2 : c₂ • (v : E) = u₂ := congrArg Subtype.val hc₂
  have hvn_pos : 0 < ‖(v : E)‖ := norm_pos_iff.mpr fun hz => b.ne_zero 0 (Subtype.ext hz)
  have habs1 : |c₁| * ‖(v : E)‖ = 1 := by simpa [norm_smul, Real.norm_eq_abs, hn₁] using congrArg norm h1
  have habs2 : |c₂| * ‖(v : E)‖ = 1 := by simpa [norm_smul, Real.norm_eq_abs, hn₂] using congrArg norm h2
  rcases abs_eq_abs.mp (mul_right_cancel₀ hvn_pos.ne' (habs1.trans habs2.symm)) with rfl | rfl
  · exact Or.inl (h1.symm.trans h2)
  · exact Or.inr (by rw [← h1, ← h2, neg_smul])

/-- **Concrete Matrix Simple-Spectrum Unique `±1` Eigenvector Identifiability (`ℝ^n`):** -/
theorem simple_matrix_eigenvalue_unique_up_to_sign {n : ℕ}
    (H : Matrix (Fin n) (Fin n) ℝ) (μ : ℝ)
    (hsimple : Module.finrank ℝ (Module.End.eigenspace (Matrix.toLin' H) μ) = 1)
    {u₁ u₂ : Fin n → ℝ} (hu₁ : H.mulVec u₁ = μ • u₁) (hu₂ : H.mulVec u₂ = μ • u₂)
    (hn₁ : dotProduct u₁ u₁ = 1) (hn₂ : dotProduct u₂ u₂ = 1) :
    u₁ = u₂ ∨ u₁ = -u₂ := by
  haveI : FiniteDimensional ℝ (Module.End.eigenspace (Matrix.toLin' H) μ) :=
    Module.finite_of_finrank_pos (by omega)
  let b := Module.finBasisOfFinrankEq ℝ (Module.End.eigenspace (Matrix.toLin' H) μ) hsimple
  let v : Module.End.eigenspace (Matrix.toLin' H) μ := b 0
  have hspan : ∀ w : Module.End.eigenspace (Matrix.toLin' H) μ, ∃ c : ℝ, c • v = w := fun w =>
    ⟨b.repr w 0, by simpa [v] using b.sum_repr w⟩
  obtain ⟨c₁, hc₁⟩ := hspan ⟨u₁, Module.End.mem_eigenspace_iff.mpr (by simpa [Matrix.toLin'_apply] using hu₁)⟩
  obtain ⟨c₂, hc₂⟩ := hspan ⟨u₂, Module.End.mem_eigenspace_iff.mpr (by simpa [Matrix.toLin'_apply] using hu₂)⟩
  have h1 : c₁ • (v : Fin n → ℝ) = u₁ := congrArg Subtype.val hc₁
  have h2 : c₂ • (v : Fin n → ℝ) = u₂ := congrArg Subtype.val hc₂
  have hvv_pos : 0 < dotProduct (v : Fin n → ℝ) (v : Fin n → ℝ) := by
    have hv_ne : (v : Fin n → ℝ) ≠ 0 := fun hz => b.ne_zero 0 (Subtype.ext hz)
    obtain ⟨i₀, hi₀⟩ : ∃ i : Fin n, (v : Fin n → ℝ) i ≠ 0 := by_contra fun hall =>
      hv_ne (funext fun i => Classical.byContradiction fun hne => hall ⟨i, hne⟩)
    exact Finset.sum_pos' (fun _ _ => mul_self_nonneg _) ⟨i₀, Finset.mem_univ i₀, mul_self_pos.mpr hi₀⟩
  have hsq1 : c₁ ^ 2 * dotProduct (v : Fin n → ℝ) (v : Fin n → ℝ) = 1 := by
    have h := show dotProduct (c₁ • (v : Fin n → ℝ)) (c₁ • (v : Fin n → ℝ)) = 1 by rw [h1, hn₁]
    simpa [smul_dotProduct, dotProduct_smul, sq, mul_assoc] using h
  have hsq2 : c₂ ^ 2 * dotProduct (v : Fin n → ℝ) (v : Fin n → ℝ) = 1 := by
    have h := show dotProduct (c₂ • (v : Fin n → ℝ)) (c₂ • (v : Fin n → ℝ)) = 1 by rw [h2, hn₂]
    simpa [smul_dotProduct, dotProduct_smul, sq, mul_assoc] using h
  rcases sq_eq_sq_iff_eq_or_eq_neg.mp (mul_right_cancel₀ hvv_pos.ne' (hsq1.trans hsq2.symm)) with rfl | rfl
  · exact Or.inl (h1.symm.trans h2)
  · exact Or.inr (by rw [← h1, ← h2, neg_smul])

/-- **Quantitative Spectral-Gap Rayleigh Identifiability (`λ₁ - λ₂ = δ > 0`):** -/
theorem simple_top_eigenvalue_rayleigh_gap [FiniteDimensional ℝ E]
    {H : E →ₗ[ℝ] E} (hH : H.IsSymmetric) {n : ℕ} (hn : Module.finrank ℝ E = n)
    (i₀ : Fin n) {δ : ℝ} (hδ : 0 < δ)
    (hgap : ∀ i : Fin n, i ≠ i₀ → hH.eigenvalues hn i ≤ hH.eigenvalues hn i₀ - δ)
    {x : E} (hx : ‖x‖ = 1) :
    let e := hH.eigenvectorBasis hn
    δ * (1 - (inner ℝ (e i₀) x) ^ 2) ≤ hH.eigenvalues hn i₀ - inner ℝ x (H x) ∧
      (inner ℝ x (H x) = hH.eigenvalues hn i₀ ↔ x = e i₀ ∨ x = -(e i₀)) := by
  intro e
  have hnorm_sq : ∑ i : Fin n, (inner ℝ (e i) x) ^ 2 = 1 := by
    have h1 : ‖x‖ ^ 2 = ∑ i : Fin n, ‖inner ℝ (e i) x‖ ^ 2 := by simpa using (e.sum_sq_norm_inner_right x).symm
    rw [hx, one_pow] at h1; simpa [Real.norm_eq_abs, sq_abs] using h1.symm
  have hHx : H x = ∑ i : Fin n, (hH.eigenvalues hn i * inner ℝ (e i) x) • e i := by
    conv_lhs => rw [← e.sum_repr' x]
    rw [map_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [map_smul, hH.apply_eigenvectorBasis hn i, smul_smul, mul_comm]; simp [e]
  have hquad : inner ℝ x (H x) = ∑ i : Fin n, hH.eigenvalues hn i * (inner ℝ (e i) x) ^ 2 := by
    rw [hHx, inner_sum]
    refine Finset.sum_congr rfl fun i _ => by rw [real_inner_smul_right, real_inner_comm x (e i)]; ring
  have hdiff_eq : hH.eigenvalues hn i₀ - inner ℝ x (H x) =
      ∑ i : Fin n, (hH.eigenvalues hn i₀ - hH.eigenvalues hn i) * (inner ℝ (e i) x) ^ 2 := by
    rw [hquad]
    conv_lhs => rw [show hH.eigenvalues hn i₀ = ∑ i : Fin n, hH.eigenvalues hn i₀ * (inner ℝ (e i) x) ^ 2 by
      rw [← Finset.mul_sum, hnorm_sq, mul_one]]
    rw [← Finset.sum_sub_distrib]; exact Finset.sum_congr rfl fun _ _ => by ring
  have hrem_eq : 1 - (inner ℝ (e i₀) x) ^ 2 = ∑ i ∈ Finset.univ.erase i₀, (inner ℝ (e i) x) ^ 2 := by
    linarith [Finset.add_sum_erase Finset.univ (fun i : Fin n => (inner ℝ (e i) x) ^ 2) (Finset.mem_univ i₀)]
  have hbound : δ * (1 - (inner ℝ (e i₀) x) ^ 2) ≤ hH.eigenvalues hn i₀ - inner ℝ x (H x) := by
    rw [hdiff_eq, hrem_eq, Finset.mul_sum, ← Finset.add_sum_erase Finset.univ _ (Finset.mem_univ i₀),
      sub_self, zero_mul, zero_add]
    exact Finset.sum_le_sum fun i hi =>
      mul_le_mul_of_nonneg_right (by linarith [hgap i (Finset.ne_of_mem_erase hi)]) (sq_nonneg _)
  refine ⟨hbound, ⟨fun heq => ?_, ?_⟩⟩
  · have hterm_nn : 0 ≤ ∑ i ∈ Finset.univ.erase i₀, (inner ℝ (e i) x) ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
    have hsq1 : (inner ℝ (e i₀) x) ^ 2 = 1 := le_antisymm (by linarith) (by nlinarith)
    have hproj0 : ‖x - inner ℝ (e i₀) x • e i₀‖ ^ 2 = 0 := by
      rw [norm_sub_sq_real, hx, norm_smul, Real.norm_eq_abs, e.orthonormal.1 i₀, mul_one, sq_abs,
        real_inner_smul_right, real_inner_comm (e i₀) x]; nlinarith [hsq1]
    have hx_eq : x = inner ℝ (e i₀) x • e i₀ := sub_eq_zero.mp (norm_eq_zero.mp (sq_eq_zero_iff.mp hproj0))
    rcases sq_eq_one_iff.mp hsq1 with h1 | hm1
    · exact Or.inl (by rw [hx_eq, h1, one_smul])
    · exact Or.inr (by rw [hx_eq, hm1, neg_one_smul])
  · rintro (rfl | rfl)
    · rw [hH.apply_eigenvectorBasis hn i₀, real_inner_smul_right, real_inner_self_eq_norm_sq,
        e.orthonormal.1 i₀]; simp
    · rw [map_neg, inner_neg_left, inner_neg_right, neg_neg, hH.apply_eigenvectorBasis hn i₀,
        real_inner_smul_right, real_inner_self_eq_norm_sq, e.orthonormal.1 i₀]; simp

/-- **Exact `O(k)` Rotational Ambiguity on Any `k`-Dimensional Degenerate Eigenspace:** -/
theorem degenerate_eigenspace_orthogonal_ambiguity {k : ℕ}
    (H : E →ₗ[ℝ] E) (μ : ℝ) (e : Fin k → E)
    (he_orth : Orthonormal ℝ e) (he_eig : ∀ i, H (e i) = μ • e i)
    (Q : Matrix.orthogonalGroup (Fin k) ℝ) :
    let e' : Fin k → E := fun i => ∑ j : Fin k, Q.1 i j • e j
    Orthonormal ℝ e' ∧
      (∀ i, H (e' i) = μ • e' i) ∧
      (∑ i : Fin k, (innerSL ℝ (e' i)).toLinearMap.smulRight (e' i) =
        ∑ i : Fin k, (innerSL ℝ (e i)).toLinearMap.smulRight (e i)) ∧
      (∀ x : E, ∑ i : Fin k, μ * (inner ℝ (e' i) x) ^ 2 =
        ∑ i : Fin k, μ * (inner ℝ (e i) x) ^ 2) := by
  intro e'
  have hQQt : Q.1 * Q.1ᵀ = 1 := by
    simpa [Matrix.star_eq_conjTranspose, Matrix.conjTranspose_eq_transpose_of_trivial] using (Unitary.mem_iff.mp Q.2).2
  have hQtQ : Q.1ᵀ * Q.1 = 1 := by
    simpa [Matrix.star_eq_conjTranspose, Matrix.conjTranspose_eq_transpose_of_trivial] using (Unitary.mem_iff.mp Q.2).1
  have horth_e := orthonormal_iff_ite.mp he_orth
  have horth' : Orthonormal ℝ e' := orthonormal_iff_ite.mpr fun i₁ i₂ => by
    dsimp only [e']; rw [sum_inner]
    trans ∑ j₁ : Fin k, Q.1 i₁ j₁ * Q.1 i₂ j₁
    · refine Finset.sum_congr rfl fun j₁ _ => ?_
      rw [real_inner_smul_left, inner_sum]
      have hinner : ∑ j₂ : Fin k, inner ℝ (e j₁) (Q.1 i₂ j₂ • e j₂) = Q.1 i₂ j₁ := by
        have hterm : ∀ j₂ : Fin k, inner ℝ (e j₁) (Q.1 i₂ j₂ • e j₂) = if j₂ = j₁ then Q.1 i₂ j₁ else 0 := fun j₂ => by
          rw [real_inner_smul_right, horth_e j₁ j₂]; by_cases h : j₂ = j₁
          · subst h; simp
          · simp [h, Ne.symm h]
        simp_rw [hterm]; simp
      rw [hinner]
    · simpa [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply] using congrFun (congrFun hQQt i₁) i₂
  have heig' : ∀ i, H (e' i) = μ • e' i := fun i => by
    dsimp only [e']; rw [map_sum, Finset.smul_sum]
    exact Finset.sum_congr rfl fun j _ => by rw [map_smul, he_eig j, smul_comm]
  have hproj : ∑ i : Fin k, (innerSL ℝ (e' i)).toLinearMap.smulRight (e' i) =
      ∑ i : Fin k, (innerSL ℝ (e i)).toLinearMap.smulRight (e i) := by
    ext x
    simp only [LinearMap.sum_apply, LinearMap.smulRight_apply, ContinuousLinearMap.coe_coe, innerSL_apply_apply]
    have hinner' : ∀ i : Fin k, inner ℝ (e' i) x = ∑ j₁ : Fin k, Q.1 i j₁ * inner ℝ (e j₁) x := fun i => by
      dsimp only [e']; rw [sum_inner]; exact Finset.sum_congr rfl fun _ _ => real_inner_smul_left _ _ _
    simp_rw [hinner']
    calc ∑ i : Fin k, (∑ j₁ : Fin k, Q.1 i j₁ * inner ℝ (e j₁) x) • (∑ j₂ : Fin k, Q.1 i j₂ • e j₂)
        = ∑ i : Fin k, ∑ j₁ : Fin k, ∑ j₂ : Fin k, ((Q.1 i j₁ * Q.1 i j₂) * inner ℝ (e j₁) x) • e j₂ :=
          Finset.sum_congr rfl fun _ _ => by
            rw [Finset.sum_smul]; refine Finset.sum_congr rfl fun _ _ => ?_
            rw [Finset.smul_sum]; exact Finset.sum_congr rfl fun _ _ => by rw [smul_smul]; congr 1; ring
      _ = ∑ j₁ : Fin k, ∑ j₂ : Fin k, ((∑ i : Fin k, Q.1 i j₁ * Q.1 i j₂) * inner ℝ (e j₁) x) • e j₂ := by
          rw [Finset.sum_comm]
          refine Finset.sum_congr rfl fun _ _ => by
            rw [Finset.sum_comm]; exact Finset.sum_congr rfl fun _ _ => by rw [← Finset.sum_smul, ← Finset.sum_mul]
      _ = ∑ j₁ : Fin k, ∑ j₂ : Fin k, ((if j₁ = j₂ then (1 : ℝ) else 0) * inner ℝ (e j₁) x) • e j₂ :=
          Finset.sum_congr rfl fun j₁ _ => Finset.sum_congr rfl fun j₂ _ => by
            have hsum_eq : ∑ i : Fin k, Q.1 i j₁ * Q.1 i j₂ = if j₁ = j₂ then (1 : ℝ) else 0 := by
              simpa [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply] using congrFun (congrFun hQtQ j₁) j₂
            rw [hsum_eq]
      _ = ∑ j₁ : Fin k, inner ℝ (e j₁) x • e j₁ := Finset.sum_congr rfl fun j₁ _ => by
          have hterm : ∀ j₂ : Fin k, ((if j₁ = j₂ then (1 : ℝ) else 0) * inner ℝ (e j₁) x) • e j₂ =
              if j₂ = j₁ then inner ℝ (e j₁) x • e j₁ else 0 := fun j₂ => by
            by_cases h : j₂ = j₁
            · subst h; simp
            · simp [h, Ne.symm h]
          simp_rw [hterm]; simp
  refine ⟨horth', heig', hproj, fun x => ?_⟩
  have heval : ∀ (f : Fin k → E),
      inner ℝ x ((∑ i : Fin k, (innerSL ℝ (f i)).toLinearMap.smulRight (f i)) x) =
        ∑ i : Fin k, (inner ℝ (f i) x) ^ 2 := fun f => by
    simp only [LinearMap.sum_apply, LinearMap.smulRight_apply, ContinuousLinearMap.coe_coe,
      innerSL_apply_apply, inner_sum, real_inner_smul_right]
    exact Finset.sum_congr rfl fun i _ => by rw [real_inner_comm x (f i), sq]
  have hinner_proj : ∑ i : Fin k, (inner ℝ (e' i) x) ^ 2 = ∑ i : Fin k, (inner ℝ (e i) x) ^ 2 := by
    rw [← heval e', ← heval e, hproj]
  rw [← Finset.mul_sum, ← Finset.mul_sum, hinner_proj]

/-- **Explicit Continuous 2-D Rotation Witness (`S¹` Non-Identifiability):** -/
theorem degenerate_2d_rotation_continuum_witness (H : E →ₗ[ℝ] E) (μ : ℝ)
    {u₁ u₂ : E} (hn₁ : ‖u₁‖ = 1) (hn₂ : ‖u₂‖ = 1) (horth : inner ℝ u₁ u₂ = 0)
    (he₁ : H u₁ = μ • u₁) (he₂ : H u₂ = μ • u₂) (θ : ℝ) :
    let u₁' : E := Real.cos θ • u₁ + Real.sin θ • u₂
    let u₂' : E := (-Real.sin θ) • u₁ + Real.cos θ • u₂
    ‖u₁'‖ = 1 ∧ ‖u₂'‖ = 1 ∧ inner ℝ u₁' u₂' = 0 ∧
      H u₁' = μ • u₁' ∧ H u₂' = μ • u₂' ∧
      (∀ x : E, (inner ℝ u₁' x) ^ 2 + (inner ℝ u₂' x) ^ 2 =
        (inner ℝ u₁ x) ^ 2 + (inner ℝ u₂ x) ^ 2) ∧
      (Real.sin θ ≠ 0 → ¬ (u₁' = u₁ ∨ u₁' = -u₁)) := by
  intro u₁' u₂'
  have horth21 : inner ℝ u₂ u₁ = 0 := by rw [real_inner_comm]; exact horth
  have hsc : Real.cos θ ^ 2 + Real.sin θ ^ 2 = 1 := Real.cos_sq_add_sin_sq θ
  have hunit_comb : ∀ a b : ℝ, a ^ 2 + b ^ 2 = 1 → ‖a • u₁ + b • u₂‖ = 1 := fun a b hab => by
    have hsq : ‖a • u₁ + b • u₂‖ ^ 2 = 1 := by
      rw [norm_add_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
        hn₁, hn₂, mul_one, mul_one, sq_abs, sq_abs, real_inner_smul_left, real_inner_smul_right, horth]
      linarith
    nlinarith [norm_nonneg (a • u₁ + b • u₂), sq_nonneg (‖a • u₁ + b • u₂‖ - 1)]
  have heig_comb : ∀ a b : ℝ, H (a • u₁ + b • u₂) = μ • (a • u₁ + b • u₂) := fun a b => by
    rw [map_add, map_smul, map_smul, he₁, he₂, smul_add, smul_comm μ a, smul_comm μ b]
  refine ⟨hunit_comb _ _ hsc, hunit_comb _ _ (by linarith [neg_sq (Real.sin θ)]), ?_,
    heig_comb _ _, heig_comb _ _, fun x => ?_, fun hsin hEq => ?_⟩
  · dsimp only [u₁', u₂']
    rw [inner_add_left, inner_add_right, inner_add_right,
      real_inner_smul_left, real_inner_smul_left, real_inner_smul_left, real_inner_smul_left,
      real_inner_smul_right, real_inner_smul_right, real_inner_smul_right, real_inner_smul_right,
      real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq, hn₁, hn₂, horth, horth21]; ring
  · dsimp only [u₁', u₂']
    rw [inner_add_left, inner_add_left,
      real_inner_smul_left, real_inner_smul_left, real_inner_smul_left, real_inner_smul_left]
    linear_combination ((inner ℝ u₁ x) ^ 2 + (inner ℝ u₂ x) ^ 2) * hsc
  · have hproj : inner ℝ u₂ u₁' = Real.sin θ := by
      dsimp only [u₁']
      rw [inner_add_right, real_inner_smul_right, real_inner_smul_right, horth21,
        real_inner_self_eq_norm_sq, hn₂]; ring
    rcases hEq with h1 | h2
    · rw [h1, horth21] at hproj; exact hsin hproj.symm
    · rw [h2, inner_neg_right, horth21, neg_zero] at hproj; exact hsin hproj.symm

/-- **Sharp Identifiability-iff-Simplicity Dichotomy:**
Unit eigenvectors for `μ` are identifiable up to sign iff `finrank (eigenspace H μ) = 1`. -/
theorem bilinear_eigenvector_identifiable_iff_simple [FiniteDimensional ℝ E]
    (H : E →ₗ[ℝ] E) (μ : ℝ) (hne : Module.End.eigenspace H μ ≠ ⊥) :
    (∀ u₁ u₂ : E, H u₁ = μ • u₁ → H u₂ = μ • u₂ → ‖u₁‖ = 1 → ‖u₂‖ = 1 →
        u₁ = u₂ ∨ u₁ = -u₂) ↔
      Module.finrank ℝ (Module.End.eigenspace H μ) = 1 := by
  constructor
  · intro huniq
    have hpos : 0 < Module.finrank ℝ (Module.End.eigenspace H μ) :=
      Module.finrank_pos_iff_exists_ne_zero.mpr <| by
        obtain ⟨x, hx, hx0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot hne
        exact ⟨⟨x, hx⟩, fun h => hx0 (congrArg Subtype.val h)⟩
    by_contra hne1
    have hge2 : 2 ≤ Module.finrank ℝ (Module.End.eigenspace H μ) := by omega
    let b := stdOrthonormalBasis ℝ (Module.End.eigenspace H μ)
    let i0 : Fin (Module.finrank ℝ (Module.End.eigenspace H μ)) := ⟨0, by omega⟩
    let i1 : Fin (Module.finrank ℝ (Module.End.eigenspace H μ)) := ⟨1, by omega⟩
    have hi01 : i0 ≠ i1 := fun h => by have : (0 : ℕ) = 1 := congrArg Fin.val h; omega
    have hw := degenerate_2d_rotation_continuum_witness H μ (b.orthonormal.1 i0) (b.orthonormal.1 i1)
      (by simpa using b.orthonormal.2 hi01) (Module.End.mem_eigenspace_iff.mp (b i0).2)
      (Module.End.mem_eigenspace_iff.mp (b i1).2) (Real.pi / 4)
    have hsin_ne : Real.sin (Real.pi / 4) ≠ 0 := by rw [Real.sin_pi_div_four]; positivity
    exact hw.2.2.2.2.2.2 hsin_ne
      (huniq _ (b i0 : E) hw.2.2.2.1 (Module.End.mem_eigenspace_iff.mp (b i0).2) hw.1 (b.orthonormal.1 i0))
  · exact fun hsimple _ _ hu₁ hu₂ hn₁ hn₂ => simple_eigenvalue_unique_up_to_sign H μ hsimple hu₁ hu₂ hn₁ hn₂

end SimpleAndDegenerateSpectrum

section SwiGLUGaugeAndOddBreak

variable {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

theorem bilinearOp_gauge_invariant (s : Finset J) (w u d : J → E) (v : E)
    (α : J → ℝ) (hα : ∀ j ∈ s, α j ≠ 0) :
    bilinearOp s w (fun j => α j • u j) (fun j => (α j)⁻¹ • d j) v = bilinearOp s w u d v := by
  ext x; rw [bilinearOp_apply, bilinearOp_apply]
  refine Finset.sum_congr rfl fun j hj => ?_
  have hne := hα j hj
  rw [real_inner_smul_right, real_inner_smul_left, smul_add, smul_add,
    smul_smul, smul_smul, smul_smul, smul_smul, smul_smul]
  congr 1 <;> (congr 1; field_simp [hne])

theorem bilinearOp_perm_invariant [Fintype J] (w u d : J → E) (v : E) (σ : Equiv.Perm J) :
    bilinearOp Finset.univ (w ∘ σ) (u ∘ σ) (d ∘ σ) v = bilinearOp Finset.univ w u d v := by
  ext x; rw [bilinearOp_apply, bilinearOp_apply]
  exact Equiv.sum_comp σ (fun j => (inner ℝ v (d j) / 2) •
    (inner ℝ (w j) x • u j + inner ℝ (u j) x • w j))

theorem bilinearOp_gauge_perm_invariant [Fintype J] (act : ℝ → ℝ) (w u d : J → E) (v : E)
    (σ : Equiv.Perm J) (α : J → ℝ) (hα : ∀ j, α j ≠ 0) :
    bilinearOp Finset.univ (w ∘ σ) (fun j => α j • u (σ j)) (fun j => (α j)⁻¹ • d (σ j)) v =
        bilinearOp Finset.univ w u d v ∧
      (∀ x : E,
        gluMLP Finset.univ act (w ∘ σ) (fun j => α j • u (σ j)) (fun j => (α j)⁻¹ • d (σ j)) x =
          gluMLP Finset.univ act w u d x) := by
  constructor
  · change bilinearOp Finset.univ (w ∘ σ) (fun j => α j • (u ∘ σ) j) (fun j => (α j)⁻¹ • (d ∘ σ) j) v = _
    rw [bilinearOp_gauge_invariant Finset.univ (w ∘ σ) (u ∘ σ) (d ∘ σ) v α (fun j _ => hα j)]
    exact bilinearOp_perm_invariant w u d v σ
  · intro x
    change gluMLP Finset.univ act (w ∘ σ) (fun j => α j • (u ∘ σ) j) (fun j => (α j)⁻¹ • (d ∘ σ) j) x = _
    rw [gluMLP_gauge_invariant Finset.univ act (w ∘ σ) (u ∘ σ) (d ∘ σ) α (fun j _ => hα j) x]
    exact Equiv.sum_comp σ (fun j => gluWrite act (w j) (u j) (d j) x)

theorem bilinearOp_swap_w_u (s : Finset J) (w u d : J → E) (v : E) :
    bilinearOp s u w d v = bilinearOp s w u d v := by
  ext x; rw [bilinearOp_apply, bilinearOp_apply]
  exact Finset.sum_congr rfl fun _ _ => by rw [add_comm]

/-- **Rank-1 Symmetric Neuron Simple-Eigenspace Identifiability:** -/
theorem single_neuron_symmetric_simple_eigenspace {w d v : E}
    (hw : w ≠ 0) (hc : inner ℝ v d ≠ 0) :
    let H : E →ₗ[ℝ] E := bilinearOp (Finset.univ : Finset (Fin 1)) (fun _ => w) (fun _ => w) (fun _ => d) v
    let μ : ℝ := inner ℝ v d * ‖w‖ ^ 2
    Module.End.eigenspace H μ = Submodule.span ℝ {w} ∧
      Module.finrank ℝ (Module.End.eigenspace H μ) = 1 ∧
      (∀ u : E, H u = μ • u → ‖u‖ = 1 → u = ‖w‖⁻¹ • w ∨ u = -(‖w‖⁻¹ • w)) := by
  intro H μ
  have hH_apply : ∀ x : E, H x = (inner ℝ v d * inner ℝ w x) • w := fun x => by
    dsimp only [H]; rw [bilinearOp_apply]
    simp only [Finset.univ_unique, Fin.default_eq_zero, Finset.sum_singleton, ← two_smul ℝ, smul_smul]
    congr 1; ring
  have hμ_ne : μ ≠ 0 := mul_ne_zero hc (pow_ne_zero 2 (norm_ne_zero_iff.mpr hw))
  have heig_eq : Module.End.eigenspace H μ = Submodule.span ℝ {w} := by
    ext x; rw [Module.End.mem_eigenspace_iff, Submodule.mem_span_singleton]
    refine ⟨fun hx => ⟨(inner ℝ v d * inner ℝ w x) / μ, ?_⟩, ?_⟩
    · rw [hH_apply] at hx
      rw [div_eq_inv_mul, ← smul_smul, hx, smul_smul, inv_mul_cancel₀ hμ_ne, one_smul]
    · rintro ⟨a, rfl⟩
      rw [hH_apply, real_inner_smul_right, real_inner_self_eq_norm_sq, smul_smul]
      congr 1; dsimp only [μ]; ring
  have hfin1 : Module.finrank ℝ (Module.End.eigenspace H μ) = 1 := by rw [heig_eq, finrank_span_singleton hw]
  refine ⟨heig_eq, hfin1, fun u hu hnu => ?_⟩
  have hwn_pos : 0 < ‖w‖ := norm_pos_iff.mpr hw
  have hw_unit : ‖‖w‖⁻¹ • w‖ = 1 := by
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hwn_pos), inv_mul_cancel₀ hwn_pos.ne']
  have hw_eig : H (‖w‖⁻¹ • w) = μ • (‖w‖⁻¹ • w) := by
    rw [hH_apply, real_inner_smul_right, real_inner_self_eq_norm_sq, smul_smul]
    congr 1; dsimp only [μ]; ring
  exact simple_eigenvalue_unique_up_to_sign H μ hfin1 hu hw_eig hnu hw_unit

/-- **Rank-2 Non-Collinear Neuron Exact Bisector Simple-Eigenspace Splitting:** -/
theorem single_neuron_bisector_simple_eigenspaces {w u d v : E}
    (hnw : ‖w‖ = 1) (hnu : ‖u‖ = 1) (hne_pos : w ≠ u) (hne_neg : w ≠ -u)
    (hc : inner ℝ v d ≠ 0) :
    let H : E →ₗ[ℝ] E := bilinearOp (Finset.univ : Finset (Fin 1)) (fun _ => w) (fun _ => u) (fun _ => d) v
    let lamPos : ℝ := (inner ℝ v d / 2) * (1 + inner ℝ w u)
    let lamNeg : ℝ := (inner ℝ v d / 2) * (inner ℝ w u - 1)
    lamPos ≠ lamNeg ∧
      Module.End.eigenspace H lamPos = Submodule.span ℝ {w + u} ∧
      Module.End.eigenspace H lamNeg = Submodule.span ℝ {w - u} ∧
      Module.finrank ℝ (Module.End.eigenspace H lamPos) = 1 ∧
      Module.finrank ℝ (Module.End.eigenspace H lamNeg) = 1 := by
  intro H lamPos lamNeg
  have hH_apply : ∀ x : E, H x = (inner ℝ v d / 2) • (inner ℝ w x • u + inner ℝ u x • w) := fun x => by
    dsimp only [H]; rw [bilinearOp_apply]
    simp only [Finset.univ_unique, Fin.default_eq_zero, Finset.sum_singleton]
  have hwu_ne1 : inner ℝ w u ≠ 1 := fun h1 => hne_pos (sub_eq_zero.mp (norm_eq_zero.mp (sq_eq_zero_iff.mp
    (by rw [norm_sub_sq_real, hnw, hnu, h1]; ring))))
  have hwu_nem1 : inner ℝ w u ≠ -1 := fun hm1 => hne_neg (eq_neg_of_add_eq_zero_left (norm_eq_zero.mp
    (sq_eq_zero_iff.mp (by rw [norm_add_sq_real, hnw, hnu, hm1]; ring))))
  have hlam_ne : lamPos ≠ lamNeg := fun h => hc (by dsimp only [lamPos, lamNeg] at h; linarith)
  have hlamPos_ne : lamPos ≠ 0 := mul_ne_zero (div_ne_zero hc two_ne_zero) (fun h => hwu_nem1 (by linarith))
  have hlamNeg_ne : lamNeg ≠ 0 := mul_ne_zero (div_ne_zero hc two_ne_zero) (sub_ne_zero.mpr hwu_ne1)
  have hH_wp : H (w + u) = lamPos • (w + u) := by
    rw [hH_apply, inner_add_right, inner_add_right, real_inner_self_eq_norm_sq,
      real_inner_self_eq_norm_sq, hnw, hnu, real_inner_comm w u]
    dsimp only [lamPos]; rw [smul_add, smul_add, smul_smul, smul_smul, add_comm]
    congr 1 <;> congr 1 <;> ring
  have hH_wm : H (w - u) = lamNeg • (w - u) := by
    rw [hH_apply, inner_sub_right, inner_sub_right, real_inner_self_eq_norm_sq,
      real_inner_self_eq_norm_sq, hnw, hnu, real_inner_comm w u]
    dsimp only [lamNeg]; rw [smul_add, smul_sub, smul_smul, smul_smul]
    have h1 : ((inner ℝ v d / 2) * (1 ^ 2 - inner ℝ w u)) • u = -(((inner ℝ v d / 2) * (inner ℝ w u - 1)) • u) := by
      rw [← neg_smul]; congr 1; ring
    have h2 : ((inner ℝ v d / 2) * (inner ℝ w u - 1 ^ 2)) • w = ((inner ℝ v d / 2) * (inner ℝ w u - 1)) • w := by
      congr 1; ring
    rw [h1, h2, add_comm, ← sub_eq_add_neg]
  have horth_eig : ∀ {x y : E} {μ₁ μ₂ : ℝ}, μ₁ ≠ μ₂ → H x = μ₁ • x → H y = μ₂ • y → inner ℝ y x = 0 :=
    fun {x y μ₁ μ₂} hne hx hy => by
      have hsym : inner ℝ (H y) x = inner ℝ y (H x) :=
        bilinearOp_isSymmetric (Finset.univ : Finset (Fin 1)) (fun _ => w) (fun _ => u) (fun _ => d) v y x
      rw [hy, hx, real_inner_smul_left, real_inner_smul_right] at hsym
      exact (mul_eq_zero.mp (by linarith : (μ₁ - μ₂) * inner ℝ y x = 0)).resolve_left (sub_ne_zero.mpr hne)
  have heigPos : Module.End.eigenspace H lamPos = Submodule.span ℝ {w + u} := by
    ext x; rw [Module.End.mem_eigenspace_iff, Submodule.mem_span_singleton]
    refine ⟨fun hx => ?_, fun ⟨a, ha⟩ => by rw [← ha, map_smul, hH_wp, smul_comm]⟩
    have hcoeff : inner ℝ w x = inner ℝ u x := by
      have hz := horth_eig hlam_ne hx hH_wm; rw [inner_sub_left] at hz; linarith
    refine ⟨((inner ℝ v d / 2) * inner ℝ w x) / lamPos, ?_⟩
    have hx' : lamPos • x = ((inner ℝ v d / 2) * inner ℝ w x) • (w + u) := by
      rw [← hx, hH_apply, ← hcoeff, ← smul_add, smul_smul, add_comm]
    rw [div_eq_inv_mul, ← smul_smul, ← hx', smul_smul, inv_mul_cancel₀ hlamPos_ne, one_smul]
  have heigNeg : Module.End.eigenspace H lamNeg = Submodule.span ℝ {w - u} := by
    ext x; rw [Module.End.mem_eigenspace_iff, Submodule.mem_span_singleton]
    refine ⟨fun hx => ?_, fun ⟨a, ha⟩ => by rw [← ha, map_smul, hH_wm, smul_comm]⟩
    have hcoeff : inner ℝ u x = -inner ℝ w x := by
      have hz := horth_eig hlam_ne.symm hx hH_wp; rw [inner_add_left] at hz; linarith
    refine ⟨-((inner ℝ v d / 2) * inner ℝ w x) / lamNeg, ?_⟩
    have hx' : lamNeg • x = (-((inner ℝ v d / 2) * inner ℝ w x)) • (w - u) := by
      rw [← hx, hH_apply, hcoeff, smul_add, smul_sub, smul_smul, smul_smul, neg_smul, neg_smul,
        mul_neg, neg_smul, sub_neg_eq_add, add_comm]
    rw [div_eq_inv_mul, ← smul_smul, ← hx', smul_smul, inv_mul_cancel₀ hlamNeg_ne, one_smul]
  exact ⟨hlam_ne, heigPos, heigNeg,
    by rw [heigPos, finrank_span_singleton (fun h => hne_neg (eq_neg_of_add_eq_zero_left h))],
    by rw [heigNeg, finrank_span_singleton (sub_ne_zero.mpr hne_pos)]⟩

private theorem tanh_half_pos : 0 < Real.tanh (1 / 2) := by
  rw [Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq]
  have hc : 0 < (Real.exp (1 / 2 : ℝ) + Real.exp (-(1 / 2 : ℝ))) / 2 := by positivity
  have hlt : Real.exp (-(1 / 2 : ℝ)) < Real.exp (1 / 2 : ℝ) := Real.exp_lt_exp.mpr (by norm_num)
  exact div_pos (by linarith) hc

/-- **2-Neuron Degenerate-Subspace SwiGLU Non-Uniqueness & Nonlinear Odd-Part `O(2)` Symmetry Breaking:** -/
theorem two_neuron_swiglu_degenerate_nonuniqueness_and_odd_break {e₁ e₂ v : E}
    (he₁ : ‖e₁‖ = 1) (he₂ : ‖e₂‖ = 1) (horth : inner ℝ e₁ e₂ = 0) (hv : v ≠ 0) :
    let s2 : Finset (Fin 2) := Finset.univ
    let wA : Fin 2 → E := ![e₁, e₂]
    let e₁' : E := (Real.sqrt 2)⁻¹ • (e₁ + e₂)
    let e₂' : E := (Real.sqrt 2)⁻¹ • (-e₁ + e₂)
    let wB : Fin 2 → E := ![e₁', e₂']
    let d : Fin 2 → E := fun _ => v
    bilinearOp s2 wA wA d v = bilinearOp s2 wB wB d v ∧
      (∀ x : E, bilinearMLP s2 wA wA d x = bilinearMLP s2 wB wB d x) ∧
      (∀ x : E,
        gluMLP s2 silu wA wA d x + gluMLP s2 silu wA wA d (-x) =
          gluMLP s2 silu wB wB d x + gluMLP s2 silu wB wB d (-x)) ∧
      (¬ ∃ (σ : Equiv.Perm (Fin 2)) (α : Fin 2 → ℝ), ∀ j : Fin 2, wB j = α j • wA (σ j)) ∧
      gluOddMLP s2 sigmoid wA wA d e₁ ≠ gluOddMLP s2 sigmoid wB wB d e₁ := by
  intro s2 wA e₁' e₂' wB d
  have hrt2_pos : 0 < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  have hinv_sq : ((Real.sqrt 2)⁻¹) ^ 2 = 1 / 2 := by rw [inv_pow, Real.sq_sqrt (by norm_num)]; norm_num
  have horth21 : inner ℝ e₂ e₁ = 0 := by rw [real_inner_comm]; exact horth
  have hbilin : ∀ x : E, bilinearMLP s2 wA wA d x = bilinearMLP s2 wB wB d x := fun x => by
    unfold bilinearMLP bilinearUnit; dsimp only [s2, wA, wB, d]
    rw [Fin.sum_univ_two, Fin.sum_univ_two]
    simp only [Matrix.cons_val_zero, Matrix.cons_val_one, ← add_smul, ← sq]
    congr 1; dsimp only [e₁', e₂']
    rw [real_inner_smul_left, real_inner_smul_left, inner_add_left, inner_add_left, inner_neg_left]
    linear_combination -2 * ((inner ℝ e₁ x) ^ 2 + (inner ℝ e₂ x) ^ 2) * hinv_sq
  have hbilOp : bilinearOp s2 wA wA d v = bilinearOp s2 wB wB d v :=
    symmetric_operator_unique_of_quadratic_eq (bilinearOp_isSymmetric _ _ _ _ _) (bilinearOp_isSymmetric _ _ _ _ _)
      fun x => by rw [← inner_bilinearMLP_eq_bilinearOp, ← inner_bilinearMLP_eq_bilinearOp, hbilin x]
  have heven : ∀ x : E,
      gluMLP s2 silu wA wA d x + gluMLP s2 silu wA wA d (-x) =
        gluMLP s2 silu wB wB d x + gluMLP s2 silu wB wB d (-x) := fun x => by
    have hA := glu_even_eq_bilinear s2 unitSumGate_sigmoid wA wA d x
    have hB := glu_even_eq_bilinear s2 unitSumGate_sigmoid wB wB d x
    rw [gatedAct_sigmoid_eq_silu] at hA hB; rw [hA, hB, hbilin x]
  have hnot_gauge : ¬ ∃ (σ : Equiv.Perm (Fin 2)) (α : Fin 2 → ℝ), ∀ j : Fin 2, wB j = α j • wA (σ j) := by
    rintro ⟨σ, α, h⟩
    have h0 := h 0; simp only [wB, Matrix.cons_val_zero] at h0
    have h_in1 : inner ℝ e₁ e₁' = (Real.sqrt 2)⁻¹ := by
      dsimp only [e₁']; rw [real_inner_smul_right, inner_add_right, real_inner_self_eq_norm_sq, he₁, horth]; ring
    have h_in2 : inner ℝ e₂ e₁' = (Real.sqrt 2)⁻¹ := by
      dsimp only [e₁']; rw [real_inner_smul_right, inner_add_right, horth21, real_inner_self_eq_norm_sq, he₂]; ring
    by_cases hσ : σ 0 = 0
    · rw [hσ] at h0; simp only [wA, Matrix.cons_val_zero] at h0
      have hz : inner ℝ e₂ e₁' = 0 := by rw [h0, real_inner_smul_right, horth21, mul_zero]
      exact inv_ne_zero hrt2_pos.ne' (h_in2.symm.trans hz)
    · have hσ1 : σ 0 = 1 := Fin.ext (by have := (σ 0).2; have : (σ 0).1 ≠ 0 := fun hz => hσ (Fin.ext hz); omega)
      rw [hσ1] at h0; simp only [wA, Matrix.cons_val_one, Matrix.cons_val_zero] at h0
      have hz : inner ℝ e₁ e₁' = 0 := by rw [h0, real_inner_smul_right, horth, mul_zero]
      exact inv_ne_zero hrt2_pos.ne' (h_in1.symm.trans hz)
  have hodd_ne : gluOddMLP s2 sigmoid wA wA d e₁ ≠ gluOddMLP s2 sigmoid wB wB d e₁ := by
    have hA_val : gluOddMLP s2 sigmoid wA wA d e₁ = Real.tanh (1 / 2) • v := by
      unfold gluOddMLP gluOddWrite; dsimp only [s2, wA, d]; rw [Fin.sum_univ_two]
      simp only [Matrix.cons_val_zero, Matrix.cons_val_one, real_inner_self_eq_norm_sq, he₁, horth21,
        oddGateFactor_sigmoid_eq_tanh]; norm_num
    have hB_val : gluOddMLP s2 sigmoid wB wB d e₁ = 0 := by
      unfold gluOddMLP gluOddWrite; dsimp only [s2, wB, d]; rw [Fin.sum_univ_two]
      simp only [Matrix.cons_val_zero, Matrix.cons_val_one, oddGateFactor_sigmoid_eq_tanh]
      have h1 : inner ℝ e₁' e₁ = (Real.sqrt 2)⁻¹ := by
        dsimp only [e₁']; rw [real_inner_smul_left, inner_add_left, real_inner_self_eq_norm_sq, he₁, horth21]; ring
      have h2 : inner ℝ e₂' e₁ = -(Real.sqrt 2)⁻¹ := by
        dsimp only [e₂']; rw [real_inner_smul_left, inner_add_left, inner_neg_left, real_inner_self_eq_norm_sq,
          he₁, horth21]; ring
      rw [h1, h2, neg_div, Real.tanh_neg, ← add_smul]
      rw [show (Real.sqrt 2)⁻¹ * (Real.sqrt 2)⁻¹ * Real.tanh ((Real.sqrt 2)⁻¹ / 2) +
          -(Real.sqrt 2)⁻¹ * -(Real.sqrt 2)⁻¹ * -Real.tanh ((Real.sqrt 2)⁻¹ / 2) = 0 by ring, zero_smul]
    rw [hA_val, hB_val]; exact smul_ne_zero tanh_half_pos.ne' hv
  exact ⟨hbilOp, hbilin, heven, hnot_gauge, hodd_ne⟩

end SwiGLUGaugeAndOddBreak

end BilinearCircuitIdentifiability

/-! ## Part V — Finite Cyclic-Group (`ZMod p`) Discrete Fourier Exact Reads & Simplex ETF -/

section GroupFourierExactRead

/-- Modular Fourier phase `2π k x / p` for frequency `k : ℕ` and residue `x : ZMod p`. -/
noncomputable def angle (p : ℕ) (k : ℕ) (x : ZMod p) : ℝ :=
  2 * Real.pi * (k : ℝ) * (x.val : ℝ) / (p : ℝ)

/-- Real cosine character `c_k(x) = cos(2π k x / p)` on `ZMod p`. -/
noncomputable def cosChar (p : ℕ) (k : ℕ) (x : ZMod p) : ℝ :=
  Real.cos (angle p k x)

/-- Real sine character `s_k(x) = sin(2π k x / p)` on `ZMod p`. -/
noncomputable def sinChar (p : ℕ) (k : ℕ) (x : ZMod p) : ℝ :=
  Real.sin (angle p k x)

theorem angle_zero (p k : ℕ) : angle p k 0 = 0 := by simp [angle]
theorem cosChar_zero (p k : ℕ) : cosChar p k 0 = 1 := by simp [cosChar, angle_zero]
theorem sinChar_zero (p k : ℕ) : sinChar p k 0 = 0 := by simp [sinChar, angle_zero]
theorem cosChar_zero_freq (p : ℕ) (x : ZMod p) : cosChar p 0 x = 1 := by simp [cosChar, angle]
theorem sinChar_zero_freq (p : ℕ) (x : ZMod p) : sinChar p 0 x = 0 := by simp [sinChar, angle]

theorem cosChar_sq_add_sinChar_sq (p k : ℕ) (x : ZMod p) :
    (cosChar p k x) ^ 2 + (sinChar p k x) ^ 2 = 1 :=
  Real.cos_sq_add_sin_sq (angle p k x)

theorem cosChar_val_symm (p : ℕ) (x y : ZMod p) :
    cosChar p x.val y = cosChar p y.val x := by
  unfold cosChar angle; congr 1; ring

theorem angle_add_mod {p : ℕ} [NeZero p] (k : ℕ) (a b : ZMod p) :
    ∃ m : ℤ, angle p k a + angle p k b = angle p k (a + b) + (m : ℝ) * (2 * Real.pi) := by
  have hp : (p : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (NeZero.ne p)
  have hcast : ((a + b).val : ℝ) + (p : ℝ) * (((a.val + b.val) / p : ℕ) : ℝ) =
      (a.val : ℝ) + (b.val : ℝ) := by
    exact_mod_cast (by rw [ZMod.val_add]; exact Nat.mod_add_div (a.val + b.val) p :
      (a + b).val + p * ((a.val + b.val) / p) = a.val + b.val)
  refine ⟨(k * ((a.val + b.val) / p) : ℕ), ?_⟩
  unfold angle; rw [Int.cast_natCast, Nat.cast_mul]
  have h1 : 2 * Real.pi * (k : ℝ) * ((a.val : ℝ) + (b.val : ℝ)) / (p : ℝ) =
      2 * Real.pi * (k : ℝ) * ((a + b).val : ℝ) / (p : ℝ) +
        (k : ℝ) * (((a.val + b.val) / p : ℕ) : ℝ) * (2 * Real.pi) := by
    rw [← hcast]; field_simp [hp]
  linarith [show 2 * Real.pi * (k : ℝ) * (a.val : ℝ) / (p : ℝ) +
      2 * Real.pi * (k : ℝ) * (b.val : ℝ) / (p : ℝ) =
      2 * Real.pi * (k : ℝ) * ((a.val : ℝ) + (b.val : ℝ)) / (p : ℝ) by ring]

private theorem angle_neg_mod {p : ℕ} [NeZero p] (k : ℕ) (x : ZMod p) :
    ∃ m : ℤ, angle p k (-x) = -angle p k x + (m : ℝ) * (2 * Real.pi) := by
  rcases angle_add_mod k x (-x) with ⟨m, hm⟩
  rw [add_neg_cancel, angle_zero, zero_add] at hm
  exact ⟨m, by linarith⟩

private theorem angle_of_dvd {p : ℕ} [NeZero p] {k : ℕ} (hk : p ∣ k) (x : ZMod p) :
    ∃ m : ℤ, angle p k x = 0 + (m : ℝ) * (2 * Real.pi) := by
  rcases hk with ⟨m, rfl⟩
  have hp : (p : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (NeZero.ne p)
  refine ⟨(m * x.val : ℕ), ?_⟩
  unfold angle; push_cast; field_simp [hp]; ring

theorem cosChar_add {p : ℕ} [NeZero p] (k : ℕ) (a b : ZMod p) :
    cosChar p k (a + b) = cosChar p k a * cosChar p k b - sinChar p k a * sinChar p k b := by
  rcases angle_add_mod k a b with ⟨m, hm⟩
  unfold cosChar sinChar; rw [← Real.cos_add, hm, Real.cos_add_int_mul_two_pi]

theorem sinChar_add {p : ℕ} [NeZero p] (k : ℕ) (a b : ZMod p) :
    sinChar p k (a + b) = sinChar p k a * cosChar p k b + cosChar p k a * sinChar p k b := by
  rcases angle_add_mod k a b with ⟨m, hm⟩
  unfold cosChar sinChar; rw [← Real.sin_add, hm, Real.sin_add_int_mul_two_pi]

theorem cosChar_neg {p : ℕ} [NeZero p] (k : ℕ) (x : ZMod p) :
    cosChar p k (-x) = cosChar p k x := by
  rcases angle_neg_mod k x with ⟨m, hm⟩
  unfold cosChar; rw [hm, Real.cos_add_int_mul_two_pi, Real.cos_neg]

theorem sinChar_neg {p : ℕ} [NeZero p] (k : ℕ) (x : ZMod p) :
    sinChar p k (-x) = -sinChar p k x := by
  rcases angle_neg_mod k x with ⟨m, hm⟩
  unfold sinChar; rw [hm, Real.sin_add_int_mul_two_pi, Real.sin_neg]

theorem cosChar_sub {p : ℕ} [NeZero p] (k : ℕ) (a b : ZMod p) :
    cosChar p k (a - b) = cosChar p k a * cosChar p k b + sinChar p k a * sinChar p k b := by
  rw [sub_eq_add_neg, cosChar_add, cosChar_neg, sinChar_neg]; ring

theorem cosChar_add_sub {p : ℕ} [NeZero p] (k : ℕ) (a b c : ZMod p) :
    cosChar p k (a + b - c) =
      (cosChar p k a * cosChar p k b - sinChar p k a * sinChar p k b) * cosChar p k c +
        (sinChar p k a * cosChar p k b + cosChar p k a * sinChar p k b) * sinChar p k c := by
  rw [cosChar_sub, cosChar_add, sinChar_add]

theorem cosChar_of_dvd {p : ℕ} [NeZero p] {k : ℕ} (hk : p ∣ k) (x : ZMod p) :
    cosChar p k x = 1 := by
  rcases angle_of_dvd hk x with ⟨m, hm⟩
  unfold cosChar; rw [hm, Real.cos_add_int_mul_two_pi, Real.cos_zero]

theorem sinChar_of_dvd {p : ℕ} [NeZero p] {k : ℕ} (hk : p ∣ k) (x : ZMod p) :
    sinChar p k x = 0 := by
  rcases angle_of_dvd hk x with ⟨m, hm⟩
  unfold sinChar; rw [hm, Real.sin_add_int_mul_two_pi, Real.sin_zero]

/-- Standard basis vector in `EuclideanSpace ℝ (Fin n)`. -/
noncomputable def stdBasis {n : ℕ} (i : Fin n) : EuclideanSpace ℝ (Fin n) :=
  (EuclideanSpace.equiv (Fin n) ℝ).symm (Pi.single i (1 : ℝ))

theorem inner_stdBasis {n : ℕ} (i : Fin n) (x : EuclideanSpace ℝ (Fin n)) :
    inner ℝ (stdBasis i) x = x.ofLp i := by
  rw [EuclideanSpace.inner_eq_star_dotProduct]
  simp [stdBasis, dotProduct, Pi.single_apply]

/-- Four-coordinate per-frequency token embedding `(c_k(a), s_k(a), c_k(b), s_k(b)) ∈ ℝ⁴`. -/
noncomputable def freqEmbed (p k : ℕ) (a b : ZMod p) : EuclideanSpace ℝ (Fin 4) :=
  (EuclideanSpace.equiv (Fin 4) ℝ).symm
    ![cosChar p k a, sinChar p k a, cosChar p k b, sinChar p k b]

/-- Two-dimensional Fourier rotation feature vector `(c_k(x), s_k(x)) ∈ ℝ²`. -/
noncomputable def rotVec (p k : ℕ) (x : ZMod p) : EuclideanSpace ℝ (Fin 2) :=
  (EuclideanSpace.equiv (Fin 2) ℝ).symm ![cosChar p k x, sinChar p k x]

noncomputable def freqW : Fin 4 → EuclideanSpace ℝ (Fin 4)
  | ⟨0, _⟩ => stdBasis 0
  | ⟨1, _⟩ => stdBasis 1
  | ⟨2, _⟩ => stdBasis 1
  | ⟨3, _⟩ => stdBasis 0

noncomputable def freqU : Fin 4 → EuclideanSpace ℝ (Fin 4)
  | ⟨0, _⟩ => stdBasis 2
  | ⟨1, _⟩ => stdBasis 3
  | ⟨2, _⟩ => stdBasis 2
  | ⟨3, _⟩ => stdBasis 3

noncomputable def freqD : Fin 4 → EuclideanSpace ℝ (Fin 2)
  | ⟨0, _⟩ => stdBasis 0
  | ⟨1, _⟩ => -stdBasis 0
  | ⟨2, _⟩ => stdBasis 1
  | ⟨3, _⟩ => stdBasis 1

/-- **Exact Per-Frequency Rank-2 Bilinear Realization:** -/
theorem freqBilinear_eq_rotVec {p : ℕ} [NeZero p] (k : ℕ) (a b : ZMod p) :
    bilinearMLP Finset.univ freqW freqU freqD (freqEmbed p k a b) = rotVec p k (a + b) := by
  ext r; fin_cases r <;>
    simp only [bilinearMLP, bilinearUnit, Fin.sum_univ_four, freqW, freqU, freqD, inner_stdBasis]
  · simp [freqEmbed, rotVec, stdBasis, cosChar_add]; ring
  · simp [freqEmbed, rotVec, stdBasis, sinChar_add]

/-- **Universal Unit-Sum GLU Exact Fourier Realization:** -/
theorem freqGLU_even_eq_rotVec {p : ℕ} [NeZero p] {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (k : ℕ) (a b : ZMod p) :
    gluMLP Finset.univ (gatedAct ψ) freqW freqU freqD (freqEmbed p k a b) +
      gluMLP Finset.univ (gatedAct ψ) freqW freqU freqD (-freqEmbed p k a b) =
    rotVec p k (a + b) := by
  rw [glu_even_eq_bilinear Finset.univ hψ freqW freqU freqD (freqEmbed p k a b)]
  exact freqBilinear_eq_rotVec k a b

/-- **SwiGLU Antipodal Readout Recovers Exact `cos(2π k (a + b - c) / p)`:** -/
theorem freqSwiGLU_even_readout_eq_cosChar {p : ℕ} [NeZero p] (k : ℕ) (a b c : ZMod p) :
    inner ℝ (rotVec p k c)
      ((∑ j : Fin 4, swigluWrite (freqW j) (freqU j) (freqD j) (freqEmbed p k a b)) +
       (∑ j : Fin 4, swigluWrite (freqW j) (freqU j) (freqD j) (-freqEmbed p k a b))) =
    cosChar p k (a + b - c) := by
  rw [swiglu_even_eq_bilinear Finset.univ freqW freqU freqD (freqEmbed p k a b),
    freqBilinear_eq_rotVec k a b, EuclideanSpace.inner_eq_star_dotProduct]
  simp [rotVec, dotProduct, Fin.sum_univ_two, cosChar_sub]

/-- Weighted Fourier modular-addition circuit logit. -/
noncomputable def fourierLogit (p : ℕ) (F : Finset ℕ) (w : ℕ → ℝ) (a b c : ZMod p) : ℝ :=
  ∑ k ∈ F, w k * cosChar p k (a + b - c)

theorem fourierLogit_eq_sum_rotVec_inner {p : ℕ} [NeZero p] (F : Finset ℕ) (w : ℕ → ℝ)
    (a b c : ZMod p) :
    fourierLogit p F w a b c =
      ∑ k ∈ F, inner ℝ (w k • rotVec p k c) (rotVec p k (a + b)) := by
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [real_inner_smul_left, EuclideanSpace.inner_eq_star_dotProduct]
  simp [rotVec, dotProduct, Fin.sum_univ_two, cosChar_sub]

/-- Complex Fourier character `e^{2π i k x / p}` on `ZMod p`. -/
noncomputable def fourierExp (p : ℕ) (k : ℕ) (x : ZMod p) : ℂ :=
  Complex.exp ((angle p k x : ℂ) * Complex.I)

theorem fourierExp_re (p k : ℕ) (x : ZMod p) : (fourierExp p k x).re = cosChar p k x :=
  Complex.exp_ofReal_mul_I_re (angle p k x)

theorem fourierExp_im (p k : ℕ) (x : ZMod p) : (fourierExp p k x).im = sinChar p k x :=
  Complex.exp_ofReal_mul_I_im (angle p k x)

theorem fourierExp_add {p : ℕ} [NeZero p] (k : ℕ) (x y : ZMod p) :
    fourierExp p k (x + y) = fourierExp p k x * fourierExp p k y := by
  apply Complex.ext
  · simp [Complex.mul_re, fourierExp_re, fourierExp_im, cosChar_add]
  · simp [Complex.mul_im, fourierExp_re, fourierExp_im, sinChar_add]; ring

theorem fourierExp_one_ne_one {p : ℕ} [NeZero p] (k : ℕ) (hk : ¬ (p ∣ k)) :
    fourierExp p k 1 ≠ 1 := by
  intro h1
  have hp_pos : 0 < p := Nat.pos_of_ne_zero (NeZero.ne p)
  have hp_gt1 : 1 < p := by
    by_contra hle; have hp1 : p = 1 := by omega
    subst hp1; exact hk (one_dvd k)
  haveI : Fact (1 < p) := ⟨hp_gt1⟩
  unfold fourierExp at h1
  rcases Complex.exp_eq_one_iff.mp h1 with ⟨n, hn⟩
  have him := congrArg Complex.im hn
  simp [Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im, Complex.I_re, Complex.I_im] at him
  unfold angle at him
  rw [ZMod.val_one p, Nat.cast_one, mul_one] at him
  have hpR : (p : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (NeZero.ne p)
  have hk_eq : (k : ℝ) = (n : ℝ) * (p : ℝ) := by
    have hdiv := congrArg (fun t => t * (p : ℝ)) him
    rw [div_mul_cancel₀ _ hpR] at hdiv
    exact mul_left_cancel₀ (mul_ne_zero two_ne_zero Real.pi_ne_zero) (by linarith)
  have hn_nn : 0 ≤ n := by
    have hp_posR : (0 : ℝ) < (p : ℝ) := Nat.cast_pos.mpr hp_pos
    have hk_nn : (0 : ℝ) ≤ (k : ℝ) := Nat.cast_nonneg k
    exact_mod_cast (by nlinarith : (0 : ℝ) ≤ (n : ℝ))
  have hk_nat : k = p * n.toNat := by
    have hcast : (k : ℝ) = ((p * n.toNat : ℕ) : ℝ) := by
      push_cast
      rw [show (n.toNat : ℝ) = (n : ℝ) by exact_mod_cast Int.toNat_of_nonneg hn_nn]
      linarith
    exact_mod_cast hcast
  exact hk ⟨n.toNat, hk_nat⟩

theorem sum_fourierExp_eq_zero {p : ℕ} [NeZero p] (k : ℕ) (hk : ¬ (p ∣ k)) :
    (∑ x : ZMod p, fourierExp p k x) = 0 := by
  let S : ℂ := ∑ x : ZMod p, fourierExp p k x
  have hshift : fourierExp p k 1 * S = S := by
    dsimp only [S]; rw [Finset.mul_sum]; simp_rw [← fourierExp_add]
    exact Fintype.sum_equiv (Equiv.addLeft (1 : ZMod p)) _ _ (fun _ => rfl)
  exact (mul_eq_zero.mp (by linear_combination hshift : (fourierExp p k 1 - 1) * S = 0)).resolve_left
    (sub_ne_zero.mpr (fourierExp_one_ne_one k hk))

theorem sum_cosChar_eq_zero {p : ℕ} [NeZero p] (k : ℕ) (hk : ¬ (p ∣ k)) :
    (∑ x : ZMod p, cosChar p k x) = 0 := by
  have h := congrArg Complex.re (sum_fourierExp_eq_zero k hk)
  rw [Complex.re_sum, Complex.zero_re] at h
  simpa only [fourierExp_re] using h

theorem sum_sinChar_eq_zero {p : ℕ} [NeZero p] (k : ℕ) :
    (∑ x : ZMod p, sinChar p k x) = 0 := by
  by_cases hk : p ∣ k
  · exact Finset.sum_eq_zero fun x _ => sinChar_of_dvd hk x
  · have h := congrArg Complex.im (sum_fourierExp_eq_zero k hk)
    rw [Complex.im_sum, Complex.zero_im] at h
    simpa only [fourierExp_im] using h

private theorem angle_add_sub_eq (p : ℕ) {k m : ℕ} (hkm : m ≤ k) (x : ZMod p) :
    angle p (k + m) x = angle p k x + angle p m x ∧
      angle p (k - m) x = angle p k x - angle p m x := by
  unfold angle; exact ⟨by push_cast; ring, by rw [Nat.cast_sub hkm]; ring⟩

private theorem sum_trig_orthogonality {p : ℕ} [NeZero p] (f : ℕ → ZMod p → ℝ)
    (hsign : ∀ a b : ℕ, b ≤ a →
      (∀ x : ZMod p, 2 * (f a x * f b x) = cosChar p (a - b) x + cosChar p (a + b) x) ∨
      (∀ x : ZMod p, 2 * (f a x * f b x) = cosChar p (a - b) x - cosChar p (a + b) x))
    {k m : ℕ} (hk0 : 0 < k) (hm0 : 0 < m) (hkp : 2 * k < p) (hmp : 2 * m < p) :
    (∑ x : ZMod p, f k x * f m x) = if k = m then (p : ℝ) / 2 else 0 := by
  have hdouble : ∀ a b : ℕ, b ≤ a → 0 < a → 0 < b → 2 * a < p → 2 * b < p →
      2 * (∑ x : ZMod p, f a x * f b x) = if a = b then (p : ℝ) else 0 := by
    intro a b hba ha0 hb0 hap hbp
    have hadd0 : (∑ x : ZMod p, cosChar p (a + b) x) = 0 :=
      sum_cosChar_eq_zero (a + b) (Nat.not_dvd_of_pos_of_lt (by omega) (by omega))
    have hsub : (∑ x : ZMod p, cosChar p (a - b) x) = if a = b then (p : ℝ) else 0 := by
      by_cases hab : a = b
      · subst hab
        simp only [Nat.sub_self, cosChar_zero_freq, Finset.sum_const, Finset.card_univ,
          ZMod.card, nsmul_eq_mul, mul_one, ↓reduceIte]
      · rw [if_neg hab]
        exact sum_cosChar_eq_zero (a - b) (Nat.not_dvd_of_pos_of_lt (by omega) (by omega))
    rw [Finset.mul_sum]
    rcases hsign a b hba with hplus | hminus
    · simp_rw [hplus, Finset.sum_add_distrib, hadd0, add_zero, hsub]
    · simp_rw [hminus, Finset.sum_sub_distrib, hadd0, sub_zero, hsub]
  rcases le_total m k with hmk | hkm
  · have h := hdouble k m hmk hk0 hm0 hkp hmp; split_ifs at h ⊢ <;> linarith
  · have h := hdouble m k hkm hm0 hk0 hmp hkp
    rw [Finset.sum_congr rfl fun _ _ => mul_comm (f k _) (f m _)]
    by_cases hEq : k = m
    · rw [if_pos hEq]; rw [if_pos hEq.symm] at h; linarith
    · rw [if_neg hEq]; rw [if_neg (Ne.symm hEq)] at h; linarith

theorem sum_cosChar_mul_cosChar {p : ℕ} [NeZero p] {k m : ℕ}
    (hk0 : 0 < k) (hm0 : 0 < m) (hkp : 2 * k < p) (hmp : 2 * m < p) :
    (∑ x : ZMod p, cosChar p k x * cosChar p m x) = if k = m then (p : ℝ) / 2 else 0 := by
  have hlaw : ∀ a b : ℕ, b ≤ a → ∀ x : ZMod p,
      2 * (cosChar p a x * cosChar p b x) = cosChar p (a - b) x + cosChar p (a + b) x := by
    intro a b hba x; rcases angle_add_sub_eq p hba x with ⟨h1, h2⟩
    unfold cosChar; rw [h1, h2, Real.cos_add, Real.cos_sub]; ring
  exact sum_trig_orthogonality (cosChar p) (fun a b hba => Or.inl (hlaw a b hba)) hk0 hm0 hkp hmp

theorem sum_sinChar_mul_sinChar {p : ℕ} [NeZero p] {k m : ℕ}
    (hk0 : 0 < k) (hm0 : 0 < m) (hkp : 2 * k < p) (hmp : 2 * m < p) :
    (∑ x : ZMod p, sinChar p k x * sinChar p m x) = if k = m then (p : ℝ) / 2 else 0 := by
  have hlaw : ∀ a b : ℕ, b ≤ a → ∀ x : ZMod p,
      2 * (sinChar p a x * sinChar p b x) = cosChar p (a - b) x - cosChar p (a + b) x := by
    intro a b hba x; rcases angle_add_sub_eq p hba x with ⟨h1, h2⟩
    unfold cosChar sinChar; rw [h1, h2, Real.cos_add, Real.cos_sub]; ring
  exact sum_trig_orthogonality (sinChar p) (fun a b hba => Or.inr (hlaw a b hba)) hk0 hm0 hkp hmp

theorem sum_cosChar_mul_sinChar {p : ℕ} [NeZero p] (k m : ℕ) :
    (∑ x : ZMod p, cosChar p k x * sinChar p m x) = 0 := by
  have hneg : (∑ x : ZMod p, cosChar p k x * sinChar p m x) =
      -(∑ x : ZMod p, cosChar p k x * sinChar p m x) := by
    rw [← Finset.sum_neg_distrib]
    exact Fintype.sum_equiv (Equiv.neg (ZMod p)) _ _ (fun x => by simp [cosChar_neg, sinChar_neg])
  linarith

theorem fourierLogit_correct (p : ℕ) (F : Finset ℕ) (w : ℕ → ℝ) (a b : ZMod p) :
    fourierLogit p F w a b (a + b) = ∑ k ∈ F, w k := by
  unfold fourierLogit; simp [sub_self, cosChar_zero]

theorem fourierLogit_sum_all_eq_zero {p : ℕ} [NeZero p] (F : Finset ℕ)
    (hF : ∀ k ∈ F, ¬ (p ∣ k)) (w : ℕ → ℝ) (a b : ZMod p) :
    (∑ c : ZMod p, fourierLogit p F w a b c) = 0 := by
  unfold fourierLogit; rw [Finset.sum_comm]
  refine Finset.sum_eq_zero fun k hk => ?_
  have hshift : (∑ c : ZMod p, cosChar p k (a + b - c)) = ∑ d : ZMod p, cosChar p k d :=
    Fintype.sum_equiv (Equiv.subLeft (a + b)) _ _ (fun _ => rfl)
  rw [← Finset.mul_sum, hshift, sum_cosChar_eq_zero k (hF k hk), mul_zero]

theorem fourierLogit_sum_wrong {p : ℕ} [NeZero p] (F : Finset ℕ)
    (hF : ∀ k ∈ F, ¬ (p ∣ k)) (w : ℕ → ℝ) (a b : ZMod p) :
    (∑ c ∈ Finset.univ.erase (a + b), fourierLogit p F w a b c) = -(∑ k ∈ F, w k) := by
  have hall := fourierLogit_sum_all_eq_zero F hF w a b
  rw [← Finset.add_sum_erase _ _ (Finset.mem_univ (a + b)), fourierLogit_correct] at hall; linarith

/-- **Exact Parseval Energy Identity for Weighted Fourier Circuits (`0 < k < p / 2`):** -/
theorem fourierLogit_parseval {p : ℕ} [NeZero p] (F : Finset ℕ)
    (hF : ∀ k ∈ F, 0 < k ∧ 2 * k < p) (w : ℕ → ℝ) (a b : ZMod p) :
    (∑ c : ZMod p, (fourierLogit p F w a b c) ^ 2) =
      ((p : ℝ) / 2) * ∑ k ∈ F, (w k) ^ 2 := by
  have hshift : (∑ c : ZMod p, (fourierLogit p F w a b c) ^ 2) =
      ∑ d : ZMod p, (∑ k ∈ F, w k * cosChar p k d) ^ 2 :=
    Fintype.sum_equiv (Equiv.subLeft (a + b)) _ _ (fun _ => rfl)
  rw [hshift]
  have hexpand : ∀ d : ZMod p, (∑ k ∈ F, w k * cosChar p k d) ^ 2 =
      ∑ k ∈ F, ∑ m ∈ F, (w k * w m) * (cosChar p k d * cosChar p m d) := fun d => by
    rw [sq, Finset.sum_mul]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun m _ => by ring
  simp_rw [hexpand]; rw [Finset.sum_comm]
  have hinner : ∀ k ∈ F,
      (∑ d : ZMod p, ∑ m ∈ F, (w k * w m) * (cosChar p k d * cosChar p m d)) =
        ((p : ℝ) / 2) * (w k) ^ 2 := by
    intro k hk; rw [Finset.sum_comm]
    have hterm : ∀ m ∈ F,
        (∑ d : ZMod p, (w k * w m) * (cosChar p k d * cosChar p m d)) =
          if k = m then ((p : ℝ) / 2) * (w k) ^ 2 else 0 := by
      intro m hm
      rw [← Finset.mul_sum,
        sum_cosChar_mul_cosChar (hF k hk).1 (hF m hm).1 (hF k hk).2 (hF m hm).2]
      by_cases hkm : k = m
      · subst hkm; simp; ring
      · simp [hkm]
    rw [Finset.sum_congr rfl hterm, Finset.sum_ite_eq F k, if_pos hk]
  rw [Finset.sum_congr rfl hinner, ← Finset.mul_sum]

theorem fourierLogit_wrong_l2_energy {p : ℕ} [NeZero p] (F : Finset ℕ)
    (hF : ∀ k ∈ F, 0 < k ∧ 2 * k < p) (w : ℕ → ℝ) (a b : ZMod p) :
    (∑ c ∈ Finset.univ.erase (a + b), (fourierLogit p F w a b c) ^ 2) =
      ((p : ℝ) / 2) * (∑ k ∈ F, (w k) ^ 2) - (∑ k ∈ F, w k) ^ 2 := by
  have hP := fourierLogit_parseval F hF w a b
  rw [← Finset.add_sum_erase _ _ (Finset.mem_univ (a + b)), fourierLogit_correct] at hP; linarith

theorem complete_spectrum_wrong_eq_neg_one {p : ℕ} [NeZero p] (a b c : ZMod p)
    (hne : c ≠ a + b) :
    fourierLogit p (Finset.Ico 1 p) (fun _ => 1) a b c = -1 := by
  let d : ZMod p := a + b - c
  have hd_ne : d ≠ 0 := sub_ne_zero.mpr (Ne.symm hne)
  have hd_pos : 0 < d.val := Nat.pos_of_ne_zero fun h => hd_ne ((ZMod.val_eq_zero d).mp h)
  have hsum0 : (∑ x : ZMod p, cosChar p d.val x) = 0 :=
    sum_cosChar_eq_zero d.val (Nat.not_dvd_of_pos_of_lt hd_pos (ZMod.val_lt d))
  let e : Fin p ≃ ZMod p :=
    { toFun := fun k => (k.1 : ZMod p)
      invFun := fun x => ⟨x.val, ZMod.val_lt x⟩
      left_inv := fun k => Fin.ext (ZMod.val_natCast_of_lt k.2)
      right_inv := fun x => ZMod.natCast_zmod_val x }
  have hbij : (∑ x : ZMod p, cosChar p d.val x) = ∑ k ∈ Finset.range p, cosChar p k d := by
    rw [← Fin.sum_univ_eq_sum_range (fun k => cosChar p k d) p]
    refine (Fintype.sum_equiv e _ _ fun k => ?_).symm
    change cosChar p k.1 d = cosChar p d.val (k.1 : ZMod p)
    rw [cosChar_val_symm, ZMod.val_natCast_of_lt k.2]
  have hp_pos : 0 < p := Nat.pos_of_ne_zero (NeZero.ne p)
  have hunion : Finset.range p = insert 0 (Finset.Ico 1 p) := by
    ext k; simp only [Finset.mem_range, Finset.mem_insert, Finset.mem_Ico]; omega
  have hsplit : (∑ k ∈ Finset.range p, cosChar p k d) =
      1 + ∑ k ∈ Finset.Ico 1 p, cosChar p k d := by
    rw [hunion, Finset.sum_insert (by simp), cosChar_zero_freq]
  have hlogit : fourierLogit p (Finset.Ico 1 p) (fun _ => 1) a b c =
      ∑ k ∈ Finset.Ico 1 p, cosChar p k d := by unfold fourierLogit; simp [d]
  linarith

theorem complete_spectrum_uniform_margin {p : ℕ} [NeZero p] (a b c : ZMod p)
    (hne : c ≠ a + b) :
    fourierLogit p (Finset.Ico 1 p) (fun _ => 1) a b (a + b) = (p : ℝ) - 1 ∧
    fourierLogit p (Finset.Ico 1 p) (fun _ => 1) a b c = -1 ∧
    fourierLogit p (Finset.Ico 1 p) (fun _ => 1) a b (a + b) -
      fourierLogit p (Finset.Ico 1 p) (fun _ => 1) a b c = (p : ℝ) := by
  have hp1 : 1 ≤ p := Nat.succ_le_of_lt (Nat.pos_of_ne_zero (NeZero.ne p))
  have hcorr : fourierLogit p (Finset.Ico 1 p) (fun _ => 1) a b (a + b) = (p : ℝ) - 1 := by
    rw [fourierLogit_correct]; simp [Nat.cast_sub hp1]
  have hwrong := complete_spectrum_wrong_eq_neg_one a b c hne
  exact ⟨hcorr, hwrong, by linarith⟩

theorem fourierLogit_wrong_variance_eq {p : ℕ} [NeZero p] (hp : 1 < p) (F : Finset ℕ)
    (hF : ∀ k ∈ F, 0 < k ∧ 2 * k < p) (w : ℕ → ℝ) (a b : ZMod p) :
    let W := ∑ k ∈ F, w k
    (∑ c ∈ Finset.univ.erase (a + b), (fourierLogit p F w a b c + W / ((p : ℝ) - 1)) ^ 2) =
      ((p : ℝ) / 2) * (∑ k ∈ F, (w k) ^ 2) - (p : ℝ) / ((p : ℝ) - 1) * W ^ 2 := by
  intro W
  have hF_nd : ∀ k ∈ F, ¬ (p ∣ k) := fun k hk =>
    Nat.not_dvd_of_pos_of_lt (hF k hk).1 (by have := (hF k hk).2; omega)
  have hsum := fourierLogit_sum_wrong F hF_nd w a b
  have hl2 := fourierLogit_wrong_l2_energy F hF w a b
  have hcard : ((Finset.univ.erase (a + b) : Finset (ZMod p)).card : ℝ) = (p : ℝ) - 1 := by
    rw [Finset.card_erase_of_mem (Finset.mem_univ _), Finset.card_univ, ZMod.card,
      Nat.cast_sub (by omega : 1 ≤ p), Nat.cast_one]
  have hp1_ne : (p : ℝ) - 1 ≠ 0 := by
    have : (1 : ℝ) < (p : ℝ) := Nat.one_lt_cast.mpr hp; linarith
  have hsq : ∀ c : ZMod p, (fourierLogit p F w a b c + W / ((p : ℝ) - 1)) ^ 2 =
      (fourierLogit p F w a b c) ^ 2 +
        2 * (W / ((p : ℝ) - 1)) * fourierLogit p F w a b c +
        (W / ((p : ℝ) - 1)) ^ 2 := fun _ => by ring
  simp_rw [hsq, Finset.sum_add_distrib, ← Finset.mul_sum, Finset.sum_const, nsmul_eq_mul]
  rw [hl2, hsum, hcard]; dsimp only [W]; field_simp [hp1_ne]; ring

theorem nyquist_complete_wrong_eq_neg_half {p m : ℕ} [NeZero p] (hp : p = 2 * m + 1)
    (hm : 0 < m) (a b c : ZMod p) (hne : c ≠ a + b) :
    fourierLogit p (Finset.Ico 1 (m + 1)) (fun _ => 1) a b c = -(1 / 2 : ℝ) := by
  have hF : ∀ k ∈ Finset.Ico 1 (m + 1), 0 < k ∧ 2 * k < p := fun k hk => by
    simp only [Finset.mem_Ico] at hk; omega
  have hvar := fourierLogit_wrong_variance_eq (by omega : 1 < p) (Finset.Ico 1 (m + 1))
    hF (fun _ => 1) a b
  have hpR : (p : ℝ) = 2 * (m : ℝ) + 1 := by exact_mod_cast hp
  have hm_ne : (m : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  have hzero : (∑ x ∈ Finset.univ.erase (a + b),
      (fourierLogit p (Finset.Ico 1 (m + 1)) (fun _ => 1) a b x + (1 / 2 : ℝ)) ^ 2) = 0 := by
    dsimp only at hvar
    have hW : (∑ _k ∈ Finset.Ico 1 (m + 1), (1 : ℝ)) = (m : ℝ) := by simp [Nat.card_Ico]
    have hW2 : (∑ _k ∈ Finset.Ico 1 (m + 1), (1 : ℝ) ^ 2) = (m : ℝ) := by simp [Nat.card_Ico]
    have hW_div : (m : ℝ) / ((p : ℝ) - 1) = (1 / 2 : ℝ) := by rw [hpR]; field_simp [hm_ne]; ring
    rw [hW, hW2, hW_div] at hvar; rw [hvar, hpR]; field_simp [hm_ne]; ring
  have hterm := (Finset.sum_eq_zero_iff_of_nonneg (fun _ _ => sq_nonneg _)).mp hzero c
    (Finset.mem_erase.mpr ⟨hne, Finset.mem_univ c⟩)
  linarith [sq_eq_zero_iff.mp hterm]

private theorem zero_sum_single_sq_le {α : Type*} [DecidableEq α] (s : Finset α)
    (y : α → ℝ) (hsum : ∑ j ∈ s, y j = 0) {j₀ : α} (hj₀ : j₀ ∈ s) (hcard : 2 ≤ s.card) :
    (y j₀) ^ 2 ≤ (((s.card : ℝ) - 1) / (s.card : ℝ)) * ∑ j ∈ s, (y j) ^ 2 := by
  have hy0 : y j₀ = -(∑ j ∈ s.erase j₀, y j) := by linarith [Finset.add_sum_erase s y hj₀]
  have hcs : (∑ j ∈ s.erase j₀, y j) ^ 2 ≤
      ((s.erase j₀).card : ℝ) * ∑ j ∈ s.erase j₀, (y j) ^ 2 := by
    simpa [nsmul_eq_mul] using Finset.sum_mul_sq_le_sq_mul_sq (s.erase j₀) (fun _ => (1 : ℝ)) y
  have hcard_er : ((s.erase j₀).card : ℝ) = (s.card : ℝ) - 1 := by
    rw [Finset.card_erase_of_mem hj₀, Nat.cast_sub (by omega : 1 ≤ s.card), Nat.cast_one]
  have hs_pos : (0 : ℝ) < (s.card : ℝ) := Nat.cast_pos.mpr (by omega)
  have hsum_sq : (∑ j ∈ s, (y j) ^ 2) = (y j₀) ^ 2 + ∑ j ∈ s.erase j₀, (y j) ^ 2 :=
    (Finset.add_sum_erase s (fun j => (y j) ^ 2) hj₀).symm
  have hmain : (y j₀) ^ 2 ≤ ((s.card : ℝ) - 1) * ∑ j ∈ s.erase j₀, (y j) ^ 2 := by
    rw [hy0, neg_sq, ← hcard_er]; exact hcs
  rw [hsum_sq, div_mul_eq_mul_div, le_div_iff₀ hs_pos]; nlinarith

theorem fourierLogit_wrong_deviation_upper {p : ℕ} [NeZero p] (hp : 2 < p) (F : Finset ℕ)
    (hF : ∀ k ∈ F, 0 < k ∧ 2 * k < p) (w : ℕ → ℝ) (a b c : ZMod p) (hne : c ≠ a + b) :
    let W := ∑ k ∈ F, w k
    (fourierLogit p F w a b c + W / ((p : ℝ) - 1)) ^ 2 ≤
      (((p : ℝ) - 2) / ((p : ℝ) - 1)) *
        (((p : ℝ) / 2) * (∑ k ∈ F, (w k) ^ 2) - (p : ℝ) / ((p : ℝ) - 1) * W ^ 2) := by
  intro W
  have hF_nd : ∀ k ∈ F, ¬ (p ∣ k) := fun k hk =>
    Nat.not_dvd_of_pos_of_lt (hF k hk).1 (by have := (hF k hk).2; omega)
  let s : Finset (ZMod p) := Finset.univ.erase (a + b)
  let y : ZMod p → ℝ := fun x => fourierLogit p F w a b x + W / ((p : ℝ) - 1)
  have hcard_s : s.card = p - 1 := by simp [s, ZMod.card]
  have hp1_ne : (p : ℝ) - 1 ≠ 0 := by
    have : (1 : ℝ) < (p : ℝ) := Nat.one_lt_cast.mpr (by omega); linarith
  have hsum_y : ∑ x ∈ s, y x = 0 := by
    dsimp only [y, s]
    rw [Finset.sum_add_distrib, fourierLogit_sum_wrong F hF_nd w a b, Finset.sum_const,
      Finset.card_erase_of_mem (Finset.mem_univ _), Finset.card_univ, ZMod.card, nsmul_eq_mul,
      Nat.cast_sub (by omega : 1 ≤ p), Nat.cast_one]
    dsimp only [W]; field_simp [hp1_ne]; ring
  have hbound := zero_sum_single_sq_le s y hsum_y (Finset.mem_erase.mpr ⟨hne, Finset.mem_univ c⟩)
    (by omega : 2 ≤ s.card)
  have hvar := fourierLogit_wrong_variance_eq (by omega : 1 < p) F hF w a b
  have hcardR : (s.card : ℝ) = (p : ℝ) - 1 := by
    rw [hcard_s, Nat.cast_sub (by omega : 1 ≤ p), Nat.cast_one]
  rw [hcardR, show (p : ℝ) - 1 - 1 = (p : ℝ) - 2 by ring] at hbound
  change (y c) ^ 2 ≤ _; rw [← hvar]; exact hbound

theorem unit_weight_wrong_variance_eq {p : ℕ} [NeZero p] (hp : 1 < p) (F : Finset ℕ)
    (hF : ∀ k ∈ F, 0 < k ∧ 2 * k < p) (a b : ZMod p) :
    (∑ c ∈ Finset.univ.erase (a + b),
        (fourierLogit p F (fun _ => 1) a b c + (F.card : ℝ) / ((p : ℝ) - 1)) ^ 2) =
      (p : ℝ) * (F.card : ℝ) * ((p : ℝ) - 1 - 2 * (F.card : ℝ)) / (2 * ((p : ℝ) - 1)) := by
  have hvar := fourierLogit_wrong_variance_eq hp F hF (fun _ => 1) a b
  have hp1_ne : (p : ℝ) - 1 ≠ 0 := by
    have : (1 : ℝ) < (p : ℝ) := Nat.one_lt_cast.mpr hp; linarith
  dsimp only at hvar
  simp only [Finset.sum_const, nsmul_eq_mul, mul_one, one_pow] at hvar
  rw [hvar]; field_simp [hp1_ne]

/-- **Exact Equiangularity Dichotomy (Complete-Spectrum Necessity):** -/
theorem equiangular_wrong_logits_iff_complete_nyquist {p : ℕ} [NeZero p] (hp : 1 < p)
    (F : Finset ℕ) (hF : ∀ k ∈ F, 0 < k ∧ 2 * k < p) (hne : F.Nonempty) (a b : ZMod p) :
    (∀ c : ZMod p, c ≠ a + b →
        fourierLogit p F (fun _ => 1) a b c = -((F.card : ℝ) / ((p : ℝ) - 1))) ↔
      2 * F.card = p - 1 := by
  have hvar := unit_weight_wrong_variance_eq hp F hF a b
  have hp_pos : (0 : ℝ) < (p : ℝ) := Nat.cast_pos.mpr (by omega)
  have hK_pos : (0 : ℝ) < (F.card : ℝ) := Nat.cast_pos.mpr hne.card_pos
  have hp1_pos : (0 : ℝ) < (p : ℝ) - 1 := by
    have : (1 : ℝ) < (p : ℝ) := Nat.one_lt_cast.mpr hp; linarith
  constructor
  · intro hunif
    have hzero : (∑ c ∈ Finset.univ.erase (a + b),
        (fourierLogit p F (fun _ => 1) a b c + (F.card : ℝ) / ((p : ℝ) - 1)) ^ 2) = 0 :=
      Finset.sum_eq_zero fun c hc => by rw [hunif c (Finset.ne_of_mem_erase hc)]; ring
    rw [hvar] at hzero
    have hnum0 := (div_eq_zero_iff.mp hzero).resolve_right (by positivity : 2 * ((p : ℝ) - 1) ≠ 0)
    have hfactor := (mul_eq_zero.mp hnum0).resolve_left (by positivity : (p : ℝ) * (F.card : ℝ) ≠ 0)
    have hcast : ((2 * F.card : ℕ) : ℝ) = ((p - 1 : ℕ) : ℝ) := by
      rw [Nat.cast_mul, Nat.cast_ofNat, Nat.cast_sub (by omega : 1 ≤ p), Nat.cast_one]; linarith
    exact_mod_cast hcast
  · intro hcomp c hne_c
    have hzero : (∑ x ∈ Finset.univ.erase (a + b),
        (fourierLogit p F (fun _ => 1) a b x + (F.card : ℝ) / ((p : ℝ) - 1)) ^ 2) = 0 := by
      rw [hvar]
      have hcast : ((2 * F.card : ℕ) : ℝ) = ((p - 1 : ℕ) : ℝ) := by exact_mod_cast hcomp
      rw [Nat.cast_mul, Nat.cast_ofNat, Nat.cast_sub (by omega : 1 ≤ p), Nat.cast_one] at hcast
      rw [show (p : ℝ) - 1 - 2 * (F.card : ℝ) = 0 by linarith, mul_zero, zero_div]
    have hterm := (Finset.sum_eq_zero_iff_of_nonneg (fun _ _ => sq_nonneg _)).mp hzero c
      (Finset.mem_erase.mpr ⟨hne_c, Finset.mem_univ c⟩)
    linarith [sq_eq_zero_iff.mp hterm]

theorem fourierLogit_sparse_wrong_lower {p : ℕ} [NeZero p] (hp : 1 < p) (F : Finset ℕ)
    (hF : ∀ k ∈ F, 0 < k ∧ 2 * k < p) (hne : F.Nonempty) (hsparse : 2 * F.card < p - 1)
    (a b : ZMod p) :
    ∃ c : ZMod p, c ≠ a + b ∧
      0 < (p : ℝ) * (F.card : ℝ) * ((p : ℝ) - 1 - 2 * (F.card : ℝ)) / (2 * ((p : ℝ) - 1) ^ 2) ∧
      (p : ℝ) * (F.card : ℝ) * ((p : ℝ) - 1 - 2 * (F.card : ℝ)) / (2 * ((p : ℝ) - 1) ^ 2) ≤
        (fourierLogit p F (fun _ => 1) a b c + (F.card : ℝ) / ((p : ℝ) - 1)) ^ 2 := by
  have hp_pos : (0 : ℝ) < (p : ℝ) := Nat.cast_pos.mpr (by omega)
  have hK_pos : (0 : ℝ) < (F.card : ℝ) := Nat.cast_pos.mpr hne.card_pos
  have hp1_pos : (0 : ℝ) < (p : ℝ) - 1 := by
    have : (1 : ℝ) < (p : ℝ) := Nat.one_lt_cast.mpr hp; linarith
  have hgap_pos : (0 : ℝ) < (p : ℝ) - 1 - 2 * (F.card : ℝ) := by
    have hlt : ((2 * F.card : ℕ) : ℝ) < ((p - 1 : ℕ) : ℝ) := Nat.cast_lt.mpr hsparse
    rw [Nat.cast_mul, Nat.cast_ofNat, Nat.cast_sub (by omega : 1 ≤ p), Nat.cast_one] at hlt
    linarith
  let floorVal : ℝ :=
    (p : ℝ) * (F.card : ℝ) * ((p : ℝ) - 1 - 2 * (F.card : ℝ)) / (2 * ((p : ℝ) - 1) ^ 2)
  have hfloor_pos : 0 < floorVal := by positivity
  by_contra hnone
  push Not at hnone
  let s : Finset (ZMod p) := Finset.univ.erase (a + b)
  have hs_ne : s.Nonempty := Finset.card_pos.mp (by simp [s, ZMod.card]; omega)
  have hlt : (∑ c ∈ s, (fourierLogit p F (fun _ => 1) a b c + (F.card : ℝ) / ((p : ℝ) - 1)) ^ 2) <
      ((p : ℝ) - 1) * floorVal := by
    have h := Finset.sum_lt_sum_of_nonempty hs_ne fun c hc =>
      hnone c (Finset.ne_of_mem_erase hc) hfloor_pos
    rw [Finset.sum_const, nsmul_eq_mul,
      show (s.card : ℝ) = (p : ℝ) - 1 by simp [s, ZMod.card, Nat.cast_sub (by omega : 1 ≤ p)]] at h
    exact h
  have hvar := unit_weight_wrong_variance_eq hp F hF a b
  have hprod : ((p : ℝ) - 1) * floorVal =
      (p : ℝ) * (F.card : ℝ) * ((p : ℝ) - 1 - 2 * (F.card : ℝ)) / (2 * ((p : ℝ) - 1)) := by
    dsimp only [floorVal]; field_simp [ne_of_gt hp1_pos]
  linarith

/-- Per-frequency classification margin fan `f_k = w_k (1 - cos(2π k (a + b - c) / p))`. -/
noncomputable def fourierMarginFan (p : ℕ) (w : ℕ → ℝ) (a b c : ZMod p) (k : ℕ) : ℝ :=
  w k * (1 - cosChar p k (a + b - c))

theorem fourierMargin_eq_fanMargin (p : ℕ) (F : Finset ℕ) (w : ℕ → ℝ) (a b c : ZMod p) :
    fourierLogit p F w a b (a + b) - fourierLogit p F w a b c =
      fanMargin F (fourierMarginFan p w a b c) := by
  rw [fourierLogit_correct]; unfold fourierLogit fanMargin fourierMarginFan
  rw [← Finset.sum_sub_distrib]; exact Finset.sum_congr rfl fun _ _ => by ring

theorem fourierMarginFan_nonneg (p : ℕ) (w : ℕ → ℝ) (a b c : ZMod p) {k : ℕ} (hw : 0 ≤ w k) :
    0 ≤ fourierMarginFan p w a b c k :=
  mul_nonneg hw (sub_nonneg.mpr (Real.cos_le_one _))

theorem fourierMargin_pos_of_prime {p : ℕ} [NeZero p] (hp : Nat.Prime p)
    (F : Finset ℕ) (w : ℕ → ℝ) (hw : ∀ k ∈ F, 0 ≤ w k)
    {k₀ : ℕ} (hk₀ : k₀ ∈ F) (hw₀ : 0 < w k₀) (hk₀_pos : 0 < k₀) (hk₀_lt : k₀ < p)
    (a b c : ZMod p) (hne : c ≠ a + b) :
    0 < fanMargin F (fourierMarginFan p w a b c) := by
  let d : ZMod p := a + b - c
  have hd_ne : d ≠ 0 := sub_ne_zero.mpr (Ne.symm hne)
  have hd_pos : 0 < d.val := Nat.pos_of_ne_zero fun h => hd_ne ((ZMod.val_eq_zero d).mp h)
  have hnd : ¬ (p ∣ k₀ * d.val) := fun hdvd => by
    rcases hp.dvd_mul.mp hdvd with h1 | h2
    · exact Nat.not_dvd_of_pos_of_lt hk₀_pos hk₀_lt h1
    · exact Nat.not_dvd_of_pos_of_lt hd_pos (ZMod.val_lt d) h2
  have hcos_lt : cosChar p k₀ d < 1 := lt_of_le_of_ne (Real.cos_le_one _) fun hcos1 => by
    haveI : Fact (1 < p) := ⟨hp.one_lt⟩
    have hangle : angle p (k₀ * d.val) 1 = angle p k₀ d := by
      unfold angle; rw [ZMod.val_one p, Nat.cast_mul, Nat.cast_one, mul_one]; ring
    have hsin0 : sinChar p k₀ d = 0 := by
      have hsq := cosChar_sq_add_sinChar_sq p k₀ d
      rw [hcos1, one_pow] at hsq; exact sq_eq_zero_iff.mp (by linarith)
    refine fourierExp_one_ne_one (k₀ * d.val) hnd (Complex.ext ?_ ?_)
    · rw [fourierExp_re, Complex.one_re]; unfold cosChar; rw [hangle]; exact hcos1
    · rw [fourierExp_im, Complex.one_im]; unfold sinChar; rw [hangle]; exact hsin0
  exact Finset.sum_pos' (fun k hk => fourierMarginFan_nonneg p w a b c (hw k hk))
    ⟨k₀, hk₀, mul_pos hw₀ (sub_pos.mpr hcos_lt)⟩

/-- **Zero-Cancellation Optimality of Positive-Weight Fourier Circuits (`CS = 1, κ = 1, r* = 1`):** -/
theorem fourier_positive_weight_zero_cancellation (p : ℕ) (F : Finset ℕ) (w : ℕ → ℝ)
    (hw : ∀ k ∈ F, 0 ≤ w k) (a b c : ZMod p)
    (hpos : 0 < fanMargin F (fourierMarginFan p w a b c)) :
    let fan := fourierMarginFan p w a b c
    classShare F fan = 1 ∧
    kappa F fan = 1 ∧
    flipRadius F fan = 1 ∧
    (∀ ε : ℝ, ε < 1 → ∀ δ : ℕ → ℝ, AdmissibleRel F fan ε δ →
      0 < fanMargin F (fun k => fan k + δ k)) := by
  intro fan
  have hnn : ∀ k ∈ F, 0 ≤ fan k := fun k hk => fourierMarginFan_nonneg p w a b c (hw k hk)
  have hkap : kappa F fan = 1 := (kappa_eq_one_iff_nonneg hpos).mpr hnn
  have hrad : flipRadius F fan = 1 := (flipRadius_eq_one_iff_nonneg hpos).mpr hnn
  have hcs : classShare F fan = 1 := by linarith [kappa_eq_two_classShare_sub_one (ne_of_gt hpos)]
  exact ⟨hcs, hkap, hrad, fun ε hε δ hadm => no_flip_of_lt_flipRadius hpos (hrad.symm ▸ hε) hadm⟩

/-- Normalized complete-Nyquist Fourier unembedding matrix `U ∈ ℝ^{(2m) × p}` (`p = 2m + 1`). -/
noncomputable def fourierUnembed (p m : ℕ) : Matrix (Fin (2 * m)) (Fin p) ℝ :=
  fun r c =>
    Real.sqrt (2 / ((p : ℝ) - 1)) *
      (if r.1 % 2 = 0 then cosChar p (r.1 / 2 + 1) (c.1 : ZMod p)
       else sinChar p (r.1 / 2 + 1) (c.1 : ZMod p))

theorem fourierUnembed_gram_apply {p m : ℕ} [NeZero p] (hp : 1 < p) (c₁ c₂ : Fin p) :
    gram (fourierUnembed p m) c₁ c₂ =
      (2 / ((p : ℝ) - 1)) *
        ∑ k ∈ Finset.Ico 1 (m + 1), cosChar p k ((c₁.1 : ZMod p) - (c₂.1 : ZMod p)) := by
  have hpos : 0 ≤ 2 / ((p : ℝ) - 1) := by
    have : (1 : ℝ) < (p : ℝ) := Nat.one_lt_cast.mpr hp; positivity
  have hsq : Real.sqrt (2 / ((p : ℝ) - 1)) * Real.sqrt (2 / ((p : ℝ) - 1)) =
      2 / ((p : ℝ) - 1) := Real.mul_self_sqrt hpos
  unfold gram fourierUnembed
  simp only [Matrix.mul_apply, Matrix.transpose_apply]
  let e2 : Fin m × Fin 2 ≃ Fin (2 * m) :=
    { toFun := fun jb => ⟨2 * jb.1.1 + jb.2.1, by omega⟩
      invFun := fun r => (⟨r.1 / 2, by omega⟩, ⟨r.1 % 2, by omega⟩)
      left_inv := fun ⟨_, _⟩ => Prod.ext (Fin.ext (by dsimp only; omega)) (Fin.ext (by dsimp only; omega))
      right_inv := fun _ => Fin.ext (by dsimp only; omega) }
  rw [← Fintype.sum_equiv e2 _ _ (fun _ => rfl), Fintype.sum_prod_type]
  have hpair : ∀ j : Fin m,
      (∑ b : Fin 2,
        Real.sqrt (2 / ((p : ℝ) - 1)) *
            (if (e2 (j, b)).1 % 2 = 0 then cosChar p ((e2 (j, b)).1 / 2 + 1) (c₁.1 : ZMod p)
             else sinChar p ((e2 (j, b)).1 / 2 + 1) (c₁.1 : ZMod p)) *
          (Real.sqrt (2 / ((p : ℝ) - 1)) *
            (if (e2 (j, b)).1 % 2 = 0 then cosChar p ((e2 (j, b)).1 / 2 + 1) (c₂.1 : ZMod p)
             else sinChar p ((e2 (j, b)).1 / 2 + 1) (c₂.1 : ZMod p)))) =
      (2 / ((p : ℝ) - 1)) * cosChar p (j.1 + 1) ((c₁.1 : ZMod p) - (c₂.1 : ZMod p)) := by
    intro j
    rw [Fin.sum_univ_two]
    dsimp only [e2, Equiv.coe_fn_mk, Fin.val_zero, Fin.val_one]
    have hev : (2 * j.1) % 2 = 0 := by omega
    have hodd : (2 * j.1 + 1) % 2 ≠ 0 := by omega
    have hd1 : (2 * j.1) / 2 = j.1 := by omega
    have hd2 : (2 * j.1 + 1) / 2 = j.1 := by omega
    simp only [add_zero, hev, hodd, ↓reduceIte, hd1, hd2, cosChar_sub]
    linear_combination
      (cosChar p (j.1 + 1) (c₁.1 : ZMod p) * cosChar p (j.1 + 1) (c₂.1 : ZMod p) +
        sinChar p (j.1 + 1) (c₁.1 : ZMod p) * sinChar p (j.1 + 1) (c₂.1 : ZMod p)) * hsq
  simp_rw [hpair, ← Finset.mul_sum]; congr 1
  rw [Fin.sum_univ_eq_sum_range (fun j => cosChar p (j + 1) ((c₁.1 : ZMod p) - (c₂.1 : ZMod p))) m]
  refine Finset.sum_bij (fun j _ => j + 1)
    (fun j hj => by simp only [Finset.mem_range] at hj; simp only [Finset.mem_Ico]; omega)
    (fun _ _ _ _ h => by omega)
    (fun k hk => by simp only [Finset.mem_Ico] at hk; exact ⟨k - 1, Finset.mem_range.mpr (by omega), by omega⟩)
    (fun _ _ => rfl)

theorem fourierUnembed_isUnitDictionary {p m : ℕ} [NeZero p] (hp : p = 2 * m + 1) (hm : 0 < m) :
    IsUnitDictionary (fourierUnembed p m) := by
  intro c
  rw [fourierUnembed_gram_apply (by omega : 1 < p) c c]
  simp only [sub_self, cosChar_zero, Finset.sum_const, Nat.card_Ico, add_tsub_cancel_right,
    nsmul_eq_mul, mul_one]
  have hpR : (p : ℝ) = 2 * (m : ℝ) + 1 := by exact_mod_cast hp
  have hm_ne : (m : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  rw [hpR]; field_simp [hm_ne]; ring

theorem fourierUnembed_gram_offdiag {p m : ℕ} [NeZero p] (hp : p = 2 * m + 1) (hm : 0 < m)
    {c₁ c₂ : Fin p} (hne : c₁ ≠ c₂) :
    gram (fourierUnembed p m) c₁ c₂ = -(1 / ((p : ℝ) - 1)) := by
  rw [fourierUnembed_gram_apply (by omega : 1 < p) c₁ c₂]
  have hneZ : (c₂.1 : ZMod p) ≠ (c₁.1 : ZMod p) + 0 := by
    rw [add_zero]; intro hEq
    have hval := congrArg ZMod.val hEq
    rw [ZMod.val_natCast_of_lt c₂.2, ZMod.val_natCast_of_lt c₁.2] at hval
    exact hne (Fin.ext hval.symm)
  have hsum : (∑ k ∈ Finset.Ico 1 (m + 1), cosChar p k ((c₁.1 : ZMod p) - (c₂.1 : ZMod p))) =
      -(1 / 2 : ℝ) := by
    have h := nyquist_complete_wrong_eq_neg_half hp hm (c₁.1 : ZMod p) 0 (c₂.1 : ZMod p) hneZ
    unfold fourierLogit at h; simpa only [one_mul, add_zero] using h
  rw [hsum]; ring

/-- **Complete-Spectrum Fourier Unembedding Is a Welch-Optimal Simplex ETF:** -/
theorem fourierUnembed_is_welch_etf {p m : ℕ} [NeZero p] (hp : p = 2 * m + 1) (hm : 0 < m) :
    frameOp (fourierUnembed p m) =
        ((p : ℝ) / ((2 * m : ℕ) : ℝ)) • (1 : Matrix (Fin (2 * m)) (Fin (2 * m)) ℝ) ∧
    ∀ c₁ c₂ : Fin p, c₁ ≠ c₂ → (gram (fourierUnembed p m) c₁ c₂) ^ 2 = welchSq (2 * m) p := by
  apply (welch_equality_iff_etf (by omega : 0 < 2 * m) (by omega : 2 * m < p)
    (fourierUnembed p m) (fourierUnembed_isUnitDictionary hp hm)).mp
  intro c₁ c₂ hne
  rw [fourierUnembed_gram_offdiag hp hm hne]
  unfold welchSq
  have hpR : (p : ℝ) = 2 * (m : ℝ) + 1 := by exact_mod_cast hp
  have hm_ne : (m : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  push_cast; rw [hpR]
  exact le_of_eq (by field_simp [hm_ne]; ring)

/-- **Farkas Zero-Leakage Preservation Wall for Complete-Spectrum Fourier Unembeddings:** -/
theorem fourierUnembed_farkas_preservation_wall {p m : ℕ} [NeZero p]
    (hp : p = 2 * m + 1) (hm : 0 < m) (a : Fin (2 * m) → ℝ) (τ : ℝ) (hτ : 0 < τ) :
    ¬ ∃ w : Fin (2 * m) → ℝ, (fourierUnembed p m).transpose.mulVec w = 0 ∧ τ ≤ a ⬝ᵥ w :=
  (etf_superposition_editability_tradeoff (by omega : 0 < 2 * m) (by omega : 2 * m < p)
    (fourierUnembed p m) (fourierUnembed_isUnitDictionary hp hm)
    (fun c₁ c₂ hne => ((fourierUnembed_is_welch_etf hp hm).2 c₁ c₂ hne).le) a τ hτ).2

end GroupFourierExactRead

end StandaloneProofs.MechanisticInterpretability.SparseSuperpositionWelchAndSAEObstructions
