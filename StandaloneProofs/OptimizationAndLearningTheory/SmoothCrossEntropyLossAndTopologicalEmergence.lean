import Mathlib

/-!
# Smooth Cross-Entropy Loss, Compositional Scaling Thresholds, and Topological Emergence

A strictly self-contained Lean 4 formalization (`0 sorry`, standard axioms
`{Classical.choice, Quot.sound, propext}`) of the mathematical dichotomy between two distinct
mechanisms that convert smooth cross-entropy loss curves into sharp behavioral transitions:

1. **Part I — Mechanism A: Compositional Trajectory Slope Amplification & Autoregressive TV Bridge:**
   - Exact `T`-step compositional trajectory success probability `trajSuccess ε T = (1 - ε)^T` and
     critical half-success per-token error `halfSuccessErr T = 1 - (1 / 2)^{1 / T}`
     (`trajSuccess_halfSuccessErr`).
   - Exact chain-rule derivative `d/ds (1 - ε(s))^T = -T (1 - ε(s))^{T - 1} ε'(s)`
     (`trajSuccess_hasDerivAt`), linear-in-horizon slope amplification `≥ (T / 2) * v` at the
     half-success crossover (`compositional_trajectory_slope_amplification`), unbounded slope
     exceeding any prescribed threshold `M` (`compositional_slope_exceeds_any_threshold`), and
     exponential sharpness cliff ratio `((1 - ε₁) / (1 - ε₂))^T` across any smooth error gap
     `ε₂ < ε₁ < 1` (`compositional_cliff_ratio`).
   - Elementary Bernoulli lower bound `1 - T * ε ≤ (1 - ε)^T` (`bernoulli_one_sub_pow_ge`),
     exponential upper bound `(1 - ε)^T ≤ exp(-T * ε)` (`one_sub_pow_le_exp`), exact telescoping
     autoregressive total-variation coupling (`autoregressive_tv_telescoping_bound`,
     `autoregressive_tv_uniform_step_bound`), and the joint Bernoulli exact-match / trajectory TV /
     coarse pattern-event bridge (`autoregressive_exact_match_bernoulli_and_tv_bridge`).

2. **Part II — Sharp Two-Sided Power-Law Emergence Scale Thresholds & Chinchilla Compute Budget:**
   - Power-law per-token error `powerLawErr C α N = C * N^{-α}`: exact scale-inversion
     equivalences (`powerLawErr_le_iff_scale_ge`, `powerLawErr_gt_iff_scale_lt`) and strict
     antitonicity in parameter scale `N` (`powerLawErr_strictAnti_N`).
   - Bernoulli sufficient threshold `emergenceScaleThreshold C α δ T = (C * T / δ)^{1 / α}`
     (`emergence_scale_threshold_sufficient`), sharp exact `iff` biconditional at
     `exactEmergenceScale C α δ T = (C / (1 - (1 - δ)^{1 / T}))^{1 / α}`
     (`exact_emergence_scale_iff`), converse exponential failure wall below
     `failureWallScale C α δ T = (C * T / (-log (1 - δ)))^{1 / α}`
     (`emergence_failure_wall_below_scale`), and tight two-sided sandwich
     `failureWallScale ≤ exactEmergenceScale ≤ emergenceScaleThreshold`
     (`emergence_threshold_sandwich`).
   - Multiplicative horizon scaling `(k * T) ↦ k^{1 / α} * N*`, strict horizon monotonicity, and
     strict tolerance antitonicity (`emergenceScaleThreshold_horizon_scaling`).
   - Exact Chinchilla compute-budget equivalence linking `chinchillaOptN` to the explicit compute
     threshold `κ * ((β_c * B) / (α_c * A))^{1 / β_c} * (C * T / δ)^{(α_c + β_c) / (α * β_c)}`
     (`chinchilla_compute_for_emergence_threshold`).

3. **Part III — Mechanism B: Simplicial Čech-Nerve Euler Characteristic & Genuine Topological
   Bifurcation Under Everywhere-Differentiable Cross-Entropy Loss:**
   - Finite Čech-nerve `f`-vector (`nerveFVec`) and Euler characteristic (`nerveEulerChar`),
     simplex-sum representation (`nerveEulerChar_eq_sum_simplices`), and the contractible cone
     theorem `χ(Cone) = 1` (`nerveEulerChar_cone_one`).
   - Decision-region strict winners (`strictWinnerSet`), Čech decision simplices
     (`CechDecisionSimplex`), exact top-1 minus top-2 logit margin (`topTwoMargin`), multi-class
     cross-entropy loss (`ceLoss`), top-tie equivalence (`topTwoMargin_eq_zero_iff_top_tie`),
     universal `≥ log 2` cross-entropy tie floor (`ceLoss_ge_log_two_of_topTwoMargin_eq_zero`),
     and IVT-enforced mandatory bifurcation barriers
     (`continuous_path_label_flip_hits_zero_margin_and_ce_barrier`,
     `mandatory_cech_nerve_bifurcation_barrier`).
   - Explicit everywhere-differentiable logit family and everywhere-differentiable cross-entropy
     loss `t ↦ ceLoss (f t x) y` whose Čech decision simplex flips, nerve Euler characteristic
     jumps discontinuously from `0` to `1`, and continuous homotopy crosses an exact zero-margin
     tie with `Real.log 2 ≤ ceLoss` (`smooth_ceLoss_genuine_topological_bifurcation`), paired with
     a concrete numerical non-vacuity witness (`emergence_threshold_nonvacuous_witness`).

## Prior Art & Attribution

- **Provenance:** **`Mechanization of Known Theorem`** + **`Exact Sharpening / Boundary Counterexample`** + **`Conditional Reduction / Cross-Domain Bridge`**.
- **Emergent Abilities & Compositional Metric Discontinuity:**
  - Jason Wei, Yi Tay, Rishi Bommasani, Colin Raffel, Barret Zoph, Sebastian Borgeaud, Dani
    Yogatama, Maarten Bosma, Denny Zhou, Donald Metzler, Ed H. Chi, Tatsunori Hashimoto, Oriol
    Vinyals, Percy Liang, Jeff Dean, and William Fedus (TMLR 2022, `arXiv:2206.07682`), *"Emergent
    Abilities of Large Language Models"* — empirical characterization of sharp capability jumps
    with scale.
  - Rylan Schaeffer, Brando Miranda, and Sanmi Koyejo (NeurIPS 2023, Outstanding Paper,
    `arXiv:2304.15004`), *"Are Emergent Abilities of Large Language Models a Mirage?"* — sharp
    apparent jumps in nonlinear/compositional multi-step metrics `(1 - ε)^T` induced by smooth
    power-law per-token error decay `ε(N) = C N^{-α}`.
- **Autoregressive Perturbation Coupling:**
  - Alessandro Abate, Frank Redig, and Ilya Tkachev (2014), *"On the effect of perturbation of
    conditional probabilities in total variation"*, *Statistics & Probability Letters* 88, pp. 1–8
    — finite-horizon perturbed conditional kernel total-variation bounds.
- **Compute-Optimal Scaling Laws:**
  - Jordan Hoffmann, Sebastian Borgeaud, Arthur Mensch, Elena Buchatskaya, Trevor Cai, Eliza
    Rutherford, Diego de Las Casas, Lisa Anne Hendricks, Johannes Welbl, Aidan Clark, Tom Hennigan,
    Eric Noland, Katie Millican, George van den Driessche, Bogdan Damoc, Aurelia Guy, Simon
    Osindero, Karen Simonyan, Erich Elsen, Jack W. Rae, Oriol Vinyals, and Laurent Sifre
    (DeepMind, 2022, `arXiv:2203.15556`), *"Training Compute-Optimal Large Language Models"* —
    compute-optimal parameter allocation `N*(C)` under `κ N D = C`.
- **Decision-Region Topology & Čech Nerve Euler Characteristic:**
  - Paul Alexandroff (1928) and Jean Leray (1945) — simplicial Čech nerve of a finite cover and
    Euler characteristic invariants.
  - Gregory Naitzat, Andrey Zhitnikov, and Lek-Heng Lim (JMLR 2020, `arXiv:2004.06093`),
    *"Topology of Deep Neural Networks"* — topological invariants of neural decision regions.
- **Exact Sharpenings & Bridges Formalized Here:**
  - Exact chain-rule slope lower bound `(T / 2) * v` at `halfSuccessErr T`, unbounded slope
    amplification, and joint Bernoulli / autoregressive trajectory TV / coarse pattern-event
    coupling (`compositional_trajectory_slope_amplification`,
    `compositional_slope_exceeds_any_threshold`, `compositional_cliff_ratio`,
    `autoregressive_exact_match_bernoulli_and_tv_bridge`).
  - Two-sided scale sandwich `N_fail ≤ N_exact* ≤ N*`, converse exponential failure wall below
    `N_fail`, multiplicative horizon scaling, and exact Chinchilla compute-budget biconditional
    (`exact_emergence_scale_iff`, `emergence_failure_wall_below_scale`,
    `emergence_threshold_sandwich`, `chinchilla_compute_for_emergence_threshold`).
  - Explicit everywhere-differentiable cross-entropy witness exhibiting a discontinuous Čech-nerve
    Euler-characteristic jump `0 → 1` and mandatory zero-margin / `≥ log 2` cross-entropy barrier
    (`smooth_ceLoss_genuine_topological_bifurcation`).

## Scope & Non-Claims

- **Mechanism A (Compositional Amplification & Scaling Thresholds):** Applies to exact real-valued
  independent/uniform per-step error trajectories `(1 - ε)^T`, finite-alphabet discrete-time
  autoregressive policies (`[Fintype V]`), and deterministic parametric power laws
  `ε(N) = C N^{-α}` paired with exact Chinchilla allocation `chinchillaOptN`. Does not derive
  empirical scaling exponents `(α, α_c, β_c)` from finite-sample neural network optimization or
  data-manifold structure.
- **Mechanism B (Smooth Cross-Entropy to Topological Bifurcation):** Exhibits an explicit
  everywhere-differentiable 2-class real logit family `f : ℝ → ℝ → Fin 2 → ℝ` and proves the
  general IVT zero-margin / `≥ log 2` cross-entropy barrier for any continuous `C`-class score
  homotopy (`C ≥ 2`). Certifies that smoothness of `t ↦ ceLoss (f t x) y` does not prevent genuine
  discontinuous Čech-nerve and Euler-characteristic jumps in argmax decision topology; does not
  claim that every observed benchmark jump in large language models is topological rather than
  metric-induced.
-/

set_option autoImplicit false

namespace StandaloneProofs.OptimizationAndLearningTheory.SmoothCrossEntropyLossAndTopologicalEmergence

open scoped BigOperators
open Finset Filter Topology

noncomputable section

/-! ## Part I: Mechanism A — Compositional Trajectory Slope Amplification & Autoregressive TV Bridge -/

section CompositionalSlopeAndAutoregressiveBridge

/-- Exact `T`-step compositional trajectory success probability `(1 - ε)^T`. -/
def trajSuccess (ε : ℝ) (T : ℕ) : ℝ :=
  (1 - ε) ^ T

/-- Critical per-token error `ε_{1/2}(T) = 1 - (1 / 2)^{1 / T}` where `trajSuccess = 1 / 2`. -/
def halfSuccessErr (T : ℕ) : ℝ :=
  1 - (1 / 2 : ℝ) ^ ((1 : ℝ) / (T : ℝ))

