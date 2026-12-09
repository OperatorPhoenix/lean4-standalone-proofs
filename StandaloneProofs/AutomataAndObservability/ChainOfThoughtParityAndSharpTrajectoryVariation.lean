import Mathlib

/-!
# Chain-of-Thought Parity Breakthrough, Exponential Topological Amplification, and Sharp Trajectory Variation

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
of autoregressive Chain-of-Thought (CoT) expressivity, prefix-tree decision-region pullback,
exponential topological amplification from convex per-step policies, sharp nonlinear total-variation
coupling, Bhattacharyya affinity under Softmax logit oscillation, and exact adaptive two-step
Softmax variation:

1. **Part I — Decision Cells, Prefix-Tree Pullback & Emergent Pattern-Grain Disconnection:**
   - Deterministic `T`-step autoregressive rollouts `arRollout` as finite intersections of pullback
     decision cells along prefix-conditioned state maps (`decisionCell_arRollout_eq_trajectoryCell`).
   - Coarse response-pattern cells `PatternCell` as unions of trajectory cells
     (`patternCell_eq_iUnion_trajectoryCell`), homeomorphism invariance (`patternCell_homeomorph_iff`),
     and an explicit 2-step real witness whose single-token and trajectory cells are all convex and
     path-connected while the coarse pattern cell is disconnected across an IVT separation wall
     (`emergent_pattern_grain_disconnection`).

2. **Part II — Chain-of-Thought Time-to-Depth Parity Breakthrough:**
   - Constant-width 1-bit recurrent scratchpad CoT (`parityCoTStep`, `parityCoTPolicy`) realizing
     exact `n`-bit signed parity `(-1)^(|{i | x i = true}|)` in `n` steps for every `n ≥ 1`
     (`parityCoT_arState_exact`, `parityCoT_final_token_exact`, `parityCoT_nbit_exact_sign`).
   - Direct separation against every single-layer quadratic/bilinear readout on `{0, 1}³`
     (`parity3_unattainable_by_quadratic_bilinear`, `cot_breaks_quadratic_bilinear_parity_wall`)
     and against fixed-temperature single-step Softmax attention dispersion
     (`needle_mass_const_temp_tendsto_zero`, `needle_mass_ge_iff_log_margin`,
     `cot_breaks_fixed_temp_single_step_attention_wall`).

3. **Part III — Exponential Topological Amplification From Convex CoT Steps:**
   - 1-bit dyadic bisection CoT (`dyadicCoTStep`, `dyadicCoTPolicy`) where every single-step
     decision cell (`dyadicCoTPolicy_cells_convex`) and every fine `T`-step trajectory cell
     (`dyadicCoT_trajectoryCell_convex`) is convex, yet the system achieves universal `T`-bit
     Boolean realizability on `[0, 1]` (`dyadicCoT_mid_rollout_eq`,
     `dyadicCoT_universal_boolean_realizability`), generates `2^(T - 1)` pairwise-separated
     disconnected coarse pattern islands (`cot_exponential_pattern_islands`), and forces any
     sign-matching 1-hidden-layer ReLU MLP (even with a linear skip) to have width
     `m ≥ 2^T - 2` (`alternating_islands_relu_width_lower_bound`,
     `cot_exponential_relu_width_separation`).

4. **Part IV — Sharp Nonlinear Autoregressive Trajectory Total Variation:**
   - Prefix-overlap recursion (`overlap_traj_succ_ge`), sharp multiplicative trajectory TV bound
     `TV(P_{1:T}, Q_{1:T}) ≤ 1 - ∏_{t < T} (1 - ε t)` (`trajectory_tv_le_one_sub_prod`), and
     simultaneous attainment at every horizon by a single binary policy pair
     (`binary_trajectory_tv_attains_all_horizons`).

5. **Part V — Softmax Logit Oscillation & Bhattacharyya Trajectory Affinity:**
   - One-step Bhattacharyya / Hellinger affinity lower bound
     `(cosh (β * osc(z' - z) / 4))⁻¹ ≤ affinity (softmax β z) (softmax β z')`
     (`softmax_affinity_ge_inv_cosh`), sharpness on opposing binary logits
     (`binary_softmax_affinity_eq_inv_cosh`), the classical variation-affinity circle inequality
     `TV(p, q)² + affinity(p, q)² ≤ 1` (`variation_sq_add_affinity_sq_le_one`), prefix-dependent
     affinity multiplication (`trajectory_affinity_ge_prod`), and the resulting trajectory
     variation-affinity budget (`softmax_trajectory_variation_affinity_budget`).

6. **Part VI — Optimal Variation of Two Adaptive Softmax Draws:**
   - Universal quadratic upper envelope for weighted one-step hockey-stick divergence under a
     likelihood-ratio cross-ratio bound (`weighted_profile_upper`) and exact strictly positive
     binary attainment (`weighted_profile_sharp`).
   - Exact equivalence between Softmax cross-ratio spread and additive logit oscillation
     (`softmax_cross_iff_osc`), optimal two-step adaptive Softmax TV upper bound
     `(r⁴ + 1 - 4 r³ / (1 + r²)) / (r⁴ - 1)` (`adaptive_two_step_upper`), exact attainment at
     every `r > 1` (`adaptive_two_step_sharp`), and an explicit rational witness at odds spread
     `r⁴ = 16` (`adaptive_two_step_at_sixteen`, attaining `53 / 75`).

## Prior Art & Attribution

- **William Merrill & Ashish Sabharwal** (ICLR 2024), *"The Expressive Power of Transformers
  with Chain of Thought"* — time-to-depth expressivity of autoregressive Chain-of-Thought
  scratchpads over fixed-depth parallel architectures.
- **Anil Bhattacharyya** (1943), *"On a measure of divergence between two statistical populations
  defined by their probability distributions,"* Bull. Calcutta Math. Soc. 35:99–109 —
  Bhattacharyya coefficient / Hellinger affinity (`affinity`).
- **Lucien Le Cam** (1986), *Asymptotic Methods in Statistical Decision Theory*, Springer, and
  **Christopher A. Fuchs & Jeroen van de Graaf** (1999), *"Cryptographic Distinguishability
  Measures for Quantum-Mechanical States,"* IEEE Trans. Inf. Theory 45(4):1216–1227 — classical
  total-variation vs. affinity inequality `TV² + BC² ≤ 1` (`variation_sq_add_affinity_sq_le_one`).
- **Alessandro Abate, Frank Redig & Ilya Tkachev** (2014), *"On the effect of perturbation of
  conditional probabilities in total variation,"* Statistics & Probability Letters 88:1–8,
  Theorem 2 — sharp nonlinear `1 - ∏(1 - ε_t)` trajectory total-variation bound
  (`trajectory_tv_le_one_sub_prod`, `binary_trajectory_tv_attains_all_horizons`).
- **Jinshuo Dong, David Durfee & Ryan Rogers** (ICML 2020), *"Optimal Differential Privacy
  Composition for Exponential Mechanisms"* — adaptive bounded-range composition; Part VI
  evaluates the exact two-step, zero-global-parameter total-variation case
  (`adaptive_two_step_upper`, `adaptive_two_step_sharp`).
- **David Chiang & Peter Cholak** (ACL 2022) and **Federico Barbero et al.** (NeurIPS 2024) —
  constant-temperature Softmax attention dispersion vs. logarithmic logit-margin growth
  (`needle_mass_const_temp_tendsto_zero`, `needle_mass_ge_iff_log_margin`).
- **Exact constructions & unifications formalized in this file:**
  - Prefix-tree pullback characterization of deterministic autoregressive rollouts and the
    emergent pattern-grain disconnection witness (`decisionCell_arRollout_eq_trajectoryCell`,
    `emergent_pattern_grain_disconnection`).
  - Constant-width 1-bit parity CoT directly contrasted against quadratic/bilinear Möbius walls
    and fixed-temperature Softmax dispersion (`cot_breaks_quadratic_bilinear_parity_wall`,
    `cot_breaks_fixed_temp_single_step_attention_wall`).
  - Convex-step 1-bit dyadic CoT generating `2^(T - 1)` IVT-separated islands and an exponential
    `2^T - 1 ≤ m + 1` 1-layer ReLU width lower bound (`cot_exponential_pattern_islands`,
    `cot_exponential_relu_width_separation`).
  - Centered log-likelihood-ratio `1 / cosh` Softmax affinity bound and exact adaptive two-step
    composition attainment (`softmax_affinity_ge_inv_cosh`,
    `softmax_trajectory_variation_affinity_budget`, `adaptive_two_step_upper`,
    `adaptive_two_step_sharp`).

## Scope & Non-Claims

- Part I–III analyze **exact deterministic real-valued** autoregressive rollouts and 1-hidden-layer
  real ReLU MLPs (`relu1DSkip`); they do not model finite-precision floating-point rounding or
  stochastic sampling noise in the CoT state transitions.
- `cot_breaks_quadratic_bilinear_parity_wall` contrasts 3-step 1-bit CoT against **degree `< 3`
  quadratic/bilinear readouts** on `{0, 1}³`; deeper or higher-degree polynomial networks can
  represent `parity3`.
- `cot_breaks_fixed_temp_single_step_attention_wall` proves dispersion for **fixed** inverse
  temperature `β_fixed` and **fixed** logit gap `Δ_fixed` as context length `N → ∞`; architectures
  whose inverse temperature scales logarithmically with `N` can avoid dispersion.
- Parts IV–VI govern **finite-alphabet discrete-time** autoregressive policies (`[Fintype V]`,
  `[Nonempty V]`) under exact total variation (`(1 / 2) * ∑ |p v - q v|`) and exact Softmax
  conditional laws; `adaptive_two_step_upper` and `adaptive_two_step_sharp` solve the exact
  two-step (`T = 2`) equal-budget adaptive case rather than arbitrary horizon `T ≥ 3`.
-/

set_option autoImplicit false

namespace StandaloneProofs.AutomataAndObservability.ChainOfThoughtParityAndSharpTrajectoryVariation

open scoped BigOperators
open Finset Filter Topology

/-! ## Part I: Decision Cells, Prefix-Tree Pullback & Emergent Pattern-Grain Disconnection -/

section PrefixTreePullback

variable {X Y V P L : Type*}

/-- Decision cell `C_y = {x : X | D x = y}` of a classifier `D : X → L`. -/
def DecisionCell (D : X → L) (y : L) : Set X :=
  {x : X | D x = y}

/-- Pullback classifier `D ∘ Φ` along a feature or state map `Φ : X → Y`. -/
def pullbackDecision (Φ : X → Y) (D : Y → L) : X → L :=
  D ∘ Φ

/-- Intra-cell path-connectedness: `x₁` and `x₂` are joined by a continuous path lying entirely
inside `DecisionCell D y`. -/
def CellJoined [TopologicalSpace X] (D : X → L) (y : L) (x₁ x₂ : X) : Prop :=
  JoinedIn (DecisionCell D y) x₁ x₂

theorem cellJoined_symm [TopologicalSpace X] {D : X → L} {y : L} {x₁ x₂ : X}
    (h : CellJoined D y x₁ x₂) : CellJoined D y x₂ x₁ :=
  h.symm

/-- **IVT Certified Separation-Wall Disconnection:**
If a continuous scalar functional `φ : X → ℝ` strictly separates `x₁` and `x₂` (`φ x₁ < t < φ x₂`)
and the level wall `{x | φ x = t}` contains no point of `DecisionCell D y`, then `x₁` and `x₂`
cannot be joined by any continuous path inside `DecisionCell D y`. -/
theorem separation_wall_disconnection [TopologicalSpace X] (D : X → L) (y : L)
    (φ : X → ℝ) (hφ : Continuous φ) (t : ℝ) {x₁ x₂ : X} (h1 : φ x₁ < t) (h2 : t < φ x₂)
    (hwall : ∀ x : X, φ x = t → D x ≠ y) :
    ¬ CellJoined D y x₁ x₂ := by
  rintro ⟨γ, hγ⟩
  let g : ℝ → ℝ := fun s => φ (γ (Set.projIcc (0 : ℝ) 1 zero_le_one s))
  have hg_cont : Continuous g := hφ.comp (γ.continuous.comp continuous_projIcc)
  have hg0 : g 0 = φ x₁ := by
    dsimp only [g]
    have hp0 : Set.projIcc (0 : ℝ) 1 zero_le_one 0 = (0 : unitInterval) := by
      ext; simp [Set.projIcc]
    rw [hp0, γ.source]
  have hg1 : g 1 = φ x₂ := by
    dsimp only [g]
    have hp1 : Set.projIcc (0 : ℝ) 1 zero_le_one 1 = (1 : unitInterval) := by
      ext; simp [Set.projIcc]
    rw [hp1, γ.target]
  have ht_mem : t ∈ Set.Icc (g 0) (g 1) := by
    rw [hg0, hg1]
    exact ⟨h1.le, h2.le⟩
  obtain ⟨s, _, hgs⟩ := intermediate_value_Icc (zero_le_one : (0 : ℝ) ≤ 1) hg_cont.continuousOn ht_mem
  have hmem_cell : γ (Set.projIcc (0 : ℝ) 1 zero_le_one s) ∈ DecisionCell D y :=
    hγ (Set.projIcc (0 : ℝ) 1 zero_le_one s)
  exact hwall (γ (Set.projIcc (0 : ℝ) 1 zero_le_one s)) hgs hmem_cell

theorem decisionCell_comp_symm_eq_image [TopologicalSpace X] [TopologicalSpace Y]
    (e : X ≃ₜ Y) (D : X → L) (y : L) :
    DecisionCell (D ∘ e.symm) y = e '' DecisionCell D y := by
  ext z
  simp only [DecisionCell, Function.comp_apply, Set.mem_setOf_eq, Set.mem_image]
  constructor
  · intro h
    exact ⟨e.symm z, h, e.apply_symm_apply z⟩
  · rintro ⟨x, hx, rfl⟩
    simpa using hx

theorem isPathConnected_decisionCell_homeomorph_iff [TopologicalSpace X] [TopologicalSpace Y]
    (e : X ≃ₜ Y) (D : X → L) (y : L) :
    IsPathConnected (DecisionCell (D ∘ e.symm) y) ↔ IsPathConnected (DecisionCell D y) := by
  rw [decisionCell_comp_symm_eq_image]
  constructor
  · intro h
    have hpre := h.image e.symm.continuous
    have heq : e.symm '' (e '' DecisionCell D y) = DecisionCell D y := by
      ext x
      simp only [Set.mem_image]
      constructor
      · rintro ⟨z, ⟨x', hx', rfl⟩, rfl⟩
        simpa using hx'
      · intro hx
        exact ⟨e x, ⟨x, hx, rfl⟩, e.symm_apply_apply x⟩
    rwa [heq] at hpre
  · intro h
    exact h.image e.continuous

/-- Prefix-conditioned state map `Φ_{y_{<t}}(x)` applying `step` sequentially along prefix `y`. -/
def prefixMap (step : X → V → X) : (t : ℕ) → (Fin t → V) → X → X
  | 0, _, x => x
  | t + 1, y, x => step (prefixMap step t (fun i => y i.castSucc) x) (y (Fin.last t))

/-- Autoregressive latent state at step `t` under deterministic policy `D : ℕ → X → V`. -/
def arState (step : X → V → X) (D : ℕ → X → V) : ℕ → X → X
  | 0, x => x
  | t + 1, x => step (arState step D t x) (D t (arState step D t x))

/-- Deterministic `T`-step autoregressive token trajectory generated from initial state `x`. -/
def arRollout (step : X → V → X) (D : ℕ → X → V) (T : ℕ) (x : X) : Fin T → V :=
  fun t => D t.val (arState step D t.val x)

/-- Prefix-tree pullback trajectory cell `⋂_{t < T} (D_t ∘ Φ_{y_{<t}})^{-1}(y_t)`. -/
def TrajectoryCell (Φ : (t : ℕ) → (Fin t → V) → X → X) (D : ℕ → X → V) (T : ℕ)
    (y : Fin T → V) : Set X :=
  ⋂ t : Fin T,
    DecisionCell
      (pullbackDecision (Φ t.val (fun i : Fin t.val => y ⟨i.val, lt_trans i.isLt t.isLt⟩))
        (D t.val))
      (y t)

/-- Coarse response-pattern decision cell `{x : X | π (rollout x) = p}`. -/
def PatternCell {T : ℕ} (rollout : X → (Fin T → V)) (π : (Fin T → V) → P) (p : P) : Set X :=
  DecisionCell (π ∘ rollout) p

/-- Whenever the first `t` tokens generated by `arState` match prefix `y`, `arState` equals
`prefixMap` identically. -/
theorem arState_eq_prefixMap_of_agree (step : X → V → X) (D : ℕ → X → V) (x : X) :
    ∀ (t : ℕ) (y : Fin t → V),
      (∀ i : Fin t, D i.val (arState step D i.val x) = y i) →
      arState step D t x = prefixMap step t y x
  | 0, _, _ => rfl
  | t + 1, y, hagree => by
    dsimp only [arState, prefixMap]
    have hlast := hagree (Fin.last t)
    simp only [Fin.val_last] at hlast
    rw [hlast, arState_eq_prefixMap_of_agree step D x t _ (fun i => hagree i.castSucc)]

/-- **Exact Prefix-Tree Pullback Identity:**
The decision cell of `arRollout step D T` equals the finite intersection of pullback cells along
`prefixMap step`. -/
theorem decisionCell_arRollout_eq_trajectoryCell (step : X → V → X) (D : ℕ → X → V) (T : ℕ)
    (y : Fin T → V) :
    DecisionCell (arRollout step D T) y = TrajectoryCell (prefixMap step) D T y := by
  ext x
  simp only [DecisionCell, TrajectoryCell, pullbackDecision, Set.mem_setOf_eq,
    Set.mem_iInter, Function.comp_apply]
  refine ⟨fun hroll t => ?_, fun htraj => ?_⟩
  · have hst := arState_eq_prefixMap_of_agree step D x t.val
      (fun i => y ⟨i.val, lt_trans i.isLt t.isLt⟩)
      (fun i => congrFun hroll ⟨i.val, lt_trans i.isLt t.isLt⟩)
    rw [← hst]; exact congrFun hroll t
  · have hrec : ∀ (k : ℕ) (hk : k ≤ T) (i : Fin k),
        D i.val (arState step D i.val x) = y ⟨i.val, lt_of_lt_of_le i.isLt hk⟩ := fun k => by
      induction k with
      | zero => exact fun _ i => Fin.elim0 i
      | succ k ih =>
        intro hk i
        refine Fin.lastCases ?_ (fun j => ih (Nat.le_of_succ_le hk) j) i
        simp only [Fin.val_last]
        rw [arState_eq_prefixMap_of_agree step D x k _ (ih (Nat.le_of_succ_le hk))]
        exact htraj ⟨k, hk⟩
    exact funext (hrec T le_rfl)

