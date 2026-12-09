import Mathlib

/-!
# Data-Free `SwiGLU` Pruning Warranties, Coupled Hadamard-Gram Bounds & Huber-Capped Multi-Block Tubes

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
of data-free worst-case Euclidean-ball pruning warranties, coupled 2-way/3-way Hadamard-Gram spectral
bounds, 1st-order Jacobian-folded `O(ρ²)` pruning, Schur Hadamard-diagonal majorization, sharp
global `SiLU` analytic inequalities, and Huber-capped multi-block directional pullback tubes:

1. **Section 1 — Global `SiLU` Analytic Bounds, Exact Collinear Merging & Ball Pruning Warranties:**
   - `siluReal_abs_le_abs`, `siluReal_antipodal_sub`, `siluReal_global_two_lipschitz`: calculus-free
     `|silu(z)| ≤ |z|`, exact antipodal law `silu(z) - silu(-z) = z`, and global `2`-Lipschitzness.
   - `siluReal_neg_global_floor_neg_inv_e`, `siluReal_neg_sq_le_inv_e_sq`: calculus-free sharp
     negative-halfspace floor `-(1 / e) ≤ silu(z) ≤ 0` for all `z ≤ 0`.
   - `swiglu_collinear_exact_merge`: zero-error merging of collinear-gate/output `SwiGLU` neurons.
   - `swiglu_atom_l2_ball_bound`, `swiglu_pruned_subset_ball_bound`, `swiglu_pruning_argmax_ball_warranty`:
     universal non-asymptotic Euclidean-ball pruning error and argmax preservation certificates.

2. **Section 2 — Khatri–Rao Hadamard-Gram Identity, SVD-Free Duality & Spectral Product Bounds:**
   - `khatriRao_gram_eq_hadamard`: exact Gram–Hadamard identity `(A ⊙ B)ᵀ (A ⊙ B) = (Aᵀ A) ∘ (Bᵀ B)`.
   - `transpose_op_norm_sq_le_of_gram_le`: SVD-free transpose operator-norm duality via Cauchy–Schwarz.
   - `swiglu_khatriRao_hadamard_pruning_sq_bound`, `swiglu_khatriRao_hadamard_l2_ball_bound`:
     `O(p² d_in)` Hadamard-Gram fourth-moment ball warranty eliminating the `|P|`-summand gap.
   - `sum_sq_le_sq_sum_abs`, `swiglu_three_spectral_pruning_sq_bound`: closed-form three-spectral-norm
     pruning bound `‖F_P(x)‖₂² ≤ λ_d λ_g λ_u R⁴`.

3. **Section 3 — Coupled `Wd`-Hadamard-Gram Even/Odd Bound & Differential Jacobian Lipschitz Law:**
   - `siluOddHalf_bounds`: calculus-free `|silu(z) - z/2| ≤ |z|/2` and `(silu(z) - z/2)² ≤ z²/4`.
   - `swiglu_even_half_coupled_gram_sq_bound`, `swiglu_coupled_even_odd_l2_ball_bound`: pulls `Wd`
     signed cancellation directly inside `Wd ((Wg Wgᵀ) ∘ (Wu Wuᵀ)) Wdᵀ`.
   - `swiglu_khatriRao_jacobian_lipschitz_bound`: `‖F(x') - F(x)‖₂ ≤ 3 R √(λ_d λ_kr) ‖x' - x‖₂`.

4. **Section 4 — Sharp Global Quartic `SiLU` Remainder & 3-Way Coupled Hadamard-Gram Cubic Bound:**
   - `siluQuarticRem_even`, `siluReal_quartic_remainder_global_bounds`: sharp global Maclaurin +
     quadratic envelope `-(min(z²/4, z⁴/48)) ≤ silu(z) - z/2 - z²/4 ≤ 0` for all `z ∈ ℝ`.
   - `swiglu_cubic_three_way_coupled_gram_sq_bound`: SVD-free 3-way coupled PSD Gram bound
     `Wd (Gg ∘ Gg ∘ Gu) Wdᵀ` for the leading cubic `SwiGLU` tensor.

5. **Section 5 — First-Order Jacobian-Folded `O(ρ²)` Pruning & Schur Hadamard-Diagonal Majorization:**
   - `hasDerivAt_siluReal`, `siluDerivReal_global_one_lipschitz`, `siluReal_quadratic_taylor_remainder`:
     global `1`-Lipschitzness of `silu'` and quadratic Taylor bound `(1/2)(z' - z)²`.
   - `first_order_jacobian_folded_pruning_sq_bound`, `single_neuron_first_order_quadratic_remainder`:
     folding `b_fold = F_P(x₀)` and `J_fold = DF_P(x₀)` cancels 0-th and 1st-order drift to `O(ρ²)`.
   - `schur_hadamard_diag_gram_bound`: `O(n³)` Schur majorization avoiding `p × p` Gram allocation.

6. **Section 6 — Globally Huber-Capped `SiLU` Tubes, Pre-RMSNorm Damping & Normalized-Read Bridge:**
   - `rmsnorm_weighted_output_saturation`, `unit_projection_inverse_norm_damping`,
     `multilayer_rmsnorm_residual_step_bound`: residual-norm-independent saturation and `2 / ‖h‖₂`
     inverse-norm damping across residual blocks.
   - `abs_siluDerivReal_le_two`, `siluReal_huber_capped_first_order_remainder`: global Huber-capped
     first-order remainder `|silu(z₀ + δ) - silu(z₀) - silu'(z₀) δ| ≤ min((1/2) δ², 4 |δ|)`.
   - `huber_capped_recurrence_linear_growth_vs_quadratic_blowup`: eliminates `r₀^{2^L}` runaway,
     yielding global `O(r₀)` scaling `r_L ≤ (A + C)^L r₀`.
   - `telescoped_huber_multiblock_tube_bound`: arbitrary-depth `Fin L` suffix-operator telescoping.
   - `second_order_taylor_two_step_composition`, `local_taylor_tube_normalized_read_strict_certificate`:
     composes second-order local Taylor tubes directly into exact normalized-readout ball certification.

## Prior Art & Attribution
- **Provenance:** `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Verified Literature Citations:**
  - **C. G. Khatri & C. Radhakrishna Rao**, "Solutions to some functional equations and their
    applications to characterization of probability distributions," *Sankhyā: The Indian Journal of
    Statistics, Series A* 30(2):167–180, 1968 (Khatri–Rao product and Gram–Hadamard identity
    `(A ⊙ B)ᵀ (A ⊙ B) = (Aᵀ A) ∘ (Bᵀ B)` avoiding `d_in²` or `d_in³` allocation).
  - **Noam Shazeer**, "GLU Variants Improve Transformer," arXiv:2002.05202, 2020 (`SwiGLU` gated MLP
    architecture).
  - **Biao Zhang & Rico Sennrich**, "Root Mean Square Layer Normalization," *NeurIPS 2019*; and
    **Ruibin Xiong et al.**, "On Layer Normalization in the Transformer Architecture," *ICML 2020*
    (Pre-RMSNorm residual block formulation).
- **Exact Contribution Beyond Literature:**
  1. Proves sharp global `SiLU` analytic inequalities in Lean 4: calculus-free `-(1/e) ≤ silu(z) ≤ 0`
     for `z ≤ 0`, even/odd half-slope bound `|silu(z) - z/2| ≤ |z|/2`, sharp global quartic Maclaurin
     envelope `-min(z²/4, z⁴/48) ≤ silu(z) - z/2 - z²/4 ≤ 0` for all `z ∈ ℝ`, and globally Huber-capped
     first-order remainder `|silu(z₀ + δ) - silu(z₀) - silu'(z₀) δ| ≤ min((1/2) δ², 4 |δ|)` eliminating
     super-exponential `r^{2^L}` multi-layer blowup (`r_L ≤ (A + C)^L r₀`).
  2. Pulls `Wd` signed cancellation directly inside the `m × m` PSD matrices
     `Wd ((Wg Wgᵀ) ∘ (Wu Wuᵀ)) Wdᵀ` and `Wd (Gg ∘ Gg ∘ Gu) Wdᵀ` via SVD-free transpose Gram duality,
     and pairs them with `O(ρ²)` 1st-order Jacobian folding and `O(n³)` Schur diagonal majorization.

## Scope & Non-Claims
- Bounds hold universally over closed Euclidean balls `‖x‖₂ ≤ R` (data-free); spectral upper bounds
  `lam_d`, `lam_kr`, `lam_c`, `lam_cubic`, `lam_g`, `lam_u` are explicit real hypotheses supplied by
  the caller.
- While Huber capping prevents `r^{2^L}` finite-time blowup, worst-case linear depth amplification
  `(A + C)^L r₀` can still be large across deep networks at wide input radii.
- `multilayer_rmsnorm_residual_step_bound` takes an explicit unit-sphere Lipschitz constant `L_unit`
  and pruning budget `B_prune`; local ball-wise RMSNorm Lipschitz sharpening on Euclidean balls is
  established separately.
- `local_taylor_tube_normalized_read_strict_certificate` requires an orthogonal unit direction
  `u ⊥ e` (i.e., `dim E ≥ 2`) and caller-supplied local center-Jacobian and Hessian bounds `L₁, H₂`
  on the upstream ball `B(h₀, r₀)`.
-/

set_option autoImplicit false

namespace StandaloneProofs.MechanisticInterpretability.SwiGLUPruningWarrantyAndMultiBlockDirectionalTubes

open scoped BigOperators Matrix
open Finset Matrix

/-! ## Section 1: Global `SiLU` Analytic Bounds, Exact Collinear Merging & Ball Pruning Warranties -/

section SiluAndBallPruning

/-- Exact real `SiLU` activation `z / (1 + exp(-z))`. -/
noncomputable def siluReal (z : ℝ) : ℝ :=
  z / (1 + Real.exp (-z))

/-- Euclidean `ℓ₂` norm `√(∑_j (v j)²)` on `Fin n → ℝ`. -/
noncomputable def vecL2 {n : ℕ} (v : Fin n → ℝ) : ℝ :=
  Real.sqrt (∑ j : Fin n, (v j) ^ 2)

/-- Standard dot product `∑_j u_j v_j` on `Fin n → ℝ`. -/
def vecDot {n : ℕ} (u v : Fin n → ℝ) : ℝ :=
  ∑ j : Fin n, u j * v j

theorem vecL2_nonneg {n : ℕ} (v : Fin n → ℝ) : 0 ≤ vecL2 v :=
  Real.sqrt_nonneg _

theorem vecL2_sq {n : ℕ} (v : Fin n → ℝ) : (vecL2 v) ^ 2 = ∑ j : Fin n, (v j) ^ 2 :=
  Real.sq_sqrt (Finset.sum_nonneg fun _ _ => sq_nonneg _)

/-- Global `SiLU` magnitude envelope: for every `z ∈ ℝ`, `|siluReal z| ≤ |z|`. -/
theorem siluReal_abs_le_abs (z : ℝ) : |siluReal z| ≤ |z| := by
  unfold siluReal
  have hexp : 0 < Real.exp (-z) := Real.exp_pos (-z)
  have hden_pos : 0 < 1 + Real.exp (-z) := by linarith
  rw [abs_div, abs_of_pos hden_pos, div_le_iff₀ hden_pos]
  nlinarith [abs_nonneg z]

theorem siluReal_sq_le_sq (z : ℝ) : (siluReal z) ^ 2 ≤ z ^ 2 := by
  rw [← sq_abs, ← sq_abs z]
  exact pow_le_pow_left₀ (abs_nonneg _) (siluReal_abs_le_abs z) 2

/-- Exact `SiLU` antipodal difference identity: `siluReal z - siluReal (-z) = z` for all `z ∈ ℝ`. -/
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

/-- Nonnegative-domain `SiLU` monotonicity and `2`-Lipschitz bound (`0 ≤ b ≤ a`). -/
private lemma siluReal_sub_bounds_nonneg {a b : ℝ} (hb0 : 0 ≤ b) (hba : b ≤ a) :
    0 ≤ siluReal a - siluReal b ∧ siluReal a - siluReal b ≤ 2 * (a - b) := by
  unfold siluReal
  set ea := Real.exp (-a)
  set eb := Real.exp (-b)
  have hea_pos : 0 < ea := Real.exp_pos (-a)
  have heb_pos : 0 < eb := Real.exp_pos (-b)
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

/-- Calculus-free global `2`-Lipschitz `SiLU` theorem: for all `a, b ∈ ℝ`,
`|siluReal a - siluReal b| ≤ 2 * |a - b|`. -/
theorem siluReal_global_two_lipschitz (a b : ℝ) :
    |siluReal a - siluReal b| ≤ 2 * |a - b| := by
  rcases le_total b a with hba | hab
  · simpa [abs_of_nonneg (sub_nonneg.mpr hba)] using siluReal_lip_ordered hba
  · rw [abs_sub_comm, abs_sub_comm a b]
    simpa [abs_of_nonneg (sub_nonneg.mpr hab)] using siluReal_lip_ordered hab

/-- Calculus-free global negative `SiLU` floor: for every `z ≤ 0`,
`-(1 / e) ≤ siluReal z ≤ 0`. -/
theorem siluReal_neg_global_floor_neg_inv_e (z : ℝ) (hz : z ≤ 0) :
    -(1 / Real.exp 1) ≤ siluReal z ∧ siluReal z ≤ 0 := by
  unfold siluReal
  have hexp_pos : 0 < Real.exp (-z) := Real.exp_pos (-z)
  have hden_pos : 0 < 1 + Real.exp (-z) := by linarith
  have he1_pos : 0 < Real.exp 1 := Real.exp_pos 1
  refine ⟨?_, div_nonpos_of_nonpos_of_nonneg hz hden_pos.le⟩
  have hlin : -z ≤ Real.exp (-z - 1) := by
    have h := Real.add_one_le_exp (-z - 1)
    linarith
  have hmul_e : (-z) * Real.exp 1 ≤ Real.exp (-z) := by
    calc (-z) * Real.exp 1
        ≤ Real.exp (-z - 1) * Real.exp 1 := mul_le_mul_of_nonneg_right hlin he1_pos.le
      _ = Real.exp ((-z - 1) + 1) := (Real.exp_add (-z - 1) 1).symm
      _ = Real.exp (-z) := by ring_nf
  rw [← neg_div, div_le_div_iff₀ he1_pos hden_pos]
  linarith

/-- Squared negative-halfspace bound: `(siluReal z)² ≤ 1 / e²` for all `z ≤ 0`. -/
theorem siluReal_neg_sq_le_inv_e_sq (z : ℝ) (hz : z ≤ 0) :
    (siluReal z) ^ 2 ≤ 1 / (Real.exp 1) ^ 2 := by
  have hb := siluReal_neg_global_floor_neg_inv_e z hz
  have habs : |siluReal z| ≤ 1 / Real.exp 1 := by
    rw [abs_of_nonpos hb.2]
    linarith [hb.1]
  have hsq := pow_le_pow_left₀ (abs_nonneg (siluReal z)) habs 2
  rw [sq_abs, div_pow, one_pow] at hsq
  exact hsq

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

