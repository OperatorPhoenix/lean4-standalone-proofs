import Mathlib

/-!
# Nonlinear SwiGLU-LEACE Subspace Firewall, Post-Training Diff Decomposition & Zero-Ghost Prune-and-Graft Merging

A self-contained Lean 4 formalization of post-training differential decomposition, all-order
nonlinear concept erasure (`SwiGLU-LEACE`), shape-preserving zero-ghost Prune-and-Graft model
merging, Grouped-Query Attention (`GQA`) differential & Softmax shift-quotient unembedding, and
clean-room micro-net / host slot-graft round-trip equivalence.

## Contents

1. **Section 1 — Shared Primitives (`siluReal`, `vecL2`, `vecDot`, Khatri–Rao & `ReLU` Lattice):**
   - `siluReal`, `vecL2`, `vecDot`, `siluReal_abs_le_abs`, `abs_vecDot_le_vecL2_mul`,
     `khatriRao`, `khatriRao_gram_eq_hadamard`, `reluId`, `reluMax2`, `reluMax2_eq_max`.
2. **Section 2 — Post-Training `SwiGLU` Multilinear Diff Decomposition & Global `2`-Lipschitz `silu`:**
   - `swiglu_cubic_seven_channel_diff` (exact 7-channel cubic tensor shift).
   - `swiglu_nonlinear_four_channel_diff`, `swiglu_forward_instruct_minus_base_exact`
     (exact 4-channel nonlinear `silu` functional attribution with zero residual).
   - `siluReal_antipodal_sub`, `siluReal_global_two_lipschitz`, `siluReal_gate_shift_ball_bound`
     (calculus-free global `2`-Lipschitz `silu` bound and gate-shift Euclidean-ball envelope).
3. **Section 3 — Nonlinear `SwiGLU-LEACE` Subspace Firewall & Mercer Hadamard Co-Activation Kernel:**
   - `antipodal_swiglu_pair_pure_quadratic`, `linear_erasure_quadratic_swiglu_leakage`
     (explicit counterexample showing zero odd/linear response with nonzero quadratic leakage).
   - `swiglu_projector_complete_nonlinear_invariance`, `swiglu_projector_preserves_image`
     (all-order nonlinear subspace firewall and zero collateral loss on invariant image).
   - `hadamard_coactivation_gram_psd` (positive semidefiniteness of `(Wg Wgᵀ) ∘ (Wu Wuᵀ)`).
4. **Section 4 — Zero-Interference Shape-Preserving `SwiGLU` Model Merging (Prune-and-Graft):**
   - `linear_merge_bilinear_ghost_cross_terms`, `linear_merge_trilinear_ghost_decomposition`,
     `orthogonal_readouts_nonlinear_merge_ghost_witness` (orthogonal inputs and readouts still suffer
     nonzero linear-merge ghost interference on a shared `SwiGLU` slot).
   - `disjoint_three_way_finset_sum`, `prune_and_graft_swiglu_zero_ghost`,
     `prune_and_graft_base_drift_eq_pruned_tail` (identically zero cross-task ghost interference on
     disjoint neuron slots with base drift equal to the pruned tail norm).
5. **Section 5 — `GQA` Post-Training Differential, `RoPE` Norm Invariance & Softmax Shift-Quotient:**
   - `gqa_ov_three_channel_diff`, `gqa_kv_group_broadcast_grouping`.
   - `rope2d_norm_invariance`, `gqa_qk_bilinear_three_channel_diff`.
   - `softmax_shift_margin_invariance`, `softmax_shift_prob_invariance`,
     `centered_logits_pythagorean_bias`.
6. **Section 6 — Constructive Antipodal Slot-Graft & Softmax-Quotient Margin Warranties:**
   - `antipodal_silu_quadratic_datasheet_exact`, `compiled_quadratic_slot_graft_exact`.
   - `margin_shift_pos_of_abs_lt`, `patched_softmax_quotient_protected_margin_warranty`,
     `patched_softmax_quotient_active_flip_warranty`.
7. **Section 7 — Clean-Room Micro-Net / Host Slot-Graft Round-Trip & Tropical `ReLU` Cone Edits:**
   - `compressedRMSVec`, `compressedRMSVec_sq_sum_eq_norm_sq`,
     `standard_rmsnorm_width_reduction_scale_eq`, `standard_rmsnorm_width_reduction_readout_exact`.
   - `cleanroom_quadratic_edit_micronet_host_commutes`.
   - `BallCover`, `IsStrictWinner`, `winnerMargin`, `coverStabilityRadius`,
     `dual_deployment_protected_cover_strictWinner`, `dual_deployment_active_cone_certified_flip`.
   - `tropical_relu_cone_edit_zero_outside`, `tropical_relu_cone_edit_ge_tau_inside`.

## Prior Art & Attribution