/-- Every coarse response-pattern cell decomposes as the union of trajectory cells in its fiber. -/
theorem patternCell_eq_iUnion_trajectoryCell (step : X → V → X) (D : ℕ → X → V) (T : ℕ)
    (π : (Fin T → V) → P) (p : P) :
    PatternCell (arRollout step D T) π p =
      ⋃ (y : Fin T → V) (_ : π y = p), TrajectoryCell (prefixMap step) D T y := by
  ext x
  simp only [PatternCell, DecisionCell, Function.comp_apply, Set.mem_setOf_eq, Set.mem_iUnion,
    ← decisionCell_arRollout_eq_trajectoryCell]
  exact ⟨fun hp => ⟨arRollout step D T x, hp, rfl⟩, fun ⟨_, hy, heq⟩ => heq ▸ hy⟩

/-- Arbitrary homeomorphisms preserve path-connectedness of coarse response-pattern cells. -/
theorem patternCell_homeomorph_iff {T : ℕ} [TopologicalSpace X] [TopologicalSpace Y]
    (e : X ≃ₜ Y) (rollout : X → (Fin T → V)) (π : (Fin T → V) → P) (p : P) :
    IsPathConnected (PatternCell (rollout ∘ e.symm) π p) ↔
      IsPathConnected (PatternCell rollout π p) :=
  isPathConnected_decisionCell_homeomorph_iff e (π ∘ rollout) p

/-- **Emergent Pattern-Grain Disconnection Theorem:**
Explicit 2-step autoregressive witness on `ℝ` where every single-token cell and every trajectory
cell is convex and path-connected (`β₀ = 1`), yet the coarse response-pattern cell `π(y₀, y₁) = y₁`
is disconnected (`β₀ ≥ 2`), separated across `x = 0` by an IVT wall. -/
theorem emergent_pattern_grain_disconnection :
    let D₀ : ℝ → Bool := fun x => decide (0 < x)
    let D : ℕ → ℝ → Bool := fun _ x => decide (0 < x)
    let step : ℝ → Bool → ℝ := fun x b => if b then x - 1 else -x - 1
    let π : (Fin 2 → Bool) → Bool := fun y => y 1
    (∀ v : Bool, Convex ℝ (DecisionCell D₀ v) ∧ IsPathConnected (DecisionCell D₀ v)) ∧
    (∀ y : Fin 2 → Bool,
      Convex ℝ (TrajectoryCell (prefixMap step) D 2 y) ∧
      IsPathConnected (TrajectoryCell (prefixMap step) D 2 y)) ∧
    ((-2 : ℝ) ∈ PatternCell (arRollout step D 2) π true) ∧
    ((2 : ℝ) ∈ PatternCell (arRollout step D 2) π true) ∧
    ¬ CellJoined (π ∘ arRollout step D 2) true (-2) 2 ∧
    ¬ IsPathConnected (PatternCell (arRollout step D 2) π true) := by
  intro D₀ D step π
  have hD0 : ∀ v : Bool, Convex ℝ (DecisionCell D₀ v) ∧ IsPathConnected (DecisionCell D₀ v) := by
    intro v; cases v
    · rw [show DecisionCell D₀ false = Set.Iic (0 : ℝ) by ext x; simp [DecisionCell, D₀, Set.Iic]]
      exact ⟨convex_Iic 0, (convex_Iic 0).isPathConnected ⟨-1, by norm_num⟩⟩
    · rw [show DecisionCell D₀ true = Set.Ioi (0 : ℝ) by ext x; simp [DecisionCell, D₀, Set.Ioi]]
      exact ⟨convex_Ioi 0, (convex_Ioi 0).isPathConnected ⟨1, by norm_num⟩⟩
  have hroll_iff : ∀ (y : Fin 2 → Bool) (x : ℝ),
      arRollout step D 2 x = y ↔
        (decide (0 < x) = y 0 ∧ decide (0 < if 0 < x then x - 1 else -x - 1) = y 1) := fun y x => by
    constructor
    · intro h; exact ⟨by simpa [arRollout, arState, D] using congrFun h 0,
        by simpa [arRollout, arState, D, step] using congrFun h 1⟩
    · rintro ⟨h0, h1⟩; funext t; fin_cases t
      · simpa [arRollout, arState, D] using h0
      · simpa [arRollout, arState, D, step] using h1
  have htraj : ∀ y : Fin 2 → Bool,
      Convex ℝ (TrajectoryCell (prefixMap step) D 2 y) ∧
      IsPathConnected (TrajectoryCell (prefixMap step) D 2 y) := fun y => by
    rw [← decisionCell_arRollout_eq_trajectoryCell]
    cases h0 : y 0 <;> cases h1 : y 1
    · rw [show DecisionCell (arRollout step D 2) y = Set.Icc (-1 : ℝ) 0 by
        ext x; simp only [DecisionCell, Set.mem_setOf_eq, hroll_iff, h0, h1, Set.mem_Icc]
        by_cases hx : 0 < x
        · simp [hx]
        · simp [hx]; constructor
          · intro h; exact ⟨by linarith, by linarith⟩
          · intro h; linarith]
      exact ⟨convex_Icc _ _, (convex_Icc _ _).isPathConnected ⟨-1, le_rfl, by norm_num⟩⟩
    · rw [show DecisionCell (arRollout step D 2) y = Set.Iio (-1 : ℝ) by
        ext x; simp only [DecisionCell, Set.mem_setOf_eq, hroll_iff, h0, h1, Set.mem_Iio]
        by_cases hx : 0 < x
        · simp [hx]; linarith
        · simp [hx]; constructor <;> intro h <;> linarith]
      exact ⟨convex_Iio _, (convex_Iio _).isPathConnected ⟨-2, by norm_num⟩⟩
    · rw [show DecisionCell (arRollout step D 2) y = Set.Ioc (0 : ℝ) 1 by
        ext x; simp only [DecisionCell, Set.mem_setOf_eq, hroll_iff, h0, h1, Set.mem_Ioc]
        by_cases hx : 0 < x
        · simp [hx]
        · simp [hx]]
      exact ⟨convex_Ioc _ _, (convex_Ioc _ _).isPathConnected ⟨1, by norm_num, le_rfl⟩⟩
    · rw [show DecisionCell (arRollout step D 2) y = Set.Ioi (1 : ℝ) by
        ext x; simp only [DecisionCell, Set.mem_setOf_eq, hroll_iff, h0, h1, Set.mem_Ioi]
        by_cases hx : 0 < x
        · simp [hx]
        · simp [hx]; linarith]
      exact ⟨convex_Ioi _, (convex_Ioi _).isPathConnected ⟨2, by norm_num⟩⟩
  have hm2 : (-2 : ℝ) ∈ PatternCell (arRollout step D 2) π true := by
    simp only [PatternCell, DecisionCell, Function.comp_apply, Set.mem_setOf_eq, arRollout, arState,
      D, step, π]; norm_num
  have hp2 : (2 : ℝ) ∈ PatternCell (arRollout step D 2) π true := by
    simp only [PatternCell, DecisionCell, Function.comp_apply, Set.mem_setOf_eq, arRollout, arState,
      D, step, π]; norm_num
  have hdisc : ¬ CellJoined (π ∘ arRollout step D 2) true (-2) 2 :=
    separation_wall_disconnection (π ∘ arRollout step D 2) true id continuous_id (0 : ℝ)
      (by norm_num) (by norm_num) fun x hx => by
        subst hx; simp only [Function.comp_apply, arRollout, arState, D, step, π]; norm_num
  exact ⟨hD0, htraj, hm2, hp2, hdisc, fun hpc => hdisc (hpc.joinedIn (-2) hm2 2 hp2)⟩

end PrefixTreePullback

/-! ## Part II: Chain-of-Thought Time-to-Depth Parity Breakthrough -/

section TimeToDepthParityBreakthrough

/-- Möbius–Harsanyi interaction synergy of `f : Finset ι → ℝ` on subset `T`. -/
def mobiusSynergy {ι : Type*} (f : Finset ι → ℝ) (T : Finset ι) : ℝ :=
  ∑ U ∈ T.powerset, (-1 : ℝ) ^ (T.card - U.card) * f U

/-- A Boolean-cube function has multilinear degree `< k` if every Möbius synergy of order `≥ k`
vanishes. -/
def HasDegreeLt {ι : Type*} (g : Finset ι → ℝ) (k : ℕ) : Prop :=
  ∀ U : Finset ι, k ≤ U.card → mobiusSynergy g U = 0

/-- Canonical 3-bit parity function `parity3(S) = (-1)^|S|` on `Finset (Fin 3)`. -/
def parity3 (S : Finset (Fin 3)) : ℝ :=
  (-1 : ℝ) ^ S.card