theorem vecL2_add_le {n : ℕ} (u v : Fin n → ℝ) :
    vecL2 (fun j => u j + v j) ≤ vecL2 u + vecL2 v := by
  have hsq : (vecL2 (fun j => u j + v j)) ^ 2 ≤ (vecL2 u + vecL2 v) ^ 2 := by
    rw [vecL2_sq]
    have hexpand : (∑ j : Fin n, (u j + v j) ^ 2) =
        (∑ j : Fin n, (u j) ^ 2) + 2 * vecDot u v + (∑ j : Fin n, (v j) ^ 2) := by
      unfold vecDot
      rw [Finset.mul_sum, ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun j _ => by ring
    have hcs : vecDot u v ≤ vecL2 u * vecL2 v :=
      (le_abs_self _).trans (abs_vecDot_le_vecL2_mul u v)
    have hrhs : (vecL2 u + vecL2 v) ^ 2 =
        (vecL2 u) ^ 2 + 2 * (vecL2 u * vecL2 v) + (vecL2 v) ^ 2 := by ring
    rw [hexpand, hrhs, vecL2_sq, vecL2_sq]
    linarith
  have hnn : 0 ≤ vecL2 u + vecL2 v := add_nonneg (vecL2_nonneg u) (vecL2_nonneg v)
  have hrt := Real.sqrt_le_sqrt hsq
  rwa [Real.sqrt_sq (vecL2_nonneg _), Real.sqrt_sq hnn] at hrt

theorem vecL2_finset_sum_le {ι : Type*} [DecidableEq ι] {n : ℕ}
    (S : Finset ι) (f : ι → Fin n → ℝ) :
    vecL2 (fun j => ∑ i ∈ S, f i j) ≤ ∑ i ∈ S, vecL2 (f i) := by
  induction S using Finset.induction_on with
  | empty => simp [vecL2]
  | @insert a s ha ih =>
    have hstep : (fun j => ∑ i ∈ insert a s, f i j) =
        fun j => f a j + ∑ i ∈ s, f i j := by
      funext j
      exact Finset.sum_insert ha
    rw [hstep, Finset.sum_insert ha]
    have htri := vecL2_add_le (f a) (fun j => ∑ i ∈ s, f i j)
    linarith

/-- Single `SwiGLU` atom output `silu(⟨w_g, x⟩) * ⟨w_u, x⟩ * d`. -/
noncomputable def swigluAtom {n m : ℕ} (wg wu : Fin n → ℝ) (d : Fin m → ℝ)
    (x : Fin n → ℝ) : Fin m → ℝ :=
  fun k => siluReal (vecDot wg x) * vecDot wu x * d k

/-- Zero-error collinear gate and output merging: two `SwiGLU` neurons sharing gate vector `wg`
and collinear output vectors `α₁ • d`, `α₂ • d` collapse into a single neuron with `0` error. -/
theorem swiglu_collinear_exact_merge {n m : ℕ}
    (wg wu1 wu2 x : Fin n → ℝ) (d : Fin m → ℝ) (α1 α2 : ℝ) (k : Fin m) :
    swigluAtom wg wu1 (fun l => α1 * d l) x k +
      swigluAtom wg wu2 (fun l => α2 * d l) x k =
    swigluAtom wg (fun j => α1 * wu1 j + α2 * wu2 j) d x k := by
  unfold swigluAtom vecDot
  have hlin : (∑ j : Fin n, (α1 * wu1 j + α2 * wu2 j) * x j) =
      α1 * (∑ j : Fin n, wu1 j * x j) + α2 * (∑ j : Fin n, wu2 j * x j) := by
    simp only [add_mul, Finset.sum_add_distrib, mul_assoc, ← Finset.mul_sum]
  rw [hlin]
  ring

/-- Scalar squared-output ball bound: whenever `∑_j x_j² ≤ R²` (`0 ≤ R`),
`(silu(⟨w_g, x⟩) * ⟨w_u, x⟩)² ≤ R⁴ * (∑ w_g²) * (∑ w_u²)`. -/
theorem swiglu_atom_scalar_ball_sq_bound {n : ℕ}
    (wg wu x : Fin n → ℝ) (R : ℝ) (_hR : 0 ≤ R)
    (hx : (∑ j : Fin n, (x j) ^ 2) ≤ R ^ 2) :
    (siluReal (vecDot wg x) * vecDot wu x) ^ 2 ≤
      R ^ 4 * (∑ j : Fin n, (wg j) ^ 2) * (∑ j : Fin n, (wu j) ^ 2) := by
  rw [mul_pow]
  have hg1 : (siluReal (vecDot wg x)) ^ 2 ≤ (vecDot wg x) ^ 2 :=
    siluReal_sq_le_sq _
  have hg2 : (vecDot wg x) ^ 2 ≤ (∑ j : Fin n, (wg j) ^ 2) * R ^ 2 := by
    calc (vecDot wg x) ^ 2
        ≤ (∑ j : Fin n, (wg j) ^ 2) * (∑ j : Fin n, (x j) ^ 2) := vecDot_sq_le wg x
      _ ≤ (∑ j : Fin n, (wg j) ^ 2) * R ^ 2 :=
          mul_le_mul_of_nonneg_left hx (Finset.sum_nonneg fun _ _ => sq_nonneg _)
  have hu2 : (vecDot wu x) ^ 2 ≤ (∑ j : Fin n, (wu j) ^ 2) * R ^ 2 := by
    calc (vecDot wu x) ^ 2
        ≤ (∑ j : Fin n, (wu j) ^ 2) * (∑ j : Fin n, (x j) ^ 2) := vecDot_sq_le wu x
      _ ≤ (∑ j : Fin n, (wu j) ^ 2) * R ^ 2 :=
          mul_le_mul_of_nonneg_left hx (Finset.sum_nonneg fun _ _ => sq_nonneg _)
  have hprod : (siluReal (vecDot wg x)) ^ 2 * (vecDot wu x) ^ 2 ≤
      ((∑ j : Fin n, (wg j) ^ 2) * R ^ 2) * ((∑ j : Fin n, (wu j) ^ 2) * R ^ 2) :=
    mul_le_mul (hg1.trans hg2) hu2 (sq_nonneg _)
      (mul_nonneg (Finset.sum_nonneg fun _ _ => sq_nonneg _) (sq_nonneg R))
  calc (siluReal (vecDot wg x)) ^ 2 * (vecDot wu x) ^ 2
      ≤ ((∑ j : Fin n, (wg j) ^ 2) * R ^ 2) * ((∑ j : Fin n, (wu j) ^ 2) * R ^ 2) := hprod
    _ = R ^ 4 * (∑ j : Fin n, (wg j) ^ 2) * (∑ j : Fin n, (wu j) ^ 2) := by ring

/-- Single-atom vector `ℓ₂` ball bound across all `vecL2 x ≤ R`. -/
theorem swiglu_atom_l2_ball_bound {n m : ℕ}
    (wg wu : Fin n → ℝ) (d : Fin m → ℝ) (x : Fin n → ℝ)
    (R : ℝ) (hR : 0 ≤ R) (hx : vecL2 x ≤ R) :
    vecL2 (swigluAtom wg wu d x) ≤ R ^ 2 * vecL2 wg * vecL2 wu * vecL2 d := by
  have hx_sq : (∑ j : Fin n, (x j) ^ 2) ≤ R ^ 2 := by
    rw [← vecL2_sq x]
    exact pow_le_pow_left₀ (vecL2_nonneg x) hx 2
  have hscalar := swiglu_atom_scalar_ball_sq_bound wg wu x R hR hx_sq
  have hvec_sq :
      (vecL2 (swigluAtom wg wu d x)) ^ 2 ≤
        (R ^ 2 * vecL2 wg * vecL2 wu * vecL2 d) ^ 2 := by
    rw [vecL2_sq]
    have hpull : (∑ k : Fin m, (swigluAtom wg wu d x k) ^ 2) =
        (siluReal (vecDot wg x) * vecDot wu x) ^ 2 * (∑ k : Fin m, (d k) ^ 2) := by
      unfold swigluAtom
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun k _ => by ring
    rw [hpull]
    have hd_nn : 0 ≤ ∑ k : Fin m, (d k) ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
    have hstep := mul_le_mul_of_nonneg_right hscalar hd_nn
    have hrhs : (R ^ 2 * vecL2 wg * vecL2 wu * vecL2 d) ^ 2 =
        (R ^ 4 * (∑ j : Fin n, (wg j) ^ 2) * (∑ j : Fin n, (wu j) ^ 2)) *
          (∑ k : Fin m, (d k) ^ 2) := by
      have hpow : (R ^ 2 * vecL2 wg * vecL2 wu * vecL2 d) ^ 2 =
          (R ^ 2) ^ 2 * (vecL2 wg) ^ 2 * (vecL2 wu) ^ 2 * (vecL2 d) ^ 2 := by ring
      rw [hpow, vecL2_sq, vecL2_sq, vecL2_sq]
      ring
    rwa [hrhs]
  have hrhs_nn : 0 ≤ R ^ 2 * vecL2 wg * vecL2 wu * vecL2 d :=
    mul_nonneg (mul_nonneg (mul_nonneg (sq_nonneg R) (vecL2_nonneg wg)) (vecL2_nonneg wu))
      (vecL2_nonneg d)
  have hrt := Real.sqrt_le_sqrt hvec_sq
  rwa [Real.sqrt_sq (vecL2_nonneg _), Real.sqrt_sq hrhs_nn] at hrt

/-- Subset-pruning global ball bound: pruning any subset `P : Finset (Fin r)` of `SwiGLU` atoms
changes the layer output on any `vecL2 x ≤ R` by at most `R² ∑_{i ∈ P} ‖w_{g,i}‖₂ ‖w_{u,i}‖₂ ‖d_i‖₂`. -/
theorem swiglu_pruned_subset_ball_bound {r n m : ℕ}
    (wg wu : Fin r → Fin n → ℝ) (d : Fin r → Fin m → ℝ)
    (P : Finset (Fin r)) (x : Fin n → ℝ) (R : ℝ) (hR : 0 ≤ R) (hx : vecL2 x ≤ R) :
    let F_full : Fin m → ℝ := fun k => ∑ i : Fin r, swigluAtom (wg i) (wu i) (d i) x k
    let F_kept : Fin m → ℝ := fun k => ∑ i ∈ Finset.univ \ P, swigluAtom (wg i) (wu i) (d i) x k
    vecL2 (fun k => F_full k - F_kept k) ≤
      R ^ 2 * ∑ i ∈ P, vecL2 (wg i) * vecL2 (wu i) * vecL2 (d i) := by
  intro F_full F_kept
  have hdiff : (fun k => F_full k - F_kept k) =
      fun k => ∑ i ∈ P, swigluAtom (wg i) (wu i) (d i) x k := by
    funext k
    dsimp [F_full, F_kept]
    have hpart : (∑ i : Fin r, swigluAtom (wg i) (wu i) (d i) x k) =
        (∑ i ∈ Finset.univ \ P, swigluAtom (wg i) (wu i) (d i) x k) +
        (∑ i ∈ P, swigluAtom (wg i) (wu i) (d i) x k) := by
      rw [← Finset.sum_union Finset.sdiff_disjoint,
        Finset.sdiff_union_of_subset (Finset.subset_univ P)]
    linarith
  rw [hdiff, Finset.mul_sum]
  refine (vecL2_finset_sum_le P _).trans ?_
  refine Finset.sum_le_sum fun i _ => ?_
  simpa [mul_assoc] using swiglu_atom_l2_ball_bound (wg i) (wu i) (d i) x R hR hx

/-- Zero-data certified argmax winner warranty: whenever the linear contrast margin exceeds
`R² ‖c_diff‖₂ ∑_{i ∈ P} ‖w_{g,i}‖₂ ‖w_{u,i}‖₂ ‖d_i‖₂`, pruning `P` preserves strict sign at `x`. -/
theorem swiglu_pruning_argmax_ball_warranty {r n m : ℕ}
    (wg wu : Fin r → Fin n → ℝ) (d : Fin r → Fin m → ℝ)
    (P : Finset (Fin r)) (c_diff : Fin m → ℝ)
    (x : Fin n → ℝ) (R : ℝ) (hR : 0 ≤ R) (hx : vecL2 x ≤ R)
    (hmargin :
      vecL2 c_diff * (R ^ 2 * ∑ i ∈ P, vecL2 (wg i) * vecL2 (wu i) * vecL2 (d i)) <
        vecDot c_diff (fun k => ∑ i : Fin r, swigluAtom (wg i) (wu i) (d i) x k)) :
    0 < vecDot c_diff (fun k => ∑ i ∈ Finset.univ \ P, swigluAtom (wg i) (wu i) (d i) x k) := by
  set F_full : Fin m → ℝ := fun k => ∑ i : Fin r, swigluAtom (wg i) (wu i) (d i) x k
  set F_kept : Fin m → ℝ := fun k => ∑ i ∈ Finset.univ \ P, swigluAtom (wg i) (wu i) (d i) x k
  have hlin : vecDot c_diff F_full - vecDot c_diff F_kept =
      vecDot c_diff (fun k => F_full k - F_kept k) := by
    unfold vecDot
    rw [← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun k _ => by ring
  have hdrift_le : vecDot c_diff (fun k => F_full k - F_kept k) ≤
      vecL2 c_diff * (R ^ 2 * ∑ i ∈ P, vecL2 (wg i) * vecL2 (wu i) * vecL2 (d i)) := by
    calc vecDot c_diff (fun k => F_full k - F_kept k)
        ≤ |vecDot c_diff (fun k => F_full k - F_kept k)| := le_abs_self _
      _ ≤ vecL2 c_diff * vecL2 (fun k => F_full k - F_kept k) :=
          abs_vecDot_le_vecL2_mul _ _
      _ ≤ vecL2 c_diff * (R ^ 2 * ∑ i ∈ P, vecL2 (wg i) * vecL2 (wu i) * vecL2 (d i)) :=
          mul_le_mul_of_nonneg_left
            (swiglu_pruned_subset_ball_bound wg wu d P x R hR hx)
            (vecL2_nonneg c_diff)
  linarith

end SiluAndBallPruning

/-! ## Section 2: Khatri–Rao Hadamard-Gram Identity, SVD-Free Duality & Spectral Pruning Warranties -/

section KhatriRaoSpectralPruning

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

/-- Kronecker self-square norm identity: `∑_{a, b} (x_a x_b)² = (∑_a x_a²)²`. -/
theorem kron_self_norm_sq {n : ℕ} (x : Fin n → ℝ) :
    (∑ a : Fin n, ∑ b : Fin n, (x a * x b) ^ 2) = (∑ a : Fin n, (x a) ^ 2) ^ 2 := by
  calc (∑ a : Fin n, ∑ b : Fin n, (x a * x b) ^ 2)
      = ∑ a : Fin n, ∑ b : Fin n, (x a) ^ 2 * (x b) ^ 2 := by
          refine Finset.sum_congr rfl fun a _ =>
            Finset.sum_congr rfl fun b _ => mul_pow (x a) (x b) 2
    _ = ∑ a : Fin n, (x a) ^ 2 * (∑ b : Fin n, (x b) ^ 2) := by
          refine Finset.sum_congr rfl fun a _ => (Finset.mul_sum _ _ _).symm
    _ = (∑ a : Fin n, (x a) ^ 2) * (∑ b : Fin n, (x b) ^ 2) := (Finset.sum_mul _ _ _).symm
    _ = (∑ a : Fin n, (x a) ^ 2) ^ 2 := (sq _).symm

/-- SVD-free transpose operator-norm duality: an upper bound `lam ≥ 0` on the `p × p` Gram quadratic
form `zᵀ (Kᵀ K) z ≤ lam * ∑ z_i²` implies the dual bound `‖Kᵀ u‖₂² ≤ lam * ‖u‖₂²` for all `u`. -/
theorem transpose_op_norm_sq_le_of_gram_le {M p : Type*} [Fintype M] [Fintype p]
    (K : Matrix M p ℝ) (lam : ℝ) (hlam_nn : 0 ≤ lam)
    (hgram : ∀ z : p → ℝ,
      (∑ i : p, ∑ j : p, z i * (K.transpose * K) i j * z j) ≤ lam * (∑ i : p, (z i) ^ 2))
    (u : M → ℝ) :
    (∑ i : p, (∑ m : M, K m i * u m) ^ 2) ≤ lam * (∑ m : M, (u m) ^ 2) := by
  let z : p → ℝ := fun i => ∑ m : M, K m i * u m
  change (∑ i : p, (z i) ^ 2) ≤ lam * (∑ m : M, (u m) ^ 2)
  by_cases hz0 : (∑ i : p, (z i) ^ 2) = 0
  · rw [hz0]
    exact mul_nonneg hlam_nn (Finset.sum_nonneg fun _ _ => sq_nonneg _)
  · have hz_pos : 0 < ∑ i : p, (z i) ^ 2 :=
      lt_of_le_of_ne (Finset.sum_nonneg fun _ _ => sq_nonneg _) (Ne.symm hz0)
    have hinner : (∑ i : p, (z i) ^ 2) = ∑ m : M, (∑ i : p, K m i * z i) * u m := by
      calc (∑ i : p, (z i) ^ 2)
          = ∑ i : p, z i * (∑ m : M, K m i * u m) := by
              refine Finset.sum_congr rfl fun i _ => sq (z i)
        _ = ∑ i : p, ∑ m : M, z i * (K m i * u m) := by
              refine Finset.sum_congr rfl fun i _ => Finset.mul_sum _ _ _
        _ = ∑ m : M, ∑ i : p, z i * (K m i * u m) := Finset.sum_comm
        _ = ∑ m : M, (∑ i : p, K m i * z i) * u m := by
              refine Finset.sum_congr rfl fun m _ => ?_
              rw [Finset.sum_mul]
              refine Finset.sum_congr rfl fun i _ => by ring
    have hKz_sq :
        (∑ m : M, (∑ i : p, K m i * z i) ^ 2) =
          ∑ i : p, ∑ j : p, z i * (K.transpose * K) i j * z j := by
      simp only [Matrix.mul_apply, Matrix.transpose_apply, sq]
      calc (∑ m : M, (∑ i : p, K m i * z i) * (∑ j : p, K m j * z j))
          = ∑ m : M, ∑ i : p, ∑ j : p, (K m i * z i) * (K m j * z j) := by
              refine Finset.sum_congr rfl fun m _ => ?_
              rw [Finset.sum_mul]
              refine Finset.sum_congr rfl fun i _ => Finset.mul_sum _ _ _
        _ = ∑ i : p, ∑ m : M, ∑ j : p, (K m i * z i) * (K m j * z j) := Finset.sum_comm
        _ = ∑ i : p, ∑ j : p, ∑ m : M, (K m i * z i) * (K m j * z j) := by
              refine Finset.sum_congr rfl fun i _ => Finset.sum_comm
        _ = ∑ i : p, ∑ j : p, z i * (∑ m : M, K m i * K m j) * z j := by
              refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
              have hms := Finset.mul_sum (Finset.univ : Finset M) (fun m => K m i * K m j) (z i)
              have hsm := Finset.sum_mul (Finset.univ : Finset M)
                (fun m => z i * (K m i * K m j)) (z j)
              rw [hms, hsm]
              refine Finset.sum_congr rfl fun m _ => by ring
    have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
      (fun m : M => ∑ i : p, K m i * z i) u
    rw [← hinner, hKz_sq] at hcs
    have hstep : ((∑ i : p, (z i) ^ 2)) ^ 2 ≤
        (lam * (∑ i : p, (z i) ^ 2)) * (∑ m : M, (u m) ^ 2) :=
      hcs.trans (mul_le_mul_of_nonneg_right (hgram z) (Finset.sum_nonneg fun _ _ => sq_nonneg _))
    have hrewrite : (lam * (∑ i : p, (z i) ^ 2)) * (∑ m : M, (u m) ^ 2) =
        (∑ i : p, (z i) ^ 2) * (lam * (∑ m : M, (u m) ^ 2)) := by ring
    rw [sq, hrewrite] at hstep
    exact le_of_mul_le_mul_left hstep hz_pos

/-- Khatri–Rao Hadamard-Gram fourth-moment `SwiGLU` pruning bound across all `‖x‖₂ ≤ R`. -/
theorem swiglu_khatriRao_hadamard_pruning_sq_bound {p n m : ℕ}
    (Wg Wu : Matrix (Fin p) (Fin n) ℝ) (Wd : Fin m → Fin p → ℝ)
    (lam_kr lam_d R : ℝ) (hlkr : 0 ≤ lam_kr) (hld : 0 ≤ lam_d) (_hR : 0 ≤ R)
    (hkr_gram : ∀ z : Fin p → ℝ,
      (∑ i : Fin p, ∑ j : Fin p,
        z i * ((Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) * z j) ≤
        lam_kr * (∑ i : Fin p, (z i) ^ 2))
    (hd_op : ∀ v : Fin p → ℝ,
      (∑ k : Fin m, (∑ i : Fin p, Wd k i * v i) ^ 2) ≤ lam_d * (∑ i : Fin p, (v i) ^ 2))
    (x : Fin n → ℝ) (hx : (∑ j : Fin n, (x j) ^ 2) ≤ R ^ 2) :
    (∑ k : Fin m, (∑ i : Fin p,
      Wd k i * (siluReal (∑ j : Fin n, Wg i j * x j) * (∑ j : Fin n, Wu i j * x j))) ^ 2) ≤
      lam_d * lam_kr * R ^ 4 := by
  let K : Matrix (Fin n × Fin n) (Fin p) ℝ := khatriRao Wg.transpose Wu.transpose
  have hK_gram : ∀ z : Fin p → ℝ,
      (∑ i : Fin p, ∑ j : Fin p, z i * (K.transpose * K) i j * z j) ≤
        lam_kr * (∑ i : Fin p, (z i) ^ 2) := by
    intro z
    have hEq : (∑ i : Fin p, ∑ j : Fin p, z i * (K.transpose * K) i j * z j) =
        ∑ i : Fin p, ∑ j : Fin p,
          z i * ((Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) * z j := by
      refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
      have hkr := khatriRao_gram_eq_hadamard Wg.transpose Wu.transpose i j
      simp only [Matrix.transpose_transpose] at hkr
      rw [hkr]
    rw [hEq]
    exact hkr_gram z
  let u_xx : Fin n × Fin n → ℝ := fun ab => x ab.1 * x ab.2
  have hdual := transpose_op_norm_sq_le_of_gram_le K lam_kr hlkr hK_gram u_xx
  have hK_dot : ∀ i : Fin p,
      (∑ ab : Fin n × Fin n, K ab i * u_xx ab) =
        (∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b) := by
    intro i
    dsimp [K, u_xx]
    rw [Fintype.sum_prod_type, Finset.sum_mul]
    refine Finset.sum_congr rfl fun a _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun b _ => by ring
  let v : Fin p → ℝ := fun i =>
    siluReal (∑ j : Fin n, Wg i j * x j) * (∑ j : Fin n, Wu i j * x j)
  have hv_le_K : (∑ i : Fin p, (v i) ^ 2) ≤
      ∑ i : Fin p, (∑ ab : Fin n × Fin n, K ab i * u_xx ab) ^ 2 := by
    refine Finset.sum_le_sum fun i _ => ?_
    rw [hK_dot i]
    dsimp [v]
    rw [mul_pow, mul_pow]
    exact mul_le_mul_of_nonneg_right (siluReal_sq_le_sq _) (sq_nonneg _)
  have huxx_norm : (∑ ab : Fin n × Fin n, (u_xx ab) ^ 2) ≤ R ^ 4 := by
    dsimp [u_xx]
    rw [Fintype.sum_prod_type, kron_self_norm_sq x]
    have hsq_nn : 0 ≤ ∑ a : Fin n, (x a) ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
    calc ((∑ a : Fin n, (x a) ^ 2)) ^ 2
        ≤ (R ^ 2) ^ 2 := pow_le_pow_left₀ hsq_nn hx 2
      _ = R ^ 4 := by ring
  calc (∑ k : Fin m, (∑ i : Fin p, Wd k i * v i) ^ 2)
      ≤ lam_d * (∑ i : Fin p, (v i) ^ 2) := hd_op v
    _ ≤ lam_d * (∑ i : Fin p, (∑ ab : Fin n × Fin n, K ab i * u_xx ab) ^ 2) :=
        mul_le_mul_of_nonneg_left hv_le_K hld
    _ ≤ lam_d * (lam_kr * (∑ ab : Fin n × Fin n, (u_xx ab) ^ 2)) :=
        mul_le_mul_of_nonneg_left hdual hld
    _ ≤ lam_d * (lam_kr * R ^ 4) :=
        mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left huxx_norm hlkr) hld
    _ = lam_d * lam_kr * R ^ 4 := by ring

/-- Vector `ℓ₂` form of the Khatri–Rao Hadamard-Gram ball bound. -/
theorem swiglu_khatriRao_hadamard_l2_ball_bound {p n m : ℕ}
    (Wg Wu : Matrix (Fin p) (Fin n) ℝ) (Wd : Fin m → Fin p → ℝ)
    (lam_kr lam_d R : ℝ) (hlkr : 0 ≤ lam_kr) (hld : 0 ≤ lam_d) (hR : 0 ≤ R)
    (hkr_gram : ∀ z : Fin p → ℝ,
      (∑ i : Fin p, ∑ j : Fin p,
        z i * ((Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) * z j) ≤
        lam_kr * (∑ i : Fin p, (z i) ^ 2))
    (hd_op : ∀ v : Fin p → ℝ,
      (∑ k : Fin m, (∑ i : Fin p, Wd k i * v i) ^ 2) ≤ lam_d * (∑ i : Fin p, (v i) ^ 2))
    (x : Fin n → ℝ) (hx : vecL2 x ≤ R) :
    vecL2 (fun k => ∑ i : Fin p,
      Wd k i * (siluReal (∑ j : Fin n, Wg i j * x j) * (∑ j : Fin n, Wu i j * x j))) ≤
      R ^ 2 * Real.sqrt (lam_d * lam_kr) := by
  have hx_sq : (∑ j : Fin n, (x j) ^ 2) ≤ R ^ 2 := by
    rw [← vecL2_sq x]
    exact pow_le_pow_left₀ (vecL2_nonneg x) hx 2
  have hsq := swiglu_khatriRao_hadamard_pruning_sq_bound Wg Wu Wd lam_kr lam_d R
    hlkr hld hR hkr_gram hd_op x hx_sq
  have hrt := Real.sqrt_le_sqrt hsq
  have hrhs_eq : Real.sqrt (lam_d * lam_kr * R ^ 4) = R ^ 2 * Real.sqrt (lam_d * lam_kr) := by
    have hrew : lam_d * lam_kr * R ^ 4 = (R ^ 2) ^ 2 * (lam_d * lam_kr) := by ring
    rw [hrew, Real.sqrt_mul (sq_nonneg (R ^ 2)), Real.sqrt_sq (sq_nonneg R)]
  rwa [hrhs_eq] at hrt

/-- `ℓ₂ ≤ ℓ₁` squared norm inequality: `∑_i v_i² ≤ (∑_i |v_i|)²`. -/
theorem sum_sq_le_sq_sum_abs {p : ℕ} (v : Fin p → ℝ) :
    (∑ i : Fin p, (v i) ^ 2) ≤ (∑ i : Fin p, |v i|) ^ 2 := by
  induction p with
  | zero => simp
  | succ p ih =>
    rw [Fin.sum_univ_castSucc, Fin.sum_univ_castSucc]
    have hprev := ih (fun i => v i.castSucc)
    have hsum_nn : 0 ≤ ∑ i : Fin p, |v i.castSucc| := Finset.sum_nonneg fun _ _ => abs_nonneg _
    have habs_nn : 0 ≤ |v (Fin.last p)| := abs_nonneg _
    have hsq_last : (v (Fin.last p)) ^ 2 = |v (Fin.last p)| ^ 2 := (sq_abs _).symm
    have hexpand : ((∑ i : Fin p, |v i.castSucc|) + |v (Fin.last p)|) ^ 2 =
        (∑ i : Fin p, |v i.castSucc|) ^ 2 +
          2 * (∑ i : Fin p, |v i.castSucc|) * |v (Fin.last p)| +
          |v (Fin.last p)| ^ 2 := by ring
    rw [hexpand, hsq_last]
    nlinarith

/-- Closed-form three-spectral-norm `SwiGLU` pruning bound across all `‖x‖₂ ≤ R`. -/
theorem swiglu_three_spectral_pruning_sq_bound {p n m : ℕ}
    (wg wu : Fin p → Fin n → ℝ) (Wd : Fin m → Fin p → ℝ)
    (lam_g lam_u lam_d R : ℝ)
    (hlg : 0 ≤ lam_g) (hlu : 0 ≤ lam_u) (hld : 0 ≤ lam_d) (_hR : 0 ≤ R)
    (hg_op : ∀ x : Fin n → ℝ, (∑ i : Fin p, (vecDot (wg i) x) ^ 2) ≤ lam_g * (∑ j : Fin n, (x j) ^ 2))
    (hu_op : ∀ x : Fin n → ℝ, (∑ i : Fin p, (vecDot (wu i) x) ^ 2) ≤ lam_u * (∑ j : Fin n, (x j) ^ 2))
    (hd_op : ∀ v : Fin p → ℝ, (∑ k : Fin m, (∑ i : Fin p, Wd k i * v i) ^ 2) ≤ lam_d * (∑ i : Fin p, (v i) ^ 2))
    (x : Fin n → ℝ) (hx : (∑ j : Fin n, (x j) ^ 2) ≤ R ^ 2) :
    (∑ k : Fin m, (∑ i : Fin p, Wd k i * (siluReal (vecDot (wg i) x) * vecDot (wu i) x)) ^ 2) ≤
      lam_d * lam_g * lam_u * R ^ 4 := by
  let v : Fin p → ℝ := fun i => siluReal (vecDot (wg i) x) * vecDot (wu i) x
  have hv_l1 : (∑ i : Fin p, |v i|) ≤
      ∑ i : Fin p, |vecDot (wg i) x| * |vecDot (wu i) x| := by
    refine Finset.sum_le_sum fun i _ => ?_
    dsimp [v]
    rw [abs_mul]
    exact mul_le_mul_of_nonneg_right (siluReal_abs_le_abs _) (abs_nonneg _)
  have hv_l1_nn : 0 ≤ ∑ i : Fin p, |v i| := Finset.sum_nonneg fun _ _ => abs_nonneg _
  have hv_sq : (∑ i : Fin p, (v i) ^ 2) ≤ lam_g * lam_u * R ^ 4 := by
    have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
      (fun i : Fin p => |vecDot (wg i) x|) (fun i : Fin p => |vecDot (wu i) x|)
    simp only [sq_abs] at hcs
    have hg_r : (∑ i : Fin p, (vecDot (wg i) x) ^ 2) ≤ lam_g * R ^ 2 :=
      (hg_op x).trans (mul_le_mul_of_nonneg_left hx hlg)
    have hu_r : (∑ i : Fin p, (vecDot (wu i) x) ^ 2) ≤ lam_u * R ^ 2 :=
      (hu_op x).trans (mul_le_mul_of_nonneg_left hx hlu)
    calc (∑ i : Fin p, (v i) ^ 2)
        ≤ (∑ i : Fin p, |v i|) ^ 2 := sum_sq_le_sq_sum_abs v
      _ ≤ (∑ i : Fin p, |vecDot (wg i) x| * |vecDot (wu i) x|) ^ 2 :=
          pow_le_pow_left₀ hv_l1_nn hv_l1 2
      _ ≤ (∑ i : Fin p, (vecDot (wg i) x) ^ 2) * (∑ i : Fin p, (vecDot (wu i) x) ^ 2) := hcs
      _ ≤ (lam_g * R ^ 2) * (lam_u * R ^ 2) :=
          mul_le_mul hg_r hu_r (Finset.sum_nonneg fun _ _ => sq_nonneg _)
            (mul_nonneg hlg (sq_nonneg R))
      _ = lam_g * lam_u * R ^ 4 := by ring
  calc (∑ k : Fin m, (∑ i : Fin p, Wd k i * v i) ^ 2)
      ≤ lam_d * (∑ i : Fin p, (v i) ^ 2) := hd_op v
    _ ≤ lam_d * (lam_g * lam_u * R ^ 4) := mul_le_mul_of_nonneg_left hv_sq hld
    _ = lam_d * lam_g * lam_u * R ^ 4 := by ring

end KhatriRaoSpectralPruning

/-! ## Section 3: Coupled `Wd`-Hadamard-Gram Even/Odd Bound & Differential Jacobian Lipschitz Law -/

section CoupledHadamardGramAndJacobian

/-- Odd-plus-even residual `siluReal z - z / 2 = (z / 2) tanh(z / 2)`. -/
noncomputable def siluOddHalf (z : ℝ) : ℝ :=
  siluReal z - z / 2

theorem siluReal_eq_half_add_oddHalf (z : ℝ) :
    siluReal z = (1 / 2 : ℝ) * z + siluOddHalf z := by
  unfold siluOddHalf
  ring

/-- Global calculus-free half-slope bound: `|siluReal z - z / 2| ≤ |z| / 2` and
`(siluReal z - z / 2)² ≤ z² / 4` for all `z ∈ ℝ`. -/
theorem siluOddHalf_bounds (z : ℝ) :
    |siluReal z - z / 2| ≤ |z| / 2 ∧ (siluReal z - z / 2) ^ 2 ≤ z ^ 2 / 4 := by
  have hexp_pos : 0 < Real.exp (-z) := Real.exp_pos (-z)
  have hden_pos : 0 < 1 + Real.exp (-z) := by linarith
  have h2den_pos : 0 < 2 * (1 + Real.exp (-z)) := by linarith
  have hfrac : siluReal z - z / 2 =
      z * ((1 - Real.exp (-z)) / (2 * (1 + Real.exp (-z)))) := by
    unfold siluReal
    field_simp [hden_pos.ne']
    ring
  have hratio_abs : |(1 - Real.exp (-z)) / (2 * (1 + Real.exp (-z)))| ≤ 1 / 2 := by
    rw [abs_div, abs_of_pos h2den_pos, div_le_div_iff₀ h2den_pos (by norm_num)]
    have habs_num : |1 - Real.exp (-z)| ≤ 1 + Real.exp (-z) :=
      abs_le.mpr ⟨by linarith, by linarith⟩
    linarith
  have habs_bound : |siluReal z - z / 2| ≤ |z| / 2 := by
    rw [hfrac, abs_mul]
    calc |z| * |(1 - Real.exp (-z)) / (2 * (1 + Real.exp (-z)))|
        ≤ |z| * (1 / 2) := mul_le_mul_of_nonneg_left hratio_abs (abs_nonneg z)
      _ = |z| / 2 := by ring
  refine ⟨habs_bound, ?_⟩
  have hsq := pow_le_pow_left₀ (abs_nonneg _) habs_bound 2
  rw [sq_abs, div_pow, sq_abs] at hsq
  linarith

/-- Coupled `Wd`-Hadamard-Gram quadratic bound on the even `SwiGLU` half: folds `Wd` cancellation
directly inside the `m × m` PSD matrix `Wd * ((Wg Wgᵀ) ∘ (Wu Wuᵀ)) * Wdᵀ`. -/
theorem swiglu_even_half_coupled_gram_sq_bound {p n m : ℕ}
    (Wg Wu : Matrix (Fin p) (Fin n) ℝ) (Wd : Matrix (Fin m) (Fin p) ℝ)
    (lam_c R : ℝ) (hlc : 0 ≤ lam_c)
    (hc_gram : ∀ y : Fin m → ℝ,
      (∑ k1 : Fin m, ∑ k2 : Fin m,
        y k1 * (Wd * Matrix.of (fun i j => (Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) *
          Wd.transpose) k1 k2 * y k2) ≤ lam_c * (∑ k : Fin m, (y k) ^ 2))
    (x : Fin n → ℝ) (hx : (∑ j : Fin n, (x j) ^ 2) ≤ R ^ 2) :
    (∑ k : Fin m, (∑ i : Fin p,
      Wd k i * ((1 / 2 : ℝ) * ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)))) ^ 2) ≤
      (1 / 4 : ℝ) * lam_c * R ^ 4 := by
  let K : Matrix (Fin n × Fin n) (Fin p) ℝ := khatriRao Wg.transpose Wu.transpose
  let M : Matrix (Fin n × Fin n) (Fin m) ℝ := K * Wd.transpose
  have hKtK : K.transpose * K =
      Matrix.of (fun i j => (Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) := by
    ext i j
    have hkr := khatriRao_gram_eq_hadamard Wg.transpose Wu.transpose i j
    simp only [Matrix.transpose_transpose, Matrix.of_apply] at hkr ⊢
    exact hkr
  have hMtM : M.transpose * M =
      Wd * Matrix.of (fun i j => (Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) * Wd.transpose := by
    dsimp [M]
    rw [Matrix.transpose_mul, Matrix.transpose_transpose, ← Matrix.mul_assoc, Matrix.mul_assoc Wd, hKtK]
  have hM_gram : ∀ y : Fin m → ℝ,
      (∑ k1 : Fin m, ∑ k2 : Fin m, y k1 * (M.transpose * M) k1 k2 * y k2) ≤
        lam_c * (∑ k : Fin m, (y k) ^ 2) := by
    intro y
    rw [hMtM]
    exact hc_gram y
  let u_xx : Fin n × Fin n → ℝ := fun ab => x ab.1 * x ab.2
  have hdual := transpose_op_norm_sq_le_of_gram_le M lam_c hlc hM_gram u_xx
  have hM_dot : ∀ k : Fin m,
      (∑ ab : Fin n × Fin n, M ab k * u_xx ab) =
        ∑ i : Fin p, Wd k i * ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)) := by
    intro k
    have hK_dot : ∀ i : Fin p,
        (∑ ab : Fin n × Fin n, K ab i * u_xx ab) =
          (∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b) := by
      intro i
      dsimp [K, u_xx]
      rw [Fintype.sum_prod_type, Finset.sum_mul]
      refine Finset.sum_congr rfl fun a _ => ?_
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun b _ => by ring
    calc (∑ ab : Fin n × Fin n, M ab k * u_xx ab)
        = ∑ ab : Fin n × Fin n, (∑ i : Fin p, K ab i * Wd k i) * u_xx ab := by
            refine Finset.sum_congr rfl fun ab _ => ?_
            simp [M, Matrix.mul_apply]
      _ = ∑ ab : Fin n × Fin n, ∑ i : Fin p, Wd k i * (K ab i * u_xx ab) := by
            refine Finset.sum_congr rfl fun ab _ => ?_
            rw [Finset.sum_mul]
            refine Finset.sum_congr rfl fun i _ => by ring
      _ = ∑ i : Fin p, ∑ ab : Fin n × Fin n, Wd k i * (K ab i * u_xx ab) := Finset.sum_comm
      _ = ∑ i : Fin p, Wd k i * ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)) := by
            refine Finset.sum_congr rfl fun i _ => ?_
            rw [← Finset.mul_sum, hK_dot i]
  have huxx_norm : (∑ ab : Fin n × Fin n, (u_xx ab) ^ 2) ≤ R ^ 4 := by
    dsimp [u_xx]
    rw [Fintype.sum_prod_type, kron_self_norm_sq x]
    calc ((∑ a : Fin n, (x a) ^ 2)) ^ 2
        ≤ (R ^ 2) ^ 2 := pow_le_pow_left₀ (Finset.sum_nonneg fun _ _ => sq_nonneg _) hx 2
      _ = R ^ 4 := by ring
  have hlhs_eq :
      (∑ k : Fin m, (∑ i : Fin p,
        Wd k i * ((1 / 2 : ℝ) * ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)))) ^ 2) =
      (1 / 4 : ℝ) * (∑ k : Fin m, (∑ ab : Fin n × Fin n, M ab k * u_xx ab) ^ 2) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [hM_dot k]
    have hpull : (∑ i : Fin p, Wd k i * ((1 / 2 : ℝ) * ((∑ a, Wg i a * x a) * (∑ b, Wu i b * x b)))) =
        (1 / 2 : ℝ) * (∑ i : Fin p, Wd k i * ((∑ a, Wg i a * x a) * (∑ b, Wu i b * x b))) := by
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun i _ => by ring
    rw [hpull]
    ring
  rw [hlhs_eq]
  calc (1 / 4 : ℝ) * (∑ k : Fin m, (∑ ab : Fin n × Fin n, M ab k * u_xx ab) ^ 2)
      ≤ (1 / 4 : ℝ) * (lam_c * (∑ ab : Fin n × Fin n, (u_xx ab) ^ 2)) :=
        mul_le_mul_of_nonneg_left hdual (by norm_num)
    _ ≤ (1 / 4 : ℝ) * (lam_c * R ^ 4) :=
        mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left huxx_norm hlc) (by norm_num)
    _ = (1 / 4 : ℝ) * lam_c * R ^ 4 := by ring

