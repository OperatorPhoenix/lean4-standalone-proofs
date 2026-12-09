import Mathlib

/-!
# Gated-MLP Cubic/Quintic Tensor Identifiability, Oblique & Overcomplete Khatri–Rao Jennrich Recovery, Order-`(2m+1)` Lifting & Orthogonal Jacobi (`JADE`) Multi-Slice Unmixing

A self-contained Lean 4 formalization of higher-order odd-part tensor identifiability and
unmixing for bias-free SwiGLU MLPs:

1. **Section 1 — Degree-3 Odd-Part Cubic Tensor & Single-Neuron `w_g ↔ w_u` Swap Breaking:**
   - `swigluCubicForm`, `swigluCubicForm_smul`, `swigluCubicForm_gauge_invariant`,
     `swigluCubicForm_perm_invariant`.
   - Local `t → 0` Taylor extraction: `swiglu_quad_div_sq_tendsto_bilinear`,
     `swiglu_odd_div_cube_tendsto_cubicForm`, `swiglu_residual_div_cube_tendsto_cubicForm`,
     `prenorm_swiglu_odd_div_cube_tendsto_cubicForm` (carrying the pre-norm factor `ε^{-3/2}`).
   - `swigluCubicForm_swap_eq_iff` (`w_g ↔ w_u` swap symmetry `↔ w = 0 ∨ u = 0 ∨ w = u`) and
     `bilinearOp_swap_invariant_cubicForm_breaks`.
2. **Section 2 — Tied Orthonormal `O(k) → S_k` Rigidity & Mandatory 2D `H_v = 6 I₂, T_v ≡ 0` Counterexample:**
   - `orthogonal_matrix_cubic_eq_signed_perm`,
     `cubicForm_signed_orthogonal_identifies_signed_perm`,
     `cubicForm_orthogonal_breaks_Ok_to_perm`, `cubicForm_breaks_2d_rotation_witness`,
     `swiglu_cubic_nonvacuous_witness`.
   - **Mandatory Counterexample (`degenerate_six_id_zero_cubic_counterexample`):**
     4 non-collinear `(1+, 1-)` neurons in `ℝ²` (two pairs of antipodal twins) induce the fully
     `O(2)`-symmetric degenerate quadratic operator `H_v = 6 I₂` while annihilating the cubic
     form `T_v ≡ 0` identically (and the quintic form `Q_v ≡ 0` as well).
3. **Section 3 — Oblique & Untied Two-Slice Jennrich Matrix-Pencil Recovery & Biorthogonal Projectors:**
   - `cubicSliceMat`, `jennrichDualInv`, `jennrichDualInv_right_inv`,
     `jennrich_pencil_similarity_diagonalization`, `jennrich_pencil_col_eigenvec`,
     `jennrich_oblique_eigenvec_unique_atom`.
   - Rank-1 oblique biorthogonal projectors: `jennrichAtomProj_idempotent`,
     `jennrichAtomProj_orth_sibling`, `jennrichAtomProj_sum_eq_one`,
     `jennrichAtomProj_zero_sibling_leakage`.
   - Explicit 2D oblique untied witness (`cos θ = 3/5`, `witJennrichA ≠ witJennrichB`):
     `witJennrichA_oblique_overlap`, `witJennrich_untied`, `witJennrichA_left_inv`,
     `witJennrichBt_right_inv`, `witJennrich_zero_sibling_leakage`.
4. **Section 4 — Overcomplete (`k > d_in`) Khatri–Rao Lifted Jennrich, Degree-5 Taylor Extraction & Sketched Full-Width Recovery:**
   - `khatriRao`, `khatriRao_gram_eq_hadamard`, `overcomplete_single_pencil_impossible`.
   - `liftedKhatriRaoSlice_biorthogonal_reduce`, `khatriRao_jennrich_overcomplete_unique_atom`,
     `khatriRao_subspace_jennrich_unique_atom`, `unit_self_outer_identifies_up_to_sign`,
     `untied_order3_biorthogonal_unmixing`.
   - Degree-5 odd Taylor extraction: `swigluQuinticForm`,
     `sigmoid_cubic_remainder_div_cube_tendsto`,
     `swiglu_odd_sub_cubic_div_pow5_tendsto_quinticForm`.
   - Explicit `2×` overcomplete integer witness (`d = 3, k = 6 > 3`):
     `witOvercompleteA_khatriRao_left_inv`, `overcomplete_3d_6atom_separation`.
   - Subspace sketching: `sketched_khatriRao_comm`, `khatriRao_mul_eq_kronSketch`,
     `sketched_jennrich_unique_atom`, `sketched_unmixes_full_width_factor`,
     `sketched_unmixes_full_width_row`, `swigluQuintic_hybrid_slice_eq`,
     `swigluCubic_sketched_up_slice_eq`, `even_bilinear_signed_gate_scale_identity`.
5. **Section 5 — Order-`(2m+1)` Symmetric-Power Overcomplete Lifting & Welch Coherence Criterion:**
   - `symPowerDim`, `order_2m_plus_1_strictly_beats_sym2`, `witness_d4_m3_beats_sym2`,
     `mfoldKhatriRao_gram_eq_hadamard_pow`, `order_2m_plus_1_overcomplete_rank_ceiling_impossible`,
     `card_sym_eq_symPowerDim`, `welch_coherence_mfold_gram_injective`.
6. **Section 6 — Orthogonal Jacobi Multi-Slice Tensor Unmixing (`JADE`) & Order-3 vs. Order-5 Commutativity Separation:**
   - `orthogonal_frobNormSq_invariance`, `multiSlice_diag_plus_offdiag_conservation`,
     `joint_diag_contrast_upper_bound`, `eq_diagonal_of_offDiagLoss_eq_zero`,
     `joint_diag_unique_signed_perm`, `orthogonal_perturbation_offdiag_bound`,
     `givens2_orthogonal`, `givens2_diag_contrast_gain`.
   - Order-3 shared-gate obstruction vs. Order-5 gate-only rescue:
     `noncommuting_slices_positive_offdiag_loss`, `shared_gate_and_slices_noncommuting`,
     `shared_gate_order3_impossible_orthogonal_unmix`,
     `order5_whitened_khatriRao_slices_commute`, `order5_whitened_khatriRao_zero_offdiag`.

## Prior Art & Attribution

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **C. G. Khatri & C. Radhakrishna Rao**, "Solutions to some functional equations and their
    applications to characterization of probability distributions," *Sankhyā: The Indian Journal
    of Statistics, Series A* 30(2):167–180, 1968 (Khatri–Rao product and Gram–Hadamard identity).
  - **Richard A. Harshman**, "Foundations of the PARAFAC procedure: Models and conditions for
    an 'explanatory' multi-modal factor analysis," *UCLA Working Papers in Phonetics* 16:1–84,
    1970 (credits Robert Jennrich for the two-slice matrix-pencil algorithm).
  - **Lieven De Lathauwer**, "A link between the canonical decomposition in multilinear algebra
    and simultaneous matrix diagonalization," *SIAM J. Matrix Anal. Appl. (SIMAX)* 28(3):642–666,
    2006 (overcomplete Khatri–Rao lifting).
  - **Animashree Anandkumar, Rong Ge, Daniel Hsu, Sham M. Kakade & Matus Telgarsky**, "Tensor
    Decompositions for Learning Latent Variable Models," *JMLR* 15:2773–2832, 2014.
  - **Jean-François Cardoso & Antoine Souloumiac**, "Blind beamforming for non-Gaussian signals,"
    *IEE Proceedings-F* 140(6):362–370, 1993 (`JADE` simultaneous orthogonal diagonalization).
  - **Angelika Bunse-Gerstner, Ralph Byers & Volker Mehrmann**, "Numerical methods for
    simultaneous diagonalization," *SIMAX* 14(4):927–949, 1993.
  - **Volodymyr Kuleshov, Arun Tejasvi Chaganty & Percy Liang**, "Tensor Factorization via
    Matrix Factorization," *AISTATS 2015*, JMLR W&CP 38:507–516.
  - **Noam Shazeer**, "GLU Variants Improve Transformer," arXiv:2002.05202, 2020;
    **Michael T. Pearce, Thomas Dooms, Alice Rigg, Jose M. Oramas & Lee Sharkey**, "Bilinear
    MLPs enable weight-based mechanistic interpretability," *ICLR 2025*.

## Scope & Non-Claims

- **Mandatory Counterexample 2 — Degenerate quadratic eigenspaces are *not* automatically split
  by the degree-3 cubic tensor (`H_v = 6 I₂, T_v ≡ 0`):** Adding antipodal twins `(-w₁, -u₁)`
  and `(-w₂, -u₂)` to `(w₁, u₁) = ((2, 1), (2, -1))` and `(w₂, u₂) = ((1, 2), (-1, 2))` (all
  with `⟨v, d_j⟩ = 1`) doubles the symmetric quadratic operator to `H_v = 6 I₂` (full `O(2)`
  rotational symmetry) while canceling the degree-3 cubic form
  `T_v(x) = (1/4) ∑ ⟨v, d_j⟩ ⟨w_j, x⟩² ⟨u_j, x⟩ ≡ 0` identically
  (`degenerate_six_id_zero_cubic_counterexample`). Therefore
  `cubicForm_orthogonal_breaks_Ok_to_perm` strictly requires its stated hypothesis of tied
  collinear orthonormal weights `w_i = u_i = e_i` with equal nonzero readout `λ`.
- **Single-neuron swap-break scope:** `swigluCubicForm_swap_eq_iff` holds for a single neuron;
  in multi-neuron sums, cross-neuron symmetry can restore `w ↔ u` invariance.
- **Local-at-origin Taylor scope:** `swiglu_odd_div_cube_tendsto_cubicForm`,
  `prenorm_swiglu_odd_div_cube_tendsto_cubicForm`, and
  `swiglu_odd_sub_cubic_div_pow5_tendsto_quinticForm` are local `t → 0` limits (not global
  identities at large activation norms).
- **Rank ceilings:** Two-slice Jennrich requires `k ≤ min(d_in, d_out)`
  (`overcomplete_single_pencil_impossible` proves impossibility for `k > d_in`); degree-5
  Khatri–Rao requires `k ≤ d_in (d_in + 1) / 2` with full Khatri–Rao column rank; order-`(2m+1)`
  lifting requires `k ≤ C(d + m - 1, m)` (`order_2m_plus_1_overcomplete_rank_ceiling_impossible`).
- **Simultaneous diagonalization & whitening scope:** `joint_diag_unique_signed_perm` requires
  pairwise-distinct `p`-slice eigenvalue signatures and exact `offDiagLoss = 0`; Order-5 rescue
  requires a whitening matrix `W` with `W * khatriRao A A = U ∈ O(r)`.
-/

set_option autoImplicit false

namespace StandaloneProofs.MechanisticInterpretability.GatedMLPCubicTensorAndOvercompleteJennrichRecovery

open scoped BigOperators Matrix
open Finset Filter Topology Matrix

noncomputable section

/-! ## Standalone Helpers (Unit-Sum Sigmoid, GLU Block, Even-Bilinear Operator & Pre-Norm) -/

section StandaloneBase

def UnitSumGate (ψ : ℝ → ℝ) : Prop := ∀ z : ℝ, ψ z + ψ (-z) = 1
def gatedAct (ψ : ℝ → ℝ) (z : ℝ) : ℝ := z * ψ z
def oddGateFactor (ψ : ℝ → ℝ) (z : ℝ) : ℝ := 2 * ψ z - 1
def sigmoid (z : ℝ) : ℝ := (1 + Real.exp (-z))⁻¹

theorem unitSumGate_sigmoid : UnitSumGate sigmoid := by
  intro z; unfold sigmoid; rw [neg_neg, Real.exp_neg]
  have he : Real.exp z ≠ 0 := Real.exp_ne_zero z
  have h1 : 1 + Real.exp z ≠ 0 := by positivity
  have h2 : 1 + (Real.exp z)⁻¹ ≠ 0 := by positivity
  field_simp; ring

private theorem unitSumGate_zero {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ) : ψ 0 = 1 / 2 := by
  have h := hψ 0; rw [neg_zero] at h; linarith