private theorem mobiusSynergy_eq_sum_diff {ι : Type*} {f g : Finset ι → ℝ} {T : Finset ι}
    (hg : mobiusSynergy g T = 0) :
    mobiusSynergy f T = ∑ U ∈ T.powerset, (-1 : ℝ) ^ (T.card - U.card) * (f U - g U) := by
  have hlin : mobiusSynergy (fun U => f U - g U) T = mobiusSynergy f T - mobiusSynergy g T := by
    unfold mobiusSynergy; rw [← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun _ _ => by ring
  rw [hg, sub_zero] at hlin; exact hlin.symm

private theorem neg_one_pow_sq (n : ℕ) : ((-1 : ℝ) ^ n) ^ 2 = 1 := by
  rw [← pow_mul, mul_comm, pow_mul]; norm_num

private theorem mobius_synergy_degree_l2_floor {ι : Type*} (f g : Finset ι → ℝ) (T : Finset ι)
    (hg : mobiusSynergy g T = 0) :
    (mobiusSynergy f T) ^ 2 / (2 : ℝ) ^ T.card ≤ ∑ U ∈ T.powerset, (f U - g U) ^ 2 := by
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq T.powerset
    (fun U => (-1 : ℝ) ^ (T.card - U.card)) (fun U => f U - g U)
  have hsign_sq : ∑ U ∈ T.powerset, ((-1 : ℝ) ^ (T.card - U.card)) ^ 2 = (2 : ℝ) ^ T.card := by
    rw [Finset.sum_congr rfl fun U _ => neg_one_pow_sq (T.card - U.card),
      Finset.sum_const, Finset.card_powerset, nsmul_eq_mul, mul_one]; norm_cast
  rw [← mobiusSynergy_eq_sum_diff hg, hsign_sq] at hcs
  rw [div_le_iff₀ (by positivity)]; linarith

private theorem mobius_synergy_degree_linf_floor {ι : Type*} (f g : Finset ι → ℝ) (T : Finset ι)
    (hg : mobiusSynergy g T = 0) :
    ∃ U ∈ T.powerset, |mobiusSynergy f T| / (2 : ℝ) ^ T.card ≤ |f U - g U| := by
  have htri : |mobiusSynergy f T| ≤ ∑ U ∈ T.powerset, |f U - g U| := by
    rw [mobiusSynergy_eq_sum_diff hg]
    calc |∑ U ∈ T.powerset, (-1 : ℝ) ^ (T.card - U.card) * (f U - g U)|
        ≤ ∑ U ∈ T.powerset, |(-1 : ℝ) ^ (T.card - U.card) * (f U - g U)| :=
          Finset.abs_sum_le_sum_abs _ _
      _ = ∑ U ∈ T.powerset, |f U - g U| :=
          Finset.sum_congr rfl fun _ _ => by rw [abs_mul, abs_pow, abs_neg, abs_one, one_pow, one_mul]
  obtain ⟨Umax, hUmax, hmax_eq⟩ := Finset.exists_mem_eq_sup'
    ⟨∅, Finset.empty_mem_powerset T⟩ (fun U => |f U - g U|)
  have hsum_le : ∑ U ∈ T.powerset, |f U - g U| ≤ (2 : ℝ) ^ T.card * |f Umax - g Umax| := by
    calc ∑ U ∈ T.powerset, |f U - g U|
        ≤ ∑ _U ∈ T.powerset, |f Umax - g Umax| :=
          Finset.sum_le_sum fun U hU => hmax_eq ▸ Finset.le_sup' (fun V => |f V - g V|) hU
      _ = (2 : ℝ) ^ T.card * |f Umax - g Umax| := by
          rw [Finset.sum_const, Finset.card_powerset, nsmul_eq_mul]; norm_cast
  refine ⟨Umax, hUmax, ?_⟩
  rw [div_le_iff₀ (by positivity)]; linarith

private theorem indicator_synergy_eq_zero_of_lt_card {ι : Type*} [DecidableEq ι]
    (A T : Finset ι) (hcard : A.card < T.card) :
    mobiusSynergy (fun S => if A ⊆ S then (1 : ℝ) else 0) T = 0 := by
  by_cases hAT : A ⊆ T
  · have hdiff_ne : (T \ A).Nonempty := Finset.nonempty_iff_ne_empty.mpr fun hempty => by
      have := Finset.card_le_card (Finset.sdiff_eq_empty_iff_subset.mp hempty); omega
    obtain ⟨z, hz⟩ := hdiff_ne
    have hzT := (Finset.mem_sdiff.mp hz).1; have hzA := (Finset.mem_sdiff.mp hz).2
    let T' : Finset ι := T.erase z
    have hzT' : z ∉ T' := Finset.notMem_erase z T
    have hT_eq : T = insert z T' := (Finset.insert_erase hzT).symm
    have hT_card : T.card = T'.card + 1 := by rw [hT_eq, Finset.card_insert_of_notMem hzT']
    unfold mobiusSynergy
    have hpow : T.powerset = T'.powerset ∪ T'.powerset.image (insert z) := by
      conv_lhs => rw [hT_eq]; exact Finset.powerset_insert T' z
    have hdisj : Disjoint T'.powerset (T'.powerset.image (insert z)) :=
      Finset.disjoint_left.mpr fun U hU hUimg => by
        obtain ⟨V, _, rfl⟩ := Finset.mem_image.mp hUimg
        exact hzT' (Finset.mem_powerset.mp hU (Finset.mem_insert_self z V))
    have hinj : Set.InjOn (insert z) (T'.powerset : Set (Finset ι)) := fun U hU V hV heq => by
      have hzU : z ∉ U := fun h => hzT' (Finset.mem_powerset.mp hU h)
      have hzV : z ∉ V := fun h => hzT' (Finset.mem_powerset.mp hV h)
      simpa [Finset.erase_insert hzU, Finset.erase_insert hzV] using congrArg (fun W => W.erase z) heq
    rw [hpow, Finset.sum_union hdisj, Finset.sum_image hinj, ← Finset.sum_add_distrib]
    refine Finset.sum_eq_zero fun U hU => ?_
    have hzU : z ∉ U := fun h => hzT' (Finset.mem_powerset.mp hU h)
    have hU_le : U.card ≤ T'.card := Finset.card_le_card (Finset.mem_powerset.mp hU)
    have hsub_iff : A ⊆ insert z U ↔ A ⊆ U :=
      ⟨fun h a ha => (Finset.mem_insert.mp (h ha)).resolve_left fun hza => hzA (hza ▸ ha),
       fun h _ ha => Finset.mem_insert_of_mem (h ha)⟩
    have hexp : T.card - U.card = (T.card - (insert z U).card) + 1 := by
      rw [hT_card, Finset.card_insert_of_notMem hzU]; omega
    dsimp only; simp only [hsub_iff]; rw [hexp, pow_succ]; ring
  · unfold mobiusSynergy
    refine Finset.sum_eq_zero fun U hU => ?_
    simp [show ¬ A ⊆ U from fun h => hAT (h.trans (Finset.mem_powerset.mp hU))]

private theorem mobiusSynergy_sum_indicator_zero {ι α : Type*} [DecidableEq ι] (s : Finset α)
    (w : α → ℝ) (A : α → Finset ι) (T : Finset ι) (hcard : ∀ a ∈ s, (A a).card < T.card) :
    mobiusSynergy (fun S => ∑ a ∈ s, w a * (if A a ⊆ S then (1 : ℝ) else 0)) T = 0 := by
  unfold mobiusSynergy
  have hswap :
      ∑ U ∈ T.powerset, (-1 : ℝ) ^ (T.card - U.card) * ∑ a ∈ s, w a * (if A a ⊆ U then (1 : ℝ) else 0) =
        ∑ a ∈ s, w a * mobiusSynergy (fun S => if A a ⊆ S then (1 : ℝ) else 0) T := by
    calc ∑ U ∈ T.powerset, (-1 : ℝ) ^ (T.card - U.card) * ∑ a ∈ s, w a * (if A a ⊆ U then (1 : ℝ) else 0)
        = ∑ U ∈ T.powerset, ∑ a ∈ s, w a * ((-1 : ℝ) ^ (T.card - U.card) * (if A a ⊆ U then (1 : ℝ) else 0)) :=
          Finset.sum_congr rfl fun _ _ => by rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun _ _ => by ring
      _ = ∑ a ∈ s, w a * mobiusSynergy (fun S => if A a ⊆ S then (1 : ℝ) else 0) T := by
          rw [Finset.sum_comm]; exact Finset.sum_congr rfl fun _ _ => by rw [← Finset.mul_sum]; rfl
  rw [hswap]
  exact Finset.sum_eq_zero fun a ha => by rw [indicator_synergy_eq_zero_of_lt_card (A a) T (hcard a ha), mul_zero]

private theorem quadratic_cube_hasDegreeLt_three {ι : Type*} [DecidableEq ι]
    (c : ℝ) (u : ι → ℝ) (Q : ι → ι → ℝ) :
    HasDegreeLt (fun S : Finset ι => c + (∑ i ∈ S, u i) + ∑ i ∈ S, ∑ j ∈ S, Q i j) 3 := by
  intro T hT
  have hconst : mobiusSynergy (fun _ : Finset ι => c) T = 0 := by
    have h := mobiusSynergy_sum_indicator_zero ({()} : Finset Unit) (fun _ => c) (fun _ => ∅) T
      (fun _ _ => by simp only [Finset.card_empty]; omega)
    simpa [mobiusSynergy] using h
  have hlin : mobiusSynergy (fun S : Finset ι => ∑ i ∈ S, u i) T = 0 := by
    have h0 := mobiusSynergy_sum_indicator_zero T u (fun i => {i}) T
      (fun _ _ => by simp only [Finset.card_singleton]; omega)
    unfold mobiusSynergy at h0 ⊢
    rw [← h0]; refine Finset.sum_congr rfl fun U hU => congrArg _ ?_
    dsimp only
    have hUT := Finset.mem_powerset.mp hU
    calc ∑ i ∈ U, u i = ∑ i ∈ U, u i * (if ({i} : Finset ι) ⊆ U then (1 : ℝ) else 0) :=
          Finset.sum_congr rfl fun _ hi => by simp [Finset.singleton_subset_iff.mpr hi]
      _ = ∑ i ∈ T, u i * (if ({i} : Finset ι) ⊆ U then (1 : ℝ) else 0) :=
          Finset.sum_subset hUT fun _ _ hiU => by simp [Finset.singleton_subset_iff, hiU]
  have hquad : mobiusSynergy (fun S : Finset ι => ∑ i ∈ S, ∑ j ∈ S, Q i j) T = 0 := by
    have h0 := mobiusSynergy_sum_indicator_zero (T ×ˢ T) (fun p => Q p.1 p.2) (fun p => {p.1, p.2}) T
      (fun p _ => by have := Finset.card_le_two (a := p.1) (b := p.2); omega)
    unfold mobiusSynergy at h0 ⊢
    rw [← h0]; refine Finset.sum_congr rfl fun U hU => congrArg _ ?_
    dsimp only
    have hUT := Finset.mem_powerset.mp hU
    rw [Finset.sum_product]
    have hsub : ∀ i ∈ U, ∑ j ∈ U, Q i j =
        ∑ j ∈ T, Q i j * (if ({i, j} : Finset ι) ⊆ U then (1 : ℝ) else 0) := fun i hi => by
      calc ∑ j ∈ U, Q i j
          = ∑ j ∈ U, Q i j * (if ({i, j} : Finset ι) ⊆ U then (1 : ℝ) else 0) :=
            Finset.sum_congr rfl fun j hj => by
              have hpair : ({i, j} : Finset ι) ⊆ U := fun x hx => by
                rcases Finset.mem_insert.mp hx with rfl | hx'
                · exact hi
                · rw [Finset.mem_singleton.mp hx']; exact hj
              simp [hpair]
        _ = ∑ j ∈ T, Q i j * (if ({i, j} : Finset ι) ⊆ U then (1 : ℝ) else 0) :=
            Finset.sum_subset hUT fun j _ hjU => by
              simp [show ¬ ({i, j} : Finset ι) ⊆ U from fun h =>
                hjU (h (Finset.mem_insert_of_mem (Finset.mem_singleton_self j)))]
    calc ∑ i ∈ U, ∑ j ∈ U, Q i j
        = ∑ i ∈ U, ∑ j ∈ T, Q i j * (if ({i, j} : Finset ι) ⊆ U then (1 : ℝ) else 0) :=
          Finset.sum_congr rfl hsub
      _ = ∑ i ∈ T, ∑ j ∈ T, Q i j * (if ({i, j} : Finset ι) ⊆ U then (1 : ℝ) else 0) :=
          Finset.sum_subset hUT fun i _ hiU => Finset.sum_eq_zero fun j _ => by
            simp [show ¬ ({i, j} : Finset ι) ⊆ U from fun h => hiU (h (Finset.mem_insert_self i {j}))]
  unfold mobiusSynergy at hconst hlin hquad ⊢
  have hsplit : ∑ U ∈ T.powerset,
      (-1 : ℝ) ^ (T.card - U.card) * (c + (∑ i ∈ U, u i) + ∑ i ∈ U, ∑ j ∈ U, Q i j) =
      (∑ U ∈ T.powerset, (-1 : ℝ) ^ (T.card - U.card) * c) +
      (∑ U ∈ T.powerset, (-1 : ℝ) ^ (T.card - U.card) * ∑ i ∈ U, u i) +
      (∑ U ∈ T.powerset, (-1 : ℝ) ^ (T.card - U.card) * ∑ i ∈ U, ∑ j ∈ U, Q i j) := by
    rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun _ _ => by ring
  rw [hsplit, hconst, hlin, hquad]; ring

/-- **Cubic-vs-Quadratic Bilinear Realizability Wall:**
3-bit parity carries exact cubic Möbius synergy `mobiusSynergy parity3 univ = -8`, forcing every
quadratic/bilinear readout `q(S) = c + ∑_{i ∈ S} u_i + ∑_{i, j ∈ S} Q i j` on `{0, 1}³` to suffer
exact `L²` error `≥ 8` and `L∞` worst-corner error `≥ 1`. -/
theorem parity3_unattainable_by_quadratic_bilinear (c : ℝ) (u : Fin 3 → ℝ) (Q : Fin 3 → Fin 3 → ℝ) :
    let q : Finset (Fin 3) → ℝ := fun S => c + (∑ i ∈ S, u i) + ∑ i ∈ S, ∑ j ∈ S, Q i j
    mobiusSynergy parity3 Finset.univ = -8 ∧
    (8 : ℝ) ≤ ∑ U : Finset (Fin 3), (parity3 U - q U) ^ 2 ∧
    ∃ U : Finset (Fin 3), (1 : ℝ) ≤ |parity3 U - q U| := by
  intro q
  have hcard : (Finset.univ : Finset (Fin 3)).card = 3 := by simp
  have hΔ : mobiusSynergy parity3 Finset.univ = -8 := by
    unfold mobiusSynergy parity3
    simp only [hcard, Finset.powerset_univ]
    have hterm : ∀ U : Finset (Fin 3), (-1 : ℝ) ^ (3 - U.card) * (-1 : ℝ) ^ U.card = -1 := fun U => by
      rw [← pow_add, Nat.sub_add_cancel (by simpa using Finset.card_le_univ U)]; norm_num
    rw [Finset.sum_congr rfl fun U _ => hterm U, Finset.sum_const, Finset.card_univ,
      Fintype.card_finset, Fintype.card_fin]; norm_num
  have hq0 : mobiusSynergy q Finset.univ = 0 := quadratic_cube_hasDegreeLt_three c u Q Finset.univ (by simp)
  have hl2 := mobius_synergy_degree_l2_floor parity3 q Finset.univ hq0
  have hlinf := mobius_synergy_degree_linf_floor parity3 q Finset.univ hq0
  rw [hΔ, hcard, Finset.powerset_univ] at hl2 hlinf
  obtain ⟨U, _, hU⟩ := hlinf
  exact ⟨hΔ, by norm_num at hl2; exact hl2, ⟨U, by norm_num at hU; exact hU⟩⟩

/-- Worst-case needle attention mass at context length `N`, inverse temperature `β`, and minimum
needle-over-distractor logit gap `Δ`: `1 / (1 + (N - 1) exp(-β Δ))`. -/
noncomputable def needleMassBound (N : ℕ) (β Δ : ℝ) : ℝ :=
  1 / (1 + ((N : ℝ) - 1) * Real.exp (-(β * Δ)))

/-- Sharp `log N` logit-margin threshold for single-step Softmax needle mass. -/
theorem needle_mass_ge_iff_log_margin {N : ℕ} (hN : 2 ≤ N) (β Δ : ℝ)
    {τ : ℝ} (hτ0 : 0 < τ) (hτ1 : τ < 1) :
    τ ≤ needleMassBound N β Δ ↔ Real.log ((τ / (1 - τ)) * ((N : ℝ) - 1)) ≤ β * Δ := by
  have hN1_pos : (0 : ℝ) < (N : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (N : ℝ) := Nat.ofNat_le_cast.mpr hN
    linarith
  have h1τ_pos : 0 < 1 - τ := sub_pos.mpr hτ1
  have hden_pos : 0 < 1 + ((N : ℝ) - 1) * Real.exp (-(β * Δ)) := by positivity
  have harg_pos : 0 < (τ / (1 - τ)) * ((N : ℝ) - 1) := by positivity
  unfold needleMassBound
  rw [le_div_iff₀ hden_pos, Real.log_le_iff_le_exp harg_pos]
  constructor
  · intro h
    have h1 : τ * ((N : ℝ) - 1) * Real.exp (-(β * Δ)) ≤ 1 - τ := by linarith
    have h2 : (τ / (1 - τ)) * ((N : ℝ) - 1) * Real.exp (-(β * Δ)) ≤ 1 := by
      rw [div_mul_eq_mul_div, div_mul_eq_mul_div, div_le_one h1τ_pos]
      exact h1
    have hmul := mul_le_mul_of_nonneg_right h2 (Real.exp_pos (β * Δ)).le
    rw [mul_assoc, ← Real.exp_add, neg_add_cancel, Real.exp_zero, mul_one, one_mul] at hmul
    exact hmul
  · intro h
    have hmul := mul_le_mul_of_nonneg_right h (Real.exp_pos (-(β * Δ))).le
    rw [← Real.exp_add, add_neg_cancel, Real.exp_zero] at hmul
    have h1 : τ * ((N : ℝ) - 1) * Real.exp (-(β * Δ)) ≤ 1 - τ := by
      rw [div_mul_eq_mul_div, div_mul_eq_mul_div, div_le_one h1τ_pos] at hmul
      exact hmul
    linarith

/-- Constant-temperature long-context dispersion: `needleMassBound N β Δ → 0` as `N → ∞`. -/
theorem needle_mass_const_temp_tendsto_zero (β Δ : ℝ) :
    Tendsto (fun N : ℕ => needleMassBound N β Δ) atTop (nhds 0) := by
  unfold needleMassBound
  have hcast : Tendsto (fun N : ℕ => (N : ℝ)) atTop atTop := tendsto_natCast_atTop_atTop
  have hsub : Tendsto (fun N : ℕ => (N : ℝ) - 1) atTop atTop :=
    hcast.atTop_add tendsto_const_nhds
  have hmul : Tendsto (fun N : ℕ => ((N : ℝ) - 1) * Real.exp (-(β * Δ))) atTop atTop :=
    hsub.atTop_mul_const (Real.exp_pos _)
  have hden : Tendsto (fun N : ℕ => 1 + ((N : ℝ) - 1) * Real.exp (-(β * Δ))) atTop atTop :=
    tendsto_const_nhds.add_atTop hmul
  exact tendsto_const_nhds.div_atTop hden

/-- Constant-width 1-bit CoT state transition: keeps the read-only input bits `x` and stores the
emitted 1-bit CoT token `b` as the running parity scratchpad. -/
def parityCoTStep {n : ℕ} (s : (Fin n → Bool) × Bool) (b : Bool) : (Fin n → Bool) × Bool :=
  (s.1, b)

/-- Constant-depth 1-bit CoT step policy: at step `t < n`, emits `xor acc (x t)`; thereafter holds
`acc`. -/
def parityCoTPolicy {n : ℕ} (t : ℕ) (s : (Fin n → Bool) × Bool) : Bool :=
  if h : t < n then xor s.2 (s.1 ⟨t, h⟩) else s.2

/-- Exact prefix XOR of the first `k ≤ n` bits of `x : Fin n → Bool`. -/
def prefixXor {n : ℕ} (x : Fin n → Bool) : (k : ℕ) → k ≤ n → Bool
  | 0, _ => false
  | k + 1, hk => xor (prefixXor x k (Nat.le_of_succ_le hk)) (x ⟨k, hk⟩)

/-- Exact `n`-bit Boolean parity of `x : Fin n → Bool`. -/
def boolParity {n : ℕ} (x : Fin n → Bool) : Bool :=
  prefixXor x n le_rfl

/-- Signed `{+1, -1}` encoding of a parity bit (`false ↦ +1`, `true ↦ -1`). -/
def paritySign (b : Bool) : ℝ :=
  if b then -1 else 1

theorem paritySign_xor (a b : Bool) :
    paritySign (xor a b) = paritySign a * paritySign b := by
  cases a <;> cases b <;> norm_num [paritySign]

/-- At every step `k ≤ n`, `arState parityCoTStep parityCoTPolicy k (x, false)` holds the exact
prefix XOR `prefixXor x k hk`. -/
theorem parityCoT_arState_exact {n : ℕ} (x : Fin n → Bool) :
    ∀ (k : ℕ) (hk : k ≤ n),
      arState parityCoTStep parityCoTPolicy k (x, false) = (x, prefixXor x k hk)
  | 0, _ => rfl
  | k + 1, hk => by
    dsimp only [arState]
    rw [parityCoT_arState_exact x k (Nat.le_of_succ_le hk)]
    unfold parityCoTStep parityCoTPolicy
    simp only [show k < n from hk, ↓reduceDIte]; rfl

/-- For every `n ≥ 1` and every `x : Fin n → Bool`, the `n`-th (final) CoT token emitted by
`arRollout parityCoTStep parityCoTPolicy n (x, false)` equals `boolParity x` identically. -/
theorem parityCoT_final_token_exact {n : ℕ} (hn : 1 ≤ n) (x : Fin n → Bool) :
    arRollout parityCoTStep parityCoTPolicy n (x, false) ⟨n - 1, by omega⟩ = boolParity x := by
  obtain ⟨m, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (by omega : n ≠ 0)
  dsimp only [arRollout, boolParity]
  have hsub : m + 1 - 1 = m := Nat.add_sub_cancel m 1
  simp only [hsub, parityCoT_arState_exact x m (Nat.le_succ m)]
  unfold parityCoTPolicy
  simp only [Nat.lt_succ_self m, ↓reduceDIte]; rfl

theorem paritySign_prefixXor_eq_neg_one_pow {n : ℕ} (x : Fin n → Bool) :
    ∀ (k : ℕ) (hk : k ≤ n),
      paritySign (prefixXor x k hk) =
        (-1 : ℝ) ^ (Finset.univ.filter (fun i : Fin n => i.val < k ∧ x i = true)).card
  | 0, _ => by simp [prefixXor, paritySign]
  | k + 1, hk => by
    dsimp only [prefixXor]
    rw [paritySign_xor, paritySign_prefixXor_eq_neg_one_pow x k (Nat.le_of_succ_le hk)]
    let Sk : Finset (Fin n) := Finset.univ.filter (fun i : Fin n => i.val < k ∧ x i = true)
    let Sk1 : Finset (Fin n) := Finset.univ.filter (fun i : Fin n => i.val < k + 1 ∧ x i = true)
    change (-1 : ℝ) ^ Sk.card * paritySign (x ⟨k, hk⟩) = (-1 : ℝ) ^ Sk1.card
    cases hx : x ⟨k, hk⟩
    · have hEq : Sk1 = Sk := by
        ext i; simp only [Sk, Sk1, Finset.mem_filter, Finset.mem_univ, true_and]
        refine ⟨fun ⟨hlt, hxt⟩ => ⟨by
          by_contra hge
          have hval : i.val = k := by omega
          have hEq_i : i = ⟨k, hk⟩ := Fin.ext hval
          rw [hEq_i, hx] at hxt; exact Bool.false_ne_true hxt, hxt⟩,
          fun ⟨hlt, hxt⟩ => ⟨Nat.lt_succ_of_lt hlt, hxt⟩⟩
      rw [hEq]; simp [paritySign]
    · have hEq : Sk1 = insert ⟨k, hk⟩ Sk := by
        ext i; simp only [Sk, Sk1, Finset.mem_insert, Finset.mem_filter, Finset.mem_univ, true_and]
        refine ⟨fun ⟨hlt, hxt⟩ => by
          by_cases heq : i.val = k
          · exact Or.inl (Fin.ext heq)
          · exact Or.inr ⟨by omega, hxt⟩,
          fun h => h.elim (fun h => h ▸ ⟨Nat.lt_succ_self k, hx⟩)
            (fun ⟨hlt, hxt⟩ => ⟨Nat.lt_succ_of_lt hlt, hxt⟩)⟩
      rw [hEq, Finset.card_insert_of_notMem (by simp [Sk]), pow_succ]; simp [paritySign]

/-- Signed `n`-bit Boolean parity identity: `paritySign (boolParity x) = (-1)^(|{i | x i = true}|)`. -/
theorem paritySign_boolParity_eq_neg_one_pow {n : ℕ} (x : Fin n → Bool) :
    paritySign (boolParity x) =
      (-1 : ℝ) ^ (Finset.univ.filter (fun i : Fin n => x i = true)).card := by
  unfold boolParity
  rw [paritySign_prefixXor_eq_neg_one_pow x n le_rfl]
  congr 2; ext i; simp

/-- **Exact `n`-Bit Parity via Constant-Width 1-Bit CoT:**
For every `n ≥ 1` and every `x : Fin n → Bool`, `n` steps of 1-bit CoT emit the exact signed
`n`-bit parity `(-1)^(|{i | x i = true}|)`. -/
theorem parityCoT_nbit_exact_sign {n : ℕ} (hn : 1 ≤ n) (x : Fin n → Bool) :
    paritySign (arRollout parityCoTStep parityCoTPolicy n (x, false) ⟨n - 1, by omega⟩) =
      (-1 : ℝ) ^ (Finset.univ.filter (fun i : Fin n => x i = true)).card := by
  rw [parityCoT_final_token_exact hn x, paritySign_boolParity_eq_neg_one_pow x]

/-- **Exact 3-Bit Parity Realization (`parity3`):**
3 steps of constant-width 1-bit CoT realize `parity3 S` with exact `0` error on every
`S : Finset (Fin 3)`. -/
theorem parityCoT_3bit_realizes_parity3 (S : Finset (Fin 3)) :
    paritySign (arRollout parityCoTStep parityCoTPolicy 3 (fun i => decide (i ∈ S), false)
      ⟨2, by omega⟩) = parity3 S := by
  rw [parityCoT_nbit_exact_sign (n := 3) (by omega) (fun i => decide (i ∈ S))]
  unfold parity3; congr 2; ext i; simp

/-- **CoT Breaks the Quadratic / Bilinear Parity Wall:**
1. 3 steps of constant-depth, constant-width 1-bit CoT realize `parity3 S` with exact `0` error
   across all `8` corners of `{0, 1}³`;
2. By contrast, every single-layer quadratic/bilinear readout
   `q(S) = c + ∑_{i ∈ S} u_i + ∑_{i, j ∈ S} Q i j` incurs exact `L² ≥ 8` and worst-corner `L∞ ≥ 1`. -/
theorem cot_breaks_quadratic_bilinear_parity_wall
    (c : ℝ) (u : Fin 3 → ℝ) (Q : Fin 3 → Fin 3 → ℝ) :
    (∀ S : Finset (Fin 3),
      paritySign (arRollout parityCoTStep parityCoTPolicy 3 (fun i => decide (i ∈ S), false)
        ⟨2, by omega⟩) = parity3 S) ∧
    (let q : Finset (Fin 3) → ℝ := fun S => c + (∑ i ∈ S, u i) + ∑ i ∈ S, ∑ j ∈ S, Q i j
     mobiusSynergy parity3 Finset.univ = -8 ∧
     (8 : ℝ) ≤ ∑ U : Finset (Fin 3), (parity3 U - q U) ^ 2 ∧
     ∃ U : Finset (Fin 3), (1 : ℝ) ≤ |parity3 U - q U|) :=
  ⟨parityCoT_3bit_realizes_parity3, parity3_unattainable_by_quadratic_bilinear c u Q⟩

/-- **CoT Breaks Fixed-Temperature Single-Step Attention Dispersion:**
1. For every `n ≥ 1`, `n` steps of constant-width 1-bit CoT compute exact `n`-bit parity
   `(-1)^(|{i | x i = true}|)` with `0` error on every `x : Fin n → Bool`;
2. By contrast, for any fixed inverse temperature `β_fixed` and fixed logit gap `Δ_fixed`,
   single-step Softmax attention needle mass `needleMassBound N β_fixed Δ_fixed` disperses to `0`
   as `N → ∞`, forcing logarithmic logit-margin growth
   `log ((τ / (1 - τ)) * (N - 1)) ≤ β_fixed * Δ_fixed`. -/
theorem cot_breaks_fixed_temp_single_step_attention_wall (β_fixed Δ_fixed : ℝ) :
    (∀ (n : ℕ) (hn : 1 ≤ n) (x : Fin n → Bool),
      paritySign (arRollout parityCoTStep parityCoTPolicy n (x, false) ⟨n - 1, by omega⟩) =
        (-1 : ℝ) ^ (Finset.univ.filter (fun i : Fin n => x i = true)).card) ∧
    Tendsto (fun N : ℕ => needleMassBound N β_fixed Δ_fixed) atTop (nhds 0) ∧
    (∀ {N : ℕ}, 2 ≤ N → ∀ {τ : ℝ}, 0 < τ → τ < 1 →
      (τ ≤ needleMassBound N β_fixed Δ_fixed ↔
        Real.log ((τ / (1 - τ)) * ((N : ℝ) - 1)) ≤ β_fixed * Δ_fixed)) :=
  ⟨fun _ hn x => parityCoT_nbit_exact_sign hn x,
   needle_mass_const_temp_tendsto_zero β_fixed Δ_fixed,
   fun {_} hN {_} hτ0 hτ1 => needle_mass_ge_iff_log_margin hN β_fixed Δ_fixed hτ0 hτ1⟩

end TimeToDepthParityBreakthrough

/-! ## Part III: Exponential Topological Amplification From Convex CoT Steps -/

section ExponentialCoTTopologicalAmplification

/-- 1-D one-hidden-layer ReLU MLP with `m` hidden neurons and an arbitrary linear skip term `u * x`:
`f(x) = c + u * x + ∑_{i : Fin m} a_i * max 0 (w_i * x + b_i)`. -/
noncomputable def relu1DSkip {m : ℕ} (c u : ℝ) (a w b : Fin m → ℝ) (x : ℝ) : ℝ :=
  c + u * x + ∑ i : Fin m, a i * max 0 (w i * x + b i)

theorem relu1DSkip_continuous {m : ℕ} (c u : ℝ) (a w b : Fin m → ℝ) :
    Continuous (relu1DSkip c u a w b) :=
  (continuous_const.add (continuous_const.mul continuous_id)).add
    (continuous_finsetSum Finset.univ fun _ _ =>
      continuous_const.mul (continuous_const.max ((continuous_const.mul continuous_id).add continuous_const)))

private theorem relu_neuron_affine_of_no_breakpoint (w b p q s : ℝ)
    (hpq : p < q) (hs0 : 0 ≤ s) (hs1 : s ≤ 1)
    (hno : ¬ (w ≠ 0 ∧ -b / w ∈ Set.Ioo p q)) :
    max 0 (w * ((1 - s) * p + s * q) + b) =
      (1 - s) * max 0 (w * p + b) + s * max 0 (w * q + b) := by
  by_cases hw0 : w = 0
  · simp only [hw0, zero_mul, zero_add]; ring
  · have hcases : -b / w ≤ p ∨ q ≤ -b / w := by
      by_contra h; push Not at h; exact hno ⟨hw0, h⟩
    have hsgn : (w * p + b ≤ 0 ∧ w * q + b ≤ 0) ∨ (0 ≤ w * p + b ∧ 0 ≤ w * q + b) := by
      rcases lt_or_gt_of_ne hw0 with hw_neg | hw_pos
      · have heq : -b / w = b / (-w) := by field_simp [hw_neg.ne]
        rcases hcases with hle | hge
        · have hp_le : w * p + b ≤ 0 := by linarith [(div_le_iff₀ (neg_pos.mpr hw_neg)).mp (heq ▸ hle)]
          exact Or.inl ⟨hp_le, by nlinarith⟩
        · have hq_ge : 0 ≤ w * q + b := by linarith [(le_div_iff₀ (neg_pos.mpr hw_neg)).mp (heq ▸ hge)]
          exact Or.inr ⟨by nlinarith, hq_ge⟩
      · rcases hcases with hle | hge
        · have hp_ge : 0 ≤ w * p + b := by linarith [(div_le_iff₀ hw_pos).mp hle]
          exact Or.inr ⟨hp_ge, by nlinarith⟩
        · have hq_le : w * q + b ≤ 0 := by linarith [(le_div_iff₀ hw_pos).mp hge]
          exact Or.inl ⟨by nlinarith, hq_le⟩
    rcases hsgn with ⟨hp_le, hq_le⟩ | ⟨hp_ge, hq_ge⟩
    · have hx_le : w * ((1 - s) * p + s * q) + b ≤ 0 := by
        have : w * ((1 - s) * p + s * q) + b = (1 - s) * (w * p + b) + s * (w * q + b) := by ring
        nlinarith
      rw [max_eq_left hx_le, max_eq_left hp_le, max_eq_left hq_le]; ring
    · have hx_ge : 0 ≤ w * ((1 - s) * p + s * q) + b := by
        have : w * ((1 - s) * p + s * q) + b = (1 - s) * (w * p + b) + s * (w * q + b) := by ring
        nlinarith
      rw [max_eq_right hx_ge, max_eq_right hp_ge, max_eq_right hq_ge]; ring

private theorem relu1DSkip_affine_of_no_breakpoint {m : ℕ} (c u : ℝ) (a w b : Fin m → ℝ)
    {p q : ℝ} (hpq : p < q)
    (hno : ∀ i : Fin m, ¬ (w i ≠ 0 ∧ -b i / w i ∈ Set.Ioo p q))
    {s : ℝ} (hs0 : 0 ≤ s) (hs1 : s ≤ 1) :
    relu1DSkip c u a w b ((1 - s) * p + s * q) =
      (1 - s) * relu1DSkip c u a w b p + s * relu1DSkip c u a w b q := by
  unfold relu1DSkip
  have hsum : (∑ i : Fin m, a i * max 0 (w i * ((1 - s) * p + s * q) + b i)) =
      (1 - s) * (∑ i : Fin m, a i * max 0 (w i * p + b i)) +
      s * (∑ i : Fin m, a i * max 0 (w i * q + b i)) := by
    rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [relu_neuron_affine_of_no_breakpoint (w i) (b i) p q s hpq hs0 hs1 (hno i)]; ring
  rw [hsum]; ring

private theorem exists_strict_root_of_sign_change {f : ℝ → ℝ} (hf : Continuous f) {x y : ℝ}
    (hxy : x < y) (hsign : f x * f y < 0) :
    ∃ r ∈ Set.Ioo x y, f r = 0 := by
  have hx_ne : f x ≠ 0 := fun h0 => by rw [h0, zero_mul] at hsign; exact lt_irrefl 0 hsign
  have hy_ne : f y ≠ 0 := fun h0 => by rw [h0, mul_zero] at hsign; exact lt_irrefl 0 hsign
  rcases lt_or_gt_of_ne hx_ne with hx_neg | hx_pos
  · obtain ⟨r, hr_Icc, hfr⟩ := intermediate_value_Icc hxy.le hf.continuousOn
      ⟨hx_neg.le, (by nlinarith : 0 < f y).le⟩
    exact ⟨r, ⟨lt_of_le_of_ne hr_Icc.1 fun h => hx_ne (h ▸ hfr),
      lt_of_le_of_ne hr_Icc.2 fun h => hy_ne (h ▸ hfr)⟩, hfr⟩
  · have h0_mem : (0 : ℝ) ∈ Set.Icc (-f x) (-f y) := ⟨by linarith, by linarith [(by nlinarith : f y < 0)]⟩
    obtain ⟨r, hr_Icc, hfr⟩ := intermediate_value_Icc hxy.le hf.neg.continuousOn h0_mem
    have hfr0 : f r = 0 := by simpa [Pi.neg_apply] using hfr
    exact ⟨r, ⟨lt_of_le_of_ne hr_Icc.1 fun h => hx_ne (h ▸ hfr0),
      lt_of_le_of_ne hr_Icc.2 fun h => hy_ne (h ▸ hfr0)⟩, hfr0⟩

/-- **Exact Alternating-Island 1-Layer ReLU Width Lower Bound:**
If a 1-hidden-layer ReLU MLP with `m` hidden neurons (even with an arbitrary linear skip `u * x`)
undergoes `N` strict sign flips along `t 0 < t 1 < ... < t N` (`f(t_k) * f(t_{k+1}) < 0`), then
`N ≤ m + 1`. -/
theorem alternating_islands_relu_width_lower_bound {m N : ℕ} (c u : ℝ) (a w b : Fin m → ℝ)
    (t : Fin (N + 1) → ℝ) (ht : StrictMono t)
    (halt : ∀ k : Fin N,
      relu1DSkip c u a w b (t k.castSucc) * relu1DSkip c u a w b (t k.succ) < 0) :
    N ≤ m + 1 := by
  by_cases hN0 : N = 0
  · omega
  · have hroot : ∀ k : Fin N, ∃ r ∈ Set.Ioo (t k.castSucc) (t k.succ),
        relu1DSkip c u a w b r = 0 := fun k =>
      exists_strict_root_of_sign_change (relu1DSkip_continuous c u a w b)
        (ht (by show k.val < k.val + 1; omega)) (halt k)
    let r : Fin N → ℝ := fun k => Classical.choose (hroot k)
    have hr_spec : ∀ k : Fin N,
        r k ∈ Set.Ioo (t k.castSucc) (t k.succ) ∧ relu1DSkip c u a w b (r k) = 0 :=
      fun k => Classical.choose_spec (hroot k)
    have hr_mono : StrictMono r := fun k₁ k₂ hlt => by
      have h1 := (hr_spec k₁).1.2
      have h2 := ht.monotone (show k₁.succ ≤ k₂.castSucc from hlt)
      have h3 := (hr_spec k₂).1.1
      linarith
    have hbp : ∀ j : Fin (N - 1), ∃ i : Fin m,
        w i ≠ 0 ∧ -b i / w i ∈ Set.Ioo (r ⟨j.val, by omega⟩) (r ⟨j.val + 1, by omega⟩) := by
      intro j
      let kL : Fin N := ⟨j.val, by omega⟩
      let kR : Fin N := ⟨j.val + 1, by omega⟩
      have hr_lt : r kL < r kR := hr_mono (Fin.mk_lt_mk.mpr (Nat.lt_succ_self j.val))
      by_contra hnone; push Not at hnone
      let tm : ℝ := t ⟨j.val + 1, by omega⟩
      have htm_lo : r kL < tm := (hr_spec kL).1.2
      have htm_hi : tm < r kR := (hr_spec kR).1.1
      let s : ℝ := (tm - r kL) / (r kR - r kL)
      have hden : 0 < r kR - r kL := sub_pos.mpr hr_lt
      have hs0 : 0 ≤ s := div_nonneg (sub_pos.mpr htm_lo).le hden.le
      have hs1 : s ≤ 1 := (div_le_one hden).mpr (by linarith)
      have hcomb : (1 - s) * r kL + s * r kR = tm := by dsimp only [s]; field_simp [hden.ne']; ring
      have haff := relu1DSkip_affine_of_no_breakpoint c u a w b hr_lt
        (fun i hi => hnone i hi.1 hi.2) hs0 hs1
      rw [hcomb, (hr_spec kL).2, (hr_spec kR).2] at haff
      have hflip := halt kL
      change relu1DSkip c u a w b (t kL.castSucc) * relu1DSkip c u a w b tm < 0 at hflip
      rw [show relu1DSkip c u a w b tm = 0 by linarith, mul_zero] at hflip
      exact lt_irrefl 0 hflip
    let hit : Fin (N - 1) → Fin m := fun j => Classical.choose (hbp j)
    have hhit_spec : ∀ j : Fin (N - 1),
        w (hit j) ≠ 0 ∧
        -b (hit j) / w (hit j) ∈ Set.Ioo (r ⟨j.val, by omega⟩) (r ⟨j.val + 1, by omega⟩) :=
      fun j => Classical.choose_spec (hbp j)
    have hne_of_lt : ∀ {j₁ j₂ : Fin (N - 1)}, j₁.val < j₂.val → hit j₁ ≠ hit j₂ := fun {j₁ j₂} hlt heq => by
      have h1 := (hhit_spec j₁).2.2
      have h2 : r ⟨j₁.val + 1, by omega⟩ ≤ r ⟨j₂.val, by omega⟩ :=
        hr_mono.monotone (by show j₁.val + 1 ≤ j₂.val; omega)
      have h3 := (hhit_spec j₂).2.1
      rw [heq] at h1; linarith
    have hhit_inj : Function.Injective hit := fun j₁ j₂ heq => by_contra fun hne => by
      rcases lt_or_gt_of_ne (fun h => hne (Fin.ext h)) with hlt | hlt
      · exact hne_of_lt hlt heq
      · exact hne_of_lt hlt heq.symm
    have hcard := Fintype.card_le_of_injective hit hhit_inj
    simp only [Fintype.card_fin] at hcard; omega

/-- Affine 1-bit dyadic bisection transition: `z ↦ 2z - 1` if `b = true`, `z ↦ 2z` if `b = false`. -/
def dyadicCoTStep (z : ℝ) (b : Bool) : ℝ :=
  if b then 2 * z - 1 else 2 * z

/-- Purely linear/convex single-threshold 1-bit CoT policy `decide (1 / 2 ≤ z)`. -/
noncomputable def dyadicCoTPolicy (_t : ℕ) (z : ℝ) : Bool :=
  decide (1 / 2 ≤ z)

/-- The `k`-th dyadic midpoint `(2k + 1) / 2^(T + 1) ∈ (0, 1)` at depth `T`. -/
noncomputable def dyadicMid (T k : ℕ) : ℝ :=
  ((2 * k + 1 : ℕ) : ℝ) / (2 ^ (T + 1) : ℝ)

/-- MSB-first conversion from a `T`-bit CoT trace `y : Fin T → Bool` to its natural number in
`[0, 2^T)`. -/
def bitsToNat : {T : ℕ} → (Fin T → Bool) → ℕ
  | 0, _ => 0
  | T + 1, y => (if y 0 then 2 ^ T else 0) + bitsToNat (fun i : Fin T => y i.succ)

/-- MSB-first `T`-bit binary encoding of `k : ℕ`. -/
def natToBits : (T : ℕ) → ℕ → (Fin T → Bool)
  | 0, _ => Fin.elim0
  | T + 1, k => Fin.cons (decide (2 ^ T ≤ k % 2 ^ (T + 1))) (natToBits T (k % 2 ^ T))

theorem bitsToNat_lt : ∀ {T : ℕ} (y : Fin T → Bool), bitsToNat y < 2 ^ T
  | 0, _ => by simp [bitsToNat]
  | T + 1, y => by
    have ih := bitsToNat_lt (fun i : Fin T => y i.succ)
    dsimp only [bitsToNat]
    cases y 0 <;> simp only [Bool.false_eq_true, ↓reduceIte, zero_add] <;> rw [pow_succ'] <;> omega

theorem bitsToNat_natToBits : ∀ (T k : ℕ), k < 2 ^ T → bitsToNat (natToBits T k) = k
  | 0, k, hk => by simp only [pow_zero] at hk; simp only [bitsToNat]; omega
  | T + 1, k, hk => by
    dsimp only [natToBits, bitsToNat]
    have hcons0 : (Fin.cons (decide (2 ^ T ≤ k % 2 ^ (T + 1))) (natToBits T (k % 2 ^ T)) :
        Fin (T + 1) → Bool) 0 = decide (2 ^ T ≤ k) := by simp [Nat.mod_eq_of_lt hk]
    have hconsS : (fun i : Fin T =>
        (Fin.cons (decide (2 ^ T ≤ k % 2 ^ (T + 1))) (natToBits T (k % 2 ^ T)) :
          Fin (T + 1) → Bool) i.succ) = natToBits T (k % 2 ^ T) := funext fun _ => by simp
    rw [hcons0, hconsS, bitsToNat_natToBits T (k % 2 ^ T) (Nat.mod_lt k (by positivity))]
    by_cases hge : 2 ^ T ≤ k
    · simp only [hge, decide_true, ↓reduceIte]
      have hsub : k % 2 ^ T = k - 2 ^ T := by
        have hlt2 : k - 2 ^ T < 2 ^ T := by rw [pow_succ'] at hk; omega
        conv_lhs => rw [show k = 2 ^ T + (k - 2 ^ T) by omega, Nat.add_mod_left]
        exact Nat.mod_eq_of_lt hlt2
      omega
    · simp only [hge, decide_false, Bool.false_eq_true, ↓reduceIte, zero_add]
      exact Nat.mod_eq_of_lt (Nat.lt_of_not_ge hge)

theorem natToBits_last_eq_parity : ∀ (m k : ℕ),
    natToBits (m + 1) k (Fin.last m) = decide (k % 2 = 1)
  | 0, k => by
    dsimp only [natToBits]
    rw [show (Fin.last 0 : Fin 1) = 0 from rfl, Fin.cons_zero]
    simp only [pow_zero]
    have hlt2 : k % 2 < 2 := Nat.mod_lt k (by omega)
    by_cases h : k % 2 = 1
    · simp [h]
    · simp [h]; omega
  | m + 1, k => by
    change ((Fin.cons (decide (2 ^ (m + 1) ≤ k % 2 ^ (m + 2)))
      (natToBits (m + 1) (k % 2 ^ (m + 1))) : Fin (m + 2) → Bool) (Fin.last m).succ) =
      decide (k % 2 = 1)
    rw [Fin.cons_succ, natToBits_last_eq_parity m (k % 2 ^ (m + 1)),
      Nat.mod_mod_of_dvd k (dvd_pow_self 2 (Nat.succ_ne_zero m))]

theorem dyadicMid_mem_Icc {T k : ℕ} (hk : k < 2 ^ T) :
    dyadicMid T k ∈ Set.Icc (0 : ℝ) 1 := by
  unfold dyadicMid
  have hden : (0 : ℝ) < (2 ^ (T + 1) : ℝ) := by positivity
  refine ⟨div_nonneg (by positivity) hden.le, (div_le_one hden).mpr ?_⟩
  exact_mod_cast (show 2 * k + 1 ≤ 2 ^ (T + 1) by rw [pow_succ']; omega)

theorem dyadicMid_strictMono (T : ℕ) : StrictMono (dyadicMid T) := fun k₁ k₂ hlt => by
  unfold dyadicMid
  refine div_lt_div_of_pos_right ?_ (by positivity)
  exact_mod_cast (show 2 * k₁ + 1 < 2 * k₂ + 1 by omega)

private theorem arState_homog_succ {X V : Type*} (step : X → V → X) (D₀ : X → V) :
    ∀ (t : ℕ) (x : X),
      arState step (fun _ => D₀) (t + 1) x = arState step (fun _ => D₀) t (step x (D₀ x))
  | 0, _ => rfl
  | t + 1, x => by
    change step (arState step (fun _ => D₀) (t + 1) x) (D₀ (arState step (fun _ => D₀) (t + 1) x)) =
      step (arState step (fun _ => D₀) t (step x (D₀ x)))
        (D₀ (arState step (fun _ => D₀) t (step x (D₀ x))))
    rw [arState_homog_succ step D₀ t x]

/-- **Exact Dyadic CoT Bit Extraction:**
For every horizon `T` and every target `T`-bit trace `y : Fin T → Bool`, running the convex-step
dyadic CoT from midpoint `dyadicMid T (bitsToNat y)` emits the exact bitstring `y`. -/
theorem dyadicCoT_mid_rollout_eq :
    ∀ (T : ℕ) (y : Fin T → Bool),
      arRollout dyadicCoTStep dyadicCoTPolicy T (dyadicMid T (bitsToNat y)) = y
  | 0, _ => funext fun i => i.elim0
  | T + 1, y => by
    let y' : Fin T → Bool := fun i => y i.succ
    let k' : ℕ := bitsToNat y'
    have hk' : k' < 2 ^ T := bitsToNat_lt y'
    have hden_pos : (0 : ℝ) < (2 ^ (T + 1) : ℝ) := by positivity
    have hden2_pos : (0 : ℝ) < (2 ^ (T + 2) : ℝ) := by positivity
    have hstep0_pol : dyadicCoTPolicy 0 (dyadicMid (T + 1) (bitsToNat y)) = y 0 := by
      unfold dyadicCoTPolicy dyadicMid; dsimp only [bitsToNat]
      change decide (1 / 2 ≤ ((2 * ((if y 0 then 2 ^ T else 0) + k') + 1 : ℕ) : ℝ) /
        (2 ^ (T + 2) : ℝ)) = y 0
      cases hy0 : y 0
      · simp only [Bool.false_eq_true, ↓reduceIte, zero_add, decide_eq_false_iff_not, not_le]
        rw [div_lt_div_iff₀ hden2_pos (by norm_num : (0 : ℝ) < 2)]
        have h : (((2 * k' + 1) * 2 : ℕ) : ℝ) < ((2 ^ (T + 2) : ℕ) : ℝ) := by
          exact_mod_cast (show (2 * k' + 1) * 2 < 2 ^ (T + 2) by rw [pow_succ', pow_succ']; omega)
        push_cast at h ⊢; linarith
      · simp only [↓reduceIte, decide_eq_true_eq]
        rw [div_le_div_iff₀ (by norm_num : (0 : ℝ) < 2) hden2_pos]
        have h : ((2 ^ (T + 2) : ℕ) : ℝ) ≤ (((2 * (2 ^ T + k') + 1) * 2 : ℕ) : ℝ) := by
          exact_mod_cast (show 2 ^ (T + 2) ≤ (2 * (2 ^ T + k') + 1) * 2 by
            rw [pow_succ', pow_succ']; omega)
        push_cast at h ⊢; linarith
    have hstep0_state : dyadicCoTStep (dyadicMid (T + 1) (bitsToNat y)) (y 0) = dyadicMid T k' := by
      unfold dyadicCoTStep dyadicMid; dsimp only [bitsToNat]
      change (if y 0 then
          2 * (((2 * ((if y 0 then 2 ^ T else 0) + k') + 1 : ℕ) : ℝ) / (2 ^ (T + 2) : ℝ)) - 1
        else
          2 * (((2 * ((if y 0 then 2 ^ T else 0) + k') + 1 : ℕ) : ℝ) / (2 ^ (T + 2) : ℝ))) =
        ((2 * k' + 1 : ℕ) : ℝ) / (2 ^ (T + 1) : ℝ)
      cases hy0 : y 0
      · simp only [Bool.false_eq_true, ↓reduceIte, zero_add]
        rw [show (2 ^ (T + 2) : ℝ) = 2 * (2 ^ (T + 1) : ℝ) by rw [pow_succ']]; field_simp [hden_pos.ne']
      · simp only [↓reduceIte]
        rw [show (2 ^ (T + 2) : ℝ) = 2 * (2 ^ (T + 1) : ℝ) by rw [pow_succ']]
        push_cast; field_simp [hden_pos.ne']
        rw [show (2 ^ (T + 1) : ℝ) = 2 * (2 ^ T : ℝ) by rw [pow_succ']]; ring
    funext i
    refine Fin.cases hstep0_pol (fun j => ?_) i
    have hhom : arState dyadicCoTStep dyadicCoTPolicy (j.val + 1) (dyadicMid (T + 1) (bitsToNat y)) =
        arState dyadicCoTStep dyadicCoTPolicy j.val
          (dyadicCoTStep (dyadicMid (T + 1) (bitsToNat y))
            (dyadicCoTPolicy 0 (dyadicMid (T + 1) (bitsToNat y)))) :=
      arState_homog_succ dyadicCoTStep (dyadicCoTPolicy 0) j.val _
    change dyadicCoTPolicy (j.val + 1)
      (arState dyadicCoTStep dyadicCoTPolicy (j.val + 1) (dyadicMid (T + 1) (bitsToNat y))) = y j.succ
    rw [hhom, hstep0_pol, hstep0_state]
    exact congrFun (dyadicCoT_mid_rollout_eq T y') j

/-- Every single-step decision cell of `dyadicCoTPolicy` is a convex, path-connected halfspace. -/
theorem dyadicCoTPolicy_cells_convex (t : ℕ) (b : Bool) :
    Convex ℝ (DecisionCell (dyadicCoTPolicy t) b) ∧
    IsPathConnected (DecisionCell (dyadicCoTPolicy t) b) := by
  cases b
  · rw [show DecisionCell (dyadicCoTPolicy t) false = Set.Iio (1 / 2 : ℝ) by
      ext z; simp [DecisionCell, dyadicCoTPolicy]]
    exact ⟨convex_Iio _, (convex_Iio _).isPathConnected ⟨0, by norm_num⟩⟩
  · rw [show DecisionCell (dyadicCoTPolicy t) true = Set.Ici (1 / 2 : ℝ) by
      ext z; simp [DecisionCell, dyadicCoTPolicy]]
    exact ⟨convex_Ici _, (convex_Ici _).isPathConnected ⟨1, by norm_num⟩⟩

private theorem prefixMap_dyadicCoTStep_affine :
    ∀ (t : ℕ) (y : Fin t → Bool),
      ∃ a b : ℝ, ∀ x : ℝ, prefixMap dyadicCoTStep t y x = a * x + b
  | 0, _ => ⟨1, 0, fun x => by simp [prefixMap]⟩
  | t + 1, y => by
    obtain ⟨a, b, hab⟩ := prefixMap_dyadicCoTStep_affine t (fun i => y i.castSucc)
    dsimp only [prefixMap, dyadicCoTStep]
    cases y (Fin.last t)
    · exact ⟨2 * a, 2 * b, fun x => by simp only [Bool.false_eq_true, ↓reduceIte, hab x]; ring⟩
    · exact ⟨2 * a, 2 * b - 1, fun x => by simp only [↓reduceIte, hab x]; ring⟩

/-- Every fine `T`-step trajectory cell of `dyadicCoTStep`/`dyadicCoTPolicy` is convex. -/
theorem dyadicCoT_trajectoryCell_convex (T : ℕ) (y : Fin T → Bool) :
    Convex ℝ (TrajectoryCell (prefixMap dyadicCoTStep) dyadicCoTPolicy T y) := by
  unfold TrajectoryCell
  refine convex_iInter fun t => ?_
  obtain ⟨a, b, hab⟩ := prefixMap_dyadicCoTStep_affine t.val
    (fun i : Fin t.val => y ⟨i.val, lt_trans i.isLt t.isLt⟩)
  intro x₁ hx₁ x₂ hx₂ u v hu hv huv
  simp only [DecisionCell, pullbackDecision, Function.comp_apply, Set.mem_setOf_eq] at hx₁ hx₂ ⊢
  have haff : prefixMap dyadicCoTStep t.val
      (fun i : Fin t.val => y ⟨i.val, lt_trans i.isLt t.isLt⟩) (u • x₁ + v • x₂) =
      u • prefixMap dyadicCoTStep t.val
        (fun i : Fin t.val => y ⟨i.val, lt_trans i.isLt t.isLt⟩) x₁ +
      v • prefixMap dyadicCoTStep t.val
        (fun i : Fin t.val => y ⟨i.val, lt_trans i.isLt t.isLt⟩) x₂ := by
    rw [hab, hab, hab]; simp only [smul_eq_mul]
    linarith [show u * b + v * b = b by rw [← add_mul, huv, one_mul]]
  rw [haff]
  exact (dyadicCoTPolicy_cells_convex t.val (y t)).1 hx₁ hx₂ hu hv huv

/-- **Universal `T`-Bit Boolean Realizability From Convex CoT Steps:**
For every horizon `T` and every Boolean function `f : (Fin T → Bool) → Bool`, the convex-step
dyadic CoT realizes `f` at the coarse final-answer grain on all `2^T` traces inside `[0, 1]`. -/
theorem dyadicCoT_universal_boolean_realizability (T : ℕ) (f : (Fin T → Bool) → Bool) :
    (∀ t b, Convex ℝ (DecisionCell (dyadicCoTPolicy t) b)) ∧
    (∀ y : Fin T → Bool,
      ∃ x ∈ Set.Icc (0 : ℝ) 1,
        arRollout dyadicCoTStep dyadicCoTPolicy T x = y ∧
        (f ∘ arRollout dyadicCoTStep dyadicCoTPolicy T) x = f y) :=
  ⟨fun t b => (dyadicCoTPolicy_cells_convex t b).1, fun y =>
    ⟨dyadicMid T (bitsToNat y), dyadicMid_mem_Icc (bitsToNat_lt y),
      dyadicCoT_mid_rollout_eq T y, by simp only [Function.comp_apply, dyadicCoT_mid_rollout_eq T y]⟩⟩

private lemma dyadicCoT_mid_last_bit (m k : ℕ) (hk : k < 2 ^ (m + 1)) :
    arRollout dyadicCoTStep dyadicCoTPolicy (m + 1) (dyadicMid (m + 1) k) ⟨m + 1 - 1, by omega⟩ =
      decide (k % 2 = 1) := by
  have hroll := dyadicCoT_mid_rollout_eq (m + 1) (natToBits (m + 1) k)
  rw [bitsToNat_natToBits (m + 1) k hk] at hroll
  rw [hroll, show (⟨m + 1 - 1, by omega⟩ : Fin (m + 1)) = Fin.last m from Fin.ext (by simp)]
  exact natToBits_last_eq_parity m k

/-- **Exponential CoT Topological Amplification (`2^(T-1)` Disconnected Islands From Convex Steps):**
For every horizon `T ≥ 1`, `T` steps of convex 1-bit CoT with coarse final-answer readout
`π(y) = y (T - 1)` generate `2^(T-1)` pairwise-separated disconnected pattern-grain islands inside
`[0, 1]`, even though every single-token decision cell and every fine trajectory cell is convex. -/
theorem cot_exponential_pattern_islands {T : ℕ} (hT : 1 ≤ T) :
    let π : (Fin T → Bool) → Bool := fun y => y ⟨T - 1, by omega⟩
    let pts : Fin (2 ^ (T - 1)) → ℝ := fun j => dyadicMid T (2 * j.val + 1)
    (∀ t b, Convex ℝ (DecisionCell (dyadicCoTPolicy t) b)) ∧
    (∀ y : Fin T → Bool,
      Convex ℝ (TrajectoryCell (prefixMap dyadicCoTStep) dyadicCoTPolicy T y)) ∧
    (∀ j : Fin (2 ^ (T - 1)), pts j ∈ Set.Icc (0 : ℝ) 1) ∧
    (∀ j : Fin (2 ^ (T - 1)), pts j ∈ PatternCell (arRollout dyadicCoTStep dyadicCoTPolicy T) π true) ∧
    (∀ j₁ j₂ : Fin (2 ^ (T - 1)), j₁ ≠ j₂ →
      ¬ CellJoined (π ∘ arRollout dyadicCoTStep dyadicCoTPolicy T) true (pts j₁) (pts j₂)) := by
  obtain ⟨m, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (by omega : T ≠ 0)
  intro π pts
  have hj_lt : ∀ j : Fin (2 ^ (m + 1 - 1)), 2 * j.val + 1 < 2 ^ (m + 1) := fun j => by
    have hjm : j.val < 2 ^ m := j.isLt; rw [pow_succ']; omega
  refine ⟨fun t b => (dyadicCoTPolicy_cells_convex t b).1,
    fun y => dyadicCoT_trajectoryCell_convex (m + 1) y,
    fun j => dyadicMid_mem_Icc (hj_lt j),
    fun j => by
      change (π ∘ arRollout dyadicCoTStep dyadicCoTPolicy (m + 1)) (pts j) = true
      dsimp only [Function.comp_apply, π, pts]
      rw [dyadicCoT_mid_last_bit m (2 * j.val + 1) (hj_lt j)]; simp [Nat.add_mod],
    fun j₁ j₂ hne => ?_⟩
  have hsep_lt : ∀ a b : Fin (2 ^ (m + 1 - 1)), a.val < b.val →
      ¬ CellJoined (π ∘ arRollout dyadicCoTStep dyadicCoTPolicy (m + 1)) true (pts a) (pts b) :=
    fun a b hlt => by
      have hw_lt : 2 * a.val + 2 < 2 ^ (m + 1) := by
        have hbm : b.val < 2 ^ m := b.isLt; rw [pow_succ']; omega
      refine separation_wall_disconnection (π ∘ arRollout dyadicCoTStep dyadicCoTPolicy (m + 1))
        true id continuous_id (dyadicMid (m + 1) (2 * a.val + 2))
        (dyadicMid_strictMono (m + 1) (by omega)) (dyadicMid_strictMono (m + 1) (by omega)) ?_
      rintro x rfl; dsimp only [Function.comp_apply, π]
      rw [dyadicCoT_mid_last_bit m (2 * a.val + 2) hw_lt]
      simp [show (2 * a.val + 2) % 2 = 0 by omega]
  rcases lt_or_gt_of_ne (fun hv => hne (Fin.ext hv)) with hlt | hgt
  · exact hsep_lt j₁ j₂ hlt
  · exact fun hjoin => hsep_lt j₂ j₁ hgt (cellJoined_symm hjoin)

/-- **Exponential 1-Layer ReLU Width Separation Against `T`-Step Convex CoT:**
For every horizon `T ≥ 1`, any 1-hidden-layer ReLU MLP `relu1DSkip c u a w b` (width `m`, even with
an arbitrary linear skip `u * x`) matching the sign of the `T`-step dyadic CoT coarse readout
across the `2^T` dyadic midpoints must satisfy `2^T - 1 ≤ m + 1` (width `m ≥ 2^T - 2`). -/
theorem cot_exponential_relu_width_separation {T m : ℕ} (hT : 1 ≤ T)
    (c u : ℝ) (a w b : Fin m → ℝ)
    (hmatch : ∀ k : Fin (2 ^ T),
      let out := (arRollout dyadicCoTStep dyadicCoTPolicy T (dyadicMid T k.val)) ⟨T - 1, by omega⟩
      (out = true → 0 < relu1DSkip c u a w b (dyadicMid T k.val)) ∧
      (out = false → relu1DSkip c u a w b (dyadicMid T k.val) < 0)) :
    2 ^ T - 1 ≤ m + 1 := by
  obtain ⟨r, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (by omega : T ≠ 0)
  have hpow_pos : 1 ≤ 2 ^ (r + 1) := Nat.one_le_pow (r + 1) 2 (by omega)
  let N : ℕ := 2 ^ (r + 1) - 1
  have hN1 : N + 1 = 2 ^ (r + 1) := Nat.sub_add_cancel hpow_pos
  let t : Fin (N + 1) → ℝ := fun k => dyadicMid (r + 1) k.val
  have halt : ∀ k : Fin N,
      relu1DSkip c u a w b (t k.castSucc) * relu1DSkip c u a w b (t k.succ) < 0 := fun k => by
    have hk0 : k.val < 2 ^ (r + 1) := by omega
    have hk1 : k.val + 1 < 2 ^ (r + 1) := by omega
    have hm0 := hmatch ⟨k.val, hk0⟩
    have hm1 := hmatch ⟨k.val + 1, hk1⟩
    dsimp only at hm0 hm1
    rw [dyadicCoT_mid_last_bit r k.val hk0] at hm0
    rw [dyadicCoT_mid_last_bit r (k.val + 1) hk1] at hm1
    dsimp only [t, Fin.val_castSucc, Fin.val_succ]
    rcases Nat.mod_two_eq_zero_or_one k.val with heven | hodd
    · exact mul_neg_of_neg_of_pos (hm0.2 (by simp [heven])) (hm1.1 (by simp [show (k.val + 1) % 2 = 1 by omega]))
    · exact mul_neg_of_pos_of_neg (hm0.1 (by simp [hodd])) (hm1.2 (by simp [show (k.val + 1) % 2 = 0 by omega]))
  exact alternating_islands_relu_width_lower_bound c u a w b t (fun _ _ h => dyadicMid_strictMono (r + 1) h) halt

end ExponentialCoTTopologicalAmplification

/-! ## Part IV: Sharp Nonlinear Autoregressive Trajectory Total Variation -/

section SharpTrajectoryVariation

/-- Finite probability distribution predicate on a finite alphabet `α`. -/
def IsProbDist {α : Type*} [Fintype α] (p : α → ℝ) : Prop :=
  (∀ a : α, 0 ≤ p a) ∧ ∑ a : α, p a = 1

/-- Total variation distance `TV(p, q) = (1 / 2) * ∑_a |p a - q a|`. -/
noncomputable def tvDist {α : Type*} [Fintype α] (p q : α → ℝ) : ℝ :=
  (1 / 2 : ℝ) * ∑ a : α, |p a - q a|

/-- Pointwise overlap `∑_a min (p a) (q a)` between two finite distributions. -/
noncomputable def overlap {α : Type*} [Fintype α] (p q : α → ℝ) : ℝ :=
  ∑ a : α, min (p a) (q a)

theorem tvDist_self {α : Type*} [Fintype α] (p : α → ℝ) : tvDist p p = 0 := by
  simp [tvDist]

theorem tvDist_symm {α : Type*} [Fintype α] (p q : α → ℝ) : tvDist p q = tvDist q p := by
  unfold tvDist
  congr 1
  exact Finset.sum_congr rfl fun _ _ => abs_sub_comm _ _

theorem tvDist_eq_one_sub_overlap {α : Type*} [Fintype α] {p q : α → ℝ}
    (hp : ∑ a : α, p a = 1) (hq : ∑ a : α, q a = 1) :
    tvDist p q = 1 - overlap p q := by
  have hpt : ∀ a : α, |p a - q a| = p a + q a - 2 * min (p a) (q a) := fun a => by
    rcases le_total (p a) (q a) with h | h
    · rw [min_eq_left h, abs_of_nonpos (sub_nonpos.mpr h)]; ring
    · rw [min_eq_right h, abs_of_nonneg (sub_nonneg.mpr h)]; ring
  unfold tvDist overlap
  simp_rw [hpt]
  rw [Finset.sum_sub_distrib, Finset.sum_add_distrib, ← Finset.mul_sum, hp, hq]
  ring

theorem tvDist_eq_sum_pos_part {V : Type*} [Fintype V] [DecidableEq V]
    {p q : V → ℝ} (hp : IsProbDist p) (hq : IsProbDist q)
    [DecidablePred (fun v : V => p v ≤ q v)] :
    tvDist p q = ∑ v ∈ Finset.univ.filter (fun v : V => p v ≤ q v), (q v - p v) := by
  let S : Finset V := Finset.univ.filter (fun v : V => p v ≤ q v)
  have hsplit_diff : (∑ v ∈ S, (q v - p v)) + (∑ v ∈ Sᶜ, (q v - p v)) = 0 := by
    rw [Finset.sum_add_sum_compl, Finset.sum_sub_distrib, hq.2, hp.2, sub_self]
  have hS : ∑ v ∈ S, |p v - q v| = ∑ v ∈ S, (q v - p v) :=
    Finset.sum_congr rfl fun v hv => by
      rw [abs_sub_comm, abs_of_nonneg (sub_nonneg.mpr (Finset.mem_filter.mp hv).2)]
  have hSc : ∑ v ∈ Sᶜ, |p v - q v| = -(∑ v ∈ Sᶜ, (q v - p v)) := by
    rw [← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun v hv => ?_
    rw [abs_of_nonneg (sub_nonneg.mpr (not_le.mp (by simpa [S] using hv)).le)]; ring
  unfold tvDist
  rw [(Finset.sum_add_sum_compl S (fun v => |p v - q v|)).symm, hS, hSc]
  linarith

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
  rw [← Finset.sum_sub_distrib]; unfold tvDist; linarith

/-- Finite-horizon autoregressive next-token transition kernel over vocabulary `V`. -/
abbrev ARPolicy (V : Type*) := (t : ℕ) → (Fin t → V) → V → ℝ

/-- Validity predicate for an autoregressive policy: every conditional distribution is a probability
vector. -/
def IsValidARPolicy {V : Type*} [Fintype V] (P : ARPolicy V) : Prop :=
  ∀ (t : ℕ) (h : Fin t → V), IsProbDist (P t h)

/-- Joint probability `P_{1:T}(y) = ∏_{t < T} P_t(y_t | y_{<t})` of a length-`T` trajectory `y`. -/
def trajProb {V : Type*} (P : ARPolicy V) : (T : ℕ) → (Fin T → V) → ℝ
  | 0, _ => 1
  | T + 1, y => trajProb P T (fun i => y i.castSucc) * P T (fun i => y i.castSucc) (y (Fin.last T))

/-- Canonical equivalence splitting a length-`(T + 1)` trajectory into `(prefix, last token)`. -/
def finSuccEquivProd (T : ℕ) (V : Type*) : (Fin (T + 1) → V) ≃ (Fin T → V) × V where
  toFun y := (fun i => y i.castSucc, y (Fin.last T))
  invFun p := Fin.snoc p.1 p.2
  left_inv y := funext fun i => Fin.lastCases (by simp [Fin.snoc]) (fun j => by simp [Fin.snoc]) i
  right_inv p := Prod.ext (funext fun j => by simp [Fin.snoc]) (by simp [Fin.snoc])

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

private theorem overlap_eq_one_sub_variation {V : Type*} [Fintype V] {p q : V → ℝ}
    (hp : IsProbDist p) (hq : IsProbDist q) : overlap p q = 1 - tvDist p q := by
  have h : tvDist p q = 1 - overlap p q := tvDist_eq_one_sub_overlap hp.2 hq.2
  linarith

/-- Extending a prefix preserves at least the prefix-overlap-weighted conditional overlap. -/
theorem overlap_traj_succ_ge {V : Type*} [Fintype V] {P Q : ARPolicy V}
    (hP : IsValidARPolicy P) (hQ : IsValidARPolicy Q) (T : ℕ) :
    (∑ h : Fin T → V, min (trajProb P T h) (trajProb Q T h) * overlap (P T h) (Q T h)) ≤
      overlap (trajProb P (T + 1)) (trajProb Q (T + 1)) := by
  unfold overlap
  rw [Fintype.sum_equiv (finSuccEquivProd T V)
    (fun y => min (trajProb P (T + 1) y) (trajProb Q (T + 1) y))
    (fun z => min (trajProb P T z.1 * P T z.1 z.2) (trajProb Q T z.1 * Q T z.1 z.2))
    (fun _ => rfl), Fintype.sum_prod_type]
  refine Finset.sum_le_sum fun h _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_le_sum fun v _ => le_min ?_ ?_
  · exact mul_le_mul (min_le_left _ _) (min_le_left _ _)
      (le_min ((hP T h).1 v) ((hQ T h).1 v)) ((trajProb_isProbDist hP T).1 h)
  · exact mul_le_mul (min_le_right _ _) (min_le_right _ _)
      (le_min ((hP T h).1 v) ((hQ T h).1 v)) ((trajProb_isProbDist hQ T).1 h)

/-- **Sharp Nonlinear Autoregressive Trajectory TV Bound:**
Under per-step conditional TV budgets `ε t ∈ [0, 1]`, the full `T`-step trajectory TV obeys
`TV(P_{1:T}, Q_{1:T}) ≤ 1 - ∏_{t < T} (1 - ε t)`. -/
theorem trajectory_tv_le_one_sub_prod {V : Type*} [Fintype V] {P Q : ARPolicy V}
    (hP : IsValidARPolicy P) (hQ : IsValidARPolicy Q) (ε : ℕ → ℝ)
    (hε : ∀ t, ε t ∈ Set.Icc (0 : ℝ) 1)
    (hstep : ∀ t h, tvDist (P t h) (Q t h) ≤ ε t) (T : ℕ) :
    tvDist (trajProb P T) (trajProb Q T) ≤ 1 - ∏ t ∈ Finset.range T, (1 - ε t) := by
  have lower (n : ℕ) : (∏ t ∈ Finset.range n, (1 - ε t)) ≤ overlap (trajProb P n) (trajProb Q n) := by
    induction n with
    | zero =>
      rw [overlap_eq_one_sub_variation (trajProb_isProbDist hP 0) (trajProb_isProbDist hQ 0)]
      change _ ≤ 1 - tvDist (trajProb P 0) (trajProb P 0)
      simp [tvDist_self]
    | succ n ih =>
      rw [Finset.prod_range_succ]
      calc
        _ ≤ overlap (trajProb P n) (trajProb Q n) * (1 - ε n) :=
          mul_le_mul_of_nonneg_right ih (sub_nonneg.mpr (hε n).2)
        _ = ∑ h : Fin n → V, min (trajProb P n h) (trajProb Q n h) * (1 - ε n) :=
          Finset.sum_mul _ _ _
        _ ≤ ∑ h : Fin n → V, min (trajProb P n h) (trajProb Q n h) * overlap (P n h) (Q n h) := by
          refine Finset.sum_le_sum fun h _ => mul_le_mul_of_nonneg_left ?_ ?_
          · rw [overlap_eq_one_sub_variation (hP n h) (hQ n h)]
            exact sub_le_sub_left (hstep n h) 1
          · exact le_min ((trajProb_isProbDist hP n).1 h) ((trajProb_isProbDist hQ n).1 h)
        _ ≤ _ := overlap_traj_succ_ge hP hQ n
  have h := lower T
  rw [overlap_eq_one_sub_variation (trajProb_isProbDist hP T) (trajProb_isProbDist hQ T)] at h
  linarith

private def bernoulliPolicy (ε : ℕ → ℝ) : ARPolicy Bool :=
  fun t _ v => if v then 1 - ε t else ε t

private theorem bernoulliPolicy_valid {ε : ℕ → ℝ} (hε : ∀ t, ε t ∈ Set.Icc (0 : ℝ) 1) :
    IsValidARPolicy (bernoulliPolicy ε) := by
  intro t _
  refine ⟨?_, ?_⟩
  · intro v
    cases v
    · exact (hε t).1
    · exact sub_nonneg.mpr (hε t).2
  · simp [bernoulliPolicy]

private theorem bernoulli_all_true (ε : ℕ → ℝ) (n : ℕ) :
    trajProb (bernoulliPolicy ε) n (fun _ => true) = ∏ t ∈ Finset.range n, (1 - ε t) := by
  induction n with
  | zero => simp [trajProb]
  | succ n ih => simp [trajProb, bernoulliPolicy, ih, Finset.prod_range_succ]

/-- **Simultaneous All-Horizon Attainment:**
A single pair of binary policies attains every prescribed conditional TV budget `ε t` and achieves
exact equality `TV(P_{1:T}, Q_{1:T}) = 1 - ∏_{t < T} (1 - ε t)` at every horizon `T`. -/
theorem binary_trajectory_tv_attains_all_horizons (ε : ℕ → ℝ)
    (hε : ∀ t, ε t ∈ Set.Icc (0 : ℝ) 1) :
    ∃ P Q : ARPolicy Bool, IsValidARPolicy P ∧ IsValidARPolicy Q ∧
      (∀ t h, tvDist (P t h) (Q t h) = ε t) ∧
      ∀ T, tvDist (trajProb P T) (trajProb Q T) = 1 - ∏ t ∈ Finset.range T, (1 - ε t) := by
  let P := bernoulliPolicy (fun _ => 0)
  let Q := bernoulliPolicy ε
  have hP : IsValidARPolicy P := bernoulliPolicy_valid (fun _ => ⟨le_rfl, zero_le_one⟩)
  have hQ : IsValidARPolicy Q := bernoulliPolicy_valid hε
  have hrow (t : ℕ) (h : Fin t → Bool) : tvDist (P t h) (Q t h) = ε t := by
    simp [P, Q, bernoulliPolicy, tvDist, abs_of_nonneg (hε t).1]
    ring
  refine ⟨P, Q, hP, hQ, hrow, fun T => le_antisymm
    (trajectory_tv_le_one_sub_prod hP hQ ε hε (fun t h => (hrow t h).le) T) ?_⟩
  let y : Fin T → Bool := fun _ => true
  have hevent := abs_event_prob_sub_le_tvDist (trajProb_isProbDist hP T)
    (trajProb_isProbDist hQ T) ({y} : Finset (Fin T → Bool))
  simp only [Finset.sum_singleton] at hevent
  have hpoint := (le_abs_self (trajProb P T y - trajProb Q T y)).trans hevent
  simpa [P, Q, y, bernoulli_all_true] using hpoint

end SharpTrajectoryVariation

/-! ## Part V: Softmax Logit Oscillation & Bhattacharyya Trajectory Affinity -/

section SoftmaxTrajectoryAffinity

/-- Inverse-temperature Softmax distribution over a finite vocabulary `V`. -/
noncomputable def softmax {V : Type*} [Fintype V] (β : ℝ) (z : V → ℝ) (v : V) : ℝ :=
  Real.exp (β * z v) / ∑ w : V, Real.exp (β * z w)

theorem softmax_denom_pos {V : Type*} [Fintype V] [Nonempty V] (β : ℝ) (z : V → ℝ) :
    0 < ∑ w : V, Real.exp (β * z w) :=
  Finset.sum_pos (fun _ _ => Real.exp_pos _) Finset.univ_nonempty

theorem softmax_pos {V : Type*} [Fintype V] [Nonempty V] (β : ℝ) (z : V → ℝ) (v : V) :
    0 < softmax β z v :=
  div_pos (Real.exp_pos _) (softmax_denom_pos β z)

theorem softmax_sum_one {V : Type*} [Fintype V] [Nonempty V] (β : ℝ) (z : V → ℝ) :
    ∑ v : V, softmax β z v = 1 := by
  unfold softmax
  rw [← Finset.sum_div, div_self (softmax_denom_pos β z).ne']

theorem softmax_isProbDist {V : Type*} [Fintype V] [Nonempty V] (β : ℝ) (z : V → ℝ) :
    IsProbDist (softmax β z) :=
  ⟨fun v => (softmax_pos β z v).le, softmax_sum_one β z⟩

theorem log_softmax {V : Type*} [Fintype V] [Nonempty V] (β : ℝ) (z : V → ℝ) (v : V) :
    Real.log (softmax β z v) = β * z v - Real.log (∑ w : V, Real.exp (β * z w)) := by
  unfold softmax
  rw [Real.log_div (Real.exp_ne_zero _) (softmax_denom_pos β z).ne', Real.log_exp]

/-- Autoregressive Softmax policy induced by next-token logit generator `Z` at inverse temperature `β`. -/
noncomputable def softmaxARPolicy {V : Type*} [Fintype V] (β : ℝ)
    (Z : (t : ℕ) → (Fin t → V) → V → ℝ) : ARPolicy V :=
  fun t h => softmax β (Z t h)

theorem softmaxARPolicy_isValid {V : Type*} [Fintype V] [Nonempty V] (β : ℝ)
    (Z : (t : ℕ) → (Fin t → V) → V → ℝ) :
    IsValidARPolicy (softmaxARPolicy β Z) :=
  fun t h => softmax_isProbDist β (Z t h)

/-- Finite-vocabulary `ℓ∞` norm `‖z‖_∞ = max_{v ∈ V} |z v|`. -/
noncomputable def linfNorm {V : Type*} [Fintype V] [Nonempty V] (z : V → ℝ) : ℝ :=
  (Finset.univ : Finset V).sup' Finset.univ_nonempty (fun v => |z v|)

/-- Finite-vocabulary `ℓ∞` distance `‖z₁ - z₂‖_∞ = max_{v ∈ V} |z₁ v - z₂ v|`. -/
noncomputable def linfDist {V : Type*} [Fintype V] [Nonempty V] (z₁ z₂ : V → ℝ) : ℝ :=
  linfNorm (fun v => z₁ v - z₂ v)

/-- Vector oscillation (span) `osc(z) = max_v z v - min_v z v`. -/
noncomputable def vecOsc {V : Type*} [Fintype V] [Nonempty V] (z : V → ℝ) : ℝ :=
  (Finset.univ : Finset V).sup' Finset.univ_nonempty z -
    (Finset.univ : Finset V).inf' Finset.univ_nonempty z

theorem le_linfNorm {V : Type*} [Fintype V] [Nonempty V] (z : V → ℝ) (v : V) :
    |z v| ≤ linfNorm z :=
  Finset.le_sup' (fun w : V => |z w|) (Finset.mem_univ v)

theorem linfNorm_le_of_forall {V : Type*} [Fintype V] [Nonempty V] {z : V → ℝ} {M : ℝ}
    (h : ∀ v : V, |z v| ≤ M) : linfNorm z ≤ M :=
  Finset.sup'_le _ _ fun v _ => h v

theorem linfDist_symm {V : Type*} [Fintype V] [Nonempty V] (z₁ z₂ : V → ℝ) :
    linfDist z₁ z₂ = linfDist z₂ z₁ :=
  Finset.sup'_congr Finset.univ_nonempty rfl fun _ _ => abs_sub_comm _ _

theorem vecOsc_nonneg {V : Type*} [Fintype V] [Nonempty V] (z : V → ℝ) : 0 ≤ vecOsc z := by
  unfold vecOsc
  obtain ⟨v₀⟩ := ‹Nonempty V›
  linarith [Finset.inf'_le z (Finset.mem_univ v₀), Finset.le_sup' z (Finset.mem_univ v₀)]

theorem vecOsc_le_two_mul_linfNorm {V : Type*} [Fintype V] [Nonempty V] (z : V → ℝ) :
    vecOsc z ≤ 2 * linfNorm z := by
  unfold vecOsc
  obtain ⟨vMax, _, hMax⟩ := Finset.exists_mem_eq_sup' (Finset.univ_nonempty : (Finset.univ : Finset V).Nonempty) z
  obtain ⟨vMin, _, hMin⟩ := Finset.exists_mem_eq_inf' (Finset.univ_nonempty : (Finset.univ : Finset V).Nonempty) z
  rw [hMax, hMin]
  linarith [(abs_le.mp (le_linfNorm z vMax)).2, (abs_le.mp (le_linfNorm z vMin)).1]

private theorem softmax_tvDist_tanh_sharp_witness {β δ : ℝ} (hβ : 0 ≤ β) (hδ : 0 ≤ δ) :
    let z₁ : Fin 2 → ℝ := ![-(δ / 2), δ / 2]
    let z₂ : Fin 2 → ℝ := ![δ / 2, -(δ / 2)]
    linfDist z₁ z₂ = δ ∧
      tvDist (softmax β z₁) (softmax β z₂) = Real.tanh (β * δ / 2) := by
  intro z₁ z₂
  have hlinf : linfDist z₁ z₂ = δ := by
    refine le_antisymm (linfNorm_le_of_forall fun i => ?_) ?_
    · fin_cases i
      · change |z₁ 0 - z₂ 0| ≤ δ
        simp only [z₁, z₂, Matrix.cons_val_zero]
        rw [show -(δ / 2) - δ / 2 = -δ by ring, abs_neg, abs_of_nonneg hδ]
      · change |z₁ 1 - z₂ 1| ≤ δ
        simp only [z₁, z₂, Matrix.cons_val_one, Matrix.cons_val_zero]
        rw [show δ / 2 - -(δ / 2) = δ by ring, abs_of_nonneg hδ]
    · have h0 := le_linfNorm (fun v => z₁ v - z₂ v) 0
      simp only [z₁, z₂, Matrix.cons_val_zero] at h0
      rwa [show -(δ / 2) - δ / 2 = -δ by ring, abs_neg, abs_of_nonneg hδ] at h0
  have htv : tvDist (softmax β z₁) (softmax β z₂) = Real.tanh (β * δ / 2) := by
    unfold tvDist softmax
    rw [Fin.sum_univ_two, Fin.sum_univ_two, Fin.sum_univ_two]
    simp only [z₁, z₂, Matrix.cons_val_zero, Matrix.cons_val_one]
    rw [show β * -(δ / 2) = -(β * δ / 2) by ring, show β * (δ / 2) = β * δ / 2 by ring]
    set t := β * δ / 2
    have ht_nn : 0 ≤ t := by positivity
    have hden_pos : 0 < Real.exp t + Real.exp (-t) := add_pos (Real.exp_pos t) (Real.exp_pos (-t))
    have hge : Real.exp (-t) ≤ Real.exp t := Real.exp_le_exp.mpr (by linarith)
    rw [add_comm (Real.exp (-t)) (Real.exp t),
      show Real.exp (-t) / (Real.exp t + Real.exp (-t)) - Real.exp t / (Real.exp t + Real.exp (-t)) =
        -((Real.exp t - Real.exp (-t)) / (Real.exp t + Real.exp (-t))) by field_simp [hden_pos.ne']; ring,
      show Real.exp t / (Real.exp t + Real.exp (-t)) - Real.exp (-t) / (Real.exp t + Real.exp (-t)) =
        (Real.exp t - Real.exp (-t)) / (Real.exp t + Real.exp (-t)) by field_simp [hden_pos.ne'],
      abs_neg, abs_of_nonneg (div_nonneg (sub_nonneg.mpr hge) hden_pos.le),
      Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq,
      div_div_div_cancel_right₀ (by norm_num : (2 : ℝ) ≠ 0)]
    ring
  exact ⟨hlinf, htv⟩

/-- Bhattacharyya coefficient (Hellinger affinity) of two finite distributions. -/
noncomputable def affinity {V : Type*} [Fintype V] (p q : V → ℝ) : ℝ :=
  ∑ v, Real.sqrt (p v * q v)

private theorem centered_log_ratio {p q : ℝ} (hp : 0 < p) (hq : 0 < q) (c : ℝ) :
    q * Real.exp (-c) + p * Real.exp c =
      Real.sqrt (p * q) * (2 * Real.cosh ((Real.log q - Real.log p) / 2 - c)) := by
  have hs : Real.sqrt (p * q) = Real.exp ((Real.log p + Real.log q) / 2) := by
    rw [Real.exp_half, Real.exp_add, Real.exp_log hp, Real.exp_log hq]
  rw [hs, Real.cosh_eq]
  have hq' : Real.exp ((Real.log p + Real.log q) / 2) *
      Real.exp ((Real.log q - Real.log p) / 2 - c) = q * Real.exp (-c) := by
    rw [← Real.exp_add, show (Real.log p + Real.log q) / 2 +
      ((Real.log q - Real.log p) / 2 - c) = Real.log q + -c by ring,
      Real.exp_add, Real.exp_log hq]
  have hp' : Real.exp ((Real.log p + Real.log q) / 2) *
      Real.exp (-((Real.log q - Real.log p) / 2 - c)) = p * Real.exp c := by
    rw [← Real.exp_add, show (Real.log p + Real.log q) / 2 +
      -((Real.log q - Real.log p) / 2 - c) = Real.log p + c by ring,
      Real.exp_add, Real.exp_log hp]
  linarith

/-- The one-step Bhattacharyya affinity of two Softmax laws is at least the reciprocal `cosh` of
one quarter of the inverse-temperature-scaled logit oscillation. -/
theorem softmax_affinity_ge_inv_cosh {V : Type*} [Fintype V] [Nonempty V] {β : ℝ}
    (hβ : 0 ≤ β) (z z' : V → ℝ) :
    (Real.cosh (β * vecOsc (fun v => z' v - z v) / 4))⁻¹ ≤ affinity (softmax β z) (softmax β z') := by
  classical
  let d := fun v => z' v - z v
  let m := Finset.univ.inf' Finset.univ_nonempty d
  let M := Finset.univ.sup' Finset.univ_nonempty d
  let t := β * vecOsc d / 4
  let c := β * (M + m) / 4 +
    (Real.log (∑ v, Real.exp (β * z v)) - Real.log (∑ v, Real.exp (β * z' v))) / 2
  let p := softmax β z
  let q := softmax β z'
  have ht : 0 ≤ t := div_nonneg (mul_nonneg hβ (vecOsc_nonneg _)) (by norm_num)
  have hbound (v : V) : |(Real.log (q v) - Real.log (p v)) / 2 - c| ≤ t := by
    rw [show Real.log (q v) = _ from log_softmax β z' v, show Real.log (p v) = _ from log_softmax β z v]
    have hmin : m ≤ d v := Finset.inf'_le _ (Finset.mem_univ v)
    have hmax : d v ≤ M := Finset.le_sup' _ (Finset.mem_univ v)
    change _ ≤ β * (M - m) / 4
    dsimp only [d] at hmin hmax
    dsimp only [c]
    exact abs_le.mpr ⟨by nlinarith [mul_nonneg hβ (sub_nonneg.mpr hmin)],
      by nlinarith [mul_nonneg hβ (sub_nonneg.mpr hmax)]⟩
  have hpoint (v : V) :
      q v * Real.exp (-c) + p v * Real.exp c ≤ Real.sqrt (p v * q v) * (2 * Real.cosh t) := by
    rw [centered_log_ratio (softmax_pos β z v) (softmax_pos β z' v) c]
    have hcosh : Real.cosh ((Real.log (q v) - Real.log (p v)) / 2 - c) ≤ Real.cosh t :=
      Real.cosh_le_cosh.mpr (by simpa [abs_of_nonneg ht] using hbound v)
    exact mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hcosh (by norm_num)) (Real.sqrt_nonneg _)
  have hsum := Finset.sum_le_sum fun v (_ : v ∈ Finset.univ) => hpoint v
  rw [Finset.sum_add_distrib, ← Finset.sum_mul, ← Finset.sum_mul, ← Finset.sum_mul,
    show (∑ v, q v) = 1 from softmax_sum_one β z', show (∑ v, p v) = 1 from softmax_sum_one β z,
    one_mul, one_mul] at hsum
  change (Real.cosh t)⁻¹ ≤ ∑ v, Real.sqrt (p v * q v)
  apply (inv_le_iff_one_le_mul₀ (Real.cosh_pos t)).mpr
  have hc := Real.one_le_cosh c
  rw [Real.cosh_eq] at hc
  linarith

/-- Classical variation–affinity inequality (`TV(p, q)² + BC(p, q)² ≤ 1`) for finite probability
vectors. -/
theorem variation_sq_add_affinity_sq_le_one {V : Type*} [Fintype V] {p q : V → ℝ}
    (hp : IsProbDist p) (hq : IsProbDist q) : (tvDist p q) ^ 2 + (affinity p q) ^ 2 ≤ 1 := by
  let a := fun v => Real.sqrt (p v)
  let b := fun v => Real.sqrt (q v)
  have ha (v : V) : (a v) ^ 2 = p v := Real.sq_sqrt (hp.1 v)
  have hb (v : V) : (b v) ^ 2 = q v := Real.sq_sqrt (hq.1 v)
  have hab (v : V) : a v * b v = Real.sqrt (p v * q v) := (Real.sqrt_mul (hp.1 v) _).symm
  have hdiff (v : V) : |a v - b v| * (a v + b v) = |p v - q v| := by
    rw [← abs_of_nonneg (add_nonneg (Real.sqrt_nonneg (p v)) (Real.sqrt_nonneg (q v))) (a := a v + b v),
      ← abs_mul, ← ha v, ← hb v]
    congr 1
    ring
  have hm (v : V) : |a v - b v| ^ 2 = p v + q v - 2 * Real.sqrt (p v * q v) := by
    rw [sq_abs, ← hab v, ← ha v, ← hb v]
    ring
  have hplus (v : V) : (a v + b v) ^ 2 = p v + q v + 2 * Real.sqrt (p v * q v) := by
    rw [← hab v, ← ha v, ← hb v]
    ring
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ (fun v => |a v - b v|) (fun v => a v + b v)
  simp_rw [hdiff, hm, hplus] at hcs
  rw [Finset.sum_sub_distrib, Finset.sum_add_distrib, ← Finset.mul_sum, Finset.sum_add_distrib,
    Finset.sum_add_distrib, ← Finset.mul_sum, hp.2, hq.2] at hcs
  unfold tvDist affinity
  nlinarith

/-- Opposing binary logit gaps attain the local affinity bound for every magnitude. -/
theorem binary_softmax_affinity_eq_inv_cosh {β δ : ℝ} (hβ : 0 ≤ β) (hδ : 0 ≤ δ) :
    let z : Fin 2 → ℝ := ![-(δ / 2), δ / 2]
    let z' : Fin 2 → ℝ := ![δ / 2, -(δ / 2)]
    affinity (softmax β z) (softmax β z') = (Real.cosh (β * δ / 2))⁻¹ := by
  intro z z'
  let t := β * δ / 2
  obtain ⟨hlinf, htv⟩ := softmax_tvDist_tanh_sharp_witness hβ hδ
  change linfDist z z' = δ at hlinf
  change tvDist (softmax β z) (softmax β z') = Real.tanh t at htv
  have hosc := vecOsc_le_two_mul_linfNorm (fun v => z' v - z v)
  change vecOsc (fun v => z' v - z v) ≤ 2 * linfDist z' z at hosc
  rw [linfDist_symm, hlinf] at hosc
  have hn := mul_nonneg hβ (vecOsc_nonneg (fun v => z' v - z v))
  have ht : 0 ≤ t := by dsimp [t]; positivity
  have hcosh : Real.cosh (β * vecOsc (fun v => z' v - z v) / 4) ≤ Real.cosh t := by
    apply Real.cosh_le_cosh.mpr
    rw [abs_of_nonneg (div_nonneg hn (by norm_num)), abs_of_nonneg ht]
    dsimp [t]
    nlinarith [mul_nonneg hβ (sub_nonneg.mpr hosc)]
  have lower := (inv_anti₀ (Real.cosh_pos _) hcosh).trans (softmax_affinity_ge_inv_cosh hβ z z')
  have hunit : (Real.tanh t) ^ 2 + (Real.cosh t)⁻¹ ^ 2 = 1 := by
    rw [Real.tanh_eq_sinh_div_cosh]
    field_simp [(Real.cosh_pos t).ne']
    linarith [Real.cosh_sq_sub_sinh_sq t]
  have hcircle := variation_sq_add_affinity_sq_le_one (softmax_isProbDist β z) (softmax_isProbDist β z')
  rw [htv] at hcircle
  have hpos := inv_pos.mpr (Real.cosh_pos t)
  exact le_antisymm (by nlinarith [sq_nonneg (affinity (softmax β z) (softmax β z') - (Real.cosh t)⁻¹)]) lower

/-- Conditional affinities multiply as lower bounds even when rows depend on the full prefix. -/
theorem trajectory_affinity_ge_prod {V : Type*} [Fintype V] {P Q : ARPolicy V}
    (hP : IsValidARPolicy P) (hQ : IsValidARPolicy Q) (a : ℕ → ℝ) (ha : ∀ t, 0 ≤ a t)
    (hrow : ∀ t h, a t ≤ affinity (P t h) (Q t h)) (T : ℕ) :
    (∏ t ∈ Finset.range T, a t) ≤ affinity (trajProb P T) (trajProb Q T) := by
  induction T with
  | zero => simp [affinity, trajProb]
  | succ T ih =>
    rw [Finset.prod_range_succ]
    calc
      _ ≤ affinity (trajProb P T) (trajProb Q T) * a T := mul_le_mul_of_nonneg_right ih (ha T)
      _ = ∑ h : Fin T → V, Real.sqrt (trajProb P T h * trajProb Q T h) * a T := Finset.sum_mul _ _ _
      _ ≤ ∑ h : Fin T → V, Real.sqrt (trajProb P T h * trajProb Q T h) * affinity (P T h) (Q T h) :=
        Finset.sum_le_sum fun h _ => mul_le_mul_of_nonneg_left (hrow T h) (Real.sqrt_nonneg _)
      _ = affinity (trajProb P (T + 1)) (trajProb Q (T + 1)) := by
        unfold affinity
        rw [Fintype.sum_equiv (finSuccEquivProd T V)
          (fun y => Real.sqrt (trajProb P (T + 1) y * trajProb Q (T + 1) y))
          (fun z => Real.sqrt ((trajProb P T z.1 * P T z.1 z.2) * (trajProb Q T z.1 * Q T z.1 z.2)))
          (fun _ => rfl), Fintype.sum_prod_type]
        refine Finset.sum_congr rfl fun h _ => ?_
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun v _ => ?_
        rw [← Real.sqrt_mul (mul_nonneg ((trajProb_isProbDist hP T).1 h) ((trajProb_isProbDist hQ T).1 h))]
        congr 1
        ring

/-- Full trajectory variation bound under time-dependent scaled logit oscillation budgets. -/
theorem softmax_trajectory_variation_affinity_budget {V : Type*} [Fintype V] [Nonempty V]
    {β : ℝ} (hβ : 0 ≤ β) (Z Z' : (t : ℕ) → (Fin t → V) → V → ℝ) (b : ℕ → ℝ)
    (hb : ∀ t h, β * vecOsc (fun v => Z' t h v - Z t h v) ≤ b t) (T : ℕ) :
    (tvDist (trajProb (softmaxARPolicy β Z) T) (trajProb (softmaxARPolicy β Z') T)) ^ 2 +
      (∏ t ∈ Finset.range T, (Real.cosh (b t / 4))⁻¹) ^ 2 ≤ 1 := by
  let P := softmaxARPolicy β Z
  let Q := softmaxARPolicy β Z'
  have hP : IsValidARPolicy P := softmaxARPolicy_isValid β Z
  have hQ : IsValidARPolicy Q := softmaxARPolicy_isValid β Z'
  let a := fun t => (Real.cosh (b t / 4))⁻¹
  have ha (t : ℕ) : 0 ≤ a t := inv_nonneg.mpr (Real.cosh_pos _).le
  have hrow (t : ℕ) (h : Fin t → V) : a t ≤ affinity (P t h) (Q t h) := by
    have h0 := mul_nonneg hβ (vecOsc_nonneg (fun v => Z' t h v - Z t h v))
    have ht := hb t h
    have hcosh : Real.cosh (β * vecOsc (fun v => Z' t h v - Z t h v) / 4) ≤ Real.cosh (b t / 4) := by
      apply Real.cosh_le_cosh.mpr
      rw [abs_of_nonneg (by linarith : 0 ≤ β * vecOsc (fun v => Z' t h v - Z t h v) / 4),
        abs_of_nonneg (by linarith : 0 ≤ b t / 4)]
      linarith
    exact (inv_anti₀ (Real.cosh_pos _) hcosh).trans (softmax_affinity_ge_inv_cosh hβ (Z t h) (Z' t h))
  have hh := trajectory_affinity_ge_prod hP hQ a ha hrow T
  have hn := Finset.prod_nonneg (s := Finset.range T) (fun t _ => ha t)
  have hsq := pow_le_pow_left₀ hn hh 2
  exact (add_le_add_right hsq _).trans
    (variation_sq_add_affinity_sq_le_one (trajProb_isProbDist hP T) (trajProb_isProbDist hQ T))

end SoftmaxTrajectoryAffinity

/-! ## Part VI: Optimal Variation of Two Adaptive Softmax Draws -/

section OptimalTwoStepVariation

private theorem sum_pos_part {V : Type*} [Fintype V] [DecidableEq V] (f : V → ℝ) :
    (∑ i, max (f i) 0) = ∑ i ∈ Finset.univ.filter (fun i => 0 ≤ f i), f i := by
  rw [Finset.sum_filter]
  exact Finset.sum_congr rfl fun i _ => by by_cases h : 0 ≤ f i <;> simp [h, le_of_not_ge]

private theorem event_cross {V : Type*} [Fintype V] [DecidableEq V] {p q : V → ℝ}
    (hp : IsProbDist p) (hq : IsProbDist q) {K : ℝ}
    (hcross : ∀ i j, p i * q j ≤ K * q i * p j) (S : Finset V) :
    (∑ i ∈ S, p i) * (1 - ∑ i ∈ S, q i) ≤ K * (∑ i ∈ S, q i) * (1 - ∑ i ∈ S, p i) := by
  have hpc : 1 - (∑ i ∈ S, p i) = ∑ j ∈ Sᶜ, p j := by linarith [Finset.sum_add_sum_compl S p, hp.2]
  have hqc : 1 - (∑ i ∈ S, q i) = ∑ j ∈ Sᶜ, q j := by linarith [Finset.sum_add_sum_compl S q, hq.2]
  rw [hpc, hqc, Finset.mul_sum S q K, Finset.sum_mul, Finset.sum_mul]
  refine Finset.sum_le_sum fun i _ => ?_
  rw [Finset.mul_sum, Finset.mul_sum]
  exact Finset.sum_le_sum fun j _ => hcross i j

/-- The weighted one-step hockey-stick divergence has a universal quadratic upper envelope
`(r * s - d)² / (r² - 1)` when incoming masses are written as `s², d²`. -/
theorem weighted_profile_upper {V : Type*} [Fintype V] {p q : V → ℝ}
    (hp : IsProbDist p) (hq : IsProbDist q) {r s d : ℝ} (hr : 1 < r)
    (hcross : ∀ i j, p i * q j ≤ r ^ 2 * q i * p j) :
    (∑ i, max (s ^ 2 * p i - d ^ 2 * q i) 0) ≤ (r * s - d) ^ 2 / (r ^ 2 - 1) := by
  classical
  let S := Finset.univ.filter (fun i => 0 ≤ s ^ 2 * p i - d ^ 2 * q i)
  let x := ∑ i ∈ S, p i
  let y := ∑ i ∈ S, q i
  have hy : 0 ≤ y := Finset.sum_nonneg fun i _ => hq.1 i
  have hc : x * (1 - y) ≤ r ^ 2 * y * (1 - x) := event_cross hp hq hcross S
  have hk : 0 < r ^ 2 - 1 := by nlinarith
  let D := 1 + (r ^ 2 - 1) * y
  have hD : 0 < D := by dsimp [D]; positivity
  have hxy : 0 ≤ r ^ 2 * y - x * D := by dsimp [D]; nlinarith only [hc]
  rw [sum_pos_part, Finset.sum_sub_distrib, ← Finset.mul_sum, ← Finset.mul_sum]
  change s ^ 2 * x - d ^ 2 * y ≤ _
  apply (le_div_iff₀ hk).mpr
  apply (le_of_mul_le_mul_right (a := D) · hD)
  have hnn := mul_nonneg (mul_nonneg (sq_nonneg s) hk.le) hxy
  dsimp [D] at *
  nlinarith only [hnn, sq_nonneg (r * s - d * (1 + (r ^ 2 - 1) * y))]

private def twoMass (x y : ℝ) : Bool → ℝ := fun i => if i then x else y

/-- Every interior weighted problem attains the quadratic upper envelope with two strictly positive
binary rows. -/
theorem weighted_profile_sharp (r s d : ℝ) (hr : 1 < r) (hs : 0 < s) (hd : 0 < d)
    (hlo : d < r * s) (hhi : s < r * d) :
    ∃ p q : Bool → ℝ, IsProbDist p ∧ IsProbDist q ∧ (∀ i, 0 < p i ∧ 0 < q i) ∧
      (∀ i j, p i * q j ≤ r ^ 2 * q i * p j) ∧
      (∑ i, max (s ^ 2 * p i - d ^ 2 * q i) 0) = (r * s - d) ^ 2 / (r ^ 2 - 1) := by
  let k := r ^ 2 - 1
  let u := r * s - d
  let v := r * d - s
  have hk : 0 < k := by dsimp [k]; nlinarith
  have hu : 0 < u := sub_pos.mpr hlo
  have hv : 0 < v := sub_pos.mpr hhi
  have hr0 : 0 < r := lt_trans zero_lt_one hr
  let p := twoMass (r * u / (s * k)) (v / (s * k))
  let q := twoMass (u / (d * k)) (r * v / (d * k))
  have hpos (i) : 0 < p i ∧ 0 < q i := by cases i <;> dsimp [p, q, twoMass] <;> constructor <;> positivity
  have hp : IsProbDist p := by
    refine ⟨fun i => (hpos i).1.le, ?_⟩
    simp [p, twoMass]
    field_simp [hs.ne', hk.ne']
    dsimp [u, v, k]; ring
  have hq : IsProbDist q := by
    refine ⟨fun i => (hpos i).2.le, ?_⟩
    simp [q, twoMass]
    field_simp [hd.ne', hk.ne']
    dsimp [u, v, k]; ring
  have heq : p true * q false = r ^ 2 * q true * p false := by dsimp [p, q, twoMass]; ring
  have hrr : 1 ≤ r ^ 2 := by linarith [show 0 < r ^ 2 - 1 from hk]
  have hown (i j) : q i * p j ≤ r ^ 2 * q i * p j := by
    have hh := mul_le_mul_of_nonneg_right hrr (mul_nonneg ((hpos i).2.le) ((hpos j).1.le))
    linarith
  refine ⟨p, q, hp, hq, hpos, ?_, ?_⟩
  · intro i j
    cases i <;> cases j
    · simpa [mul_comm] using hown false false
    · calc p false * q true ≤ q false * p true := by nlinarith [heq, hown true false]
           _ ≤ _ := hown false true
    · exact heq.le
    · simpa [mul_comm] using hown true true
  · have htrue : s ^ 2 * p true - d ^ 2 * q true = u ^ 2 / k := by
      dsimp [p, q, twoMass]
      field_simp [hs.ne', hd.ne', hk.ne']
      dsimp [u]; ring
    have hfalse : s ^ 2 * p false - d ^ 2 * q false = -(v ^ 2 / k) := by
      dsimp [p, q, twoMass]
      field_simp [hs.ne', hd.ne', hk.ne']
      dsimp [v]; ring
    rw [Fintype.sum_bool, htrue, hfalse, max_eq_left (div_nonneg (sq_nonneg u) hk.le),
      max_eq_right (neg_nonpos.mpr (div_nonneg (sq_nonneg v) hk.le))]
    simp [u, k]

private theorem variation_as_positive_sum {V : Type*} [Fintype V] [Nonempty V] {p q : V → ℝ}
    (hp : IsProbDist p) (hq : IsProbDist q) :
    tvDist p q = ∑ i, max (p i - q i) 0 := by
  classical
  rw [tvDist_symm, tvDist_eq_sum_pos_part hq hp, sum_pos_part]
  simp only [sub_nonneg]

private theorem two_step_tv_eq {V : Type*} [Fintype V] [Nonempty V] {P Q : ARPolicy V}
    (hP : IsValidARPolicy P) (hQ : IsValidARPolicy Q) :
    tvDist (trajProb P 2) (trajProb Q 2) =
      ∑ i : V, ∑ j : V, max (P 0 Fin.elim0 i * P 1 (fun _ => i) j -
        Q 0 Fin.elim0 i * Q 1 (fun _ => i) j) 0 := by
  rw [variation_as_positive_sum (trajProb_isProbDist hP 2) (trajProb_isProbDist hQ 2)]
  let e : (Fin 2 → V) ≃ V × V :=
    (finSuccEquivProd 1 V).trans ((Equiv.funUnique (Fin 1) V).prodCongr (Equiv.refl V))
  let g := fun z : V × V => max (P 0 Fin.elim0 z.1 * P 1 (fun _ => z.1) z.2 -
    Q 0 Fin.elim0 z.1 * Q 1 (fun _ => z.1) z.2) 0
  refine (Fintype.sum_equiv e _ g ?_).trans (Fintype.sum_prod_type g)
  intro y
  have hnil (z : Fin 0 → V) : z = Fin.elim0 := Subsingleton.elim _ _
  have hpre : (fun i : Fin 1 => y i.castSucc) = (fun _ : Fin 1 => y 0) := by
    funext i; fin_cases i; rfl
  simp [g, e, finSuccEquivProd, Equiv.funUnique, Equiv.piUnique, trajProb, hpre, hnil]

/-- On positive Softmax rows, the projective likelihood-ratio spread is exactly bounded by the
oscillation of the additive logit change. -/
theorem softmax_cross_iff_osc {V : Type*} [Fintype V] [Nonempty V] (z z' : V → ℝ)
    (r : ℝ) (hr : 0 < r) :
    (∀ i j, softmax 1 z i * softmax 1 z' j ≤ r ^ 4 * softmax 1 z' i * softmax 1 z j) ↔
      vecOsc (fun v => z' v - z v) ≤ 4 * Real.log r := by
  classical
  let f := fun v => z' v - z v
  have local_iff (i j : V) :
      softmax 1 z i * softmax 1 z' j ≤ r ^ 4 * softmax 1 z' i * softmax 1 z j ↔
        f j - f i ≤ 4 * Real.log r := by
    have hp := softmax_pos 1 z
    have hq := softmax_pos 1 z'
    rw [← Real.log_le_log_iff (mul_pos (hp i) (hq j)) (mul_pos (mul_pos (pow_pos hr _) (hq i)) (hp j)),
      Real.log_mul (hp i).ne' (hq j).ne', Real.log_mul (mul_pos (pow_pos hr _) (hq i)).ne' (hp j).ne',
      Real.log_mul (pow_pos hr _).ne' (hq i).ne', Real.log_pow]
    simp only [log_softmax, one_mul, f, Nat.cast_ofNat]
    constructor <;> intro h <;> linarith
  constructor
  · intro h
    obtain ⟨i, _, hi⟩ := Finset.exists_mem_eq_inf' Finset.univ_nonempty f
    obtain ⟨j, _, hj⟩ := Finset.exists_mem_eq_sup' Finset.univ_nonempty f
    change Finset.univ.sup' Finset.univ_nonempty f - Finset.univ.inf' Finset.univ_nonempty f ≤ _
    rw [hj, hi]
    exact (local_iff i j).mp (h i j)
  · intro h i j
    apply (local_iff i j).mpr
    apply le_trans _ h
    exact sub_le_sub (Finset.le_sup' f (Finset.mem_univ j)) (Finset.inf'_le f (Finset.mem_univ i))

private theorem sum_quadratic_profile {V : Type*} [Fintype V] {p q : V → ℝ}
    (hp : IsProbDist p) (hq : IsProbDist q) (r : ℝ) :
    (∑ i, (r ^ 2 * Real.sqrt (p i) - Real.sqrt (q i)) ^ 2) =
      r ^ 4 + 1 - 2 * r ^ 2 * affinity p q := by
  have hterm (i) : (r ^ 2 * Real.sqrt (p i) - Real.sqrt (q i)) ^ 2 =
      r ^ 4 * p i + q i - 2 * r ^ 2 * Real.sqrt (p i * q i) := by
    rw [Real.sqrt_mul (hp.1 i)]
    nlinarith only [Real.sq_sqrt (hp.1 i), Real.sq_sqrt (hq.1 i),
      congrArg (r ^ 4 * ·) (Real.sq_sqrt (hp.1 i))]
  simp_rw [hterm]
  rw [Finset.sum_sub_distrib, Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum, hp.2, hq.2, mul_one]
  rfl

/-- **Optimal Adaptive Two-Step Softmax Variation Upper Bound:**
Under identical per-prefix logit oscillation budgets `osc(Z' - Z) ≤ 4 log r` (`r > 1`), the
two-step trajectory total variation is bounded by `(r⁴ + 1 - 4 r³ / (1 + r²)) / (r⁴ - 1)`. -/
theorem adaptive_two_step_upper {V : Type*} [Fintype V] [Nonempty V]
    (r : ℝ) (hr : 1 < r) (Z Z' : (t : ℕ) → (Fin t → V) → V → ℝ)
    (hb : ∀ t < 2, ∀ h, vecOsc (fun v => Z' t h v - Z t h v) ≤ 4 * Real.log r) :
    tvDist (trajProb (softmaxARPolicy 1 Z) 2) (trajProb (softmaxARPolicy 1 Z') 2) ≤
      (r ^ 4 + 1 - 4 * r ^ 3 / (1 + r ^ 2)) / (r ^ 4 - 1) := by
  let P := softmaxARPolicy 1 Z
  let Q := softmaxARPolicy 1 Z'
  let p := P 0 Fin.elim0
  let q := Q 0 Fin.elim0
  have hP := softmaxARPolicy_isValid 1 Z
  have hQ := softmaxARPolicy_isValid 1 Z'
  have hp : IsProbDist p := hP 0 Fin.elim0
  have hq : IsProbDist q := hQ 0 Fin.elim0
  have hr0 := lt_trans zero_lt_one hr
  have hr2 : 1 < r ^ 2 := by nlinarith
  have hr4 : 0 < r ^ 4 - 1 := by nlinarith [sq_nonneg (r ^ 2 - 1)]
  have hcross (i : V) := (softmax_cross_iff_osc (Z 1 (fun _ => i)) (Z' 1 (fun _ => i)) r hr0).mpr
    (hb 1 (by decide) (fun _ => i))
  have hlocal (i : V) : (∑ j, max (p i * P 1 (fun _ => i) j - q i * Q 1 (fun _ => i) j) 0) ≤
      (r ^ 2 * Real.sqrt (p i) - Real.sqrt (q i)) ^ 2 / (r ^ 4 - 1) := by
    have h := weighted_profile_upper (s := Real.sqrt (p i)) (d := Real.sqrt (q i))
      (hP 1 (fun _ => i)) (hQ 1 (fun _ => i)) hr2 (by simpa [softmaxARPolicy, ← pow_mul] using hcross i)
    simpa [Real.sq_sqrt (hp.1 i), Real.sq_sqrt (hq.1 i), ← pow_mul, p, q, P, Q] using h
  have hosc := hb 0 (by decide) Fin.elim0
  let ω := vecOsc (fun v => Z' 0 Fin.elim0 v - Z 0 Fin.elim0 v)
  have hω : 0 ≤ ω := vecOsc_nonneg _
  have hlog : 0 ≤ Real.log r := Real.log_nonneg hr.le
  have hcosh : Real.cosh (ω / 4) ≤ Real.cosh (Real.log r) := by
    apply Real.cosh_le_cosh.mpr
    rw [abs_of_nonneg (div_nonneg hω (by norm_num)), abs_of_nonneg hlog]
    change ω ≤ _ at hosc; linarith
  have ha : (Real.cosh (Real.log r))⁻¹ ≤ affinity p q :=
    (inv_anti₀ (Real.cosh_pos _) hcosh).trans (by
      simpa [ω, p, q, P, Q, softmaxARPolicy] using
        (softmax_affinity_ge_inv_cosh (β := 1) zero_le_one (Z 0 Fin.elim0) (Z' 0 Fin.elim0)))
  have hid : (Real.cosh (Real.log r))⁻¹ = 2 * r / (1 + r ^ 2) := by
    rw [Real.cosh_eq, Real.exp_neg, Real.exp_log hr0]
    field_simp [hr0.ne']; ring
  rw [hid] at ha
  change tvDist (trajProb P 2) (trajProb Q 2) ≤ _
  rw [two_step_tv_eq hP hQ]
  refine (Finset.sum_le_sum fun i _ => hlocal i).trans ?_
  rw [← Finset.sum_div, sum_quadratic_profile hp hq]
  apply div_le_div_of_nonneg_right _ hr4.le
  have hh := mul_le_mul_of_nonneg_left ha (by positivity : 0 ≤ 2 * r ^ 2)
  have hre : 2 * r ^ 2 * (2 * r / (1 + r ^ 2)) = 4 * r ^ 3 / (1 + r ^ 2) := by ring
  linarith

private theorem softmax_log_prob {V : Type*} [Fintype V] {p : V → ℝ} (hp : IsProbDist p)
    (hpos : ∀ i, 0 < p i) : softmax 1 (fun i => Real.log (p i)) = p := by
  funext i
  simp [softmax, Real.exp_log (hpos _), hp.2]

/-- **Sharpness of Adaptive Two-Step Softmax Variation:**
Two strictly positive binary conditional laws attain the exact two-step optimum at every `r > 1`. -/
theorem adaptive_two_step_sharp (r : ℝ) (hr : 1 < r) :
    ∃ Z Z' : (t : ℕ) → (Fin t → Bool) → Bool → ℝ,
      (∀ t < 2, ∀ h, vecOsc (fun v => Z' t h v - Z t h v) ≤ 4 * Real.log r) ∧
      tvDist (trajProb (softmaxARPolicy 1 Z) 2) (trajProb (softmaxARPolicy 1 Z') 2) =
      (r ^ 4 + 1 - 4 * r ^ 3 / (1 + r ^ 2)) / (r ^ 4 - 1) := by
  classical
  let s := twoMass r 1
  let d := twoMass 1 r
  let D := 1 + r ^ 2
  let p := fun i => (s i) ^ 2 / D
  let q := fun i => (d i) ^ 2 / D
  have hr0 := lt_trans zero_lt_one hr
  have hr2 : 1 < r ^ 2 := by nlinarith
  have hD : 0 < D := by dsimp [D]; positivity
  have hr4 : 0 < r ^ 4 - 1 := by nlinarith [sq_nonneg (r ^ 2 - 1)]
  have hs (i) : 0 < s i := by cases i <;> simp [s, twoMass, hr0]
  have hd (i) : 0 < d i := by cases i <;> simp [d, twoMass, hr0]
  have hpos (i) : 0 < p i ∧ 0 < q i := ⟨div_pos (pow_pos (hs i) _) hD, div_pos (pow_pos (hd i) _) hD⟩
  have hp : IsProbDist p := by
    refine ⟨fun i => (hpos i).1.le, ?_⟩
    rw [Fintype.sum_bool]
    change r ^ 2 / D + 1 ^ 2 / D = 1
    rw [← add_div, one_pow, add_comm (r ^ 2), div_self hD.ne']
  have hq : IsProbDist q := by
    refine ⟨fun i => (hpos i).2.le, ?_⟩
    rw [Fintype.sum_bool]
    change 1 ^ 2 / D + r ^ 2 / D = 1
    rw [← add_div, one_pow, div_self hD.ne']
  have hcross0 (i j) : p i * q j ≤ r ^ 4 * q i * p j := by
    cases i <;> cases j <;> simp only [p, q, s, d, twoMass, Bool.false_eq_true, ↓reduceIte, one_pow] <;>
      field_simp [hD.ne'] <;> nlinarith [mul_nonneg (sq_nonneg r) hr4.le]
  have hnext (i : Bool) := weighted_profile_sharp (r ^ 2) (s i) (d i) hr2 (hs i) (hd i)
    (by cases i <;> dsimp [s, d, twoMass] <;> nlinarith [mul_pos hr0 (sub_pos.mpr hr2)])
    (by cases i <;> dsimp [s, d, twoMass] <;> nlinarith [mul_pos hr0 (sub_pos.mpr hr2)])
  choose a b hA hB hpos1 hcross1 hval using hnext
  let P : ARPolicy Bool := fun t h => if ht : t = 0 then p else a (h ⟨0, Nat.pos_of_ne_zero ht⟩)
  let Q : ARPolicy Bool := fun t h => if ht : t = 0 then q else b (h ⟨0, Nat.pos_of_ne_zero ht⟩)
  have hP : IsValidARPolicy P := by intro t h; by_cases ht : t = 0 <;> simp [P, ht, hp, hA]
  have hQ : IsValidARPolicy Q := by intro t h; by_cases ht : t = 0 <;> simp [Q, ht, hq, hB]
  have hstrict (t) (h : Fin t → Bool) (i) : 0 < P t h i ∧ 0 < Q t h i := by
    by_cases ht : t = 0
    · simpa [P, Q, ht] using hpos i
    · simpa [P, Q, ht] using hpos1 (h ⟨0, Nat.pos_of_ne_zero ht⟩) i
  let Z := fun t (h : Fin t → Bool) i => Real.log (P t h i)
  let Z' := fun t (h : Fin t → Bool) i => Real.log (Q t h i)
  have hZ (t) (h : Fin t → Bool) : softmax 1 (Z t h) = P t h := softmax_log_prob (hP t h) (fun i => (hstrict t h i).1)
  have hZ' (t) (h : Fin t → Bool) : softmax 1 (Z' t h) = Q t h := softmax_log_prob (hQ t h) (fun i => (hstrict t h i).2)
  refine ⟨Z, Z', ?_, ?_⟩
  · intro t _ h
    apply (softmax_cross_iff_osc _ _ _ hr0).mp
    rw [hZ, hZ']
    by_cases ht : t = 0
    · simpa [P, Q, ht] using hcross0
    · simpa [P, Q, ht, ← pow_mul] using hcross1 (h ⟨0, Nat.pos_of_ne_zero ht⟩)
  · have h1 : softmaxARPolicy 1 Z = P := funext fun t => funext (hZ t)
    have h2 : softmaxARPolicy 1 Z' = Q := funext fun t => funext (hZ' t)
    rw [h1, h2, two_step_tv_eq hP hQ]
    change (∑ i, ∑ j, max (p i * a i j - q i * b i j) 0) = _
    have hnormalized i : (∑ j, max (p i * a i j - q i * b i j) 0) =
        ((r ^ 2 * s i - d i) ^ 2 / (r ^ 4 - 1)) / D := by
      rw [← show (∑ j, max ((s i) ^ 2 * a i j - (d i) ^ 2 * b i j) 0) =
        (r ^ 2 * s i - d i) ^ 2 / (r ^ 4 - 1) by simpa [← pow_mul] using hval i, Finset.sum_div]
      apply Finset.sum_congr rfl
      intro j _
      rw [← max_div_div_right hD.le, zero_div]
      congr 1
      dsimp [p, q]; ring
    rw [Finset.sum_congr rfl (fun i _ => hnormalized i)]
    simp only [Fintype.sum_bool, s, d, twoMass, ↓reduceIte, Bool.false_eq_true]
    dsimp [D]
    field_simp [hr4.ne', show 1 + r ^ 2 ≠ 0 from hD.ne']
    ring

/-- Explicit rational witness at odds spread `r⁴ = 16` (`r = 2`), attaining trajectory TV `53 / 75`. -/
theorem adaptive_two_step_at_sixteen (P Q : ARPolicy Bool) (hP : IsValidARPolicy P) (hQ : IsValidARPolicy Q)
    (hp0 : ∀ h, P 0 h true = 4 / 5) (hq0 : ∀ h, Q 0 h true = 1 / 5)
    (hp1 : ∀ h : Fin 1 → Bool, P 1 h true = if h 0 then 14 / 15 else 8 / 15)
    (hq1 : ∀ h : Fin 1 → Bool, Q 1 h true = if h 0 then 7 / 15 else 1 / 15) :
    tvDist (trajProb P 2) (trajProb Q 2) = 53 / 75 := by
  have hf (R : ARPolicy Bool) (hR : IsValidARPolicy R) (t) (h : Fin t → Bool) :
      R t h false = 1 - R t h true := by
    have hsum := (hR t h).2
    rw [Fintype.sum_bool] at hsum
    linarith
  rw [two_step_tv_eq hP hQ]
  norm_num [Fintype.sum_bool, hf P hP, hf Q hQ, hp0, hq0, hp1, hq1, max_def]

end OptimalTwoStepVariation

end StandaloneProofs.AutomataAndObservability.ChainOfThoughtParityAndSharpTrajectoryVariation
