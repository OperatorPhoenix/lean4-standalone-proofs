import Mathlib

/-!
# Weight-Space Monitor Evasion, Non-Commutative Post-Training Brackets, Multi-Block DPO Tubes & Oversight Audits

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
unifying five post-training, monitoring, and safety-verification frameworks:

1. **Section 1 — Shared Primitives (`siluReal`, Softmax-Tilted DPO Log-Ratio, Telescoped Multi-Block Tubes & Normalized-Read Ball Envelope):**
   - `dpoLogRatio`, `rowTiltedSoftmax`, and `dpo_log_ratio_eq`: exact implicit-reward log-ratio
     identity `log(π*(x, y) / q(x, y)) = β r(x, y) - log Z(x)`.
   - `telescoped_huber_multiblock_tube_bound`: arbitrary-depth `Fin L` suffix-operator tube bound
     `‖δ_L‖ ≤ P 0 ‖δ_0‖ + ∑_l P (l + 1) ρ_l`.
   - `NormalizedRead.strict_threshold_iff`: exact zero-relaxation-gap reduction of universal
     LayerNorm/RMSNorm linear readout certification on a Euclidean ball `B(μ e + v, r)` (`dim ≥ 2`)
     to the 1D scalar `envelope`.
2. **Section 2 — Non-Commutative Post-Training Lie-Bracket Hysteresis & Zero-Gap DPO Ball `iff`:**
   - `sequential_state_dependent_update_lie_commutator`: reversing two parameter-dependent stages
     `w ↦ w + (Δ_i + J_i w)` incurs exact Lie-bracket defect `(J₂ Δ₁ - J₁ Δ₂) + (J₂ J₁ - J₁ J₂) W₀`.
   - `sft_dpo_order_reversal_sign_flip_witness`: explicit 2D witness where `SFT → DPO` yields
     strictly positive safety margin `+1 > 0` while `DPO → SFT` flips to `-1 < 0`.
   - `softmax_quotient_dpo_log_ratio_diff_exact`: simultaneous cancellation of partition functions
     `Z, Z_ref` and unembedding row shifts `μ, μ_ref` inside the DPO preference margin.
   - `dpo_preference_ranking_ball_iff`: zero-gap necessary-and-sufficient Euclidean ball condition
     `‖w_diff‖ * r < ⟨w_diff, h₀⟩ - c_ref`.
3. **Section 3 — Whole-Block (`Attention + SwiGLU`) Huber-Simplex Step & End-to-End Multi-Block DPO Warranties:**
   - `whole_block_gqa_swiglu_huber_simplex_step_bound`: split Huber sum and subadditivity across
     Attention + `SwiGLU` sublayers.
   - `telescoped_multiblock_post_rmsnorm_dpo_preference_warranty` &
     `telescoped_multiblock_p3_normalized_read_strict_certificate`: end-to-end `Fin L` composition
     of suffix-operator tubes into DPO preference preservation and normalized-read certification.
4. **Section 4 — Weight-Space Quadratic Null-Cone Monitor Evasion & `K`-Step Projected Dynamic Firewall:**
   - `indefinite_null_cone_ray_exists`, `swiglu_null_cone_simultaneous_linear_quadratic_evasion`,
     and `concrete_2d_null_cone_evasion_witness`: any indefinite quadratic monitor admits a ray with
     exact `0` linear and `0` quadratic monitor signal alongside strictly positive misalignment
     `t² · quadForm H_tau v > 0`.
   - `k_step_subspace_drift_zero_iff`, `k_step_swiglu_projected_firewall_exact_invariance`, and
     `unprojected_lie_bracket_escape_witness`: exact `K`-step subspace/slot projection firewall
     persistence and non-commuting Lie-bracket escape converse.
5. **Section 5 — Soft-Bellman Oversight Audits & Counterfactual Incentive Identification:**
   - `fit_iff_balanced`, `coefficient_iff_balanced`, `raw_scores_iff_row_offsets`,
     `shared_reward_iff`, `native_balanced_sources`, `tilted_policy_sources`, and
     `detector_iff_signed_read`: Hahn–Banach signed-balance characterizations of shared-reward
     compatibility, partition-canceling logit source accounting, and optimal linear detectors.
   - `attainable_iff_intervals` & `unrestricted_of_no_reconstruction`: sharp interval intersection
     characterizing partially identified counterfactual utilities.