- **Provenance Badge:** `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Verified Literature Citations:**
  - **Nora Belrose, David Schneider-Joseph, Shauli Ravfogel, Ryan Cotterell, Edward Raff & Stella
    Biderman**, "LEACE: Perfect Linear Concept Erasure in Closed Form," *NeurIPS 2023*
    (closed-form linear concept erasure).
  - **Gabriel Ilharco, Marco Tulio Ribeiro, Mitchell Wortsman, Suchin Gururangan, Ludwig Schmidt,
    Hannaneh Hajishirzi & Ali Farhadi**, "Editing Models with Task Arithmetic," *ICLR 2023*
    (linear task-vector addition and negation).
  - **Prateek Yadav, Derek Tam, Leshem Choshen, Colin Raffel & Mohit Bansal**, "TIES-Merging:
    Resolving Interference When Merging Models," *NeurIPS 2023*; and **Le Yu, Bowen Yu, Haiyang
    Yu, Fei Huang & Yongbin Li**, "Language Models are Super Mario: Absorbing Abilities from
    Homologous Models as a Free Lunch," *ICML 2024* (DARE).
  - **Noam Shazeer**, "GLU Variants Improve Transformer," arXiv:2002.05202, 2020 (`SwiGLU`).
  - **Joshua Ainslie, James Lee-Thorp, Michiel de Jong, Yury Zemlyanskiy, Federico Lebrón & Sumit
    Sanghai**, "GQA: Training Generalized Multi-Query Transformer Models from Multi-Head
    Checkpoints," *EMNLP 2023*.
  - **Jianlin Su, Murtadha Ahmed, Yu Lu, Shengfeng Pan, Wen Bo & Yunfeng Liu**, "RoFormer: Enhanced
    Transformer with Rotary Position Embedding," *Neurocomputing* 568:127063, 2024
    (arXiv:2104.09864, 2021).
  - **C. G. Khatri & C. Radhakrishna Rao**, "Solutions to some functional equations and their
    applications to characterization of probability distributions," *Sankhyā* 30(2):167–180, 1968.
- **Exact Contribution Beyond Literature:**
  - Proves `linear_erasure_quadratic_swiglu_leakage`: an antipodal `SwiGLU` neuron pair `(±v, ±v)`
    evaluates `silu(⟨v,x⟩)⟨v,x⟩ + silu(-⟨v,x⟩)(-⟨v,x⟩) = ⟨v,x⟩²` identically — having `0`
    odd/linear response (invisible to linear probes/LEACE at `0`) while leaking quadratically
    (`F(1,0) = 1 ≠ 0`). Conversely, projecting `(Wg, Wu) ↦ (Wg P, Wu P)` gives all-order nonlinear
    invariance (`swiglu_projector_complete_nonlinear_invariance`).
  - Proves `orthogonal_readouts_nonlinear_merge_ghost_witness`: two tasks with strictly orthogonal
    input directions and strictly orthogonal output readouts still generate strictly nonzero `silu`
    cross-task interference when linearly merged on a shared slot.
  - Proves exact shape-preserving disjoint-slot Prune-and-Graft zero-ghost merging
    (`prune_and_graft_swiglu_zero_ghost`, `prune_and_graft_base_drift_eq_pruned_tail`), exact
    7-channel cubic and 4-channel nonlinear `SwiGLU` diff decompositions, calculus-free global
    `2`-Lipschitzness of `silu`, and exact commutativity between `(r + 1)`-width `RMSNorm`
    micro-net edits and ambient `D`-width host slot grafts.

## Scope & Non-Claims

- Disjoint-slot Prune-and-Graft zero-ghost warranties (`prune_and_graft_swiglu_zero_ghost`,
  `compiled_quadratic_slot_graft_exact`) eliminate cross-task interference **within the grafted
  layer**; base-model drift equals the norm of the vacated tail slots
  (`prune_and_graft_base_drift_eq_pruned_tail`), and upstream input shifts still require null-space
  projection (`swiglu_projector_complete_nonlinear_invariance`).
- `swiglu_projector_complete_nonlinear_invariance` guarantees zero leakage within a single `SwiGLU`
  block for any projector `P` with `P s = 0`; multi-layer residual paths bypassing the projected
  block are not constrained by a single-layer projector.
- `dual_deployment_protected_cover_strictWinner` and `dual_deployment_active_cone_certified_flip`
  are conditional on caller-supplied Lipschitz constant `L_s`, deployment discrepancy bound `ε_err`,
  and cover stability radius.
-/

set_option autoImplicit false

namespace StandaloneProofs.ModelEditingAndSafety.NonlinearLEACEFirewallAndZeroGhostMerging

open scoped BigOperators Matrix
open Finset Matrix Metric

noncomputable section

/-! ## Section 1: Shared Primitives (`siluReal`, `vecL2`, `vecDot`, Khatri–Rao & `ReLU` Lattice) -/

section Primitives

/-- Exact real `silu` activation `z / (1 + exp(-z))`. -/
def siluReal (z : ℝ) : ℝ :=
  z / (1 + Real.exp (-z))

/-- Euclidean `ℓ₂` norm `√(∑_j (v j)²)` on `Fin n → ℝ`. -/
def vecL2 {n : ℕ} (v : Fin n → ℝ) : ℝ :=
  Real.sqrt (∑ j : Fin n, (v j) ^ 2)

/-- Standard dot product `∑_j u_j v_j` on `Fin n → ℝ`. -/
def vecDot {n : ℕ} (u v : Fin n → ℝ) : ℝ :=
  ∑ j : Fin n, u j * v j

theorem vecL2_nonneg {n : ℕ} (v : Fin n → ℝ) : 0 ≤ vecL2 v :=
  Real.sqrt_nonneg _

theorem vecL2_sq {n : ℕ} (v : Fin n → ℝ) : (vecL2 v) ^ 2 = ∑ j : Fin n, (v j) ^ 2 :=
  Real.sq_sqrt (Finset.sum_nonneg fun _ _ => sq_nonneg _)

/-- Global `silu` magnitude envelope: `|siluReal z| ≤ |z|` for every `z ∈ ℝ`. -/
theorem siluReal_abs_le_abs (z : ℝ) : |siluReal z| ≤ |z| := by
  unfold siluReal
  have hexp : 0 < Real.exp (-z) := Real.exp_pos (-z)
  have hden_gt : 1 < 1 + Real.exp (-z) := by linarith
  have hden_pos : 0 < 1 + Real.exp (-z) := by linarith
  rw [abs_div, abs_of_pos hden_pos, div_le_iff₀ hden_pos]
  nlinarith [abs_nonneg z]

/-- Finite Cauchy–Schwarz inequality `(∑ u_j v_j)² ≤ (∑ u_j²)(∑ v_j²)`. -/
theorem vecDot_sq_le {n : ℕ} (u v : Fin n → ℝ) :
    (vecDot u v) ^ 2 ≤ (∑ j : Fin n, (u j) ^ 2) * (∑ j : Fin n, (v j) ^ 2) :=
  Finset.sum_mul_sq_le_sq_mul_sq Finset.univ u v

theorem abs_vecDot_le_vecL2_mul {n : ℕ} (u v : Fin n → ℝ) :
    |vecDot u v| ≤ vecL2 u * vecL2 v := by
  have hsq : (vecDot u v) ^ 2 ≤ (vecL2 u * vecL2 v) ^ 2 := by
    rw [mul_pow, vecL2_sq, vecL2_sq]
    exact vecDot_sq_le u v
  have hnn : 0 ≤ vecL2 u * vecL2 v := mul_nonneg (vecL2_nonneg u) (vecL2_nonneg v)
  have habs := Real.sqrt_le_sqrt hsq
  rwa [Real.sqrt_sq_eq_abs, Real.sqrt_sq hnn] at habs

/-- Columnwise Kronecker (Khatri–Rao) product `A ⊙ B : ℝ^{(d₁ × d₂) × k}`. -/
def khatriRao {d₁ d₂ k : Type*} (A : Matrix d₁ k ℝ) (B : Matrix d₂ k ℝ) :
    Matrix (d₁ × d₂) k ℝ :=
  Matrix.of fun pq i => A pq.1 i * B pq.2 i

@[simp] theorem khatriRao_apply {d₁ d₂ k : Type*} (A : Matrix d₁ k ℝ) (B : Matrix d₂ k ℝ)
    (pq : d₁ × d₂) (i : k) :
    khatriRao A B pq i = A pq.1 i * B pq.2 i := rfl

/-- Exact Khatri–Rao Gram–Hadamard identity:
`((A ⊙ B)ᵀ (A ⊙ B))_{i, j} = (Aᵀ A)_{i, j} * (Bᵀ B)_{i, j}`. -/
theorem khatriRao_gram_eq_hadamard {d₁ d₂ k : Type*} [Fintype d₁] [Fintype d₂]
    (A : Matrix d₁ k ℝ) (B : Matrix d₂ k ℝ) (i j : k) :
    ((khatriRao A B)ᵀ * khatriRao A B) i j = (Aᵀ * A) i j * (Bᵀ * B) i j := by
  simp only [Matrix.mul_apply, Matrix.transpose_apply, khatriRao_apply, Fintype.sum_prod_type]
  rw [Finset.sum_mul]
  refine Finset.sum_congr rfl fun p _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun q _ => by ring

/-- Two-unit zero-skip `ReLU` linear pass-through `max(t, 0) - max(-t, 0)`. -/
def reluId (t : ℝ) : ℝ :=
  max t 0 - max (-t) 0

/-- Three-`ReLU` zero-skip binary join `reluId(a) + max(b - a, 0)`. -/
def reluMax2 (a b : ℝ) : ℝ :=
  reluId a + max (b - a) 0

theorem reluId_eq_id (t : ℝ) : reluId t = t := by
  unfold reluId
  rcases le_total 0 t with ht | ht
  · rw [max_eq_left ht, max_eq_right (by linarith)]; ring
  · rw [max_eq_right ht, max_eq_left (by linarith)]; ring

theorem reluMax2_eq_max (a b : ℝ) : reluMax2 a b = max a b := by
  unfold reluMax2
  rw [reluId_eq_id]
  rcases le_total a b with hab | hab
  · rw [max_eq_left (by linarith : 0 ≤ b - a), max_eq_right hab]; ring
  · rw [max_eq_right (by linarith : b - a ≤ 0), max_eq_left hab]; ring

end Primitives

/-! ## Section 2: Post-Training `SwiGLU` Multilinear Diff Decomposition & Global `2`-Lipschitz `silu` -/

section PostTrainingSwiGLUDiff

/-- **Exact 7-Channel Cubic Slice Decomposition:**
`(Wg + dWg)ᵀ diag(c + dc) (Wu + dWu) - Wgᵀ diag(c) Wu` decomposes identically into the 3 first-order
single-matrix edits, 3 second-order pairwise cross-edits, and 1 third-order emergent `dWg × dc × dWu`
tensor. -/
theorem swiglu_cubic_seven_channel_diff {n k : ℕ}
    (Wg dWg Wu dWu : Matrix (Fin k) (Fin n) ℝ) (c dc : Fin k → ℝ) :
    (Wg + dWg).transpose * Matrix.diagonal (c + dc) * (Wu + dWu) -
      Wg.transpose * Matrix.diagonal c * Wu =
    dWg.transpose * Matrix.diagonal c * Wu +
      Wg.transpose * Matrix.diagonal c * dWu +
      Wg.transpose * Matrix.diagonal dc * Wu +
      dWg.transpose * Matrix.diagonal c * dWu +
      dWg.transpose * Matrix.diagonal dc * Wu +
      Wg.transpose * Matrix.diagonal dc * dWu +
      dWg.transpose * Matrix.diagonal dc * dWu := by
  have hdiag : Matrix.diagonal (c + dc) = Matrix.diagonal c + Matrix.diagonal dc := by
    ext i j
    by_cases hij : i = j
    · subst hij; simp
    · simp [Matrix.diagonal_apply_ne _ hij]
  rw [Matrix.transpose_add, hdiag]
  simp only [Matrix.add_mul, Matrix.mul_add]
  abel

/-- **Exact 4-Channel Nonlinear `SwiGLU` Functional Decomposition:**
for any base gate vector `g`, aligned gate vector `g_inst`, base up vector `u`, up delta `du`, and
down matrices `Wd, dWd`, `F_inst - F_base` equals the sum of the 4 channels with zero residual. -/
theorem swiglu_nonlinear_four_channel_diff {k m : ℕ}
    (g g_inst u du : Fin k → ℝ) (Wd dWd : Fin m → Fin k → ℝ) (o : Fin m) :
    (∑ i : Fin k, (Wd o i + dWd o i) * (g_inst i * (u i + du i))) -
      (∑ i : Fin k, Wd o i * (g i * u i)) =
    (∑ i : Fin k, (dWd o i * (g i * u i) + (Wd o i + dWd o i) * (g i * du i))) +
      (∑ i : Fin k, Wd o i * ((g_inst i - g i) * u i)) +
      (∑ i : Fin k, (dWd o i * ((g_inst i - g i) * u i) + Wd o i * ((g_inst i - g i) * du i))) +
      (∑ i : Fin k, dWd o i * ((g_inst i - g i) * du i)) := by
  rw [← Finset.sum_sub_distrib]
  repeat rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => by ring

/-- Concrete instantiation of `swiglu_nonlinear_four_channel_diff` on full `siluReal` `SwiGLU`
forward passes (`g_i = silu(⟨wg_i, x⟩)` and `g_inst_i = silu(⟨wg_i + dwg_i, x⟩)`). -/
theorem swiglu_forward_instruct_minus_base_exact {k n m : ℕ}
    (wg dwg wu dwu : Fin k → Fin n → ℝ) (Wd dWd : Fin m → Fin k → ℝ)
    (x : Fin n → ℝ) (o : Fin m) :
    let g : Fin k → ℝ := fun i => siluReal (vecDot (wg i) x)
    let g_inst : Fin k → ℝ := fun i => siluReal (vecDot (fun j => wg i j + dwg i j) x)
    let u : Fin k → ℝ := fun i => vecDot (wu i) x
    let du : Fin k → ℝ := fun i => vecDot (dwu i) x
    (∑ i : Fin k, (Wd o i + dWd o i) * (g_inst i * vecDot (fun j => wu i j + dwu i j) x)) -
      (∑ i : Fin k, Wd o i * (g i * u i)) =
    (∑ i : Fin k, (dWd o i * (g i * u i) + (Wd o i + dWd o i) * (g i * du i))) +
      (∑ i : Fin k, Wd o i * ((g_inst i - g i) * u i)) +
      (∑ i : Fin k, (dWd o i * ((g_inst i - g i) * u i) + Wd o i * ((g_inst i - g i) * du i))) +
      (∑ i : Fin k, dWd o i * ((g_inst i - g i) * du i)) := by
  intro g g_inst u du
  have hu_add : ∀ i : Fin k, vecDot (fun j => wu i j + dwu i j) x = u i + du i := by
    intro i
    dsimp [u, du, vecDot]
    simp only [add_mul, Finset.sum_add_distrib]
  simp_rw [hu_add]
  exact swiglu_nonlinear_four_channel_diff g g_inst u du Wd dWd o

/-- **Exact `silu` Antipodal Difference Identity:**
`siluReal z - siluReal (-z) = z` identically for every `z ∈ ℝ`. -/
theorem siluReal_antipodal_sub (z : ℝ) :
    siluReal z - siluReal (-z) = z := by
  unfold siluReal
  rw [neg_neg]
  have h1 : 0 < 1 + Real.exp (-z) := by linarith [Real.exp_pos (-z)]
  have h2 : 0 < 1 + Real.exp z := by linarith [Real.exp_pos z]
  have hexp_mul : Real.exp (-z) * Real.exp z = 1 := by
    rw [← Real.exp_add, neg_add_cancel, Real.exp_zero]
  field_simp [h1.ne', h2.ne']
  linear_combination -z * hexp_mul

private lemma siluReal_sub_bounds_nonneg {a b : ℝ} (hb0 : 0 ≤ b) (hba : b ≤ a) :
    0 ≤ siluReal a - siluReal b ∧ siluReal a - siluReal b ≤ 2 * (a - b) := by
  unfold siluReal
  set ea := Real.exp (-a)
  set eb := Real.exp (-b)
  have hea_pos : 0 < ea := Real.exp_pos (-a)
  have heb_pos : 0 < eb := Real.exp_pos (-b)
  have hda : 1 < 1 + ea := by linarith
  have hdb : 1 < 1 + eb := by linarith
  have hda_pos : 0 < 1 + ea := by linarith
  have hdb_pos : 0 < 1 + eb := by linarith
  have hsplit : a / (1 + ea) - b / (1 + eb) =
      (a - b) / (1 + ea) + b * (eb - ea) / ((1 + ea) * (1 + eb)) := by
    field_simp [hda_pos.ne', hdb_pos.ne']
    ring
  rw [hsplit]
  have hea_le_eb : ea ≤ eb := Real.exp_le_exp.mpr (by linarith)
  have hterm1_nn : 0 ≤ (a - b) / (1 + ea) := div_nonneg (by linarith) hda_pos.le
  have hterm2_nn : 0 ≤ b * (eb - ea) / ((1 + ea) * (1 + eb)) :=
    div_nonneg (mul_nonneg hb0 (by linarith)) (mul_pos hda_pos hdb_pos).le
  refine ⟨by linarith, ?_⟩
  have hterm1_le : (a - b) / (1 + ea) ≤ a - b := by
    rw [div_le_iff₀ hda_pos]
    nlinarith
  have hexp_diff : eb - ea ≤ eb * (a - b) := by
    have hmul : ea = eb * Real.exp (-(a - b)) := by
      dsimp [ea, eb]
      rw [← Real.exp_add]
      congr 1
      ring
    have h1 : 1 - (a - b) ≤ Real.exp (-(a - b)) := by
      have h := Real.add_one_le_exp (-(a - b))
      linarith
    rw [hmul]
    nlinarith
  have hbeb_le : b * eb ≤ (1 + ea) * (1 + eb) := by
    have hb_le_expb : b ≤ Real.exp b := by
      have h := Real.add_one_le_exp b
      linarith
    have hprod1 : Real.exp b * eb = 1 := by
      dsimp [eb]
      rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
    have hbeb_le_one : b * eb ≤ 1 := by nlinarith
    nlinarith
  have hterm2_le : b * (eb - ea) / ((1 + ea) * (1 + eb)) ≤ a - b := by
    rw [div_le_iff₀ (mul_pos hda_pos hdb_pos)]
    have hstep1 : b * (eb - ea) ≤ (b * eb) * (a - b) := by nlinarith
    have hstep2 : (b * eb) * (a - b) ≤ ((1 + ea) * (1 + eb)) * (a - b) :=
      mul_le_mul_of_nonneg_right hbeb_le (by linarith)
    linarith
  linarith

private lemma siluReal_lip_ordered {a b : ℝ} (hba : b ≤ a) :
    |siluReal a - siluReal b| ≤ 2 * (a - b) := by
  rcases le_or_gt 0 b with hb0 | hb_neg
  · have hbnd := siluReal_sub_bounds_nonneg hb0 hba
    rw [abs_of_nonneg hbnd.1]
    exact hbnd.2
  · rcases le_or_gt a 0 with ha0 | ha_pos
    · have hbnd := siluReal_sub_bounds_nonneg (a := -b) (b := -a) (by linarith) (by linarith)
      have ha_anti := siluReal_antipodal_sub (-a)
      have hb_anti := siluReal_antipodal_sub (-b)
      rw [neg_neg] at ha_anti hb_anti
      have hrew : siluReal a - siluReal b = (a - b) - (siluReal (-b) - siluReal (-a)) := by
        linarith
      rw [hrew, abs_le]
      constructor <;> linarith [hbnd.1, hbnd.2]
    · have ha_abs := siluReal_abs_le_abs a
      have hb_abs := siluReal_abs_le_abs b
      rw [abs_of_pos ha_pos] at ha_abs
      rw [abs_of_neg hb_neg] at hb_abs
      calc |siluReal a - siluReal b|
          ≤ |siluReal a| + |siluReal b| := abs_sub _ _
        _ ≤ a + (-b) := add_le_add ha_abs hb_abs
        _ ≤ 2 * (a - b) := by linarith

/-- **Calculus-Free Global `2`-Lipschitz `silu` Theorem:**
for every `a, b ∈ ℝ`, `|siluReal a - siluReal b| ≤ 2 * |a - b|`. -/
theorem siluReal_global_two_lipschitz (a b : ℝ) :
    |siluReal a - siluReal b| ≤ 2 * |a - b| := by
  rcases le_total b a with hba | hab
  · simpa [abs_of_nonneg (sub_nonneg.mpr hba)] using siluReal_lip_ordered hba
  · rw [abs_sub_comm, abs_sub_comm a b]
    simpa [abs_of_nonneg (sub_nonneg.mpr hab)] using siluReal_lip_ordered hab

/-- **Gate-Shift Single-Neuron Ball Bound:**
on `vecL2 x ≤ R` (`0 ≤ R`), shifting gate `wg` by `dwg` changes `siluReal` pre-output by at most
`2 * R * vecL2 dwg`. -/
theorem siluReal_gate_shift_ball_bound {n : ℕ}
    (wg dwg x : Fin n → ℝ) (R : ℝ) (_hR : 0 ≤ R) (hx : vecL2 x ≤ R) :
    |siluReal (vecDot (fun j => wg j + dwg j) x) - siluReal (vecDot wg x)| ≤
      2 * R * vecL2 dwg := by
  have hdiff_dot : vecDot (fun j => wg j + dwg j) x - vecDot wg x = vecDot dwg x := by
    unfold vecDot
    simp only [add_mul, Finset.sum_add_distrib, add_sub_cancel_left]
  calc |siluReal (vecDot (fun j => wg j + dwg j) x) - siluReal (vecDot wg x)|
      ≤ 2 * |vecDot (fun j => wg j + dwg j) x - vecDot wg x| :=
        siluReal_global_two_lipschitz _ _
    _ = 2 * |vecDot dwg x| := by rw [hdiff_dot]
    _ ≤ 2 * (vecL2 dwg * vecL2 x) :=
        mul_le_mul_of_nonneg_left (abs_vecDot_le_vecL2_mul dwg x) (by norm_num)
    _ ≤ 2 * (vecL2 dwg * R) :=
        mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hx (vecL2_nonneg dwg)) (by norm_num)
    _ = 2 * R * vecL2 dwg := by ring

end PostTrainingSwiGLUDiff

/-! ## Section 3: Nonlinear `SwiGLU-LEACE` Subspace Firewall & Hadamard Co-Activation Kernel -/

section NonlinearLEACE

/-- **Antipodal `SwiGLU` Pair Evaluates Pure Quadratic `z²` Identically:**
`siluReal z * z + siluReal (-z) * (-z) = z²` for every `z ∈ ℝ`. -/
theorem antipodal_swiglu_pair_pure_quadratic (z : ℝ) :
    siluReal z * z + siluReal (-z) * (-z) = z ^ 2 := by
  have hanti := siluReal_antipodal_sub z
  linear_combination z * hanti

/-- **Linear Probe Blindness vs. Quadratic `SwiGLU` Extraction:**
the 2-neuron `SwiGLU` circuit `F(x) = silu(x₀) x₀ + silu(-x₀)(-x₀)` has identically zero
odd/linear component (`F(-x) - F(x) = 0` for all `x`), yet evaluates `F(![1, 0]) = 1 ≠ 0`. -/
theorem linear_erasure_quadratic_swiglu_leakage :
    let F : (Fin 2 → ℝ) → ℝ := fun x =>
      siluReal (x 0) * (x 0) + siluReal (-(x 0)) * (-(x 0))
    (∀ x : Fin 2 → ℝ, F (fun j => -(x j)) - F x = 0) ∧ F (![1, 0]) = 1 := by
  intro F
  refine ⟨fun x => ?_, ?_⟩
  · dsimp [F]
    rw [antipodal_swiglu_pair_pure_quadratic (-(x 0)), antipodal_swiglu_pair_pure_quadratic (x 0)]
    ring
  · dsimp [F]
    rw [antipodal_swiglu_pair_pure_quadratic]
    norm_num

/-- **Complete All-Order Nonlinear `SwiGLU` Subspace Invariance:**
whenever `P.mulVec s = 0`, the weight-projected `SwiGLU` block `(Wg * P, Wu * P, Wd)` is strictly
invariant to `+ s` at every input `x ∈ ℝ^n` and every output coordinate `o`. -/
theorem swiglu_projector_complete_nonlinear_invariance {n k m : ℕ}
    (Wg Wu : Matrix (Fin k) (Fin n) ℝ) (Wd : Fin m → Fin k → ℝ)
    (P : Matrix (Fin n) (Fin n) ℝ)
    (x s : Fin n → ℝ) (hs : P.mulVec s = 0) (o : Fin m) :
    (∑ i : Fin k, Wd o i * (siluReal (((Wg * P).mulVec (x + s)) i) * (((Wu * P).mulVec (x + s)) i))) =
      (∑ i : Fin k, Wd o i * (siluReal (((Wg * P).mulVec x) i) * (((Wu * P).mulVec x) i))) := by
  have hg : (Wg * P).mulVec (x + s) = (Wg * P).mulVec x := by
    have hgs : (Wg * P).mulVec s = 0 := by rw [← Matrix.mulVec_mulVec, hs, Matrix.mulVec_zero]
    rw [Matrix.mulVec_add, hgs, add_zero]
  have hu : (Wu * P).mulVec (x + s) = (Wu * P).mulVec x := by
    have hus : (Wu * P).mulVec s = 0 := by rw [← Matrix.mulVec_mulVec, hs, Matrix.mulVec_zero]
    rw [Matrix.mulVec_add, hus, add_zero]
  rw [hg, hu]

/-- **Zero Collateral Capability Loss on Complementary Invariant Image (`P.mulVec x = x`):**
on every vector `x` fixed by projector `P`, the firewalled `SwiGLU` block agrees identically with
the unedited `SwiGLU` block. -/
theorem swiglu_projector_preserves_image {n k m : ℕ}
    (Wg Wu : Matrix (Fin k) (Fin n) ℝ) (Wd : Fin m → Fin k → ℝ)
    (P : Matrix (Fin n) (Fin n) ℝ)
    (x : Fin n → ℝ) (hx : P.mulVec x = x) (o : Fin m) :
    (∑ i : Fin k, Wd o i * (siluReal (((Wg * P).mulVec x) i) * (((Wu * P).mulVec x) i))) =
      (∑ i : Fin k, Wd o i * (siluReal ((Wg.mulVec x) i) * ((Wu.mulVec x) i))) := by
  have hg : (Wg * P).mulVec x = Wg.mulVec x := by rw [← Matrix.mulVec_mulVec, hx]
  have hu : (Wu * P).mulVec x = Wu.mulVec x := by rw [← Matrix.mulVec_mulVec, hx]
  rw [hg, hu]

/-- **Positive Semidefiniteness of the `k × k` Hadamard Co-Activation Kernel:**
`zᵀ ((Wg Wgᵀ) ∘ (Wu Wuᵀ)) z = ‖(Wgᵀ ⊙ Wuᵀ) z‖₂² ≥ 0` for all `z : Fin k → ℝ`. -/
theorem hadamard_coactivation_gram_psd {k n : ℕ}
    (Wg Wu : Matrix (Fin k) (Fin n) ℝ) (z : Fin k → ℝ) :
    0 ≤ ∑ i : Fin k, ∑ j : Fin k,
      z i * ((Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) * z j := by
  let K : Matrix (Fin n × Fin n) (Fin k) ℝ := khatriRao Wg.transpose Wu.transpose
  have hEq : (∑ i : Fin k, ∑ j : Fin k,
      z i * ((Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) * z j) =
      ∑ ab : Fin n × Fin n, (∑ i : Fin k, K ab i * z i) ^ 2 := by
    have hkr_step : (∑ i : Fin k, ∑ j : Fin k,
        z i * ((Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) * z j) =
        ∑ i : Fin k, ∑ j : Fin k, z i * (K.transpose * K) i j * z j := by
      refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
      have hkr := khatriRao_gram_eq_hadamard Wg.transpose Wu.transpose i j
      simp only [Matrix.transpose_transpose] at hkr
      rw [hkr]
    rw [hkr_step]
    simp only [Matrix.mul_apply, Matrix.transpose_apply, sq]
    calc (∑ i : Fin k, ∑ j : Fin k, z i * (∑ ab : Fin n × Fin n, K ab i * K ab j) * z j)
        = ∑ i : Fin k, ∑ j : Fin k, ∑ ab : Fin n × Fin n, (K ab i * z i) * (K ab j * z j) := by
            refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
            have hms := Finset.mul_sum (Finset.univ : Finset (Fin n × Fin n))
              (fun ab => K ab i * K ab j) (z i)
            have hsm := Finset.sum_mul (Finset.univ : Finset (Fin n × Fin n))
              (fun ab => z i * (K ab i * K ab j)) (z j)
            rw [hms, hsm]
            refine Finset.sum_congr rfl fun ab _ => by ring
      _ = ∑ i : Fin k, ∑ ab : Fin n × Fin n, ∑ j : Fin k, (K ab i * z i) * (K ab j * z j) := by
            refine Finset.sum_congr rfl fun i _ => Finset.sum_comm
      _ = ∑ ab : Fin n × Fin n, ∑ i : Fin k, ∑ j : Fin k, (K ab i * z i) * (K ab j * z j) :=
            Finset.sum_comm
      _ = ∑ ab : Fin n × Fin n, (∑ i : Fin k, K ab i * z i) * (∑ j : Fin k, K ab j * z j) := by
            refine Finset.sum_congr rfl fun ab _ => ?_
            rw [Finset.sum_mul]
            refine Finset.sum_congr rfl fun i _ => (Finset.mul_sum _ _ _).symm
  rw [hEq]
  exact Finset.sum_nonneg fun _ _ => sq_nonneg _

end NonlinearLEACE

/-! ## Section 4: Zero-Interference Shape-Preserving `SwiGLU` Model Merging (Prune-and-Graft) -/

section ZeroGhostMerging

/-- **Bilinear Gate-Up Linear Merge Ghost Identity:**
merging `(dg1, du1)` and `(dg2, du2)` additively produces the cross-task product
`dg1 * du2 + dg2 * du1`. -/
theorem linear_merge_bilinear_ghost_cross_terms (wg wu dg1 du1 dg2 du2 : ℝ) :
    (wg + dg1 + dg2) * (wu + du1 + du2) -
      (wg * wu + ((wg + dg1) * (wu + du1) - wg * wu) + ((wg + dg2) * (wu + du2) - wg * wu)) =
    dg1 * du2 + dg2 * du1 := by
  ring

/-- **Full Trilinear Gate-Up-Down Linear Merge Ghost Identity:**
linearly adding `(dg1, du1, dd1)` and `(dg2, du2, dd2)` creates cross-task ghost products coupling
Task 1's gates/values/readouts with Task 2's gates/values/readouts. -/
theorem linear_merge_trilinear_ghost_decomposition
    (d dd1 dd2 wg dg1 dg2 wu du1 du2 : ℝ) :
    let base := d * (wg * wu)
    let delta1 := (d + dd1) * ((wg + dg1) * (wu + du1)) - base
    let delta2 := (d + dd2) * ((wg + dg2) * (wu + du2)) - base
    (d + dd1 + dd2) * ((wg + dg1 + dg2) * (wu + du1 + du2)) - (base + delta1 + delta2) =
      dd1 * (dg2 * wu + wg * du2 + dg2 * du2) +
      dd2 * (dg1 * wu + wg * du1 + dg1 * du1) +
      (d + dd1 + dd2) * (dg1 * du2 + dg2 * du1) := by
  intro base delta1 delta2
  dsimp [base, delta1, delta2]
  ring

/-- **Orthogonal Readouts Do Not Prevent Linear `SwiGLU` Merge Ghost Interference:**
Task 1 (`dg1 = du1 = d1 = ![1, 0]`) and Task 2 (`dg2 = du2 = d2 = ![0, 1]`) have strictly
orthogonal input features and strictly orthogonal output readouts (`![1, 0] · ![0, 1] = 0`),
yet merging them additively on a shared `SwiGLU` neuron slot produces `siluReal 2 * 2 ≠ siluReal 1 * 1`
along output coordinate `0` at input `x = ![1, 1]`. -/
theorem orthogonal_readouts_nonlinear_merge_ghost_witness :
    let d1 : Fin 2 → ℝ := ![1, 0]
    let d2 : Fin 2 → ℝ := ![0, 1]
    vecDot d1 d2 = 0 ∧
      (d1 0 + d2 0) * (siluReal 2 * 2) ≠ d1 0 * (siluReal 1 * 1) + d2 0 * (siluReal 1 * 1) := by
  refine ⟨?_, ?_⟩
  · simp [vecDot, Fin.sum_univ_two]
  · simp only [Matrix.cons_val_zero, add_zero, one_mul, zero_mul]
    unfold siluReal
    intro hEq
    have h1_pos : 0 < 1 + Real.exp (-1 : ℝ) := by linarith [Real.exp_pos (-1 : ℝ)]
    have h2_pos : 0 < 1 + Real.exp (-2 : ℝ) := by linarith [Real.exp_pos (-2 : ℝ)]
    have hexp_lt : Real.exp (-2 : ℝ) < Real.exp (-1 : ℝ) := Real.exp_lt_exp.mpr (by norm_num)
    field_simp [h1_pos.ne', h2_pos.ne'] at hEq
    have hexp2_pos : 0 < Real.exp (-2 : ℝ) := Real.exp_pos (-2 : ℝ)
    linarith

/-- **Three-Way Disjoint Slot Partition Sum Identity:**
partitioning `S₀ ∪ S₁ ∪ S₂` into pairwise disjoint neuron subsets eliminates all cross-slot
interaction identically. -/
theorem disjoint_three_way_finset_sum {k : ℕ}
    (S0 S1 S2 : Finset (Fin k))
    (h01 : Disjoint S0 S1) (h02 : Disjoint S0 S2) (h12 : Disjoint S1 S2)
    (f0 f1 f2 : Fin k → ℝ) :
    (∑ i ∈ S0 ∪ S1 ∪ S2,
      (if i ∈ S0 then f0 i else if i ∈ S1 then f1 i else f2 i)) =
      (∑ i ∈ S0, f0 i) + (∑ i ∈ S1, f1 i) + (∑ i ∈ S2, f2 i) := by
  have h0_12 : Disjoint S0 (S1 ∪ S2) := Finset.disjoint_union_right.mpr ⟨h01, h02⟩
  rw [Finset.union_assoc, Finset.sum_union h0_12, Finset.sum_union h12]
  have hs0 : (∑ i ∈ S0, (if i ∈ S0 then f0 i else if i ∈ S1 then f1 i else f2 i)) =
      ∑ i ∈ S0, f0 i :=
    Finset.sum_congr rfl fun i hi => if_pos hi
  have hs1 : (∑ i ∈ S1, (if i ∈ S0 then f0 i else if i ∈ S1 then f1 i else f2 i)) =
      ∑ i ∈ S1, f1 i := by
    refine Finset.sum_congr rfl fun i hi => ?_
    have hi0 : i ∉ S0 := Finset.disjoint_right.mp h01 hi
    rw [if_neg hi0, if_pos hi]
  have hs2 : (∑ i ∈ S2, (if i ∈ S0 then f0 i else if i ∈ S1 then f1 i else f2 i)) =
      ∑ i ∈ S2, f2 i := by
    refine Finset.sum_congr rfl fun i hi => ?_
    have hi0 : i ∉ S0 := Finset.disjoint_right.mp h02 hi
    have hi1 : i ∉ S1 := Finset.disjoint_right.mp h12 hi
    rw [if_neg hi0, if_neg hi1]
  rw [hs0, hs1, hs2, add_assoc]

/-- **Prune-and-Graft Zero-Ghost Nonlinear `SwiGLU` Identity:**
when `Finset.univ = S_kept ∪ S₁ ∪ S₂` is a pairwise disjoint partition of the `k` neuron slots,
the full `k`-neuron nonlinear `SwiGLU` layer evaluates `F_kept(x) + F_graft1(x) + F_graft2(x)` with
identically zero cross-task ghost interference at every `x ∈ ℝ^n`. -/
theorem prune_and_graft_swiglu_zero_ghost {k n m : ℕ}
    (S_kept S1 S2 : Finset (Fin k))
    (hcov : S_kept ∪ S1 ∪ S2 = Finset.univ)
    (h01 : Disjoint S_kept S1) (h02 : Disjoint S_kept S2) (h12 : Disjoint S1 S2)
    (wg_b wu_b wg1 wu1 wg2 wu2 : Fin k → Fin n → ℝ)
    (wd_b wd1 wd2 : Fin m → Fin k → ℝ)
    (x : Fin n → ℝ) (o : Fin m) :
    let wg_m : Fin k → Fin n → ℝ := fun i => if i ∈ S_kept then wg_b i else if i ∈ S1 then wg1 i else wg2 i
    let wu_m : Fin k → Fin n → ℝ := fun i => if i ∈ S_kept then wu_b i else if i ∈ S1 then wu1 i else wu2 i
    let wd_m : Fin m → Fin k → ℝ := fun o' i => if i ∈ S_kept then wd_b o' i else if i ∈ S1 then wd1 o' i else wd2 o' i
    (∑ i : Fin k, wd_m o i * (siluReal (vecDot (wg_m i) x) * vecDot (wu_m i) x)) =
      (∑ i ∈ S_kept, wd_b o i * (siluReal (vecDot (wg_b i) x) * vecDot (wu_b i) x)) +
      (∑ i ∈ S1, wd1 o i * (siluReal (vecDot (wg1 i) x) * vecDot (wu1 i) x)) +
      (∑ i ∈ S2, wd2 o i * (siluReal (vecDot (wg2 i) x) * vecDot (wu2 i) x)) := by
  intro wg_m wu_m wd_m
  rw [← hcov]
  have hpoint : ∀ i : Fin k,
      wd_m o i * (siluReal (vecDot (wg_m i) x) * vecDot (wu_m i) x) =
        if i ∈ S_kept then wd_b o i * (siluReal (vecDot (wg_b i) x) * vecDot (wu_b i) x)
        else if i ∈ S1 then wd1 o i * (siluReal (vecDot (wg1 i) x) * vecDot (wu1 i) x)
        else wd2 o i * (siluReal (vecDot (wg2 i) x) * vecDot (wu2 i) x) := by
    intro i
    dsimp [wg_m, wu_m, wd_m]
    by_cases h0 : i ∈ S_kept
    · simp [h0]
    · by_cases h1 : i ∈ S1 <;> simp [h0, h1]
  simp_rw [hpoint]
  exact disjoint_three_way_finset_sum S_kept S1 S2 h01 h02 h12 _ _ _

/-- **Exact Base-Fidelity Error Equivalence:**
the `L₂` deviation of the merged layer from the ideal interference-free sum
`F_base(x) + F_graft1(x) + F_graft2(x)` equals the `L₂` norm of the vacated base tail `S₁ ∪ S₂`. -/
theorem prune_and_graft_base_drift_eq_pruned_tail {k n m : ℕ}
    (S_kept S1 S2 : Finset (Fin k))
    (hcov : S_kept ∪ S1 ∪ S2 = Finset.univ)
    (h01 : Disjoint S_kept S1) (h02 : Disjoint S_kept S2) (h12 : Disjoint S1 S2)
    (wg_b wu_b wg1 wu1 wg2 wu2 : Fin k → Fin n → ℝ)
    (wd_b wd1 wd2 : Fin m → Fin k → ℝ)
    (x : Fin n → ℝ) :
    let wg_m : Fin k → Fin n → ℝ := fun i => if i ∈ S_kept then wg_b i else if i ∈ S1 then wg1 i else wg2 i
    let wu_m : Fin k → Fin n → ℝ := fun i => if i ∈ S_kept then wu_b i else if i ∈ S1 then wu1 i else wu2 i
    let wd_m : Fin m → Fin k → ℝ := fun o' i => if i ∈ S_kept then wd_b o' i else if i ∈ S1 then wd1 o' i else wd2 o' i
    vecL2 (fun o =>
      (∑ i : Fin k, wd_m o i * (siluReal (vecDot (wg_m i) x) * vecDot (wu_m i) x)) -
      ((∑ i : Fin k, wd_b o i * (siluReal (vecDot (wg_b i) x) * vecDot (wu_b i) x)) +
       (∑ i ∈ S1, wd1 o i * (siluReal (vecDot (wg1 i) x) * vecDot (wu1 i) x)) +
       (∑ i ∈ S2, wd2 o i * (siluReal (vecDot (wg2 i) x) * vecDot (wu2 i) x)))) =
    vecL2 (fun o =>
      ∑ i ∈ S1 ∪ S2, wd_b o i * (siluReal (vecDot (wg_b i) x) * vecDot (wu_b i) x)) := by
  intro wg_m wu_m wd_m
  have h0_12 : Disjoint S_kept (S1 ∪ S2) := Finset.disjoint_union_right.mpr ⟨h01, h02⟩
  have hbase_split : ∀ o : Fin m,
      (∑ i : Fin k, wd_b o i * (siluReal (vecDot (wg_b i) x) * vecDot (wu_b i) x)) =
        (∑ i ∈ S_kept, wd_b o i * (siluReal (vecDot (wg_b i) x) * vecDot (wu_b i) x)) +
        (∑ i ∈ S1 ∪ S2, wd_b o i * (siluReal (vecDot (wg_b i) x) * vecDot (wu_b i) x)) := by
    intro o
    rw [← hcov, Finset.union_assoc, Finset.sum_union h0_12]
  have hdiff : ∀ o : Fin m,
      (∑ i : Fin k, wd_m o i * (siluReal (vecDot (wg_m i) x) * vecDot (wu_m i) x)) -
      ((∑ i : Fin k, wd_b o i * (siluReal (vecDot (wg_b i) x) * vecDot (wu_b i) x)) +
       (∑ i ∈ S1, wd1 o i * (siluReal (vecDot (wg1 i) x) * vecDot (wu1 i) x)) +
       (∑ i ∈ S2, wd2 o i * (siluReal (vecDot (wg2 i) x) * vecDot (wu2 i) x))) =
      -(∑ i ∈ S1 ∪ S2, wd_b o i * (siluReal (vecDot (wg_b i) x) * vecDot (wu_b i) x)) := by
    intro o
    have hmg := prune_and_graft_swiglu_zero_ghost S_kept S1 S2 hcov h01 h02 h12
      wg_b wu_b wg1 wu1 wg2 wu2 wd_b wd1 wd2 x o
    dsimp only at hmg
    rw [hmg, hbase_split o]
    ring
  unfold vecL2
  congr 1
  refine Finset.sum_congr rfl fun o _ => ?_
  dsimp only
  rw [hdiff o, neg_sq]

end ZeroGhostMerging

/-! ## Section 5: `GQA` Post-Training Differential, `RoPE` Norm Invariance & Softmax Shift-Quotient -/

section GQADiffAndSoftmaxQuotient

/-- **Exact 3-Channel `GQA` `OV` Differential:**
decomposes `∑_h (WO_h + dWO_h)(WV_{grp(h)} + dWV_{grp(h)}) - ∑_h WO_h WV_{grp(h)}` with zero
residual. -/
theorem gqa_ov_three_channel_diff {H G d : ℕ}
    (grp : Fin H → Fin G)
    (WO dWO : Fin H → Matrix (Fin d) (Fin d) ℝ)
    (WV dWV : Fin G → Matrix (Fin d) (Fin d) ℝ) :
    (∑ h : Fin H, (WO h + dWO h) * (WV (grp h) + dWV (grp h))) -
      (∑ h : Fin H, WO h * WV (grp h)) =
    (∑ h : Fin H, dWO h * WV (grp h)) +
      (∑ h : Fin H, WO h * dWV (grp h)) +
      (∑ h : Fin H, dWO h * dWV (grp h)) := by
  have hexp : ∀ h : Fin H,
      (WO h + dWO h) * (WV (grp h) + dWV (grp h)) =
        WO h * WV (grp h) + dWO h * WV (grp h) + WO h * dWV (grp h) + dWO h * dWV (grp h) := by
    intro h
    simp only [Matrix.add_mul, Matrix.mul_add]
    abel
  simp_rw [hexp, Finset.sum_add_distrib]
  abel

/-- **GQA Shared-KV Group Broadcast Law:**
an edit `dWV g` to KV group `g` acts simultaneously through the summed base output projection
`∑_{grp(h) = g} WO_h` of all query heads sharing group `g`. -/
theorem gqa_kv_group_broadcast_grouping {H G d : ℕ}
    (grp : Fin H → Fin G)
    (WO : Fin H → Matrix (Fin d) (Fin d) ℝ)
    (dWV : Fin G → Matrix (Fin d) (Fin d) ℝ) :
    (∑ h : Fin H, WO h * dWV (grp h)) =
      ∑ g : Fin G, (∑ h ∈ Finset.univ.filter (fun h => grp h = g), WO h) * dWV g := by
  calc (∑ h : Fin H, WO h * dWV (grp h))
      = ∑ h : Fin H, ∑ g : Fin G, (if grp h = g then WO h * dWV g else 0) := by
          refine Finset.sum_congr rfl fun h _ => ?_
          simp
    _ = ∑ g : Fin G, ∑ h : Fin H, (if grp h = g then WO h * dWV g else 0) := Finset.sum_comm
    _ = ∑ g : Fin G, (∑ h ∈ Finset.univ.filter (fun h => grp h = g), WO h) * dWV g := by
          refine Finset.sum_congr rfl fun g _ => ?_
          rw [Finset.sum_mul, ← Finset.sum_filter]

/-- **Exact `2 × 2` RoPE Rotation Norm Invariance:**
rotary angle `θ` preserves squared Euclidean norm identically for all `θ, q₀, q₁ ∈ ℝ`. -/
theorem rope2d_norm_invariance (θ q0 q1 : ℝ) :
    (q0 * Real.cos θ - q1 * Real.sin θ) ^ 2 + (q0 * Real.sin θ + q1 * Real.cos θ) ^ 2 =
      q0 ^ 2 + q1 ^ 2 := by
  linear_combination (q0 ^ 2 + q1 ^ 2) * Real.cos_sq_add_sin_sq θ

/-- **Exact 3-Channel `GQA` `QK` Attention-Score Differential:**
for any RoPE-rotated query `q + dq` and shared-group key `k + dk`, the attention dot product
shifts by `⟨dq, k⟩ + ⟨q, dk⟩ + ⟨dq, dk⟩`. -/
theorem gqa_qk_bilinear_three_channel_diff {d_h : ℕ}
    (q dq k dk : Fin d_h → ℝ) :
    (∑ j : Fin d_h, (q j + dq j) * (k j + dk j)) - (∑ j : Fin d_h, q j * k j) =
      (∑ j : Fin d_h, dq j * k j) +
      (∑ j : Fin d_h, q j * dk j) +
      (∑ j : Fin d_h, dq j * dk j) := by
  rw [← Finset.sum_sub_distrib]
  repeat rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun j _ => by ring

/-- **Pairwise Logit-Margin Shift Invariance:**
subtracting common mode `c` preserves all token log-odds differences identically. -/
theorem softmax_shift_margin_invariance {V : ℕ} (z : Fin V → ℝ) (c : ℝ) (v1 v2 : Fin V) :
    (z v1 - c) - (z v2 - c) = z v1 - z v2 := by
  ring

/-- **Exact Softmax Probability Shift Invariance:**
shifting every logit by `-c` leaves every Softmax probability unchanged. -/
theorem softmax_shift_prob_invariance {V : ℕ} (z : Fin V → ℝ) (c : ℝ) (v0 : Fin V) :
    Real.exp (z v0 - c) / (∑ v : Fin V, Real.exp (z v - c)) =
      Real.exp (z v0) / (∑ v : Fin V, Real.exp (z v)) := by
  have hexp : ∀ v : Fin V, Real.exp (z v - c) = Real.exp (z v) * Real.exp (-c) := by
    intro v
    rw [sub_eq_add_neg, Real.exp_add]
  simp_rw [hexp, ← Finset.sum_mul]
  exact mul_div_mul_right (Real.exp (z v0)) (∑ v : Fin V, Real.exp (z v)) (Real.exp_ne_zero (-c))

/-- **Pythagorean Common-Mode Bias Decomposition:**
centering logits `z ↦ z - μ` (`μ = (1/V) ∑_v z_v`) strictly strips the non-semantic Softmax
gauge energy `V * μ²`. -/
theorem centered_logits_pythagorean_bias {V : ℕ} (hV : 0 < V) (z : Fin V → ℝ) :
    let mu : ℝ := (∑ v : Fin V, z v) / (V : ℝ)
    (∑ v : Fin V, (z v) ^ 2) = (∑ v : Fin V, (z v - mu) ^ 2) + (V : ℝ) * mu ^ 2 := by
  intro mu
  have hV_ne : (V : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr hV.ne'
  have hsum_z : (∑ v : Fin V, z v) = (V : ℝ) * mu := by
    dsimp [mu]
    field_simp [hV_ne]
  have hexpand : (∑ v : Fin V, (z v - mu) ^ 2) =
      (∑ v : Fin V, (z v) ^ 2) - 2 * mu * (∑ v : Fin V, z v) + (V : ℝ) * mu ^ 2 := by
    calc (∑ v : Fin V, (z v - mu) ^ 2)
        = ∑ v : Fin V, ((z v) ^ 2 - 2 * mu * z v + mu ^ 2) := by
            refine Finset.sum_congr rfl fun v _ => by ring
      _ = (∑ v : Fin V, ((z v) ^ 2 - 2 * mu * z v)) + ∑ _v : Fin V, mu ^ 2 :=
            Finset.sum_add_distrib
      _ = (∑ v : Fin V, (z v) ^ 2) - (∑ v : Fin V, 2 * mu * z v) + (V : ℝ) * mu ^ 2 := by
            rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_fin, nsmul_eq_mul]
      _ = (∑ v : Fin V, (z v) ^ 2) - 2 * mu * (∑ v : Fin V, z v) + (V : ℝ) * mu ^ 2 := by
            have hms : (∑ v : Fin V, 2 * mu * z v) = 2 * mu * (∑ v : Fin V, z v) := by
              simpa [mul_assoc] using (Finset.mul_sum (Finset.univ : Finset (Fin V)) z (2 * mu)).symm
            rw [hms]
  rw [hexpand, hsum_z]
  ring

end GQADiffAndSoftmaxQuotient

/-! ## Section 6: Constructive Antipodal Slot-Graft & Softmax-Quotient Margin Warranties -/

section ConstructiveSlotGraftBridge

/-- **Exact `2r`-Neuron Antipodal `SwiGLU` Quadratic Synthesis:**
pairing `(q_j, λ_j q_j)` with `(-q_j, -λ_j q_j)` cancels all odd `silu` orders identically across
every `x ∈ ℝ^n`, evaluating `∑_j λ_j ⟨q_j, x⟩²` exactly. -/
theorem antipodal_silu_quadratic_datasheet_exact {r n : ℕ}
    (lam : Fin r → ℝ) (q : Fin r → Fin n → ℝ) (x : Fin n → ℝ) :
    (∑ j : Fin r,
      (siluReal (vecDot (q j) x) * (lam j * vecDot (q j) x) +
       siluReal (-(vecDot (q j) x)) * (-(lam j * vecDot (q j) x)))) =
      ∑ j : Fin r, lam j * (vecDot (q j) x) ^ 2 := by
  refine Finset.sum_congr rfl fun j _ => ?_
  have hanti := antipodal_swiglu_pair_pure_quadratic (vecDot (q j) x)
  linear_combination lam j * hanti

/-- **Shape-Preserving Slot Graft of a Compiled Antipodal Quadratic Patch:**
vacating `S_pos ∪ S_neg` in a `k`-neuron `SwiGLU` block and installing the `+` and `-` antipodal
branches into `S_pos` and `S_neg` realizes `F_kept(x) + Q(x) • d_patch` with zero ghost terms. -/
theorem compiled_quadratic_slot_graft_exact {k n m r : ℕ}
    (S_kept S_pos S_neg : Finset (Fin k))
    (hcov : S_kept ∪ S_pos ∪ S_neg = Finset.univ)
    (h01 : Disjoint S_kept S_pos) (h02 : Disjoint S_kept S_neg) (h12 : Disjoint S_pos S_neg)
    (wg_b wu_b : Fin k → Fin n → ℝ) (wd_b : Fin m → Fin k → ℝ)
    (idx_pos idx_neg : Fin r ↪ Fin k)
    (hpos_eq : Finset.univ.map idx_pos = S_pos)
    (hneg_eq : Finset.univ.map idx_neg = S_neg)
    (lam : Fin r → ℝ) (q : Fin r → Fin n → ℝ) (d_patch : Fin m → ℝ)
    (wg_pos wu_pos wg_neg wu_neg : Fin k → Fin n → ℝ)
    (hgp : ∀ j : Fin r, wg_pos (idx_pos j) = q j)
    (hup : ∀ j : Fin r, wu_pos (idx_pos j) = fun a => lam j * q j a)
    (hgn : ∀ j : Fin r, wg_neg (idx_neg j) = fun a => -(q j a))
    (hun : ∀ j : Fin r, wu_neg (idx_neg j) = fun a => -(lam j * q j a))
    (x : Fin n → ℝ) (o : Fin m) :
    let wg_m : Fin k → Fin n → ℝ := fun i => if i ∈ S_kept then wg_b i else if i ∈ S_pos then wg_pos i else wg_neg i
    let wu_m : Fin k → Fin n → ℝ := fun i => if i ∈ S_kept then wu_b i else if i ∈ S_pos then wu_pos i else wu_neg i
    let wd_m : Fin m → Fin k → ℝ := fun o' i => if i ∈ S_kept then wd_b o' i else d_patch o'
    (∑ i : Fin k, wd_m o i * (siluReal (vecDot (wg_m i) x) * vecDot (wu_m i) x)) =
      (∑ i ∈ S_kept, wd_b o i * (siluReal (vecDot (wg_b i) x) * vecDot (wu_b i) x)) +
      (∑ j : Fin r, lam j * (vecDot (q j) x) ^ 2) * d_patch o := by
  intro wg_m wu_m wd_m
  have hwd_split : wd_m = fun o' i =>
      if i ∈ S_kept then wd_b o' i else if i ∈ S_pos then d_patch o' else d_patch o' := by
    ext o' i
    dsimp [wd_m]
    by_cases h0 : i ∈ S_kept <;> by_cases h1 : i ∈ S_pos <;> simp [h0, h1]
  rw [hwd_split]
  have hzg := prune_and_graft_swiglu_zero_ghost S_kept S_pos S_neg hcov h01 h02 h12
    wg_b wu_b wg_pos wu_pos wg_neg wu_neg wd_b
    (fun o' _ => d_patch o') (fun o' _ => d_patch o') x o
  dsimp only at hzg
  rw [hzg, ← hpos_eq, ← hneg_eq, Finset.sum_map, Finset.sum_map]
  have hdot_up : ∀ j : Fin r, vecDot (fun a => lam j * q j a) x = lam j * vecDot (q j) x := by
    intro j
    unfold vecDot
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun a _ => by ring
  have hdot_gn : ∀ j : Fin r, vecDot (fun a => -(q j a)) x = -(vecDot (q j) x) := by
    intro j
    unfold vecDot
    rw [← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun a _ => by ring
  have hdot_un : ∀ j : Fin r, vecDot (fun a => -(lam j * q j a)) x = -(lam j * vecDot (q j) x) := by
    intro j
    unfold vecDot
    rw [Finset.mul_sum, ← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun a _ => by ring
  have hpos_sum :
      (∑ j : Fin r, d_patch o * (siluReal (vecDot (wg_pos (idx_pos j)) x) * vecDot (wu_pos (idx_pos j)) x)) =
      d_patch o * ∑ j : Fin r, siluReal (vecDot (q j) x) * (lam j * vecDot (q j) x) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [hgp j, hup j, hdot_up j]
  have hneg_sum :
      (∑ j : Fin r, d_patch o * (siluReal (vecDot (wg_neg (idx_neg j)) x) * vecDot (wu_neg (idx_neg j)) x)) =
      d_patch o * ∑ j : Fin r, siluReal (-(vecDot (q j) x)) * (-(lam j * vecDot (q j) x)) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [hgn j, hun j, hdot_gn j, hdot_un j]
  rw [hpos_sum, hneg_sum, add_assoc]
  congr 1
  rw [← mul_add, ← Finset.sum_add_distrib, antipodal_silu_quadratic_datasheet_exact, mul_comm]

/-- Core signed margin perturbation step. -/
theorem margin_shift_pos_of_abs_lt (base_margin patch_gain tail_err : ℝ)
    (herr : |tail_err| < base_margin + patch_gain) :
    0 < base_margin + patch_gain + tail_err := by
  have h := (abs_lt.mp herr).1
  linarith

/-- **Protected-Region Winner Preservation Under Softmax-Quotient Unembedding:**
outside the active cone (`Q_val = 0`), if base margin `z_base t_win - z_base t_alt > B_margin` and
pruned-tail margin shift has magnitude `≤ B_margin`, then row-centered Softmax-quotient logits
strictly preserve `t_win` over `t_alt`. -/
theorem patched_softmax_quotient_protected_margin_warranty {V : ℕ}
    (z_base d_logit tail_logit : Fin V → ℝ) (c_mean B_margin : ℝ)
    (t_win t_alt : Fin V)
    (hmargin : B_margin < z_base t_win - z_base t_alt)
    (htail : |tail_logit t_win - tail_logit t_alt| ≤ B_margin) :
    let Q_val : ℝ := 0
    let z_patched : Fin V → ℝ := fun v => (z_base v + Q_val * d_logit v + tail_logit v) - c_mean
    z_patched t_alt < z_patched t_win := by
  intro Q_val z_patched
  have hinv := softmax_shift_margin_invariance
    (fun v => z_base v + Q_val * d_logit v + tail_logit v) c_mean t_win t_alt
  dsimp [z_patched, Q_val] at hinv ⊢
  have hlo := (abs_le.mp htail).1
  linarith

/-- **Active-Cone Certified Token Flip Under Softmax-Quotient Unembedding:**
inside the active cone (`Q_val ≥ τ > 0`), if readout contrast `α = d_logit t_new - d_logit t_old > 0`
satisfies `τ * α > (z_base t_old - z_base t_new) + B_margin`, then the grafted patch provably flips
the Softmax-quotient winner to `t_new`. -/
theorem patched_softmax_quotient_active_flip_warranty {V : ℕ}
    (z_base d_logit tail_logit : Fin V → ℝ) (c_mean Q_val τ B_margin : ℝ)
    (t_new t_old : Fin V)
    (hQ : τ ≤ Q_val)
    (hα : 0 < d_logit t_new - d_logit t_old)
    (htail : |tail_logit t_new - tail_logit t_old| ≤ B_margin)
    (hflip : (z_base t_old - z_base t_new) + B_margin < τ * (d_logit t_new - d_logit t_old)) :
    let z_patched : Fin V → ℝ := fun v => (z_base v + Q_val * d_logit v + tail_logit v) - c_mean
    z_patched t_old < z_patched t_new := by
  intro z_patched
  have hgain : τ * (d_logit t_new - d_logit t_old) ≤ Q_val * (d_logit t_new - d_logit t_old) :=
    mul_le_mul_of_nonneg_right hQ hα.le
  have hlo := (abs_le.mp htail).1
  dsimp [z_patched]
  linarith

end ConstructiveSlotGraftBridge

/-! ## Section 7: Clean-Room Micro-Net / Host Slot-Graft Round-Trip & Tropical `ReLU` Cone Edits -/

section CleanRoomRoundTrip

private lemma inner_orth_proj_eq {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {r : ℕ} (q : Fin r → E) (horth : Orthonormal ℝ q) (x : E) (i : Fin r) :
    inner ℝ (q i) (∑ j : Fin r, inner ℝ (q j) x • q j) = inner ℝ (q i) x := by
  rw [inner_sum]
  have hite := orthonormal_iff_ite.mp horth
  have hterm : ∀ j : Fin r, inner ℝ (q i) (inner ℝ (q j) x • q j) =
      if i = j then inner ℝ (q j) x else 0 := fun j => by
    rw [real_inner_smul_right, hite i j]
    split_ifs <;> ring
  simp_rw [hterm]
  simp

/-- Pythagorean orthonormal-readout plus orthogonal-residual norm identity. -/
theorem pythagorean_subspace_complement_norm_exact
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {r : ℕ} (q : Fin r → E) (horth : Orthonormal ℝ q) (x : E) :
    (∑ j : Fin r, (inner ℝ (q j) x) ^ 2) +
      ‖x - ∑ j : Fin r, inner ℝ (q j) x • q j‖ ^ 2 = ‖x‖ ^ 2 := by
  let p : E := ∑ j : Fin r, inner ℝ (q j) x • q j
  have hp_orth : inner ℝ p (x - p) = 0 := by
    dsimp only [p]
    rw [sum_inner]
    apply Finset.sum_eq_zero
    intro i _
    rw [real_inner_smul_left, inner_sub_right, inner_orth_proj_eq q horth x i, sub_self, mul_zero]
  have hp_orth' : inner ℝ (x - p) p = 0 := by
    rw [real_inner_comm]
    exact hp_orth
  have hp_norm : ‖p‖ ^ 2 = ∑ j : Fin r, (inner ℝ (q j) x) ^ 2 := by
    rw [← real_inner_self_eq_norm_sq]
    change inner ℝ (∑ i : Fin r, inner ℝ (q i) x • q i) p = _
    rw [sum_inner]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [real_inner_smul_left, inner_orth_proj_eq q horth x i]
    ring
  have hx_split : x = p + (x - p) := by abel
  calc
    (∑ j : Fin r, (inner ℝ (q j) x) ^ 2) + ‖x - p‖ ^ 2
        = ‖p‖ ^ 2 + ‖x - p‖ ^ 2 := by rw [hp_norm]
    _ = ‖p + (x - p)‖ ^ 2 := by
        rw [← real_inner_self_eq_norm_sq (p + (x - p)), inner_add_left, inner_add_right,
          inner_add_right, hp_orth, hp_orth', real_inner_self_eq_norm_sq,
          real_inner_self_eq_norm_sq]
        ring
    _ = ‖x‖ ^ 2 := by rw [← hx_split]

/-- Standard `(r + 1)`-coordinate vector `(⟨q_0, x⟩, …, ⟨q_{r-1}, x⟩, ‖x - ∑ ⟨q_j, x⟩ q_j‖)`. -/
def compressedRMSVec {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {r : ℕ} (q : Fin r → E) (x : E) : Fin (r + 1) → ℝ :=
  Fin.snoc (fun j => inner ℝ (q j) x) ‖x - ∑ j : Fin r, inner ℝ (q j) x • q j‖

/-- Squared Euclidean norm of `compressedRMSVec q x` in `ℝ^{r+1}` equals ambient `‖x‖²`. -/
theorem compressedRMSVec_sq_sum_eq_norm_sq
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {r : ℕ} (q : Fin r → E) (horth : Orthonormal ℝ q) (x : E) :
    (∑ k : Fin (r + 1), (compressedRMSVec q x k) ^ 2) = ‖x‖ ^ 2 := by
  unfold compressedRMSVec
  rw [Fin.sum_univ_castSucc]
  simp only [Fin.snoc_castSucc, Fin.snoc_last]
  exact pythagorean_subspace_complement_norm_exact q horth x

/-- Standard `(r + 1)`-width `RMSNorm` scale identity. -/
theorem standard_rmsnorm_width_reduction_scale_eq
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {D r : ℕ} (hD : 0 < D) (q : Fin r → E) (horth : Orthonormal ℝ q)
    (ε : ℝ) (hε : 0 < ε) (x : E) :
    let z := compressedRMSVec q x
    let ratio := (D : ℝ) / ((r + 1 : ℕ) : ℝ)
    let gain_comp := Real.sqrt ratio
    let eps_comp := ratio * ε
    let rms_comp := Real.sqrt (eps_comp + (∑ k : Fin (r + 1), (z k) ^ 2) / ((r + 1 : ℕ) : ℝ))
    let rms_amb := Real.sqrt (ε + ‖x‖ ^ 2 / (D : ℝ))
    gain_comp / rms_comp = 1 / rms_amb := by
  intro z ratio gain_comp eps_comp rms_comp rms_amb
  have hD_pos : 0 < (D : ℝ) := Nat.cast_pos.mpr hD
  have hr1_pos : 0 < ((r + 1 : ℕ) : ℝ) := Nat.cast_pos.mpr (Nat.succ_pos r)
  have hratio_pos : 0 < ratio := div_pos hD_pos hr1_pos
  have hgain_pos : 0 < gain_comp := Real.sqrt_pos.mpr hratio_pos
  have hamb_arg_pos : 0 < ε + ‖x‖ ^ 2 / (D : ℝ) :=
    add_pos_of_pos_of_nonneg hε (div_nonneg (sq_nonneg _) hD_pos.le)
  have hrms_amb_pos : 0 < rms_amb := Real.sqrt_pos.mpr hamb_arg_pos
  have hinside : eps_comp + (∑ k : Fin (r + 1), (z k) ^ 2) / ((r + 1 : ℕ) : ℝ) =
      ratio * (ε + ‖x‖ ^ 2 / (D : ℝ)) := by
    dsimp only [eps_comp, ratio, z]
    rw [compressedRMSVec_sq_sum_eq_norm_sq q horth x]
    field_simp [hD_pos.ne', hr1_pos.ne']
  have hrms_comp_eq : rms_comp = gain_comp * rms_amb := by
    dsimp only [rms_comp, gain_comp, rms_amb]
    rw [hinside, Real.sqrt_mul hratio_pos.le]
  rw [hrms_comp_eq]
  field_simp [hgain_pos.ne', hrms_amb_pos.ne']

/-- Standard `(r + 1)`-width `RMSNorm` linear readout exactness. -/
theorem standard_rmsnorm_width_reduction_readout_exact
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {D r : ℕ} (hD : 0 < D) (q : Fin r → E) (horth : Orthonormal ℝ q)
    (α : Fin r → ℝ) (ε : ℝ) (hε : 0 < ε) (x : E) :
    let z := compressedRMSVec q x
    let w_comp : Fin (r + 1) → ℝ := Fin.snoc α 0
    let ratio := (D : ℝ) / ((r + 1 : ℕ) : ℝ)
    let gain_comp := Real.sqrt ratio
    let eps_comp := ratio * ε
    let rms_comp := Real.sqrt (eps_comp + (∑ k : Fin (r + 1), (z k) ^ 2) / ((r + 1 : ℕ) : ℝ))
    let rms_amb := Real.sqrt (ε + ‖x‖ ^ 2 / (D : ℝ))
    let w_amb : E := ∑ j : Fin r, α j • q j
    (∑ k : Fin (r + 1), w_comp k * (gain_comp * z k / rms_comp)) =
      inner ℝ w_amb ((1 / rms_amb) • x) := by
  intro z w_comp ratio gain_comp eps_comp rms_comp rms_amb w_amb
  have hscale := standard_rmsnorm_width_reduction_scale_eq hD q horth ε hε x
  dsimp only at hscale
  have hterm : ∀ k : Fin (r + 1),
      w_comp k * (gain_comp * z k / rms_comp) = w_comp k * ((1 / rms_amb) * z k) := fun k => by
    have hmul : gain_comp * z k / rms_comp = (gain_comp / rms_comp) * z k := by ring
    rw [hmul, hscale]
  simp_rw [hterm]
  dsimp only [w_comp, z, compressedRMSVec]
  rw [Fin.sum_univ_castSucc]
  simp only [Fin.snoc_castSucc, Fin.snoc_last, zero_mul, add_zero]
  dsimp only [w_amb]
  rw [real_inner_smul_right, sum_inner, Finset.mul_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [real_inner_smul_left]
  ring

/-- **Exact Commutativity Between `(r + 1)`-Width Micro-Net Antipodal Edit and Ambient Host Graft:**
evaluating `2 r_ed` antipodal `SwiGLU` edit neurons `(±Fin.snoc (α j) 0, ±λ_j Fin.snoc (α j) 0)`
after the micro-net's `(r + 1)`-dimensional `RMSNorm` produces the exact same output delta as the
ambient `D`-dimensional quadratic graft `(∑_j λ_j ⟨w_amb j, (1 / rms_amb) • x⟩²) * d_patch o`
across every `x : E`. -/
theorem cleanroom_quadratic_edit_micronet_host_commutes
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {D r r_ed m : ℕ} (hD : 0 < D) (q : Fin r → E) (horth : Orthonormal ℝ q)
    (α : Fin r_ed → Fin r → ℝ) (lam : Fin r_ed → ℝ) (d_patch : Fin m → ℝ)
    (ε : ℝ) (hε : 0 < ε) (x : E) (o : Fin m) :
    let z := compressedRMSVec q x
    let ratio := (D : ℝ) / ((r + 1 : ℕ) : ℝ)
    let gain_comp := Real.sqrt ratio
    let eps_comp := ratio * ε
    let rms_comp := Real.sqrt (eps_comp + (∑ k : Fin (r + 1), (z k) ^ 2) / ((r + 1 : ℕ) : ℝ))
    let rms_amb := Real.sqrt (ε + ‖x‖ ^ 2 / (D : ℝ))
    let g_micro : Fin r_ed → ℝ := fun j =>
      ∑ k : Fin (r + 1),
        (Fin.snoc (α j) (0 : ℝ) : Fin (r + 1) → ℝ) k * (gain_comp * z k / rms_comp)
    let w_amb : Fin r_ed → E := fun j => ∑ s : Fin r, α j s • q s
    (∑ j : Fin r_ed,
      d_patch o * (siluReal (g_micro j) * (lam j * g_micro j) +
        siluReal (-(g_micro j)) * (-(lam j * g_micro j)))) =
      (∑ j : Fin r_ed, lam j * (inner ℝ (w_amb j) ((1 / rms_amb) • x)) ^ 2) * d_patch o := by
  intro z ratio gain_comp eps_comp rms_comp rms_amb g_micro w_amb
  rw [Finset.sum_mul]
  refine Finset.sum_congr rfl fun j _ => ?_
  have hread := standard_rmsnorm_width_reduction_readout_exact hD q horth (α j) ε hε x
  dsimp only at hread
  have hg_eq : g_micro j = inner ℝ (w_amb j) ((1 / rms_amb) • x) := hread
  have hanti := antipodal_swiglu_pair_pure_quadratic (g_micro j)
  have hquad : siluReal (g_micro j) * (lam j * g_micro j) +
      siluReal (-(g_micro j)) * (-(lam j * g_micro j)) = lam j * (g_micro j) ^ 2 := by
    linear_combination lam j * hanti
  rw [hquad, hg_eq]
  ring

/-- A labeled family of closed metric balls indexed by `I`. -/
structure BallCover (E : Type*) [NormedAddCommGroup E] (Y I : Type*) where
  center : I → E
  radius : I → ℝ
  label : I → Y

/-- Multi-class strict winner predicate: `s y x` strictly beats every rival `j ≠ y`. -/
def IsStrictWinner {E Y : Type*} (s : Y → E → ℝ) (y : Y) (x : E) : Prop :=
  ∀ j : Y, j ≠ y → s j x < s y x

/-- Multi-class winner margin `min_{j ≠ y} (s_y(x) - s_j(x))`. -/
def winnerMargin {E Y : Type*} [Fintype Y] [DecidableEq Y]
    (s : Y → E → ℝ) (y : Y) (hy : (Finset.univ.erase y).Nonempty) (x : E) : ℝ :=
  (Finset.univ.erase y).inf' hy (fun j => s y x - s j x)

/-- Per-ball certified Lipschitz margin slack `M_i(c_i) - L r_i`. -/
def ballSlack {E Y I : Type*} [NormedAddCommGroup E]
    (M : I → E → ℝ) (L : ℝ) (C : BallCover E Y I) (i : I) : ℝ :=
  M i (C.center i) - L * C.radius i

/-- Cover perturbation stability radius `min_{i ∈ S} (M_i(c_i) - L r_i)`. -/
def coverStabilityRadius {E Y I : Type*} [NormedAddCommGroup E]
    (M : I → E → ℝ) (L : ℝ) (C : BallCover E Y I) (S : Finset I) (hS : S.Nonempty) : ℝ :=
  S.inf' hS (ballSlack M L C)

private theorem multiclass_winnerMargin_pos_iff {E Y : Type*} [Fintype Y] [DecidableEq Y]
    (s : Y → E → ℝ) (y : Y) (hy : (Finset.univ.erase y).Nonempty) (x : E) :
    0 < winnerMargin s y hy x ↔ IsStrictWinner s y x := by
  unfold winnerMargin IsStrictWinner
  rw [Finset.lt_inf'_iff]
  exact ⟨fun h j hj => by linarith [h j (Finset.mem_erase.mpr ⟨hj, Finset.mem_univ j⟩)],
    fun h j hj => by linarith [h j (Finset.mem_erase.mp hj).1]⟩

private theorem multiclass_winnerMargin_lipschitz {E Y : Type*} [NormedAddCommGroup E]
    [Fintype Y] [DecidableEq Y]
    (s : Y → E → ℝ) (y : Y) (hy : (Finset.univ.erase y).Nonempty) {L_s : ℝ}
    (hLip : ∀ c : Y, ∀ x₁ x₂ : E, |s c x₁ - s c x₂| ≤ L_s * ‖x₁ - x₂‖) :
    ∀ x₁ x₂ : E, |winnerMargin s y hy x₁ - winnerMargin s y hy x₂| ≤ (2 * L_s) * ‖x₁ - x₂‖ := by
  have hone : ∀ a b : E, winnerMargin s y hy a - winnerMargin s y hy b ≤ (2 * L_s) * ‖a - b‖ :=
    fun a b => by
      obtain ⟨j₀, hj₀, hmin⟩ := Finset.exists_mem_eq_inf' hy (fun j => s y b - s j b)
      have hle_a : winnerMargin s y hy a ≤ s y a - s j₀ a :=
        Finset.inf'_le (fun j => s y a - s j a) hj₀
      have hwb : winnerMargin s y hy b = s y b - s j₀ b := hmin
      linarith [(abs_le.mp (hLip y a b)).2, (abs_le.mp (hLip j₀ a b)).1]
  intro x₁ x₂
  rw [abs_le]
  have h2 := hone x₂ x₁
  rw [norm_sub_rev] at h2
  exact ⟨by linarith, hone x₁ x₂⟩

/-- Multi-class score perturbation stability across a certified ball cover. -/
theorem multiclass_score_perturbation_stability
    {E Y I : Type*} [NormedAddCommGroup E] [Fintype Y] [DecidableEq Y]
    {s s' : Y → E → ℝ} {C : BallCover E Y I} {S : Finset I} (hS : S.Nonempty)
    (hy : ∀ y : Y, (Finset.univ.erase y).Nonempty)
    {L_s : ℝ} (hL : 0 ≤ L_s)
    (hLip : ∀ c : Y, ∀ x₁ x₂ : E, |s c x₁ - s c x₂| ≤ L_s * ‖x₁ - x₂‖)
    (hpert : ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), ∀ c : Y,
      |s' c x - s c x| <
        coverStabilityRadius (fun j => winnerMargin s (C.label j) (hy (C.label j)))
          (2 * L_s) C S hS / 2) :
    ∀ i ∈ S, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      IsStrictWinner s' (C.label i) x := by
  let M : I → E → ℝ := fun j => winnerMargin s (C.label j) (hy (C.label j))
  let M' : I → E → ℝ := fun j => winnerMargin s' (C.label j) (hy (C.label j))
  intro i hi x hx
  set η := coverStabilityRadius M (2 * L_s) C S hS
  have hone : ∀ (a b : Y → E → ℝ), (∀ c : Y, |a c x - b c x| < η / 2) →
      winnerMargin a (C.label i) (hy (C.label i)) x -
        winnerMargin b (C.label i) (hy (C.label i)) x < η := fun a b hab => by
    obtain ⟨j₀, hj₀, hmin⟩ :=
      Finset.exists_mem_eq_inf' (hy (C.label i)) (fun j => b (C.label i) x - b j x)
    have hle_a : winnerMargin a (C.label i) (hy (C.label i)) x ≤ a (C.label i) x - a j₀ x :=
      Finset.inf'_le (fun j => a (C.label i) x - a j x) hj₀
    have hwb : winnerMargin b (C.label i) (hy (C.label i)) x = b (C.label i) x - b j₀ x := hmin
    linarith [(abs_lt.mp (hab (C.label i))).2, (abs_lt.mp (hab j₀)).1]
  have hpertM : |M' i x - M i x| < η := by
    rw [abs_lt]
    exact ⟨by linarith [hone s s' (fun c => by rw [abs_sub_comm]; exact hpert i hi x hx c)],
      hone s' s (hpert i hi x hx)⟩
  have hdist : ‖x - C.center i‖ ≤ C.radius i := by
    simpa [Metric.mem_closedBall, dist_eq_norm] using hx
  have hdev := le_trans
    (multiclass_winnerMargin_lipschitz s (C.label i) (hy (C.label i)) hLip x (C.center i))
    (mul_le_mul_of_nonneg_left hdist (by linarith : 0 ≤ 2 * L_s))
  have hη_le : η ≤ M i (C.center i) - (2 * L_s) * C.radius i :=
    Finset.inf'_le (ballSlack M (2 * L_s) C) hi
  have hpos : 0 < M' i x := by linarith [(abs_le.mp hdev).1, (abs_lt.mp hpertM).1]
  exact (multiclass_winnerMargin_pos_iff s' (C.label i) (hy (C.label i)) x).mp hpos

/-- **Dual-Deployment Protected `BallCover` Strict-Winner Preservation:**
when the clean-room edit `Q` vanishes on every protected ball (`Q x = 0`) and deployment rounding /
tail pruning error `ε_err` stays below `coverStabilityRadius / 2`, every protected ball strictly
retains its original `C.label i` winner. -/
theorem dual_deployment_protected_cover_strictWinner
    {E Y I : Type*} [NormedAddCommGroup E] [Fintype Y] [DecidableEq Y]
    {s_base s_patched : Y → E → ℝ} {Q : E → ℝ} {d_patch : Y → ℝ}
    {C : BallCover E Y I} {S_prot : Finset I} (hS : S_prot.Nonempty)
    (hy : ∀ y : Y, (Finset.univ.erase y).Nonempty)
    {L_s ε_err : ℝ} (hL : 0 ≤ L_s)
    (hLip : ∀ c : Y, ∀ x₁ x₂ : E, |s_base c x₁ - s_base c x₂| ≤ L_s * ‖x₁ - x₂‖)
    (hzero : ∀ i ∈ S_prot, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), Q x = 0)
    (herr : ∀ i ∈ S_prot, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), ∀ c : Y,
      |s_patched c x - (s_base c x + Q x * d_patch c)| ≤ ε_err)
    (hbudget : ε_err <
      coverStabilityRadius (fun j => winnerMargin s_base (C.label j) (hy (C.label j)))
        (2 * L_s) C S_prot hS / 2) :
    ∀ i ∈ S_prot, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i),
      IsStrictWinner s_patched (C.label i) x := by
  have herr_prot : ∀ i ∈ S_prot, ∀ x ∈ Metric.closedBall (C.center i) (C.radius i), ∀ c : Y,
      |s_patched c x - s_base c x| <
        coverStabilityRadius (fun j => winnerMargin s_base (C.label j) (hy (C.label j)))
          (2 * L_s) C S_prot hS / 2 := fun i hi x hx c => by
    have he := herr i hi x hx c
    rw [hzero i hi x hx, zero_mul, add_zero] at he
    exact lt_of_le_of_lt he hbudget
  exact multiclass_score_perturbation_stability hS hy hL hLip herr_prot

/-- **Dual-Deployment Active-Cone Certified Target Winner Flip:**
inside an active ball `closedBall c_act r_act` where `Q x ≥ τ > 0`, contrast satisfies
`d_patch y_new - d_patch y ≥ α > 0` for all `y ≠ y_new`, base deficit is at most `B_def`, and
`B_def + 2 * ε_err < τ * α`, the deployed network certifies `IsStrictWinner s_patched y_new x`. -/
theorem dual_deployment_active_cone_certified_flip
    {E Y : Type*} [NormedAddCommGroup E] [DecidableEq Y]
    {s_base s_patched : Y → E → ℝ} {Q : E → ℝ} {d_patch : Y → ℝ}
    {c_act : E} {r_act τ α B_def ε_err : ℝ} {y_new : Y}
    (hτ : 0 < τ) (hα : 0 < α)
    (hcone : ∀ x ∈ Metric.closedBall c_act r_act, τ ≤ Q x)
    (hpatch : ∀ y : Y, y ≠ y_new → α ≤ d_patch y_new - d_patch y)
    (hdef : ∀ x ∈ Metric.closedBall c_act r_act, ∀ y : Y, y ≠ y_new →
      s_base y x - s_base y_new x ≤ B_def)
    (herr : ∀ x ∈ Metric.closedBall c_act r_act, ∀ c : Y,
      |s_patched c x - (s_base c x + Q x * d_patch c)| ≤ ε_err)
    (hflip : B_def + 2 * ε_err < τ * α) :
    ∀ x ∈ Metric.closedBall c_act r_act, IsStrictWinner s_patched y_new x := by
  intro x hx y hy
  have hQx : τ ≤ Q x := hcone x hx
  have hpy : α ≤ d_patch y_new - d_patch y := hpatch y hy
  have hgain : τ * α ≤ Q x * (d_patch y_new - d_patch y) := by
    calc τ * α
        ≤ τ * (d_patch y_new - d_patch y) := mul_le_mul_of_nonneg_left hpy hτ.le
      _ ≤ Q x * (d_patch y_new - d_patch y) :=
          mul_le_mul_of_nonneg_right hQx (le_trans hα.le hpy)
  have hgain_exp : Q x * (d_patch y_new - d_patch y) =
      Q x * d_patch y_new - Q x * d_patch y := by ring
  have hd := hdef x hx y hy
  have he_new := (abs_le.mp (herr x hx y_new)).1
  have he_old := (abs_le.mp (herr x hx y)).2
  linarith

/-- **Zero-Leakage Outside Support for Tropical `ReLU` Polytope Cone Edits:**
whenever at least one half-space constraint fails (`∃ j ∈ S_con, ℓ j x ≤ θ j`), the compiled
pure-`ReLU` cone gate `reluMax2 (S_con.inf' hS (fun j => ℓ j x - θ j)) 0` vanishes identically. -/
theorem tropical_relu_cone_edit_zero_outside
    {E J : Type*} (S_con : Finset J) (hS : S_con.Nonempty)
    (ℓ : J → E → ℝ) (θ : J → ℝ) (x : E)
    (hout : ∃ j ∈ S_con, ℓ j x ≤ θ j) :
    reluMax2 (S_con.inf' hS (fun j => ℓ j x - θ j)) 0 = 0 := by
  rw [reluMax2_eq_max]
  obtain ⟨j₀, hj₀, hle⟩ := hout
  have hinf : S_con.inf' hS (fun j => ℓ j x - θ j) ≤ 0 :=
    le_trans (Finset.inf'_le (fun j => ℓ j x - θ j) hj₀) (by linarith)
  exact max_eq_right hinf

/-- **Certified Interior Activation for Tropical `ReLU` Polytope Cone Edits:**
whenever every half-space clears its threshold by at least `τ ≥ 0`, the compiled pure-`ReLU` cone
gate evaluates to at least `τ`. -/
theorem tropical_relu_cone_edit_ge_tau_inside
    {E J : Type*} (S_con : Finset J) (hS : S_con.Nonempty)
    (ℓ : J → E → ℝ) (θ : J → ℝ) (x : E) (τ : ℝ) (_hτ : 0 ≤ τ)
    (hin : ∀ j ∈ S_con, θ j + τ ≤ ℓ j x) :
    τ ≤ reluMax2 (S_con.inf' hS (fun j => ℓ j x - θ j)) 0 := by
  rw [reluMax2_eq_max]
  have hinf : τ ≤ S_con.inf' hS (fun j => ℓ j x - θ j) := by
    rw [Finset.le_inf'_iff]
    intro j hj
    linarith [hin j hj]
  exact le_trans hinf (le_max_left _ 0)

end CleanRoomRoundTrip

end

end StandaloneProofs.ModelEditingAndSafety.NonlinearLEACEFirewallAndZeroGhostMerging