variable {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

def gluWrite (act : ℝ → ℝ) (w u d : E) (x : E) : E := (act (inner ℝ w x) * inner ℝ u x) • d
def gluMLP (s : Finset J) (act : ℝ → ℝ) (w u d : J → E) (x : E) : E :=
  ∑ j ∈ s, gluWrite act (w j) (u j) (d j) x
def bilinearUnit (w u d : E) (x : E) : E := (inner ℝ w x * inner ℝ u x) • d
def bilinearMLP (s : Finset J) (w u d : J → E) (x : E) : E :=
  ∑ j ∈ s, bilinearUnit (w j) (u j) (d j) x

/-- Symmetric even-bilinear operator `H_v(x) = (1/2) ∑ ⟨v, d_j⟩ (⟨w_j, x⟩ u_j + ⟨u_j, x⟩ w_j)`. -/
def bilinearOp (s : Finset J) (w u d : J → E) (v : E) : E →ₗ[ℝ] E :=
  ∑ j ∈ s, (inner ℝ v (d j) / 2) •
    ((innerSL ℝ (w j)).toLinearMap.smulRight (u j) +
      (innerSL ℝ (u j)).toLinearMap.smulRight (w j))

theorem bilinearOp_apply (s : Finset J) (w u d : J → E) (v x : E) :
    bilinearOp s w u d v x =
      ∑ j ∈ s, (inner ℝ v (d j) / 2) • (inner ℝ (w j) x • u j + inner ℝ (u j) x • w j) := by
  simp [bilinearOp, LinearMap.sum_apply, LinearMap.smul_apply, LinearMap.add_apply,
    LinearMap.smulRight_apply]

theorem bilinearOp_swap_w_u (s : Finset J) (w u d : J → E) (v : E) :
    bilinearOp s w u d v = bilinearOp s u w d v := by
  ext x; rw [bilinearOp_apply, bilinearOp_apply]
  exact Finset.sum_congr rfl fun j _ => by rw [add_comm]

theorem inner_bilinearMLP_eq_bilinearOp (s : Finset J) (w u d : J → E) (v x : E) :
    inner ℝ v (bilinearMLP s w u d x) = inner ℝ x (bilinearOp s w u d v x) := by
  unfold bilinearMLP bilinearUnit
  rw [bilinearOp_apply, inner_sum, inner_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_right, real_inner_smul_right, inner_add_right,
    real_inner_smul_right, real_inner_smul_right,
    real_inner_comm (u j) x, real_inner_comm (w j) x]; ring

private theorem inner_glu_even_eq_bilinearOp (s : Finset J) {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (w u d : J → E) (v x : E) :
    inner ℝ v (gluMLP s (gatedAct ψ) w u d x + gluMLP s (gatedAct ψ) w u d (-x)) =
      inner ℝ x (bilinearOp s w u d v x) := by
  rw [← inner_bilinearMLP_eq_bilinearOp]
  unfold gluMLP gluWrite gatedAct bilinearMLP bilinearUnit
  rw [← Finset.sum_add_distrib]
  congr 1; refine Finset.sum_congr rfl fun j _ => ?_
  rw [inner_neg_right, inner_neg_right, ← add_smul]
  congr 1; linear_combination (inner ℝ (w j) x * inner ℝ (u j) x) * hψ (inner ℝ (w j) x)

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

def normScale (D eps : ℝ) (z : E) : ℝ := Real.sqrt (eps + ‖z‖ ^ 2 / D)
def prenormVec (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (x : E) : E :=
  Γ ((normScale D eps (C x))⁻¹ • C x)
def prenormGLUResidual (D eps : ℝ) (C Γ : E →ₗ[ℝ] E) (s : Finset J)
    (act : ℝ → ℝ) (w u d : J → E) (x : E) : E :=
  x + gluMLP s act w u d (prenormVec D eps C Γ x)

def IsIndefiniteOn (H : E →ₗ[ℝ] E) (W : Submodule ℝ E) : Prop :=
  (∃ z ∈ W, 0 < inner ℝ z (H z)) ∧ (∃ z ∈ W, inner ℝ z (H z) < 0)

end StandaloneBase

/-! ## Section 1: Degree-3 Odd-Part Cubic Tensor & Single-Neuron `w_g ↔ w_u` Swap Breaking -/

section CubicTensor

variable {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Asymmetric degree-3 odd-part scalar cubic form of a bias-free SwiGLU MLP along readout `v`:
`T_v(x) = (1/4) ∑_{j ∈ s} ⟨v, d_j⟩ ⟨w_j, x⟩² ⟨u_j, x⟩`. -/
def swigluCubicForm (s : Finset J) (w u d : J → E) (v x : E) : ℝ :=
  (1 / 4 : ℝ) * ∑ j ∈ s, inner ℝ v (d j) * (inner ℝ (w j) x) ^ 2 * inner ℝ (u j) x

theorem swigluCubicForm_smul (s : Finset J) (w u d : J → E) (v x : E) (α : ℝ) :
    swigluCubicForm s w u d v (α • x) = α ^ 3 * swigluCubicForm s w u d v x := by
  unfold swigluCubicForm
  rw [← mul_assoc, mul_comm (α ^ 3) (1 / 4 : ℝ), mul_assoc]
  congr 1; rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_right, real_inner_smul_right]; ring

theorem swigluCubicForm_gauge_invariant (s : Finset J) (w u d : J → E) (α : J → ℝ)
    (hα : ∀ j ∈ s, α j ≠ 0) (v x : E) :
    swigluCubicForm s w (fun j => α j • u j) (fun j => (α j)⁻¹ • d j) v x =
      swigluCubicForm s w u d v x := by
  unfold swigluCubicForm; congr 1
  refine Finset.sum_congr rfl fun j hj => ?_
  rw [real_inner_smul_right, real_inner_smul_left]; field_simp [hα j hj]

theorem swigluCubicForm_perm_invariant [Fintype J] (w u d : J → E) (σ : Equiv.Perm J) (v x : E) :
    swigluCubicForm Finset.univ (w ∘ σ) (u ∘ σ) (d ∘ σ) v x =
      swigluCubicForm Finset.univ w u d v x := by
  unfold swigluCubicForm; congr 1
  exact Equiv.sum_comp σ (fun j => inner ℝ v (d j) * (inner ℝ (w j) x) ^ 2 * inner ℝ (u j) x)

theorem hasDerivAt_sigmoid (z : ℝ) : HasDerivAt sigmoid (sigmoid z * (1 - sigmoid z)) z := by
  have hden : 0 < 1 + Real.exp (-z) := by positivity
  have h1 : HasDerivAt (fun t : ℝ => 1 + Real.exp (-t)) (-Real.exp (-z)) z := by
    simpa [mul_neg_one] using ((Real.hasDerivAt_exp (-z)).comp z (hasDerivAt_id z).neg).const_add 1
  have hinv := h1.inv hden.ne'
  rwa [show -(-Real.exp (-z)) / (1 + Real.exp (-z)) ^ 2 = sigmoid z * (1 - sigmoid z) by
    unfold sigmoid; field_simp [hden.ne']; ring] at hinv

theorem hasDerivAt_sigmoid_zero : HasDerivAt sigmoid (1 / 4 : ℝ) 0 := by
  have h := hasDerivAt_sigmoid 0
  rw [unitSumGate_zero unitSumGate_sigmoid] at h
  convert h using 1; norm_num

/-- **Local quadratic limit extraction (`g(t) / t² → (1/2) ⟨x, H_v x⟩`).** -/
theorem swiglu_quad_div_sq_tendsto_bilinear (s : Finset J) (w u d : J → E) (v x : E) :
    Tendsto
      (fun t : ℝ => inner ℝ v (gluMLP s (gatedAct sigmoid) w u d (t • x)) / t ^ 2)
      (nhdsWithin 0 ({0} : Set ℝ)ᶜ)
      (nhds ((1 / 2 : ℝ) * inner ℝ x (bilinearOp s w u d v x))) := by
  have htarget : (1 / 2 : ℝ) * inner ℝ x (bilinearOp s w u d v x) =
      ∑ j ∈ s, inner ℝ v (d j) * (inner ℝ (w j) x * inner ℝ (u j) x) *
        sigmoid (0 * inner ℝ (w j) x) := by
    rw [← inner_bilinearMLP_eq_bilinearOp]
    unfold bilinearMLP bilinearUnit
    rw [inner_sum, Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [real_inner_smul_right, zero_mul, unitSumGate_zero unitSumGate_sigmoid]; ring
  rw [htarget]
  have hsig_cont : Continuous sigmoid :=
    continuous_iff_continuousAt.mpr fun z => (hasDerivAt_sigmoid z).continuousAt
  refine (tendsto_finsetSum s fun j _ => tendsto_const_nhds.mul
    ((hsig_cont.comp (continuous_id.mul continuous_const)).continuousAt.tendsto.mono_left
      nhdsWithin_le_nhds)).congr' ?_
  filter_upwards [self_mem_nhdsWithin] with t ht
  unfold gluMLP gluWrite gatedAct
  rw [inner_sum, Finset.sum_div]
  refine Finset.sum_congr rfl fun j _ => ?_
  dsimp only [Function.comp_apply, Pi.mul_apply, id_eq]
  have ht0 : t ≠ 0 := ht
  rw [real_inner_smul_right, real_inner_smul_right, real_inner_smul_right, mul_comm t]
  field_simp [ht0]

/-- **Local cubic-tensor extraction from the SwiGLU odd part (`g_odd(t) / t³ → T_v(x)`).** -/
theorem swiglu_odd_div_cube_tendsto_cubicForm (s : Finset J) (w u d : J → E) (v x : E) :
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

/-- **Residual local Taylor extraction (`(g(t) - (1/2) t² Q(x)) / t³ → T_v(x)`).** -/
theorem swiglu_residual_div_cube_tendsto_cubicForm (s : Finset J) (w u d : J → E) (v x : E) :
    Tendsto
      (fun t : ℝ =>
        (inner ℝ v (gluMLP s (gatedAct sigmoid) w u d (t • x)) -
          (1 / 2 : ℝ) * t ^ 2 * inner ℝ x (bilinearOp s w u d v x)) / t ^ 3)
      (nhdsWithin 0 ({0} : Set ℝ)ᶜ)
      (nhds (swigluCubicForm s w u d v x)) := by
  refine (swiglu_odd_div_cube_tendsto_cubicForm s w u d v x).congr fun t => ?_
  have heven := inner_glu_even_eq_bilinearOp s unitSumGate_sigmoid w u d v (t • x)
  rw [map_smul, real_inner_smul_left, real_inner_smul_right, inner_add_right] at heven
  rw [inner_sub_right]
  congr 1; linarith

/-- **Local cubic extraction through a bias-free Pre-Norm residual SwiGLU block**
(carries exact pre-norm factor `ε^{-3/2} = (Real.sqrt eps)⁻¹ ^ 3`). -/
theorem prenorm_swiglu_odd_div_cube_tendsto_cubicForm {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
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
    dsimp only [r, normScale]; exact inv_pos.mpr (Real.sqrt_pos.mpr (by positivity))
  have hpre_smul : ∀ t : ℝ, prenormVec D eps C Γ (t • x) = (t * r t) • Γ (C x) := fun t => by
    unfold prenormVec; dsimp only [r]
    rw [map_smul, map_smul, map_smul, smul_smul, mul_comm t]
  have hpre_neg : ∀ t : ℝ, prenormVec D eps C Γ (-(t • x)) = -((t * r t) • Γ (C x)) := fun t => by
    rw [← hpre_smul t]; unfold prenormVec normScale; rw [map_neg, norm_neg, smul_neg, map_neg]
  have hr_tend : Tendsto r (nhdsWithin 0 ({0} : Set ℝ)ᶜ) (nhds (Real.sqrt eps)⁻¹) := by
    have hcont : Continuous r := by
      dsimp only [r, normScale]
      have harg : Continuous fun t : ℝ => eps + ‖C (t • x)‖ ^ 2 / D := by
        have heq : (fun t : ℝ => eps + ‖C (t • x)‖ ^ 2 / D) = fun t : ℝ => eps + ‖t • C x‖ ^ 2 / D :=
          funext fun t => by rw [map_smul]
        rw [heq]
        exact continuous_const.add ((((continuous_id.smul continuous_const).norm).pow 2).div_const D)
      exact (Real.continuous_sqrt.comp harg).inv₀ fun t => (Real.sqrt_pos.mpr (by positivity)).ne'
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
  dsimp only [Function.comp_apply]; unfold prenormGLUResidual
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

/-- **Single-neuron `w_g ↔ w_u` swap-breaking characterization (`↔`):**
for `⟨v, d⟩ ≠ 0`, `swigluCubicForm` is swap-invariant iff `w = 0 ∨ u = 0 ∨ w = u`. -/
theorem swigluCubicForm_swap_eq_iff {w u d v : E} (hc : inner ℝ v d ≠ 0) :
    (∀ x : E,
      swigluCubicForm ({()} : Finset Unit) (fun _ => w) (fun _ => u) (fun _ => d) v x =
      swigluCubicForm ({()} : Finset Unit) (fun _ => u) (fun _ => w) (fun _ => d) v x) ↔
    w = 0 ∨ u = 0 ∨ w = u := by
  constructor
  · intro hEq; by_contra hnot; push Not at hnot
    obtain ⟨hw0, hu0, hwu⟩ := hnot
    have hdiff_zero : ∀ x : E, inner ℝ w x * inner ℝ u x * (inner ℝ w x - inner ℝ u x) = 0 := by
      intro x; have hx := hEq x; simp only [swigluCubicForm, Finset.sum_singleton] at hx
      exact (mul_eq_zero.mp (show (1 / 4 : ℝ) * inner ℝ v d *
        (inner ℝ w x * inner ℝ u x * (inner ℝ w x - inner ℝ u x)) = 0 by linarith)).resolve_left
        (mul_ne_zero (by norm_num) hc)
    by_cases hcol : ∃ t : ℝ, w = t • u
    · obtain ⟨t, rfl⟩ := hcol
      have ht0 : t ≠ 0 := fun h => hw0 (by rw [h, zero_smul])
      have ht1 : t ≠ 1 := fun h => hwu (by rw [h, one_smul])
      have hval := hdiff_zero u
      rw [real_inner_smul_left, real_inner_self_eq_norm_sq] at hval
      exact mul_ne_zero (mul_ne_zero ht0 (sub_ne_zero.mpr ht1))
        (pow_ne_zero 3 (sq_pos_of_pos (norm_pos_iff.mpr hu0)).ne') (by linarith)
    · have hwn : 0 < ‖w‖ := norm_pos_iff.mpr hw0
      let p : E := u - (inner ℝ u w / ‖w‖ ^ 2) • w
      have hp_ne : p ≠ 0 := fun hp0 => by
        let c : ℝ := inner ℝ u w / ‖w‖ ^ 2
        have hu_eq : u = c • w := sub_eq_zero.mp hp0
        have hcne : c ≠ 0 := fun h0 => hu0 (by rw [hu_eq, h0, zero_smul])
        exact hcol ⟨c⁻¹, by rw [hu_eq, smul_smul, inv_mul_cancel₀ hcne, one_smul]⟩
      have hpn : 0 < ‖p‖ := norm_pos_iff.mpr hp_ne
      have hwp : inner ℝ w p = 0 := by
        simp only [p, inner_sub_right, real_inner_smul_right, real_inner_self_eq_norm_sq,
          real_inner_comm u w]; field_simp [hwn.ne']; ring
      have hup : inner ℝ u p = ‖p‖ ^ 2 := by
        have hdecomp : u = p + (inner ℝ u w / ‖w‖ ^ 2) • w := by dsimp only [p]; abel
        rw [hdecomp, inner_add_left, real_inner_self_eq_norm_sq, real_inner_smul_left, hwp,
          mul_zero, add_zero]
      let x : E := w + ((2 * ‖w‖ ^ 2 - inner ℝ u w) / ‖p‖ ^ 2) • p
      have hwx : inner ℝ w x = ‖w‖ ^ 2 := by
        simp only [x, inner_add_right, real_inner_self_eq_norm_sq, real_inner_smul_right, hwp,
          mul_zero, add_zero]
      have hux : inner ℝ u x = 2 * ‖w‖ ^ 2 := by
        simp only [x, inner_add_right, real_inner_smul_right, hup]; field_simp [hpn.ne']; ring
      have hval := hdiff_zero x; rw [hwx, hux] at hval
      nlinarith [sq_pos_of_pos hwn, sq_pos_of_pos (sq_pos_of_pos hwn)]
  · rintro (rfl | rfl | rfl) x <;> unfold swigluCubicForm <;> simp

/-- **Single-neuron `w_g ↔ w_u` separation theorem:** `bilinearOp` is swap-invariant while
`swigluCubicForm` strictly distinguishes `(w, u)` from `(u, w)`. -/
theorem bilinearOp_swap_invariant_cubicForm_breaks {w u d v : E}
    (hc : inner ℝ v d ≠ 0) (hw : w ≠ 0) (hu : u ≠ 0) (hwu : w ≠ u) :
    bilinearOp ({()} : Finset Unit) (fun _ => w) (fun _ => u) (fun _ => d) v =
      bilinearOp ({()} : Finset Unit) (fun _ => u) (fun _ => w) (fun _ => d) v ∧
    ∃ x : E,
      swigluCubicForm ({()} : Finset Unit) (fun _ => w) (fun _ => u) (fun _ => d) v x ≠
      swigluCubicForm ({()} : Finset Unit) (fun _ => u) (fun _ => w) (fun _ => d) v x := by
  refine ⟨bilinearOp_swap_w_u _ _ _ _ _, ?_⟩
  by_contra hno; push Not at hno
  rcases (swigluCubicForm_swap_eq_iff hc).mp hno with rfl | rfl | rfl <;> contradiction

end CubicTensor

/-! ## Section 2: Tied Orthonormal `O(k) → S_k` Rigidity & Mandatory 2D `H_v = 6 I₂, T_v ≡ 0` Counterexample -/

section OrthogonalDegeneracyBreaking

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- **Orthogonal signed-permutation rigidity lemma (`O(k) → signed permutations`).** -/
theorem orthogonal_matrix_cubic_eq_signed_perm {k : ℕ}
    (Q : Matrix.orthogonalGroup (Fin k) ℝ)
    (s s' : Fin k → ℝ)
    (hs : ∀ i : Fin k, s i = 1 ∨ s i = -1)
    (hs' : ∀ i : Fin k, s' i = 1 ∨ s' i = -1)
    (hcubic : ∀ j : Fin k, ∑ i : Fin k, s' i * (Q.1 i j) ^ 3 = s j) :
    ∃ π : Equiv.Perm (Fin k),
      (∀ i : Fin k, (Q.1 i (π i) = 1 ∨ Q.1 i (π i) = -1) ∧
        (∀ j : Fin k, j ≠ π i → Q.1 i j = 0) ∧
        s' i * Q.1 i (π i) = s (π i)) := by
  have hQQt : Q.1 * Q.1ᵀ = 1 := by
    simpa [Matrix.star_eq_conjTranspose, Matrix.conjTranspose_eq_transpose_of_trivial] using
      (Unitary.mem_iff.mp Q.2).2
  have hQtQ : Q.1ᵀ * Q.1 = 1 := by
    simpa [Matrix.star_eq_conjTranspose, Matrix.conjTranspose_eq_transpose_of_trivial] using
      (Unitary.mem_iff.mp Q.2).1
  have hcol_sq : ∀ j, ∑ i : Fin k, (Q.1 i j) ^ 2 = 1 := fun j => by
    have h := congrFun (congrFun hQtQ j) j
    simp only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply_eq] at h
    simpa only [sq] using h
  have hrow_sq : ∀ i, ∑ j : Fin k, (Q.1 i j) ^ 2 = 1 := fun i => by
    have h := congrFun (congrFun hQQt i) i
    simp only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply_eq] at h
    simpa only [sq] using h
  have habs_s : ∀ i, |s i| = 1 := fun i => by rcases hs i with h | h <;> simp [h]
  have habs_s' : ∀ i, |s' i| = 1 := fun i => by rcases hs' i with h | h <;> simp [h]
  have hentry_abs_le1 : ∀ i j, |Q.1 i j| ≤ 1 := fun i j => by
    have hle : (Q.1 i j) ^ 2 ≤ 1 := hcol_sq j ▸
      Finset.single_le_sum (fun i' _ => sq_nonneg (Q.1 i' j)) (Finset.mem_univ i)
    rw [← sq_abs] at hle; nlinarith [abs_nonneg (Q.1 i j)]
  have hentry_zero_or_one : ∀ i j, Q.1 i j = 0 ∨ |Q.1 i j| = 1 := fun i j => by
    have htri : (1 : ℝ) ≤ ∑ i' : Fin k, |Q.1 i' j| ^ 3 := by
      calc (1 : ℝ) = |∑ i' : Fin k, s' i' * (Q.1 i' j) ^ 3| := by rw [hcubic j, habs_s j]
        _ ≤ ∑ i' : Fin k, |s' i' * (Q.1 i' j) ^ 3| := Finset.abs_sum_le_sum_abs _ _
        _ = ∑ i' : Fin k, |Q.1 i' j| ^ 3 :=
          Finset.sum_congr rfl fun i' _ => by rw [abs_mul, habs_s' i', one_mul, abs_pow]
    have hterm_nn : ∀ i', 0 ≤ (Q.1 i' j) ^ 2 - |Q.1 i' j| ^ 3 := fun i' => by
      rw [← sq_abs]; nlinarith [hentry_abs_le1 i' j, abs_nonneg (Q.1 i' j), sq_nonneg |Q.1 i' j|]
    have hsum_zero : ∑ i' : Fin k, ((Q.1 i' j) ^ 2 - |Q.1 i' j| ^ 3) = 0 :=
      le_antisymm (by rw [Finset.sum_sub_distrib, hcol_sq j]; linarith)
        (Finset.sum_nonneg fun i' _ => hterm_nn i')
    have hzero := (Finset.sum_eq_zero_iff_of_nonneg (fun i' _ => hterm_nn i')).mp
      hsum_zero i (Finset.mem_univ i)
    rw [← sq_abs] at hzero
    rcases mul_eq_zero.mp (show |Q.1 i j| ^ 2 * (1 - |Q.1 i j|) = 0 by linarith) with h0 | h1
    · exact Or.inl (abs_eq_zero.mp (sq_eq_zero_iff.mp h0))
    · exact Or.inr (by linarith)
  have hrow_unique : ∀ i, ∃! j, |Q.1 i j| = 1 := fun i => by
    obtain ⟨j₀, hj₀⟩ : ∃ j, |Q.1 i j| = 1 := by
      by_contra hno; push Not at hno
      have h0 : ∑ j : Fin k, (Q.1 i j) ^ 2 = 0 := Finset.sum_eq_zero fun j _ => by
        rw [(hentry_zero_or_one i j).resolve_right (hno j)]; norm_num
      linarith [hrow_sq i]
    refine ⟨j₀, hj₀, fun j hj => by_contra fun hne => ?_⟩
    have hle := Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ ({j₀, j} : Finset _))
      (fun j' _ _ => sq_nonneg (Q.1 i j'))
    rw [Finset.sum_pair (Ne.symm hne), ← sq_abs (Q.1 i j₀), ← sq_abs (Q.1 i j), hj₀, hj] at hle
    linarith [hrow_sq i]
  choose f hf_one hf_uniq using hrow_unique
  have hf_inj : Function.Injective f := fun i₁ i₂ hEq => by_contra fun hne => by
    have hle := Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ ({i₁, i₂} : Finset _))
      (fun i' _ _ => sq_nonneg (Q.1 i' (f i₁)))
    rw [Finset.sum_pair hne, ← sq_abs (Q.1 i₁ (f i₁)), ← sq_abs (Q.1 i₂ (f i₁)), hf_one i₁, hEq, hf_one i₂] at hle
    linarith [hcol_sq (f i₂)]
  let π : Equiv.Perm (Fin k) := Equiv.ofBijective f (Finite.injective_iff_bijective.mp hf_inj)
  refine ⟨π, fun i => ?_⟩
  have hpm : Q.1 i (π i) = 1 ∨ Q.1 i (π i) = -1 := abs_eq (by norm_num : (0 : ℝ) ≤ 1) |>.mp (hf_one i)
  have hother : ∀ j, j ≠ π i → Q.1 i j = 0 := fun j hj =>
    (hentry_zero_or_one i j).resolve_right fun h1 => hj (hf_uniq i j h1)
  have hsign : s' i * Q.1 i (π i) = s (π i) := by
    have hc := hcubic (π i)
    rw [Finset.sum_eq_single i] at hc
    · have hcube : (Q.1 i (π i)) ^ 3 = Q.1 i (π i) := by rcases hpm with h | h <;> rw [h] <;> norm_num
      rwa [hcube] at hc
    · intro i' _ hi'
      have h0 : Q.1 i' (π i) = 0 := (hentry_zero_or_one i' (π i)).resolve_right fun h1 =>
        hi' (π.injective (hf_uniq i' (π i) h1).symm)
      rw [h0]; ring
    · intro hi; exact absurd (Finset.mem_univ i) hi
  exact ⟨hpm, hother, hsign⟩

