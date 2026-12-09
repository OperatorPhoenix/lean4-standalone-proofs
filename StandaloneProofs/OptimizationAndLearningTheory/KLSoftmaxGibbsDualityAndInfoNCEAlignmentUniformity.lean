import Mathlib

/-!
# KL–Softmax Gibbs Duality, Condorcet DPO Hodge–Pinsker Obstructions & InfoNCE Alignment–Uniformity

Self-contained Lean 4 (`import Mathlib` only, `0 sorry`, standard axioms
`[Classical.choice, Quot.sound, propext]`) formalization of:

1. **KL Divergence, Legendre–Fenchel Gibbs Duality & KL-Regularized RLHF:**
   - `log_sum_inequality`, `klDiv_nonneg`, `klDiv_eq_zero_iff`, `shannonEntropy_nonneg`,
     `shannonEntropy_le_log_card`, `gibbs_variational_identity`,
     `softmax_unique_entropy_maximizer`, `rlhf_kl_variational_identity`, `rlhf_kl_optimal_policy`,
     and `rlhf_kl_jeffreys_reward_gain`.
2. **Elementary Pinsker's Inequality, Sharpness of Constant `2` & RLHF Output-Drift Ceilings:**
   - `binary_kl_ge_two_sq`, `klDiv_ge_binary_kl`, `pinsker_inequality`,
     `tvDist_le_sqrt_half_klDiv`, `l1_le_sqrt_two_klDiv`, `kl_rlhf_output_drift_ceiling`,
     `kl_rlhf_budget_drift_ceiling`, `kl_rlhf_scalar_readout_drift_ceiling`, and
     `pinsker_constant_sharp`.
3. **DPO Implicit-Reward Partition Cancellation & 4-Corner Discrete Hodge Flatness:**
   - `dpo_log_ratio_eq`, `dpo_partition_cancellation`, `dpo_bradley_terry_logit_eq`,
     `rowTiltedSoftmax_prompt_shift_invariant`, `dpo_fourCorner_eq`, `dpo_squareCycle_eq`, and
     `dpo_hodge_flat_iff_additive_reward`.
4. **Non-Transitive Condorcet Preference Holonomy in DPO:**
   - Onsager housekeeping Pythagorean decomposition (`dpo_onsager_housekeeping_pythagorean`,
     `dpo_onsager_housekeeping_floor`, `dpo_onsager_housekeeping_attains_iff`) and Kolmogorov
     odds-product cycle criterion (`dpo_logOddsMSE_zero_iff_kolmogorov_odds_cycle`,
     `dpo_kolmogorov_odds_cycle_iff_bradley_terry_scores`).
   - Uniform `(r, β)`-independent Pinsker excess-risk floor
     (`condorcet_uniform_pinsker_excess_risk_floor`,
     `condorcet_arbitrary_policy_uniform_pinsker_excess_risk_floor`).
   - Held-out pair false equilibrium on Condorcet `m`-cycles
     (`heldOut_false_eq_train_excess_risk_zero`, `heldOut_zero_train_risk_forces_full_holonomy`,
     `heldOut_zero_train_risk_m_times_l2_concentration`) and concrete Rock-Paper-Scissors 3-cycle
     witness (`rps_uniform_pinsker_floor_exact`, `rps_heldOut_predicted_prob_reversal`,
     `rps_heldOut_all_pair_l2_three_times`, `rps_heldOut_excess_risk_ge_98_over_225`).
5. **InfoNCE Contrastive Alignment–Uniformity, Simplex-ETF Global Optimality & Welch Floor:**
   - `infoNCELoss_eq_alignment_uniformity`, `symInfoNCELoss_eq_alignment_uniformity`,
     `infoNCEAnchor_eq_klDiv_oneHot`, `infoNCELoss_tropical_sandwich`,
     `infoNCELoss_div_beta_tendsto`, `paired_gram_sum_ge_and_eq_iff`.
   - `infonce_global_lower_bound`, `infonce_global_min_iff_aligned_simplexETF`,
     `symInfoNCELoss_global_min_iff_aligned_simplexETF`, `infonce_etf_attained`.
   - `infonce_collapse_eq_log_card`, `infonce_collapse_strictly_worse_than_etf`,
     `oversubscribed_simplexETF_impossible`, `infonce_oversubscribed_strictly_above_etf_floor`,
     `infonce_oversubscribed_welch_coherence_floor`, and
     `infonce_nonneg_oversubscribed_anchor_floor`.

## Prior Art & Attribution

- **Provenance Badge:** `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge`
- **Verified Prior Art:**
  - Lev M. Bregman (1967), *"The relaxation method of finding the common point of convex sets and its application to the solution of problems in convex programming"*, *USSR Computational Mathematics and Mathematical Physics* 7(3), pp. 200–217 — Bregman divergences and three-point identity.
  - Arkadi S. Nemirovski and David B. Yudin (1983), *Problem Complexity and Method Efficiency in Optimization*, Wiley — mirror descent.
  - Sham M. Kakade (NeurIPS 2001), *"A Natural Policy Gradient"* — Fisher-information natural policy gradient.
  - Sanjeev Arora, Elad Hazan, and Satyen Kale (2012), *"The Multiplicative Weights Update Method: A Meta-Algorithm and Applications"*, *Theory of Computing* 8, pp. 121–164.
  - Vardan Papyan, X. Y. Han, and David L. Donoho (PNAS 2020, 117(40)), *"Prevalence of Neural Collapse during the Terminal Phase of Deep Learning Training"* — Simplex Equiangular Tight Frame (ETF) terminal geometry.
  - Tongzhou Wang and Phillip Isola (ICML 2020), *"Understanding Contrastive Representation Learning through Alignment and Uniformity on the Hypersphere"* — InfoNCE decomposition into alignment + uniformity.
  - Rafael Rafailov, Archit Sharma, Eric Mitchell, Stefano Ermon, Christopher D. Manning, and Chelsea Finn (NeurIPS 2023), *"Direct Preference Optimization: Your Language Model is Secretly a Reward Model"* — DPO implicit reward reparameterization `r(x, y) = β log(π(y|x) / π_ref(y|x)) + β log Z(x)`.
  - Mark S. Pinsker (1964), Imre Csiszár (1967), and Solomon Kullback (1967) — Pinsker's inequality `2 d_TV² ≤ D_KL`.
  - Lloyd R. Welch (1974) — Welch coherence lower bound for oversubscribed unit dictionaries.
  - Beno Eckmann (1944), Xiaoye Jiang, Lek-Heng Lim, Yuan Yao, and Yinyu Ye (2011), and Jürgen Schnakenberg (1976) — discrete Hodge decomposition and cycle holonomy on finite directed graphs.

## Scope & Non-Claims

Applies to finite class counts / action alphabets and exact population objectives (balanced
unit-norm InfoNCE, finite-action KL-regularized RLHF/DPO, finite pairwise preference graphs).
Does not model stochastic mini-batch sampling noise in InfoNCE, neural-network
function-approximation error in DPO, or non-tabular continuous action spaces.
-/

set_option autoImplicit false

namespace StandaloneProofs.OptimizationAndLearningTheory.KLSoftmaxGibbsDualityAndInfoNCEAlignmentUniformity

open scoped BigOperators
open Finset Filter

noncomputable section

/-! ## Section 0: Self-Contained Probability, Softmax, Discrete Hodge, Simplex ETF & Welch Primitives -/

section StandalonePrimitives

/-- A finite probability vector on `ι`: nonnegative entries summing to `1`. -/
def IsProbVec {ι : Type*} [Fintype ι] (p : ι → ℝ) : Prop :=
  (∀ i : ι, 0 ≤ p i) ∧ (∑ i : ι, p i) = 1

/-- A strictly positive finite probability vector on `ι`. -/
def IsStrictProbVec {ι : Type*} [Fintype ι] (p : ι → ℝ) : Prop :=
  (∀ i : ι, 0 < p i) ∧ (∑ i : ι, p i) = 1

lemma IsStrictProbVec.toProbVec {ι : Type*} [Fintype ι] {p : ι → ℝ} (hp : IsStrictProbVec p) :
    IsProbVec p :=
  ⟨fun i => (hp.1 i).le, hp.2⟩

/-- Total variation distance `d_TV(p, q) = (1/2) ∑_j |p_j - q_j|`. -/
def tvDist {ι : Type*} [Fintype ι] (p q : ι → ℝ) : ℝ :=
  (1 / 2 : ℝ) * ∑ j : ι, |p j - q j|

/-- Inverse-temperature-`β` softmax distribution on a finite index set `ι`. -/
def softmax {ι : Type*} [Fintype ι] (β : ℝ) (z : ι → ℝ) (i : ι) : ℝ :=
  Real.exp (β * z i) / ∑ j : ι, Real.exp (β * z j)

/-- Inverse-temperature-`β` LogSumExp tropical smoothing `β⁻¹ * log (∑_i exp (β * z i))`. -/
def logSumExp {ι : Type*} [Fintype ι] (β : ℝ) (z : ι → ℝ) : ℝ :=
  β⁻¹ * Real.log (∑ i : ι, Real.exp (β * z i))

private lemma softmax_denom_pos {ι : Type*} [Fintype ι] [Nonempty ι] (β : ℝ) (z : ι → ℝ) :
    0 < ∑ j : ι, Real.exp (β * z j) :=
  Finset.sum_pos (fun j _ => Real.exp_pos (β * z j)) Finset.univ_nonempty

private lemma softmax_pos {ι : Type*} [Fintype ι] [Nonempty ι] (β : ℝ) (z : ι → ℝ) (i : ι) :
    0 < softmax β z i :=
  div_pos (Real.exp_pos (β * z i)) (softmax_denom_pos β z)

private lemma softmax_sum_one {ι : Type*} [Fintype ι] [Nonempty ι] (β : ℝ) (z : ι → ℝ) :
    ∑ i : ι, softmax β z i = 1 := by
  unfold softmax; rw [← Finset.sum_div]; exact div_self (softmax_denom_pos β z).ne'

private lemma log_softmax {ι : Type*} [Fintype ι] [Nonempty ι] (β : ℝ) (z : ι → ℝ) (i : ι) :
    Real.log (softmax β z i) = β * z i - Real.log (∑ j : ι, Real.exp (β * z j)) := by
  unfold softmax
  rw [Real.log_div (Real.exp_pos _).ne' (softmax_denom_pos β z).ne', Real.log_exp]