/-- At `ε = halfSuccessErr T` (`T ≥ 1`), `T`-step trajectory reliability equals `1 / 2`. -/
theorem trajSuccess_halfSuccessErr {T : ℕ} (hT : 1 ≤ T) :
    trajSuccess (halfSuccessErr T) T = (1 : ℝ) / 2 := by
  unfold trajSuccess halfSuccessErr
  have hT_ne : (T : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  rw [show 1 - (1 - (1 / 2 : ℝ) ^ ((1 : ℝ) / (T : ℝ))) = (1 / 2 : ℝ) ^ ((1 : ℝ) / (T : ℝ)) by ring,
    ← Real.rpow_natCast, ← Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 1 / 2),
    one_div_mul_cancel hT_ne, Real.rpow_one]

/-- Exact chain-rule derivative `d/ds (1 - ε(s))^T = -T (1 - ε(s))^{T - 1} ε'(s)`. -/
theorem trajSuccess_hasDerivAt (T : ℕ) {ε : ℝ → ℝ} {s ε' : ℝ}
    (hd : HasDerivAt ε ε' s) :
    HasDerivAt (fun t => trajSuccess (ε t) T)
      (-(T : ℝ) * (1 - ε s) ^ (T - 1) * ε') s :=
  (((hasDerivAt_const s (1 : ℝ)).sub hd).pow T).congr_deriv (by dsimp; ring)

/-- **Compositional Trajectory Slope Amplification (Mechanism A):**
At `ε(s) = halfSuccessErr T` with `ε'(s) = -v` (`v > 0`), `trajSuccess` has exact derivative
`T * (1 / 2)^{(T - 1) / T} * v ≥ (T / 2) * v`. -/
theorem compositional_trajectory_slope_amplification {T : ℕ} (hT : 1 ≤ T)
    {ε : ℝ → ℝ} {s v : ℝ} (hv : 0 < v)
    (hε : ε s = halfSuccessErr T) (hd : HasDerivAt ε (-v) s) :
    HasDerivAt (fun t => trajSuccess (ε t) T)
        ((T : ℝ) * ((1 / 2 : ℝ) ^ ((1 : ℝ) / (T : ℝ))) ^ (T - 1) * v) s ∧
      ((T : ℝ) / 2) * v ≤
        (T : ℝ) * ((1 / 2 : ℝ) ^ ((1 : ℝ) / (T : ℝ))) ^ (T - 1) * v := by
  set r : ℝ := (1 / 2 : ℝ) ^ ((1 : ℝ) / (T : ℝ))
  have h1sub : 1 - ε s = r := by rw [hε]; unfold halfSuccessErr; ring
  have hderiv : HasDerivAt (fun t => trajSuccess (ε t) T) ((T : ℝ) * r ^ (T - 1) * v) s := by
    have h := trajSuccess_hasDerivAt T hd
    rw [h1sub] at h
    exact h.congr_deriv (by ring)
  have hr_pos : 0 < r := Real.rpow_pos_of_pos (by norm_num) _
  have hr_le1 : r ≤ 1 := Real.rpow_le_one (by norm_num) (by norm_num) (by positivity)
  have hr_pow : r ^ T = (1 : ℝ) / 2 := by
    simpa [r, trajSuccess, halfSuccessErr] using trajSuccess_halfSuccessErr hT
  have hT_split : r ^ T = r ^ (T - 1) * r := by
    conv_lhs => rw [show T = (T - 1) + 1 by omega, pow_succ]
  have hhalf_le : (1 : ℝ) / 2 ≤ r ^ (T - 1) := by
    linarith [mul_le_mul_of_nonneg_left hr_le1 (pow_nonneg hr_pos.le (T - 1))]
  have hT_pos : (0 : ℝ) < (T : ℝ) := by exact_mod_cast hT
  exact ⟨hderiv, by linarith [mul_le_mul_of_nonneg_left hhalf_le (mul_pos hT_pos hv).le]⟩

/-- For any target slope `M` and fixed decay speed `v > 0`, some horizon `T ≥ 1` yields
`M < (T / 2) * v`. -/
theorem compositional_slope_exceeds_any_threshold (M : ℝ) {v : ℝ} (hv : 0 < v) :
    ∃ T : ℕ, 1 ≤ T ∧ M < ((T : ℝ) / 2) * v := by
  obtain ⟨N, hN⟩ := exists_nat_gt (2 * M / v)
  refine ⟨N + 1, by omega, ?_⟩
  have hN_lt : 2 * M / v < ((N + 1 : ℕ) : ℝ) :=
    lt_trans hN (by exact_mod_cast Nat.lt_succ_self N)
  linarith [(div_lt_iff₀ hv).mp hN_lt]

/-- Exponential sharpness ratio across smooth per-token error separation `ε₂ < ε₁ < 1`. -/
theorem compositional_cliff_ratio {ε₁ ε₂ : ℝ} (hlt : ε₂ < ε₁) (hε₁ : ε₁ < 1) (T : ℕ) :
    trajSuccess ε₁ T / trajSuccess ε₂ T = ((1 - ε₁) / (1 - ε₂)) ^ T ∧
      0 < (1 - ε₁) / (1 - ε₂) ∧ (1 - ε₁) / (1 - ε₂) < 1 := by
  unfold trajSuccess
  rw [div_pow]
  have h2 : 0 < 1 - ε₂ := by linarith
  exact ⟨rfl, div_pos (by linarith) h2, (div_lt_one h2).mpr (by linarith)⟩

/-- Elementary Bernoulli inequality `1 - T * ε ≤ (1 - ε)^T` for `0 ≤ ε ≤ 1`. -/
theorem bernoulli_one_sub_pow_ge {ε : ℝ} (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1) :
    ∀ T : ℕ, 1 - (T : ℝ) * ε ≤ (1 - ε) ^ T
  | 0 => by simp
  | T + 1 => by
    have hm := mul_le_mul_of_nonneg_right (bernoulli_one_sub_pow_ge hε0 hε1 T)
      (show 0 ≤ 1 - ε by linarith)
    have hsq : 0 ≤ (T : ℝ) * ε ^ 2 := by positivity
    rw [pow_succ]
    linarith [show (1 - (T : ℝ) * ε) * (1 - ε) =
      1 - ((T + 1 : ℕ) : ℝ) * ε + (T : ℝ) * ε ^ 2 by push_cast; ring]

/-- Elementary exponential upper bound `(1 - ε)^T ≤ exp(-T * ε)` for `ε ≤ 1`. -/
theorem one_sub_pow_le_exp {ε : ℝ} (hε1 : ε ≤ 1) (T : ℕ) :
    (1 - ε) ^ T ≤ Real.exp (-(T : ℝ) * ε) := by
  calc (1 - ε) ^ T ≤ (Real.exp (-ε)) ^ T :=
        pow_le_pow_left₀ (by linarith) (by linarith [Real.add_one_le_exp (-ε)]) T
    _ = Real.exp ((T : ℝ) * (-ε)) := (Real.exp_nat_mul (-ε) T).symm
    _ = Real.exp (-(T : ℝ) * ε) := by ring_nf

/-- A finite discrete probability distribution on `α`. -/
def IsProbDist {α : Type*} [Fintype α] (p : α → ℝ) : Prop :=
  (∀ a : α, 0 ≤ p a) ∧ (∑ a : α, p a) = 1

/-- Total variation distance `TV(p, q) = (1 / 2) ∑_a |p a - q a|` on a finite space `α`. -/
def tvDist {α : Type*} [Fintype α] (p q : α → ℝ) : ℝ :=
  (1 / 2 : ℝ) * ∑ a : α, |p a - q a|

theorem tvDist_self {α : Type*} [Fintype α] (p : α → ℝ) : tvDist p p = 0 := by
  simp [tvDist]

/-- Universal event probability stability: `|P(B) - Q(B)| ≤ TV(p, q)` for every event `B`. -/
theorem abs_event_prob_sub_le_tvDist {α : Type*} [Fintype α] [DecidableEq α]
    {p q : α → ℝ} (hp : IsProbDist p) (hq : IsProbDist q) (B : Finset α) :
    |(∑ a ∈ B, p a) - (∑ a ∈ B, q a)| ≤ tvDist p q := by
  have htot : (∑ a ∈ B, (p a - q a)) + (∑ a ∈ Bᶜ, (p a - q a)) = 0 := by
    rw [Finset.sum_add_sum_compl, Finset.sum_sub_distrib, hp.2, hq.2, sub_self]
  have h1 := Finset.abs_sum_le_sum_abs (fun a => p a - q a) B
  have h2 : |∑ a ∈ B, (p a - q a)| ≤ ∑ a ∈ Bᶜ, |p a - q a| := by
    rw [show (∑ a ∈ B, (p a - q a)) = -(∑ a ∈ Bᶜ, (p a - q a)) by linarith, abs_neg]
    exact Finset.abs_sum_le_sum_abs _ _
  have hall := Finset.sum_add_sum_compl B (fun a => |p a - q a|)
  rw [← Finset.sum_sub_distrib]
  unfold tvDist
  linarith

/-- A discrete-time autoregressive next-token policy over vocabulary `V`. -/
abbrev ARPolicy (V : Type*) := (t : ℕ) → (Fin t → V) → V → ℝ

/-- Validity of an autoregressive policy: every prefix-conditioned next-token law is a
probability distribution. -/
def IsValidARPolicy {V : Type*} [Fintype V] (P : ARPolicy V) : Prop :=
  ∀ (t : ℕ) (h : Fin t → V), IsProbDist (P t h)

/-- Exact `T`-step autoregressive trajectory probability induced by policy `P`. -/
def trajProb {V : Type*} (P : ARPolicy V) : (T : ℕ) → (Fin T → V) → ℝ
  | 0, _ => 1
  | T + 1, y => trajProb P T (fun i => y i.castSucc) * P T (fun i => y i.castSucc) (y (Fin.last T))

/-- Equivalence splitting a `(T + 1)`-token sequence into its `T`-token prefix and final token. -/
def finSuccEquivProd (T : ℕ) (V : Type*) : (Fin (T + 1) → V) ≃ (Fin T → V) × V where
  toFun y := (fun i => y i.castSucc, y (Fin.last T))
  invFun p := Fin.snoc p.1 p.2
  left_inv y := funext fun i => Fin.lastCases (by simp [Fin.snoc]) (fun j => by simp [Fin.snoc]) i
  right_inv p := Prod.ext (funext fun j => by simp [Fin.snoc]) (by simp [Fin.snoc])

/-- Every valid autoregressive policy induces a valid probability distribution on `Fin T → V`. -/
theorem trajProb_isProbDist {V : Type*} [Fintype V] {P : ARPolicy V}
    (hP : IsValidARPolicy P) : ∀ T : ℕ, IsProbDist (trajProb P T)
  | 0 => ⟨fun _ => by norm_num [trajProb], by simp [trajProb]⟩
  | T + 1 => by
    have ih := trajProb_isProbDist hP T
    refine ⟨fun y => mul_nonneg (ih.1 _) ((hP T _).1 _), ?_⟩
    rw [Fintype.sum_equiv (finSuccEquivProd T V) (trajProb P (T + 1))
        (fun p => trajProb P T p.1 * P T p.1 p.2) (fun _ => rfl), Fintype.sum_prod_type]
    have hinner : ∀ h : Fin T → V, ∑ v : V, trajProb P T h * P T h v = trajProb P T h := fun h => by
      rw [← Finset.mul_sum, (hP T h).2, mul_one]
    rw [Finset.sum_congr rfl (fun h _ => hinner h), ih.2]

/-- Single-step recursive total-variation inequality for autoregressive rollouts. -/
theorem tvDist_trajProb_succ_le {V : Type*} [Fintype V] {P Q : ARPolicy V}
    (hP : IsValidARPolicy P) (hQ : IsValidARPolicy Q) (T : ℕ) :
    tvDist (trajProb P (T + 1)) (trajProb Q (T + 1)) ≤
      tvDist (trajProb P T) (trajProb Q T) +
      ∑ h : Fin T → V, trajProb P T h * tvDist (P T h) (Q T h) := by
  have hPdist := trajProb_isProbDist hP T
  unfold tvDist
  rw [Fintype.sum_equiv (finSuccEquivProd T V)
      (fun y => |trajProb P (T + 1) y - trajProb Q (T + 1) y|)
      (fun p => |trajProb P T p.1 * P T p.1 p.2 - trajProb Q T p.1 * Q T p.1 p.2|) (fun _ => rfl),
    Fintype.sum_prod_type]
  have hpt : ∀ (h : Fin T → V) (v : V),
      |trajProb P T h * P T h v - trajProb Q T h * Q T h v| ≤
        |trajProb P T h - trajProb Q T h| * Q T h v + trajProb P T h * |P T h v - Q T h v| :=
    fun h v => by
      rw [show trajProb P T h * P T h v - trajProb Q T h * Q T h v =
          (trajProb P T h - trajProb Q T h) * Q T h v +
          trajProb P T h * (P T h v - Q T h v) by ring]
      exact (abs_add_le _ _).trans_eq (by
        rw [abs_mul, abs_mul, abs_of_nonneg ((hQ T h).1 v), abs_of_nonneg (hPdist.1 h)])
  have hsum_v : ∀ h : Fin T → V,
      ∑ v : V, |trajProb P T h * P T h v - trajProb Q T h * Q T h v| ≤
        |trajProb P T h - trajProb Q T h| + trajProb P T h * ∑ v : V, |P T h v - Q T h v| :=
    fun h =>
      calc ∑ v : V, |trajProb P T h * P T h v - trajProb Q T h * Q T h v|
          ≤ ∑ v : V, (|trajProb P T h - trajProb Q T h| * Q T h v +
              trajProb P T h * |P T h v - Q T h v|) := Finset.sum_le_sum fun v _ => hpt h v
        _ = |trajProb P T h - trajProb Q T h| + trajProb P T h * ∑ v : V, |P T h v - Q T h v| := by
            rw [Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum, (hQ T h).2, mul_one]
  have hsum_all := (Finset.sum_le_sum fun h (_ : h ∈ Finset.univ) => hsum_v h).trans_eq
    Finset.sum_add_distrib
  have hfactor : ∑ h : Fin T → V, trajProb P T h * ((1 / 2 : ℝ) * ∑ v : V, |P T h v - Q T h v|) =
      (1 / 2 : ℝ) * ∑ h : Fin T → V, trajProb P T h * ∑ v : V, |P T h v - Q T h v| := by
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun _ _ => by ring
  rw [hfactor]
  linarith

/-- **Exact Telescoping Trajectory TV Coupling Bound:** -/
theorem autoregressive_tv_telescoping_bound {V : Type*} [Fintype V] {P Q : ARPolicy V}
    (hP : IsValidARPolicy P) (hQ : IsValidARPolicy Q) :
    ∀ T : ℕ,
      tvDist (trajProb P T) (trajProb Q T) ≤
        ∑ t : Fin T, ∑ h : Fin t.val → V, trajProb P t.val h * tvDist (P t.val h) (Q t.val h)
  | 0 => by rw [show trajProb P 0 = trajProb Q 0 from rfl, tvDist_self]; simp
  | T + 1 => by
    rw [Fin.sum_univ_castSucc]
    simp only [Fin.val_castSucc, Fin.val_last]
    exact (tvDist_trajProb_succ_le hP hQ T).trans
      (add_le_add (autoregressive_tv_telescoping_bound hP hQ T) le_rfl)

/-- Uniform per-step TV `≤ ε` caps `T`-step autoregressive trajectory TV by `T * ε`. -/
theorem autoregressive_tv_uniform_step_bound {V : Type*} [Fintype V] {P Q : ARPolicy V}
    (hP : IsValidARPolicy P) (hQ : IsValidARPolicy Q) {ε : ℝ}
    (hε : ∀ (t : ℕ) (h : Fin t → V), tvDist (P t h) (Q t h) ≤ ε) (T : ℕ) :
    tvDist (trajProb P T) (trajProb Q T) ≤ (T : ℝ) * ε := by
  have hterm : ∀ t : Fin T,
      ∑ h : Fin t.val → V, trajProb P t.val h * tvDist (P t.val h) (Q t.val h) ≤ ε := fun t => by
    have hd := trajProb_isProbDist hP t.val
    calc ∑ h : Fin t.val → V, trajProb P t.val h * tvDist (P t.val h) (Q t.val h)
        ≤ ∑ h : Fin t.val → V, trajProb P t.val h * ε :=
          Finset.sum_le_sum fun h _ => mul_le_mul_of_nonneg_left (hε t.val h) (hd.1 h)
      _ = ε := by rw [← Finset.sum_mul, hd.2, one_mul]
  exact (autoregressive_tv_telescoping_bound hP hQ T).trans
    ((Finset.sum_le_sum fun t _ => hterm t).trans_eq (by simp))

/-- **Autoregressive TV & Bernoulli Trajectory Bridge:**
Uniform per-step TV `≤ ε` simultaneously bounds exact-match reliability (`1 - T * ε ≤ (1 - ε)^T`),
`T`-step trajectory TV (`≤ T * ε`), and every coarse response-pattern probability shift
(`≤ T * ε`). -/
theorem autoregressive_exact_match_bernoulli_and_tv_bridge
    {V P : Type*} [Fintype V] {Ppol Qpol : ARPolicy V} {T : ℕ} {ε : ℝ}
    (hP : IsValidARPolicy Ppol) (hQ : IsValidARPolicy Qpol)
    (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1)
    (hstep : ∀ (t : ℕ) (h : Fin t → V), tvDist (Ppol t h) (Qpol t h) ≤ ε)
    (π : (Fin T → V) → P) (B : P → Prop) [DecidablePred B] :
    1 - (T : ℝ) * ε ≤ trajSuccess ε T ∧
      tvDist (trajProb Ppol T) (trajProb Qpol T) ≤ (T : ℝ) * ε ∧
      |∑ y ∈ Finset.univ.filter (fun y => B (π y)), trajProb Ppol T y -
          ∑ y ∈ Finset.univ.filter (fun y => B (π y)), trajProb Qpol T y| ≤ (T : ℝ) * ε := by
  classical
  have htv := autoregressive_tv_uniform_step_bound hP hQ hstep T
  have hpat := abs_event_prob_sub_le_tvDist (trajProb_isProbDist hP T) (trajProb_isProbDist hQ T)
    (Finset.univ.filter (fun y : Fin T → V => B (π y)))
  exact ⟨bernoulli_one_sub_pow_ge hε0 hε1 T, htv, le_trans hpat htv⟩

end CompositionalSlopeAndAutoregressiveBridge

/-! ## Part II: Sharp Two-Sided Power-Law Emergence Scale Thresholds & Chinchilla Compute Budget -/

section EmergenceScalingThresholds

/-- Smooth power-law per-token error curve `ε(N) = C * N^{-α}`. -/
def powerLawErr (C α N : ℝ) : ℝ :=
  C * N ^ (-α)

/-- Bernoulli critical parameter scale `N*(T, δ) = (C * T / δ)^{1 / α}`. -/
def emergenceScaleThreshold (C α δ : ℝ) (T : ℕ) : ℝ :=
  (C * (T : ℝ) / δ) ^ (1 / α)

/-- Exact sharp `iff` emergence scale `N_exact*(T, δ) = (C / (1 - (1 - δ)^{1 / T}))^{1 / α}`. -/
def exactEmergenceScale (C α δ : ℝ) (T : ℕ) : ℝ :=
  (C / (1 - (1 - δ) ^ ((1 : ℝ) / (T : ℝ)))) ^ (1 / α)

/-- Exponential lower-bound failure wall `N_fail(T, δ) = (C * T / (-log (1 - δ)))^{1 / α}`. -/
def failureWallScale (C α δ : ℝ) (T : ℕ) : ℝ :=
  (C * (T : ℝ) / (-Real.log (1 - δ))) ^ (1 / α)

/-- Exact power-law inversion equivalence: `powerLawErr C α N ≤ r ↔ (C / r)^{1 / α} ≤ N`. -/
theorem powerLawErr_le_iff_scale_ge {C α N r : ℝ}
    (hC : 0 < C) (hα : 0 < α) (hr : 0 < r) (hN : 0 < N) :
    powerLawErr C α N ≤ r ↔ (C / r) ^ (1 / α) ≤ N := by
  unfold powerLawErr
  have hCr : 0 < C / r := div_pos hC hr
  rw [Real.rpow_neg hN.le, ← div_eq_mul_inv, div_le_iff₀ (Real.rpow_pos_of_pos hN α),
    ← div_le_iff₀' hr]
  refine ⟨fun h => ?_, fun h => ?_⟩
  · have hpow := Real.rpow_le_rpow hCr.le h (by positivity : (0 : ℝ) ≤ 1 / α)
    rwa [← Real.rpow_mul hN.le, mul_one_div_cancel hα.ne', Real.rpow_one] at hpow
  · have hpow := Real.rpow_le_rpow (Real.rpow_pos_of_pos hCr _).le h hα.le
    rwa [← Real.rpow_mul hCr.le, one_div_mul_cancel hα.ne', Real.rpow_one] at hpow

/-- Strict power-law inversion equivalence: `r < powerLawErr C α N ↔ N < (C / r)^{1 / α}`. -/
theorem powerLawErr_gt_iff_scale_lt {C α N r : ℝ}
    (hC : 0 < C) (hα : 0 < α) (hr : 0 < r) (hN : 0 < N) :
    r < powerLawErr C α N ↔ N < (C / r) ^ (1 / α) := by
  rw [← not_le, ← not_le]
  exact not_congr (powerLawErr_le_iff_scale_ge hC hα hr hN)

/-- Strict antitone decay of `powerLawErr C α N` in parameter scale `N > 0`. -/
theorem powerLawErr_strictAnti_N {C α N₁ N₂ : ℝ}
    (hC : 0 < C) (hα : 0 < α) (hN₁ : 0 < N₁) (hlt : N₁ < N₂) :
    powerLawErr C α N₂ < powerLawErr C α N₁ := by
  unfold powerLawErr
  rw [Real.rpow_neg hN₁.le, Real.rpow_neg (lt_trans hN₁ hlt).le, ← div_eq_mul_inv,
    ← div_eq_mul_inv]
  exact div_lt_div_of_pos_left hC (Real.rpow_pos_of_pos hN₁ α)
    (Real.rpow_lt_rpow hN₁.le hlt hα)

/-- **Emergence Scaling Threshold Sufficiency (`N ≥ (C * T / δ)^{1 / α}`):**
Guarantees `0 < ε(N) ≤ δ / T ≤ 1`, `T * ε(N) ≤ δ`, and `1 - δ ≤ trajSuccess (ε(N)) T`. -/
theorem emergence_scale_threshold_sufficient {C α δ N : ℝ} {T : ℕ}
    (hC : 0 < C) (hα : 0 < α) (hδ0 : 0 < δ) (hδ1 : δ ≤ 1) (hT : 1 ≤ T)
    (hN : emergenceScaleThreshold C α δ T ≤ N) :
    0 < powerLawErr C α N ∧
      powerLawErr C α N ≤ δ / (T : ℝ) ∧
      powerLawErr C α N ≤ 1 ∧
      (T : ℝ) * powerLawErr C α N ≤ δ ∧
      1 - δ ≤ trajSuccess (powerLawErr C α N) T := by
  have hT_pos : (0 : ℝ) < (T : ℝ) := by exact_mod_cast hT
  have hN_pos : 0 < N :=
    lt_of_lt_of_le (Real.rpow_pos_of_pos (div_pos (mul_pos hC hT_pos) hδ0) _) hN
  have herr_pos : 0 < powerLawErr C α N := mul_pos hC (Real.rpow_pos_of_pos hN_pos _)
  have herr_le : powerLawErr C α N ≤ δ / (T : ℝ) := by
    rw [powerLawErr_le_iff_scale_ge hC hα (div_pos hδ0 hT_pos) hN_pos,
      show C / (δ / (T : ℝ)) = C * (T : ℝ) / δ by field_simp [hT_pos.ne', hδ0.ne']]
    exact hN
  have herr_le1 : powerLawErr C α N ≤ 1 :=
    le_trans herr_le ((div_le_one hT_pos).mpr (le_trans hδ1 (by exact_mod_cast hT)))
  have hT_mul : (T : ℝ) * powerLawErr C α N ≤ δ := by
    simpa [mul_div_cancel₀ δ hT_pos.ne'] using mul_le_mul_of_nonneg_left herr_le hT_pos.le
  exact ⟨herr_pos, herr_le, herr_le1, hT_mul,
    by unfold trajSuccess; linarith [bernoulli_one_sub_pow_ge herr_pos.le herr_le1 T]⟩

/-- **Sharp Exact Biconditional (`1 - δ ≤ (1 - ε(N))^T ↔ N_exact* ≤ N`).** -/
theorem exact_emergence_scale_iff {C α δ N : ℝ} {T : ℕ}
    (hC : 0 < C) (hα : 0 < α) (hδ0 : 0 < δ) (hδ1 : δ < 1) (hT : 1 ≤ T)
    (hN0 : 0 < N) (herr1 : powerLawErr C α N ≤ 1) :
    1 - δ ≤ trajSuccess (powerLawErr C α N) T ↔ exactEmergenceScale C α δ T ≤ N := by
  have hT_pos : (0 : ℝ) < (T : ℝ) := by exact_mod_cast hT
  have h1δ_pos : 0 < 1 - δ := by linarith
  have hcrit_pos : 0 < 1 - (1 - δ) ^ ((1 : ℝ) / (T : ℝ)) := by
    linarith [Real.rpow_lt_one h1δ_pos.le (show 1 - δ < 1 by linarith)
      (by positivity : (0 : ℝ) < 1 / (T : ℝ))]
  have hstep1 : 1 - δ ≤ trajSuccess (powerLawErr C α N) T ↔
      (1 - δ) ^ ((1 : ℝ) / (T : ℝ)) ≤ 1 - powerLawErr C α N := by
    unfold trajSuccess
    refine ⟨fun h => ?_, fun h => ?_⟩
    · have hpow := Real.rpow_le_rpow h1δ_pos.le h (by positivity : (0 : ℝ) ≤ 1 / (T : ℝ))
      rwa [← Real.rpow_natCast, ← Real.rpow_mul (by linarith), mul_one_div_cancel hT_pos.ne',
        Real.rpow_one] at hpow
    · have hpow := Real.rpow_le_rpow (Real.rpow_pos_of_pos h1δ_pos _).le h hT_pos.le
      rwa [← Real.rpow_mul h1δ_pos.le, one_div_mul_cancel hT_pos.ne', Real.rpow_one,
        Real.rpow_natCast] at hpow
  rw [hstep1, show ((1 - δ) ^ ((1 : ℝ) / (T : ℝ)) ≤ 1 - powerLawErr C α N ↔
      powerLawErr C α N ≤ 1 - (1 - δ) ^ ((1 : ℝ) / (T : ℝ))) from
        ⟨fun h => by linarith, fun h => by linarith⟩]
  exact powerLawErr_le_iff_scale_ge hC hα hcrit_pos hN0

/-- **Converse Emergence Failure Wall (`N < N_fail(T, δ) ⇒ (1 - ε(N))^T < 1 - δ`).** -/
theorem emergence_failure_wall_below_scale {C α δ N : ℝ} {T : ℕ}
    (hC : 0 < C) (hα : 0 < α) (hδ0 : 0 < δ) (hδ1 : δ < 1) (hT : 1 ≤ T)
    (hN0 : 0 < N) (herr1 : powerLawErr C α N ≤ 1)
    (hN_lt : N < failureWallScale C α δ T) :
    trajSuccess (powerLawErr C α N) T < 1 - δ := by
  have hT_pos : (0 : ℝ) < (T : ℝ) := by exact_mod_cast hT
  have h1δ_pos : 0 < 1 - δ := by linarith
  have hneglog_pos : 0 < -Real.log (1 - δ) := by
    linarith [Real.log_neg h1δ_pos (by linarith : 1 - δ < 1)]
  have herr_gt : (-Real.log (1 - δ)) / (T : ℝ) < powerLawErr C α N := by
    rw [powerLawErr_gt_iff_scale_lt hC hα (div_pos hneglog_pos hT_pos) hN0,
      show C / ((-Real.log (1 - δ)) / (T : ℝ)) = C * (T : ℝ) / (-Real.log (1 - δ)) by
        field_simp [hT_pos.ne', hneglog_pos.ne']]
    exact hN_lt
  have hT_gt : -Real.log (1 - δ) < (T : ℝ) * powerLawErr C α N := by
    simpa [mul_div_cancel₀ _ hT_pos.ne'] using mul_lt_mul_of_pos_left herr_gt hT_pos
  have hexp_lt : Real.exp (-(T : ℝ) * powerLawErr C α N) < 1 - δ := by
    simpa [Real.exp_log h1δ_pos] using
      Real.exp_lt_exp.mpr (show -(T : ℝ) * powerLawErr C α N < Real.log (1 - δ) by linarith)
  exact lt_of_le_of_lt (one_sub_pow_le_exp herr1 T) hexp_lt

/-- **Tight Two-Sided Scale Sandwich (`N_fail ≤ N_exact* ≤ N*`).** -/
theorem emergence_threshold_sandwich {C α δ : ℝ} {T : ℕ}
    (hC : 0 < C) (hα : 0 < α) (hδ0 : 0 < δ) (hδ1 : δ < 1) (hT : 1 ≤ T) :
    failureWallScale C α δ T ≤ exactEmergenceScale C α δ T ∧
      exactEmergenceScale C α δ T ≤ emergenceScaleThreshold C α δ T := by
  have hT_pos : (0 : ℝ) < (T : ℝ) := by exact_mod_cast hT
  have h1δ_pos : 0 < 1 - δ := by linarith
  have hneglog_pos : 0 < -Real.log (1 - δ) := by
    linarith [Real.log_neg h1δ_pos (by linarith : 1 - δ < 1)]
  set ε₀ : ℝ := 1 - (1 - δ) ^ ((1 : ℝ) / (T : ℝ))
  have hε₀_pos : 0 < ε₀ := by
    linarith [Real.rpow_lt_one h1δ_pos.le (by linarith : 1 - δ < 1)
      (by positivity : (0 : ℝ) < 1 / (T : ℝ))]
  have hε₀_le1 : ε₀ ≤ 1 := by linarith [Real.rpow_nonneg h1δ_pos.le ((1 : ℝ) / (T : ℝ))]
  have hpow_eq : (1 - ε₀) ^ T = 1 - δ := by
    rw [show 1 - ε₀ = (1 - δ) ^ ((1 : ℝ) / (T : ℝ)) by dsimp [ε₀]; ring,
      ← Real.rpow_natCast, ← Real.rpow_mul h1δ_pos.le, one_div_mul_cancel hT_pos.ne',
      Real.rpow_one]
  have hε₀_le_neglog : ε₀ ≤ (-Real.log (1 - δ)) / (T : ℝ) := by
    have hlog := Real.log_le_log h1δ_pos (hpow_eq ▸ one_sub_pow_le_exp hε₀_le1 T)
    rw [Real.log_exp] at hlog
    exact (le_div_iff₀ hT_pos).mpr (by linarith)
  have hδT_le_ε₀ : δ / (T : ℝ) ≤ ε₀ := by
    have hδT_le1 : δ / (T : ℝ) ≤ 1 :=
      (div_le_one hT_pos).mpr (le_trans hδ1.le (by exact_mod_cast hT))
    have hbern := bernoulli_one_sub_pow_ge (div_nonneg hδ0.le hT_pos.le) hδT_le1 T
    rw [mul_div_cancel₀ δ hT_pos.ne'] at hbern
    have hpow := Real.rpow_le_rpow h1δ_pos.le hbern (by positivity : (0 : ℝ) ≤ 1 / (T : ℝ))
    rw [← Real.rpow_natCast, ← Real.rpow_mul (by linarith), mul_one_div_cancel hT_pos.ne',
      Real.rpow_one] at hpow
    dsimp [ε₀]
    linarith
  refine ⟨Real.rpow_le_rpow (by positivity) ?_ (by positivity),
    Real.rpow_le_rpow (by positivity) ?_ (by positivity)⟩
  · rw [show C * (T : ℝ) / (-Real.log (1 - δ)) = C / ((-Real.log (1 - δ)) / (T : ℝ)) by
      field_simp [hT_pos.ne', hneglog_pos.ne']]
    exact div_le_div_of_nonneg_left hC.le hε₀_pos hε₀_le_neglog
  · rw [show C * (T : ℝ) / δ = C / (δ / (T : ℝ)) by field_simp [hT_pos.ne', hδ0.ne']]
    exact div_le_div_of_nonneg_left hC.le (div_pos hδ0 hT_pos) hδT_le_ε₀

/-- **Horizon & Tolerance Scaling Laws of `emergenceScaleThreshold`:**
Multiplying horizon `T` by `k` multiplies the critical parameter scale by `k^{1 / α}`; the
threshold is strictly increasing in `T` and strictly decreasing in failure tolerance `δ`. -/
theorem emergenceScaleThreshold_horizon_scaling {C α δ : ℝ} (hC : 0 < C) (hα : 0 < α)
    (hδ : 0 < δ) :
    (∀ (k T : ℕ), 1 ≤ k → 1 ≤ T →
      emergenceScaleThreshold C α δ (k * T) =
        (k : ℝ) ^ (1 / α) * emergenceScaleThreshold C α δ T) ∧
    (∀ {T₁ T₂ : ℕ}, 1 ≤ T₁ → T₁ < T₂ →
      emergenceScaleThreshold C α δ T₁ < emergenceScaleThreshold C α δ T₂) ∧
    (∀ {δ₁ δ₂ : ℝ} {T : ℕ}, 0 < δ₁ → δ₁ < δ₂ → 1 ≤ T →
      emergenceScaleThreshold C α δ₂ T < emergenceScaleThreshold C α δ₁ T) := by
  refine ⟨fun k T _ _ => ?_, fun _ hlt => ?_, fun {δ₁ δ₂ T} hδ₁ hlt hT => ?_⟩
  · unfold emergenceScaleThreshold
    rw [show C * ((k * T : ℕ) : ℝ) / δ = (k : ℝ) * (C * (T : ℝ) / δ) by push_cast; ring,
      Real.mul_rpow (by positivity) (by positivity)]
  · exact Real.rpow_lt_rpow (by positivity)
      (div_lt_div_of_pos_right (mul_lt_mul_of_pos_left (by exact_mod_cast hlt) hC) hδ)
      (by positivity)
  · have hT_pos : (0 : ℝ) < (T : ℝ) := by exact_mod_cast hT
    exact Real.rpow_lt_rpow (div_nonneg (mul_nonneg hC.le hT_pos.le) (lt_trans hδ₁ hlt).le)
      (div_lt_div_of_pos_left (mul_pos hC hT_pos) hδ₁ hlt) (by positivity)

/-- Closed-form Chinchilla compute-optimal parameter count `N*(C_comp)` for loss
`E + A N^{-α_c} + B D^{-β_c}` under exact training compute constraint `κ N D = C_comp`. -/
def chinchillaOptN (A B α_c β_c κ C_comp : ℝ) : ℝ :=
  ((α_c * A) / (β_c * B)) ^ (1 / (α_c + β_c)) * (C_comp / κ) ^ (β_c / (α_c + β_c))

theorem chinchillaOptN_pos {A B α_c β_c κ C_comp : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hαc : 0 < α_c) (hβc : 0 < β_c)
    (hκ : 0 < κ) (hCcomp : 0 < C_comp) :
    0 < chinchillaOptN A B α_c β_c κ C_comp :=
  mul_pos (Real.rpow_pos_of_pos (div_pos (mul_pos hαc hA) (mul_pos hβc hB)) _)
    (Real.rpow_pos_of_pos (div_pos hCcomp hκ) _)

/-- **Compute-Optimal Emergence Compute Budget:**
Achieving `emergenceScaleThreshold C α δ T ≤ chinchillaOptN A B α_c β_c κ C_comp` is equivalent to
exceeding the explicit Chinchilla compute budget
`κ * ((β_c * B) / (α_c * A))^{1 / β_c} * (C * T / δ)^{(α_c + β_c) / (α * β_c)} ≤ C_comp`,
which guarantees `1 - δ ≤ trajSuccess (powerLawErr C α (chinchillaOptN ...)) T`. -/
theorem chinchilla_compute_for_emergence_threshold
    {A B α_c β_c κ C_comp C α δ : ℝ} {T : ℕ}
    (hA : 0 < A) (hB : 0 < B) (hαc : 0 < α_c) (hβc : 0 < β_c)
    (hκ : 0 < κ) (hCcomp : 0 < C_comp)
    (hC : 0 < C) (hα : 0 < α) (hδ0 : 0 < δ) (hδ1 : δ ≤ 1) (hT : 1 ≤ T) :
    (emergenceScaleThreshold C α δ T ≤ chinchillaOptN A B α_c β_c κ C_comp ↔
      κ * ((β_c * B) / (α_c * A)) ^ (1 / β_c) *
          (C * (T : ℝ) / δ) ^ ((α_c + β_c) / (α * β_c)) ≤ C_comp) ∧
    (κ * ((β_c * B) / (α_c * A)) ^ (1 / β_c) *
        (C * (T : ℝ) / δ) ^ ((α_c + β_c) / (α * β_c)) ≤ C_comp →
      1 - δ ≤ trajSuccess (powerLawErr C α (chinchillaOptN A B α_c β_c κ C_comp)) T) := by
  have hT_pos : (0 : ℝ) < (T : ℝ) := by exact_mod_cast hT
  have hαβ : 0 < α_c + β_c := by linarith
  have hCTδ : 0 < C * (T : ℝ) / δ := div_pos (mul_pos hC hT_pos) hδ0
  have h1 : 0 < α_c * A := mul_pos hαc hA
  have h2 : 0 < β_c * B := mul_pos hβc hB
  have hLHS_pos : 0 < emergenceScaleThreshold C α δ T := Real.rpow_pos_of_pos hCTδ _
  have hRHS_pos : 0 < chinchillaOptN A B α_c β_c κ C_comp :=
    chinchillaOptN_pos hA hB hαc hβc hκ hCcomp
  have hBud_pos : 0 < κ * ((β_c * B) / (α_c * A)) ^ (1 / β_c) *
      (C * (T : ℝ) / δ) ^ ((α_c + β_c) / (α * β_c)) :=
    mul_pos (mul_pos hκ (Real.rpow_pos_of_pos (div_pos h2 h1) _)) (Real.rpow_pos_of_pos hCTδ _)
  have hiff : emergenceScaleThreshold C α δ T ≤ chinchillaOptN A B α_c β_c κ C_comp ↔
      κ * ((β_c * B) / (α_c * A)) ^ (1 / β_c) *
        (C * (T : ℝ) / δ) ^ ((α_c + β_c) / (α * β_c)) ≤ C_comp := by
    rw [← Real.log_le_log_iff hLHS_pos hRHS_pos, ← Real.log_le_log_iff hBud_pos hCcomp]
    unfold emergenceScaleThreshold chinchillaOptN
    rw [Real.log_rpow hCTδ,
      Real.log_mul (Real.rpow_pos_of_pos (div_pos h1 h2) _).ne'
        (Real.rpow_pos_of_pos (div_pos hCcomp hκ) _).ne',
      Real.log_rpow (div_pos h1 h2), Real.log_rpow (div_pos hCcomp hκ),
      Real.log_div h1.ne' h2.ne', Real.log_div hCcomp.ne' hκ.ne',
      Real.log_mul (mul_pos hκ (Real.rpow_pos_of_pos (div_pos h2 h1) _)).ne'
        (Real.rpow_pos_of_pos hCTδ _).ne',
      Real.log_mul hκ.ne' (Real.rpow_pos_of_pos (div_pos h2 h1) _).ne',
      Real.log_rpow (div_pos h2 h1), Real.log_div h2.ne' h1.ne', Real.log_rpow hCTδ]
    have hmul_iff : ∀ x y : ℝ, x ≤ y ↔
        ((α_c + β_c) / β_c) * x ≤ ((α_c + β_c) / β_c) * y := fun x y =>
      (mul_le_mul_iff_right₀ (div_pos hαβ hβc)).symm
    rw [hmul_iff]
    have hL : ((α_c + β_c) / β_c) * (1 / α * Real.log (C * (T : ℝ) / δ)) =
        (α_c + β_c) / (α * β_c) * Real.log (C * (T : ℝ) / δ) := by
      field_simp [hα.ne', hβc.ne']
    have hR : ((α_c + β_c) / β_c) * (1 / (α_c + β_c) * (Real.log (α_c * A) - Real.log (β_c * B)) +
          β_c / (α_c + β_c) * (Real.log C_comp - Real.log κ)) =
        Real.log C_comp - (Real.log κ + 1 / β_c * (Real.log (β_c * B) - Real.log (α_c * A))) := by
      field_simp [hαβ.ne', hβc.ne']
      ring
    rw [hL, hR]
    exact ⟨fun h => by linarith, fun h => by linarith⟩
  exact ⟨hiff, fun hcomp =>
    (emergence_scale_threshold_sufficient hC hα hδ0 hδ1 hT (hiff.mpr hcomp)).2.2.2.2⟩

end EmergenceScalingThresholds

/-! ## Part III: Mechanism B — Simplicial Čech-Nerve Euler Characteristic & Genuine Topological Bifurcation -/

section SmoothCrossEntropyTopologicalBifurcation

/-- A finite subset `S` spans a simplex in the Čech nerve of `U : ι → Set X` iff `⋂ i ∈ S, U i`
is nonempty. -/
def CechSimplex {X ι : Type*} (U : ι → Set X) (S : Finset ι) : Prop :=
  (⋂ i ∈ S, U i).Nonempty

/-- The finset of `k`-simplices (`(k + 1)`-element subsets with nonempty intersection) in the Čech
nerve of a finite cover `U : ι → Set X`. -/
def nerveSimplices {X ι : Type*} [Fintype ι] [DecidableEq ι] (U : ι → Set X) (k : ℕ) :
    Finset (Finset ι) :=
  @Finset.filter (Finset ι) (fun S => S.card = k + 1 ∧ CechSimplex U S) (Classical.decPred _)
    Finset.univ

private theorem mem_nerveSimplices_iff {X ι : Type*} [Fintype ι] [DecidableEq ι]
    {U : ι → Set X} {k : ℕ} {S : Finset ι} :
    S ∈ nerveSimplices U k ↔ S.card = k + 1 ∧ CechSimplex U S := by
  simp [nerveSimplices]

/-- The finset of all nonempty simplices in the Čech nerve of a finite cover `U : ι → Set X`. -/
def nerveNonemptySimplices {X ι : Type*} [Fintype ι] [DecidableEq ι] (U : ι → Set X) :
    Finset (Finset ι) :=
  @Finset.filter (Finset ι) (fun S => S.Nonempty ∧ CechSimplex U S) (Classical.decPred _)
    Finset.univ

private theorem mem_nerveNonemptySimplices_iff {X ι : Type*} [Fintype ι] [DecidableEq ι]
    {U : ι → Set X} {S : Finset ι} :
    S ∈ nerveNonemptySimplices U ↔ S.Nonempty ∧ CechSimplex U S := by
  simp [nerveNonemptySimplices]

/-- Simplicial nerve `f`-vector: `f_k(N(U)) = |{S ⊆ ι | |S| = k + 1 ∧ ⋂_{i ∈ S} U_i ≠ ∅}|`. -/
def nerveFVec {X ι : Type*} [Fintype ι] [DecidableEq ι] (U : ι → Set X) (k : ℕ) : ℕ :=
  (nerveSimplices U k).card

/-- Simplicial nerve Euler characteristic `χ(N(U)) = ∑_{k=0}^{|ι|-1} (-1)^k f_k(N(U))`. -/
def nerveEulerChar {X ι : Type*} [Fintype ι] [DecidableEq ι] (U : ι → Set X) : ℤ :=
  ∑ k ∈ Finset.range (Fintype.card ι), (-1 : ℤ) ^ k * (nerveFVec U k : ℤ)

/-- Equivalent direct sum over all nonempty Čech simplices:
`nerveEulerChar U = ∑_{S nonempty simplex} (-1)^{|S| - 1}`. -/
theorem nerveEulerChar_eq_sum_simplices {X ι : Type*} [Fintype ι] [DecidableEq ι]
    (U : ι → Set X) :
    nerveEulerChar U =
      ∑ S ∈ nerveNonemptySimplices U, (-1 : ℤ) ^ (S.card - 1) := by
  classical
  have hmaps : ∀ S ∈ nerveNonemptySimplices U, S.card - 1 ∈ Finset.range (Fintype.card ι) :=
    fun S hS => by
      have hpos := Finset.card_pos.mpr (mem_nerveNonemptySimplices_iff.mp hS).1
      have hle := Finset.card_le_univ S
      exact Finset.mem_range.mpr (by omega)
  rw [← Finset.sum_fiberwise_of_maps_to hmaps]
  unfold nerveEulerChar nerveFVec
  refine Finset.sum_congr rfl fun k _ => ?_
  have hfilt : (nerveNonemptySimplices U).filter (fun S => S.card - 1 = k) = nerveSimplices U k := by
    ext S
    rw [Finset.mem_filter, mem_nerveNonemptySimplices_iff, mem_nerveSimplices_iff]
    exact ⟨fun ⟨⟨hne, hs⟩, hc⟩ => ⟨by have := Finset.card_pos.mpr hne; omega, hs⟩,
      fun ⟨hc, hs⟩ => ⟨⟨Finset.card_pos.mp (by omega), hs⟩, by omega⟩⟩
  rw [hfilt]
  rw [Finset.sum_congr rfl fun S hS => by rw [(mem_nerveSimplices_iff.mp hS).1, Nat.add_sub_cancel],
    Finset.sum_const, nsmul_eq_mul, mul_comm]

/-- **Contractible Simplicial Cone Theorem (`χ(Cone) = 1`):**
Any finite Čech nerve admitting a cone vertex `i₀` has Euler characteristic `1`. -/
theorem nerveEulerChar_cone_one {X ι : Type*} [Fintype ι] [DecidableEq ι]
    {U : ι → Set X} (i₀ : ι) (hne : (U i₀).Nonempty)
    (hcone : ∀ S : Finset ι, CechSimplex U S → CechSimplex U (insert i₀ S)) :
    nerveEulerChar U = 1 := by
  classical
  rw [nerveEulerChar_eq_sum_simplices]
  have hsing : ({i₀} : Finset ι) ∈ nerveNonemptySimplices U :=
    mem_nerveNonemptySimplices_iff.mpr
      ⟨Finset.singleton_nonempty i₀, by simpa [CechSimplex] using hne⟩
  let rest := (nerveNonemptySimplices U).erase {i₀}
  rw [← Finset.add_sum_erase _ _ hsing]
  have hbase : (-1 : ℤ) ^ (({i₀} : Finset ι).card - 1) = 1 := by simp
  rw [hbase]
  let A := rest.filter fun S => i₀ ∉ S
  let B := rest.filter fun S => i₀ ∈ S
  have hsplit : ∑ S ∈ rest, (-1 : ℤ) ^ (S.card - 1) =
      (∑ S ∈ A, (-1 : ℤ) ^ (S.card - 1)) + ∑ S ∈ B, (-1 : ℤ) ^ (S.card - 1) := by
    rw [← Finset.sum_union (Finset.disjoint_filter.mpr fun _ _ h1 h2 => h1 h2)]
    congr 1
    ext S
    simp only [Finset.mem_union, Finset.mem_filter]
    tauto
  have hB_eq : ∑ S ∈ B, (-1 : ℤ) ^ (S.card - 1) = -∑ S ∈ A, (-1 : ℤ) ^ (S.card - 1) := by
    rw [← Finset.sum_neg_distrib]
    refine Finset.sum_bij (fun T _ => T.erase i₀) ?_ ?_ ?_ ?_
    · intro T hT
      obtain ⟨hT_rest, hi₀T⟩ := Finset.mem_filter.mp hT
      have hT_all := Finset.mem_of_mem_erase hT_rest
      have hT_ne := Finset.ne_of_mem_erase hT_rest
      have hne_er : (T.erase i₀).Nonempty := by_contra fun hempty => hT_ne (by
        rw [Finset.not_nonempty_iff_eq_empty] at hempty
        ext j
        simp only [Finset.mem_singleton]
        exact ⟨fun hj => by_contra fun hne' =>
            Finset.notMem_empty j (hempty ▸ Finset.mem_erase.mpr ⟨hne', hj⟩),
          fun h => h ▸ hi₀T⟩)
      have hsimp_er : CechSimplex U (T.erase i₀) := by
        obtain ⟨x, hx⟩ := (mem_nerveNonemptySimplices_iff.mp hT_all).2
        exact ⟨x, Set.mem_iInter₂.mpr fun j hj =>
          Set.mem_iInter₂.mp hx j (Finset.mem_of_mem_erase hj)⟩
      exact Finset.mem_filter.mpr ⟨Finset.mem_erase.mpr
        ⟨fun h => Finset.notMem_erase i₀ T (h ▸ Finset.mem_singleton_self i₀),
          mem_nerveNonemptySimplices_iff.mpr ⟨hne_er, hsimp_er⟩⟩, Finset.notMem_erase i₀ T⟩
    · intro T₁ h1 T₂ h2 hEq
      rw [← Finset.insert_erase (Finset.mem_filter.mp h1).2,
        ← Finset.insert_erase (Finset.mem_filter.mp h2).2, hEq]
    · intro S hS
      obtain ⟨hS_rest, hi₀S⟩ := Finset.mem_filter.mp hS
      obtain ⟨hS_ne, hS_simp⟩ := mem_nerveNonemptySimplices_iff.mp (Finset.mem_of_mem_erase hS_rest)
      refine ⟨insert i₀ S, Finset.mem_filter.mpr ⟨Finset.mem_erase.mpr ⟨?_,
        mem_nerveNonemptySimplices_iff.mpr ⟨Finset.insert_nonempty i₀ S, hcone S hS_simp⟩⟩,
        Finset.mem_insert_self i₀ S⟩, Finset.erase_insert hi₀S⟩
      obtain ⟨j, hj⟩ := hS_ne
      exact fun h => hi₀S ((Finset.mem_singleton.mp (h ▸ Finset.mem_insert_of_mem hj)) ▸ hj)
    · intro T hT
      obtain ⟨hT_rest, hi₀T⟩ := Finset.mem_filter.mp hT
      have hT_ne := Finset.ne_of_mem_erase hT_rest
      have hcard_ge2 : 2 ≤ T.card := by_contra fun hlt => by
        have hpos := Finset.card_pos.mpr ⟨i₀, hi₀T⟩
        obtain ⟨a, rfl⟩ := Finset.card_eq_one.mp (by omega : T.card = 1)
        exact hT_ne ((Finset.mem_singleton.mp hi₀T) ▸ rfl)
      have hexp : T.card - 1 = ((T.erase i₀).card - 1) + 1 := by
        rw [Finset.card_erase_of_mem hi₀T]
        omega
      rw [hexp, pow_succ]
      ring
  rw [hsplit, hB_eq, add_neg_cancel, add_zero]

/-- Strict winner decision cell of class `c : Fin C` for parameterized scores
`f : Θ → X → Fin C → ℝ`. -/
def strictWinnerSet {Θ X : Type*} {C : ℕ} (f : Θ → X → Fin C → ℝ) (θ : Θ) (c : Fin C) : Set X :=
  {x : X | ∀ j : Fin C, j ≠ c → f θ x j < f θ x c}

/-- Finite simplicial Čech decision nerve on `K` for cover `U : I → Set X`: simplex `σ : Finset I`
is realized in class `c` at parameter `θ` iff `K ∩ strictWinnerSet f θ c ∩ ⋂_{i ∈ σ} U i` is
nonempty. -/
def CechDecisionSimplex {Θ X I : Type*} {C : ℕ} (f : Θ → X → Fin C → ℝ) (θ : Θ) (K : Set X)
    (U : I → Set X) (c : Fin C) (σ : Finset I) : Prop :=
  (K ∩ strictWinnerSet f θ c ∩ ⋂ i ∈ σ, U i).Nonempty

/-- Strict winners are unique: a point cannot belong to two distinct strict winner cells. -/
theorem strictWinnerSet_unique {Θ X : Type*} {C : ℕ}
    {f : Θ → X → Fin C → ℝ} {θ : Θ} {c₁ c₂ : Fin C} {x : X}
    (h1 : x ∈ strictWinnerSet f θ c₁) (h2 : x ∈ strictWinnerSet f θ c₂) :
    c₁ = c₂ := by
  by_contra hne
  have hlt1 := h1 c₂ (Ne.symm hne)
  have hlt2 := h2 c₁ hne
  linarith

private theorem fin_univ_nonempty_of_two_le {C : ℕ} (hC : 2 ≤ C) :
    (Finset.univ : Finset (Fin C)).Nonempty :=
  Finset.univ_nonempty_iff.mpr (Fin.pos_iff_nonempty.mp (by omega))

private theorem fin_erase_nonempty_of_two_le {C : ℕ} (hC : 2 ≤ C) (c : Fin C) :
    (Finset.univ.erase c : Finset (Fin C)).Nonempty := by
  rw [← Finset.card_pos, Finset.card_erase_of_mem (Finset.mem_univ c),
    Finset.card_univ, Fintype.card_fin]
  omega

/-- Signed margin of class `c` against its strongest rival: `s c - max_{j ≠ c} s j`. -/
def classSignedMargin {C : ℕ} (s : Fin C → ℝ) (c : Fin C) (hC : 2 ≤ C) : ℝ :=
  s c - (Finset.univ.erase c).sup' (fin_erase_nonempty_of_two_le hC c) s

/-- Exact top-1 minus top-2 score margin `max_c (s c - max_{j ≠ c} s j)`: always nonnegative,
strictly positive iff a unique strict winner exists, and `0` iff there is a top-place tie. -/
def topTwoMargin {C : ℕ} (s : Fin C → ℝ) (hC : 2 ≤ C) : ℝ :=
  Finset.univ.sup' (fin_univ_nonempty_of_two_le hC) (fun c => classSignedMargin s c hC)

/-- Multi-class cross-entropy (log-sum-exp minus target logit) loss for score vector `s` and
target class `y`. -/
def ceLoss {C : ℕ} (s : Fin C → ℝ) (y : Fin C) : ℝ :=
  Real.log (∑ j : Fin C, Real.exp (s j)) - s y

/-- `topTwoMargin s hC` is always nonnegative. -/
theorem topTwoMargin_nonneg {C : ℕ} (hC : 2 ≤ C) (s : Fin C → ℝ) :
    0 ≤ topTwoMargin s hC := by
  obtain ⟨c_max, _, hc_max⟩ :=
    Finset.exists_max_image Finset.univ s (fin_univ_nonempty_of_two_le hC)
  have hsup_le :
      (Finset.univ.erase c_max).sup' (fin_erase_nonempty_of_two_le hC c_max) s ≤ s c_max :=
    Finset.sup'_le _ _ (fun j _ => hc_max j (Finset.mem_univ j))
  have hcm_nn : 0 ≤ classSignedMargin s c_max hC := by
    unfold classSignedMargin
    linarith
  exact le_trans hcm_nn
    (Finset.le_sup' (fun c => classSignedMargin s c hC) (Finset.mem_univ c_max))

/-- `classSignedMargin s c hC > 0` iff `c` strictly beats every rival `j ≠ c`. -/
theorem classSignedMargin_pos_iff {C : ℕ} (hC : 2 ≤ C) (s : Fin C → ℝ) (c : Fin C) :
    0 < classSignedMargin s c hC ↔ ∀ j : Fin C, j ≠ c → s j < s c := by
  unfold classSignedMargin
  rw [sub_pos, Finset.sup'_lt_iff]
  constructor
  · intro h j hj
    exact h j (Finset.mem_erase.mpr ⟨hj, Finset.mem_univ j⟩)
  · intro h j hj
    exact h j (Finset.mem_erase.mp hj).1

/-- Exact characterization of a top-place tie: `topTwoMargin s hC = 0` iff two distinct classes
both attain the global maximum score. -/
theorem topTwoMargin_eq_zero_iff_top_tie {C : ℕ} (hC : 2 ≤ C) (s : Fin C → ℝ) :
    topTwoMargin s hC = 0 ↔
      ∃ c₁ c₂ : Fin C, c₁ ≠ c₂ ∧ (∀ j : Fin C, s j ≤ s c₁) ∧ s c₁ = s c₂ := by
  constructor
  · intro hzero
    obtain ⟨c₁, _, hc₁_max⟩ :=
      Finset.exists_max_image Finset.univ s (fin_univ_nonempty_of_two_le hC)
    have hcm_le : classSignedMargin s c₁ hC ≤ 0 := by
      rw [← hzero]
      exact Finset.le_sup' (fun c => classSignedMargin s c hC) (Finset.mem_univ c₁)
    have hsup_le :
        (Finset.univ.erase c₁).sup' (fin_erase_nonempty_of_two_le hC c₁) s ≤ s c₁ :=
      Finset.sup'_le _ _ (fun j _ => hc₁_max j (Finset.mem_univ j))
    have hsup_eq :
        (Finset.univ.erase c₁).sup' (fin_erase_nonempty_of_two_le hC c₁) s = s c₁ := by
      unfold classSignedMargin at hcm_le
      linarith
    obtain ⟨c₂, hc₂_mem, hc₂_eq⟩ :=
      Finset.exists_mem_eq_sup' (fin_erase_nonempty_of_two_le hC c₁) s
    have hne : c₁ ≠ c₂ := (Finset.mem_erase.mp hc₂_mem).1.symm
    exact ⟨c₁, c₂, hne, fun j => hc₁_max j (Finset.mem_univ j), by linarith⟩
  · rintro ⟨c₁, c₂, hne, hmax, heq⟩
    apply le_antisymm _ (topTwoMargin_nonneg hC s)
    unfold topTwoMargin
    rw [Finset.sup'_le_iff]
    intro c _
    unfold classSignedMargin
    by_cases hc : c = c₁
    · subst hc
      have hge : s c₂ ≤ (Finset.univ.erase c).sup' (fin_erase_nonempty_of_two_le hC c) s :=
        Finset.le_sup' s (Finset.mem_erase.mpr ⟨hne.symm, Finset.mem_univ c₂⟩)
      linarith
    · have hge : s c₁ ≤ (Finset.univ.erase c).sup' (fin_erase_nonempty_of_two_le hC c) s :=
        Finset.le_sup' s (Finset.mem_erase.mpr ⟨Ne.symm hc, Finset.mem_univ c₁⟩)
      have hle := hmax c
      linarith

/-- If a class `c₀` satisfies `classSignedMargin s c₀ hC = 0`, then `c₀` is tied for first place
and hence `topTwoMargin s hC = 0`. -/
theorem topTwoMargin_eq_zero_of_classSignedMargin_eq_zero {C : ℕ} (hC : 2 ≤ C)
    (s : Fin C → ℝ) {c₀ : Fin C} (hzero : classSignedMargin s c₀ hC = 0) :
    topTwoMargin s hC = 0 := by
  rw [topTwoMargin_eq_zero_iff_top_tie hC s]
  have hsup_eq :
      (Finset.univ.erase c₀).sup' (fin_erase_nonempty_of_two_le hC c₀) s = s c₀ := by
    unfold classSignedMargin at hzero
    linarith
  obtain ⟨c₂, hc₂_mem, hc₂_eq⟩ :=
    Finset.exists_mem_eq_sup' (fin_erase_nonempty_of_two_le hC c₀) s
  have hne : c₀ ≠ c₂ := (Finset.mem_erase.mp hc₂_mem).1.symm
  refine ⟨c₀, c₂, hne, fun j => ?_, by linarith⟩
  by_cases hj : j = c₀
  · rw [hj]
  · have hle : s j ≤ (Finset.univ.erase c₀).sup' (fin_erase_nonempty_of_two_le hC c₀) s :=
      Finset.le_sup' s (Finset.mem_erase.mpr ⟨hj, Finset.mem_univ j⟩)
    linarith

/-- **Universal `≥ log 2` Cross-Entropy Barrier at Any Top-Place Tie:**
Whenever `topTwoMargin s hC = 0`, every target label `y : Fin C` incurs at least `Real.log 2`
cross-entropy loss. -/
theorem ceLoss_ge_log_two_of_topTwoMargin_eq_zero {C : ℕ} (hC : 2 ≤ C) (s : Fin C → ℝ)
    (hzero : topTwoMargin s hC = 0) (y : Fin C) :
    Real.log 2 ≤ ceLoss s y := by
  obtain ⟨c₁, c₂, hne, hmax, heq⟩ := (topTwoMargin_eq_zero_iff_top_tie hC s).mp hzero
  have hsum_ge : 2 * Real.exp (s y) ≤ ∑ j : Fin C, Real.exp (s j) := by
    have hpair : Real.exp (s c₁) + Real.exp (s c₂) ≤ ∑ j : Fin C, Real.exp (s j) := by
      have hsub : ({c₁, c₂} : Finset (Fin C)) ⊆ Finset.univ := Finset.subset_univ _
      have hle := Finset.sum_le_sum_of_subset_of_nonneg hsub
        (fun j _ _ => (Real.exp_pos (s j)).le)
      rwa [Finset.sum_pair hne] at hle
    have hexp_ge : Real.exp (s y) ≤ Real.exp (s c₁) := Real.exp_le_exp.mpr (hmax y)
    rw [← heq] at hpair
    linarith
  have hpos_lhs : 0 < 2 * Real.exp (s y) := mul_pos two_pos (Real.exp_pos (s y))
  have hlog_le := Real.log_le_log hpos_lhs hsum_ge
  rw [Real.log_mul (by norm_num) (Real.exp_pos (s y)).ne', Real.log_exp] at hlog_le
  unfold ceLoss
  linarith

private theorem continuousOn_finset_sup' {ι : Type*} [DecidableEq ι] {s : Finset ι}
    (hs : s.Nonempty) {g : ι → ℝ → ℝ} {S : Set ℝ}
    (hg : ∀ i ∈ s, ContinuousOn (g i) S) :
    ContinuousOn (fun t => s.sup' hs (fun i => g i t)) S := by
  induction s using Finset.induction_on with
  | empty => exact (Finset.not_nonempty_empty hs).elim
  | @insert a u ha ih =>
    by_cases hu : u.Nonempty
    · have heq : (fun t => (insert a u).sup' hs (fun i => g i t)) =
          (fun t => max (g a t) (u.sup' hu (fun i => g i t))) := by
        funext t
        exact Finset.sup'_insert hu (fun i => g i t)
      rw [heq]
      exact ContinuousOn.sup (hg a (Finset.mem_insert_self a u))
        (ih hu (fun i hi => hg i (Finset.mem_insert_of_mem hi)))
    · have hu_empty : u = ∅ := Finset.not_nonempty_iff_eq_empty.mp hu
      subst hu_empty
      have heq : (fun t => (insert a (∅ : Finset ι)).sup' hs (fun i => g i t)) = g a := by
        funext t
        exact Finset.sup'_singleton (b := a) (f := fun i => g i t)
      rw [heq]
      exact hg a (Finset.mem_insert_self a ∅)

/-- **Pointwise Label-Flip Zero-Margin & `≥ log 2` Cross-Entropy Barrier:**
Along any continuous trajectory `γ : [0, 1] → Θ`, if `x` flips strict winner from `c₀` at `t = 0`
to `c₁ ≠ c₀` at `t = 1`, there exists `t* ∈ [0, 1]` where `topTwoMargin (f (γ t*) x) = 0` and
`Real.log 2 ≤ ceLoss (f (γ t*) x) y` for every label `y`. -/
theorem continuous_path_label_flip_hits_zero_margin_and_ce_barrier {Θ X : Type*}
    {C : ℕ} (hC : 2 ≤ C) (f : Θ → X → Fin C → ℝ) (γ : ℝ → Θ) (x : X)
    (hcont : ∀ c : Fin C, ContinuousOn (fun t => f (γ t) x c) (Set.Icc 0 1))
    {c₀ c₁ : Fin C} (hne : c₀ ≠ c₁)
    (h0 : x ∈ strictWinnerSet f (γ 0) c₀) (h1 : x ∈ strictWinnerSet f (γ 1) c₁) :
    ∃ t ∈ Set.Icc (0 : ℝ) 1,
      topTwoMargin (f (γ t) x) hC = 0 ∧
      ∀ y : Fin C, Real.log 2 ≤ ceLoss (f (γ t) x) y := by
  let g : ℝ → ℝ := fun t => classSignedMargin (f (γ t) x) c₀ hC
  have hg_cont : ContinuousOn g (Set.Icc 0 1) := by
    unfold g classSignedMargin
    exact (hcont c₀).sub
      (continuousOn_finset_sup' (fin_erase_nonempty_of_two_le hC c₀) (fun j _ => hcont j))
  have hg0_pos : 0 < g 0 := (classSignedMargin_pos_iff hC (f (γ 0) x) c₀).mpr h0
  have hg1_neg : g 1 < 0 := by
    unfold g classSignedMargin
    have hlt : f (γ 1) x c₀ < f (γ 1) x c₁ := h1 c₀ hne
    have hle : f (γ 1) x c₁ ≤
        (Finset.univ.erase c₀).sup' (fin_erase_nonempty_of_two_le hC c₀) (f (γ 1) x) :=
      Finset.le_sup' (f (γ 1) x) (Finset.mem_erase.mpr ⟨hne.symm, Finset.mem_univ c₁⟩)
    linarith
  have hmem0 : (0 : ℝ) ∈ Set.Icc (g 1) (g 0) := ⟨hg1_neg.le, hg0_pos.le⟩
  obtain ⟨t, ht, hgt⟩ := intermediate_value_Icc' (by norm_num : (0 : ℝ) ≤ 1) hg_cont hmem0
  have htop0 : topTwoMargin (f (γ t) x) hC = 0 :=
    topTwoMargin_eq_zero_of_classSignedMargin_eq_zero hC (f (γ t) x) hgt
  exact ⟨t, ht, htop0, fun y => ceLoss_ge_log_two_of_topTwoMargin_eq_zero hC (f (γ t) x) htop0 y⟩

/-- **Mandatory Čech-Nerve Bifurcation Barrier:**
Along any continuous training trajectory `γ : [0, 1] → Θ` between nondegenerate endpoints on `K`,
if any finite Čech decision simplex `CechDecisionSimplex f (γ t) K U c σ` changes between `t = 0`
and `t = 1`, then there exists `(t*, x*) ∈ [0, 1] × K` with exact zero margin
`topTwoMargin (f (γ t*) x*) = 0` and `Real.log 2 ≤ ceLoss (f (γ t*) x*) y` for all `y`. -/
theorem mandatory_cech_nerve_bifurcation_barrier {Θ X I : Type*}
    {C : ℕ} (hC : 2 ≤ C) (f : Θ → X → Fin C → ℝ) (γ : ℝ → Θ) (K : Set X) (U : I → Set X)
    (hcont : ∀ x ∈ K, ∀ c : Fin C, ContinuousOn (fun t => f (γ t) x c) (Set.Icc 0 1))
    (h0_all : ∀ x ∈ K, ∃ c : Fin C, x ∈ strictWinnerSet f (γ 0) c)
    (h1_all : ∀ x ∈ K, ∃ c : Fin C, x ∈ strictWinnerSet f (γ 1) c)
    (hdiff : ∃ (c : Fin C) (σ : Finset I),
      ¬ (CechDecisionSimplex f (γ 0) K U c σ ↔ CechDecisionSimplex f (γ 1) K U c σ)) :
    ∃ t ∈ Set.Icc (0 : ℝ) 1, ∃ x ∈ K,
      topTwoMargin (f (γ t) x) hC = 0 ∧
      ∀ y : Fin C, Real.log 2 ≤ ceLoss (f (γ t) x) y := by
  obtain ⟨c, σ, hnotiff⟩ := hdiff
  have hcell_ne : K ∩ strictWinnerSet f (γ 0) c ≠ K ∩ strictWinnerSet f (γ 1) c := by
    intro heq
    apply hnotiff
    unfold CechDecisionSimplex
    rw [heq]
  have hex_flip : ∃ x ∈ K, ∃ c₀ c₁ : Fin C,
      c₀ ≠ c₁ ∧ x ∈ strictWinnerSet f (γ 0) c₀ ∧ x ∈ strictWinnerSet f (γ 1) c₁ := by
    by_contra hnone
    push Not at hnone
    apply hcell_ne
    ext x
    simp only [Set.mem_inter_iff]
    refine and_congr_right (fun hx => ?_)
    obtain ⟨c₀, hc₀⟩ := h0_all x hx
    obtain ⟨c₁, hc₁⟩ := h1_all x hx
    have heq01 : c₀ = c₁ := by
      by_contra hne
      exact hnone x hx c₀ c₁ hne hc₀ hc₁
    subst heq01
    constructor
    · intro h0; rwa [strictWinnerSet_unique h0 hc₀]
    · intro h1; rwa [strictWinnerSet_unique h1 hc₁]
  obtain ⟨x, hx, c₀, c₁, hne, h0, h1⟩ := hex_flip
  obtain ⟨t, ht, htop0, hce⟩ :=
    continuous_path_label_flip_hits_zero_margin_and_ce_barrier hC f γ x (hcont x hx) hne h0 h1
  exact ⟨t, ht, x, hx, htop0, hce⟩

private lemma smooth_bifurcation_nerve_jump :
    let f : ℝ → ℝ → Fin 2 → ℝ := fun t x c => if c = 0 then 0 else t - x
    let K : Set ℝ := Set.Icc (0 : ℝ) (1 / 2 : ℝ)
    let U : Fin 1 → Set ℝ := fun _ => Set.Icc (0 : ℝ) (1 / 2 : ℝ)
    (∀ x ∈ K, x ∈ strictWinnerSet f (-1) 0) ∧
    (∀ x ∈ K, x ∈ strictWinnerSet f 1 1) ∧
    ¬ (CechDecisionSimplex f (-1) K U 1 Finset.univ ↔ CechDecisionSimplex f 1 K U 1 Finset.univ) ∧
    nerveEulerChar (fun i : Fin 1 => K ∩ strictWinnerSet f (-1) 1 ∩ U i) = 0 ∧
    nerveEulerChar (fun i : Fin 1 => K ∩ strictWinnerSet f 1 1 ∩ U i) = 1 := by
  intro f K U
  have hm1 : ∀ x ∈ K, x ∈ strictWinnerSet f (-1) 0 := fun x hx j hj => by
    fin_cases j
    · exact (hj rfl).elim
    · simp only [f]; change -1 - x < 0; linarith [hx.1]
  have hp1 : ∀ x ∈ K, x ∈ strictWinnerSet f 1 1 := fun x hx j hj => by
    fin_cases j
    · simp only [f]; change 0 < 1 - x; linarith [hx.2]
    · exact (hj rfl).elim
  have hnot : ¬ CechDecisionSimplex f (-1) K U 1 Finset.univ := fun ⟨x, ⟨hxK, hx1⟩, _⟩ =>
    absurd (strictWinnerSet_unique hx1 (hm1 x hxK)) (by decide)
  have hyes : CechDecisionSimplex f 1 K U 1 Finset.univ :=
    ⟨0, ⟨⟨⟨le_rfl, by norm_num⟩, hp1 0 ⟨le_rfl, by norm_num⟩⟩, by simp [U]⟩⟩
  have hchi0 : nerveEulerChar (fun i : Fin 1 => K ∩ strictWinnerSet f (-1) 1 ∩ U i) = 0 := by
    rw [nerveEulerChar_eq_sum_simplices]
    refine Finset.sum_eq_zero fun S hS => ?_
    simp only [nerveNonemptySimplices, Finset.mem_filter] at hS
    obtain ⟨i₀, hi₀⟩ := hS.2.1
    obtain ⟨x, hx⟩ := hS.2.2
    have hxi := Set.mem_iInter₂.mp hx i₀ hi₀
    exact absurd (strictWinnerSet_unique hxi.1.2 (hm1 x hxi.1.1)) (by decide)
  have hchi1 : nerveEulerChar (fun i : Fin 1 => K ∩ strictWinnerSet f 1 1 ∩ U i) = 1 :=
    nerveEulerChar_cone_one (0 : Fin 1)
      ⟨0, ⟨⟨le_rfl, by norm_num⟩, hp1 0 ⟨le_rfl, by norm_num⟩⟩, by simp [U]⟩
      fun _ _ => ⟨0, Set.mem_iInter₂.mpr fun _ _ =>
        ⟨⟨⟨le_rfl, by norm_num⟩, hp1 0 ⟨le_rfl, by norm_num⟩⟩, by simp [U]⟩⟩
  exact ⟨hm1, hp1, fun h => hnot (h.mpr hyes), hchi0, hchi1⟩

/-- **Genuine Discontinuous Topological Bifurcation Under Smooth Cross-Entropy Loss (Mechanism B):**
Exhibits an everywhere-differentiable logit family `f` whose cross-entropy loss
`t ↦ ceLoss (f t x) y` is everywhere differentiable, yet whose Čech decision simplex flips, whose
nerve Euler characteristic jumps discontinuously `0 → 1`, and whose continuous homotopy hits an
exact zero-margin tie (`topTwoMargin = 0`) with `Real.log 2 ≤ ceLoss` for every target class. -/
theorem smooth_ceLoss_genuine_topological_bifurcation :
    ∃ (f : ℝ → ℝ → Fin 2 → ℝ) (K : Set ℝ) (U : Fin 1 → Set ℝ),
      (∀ x c, Differentiable ℝ (fun t => f t x c)) ∧
      (∀ x y, Differentiable ℝ (fun t => ceLoss (f t x) y)) ∧
      (∀ x ∈ K, ∃ c, x ∈ strictWinnerSet f (-1) c) ∧
      (∀ x ∈ K, ∃ c, x ∈ strictWinnerSet f 1 c) ∧
      ¬ (CechDecisionSimplex f (-1) K U 1 Finset.univ ↔ CechDecisionSimplex f 1 K U 1 Finset.univ) ∧
      nerveEulerChar (fun i : Fin 1 => K ∩ strictWinnerSet f (-1) 1 ∩ U i) = 0 ∧
      nerveEulerChar (fun i : Fin 1 => K ∩ strictWinnerSet f 1 1 ∩ U i) = 1 ∧
      nerveEulerChar (fun i : Fin 1 => K ∩ strictWinnerSet f (-1) 1 ∩ U i) ≠
        nerveEulerChar (fun i : Fin 1 => K ∩ strictWinnerSet f 1 1 ∩ U i) ∧
      (∃ s ∈ Set.Icc (0 : ℝ) 1, ∃ x ∈ K,
        topTwoMargin (f (2 * s - 1) x) (by norm_num) = 0 ∧
        ∀ y : Fin 2, Real.log 2 ≤ ceLoss (f (2 * s - 1) x) y) := by
  let f : ℝ → ℝ → Fin 2 → ℝ := fun t x c => if c = 0 then 0 else t - x
  let K : Set ℝ := Set.Icc (0 : ℝ) (1 / 2 : ℝ)
  let U : Fin 1 → Set ℝ := fun _ => Set.Icc (0 : ℝ) (1 / 2 : ℝ)
  have hf_diff : ∀ x c, Differentiable ℝ (fun t => f t x c) := fun x c => by
    fin_cases c <;> simp [f, differentiable_const]
  have hce_diff : ∀ x y, Differentiable ℝ (fun t => ceLoss (f t x) y) := fun x y => by
    have hsum_eq : (fun t => ∑ j : Fin 2, Real.exp (f t x j)) =
        fun t => Real.exp 0 + Real.exp (t - x) :=
      funext fun t => by rw [Fin.sum_univ_two]; simp [f]
    have hsum_diff : Differentiable ℝ (fun t => ∑ j : Fin 2, Real.exp (f t x j)) :=
      hsum_eq ▸ (differentiable_const _).add ((differentiable_id.sub (differentiable_const x)).exp)
    exact (hsum_diff.log fun t =>
      (by rw [Fin.sum_univ_two]; positivity : 0 < ∑ j : Fin 2, Real.exp (f t x j)).ne').sub
      (hf_diff x y)
  obtain ⟨hm1, hp1, hdiff, hchi0, hchi1⟩ := smooth_bifurcation_nerve_jump
  have h0_all : ∀ x ∈ K, ∃ c, x ∈ strictWinnerSet f (-1) c := fun x hx => ⟨0, hm1 x hx⟩
  have h1_all : ∀ x ∈ K, ∃ c, x ∈ strictWinnerSet f 1 c := fun x hx => ⟨1, hp1 x hx⟩
  have hbar := mandatory_cech_nerve_bifurcation_barrier (by norm_num) f (fun s => 2 * s - 1) K U
    (fun x _ c => ((hf_diff x c).continuous.comp
      ((continuous_const.mul continuous_id).sub continuous_const)).continuousOn)
    (by rw [show (2 : ℝ) * 0 - 1 = -1 by norm_num]; exact h0_all)
    (by rw [show (2 : ℝ) * 1 - 1 = 1 by norm_num]; exact h1_all)
    ⟨1, Finset.univ, by
      rw [show (2 : ℝ) * 0 - 1 = -1 by norm_num, show (2 : ℝ) * 1 - 1 = 1 by norm_num]
      exact hdiff⟩
  exact ⟨f, K, U, hf_diff, hce_diff, h0_all, h1_all, hdiff, hchi0, hchi1,
    by rw [hchi0, hchi1]; norm_num, hbar⟩

/-- **Concrete Non-Vacuity Witness:**
Instantiates `C = 1, α = 1 / 2, δ = 1 / 2, T = 4`, verifying `emergenceScaleThreshold = 64`,
the two-sided sandwich `failureWallScale ≤ exactEmergenceScale ≤ 64`, exact reliability `≥ 1 / 2`
at `N = 64`, and strict failure `< 1 / 2` at `N = 16`. -/
theorem emergence_threshold_nonvacuous_witness :
    emergenceScaleThreshold 1 (1 / 2) (1 / 2) 4 = 64 ∧
    failureWallScale 1 (1 / 2) (1 / 2) 4 ≤ exactEmergenceScale 1 (1 / 2) (1 / 2) 4 ∧
    exactEmergenceScale 1 (1 / 2) (1 / 2) 4 ≤ 64 ∧
    (1 : ℝ) / 2 ≤ trajSuccess (powerLawErr 1 (1 / 2) 64) 4 ∧
    trajSuccess (powerLawErr 1 (1 / 2) 16) 4 < (1 : ℝ) / 2 := by
  have hthresh : emergenceScaleThreshold 1 (1 / 2) (1 / 2) 4 = 64 := by
    unfold emergenceScaleThreshold
    rw [show (1 : ℝ) * ((4 : ℕ) : ℝ) / (1 / 2 : ℝ) = 8 by norm_num,
      show (1 : ℝ) / (1 / 2 : ℝ) = (2 : ℕ) by norm_num, Real.rpow_natCast]
    norm_num
  have hsand := emergence_threshold_sandwich (C := 1) (α := 1 / 2) (δ := 1 / 2) (T := 4)
    one_pos (by norm_num) (by norm_num) (by norm_num) (by omega)
  have hsucc : (1 : ℝ) / 2 ≤ trajSuccess (powerLawErr 1 (1 / 2) 64) 4 := by
    have h := (emergence_scale_threshold_sufficient (C := 1) (α := 1 / 2) (δ := 1 / 2)
      (N := 64) (T := 4) one_pos (by norm_num) (by norm_num) (by norm_num) (by omega)
      (by rw [hthresh])).2.2.2.2
    linarith
  have hfail : trajSuccess (powerLawErr 1 (1 / 2) 16) 4 < (1 : ℝ) / 2 := by
    have herr16 : powerLawErr 1 (1 / 2) 16 = (1 : ℝ) / 4 := by
      unfold powerLawErr
      rw [Real.rpow_neg (by norm_num : (0 : ℝ) ≤ 16), one_mul,
        show (16 : ℝ) = (4 : ℝ) ^ (2 : ℕ) by norm_num, ← Real.rpow_natCast,
        ← Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 4)]
      norm_num
    rw [herr16]
    unfold trajSuccess
    norm_num
  exact ⟨hthresh, hsand.1, hthresh ▸ hsand.2, hsucc, hfail⟩

end SmoothCrossEntropyTopologicalBifurcation

end

end StandaloneProofs.OptimizationAndLearningTheory.SmoothCrossEntropyLossAndTopologicalEmergence