/-- **Signed tied-collinear `O(k)` identifiability (`S_k ⋉ {±1}^k`).** -/
theorem cubicForm_signed_orthogonal_identifies_signed_perm {k : ℕ}
    (e : Fin k → E) (he : Orthonormal ℝ e)
    (Q : Matrix.orthogonalGroup (Fin k) ℝ)
    (d d' : Fin k → E) (s s' : Fin k → ℝ) (v : E) {lam : ℝ} (hlam : lam ≠ 0)
    (hs : ∀ i : Fin k, s i = 1 ∨ s i = -1)
    (hs' : ∀ i : Fin k, s' i = 1 ∨ s' i = -1)
    (hd : ∀ i : Fin k, inner ℝ v (d i) = s i * lam)
    (hd' : ∀ i : Fin k, inner ℝ v (d' i) = s' i * lam)
    (hEq : ∀ x : E,
      swigluCubicForm Finset.univ (fun i => ∑ j : Fin k, Q.1 i j • e j)
        (fun i => ∑ j : Fin k, Q.1 i j • e j) d' v x =
      swigluCubicForm Finset.univ e e d v x) :
    ∃ π : Equiv.Perm (Fin k),
      ∀ i : Fin k,
        ((∑ j : Fin k, Q.1 i j • e j) = e (π i) ∧ s' i = s (π i)) ∨
        ((∑ j : Fin k, Q.1 i j • e j) = -e (π i) ∧ s' i = -s (π i)) := by
  have horth_e := orthonormal_iff_ite.mp he
  have hinner_Q : ∀ i j, inner ℝ (∑ r : Fin k, Q.1 i r • e r) (e j) = Q.1 i j := fun i j => by
    rw [sum_inner, Finset.sum_eq_single j]
    · rw [real_inner_smul_left, horth_e j j, if_pos rfl, mul_one]
    · intro r _ hrj; rw [real_inner_smul_left, horth_e r j, if_neg hrj, mul_zero]
    · intro hj; exact absurd (Finset.mem_univ j) hj
  have hcubic : ∀ j, ∑ i : Fin k, s' i * (Q.1 i j) ^ 3 = s j := fun j => by
    have hj := hEq (e j)
    unfold swigluCubicForm at hj
    have hlhs : (1 / 4 : ℝ) * ∑ i : Fin k, inner ℝ v (d' i) *
        (inner ℝ (∑ r : Fin k, Q.1 i r • e r) (e j)) ^ 2 *
        inner ℝ (∑ r : Fin k, Q.1 i r • e r) (e j) =
        ((1 / 4 : ℝ) * lam) * ∑ i : Fin k, s' i * (Q.1 i j) ^ 3 := by
      rw [Finset.mul_sum, Finset.mul_sum]
      exact Finset.sum_congr rfl fun i _ => by rw [hd' i, hinner_Q i j]; ring
    have hrhs : (1 / 4 : ℝ) * ∑ i : Fin k, inner ℝ v (d i) *
        (inner ℝ (e i) (e j)) ^ 2 * inner ℝ (e i) (e j) = ((1 / 4 : ℝ) * lam) * s j := by
      rw [Finset.sum_eq_single j]
      · rw [hd j, horth_e j j, if_pos rfl]; ring
      · intro i _ hij; rw [horth_e i j, if_neg hij]; ring
      · intro hj'; exact absurd (Finset.mem_univ j) hj'
    rw [hlhs, hrhs] at hj
    exact mul_left_cancel₀ (mul_ne_zero (by norm_num) hlam) hj
  obtain ⟨π, hπ⟩ := orthogonal_matrix_cubic_eq_signed_perm Q s s' hs hs' hcubic
  refine ⟨π, fun i => ?_⟩
  have hvec : (∑ j : Fin k, Q.1 i j • e j) = Q.1 i (π i) • e (π i) :=
    Finset.sum_eq_single (π i) (fun j _ hj => by rw [(hπ i).2.1 j hj, zero_smul])
      (fun h => absurd (Finset.mem_univ _) h)
  rcases (hπ i).1 with h1 | hm1
  · exact Or.inl ⟨by rw [hvec, h1, one_smul], by simpa [h1] using (hπ i).2.2⟩
  · exact Or.inr ⟨by rw [hvec, hm1, neg_one_smul], by have := (hπ i).2.2; rw [hm1] at this; linarith⟩

/-- **Tied-collinear `O(k)` collapse to pure permutations `S_k`.** -/
theorem cubicForm_orthogonal_breaks_Ok_to_perm {k : ℕ}
    (e : Fin k → E) (he : Orthonormal ℝ e)
    (Q : Matrix.orthogonalGroup (Fin k) ℝ)
    (d : Fin k → E) (v : E) {lam : ℝ} (hlam : lam ≠ 0)
    (hd : ∀ i : Fin k, inner ℝ v (d i) = lam)
    (hEq : ∀ x : E,
      swigluCubicForm Finset.univ (fun i => ∑ j : Fin k, Q.1 i j • e j)
        (fun i => ∑ j : Fin k, Q.1 i j • e j) d v x =
      swigluCubicForm Finset.univ e e d v x) :
    ∃ π : Equiv.Perm (Fin k), ∀ i : Fin k, (∑ j : Fin k, Q.1 i j • e j) = e (π i) := by
  obtain ⟨π, hπ⟩ := cubicForm_signed_orthogonal_identifies_signed_perm e he Q d d
    (fun _ => 1) (fun _ => 1) v hlam (fun _ => Or.inl rfl) (fun _ => Or.inl rfl)
    (fun i => by simpa using hd i) (fun i => by simpa using hd i) hEq
  refine ⟨π, fun i => ?_⟩
  rcases hπ i with ⟨h, _⟩ | ⟨_, hne⟩
  · exact h
  · exfalso; norm_num at hne

/-- **2-D `π/4` tied-collinear rotation breaking witness.** -/
theorem cubicForm_breaks_2d_rotation_witness {e₀ e₁ d₀ d₁ v : E}
    (he₀ : ‖e₀‖ = 1) (horth : inner ℝ e₀ e₁ = 0)
    {lam : ℝ} (hlam : lam ≠ 0) (hd₀ : inner ℝ v d₀ = lam) (hd₁ : inner ℝ v d₁ = lam) :
    let c : ℝ := (Real.sqrt 2)⁻¹
    let e : Fin 2 → E := ![e₀, e₁]
    let e' : Fin 2 → E := ![c • (e₀ + e₁), c • (-e₀ + e₁)]
    let d : Fin 2 → E := ![d₀, d₁]
    bilinearOp Finset.univ e' e' d v = bilinearOp Finset.univ e e d v ∧
    swigluCubicForm Finset.univ e e d v e₀ = lam / 4 ∧
    swigluCubicForm Finset.univ e' e' d v e₀ = 0 ∧
    swigluCubicForm Finset.univ e' e' d v e₀ ≠ swigluCubicForm Finset.univ e e d v e₀ := by
  intro c e e' d
  have hc2 : c ^ 2 = 1 / 2 := by
    dsimp only [c]; rw [inv_pow, Real.sq_sqrt (by norm_num)]; norm_num
  have hbil : bilinearOp Finset.univ e' e' d v = bilinearOp Finset.univ e e d v := by
    ext x
    rw [bilinearOp_apply, bilinearOp_apply, Fin.sum_univ_two, Fin.sum_univ_two]
    simp only [e, e', d, Matrix.cons_val_zero, Matrix.cons_val_one, hd₀, hd₁,
      real_inner_smul_left, inner_add_left, inner_neg_left]
    set a0 : ℝ := inner ℝ e₀ x
    set a1 : ℝ := inner ℝ e₁ x
    calc
      (lam / 2) • ((c * (a0 + a1)) • (c • (e₀ + e₁)) + (c * (a0 + a1)) • (c • (e₀ + e₁))) +
        (lam / 2) • ((c * (-a0 + a1)) • (c • (-e₀ + e₁)) + (c * (-a0 + a1)) • (c • (-e₀ + e₁)))
        = (2 * c ^ 2 * lam * a0) • e₀ + (2 * c ^ 2 * lam * a1) • e₁ := by module
      _ = (lam * a0) • e₀ + (lam * a1) • e₁ := by
          rw [show 2 * c ^ 2 * lam * a0 = lam * a0 by rw [hc2]; ring,
              show 2 * c ^ 2 * lam * a1 = lam * a1 by rw [hc2]; ring]
      _ = (lam / 2) • (a0 • e₀ + a0 • e₀) + (lam / 2) • (a1 • e₁ + a1 • e₁) := by module
  have hT_e : swigluCubicForm Finset.univ e e d v e₀ = lam / 4 := by
    simp only [swigluCubicForm, Fin.sum_univ_two, e, d, Matrix.cons_val_zero, Matrix.cons_val_one,
      hd₀, hd₁, real_inner_self_eq_norm_sq, he₀, real_inner_comm e₀ e₁, horth]; ring
  have hT_e' : swigluCubicForm Finset.univ e' e' d v e₀ = 0 := by
    simp only [swigluCubicForm, Fin.sum_univ_two, e', d, Matrix.cons_val_zero, Matrix.cons_val_one,
      hd₀, hd₁, real_inner_smul_left, inner_add_left, inner_neg_left,
      real_inner_self_eq_norm_sq, he₀, real_inner_comm e₀ e₁, horth]; ring
  exact ⟨hbil, hT_e, hT_e', by rw [hT_e, hT_e']; exact (div_ne_zero hlam (by norm_num)).symm⟩

/-- **Non-vacuous inhabitation witness on `EuclideanSpace ℝ (Fin 2)`.** -/
theorem swiglu_cubic_nonvacuous_witness :
    let e₀ : EuclideanSpace ℝ (Fin 2) := WithLp.toLp 2 ![(1 : ℝ), 0]
    let e₁ : EuclideanSpace ℝ (Fin 2) := WithLp.toLp 2 ![(0 : ℝ), 1]
    (∃ x : EuclideanSpace ℝ (Fin 2),
      swigluCubicForm ({()} : Finset Unit) (fun _ => e₀) (fun _ => e₁) (fun _ => e₀) e₀ x ≠
      swigluCubicForm ({()} : Finset Unit) (fun _ => e₁) (fun _ => e₀) (fun _ => e₀) e₀ x) ∧
    swigluCubicForm Finset.univ ![(Real.sqrt 2)⁻¹ • (e₀ + e₁), (Real.sqrt 2)⁻¹ • (-e₀ + e₁)]
      ![(Real.sqrt 2)⁻¹ • (e₀ + e₁), (Real.sqrt 2)⁻¹ • (-e₀ + e₁)] ![e₀, e₀] e₀ e₀ ≠
    swigluCubicForm Finset.univ ![e₀, e₁] ![e₀, e₁] ![e₀, e₀] e₀ e₀ := by
  intro e₀ e₁
  have he₀_sq : inner ℝ e₀ e₀ = 1 := by
    rw [EuclideanSpace.inner_eq_star_dotProduct]; simp [e₀, dotProduct, Fin.sum_univ_two]
  have he₁_sq : inner ℝ e₁ e₁ = 1 := by
    rw [EuclideanSpace.inner_eq_star_dotProduct]; simp [e₁, dotProduct, Fin.sum_univ_two]
  have he₀_norm : ‖e₀‖ = 1 := by
    have := real_inner_self_eq_norm_sq e₀; rw [he₀_sq] at this; nlinarith [norm_nonneg e₀]
  have horth : inner ℝ e₀ e₁ = 0 := by
    simp [e₀, e₁, EuclideanSpace.inner_eq_star_dotProduct, dotProduct, Fin.sum_univ_two]
  have hc : inner ℝ e₀ e₀ ≠ 0 := by rw [he₀_sq]; norm_num
  have he₀_ne : e₀ ≠ 0 := fun h => by rw [h, norm_zero] at he₀_norm; norm_num at he₀_norm
  have he₁_ne : e₁ ≠ 0 := fun h => by rw [h, inner_zero_right] at he₁_sq; norm_num at he₁_sq
  have hne01 : e₀ ≠ e₁ := fun h => by rw [h, he₁_sq] at horth; norm_num at horth
  exact ⟨(bilinearOp_swap_invariant_cubicForm_breaks hc he₀_ne he₁_ne hne01).2,
    (cubicForm_breaks_2d_rotation_witness he₀_norm horth one_ne_zero he₀_sq he₀_sq).2.2.2⟩

/-- **Mandatory Counterexample (`H_v = 6 I₂, T_v ≡ 0`):** Degenerate quadratic eigenspaces are
*not* automatically split by the degree-3 cubic tensor! Pairing `(w₁, u₁) = ((2, 1), (2, -1))`
and `(w₂, u₂) = ((1, 2), (-1, 2))` with their antipodal twins `(-w₁, -u₁)` and `(-w₂, -u₂)`
(all with `⟨v, d_j⟩ = 1`) produces four non-collinear neurons whose quadratic operator is the
fully `O(2)`-symmetric degenerate scalar multiple `H_v = 6 • LinearMap.id` (`6 I₂`), while
their degree-3 cubic form `swigluCubicForm` vanishes **identically** (`∀ x, T_v(x) = 0`)! -/
theorem degenerate_six_id_zero_cubic_counterexample :
    ∃ (w u d : Fin 4 → EuclideanSpace ℝ (Fin 2)) (v : EuclideanSpace ℝ (Fin 2)),
      (∀ i : Fin 4, inner ℝ v (d i) = 1) ∧
      (∀ i : Fin 4, |inner ℝ (w i) (u i)| < ‖w i‖ * ‖u i‖) ∧
      bilinearOp (Finset.univ : Finset (Fin 4)) w u d v = (6 : ℝ) • LinearMap.id ∧
      (∀ x : EuclideanSpace ℝ (Fin 2),
        inner ℝ x (bilinearOp (Finset.univ : Finset (Fin 4)) w u d v x) = 6 * ‖x‖ ^ 2) ∧
      (∀ x : EuclideanSpace ℝ (Fin 2),
        swigluCubicForm (Finset.univ : Finset (Fin 4)) w u d v x = 0) := by
  let w : Fin 4 → EuclideanSpace ℝ (Fin 2) :=
    ![WithLp.toLp 2 ![2, 1], WithLp.toLp 2 ![1, 2],
      WithLp.toLp 2 ![-2, -1], WithLp.toLp 2 ![-1, -2]]
  let u : Fin 4 → EuclideanSpace ℝ (Fin 2) :=
    ![WithLp.toLp 2 ![2, -1], WithLp.toLp 2 ![-1, 2],
      WithLp.toLp 2 ![-2, 1], WithLp.toLp 2 ![1, -2]]
  let v : EuclideanSpace ℝ (Fin 2) := WithLp.toLp 2 ![1, 0]
  let d : Fin 4 → EuclideanSpace ℝ (Fin 2) := fun _ => v
  have hvd : ∀ i : Fin 4, inner ℝ v (d i) = 1 := fun _ => by
    rw [EuclideanSpace.inner_eq_star_dotProduct]
    simp [v, d, dotProduct, Fin.sum_univ_two]
  have hnc : ∀ i : Fin 4, |inner ℝ (w i) (u i)| < ‖w i‖ * ‖u i‖ := fun i => by
    have h5 : ∀ a b : ℝ, a ^ 2 + b ^ 2 = 5 →
        ‖(WithLp.toLp 2 ![a, b] : EuclideanSpace ℝ (Fin 2))‖ = Real.sqrt 5 := fun a b hab => by
      have hsq : ‖(WithLp.toLp 2 ![a, b] : EuclideanSpace ℝ (Fin 2))‖ ^ 2 = 5 := by
        rw [EuclideanSpace.norm_sq_eq]; simp [Fin.sum_univ_two]; linarith
      rw [← Real.sqrt_sq (norm_nonneg _), hsq]
    fin_cases i
    · change |inner ℝ (w 0) (u 0)| < ‖w 0‖ * ‖u 0‖
      have hin : inner ℝ (w 0) (u 0) = 3 := by
        simp [w, u, EuclideanSpace.inner_eq_star_dotProduct, dotProduct, Fin.sum_univ_two]; norm_num
      have hnw : ‖w 0‖ = Real.sqrt 5 := h5 2 1 (by norm_num)
      have hnu : ‖u 0‖ = Real.sqrt 5 := h5 2 (-1) (by norm_num)
      rw [hin, hnw, hnu, Real.mul_self_sqrt (by norm_num)]; norm_num
    · change |inner ℝ (w 1) (u 1)| < ‖w 1‖ * ‖u 1‖
      have hin : inner ℝ (w 1) (u 1) = 3 := by
        simp [w, u, EuclideanSpace.inner_eq_star_dotProduct, dotProduct, Fin.sum_univ_two]; norm_num
      have hnw : ‖w 1‖ = Real.sqrt 5 := h5 1 2 (by norm_num)
      have hnu : ‖u 1‖ = Real.sqrt 5 := h5 (-1) 2 (by norm_num)
      rw [hin, hnw, hnu, Real.mul_self_sqrt (by norm_num)]; norm_num
    · change |inner ℝ (w 2) (u 2)| < ‖w 2‖ * ‖u 2‖
      have hin : inner ℝ (w 2) (u 2) = 3 := by
        simp [w, u, EuclideanSpace.inner_eq_star_dotProduct, dotProduct, Fin.sum_univ_two]; norm_num
      have hnw : ‖w 2‖ = Real.sqrt 5 := h5 (-2) (-1) (by norm_num)
      have hnu : ‖u 2‖ = Real.sqrt 5 := h5 (-2) 1 (by norm_num)
      rw [hin, hnw, hnu, Real.mul_self_sqrt (by norm_num)]; norm_num
    · change |inner ℝ (w 3) (u 3)| < ‖w 3‖ * ‖u 3‖
      have hin : inner ℝ (w 3) (u 3) = 3 := by
        simp [w, u, EuclideanSpace.inner_eq_star_dotProduct, dotProduct, Fin.sum_univ_two]; norm_num
      have hnw : ‖w 3‖ = Real.sqrt 5 := h5 (-1) (-2) (by norm_num)
      have hnu : ‖u 3‖ = Real.sqrt 5 := h5 1 (-2) (by norm_num)
      rw [hin, hnw, hnu, Real.mul_self_sqrt (by norm_num)]; norm_num
  have hOp : bilinearOp (Finset.univ : Finset (Fin 4)) w u d v = (6 : ℝ) • LinearMap.id := by
    ext x k
    rw [bilinearOp_apply]
    simp only [Fin.sum_univ_four, hvd, LinearMap.smul_apply, LinearMap.id_apply,
      EuclideanSpace.inner_eq_star_dotProduct, dotProduct, star_trivial, PiLp.add_apply,
      PiLp.smul_apply, smul_eq_mul, Fin.sum_univ_two]
    fin_cases k <;> simp [w, u] <;> ring
  have hquad : ∀ x : EuclideanSpace ℝ (Fin 2),
      inner ℝ x (bilinearOp (Finset.univ : Finset (Fin 4)) w u d v x) = 6 * ‖x‖ ^ 2 := fun x => by
    rw [hOp, LinearMap.smul_apply, LinearMap.id_apply, real_inner_smul_right,
      real_inner_self_eq_norm_sq]
  have hcub0 : ∀ x : EuclideanSpace ℝ (Fin 2),
      swigluCubicForm (Finset.univ : Finset (Fin 4)) w u d v x = 0 := fun x => by
    unfold swigluCubicForm
    simp [Fin.sum_univ_four, hvd, EuclideanSpace.inner_eq_star_dotProduct, dotProduct,
      Fin.sum_univ_two, w, u]
    ring
  exact ⟨w, u, d, v, hvd, hnc, hOp, hquad, hcub0⟩

end OrthogonalDegeneracyBreaking

/-! ## Section 3: Oblique & Untied Two-Slice Jennrich Matrix-Pencil Recovery -/

section ObliqueJennrichPencil

variable {d_in k : Type*} [Fintype k] [DecidableEq k]

/-- Asymmetric rank-`k` third-order slice `T(α) = A diag(α) Bᵀ`. -/
def cubicSliceMat (A B : Matrix d_in k ℝ) (α : k → ℝ) : Matrix d_in d_in ℝ :=
  A * Matrix.diagonal α * Bᵀ

theorem cubicSliceMat_apply (A B : Matrix d_in k ℝ) (α : k → ℝ) (r s : d_in) :
    cubicSliceMat A B α r s = ∑ i : k, A r i * α i * B s i := by
  unfold cubicSliceMat
  simp only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.diagonal_apply, mul_ite, mul_zero,
    Finset.sum_ite_eq', Finset.mem_univ, ↓reduceIte]

def jennrichDualInv (A_inv B_inv : Matrix k k ℝ) (β : k → ℝ) : Matrix k k ℝ :=
  B_invᵀ * Matrix.diagonal (fun i => (β i)⁻¹) * A_inv

theorem jennrichDualInv_right_inv
    (A A_inv B B_inv : Matrix k k ℝ)
    (hA_right : A * A_inv = 1) (hBt_right : Bᵀ * B_invᵀ = 1)
    (β : k → ℝ) (hβ : ∀ i : k, β i ≠ 0) :
    cubicSliceMat A B β * jennrichDualInv A_inv B_inv β = 1 := by
  unfold cubicSliceMat jennrichDualInv
  have hdiag : Matrix.diagonal β * Matrix.diagonal (fun i => (β i)⁻¹) = (1 : Matrix k k ℝ) := by
    ext i j; by_cases hij : i = j
    · subst hij; simp [mul_inv_cancel₀ (hβ i)]
    · simp [hij]
  calc (A * Matrix.diagonal β * Bᵀ) * (B_invᵀ * Matrix.diagonal (fun i => (β i)⁻¹) * A_inv)
      = A * Matrix.diagonal β * (Bᵀ * B_invᵀ) * Matrix.diagonal (fun i => (β i)⁻¹) * A_inv := by
          simp only [Matrix.mul_assoc]
    _ = A * (Matrix.diagonal β * Matrix.diagonal (fun i => (β i)⁻¹)) * A_inv := by
          rw [hBt_right, Matrix.mul_one]; simp only [Matrix.mul_assoc]
    _ = A * A_inv := by rw [hdiag, Matrix.mul_one]
    _ = 1 := hA_right

/-- **Jennrich Two-Slice Matrix-Pencil Similarity Diagonalization:**
`T(α) T(β)⁻¹ = A diag(α / β) A⁻¹`. -/
theorem jennrich_pencil_similarity_diagonalization
    (A A_inv B B_inv : Matrix k k ℝ) (hBt_right : Bᵀ * B_invᵀ = 1) :
    ∀ (α β : k → ℝ),
      cubicSliceMat A B α * jennrichDualInv A_inv B_inv β =
        A * Matrix.diagonal (fun i => α i / β i) * A_inv := by
  intro α β; unfold cubicSliceMat jennrichDualInv
  have hdiag : Matrix.diagonal α * Matrix.diagonal (fun i => (β i)⁻¹) =
      Matrix.diagonal (fun i => α i / β i) := by
    ext i j; by_cases hij : i = j <;> simp [hij, div_eq_mul_inv]
  calc (A * Matrix.diagonal α * Bᵀ) * (B_invᵀ * Matrix.diagonal (fun i => (β i)⁻¹) * A_inv)
      = A * Matrix.diagonal α * (Bᵀ * B_invᵀ) * Matrix.diagonal (fun i => (β i)⁻¹) * A_inv := by
          simp only [Matrix.mul_assoc]
    _ = A * (Matrix.diagonal α * Matrix.diagonal (fun i => (β i)⁻¹)) * A_inv := by
          rw [hBt_right, Matrix.mul_one]; simp only [Matrix.mul_assoc]
    _ = A * Matrix.diagonal (fun i => α i / β i) * A_inv := by rw [hdiag]

theorem jennrich_pencil_col_eigenvec
    (A A_inv : Matrix k k ℝ) (hA_left : A_inv * A = 1) (ρ : k → ℝ) (i : k) :
    (A * Matrix.diagonal ρ * A_inv) *ᵥ (fun r => A r i) = ρ i • (fun r => A r i) := by
  have hcol : A_inv *ᵥ (fun r => A r i) = fun j => if j = i then 1 else 0 := by
    ext j; have h := congrFun (congrFun hA_left j) i
    simpa [Matrix.mul_apply, Matrix.mulVec, dotProduct, Matrix.one_apply] using h
  rw [Matrix.mul_assoc, ← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec, hcol]
  have hdiag : Matrix.diagonal ρ *ᵥ (fun j : k => if j = i then (1 : ℝ) else 0) =
      fun j : k => if j = i then ρ i else 0 := by
    ext j; simp only [Matrix.mulVec, dotProduct, Matrix.diagonal_apply, mul_ite, mul_one, mul_zero]
    by_cases hji : j = i <;> simp [hji]
  rw [hdiag]; ext r
  simp [Matrix.mulVec, dotProduct, mul_ite, mul_zero, smul_eq_mul, mul_comm]

/-- **Jennrich Oblique Eigenvector Uniqueness (`GL(k) → S_k × (ℝˣ)^k`).** -/
theorem jennrich_oblique_eigenvec_unique_atom
    (A A_inv : Matrix k k ℝ)
    (hA_left : A_inv * A = 1) (hA_right : A * A_inv = 1)
    (ρ : k → ℝ) (hdist : Function.Injective ρ)
    {v : k → ℝ} (hv : v ≠ 0) {μ : ℝ}
    (heig : (A * Matrix.diagonal ρ * A_inv) *ᵥ v = μ • v) :
    ∃! i₀ : k, ∃ c : ℝ, c ≠ 0 ∧ v = c • (fun r => A r i₀) := by
  set w : k → ℝ := A_inv *ᵥ v
  have hw_recover : A *ᵥ w = v := by
    dsimp [w]; rw [Matrix.mulVec_mulVec, hA_right, Matrix.one_mulVec]
  have hw_ne : w ≠ 0 := fun h0 => hv (by rw [← hw_recover, h0, Matrix.mulVec_zero])
  have hcoord : ∀ j : k, ρ j * w j = μ * w j := fun j => by
    have hmul := congrArg (A_inv *ᵥ ·) heig
    have hlhs : A_inv *ᵥ ((A * Matrix.diagonal ρ * A_inv) *ᵥ v) = Matrix.diagonal ρ *ᵥ w := by
      dsimp [w]
      calc A_inv *ᵥ ((A * Matrix.diagonal ρ * A_inv) *ᵥ v)
          = ((A_inv * A) * Matrix.diagonal ρ * A_inv) *ᵥ v := by
              simp only [Matrix.mulVec_mulVec, Matrix.mul_assoc]
        _ = (Matrix.diagonal ρ * A_inv) *ᵥ v := by rw [hA_left, Matrix.one_mul]
        _ = Matrix.diagonal ρ *ᵥ (A_inv *ᵥ v) := by rw [Matrix.mulVec_mulVec]
    rw [hlhs, Matrix.mulVec_smul] at hmul
    simpa [w, Matrix.mulVec, dotProduct, Matrix.diagonal_apply, Pi.smul_apply, smul_eq_mul] using
      congrFun hmul j
  obtain ⟨i₀, hi₀⟩ : ∃ i₀ : k, w i₀ ≠ 0 := Function.ne_iff.mp hw_ne
  have hμ : ρ i₀ = μ := sub_eq_zero.mp ((mul_eq_zero.mp (by linear_combination hcoord i₀)).resolve_right hi₀)
  have hw_other : ∀ j : k, j ≠ i₀ → w j = 0 := fun j hj => by
    have h0 : (ρ j - ρ i₀) * w j = 0 := by rw [hμ]; linear_combination hcoord j
    exact (mul_eq_zero.mp h0).resolve_left (sub_ne_zero.mpr (fun heq => hj (hdist heq)))
  have hv_eq : v = w i₀ • (fun r => A r i₀) := by
    rw [← hw_recover]; ext r
    simp only [Matrix.mulVec, dotProduct, Pi.smul_apply, smul_eq_mul]
    rw [Finset.sum_eq_single i₀]
    · ring
    · intro j _ hj; rw [hw_other j hj, mul_zero]
    · intro habs; exact absurd (Finset.mem_univ i₀) habs
  refine ⟨i₀, ⟨w i₀, hi₀, hv_eq⟩, fun i₁ ⟨c₁, _, hv₁⟩ => by_contra fun hne => ?_⟩
  have h1 : A_inv *ᵥ v = c₁ • (A_inv *ᵥ (fun r => A r i₁)) := by rw [hv₁, Matrix.mulVec_smul]
  have hi₁_at_i₀ := congrFun h1 i₀
  have hdelta : (A_inv *ᵥ (fun r => A r i₁)) i₀ = 0 := by
    have h := congrFun (congrFun hA_left i₀) i₁
    simpa [Matrix.mul_apply, Matrix.mulVec, dotProduct, Matrix.one_apply, Ne.symm hne] using h
  rw [Pi.smul_apply, hdelta, smul_zero] at hi₁_at_i₀
  exact hi₀ hi₁_at_i₀

/-- Rank-1 oblique biorthogonal atom projector `P_i = col(A, i) ⊗ row(A⁻¹, i)`. -/
def jennrichAtomProj (A A_inv : Matrix k k ℝ) (i : k) : Matrix k k ℝ :=
  Matrix.of (fun r s => A r i * A_inv i s)

theorem jennrichAtomProj_idempotent
    (A A_inv : Matrix k k ℝ) (hA_left : A_inv * A = 1) (i : k) :
    jennrichAtomProj A A_inv i * jennrichAtomProj A A_inv i = jennrichAtomProj A A_inv i := by
  ext r s; simp only [jennrichAtomProj, Matrix.mul_apply, Matrix.of_apply]
  have hsum : ∑ m : k, (A r i * A_inv i m) * (A m i * A_inv i s) =
      A r i * (∑ m : k, A_inv i m * A m i) * A_inv i s := by
    rw [Finset.mul_sum, Finset.sum_mul]; exact Finset.sum_congr rfl fun _ _ => by ring
  rw [hsum]
  have hii : ∑ m : k, A_inv i m * A m i = 1 := by
    simpa [Matrix.mul_apply] using congrFun (congrFun hA_left i) i
  rw [hii, mul_one]

theorem jennrichAtomProj_orth_sibling
    (A A_inv : Matrix k k ℝ) (hA_left : A_inv * A = 1) {i j : k} (hij : i ≠ j) :
    jennrichAtomProj A A_inv i * jennrichAtomProj A A_inv j = 0 := by
  ext r s; simp only [jennrichAtomProj, Matrix.mul_apply, Matrix.of_apply, Matrix.zero_apply]
  have hsum : ∑ m : k, (A r i * A_inv i m) * (A m j * A_inv j s) =
      A r i * (∑ m : k, A_inv i m * A m j) * A_inv j s := by
    rw [Finset.mul_sum, Finset.sum_mul]; exact Finset.sum_congr rfl fun _ _ => by ring
  rw [hsum]
  have hij0 : ∑ m : k, A_inv i m * A m j = 0 := by
    simpa [Matrix.mul_apply, Matrix.one_apply, hij] using congrFun (congrFun hA_left i) j
  rw [hij0, mul_zero, zero_mul]

theorem jennrichAtomProj_sum_eq_one
    (A A_inv : Matrix k k ℝ) (hA_right : A * A_inv = 1) :
    (∑ i : k, jennrichAtomProj A A_inv i) = 1 := by
  ext r s; simp only [Matrix.sum_apply, jennrichAtomProj, Matrix.of_apply]
  simpa [Matrix.mul_apply] using congrFun (congrFun hA_right r) s

theorem jennrichAtomProj_zero_sibling_leakage
    (A A_inv : Matrix k k ℝ) (hA_left : A_inv * A = 1) {i j : k} (hij : i ≠ j) :
    jennrichAtomProj A A_inv i *ᵥ (fun r => A r j) = 0 := by
  ext r; simp only [jennrichAtomProj, Matrix.mulVec, dotProduct, Matrix.of_apply, Pi.zero_apply]
  have hsum : ∑ s : k, (A r i * A_inv i s) * A s j = A r i * (∑ s : k, A_inv i s * A s j) := by
    rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun _ _ => by ring
  rw [hsum]
  have hij0 : ∑ s : k, A_inv i s * A s j = 0 := by
    simpa [Matrix.mul_apply, Matrix.one_apply, hij] using congrFun (congrFun hA_left i) j
  rw [hij0, mul_zero]

/-- Explicit 2-D oblique (`cos θ = 3/5`) and untied (`witJennrichA ≠ witJennrichB`) witness. -/
def witJennrichA : Matrix (Fin 2) (Fin 2) ℝ := !![1, 3 / 5; 0, 4 / 5]
def witJennrichAInv : Matrix (Fin 2) (Fin 2) ℝ := !![1, -(3 / 4); 0, 5 / 4]
def witJennrichB : Matrix (Fin 2) (Fin 2) ℝ := !![1, 0; 1 / 2, 1]
def witJennrichBInv : Matrix (Fin 2) (Fin 2) ℝ := !![1, 0; -(1 / 2), 1]

theorem witJennrichA_oblique_overlap :
    (∑ r : Fin 2, witJennrichA r 0 * witJennrichA r 1) = 3 / 5 := by
  simp [witJennrichA, Fin.sum_univ_two]

theorem witJennrich_untied : witJennrichA ≠ witJennrichB := by
  intro h; have h01 := congrFun (congrFun h 0) 1; simp [witJennrichA, witJennrichB] at h01

theorem witJennrichA_left_inv : witJennrichAInv * witJennrichA = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;> (simp [witJennrichA, witJennrichAInv, Matrix.mul_apply]; try norm_num)

theorem witJennrichA_right_inv : witJennrichA * witJennrichAInv = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;> (simp [witJennrichA, witJennrichAInv, Matrix.mul_apply]; try norm_num)

theorem witJennrichBt_right_inv : witJennrichBᵀ * witJennrichBInvᵀ = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [witJennrichB, witJennrichBInv, Matrix.mul_apply, Matrix.transpose_apply]

theorem witJennrich_zero_sibling_leakage :
    jennrichAtomProj witJennrichA witJennrichAInv 0 *ᵥ (fun r => witJennrichA r 1) = 0 :=
  jennrichAtomProj_zero_sibling_leakage witJennrichA witJennrichAInv witJennrichA_left_inv (by decide)

end ObliqueJennrichPencil

/-! ## Section 4: Overcomplete Khatri–Rao Lifted Jennrich, Degree-5 Taylor Extraction & Sketched Recovery -/

section OvercompleteKhatriRao

/-- Columnwise Kronecker (Khatri–Rao) product `A ⊙ B : ℝ^{(d₁ × d₂) × k}`. -/
def khatriRao {d₁ d₂ k : Type*} (A : Matrix d₁ k ℝ) (B : Matrix d₂ k ℝ) :
    Matrix (d₁ × d₂) k ℝ :=
  Matrix.of fun pq i => A pq.1 i * B pq.2 i

@[simp] theorem khatriRao_apply {d₁ d₂ k : Type*} (A : Matrix d₁ k ℝ) (B : Matrix d₂ k ℝ)
    (pq : d₁ × d₂) (i : k) : khatriRao A B pq i = A pq.1 i * B pq.2 i := rfl

/-- **Exact Khatri–Rao Gram–Hadamard Identity:** `((A ⊙ B)ᵀ (A ⊙ B))_{ij} = (Aᵀ A)_{ij} (Bᵀ B)_{ij}`. -/
theorem khatriRao_gram_eq_hadamard {d₁ d₂ k : Type*} [Fintype d₁] [Fintype d₂]
    (A : Matrix d₁ k ℝ) (B : Matrix d₂ k ℝ) (i j : k) :
    ((khatriRao A B)ᵀ * khatriRao A B) i j = (Aᵀ * A) i j * (Bᵀ * B) i j := by
  simp only [Matrix.mul_apply, Matrix.transpose_apply, khatriRao_apply, Fintype.sum_prod_type]
  rw [Finset.sum_mul]
  refine Finset.sum_congr rfl fun p _ => ?_
  rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun q _ => by ring

private theorem finset_eigenvectors_linear_zero {d k : ℕ}
    (M : Matrix (Fin d) (Fin d) ℝ) (v : Fin k → Fin d → ℝ) (μ : Fin k → ℝ)
    (hdist : Function.Injective μ) (hnz : ∀ i : Fin k, v i ≠ 0)
    (heig : ∀ i : Fin k, M *ᵥ (v i) = μ i • (v i)) :
    ∀ (s : Finset (Fin k)) (c : Fin k → ℝ),
      (∑ i ∈ s, c i • v i) = 0 → ∀ i ∈ s, c i = 0 := by
  intro s; induction s using Finset.induction_on with
  | empty => intro _ _ i hi; exact False.elim (Finset.notMem_empty i hi)
  | @insert a s ha_not ih =>
    intro c hsum
    have hsplit : c a • v a + ∑ i ∈ s, c i • v i = 0 := by simpa [Finset.sum_insert ha_not] using hsum
    have hM0 : M *ᵥ (c a • v a + ∑ i ∈ s, c i • v i) = 0 := by rw [hsplit, Matrix.mulVec_zero]
    have hM_sum : M *ᵥ (∑ i ∈ s, c i • v i) = ∑ i ∈ s, (c i * μ i) • v i := by
      have hlin : (Matrix.mulVecLin M) (∑ i ∈ s, c i • v i) =
          ∑ i ∈ s, (Matrix.mulVecLin M) (c i • v i) :=
        map_sum (Matrix.mulVecLin M) (fun i => c i • v i) s
      simp only [Matrix.mulVecLin_apply, Matrix.mulVec_smul] at hlin
      rw [hlin]; exact Finset.sum_congr rfl fun i _ => by rw [heig i, smul_smul]
    have hM : (c a * μ a) • v a + ∑ i ∈ s, (c i * μ i) • v i = 0 := by
      rw [Matrix.mulVec_add, Matrix.mulVec_smul, heig a, smul_smul, hM_sum] at hM0; exact hM0
    have hμ : (c a * μ a) • v a + ∑ i ∈ s, (c i * μ a) • v i = 0 := by
      have h1 := congrArg (fun z : Fin d → ℝ => μ a • z) hsplit
      rw [smul_zero, smul_add, smul_smul, Finset.smul_sum, mul_comm (μ a) (c a)] at h1
      refine Eq.trans ?_ h1; congr 1
      exact Finset.sum_congr rfl fun i _ => by rw [smul_smul, mul_comm]
    have hdiff : ∑ i ∈ s, (c i * (μ i - μ a)) • v i = 0 := by
      have hsub : ((c a * μ a) • v a + ∑ i ∈ s, (c i * μ i) • v i) -
          ((c a * μ a) • v a + ∑ i ∈ s, (c i * μ a) • v i) = 0 := by rw [hM, hμ, sub_self]
      rw [add_sub_add_left_eq_sub, ← Finset.sum_sub_distrib] at hsub
      refine Eq.trans ?_ hsub; refine Finset.sum_congr rfl fun i _ => ?_
      rw [← sub_smul]; congr 1; ring
    have hcs : ∀ i ∈ s, c i = 0 := fun i hi => by
      have h0 := ih (fun j => c j * (μ j - μ a)) hdiff i hi
      have hne_ia : i ≠ a := fun hEq => ha_not (hEq ▸ hi)
      exact (mul_eq_zero.mp h0).resolve_right (sub_ne_zero.mpr fun hEq => hne_ia (hdist hEq))
    rw [Finset.sum_eq_zero fun i hi => by rw [hcs i hi, zero_smul], add_zero] at hsplit
    have hca : c a = 0 := (smul_eq_zero.mp hsplit).resolve_right (hnz a)
    intro i hi; rcases Finset.mem_insert.mp hi with rfl | his
    · exact hca
    · exact hcs i his

/-- **Overcomplete Single-Pencil Impossibility Theorem (`d < k`).** -/
theorem overcomplete_single_pencil_impossible {d k : ℕ} (hk : d < k)
    (M : Matrix (Fin d) (Fin d) ℝ) (v : Fin k → Fin d → ℝ) (μ : Fin k → ℝ)
    (hdist : Function.Injective μ) (hnz : ∀ i : Fin k, v i ≠ 0) :
    ¬ (∀ i : Fin k, M *ᵥ (v i) = μ i • (v i)) := by
  intro heig
  have hli : LinearIndependent ℝ v := by
    rw [Fintype.linearIndependent_iff]
    intro c hc i
    exact finset_eigenvectors_linear_zero M v μ hdist hnz heig Finset.univ c hc i (Finset.mem_univ i)
  have hcard := hli.fintype_card_le_finrank
  rw [Fintype.card_fin, Module.finrank_fin_fun] at hcard; omega

def liftedKhatriRaoSlice {d₁ d₂ m₁ m₂ k : Type*} [Fintype k] [DecidableEq k]
    (A₁ : Matrix d₁ k ℝ) (A₂ : Matrix d₂ k ℝ)
    (B₁ : Matrix m₁ k ℝ) (B₂ : Matrix m₂ k ℝ) (α : k → ℝ) :
    Matrix (d₁ × d₂) (m₁ × m₂) ℝ :=
  khatriRao A₁ A₂ * Matrix.diagonal α * (khatriRao B₁ B₂)ᵀ

theorem liftedKhatriRaoSlice_biorthogonal_reduce {d₁ d₂ m₁ m₂ k : Type*}
    [Fintype d₁] [Fintype d₂] [Fintype m₁] [Fintype m₂] [Fintype k] [DecidableEq k]
    (A₁ : Matrix d₁ k ℝ) (A₂ : Matrix d₂ k ℝ)
    (B₁ : Matrix m₁ k ℝ) (B₂ : Matrix m₂ k ℝ)
    (LA : Matrix k (d₁ × d₂) ℝ) (LB : Matrix k (m₁ × m₂) ℝ)
    (hLA : LA * khatriRao A₁ A₂ = 1) (hLB : LB * khatriRao B₁ B₂ = 1) (α : k → ℝ) :
    LA * liftedKhatriRaoSlice A₁ A₂ B₁ B₂ α * LBᵀ = Matrix.diagonal α := by
  unfold liftedKhatriRaoSlice
  have hB : (khatriRao B₁ B₂)ᵀ * LBᵀ = 1 := by rw [← Matrix.transpose_mul, hLB, Matrix.transpose_one]
  calc LA * (khatriRao A₁ A₂ * Matrix.diagonal α * (khatriRao B₁ B₂)ᵀ) * LBᵀ
      = (LA * khatriRao A₁ A₂) * Matrix.diagonal α * ((khatriRao B₁ B₂)ᵀ * LBᵀ) := by
          simp only [Matrix.mul_assoc]
    _ = Matrix.diagonal α := by rw [hLA, hB, Matrix.one_mul, Matrix.mul_one]

/-- **Overcomplete Khatri–Rao Lifted Jennrich Atom Uniqueness.** -/
theorem khatriRao_jennrich_overcomplete_unique_atom {d k : Type*}
    [Fintype d] [Fintype k] [DecidableEq k]
    (A : Matrix d k ℝ) (LA : Matrix k (d × d) ℝ)
    (hLA : LA * khatriRao A A = 1)
    (ρ : k → ℝ) (hdist : Function.Injective ρ)
    {w : k → ℝ} (hw : w ≠ 0) {μ : ℝ}
    (heig : Matrix.diagonal ρ *ᵥ w = μ • w) :
    ∃! i₀ : k, ∃ c : ℝ, c ≠ 0 ∧
      khatriRao A A *ᵥ w = c • (fun pq : d × d => A pq.1 i₀ * A pq.2 i₀) := by
  have h1 : (1 * Matrix.diagonal ρ * 1 : Matrix k k ℝ) *ᵥ w = μ • w := by simpa using heig
  obtain ⟨i₀, ⟨c, hc, hw_eq⟩, huniq⟩ :=
    jennrich_oblique_eigenvec_unique_atom (1 : Matrix k k ℝ) (1 : Matrix k k ℝ)
      (Matrix.mul_one 1) (Matrix.mul_one 1) ρ hdist hw h1
  refine ⟨i₀, ⟨c, hc, ?_⟩, ?_⟩
  · rw [hw_eq, Matrix.mulVec_smul]; congr 1; ext pq
    simp [Matrix.mulVec, dotProduct, Matrix.one_apply, khatriRao_apply]
  · intro i₁ ⟨c₁, hc₁, hv₁⟩
    apply huniq i₁; refine ⟨c₁, hc₁, ?_⟩
    have hmul := congrArg (LA *ᵥ ·) hv₁
    rw [Matrix.mulVec_mulVec, hLA, Matrix.one_mulVec, Matrix.mulVec_smul] at hmul
    rw [hmul]; congr 1; ext j
    have hcol : (LA * khatriRao A A) j i₁ = (1 : Matrix k k ℝ) j i₁ :=
      congrFun (congrFun hLA j) i₁
    simpa [Matrix.mul_apply, Matrix.mulVec, dotProduct, khatriRao_apply, Matrix.one_apply,
      eq_comm] using hcol

theorem khatriRao_subspace_jennrich_unique_atom {d k : Type*}
    [Fintype d] [Fintype k] [DecidableEq k]
    (A : Matrix d k ℝ) (LA : Matrix k (d × d) ℝ) (hLA : LA * khatriRao A A = 1)
    (X X_inv : Matrix k k ℝ) (hX_left : X_inv * X = 1) (hX_right : X * X_inv = 1)
    (ρ : k → ℝ) (hdist : Function.Injective ρ)
    {v : k → ℝ} (hv : v ≠ 0) {μ : ℝ}
    (heig : (X * Matrix.diagonal ρ * X_inv) *ᵥ v = μ • v) :
    ∃! i₀ : k, ∃ c : ℝ, c ≠ 0 ∧
      (khatriRao A A * X_inv) *ᵥ v = c • (fun pq : d × d => A pq.1 i₀ * A pq.2 i₀) := by
  set w : k → ℝ := X_inv *ᵥ v
  have hw_ne : w ≠ 0 := fun h0 => hv (by
    calc v = (X * X_inv) *ᵥ v := by rw [hX_right, Matrix.one_mulVec]
      _ = X *ᵥ w := (Matrix.mulVec_mulVec v X X_inv).symm
      _ = 0 := by rw [h0, Matrix.mulVec_zero])
  have hw_eig : Matrix.diagonal ρ *ᵥ w = μ • w := by
    have hm := congrArg (X_inv *ᵥ ·) heig
    calc Matrix.diagonal ρ *ᵥ w
        = ((X_inv * X) * Matrix.diagonal ρ * X_inv) *ᵥ v := by
            rw [hX_left, Matrix.one_mul, Matrix.mulVec_mulVec]
      _ = X_inv *ᵥ ((X * Matrix.diagonal ρ * X_inv) *ᵥ v) := by
            simp only [Matrix.mulVec_mulVec, Matrix.mul_assoc]
      _ = μ • w := by rw [hm, Matrix.mulVec_smul]
  simpa only [w, Matrix.mulVec_mulVec] using
    khatriRao_jennrich_overcomplete_unique_atom A LA hLA ρ hdist hw_ne hw_eig

theorem unit_self_outer_identifies_up_to_sign {d : Type*} [Fintype d]
    {u a : d → ℝ} {c : ℝ} (hu : u ⬝ᵥ u = 1) (ha : a ⬝ᵥ a = 1)
    (houter : ∀ p q : d, u p * u q = c * (a p * a q)) :
    c = 1 ∧ (u = a ∨ u = -a) := by
  have hc1 : c = 1 := by
    have hdiag : ∑ p : d, u p * u p = c * ∑ p : d, a p * a p := by
      rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun p _ => houter p p
    change u ⬝ᵥ u = c * (a ⬝ᵥ a) at hdiag; rw [hu, ha, mul_one] at hdiag; exact hdiag.symm
  subst hc1
  obtain ⟨q₀, hq₀⟩ : ∃ q₀ : d, a q₀ ≠ 0 := by
    by_contra hall
    have ha0 : ∀ p : d, a p = 0 := fun p => by_contra fun hp => hall ⟨p, hp⟩
    have hz : a ⬝ᵥ a = 0 := Finset.sum_eq_zero fun p _ => by simp [ha0 p]
    linarith
  have hsq : (u q₀ - a q₀) * (u q₀ + a q₀) = 0 := by have hqq := houter q₀ q₀; linarith
  refine ⟨rfl, ?_⟩
  rcases mul_eq_zero.mp hsq with hpos | hneg
  · left; have huq : u q₀ = a q₀ := sub_eq_zero.mp hpos; funext p
    have hp := houter p q₀; rw [one_mul, huq] at hp; exact mul_right_cancel₀ hq₀ hp
  · right; have huq : u q₀ = -a q₀ := eq_neg_of_add_eq_zero_left hneg; funext p
    have hp := houter p q₀; rw [one_mul, huq] at hp
    have hneg_eq := mul_right_cancel₀ hq₀ (show (-u p) * a q₀ = a p * a q₀ by linarith)
    simp only [Pi.neg_apply]; linarith

theorem untied_order3_biorthogonal_unmixing {d_in d_out k : Type*}
    [Fintype d_in] [Fintype k] [DecidableEq k]
    (A : Matrix d_in k ℝ) (LA : Matrix k (d_in × d_in) ℝ)
    (B : Matrix d_in k ℝ) (D : Matrix d_out k ℝ)
    (hLA : LA * khatriRao A A = 1) :
    LA * (khatriRao A A * (khatriRao B D)ᵀ) = (khatriRao B D)ᵀ := by
  rw [← Matrix.mul_assoc, hLA, Matrix.one_mul]

/-- Degree-5 asymmetric SwiGLU quintic form. -/
def swigluQuinticForm {J E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (s : Finset J) (w u d : J → E) (v x : E) : ℝ :=
  -(1 / 48 : ℝ) * ∑ j ∈ s, inner ℝ v (d j) * (inner ℝ (w j) x) ^ 4 * inner ℝ (u j) x

private def sigNumRes (z : ℝ) : ℝ :=
  2 - 2 * Real.exp (-z) - z - z * Real.exp (-z) + (1 / 6 : ℝ) * z ^ 3
private def sigNumRes' (z : ℝ) : ℝ :=
  (1 + z) * Real.exp (-z) - 1 + (1 / 2 : ℝ) * z ^ 2
private def sigNumRes'' (z : ℝ) : ℝ := z * (1 - Real.exp (-z))

private lemma hasDerivAt_exp_neg (z : ℝ) :
    HasDerivAt (fun t : ℝ => Real.exp (-t)) (-Real.exp (-z)) z :=
  (hasDerivAt_id z).neg.exp.congr_deriv (by dsimp; ring)

private lemma hasDerivAt_sigNumRes (z : ℝ) : HasDerivAt sigNumRes (sigNumRes' z) z := by
  unfold sigNumRes sigNumRes'
  have hid := hasDerivAt_id z; have hexp := hasDerivAt_exp_neg z
  have h1 : HasDerivAt (fun t : ℝ => 2 - 2 * Real.exp (-t)) (0 - 2 * (-Real.exp (-z))) z :=
    (hasDerivAt_const z 2).sub (hexp.const_mul 2)
  have h2 := hid.mul hexp
  have h3 := (hasDerivAt_pow 3 z).const_mul (1 / 6 : ℝ)
  exact (((h1.sub hid).sub h2).add h3).congr_deriv (by dsimp; ring)

private lemma hasDerivAt_sigNumRes' (z : ℝ) : HasDerivAt sigNumRes' (sigNumRes'' z) z := by
  unfold sigNumRes' sigNumRes''
  have hid := hasDerivAt_id z; have hexp := hasDerivAt_exp_neg z
  have h1 := (hid.const_add 1).mul hexp
  have h2 := (hasDerivAt_pow 2 z).const_mul (1 / 2 : ℝ)
  exact ((h1.sub_const 1).add h2).congr_deriv (by dsimp; ring)

private lemma sigNumRes''_bounds {z : ℝ} (hz : |z| ≤ 1 / 2) :
    0 ≤ sigNumRes'' z ∧ sigNumRes'' z ≤ 2 * z ^ 2 := by
  unfold sigNumRes''; obtain ⟨hlo, hhi⟩ := abs_le.mp hz
  rcases le_total 0 z with hnn | hnp
  · have hexp_ge : 1 - z ≤ Real.exp (-z) := by linarith [Real.add_one_le_exp (-z)]
    have hexp_le : Real.exp (-z) ≤ 1 := Real.exp_le_one_iff.mpr (by linarith)
    refine ⟨mul_nonneg hnn (by linarith), ?_⟩
    have hmul := mul_le_mul_of_nonneg_left (show 1 - Real.exp (-z) ≤ z by linarith) hnn; nlinarith
  · set u := -z
    have hu0 : 0 ≤ u := by dsimp [u]; linarith
    have hu_half : u ≤ 1 / 2 := by dsimp [u]; linarith
    have hexp_ge1 : 1 ≤ Real.exp u := Real.one_le_exp hu0
    have h1mu_pos : 0 < 1 - u := by linarith
    have hexp_neg : 1 - u ≤ Real.exp (-u) := by linarith [Real.add_one_le_exp (-u)]
    have hprod_le1 : (1 - u) * Real.exp u ≤ 1 := by
      have hmul := mul_le_mul_of_nonneg_right hexp_neg (Real.exp_pos u).le
      rwa [← Real.exp_add, neg_add_cancel, Real.exp_zero] at hmul
    have hexp_le_2u : Real.exp u ≤ 1 + 2 * u :=
      le_of_mul_le_mul_left (le_trans hprod_le1 (by nlinarith)) h1mu_pos
    rw [show z * (1 - Real.exp (-z)) = u * (Real.exp u - 1) by dsimp [u]; ring]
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
    exact (((hasDerivAt_pow 3 x).const_mul (2 / 3 : ℝ)).congr_deriv (by push_cast; ring)).sub
      (hasDerivAt_sigNumRes' x)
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
    exact (((hasDerivAt_pow 4 x).const_mul (1 / 6 : ℝ)).congr_deriv (by push_cast; ring)).sub
      (hasDerivAt_sigNumRes x)
  have hgap0_zero : gap0 0 = 0 := by simp [gap0, hres_zero]
  rcases le_total 0 z with hnn | hnp
  · have hI_pos : Convex ℝ (Set.Icc (0 : ℝ) (1 / 2)) := convex_Icc _ _
    have hz_pos : z ∈ Set.Icc (0 : ℝ) (1 / 2) := ⟨hnn, hz_mem.2⟩
    have h0_pos : (0 : ℝ) ∈ Set.Icc (0 : ℝ) (1 / 2) := ⟨le_rfl, by norm_num⟩
    have hmono_res : MonotoneOn sigNumRes (Set.Icc (0 : ℝ) (1 / 2)) := by
      refine monotoneOn_of_deriv_nonneg hI_pos
        (fun x _ => (hasDerivAt_sigNumRes x).continuousAt.continuousWithinAt)
        (fun x _ => (hasDerivAt_sigNumRes x).differentiableAt.differentiableWithinAt) ?_
      intro x hx; rw [interior_Icc] at hx; rw [(hasDerivAt_sigNumRes x).deriv]
      linarith [hmono_d1 h0_mem ⟨by linarith [hx.1], le_of_lt hx.2⟩ (le_of_lt hx.1)]
    have hmono_g0 : MonotoneOn gap0 (Set.Icc (0 : ℝ) (1 / 2)) := by
      refine monotoneOn_of_deriv_nonneg hI_pos
        (fun x _ => (hderiv_gap0 x).continuousAt.continuousWithinAt)
        (fun x _ => (hderiv_gap0 x).differentiableAt.differentiableWithinAt) ?_
      intro x hx; rw [interior_Icc] at hx; rw [(hderiv_gap0 x).deriv]
      linarith [hmono_gap1 h0_mem ⟨by linarith [hx.1], le_of_lt hx.2⟩ (le_of_lt hx.1)]
    have hge0 : 0 ≤ sigNumRes z := by linarith [hmono_res h0_pos hz_pos hnn]
    rw [abs_of_nonneg hge0]
    have := hmono_g0 h0_pos hz_pos hnn; dsimp [gap0] at this; linarith
  · have hI_neg : Convex ℝ (Set.Icc (-(1 / 2 : ℝ)) 0) := convex_Icc _ _
    have hz_neg : z ∈ Set.Icc (-(1 / 2 : ℝ)) 0 := ⟨hz_mem.1, hnp⟩
    have h0_neg : (0 : ℝ) ∈ Set.Icc (-(1 / 2 : ℝ)) 0 := ⟨by norm_num, le_rfl⟩
    have hanti_res : AntitoneOn sigNumRes (Set.Icc (-(1 / 2 : ℝ)) 0) := by
      refine antitoneOn_of_deriv_nonpos hI_neg
        (fun x _ => (hasDerivAt_sigNumRes x).continuousAt.continuousWithinAt)
        (fun x _ => (hasDerivAt_sigNumRes x).differentiableAt.differentiableWithinAt) ?_
      intro x hx; rw [interior_Icc] at hx; rw [(hasDerivAt_sigNumRes x).deriv]
      linarith [hmono_d1 ⟨le_of_lt hx.1, by linarith [hx.2]⟩ h0_mem (le_of_lt hx.2)]
    have hanti_g0 : AntitoneOn gap0 (Set.Icc (-(1 / 2 : ℝ)) 0) := by
      refine antitoneOn_of_deriv_nonpos hI_neg
        (fun x _ => (hderiv_gap0 x).continuousAt.continuousWithinAt)
        (fun x _ => (hderiv_gap0 x).differentiableAt.differentiableWithinAt) ?_
      intro x hx; rw [interior_Icc] at hx; rw [(hderiv_gap0 x).deriv]
      linarith [hmono_gap1 ⟨le_of_lt hx.1, by linarith [hx.2]⟩ h0_mem (le_of_lt hx.2)]
    have hge0 : 0 ≤ sigNumRes z := by linarith [hanti_res hz_neg h0_neg hnp]
    rw [abs_of_nonneg hge0]
    have := hanti_g0 hz_neg h0_neg hnp; dsimp [gap0] at this; linarith

theorem sigmoid_cubic_remainder_div_cube_tendsto :
    Tendsto (fun z : ℝ => (sigmoid z - 1 / 2 - z / 4) / z ^ 3)
      (nhdsWithin 0 ({0} : Set ℝ)ᶜ) (nhds (-(1 / 48 : ℝ))) := by
  have hsplit : ∀ {z : ℝ}, z ≠ 0 →
      (sigmoid z - 1 / 2 - z / 4) / z ^ 3 =
        sigNumRes z / (4 * (1 + Real.exp (-z)) * z ^ 3) - 1 / (24 * (1 + Real.exp (-z))) := by
    intro z hz; have hden : 1 + Real.exp (-z) ≠ 0 := by positivity
    unfold sigmoid sigNumRes; field_simp [hz, hden]; ring
  have hterm1 : Tendsto (fun z : ℝ => sigNumRes z / (4 * (1 + Real.exp (-z)) * z ^ 3))
      (nhdsWithin 0 ({0} : Set ℝ)ᶜ) (nhds 0) := by
    have hupper : Tendsto (fun z : ℝ => (1 / 24 : ℝ) * |z|)
        (nhdsWithin 0 ({0} : Set ℝ)ᶜ) (nhds 0) := by
      have hc : Continuous (fun z : ℝ => (1 / 24 : ℝ) * |z|) := continuous_const.mul continuous_abs
      rw [show nhds (0 : ℝ) = nhds ((1 / 24 : ℝ) * |(0 : ℝ)|) by congr 1; norm_num]
      exact (hc.continuousAt (x := 0)).tendsto.mono_left nhdsWithin_le_nhds
    refine squeeze_zero_norm' ?_ hupper
    have hball : Set.Ioo (-(1 / 2 : ℝ)) (1 / 2) ∈ nhds (0 : ℝ) := Ioo_mem_nhds (by norm_num) (by norm_num)
    filter_upwards [nhdsWithin_le_nhds hball, self_mem_nhdsWithin] with z hzI hzne
    have hz_pos : 0 < |z| := abs_pos.mpr hzne
    have hres := sigNumRes_abs_le (abs_le.mpr ⟨le_of_lt hzI.1, le_of_lt hzI.2⟩)
    rw [Real.norm_eq_abs, abs_div, abs_mul, abs_pow,
      abs_of_pos (by positivity : 0 < 4 * (1 + Real.exp (-z)))]
    rw [show z ^ 4 = |z| ^ 4 by calc z ^ 4 = (z ^ 2) ^ 2 := by ring
      _ = (|z| ^ 2) ^ 2 := by rw [sq_abs]
      _ = |z| ^ 4 := by ring] at hres
    calc |sigNumRes z| / (4 * (1 + Real.exp (-z)) * |z| ^ 3)
        ≤ ((1 / 6 : ℝ) * |z| ^ 4) / (4 * |z| ^ 3) :=
          div_le_div₀ (by positivity) hres (by positivity)
            (mul_le_mul_of_nonneg_right (by linarith [Real.exp_pos (-z)]) (by positivity))
      _ = (1 / 24 : ℝ) * |z| := by field_simp [hz_pos.ne']; ring
  have hterm2 : Tendsto (fun z : ℝ => 1 / (24 * (1 + Real.exp (-z))))
      (nhdsWithin 0 ({0} : Set ℝ)ᶜ) (nhds (1 / 48 : ℝ)) := by
    have hcont : ContinuousAt (fun z : ℝ => 1 / (24 * (1 + Real.exp (-z)))) 0 :=
      continuousAt_const.div
        (continuousAt_const.mul (continuousAt_const.add (Real.continuous_exp.comp continuous_neg).continuousAt))
        (by positivity)
    rw [show (1 / 48 : ℝ) = 1 / (24 * (1 + Real.exp (-(0 : ℝ)))) by norm_num]
    exact hcont.tendsto.mono_left nhdsWithin_le_nhds
  have hsub := hterm1.sub hterm2; rw [zero_sub] at hsub
  refine hsub.congr' ?_
  filter_upwards [self_mem_nhdsWithin] with z hz; exact (hsplit hz).symm

theorem swiglu_odd_sub_cubic_div_pow5_tendsto_quinticForm {J E : Type*}
    [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (s : Finset J) (w u d : J → E) (v x : E) :
    Tendsto
      (fun t : ℝ =>
        ((inner ℝ v (gluMLP s (gatedAct sigmoid) w u d (t • x) -
            gluMLP s (gatedAct sigmoid) w u d (-(t • x))) / 2) -
          t ^ 3 * swigluCubicForm s w u d v x) / t ^ 5)
      (nhdsWithin 0 ({0} : Set ℝ)ᶜ)
      (nhds (swigluQuinticForm s w u d v x)) := by
  have hscaled : ∀ a : ℝ,
      Tendsto (fun t : ℝ => (sigmoid (t * a) - 1 / 2 - (t * a) / 4) / t ^ 3)
        (nhdsWithin 0 ({0} : Set ℝ)ᶜ) (nhds (-(1 / 48 : ℝ) * a ^ 3)) := fun a => by
    by_cases ha : a = 0
    · subst ha; rw [show -(1 / 48 : ℝ) * (0 : ℝ) ^ 3 = 0 by norm_num]
      refine tendsto_const_nhds.congr' ?_
      filter_upwards [self_mem_nhdsWithin] with t _
      rw [mul_zero, unitSumGate_zero unitSumGate_sigmoid]; norm_num
    · have hmap : Tendsto (fun t : ℝ => t * a) (nhdsWithin 0 ({0} : Set ℝ)ᶜ)
          (nhdsWithin 0 ({0} : Set ℝ)ᶜ) := tendsto_nhdsWithin_iff.mpr
        ⟨by rw [show nhds (0 : ℝ) = nhds ((0 : ℝ) * a) by congr 1; ring]
            exact ((continuous_id.mul continuous_const).continuousAt (x := 0)).tendsto.mono_left
              nhdsWithin_le_nhds,
         by filter_upwards [self_mem_nhdsWithin] with t ht; exact mul_ne_zero ht ha⟩
      refine ((sigmoid_cubic_remainder_div_cube_tendsto.comp hmap).mul_const (a ^ 3)).congr' ?_
      filter_upwards [self_mem_nhdsWithin] with t ht
      dsimp only [Function.comp_apply]; field_simp [ht, ha]
  have htarget : swigluQuinticForm s w u d v x =
      ∑ j ∈ s, inner ℝ v (d j) * (inner ℝ (w j) x * inner ℝ (u j) x) *
        (-(1 / 48 : ℝ) * (inner ℝ (w j) x) ^ 3) := by
    unfold swigluQuinticForm; rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun _ _ => by ring
  rw [htarget]
  refine (tendsto_finsetSum s fun j _ =>
    tendsto_const_nhds.mul (hscaled (inner ℝ (w j) x))).congr' ?_
  filter_upwards [self_mem_nhdsWithin] with t ht
  rw [glu_odd_inner s unitSumGate_sigmoid]
  unfold swigluCubicForm
  rw [Finset.sum_div, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib, Finset.sum_div]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_right, real_inner_smul_right]; field_simp [ht]

/-- Explicit `2×` overcomplete integer witness (`d = 3, k = 6 > 3`). -/
def witOvercompleteA : Matrix (Fin 3) (Fin 6) ℝ :=
  !![1, 0, 0, 1, 1, 0;
     0, 1, 0, 1, 0, 1;
     0, 0, 1, 0, 1, 1]

def witOvercompleteLA : Matrix (Fin 6) (Fin 3 × Fin 3) ℝ :=
  Matrix.of fun i pq =>
    (![!![1, -1, -1; 0, 0, 0; 0, 0, 0],
       !![0, -1, 0; 0, 1, -1; 0, 0, 0],
       !![0, 0, -1; 0, 0, -1; 0, 0, 1],
       !![0, 1, 0; 0, 0, 0; 0, 0, 0],
       !![0, 0, 1; 0, 0, 0; 0, 0, 0],
       !![0, 0, 0; 0, 0, 1; 0, 0, 0]] i) pq.1 pq.2

theorem witOvercompleteA_khatriRao_left_inv :
    witOvercompleteLA * khatriRao witOvercompleteA witOvercompleteA = 1 := by
  ext i j; revert i j
  simp [Matrix.mul_apply, Fintype.sum_prod_type, Fin.sum_univ_three, Fin.forall_fin_succ,
    witOvercompleteLA, witOvercompleteA, khatriRao, Matrix.one_apply]

theorem overcomplete_3d_6atom_separation :
    witOvercompleteLA * khatriRao witOvercompleteA witOvercompleteA = 1 ∧
      ∀ (M : Matrix (Fin 3) (Fin 3) ℝ) (v : Fin 6 → Fin 3 → ℝ) (μ : Fin 6 → ℝ),
        Function.Injective μ → (∀ i : Fin 6, v i ≠ 0) →
        ¬ (∀ i : Fin 6, M *ᵥ (v i) = μ i • (v i)) :=
  ⟨witOvercompleteA_khatriRao_left_inv,
    fun M v μ hdist hnz => overcomplete_single_pencil_impossible (by omega) M v μ hdist hnz⟩

/-! ### Subspace-Sketched Overcomplete Full-Width Recovery -/

def kronSketch {m₁ m₂ d₁ d₂ : Type*} (S₁ : Matrix m₁ d₁ ℝ) (S₂ : Matrix m₂ d₂ ℝ) :
    Matrix (m₁ × m₂) (d₁ × d₂) ℝ :=
  Matrix.of fun pq uv => S₁ pq.1 uv.1 * S₂ pq.2 uv.2

theorem sketched_khatriRao_comm {m₁ m₂ d₁ d₂ k : Type*} [Fintype d₁] [Fintype d₂]
    (S₁ : Matrix m₁ d₁ ℝ) (S₂ : Matrix m₂ d₂ ℝ) (A : Matrix d₁ k ℝ) (B : Matrix d₂ k ℝ)
    (pq : m₁ × m₂) (i : k) :
    khatriRao (S₁ * A) (S₂ * B) pq i =
      ∑ uv : d₁ × d₂, (S₁ pq.1 uv.1 * S₂ pq.2 uv.2) * khatriRao A B uv i := by
  simp only [khatriRao_apply, Matrix.mul_apply, Fintype.sum_prod_type]
  rw [Finset.sum_mul]
  refine Finset.sum_congr rfl fun u _ => ?_
  rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun v _ => by ring

theorem khatriRao_mul_eq_kronSketch {m₁ m₂ d₁ d₂ k : Type*} [Fintype d₁] [Fintype d₂]
    (S₁ : Matrix m₁ d₁ ℝ) (S₂ : Matrix m₂ d₂ ℝ) (A : Matrix d₁ k ℝ) (B : Matrix d₂ k ℝ) :
    khatriRao (S₁ * A) (S₂ * B) = kronSketch S₁ S₂ * khatriRao A B := by
  ext pq i; simpa [Matrix.mul_apply, kronSketch] using sketched_khatriRao_comm S₁ S₂ A B pq i

theorem sketched_jennrich_unique_atom {m d_in k : Type*}
    [Fintype d_in] [Fintype m] [Fintype k] [DecidableEq k]
    (S : Matrix m d_in ℝ) (A : Matrix d_in k ℝ) (LA_sk : Matrix k (m × m) ℝ)
    (hLA : LA_sk * khatriRao (S * A) (S * A) = 1)
    (ρ : k → ℝ) (hdist : Function.Injective ρ) {w : k → ℝ} (hw : w ≠ 0) {μ : ℝ}
    (heig : Matrix.diagonal ρ *ᵥ w = μ • w) :
    ∃! i₀ : k, ∃ c : ℝ, c ≠ 0 ∧
      khatriRao (S * A) (S * A) *ᵥ w = c • (fun pq : m × m => (S * A) pq.1 i₀ * (S * A) pq.2 i₀) :=
  khatriRao_jennrich_overcomplete_unique_atom (S * A) LA_sk hLA ρ hdist hw heig

theorem sketched_unmixes_full_width_factor {m d_in d_full k : Type*}
    [Fintype d_in] [Fintype m] [Fintype k] [DecidableEq k]
    (S : Matrix m d_in ℝ) (A : Matrix d_in k ℝ) (LA_sk : Matrix k (m × m) ℝ)
    (W_full : Matrix d_full k ℝ) (γ : k → ℝ) (hLA : LA_sk * khatriRao (S * A) (S * A) = 1) :
    LA_sk * (khatriRao (S * A) (S * A) * Matrix.diagonal γ * W_fullᵀ) =
      Matrix.diagonal γ * W_fullᵀ := by
  calc LA_sk * (khatriRao (S * A) (S * A) * Matrix.diagonal γ * W_fullᵀ)
      = (LA_sk * khatriRao (S * A) (S * A)) * (Matrix.diagonal γ * W_fullᵀ) := by
          simp only [Matrix.mul_assoc]
    _ = Matrix.diagonal γ * W_fullᵀ := by rw [hLA, Matrix.one_mul]

theorem swigluQuintic_hybrid_slice_eq {m d_in d_out k : Type*}
    [Fintype m] [Fintype d_in] [Fintype d_out] [Fintype k] [DecidableEq k]
    (S : Matrix m d_in ℝ) (A B : Matrix d_in k ℝ) (D : Matrix d_out k ℝ)
    (q_dir h_up : d_in → ℝ) (g_out : d_out → ℝ) (pq : m × m) (u : d_in) :
    (-(1 / 48 : ℝ) * ∑ i : k,
        (Dᵀ *ᵥ g_out) i * ((S * A) pq.1 i * (S * A) pq.2 i * (Aᵀ *ᵥ q_dir) i * A u i) *
          (Bᵀ *ᵥ h_up) i) =
      (khatriRao (S * A) (S * A) *
        Matrix.diagonal (fun i : k => -(1 / 48 : ℝ) * (Dᵀ *ᵥ g_out) i * (Aᵀ *ᵥ q_dir) i * (Bᵀ *ᵥ h_up) i) *
        Aᵀ) pq u := by
  simp only [Matrix.mul_apply, khatriRao_apply, Matrix.diagonal_apply, Matrix.transpose_apply,
    mul_ite, mul_zero, Finset.sum_ite_eq', Finset.mem_univ, ↓reduceIte]
  rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun _ _ => by ring

theorem swigluCubic_sketched_up_slice_eq {m d_in d_out k : Type*}
    [Fintype m] [Fintype d_in] [Fintype d_out] [Fintype k] [DecidableEq k]
    (S : Matrix m d_in ℝ) (A B : Matrix d_in k ℝ) (D : Matrix d_out k ℝ)
    (g_out : d_out → ℝ) (pq : m × m) (u : d_in) :
    ((1 / 4 : ℝ) * ∑ i : k, (Dᵀ *ᵥ g_out) i * ((S * A) pq.1 i * (S * A) pq.2 i) * B u i) =
      (khatriRao (S * A) (S * A) *
        Matrix.diagonal (fun i : k => (1 / 4 : ℝ) * (Dᵀ *ᵥ g_out) i) * Bᵀ) pq u := by
  simp only [Matrix.mul_apply, khatriRao_apply, Matrix.diagonal_apply, Matrix.transpose_apply,
    mul_ite, mul_zero, Finset.sum_ite_eq', Finset.mem_univ, ↓reduceIte]
  rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun _ _ => by ring

/-- Order-2 even-bilinear signed gate-norm recovery identity. -/
theorem even_bilinear_signed_gate_scale_identity {d_in d_out : Type*} [Fintype d_in]
    (φ : ℝ → ℝ) (u b_hat x : d_in → ℝ) (d : d_out → ℝ)
    {γ β : ℝ} (hγ : γ ≠ 0) (hβ : β ≠ 0) :
    let w_g := γ • u
    let w_u := β • b_hat
    let d_tilde := (γ ^ 2 * β) • d
    let inv_γ := 1 / γ
    ((1 / 2 : ℝ) * (w_g ⬝ᵥ x) * (w_u ⬝ᵥ x)) • d =
      inv_γ • (((1 / 2 : ℝ) * (u ⬝ᵥ x) * (b_hat ⬝ᵥ x)) • d_tilde) ∧
    (φ ((1 / inv_γ) • u ⬝ᵥ x) * (b_hat ⬝ᵥ x)) • ((inv_γ ^ 2) • d_tilde) =
      (φ (w_g ⬝ᵥ x) * (w_u ⬝ᵥ x)) • d := by
  intro w_g w_u d_tilde inv_γ
  have h1 : 1 / inv_γ = γ := one_div_one_div γ
  constructor
  · ext o; simp only [w_g, w_u, d_tilde, inv_γ, smul_dotProduct, smul_eq_mul, Pi.smul_apply]
    field_simp [hγ]
  · ext o; rw [h1]
    change φ (w_g ⬝ᵥ x) * (b_hat ⬝ᵥ x) * (inv_γ ^ 2 * (γ ^ 2 * β * d o)) =
      φ (w_g ⬝ᵥ x) * (w_u ⬝ᵥ x) * d o
    rw [show w_u ⬝ᵥ x = β * (b_hat ⬝ᵥ x) from smul_dotProduct β b_hat x]
    dsimp only [inv_γ]; field_simp [hγ, hβ]

end OvercompleteKhatriRao

/-! ## Section 5: Order-`(2m+1)` Symmetric-Power Overcomplete Lifting & Welch Coherence Criterion -/

section Order2mPlus1Lifting

/-- Exact dimension of `Sym^m(ℝ^d)`: `C(d + m - 1, m)`. -/
def symPowerDim (d m : ℕ) : ℕ := Nat.choose (d + m - 1) m

private lemma choose_d_plus_1_two_lt_three {d : ℕ} (hd : 2 ≤ d) :
    Nat.choose (d + 1) 2 < Nat.choose (d + 2) 3 := by
  have h1 : 2 * Nat.choose (d + 1) 2 = (d + 1) * d := by
    have := Nat.choose_two_right (d + 1)
    have hsub : d + 1 - 1 = d := by omega
    rw [hsub] at this
    have hdvd : 2 ∣ (d + 1) * d := by
      rcases Nat.even_or_odd d with ⟨r, rfl⟩ | ⟨r, rfl⟩
      · exact ⟨(r + r + 1) * r, by ring⟩
      · exact ⟨(r + 1) * (2 * r + 1), by ring⟩
    omega
  have h2 : 6 * Nat.choose (d + 2) 3 = (d + 2) * (d + 1) * d := by
    have hrec := Nat.choose_succ_right_eq (d + 2) 2
    have hsub : d + 2 - 2 = d := by omega
    rw [hsub] at hrec
    have h2' : 2 * Nat.choose (d + 2) 2 = (d + 2) * (d + 1) := by
      have := Nat.choose_two_right (d + 2)
      have hsub2 : d + 2 - 1 = d + 1 := by omega
      rw [hsub2] at this
      have hdvd : 2 ∣ (d + 2) * (d + 1) := by
        rcases Nat.even_or_odd d with ⟨r, rfl⟩ | ⟨r, rfl⟩
        · exact ⟨(r + 1) * (2 * r + 1), by ring⟩
        · exact ⟨(2 * r + 3) * (r + 1), by ring⟩
      omega
    nlinarith
  nlinarith

private lemma symPowerDim_step_lt {d m : ℕ} (hd : 2 ≤ d) (hm : 1 ≤ m) :
    Nat.choose (d + m - 1) m < Nat.choose (d + m) (m + 1) := by
  have hpascal : Nat.choose (d + m) (m + 1) =
      Nat.choose (d + m - 1) m + Nat.choose (d + m - 1) (m + 1) := by
    have hrew : d + m = (d + m - 1) + 1 := by omega
    conv_lhs => rw [hrew]; exact Nat.choose_succ_succ (d + m - 1) m
  have hpos : 0 < Nat.choose (d + m - 1) (m + 1) := Nat.choose_pos (by omega)
  omega

theorem order_2m_plus_1_strictly_beats_sym2 (d m : ℕ) (hd : 2 ≤ d) (hm : 3 ≤ m) :
    Nat.choose (d + 1) 2 < symPowerDim d m := by
  unfold symPowerDim
  induction m with
  | zero => omega
  | succ k ih =>
      by_cases hk : k = 2
      · subst hk; simpa using choose_d_plus_1_two_lt_three hd
      · have hprev := ih (by omega)
        have hstep := symPowerDim_step_lt hd (by omega : 1 ≤ k)
        have hrew : d + (k + 1) - 1 = d + k := by omega
        rw [hrew]; exact lt_trans hprev hstep

theorem witness_d4_m3_beats_sym2 :
    symPowerDim 4 2 = 10 ∧ symPowerDim 4 3 = 20 ∧ symPowerDim 4 2 < 14 ∧ 14 ≤ symPowerDim 4 3 := by
  decide

/-- `m`-fold self-Khatri–Rao lifted matrix `(K_m A)_{α, i} = ∏ t : Fin m, A (α t) i`. -/
def mfoldKhatriRao {d k : Type*} (m : ℕ) (A : Matrix d k ℝ) : Matrix (Fin m → d) k ℝ :=
  Matrix.of fun α i => ∏ t : Fin m, A (α t) i

@[simp] theorem mfoldKhatriRao_apply {d k : Type*} (m : ℕ) (A : Matrix d k ℝ)
    (α : Fin m → d) (i : k) : mfoldKhatriRao m A α i = ∏ t : Fin m, A (α t) i := rfl

/-- **Exact `m`-Fold Gram–Hadamard Power Law:** `((K_m A)ᵀ (K_m A))_{ij} = ((Aᵀ A)_{ij})^m`. -/
theorem mfoldKhatriRao_gram_eq_hadamard_pow {d k : Type*} [Fintype d]
    (m : ℕ) (A : Matrix d k ℝ) (i j : k) :
    ((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i j = ((Aᵀ * A) i j) ^ m := by
  simp only [Matrix.mul_apply, Matrix.transpose_apply, mfoldKhatriRao_apply]
  calc (∑ α : Fin m → d, (∏ t : Fin m, A (α t) i) * (∏ t : Fin m, A (α t) j))
      = ∑ α : Fin m → d, ∏ t : Fin m, (A (α t) i * A (α t) j) :=
        Finset.sum_congr rfl fun _ _ => (Finset.prod_mul_distrib).symm
    _ = ∏ _t : Fin m, (∑ p : d, A p i * A p j) :=
        (Fintype.prod_sum (fun (_ : Fin m) (p : d) => A p i * A p j)).symm
    _ = (∑ p : d, A p i * A p j) ^ m := by simp [Finset.prod_const, Fintype.card_fin]

def symPowMatrix {d k : ℕ} (m : ℕ) (A : Matrix (Fin d) (Fin k) ℝ) :
    Matrix (Sym (Fin d) m) (Fin k) ℝ :=
  Matrix.of fun s i => (s.val.map (fun p => A p i)).prod

/-- **Overcomplete Rank Ceiling Impossibility:** no left inverse exists for `k > C(d + m - 1, m)`. -/
theorem order_2m_plus_1_overcomplete_rank_ceiling_impossible {d k m : ℕ}
    (hgt : Fintype.card (Sym (Fin d) m) < k) (A : Matrix (Fin d) (Fin k) ℝ) :
    ¬ ∃ L : Matrix (Fin k) (Sym (Fin d) m) ℝ, L * symPowMatrix m A = 1 := by
  rintro ⟨L, hL⟩
  have hinj : Function.Injective (symPowMatrix m A).mulVecLin := fun u v huv => by
    have h1 := congrArg L.mulVecLin huv
    simpa only [Matrix.mulVecLin_apply, Matrix.mulVec_mulVec, hL, Matrix.one_mulVec] using h1
  have hle : Module.finrank ℝ (Fin k → ℝ) ≤ Module.finrank ℝ (Sym (Fin d) m → ℝ) :=
    LinearMap.finrank_le_finrank_of_injective hinj
  simp only [Module.finrank_pi, Fintype.card_fin] at hle; omega

theorem card_sym_eq_symPowerDim {d m : ℕ} (_hd : 0 < d) :
    Fintype.card (Sym (Fin d) m) = symPowerDim d m := by
  rw [Sym.card_sym_eq_choose, Fintype.card_fin]; rfl

/-- **Welch Coherence `m`-Fold Recovery Criterion:** `(k - 1) μ^m < 1` forces full column rank of `K_m A`. -/
theorem welch_coherence_mfold_gram_injective {d k m : ℕ}
    (A : Matrix (Fin d) (Fin k) ℝ) (μ : ℝ) (hμ : 0 ≤ μ)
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
    by_contra hall; push Not at hall; exact hne (funext hall)
  have hkpos : Nonempty (Fin k) := ⟨hex.choose⟩
  obtain ⟨i₀, _, hi₀max⟩ := Finset.exists_max_image (Finset.univ : Finset (Fin k))
    (fun i => |w i|) Finset.univ_nonempty
  have hw0 : 0 < |w i₀| := by
    rcases hex with ⟨j, hj⟩; exact lt_of_lt_of_le (abs_pos.mpr hj) (hi₀max j (Finset.mem_univ j))
  have hrow := congrFun hsub i₀
  simp only [Matrix.mulVec, dotProduct, Pi.zero_apply] at hrow
  have hsplit :
      ((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i₀ i₀ * w i₀ +
        ∑ j ∈ Finset.univ.erase i₀,
          ((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i₀ j * w j = 0 :=
    (Finset.add_sum_erase Finset.univ
      (fun j => ((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i₀ j * w j) (Finset.mem_univ i₀)).trans hrow
  have hdiag : ((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i₀ i₀ = 1 := by
    rw [mfoldKhatriRao_gram_eq_hadamard_pow, hunit i₀, one_pow]
  rw [hdiag, one_mul] at hsplit
  have habs_le : |w i₀| ≤
      ∑ j ∈ Finset.univ.erase i₀,
        |((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i₀ j| * |w j| := by
    rw [show w i₀ = -(∑ j ∈ Finset.univ.erase i₀,
      ((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i₀ j * w j) by linarith, abs_neg]
    calc _ ≤ ∑ j ∈ Finset.univ.erase i₀,
            |((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i₀ j * w j| := Finset.abs_sum_le_sum_abs _ _
      _ = _ := Finset.sum_congr rfl fun _ _ => abs_mul _ _
  have hoff : ∑ j ∈ Finset.univ.erase i₀,
      |((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i₀ j| * |w j| ≤
      ((k - 1 : ℕ) : ℝ) * μ ^ m * |w i₀| := by
    calc _ ≤ ∑ _j ∈ Finset.univ.erase i₀, (μ ^ m * |w i₀|) := Finset.sum_le_sum fun j hj => by
          have hg : |((mfoldKhatriRao m A)ᵀ * mfoldKhatriRao m A) i₀ j| ≤ μ ^ m := by
            rw [mfoldKhatriRao_gram_eq_hadamard_pow, abs_pow]
            exact pow_le_pow_left₀ (abs_nonneg _) (hcoh i₀ j (Finset.ne_of_mem_erase hj).symm) m
          exact mul_le_mul hg (hi₀max j (Finset.mem_univ j)) (abs_nonneg _) (pow_nonneg hμ m)
      _ = ((k - 1 : ℕ) : ℝ) * μ ^ m * |w i₀| := by
          rw [Finset.sum_const, nsmul_eq_mul, Finset.card_erase_of_mem (Finset.mem_univ i₀),
            Finset.card_fin]; ring
  linarith [mul_lt_mul_of_pos_right hwelch hw0]

end Order2mPlus1Lifting

/-! ## Section 6: Orthogonal Jacobi Multi-Slice Unmixing (`JADE`) & Order-3 vs. Order-5 Commutativity Separation -/

section OrthogonalJacobiJADE

def frobNormSq {r : ℕ} (M : Matrix (Fin r) (Fin r) ℝ) : ℝ :=
  ∑ i : Fin r, ∑ j : Fin r, (M i j) ^ 2

def diagContrast {p r : ℕ} (Q : Matrix (Fin r) (Fin r) ℝ)
    (M : Fin p → Matrix (Fin r) (Fin r) ℝ) : ℝ :=
  ∑ l : Fin p, ∑ i : Fin r, ((Q.transpose * M l * Q) i i) ^ 2

def offDiagLoss {p r : ℕ} (Q : Matrix (Fin r) (Fin r) ℝ)
    (M : Fin p → Matrix (Fin r) (Fin r) ℝ) : ℝ :=
  ∑ l : Fin p, ∑ i : Fin r, ∑ j ∈ Finset.univ.erase i, ((Q.transpose * M l * Q) i j) ^ 2

theorem frobNormSq_nonneg {r : ℕ} (M : Matrix (Fin r) (Fin r) ℝ) : 0 ≤ frobNormSq M :=
  Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => sq_nonneg _

theorem offDiagLoss_nonneg {p r : ℕ} (Q : Matrix (Fin r) (Fin r) ℝ)
    (M : Fin p → Matrix (Fin r) (Fin r) ℝ) : 0 ≤ offDiagLoss Q M :=
  Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ =>
    Finset.sum_nonneg fun _ _ => sq_nonneg _

theorem frobNormSq_eq_trace {r : ℕ} (M : Matrix (Fin r) (Fin r) ℝ) :
    frobNormSq M = Matrix.trace (M.transpose * M) := by
  unfold frobNormSq
  simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, Matrix.transpose_apply, ← sq]
  exact Finset.sum_comm

theorem frobNormSq_eq_diag_add_offdiag {r : ℕ} (N : Matrix (Fin r) (Fin r) ℝ) :
    frobNormSq N =
      (∑ i : Fin r, (N i i) ^ 2) + (∑ i : Fin r, ∑ j ∈ Finset.univ.erase i, (N i j) ^ 2) := by
  unfold frobNormSq; rw [← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun i _ =>
    (Finset.add_sum_erase Finset.univ (fun j => (N i j) ^ 2) (Finset.mem_univ i)).symm

theorem orthogonal_frobNormSq_invariance {r : ℕ} (Q M : Matrix (Fin r) (Fin r) ℝ)
    (_hQ : Q.transpose * Q = 1) (hQt : Q * Q.transpose = 1) :
    frobNormSq (Q.transpose * M * Q) = frobNormSq M := by
  rw [frobNormSq_eq_trace, frobNormSq_eq_trace,
    Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose]
  calc Matrix.trace (Q.transpose * (M.transpose * Q) * (Q.transpose * M * Q))
      = Matrix.trace (Q.transpose * M.transpose * (Q * Q.transpose) * M * Q) := by
          simp only [Matrix.mul_assoc]
    _ = Matrix.trace ((Q.transpose * (M.transpose * M)) * Q) := by
          rw [hQt, Matrix.mul_one]; simp only [Matrix.mul_assoc]
    _ = Matrix.trace (Q * (Q.transpose * (M.transpose * M))) := Matrix.trace_mul_comm _ _
    _ = Matrix.trace ((Q * Q.transpose) * (M.transpose * M)) := by simp only [Matrix.mul_assoc]
    _ = Matrix.trace (M.transpose * M) := by rw [hQt, Matrix.one_mul]

/-- **Multi-Slice Frobenius Conservation Law:** `diagContrast + offDiagLoss = ∑ ‖M_l‖_F²`. -/
theorem multiSlice_diag_plus_offdiag_conservation {p r : ℕ}
    (Q : Matrix (Fin r) (Fin r) ℝ) (hQ : Q.transpose * Q = 1) (hQt : Q * Q.transpose = 1)
    (M : Fin p → Matrix (Fin r) (Fin r) ℝ) :
    diagContrast Q M + offDiagLoss Q M = ∑ l : Fin p, frobNormSq (M l) := by
  unfold diagContrast offDiagLoss; rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun l _ => ?_
  rw [← frobNormSq_eq_diag_add_offdiag (Q.transpose * M l * Q)]
  exact orthogonal_frobNormSq_invariance Q (M l) hQ hQt

theorem frobNormSq_diagonal {r : ℕ} (d : Fin r → ℝ) :
    frobNormSq (Matrix.diagonal d) = ∑ i : Fin r, (d i) ^ 2 := by
  unfold frobNormSq
  refine Finset.sum_congr rfl fun i _ => ?_
  have h1 : (∑ j : Fin r, (Matrix.diagonal d i j) ^ 2) =
      ∑ j : Fin r, if j = i then (d i) ^ 2 else 0 := Finset.sum_congr rfl fun j _ => by
    by_cases hij : i = j
    · subst hij; simp
    · simp [Matrix.diagonal_apply_ne _ hij, Ne.symm hij]
  rw [h1, Finset.sum_ite_eq' Finset.univ i]; simp

theorem joint_diag_contrast_upper_bound {p r : ℕ}
    (U Q : Matrix (Fin r) (Fin r) ℝ)
    (hU : U.transpose * U = 1) (hUt : U * U.transpose = 1)
    (hQ : Q.transpose * Q = 1) (hQt : Q * Q.transpose = 1)
    (lam : Fin p → Fin r → ℝ) :
    let M : Fin p → Matrix (Fin r) (Fin r) ℝ :=
      fun l => U * Matrix.diagonal (lam l) * U.transpose
    diagContrast Q M ≤ ∑ l : Fin p, ∑ i : Fin r, (lam l i) ^ 2 ∧
    (diagContrast Q M = ∑ l : Fin p, ∑ i : Fin r, (lam l i) ^ 2 ↔ offDiagLoss Q M = 0) := by
  intro M
  have hM_frob : ∀ l : Fin p, frobNormSq (M l) = ∑ i : Fin r, (lam l i) ^ 2 := fun l => by
    dsimp [M]
    have hinv := orthogonal_frobNormSq_invariance U.transpose (Matrix.diagonal (lam l))
      (by rw [Matrix.transpose_transpose]; exact hUt)
      (by rw [Matrix.transpose_transpose]; exact hU)
    rw [Matrix.transpose_transpose] at hinv; rw [hinv, frobNormSq_diagonal]
  have hcons := multiSlice_diag_plus_offdiag_conservation Q hQ hQt M
  simp_rw [hM_frob] at hcons
  have hoff_nn := offDiagLoss_nonneg Q M
  exact ⟨by linarith, ⟨fun h => by linarith, fun h => by linarith⟩⟩

theorem eq_diagonal_of_offDiagLoss_eq_zero {p r : ℕ}
    (Q : Matrix (Fin r) (Fin r) ℝ) (M : Fin p → Matrix (Fin r) (Fin r) ℝ)
    (hoff0 : offDiagLoss Q M = 0) (l : Fin p) :
    Q.transpose * M l * Q = Matrix.diagonal (fun i => (Q.transpose * M l * Q) i i) := by
  have hl0 : (∑ i : Fin r, ∑ j ∈ Finset.univ.erase i, ((Q.transpose * M l * Q) i j) ^ 2) = 0 :=
    (Finset.sum_eq_zero_iff_of_nonneg fun _ _ =>
      Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => sq_nonneg _).mp hoff0 l (Finset.mem_univ l)
  ext i j; by_cases hij : i = j
  · subst hij; simp
  · rw [Matrix.diagonal_apply_ne _ hij]
    have hi0 := (Finset.sum_eq_zero_iff_of_nonneg fun _ _ =>
      Finset.sum_nonneg fun _ _ => sq_nonneg _).mp hl0 i (Finset.mem_univ i)
    exact sq_eq_zero_iff.mp ((Finset.sum_eq_zero_iff_of_nonneg fun _ _ => sq_nonneg _).mp
      hi0 j (Finset.mem_erase.mpr ⟨Ne.symm hij, Finset.mem_univ j⟩))

/-- **Multi-Slice Joint Diagonalization Uniqueness up to Signed Permutations.** -/
theorem joint_diag_unique_signed_perm {p r : ℕ}
    (lam mu : Fin p → Fin r → ℝ)
    (hsep : ∀ m m' : Fin r, m ≠ m' → ∃ l : Fin p, lam l m ≠ lam l m')
    (S : Matrix (Fin r) (Fin r) ℝ) (hSt : S * S.transpose = 1)
    (hdiag : ∀ l : Fin p, S.transpose * Matrix.diagonal (lam l) * S = Matrix.diagonal (mu l)) :
    ∀ m j : Fin r, S m j ≠ 0 → ∀ m' : Fin r, m' ≠ m → S m' j = 0 := by
  have hintertwine : ∀ (l : Fin p) (a j : Fin r), lam l a * S a j = S a j * mu l j := fun l a j => by
    have hmul : Matrix.diagonal (lam l) * S = S * Matrix.diagonal (mu l) := by
      calc Matrix.diagonal (lam l) * S
          = (S * S.transpose) * Matrix.diagonal (lam l) * S := by rw [hSt, Matrix.one_mul]
        _ = S * (S.transpose * Matrix.diagonal (lam l) * S) := by simp only [Matrix.mul_assoc]
        _ = S * Matrix.diagonal (mu l) := by rw [hdiag l]
    simpa [Matrix.diagonal_mul, Matrix.mul_diagonal] using congrFun (congrFun hmul a) j
  intro m j hSmj m' hne; by_contra hSm'j
  obtain ⟨l, hlam_ne⟩ := hsep m m' (Ne.symm hne)
  have hmu1 : mu l j = lam l m := mul_left_cancel₀ hSmj (by linarith [hintertwine l m j])
  have hmu2 : mu l j = lam l m' := mul_left_cancel₀ hSm'j (by linarith [hintertwine l m' j])
  exact hlam_ne (hmu1.symm.trans hmu2)

theorem orthogonal_perturbation_offdiag_bound {p r : ℕ}
    (Q : Matrix (Fin r) (Fin r) ℝ) (hQ : Q.transpose * Q = 1) (hQt : Q * Q.transpose = 1)
    (E : Fin p → Matrix (Fin r) (Fin r) ℝ) :
    offDiagLoss Q E ≤ ∑ l : Fin p, frobNormSq (E l) := by
  have hcons := multiSlice_diag_plus_offdiag_conservation Q hQ hQt E
  have hdiag_nn : 0 ≤ diagContrast Q E :=
    Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => sq_nonneg _
  linarith

def givens2 (c s : ℝ) : Matrix (Fin 2) (Fin 2) ℝ := !![c, -s; s, c]

theorem givens2_orthogonal (c s : ℝ) (hcs : c ^ 2 + s ^ 2 = 1) :
    (givens2 c s).transpose * givens2 c s = 1 ∧ givens2 c s * (givens2 c s).transpose = 1 := by
  constructor <;>
    (ext i j; fin_cases i <;> fin_cases j <;>
      (simp [givens2, Matrix.mul_apply, Fin.sum_univ_two]; first | linear_combination hcs | ring))

theorem givens2_diag_contrast_gain (a b d c s : ℝ) (hcs : c ^ 2 + s ^ 2 = 1) :
    let A : Matrix (Fin 2) (Fin 2) ℝ := !![a, b; b, d]
    let B : Matrix (Fin 2) (Fin 2) ℝ := (givens2 c s).transpose * A * givens2 c s
    ((B 0 0) ^ 2 + (B 1 1) ^ 2) - (a ^ 2 + d ^ 2) =
      2 * b ^ 2 - 2 * ((c ^ 2 - s ^ 2) * b - c * s * (a - d)) ^ 2 := by
  intro A B
  have hB00 : B 0 0 = c ^ 2 * a + 2 * c * s * b + s ^ 2 * d := by
    simp [B, A, givens2, Matrix.mul_apply, Fin.sum_univ_two]; ring
  have hB11 : B 1 1 = s ^ 2 * a - 2 * c * s * b + c ^ 2 * d := by
    simp [B, A, givens2, Matrix.mul_apply, Fin.sum_univ_two]; ring
  have hpoly :
      (c ^ 2 * a + 2 * c * s * b + s ^ 2 * d) ^ 2 + (s ^ 2 * a - 2 * c * s * b + c ^ 2 * d) ^ 2 +
        2 * ((c ^ 2 - s ^ 2) * b - c * s * (a - d)) ^ 2 =
      (c ^ 2 + s ^ 2) ^ 2 * (a ^ 2 + d ^ 2 + 2 * b ^ 2) := by ring
  rw [hB00, hB11]; rw [hcs, one_pow, one_mul] at hpoly; linarith

private lemma diagonal_mul_comm_real {r : ℕ} (d0 d1 : Fin r → ℝ) :
    Matrix.diagonal d0 * Matrix.diagonal d1 = Matrix.diagonal d1 * Matrix.diagonal d0 := by
  ext i j; by_cases hij : i = j
  · subst hij; simp [mul_comm]
  · simp [Matrix.diagonal_apply_ne _ hij]

/-- **Non-Commutativity Obstruction:** non-commuting slices force strictly positive `offDiagLoss`
for every `Q ∈ O(r)`. -/
theorem noncommuting_slices_positive_offdiag_loss {r : ℕ}
    (M0 M1 : Matrix (Fin r) (Fin r) ℝ) (hne : M0 * M1 ≠ M1 * M0)
    (Q : Matrix (Fin r) (Fin r) ℝ) (hQt : Q * Q.transpose = 1) :
    0 < offDiagLoss Q (![M0, M1]) := by
  refine lt_of_le_of_ne (offDiagLoss_nonneg Q (![M0, M1])) fun hzero => hne ?_
  have hoff0 : offDiagLoss Q (![M0, M1]) = 0 := hzero.symm
  have hd0 := eq_diagonal_of_offDiagLoss_eq_zero Q (![M0, M1]) hoff0 0
  have hd1 := eq_diagonal_of_offDiagLoss_eq_zero Q (![M0, M1]) hoff0 1
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one] at hd0 hd1
  set D0 := Matrix.diagonal (fun i => (Q.transpose * M0 * Q) i i)
  set D1 := Matrix.diagonal (fun i => (Q.transpose * M1 * Q) i i)
  have hM0 : M0 = Q * D0 * Q.transpose := by
    calc M0 = (Q * Q.transpose) * M0 * (Q * Q.transpose) := by rw [hQt, Matrix.one_mul, Matrix.mul_one]
      _ = Q * (Q.transpose * M0 * Q) * Q.transpose := by simp only [Matrix.mul_assoc]
      _ = Q * D0 * Q.transpose := by rw [hd0]
  have hM1 : M1 = Q * D1 * Q.transpose := by
    calc M1 = (Q * Q.transpose) * M1 * (Q * Q.transpose) := by rw [hQt, Matrix.one_mul, Matrix.mul_one]
      _ = Q * (Q.transpose * M1 * Q) * Q.transpose := by simp only [Matrix.mul_assoc]
      _ = Q * D1 * Q.transpose := by rw [hd1]
  have hQ_right : Q.transpose * Q = 1 := mul_eq_one_comm.mp hQt
  calc M0 * M1 = (Q * D0 * Q.transpose) * (Q * D1 * Q.transpose) := by rw [hM0, hM1]
    _ = Q * (D0 * (Q.transpose * Q) * D1) * Q.transpose := by simp only [Matrix.mul_assoc]
    _ = Q * (D0 * D1) * Q.transpose := by rw [hQ_right, Matrix.mul_one]
    _ = Q * (D1 * D0) * Q.transpose := by rw [diagonal_mul_comm_real]
    _ = Q * (D1 * (Q.transpose * Q) * D0) * Q.transpose := by rw [hQ_right, Matrix.mul_one]
    _ = (Q * D1 * Q.transpose) * (Q * D0 * Q.transpose) := by simp only [Matrix.mul_assoc]
    _ = M1 * M0 := by rw [← hM1, ← hM0]

def sharedGateSlice01 : Matrix (Fin 3) (Fin 3) ℝ := !![0, (1 / 2 : ℝ), 0; 1 / 2, 0, 0; 0, 0, 0]
def sharedGateSlice02 : Matrix (Fin 3) (Fin 3) ℝ := !![0, 0, (1 / 2 : ℝ); 0, 0, 0; 1 / 2, 0, 0]

theorem shared_gate_and_slices_noncommuting :
    sharedGateSlice01 * sharedGateSlice02 ≠ sharedGateSlice02 * sharedGateSlice01 := by
  intro hEq; have hentry := congrFun (congrFun hEq 1) 2
  simp [sharedGateSlice01, sharedGateSlice02, Matrix.mul_apply, Fin.sum_univ_three] at hentry

/-- **Order-3 Shared-Gate Obstruction:** two rank-2 shared-gate AND-neurons in `ℝ³` cannot be
simultaneously orthogonally diagonalized (`0 < offDiagLoss Q` for every `Q ∈ O(3)`). -/
theorem shared_gate_order3_impossible_orthogonal_unmix
    (Q : Matrix (Fin 3) (Fin 3) ℝ) (hQt : Q * Q.transpose = 1) :
    0 < offDiagLoss Q (![sharedGateSlice01, sharedGateSlice02]) :=
  noncommuting_slices_positive_offdiag_loss _ _ shared_gate_and_slices_noncommuting Q hQt

def whitenedOrder5GateSlice {d r : ℕ}
    (A : Matrix (Fin d) (Fin r) ℝ) (W : Matrix (Fin r) (Fin d × Fin d) ℝ)
    (w : Fin r → ℝ) : Matrix (Fin r) (Fin r) ℝ :=
  W * (khatriRao A A * Matrix.diagonal w * (khatriRao A A).transpose) * W.transpose

theorem whitenedOrder5GateSlice_eq_conj {d r : ℕ}
    (A : Matrix (Fin d) (Fin r) ℝ) (W : Matrix (Fin r) (Fin d × Fin d) ℝ)
    (U : Matrix (Fin r) (Fin r) ℝ) (hW : W * khatriRao A A = U) (w : Fin r → ℝ) :
    whitenedOrder5GateSlice A W w = U * Matrix.diagonal w * U.transpose := by
  unfold whitenedOrder5GateSlice
  have hWt : (khatriRao A A).transpose * W.transpose = U.transpose := by rw [← Matrix.transpose_mul, hW]
  calc W * (khatriRao A A * Matrix.diagonal w * (khatriRao A A).transpose) * W.transpose
      = (W * khatriRao A A) * Matrix.diagonal w * ((khatriRao A A).transpose * W.transpose) := by
          simp only [Matrix.mul_assoc]
    _ = U * Matrix.diagonal w * U.transpose := by rw [hW, hWt]

/-- **Order-5 Gate-Only Whitened Commutativity Rescue:** all whitened Order-5 slices commute. -/
theorem order5_whitened_khatriRao_slices_commute {d r : ℕ}
    (A : Matrix (Fin d) (Fin r) ℝ) (W : Matrix (Fin r) (Fin d × Fin d) ℝ)
    (U : Matrix (Fin r) (Fin r) ℝ) (hU : U.transpose * U = 1)
    (hW : W * khatriRao A A = U) (w1 w2 : Fin r → ℝ) :
    whitenedOrder5GateSlice A W w1 * whitenedOrder5GateSlice A W w2 =
      whitenedOrder5GateSlice A W w2 * whitenedOrder5GateSlice A W w1 := by
  rw [whitenedOrder5GateSlice_eq_conj A W U hW w1, whitenedOrder5GateSlice_eq_conj A W U hW w2]
  calc (U * Matrix.diagonal w1 * U.transpose) * (U * Matrix.diagonal w2 * U.transpose)
      = U * (Matrix.diagonal w1 * (U.transpose * U) * Matrix.diagonal w2) * U.transpose := by
          simp only [Matrix.mul_assoc]
    _ = U * (Matrix.diagonal w1 * Matrix.diagonal w2) * U.transpose := by rw [hU, Matrix.mul_one]
    _ = U * (Matrix.diagonal w2 * Matrix.diagonal w1) * U.transpose := by rw [diagonal_mul_comm_real]
    _ = U * (Matrix.diagonal w2 * (U.transpose * U) * Matrix.diagonal w1) * U.transpose := by
          rw [hU, Matrix.mul_one]
    _ = (U * Matrix.diagonal w2 * U.transpose) * (U * Matrix.diagonal w1 * U.transpose) := by
          simp only [Matrix.mul_assoc]

/-- **Exact `100%` Diagonalization (`offDiagLoss = 0`) of Order-5 Whitened Slices at `Q = U`.** -/
theorem order5_whitened_khatriRao_zero_offdiag {p d r : ℕ}
    (A : Matrix (Fin d) (Fin r) ℝ) (W : Matrix (Fin r) (Fin d × Fin d) ℝ)
    (U : Matrix (Fin r) (Fin r) ℝ) (hU : U.transpose * U = 1)
    (hW : W * khatriRao A A = U) (w : Fin p → Fin r → ℝ) :
    offDiagLoss U (fun l => whitenedOrder5GateSlice A W (w l)) = 0 := by
  unfold offDiagLoss
  refine Finset.sum_eq_zero fun l _ => Finset.sum_eq_zero fun i _ => Finset.sum_eq_zero fun j hj => ?_
  have hne : i ≠ j := (Finset.ne_of_mem_erase hj).symm
  dsimp only; rw [whitenedOrder5GateSlice_eq_conj A W U hW (w l)]
  have hdiag : U.transpose * (U * Matrix.diagonal (w l) * U.transpose) * U =
      Matrix.diagonal (w l) := by
    calc U.transpose * (U * Matrix.diagonal (w l) * U.transpose) * U
        = (U.transpose * U) * Matrix.diagonal (w l) * (U.transpose * U) := by simp only [Matrix.mul_assoc]
      _ = Matrix.diagonal (w l) := by rw [hU, Matrix.one_mul, Matrix.mul_one]
  rw [hdiag, Matrix.diagonal_apply_ne _ hne]; norm_num

end OrthogonalJacobiJADE

end

end StandaloneProofs.MechanisticInterpretability.GatedMLPCubicTensorAndOvercompleteJennrichRecovery
