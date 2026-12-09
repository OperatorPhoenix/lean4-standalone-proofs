import Mathlib

/-!
# Blackwell Comparison of Finite Experiments, Dynamic Channels & Garbling Recovery

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
of finite Blackwell experiment comparison, Le Cam randomization criteria under total-variation
deficiency budgets, two-stage dynamic/causal/controlled/feedback/selective-reveal experiment
comparison, and binary-decision reversibility of finite garblings:

1. **Section 1 — Shared Channel, Total-Variation & Hahn–Banach Primitives:**
   - Finite probability distributions `IsProbDist`, stochastic channels `IsStochasticChannel`,
     channel composition `channelComp`, deterministic garblings `detGarbling`, posterior
     `g`-vulnerability `postGVuln`, Blackwell data-processing inequality
     `blackwell_data_processing`, exact equality criterion
     `postGVuln_garbling_eq_iff_common_action`, TV contraction `tvDist_channelComp_le`,
     linear-feasibility separation `feasible_iff_all_payoffs`, pushforward law `viewLaw`,
     marginal/conditional disintegration, and finite vector avoidance `exists_vec_not_ortho_all`.
2. **Section 2 — Static Finite Blackwell Comparison & Randomization Budgets:**
   - `finite_blackwell_iff_gain`: exact equivalence between stochastic garbling `K * G = L`
     and dominance of posterior `g`-vulnerability across all payoff tables on the target alphabet.
   - `deterministic_fiber_risk_budget`: exact fiberwise criterion for deterministic observations
     meeting per-state error budgets.
   - `finite_randomization_iff_gain_budget`: Le Cam finite randomization criterion with
     state-dependent total-variation budgets, showing payoff oscillation is the exact support
     function of the zero-mass TV error allowance.
3. **Section 3 — Two-Stage Causal Channel Comparison:**
   - `adapted_extremal_plan`: deterministic adapted two-stage plans attain every linear payoff
     over randomized prefix-consistent decoders.
   - `causal_randomization_iff_plan`: necessary and sufficient payoff criterion for a single
     prefix-consistent causal decoder meeting state-dependent joint TV budgets.
   - `late_binary_reveal_iff`: revealing a binary state one stage late incurs exact worst-case
     deficiency `1/2`.
4. **Section 4 — Feedback vs. Fixed-Action Two-Stage Experiments:**
   - `feedback_envelope`: deterministic feedback policies attain the rowwise supremum TV discrepancy.
   - `open_loop_feedback_price`: fixed-action discrepancy controls feedback discrepancy up to
     `min(|A|, |U|)`.
   - `binary_shared_simulator_iff`, `randomized_feedback_iff`, and
     `matched_trigger_exact_deficiencies`: exact separation `1/(2m)` (fixed actions) vs. `1/2`
     (feedback) for a uniform triggered-reveal experiment.
5. **Section 5 — Controlled Experiment Comparison & Backward-Induction Duality:**
   - `shared_plan_iff_payoffs`, `controlled_iff_payoffs`, `backward_induction`, and
     `controlled_iff_backward_value`: a shared privately randomized controller meets every state
     and tester's TV budget iff every joint payoff is bounded by the backward-induction value
     plus the oscillation-weighted TV allowance.
6. **Section 6 — Selective-Reveal Shared vs. Per-Tester Simulator Radii:**
   - `shared_fixed_radius` (`(1 - t)/(2m)`), `shared_feedback_radius` (`(1 - t)/2`), and
     `separate_fixed_radius` (`max(0, 1/m - t)/2`): sharp separation between a single shared
     simulator and a tester-dependent simulator on selectively revealing sources.
7. **Section 7 — Binary-Decision Garbling Recovery & Quantitative Bayes-Reverse Bound:**
   - `recover_from_coordinate_bets`, `coordinate_bets_iff_reverse`, and
     `all_binary_decisions_iff_reverse`: preserving binary decision problems at a strictly
     positive prior characterizes existence of a stochastic reverse kernel `R` with `(K * G) * R = K`.
   - `bayesReverse_tv_le_coordinate_regrets` & `binary_regret_constant_sharp`: quantitative bound
     relating prior-weighted Bayes-reverse TV reconstruction error to coordinate-bet regret sums,
     with sharp constant `1/2`.
8. **Section 8 — Experiment-Dependent Separating Score & Fixed-Menu Obstruction:**
   - `exists_one_score_for_all_garblings`: a single secret-score function `s : X → ℝ` suffices
     to test reversibility of every finite garbling simultaneously (via coarse-output thresholds).
   - `reverse_iff_common_posteriors`: exact column-proportionality / common-posterior criterion.
   - `no_fixed_finite_binary_menu`: no preset finite menu of binary decisions can detect every
     irreversible merge of a full-support binary-state experiment.

## Prior Art & Attribution
- **Provenance Badge:** `Mechanization of Classical Theorem` + `Dynamic Extension & Exact Sharpness`.
- **Verified Literature Citations:**
  - **David Blackwell**, "Comparison of Experiments," *Proceedings of the Second Berkeley
    Symposium on Mathematical Statistics and Probability*, pp. 93–102, 1951; and "Equivalent
    Comparisons of Experiments," *Annals of Mathematical Statistics* 24(2):265–272, 1953
    (equivalence of garbling and Bayes-risk / payoff dominance).
  - **Lucien Le Cam**, "Sufficiency and Approximate Sufficiency," *Annals of Mathematical
    Statistics* 35(4):1419–1455, 1964 (deficiency distance and approximate randomization).
  - **Eitan Greenshtein**, "Comparison of Sequential Experiments," *Annals of Statistics*
    24(1):436–448, 1996; and **Henrique de Oliveira**, "Blackwell's Informativeness Theorem
    Using Diagrams," *Games and Economic Behavior* 109:126–131, 2018 (dynamic/sequential
    Blackwell comparison).
  - **Annabelle McIver, Carroll Morgan, Geoffrey Smith, Barbara Espinoza & Larissa Meinicke**,
    "Abstract Channels and Their Robust Information-Leakage Ordering," *POST 2014* / **Mário S.
    Alvim, Konstantinos Chatzikokolakis, Annabelle McIver, Carroll Morgan, Catuscia Palamidessi
    & Geoffrey Smith**, *The Science of Quantitative Information Flow* (Springer, 2020)
    (posterior `g`-vulnerability and Blackwell–QIF data-processing order).
- **Exact Contribution Beyond Literature:**
  - Provides a unified, `0 sorry` Lean 4 mechanization covering static Blackwell equivalence,
    state-dependent TV randomization budgets (`finite_randomization_iff_gain_budget`), two-stage
    causal and controlled backward-induction criteria (`causal_randomization_iff_plan`,
    `controlled_iff_backward_value`), exact open-loop vs. feedback and shared vs. per-tester
    selective-reveal radii, quantitative Bayes-reverse TV regret bounds, universal single-score
    reversibility testing (`exists_one_score_for_all_garblings`), and the fixed finite binary
    menu obstruction (`no_fixed_finite_binary_menu`).

## Scope & Non-Claims
- All state spaces, signal alphabets, action sets, and test suites are finite (`[Fintype ...]`);
  infinite-dimensional / measure-theoretic Blackwell–Sherman–Stein theorems on general Polish
  spaces are not formalized here.
- Dynamic comparisons (`CausalChannelComparison`, `FeedbackExperimentComparison`,
  `ControlledExperimentComparison`, `SelectiveRevealComparison`) treat finite two-stage
  interaction structures; arbitrary multi-round horizon extensions are not included in this file.
- `all_binary_decisions_iff_reverse` and `exists_one_score_for_all_garblings` assume a strictly
  positive prior weight `∀ x, 0 < μ x` so all states contribute to the decision problem.
-/

set_option autoImplicit false

namespace StandaloneProofs.OptimizationAndLearningTheory.BlackwellExperimentComparisonAndGarblingRecovery

open scoped BigOperators Pointwise
open Finset

/-! ## Section 1: Shared Channel, Total-Variation & Separation Primitives -/

section SharedPrimitives

/-- A finite discrete probability distribution on `α`. -/
def IsProbDist {α : Type*} [Fintype α] (p : α → ℝ) : Prop :=
  (∀ a : α, 0 ≤ p a) ∧ (∑ a : α, p a) = 1

/-- A finite row-stochastic channel `K : X → Y → ℝ` (`∀ x, IsProbDist (K x)`). -/
def IsStochasticChannel {X Y : Type*} [Fintype Y] (K : X → Y → ℝ) : Prop :=
  ∀ x : X, IsProbDist (K x)

/-- Total variation distance `TV(p, q) = (1 / 2) ∑_a |p a - q a|` on a finite space `α`. -/
noncomputable def tvDist {α : Type*} [Fintype α] (p q : α → ℝ) : ℝ :=
  (1 / 2 : ℝ) * ∑ a : α, |p a - q a|

theorem tvDist_nonneg {α : Type*} [Fintype α] (p q : α → ℝ) : 0 ≤ tvDist p q :=
  mul_nonneg (by norm_num) (Finset.sum_nonneg fun _ _ => abs_nonneg _)

theorem tvDist_symm {α : Type*} [Fintype α] (p q : α → ℝ) : tvDist p q = tvDist q p :=
  congrArg ((1 / 2 : ℝ) * ·) (Finset.sum_congr rfl fun a _ => abs_sub_comm (p a) (q a))

theorem tvDist_triangle {α : Type*} [Fintype α] (p q r : α → ℝ) :
    tvDist p r ≤ tvDist p q + tvDist q r := by
  unfold tvDist
  have hsum : ∑ a : α, |p a - r a| ≤ (∑ a : α, |p a - q a|) + (∑ a : α, |q a - r a|) := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_le_sum fun a _ => abs_sub_le (p a) (q a) (r a)
  linarith

theorem tvDist_le_one {α : Type*} [Fintype α] {p q : α → ℝ}
    (hp : IsProbDist p) (hq : IsProbDist q) : tvDist p q ≤ 1 := by
  unfold tvDist
  have hsum : ∑ a : α, |p a - q a| ≤ (∑ a : α, p a) + (∑ a : α, q a) := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_le_sum fun a _ => abs_le.mpr ⟨by linarith [hp.1 a, hq.1 a], by linarith [hp.1 a, hq.1 a]⟩
  rw [hp.2, hq.2] at hsum; linarith

theorem tvDist_eq_sum_posPart {α : Type*} [Fintype α] (p q : α → ℝ)
    (heq : ∑ j : α, p j = ∑ j : α, q j) :
    tvDist p q = ∑ j : α, max (p j - q j) 0 := by
  have hdiff_zero : ∑ j : α, (p j - q j) = 0 := by
    rw [Finset.sum_sub_distrib, heq, sub_self]
  have hpos_id : ∀ x : ℝ, x + |x| = 2 * max x 0 := by
    intro x
    rcases le_total 0 x with hx | hx
    · rw [abs_of_nonneg hx, max_eq_left hx]; ring
    · rw [abs_of_nonpos hx, max_eq_right hx]; ring
  have h1 : 2 * ∑ j : α, max (p j - q j) 0 = ∑ j : α, |p j - q j| := by
    rw [Finset.mul_sum]
    have hs : ∑ j : α, 2 * max (p j - q j) 0 = ∑ j : α, ((p j - q j) + |p j - q j|) :=
      Finset.sum_congr rfl fun j _ => (hpos_id (p j - q j)).symm
    rw [hs, Finset.sum_add_distrib, hdiff_zero, zero_add]
  unfold tvDist; linarith

/-- Matrix composition `(K * G)(x, z) = ∑_y K(x, y) G(y, z)` of two finite channels. -/
def channelComp {X Y Z : Type*} [Fintype Y] (K : X → Y → ℝ) (G : Y → Z → ℝ) (x : X) (z : Z) : ℝ :=
  ∑ y : Y, K x y * G y z

/-- Deterministic post-processing `π : Y → Z` represented as a `0/1`-valued row-stochastic matrix. -/
def detGarbling {Y Z : Type*} [DecidableEq Z] (π : Y → Z) (y : Y) (z : Z) : ℝ :=
  if π y = z then 1 else 0

/-- Posterior `g`-vulnerability `V_g(μ, K) = ∑_y max_w ∑_x μ(x) K(x, y) g(w, x)`. -/
noncomputable def postGVuln {X Y W : Type*} [Fintype X] [Fintype Y] [Fintype W] [Nonempty W]
    (μ : X → ℝ) (K : X → Y → ℝ) (g : W → X → ℝ) : ℝ :=
  ∑ y : Y,
    (Finset.univ : Finset W).sup' Finset.univ_nonempty (fun w => ∑ x : X, μ x * K x y * g w x)

theorem channelComp_isStochasticChannel {X Y Z : Type*} [Fintype Y] [Fintype Z]
    {K : X → Y → ℝ} {G : Y → Z → ℝ}
    (hK : IsStochasticChannel K) (hG : IsStochasticChannel G) :
    IsStochasticChannel (channelComp K G) := by
  intro x
  constructor
  · intro z
    exact Finset.sum_nonneg fun y _ => mul_nonneg ((hK x).1 y) ((hG y).1 z)
  · unfold channelComp
    rw [Finset.sum_comm]
    have hinner : ∀ y : Y, ∑ z : Z, K x y * G y z = K x y := fun y => by
      rw [← Finset.mul_sum, (hG y).2, mul_one]
    rw [Finset.sum_congr rfl (fun y _ => hinner y), (hK x).2]

theorem detGarbling_isStochasticChannel {Y Z : Type*} [Fintype Z] [DecidableEq Z] (π : Y → Z) :
    IsStochasticChannel (detGarbling π) := by
  intro y
  constructor
  · intro z
    unfold detGarbling
    split_ifs <;> norm_num
  · unfold detGarbling
    simp