private lemma finset_lse_sandwich {α : Type*} (s : Finset α) (f : α → ℝ) {a₀ : α}
    (ha₀ : a₀ ∈ s) (hmax : ∀ a ∈ s, f a ≤ f a₀) {β : ℝ} (hβ : 0 < β) :
    f a₀ ≤ β⁻¹ * Real.log (∑ a ∈ s, Real.exp (β * f a)) ∧
      β⁻¹ * Real.log (∑ a ∈ s, Real.exp (β * f a)) ≤ f a₀ + Real.log (s.card : ℝ) / β := by
  have hs_pos : (0 : ℝ) < (s.card : ℝ) := Nat.cast_pos.mpr (Finset.card_pos.mpr ⟨a₀, ha₀⟩)
  have hden_pos : 0 < ∑ a ∈ s, Real.exp (β * f a) :=
    Finset.sum_pos (fun _ _ => Real.exp_pos _) ⟨a₀, ha₀⟩
  constructor
  · have hle : Real.exp (β * f a₀) ≤ ∑ a ∈ s, Real.exp (β * f a) :=
      Finset.single_le_sum (f := fun a => Real.exp (β * f a)) (fun _ _ => (Real.exp_pos _).le) ha₀
    have hlog : β * f a₀ ≤ Real.log (∑ a ∈ s, Real.exp (β * f a)) := by
      rw [← Real.log_exp (β * f a₀)]; exact Real.log_le_log (Real.exp_pos _) hle
    calc f a₀ = β⁻¹ * (β * f a₀) := by field_simp [hβ.ne']
      _ ≤ β⁻¹ * Real.log (∑ a ∈ s, Real.exp (β * f a)) :=
          mul_le_mul_of_nonneg_left hlog (inv_nonneg.mpr hβ.le)
  · have hsum_le : ∑ a ∈ s, Real.exp (β * f a) ≤ (s.card : ℝ) * Real.exp (β * f a₀) := by
      calc ∑ a ∈ s, Real.exp (β * f a)
          ≤ ∑ _a ∈ s, Real.exp (β * f a₀) :=
            Finset.sum_le_sum fun a ha =>
              Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_left (hmax a ha) hβ.le)
        _ = (s.card : ℝ) * Real.exp (β * f a₀) := by simp
    have hlog : Real.log (∑ a ∈ s, Real.exp (β * f a)) ≤ Real.log (s.card : ℝ) + β * f a₀ := by
      calc Real.log (∑ a ∈ s, Real.exp (β * f a))
          ≤ Real.log ((s.card : ℝ) * Real.exp (β * f a₀)) := Real.log_le_log hden_pos hsum_le
        _ = Real.log (s.card : ℝ) + β * f a₀ := by
            rw [Real.log_mul hs_pos.ne' (Real.exp_pos _).ne', Real.log_exp]
    calc β⁻¹ * Real.log (∑ a ∈ s, Real.exp (β * f a))
        ≤ β⁻¹ * (Real.log (s.card : ℝ) + β * f a₀) :=
          mul_le_mul_of_nonneg_left hlog (inv_nonneg.mpr hβ.le)
      _ = f a₀ + Real.log (s.card : ℝ) / β := by field_simp [hβ.ne']; ring

private lemma logSumExp_sandwich {ι : Type*} [Fintype ι] [Nonempty ι] {β : ℝ} (hβ : 0 < β)
    (z : ι → ℝ) :
    let M := Finset.univ.sup' Finset.univ_nonempty z
    M ≤ logSumExp β z ∧ logSumExp β z ≤ M + Real.log (Fintype.card ι : ℝ) / β := by
  intro M
  obtain ⟨i₀, hi₀_mem, hi₀⟩ := Finset.exists_mem_eq_sup' Finset.univ_nonempty z
  have h := finset_lse_sandwich Finset.univ z hi₀_mem
    (fun i hi => hi₀ ▸ Finset.le_sup' z hi) hβ
  simpa [logSumExp, M, hi₀] using h

private lemma prob_diff_norm_le_tvDist_mul_diam {ι E : Type*} [Fintype ι]
    [NormedAddCommGroup E] [NormedSpace ℝ E]
    {p q : ι → ℝ} (hp : ∑ j, p j = 1) (hq : ∑ j, q j = 1)
    (V : ι → E) {D : ℝ} (hD : ∀ j k : ι, ‖V j - V k‖ ≤ D) :
    ‖∑ j, p j • V j - ∑ j, q j • V j‖ ≤ tvDist p q * D := by
  let d : ι → ℝ := fun j => p j - q j
  let dp : ι → ℝ := fun j => max (d j) 0
  let dm : ι → ℝ := fun j => max (-d j) 0
  have hd_sub : ∀ j, dp j - dm j = d j := fun j => by
    dsimp [dp, dm]; rcases le_total 0 (d j) with h | h <;>
      simp [h, neg_nonpos.mpr, neg_nonneg.mpr]
  have hd_add : ∀ j, dp j + dm j = |d j| := fun j => by
    dsimp [dp, dm]; rcases le_total 0 (d j) with h | h
    · rw [max_eq_left h, max_eq_right (neg_nonpos.mpr h), add_zero, abs_of_nonneg h]
    · rw [max_eq_right h, max_eq_left (neg_nonneg.mpr h), zero_add, abs_of_nonpos h]
  have hsum_d : ∑ j, d j = 0 := by simp [d, Finset.sum_sub_distrib, hp, hq]
  have hsum_eq : ∑ j, dp j = ∑ j, dm j := by
    have : (∑ j, dp j) - ∑ j, dm j = 0 := by
      rw [← Finset.sum_sub_distrib]; simpa [hd_sub] using hsum_d
    linarith
  have hsum_add : (∑ j, dp j) + ∑ j, dm j = ∑ j, |d j| := by
    rw [← Finset.sum_add_distrib]; exact Finset.sum_congr rfl fun j _ => hd_add j
  have hsum_tv : ∑ j, dp j = tvDist p q := by unfold tvDist; linarith
  have hsum_dm_tv : ∑ j, dm j = tvDist p q := by linarith
  have htv_nn : 0 ≤ tvDist p q := hsum_tv ▸ Finset.sum_nonneg fun j _ => le_max_right _ _
  rcases eq_or_lt_of_le htv_nn with htv0 | htv_pos
  · have htv0' : tvDist p q = 0 := htv0.symm
    have hsum_abs0 : ∑ j, |d j| = 0 := by unfold tvDist at htv0'; linarith
    have hd0 : ∀ j, d j = 0 := fun j => abs_eq_zero.mp
      ((Finset.sum_eq_zero_iff_of_nonneg fun k _ => abs_nonneg _).mp hsum_abs0 j (Finset.mem_univ j))
    have hdiff0 : (∑ j, p j • V j) - ∑ j, q j • V j = 0 := by
      rw [← Finset.sum_sub_distrib]
      exact Finset.sum_eq_zero fun j _ => by
        rw [← sub_smul]; change d j • V j = 0; simp [hd0 j]
    rw [hdiff0, norm_zero, htv0', zero_mul]
  · have hdouble :
        tvDist p q • ((∑ j, p j • V j) - ∑ j, q j • V j) =
          ∑ j, ∑ k, (dp j * dm k) • (V j - V k) := by
      have hdiff_split : (∑ j, p j • V j) - ∑ j, q j • V j =
          (∑ j, dp j • V j) - ∑ k, dm k • V k := by
        rw [← Finset.sum_sub_distrib, ← Finset.sum_sub_distrib]
        exact Finset.sum_congr rfl fun j _ => by rw [← sub_smul, ← sub_smul, hd_sub j]
      have hL : tvDist p q • ∑ j, dp j • V j = ∑ j, ∑ k, (dp j * dm k) • V j := by
        rw [← hsum_dm_tv, Finset.smul_sum]
        refine Finset.sum_congr rfl fun j _ => ?_
        rw [smul_smul, Finset.sum_mul, Finset.sum_smul]
        exact Finset.sum_congr rfl fun k _ => by rw [mul_comm]
      have hR : tvDist p q • ∑ k, dm k • V k = ∑ j, ∑ k, (dp j * dm k) • V k := by
        rw [← hsum_tv, Finset.sum_smul]
        exact Finset.sum_congr rfl fun j _ => by rw [Finset.smul_sum]; simp_rw [smul_smul]
      rw [hdiff_split, smul_sub, hL, hR, ← Finset.sum_sub_distrib]
      exact Finset.sum_congr rfl fun j _ => by rw [← Finset.sum_sub_distrib]; simp_rw [smul_sub]
    have hnorm_le : tvDist p q * ‖∑ j, p j • V j - ∑ j, q j • V j‖ ≤ tvDist p q * (tvDist p q * D) := by
      have hlhs : tvDist p q * ‖∑ j, p j • V j - ∑ j, q j • V j‖ =
          ‖tvDist p q • (∑ j, p j • V j - ∑ j, q j • V j)‖ := by
        rw [norm_smul, Real.norm_of_nonneg htv_nn]
      rw [hlhs, hdouble]
      refine (norm_sum_le _ _).trans ((Finset.sum_le_sum fun j _ => norm_sum_le _ _).trans ?_)
      have hterm : ∑ j, ∑ k, ‖(dp j * dm k) • (V j - V k)‖ ≤ ∑ j, ∑ k, (dp j * dm k) * D :=
        Finset.sum_le_sum fun j _ => Finset.sum_le_sum fun k _ => by
          have hnn : 0 ≤ dp j * dm k := mul_nonneg (le_max_right _ _) (le_max_right _ _)
          rw [norm_smul, Real.norm_of_nonneg hnn]
          exact mul_le_mul_of_nonneg_left (hD j k) hnn
      refine hterm.trans_eq ?_
      rw [← hsum_tv, Finset.sum_mul]
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [hsum_eq, Finset.sum_mul, Finset.mul_sum]
      exact Finset.sum_congr rfl fun k _ => by ring
    exact le_of_mul_le_mul_left hnorm_le htv_pos

/-- Alternating four-corner cross-ratio operator `f(x₁, y₁) - f(x₁, y₂) - f(x₂, y₁) + f(x₂, y₂)`. -/
def fourCorner {Q K : Type*} (f : Q → K → ℝ) (x₁ x₂ : Q) (y₁ y₂ : K) : ℝ :=
  f x₁ y₁ - f x₁ y₂ - f x₂ y₁ + f x₂ y₂

/-- A finite directed multigraph with vertex type `V`, edge type `E`, and incidence maps `src`, `tgt`. -/
structure DirGraph (V E : Type*) where
  src : E → V
  tgt : E → V

/-- Graph built from index-pair incidence maps `src dst : Fin K → Fin n`. -/
def diffGraph {n K : ℕ} (src dst : Fin K → Fin n) : DirGraph (Fin n) (Fin K) where
  src := src
  tgt := dst

/-- Discrete 0-to-1 coboundary (graph gradient): `(d₀ φ)(e) = φ(tgt e) - φ(src e)`. -/
def d0 {V E : Type*} (G : DirGraph V E) (φ : V → ℝ) (e : E) : ℝ :=
  φ (G.tgt e) - φ (G.src e)

/-- A 1-cochain `ω : E → ℝ` is exact if `∃ φ, ω = d0 G φ`. -/
def IsExact {V E : Type*} (G : DirGraph V E) (ω : E → ℝ) : Prop :=
  ∃ φ : V → ℝ, ω = d0 G φ

private lemma d0_sub {V E : Type*} (G : DirGraph V E) (φ ψ : V → ℝ) :
    d0 G (φ - ψ) = d0 G φ - d0 G ψ := by
  funext e; simp [d0]; ring

private lemma d0_add {V E : Type*} (G : DirGraph V E) (φ ψ : V → ℝ) :
    d0 G (φ + ψ) = d0 G φ + d0 G ψ := by
  funext e; simp [d0]; ring

private lemma d0_smul {V E : Type*} (G : DirGraph V E) (c : ℝ) (φ : V → ℝ) :
    d0 G (c • φ) = c • d0 G φ := by
  funext e; simp [d0]; ring

/-- Start vertex of an oriented step `(e, dir)`. -/
def stepStart {V E : Type*} (G : DirGraph V E) (s : E × Bool) : V :=
  if s.2 then G.src s.1 else G.tgt s.1

/-- End vertex of an oriented step `(e, dir)`. -/
def stepEnd {V E : Type*} (G : DirGraph V E) (s : E × Bool) : V :=
  if s.2 then G.tgt s.1 else G.src s.1

/-- Reverse the orientation of a single step. -/
def stepRev {E : Type*} (s : E × Bool) : E × Bool := (s.1, !s.2)

/-- Signed evaluation of a 1-cochain `ω` on an oriented step. -/
def stepEval {E : Type*} (ω : E → ℝ) (s : E × Bool) : ℝ :=
  if s.2 then ω s.1 else -ω s.1

/-- `IsWalk G u v w` holds when `w` is an oriented walk from `u` to `v`. -/
def IsWalk {V E : Type*} (G : DirGraph V E) : V → V → List (E × Bool) → Prop
  | u, v, [] => u = v
  | u, v, s :: ws => stepStart G s = u ∧ IsWalk G (stepEnd G s) v ws

/-- Oriented line integral `∮_w ω` along walk `w`. -/
def walkSum {E : Type*} (ω : E → ℝ) : List (E × Bool) → ℝ
  | [] => 0
  | s :: ws => stepEval ω s + walkSum ω ws

/-- Reversal of an oriented walk. -/
def revWalk {E : Type*} (w : List (E × Bool)) : List (E × Bool) :=
  (w.map stepRev).reverse

private lemma stepStart_rev {V E : Type*} (G : DirGraph V E) (s : E × Bool) :
    stepStart G (stepRev s) = stepEnd G s := by
  cases h : s.2 <;> simp [stepStart, stepEnd, stepRev, h]

private lemma stepEnd_rev {V E : Type*} (G : DirGraph V E) (s : E × Bool) :
    stepEnd G (stepRev s) = stepStart G s := by
  cases h : s.2 <;> simp [stepStart, stepEnd, stepRev, h]

private lemma stepEval_rev {E : Type*} (ω : E → ℝ) (s : E × Bool) :
    stepEval ω (stepRev s) = -stepEval ω s := by
  cases h : s.2 <;> simp [stepEval, stepRev, h]

private lemma stepEval_d0 {V E : Type*} (G : DirGraph V E) (φ : V → ℝ) (s : E × Bool) :
    stepEval (d0 G φ) s = φ (stepEnd G s) - φ (stepStart G s) := by
  cases h : s.2 <;> simp [stepEval, stepStart, stepEnd, d0, h]

private lemma stepEval_sub {E : Type*} (ω η : E → ℝ) (s : E × Bool) :
    stepEval (ω - η) s = stepEval ω s - stepEval η s := by
  cases h : s.2
  · simp [stepEval, h]; ring
  · simp [stepEval, h]

private lemma isWalk_append {V E : Type*} (G : DirGraph V E) {u v x : V} {w₁ w₂ : List (E × Bool)}
    (h₁ : IsWalk G u v w₁) (h₂ : IsWalk G v x w₂) : IsWalk G u x (w₁ ++ w₂) := by
  induction w₁ generalizing u with
  | nil => cases h₁; exact h₂
  | cons s ws ih => exact ⟨h₁.1, ih h₁.2⟩

private lemma walkSum_append {E : Type*} (ω : E → ℝ) (w₁ w₂ : List (E × Bool)) :
    walkSum ω (w₁ ++ w₂) = walkSum ω w₁ + walkSum ω w₂ := by
  induction w₁ with
  | nil => simp [walkSum]
  | cons s ws ih => simp [walkSum, ih, add_assoc]

private lemma isWalk_rev {V E : Type*} (G : DirGraph V E) {u v : V} {w : List (E × Bool)}
    (hw : IsWalk G u v w) : IsWalk G v u (revWalk w) := by
  induction w generalizing u with
  | nil => cases hw; rfl
  | cons s ws ih =>
    rcases hw with ⟨hs, hws⟩
    have h1 : IsWalk G v (stepEnd G s) (revWalk ws) := ih hws
    have h2 : IsWalk G (stepEnd G s) u [stepRev s] := by
      refine ⟨stepStart_rev G s, ?_⟩; rw [stepEnd_rev, hs]; rfl
    simpa [revWalk, List.map_cons, List.reverse_cons] using isWalk_append G h1 h2

private lemma walkSum_rev {E : Type*} (ω : E → ℝ) (w : List (E × Bool)) :
    walkSum ω (revWalk w) = -walkSum ω w := by
  induction w with
  | nil => simp [revWalk, walkSum]
  | cons s ws ih =>
    simp only [revWalk, List.map_cons, List.reverse_cons, walkSum_append, walkSum,
      stepEval_rev, add_zero] at ih ⊢
    linarith

private lemma walkSum_sub {E : Type*} (ω η : E → ℝ) (w : List (E × Bool)) :
    walkSum (ω - η) w = walkSum ω w - walkSum η w := by
  induction w with
  | nil => simp [walkSum]
  | cons s ws ih => simp only [walkSum, stepEval_sub, ih]; ring

private lemma walkSum_d0 {V E : Type*} (G : DirGraph V E) (φ : V → ℝ) {u v : V}
    {w : List (E × Bool)} (hw : IsWalk G u v w) :
    walkSum (d0 G φ) w = φ v - φ u := by
  induction w generalizing u with
  | nil => cases hw; simp [walkSum]
  | cons s ws ih =>
    rcases hw with ⟨hs, hws⟩
    rw [walkSum, stepEval_d0, hs, ih hws]; ring

private lemma d0_cycleSum_zero {V E : Type*} (G : DirGraph V E) (φ : V → ℝ) {u : V}
    {γ : List (E × Bool)} (hγ : IsWalk G u u γ) : walkSum (d0 G φ) γ = 0 := by
  rw [walkSum_d0 G φ hγ, sub_self]

private lemma exact_iff_zero_cycle_residue {V E : Type*} (G : DirGraph V E) (ω : E → ℝ) :
    IsExact G ω ↔ ∀ (u : V) (γ : List (E × Bool)), IsWalk G u u γ → walkSum ω γ = 0 := by
  constructor
  · rintro ⟨φ, rfl⟩ u γ hγ; exact d0_cycleSum_zero G φ hγ
  · intro hzero
    let Reach : V → V → Prop := fun u v => ∃ w, IsWalk G u v w
    have hEquiv : Equivalence Reach :=
      ⟨fun u => ⟨[], rfl⟩,
       fun ⟨w, hw⟩ => ⟨revWalk w, isWalk_rev G hw⟩,
       fun ⟨w₁, h₁⟩ ⟨w₂, h₂⟩ => ⟨w₁ ++ w₂, isWalk_append G h₁ h₂⟩⟩
    let S : Setoid V := ⟨Reach, hEquiv⟩
    let root : V → V := fun v => @Quotient.out V S (Quotient.mk S v)
    have hroot_reach : ∀ v : V, Reach (root v) v := fun v =>
      @Quotient.exact V S (root v) v (Quotient.out_eq (Quotient.mk S v))
    choose path hpath using hroot_reach
    refine ⟨fun v => walkSum ω (path v), ?_⟩
    funext e
    have hrel : Reach (G.src e) (G.tgt e) := ⟨[(e, true)], ⟨rfl, rfl⟩⟩
    have hroot_eq : root (G.src e) = root (G.tgt e) :=
      congrArg (@Quotient.out V S) (Quotient.sound hrel)
    have hwalk_src : IsWalk G (root (G.src e)) (G.src e) (path (G.src e)) := hpath (G.src e)
    have hwalk_tgt : IsWalk G (root (G.src e)) (G.tgt e) (path (G.tgt e)) := by
      simpa only [hroot_eq] using hpath (G.tgt e)
    let γ : List (E × Bool) := path (G.src e) ++ [(e, true)] ++ revWalk (path (G.tgt e))
    have hclosed : IsWalk G (root (G.src e)) (root (G.src e)) γ :=
      isWalk_append G (isWalk_append G hwalk_src ⟨rfl, rfl⟩) (isWalk_rev G hwalk_tgt)
    have hsum := hzero (root (G.src e)) γ hclosed
    simp only [γ, walkSum_append, walkSum, stepEval, ↓reduceIte, add_zero, walkSum_rev] at hsum
    dsimp only [d0]; linarith

/-- Canonical closed 4-cycle on the `2 × 2` square. -/
def squareCycle : List (Fin 4 × Bool) :=
  [(0, true), (1, true), (2, true), (3, true)]

/-- Alternating 1-cochain on the `2 × 2` square induced by `h : Fin 2 → Fin 2 → ℝ`. -/
def squareCochain (h : Fin 2 → Fin 2 → ℝ) : Fin 4 → ℝ
  | ⟨0, _⟩ => h 0 0
  | ⟨1, _⟩ => -h 0 1
  | ⟨2, _⟩ => h 1 1
  | ⟨3, _⟩ => -h 1 0

/-- Extract the `2 × 2` sub-square of a two-argument field `f` at `(x₁, x₂) × (y₁, y₂)`. -/
def subSquare {Q K : Type*} (f : Q → K → ℝ) (x₁ x₂ : Q) (y₁ y₂ : K) : Fin 2 → Fin 2 → ℝ
  | ⟨0, _⟩, ⟨0, _⟩ => f x₁ y₁
  | ⟨0, _⟩, ⟨1, _⟩ => f x₁ y₂
  | ⟨1, _⟩, ⟨0, _⟩ => f x₂ y₁
  | ⟨1, _⟩, ⟨1, _⟩ => f x₂ y₂

private lemma subSquare_residue_eq_fourCorner {Q K : Type*} (f : Q → K → ℝ)
    (x₁ x₂ : Q) (y₁ y₂ : K) :
    walkSum (squareCochain (subSquare f x₁ x₂ y₁ y₂)) squareCycle = fourCorner f x₁ x₂ y₁ y₂ := by
  simp only [squareCycle, walkSum, stepEval, ↓reduceIte, squareCochain, subSquare, fourCorner]
  ring

/-- Weighted inner product on 1-cochains: `⟨ω, η⟩_W = ∑ e, W e * ω e * η e`. -/
def inner1 {E : Type*} [Fintype E] (W ω η : E → ℝ) : ℝ :=
  ∑ e : E, W e * ω e * η e

/-- Weighted squared 1-cochain norm `‖ω‖²_W = ∑ e, W e * (ω e)²`. -/
def onsagerNormSq {E : Type*} [Fintype E] (W ω : E → ℝ) : ℝ :=
  ∑ e : E, W e * (ω e) ^ 2

/-- Weighted divergence (adjoint `d₀*`) at vertex `v`. -/
def wdiv {V E : Type*} [DecidableEq V] [Fintype E] (G : DirGraph V E) (W η : E → ℝ) (v : V) : ℝ :=
  (∑ e : E, if G.tgt e = v then W e * η e else 0) -
    (∑ e : E, if G.src e = v then W e * η e else 0)

/-- A 1-cochain `h` is weighted harmonic when `wdiv G W h = 0`. -/
def IsHarmonic {V E : Type*} [DecidableEq V] [Fintype E] (G : DirGraph V E) (W h : E → ℝ) : Prop :=
  wdiv G W h = 0

/-- Linear-response housekeeping entropy production rate `‖ω - d₀ φ‖²_W`. -/
def housekeepingEPR {V E : Type*} [Fintype E] (G : DirGraph V E) (W ω : E → ℝ) (φ : V → ℝ) : ℝ :=
  onsagerNormSq W (ω - d0 G φ)

private lemma onsagerNormSq_eq_inner1 {E : Type*} [Fintype E] (W ω : E → ℝ) :
    onsagerNormSq W ω = inner1 W ω ω :=
  Finset.sum_congr rfl fun _ _ => by ring

private lemma onsagerNormSq_nonneg {E : Type*} [Fintype E] {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    (ω : E → ℝ) : 0 ≤ onsagerNormSq W ω :=
  Finset.sum_nonneg fun e _ => mul_nonneg (hW e) (sq_nonneg (ω e))

private lemma onsagerNormSq_eq_zero_iff {E : Type*} [Fintype E] {W : E → ℝ} (hW : ∀ e, 0 < W e)
    (ω : E → ℝ) : onsagerNormSq W ω = 0 ↔ ω = 0 := by
  unfold onsagerNormSq
  constructor
  · intro h0
    have hall := (Finset.sum_eq_zero_iff_of_nonneg fun e _ =>
      mul_nonneg (hW e).le (sq_nonneg _)).mp h0
    funext e
    exact sq_eq_zero_iff.mp ((mul_eq_zero.mp (hall e (Finset.mem_univ e))).resolve_left (hW e).ne')
  · rintro rfl; simp

private lemma inner1_d0_eq_sum_wdiv {V E : Type*} [DecidableEq V] [Fintype V] [Fintype E]
    (G : DirGraph V E) (W : E → ℝ) (φ : V → ℝ) (η : E → ℝ) :
    inner1 W (d0 G φ) η = ∑ v : V, φ v * wdiv G W η v := by
  have hreidx : ∀ f : E → V, (∑ e : E, φ (f e) * (W e * η e)) =
      ∑ v : V, φ v * (∑ e : E, if f e = v then W e * η e else 0) := fun f =>
    calc (∑ e : E, φ (f e) * (W e * η e))
        = ∑ e : E, ∑ v : V, if f e = v then φ v * (W e * η e) else 0 :=
            Finset.sum_congr rfl fun e _ => by simp
      _ = ∑ v : V, ∑ e : E, if f e = v then φ v * (W e * η e) else 0 := Finset.sum_comm
      _ = ∑ v : V, φ v * (∑ e : E, if f e = v then W e * η e else 0) :=
            Finset.sum_congr rfl fun v _ => by
              rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun e _ => by split_ifs <;> ring
  have hlhs : inner1 W (d0 G φ) η =
      (∑ e : E, φ (G.tgt e) * (W e * η e)) - (∑ e : E, φ (G.src e) * (W e * η e)) := by
    unfold inner1 d0; rw [← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun _ _ => by ring
  rw [hlhs, hreidx G.tgt, hreidx G.src, ← Finset.sum_sub_distrib]
  exact Finset.sum_congr rfl fun _ _ => by unfold wdiv; ring

private lemma weighted_hodge_pythagorean {V E : Type*} [DecidableEq V] [Fintype V] [Fintype E]
    (G : DirGraph V E) (W : E → ℝ) {ω : E → ℝ} {φ_W : V → ℝ} {h_W : E → ℝ}
    (hdecomp : ω = d0 G φ_W + h_W) (hh : IsHarmonic G W h_W) (φ : V → ℝ) :
    housekeepingEPR G W ω φ = onsagerNormSq W h_W + onsagerNormSq W (d0 G (φ_W - φ)) := by
  have hortho : inner1 W (d0 G (φ_W - φ)) h_W = 0 := by
    rw [inner1_d0_eq_sum_wdiv, hh]; simp
  have hrew : ω - d0 G φ = d0 G (φ_W - φ) + h_W := by
    rw [hdecomp, d0_sub]; funext e; simp only [Pi.add_apply, Pi.sub_apply]; ring
  unfold housekeepingEPR
  rw [hrew, onsagerNormSq_eq_inner1, onsagerNormSq_eq_inner1, onsagerNormSq_eq_inner1]
  have hexp : inner1 W (d0 G (φ_W - φ) + h_W) (d0 G (φ_W - φ) + h_W) =
      inner1 W (d0 G (φ_W - φ)) (d0 G (φ_W - φ)) + 2 * inner1 W (d0 G (φ_W - φ)) h_W +
        inner1 W h_W h_W := by
    unfold inner1; simp only [Pi.add_apply]
    rw [Finset.mul_sum, ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun _ _ => by ring
  rw [hexp, hortho]; ring

private lemma abs_walkSum_le_length_mul_bound {E : Type*} (η : E → ℝ) :
    ∀ (γ : List (E × Bool)) (M : ℝ), (∀ s ∈ γ, |η s.1| ≤ M) →
      |walkSum η γ| ≤ (γ.length : ℝ) * M
  | [], _, _ => by simp [walkSum]
  | s :: ws, M, hM => by
    have hs : |stepEval η s| ≤ M := by
      have h1 := hM s List.mem_cons_self
      cases hb : s.2 <;> simp [stepEval, hb, h1]
    have hws := abs_walkSum_le_length_mul_bound η ws M
      (fun t ht => hM t (List.mem_cons_of_mem s ht))
    have htri : |stepEval η s + walkSum η ws| ≤ |stepEval η s| + |walkSum η ws| := abs_add_le _ _
    simp only [walkSum, List.length_cons, Nat.cast_add, Nat.cast_one]
    linarith

private lemma abs_walkSum_lt_length_mul_bound {E : Type*} (η : E → ℝ) (γ : List (E × Bool))
    (hne : γ ≠ []) (M : ℝ) (hM : ∀ s ∈ γ, |η s.1| < M) :
    |walkSum η γ| < (γ.length : ℝ) * M := by
  cases γ with
  | nil => exact absurd rfl hne
  | cons s ws =>
    have hs : |stepEval η s| < M := by
      have h1 := hM s List.mem_cons_self
      cases hb : s.2 <;> simp [stepEval, hb, h1]
    have hws := abs_walkSum_le_length_mul_bound η ws M
      (fun t ht => (hM t (List.mem_cons_of_mem s ht)).le)
    have htri : |stepEval η s + walkSum η ws| ≤ |stepEval η s| + |walkSum η ws| := abs_add_le _ _
    simp only [walkSum, List.length_cons, Nat.cast_add, Nat.cast_one]
    linarith

private lemma cycle_residue_linf_lower {V E : Type*} (G : DirGraph V E) (ω : E → ℝ) (φ : V → ℝ)
    {u : V} {γ : List (E × Bool)} (hγ : IsWalk G u u γ) (hne : γ ≠ []) :
    ∃ s ∈ γ, |walkSum ω γ| / (γ.length : ℝ) ≤ |ω s.1 - d0 G φ s.1| := by
  by_contra hnone
  push Not at hnone
  have hlen_pos : (0 : ℝ) < (γ.length : ℝ) := Nat.cast_pos.mpr (List.length_pos_of_ne_nil hne)
  have hlt := abs_walkSum_lt_length_mul_bound (ω - d0 G φ) γ hne
    (|walkSum ω γ| / (γ.length : ℝ)) (fun s hs => hnone s hs)
  have hres : walkSum (ω - d0 G φ) γ = walkSum ω γ := by
    rw [walkSum_sub, d0_cycleSum_zero G φ hγ, sub_zero]
  rw [hres, mul_div_cancel₀ _ hlen_pos.ne'] at hlt
  exact lt_irrefl _ hlt

/-- Directed `m`-cycle graph on `Fin m` (`m ≥ 1`): edge `i` goes `i → (i + 1) mod m`. -/
def cycleGraph (m : ℕ) (hm : 0 < m) : DirGraph (Fin m) (Fin m) where
  src i := i
  tgt i := ⟨(i.1 + 1) % m, Nat.mod_lt _ hm⟩

/-- Next vertex on the directed `m`-cycle. -/
def cycNext {m : ℕ} (hm : 0 < m) (v : Fin m) : Fin m :=
  ⟨(v.val + 1) % m, Nat.mod_lt _ hm⟩

/-- Cyclic distance starting at `cycNext hm eStar`. -/
def cycDist {m : ℕ} (eStar v : Fin m) : ℕ :=
  (v.val + m - (eStar.val + 1) % m) % m

private lemma cycDist_lt {m : ℕ} (eStar v : Fin m) : cycDist eStar v < m :=
  Nat.mod_lt _ (Nat.zero_lt_of_lt eStar.isLt)

private lemma cycDist_cycNext_of_ne {m : ℕ} (hm : 0 < m) (eStar e : Fin m) (hne : e ≠ eStar) :
    cycDist eStar (cycNext hm e) = cycDist eStar e + 1 := by
  have hne_val : e.val ≠ eStar.val := fun h => hne (Fin.ext h)
  have he := e.isLt; have hs := eStar.isLt
  unfold cycDist cycNext; dsimp only
  by_cases h1 : eStar.val + 1 < m <;> by_cases h2 : e.val + 1 < m
  · rw [Nat.mod_eq_of_lt h1, Nat.mod_eq_of_lt h2]
    by_cases hcmp : e.val < eStar.val
    · have ha : e.val + 1 + m - (eStar.val + 1) < m := by omega
      have hb : e.val + m - (eStar.val + 1) < m := by omega
      rw [Nat.mod_eq_of_lt ha, Nat.mod_eq_of_lt hb]; omega
    · have ha : e.val + 1 + m - (eStar.val + 1) = (e.val - eStar.val) + m := by omega
      have hb : e.val + m - (eStar.val + 1) = (e.val - eStar.val - 1) + m := by omega
      rw [ha, hb, Nat.add_mod_right, Nat.add_mod_right,
        Nat.mod_eq_of_lt (by omega), Nat.mod_eq_of_lt (by omega)]; omega
  · have he_eq : e.val + 1 = m := by omega
    rw [Nat.mod_eq_of_lt h1, he_eq, Nat.mod_self]
    have ha : 0 + m - (eStar.val + 1) < m := by omega
    have hb : e.val + m - (eStar.val + 1) = (e.val - eStar.val - 1) + m := by omega
    rw [Nat.mod_eq_of_lt ha, hb, Nat.add_mod_right, Nat.mod_eq_of_lt (by omega)]; omega
  · have hs_eq : eStar.val + 1 = m := by omega
    rw [hs_eq, Nat.mod_self, Nat.mod_eq_of_lt h2, Nat.sub_zero, Nat.sub_zero]
    rw [Nat.add_mod_right, Nat.add_mod_right, Nat.mod_eq_of_lt h2, Nat.mod_eq_of_lt he]
  · omega

/-- Cyclic reindexing equivalence `Fin m ≃ Fin m` starting at `cycNext hm eStar`. -/
def cycShift {m : ℕ} (hm : 0 < m) (eStar : Fin m) : Fin m ≃ Fin m where
  toFun j := ⟨((eStar.val + 1) + j.val) % m, Nat.mod_lt _ hm⟩
  invFun v := ⟨cycDist eStar v, cycDist_lt eStar v⟩
  left_inv j := by
    apply Fin.ext; dsimp only [cycDist]
    have hj := j.isLt; have hs := eStar.isLt
    by_cases h1 : eStar.val + 1 < m
    · rw [Nat.mod_eq_of_lt h1]
      by_cases h2 : eStar.val + 1 + j.val < m
      · rw [Nat.mod_eq_of_lt h2]
        have hsub : eStar.val + 1 + j.val + m - (eStar.val + 1) = j.val + m := by omega
        rw [hsub, Nat.add_mod_right, Nat.mod_eq_of_lt hj]
      · have hmod : (eStar.val + 1 + j.val) % m = eStar.val + 1 + j.val - m := by
          have hsplit : eStar.val + 1 + j.val = (eStar.val + 1 + j.val - m) + m := by omega
          conv_lhs => rw [hsplit]
          rw [Nat.add_mod_right, Nat.mod_eq_of_lt (by omega)]
        rw [hmod]
        have hsub : eStar.val + 1 + j.val - m + m - (eStar.val + 1) = j.val := by omega
        rw [hsub, Nat.mod_eq_of_lt hj]
    · have hs_eq : eStar.val + 1 = m := by omega
      rw [hs_eq, Nat.mod_self, Nat.sub_zero, Nat.add_comm m j.val, Nat.add_mod_right,
        Nat.add_mod_right, Nat.mod_eq_of_lt hj, Nat.mod_eq_of_lt hj]
  right_inv v := by
    apply Fin.ext; dsimp only [cycDist]
    have hv := v.isLt; have hs := eStar.isLt
    by_cases h1 : eStar.val + 1 < m
    · rw [Nat.mod_eq_of_lt h1]
      by_cases hcmp : v.val < eStar.val + 1
      · have hb : v.val + m - (eStar.val + 1) < m := by omega
        rw [Nat.mod_eq_of_lt hb]
        have hadd : eStar.val + 1 + (v.val + m - (eStar.val + 1)) = v.val + m := by omega
        rw [hadd, Nat.add_mod_right, Nat.mod_eq_of_lt hv]
      · have hb : v.val + m - (eStar.val + 1) = (v.val - (eStar.val + 1)) + m := by omega
        have hlt : v.val - (eStar.val + 1) < m := by omega
        rw [hb, Nat.add_mod_right, Nat.mod_eq_of_lt hlt]
        have hadd : eStar.val + 1 + (v.val - (eStar.val + 1)) = v.val := by omega
        rw [hadd, Nat.mod_eq_of_lt hv]
    · have hs_eq : eStar.val + 1 = m := by omega
      rw [hs_eq, Nat.mod_self, Nat.sub_zero, Nat.add_mod_right, Nat.mod_eq_of_lt hv,
        Nat.add_comm m v.val, Nat.add_mod_right, Nat.mod_eq_of_lt hv]

private lemma cycle_d0_sum_zero {m : ℕ} (hm : 0 < m) (φ : Fin m → ℝ) :
    ∑ e : Fin m, d0 (cycleGraph m hm) φ e = 0 := by
  let σ : Fin m ≃ Fin m :=
    { toFun := cycNext hm
      invFun := fun v => ⟨(v.val + m - 1) % m, Nat.mod_lt _ hm⟩
      left_inv := fun v => by
        apply Fin.ext; dsimp only [cycNext]
        have hv := v.isLt
        by_cases h1 : v.val + 1 < m
        · rw [Nat.mod_eq_of_lt h1]
          have hsub : v.val + 1 + m - 1 = v.val + m := by omega
          rw [hsub, Nat.add_mod_right, Nat.mod_eq_of_lt hv]
        · have heq : v.val + 1 = m := by omega
          rw [heq, Nat.mod_self, Nat.zero_add, Nat.mod_eq_of_lt (by omega)]; omega
      right_inv := fun v => by
        apply Fin.ext; dsimp only [cycNext]
        have hv := v.isLt
        by_cases h0 : v.val = 0
        · rw [h0, Nat.zero_add, Nat.mod_eq_of_lt (by omega : m - 1 < m)]
          have hadd : m - 1 + 1 = m := by omega
          rw [hadd, Nat.mod_self]
        · have hsub : v.val + m - 1 = (v.val - 1) + m := by omega
          rw [hsub, Nat.add_mod_right, Nat.mod_eq_of_lt (by omega : v.val - 1 < m)]
          have hadd : v.val - 1 + 1 = v.val := by omega
          rw [hadd, Nat.mod_eq_of_lt hv] }
  unfold d0 cycleGraph
  rw [Finset.sum_sub_distrib]
  have hbij : ∑ e : Fin m, φ (σ e) = ∑ e : Fin m, φ e :=
    Fintype.sum_equiv σ (fun e => φ (σ e)) φ (fun _ => rfl)
  change (∑ e : Fin m, φ (σ e)) - ∑ e : Fin m, φ e = 0
  rw [hbij, sub_self]

/-- Total resistance `R_tot(W) = ∑ e, (W e)⁻¹` around the `m`-cycle. -/
def cycleTotalResistance {m : ℕ} (W : Fin m → ℝ) : ℝ :=
  ∑ e : Fin m, (W e)⁻¹

/-- Explicit weighted harmonic 1-cochain on the `m`-cycle: `h_W(e) = (H / R_tot) * (W e)⁻¹`. -/
def cycleWeightedHarmonic {m : ℕ} (W ω : Fin m → ℝ) (e : Fin m) : ℝ :=
  ((∑ j : Fin m, ω j) / cycleTotalResistance W) * (W e)⁻¹

private lemma cycleTotalResistance_pos {m : ℕ} (hm : 0 < m) {W : Fin m → ℝ} (hW : ∀ e, 0 < W e) :
    0 < cycleTotalResistance W := by
  unfold cycleTotalResistance
  let e0 : Fin m := ⟨0, hm⟩
  have hsplit := Finset.add_sum_erase Finset.univ (fun e : Fin m => (W e)⁻¹) (Finset.mem_univ e0)
  have hrest : 0 ≤ ∑ e ∈ Finset.univ.erase e0, (W e)⁻¹ :=
    Finset.sum_nonneg fun e _ => (inv_pos.mpr (hW e)).le
  linarith [inv_pos.mpr (hW e0)]

private lemma cycle_weighted_harmonic_normSq {m : ℕ} (hm : 0 < m) {W : Fin m → ℝ}
    (hW : ∀ e, 0 < W e) (ω : Fin m → ℝ) :
    onsagerNormSq W (cycleWeightedHarmonic W ω) =
      (∑ e : Fin m, ω e) ^ 2 / cycleTotalResistance W := by
  unfold onsagerNormSq cycleWeightedHarmonic
  have hterm : ∀ e : Fin m,
      W e * (((∑ j : Fin m, ω j) / cycleTotalResistance W) * (W e)⁻¹) ^ 2 =
        ((∑ j : Fin m, ω j) / cycleTotalResistance W) ^ 2 * (W e)⁻¹ := fun e => by
    field_simp [(hW e).ne']
  rw [Finset.sum_congr rfl fun e _ => hterm e, ← Finset.mul_sum]
  change ((∑ j : Fin m, ω j) / cycleTotalResistance W) ^ 2 * cycleTotalResistance W =
    (∑ e : Fin m, ω e) ^ 2 / cycleTotalResistance W
  field_simp [(cycleTotalResistance_pos hm hW).ne']

/-- Constructive false-equilibrium potential on `cycleGraph m hm` after holding out edge `eStar`. -/
def cycleSuppressedReactionPotential {m : ℕ} (hm : 0 < m) (ω : Fin m → ℝ) (eStar : Fin m)
    (v : Fin m) : ℝ :=
  ∑ j : Fin (cycDist eStar v), ω (cycShift hm eStar ⟨j.val, lt_trans j.isLt (cycDist_lt eStar v)⟩)

private lemma cycle_suppressed_potential_exact {m : ℕ} (hm : 0 < m) (ω : Fin m → ℝ) (eStar : Fin m) :
    (∀ e : Fin m, e ≠ eStar →
      (ω - d0 (cycleGraph m hm) (cycleSuppressedReactionPotential hm ω eStar)) e = 0) ∧
    (ω - d0 (cycleGraph m hm) (cycleSuppressedReactionPotential hm ω eStar)) eStar =
      ∑ e : Fin m, ω e := by
  have hsum_cast : ∀ (m₁ m₂ : ℕ) (heq : m₁ = m₂) (hm₁ : m₁ ≤ m) (hm₂ : m₂ ≤ m),
      (∑ j : Fin m₁, ω (cycShift hm eStar ⟨j.val, lt_of_lt_of_le j.isLt hm₁⟩)) =
        ∑ j : Fin m₂, ω (cycShift hm eStar ⟨j.val, lt_of_lt_of_le j.isLt hm₂⟩) := by
    intro m₁ m₂ heq _ _; subst heq; rfl
  have hobs : ∀ e : Fin m, e ≠ eStar →
      (ω - d0 (cycleGraph m hm) (cycleSuppressedReactionPotential hm ω eStar)) e = 0 := by
    intro e hne
    simp only [Pi.sub_apply]
    unfold d0 cycleGraph cycleSuppressedReactionPotential
    dsimp only
    have hstep : cycDist eStar (cycNext hm e) = cycDist eStar e + 1 :=
      cycDist_cycNext_of_ne hm eStar e hne
    have hle1 : cycDist eStar e + 1 ≤ m := by
      have := cycDist_lt eStar (cycNext hm e); omega
    have hrew := hsum_cast (cycDist eStar (cycNext hm e)) (cycDist eStar e + 1) hstep
      (cycDist_lt eStar (cycNext hm e)).le hle1
    change ω e - ((∑ j : Fin (cycDist eStar (cycNext hm e)),
        ω (cycShift hm eStar ⟨j.val, lt_trans j.isLt (cycDist_lt eStar (cycNext hm e))⟩)) -
      ∑ j : Fin (cycDist eStar e),
        ω (cycShift hm eStar ⟨j.val, lt_trans j.isLt (cycDist_lt eStar e)⟩)) = 0
    rw [hrew, Fin.sum_univ_castSucc]
    have hlast : cycShift hm eStar ⟨cycDist eStar e, cycDist_lt eStar e⟩ = e :=
      (cycShift hm eStar).apply_symm_apply e
    simp only [Fin.val_castSucc, Fin.val_last, hlast]
    have hsum_same :
        (∑ x : Fin (cycDist eStar e),
            ω (cycShift hm eStar ⟨x.val, lt_of_lt_of_le (Nat.lt_succ_of_lt x.isLt) hle1⟩)) =
          ∑ j : Fin (cycDist eStar e),
            ω (cycShift hm eStar ⟨j.val, lt_trans j.isLt (cycDist_lt eStar e)⟩) := rfl
    rw [hsum_same]; ring
  refine ⟨hobs, ?_⟩
  have htot : ∑ e : Fin m, (ω - d0 (cycleGraph m hm) (cycleSuppressedReactionPotential hm ω eStar)) e =
      ∑ e : Fin m, ω e := by
    simp only [Pi.sub_apply, Finset.sum_sub_distrib, cycle_d0_sum_zero hm, sub_zero]
  have hsplit := Finset.add_sum_erase Finset.univ
    (fun e : Fin m => (ω - d0 (cycleGraph m hm) (cycleSuppressedReactionPotential hm ω eStar)) e)
    (Finset.mem_univ eStar)
  have herase : ∑ e ∈ Finset.univ.erase eStar,
      (ω - d0 (cycleGraph m hm) (cycleSuppressedReactionPotential hm ω eStar)) e = 0 :=
    Finset.sum_eq_zero fun e he => hobs e (Finset.ne_of_mem_erase he)
  linarith

private lemma cycle_zero_obs_forces_full_holonomy {m : ℕ} (hm : 0 < m) {W : Fin m → ℝ}
    (hW : ∀ e, 0 < W e) (ω : Fin m → ℝ) (eStar : Fin m) (φ : Fin m → ℝ)
    (hobs : ∀ e : Fin m, e ≠ eStar → (ω - d0 (cycleGraph m hm) φ) e = 0) :
    (ω - d0 (cycleGraph m hm) φ) eStar = ∑ e : Fin m, ω e ∧
    housekeepingEPR (cycleGraph m hm) W ω φ =
      (W eStar * cycleTotalResistance W) * onsagerNormSq W (cycleWeightedHarmonic W ω) := by
  have htot : ∑ e : Fin m, (ω - d0 (cycleGraph m hm) φ) e = ∑ e : Fin m, ω e := by
    simp only [Pi.sub_apply, Finset.sum_sub_distrib, cycle_d0_sum_zero hm, sub_zero]
  have hsplit := Finset.add_sum_erase Finset.univ
    (fun e : Fin m => (ω - d0 (cycleGraph m hm) φ) e) (Finset.mem_univ eStar)
  have herase : ∑ e ∈ Finset.univ.erase eStar, (ω - d0 (cycleGraph m hm) φ) e = 0 :=
    Finset.sum_eq_zero fun e he => hobs e (Finset.ne_of_mem_erase he)
  have heStar : (ω - d0 (cycleGraph m hm) φ) eStar = ∑ e : Fin m, ω e := by linarith
  have hepr : housekeepingEPR (cycleGraph m hm) W ω φ = W eStar * (∑ e : Fin m, ω e) ^ 2 := by
    unfold housekeepingEPR onsagerNormSq
    have herase2 : ∑ e ∈ Finset.univ.erase eStar, W e * ((ω - d0 (cycleGraph m hm) φ) e) ^ 2 = 0 :=
      Finset.sum_eq_zero fun e he => by
        rw [hobs e (Finset.ne_of_mem_erase he), zero_pow two_ne_zero, mul_zero]
    rw [← Finset.add_sum_erase Finset.univ (fun e : Fin m => W e * ((ω - d0 (cycleGraph m hm) φ) e) ^ 2)
      (Finset.mem_univ eStar), heStar, herase2, add_zero]
  have hR_pos := cycleTotalResistance_pos hm hW
  have hnorm := cycle_weighted_harmonic_normSq hm hW ω
  refine ⟨heStar, ?_⟩
  rw [hepr, hnorm]
  field_simp [hR_pos.ne']

/-- A `K`-class family of unit-norm vectors in `E`. -/
def IsUnitFamily {E : Type*} [NormedAddCommGroup E] {K : ℕ} (w : Fin K → E) : Prop :=
  ∀ i : Fin K, ‖w i‖ = 1

/-- Simplex Equiangular Tight Frame off-diagonal inner product `-1 / (K - 1)`. -/
def simplexCoherence (K : ℕ) : ℝ :=
  -(1 / ((K : ℝ) - 1))

/-- A unit family `w : Fin K → E` forms a Simplex Equiangular Tight Frame (ETF). -/
def IsSimplexETF {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] {K : ℕ}
    (w : Fin K → E) : Prop :=
  IsUnitFamily w ∧ ∀ i j : Fin K, i ≠ j → inner ℝ (w i) (w j) = simplexCoherence K

private lemma inner_eq_one_iff_eq_of_unit {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] {u v : E} (hu : ‖u‖ = 1) (hv : ‖v‖ = 1) :
    inner ℝ u v = 1 ↔ u = v := by
  constructor
  · intro h
    have hsq : ‖u - v‖ ^ 2 = 0 := by rw [norm_sub_sq_real, hu, hv, h]; ring
    have hnorm : ‖u - v‖ = 0 := by nlinarith [norm_nonneg (u - v)]
    exact sub_eq_zero.mp (norm_eq_zero.mp hnorm)
  · rintro rfl; rw [real_inner_self_eq_norm_sq, hu]; norm_num

/-- Canonical Simplex ETF realization in `EuclideanSpace ℝ (Fin K)`. -/
def canonicalSimplexETF (K : ℕ) (i : Fin K) : EuclideanSpace ℝ (Fin K) :=
  Real.sqrt ((K : ℝ) / ((K : ℝ) - 1)) •
    (EuclideanSpace.single i (1 : ℝ) -
      ((K : ℝ)⁻¹) • ∑ j : Fin K, EuclideanSpace.single j (1 : ℝ))

private lemma canonicalSimplexETF_inner {K : ℕ} (hK : 2 ≤ K) (i j : Fin K) :
    inner ℝ (canonicalSimplexETF K i) (canonicalSimplexETF K j) =
      if i = j then 1 else simplexCoherence K := by
  unfold canonicalSimplexETF simplexCoherence
  have hKpos : (0 : ℝ) < (K : ℝ) := by exact_mod_cast (show 0 < K by omega)
  have hKm1 : (0 : ℝ) < (K : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (K : ℝ) := by exact_mod_cast hK
    linarith
  have hsingle : ∀ a b : Fin K,
      inner ℝ (EuclideanSpace.single a (1 : ℝ)) (EuclideanSpace.single b (1 : ℝ)) =
        if a = b then (1 : ℝ) else 0 := fun a b => by
    rw [EuclideanSpace.inner_single_left]; simp [PiLp.single_apply]
  let s : EuclideanSpace ℝ (Fin K) := ∑ l : Fin K, EuclideanSpace.single l (1 : ℝ)
  have h1 : inner ℝ (EuclideanSpace.single i (1 : ℝ)) s = 1 := by
    rw [inner_sum]; simp_rw [hsingle]; simp
  have h2 : inner ℝ s (EuclideanSpace.single j (1 : ℝ)) = 1 := by
    rw [real_inner_comm, inner_sum]; simp_rw [hsingle]; simp
  have h3 : inner ℝ s s = (K : ℝ) := by
    rw [sum_inner]
    have hrow : ∀ a : Fin K, inner ℝ (EuclideanSpace.single a (1 : ℝ)) s = 1 := fun a => by
      rw [inner_sum]; simp_rw [hsingle]; simp
    simp_rw [hrow]; simp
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
      hsingle, h1, h2, h3]
    field_simp [hKpos.ne']; ring
  change Real.sqrt ((K : ℝ) / ((K : ℝ) - 1)) *
      (Real.sqrt ((K : ℝ) / ((K : ℝ) - 1)) *
        inner ℝ (EuclideanSpace.single i (1 : ℝ) - (K : ℝ)⁻¹ • s)
          (EuclideanSpace.single j (1 : ℝ) - (K : ℝ)⁻¹ • s)) = _
  rw [← mul_assoc, hscale, hexp]
  split_ifs with hij
  · field_simp [hKpos.ne', hKm1.ne']
  · field_simp [hKpos.ne', hKm1.ne']; ring

private lemma canonicalSimplexETF_isSimplexETF {K : ℕ} (hK : 2 ≤ K) :
    IsSimplexETF (canonicalSimplexETF K) := by
  refine ⟨fun i => ?_, fun i j hne => by rw [canonicalSimplexETF_inner hK i j, if_neg hne]⟩
  have hsq : ‖canonicalSimplexETF K i‖ ^ 2 = 1 := by
    rw [← real_inner_self_eq_norm_sq, canonicalSimplexETF_inner hK i i, if_pos rfl]
  nlinarith [norm_nonneg (canonicalSimplexETF K i)]

/-- Feature Gram matrix `G = Fᵀ * F`. -/
def gram {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ) : Matrix (Fin M) (Fin M) ℝ :=
  F.transpose * F

/-- Frame operator `S = F * Fᵀ` on `ℝ^d`. -/
def frameOp {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ) : Matrix (Fin d) (Fin d) ℝ :=
  F * F.transpose

/-- A dictionary of `M` unit-norm feature columns in `ℝ^d`: `∀ j, (Fᵀ F) j j = 1`. -/
def IsUnitDictionary {d M : ℕ} (F : Matrix (Fin d) (Fin M) ℝ) : Prop :=
  ∀ j : Fin M, gram F j j = 1

/-- Squared Welch coherence threshold `μ_W² = (M - d) / (d * (M - 1))`. -/
def welchSq (d M : ℕ) : ℝ :=
  ((M : ℝ) - (d : ℝ)) / ((d : ℝ) * ((M : ℝ) - 1))

/-- Welch coherence threshold `μ_W = √((M - d) / (d * (M - 1)))`. -/
def welchBound (d M : ℕ) : ℝ :=
  Real.sqrt (welchSq d M)

private lemma trace_sq_of_symm {k : ℕ} (S : Matrix (Fin k) (Fin k) ℝ) (hsym : S.transpose = S) :
    (S * S).trace = ∑ a : Fin k, ∑ b : Fin k, (S a b) ^ 2 := by
  simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply]
  refine Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => ?_
  have hab : S b a = S a b := by
    have := congrFun (congrFun hsym a) b
    simpa [Matrix.transpose_apply] using this
  rw [hab, sq]

private lemma welch_coherence_abs_floor {d M : ℕ} (hd : 0 < d) (hM : d < M)
    (F : Matrix (Fin d) (Fin M) ℝ) (hunit : IsUnitDictionary F) :
    ∃ i j : Fin M, i ≠ j ∧ welchBound d M ≤ |gram F i j| := by
  have hd_ne : (d : ℝ) ≠ 0 := (Nat.cast_pos.mpr hd).ne'
  have htr_eq : (gram F * gram F).trace = (frameOp F * frameOp F).trace := by
    unfold gram frameOp
    calc (F.transpose * F * (F.transpose * F)).trace
        = (F.transpose * (F * F.transpose * F)).trace := by simp [Matrix.mul_assoc]
      _ = (F * F.transpose * F * F.transpose).trace := Matrix.trace_mul_comm _ _
      _ = (F * F.transpose * (F * F.transpose)).trace := by simp [Matrix.mul_assoc]
  have htr_S : (frameOp F).trace = (M : ℝ) := by
    unfold frameOp; rw [Matrix.trace_mul_comm]
    change (gram F).trace = (M : ℝ)
    simp only [Matrix.trace, Matrix.diag]
    rw [Finset.sum_congr rfl fun j _ => hunit j]; simp
  have hS_sym : (frameOp F).transpose = frameOp F := by
    unfold frameOp; rw [Matrix.transpose_mul, Matrix.transpose_transpose]
  have hG_sym : (gram F).transpose = gram F := by
    unfold gram; rw [Matrix.transpose_mul, Matrix.transpose_transpose]
  have hS_sq : (M : ℝ) ^ 2 / (d : ℝ) ≤ (frameOp F * frameOp F).trace := by
    let c : ℝ := (M : ℝ) / (d : ℝ)
    let D : Matrix (Fin d) (Fin d) ℝ := frameOp F - c • (1 : Matrix (Fin d) (Fin d) ℝ)
    have hDsym : D.transpose = D := by
      dsimp only [D]; rw [Matrix.transpose_sub, Matrix.transpose_smul, Matrix.transpose_one, hS_sym]
    have hDnn : 0 ≤ (D * D).trace := by
      rw [trace_sq_of_symm D hDsym]
      exact Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => sq_nonneg _
    have hDexp : (D * D).trace = (frameOp F * frameOp F).trace - (M : ℝ) ^ 2 / (d : ℝ) := by
      dsimp only [D]
      simp only [Matrix.sub_mul, Matrix.mul_sub, Matrix.smul_mul, Matrix.mul_smul,
        Matrix.one_mul, Matrix.mul_one, Matrix.trace_sub, Matrix.trace_smul, htr_S]
      have htr1 : (1 : Matrix (Fin d) (Fin d) ℝ).trace = (d : ℝ) := by simp [Matrix.trace]
      rw [htr1]; simp only [smul_eq_mul, c]; field_simp [hd_ne]; ring
    linarith
  have hG_exp : (gram F * gram F).trace =
      (M : ℝ) + ∑ i : Fin M, ∑ j ∈ Finset.univ.erase i, (gram F i j) ^ 2 := by
    rw [trace_sq_of_symm (gram F) hG_sym]
    have hsplit : ∀ i : Fin M,
        (∑ j : Fin M, (gram F i j) ^ 2) =
          (1 : ℝ) + ∑ j ∈ Finset.univ.erase i, (gram F i j) ^ 2 := fun i => by
      rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i), hunit i, one_pow]
    simp_rw [hsplit, Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ,
      Fintype.card_fin, nsmul_eq_mul, mul_one]
  have hge : (M : ℝ) * ((M : ℝ) - (d : ℝ)) / (d : ℝ) ≤
      ∑ i : Fin M, ∑ j ∈ Finset.univ.erase i, (gram F i j) ^ 2 := by
    have halg : (M : ℝ) ^ 2 / (d : ℝ) - (M : ℝ) = (M : ℝ) * ((M : ℝ) - (d : ℝ)) / (d : ℝ) := by
      field_simp [hd_ne]
    linarith
  have hsq_exists : ∃ i j : Fin M, i ≠ j ∧ welchSq d M ≤ (gram F i j) ^ 2 := by
    by_contra hnone; push Not at hnone
    have hM1 : 1 ≤ M := by omega
    have hstrict : (∑ i : Fin M, ∑ j ∈ Finset.univ.erase i, (gram F i j) ^ 2) <
        ∑ i : Fin M, ∑ _j ∈ Finset.univ.erase i, welchSq d M := by
      refine Finset.sum_lt_sum (fun i _ => Finset.sum_le_sum fun j hj =>
        (hnone i j (Finset.ne_of_mem_erase hj).symm).le)
        ⟨⟨0, by omega⟩, Finset.mem_univ _, Finset.sum_lt_sum
          (fun j hj => (hnone ⟨0, by omega⟩ j (Finset.ne_of_mem_erase hj).symm).le)
          ⟨⟨1, by omega⟩, Finset.mem_erase.mpr ⟨by simp [Fin.ext_iff], Finset.mem_univ _⟩,
            hnone ⟨0, by omega⟩ ⟨1, by omega⟩ (by simp [Fin.ext_iff])⟩⟩
    have hconst : (∑ i : Fin M, ∑ _j ∈ Finset.univ.erase i, welchSq d M) =
        (M : ℝ) * ((M : ℝ) - 1) * welchSq d M := by
      have hin : ∀ i : Fin M, (∑ _j ∈ Finset.univ.erase i, welchSq d M) = ((M : ℝ) - 1) * welchSq d M :=
        fun i => by
          rw [Finset.sum_const, Finset.card_erase_of_mem (Finset.mem_univ i), Finset.card_univ,
            Fintype.card_fin, nsmul_eq_mul, Nat.cast_sub hM1, Nat.cast_one]
      simp_rw [hin, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]; ring
    rw [hconst] at hstrict
    have hM1_ne : (M : ℝ) - 1 ≠ 0 := by
      have : (1 : ℝ) < (M : ℝ) := Nat.one_lt_cast.mpr (by omega); linarith
    have hprod : (M : ℝ) * ((M : ℝ) - 1) * welchSq d M =
        (M : ℝ) * ((M : ℝ) - (d : ℝ)) / (d : ℝ) := by
      unfold welchSq; field_simp [hM1_ne, hd_ne]
    linarith
  rcases hsq_exists with ⟨i, j, hij, hsq⟩
  refine ⟨i, j, hij, ?_⟩
  unfold welchBound
  rw [← Real.sqrt_sq (abs_nonneg (gram F i j)), sq_abs]
  exact Real.sqrt_le_sqrt hsq

end StandalonePrimitives

/-! ## Section 1: KL Divergence, Shannon Entropy, Gibbs Softmax Duality & Tilted-Prior RLHF -/

section GibbsAndRLHF

variable {ι : Type*} [Fintype ι]

/-- Kullback–Leibler divergence `D_KL(p ‖ q) = ∑_i p_i log (p_i / q_i)` (with `0 log 0 = 0`). -/
def klDiv (p q : ι → ℝ) : ℝ :=
  ∑ i : ι, p i * Real.log (p i / q i)

/-- Shannon entropy `H(p) = -∑_i p_i log p_i` (with `0 log 0 = 0`). -/
def shannonEntropy (p : ι → ℝ) : ℝ :=
  -∑ i : ι, p i * Real.log (p i)

/-- Partition function `Z(q, β, r) = ∑_i q_i exp(β r_i)` for a tilted reference prior `q`. -/
def tiltedPartition (q : ι → ℝ) (β : ℝ) (r : ι → ℝ) : ℝ :=
  ∑ i : ι, q i * Real.exp (β * r i)

/-- Exponentially tilted policy `π*(i) = q_i exp(β r_i) / ∑_j q_j exp(β r_j)`. -/
def tiltedSoftmax (q : ι → ℝ) (β : ℝ) (r : ι → ℝ) (i : ι) : ℝ :=
  q i * Real.exp (β * r i) / tiltedPartition q β r

/-- KL-regularized free energy `β⁻¹ log (∑_i q_i exp(β r_i))`. -/
def tiltedFreeEnergy (q : ι → ℝ) (β : ℝ) (r : ι → ℝ) : ℝ :=
  β⁻¹ * Real.log (tiltedPartition q β r)

/-- Self-KL divergence is identically zero for every weight vector `p`. -/
theorem klDiv_self (p : ι → ℝ) : klDiv p p = 0 :=
  Finset.sum_eq_zero fun i _ => by
    by_cases h : p i = 0
    · simp [h]
    · rw [div_self h, Real.log_one, mul_zero]

omit [Fintype ι] in
/-- **Log-Sum Inequality (Finite Positive Reference):**
For any `S : Finset ι` with `p ≥ 0` and `q > 0` on `S` and `∑_{i ∈ S} q_i > 0`:
`(∑_S p) log ((∑_S p) / (∑_S q)) ≤ ∑_S p_i log (p_i / q_i)`. -/
theorem log_sum_inequality (S : Finset ι) (p q : ι → ℝ)
    (hp : ∀ i ∈ S, 0 ≤ p i) (hq : ∀ i ∈ S, 0 < q i) (hQ : 0 < ∑ i ∈ S, q i) :
    (∑ i ∈ S, p i) * Real.log ((∑ i ∈ S, p i) / (∑ i ∈ S, q i)) ≤
      ∑ i ∈ S, p i * Real.log (p i / q i) := by
  set P := ∑ i ∈ S, p i
  set Q := ∑ i ∈ S, q i
  have hP_nn : 0 ≤ P := Finset.sum_nonneg hp
  rcases eq_or_lt_of_le hP_nn with hP0 | hP_pos
  · have hP_zero : P = 0 := hP0.symm
    have hp_zero := (Finset.sum_eq_zero_iff_of_nonneg hp).mp hP_zero
    rw [hP_zero, zero_mul, Finset.sum_eq_zero fun i hi => by rw [hp_zero i hi, zero_mul]]
  · have hterm : ∀ i ∈ S, p i - (P / Q) * q i ≤ p i * Real.log (p i / q i) - p i * Real.log (P / Q) :=
      fun i hi => by
        rcases eq_or_lt_of_le (hp i hi) with hpi0 | hpi_pos
        · rw [← hpi0]; linarith [mul_nonneg (div_nonneg hP_nn hQ.le) (hq i hi).le]
        · have hq_pos := hq i hi
          have hlog := Real.log_le_sub_one_of_pos (div_pos (mul_pos hq_pos hP_pos) (mul_pos hpi_pos hQ))
          rw [show (q i * P) / (p i * Q) = (P / Q) / (p i / q i) by
                field_simp [hq_pos.ne', hpi_pos.ne', hQ.ne'],
            Real.log_div (div_pos hP_pos hQ).ne' (div_pos hpi_pos hq_pos).ne'] at hlog
          have hmul := mul_le_mul_of_nonneg_left hlog hpi_pos.le
          rw [show p i * ((P / Q) / (p i / q i) - 1) = (P / Q) * q i - p i by
            field_simp [hpi_pos.ne', hq_pos.ne', hQ.ne']] at hmul
          linarith
    have hsum := Finset.sum_le_sum hterm
    have hlhs : ∑ i ∈ S, (p i - (P / Q) * q i) = 0 := by
      rw [Finset.sum_sub_distrib, ← Finset.mul_sum]; change P - (P / Q) * Q = 0
      field_simp [hQ.ne']; ring
    rw [hlhs, Finset.sum_sub_distrib, ← Finset.sum_mul] at hsum; linarith

/-- **Gibbs' Inequality (`D_KL(p ‖ q) ≥ 0`):** -/
theorem klDiv_nonneg {p q : ι → ℝ} (hp : IsProbVec p) (hq : IsStrictProbVec q) :
    0 ≤ klDiv p q := by
  have h := log_sum_inequality Finset.univ p q (fun i _ => hp.1 i) (fun i _ => hq.1 i)
    (by rw [hq.2]; norm_num)
  rwa [hp.2, hq.2, div_one, Real.log_one, mul_zero] at h

/-- **Strict Positivity / Exact Zero Characterization (`D_KL(p ‖ q) = 0 ↔ p = q`):** -/
theorem klDiv_eq_zero_iff {p q : ι → ℝ} (hp : IsProbVec p) (hq : IsStrictProbVec q) :
    klDiv p q = 0 ↔ p = q := by
  refine ⟨fun hkl => ?_, fun h => h ▸ klDiv_self p⟩
  have hterm_ge : ∀ i : ι, 0 ≤ p i * Real.log (p i / q i) - (p i - q i) := fun i => by
    rcases eq_or_lt_of_le (hp.1 i) with hpi0 | hpi_pos
    · rw [← hpi0]; linarith [hq.1 i]
    · have hlog := Real.log_le_sub_one_of_pos (div_pos (hq.1 i) hpi_pos)
      rw [show Real.log (q i / p i) = -Real.log (p i / q i) by
        rw [Real.log_div (hq.1 i).ne' hpi_pos.ne', Real.log_div hpi_pos.ne' (hq.1 i).ne']; ring] at hlog
      have hmul := mul_le_mul_of_nonneg_left hlog hpi_pos.le
      rw [show p i * (q i / p i - 1) = q i - p i by field_simp [hpi_pos.ne']] at hmul; linarith
  have hsum_zero : ∑ i : ι, (p i * Real.log (p i / q i) - (p i - q i)) = 0 := by
    rw [Finset.sum_sub_distrib, Finset.sum_sub_distrib, hp.2, hq.2, sub_self, sub_zero]; exact hkl
  have heach := (Finset.sum_eq_zero_iff_of_nonneg fun j _ => hterm_ge j).mp hsum_zero
  funext i; have hi := heach i (Finset.mem_univ i)
  rcases eq_or_lt_of_le (hp.1 i) with hpi0 | hpi_pos
  · exfalso; rw [← hpi0] at hi; linarith [hq.1 i]
  · by_contra hne
    have hstrict := Real.log_lt_sub_one_of_pos (div_pos (hq.1 i) hpi_pos)
      (fun h1 => hne ((div_eq_one_iff_eq hpi_pos.ne').mp h1).symm)
    rw [show Real.log (q i / p i) = -Real.log (p i / q i) by
      rw [Real.log_div (hq.1 i).ne' hpi_pos.ne', Real.log_div hpi_pos.ne' (hq.1 i).ne']; ring] at hstrict
    have hmul := mul_lt_mul_of_pos_left hstrict hpi_pos
    rw [show p i * (q i / p i - 1) = q i - p i by field_simp [hpi_pos.ne']] at hmul; linarith

/-- Shannon entropy of any probability vector is nonnegative (`0 ≤ H(p)`). -/
theorem shannonEntropy_nonneg {p : ι → ℝ} (hp : IsProbVec p) : 0 ≤ shannonEntropy p := by
  unfold shannonEntropy
  have hle : ∑ i : ι, p i * Real.log (p i) ≤ 0 := Finset.sum_nonpos fun i _ => by
    rcases eq_or_lt_of_le (hp.1 i) with h0 | hpos
    · rw [← h0, zero_mul]
    · have hle1 : p i ≤ 1 :=
        (Finset.single_le_sum (fun j _ => hp.1 j) (Finset.mem_univ i)).trans_eq hp.2
      exact mul_nonpos_of_nonneg_of_nonpos hpos.le (Real.log_nonpos hpos.le hle1)
  linarith

/-- Shannon entropy is bounded above by `log |ι|`. -/
theorem shannonEntropy_le_log_card [Nonempty ι] {p : ι → ℝ} (hp : IsProbVec p) :
    shannonEntropy p ≤ Real.log (Fintype.card ι : ℝ) := by
  have hN_pos : (0 : ℝ) < (Fintype.card ι : ℝ) := Nat.cast_pos.mpr Fintype.card_pos
  let u : ι → ℝ := fun _ => (Fintype.card ι : ℝ)⁻¹
  have hu : IsStrictProbVec u := ⟨fun _ => inv_pos.mpr hN_pos, by simp [u, hN_pos.ne']⟩
  have hkl := klDiv_nonneg hp hu
  have hrew : klDiv p u = Real.log (Fintype.card ι : ℝ) - shannonEntropy p := by
    unfold klDiv shannonEntropy
    have hterm : ∀ i : ι,
        p i * Real.log (p i / u i) = p i * Real.log (p i) + p i * Real.log (Fintype.card ι : ℝ) :=
      fun i => by
        rcases eq_or_lt_of_le (hp.1 i) with h0 | hpos
        · rw [← h0]; simp
        · simp only [u, div_inv_eq_mul, Real.log_mul hpos.ne' hN_pos.ne']; ring
    rw [Finset.sum_congr rfl fun i _ => hterm i, Finset.sum_add_distrib, ← Finset.sum_mul, hp.2,
      one_mul]; ring
  linarith

/-- **Exact Gibbs / Legendre–Fenchel Softmax Variational Identity:**
`⟨p, z⟩ + β⁻¹ H(p) = logSumExp β z - β⁻¹ D_KL(p ‖ softmax β z)`. -/
theorem gibbs_variational_identity [Nonempty ι] {p : ι → ℝ} (hp : IsProbVec p)
    (z : ι → ℝ) {β : ℝ} (hβ : 0 < β) :
    (∑ i : ι, p i * z i) + β⁻¹ * shannonEntropy p =
      logSumExp β z - β⁻¹ * klDiv p (softmax β z) := by
  unfold shannonEntropy klDiv logSumExp
  have hterm : ∀ i : ι, p i * Real.log (p i / softmax β z i) =
      p i * Real.log (p i) - β * (p i * z i) + p i * Real.log (∑ j : ι, Real.exp (β * z j)) :=
    fun i => by
      rcases eq_or_lt_of_le (hp.1 i) with h0 | hpos
      · rw [← h0]; simp
      · rw [Real.log_div hpos.ne' (softmax_pos β z i).ne', log_softmax β z i]; ring
  rw [Finset.sum_congr rfl fun i _ => hterm i, Finset.sum_add_distrib, Finset.sum_sub_distrib,
    ← Finset.mul_sum, ← Finset.sum_mul, hp.2, one_mul]
  field_simp [hβ.ne']; ring

/-- **Exact Uniqueness of Softmax as the Entropy-Regularized Linear Readout Maximizer:**
`⟨p, z⟩ + β⁻¹ H(p) ≤ logSumExp β z`, with equality if and only if `p = softmax β z`. -/
theorem softmax_unique_entropy_maximizer [Nonempty ι] {p : ι → ℝ} (hp : IsProbVec p)
    (z : ι → ℝ) {β : ℝ} (hβ : 0 < β) :
    (∑ i : ι, p i * z i) + β⁻¹ * shannonEntropy p ≤ logSumExp β z ∧
      ((∑ i : ι, p i * z i) + β⁻¹ * shannonEntropy p = logSumExp β z ↔ p = softmax β z) := by
  have hs : IsStrictProbVec (softmax β z) := ⟨softmax_pos β z, softmax_sum_one β z⟩
  have hid := gibbs_variational_identity hp z hβ
  have hkl_nn := klDiv_nonneg hp hs
  have hβinv_pos := inv_pos.mpr hβ
  refine ⟨by nlinarith, ⟨fun heq => (klDiv_eq_zero_iff hp hs).mp (by nlinarith),
    fun hp_eq => by subst hp_eq; rw [klDiv_self] at hid; linarith⟩⟩

theorem tiltedPartition_pos [Nonempty ι] {q : ι → ℝ} (hq : ∀ i, 0 < q i) (β : ℝ) (r : ι → ℝ) :
    0 < tiltedPartition q β r :=
  Finset.sum_pos (fun i _ => mul_pos (hq i) (Real.exp_pos (β * r i))) Finset.univ_nonempty

theorem tiltedSoftmax_pos [Nonempty ι] {q : ι → ℝ} (hq : ∀ i, 0 < q i) (β : ℝ) (r : ι → ℝ)
    (i : ι) : 0 < tiltedSoftmax q β r i :=
  div_pos (mul_pos (hq i) (Real.exp_pos (β * r i))) (tiltedPartition_pos hq β r)

theorem tiltedSoftmax_sum_one [Nonempty ι] {q : ι → ℝ} (hq : ∀ i, 0 < q i) (β : ℝ) (r : ι → ℝ) :
    ∑ i : ι, tiltedSoftmax q β r i = 1 := by
  unfold tiltedSoftmax; rw [← Finset.sum_div]; exact div_self (tiltedPartition_pos hq β r).ne'

theorem tiltedSoftmax_isStrictProbVec [Nonempty ι] {q : ι → ℝ} (hq : ∀ i, 0 < q i)
    (β : ℝ) (r : ι → ℝ) : IsStrictProbVec (tiltedSoftmax q β r) :=
  ⟨tiltedSoftmax_pos hq β r, tiltedSoftmax_sum_one hq β r⟩

/-- Uniform reference prior reduces `tiltedSoftmax` identically to `softmax`. -/
theorem tiltedSoftmax_uniform_eq_softmax [Nonempty ι] (β : ℝ) (r : ι → ℝ) :
    tiltedSoftmax (fun _ => (Fintype.card ι : ℝ)⁻¹) β r = softmax β r := by
  have hN_pos : (0 : ℝ) < (Fintype.card ι : ℝ) := Nat.cast_pos.mpr Fintype.card_pos
  funext i; unfold tiltedSoftmax tiltedPartition softmax
  rw [← Finset.mul_sum]; exact mul_div_mul_left _ _ (inv_pos.mpr hN_pos).ne'

/-- **Exact KL-Regularized RLHF Variational Identity:**
`⟨p, r⟩ - β⁻¹ D_KL(p ‖ q) = β⁻¹ log(∑ q_i exp(β r_i)) - β⁻¹ D_KL(p ‖ tiltedSoftmax q β r)`. -/
theorem rlhf_kl_variational_identity [Nonempty ι] {p q : ι → ℝ} (hp : IsProbVec p)
    (hq : ∀ i, 0 < q i) (r : ι → ℝ) {β : ℝ} (hβ : 0 < β) :
    (∑ i : ι, p i * r i) - β⁻¹ * klDiv p q =
      tiltedFreeEnergy q β r - β⁻¹ * klDiv p (tiltedSoftmax q β r) := by
  unfold klDiv tiltedFreeEnergy
  have hZ_pos := tiltedPartition_pos hq β r
  have hterm : ∀ i : ι, p i * Real.log (p i / tiltedSoftmax q β r i) =
      p i * Real.log (p i / q i) - β * (p i * r i) + p i * Real.log (tiltedPartition q β r) :=
    fun i => by
      rcases eq_or_lt_of_le (hp.1 i) with h0 | hpos
      · rw [← h0]; simp
      · have hratio : p i / tiltedSoftmax q β r i =
            (p i / q i) * tiltedPartition q β r / Real.exp (β * r i) := by
          unfold tiltedSoftmax; field_simp [(hq i).ne', hZ_pos.ne', (Real.exp_pos (β * r i)).ne']
        rw [hratio, Real.log_div (mul_pos (div_pos hpos (hq i)) hZ_pos).ne' (Real.exp_pos _).ne',
          Real.log_mul (div_pos hpos (hq i)).ne' hZ_pos.ne', Real.log_exp]; ring
  rw [Finset.sum_congr rfl fun i _ => hterm i, Finset.sum_add_distrib, Finset.sum_sub_distrib,
    ← Finset.mul_sum, ← Finset.sum_mul, hp.2, one_mul]
  field_simp [hβ.ne']; ring

/-- **Unique Optimal Policy of KL-Regularized RLHF (Rafailov et al. 2023):**
`⟨p, r⟩ - β⁻¹ D_KL(p ‖ q) ≤ tiltedFreeEnergy q β r`, with equality iff `p = tiltedSoftmax q β r`. -/
theorem rlhf_kl_optimal_policy [Nonempty ι] {p q : ι → ℝ} (hp : IsProbVec p)
    (hq : ∀ i, 0 < q i) (r : ι → ℝ) {β : ℝ} (hβ : 0 < β) :
    (∑ i : ι, p i * r i) - β⁻¹ * klDiv p q ≤ tiltedFreeEnergy q β r ∧
      ((∑ i : ι, p i * r i) - β⁻¹ * klDiv p q = tiltedFreeEnergy q β r ↔
        p = tiltedSoftmax q β r) := by
  have hπ := tiltedSoftmax_isStrictProbVec hq β r
  have hid := rlhf_kl_variational_identity hp hq r hβ
  have hkl_nn := klDiv_nonneg hp hπ
  have hβinv_pos := inv_pos.mpr hβ
  refine ⟨by nlinarith, ⟨fun heq => (klDiv_eq_zero_iff hp hπ).mp (by nlinarith),
    fun hp_eq => by subst hp_eq; rw [klDiv_self] at hid; linarith⟩⟩

/-- **Exact Jeffreys Divergence Reward-Gain Identity:**
`E_{π*}[r] - E_q[r] = β⁻¹ * (D_KL(π* ‖ q) + D_KL(q ‖ π*)) ≥ 0`. -/
theorem rlhf_kl_jeffreys_reward_gain [Nonempty ι] {q : ι → ℝ} (hq : IsStrictProbVec q)
    (r : ι → ℝ) {β : ℝ} (hβ : 0 < β) :
    (∑ i : ι, tiltedSoftmax q β r i * r i) - (∑ i : ι, q i * r i) =
      β⁻¹ * (klDiv (tiltedSoftmax q β r) q + klDiv q (tiltedSoftmax q β r)) ∧
      ∑ i : ι, q i * r i ≤ ∑ i : ι, tiltedSoftmax q β r i * r i := by
  have hπ := tiltedSoftmax_isStrictProbVec hq.1 β r
  have h1 := rlhf_kl_variational_identity hπ.toProbVec hq.1 r hβ
  have h2 := rlhf_kl_variational_identity hq.toProbVec hq.1 r hβ
  rw [klDiv_self, mul_zero, sub_zero] at h1 h2
  have hgain : (∑ i : ι, tiltedSoftmax q β r i * r i) - (∑ i : ι, q i * r i) =
      β⁻¹ * (klDiv (tiltedSoftmax q β r) q + klDiv q (tiltedSoftmax q β r)) := by linarith
  have hkl1 := klDiv_nonneg hπ.toProbVec hq
  have hkl2 := klDiv_nonneg hq.toProbVec hπ
  have hβinv_nn := (inv_pos.mpr hβ).le
  exact ⟨hgain, by nlinarith⟩

end GibbsAndRLHF

/-! ## Section 2: Elementary Pinsker's Inequality, Sharpness of Constant `2` & RLHF Drift -/

section PinskerAndDrift

/-- Boundary case `a = 0` of binary Pinsker: `2 b² ≤ -log (1 - b)` for `b ∈ [0, 1)`. -/
private theorem binary_kl_zero_ge_two_sq {b : ℝ} (hb0 : 0 ≤ b) (hb1 : b < 1) :
    2 * b ^ 2 ≤ -Real.log (1 - b) := by
  let g : ℝ → ℝ := fun t => -Real.log (1 - t) - 2 * t ^ 2
  have hderiv : ∀ t ∈ Set.Icc (0 : ℝ) b, HasDerivAt g ((1 - 2 * t) ^ 2 / (1 - t)) t := fun t ht => by
    have h1t : 0 < 1 - t := by linarith [ht.2, hb1]
    exact ((((hasDerivAt_id t).const_sub (1 : ℝ)).log h1t.ne').neg.sub
      ((hasDerivAt_pow 2 t).const_mul (2 : ℝ))).congr_deriv (by simp; field_simp [h1t.ne']; ring)
  have hmono : MonotoneOn g (Set.Icc 0 b) := monotoneOn_of_deriv_nonneg (convex_Icc 0 b)
    (fun t ht => (hderiv t ht).continuousAt.continuousWithinAt)
    (fun t ht => (hderiv t (interior_subset ht)).differentiableAt.differentiableWithinAt)
    (fun t ht => by
      have ht_icc := interior_subset ht
      rw [(hderiv t ht_icc).deriv]; exact div_nonneg (sq_nonneg _) (by linarith [ht_icc.2, hb1]))
  have h0b := hmono ⟨le_rfl, hb0⟩ ⟨hb0, le_rfl⟩ hb0
  have hg0 : g 0 = 0 := by simp [g]
  dsimp only [g] at h0b; linarith

/-- **Elementary Binary Pinsker Inequality:**
For all `a ∈ [0, 1]` and `b ∈ (0, 1)`,
`2 (a - b)² ≤ a log (a / b) + (1 - a) log ((1 - a) / (1 - b))`. -/
theorem binary_kl_ge_two_sq {a b : ℝ} (ha0 : 0 ≤ a) (ha1 : a ≤ 1) (hb0 : 0 < b) (hb1 : b < 1) :
    2 * (a - b) ^ 2 ≤ a * Real.log (a / b) + (1 - a) * Real.log ((1 - a) / (1 - b)) := by
  rcases eq_or_lt_of_le ha0 with rfl | ha_pos
  · simpa [Real.log_inv] using binary_kl_zero_ge_two_sq hb0.le hb1
  rcases eq_or_lt_of_le ha1 with rfl | ha_lt1
  · have h := binary_kl_zero_ge_two_sq (sub_nonneg.mpr hb1.le) (by linarith : 1 - b < 1)
    rw [show 1 - (1 - b) = b by ring] at h; simpa [Real.log_inv] using h
  · let g : ℝ → ℝ := fun t =>
      a * Real.log a - a * Real.log t + (1 - a) * Real.log (1 - a) - (1 - a) * Real.log (1 - t) -
        2 * (a - t) ^ 2
    have hg_eq : ∀ t : ℝ, 0 < t → t < 1 →
        g t = a * Real.log (a / t) + (1 - a) * Real.log ((1 - a) / (1 - t)) - 2 * (a - t) ^ 2 :=
      fun t ht0 ht1 => by
        dsimp only [g]
        rw [Real.log_div ha_pos.ne' ht0.ne',
          Real.log_div (sub_pos.mpr ha_lt1).ne' (sub_pos.mpr ht1).ne']; ring
    have hderiv : ∀ t : ℝ, 0 < t → t < 1 →
        HasDerivAt g ((t - a) * (1 - 2 * t) ^ 2 / (t * (1 - t))) t :=
      fun t ht0 ht1 => by
        have h1t : 0 < 1 - t := sub_pos.mpr ht1
        have hcomb := ((((hasDerivAt_const t (a * Real.log a)).sub
          ((Real.hasDerivAt_log ht0.ne').const_mul a)).add
          (hasDerivAt_const t ((1 - a) * Real.log (1 - a)))).sub
          ((((hasDerivAt_id t).const_sub (1 : ℝ)).log h1t.ne').const_mul (1 - a))).sub
          ((((hasDerivAt_id t).const_sub a).pow 2).const_mul (2 : ℝ))
        exact hcomb.congr_deriv (by simp; field_simp [ht0.ne', h1t.ne']; ring)
    have hga : g a = 0 := by
      rw [hg_eq a ha_pos ha_lt1, div_self ha_pos.ne', div_self (sub_pos.mpr ha_lt1).ne',
        Real.log_one]; ring
    have hgb_nonneg : 0 ≤ g b := by
      rcases le_total b a with hba | hab
      · have hanti : AntitoneOn g (Set.Icc b a) := antitoneOn_of_deriv_nonpos (convex_Icc b a)
          (fun t ht => (hderiv t (lt_of_lt_of_le hb0 ht.1) (lt_of_le_of_lt ht.2 ha_lt1)).continuousAt.continuousWithinAt)
          (fun t ht => (hderiv t (lt_of_lt_of_le hb0 (interior_subset ht).1)
            (lt_of_le_of_lt (interior_subset ht).2 ha_lt1)).differentiableAt.differentiableWithinAt)
          (fun t ht => by
            have ht_icc := interior_subset ht
            have ht0 := lt_of_lt_of_le hb0 ht_icc.1; have ht1 := lt_of_le_of_lt ht_icc.2 ha_lt1
            rw [(hderiv t ht0 ht1).deriv]
            exact div_nonpos_of_nonpos_of_nonneg
              (mul_nonpos_of_nonpos_of_nonneg (sub_nonpos.mpr ht_icc.2) (sq_nonneg _))
              (mul_pos ht0 (sub_pos.mpr ht1)).le)
        linarith [hanti ⟨le_rfl, hba⟩ ⟨hba, le_rfl⟩ hba]
      · have hmono : MonotoneOn g (Set.Icc a b) := monotoneOn_of_deriv_nonneg (convex_Icc a b)
          (fun t ht => (hderiv t (lt_of_lt_of_le ha_pos ht.1) (lt_of_le_of_lt ht.2 hb1)).continuousAt.continuousWithinAt)
          (fun t ht => (hderiv t (lt_of_lt_of_le ha_pos (interior_subset ht).1)
            (lt_of_le_of_lt (interior_subset ht).2 hb1)).differentiableAt.differentiableWithinAt)
          (fun t ht => by
            have ht_icc := interior_subset ht
            have ht0 := lt_of_lt_of_le ha_pos ht_icc.1; have ht1 := lt_of_le_of_lt ht_icc.2 hb1
            rw [(hderiv t ht0 ht1).deriv]
            exact div_nonneg (mul_nonneg (sub_nonneg.mpr ht_icc.1) (sq_nonneg _))
              (mul_pos ht0 (sub_pos.mpr ht1)).le)
        linarith [hmono ⟨le_rfl, hab⟩ ⟨hab, le_rfl⟩ hab]
    rw [hg_eq b hb0 hb1] at hgb_nonneg; linarith

/-- **Binary Event Data-Processing Inequality (`D_KL(p ‖ q) ≥ d_KL(P(A) ‖ Q(A))`):** -/
theorem klDiv_ge_binary_kl {ι : Type*} [Fintype ι] [DecidableEq ι]
    {p q : ι → ℝ} (hp : IsProbVec p) (hq : IsStrictProbVec q)
    (A : Finset ι) (hA : A.Nonempty) (hAc : Aᶜ.Nonempty) :
    let P_A := ∑ i ∈ A, p i
    let Q_A := ∑ i ∈ A, q i
    P_A * Real.log (P_A / Q_A) + (1 - P_A) * Real.log ((1 - P_A) / (1 - Q_A)) ≤ klDiv p q := by
  intro P_A Q_A
  have hPAc : ∑ i ∈ Aᶜ, p i = 1 - P_A := by linarith [(Finset.sum_add_sum_compl A p).trans hp.2]
  have hQAc : ∑ i ∈ Aᶜ, q i = 1 - Q_A := by linarith [(Finset.sum_add_sum_compl A q).trans hq.2]
  have h1 := log_sum_inequality A p q (fun i _ => hp.1 i) (fun i _ => hq.1 i)
    (Finset.sum_pos (fun i _ => hq.1 i) hA)
  have h2 := log_sum_inequality Aᶜ p q (fun i _ => hp.1 i) (fun i _ => hq.1 i)
    (Finset.sum_pos (fun i _ => hq.1 i) hAc)
  rw [hPAc, hQAc] at h2
  have hkl_split : klDiv p q =
      (∑ i ∈ A, p i * Real.log (p i / q i)) + ∑ i ∈ Aᶜ, p i * Real.log (p i / q i) :=
    (Finset.sum_add_sum_compl A (fun i => p i * Real.log (p i / q i))).symm
  linarith

/-- **Pinsker's Inequality (Pinsker 1964, Csiszár 1967, Kullback 1967):**
For any finite probability vector `p` and strictly positive probability vector `q`,
`2 * (tvDist p q)² ≤ klDiv p q`. -/
theorem pinsker_inequality {ι : Type*} [Fintype ι] {p q : ι → ℝ}
    (hp : IsProbVec p) (hq : IsStrictProbVec q) :
    2 * (tvDist p q) ^ 2 ≤ klDiv p q := by
  classical
  let A : Finset ι := Finset.univ.filter (fun i => q i ≤ p i)
  have htv_eq : tvDist p q = (∑ i ∈ A, p i) - ∑ i ∈ A, q i := by
    have hsplit : ∑ i : ι, |p i - q i| = (∑ i ∈ A, (p i - q i)) + ∑ i ∈ Aᶜ, (q i - p i) := by
      rw [← Finset.sum_add_sum_compl A (fun i => |p i - q i|)]
      refine congrArg₂ (· + ·)
        (Finset.sum_congr rfl fun i hi => abs_of_nonneg (sub_nonneg.mpr (Finset.mem_filter.mp hi).2))
        (Finset.sum_congr rfl fun i hi => by
          have hlt : p i < q i := lt_of_not_ge fun h =>
            Finset.mem_compl.mp hi (Finset.mem_filter.mpr ⟨Finset.mem_univ i, h⟩)
          rw [abs_of_neg (sub_neg.mpr hlt)]; ring)
    have hzero : (∑ i ∈ A, (p i - q i)) + ∑ i ∈ Aᶜ, (p i - q i) = 0 := by
      rw [Finset.sum_add_sum_compl, Finset.sum_sub_distrib, hp.2, hq.2, sub_self]
    have hneg : ∑ i ∈ Aᶜ, (q i - p i) = -∑ i ∈ Aᶜ, (p i - q i) := by
      rw [← Finset.sum_neg_distrib]; exact Finset.sum_congr rfl fun _ _ => by ring
    unfold tvDist
    rw [hsplit, show ∑ i ∈ Aᶜ, (q i - p i) = ∑ i ∈ A, (p i - q i) by linarith,
      Finset.sum_sub_distrib]; ring
  by_cases hA : A.Nonempty
  · by_cases hAc : Aᶜ.Nonempty
    · have hPA1 : ∑ i ∈ A, p i ≤ 1 := (Finset.sum_le_univ_sum_of_nonneg hp.1).trans_eq hp.2
      have hQA1 : ∑ i ∈ A, q i < 1 := by
        linarith [Finset.sum_pos (fun i _ => hq.1 i) hAc, (Finset.sum_add_sum_compl A q).trans hq.2]
      rw [htv_eq]
      exact (binary_kl_ge_two_sq (Finset.sum_nonneg fun i _ => hp.1 i) hPA1
        (Finset.sum_pos (fun i _ => hq.1 i) hA) hQA1).trans (klDiv_ge_binary_kl hp hq A hA hAc)
    · have hA_univ : A = Finset.univ := Finset.eq_univ_iff_forall.mpr fun i => by_contra fun hi =>
        Finset.notMem_empty i ((Finset.not_nonempty_iff_eq_empty.mp hAc) ▸ Finset.mem_compl.mpr hi)
      rw [htv_eq, hA_univ, hp.2, hq.2, sub_self]; nlinarith [klDiv_nonneg hp hq]
  · rw [htv_eq, Finset.not_nonempty_iff_eq_empty.mp hA, Finset.sum_empty, Finset.sum_empty, sub_self]
    nlinarith [klDiv_nonneg hp hq]

/-- Square-root TV form of Pinsker's inequality: `tvDist p q ≤ √(klDiv p q / 2)`. -/
theorem tvDist_le_sqrt_half_klDiv {ι : Type*} [Fintype ι] {p q : ι → ℝ}
    (hp : IsProbVec p) (hq : IsStrictProbVec q) :
    tvDist p q ≤ Real.sqrt (klDiv p q / 2) := by
  have htv_nn : 0 ≤ tvDist p q :=
    mul_nonneg (by norm_num) (Finset.sum_nonneg fun _ _ => abs_nonneg _)
  rw [← Real.sqrt_sq htv_nn]; exact Real.sqrt_le_sqrt (by linarith [pinsker_inequality hp hq])

/-- `ℓ₁` form of Pinsker's inequality: `∑_i |p_i - q_i| ≤ √(2 * klDiv p q)`. -/
theorem l1_le_sqrt_two_klDiv {ι : Type*} [Fintype ι] {p q : ι → ℝ}
    (hp : IsProbVec p) (hq : IsStrictProbVec q) :
    ∑ i : ι, |p i - q i| ≤ Real.sqrt (2 * klDiv p q) := by
  have hsq : 2 * Real.sqrt (klDiv p q / 2) = Real.sqrt (2 * klDiv p q) := by
    rw [show (2 : ℝ) = Real.sqrt 4 by rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)],
      ← Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 4)]; congr 1; ring
  rw [show ∑ i : ι, |p i - q i| = 2 * tvDist p q by unfold tvDist; ring]
  linarith [tvDist_le_sqrt_half_klDiv hp hq]

/-- **KL-Constrained RLHF Vector Output-Drift Ceiling:**
`‖E_p[V] - E_q[V]‖ ≤ √(D_KL(p ‖ q) / 2) * D` for any readout `V : ι → E` of diameter `≤ D`. -/
theorem kl_rlhf_output_drift_ceiling {ι E : Type*} [Fintype ι]
    [NormedAddCommGroup E] [NormedSpace ℝ E]
    {p q : ι → ℝ} (hp : IsProbVec p) (hq : IsStrictProbVec q)
    (V : ι → E) {D : ℝ} (hD0 : 0 ≤ D) (hD : ∀ j k : ι, ‖V j - V k‖ ≤ D) :
    ‖∑ i : ι, p i • V i - ∑ i : ι, q i • V i‖ ≤ Real.sqrt (klDiv p q / 2) * D :=
  (prob_diff_norm_le_tvDist_mul_diam hp.2 hq.2 V hD).trans
    (mul_le_mul_of_nonneg_right (tvDist_le_sqrt_half_klDiv hp hq) hD0)

/-- Budgeted KL-constraint corollary: `D_KL(p ‖ q) ≤ B → ‖E_p[V] - E_q[V]‖ ≤ √(B / 2) * D`. -/
theorem kl_rlhf_budget_drift_ceiling {ι E : Type*} [Fintype ι]
    [NormedAddCommGroup E] [NormedSpace ℝ E]
    {p q : ι → ℝ} (hp : IsProbVec p) (hq : IsStrictProbVec q)
    {B : ℝ} (hB : klDiv p q ≤ B)
    (V : ι → E) {D : ℝ} (hD0 : 0 ≤ D) (hD : ∀ j k : ι, ‖V j - V k‖ ≤ D) :
    ‖∑ i : ι, p i • V i - ∑ i : ι, q i • V i‖ ≤ Real.sqrt (B / 2) * D :=
  (kl_rlhf_output_drift_ceiling hp hq V hD0 hD).trans
    (mul_le_mul_of_nonneg_right (Real.sqrt_le_sqrt (by linarith)) hD0)

/-- Bounded scalar reward / logit readout drift ceiling:
if `∀ i, |f i| ≤ M`, then `|E_p[f] - E_q[f]| ≤ √(2 * D_KL(p ‖ q)) * M`. -/
theorem kl_rlhf_scalar_readout_drift_ceiling {ι : Type*} [Fintype ι]
    {p q : ι → ℝ} (hp : IsProbVec p) (hq : IsStrictProbVec q)
    (f : ι → ℝ) {M : ℝ} (hM : 0 ≤ M) (hf : ∀ i : ι, |f i| ≤ M) :
    |(∑ i : ι, p i * f i) - ∑ i : ι, q i * f i| ≤ Real.sqrt (2 * klDiv p q) * M := by
  have hvec := kl_rlhf_output_drift_ceiling hp hq f (by linarith : 0 ≤ 2 * M) fun j k => by
    rw [Real.norm_eq_abs]; linarith [abs_sub (f j) (f k), hf j, hf k]
  simp only [smul_eq_mul, Real.norm_eq_abs] at hvec
  have hsq : Real.sqrt (klDiv p q / 2) * (2 * M) = Real.sqrt (2 * klDiv p q) * M := by
    have h2 : (2 : ℝ) = Real.sqrt 4 := by
      rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 2)]
    calc Real.sqrt (klDiv p q / 2) * (2 * M) = (Real.sqrt 4 * Real.sqrt (klDiv p q / 2)) * M := by
          rw [← h2]; ring
      _ = Real.sqrt (4 * (klDiv p q / 2)) * M := by
          rw [← Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 4)]
      _ = Real.sqrt (2 * klDiv p q) * M := by congr 2; ring
  linarith

private lemma binary_uniform_kl_sub_quad_neg {c : ℝ} (hc : 2 < c) :
    let t0 : ℝ := Real.sqrt (1 - 2 / c) / 2
    0 < t0 ∧ t0 < 1 ∧
      ((1 + t0) / 2) * Real.log (1 + t0) + ((1 - t0) / 2) * Real.log (1 - t0) - c * (t0 / 2) ^ 2 < 0 := by
  have hc_pos : 0 < c := by linarith
  have hgap_pos : 0 < 1 - 2 / c := by rw [sub_pos, div_lt_one hc_pos]; exact hc
  set t0 : ℝ := Real.sqrt (1 - 2 / c) / 2
  have ht0_pos : 0 < t0 := div_pos (Real.sqrt_pos.mpr hgap_pos) (by norm_num)
  have ht0_sq : t0 ^ 2 = (1 - 2 / c) / 4 := by
    dsimp only [t0]; rw [div_pow, Real.sq_sqrt hgap_pos.le]; norm_num
  have ht0_lt1 : t0 < 1 := by
    have hlt : Real.sqrt (1 - 2 / c) < 1 := by
      rw [Real.sqrt_lt' (by norm_num : (0 : ℝ) < 1)]
      linarith [div_pos (by norm_num : (0 : ℝ) < 2) hc_pos]
    dsimp only [t0]; linarith
  let h : ℝ → ℝ := fun t =>
    ((1 + t) / 2) * Real.log (1 + t) + ((1 - t) / 2) * Real.log (1 - t) - c * (t / 2) ^ 2
  let h' : ℝ → ℝ := fun t => (1 / 2) * (Real.log (1 + t) - Real.log (1 - t)) - (c / 2) * t
  have hh_deriv : ∀ t ∈ Set.Icc (0 : ℝ) t0, HasDerivAt h (h' t) t := fun t ht => by
    have h1p : 0 < 1 + t := by linarith [ht.1]
    have h1m : 0 < 1 - t := by linarith [ht.2, ht0_lt1]
    have hd1 := (((hasDerivAt_id t).const_add (1 : ℝ)).div_const (2 : ℝ)).mul
      (((hasDerivAt_id t).const_add (1 : ℝ)).log h1p.ne')
    have hd2 := (((hasDerivAt_id t).const_sub (1 : ℝ)).div_const (2 : ℝ)).mul
      (((hasDerivAt_id t).const_sub (1 : ℝ)).log h1m.ne')
    have hd3 := (((hasDerivAt_id t).div_const (2 : ℝ)).pow 2).const_mul c
    exact ((hd1.add hd2).sub hd3).congr_deriv
      (by dsimp only [h']; simp; field_simp [h1p.ne', h1m.ne']; ring)
  have hh'_deriv : ∀ t ∈ Set.Icc (0 : ℝ) t0, HasDerivAt h' (1 / (1 - t ^ 2) - c / 2) t :=
    fun t ht => by
      have h1p : 0 < 1 + t := by linarith [ht.1]
      have h1m : 0 < 1 - t := by linarith [ht.2, ht0_lt1]
      have h1sq : 1 - t ^ 2 ≠ 0 := by nlinarith
      exact ((((((hasDerivAt_id t).const_add (1 : ℝ)).log h1p.ne').sub
        (((hasDerivAt_id t).const_sub (1 : ℝ)).log h1m.ne')).const_mul (1 / 2 : ℝ)).sub
        ((hasDerivAt_id t).const_mul (c / 2))).congr_deriv
        (by dsimp only [id]; field_simp [h1p.ne', h1m.ne', h1sq]; ring)
  have hh'_strictAnti : StrictAntiOn h' (Set.Icc 0 t0) := strictAntiOn_of_deriv_neg (convex_Icc 0 t0)
    (fun t ht => (hh'_deriv t ht).continuousAt.continuousWithinAt) fun t ht => by
      have ht_icc := interior_subset ht
      rw [(hh'_deriv t ht_icc).deriv]
      have h1mt2_gt : 2 / c < 1 - t ^ 2 := by nlinarith [ht_icc.1, ht_icc.2, ht0_sq, hgap_pos]
      have h1mt2_pos := lt_trans (div_pos (by norm_num) hc_pos) h1mt2_gt
      have hinv : 1 / (1 - t ^ 2) < c / 2 := by
        rw [div_lt_div_iff₀ h1mt2_pos (by norm_num : (0 : ℝ) < 2)]
        have hmul := mul_lt_mul_of_pos_left h1mt2_gt hc_pos
        rw [show c * (2 / c) = 2 by field_simp [hc_pos.ne']] at hmul; linarith
      linarith
  have hh_strictAnti : StrictAntiOn h (Set.Icc 0 t0) := strictAntiOn_of_deriv_neg (convex_Icc 0 t0)
    (fun t ht => (hh_deriv t ht).continuousAt.continuousWithinAt) fun t ht => by
      have ht_icc := interior_subset ht; rw [interior_Icc] at ht
      rw [(hh_deriv t ht_icc).deriv]
      have h0 : h' 0 = 0 := by simp [h']
      linarith [hh'_strictAnti ⟨le_rfl, ht0_pos.le⟩ ht_icc ht.1]
  have h0 : h 0 = 0 := by simp [h]
  have hlt := hh_strictAnti ⟨le_rfl, ht0_pos.le⟩ ⟨ht0_pos.le, le_rfl⟩ ht0_pos
  rw [h0] at hlt
  exact ⟨ht0_pos, ht0_lt1, hlt⟩

/-- **Exact Sharpness of Pinsker's Constant `2`:**
For every `c > 2`, there exist finite probability vectors `p, q : Fin 2 → ℝ` strictly violating
`c * (tvDist p q)² ≤ klDiv p q`. -/
theorem pinsker_constant_sharp {c : ℝ} (hc : 2 < c) :
    ∃ p q : Fin 2 → ℝ, IsProbVec p ∧ IsStrictProbVec q ∧ klDiv p q < c * (tvDist p q) ^ 2 := by
  let t0 : ℝ := Real.sqrt (1 - 2 / c) / 2
  obtain ⟨ht0_pos, ht0_lt1, hneg⟩ := binary_uniform_kl_sub_quad_neg hc
  change 0 < t0 at ht0_pos
  change t0 < 1 at ht0_lt1
  change ((1 + t0) / 2) * Real.log (1 + t0) + ((1 - t0) / 2) * Real.log (1 - t0) -
    c * (t0 / 2) ^ 2 < 0 at hneg
  let p : Fin 2 → ℝ := fun i => if i = 0 then (1 + t0) / 2 else (1 - t0) / 2
  let q : Fin 2 → ℝ := fun _ => 1 / 2
  refine ⟨p, q, ⟨fun i => by fin_cases i <;> dsimp [p] <;> linarith,
      by rw [Fin.sum_univ_two]; dsimp [p]; ring⟩,
    ⟨fun _ => by dsimp [q]; norm_num, by rw [Fin.sum_univ_two]; dsimp [q]; norm_num⟩, ?_⟩
  have hkl_eq : klDiv p q =
      ((1 + t0) / 2) * Real.log (1 + t0) + ((1 - t0) / 2) * Real.log (1 - t0) := by
    unfold klDiv; rw [Fin.sum_univ_two]; dsimp [p, q]
    rw [show ((1 + t0) / 2) / (1 / 2) = 1 + t0 by ring,
      show ((1 - t0) / 2) / (1 / 2) = 1 - t0 by ring]
  have htv_eq : tvDist p q = t0 / 2 := by
    unfold tvDist; rw [Fin.sum_univ_two]; dsimp [p, q]
    rw [show (1 + t0) / 2 - 1 / 2 = t0 / 2 by ring,
      show (1 - t0) / 2 - 1 / 2 = -(t0 / 2) by ring,
      abs_neg, abs_of_pos (by linarith : 0 < t0 / 2)]; ring
  rw [hkl_eq, htv_eq]; linarith

end PinskerAndDrift

/-! ## Section 3: Exact DPO Implicit-Reward Partition Cancellation & 4-Corner Hodge Invariance -/

section DPOHodge

variable {Q K : Type*} [Fintype K] [Nonempty K]

/-- Pointwise DPO log-probability ratio `log (π(x, y) / q(x, y))`. -/
def dpoLogRatio (π q : Q → K → ℝ) (x : Q) (y : K) : ℝ :=
  Real.log (π x y / q x y)

/-- Prompt-conditioned KL-regularized optimal policy `π*(x, y) = tiltedSoftmax (q x) β (r x) y`. -/
def rowTiltedSoftmax (q : Q → K → ℝ) (β : ℝ) (r : Q → K → ℝ) (x : Q) (y : K) : ℝ :=
  tiltedSoftmax (q x) β (r x) y

/-- Standard logistic sigmoid `σ(t) = (1 + exp(-t))⁻¹`. -/
def logisticSigmoid (t : ℝ) : ℝ :=
  (1 + Real.exp (-t))⁻¹

/-- Exact implicit-reward log-ratio identity:
`log (π*(x, y) / q(x, y)) = β * r(x, y) - log Z(x)`. -/
theorem dpo_log_ratio_eq (q r : Q → K → ℝ) (β : ℝ)
    (hq : ∀ x y, 0 < q x y) (x : Q) (y : K) :
    dpoLogRatio (rowTiltedSoftmax q β r) q x y =
      β * r x y - Real.log (tiltedPartition (q x) β (r x)) := by
  unfold dpoLogRatio rowTiltedSoftmax tiltedSoftmax
  have hZ := tiltedPartition_pos (hq x) β (r x)
  rw [show (q x y * Real.exp (β * r x y) / tiltedPartition (q x) β (r x)) / q x y =
      Real.exp (β * r x y) / tiltedPartition (q x) β (r x) by field_simp [(hq x y).ne', hZ.ne'],
    Real.log_div (Real.exp_pos _).ne' hZ.ne', Real.log_exp]

/-- **Exact DPO Implicit-Reward Partition Cancellation (Rafailov et al., NeurIPS 2023):**
`β⁻¹ (log(π*(x, y₁) / q(x, y₁)) - log(π*(x, y₂) / q(x, y₂))) = r(x, y₁) - r(x, y₂)`. -/
theorem dpo_partition_cancellation (q r : Q → K → ℝ) {β : ℝ} (hβ : β ≠ 0)
    (hq : ∀ x y, 0 < q x y) (x : Q) (y₁ y₂ : K) :
    β⁻¹ * (dpoLogRatio (rowTiltedSoftmax q β r) q x y₁ -
        dpoLogRatio (rowTiltedSoftmax q β r) q x y₂) =
      r x y₁ - r x y₂ := by
  rw [dpo_log_ratio_eq q r β hq x y₁, dpo_log_ratio_eq q r β hq x y₂]; field_simp [hβ]; ring

/-- Exact Bradley–Terry preference probability identity under the DPO reparameterization. -/
theorem dpo_bradley_terry_logit_eq (q r : Q → K → ℝ) (β : ℝ)
    (hq : ∀ x y, 0 < q x y) (x : Q) (y₁ y₂ : K) :
    logisticSigmoid (dpoLogRatio (rowTiltedSoftmax q β r) q x y₁ -
        dpoLogRatio (rowTiltedSoftmax q β r) q x y₂) =
      logisticSigmoid (β * (r x y₁ - r x y₂)) := by
  rw [dpo_log_ratio_eq q r β hq x y₁, dpo_log_ratio_eq q r β hq x y₂]; congr 1; ring

omit [Nonempty K] in
/-- **Prompt-Baseline Reward-Shaping Gauge Invariance:**
Adding any prompt-dependent baseline `c(x)` to `r(x, y)` leaves `rowTiltedSoftmax q β r` unchanged. -/
theorem rowTiltedSoftmax_prompt_shift_invariant (q r : Q → K → ℝ) (c : Q → ℝ) (β : ℝ)
    (x : Q) (y : K) :
    rowTiltedSoftmax q β (fun x' y' => r x' y' + c x') x y = rowTiltedSoftmax q β r x y := by
  unfold rowTiltedSoftmax tiltedSoftmax tiltedPartition
  have hterm : ∀ j : K, q x j * Real.exp (β * (r x j + c x)) =
      (q x j * Real.exp (β * r x j)) * Real.exp (β * c x) := fun j => by
    rw [mul_add, Real.exp_add]; ring
  simp_rw [hterm, ← Finset.sum_mul]
  exact mul_div_mul_right _ _ (Real.exp_pos (β * c x)).ne'

/-- **4-Corner DPO Preference Cross-Ratio:**
`fourCorner (log (π* / q)) x₁ x₂ y₁ y₂ = β * fourCorner r x₁ x₂ y₁ y₂`. -/
theorem dpo_fourCorner_eq (q r : Q → K → ℝ) (β : ℝ) (hq : ∀ x y, 0 < q x y)
    (x₁ x₂ : Q) (y₁ y₂ : K) :
    fourCorner (dpoLogRatio (rowTiltedSoftmax q β r) q) x₁ x₂ y₁ y₂ =
      β * fourCorner r x₁ x₂ y₁ y₂ := by
  unfold fourCorner
  rw [dpo_log_ratio_eq q r β hq x₁ y₁, dpo_log_ratio_eq q r β hq x₁ y₂,
    dpo_log_ratio_eq q r β hq x₂ y₁, dpo_log_ratio_eq q r β hq x₂ y₂]; ring

/-- **Direct 4-Cycle Discrete Hodge Bridge:**
The `2 × 2` 4-cycle residue of `log (π* / q)` equals `β` times that of `r`. -/
theorem dpo_squareCycle_eq (q r : Q → K → ℝ) (β : ℝ) (hq : ∀ x y, 0 < q x y)
    (x₁ x₂ : Q) (y₁ y₂ : K) :
    walkSum (squareCochain (subSquare (dpoLogRatio (rowTiltedSoftmax q β r) q) x₁ x₂ y₁ y₂))
        squareCycle =
      β * walkSum (squareCochain (subSquare r x₁ x₂ y₁ y₂)) squareCycle := by
  rw [subSquare_residue_eq_fourCorner, subSquare_residue_eq_fourCorner]
  exact dpo_fourCorner_eq q r β hq x₁ x₂ y₁ y₂

/-- **Exact Hodge-Flatness ↔ Prompt+Response Additive Reward Dichotomy:**
For any `β ≠ 0` and nonempty `Q`, the DPO log-ratio field has zero 4-cycle Hodge residue
everywhere if and only if `r(x, y) = u(x) + w(y)`. -/
theorem dpo_hodge_flat_iff_additive_reward [Nonempty Q] (q r : Q → K → ℝ) {β : ℝ} (hβ : β ≠ 0)
    (hq : ∀ x y, 0 < q x y) :
    (∀ x₁ x₂ : Q, ∀ y₁ y₂ : K,
      walkSum (squareCochain (subSquare (dpoLogRatio (rowTiltedSoftmax q β r) q) x₁ x₂ y₁ y₂))
        squareCycle = 0) ↔
      ∃ (u : Q → ℝ) (w : K → ℝ), ∀ x y, r x y = u x + w y := by
  refine ⟨fun hflat => ?_, fun ⟨u, w, hr⟩ x₁ x₂ y₁ y₂ => by
    rw [dpo_squareCycle_eq q r β hq x₁ x₂ y₁ y₂, subSquare_residue_eq_fourCorner]
    unfold fourCorner
    rw [hr x₁ y₁, hr x₁ y₂, hr x₂ y₁, hr x₂ y₂]; ring⟩
  obtain ⟨x₀⟩ := ‹Nonempty Q›; obtain ⟨y₀⟩ := ‹Nonempty K›
  refine ⟨fun x => r x y₀, fun y => r x₀ y - r x₀ y₀, fun x y => ?_⟩
  have h0 := hflat x₀ x y₀ y
  rw [dpo_squareCycle_eq q r β hq x₀ x y₀ y, subSquare_residue_eq_fourCorner] at h0
  have hfc := (mul_eq_zero.mp h0).resolve_left hβ
  unfold fourCorner at hfc; linarith

end DPOHodge

/-! ## Section 4: Non-Transitive Condorcet Preference Holonomy, Pinsker Floor & Held-Out Pair Witness -/

section CondorcetDPOHodgePinsker

/-- Empirical within-prompt preference log-odds 1-cochain `ω_P(e) = log (P e / (1 - P e))`. -/
def prefLogOdds {E : Type*} (P : E → ℝ) (e : E) : ℝ :=
  Real.log (P e / (1 - P e))

/-- Oriented multiplicative odds factor along an edge step `s = (e, dir)`. -/
def stepOdds {E : Type*} (P : E → ℝ) (s : E × Bool) : ℝ :=
  if s.2 then P s.1 / (1 - P s.1) else (1 - P s.1) / P s.1

/-- Multiplicative odds product around an oriented walk `γ`: `∏_{s ∈ γ} stepOdds P s`. -/
def walkOddsProd {E : Type*} (P : E → ℝ) (γ : List (E × Bool)) : ℝ :=
  (γ.map (stepOdds P)).prod

/-- Within-prompt DPO implicit-reward edge logit difference. -/
def dpoEdgeLogit {Q K E : Type*} (G : DirGraph K E) (π q : Q → K → ℝ) (x : Q) (e : E) : ℝ :=
  dpoLogRatio π q x (G.tgt e) - dpoLogRatio π q x (G.src e)

/-- Weighted within-prompt DPO log-odds MSE `∑ e, W e * (ω_P e - d₀ G (β • r) e)²`. -/
def dpoLogOddsMSE {K E : Type*} [Fintype E] (G : DirGraph K E) (W P : E → ℝ) (β : ℝ)
    (r : K → ℝ) : ℝ :=
  ∑ e : E, W e * (prefLogOdds P e - d0 G (β • r) e) ^ 2

/-- Policy-level weighted within-prompt DPO log-odds MSE at prompt `x`. -/
def dpoPolicyLogOddsMSE {Q K E : Type*} [Fintype E] (G : DirGraph K E) (W P : E → ℝ)
    (π q : Q → K → ℝ) (x : Q) : ℝ :=
  ∑ e : E, W e * (prefLogOdds P e - dpoEdgeLogit G π q x e) ^ 2

/-- **Within-Prompt DPO Edge-Logit Partition Cancellation:** -/
theorem dpoEdgeLogit_rowTiltedSoftmax_eq_d0 {Q K E : Type*} [Fintype K] [Nonempty K]
    (G : DirGraph K E) (q r : Q → K → ℝ) (β : ℝ) (hq : ∀ x y, 0 < q x y) (x : Q) :
    dpoEdgeLogit G (rowTiltedSoftmax q β r) q x = d0 G (β • r x) := by
  funext e
  unfold dpoEdgeLogit d0
  rw [dpo_log_ratio_eq q r β hq x (G.tgt e), dpo_log_ratio_eq q r β hq x (G.src e)]
  simp only [Pi.smul_apply, smul_eq_mul]; ring

/-- **Exact Identification of Weighted DPO Log-Odds MSE with Onsager Housekeeping EPR:** -/
theorem dpoLogOddsMSE_eq_housekeepingEPR {K E : Type*} [Fintype E] (G : DirGraph K E)
    (W P : E → ℝ) (β : ℝ) (r : K → ℝ) :
    dpoLogOddsMSE G W P β r = housekeepingEPR G W (prefLogOdds P) (β • r) := by
  unfold dpoLogOddsMSE housekeepingEPR onsagerNormSq
  exact Finset.sum_congr rfl fun e _ => by simp only [Pi.sub_apply]

theorem dpoPolicyLogOddsMSE_rowTiltedSoftmax_eq {Q K E : Type*} [Fintype K] [Nonempty K]
    [Fintype E] (G : DirGraph K E) (W P : E → ℝ) (q r : Q → K → ℝ) (β : ℝ)
    (hq : ∀ x y, 0 < q x y) (x : Q) :
    dpoPolicyLogOddsMSE G W P (rowTiltedSoftmax q β r) q x = dpoLogOddsMSE G W P β (r x) := by
  unfold dpoPolicyLogOddsMSE dpoLogOddsMSE
  have hlogit := dpoEdgeLogit_rowTiltedSoftmax_eq_d0 G q r β hq x
  exact Finset.sum_congr rfl fun e _ => by rw [hlogit]

/-- **Exact Onsager Housekeeping Pythagorean Decomposition for Within-Prompt DPO:** -/
theorem dpo_onsager_housekeeping_pythagorean {K E : Type*} [DecidableEq K] [Fintype K] [Fintype E]
    (G : DirGraph K E) (W P : E → ℝ) {φ_W : K → ℝ} {h_W : E → ℝ}
    (hdecomp : prefLogOdds P = d0 G φ_W + h_W) (hh : IsHarmonic G W h_W)
    (β : ℝ) (r : K → ℝ) :
    dpoLogOddsMSE G W P β r =
      onsagerNormSq W h_W + onsagerNormSq W (d0 G (φ_W - β • r)) := by
  rw [dpoLogOddsMSE_eq_housekeepingEPR]
  exact weighted_hodge_pythagorean G W hdecomp hh (β • r)

/-- **Policy-Level Onsager Housekeeping Pythagorean Identity:** -/
theorem dpo_policy_onsager_housekeeping_pythagorean {Q K E : Type*} [DecidableEq K] [Fintype K]
    [Nonempty K] [Fintype E] (G : DirGraph K E) (W P : E → ℝ) {φ_W : K → ℝ} {h_W : E → ℝ}
    (hdecomp : prefLogOdds P = d0 G φ_W + h_W) (hh : IsHarmonic G W h_W)
    (q r : Q → K → ℝ) (β : ℝ) (hq : ∀ x y, 0 < q x y) (x : Q) :
    dpoPolicyLogOddsMSE G W P (rowTiltedSoftmax q β r) q x =
      onsagerNormSq W h_W + onsagerNormSq W (d0 G (φ_W - β • r x)) := by
  rw [dpoPolicyLogOddsMSE_rowTiltedSoftmax_eq G W P q r β hq x]
  exact dpo_onsager_housekeeping_pythagorean G W P hdecomp hh β (r x)

/-- **Irreducible Harmonic Floor on Within-Prompt DPO Log-Odds MSE:** -/
theorem dpo_onsager_housekeeping_floor {K E : Type*} [DecidableEq K] [Fintype K] [Fintype E]
    (G : DirGraph K E) {W : E → ℝ} (hW : ∀ e, 0 < W e) (P : E → ℝ)
    {φ_W : K → ℝ} {h_W : E → ℝ} (hdecomp : prefLogOdds P = d0 G φ_W + h_W)
    (hh : IsHarmonic G W h_W) (β : ℝ) (r : K → ℝ) :
    onsagerNormSq W h_W ≤ dpoLogOddsMSE G W P β r := by
  rw [dpo_onsager_housekeeping_pythagorean G W P hdecomp hh β r]
  linarith [onsagerNormSq_nonneg (fun e => (hW e).le) (d0 G (φ_W - β • r))]

/-- **Sharp Attainment Characterization for the DPO Onsager Housekeeping Floor:** -/
theorem dpo_onsager_housekeeping_attains_iff {K E : Type*} [DecidableEq K] [Fintype K] [Fintype E]
    (G : DirGraph K E) {W : E → ℝ} (hW : ∀ e, 0 < W e) (P : E → ℝ)
    {φ_W : K → ℝ} {h_W : E → ℝ} (hdecomp : prefLogOdds P = d0 G φ_W + h_W)
    (hh : IsHarmonic G W h_W) (β : ℝ) (r : K → ℝ) :
    dpoLogOddsMSE G W P β r = onsagerNormSq W h_W ↔ d0 G (β • r) = d0 G φ_W := by
  rw [dpo_onsager_housekeeping_pythagorean G W P hdecomp hh β r]
  constructor
  · intro heq
    have h0 : onsagerNormSq W (d0 G (φ_W - β • r)) = 0 := by linarith
    have hd0 := (onsagerNormSq_eq_zero_iff hW _).mp h0
    rw [d0_sub] at hd0
    exact (sub_eq_zero.mp hd0).symm
  · intro heq
    rw [d0_sub, heq, sub_self, (onsagerNormSq_eq_zero_iff hW 0).mpr rfl, add_zero]

theorem walkOddsProd_pos {E : Type*} {P : E → ℝ} (hP0 : ∀ e, 0 < P e) (hP1 : ∀ e, P e < 1) :
    ∀ γ : List (E × Bool), 0 < walkOddsProd P γ
  | [] => by simp [walkOddsProd]
  | s :: ws => by
      have hs : 0 < stepOdds P s := by
        unfold stepOdds
        split_ifs
        · exact div_pos (hP0 s.1) (sub_pos.mpr (hP1 s.1))
        · exact div_pos (sub_pos.mpr (hP1 s.1)) (hP0 s.1)
      have hws := walkOddsProd_pos hP0 hP1 ws
      unfold walkOddsProd at hws ⊢
      rw [List.map_cons, List.prod_cons]
      exact mul_pos hs hws

/-- **Exact Log–Product Transfer Along Any Oriented Walk:** -/
theorem walkSum_prefLogOdds_eq_log_walkOddsProd {E : Type*} {P : E → ℝ}
    (hP0 : ∀ e, 0 < P e) (hP1 : ∀ e, P e < 1) :
    ∀ γ : List (E × Bool), walkSum (prefLogOdds P) γ = Real.log (walkOddsProd P γ)
  | [] => by simp [walkSum, walkOddsProd]
  | s :: ws => by
      have hws_pos : 0 < walkOddsProd P ws := walkOddsProd_pos hP0 hP1 ws
      have hih := walkSum_prefLogOdds_eq_log_walkOddsProd hP0 hP1 ws
      have hstep : stepEval (prefLogOdds P) s = Real.log (stepOdds P s) := by
        unfold stepEval prefLogOdds stepOdds
        cases hdir : s.2
        · simp only [Bool.false_eq_true, ↓reduceIte]; rw [← Real.log_inv, inv_div]
        · simp only [↓reduceIte]
      have hs_pos : 0 < stepOdds P s := by
        unfold stepOdds
        split_ifs
        · exact div_pos (hP0 s.1) (sub_pos.mpr (hP1 s.1))
        · exact div_pos (sub_pos.mpr (hP1 s.1)) (hP0 s.1)
      calc walkSum (prefLogOdds P) (s :: ws)
          = stepEval (prefLogOdds P) s + walkSum (prefLogOdds P) ws := rfl
        _ = Real.log (stepOdds P s) + Real.log (walkOddsProd P ws) := by rw [hstep, hih]
        _ = Real.log (stepOdds P s * walkOddsProd P ws) :=
              (Real.log_mul hs_pos.ne' hws_pos.ne').symm
        _ = Real.log (walkOddsProd P (s :: ws)) := by
              unfold walkOddsProd; rw [List.map_cons, List.prod_cons]

theorem walkSum_prefLogOdds_eq_zero_iff_oddsProd_eq_one {E : Type*} {P : E → ℝ}
    (hP0 : ∀ e, 0 < P e) (hP1 : ∀ e, P e < 1) (γ : List (E × Bool)) :
    walkSum (prefLogOdds P) γ = 0 ↔ walkOddsProd P γ = 1 := by
  have hpos := walkOddsProd_pos hP0 hP1 γ
  rw [walkSum_prefLogOdds_eq_log_walkOddsProd hP0 hP1 γ]
  constructor
  · intro hlog
    exact (Real.log_eq_zero.mp hlog).resolve_left hpos.ne' |>
      fun h => h.resolve_right (by linarith)
  · intro h1; rw [h1, Real.log_one]

/-- **Kolmogorov Odds-Product Cycle Criterion for Exact DPO Log-Odds Realizability:** -/
theorem dpo_logOddsMSE_zero_iff_kolmogorov_odds_cycle {K E : Type*} [DecidableEq K] [Fintype K]
    [Fintype E] (G : DirGraph K E) {W P : E → ℝ} (hW : ∀ e, 0 < W e)
    (hP0 : ∀ e, 0 < P e) (hP1 : ∀ e, P e < 1) :
    (∃ (β : ℝ) (r : K → ℝ), dpoLogOddsMSE G W P β r = 0) ↔
      ∀ (u : K) (γ : List (E × Bool)), IsWalk G u u γ → walkOddsProd P γ = 1 := by
  have h1 : (∃ (β : ℝ) (r : K → ℝ), dpoLogOddsMSE G W P β r = 0) ↔ IsExact G (prefLogOdds P) := by
    constructor
    · rintro ⟨β, r, h0⟩
      rw [dpoLogOddsMSE_eq_housekeepingEPR] at h0
      exact ⟨β • r, sub_eq_zero.mp ((onsagerNormSq_eq_zero_iff hW _).mp h0)⟩
    · rintro ⟨φ, hφ⟩
      refine ⟨1, φ, ?_⟩
      rw [dpoLogOddsMSE_eq_housekeepingEPR, one_smul]
      unfold housekeepingEPR
      rw [hφ, sub_self]
      exact (onsagerNormSq_eq_zero_iff hW 0).mpr rfl
  rw [h1, exact_iff_zero_cycle_residue G (prefLogOdds P)]
  constructor
  · intro hall u γ hwalk
    exact (walkSum_prefLogOdds_eq_zero_iff_oddsProd_eq_one hP0 hP1 γ).mp (hall u γ hwalk)
  · intro hall u γ hwalk
    exact (walkSum_prefLogOdds_eq_zero_iff_oddsProd_eq_one hP0 hP1 γ).mpr (hall u γ hwalk)

/-- Fixed-temperature (`β ≠ 0`) variant of the Kolmogorov odds-product cycle criterion. -/
theorem dpo_logOddsMSE_zero_fixed_beta_iff_kolmogorov_odds_cycle {K E : Type*} [DecidableEq K]
    [Fintype K] [Fintype E] (G : DirGraph K E) {W P : E → ℝ} (hW : ∀ e, 0 < W e)
    (hP0 : ∀ e, 0 < P e) (hP1 : ∀ e, P e < 1) {β : ℝ} (hβ : β ≠ 0) :
    (∃ r : K → ℝ, dpoLogOddsMSE G W P β r = 0) ↔
      ∀ (u : K) (γ : List (E × Bool)), IsWalk G u u γ → walkOddsProd P γ = 1 := by
  rw [← dpo_logOddsMSE_zero_iff_kolmogorov_odds_cycle G hW hP0 hP1]
  constructor
  · rintro ⟨r, h0⟩; exact ⟨β, r, h0⟩
  · rintro ⟨β', r', h0⟩
    refine ⟨(β⁻¹ * β') • r', ?_⟩
    have hsmul : β • ((β⁻¹ * β') • r') = β' • r' := by
      ext y; simp only [Pi.smul_apply, smul_eq_mul]; field_simp [hβ]
    unfold dpoLogOddsMSE at h0 ⊢; rw [hsmul]; exact h0

/-- **Kolmogorov Odds-Product Condition `↔` Strictly Positive Bradley–Terry Scores:** -/
theorem dpo_kolmogorov_odds_cycle_iff_bradley_terry_scores {n K : ℕ}
    (src dst : Fin K → Fin n) {P : Fin K → ℝ} (hP0 : ∀ e, 0 < P e) (hP1 : ∀ e, P e < 1) :
    (∀ (u : Fin n) (γ : List (Fin K × Bool)),
        IsWalk (diffGraph src dst) u u γ → walkOddsProd P γ = 1) ↔
      ∃ s : Fin n → ℝ, (∀ v : Fin n, 0 < s v) ∧
        ∀ e : Fin K, P e = s (dst e) / (s (src e) + s (dst e)) := by
  have hlhs : (∀ (u : Fin n) (γ : List (Fin K × Bool)),
        IsWalk (diffGraph src dst) u u γ → walkOddsProd P γ = 1) ↔
      IsExact (diffGraph src dst) (prefLogOdds P) := by
    rw [exact_iff_zero_cycle_residue]
    constructor
    · intro h u γ hw; exact (walkSum_prefLogOdds_eq_zero_iff_oddsProd_eq_one hP0 hP1 γ).mpr (h u γ hw)
    · intro h u γ hw; exact (walkSum_prefLogOdds_eq_zero_iff_oddsProd_eq_one hP0 hP1 γ).mp (h u γ hw)
  rw [hlhs]
  constructor
  · rintro ⟨φ, hφ⟩
    refine ⟨fun v => Real.exp (φ v), fun v => Real.exp_pos _, fun e => ?_⟩
    have he := congrFun hφ e
    dsimp only [prefLogOdds, d0, diffGraph] at he
    have hexp := congrArg Real.exp he
    rw [Real.exp_log (div_pos (hP0 e) (sub_pos.mpr (hP1 e))), Real.exp_sub] at hexp
    have h1pe : 1 - P e ≠ 0 := (sub_pos.mpr (hP1 e)).ne'
    have hden : 0 < Real.exp (φ (src e)) + Real.exp (φ (dst e)) :=
      add_pos (Real.exp_pos _) (Real.exp_pos _)
    rw [eq_div_iff hden.ne']
    have hcross : P e * Real.exp (φ (src e)) = (1 - P e) * Real.exp (φ (dst e)) := by
      have hsrc_ne : Real.exp (φ (src e)) ≠ 0 := (Real.exp_pos _).ne'
      field_simp [h1pe, hsrc_ne] at hexp
      linarith
    linarith
  · rintro ⟨s, hs, hbt⟩
    refine ⟨fun v => Real.log (s v), ?_⟩
    funext e
    dsimp only [prefLogOdds, d0, diffGraph]
    have hden : 0 < s (src e) + s (dst e) := add_pos (hs (src e)) (hs (dst e))
    have hmul : P e * (s (src e) + s (dst e)) = s (dst e) := by
      rw [hbt e, div_mul_cancel₀ _ hden.ne']
    have hdiv : P e / (1 - P e) = s (dst e) / s (src e) := by
      rw [div_eq_div_iff (sub_pos.mpr (hP1 e)).ne' (hs (src e)).ne']
      linarith
    rw [hdiv, Real.log_div (hs (dst e)).ne' (hs (src e)).ne']

/-- Binary cross-entropy `H(p, q) = -(p log q + (1 - p) log (1 - q))`. -/
def binaryCrossEntropy (p q : ℝ) : ℝ :=
  -(p * Real.log q + (1 - p) * Real.log (1 - q))

/-- Binary Shannon entropy `H(p) = -(p log p + (1 - p) log (1 - p))`. -/
def binaryEntropy (p : ℝ) : ℝ :=
  -(p * Real.log p + (1 - p) * Real.log (1 - p))

/-- Binary Kullback–Leibler divergence `d_KL(p ‖ q)`. -/
def binaryKL (p q : ℝ) : ℝ :=
  p * Real.log (p / q) + (1 - p) * Real.log ((1 - p) / (1 - q))

/-- Weighted population DPO binary cross-entropy risk. -/
def dpoCrossEntropyRisk {K E : Type*} [Fintype E] (G : DirGraph K E) (W P : E → ℝ) (β : ℝ)
    (r : K → ℝ) : ℝ :=
  ∑ e : E, W e * binaryCrossEntropy (P e) (logisticSigmoid (d0 G (β • r) e))

/-- Bayes-optimal weighted binary cross-entropy risk `∑ e, W e * H(P e)`. -/
def bayesCrossEntropyRisk {E : Type*} [Fintype E] (W P : E → ℝ) : ℝ :=
  ∑ e : E, W e * binaryEntropy (P e)

/-- Population DPO binary cross-entropy excess risk `R_DPO(β, r) - R*`. -/
def dpoExcessRisk {K E : Type*} [Fintype E] (G : DirGraph K E) (W P : E → ℝ) (β : ℝ)
    (r : K → ℝ) : ℝ :=
  dpoCrossEntropyRisk G W P β r - bayesCrossEntropyRisk W P

/-- Policy-level weighted population DPO binary cross-entropy risk at prompt `x`. -/
def dpoPolicyCrossEntropyRisk {Q K E : Type*} [Fintype E] (G : DirGraph K E) (W P : E → ℝ)
    (π q : Q → K → ℝ) (x : Q) : ℝ :=
  ∑ e : E, W e * binaryCrossEntropy (P e) (logisticSigmoid (dpoEdgeLogit G π q x e))

/-- Weighted binary KL excess risk summed over a subset of edges `S : Finset E`. -/
def dpoSubsetExcessRisk {K E : Type*} (G : DirGraph K E) (W P : E → ℝ) (S : Finset E)
    (β : ℝ) (r : K → ℝ) : ℝ :=
  ∑ e ∈ S, W e * binaryKL (P e) (logisticSigmoid (d0 G (β • r) e))

/-- Two-sided probability displacement forced by a logit mismatch of magnitude `≥ δ`. -/
def sigmoidProbGap (p δ : ℝ) : ℝ :=
  min (logisticSigmoid (Real.log (p / (1 - p)) + δ) - p)
      (p - logisticSigmoid (Real.log (p / (1 - p)) - δ))

/-- Uniform `(r, β)`-independent Condorcet Pinsker excess-risk floor on a nonempty closed walk `γ`. -/
def condorcetPinskerFloor {E : Type*} [DecidableEq E] (W P : E → ℝ) (γ : List (E × Bool))
    (hne : γ ≠ []) : ℝ :=
  ((γ.map Prod.fst).toFinset).inf'
    (by
      cases γ with
      | nil => exact absurd rfl hne
      | cons s ws =>
          refine ⟨s.1, List.mem_toFinset.mpr ?_⟩; simp)
    (fun e => 2 * W e * (sigmoidProbGap (P e) (|walkSum (prefLogOdds P) γ| / (γ.length : ℝ))) ^ 2)

theorem logisticSigmoid_pos (t : ℝ) : 0 < logisticSigmoid t := by
  unfold logisticSigmoid; exact inv_pos.mpr (by linarith [Real.exp_pos (-t)])

theorem logisticSigmoid_lt_one (t : ℝ) : logisticSigmoid t < 1 := by
  unfold logisticSigmoid; rw [inv_lt_one_iff₀]; exact Or.inr (by linarith [Real.exp_pos (-t)])

theorem logisticSigmoid_strictMono : StrictMono logisticSigmoid := by
  intro a b hab; unfold logisticSigmoid
  have h1 : 0 < 1 + Real.exp (-b) := by linarith [Real.exp_pos (-b)]
  have hlt : 1 + Real.exp (-b) < 1 + Real.exp (-a) := by
    linarith [Real.exp_lt_exp.mpr (show -b < -a by linarith)]
  exact inv_strictAnti₀ h1 hlt

theorem logisticSigmoid_prefLogOdds {p : ℝ} (hp0 : 0 < p) (hp1 : p < 1) :
    logisticSigmoid (Real.log (p / (1 - p))) = p := by
  unfold logisticSigmoid
  have h1p : 0 < 1 - p := sub_pos.mpr hp1
  rw [← Real.log_inv, inv_div, Real.exp_log (div_pos h1p hp0)]
  field_simp [hp0.ne']; ring

theorem prefLogOdds_logisticSigmoid (t : ℝ) :
    Real.log (logisticSigmoid t / (1 - logisticSigmoid t)) = t := by
  unfold logisticSigmoid
  have hexp : 0 < Real.exp (-t) := Real.exp_pos (-t)
  have hden : 0 < 1 + Real.exp (-t) := by linarith
  have hratio : (1 + Real.exp (-t))⁻¹ / (1 - (1 + Real.exp (-t))⁻¹) = Real.exp t := by
    rw [Real.exp_neg]
    have hpos : 0 < Real.exp t := Real.exp_pos t
    field_simp [hpos.ne', hden.ne']; ring
  rw [hratio, Real.log_exp]

theorem binaryCrossEntropy_sub_entropy_eq_kl {p q : ℝ} (hp0 : 0 < p) (hp1 : p < 1)
    (hq0 : 0 < q) (hq1 : q < 1) :
    binaryCrossEntropy p q - binaryEntropy p = binaryKL p q := by
  unfold binaryCrossEntropy binaryEntropy binaryKL
  rw [Real.log_div hp0.ne' hq0.ne',
    Real.log_div (sub_pos.mpr hp1).ne' (sub_pos.mpr hq1).ne']; ring

/-- **Exact Weighted Binary-KL Form of Population DPO Excess Risk:** -/
theorem dpoExcessRisk_eq_weighted_binaryKL {K E : Type*} [Fintype E] (G : DirGraph K E)
    (W : E → ℝ) {P : E → ℝ} (hP0 : ∀ e, 0 < P e) (hP1 : ∀ e, P e < 1) (β : ℝ) (r : K → ℝ) :
    dpoExcessRisk G W P β r =
      ∑ e : E, W e * binaryKL (P e) (logisticSigmoid (d0 G (β • r) e)) := by
  unfold dpoExcessRisk dpoCrossEntropyRisk bayesCrossEntropyRisk
  rw [← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun e _ => ?_
  rw [← mul_sub,
    binaryCrossEntropy_sub_entropy_eq_kl (hP0 e) (hP1 e) (logisticSigmoid_pos _)
      (logisticSigmoid_lt_one _)]

theorem dpoPolicyCrossEntropyRisk_rowTiltedSoftmax_eq {Q K E : Type*} [Fintype K] [Nonempty K]
    [Fintype E] (G : DirGraph K E) (W P : E → ℝ) (q r : Q → K → ℝ) (β : ℝ)
    (hq : ∀ x y, 0 < q x y) (x : Q) :
    dpoPolicyCrossEntropyRisk G W P (rowTiltedSoftmax q β r) q x =
      dpoCrossEntropyRisk G W P β (r x) := by
  unfold dpoPolicyCrossEntropyRisk dpoCrossEntropyRisk
  have hlogit := dpoEdgeLogit_rowTiltedSoftmax_eq_d0 G q r β hq x
  exact Finset.sum_congr rfl fun e _ => by rw [hlogit]

theorem dpoExcessRisk_nonneg {K E : Type*} [Fintype E] (G : DirGraph K E)
    {W P : E → ℝ} (hW : ∀ e, 0 ≤ W e) (hP0 : ∀ e, 0 < P e) (hP1 : ∀ e, P e < 1)
    (β : ℝ) (r : K → ℝ) :
    0 ≤ dpoExcessRisk G W P β r := by
  rw [dpoExcessRisk_eq_weighted_binaryKL G W hP0 hP1 β r]
  refine Finset.sum_nonneg fun e _ => mul_nonneg (hW e) ?_
  have hpin := binary_kl_ge_two_sq (hP0 e).le (hP1 e).le (logisticSigmoid_pos (d0 G (β • r) e))
    (logisticSigmoid_lt_one (d0 G (β • r) e))
  unfold binaryKL; nlinarith [sq_nonneg (P e - logisticSigmoid (d0 G (β • r) e))]

theorem binaryKL_eq_zero_iff {p q : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (hq0 : 0 < q) (hq1 : q < 1) :
    binaryKL p q = 0 ↔ p = q := by
  constructor
  · intro h0
    have hpin := binary_kl_ge_two_sq hp0.le hp1.le hq0 hq1
    unfold binaryKL at h0
    have hsq : (p - q) ^ 2 = 0 := by nlinarith [sq_nonneg (p - q)]
    exact sub_eq_zero.mp (sq_eq_zero_iff.mp hsq)
  · rintro rfl; unfold binaryKL
    rw [div_self hp0.ne', div_self (sub_pos.mpr hp1).ne', Real.log_one]; ring

theorem dpoExcessRisk_eq_zero_iff_exact {K E : Type*} [Fintype E] (G : DirGraph K E)
    {W P : E → ℝ} (hW : ∀ e, 0 < W e) (hP0 : ∀ e, 0 < P e) (hP1 : ∀ e, P e < 1)
    (β : ℝ) (r : K → ℝ) :
    dpoExcessRisk G W P β r = 0 ↔ ∀ e : E, d0 G (β • r) e = prefLogOdds P e := by
  rw [dpoExcessRisk_eq_weighted_binaryKL G W hP0 hP1 β r]
  have hterm_nn : ∀ e : E, 0 ≤ W e * binaryKL (P e) (logisticSigmoid (d0 G (β • r) e)) := fun e => by
    refine mul_nonneg (hW e).le ?_
    have hpin := binary_kl_ge_two_sq (hP0 e).le (hP1 e).le
      (logisticSigmoid_pos (d0 G (β • r) e)) (logisticSigmoid_lt_one (d0 G (β • r) e))
    unfold binaryKL; nlinarith [sq_nonneg (P e - logisticSigmoid (d0 G (β • r) e))]
  rw [Finset.sum_eq_zero_iff_of_nonneg fun e _ => hterm_nn e]
  constructor
  · intro hall e
    have hmul0 := hall e (Finset.mem_univ e)
    have hkl0 : binaryKL (P e) (logisticSigmoid (d0 G (β • r) e)) = 0 :=
      (mul_eq_zero.mp hmul0).resolve_left (hW e).ne'
    have hp_eq := (binaryKL_eq_zero_iff (hP0 e) (hP1 e)
      (logisticSigmoid_pos _) (logisticSigmoid_lt_one _)).mp hkl0
    rw [← logisticSigmoid_prefLogOdds (hP0 e) (hP1 e)] at hp_eq
    exact (logisticSigmoid_strictMono.injective hp_eq).symm
  · intro hex e _
    rw [hex e, prefLogOdds, logisticSigmoid_prefLogOdds (hP0 e) (hP1 e),
      (binaryKL_eq_zero_iff (hP0 e) (hP1 e) (hP0 e) (hP1 e)).mpr rfl, mul_zero]

/-- **Exact Zero Cross-Entropy Excess Risk `↔` Kolmogorov Odds-Product Cycle Condition:** -/
theorem dpoExcessRisk_zero_iff_kolmogorov_odds_cycle {K E : Type*} [DecidableEq K] [Fintype K]
    [Fintype E] (G : DirGraph K E) {W P : E → ℝ} (hW : ∀ e, 0 < W e)
    (hP0 : ∀ e, 0 < P e) (hP1 : ∀ e, P e < 1) :
    (∃ (β : ℝ) (r : K → ℝ), dpoExcessRisk G W P β r = 0) ↔
      ∀ (u : K) (γ : List (E × Bool)), IsWalk G u u γ → walkOddsProd P γ = 1 := by
  rw [← dpo_logOddsMSE_zero_iff_kolmogorov_odds_cycle G hW hP0 hP1]
  constructor
  · rintro ⟨β, r, h0⟩
    have hex := (dpoExcessRisk_eq_zero_iff_exact G hW hP0 hP1 β r).mp h0
    refine ⟨β, r, ?_⟩; unfold dpoLogOddsMSE
    exact Finset.sum_eq_zero fun e _ => by rw [hex e, sub_self, zero_pow two_ne_zero, mul_zero]
  · rintro ⟨β, r, h0⟩
    rw [dpoLogOddsMSE_eq_housekeepingEPR] at h0
    have hdiff0 : prefLogOdds P - d0 G (β • r) = 0 := (onsagerNormSq_eq_zero_iff hW _).mp h0
    refine ⟨β, r, (dpoExcessRisk_eq_zero_iff_exact G hW hP0 hP1 β r).mpr fun e => ?_⟩
    have he := congrFun hdiff0 e
    simp only [Pi.sub_apply, Pi.zero_apply] at he; linarith

/-- **Condorcet Cycle Hotspot Logit-Gap Theorem:** -/
theorem condorcet_cycle_hotspot_logit_gap {K E : Type*} (G : DirGraph K E) (P : E → ℝ)
    {u : K} {γ : List (E × Bool)} (hwalk : IsWalk G u u γ)
    (hH : walkSum (prefLogOdds P) γ ≠ 0) (β : ℝ) (r : K → ℝ) :
    ∃ e ∈ γ.map Prod.fst,
      |walkSum (prefLogOdds P) γ| / (γ.length : ℝ) ≤ |prefLogOdds P e - d0 G (β • r) e| := by
  have hne : γ ≠ [] := by intro hemp; rw [hemp, walkSum] at hH; exact hH rfl
  obtain ⟨s, hs, hbound⟩ := cycle_residue_linf_lower G (prefLogOdds P) (β • r) hwalk hne
  exact ⟨s.1, List.mem_map.mpr ⟨s, hs, rfl⟩, hbound⟩

theorem sigmoidProbGap_pos {p δ : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (hδ : 0 < δ) :
    0 < sigmoidProbGap p δ := by
  unfold sigmoidProbGap
  have hinv := logisticSigmoid_prefLogOdds hp0 hp1
  refine lt_min ?_ ?_
  · have hlt := logisticSigmoid_strictMono (show Real.log (p / (1 - p)) < Real.log (p / (1 - p)) + δ by linarith)
    linarith
  · have hlt := logisticSigmoid_strictMono (show Real.log (p / (1 - p)) - δ < Real.log (p / (1 - p)) by linarith)
    linarith

theorem sigmoidProbGap_le_abs_prob_err {p δ t : ℝ} (hp0 : 0 < p) (hp1 : p < 1)
    (hδ : δ ≤ |Real.log (p / (1 - p)) - t|) :
    sigmoidProbGap p δ ≤ |p - logisticSigmoid t| := by
  set ω : ℝ := Real.log (p / (1 - p))
  have hinv : logisticSigmoid ω = p := logisticSigmoid_prefLogOdds hp0 hp1
  rcases le_or_gt ω t with hle | hgt
  · have hstep : ω + δ ≤ t := by
      have habs : |ω - t| = t - ω := by rw [abs_of_nonpos (sub_nonpos.mpr hle)]; ring
      linarith
    have hsig : logisticSigmoid (ω + δ) ≤ logisticSigmoid t := logisticSigmoid_strictMono.monotone hstep
    have hpsig : p ≤ logisticSigmoid t := by rw [← hinv]; exact logisticSigmoid_strictMono.monotone hle
    have habs_p : |p - logisticSigmoid t| = logisticSigmoid t - p := by
      rw [abs_of_nonpos (sub_nonpos.mpr hpsig)]; ring
    rw [habs_p]; exact (min_le_left _ _).trans (by linarith)
  · have hstep : t ≤ ω - δ := by
      have habs : |ω - t| = ω - t := abs_of_pos (sub_pos.mpr hgt); linarith
    have hsig : logisticSigmoid t ≤ logisticSigmoid (ω - δ) := logisticSigmoid_strictMono.monotone hstep
    have hpsig : logisticSigmoid t ≤ p := by rw [← hinv]; exact logisticSigmoid_strictMono.monotone hgt.le
    have habs_p : |p - logisticSigmoid t| = p - logisticSigmoid t := abs_of_nonneg (sub_nonneg.mpr hpsig)
    rw [habs_p]; exact (min_le_right _ _).trans (by linarith)

/-- **Edge-Witness Uniform Pinsker Excess-Risk Floor on Any Condorcet Cycle:** -/
theorem condorcet_cycle_edge_pinsker_floor {K E : Type*} [Fintype E] (G : DirGraph K E)
    {W P : E → ℝ} (hW : ∀ e, 0 < W e) (hP0 : ∀ e, 0 < P e) (hP1 : ∀ e, P e < 1)
    {u : K} {γ : List (E × Bool)} (hwalk : IsWalk G u u γ)
    (hH : walkSum (prefLogOdds P) γ ≠ 0) (β : ℝ) (r : K → ℝ) :
    ∃ e ∈ γ.map Prod.fst,
      0 < 2 * W e * (sigmoidProbGap (P e) (|walkSum (prefLogOdds P) γ| / (γ.length : ℝ))) ^ 2 ∧
      2 * W e * (sigmoidProbGap (P e) (|walkSum (prefLogOdds P) γ| / (γ.length : ℝ))) ^ 2 ≤
        dpoExcessRisk G W P β r := by
  classical
  have hne : γ ≠ [] := fun hemp => hH (by rw [hemp]; rfl)
  have hlen_pos : (0 : ℝ) < (γ.length : ℝ) := Nat.cast_pos.mpr (List.length_pos_of_ne_nil hne)
  set δ : ℝ := |walkSum (prefLogOdds P) γ| / (γ.length : ℝ)
  have hδ_pos : 0 < δ := div_pos (abs_pos.mpr hH) hlen_pos
  obtain ⟨e, he_mem, hlogit⟩ := condorcet_cycle_hotspot_logit_gap G P hwalk hH β r
  have hgap_pos : 0 < sigmoidProbGap (P e) δ := sigmoidProbGap_pos (hP0 e) (hP1 e) hδ_pos
  have hgap_le : sigmoidProbGap (P e) δ ≤ |P e - logisticSigmoid (d0 G (β • r) e)| :=
    sigmoidProbGap_le_abs_prob_err (hP0 e) (hP1 e) hlogit
  have hsq_le : (sigmoidProbGap (P e) δ) ^ 2 ≤ (P e - logisticSigmoid (d0 G (β • r) e)) ^ 2 := by
    rw [← sq_abs (P e - logisticSigmoid (d0 G (β • r) e))]
    exact pow_le_pow_left₀ hgap_pos.le hgap_le 2
  have hpin := binary_kl_ge_two_sq (hP0 e).le (hP1 e).le
    (logisticSigmoid_pos (d0 G (β • r) e)) (logisticSigmoid_lt_one (d0 G (β • r) e))
  have hsingle : 2 * W e * (sigmoidProbGap (P e) δ) ^ 2 ≤
      W e * binaryKL (P e) (logisticSigmoid (d0 G (β • r) e)) := by
    unfold binaryKL
    have h1 : 2 * (sigmoidProbGap (P e) δ) ^ 2 ≤
        P e * Real.log (P e / logisticSigmoid (d0 G (β • r) e)) +
          (1 - P e) * Real.log ((1 - P e) / (1 - logisticSigmoid (d0 G (β • r) e))) := by linarith
    have h2 := mul_le_mul_of_nonneg_left h1 (hW e).le; linarith
  have hterm_nn : ∀ e' : E, 0 ≤ W e' * binaryKL (P e') (logisticSigmoid (d0 G (β • r) e')) := fun e' => by
    refine mul_nonneg (hW e').le ?_
    have hp' := binary_kl_ge_two_sq (hP0 e').le (hP1 e').le
      (logisticSigmoid_pos (d0 G (β • r) e')) (logisticSigmoid_lt_one (d0 G (β • r) e'))
    unfold binaryKL; nlinarith [sq_nonneg (P e' - logisticSigmoid (d0 G (β • r) e'))]
  have hle_sum : W e * binaryKL (P e) (logisticSigmoid (d0 G (β • r) e)) ≤ dpoExcessRisk G W P β r := by
    rw [dpoExcessRisk_eq_weighted_binaryKL G W hP0 hP1 β r]
    exact Finset.single_le_sum (fun e' _ => hterm_nn e') (Finset.mem_univ e)
  exact ⟨e, he_mem, mul_pos (mul_pos (by norm_num) (hW e)) (sq_pos_of_pos hgap_pos), hsingle.trans hle_sum⟩

theorem condorcetPinskerFloor_pos {E : Type*} [DecidableEq E] {W P : E → ℝ}
    (hW : ∀ e, 0 < W e) (hP0 : ∀ e, 0 < P e) (hP1 : ∀ e, P e < 1)
    {γ : List (E × Bool)} (hne : γ ≠ []) (hH : walkSum (prefLogOdds P) γ ≠ 0) :
    0 < condorcetPinskerFloor W P γ hne := by
  unfold condorcetPinskerFloor; rw [Finset.lt_inf'_iff]; intro e _
  have hlen_pos : (0 : ℝ) < (γ.length : ℝ) := Nat.cast_pos.mpr (List.length_pos_of_ne_nil hne)
  have hδ_pos : 0 < |walkSum (prefLogOdds P) γ| / (γ.length : ℝ) := div_pos (abs_pos.mpr hH) hlen_pos
  have hgap_pos := sigmoidProbGap_pos (hP0 e) (hP1 e) hδ_pos
  exact mul_pos (mul_pos (by norm_num) (hW e)) (sq_pos_of_pos hgap_pos)

/-- **Uniform `(r, β)`-Independent Condorcet Pinsker Excess-Risk Floor:** -/
theorem condorcet_uniform_pinsker_excess_risk_floor {K E : Type*} [DecidableEq E] [Fintype E]
    (G : DirGraph K E) {W P : E → ℝ} (hW : ∀ e, 0 < W e) (hP0 : ∀ e, 0 < P e) (hP1 : ∀ e, P e < 1)
    {u : K} {γ : List (E × Bool)} (hwalk : IsWalk G u u γ) (hne : γ ≠ [])
    (hH : walkSum (prefLogOdds P) γ ≠ 0) (β : ℝ) (r : K → ℝ) :
    condorcetPinskerFloor W P γ hne ≤ dpoExcessRisk G W P β r := by
  obtain ⟨e, he_mem, _, hle⟩ := condorcet_cycle_edge_pinsker_floor G hW hP0 hP1 hwalk hH β r
  have hinf : condorcetPinskerFloor W P γ hne ≤
      2 * W e * (sigmoidProbGap (P e) (|walkSum (prefLogOdds P) γ| / (γ.length : ℝ))) ^ 2 :=
    Finset.inf'_le _ (List.mem_toFinset.mpr he_mem)
  exact hinf.trans hle

/-- **Policy-Level Uniform Pinsker Floor for `rowTiltedSoftmax q β r`:** -/
theorem condorcet_policy_uniform_pinsker_excess_risk_floor {Q K E : Type*} [Fintype K] [Nonempty K]
    [DecidableEq E] [Fintype E] (G : DirGraph K E) {W P : E → ℝ} (hW : ∀ e, 0 < W e)
    (hP0 : ∀ e, 0 < P e) (hP1 : ∀ e, P e < 1) {u : K} {γ : List (E × Bool)}
    (hwalk : IsWalk G u u γ) (hne : γ ≠ []) (hH : walkSum (prefLogOdds P) γ ≠ 0)
    (q r : Q → K → ℝ) (β : ℝ) (hq : ∀ x y, 0 < q x y) (x : Q) :
    condorcetPinskerFloor W P γ hne ≤
      dpoPolicyCrossEntropyRisk G W P (rowTiltedSoftmax q β r) q x - bayesCrossEntropyRisk W P := by
  rw [dpoPolicyCrossEntropyRisk_rowTiltedSoftmax_eq G W P q r β hq x]
  exact condorcet_uniform_pinsker_excess_risk_floor G hW hP0 hP1 hwalk hne hH β (r x)

/-- **Arbitrary-Policy Uniform Pinsker Floor:** -/
theorem condorcet_arbitrary_policy_uniform_pinsker_excess_risk_floor {Q K E : Type*}
    [DecidableEq E] [Fintype E] (G : DirGraph K E) {W P : E → ℝ} (hW : ∀ e, 0 < W e)
    (hP0 : ∀ e, 0 < P e) (hP1 : ∀ e, P e < 1) {u : K} {γ : List (E × Bool)}
    (hwalk : IsWalk G u u γ) (hne : γ ≠ []) (hH : walkSum (prefLogOdds P) γ ≠ 0)
    (π q : Q → K → ℝ) (x : Q) :
    condorcetPinskerFloor W P γ hne ≤
      dpoPolicyCrossEntropyRisk G W P π q x - bayesCrossEntropyRisk W P := by
  have hpol : dpoPolicyCrossEntropyRisk G W P π q x - bayesCrossEntropyRisk W P =
      dpoExcessRisk G W P 1 (dpoLogRatio π q x) := by
    unfold dpoExcessRisk dpoPolicyCrossEntropyRisk dpoCrossEntropyRisk dpoEdgeLogit d0
    simp only [one_smul]
  rw [hpol]
  exact condorcet_uniform_pinsker_excess_risk_floor G hW hP0 hP1 hwalk hne hH 1 (dpoLogRatio π q x)

/-- Constructive false-equilibrium scalar reward on `cycleGraph m hm` after holding out `eStar`. -/
def heldOutFalseEqReward {m : ℕ} (hm : 0 < m) (P : Fin m → ℝ) (eStar : Fin m) (β : ℝ) :
    Fin m → ℝ :=
  β⁻¹ • cycleSuppressedReactionPotential hm (prefLogOdds P) eStar

theorem heldOut_false_eq_train_logit_exact {m : ℕ} (hm : 0 < m) (P : Fin m → ℝ)
    (eStar : Fin m) {β : ℝ} (hβ : β ≠ 0) {e : Fin m} (hne : e ≠ eStar) :
    d0 (cycleGraph m hm) (β • heldOutFalseEqReward hm P eStar β) e = prefLogOdds P e := by
  have hsmul : β • heldOutFalseEqReward hm P eStar β =
      cycleSuppressedReactionPotential hm (prefLogOdds P) eStar := by
    unfold heldOutFalseEqReward; ext v; simp only [Pi.smul_apply, smul_eq_mul]; field_simp [hβ]
  rw [hsmul]
  have hfe := (cycle_suppressed_potential_exact hm (prefLogOdds P) eStar).1 e hne
  simp only [Pi.sub_apply] at hfe; linarith

/-- **Held-Out Pair False Equilibrium — Exact Zero Training Excess KL Risk:** -/
theorem heldOut_false_eq_train_excess_risk_zero {m : ℕ} (hm : 0 < m) (W : Fin m → ℝ)
    {P : Fin m → ℝ} (hP0 : ∀ e, 0 < P e) (hP1 : ∀ e, P e < 1) (eStar : Fin m)
    {β : ℝ} (hβ : β ≠ 0) :
    dpoSubsetExcessRisk (cycleGraph m hm) W P (Finset.univ.erase eStar) β
      (heldOutFalseEqReward hm P eStar β) = 0 := by
  unfold dpoSubsetExcessRisk
  refine Finset.sum_eq_zero fun e he => ?_
  have hne : e ≠ eStar := Finset.ne_of_mem_erase he
  rw [heldOut_false_eq_train_logit_exact hm P eStar hβ hne, prefLogOdds,
    logisticSigmoid_prefLogOdds (hP0 e) (hP1 e),
    (binaryKL_eq_zero_iff (hP0 e) (hP1 e) (hP0 e) (hP1 e)).mpr rfl, mul_zero]

/-- **100% Holonomy Concentration onto the Held-Out Pair `eStar`:** -/
theorem heldOut_false_eq_concentrates_full_holonomy {m : ℕ} (hm : 0 < m) (P : Fin m → ℝ)
    (eStar : Fin m) {β : ℝ} (hβ : β ≠ 0) :
    prefLogOdds P eStar -
        d0 (cycleGraph m hm) (β • heldOutFalseEqReward hm P eStar β) eStar =
      ∑ e : Fin m, prefLogOdds P e := by
  have hsmul : β • heldOutFalseEqReward hm P eStar β =
      cycleSuppressedReactionPotential hm (prefLogOdds P) eStar := by
    unfold heldOutFalseEqReward; ext v; simp only [Pi.smul_apply, smul_eq_mul]; field_simp [hβ]
  rw [hsmul]
  exact (cycle_suppressed_potential_exact hm (prefLogOdds P) eStar).2

private lemma zero_train_kl_implies_exact_train_logits {m : ℕ} (hm : 0 < m)
    {W P : Fin m → ℝ} (hW : ∀ e, 0 < W e) (hP0 : ∀ e, 0 < P e) (hP1 : ∀ e, P e < 1)
    (eStar : Fin m) {β : ℝ} {r : Fin m → ℝ}
    (htrain : dpoSubsetExcessRisk (cycleGraph m hm) W P (Finset.univ.erase eStar) β r = 0) :
    ∀ e : Fin m, e ≠ eStar → (prefLogOdds P - d0 (cycleGraph m hm) (β • r)) e = 0 := by
  have hnn : ∀ e ∈ Finset.univ.erase eStar,
      0 ≤ W e * binaryKL (P e) (logisticSigmoid (d0 (cycleGraph m hm) (β • r) e)) := fun e _ => by
    refine mul_nonneg (hW e).le ?_
    have hpin := binary_kl_ge_two_sq (hP0 e).le (hP1 e).le
      (logisticSigmoid_pos (d0 (cycleGraph m hm) (β • r) e))
      (logisticSigmoid_lt_one (d0 (cycleGraph m hm) (β • r) e))
    unfold binaryKL; nlinarith [sq_nonneg (P e - logisticSigmoid (d0 (cycleGraph m hm) (β • r) e))]
  have hall := (Finset.sum_eq_zero_iff_of_nonneg hnn).mp htrain
  intro e hne
  have hmem : e ∈ Finset.univ.erase eStar := Finset.mem_erase.mpr ⟨hne, Finset.mem_univ e⟩
  have hkl0 : binaryKL (P e) (logisticSigmoid (d0 (cycleGraph m hm) (β • r) e)) = 0 :=
    (mul_eq_zero.mp (hall e hmem)).resolve_left (hW e).ne'
  have hp_eq := (binaryKL_eq_zero_iff (hP0 e) (hP1 e)
    (logisticSigmoid_pos _) (logisticSigmoid_lt_one _)).mp hkl0
  rw [← logisticSigmoid_prefLogOdds (hP0 e) (hP1 e)] at hp_eq
  have hlog_eq := logisticSigmoid_strictMono.injective hp_eq
  simp only [Pi.sub_apply]; exact sub_eq_zero.mpr hlog_eq

/-- **Uniqueness of Forced 100% Holonomy Concentration Under Zero Training Excess Risk:** -/
theorem heldOut_zero_train_risk_forces_full_holonomy {m : ℕ} (hm : 0 < m)
    {W P : Fin m → ℝ} (hW : ∀ e, 0 < W e) (hP0 : ∀ e, 0 < P e) (hP1 : ∀ e, P e < 1)
    (eStar : Fin m) {β : ℝ} {r : Fin m → ℝ}
    (htrain : dpoSubsetExcessRisk (cycleGraph m hm) W P (Finset.univ.erase eStar) β r = 0) :
    prefLogOdds P eStar - d0 (cycleGraph m hm) (β • r) eStar = ∑ e : Fin m, prefLogOdds P e :=
  (cycle_zero_obs_forces_full_holonomy hm hW (prefLogOdds P) eStar (β • r)
    (zero_train_kl_implies_exact_train_logits hm hW hP0 hP1 eStar htrain)).1

/-- **Exact Conductance-Weighted Energy Amplification Under Held-Out False Equilibrium:** -/
theorem heldOut_zero_train_risk_weighted_energy_amplification {m : ℕ} (hm : 0 < m)
    {W P : Fin m → ℝ} (hW : ∀ e, 0 < W e) (hP0 : ∀ e, 0 < P e) (hP1 : ∀ e, P e < 1)
    (eStar : Fin m) {β : ℝ} {r : Fin m → ℝ}
    (htrain : dpoSubsetExcessRisk (cycleGraph m hm) W P (Finset.univ.erase eStar) β r = 0) :
    dpoLogOddsMSE (cycleGraph m hm) W P β r =
      (W eStar * cycleTotalResistance W) *
        onsagerNormSq W (cycleWeightedHarmonic W (prefLogOdds P)) := by
  rw [dpoLogOddsMSE_eq_housekeepingEPR]
  exact (cycle_zero_obs_forces_full_holonomy hm hW (prefLogOdds P) eStar (β • r)
    (zero_train_kl_implies_exact_train_logits hm hW hP0 hP1 eStar htrain)).2

/-- **Exact `m×` All-Pair `L²` Logit Energy Concentration Under Uniform Weights:** -/
theorem heldOut_zero_train_risk_m_times_l2_concentration {m : ℕ} (hm : 0 < m)
    {P : Fin m → ℝ} (hP0 : ∀ e, 0 < P e) (hP1 : ∀ e, P e < 1)
    (eStar : Fin m) {β : ℝ} {r : Fin m → ℝ}
    (htrain : dpoSubsetExcessRisk (cycleGraph m hm) (fun _ => 1) P (Finset.univ.erase eStar) β r = 0) :
    dpoLogOddsMSE (cycleGraph m hm) (fun _ => 1) P β r =
      (m : ℝ) * ((∑ e : Fin m, prefLogOdds P e) ^ 2 / (m : ℝ)) := by
  have hfull := heldOut_zero_train_risk_weighted_energy_amplification hm (fun _ => zero_lt_one)
    hP0 hP1 eStar htrain
  have hR : cycleTotalResistance (fun _ : Fin m => (1 : ℝ)) = (m : ℝ) := by
    unfold cycleTotalResistance; simp
  have hnorm : onsagerNormSq (fun _ : Fin m => (1 : ℝ))
      (cycleWeightedHarmonic (fun _ : Fin m => (1 : ℝ)) (prefLogOdds P)) =
      (∑ e : Fin m, prefLogOdds P e) ^ 2 / (m : ℝ) := by
    rw [cycle_weighted_harmonic_normSq hm (fun _ => zero_lt_one) (prefLogOdds P), hR]
  rw [hfull, hR, one_mul, hnorm]

/-- Strict `L²` blowup of held-out false equilibrium over the all-pair Hodge floor. -/
theorem heldOut_zero_train_risk_strict_l2_blowup {m : ℕ} (hm : 2 ≤ m)
    {P : Fin m → ℝ} (hP0 : ∀ e, 0 < P e) (hP1 : ∀ e, P e < 1)
    (hH : ∑ e : Fin m, prefLogOdds P e ≠ 0) (eStar : Fin m) {β : ℝ} {r : Fin m → ℝ}
    (htrain : dpoSubsetExcessRisk (cycleGraph m (by omega)) (fun _ => 1) P (Finset.univ.erase eStar) β r = 0) :
    (∑ e : Fin m, prefLogOdds P e) ^ 2 / (m : ℝ) <
      dpoLogOddsMSE (cycleGraph m (by omega)) (fun _ => 1) P β r := by
  have hm_pos : (0 : ℝ) < (m : ℝ) := by exact_mod_cast (by omega : 0 < m)
  have hm_gt1 : (1 : ℝ) < (m : ℝ) := by exact_mod_cast (by omega : 1 < m)
  rw [heldOut_zero_train_risk_m_times_l2_concentration (by omega) hP0 hP1 eStar htrain]
  have hbase_pos : 0 < (∑ e : Fin m, prefLogOdds P e) ^ 2 / (m : ℝ) :=
    div_pos (sq_pos_of_ne_zero hH) hm_pos
  nlinarith

/-- **Held-Out Pair Concentrated Pinsker Excess-Risk Floor:** -/
theorem heldOut_zero_train_risk_heldOut_pinsker_floor {m : ℕ} (hm : 0 < m)
    {W P : Fin m → ℝ} (hW : ∀ e, 0 < W e) (hP0 : ∀ e, 0 < P e) (hP1 : ∀ e, P e < 1)
    (eStar : Fin m) {β : ℝ} {r : Fin m → ℝ}
    (htrain : dpoSubsetExcessRisk (cycleGraph m hm) W P (Finset.univ.erase eStar) β r = 0) :
    2 * W eStar * (sigmoidProbGap (P eStar) |∑ e : Fin m, prefLogOdds P e|) ^ 2 ≤
      dpoExcessRisk (cycleGraph m hm) W P β r := by
  have hfull := heldOut_zero_train_risk_forces_full_holonomy hm hW hP0 hP1 eStar htrain
  have hlogit : |∑ e : Fin m, prefLogOdds P e| ≤
      |Real.log (P eStar / (1 - P eStar)) - d0 (cycleGraph m hm) (β • r) eStar| := by
    change |∑ e : Fin m, prefLogOdds P e| ≤ |prefLogOdds P eStar - d0 (cycleGraph m hm) (β • r) eStar|
    rw [hfull]
  have hgap := sigmoidProbGap_le_abs_prob_err (hP0 eStar) (hP1 eStar) hlogit
  have hgap_nn : 0 ≤ sigmoidProbGap (P eStar) |∑ e : Fin m, prefLogOdds P e| := by
    by_cases hH : ∑ e : Fin m, prefLogOdds P e = 0
    · rw [hH, abs_zero]; unfold sigmoidProbGap
      rw [add_zero, sub_zero, logisticSigmoid_prefLogOdds (hP0 eStar) (hP1 eStar), sub_self, min_self]
    · exact (sigmoidProbGap_pos (hP0 eStar) (hP1 eStar) (abs_pos.mpr hH)).le
  have hsq : (sigmoidProbGap (P eStar) |∑ e : Fin m, prefLogOdds P e|) ^ 2 ≤
      (P eStar - logisticSigmoid (d0 (cycleGraph m hm) (β • r) eStar)) ^ 2 := by
    rw [← sq_abs (P eStar - logisticSigmoid (d0 (cycleGraph m hm) (β • r) eStar))]
    exact pow_le_pow_left₀ hgap_nn hgap 2
  have hpin := binary_kl_ge_two_sq (hP0 eStar).le (hP1 eStar).le
    (logisticSigmoid_pos (d0 (cycleGraph m hm) (β • r) eStar))
    (logisticSigmoid_lt_one (d0 (cycleGraph m hm) (β • r) eStar))
  have hsingle : 2 * W eStar * (sigmoidProbGap (P eStar) |∑ e : Fin m, prefLogOdds P e|) ^ 2 ≤
      W eStar * binaryKL (P eStar) (logisticSigmoid (d0 (cycleGraph m hm) (β • r) eStar)) := by
    unfold binaryKL
    have h1 : 2 * (sigmoidProbGap (P eStar) |∑ e : Fin m, prefLogOdds P e|) ^ 2 ≤
        P eStar * Real.log (P eStar / logisticSigmoid (d0 (cycleGraph m hm) (β • r) eStar)) +
          (1 - P eStar) * Real.log ((1 - P eStar) / (1 - logisticSigmoid (d0 (cycleGraph m hm) (β • r) eStar))) := by
      linarith
    have h2 := mul_le_mul_of_nonneg_left h1 (hW eStar).le; linarith
  have hsplit := Finset.add_sum_erase Finset.univ
    (fun e : Fin m => W e * binaryKL (P e) (logisticSigmoid (d0 (cycleGraph m hm) (β • r) e)))
    (Finset.mem_univ eStar)
  rw [dpoExcessRisk_eq_weighted_binaryKL (cycleGraph m hm) W hP0 hP1 β r, ← hsplit]
  have htr : ∑ e ∈ Finset.univ.erase eStar,
      W e * binaryKL (P e) (logisticSigmoid (d0 (cycleGraph m hm) (β • r) e)) = 0 := htrain
  linarith

/-- Rock-Paper-Scissors symmetric Condorcet preference probabilities `P ≡ 2 / 3` on `C_3`. -/
def rpsPrefs : Fin 3 → ℝ := fun _ => (2 : ℝ) / 3

/-- Canonical forward 3-cycle walk `0 → 1 → 2 → 0` on `cycleGraph 3`. -/
def rpsCycle : List (Fin 3 × Bool) := [(0, true), (1, true), (2, true)]

theorem rpsCycle_isWalk : IsWalk (cycleGraph 3 (by norm_num)) 0 0 rpsCycle :=
  ⟨rfl, rfl, rfl, rfl⟩

theorem rps_odds_product_eq_eight : walkOddsProd rpsPrefs rpsCycle = 8 := by
  unfold walkOddsProd rpsCycle stepOdds rpsPrefs; norm_num

theorem rps_holonomy_eq_three_log_two :
    walkSum (prefLogOdds rpsPrefs) rpsCycle = 3 * Real.log 2 := by
  have hP0 : ∀ e : Fin 3, 0 < rpsPrefs e := fun _ => by unfold rpsPrefs; norm_num
  have hP1 : ∀ e : Fin 3, rpsPrefs e < 1 := fun _ => by unfold rpsPrefs; norm_num
  rw [walkSum_prefLogOdds_eq_log_walkOddsProd hP0 hP1 rpsCycle, rps_odds_product_eq_eight,
    show (8 : ℝ) = (2 : ℝ) ^ (3 : ℕ) by norm_num, Real.log_pow]; norm_num

/-- **Exact Rational Uniform Pinsker Floor on Rock-Paper-Scissors (`8 / 225`):** -/
theorem rps_uniform_pinsker_floor_exact (β : ℝ) (r : Fin 3 → ℝ) :
    (8 : ℝ) / 225 ≤
      dpoExcessRisk (cycleGraph 3 (by norm_num)) (fun _ => 1) rpsPrefs β r := by
  have hP0 : ∀ e : Fin 3, 0 < rpsPrefs e := fun _ => by unfold rpsPrefs; norm_num
  have hP1 : ∀ e : Fin 3, rpsPrefs e < 1 := fun _ => by unfold rpsPrefs; norm_num
  have hlog2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hH_ne : walkSum (prefLogOdds rpsPrefs) rpsCycle ≠ 0 := by
    rw [rps_holonomy_eq_three_log_two]; linarith
  have hne : rpsCycle ≠ [] := by decide
  have hfloor := condorcet_uniform_pinsker_excess_risk_floor (cycleGraph 3 (by norm_num))
    (fun _ => zero_lt_one) hP0 hP1 rpsCycle_isWalk hne hH_ne β r
  have hval : condorcetPinskerFloor (fun _ => 1) rpsPrefs rpsCycle hne = (8 : ℝ) / 225 := by
    have hδ : |walkSum (prefLogOdds rpsPrefs) rpsCycle| / (rpsCycle.length : ℝ) = Real.log 2 := by
      rw [rps_holonomy_eq_three_log_two, abs_of_pos (by linarith : 0 < 3 * Real.log 2)]
      simp only [rpsCycle, List.length_cons, List.length_nil]; norm_num
    have hgap : ∀ e : Fin 3, sigmoidProbGap (rpsPrefs e) (Real.log 2) = (2 : ℝ) / 15 := fun _ => by
      unfold sigmoidProbGap rpsPrefs logisticSigmoid
      rw [show (2 : ℝ) / 3 / (1 - 2 / 3) = 2 by norm_num]
      have hplus : (1 + Real.exp (-(Real.log 2 + Real.log 2)))⁻¹ = (4 : ℝ) / 5 := by
        rw [show -(Real.log 2 + Real.log 2) = Real.log ((1 : ℝ) / 4) by
          rw [show (1 : ℝ) / 4 = ((2 : ℝ) ^ (2 : ℕ))⁻¹ by norm_num, Real.log_inv, Real.log_pow]
          push_cast; ring, Real.exp_log (by norm_num)]; norm_num
      have hminus : (1 + Real.exp (-(Real.log 2 - Real.log 2)))⁻¹ = (1 : ℝ) / 2 := by
        simp [sub_self]; norm_num
      rw [hplus, hminus]; norm_num
    unfold condorcetPinskerFloor; rw [hδ]
    apply le_antisymm
    · have h0 : (0 : Fin 3) ∈ (rpsCycle.map Prod.fst).toFinset := by simp [rpsCycle]
      have hle := Finset.inf'_le
        (f := fun e : Fin 3 => 2 * (1 : ℝ) * (sigmoidProbGap (rpsPrefs e) (Real.log 2)) ^ 2) h0
      rw [hgap 0] at hle; linarith
    · rw [Finset.le_inf'_iff]; intro e _; rw [hgap e]; norm_num
  linarith

theorem rps_heldOut_train_risk_zero {β : ℝ} (hβ : β ≠ 0) (eStar : Fin 3) :
    dpoSubsetExcessRisk (cycleGraph 3 (by norm_num)) (fun _ => 1) rpsPrefs
      (Finset.univ.erase eStar) β (heldOutFalseEqReward (by norm_num) rpsPrefs eStar β) = 0 :=
  heldOut_false_eq_train_excess_risk_zero (by norm_num) (fun _ => 1)
    (fun _ => by unfold rpsPrefs; norm_num) (fun _ => by unfold rpsPrefs; norm_num) eStar hβ

/-- **Condorcet Reversal on the Held-Out RPS Pair (`2 / 3` → `1 / 5`):** -/
theorem rps_heldOut_predicted_prob_reversal {β : ℝ} (hβ : β ≠ 0) (eStar : Fin 3) :
    logisticSigmoid (d0 (cycleGraph 3 (by norm_num))
      (β • heldOutFalseEqReward (by norm_num) rpsPrefs eStar β) eStar) = (1 : ℝ) / 5 := by
  have hfull := heldOut_false_eq_concentrates_full_holonomy (by norm_num) rpsPrefs eStar hβ
  have hlog : ∀ e : Fin 3, prefLogOdds rpsPrefs e = Real.log 2 := fun _ => by
    unfold prefLogOdds rpsPrefs; norm_num
  have hsum : ∑ e : Fin 3, prefLogOdds rpsPrefs e = 3 * Real.log 2 := by simp [hlog]
  have hd0 : d0 (cycleGraph 3 (by norm_num))
      (β • heldOutFalseEqReward (by norm_num) rpsPrefs eStar β) eStar = -(2 * Real.log 2) := by
    rw [hlog eStar, hsum] at hfull; linarith
  rw [hd0]; unfold logisticSigmoid
  rw [show - -(2 * Real.log 2) = Real.log 4 by
    rw [show (4 : ℝ) = (2 : ℝ) ^ (2 : ℕ) by norm_num, Real.log_pow]; push_cast; ring,
    Real.exp_log (by norm_num)]; norm_num

/-- **Exact `3×` All-Pair `L²` Logit Energy Blowup on the Held-Out RPS 3-Cycle:** -/
theorem rps_heldOut_all_pair_l2_three_times {β : ℝ} (hβ : β ≠ 0) (eStar : Fin 3) :
    dpoLogOddsMSE (cycleGraph 3 (by norm_num)) (fun _ => 1) rpsPrefs β
      (heldOutFalseEqReward (by norm_num) rpsPrefs eStar β) =
      3 * (3 * (Real.log 2) ^ 2) := by
  have htr := rps_heldOut_train_risk_zero hβ eStar
  have hm := heldOut_zero_train_risk_m_times_l2_concentration (by norm_num)
    (fun _ => by unfold rpsPrefs; norm_num) (fun _ => by unfold rpsPrefs; norm_num) eStar htr
  have hlog : ∀ e : Fin 3, prefLogOdds rpsPrefs e = Real.log 2 := fun _ => by
    unfold prefLogOdds rpsPrefs; norm_num
  have hsum : ∑ e : Fin 3, prefLogOdds rpsPrefs e = 3 * Real.log 2 := by simp [hlog]
  rw [hm, hsum]; norm_num; ring

/-- **Held-Out RPS Excess KL Risk Exceeds `98 / 225` (`> 12×` the Uniform Floor `8 / 225`):** -/
theorem rps_heldOut_excess_risk_ge_98_over_225 {β : ℝ} (hβ : β ≠ 0) (eStar : Fin 3) :
    (98 : ℝ) / 225 ≤
      dpoExcessRisk (cycleGraph 3 (by norm_num)) (fun _ => 1) rpsPrefs β
        (heldOutFalseEqReward (by norm_num) rpsPrefs eStar β) := by
  have hP0 : ∀ e : Fin 3, 0 < rpsPrefs e := fun _ => by unfold rpsPrefs; norm_num
  have hP1 : ∀ e : Fin 3, rpsPrefs e < 1 := fun _ => by unfold rpsPrefs; norm_num
  have htr := rps_heldOut_train_risk_zero hβ eStar
  have hrev := rps_heldOut_predicted_prob_reversal hβ eStar
  rw [dpoExcessRisk_eq_weighted_binaryKL (cycleGraph 3 (by norm_num)) (fun _ => 1) hP0 hP1]
  have hsplit := Finset.add_sum_erase Finset.univ
    (fun e : Fin 3 => (1 : ℝ) * binaryKL (rpsPrefs e)
      (logisticSigmoid (d0 (cycleGraph 3 (by norm_num))
        (β • heldOutFalseEqReward (by norm_num) rpsPrefs eStar β) e)))
    (Finset.mem_univ eStar)
  rw [← hsplit]
  have herase : ∑ e ∈ Finset.univ.erase eStar, (1 : ℝ) * binaryKL (rpsPrefs e)
      (logisticSigmoid (d0 (cycleGraph 3 (by norm_num))
        (β • heldOutFalseEqReward (by norm_num) rpsPrefs eStar β) e)) = 0 := htr
  rw [herase, add_zero, one_mul, hrev]
  have hpin := binary_kl_ge_two_sq (hP0 eStar).le (hP1 eStar).le (by norm_num : (0 : ℝ) < 1 / 5)
    (by norm_num : (1 : ℝ) / 5 < 1)
  unfold binaryKL rpsPrefs at hpin ⊢; linarith

end CondorcetDPOHodgePinsker

/-! ## Section 5: InfoNCE Alignment–Uniformity, Tropical Limit & Strict Jensen Core -/

section AlignmentUniformityAndJensen

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Per-anchor InfoNCE contrastive cross-entropy loss `-log softmax_β(⟨u_i, v_·⟩)_i`. -/
def infoNCEAnchor {K : ℕ} (β : ℝ) (u v : Fin K → E) (i : Fin K) : ℝ :=
  -Real.log (softmax β (fun j => inner ℝ (u i) (v j)) i)

/-- Batch-averaged InfoNCE contrastive loss `(1 / K) ∑_i infoNCEAnchor β u v i`. -/
def infoNCELoss {K : ℕ} (β : ℝ) (u v : Fin K → E) : ℝ :=
  (1 / (K : ℝ)) * ∑ i : Fin K, infoNCEAnchor β u v i

/-- Symmetric CLIP InfoNCE contrastive loss `(1 / 2) (L(u → v) + L(v → u))`. -/
def symInfoNCELoss {K : ℕ} (β : ℝ) (u v : Fin K → E) : ℝ :=
  (1 / 2 : ℝ) * (infoNCELoss β u v + infoNCELoss β v u)

/-- Contrastive Alignment score `(1 / K) ∑_i ⟨u_i, v_i⟩` (Wang & Isola 2020). -/
def alignment {K : ℕ} (u v : Fin K → E) : ℝ :=
  (1 / (K : ℝ)) * ∑ i : Fin K, inner ℝ (u i) (v i)

/-- Contrastive Uniformity log-partition term `(1 / K) ∑_i log (∑_j exp (β ⟨u_i, v_j⟩))`. -/
def uniformity {K : ℕ} (β : ℝ) (u v : Fin K → E) : ℝ :=
  (1 / (K : ℝ)) * ∑ i : Fin K, Real.log (∑ j : Fin K, Real.exp (β * inner ℝ (u i) (v j)))

/-- Exact Simplex-ETF InfoNCE global lower-bound constant. -/
def infoNCEETFFloor (K : ℕ) (β : ℝ) : ℝ :=
  Real.log (1 + ((K : ℝ) - 1) * Real.exp (-β * ((K : ℝ) / ((K : ℝ) - 1))))

theorem infoNCEAnchor_eq {K : ℕ} (hK : 1 ≤ K) (β : ℝ) (u v : Fin K → E) (i : Fin K) :
    infoNCEAnchor β u v i =
      -β * inner ℝ (u i) (v i) + Real.log (∑ j : Fin K, Real.exp (β * inner ℝ (u i) (v j))) := by
  haveI : Nonempty (Fin K) := Fin.pos_iff_nonempty.mp (by omega)
  unfold infoNCEAnchor; rw [log_softmax]; ring

theorem infoNCEAnchor_eq_log_one_add {K : ℕ} (hK : 1 ≤ K) (β : ℝ) (u v : Fin K → E) (i : Fin K) :
    infoNCEAnchor β u v i =
      Real.log (1 + ∑ j ∈ Finset.univ.erase i,
        Real.exp (β * (inner ℝ (u i) (v j) - inner ℝ (u i) (v i)))) := by
  rw [infoNCEAnchor_eq hK]
  have hsplit : ∑ j : Fin K, Real.exp (β * inner ℝ (u i) (v j)) =
      Real.exp (β * inner ℝ (u i) (v i)) *
        (1 + ∑ j ∈ Finset.univ.erase i,
          Real.exp (β * (inner ℝ (u i) (v j) - inner ℝ (u i) (v i)))) := by
    rw [← Finset.add_sum_erase Finset.univ (fun j => Real.exp (β * inner ℝ (u i) (v j)))
      (Finset.mem_univ i), mul_add, mul_one, Finset.mul_sum]
    congr 1; refine Finset.sum_congr rfl fun j _ => ?_
    rw [← Real.exp_add]; congr 1; ring
  have hpos_s : 0 < 1 + ∑ j ∈ Finset.univ.erase i,
      Real.exp (β * (inner ℝ (u i) (v j) - inner ℝ (u i) (v i))) :=
    add_pos_of_pos_of_nonneg zero_lt_one (Finset.sum_nonneg fun _ _ => (Real.exp_pos _).le)
  rw [hsplit, Real.log_mul (Real.exp_pos _).ne' hpos_s.ne', Real.log_exp]; ring

/-- Per-anchor InfoNCE equals the KL divergence from the one-hot target to the similarity softmax. -/
theorem infoNCEAnchor_eq_klDiv_oneHot {K : ℕ} (β : ℝ) (u v : Fin K → E) (i : Fin K) :
    infoNCEAnchor β u v i =
      klDiv (Pi.single i (1 : ℝ)) (softmax β (fun j => inner ℝ (u i) (v j))) := by
  unfold infoNCEAnchor klDiv
  rw [Finset.sum_eq_single i]
  · simp [Real.log_inv]
  · intro j _ hji; simp [Pi.single_eq_of_ne hji]
  · intro hi; exact absurd (Finset.mem_univ i) hi

theorem infoNCEAnchor_nonneg {K : ℕ} (β : ℝ) (u v : Fin K → E) (i : Fin K) :
    0 ≤ infoNCEAnchor β u v i := by
  haveI : Nonempty (Fin K) := ⟨i⟩
  rw [infoNCEAnchor_eq_klDiv_oneHot]
  exact klDiv_nonneg
    ⟨fun j => by by_cases h : j = i <;> simp [h], by simp⟩
    ⟨fun j => softmax_pos β _ j, softmax_sum_one β _⟩

/-- **Exact Alignment + Uniformity Decomposition (Wang & Isola 2020):** -/
theorem infoNCELoss_eq_alignment_uniformity {K : ℕ} (hK : 1 ≤ K) (β : ℝ) (u v : Fin K → E) :
    infoNCELoss β u v = -β * alignment u v + uniformity β u v := by
  unfold infoNCELoss alignment uniformity
  simp_rw [infoNCEAnchor_eq hK, Finset.sum_add_distrib, ← Finset.mul_sum]; ring

theorem alignment_symm {K : ℕ} (u v : Fin K → E) :
    alignment u v = alignment v u := by
  unfold alignment; congr 1
  exact Finset.sum_congr rfl fun i _ => real_inner_comm (v i) (u i)

/-- **Symmetric CLIP Alignment + Uniformity Decomposition:** -/
theorem symInfoNCELoss_eq_alignment_uniformity {K : ℕ} (hK : 1 ≤ K) (β : ℝ) (u v : Fin K → E) :
    symInfoNCELoss β u v =
      -β * alignment u v + (1 / 2 : ℝ) * (uniformity β u v + uniformity β v u) := by
  unfold symInfoNCELoss
  rw [infoNCELoss_eq_alignment_uniformity hK, infoNCELoss_eq_alignment_uniformity hK, alignment_symm v u]
  ring

/-- **Exact Tropical Sandwich for Per-Anchor InfoNCE:** -/
theorem infoNCEAnchor_tropical_sandwich {K : ℕ} (hK : 1 ≤ K) {β : ℝ} (hβ : 0 < β)
    (u v : Fin K → E) (i : Fin K) :
    let hne : (Finset.univ : Finset (Fin K)).Nonempty :=
      Finset.univ_nonempty_iff.mpr (Fin.pos_iff_nonempty.mp (by omega))
    let M := Finset.univ.sup' hne (fun j : Fin K => inner ℝ (u i) (v j))
    M - inner ℝ (u i) (v i) ≤ β⁻¹ * infoNCEAnchor β u v i ∧
      β⁻¹ * infoNCEAnchor β u v i ≤ M - inner ℝ (u i) (v i) + Real.log (K : ℝ) / β := by
  haveI : Nonempty (Fin K) := Fin.pos_iff_nonempty.mp (by omega)
  intro hne M
  have hsand := logSumExp_sandwich hβ (fun j : Fin K => inner ℝ (u i) (v j))
  have hrel : β⁻¹ * infoNCEAnchor β u v i =
      logSumExp β (fun j : Fin K => inner ℝ (u i) (v j)) - inner ℝ (u i) (v i) := by
    rw [infoNCEAnchor_eq hK]; unfold logSumExp; field_simp [hβ.ne']; ring
  rw [hrel]
  rw [show (Fintype.card (Fin K) : ℝ) = (K : ℝ) by simp] at hsand
  exact ⟨by linarith [hsand.1], by linarith [hsand.2]⟩

/-- Batch-averaged worst-margin gap `(1 / K) ∑_i (max_j ⟨u_i, v_j⟩ - ⟨u_i, v_i⟩)`. -/
def batchMaxGap {K : ℕ} (hK : 1 ≤ K) (u v : Fin K → E) : ℝ :=
  let hne : (Finset.univ : Finset (Fin K)).Nonempty :=
    Finset.univ_nonempty_iff.mpr (Fin.pos_iff_nonempty.mp (by omega))
  (1 / (K : ℝ)) * ∑ i : Fin K,
    (Finset.univ.sup' hne (fun j : Fin K => inner ℝ (u i) (v j)) - inner ℝ (u i) (v i))

/-- **Batch Tropical Sandwich for InfoNCE:** -/
theorem infoNCELoss_tropical_sandwich {K : ℕ} (hK : 1 ≤ K) {β : ℝ} (hβ : 0 < β)
    (u v : Fin K → E) :
    batchMaxGap hK u v ≤ β⁻¹ * infoNCELoss β u v ∧
      β⁻¹ * infoNCELoss β u v ≤ batchMaxGap hK u v + Real.log (K : ℝ) / β := by
  have hKpos : (0 : ℝ) < (K : ℝ) := Nat.cast_pos.mpr (by omega)
  have hrew : β⁻¹ * infoNCELoss β u v = (1 / (K : ℝ)) * ∑ i : Fin K, (β⁻¹ * infoNCEAnchor β u v i) := by
    unfold infoNCELoss; rw [← Finset.mul_sum]; ring
  rw [hrew]; unfold batchMaxGap
  set hne : (Finset.univ : Finset (Fin K)).Nonempty :=
    Finset.univ_nonempty_iff.mpr (Fin.pos_iff_nonempty.mp (by omega))
  constructor
  · exact mul_le_mul_of_nonneg_left
      (Finset.sum_le_sum fun i _ => (infoNCEAnchor_tropical_sandwich hK hβ u v i).1) (by positivity)
  · have hsum_le := Finset.sum_le_sum (s := Finset.univ)
      fun i _ => (infoNCEAnchor_tropical_sandwich hK hβ u v i).2
    rw [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
      nsmul_eq_mul] at hsum_le
    calc (1 / (K : ℝ)) * ∑ i : Fin K, (β⁻¹ * infoNCEAnchor β u v i)
        ≤ (1 / (K : ℝ)) * ((∑ i : Fin K, (Finset.univ.sup' hne
            (fun j : Fin K => inner ℝ (u i) (v j)) - inner ℝ (u i) (v i))) +
            (K : ℝ) * (Real.log (K : ℝ) / β)) :=
          mul_le_mul_of_nonneg_left hsum_le (by positivity)
      _ = (1 / (K : ℝ)) * (∑ i : Fin K, (Finset.univ.sup' hne
            (fun j : Fin K => inner ℝ (u i) (v j)) - inner ℝ (u i) (v i))) +
            Real.log (K : ℝ) / β := by field_simp [hKpos.ne']

/-- **Exact Tropical Zero-Temperature Limit (`β → +∞`):** -/
theorem infoNCELoss_div_beta_tendsto {K : ℕ} (hK : 1 ≤ K) (u v : Fin K → E) :
    Tendsto (fun β => β⁻¹ * infoNCELoss β u v) atTop (nhds (batchMaxGap hK u v)) := by
  have hupper : Tendsto (fun β : ℝ => batchMaxGap hK u v + Real.log (K : ℝ) / β) atTop
      (nhds (batchMaxGap hK u v + 0)) :=
    tendsto_const_nhds.add (tendsto_const_nhds.div_atTop tendsto_id)
  rw [add_zero] at hupper
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hupper ?_ ?_
  · filter_upwards [eventually_gt_atTop (0 : ℝ)] with β hβ
    exact (infoNCELoss_tropical_sandwich hK hβ u v).1
  · filter_upwards [eventually_gt_atTop (0 : ℝ)] with β hβ
    exact (infoNCELoss_tropical_sandwich hK hβ u v).2

/-- **Derivative-Free Strict Exponential Jensen Inequality:** -/
theorem sum_exp_ge_card_mul_exp_avg {ι : Type*} (S : Finset ι) (hS : S.Nonempty)
    {β : ℝ} (hβ : 0 < β) (f : ι → ℝ) :
    let μ := (∑ j ∈ S, f j) / (S.card : ℝ)
    (S.card : ℝ) * Real.exp (β * μ) ≤ ∑ j ∈ S, Real.exp (β * f j) ∧
      ((S.card : ℝ) * Real.exp (β * μ) = ∑ j ∈ S, Real.exp (β * f j) ↔
        ∀ j ∈ S, f j = μ) := by
  intro μ
  have hScard : (0 : ℝ) < (S.card : ℝ) := Nat.cast_pos.mpr hS.card_pos
  have hsum_zero : ∑ j ∈ S, (1 + β * (f j - μ)) = (S.card : ℝ) := by
    rw [Finset.sum_add_distrib, Finset.sum_const, nsmul_eq_mul, mul_one, ← Finset.mul_sum,
      Finset.sum_sub_distrib, Finset.sum_const, nsmul_eq_mul,
      mul_div_cancel₀ _ hScard.ne', sub_self, mul_zero, add_zero]
  have hterm : ∀ j ∈ S, 1 + β * (f j - μ) ≤ Real.exp (β * (f j - μ)) := fun j _ => by
    linarith [Real.add_one_le_exp (β * (f j - μ))]
  have hscale : ∑ j ∈ S, Real.exp (β * f j) =
      Real.exp (β * μ) * ∑ j ∈ S, Real.exp (β * (f j - μ)) := by
    rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun j _ => ?_
    rw [← Real.exp_add]; congr 1; ring
  have hexp_pos : 0 < Real.exp (β * μ) := Real.exp_pos _
  refine ⟨?_, ?_, ?_⟩
  · rw [hscale, mul_comm (S.card : ℝ)]
    exact mul_le_mul_of_nonneg_left (hsum_zero ▸ Finset.sum_le_sum hterm) hexp_pos.le
  · intro heq
    rw [hscale, mul_comm (S.card : ℝ)] at heq
    have hall := (Finset.sum_eq_sum_iff_of_le hterm).mp
      (hsum_zero.trans (mul_left_cancel₀ hexp_pos.ne' heq))
    intro j hj; by_contra hne
    have hlt := Real.add_one_lt_exp (mul_ne_zero hβ.ne' (sub_ne_zero.mpr hne))
    linarith [hall j hj]
  · intro hall
    rw [Finset.sum_congr rfl fun j hj => by rw [hall j hj], Finset.sum_const, nsmul_eq_mul]

/-- **Derivative-Free Strict Tangent Inequality for `t ↦ log (1 + c * exp (β * t))`:** -/
theorem logOneAddExp_strict_tangent {c β : ℝ} (hc : 0 < c) (hβ : 0 < β) (t₀ t : ℝ) :
    let a := c * Real.exp (β * t₀)
    let p := a / (1 + a)
    Real.log (1 + c * Real.exp (β * t₀)) + β * p * (t - t₀) ≤
      Real.log (1 + c * Real.exp (β * t)) ∧
      (Real.log (1 + c * Real.exp (β * t₀)) + β * p * (t - t₀) =
        Real.log (1 + c * Real.exp (β * t)) ↔ t = t₀) := by
  intro a p
  have ha : 0 < a := mul_pos hc (Real.exp_pos _)
  have h1a : 0 < 1 + a := by linarith
  have hp_pos : 0 < p := div_pos ha h1a
  have h1mp : 0 < 1 - p := by linarith [(div_lt_one h1a).mpr (by linarith : a < 1 + a)]
  set u := β * (t - t₀)
  have hexp_ident : (1 + c * Real.exp (β * t)) / ((1 + a) * Real.exp (p * u)) =
      (1 - p) * Real.exp (-p * u) + p * Real.exp ((1 - p) * u) := by
    have h1 : c * Real.exp (β * t) = a * Real.exp u := by
      dsimp only [a, u]; rw [mul_assoc, ← Real.exp_add]; congr 2; ring
    have h2 : 1 - p = 1 / (1 + a) := by dsimp only [p]; field_simp [h1a.ne']; ring
    have he1 : Real.exp u / Real.exp (p * u) = Real.exp ((1 - p) * u) := by
      rw [← Real.exp_sub]; congr 1; ring
    have he2 : 1 / Real.exp (p * u) = Real.exp (-p * u) := by
      rw [one_div, ← Real.exp_neg]; congr 1; ring
    rw [h1]
    calc (1 + a * Real.exp u) / ((1 + a) * Real.exp (p * u))
        = (1 / (1 + a)) * (1 / Real.exp (p * u)) +
            (a / (1 + a)) * (Real.exp u / Real.exp (p * u)) := by
            field_simp [h1a.ne', (Real.exp_pos (p * u)).ne']
      _ = (1 - p) * Real.exp (-p * u) + p * Real.exp ((1 - p) * u) := by rw [he1, he2, ← h2]
  have hlog_diff : Real.log (1 + c * Real.exp (β * t)) -
      (Real.log (1 + c * Real.exp (β * t₀)) + β * p * (t - t₀)) =
      Real.log ((1 - p) * Real.exp (-p * u) + p * Real.exp ((1 - p) * u)) := by
    rw [← hexp_ident, Real.log_div (by positivity) (mul_pos h1a (Real.exp_pos _)).ne',
      Real.log_mul h1a.ne' (Real.exp_pos _).ne', Real.log_exp]
    dsimp only [a, u]; ring
  refine ⟨?_, ?_, ?_⟩
  · have hge : 1 ≤ (1 - p) * Real.exp (-p * u) + p * Real.exp ((1 - p) * u) := by
      nlinarith [Real.add_one_le_exp (-p * u), Real.add_one_le_exp ((1 - p) * u)]
    linarith [Real.log_nonneg hge, hlog_diff]
  · intro heq; by_contra hne
    have h1 := Real.add_one_lt_exp
      (mul_ne_zero (neg_ne_zero.mpr hp_pos.ne') (mul_ne_zero hβ.ne' (sub_ne_zero.mpr hne)))
    have hgt : 1 < (1 - p) * Real.exp (-p * u) + p * Real.exp ((1 - p) * u) := by
      nlinarith [Real.add_one_le_exp ((1 - p) * u)]
    linarith [Real.log_pos hgt, hlog_diff]
  · rintro rfl; ring

theorem paired_gram_sum_eq {K : ℕ} (u v : Fin K → E) :
    ∑ i : Fin K, ∑ j ∈ Finset.univ.erase i, (inner ℝ (u i) (v j) - inner ℝ (u i) (v i)) =
      ∑ i : Fin K, inner ℝ (u i) ((∑ j : Fin K, v j) - (K : ℝ) • v i) := by
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [inner_sub_right, inner_sum, real_inner_smul_right, Finset.sum_sub_distrib, Finset.sum_const,
    Finset.card_erase_of_mem (Finset.mem_univ i), Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  have h1 : ∑ j ∈ Finset.univ.erase i, inner ℝ (u i) (v j) =
      (∑ j : Fin K, inner ℝ (u i) (v j)) - inner ℝ (u i) (v i) := by
    linarith [Finset.add_sum_erase Finset.univ (fun j => inner ℝ (u i) (v j)) (Finset.mem_univ i)]
  rw [h1]
  cases K with
  | zero => exact Fin.elim0 i
  | succ m => simp only [Nat.add_sub_cancel, Nat.cast_add, Nat.cast_one]; ring

theorem sum_norm_sq_centered_scaled {K : ℕ} {v : Fin K → E} (hv : IsUnitFamily v) :
    ∑ i : Fin K, ‖(∑ j : Fin K, v j) - (K : ℝ) • v i‖ ^ 2 =
      (K : ℝ) ^ 3 - (K : ℝ) * ‖∑ j : Fin K, v j‖ ^ 2 := by
  set S := ∑ j : Fin K, v j
  have hterm : ∀ i : Fin K,
      ‖S - (K : ℝ) • v i‖ ^ 2 = ‖S‖ ^ 2 - 2 * (K : ℝ) * inner ℝ S (v i) + (K : ℝ) ^ 2 := fun i => by
    rw [norm_sub_sq_real, real_inner_smul_right, norm_smul, Real.norm_eq_abs,
      abs_of_nonneg (Nat.cast_nonneg K), hv i, mul_one]; ring
  simp_rw [hterm]
  rw [Finset.sum_add_distrib, Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ,
    Fintype.card_fin, nsmul_eq_mul, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
    nsmul_eq_mul, ← Finset.mul_sum, ← inner_sum, real_inner_self_eq_norm_sq]; ring

/-- **Paired Hypersphere Gram-Sum Lower Bound & Exact Equality `iff`:** -/
theorem paired_gram_sum_ge_and_eq_iff {K : ℕ} (hK : 2 ≤ K) {u v : Fin K → E}
    (hu : IsUnitFamily u) (hv : IsUnitFamily v) :
    -((K : ℝ) ^ 2) ≤
        ∑ i : Fin K, ∑ j ∈ Finset.univ.erase i, (inner ℝ (u i) (v j) - inner ℝ (u i) (v i)) ∧
      ((∑ i : Fin K, ∑ j ∈ Finset.univ.erase i, (inner ℝ (u i) (v j) - inner ℝ (u i) (v i)) =
          -((K : ℝ) ^ 2)) ↔
        (∀ i : Fin K, u i = v i) ∧ ∑ j : Fin K, v j = 0) := by
  have hKpos : (0 : ℝ) < (K : ℝ) := Nat.cast_pos.mpr (by omega)
  set V := ∑ j : Fin K, v j
  have hsum_neg : -(∑ i : Fin K, ‖V - (K : ℝ) • v i‖) ≤
      ∑ i : Fin K, inner ℝ (u i) (V - (K : ℝ) • v i) := by
    rw [← Finset.sum_neg_distrib]
    refine Finset.sum_le_sum fun i _ => (abs_le.mp ?_).1
    simpa [hu i] using abs_real_inner_le_norm (u i) (V - (K : ℝ) • v i)
  have hnorm_sq : (∑ i : Fin K, ‖V - (K : ℝ) • v i‖) ^ 2 ≤
      (K : ℝ) ^ 4 - (K : ℝ) ^ 2 * ‖V‖ ^ 2 := by
    have h1 := sq_sum_le_card_mul_sum_sq (s := (Finset.univ : Finset (Fin K)))
      (f := fun i => ‖V - (K : ℝ) • v i‖)
    rw [Finset.card_univ, Fintype.card_fin, sum_norm_sq_centered_scaled hv] at h1; nlinarith
  have hnorm_le : ∑ i : Fin K, ‖V - (K : ℝ) • v i‖ ≤ (K : ℝ) ^ 2 := by
    have hnn : 0 ≤ ∑ i : Fin K, ‖V - (K : ℝ) • v i‖ := Finset.sum_nonneg fun _ _ => norm_nonneg _
    nlinarith [show (0 : ℝ) ≤ (K : ℝ) ^ 2 * ‖V‖ ^ 2 by positivity]
  refine ⟨by rw [paired_gram_sum_eq]; linarith, ?_, ?_⟩
  · intro heq
    rw [paired_gram_sum_eq] at heq
    have hVzero : V = 0 := norm_eq_zero.mp (by
      have hsq : ((K : ℝ) ^ 2) ^ 2 ≤ (∑ i : Fin K, ‖V - (K : ℝ) • v i‖) ^ 2 := by nlinarith
      have hVnorm_sq : ‖V‖ ^ 2 ≤ 0 := by nlinarith [sq_pos_of_pos hKpos]
      nlinarith [norm_nonneg V])
    change ∑ i : Fin K, inner ℝ (u i) (V - (K : ℝ) • v i) = -((K : ℝ) ^ 2) at heq
    rw [hVzero] at heq
    have halign : ∑ i : Fin K, inner ℝ (u i) (v i) = (K : ℝ) := by
      simp_rw [zero_sub, inner_neg_right, real_inner_smul_right] at heq
      rw [Finset.sum_neg_distrib, ← Finset.mul_sum] at heq; nlinarith
    have hle1 : ∀ i ∈ (Finset.univ : Finset (Fin K)), inner ℝ (u i) (v i) ≤ (1 : ℝ) := fun i _ => by
      simpa [hu i, hv i] using real_inner_le_norm (u i) (v i)
    have hsum1 : ∑ i : Fin K, inner ℝ (u i) (v i) = ∑ _i : Fin K, (1 : ℝ) := by
      rw [halign, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, mul_one]
    have hall1 := (Finset.sum_eq_sum_iff_of_le hle1).mp hsum1
    exact ⟨fun i => (inner_eq_one_iff_eq_of_unit (hu i) (hv i)).mp (hall1 i (Finset.mem_univ i)),
      hVzero⟩
  · rintro ⟨huv, hVzero⟩
    rw [paired_gram_sum_eq]
    have hterm : ∀ i : Fin K, inner ℝ (u i) ((∑ j : Fin K, v j) - (K : ℝ) • v i) = -(K : ℝ) := fun i => by
      rw [show (∑ j : Fin K, v j) = V from rfl, hVzero, huv i, zero_sub, inner_neg_right,
        real_inner_smul_right, real_inner_self_eq_norm_sq, hv i]; ring
    simp_rw [hterm, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]; ring

end AlignmentUniformityAndJensen

/-! ## Section 6: Simplex-ETF Global Minimizer `iff` & Oversubscribed Welch Floor -/

section SimplexETFAndWelch

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

private def offDiagAvg {K : ℕ} (u v : Fin K → E) (i : Fin K) : ℝ :=
  (∑ j ∈ Finset.univ.erase i, (inner ℝ (u i) (v j) - inner ℝ (u i) (v i))) / ((K : ℝ) - 1)

private theorem erase_univ_nonempty {K : ℕ} (hK : 2 ≤ K) (i : Fin K) :
    (Finset.univ.erase i : Finset (Fin K)).Nonempty :=
  Finset.card_pos.mp (by
    rw [Finset.card_erase_of_mem (Finset.mem_univ i), Finset.card_univ, Fintype.card_fin]; omega)

private theorem erase_univ_card_real {K : ℕ} (hK : 2 ≤ K) (i : Fin K) :
    ((Finset.univ.erase i : Finset (Fin K)).card : ℝ) = (K : ℝ) - 1 := by
  rw [Finset.card_erase_of_mem (Finset.mem_univ i), Finset.card_univ, Fintype.card_fin,
    Nat.cast_sub (by omega), Nat.cast_one]

private theorem anchor_jensen_step {K : ℕ} (hK : 2 ≤ K) {β : ℝ} (hβ : 0 < β)
    (u v : Fin K → E) (i : Fin K) :
    Real.log (1 + ((K : ℝ) - 1) * Real.exp (β * offDiagAvg u v i)) ≤ infoNCEAnchor β u v i ∧
      (Real.log (1 + ((K : ℝ) - 1) * Real.exp (β * offDiagAvg u v i)) = infoNCEAnchor β u v i →
        ∀ j ∈ Finset.univ.erase i,
          inner ℝ (u i) (v j) - inner ℝ (u i) (v i) = offDiagAvg u v i) := by
  have hK1pos : (0 : ℝ) < (K : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (K : ℝ) := by exact_mod_cast hK
    linarith
  have hj := sum_exp_ge_card_mul_exp_avg (Finset.univ.erase i) (erase_univ_nonempty hK i) hβ
    (fun j => inner ℝ (u i) (v j) - inner ℝ (u i) (v i))
  rw [erase_univ_card_real hK i] at hj
  rw [infoNCEAnchor_eq_log_one_add (by omega)]
  have hpos_lhs : (0 : ℝ) < 1 + ((K : ℝ) - 1) * Real.exp (β * offDiagAvg u v i) := by positivity
  have hpos_rhs : 0 < 1 + ∑ j ∈ Finset.univ.erase i,
      Real.exp (β * (inner ℝ (u i) (v j) - inner ℝ (u i) (v i))) :=
    add_pos_of_pos_of_nonneg zero_lt_one (Finset.sum_nonneg fun _ _ => (Real.exp_pos _).le)
  unfold offDiagAvg at hpos_lhs ⊢
  refine ⟨Real.log_le_log hpos_lhs (by linarith [hj.1]), fun heq => ?_⟩
  have hinj := Real.log_injOn_pos hpos_lhs hpos_rhs heq
  exact hj.2.mp (by linarith)

private theorem anchor_tangent_step {K : ℕ} (hK : 2 ≤ K) {β : ℝ} (hβ : 0 < β) (t : ℝ) :
    let t₀ : ℝ := -((K : ℝ) / ((K : ℝ) - 1))
    let a : ℝ := ((K : ℝ) - 1) * Real.exp (β * t₀)
    let p : ℝ := a / (1 + a)
    infoNCEETFFloor K β + β * p * (t - t₀) ≤
      Real.log (1 + ((K : ℝ) - 1) * Real.exp (β * t)) ∧
      (infoNCEETFFloor K β + β * p * (t - t₀) =
        Real.log (1 + ((K : ℝ) - 1) * Real.exp (β * t)) ↔ t = t₀) := by
  have hK1pos : (0 : ℝ) < (K : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (K : ℝ) := by exact_mod_cast hK
    linarith
  intro t₀ a p
  have hfloor : Real.log (1 + ((K : ℝ) - 1) * Real.exp (β * t₀)) = infoNCEETFFloor K β := by
    unfold infoNCEETFFloor
    rw [show β * t₀ = -β * ((K : ℝ) / ((K : ℝ) - 1)) by dsimp only [t₀]; ring]
  simpa only [hfloor] using logOneAddExp_strict_tangent hK1pos hβ t₀ t

private theorem sum_offDiagAvg_ge_and_eq_iff {K : ℕ} (hK : 2 ≤ K) {u v : Fin K → E}
    (hu : IsUnitFamily u) (hv : IsUnitFamily v) :
    (K : ℝ) * -((K : ℝ) / ((K : ℝ) - 1)) ≤ ∑ i : Fin K, offDiagAvg u v i ∧
      (∑ i : Fin K, offDiagAvg u v i = (K : ℝ) * -((K : ℝ) / ((K : ℝ) - 1)) ↔
        (∀ i : Fin K, u i = v i) ∧ ∑ j : Fin K, v j = 0) := by
  have hK1pos : (0 : ℝ) < (K : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (K : ℝ) := by exact_mod_cast hK
    linarith
  have hgram := paired_gram_sum_ge_and_eq_iff hK hu hv
  have hsum_eq : ∑ i : Fin K, offDiagAvg u v i =
      (∑ i : Fin K, ∑ j ∈ Finset.univ.erase i, (inner ℝ (u i) (v j) - inner ℝ (u i) (v i))) /
        ((K : ℝ) - 1) := by
    unfold offDiagAvg; rw [← Finset.sum_div]
  have hrhs : (K : ℝ) * -((K : ℝ) / ((K : ℝ) - 1)) = -((K : ℝ) ^ 2) / ((K : ℝ) - 1) := by ring
  rw [hsum_eq, hrhs]
  refine ⟨div_le_div_of_nonneg_right hgram.1 hK1pos.le, ?_⟩
  rw [div_left_inj' hK1pos.ne', hgram.2]

/-- **Universal InfoNCE Global Lower Bound:** -/
theorem infonce_global_lower_bound {K : ℕ} (hK : 2 ≤ K) {β : ℝ} (hβ : 0 < β)
    {u v : Fin K → E} (hu : IsUnitFamily u) (hv : IsUnitFamily v) :
    infoNCEETFFloor K β ≤ infoNCELoss β u v := by
  have hKpos : (0 : ℝ) < (K : ℝ) := Nat.cast_pos.mpr (by omega)
  have hK1pos : (0 : ℝ) < (K : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (K : ℝ) := by exact_mod_cast hK
    linarith
  set t₀ : ℝ := -((K : ℝ) / ((K : ℝ) - 1))
  set a : ℝ := ((K : ℝ) - 1) * Real.exp (β * t₀)
  set p : ℝ := a / (1 + a)
  have hp_pos : 0 < p := div_pos (mul_pos hK1pos (Real.exp_pos _)) (by positivity)
  have hsum_le : ∑ i : Fin K, (infoNCEETFFloor K β + β * p * (offDiagAvg u v i - t₀)) ≤
      ∑ i : Fin K, infoNCEAnchor β u v i :=
    Finset.sum_le_sum fun i _ =>
      le_trans (anchor_tangent_step hK hβ (offDiagAvg u v i)).1 (anchor_jensen_step hK hβ u v i).1
  rw [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
    ← Finset.mul_sum, Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
    nsmul_eq_mul] at hsum_le
  have hnn : 0 ≤ β * p * ((∑ i : Fin K, offDiagAvg u v i) - (K : ℝ) * t₀) :=
    mul_nonneg (mul_nonneg hβ.le hp_pos.le)
      (sub_nonneg.mpr (sum_offDiagAvg_ge_and_eq_iff hK hu hv).1)
  unfold infoNCELoss
  calc infoNCEETFFloor K β = (1 / (K : ℝ)) * ((K : ℝ) * infoNCEETFFloor K β) := by
        field_simp [hKpos.ne']
    _ ≤ (1 / (K : ℝ)) * ∑ i : Fin K, infoNCEAnchor β u v i :=
        mul_le_mul_of_nonneg_left (by linarith) (by positivity)

/-- **Simplex-ETF Global Minimizer `iff` for Asymmetric InfoNCE:** -/
theorem infonce_global_min_iff_aligned_simplexETF {K : ℕ} (hK : 2 ≤ K) {β : ℝ} (hβ : 0 < β)
    {u v : Fin K → E} (hu : IsUnitFamily u) (hv : IsUnitFamily v) :
    infoNCELoss β u v = infoNCEETFFloor K β ↔ (∀ i : Fin K, u i = v i) ∧ IsSimplexETF v := by
  have hKpos : (0 : ℝ) < (K : ℝ) := Nat.cast_pos.mpr (by omega)
  have hK1pos : (0 : ℝ) < (K : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (K : ℝ) := by exact_mod_cast hK
    linarith
  constructor
  · intro heq
    set t₀ : ℝ := -((K : ℝ) / ((K : ℝ) - 1))
    set a : ℝ := ((K : ℝ) - 1) * Real.exp (β * t₀)
    set p : ℝ := a / (1 + a)
    have hp_pos : 0 < p := div_pos (mul_pos hK1pos (Real.exp_pos _)) (by positivity)
    have hstep1 := fun i => anchor_jensen_step hK hβ u v i
    have hstep2 := fun i => anchor_tangent_step hK hβ (offDiagAvg u v i)
    have hsum_anchor : ∑ i : Fin K, infoNCEAnchor β u v i = (K : ℝ) * infoNCEETFFloor K β := by
      unfold infoNCELoss at heq; field_simp [hKpos.ne'] at heq; linarith
    have hsum_tan_eq : ∑ i : Fin K, (infoNCEETFFloor K β + β * p * (offDiagAvg u v i - t₀)) =
        (K : ℝ) * infoNCEETFFloor K β +
          β * p * ((∑ i : Fin K, offDiagAvg u v i) - (K : ℝ) * t₀) := by
      rw [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
        nsmul_eq_mul, ← Finset.mul_sum, Finset.sum_sub_distrib, Finset.sum_const,
        Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    have hsum_le : ∑ i : Fin K, (infoNCEETFFloor K β + β * p * (offDiagAvg u v i - t₀)) ≤
        ∑ i : Fin K, infoNCEAnchor β u v i :=
      Finset.sum_le_sum fun i _ => le_trans (hstep2 i).1 (hstep1 i).1
    have hdbar_eq : ∑ i : Fin K, offDiagAvg u v i = (K : ℝ) * t₀ := by
      have hsub_le := nonpos_of_mul_nonpos_right
        (show β * p * ((∑ i : Fin K, offDiagAvg u v i) - (K : ℝ) * t₀) ≤ 0 by linarith)
        (mul_pos hβ hp_pos)
      linarith [(sum_offDiagAvg_ge_and_eq_iff hK hu hv).1]
    have ⟨huv, _⟩ := (sum_offDiagAvg_ge_and_eq_iff hK hu hv).2.mp hdbar_eq
    have hall_eq := (Finset.sum_eq_sum_iff_of_le (fun i _ => le_trans (hstep2 i).1 (hstep1 i).1)).mp
      (by rw [hsum_tan_eq, hdbar_eq, sub_self, mul_zero, add_zero, hsum_anchor])
    refine ⟨huv, hv, fun i j hij => ?_⟩
    have hi_eq := hall_eq i (Finset.mem_univ i)
    have hdbar_i : offDiagAvg u v i = t₀ :=
      (hstep2 i).2.mp (le_antisymm (hstep2 i).1 (by linarith [(hstep1 i).1]))
    have hdiff_ij := (hstep1 i).2 (le_antisymm (hstep1 i).1 (by linarith [(hstep2 i).1]))
      j (Finset.mem_erase.mpr ⟨hij.symm, Finset.mem_univ j⟩)
    rw [hdbar_i, huv i, real_inner_self_eq_norm_sq, hv i] at hdiff_ij
    unfold simplexCoherence; dsimp only [t₀] at hdiff_ij
    rw [show inner ℝ (v i) (v j) = 1 - (K : ℝ) / ((K : ℝ) - 1) by linarith]
    field_simp [hK1pos.ne']; ring
  · rintro ⟨huv, hetf⟩
    have hanchor : ∀ i : Fin K, infoNCEAnchor β u v i = infoNCEETFFloor K β := fun i => by
      rw [infoNCEAnchor_eq_log_one_add (by omega)]; unfold infoNCEETFFloor; congr 1
      have hterm : ∀ j ∈ Finset.univ.erase i,
          Real.exp (β * (inner ℝ (u i) (v j) - inner ℝ (u i) (v i))) =
            Real.exp (-β * ((K : ℝ) / ((K : ℝ) - 1))) := fun j hj => by
        rw [huv i, hetf.2 i j (Finset.mem_erase.mp hj).1.symm, real_inner_self_eq_norm_sq, hv i]
        unfold simplexCoherence; congr 1; field_simp [hK1pos.ne']; ring
      rw [Finset.sum_congr rfl hterm, Finset.sum_const, nsmul_eq_mul, erase_univ_card_real hK i]
    unfold infoNCELoss
    simp_rw [hanchor, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    field_simp [hKpos.ne']

/-- **Symmetric CLIP InfoNCE Global Minimizer `iff`:** -/
theorem symInfoNCELoss_global_min_iff_aligned_simplexETF {K : ℕ} (hK : 2 ≤ K) {β : ℝ} (hβ : 0 < β)
    {u v : Fin K → E} (hu : IsUnitFamily u) (hv : IsUnitFamily v) :
    infoNCEETFFloor K β ≤ symInfoNCELoss β u v ∧
      (symInfoNCELoss β u v = infoNCEETFFloor K β ↔ (∀ i : Fin K, u i = v i) ∧ IsSimplexETF v) := by
  have h1 := infonce_global_lower_bound hK hβ hu hv
  have h2 := infonce_global_lower_bound hK hβ hv hu
  unfold symInfoNCELoss
  refine ⟨by linarith, fun heq => ?_, ?_⟩
  · exact (infonce_global_min_iff_aligned_simplexETF hK hβ hu hv).mp (by linarith)
  · rintro ⟨huv, hetf⟩
    obtain rfl : u = v := funext huv
    have h1eq := (infonce_global_min_iff_aligned_simplexETF hK hβ hu hu).mpr ⟨fun _ => rfl, hetf⟩
    linarith

/-- **Non-Vacuous Attainment via `canonicalSimplexETF`:** -/
theorem infonce_etf_attained {K : ℕ} (hK : 2 ≤ K) {β : ℝ} (hβ : 0 < β) :
    infoNCELoss β (canonicalSimplexETF K) (canonicalSimplexETF K) = infoNCEETFFloor K β := by
  have hetf := canonicalSimplexETF_isSimplexETF hK
  exact (infonce_global_min_iff_aligned_simplexETF hK hβ hetf.1 hetf.1).mpr ⟨fun _ => rfl, hetf⟩

/-- **Representation Collapse Loss (`Real.log K`):** -/
theorem infonce_collapse_eq_log_card {K : ℕ} (hK : 1 ≤ K) (β : ℝ) {e₀ : E} (he₀ : ‖e₀‖ = 1) :
    infoNCELoss β (fun _ : Fin K => e₀) (fun _ : Fin K => e₀) = Real.log (K : ℝ) := by
  have hKpos : (0 : ℝ) < (K : ℝ) := Nat.cast_pos.mpr (by omega)
  have hanchor : ∀ i : Fin K, infoNCEAnchor β (fun _ : Fin K => e₀) (fun _ : Fin K => e₀) i =
      Real.log (K : ℝ) := fun i => by
    rw [infoNCEAnchor_eq hK, real_inner_self_eq_norm_sq, he₀]
    simp only [one_pow, mul_one, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    rw [Real.log_mul hKpos.ne' (Real.exp_pos β).ne', Real.log_exp]; ring
  unfold infoNCELoss
  simp_rw [hanchor, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  field_simp [hKpos.ne']

/-- **Exact Collapse-vs-Simplex-ETF Strict Gap:** -/
theorem infonce_collapse_strictly_worse_than_etf {K : ℕ} (hK : 2 ≤ K) {β : ℝ} (hβ : 0 < β)
    {e₀ : E} (he₀ : ‖e₀‖ = 1) :
    infoNCEETFFloor K β < infoNCELoss β (fun _ : Fin K => e₀) (fun _ : Fin K => e₀) := by
  rw [infonce_collapse_eq_log_card (by omega) β he₀]
  unfold infoNCEETFFloor
  have hKpos : (0 : ℝ) < (K : ℝ) := Nat.cast_pos.mpr (by omega)
  have hK1pos : (0 : ℝ) < (K : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (K : ℝ) := by exact_mod_cast hK
    linarith
  have hexp_lt1 : Real.exp (-β * ((K : ℝ) / ((K : ℝ) - 1))) < 1 :=
    Real.exp_lt_one_iff.mpr (by nlinarith [mul_pos hβ (div_pos hKpos hK1pos)])
  exact Real.log_lt_log (by positivity) (by nlinarith)

/-- **Dimension Obstruction for Simplex ETFs (`finrank ℝ E + 1 < K`):** -/
theorem oversubscribed_simplexETF_impossible [FiniteDimensional ℝ E] {K : ℕ} (hK : 2 ≤ K)
    (hover : Module.finrank ℝ E + 1 < K) (v : Fin K → E) :
    ¬ IsSimplexETF v := by
  intro hetf
  let w : Fin (K - 1) → E := fun a => v ⟨a.val, by omega⟩
  have hlin : LinearIndependent ℝ w := by
    rw [Fintype.linearIndependent_iff]
    intro c hc
    have hK1pos : (0 : ℝ) < (K : ℝ) - 1 := by
      have : (2 : ℝ) ≤ (K : ℝ) := by exact_mod_cast hK
      linarith
    have hnorm0 : ‖∑ a : Fin (K - 1), c a • w a‖ ^ 2 = 0 := by
      rw [hc, norm_zero, zero_pow two_ne_zero]
    have hexpand : ‖∑ a : Fin (K - 1), c a • w a‖ ^ 2 =
        ((K : ℝ) / ((K : ℝ) - 1)) * (∑ a : Fin (K - 1), (c a) ^ 2) -
          (1 / ((K : ℝ) - 1)) * (∑ a : Fin (K - 1), c a) ^ 2 := by
      rw [← real_inner_self_eq_norm_sq, sum_inner]
      have hrow : ∀ a : Fin (K - 1),
          inner ℝ (c a • w a) (∑ b : Fin (K - 1), c b • w b) =
            ((K : ℝ) / ((K : ℝ) - 1)) * (c a) ^ 2 -
              (1 / ((K : ℝ) - 1)) * (c a * ∑ b : Fin (K - 1), c b) := fun a => by
        rw [inner_sum, ← Finset.add_sum_erase Finset.univ
          (fun b => inner ℝ (c a • w a) (c b • w b)) (Finset.mem_univ a)]
        have hdiag : inner ℝ (c a • w a) (c a • w a) = (c a) ^ 2 := by
          rw [real_inner_smul_left, real_inner_smul_right, real_inner_self_eq_norm_sq,
            hetf.1 ⟨a.val, by omega⟩]; ring
        have hoff : ∀ b ∈ Finset.univ.erase a,
            inner ℝ (c a • w a) (c b • w b) = -(1 / ((K : ℝ) - 1)) * (c a * c b) := fun b hb => by
          have hne : (⟨a.val, by omega⟩ : Fin K) ≠ ⟨b.val, by omega⟩ := fun heq =>
            (Finset.mem_erase.mp hb).1 (Fin.ext (Fin.mk.inj heq).symm)
          rw [real_inner_smul_left, real_inner_smul_right, hetf.2 _ _ hne]
          unfold simplexCoherence; ring
        have hsum_er : ∑ b ∈ Finset.univ.erase a, c b = (∑ b : Fin (K - 1), c b) - c a := by
          linarith [Finset.add_sum_erase Finset.univ c (Finset.mem_univ a)]
        rw [hdiag, Finset.sum_congr rfl hoff, ← Finset.mul_sum, ← Finset.mul_sum, hsum_er]
        field_simp [hK1pos.ne']; ring
      simp_rw [hrow, Finset.sum_sub_distrib, ← Finset.mul_sum, ← Finset.sum_mul, sq]
    have hcs := sq_sum_le_card_mul_sum_sq (s := (Finset.univ : Finset (Fin (K - 1)))) (f := c)
    rw [Finset.card_univ, Fintype.card_fin, Nat.cast_sub (by omega), Nat.cast_one] at hcs
    have hclean : (K : ℝ) * (∑ a : Fin (K - 1), (c a) ^ 2) - (∑ a : Fin (K - 1), c a) ^ 2 = 0 := by
      have hmul := congrArg (· * ((K : ℝ) - 1)) (hexpand.symm.trans hnorm0)
      have hrew : (((K : ℝ) / ((K : ℝ) - 1)) * (∑ a : Fin (K - 1), (c a) ^ 2) -
          (1 / ((K : ℝ) - 1)) * (∑ a : Fin (K - 1), c a) ^ 2) * ((K : ℝ) - 1) =
          (K : ℝ) * (∑ a : Fin (K - 1), (c a) ^ 2) - (∑ a : Fin (K - 1), c a) ^ 2 := by
        field_simp [hK1pos.ne']
      linarith
    have hsum_sq_zero : ∑ a : Fin (K - 1), (c a) ^ 2 = 0 :=
      le_antisymm (by nlinarith) (Finset.sum_nonneg fun _ _ => sq_nonneg _)
    have hall := (Finset.sum_eq_zero_iff_of_nonneg fun a _ => sq_nonneg (c a)).mp hsum_sq_zero
    intro a; exact sq_eq_zero_iff.mp (hall a (Finset.mem_univ a))
  have hle := hlin.fintype_card_le_finrank
  rw [Fintype.card_fin] at hle; omega

/-- **Oversubscribed InfoNCE Strict Excess Above Simplex-ETF Floor:** -/
theorem infonce_oversubscribed_strictly_above_etf_floor [FiniteDimensional ℝ E]
    {K : ℕ} (hK : 2 ≤ K) (hover : Module.finrank ℝ E + 1 < K)
    {β : ℝ} (hβ : 0 < β) {u v : Fin K → E} (hu : IsUnitFamily u) (hv : IsUnitFamily v) :
    infoNCEETFFloor K β < infoNCELoss β u v := by
  refine lt_of_le_of_ne (infonce_global_lower_bound hK hβ hu hv) fun heq => ?_
  exact oversubscribed_simplexETF_impossible hK hover v
    ((infonce_global_min_iff_aligned_simplexETF hK hβ hu hv).mp heq.symm).2

/-- Convert a `d × K` matrix `F` of column embeddings into `Fin K → EuclideanSpace ℝ (Fin d)`. -/
def matColsToEuclidean {d K : ℕ} (F : Matrix (Fin d) (Fin K) ℝ) :
    Fin K → EuclideanSpace ℝ (Fin d) :=
  fun j => WithLp.toLp 2 (fun a => F a j)

theorem inner_matColsToEuclidean {d K : ℕ} (F : Matrix (Fin d) (Fin K) ℝ) (i j : Fin K) :
    inner ℝ (matColsToEuclidean F i) (matColsToEuclidean F j) = gram F i j := by
  rw [EuclideanSpace.inner_eq_star_dotProduct]
  simp only [matColsToEuclidean, gram, Matrix.mul_apply, Matrix.transpose_apply,
    star_trivial, dotProduct]
  exact Finset.sum_congr rfl fun a _ => mul_comm _ _

theorem isUnitFamily_matColsToEuclidean {d K : ℕ} {F : Matrix (Fin d) (Fin K) ℝ}
    (hunit : IsUnitDictionary F) :
    IsUnitFamily (matColsToEuclidean F) := fun j => by
  have hsq : ‖matColsToEuclidean F j‖ ^ 2 = 1 := by
    rw [← real_inner_self_eq_norm_sq, inner_matColsToEuclidean, hunit j]
  nlinarith [norm_nonneg (matColsToEuclidean F j)]

/-- **Oversubscribed `K > d` Welch Coherence Floor:** -/
theorem infonce_oversubscribed_welch_coherence_floor {d K : ℕ} (hd : 0 < d) (hK : d < K)
    {F : Matrix (Fin d) (Fin K) ℝ} (hunit : IsUnitDictionary F) :
    ∃ i j : Fin K, i ≠ j ∧
      welchBound d K ≤ |inner ℝ (matColsToEuclidean F i) (matColsToEuclidean F j)| := by
  obtain ⟨i, j, hij, hwb⟩ := welch_coherence_abs_floor hd hK F hunit
  exact ⟨i, j, hij, by simpa only [inner_matColsToEuclidean] using hwb⟩

/-- **Nonnegative-Cone Oversubscribed Anchor Floor:** -/
theorem infonce_nonneg_oversubscribed_anchor_floor {d K : ℕ} (hd : 0 < d) (hK : d < K)
    {β : ℝ} (hβ : 0 < β) {F : Matrix (Fin d) (Fin K) ℝ} (hunit : IsUnitDictionary F)
    (hnn : ∀ i j : Fin K, 0 ≤ inner ℝ (matColsToEuclidean F i) (matColsToEuclidean F j)) :
    ∃ i : Fin K,
      Real.log (1 + Real.exp (-β * (1 - welchBound d K))) ≤
        infoNCEAnchor β (matColsToEuclidean F) (matColsToEuclidean F) i := by
  obtain ⟨i, j, hij, hwb⟩ := infonce_oversubscribed_welch_coherence_floor hd hK hunit
  have hge : welchBound d K ≤ inner ℝ (matColsToEuclidean F i) (matColsToEuclidean F j) := by
    rwa [abs_of_nonneg (hnn i j)] at hwb
  refine ⟨i, ?_⟩
  rw [infoNCEAnchor_eq_log_one_add (by omega)]
  have h1 : inner ℝ (matColsToEuclidean F i) (matColsToEuclidean F i) = 1 := by
    rw [inner_matColsToEuclidean, hunit i]
  have hsingle : Real.exp (β * (inner ℝ (matColsToEuclidean F i) (matColsToEuclidean F j) - 1)) ≤
      ∑ k ∈ Finset.univ.erase i,
        Real.exp (β * (inner ℝ (matColsToEuclidean F i) (matColsToEuclidean F k) -
          inner ℝ (matColsToEuclidean F i) (matColsToEuclidean F i))) := by
    rw [h1]
    exact Finset.single_le_sum
      (f := fun k => Real.exp (β * (inner ℝ (matColsToEuclidean F i) (matColsToEuclidean F k) - 1)))
      (fun _ _ => (Real.exp_pos _).le)
      (Finset.mem_erase.mpr ⟨hij.symm, Finset.mem_univ j⟩)
  have hexp_mono : Real.exp (-β * (1 - welchBound d K)) ≤
      Real.exp (β * (inner ℝ (matColsToEuclidean F i) (matColsToEuclidean F j) - 1)) :=
    Real.exp_le_exp.mpr (by nlinarith)
  exact Real.log_le_log (by positivity) (by linarith)

end SimplexETFAndWelch

end

end StandaloneProofs.OptimizationAndLearningTheory.KLSoftmaxGibbsDualityAndInfoNCEAlignmentUniformity