/-- Combined coupled even + odd `SwiGLU` ball bound:
`‖F(x)‖₂ ≤ (1 / 2) R² (√lam_c + √(lam_d * lam_kr))` across all `‖x‖₂ ≤ R`. -/
theorem swiglu_coupled_even_odd_l2_ball_bound {p n m : ℕ}
    (Wg Wu : Matrix (Fin p) (Fin n) ℝ) (Wd : Matrix (Fin m) (Fin p) ℝ)
    (lam_c lam_kr lam_d R : ℝ)
    (hlc : 0 ≤ lam_c) (hlkr : 0 ≤ lam_kr) (hld : 0 ≤ lam_d) (hR : 0 ≤ R)
    (hc_gram : ∀ y : Fin m → ℝ,
      (∑ k1 : Fin m, ∑ k2 : Fin m,
        y k1 * (Wd * Matrix.of (fun i j => (Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) *
          Wd.transpose) k1 k2 * y k2) ≤ lam_c * (∑ k : Fin m, (y k) ^ 2))
    (hkr_gram : ∀ z : Fin p → ℝ,
      (∑ i : Fin p, ∑ j : Fin p,
        z i * ((Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) * z j) ≤
        lam_kr * (∑ i : Fin p, (z i) ^ 2))
    (hd_op : ∀ v : Fin p → ℝ,
      (∑ k : Fin m, (∑ i : Fin p, Wd k i * v i) ^ 2) ≤ lam_d * (∑ i : Fin p, (v i) ^ 2))
    (x : Fin n → ℝ) (hx : vecL2 x ≤ R) :
    vecL2 (fun k => ∑ i : Fin p,
      Wd k i * (siluReal (∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b))) ≤
      (1 / 2 : ℝ) * R ^ 2 * (Real.sqrt lam_c + Real.sqrt (lam_d * lam_kr)) := by
  have hx_sq : (∑ j : Fin n, (x j) ^ 2) ≤ R ^ 2 := by
    rw [← vecL2_sq x]
    exact pow_le_pow_left₀ (vecL2_nonneg x) hx 2
  let f_even : Fin m → ℝ := fun k => ∑ i : Fin p,
    Wd k i * ((1 / 2 : ℝ) * ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)))
  let f_odd : Fin m → ℝ := fun k => ∑ i : Fin p,
    Wd k i * (siluOddHalf (∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b))
  have hsplit : (fun k => ∑ i : Fin p,
      Wd k i * (siluReal (∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b))) =
      fun k => f_even k + f_odd k := by
    ext k
    dsimp [f_even, f_odd]
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [siluReal_eq_half_add_oddHalf]
    ring
  rw [hsplit]
  have heven_sq := swiglu_even_half_coupled_gram_sq_bound Wg Wu Wd lam_c R hlc hc_gram x hx_sq
  have heven_l2 : vecL2 f_even ≤ (1 / 2 : ℝ) * R ^ 2 * Real.sqrt lam_c := by
    have hrt := Real.sqrt_le_sqrt heven_sq
    have hrhs : Real.sqrt ((1 / 4 : ℝ) * lam_c * R ^ 4) =
        (1 / 2 : ℝ) * R ^ 2 * Real.sqrt lam_c := by
      have hrew : (1 / 4 : ℝ) * lam_c * R ^ 4 = ((1 / 2 : ℝ) * R ^ 2) ^ 2 * lam_c := by ring
      rw [hrew, Real.sqrt_mul (sq_nonneg _),
        Real.sqrt_sq (mul_nonneg (by norm_num) (sq_nonneg R))]
    rwa [hrhs] at hrt
  let K : Matrix (Fin n × Fin n) (Fin p) ℝ := khatriRao Wg.transpose Wu.transpose
  have hK_gram : ∀ z : Fin p → ℝ,
      (∑ i : Fin p, ∑ j : Fin p, z i * (K.transpose * K) i j * z j) ≤
        lam_kr * (∑ i : Fin p, (z i) ^ 2) := by
    intro z
    have hEq : (∑ i : Fin p, ∑ j : Fin p, z i * (K.transpose * K) i j * z j) =
        ∑ i : Fin p, ∑ j : Fin p,
          z i * ((Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) * z j := by
      refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
      have hkr := khatriRao_gram_eq_hadamard Wg.transpose Wu.transpose i j
      simp only [Matrix.transpose_transpose] at hkr
      rw [hkr]
    rw [hEq]
    exact hkr_gram z
  let u_xx : Fin n × Fin n → ℝ := fun ab => x ab.1 * x ab.2
  have hdual := transpose_op_norm_sq_le_of_gram_le K lam_kr hlkr hK_gram u_xx
  have hodd_sq : (∑ k : Fin m, (f_odd k) ^ 2) ≤ (1 / 4 : ℝ) * (lam_d * lam_kr) * R ^ 4 := by
    let v_odd : Fin p → ℝ := fun i =>
      siluOddHalf (∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)
    have hv_le : (∑ i : Fin p, (v_odd i) ^ 2) ≤
        (1 / 4 : ℝ) * ∑ i : Fin p, (∑ ab : Fin n × Fin n, K ab i * u_xx ab) ^ 2 := by
      rw [Finset.mul_sum]
      refine Finset.sum_le_sum fun i _ => ?_
      have hKd : (∑ ab : Fin n × Fin n, K ab i * u_xx ab) =
          (∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b) := by
        dsimp [K, u_xx]
        rw [Fintype.sum_prod_type, Finset.sum_mul]
        refine Finset.sum_congr rfl fun a _ => ?_
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun b _ => by ring
      rw [hKd]
      dsimp [v_odd]
      have hb := (siluOddHalf_bounds (∑ a : Fin n, Wg i a * x a)).2
      unfold siluOddHalf at *
      calc ((siluReal (∑ a, Wg i a * x a) - (∑ a, Wg i a * x a) / 2) * (∑ b, Wu i b * x b)) ^ 2
          = (siluReal (∑ a, Wg i a * x a) - (∑ a, Wg i a * x a) / 2) ^ 2 * (∑ b, Wu i b * x b) ^ 2 :=
            mul_pow _ _ 2
        _ ≤ ((∑ a, Wg i a * x a) ^ 2 / 4) * (∑ b, Wu i b * x b) ^ 2 :=
            mul_le_mul_of_nonneg_right hb (sq_nonneg _)
        _ = (1 / 4 : ℝ) * ((∑ a, Wg i a * x a) * (∑ b, Wu i b * x b)) ^ 2 := by ring
    have huxx_norm : (∑ ab : Fin n × Fin n, (u_xx ab) ^ 2) ≤ R ^ 4 := by
      dsimp [u_xx]
      rw [Fintype.sum_prod_type, kron_self_norm_sq x]
      calc ((∑ a : Fin n, (x a) ^ 2)) ^ 2
          ≤ (R ^ 2) ^ 2 := pow_le_pow_left₀ (Finset.sum_nonneg fun _ _ => sq_nonneg _) hx_sq 2
        _ = R ^ 4 := by ring
    calc (∑ k : Fin m, (f_odd k) ^ 2)
        ≤ lam_d * (∑ i : Fin p, (v_odd i) ^ 2) := hd_op v_odd
      _ ≤ lam_d * ((1 / 4 : ℝ) * ∑ i : Fin p, (∑ ab : Fin n × Fin n, K ab i * u_xx ab) ^ 2) :=
          mul_le_mul_of_nonneg_left hv_le hld
      _ ≤ lam_d * ((1 / 4 : ℝ) * (lam_kr * (∑ ab : Fin n × Fin n, (u_xx ab) ^ 2))) :=
          mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hdual (by norm_num)) hld
      _ ≤ lam_d * ((1 / 4 : ℝ) * (lam_kr * R ^ 4)) :=
          mul_le_mul_of_nonneg_left
            (mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left huxx_norm hlkr) (by norm_num)) hld
      _ = (1 / 4 : ℝ) * (lam_d * lam_kr) * R ^ 4 := by ring
  have hodd_l2 : vecL2 f_odd ≤ (1 / 2 : ℝ) * R ^ 2 * Real.sqrt (lam_d * lam_kr) := by
    have hrt := Real.sqrt_le_sqrt hodd_sq
    have hrhs : Real.sqrt ((1 / 4 : ℝ) * (lam_d * lam_kr) * R ^ 4) =
        (1 / 2 : ℝ) * R ^ 2 * Real.sqrt (lam_d * lam_kr) := by
      have hrew : (1 / 4 : ℝ) * (lam_d * lam_kr) * R ^ 4 =
          ((1 / 2 : ℝ) * R ^ 2) ^ 2 * (lam_d * lam_kr) := by ring
      rw [hrew, Real.sqrt_mul (sq_nonneg _),
        Real.sqrt_sq (mul_nonneg (by norm_num) (sq_nonneg R))]
    rwa [hrhs] at hrt
  have htri := vecL2_add_le f_even f_odd
  have _ := hR
  linarith