/-- **Stochastic Blackwell Data-Processing Inequality:**
Post-processing any channel `K` by a row-stochastic garbling `G` never increases posterior
`g`-vulnerability (`V_g(μ, K * G) ≤ V_g(μ, K)`). -/
theorem blackwell_data_processing {X Y Z W : Type*}
    [Fintype X] [Fintype Y] [Fintype Z] [Fintype W] [Nonempty W]
    (μ : X → ℝ) (K : X → Y → ℝ) {G : Y → Z → ℝ} (hG : IsStochasticChannel G) (g : W → X → ℝ) :
    postGVuln μ (channelComp K G) g ≤ postGVuln μ K g := by
  unfold postGVuln channelComp
  have hterm : ∀ z : Z,
      (Finset.univ : Finset W).sup' Finset.univ_nonempty
        (fun w => ∑ x : X, μ x * (∑ y : Y, K x y * G y z) * g w x) ≤
      ∑ y : Y, G y z *
        (Finset.univ : Finset W).sup' Finset.univ_nonempty
          (fun w => ∑ x : X, μ x * K x y * g w x) := by
    intro z
    rw [Finset.sup'_le_iff]
    intro w _
    have hrew : ∑ x : X, μ x * (∑ y : Y, K x y * G y z) * g w x =
        ∑ y : Y, G y z * ∑ x : X, μ x * K x y * g w x := by
      have h1 : ∀ x : X, μ x * (∑ y : Y, K x y * G y z) * g w x =
          ∑ y : Y, G y z * (μ x * K x y * g w x) := fun x => by
        rw [Finset.mul_sum, Finset.sum_mul]
        refine Finset.sum_congr rfl fun y _ => by ring
      rw [Finset.sum_congr rfl (fun x _ => h1 x), Finset.sum_comm]
      refine Finset.sum_congr rfl fun y _ => (Finset.mul_sum _ _ _).symm
    rw [hrew]
    refine Finset.sum_le_sum fun y _ => ?_
    exact mul_le_mul_of_nonneg_left
      (Finset.le_sup' (fun w' => ∑ x : X, μ x * K x y * g w' x) (Finset.mem_univ w))
      ((hG y).1 z)
  calc ∑ z : Z, (Finset.univ : Finset W).sup' Finset.univ_nonempty
        (fun w => ∑ x : X, μ x * (∑ y : Y, K x y * G y z) * g w x)
      ≤ ∑ z : Z, ∑ y : Y, G y z *
          (Finset.univ : Finset W).sup' Finset.univ_nonempty
            (fun w => ∑ x : X, μ x * K x y * g w x) := Finset.sum_le_sum fun z _ => hterm z
    _ = ∑ y : Y, (∑ z : Z, G y z) *
          (Finset.univ : Finset W).sup' Finset.univ_nonempty
            (fun w => ∑ x : X, μ x * K x y * g w x) := by
        rw [Finset.sum_comm]
        refine Finset.sum_congr rfl fun y _ => (Finset.sum_mul _ _ _).symm
    _ = ∑ y : Y, (Finset.univ : Finset W).sup' Finset.univ_nonempty
          (fun w => ∑ x : X, μ x * K x y * g w x) := by
        refine Finset.sum_congr rfl fun y _ => by rw [(hG y).2, one_mul]

/-- **Stochastic Channel Contraction of Total Variation Distance:**
`TV((K₁ * G)(x), (K₂ * G)(x)) ≤ TV(K₁(x), K₂(x))`. -/
theorem tvDist_channelComp_le {X Y Z : Type*} [Fintype Y] [Fintype Z]
    (K₁ K₂ : X → Y → ℝ) {G : Y → Z → ℝ} (hG : IsStochasticChannel G) (x : X) :
    tvDist (channelComp K₁ G x) (channelComp K₂ G x) ≤ tvDist (K₁ x) (K₂ x) := by
  unfold tvDist channelComp
  have hsum : ∑ z : Z, |(∑ y : Y, K₁ x y * G y z) - (∑ y : Y, K₂ x y * G y z)| ≤
      ∑ y : Y, |K₁ x y - K₂ x y| := by
    calc ∑ z : Z, |(∑ y : Y, K₁ x y * G y z) - (∑ y : Y, K₂ x y * G y z)|
        = ∑ z : Z, |∑ y : Y, (K₁ x y - K₂ x y) * G y z| := by
          refine Finset.sum_congr rfl fun z _ => ?_
          rw [← Finset.sum_sub_distrib]
          congr 1
          refine Finset.sum_congr rfl fun y _ => by ring
      _ ≤ ∑ z : Z, ∑ y : Y, |(K₁ x y - K₂ x y) * G y z| :=
          Finset.sum_le_sum fun z _ => Finset.abs_sum_le_sum_abs _ _
      _ = ∑ z : Z, ∑ y : Y, |K₁ x y - K₂ x y| * G y z := by
          refine Finset.sum_congr rfl fun z _ => Finset.sum_congr rfl fun y _ => ?_
          rw [abs_mul, abs_of_nonneg ((hG y).1 z)]
      _ = ∑ y : Y, |K₁ x y - K₂ x y| * ∑ z : Z, G y z := by
          rw [Finset.sum_comm]
          refine Finset.sum_congr rfl fun y _ => (Finset.mul_sum _ _ _).symm
      _ = ∑ y : Y, |K₁ x y - K₂ x y| := by
          refine Finset.sum_congr rfl fun y _ => by rw [(hG y).2, mul_one]
  linarith

/-- **Exact Equality Criterion for Garbling:**
`V_g(μ, K * G) = V_g(μ, K)` iff every garbled output `z` admits a single action `w*`
simultaneously maximizing posterior expected gain across all `y` with `G y z > 0`. -/
theorem postGVuln_garbling_eq_iff_common_action
    {X Y Z W : Type*} [Fintype X] [Fintype Y] [Fintype Z] [Fintype W] [Nonempty W]
    (μ : X → ℝ) (K : X → Y → ℝ) {G : Y → Z → ℝ} (hG : IsStochasticChannel G) (g : W → X → ℝ) :
    postGVuln μ (channelComp K G) g = postGVuln μ K g ↔
      ∀ z : Z, ∃ wStar : W, ∀ y : Y, 0 < G y z → ∀ w : W,
        ∑ x : X, μ x * K x y * g w x ≤ ∑ x : X, μ x * K x y * g wStar x := by
  let S : W → Y → ℝ := fun w y => ∑ x : X, μ x * K x y * g w x
  let M : Y → ℝ := fun y => (Finset.univ : Finset W).sup' Finset.univ_nonempty (fun w => S w y)
  have hscore_rew : ∀ (z : Z) (w : W),
      (∑ x : X, μ x * channelComp K G x z * g w x) = ∑ y : Y, G y z * S w y := fun z w => by
    unfold channelComp
    have h1 : ∀ x : X, μ x * (∑ y : Y, K x y * G y z) * g w x =
        ∑ y : Y, G y z * (μ x * K x y * g w x) := fun x => by
      rw [Finset.mul_sum, Finset.sum_mul]
      exact Finset.sum_congr rfl fun y _ => by ring
    rw [Finset.sum_congr rfl (fun x _ => h1 x), Finset.sum_comm]
    exact Finset.sum_congr rfl fun y _ => (Finset.mul_sum _ _ _).symm
  have hpost_rhs : postGVuln μ K g = ∑ z : Z, ∑ y : Y, G y z * M y := by
    unfold postGVuln
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun y _ => ?_
    rw [← Finset.sum_mul, (hG y).2, one_mul]
  have hz_le : ∀ z : Z,
      (Finset.univ : Finset W).sup' Finset.univ_nonempty (fun w => ∑ y : Y, G y z * S w y) ≤
        ∑ y : Y, G y z * M y := fun z =>
    (Finset.sup'_le_iff _ _).mpr fun w _ => Finset.sum_le_sum fun y _ =>
      mul_le_mul_of_nonneg_left (Finset.le_sup' (fun w' => S w' y) (Finset.mem_univ w)) ((hG y).1 z)
  have hpost_lhs : postGVuln μ (channelComp K G) g =
      ∑ z : Z, (Finset.univ : Finset W).sup' Finset.univ_nonempty
        (fun w => ∑ y : Y, G y z * S w y) := by
    unfold postGVuln
    refine Finset.sum_congr rfl fun z _ => ?_
    congr 1; funext w; exact hscore_rew z w
  constructor
  · intro hEq z
    rw [hpost_lhs, hpost_rhs] at hEq
    have hsum0 : ∑ z' : Z, (∑ y : Y, G y z' * M y -
        (Finset.univ : Finset W).sup' Finset.univ_nonempty (fun w => ∑ y : Y, G y z' * S w y)) = 0 := by
      rw [Finset.sum_sub_distrib, hEq, sub_self]
    have hall_z := (Finset.sum_eq_zero_iff_of_nonneg fun z' _ => sub_nonneg.mpr (hz_le z')).mp hsum0
    have hz_eq : (Finset.univ : Finset W).sup' Finset.univ_nonempty
        (fun w => ∑ y : Y, G y z * S w y) = ∑ y : Y, G y z * M y :=
      (sub_eq_zero.mp (hall_z z (Finset.mem_univ z))).symm
    obtain ⟨wStar, _, hwStar⟩ := Finset.exists_mem_eq_sup' Finset.univ_nonempty
      (fun w : W => ∑ y : Y, G y z * S w y)
    refine ⟨wStar, fun y hy_pos w => ?_⟩
    have hterm_le : ∀ y' : Y, G y' z * S wStar y' ≤ G y' z * M y' := fun y' =>
      mul_le_mul_of_nonneg_left (Finset.le_sup' (fun w' => S w' y') (Finset.mem_univ wStar))
        ((hG y').1 z)
    have hy_sum0 : ∑ y' : Y, (G y' z * M y' - G y' z * S wStar y') = 0 := by
      rw [Finset.sum_sub_distrib, ← hz_eq, hwStar, sub_self]
    have hall_y := (Finset.sum_eq_zero_iff_of_nonneg fun y' _ => sub_nonneg.mpr (hterm_le y')).mp hy_sum0
    have hy_eq : G y z * S wStar y = G y z * M y :=
      (sub_eq_zero.mp (hall_y y (Finset.mem_univ y))).symm
    have hMy : S wStar y = M y := mul_left_cancel₀ hy_pos.ne' hy_eq
    change S w y ≤ S wStar y
    rw [hMy]
    exact Finset.le_sup' (fun w' => S w' y) (Finset.mem_univ w)
  · intro hcommon
    rw [hpost_lhs, hpost_rhs]
    refine Finset.sum_congr rfl fun z _ => ?_
    refine le_antisymm (hz_le z) ?_
    obtain ⟨wStar, hwStar⟩ := hcommon z
    have hterm_eq : ∀ y : Y, G y z * M y = G y z * S wStar y := fun y => by
      rcases eq_or_lt_of_le ((hG y).1 z) with h0 | hpos
      · rw [← h0, zero_mul, zero_mul]
      · congr 1
        refine le_antisymm ?_ (Finset.le_sup' (fun w' => S w' y) (Finset.mem_univ wStar))
        exact (Finset.sup'_le_iff _ _).mpr fun w _ => hwStar y hpos w
    rw [Finset.sum_congr rfl (fun y _ => hterm_eq y)]
    exact Finset.le_sup' (fun w : W => ∑ y : Y, G y z * S w y) (Finset.mem_univ wStar)

/-- The event of positive excess mass attains total variation exactly. -/
theorem tv_attaining_event {Y : Type*} [Fintype Y] (p q : Y → ℝ)
    (hp : IsProbDist p) (hq : IsProbDist q) :
    ∃ T : Finset Y, tvDist p q = (∑ y ∈ T, p y) - ∑ y ∈ T, q y := by
  classical
  let d := fun y => p y - q y
  let T := Finset.univ.filter fun y => 0 ≤ d y
  have ident (y : Y) : |p y - q y| = 2 * (if 0 ≤ d y then d y else 0) - d y := by
    change |d y| = _
    split_ifs with h
    · rw [abs_of_nonneg h]; ring
    · rw [abs_of_neg (lt_of_not_ge h)]; ring
  have zero : ∑ y, d y = 0 := by simp [d, Finset.sum_sub_distrib, hp.2, hq.2]
  have pos : (∑ y, if 0 ≤ d y then d y else 0) = ∑ y ∈ T, d y := by
    simp [T, Finset.sum_filter]
  refine ⟨T, ?_⟩
  simp only [tvDist, ident, Finset.sum_sub_distrib, ← Finset.mul_sum, zero, sub_zero, pos]
  simp [d, Finset.sum_sub_distrib]

/-- Pushforward of a distribution `μ` through a finite observation map `view : W → Y`. -/
def viewLaw {W Y : Type*} [Fintype W] [DecidableEq Y] (view : W → Y) (μ : W → ℝ) (y : Y) : ℝ :=
  ∑ w, if view w = y then μ w else 0

theorem viewLaw_prob {W Y : Type*} [Fintype W] [Fintype Y] [DecidableEq Y]
    (view : W → Y) (μ : W → ℝ) (hμ : IsProbDist μ) :
    IsProbDist (viewLaw view μ) := by
  refine ⟨fun y => Finset.sum_nonneg (fun w _ => by split <;> simp [hμ.1]), ?_⟩
  simp only [viewLaw]
  rw [Finset.sum_comm]
  simpa using hμ.2

private noncomputable def expectationMap {W I : Type*} [Fintype W] (a : W → I → ℝ) :
    (W → ℝ) →ₗ[ℝ] (I → ℝ) :=
  ∑ w, (LinearMap.proj w).smulRight (a w)

private theorem expectationMap_apply {W I : Type*} [Fintype W] (a : W → I → ℝ) (μ : W → ℝ) (i : I) :
    expectationMap a μ i = ∑ w, μ w * a w i := by
  simp [expectationMap, LinearMap.sum_apply, Finset.sum_apply, LinearMap.smulRight_apply]

private theorem eval_eq_sum {I : Type*} [Fintype I] [DecidableEq I]
    (f : StrongDual ℝ (I → ℝ)) (v : I → ℝ) :
    f v = ∑ i, f (Pi.single i 1) * v i := by
  have expand : ∑ i, v i • Pi.single i (1 : ℝ) = v := by
    funext j
    simp [Finset.sum_apply, Pi.single_apply, Pi.smul_apply]
  conv_lhs => rw [← expand]
  simp [mul_comm]

private noncomputable def bandCorner {I : Type*} (e c : I → ℝ) (i : I) :=
  if 0 ≤ c i then e i else -e i

private theorem bandCorner_mem {I : Type*} (e c : I → ℝ) (he : ∀ i, 0 ≤ e i) :
    bandCorner e c ∈ Set.Icc (-e) e := by
  constructor <;> intro i <;> simp only [bandCorner, Pi.neg_apply] <;> split <;> linarith [he i]

private theorem bandCorner_value {I : Type*} (e c : I → ℝ) (i : I) :
    c i * bandCorner e c i = |c i| * e i := by
  unfold bandCorner
  split_ifs with h
  · rw [abs_of_nonneg h]
  · rw [abs_of_neg (lt_of_not_ge h)]
    ring

/-- Complete Hahn–Banach payoff test for fitting coordinatewise error budgets with a lottery. -/
theorem feasible_iff_all_payoffs {W I : Type*} [Fintype W] [Fintype I] [Nonempty W]
    (a : W → I → ℝ) (p e : I → ℝ) (he : ∀ i, 0 ≤ e i) :
    (∃ μ : W → ℝ, IsProbDist μ ∧ ∀ i, |p i - ∑ w, μ w * a w i| ≤ e i) ↔
      ∀ c : I → ℝ, ∃ w : W, (∑ i, c i * p i) ≤ (∑ i, c i * a w i) + ∑ i, |c i| * e i := by
  classical
  constructor
  · rintro ⟨μ, hμ, hfit⟩ c
    let score := fun w => ∑ i, c i * a w i
    obtain ⟨w, _, hmax⟩ := Finset.exists_max_image Finset.univ score Finset.univ_nonempty
    refine ⟨w, ?_⟩
    have hweighted : ∑ x, μ x * score x ≤ score w := calc
      _ ≤ ∑ x, μ x * score w := Finset.sum_le_sum fun x _ =>
        mul_le_mul_of_nonneg_left (hmax x (Finset.mem_univ _)) (hμ.1 x)
      _ = _ := by rw [← Finset.sum_mul, hμ.2, one_mul]
    have hswap : (∑ i, c i * ∑ x, μ x * a x i) = ∑ x, μ x * score x := by
      simp only [score, Finset.mul_sum]
      rw [Finset.sum_comm]
      exact Finset.sum_congr rfl fun x _ => Finset.sum_congr rfl fun i _ => by ring
    have bound (i : I) : c i * p i ≤ c i * (∑ x, μ x * a x i) + |c i| * e i := by
      have habs := le_abs_self (c i * (p i - ∑ x, μ x * a x i))
      rw [abs_mul] at habs
      have := habs.trans (mul_le_mul_of_nonneg_left (hfit i) (abs_nonneg (c i)))
      linarith only [this]
    have hsum := Finset.sum_le_sum (s := Finset.univ) fun i _ => bound i
    rw [Finset.sum_add_distrib, hswap] at hsum
    exact hsum.trans (add_le_add hweighted le_rfl)
  · intro hall
    let image := expectationMap a '' stdSimplex ℝ W
    let band := Set.Icc (-e) e
    have hconv : Convex ℝ (image + band) :=
      ((convex_stdSimplex ℝ W).linear_image (expectationMap a)).add (convex_Icc _ _)
    have hclosed : IsClosed (image + band) :=
      (((isCompact_stdSimplex ℝ W).image (expectationMap a).continuous_of_finiteDimensional).add
        isCompact_Icc).isClosed
    have hmem : p ∈ image + band := by
      by_contra h
      obtain ⟨f, u, below, above⟩ := geometric_hahn_banach_closed_point hconv hclosed h
      let c := fun i => f (Pi.single i (1 : ℝ))
      obtain ⟨w, hw⟩ := hall c
      have world : a w ∈ image := by
        refine ⟨Pi.single w 1, single_mem_stdSimplex _ _, ?_⟩
        funext i
        simp [expectationMap_apply, Pi.single_apply]
      have strict := below _ (Set.add_mem_add world (bandCorner_mem e c he))
      rw [map_add, eval_eq_sum f (a w), eval_eq_sum f (bandCorner e c)] at strict
      change (∑ i, c i * a w i) + (∑ i, c i * bandCorner e c i) < u at strict
      simp only [bandCorner_value] at strict
      rw [eval_eq_sum f p] at above
      exact (not_lt_of_ge hw) (strict.trans above)
    obtain ⟨_, ⟨μ, hμ, rfl⟩, v, hv, hz⟩ := hmem
    refine ⟨μ, hμ, fun i => ?_⟩
    have eqn := congrFun hz i
    change expectationMap a μ i + v i = p i at eqn
    rw [expectationMap_apply] at eqn
    exact abs_le.mpr ⟨by linarith [show -e i ≤ v i from hv.1 i],
      by linarith [show v i ≤ e i from hv.2 i]⟩

/-- First-coordinate marginal of a joint table on `S × A`. -/
def fstMarginal {S A : Type*} [Fintype A] (p : S × A → ℝ) (s : S) : ℝ := ∑ a, p (s, a)

theorem fstMarginal_prob {S A : Type*} [Fintype S] [Fintype A] {p : S × A → ℝ}
    (hp : IsProbDist p) : IsProbDist (fstMarginal p) := by
  refine ⟨fun s => Finset.sum_nonneg (fun a _ => hp.1 (s, a)), ?_⟩
  simpa [fstMarginal, Fintype.sum_prod_type] using hp.2

/-- Conditional distribution on `A` given `s : S`, extended by a point mass on zero-mass rows. -/
noncomputable def sndConditional {S A : Type*} [Fintype A] [Nonempty A]
    (p : S × A → ℝ) (s : S) (a : A) : ℝ := by
  classical
  exact if fstMarginal p s = 0 then (if a = Classical.arbitrary A then 1 else 0)
         else p (s, a) / fstMarginal p s

theorem sndConditional_prob {S A : Type*} [Fintype S] [Fintype A] [Nonempty A]
    {p : S × A → ℝ} (hp : IsProbDist p) (s : S) :
    IsProbDist (sndConditional p s) := by
  classical
  by_cases h : fstMarginal p s = 0
  · constructor
    · intro a
      simp only [sndConditional, if_pos h]
      split <;> norm_num
    · simp [sndConditional, h]
  · refine ⟨fun a => ?_, ?_⟩
    · simpa [sndConditional, h] using div_nonneg (hp.1 (s, a)) ((fstMarginal_prob hp).1 s)
    · simp only [sndConditional, if_neg h, ← Finset.sum_div]
      exact div_self h

theorem fstMarginal_mul_sndConditional {S A : Type*} [Fintype S] [Fintype A] [Nonempty A]
    {p : S × A → ℝ} (hp : IsProbDist p) (s : S) (a : A) :
    fstMarginal p s * sndConditional p s a = p (s, a) := by
  classical
  by_cases h : fstMarginal p s = 0
  · have hle : p (s, a) ≤ fstMarginal p s :=
      Finset.single_le_sum (f := fun i => p (s, i)) (fun i _ => hp.1 (s, i)) (Finset.mem_univ a)
    rw [h, zero_mul]
    exact le_antisymm (hp.1 _) (h ▸ hle)
  · simp [sndConditional, h, mul_div_cancel₀]

/-- Any finite collection of nonzero vectors in a real inner-product space admits a vector
non-orthogonal to every member of the collection. -/
theorem exists_vec_not_ortho_all {E ι : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    [DecidableEq ι] (s : Finset ι) (w : ι → E) (hw : ∀ i ∈ s, w i ≠ 0) :
    ∃ v : E, ∀ i ∈ s, inner ℝ (w i) v ≠ 0 := by
  induction s using Finset.induction_on with
  | empty => exact ⟨0, by simp⟩
  | @insert j s hjs ih =>
    obtain ⟨v₀, hv₀⟩ := ih fun i hi => hw i (Finset.mem_insert_of_mem hi)
    by_cases hj0 : inner ℝ (w j) v₀ ≠ 0
    · exact ⟨v₀, fun i hi => (Finset.mem_insert.mp hi).elim (fun h => h ▸ hj0) (hv₀ i)⟩
    · push Not at hj0
      have hwj_pos : 0 < inner ℝ (w j) (w j) := by
        rw [real_inner_self_eq_norm_sq]
        exact sq_pos_of_pos (norm_pos_iff.mpr (hw j (Finset.mem_insert_self j s)))
      let M : ℝ := 1 + ∑ i ∈ s, |inner ℝ (w i) (w j)| / |inner ℝ (w i) v₀|
      have hM_pos : 0 < M := by
        have := Finset.sum_nonneg (s := s) fun i _ =>
          div_nonneg (abs_nonneg (inner ℝ (w i) (w j))) (abs_nonneg (inner ℝ (w i) v₀))
        dsimp only [M]; linarith
      refine ⟨v₀ + M⁻¹ • w j, fun i hi => ?_⟩
      rcases Finset.mem_insert.mp hi with rfl | his
      · rw [inner_add_right, hj0, zero_add, real_inner_smul_right]
        exact (mul_pos (inv_pos.mpr hM_pos) hwj_pos).ne'
      · rw [inner_add_right, real_inner_smul_right]
        have hvi_pos : 0 < |inner ℝ (w i) v₀| := abs_pos.mpr (hv₀ i his)
        have hle := Finset.single_le_sum (f := fun k => |inner ℝ (w k) (w j)| / |inner ℝ (w k) v₀|)
          (fun k _ => div_nonneg (abs_nonneg _) (abs_nonneg _)) his
        have hmul_lt : M⁻¹ * |inner ℝ (w i) (w j)| < |inner ℝ (w i) v₀| := by
          rw [inv_mul_lt_iff₀ hM_pos]
          have : |inner ℝ (w i) (w j)| / |inner ℝ (w i) v₀| < M := by dsimp only [M]; linarith
          linarith [(div_lt_iff₀ hvi_pos).mp this]
        intro hzero
        have habs : |inner ℝ (w i) v₀| = M⁻¹ * |inner ℝ (w i) (w j)| := by
          rw [show inner ℝ (w i) v₀ = -(M⁻¹ * inner ℝ (w i) (w j)) by linarith,
            abs_neg, abs_mul, abs_of_pos (inv_pos.mpr hM_pos)]
        linarith

end SharedPrimitives

/-! ## Section 2: Static Finite Blackwell Comparison & Randomization Budgets -/

section FiniteChannelComparison

variable {X Y Z : Type*} [Fintype X] [Fintype Y] [Fintype Z] [Nonempty Z]

private def composeLinear (K : X → Y → ℝ) : (Y → Z → ℝ) →ₗ[ℝ] (X → Z → ℝ) where
  toFun := channelComp K
  map_add' A B := by
    ext x z
    simp [channelComp, mul_add, Finset.sum_add_distrib]
  map_smul' a A := by
    ext x z
    simp [channelComp, Finset.mul_sum, mul_left_comm]

omit [Fintype X] [Nonempty Z] in
private theorem attainable_compact (K : X → Y → ℝ) :
    IsCompact (channelComp K '' {G : Y → Z → ℝ | IsStochasticChannel G}) := by
  have h : IsCompact {G : Y → Z → ℝ | IsStochasticChannel G} :=
    isCompact_pi_infinite fun _ : Y => isCompact_stdSimplex ℝ Z
  exact h.image (composeLinear (Z := Z) K).continuous_of_finiteDimensional

omit [Fintype X] [Nonempty Z] in
private theorem attainable_convex (K : X → Y → ℝ) :
    Convex ℝ (channelComp K '' {G : Y → Z → ℝ | IsStochasticChannel G}) := by
  have h : Convex ℝ {G : Y → Z → ℝ | IsStochasticChannel G} := by
    intro p hp q hq a b ha hb hab y
    exact convex_stdSimplex ℝ Z (hp y) (hq y) ha hb hab
  exact h.linear_image (composeLinear K)

omit [Nonempty Z] in
/-- Every linear payoff on a finite channel table is an entrywise weighted sum. -/
theorem evaluate_coordinates (f : (X → Z → ℝ) →L[ℝ] ℝ) :
    ∃ g : Z → X → ℝ, ∀ N : X → Z → ℝ, f N = ∑ z, ∑ x, N x z * g z x := by
  classical
  let b (x : X) (z : Z) : X → Z → ℝ := Pi.single x (Pi.single z 1)
  refine ⟨fun z x => f (b x z), fun N => ?_⟩
  have he : N = ∑ z, ∑ x, N x z • b x z := by
    ext x z
    simp [b, Finset.sum_apply, Pi.single_apply]
  conv_lhs => rw [he]
  simp [map_sum]

private theorem identity_gain_le (L : X → Z → ℝ) (g : Z → X → ℝ) :
    (∑ z, ∑ x, L x z * g z x) ≤ postGVuln (fun _ => 1) L g := by
  unfold postGVuln
  simp only [one_mul]
  exact Finset.sum_le_sum fun z _ => Finset.le_sup' (fun w => ∑ x, L x z * g w x) (Finset.mem_univ z)

private theorem choose_max_gain (K : X → Y → ℝ) (g : Z → X → ℝ) :
    ∃ G : Y → Z → ℝ, IsStochasticChannel G ∧
      postGVuln (fun _ => 1) K g = ∑ z, ∑ x, channelComp K G x z * g z x := by
  classical
  let score (y : Y) (z : Z) := ∑ x, K x y * g z x
  choose winner _ hwin using fun y => Finset.exists_mem_eq_sup' Finset.univ_nonempty (score y)
  refine ⟨detGarbling winner, detGarbling_isStochasticChannel winner, ?_⟩
  unfold postGVuln
  simp only [one_mul]
  change ∑ y, Finset.univ.sup' Finset.univ_nonempty (score y) = _
  simp_rw [hwin]
  simp only [channelComp, detGarbling, Finset.sum_mul]
  calc
    _ = ∑ y, ∑ x, ∑ z : Z, (K x y * (if winner y = z then 1 else 0)) * g z x := by
      simp [score, mul_ite, ite_mul]
    _ = ∑ y, ∑ z : Z, ∑ x, (K x y * (if winner y = z then 1 else 0)) * g z x := by
      exact Finset.sum_congr rfl fun y _ => Finset.sum_comm
    _ = ∑ z : Z, ∑ y, ∑ x, (K x y * (if winner y = z then 1 else 0)) * g z x :=
      Finset.sum_comm
    _ = _ := by
      exact Finset.sum_congr rfl fun z _ => Finset.sum_comm

/-- **Finite Blackwell Informativeness Theorem:**
In a finite experiment, a single full-support flat weighting suffices. Testing
every payoff table on the target output alphabet is equivalent to admitting an exact
stochastic simulation (`K * G = L`). -/
theorem finite_blackwell_iff_gain (K : X → Y → ℝ) (L : X → Z → ℝ) :
    (∃ G : Y → Z → ℝ, IsStochasticChannel G ∧ channelComp K G = L) ↔
      ∀ g : Z → X → ℝ, postGVuln (fun _ => 1) L g ≤ postGVuln (fun _ => 1) K g := by
  classical
  constructor
  · rintro ⟨G, hG, rfl⟩ g
    exact blackwell_data_processing _ K hG g
  · intro h
    by_contra hn
    have hnot : L ∉ channelComp K '' {G : Y → Z → ℝ | IsStochasticChannel G} := hn
    obtain ⟨f, u, hlow, hhigh⟩ := geometric_hahn_banach_closed_point
      (attainable_convex K) (attainable_compact K).isClosed hnot
    obtain ⟨g, hcoord⟩ := evaluate_coordinates f
    obtain ⟨G, hG, hgain⟩ := choose_max_gain K g
    have hlt := hlow (channelComp K G) ⟨G, hG, rfl⟩
    rw [hcoord, ← hgain] at hlt
    have hbound := (identity_gain_le L g).trans (h g)
    rw [← hcoord] at hbound
    linarith

/-- A deterministic observation can meet individual error budgets exactly when the largest
success demand for each target label fits in a single probability row for each observation. -/
theorem deterministic_fiber_risk_budget {X Y Z : Type*} [Fintype X] [Nonempty X] [Fintype Z]
    [Nonempty Z] [DecidableEq Y] [DecidableEq Z] (obs : X → Y) (target : X → Z) (e : X → ℝ) :
    (∃ G : Y → Z → ℝ, IsStochasticChannel G ∧ ∀ x, 1 - G (obs x) (target x) ≤ e x) ↔
      ∀ y, (∑ z, Finset.univ.sup' Finset.univ_nonempty (fun x =>
        if obs x = y ∧ target x = z then max 0 (1 - e x) else 0)) ≤ 1 := by
  classical
  let floor (y : Y) (z : Z) := Finset.univ.sup' Finset.univ_nonempty (fun x =>
    if obs x = y ∧ target x = z then max 0 (1 - e x) else 0)
  have fnn (y : Y) (z : Z) : 0 ≤ floor y z := by
    obtain ⟨x, _, h⟩ := Finset.exists_mem_eq_sup' Finset.univ_nonempty
      (fun x => if obs x = y ∧ target x = z then max 0 (1 - e x) else 0)
    change 0 ≤ Finset.univ.sup' _ _
    rw [h]
    split_ifs <;> positivity
  change _ ↔ ∀ y, (∑ z, floor y z) ≤ 1
  constructor
  · rintro ⟨G, hG, h⟩ y
    calc
      _ ≤ ∑ z, G y z := by
        refine Finset.sum_le_sum fun z _ => (Finset.sup'_le_iff _ _).2 fun x _ => ?_
        split_ifs with hm
        · obtain ⟨rfl, rfl⟩ := hm
          exact max_le ((hG _).1 _) (by linarith [h x])
        · exact (hG y).1 z
      _ = 1 := (hG y).2
  · intro h
    let z₀ := Classical.choice (inferInstance : Nonempty Z)
    let G (y : Y) (z : Z) := floor y z + if z = z₀ then 1 - ∑ t, floor y t else 0
    have hfg (y : Y) (z : Z) : floor y z ≤ G y z := by
      dsimp only [G]
      split_ifs <;> linarith [h y]
    refine ⟨G, fun y => ⟨fun z => (fnn y z).trans (hfg y z), ?_⟩, ?_⟩
    · simp [G, Finset.sum_add_distrib]
    · intro x
      have hx := Finset.le_sup' (fun u => if obs u = obs x ∧ target u = target x
        then max 0 (1 - e u) else 0) (Finset.mem_univ x)
      change (if obs x = obs x ∧ target x = target x then max 0 (1 - e x) else 0) ≤
        floor (obs x) (target x) at hx
      simp only [and_self, eq_self, if_true] at hx
      linarith [(le_max_right 0 (1 - e x)).trans (hx.trans (hfg _ _))]

/-- The range (oscillation) of a real payoff on a finite nonempty action set. -/
noncomputable def oscillation (f : Z → ℝ) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty f - Finset.univ.inf' Finset.univ_nonempty f

private theorem oscillation_nonneg (f : Z → ℝ) : 0 ≤ oscillation f := by
  let z := Classical.choice (inferInstance : Nonempty Z)
  exact sub_nonneg.mpr ((Finset.inf'_le f (Finset.mem_univ z)).trans
    (Finset.le_sup' f (Finset.mem_univ z)))

/-- A rowwise total-variation error bounds excess expected payoff by its range. -/
theorem row_payoff_le {p q : Z → ℝ} (hp : IsProbDist p) (hq : IsProbDist q)
    (f : Z → ℝ) : (∑ z, p z * f z) ≤ (∑ z, q z * f z) + tvDist p q * oscillation f := by
  let hi := Finset.univ.sup' Finset.univ_nonempty f
  let lo := Finset.univ.inf' Finset.univ_nonempty f
  let c := (hi + lo) / 2
  have hc (z : Z) : |f z - c| ≤ oscillation f / 2 := by
    have hl : lo ≤ f z := Finset.inf'_le f (Finset.mem_univ z)
    have hh : f z ≤ hi := Finset.le_sup' f (Finset.mem_univ z)
    change |f z - (hi + lo) / 2| ≤ (hi - lo) / 2
    rw [abs_le]; constructor <;> linarith
  have h (z : Z) : (p z - q z) * (f z - c) ≤ |p z - q z| * (oscillation f / 2) :=
    (le_abs_self _).trans (by rw [abs_mul]; exact mul_le_mul_of_nonneg_left (hc z) (abs_nonneg _))
  have hsum := Finset.sum_le_sum (s := Finset.univ) fun z _ => h z
  simp only [mul_sub, sub_mul, Finset.sum_sub_distrib, ← Finset.sum_mul, hp.2, hq.2] at hsum
  unfold tvDist
  linarith

/-- Add a scaled difference of two probability rows to a postprocessed channel. -/
def budgetLinear (K : X → Y → ℝ) (e : X → ℝ) :
    ((Y → Z → ℝ) × (X → Z → ℝ) × (X → Z → ℝ)) →ₗ[ℝ] (X → Z → ℝ) where
  toFun D x z := channelComp K D.1 x z + e x * (D.2.1 x z - D.2.2 x z)
  map_add' A B := by
    ext x z
    simp [channelComp, mul_add, Finset.sum_add_distrib]; ring
  map_smul' a A := by
    ext x z
    change channelComp K (a • A.1) x z + e x * (a * A.2.1 x z - a * A.2.2 x z) =
      a * (channelComp K A.1 x z + e x * (A.2.1 x z - A.2.2 x z))
    have ht := congrFun (congrFun ((composeLinear (Z := Z) K).map_smul a A.1) x) z
    change channelComp K (a • A.1) x z = a * channelComp K A.1 x z at ht
    rw [ht]; ring

/-- The set of finite stochastic kernels from `I` to `J`. -/
def rows (I J : Type*) [Fintype J] := {G : I → J → ℝ | IsStochasticChannel G}

/-- Independent choices of a probability row form a compact set. -/
theorem rows_compact (I J : Type*) [Fintype J] : IsCompact (rows I J) :=
  isCompact_pi_infinite fun _ : I => isCompact_stdSimplex ℝ J

/-- Mixing stochastic kernels preserves all row constraints. -/
theorem rows_convex (I J : Type*) [Fintype J] : Convex ℝ (rows I J) := by
  intro p hp q hq a b ha hb hab i
  exact convex_stdSimplex ℝ J (hp i) (hq i) ha hb hab

private def budgetSet (K : X → Y → ℝ) (e : X → ℝ) :=
  budgetLinear (Z := Z) K e '' ((rows Y Z) ×ˢ (rows X Z) ×ˢ (rows X Z))

/-- **Finite Le Cam Randomization Criterion with State-Dependent TV Budgets:**
The oscillation is the exact support of the signed, zero-mass TV error allowance. -/
theorem finite_randomization_iff_gain_budget (K : X → Y → ℝ) (L : X → Z → ℝ)
    (hK : IsStochasticChannel K) (hL : IsStochasticChannel L) (e : X → ℝ) (he : ∀ x, 0 ≤ e x) :
    (∃ G : Y → Z → ℝ, IsStochasticChannel G ∧ ∀ x, tvDist (L x) (channelComp K G x) ≤ e x) ↔
      ∀ g : Z → X → ℝ, postGVuln (fun _ => 1) L g ≤ postGVuln (fun _ => 1) K g +
        ∑ x, e x * (Finset.univ.sup' Finset.univ_nonempty (fun z => g z x) -
                    Finset.univ.inf' Finset.univ_nonempty (fun z => g z x)) := by
  classical
  constructor
  · rintro ⟨G, hG, herr⟩ g
    obtain ⟨D, hD, hopt⟩ := choose_max_gain L g
    let T := channelComp K G
    have hT : IsStochasticChannel T := channelComp_isStochasticChannel hK hG
    have hx (x : X) : (∑ z, channelComp L D x z * g z x) ≤
        (∑ z, channelComp T D x z * g z x) + e x * oscillation (fun z => g z x) := by
      have hbound := row_payoff_le (channelComp_isStochasticChannel hL hD x)
        (channelComp_isStochasticChannel hT hD x) (fun z => g z x)
      have hd := (tvDist_channelComp_le L T hD x).trans (herr x)
      exact hbound.trans (add_le_add le_rfl (mul_le_mul_of_nonneg_right hd (oscillation_nonneg _)))
    have hs := Finset.sum_le_sum (s := Finset.univ) fun x _ => hx x
    rw [Finset.sum_add_distrib] at hs
    have ht := (identity_gain_le (channelComp T D) g).trans
      ((blackwell_data_processing _ T hD g).trans (blackwell_data_processing _ K hG g))
    rw [hopt, Finset.sum_comm]
    rw [Finset.sum_comm] at ht
    exact hs.trans (add_le_add ht le_rfl)
  · intro h
    have hm : L ∈ budgetSet K e := by
      by_contra hnot
      have hconv : Convex ℝ (budgetSet (Z := Z) K e) :=
        ((rows_convex Y Z).prod ((rows_convex X Z).prod (rows_convex X Z))).linear_image
          (budgetLinear K e)
      have hcompact : IsCompact (budgetSet (Z := Z) K e) :=
        ((rows_compact Y Z).prod ((rows_compact X Z).prod (rows_compact X Z))).image
          (budgetLinear K e).continuous_of_finiteDimensional
      obtain ⟨f, u, hlo, hhi⟩ := geometric_hahn_banach_closed_point hconv hcompact.isClosed hnot
      obtain ⟨g, hcoord⟩ := evaluate_coordinates f
      obtain ⟨G, hG, hopt⟩ := choose_max_gain K g
      choose top _ htop using fun x => Finset.exists_mem_eq_sup' Finset.univ_nonempty (fun z => g z x)
      choose bot _ hbot using fun x => Finset.exists_mem_eq_inf' Finset.univ_nonempty (fun z => g z x)
      let p := detGarbling top
      let q := detGarbling bot
      let F := budgetLinear K e (G, p, q)
      have hF := hlo F ⟨(G, p, q), ⟨hG, detGarbling_isStochasticChannel top,
        detGarbling_isStochasticChannel bot⟩, rfl⟩
      have evalF : f F = postGVuln (fun _ => 1) K g + ∑ x, e x * oscillation (fun z => g z x) := by
        rw [hcoord, hopt]
        change (∑ z, ∑ x, (channelComp K G x z + e x * (p x z - q x z)) * g z x) = _
        simp only [add_mul, Finset.sum_add_distrib]
        congr 1
        rw [Finset.sum_comm]
        refine Finset.sum_congr rfl fun x _ => ?_
        simp [p, q, detGarbling, oscillation, htop, hbot, mul_sub, sub_mul,
          Finset.sum_sub_distrib, mul_ite, ite_mul]
      have hh := (identity_gain_le L g).trans (h g)
      rw [← hcoord] at hh
      rw [evalF] at hF
      change f L ≤ postGVuln (fun _ => 1) K g + ∑ x, e x * oscillation (fun z => g z x) at hh
      linarith
    obtain ⟨⟨G, p, q⟩, ⟨hG, hp, hq⟩, rfl⟩ := hm
    refine ⟨G, hG, fun x => ?_⟩
    have htv := mul_le_mul_of_nonneg_left (tvDist_le_one (hp x) (hq x)) (he x)
    change (1 / 2 : ℝ) * ∑ z, |(channelComp K G x z + e x * (p x z - q x z)) - channelComp K G x z| ≤ e x
    simp only [add_sub_cancel_left, abs_mul, abs_of_nonneg (he x), ← Finset.mul_sum]
    unfold tvDist at htv
    linarith

end FiniteChannelComparison

/-! ## Section 3: Two-Stage Causal Channel Comparison -/

section CausalChannelComparison

variable {A B U V X : Type*} [Fintype A] [Fintype B] [Fintype U] [Fintype V]
variable [Nonempty B] [Nonempty U] [Nonempty V] [Fintype X]

/-- The marginal law of the first output depends only on the first input. -/
def PrefixConsistent (G : A × B → U × V → ℝ) : Prop :=
  ∀ a b b' u, (∑ v, G (a, b) (u, v)) = ∑ v, G (a, b') (u, v)

/-- For every linear payoff, a deterministic adapted plan matches or improves
the expected payoff of any randomized decoder that respects the first deadline. -/
theorem adapted_extremal_plan (G : A × B → U × V → ℝ) (hG : IsStochasticChannel G)
    (hprefix : PrefixConsistent G) (s : A × B → U × V → ℝ) :
    ∃ (d : A → U) (h : A × B → V),
      (∑ y, ∑ z, G y z * s y z) ≤ ∑ y, s y (d y.1, h y) := by
  classical
  let b₀ := Classical.choice (inferInstance : Nonempty B)
  let first (a : A) (u : U) := ∑ v, G (a, b₀) (u, v)
  have hfirst (a : A) : IsProbDist (first a) := by
    refine ⟨fun u => Finset.sum_nonneg fun v _ => (hG _).1 _, ?_⟩
    simpa [first, Fintype.sum_prod_type] using (hG (a, b₀)).2
  let inner (y : A × B) (u : U) := Finset.univ.sup' Finset.univ_nonempty (fun v => s y (u, v))
  choose next _ hnext using fun (y : A × B) (u : U) =>
    Finset.exists_mem_eq_sup' Finset.univ_nonempty (fun v => s y (u, v))
  let outer (a : A) (u : U) := ∑ b, inner (a, b) u
  choose d _ hd using fun a => Finset.exists_mem_eq_sup' Finset.univ_nonempty (outer a)
  refine ⟨d, fun y => next y (d y.1), ?_⟩
  have hrow (a : A) (b : B) : (∑ z, G (a, b) z * s (a, b) z) ≤
      ∑ u, first a u * inner (a, b) u := by
    rw [Fintype.sum_prod_type]
    refine Finset.sum_le_sum fun u _ => ?_
    calc
      _ ≤ ∑ v, G (a, b) (u, v) * inner (a, b) u := Finset.sum_le_sum fun v _ =>
        mul_le_mul_of_nonneg_left (Finset.le_sup' (fun v => s (a, b) (u, v)) (Finset.mem_univ v))
          ((hG _).1 _)
      _ = _ := by rw [← Finset.sum_mul, hprefix a b b₀ u]
  rw [Fintype.sum_prod_type, Fintype.sum_prod_type]
  refine Finset.sum_le_sum fun a _ => ?_
  calc
    _ ≤ ∑ b, ∑ u, first a u * inner (a, b) u := Finset.sum_le_sum fun b _ => hrow a b
    _ = ∑ u, first a u * outer a u := by
      rw [Finset.sum_comm]; simp [outer, Finset.mul_sum]
    _ ≤ ∑ u, first a u * outer a (d a) := by
      refine Finset.sum_le_sum fun u _ => mul_le_mul_of_nonneg_left ?_ ((hfirst a).1 u)
      rw [← hd a]
      exact Finset.le_sup' _ (Finset.mem_univ u)
    _ = ∑ b : B, s (a, b) (d a, next (a, b) (d a)) := by
      rw [← Finset.sum_mul, (hfirst a).2, one_mul]
      exact Finset.sum_congr rfl fun b _ => hnext (a, b) (d a)

private def causalRows := {G : A × B → U × V → ℝ | IsStochasticChannel G ∧ PrefixConsistent G}

omit [Fintype A] [Fintype B] [Fintype U] [Nonempty B] [Nonempty U] [Nonempty V] in
private theorem prefix_closed : IsClosed {G : A × B → U × V → ℝ | PrefixConsistent G} := by
  change IsClosed {G : A × B → U × V → ℝ | ∀ a b b' u, (∑ v, G (a, b) (u, v)) = ∑ v, G (a, b') (u, v)}
  simp only [Set.setOf_forall]
  exact isClosed_iInter fun a => isClosed_iInter fun b => isClosed_iInter fun b' =>
    isClosed_iInter fun u => isClosed_eq (by fun_prop) (by fun_prop)

omit [Fintype A] [Fintype B] [Nonempty B] [Nonempty U] [Nonempty V] in
private theorem causalRows_compact : IsCompact (causalRows (A := A) (B := B) (U := U) (V := V)) :=
  (rows_compact (A × B) (U × V)).inter_right prefix_closed

omit [Fintype A] [Fintype B] [Nonempty B] [Nonempty U] [Nonempty V] in
private theorem causalRows_convex : Convex ℝ (causalRows (A := A) (B := B) (U := U) (V := V)) := by
  intro P hP Q hQ a b ha hb hab
  refine ⟨rows_convex (A × B) (U × V) hP.1 hQ.1 ha hb hab, ?_⟩
  intro y t t' u
  simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul, Finset.sum_add_distrib,
    ← Finset.mul_sum, hP.2 y t t' u, hQ.2 y t t' u]

private def causalPayoff (T : X → U → ℝ) (g : X → U → ℝ) := ∑ x, ∑ u, T x u * g x u

omit [Nonempty U] in
private theorem causalPayoff_comp (K : X → A → ℝ) (G : A → U → ℝ) (g : X → U → ℝ) :
    causalPayoff (channelComp K G) g = ∑ y, ∑ z, G y z * ∑ x, K x y * g x z := by
  unfold causalPayoff channelComp
  simp only [Finset.sum_mul, Finset.mul_sum]
  calc
    _ = ∑ x, ∑ y, ∑ z, K x y * G y z * g x z := by
      exact Finset.sum_congr rfl fun x _ => Finset.sum_comm
    _ = ∑ y, ∑ x, ∑ z, K x y * G y z * g x z := Finset.sum_comm
    _ = _ := by
      refine Finset.sum_congr rfl fun y _ => ?_
      rw [Finset.sum_comm]
      exact Finset.sum_congr rfl fun z _ => Finset.sum_congr rfl fun x _ => by ring

omit [Nonempty U] in
private theorem causalPayoff_pure [DecidableEq U] (K : X → A → ℝ) (p : A → U) (g : X → U → ℝ) :
    causalPayoff (channelComp K (detGarbling p)) g = ∑ x, ∑ y, K x y * g x (p y) := by
  rw [causalPayoff_comp]
  simp only [detGarbling, ite_mul, one_mul, zero_mul, Finset.sum_ite_eq, Finset.mem_univ, if_true]
  exact Finset.sum_comm

omit [Fintype A] [Fintype B] [Fintype U] [Nonempty B] [Nonempty U] [Nonempty V] in
private theorem pure_prefix [DecidableEq U] [DecidableEq V] (d : A → U) (h : A × B → V) :
    PrefixConsistent (detGarbling (fun y : A × B => (d y.1, h y))) := by
  intro a b b' u
  simp [detGarbling, Prod.ext_iff, Finset.sum_ite_irrel, ite_and]

/-- **Two-Stage Causal Randomization Criterion:**
A single causal decoder can meet every state's error budget precisely when every payoff
table can be matched to that accuracy by a deterministic two-stage plan. -/
theorem causal_randomization_iff_plan (K : X → A × B → ℝ) (L : X → U × V → ℝ)
    (hK : IsStochasticChannel K) (hL : IsStochasticChannel L) (e : X → ℝ) (he : ∀ x, 0 ≤ e x) :
    (∃ G : A × B → U × V → ℝ, IsStochasticChannel G ∧ PrefixConsistent G ∧
      ∀ x, tvDist (L x) (channelComp K G x) ≤ e x) ↔
      ∀ g : X → U × V → ℝ, ∃ (d : A → U) (h : A × B → V),
        (∑ x, ∑ z, L x z * g x z) ≤ (∑ x, ∑ y, K x y * g x (d y.1, h y)) +
          ∑ x, e x * oscillation (g x) := by
  classical
  constructor
  · rintro ⟨G, hG, hprefix, herr⟩ g
    have hT := channelComp_isStochasticChannel hK hG
    have hbound (x : X) : (∑ z, L x z * g x z) ≤ (∑ z, channelComp K G x z * g x z) +
        e x * oscillation (g x) := (row_payoff_le (hL x) (hT x) (g x)).trans
          (add_le_add le_rfl (mul_le_mul_of_nonneg_right (herr x)
            (by exact sub_nonneg.mpr ((Finset.inf'_le (g x) (Finset.mem_univ
                (Classical.choice (inferInstance : Nonempty (U × V))))).trans
              (Finset.le_sup' (g x) (Finset.mem_univ _))))))
    have hs := Finset.sum_le_sum (s := Finset.univ) fun x _ => hbound x
    rw [Finset.sum_add_distrib] at hs
    let score (y : A × B) (z : U × V) := ∑ x, K x y * g x z
    obtain ⟨d, h, hbest⟩ := adapted_extremal_plan G hG hprefix score
    refine ⟨d, h, hs.trans (add_le_add ?_ le_rfl)⟩
    change causalPayoff (channelComp K G) g ≤ _
    rw [causalPayoff_comp]
    exact hbest.trans_eq (by unfold score; rw [Finset.sum_comm])
  · intro h
    let P := causalRows (A := A) (B := B) (U := U) (V := V)
    let C := budgetLinear (Z := U × V) K e '' (P ×ˢ rows X (U × V) ×ˢ rows X (U × V))
    have hconv : Convex ℝ C :=
      (causalRows_convex.prod ((rows_convex X (U × V)).prod (rows_convex X (U × V)))).linear_image
        (budgetLinear K e)
    have hcpt : IsCompact C :=
      (causalRows_compact.prod ((rows_compact X (U × V)).prod (rows_compact X (U × V)))).image
        (budgetLinear K e).continuous_of_finiteDimensional
    have hmem : L ∈ C := by
      by_contra hnot
      obtain ⟨f, t, hlo, hhi⟩ := geometric_hahn_banach_closed_point hconv hcpt.isClosed hnot
      obtain ⟨w, hcoord⟩ := evaluate_coordinates f
      let g (x : X) (z : U × V) := w z x
      have eval (T : X → U × V → ℝ) : f T = causalPayoff T g := by
        rw [hcoord, Finset.sum_comm]; rfl
      obtain ⟨d, k, hdk⟩ := h g
      let D := detGarbling (fun y : A × B => (d y.1, k y))
      have hD : D ∈ P := ⟨detGarbling_isStochasticChannel _, pure_prefix d k⟩
      choose top _ htop using fun x => Finset.exists_mem_eq_sup' Finset.univ_nonempty (g x)
      choose bot _ hbot using fun x => Finset.exists_mem_eq_inf' Finset.univ_nonempty (g x)
      let p := detGarbling top
      let q := detGarbling bot
      let F := budgetLinear K e (D, p, q)
      have hF := hlo F ⟨(D, p, q), ⟨hD, detGarbling_isStochasticChannel top,
        detGarbling_isStochasticChannel bot⟩, rfl⟩
      have hval : f F = causalPayoff (channelComp K D) g + ∑ x, e x * oscillation (g x) := by
        rw [eval]
        change (∑ x, ∑ z, (channelComp K D x z + e x * (p x z - q x z)) * g x z) = _
        simp only [add_mul, Finset.sum_add_distrib, causalPayoff]
        congr 1
        refine Finset.sum_congr rfl fun x _ => ?_
        simp [p, q, detGarbling, oscillation, htop, hbot, mul_sub, sub_mul, Finset.sum_sub_distrib,
          mul_ite, ite_mul]
      rw [hval, show causalPayoff (channelComp K D) g = _ from causalPayoff_pure K _ g] at hF
      rw [eval] at hhi
      change causalPayoff L g ≤ _ at hdk
      linarith
    obtain ⟨⟨G, p, q⟩, ⟨⟨hG, hpre⟩, hp, hq⟩, rfl⟩ := hmem
    refine ⟨G, hG, hpre, fun x => ?_⟩
    have htv := mul_le_mul_of_nonneg_left (tvDist_le_one (hp x) (hq x)) (he x)
    change (1 / 2 : ℝ) * ∑ z, |(channelComp K G x z + e x * (p x z - q x z)) - channelComp K G x z| ≤ e x
    simp only [add_sub_cancel_left, abs_mul, abs_of_nonneg (he x), ← Finset.mul_sum]
    unfold tvDist at htv
    linarith

/-- Revealing a binary state one step late leaves exactly one half of unavoidable
worst-case error when the target must announce that state immediately. -/
theorem late_binary_reveal_iff (e : ℝ) :
    (∃ G : Unit × Bool → Bool × Unit → ℝ, IsStochasticChannel G ∧
      (∀ b b' u, G ((), b) (u, ()) = G ((), b') (u, ())) ∧
      ∀ x : Bool, tvDist (detGarbling (fun b : Bool => (b, ())) x) (G ((), x)) ≤ e) ↔
      1 / 2 ≤ e := by
  classical
  constructor
  · rintro ⟨G, hG, hpre, herr⟩
    have hmass := (hG ((), false)).2
    have hn0 := (hG ((), false)).1 (false, ())
    have hn1 := (hG ((), false)).1 (true, ())
    have h0 := herr false
    have h1 := herr true
    simp [Fintype.sum_prod_type] at hmass
    simp [tvDist, detGarbling, Fintype.sum_prod_type,
      hpre true false, abs_of_nonneg hn0,
      abs_of_nonneg (show 0 ≤ 1 - G ((), false) (false, ()) by linarith),
      abs_of_nonneg (show 0 ≤ 1 - G ((), false) (true, ()) by linarith)] at h0 h1
    rw [abs_of_nonneg hn1] at h0
    linarith
  · intro he
    refine ⟨fun _ _ => 1 / 2, fun y => ⟨fun _ => by norm_num, ?_⟩, fun _ _ _ => rfl, ?_⟩
    · norm_num [Fintype.sum_prod_type, Fintype.sum_bool]
    · intro x; cases x <;>
        norm_num [tvDist, detGarbling, Fintype.sum_prod_type, Fintype.sum_bool] <;> linarith

end CausalChannelComparison

/-! ## Section 4: Feedback vs. Fixed-Action Two-Stage Experiments -/

section FeedbackExperimentComparison

variable {A U B : Type*} [Fintype A] [Fintype U] [Fintype B]

/-- A response table emits a first signal, receives an action and emits a final response.
The distribution of the first signal is the same under every later action. -/
def IsResponse (K : U → A → B → ℝ) : Prop :=
  (∀ u, IsProbDist (fun z : A × B => K u z.1 z.2)) ∧
  ∀ u v a, (∑ b, K u a b) = ∑ b, K v a b

/-- The complete transcript under a policy choosing an action from the already announced signal. -/
def policyLaw (K : U → A → B → ℝ) (π : A → U) (z : A × B) := K (π z.1) z.1 z.2

omit [Fintype U] in
/-- Prefix consistency makes the feedback transcript a probability law. -/
theorem policyLaw_isProb [Nonempty U] {K : U → A → B → ℝ} (hK : IsResponse K) (π : A → U) :
    IsProbDist (policyLaw K π) := by
  let u := Classical.choice (inferInstance : Nonempty U)
  refine ⟨fun z => (hK.1 (π z.1)).1 z, ?_⟩
  have h := (hK.1 u).2
  rw [Fintype.sum_prod_type] at h ⊢
  simpa only [policyLaw, fun a => hK.2 (π a) u a] using h

private noncomputable def branch (K L : U → A → B → ℝ) (u : U) (a : A) :=
  (1 / 2 : ℝ) * ∑ b, |K u a b - L u a b|

omit [Fintype U] in
private theorem law_distance (K L : U → A → B → ℝ) (π : A → U) :
    tvDist (policyLaw K π) (policyLaw L π) = ∑ a, branch K L (π a) a := by
  simp [policyLaw, tvDist, Fintype.sum_prod_type, branch, Finset.mul_sum]

/-- A deterministic feedback policy attains the rowwise worst continuation discrepancy. -/
theorem feedback_envelope [Nonempty U] (K L : U → A → B → ℝ) :
    IsGreatest {r : ℝ | ∃ π : A → U, r = tvDist (policyLaw K π) (policyLaw L π)}
      ((1 / 2 : ℝ) * ∑ a : A, Finset.univ.sup' Finset.univ_nonempty
        (fun u : U => ∑ b : B, |K u a b - L u a b|)) := by
  classical
  let D (a : A) (u : U) := ∑ b : B, |K u a b - L u a b|
  choose π _ hπ using fun a : A => Finset.exists_mem_eq_sup' Finset.univ_nonempty (D a)
  constructor
  · refine ⟨π, ?_⟩
    rw [law_distance, Finset.mul_sum]
    refine Finset.sum_congr rfl fun a _ => ?_
    exact congrArg ((1 / 2 : ℝ) * ·) (hπ a)
  · rintro r ⟨f, rfl⟩
    rw [law_distance, Finset.mul_sum]
    exact Finset.sum_le_sum fun a _ => mul_le_mul_of_nonneg_left
      (Finset.le_sup' (D a) (Finset.mem_univ (f a))) (by norm_num)

/-- Testing all fixed actions bounds the error under every feedback policy, with cardinality
factor equal to the smaller of the number of actions and the number of initial signals. -/
theorem open_loop_feedback_price (K L : U → A → B → ℝ) (r : ℝ)
    (h : ∀ u, tvDist (policyLaw K (fun _ => u)) (policyLaw L (fun _ => u)) ≤ r) (π : A → U) :
    tvDist (policyLaw K π) (policyLaw L π) ≤ (min (Fintype.card A) (Fintype.card U) : ℕ) * r := by
  classical
  have hn (u : U) (a : A) : 0 ≤ branch K L u a := by unfold branch; positivity
  have htot (u : U) : (∑ a, branch K L u a) ≤ r := by simpa only [law_distance] using h u
  rw [law_distance]
  rcases le_total (Fintype.card A) (Fintype.card U) with hcard | hcard
  · rw [min_eq_left hcard]
    calc
      _ ≤ ∑ _a : A, r := Finset.sum_le_sum fun a _ =>
        (Finset.single_le_sum (fun v _ => hn (π a) v) (Finset.mem_univ a)).trans (htot (π a))
      _ = _ := by simp
  · rw [min_eq_right hcard]
    calc
      _ ≤ ∑ a, ∑ u, branch K L u a := Finset.sum_le_sum fun a _ =>
        Finset.single_le_sum (fun u _ => hn u a) (Finset.mem_univ (π a))
      _ = ∑ u, ∑ a, branch K L u a := Finset.sum_comm
      _ ≤ ∑ _u : U, r := Finset.sum_le_sum fun u _ => htot u
      _ = _ := by simp

private noncomputable def midpoint (K L : U → A → B → ℝ) (u : U) (a : A) (b : B) :=
  (K u a b + L u a b) / 2

omit [Fintype U] in
private theorem midpoint_response {K L : U → A → B → ℝ} (hK : IsResponse K) (hL : IsResponse L) :
    IsResponse (midpoint K L) := by
  refine ⟨fun u => ⟨fun z => by dsimp [midpoint]; positivity [(hK.1 u).1 z, (hL.1 u).1 z], ?_⟩, ?_⟩
  · simp only [midpoint, ← Finset.sum_div, Finset.sum_add_distrib, (hK.1 u).2, (hL.1 u).2]
    norm_num
  · intro u v a
    simp only [midpoint, ← Finset.sum_div, Finset.sum_add_distrib]
    rw [hK.2 u v, hL.2 u v]

omit [Fintype U] in
private theorem midpoint_distance (K L : U → A → B → ℝ) (π : A → U) :
    tvDist (policyLaw (midpoint K L) π) (policyLaw K π) = tvDist (policyLaw K π) (policyLaw L π) / 2 ∧
    tvDist (policyLaw (midpoint K L) π) (policyLaw L π) = tvDist (policyLaw K π) (policyLaw L π) / 2 := by
  have h (z : A × B) : policyLaw (midpoint K L) π z - policyLaw K π z =
      -(policyLaw K π z - policyLaw L π z) / 2 := by dsimp [policyLaw, midpoint]; ring
  have h' (z : A × B) : policyLaw (midpoint K L) π z - policyLaw L π z =
      (policyLaw K π z - policyLaw L π z) / 2 := by dsimp [policyLaw, midpoint]; ring
  simp only [tvDist, h, h', abs_div, abs_neg, show |(2 : ℝ)| = 2 by norm_num, ← Finset.sum_div]
  constructor <;> ring

omit [Fintype U] in
/-- A state-blind simulator of a binary controlled experiment serves an arbitrary family of
policies exactly at half the largest two-state transcript separation. One midpoint strategy
attains every policy's bound at once. -/
theorem binary_shared_simulator_iff (L : Bool → U → A → B → ℝ) (hL : ∀ θ, IsResponse (L θ))
    (P : Set (A → U)) (r : ℝ) :
    (∃ G, IsResponse G ∧ ∀ θ π, π ∈ P → tvDist (policyLaw G π) (policyLaw (L θ) π) ≤ r) ↔
      ∀ π ∈ P, tvDist (policyLaw (L false) π) (policyLaw (L true) π) / 2 ≤ r := by
  constructor
  · rintro ⟨G, _, hG⟩ π hπ
    have ht := tvDist_triangle (policyLaw (L false) π) (policyLaw G π) (policyLaw (L true) π)
    rw [tvDist_symm (policyLaw (L false) π) (policyLaw G π)] at ht
    linarith [hG false π hπ, hG true π hπ]
  · intro h
    refine ⟨midpoint (L false) (L true), midpoint_response (hL false) (hL true), ?_⟩
    intro θ π hπ
    have hd := midpoint_distance (L false) (L true) π
    cases θ
    · rw [hd.1]; exact h π hπ
    · rw [hd.2]; exact h π hπ

/-- A randomized policy samples an action after the first observation. The transcript records
that action along with both observations. -/
def randomizedLaw (K : U → A → B → ℝ) (π : A → U → ℝ) (z : A × U × B) :=
  π z.1 z.2.1 * K z.2.1 z.1 z.2.2

private theorem randomized_distance (K L : U → A → B → ℝ) (π : A → U → ℝ)
    (hπ : ∀ a, IsProbDist (π a)) :
    tvDist (randomizedLaw K π) (randomizedLaw L π) =
      ∑ a, ∑ u, π a u * branch K L u a := by
  simp only [tvDist, randomizedLaw, Fintype.sum_prod_type, ← mul_sub, abs_mul,
    abs_of_nonneg ((hπ _).1 _), branch, Finset.mul_sum]
  exact Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun u _ =>
    Finset.sum_congr rfl fun b _ => by ring

/-- The same discrepancy bound holds for every randomized feedback policy with logged actions
exactly when it holds for every deterministic feedback policy. -/
theorem randomized_feedback_iff [Nonempty U] (K L : U → A → B → ℝ) (r : ℝ) :
    (∀ π : A → U → ℝ, (∀ a, IsProbDist (π a)) →
      tvDist (randomizedLaw K π) (randomizedLaw L π) ≤ r) ↔
    ∀ d : A → U, tvDist (policyLaw K d) (policyLaw L d) ≤ r := by
  classical
  constructor
  · intro h d
    let π (a : A) (u : U) : ℝ := if d a = u then 1 else 0
    have hp (a : A) : IsProbDist (π a) := by
      refine ⟨fun _ => by dsimp [π]; split <;> norm_num, ?_⟩
      simp [π]
    have ht := h π hp
    rw [randomized_distance K L π hp] at ht
    simpa [π, law_distance, ite_mul] using ht
  · intro h π hp
    choose d _ hd using fun a : A =>
      Finset.exists_mem_eq_sup' Finset.univ_nonempty (fun u => branch K L u a)
    rw [randomized_distance K L π hp]
    calc
      _ ≤ ∑ a, ∑ u, π a u * branch K L (d a) a := by
        refine Finset.sum_le_sum fun a _ => Finset.sum_le_sum fun u _ => ?_
        apply mul_le_mul_of_nonneg_left _ ((hp a).1 u)
        rw [← hd a]
        exact Finset.le_sup' (fun v : U => branch K L v a) (Finset.mem_univ u)
      _ = ∑ a, branch K L (d a) a := by
        simp only [← Finset.sum_mul, (hp _).2, one_mul]
      _ ≤ r := by simpa only [law_distance] using h d

section TriggeredReveal
variable {m : ℕ} [NeZero m]

/-- Announce a uniform first label. Report the binary state if the action names that label.
Every other action receives a fixed `false` response. -/
noncomputable def triggeredReveal (θ : Bool) (u a : Fin m) (b : Bool) : ℝ :=
  if b = (if u = a then θ else false) then (m : ℝ)⁻¹ else 0

private theorem triggered_response (θ : Bool) : IsResponse (triggeredReveal (m := m) θ) := by
  have hm : (0 : ℝ) < m := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne m)
  have hrow (u a : Fin m) : (∑ b, triggeredReveal θ u a b) = (m : ℝ)⁻¹ := by
    simp [triggeredReveal]
  constructor
  · intro u
    refine ⟨fun z => ?_, ?_⟩
    · change 0 ≤ triggeredReveal θ u z.1 z.2
      unfold triggeredReveal
      split <;> positivity
    · rw [Fintype.sum_prod_type]
      change (∑ a, ∑ b, triggeredReveal θ u a b) = 1
      simp only [hrow, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
      exact mul_inv_cancel₀ hm.ne'
  · intro u v a
    rw [hrow, hrow]

private theorem triggered_distance (π : Fin m → Fin m) :
    tvDist (policyLaw (triggeredReveal false) π) (policyLaw (triggeredReveal true) π) =
      ∑ a, if π a = a then (m : ℝ)⁻¹ else 0 := by
  have hm : (0 : ℝ) < m := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne m)
  rw [law_distance]
  refine Finset.sum_congr rfl fun a _ => ?_
  by_cases h : π a = a
  · simp [branch, triggeredReveal, h, abs_of_nonneg hm.le]
    ring
  · simp [branch, triggeredReveal, h]

/-- With a uniform first label from `m` possibilities, fixed actions require error `1/(2m)`,
while feedback requires error `1/2`. In each comparison one simulator is shared across both
states and every permitted experiment. -/
theorem matched_trigger_exact_deficiencies (r : ℝ) :
    ((∃ G : Fin m → Fin m → Bool → ℝ, IsResponse G ∧ ∀ (θ : Bool) (u : Fin m),
      tvDist (policyLaw G (fun _ => u)) (policyLaw (triggeredReveal θ) (fun _ => u)) ≤ r) ↔
      (2 * (m : ℝ))⁻¹ ≤ r) ∧
    ((∃ G : Fin m → Fin m → Bool → ℝ, IsResponse G ∧ ∀ (θ : Bool) (π : Fin m → Fin m),
      tvDist (policyLaw G π) (policyLaw (triggeredReveal θ) π) ≤ r) ↔ (1 / 2 : ℝ) ≤ r) := by
  have hm : (0 : ℝ) < m := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne m)
  have hfix (u : Fin m) : tvDist (policyLaw (triggeredReveal false) (fun _ => u))
      (policyLaw (triggeredReveal true) (fun _ => u)) = (m : ℝ)⁻¹ := by
    rw [triggered_distance]
    simp
  have hmatch : tvDist (policyLaw (triggeredReveal false) (id : Fin m → Fin m))
      (policyLaw (triggeredReveal true) id) = 1 := by
    rw [triggered_distance]
    simp [hm.ne']
  constructor
  · have he := binary_shared_simulator_iff (triggeredReveal (m := m)) triggered_response
      (Set.range (fun u : Fin m => fun _ : Fin m => u)) r
    simpa only [Set.forall_mem_range, hfix, forall_const, div_eq_mul_inv, mul_inv_rev] using he
  · have he := binary_shared_simulator_iff (triggeredReveal (m := m)) triggered_response Set.univ r
    simp only [Set.mem_univ, true_implies] at he
    rw [he]
    constructor
    · intro hall
      simpa [hmatch] using hall id
    · intro hr π
      have h := tvDist_le_one (policyLaw_isProb (triggered_response false) π)
        (policyLaw_isProb (triggered_response true) π)
      linarith

end TriggeredReveal

end FeedbackExperimentComparison

/-! ## Section 5: Controlled Experiment Comparison & Backward-Induction Duality -/

section ControlledExperimentComparison

section Comparison
variable {D I Z : Type*} [Fintype D] [Fintype I] [Fintype Z]

/-- Randomizing a plan once mixes its outcome laws with the same weights in every test. -/
def mixedLaw (K : D → I → Z → ℝ) (μ : D → ℝ) (i : I) (z : Z) :=
  ∑ d, μ d * K d i z

omit [Fintype I] in
/-- Mixing normalized plan rows with a probability law gives a normalized transcript. -/
theorem mixed_prob (K : D → I → Z → ℝ) (hK : ∀ d i, IsProbDist (K d i))
    {μ : D → ℝ} (hμ : IsProbDist μ) (i : I) : IsProbDist (mixedLaw K μ i) := by
  refine ⟨fun z => Finset.sum_nonneg fun d _ => mul_nonneg (hμ.1 d) ((hK d i).1 z), ?_⟩
  unfold mixedLaw
  rw [Finset.sum_comm]
  simpa only [← Finset.mul_sum, (hK _ i).2, mul_one] using hμ.2

private def planScore (P g : I → Z → ℝ) := ∑ i, ∑ z, P i z * g i z

private theorem planScore_mix (K : D → I → Z → ℝ) (μ : D → ℝ) (g : I → Z → ℝ) :
    planScore (mixedLaw K μ) g = ∑ d, μ d * planScore (K d) g := by
  unfold planScore mixedLaw
  simp only [Finset.sum_mul, Finset.mul_sum, mul_assoc]
  calc
    _ = ∑ i, ∑ d, ∑ z, μ d * (K d i z * g i z) :=
      Finset.sum_congr rfl fun i _ => Finset.sum_comm
    _ = _ := Finset.sum_comm

private noncomputable def eventGain (c : I × Finset Z → ℝ) (i : I) (z : Z) : ℝ := by
  classical exact ∑ T, if z ∈ T then c (i, T) else 0

private theorem event_score (P : I → Z → ℝ) (c : I × Finset Z → ℝ) :
    (∑ q : I × Finset Z, c q * ∑ z ∈ q.2, P q.1 z) = planScore P (eventGain c) := by
  classical
  rw [Fintype.sum_prod_type]
  unfold planScore eventGain
  refine Finset.sum_congr rfl fun i _ => ?_
  simp only [Finset.mul_sum]
  rw [Finset.sum_comm (s := (Finset.univ : Finset Z)) (t := (Finset.univ : Finset (Finset Z)))]
  refine Finset.sum_congr rfl fun T _ => ?_
  simp [mul_ite, mul_comm]

omit [Fintype I] in
private theorem event_osc [Nonempty Z] (c : I × Finset Z → ℝ) (i : I) :
    oscillation (eventGain c i) ≤ ∑ T, |c (i, T)| := by
  classical
  obtain ⟨top, _, ht⟩ := Finset.exists_mem_eq_sup' Finset.univ_nonempty (eventGain c i)
  obtain ⟨bot, _, hb⟩ := Finset.exists_mem_eq_inf' Finset.univ_nonempty (eventGain c i)
  rw [oscillation, ht, hb]
  unfold eventGain
  rw [← Finset.sum_sub_distrib]
  refine Finset.sum_le_sum fun T _ => ?_
  by_cases ht : top ∈ T <;> by_cases hb : bot ∈ T <;>
    simp [ht, hb, le_abs_self, neg_le_abs]

omit [Fintype I] [Fintype Z] in
private theorem event_mix (K : D → I → Z → ℝ) (μ : D → ℝ) (i : I) (T : Finset Z) :
    (∑ z ∈ T, mixedLaw K μ i z) = ∑ d, μ d * ∑ z ∈ T, K d i z := by
  unfold mixedLaw
  rw [Finset.sum_comm]
  simp only [Finset.mul_sum]

/-- All test-dependent payoffs characterize one common lottery over the available plans.
Each finite transcript TV allowance costs exactly its row's payoff oscillation. -/
theorem shared_plan_iff_payoffs [Nonempty D] [Nonempty Z]
    (K : D → I → Z → ℝ) (L : I → Z → ℝ) (hK : ∀ d i, IsProbDist (K d i))
    (hL : ∀ i, IsProbDist (L i)) (e : I → ℝ) (he : ∀ i, 0 ≤ e i) :
    (∃ μ : D → ℝ, IsProbDist μ ∧ ∀ i, tvDist (L i) (mixedLaw K μ i) ≤ e i) ↔
      ∀ g : I → Z → ℝ, ∃ d, (∑ i, ∑ z, L i z * g i z) ≤
        (∑ i, ∑ z, K d i z * g i z) + ∑ i, e i * oscillation (g i) := by
  classical
  constructor
  · rintro ⟨μ, hμ, hm⟩ g
    obtain ⟨d, _, hd⟩ := Finset.exists_max_image Finset.univ (fun d => planScore (K d) g) Finset.univ_nonempty
    have hs (i : I) : (∑ z, L i z * g i z) ≤
        (∑ z, mixedLaw K μ i z * g i z) + e i * oscillation (g i) := by
      let z := Classical.choice (inferInstance : Nonempty Z)
      have hn : 0 ≤ oscillation (g i) := sub_nonneg.mpr
        ((Finset.inf'_le (g i) (Finset.mem_univ z)).trans (Finset.le_sup' (g i) (Finset.mem_univ z)))
      exact (row_payoff_le (hL i) (mixed_prob K hK hμ i) (g i)).trans
        (add_le_add le_rfl (mul_le_mul_of_nonneg_right (hm i) hn))
    have hh := Finset.sum_le_sum (s := Finset.univ) fun i _ => hs i
    rw [Finset.sum_add_distrib] at hh
    refine ⟨d, hh.trans (add_le_add ?_ le_rfl)⟩
    change planScore (mixedLaw K μ) g ≤ planScore (K d) g
    rw [planScore_mix]
    calc
      _ ≤ ∑ j, μ j * planScore (K d) g := Finset.sum_le_sum fun j _ =>
        mul_le_mul_of_nonneg_left (hd j (Finset.mem_univ j)) (hμ.1 j)
      _ = _ := by rw [← Finset.sum_mul, hμ.2, one_mul]
  · intro hall
    let A (d : D) (q : I × Finset Z) := ∑ z ∈ q.2, K d q.1 z
    let obs (q : I × Finset Z) := ∑ z ∈ q.2, L q.1 z
    have htests (c : I × Finset Z → ℝ) : ∃ d, (∑ q, c q * obs q) ≤
        (∑ q, c q * A d q) + ∑ q, |c q| * e q.1 := by
      obtain ⟨d, hd⟩ := hall (eventGain c)
      refine ⟨d, ?_⟩
      unfold obs A
      rw [event_score, event_score]
      change planScore L (eventGain c) ≤ planScore (K d) (eventGain c) + _ at hd
      refine hd.trans (add_le_add le_rfl ?_)
      rw [Fintype.sum_prod_type]
      refine Finset.sum_le_sum fun i _ => ?_
      simpa only [mul_comm (e i), Finset.sum_mul] using
        mul_le_mul_of_nonneg_left (event_osc c i) (he i)
    obtain ⟨μ, hμ, hfit⟩ := (feasible_iff_all_payoffs A obs (fun q => e q.1)
      (fun q => he q.1)).mpr htests
    refine ⟨μ, hμ, fun i => ?_⟩
    obtain ⟨T, ht⟩ := tv_attaining_event (L i) (mixedLaw K μ i) (hL i) (mixed_prob K hK hμ i)
    rw [ht, event_mix]
    exact (le_abs_self _).trans (hfit (i, T))

end Comparison

section Control
open scoped Classical
variable {X S T A B U V I : Type*} [Fintype S] [Fintype T] [Fintype A] [Fintype B]
variable [Fintype U] [Fintype V] [Fintype I]

/-- After the first private source signal, first report a public label. After the tester's
action, choose a source input. Only after the final source signal produce the last report. -/
abbrev Plan (S A U V T B : Type*) := (S → A) × (S → U → V) × (S → U → T → B)

/-- The law of the reported observations when the source and tester follow one pure plan. -/
noncomputable def simulatedLaw (K : V → S → T → ℝ) (d : Plan S A U V T B) (π : A → U) :
    A × B → ℝ :=
  viewLaw (fun w : S × T => (d.1 w.1, d.2.2 w.1 (π (d.1 w.1)) w.2))
    (policyLaw K (fun s => d.2.1 s (π (d.1 s))))

omit [Fintype U] [Fintype V] in
/-- Selecting the source question after the first observation preserves normalization. -/
theorem simulated_prob [Nonempty V] {K : V → S → T → ℝ} (hK : IsResponse K)
    (d : Plan S A U V T B) (π : A → U) : IsProbDist (simulatedLaw K d π) :=
  viewLaw_prob _ _ (policyLaw_isProb hK _)

/-- A common randomized controller meets every selected state and tester's transcript budget
exactly when every joint payoff can be served to that accuracy by one deterministic plan. -/
theorem controlled_iff_payoffs [Nonempty A] [Nonempty B] [Nonempty U] [Nonempty V]
    (K : X → V → S → T → ℝ) (L : X → U → A → B → ℝ)
    (hK : ∀ x, IsResponse (K x)) (hL : ∀ x, IsResponse (L x))
    (state : I → X) (tester : I → A → U) (e : I → ℝ) (he : ∀ i, 0 ≤ e i) :
    (∃ μ : Plan S A U V T B → ℝ, IsProbDist μ ∧ ∀ i,
      tvDist (policyLaw (L (state i)) (tester i))
        (mixedLaw (fun d j => simulatedLaw (K (state j)) d (tester j)) μ i) ≤ e i) ↔
    ∀ g : I → A × B → ℝ, ∃ d : Plan S A U V T B,
      (∑ i, ∑ z, policyLaw (L (state i)) (tester i) z * g i z) ≤
        (∑ i, ∑ z, simulatedLaw (K (state i)) d (tester i) z * g i z) +
          ∑ i, e i * oscillation (g i) :=
  shared_plan_iff_payoffs _ _ (fun d i => simulated_prob (hK (state i)) d (tester i))
    (fun i => policyLaw_isProb (hL (state i)) (tester i)) e he

/-- The value of a controlled decision problem evaluated backwards in information order. -/
noncomputable def backwardValue [Nonempty A] [Nonempty V] [Nonempty B]
    (R : S → A → U → V → T → B → ℝ) : ℝ :=
  ∑ s, Finset.univ.sup' Finset.univ_nonempty fun a => ∑ u,
    Finset.univ.sup' Finset.univ_nonempty fun v => ∑ t,
      Finset.univ.sup' Finset.univ_nonempty (R s a u v t)

/-- Backward induction attains the optimal score, and its choices form a causal plan. -/
theorem backward_induction [Nonempty A] [Nonempty V] [Nonempty B]
    (R : S → A → U → V → T → B → ℝ) :
    IsGreatest {r : ℝ | ∃ d : Plan S A U V T B,
      r = ∑ s, ∑ u, ∑ t, R s (d.1 s) u (d.2.1 s u) t (d.2.2 s u t)} (backwardValue R) := by
  let inner (s : S) (a : A) (u : U) (v : V) (t : T) :=
    Finset.univ.sup' Finset.univ_nonempty (R s a u v t)
  let middle (s : S) (a : A) (u : U) :=
    Finset.univ.sup' Finset.univ_nonempty fun v => ∑ t, inner s a u v t
  choose b _ hb using fun (s : S) (a : A) (u : U) (v : V) (t : T) =>
    Finset.exists_mem_eq_sup' Finset.univ_nonempty (R s a u v t)
  choose v _ hv using fun (s : S) (a : A) (u : U) =>
    Finset.exists_mem_eq_sup' Finset.univ_nonempty (fun v => ∑ t, inner s a u v t)
  choose a _ ha using fun (s : S) =>
    Finset.exists_mem_eq_sup' Finset.univ_nonempty (fun a => ∑ u, middle s a u)
  constructor
  · refine ⟨(a, fun s u => v s (a s) u, fun s u t => b s (a s) u (v s (a s) u) t), ?_⟩
    change (∑ s, Finset.univ.sup' Finset.univ_nonempty (fun z => ∑ u, middle s z u)) = _
    refine Finset.sum_congr rfl fun s _ => ?_
    rw [ha s]
    refine Finset.sum_congr rfl fun u _ => ?_
    unfold middle
    rw [hv s (a s) u]
    exact Finset.sum_congr rfl fun t _ => hb s (a s) u (v s (a s) u) t
  · rintro r ⟨d, rfl⟩
    refine Finset.sum_le_sum fun s _ => ?_
    apply le_trans _ (Finset.le_sup' (fun a => ∑ u, middle s a u) (Finset.mem_univ (d.1 s)))
    refine Finset.sum_le_sum fun u _ => ?_
    apply le_trans _ (Finset.le_sup' (fun v => ∑ t, inner s (d.1 s) u v t) (Finset.mem_univ (d.2.1 s u)))
    exact Finset.sum_le_sum fun t _ =>
      Finset.le_sup' (R s (d.1 s) u (d.2.1 s u) t) (Finset.mem_univ (d.2.2 s u t))

omit [Fintype S] [Fintype A] [Fintype U] [Fintype V] [Fintype T] [Fintype B] in
/-- The expectation of a payoff after recording an observation equals its pullback expectation. -/
theorem view_payoff {W Z : Type*} [Fintype W] [Fintype Z] [DecidableEq Z]
    (f : W → Z) (p : W → ℝ) (g : Z → ℝ) :
    (∑ z, viewLaw f p z * g z) = ∑ w, p w * g (f w) := by
  simp only [viewLaw, Finset.sum_mul]
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun w _ => by simp [ite_mul]

private theorem group_actions (F : S → U → T → I → ℝ) (pick : S → I → U) :
    (∑ i, ∑ s, ∑ t, F s (pick s i) t i) =
      ∑ s, ∑ u, ∑ t, ∑ i, if pick s i = u then F s u t i else 0 := by
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun s _ => ?_
  let q (i : I) (u : U) (t : T) := if pick s i = u then F s u t i else 0
  calc
    _ = ∑ i, ∑ t, ∑ u, q i u t := by simp [q]
    _ = ∑ i, ∑ u, ∑ t, q i u t := Finset.sum_congr rfl fun i _ => Finset.sum_comm
    _ = ∑ u, ∑ i, ∑ t, q i u t := Finset.sum_comm
    _ = _ := Finset.sum_congr rfl fun u _ => Finset.sum_comm

/-- The payoff contribution from states and testers that select this particular public action
after the proposed first report. The source kernel supplies the correct action-specific mass. -/
noncomputable def branchPayoff (K : X → V → S → T → ℝ) (state : I → X)
    (tester : I → A → U) (g : I → A × B → ℝ) (s : S) (a : A) (u : U) (v : V) (t : T) (b : B) :=
  ∑ i, if tester i a = u then K (state i) v s t * g i (a, b) else 0

omit [Fintype V] in
private theorem pure_score (K : X → V → S → T → ℝ) (state : I → X) (tester : I → A → U)
    (g : I → A × B → ℝ) (d : Plan S A U V T B) :
    (∑ i, ∑ z, simulatedLaw (K (state i)) d (tester i) z * g i z) =
      ∑ s, ∑ u, ∑ t, branchPayoff K state tester g s (d.1 s) u (d.2.1 s u) t (d.2.2 s u t) := by
  unfold simulatedLaw
  calc
    _ = ∑ i, ∑ w : S × T, policyLaw (K (state i)) (fun s => d.2.1 s (tester i (d.1 s))) w *
        g i (d.1 w.1, d.2.2 w.1 (tester i (d.1 w.1)) w.2) :=
      Finset.sum_congr rfl fun i _ => view_payoff _ _ _
    _ = _ := ?_
  simp only [Fintype.sum_prod_type, policyLaw, branchPayoff]
  exact group_actions (fun s u t i => K (state i) (d.2.1 s u) s t * g i (d.1 s, d.2.2 s u t))
    (fun s i => tester i (d.1 s))

/-- **Controlled Experiment Backward-Induction Criterion:**
A controlled source can simulate the target for the entire test suite precisely when
every payoff passes its backward-induction value plus the specified TV allowance. -/
theorem controlled_iff_backward_value [Nonempty A] [Nonempty B] [Nonempty U] [Nonempty V]
    (K : X → V → S → T → ℝ) (L : X → U → A → B → ℝ)
    (hK : ∀ x, IsResponse (K x)) (hL : ∀ x, IsResponse (L x))
    (state : I → X) (tester : I → A → U) (e : I → ℝ) (he : ∀ i, 0 ≤ e i) :
    (∃ μ : Plan S A U V T B → ℝ, IsProbDist μ ∧ ∀ i,
      tvDist (policyLaw (L (state i)) (tester i))
        (mixedLaw (fun d j => simulatedLaw (K (state j)) d (tester j)) μ i) ≤ e i) ↔
    ∀ g : I → A × B → ℝ, (∑ i, ∑ z, policyLaw (L (state i)) (tester i) z * g i z) ≤
        backwardValue (branchPayoff K state tester g) + ∑ i, e i * oscillation (g i) := by
  rw [controlled_iff_payoffs K L hK hL state tester e he]
  apply forall_congr'
  intro g
  have best := backward_induction (branchPayoff K state tester g)
  constructor
  · rintro ⟨d, hd⟩
    rw [pure_score] at hd
    exact hd.trans (add_le_add (best.2 ⟨d, rfl⟩) le_rfl)
  · intro h
    obtain ⟨d, hd⟩ := best.1
    exact ⟨d, by rwa [pure_score, ← hd]⟩

end Control

end ControlledExperimentComparison

/-! ## Section 6: Selective-Reveal Shared vs. Per-Tester Simulator Radii -/

section SelectiveRevealComparison

variable {m : ℕ}

/-- One private erasure indicator, one source query and one returned bit. -/
abbrev RevealPlan (m : ℕ) := Plan Bool (Fin m) (Fin m) (Fin m) Bool Bool

/-- Output label and returned bit conditional on the private flag of a pure plan. -/
def planTranscript (d : RevealPlan m) (x : Fin m → Bool) (π : Fin m → Fin m)
    (s : Bool) : Fin m × Bool :=
  (d.1 s, d.2.2 s (π (d.1 s)) (if s then x (d.2.1 s (π (d.1 s))) else false))

/-- Transcript under one pure causal plan. Its coin indicates whether a query can reveal a bit. -/
noncomputable def planLaw (t : ℝ) (d : RevealPlan m) (x : Fin m → Bool)
    (π : Fin m → Fin m) (z : Fin m × Bool) : ℝ :=
  ∑ s : Bool, if planTranscript d x π s = z then (if s then t else 1 - t) else 0

/-- Fixed-action source law: a private flag tells whether its chosen query can return a bit. -/
noncomputable def selectiveSource (t : ℝ) (x : Fin m → Bool) (v : Fin m) (s b : Bool) : ℝ :=
  if b = (if s then x v else false) then (if s then t else 1 - t) else 0

/-- Each query has a proper joint law and the first flag is independent of that query. -/
theorem selectiveSource_response (t : ℝ) (ht : 0 ≤ t) (ht' : t ≤ 1) (x : Fin m → Bool) :
    IsResponse (selectiveSource t x) := by
  have hr (v : Fin m) (s : Bool) : (∑ b, selectiveSource t x v s b) = (if s then t else 1 - t) := by
    simp [selectiveSource]
  constructor
  · intro v
    refine ⟨fun z => ?_, ?_⟩
    · change 0 ≤ selectiveSource t x v z.1 z.2
      unfold selectiveSource
      split_ifs <;> linarith
    · rw [Fintype.sum_prod_type]
      change (∑ s, ∑ b, selectiveSource t x v s b) = 1
      simp only [hr]
      simp
  · intro u v a
    rw [hr, hr]

/-- The explicit two-outcome formula is the general controlled simulator on this source. -/
theorem planLaw_eq_simulated (t : ℝ) (d : RevealPlan m) (x : Fin m → Bool)
    (π : Fin m → Fin m) : planLaw t d x π = simulatedLaw (selectiveSource t x) d π := by
  funext z
  unfold planLaw simulatedLaw viewLaw
  rw [Fintype.sum_prod_type]
  refine Finset.sum_congr rfl fun s _ => ?_
  have point (b₀ : Bool) (w : ℝ) (f : Bool → Fin m × Bool) :
      (if f b₀ = z then w else 0) =
        ∑ b : Bool, if f b = z then (if b = b₀ then w else 0) else 0 := by
    cases b₀ <;> by_cases hf : f false = z <;> by_cases ht : f true = z <;> simp [hf, ht]
  have row (s b : Bool) : policyLaw (selectiveSource t x) (fun s => d.2.1 s (π (d.1 s))) (s, b) =
      (if b = (if s then x (d.2.1 s (π (d.1 s))) else false) then
        (if s then t else 1 - t) else 0) := by
    unfold policyLaw selectiveSource
    rfl
  simp only [row, planTranscript]
  exact point _ _ (fun b => (d.1 s, d.2.2 s (π (d.1 s)) b))

/-- A uniform label whose bit is disclosed when the tester chooses that label. -/
noncomputable def selectiveTarget (x : Fin m → Bool) (π : Fin m → Fin m) (z : Fin m × Bool) : ℝ :=
  if z.2 = (if π z.1 = z.1 then x z.1 else false) then (m : ℝ)⁻¹ else 0

/-- The same privately randomized plan is used for every state and every tester. -/
noncomputable def simulation (t : ℝ) (μ : RevealPlan m → ℝ) (x : Fin m → Bool)
    (π : Fin m → Fin m) (z : Fin m × Bool) := ∑ d, μ d * planLaw t d x π z

/-- Every mixed simulator is the weighted sum of the informative and erased branch laws. -/
theorem simulation_split (t : ℝ) (μ : RevealPlan m → ℝ) (x : Fin m → Bool)
    (π : Fin m → Fin m) (z : Fin m × Bool) :
    simulation t μ x π z = t * viewLaw (fun d => planTranscript d x π true) μ z +
      (1 - t) * viewLaw (fun d => planTranscript d x π false) μ z := by
  unfold simulation planLaw viewLaw
  simp only [Fintype.sum_bool, Bool.false_eq_true, if_false, if_true, Finset.mul_sum,
    ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun d _ => ?_
  split_ifs <;> ring

private theorem source_contraction (t : ℝ) (ht : 0 ≤ t) (μ : RevealPlan m → ℝ)
    (hμ : IsProbDist μ) (π : Fin m → Fin m) (x y : Fin m → Bool) :
    tvDist (simulation t μ x π) (simulation t μ y π) ≤ t := by
  let P := viewLaw (fun d => planTranscript d x π true) μ
  let Q := viewLaw (fun d => planTranscript d y π true) μ
  have hc := tvDist_le_one (viewLaw_prob (fun d => planTranscript d x π true) μ hμ)
    (viewLaw_prob (fun d => planTranscript d y π true) μ hμ)
  change tvDist P Q ≤ 1 at hc
  have eq (z : Fin m × Bool) : simulation t μ x π z - simulation t μ y π z = t * (P z - Q z) := by
    rw [simulation_split, simulation_split]
    change t * P z + _ - (t * Q z + _) = _
    simp only [planTranscript, Bool.false_eq_true, if_false]
    ring
  calc
    _ = t * tvDist P Q := by
      simp only [tvDist, eq, abs_mul, abs_of_nonneg ht, ← Finset.mul_sum]
      ring
    _ ≤ t := by simpa using mul_le_mul_of_nonneg_left hc ht

private theorem end_separation [NeZero m] (π : Fin m → Fin m) :
    tvDist (selectiveTarget (fun _ => false) π) (selectiveTarget (fun _ => true) π) =
      ∑ a, if π a = a then (m : ℝ)⁻¹ else 0 := by
  have hm : (0 : ℝ) < m := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne m)
  simp only [tvDist, Fintype.sum_prod_type, Finset.mul_sum]
  refine Finset.sum_congr rfl fun a _ => ?_
  by_cases h : π a = a <;> simp [selectiveTarget, h, abs_of_nonneg hm.le]
  ring

private theorem two_extremes [NeZero m] (t r : ℝ) (ht : 0 ≤ t) (μ : RevealPlan m → ℝ)
    (hμ : IsProbDist μ) (π : Fin m → Fin m)
    (h : ∀ x, tvDist (selectiveTarget x π) (simulation t μ x π) ≤ r) :
    (∑ a, if π a = a then (m : ℝ)⁻¹ else 0) ≤ 2 * r + t := by
  let x : Fin m → Bool := fun _ => false
  let y : Fin m → Bool := fun _ => true
  have hy := h y
  rw [tvDist_symm] at hy
  have hxy := tvDist_triangle (selectiveTarget x π) (simulation t μ x π) (selectiveTarget y π)
  have hyx := tvDist_triangle (simulation t μ x π) (simulation t μ y π) (selectiveTarget y π)
  rw [← end_separation]
  change tvDist (selectiveTarget x π) (selectiveTarget y π) ≤ _
  linarith [h x, source_contraction t ht μ hμ π x y]

private theorem sim_fixed_branch (t : ℝ) (μ : RevealPlan m → ℝ) (x : Fin m → Bool)
    (π : Fin m → Fin m) (z : Fin m × Bool) :
    simulation t μ x π z = simulation t μ x (fun _ => π z.1) z := by
  unfold simulation
  refine Finset.sum_congr rfl fun d _ => congrArg (μ d * ·) ?_
  unfold planLaw
  refine Finset.sum_congr rfl fun s _ => ?_
  by_cases ha : d.1 s = z.1
  · simp [planTranscript, ha]
  · simp [planTranscript, Prod.ext_iff, ha]

private theorem fixed_forces_feedback (t r : ℝ) (μ : RevealPlan m → ℝ) (x : Fin m → Bool)
    (h : ∀ u, tvDist (selectiveTarget x (fun _ => u)) (simulation t μ x (fun _ => u)) ≤ r)
    (π : Fin m → Fin m) : tvDist (selectiveTarget x π) (simulation t μ x π) ≤ m * r := by
  let K (u a : Fin m) (b : Bool) := selectiveTarget x (fun _ => u) (a, b)
  let L (u a : Fin m) (b : Bool) := simulation t μ x (fun _ => u) (a, b)
  have hsim (p : Fin m → Fin m) : policyLaw L p = simulation t μ x p := by
    funext z
    exact (sim_fixed_branch t μ x p z).symm
  have htarget (p : Fin m → Fin m) : policyLaw K p = selectiveTarget x p := rfl
  have hh := open_loop_feedback_price K L r (fun u => by rw [hsim, htarget]; exact h u) π
  simpa only [htarget, hsim, Fintype.card_fin, min_self] using hh

private abbrev Seed (m : ℕ) := Fin m × Fin m × Bool

private def selectSeed (w : Seed m) : RevealPlan m :=
  (fun s => if s then w.1 else w.2.1, fun _ u => u,
   fun s u b => if u = (if s then w.1 else w.2.1) then (if s then b else w.2.2) else false)

private noncomputable def seedLaw (P Q : Fin m → ℝ) (w : Seed m) : ℝ := P w.1 * (Q w.2.1 / 2)

private theorem seed_prob {P Q : Fin m → ℝ} (hP : IsProbDist P) (hQ : IsProbDist Q) :
    IsProbDist (seedLaw P Q) := by
  refine ⟨fun z => mul_nonneg (hP.1 _) (by exact div_nonneg (hQ.1 _) (by norm_num)), ?_⟩
  simp [seedLaw, Fintype.sum_prod_type, ← Finset.mul_sum, ← Finset.sum_div, hP.2, hQ.2]

section SelectiveChosen
open scoped Classical

private noncomputable def chosen (P Q : Fin m → ℝ) : RevealPlan m → ℝ :=
  viewLaw selectSeed (seedLaw P Q)

private theorem chosen_prob {P Q : Fin m → ℝ} (hP : IsProbDist P) (hQ : IsProbDist Q) :
    IsProbDist (chosen P Q) := viewLaw_prob _ _ (seed_prob hP hQ)

private theorem split_selected {P Q : Fin m → ℝ} (hP : IsProbDist P) (hQ : IsProbDist Q)
    (F : Fin m → ℝ) (G : Fin m → Bool → ℝ) :
    (∑ w : Seed m, seedLaw P Q w * (F w.1 + G w.2.1 w.2.2)) =
      (∑ a, P a * F a) + ∑ a, (Q a / 2) * (G a false + G a true) := by
  calc
    _ = (∑ w : Seed m, seedLaw P Q w * F w.1) + ∑ w : Seed m, seedLaw P Q w * G w.2.1 w.2.2 := by
      rw [← Finset.sum_add_distrib]
      exact Finset.sum_congr rfl fun w _ => mul_add _ _ _
    _ = _ := by
      congr 1
      · simp only [Fintype.sum_prod_type, seedLaw, Fintype.sum_bool]
        refine Finset.sum_congr rfl fun a _ => ?_
        calc
          _ = ∑ j : Fin m, (P a * F a) * Q j := Finset.sum_congr rfl fun j _ => by ring
          _ = _ := by rw [← Finset.mul_sum, hQ.2, mul_one]
      · simp only [Fintype.sum_prod_type, seedLaw, Fintype.sum_bool]
        calc
          _ = ∑ a, P a * ∑ j, Q j / 2 * (G j false + G j true) := by
            refine Finset.sum_congr rfl fun a _ => ?_
            rw [Finset.mul_sum]
            exact Finset.sum_congr rfl fun j _ => by ring
          _ = _ := by rw [← Finset.sum_mul, hP.2, one_mul]

private theorem selected_cell {P Q : Fin m → ℝ} (hP : IsProbDist P) (hQ : IsProbDist Q)
    (t : ℝ) (x : Fin m → Bool) (π : Fin m → Fin m) (a : Fin m) (b : Bool) :
    simulation t (chosen P Q) x π (a, b) =
      (if b = (if π a = a then x a else false) then t * P a else 0) +
      (if π a = a then (1 - t) * Q a / 2 else if b = false then (1 - t) * Q a else 0) := by
  let F (j : Fin m) : ℝ := if j = a then
    (if b = (if π j = j then x j else false) then t else 0) else 0
  let G (j : Fin m) (g : Bool) : ℝ := if j = a then
    (if b = (if π j = j then g else false) then 1 - t else 0) else 0
  have atom (j : Fin m) (c : Bool) (v : ℝ) :
      (if (j, c) = (a, b) then v else 0) = if j = a then (if b = c then v else 0) else 0 := by
    by_cases hj : j = a
    · subst j
      by_cases hb : b = c
      · subst c; simp
      · simp [hb, Ne.symm hb]
    · simp [Prod.ext_iff, hj]
  have hpure (w : Seed m) : planLaw t (selectSeed w) x π (a, b) = F w.1 + G w.2.1 w.2.2 := by
    simp only [planLaw, Fintype.sum_bool, planTranscript, selectSeed, F, G, Bool.false_eq_true,
      if_false, if_true, atom]
    by_cases h : π w.1 = w.1 <;> simp [h]
  unfold simulation chosen
  rw [view_payoff]
  simp only [hpure]
  rw [split_selected hP hQ F G]
  have sumF : (∑ j, P j * F j) = P a * F a :=
    Finset.sum_eq_single a (fun j _ hj => by simp [F, hj]) (by simp)
  have sumG : (∑ j, Q j / 2 * (G j false + G j true)) = Q a / 2 * (G a false + G a true) :=
    Finset.sum_eq_single a (fun j _ hj => by simp [G, hj]) (by simp)
  rw [sumF, sumG]
  by_cases h : π a = a <;> cases b <;> cases k : x a <;> simp [F, G, h, k] <;> ring

/-- A common simulator can choose a different label distribution on each private branch.
On an erased matching label it returns a fair guess. -/
theorem exists_simulation_with_rows {P Q : Fin m → ℝ} (hP : IsProbDist P) (hQ : IsProbDist Q)
    (t : ℝ) : ∃ μ : RevealPlan m → ℝ, IsProbDist μ ∧ ∀ x π a b,
      simulation t μ x π (a, b) =
        (if b = (if π a = a then x a else false) then t * P a else 0) +
        (if π a = a then (1 - t) * Q a / 2 else if b = false then (1 - t) * Q a else 0) :=
  ⟨chosen P Q, chosen_prob hP hQ, selected_cell hP hQ t⟩

private theorem selected_error {P Q : Fin m → ℝ} (hP : IsProbDist P) (hQ : IsProbDist Q)
    (t : ℝ) (ht' : t ≤ 1) (hu : ∀ a, t * P a + (1 - t) * Q a = (m : ℝ)⁻¹)
    (x : Fin m → Bool) (π : Fin m → Fin m) :
    tvDist (selectiveTarget x π) (simulation t (chosen P Q) x π) =
      ∑ a, if π a = a then (1 - t) * Q a / 2 else 0 := by
  simp only [tvDist, Fintype.sum_prod_type, Finset.mul_sum]
  refine Finset.sum_congr rfl fun a _ => ?_
  have hn : 0 ≤ (1 - t) * Q a := mul_nonneg (sub_nonneg.mpr ht') (hQ.1 a)
  have hhalf : (m : ℝ)⁻¹ - (t * P a + (1 - t) * Q a / 2) = (1 - t) * Q a / 2 := by linarith [hu a]
  by_cases h : π a = a <;> cases k : x a <;>
    simp [selected_cell hP hQ, selectiveTarget, h, k, hhalf, hu a,
      abs_of_nonneg (div_nonneg hn (by norm_num : (0 : ℝ) ≤ 2))] <;> ring

private theorem uniform_prob [NeZero m] : IsProbDist (fun _ : Fin m => (m : ℝ)⁻¹) := by
  have hm : (m : ℝ) ≠ 0 := by exact_mod_cast NeZero.ne m
  exact ⟨fun _ => inv_nonneg.mpr (Nat.cast_nonneg m), by simp [hm]⟩

private theorem shared_upper [NeZero m] (t : ℝ) (ht' : t ≤ 1) :
    ∃ μ : RevealPlan m → ℝ, IsProbDist μ ∧ ∀ x π,
      tvDist (selectiveTarget x π) (simulation t μ x π) =
      ∑ a, if π a = a then (1 - t) * (m : ℝ)⁻¹ / 2 else 0 := by
  let U := fun _ : Fin m => (m : ℝ)⁻¹
  have hp : IsProbDist U := uniform_prob
  exact ⟨chosen U U, chosen_prob hp hp, fun x π => selected_error hp hp t ht' (fun _ => by dsimp [U]; ring) x π⟩

/-- One common simulator for all fixed testers pays the erased fraction divided by twice the
number of labels, uniformly over all hidden bit vectors. -/
theorem shared_fixed_radius [NeZero m] (t r : ℝ) (ht : 0 ≤ t) (ht' : t ≤ 1) :
    (∃ μ : RevealPlan m → ℝ, IsProbDist μ ∧ ∀ x u,
      tvDist (selectiveTarget x (fun _ => u)) (simulation t μ x (fun _ => u)) ≤ r) ↔
      (1 - t) / (2 * (m : ℝ)) ≤ r := by
  have hm : (0 : ℝ) < m := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne m)
  constructor
  · rintro ⟨μ, hμ, hfit⟩
    have h := two_extremes t (m * r) ht μ hμ id
      (fun x => fixed_forces_feedback t r μ x (hfit x) id)
    simp [hm.ne'] at h
    apply (div_le_iff₀ (by positivity)).mpr
    linarith
  · intro hr
    obtain ⟨μ, hμ, hfit⟩ := shared_upper (m := m) t ht'
    refine ⟨μ, hμ, fun x u => ?_⟩
    rw [hfit]
    simpa [div_eq_mul_inv, mul_comm, mul_left_comm, mul_assoc] using hr

/-- A common simulator facing arbitrary feedback pays half the erased fraction. -/
theorem shared_feedback_radius [NeZero m] (t r : ℝ) (ht : 0 ≤ t) (ht' : t ≤ 1) :
    (∃ μ : RevealPlan m → ℝ, IsProbDist μ ∧ ∀ x π,
      tvDist (selectiveTarget x π) (simulation t μ x π) ≤ r) ↔ (1 - t) / 2 ≤ r := by
  have hm : (0 : ℝ) < m := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne m)
  constructor
  · rintro ⟨μ, hμ, hfit⟩
    have h := two_extremes t r ht μ hμ id (fun x => hfit x id)
    simp [hm.ne'] at h
    linarith
  · intro hr
    obtain ⟨μ, hμ, hfit⟩ := shared_upper (m := m) t ht'
    refine ⟨μ, hμ, fun x π => ?_⟩
    rw [hfit]
    calc
      _ ≤ ∑ _a : Fin m, (1 - t) * (m : ℝ)⁻¹ / 2 := Finset.sum_le_sum fun a _ => by
        split <;> first | exact le_rfl | positivity
      _ = (1 - t) / 2 := by simp; field_simp
      _ ≤ r := hr

private theorem two_level_sum (u : Fin m) (a b : ℝ) :
    (∑ j : Fin m, if j = u then a else b) = a + ((m : ℝ) - 1) * b := by
  calc
    _ = ∑ j : Fin m, ((if j = u then a - b else 0) + b) := by
      apply Finset.sum_congr rfl
      intro j _
      split_ifs <;> ring
    _ = _ := by simp [Finset.sum_add_distrib]; ring

private theorem preferential_rows (hm : 2 ≤ m) (t : ℝ) (ht : 0 ≤ t) (ht' : t ≤ 1) (u : Fin m) :
    ∃ P Q : Fin m → ℝ, IsProbDist P ∧ IsProbDist Q ∧
      (∀ a, t * P a + (1 - t) * Q a = (m : ℝ)⁻¹) ∧
      (1 - t) * Q u = max 0 ((m : ℝ)⁻¹ - t) := by
  letI : NeZero m := ⟨by omega⟩
  have hm' : (1 : ℝ) < m := by exact_mod_cast (show 1 < m by omega)
  let q := (m : ℝ)⁻¹
  have hq : 0 ≤ q := inv_nonneg.mpr (Nat.cast_nonneg m)
  have hmpos : (0 : ℝ) < m := by linarith
  have hmq : (m : ℝ) * q = 1 := mul_inv_cancel₀ hmpos.ne'
  let c := min t q
  let k := (t - c) / ((m : ℝ) - 1)
  let T (j : Fin m) := if j = u then c else k
  have hden : 0 < (m : ℝ) - 1 := by linarith
  have hc₀ : 0 ≤ c := le_min ht hq
  have hct : c ≤ t := min_le_left _ _
  have hcq : c ≤ q := min_le_right _ _
  have hkq : k ≤ q := by
    apply (div_le_iff₀ hden).mpr
    by_cases h : t ≤ q
    · simp only [c, min_eq_left h, sub_self]
      positivity
    · have hc : c = q := min_eq_right (le_of_not_ge h)
      rw [hc]
      nlinarith
  have hT (j : Fin m) : 0 ≤ T j ∧ T j ≤ q := by
    by_cases h : j = u
    · simp [T, h, hc₀, hcq]
    · exact by simpa [T, h] using And.intro (div_nonneg (sub_nonneg.mpr hct) hden.le) hkq
  have hsum : ∑ j, T j = t := by
    rw [show (∑ j, T j) = c + ((m : ℝ) - 1) * k from two_level_sum u c k]
    dsimp [k]
    field_simp
    ring
  let J (z : Bool × Fin m) : ℝ := if z.1 then T z.2 else q - T z.2
  have row (s : Bool) : fstMarginal J s = (if s then t else 1 - t) := by
    cases s <;> simp [fstMarginal, J, hsum, Finset.sum_sub_distrib, hmq]
  have hJ : IsProbDist J := by
    constructor
    · rintro ⟨s, j⟩
      cases s <;> simp [J, (hT j).1, sub_nonneg.mpr (hT j).2]
    · rw [Fintype.sum_prod_type]
      change (∑ s, fstMarginal J s) = 1
      simp [row]
  let P := sndConditional J true
  let Q := sndConditional J false
  have hP (j : Fin m) : t * P j = T j := by
    simpa [P, row, J] using fstMarginal_mul_sndConditional hJ true j
  have hQ (j : Fin m) : (1 - t) * Q j = q - T j := by
    simpa [Q, row, J] using fstMarginal_mul_sndConditional hJ false j
  refine ⟨P, Q, sndConditional_prob hJ true, sndConditional_prob hJ false, fun j => ?_, ?_⟩
  · rw [hP, hQ]
    dsimp [q]
    ring
  · rw [hQ]
    simp only [T, if_true]
    change q - min t q = max 0 (q - t)
    by_cases h : t ≤ q
    · simp [min_eq_left h, max_eq_right (sub_nonneg.mpr h)]
    · simp [min_eq_right (le_of_not_ge h), max_eq_left (sub_nonpos.mpr (le_of_not_ge h))]

/-- If the simulator is allowed to depend on the fixed tester, it can arrange that as many
matching labels as possible arise on informative trials. This gives the exact smaller cost. -/
theorem separate_fixed_radius (hm : 2 ≤ m) (t r : ℝ) (ht : 0 ≤ t) (ht' : t ≤ 1) (u : Fin m) :
    (∃ μ : RevealPlan m → ℝ, IsProbDist μ ∧ ∀ x,
      tvDist (selectiveTarget x (fun _ => u)) (simulation t μ x (fun _ => u)) ≤ r) ↔
      max 0 ((m : ℝ)⁻¹ - t) / 2 ≤ r := by
  letI : NeZero m := ⟨by omega⟩
  constructor
  · rintro ⟨μ, hμ, hfit⟩
    have h := two_extremes t r ht μ hμ (fun _ => u) hfit
    simp at h
    have hn := (tvDist_nonneg _ _).trans (hfit (fun _ => false))
    apply (div_le_iff₀ (by norm_num)).mpr
    exact max_le (by linarith) (by linarith)
  · intro hr
    obtain ⟨P, Q, hP, hQ, hrow, hu⟩ := preferential_rows hm t ht ht' u
    refine ⟨chosen P Q, chosen_prob hP hQ, fun x => ?_⟩
    rw [selected_error hP hQ t ht' hrow]
    simpa [hu] using hr

end SelectiveChosen

end SelectiveRevealComparison

/-! ## Section 7: Binary-Decision Garbling Recovery & Bayes-Reverse Bound -/

section BinaryGarblingRecovery

variable {X Y Z : Type*} [Fintype X] [Fintype Y] [Fintype Z]

/-- Output mass under positive weights; normalizing the weights does not affect posteriors. -/
def outputMass (μ : X → ℝ) (K : X → Y → ℝ) (y : Y) : ℝ := ∑ x, μ x * K x y

/-- A coordinate bet against the posterior probability at a specified coarse output.
The `false` action has payoff zero. -/
noncomputable def coordinateBet [DecidableEq X] (μ : X → ℝ) (C : X → Z → ℝ)
    (x : X) (z : Z) (b : Bool) (i : X) : ℝ :=
  if b then (if i = x then 1 else 0) - μ x * C x z / outputMass μ C z else 0

/-- Bayes reverse of the garbling under the predictive output mass of the experiment. -/
noncomputable def bayesReverse (μ : X → ℝ) (K : X → Y → ℝ) (G : Y → Z → ℝ)
    (y₀ : Y) (z : Z) (y : Y) : ℝ := by
  classical
  exact if outputMass μ (channelComp K G) z = 0 then (if y = y₀ then 1 else 0)
    else outputMass μ K y * G y z / outputMass μ (channelComp K G) z

omit [Fintype Z] in
private theorem mass_comp (μ : X → ℝ) (K : X → Y → ℝ) (G : Y → Z → ℝ) (z : Z) :
    outputMass μ (channelComp K G) z = ∑ y, outputMass μ K y * G y z := by
  unfold outputMass channelComp
  simp only [Finset.mul_sum, Finset.sum_mul, mul_assoc]
  rw [Finset.sum_comm]

private theorem mass_nonneg (μ : X → ℝ) (hμ : ∀ x, 0 < μ x) {K : X → Y → ℝ}
    (hK : IsStochasticChannel K) (y : Y) : 0 ≤ outputMass μ K y :=
  Finset.sum_nonneg fun x _ => mul_nonneg (hμ x).le ((hK x).1 y)

private theorem weighted_entry_zero (μ : X → ℝ) (hμ : ∀ x, 0 < μ x) {K : X → Y → ℝ}
    (hK : IsStochasticChannel K) {y : Y} (hy : outputMass μ K y = 0) (x : X) :
    μ x * K x y = 0 :=
  (Finset.sum_eq_zero_iff_of_nonneg (s := Finset.univ)
    fun i _ => mul_nonneg (hμ i).le ((hK i).1 y)).mp hy x (Finset.mem_univ _)

theorem bayesReverse_stochastic (μ : X → ℝ) (hμ : ∀ x, 0 < μ x) {K : X → Y → ℝ}
    {G : Y → Z → ℝ} (hK : IsStochasticChannel K) (hG : IsStochasticChannel G) (y₀ : Y) :
    IsStochasticChannel (bayesReverse μ K G y₀) := by
  classical
  intro z
  by_cases hz : outputMass μ (channelComp K G) z = 0
  · simp [bayesReverse, hz, IsProbDist]
    intro a
    split <;> norm_num
  · refine ⟨fun y => ?_, ?_⟩
    · simp only [bayesReverse, if_neg hz]
      exact div_nonneg (mul_nonneg (mass_nonneg μ hμ hK y) ((hG y).1 z))
        (mass_nonneg μ hμ (channelComp_isStochasticChannel hK hG) z)
    · simp only [bayesReverse, if_neg hz, ← Finset.sum_div, ← mass_comp, div_self hz]

omit [Fintype Y] [Fintype Z] in
private theorem bet_score [DecidableEq X] (μ : X → ℝ) (K : X → Y → ℝ) (C : X → Z → ℝ)
    (x : X) (y : Y) (z : Z) :
    ∑ i, μ i * K i y * coordinateBet μ C x z true i =
      μ x * K x y - (outputMass μ K y) * (μ x * C x z / outputMass μ C z) := by
  simp [coordinateBet, mul_sub, mul_ite, Finset.sum_sub_distrib, outputMass, Finset.sum_mul]

private theorem local_balance [DecidableEq X] (μ : X → ℝ) (hμ : ∀ x, 0 < μ x)
    {K : X → Y → ℝ} {G : Y → Z → ℝ} (hK : IsStochasticChannel K) (hG : IsStochasticChannel G)
    (x : X) (z : Z)
    (heq : postGVuln μ (channelComp K G) (coordinateBet μ (channelComp K G) x z) =
      postGVuln μ K (coordinateBet μ (channelComp K G) x z)) (y : Y) :
    (μ x * K x y - outputMass μ K y *
        (μ x * channelComp K G x z / outputMass μ (channelComp K G) z)) * G y z = 0 := by
  classical
  let C := channelComp K G
  let t := μ x * C x z / outputMass μ C z
  let d := fun j => μ x * K x j - outputMass μ K j * t
  have hcent : outputMass μ C z * t = μ x * C x z := by
    dsimp only [t]
    by_cases hz : outputMass μ C z = 0
    · rw [hz, zero_mul, weighted_entry_zero μ hμ (channelComp_isStochasticChannel hK hG) hz x]
    · field_simp
  have hsum : ∑ j, d j * G j z = 0 := by
    simp only [d, sub_mul, Finset.sum_sub_distrib]
    have h1 : ∑ j, μ x * K x j * G j z = μ x * C x z := by
      simp [C, channelComp, Finset.mul_sum, mul_assoc]
    have h2 : ∑ j, outputMass μ K j * t * G j z = outputMass μ C z * t := by
      rw [show outputMass μ C z = _ from mass_comp μ K G z, Finset.sum_mul]
      exact Finset.sum_congr rfl fun _ _ => by ring
    rw [h1, h2, hcent, sub_self]
  obtain ⟨b, hb⟩ := (postGVuln_garbling_eq_iff_common_action μ K hG _).mp heq z
  change d y * G y z = 0
  cases b with
  | false =>
    refine (Finset.sum_eq_zero_iff_of_nonpos (s := Finset.univ) ?_).mp hsum y (Finset.mem_univ _)
    intro j _
    rcases ((hG j).1 z).eq_or_lt with hj | hj
    · simp [← hj]
    · have h := hb j hj true
      rw [bet_score] at h
      exact mul_nonpos_of_nonpos_of_nonneg (by simpa [d, t, C, coordinateBet] using h) ((hG j).1 z)
  | true =>
    refine (Finset.sum_eq_zero_iff_of_nonneg (s := Finset.univ) ?_).mp hsum y (Finset.mem_univ _)
    intro j _
    rcases ((hG j).1 z).eq_or_lt with hj | hj
    · simp [← hj]
    · have h := hb j hj false
      rw [bet_score] at h
      simpa [d, t, C, coordinateBet] using mul_nonneg (by simpa [coordinateBet] using h) ((hG j).1 z)

/-- Passing the coordinate bets reconstructs every row of the original channel with one
explicit stochastic reverse, including fine or coarse outputs of zero probability. -/
theorem recover_from_coordinate_bets [DecidableEq X] (μ : X → ℝ) (hμ : ∀ x, 0 < μ x)
    {K : X → Y → ℝ} {G : Y → Z → ℝ} (hK : IsStochasticChannel K) (hG : IsStochasticChannel G)
    (heq : ∀ x z, postGVuln μ (channelComp K G) (coordinateBet μ (channelComp K G) x z) =
      postGVuln μ K (coordinateBet μ (channelComp K G) x z)) (y₀ : Y) :
    channelComp (channelComp K G) (bayesReverse μ K G y₀) = K := by
  classical
  funext x y
  have edge (z : Z) : channelComp K G x z * bayesReverse μ K G y₀ z y = K x y * G y z := by
    have hb := local_balance μ hμ hK hG x z (heq x z) y
    by_cases hz : outputMass μ (channelComp K G) z = 0
    · have hw := weighted_entry_zero μ hμ (channelComp_isStochasticChannel hK hG) hz x
      have hc : channelComp K G x z = 0 := (mul_eq_zero.mp hw).resolve_left (hμ x).ne'
      simp only [hc, zero_mul]
      simp only [hz, div_zero, mul_zero, sub_zero, mul_assoc] at hb
      exact ((mul_eq_zero.mp hb).resolve_left (hμ x).ne').symm
    · simp only [bayesReverse, if_neg hz]
      apply (mul_left_cancel₀ (hμ x).ne')
      linear_combination -hb
  change ∑ z, channelComp K G x z * bayesReverse μ K G y₀ z y = K x y
  simp_rw [edge]
  rw [← Finset.mul_sum, (hG y).2, mul_one]

private theorem no_loss_of_reverse (μ : X → ℝ) (K : X → Y → ℝ) {G : Y → Z → ℝ}
    (hG : IsStochasticChannel G) {R : Z → Y → ℝ} (hR : IsStochasticChannel R)
    (hrec : channelComp (channelComp K G) R = K) (g : Bool → X → ℝ) :
    postGVuln μ (channelComp K G) g = postGVuln μ K g := by
  apply le_antisymm (blackwell_data_processing μ K hG g)
  simpa only [hrec] using blackwell_data_processing μ (channelComp K G) hR g

/-- A finite family indexed by secret and coarse output detects precisely the reversible
garblings of the experiment. Its cardinality is at most `|X| · |Z|`. -/
theorem coordinate_bets_iff_reverse [Nonempty Y] [DecidableEq X] (μ : X → ℝ)
    (hμ : ∀ x, 0 < μ x) {K : X → Y → ℝ} {G : Y → Z → ℝ}
    (hK : IsStochasticChannel K) (hG : IsStochasticChannel G) :
    (∀ x z, postGVuln μ (channelComp K G) (coordinateBet μ (channelComp K G) x z) =
      postGVuln μ K (coordinateBet μ (channelComp K G) x z)) ↔
      ∃ R : Z → Y → ℝ, IsStochasticChannel R ∧ channelComp (channelComp K G) R = K := by
  classical
  constructor
  · intro heq
    let y₀ : Y := Classical.choice ‹Nonempty Y›
    exact ⟨_, bayesReverse_stochastic μ hμ hK hG y₀, recover_from_coordinate_bets μ hμ hK hG heq y₀⟩
  · rintro ⟨R, hR, hr⟩ x z
    exact no_loss_of_reverse μ K hG hR hr _

/-- Preserving every binary decision at a single full-support prior is equivalent to a
stochastic reverse for the given garbling. -/
theorem all_binary_decisions_iff_reverse [Nonempty Y] (μ : X → ℝ) (hμ : ∀ x, 0 < μ x)
    {K : X → Y → ℝ} {G : Y → Z → ℝ} (hK : IsStochasticChannel K) (hG : IsStochasticChannel G) :
    (∀ g : Bool → X → ℝ, postGVuln μ (channelComp K G) g = postGVuln μ K g) ↔
      ∃ R : Z → Y → ℝ, IsStochasticChannel R ∧ channelComp (channelComp K G) R = K := by
  classical
  constructor
  · exact fun heq => (coordinate_bets_iff_reverse μ hμ hK hG).mp (fun _ _ => heq _)
  · rintro ⟨R, hR, hr⟩ g
    exact no_loss_of_reverse μ K hG hR hr g

private theorem bool_sup (s : Bool → ℝ) :
    Finset.univ.sup' Finset.univ_nonempty s = max (s true) (s false) := by
  apply le_antisymm
  · rw [Finset.sup'_le_iff]
    intro b _
    cases b
    · exact le_max_right _ _
    · exact le_max_left _ _
  · exact max_le (Finset.le_sup' s (Finset.mem_univ true))
      (Finset.le_sup' s (Finset.mem_univ false))

private noncomputable def coordScore (μ : X → ℝ) (K : X → Y → ℝ) (x : X) (t : ℝ) (y : Y) : ℝ :=
  μ x * K x y - outputMass μ K y * t

omit [Fintype Z] in
private theorem coordinate_value [DecidableEq X] (μ : X → ℝ) (K : X → Y → ℝ) (C : X → Z → ℝ)
    (x : X) (z : Z) :
    postGVuln μ K (coordinateBet μ C x z) =
      ∑ y, max (coordScore μ K x (μ x * C x z / outputMass μ C z) y) 0 := by
  unfold postGVuln
  refine Finset.sum_congr rfl fun y _ => ?_
  rw [bool_sup, bet_score]
  simp [coordinateBet, coordScore]

omit [Fintype Z] in
private theorem coordScore_comp (μ : X → ℝ) (K : X → Y → ℝ) (G : Y → Z → ℝ)
    (x : X) (t : ℝ) (z : Z) :
    coordScore μ (channelComp K G) x t z = ∑ y, coordScore μ K x t y * G y z := by
  simp only [coordScore, mass_comp, channelComp, Finset.mul_sum, Finset.sum_mul,
    sub_mul, ← Finset.sum_sub_distrib]
  exact Finset.sum_congr rfl fun _ _ => by ring

private theorem max_sum_le (a : Y → ℝ) :
    max (∑ y, a y) 0 ≤ ∑ y, max (a y) 0 :=
  max_le (Finset.sum_le_sum (fun _ _ => le_max_left _ _))
    (Finset.sum_nonneg (fun _ _ => le_max_right _ _))

private theorem local_regret (s : Y → ℝ) {G : Y → Z → ℝ} (hG : IsStochasticChannel G)
    (z : Z) (hz : ∑ y, s y * G y z = 0) :
    ∑ y, max (s y * G y z) 0 ≤
      (∑ y, max (s y) 0) - ∑ u, max (∑ y, s y * G y u) 0 := by
  let D := fun u => (∑ y, max (s y) 0 * G y u) - max (∑ y, s y * G y u) 0
  have hre (u : Z) (y : Y) : max (s y) 0 * G y u = max (s y * G y u) 0 := by
    rw [max_mul_of_nonneg _ _ ((hG y).1 u), zero_mul]
  have hd (u : Z) : 0 ≤ D u := by
    dsimp only [D]
    simp_rw [hre]
    exact sub_nonneg.mpr (max_sum_le _)
  have bound := Finset.single_le_sum (s := Finset.univ) (f := D)
    (fun u _ => hd u) (Finset.mem_univ z)
  have sumD : ∑ u, D u = (∑ u, ∑ y, max (s y) 0 * G y u) -
      ∑ u, max (∑ y, s y * G y u) 0 := Finset.sum_sub_distrib _ _
  have hmass : (∑ u, ∑ y, max (s y) 0 * G y u) = ∑ y, max (s y) 0 := by
    rw [Finset.sum_comm]
    simp_rw [← Finset.mul_sum, (hG _).2, mul_one]
  rw [sumD, hmass] at bound
  simpa only [D, hz, max_self, sub_zero, hre] using bound

private theorem centered_score (μ : X → ℝ) (hμ : ∀ x, 0 < μ x) {C : X → Z → ℝ}
    (hC : IsStochasticChannel C) (x : X) (z : Z) :
    coordScore μ C x (μ x * C x z / outputMass μ C z) z = 0 := by
  unfold coordScore
  by_cases hz : outputMass μ C z = 0
  · rw [weighted_entry_zero μ hμ hC hz x, hz]
    ring
  · field_simp
    ring

private theorem reverse_edge (μ : X → ℝ) (hμ : ∀ x, 0 < μ x) {K : X → Y → ℝ}
    {G : Y → Z → ℝ} (hK : IsStochasticChannel K) (hG : IsStochasticChannel G)
    (x : X) (y₀ y : Y) (z : Z) :
    μ x * (K x y * G y z - channelComp K G x z * bayesReverse μ K G y₀ z y) =
      coordScore μ K x (μ x * channelComp K G x z / outputMass μ (channelComp K G) z) y * G y z := by
  classical
  by_cases hz : outputMass μ (channelComp K G) z = 0
  · have hw := weighted_entry_zero μ hμ (channelComp_isStochasticChannel hK hG) hz x
    have hc := (mul_eq_zero.mp hw).resolve_left (hμ x).ne'
    simp [hc, coordScore, mul_assoc]
  · simp only [bayesReverse, if_neg hz, coordScore]
    ring

/-- The sum of the coordinate-bet decision losses bounds the prior-weighted reconstruction
error of the explicit Bayes reverse. Each bet uses two actions; the prior may be unnormalized. -/
theorem bayesReverse_tv_le_coordinate_regrets [DecidableEq X] (μ : X → ℝ)
    (hμ : ∀ x, 0 < μ x) {K : X → Y → ℝ} {G : Y → Z → ℝ}
    (hK : IsStochasticChannel K) (hG : IsStochasticChannel G) (y₀ : Y) :
    ∑ x, μ x * tvDist (K x) (channelComp (channelComp K G) (bayesReverse μ K G y₀) x) ≤
      ∑ x, ∑ z, (postGVuln μ K (coordinateBet μ (channelComp K G) x z) -
        postGVuln μ (channelComp K G) (coordinateBet μ (channelComp K G) x z)) := by
  let C := channelComp K G
  let R := bayesReverse μ K G y₀
  let t := fun x z => μ x * C x z / outputMass μ C z
  have hC := channelComp_isStochasticChannel hK hG
  have hD := channelComp_isStochasticChannel hC (bayesReverse_stochastic μ hμ hK hG y₀)
  refine Finset.sum_le_sum fun x _ => ?_
  let e := fun y z => μ x * (K x y * G y z - C x z * R z y)
  have esum (y : Y) : ∑ z, e y z = μ x * (K x y - channelComp C R x y) := by
    dsimp only [e, channelComp]
    rw [← Finset.mul_sum, Finset.sum_sub_distrib, ← Finset.mul_sum, (hG y).2, mul_one]
  have hrow : tvDist (K x) (channelComp C R x) = ∑ y, max (K x y - channelComp C R x y) 0 :=
    tvDist_eq_sum_posPart _ _ (((hK x).2).trans (hD x).2.symm)
  calc
    μ x * tvDist (K x) (channelComp C R x) = ∑ y, max (∑ z, e y z) 0 := by
      rw [hrow, Finset.mul_sum]
      refine Finset.sum_congr rfl fun y _ => ?_
      rw [esum, mul_max_of_nonneg _ _ (hμ x).le, mul_zero]
    _ ≤ ∑ y, ∑ z, max (e y z) 0 := Finset.sum_le_sum fun y _ => max_sum_le _
    _ = ∑ z, ∑ y, max (e y z) 0 := Finset.sum_comm
    _ ≤ _ := by
      refine Finset.sum_le_sum fun z _ => ?_
      rw [coordinate_value, coordinate_value]
      have hz := centered_score μ hμ hC x z
      change coordScore μ C x (t x z) z = 0 at hz
      rw [coordScore_comp μ K G] at hz
      have h := local_regret (coordScore μ K x (t x z)) hG z hz
      have hedge (y : Y) : e y z = coordScore μ K x (t x z) y * G y z :=
        reverse_edge μ hμ hK hG x y₀ y z
      simp_rw [hedge]
      simpa only [C, t, coordScore_comp] using h

/-- At a fair binary identity experiment with the sole coarse output, every reverse has
weighted error one half and the two binary bets lose exactly one half in total. -/
theorem binary_regret_constant_sharp (R : Unit → Bool → ℝ) (hR : IsStochasticChannel R) :
    let K := detGarbling (id : Bool → Bool)
    let C := detGarbling (fun _ : Bool => ())
    let μ := fun _ : Bool => (1 : ℝ) / 2
    let bet := fun (x b i : Bool) => if b then (if i = x then (1 : ℝ) else 0) - 1 / 2 else 0
    (∑ x, μ x * tvDist (K x) (channelComp C R x)) = 1 / 2 ∧
      (∑ x, (postGVuln μ K (bet x) - postGVuln μ C (bet x))) = 1 / 2 := by
  have hs := (hR ()).2
  rw [Fintype.sum_bool] at hs
  have h0 := (hR ()).1 false
  have h1 := (hR ()).1 true
  have hu0 : R () false ≤ 1 := by linarith
  have hu1 : R () true ≤ 1 := by linarith
  constructor
  · simp [tvDist, channelComp, detGarbling, abs_of_nonneg,
      h0, h1, sub_nonneg.mpr hu0, sub_nonneg.mpr hu1]
    linarith
  · norm_num [postGVuln, bool_sup, detGarbling, Fintype.sum_bool, max_def]

end BinaryGarblingRecovery

/-! ## Section 8: Separating Score Recovery & Fixed Binary Menu Obstruction -/

section SeparatingScoreRecovery

variable {X Y Z : Type*} [Fintype X] [Fintype Y] [Fintype Z]

private noncomputable def post (μ : X → ℝ) (K : X → Y → ℝ) (y : Y) (x : X) : ℝ :=
  μ x * K x y / outputMass μ K y

private theorem mass_ge (μ : X → ℝ) (hμ : ∀ x, 0 < μ x) {K : X → Y → ℝ}
    (hK : IsStochasticChannel K) (y : Y) (x : X) : μ x * K x y ≤ outputMass μ K y :=
  Finset.single_le_sum (fun i _ => mul_nonneg (hμ i).le ((hK i).1 y)) (Finset.mem_univ x)

private theorem mass_nn (μ : X → ℝ) (hμ : ∀ x, 0 < μ x) {K : X → Y → ℝ}
    (hK : IsStochasticChannel K) (y : Y) : 0 ≤ outputMass μ K y :=
  Finset.sum_nonneg (fun i _ => mul_nonneg (hμ i).le ((hK i).1 y))

private theorem reweight (μ : X → ℝ) (hμ : ∀ x, 0 < μ x) {K : X → Y → ℝ}
    (hK : IsStochasticChannel K) (y : Y) (x : X) :
    outputMass μ K y * post μ K y x = μ x * K x y := by
  by_cases hw : outputMass μ K y = 0
  · have h := mass_ge μ hμ hK y x
    rw [hw] at h ⊢
    exact (zero_mul _).trans (le_antisymm h (mul_nonneg (hμ x).le ((hK x).1 y))).symm
  · unfold post
    field_simp

omit [Fintype Y] in
private theorem fine_score_direction (P : Y → X → ℝ) [Finite Y] :
    ∃ s : X → ℝ, ∀ y y', (∑ x, P y x * s x) = (∑ x, P y' x * s x) → P y = P y' := by
  classical
  letI := Fintype.ofFinite Y
  let T := (Finset.univ : Finset (Y × Y)).filter fun p => P p.1 ≠ P p.2
  let w : Y × Y → EuclideanSpace ℝ X := fun p => WithLp.toLp 2 (P p.1 - P p.2)
  have hw (p : Y × Y) (hp : p ∈ T) : w p ≠ 0 := by
    intro hwz
    apply (Finset.mem_filter.mp hp).2
    funext x
    have h := congrArg (fun v : EuclideanSpace ℝ X => v x) hwz
    exact sub_eq_zero.mp h
  obtain ⟨v, hv⟩ := exists_vec_not_ortho_all T w hw
  refine ⟨fun x => v x, fun y y' heq => ?_⟩
  by_contra h
  apply hv (y, y') (Finset.mem_filter.mpr ⟨Finset.mem_univ _, h⟩)
  rw [PiLp.inner_apply]
  change ∑ x, inner ℝ (P y x - P y' x) (v x) = 0
  simpa [Real.inner_apply, mul_sub, sub_mul, Finset.sum_sub_distrib, mul_comm] using sub_eq_zero.mpr heq

/-- The `true` action pays the fixed state score above a threshold; the `false` action pays zero. -/
def thresholdBet (s : X → ℝ) (t : ℝ) (b : Bool) (i : X) : ℝ :=
  if b then s i - t else 0

/-- Mean of a score at the observed output. The threshold at an unreachable output is zero. -/
noncomputable def meanScore (μ : X → ℝ) (C : X → Z → ℝ) (s : X → ℝ) (z : Z) : ℝ :=
  (∑ i, μ i * C i z * s i) / outputMass μ C z

private def scorePayoff (μ : X → ℝ) (K : X → Y → ℝ) (s : X → ℝ) (y : Y) : ℝ :=
  ∑ i, μ i * K i y * s i

private theorem scorePayoff_as_post (μ : X → ℝ) (hμ : ∀ x, 0 < μ x) {K : X → Y → ℝ}
    (hK : IsStochasticChannel K) (s : X → ℝ) (y : Y) :
    scorePayoff μ K s y = outputMass μ K y * ∑ i, post μ K y i * s i := by
  rw [Finset.mul_sum]
  exact Finset.sum_congr rfl fun x _ => by rw [← mul_assoc, reweight μ hμ hK]

omit [Fintype Y] in
private theorem scorePayoff_bet (μ : X → ℝ) (K : X → Y → ℝ) (s : X → ℝ) (t : ℝ) (y : Y) :
    scorePayoff μ K (thresholdBet s t true) y = scorePayoff μ K s y - outputMass μ K y * t := by
  simp [scorePayoff, thresholdBet, mul_sub, Finset.sum_sub_distrib, outputMass, Finset.sum_mul]

omit [Fintype Z] in
private theorem scorePayoff_comp (μ : X → ℝ) (K : X → Y → ℝ) (G : Y → Z → ℝ) (s : X → ℝ) (z : Z) :
    scorePayoff μ (channelComp K G) s z = ∑ y, scorePayoff μ K s y * G y z := by
  simp only [scorePayoff, channelComp, Finset.mul_sum, Finset.sum_mul]
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring

private theorem centered (μ : X → ℝ) (hμ : ∀ x, 0 < μ x) {C : X → Z → ℝ}
    (hC : IsStochasticChannel C) (s : X → ℝ) (z : Z) :
    scorePayoff μ C (thresholdBet s (meanScore μ C s z) true) z = 0 := by
  rw [scorePayoff_bet, scorePayoff_as_post μ hμ hC]
  change outputMass μ C z * _ - outputMass μ C z * (scorePayoff μ C s z / outputMass μ C z) = 0
  rw [scorePayoff_as_post μ hμ hC]
  by_cases h : outputMass μ C z = 0
  · simp [h]
  · field_simp
    ring

private theorem agree_on_edge (μ : X → ℝ) (hμ : ∀ x, 0 < μ x) {K : X → Y → ℝ}
    {G : Y → Z → ℝ} (hK : IsStochasticChannel K) (hG : IsStochasticChannel G)
    (s : X → ℝ) (z : Z)
    (heq : postGVuln μ (channelComp K G) (thresholdBet s (meanScore μ (channelComp K G) s z)) =
      postGVuln μ K (thresholdBet s (meanScore μ (channelComp K G) s z)))
    (y : Y) (hg : 0 < G y z) (hw : 0 < outputMass μ K y) :
    ∑ i, post μ K y i * s i = meanScore μ (channelComp K G) s z := by
  let t := meanScore μ (channelComp K G) s z
  let d := fun j => scorePayoff μ K (thresholdBet s t true) j
  have hz : ∑ j, d j * G j z = 0 :=
    (scorePayoff_comp μ K G _ z).symm.trans (centered μ hμ (channelComp_isStochasticChannel hK hG) s z)
  obtain ⟨a, ha⟩ := (postGVuln_garbling_eq_iff_common_action μ K hG _).mp heq z
  have hlocal : d y * G y z = 0 := by
    cases a with
    | false =>
      apply (Finset.sum_eq_zero_iff_of_nonpos (s := Finset.univ) ?_).mp hz y (Finset.mem_univ _)
      intro j _
      rcases ((hG j).1 z).eq_or_lt with hj | hj
      · simp [← hj]
      · exact mul_nonpos_of_nonpos_of_nonneg (by simpa [d, scorePayoff, thresholdBet, t] using ha j hj true) hj.le
    | true =>
      apply (Finset.sum_eq_zero_iff_of_nonneg (s := Finset.univ) ?_).mp hz y (Finset.mem_univ _)
      intro j _
      rcases ((hG j).1 z).eq_or_lt with hj | hj
      · simp [← hj]
      · exact mul_nonneg (by simpa [d, scorePayoff, thresholdBet, t] using ha j hj false) hj.le
  have h := (mul_eq_zero.mp hlocal).resolve_right hg.ne'
  change scorePayoff μ K (thresholdBet s t true) y = 0 at h
  rw [scorePayoff_bet, scorePayoff_as_post μ hμ hK, ← mul_sub] at h
  exact sub_eq_zero.mp ((mul_eq_zero.mp h).resolve_left hw.ne')

private theorem preserve_all_of_posterior_agreement (μ : X → ℝ) (hμ : ∀ x, 0 < μ x)
    {K : X → Y → ℝ} {G : Y → Z → ℝ} (hK : IsStochasticChannel K) (hG : IsStochasticChannel G)
    (hpost : ∀ z y y', 0 < G y z → 0 < G y' z → 0 < outputMass μ K y →
      0 < outputMass μ K y' → post μ K y = post μ K y') (g : Bool → X → ℝ) :
    postGVuln μ (channelComp K G) g = postGVuln μ K g := by
  apply (postGVuln_garbling_eq_iff_common_action μ K hG g).mpr
  intro z
  by_cases hex : ∃ y, 0 < G y z ∧ 0 < outputMass μ K y
  · obtain ⟨y₀, hg₀, hw₀⟩ := hex
    let u := fun b => ∑ i, post μ K y₀ i * g b i
    obtain ⟨a, _, ha⟩ := Finset.exists_mem_eq_sup' Finset.univ_nonempty u
    refine ⟨a, fun y hg b => ?_⟩
    change scorePayoff μ K (g b) y ≤ scorePayoff μ K (g a) y
    rw [scorePayoff_as_post μ hμ hK, scorePayoff_as_post μ hμ hK]
    rcases (mass_nn μ hμ hK y).eq_or_lt with hw | hw
    · simp [← hw]
    · rw [hpost z y y₀ hg hg₀ hw hw₀]
      apply mul_le_mul_of_nonneg_left _ hw.le
      change u b ≤ u a
      rw [← ha]
      exact Finset.le_sup' u (Finset.mem_univ b)
  · refine ⟨false, fun y hg b => ?_⟩
    have hw : outputMass μ K y = 0 :=
      le_antisymm (le_of_not_gt fun pos => hex ⟨y, hg, pos⟩) (mass_nn μ hμ hK y)
    change scorePayoff μ K (g b) y ≤ scorePayoff μ K (g false) y
    simp [scorePayoff_as_post μ hμ hK, hw]

/-- One secret-score function works simultaneously for every stochastic post-processing of
the given experiment. A coarse output supplies only the threshold of its binary bet. -/
theorem exists_one_score_for_all_garblings [Nonempty Y] (μ : X → ℝ) (hμ : ∀ x, 0 < μ x)
    (K : X → Y → ℝ) (hK : IsStochasticChannel K) :
    ∃ s : X → ℝ, ∀ (Z : Type*) [Fintype Z] (G : Y → Z → ℝ), IsStochasticChannel G →
      let C := channelComp K G
      (∀ z, postGVuln μ C (thresholdBet s (meanScore μ C s z)) =
        postGVuln μ K (thresholdBet s (meanScore μ C s z))) ↔
      ∃ R : Z → Y → ℝ, IsStochasticChannel R ∧ channelComp C R = K := by
  classical
  obtain ⟨s, hs⟩ := fine_score_direction (post μ K)
  refine ⟨s, ?_⟩
  intro Z _ G hG
  dsimp only
  constructor
  · intro heq
    apply (all_binary_decisions_iff_reverse μ hμ hK hG).mp
    refine preserve_all_of_posterior_agreement μ hμ hK hG ?_
    intro z y y' hg hg' hw hw'
    exact hs y y' ((agree_on_edge μ hμ hK hG s z (heq z) y hg hw).trans
      (agree_on_edge μ hμ hK hG s z (heq z) y' hg' hw').symm)
  · intro h z
    exact (all_binary_decisions_iff_reverse μ hμ hK hG).mpr h _

/-- Two fine observations may contribute to the same coarse output precisely when their
positive-mass posterior distributions agree. -/
theorem reverse_iff_common_posteriors [Nonempty Y] (μ : X → ℝ) (hμ : ∀ x, 0 < μ x)
    {K : X → Y → ℝ} {G : Y → Z → ℝ} (hK : IsStochasticChannel K) (hG : IsStochasticChannel G) :
    (∃ R : Z → Y → ℝ, IsStochasticChannel R ∧ channelComp (channelComp K G) R = K) ↔
      ∀ z y y', 0 < G y z → 0 < G y' z → 0 < outputMass μ K y →
        0 < outputMass μ K y' → ∀ x,
          μ x * K x y / outputMass μ K y = μ x * K x y' / outputMass μ K y' := by
  classical
  constructor
  · intro h z y y' hg hg' hw hw' x
    let s := fun i : X => if i = x then (1 : ℝ) else 0
    have heq := (all_binary_decisions_iff_reverse μ hμ hK hG).mpr h
    have hy := agree_on_edge μ hμ hK hG s z (heq _) y hg hw
    have hy' := agree_on_edge μ hμ hK hG s z (heq _) y' hg' hw'
    simpa [s, post, mul_ite] using hy.trans hy'.symm
  · intro h
    apply (all_binary_decisions_iff_reverse μ hμ hK hG).mp
    exact preserve_all_of_posterior_agreement μ hμ hK hG
      fun z y y' hg hg' hw hw' => funext (h z y y' hg hg' hw hw')

/-- **Fixed Binary Menu Obstruction:**
For any prescribed finite collection of two-action gains, a full-support, two-state
experiment with three outputs passes every test after the same fixed two-output merge
although its fine channel cannot be reconstructed. -/
theorem no_fixed_finite_binary_menu (n : ℕ) (menu : Fin n → Bool → Bool → ℝ) :
    let μ := fun _ : Bool => (1 : ℝ) / 2
    let G := detGarbling (fun y : Fin 3 => decide (y.val = 2))
    ∃ K : Bool → Fin 3 → ℝ, IsStochasticChannel K ∧ (∀ x y, 0 < K x y) ∧
      (∀ k, postGVuln μ (channelComp K G) (menu k) = postGVuln μ K (menu k)) ∧
      ¬ ∃ R : Bool → Fin 3 → ℝ, IsStochasticChannel R ∧ channelComp (channelComp K G) R = K := by
  classical
  let μ := fun _ : Bool => (1 : ℝ) / 2
  let π := fun y : Fin 3 => decide (y.val = 2)
  let G := detGarbling π
  let u := fun (t : ℝ) (k : Fin n) (b : Bool) => t * menu k b true + (1 - t) * menu k b false
  let best := fun (t : ℝ) (k : Fin n) => decide (u t k false ≤ u t k true)
  have opt (t : ℝ) (k : Fin n) (b : Bool) : u t k b ≤ u t k (best t k) := by
    by_cases h : u t k false ≤ u t k true
    · cases b <;> simp [best, h]
    · cases b <;> simp [best, h, le_of_not_ge h]
  letI : Infinite (Set.Ioo (0 : ℝ) 1) := Set.Ioo.infinite zero_lt_one
  obtain ⟨p, q, hpq, hmenu⟩ := Finite.exists_ne_map_eq_of_infinite
    (fun t : Set.Ioo (0 : ℝ) 1 => best t.val)
  have p0 := p.property.1
  have p1 := p.property.2
  have q0 := q.property.1
  have q1 := q.property.2
  let v : Fin 3 → ℝ := ![p.val, q.val, 1 - (p.val + q.val) / 2]
  let m : Fin 3 → ℝ := ![1 / 4, 1 / 4, 1 / 2]
  let K := fun (x : Bool) (y : Fin 3) => 2 * m y * (if x then v y else 1 - v y)
  have hm (y : Fin 3) : 0 < m y := by fin_cases y <;> norm_num [m]
  have hv (y : Fin 3) : 0 < v y ∧ v y < 1 := by
    fin_cases y <;> simp [v] <;> constructor <;> linarith
  have hpos (x : Bool) (y : Fin 3) : 0 < K x y := by
    cases x
    · exact mul_pos (mul_pos (by norm_num) (hm y)) (sub_pos.mpr (hv y).2)
    · exact mul_pos (mul_pos (by norm_num) (hm y)) (hv y).1
  have hK : IsStochasticChannel K := by
    intro x
    refine ⟨fun y => (hpos x y).le, ?_⟩
    cases x <;> simp [K, m, v, Fin.sum_univ_three] <;> ring
  have hmass (y : Fin 3) : outputMass μ K y = m y := by
    simp [outputMass, μ, K]
    ring
  have hraw (y : Fin 3) (b : Bool) (k : Fin n) :
      ∑ i, μ i * K i y * menu k b i = m y * u (v y) k b := by
    simp [μ, K, u]
    ring
  refine ⟨K, hK, hpos, ?_, ?_⟩
  · intro k
    apply (postGVuln_garbling_eq_iff_common_action μ K (detGarbling_isStochasticChannel π) _).mpr
    intro z
    cases z with
    | false =>
      refine ⟨best p.val k, fun y hy b => ?_⟩
      rw [hraw, hraw]
      apply mul_le_mul_of_nonneg_left _ (hm y).le
      fin_cases y
      · exact opt p.val k b
      · rw [show best p.val k = best q.val k from congrFun hmenu k]
        exact opt q.val k b
      · simp [detGarbling, π] at hy
    | true =>
      refine ⟨best (v 2) k, fun y hy b => ?_⟩
      rw [hraw, hraw]
      apply mul_le_mul_of_nonneg_left _ (hm y).le
      fin_cases y <;> first | exact opt _ _ _ | simp [detGarbling, π] at hy
  · intro hr
    have hp := (reverse_iff_common_posteriors μ (fun _ => by norm_num [μ]) hK
      (detGarbling_isStochasticChannel π)).mp hr false 0 1 (by norm_num [detGarbling, π])
      (by norm_num [detGarbling, π]) (by rw [hmass]; exact hm _) (by rw [hmass]; exact hm _) true
    rw [hmass, hmass] at hp
    apply hpq
    apply Subtype.ext
    norm_num [μ, K, m, v] at hp
    linarith

end SeparatingScoreRecovery

end StandaloneProofs.OptimizationAndLearningTheory.BlackwellExperimentComparisonAndGarblingRecovery