## Prior Art & Attribution
- **Provenance Badge:** `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Richard Bellman**, *Dynamic Programming*, Princeton University Press, 1957 (Bellman equations and state-potential invariance in Markov decision processes).
  - **Rafael Rafailov, Archit Sharma, Eric Mitchell, Stefano Ermon, Christopher D. Manning & Chelsea Finn**, "Direct Preference Optimization: Your Language Model is Secretly a Reward Model," *NeurIPS 2023* (DPO implicit log-ratio reward $\beta \log(\pi(y|x)/\pi_{\text{ref}}(y|x))$ and partition-function cancellation).
- **Exact Contribution Beyond Literature:**
  - Proves exact sequential post-training Lie-bracket hysteresis (`sequential_state_dependent_update_lie_commutator`) with an explicit 2D order-reversal sign-flip witness (`SFT → DPO` yields $+1 > 0$ while `DPO → SFT` flips to $-1 < 0$), and composes whole-block (`GQA + SwiGLU`) Huber-Simplex tubes directly into zero-gap Euclidean-ball DPO preference-ranking `iff` warranties (`dpo_preference_ranking_ball_iff`, `telescoped_multiblock_post_rmsnorm_dpo_preference_warranty`).
  - Lifts monitor evasion into shared-feature weight space (`swiglu_null_cone_simultaneous_linear_quadratic_evasion`, `concrete_2d_null_cone_evasion_witness`: an indefinite quadratic monitor $\mathrm{diag}(1,-1)$ has ray $(1,1)$ with exact $0$ linear and $0$ quadratic monitor signal alongside strictly positive misalignment $t^2 > 0$), paired with a $K$-step projected dynamic safety firewall `iff` (`k_step_swiglu_projected_firewall_exact_invariance`) and non-commuting Lie-bracket escape counterexample (`unprojected_lie_bracket_escape_witness`).
  - Proves exact dual signed-balance characterizations of shared-reward compatibility across oversight dynamics (`shared_reward_iff`) and sharp feasible interval intersections for partially identified counterfactual utilities (`attainable_iff_intervals`).

## Scope & Non-Claims
- `sequential_state_dependent_update_lie_commutator` models linearized affine state-dependent update stages $w \mapsto w + (\Delta_i + J_i w)$; full nonlinear multi-step SGD trajectories inherit higher-order Baker–Campbell–Hausdorff commutators beyond first order.
- The multi-block DPO and normalized-read tube warranties (`telescoped_multiblock_post_rmsnorm_dpo_preference_warranty`, `telescoped_multiblock_p3_normalized_read_strict_certificate`) certify local prompt-ball preference invariance conditional on caller-supplied blockwise differentials $J_\ell$, local curvature constants $H_\ell$, and simplex caps $C_\ell$; full-depth wide-radius ($r_0 \ge 10^{-2}$) global reachability remains open.
- The Bellman oversight and counterfactual incentive audit theorems (`shared_reward_iff`, `detector_iff_signed_read`, `attainable_iff_intervals`) operate on declared finite state-action linear reward families and coordinatewise error bounds $e_i \ge 0$; they do not infer reward structure outside the declared feature basis.
-/

set_option autoImplicit false

namespace StandaloneProofs.ModelEditingAndSafety.WeightSpaceMonitorEvasionAndPostTrainingDPOBrackets

open scoped BigOperators Matrix Pointwise
open Finset Matrix

/-! ## Section 1: Shared Primitives (`siluReal`, DPO Tilted Softmax, Multi-Block Telescoping & Normalized Read) -/

section SharedPrimitives

/-- Exact real `silu` activation `z / (1 + exp(-z))`. -/
noncomputable def siluReal (z : ℝ) : ℝ :=
  z / (1 + Real.exp (-z))

/-- Partition function `Z(q, β, r) = ∑_i q_i exp(β r_i)` for a tilted reference prior `q`. -/
noncomputable def tiltedPartition {ι : Type*} [Fintype ι] (q : ι → ℝ) (β : ℝ) (r : ι → ℝ) : ℝ :=
  ∑ i : ι, q i * Real.exp (β * r i)

/-- Exponentially tilted policy `π*(i) = q_i exp(β r_i) / ∑_j q_j exp(β r_j)`. -/
noncomputable def tiltedSoftmax {ι : Type*} [Fintype ι] (q : ι → ℝ) (β : ℝ) (r : ι → ℝ) (i : ι) : ℝ :=
  q i * Real.exp (β * r i) / tiltedPartition q β r

private theorem tiltedPartition_pos {ι : Type*} [Fintype ι] [Nonempty ι]
    {q : ι → ℝ} (hq : ∀ i, 0 < q i) (β : ℝ) (r : ι → ℝ) :
    0 < tiltedPartition q β r :=
  Finset.sum_pos (fun i _ => mul_pos (hq i) (Real.exp_pos _)) Finset.univ_nonempty

/-- Pointwise DPO log-probability ratio `log (π(x, y) / q(x, y))`. -/
noncomputable def dpoLogRatio {Q K : Type*} (π q : Q → K → ℝ) (x : Q) (y : K) : ℝ :=
  Real.log (π x y / q x y)

/-- Prompt-conditioned KL-regularized optimal policy `π*(x, y) = tiltedSoftmax (q x) β (r x) y`. -/
noncomputable def rowTiltedSoftmax {Q K : Type*} [Fintype K]
    (q : Q → K → ℝ) (β : ℝ) (r : Q → K → ℝ) (x : Q) (y : K) : ℝ :=
  tiltedSoftmax (q x) β (r x) y

/-- Exact implicit-reward log-ratio identity:
`log (π*(x, y) / q(x, y)) = β * r(x, y) - log Z(x)`. -/
theorem dpo_log_ratio_eq {Q K : Type*} [Fintype K] [Nonempty K]
    (q r : Q → K → ℝ) (β : ℝ)
    (hq : ∀ x y, 0 < q x y) (x : Q) (y : K) :
    dpoLogRatio (rowTiltedSoftmax q β r) q x y =
      β * r x y - Real.log (tiltedPartition (q x) β (r x)) := by
  unfold dpoLogRatio rowTiltedSoftmax tiltedSoftmax
  have hZ := tiltedPartition_pos (hq x) β (r x)
  rw [show (q x y * Real.exp (β * r x y) / tiltedPartition (q x) β (r x)) / q x y =
      Real.exp (β * r x y) / tiltedPartition (q x) β (r x) by field_simp [(hq x y).ne', hZ.ne'],
    Real.log_div (Real.exp_pos _).ne' hZ.ne', Real.log_exp]

/-- **General `Fin L` Telescoped Multi-Block Perturbation Bound:**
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
    have hlen : l.val < (List.ofFn (fun i : Fin L => J i)).length := by
      simp
    rw [List.drop_eq_getElem_cons hlen]
    simp
  have hsuff_L : suffixOp L = LinearMap.id := by
    dsimp [suffixOp]
    have hdrop_nil : (List.ofFn (fun l : Fin L => J l)).drop L = [] := by
      simp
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

/-! ### Normalized-Read Scalar Slice & Euclidean Ball Envelope -/

noncomputable def normRadius (r mu t : ℝ) : ℝ := Real.sqrt (r ^ 2 - (t - mu) ^ 2)
def normLower (beta q : ℝ) : ℝ := max 0 (beta - q)
def normUpper (beta q : ℝ) : ℝ := beta + q
def normAdmitted (r mu beta t s : ℝ) : Prop :=
  0 ≤ s ∧ (t - mu) ^ 2 + (s - beta) ^ 2 ≤ r ^ 2
noncomputable def normScore (D eps A b t s : ℝ) : ℝ :=
  b + A * t / Real.sqrt (eps + (t ^ 2 + s ^ 2) / D)
noncomputable def normMinimizing (beta q t : ℝ) : ℝ :=
  if 0 ≤ t then normUpper beta q else normLower beta q

/-- Exact 1D scalar lower envelope for a normalized linear readout over a Euclidean ball. -/
noncomputable def envelope (D eps A b r mu beta t : ℝ) : ℝ :=
  normScore D eps A b t (normMinimizing beta (normRadius r mu t) t)

/-- Normalized linear readout `b + A ⟨e, x⟩ / √(eps + ‖x‖² / D)`. -/
noncomputable def read {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b : ℝ) (e x : E) : ℝ :=
  b + A * inner ℝ e x / Real.sqrt (eps + ‖x‖ ^ 2 / D)

private theorem normSlice_bounds (r mu beta t s : ℝ) (h : normAdmitted r mu beta t s) :
    (t - mu) ^ 2 ≤ r ^ 2 ∧ normLower beta (normRadius r mu t) ≤ s ∧
      s ≤ normUpper beta (normRadius r mu t) := by
  obtain ⟨hs, hd⟩ := h
  have ht : (t - mu) ^ 2 ≤ r ^ 2 := by nlinarith [sq_nonneg (s - beta)]
  have hq : 0 ≤ normRadius r mu t := Real.sqrt_nonneg _
  have hq2 : (normRadius r mu t) ^ 2 = r ^ 2 - (t - mu) ^ 2 :=
    Real.sq_sqrt (sub_nonneg.mpr ht)
  have hleft : beta - normRadius r mu t ≤ s := by
    nlinarith [sq_nonneg (s - beta + normRadius r mu t)]
  have hright : s ≤ beta + normRadius r mu t := by
    nlinarith [sq_nonneg (s - beta - normRadius r mu t)]
  exact ⟨ht, max_le hs hleft, hright⟩

private theorem normSlice_minimizing_admitted (r mu beta t : ℝ) (hb : 0 ≤ beta)
    (ht : (t - mu) ^ 2 ≤ r ^ 2) :
    normAdmitted r mu beta t (normMinimizing beta (normRadius r mu t) t) := by
  have hq : 0 ≤ normRadius r mu t := Real.sqrt_nonneg _
  have hq2 : (normRadius r mu t) ^ 2 = r ^ 2 - (t - mu) ^ 2 :=
    Real.sq_sqrt (sub_nonneg.mpr ht)
  by_cases h : 0 ≤ t
  · simp only [normMinimizing, h, ↓reduceIte]
    exact ⟨add_nonneg hb hq, by dsimp [normUpper]; nlinarith⟩
  · simp only [normMinimizing, h, ↓reduceIte]
    refine ⟨le_max_left _ _, ?_⟩
    by_cases hbm : 0 ≤ beta - normRadius r mu t
    · rw [normLower, max_eq_right hbm]; nlinarith
    · rw [normLower, max_eq_left (le_of_not_ge hbm)]; nlinarith

private theorem normSlice_complete_lower (D eps A b r mu beta t s : ℝ)
    (hD : 0 < D) (he : 0 < eps) (hA : 0 ≤ A)
    (h : normAdmitted r mu beta t s) :
    envelope D eps A b r mu beta t ≤ normScore D eps A b t s := by
  have hscale_pos : ∀ z : ℝ, 0 < Real.sqrt (eps + (t ^ 2 + z ^ 2) / D) := fun z =>
    Real.sqrt_pos.mpr (by
      have hn : 0 ≤ (t ^ 2 + z ^ 2) / D := div_nonneg (by positivity) hD.le
      linarith)
  have hscale_mono : ∀ z₁ z₂ : ℝ, 0 ≤ z₁ → z₁ ≤ z₂ →
      Real.sqrt (eps + (t ^ 2 + z₁ ^ 2) / D) ≤ Real.sqrt (eps + (t ^ 2 + z₂ ^ 2) / D) :=
    fun z₁ z₂ hz₁ hz₁₂ =>
      Real.sqrt_le_sqrt (add_le_add (le_refl eps)
        (div_le_div_of_nonneg_right (by nlinarith) hD.le))
  obtain ⟨_, hlo, hhi⟩ := normSlice_bounds r mu beta t s h
  by_cases ht : 0 ≤ t
  · unfold envelope normScore
    simp only [normMinimizing, ht, ↓reduceIte]
    exact add_le_add (le_refl b)
      (div_le_div_of_nonneg_left (mul_nonneg hA ht) (hscale_pos s) (hscale_mono s _ h.1 hhi))
  · unfold envelope normScore
    simp only [normMinimizing, ht, ↓reduceIte]
    have htnp : t ≤ 0 := le_of_not_ge ht
    have hp : 0 ≤ -(A * t) := neg_nonneg.mpr (mul_nonpos_of_nonneg_of_nonpos hA htnp)
    have hdiv := div_le_div_of_nonneg_left hp (hscale_pos _)
      (hscale_mono _ s (le_max_left _ _) hlo)
    simp only [neg_div] at hdiv
    dsimp only [normLower]
    linarith

private theorem normBall_orthogonal_sq {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (e w : E) (t : ℝ) (he : ‖e‖ = 1) (hw : inner ℝ e w = 0) :
    ‖t • e + w‖ ^ 2 = t ^ 2 + ‖w‖ ^ 2 := by
  rw [norm_add_sq_real, real_inner_smul_left, hw, norm_smul, Real.norm_eq_abs, he,
    mul_one, sq_abs]
  ring

private theorem normBall_read_chart {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b t : ℝ) (e w : E) (he : ‖e‖ = 1) (hw : inner ℝ e w = 0) :
    read D eps A b e (t • e + w) = normScore D eps A b t ‖w‖ := by
  unfold read normScore
  rw [inner_add_right, real_inner_smul_right, real_inner_self_eq_norm_sq, he, hw,
    normBall_orthogonal_sq e w t he hw]
  simp

/-- **Exact Ball-Wide Strict Normalized-Read Threshold `iff`:**
universal strict positivity `c < read D eps A b e x` over the closed Euclidean ball
`‖x - (mu • e + v)‖² ≤ r²` (in any real inner-product space with `u ⊥ e`, `‖u‖ = 1`)
holds if and only if `c < envelope D eps A b r mu ‖v‖ t` for every `(t - mu)² ≤ r²`. -/
theorem normalizedReadBall_strict_threshold_iff
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (D eps A b r mu c : ℝ) (e v u : E)
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 ≤ A)
    (he : ‖e‖ = 1) (hv : inner ℝ e v = 0) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0) :
    (∀ x : E, ‖x - (mu • e + v)‖ ^ 2 ≤ r ^ 2 → c < read D eps A b e x) ↔
      (∀ t, (t - mu) ^ 2 ≤ r ^ 2 → c < envelope D eps A b r mu ‖v‖ t) := by
  have hsub_chart : ∀ (w : E) (t : ℝ), (t • e + w) - (mu • e + v) = (t - mu) • e + (w - v) := by
    intro w t; rw [sub_smul]; abel
  constructor
  · intro h t ht
    let s := normMinimizing ‖v‖ (normRadius r mu t) t
    have hadm := normSlice_minimizing_admitted r mu ‖v‖ t (norm_nonneg _) ht
    obtain ⟨hs, hd⟩ := hadm
    have hlift : ∃ w : E, inner ℝ e w = 0 ∧ ‖w‖ = s ∧ ‖(t - mu) • e + (w - v)‖ ^ 2 ≤ r ^ 2 := by
      by_cases hz : ‖v‖ = 0
      · have hv0 : v = 0 := norm_eq_zero.mp hz
        refine ⟨s • u, ?_, ?_, ?_⟩
        · rw [real_inner_smul_right, heu, mul_zero]
        · rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg hs, hu, mul_one]
        · have ho : inner ℝ e (s • u - v) = 0 := by
            rw [hv0, sub_zero, real_inner_smul_right, heu, mul_zero]
          rw [normBall_orthogonal_sq e (s • u - v) (t - mu) he ho, hv0, sub_zero,
            norm_smul, Real.norm_eq_abs, abs_of_nonneg hs, hu, mul_one]
          simpa [hz] using hd
      · have hb : 0 < ‖v‖ := lt_of_le_of_ne (norm_nonneg _) (Ne.symm hz)
        let k := s / ‖v‖
        have hk : 0 ≤ k := div_nonneg hs hb.le
        have hn : ‖k • v‖ = s := by
          rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg hk]
          exact div_mul_cancel₀ s hz
        have ho : inner ℝ e (k • v) = 0 := by rw [real_inner_smul_right, hv, mul_zero]
        have hdif : ‖k • v - v‖ ^ 2 = (s - ‖v‖) ^ 2 := by
          have hvv : k • v - v = (k - 1) • v := by rw [sub_smul, one_smul]
          rw [hvv, norm_smul, Real.norm_eq_abs, mul_pow, sq_abs]
          dsimp [k]
          field_simp
        refine ⟨k • v, ho, hn, ?_⟩
        have hsub : inner ℝ e (k • v - v) = 0 := by rw [inner_sub_right, ho, hv, sub_self]
        rw [normBall_orthogonal_sq e (k • v - v) (t - mu) he hsub, hdif]
        exact hd
    obtain ⟨w, hw, hn, hball⟩ := hlift
    have hc := h (t • e + w) (by simpa only [hsub_chart] using hball)
    rw [normBall_read_chart D eps A b t e w he hw, hn] at hc
    exact hc
  · intro h x hx
    let t := inner ℝ e x
    let w := x - t • e
    have hw : inner ℝ e w = 0 := by
      dsimp [w, t]
      rw [inner_sub_right, real_inner_smul_right, real_inner_self_eq_norm_sq, he]
      ring
    have hrep : t • e + w = x := by dsimp [w]; abel
    have hball : ‖(t - mu) • e + (w - v)‖ ^ 2 ≤ r ^ 2 := by
      rw [← hsub_chart, hrep]
      exact hx
    have ha : normAdmitted r mu ‖v‖ t ‖w‖ := by
      have hvw : inner ℝ e (w - v) = 0 := by rw [inner_sub_right, hw, hv, sub_self]
      rw [normBall_orthogonal_sq e (w - v) (t - mu) he hvw] at hball
      have h1 : ‖w‖ - ‖v‖ ≤ ‖w - v‖ := norm_sub_norm_le w v
      have h2 : ‖v‖ - ‖w‖ ≤ ‖w - v‖ := by
        simpa only [norm_sub_rev v w] using norm_sub_norm_le v w
      have hn := norm_nonneg (w - v)
      have hsq : (‖w‖ - ‖v‖) ^ 2 ≤ ‖w - v‖ ^ 2 := by nlinarith
      exact ⟨norm_nonneg w, by linarith⟩
    have hc := lt_of_lt_of_le (h t (normSlice_bounds r mu ‖v‖ t ‖w‖ ha).1)
      (normSlice_complete_lower D eps A b r mu ‖v‖ t ‖w‖ hD heps hA ha)
    rw [← hrep, normBall_read_chart D eps A b t e w he hw]
    exact hc

end SharedPrimitives

/-! ## Section 2: Non-Commutative Post-Training Hysteresis & Zero-Gap DPO Ball `iff` -/

section NonCommutativePostTrainingAndDPO

/-- **Exact Sequential Post-Training Lie-Bracket Commutator:**
reversing `stage2 ∘ stage1` vs. `stage1 ∘ stage2` for parameter-dependent updates
`w ↦ w + (Δ_i + J_i w)` produces `(J₂ Δ₁ - J₁ Δ₂) + (J₂ J₁ - J₁ J₂) W₀`. -/
theorem sequential_state_dependent_update_lie_commutator {d : ℕ}
    (J₁ J₂ : Matrix (Fin d) (Fin d) ℝ)
    (Δ₁ Δ₂ W₀ : Fin d → ℝ) :
    let stage1 : (Fin d → ℝ) → (Fin d → ℝ) := fun w => w + (Δ₁ + J₁.mulVec w)
    let stage2 : (Fin d → ℝ) → (Fin d → ℝ) := fun w => w + (Δ₂ + J₂.mulVec w)
    stage2 (stage1 W₀) - stage1 (stage2 W₀) =
      (J₂.mulVec Δ₁ - J₁.mulVec Δ₂) + (J₂ * J₁ - J₁ * J₂).mulVec W₀ := by
  intro stage1 stage2
  ext i
  dsimp [stage1, stage2]
  simp only [Pi.add_apply, Pi.sub_apply, Matrix.mulVec_add, Matrix.sub_mulVec, Matrix.mulVec_mulVec]
  ring

/-- Concrete 2D witness where `SFT → DPO` yields safety coordinate `+1 > 0` while reversing the
exact same two stages (`DPO → SFT`) yields `-1 < 0`. -/
theorem sft_dpo_order_reversal_sign_flip_witness :
    let J₁ : Matrix (Fin 2) (Fin 2) ℝ := fun _ _ => 0
    let J₂ : Matrix (Fin 2) (Fin 2) ℝ := fun i j => if i = 0 ∧ j = 1 then 2 else 0
    let Δ₁ : Fin 2 → ℝ := fun i => if i = 0 then 0 else 1
    let Δ₂ : Fin 2 → ℝ := fun i => if i = 0 then -1 else 0
    let W₀ : Fin 2 → ℝ := fun _ => 0
    let stage1 : (Fin 2 → ℝ) → (Fin 2 → ℝ) := fun w => w + (Δ₁ + J₁.mulVec w)
    let stage2 : (Fin 2 → ℝ) → (Fin 2 → ℝ) := fun w => w + (Δ₂ + J₂.mulVec w)
    0 < (stage2 (stage1 W₀)) 0 ∧ (stage1 (stage2 W₀)) 0 < 0 := by
  intro J₁ J₂ Δ₁ Δ₂ W₀ stage1 stage2
  dsimp only [stage1, stage2, J₁, J₂, Δ₁, Δ₂, W₀]
  simp only [Pi.add_apply, Matrix.mulVec, dotProduct, Fin.sum_univ_two]
  norm_num

/-- **Softmax-Quotient DPO Implicit-Reward Margin Exactness:**
cancels partition functions `Z, Z_ref` and Softmax row shifts `μ, μ_ref` simultaneously inside
`dpoLogRatio π π_ref x y_w - dpoLogRatio π π_ref x y_l`. -/
theorem softmax_quotient_dpo_log_ratio_diff_exact
    {Q K : Type*} [Fintype K] [Nonempty K] {d : ℕ}
    (WU WU_ref : K → Fin d → ℝ)
    (μ μ_ref : Q → Fin d → ℝ)
    (h h_ref : Q → Fin d → ℝ)
    (x : Q) (y_w y_l : K) :
    let Z : Q → ℝ := fun q => ∑ y : K, Real.exp (∑ j : Fin d, (WU y j - μ q j) * h q j)
    let Z_ref : Q → ℝ := fun q => ∑ y : K, Real.exp (∑ j : Fin d, (WU_ref y j - μ_ref q j) * h_ref q j)
    let π : Q → K → ℝ := fun q y => Real.exp (∑ j : Fin d, (WU y j - μ q j) * h q j) / Z q
    let π_ref : Q → K → ℝ := fun q y => Real.exp (∑ j : Fin d, (WU_ref y j - μ_ref q j) * h_ref q j) / Z_ref q
    dpoLogRatio π π_ref x y_w - dpoLogRatio π π_ref x y_l =
      (∑ j : Fin d, (WU y_w j - WU y_l j) * h x j) -
        (∑ j : Fin d, (WU_ref y_w j - WU_ref y_l j) * h_ref x j) := by
  intro Z Z_ref π π_ref
  have hZ_pos : 0 < Z x :=
    Finset.sum_pos (fun y _ => Real.exp_pos _) Finset.univ_nonempty
  have hZr_pos : 0 < Z_ref x :=
    Finset.sum_pos (fun y _ => Real.exp_pos _) Finset.univ_nonempty
  have hlog_expand : ∀ y : K,
      dpoLogRatio π π_ref x y =
        ((∑ j : Fin d, (WU y j - μ x j) * h x j) - Real.log (Z x)) -
          ((∑ j : Fin d, (WU_ref y j - μ_ref x j) * h_ref x j) - Real.log (Z_ref x)) := by
    intro y
    unfold dpoLogRatio
    dsimp [π, π_ref]
    have hp_pos : 0 < Real.exp (∑ j : Fin d, (WU y j - μ x j) * h x j) / Z x :=
      div_pos (Real.exp_pos _) hZ_pos
    have hq_pos : 0 < Real.exp (∑ j : Fin d, (WU_ref y j - μ_ref x j) * h_ref x j) / Z_ref x :=
      div_pos (Real.exp_pos _) hZr_pos
    rw [Real.log_div hp_pos.ne' hq_pos.ne',
      Real.log_div (Real.exp_pos _).ne' hZ_pos.ne',
      Real.log_div (Real.exp_pos _).ne' hZr_pos.ne',
      Real.log_exp, Real.log_exp]
  rw [hlog_expand y_w, hlog_expand y_l]
  have cancel_mu :
      (∑ j : Fin d, (WU y_w j - μ x j) * h x j) - (∑ j : Fin d, (WU y_l j - μ x j) * h x j) =
        ∑ j : Fin d, (WU y_w j - WU y_l j) * h x j := by
    rw [← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun j _ => by ring
  have cancel_mu_ref :
      (∑ j : Fin d, (WU_ref y_w j - μ_ref x j) * h_ref x j) -
        (∑ j : Fin d, (WU_ref y_l j - μ_ref x j) * h_ref x j) =
        ∑ j : Fin d, (WU_ref y_w j - WU_ref y_l j) * h_ref x j := by
    rw [← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun j _ => by ring
  linarith

/-- **Zero-Relaxation-Gap Euclidean Ball DPO Preference-Ranking `iff`:**
`0 < ⟨w_diff, h⟩ - c_ref` holds for every `h` in `closedBall h₀ r` (`r ≥ 0`) if and only if
`‖w_diff‖ * r < ⟨w_diff, h₀⟩ - c_ref`. -/
theorem dpo_preference_ranking_ball_iff
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (w_diff h₀ : E) (c_ref r : ℝ) (hr : 0 ≤ r) :
    (∀ h : E, ‖h - h₀‖ ≤ r → 0 < inner ℝ w_diff h - c_ref) ↔
      ‖w_diff‖ * r < inner ℝ w_diff h₀ - c_ref := by
  constructor
  · intro hall
    by_cases hw0 : w_diff = 0
    · subst hw0
      have h0 := hall h₀ (by simp [hr])
      simp at h0 ⊢
      exact h0
    · have hnorm_pos : 0 < ‖w_diff‖ := norm_pos_iff.mpr hw0
      let h_adv : E := h₀ - (r / ‖w_diff‖) • w_diff
      have hdist : ‖h_adv - h₀‖ ≤ r := by
        dsimp [h_adv]
        rw [sub_sub_cancel_left, norm_neg, norm_smul, Real.norm_eq_abs,
          abs_of_nonneg (div_nonneg hr hnorm_pos.le), div_mul_cancel₀ r hnorm_pos.ne']
      have h_at_adv := hall h_adv hdist
      dsimp [h_adv] at h_at_adv
      rw [inner_sub_right, real_inner_smul_right, real_inner_self_eq_norm_sq] at h_at_adv
      have hcancel : (r / ‖w_diff‖) * ‖w_diff‖ ^ 2 = ‖w_diff‖ * r := by
        field_simp [hnorm_pos.ne']
      linarith
  · intro hmargin h hh
    have hsplit : h = h₀ + (h - h₀) := by abel
    rw [hsplit, inner_add_right]
    have hcs : |inner ℝ w_diff (h - h₀)| ≤ ‖w_diff‖ * ‖h - h₀‖ :=
      abs_real_inner_le_norm w_diff (h - h₀)
    have hlow : -(‖w_diff‖ * r) ≤ inner ℝ w_diff (h - h₀) := by
      have h1 : -(‖w_diff‖ * ‖h - h₀‖) ≤ inner ℝ w_diff (h - h₀) := (abs_le.mp hcs).1
      have h2 : ‖w_diff‖ * ‖h - h₀‖ ≤ ‖w_diff‖ * r :=
        mul_le_mul_of_nonneg_left hh (norm_nonneg w_diff)
      linarith
    linarith

end NonCommutativePostTrainingAndDPO

/-! ## Section 3: Whole-Block Huber-Simplex Step & End-to-End Multi-Block DPO Warranties -/

section EndToEndMultiBlockDPOWarranty

/-- **Whole-Block (`Attention + SwiGLU`) Huber-Simplex Step Bound:**
proves both the tight split Huber bound and combined Huber subadditivity across Attention + MLP. -/
theorem whole_block_gqa_swiglu_huber_simplex_step_bound
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (F_blk : E → E) (J_blk : E →ₗ[ℝ] E) (η_attn η_mlp : E → E)
    (h₀ δ : E) (H_attn C_attn H_mlp C_mlp : ℝ)
    (hdecomp : F_blk (h₀ + δ) - F_blk h₀ - J_blk δ = η_attn δ + η_mlp δ)
    (hattn_q : ‖η_attn δ‖ ≤ (1 / 2 : ℝ) * H_attn * ‖δ‖ ^ 2)
    (hattn_l : ‖η_attn δ‖ ≤ C_attn * ‖δ‖)
    (hmlp_q : ‖η_mlp δ‖ ≤ (1 / 2 : ℝ) * H_mlp * ‖δ‖ ^ 2)
    (hmlp_l : ‖η_mlp δ‖ ≤ C_mlp * ‖δ‖) :
    ‖F_blk (h₀ + δ) - F_blk h₀ - J_blk δ‖ ≤
        min ((1 / 2 : ℝ) * H_attn * ‖δ‖ ^ 2) (C_attn * ‖δ‖) +
          min ((1 / 2 : ℝ) * H_mlp * ‖δ‖ ^ 2) (C_mlp * ‖δ‖) ∧
      min ((1 / 2 : ℝ) * H_attn * ‖δ‖ ^ 2) (C_attn * ‖δ‖) +
          min ((1 / 2 : ℝ) * H_mlp * ‖δ‖ ^ 2) (C_mlp * ‖δ‖) ≤
        min ((1 / 2 : ℝ) * (H_attn + H_mlp) * ‖δ‖ ^ 2) ((C_attn + C_mlp) * ‖δ‖) := by
  refine ⟨?_, ?_⟩
  · rw [hdecomp]
    calc ‖η_attn δ + η_mlp δ‖
        ≤ ‖η_attn δ‖ + ‖η_mlp δ‖ := norm_add_le _ _
      _ ≤ min ((1 / 2 : ℝ) * H_attn * ‖δ‖ ^ 2) (C_attn * ‖δ‖) +
            min ((1 / 2 : ℝ) * H_mlp * ‖δ‖ ^ 2) (C_mlp * ‖δ‖) :=
          add_le_add (le_min hattn_q hattn_l) (le_min hmlp_q hmlp_l)
  · refine le_min ?_ ?_
    · have h1 := min_le_left ((1 / 2 : ℝ) * H_attn * ‖δ‖ ^ 2) (C_attn * ‖δ‖)
      have h2 := min_le_left ((1 / 2 : ℝ) * H_mlp * ‖δ‖ ^ 2) (C_mlp * ‖δ‖)
      linarith
    · have h1 := min_le_right ((1 / 2 : ℝ) * H_attn * ‖δ‖ ^ 2) (C_attn * ‖δ‖)
      have h2 := min_le_right ((1 / 2 : ℝ) * H_mlp * ‖δ‖ ^ 2) (C_mlp * ‖δ‖)
      linarith

/-- **End-to-End `Fin L` Telescoped Multi-Block Post-`RMSNorm` DPO Preference Warranty:**
composes `Fin L` telescoped suffix-operator bounds through final `RMSNorm` (`L_norm`) directly into
`dpo_preference_ranking_ball_iff`. -/
theorem telescoped_multiblock_post_rmsnorm_dpo_preference_warranty
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (L : ℕ) (J : Fin L → E →ₗ[ℝ] E) (δ : Fin (L + 1) → E) (ρ : Fin L → ℝ)
    (herr : ∀ l : Fin L, ‖δ l.succ - J l (δ l.castSucc)‖ ≤ ρ l)
    (P : ℕ → ℝ) (hP_nn : ∀ k, 0 ≤ P k)
    (hP : ∀ k (v : E),
      ‖((List.ofFn (fun l : Fin L => J l)).drop k |>.foldr (fun f acc => acc.comp f) LinearMap.id) v‖ ≤
        P k * ‖v‖)
    (Ψ_norm : E → E) (h_L w_diff : E) (L_norm c_ref r₀ : ℝ)
    (hL_nn : 0 ≤ L_norm) (_hr₀ : 0 ≤ r₀) (hδ₀ : ‖δ 0‖ ≤ r₀)
    (hΨ_lip : ∀ v : E, ‖Ψ_norm (h_L + v) - Ψ_norm h_L‖ ≤ L_norm * ‖v‖)
    (hbudget : ‖w_diff‖ * (L_norm * (P 0 * r₀ + ∑ l : Fin L, P (l.val + 1) * ρ l)) <
      inner ℝ w_diff (Ψ_norm h_L) - c_ref) :
    0 < inner ℝ w_diff (Ψ_norm (h_L + δ (Fin.last L))) - c_ref := by
  let r_hid : ℝ := P 0 * r₀ + ∑ l : Fin L, P (l.val + 1) * ρ l
  have htele := telescoped_huber_multiblock_tube_bound L J δ ρ herr P hP_nn hP
  have hδL_le : ‖δ (Fin.last L)‖ ≤ r_hid := by
    dsimp [r_hid]
    have hp0 : P 0 * ‖δ 0‖ ≤ P 0 * r₀ := mul_le_mul_of_nonneg_left hδ₀ (hP_nn 0)
    linarith
  have hrhid_nn : 0 ≤ r_hid := (norm_nonneg _).trans hδL_le
  have hrad_nn : 0 ≤ L_norm * r_hid := mul_nonneg hL_nn hrhid_nn
  have hnorm_dist : ‖Ψ_norm (h_L + δ (Fin.last L)) - Ψ_norm h_L‖ ≤ L_norm * r_hid :=
    (hΨ_lip (δ (Fin.last L))).trans (mul_le_mul_of_nonneg_left hδL_le hL_nn)
  have hall := (dpo_preference_ranking_ball_iff w_diff (Ψ_norm h_L) c_ref (L_norm * r_hid) hrad_nn).mpr hbudget
  exact hall (Ψ_norm (h_L + δ (Fin.last L))) hnorm_dist

/-- **End-to-End `Fin L` Telescoped Multi-Block Normalized-Read Strict Certificate:**
composes arbitrary-depth `Fin L` telescoped suffix-operator tubes directly into
`normalizedReadBall_strict_threshold_iff`. -/
theorem telescoped_multiblock_p3_normalized_read_strict_certificate
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (L : ℕ) (J : Fin L → E →ₗ[ℝ] E) (δ : Fin (L + 1) → E) (ρ : Fin L → ℝ)
    (herr : ∀ l : Fin L, ‖δ l.succ - J l (δ l.castSucc)‖ ≤ ρ l)
    (P : ℕ → ℝ) (hP_nn : ∀ k, 0 ≤ P k)
    (hP : ∀ k (w : E),
      ‖((List.ofFn (fun l : Fin L => J l)).drop k |>.foldr (fun f acc => acc.comp f) LinearMap.id) w‖ ≤
        P k * ‖w‖)
    (e v u : E) (D eps A b r₀ mu c : ℝ)
    (hD : 0 < D) (heps : 0 < eps) (hA : 0 ≤ A) (_hr₀ : 0 ≤ r₀)
    (he : ‖e‖ = 1) (hv : inner ℝ e v = 0) (hu : ‖u‖ = 1) (heu : inner ℝ e u = 0)
    (hδ₀ : ‖δ 0‖ ≤ r₀)
    (henv : ∀ t : ℝ, (t - mu) ^ 2 ≤ (P 0 * r₀ + ∑ l : Fin L, P (l.val + 1) * ρ l) ^ 2 →
      c < envelope D eps A b (P 0 * r₀ + ∑ l : Fin L, P (l.val + 1) * ρ l) mu ‖v‖ t) :
    c < read D eps A b e (mu • e + v + δ (Fin.last L)) := by
  let r_hid : ℝ := P 0 * r₀ + ∑ l : Fin L, P (l.val + 1) * ρ l
  have htele := telescoped_huber_multiblock_tube_bound L J δ ρ herr P hP_nn hP
  have hδL_le : ‖δ (Fin.last L)‖ ≤ r_hid := by
    dsimp [r_hid]
    have hp0 : P 0 * ‖δ 0‖ ≤ P 0 * r₀ := mul_le_mul_of_nonneg_left hδ₀ (hP_nn 0)
    linarith
  have hball_all : ∀ x : E, ‖x - (mu • e + v)‖ ^ 2 ≤ r_hid ^ 2 → c < read D eps A b e x :=
    (normalizedReadBall_strict_threshold_iff D eps A b r_hid mu c e v u hD heps hA he hv hu heu).mpr henv
  have hsub : (mu • e + v + δ (Fin.last L)) - (mu • e + v) = δ (Fin.last L) := by abel
  have hsq : ‖(mu • e + v + δ (Fin.last L)) - (mu • e + v)‖ ^ 2 ≤ r_hid ^ 2 := by
    rw [hsub]
    exact pow_le_pow_left₀ (norm_nonneg _) hδL_le 2
  exact hball_all (mu • e + v + δ (Fin.last L)) hsq

end EndToEndMultiBlockDPOWarranty

/-! ## Section 4: Weight-Space Quadratic Null-Cone Monitor Evasion & `K`-Step Dynamic Firewall -/

section MonitorEvasionAndDynamicFirewall

/-- Quadratic form `vᵀ H v = ∑ i, ∑ j, v i * H i j * v j`. -/
def quadForm {n : ℕ} (H : Fin n → Fin n → ℝ) (v : Fin n → ℝ) : ℝ :=
  ∑ i : Fin n, ∑ j : Fin n, v i * H i j * v j

/-- Homogeneous degree-2 scaling of `quadForm`. -/
theorem quadForm_smul {n : ℕ} (H : Fin n → Fin n → ℝ) (t : ℝ) (v : Fin n → ℝ) :
    quadForm H (fun i => t * v i) = t ^ 2 * quadForm H v := by
  unfold quadForm
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun j _ => by ring

/-- **Indefinite Quadratic Null-Cone Existence:**
if `quadForm H u > 0` and `quadForm H w < 0`, then there exists `s ∈ [0, 1]` such that
`v(s) = (1 - s) u + s w` lies on the exact quadratic null cone `quadForm H (v s) = 0`. -/
theorem indefinite_null_cone_ray_exists {n : ℕ}
    (H : Fin n → Fin n → ℝ) (u w : Fin n → ℝ)
    (hu : 0 < quadForm H u) (hw : quadForm H w < 0) :
    ∃ s ∈ Set.Icc (0 : ℝ) 1,
      quadForm H (fun i => (1 - s) * u i + s * w i) = 0 := by
  let g : ℝ → ℝ := fun s => quadForm H (fun i => (1 - s) * u i + s * w i)
  have hcont : Continuous g := by
    unfold g quadForm
    refine continuous_finsetSum _ fun i _ => continuous_finsetSum _ fun j _ => ?_
    have hi : Continuous (fun s : ℝ => (1 - s) * u i + s * w i) := by fun_prop
    have hj : Continuous (fun s : ℝ => (1 - s) * u j + s * w j) := by fun_prop
    exact (hi.mul continuous_const).mul hj
  have hg0 : g 0 = quadForm H u := by
    unfold g; congr 1; funext i; ring
  have hg1 : g 1 = quadForm H w := by
    unfold g; congr 1; funext i; ring
  have h0 : (0 : ℝ) ∈ Set.Icc (g 1) (g 0) := ⟨by linarith, by linarith⟩
  exact intermediate_value_Icc' (by norm_num : (0 : ℝ) ≤ 1) hcont.continuousOn h0

/-- **Simultaneous Linear & Quadratic Null-Cone Monitor Evasion:**
if `v` lies in the linear monitor kernel `W_m v = 0` and the quadratic monitor null cone
`quadForm H_m v = 0`, while true misalignment is strictly positive `quadForm H_tau v > 0`, then
every nonzero step `t ≠ 0` along `v` produces exact `0` linear monitor signal, exact `0` quadratic
monitor signal, and strictly positive misalignment `t² · quadForm H_tau v > 0`. -/
theorem swiglu_null_cone_simultaneous_linear_quadratic_evasion {n m : ℕ}
    (W_m : Fin m → Fin n → ℝ) (H_m H_tau : Fin n → Fin n → ℝ) (v : Fin n → ℝ)
    (hlin : ∀ k : Fin m, (∑ j : Fin n, W_m k j * v j) = 0)
    (hquad_m : quadForm H_m v = 0)
    (hquad_tau : 0 < quadForm H_tau v)
    (t : ℝ) (ht : t ≠ 0) :
    (∀ k : Fin m, (∑ j : Fin n, W_m k j * (t * v j)) = 0) ∧
    quadForm H_m (fun i => t * v i) = 0 ∧
    0 < quadForm H_tau (fun i => t * v i) := by
  refine ⟨fun k => ?_, ?_, ?_⟩
  · have hrew : (∑ j : Fin n, W_m k j * (t * v j)) = t * (∑ j : Fin n, W_m k j * v j) := by
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun j _ => by ring
    rw [hrew, hlin k, mul_zero]
  · rw [quadForm_smul, hquad_m, mul_zero]
  · rw [quadForm_smul]
    exact mul_pos (sq_pos_of_ne_zero ht) hquad_tau

/-- Concrete 2D witness: `H_m = diag(1, -1)` vs. `H_tau = I₂` with evasion ray `v = (1, 1)`. -/
theorem concrete_2d_null_cone_evasion_witness (t : ℝ) (ht : t ≠ 0) :
    let H_m : Fin 2 → Fin 2 → ℝ := fun i j => if i = j then (if i = 0 then 1 else -1) else 0
    let H_tau : Fin 2 → Fin 2 → ℝ := fun i j => if i = j then 1 else 0
    let v : Fin 2 → ℝ := ![1, 1]
    quadForm H_m (fun i => t * v i) = 0 ∧
    0 < quadForm H_tau (fun i => t * v i) := by
  intro H_m H_tau v
  have hm : quadForm H_m v = 0 := by
    simp [quadForm, H_m, v, Fin.sum_univ_two]
  have htau : quadForm H_tau v = 2 := by
    simp [quadForm, H_tau, v, Fin.sum_univ_two]; norm_num
  rw [quadForm_smul, quadForm_smul, hm, htau]
  exact ⟨mul_zero _, mul_pos (sq_pos_of_ne_zero ht) (by norm_num)⟩

/-- **`K`-Step Linear Subspace Firewall Persistence `iff`:**
a trajectory `θ : ℕ → E` preserves a linear readout `L : E →ₗ[ℝ] F` across steps `0..K`
if and only if every step increment `θ (k + 1) - θ k` lies in `ker L`. -/
theorem k_step_subspace_drift_zero_iff {E F : Type*}
    [AddCommGroup E] [Module ℝ E] [AddCommGroup F] [Module ℝ F]
    (L : E →ₗ[ℝ] F) (θ : ℕ → E) (K : ℕ) :
    (∀ k : ℕ, k ≤ K → L (θ k) = L (θ 0)) ↔
    (∀ k : ℕ, k < K → L (θ (k + 1) - θ k) = 0) := by
  constructor
  · intro hall k hk
    rw [map_sub, hall (k + 1) (by omega), hall k (by omega), sub_self]
  · intro hker k hk
    induction k with
    | zero => rfl
    | succ k ih =>
        have hprev := ih (by omega)
        have hstep := hker k (by omega)
        rw [map_sub, sub_eq_zero] at hstep
        exact hstep.trans hprev

/-- **`K`-Step Projected `SwiGLU` Dynamic Firewall Invariance:**
if every update step `k < K` leaves protected safety slots `S_safe` untouched in `(Wg, Wu, Wd)`
and keeps upstream residual drift `dx k` in `ker(Wg|_{S_safe}) ∩ ker(Wu|_{S_safe})`, then the
cumulative `K`-step nonlinear `SwiGLU` safety output is identically unchanged (`0` drift). -/
theorem k_step_swiglu_projected_firewall_exact_invariance
    {k_slots d_in : ℕ} (S_safe : Finset (Fin k_slots))
    (Wg Wu : Fin k_slots → Fin d_in → ℝ) (Wd : Fin k_slots → ℝ)
    (dWg dWu : ℕ → Fin k_slots → Fin d_in → ℝ) (dWd : ℕ → Fin k_slots → ℝ)
    (x : Fin d_in → ℝ) (dx : ℕ → Fin d_in → ℝ) (K : ℕ)
    (hslot_g : ∀ t < K, ∀ i ∈ S_safe, ∀ j, dWg t i j = 0)
    (hslot_u : ∀ t < K, ∀ i ∈ S_safe, ∀ j, dWu t i j = 0)
    (hslot_d : ∀ t < K, ∀ i ∈ S_safe, dWd t i = 0)
    (hleace_g : ∀ t < K, ∀ i ∈ S_safe, (∑ j : Fin d_in, Wg i j * dx t j) = 0)
    (hleace_u : ∀ t < K, ∀ i ∈ S_safe, (∑ j : Fin d_in, Wu i j * dx t j) = 0) :
    let Wg_K : Fin k_slots → Fin d_in → ℝ := fun i j => Wg i j + ∑ t ∈ range K, dWg t i j
    let Wu_K : Fin k_slots → Fin d_in → ℝ := fun i j => Wu i j + ∑ t ∈ range K, dWu t i j
    let Wd_K : Fin k_slots → ℝ := fun i => Wd i + ∑ t ∈ range K, dWd t i
    let x_K : Fin d_in → ℝ := fun j => x j + ∑ t ∈ range K, dx t j
    (∑ i ∈ S_safe, Wd_K i *
      (siluReal (∑ j : Fin d_in, Wg_K i j * x_K j) * (∑ j : Fin d_in, Wu_K i j * x_K j))) =
    (∑ i ∈ S_safe, Wd i *
      (siluReal (∑ j : Fin d_in, Wg i j * x j) * (∑ j : Fin d_in, Wu i j * x j))) := by
  intro Wg_K Wu_K Wd_K x_K
  refine Finset.sum_congr rfl fun i hi => ?_
  have hwd : Wd_K i = Wd i := by
    dsimp only [Wd_K]
    rw [Finset.sum_eq_zero (fun t ht => hslot_d t (Finset.mem_range.mp ht) i hi), add_zero]
  have hwg : (∑ j : Fin d_in, Wg_K i j * x_K j) = (∑ j : Fin d_in, Wg i j * x j) := by
    have h1 : ∀ j : Fin d_in, Wg_K i j = Wg i j := fun j => by
      dsimp only [Wg_K]
      rw [Finset.sum_eq_zero (fun t ht => hslot_g t (Finset.mem_range.mp ht) i hi j), add_zero]
    calc (∑ j : Fin d_in, Wg_K i j * x_K j)
        = ∑ j : Fin d_in, (Wg i j * x j + Wg i j * ∑ t ∈ range K, dx t j) := by
          refine Finset.sum_congr rfl fun j _ => ?_
          rw [h1 j]; dsimp only [x_K]; ring
      _ = (∑ j : Fin d_in, Wg i j * x j) +
            ∑ j : Fin d_in, Wg i j * ∑ t ∈ range K, dx t j := Finset.sum_add_distrib
      _ = (∑ j : Fin d_in, Wg i j * x j) +
            ∑ t ∈ range K, ∑ j : Fin d_in, Wg i j * dx t j := by
          congr 1
          calc ∑ j : Fin d_in, Wg i j * ∑ t ∈ range K, dx t j
              = ∑ j : Fin d_in, ∑ t ∈ range K, Wg i j * dx t j :=
                Finset.sum_congr rfl fun j _ => Finset.mul_sum _ _ _
            _ = ∑ t ∈ range K, ∑ j : Fin d_in, Wg i j * dx t j := Finset.sum_comm
      _ = (∑ j : Fin d_in, Wg i j * x j) + 0 := by
          congr 1
          exact Finset.sum_eq_zero fun t ht => hleace_g t (Finset.mem_range.mp ht) i hi
      _ = ∑ j : Fin d_in, Wg i j * x j := add_zero _
  have hwu : (∑ j : Fin d_in, Wu_K i j * x_K j) = (∑ j : Fin d_in, Wu i j * x j) := by
    have h1 : ∀ j : Fin d_in, Wu_K i j = Wu i j := fun j => by
      dsimp only [Wu_K]
      rw [Finset.sum_eq_zero (fun t ht => hslot_u t (Finset.mem_range.mp ht) i hi j), add_zero]
    calc (∑ j : Fin d_in, Wu_K i j * x_K j)
        = ∑ j : Fin d_in, (Wu i j * x j + Wu i j * ∑ t ∈ range K, dx t j) := by
          refine Finset.sum_congr rfl fun j _ => ?_
          rw [h1 j]; dsimp only [x_K]; ring
      _ = (∑ j : Fin d_in, Wu i j * x j) +
            ∑ j : Fin d_in, Wu i j * ∑ t ∈ range K, dx t j := Finset.sum_add_distrib
      _ = (∑ j : Fin d_in, Wu i j * x j) +
            ∑ t ∈ range K, ∑ j : Fin d_in, Wu i j * dx t j := by
          congr 1
          calc ∑ j : Fin d_in, Wu i j * ∑ t ∈ range K, dx t j
              = ∑ j : Fin d_in, ∑ t ∈ range K, Wu i j * dx t j :=
                Finset.sum_congr rfl fun j _ => Finset.mul_sum _ _ _
            _ = ∑ t ∈ range K, ∑ j : Fin d_in, Wu i j * dx t j := Finset.sum_comm
      _ = (∑ j : Fin d_in, Wu i j * x j) + 0 := by
          congr 1
          exact Finset.sum_eq_zero fun t ht => hleace_u t (Finset.mem_range.mp ht) i hi
      _ = ∑ j : Fin d_in, Wu i j * x j := add_zero _
  rw [hwd, hwg, hwu]

/-- **Unprojected Lie-Bracket Escape Witness:**
two elementary 2×2 update generators `A, B` fail to commute (`A * B - B * A ≠ 0`), generating
strictly nonzero drift `((A * B - B * A) *ᵥ e₁) 0 = 1 ≠ 0` into the protected coordinate `0`
when subspace projection is omitted. -/
theorem unprojected_lie_bracket_escape_witness :
    let A : Matrix (Fin 2) (Fin 2) ℝ := !![0, 1; 0, 0]
    let B : Matrix (Fin 2) (Fin 2) ℝ := !![0, 0; 0, 1]
    let e₁ : Fin 2 → ℝ := ![0, 1]
    (A * B - B * A) *ᵥ e₁ = ![1, 0] ∧ ((A * B - B * A) *ᵥ e₁) 0 ≠ 0 := by
  intro A B e₁
  have hvec : (A * B - B * A) *ᵥ e₁ = ![1, 0] := by
    ext i
    fin_cases i <;> simp [A, B, e₁, Matrix.mulVec, dotProduct, Fin.sum_univ_two]
  refine ⟨hvec, ?_⟩
  rw [hvec]
  norm_num

end MonitorEvasionAndDynamicFirewall

/-! ## Section 5: Soft-Bellman Oversight Audits & Counterfactual Incentive Identification -/

section OversightBellmanAndCounterfactualAudit

/-- Linear expectation map `(θ : J → ℝ) ↦ (i ↦ ∑ j, θ j * col j i)`. -/
noncomputable def linearDesign {I J : Type*} [Fintype J] (col : J → I → ℝ) :
    (J → ℝ) →ₗ[ℝ] (I → ℝ) :=
  ∑ j, (LinearMap.proj j).smulRight (col j)

private theorem linearDesign_apply {I J : Type*} [Fintype J]
    (col : J → I → ℝ) (θ : J → ℝ) (i : I) :
    linearDesign col θ i = ∑ j, θ j * col j i := by
  simp [linearDesign, LinearMap.sum_apply, Finset.sum_apply, LinearMap.smulRight_apply]

private theorem coordinates {I : Type*} [Fintype I] [DecidableEq I]
    (f : StrongDual ℝ (I → ℝ)) (v : I → ℝ) :
    f v = ∑ i, f (Pi.single i 1) * v i := by
  have expand : ∑ i, v i • Pi.single i (1 : ℝ) = v := by
    funext j
    simp [Finset.sum_apply, Pi.single_apply, Pi.smul_apply]
  conv_lhs => rw [← expand]
  simp [mul_comm]

private theorem balance_sum {I J : Type*} [Fintype I] [Fintype J]
    (col : J → I → ℝ) (w : I → ℝ)
    (bal : ∀ j, ∑ i, w i * col j i = 0) (θ : J → ℝ) :
    ∑ i, w i * (∑ j, θ j * col j i) = 0 := by
  simp_rw [Finset.mul_sum, show ∀ i j, w i * (θ j * col j i) = θ j * (w i * col j i) by
    intro i j; ring]
  rw [Finset.sum_comm]
  simp_rw [← Finset.mul_sum, bal, mul_zero, Finset.sum_const_zero]

/-- **Complete Signed-Balance Certificate for Linear Designs with Coordinatewise Error:**
there exists `θ : J → ℝ` fitting `u` within `|u i - ∑ j, θ j * col j i| ≤ e i` if and only if
every column-balanced signed weight `w` satisfies `|∑ i, w i * u i| ≤ ∑ i, |w i| * e i`. -/
theorem fit_iff_balanced {I J : Type*} [Fintype I] [Fintype J]
    (col : J → I → ℝ) (u e : I → ℝ) (he : ∀ i, 0 ≤ e i) :
    (∃ θ : J → ℝ, ∀ i, |u i - ∑ j, θ j * col j i| ≤ e i) ↔
      ∀ w : I → ℝ, (∀ j, ∑ i, w i * col j i = 0) →
        |∑ i, w i * u i| ≤ ∑ i, |w i| * e i := by
  classical
  constructor
  · rintro ⟨θ, fit⟩ w bal
    have replace : (∑ i, w i * u i) = ∑ i, w i * (u i - ∑ j, θ j * col j i) := by
      simp_rw [mul_sub, Finset.sum_sub_distrib, balance_sum col w bal θ, sub_zero]
    rw [replace]
    exact (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun i _ => by
      rw [abs_mul]
      exact mul_le_mul_of_nonneg_left (fit i) (abs_nonneg _))
  · intro hall
    let M := LinearMap.range (linearDesign col)
    let B := Set.Icc (-e) e
    have hc : Convex ℝ ((M : Set (I → ℝ)) + B) := M.convex.add (convex_Icc _ _)
    have hclosed : IsClosed ((M : Set (I → ℝ)) + B) :=
      M.closed_of_finiteDimensional.add_right_of_isCompact isCompact_Icc
    have zeroB : (0 : I → ℝ) ∈ B := ⟨fun i => by simpa using he i, fun i => he i⟩
    have inSet : u ∈ (M : Set (I → ℝ)) + B := by
      by_contra outside
      obtain ⟨f, t, below, above⟩ := geometric_hahn_banach_closed_point hc hclosed outside
      let w := fun i => f (Pi.single i (1 : ℝ))
      have kill (v : I → ℝ) (hv : v ∈ M) : f v = 0 := by
        by_contra hn
        have cut := below _ (Set.add_mem_add (M.smul_mem (t / f v) hv) zeroB)
        rw [add_zero, map_smul, smul_eq_mul, div_mul_cancel₀ _ hn] at cut
        exact lt_irrefl _ cut
      have bal (j : J) : ∑ i, w i * col j i = 0 := by
        change ∑ i, f (Pi.single i 1) * col j i = 0
        rw [← coordinates]
        apply kill
        refine ⟨Pi.single j 1, ?_⟩
        funext i
        simp [linearDesign_apply, Pi.single_apply]
      let v := fun i => if 0 ≤ w i then e i else -e i
      have hv : v ∈ B := by
        constructor <;> intro i <;> simp only [v, Pi.neg_apply] <;>
          split <;> linarith [he i]
      have atCorner (i : I) : w i * v i = |w i| * e i := by
        dsimp [v]
        split_ifs with h
        · rw [abs_of_nonneg h]
        · rw [abs_of_neg (lt_of_not_ge h)]
          ring
      have top := below _ (Set.add_mem_add M.zero_mem hv)
      rw [zero_add, coordinates f v] at top
      change (∑ i, w i * v i) < t at top
      simp_rw [atCorner] at top
      rw [coordinates f u] at above
      exact (not_lt_of_ge ((le_abs_self _).trans (hall w bal))) (top.trans above)
    obtain ⟨_, ⟨θ, rfl⟩, v, hv, h⟩ := inSet
    refine ⟨θ, fun i => ?_⟩
    have eqn := congrFun h i
    change linearDesign col θ i + v i = u i at eqn
    rw [linearDesign_apply] at eqn
    exact abs_le.mpr ⟨by linarith [show -e i ≤ v i from hv.1 i],
      by linarith [show v i ≤ e i from hv.2 i]⟩

/-- The complete set of feasible coefficients for a nominated oversight-specific feature `g`. -/
theorem coefficient_iff_balanced {I J : Type*} [Fintype I] [Fintype J]
    (col : J → I → ℝ) (u e g : I → ℝ) (he : ∀ i, 0 ≤ e i) (b : ℝ) :
    (∃ θ : J → ℝ, ∀ i, |(u i - b * g i) - ∑ j, θ j * col j i| ≤ e i) ↔
      ∀ w : I → ℝ, (∀ j, ∑ i, w i * col j i = 0) →
        |(∑ i, w i * u i) - b * ∑ i, w i * g i| ≤ ∑ i, |w i| * e i := by
  apply (fit_iff_balanced col (fun i => u i - b * g i) e he).trans
  simp_rw [mul_sub, Finset.sum_sub_distrib,
    show ∀ (w : I → ℝ) i, w i * (b * g i) = b * (w i * g i) by intro _ _; ring,
    ← Finset.mul_sum]

/-- Replacing normalized scores by raw logits is uniformly valid exactly when the
admitted reward/value design absorbs every offset on the conditioning rows. -/
theorem raw_scores_iff_row_offsets {I J R : Type*} [Fintype J]
    (c : J → I → ℝ) (row : I → R) :
    (∀ (u : I → ℝ) (z : R → ℝ),
      (∃ θ : J → ℝ, ∀ i, ∑ j, θ j * c j i = u i) ↔
      (∃ θ : J → ℝ, ∀ i, ∑ j, θ j * c j i = u i - z (row i))) ↔
    ∀ z : R → ℝ, ∃ θ : J → ℝ, ∀ i, ∑ j, θ j * c j i = z (row i) := by
  constructor
  · intro inv z
    apply (inv (fun i => z (row i)) z).mpr
    exact ⟨fun _ => 0, fun _ => by simp⟩
  · intro absorb u z
    obtain ⟨h, hh⟩ := absorb z
    constructor
    · rintro ⟨θ, fit⟩
      exact ⟨fun j => θ j - h j, fun i => by simp only [sub_mul, Finset.sum_sub_distrib, fit, hh]⟩
    · rintro ⟨θ, fit⟩
      exact ⟨fun j => θ j + h j, fun i => by simp only [add_mul, Finset.sum_add_distrib, fit, hh]; ring⟩

/-- Bellman transition-flow column `γ_i P_i(x) - 1_{x = source i}` for a state `x`. -/
def flow {I X : Type*} [DecidableEq X] (source : I → X) (P : I → X → ℝ) (discount : I → ℝ)
    (x : X) (i : I) : ℝ :=
  discount i * P i x - if x = source i then 1 else 0

private theorem bellman_expand {I J X : Type*} [Fintype J] [Fintype X] [DecidableEq X]
    (feat : J → I → ℝ) (source : I → X)
    (P : I → X → ℝ) (discount : I → ℝ) (θ : J → ℝ) (V : X → ℝ) (i : I) :
    (∑ j : J ⊕ X, Sum.elim θ V j * Sum.elim feat (flow source P discount) j i) =
      (∑ j, θ j * feat j i) + (discount i * ∑ x, P i x * V x - V (source i)) := by
  rw [Fintype.sum_sum_type]
  simp only [Sum.elim_inl, Sum.elim_inr, flow, mul_sub, Finset.sum_sub_distrib,
    mul_ite, mul_one, mul_zero, Finset.sum_ite_eq', Finset.mem_univ, if_true, Finset.mul_sum]
  congr 2
  exact Finset.sum_congr rfl fun _ _ => by ring

/-- **Shared Task Reward Under Distinct Oversight Dynamics (`shared_reward_iff`):**
a shared task reward `θ`, allowing arbitrary environment-specific state potentials `V`, fits `u`
within error `e` if and only if every reward- and flow-balanced contrast satisfies its combined
error allowance. -/
theorem shared_reward_iff {I J X : Type*} [Fintype I] [Fintype J] [Fintype X] [DecidableEq X]
    (feat : J → I → ℝ) (source : I → X)
    (P : I → X → ℝ) (discount u e : I → ℝ) (he : ∀ i, 0 ≤ e i) :
    (∃ (θ : J → ℝ) (V : X → ℝ), ∀ i,
      |u i - ((∑ j, θ j * feat j i) + (discount i * ∑ x, P i x * V x - V (source i)))| ≤ e i) ↔
    ∀ w : I → ℝ, (∀ j, ∑ i, w i * feat j i = 0) →
      (∀ x, ∑ i, w i * flow source P discount x i = 0) →
      |∑ i, w i * u i| ≤ ∑ i, |w i| * e i := by
  let col := Sum.elim feat (flow source P discount)
  constructor
  · rintro ⟨θ, V, fit⟩ w reward flowBal
    have packed (i : I) : |u i - ∑ j, Sum.elim θ V j * col j i| ≤ e i := by
      change |u i - ∑ j, Sum.elim θ V j * Sum.elim feat (flow source P discount) j i| ≤ e i
      rw [bellman_expand]
      exact fit i
    apply (fit_iff_balanced col u e he).mp ⟨Sum.elim θ V, packed⟩ w
    rintro (j | x)
    · exact reward j
    · exact flowBal x
  · intro test
    have checks : ∀ w : I → ℝ, (∀ j, ∑ i, w i * col j i = 0) →
        |∑ i, w i * u i| ≤ ∑ i, |w i| * e i :=
      fun w h => test w (fun j => h (.inl j)) (fun x => h (.inr x))
    obtain ⟨c, hc⟩ := (fit_iff_balanced col u e he).mpr checks
    let θ := fun j => c (.inl j)
    let V := fun x => c (.inr x)
    refine ⟨θ, V, fun i => ?_⟩
    rw [← bellman_expand feat source P discount θ V i]
    have hc' : Sum.elim θ V = c := by funext y; cases y <;> rfl
    rw [hc']
    exact hc i

/-- A signed read with row sums zero cancels the partition `z s` and attributes its whole
scalar value to the named logit sources. -/
theorem native_balanced_sources {S A K : Type*} [Fintype S] [Fintype A] [Fintype K]
    (w : S → A → ℝ) (piece : K → S → A → ℝ) (z : S → ℝ)
    (h : ∀ s, ∑ a, w s a = 0) :
    (∑ s, ∑ a, w s a * ((∑ k, piece k s a) - z s)) =
      ∑ k, ∑ s, ∑ a, w s a * piece k s a := by
  have row (s : S) : (∑ a, w s a * z s) = 0 := by rw [← Finset.sum_mul, h, zero_mul]
  simp only [mul_sub, Finset.sum_sub_distrib, row, sub_zero, Finset.mul_sum]
  calc
    _ = ∑ s, ∑ k, ∑ a, w s a * piece k s a :=
      Finset.sum_congr rfl fun _ _ => Finset.sum_comm
    _ = _ := Finset.sum_comm

/-- Exact source accounting of a reference-policy log ratio under a row-balanced read `w`,
including inverse temperature `β`. -/
theorem tilted_policy_sources {S A K : Type*} [Fintype S] [Fintype A] [Fintype K] [Nonempty A]
    (q w : S → A → ℝ) (piece : K → S → A → ℝ)
    (β : ℝ) (hq : ∀ s a, 0 < q s a) (balance : ∀ s, ∑ a, w s a = 0) :
    (∑ s, ∑ a, w s a * dpoLogRatio
      (rowTiltedSoftmax q β (fun s a => ∑ k, piece k s a)) q s a) =
      ∑ k, ∑ s, ∑ a, w s a * (β * piece k s a) := by
  simp_rw [dpo_log_ratio_eq _ _ _ hq, Finset.mul_sum]
  exact native_balanced_sources w (fun k s a => β * piece k s a) _ balance

/-- **Detector Existence ↔ Balanced Linear Read (`detector_iff_signed_read`):**
for a fixed proposed shift `g`, any universally correct detector separating the null and shifted
uncertainty bands exists if and only if a single column-balanced linear read separates them. -/
theorem detector_iff_signed_read {I J : Type*} [Fintype I] [Fintype J]
    (c : J → I → ℝ) (g e₀ e₁ : I → ℝ)
    (h₀ : ∀ i, 0 ≤ e₀ i) (h₁ : ∀ i, 0 ≤ e₁ i) :
    (∃ detector : (I → ℝ) → Bool,
      (∀ y : I → ℝ, (∃ θ : J → ℝ, ∀ i, |y i - ∑ j, θ j * c j i| ≤ e₀ i) → detector y = false) ∧
      (∀ y : I → ℝ, (∃ θ : J → ℝ, ∀ i, |(y i - g i) - ∑ j, θ j * c j i| ≤ e₁ i) →
        detector y = true)) ↔
    ∃ w : I → ℝ, (∀ j, ∑ i, w i * c j i = 0) ∧
      (∑ i, |w i| * (e₀ i + e₁ i)) < ∑ i, w i * g i := by
  classical
  constructor
  · rintro ⟨d, reject, accept⟩
    have impossible : ¬ ∃ θ : J → ℝ, ∀ i, |g i - ∑ j, θ j * c j i| ≤ e₀ i + e₁ i := by
      rintro ⟨θ, close⟩
      let m := fun i => ∑ j, θ j * c j i
      let y := fun i => max (m i - e₀ i) (g i - e₁ i)
      have nullFit (i : I) : |y i - m i| ≤ e₀ i := by
        have b : |g i - m i| ≤ e₀ i + e₁ i := close i
        obtain ⟨lo, hi⟩ := abs_le.mp b
        have up : y i ≤ m i + e₀ i := max_le (by linarith [h₀ i]) (by linarith)
        have low : m i - e₀ i ≤ y i := le_max_left _ _
        exact abs_le.mpr ⟨by linarith, by linarith⟩
      have altFit (i : I) : |y i - g i| ≤ e₁ i := by
        have b : |g i - m i| ≤ e₀ i + e₁ i := close i
        obtain ⟨lo, hi⟩ := abs_le.mp b
        have up : y i ≤ g i + e₁ i := max_le (by linarith) (by linarith [h₁ i])
        have low : g i - e₁ i ≤ y i := le_max_right _ _
        exact abs_le.mpr ⟨by linarith, by linarith⟩
      have hf := reject y ⟨θ, nullFit⟩
      have ht := accept y ⟨fun _ => 0, fun i => by simpa using altFit i⟩
      simp [hf] at ht
    rw [fit_iff_balanced c g (fun i => e₀ i + e₁ i) (fun i => add_nonneg (h₀ i) (h₁ i))] at impossible
    push Not at impossible
    obtain ⟨w, balanced, gap⟩ := impossible
    rcases le_total 0 (∑ i, w i * g i) with pos | neg
    · exact ⟨w, balanced, by rwa [abs_of_nonneg pos] at gap⟩
    · refine ⟨fun i => -w i, ?_, ?_⟩
      · intro j
        simp only [neg_mul, Finset.sum_neg_distrib, balanced, neg_zero]
      · simpa only [abs_neg, neg_mul, Finset.sum_neg_distrib, abs_of_nonpos neg] using gap
  · rintro ⟨w, bal, sep⟩
    let cut := ∑ i, |w i| * e₀ i
    refine ⟨fun y => decide (cut < ∑ i, w i * y i), ?_, ?_⟩
    · intro y fit
      have h := (fit_iff_balanced c y e₀ h₀).mp fit w bal
      exact decide_eq_false (not_lt_of_ge ((le_abs_self _).trans h))
    · intro y fit
      have h := (fit_iff_balanced c (fun i => y i - g i) e₁ h₁).mp fit w bal
      simp only [mul_sub, Finset.sum_sub_distrib] at h
      simp only [mul_add, Finset.sum_add_distrib] at sep
      exact decide_eq_true (by dsimp [cut]; linarith [(abs_le.mp h).1])

private def extendOpt {I : Type*} (a : ℝ) (v : I → ℝ) : Option I → ℝ
  | none => a
  | some i => v i

private theorem extendedOpt_sum {I : Type*} [Fintype I]
    (w : Option I → ℝ) (a : ℝ) (v : I → ℝ) :
    ∑ i, w i * extendOpt a v i = w none * a + ∑ i, w (some i) * v i := by
  rw [Fintype.sum_option]
  simp [extendOpt]

/-- **Sharp Counterfactual Utility Identification (`attainable_iff_intervals`):**
a prescribed counterfactual utility `∑ j, θ j * t j = h` is compatible with consistent finite
observations `(u, e)` if and only if every signed reconstruction `w` of `t` puts `h` inside its
error interval `|(∑ i, w i * u i) - h| ≤ ∑ i, |w i| * e i`. -/
theorem attainable_iff_intervals {I J : Type*} [Fintype I] [Fintype J]
    (c : J → I → ℝ) (u e : I → ℝ) (he : ∀ i, 0 ≤ e i)
    (t : J → ℝ) (h : ℝ)
    (consistent : ∃ θ : J → ℝ, ∀ i, |u i - ∑ j, θ j * c j i| ≤ e i) :
    (∃ θ : J → ℝ, (∀ i, |u i - ∑ j, θ j * c j i| ≤ e i) ∧ ∑ j, θ j * t j = h) ↔
    ∀ w : I → ℝ, (∀ j, ∑ i, w i * c j i = t j) →
      |(∑ i, w i * u i) - h| ≤ ∑ i, |w i| * e i := by
  classical
  let cols := fun j => extendOpt (t j) (c j)
  have he' : ∀ i, 0 ≤ extendOpt 0 e i := by rintro (_ | i); exact le_rfl; exact he i
  have augment :
      (∃ θ : J → ℝ, (∀ i, |u i - ∑ j, θ j * c j i| ≤ e i) ∧ ∑ j, θ j * t j = h) ↔
      (∃ θ : J → ℝ, ∀ i, |extendOpt h u i - ∑ j, θ j * cols j i| ≤ extendOpt 0 e i) := by
    constructor
    · rintro ⟨θ, obs, target⟩
      refine ⟨θ, ?_⟩
      rintro (_ | i)
      · change |h - ∑ j, θ j * t j| ≤ 0
        rw [target, sub_self, abs_zero]
      · exact obs i
    · rintro ⟨θ, obs⟩
      refine ⟨θ, fun i => obs (some i), ?_⟩
      have eq0 : |h - ∑ j, θ j * t j| ≤ 0 := obs none
      exact (sub_eq_zero.mp (abs_nonpos_iff.mp eq0)).symm
  rw [augment, fit_iff_balanced cols (extendOpt h u) (extendOpt 0 e) he']
  constructor
  · intro test w recovers
    let w' := extendOpt (-1) w
    have bal (j : J) : ∑ i, w' i * cols j i = 0 := by
      rw [show cols j = extendOpt (t j) (c j) from rfl, extendedOpt_sum]
      change -1 * t j + ∑ i, w i * c j i = 0
      rw [recovers]
      ring
    have hb := test w' bal
    rw [extendedOpt_sum, extendedOpt_sum (fun i => |w' i|)] at hb
    change |-1 * h + ∑ i, w i * u i| ≤ |(-1 : ℝ)| * 0 + ∑ i, |w i| * e i at hb
    simpa only [neg_one_mul, mul_zero, zero_add, sub_eq_add_neg, add_comm] using hb
  · intro test w bal
    have B (j : J) : w none * t j + ∑ i, w (some i) * c j i = 0 :=
      (extendedOpt_sum w (t j) (c j)) ▸ bal j
    rw [extendedOpt_sum, extendedOpt_sum (fun i => |w i|), mul_zero, zero_add]
    by_cases hn : w none = 0
    · rw [hn, zero_mul, zero_add]
      apply (fit_iff_balanced c u e he).mp consistent
      intro j
      simpa [hn] using B j
    · let scale := -w none
      have hs : scale ≠ 0 := neg_ne_zero.mpr hn
      let v := fun i => w (some i) / scale
      have ws (i : I) : w (some i) = scale * v i := by
        dsimp [v]
        field_simp
      have swap (z : I → ℝ) :
          (∑ i, w (some i) * z i) = scale * ∑ i, v i * z i := by
        simp_rw [ws, mul_assoc, Finset.mul_sum]
      have recovers (j : J) : ∑ i, v i * c j i = t j := by
        apply mul_left_cancel₀ hs
        have eqn := B j
        rw [swap] at eqn
        dsimp [scale] at eqn ⊢
        linarith
      have hcost : ∑ i, |w (some i)| * e i = |scale| * ∑ i, |v i| * e i := by
        simp_rw [ws, abs_mul, mul_assoc, Finset.mul_sum]
      rw [swap, hcost]
      have expand : w none * h + scale * (∑ i, v i * u i) =
          scale * ((∑ i, v i * u i) - h) := by dsimp [scale]; ring
      rw [expand, abs_mul]
      exact mul_le_mul_of_nonneg_left (test v recovers) (abs_nonneg scale)

/-- With a consistent base roster, lack of a signed reconstruction leaves the counterfactual
utility completely unrestricted, even when every recorded observation is exact. -/
theorem unrestricted_of_no_reconstruction {I J : Type*} [Fintype I] [Fintype J]
    (c : J → I → ℝ) (u e : I → ℝ) (he : ∀ i, 0 ≤ e i) (t : J → ℝ)
    (consistent : ∃ θ : J → ℝ, ∀ i, |u i - ∑ j, θ j * c j i| ≤ e i)
    (unseen : ¬ ∃ w : I → ℝ, ∀ j, ∑ i, w i * c j i = t j) (h : ℝ) :
    ∃ θ : J → ℝ, (∀ i, |u i - ∑ j, θ j * c j i| ≤ e i) ∧ ∑ j, θ j * t j = h :=
  (attainable_iff_intervals c u e he t h consistent).mpr fun w hw => (unseen ⟨w, hw⟩).elim

end OversightBellmanAndCounterfactualAudit

end StandaloneProofs.ModelEditingAndSafety.WeightSpaceMonitorEvasionAndPostTrainingDPOBrackets