private lemma kron_pair_norm_sq {n : ℕ} (u v : Fin n → ℝ) :
    (∑ ab : Fin n × Fin n, (u ab.1 * v ab.2) ^ 2) =
      (∑ a : Fin n, (u a) ^ 2) * (∑ b : Fin n, (v b) ^ 2) := by
  rw [Fintype.sum_prod_type]
  calc (∑ a : Fin n, ∑ b : Fin n, (u a * v b) ^ 2)
      = ∑ a : Fin n, ∑ b : Fin n, (u a) ^ 2 * (v b) ^ 2 := by
          refine Finset.sum_congr rfl fun a _ =>
            Finset.sum_congr rfl fun b _ => mul_pow (u a) (v b) 2
    _ = ∑ a : Fin n, (u a) ^ 2 * (∑ b : Fin n, (v b) ^ 2) := by
          refine Finset.sum_congr rfl fun a _ => (Finset.mul_sum _ _ _).symm
    _ = (∑ a : Fin n, (u a) ^ 2) * (∑ b : Fin n, (v b) ^ 2) := (Finset.sum_mul _ _ _).symm

/-- Khatri–Rao differential Jacobian Lipschitz bound: across all `‖x‖₂ ≤ R, ‖x'‖₂ ≤ R`,
`‖F(x') - F(x)‖₂ ≤ 3 R √(lam_d * lam_kr) ‖x' - x‖₂`. -/
theorem swiglu_khatriRao_jacobian_lipschitz_bound {p n m : ℕ}
    (Wg Wu : Matrix (Fin p) (Fin n) ℝ) (Wd : Fin m → Fin p → ℝ)
    (lam_kr lam_d R : ℝ) (hlkr : 0 ≤ lam_kr) (hld : 0 ≤ lam_d) (hR : 0 ≤ R)
    (hkr_gram : ∀ z : Fin p → ℝ,
      (∑ i : Fin p, ∑ j : Fin p,
        z i * ((Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) * z j) ≤
        lam_kr * (∑ i : Fin p, (z i) ^ 2))
    (hd_op : ∀ v : Fin p → ℝ,
      (∑ k : Fin m, (∑ i : Fin p, Wd k i * v i) ^ 2) ≤ lam_d * (∑ i : Fin p, (v i) ^ 2))
    (x x' : Fin n → ℝ) (hx : vecL2 x ≤ R) (hx' : vecL2 x' ≤ R) :
    vecL2 (fun k =>
      (∑ i : Fin p, Wd k i * (siluReal (∑ a : Fin n, Wg i a * x' a) * (∑ b : Fin n, Wu i b * x' b))) -
      (∑ i : Fin p, Wd k i * (siluReal (∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)))) ≤
      3 * R * Real.sqrt (lam_d * lam_kr) * vecL2 (fun j => x' j - x j) := by
  let δ : Fin n → ℝ := fun j => x' j - x j
  have hx_sq : (∑ j : Fin n, (x j) ^ 2) ≤ R ^ 2 := by
    rw [← vecL2_sq x]
    exact pow_le_pow_left₀ (vecL2_nonneg x) hx 2
  have hx'_sq : (∑ j : Fin n, (x' j) ^ 2) ≤ R ^ 2 := by
    rw [← vecL2_sq x']
    exact pow_le_pow_left₀ (vecL2_nonneg x') hx' 2
  have hδ_sq : (∑ j : Fin n, (δ j) ^ 2) = (vecL2 δ) ^ 2 := (vecL2_sq δ).symm
  let K : Matrix (Fin n × Fin n) (Fin p) ℝ := khatriRao Wg.transpose Wu.transpose
  have hK_gram : ∀ z : Fin p → ℝ,
      (∑ i : Fin p, ∑ j : Fin p, z i * (K.transpose * K) i j * z j) ≤
        lam_kr * (∑ i : Fin p, (z i) ^ 2) := by
    intro z
    have hEq : (∑ i : Fin p, ∑ j : Fin p, z i * (K.transpose * K) i j * z j) =
        ∑ i : Fin p, ∑ j : Fin p,
          z i * ((Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) * z j := by
      refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
      have hkr := khatriRao_gram_eq_hadamard Wg.transpose Wu.transpose i j
      simp only [Matrix.transpose_transpose] at hkr
      rw [hkr]
    rw [hEq]
    exact hkr_gram z
  have hK_dot_pair : ∀ (u v : Fin n → ℝ) (i : Fin p),
      (∑ ab : Fin n × Fin n, K ab i * (u ab.1 * v ab.2)) =
        (∑ a : Fin n, Wg i a * u a) * (∑ b : Fin n, Wu i b * v b) := by
    intro u v i
    dsimp [K]
    rw [Fintype.sum_prod_type, Finset.sum_mul]
    refine Finset.sum_congr rfl fun a _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun b _ => by ring
  let f1 : Fin m → ℝ := fun k => ∑ i : Fin p,
    Wd k i * (siluReal (∑ a : Fin n, Wg i a * x' a) * (∑ b : Fin n, Wu i b * δ b))
  let f2 : Fin m → ℝ := fun k => ∑ i : Fin p,
    Wd k i * ((siluReal (∑ a : Fin n, Wg i a * x' a) - siluReal (∑ a : Fin n, Wg i a * x a)) *
      (∑ b : Fin n, Wu i b * x b))
  have hsplit : (fun k =>
      (∑ i : Fin p, Wd k i * (siluReal (∑ a : Fin n, Wg i a * x' a) * (∑ b : Fin n, Wu i b * x' b))) -
      (∑ i : Fin p, Wd k i * (siluReal (∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)))) =
      fun k => f1 k + f2 k := by
    ext k
    dsimp [f1, f2]
    rw [← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    have hwu_diff : (∑ b : Fin n, Wu i b * x' b) - (∑ b : Fin n, Wu i b * x b) =
        ∑ b : Fin n, Wu i b * δ b := by
      dsimp [δ]
      rw [← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl fun b _ => by ring
    rw [← hwu_diff]
    ring
  rw [hsplit]
  let u1 : Fin n × Fin n → ℝ := fun ab => x' ab.1 * δ ab.2
  have hdual1 := transpose_op_norm_sq_le_of_gram_le K lam_kr hlkr hK_gram u1
  have hu1_sq : (∑ ab : Fin n × Fin n, (u1 ab) ^ 2) ≤ R ^ 2 * (vecL2 δ) ^ 2 := by
    dsimp [u1]
    rw [kron_pair_norm_sq x' δ, hδ_sq]
    exact mul_le_mul_of_nonneg_right hx'_sq (sq_nonneg _)
  have hf1_sq : (∑ k : Fin m, (f1 k) ^ 2) ≤ (R * vecL2 δ) ^ 2 * (lam_d * lam_kr) := by
    let v1 : Fin p → ℝ := fun i =>
      siluReal (∑ a : Fin n, Wg i a * x' a) * (∑ b : Fin n, Wu i b * δ b)
    have hv1 : (∑ i : Fin p, (v1 i) ^ 2) ≤ ∑ i : Fin p, (∑ ab : Fin n × Fin n, K ab i * u1 ab) ^ 2 := by
      refine Finset.sum_le_sum fun i _ => ?_
      rw [hK_dot_pair x' δ i]
      dsimp [v1]
      rw [mul_pow, mul_pow]
      exact mul_le_mul_of_nonneg_right (siluReal_sq_le_sq _) (sq_nonneg _)
    calc (∑ k : Fin m, (f1 k) ^ 2)
        ≤ lam_d * (∑ i : Fin p, (v1 i) ^ 2) := hd_op v1
      _ ≤ lam_d * (∑ i : Fin p, (∑ ab : Fin n × Fin n, K ab i * u1 ab) ^ 2) :=
          mul_le_mul_of_nonneg_left hv1 hld
      _ ≤ lam_d * (lam_kr * (∑ ab : Fin n × Fin n, (u1 ab) ^ 2)) :=
          mul_le_mul_of_nonneg_left hdual1 hld
      _ ≤ lam_d * (lam_kr * (R ^ 2 * (vecL2 δ) ^ 2)) :=
          mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hu1_sq hlkr) hld
      _ = (R * vecL2 δ) ^ 2 * (lam_d * lam_kr) := by ring
  have hf1_l2 : vecL2 f1 ≤ R * Real.sqrt (lam_d * lam_kr) * vecL2 δ := by
    have hrt := Real.sqrt_le_sqrt hf1_sq
    have hrhs : Real.sqrt ((R * vecL2 δ) ^ 2 * (lam_d * lam_kr)) =
        R * Real.sqrt (lam_d * lam_kr) * vecL2 δ := by
      rw [Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq (mul_nonneg hR (vecL2_nonneg δ))]
      ring
    rwa [hrhs] at hrt
  let u2 : Fin n × Fin n → ℝ := fun ab => δ ab.1 * x ab.2
  have hdual2 := transpose_op_norm_sq_le_of_gram_le K lam_kr hlkr hK_gram u2
  have hu2_sq : (∑ ab : Fin n × Fin n, (u2 ab) ^ 2) ≤ (vecL2 δ) ^ 2 * R ^ 2 := by
    dsimp [u2]
    rw [kron_pair_norm_sq δ x, hδ_sq]
    exact mul_le_mul_of_nonneg_left hx_sq (sq_nonneg _)
  have hf2_sq : (∑ k : Fin m, (f2 k) ^ 2) ≤ (2 * R * vecL2 δ) ^ 2 * (lam_d * lam_kr) := by
    let v2 : Fin p → ℝ := fun i =>
      (siluReal (∑ a : Fin n, Wg i a * x' a) - siluReal (∑ a : Fin n, Wg i a * x a)) *
        (∑ b : Fin n, Wu i b * x b)
    have hv2 : (∑ i : Fin p, (v2 i) ^ 2) ≤
        4 * ∑ i : Fin p, (∑ ab : Fin n × Fin n, K ab i * u2 ab) ^ 2 := by
      rw [Finset.mul_sum]
      refine Finset.sum_le_sum fun i _ => ?_
      rw [hK_dot_pair δ x i]
      dsimp [v2]
      have hwg_diff : (∑ a : Fin n, Wg i a * x' a) - (∑ a : Fin n, Wg i a * x a) =
          ∑ a : Fin n, Wg i a * δ a := by
        dsimp [δ]
        rw [← Finset.sum_sub_distrib]
        refine Finset.sum_congr rfl fun a _ => by ring
      have hlip := siluReal_global_two_lipschitz
        (∑ a : Fin n, Wg i a * x' a) (∑ a : Fin n, Wg i a * x a)
      rw [hwg_diff] at hlip
      have hlip_sq := pow_le_pow_left₀ (abs_nonneg _) hlip 2
      rw [sq_abs, mul_pow, sq_abs] at hlip_sq
      calc ((siluReal (∑ a, Wg i a * x' a) - siluReal (∑ a, Wg i a * x a)) * (∑ b, Wu i b * x b)) ^ 2
          = (siluReal (∑ a, Wg i a * x' a) - siluReal (∑ a, Wg i a * x a)) ^ 2 * (∑ b, Wu i b * x b) ^ 2 :=
            mul_pow _ _ 2
        _ ≤ (2 ^ 2 * (∑ a, Wg i a * δ a) ^ 2) * (∑ b, Wu i b * x b) ^ 2 :=
            mul_le_mul_of_nonneg_right hlip_sq (sq_nonneg _)
        _ = 4 * ((∑ a, Wg i a * δ a) * (∑ b, Wu i b * x b)) ^ 2 := by ring
    calc (∑ k : Fin m, (f2 k) ^ 2)
        ≤ lam_d * (∑ i : Fin p, (v2 i) ^ 2) := hd_op v2
      _ ≤ lam_d * (4 * ∑ i : Fin p, (∑ ab : Fin n × Fin n, K ab i * u2 ab) ^ 2) :=
          mul_le_mul_of_nonneg_left hv2 hld
      _ ≤ lam_d * (4 * (lam_kr * (∑ ab : Fin n × Fin n, (u2 ab) ^ 2))) :=
          mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hdual2 (by norm_num)) hld
      _ ≤ lam_d * (4 * (lam_kr * ((vecL2 δ) ^ 2 * R ^ 2))) :=
          mul_le_mul_of_nonneg_left
            (mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hu2_sq hlkr) (by norm_num)) hld
      _ = (2 * R * vecL2 δ) ^ 2 * (lam_d * lam_kr) := by ring
  have hf2_l2 : vecL2 f2 ≤ 2 * R * Real.sqrt (lam_d * lam_kr) * vecL2 δ := by
    have hrt := Real.sqrt_le_sqrt hf2_sq
    have hrhs : Real.sqrt ((2 * R * vecL2 δ) ^ 2 * (lam_d * lam_kr)) =
        2 * R * Real.sqrt (lam_d * lam_kr) * vecL2 δ := by
      rw [Real.sqrt_mul (sq_nonneg _),
        Real.sqrt_sq (mul_nonneg (mul_nonneg (by norm_num) hR) (vecL2_nonneg δ))]
      ring
    rwa [hrhs] at hrt
  have htri := vecL2_add_le f1 f2
  linarith

end CoupledHadamardGramAndJacobian

/-! ## Section 4: Sharp Global Quartic `SiLU` Remainder & 3-Way Coupled Hadamard-Gram Cubic Bound -/

section SharpQuarticAndThreeWayGram

/-- Quartic `SiLU` remainder `silu(z) - z / 2 - z² / 4 = (z / 2) tanh(z / 2) - z² / 4`. -/
noncomputable def siluQuarticRem (z : ℝ) : ℝ :=
  siluReal z - z / 2 - z ^ 2 / 4

theorem siluReal_eq_half_add_quarter_sq_add_rem (z : ℝ) :
    siluReal z = (1 / 2 : ℝ) * z + (1 / 4 : ℝ) * z ^ 2 + siluQuarticRem z := by
  unfold siluQuarticRem
  ring

/-- `siluQuarticRem` is identically even on `ℝ`. -/
theorem siluQuarticRem_even (z : ℝ) :
    siluQuarticRem (-z) = siluQuarticRem z := by
  unfold siluQuarticRem siluReal
  have h1 : 0 < 1 + Real.exp (-z) := by linarith [Real.exp_pos (-z)]
  have h2 : 0 < 1 + Real.exp z := by linarith [Real.exp_pos z]
  have hexp_mul : Real.exp z * Real.exp (-z) = 1 := by
    rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
  simp only [neg_neg, even_two.neg_pow]
  field_simp [h1.ne', h2.ne']
  linear_combination 8 * z * hexp_mul

private theorem sinh_two_le_mul_cosh_two (t : ℝ) (ht : 0 ≤ t) :
    Real.exp t - Real.exp (-t) ≤ t * (Real.exp t + Real.exp (-t)) := by
  let φ₁ : ℝ → ℝ := fun x => x * (Real.exp x + Real.exp (-x)) - (Real.exp x - Real.exp (-x))
  have hderiv : ∀ x : ℝ, HasDerivAt φ₁ (x * (Real.exp x - Real.exp (-x))) x := by
    intro x
    have hexp : HasDerivAt Real.exp (Real.exp x) x := Real.hasDerivAt_exp x
    have hneg : HasDerivAt (fun y : ℝ => Real.exp (-y)) (Real.exp (-x) * (-1)) x :=
      (hasDerivAt_neg x).exp
    have hsum : HasDerivAt (fun y : ℝ => Real.exp y + Real.exp (-y))
        (Real.exp x + Real.exp (-x) * (-1)) x := hexp.add hneg
    have hsub : HasDerivAt (fun y : ℝ => Real.exp y - Real.exp (-y))
        (Real.exp x - Real.exp (-x) * (-1)) x := hexp.sub hneg
    have hprod : HasDerivAt (fun y : ℝ => y * (Real.exp y + Real.exp (-y)))
        (1 * (Real.exp x + Real.exp (-x)) + x * (Real.exp x + Real.exp (-x) * (-1))) x :=
      (hasDerivAt_id' x).mul hsum
    have hfull := hprod.sub hsub
    have heq_d :
        (1 * (Real.exp x + Real.exp (-x)) + x * (Real.exp x + Real.exp (-x) * (-1))) -
          (Real.exp x - Real.exp (-x) * (-1)) = x * (Real.exp x - Real.exp (-x)) := by
      ring
    rwa [heq_d] at hfull
  have hdiff : Differentiable ℝ φ₁ := fun x => (hderiv x).differentiableAt
  have hnonneg : ∀ x : ℝ, 0 ≤ deriv φ₁ x := by
    intro x
    rw [(hderiv x).deriv]
    rcases le_total 0 x with hx | hx
    · have hle : Real.exp (-x) ≤ Real.exp x := Real.exp_le_exp.mpr (by linarith)
      exact mul_nonneg hx (by linarith)
    · have hle : Real.exp x ≤ Real.exp (-x) := Real.exp_le_exp.mpr (by linarith)
      exact mul_nonneg_of_nonpos_of_nonpos hx (by linarith)
  have hmono : Monotone φ₁ := monotone_of_deriv_nonneg hdiff hnonneg
  have h0 : φ₁ 0 ≤ φ₁ t := hmono ht
  dsimp [φ₁] at h0
  simp only [zero_mul, neg_zero, sub_self] at h0
  linarith

private theorem tanh_cubic_lower_bound (t : ℝ) (ht : 0 ≤ t) :
    t - (Real.exp t - Real.exp (-t)) / (Real.exp t + Real.exp (-t)) ≤ t ^ 3 / 3 := by
  let φ₂ : ℝ → ℝ := fun x =>
    x ^ 3 / 3 - x + (Real.exp x - Real.exp (-x)) / (Real.exp x + Real.exp (-x))
  have hderiv : ∀ x : ℝ, HasDerivAt φ₂
      (x ^ 2 - ((Real.exp x - Real.exp (-x)) / (Real.exp x + Real.exp (-x))) ^ 2) x := by
    intro x
    have hden_pos : 0 < Real.exp x + Real.exp (-x) :=
      add_pos (Real.exp_pos x) (Real.exp_pos (-x))
    have hexp : HasDerivAt Real.exp (Real.exp x) x := Real.hasDerivAt_exp x
    have hneg : HasDerivAt (fun y : ℝ => Real.exp (-y)) (Real.exp (-x) * (-1)) x :=
      (hasDerivAt_neg x).exp
    have hsum : HasDerivAt (fun y : ℝ => Real.exp y + Real.exp (-y))
        (Real.exp x + Real.exp (-x) * (-1)) x := hexp.add hneg
    have hsub : HasDerivAt (fun y : ℝ => Real.exp y - Real.exp (-y))
        (Real.exp x - Real.exp (-x) * (-1)) x := hexp.sub hneg
    have hquot : HasDerivAt (fun y : ℝ => (Real.exp y - Real.exp (-y)) / (Real.exp y + Real.exp (-y)))
        (((Real.exp x - Real.exp (-x) * (-1)) * (Real.exp x + Real.exp (-x)) -
          (Real.exp x - Real.exp (-x)) * (Real.exp x + Real.exp (-x) * (-1))) /
            (Real.exp x + Real.exp (-x)) ^ 2) x := hsub.div hsum hden_pos.ne'
    have hpow0 := (hasDerivAt_pow 3 x).div_const (3 : ℝ)
    have hpow_eq : ((3 : ℕ) : ℝ) * x ^ (3 - 1) / 3 = x ^ 2 := by norm_num
    rw [hpow_eq] at hpow0
    have hfull := (hpow0.sub (hasDerivAt_id' x)).add hquot
    have heq_d :
        (x ^ 2 - 1) +
          ((Real.exp x - Real.exp (-x) * (-1)) * (Real.exp x + Real.exp (-x)) -
            (Real.exp x - Real.exp (-x)) * (Real.exp x + Real.exp (-x) * (-1))) /
            (Real.exp x + Real.exp (-x)) ^ 2 =
        x ^ 2 - ((Real.exp x - Real.exp (-x)) / (Real.exp x + Real.exp (-x))) ^ 2 := by
      field_simp [hden_pos.ne']
      ring
    rwa [heq_d] at hfull
  have hdiff : Differentiable ℝ φ₂ := fun x => (hderiv x).differentiableAt
  have hnonneg : ∀ x : ℝ, 0 ≤ deriv φ₂ x := by
    intro x
    rw [(hderiv x).deriv]
    have hden_pos : 0 < Real.exp (|x|) + Real.exp (-|x|) :=
      add_pos (Real.exp_pos (|x|)) (Real.exp_pos (-|x|))
    have hstep1 := sinh_two_le_mul_cosh_two (|x|) (abs_nonneg x)
    have hnum_nn : 0 ≤ Real.exp (|x|) - Real.exp (-|x|) := by
      have hle : Real.exp (-|x|) ≤ Real.exp (|x|) :=
        Real.exp_le_exp.mpr (by linarith [abs_nonneg x])
      linarith
    have hdiv_le : (Real.exp (|x|) - Real.exp (-|x|)) / (Real.exp (|x|) + Real.exp (-|x|)) ≤ |x| :=
      (div_le_iff₀ hden_pos).mpr hstep1
    have hdiv_nn : 0 ≤ (Real.exp (|x|) - Real.exp (-|x|)) / (Real.exp (|x|) + Real.exp (-|x|)) :=
      div_nonneg hnum_nn hden_pos.le
    have hsq_abs : ((Real.exp (|x|) - Real.exp (-|x|)) / (Real.exp (|x|) + Real.exp (-|x|))) ^ 2 ≤ x ^ 2 := by
      have h := pow_le_pow_left₀ hdiv_nn hdiv_le 2
      rwa [sq_abs] at h
    have hsq_eq :
        ((Real.exp x - Real.exp (-x)) / (Real.exp x + Real.exp (-x))) ^ 2 =
          ((Real.exp (|x|) - Real.exp (-|x|)) / (Real.exp (|x|) + Real.exp (-|x|))) ^ 2 := by
      rcases le_total 0 x with hx | hx
      · rw [abs_of_nonneg hx]
      · rw [abs_of_nonpos hx, neg_neg]
        ring
    linarith
  have hmono : Monotone φ₂ := monotone_of_deriv_nonneg hdiff hnonneg
  have h0 : φ₂ 0 ≤ φ₂ t := hmono ht
  dsimp [φ₂] at h0
  norm_num at h0
  linarith

/-- Sharp global quartic `SiLU` remainder bounds: for all `z ∈ ℝ`,
`-(min (z² / 4) (z⁴ / 48)) ≤ siluReal z - z / 2 - z² / 4 ≤ 0`. -/
theorem siluReal_quartic_remainder_global_bounds (z : ℝ) :
    -(min (z ^ 2 / 4) (z ^ 4 / 48)) ≤ siluReal z - z / 2 - z ^ 2 / 4 ∧
      siluReal z - z / 2 - z ^ 2 / 4 ≤ 0 := by
  suffices hpos : ∀ u : ℝ, 0 ≤ u →
      -(min (u ^ 2 / 4) (u ^ 4 / 48)) ≤ siluQuarticRem u ∧ siluQuarticRem u ≤ 0 by
    rcases le_total 0 z with hz | hz
    · exact hpos z hz
    · have h := hpos (-z) (by linarith)
      rw [siluQuarticRem_even] at h
      have h2 : (-z) ^ 2 = z ^ 2 := by ring
      have h4 : (-z) ^ 4 = z ^ 4 := by ring
      rw [h2, h4] at h
      exact h
  intro u hu
  let t : ℝ := u / 2
  have ht : 0 ≤ t := by dsimp [t]; linarith
  have hden_t : 0 < Real.exp t + Real.exp (-t) := add_pos (Real.exp_pos t) (Real.exp_pos (-t))
  have h1_eu : 1 + Real.exp (-u) = Real.exp (-t) * (Real.exp t + Real.exp (-t)) := by
    rw [mul_add, ← Real.exp_add, ← Real.exp_add]
    have ht1 : -t + t = 0 := by ring
    have ht2 : -t + -t = -u := by dsimp [t]; ring
    rw [ht1, ht2, Real.exp_zero]
  have hsilu_tanh :
      siluReal u - u / 2 = t * ((Real.exp t - Real.exp (-t)) / (Real.exp t + Real.exp (-t))) := by
    unfold siluReal
    rw [h1_eu]
    have het_pos : 0 < Real.exp (-t) := Real.exp_pos (-t)
    have h_inv : Real.exp t * Real.exp (-t) = 1 := by
      rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
    field_simp [hden_t.ne', het_pos.ne']
    dsimp [t] at h_inv ⊢
    linear_combination -2 * u * h_inv
  have hrem_eq :
      siluQuarticRem u =
        t * (((Real.exp t - Real.exp (-t)) / (Real.exp t + Real.exp (-t))) - t) := by
    unfold siluQuarticRem
    rw [hsilu_tanh]
    dsimp [t]
    ring
  have hstep1 := sinh_two_le_mul_cosh_two t ht
  have htanh_le_t : (Real.exp t - Real.exp (-t)) / (Real.exp t + Real.exp (-t)) ≤ t :=
    (div_le_iff₀ hden_t).mpr hstep1
  have hupper : siluQuarticRem u ≤ 0 := by
    rw [hrem_eq]
    exact mul_nonpos_of_nonneg_of_nonpos ht (by linarith)
  have htanh_nn : 0 ≤ (Real.exp t - Real.exp (-t)) / (Real.exp t + Real.exp (-t)) := by
    refine div_nonneg ?_ hden_t.le
    have hle : Real.exp (-t) ≤ Real.exp t := Real.exp_le_exp.mpr (by linarith)
    linarith
  have hlow_quad : -(u ^ 2 / 4) ≤ siluQuarticRem u := by
    rw [hrem_eq]
    have hprod_nn : 0 ≤ t * ((Real.exp t - Real.exp (-t)) / (Real.exp t + Real.exp (-t))) :=
      mul_nonneg ht htanh_nn
    have htsq : t * t = u ^ 2 / 4 := by dsimp [t]; ring
    linarith
  have hstep2 := tanh_cubic_lower_bound t ht
  have hlow_quart : -(u ^ 4 / 48) ≤ siluQuarticRem u := by
    rw [hrem_eq]
    have hmul := mul_le_mul_of_nonneg_left hstep2 ht
    have ht4 : t * (t ^ 3 / 3) = u ^ 4 / 48 := by dsimp [t]; ring
    linarith
  refine ⟨?_, hupper⟩
  rcases le_total (u ^ 2 / 4) (u ^ 4 / 48) with hle | hle
  · rw [min_eq_left hle]; exact hlow_quad
  · rw [min_eq_right hle]; exact hlow_quart

/-- 3-way coupled `Wd`-Hadamard-Gram cubic bound: pulls `(1/4) Wd ((Wg x) ⊙ (Wg x) ⊙ (Wu x))`
directly through `Wd * (Gg ∘ Gg ∘ Gu) * Wdᵀ` without allocating `n³`. -/
theorem swiglu_cubic_three_way_coupled_gram_sq_bound {p n m : ℕ}
    (Wg Wu : Matrix (Fin p) (Fin n) ℝ) (Wd : Matrix (Fin m) (Fin p) ℝ)
    (lam_cubic R : ℝ) (hlc : 0 ≤ lam_cubic) (_hR : 0 ≤ R)
    (hcubic_gram : ∀ z : Fin m → ℝ,
      (∑ k : Fin m, ∑ l : Fin m,
        z k * (∑ i : Fin p, ∑ j : Fin p,
          Wd k i * (((Wg * Wg.transpose) i j) ^ 2 * (Wu * Wu.transpose) i j) * Wd l j) * z l) ≤
        lam_cubic * (∑ k : Fin m, (z k) ^ 2))
    (x : Fin n → ℝ) (hx : vecL2 x ≤ R) :
    vecL2 (fun k => (1 / 4 : ℝ) * ∑ i : Fin p,
      Wd k i * ((∑ a : Fin n, Wg i a * x a) ^ 2 * (∑ b : Fin n, Wu i b * x b))) ^ 2 ≤
      (1 / 16 : ℝ) * lam_cubic * R ^ 6 := by
  have hx_sq : (∑ a : Fin n, (x a) ^ 2) ≤ R ^ 2 := by
    unfold vecL2 at hx
    have h := pow_le_pow_left₀ (Real.sqrt_nonneg _) hx 2
    rwa [Real.sq_sqrt (Finset.sum_nonneg fun _ _ => sq_nonneg _)] at h
  let K₂ : Matrix (Fin n × Fin n) (Fin p) ℝ := khatriRao Wg.transpose Wg.transpose
  let K₃ : Matrix ((Fin n × Fin n) × Fin n) (Fin p) ℝ := khatriRao K₂ Wu.transpose
  let M : Matrix ((Fin n × Fin n) × Fin n) (Fin m) ℝ := K₃ * Wd.transpose
  have hK2tK2 : K₂.transpose * K₂ =
      Matrix.of (fun i j => ((Wg * Wg.transpose) i j) ^ 2) := by
    ext i j
    have hkr := khatriRao_gram_eq_hadamard Wg.transpose Wg.transpose i j
    simp only [Matrix.transpose_transpose, Matrix.of_apply] at hkr ⊢
    rw [hkr, sq]
  have hK3tK3 : K₃.transpose * K₃ =
      Matrix.of (fun i j => ((Wg * Wg.transpose) i j) ^ 2 * (Wu * Wu.transpose) i j) := by
    ext i j
    have hkr := khatriRao_gram_eq_hadamard K₂ Wu.transpose i j
    rw [hK2tK2] at hkr
    simp only [Matrix.transpose_transpose, Matrix.of_apply] at hkr ⊢
    exact hkr
  have hMtM_entry : ∀ k l : Fin m,
      (M.transpose * M) k l =
        ∑ i : Fin p, ∑ j : Fin p,
          Wd k i * (((Wg * Wg.transpose) i j) ^ 2 * (Wu * Wu.transpose) i j) * Wd l j := by
    intro k l
    have hMtM : M.transpose * M = Wd * (K₃.transpose * K₃) * Wd.transpose := by
      dsimp [M]
      rw [Matrix.transpose_mul, Matrix.transpose_transpose, ← Matrix.mul_assoc, Matrix.mul_assoc Wd]
    rw [hMtM, Matrix.mul_apply]
    have hexp :
        (∑ j : Fin p, (Wd * (K₃.transpose * K₃)) k j * Wd.transpose j l) =
          ∑ j : Fin p, ∑ i : Fin p,
            Wd k i * (((Wg * Wg.transpose) i j) ^ 2 * (Wu * Wu.transpose) i j) * Wd l j := by
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [Matrix.mul_apply, hK3tK3, Matrix.transpose_apply, Finset.sum_mul]
      refine Finset.sum_congr rfl fun i _ => ?_
      simp only [Matrix.of_apply]
    rw [hexp, Finset.sum_comm]
  have hM_gram : ∀ z : Fin m → ℝ,
      (∑ k : Fin m, ∑ l : Fin m, z k * (M.transpose * M) k l * z l) ≤
        lam_cubic * (∑ k : Fin m, (z k) ^ 2) := by
    intro z
    have heq :
        (∑ k : Fin m, ∑ l : Fin m, z k * (M.transpose * M) k l * z l) =
          ∑ k : Fin m, ∑ l : Fin m,
            z k * (∑ i : Fin p, ∑ j : Fin p,
              Wd k i * (((Wg * Wg.transpose) i j) ^ 2 * (Wu * Wu.transpose) i j) * Wd l j) * z l := by
      refine Finset.sum_congr rfl fun k _ => Finset.sum_congr rfl fun l _ => ?_
      rw [hMtM_entry k l]
    rw [heq]
    exact hcubic_gram z
  let u_xxx : (Fin n × Fin n) × Fin n → ℝ := fun abc => (x abc.1.1 * x abc.1.2) * x abc.2
  have hdual := transpose_op_norm_sq_le_of_gram_le M lam_cubic hlc hM_gram u_xxx
  have hM_dot : ∀ k : Fin m,
      (∑ abc : (Fin n × Fin n) × Fin n, M abc k * u_xxx abc) =
        ∑ i : Fin p, Wd k i * ((∑ a : Fin n, Wg i a * x a) ^ 2 * (∑ b : Fin n, Wu i b * x b)) := by
    intro k
    have hK3_dot : ∀ i : Fin p,
        (∑ abc : (Fin n × Fin n) × Fin n, K₃ abc i * u_xxx abc) =
          (∑ a : Fin n, Wg i a * x a) ^ 2 * (∑ b : Fin n, Wu i b * x b) := by
      intro i
      dsimp [K₃, K₂, u_xxx, khatriRao]
      rw [Fintype.sum_prod_type]
      have hinner : ∀ ab : Fin n × Fin n,
          (∑ b : Fin n, (Wg i ab.1 * Wg i ab.2 * Wu i b) * (x ab.1 * x ab.2 * x b)) =
            (Wg i ab.1 * x ab.1) * (Wg i ab.2 * x ab.2) * (∑ b : Fin n, Wu i b * x b) := by
        intro ab
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun b _ => by ring
      simp_rw [hinner, ← Finset.sum_mul]
      congr 1
      rw [Fintype.sum_prod_type, sq, Finset.sum_mul]
      refine Finset.sum_congr rfl fun a _ => ?_
      rw [Finset.mul_sum]
    calc (∑ abc : (Fin n × Fin n) × Fin n, M abc k * u_xxx abc)
        = ∑ abc : (Fin n × Fin n) × Fin n, (∑ i : Fin p, K₃ abc i * Wd k i) * u_xxx abc := by
            refine Finset.sum_congr rfl fun abc _ => ?_
            simp [M, Matrix.mul_apply]
      _ = ∑ abc : (Fin n × Fin n) × Fin n, ∑ i : Fin p, Wd k i * (K₃ abc i * u_xxx abc) := by
            refine Finset.sum_congr rfl fun abc _ => ?_
            rw [Finset.sum_mul]
            refine Finset.sum_congr rfl fun i _ => by ring
      _ = ∑ i : Fin p, ∑ abc : (Fin n × Fin n) × Fin n, Wd k i * (K₃ abc i * u_xxx abc) := Finset.sum_comm
      _ = ∑ i : Fin p, Wd k i * ((∑ a : Fin n, Wg i a * x a) ^ 2 * (∑ b : Fin n, Wu i b * x b)) := by
            refine Finset.sum_congr rfl fun i _ => ?_
            rw [← Finset.mul_sum, hK3_dot i]
  have huxxx_norm : (∑ abc : (Fin n × Fin n) × Fin n, (u_xxx abc) ^ 2) ≤ R ^ 6 := by
    dsimp [u_xxx]
    rw [Fintype.sum_prod_type]
    have hprod_b : ∀ ab : Fin n × Fin n,
        (∑ b : Fin n, (x ab.1 * x ab.2 * x b) ^ 2) =
          (x ab.1 * x ab.2) ^ 2 * (∑ b : Fin n, (x b) ^ 2) := by
      intro ab
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun b _ => by ring
    simp_rw [hprod_b, ← Finset.sum_mul, Fintype.sum_prod_type, kron_self_norm_sq x]
    have hcube : ((∑ a : Fin n, (x a) ^ 2) ^ 2) * (∑ b : Fin n, (x b) ^ 2) =
        (∑ a : Fin n, (x a) ^ 2) ^ 3 := by ring
    rw [hcube]
    calc (∑ a : Fin n, (x a) ^ 2) ^ 3
        ≤ (R ^ 2) ^ 3 := pow_le_pow_left₀ (Finset.sum_nonneg fun _ _ => sq_nonneg _) hx_sq 3
      _ = R ^ 6 := by ring
  unfold vecL2
  rw [Real.sq_sqrt (Finset.sum_nonneg fun _ _ => sq_nonneg _)]
  have hlhs_eq :
      (∑ k : Fin m, ((1 / 4 : ℝ) * ∑ i : Fin p,
        Wd k i * ((∑ a : Fin n, Wg i a * x a) ^ 2 * (∑ b : Fin n, Wu i b * x b))) ^ 2) =
      (1 / 16 : ℝ) * (∑ k : Fin m, (∑ abc : (Fin n × Fin n) × Fin n, M abc k * u_xxx abc) ^ 2) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [hM_dot k]
    ring
  rw [hlhs_eq]
  calc (1 / 16 : ℝ) * (∑ k : Fin m, (∑ abc : (Fin n × Fin n) × Fin n, M abc k * u_xxx abc) ^ 2)
      ≤ (1 / 16 : ℝ) * (lam_cubic * (∑ abc : (Fin n × Fin n) × Fin n, (u_xxx abc) ^ 2)) :=
        mul_le_mul_of_nonneg_left hdual (by norm_num)
    _ ≤ (1 / 16 : ℝ) * (lam_cubic * R ^ 6) :=
        mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left huxxx_norm hlc) (by norm_num)
    _ = (1 / 16 : ℝ) * lam_cubic * R ^ 6 := by ring

end SharpQuarticAndThreeWayGram

/-! ## Section 5: First-Order Jacobian-Folded `O(ρ²)` Pruning & Schur Hadamard-Diagonal Majorization -/

section FirstOrderJacobianFoldingAndSchur

/-- Exact first derivative `(1 + e^{-z} + z e^{-z}) / (1 + e^{-z})²` of `siluReal`. -/
noncomputable def siluDerivReal (z : ℝ) : ℝ :=
  (1 + Real.exp (-z) + z * Real.exp (-z)) / (1 + Real.exp (-z)) ^ 2

/-- `HasDerivAt` certificate for `siluReal` at every `z ∈ ℝ`. -/
theorem hasDerivAt_siluReal (z : ℝ) : HasDerivAt siluReal (siluDerivReal z) z := by
  unfold siluReal siluDerivReal
  have hden : 0 < 1 + Real.exp (-z) := by linarith [Real.exp_pos (-z)]
  have hnum_d : HasDerivAt (fun x : ℝ => x) 1 z := hasDerivAt_id' z
  have hden_d : HasDerivAt (fun x : ℝ => 1 + Real.exp (-x)) (0 + Real.exp (-z) * (-1)) z :=
    (hasDerivAt_const z (1 : ℝ)).add ((hasDerivAt_neg z).exp)
  have hquot := hnum_d.div hden_d hden.ne'
  have heq : (1 * (1 + Real.exp (-z)) - z * (0 + Real.exp (-z) * (-1))) / (1 + Real.exp (-z)) ^ 2 =
      (1 + Real.exp (-z) + z * Real.exp (-z)) / (1 + Real.exp (-z)) ^ 2 := by
    ring
  rwa [heq] at hquot

private lemma hasDerivAt_siluDerivReal (z : ℝ) :
    HasDerivAt siluDerivReal
      (Real.exp (-z) * (2 + 2 * Real.exp (-z) - z + z * Real.exp (-z)) /
        (1 + Real.exp (-z)) ^ 3) z := by
  unfold siluDerivReal
  have hden : 0 < 1 + Real.exp (-z) := by linarith [Real.exp_pos (-z)]
  have hden2 : (1 + Real.exp (-z)) ^ 2 ≠ 0 := pow_ne_zero 2 hden.ne'
  have hexp : HasDerivAt (fun x : ℝ => Real.exp (-x)) (Real.exp (-z) * (-1)) z :=
    (hasDerivAt_neg z).exp
  have hprod : HasDerivAt (fun x : ℝ => x * Real.exp (-x))
      (1 * Real.exp (-z) + z * (Real.exp (-z) * (-1))) z :=
    (hasDerivAt_id' z).mul hexp
  have hnum : HasDerivAt (fun x : ℝ => 1 + Real.exp (-x) + x * Real.exp (-x))
      ((0 + Real.exp (-z) * (-1)) + (1 * Real.exp (-z) + z * (Real.exp (-z) * (-1)))) z :=
    ((hasDerivAt_const z (1 : ℝ)).add hexp).add hprod
  have hbase : HasDerivAt (fun x : ℝ => 1 + Real.exp (-x)) (0 + Real.exp (-z) * (-1)) z :=
    (hasDerivAt_const z (1 : ℝ)).add hexp
  have hsq : HasDerivAt (fun x : ℝ => (1 + Real.exp (-x)) ^ 2)
      (((2 : ℕ) : ℝ) * (1 + Real.exp (-z)) ^ (2 - 1) * (0 + Real.exp (-z) * (-1))) z :=
    hbase.pow 2
  have hquot := hnum.div hsq hden2
  have heq :
      (((0 + Real.exp (-z) * (-1)) + (1 * Real.exp (-z) + z * (Real.exp (-z) * (-1)))) *
          (1 + Real.exp (-z)) ^ 2 -
        (1 + Real.exp (-z) + z * Real.exp (-z)) *
          (((2 : ℕ) : ℝ) * (1 + Real.exp (-z)) ^ (2 - 1) * (0 + Real.exp (-z) * (-1)))) /
        ((1 + Real.exp (-z)) ^ 2) ^ 2 =
      Real.exp (-z) * (2 + 2 * Real.exp (-z) - z + z * Real.exp (-z)) /
        (1 + Real.exp (-z)) ^ 3 := by
    norm_num
    field_simp [hden.ne']
    ring
  rwa [heq] at hquot

private lemma siluSecondDeriv_abs_le_one (z : ℝ) :
    |Real.exp (-z) * (2 + 2 * Real.exp (-z) - z + z * Real.exp (-z)) /
      (1 + Real.exp (-z)) ^ 3| ≤ 1 := by
  set e : ℝ := Real.exp (-z)
  have he_pos : 0 < e := Real.exp_pos (-z)
  have hd_pos : 0 < 1 + e := by linarith
  have hd3_pos : 0 < (1 + e) ^ 3 := pow_pos hd_pos 3
  rw [abs_div, abs_of_pos hd3_pos, div_le_one hd3_pos, abs_le]
  constructor
  · rcases le_total 0 z with hz | hz
    · have he_le1 : e ≤ 1 := by
        dsimp only [e]
        exact Real.exp_le_one_iff.mpr (by linarith)
      have hz1 : z + 1 ≤ Real.exp z := by linarith [Real.add_one_le_exp z]
      have hmul_inv : Real.exp z * e = 1 := by
        dsimp only [e]
        rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
      have hze_le1 : z * e ≤ 1 := by
        have hm := mul_le_mul_of_nonneg_right hz1 he_pos.le
        linarith
      have hprod_le1 : z * e * (1 - e) ≤ 1 := by
        calc z * e * (1 - e)
            ≤ 1 * (1 - e) := mul_le_mul_of_nonneg_right hze_le1 (by linarith)
          _ ≤ 1 := by linarith
      nlinarith [pow_pos he_pos 2, pow_pos he_pos 3]
    · have hw_le : -z + 1 ≤ e := by
        dsimp only [e]
        linarith [Real.add_one_le_exp (-z)]
      have hprod_le_e3 : (-z) * e * (e - 1) ≤ e ^ 3 := by
        have h1 : (-z) ≤ e := by linarith
        have h2 : e - 1 ≤ e := by linarith
        have hm1 : (-z) * e ≤ e * e := mul_le_mul_of_nonneg_right h1 he_pos.le
        have hm2 : ((-z) * e) * (e - 1) ≤ (e * e) * e :=
          mul_le_mul hm1 h2 (by linarith) (mul_nonneg he_pos.le he_pos.le)
        linarith
      nlinarith [pow_pos he_pos 2]
  · have hsign : z * (e - 1) ≤ 0 := by
      rcases le_total 0 z with hz | hz
      · have he_le1 : e ≤ 1 := by
          dsimp only [e]
          exact Real.exp_le_one_iff.mpr (by linarith)
        exact mul_nonpos_of_nonneg_of_nonpos hz (by linarith)
      · have he_ge1 : 1 ≤ e := by
          dsimp only [e]
          exact Real.one_le_exp (by linarith)
        exact mul_nonpos_of_nonpos_of_nonneg hz (by linarith)
    have hze : z * e * (e - 1) ≤ 0 := by
      have h := mul_le_mul_of_nonneg_left hsign he_pos.le
      linarith
    nlinarith [pow_pos he_pos 2, pow_pos he_pos 3]

/-- Global `1`-Lipschitzness of `siluDerivReal`: `|silu'(z') - silu'(z)| ≤ |z' - z|`. -/
theorem siluDerivReal_global_one_lipschitz (z z' : ℝ) :
    |siluDerivReal z' - siluDerivReal z| ≤ |z' - z| := by
  let ψ_pos : ℝ → ℝ := fun x => x - siluDerivReal x
  let ψ_neg : ℝ → ℝ := fun x => x + siluDerivReal x
  have hd_pos : ∀ x : ℝ, HasDerivAt ψ_pos
      (1 - Real.exp (-x) * (2 + 2 * Real.exp (-x) - x + x * Real.exp (-x)) /
        (1 + Real.exp (-x)) ^ 3) x :=
    fun x => (hasDerivAt_id' x).sub (hasDerivAt_siluDerivReal x)
  have hd_neg : ∀ x : ℝ, HasDerivAt ψ_neg
      (1 + Real.exp (-x) * (2 + 2 * Real.exp (-x) - x + x * Real.exp (-x)) /
        (1 + Real.exp (-x)) ^ 3) x :=
    fun x => (hasDerivAt_id' x).add (hasDerivAt_siluDerivReal x)
  have hmono_pos : Monotone ψ_pos := by
    apply monotone_of_deriv_nonneg (fun x => (hd_pos x).differentiableAt)
    intro x
    rw [(hd_pos x).deriv]
    linarith [(abs_le.mp (siluSecondDeriv_abs_le_one x)).2]
  have hmono_neg : Monotone ψ_neg := by
    apply monotone_of_deriv_nonneg (fun x => (hd_neg x).differentiableAt)
    intro x
    rw [(hd_neg x).deriv]
    linarith [(abs_le.mp (siluSecondDeriv_abs_le_one x)).1]
  rcases le_total z z' with hle | hle
  · rw [abs_of_nonneg (sub_nonneg.mpr hle), abs_le]
    have h1 := hmono_pos hle
    have h2 := hmono_neg hle
    dsimp only [ψ_pos, ψ_neg] at h1 h2
    exact ⟨by linarith, by linarith⟩
  · rw [abs_sub_comm, abs_sub_comm z' z, abs_of_nonneg (sub_nonneg.mpr hle), abs_le]
    have h1 := hmono_pos hle
    have h2 := hmono_neg hle
    dsimp only [ψ_pos, ψ_neg] at h1 h2
    exact ⟨by linarith, by linarith⟩

/-- Global quadratic Taylor remainder for `siluReal`:
`|silu(z') - silu(z) - silu'(z)(z' - z)| ≤ (1 / 2)(z' - z)²`. -/
theorem siluReal_quadratic_taylor_remainder (z z' : ℝ) :
    |siluReal z' - siluReal z -
      ((1 + Real.exp (-z) + z * Real.exp (-z)) / (1 + Real.exp (-z)) ^ 2) * (z' - z)| ≤
      (1 / 2 : ℝ) * (z' - z) ^ 2 := by
  change |siluReal z' - siluReal z - siluDerivReal z * (z' - z)| ≤ (1 / 2 : ℝ) * (z' - z) ^ 2
  let R_pos : ℝ → ℝ := fun x =>
    (1 / 2 : ℝ) * (x - z) ^ 2 - (siluReal x - siluReal z - siluDerivReal z * (x - z))
  let R_neg : ℝ → ℝ := fun x =>
    (1 / 2 : ℝ) * (x - z) ^ 2 + (siluReal x - siluReal z - siluDerivReal z * (x - z))
  have hd_quad : ∀ x : ℝ, HasDerivAt (fun y : ℝ => (1 / 2 : ℝ) * (y - z) ^ 2) (x - z) x := fun x => by
    have h1 := ((hasDerivAt_id' x).sub_const z).pow 2
    have h2 := h1.const_mul (1 / 2 : ℝ)
    have heq : (1 / 2 : ℝ) * (((2 : ℕ) : ℝ) * (x - z) ^ (2 - 1) * 1) = x - z := by
      norm_num
      ring
    rwa [heq] at h2
  have hd_lin : ∀ x : ℝ,
      HasDerivAt (fun y : ℝ => siluReal y - siluReal z - siluDerivReal z * (y - z))
        (siluDerivReal x - siluDerivReal z) x := fun x => by
    have h1 := (hasDerivAt_siluReal x).sub_const (siluReal z)
    have h2 := ((hasDerivAt_id' x).sub_const z).const_mul (siluDerivReal z)
    have h3 := h1.sub h2
    have heq : siluDerivReal x - siluDerivReal z * 1 = siluDerivReal x - siluDerivReal z := by ring
    rwa [heq] at h3
  have hRp_deriv : ∀ x : ℝ, HasDerivAt R_pos ((x - z) - (siluDerivReal x - siluDerivReal z)) x :=
    fun x => (hd_quad x).sub (hd_lin x)
  have hRn_deriv : ∀ x : ℝ, HasDerivAt R_neg ((x - z) + (siluDerivReal x - siluDerivReal z)) x :=
    fun x => (hd_quad x).add (hd_lin x)
  have hRp_diff : Differentiable ℝ R_pos := fun x => (hRp_deriv x).differentiableAt
  have hRn_diff : Differentiable ℝ R_neg := fun x => (hRn_deriv x).differentiableAt
  rcases le_total z z' with hle | hle
  · have hmono_p : MonotoneOn R_pos (Set.Ici z) := by
      apply monotoneOn_of_deriv_nonneg (convex_Ici z) hRp_diff.continuous.continuousOn
        hRp_diff.differentiableOn
      intro x hx
      rw [interior_Ici, Set.mem_Ioi] at hx
      rw [(hRp_deriv x).deriv]
      have hlip := siluDerivReal_global_one_lipschitz z x
      rw [abs_of_nonneg (by linarith : 0 ≤ x - z)] at hlip
      linarith [(abs_le.mp hlip).2]
    have hmono_n : MonotoneOn R_neg (Set.Ici z) := by
      apply monotoneOn_of_deriv_nonneg (convex_Ici z) hRn_diff.continuous.continuousOn
        hRn_diff.differentiableOn
      intro x hx
      rw [interior_Ici, Set.mem_Ioi] at hx
      rw [(hRn_deriv x).deriv]
      have hlip := siluDerivReal_global_one_lipschitz z x
      rw [abs_of_nonneg (by linarith : 0 ≤ x - z)] at hlip
      linarith [(abs_le.mp hlip).1]
    have hp0 : R_pos z ≤ R_pos z' := hmono_p Set.self_mem_Ici hle hle
    have hn0 : R_neg z ≤ R_neg z' := hmono_n Set.self_mem_Ici hle hle
    dsimp only [R_pos, R_neg] at hp0 hn0
    rw [abs_le]
    exact ⟨by linarith, by linarith⟩
  · have hanti_p : AntitoneOn R_pos (Set.Iic z) := by
      apply antitoneOn_of_deriv_nonpos (convex_Iic z) hRp_diff.continuous.continuousOn
        hRp_diff.differentiableOn
      intro x hx
      rw [interior_Iic, Set.mem_Iio] at hx
      rw [(hRp_deriv x).deriv]
      have hlip := siluDerivReal_global_one_lipschitz z x
      rw [abs_of_nonpos (by linarith : x - z ≤ 0)] at hlip
      linarith [(abs_le.mp hlip).1]
    have hanti_n : AntitoneOn R_neg (Set.Iic z) := by
      apply antitoneOn_of_deriv_nonpos (convex_Iic z) hRn_diff.continuous.continuousOn
        hRn_diff.differentiableOn
      intro x hx
      rw [interior_Iic, Set.mem_Iio] at hx
      rw [(hRn_deriv x).deriv]
      have hlip := siluDerivReal_global_one_lipschitz z x
      rw [abs_of_nonpos (by linarith : x - z ≤ 0)] at hlip
      linarith [(abs_le.mp hlip).2]
    have hp0 : R_pos z ≤ R_pos z' := hanti_p hle Set.self_mem_Iic hle
    have hn0 : R_neg z ≤ R_neg z' := hanti_n hle Set.self_mem_Iic hle
    dsimp only [R_pos, R_neg] at hp0 hn0
    rw [abs_le]
    exact ⟨by linarith, by linarith⟩

/-- First-order Jacobian-folded `O(ρ²)` `SwiGLU` pruning bound: folding `F_P(x₀)` and `DF_P(x₀)`
eliminates 0-th and 1st-order errors identically at `x₀`. -/
theorem first_order_jacobian_folded_pruning_sq_bound {p n m : ℕ}
    (Wg Wu : Matrix (Fin p) (Fin n) ℝ) (Wd : Fin m → Fin p → ℝ)
    (lam_d : ℝ) (hld : 0 ≤ lam_d)
    (hd_op : ∀ v : Fin p → ℝ,
      (∑ k : Fin m, (∑ i : Fin p, Wd k i * v i) ^ 2) ≤ lam_d * (∑ i : Fin p, (v i) ^ 2))
    (F_kept : (Fin n → ℝ) → (Fin m → ℝ))
    (x₀ x : Fin n → ℝ) :
    let g₀ : Fin p → ℝ := fun i => ∑ a : Fin n, Wg i a * x₀ a
    let u₀ : Fin p → ℝ := fun i => ∑ b : Fin n, Wu i b * x₀ b
    let g : Fin p → ℝ := fun i => ∑ a : Fin n, Wg i a * x a
    let u : Fin p → ℝ := fun i => ∑ b : Fin n, Wu i b * x b
    let d_silu₀ : Fin p → ℝ := fun i =>
      (1 + Real.exp (-(g₀ i)) + g₀ i * Real.exp (-(g₀ i))) / (1 + Real.exp (-(g₀ i))) ^ 2
    (∑ k : Fin m,
      ((F_kept x k + ∑ i : Fin p,
          Wd k i * (siluReal (g₀ i) * u₀ i + d_silu₀ i * u₀ i * (g i - g₀ i) +
            siluReal (g₀ i) * (u i - u₀ i))) -
        (F_kept x k + ∑ i : Fin p, Wd k i * (siluReal (g i) * u i))) ^ 2) ≤
      lam_d * ∑ i : Fin p,
        ((1 / 2 : ℝ) * |u₀ i| * (g i - g₀ i) ^ 2 + 2 * |g i - g₀ i| * |u i - u₀ i|) ^ 2 := by
  intro g₀ u₀ g u d_silu₀
  let r_vec : Fin p → ℝ := fun i =>
    (siluReal (g₀ i) * u₀ i + d_silu₀ i * u₀ i * (g i - g₀ i) +
      siluReal (g₀ i) * (u i - u₀ i)) - siluReal (g i) * u i
  have hlhs : (∑ k : Fin m,
      ((F_kept x k + ∑ i : Fin p,
          Wd k i * (siluReal (g₀ i) * u₀ i + d_silu₀ i * u₀ i * (g i - g₀ i) +
            siluReal (g₀ i) * (u i - u₀ i))) -
        (F_kept x k + ∑ i : Fin p, Wd k i * (siluReal (g i) * u i))) ^ 2) =
      ∑ k : Fin m, (∑ i : Fin p, Wd k i * r_vec i) ^ 2 := by
    refine Finset.sum_congr rfl fun k _ => ?_
    congr 1
    have hsub : (F_kept x k + ∑ i : Fin p,
          Wd k i * (siluReal (g₀ i) * u₀ i + d_silu₀ i * u₀ i * (g i - g₀ i) +
            siluReal (g₀ i) * (u i - u₀ i))) -
        (F_kept x k + ∑ i : Fin p, Wd k i * (siluReal (g i) * u i)) =
        (∑ i : Fin p, Wd k i * (siluReal (g₀ i) * u₀ i + d_silu₀ i * u₀ i * (g i - g₀ i) +
            siluReal (g₀ i) * (u i - u₀ i))) -
          (∑ i : Fin p, Wd k i * (siluReal (g i) * u i)) := by ring
    rw [hsub, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun i _ => by dsimp only [r_vec]; ring
  rw [hlhs]
  have hr_sq : ∀ i : Fin p,
      (r_vec i) ^ 2 ≤
        ((1 / 2 : ℝ) * |u₀ i| * (g i - g₀ i) ^ 2 + 2 * |g i - g₀ i| * |u i - u₀ i|) ^ 2 := fun i => by
    have hsplit : -r_vec i =
        (siluReal (g i) - siluReal (g₀ i) - d_silu₀ i * (g i - g₀ i)) * u₀ i +
          (siluReal (g i) - siluReal (g₀ i)) * (u i - u₀ i) := by
      dsimp only [r_vec]
      ring
    have habs : |r_vec i| ≤
        (1 / 2 : ℝ) * |u₀ i| * (g i - g₀ i) ^ 2 + 2 * |g i - g₀ i| * |u i - u₀ i| := by
      rw [← abs_neg, hsplit]
      have htri := abs_add_le
        ((siluReal (g i) - siluReal (g₀ i) - d_silu₀ i * (g i - g₀ i)) * u₀ i)
        ((siluReal (g i) - siluReal (g₀ i)) * (u i - u₀ i))
      rw [abs_mul, abs_mul] at htri
      have htay := siluReal_quadratic_taylor_remainder (g₀ i) (g i)
      have h1 : |siluReal (g i) - siluReal (g₀ i) - d_silu₀ i * (g i - g₀ i)| * |u₀ i| ≤
          ((1 / 2 : ℝ) * (g i - g₀ i) ^ 2) * |u₀ i| :=
        mul_le_mul_of_nonneg_right htay (abs_nonneg _)
      have h2 : |siluReal (g i) - siluReal (g₀ i)| * |u i - u₀ i| ≤
          (2 * |g i - g₀ i|) * |u i - u₀ i| :=
        mul_le_mul_of_nonneg_right (siluReal_global_two_lipschitz (g i) (g₀ i)) (abs_nonneg _)
      linarith
    have hpow := pow_le_pow_left₀ (abs_nonneg (r_vec i)) habs 2
    rwa [sq_abs] at hpow
  calc (∑ k : Fin m, (∑ i : Fin p, Wd k i * r_vec i) ^ 2)
      ≤ lam_d * (∑ i : Fin p, (r_vec i) ^ 2) := hd_op r_vec
    _ ≤ lam_d * ∑ i : Fin p,
          ((1 / 2 : ℝ) * |u₀ i| * (g i - g₀ i) ^ 2 + 2 * |g i - g₀ i| * |u i - u₀ i|) ^ 2 :=
        mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun i _ => hr_sq i) hld

/-- Single-neuron `O(δ²)` affine-folded remainder bound. -/
theorem single_neuron_first_order_quadratic_remainder (z₀ δ : ℝ) :
    |(siluReal (z₀ + δ) * (z₀ + δ)) -
      (siluReal z₀ * z₀ +
        (((1 + Real.exp (-z₀) + z₀ * Real.exp (-z₀)) / (1 + Real.exp (-z₀)) ^ 2) * z₀ +
          siluReal z₀) * δ)| ≤
      ((1 / 2 : ℝ) * |z₀| + 2) * δ ^ 2 := by
  set d₀ : ℝ := (1 + Real.exp (-z₀) + z₀ * Real.exp (-z₀)) / (1 + Real.exp (-z₀)) ^ 2
  have hsplit : (siluReal (z₀ + δ) * (z₀ + δ)) -
      (siluReal z₀ * z₀ + (d₀ * z₀ + siluReal z₀) * δ) =
      (siluReal (z₀ + δ) - siluReal z₀ - d₀ * δ) * z₀ +
        (siluReal (z₀ + δ) - siluReal z₀) * δ := by ring
  rw [hsplit]
  have htri := abs_add_le
    ((siluReal (z₀ + δ) - siluReal z₀ - d₀ * δ) * z₀)
    ((siluReal (z₀ + δ) - siluReal z₀) * δ)
  rw [abs_mul, abs_mul] at htri
  have htay := siluReal_quadratic_taylor_remainder z₀ (z₀ + δ)
  have hsub : (z₀ + δ) - z₀ = δ := by ring
  rw [hsub] at htay
  have h1 : |siluReal (z₀ + δ) - siluReal z₀ - d₀ * δ| * |z₀| ≤
      ((1 / 2 : ℝ) * δ ^ 2) * |z₀| :=
    mul_le_mul_of_nonneg_right htay (abs_nonneg z₀)
  have hlip := siluReal_global_two_lipschitz (z₀ + δ) z₀
  rw [hsub] at hlip
  have h2 : |siluReal (z₀ + δ) - siluReal z₀| * |δ| ≤ (2 * |δ|) * |δ| :=
    mul_le_mul_of_nonneg_right hlip (abs_nonneg δ)
  have hsq : |δ| * |δ| = δ ^ 2 := by rw [← sq, sq_abs]
  linarith

/-- Schur PSD Hadamard-diagonal majorization: bounds `zᵀ ((Wg Wgᵀ) ∘ (Wu Wuᵀ)) z` by
`(lam_g * M_u_sq) ‖z‖₂²` using only the `n × n` operator norm `lam_g` and max row norm `M_u_sq`. -/
theorem schur_hadamard_diag_gram_bound {p n : ℕ}
    (Wg Wu : Matrix (Fin p) (Fin n) ℝ)
    (lam_g M_u_sq : ℝ) (hlg : 0 ≤ lam_g) (_hMu : 0 ≤ M_u_sq)
    (hg_op : ∀ v : Fin n → ℝ,
      (∑ i : Fin p, (∑ a : Fin n, Wg i a * v a) ^ 2) ≤ lam_g * (∑ a : Fin n, (v a) ^ 2))
    (hu_row : ∀ i : Fin p, (∑ b : Fin n, (Wu i b) ^ 2) ≤ M_u_sq)
    (z : Fin p → ℝ) :
    (∑ i : Fin p, ∑ j : Fin p,
      z i * ((Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) * z j) ≤
      (lam_g * M_u_sq) * (∑ i : Fin p, (z i) ^ 2) := by
  have hg_gram : ∀ v : Fin n → ℝ,
      (∑ a1 : Fin n, ∑ a2 : Fin n, v a1 * (Wg.transpose * Wg) a1 a2 * v a2) ≤
        lam_g * (∑ a : Fin n, (v a) ^ 2) := fun v => by
    have heq : (∑ a1 : Fin n, ∑ a2 : Fin n,
        v a1 * (Wg.transpose * Wg) a1 a2 * v a2) =
        ∑ i : Fin p, (∑ a : Fin n, Wg i a * v a) ^ 2 := by
      calc (∑ a1 : Fin n, ∑ a2 : Fin n, v a1 * (Wg.transpose * Wg) a1 a2 * v a2)
          = ∑ a1 : Fin n, ∑ a2 : Fin n, v a1 * (∑ i : Fin p, Wg i a1 * Wg i a2) * v a2 := by
              refine Finset.sum_congr rfl fun a1 _ => Finset.sum_congr rfl fun a2 _ => ?_
              simp [Matrix.mul_apply, Matrix.transpose_apply]
        _ = ∑ a1 : Fin n, ∑ i : Fin p, ∑ a2 : Fin n, (Wg i a1 * v a1) * (Wg i a2 * v a2) := by
              refine Finset.sum_congr rfl fun a1 _ => ?_
              simp_rw [Finset.mul_sum, Finset.sum_mul]
              rw [Finset.sum_comm]
              refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun a2 _ => by ring
        _ = ∑ i : Fin p, ∑ a1 : Fin n, ∑ a2 : Fin n, (Wg i a1 * v a1) * (Wg i a2 * v a2) :=
              Finset.sum_comm
        _ = ∑ i : Fin p, (∑ a : Fin n, Wg i a * v a) ^ 2 := by
              refine Finset.sum_congr rfl fun i _ => ?_
              rw [sq, Finset.sum_mul]
              refine Finset.sum_congr rfl fun a1 _ => (Finset.mul_sum _ _ _).symm
    rw [heq]
    exact hg_op v
  have hg_dual : ∀ w : Fin p → ℝ,
      (∑ a : Fin n, (∑ i : Fin p, Wg i a * w i) ^ 2) ≤ lam_g * (∑ i : Fin p, (w i) ^ 2) :=
    transpose_op_norm_sq_le_of_gram_le Wg lam_g hlg hg_gram
  have hlhs_eq :
      (∑ i : Fin p, ∑ j : Fin p,
        z i * ((Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) * z j) =
      ∑ b : Fin n, ∑ a : Fin n, (∑ i : Fin p, Wg i a * (z i * Wu i b)) ^ 2 := by
    calc (∑ i : Fin p, ∑ j : Fin p,
          z i * ((Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) * z j)
        = ∑ i : Fin p, ∑ j : Fin p,
            z i * ((∑ a : Fin n, Wg i a * Wg j a) * (∑ b : Fin n, Wu i b * Wu j b)) * z j := by
            refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
            simp [Matrix.mul_apply, Matrix.transpose_apply]
      _ = ∑ i : Fin p, ∑ b : Fin n, ∑ j : Fin p, ∑ a : Fin n,
            (Wg i a * (z i * Wu i b)) * (Wg j a * (z j * Wu j b)) := by
            refine Finset.sum_congr rfl fun i _ => ?_
            rw [Finset.sum_comm]
            refine Finset.sum_congr rfl fun j _ => ?_
            have h1 : z i * ((∑ a : Fin n, Wg i a * Wg j a) * (∑ b : Fin n, Wu i b * Wu j b)) * z j =
                (∑ b : Fin n, Wu i b * Wu j b) * ((∑ a : Fin n, Wg i a * Wg j a) * (z i * z j)) := by ring
            rw [h1, Finset.sum_mul]
            refine Finset.sum_congr rfl fun b _ => ?_
            have h2 : (Wu i b * Wu j b) * ((∑ a : Fin n, Wg i a * Wg j a) * (z i * z j)) =
                (∑ a : Fin n, Wg i a * Wg j a) * (Wu i b * Wu j b * (z i * z j)) := by ring
            rw [h2, Finset.sum_mul]
            refine Finset.sum_congr rfl fun a _ => by ring
      _ = ∑ b : Fin n, ∑ i : Fin p, ∑ j : Fin p, ∑ a : Fin n,
            (Wg i a * (z i * Wu i b)) * (Wg j a * (z j * Wu j b)) := Finset.sum_comm
      _ = ∑ b : Fin n, ∑ a : Fin n, (∑ i : Fin p, Wg i a * (z i * Wu i b)) ^ 2 := by
            refine Finset.sum_congr rfl fun b _ => ?_
            calc (∑ i : Fin p, ∑ j : Fin p, ∑ a : Fin n,
                  (Wg i a * (z i * Wu i b)) * (Wg j a * (z j * Wu j b)))
                = ∑ i : Fin p, ∑ a : Fin n, ∑ j : Fin p,
                    (Wg i a * (z i * Wu i b)) * (Wg j a * (z j * Wu j b)) := by
                    refine Finset.sum_congr rfl fun i _ => Finset.sum_comm
              _ = ∑ a : Fin n, ∑ i : Fin p, ∑ j : Fin p,
                    (Wg i a * (z i * Wu i b)) * (Wg j a * (z j * Wu j b)) := Finset.sum_comm
              _ = ∑ a : Fin n, (∑ i : Fin p, Wg i a * (z i * Wu i b)) ^ 2 := by
                    refine Finset.sum_congr rfl fun a _ => ?_
                    rw [sq, Finset.sum_mul]
                    refine Finset.sum_congr rfl fun i _ => (Finset.mul_sum _ _ _).symm
  rw [hlhs_eq]
  calc (∑ b : Fin n, ∑ a : Fin n, (∑ i : Fin p, Wg i a * (z i * Wu i b)) ^ 2)
      ≤ ∑ b : Fin n, lam_g * (∑ i : Fin p, (z i * Wu i b) ^ 2) :=
        Finset.sum_le_sum fun b _ => hg_dual (fun i => z i * Wu i b)
    _ = lam_g * ∑ i : Fin p, (z i) ^ 2 * (∑ b : Fin n, (Wu i b) ^ 2) := by
        rw [← Finset.mul_sum, Finset.sum_comm]
        congr 1
        refine Finset.sum_congr rfl fun i _ => ?_
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun b _ => mul_pow (z i) (Wu i b) 2
    _ ≤ lam_g * ∑ i : Fin p, (z i) ^ 2 * M_u_sq := by
        refine mul_le_mul_of_nonneg_left ?_ hlg
        exact Finset.sum_le_sum fun i _ => mul_le_mul_of_nonneg_left (hu_row i) (sq_nonneg _)
    _ = (lam_g * M_u_sq) * (∑ i : Fin p, (z i) ^ 2) := by
        rw [← Finset.sum_mul]
        ring

end FirstOrderJacobianFoldingAndSchur

/-! ## Section 6: Huber-Capped `SiLU` Tubes, Pre-RMSNorm Damping & Normalized-Read Bridge -/

section HuberCappedTubesAndDamping

/-- Universal `Pre-RMSNorm` output saturation: for any `h ∈ ℝ^d`, `ε > 0`, and gain `|γ_j| ≤ Γ`,
the squared Euclidean norm of `RMSNorm_{γ,ε}(h)` never exceeds `d * Γ²`, independent of `‖h‖₂`. -/
theorem rmsnorm_weighted_output_saturation {d : ℕ}
    (h γ : Fin d → ℝ) (Γ ε : ℝ)
    (hε : 0 < ε) (_hΓ : 0 ≤ Γ) (hγ : ∀ j : Fin d, |γ j| ≤ Γ) :
    (∑ j : Fin d, (γ j * h j) ^ 2 * ((d : ℝ) / ((∑ i : Fin d, (h i) ^ 2) + (d : ℝ) * ε))) ≤
      (d : ℝ) * Γ ^ 2 := by
  by_cases hd0 : d = 0
  · subst hd0
    simp
  · have hd_pos : 0 < (d : ℝ) := Nat.cast_pos.mpr (Nat.pos_of_ne_zero hd0)
    set S := ∑ i : Fin d, (h i) ^ 2
    have hS_nn : 0 ≤ S := Finset.sum_nonneg fun _ _ => sq_nonneg _
    have hden_pos : 0 < S + (d : ℝ) * ε := by nlinarith
    have hratio_nn : 0 ≤ (d : ℝ) / (S + (d : ℝ) * ε) := div_nonneg hd_pos.le hden_pos.le
    have hsum_le : (∑ j : Fin d, (γ j * h j) ^ 2) ≤ Γ ^ 2 * S := by
      rw [Finset.mul_sum]
      refine Finset.sum_le_sum fun j _ => ?_
      rw [mul_pow]
      have hgj_sq : (γ j) ^ 2 ≤ Γ ^ 2 := by
        have hsq := pow_le_pow_left₀ (abs_nonneg (γ j)) (hγ j) 2
        rwa [sq_abs] at hsq
      exact mul_le_mul_of_nonneg_right hgj_sq (sq_nonneg (h j))
    rw [← Finset.sum_mul]
    calc (∑ j : Fin d, (γ j * h j) ^ 2) * ((d : ℝ) / (S + (d : ℝ) * ε))
        ≤ (Γ ^ 2 * S) * ((d : ℝ) / (S + (d : ℝ) * ε)) :=
          mul_le_mul_of_nonneg_right hsum_le hratio_nn
      _ ≤ (Γ ^ 2 * (S + (d : ℝ) * ε)) * ((d : ℝ) / (S + (d : ℝ) * ε)) := by
          refine mul_le_mul_of_nonneg_right ?_ hratio_nn
          exact mul_le_mul_of_nonneg_left (by nlinarith) (sq_nonneg Γ)
      _ = (d : ℝ) * Γ ^ 2 := by
          field_simp [hden_pos.ne']

theorem vecL2_smul_abs {d : ℕ} (c : ℝ) (v : Fin d → ℝ) :
    vecL2 (fun j => c * v j) = |c| * vecL2 v := by
  unfold vecL2
  have hsum : (∑ j : Fin d, (c * v j) ^ 2) = c ^ 2 * (∑ j : Fin d, (v j) ^ 2) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ => mul_pow c (v j) 2
  rw [hsum, Real.sqrt_mul (sq_nonneg c), Real.sqrt_sq_eq_abs]

theorem vecL2_neg {d : ℕ} (v : Fin d → ℝ) :
    vecL2 (fun j => -v j) = vecL2 v := by
  simpa using vecL2_smul_abs (-1 : ℝ) v

theorem abs_vecL2_sub_le {d : ℕ} (u v : Fin d → ℝ) :
    |vecL2 u - vecL2 v| ≤ vecL2 (fun j => u j - v j) := by
  have h1 : vecL2 u ≤ vecL2 (fun j => u j - v j) + vecL2 v := by
    have heq : u = fun j => (u j - v j) + v j := by ext j; ring
    calc vecL2 u
        = vecL2 (fun j => (u j - v j) + v j) := by rw [← heq]
      _ ≤ vecL2 (fun j => u j - v j) + vecL2 v := vecL2_add_le _ _
  have h2 : vecL2 v ≤ vecL2 (fun j => u j - v j) + vecL2 u := by
    have heq : v = fun j => (v j - u j) + u j := by ext j; ring
    have hneg : vecL2 (fun j => v j - u j) = vecL2 (fun j => u j - v j) := by
      have hsub : (fun j => v j - u j) = fun j => -(u j - v j) := by ext j; ring
      rw [hsub, vecL2_neg]
    calc vecL2 v
        = vecL2 (fun j => (v j - u j) + u j) := by rw [← heq]
      _ ≤ vecL2 (fun j => v j - u j) + vecL2 u := vecL2_add_le _ _
      _ = vecL2 (fun j => u j - v j) + vecL2 u := by rw [hneg]
  exact abs_le.mpr ⟨by linarith, by linarith⟩

/-- Inverse-norm sphere projection damping: projecting `h'` and `h` onto the unit sphere
contracts perturbations by `2 / ‖h‖₂`. -/
theorem unit_projection_inverse_norm_damping {d : ℕ}
    (h h' : Fin d → ℝ) (hh : 0 < vecL2 h) (hh' : 0 < vecL2 h') :
    vecL2 (fun j => h' j / vecL2 h' - h j / vecL2 h) ≤
      2 * vecL2 (fun j => h' j - h j) / vecL2 h := by
  have hdecomp : (fun j => h' j / vecL2 h' - h j / vecL2 h) =
      fun j => ((1 / vecL2 h) * (h' j - h j)) +
        (((vecL2 h - vecL2 h') / (vecL2 h * vecL2 h')) * h' j) := by
    ext j
    field_simp [hh.ne', hh'.ne']
    ring
  rw [hdecomp]
  have htri := vecL2_add_le
    (fun j => (1 / vecL2 h) * (h' j - h j))
    (fun j => ((vecL2 h - vecL2 h') / (vecL2 h * vecL2 h')) * h' j)
  rw [vecL2_smul_abs, vecL2_smul_abs] at htri
  have habs1 : |1 / vecL2 h| = 1 / vecL2 h := abs_of_pos (one_div_pos.mpr hh)
  have habs2 : |(vecL2 h - vecL2 h') / (vecL2 h * vecL2 h')| * vecL2 h' =
      |vecL2 h - vecL2 h'| / vecL2 h := by
    rw [abs_div, abs_of_pos (mul_pos hh hh')]
    field_simp [hh.ne', hh'.ne']
  rw [habs1, habs2] at htri
  have hrev : |vecL2 h - vecL2 h'| / vecL2 h ≤ vecL2 (fun j => h' j - h j) / vecL2 h := by
    rw [div_le_div_iff_of_pos_right hh]
    rw [abs_sub_comm]
    exact abs_vecL2_sub_le h' h
  calc vecL2 (fun j => (1 / vecL2 h) * (h' j - h j) +
          ((vecL2 h - vecL2 h') / (vecL2 h * vecL2 h')) * h' j)
      ≤ (1 / vecL2 h) * vecL2 (fun j => h' j - h j) + |vecL2 h - vecL2 h'| / vecL2 h := htri
    _ ≤ (1 / vecL2 h) * vecL2 (fun j => h' j - h j) + vecL2 (fun j => h' j - h j) / vecL2 h :=
        add_le_add_right hrev _
    _ = 2 * vecL2 (fun j => h' j - h j) / vecL2 h := by ring

/-- Multi-layer residual `Pre-RMSNorm` step bound: perturbation `e_ℓ = h'_ℓ - h_ℓ` advances via
`‖h'_{ℓ+1} - h_{ℓ+1}‖₂ ≤ (1 + 2 L_unit / ‖h_ℓ‖₂) ‖h'_ℓ - h_ℓ‖₂ + B_prune`. -/
theorem multilayer_rmsnorm_residual_step_bound {d : ℕ}
    (F_full F_kept : (Fin d → ℝ) → (Fin d → ℝ))
    (L_unit B_prune : ℝ) (hL : 0 ≤ L_unit)
    (hLip : ∀ u u' : Fin d → ℝ,
      vecL2 (fun j => F_kept u' j - F_kept u j) ≤ L_unit * vecL2 (fun j => u' j - u j))
    (hPrune : ∀ u' : Fin d → ℝ,
      vecL2 (fun j => F_kept u' j - F_full u' j) ≤ B_prune)
    (h h' : Fin d → ℝ) (hh : 0 < vecL2 h) (hh' : 0 < vecL2 h') :
    let u : Fin d → ℝ := fun j => h j / vecL2 h
    let u' : Fin d → ℝ := fun j => h' j / vecL2 h'
    vecL2 (fun j => (h' j + F_kept u' j) - (h j + F_full u j)) ≤
      (1 + 2 * L_unit / vecL2 h) * vecL2 (fun j => h' j - h j) + B_prune := by
  intro u u'
  have hsplit : (fun j => (h' j + F_kept u' j) - (h j + F_full u j)) =
      fun j => ((h' j - h j) + (F_kept u j - F_full u j)) + (F_kept u' j - F_kept u j) := by
    ext j; ring
  rw [hsplit]
  have ht1 := vecL2_add_le
    (fun j => (h' j - h j) + (F_kept u j - F_full u j))
    (fun j => F_kept u' j - F_kept u j)
  have ht2 := vecL2_add_le
    (fun j => h' j - h j)
    (fun j => F_kept u j - F_full u j)
  have h_prune_u := hPrune u
  have h_lip_u := (hLip u u').trans
    (mul_le_mul_of_nonneg_left (unit_projection_inverse_norm_damping h h' hh hh') hL)
  have hrew : (1 + 2 * L_unit / vecL2 h) * vecL2 (fun j => h' j - h j) =
      vecL2 (fun j => h' j - h j) + L_unit * (2 * vecL2 (fun j => h' j - h j) / vecL2 h) := by
    ring
  linarith

/-- Calculus-free global bound `|siluDerivReal z| ≤ 2` for all `z ∈ ℝ`. -/
theorem abs_siluDerivReal_le_two (z : ℝ) : |siluDerivReal z| ≤ 2 := by
  unfold siluDerivReal
  have hexp_pos : 0 < Real.exp (-z) := Real.exp_pos (-z)
  have hden_pos : 0 < 1 + Real.exp (-z) := by linarith
  have hden_sq_pos : 0 < (1 + Real.exp (-z)) ^ 2 := sq_pos_of_pos hden_pos
  rw [abs_div, abs_of_pos hden_sq_pos, div_le_iff₀ hden_sq_pos]
  let u : ℝ := Real.exp (-z)
  have hu_pos : 0 < u := hexp_pos
  have hu2_nn : 0 ≤ u ^ 2 := sq_nonneg u
  have h1u2 : 2 * (1 + u) ^ 2 = 2 + 4 * u + 2 * u ^ 2 := by ring
  change |1 + u + z * u| ≤ 2 * (1 + u) ^ 2
  rw [h1u2]
  rcases le_total 0 z with hz | hz
  · have hzu_nn : 0 ≤ z * u := mul_nonneg hz hu_pos.le
    have hnum_nn : 0 ≤ 1 + u + z * u := by linarith
    rw [abs_of_nonneg hnum_nn]
    have hz_exp : z * u ≤ 1 := by
      have h1 := Real.add_one_le_exp z
      have hmul := mul_le_mul_of_nonneg_right h1 hu_pos.le
      have hprod : Real.exp z * u = 1 := by
        dsimp [u]
        rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
      have hexpand : (z + 1) * u = z * u + u := by ring
      linarith
    linarith
  · have ht_le_exp : -z ≤ u := by
      have h1 := Real.add_one_le_exp (-z)
      dsimp [u]; linarith
    have hprod_le : (-z) * u ≤ u ^ 2 := by
      have h := mul_le_mul_of_nonneg_right ht_le_exp hu_pos.le
      have hsq : u * u = u ^ 2 := by ring
      linarith
    have hprod_nn : 0 ≤ (-z) * u := mul_nonneg (by linarith) hu_pos.le
    have hrew : z * u = -((-z) * u) := by ring
    exact abs_le.mpr ⟨by linarith, by linarith⟩

/-- Globally Huber-capped first-order `SiLU` remainder: for all `z₀, δ ∈ ℝ`,
`|silu(z₀ + δ) - silu(z₀) - silu'(z₀) δ| ≤ min ((1/2) δ², 4 |δ|)`. -/
theorem siluReal_huber_capped_first_order_remainder (z₀ δ : ℝ) :
    let siluD : ℝ → ℝ := fun z => (1 + Real.exp (-z) + z * Real.exp (-z)) / (1 + Real.exp (-z)) ^ 2
    |siluReal (z₀ + δ) - siluReal z₀ - siluD z₀ * δ| ≤ min ((1 / 2 : ℝ) * δ ^ 2) (4 * |δ|) := by
  intro siluD
  refine le_min ?_ ?_
  · have hquad := siluReal_quadratic_taylor_remainder z₀ (z₀ + δ)
    have hsub : z₀ + δ - z₀ = δ := by ring
    dsimp [siluD]
    rwa [hsub] at hquad
  · have hlip2 := siluReal_global_two_lipschitz (z₀ + δ) z₀
    have hsub : z₀ + δ - z₀ = δ := by ring
    rw [hsub] at hlip2
    have hD_eq : siluD z₀ = siluDerivReal z₀ := rfl
    rw [hD_eq]
    have hd2 : |siluDerivReal z₀ * δ| ≤ 2 * |δ| := by
      rw [abs_mul]
      exact mul_le_mul_of_nonneg_right (abs_siluDerivReal_le_two z₀) (abs_nonneg δ)
    calc |siluReal (z₀ + δ) - siluReal z₀ - siluDerivReal z₀ * δ|
        ≤ |siluReal (z₀ + δ) - siluReal z₀| + |siluDerivReal z₀ * δ| := abs_sub _ _
      _ ≤ 2 * |δ| + 2 * |δ| := add_le_add hlip2 hd2
      _ = 4 * |δ| := by ring

/-- Huber-capped multi-layer recurrence eliminates `r₀^{2^L}` blowup:
iterating `r ↦ A r + min((1/2) H r², C r)` across any depth `L` satisfies `r_L ≤ (A + C)^L * r₀`. -/
theorem huber_capped_recurrence_linear_growth_vs_quadratic_blowup
    (A H C : ℝ) (hA : 0 ≤ A) (hH : 0 ≤ H) (hC : 0 ≤ C) :
    let step : ℝ → ℝ := fun r => A * r + min ((1 / 2 : ℝ) * H * r ^ 2) (C * r)
    ∀ (L : ℕ) (r₀ : ℝ), 0 ≤ r₀ → Nat.iterate step L r₀ ≤ (A + C) ^ L * r₀ := by
  intro step L
  induction L with
  | zero =>
    intro r₀ _
    simp
  | succ m ih =>
    intro r₀ hr₀
    rw [Function.iterate_succ_apply']
    have hprev_le : Nat.iterate step m r₀ ≤ (A + C) ^ m * r₀ := ih r₀ hr₀
    have hprev_nn : 0 ≤ Nat.iterate step m r₀ := by
      clear hprev_le ih
      induction m with
      | zero => exact hr₀
      | succ j ihj =>
        rw [Function.iterate_succ_apply']
        dsimp [step]
        have hmin_nn : 0 ≤ min ((1 / 2 : ℝ) * H * (Nat.iterate step j r₀) ^ 2) (C * Nat.iterate step j r₀) :=
          le_min (by positivity) (mul_nonneg hC ihj)
        exact add_nonneg (mul_nonneg hA ihj) hmin_nn
    dsimp [step]
    have hmin_le : min ((1 / 2 : ℝ) * H * (Nat.iterate step m r₀) ^ 2) (C * Nat.iterate step m r₀) ≤
        C * Nat.iterate step m r₀ := min_le_right _ _
    calc A * Nat.iterate step m r₀ +
          min ((1 / 2 : ℝ) * H * (Nat.iterate step m r₀) ^ 2) (C * Nat.iterate step m r₀)
        ≤ (A + C) * Nat.iterate step m r₀ := by linarith
      _ ≤ (A + C) * ((A + C) ^ m * r₀) :=
          mul_le_mul_of_nonneg_left hprev_le (add_nonneg hA hC)
      _ = (A + C) ^ (m + 1) * r₀ := by ring

/-- General `Fin L` telescoped multi-block perturbation bound:
if `‖δ_{l+1} - J_l δ_l‖ ≤ ρ_l` across `l : Fin L` and `suffixOp k = J_{L-1} ∘ ⋯ ∘ J_k` has operator
bound `P k ≥ 0`, then `‖δ_L‖ ≤ P 0 ‖δ_0‖ + ∑_{l : Fin L} P (l + 1) ρ_l`. -/
theorem telescoped_huber_multiblock_tube_bound
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (L : ℕ) (J : Fin L → E →ₗ[ℝ] E) (δ : Fin (L + 1) → E) (ρ : Fin L → ℝ)
    (herr : ∀ l : Fin L, ‖δ l.succ - J l (δ l.castSucc)‖ ≤ ρ l) :
    let suffixOp : ℕ → (E →ₗ[ℝ] E) :=
      fun k => (List.ofFn (fun l : Fin L => J l)).drop k |>.foldr (fun f acc => acc.comp f) LinearMap.id
    ∀ (P : ℕ → ℝ),
      (∀ k, 0 ≤ P k) →
      (∀ k, ∀ v : E, ‖suffixOp k v‖ ≤ P k * ‖v‖) →
      ‖δ (Fin.last L)‖ ≤ P 0 * ‖δ 0‖ + ∑ l : Fin L, P (l.val + 1) * ρ l := by
  intro suffixOp P hP_nn hP
  have hdrop_step : ∀ (l : Fin L),
      suffixOp l.val = (suffixOp (l.val + 1)).comp (J l) := by
    intro l
    dsimp [suffixOp]
    have hlen : l.val < (List.ofFn (fun i : Fin L => J i)).length := by simp
    rw [List.drop_eq_getElem_cons hlen]
    simp
  have hsuff_L : suffixOp L = LinearMap.id := by
    dsimp [suffixOp]
    have hdrop_nil : (List.ofFn (fun l : Fin L => J l)).drop L = [] := by simp
    rw [hdrop_nil]
    rfl
  have hfilt_all : Finset.univ.filter (fun l : Fin L => l.val < L) = Finset.univ := by
    ext l; simp
  have hlast_eq : (⟨L, Nat.lt_succ_of_le (le_refl L)⟩ : Fin (L + 1)) = Fin.last L := rfl
  have htele : ∀ (m : ℕ) (hm : m ≤ L),
      suffixOp m (δ ⟨m, Nat.lt_succ_of_le hm⟩) =
        suffixOp 0 (δ 0) +
          ∑ l ∈ Finset.univ.filter (fun l : Fin L => l.val < m),
            suffixOp (l.val + 1) (δ l.succ - J l (δ l.castSucc)) := by
    intro m
    induction m with
    | zero =>
      intro _hm
      have hempty : Finset.univ.filter (fun l : Fin L => l.val < 0) = ∅ := by
        ext l; simp
      rw [hempty, Finset.sum_empty, add_zero]
      rfl
    | succ q ih =>
      intro hq1
      have hq_lt : q < L := Nat.lt_of_succ_le hq1
      let lq : Fin L := ⟨q, hq_lt⟩
      have hfilt_split :
          Finset.univ.filter (fun l : Fin L => l.val < q + 1) =
            insert lq (Finset.univ.filter (fun l : Fin L => l.val < q)) := by
        ext l
        simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_insert]
        constructor
        · intro hl
          rcases Nat.lt_succ_iff_lt_or_eq.mp hl with hlt | heq
          · exact Or.inr hlt
          · exact Or.inl (Fin.ext heq)
        · rintro (rfl | hlt)
          · exact Nat.lt_succ_self q
          · exact Nat.lt_succ_of_lt hlt
      have hnot_mem : lq ∉ Finset.univ.filter (fun l : Fin L => l.val < q) := by
        simp [lq]
      have hstep_q :
          suffixOp (q + 1) (δ ⟨q + 1, Nat.lt_succ_of_le hq1⟩) =
            suffixOp q (δ ⟨q, Nat.lt_succ_of_le hq_lt.le⟩) +
              suffixOp (lq.val + 1) (δ lq.succ - J lq (δ lq.castSucc)) := by
        have hsucc_eq : (⟨q + 1, Nat.lt_succ_of_le hq1⟩ : Fin (L + 1)) = lq.succ := rfl
        have hcast_eq : (⟨q, Nat.lt_succ_of_le hq_lt.le⟩ : Fin (L + 1)) = lq.castSucc := rfl
        have hq_val : q = lq.val := rfl
        rw [hsucc_eq, hcast_eq, hq_val, map_sub, hdrop_step lq, LinearMap.comp_apply]
        abel
      rw [hfilt_split, Finset.sum_insert hnot_mem, hstep_q, ih hq_lt.le]
      abel
  have hfinal := htele L (le_refl L)
  rw [hsuff_L, LinearMap.id_apply, hfilt_all, hlast_eq] at hfinal
  rw [hfinal]
  calc ‖suffixOp 0 (δ 0) +
        ∑ l : Fin L, suffixOp (l.val + 1) (δ l.succ - J l (δ l.castSucc))‖
      ≤ ‖suffixOp 0 (δ 0)‖ +
          ‖∑ l : Fin L, suffixOp (l.val + 1) (δ l.succ - J l (δ l.castSucc))‖ :=
        norm_add_le _ _
    _ ≤ P 0 * ‖δ 0‖ +
          ∑ l : Fin L, ‖suffixOp (l.val + 1) (δ l.succ - J l (δ l.castSucc))‖ :=
        add_le_add (hP 0 (δ 0)) (norm_sum_le _ _)
    _ ≤ P 0 * ‖δ 0‖ + ∑ l : Fin L, P (l.val + 1) * ρ l := by
        refine add_le_add (le_refl _) (Finset.sum_le_sum fun l _ => ?_)
        exact (hP (l.val + 1) _).trans
          (mul_le_mul_of_nonneg_left (herr l) (hP_nn (l.val + 1)))

/-- Two-stage second-order local Taylor tube composition: maps `B(h₀, r₀)` into
`B(h₂, L₂ r₁ + ½ H₂ r₁²)` with `r₁ = L₁ r₀ + ½ H₁ r₀²`. -/
theorem second_order_taylor_two_step_composition
    {E : Type*} [NormedAddCommGroup E]
    (F₁ F₂ : E → E) (h₀ h₁ h₂ : E)
    (r₀ L₁ H₁ L₂ H₂ : ℝ)
    (_hr₀ : 0 ≤ r₀) (hL₁ : 0 ≤ L₁) (hH₁ : 0 ≤ H₁) (hL₂ : 0 ≤ L₂) (hH₂ : 0 ≤ H₂)
    (ht₁ : ∀ h : E, ‖h - h₀‖ ≤ r₀ → ‖F₁ h - h₁‖ ≤ L₁ * ‖h - h₀‖ + (1 / 2 : ℝ) * H₁ * ‖h - h₀‖ ^ 2)
    (ht₂ : ∀ z : E, ‖z - h₁‖ ≤ L₁ * r₀ + (1 / 2 : ℝ) * H₁ * r₀ ^ 2 →
      ‖F₂ z - h₂‖ ≤ L₂ * ‖z - h₁‖ + (1 / 2 : ℝ) * H₂ * ‖z - h₁‖ ^ 2) :
    let r₁ := L₁ * r₀ + (1 / 2 : ℝ) * H₁ * r₀ ^ 2
    let r₂ := L₂ * r₁ + (1 / 2 : ℝ) * H₂ * r₁ ^ 2
    ∀ h : E, ‖h - h₀‖ ≤ r₀ → ‖F₂ (F₁ h) - h₂‖ ≤ r₂ := by
  intro r₁ r₂ h hh
  have hd_nn : 0 ≤ ‖h - h₀‖ := norm_nonneg _
  have hd_sq : ‖h - h₀‖ ^ 2 ≤ r₀ ^ 2 := pow_le_pow_left₀ hd_nn hh 2
  have hr₁_bound : ‖F₁ h - h₁‖ ≤ r₁ := by
    calc ‖F₁ h - h₁‖
        ≤ L₁ * ‖h - h₀‖ + (1 / 2 : ℝ) * H₁ * ‖h - h₀‖ ^ 2 := ht₁ h hh
      _ ≤ L₁ * r₀ + (1 / 2 : ℝ) * H₁ * r₀ ^ 2 := by
          refine add_le_add (mul_le_mul_of_nonneg_left hh hL₁) ?_
          exact mul_le_mul_of_nonneg_left hd_sq (by positivity)
  have hd1_nn : 0 ≤ ‖F₁ h - h₁‖ := norm_nonneg _
  have hd1_sq : ‖F₁ h - h₁‖ ^ 2 ≤ r₁ ^ 2 := pow_le_pow_left₀ hd1_nn hr₁_bound 2
  calc ‖F₂ (F₁ h) - h₂‖
      ≤ L₂ * ‖F₁ h - h₁‖ + (1 / 2 : ℝ) * H₂ * ‖F₁ h - h₁‖ ^ 2 := ht₂ (F₁ h) hr₁_bound
    _ ≤ L₂ * r₁ + (1 / 2 : ℝ) * H₂ * r₁ ^ 2 := by
        refine add_le_add (mul_le_mul_of_nonneg_left hr₁_bound hL₂) ?_
        exact mul_le_mul_of_nonneg_left hd1_sq (by positivity)

/-! ### Normalized-Readout Slice Envelope Bridge for Local Taylor Tubes -/

/-- Transverse ball radius `√(r² - (t - μ)²)`. -/
noncomputable def sliceRadius (r mu t : ℝ) : ℝ := Real.sqrt (r ^ 2 - (t - mu) ^ 2)

/-- Lower transverse norm bound `max(0, β - q)`. -/
noncomputable def sliceLower (beta q : ℝ) : ℝ := max 0 (beta - q)

/-- Upper transverse norm bound `β + q`. -/
noncomputable def sliceUpper (beta q : ℝ) : ℝ := beta + q

/-- Normalized linear readout score in `(t, s)` coordinates. -/
noncomputable def sliceScore (D eps A b t s : ℝ) : ℝ :=
  b + A * t / Real.sqrt (eps + (t ^ 2 + s ^ 2) / D)

/-- Exact minimizing transverse norm on a slice `t`. -/
noncomputable def sliceMinimizingNorm (beta q t : ℝ) : ℝ :=
  if 0 ≤ t then sliceUpper beta q else sliceLower beta q

/-- Exact 1D lower envelope for the normalized linear readout over the Euclidean ball. -/
noncomputable def sliceEnvelope (D eps A b r mu beta t : ℝ) : ℝ :=
  sliceScore D eps A b t (sliceMinimizingNorm beta (sliceRadius r mu t) t)

/-- Normalized linear readout `b + A ⟨e, x⟩ / √(ε + ‖x‖² / D)` in a real inner-product space. -/
noncomputable def normalizedRead {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b : ℝ) (e x : E) : ℝ :=
  b + A * inner ℝ e x / Real.sqrt (eps + ‖x‖ ^ 2 / D)

private theorem slice_scale_pos (D eps t s : ℝ) (hD : 0 < D) (he : 0 < eps) :
    0 < Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) := by
  apply Real.sqrt_pos.mpr
  have hn : 0 ≤ (t ^ 2 + s ^ 2) / D := div_nonneg (by positivity) hD.le
  linarith

private theorem slice_scale_mono (D eps t s z : ℝ) (hD : 0 < D)
    (hs : 0 ≤ s) (hz : s ≤ z) :
    Real.sqrt (eps + (t ^ 2 + s ^ 2) / D) ≤ Real.sqrt (eps + (t ^ 2 + z ^ 2) / D) := by
  apply Real.sqrt_le_sqrt
  apply add_le_add (le_refl eps)
  apply div_le_div_of_nonneg_right _ hD.le
  nlinarith

/-- Local Taylor tube bridge into exact normalized-readout ball certification:
composes upstream second-order center-Jacobian + Hessian tube propagation
`r_out = L₁ r₀ + ½ H₂ r₀²` directly with the exact 1D ball envelope to certify strict
normalized readout thresholds `c < normalizedRead D eps A b e (F h)` across `‖h - h₀‖ ≤ r₀`. -/
theorem local_taylor_tube_normalized_read_strict_certificate
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (F : E → E) (h₀ e v : E)
    (D eps A b r₀ L₁ H₂ mu c : ℝ)
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 ≤ A)
    (_hr₀ : 0 ≤ r₀) (hL₁ : 0 ≤ L₁) (hH₂ : 0 ≤ H₂)
    (he : ‖e‖ = 1) (hv : inner ℝ e v = 0)
    (htaylor : ∀ h : E, ‖h - h₀‖ ≤ r₀ →
      ‖F h - (mu • e + v)‖ ≤ L₁ * ‖h - h₀‖ + (1 / 2 : ℝ) * H₂ * ‖h - h₀‖ ^ 2)
    (henv : ∀ t : ℝ, (t - mu) ^ 2 ≤ (L₁ * r₀ + (1 / 2 : ℝ) * H₂ * r₀ ^ 2) ^ 2 →
      c < sliceEnvelope D eps A b (L₁ * r₀ + (1 / 2 : ℝ) * H₂ * r₀ ^ 2) mu ‖v‖ t) :
    ∀ h : E, ‖h - h₀‖ ≤ r₀ → c < normalizedRead D eps A b e (F h) := by
  let r_out : ℝ := L₁ * r₀ + (1 / 2 : ℝ) * H₂ * r₀ ^ 2
  intro h hh
  have hd_sq : ‖h - h₀‖ ^ 2 ≤ r₀ ^ 2 := pow_le_pow_left₀ (norm_nonneg _) hh 2
  have hFh : ‖F h - (mu • e + v)‖ ≤ r_out := by
    calc ‖F h - (mu • e + v)‖
        ≤ L₁ * ‖h - h₀‖ + (1 / 2 : ℝ) * H₂ * ‖h - h₀‖ ^ 2 := htaylor h hh
      _ ≤ L₁ * r₀ + (1 / 2 : ℝ) * H₂ * r₀ ^ 2 := by
          refine add_le_add (mul_le_mul_of_nonneg_left hh hL₁) ?_
          exact mul_le_mul_of_nonneg_left hd_sq (by positivity)
  have hFh_sq : ‖F h - (mu • e + v)‖ ^ 2 ≤ r_out ^ 2 :=
    pow_le_pow_left₀ (norm_nonneg _) hFh 2
  let x := F h
  let t := inner ℝ e x
  let w := x - t • e
  have hw : inner ℝ e w = 0 := by
    dsimp [w, t]
    rw [inner_sub_right, real_inner_smul_right, real_inner_self_eq_norm_sq, he]
    ring
  have hrep : t • e + w = x := by dsimp [w]; abel
  have horth : ∀ (z : E) (a : ℝ), inner ℝ e z = 0 → ‖a • e + z‖ ^ 2 = a ^ 2 + ‖z‖ ^ 2 := by
    intro z a hz
    rw [norm_add_sq_real, real_inner_smul_left, hz, norm_smul, Real.norm_eq_abs, he, mul_one, sq_abs]
    ring
  have hvw : inner ℝ e (w - v) = 0 := by rw [inner_sub_right, hw, hv, sub_self]
  have hsub_eq : x - (mu • e + v) = (t - mu) • e + (w - v) := by
    rw [← hrep, sub_smul]; abel
  have hball_orth : (t - mu) ^ 2 + ‖w - v‖ ^ 2 ≤ r_out ^ 2 := by
    rw [← horth (w - v) (t - mu) hvw, ← hsub_eq]
    exact hFh_sq
  have h1 : ‖w‖ - ‖v‖ ≤ ‖w - v‖ := norm_sub_norm_le w v
  have h2 : ‖v‖ - ‖w‖ ≤ ‖w - v‖ := by
    simpa only [norm_sub_rev v w] using norm_sub_norm_le v w
  have hsq_diff : (‖w‖ - ‖v‖) ^ 2 ≤ ‖w - v‖ ^ 2 := by nlinarith [norm_nonneg (w - v)]
  have hadm : (t - mu) ^ 2 + (‖w‖ - ‖v‖) ^ 2 ≤ r_out ^ 2 := by linarith
  have ht : (t - mu) ^ 2 ≤ r_out ^ 2 := by nlinarith [sq_nonneg (‖w‖ - ‖v‖)]
  have hq_nn : 0 ≤ sliceRadius r_out mu t := Real.sqrt_nonneg _
  have hq2 : (sliceRadius r_out mu t) ^ 2 = r_out ^ 2 - (t - mu) ^ 2 :=
    Real.sq_sqrt (sub_nonneg.mpr ht)
  have hlo : sliceLower ‖v‖ (sliceRadius r_out mu t) ≤ ‖w‖ :=
    max_le (norm_nonneg w) (by nlinarith [sq_nonneg (‖w‖ - ‖v‖ + sliceRadius r_out mu t)])
  have hhi : ‖w‖ ≤ sliceUpper ‖v‖ (sliceRadius r_out mu t) := by
    unfold sliceUpper
    nlinarith [sq_nonneg (‖w‖ - ‖v‖ - sliceRadius r_out mu t)]
  have hread_eq : normalizedRead D eps A b e x = sliceScore D eps A b t ‖w‖ := by
    unfold normalizedRead sliceScore
    rw [← hrep, inner_add_right, real_inner_smul_right, real_inner_self_eq_norm_sq, he, hw,
      horth w t hw]
    simp
  rw [show F h = x from rfl, hread_eq]
  have hlt := henv t ht
  refine lt_of_lt_of_le hlt ?_
  unfold sliceEnvelope sliceMinimizingNorm
  by_cases htn : 0 ≤ t
  · rw [if_pos htn]
    unfold sliceScore
    apply add_le_add (le_refl b)
    exact div_le_div_of_nonneg_left (mul_nonneg hA htn)
      (slice_scale_pos D eps t ‖w‖ hD heps)
      (slice_scale_mono D eps t ‖w‖ (sliceUpper ‖v‖ (sliceRadius r_out mu t)) hD (norm_nonneg w) hhi)
  · rw [if_neg htn]
    have ht_le : t ≤ 0 := le_of_not_ge htn
    have hp : 0 ≤ -(A * t) := neg_nonneg.mpr (mul_nonpos_of_nonneg_of_nonpos hA ht_le)
    have hdiv := div_le_div_of_nonneg_left hp
      (slice_scale_pos D eps t (sliceLower ‖v‖ (sliceRadius r_out mu t)) hD heps)
      (slice_scale_mono D eps t (sliceLower ‖v‖ (sliceRadius r_out mu t)) ‖w‖ hD
        (le_max_left _ _) hlo)
    simp only [neg_div] at hdiv
    unfold sliceScore
    linarith

end HuberCappedTubesAndDamping

end StandaloneProofs.MechanisticInterpretability.SwiGLUPruningWarrantyAndMultiBlockDirectionalTubes
