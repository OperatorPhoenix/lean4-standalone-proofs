import Mathlib

/-!
# Multiscale Causal Emergence 2.0, Approximate Lumpability, CoT Epiphenomenality & End-to-End 4-Grain Stability

A self-contained Lean 4 formalization of multiscale causal emergence, approximate stochastic
lumpability, quantitative chain-of-thought (CoT) faithfulness vs. epiphenomenality, end-to-end
4-grain micro-to-macro stability, and the scale–capacity–emergence dichotomy:

- **Part I — Stochastic Channels, Birkhoff–Dobrushin–Hodge Contraction & Hoel CE 2.0 Primitives:**
  Finite discrete probability distributions, total variation metric, Birkhoff–Hopf–Seneta TV
  contraction (`birkhoff_hopf_tv_le_tanh`), the `GL`- and shift-invariant 4-cycle Hodge oscillation
  ceiling on softmax Dobrushin ergodicity (`dobrushin_rowSoftmaxTemp_le_tanh_hodge`), Hoel's
  size-free Causal Emergence 2.0 primitives (`determinism`, `degeneracy`, `causalPrimitives`),
  exact multiscale telescoping conservation (`multiscale_cp_telescoping_conservation`), Emergent
  Complexity (`emergentComplexity`) bounds, dual lumpable emergence mechanisms (degeneracy collapse
  vs. intra-block noise absorption), 3-scale positive-`EC` hierarchy (`Fin 8 → Fin 4 → Bool`),
  quantitative Dobrushin–Hodge ceilings on `CP(T)`, and the 4-state `non_lumpable_emergence_mirage`.
- **Part II — Approximate Stochastic Lumpability, Dobrushin–Hodge Rollout Caps, Section-Mirage Law
  & Pure QIF `g`-Vulnerability Unification:**
  Fiber `lumpabilityDefect`, Hoel uniform fiber averaging (`hoelFiberAvg`), the sharp binary vs.
  ternary+ simplex Chebyshev-center dichotomy (`1/2` on `Bool`/`Fin 2` vs. `(1 - 1/m)` lower bound
  and unique optimality of `hoelFiberAvg` on `Fin m`), Dobrushin channel contraction and uniform
  infinite-horizon macro rollout TV caps (`δ / (1 - τ)` and `δ / (1 - tanh(β Ω(L) / 4))`) with
  all-horizon sharpness attainment, quantitative CE 2.0 section-mirage continuity
  (`ce2_section_mirage_hoel_bound`), and **self-contained pure QIF `g`-vulnerability**
  (`gVulnerability`, `bayesVulnerability`, `postGVuln`, `blackwell_qif_data_processing`,
  `gVulnerability_eq_postGVuln_detGarbling`, and the exact general-channel Bayes sufficiency `iff`
  characterized by common MAP secrets per fiber/support).
- **Part III — Multiscale Causal Emergence of Chain-of-Thought & Epiphenomenality Dichotomy:**
  Rectangular CE 2.0 primitives (`rectDet`, `rectDeg`, `rectCP`), dimension-free elementary Pinsker
  inequality (`tvDist_sq_le_klDiv`), the 3-scale CoT causal path `(Baseline → Prompt-Only Erased →
  Full (Prompt, CoT))` with `cotDeltaCP = avg I(C; A | P) / log |A|`, the exact biconditional
  `IsEpiphenomenalCoT ↔ cotDeltaCP = 0` and global erasure lumpability equivalence
  (`erasure_lumpable_iff_forall_cotDeltaCP_zero`), quantitative faithfulness lower bounds on
  `cotDeltaCP`, sharp faithful-vs-epiphenomenal separation and 3-scale reasoning hierarchy
  witnesses, post-hoc rationalization mirage obstructions, and Dobrushin–Hodge attention-collapse
  ceilings on `cotDeltaCP`.
- **Part IV — End-to-End 4-Grain Micro-to-Macro Stability:**
  Depth-`L` residual-stack perturbation recurrences (`depth_L_residual_drift_bound`,
  `depth_L_residual_drift_uniform_product`), calculus-free sharp Softmax-to-TV Lipschitz bounds
  (`softmax_tvDist_le_tanh_osc`, `softmax_tvDist_le_half_beta_linf`, `Fin 2` zero-slack witness),
  exact telescoping autoregressive trajectory TV coupling (`autoregressive_tv_telescoping_bound`),
  the master 4-grain composition theorem (`master_micro_to_macro_4grain_stability`) chaining raw
  layerwise weight perturbations → readout logits → Softmax TV → `T`-token trajectory & QIF
  leakage drift, and an exact subspace-firewalled low-rank edit zero-macro-drift corollary.
- **Part V — Scale–Capacity–Emergence Dichotomy & Compositional Scaling Thresholds:**
  Information-theoretic `K`-chamber bottleneck (`causalPrimitives_le_log_ratio_of_chamber_factored`),
  Zaslavsky chamber-aliasing micro `CP` ceiling (`zaslavsky_aliasing_cp_ceiling`), sub-threshold
  capacity-induced macro emergence vs. post-threshold micro refinement
  (`capacity_induced_macro_emergence_and_micro_refinement`), Schaeffer-style compositional
  trajectory slope amplification `(1 - ε)^T` (`compositional_trajectory_slope_amplification`), and
  sharp two-sided emergence scale thresholds (`exact_emergence_scale_iff`,
  `emergence_failure_wall_below_scale`, `emergence_threshold_sandwich`).

## Prior Art & Attribution

- **Provenance:** **`Mechanization of Known Theorem`** + **`Conditional Reduction / Cross-Domain Bridge`** + **`Exact Sharpening / Boundary Counterexample`**.
- **Causal Emergence 2.0, Lumpability & Entropy Continuity:**
  - John G. Kemeny and J. Laurie Snell (1960), *Finite Markov Chains*, Van Nostrand — strong
    lumpability of finite Markov chains.
  - Garrett Birkhoff (1957), Eberhard Hopf (1963), and Eugene Seneta — projective-metric /
    Dobrushin ergodicity contraction bounds (`tanh(Ω / 4)`).
  - Erik P. Hoel, Larissa Albantakis, and Giulio Tononi (PNAS 2013, 110(49)), *"Quantifying causal
    emergence shows that macro can beat micro"* — original causal emergence framework.
  - Erik Hoel (2025, `arXiv:2503.13395`), *"Causal Emergence 2.0: Quantifying emergent
    complexity"* — size-free causal primitives (`Det`, `Deg`, `CP`), multiscale apportionment
    (`ΔCP_r`), and emergent complexity `EC = H(w)`.
- **Chain-of-Thought Causal Faithfulness & Epiphenomenality:**
  - Miles Turpin, Julian Michael, Ethan Perez, and Samuel R. Bowman (NeurIPS 2023), *"Language
    Models Don't Always Say What They Think: Unfaithful Explanations in Chain-of-Thought Prompting"*
    — empirical demonstration of unfaithful post-hoc rationalization in CoT.
  - Tamera Lanham et al. (2023, `arXiv:2307.13702`), *"Measuring Faithfulness in Chain-of-Thought
    Reasoning"* — intervention and erasure tests for CoT causal faithfulness.
  - William Merrill and Ashish Sabharwal (ICLR 2024), *"The Expressive Power of Transformers with
    Chain of Thought"* — formal characterization of intermediate reasoning steps.
- **Blackwell–QIF Data Processing & Autoregressive Trajectory Stability:**
  - David Blackwell (1953), *"Equivalent Comparisons of Experiments"*, *Annals of Mathematical
    Statistics* 24(2), pp. 265–272 — Blackwell channel ordering and garbling equivalence.
  - Alessandro Abate, Frank Redig, and Ilya Tkachev (2014), *"On the effect of perturbation of
    conditional probabilities in total variation"*, *Statistics & Probability Letters* 88, pp. 1–8
    — finite-horizon perturbed conditional kernel TV bounds.
  - Mário S. Alvim, Konstantinos Chatzikokolakis, Annabelle McIver, Carroll Morgan, Catuscia
    Palamidessi, and Geoffrey Smith (2020), *The Science of Quantitative Information Flow*,
    Springer — posterior `g`-vulnerability, Bayes vulnerability, and Blackwell–QIF data-processing
    inequalities.
- **Scale–Capacity–Emergence Dichotomy:**
  - Thomas Zaslavsky (1975), *Facing Up to Arrangements: Face-Count Formulas for Partitions of
    Space by Hyperplanes*, Memoirs of the AMS 154 — hyperplane arrangement chamber counts
    `∑_{k=0}^d C(m, k)`.
  - Jason Wei et al. (TMLR 2022), *"Emergent Abilities of Large Language Models"* — empirical
    characterization of sharp capability transitions with scale.
  - Rylan Schaeffer, Brando Miranda, and Sanmi Koyejo (NeurIPS 2023, Outstanding Paper), *"Are
    Emergent Abilities of Large Language Models a Mirage?"* — sharp jumps in nonlinear/compositional
    metrics `(1 - ε)^T` from smooth power-law per-token error `ε(N) = C N^{-α}`.

## Scope & Non-Claims

- All theorems apply to finite-state discrete stochastic channels `K : X → Y → ℝ`, finite
  vocabularies `V`, finite horizons `T`, and declared finite coarse-graining partitions `π : S → Q`.
- Empirical Causal Emergence 2.0 scores on real networks depend on the declared macro-partition
  `π`; no algorithmic partition-search optimality is claimed.
- The CoT epiphenomenality equivalence `IsEpiphenomenalCoT ↔ cotDeltaCP = 0` characterizes
  observational/interventional dependence of the final answer distribution on the scratchpad
  conditional on the prompt; it does not certify semantic truth or human-interpretable correctness
  of the generated reasoning text.
- The 4-grain micro-to-macro stability theorem propagates caller-supplied per-layer Lipschitz
  constants and perturbation norms; linear horizon scaling `T · ε` can saturate near `1` at long
  horizons unless per-step drift scales as `o(1 / T)`.
- The scale–capacity–emergence theorems analyze exact algebraic properties of `K`-chamber-factored
  channels, Bernoulli compositional trajectories `(1 - ε)^T`, and parametric power-law error curves
  `ε(N) = C N^{-α}`; they do not derive empirical scaling exponents `α` from neural network
  training dynamics.
-/

set_option autoImplicit false

namespace StandaloneProofs.MechanisticInterpretability.MultiscaleCausalEmergenceAndCoTEpiphenomenality

open scoped BigOperators Matrix
open Finset Matrix

noncomputable section

/-! ## Part I: Finite Stochastic Channels, Birkhoff–Dobrushin–Hodge Contraction & Hoel CE 2.0 Primitives -/

section ChannelsAndHodgeContraction

/-- A finite discrete probability distribution on `α`. -/
def IsProbDist {α : Type*} [Fintype α] (p : α → ℝ) : Prop :=
  (∀ a : α, 0 ≤ p a) ∧ (∑ a : α, p a) = 1

/-- A finite row-stochastic channel `K : X → Y → ℝ` (`∀ x, IsProbDist (K x)`). -/
def IsStochasticChannel {X Y : Type*} [Fintype Y] (K : X → Y → ℝ) : Prop :=
  ∀ x : X, IsProbDist (K x)

/-- Total variation distance `TV(p, q) = (1 / 2) ∑_a |p a - q a|` on a finite space `α`. -/
def tvDist {α : Type*} [Fintype α] (p q : α → ℝ) : ℝ :=
  (1 / 2 : ℝ) * ∑ a : α, |p a - q a|

theorem tvDist_nonneg {α : Type*} [Fintype α] (p q : α → ℝ) : 0 ≤ tvDist p q :=
  mul_nonneg (by norm_num) (Finset.sum_nonneg fun _ _ => abs_nonneg _)

theorem tvDist_symm {α : Type*} [Fintype α] (p q : α → ℝ) : tvDist p q = tvDist q p :=
  congrArg ((1 / 2 : ℝ) * ·) (Finset.sum_congr rfl fun a _ => abs_sub_comm (p a) (q a))

theorem tvDist_self {α : Type*} [Fintype α] (p : α → ℝ) : tvDist p p = 0 := by
  simp [tvDist]

theorem tvDist_eq_zero_iff {α : Type*} [Fintype α] (p q : α → ℝ) : tvDist p q = 0 ↔ p = q := by
  unfold tvDist
  constructor
  · intro h
    have hsum : ∑ a : α, |p a - q a| = 0 := by linarith
    have hall := (Finset.sum_eq_zero_iff_of_nonneg fun a _ => abs_nonneg (p a - q a)).mp hsum
    funext a
    exact sub_eq_zero.mp (abs_eq_zero.mp (hall a (Finset.mem_univ a)))
  · rintro rfl; simp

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
    exact Finset.sum_le_sum fun a _ =>
      abs_le.mpr ⟨by linarith [hp.1 a, hq.1 a], by linarith [hp.1 a, hq.1 a]⟩
  rw [hp.2, hq.2] at hsum; linarith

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
  rw [← Finset.sum_sub_distrib]; unfold tvDist; linarith

/-- Positive-part and negative-part representations of TV distance for equal-sum vectors. -/
theorem tvDist_eq_sum_posPart {K : Type*} [Fintype K] (p q : K → ℝ)
    (heq : ∑ j : K, p j = ∑ j : K, q j) :
    tvDist p q = ∑ j : K, max (p j - q j) 0 ∧ tvDist p q = ∑ j : K, max (q j - p j) 0 := by
  have hdiff_zero : ∑ j : K, (p j - q j) = 0 := by
    rw [Finset.sum_sub_distrib, heq, sub_self]
  have hpos_id : ∀ x : ℝ, x + |x| = 2 * max x 0 := fun x => by
    rcases le_total 0 x with hx | hx
    · rw [abs_of_nonneg hx, max_eq_left hx]; ring
    · rw [abs_of_nonpos hx, max_eq_right hx]; ring
  have hneg_id : ∀ x : ℝ, |x| - x = 2 * max (-x) 0 := fun x => by
    rcases le_total 0 x with hx | hx
    · rw [abs_of_nonneg hx, max_eq_right (neg_nonpos.mpr hx)]; ring
    · rw [abs_of_nonpos hx, max_eq_left (neg_nonneg.mpr hx)]; ring
  have h1 : 2 * ∑ j : K, max (p j - q j) 0 = ∑ j : K, |p j - q j| := by
    rw [Finset.mul_sum]
    have hs : ∑ j : K, 2 * max (p j - q j) 0 = ∑ j : K, ((p j - q j) + |p j - q j|) :=
      Finset.sum_congr rfl fun j _ => (hpos_id (p j - q j)).symm
    rw [hs, Finset.sum_add_distrib, hdiff_zero, zero_add]
  have h2 : 2 * ∑ j : K, max (q j - p j) 0 = ∑ j : K, |p j - q j| := by
    rw [Finset.mul_sum]
    have hs : ∑ j : K, 2 * max (q j - p j) 0 = ∑ j : K, (|p j - q j| - (p j - q j)) :=
      Finset.sum_congr rfl fun j _ => by
        have : q j - p j = -(p j - q j) := by ring
        rw [this, ← hneg_id (p j - q j)]
    rw [hs, Finset.sum_sub_distrib, hdiff_zero, sub_zero]
  unfold tvDist
  exact ⟨by linarith, by linarith⟩

/-- Matrix composition `(K * G)(x, z) = ∑_y K(x, y) G(y, z)` of two finite channels. -/
def channelComp {X Y Z : Type*} [Fintype Y] (K : X → Y → ℝ) (G : Y → Z → ℝ) (x : X) (z : Z) : ℝ :=
  ∑ y : Y, K x y * G y z

/-- Deterministic quotient garbling `π : Y → Z` as a `0/1`-valued row-stochastic channel. -/
def detGarbling {Y Z : Type*} [DecidableEq Z] (π : Y → Z) (y : Y) (z : Z) : ℝ :=
  if π y = z then 1 else 0

theorem channelComp_isStochasticChannel {X Y Z : Type*} [Fintype Y] [Fintype Z]
    {K : X → Y → ℝ} {G : Y → Z → ℝ}
    (hK : IsStochasticChannel K) (hG : IsStochasticChannel G) :
    IsStochasticChannel (channelComp K G) := by
  intro x
  refine ⟨fun z => Finset.sum_nonneg fun y _ => mul_nonneg ((hK x).1 y) ((hG y).1 z), ?_⟩
  unfold channelComp
  rw [Finset.sum_comm]
  have hinner : ∀ y : Y, ∑ z : Z, K x y * G y z = K x y := fun y => by
    rw [← Finset.mul_sum, (hG y).2, mul_one]
  rw [Finset.sum_congr rfl (fun y _ => hinner y), (hK x).2]

theorem detGarbling_isStochasticChannel {Y Z : Type*} [Fintype Z] [DecidableEq Z] (π : Y → Z) :
    IsStochasticChannel (detGarbling π) := fun _ =>
  ⟨fun _ => by unfold detGarbling; split_ifs <;> norm_num, by unfold detGarbling; simp⟩

theorem channelComp_detGarbling {X Y Z : Type*} [Fintype Y] [DecidableEq Z]
    (K : X → Y → ℝ) (π : Y → Z) (x : X) (z : Z) :
    channelComp K (detGarbling π) x z =
      ∑ y ∈ Finset.univ.filter (fun y => π y = z), K x y := by
  unfold channelComp detGarbling
  rw [Finset.sum_filter]
  refine Finset.sum_congr rfl fun y _ => ?_
  split_ifs <;> ring

/-- Stochastic channel contraction of total variation distance. -/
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
          congr 1; exact Finset.sum_congr rfl fun y _ => by ring
      _ ≤ ∑ z : Z, ∑ y : Y, |(K₁ x y - K₂ x y) * G y z| :=
          Finset.sum_le_sum fun z _ => Finset.abs_sum_le_sum_abs _ _
      _ = ∑ z : Z, ∑ y : Y, |K₁ x y - K₂ x y| * G y z := by
          refine Finset.sum_congr rfl fun z _ => Finset.sum_congr rfl fun y _ => ?_
          rw [abs_mul, abs_of_nonneg ((hG y).1 z)]
      _ = ∑ y : Y, |K₁ x y - K₂ x y| * ∑ z : Z, G y z := by
          rw [Finset.sum_comm]
          exact Finset.sum_congr rfl fun y _ => (Finset.mul_sum _ _ _).symm
      _ = ∑ y : Y, |K₁ x y - K₂ x y| :=
          Finset.sum_congr rfl fun y _ => by rw [(hG y).2, mul_one]
  linarith

/-- Probabilistic strong lumpability predicate: rows of `K` are constant on every fiber of `π`. -/
def IsProbLumpable {S Q V : Type*} (π : S → Q) (K : S → V → ℝ) : Prop :=
  ∀ s₁ s₂ : S, π s₁ = π s₂ → ∀ v : V, K s₁ v = K s₂ v

/-- Exact probabilistic lumpability factorization: `IsProbLumpable π K ↔ ∃ Kbar, K = Kbar ∘ π`. -/
theorem lumpable_iff_continuation_factors {S Q V : Type*} (π : S → Q) (K : S → V → ℝ) :
    IsProbLumpable π K ↔ ∃ Kbar : Q → V → ℝ, ∀ (s : S) (v : V), K s v = Kbar (π s) v := by
  refine ⟨fun hlump => ?_, fun ⟨Kbar, hfac⟩ s₁ s₂ hfib v => by rw [hfac, hfac, hfib]⟩
  classical
  refine ⟨fun q v => if h : ∃ s : S, π s = q then K (Classical.choose h) v else 0, fun s v => ?_⟩
  have hex : ∃ s' : S, π s' = π s := ⟨s, rfl⟩
  simp only [hex, ↓reduceDIte]
  exact hlump s (Classical.choose hex) (Classical.choose_spec hex).symm v

/-- Irreversible `(1/2) * TV` error floor under any non-lumpable quotient. -/
theorem non_lumpable_forces_positive_tv_loss {S Q V : Type*} [Fintype V]
    (π : S → Q) (K : S → V → ℝ) (Kbar : Q → V → ℝ)
    {s₁ s₂ : S} (hfib : π s₁ = π s₂) :
    (1 / 2 : ℝ) * tvDist (K s₁) (K s₂) ≤
      max (tvDist (K s₁) (Kbar (π s₁))) (tvDist (K s₂) (Kbar (π s₂))) := by
  have htri := tvDist_triangle (K s₁) (Kbar (π s₁)) (K s₂)
  rw [hfib] at htri ⊢
  rw [tvDist_symm (Kbar (π s₂)) (K s₂)] at htri
  linarith [le_max_left (tvDist (K s₁) (Kbar (π s₂))) (tvDist (K s₂) (Kbar (π s₂))),
    le_max_right (tvDist (K s₁) (Kbar (π s₂))) (tvDist (K s₂) (Kbar (π s₂)))]

/-! ### Softmax, 4-Cycle Hodge Oscillation & Birkhoff–Dobrushin–Hodge Contraction -/

/-- Inverse-temperature softmax on a finite alphabet `V`. -/
def softmax {V : Type*} [Fintype V] (β : ℝ) (z : V → ℝ) (v : V) : ℝ :=
  Real.exp (β * z v) / ∑ j : V, Real.exp (β * z j)

theorem softmax_denom_pos {V : Type*} [Fintype V] [Nonempty V] (β : ℝ) (z : V → ℝ) :
    0 < ∑ j : V, Real.exp (β * z j) :=
  Finset.sum_pos (fun _ _ => Real.exp_pos _) Finset.univ_nonempty

theorem softmax_pos {V : Type*} [Fintype V] [Nonempty V] (β : ℝ) (z : V → ℝ) (v : V) :
    0 < softmax β z v :=
  div_pos (Real.exp_pos _) (softmax_denom_pos β z)

theorem softmax_sum_one {V : Type*} [Fintype V] [Nonempty V] (β : ℝ) (z : V → ℝ) :
    ∑ v : V, softmax β z v = 1 := by
  unfold softmax
  rw [← Finset.sum_div, div_self (softmax_denom_pos β z).ne']

/-- Row-wise inverse-temperature softmax `rowSoftmaxTemp β L i = softmax β (L i)`. -/
def rowSoftmaxTemp {Q K : Type*} [Fintype K] (β : ℝ) (L : Q → K → ℝ) (i : Q) : K → ℝ :=
  softmax β (L i)

theorem rowSoftmaxTemp_isStochasticChannel {Q K : Type*} [Fintype K] [Nonempty K]
    (β : ℝ) (L : Q → K → ℝ) : IsStochasticChannel (rowSoftmaxTemp β L) := fun i =>
  ⟨fun j => (softmax_pos β (L i) j).le, softmax_sum_one β (L i)⟩

/-- Four-corner cross-difference (2×2 square 4-cycle Hodge residue) of a logit matrix `L`. -/
def fourCorner {Q K : Type*} (L : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) : ℝ :=
  L i₁ j₁ - L i₁ j₂ - L i₂ j₁ + L i₂ j₂

/-- Dobrushin ergodicity coefficient `τ(A) = max_{i₁, i₂} TV(A i₁, A i₂)`. -/
def dobrushinCoeff {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K] (A : Q → K → ℝ) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty (fun p : Q × Q => tvDist (A p.1) (A p.2))

/-- Max 4-cycle Hodge oscillation `Ω(L) = max_{i₁,i₂,j₁,j₂} fourCorner L i₁ i₂ j₁ j₂`. -/
def hodgeOscillation {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K]
    (L : Q → K → ℝ) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty
    (fun t : (Q × Q) × (K × K) => fourCorner L t.1.1 t.1.2 t.2.1 t.2.2)

theorem tvDist_le_dobrushinCoeff {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K]
    (A : Q → K → ℝ) (i₁ i₂ : Q) : tvDist (A i₁) (A i₂) ≤ dobrushinCoeff A :=
  Finset.le_sup' (fun p : Q × Q => tvDist (A p.1) (A p.2)) (Finset.mem_univ (i₁, i₂))

theorem dobrushinCoeff_le_iff {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K]
    (A : Q → K → ℝ) (c : ℝ) :
    dobrushinCoeff A ≤ c ↔ ∀ i₁ i₂ : Q, tvDist (A i₁) (A i₂) ≤ c := by
  unfold dobrushinCoeff
  rw [Finset.sup'_le_iff]
  exact ⟨fun h i₁ i₂ => h (i₁, i₂) (Finset.mem_univ _), fun h ⟨i₁, i₂⟩ _ => h i₁ i₂⟩

theorem dobrushinCoeff_nonneg {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K]
    (A : Q → K → ℝ) : 0 ≤ dobrushinCoeff A := by
  obtain ⟨i₀⟩ := ‹Nonempty Q›
  exact le_trans (tvDist_nonneg (A i₀) (A i₀)) (tvDist_le_dobrushinCoeff A i₀ i₀)

theorem fourCorner_le_hodgeOscillation {Q K : Type*} [Fintype Q] [Nonempty Q]
    [Fintype K] [Nonempty K] (L : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) :
    fourCorner L i₁ i₂ j₁ j₂ ≤ hodgeOscillation L :=
  Finset.le_sup'
    (fun t : (Q × Q) × (K × K) => fourCorner L t.1.1 t.1.2 t.2.1 t.2.2)
    (Finset.mem_univ ((i₁, i₂), (j₁, j₂)))

theorem hodgeOscillation_nonneg {Q K : Type*} [Fintype Q] [Nonempty Q]
    [Fintype K] [Nonempty K] (L : Q → K → ℝ) : 0 ≤ hodgeOscillation L := by
  obtain ⟨i₀⟩ := ‹Nonempty Q›
  obtain ⟨j₀⟩ := ‹Nonempty K›
  have h0 : fourCorner L i₀ i₀ j₀ j₀ = 0 := by unfold fourCorner; ring
  linarith [fourCorner_le_hodgeOscillation L i₀ i₀ j₀ j₀]

/-- Birkhoff–Seneta linear ratio TV bound. -/
theorem birkhoff_tv_ratio_bound {K : Type*} [Fintype K] (p q : K → ℝ) {m M : ℝ} (hmM : m < M)
    (hp : ∑ j : K, p j = 1) (hq : ∑ j : K, q j = 1)
    (hlo : ∀ j : K, m * q j ≤ p j) (hhi : ∀ j : K, p j ≤ M * q j) :
    tvDist p q ≤ (M - 1) * (1 - m) / (M - m) := by
  classical
  have hm1 : m ≤ 1 := by
    have hs : ∑ j : K, m * q j ≤ ∑ j : K, p j := Finset.sum_le_sum fun j _ => hlo j
    rw [← Finset.mul_sum, hq, hp, mul_one] at hs; exact hs
  have h1M : 1 ≤ M := by
    have hs : ∑ j : K, p j ≤ ∑ j : K, M * q j := Finset.sum_le_sum fun j _ => hhi j
    rw [← Finset.mul_sum, hq, hp, mul_one] at hs; exact hs
  let S : Finset K := Finset.univ.filter (fun j => q j ≤ p j)
  let a : ℝ := ∑ j ∈ S, q j
  have hcompl : ∑ j ∈ Sᶜ, q j = 1 - a := by
    have hadd := Finset.sum_add_sum_compl S q
    rw [hq] at hadd; dsimp [a]; linarith
  have htv_S : tvDist p q ≤ (M - 1) * a := by
    rw [(tvDist_eq_sum_posPart p q (hp.trans hq.symm)).1]
    have hsplit : ∑ j : K, max (p j - q j) 0 = ∑ j ∈ S, (p j - q j) := by
      rw [← Finset.sum_add_sum_compl S]
      have hS : ∑ j ∈ S, max (p j - q j) 0 = ∑ j ∈ S, (p j - q j) :=
        Finset.sum_congr rfl fun j hj => max_eq_left (sub_nonneg.mpr (Finset.mem_filter.mp hj).2)
      have hSc : ∑ j ∈ Sᶜ, max (p j - q j) 0 = 0 :=
        Finset.sum_eq_zero fun j hj => by
          have hlt : p j < q j := by
            have := Finset.mem_compl.mp hj
            simp only [S, Finset.mem_filter, Finset.mem_univ, true_and, not_le] at this; exact this
          exact max_eq_right (sub_nonpos.mpr hlt.le)
      rw [hS, hSc, add_zero]
    rw [hsplit]; dsimp [a]; rw [Finset.mul_sum]
    exact Finset.sum_le_sum fun j _ => by linarith [hhi j]
  have htv_Sc : tvDist p q ≤ (1 - m) * (1 - a) := by
    rw [(tvDist_eq_sum_posPart p q (hp.trans hq.symm)).2]
    have hsplit : ∑ j : K, max (q j - p j) 0 = ∑ j ∈ Sᶜ, (q j - p j) := by
      rw [← Finset.sum_add_sum_compl S]
      have hS : ∑ j ∈ S, max (q j - p j) 0 = 0 :=
        Finset.sum_eq_zero fun j hj => max_eq_right (sub_nonpos.mpr (Finset.mem_filter.mp hj).2)
      have hSc : ∑ j ∈ Sᶜ, max (q j - p j) 0 = ∑ j ∈ Sᶜ, (q j - p j) :=
        Finset.sum_congr rfl fun j hj => by
          have hlt : p j < q j := by
            have := Finset.mem_compl.mp hj
            simp only [S, Finset.mem_filter, Finset.mem_univ, true_and, not_le] at this; exact this
          exact max_eq_left (sub_nonneg.mpr hlt.le)
      rw [hS, hSc, zero_add]
    rw [hsplit, ← hcompl, Finset.mul_sum]
    exact Finset.sum_le_sum fun j _ => by linarith [hlo j]
  have hcomb : (M - m) * tvDist p q ≤ (M - 1) * (1 - m) := by
    have h1 := mul_le_mul_of_nonneg_left htv_S (sub_nonneg.mpr hm1)
    have h2 := mul_le_mul_of_nonneg_left htv_Sc (sub_nonneg.mpr h1M)
    linarith
  exact (le_div_iff₀ (sub_pos.mpr hmM)).mpr (by linarith)

/-- Sharp AM-GM step of Birkhoff–Hopf–Seneta contraction. -/
theorem birkhoff_amgm_ratio {m M : ℝ} (hm : 0 < m) (hmM : m < M) :
    (M - 1) * (1 - m) / (M - m) ≤ (Real.sqrt (M / m) - 1) / (Real.sqrt (M / m) + 1) := by
  have hM : 0 < M := lt_trans hm hmM
  have hsm : 0 < Real.sqrt m := Real.sqrt_pos.mpr hm
  have hsM : 0 < Real.sqrt M := Real.sqrt_pos.mpr hM
  have hrhs_eq : (Real.sqrt (M / m) - 1) / (Real.sqrt (M / m) + 1) =
      (Real.sqrt M - Real.sqrt m) ^ 2 / (M - m) := by
    rw [Real.sqrt_div hM.le m]
    have hsum_pos : 0 < Real.sqrt M + Real.sqrt m := add_pos hsM hsm
    have hdiff_sq : (Real.sqrt M - Real.sqrt m) * (Real.sqrt M + Real.sqrt m) = M - m := by
      have : (Real.sqrt M) ^ 2 - (Real.sqrt m) ^ 2 = M - m := by
        rw [Real.sq_sqrt hM.le, Real.sq_sqrt hm.le]
      linarith
    have h1 : (Real.sqrt M / Real.sqrt m - 1) / (Real.sqrt M / Real.sqrt m + 1) =
        (Real.sqrt M - Real.sqrt m) / (Real.sqrt M + Real.sqrt m) := by
      field_simp [hsm.ne', hsum_pos.ne']
    rw [h1, div_eq_div_iff hsum_pos.ne' (sub_pos.mpr hmM).ne']
    nlinarith
  rw [hrhs_eq]
  apply div_le_div_of_nonneg_right _ (sub_pos.mpr hmM).le
  have hexcess : (Real.sqrt M - Real.sqrt m) ^ 2 - (M - 1) * (1 - m) =
      (Real.sqrt M * Real.sqrt m - 1) ^ 2 := by
    have hsqM : Real.sqrt M ^ 2 = M := Real.sq_sqrt hM.le
    have hsqm : Real.sqrt m ^ 2 = m := Real.sq_sqrt hm.le
    nlinarith
  nlinarith [sq_nonneg (Real.sqrt M * Real.sqrt m - 1)]

theorem sqrt_ratio_eq_tanh_log {R : ℝ} (hR : 0 < R) :
    (Real.sqrt R - 1) / (Real.sqrt R + 1) = Real.tanh (Real.log R / 4) := by
  set t := Real.log R / 4
  have het_pos : 0 < Real.exp t := Real.exp_pos t
  have hsqrt_eq : Real.sqrt R = Real.exp (2 * t) := by
    have h2t : 2 * t = Real.log R / 2 := by dsimp [t]; ring
    rw [h2t]
    have hsq : Real.exp (Real.log R / 2) ^ 2 = R := by
      rw [← Real.exp_nat_mul]
      have : (2 : ℕ) * (Real.log R / 2) = Real.log R := by push_cast; ring
      rw [this, Real.exp_log hR]
    exact (Real.sqrt_eq_iff_eq_sq hR.le (Real.exp_pos _).le).mpr hsq.symm
  rw [hsqrt_eq, Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq]
  have hexp2 : Real.exp (2 * t) = Real.exp t * Real.exp t := by rw [← Real.exp_add]; congr 1; ring
  rw [hexp2, Real.exp_neg t]
  field_simp [het_pos.ne']

theorem tanh_mono {x y : ℝ} (hxy : x ≤ y) : Real.tanh x ≤ Real.tanh y := by
  rw [Real.tanh_eq_sinh_div_cosh, Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq,
    Real.sinh_eq, Real.cosh_eq]
  have hcx : 0 < (Real.exp x + Real.exp (-x)) / 2 := by positivity
  have hcy : 0 < (Real.exp y + Real.exp (-y)) / 2 := by positivity
  rw [div_le_div_iff₀ hcx hcy]
  have hprod : Real.exp x * Real.exp (-y) ≤ Real.exp y * Real.exp (-x) :=
    mul_le_mul (Real.exp_le_exp.mpr hxy) (Real.exp_le_exp.mpr (by linarith))
      (Real.exp_pos _).le (Real.exp_pos _).le
  linarith

theorem tanh_lt_one (x : ℝ) : Real.tanh x < 1 := by
  rw [Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq]
  have hc : 0 < (Real.exp x + Real.exp (-x)) / 2 := by positivity
  rw [div_lt_one hc]
  linarith [Real.exp_pos (-x)]

/-- **Birkhoff–Hopf–Seneta TV Contraction:** for positive probability distributions `p, q` whose
log-ratio oscillation is `≤ Ω`, `TV(p, q) ≤ tanh(Ω / 4)`. -/
theorem birkhoff_hopf_tv_le_tanh {K : Type*} [Fintype K] [Nonempty K] (p q : K → ℝ) {Ω : ℝ}
    (hp0 : ∀ j : K, 0 < p j) (hq0 : ∀ j : K, 0 < q j)
    (hp : ∑ j : K, p j = 1) (hq : ∑ j : K, q j = 1)
    (hosc : ∀ j k : K, Real.log (p j / q j) - Real.log (p k / q k) ≤ Ω) :
    tvDist p q ≤ Real.tanh (Ω / 4) := by
  obtain ⟨j_min, _, hj_min⟩ := Finset.exists_min_image Finset.univ (fun j => p j / q j)
    Finset.univ_nonempty
  obtain ⟨j_max, _, hj_max⟩ := Finset.exists_max_image Finset.univ (fun j => p j / q j)
    Finset.univ_nonempty
  set m := p j_min / q j_min
  set M := p j_max / q j_max
  have hm : 0 < m := div_pos (hp0 j_min) (hq0 j_min)
  have hM : 0 < M := div_pos (hp0 j_max) (hq0 j_max)
  have hlo : ∀ j : K, m * q j ≤ p j := fun j =>
    (le_div_iff₀ (hq0 j)).mp (hj_min j (Finset.mem_univ j))
  have hhi : ∀ j : K, p j ≤ M * q j := fun j =>
    (div_le_iff₀ (hq0 j)).mp (hj_max j (Finset.mem_univ j))
  have hmM_le : m ≤ M := hj_min j_max (Finset.mem_univ j_max)
  have hlogR : Real.log (M / m) ≤ Ω := by
    rw [Real.log_div hM.ne' hm.ne']; exact hosc j_max j_min
  rcases eq_or_lt_of_le hmM_le with heq | hmM
  · have hΩ0 : 0 ≤ Ω := by have := hosc j_min j_min; linarith
    have hm1 : m = 1 := by
      have hs1 : ∑ j : K, m * q j ≤ ∑ j : K, p j := Finset.sum_le_sum fun j _ => hlo j
      have hs2 : ∑ j : K, p j ≤ ∑ j : K, M * q j := Finset.sum_le_sum fun j _ => hhi j
      rw [← Finset.mul_sum, hq, hp, mul_one] at hs1 hs2; linarith
    have hpq : p = q := funext fun j => by
      have h1 := hlo j; have h2 := hhi j; rw [← heq] at h2; rw [hm1, one_mul] at h1 h2; linarith
    rw [hpq, tvDist_self]
    have h0 : Real.tanh 0 = 0 := by simp [Real.tanh_eq_sinh_div_cosh]
    rw [← h0]; exact tanh_mono (by linarith)
  · have h1 := birkhoff_tv_ratio_bound p q hmM hp hq hlo hhi
    have h2 := birkhoff_amgm_ratio hm hmM
    have h3 := sqrt_ratio_eq_tanh_log (div_pos hM hm)
    have h4 := tanh_mono (div_le_div_of_nonneg_right hlogR (by norm_num : (0 : ℝ) ≤ 4))
    linarith

/-- **Birkhoff–Dobrushin–Hodge Softmax Contraction:**
For every `β ≥ 0` and real logit matrix `L : Q → K → ℝ`,
`dobrushinCoeff (rowSoftmaxTemp β L) ≤ tanh(β * hodgeOscillation L / 4) < 1`. -/
theorem dobrushin_rowSoftmaxTemp_le_tanh_hodge {Q K : Type*} [Fintype Q] [Nonempty Q]
    [Fintype K] [Nonempty K] (β : ℝ) (hβ : 0 ≤ β) (L : Q → K → ℝ) :
    dobrushinCoeff (rowSoftmaxTemp β L) ≤ Real.tanh (β * hodgeOscillation L / 4) ∧
      dobrushinCoeff (rowSoftmaxTemp β L) < 1 := by
  have hbound : dobrushinCoeff (rowSoftmaxTemp β L) ≤ Real.tanh (β * hodgeOscillation L / 4) := by
    rw [dobrushinCoeff_le_iff]
    intro i₁ i₂
    have hp0 : ∀ j : K, 0 < rowSoftmaxTemp β L i₁ j := fun j => softmax_pos β (L i₁) j
    have hq0 : ∀ j : K, 0 < rowSoftmaxTemp β L i₂ j := fun j => softmax_pos β (L i₂) j
    refine birkhoff_hopf_tv_le_tanh (rowSoftmaxTemp β L i₁) (rowSoftmaxTemp β L i₂)
      hp0 hq0 (softmax_sum_one β (L i₁)) (softmax_sum_one β (L i₂)) fun j₁ j₂ => ?_
    have hlog_sm : ∀ (i : Q) (j : K),
        Real.log (rowSoftmaxTemp β L i j) =
          β * L i j - Real.log (∑ k : K, Real.exp (β * L i k)) := fun i j => by
      unfold rowSoftmaxTemp softmax
      rw [Real.log_div (Real.exp_pos _).ne' (softmax_denom_pos β (L i)).ne', Real.log_exp]
    rw [Real.log_div (hp0 j₁).ne' (hq0 j₁).ne', Real.log_div (hp0 j₂).ne' (hq0 j₂).ne',
      hlog_sm i₁ j₁, hlog_sm i₂ j₁, hlog_sm i₁ j₂, hlog_sm i₂ j₂]
    have hrew : (β * L i₁ j₁ - Real.log (∑ k : K, Real.exp (β * L i₁ k)) -
        (β * L i₂ j₁ - Real.log (∑ k : K, Real.exp (β * L i₂ k)))) -
        (β * L i₁ j₂ - Real.log (∑ k : K, Real.exp (β * L i₁ k)) -
        (β * L i₂ j₂ - Real.log (∑ k : K, Real.exp (β * L i₂ k)))) =
        β * fourCorner L i₁ i₂ j₁ j₂ := by unfold fourCorner; ring
    rw [hrew]
    exact mul_le_mul_of_nonneg_left (fourCorner_le_hodgeOscillation L i₁ i₂ j₁ j₂) hβ
  exact ⟨hbound, lt_of_le_of_lt hbound (tanh_lt_one _)⟩

end ChannelsAndHodgeContraction

/-! ### Hoel Causal Emergence 2.0 Primitives, Multiscale Apportioning & Dobrushin–Hodge Ceiling -/

section CE2PrimitivesAndMultiscale

/-- Discrete Shannon entropy `H(p) = -∑_x p(x) log p(x)` (natural logarithm; base cancels in all
CE 2.0 ratios `H / log n`). -/
def shannonEnt {X : Type*} [Fintype X] (p : X → ℝ) : ℝ :=
  -∑ x : X, p x * Real.log (p x)

/-- Uniform-intervention mean effect distribution `E_F(y) = (1 / |X|) ∑_x T(x, y)`. -/
def meanEffect {X : Type*} [Fintype X] (T : X → X → ℝ) (y : X) : ℝ :=
  (1 / (Fintype.card X : ℝ)) * ∑ x : X, T x y

/-- Uniform average conditional row entropy `(1 / |X|) ∑_x H(T(x, ·))`. -/
def meanRowEnt {X : Type*} [Fintype X] (T : X → X → ℝ) : ℝ :=
  (1 / (Fintype.card X : ℝ)) * ∑ x : X, shannonEnt (T x)

/-- Hoel CE 2.0 size-free Determinism `Det(T) = 1 - meanRowEnt(T) / log |X|`. -/
def determinism {X : Type*} [Fintype X] (T : X → X → ℝ) : ℝ :=
  1 - meanRowEnt T / Real.log (Fintype.card X : ℝ)

/-- Hoel CE 2.0 size-free Degeneracy `Deg(T) = 1 - H(meanEffect T) / log |X|`. -/
def degeneracy {X : Type*} [Fintype X] (T : X → X → ℝ) : ℝ :=
  1 - shannonEnt (meanEffect T) / Real.log (Fintype.card X : ℝ)

/-- Hoel CE 2.0 Causal Primitives `CP(T) = Det(T) - Deg(T) = I(X_unif; Y) / log |X|`. -/
def causalPrimitives {X : Type*} [Fintype X] (T : X → X → ℝ) : ℝ :=
  determinism T - degeneracy T

theorem shannonEnt_nonneg {X : Type*} [Fintype X] {p : X → ℝ} (hp : IsProbDist p) :
    0 ≤ shannonEnt p := by
  unfold shannonEnt
  have hle : ∑ x : X, p x * Real.log (p x) ≤ 0 := Finset.sum_nonpos fun x _ => by
    have hp1 : p x ≤ 1 :=
      le_trans (Finset.single_le_sum (fun y _ => hp.1 y) (Finset.mem_univ x)) hp.2.le
    exact mul_nonpos_of_nonneg_of_nonpos (hp.1 x) (Real.log_nonpos (hp.1 x) hp1)
  linarith

theorem shannonEnt_le_log_card {X : Type*} [Fintype X] {p : X → ℝ} (hp : IsProbDist p)
    (hn : 1 ≤ Fintype.card X) :
    shannonEnt p ≤ Real.log (Fintype.card X : ℝ) := by
  have hn_pos : (0 : ℝ) < (Fintype.card X : ℝ) := by exact_mod_cast hn
  have hterm : ∀ x : X,
      p x * (-Real.log (Fintype.card X : ℝ) - Real.log (p x)) ≤
        (1 / (Fintype.card X : ℝ)) - p x := fun x => by
    rcases eq_or_lt_of_le (hp.1 x) with h0 | hpos
    · rw [← h0]; simp
    · have hlog := Real.log_le_sub_one_of_pos (show 0 < 1 / ((Fintype.card X : ℝ) * p x) by positivity)
      rw [one_div, Real.log_inv, Real.log_mul hn_pos.ne' hpos.ne'] at hlog
      have hmul := mul_le_mul_of_nonneg_left hlog hpos.le
      have hrhs : p x * (((Fintype.card X : ℝ) * p x)⁻¹ - 1) = 1 / (Fintype.card X : ℝ) - p x := by
        field_simp [hn_pos.ne', hpos.ne']
      linarith
  have hsum := Finset.sum_le_sum fun x (_ : x ∈ Finset.univ) => hterm x
  have hlhs : ∑ x : X, p x * (-Real.log (Fintype.card X : ℝ) - Real.log (p x)) =
      -Real.log (Fintype.card X : ℝ) + shannonEnt p := by
    unfold shannonEnt
    rw [Finset.sum_congr rfl fun x _ => show p x * (-Real.log (Fintype.card X : ℝ) - Real.log (p x)) =
      p x * (-Real.log (Fintype.card X : ℝ)) - p x * Real.log (p x) by ring,
      Finset.sum_sub_distrib, ← Finset.sum_mul, hp.2]
    ring
  have hrhs : ∑ x : X, (1 / (Fintype.card X : ℝ) - p x) = 0 := by
    rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, nsmul_eq_mul, hp.2]
    field_simp [hn_pos.ne']; ring
  linarith

theorem shannonEnt_dirac {X : Type*} [Fintype X] [DecidableEq X] (x₀ : X) :
    shannonEnt (fun x => if x = x₀ then (1 : ℝ) else 0) = 0 := by
  unfold shannonEnt
  rw [Finset.sum_eq_zero fun x _ => by dsimp only; split_ifs <;> simp, neg_zero]

theorem shannonEnt_uniform {X : Type*} [Fintype X] (hn : 1 ≤ Fintype.card X) :
    shannonEnt (fun _ : X => (1 : ℝ) / (Fintype.card X : ℝ)) = Real.log (Fintype.card X : ℝ) := by
  have hn_pos : (0 : ℝ) < (Fintype.card X : ℝ) := by exact_mod_cast hn
  unfold shannonEnt
  rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul, one_div, Real.log_inv]
  field_simp [hn_pos.ne']

theorem meanEffect_isProbDist {X : Type*} [Fintype X] {T : X → X → ℝ}
    (hT : IsStochasticChannel T) (hn : 1 ≤ Fintype.card X) :
    IsProbDist (meanEffect T) := by
  have hn_pos : (0 : ℝ) < (Fintype.card X : ℝ) := by exact_mod_cast hn
  refine ⟨fun y => mul_nonneg (by positivity) (Finset.sum_nonneg fun x _ => (hT x).1 y), ?_⟩
  unfold meanEffect
  rw [← Finset.mul_sum, Finset.sum_comm, Finset.sum_congr rfl (fun x _ => (hT x).2),
    Finset.sum_const, Finset.card_univ, nsmul_eq_mul, mul_one]
  field_simp [hn_pos.ne']

/-- Gibbs/concavity inequality for uniform-intervention mutual information:
`meanRowEnt T ≤ shannonEnt (meanEffect T)`. -/
theorem meanRowEnt_le_shannonEnt_meanEffect {X : Type*} [Fintype X] {T : X → X → ℝ}
    (hT : IsStochasticChannel T) (hn : 1 ≤ Fintype.card X) :
    meanRowEnt T ≤ shannonEnt (meanEffect T) := by
  have hn_pos : (0 : ℝ) < (Fintype.card X : ℝ) := by exact_mod_cast hn
  have hme := meanEffect_isProbDist hT hn
  have hrow : ∀ x : X,
      ∑ y : X, T x y * Real.log (meanEffect T y) ≤ ∑ y : X, T x y * Real.log (T x y) := fun x => by
    have hsum := Finset.sum_le_sum fun y (_ : y ∈ Finset.univ) => show
        T x y * (Real.log (meanEffect T y) - Real.log (T x y)) ≤ meanEffect T y - T x y by
      rcases eq_or_lt_of_le ((hT x).1 y) with h0 | hpos
      · rw [← h0]; simp [hme.1 y]
      · have hme_pos : 0 < meanEffect T y := mul_pos (by positivity)
          (lt_of_lt_of_le hpos (Finset.single_le_sum (fun x' _ => (hT x').1 y) (Finset.mem_univ x)))
        have hlog := Real.log_le_sub_one_of_pos (div_pos hme_pos hpos)
        rw [Real.log_div hme_pos.ne' hpos.ne'] at hlog
        have hmul := mul_le_mul_of_nonneg_left hlog hpos.le
        have hrhs : T x y * (meanEffect T y / T x y - 1) = meanEffect T y - T x y := by
          field_simp [hpos.ne']
        linarith
    have hlhs : ∑ y : X, T x y * (Real.log (meanEffect T y) - Real.log (T x y)) =
        (∑ y : X, T x y * Real.log (meanEffect T y)) - ∑ y : X, T x y * Real.log (T x y) := by
      rw [← Finset.sum_sub_distrib]; exact Finset.sum_congr rfl fun _ _ => by ring
    have hrhs : ∑ y : X, (meanEffect T y - T x y) = 0 := by
      rw [Finset.sum_sub_distrib, hme.2, (hT x).2, sub_self]
    linarith
  have havg : (1 / (Fintype.card X : ℝ)) * ∑ x : X, ∑ y : X, T x y * Real.log (meanEffect T y) ≤
      (1 / (Fintype.card X : ℝ)) * ∑ x : X, ∑ y : X, T x y * Real.log (T x y) :=
    mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun x _ => hrow x) (by positivity)
  have hlhs_eq : (1 / (Fintype.card X : ℝ)) * ∑ x : X, ∑ y : X, T x y * Real.log (meanEffect T y) =
      -shannonEnt (meanEffect T) := by
    unfold shannonEnt meanEffect
    rw [Finset.sum_comm, Finset.mul_sum, neg_neg]
    exact Finset.sum_congr rfl fun _ _ => by rw [← Finset.sum_mul]; ring
  have hrhs_eq : (1 / (Fintype.card X : ℝ)) * ∑ x : X, ∑ y : X, T x y * Real.log (T x y) =
      -meanRowEnt T := by
    unfold meanRowEnt shannonEnt; simp only [Finset.sum_neg_distrib]; ring
  linarith

theorem causalPrimitives_eq_mi_div_log {X : Type*} [Fintype X] (T : X → X → ℝ) :
    causalPrimitives T =
      (shannonEnt (meanEffect T) - meanRowEnt T) / Real.log (Fintype.card X : ℝ) := by
  unfold causalPrimitives determinism degeneracy; ring

theorem determinism_mem_Icc {X : Type*} [Fintype X] {T : X → X → ℝ}
    (hT : IsStochasticChannel T) (hn : 2 ≤ Fintype.card X) :
    0 ≤ determinism T ∧ determinism T ≤ 1 := by
  have hn1 : 1 ≤ Fintype.card X := by omega
  have hn_pos : (0 : ℝ) < (Fintype.card X : ℝ) := by exact_mod_cast hn1
  have hlog_pos : 0 < Real.log (Fintype.card X : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card X by omega))
  have hmre0 : 0 ≤ meanRowEnt T :=
    mul_nonneg (by positivity) (Finset.sum_nonneg fun x _ => shannonEnt_nonneg (hT x))
  have hmre_le : meanRowEnt T ≤ Real.log (Fintype.card X : ℝ) := by
    unfold meanRowEnt
    have hsum : ∑ x : X, shannonEnt (T x) ≤ (Fintype.card X : ℝ) * Real.log (Fintype.card X : ℝ) :=
      calc ∑ x : X, shannonEnt (T x)
          ≤ ∑ _x : X, Real.log (Fintype.card X : ℝ) :=
            Finset.sum_le_sum fun x _ => shannonEnt_le_log_card (hT x) hn1
        _ = (Fintype.card X : ℝ) * Real.log (Fintype.card X : ℝ) := by
            rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
    have hmul := mul_le_mul_of_nonneg_left hsum (by positivity : (0 : ℝ) ≤ 1 / (Fintype.card X : ℝ))
    have heq : (1 / (Fintype.card X : ℝ)) * ((Fintype.card X : ℝ) * Real.log (Fintype.card X : ℝ)) =
        Real.log (Fintype.card X : ℝ) := by field_simp [hn_pos.ne']
    linarith
  unfold determinism
  exact ⟨by linarith [(div_le_one hlog_pos).mpr hmre_le],
    by linarith [div_nonneg hmre0 hlog_pos.le]⟩

theorem degeneracy_mem_Icc {X : Type*} [Fintype X] {T : X → X → ℝ}
    (hT : IsStochasticChannel T) (hn : 2 ≤ Fintype.card X) :
    0 ≤ degeneracy T ∧ degeneracy T ≤ 1 := by
  have hn1 : 1 ≤ Fintype.card X := by omega
  have hlog_pos : 0 < Real.log (Fintype.card X : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card X by omega))
  have hme := meanEffect_isProbDist hT hn1
  unfold degeneracy
  exact ⟨by linarith [(div_le_one hlog_pos).mpr (shannonEnt_le_log_card hme hn1)],
    by linarith [div_nonneg (shannonEnt_nonneg hme) hlog_pos.le]⟩

theorem causalPrimitives_mem_Icc {X : Type*} [Fintype X] {T : X → X → ℝ}
    (hT : IsStochasticChannel T) (hn : 2 ≤ Fintype.card X) :
    0 ≤ causalPrimitives T ∧ causalPrimitives T ≤ 1 := by
  have hlog_pos : 0 < Real.log (Fintype.card X : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card X by omega))
  have hmi := meanRowEnt_le_shannonEnt_meanEffect hT (by omega)
  have hdet := determinism_mem_Icc hT hn
  have hdeg := degeneracy_mem_Icc hT hn
  exact ⟨by rw [causalPrimitives_eq_mi_div_log]; exact div_nonneg (by linarith) hlog_pos.le,
    by unfold causalPrimitives; linarith⟩

/-- Permutations achieve maximal causal primitives (`Det = 1`, `Deg = 0`, `CP = 1`). -/
theorem causalPrimitives_eq_one_of_perm {X : Type*} [Fintype X] [DecidableEq X]
    (e : X ≃ X) (hn : 2 ≤ Fintype.card X) :
    let T : X → X → ℝ := fun x y => if y = e x then 1 else 0
    determinism T = 1 ∧ degeneracy T = 0 ∧ causalPrimitives T = 1 := by
  intro T
  have hn1 : 1 ≤ Fintype.card X := by omega
  have hlog_pos : 0 < Real.log (Fintype.card X : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card X by omega))
  have hmre0 : meanRowEnt T = 0 := by
    unfold meanRowEnt
    rw [Finset.sum_eq_zero fun x _ => shannonEnt_dirac (e x), mul_zero]
  have hme_unif : meanEffect T = fun _ : X => (1 : ℝ) / (Fintype.card X : ℝ) := funext fun y => by
    unfold meanEffect T
    have hsum1 : (∑ x : X, if y = e x then (1 : ℝ) else 0) = 1 := by
      have hrew : (∑ x : X, if y = e x then (1 : ℝ) else 0) =
          ∑ x : X, if x = e.symm y then (1 : ℝ) else 0 := Finset.sum_congr rfl fun x _ => by
        simp only [show y = e x ↔ x = e.symm y from
          ⟨fun h => by rw [h, e.symm_apply_apply], fun h => by rw [h, e.apply_symm_apply]⟩]
      rw [hrew]; simp
    rw [hsum1, mul_one]
  have hdet : determinism T = 1 := by unfold determinism; rw [hmre0, zero_div, sub_zero]
  have hdeg : degeneracy T = 0 := by
    unfold degeneracy; rw [hme_unif, shannonEnt_uniform hn1, div_self hlog_pos.ne', sub_self]
  exact ⟨hdet, hdeg, by unfold causalPrimitives; linarith⟩

/-- Constant-row (rank-1) channels have exact zero causal primitives (`CP = 0`). -/
theorem causalPrimitives_eq_zero_of_const_rows {X : Type*} [Fintype X]
    (p : X → ℝ) (hn : 1 ≤ Fintype.card X) :
    causalPrimitives (fun _ : X => p) = 0 := by
  have hn_pos : (0 : ℝ) < (Fintype.card X : ℝ) := by exact_mod_cast hn
  have hme : meanEffect (fun _ : X => p) = p := funext fun _ => by
    unfold meanEffect; rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]; field_simp [hn_pos.ne']
  have hmre : meanRowEnt (fun _ : X => p) = shannonEnt p := by
    unfold meanRowEnt; rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]; field_simp [hn_pos.ne']
  rw [causalPrimitives_eq_mi_div_log, hme, hmre, sub_self, zero_div]

/-- Incremental causal emergence gain `ΔCP_r = CP(S_{r+1}) - CP(S_r)` along a scale path. -/
def deltaCP {k : ℕ} (cp : Fin (k + 1) → ℝ) (r : Fin k) : ℝ :=
  cp r.succ - cp r.castSucc

/-- Hoel CE 2.0 Emergent Complexity `EC(w) = H(w)` of a normalized multiscale apportionment. -/
def emergentComplexity (k : ℕ) (w : Fin (k + 1) → ℝ) : ℝ :=
  shannonEnt w

/-- **Exact Multiscale Telescoping Conservation Law:**
`cp 0 + ∑_{r < k} deltaCP cp r = cp (Fin.last k)`. -/
theorem multiscale_cp_telescoping_conservation {k : ℕ} (cp : Fin (k + 1) → ℝ) :
    cp 0 + ∑ r : Fin k, deltaCP cp r = cp (Fin.last k) := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [Fin.sum_univ_castSucc]
    have hprev := ih (fun i : Fin (k + 1) => cp i.castSucc)
    change cp (0 : Fin (k + 1)).castSucc +
        ((∑ r : Fin k, deltaCP (fun i : Fin (k + 1) => cp i.castSucc) r) +
          (cp (Fin.last (k + 1)) - cp (Fin.last k).castSucc)) = cp (Fin.last (k + 1))
    linarith

/-- Sharp Emergent Complexity bounds `0 ≤ EC(w) ≤ log(k + 1)`. -/
theorem emergentComplexity_bounds {k : ℕ} {w : Fin (k + 1) → ℝ} (hw : IsProbDist w) :
    0 ≤ emergentComplexity k w ∧ emergentComplexity k w ≤ Real.log ((k + 1 : ℕ) : ℝ) := by
  unfold emergentComplexity
  have hle := shannonEnt_le_log_card hw (by simp)
  rw [Fintype.card_fin] at hle
  exact ⟨shannonEnt_nonneg hw, hle⟩

theorem emergentComplexity_single_scale_zero {k : ℕ} (i₀ : Fin (k + 1)) :
    emergentComplexity k (fun i => if i = i₀ then (1 : ℝ) else 0) = 0 :=
  shannonEnt_dirac i₀

theorem emergentComplexity_uniform_eq_log (k : ℕ) :
    emergentComplexity k (fun _ => (1 : ℝ) / ((k + 1 : ℕ) : ℝ)) = Real.log ((k + 1 : ℕ) : ℝ) := by
  unfold emergentComplexity
  simpa only [Fintype.card_fin] using shannonEnt_uniform (X := Fin (k + 1)) (by simp)

private lemma shannonEnt_two_half {X : Type*} [Fintype X] [DecidableEq X] (a b : X) (hab : a ≠ b)
    (p : X → ℝ) (ha : p a = (1 : ℝ) / 2) (hb : p b = (1 : ℝ) / 2)
    (h0 : ∀ x, x ≠ a → x ≠ b → p x = 0) :
    shannonEnt p = Real.log 2 := by
  unfold shannonEnt
  have hsum : ∑ x : X, p x * Real.log (p x) =
      p a * Real.log (p a) + p b * Real.log (p b) := by
    rw [← Finset.sum_subset (Finset.subset_univ {a, b})]
    · rw [Finset.sum_pair hab]
    · intro x _ hx
      simp only [Finset.mem_insert, Finset.mem_singleton, not_or] at hx
      rw [h0 x hx.1 hx.2, zero_mul]
  rw [hsum, ha, hb, one_div, Real.log_inv]; ring

private lemma determinism_eq_one_of_dirac {X : Type*} [Fintype X] [DecidableEq X]
    (T : X → X → ℝ) (f : X → X) (hrow : ∀ x, T x = fun y => if y = f x then 1 else 0) :
    determinism T = 1 := by
  have hmre : meanRowEnt T = 0 := by
    unfold meanRowEnt
    rw [Finset.sum_eq_zero fun x _ => by rw [hrow x]; exact shannonEnt_dirac (f x), mul_zero]
  unfold determinism; rw [hmre, zero_div, sub_zero]

private lemma isStochasticChannel_bool_id :
    IsStochasticChannel (fun (a b : Bool) => if b = a then (1 : ℝ) else 0) := fun a =>
  ⟨fun b => by cases a <;> cases b <;> norm_num, by cases a <;> simp⟩

/-- **Dual Lumpable Emergence Mechanism A — Degeneracy Collapse (`Deg ↓`, `Det = 1`):**
4-state deterministic chain coarse-grained lumpably to `Bool` yields `ΔCP = +1/2`. -/
theorem lumpable_emergence_via_degeneracy_collapse :
    let T_micro : Fin 4 → Fin 4 → ℝ := fun x y =>
      if x.val < 2 then (if y = 0 then 1 else 0) else (if y = 2 then 1 else 0)
    let π : Fin 4 → Bool := fun x => decide (2 ≤ x.val)
    let T_macro : Bool → Bool → ℝ := fun a b => if b = a then 1 else 0
    IsStochasticChannel T_micro ∧
    IsStochasticChannel T_macro ∧
    IsProbLumpable π (channelComp T_micro (detGarbling π)) ∧
    (∀ x b, channelComp T_micro (detGarbling π) x b = T_macro (π x) b) ∧
    determinism T_micro = 1 ∧
    degeneracy T_micro = (1 : ℝ) / 2 ∧
    causalPrimitives T_micro = (1 : ℝ) / 2 ∧
    determinism T_macro = 1 ∧
    degeneracy T_macro = 0 ∧
    causalPrimitives T_macro = 1 ∧
    causalPrimitives T_macro - causalPrimitives T_micro = (1 : ℝ) / 2 := by
  intro T_micro π T_macro
  have hlog2_pos : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hlog4 : Real.log (4 : ℝ) = 2 * Real.log 2 := by
    rw [show (4 : ℝ) = 2 ^ (2 : ℕ) by norm_num, Real.log_pow]; norm_num
  have hTm : IsStochasticChannel T_micro := fun x =>
    ⟨fun y => by dsimp only [T_micro]; split_ifs <;> norm_num, by fin_cases x <;> simp [T_micro]⟩
  have hfac : ∀ x b, channelComp T_micro (detGarbling π) x b = T_macro (π x) b := fun x b => by
    unfold channelComp detGarbling
    fin_cases x <;> cases b <;> simp [T_micro, T_macro, π, Fin.sum_univ_four]
  have hlump : IsProbLumpable π (channelComp T_micro (detGarbling π)) :=
    (lumpable_iff_continuation_factors π _).mpr ⟨T_macro, hfac⟩
  have hdet_m : determinism T_micro = 1 :=
    determinism_eq_one_of_dirac T_micro (fun x => if x.val < 2 then 0 else 2) fun x => by
      funext y; dsimp only [T_micro]; split_ifs <;> rfl
  have hdeg_m : degeneracy T_micro = (1 : ℝ) / 2 := by
    have hme_ent : shannonEnt (meanEffect T_micro) = Real.log 2 :=
      shannonEnt_two_half (0 : Fin 4) (2 : Fin 4) (by decide) (meanEffect T_micro)
        (by unfold meanEffect; rw [Fin.sum_univ_four]; simp [T_micro]; norm_num)
        (by unfold meanEffect; rw [Fin.sum_univ_four]; simp [T_micro]; norm_num)
        (fun x hx0 hx2 => by fin_cases x <;> simp_all [meanEffect, T_micro])
    unfold degeneracy
    rw [hme_ent, Fintype.card_fin, show ((4 : ℕ) : ℝ) = 4 by norm_num, hlog4]
    field_simp [hlog2_pos.ne']; ring
  have hcp_m : causalPrimitives T_micro = (1 : ℝ) / 2 := by unfold causalPrimitives; linarith
  have hM := causalPrimitives_eq_one_of_perm (Equiv.refl Bool) (by simp)
  have hcp_M : causalPrimitives T_macro = 1 := hM.2.2
  exact ⟨hTm, isStochasticChannel_bool_id, hlump, hfac, hdet_m, hdeg_m, hcp_m,
    hM.1, hM.2.1, hcp_M, by linarith⟩

/-- **Dual Lumpable Emergence Mechanism B — Intra-Block Noise Absorption (`Det ↑`, `Deg = 0`):**
4-state noisy block-uniform chain coarse-grained lumpably to `Bool` yields `ΔCP = +1/2`. -/
theorem lumpable_emergence_via_noise_absorption :
    let T_micro : Fin 4 → Fin 4 → ℝ := fun x y =>
      if x.val < 2 then (if y.val < 2 then (1 : ℝ) / 2 else 0)
      else (if 2 ≤ y.val then (1 : ℝ) / 2 else 0)
    let π : Fin 4 → Bool := fun x => decide (2 ≤ x.val)
    let T_macro : Bool → Bool → ℝ := fun a b => if b = a then 1 else 0
    IsStochasticChannel T_micro ∧
    IsStochasticChannel T_macro ∧
    IsProbLumpable π (channelComp T_micro (detGarbling π)) ∧
    (∀ x b, channelComp T_micro (detGarbling π) x b = T_macro (π x) b) ∧
    determinism T_micro = (1 : ℝ) / 2 ∧
    degeneracy T_micro = 0 ∧
    causalPrimitives T_micro = (1 : ℝ) / 2 ∧
    determinism T_macro = 1 ∧
    degeneracy T_macro = 0 ∧
    causalPrimitives T_macro = 1 ∧
    causalPrimitives T_macro - causalPrimitives T_micro = (1 : ℝ) / 2 := by
  intro T_micro π T_macro
  have hlog2_pos : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hlog4 : Real.log (4 : ℝ) = 2 * Real.log 2 := by
    rw [show (4 : ℝ) = 2 ^ (2 : ℕ) by norm_num, Real.log_pow]; norm_num
  have hTm : IsStochasticChannel T_micro := fun x =>
    ⟨fun y => by fin_cases x <;> fin_cases y <;> norm_num [T_micro],
     by fin_cases x <;> (simp [T_micro, Fin.sum_univ_four]; norm_num)⟩
  have hfac : ∀ x b, channelComp T_micro (detGarbling π) x b = T_macro (π x) b := fun x b => by
    unfold channelComp detGarbling
    fin_cases x <;> cases b <;> (simp [T_micro, T_macro, π, Fin.sum_univ_four]; try norm_num)
  have hlump : IsProbLumpable π (channelComp T_micro (detGarbling π)) :=
    (lumpable_iff_continuation_factors π _).mpr ⟨T_macro, hfac⟩
  have hdet_m : determinism T_micro = (1 : ℝ) / 2 := by
    have hrow : ∀ x : Fin 4, shannonEnt (T_micro x) = Real.log 2 := fun x => by
      fin_cases x <;> (
        unfold shannonEnt; rw [Fin.sum_univ_four]; simp only [T_micro]
        norm_num; rw [one_div, Real.log_inv]; ring)
    have hmre : meanRowEnt T_micro = Real.log 2 := by
      unfold meanRowEnt
      rw [Finset.sum_congr rfl (fun x _ => hrow x), Finset.sum_const, Finset.card_univ,
        Fintype.card_fin, nsmul_eq_mul]; norm_num; ring
    unfold determinism
    rw [hmre, Fintype.card_fin, show ((4 : ℕ) : ℝ) = 4 by norm_num, hlog4]
    field_simp [hlog2_pos.ne']; ring
  have hdeg_m : degeneracy T_micro = 0 := by
    have hme : meanEffect T_micro = fun _ : Fin 4 => (1 : ℝ) / (Fintype.card (Fin 4) : ℝ) :=
      funext fun y => by unfold meanEffect; fin_cases y <;> (simp [T_micro, Fin.sum_univ_four]; norm_num)
    unfold degeneracy
    rw [hme, shannonEnt_uniform (by simp), Fintype.card_fin,
      show ((4 : ℕ) : ℝ) = 4 by norm_num, hlog4, div_self (by positivity), sub_self]
  have hcp_m : causalPrimitives T_micro = (1 : ℝ) / 2 := by unfold causalPrimitives; linarith
  have hM := causalPrimitives_eq_one_of_perm (Equiv.refl Bool) (by simp)
  have hcp_M : causalPrimitives T_macro = 1 := hM.2.2
  exact ⟨hTm, isStochasticChannel_bool_id, hlump, hfac, hdet_m, hdeg_m, hcp_m,
    hM.1, hM.2.1, hcp_M, by linarith⟩

/-- **Explicit 3-Scale Lumpable Positive Emergent Complexity Witness (`Fin 8 → Fin 4 → Bool`):**
Apportionment `w = (1/3, 1/6, 1/2)` obeys exact telescoping conservation and `0 < EC(w) ≤ log 3`. -/
theorem three_scale_positive_emergent_complexity_witness :
    let T_8 : Fin 8 → Fin 8 → ℝ := fun x y =>
      if x.val < 4 then (if y = 0 then 1 else 0) else (if y = 4 then 1 else 0)
    let π₁ : Fin 8 → Fin 4 := fun x => ⟨x.val / 2, by omega⟩
    let T_4 : Fin 4 → Fin 4 → ℝ := fun x y =>
      if x.val < 2 then (if y = 0 then 1 else 0) else (if y = 2 then 1 else 0)
    let π₂ : Fin 4 → Bool := fun x => decide (2 ≤ x.val)
    let T_2 : Bool → Bool → ℝ := fun a b => if b = a then 1 else 0
    let cp : Fin 3 → ℝ := ![causalPrimitives T_8, causalPrimitives T_4, causalPrimitives T_2]
    let w : Fin 3 → ℝ := ![cp 0, deltaCP cp 0, deltaCP cp 1]
    IsStochasticChannel T_8 ∧
    IsStochasticChannel T_4 ∧
    IsStochasticChannel T_2 ∧
    IsProbLumpable π₁ (channelComp T_8 (detGarbling π₁)) ∧
    (∀ x y, channelComp T_8 (detGarbling π₁) x y = T_4 (π₁ x) y) ∧
    IsProbLumpable π₂ (channelComp T_4 (detGarbling π₂)) ∧
    (∀ x b, channelComp T_4 (detGarbling π₂) x b = T_2 (π₂ x) b) ∧
    causalPrimitives T_8 = (1 : ℝ) / 3 ∧
    causalPrimitives T_4 = (1 : ℝ) / 2 ∧
    causalPrimitives T_2 = 1 ∧
    IsProbDist w ∧
    (∀ i : Fin 3, 0 < w i) ∧
    cp 0 + ∑ r : Fin 2, deltaCP cp r = 1 ∧
    0 < emergentComplexity 2 w ∧
    emergentComplexity 2 w ≤ Real.log 3 := by
  intro T_8 π₁ T_4 π₂ T_2 cp w
  have hlog2_pos : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hlog8 : Real.log (8 : ℝ) = 3 * Real.log 2 := by
    rw [show (8 : ℝ) = 2 ^ (3 : ℕ) by norm_num, Real.log_pow]; norm_num
  have h42 := lumpable_emergence_via_degeneracy_collapse
  have hT8 : IsStochasticChannel T_8 := fun x =>
    ⟨fun y => by dsimp only [T_8]; split_ifs <;> norm_num, by fin_cases x <;> simp [T_8]⟩
  have hfac1 : ∀ x y, channelComp T_8 (detGarbling π₁) x y = T_4 (π₁ x) y := fun x y => by
    unfold channelComp detGarbling
    fin_cases x <;> fin_cases y <;> simp [T_8, T_4, π₁, Fin.sum_univ_eight]
  have hlump1 : IsProbLumpable π₁ (channelComp T_8 (detGarbling π₁)) :=
    (lumpable_iff_continuation_factors π₁ _).mpr ⟨T_4, hfac1⟩
  have hdet8 : determinism T_8 = 1 :=
    determinism_eq_one_of_dirac T_8 (fun x => if x.val < 4 then 0 else 4) fun x => by
      funext y; dsimp only [T_8]; split_ifs <;> rfl
  have hdeg8 : degeneracy T_8 = (2 : ℝ) / 3 := by
    have hme_ent : shannonEnt (meanEffect T_8) = Real.log 2 :=
      shannonEnt_two_half (0 : Fin 8) (4 : Fin 8) (by decide) (meanEffect T_8)
        (by unfold meanEffect; rw [Fin.sum_univ_eight]; simp [T_8]; norm_num)
        (by unfold meanEffect; rw [Fin.sum_univ_eight]; simp [T_8]; norm_num)
        (fun x hx0 hx4 => by fin_cases x <;> simp_all [meanEffect, T_8])
    unfold degeneracy
    rw [hme_ent, Fintype.card_fin, show ((8 : ℕ) : ℝ) = 8 by norm_num, hlog8]
    field_simp [hlog2_pos.ne']; ring
  have hcp8 : causalPrimitives T_8 = (1 : ℝ) / 3 := by unfold causalPrimitives; linarith
  have hcp4 : causalPrimitives T_4 = (1 : ℝ) / 2 := h42.2.2.2.2.2.2.1
  have hcp2 : causalPrimitives T_2 = 1 := h42.2.2.2.2.2.2.2.2.2.1
  have hw0 : w 0 = 1 / 3 := by simp [w, cp, hcp8]
  have hw1 : w 1 = 1 / 6 := by simp [w, deltaCP, cp, hcp8, hcp4]; norm_num
  have hw2 : w 2 = 1 / 2 := by simp [w, deltaCP, cp, hcp4, hcp2]; norm_num
  have hpos : ∀ i : Fin 3, 0 < w i := fun i => by
    fin_cases i
    · change 0 < w 0; rw [hw0]; norm_num
    · change 0 < w 1; rw [hw1]; norm_num
    · change 0 < w 2; rw [hw2]; norm_num
  have hprob : IsProbDist w :=
    ⟨fun i => (hpos i).le, by rw [Fin.sum_univ_three, hw0, hw1, hw2]; norm_num⟩
  have htel : cp 0 + ∑ r : Fin 2, deltaCP cp r = 1 := by
    rw [multiscale_cp_telescoping_conservation cp]; simpa [cp] using hcp2
  have hEC_pos : 0 < emergentComplexity 2 w := by
    unfold emergentComplexity shannonEnt
    rw [Fin.sum_univ_three, hw0, hw1, hw2]
    nlinarith [Real.log_neg (by norm_num : (0 : ℝ) < 1 / 3) (by norm_num),
      Real.log_neg (by norm_num : (0 : ℝ) < 1 / 6) (by norm_num),
      Real.log_neg (by norm_num : (0 : ℝ) < 1 / 2) (by norm_num)]
  exact ⟨hT8, h42.1, h42.2.1, hlump1, hfac1, h42.2.2.1, h42.2.2.2.1,
    hcp8, hcp4, hcp2, hprob, hpos, htel, hEC_pos, by simpa using (emergentComplexity_bounds hprob).2⟩

/-- Elementary Hölder-`1/2` continuity of `-t log t` on `[0, 1]`:
`|(-u log u) - (-v log v)| ≤ 4 √|u - v|`. -/
theorem abs_negMulLog_sub_le_four_sqrt {u v : ℝ} (hu0 : 0 ≤ u) (hu1 : u ≤ 1)
    (hv0 : 0 ≤ v) (hv1 : v ≤ 1) :
    |-(u * Real.log u) - -(v * Real.log v)| ≤ 4 * Real.sqrt |u - v| := by
  let g₁ : ℝ → ℝ := fun t => 4 * Real.sqrt t + t * Real.log t
  let g₂ : ℝ → ℝ := fun t => 4 * Real.sqrt t - t * Real.log t
  have hderiv₁ : ∀ t ∈ Set.Ioo (0 : ℝ) 1,
      HasDerivAt g₁ (4 * (1 / (2 * Real.sqrt t)) + (Real.log t + 1)) t := fun t ht =>
    ((Real.hasDerivAt_sqrt ht.1.ne').const_mul 4).add (Real.hasDerivAt_mul_log ht.1.ne')
  have hderiv₂ : ∀ t ∈ Set.Ioo (0 : ℝ) 1,
      HasDerivAt g₂ (4 * (1 / (2 * Real.sqrt t)) - (Real.log t + 1)) t := fun t ht =>
    ((Real.hasDerivAt_sqrt ht.1.ne').const_mul 4).sub (Real.hasDerivAt_mul_log ht.1.ne')
  have hg₁_mono : MonotoneOn g₁ (Set.Icc 0 1) := by
    refine monotoneOn_of_deriv_nonneg (convex_Icc 0 1)
      ((continuous_const.mul Real.continuous_sqrt).add Real.continuous_mul_log).continuousOn
      (fun t ht => by rw [interior_Icc] at ht; exact (hderiv₁ t ht).differentiableAt.differentiableWithinAt) ?_
    intro t ht; rw [interior_Icc] at ht; rw [(hderiv₁ t ht).deriv]
    have hs_pos : 0 < Real.sqrt t := Real.sqrt_pos.mpr ht.1
    have hlog_eq : Real.log t = -2 * Real.log (1 / Real.sqrt t) := by
      conv_lhs => rw [← Real.sq_sqrt ht.1.le]
      rw [Real.log_pow, one_div, Real.log_inv]; ring
    have hlog_ub := Real.log_le_sub_one_of_pos (one_div_pos.mpr hs_pos)
    have h4 : 4 * (1 / (2 * Real.sqrt t)) = 2 * (1 / Real.sqrt t) := by field_simp [hs_pos.ne']; ring
    rw [h4, hlog_eq]; linarith
  have hg₂_mono : MonotoneOn g₂ (Set.Icc 0 1) := by
    refine monotoneOn_of_deriv_nonneg (convex_Icc 0 1)
      ((continuous_const.mul Real.continuous_sqrt).sub Real.continuous_mul_log).continuousOn
      (fun t ht => by rw [interior_Icc] at ht; exact (hderiv₂ t ht).differentiableAt.differentiableWithinAt) ?_
    intro t ht; rw [interior_Icc] at ht; rw [(hderiv₂ t ht).deriv]
    have hs_pos : 0 < Real.sqrt t := Real.sqrt_pos.mpr ht.1
    have hinv : 1 ≤ 1 / Real.sqrt t := (one_le_div hs_pos).mpr (Real.sqrt_le_one.mpr ht.2.le)
    have hlog_le : Real.log t ≤ 0 := Real.log_nonpos ht.1.le ht.2.le
    have h4 : 4 * (1 / (2 * Real.sqrt t)) = 2 * (1 / Real.sqrt t) := by field_simp [hs_pos.ne']; ring
    rw [h4]; linarith
  have hord : ∀ {a b : ℝ}, 0 ≤ a → a ≤ b → b ≤ 1 →
      |-(a * Real.log a) - -(b * Real.log b)| ≤ 4 * Real.sqrt (b - a) := by
    intro a b ha hab hb
    have h1 := hg₁_mono ⟨ha, le_trans hab hb⟩ ⟨le_trans ha hab, hb⟩ hab
    have h2 := hg₂_mono ⟨ha, le_trans hab hb⟩ ⟨le_trans ha hab, hb⟩ hab
    dsimp only [g₁, g₂] at h1 h2
    have hsqrt_sub : Real.sqrt b - Real.sqrt a ≤ Real.sqrt (b - a) := by
      refine (Real.le_sqrt (sub_nonneg.mpr (Real.sqrt_le_sqrt hab)) (by linarith)).mpr ?_
      have hmul : a ≤ Real.sqrt a * Real.sqrt b := by
        simpa [Real.mul_self_sqrt ha] using
          mul_le_mul_of_nonneg_left (Real.sqrt_le_sqrt hab) (Real.sqrt_nonneg a)
      nlinarith [Real.sq_sqrt ha, Real.sq_sqrt (le_trans ha hab)]
    rw [abs_le]; constructor <;> linarith
  rcases le_total u v with huv | hvu
  · simpa [abs_sub_comm u v, abs_of_nonneg (sub_nonneg.mpr huv)] using hord hu0 huv hv1
  · rw [abs_sub_comm (-(u * Real.log u)), abs_of_nonneg (sub_nonneg.mpr hvu)]
    exact hord hv0 hvu hu1

/-- Quantitative TV continuity of Shannon entropy: `|H(p) - H(q)| ≤ 4 √(2 |X|) √(TV(p, q))`. -/
theorem shannonEnt_continuity_tv {X : Type*} [Fintype X] {p q : X → ℝ}
    (hp : IsProbDist p) (hq : IsProbDist q) :
    |shannonEnt p - shannonEnt q| ≤
      4 * Real.sqrt (2 * (Fintype.card X : ℝ)) * Real.sqrt (tvDist p q) := by
  have hp1 : ∀ x : X, p x ≤ 1 := fun x =>
    le_trans (Finset.single_le_sum (fun y _ => hp.1 y) (Finset.mem_univ x)) hp.2.le
  have hq1 : ∀ x : X, q x ≤ 1 := fun x =>
    le_trans (Finset.single_le_sum (fun y _ => hq.1 y) (Finset.mem_univ x)) hq.2.le
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset X)
    (fun _ => (1 : ℝ)) (fun x => Real.sqrt |p x - q x|)
  have hsq_eq : ∑ x : X, (Real.sqrt |p x - q x|) ^ 2 = 2 * tvDist p q := by
    unfold tvDist; rw [Finset.sum_congr rfl fun _ _ => Real.sq_sqrt (abs_nonneg _)]; ring
  have hcs' : (∑ x : X, Real.sqrt |p x - q x|) ^ 2 ≤ (Fintype.card X : ℝ) * (2 * tvDist p q) := by
    simpa only [one_mul, one_pow, Finset.sum_const, Finset.card_univ, nsmul_eq_mul, mul_one,
      hsq_eq] using hcs
  have hsum_sqrt_le : ∑ x : X, Real.sqrt |p x - q x| ≤
      Real.sqrt (2 * (Fintype.card X : ℝ)) * Real.sqrt (tvDist p q) := by
    rw [← Real.sqrt_mul (by positivity), show 2 * (Fintype.card X : ℝ) * tvDist p q =
      (Fintype.card X : ℝ) * (2 * tvDist p q) by ring]
    exact (Real.le_sqrt (Finset.sum_nonneg fun _ _ => Real.sqrt_nonneg _)
      (mul_nonneg (Nat.cast_nonneg _) (mul_nonneg (by norm_num) (tvDist_nonneg p q)))).mpr hcs'
  unfold shannonEnt
  rw [show -∑ x : X, p x * Real.log (p x) - -∑ x : X, q x * Real.log (q x) =
      ∑ x : X, (-(p x * Real.log (p x)) - -(q x * Real.log (q x))) by
    rw [Finset.sum_sub_distrib, Finset.sum_neg_distrib, Finset.sum_neg_distrib]]
  calc |∑ x : X, (-(p x * Real.log (p x)) - -(q x * Real.log (q x)))|
      ≤ ∑ x : X, |-(p x * Real.log (p x)) - -(q x * Real.log (q x))| :=
        Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ x : X, 4 * Real.sqrt |p x - q x| :=
        Finset.sum_le_sum fun x _ => abs_negMulLog_sub_le_four_sqrt (hp.1 x) (hp1 x) (hq.1 x) (hq1 x)
    _ = 4 * ∑ x : X, Real.sqrt |p x - q x| := (Finset.mul_sum _ _ _).symm
    _ ≤ 4 * (Real.sqrt (2 * (Fintype.card X : ℝ)) * Real.sqrt (tvDist p q)) :=
        mul_le_mul_of_nonneg_left hsum_sqrt_le (by norm_num)
    _ = 4 * Real.sqrt (2 * (Fintype.card X : ℝ)) * Real.sqrt (tvDist p q) := by ring

theorem tvDist_row_meanEffect_le_dobrushin {X : Type*} [Fintype X] [Nonempty X]
    (T : X → X → ℝ) (x : X) :
    tvDist (T x) (meanEffect T) ≤ dobrushinCoeff T := by
  have hn_pos : (0 : ℝ) < (Fintype.card X : ℝ) := by exact_mod_cast Fintype.card_pos (α := X)
  have hpt : ∀ y : X,
      |T x y - meanEffect T y| ≤ (1 / (Fintype.card X : ℝ)) * ∑ x' : X, |T x y - T x' y| := fun y => by
    have hdiff : T x y - meanEffect T y = (1 / (Fintype.card X : ℝ)) * ∑ x' : X, (T x y - T x' y) := by
      unfold meanEffect; rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
      field_simp [hn_pos.ne']
    rw [hdiff, abs_mul, abs_of_pos (one_div_pos.mpr hn_pos)]
    exact mul_le_mul_of_nonneg_left (Finset.abs_sum_le_sum_abs _ _) (by positivity)
  unfold tvDist
  calc (1 / 2 : ℝ) * ∑ y : X, |T x y - meanEffect T y|
      ≤ (1 / 2 : ℝ) * ∑ y : X, (1 / (Fintype.card X : ℝ)) * ∑ x' : X, |T x y - T x' y| :=
        mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun y _ => hpt y) (by norm_num)
    _ = (1 / (Fintype.card X : ℝ)) * ∑ x' : X, tvDist (T x) (T x') := by
        rw [← Finset.mul_sum, Finset.sum_comm]
        unfold tvDist
        rw [Finset.mul_sum, Finset.mul_sum, Finset.mul_sum]
        exact Finset.sum_congr rfl fun _ _ => by ring
    _ ≤ (1 / (Fintype.card X : ℝ)) * ∑ _x' : X, dobrushinCoeff T :=
        mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun x' _ => tvDist_le_dobrushinCoeff T x x')
          (by positivity)
    _ = dobrushinCoeff T := by
        rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]; field_simp [hn_pos.ne']

/-- **Quantitative Dobrushin Ceiling on Causal Emergence 2.0:**
`CP(T) ≤ (4 √(2 |X|) / log |X|) · √(dobrushinCoeff T)`. -/
theorem causalPrimitives_le_dobrushin_ceiling {X : Type*} [Fintype X] [Nonempty X]
    {T : X → X → ℝ} (hT : IsStochasticChannel T) (hn : 2 ≤ Fintype.card X) :
    causalPrimitives T ≤
      (4 * Real.sqrt (2 * (Fintype.card X : ℝ)) / Real.log (Fintype.card X : ℝ)) *
        Real.sqrt (dobrushinCoeff T) := by
  have hn1 : 1 ≤ Fintype.card X := by omega
  have hn_pos : (0 : ℝ) < (Fintype.card X : ℝ) := by exact_mod_cast hn1
  have hlog_pos : 0 < Real.log (Fintype.card X : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card X by omega))
  have hme := meanEffect_isProbDist hT hn1
  set B := 4 * Real.sqrt (2 * (Fintype.card X : ℝ)) * Real.sqrt (dobrushinCoeff T)
  have hrow_diff : ∀ x : X, shannonEnt (meanEffect T) - shannonEnt (T x) ≤ B := fun x => by
    have hcont := shannonEnt_continuity_tv hme (hT x)
    have htv : tvDist (meanEffect T) (T x) ≤ dobrushinCoeff T := by
      rw [tvDist_symm]; exact tvDist_row_meanEffect_le_dobrushin T x
    have hmul := mul_le_mul_of_nonneg_left (Real.sqrt_le_sqrt htv)
      (by positivity : (0 : ℝ) ≤ 4 * Real.sqrt (2 * (Fintype.card X : ℝ)))
    linarith [le_abs_self (shannonEnt (meanEffect T) - shannonEnt (T x))]
  have hmi_le : shannonEnt (meanEffect T) - meanRowEnt T ≤ B := by
    have hrew : shannonEnt (meanEffect T) - meanRowEnt T =
        (1 / (Fintype.card X : ℝ)) * ∑ x : X, (shannonEnt (meanEffect T) - shannonEnt (T x)) := by
      unfold meanRowEnt; rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
      field_simp [hn_pos.ne']
    rw [hrew]
    calc (1 / (Fintype.card X : ℝ)) * ∑ x : X, (shannonEnt (meanEffect T) - shannonEnt (T x))
        ≤ (1 / (Fintype.card X : ℝ)) * ∑ _x : X, B :=
          mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun x _ => hrow_diff x) (by positivity)
      _ = B := by rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]; field_simp [hn_pos.ne']
  rw [causalPrimitives_eq_mi_div_log, div_mul_eq_mul_div]
  exact div_le_div_of_nonneg_right hmi_le hlog_pos.le

/-- **Birkhoff–Dobrushin–Hodge Ceiling on Softmax Causal Emergence 2.0:**
`CP(rowSoftmaxTemp β L) ≤ (4 √(2 |X|) / log |X|) · √(tanh(β Ω(L) / 4))`. -/
theorem causalPrimitives_softmax_hodge_ceiling {X : Type*} [Fintype X] [Nonempty X]
    {β : ℝ} (hβ : 0 ≤ β) (L : X → X → ℝ) (hn : 2 ≤ Fintype.card X) :
    causalPrimitives (rowSoftmaxTemp β L) ≤
      (4 * Real.sqrt (2 * (Fintype.card X : ℝ)) / Real.log (Fintype.card X : ℝ)) *
        Real.sqrt (Real.tanh (β * hodgeOscillation L / 4)) := by
  have hlog_pos : 0 < Real.log (Fintype.card X : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card X by omega))
  exact le_trans (causalPrimitives_le_dobrushin_ceiling (rowSoftmaxTemp_isStochasticChannel β L) hn)
    (mul_le_mul_of_nonneg_left
      (Real.sqrt_le_sqrt (dobrushin_rowSoftmaxTemp_le_tanh_hodge β hβ L).1) (by positivity))

/-- Zero 4-cycle Hodge oscillation annihilates softmax causal emergence (`CP = 0`). -/
theorem causalPrimitives_softmax_zero_of_hodge_zero {X : Type*} [Fintype X] [Nonempty X]
    {β : ℝ} (hβ : 0 ≤ β) (L : X → X → ℝ) (hn : 2 ≤ Fintype.card X)
    (hΩ : hodgeOscillation L = 0) :
    causalPrimitives (rowSoftmaxTemp β L) = 0 := by
  have h0 := (causalPrimitives_mem_Icc (rowSoftmaxTemp_isStochasticChannel β L) hn).1
  have hle := causalPrimitives_softmax_hodge_ceiling hβ L hn
  rw [hΩ, mul_zero, zero_div, Real.tanh_zero, Real.sqrt_zero, mul_zero] at hle
  linarith

/-- **Non-Lumpable Emergence Mirage Obstruction:**
A 4-state chain under a non-lumpable partition admits a cherry-picked section `T_fake` inflating
`CP` from `1/2` to `1`, yet every macro kernel suffers an irreducible `≥ 1/2` worst-case TV floor. -/
theorem non_lumpable_emergence_mirage :
    let T_micro : Fin 4 → Fin 4 → ℝ := fun x y =>
      if x = 0 ∨ x = 3 then (if y = 0 then 1 else 0) else (if y = 2 then 1 else 0)
    let π : Fin 4 → Bool := fun x => decide (2 ≤ x.val)
    let K_macro : Fin 4 → Bool → ℝ := channelComp T_micro (detGarbling π)
    let T_fake : Bool → Bool → ℝ := fun a b => if b = a then 1 else 0
    IsStochasticChannel T_micro ∧
    IsStochasticChannel T_fake ∧
    (∀ b : Bool, K_macro 0 b = T_fake (π 0) b) ∧
    (∀ b : Bool, K_macro 2 b = T_fake (π 2) b) ∧
    causalPrimitives T_micro = (1 : ℝ) / 2 ∧
    causalPrimitives T_fake = 1 ∧
    causalPrimitives T_fake - causalPrimitives T_micro = (1 : ℝ) / 2 ∧
    π 0 = π 1 ∧
    tvDist (K_macro 0) (K_macro 1) = 1 ∧
    tvDist (K_macro 1) (T_fake (π 1)) = 1 ∧
    ¬ IsProbLumpable π K_macro ∧
    ∀ Kbar : Bool → Bool → ℝ,
      (1 : ℝ) / 2 ≤ max (tvDist (K_macro 0) (Kbar (π 0))) (tvDist (K_macro 1) (Kbar (π 1))) := by
  intro T_micro π K_macro T_fake
  have hlog2_pos : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hlog4 : Real.log (4 : ℝ) = 2 * Real.log 2 := by
    rw [show (4 : ℝ) = 2 ^ (2 : ℕ) by norm_num, Real.log_pow]; norm_num
  have hTm : IsStochasticChannel T_micro := fun x =>
    ⟨fun y => by dsimp only [T_micro]; split_ifs <;> norm_num, by fin_cases x <;> simp [T_micro]⟩
  have hTf : IsStochasticChannel T_fake := fun a =>
    ⟨fun b => by cases a <;> cases b <;> norm_num [T_fake], by cases a <;> simp [T_fake]⟩
  have hdet_m : determinism T_micro = 1 := by
    have hmre : meanRowEnt T_micro = 0 := by
      unfold meanRowEnt
      rw [Finset.sum_eq_zero fun x _ => by
        fin_cases x
        · simpa [T_micro] using shannonEnt_dirac (0 : Fin 4)
        · simpa [T_micro] using shannonEnt_dirac (2 : Fin 4)
        · simpa [T_micro] using shannonEnt_dirac (2 : Fin 4)
        · simpa [T_micro] using shannonEnt_dirac (0 : Fin 4), mul_zero]
    unfold determinism; rw [hmre, zero_div, sub_zero]
  have hdeg_m : degeneracy T_micro = (1 : ℝ) / 2 := by
    have hme_ent : shannonEnt (meanEffect T_micro) = Real.log 2 :=
      shannonEnt_two_half (0 : Fin 4) (2 : Fin 4) (by decide) (meanEffect T_micro)
        (by unfold meanEffect; rw [Fin.sum_univ_four]; simp [T_micro]; norm_num)
        (by unfold meanEffect; rw [Fin.sum_univ_four]; simp [T_micro]; norm_num)
        (fun x hx0 hx2 => by fin_cases x <;> simp_all [meanEffect, T_micro])
    unfold degeneracy
    rw [hme_ent, Fintype.card_fin, show ((4 : ℕ) : ℝ) = 4 by norm_num, hlog4]
    field_simp [hlog2_pos.ne']; ring
  have hcp_m : causalPrimitives T_micro = (1 : ℝ) / 2 := by unfold causalPrimitives; linarith
  have hcp_fake : causalPrimitives T_fake = 1 :=
    (causalPrimitives_eq_one_of_perm (Equiv.refl Bool) (by simp)).2.2
  have hfib : π 0 = π 1 := by decide
  have hK0 : ∀ b : Bool, K_macro 0 b = if b = false then 1 else 0 := fun b => by
    unfold K_macro channelComp detGarbling; cases b <;> simp [T_micro, π, Fin.sum_univ_four]
  have hK1 : ∀ b : Bool, K_macro 1 b = if b = true then 1 else 0 := fun b => by
    unfold K_macro channelComp detGarbling; cases b <;> simp [T_micro, π, Fin.sum_univ_four]
  have hK2 : ∀ b : Bool, K_macro 2 b = if b = true then 1 else 0 := fun b => by
    unfold K_macro channelComp detGarbling; cases b <;> simp [T_micro, π, Fin.sum_univ_four]
  have hsec0 : ∀ b : Bool, K_macro 0 b = T_fake (π 0) b := fun b => by
    rw [hK0 b]; cases b <;> simp [T_fake, π]
  have hsec2 : ∀ b : Bool, K_macro 2 b = T_fake (π 2) b := fun b => by
    rw [hK2 b]; cases b <;> simp [T_fake, π]
  have htv1 : tvDist (K_macro 0) (K_macro 1) = 1 := by
    unfold tvDist; simp only [Fintype.sum_bool, hK0, hK1]; norm_num
  have htv_fake1 : tvDist (K_macro 1) (T_fake (π 1)) = 1 := by
    have hTf1 : T_fake (π 1) = K_macro 0 := funext fun b => by rw [← hfib, ← hsec0 b]
    rw [hTf1, tvDist_symm, htv1]
  have hnotlump : ¬ IsProbLumpable π K_macro := fun hlump => by
    have heq := hlump 0 1 hfib false; rw [hK0 false, hK1 false] at heq; norm_num at heq
  have herr : ∀ Kbar : Bool → Bool → ℝ,
      (1 : ℝ) / 2 ≤ max (tvDist (K_macro 0) (Kbar (π 0))) (tvDist (K_macro 1) (Kbar (π 1))) :=
    fun Kbar => by
      have hfl := non_lumpable_forces_positive_tv_loss π K_macro Kbar hfib
      rw [htv1] at hfl; linarith
  exact ⟨hTm, hTf, hsec0, hsec2, hcp_m, hcp_fake, by linarith,
    hfib, htv1, htv_fake1, hnotlump, herr⟩

end CE2PrimitivesAndMultiscale

/-! ## Part II: Approximate Lumpability, Dobrushin–Hodge Rollout Caps, Section-Mirage Law & Pure QIF -/

section ApproximateLumpabilityAndPureQIF

/-- Fiber-wise probabilistic lumpability defect `ε(π, K) = max_{π s₁ = π s₂} TV(K s₁, K s₂)`. -/
def lumpabilityDefect {S Q V : Type*} [Fintype S] [Nonempty S] [Fintype V]
    [DecidableEq Q] (π : S → Q) (K : S → V → ℝ) : ℝ :=
  (Finset.univ : Finset (S × S)).sup' Finset.univ_nonempty
    (fun p => if π p.1 = π p.2 then tvDist (K p.1) (K p.2) else 0)

theorem lumpabilityDefect_nonneg {S Q V : Type*} [Fintype S] [Nonempty S] [Fintype V]
    [DecidableEq Q] (π : S → Q) (K : S → V → ℝ) :
    0 ≤ lumpabilityDefect π K := by
  obtain ⟨s₀⟩ := ‹Nonempty S›
  have hle : (if π s₀ = π s₀ then tvDist (K s₀) (K s₀) else 0) ≤ lumpabilityDefect π K :=
    Finset.le_sup' (f := fun p : S × S => if π p.1 = π p.2 then tvDist (K p.1) (K p.2) else 0)
      (Finset.mem_univ (s₀, s₀))
  simp only [↓reduceIte, tvDist_self] at hle; exact hle

theorem tvDist_le_lumpabilityDefect {S Q V : Type*} [Fintype S] [Nonempty S] [Fintype V]
    [DecidableEq Q] (π : S → Q) (K : S → V → ℝ) {s₁ s₂ : S} (hfib : π s₁ = π s₂) :
    tvDist (K s₁) (K s₂) ≤ lumpabilityDefect π K := by
  have hle : (if π s₁ = π s₂ then tvDist (K s₁) (K s₂) else 0) ≤ lumpabilityDefect π K :=
    Finset.le_sup' (f := fun p : S × S => if π p.1 = π p.2 then tvDist (K p.1) (K p.2) else 0)
      (Finset.mem_univ (s₁, s₂))
  simp only [hfib, ↓reduceIte] at hle; exact hle

theorem lumpabilityDefect_le_iff {S Q V : Type*} [Fintype S] [Nonempty S] [Fintype V]
    [DecidableEq Q] (π : S → Q) (K : S → V → ℝ) {ε : ℝ} (hε : 0 ≤ ε) :
    lumpabilityDefect π K ≤ ε ↔ ∀ s₁ s₂ : S, π s₁ = π s₂ → tvDist (K s₁) (K s₂) ≤ ε := by
  unfold lumpabilityDefect; rw [Finset.sup'_le_iff]
  refine ⟨fun h s₁ s₂ hfib => by simpa [hfib] using h (s₁, s₂) (Finset.mem_univ _), fun h ⟨s₁, s₂⟩ _ => ?_⟩
  by_cases hfib : π s₁ = π s₂
  · simpa [hfib] using h s₁ s₂ hfib
  · simpa [hfib] using hε

theorem lumpabilityDefect_eq_zero_iff_isProbLumpable {S Q V : Type*} [Fintype S] [Nonempty S]
    [Fintype V] [DecidableEq Q] (π : S → Q) (K : S → V → ℝ) :
    lumpabilityDefect π K = 0 ↔ IsProbLumpable π K := by
  constructor
  · intro h0 s₁ s₂ hfib v
    have htv0 : tvDist (K s₁) (K s₂) = 0 :=
      le_antisymm (by rw [← h0]; exact tvDist_le_lumpabilityDefect π K hfib) (tvDist_nonneg _ _)
    exact congrFun ((tvDist_eq_zero_iff (K s₁) (K s₂)).mp htv0) v
  · intro hlump
    refine le_antisymm ?_ (lumpabilityDefect_nonneg π K)
    rw [lumpabilityDefect_le_iff π K le_rfl]
    intro s₁ s₂ hfib; rw [show K s₁ = K s₂ from funext (hlump s₁ s₂ hfib), tvDist_self]

/-- Hoel uniform fiber average of `K : S → V → ℝ` over each `π`-fiber `π⁻¹(q)`. -/
def hoelFiberAvg {S Q V : Type*} [Fintype S] [DecidableEq Q]
    (π : S → Q) (K : S → V → ℝ) (q : Q) (v : V) : ℝ :=
  (1 / ((Finset.univ.filter (fun s : S => π s = q)).card : ℝ)) *
    ∑ s ∈ Finset.univ.filter (fun s : S => π s = q), K s v

theorem hoelFiberAvg_isStochasticChannel {S Q V : Type*} [Fintype S] [Fintype V] [DecidableEq Q]
    {π : S → Q} (hsurj : Function.Surjective π) {K : S → V → ℝ} (hK : IsStochasticChannel K) :
    IsStochasticChannel (hoelFiberAvg π K) := by
  intro q; obtain ⟨s₀, hs₀⟩ := hsurj q
  let F := Finset.univ.filter (fun s : S => π s = q)
  have hFne : F.Nonempty := ⟨s₀, Finset.mem_filter.mpr ⟨Finset.mem_univ s₀, hs₀⟩⟩
  have hcard_pos : (0 : ℝ) < (F.card : ℝ) := by exact_mod_cast hFne.card_pos
  refine ⟨fun v => mul_nonneg (by positivity) (Finset.sum_nonneg fun s _ => (hK s).1 v), ?_⟩
  unfold hoelFiberAvg
  rw [← Finset.mul_sum, Finset.sum_comm, Finset.sum_congr rfl (fun s _ => (hK s).2),
    Finset.sum_const, nsmul_eq_mul, mul_one]
  change (1 / (F.card : ℝ)) * (F.card : ℝ) = 1; field_simp [hcard_pos.ne']

theorem hoelFiberAvg_tvDist_le_fiber_factor {S Q V : Type*} [Fintype S] [Nonempty S] [Fintype V]
    [DecidableEq Q] (π : S → Q) (K : S → V → ℝ) (s : S) :
    tvDist (K s) (hoelFiberAvg π K (π s)) ≤
      (1 - 1 / ((Finset.univ.filter (fun s' : S => π s' = π s)).card : ℝ)) *
        lumpabilityDefect π K := by
  classical
  let F := Finset.univ.filter (fun s' : S => π s' = π s)
  have hsF : s ∈ F := Finset.mem_filter.mpr ⟨Finset.mem_univ s, rfl⟩
  have hcard_pos : (0 : ℝ) < (F.card : ℝ) := by
    exact_mod_cast (Finset.nonempty_of_ne_empty (Finset.ne_empty_of_mem hsF)).card_pos
  have hpt : ∀ v : V,
      |K s v - hoelFiberAvg π K (π s) v| ≤ (1 / (F.card : ℝ)) * ∑ s' ∈ F, |K s v - K s' v| := fun v => by
    have hdiff : K s v - hoelFiberAvg π K (π s) v =
        (1 / (F.card : ℝ)) * ∑ s' ∈ F, (K s v - K s' v) := by
      unfold hoelFiberAvg
      change K s v - (1 / (F.card : ℝ)) * ∑ s' ∈ F, K s' v =
        (1 / (F.card : ℝ)) * ∑ s' ∈ F, (K s v - K s' v)
      rw [Finset.sum_sub_distrib, Finset.sum_const, nsmul_eq_mul]; field_simp [hcard_pos.ne']
    rw [hdiff, abs_mul, abs_of_pos (one_div_pos.mpr hcard_pos)]
    exact mul_le_mul_of_nonneg_left (Finset.abs_sum_le_sum_abs _ _) (by positivity)
  have hsum_tv : tvDist (K s) (hoelFiberAvg π K (π s)) ≤
      (1 / (F.card : ℝ)) * ∑ s' ∈ F, tvDist (K s) (K s') := by
    unfold tvDist
    calc (1 / 2 : ℝ) * ∑ v : V, |K s v - hoelFiberAvg π K (π s) v|
        ≤ (1 / 2 : ℝ) * ∑ v : V, (1 / (F.card : ℝ)) * ∑ s' ∈ F, |K s v - K s' v| :=
          mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun v _ => hpt v) (by norm_num)
      _ = (1 / (F.card : ℝ)) * ∑ s' ∈ F, ((1 / 2 : ℝ) * ∑ v : V, |K s v - K s' v|) := by
          simp_rw [Finset.mul_sum]; rw [Finset.sum_comm]
          exact Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring
  have hsplit : ∑ s' ∈ F, tvDist (K s) (K s') = ∑ s' ∈ F.erase s, tvDist (K s) (K s') := by
    rw [← Finset.add_sum_erase F (fun s' => tvDist (K s) (K s')) hsF, tvDist_self, zero_add]
  have herase_le : ∑ s' ∈ F.erase s, tvDist (K s) (K s') ≤ ((F.card : ℝ) - 1) * lumpabilityDefect π K := by
    have hcard_er : ((F.erase s).card : ℝ) = (F.card : ℝ) - 1 := by
      rw [Finset.card_erase_of_mem hsF, Nat.cast_sub (Finset.card_pos.mpr ⟨s, hsF⟩), Nat.cast_one]
    calc ∑ s' ∈ F.erase s, tvDist (K s) (K s')
        ≤ ∑ _s' ∈ F.erase s, lumpabilityDefect π K := Finset.sum_le_sum fun s' hs' =>
          tvDist_le_lumpabilityDefect π K (Finset.mem_filter.mp (Finset.mem_of_mem_erase hs')).2.symm
      _ = ((F.erase s).card : ℝ) * lumpabilityDefect π K := by rw [Finset.sum_const, nsmul_eq_mul]
      _ = ((F.card : ℝ) - 1) * lumpabilityDefect π K := by rw [hcard_er]
  calc tvDist (K s) (hoelFiberAvg π K (π s))
      ≤ (1 / (F.card : ℝ)) * ∑ s' ∈ F, tvDist (K s) (K s') := hsum_tv
    _ = (1 / (F.card : ℝ)) * ∑ s' ∈ F.erase s, tvDist (K s) (K s') := by rw [hsplit]
    _ ≤ (1 / (F.card : ℝ)) * (((F.card : ℝ) - 1) * lumpabilityDefect π K) :=
        mul_le_mul_of_nonneg_left herase_le (by positivity)
    _ = (1 - 1 / (F.card : ℝ)) * lumpabilityDefect π K := by field_simp [hcard_pos.ne']

theorem hoelFiberAvg_tvDist_le_defect {S Q V : Type*} [Fintype S] [Nonempty S] [Fintype V]
    [DecidableEq Q] (π : S → Q) (K : S → V → ℝ) (s : S) :
    tvDist (K s) (hoelFiberAvg π K (π s)) ≤ lumpabilityDefect π K := by
  have h1 := hoelFiberAvg_tvDist_le_fiber_factor π K s
  have hfac : 1 - 1 / ((Finset.univ.filter (fun s' : S => π s' = π s)).card : ℝ) ≤ 1 := by
    have hnn : 0 ≤ 1 / ((Finset.univ.filter (fun s' : S => π s' = π s)).card : ℝ) := by positivity
    linarith
  exact h1.trans <| (mul_le_mul_of_nonneg_right hfac (lumpabilityDefect_nonneg π K)).trans_eq (one_mul _)

theorem tvDist_bool_eq_abs_true {p q : Bool → ℝ} (hp : IsProbDist p) (hq : IsProbDist q) :
    tvDist p q = |p true - q true| := by
  have hp_f : p false = 1 - p true := by have hs := hp.2; rw [Fintype.sum_bool] at hs; linarith
  have hq_f : q false = 1 - q true := by have hs := hq.2; rw [Fintype.sum_bool] at hs; linarith
  unfold tvDist
  rw [Fintype.sum_bool, hp_f, hq_f,
    show (1 - p true) - (1 - q true) = -(p true - q true) by ring, abs_neg]; ring

/-- Binary Chebyshev-center macro kernel matching the `(1/2) * lumpabilityDefect` lower floor. -/
def binaryChebyshevKernel {S Q : Type*} [Fintype S] [DecidableEq Q]
    (π : S → Q) (K : S → Bool → ℝ) (q : Q) : Bool → ℝ :=
  if h : (Finset.univ.filter (fun s : S => π s = q)).Nonempty then
    let F := Finset.univ.filter (fun s : S => π s = q)
    let m := (F.inf' h (fun s => K s true) + F.sup' h (fun s => K s true)) / 2
    fun b => if b then m else 1 - m
  else
    fun _ => (1 : ℝ) / 2

theorem binaryChebyshevKernel_isStochasticChannel {S Q : Type*} [Fintype S] [DecidableEq Q]
    (π : S → Q) {K : S → Bool → ℝ} (hK : IsStochasticChannel K) :
    IsStochasticChannel (binaryChebyshevKernel π K) := by
  intro q; unfold binaryChebyshevKernel; split_ifs with h
  · have hbounds : ∀ s ∈ Finset.univ.filter (fun s : S => π s = q), 0 ≤ K s true ∧ K s true ≤ 1 := fun s _ => by
      have hs := (hK s).2; rw [Fintype.sum_bool] at hs
      exact ⟨(hK s).1 true, by linarith [(hK s).1 false]⟩
    have hinf0 : 0 ≤ (Finset.univ.filter (fun s : S => π s = q)).inf' h (fun s => K s true) :=
      (Finset.le_inf'_iff _ _).mpr fun s hs => (hbounds s hs).1
    have hsup0 : 0 ≤ (Finset.univ.filter (fun s : S => π s = q)).sup' h (fun s => K s true) := by
      obtain ⟨s₀, hs₀⟩ := h; exact (hbounds s₀ hs₀).1.trans (Finset.le_sup' (fun s => K s true) hs₀)
    have hinf1 : (Finset.univ.filter (fun s : S => π s = q)).inf' h (fun s => K s true) ≤ 1 := by
      obtain ⟨s₀, hs₀⟩ := h; exact (Finset.inf'_le (fun s => K s true) hs₀).trans (hbounds s₀ hs₀).2
    have hsup1 : (Finset.univ.filter (fun s : S => π s = q)).sup' h (fun s => K s true) ≤ 1 :=
      (Finset.sup'_le_iff _ _).mpr fun s hs => (hbounds s hs).2
    refine ⟨fun b => by cases b <;> simp only [↓reduceIte, Bool.false_eq_true] <;> linarith, ?_⟩
    rw [Fintype.sum_bool]; simp only [↓reduceIte, Bool.false_eq_true]; ring
  · exact ⟨fun _ => by norm_num, by rw [Fintype.sum_bool]; norm_num⟩

/-- **Binary Chebyshev-Center Upper Bound (`≤ (1/2) * ε`).** -/
theorem binaryChebyshevKernel_tvDist_le {S Q : Type*} [Fintype S] [Nonempty S] [DecidableEq Q]
    (π : S → Q) {K : S → Bool → ℝ} (hK : IsStochasticChannel K) (s : S) :
    tvDist (K s) (binaryChebyshevKernel π K (π s)) ≤ (1 / 2 : ℝ) * lumpabilityDefect π K := by
  let F := Finset.univ.filter (fun s' : S => π s' = π s)
  have hsF : s ∈ F := Finset.mem_filter.mpr ⟨Finset.mem_univ s, rfl⟩
  have hFne : F.Nonempty := ⟨s, hsF⟩
  rw [tvDist_bool_eq_abs_true (hK s) (binaryChebyshevKernel_isStochasticChannel π hK (π s))]
  have hbar_true : binaryChebyshevKernel π K (π s) true =
      (F.inf' hFne (fun s' => K s' true) + F.sup' hFne (fun s' => K s' true)) / 2 := by
    unfold binaryChebyshevKernel; rw [dif_pos hFne]; simp only [↓reduceIte]; rfl
  rw [hbar_true]
  obtain ⟨s_min, hs_min, hmin_eq⟩ := Finset.exists_mem_eq_inf' hFne (fun s' => K s' true)
  obtain ⟨s_max, hs_max, hmax_eq⟩ := Finset.exists_mem_eq_sup' hFne (fun s' => K s' true)
  have hlo : F.inf' hFne (fun s' => K s' true) ≤ K s true := Finset.inf'_le (fun s' => K s' true) hsF
  have hhi : K s true ≤ F.sup' hFne (fun s' => K s' true) := Finset.le_sup' (fun s' => K s' true) hsF
  have habs_le : |K s true - (F.inf' hFne (fun s' => K s' true) + F.sup' hFne (fun s' => K s' true)) / 2| ≤
      (1 / 2 : ℝ) * (F.sup' hFne (fun s' => K s' true) - F.inf' hFne (fun s' => K s' true)) := by
    rw [abs_le]; constructor <;> linarith
  have hspan_eq : F.sup' hFne (fun s' => K s' true) - F.inf' hFne (fun s' => K s' true) =
      tvDist (K s_max) (K s_min) := by
    rw [hmax_eq, hmin_eq, tvDist_bool_eq_abs_true (hK s_max) (hK s_min), abs_of_nonneg (by linarith)]
  have hdef := tvDist_le_lumpabilityDefect π K
    ((Finset.mem_filter.mp hs_max).2.trans (Finset.mem_filter.mp hs_min).2.symm)
  linarith

/-- Contracted simplex-corner fiber kernel on `Fin m`: row `i` places `(1-ε)/m + ε` on `i`. -/
def simplexCornerKernel (m : ℕ) (ε : ℝ) (i j : Fin m) : ℝ :=
  (1 - ε) / (m : ℝ) + if j = i then ε else 0

theorem simplexCornerKernel_isStochasticChannel {m : ℕ} (hm : 1 ≤ m) {ε : ℝ}
    (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1) : IsStochasticChannel (simplexCornerKernel m ε) := by
  have hm_pos : (0 : ℝ) < (m : ℝ) := by exact_mod_cast hm
  intro i
  refine ⟨fun j => ?_, ?_⟩
  · unfold simplexCornerKernel
    have hbase : 0 ≤ (1 - ε) / (m : ℝ) := div_nonneg (by linarith) hm_pos.le
    split_ifs <;> linarith
  · unfold simplexCornerKernel
    rw [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
      Finset.sum_ite_eq' Finset.univ i]
    simp only [Finset.mem_univ, ↓reduceIte]; field_simp [hm_pos.ne']; ring

theorem simplexCornerKernel_tvDist_of_ne {m : ℕ} {ε : ℝ} (hε0 : 0 ≤ ε)
    {i k : Fin m} (hik : i ≠ k) :
    tvDist (simplexCornerKernel m ε i) (simplexCornerKernel m ε k) = ε := by
  unfold tvDist simplexCornerKernel
  have hsum : ∑ j : Fin m, |((1 - ε) / (m : ℝ) + if j = i then ε else 0) -
      ((1 - ε) / (m : ℝ) + if j = k then ε else 0)| = 2 * ε := by
    have hsimp : ∀ j : Fin m,
        |((1 - ε) / (m : ℝ) + if j = i then ε else 0) -
          ((1 - ε) / (m : ℝ) + if j = k then ε else 0)| =
        if j = i then ε else if j = k then ε else 0 := fun j => by
      by_cases hji : j = i
      · subst hji; simp [hik, abs_of_nonneg hε0]
      · by_cases hjk : j = k
        · subst hjk; simp [Ne.symm hik, abs_of_nonneg hε0]
        · simp [hji, hjk]
    rw [Finset.sum_congr rfl (fun j _ => hsimp j),
      ← Finset.sum_subset (Finset.subset_univ ({i, k} : Finset (Fin m))) (fun j _ hj => by
        simp only [Finset.mem_insert, Finset.mem_singleton, not_or] at hj; simp [hj.1, hj.2]),
      Finset.sum_pair hik]
    simp [Ne.symm hik]; ring
  rw [hsum]; ring

theorem simplexCornerKernel_lumpabilityDefect {m : ℕ} [NeZero m] (hm : 2 ≤ m) {ε : ℝ}
    (hε0 : 0 ≤ ε) :
    lumpabilityDefect (fun _ : Fin m => ()) (simplexCornerKernel m ε) = ε := by
  refine le_antisymm ?_ ?_
  · rw [lumpabilityDefect_le_iff _ _ hε0]
    intro i k _
    by_cases hik : i = k
    · subst hik; rw [tvDist_self]; exact hε0
    · rw [simplexCornerKernel_tvDist_of_ne hε0 hik]
  · let i0 : Fin m := ⟨0, by omega⟩; let i1 : Fin m := ⟨1, by omega⟩
    have hne : i0 ≠ i1 := fun h => by have := congrArg Fin.val h; simp [i0, i1] at this
    have h1 := tvDist_le_lumpabilityDefect (fun _ : Fin m => ()) (simplexCornerKernel m ε)
      (s₁ := i0) (s₂ := i1) rfl
    rwa [simplexCornerKernel_tvDist_of_ne hε0 hne] at h1

theorem simplexCornerKernel_hoelFiberAvg_eq_uniform {m : ℕ} (hm : 1 ≤ m) (ε : ℝ) :
    hoelFiberAvg (fun _ : Fin m => ()) (simplexCornerKernel m ε) () =
      fun _ : Fin m => (1 : ℝ) / (m : ℝ) := by
  have hm_pos : (0 : ℝ) < (m : ℝ) := by exact_mod_cast hm
  funext j; unfold hoelFiberAvg simplexCornerKernel
  simp only [Finset.filter_true, Finset.card_univ, Fintype.card_fin]
  rw [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
    Finset.sum_ite_eq Finset.univ j]
  simp only [Finset.mem_univ, ↓reduceIte]; field_simp [hm_pos.ne']; ring

theorem simplexCornerKernel_hoel_tvDist_eq {m : ℕ} (hm : 1 ≤ m) {ε : ℝ} (hε0 : 0 ≤ ε) (i : Fin m) :
    tvDist (simplexCornerKernel m ε i)
      (hoelFiberAvg (fun _ : Fin m => ()) (simplexCornerKernel m ε) ()) =
      (1 - 1 / (m : ℝ)) * ε := by
  have hm_pos : (0 : ℝ) < (m : ℝ) := by exact_mod_cast hm
  rw [simplexCornerKernel_hoelFiberAvg_eq_uniform hm ε]; unfold tvDist simplexCornerKernel
  have hpt : ∀ j : Fin m,
      |((1 - ε) / (m : ℝ) + if j = i then ε else 0) - 1 / (m : ℝ)| =
      if j = i then (1 - 1 / (m : ℝ)) * ε else ε / (m : ℝ) := fun j => by
    by_cases hji : j = i
    · rw [if_pos hji, if_pos hji]
      have hrew : (1 - ε) / (m : ℝ) + ε - 1 / (m : ℝ) = (1 - 1 / (m : ℝ)) * ε := by
        field_simp [hm_pos.ne']; ring
      have hfac_nn : 0 ≤ 1 - 1 / (m : ℝ) := by
        have h1m : (1 : ℝ) ≤ (m : ℝ) := by exact_mod_cast hm
        linarith [(div_le_one hm_pos).mpr h1m]
      rw [hrew, abs_of_nonneg (mul_nonneg hfac_nn hε0)]
    · rw [if_neg hji, if_neg hji]
      have hrew : (1 - ε) / (m : ℝ) + 0 - 1 / (m : ℝ) = -(ε / (m : ℝ)) := by
        field_simp [hm_pos.ne']; ring
      rw [hrew, abs_neg, abs_of_nonneg (div_nonneg hε0 hm_pos.le)]
  rw [Finset.sum_congr rfl (fun j _ => hpt j), ← Finset.add_sum_erase Finset.univ _ (Finset.mem_univ i)]
  simp only [↓reduceIte]
  have herase : ∑ j ∈ Finset.univ.erase i, (if j = i then (1 - 1 / (m : ℝ)) * ε else ε / (m : ℝ)) =
      ((m : ℝ) - 1) * (ε / (m : ℝ)) := by
    rw [Finset.sum_congr rfl (fun j hj => by rw [if_neg (Finset.ne_of_mem_erase hj)]),
      Finset.sum_const, Finset.card_erase_of_mem (Finset.mem_univ i), Finset.card_univ,
      Fintype.card_fin, nsmul_eq_mul, Nat.cast_sub hm, Nat.cast_one]
  rw [herase]; field_simp [hm_pos.ne']; ring

/-- **Simplex-Corner Worst-Case Chebyshev Lower Bound (`≥ (1 - 1/m) * ε`) and Binary-vs-Ternary+
Strict Dichotomy:** for `m ≥ 3` and `ε ∈ (0, 1]`, EVERY stochastic distribution strictly exceeds
`(1/2) * ε`, while Hoel's uniform fiber average is the unique Chebyshev center achieving `(1-1/m)ε`. -/
theorem simplexCornerKernel_worst_tvDist_lower_bound {m : ℕ} (hm : 1 ≤ m) {ε : ℝ}
    (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1) {q : Fin m → ℝ} (hq : IsProbDist q) :
    (1 - 1 / (m : ℝ)) * ε ≤
      (Finset.univ : Finset (Fin m)).sup'
        (Finset.univ_nonempty_iff.mpr (Fin.pos_iff_nonempty.mp (by omega)))
        (fun i : Fin m => tvDist (simplexCornerKernel m ε i) q) := by
  have hm_pos : (0 : ℝ) < (m : ℝ) := by exact_mod_cast hm
  have hne : (Finset.univ : Finset (Fin m)).Nonempty :=
    Finset.univ_nonempty_iff.mpr (Fin.pos_iff_nonempty.mp (by omega))
  set M := (Finset.univ : Finset (Fin m)).sup' hne (fun i : Fin m => tvDist (simplexCornerKernel m ε i) q)
  have hK := simplexCornerKernel_isStochasticChannel hm hε0 hε1
  have hdiag : ∀ i : Fin m, simplexCornerKernel m ε i i - q i ≤ tvDist (simplexCornerKernel m ε i) q := fun i => by
    have hev := abs_event_prob_sub_le_tvDist (hK i) hq ({i} : Finset (Fin m))
    simp only [Finset.sum_singleton] at hev; exact (le_abs_self _).trans hev
  have hsum_lb : ((m : ℝ) - 1) * ε ≤ ∑ i : Fin m, tvDist (simplexCornerKernel m ε i) q := by
    have h1 := Finset.sum_le_sum fun i (_ : i ∈ Finset.univ) => hdiag i
    have hdiag_sum : ∑ i : Fin m, (simplexCornerKernel m ε i i - q i) = ((m : ℝ) - 1) * ε := by
      rw [Finset.sum_sub_distrib, hq.2]
      have hKsum : ∑ i : Fin m, simplexCornerKernel m ε i i = (1 - ε) + (m : ℝ) * ε := by
        unfold simplexCornerKernel; simp only [↓reduceIte]
        rw [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]; field_simp [hm_pos.ne']
      rw [hKsum]; ring
    linarith
  have hsum_le : ∑ i : Fin m, tvDist (simplexCornerKernel m ε i) q ≤ (m : ℝ) * M :=
    calc ∑ i : Fin m, tvDist (simplexCornerKernel m ε i) q
        ≤ ∑ _i : Fin m, M := Finset.sum_le_sum fun i _ =>
          Finset.le_sup' (f := fun i : Fin m => tvDist (simplexCornerKernel m ε i) q) (Finset.mem_univ i)
      _ = (m : ℝ) * M := by rw [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  have hmul := mul_le_mul_of_nonneg_left (hsum_lb.trans hsum_le) (by positivity : (0 : ℝ) ≤ 1 / (m : ℝ))
  have hL : (1 / (m : ℝ)) * (((m : ℝ) - 1) * ε) = (1 - 1 / (m : ℝ)) * ε := by field_simp [hm_pos.ne']
  have hR : (1 / (m : ℝ)) * ((m : ℝ) * M) = M := by field_simp [hm_pos.ne']
  linarith

theorem simplexCornerKernel_strictly_exceeds_half_defect {m : ℕ} (hm : 3 ≤ m) {ε : ℝ}
    (hε0 : 0 < ε) (hε1 : ε ≤ 1) {q : Fin m → ℝ} (hq : IsProbDist q) :
    (1 / 2 : ℝ) * ε <
      (Finset.univ : Finset (Fin m)).sup'
        (Finset.univ_nonempty_iff.mpr (Fin.pos_iff_nonempty.mp (by omega)))
        (fun i : Fin m => tvDist (simplexCornerKernel m ε i) q) := by
  have hm3 : (3 : ℝ) ≤ (m : ℝ) := by exact_mod_cast hm
  have hgap : (1 / 2 : ℝ) < 1 - 1 / (m : ℝ) := by
    have hdiv : 1 / (m : ℝ) ≤ 1 / 3 := by rw [one_div, one_div]; exact inv_anti₀ (by norm_num) hm3
    linarith
  exact lt_of_lt_of_le (mul_lt_mul_of_pos_right hgap hε0)
    (simplexCornerKernel_worst_tvDist_lower_bound (by omega) hε0.le hε1 hq)

theorem simplexCornerKernel_hoel_unique_chebyshev_center {m : ℕ} (hm : 1 ≤ m) {ε : ℝ}
    (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1) {q : Fin m → ℝ} (hq : IsProbDist q)
    (hopt : ∀ i : Fin m, tvDist (simplexCornerKernel m ε i) q ≤ (1 - 1 / (m : ℝ)) * ε) :
    q = hoelFiberAvg (fun _ : Fin m => ()) (simplexCornerKernel m ε) () := by
  have hm_pos : (0 : ℝ) < (m : ℝ) := by exact_mod_cast hm
  have hK := simplexCornerKernel_isStochasticChannel hm hε0 hε1
  rw [simplexCornerKernel_hoelFiberAvg_eq_uniform hm ε]
  have hge : ∀ i : Fin m, (1 : ℝ) / (m : ℝ) ≤ q i := fun i => by
    have hev := abs_event_prob_sub_le_tvDist (hK i) hq ({i} : Finset (Fin m))
    simp only [Finset.sum_singleton] at hev
    have hdiag_le : simplexCornerKernel m ε i i - q i ≤ (1 - 1 / (m : ℝ)) * ε :=
      ((le_abs_self _).trans hev).trans (hopt i)
    have hdiag_eq : simplexCornerKernel m ε i i = 1 / (m : ℝ) + (1 - 1 / (m : ℝ)) * ε := by
      unfold simplexCornerKernel; simp only [↓reduceIte]; field_simp [hm_pos.ne']; ring
    linarith
  have hsum0 : ∑ i : Fin m, (q i - 1 / (m : ℝ)) = 0 := by
    rw [Finset.sum_sub_distrib, hq.2, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
      nsmul_eq_mul]; field_simp [hm_pos.ne']; ring
  have hall0 := (Finset.sum_eq_zero_iff_of_nonneg fun i _ => sub_nonneg.mpr (hge i)).mp hsum0
  funext i; exact sub_eq_zero.mp (hall0 i (Finset.mem_univ i))

/-! ### Dobrushin Channel Contraction & Infinite-Horizon Rollout Caps -/

def pushDist {X Y : Type*} [Fintype X] (μ : X → ℝ) (G : X → Y → ℝ) (y : Y) : ℝ :=
  ∑ x : X, μ x * G x y

def rolloutDist {X : Type*} [Fintype X] (μ : X → ℝ) (T : X → X → ℝ) : ℕ → (X → ℝ)
  | 0 => μ
  | t + 1 => pushDist (rolloutDist μ T t) T

theorem pushDist_isProbDist {X Y : Type*} [Fintype X] [Fintype Y]
    {μ : X → ℝ} (hμ : IsProbDist μ) {G : X → Y → ℝ} (hG : IsStochasticChannel G) :
    IsProbDist (pushDist μ G) := by
  refine ⟨fun y => Finset.sum_nonneg fun x _ => mul_nonneg (hμ.1 x) ((hG x).1 y), ?_⟩
  unfold pushDist; rw [Finset.sum_comm]
  rw [Finset.sum_congr rfl (fun x _ => by rw [← Finset.mul_sum, (hG x).2, mul_one]), hμ.2]

theorem rolloutDist_isProbDist {X : Type*} [Fintype X]
    {μ : X → ℝ} (hμ : IsProbDist μ) {T : X → X → ℝ} (hT : IsStochasticChannel T) :
    ∀ t : ℕ, IsProbDist (rolloutDist μ T t)
  | 0 => hμ
  | t + 1 => pushDist_isProbDist (rolloutDist_isProbDist hμ hT t) hT

theorem pushDist_pushDist_eq_channelComp {X Y Z : Type*} [Fintype X] [Fintype Y]
    (μ : X → ℝ) (K : X → Y → ℝ) (G : Y → Z → ℝ) :
    pushDist (pushDist μ K) G = pushDist μ (channelComp K G) := by
  funext z; unfold pushDist channelComp
  simp_rw [Finset.sum_mul, Finset.mul_sum]; rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring

theorem pushDist_detGarbling_pushDist {S Q R : Type*} [Fintype S] [Fintype Q] [DecidableEq Q]
    (μ : S → ℝ) (π : S → Q) (T : Q → R → ℝ) (r : R) :
    pushDist (pushDist μ (detGarbling π)) T r = ∑ s : S, μ s * T (π s) r := by
  rw [pushDist_pushDist_eq_channelComp]; unfold pushDist channelComp detGarbling
  exact Finset.sum_congr rfl fun _ _ => by congr 1; simp

/-- **Dobrushin TV Contraction for Measure Pushforwards:**
For equal-sum vectors `μ, ν` and any kernel `G`, `TV(μ G, ν G) ≤ TV(μ, ν) · τ(G)`. -/
theorem tvDist_pushDist_le_dobrushin {Q R : Type*} [Fintype Q] [Nonempty Q] [Fintype R]
    {μ ν : Q → ℝ} (heq : ∑ q : Q, μ q = ∑ q : Q, ν q) (G : Q → R → ℝ) :
    tvDist (pushDist μ G) (pushDist ν G) ≤ tvDist μ ν * dobrushinCoeff G := by
  set T := tvDist μ ν
  have hT0 : 0 ≤ T := tvDist_nonneg μ ν
  rcases eq_or_lt_of_le hT0 with hTzero | hTpos
  · have hμν : μ = ν := (tvDist_eq_zero_iff μ ν).mp hTzero.symm
    rw [hμν, tvDist_self, ← hTzero, zero_mul]
  · let dp : Q → ℝ := fun q => max (μ q - ν q) 0
    let dm : Q → ℝ := fun q => max (ν q - μ q) 0
    have hdp_nn : ∀ q, 0 ≤ dp q := fun q => le_max_right _ _
    have hdm_nn : ∀ q, 0 ≤ dm q := fun q => le_max_right _ _
    have hdp_sum : ∑ q : Q, dp q = T := (tvDist_eq_sum_posPart μ ν heq).1.symm
    have hdm_sum : ∑ q : Q, dm q = T := (tvDist_eq_sum_posPart μ ν heq).2.symm
    have hsplit : ∀ q, μ q - ν q = dp q - dm q := fun q => by
      dsimp [dp, dm]; rcases le_total (ν q) (μ q) with h | h
      · rw [max_eq_left (sub_nonneg.mpr h), max_eq_right (sub_nonpos.mpr h), sub_zero]
      · rw [max_eq_right (sub_nonpos.mpr h), max_eq_left (sub_nonneg.mpr h)]; ring
    have hdiff_id : ∀ r : R,
        pushDist μ G r - pushDist ν G r =
          T⁻¹ * ∑ q : Q, ∑ q' : Q, (dp q * dm q') * (G q r - G q' r) := fun r => by
      have h1 : pushDist μ G r - pushDist ν G r =
          ∑ q : Q, dp q * G q r - ∑ q' : Q, dm q' * G q' r := by
        unfold pushDist; rw [← Finset.sum_sub_distrib, ← Finset.sum_sub_distrib]
        exact Finset.sum_congr rfl fun q _ => by rw [← sub_mul, hsplit q, sub_mul]
      have h2 : ∑ q : Q, ∑ q' : Q, (dp q * dm q') * (G q r - G q' r) =
          T * (∑ q : Q, dp q * G q r - ∑ q' : Q, dm q' * G q' r) := by
        have hsub : ∀ q q' : Q, (dp q * dm q') * (G q r - G q' r) =
            dp q * G q r * dm q' - dm q' * G q' r * dp q := fun _ _ => by ring
        simp_rw [hsub, Finset.sum_sub_distrib]
        have hleft : ∑ q : Q, ∑ q' : Q, dp q * G q r * dm q' = T * ∑ q : Q, dp q * G q r := by
          simp_rw [← Finset.mul_sum, hdm_sum, ← Finset.sum_mul]; ring
        have hright : ∑ q : Q, ∑ q' : Q, dm q' * G q' r * dp q = T * ∑ q' : Q, dm q' * G q' r := by
          rw [Finset.sum_comm]; simp_rw [← Finset.mul_sum, hdp_sum, ← Finset.sum_mul]; ring
        rw [hleft, hright]; ring
      rw [h1, h2, inv_mul_cancel_left₀ hTpos.ne']
    have habs_r : ∀ r : R,
        |pushDist μ G r - pushDist ν G r| ≤
          T⁻¹ * ∑ q : Q, ∑ q' : Q, (dp q * dm q') * |G q r - G q' r| := fun r => by
      rw [hdiff_id r, abs_mul, abs_of_pos (inv_pos.mpr hTpos)]
      refine mul_le_mul_of_nonneg_left ?_ (inv_pos.mpr hTpos).le
      calc |∑ q : Q, ∑ q' : Q, (dp q * dm q') * (G q r - G q' r)|
          ≤ ∑ q : Q, |∑ q' : Q, (dp q * dm q') * (G q r - G q' r)| := Finset.abs_sum_le_sum_abs _ _
        _ ≤ ∑ q : Q, ∑ q' : Q, |(dp q * dm q') * (G q r - G q' r)| :=
            Finset.sum_le_sum fun q _ => Finset.abs_sum_le_sum_abs _ _
        _ = ∑ q : Q, ∑ q' : Q, (dp q * dm q') * |G q r - G q' r| :=
            Finset.sum_congr rfl fun q _ => Finset.sum_congr rfl fun q' _ => by
              rw [abs_mul, abs_of_nonneg (mul_nonneg (hdp_nn q) (hdm_nn q'))]
    have htv_step : tvDist (pushDist μ G) (pushDist ν G) ≤
        T⁻¹ * ∑ q : Q, ∑ q' : Q, (dp q * dm q') * tvDist (G q) (G q') := by
      unfold tvDist
      calc (1 / 2 : ℝ) * ∑ r : R, |pushDist μ G r - pushDist ν G r|
          ≤ (1 / 2 : ℝ) * ∑ r : R,
              T⁻¹ * ∑ q : Q, ∑ q' : Q, (dp q * dm q') * |G q r - G q' r| :=
            mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun r _ => habs_r r) (by norm_num)
        _ = T⁻¹ * ∑ q : Q, ∑ q' : Q,
              (dp q * dm q') * ((1 / 2 : ℝ) * ∑ r : R, |G q r - G q' r|) := by
            rw [← Finset.mul_sum, Finset.sum_comm]
            have hswap : ∑ q : Q, ∑ r : R, ∑ q' : Q, (dp q * dm q') * |G q r - G q' r| =
                ∑ q : Q, ∑ q' : Q, (dp q * dm q') * ∑ r : R, |G q r - G q' r| :=
              Finset.sum_congr rfl fun q _ => by
                rw [Finset.sum_comm]
                exact Finset.sum_congr rfl fun q' _ => (Finset.mul_sum _ _ _).symm
            rw [hswap, ← mul_assoc, mul_comm (1 / 2 : ℝ) T⁻¹, mul_assoc, Finset.mul_sum]
            congr 1; refine Finset.sum_congr rfl fun q _ => ?_
            rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun _ _ => by ring
    have hsum_τ : ∑ q : Q, ∑ q' : Q, (dp q * dm q') * tvDist (G q) (G q') ≤
        T * T * dobrushinCoeff G := by
      calc ∑ q : Q, ∑ q' : Q, (dp q * dm q') * tvDist (G q) (G q')
          ≤ ∑ q : Q, ∑ q' : Q, (dp q * dm q') * dobrushinCoeff G :=
            Finset.sum_le_sum fun q _ => Finset.sum_le_sum fun q' _ =>
              mul_le_mul_of_nonneg_left (tvDist_le_dobrushinCoeff G q q')
                (mul_nonneg (hdp_nn q) (hdm_nn q'))
        _ = T * T * dobrushinCoeff G := by
            simp_rw [← Finset.sum_mul, ← Finset.mul_sum, hdm_sum, ← Finset.sum_mul, hdp_sum]
    calc tvDist (pushDist μ G) (pushDist ν G)
        ≤ T⁻¹ * ∑ q : Q, ∑ q' : Q, (dp q * dm q') * tvDist (G q) (G q') := htv_step
      _ ≤ T⁻¹ * (T * T * dobrushinCoeff G) := mul_le_mul_of_nonneg_left hsum_τ (inv_pos.mpr hTpos).le
      _ = T * dobrushinCoeff G := by field_simp [hTpos.ne']

theorem macro_rollout_one_step_recurrence {S Q : Type*} [Fintype S] [Fintype Q] [Nonempty Q]
    [DecidableEq Q] (π : S → Q)
    {T_micro : S → S → ℝ} (hTm : IsStochasticChannel T_micro)
    {T_bar : Q → Q → ℝ} (hTb : IsStochasticChannel T_bar)
    {δ : ℝ} (hδ : ∀ s : S, tvDist (channelComp T_micro (detGarbling π) s) (T_bar (π s)) ≤ δ)
    {μ₀ : S → ℝ} (hμ₀ : IsProbDist μ₀) (t : ℕ) :
    tvDist (pushDist (rolloutDist μ₀ T_micro (t + 1)) (detGarbling π))
        (rolloutDist (pushDist μ₀ (detGarbling π)) T_bar (t + 1)) ≤
      δ + dobrushinCoeff T_bar *
        tvDist (pushDist (rolloutDist μ₀ T_micro t) (detGarbling π))
          (rolloutDist (pushDist μ₀ (detGarbling π)) T_bar t) := by
  let μt := rolloutDist μ₀ T_micro t
  let πμt := pushDist μt (detGarbling π)
  let νt := rolloutDist (pushDist μ₀ (detGarbling π)) T_bar t
  have hμt : IsProbDist μt := rolloutDist_isProbDist hμ₀ hTm t
  have hπμt : IsProbDist πμt := pushDist_isProbDist hμt (detGarbling_isStochasticChannel π)
  have hνt : IsProbDist νt :=
    rolloutDist_isProbDist (pushDist_isProbDist hμ₀ (detGarbling_isStochasticChannel π)) hTb t
  change tvDist (pushDist (pushDist μt T_micro) (detGarbling π)) (pushDist νt T_bar) ≤
    δ + dobrushinCoeff T_bar * tvDist πμt νt
  have htri := tvDist_triangle
    (pushDist (pushDist μt T_micro) (detGarbling π)) (pushDist πμt T_bar) (pushDist νt T_bar)
  have hstep1 : tvDist (pushDist (pushDist μt T_micro) (detGarbling π)) (pushDist πμt T_bar) ≤ δ := by
    rw [pushDist_pushDist_eq_channelComp]
    have hpt : ∀ q : Q,
        |pushDist μt (channelComp T_micro (detGarbling π)) q - pushDist πμt T_bar q| ≤
          ∑ s : S, μt s * |channelComp T_micro (detGarbling π) s q - T_bar (π s) q| := fun q => by
      rw [pushDist_detGarbling_pushDist μt π T_bar q]; unfold pushDist; rw [← Finset.sum_sub_distrib]
      calc |∑ s : S, (μt s * channelComp T_micro (detGarbling π) s q - μt s * T_bar (π s) q)|
          ≤ ∑ s : S, |μt s * channelComp T_micro (detGarbling π) s q - μt s * T_bar (π s) q| :=
            Finset.abs_sum_le_sum_abs _ _
        _ = ∑ s : S, μt s * |channelComp T_micro (detGarbling π) s q - T_bar (π s) q| :=
            Finset.sum_congr rfl fun s _ => by rw [← mul_sub, abs_mul, abs_of_nonneg (hμt.1 s)]
    unfold tvDist
    calc (1 / 2 : ℝ) * ∑ q : Q,
            |pushDist μt (channelComp T_micro (detGarbling π)) q - pushDist πμt T_bar q|
        ≤ (1 / 2 : ℝ) * ∑ q : Q, ∑ s : S,
            μt s * |channelComp T_micro (detGarbling π) s q - T_bar (π s) q| :=
          mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun q _ => hpt q) (by norm_num)
      _ = ∑ s : S, μt s * tvDist (channelComp T_micro (detGarbling π) s) (T_bar (π s)) := by
          rw [Finset.sum_comm, Finset.mul_sum]
          exact Finset.sum_congr rfl fun s _ => by unfold tvDist; rw [← Finset.mul_sum]; ring
      _ ≤ ∑ s : S, μt s * δ := Finset.sum_le_sum fun s _ => mul_le_mul_of_nonneg_left (hδ s) (hμt.1 s)
      _ = δ := by rw [← Finset.sum_mul, hμt.2, one_mul]
  have hstep2 : tvDist (pushDist πμt T_bar) (pushDist νt T_bar) ≤ dobrushinCoeff T_bar * tvDist πμt νt := by
    rw [mul_comm]; exact tvDist_pushDist_le_dobrushin (hπμt.2.trans hνt.2.symm) T_bar
  linarith

theorem macro_rollout_geometric_sum_bound {S Q : Type*} [Fintype S] [Fintype Q] [Nonempty Q]
    [DecidableEq Q] (π : S → Q)
    {T_micro : S → S → ℝ} (hTm : IsStochasticChannel T_micro)
    {T_bar : Q → Q → ℝ} (hTb : IsStochasticChannel T_bar)
    {δ : ℝ} (hδ : ∀ s : S, tvDist (channelComp T_micro (detGarbling π) s) (T_bar (π s)) ≤ δ)
    {μ₀ : S → ℝ} (hμ₀ : IsProbDist μ₀) :
    ∀ t : ℕ,
      tvDist (pushDist (rolloutDist μ₀ T_micro t) (detGarbling π))
          (rolloutDist (pushDist μ₀ (detGarbling π)) T_bar t) ≤
        δ * ∑ k ∈ Finset.range t, (dobrushinCoeff T_bar) ^ k
  | 0 => by simp [rolloutDist, tvDist_self]
  | t + 1 => by
    set α := dobrushinCoeff T_bar
    have hα0 : 0 ≤ α := dobrushinCoeff_nonneg T_bar
    have hrec := macro_rollout_one_step_recurrence π hTm hTb hδ hμ₀ t
    have ih := macro_rollout_geometric_sum_bound π hTm hTb hδ hμ₀ t
    have hgeom : δ + α * (δ * ∑ k ∈ Finset.range t, α ^ k) =
        δ * ∑ k ∈ Finset.range (t + 1), α ^ k := by
      have hshift : α * (δ * ∑ k ∈ Finset.range t, α ^ k) =
          ∑ k ∈ Finset.range t, δ * α ^ (k + 1) := by
        rw [Finset.mul_sum, Finset.mul_sum]
        exact Finset.sum_congr rfl fun k _ => by rw [pow_succ']; ring
      rw [hshift, Finset.sum_range_succ', pow_zero, mul_add, mul_one, Finset.mul_sum]; ring
    have hmul := mul_le_mul_of_nonneg_left ih hα0
    linarith

/-- **Uniform Infinite-Horizon Dobrushin Rollout Cap (`≤ δ / (1 - τ(T_bar))`).** -/
theorem macro_rollout_infinite_horizon_cap {S Q : Type*} [Fintype S] [Fintype Q] [Nonempty Q]
    [DecidableEq Q] (π : S → Q)
    {T_micro : S → S → ℝ} (hTm : IsStochasticChannel T_micro)
    {T_bar : Q → Q → ℝ} (hTb : IsStochasticChannel T_bar)
    {δ : ℝ} (hδ0 : 0 ≤ δ)
    (hδ : ∀ s : S, tvDist (channelComp T_micro (detGarbling π) s) (T_bar (π s)) ≤ δ)
    (hα : dobrushinCoeff T_bar < 1)
    {μ₀ : S → ℝ} (hμ₀ : IsProbDist μ₀) (t : ℕ) :
    tvDist (pushDist (rolloutDist μ₀ T_micro t) (detGarbling π))
        (rolloutDist (pushDist μ₀ (detGarbling π)) T_bar t) ≤
      δ / (1 - dobrushinCoeff T_bar) := by
  set α := dobrushinCoeff T_bar
  have hα0 : 0 ≤ α := dobrushinCoeff_nonneg T_bar
  have h1α : 0 < 1 - α := sub_pos.mpr hα
  have hgeom_le : ∑ k ∈ Finset.range t, α ^ k ≤ 1 / (1 - α) := by
    have hid : (∑ k ∈ Finset.range t, α ^ k) * (1 - α) = 1 - α ^ t := by linarith [mul_geom_sum α t]
    exact (le_div_iff₀ h1α).mpr (by linarith [pow_nonneg hα0 t])
  calc tvDist (pushDist (rolloutDist μ₀ T_micro t) (detGarbling π))
          (rolloutDist (pushDist μ₀ (detGarbling π)) T_bar t)
      ≤ δ * ∑ k ∈ Finset.range t, α ^ k := macro_rollout_geometric_sum_bound π hTm hTb hδ hμ₀ t
    _ ≤ δ * (1 / (1 - α)) := mul_le_mul_of_nonneg_left hgeom_le hδ0
    _ = δ / (1 - α) := by ring

/-- **Infinite-Horizon Dobrushin–Hodge Softmax Rollout Cap:**
`TV(π_* (μ₀ T_micro^t), (π_* μ₀) T_bar^t) ≤ δ / (1 - tanh(β Ω(L) / 4))` uniformly for all `t`. -/
theorem macro_rollout_softmax_hodge_infinite_cap {S Q : Type*} [Fintype S] [Fintype Q] [Nonempty Q]
    [DecidableEq Q] (π : S → Q)
    {T_micro : S → S → ℝ} (hTm : IsStochasticChannel T_micro)
    {β : ℝ} (hβ : 0 ≤ β) (L : Q → Q → ℝ)
    {δ : ℝ} (hδ0 : 0 ≤ δ)
    (hδ : ∀ s : S,
      tvDist (channelComp T_micro (detGarbling π) s) (rowSoftmaxTemp β L (π s)) ≤ δ)
    {μ₀ : S → ℝ} (hμ₀ : IsProbDist μ₀) (t : ℕ) :
    tvDist (pushDist (rolloutDist μ₀ T_micro t) (detGarbling π))
        (rolloutDist (pushDist μ₀ (detGarbling π)) (rowSoftmaxTemp β L) t) ≤
      δ / (1 - Real.tanh (β * hodgeOscillation L / 4)) := by
  have hdh := dobrushin_rowSoftmaxTemp_le_tanh_hodge β hβ L
  have hcap := macro_rollout_infinite_horizon_cap π hTm (rowSoftmaxTemp_isStochasticChannel β L)
    hδ0 hδ hdh.2 hμ₀ t
  have hden_pos : 0 < 1 - Real.tanh (β * hodgeOscillation L / 4) := sub_pos.mpr (tanh_lt_one _)
  exact hcap.trans (div_le_div_of_nonneg_left hδ0 hden_pos (by linarith [hdh.1]))

/-! ### Quantitative CE 2.0 Section-Mirage Law -/

theorem tvDist_meanEffect_le {Q : Type*} [Fintype Q] (hn : 1 ≤ Fintype.card Q)
    (T₁ T₂ : Q → Q → ℝ) {δ : ℝ} (hδ : ∀ q : Q, tvDist (T₁ q) (T₂ q) ≤ δ) :
    tvDist (meanEffect T₁) (meanEffect T₂) ≤ δ := by
  have hn_pos : (0 : ℝ) < (Fintype.card Q : ℝ) := by exact_mod_cast hn
  have hpt : ∀ y : Q,
      |meanEffect T₁ y - meanEffect T₂ y| ≤
        (1 / (Fintype.card Q : ℝ)) * ∑ q : Q, |T₁ q y - T₂ q y| := fun y => by
    have hdiff : meanEffect T₁ y - meanEffect T₂ y =
        (1 / (Fintype.card Q : ℝ)) * ∑ q : Q, (T₁ q y - T₂ q y) := by
      unfold meanEffect; rw [← mul_sub, ← Finset.sum_sub_distrib]
    rw [hdiff, abs_mul, abs_of_pos (one_div_pos.mpr hn_pos)]
    exact mul_le_mul_of_nonneg_left (Finset.abs_sum_le_sum_abs _ _) (by positivity)
  unfold tvDist
  calc (1 / 2 : ℝ) * ∑ y : Q, |meanEffect T₁ y - meanEffect T₂ y|
      ≤ (1 / 2 : ℝ) * ∑ y : Q, (1 / (Fintype.card Q : ℝ)) * ∑ q : Q, |T₁ q y - T₂ q y| :=
        mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun y _ => hpt y) (by norm_num)
    _ = (1 / (Fintype.card Q : ℝ)) * ∑ q : Q, tvDist (T₁ q) (T₂ q) := by
        unfold tvDist; simp_rw [Finset.mul_sum]; rw [Finset.sum_comm]
        exact Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring
    _ ≤ (1 / (Fintype.card Q : ℝ)) * ∑ _q : Q, δ :=
        mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun q _ => hδ q) (by positivity)
    _ = δ := by rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]; field_simp [hn_pos.ne']

/-- **Quantitative TV Continuity of CE 2.0 `causalPrimitives`:**
`|CP(T₁) - CP(T₂)| ≤ (8 √(2 |Q|) / log |Q|) · √δ`. -/
theorem causalPrimitives_tv_continuity {Q : Type*} [Fintype Q]
    {T₁ T₂ : Q → Q → ℝ} (hT₁ : IsStochasticChannel T₁) (hT₂ : IsStochasticChannel T₂)
    (hn : 2 ≤ Fintype.card Q) {δ : ℝ} (hδ : ∀ q : Q, tvDist (T₁ q) (T₂ q) ≤ δ) :
    |causalPrimitives T₁ - causalPrimitives T₂| ≤
      (8 * Real.sqrt (2 * (Fintype.card Q : ℝ)) / Real.log (Fintype.card Q : ℝ)) *
        Real.sqrt δ := by
  have hn1 : 1 ≤ Fintype.card Q := by omega
  have hn_pos : (0 : ℝ) < (Fintype.card Q : ℝ) := by exact_mod_cast hn1
  have hlog_pos : 0 < Real.log (Fintype.card Q : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card Q by omega))
  have hdet : |determinism T₁ - determinism T₂| ≤
      (4 * Real.sqrt (2 * (Fintype.card Q : ℝ)) / Real.log (Fintype.card Q : ℝ)) * Real.sqrt δ := by
    have hmre : |meanRowEnt T₁ - meanRowEnt T₂| ≤ 4 * Real.sqrt (2 * (Fintype.card Q : ℝ)) * Real.sqrt δ := by
      have hdiff : meanRowEnt T₁ - meanRowEnt T₂ =
          (1 / (Fintype.card Q : ℝ)) * ∑ q : Q, (shannonEnt (T₁ q) - shannonEnt (T₂ q)) := by
        unfold meanRowEnt; rw [← mul_sub, ← Finset.sum_sub_distrib]
      rw [hdiff, abs_mul, abs_of_pos (one_div_pos.mpr hn_pos)]
      calc (1 / (Fintype.card Q : ℝ)) * |∑ q : Q, (shannonEnt (T₁ q) - shannonEnt (T₂ q))|
          ≤ (1 / (Fintype.card Q : ℝ)) * ∑ q : Q, |shannonEnt (T₁ q) - shannonEnt (T₂ q)| :=
            mul_le_mul_of_nonneg_left (Finset.abs_sum_le_sum_abs _ _) (by positivity)
        _ ≤ (1 / (Fintype.card Q : ℝ)) * ∑ _q : Q,
              (4 * Real.sqrt (2 * (Fintype.card Q : ℝ)) * Real.sqrt δ) :=
            mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun q _ =>
              (shannonEnt_continuity_tv (hT₁ q) (hT₂ q)).trans
                (mul_le_mul_of_nonneg_left (Real.sqrt_le_sqrt (hδ q)) (by positivity))) (by positivity)
        _ = 4 * Real.sqrt (2 * (Fintype.card Q : ℝ)) * Real.sqrt δ := by
            rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]; field_simp [hn_pos.ne']
    unfold determinism
    rw [show (1 - meanRowEnt T₁ / Real.log (Fintype.card Q : ℝ)) -
          (1 - meanRowEnt T₂ / Real.log (Fintype.card Q : ℝ)) =
        -(meanRowEnt T₁ - meanRowEnt T₂) / Real.log (Fintype.card Q : ℝ) by ring,
      abs_div, abs_neg, abs_of_pos hlog_pos, div_mul_eq_mul_div]
    exact div_le_div_of_nonneg_right hmre hlog_pos.le
  have hdeg : |degeneracy T₁ - degeneracy T₂| ≤
      (4 * Real.sqrt (2 * (Fintype.card Q : ℝ)) / Real.log (Fintype.card Q : ℝ)) * Real.sqrt δ := by
    have hme_ent : |shannonEnt (meanEffect T₁) - shannonEnt (meanEffect T₂)| ≤
        4 * Real.sqrt (2 * (Fintype.card Q : ℝ)) * Real.sqrt δ :=
      (shannonEnt_continuity_tv (meanEffect_isProbDist hT₁ hn1) (meanEffect_isProbDist hT₂ hn1)).trans
        (mul_le_mul_of_nonneg_left (Real.sqrt_le_sqrt (tvDist_meanEffect_le hn1 T₁ T₂ hδ)) (by positivity))
    unfold degeneracy
    rw [show (1 - shannonEnt (meanEffect T₁) / Real.log (Fintype.card Q : ℝ)) -
          (1 - shannonEnt (meanEffect T₂) / Real.log (Fintype.card Q : ℝ)) =
        -(shannonEnt (meanEffect T₁) - shannonEnt (meanEffect T₂)) / Real.log (Fintype.card Q : ℝ) by ring,
      abs_div, abs_neg, abs_of_pos hlog_pos, div_mul_eq_mul_div]
    exact div_le_div_of_nonneg_right hme_ent hlog_pos.le
  unfold causalPrimitives
  have htri : |(determinism T₁ - degeneracy T₁) - (determinism T₂ - degeneracy T₂)| ≤
      |determinism T₁ - determinism T₂| + |degeneracy T₁ - degeneracy T₂| := by
    rw [show (determinism T₁ - degeneracy T₁) - (determinism T₂ - degeneracy T₂) =
        (determinism T₁ - determinism T₂) + (-(degeneracy T₁ - degeneracy T₂)) by ring]
    exact (abs_add_le _ _).trans_eq (by rw [abs_neg])
  have hsum :
      (4 * Real.sqrt (2 * (Fintype.card Q : ℝ)) / Real.log (Fintype.card Q : ℝ)) * Real.sqrt δ +
      (4 * Real.sqrt (2 * (Fintype.card Q : ℝ)) / Real.log (Fintype.card Q : ℝ)) * Real.sqrt δ =
      (8 * Real.sqrt (2 * (Fintype.card Q : ℝ)) / Real.log (Fintype.card Q : ℝ)) * Real.sqrt δ := by ring
  linarith

def sectionKernel {S Q : Type*} [Fintype S] [DecidableEq Q]
    (π : S → Q) (T_micro : S → S → ℝ) (σ : Q → S) : Q → Q → ℝ :=
  fun q => channelComp T_micro (detGarbling π) (σ q)

def hoelMacroKernel {S Q : Type*} [Fintype S] [DecidableEq Q]
    (π : S → Q) (T_micro : S → S → ℝ) : Q → Q → ℝ :=
  hoelFiberAvg π (channelComp T_micro (detGarbling π))

/-- **Quantitative CE 2.0 Section-Mirage Law:**
`|CP(T_σ) - CP(T̄_Hoel)| ≤ (8 √(2 |Q|) / log |Q|) · √(lumpabilityDefect π K_macro)`. -/
theorem ce2_section_mirage_hoel_bound {S Q : Type*} [Fintype S] [Nonempty S] [Fintype Q]
    [DecidableEq Q] (π : S → Q) {T_micro : S → S → ℝ} (hTm : IsStochasticChannel T_micro)
    (σ : Q → S) (hσ : ∀ q : Q, π (σ q) = q) (hn : 2 ≤ Fintype.card Q) :
    |causalPrimitives (sectionKernel π T_micro σ) -
      causalPrimitives (hoelMacroKernel π T_micro)| ≤
      (8 * Real.sqrt (2 * (Fintype.card Q : ℝ)) / Real.log (Fintype.card Q : ℝ)) *
        Real.sqrt (lumpabilityDefect π (channelComp T_micro (detGarbling π))) := by
  have hsurj : Function.Surjective π := fun q => ⟨σ q, hσ q⟩
  have hsec : IsStochasticChannel (sectionKernel π T_micro σ) := fun q =>
    channelComp_isStochasticChannel hTm (detGarbling_isStochasticChannel π) (σ q)
  have hhoel : IsStochasticChannel (hoelMacroKernel π T_micro) :=
    hoelFiberAvg_isStochasticChannel hsurj
      (channelComp_isStochasticChannel hTm (detGarbling_isStochasticChannel π))
  refine causalPrimitives_tv_continuity hsec hhoel hn fun q => ?_
  have hle := hoelFiberAvg_tvDist_le_defect π (channelComp T_micro (detGarbling π)) (σ q)
  rwa [hσ q] at hle

/-- Exact section invariance under probabilistic lumpability (`mirage gap = 0`). -/
theorem ce2_section_invariance_of_lumpable {S Q : Type*} [Fintype S] [Nonempty S] [Fintype Q]
    [DecidableEq Q] (π : S → Q) {T_micro : S → S → ℝ} (hTm : IsStochasticChannel T_micro)
    (σ : Q → S) (hσ : ∀ q : Q, π (σ q) = q) (hn : 2 ≤ Fintype.card Q)
    (hlump : IsProbLumpable π (channelComp T_micro (detGarbling π))) :
    causalPrimitives (sectionKernel π T_micro σ) = causalPrimitives (hoelMacroKernel π T_micro) := by
  have hbound := ce2_section_mirage_hoel_bound π hTm σ hσ hn
  have hdef0 := (lumpabilityDefect_eq_zero_iff_isProbLumpable π
    (channelComp T_micro (detGarbling π))).mpr hlump
  rw [hdef0, Real.sqrt_zero, mul_zero] at hbound
  exact sub_eq_zero.mp (abs_nonpos_iff.mp hbound)

/-! ### Self-Contained Pure QIF `g`-Vulnerability & General-Channel Bayes Sufficiency `iff` -/

/-- Prior `g`-vulnerability `V_g(μ) = max_w ∑_x μ(x) g(w, x)`. -/
def priorGVuln {X W : Type*} [Fintype X] [Fintype W] [Nonempty W]
    (μ : X → ℝ) (g : W → X → ℝ) : ℝ :=
  (Finset.univ : Finset W).sup' Finset.univ_nonempty (fun w => ∑ x : X, μ x * g w x)

/-- Posterior `g`-vulnerability `V_g(μ, K) = ∑_y max_w ∑_x μ(x) K(x, y) g(w, x)` of a stochastic
channel `K : X → Y → ℝ` under prior `μ` and gain matrix `g : W → X → ℝ` (Alvim et al. 2020). -/
def postGVuln {X Y W : Type*} [Fintype X] [Fintype Y] [Fintype W] [Nonempty W]
    (μ : X → ℝ) (K : X → Y → ℝ) (g : W → X → ℝ) : ℝ :=
  ∑ y : Y, (Finset.univ : Finset W).sup' Finset.univ_nonempty (fun w => ∑ x : X, μ x * K x y * g w x)

/-- Standard Bayes identity gain matrix `g(w, x) = 1_{w = x}`. -/
def bayesGain {X : Type*} [DecidableEq X] (w x : X) : ℝ :=
  if w = x then 1 else 0

/-- Pure deterministic-observation QIF `g`-vulnerability `V_g(w, π)` of a partition map `π : H → T`:
`∑_{t ∈ im(π)} max_a ∑_{h : π h = t} w(h) g(a, h)`. -/
def gVulnerability {H T A : Type*} [Fintype H] [Fintype T] [DecidableEq T]
    [Fintype A] [Nonempty A] (w : H → ℝ) (g : A → H → ℝ) (π : H → T) : ℝ :=
  ∑ t ∈ Finset.univ.image π,
    (Finset.univ : Finset A).sup' Finset.univ_nonempty
      (fun a => ∑ h ∈ Finset.univ.filter (fun h' => π h' = t), w h * g a h)

/-- Deterministic-observation Bayes vulnerability `V_1(w, π) = gVulnerability w bayesGain π`. -/
def bayesVulnerability {H T : Type*} [Fintype H] [DecidableEq H] [Nonempty H]
    [Fintype T] [DecidableEq T] (w : H → ℝ) (π : H → T) : ℝ :=
  gVulnerability w bayesGain π

/-- Conditioning never decreases `g`-vulnerability: `V_g(μ) ≤ V_g(μ, K)`. -/
theorem priorGVuln_le_postGVuln {X Y W : Type*} [Fintype X] [Fintype Y] [Fintype W] [Nonempty W]
    (μ : X → ℝ) {K : X → Y → ℝ} (hK : IsStochasticChannel K) (g : W → X → ℝ) :
    priorGVuln μ g ≤ postGVuln μ K g := by
  unfold priorGVuln postGVuln
  rw [Finset.sup'_le_iff]; intro w _
  have hsum : ∑ x : X, μ x * g w x = ∑ y : Y, ∑ x : X, μ x * K x y * g w x := by
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun x _ => ?_
    have hfactor : ∑ y : Y, μ x * K x y * g w x = (μ x * g w x) * ∑ y : Y, K x y := by
      rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun _ _ => by ring
    rw [hfactor, (hK x).2, mul_one]
  rw [hsum]
  exact Finset.sum_le_sum fun y _ =>
    Finset.le_sup' (fun w' => ∑ x : X, μ x * K x y * g w' x) (Finset.mem_univ w)

/-- **Exact Stochastic Blackwell–QIF Data-Processing Inequality:**
`postGVuln μ (channelComp K G) g ≤ postGVuln μ K g` for every stochastic garbling `G`. -/
theorem blackwell_qif_data_processing {X Y Z W : Type*}
    [Fintype X] [Fintype Y] [Fintype Z] [Fintype W] [Nonempty W]
    (μ : X → ℝ) (K : X → Y → ℝ) {G : Y → Z → ℝ} (hG : IsStochasticChannel G) (g : W → X → ℝ) :
    postGVuln μ (channelComp K G) g ≤ postGVuln μ K g := by
  unfold postGVuln channelComp
  have hterm : ∀ z : Z,
      (Finset.univ : Finset W).sup' Finset.univ_nonempty
        (fun w => ∑ x : X, μ x * (∑ y : Y, K x y * G y z) * g w x) ≤
      ∑ y : Y, G y z *
        (Finset.univ : Finset W).sup' Finset.univ_nonempty
          (fun w => ∑ x : X, μ x * K x y * g w x) := fun z => by
    rw [Finset.sup'_le_iff]; intro w _
    have hrew : ∑ x : X, μ x * (∑ y : Y, K x y * G y z) * g w x =
        ∑ y : Y, G y z * ∑ x : X, μ x * K x y * g w x := by
      have h1 : ∀ x : X, μ x * (∑ y : Y, K x y * G y z) * g w x =
          ∑ y : Y, G y z * (μ x * K x y * g w x) := fun x => by
        rw [Finset.mul_sum, Finset.sum_mul]; exact Finset.sum_congr rfl fun _ _ => by ring
      rw [Finset.sum_congr rfl (fun x _ => h1 x), Finset.sum_comm]
      exact Finset.sum_congr rfl fun _ _ => (Finset.mul_sum _ _ _).symm
    rw [hrew]
    exact Finset.sum_le_sum fun y _ => mul_le_mul_of_nonneg_left
      (Finset.le_sup' (fun w' => ∑ x : X, μ x * K x y * g w' x) (Finset.mem_univ w)) ((hG y).1 z)
  calc ∑ z : Z, (Finset.univ : Finset W).sup' Finset.univ_nonempty
        (fun w => ∑ x : X, μ x * (∑ y : Y, K x y * G y z) * g w x)
      ≤ ∑ z : Z, ∑ y : Y, G y z *
          (Finset.univ : Finset W).sup' Finset.univ_nonempty
            (fun w => ∑ x : X, μ x * K x y * g w x) := Finset.sum_le_sum fun z _ => hterm z
    _ = ∑ y : Y, (∑ z : Z, G y z) *
          (Finset.univ : Finset W).sup' Finset.univ_nonempty
            (fun w => ∑ x : X, μ x * K x y * g w x) := by
        rw [Finset.sum_comm]; exact Finset.sum_congr rfl fun _ _ => (Finset.sum_mul _ _ _).symm
    _ = ∑ y : Y, (Finset.univ : Finset W).sup' Finset.univ_nonempty
          (fun w => ∑ x : X, μ x * K x y * g w x) :=
        Finset.sum_congr rfl fun y _ => by rw [(hG y).2, one_mul]

theorem postGVuln_detQuotient_le {X Y Z W : Type*}
    [Fintype X] [Fintype Y] [Fintype Z] [Fintype W] [Nonempty W] [DecidableEq Z]
    (μ : X → ℝ) (K : X → Y → ℝ) (π : Y → Z) (g : W → X → ℝ) :
    postGVuln μ (channelComp K (detGarbling π)) g ≤ postGVuln μ K g :=
  blackwell_qif_data_processing μ K (detGarbling_isStochasticChannel π) g

private theorem abs_sup'_sub_sup'_le {α : Type*} (S : Finset α) (hS : S.Nonempty)
    (f₁ f₂ : α → ℝ) (B : ℝ) (hB : ∀ a ∈ S, |f₁ a - f₂ a| ≤ B) :
    |S.sup' hS f₁ - S.sup' hS f₂| ≤ B := by
  rw [abs_le]
  refine ⟨?_, ?_⟩
  · have h2 : S.sup' hS f₂ ≤ S.sup' hS f₁ + B :=
      (Finset.sup'_le_iff _ _).mpr fun a ha => by
        linarith [Finset.le_sup' f₁ ha, (abs_le.mp (hB a ha)).1]
    linarith
  · have h1 : S.sup' hS f₁ ≤ S.sup' hS f₂ + B :=
      (Finset.sup'_le_iff _ _).mpr fun a ha => by
        linarith [Finset.le_sup' f₂ ha, (abs_le.mp (hB a ha)).2]
    linarith

/-- **Exact Channel TV Stability of Posterior `g`-Vulnerability:**
`|V_g(μ, K₁) - V_g(μ, K₂)| ≤ M_g · ∑_x μ(x) · (2 · TV(K₁(x), K₂(x)))`. -/
theorem postGVuln_tv_stability {X Y W : Type*}
    [Fintype X] [Fintype Y] [Fintype W] [Nonempty W]
    {μ : X → ℝ} (hμ : ∀ x : X, 0 ≤ μ x)
    (K₁ K₂ : X → Y → ℝ) (g : W → X → ℝ) {Mg : ℝ} (hMg : ∀ w x, |g w x| ≤ Mg) :
    |postGVuln μ K₁ g - postGVuln μ K₂ g| ≤
      Mg * ∑ x : X, μ x * (2 * tvDist (K₁ x) (K₂ x)) := by
  unfold postGVuln; rw [← Finset.sum_sub_distrib]
  have hterm : ∀ y : Y,
      |(Finset.univ : Finset W).sup' Finset.univ_nonempty (fun w => ∑ x : X, μ x * K₁ x y * g w x) -
       (Finset.univ : Finset W).sup' Finset.univ_nonempty (fun w => ∑ x : X, μ x * K₂ x y * g w x)| ≤
      ∑ x : X, μ x * |K₁ x y - K₂ x y| * Mg := fun y =>
    abs_sup'_sub_sup'_le Finset.univ Finset.univ_nonempty _ _ _ fun w _ => by
      rw [← Finset.sum_sub_distrib]
      calc |∑ x : X, (μ x * K₁ x y * g w x - μ x * K₂ x y * g w x)|
          ≤ ∑ x : X, |μ x * K₁ x y * g w x - μ x * K₂ x y * g w x| := Finset.abs_sum_le_sum_abs _ _
        _ = ∑ x : X, μ x * |K₁ x y - K₂ x y| * |g w x| := Finset.sum_congr rfl fun x _ => by
            rw [show μ x * K₁ x y * g w x - μ x * K₂ x y * g w x = μ x * (K₁ x y - K₂ x y) * g w x by ring,
              abs_mul, abs_mul, abs_of_nonneg (hμ x)]
        _ ≤ ∑ x : X, μ x * |K₁ x y - K₂ x y| * Mg :=
            Finset.sum_le_sum fun x _ => mul_le_mul_of_nonneg_left (hMg w x) (mul_nonneg (hμ x) (abs_nonneg _))
  calc |∑ y : Y, ((Finset.univ : Finset W).sup' Finset.univ_nonempty (fun w => ∑ x : X, μ x * K₁ x y * g w x) -
        (Finset.univ : Finset W).sup' Finset.univ_nonempty (fun w => ∑ x : X, μ x * K₂ x y * g w x))|
      ≤ ∑ y : Y, |(Finset.univ : Finset W).sup' Finset.univ_nonempty (fun w => ∑ x : X, μ x * K₁ x y * g w x) -
        (Finset.univ : Finset W).sup' Finset.univ_nonempty (fun w => ∑ x : X, μ x * K₂ x y * g w x)| :=
        Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ y : Y, ∑ x : X, μ x * |K₁ x y - K₂ x y| * Mg := Finset.sum_le_sum fun y _ => hterm y
    _ = Mg * ∑ x : X, μ x * (2 * tvDist (K₁ x) (K₂ x)) := by
        rw [Finset.sum_comm, Finset.mul_sum]
        refine Finset.sum_congr rfl fun x _ => ?_
        unfold tvDist
        rw [show 2 * ((1 / 2 : ℝ) * ∑ y : Y, |K₁ x y - K₂ x y|) = ∑ y : Y, |K₁ x y - K₂ x y| by ring,
          Finset.mul_sum, Finset.mul_sum]
        exact Finset.sum_congr rfl fun _ _ => by ring

theorem postGVuln_tv_stability_uniform {X Y W : Type*}
    [Fintype X] [Fintype Y] [Fintype W] [Nonempty W]
    {μ : X → ℝ} (hμ : IsProbDist μ) (K₁ K₂ : X → Y → ℝ) (g : W → X → ℝ) {Mg δ : ℝ}
    (hMg0 : 0 ≤ Mg) (hMg : ∀ w x, |g w x| ≤ Mg) (hδ : ∀ x : X, tvDist (K₁ x) (K₂ x) ≤ δ) :
    |postGVuln μ K₁ g - postGVuln μ K₂ g| ≤ 2 * Mg * δ := by
  have hst := postGVuln_tv_stability hμ.1 K₁ K₂ g hMg
  have hsum : ∑ x : X, μ x * (2 * tvDist (K₁ x) (K₂ x)) ≤ 2 * δ :=
    calc ∑ x : X, μ x * (2 * tvDist (K₁ x) (K₂ x))
        ≤ ∑ x : X, μ x * (2 * δ) :=
          Finset.sum_le_sum fun x _ => mul_le_mul_of_nonneg_left (by linarith [hδ x]) (hμ.1 x)
      _ = (∑ x : X, μ x) * (2 * δ) := (Finset.sum_mul _ _ _).symm
      _ = 2 * δ := by rw [hμ.2, one_mul]
  linarith [mul_le_mul_of_nonneg_left hsum hMg0]

/-- **Exact Unification of Deterministic and Stochastic QIF `g`-Vulnerability:**
`gVulnerability w g π = postGVuln w (detGarbling π) g` unconditionally. -/
theorem gVulnerability_eq_postGVuln_detGarbling
    {H T A : Type*} [Fintype H] [Fintype T] [DecidableEq T] [Fintype A] [Nonempty A]
    (w : H → ℝ) (g : A → H → ℝ) (π : H → T) :
    gVulnerability w g π = postGVuln w (detGarbling π) g := by
  unfold gVulnerability postGVuln
  have hinner : ∀ (t : T) (a : A),
      (∑ h ∈ Finset.univ.filter (fun h' => π h' = t), w h * g a h) =
        ∑ h : H, w h * detGarbling π h t * g a h := fun t a => by
    rw [Finset.sum_filter]
    exact Finset.sum_congr rfl fun h _ => by unfold detGarbling; split_ifs <;> ring
  have hzero_out : ∀ t : T, t ∉ Finset.univ.image π →
      Finset.univ.sup' Finset.univ_nonempty
        (fun a : A => ∑ h : H, w h * detGarbling π h t * g a h) = 0 := fun t ht => by
    have hfun : (fun a : A => ∑ h : H, w h * detGarbling π h t * g a h) = fun _ => 0 :=
      funext fun a => Finset.sum_eq_zero fun h _ => by
        have hne : π h ≠ t := fun heq => ht (Finset.mem_image.mpr ⟨h, Finset.mem_univ h, heq⟩)
        simp [detGarbling, hne]
    rw [hfun]
    exact le_antisymm (Finset.sup'_le _ _ fun _ _ => le_rfl)
      (Finset.le_sup' (fun _ : A => (0 : ℝ)) (Finset.mem_univ (Classical.arbitrary A)))
  rw [← Finset.sum_subset (Finset.subset_univ (Finset.univ.image π)) (fun t _ ht => hzero_out t ht)]
  exact Finset.sum_congr rfl fun t _ => congrArg _ (funext fun a => hinner t a)

theorem bayesVulnerability_eq_postGVuln_bayesGain
    {H T : Type*} [Fintype H] [DecidableEq H] [Nonempty H] [Fintype T] [DecidableEq T]
    (w : H → ℝ) (π : H → T) :
    bayesVulnerability w π = postGVuln w (detGarbling π) bayesGain :=
  gVulnerability_eq_postGVuln_detGarbling w bayesGain π

/-- Every partition refinement `∀ h₁ h₂, π h₁ = π h₂ → R h₁ = R h₂` factors `detGarbling R` as a
deterministic garbling of `detGarbling π`. -/
theorem detGarbling_factor_of_partition_refinement
    {H T V : Type*} [Fintype T] [DecidableEq T] [DecidableEq V] [Nonempty V]
    {R : H → V} {π : H → T} (href : ∀ h₁ h₂ : H, π h₁ = π h₂ → R h₁ = R h₂) :
    ∃ f : T → V, detGarbling R = channelComp (detGarbling π) (detGarbling f) := by
  classical
  refine ⟨fun t => if h : ∃ h₀ : H, π h₀ = t then R (Classical.choose h) else Classical.arbitrary V, ?_⟩
  funext h v; unfold channelComp detGarbling
  have hsum : (∑ t : T, (if π h = t then (1 : ℝ) else 0) *
      (if (if ht : ∃ h₀ : H, π h₀ = t then R (Classical.choose ht) else Classical.arbitrary V) = v
        then 1 else 0)) =
      if (if ht : ∃ h₀ : H, π h₀ = π h then R (Classical.choose ht) else Classical.arbitrary V) = v
        then 1 else 0 := by
    simp only [ite_mul, one_mul, zero_mul]
    rw [Finset.sum_eq_single (π h)]
    · simp
    · intro t _ hne; simp [Ne.symm hne]
    · intro hnot; exact absurd (Finset.mem_univ (π h)) hnot
  rw [hsum]
  have hex : ∃ h₀ : H, π h₀ = π h := ⟨h, rfl⟩
  simp only [hex, ↓reduceDIte]
  rw [href h (Classical.choose hex) (Classical.choose_spec hex).symm]

/-- **General-Channel QIF Garbling Sufficiency (`↔`):**
Post-processing `K` by stochastic garbling `G` incurs zero `g`-vulnerability loss if and only if
every garbled output `z` admits a single optimal action `w*` simultaneously maximizing posterior
expected gain over all `y` with `G y z > 0`. -/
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
      rw [Finset.mul_sum, Finset.sum_mul]; exact Finset.sum_congr rfl fun _ _ => by ring
    rw [Finset.sum_congr rfl (fun x _ => h1 x), Finset.sum_comm]
    exact Finset.sum_congr rfl fun _ _ => (Finset.mul_sum _ _ _).symm
  have hpost_rhs : postGVuln μ K g = ∑ z : Z, ∑ y : Y, G y z * M y := by
    unfold postGVuln; rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun y _ => by rw [← Finset.sum_mul, (hG y).2, one_mul]
  have hz_le : ∀ z : Z,
      (Finset.univ : Finset W).sup' Finset.univ_nonempty (fun w => ∑ y : Y, G y z * S w y) ≤
        ∑ y : Y, G y z * M y := fun z =>
    (Finset.sup'_le_iff _ _).mpr fun w _ => Finset.sum_le_sum fun y _ =>
      mul_le_mul_of_nonneg_left (Finset.le_sup' (fun w' => S w' y) (Finset.mem_univ w)) ((hG y).1 z)
  have hpost_lhs : postGVuln μ (channelComp K G) g =
      ∑ z : Z, (Finset.univ : Finset W).sup' Finset.univ_nonempty
        (fun w => ∑ y : Y, G y z * S w y) :=
    Finset.sum_congr rfl fun z _ => congrArg _ (funext fun w => hscore_rew z w)
  constructor
  · intro hEq z; rw [hpost_lhs, hpost_rhs] at hEq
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
      mul_le_mul_of_nonneg_left (Finset.le_sup' (fun w' => S w' y') (Finset.mem_univ wStar)) ((hG y').1 z)
    have hy_sum0 : ∑ y' : Y, (G y' z * M y' - G y' z * S wStar y') = 0 := by
      rw [Finset.sum_sub_distrib, ← hz_eq, hwStar, sub_self]
    have hall_y := (Finset.sum_eq_zero_iff_of_nonneg fun y' _ => sub_nonneg.mpr (hterm_le y')).mp hy_sum0
    have hMy : S wStar y = M y := mul_left_cancel₀ hy_pos.ne' (sub_eq_zero.mp (hall_y y (Finset.mem_univ y))).symm
    change S w y ≤ S wStar y; rw [hMy]; exact Finset.le_sup' (fun w' => S w' y) (Finset.mem_univ w)
  · intro hcommon; rw [hpost_lhs, hpost_rhs]
    refine Finset.sum_congr rfl fun z _ => le_antisymm (hz_le z) ?_
    obtain ⟨wStar, hwStar⟩ := hcommon z
    have hterm_eq : ∀ y : Y, G y z * M y = G y z * S wStar y := fun y => by
      rcases eq_or_lt_of_le ((hG y).1 z) with h0 | hpos
      · rw [← h0, zero_mul, zero_mul]
      · congr 1
        exact le_antisymm ((Finset.sup'_le_iff _ _).mpr fun w _ => hwStar y hpos w)
          (Finset.le_sup' (fun w' => S w' y) (Finset.mem_univ wStar))
    rw [Finset.sum_congr rfl (fun y _ => hterm_eq y)]
    exact Finset.le_sup' (fun w : W => ∑ y : Y, G y z * S w y) (Finset.mem_univ wStar)

private theorem sum_bayesGain_eq {X Y : Type*} [Fintype X] [DecidableEq X]
    (μ : X → ℝ) (K : X → Y → ℝ) (w : X) (y : Y) :
    (∑ x : X, μ x * K x y * bayesGain w x) = μ w * K w y := by
  unfold bayesGain
  rw [Finset.sum_eq_single w]
  · simp
  · intro x _ hxw; simp [Ne.symm hxw]
  · intro hnot; exact absurd (Finset.mem_univ w) hnot

/-- **Exact General-Channel Bayes QIF Sufficiency (`↔`):**
Posterior Bayes vulnerability is preserved under `G` iff every output `z` shares a common MAP
secret `w*` across `{y | G y z > 0}`. -/
theorem postGVuln_bayes_garbling_eq_iff_common_map
    {X Y Z : Type*} [Fintype X] [DecidableEq X] [Nonempty X] [Fintype Y] [Fintype Z]
    (μ : X → ℝ) (K : X → Y → ℝ) {G : Y → Z → ℝ} (hG : IsStochasticChannel G) :
    postGVuln μ (channelComp K G) bayesGain = postGVuln μ K bayesGain ↔
      ∀ z : Z, ∃ wStar : X, ∀ y : Y, 0 < G y z → ∀ w : X,
        μ w * K w y ≤ μ wStar * K wStar y := by
  rw [postGVuln_garbling_eq_iff_common_action μ K hG bayesGain]; simp_rw [sum_bayesGain_eq]

theorem postGVuln_bayes_detQuotient_eq_iff_common_map
    {X Y Z : Type*} [Fintype X] [DecidableEq X] [Nonempty X]
    [Fintype Y] [Fintype Z] [DecidableEq Z]
    (μ : X → ℝ) (K : X → Y → ℝ) (π : Y → Z) :
    postGVuln μ (channelComp K (detGarbling π)) bayesGain = postGVuln μ K bayesGain ↔
      ∀ z : Z, ∃ wStar : X, ∀ y : Y, π y = z → ∀ w : X,
        μ w * K w y ≤ μ wStar * K wStar y := by
  rw [postGVuln_bayes_garbling_eq_iff_common_map μ K (detGarbling_isStochasticChannel π)]
  have hpos_iff : ∀ (y : Y) (z : Z), 0 < detGarbling π y z ↔ π y = z := fun y z => by
    unfold detGarbling; split_ifs with h
    · exact ⟨fun _ => h, fun _ => by norm_num⟩
    · exact ⟨fun hlt => by linarith, fun heq => absurd heq h⟩
  simp_rw [hpos_iff]

/-- Explicit noisy binary-secret channel whose outputs `0, 1` have non-proportional posteriors
(`2:1` vs. `3:1`) yet share MAP secret `true`, contrasting with conflicting-MAP merges. -/
def noisyMergeChannel (x : Bool) (y : Fin 3) : ℝ :=
  if x then (if y = 0 then 1 / 2 else if y = 1 then 3 / 10 else 1 / 5)
  else (if y = 0 then 1 / 4 else if y = 1 then 1 / 10 else 13 / 20)

theorem noisyMergeChannel_isStochasticChannel : IsStochasticChannel noisyMergeChannel := fun x =>
  ⟨fun y => by cases x <;> fin_cases y <;> simp [noisyMergeChannel] <;> norm_num,
   by cases x <;> rw [Fin.sum_univ_three] <;> simp [noisyMergeChannel] <;> norm_num⟩

theorem noisyMerge_zero_vs_strict_bayes_loss :
    noisyMergeChannel true 0 * noisyMergeChannel false 1 ≠
      noisyMergeChannel false 0 * noisyMergeChannel true 1 ∧
    postGVuln (fun _ : Bool => (1 : ℝ) / 2)
      (channelComp noisyMergeChannel (detGarbling (fun y : Fin 3 => decide (y.val < 2))))
      bayesGain =
      postGVuln (fun _ : Bool => (1 : ℝ) / 2) noisyMergeChannel bayesGain ∧
    postGVuln (fun _ : Bool => (1 : ℝ) / 2)
      (channelComp noisyMergeChannel (detGarbling (fun y : Fin 3 => decide (y.val = 0))))
      bayesGain <
      postGVuln (fun _ : Bool => (1 : ℝ) / 2) noisyMergeChannel bayesGain := by
  refine ⟨by norm_num [noisyMergeChannel], ?_, ?_⟩
  · rw [postGVuln_bayes_detQuotient_eq_iff_common_map]; intro z; cases z
    · refine ⟨false, fun y hy w => ?_⟩
      fin_cases y
      · simp at hy
      · simp at hy
      · cases w <;> norm_num [noisyMergeChannel]
    · refine ⟨true, fun y hy w => ?_⟩
      fin_cases y
      · cases w <;> norm_num [noisyMergeChannel]
      · cases w <;> norm_num [noisyMergeChannel]
      · simp at hy
  · refine lt_of_le_of_ne (postGVuln_detQuotient_le _ _ _ _) fun hEq => ?_
    obtain ⟨wStar, hwStar⟩ := (postGVuln_bayes_detQuotient_eq_iff_common_map _ _ _).mp hEq false
    cases wStar
    · have h1 := hwStar 1 (by decide) true; simp [noisyMergeChannel] at h1; norm_num at h1
    · have h2 := hwStar 2 (by decide) false; simp [noisyMergeChannel] at h2; norm_num at h2

end ApproximateLumpabilityAndPureQIF

/-! ## Part III: Multiscale Causal Emergence of Chain-of-Thought & Epiphenomenality Dichotomy -/

section MultiscaleCoTEmergence

/-- Uniform-intervention mean effect for a rectangular stochastic channel `K : X → Y → ℝ`. -/
def rectMeanEffect {X Y : Type*} [Fintype X] (K : X → Y → ℝ) (y : Y) : ℝ :=
  (1 / (Fintype.card X : ℝ)) * ∑ x : X, K x y

/-- Uniform average conditional row entropy for a rectangular stochastic channel. -/
def rectMeanRowEnt {X Y : Type*} [Fintype X] [Fintype Y] (K : X → Y → ℝ) : ℝ :=
  (1 / (Fintype.card X : ℝ)) * ∑ x : X, shannonEnt (K x)

/-- Size-free CE 2.0 Determinism for a rectangular channel `K : X → Y → ℝ`. -/
def rectDet {X Y : Type*} [Fintype X] [Fintype Y] (K : X → Y → ℝ) : ℝ :=
  1 - rectMeanRowEnt K / Real.log (Fintype.card Y : ℝ)

/-- Size-free CE 2.0 Degeneracy for a rectangular channel `K : X → Y → ℝ`. -/
def rectDeg {X Y : Type*} [Fintype X] [Fintype Y] (K : X → Y → ℝ) : ℝ :=
  1 - shannonEnt (rectMeanEffect K) / Real.log (Fintype.card Y : ℝ)

/-- Size-free CE 2.0 Causal Primitives `CP(K) = Det(K) - Deg(K)` for a rectangular channel. -/
def rectCP {X Y : Type*} [Fintype X] [Fintype Y] (K : X → Y → ℝ) : ℝ :=
  rectDet K - rectDeg K

/-- Kullback–Leibler divergence `D_KL(p ‖ m) = ∑_a p(a) log(p(a) / m(a))`. -/
def klDiv {A : Type*} [Fintype A] (p m : A → ℝ) : ℝ :=
  ∑ a : A, p a * Real.log (p a / m a)

theorem rectCP_eq_causalPrimitives {X : Type*} [Fintype X] (T : X → X → ℝ) :
    rectDet T = determinism T ∧ rectDeg T = degeneracy T ∧ rectCP T = causalPrimitives T :=
  ⟨rfl, rfl, rfl⟩

theorem rectMeanEffect_isProbDist {X Y : Type*} [Fintype X] [Fintype Y] {K : X → Y → ℝ}
    (hK : IsStochasticChannel K) (hX : 1 ≤ Fintype.card X) :
    IsProbDist (rectMeanEffect K) := by
  have hX_pos : (0 : ℝ) < (Fintype.card X : ℝ) := by exact_mod_cast hX
  refine ⟨fun y => mul_nonneg (by positivity) (Finset.sum_nonneg fun x _ => (hK x).1 y), ?_⟩
  unfold rectMeanEffect
  rw [← Finset.mul_sum, Finset.sum_comm, Finset.sum_congr rfl (fun x _ => (hK x).2),
    Finset.sum_const, Finset.card_univ, nsmul_eq_mul, mul_one]
  field_simp [hX_pos.ne']

theorem rectMeanRowEnt_le_shannonEnt_rectMeanEffect {X Y : Type*} [Fintype X] [Fintype Y]
    {K : X → Y → ℝ} (hK : IsStochasticChannel K) (hX : 1 ≤ Fintype.card X) :
    rectMeanRowEnt K ≤ shannonEnt (rectMeanEffect K) := by
  have hX_pos : (0 : ℝ) < (Fintype.card X : ℝ) := by exact_mod_cast hX
  have hme := rectMeanEffect_isProbDist hK hX
  have hrow : ∀ x : X,
      ∑ y : Y, K x y * Real.log (rectMeanEffect K y) ≤ ∑ y : Y, K x y * Real.log (K x y) := fun x => by
    have hpt : ∀ y : Y,
        K x y * (Real.log (rectMeanEffect K y) - Real.log (K x y)) ≤ rectMeanEffect K y - K x y := fun y => by
      rcases eq_or_lt_of_le ((hK x).1 y) with h0 | hpos
      · rw [← h0]; simp [hme.1 y]
      · have hme_pos : 0 < rectMeanEffect K y := mul_pos (by positivity) <|
          lt_of_lt_of_le hpos (Finset.single_le_sum (fun x' _ => (hK x').1 y) (Finset.mem_univ x))
        have hlog := Real.log_le_sub_one_of_pos (div_pos hme_pos hpos)
        rw [Real.log_div hme_pos.ne' hpos.ne'] at hlog
        have hmul := mul_le_mul_of_nonneg_left hlog hpos.le
        have hrhs : K x y * (rectMeanEffect K y / K x y - 1) = rectMeanEffect K y - K x y := by
          field_simp [hpos.ne']
        linarith
    have hsum := Finset.sum_le_sum fun y (_ : y ∈ Finset.univ) => hpt y
    have hlhs : ∑ y : Y, K x y * (Real.log (rectMeanEffect K y) - Real.log (K x y)) =
        (∑ y : Y, K x y * Real.log (rectMeanEffect K y)) - ∑ y : Y, K x y * Real.log (K x y) := by
      rw [← Finset.sum_sub_distrib]; exact Finset.sum_congr rfl fun _ _ => by ring
    have hrhs : ∑ y : Y, (rectMeanEffect K y - K x y) = 0 := by
      rw [Finset.sum_sub_distrib, hme.2, (hK x).2, sub_self]
    linarith
  have havg : (1 / (Fintype.card X : ℝ)) * ∑ x : X, ∑ y : Y, K x y * Real.log (rectMeanEffect K y) ≤
      (1 / (Fintype.card X : ℝ)) * ∑ x : X, ∑ y : Y, K x y * Real.log (K x y) :=
    mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun x _ => hrow x) (by positivity)
  have hlhs_eq : (1 / (Fintype.card X : ℝ)) * ∑ x : X, ∑ y : Y, K x y * Real.log (rectMeanEffect K y) =
      -shannonEnt (rectMeanEffect K) := by
    unfold shannonEnt rectMeanEffect
    rw [Finset.sum_comm, Finset.mul_sum, neg_neg]
    exact Finset.sum_congr rfl fun _ _ => by rw [← Finset.sum_mul]; ring
  have hrhs_eq : (1 / (Fintype.card X : ℝ)) * ∑ x : X, ∑ y : Y, K x y * Real.log (K x y) =
      -rectMeanRowEnt K := by
    unfold rectMeanRowEnt shannonEnt; simp only [Finset.sum_neg_distrib]; ring
  linarith

theorem rectCP_eq_mi_div_log {X Y : Type*} [Fintype X] [Fintype Y] (K : X → Y → ℝ) :
    rectCP K = (shannonEnt (rectMeanEffect K) - rectMeanRowEnt K) / Real.log (Fintype.card Y : ℝ) := by
  unfold rectCP rectDet rectDeg; ring

theorem rectCP_mem_Icc {X Y : Type*} [Fintype X] [Fintype Y] {K : X → Y → ℝ}
    (hK : IsStochasticChannel K) (hX : 1 ≤ Fintype.card X) (hY : 2 ≤ Fintype.card Y) :
    (0 ≤ rectDet K ∧ rectDet K ≤ 1) ∧
    (0 ≤ rectDeg K ∧ rectDeg K ≤ 1) ∧
    (0 ≤ rectCP K ∧ rectCP K ≤ 1) := by
  have hX_pos : (0 : ℝ) < (Fintype.card X : ℝ) := by exact_mod_cast hX
  have hY1 : 1 ≤ Fintype.card Y := by omega
  have hlogY : 0 < Real.log (Fintype.card Y : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card Y by omega))
  have hmre0 : 0 ≤ rectMeanRowEnt K :=
    mul_nonneg (by positivity) (Finset.sum_nonneg fun x _ => shannonEnt_nonneg (hK x))
  have hmre_le : rectMeanRowEnt K ≤ Real.log (Fintype.card Y : ℝ) := by
    unfold rectMeanRowEnt
    have hsum : ∑ x : X, shannonEnt (K x) ≤ (Fintype.card X : ℝ) * Real.log (Fintype.card Y : ℝ) :=
      calc ∑ x : X, shannonEnt (K x)
          ≤ ∑ _x : X, Real.log (Fintype.card Y : ℝ) :=
            Finset.sum_le_sum fun x _ => shannonEnt_le_log_card (hK x) hY1
        _ = (Fintype.card X : ℝ) * Real.log (Fintype.card Y : ℝ) := by simp
    have hmul := mul_le_mul_of_nonneg_left hsum (by positivity : (0 : ℝ) ≤ 1 / (Fintype.card X : ℝ))
    have heq : (1 / (Fintype.card X : ℝ)) * ((Fintype.card X : ℝ) * Real.log (Fintype.card Y : ℝ)) =
        Real.log (Fintype.card Y : ℝ) := by field_simp [hX_pos.ne']
    linarith
  have hme := rectMeanEffect_isProbDist hK hX
  have hdet : 0 ≤ rectDet K ∧ rectDet K ≤ 1 := by
    unfold rectDet
    exact ⟨by linarith [(div_le_one hlogY).mpr hmre_le], by linarith [div_nonneg hmre0 hlogY.le]⟩
  have hdeg : 0 ≤ rectDeg K ∧ rectDeg K ≤ 1 := by
    unfold rectDeg
    exact ⟨by linarith [(div_le_one hlogY).mpr (shannonEnt_le_log_card hme hY1)],
      by linarith [div_nonneg (shannonEnt_nonneg hme) hlogY.le]⟩
  have hcp0 : 0 ≤ rectCP K := by
    rw [rectCP_eq_mi_div_log]
    exact div_nonneg (by linarith [rectMeanRowEnt_le_shannonEnt_rectMeanEffect hK hX]) hlogY.le
  exact ⟨hdet, hdeg, ⟨hcp0, by unfold rectCP; linarith⟩⟩

private lemma sub_one_sub_log_ge_sq_div_two_of_le_one {t : ℝ} (ht0 : 0 < t) (ht1 : t ≤ 1) :
    (t - 1) ^ 2 / 2 ≤ t - 1 - Real.log t := by
  let f : ℝ → ℝ := fun s => s - 1 - Real.log s - (s - 1) ^ 2 / 2
  have hcont : ContinuousOn f (Set.Icc t 1) := fun s hs =>
    (((continuousAt_id.sub continuousAt_const).sub (Real.continuousAt_log (lt_of_lt_of_le ht0 hs.1).ne')).sub
      (((continuousAt_id.sub continuousAt_const).pow 2).div_const 2)).continuousWithinAt
  have hderiv : ∀ s ∈ Set.Ioo t 1, HasDerivAt f (1 - 1 / s - (s - 1)) s := fun s hs => by
    have h1 : HasDerivAt (fun x : ℝ => x - 1) 1 s := (hasDerivAt_id s).sub_const 1
    have h2 : HasDerivAt Real.log s⁻¹ s := Real.hasDerivAt_log (lt_trans ht0 hs.1).ne'
    have h3 : HasDerivAt (fun x : ℝ => (x - 1) ^ 2 / 2) (s - 1) s := by
      have hp : HasDerivAt (fun x : ℝ => (x - 1) ^ 2) (2 * (s - 1) ^ 1 * 1) s :=
        ((hasDerivAt_id s).sub_const 1).pow 2
      have hd := hp.div_const 2
      rwa [show (2 * (s - 1) ^ 1 * 1) / 2 = s - 1 by ring] at hd
    have hcomb : HasDerivAt (fun x : ℝ => (x - 1) - Real.log x - (x - 1) ^ 2 / 2) (1 - s⁻¹ - (s - 1)) s :=
      (h1.sub h2).sub h3
    simpa only [f, one_div] using hcomb
  have hanti : AntitoneOn f (Set.Icc t 1) := by
    refine antitoneOn_of_deriv_nonpos (convex_Icc t 1) hcont
      (fun s hs => by rw [interior_Icc] at hs; exact (hderiv s hs).differentiableAt.differentiableWithinAt) ?_
    intro s hs; rw [interior_Icc] at hs
    have hs_pos : 0 < s := lt_trans ht0 hs.1
    rw [(hderiv s hs).deriv, show 1 - 1 / s - (s - 1) = -((s - 1) ^ 2) / s by field_simp [hs_pos.ne']; ring]
    exact div_nonpos_of_nonpos_of_nonneg (neg_nonpos.mpr (sq_nonneg _)) hs_pos.le
  have hle : f 1 ≤ f t := hanti ⟨le_rfl, ht1⟩ ⟨ht1, le_rfl⟩ ht1
  simp only [f, sub_self, Real.log_one, zero_pow two_ne_zero, zero_div] at hle; linarith

private lemma sub_one_sub_log_ge_sq_div_two_mul_of_one_le {t : ℝ} (ht1 : 1 ≤ t) :
    (t - 1) ^ 2 / (2 * t) ≤ t - 1 - Real.log t := by
  let g : ℝ → ℝ := fun s => s / 2 - s⁻¹ / 2 - Real.log s
  have hcont : ContinuousOn g (Set.Icc 1 t) := fun s hs =>
    have hs_pos : 0 < s := lt_of_lt_of_le zero_lt_one hs.1
    (((continuousAt_id.div_const 2).sub ((continuousAt_id.inv₀ hs_pos.ne').div_const 2)).sub
      (Real.continuousAt_log hs_pos.ne')).continuousWithinAt
  have hderiv : ∀ s ∈ Set.Ioo 1 t, HasDerivAt g (1 / 2 + 1 / (2 * s ^ 2) - 1 / s) s := fun s hs => by
    have hs_pos : 0 < s := lt_trans zero_lt_one hs.1
    have h1 : HasDerivAt (fun x : ℝ => x / 2) (1 / 2) s := (hasDerivAt_id s).div_const 2
    have h2 : HasDerivAt (fun x : ℝ => x⁻¹ / 2) (-(1 / (2 * s ^ 2))) s := by
      have hinv := (hasDerivAt_inv hs_pos.ne').div_const 2
      rwa [show -(s ^ 2)⁻¹ / 2 = -(1 / (2 * s ^ 2)) by field_simp [hs_pos.ne']] at hinv
    have h3 : HasDerivAt Real.log (1 / s) s := by simpa [one_div] using Real.hasDerivAt_log hs_pos.ne'
    have hcomb : HasDerivAt (fun x : ℝ => x / 2 - x⁻¹ / 2 - Real.log x) (1 / 2 - -(1 / (2 * s ^ 2)) - 1 / s) s :=
      (h1.sub h2).sub h3
    simpa only [g, sub_neg_eq_add] using hcomb
  have hmono : MonotoneOn g (Set.Icc 1 t) := by
    refine monotoneOn_of_deriv_nonneg (convex_Icc 1 t) hcont
      (fun s hs => by rw [interior_Icc] at hs; exact (hderiv s hs).differentiableAt.differentiableWithinAt) ?_
    intro s hs; rw [interior_Icc] at hs
    have hs_pos : 0 < s := lt_trans zero_lt_one hs.1
    rw [(hderiv s hs).deriv, show 1 / 2 + 1 / (2 * s ^ 2) - 1 / s = (s - 1) ^ 2 / (2 * s ^ 2) by
      field_simp [hs_pos.ne']; ring]; positivity
  have hle : g 1 ≤ g t := hmono ⟨le_rfl, ht1⟩ ⟨ht1, le_rfl⟩ ht1
  have ht_pos : 0 < t := lt_of_lt_of_le zero_lt_one ht1
  have hg1 : g 1 = 0 := by norm_num [g]
  have hgt : g t = t - 1 - Real.log t - (t - 1) ^ 2 / (2 * t) := by dsimp only [g]; field_simp [ht_pos.ne']; ring
  linarith

/-- **Dimension-Free Elementary Pinsker Inequality:**
`(tvDist p m)^2 ≤ klDiv p m` whenever `supp(p) ⊆ supp(m)`. -/
theorem tvDist_sq_le_klDiv {A : Type*} [Fintype A] {p m : A → ℝ}
    (hp : IsProbDist p) (hm : IsProbDist m) (hsupp : ∀ a : A, 0 < p a → 0 < m a) :
    (tvDist p m) ^ 2 ≤ klDiv p m := by
  let φ : A → ℝ := fun a => p a * Real.log (p a / m a) + m a - p a
  have hpt : ∀ a : A, 0 ≤ φ a ∧ (p a - m a) ^ 2 ≤ 2 * max (p a) (m a) * φ a := fun a => by
    rcases eq_or_lt_of_le (hp.1 a) with h0 | hp_pos
    · rw [show φ a = m a by simp [φ, ← h0], show max (p a) (m a) = m a by rw [← h0, max_eq_right (hm.1 a)], ← h0]
      exact ⟨hm.1 a, by nlinarith [hm.1 a]⟩
    · have hm_pos : 0 < m a := hsupp a hp_pos
      let t : ℝ := m a / p a
      have hφ_eq : φ a = p a * (t - 1 - Real.log t) := by
        dsimp only [φ, t]
        rw [Real.log_div hp_pos.ne' hm_pos.ne', Real.log_div hm_pos.ne' hp_pos.ne']
        field_simp [hp_pos.ne']; ring
      rcases le_total (m a) (p a) with hmp | hpm
      · have hineq := sub_one_sub_log_ge_sq_div_two_of_le_one (div_pos hm_pos hp_pos) ((div_le_one hp_pos).mpr hmp)
        rw [max_eq_left hmp, hφ_eq]
        refine ⟨mul_nonneg hp_pos.le (le_trans (by positivity) hineq), ?_⟩
        have hmul := mul_le_mul_of_nonneg_left hineq (by positivity : 0 ≤ 2 * p a ^ 2)
        have hlhs : 2 * p a ^ 2 * ((t - 1) ^ 2 / 2) = (p a - m a) ^ 2 := by
          dsimp only [t]; field_simp [hp_pos.ne']; ring
        linarith
      · have hineq := sub_one_sub_log_ge_sq_div_two_mul_of_one_le ((one_le_div hp_pos).mpr hpm)
        rw [max_eq_right hpm, hφ_eq]
        refine ⟨mul_nonneg hp_pos.le (le_trans (by positivity) hineq), ?_⟩
        have hmul := mul_le_mul_of_nonneg_left hineq (by positivity : 0 ≤ 2 * m a * p a)
        have hlhs : 2 * m a * p a * ((t - 1) ^ 2 / (2 * t)) = (p a - m a) ^ 2 := by
          dsimp only [t]; field_simp [hp_pos.ne', hm_pos.ne']; ring
        linarith
  have hsum_φ : ∑ a : A, φ a = klDiv p m := by
    unfold klDiv; dsimp only [φ]; rw [Finset.sum_sub_distrib, Finset.sum_add_distrib, hm.2, hp.2]; ring
  have hkl0 : 0 ≤ klDiv p m := hsum_φ ▸ Finset.sum_nonneg fun a _ => (hpt a).1
  have hsum_abs : ∑ a : A, |p a - m a| ≤
      ∑ a : A, Real.sqrt (2 * max (p a) (m a)) * Real.sqrt (φ a) :=
    Finset.sum_le_sum fun a _ => by
      have hmax0 : 0 ≤ max (p a) (m a) := le_trans (hp.1 a) (le_max_left _ _)
      rw [← Real.sqrt_mul (by positivity)]
      exact (Real.le_sqrt (abs_nonneg _) (mul_nonneg (by positivity) (hpt a).1)).mpr
        (by rw [sq_abs]; exact (hpt a).2)
  have hsq1 : ∑ a : A, (Real.sqrt (2 * max (p a) (m a))) ^ 2 ≤ 4 :=
    calc ∑ a : A, (Real.sqrt (2 * max (p a) (m a))) ^ 2
        = ∑ a : A, 2 * max (p a) (m a) :=
          Finset.sum_congr rfl fun a _ => Real.sq_sqrt (by have := le_trans (hp.1 a) (le_max_left _ (m a)); positivity)
      _ ≤ ∑ a : A, 2 * (p a + m a) := Finset.sum_le_sum fun a _ => by
          have : max (p a) (m a) ≤ p a + m a := max_le (by linarith [hm.1 a]) (by linarith [hp.1 a]); linarith
      _ = 2 * ((∑ a : A, p a) + ∑ a : A, m a) := by rw [← Finset.mul_sum, Finset.sum_add_distrib]
      _ = 4 := by rw [hp.2, hm.2]; norm_num
  have hsq2 : ∑ a : A, (Real.sqrt (φ a)) ^ 2 = klDiv p m :=
    hsum_φ ▸ Finset.sum_congr rfl fun a _ => Real.sq_sqrt (hpt a).1
  have hsq_sum : (∑ a : A, |p a - m a|) ^ 2 ≤ 4 * klDiv p m :=
    calc (∑ a : A, |p a - m a|) ^ 2
        ≤ (∑ a : A, Real.sqrt (2 * max (p a) (m a)) * Real.sqrt (φ a)) ^ 2 :=
          pow_le_pow_left₀ (Finset.sum_nonneg fun _ _ => abs_nonneg _) hsum_abs 2
      _ ≤ (∑ a : A, (Real.sqrt (2 * max (p a) (m a))) ^ 2) * ∑ a : A, (Real.sqrt (φ a)) ^ 2 :=
          Finset.sum_mul_sq_le_sq_mul_sq _ _ _
      _ = (∑ a : A, (Real.sqrt (2 * max (p a) (m a))) ^ 2) * klDiv p m := by rw [hsq2]
      _ ≤ 4 * klDiv p m := mul_le_mul_of_nonneg_right hsq1 hkl0
  have htv_eq : ∑ a : A, |p a - m a| = 2 * tvDist p m := by unfold tvDist; ring
  rw [htv_eq] at hsq_sum; nlinarith

/-! ### Stochastic Chain-of-Thought Channels & Epiphenomenality Dichotomy -/

/-- Marginalized CoT answer channel `P(a | p) = ∑_c q(p, c) * ans(p, c, a)`. -/
def cotMarginal {P C A : Type*} [Fintype C]
    (q : P → C → ℝ) (ans : P × C → A → ℝ) (p : P) (a : A) : ℝ :=
  ∑ c : C, q p c * ans (p, c) a

/-- Epiphenomenal CoT predicate: every supported scratchpad yields the exact same answer distribution
as the prompt-only marginal `cotMarginal q ans p`. -/
def IsEpiphenomenalCoT {P C A : Type*} [Fintype C]
    (q : P → C → ℝ) (ans : P × C → A → ℝ) : Prop :=
  ∀ (p : P) (c : C), 0 < q p c → ∀ a : A, ans (p, c) a = cotMarginal q ans p a

/-- Conditional scratchpad-to-answer mutual information `I(C; A | P = p)`. -/
def cotCondMI {P C A : Type*} [Fintype C] [Fintype A]
    (q : P → C → ℝ) (ans : P × C → A → ℝ) (p : P) : ℝ :=
  ∑ c : C, q p c * ∑ a : A, ans (p, c) a * Real.log (ans (p, c) a / cotMarginal q ans p a)

theorem cotMarginal_isStochasticChannel {P C A : Type*} [Fintype C] [Fintype A]
    {q : P → C → ℝ} {ans : P × C → A → ℝ}
    (hq : IsStochasticChannel q) (hans : IsStochasticChannel ans) :
    IsStochasticChannel (cotMarginal q ans) := fun p =>
  ⟨fun a => Finset.sum_nonneg fun c _ => mul_nonneg ((hq p).1 c) ((hans (p, c)).1 a), by
    unfold cotMarginal
    rw [Finset.sum_comm, Finset.sum_congr rfl fun c _ => by rw [← Finset.mul_sum, (hans (p, c)).2, mul_one],
      (hq p).2]⟩

theorem epiphenomenal_iff_support_lumpable {P C A : Type*} [Fintype C]
    {q : P → C → ℝ} (hq : IsStochasticChannel q) (ans : P × C → A → ℝ) :
    IsEpiphenomenalCoT q ans ↔
      ∀ (p : P) (c₁ c₂ : C), 0 < q p c₁ → 0 < q p c₂ → ∀ a : A, ans (p, c₁) a = ans (p, c₂) a := by
  refine ⟨fun hepi p c₁ c₂ h1 h2 a => by rw [hepi p c₁ h1 a, hepi p c₂ h2 a], fun hconst p c₀ hc₀ a => ?_⟩
  unfold cotMarginal
  have hterm : ∀ c : C, q p c * ans (p, c) a = q p c * ans (p, c₀) a := fun c =>
    (lt_or_eq_of_le ((hq p).1 c)).elim
      (fun hpos => by rw [hconst p c c₀ hpos hc₀ a])
      (fun hzero => by rw [← hzero, zero_mul, zero_mul])
  rw [Finset.sum_congr rfl (fun c _ => hterm c), ← Finset.sum_mul, (hq p).2, one_mul]

/-- Global epiphenomenality across all scratchpad generators iff erasure dynamical lumpability. -/
theorem globally_epiphenomenal_iff_erasure_lumpable {P C A : Type*} [Fintype C] [DecidableEq C]
    (ans : P × C → A → ℝ) :
    (IsProbLumpable (Prod.fst : P × C → P) ans ↔
      ∀ q : P → C → ℝ, IsStochasticChannel q → IsEpiphenomenalCoT q ans) ∧
    (IsProbLumpable (Prod.fst : P × C → P) ans ↔
      ∃ ansBar : P → A → ℝ, ∀ (p : P) (c : C) (a : A), ans (p, c) a = ansBar p a) := by
  refine ⟨⟨fun hlump q hq => (epiphenomenal_iff_support_lumpable hq ans).mpr fun p c₁ c₂ _ _ a =>
      hlump (p, c₁) (p, c₂) rfl a, fun hall s₁ s₂ hfst a => ?_⟩, ?_⟩
  · rcases s₁ with ⟨p, c₁⟩; rcases s₂ with ⟨p₂, c₂⟩; dsimp only at hfst; subst hfst
    by_cases hceq : c₁ = c₂
    · subst hceq; rfl
    · let q : P → C → ℝ := fun _ c =>
        if c = c₁ then (1 / 2 : ℝ) else if c = c₂ then (1 / 2 : ℝ) else 0
      have hq : IsStochasticChannel q := fun _ =>
        ⟨fun c => by dsimp only [q]; split_ifs <;> norm_num, by
          dsimp only [q]
          rw [← Finset.sum_subset (Finset.subset_univ ({c₁, c₂} : Finset C)) fun c _ hc => by
            simp only [Finset.mem_insert, Finset.mem_singleton, not_or] at hc; simp [hc.1, hc.2],
            Finset.sum_pair hceq]
          simp [Ne.symm hceq]; norm_num⟩
      exact (epiphenomenal_iff_support_lumpable hq ans).mp (hall q hq) p c₁ c₂
        (by simp [q]) (by simp [q, Ne.symm hceq]) a
  · rw [lumpable_iff_continuation_factors]
    exact ⟨fun ⟨ansBar, hfac⟩ => ⟨ansBar, fun p c a => hfac (p, c) a⟩,
      fun ⟨ansBar, hfac⟩ => ⟨ansBar, fun pc a => hfac pc.1 pc.2 a⟩⟩

theorem epiphenomenal_zero_erasure_tv_and_qif_gain
    {P C A W : Type*} [Fintype P] [Fintype C] [Fintype A] [Fintype W] [Nonempty W]
    {q : P → C → ℝ} (hq : IsStochasticChannel q)
    {ans : P × C → A → ℝ} (hlump : IsProbLumpable (Prod.fst : P × C → P) ans) :
    (∀ p c, tvDist (ans (p, c)) (cotMarginal q ans p) = 0) ∧
    (∀ (μ : P × C → ℝ) (g : W → (P × C) → ℝ),
      postGVuln μ ans g = postGVuln μ (fun pc => cotMarginal q ans pc.1) g) := by
  have heq_all : ∀ p c a, ans (p, c) a = cotMarginal q ans p a := fun p c a => by
    unfold cotMarginal
    rw [Finset.sum_congr rfl (fun c' _ => by rw [hlump (p, c') (p, c) rfl a]),
      ← Finset.sum_mul, (hq p).2, one_mul]
  refine ⟨fun p c => by rw [show ans (p, c) = cotMarginal q ans p from funext (heq_all p c), tvDist_self],
    fun μ g => Finset.sum_congr rfl fun a _ => congrArg _ (funext fun w =>
      Finset.sum_congr rfl fun pc _ => by rw [heq_all pc.1 pc.2 a])⟩

theorem epiphenomenal_zero_cond_mi {P C A : Type*} [Fintype C] [Fintype A]
    {q : P → C → ℝ} (hq : IsStochasticChannel q)
    {ans : P × C → A → ℝ} (hepi : IsEpiphenomenalCoT q ans) (p : P) :
    cotCondMI q ans p = 0 := by
  unfold cotCondMI
  refine Finset.sum_eq_zero fun c _ => ?_
  rcases lt_or_eq_of_le ((hq p).1 c) with hpos | hzero
  · rw [Finset.sum_eq_zero fun a _ => by
      rw [hepi p c hpos a]
      by_cases h0 : cotMarginal q ans p a = 0
      · rw [h0, zero_mul]
      · rw [div_self h0, Real.log_one, mul_zero], mul_zero]
  · rw [← hzero, zero_mul]

theorem causally_faithful_cot_erasure_tv_floor {P C A : Type*} [Fintype A]
    (ans : P × C → A → ℝ) (p : P) (c₁ c₂ : C) {δ : ℝ}
    (hδpos : 0 < δ) (hδ : δ ≤ tvDist (ans (p, c₁)) (ans (p, c₂))) :
    ¬ IsProbLumpable (Prod.fst : P × C → P) ans ∧
    ∀ ansBar : P → A → ℝ,
      (1 / 2 : ℝ) * δ ≤ max (tvDist (ans (p, c₁)) (ansBar p)) (tvDist (ans (p, c₂)) (ansBar p)) :=
  ⟨fun hlump => by
    rw [show ans (p, c₁) = ans (p, c₂) from funext fun a => hlump (p, c₁) (p, c₂) rfl a,
      tvDist_self] at hδ; linarith,
   fun ansBar => by
    linarith [non_lumpable_forces_positive_tv_loss (Prod.fst : P × C → P) ans ansBar
      (s₁ := (p, c₁)) (s₂ := (p, c₂)) rfl]⟩

/-- Prompt-only (scratchpad-erased) CE 2.0 Causal Primitives `CP_prompt(q, ans)`. -/
def cotPromptCP {P C A : Type*} [Fintype P] [Fintype C] [Fintype A]
    (q : P → C → ℝ) (ans : P × C → A → ℝ) : ℝ :=
  rectCP (cotMarginal q ans)

/-- Uniform-prompt expected conditional answer entropy `H(A | P, C)`. -/
def cotFullCondEnt {P C A : Type*} [Fintype P] [Fintype C] [Fintype A]
    (q : P → C → ℝ) (ans : P × C → A → ℝ) : ℝ :=
  (1 / (Fintype.card P : ℝ)) * ∑ p : P, ∑ c : C, q p c * shannonEnt (ans (p, c))

/-- Full `(Prompt, CoT)` CE 2.0 Determinism. -/
def cotFullDet {P C A : Type*} [Fintype P] [Fintype C] [Fintype A]
    (q : P → C → ℝ) (ans : P × C → A → ℝ) : ℝ :=
  1 - cotFullCondEnt q ans / Real.log (Fintype.card A : ℝ)

/-- Full `(Prompt, CoT)` CE 2.0 Causal Primitives `Det_full - Deg_prompt`. -/
def cotFullCP {P C A : Type*} [Fintype P] [Fintype C] [Fintype A]
    (q : P → C → ℝ) (ans : P × C → A → ℝ) : ℝ :=
  cotFullDet q ans - rectDeg (cotMarginal q ans)

/-- Incremental CE 2.0 causal emergence contributed by the CoT scratchpad: `CP_full - CP_prompt`. -/
def cotDeltaCP {P C A : Type*} [Fintype P] [Fintype C] [Fintype A]
    (q : P → C → ℝ) (ans : P × C → A → ℝ) : ℝ :=
  cotFullCP q ans - cotPromptCP q ans

/-- 3-Scale CoT Causal Path profile `[0, cotPromptCP, cotFullCP]`. -/
def cotScaleCP {P C A : Type*} [Fintype P] [Fintype C] [Fintype A]
    (q : P → C → ℝ) (ans : P × C → A → ℝ) : Fin 3 → ℝ :=
  ![0, cotPromptCP q ans, cotFullCP q ans]

theorem cotCondMI_eq_ent_gap {P C A : Type*} [Fintype C] [Fintype A]
    {q : P → C → ℝ} (hq : IsStochasticChannel q)
    {ans : P × C → A → ℝ} (hans : IsStochasticChannel ans) (p : P) :
    shannonEnt (cotMarginal q ans p) - ∑ c : C, q p c * shannonEnt (ans (p, c)) =
      cotCondMI q ans p := by
  unfold shannonEnt cotCondMI
  have h1 : -(∑ a : A, cotMarginal q ans p a * Real.log (cotMarginal q ans p a)) =
      ∑ c : C, q p c * ∑ a : A, -(ans (p, c) a * Real.log (cotMarginal q ans p a)) := by
    have hrew : ∑ a : A, cotMarginal q ans p a * Real.log (cotMarginal q ans p a) =
        ∑ c : C, q p c * ∑ a : A, ans (p, c) a * Real.log (cotMarginal q ans p a) := by
      unfold cotMarginal
      calc ∑ a : A, (∑ c : C, q p c * ans (p, c) a) * Real.log (∑ c : C, q p c * ans (p, c) a)
          = ∑ a : A, ∑ c : C, q p c * (ans (p, c) a * Real.log (∑ c' : C, q p c' * ans (p, c') a)) :=
            Finset.sum_congr rfl fun a _ => by rw [Finset.sum_mul]; exact Finset.sum_congr rfl fun _ _ => by ring
        _ = ∑ c : C, ∑ a : A, q p c * (ans (p, c) a * Real.log (∑ c' : C, q p c' * ans (p, c') a)) :=
            Finset.sum_comm
        _ = ∑ c : C, q p c * ∑ a : A, ans (p, c) a * Real.log (∑ c' : C, q p c' * ans (p, c') a) :=
            Finset.sum_congr rfl fun _ _ => (Finset.mul_sum _ _ _).symm
    rw [hrew, ← Finset.sum_neg_distrib]
    exact Finset.sum_congr rfl fun _ _ => by rw [Finset.sum_neg_distrib, mul_neg]
  have h2 : -(∑ c : C, q p c * -(∑ a : A, ans (p, c) a * Real.log (ans (p, c) a))) =
      ∑ c : C, q p c * ∑ a : A, ans (p, c) a * Real.log (ans (p, c) a) := by simp [mul_neg]
  rw [sub_eq_add_neg, h1, h2, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun c _ => ?_
  rw [← mul_add, ← Finset.sum_add_distrib]
  rcases eq_or_lt_of_le ((hq p).1 c) with hq0 | hq_pos
  · rw [← hq0, zero_mul, zero_mul]
  · congr 1; refine Finset.sum_congr rfl fun a _ => ?_
    rcases eq_or_lt_of_le ((hans (p, c)).1 a) with ha0 | ha_pos
    · rw [← ha0]; ring
    · have hm_pos : 0 < cotMarginal q ans p a := lt_of_lt_of_le (mul_pos hq_pos ha_pos) <|
        Finset.single_le_sum (fun c' _ => mul_nonneg ((hq p).1 c') ((hans (p, c')).1 a)) (Finset.mem_univ c)
      rw [Real.log_div ha_pos.ne' hm_pos.ne']; ring

/-- **Exact CoT CE 2.0 Gain Identity:** `cotDeltaCP q ans = avg_p I(C; A | P = p) / log |A|`. -/
theorem cotDeltaCP_eq_avg_cotCondMI_div_log {P C A : Type*} [Fintype P] [Fintype C] [Fintype A]
    {q : P → C → ℝ} (hq : IsStochasticChannel q)
    {ans : P × C → A → ℝ} (hans : IsStochasticChannel ans) :
    cotDeltaCP q ans =
      ((1 / (Fintype.card P : ℝ)) * ∑ p : P, cotCondMI q ans p) / Real.log (Fintype.card A : ℝ) := by
  have hsub : cotDeltaCP q ans =
      (rectMeanRowEnt (cotMarginal q ans) - cotFullCondEnt q ans) / Real.log (Fintype.card A : ℝ) := by
    unfold cotDeltaCP cotFullCP cotFullDet cotPromptCP rectCP rectDet; ring
  rw [hsub]; congr 1; unfold rectMeanRowEnt cotFullCondEnt
  rw [← mul_sub, ← Finset.sum_sub_distrib]
  exact congrArg _ (Finset.sum_congr rfl fun p _ => cotCondMI_eq_ent_gap hq hans p)

/-- **Dimension-Free Pinsker Lower Bound on `cotDeltaCP`:** -/
theorem cotDeltaCP_ge_pinsker_tv_sq {P C A : Type*} [Fintype P] [Fintype C] [Fintype A]
    {q : P → C → ℝ} (hq : IsStochasticChannel q)
    {ans : P × C → A → ℝ} (hans : IsStochasticChannel ans)
    (hP : 1 ≤ Fintype.card P) (hA : 2 ≤ Fintype.card A) :
    ((1 / (Fintype.card P : ℝ)) *
      ∑ p : P, ∑ c : C, q p c * (tvDist (ans (p, c)) (cotMarginal q ans p)) ^ 2) /
        Real.log (Fintype.card A : ℝ) ≤
      cotDeltaCP q ans := by
  have hP_pos : (0 : ℝ) < (Fintype.card P : ℝ) := by exact_mod_cast hP
  have hlogA : 0 < Real.log (Fintype.card A : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card A by omega))
  have hmarg := cotMarginal_isStochasticChannel hq hans
  rw [cotDeltaCP_eq_avg_cotCondMI_div_log hq hans]
  refine div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun p _ => ?_) (by positivity)) hlogA.le
  refine Finset.sum_le_sum fun c _ => ?_
  rcases eq_or_lt_of_le ((hq p).1 c) with h0 | hc_pos
  · rw [← h0, zero_mul, zero_mul]
  · refine mul_le_mul_of_nonneg_left (tvDist_sq_le_klDiv (hans (p, c)) (hmarg p) fun a ha => ?_) hc_pos.le
    exact lt_of_lt_of_le (mul_pos hc_pos ha) <|
      Finset.single_le_sum (fun c' _ => mul_nonneg ((hq p).1 c') ((hans (p, c')).1 a)) (Finset.mem_univ c)

theorem cotDeltaCP_mem_Icc {P C A : Type*} [Fintype P] [Fintype C] [Fintype A]
    {q : P → C → ℝ} (hq : IsStochasticChannel q)
    {ans : P × C → A → ℝ} (hans : IsStochasticChannel ans)
    (hP : 1 ≤ Fintype.card P) (hA : 2 ≤ Fintype.card A) :
    (0 ≤ cotDeltaCP q ans ∧ cotDeltaCP q ans ≤ 1) ∧
    (0 ≤ cotFullCP q ans ∧ cotFullCP q ans ≤ 1) ∧
    cotPromptCP q ans ≤ cotFullCP q ans := by
  have hP_pos : (0 : ℝ) < (Fintype.card P : ℝ) := by exact_mod_cast hP
  have hlogA : 0 < Real.log (Fintype.card A : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card A by omega))
  have hprompt := rectCP_mem_Icc (cotMarginal_isStochasticChannel hq hans) hP hA
  have hd0 : 0 ≤ cotDeltaCP q ans := le_trans
    (div_nonneg (mul_nonneg (by positivity) (Finset.sum_nonneg fun p _ =>
      Finset.sum_nonneg fun c _ => mul_nonneg ((hq p).1 c) (sq_nonneg _))) hlogA.le)
    (cotDeltaCP_ge_pinsker_tv_sq hq hans hP hA)
  have hfull_ent_nn : 0 ≤ cotFullCondEnt q ans :=
    mul_nonneg (by positivity) (Finset.sum_nonneg fun p _ => Finset.sum_nonneg fun c _ =>
      mul_nonneg ((hq p).1 c) (shannonEnt_nonneg (hans (p, c))))
  have hfull_le : cotFullCP q ans ≤ 1 := by
    unfold cotFullCP cotFullDet; linarith [div_nonneg hfull_ent_nn hlogA.le, hprompt.2.1.1]
  have hprompt_le_full : cotPromptCP q ans ≤ cotFullCP q ans := by unfold cotDeltaCP at hd0; linarith
  exact ⟨⟨hd0, by unfold cotDeltaCP cotPromptCP; linarith [hprompt.2.2.1]⟩,
    ⟨le_trans hprompt.2.2.1 hprompt_le_full, hfull_le⟩, hprompt_le_full⟩

/-- **Exact Zero-Emergence Characterization of Epiphenomenal CoT (`IsEpiphenomenalCoT ↔ cotDeltaCP = 0`):** -/
theorem epiphenomenal_iff_cotDeltaCP_zero {P C A : Type*} [Fintype P] [Fintype C] [Fintype A]
    {q : P → C → ℝ} (hq : IsStochasticChannel q)
    {ans : P × C → A → ℝ} (hans : IsStochasticChannel ans)
    (hP : 1 ≤ Fintype.card P) (hA : 2 ≤ Fintype.card A) :
    (IsEpiphenomenalCoT q ans ↔ cotDeltaCP q ans = 0) ∧
    (IsEpiphenomenalCoT q ans ↔
      (cotDeltaCP q ans = 0 ∧
        ∀ (p : P) (c : C), 0 < q p c → tvDist (ans (p, c)) (cotMarginal q ans p) = 0)) := by
  have hP_pos : (0 : ℝ) < (Fintype.card P : ℝ) := by exact_mod_cast hP
  have hlogA : 0 < Real.log (Fintype.card A : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card A by omega))
  have hmain : IsEpiphenomenalCoT q ans ↔ cotDeltaCP q ans = 0 := by
    constructor
    · intro hepi
      rw [cotDeltaCP_eq_avg_cotCondMI_div_log hq hans,
        Finset.sum_eq_zero fun p _ => epiphenomenal_zero_cond_mi hq hepi p, mul_zero, zero_div]
    · intro hzero p c hc_pos a
      have hpin := cotDeltaCP_ge_pinsker_tv_sq hq hans hP hA; rw [hzero] at hpin
      have hsum_le : ∑ p' : P, ∑ c' : C, q p' c' * (tvDist (ans (p', c')) (cotMarginal q ans p')) ^ 2 ≤ 0 := by
        have hmul := mul_le_mul_of_nonneg_right hpin hlogA.le
        rw [div_mul_cancel₀ _ hlogA.ne', zero_mul] at hmul; nlinarith [one_div_pos.mpr hP_pos]
      have hterm_nn : ∀ p' : P, 0 ≤ ∑ c' : C, q p' c' * (tvDist (ans (p', c')) (cotMarginal q ans p')) ^ 2 :=
        fun p' => Finset.sum_nonneg fun c' _ => mul_nonneg ((hq p').1 c') (sq_nonneg _)
      have hsum_eq0 := le_antisymm hsum_le (Finset.sum_nonneg fun p' _ => hterm_nn p')
      have hp_eq0 := (Finset.sum_eq_zero_iff_of_nonneg fun p' _ => hterm_nn p').mp hsum_eq0 p (Finset.mem_univ p)
      have hc_eq0 := (Finset.sum_eq_zero_iff_of_nonneg fun c' _ =>
        mul_nonneg ((hq p).1 c') (sq_nonneg _)).mp hp_eq0 c (Finset.mem_univ c)
      have htv0 : tvDist (ans (p, c)) (cotMarginal q ans p) = 0 :=
        sq_eq_zero_iff.mp ((mul_eq_zero.mp hc_eq0).resolve_left hc_pos.ne')
      exact congrFun ((tvDist_eq_zero_iff _ _).mp htv0) a
  exact ⟨hmain, ⟨fun hepi => ⟨hmain.mp hepi, fun p c hc => by rw [funext (hepi p c hc), tvDist_self]⟩,
    fun ⟨hz, _⟩ => hmain.mpr hz⟩⟩

/-- **Global Erasure Lumpability iff Universal Zero CoT Causal Emergence (`∀ q, cotDeltaCP q ans = 0`):** -/
theorem erasure_lumpable_iff_forall_cotDeltaCP_zero
    {P C A W : Type*} [Fintype P] [Fintype C] [Fintype A] [Fintype W] [DecidableEq C] [Nonempty W]
    {ans : P × C → A → ℝ} (hans : IsStochasticChannel ans)
    (hP : 1 ≤ Fintype.card P) (hA : 2 ≤ Fintype.card A) :
    (IsProbLumpable (Prod.fst : P × C → P) ans ↔
      ∀ q : P → C → ℝ, IsStochasticChannel q → cotDeltaCP q ans = 0) ∧
    (IsProbLumpable (Prod.fst : P × C → P) ans →
      ∀ q : P → C → ℝ, IsStochasticChannel q →
        cotDeltaCP q ans = 0 ∧
        (∀ p c, tvDist (ans (p, c)) (cotMarginal q ans p) = 0) ∧
        (∀ (μ : P × C → ℝ) (g : W → (P × C) → ℝ),
          postGVuln μ ans g = postGVuln μ (fun pc => cotMarginal q ans pc.1) g)) := by
  have hiff : IsProbLumpable (Prod.fst : P × C → P) ans ↔
      ∀ q : P → C → ℝ, IsStochasticChannel q → cotDeltaCP q ans = 0 := by
    rw [(globally_epiphenomenal_iff_erasure_lumpable ans).1]
    exact ⟨fun hall q hq => (epiphenomenal_iff_cotDeltaCP_zero hq hans hP hA).1.mp (hall q hq),
      fun hall q hq => (epiphenomenal_iff_cotDeltaCP_zero hq hans hP hA).1.mpr (hall q hq)⟩
  refine ⟨hiff, fun hlump q hq => ?_⟩
  have hqif := epiphenomenal_zero_erasure_tv_and_qif_gain (W := W) hq hlump
  exact ⟨hiff.mp hlump q hq, hqif.1, hqif.2⟩

theorem epiphenomenal_collapses_cot_emergent_complexity
    {P C A : Type*} [Fintype P] [Fintype C] [Fintype A]
    {q : P → C → ℝ} (hq : IsStochasticChannel q)
    {ans : P × C → A → ℝ} (hans : IsStochasticChannel ans)
    (hP : 1 ≤ Fintype.card P) (hA : 2 ≤ Fintype.card A)
    (hepi : IsEpiphenomenalCoT q ans) (hpos : 0 < cotPromptCP q ans) :
    let w : Fin 2 → ℝ := ![cotPromptCP q ans / cotFullCP q ans, cotDeltaCP q ans / cotFullCP q ans]
    IsProbDist w ∧ w 0 = 1 ∧ w 1 = 0 ∧ emergentComplexity 1 w = 0 := by
  intro w
  have hd0 : cotDeltaCP q ans = 0 := (epiphenomenal_iff_cotDeltaCP_zero hq hans hP hA).1.mp hepi
  have hfull_eq : cotFullCP q ans = cotPromptCP q ans := by unfold cotDeltaCP at hd0; linarith
  have hw0 : w 0 = 1 := by simp [w, hfull_eq, div_self hpos.ne']
  have hw1 : w 1 = 0 := by simp [w, hd0]
  have hw_dirac : w = fun i : Fin 2 => if i = 0 then (1 : ℝ) else 0 := by
    funext i; fin_cases i <;> simp [hw0, hw1]
  refine ⟨⟨fun i => by fin_cases i <;> simp [hw0, hw1], by rw [Fin.sum_univ_two, hw0, hw1]; norm_num⟩,
    hw0, hw1, by rw [hw_dirac]; exact emergentComplexity_single_scale_zero (0 : Fin 2)⟩

/-- **Quantitative Faithfulness-to-CE 2.0 Lower Bound:**
Two supported scratchpads differing by `≥ δ > 0` in TV force `cotDeltaCP ≥ min(q₁, q₂) δ² / (4 |P| log |A|) > 0`. -/
theorem cotDeltaCP_lower_bound_of_faithful_pair
    {P C A : Type*} [Fintype P] [Fintype C] [Fintype A]
    {q : P → C → ℝ} (hq : IsStochasticChannel q)
    {ans : P × C → A → ℝ} (hans : IsStochasticChannel ans)
    (hP : 1 ≤ Fintype.card P) (hA : 2 ≤ Fintype.card A)
    (p : P) (c₁ c₂ : C) {δ : ℝ}
    (hc1 : 0 < q p c₁) (hc2 : 0 < q p c₂) (hδpos : 0 < δ)
    (hδ : δ ≤ tvDist (ans (p, c₁)) (ans (p, c₂))) :
    ¬ IsProbLumpable (Prod.fst : P × C → P) ans ∧
    ¬ IsEpiphenomenalCoT q ans ∧
    (∀ ansBar : P → A → ℝ,
      (1 / 2 : ℝ) * δ ≤
        max (tvDist (ans (p, c₁)) (ansBar p)) (tvDist (ans (p, c₂)) (ansBar p))) ∧
    (min (q p c₁) (q p c₂) * δ ^ 2) / (4 * (Fintype.card P : ℝ) * Real.log (Fintype.card A : ℝ)) ≤
      cotDeltaCP q ans ∧
    0 < cotDeltaCP q ans := by
  have hP_pos : (0 : ℝ) < (Fintype.card P : ℝ) := by exact_mod_cast hP
  have hlogA : 0 < Real.log (Fintype.card A : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card A by omega))
  have hfloor := causally_faithful_cot_erasure_tv_floor ans p c₁ c₂ hδpos hδ
  have hinner : min (q p c₁) (q p c₂) * (δ ^ 2 / 4) ≤
      ∑ c : C, q p c * (tvDist (ans (p, c)) (cotMarginal q ans p)) ^ 2 := by
    have hstep : ∀ c : C, min (q p c₁) (q p c₂) ≤ q p c →
        (1 / 2 : ℝ) * δ ≤ tvDist (ans (p, c)) (cotMarginal q ans p) →
        min (q p c₁) (q p c₂) * (δ ^ 2 / 4) ≤
          ∑ c' : C, q p c' * (tvDist (ans (p, c')) (cotMarginal q ans p)) ^ 2 := fun c hmin htv =>
      le_trans (mul_le_mul hmin (by have := pow_le_pow_left₀ (by positivity) htv 2; linarith)
        (by positivity) ((hq p).1 c))
        (Finset.single_le_sum (fun c' _ => mul_nonneg ((hq p).1 c') (sq_nonneg _)) (Finset.mem_univ c))
    rcases le_max_iff.mp (hfloor.2 (cotMarginal q ans)) with h1 | h2
    · exact hstep c₁ (min_le_left _ _) h1
    · exact hstep c₂ (min_le_right _ _) h2
  have houter : min (q p c₁) (q p c₂) * (δ ^ 2 / 4) ≤
      ∑ p' : P, ∑ c : C, q p' c * (tvDist (ans (p', c)) (cotMarginal q ans p')) ^ 2 :=
    le_trans hinner (Finset.single_le_sum
      (f := fun p' => ∑ c : C, q p' c * (tvDist (ans (p', c)) (cotMarginal q ans p')) ^ 2)
      (fun p' _ => Finset.sum_nonneg fun c _ => mul_nonneg ((hq p').1 c) (sq_nonneg _))
      (Finset.mem_univ p))
  have hlb : (min (q p c₁) (q p c₂) * δ ^ 2) / (4 * (Fintype.card P : ℝ) * Real.log (Fintype.card A : ℝ)) ≤
      cotDeltaCP q ans := by
    rw [show (min (q p c₁) (q p c₂) * δ ^ 2) / (4 * (Fintype.card P : ℝ) * Real.log (Fintype.card A : ℝ)) =
      ((1 / (Fintype.card P : ℝ)) * (min (q p c₁) (q p c₂) * (δ ^ 2 / 4))) / Real.log (Fintype.card A : ℝ) by ring]
    exact le_trans (div_le_div_of_nonneg_right
      (mul_le_mul_of_nonneg_left houter (one_div_nonneg.mpr hP_pos.le)) hlogA.le)
      (cotDeltaCP_ge_pinsker_tv_sq hq hans hP hA)
  have hpos : 0 < cotDeltaCP q ans := lt_of_lt_of_le
    (div_pos (mul_pos (lt_min hc1 hc2) (sq_pos_of_pos hδpos)) (by positivity)) hlb
  exact ⟨hfloor.1, fun hepi => ne_of_gt hpos ((epiphenomenal_iff_cotDeltaCP_zero hq hans hP hA).1.mp hepi),
    hfloor.2, hlb, hpos⟩

/-- **Sharp Faithful vs. Epiphenomenal CoT CE 2.0 Separation Witness:**
Two CoT systems with identical prompt-only marginal channel (`cotPromptCP = 1/2`), where faithful
CoT attains `cotDeltaCP = 1/2`, `EC = log 2`, and `≥ 1/2` erasure TV floor while the epiphenomenal
twin has `cotDeltaCP = 0` and `EC = 0`. -/
theorem faithful_vs_epiphenomenal_cot_ce2_separation :
    let q : Bool → Bool → ℝ := fun _ _ => (1 : ℝ) / 2
    let ansFaith : Bool × Bool → Fin 4 → ℝ := fun pc a =>
      if a.val = (if pc.1 then 2 else 0) + (if pc.2 then 1 else 0) then 1 else 0
    let ansEpi : Bool × Bool → Fin 4 → ℝ := fun pc a => cotMarginal q ansFaith pc.1 a
    let wFaith : Fin 2 → ℝ :=
      ![cotPromptCP q ansFaith / cotFullCP q ansFaith,
        cotDeltaCP q ansFaith / cotFullCP q ansFaith]
    let wEpi : Fin 2 → ℝ :=
      ![cotPromptCP q ansEpi / cotFullCP q ansEpi,
        cotDeltaCP q ansEpi / cotFullCP q ansEpi]
    IsStochasticChannel q ∧ IsStochasticChannel ansFaith ∧ IsStochasticChannel ansEpi ∧
    (∀ p a, cotMarginal q ansFaith p a = cotMarginal q ansEpi p a) ∧
    cotPromptCP q ansFaith = (1 : ℝ) / 2 ∧ cotFullCP q ansFaith = 1 ∧
    cotDeltaCP q ansFaith = (1 : ℝ) / 2 ∧ emergentComplexity 1 wFaith = Real.log 2 ∧
    (¬ IsProbLumpable (Prod.fst : Bool × Bool → Bool) ansFaith ∧
      ∀ p : Bool, ∀ ansBar : Bool → Fin 4 → ℝ,
        (1 : ℝ) / 2 ≤ max (tvDist (ansFaith (p, false)) (ansBar p))
          (tvDist (ansFaith (p, true)) (ansBar p))) ∧
    IsEpiphenomenalCoT q ansEpi ∧ IsProbLumpable (Prod.fst : Bool × Bool → Bool) ansEpi ∧
    cotDeltaCP q ansEpi = 0 ∧ emergentComplexity 1 wEpi = 0 := by
  intro q ansFaith ansEpi wFaith wEpi
  have hlog2_pos : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hlog4 : Real.log (4 : ℝ) = 2 * Real.log 2 := by
    rw [show (4 : ℝ) = 2 ^ (2 : ℕ) by norm_num, Real.log_pow]; norm_num
  have hq : IsStochasticChannel q := fun _ => ⟨fun _ => by norm_num [q], by simp [q]⟩
  have hF : IsStochasticChannel ansFaith := fun ⟨p, c⟩ =>
    ⟨fun a => by dsimp only [ansFaith]; split_ifs <;> norm_num,
     by cases p <;> cases c <;> (rw [Fin.sum_univ_four]; simp [ansFaith])⟩
  have hmargF_val : ∀ (p : Bool) (a : Fin 4),
      cotMarginal q ansFaith p a =
        if p = false then (if a.val < 2 then (1 : ℝ) / 2 else 0)
        else (if 2 ≤ a.val then (1 : ℝ) / 2 else 0) := fun p a => by
    unfold cotMarginal; cases p <;> fin_cases a <;> (simp [q, ansFaith]; try norm_num)
  have hE : IsStochasticChannel ansEpi := fun ⟨p, _⟩ => cotMarginal_isStochasticChannel hq hF p
  have hmarg_eq : ∀ p a, cotMarginal q ansFaith p a = cotMarginal q ansEpi p a := fun p a => by
    change cotMarginal q ansFaith p a = ∑ c : Bool, q p c * cotMarginal q ansFaith p a
    rw [← Finset.sum_mul, (hq p).2, one_mul]
  have hmean_unif : rectMeanEffect (cotMarginal q ansFaith) =
      fun _ : Fin 4 => (1 : ℝ) / (Fintype.card (Fin 4) : ℝ) := by
    funext a; unfold rectMeanEffect; rw [Fintype.sum_bool, Fintype.card_bool, Fintype.card_fin]
    fin_cases a <;> (simp [hmargF_val]; norm_num)
  have hdeg_prompt : rectDeg (cotMarginal q ansFaith) = 0 := by
    unfold rectDeg
    rw [hmean_unif, shannonEnt_uniform (by simp), Fintype.card_fin,
      show ((4 : ℕ) : ℝ) = 4 by norm_num, hlog4, div_self (by positivity), sub_self]
  have hrow_marg : ∀ p : Bool, shannonEnt (cotMarginal q ansFaith p) = Real.log 2 := fun p => by
    unfold shannonEnt
    cases p <;> (rw [Fin.sum_univ_four]; simp only [hmargF_val]; norm_num; rw [one_div, Real.log_inv]; ring)
  have hmre_prompt : rectMeanRowEnt (cotMarginal q ansFaith) = Real.log 2 := by
    unfold rectMeanRowEnt; rw [Fintype.sum_bool, Fintype.card_bool, hrow_marg false, hrow_marg true]
    norm_num; ring
  have hcp_prompt : cotPromptCP q ansFaith = (1 : ℝ) / 2 := by
    unfold cotPromptCP rectCP rectDet
    rw [hmre_prompt, hdeg_prompt, Fintype.card_fin, show ((4 : ℕ) : ℝ) = 4 by norm_num, hlog4]
    field_simp [hlog2_pos.ne']; ring
  have hfull_cond0 : cotFullCondEnt q ansFaith = 0 := by
    have hrow0 : ∀ p c : Bool, shannonEnt (ansFaith (p, c)) = 0 := fun p c => by
      cases p <;> cases c
      · exact (by funext a; fin_cases a <;> simp [ansFaith] : ansFaith (false, false) = fun a => if a = 0 then 1 else 0) ▸ shannonEnt_dirac (0 : Fin 4)
      · exact (by funext a; fin_cases a <;> simp [ansFaith] : ansFaith (false, true) = fun a => if a = 1 then 1 else 0) ▸ shannonEnt_dirac (1 : Fin 4)
      · exact (by funext a; fin_cases a <;> simp [ansFaith] : ansFaith (true, false) = fun a => if a = 2 then 1 else 0) ▸ shannonEnt_dirac (2 : Fin 4)
      · exact (by funext a; fin_cases a <;> simp [ansFaith] : ansFaith (true, true) = fun a => if a = 3 then 1 else 0) ▸ shannonEnt_dirac (3 : Fin 4)
    unfold cotFullCondEnt
    rw [Finset.sum_eq_zero fun p _ => Finset.sum_eq_zero fun c _ => by rw [hrow0 p c, mul_zero], mul_zero]
  have hcp_full : cotFullCP q ansFaith = 1 := by
    unfold cotFullCP cotFullDet; rw [hfull_cond0, hdeg_prompt, zero_div, sub_zero, sub_zero]
  have hdelta_faith : cotDeltaCP q ansFaith = (1 : ℝ) / 2 := by unfold cotDeltaCP; linarith
  have hEC_faith : emergentComplexity 1 wFaith = Real.log 2 := by
    have hwF : wFaith = fun _ : Fin 2 => (1 : ℝ) / ((1 + 1 : ℕ) : ℝ) := by
      funext i; fin_cases i <;> simp [wFaith, hcp_prompt, hcp_full, hdelta_faith]
    rw [hwF]; simpa using emergentComplexity_uniform_eq_log 1
  have htv_faith : ∀ p : Bool, tvDist (ansFaith (p, false)) (ansFaith (p, true)) = 1 := fun p => by
    unfold tvDist; cases p <;> (rw [Fin.sum_univ_four]; simp [ansFaith]; norm_num)
  have hlumpE : IsProbLumpable (Prod.fst : Bool × Bool → Bool) ansEpi := fun _ _ hfst _ => by
    dsimp only [ansEpi]; rw [hfst]
  have hepiE : IsEpiphenomenalCoT q ansEpi := (globally_epiphenomenal_iff_erasure_lumpable ansEpi).1.mp hlumpE q hq
  have hcp_promptE : cotPromptCP q ansEpi = (1 : ℝ) / 2 := by
    unfold cotPromptCP; rw [show cotMarginal q ansEpi = cotMarginal q ansFaith from funext fun p => funext fun a => (hmarg_eq p a).symm]; exact hcp_prompt
  exact ⟨hq, hF, hE, hmarg_eq, hcp_prompt, hcp_full, hdelta_faith, hEC_faith,
    ⟨(causally_faithful_cot_erasure_tv_floor ansFaith false false true zero_lt_one (le_of_eq (htv_faith false).symm)).1,
     fun p ansBar => by simpa using (causally_faithful_cot_erasure_tv_floor ansFaith p false true zero_lt_one (le_of_eq (htv_faith p).symm)).2 ansBar⟩,
    hepiE, hlumpE,
    (epiphenomenal_iff_cotDeltaCP_zero hq hE (by simp) (by simp)).1.mp hepiE,
    (epiphenomenal_collapses_cot_emergent_complexity hq hE (by simp) (by simp) hepiE (by linarith)).2.2.2⟩

/-- Within-prompt Dobrushin scratchpad sensitivity `τ_C(ans, p) = max_{c₁,c₂} TV(ans(p,c₁), ans(p,c₂))`. -/
def cotScratchpadDobrushin {P C A : Type*} [Fintype C] [Fintype A] [Nonempty C]
    (ans : P × C → A → ℝ) (p : P) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty fun c₁ : C =>
    Finset.univ.sup' Finset.univ_nonempty fun c₂ : C =>
      tvDist (ans (p, c₁)) (ans (p, c₂))

/-- **Parametric Post-Hoc Rationalization Mirage Obstruction:**
A cherry-picked section `T_fake p = ans(p, c₁)` suffers `≥ δ` counterfactual TV error on `c₂`,
every erased predictor incurs `≥ δ/2` TV error, and true `cotDeltaCP > 0`. -/
theorem general_posthoc_rationalization_mirage_floor
    {P C A : Type*} [Fintype P] [Fintype C] [Fintype A]
    {q : P → C → ℝ} (hq : IsStochasticChannel q)
    {ans : P × C → A → ℝ} (hans : IsStochasticChannel ans)
    (hP : 1 ≤ Fintype.card P) (hA : 2 ≤ Fintype.card A)
    (T_fake : P → A → ℝ) (p : P) (c₁ c₂ : C) {δ : ℝ}
    (hsec : ∀ a : A, ans (p, c₁) a = T_fake p a)
    (hδpos : 0 < δ) (hδ : δ ≤ tvDist (ans (p, c₁)) (ans (p, c₂))) :
    ¬ IsProbLumpable (Prod.fst : P × C → P) ans ∧
    δ ≤ tvDist (ans (p, c₂)) (T_fake p) ∧
    (∀ ansBar : P → A → ℝ,
      (1 / 2 : ℝ) * δ ≤
        max (tvDist (ans (p, c₁)) (ansBar p)) (tvDist (ans (p, c₂)) (ansBar p))) ∧
    (0 < q p c₁ → 0 < q p c₂ → 0 < cotDeltaCP q ans) := by
  have hfloor := causally_faithful_cot_erasure_tv_floor ans p c₁ c₂ hδpos hδ
  exact ⟨hfloor.1, by rw [← funext hsec, tvDist_symm]; exact hδ, hfloor.2,
    fun hc1 hc2 => (cotDeltaCP_lower_bound_of_faithful_pair hq hans hP hA p c₁ c₂ hc1 hc2 hδpos hδ).2.2.2.2⟩

/-- **Explicit XOR Post-Hoc Rationalization CE 2.0 Mirage Witness:**
Cherry-picking `c = false` inflates prompt-only `rectCP` from `0` to `1` while true `cotDeltaCP = 1`. -/
theorem posthoc_rationalization_ce2_mirage_witness :
    let q : Bool → Bool → ℝ := fun _ _ => (1 : ℝ) / 2
    let ansTrue : Bool × Bool → Bool → ℝ := fun pc a => if a = xor pc.1 pc.2 then 1 else 0
    let T_fake : Bool → Bool → ℝ := fun p a => if a = p then 1 else 0
    IsStochasticChannel q ∧ IsStochasticChannel ansTrue ∧ IsStochasticChannel T_fake ∧
    (∀ p a, ansTrue (p, false) a = T_fake p a) ∧
    cotPromptCP q ansTrue = 0 ∧ cotFullCP q ansTrue = 1 ∧ cotDeltaCP q ansTrue = 1 ∧
    rectCP T_fake = 1 ∧ ¬ IsProbLumpable (Prod.fst : Bool × Bool → Bool) ansTrue ∧
    (∀ p : Bool, tvDist (ansTrue (p, true)) (T_fake p) = 1) := by
  intro q ansTrue T_fake
  have hq : IsStochasticChannel q := fun _ => ⟨fun _ => by norm_num [q], by simp [q]⟩
  have hA_stoch : IsStochasticChannel ansTrue := fun ⟨p, c⟩ =>
    ⟨fun a => by dsimp only [ansTrue]; split_ifs <;> norm_num, by cases p <;> cases c <;> simp [ansTrue]⟩
  have hTf : IsStochasticChannel T_fake := fun p =>
    ⟨fun a => by cases p <;> cases a <;> norm_num [T_fake], by cases p <;> simp [T_fake]⟩
  have hsec : ∀ p a, ansTrue (p, false) a = T_fake p a := fun p a => by cases p <;> cases a <;> simp [ansTrue, T_fake]
  have hmarg_const : cotMarginal q ansTrue = fun _ _ : Bool => (1 : ℝ) / 2 := by
    funext p a; unfold cotMarginal; cases p <;> cases a <;> (simp [q, ansTrue]; try norm_num)
  have hprompt0 : cotPromptCP q ansTrue = 0 := by
    unfold cotPromptCP; rw [hmarg_const]
    exact causalPrimitives_eq_zero_of_const_rows (fun _ : Bool => (1 : ℝ) / 2) (by simp)
  have hdeg0 : rectDeg (cotMarginal q ansTrue) = 0 := by
    rw [hmarg_const]
    have hme : rectMeanEffect (fun _ _ : Bool => (1 : ℝ) / 2) = fun _ : Bool => (1 : ℝ) / (Fintype.card Bool : ℝ) := by
      funext a; unfold rectMeanEffect; rw [Fintype.sum_bool, Fintype.card_bool]; norm_num
    unfold rectDeg
    rw [hme, shannonEnt_uniform (by simp), Fintype.card_bool, show ((2 : ℕ) : ℝ) = 2 by norm_num,
      div_self (Real.log_pos (by norm_num : (1 : ℝ) < 2)).ne', sub_self]
  have hcond0 : cotFullCondEnt q ansTrue = 0 := by
    unfold cotFullCondEnt
    rw [Finset.sum_eq_zero fun p _ => Finset.sum_eq_zero fun c _ => by
      rw [show shannonEnt (ansTrue (p, c)) = 0 by simpa [ansTrue] using shannonEnt_dirac (xor p c), mul_zero], mul_zero]
  have hfull1 : cotFullCP q ansTrue = 1 := by
    unfold cotFullCP cotFullDet; rw [hcond0, hdeg0, zero_div, sub_zero, sub_zero]
  have htv_pair : ∀ p : Bool, tvDist (ansTrue (p, false)) (ansTrue (p, true)) = 1 := fun p => by
    unfold tvDist; cases p <;> (rw [Fintype.sum_bool]; simp [ansTrue]; norm_num)
  exact ⟨hq, hA_stoch, hTf, hsec, hprompt0, hfull1, by unfold cotDeltaCP; linarith,
    (causalPrimitives_eq_one_of_perm (Equiv.refl Bool) (by simp)).2.2,
    (causally_faithful_cot_erasure_tv_floor ansTrue false false true zero_lt_one (le_of_eq (htv_pair false).symm)).1,
    fun p => by rw [← funext (hsec p), tvDist_symm]; exact htv_pair p⟩

theorem tvDist_cotRow_marginal_le_scratchpadDobrushin
    {P C A : Type*} [Fintype C] [Fintype A] [Nonempty C]
    {q : P → C → ℝ} (hq : IsStochasticChannel q) (ans : P × C → A → ℝ) (p : P) (c : C) :
    tvDist (ans (p, c)) (cotMarginal q ans p) ≤ cotScratchpadDobrushin ans p := by
  have hpt : ∀ a : A, |ans (p, c) a - cotMarginal q ans p a| ≤
      ∑ c' : C, q p c' * |ans (p, c) a - ans (p, c') a| := fun a => by
    have hdiff : ans (p, c) a - cotMarginal q ans p a = ∑ c' : C, q p c' * (ans (p, c) a - ans (p, c') a) := by
      unfold cotMarginal
      rw [Finset.sum_congr rfl (fun c' _ => mul_sub _ _ _), Finset.sum_sub_distrib, ← Finset.sum_mul, (hq p).2, one_mul]
    rw [hdiff]
    calc |∑ c' : C, q p c' * (ans (p, c) a - ans (p, c') a)|
        ≤ ∑ c' : C, |q p c' * (ans (p, c) a - ans (p, c') a)| := Finset.abs_sum_le_sum_abs _ _
      _ = ∑ c' : C, q p c' * |ans (p, c) a - ans (p, c') a| :=
          Finset.sum_congr rfl fun c' _ => by rw [abs_mul, abs_of_nonneg ((hq p).1 c')]
  have hle_sup : ∀ c' : C, tvDist (ans (p, c)) (ans (p, c')) ≤ cotScratchpadDobrushin ans p := fun c' =>
    le_trans (Finset.le_sup' (fun c₂ : C => tvDist (ans (p, c)) (ans (p, c₂))) (Finset.mem_univ c'))
      (Finset.le_sup' (fun c₁ : C => Finset.univ.sup' Finset.univ_nonempty fun c₂ : C => tvDist (ans (p, c₁)) (ans (p, c₂)))
        (Finset.mem_univ c))
  unfold tvDist
  calc (1 / 2 : ℝ) * ∑ a : A, |ans (p, c) a - cotMarginal q ans p a|
      ≤ (1 / 2 : ℝ) * ∑ a : A, ∑ c' : C, q p c' * |ans (p, c) a - ans (p, c') a| :=
        mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun a _ => hpt a) (by norm_num)
    _ = ∑ c' : C, q p c' * tvDist (ans (p, c)) (ans (p, c')) := by
        rw [Finset.sum_comm, Finset.mul_sum]; unfold tvDist
        exact Finset.sum_congr rfl fun c' _ => by rw [← Finset.mul_sum]; ring
    _ ≤ ∑ c' : C, q p c' * cotScratchpadDobrushin ans p :=
        Finset.sum_le_sum fun c' _ => mul_le_mul_of_nonneg_left (hle_sup c') ((hq p).1 c')
    _ = cotScratchpadDobrushin ans p := by rw [← Finset.sum_mul, (hq p).2, one_mul]

/-- **Within-Prompt Dobrushin Ceiling on CoT Causal Emergence:** -/
theorem cotDeltaCP_le_scratchpad_dobrushin_ceiling
    {P C A : Type*} [Fintype P] [Fintype C] [Fintype A] [Nonempty C]
    {q : P → C → ℝ} (hq : IsStochasticChannel q)
    {ans : P × C → A → ℝ} (hans : IsStochasticChannel ans)
    (hP : 1 ≤ Fintype.card P) (hA : 2 ≤ Fintype.card A) :
    cotDeltaCP q ans ≤
      (4 * Real.sqrt (2 * (Fintype.card A : ℝ)) / Real.log (Fintype.card A : ℝ)) *
        ((1 / (Fintype.card P : ℝ)) * ∑ p : P, Real.sqrt (cotScratchpadDobrushin ans p)) := by
  have hP_pos : (0 : ℝ) < (Fintype.card P : ℝ) := by exact_mod_cast hP
  have hlogA : 0 < Real.log (Fintype.card A : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card A by omega))
  have hmarg := cotMarginal_isStochasticChannel hq hans
  have hmi_p : ∀ p : P, cotCondMI q ans p ≤
      4 * Real.sqrt (2 * (Fintype.card A : ℝ)) * Real.sqrt (cotScratchpadDobrushin ans p) := fun p => by
    rw [← cotCondMI_eq_ent_gap hq hans p]
    have hrow : ∀ c : C, shannonEnt (cotMarginal q ans p) - shannonEnt (ans (p, c)) ≤
        4 * Real.sqrt (2 * (Fintype.card A : ℝ)) * Real.sqrt (cotScratchpadDobrushin ans p) := fun c => by
      have hcont := shannonEnt_continuity_tv (hmarg p) (hans (p, c))
      have htv : tvDist (cotMarginal q ans p) (ans (p, c)) ≤ cotScratchpadDobrushin ans p := by
        rw [tvDist_symm]; exact tvDist_cotRow_marginal_le_scratchpadDobrushin hq ans p c
      have hmul := mul_le_mul_of_nonneg_left (Real.sqrt_le_sqrt htv)
        (by positivity : (0 : ℝ) ≤ 4 * Real.sqrt (2 * (Fintype.card A : ℝ)))
      linarith [le_abs_self (shannonEnt (cotMarginal q ans p) - shannonEnt (ans (p, c)))]
    have hrew : shannonEnt (cotMarginal q ans p) - ∑ c : C, q p c * shannonEnt (ans (p, c)) =
        ∑ c : C, q p c * (shannonEnt (cotMarginal q ans p) - shannonEnt (ans (p, c))) := by
      rw [Finset.sum_congr rfl (fun c _ => mul_sub _ _ _), Finset.sum_sub_distrib, ← Finset.sum_mul, (hq p).2, one_mul]
    rw [hrew]
    calc ∑ c : C, q p c * (shannonEnt (cotMarginal q ans p) - shannonEnt (ans (p, c)))
        ≤ ∑ c : C, q p c * (4 * Real.sqrt (2 * (Fintype.card A : ℝ)) * Real.sqrt (cotScratchpadDobrushin ans p)) :=
          Finset.sum_le_sum fun c _ => mul_le_mul_of_nonneg_left (hrow c) ((hq p).1 c)
      _ = 4 * Real.sqrt (2 * (Fintype.card A : ℝ)) * Real.sqrt (cotScratchpadDobrushin ans p) := by
          rw [← Finset.sum_mul, (hq p).2, one_mul]
  rw [cotDeltaCP_eq_avg_cotCondMI_div_log hq hans]
  have hsum : (1 / (Fintype.card P : ℝ)) * ∑ p : P, cotCondMI q ans p ≤
      (4 * Real.sqrt (2 * (Fintype.card A : ℝ))) *
        ((1 / (Fintype.card P : ℝ)) * ∑ p : P, Real.sqrt (cotScratchpadDobrushin ans p)) :=
    calc (1 / (Fintype.card P : ℝ)) * ∑ p : P, cotCondMI q ans p
        ≤ (1 / (Fintype.card P : ℝ)) * ∑ p : P, (4 * Real.sqrt (2 * (Fintype.card A : ℝ)) *
            Real.sqrt (cotScratchpadDobrushin ans p)) :=
          mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun p _ => hmi_p p) (by positivity)
      _ = _ := by rw [← Finset.mul_sum]; ring
  simpa only [div_mul_eq_mul_div] using div_le_div_of_nonneg_right hsum hlogA.le

/-- **Attention-Routed CoT Dobrushin–Hodge Ceiling:**
Routing CoT answers through `rowSoftmaxTemp β (L p)` bounds `cotDeltaCP` by
`(4 √(2 |A|) / log |A|) · avg_p √(tanh(β Ω(L p) / 4))`. -/
theorem cotDeltaCP_attention_hodge_ceiling
    {P C A : Type*} [Fintype P] [Fintype C] [Fintype A] [Nonempty C]
    {q : P → C → ℝ} (hq : IsStochasticChannel q) {β : ℝ} (hβ : 0 ≤ β)
    (L : P → C → C → ℝ) {V : P → C → A → ℝ} (hV : ∀ p : P, IsStochasticChannel (V p))
    (hP : 1 ≤ Fintype.card P) (hA : 2 ≤ Fintype.card A) :
    let ans : P × C → A → ℝ := fun pc => channelComp (rowSoftmaxTemp β (L pc.1)) (V pc.1) pc.2
    IsStochasticChannel ans ∧
    cotDeltaCP q ans ≤
      (4 * Real.sqrt (2 * (Fintype.card A : ℝ)) / Real.log (Fintype.card A : ℝ)) *
        ((1 / (Fintype.card P : ℝ)) *
          ∑ p : P, Real.sqrt (Real.tanh (β * hodgeOscillation (L p) / 4))) := by
  intro ans
  have hP_pos : (0 : ℝ) < (Fintype.card P : ℝ) := by exact_mod_cast hP
  have hlogA : 0 < Real.log (Fintype.card A : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card A by omega))
  have hans : IsStochasticChannel ans := fun ⟨p, c⟩ =>
    channelComp_isStochasticChannel (rowSoftmaxTemp_isStochasticChannel β (L p)) (hV p) c
  have hdob_le : ∀ p : P, cotScratchpadDobrushin ans p ≤
      Real.tanh (β * hodgeOscillation (L p) / 4) := fun p =>
    le_trans
      (Finset.sup'_le _ _ fun c₁ _ => Finset.sup'_le _ _ fun c₂ _ =>
        le_trans
          (tvDist_channelComp_le (rowSoftmaxTemp β (L p)) (fun _ => rowSoftmaxTemp β (L p) c₂) (hV p) c₁)
          (tvDist_le_dobrushinCoeff (rowSoftmaxTemp β (L p)) c₁ c₂))
      (dobrushin_rowSoftmaxTemp_le_tanh_hodge β hβ (L p)).1
  refine ⟨hans, le_trans (cotDeltaCP_le_scratchpad_dobrushin_ceiling hq hans hP hA) ?_⟩
  exact mul_le_mul_of_nonneg_left
    (mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun p _ => Real.sqrt_le_sqrt (hdob_le p)) (by positivity))
    (by positivity)

/-- **Zero-Hodge Attention Collapse Forces Epiphenomenal CoT and Erasure Lumpability:** -/
theorem cotDeltaCP_attention_zero_of_hodge_zero
    {P C A : Type*} [Fintype P] [Fintype C] [Fintype A] [DecidableEq C] [Nonempty C]
    {β : ℝ} (hβ : 0 ≤ β)
    (L : P → C → C → ℝ) {V : P → C → A → ℝ} (hV : ∀ p : P, IsStochasticChannel (V p))
    (hP : 1 ≤ Fintype.card P) (hA : 2 ≤ Fintype.card A)
    (hΩ : ∀ p : P, hodgeOscillation (L p) = 0) :
    let ans : P × C → A → ℝ := fun pc => channelComp (rowSoftmaxTemp β (L pc.1)) (V pc.1) pc.2
    (∀ q : P → C → ℝ, IsStochasticChannel q →
      cotDeltaCP q ans = 0 ∧ IsEpiphenomenalCoT q ans) ∧
    IsProbLumpable (Prod.fst : P × C → P) ans := by
  intro ans
  have hall : ∀ q : P → C → ℝ, IsStochasticChannel q →
      cotDeltaCP q ans = 0 ∧ IsEpiphenomenalCoT q ans := fun q hq => by
    have hceil := cotDeltaCP_attention_hodge_ceiling hq hβ L hV hP hA
    have hsum0 : ∑ p : P, Real.sqrt (Real.tanh (β * hodgeOscillation (L p) / 4)) = 0 :=
      Finset.sum_eq_zero fun p _ => by rw [hΩ p, mul_zero, zero_div, Real.tanh_zero, Real.sqrt_zero]
    have hc := hceil.2; rw [hsum0, mul_zero, mul_zero] at hc
    have heq0 : cotDeltaCP q ans = 0 := le_antisymm hc (cotDeltaCP_mem_Icc hq hceil.1 hP hA).1.1
    exact ⟨heq0, (epiphenomenal_iff_cotDeltaCP_zero hq hceil.1 hP hA).1.mpr heq0⟩
  exact ⟨hall, (globally_epiphenomenal_iff_erasure_lumpable ans).1.mpr fun q hq => (hall q hq).2⟩

end MultiscaleCoTEmergence

/-! ## Part IV: End-to-End 4-Grain Micro-to-Macro Stability -/

section EndToEndFourGrainStability

/-- General depth-`L` residual stack `x_0 = x₀`, `x_{ℓ+1} = x_ℓ + f_ℓ(x_ℓ)`. -/
def resStackEval {E : Type*} [Add E] : ∀ {L : ℕ}, (Fin L → (E → E)) → E → E
  | 0, _, x₀ => x₀
  | L + 1, f, x₀ =>
      let prev := resStackEval (fun i : Fin L => f i.castSucc) x₀
      prev + f (Fin.last L) prev

/-- **Exact Depth-`L` Residual Stack Perturbation Recurrence:** -/
theorem depth_L_residual_drift_bound {E : Type*} [NormedAddCommGroup E] :
    ∀ {L : ℕ} (f f' : Fin L → (E → E)) (Lip eps : Fin L → ℝ),
      (∀ ℓ, 0 ≤ Lip ℓ) →
      (∀ (ℓ : Fin L) (x y : E), ‖f ℓ x - f ℓ y‖ ≤ Lip ℓ * ‖x - y‖) →
      (∀ (ℓ : Fin L) (y : E), ‖f' ℓ y - f ℓ y‖ ≤ eps ℓ) →
      ∀ {x₀ x₀' : E} {δ₀ : ℝ}, ‖x₀' - x₀‖ ≤ δ₀ →
        ‖resStackEval f' x₀' - resStackEval f x₀‖ ≤
          (∏ ℓ : Fin L, (1 + Lip ℓ)) * δ₀ +
            ∑ ℓ : Fin L, (∏ j ∈ Finset.univ.filter (fun j : Fin L => ℓ < j), (1 + Lip j)) * eps ℓ
  | 0, _, _, _, _, _, _, _, _, _, _, hδ => by simpa [resStackEval] using hδ
  | L + 1, f, f', Lip, eps, hLip, hL, heps, x₀, x₀', δ₀, hδ => by
      set xL := resStackEval (fun i : Fin L => f i.castSucc) x₀
      set xL' := resStackEval (fun i : Fin L => f' i.castSucc) x₀'
      have ih := depth_L_residual_drift_bound
        (fun i : Fin L => f i.castSucc) (fun i : Fin L => f' i.castSucc)
        (fun i : Fin L => Lip i.castSucc) (fun i : Fin L => eps i.castSucc)
        (fun i => hLip i.castSucc) (fun i x y => hL i.castSucc x y)
        (fun i y => heps i.castSucc y) hδ
      have hstep : ‖resStackEval f' x₀' - resStackEval f x₀‖ ≤
          (1 + Lip (Fin.last L)) * ‖xL' - xL‖ + eps (Fin.last L) := by
        change ‖(xL' + f' (Fin.last L) xL') - (xL + f (Fin.last L) xL)‖ ≤ _
        rw [show (xL' + f' (Fin.last L) xL') - (xL + f (Fin.last L) xL) =
            (xL' - xL) + ((f (Fin.last L) xL' - f (Fin.last L) xL) +
              (f' (Fin.last L) xL' - f (Fin.last L) xL')) by abel]
        linarith [norm_add_le (xL' - xL)
            ((f (Fin.last L) xL' - f (Fin.last L) xL) + (f' (Fin.last L) xL' - f (Fin.last L) xL')),
          norm_add_le (f (Fin.last L) xL' - f (Fin.last L) xL)
            (f' (Fin.last L) xL' - f (Fin.last L) xL'),
          hL (Fin.last L) xL' xL, heps (Fin.last L) xL']
      have hmul := mul_le_mul_of_nonneg_left ih (show 0 ≤ 1 + Lip (Fin.last L) by linarith [hLip (Fin.last L)])
      have hprod_eq : (∏ ℓ : Fin (L + 1), (1 + Lip ℓ)) =
          (1 + Lip (Fin.last L)) * ∏ i : Fin L, (1 + Lip i.castSucc) := by
        rw [Fin.prod_univ_castSucc, mul_comm]
      have hsum_eq :
          (∑ ℓ : Fin (L + 1),
              (∏ j ∈ Finset.univ.filter (fun j : Fin (L + 1) => ℓ < j), (1 + Lip j)) * eps ℓ) =
            (1 + Lip (Fin.last L)) *
              (∑ i : Fin L,
                (∏ j ∈ Finset.univ.filter (fun j : Fin L => i < j), (1 + Lip j.castSucc)) *
                  eps i.castSucc) + eps (Fin.last L) := by
        rw [Fin.sum_univ_castSucc,
          show Finset.univ.filter (fun j : Fin (L + 1) => Fin.last L < j) = ∅ by
            ext j; simp [not_lt.mpr (Fin.le_last j)],
          Finset.prod_empty, one_mul, Finset.mul_sum]
        congr 1; refine Finset.sum_congr rfl fun i _ => ?_
        have hfilt : Finset.univ.filter (fun j : Fin (L + 1) => i.castSucc < j) =
            insert (Fin.last L) ((Finset.univ.filter (fun j : Fin L => i < j)).map Fin.castSuccEmb) := by
          ext j; refine Fin.lastCases ?_ (fun k => ?_) j
          · simp [Fin.castSucc_lt_last]
          · simp [Fin.castSucc_ne_last]
        rw [hfilt, Finset.prod_insert (by simp [Fin.castSucc_ne_last]), Finset.prod_map]
        simp only [Fin.castSuccEmb_apply]; ring
      rw [hprod_eq, hsum_eq]; linarith

/-- Uniform-product depth-`L` residual drift bound. -/
theorem depth_L_residual_drift_uniform_product {E : Type*} [NormedAddCommGroup E] {L : ℕ}
    (f f' : Fin L → (E → E)) (Lip eps : Fin L → ℝ)
    (hLip : ∀ ℓ, 0 ≤ Lip ℓ) (heps_nn : ∀ ℓ, 0 ≤ eps ℓ)
    (hL : ∀ (ℓ : Fin L) (x y : E), ‖f ℓ x - f ℓ y‖ ≤ Lip ℓ * ‖x - y‖)
    (heps : ∀ (ℓ : Fin L) (y : E), ‖f' ℓ y - f ℓ y‖ ≤ eps ℓ)
    {x₀ x₀' : E} {δ₀ : ℝ} (hδ : ‖x₀' - x₀‖ ≤ δ₀) :
    ‖resStackEval f' x₀' - resStackEval f x₀‖ ≤
      (∏ ℓ : Fin L, (1 + Lip ℓ)) * (δ₀ + ∑ ℓ : Fin L, eps ℓ) := by
  have h1 := depth_L_residual_drift_bound f f' Lip eps hLip hL heps hδ
  have hsub : ∀ ℓ : Fin L,
      (∏ j ∈ Finset.univ.filter (fun j : Fin L => ℓ < j), (1 + Lip j)) ≤
        ∏ j : Fin L, (1 + Lip j) := fun ℓ => by
    set S := Finset.univ.filter (fun j : Fin L => ℓ < j)
    rw [← Finset.prod_mul_prod_compl S (fun j => 1 + Lip j)]
    have h2 : 1 ≤ ∏ j ∈ Sᶜ, (1 + Lip j) := by
      induction Sᶜ using Finset.induction_on with
      | empty => simp
      | insert a s ha ih => rw [Finset.prod_insert ha]; nlinarith [hLip a]
    exact le_mul_of_one_le_right (Finset.prod_nonneg fun j _ => by linarith [hLip j]) h2
  have hsum :
      (∑ ℓ : Fin L, (∏ j ∈ Finset.univ.filter (fun j : Fin L => ℓ < j), (1 + Lip j)) * eps ℓ) ≤
        (∏ j : Fin L, (1 + Lip j)) * ∑ ℓ : Fin L, eps ℓ := by
    rw [Finset.mul_sum]
    exact Finset.sum_le_sum fun ℓ _ => mul_le_mul_of_nonneg_right (hsub ℓ) (heps_nn ℓ)
  linarith

/-! ### Exact Sharp Softmax-to-TV Lipschitz Lemma -/

def linfNorm {V : Type*} [Fintype V] [Nonempty V] (z : V → ℝ) : ℝ :=
  (Finset.univ : Finset V).sup' Finset.univ_nonempty (fun v => |z v|)

def linfDist {V : Type*} [Fintype V] [Nonempty V] (z₁ z₂ : V → ℝ) : ℝ :=
  linfNorm (fun v => z₁ v - z₂ v)

def vecOsc {V : Type*} [Fintype V] [Nonempty V] (z : V → ℝ) : ℝ :=
  (Finset.univ : Finset V).sup' Finset.univ_nonempty z -
    (Finset.univ : Finset V).inf' Finset.univ_nonempty z

theorem linfNorm_nonneg {V : Type*} [Fintype V] [Nonempty V] (z : V → ℝ) : 0 ≤ linfNorm z := by
  obtain ⟨v₀⟩ := ‹Nonempty V›
  exact le_trans (abs_nonneg (z v₀)) (Finset.le_sup' (fun v : V => |z v|) (Finset.mem_univ v₀))

theorem le_linfNorm {V : Type*} [Fintype V] [Nonempty V] (z : V → ℝ) (v : V) :
    |z v| ≤ linfNorm z :=
  Finset.le_sup' (fun w : V => |z w|) (Finset.mem_univ v)

theorem linfNorm_le_of_forall {V : Type*} [Fintype V] [Nonempty V] {z : V → ℝ} {M : ℝ}
    (h : ∀ v : V, |z v| ≤ M) : linfNorm z ≤ M :=
  Finset.sup'_le _ _ fun v _ => h v

theorem linfDist_self {V : Type*} [Fintype V] [Nonempty V] (z : V → ℝ) : linfDist z z = 0 :=
  le_antisymm (linfNorm_le_of_forall fun _ => by simp) (linfNorm_nonneg _)

theorem linfDist_symm {V : Type*} [Fintype V] [Nonempty V] (z₁ z₂ : V → ℝ) :
    linfDist z₁ z₂ = linfDist z₂ z₁ :=
  Finset.sup'_congr Finset.univ_nonempty rfl fun _ _ => abs_sub_comm _ _

theorem vecOsc_nonneg {V : Type*} [Fintype V] [Nonempty V] (z : V → ℝ) : 0 ≤ vecOsc z := by
  unfold vecOsc; obtain ⟨v₀⟩ := ‹Nonempty V›
  linarith [Finset.inf'_le z (Finset.mem_univ v₀), Finset.le_sup' z (Finset.mem_univ v₀)]

theorem vecOsc_le_two_mul_linfNorm {V : Type*} [Fintype V] [Nonempty V] (z : V → ℝ) :
    vecOsc z ≤ 2 * linfNorm z := by
  unfold vecOsc
  obtain ⟨vMax, _, hMax⟩ := Finset.exists_mem_eq_sup' (Finset.univ_nonempty : (Finset.univ : Finset V).Nonempty) z
  obtain ⟨vMin, _, hMin⟩ := Finset.exists_mem_eq_inf' (Finset.univ_nonempty : (Finset.univ : Finset V).Nonempty) z
  rw [hMax, hMin]
  linarith [(abs_le.mp (le_linfNorm z vMax)).2, (abs_le.mp (le_linfNorm z vMin)).1]

theorem tanh_le_self_of_nonneg {t : ℝ} (ht : 0 ≤ t) : Real.tanh t ≤ t := by
  let f : ℝ → ℝ := fun u => u * (Real.exp u + Real.exp (-u)) - (Real.exp u - Real.exp (-u))
  have hf_deriv : ∀ u : ℝ, HasDerivAt f (u * (Real.exp u - Real.exp (-u))) u := fun u => by
    have h2 : HasDerivAt (fun x : ℝ => Real.exp (-x)) (Real.exp (-u) * (-1)) u :=
      (Real.hasDerivAt_exp (-u)).comp u (hasDerivAt_neg u)
    have hsub : HasDerivAt f
        ((1 * (Real.exp u + Real.exp (-u)) + u * (Real.exp u + Real.exp (-u) * (-1))) -
          (Real.exp u - Real.exp (-u) * (-1))) u :=
      ((hasDerivAt_id u).mul ((Real.hasDerivAt_exp u).add h2)).sub ((Real.hasDerivAt_exp u).sub h2)
    have heq : (1 * (Real.exp u + Real.exp (-u)) + u * (Real.exp u + Real.exp (-u) * (-1))) -
        (Real.exp u - Real.exp (-u) * (-1)) = u * (Real.exp u - Real.exp (-u)) := by ring
    rwa [heq] at hsub
  have hf_diff : Differentiable ℝ f := fun u => (hf_deriv u).differentiableAt
  have hf_mono : MonotoneOn f (Set.Ici (0 : ℝ)) :=
    monotoneOn_of_deriv_nonneg (convex_Ici 0) hf_diff.continuous.continuousOn hf_diff.differentiableOn
      fun u hu => by
        rw [interior_Ici, Set.mem_Ioi] at hu; rw [(hf_deriv u).deriv]
        exact mul_nonneg (le_of_lt hu) (sub_nonneg.mpr (Real.exp_le_exp.mpr (by linarith)))
  have hft : 0 ≤ f t := by simpa [f] using hf_mono Set.self_mem_Ici ht ht
  have hden_pos : 0 < Real.exp t + Real.exp (-t) := add_pos (Real.exp_pos t) (Real.exp_pos (-t))
  rw [Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq,
    div_div_div_cancel_right₀ (by norm_num : (2 : ℝ) ≠ 0), div_le_iff₀ hden_pos]
  dsimp only [f] at hft; linarith

theorem softmax_isProbDist {V : Type*} [Fintype V] [Nonempty V] (β : ℝ) (z : V → ℝ) :
    IsProbDist (softmax β z) :=
  ⟨fun v => (softmax_pos β z v).le, softmax_sum_one β z⟩

/-- **Exact Sharp Nonlinear Softmax-to-TV Oscillation Bound (`TV ≤ tanh(β osc(z₂ - z₁) / 4)`):** -/
theorem softmax_tvDist_le_tanh_osc {V : Type*} [Fintype V] [Nonempty V]
    {β : ℝ} (hβ : 0 ≤ β) (z₁ z₂ : V → ℝ) :
    tvDist (softmax β z₁) (softmax β z₂) ≤ Real.tanh (β * vecOsc (fun v => z₂ v - z₁ v) / 4) := by
  have hp0 : ∀ v : V, 0 < softmax β z₁ v := fun v => softmax_pos β z₁ v
  have hq0 : ∀ v : V, 0 < softmax β z₂ v := fun v => softmax_pos β z₂ v
  rw [tvDist_symm]
  refine birkhoff_hopf_tv_le_tanh (softmax β z₂) (softmax β z₁)
    hq0 hp0 (softmax_sum_one β z₂) (softmax_sum_one β z₁) fun j k => ?_
  have hlog : ∀ (z : V → ℝ) (v : V),
      Real.log (softmax β z v) = β * z v - Real.log (∑ w : V, Real.exp (β * z w)) := fun z v => by
    unfold softmax; rw [Real.log_div (Real.exp_pos _).ne' (softmax_denom_pos β z).ne', Real.log_exp]
  rw [Real.log_div (hq0 j).ne' (hp0 j).ne', Real.log_div (hq0 k).ne' (hp0 k).ne',
    hlog z₂ j, hlog z₁ j, hlog z₂ k, hlog z₁ k]
  have hrew : (β * z₂ j - Real.log (∑ w : V, Real.exp (β * z₂ w)) -
      (β * z₁ j - Real.log (∑ w : V, Real.exp (β * z₁ w)))) -
      (β * z₂ k - Real.log (∑ w : V, Real.exp (β * z₂ w)) -
      (β * z₁ k - Real.log (∑ w : V, Real.exp (β * z₁ w)))) =
      β * ((z₂ j - z₁ j) - (z₂ k - z₁ k)) := by ring
  rw [hrew]
  have hdiff : (z₂ j - z₁ j) - (z₂ k - z₁ k) ≤ vecOsc (fun v => z₂ v - z₁ v) := by
    unfold vecOsc
    linarith [Finset.le_sup' (fun v : V => z₂ v - z₁ v) (Finset.mem_univ j),
      Finset.inf'_le (fun v : V => z₂ v - z₁ v) (Finset.mem_univ k)]
  have hmul := mul_le_mul_of_nonneg_left hdiff hβ
  linarith

/-- **Exact Sharp Softmax-to-TV Lipschitz Lemma (`TV(softmax β z₁, softmax β z₂) ≤ (β / 2) ‖z₁ - z₂‖_∞`):** -/
theorem softmax_tvDist_le_half_beta_linf {V : Type*} [Fintype V] [Nonempty V]
    {β : ℝ} (hβ : 0 ≤ β) (z₁ z₂ : V → ℝ) :
    tvDist (softmax β z₁) (softmax β z₂) ≤ (β / 2) * linfDist z₁ z₂ := by
  have h1 := softmax_tvDist_le_tanh_osc hβ z₁ z₂
  have h2 := tanh_le_self_of_nonneg (show 0 ≤ β * vecOsc (fun v => z₂ v - z₁ v) / 4 from
    div_nonneg (mul_nonneg hβ (vecOsc_nonneg _)) (by norm_num))
  have hosc : vecOsc (fun v => z₂ v - z₁ v) ≤ 2 * linfDist z₁ z₂ := by
    have h := vecOsc_le_two_mul_linfNorm (fun v => z₂ v - z₁ v)
    rwa [show linfNorm (fun v => z₂ v - z₁ v) = linfDist z₁ z₂ from linfDist_symm z₂ z₁] at h
  have hmul := mul_le_mul_of_nonneg_left hosc (by linarith : 0 ≤ β / 4)
  linarith

/-- Exact sharpness witness on `Fin 2`: `TV = tanh(β δ / 2)` at `‖z₁ - z₂‖_∞ = δ`. -/
theorem softmax_tvDist_tanh_sharp_witness {β δ : ℝ} (hβ : 0 ≤ β) (hδ : 0 ≤ δ) :
    let z₁ : Fin 2 → ℝ := ![-(δ / 2), δ / 2]
    let z₂ : Fin 2 → ℝ := ![δ / 2, -(δ / 2)]
    linfDist z₁ z₂ = δ ∧ tvDist (softmax β z₁) (softmax β z₂) = Real.tanh (β * δ / 2) := by
  intro z₁ z₂
  have hlinf : linfDist z₁ z₂ = δ := by
    refine le_antisymm (linfNorm_le_of_forall fun i => ?_) ?_
    · fin_cases i
      · change |z₁ 0 - z₂ 0| ≤ δ; simp only [z₁, z₂, Matrix.cons_val_zero]
        rw [show -(δ / 2) - δ / 2 = -δ by ring, abs_neg, abs_of_nonneg hδ]
      · change |z₁ 1 - z₂ 1| ≤ δ; simp only [z₁, z₂, Matrix.cons_val_one, Matrix.cons_val_zero]
        rw [show δ / 2 - -(δ / 2) = δ by ring, abs_of_nonneg hδ]
    · have h0 := le_linfNorm (fun v => z₁ v - z₂ v) 0
      simp only [z₁, z₂, Matrix.cons_val_zero] at h0
      rwa [show -(δ / 2) - δ / 2 = -δ by ring, abs_neg, abs_of_nonneg hδ] at h0
  have htv : tvDist (softmax β z₁) (softmax β z₂) = Real.tanh (β * δ / 2) := by
    unfold tvDist softmax; rw [Fin.sum_univ_two, Fin.sum_univ_two, Fin.sum_univ_two]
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
      div_div_div_cancel_right₀ (by norm_num : (2 : ℝ) ≠ 0)]; ring
  exact ⟨hlinf, htv⟩

/-! ### Autoregressive Trajectory TV Coupling, QIF Drift & Master 4-Grain Composition -/

abbrev ARPolicy (V : Type*) := (t : ℕ) → (Fin t → V) → V → ℝ

def IsValidARPolicy {V : Type*} [Fintype V] (P : ARPolicy V) : Prop :=
  ∀ (t : ℕ) (h : Fin t → V), IsProbDist (P t h)

def trajProb {V : Type*} (P : ARPolicy V) : (T : ℕ) → (Fin T → V) → ℝ
  | 0, _ => 1
  | T + 1, y => trajProb P T (fun i => y i.castSucc) * P T (fun i => y i.castSucc) (y (Fin.last T))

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
        |trajProb P T h - trajProb Q T h| * Q T h v + trajProb P T h * |P T h v - Q T h v| := fun h v => by
    rw [show trajProb P T h * P T h v - trajProb Q T h * Q T h v =
        (trajProb P T h - trajProb Q T h) * Q T h v + trajProb P T h * (P T h v - Q T h v) by ring]
    exact (abs_add_le _ _).trans_eq (by
      rw [abs_mul, abs_mul, abs_of_nonneg ((hQ T h).1 v), abs_of_nonneg (hPdist.1 h)])
  have hsum_v : ∀ h : Fin T → V,
      ∑ v : V, |trajProb P T h * P T h v - trajProb Q T h * Q T h v| ≤
        |trajProb P T h - trajProb Q T h| + trajProb P T h * ∑ v : V, |P T h v - Q T h v| := fun h =>
    calc ∑ v : V, |trajProb P T h * P T h v - trajProb Q T h * Q T h v|
        ≤ ∑ v : V, (|trajProb P T h - trajProb Q T h| * Q T h v +
            trajProb P T h * |P T h v - Q T h v|) := Finset.sum_le_sum fun v _ => hpt h v
      _ = |trajProb P T h - trajProb Q T h| + trajProb P T h * ∑ v : V, |P T h v - Q T h v| := by
          rw [Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum, (hQ T h).2, mul_one]
  have hsum_all := (Finset.sum_le_sum fun h (_ : h ∈ Finset.univ) => hsum_v h).trans_eq Finset.sum_add_distrib
  have hfactor : ∑ h : Fin T → V, trajProb P T h * ((1 / 2 : ℝ) * ∑ v : V, |P T h v - Q T h v|) =
      (1 / 2 : ℝ) * ∑ h : Fin T → V, trajProb P T h * ∑ v : V, |P T h v - Q T h v| := by
    rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun _ _ => by ring
  rw [hfactor]; linarith

/-- **Exact Telescoping Trajectory TV Coupling Bound:** -/
theorem autoregressive_tv_telescoping_bound {V : Type*} [Fintype V] {P Q : ARPolicy V}
    (hP : IsValidARPolicy P) (hQ : IsValidARPolicy Q) :
    ∀ T : ℕ,
      tvDist (trajProb P T) (trajProb Q T) ≤
        ∑ t : Fin T, ∑ h : Fin t.val → V, trajProb P t.val h * tvDist (P t.val h) (Q t.val h)
  | 0 => by rw [show trajProb P 0 = trajProb Q 0 from rfl, tvDist_self]; simp
  | T + 1 => by
    rw [Fin.sum_univ_castSucc]; simp only [Fin.val_castSucc, Fin.val_last]
    exact (tvDist_trajProb_succ_le hP hQ T).trans
      (add_le_add (autoregressive_tv_telescoping_bound hP hQ T) le_rfl)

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

def arTrajChannel {X V : Type*} (P : X → ARPolicy V) (T : ℕ) : X → (Fin T → V) → ℝ :=
  fun x => trajProb (P x) T

def arPatternChannel {X V Q_pat : Type*} [Fintype V] [DecidableEq Q_pat]
    (P : X → ARPolicy V) (T : ℕ) (π : (Fin T → V) → Q_pat) : X → Q_pat → ℝ :=
  channelComp (arTrajChannel P T) (detGarbling π)

theorem autoregressive_qif_uniform_step_drift_bound {X V Q_pat W : Type*}
    [Fintype X] [Fintype V] [Fintype Q_pat] [Fintype W] [Nonempty W] [DecidableEq Q_pat]
    {μ : X → ℝ} (hμ : IsProbDist μ) {P Q : X → ARPolicy V}
    (hP : ∀ x : X, IsValidARPolicy (P x)) (hQ : ∀ x : X, IsValidARPolicy (Q x))
    {T : ℕ} (π : (Fin T → V) → Q_pat)
    (g : W → X → ℝ) {Mg ε : ℝ} (hMg0 : 0 ≤ Mg) (hMg : ∀ w x, |g w x| ≤ Mg)
    (hε : ∀ (x : X) (t : ℕ) (h : Fin t → V), tvDist (P x t h) (Q x t h) ≤ ε) :
    |postGVuln μ (arTrajChannel P T) g - postGVuln μ (arTrajChannel Q T) g| ≤ 2 * Mg * ((T : ℝ) * ε) ∧
    |postGVuln μ (arPatternChannel P T π) g - postGVuln μ (arPatternChannel Q T π) g| ≤
      2 * Mg * ((T : ℝ) * ε) := by
  have htraj_tv : ∀ x : X, tvDist (arTrajChannel P T x) (arTrajChannel Q T x) ≤ (T : ℝ) * ε :=
    fun x => autoregressive_tv_uniform_step_bound (hP x) (hQ x) (hε x) T
  have hpat_tv : ∀ x : X,
      tvDist (arPatternChannel P T π x) (arPatternChannel Q T π x) ≤ (T : ℝ) * ε := fun x =>
    le_trans (tvDist_channelComp_le (arTrajChannel P T) (arTrajChannel Q T)
      (detGarbling_isStochasticChannel π) x) (htraj_tv x)
  exact ⟨postGVuln_tv_stability_uniform hμ (arTrajChannel P T) (arTrajChannel Q T) g hMg0 hMg htraj_tv,
    postGVuln_tv_stability_uniform hμ (arPatternChannel P T π) (arPatternChannel Q T π) g hMg0 hMg hpat_tv⟩

def softmaxARPolicy {V : Type*} [Fintype V] (β : ℝ)
    (Z : (t : ℕ) → (Fin t → V) → V → ℝ) : ARPolicy V :=
  fun t h => softmax β (Z t h)

theorem softmaxARPolicy_isValid {V : Type*} [Fintype V] [Nonempty V] (β : ℝ)
    (Z : (t : ℕ) → (Fin t → V) → V → ℝ) : IsValidARPolicy (softmaxARPolicy β Z) :=
  fun t h => softmax_isProbDist β (Z t h)

/-- **Master 4-Grain Micro-to-Macro Stability Theorem:**
Chains raw depth-`L` layerwise weight perturbations `{eps ℓ}` → readout logit drift `Δ_z` →
token-level Softmax TV `(β/2) Δ_z` → `T`-token trajectory & coarse-pattern probability drift
`T (β/2) Δ_z` → raw and coarse-pattern QIF `g`-vulnerability drift `M_g T β Δ_z`. -/
theorem master_micro_to_macro_4grain_stability
    {E X V Q_pat W : Type*} [NormedAddCommGroup E]
    [Fintype X] [Fintype V] [Nonempty V] [Fintype Q_pat] [Fintype W] [Nonempty W] [DecidableEq Q_pat]
    {L : ℕ} (f f' : Fin L → (E → E)) (Lip eps : Fin L → ℝ)
    (hLip : ∀ ℓ, 0 ≤ Lip ℓ) (heps_nn : ∀ ℓ, 0 ≤ eps ℓ)
    (hL : ∀ (ℓ : Fin L) (x y : E), ‖f ℓ x - f ℓ y‖ ≤ Lip ℓ * ‖x - y‖)
    (heps : ∀ (ℓ : Fin L) (y : E), ‖f' ℓ y - f ℓ y‖ ≤ eps ℓ)
    (readout : E → V → ℝ) {L_out : ℝ} (hLout : 0 ≤ L_out)
    (hread : ∀ (a b : E) (v : V), |readout a v - readout b v| ≤ L_out * ‖a - b‖)
    (emb emb' : X → (t : ℕ) → (Fin t → V) → E) {δ₀ : ℝ}
    (hδ : ∀ (x : X) (t : ℕ) (h : Fin t → V), ‖emb' x t h - emb x t h‖ ≤ δ₀)
    {β : ℝ} (hβ : 0 ≤ β) {μ : X → ℝ} (hμ : IsProbDist μ)
    {T : ℕ} (π : (Fin T → V) → Q_pat)
    (g : W → X → ℝ) {Mg : ℝ} (hMg0 : 0 ≤ Mg) (hMg : ∀ w x, |g w x| ≤ Mg) :
    let Δ_z : ℝ := L_out * ((∏ ℓ : Fin L, (1 + Lip ℓ)) * (δ₀ + ∑ ℓ : Fin L, eps ℓ))
    let Z : X → (t : ℕ) → (Fin t → V) → V → ℝ := fun x t h => readout (resStackEval f (emb x t h))
    let Z' : X → (t : ℕ) → (Fin t → V) → V → ℝ := fun x t h => readout (resStackEval f' (emb' x t h))
    let P : X → ARPolicy V := fun x => softmaxARPolicy β (Z x)
    let Q : X → ARPolicy V := fun x => softmaxARPolicy β (Z' x)
    (∀ (x : X) (t : ℕ) (h : Fin t → V), linfDist (Z x t h) (Z' x t h) ≤ Δ_z) ∧
    (∀ (x : X) (t : ℕ) (h : Fin t → V), tvDist (P x t h) (Q x t h) ≤ (β / 2) * Δ_z) ∧
    (∀ (x : X), tvDist (trajProb (P x) T) (trajProb (Q x) T) ≤ (T : ℝ) * ((β / 2) * Δ_z) ∧
      ∀ B : Finset (Fin T → V),
        |∑ y ∈ B, trajProb (P x) T y - ∑ y ∈ B, trajProb (Q x) T y| ≤
          (T : ℝ) * ((β / 2) * Δ_z)) ∧
    (|postGVuln μ (arTrajChannel P T) g - postGVuln μ (arTrajChannel Q T) g| ≤
        Mg * (T : ℝ) * β * Δ_z ∧
      |postGVuln μ (arPatternChannel P T π) g - postGVuln μ (arPatternChannel Q T π) g| ≤
        Mg * (T : ℝ) * β * Δ_z) := by
  intro Δ_z Z Z' P Q
  classical
  have hΔ_pt : ∀ (x : X) (t : ℕ) (h : Fin t → V) (v : V), |Z x t h v - Z' x t h v| ≤ Δ_z := fun x t h v => by
    have hst := depth_L_residual_drift_uniform_product f f' Lip eps hLip heps_nn hL heps (hδ x t h)
    have hr := hread (resStackEval f (emb x t h)) (resStackEval f' (emb' x t h)) v
    rw [norm_sub_rev] at hr
    exact le_trans hr (mul_le_mul_of_nonneg_left hst hLout)
  have hstep : ∀ (x : X) (t : ℕ) (h : Fin t → V), tvDist (P x t h) (Q x t h) ≤ (β / 2) * Δ_z :=
    fun x t h => le_trans (softmax_tvDist_le_half_beta_linf hβ (Z x t h) (Z' x t h))
      (mul_le_mul_of_nonneg_left (linfNorm_le_of_forall (hΔ_pt x t h)) (by linarith))
  have htraj : ∀ x : X, tvDist (trajProb (P x) T) (trajProb (Q x) T) ≤ (T : ℝ) * ((β / 2) * Δ_z) :=
    fun x => autoregressive_tv_uniform_step_bound
      (softmaxARPolicy_isValid β (Z x)) (softmaxARPolicy_isValid β (Z' x)) (hstep x) T
  have hqif := autoregressive_qif_uniform_step_drift_bound hμ
    (fun x => softmaxARPolicy_isValid β (Z x)) (fun x => softmaxARPolicy_isValid β (Z' x))
    π g hMg0 hMg hstep
  rw [show 2 * Mg * ((T : ℝ) * ((β / 2) * Δ_z)) = Mg * (T : ℝ) * β * Δ_z by ring] at hqif
  exact ⟨fun x t h => linfNorm_le_of_forall (hΔ_pt x t h), hstep,
    fun x => ⟨htraj x, fun B => le_trans
      (abs_event_prob_sub_le_tvDist (trajProb_isProbDist (softmaxARPolicy_isValid β (Z x)) T)
        (trajProb_isProbDist (softmaxARPolicy_isValid β (Z' x)) T) B) (htraj x)⟩,
    hqif⟩

/-- **Subspace-Firewalled Low-Rank Edit Exact Zero-Macro-Drift Corollary:**
Whenever a rank-`r` output-projection perturbation `Wd' = Wd + scale • (B * A)` satisfies the
readout firewall `∀ v, Bᵀ *ᵥ (W_out v) = 0`, EVERY grain (logits, `T`-token trajectory TV,
coarse-pattern probabilities, and raw/quotient QIF `g`-vulnerability) suffers **exact zero drift**. -/
theorem firewalled_lowRank_end_to_end_zero_macro_drift
    {X V Q_pat W : Type*} [Fintype X] [Fintype V] [Nonempty V] [Fintype Q_pat] [Fintype W]
    [Nonempty W] [DecidableEq Q_pat]
    {m p r : ℕ} (Wd : Matrix (Fin p) (Fin m) ℝ)
    (scale : ℝ) (B : Matrix (Fin p) (Fin r) ℝ) (A : Matrix (Fin r) (Fin m) ℝ)
    (W_out : V → (Fin p → ℝ)) (hfw : ∀ v : V, Bᵀ.mulVec (W_out v) = 0)
    (hidden : X → (t : ℕ) → (Fin t → V) → (Fin m → ℝ))
    (β : ℝ) (μ : X → ℝ) {T : ℕ} (π : (Fin T → V) → Q_pat) (g : W → X → ℝ) :
    let Wd' : Matrix (Fin p) (Fin m) ℝ := Wd + scale • (B * A)
    let Z : X → (t : ℕ) → (Fin t → V) → V → ℝ := fun x t h v => dotProduct (W_out v) (Wd.mulVec (hidden x t h))
    let Z' : X → (t : ℕ) → (Fin t → V) → V → ℝ := fun x t h v => dotProduct (W_out v) (Wd'.mulVec (hidden x t h))
    let P : X → ARPolicy V := fun x => softmaxARPolicy β (Z x)
    let Q : X → ARPolicy V := fun x => softmaxARPolicy β (Z' x)
    (∀ x t h, linfDist (Z x t h) (Z' x t h) = 0) ∧
    (∀ x, tvDist (arTrajChannel P T x) (arTrajChannel Q T x) = 0) ∧
    (∀ x (E_pat : Finset (Fin T → V)),
      ∑ y ∈ E_pat, trajProb (P x) T y = ∑ y ∈ E_pat, trajProb (Q x) T y) ∧
    postGVuln μ (arTrajChannel P T) g = postGVuln μ (arTrajChannel Q T) g ∧
    postGVuln μ (arPatternChannel P T π) g = postGVuln μ (arPatternChannel Q T π) g := by
  intro Wd' Z Z' P Q
  have hZ_eq : Z' = Z := funext fun x => funext fun t => funext fun h => funext fun v => by
    dsimp only [Z, Z', Wd']
    have hterm : dotProduct (W_out v) ((B * A).mulVec (hidden x t h)) = 0 := by
      rw [← Matrix.mulVec_mulVec, Matrix.dotProduct_mulVec,
        show Matrix.vecMul (W_out v) B = Bᵀ.mulVec (W_out v) by
          ext j; simp [Matrix.vecMul, Matrix.mulVec, dotProduct, mul_comm],
        hfw v, zero_dotProduct]
    rw [Matrix.add_mulVec, dotProduct_add, Matrix.smul_mulVec, dotProduct_smul, hterm, smul_zero, add_zero]
  have hPQ : Q = P := by dsimp only [P, Q]; rw [hZ_eq]
  exact ⟨fun x t h => by rw [hZ_eq, linfDist_self],
    fun x => by rw [hPQ, tvDist_self],
    fun x E_pat => by rw [hPQ], by rw [hPQ], by rw [hPQ]⟩

end EndToEndFourGrainStability

/-! ## Part V: Scale–Capacity–Emergence Dichotomy & Compositional Scaling Thresholds -/

section ScaleCapacityEmergence

/-- Zaslavsky hyperplane-arrangement chamber ceiling `Z(m, d) = ∑_{k=0}^d C(m, k)`. -/
def zaslavskySum (m d : ℕ) : ℕ :=
  ∑ k ∈ Finset.range (d + 1), Nat.choose m k

/-- A stochastic channel `T : X → X → ℝ` is `K`-chamber factored via `φ : X → Fin K` if micro-states
in the same chamber share identical transition rows. -/
def IsChamberFactored {X : Type*} (K : ℕ) (φ : X → Fin K) (T : X → X → ℝ) : Prop :=
  ∀ x₁ x₂ : X, φ x₁ = φ x₂ → T x₁ = T x₂

theorem pigeonhole_chamber_aliasing_of_lt_card {X : Type*} [Fintype X] {K : ℕ}
    (hlt : K < Fintype.card X) (φ : X → Fin K) (T : X → X → ℝ)
    (hfac : IsChamberFactored K φ T) :
    ∃ x₁ x₂ : X, x₁ ≠ x₂ ∧ φ x₁ = φ x₂ ∧ T x₁ = T x₂ := by
  have hcard : Fintype.card (Fin K) < Fintype.card X := by simpa [Fintype.card_fin] using hlt
  obtain ⟨x₁, x₂, hne, heq⟩ := Fintype.exists_ne_map_eq_of_card_lt φ hcard
  exact ⟨x₁, x₂, hne, heq, hfac x₁ x₂ heq⟩

private lemma chamber_fiber_mi_le_ent {X : Type*} [Fintype X] {K : ℕ}
    (hn : 2 ≤ Fintype.card X) (φ : X → Fin K) (T : X → X → ℝ)
    (hT : IsStochasticChannel T) (hfac : IsChamberFactored K φ T) :
    let p : Fin K → ℝ := fun k => ((Finset.univ.filter (fun x : X => φ x = k)).card : ℝ) / (Fintype.card X : ℝ)
    IsProbDist p ∧ shannonEnt (meanEffect T) - meanRowEnt T ≤ shannonEnt p := by
  classical
  have hn_pos : (0 : ℝ) < (Fintype.card X : ℝ) := by exact_mod_cast (show 0 < Fintype.card X by omega)
  let fiber : Fin K → Finset X := fun k => Finset.univ.filter (fun x : X => φ x = k)
  let p : Fin K → ℝ := fun k => ((fiber k).card : ℝ) / (Fintype.card X : ℝ)
  have hp : IsProbDist p := ⟨fun _ => by dsimp [p]; positivity, by
    dsimp [p]; rw [← Finset.sum_div]
    have hsum : ∑ k : Fin K, (fiber k).card = Fintype.card X := by
      simpa [fiber] using (Finset.card_eq_sum_card_fiberwise (f := φ)
        (s := Finset.univ) (t := Finset.univ) (fun x _ => Finset.mem_univ (φ x))).symm
    rw [show ∑ k : Fin K, ((fiber k).card : ℝ) = (Fintype.card X : ℝ) from by exact_mod_cast hsum,
      div_self hn_pos.ne']⟩
  have hfib_pos : ∀ x : X, 0 < p (φ x) := fun x => by
    have hx_mem : x ∈ fiber (φ x) := Finset.mem_filter.mpr ⟨Finset.mem_univ x, rfl⟩
    exact div_pos (by exact_mod_cast Finset.card_pos.mpr ⟨x, hx_mem⟩) hn_pos
  have hme_ge : ∀ x y : X, p (φ x) * T x y ≤ meanEffect T y := fun x y => by
    have hconst : ∑ x' ∈ fiber (φ x), T x' y = ((fiber (φ x)).card : ℝ) * T x y := by
      rw [Finset.sum_congr rfl (fun x' hx' => congrFun (hfac x' x (Finset.mem_filter.mp hx').2) y),
        Finset.sum_const, nsmul_eq_mul]
    have hsub := Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ (fiber (φ x)))
      (fun x' _ _ => (hT x').1 y)
    unfold meanEffect; dsimp only [p]
    have hm := mul_le_mul_of_nonneg_left (hconst ▸ hsub) (by positivity : (0 : ℝ) ≤ 1 / (Fintype.card X : ℝ))
    linarith [show (1 / (Fintype.card X : ℝ)) * (((fiber (φ x)).card : ℝ) * T x y) =
      ((fiber (φ x)).card : ℝ) / (Fintype.card X : ℝ) * T x y by ring]
  have hrow : ∀ x : X, -shannonEnt (T x) - ∑ y : X, T x y * Real.log (meanEffect T y) ≤ -Real.log (p (φ x)) := fun x => by
    have hpt : ∀ y : X, T x y * Real.log (T x y) - T x y * Real.log (meanEffect T y) ≤ -(T x y * Real.log (p (φ x))) := fun y => by
      rcases eq_or_lt_of_le ((hT x).1 y) with h0 | hpos
      · rw [← h0]; simp
      · have hlog := Real.log_le_log (mul_pos (hfib_pos x) hpos) (hme_ge x y)
        rw [Real.log_mul (hfib_pos x).ne' hpos.ne'] at hlog
        have := mul_le_mul_of_nonneg_left (show Real.log (T x y) - Real.log (meanEffect T y) ≤ -Real.log (p (φ x)) by linarith) hpos.le
        linarith
    have hsum := Finset.sum_le_sum fun y (_ : y ∈ Finset.univ) => hpt y
    rw [Finset.sum_sub_distrib, Finset.sum_neg_distrib, ← Finset.sum_mul, (hT x).2, one_mul] at hsum
    unfold shannonEnt; linarith
  have havg := mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun x (_ : x ∈ Finset.univ) => hrow x) (by positivity : (0 : ℝ) ≤ 1 / (Fintype.card X : ℝ))
  have hlhs : (1 / (Fintype.card X : ℝ)) * ∑ x : X, (-shannonEnt (T x) - ∑ y : X, T x y * Real.log (meanEffect T y)) =
      shannonEnt (meanEffect T) - meanRowEnt T := by
    rw [Finset.sum_sub_distrib, Finset.sum_neg_distrib, mul_sub]
    have h2 : (1 / (Fintype.card X : ℝ)) * ∑ x : X, ∑ y : X, T x y * Real.log (meanEffect T y) = -shannonEnt (meanEffect T) := by
      unfold shannonEnt meanEffect; rw [Finset.sum_comm, Finset.mul_sum, neg_neg]
      exact Finset.sum_congr rfl fun _ _ => by rw [← Finset.sum_mul]; ring
    rw [h2]; unfold meanRowEnt; ring
  have hrhs : (1 / (Fintype.card X : ℝ)) * ∑ x : X, (-Real.log (p (φ x))) = shannonEnt p := by
    rw [Finset.sum_neg_distrib, mul_neg]
    have hfib_sum : ∑ x : X, Real.log (p (φ x)) = ∑ k : Fin K, ((fiber k).card : ℝ) * Real.log (p k) := by
      rw [← Finset.sum_fiberwise_of_maps_to (g := φ) (s := Finset.univ) (t := Finset.univ)
        (fun x _ => Finset.mem_univ (φ x))]
      exact Finset.sum_congr rfl fun k _ => by
        rw [Finset.sum_congr rfl (fun x hx => by rw [(Finset.mem_filter.mp hx).2]), Finset.sum_const, nsmul_eq_mul]
    rw [hfib_sum, Finset.mul_sum]; unfold shannonEnt
    exact congrArg Neg.neg (Finset.sum_congr rfl fun _ _ => by dsimp only [p]; ring)
  exact ⟨hp, by rwa [hlhs, hrhs] at havg⟩

/-- **Information-Theoretic `K`-Chamber Capacity Ceiling on CE 2.0 `CP`:**
`causalPrimitives T ≤ log K / log |X|`. -/
theorem causalPrimitives_le_log_ratio_of_chamber_factored {X : Type*} [Fintype X] {K : ℕ}
    (hK : 1 ≤ K) (hn : 2 ≤ Fintype.card X) (φ : X → Fin K) (T : X → X → ℝ)
    (hT : IsStochasticChannel T) (hfac : IsChamberFactored K φ T) :
    causalPrimitives T ≤ Real.log (K : ℝ) / Real.log (Fintype.card X : ℝ) := by
  have hlogX_pos : 0 < Real.log (Fintype.card X : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card X by omega))
  obtain ⟨hp, hmi⟩ := chamber_fiber_mi_le_ent hn φ T hT hfac
  have hent_le := shannonEnt_le_log_card hp (by simpa [Fintype.card_fin] using hK)
  simp only [Fintype.card_fin] at hent_le
  rw [causalPrimitives_eq_mi_div_log]
  exact div_le_div_of_nonneg_right (le_trans hmi hent_le) hlogX_pos.le

/-- **Zaslavsky Aliasing `CP` Ceiling (`zaslavskySum m d < |X| ⇒ CP(T) < 1`):** -/
theorem zaslavsky_aliasing_cp_ceiling {X : Type*} [Fintype X] {m d K : ℕ}
    (hK : 1 ≤ K) (hKZ : K ≤ zaslavskySum m d) (hlt : zaslavskySum m d < Fintype.card X)
    (φ : X → Fin K) (T : X → X → ℝ) (hT : IsStochasticChannel T)
    (hfac : IsChamberFactored K φ T) :
    causalPrimitives T ≤ Real.log (zaslavskySum m d : ℝ) / Real.log (Fintype.card X : ℝ) ∧
      causalPrimitives T < 1 := by
  have hlogX_pos : 0 < Real.log (Fintype.card X : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card X by omega))
  have hbase := causalPrimitives_le_log_ratio_of_chamber_factored hK (by omega) φ T hT hfac
  have hlog_KZ : Real.log (K : ℝ) ≤ Real.log (zaslavskySum m d : ℝ) :=
    Real.log_le_log (by exact_mod_cast (show 0 < K by omega)) (by exact_mod_cast hKZ)
  have hlog_ZX : Real.log (zaslavskySum m d : ℝ) < Real.log (Fintype.card X : ℝ) :=
    Real.log_lt_log (by exact_mod_cast (show 0 < zaslavskySum m d by omega)) (by exact_mod_cast hlt)
  have hle := le_trans hbase (div_le_div_of_nonneg_right hlog_KZ hlogX_pos.le)
  exact ⟨hle, lt_of_le_of_lt hle ((div_lt_one hlogX_pos).mpr hlog_ZX)⟩

theorem emergentComplexity_two_scale_pos {a : ℝ} (ha0 : 0 < a) (ha1 : a < 1) :
    let w : Fin 2 → ℝ := ![a, 1 - a]
    IsProbDist w ∧ 0 < emergentComplexity 1 w ∧ emergentComplexity 1 w ≤ Real.log 2 := by
  intro w
  have hw : IsProbDist w :=
    ⟨fun i => by fin_cases i <;> dsimp [w] <;> linarith, by rw [Fin.sum_univ_two]; dsimp [w]; ring⟩
  have hpos : 0 < emergentComplexity 1 w := by
    unfold emergentComplexity shannonEnt; rw [Fin.sum_univ_two]
    dsimp only [w, Matrix.cons_val_zero, Matrix.cons_val_one]
    linarith [mul_neg_of_pos_of_neg ha0 (Real.log_neg ha0 ha1),
      mul_neg_of_pos_of_neg (show 0 < 1 - a by linarith)
        (Real.log_neg (show 0 < 1 - a by linarith) (show 1 - a < 1 by linarith))]
  simpa using ⟨hw, hpos, (emergentComplexity_bounds hw).2⟩

/-- **Capacity-Induced Macro Emergence vs. Post-Threshold Micro Refinement:**
Sub-threshold capacity (`|M| ≤ Z(m₁, d) < |X|`) forces strictly positive macro emergence
`ΔCP ≥ 1 - log Z(m₁, d) / log |X| > 0`, while crossing `|X| ≤ Z(m₂, d)` unlocks exact micro
resolution (`CP = 1`, `ΔCP = 0`, `EC = 0`). -/
theorem capacity_induced_macro_emergence_and_micro_refinement
    {X M : Type*} [Fintype X] [DecidableEq X] [Fintype M] [DecidableEq M]
    {m₁ m₂ d K : ℕ} (hM2 : 2 ≤ Fintype.card M)
    (hMZ : Fintype.card M ≤ zaslavskySum m₁ d) (hZX : zaslavskySum m₁ d < Fintype.card X)
    (hXZ₂ : Fintype.card X ≤ zaslavskySum m₂ d) (hK : 1 ≤ K) (hKZ : K ≤ zaslavskySum m₁ d)
    (φ_micro : X → Fin K) (T_micro : X → X → ℝ) (hTm : IsStochasticChannel T_micro)
    (hfac_m : IsChamberFactored K φ_micro T_micro) (eM : M ≃ M) :
    let T_macro : M → M → ℝ := fun a b => if b = eM a then 1 else 0
    (0 < 1 - Real.log (zaslavskySum m₁ d : ℝ) / Real.log (Fintype.card X : ℝ) ∧
      1 - Real.log (zaslavskySum m₁ d : ℝ) / Real.log (Fintype.card X : ℝ) ≤
        causalPrimitives T_macro - causalPrimitives T_micro ∧
      (0 < causalPrimitives T_micro →
        0 < emergentComplexity 1 ![causalPrimitives T_micro,
          causalPrimitives T_macro - causalPrimitives T_micro])) ∧
    (∃ (φ_full : X → Fin (zaslavskySum m₂ d)) (T_full : X → X → ℝ),
      Function.Injective φ_full ∧ IsStochasticChannel T_full ∧
      IsChamberFactored (zaslavskySum m₂ d) φ_full T_full ∧
      causalPrimitives T_full = 1 ∧ causalPrimitives T_macro - causalPrimitives T_full = 0 ∧
      emergentComplexity 1 ![causalPrimitives T_full,
        causalPrimitives T_macro - causalPrimitives T_full] = 0) := by
  intro T_macro
  have hM_cp : causalPrimitives T_macro = 1 := (causalPrimitives_eq_one_of_perm eM hM2).2.2
  have hceil := zaslavsky_aliasing_cp_ceiling hK hKZ hZX φ_micro T_micro hTm hfac_m
  have hlogX_pos : 0 < Real.log (Fintype.card X : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card X by omega))
  have hgap_pos : 0 < 1 - Real.log (zaslavskySum m₁ d : ℝ) / Real.log (Fintype.card X : ℝ) := by
    have hlt : Real.log (zaslavskySum m₁ d : ℝ) < Real.log (Fintype.card X : ℝ) :=
      Real.log_lt_log (by exact_mod_cast (show 0 < zaslavskySum m₁ d by omega)) (by exact_mod_cast hZX)
    linarith [(div_lt_one hlogX_pos).mpr hlt]
  refine ⟨⟨hgap_pos, by linarith [hceil.1], fun hpos => by
      rw [hM_cp]; exact (emergentComplexity_two_scale_pos hpos hceil.2).2.1⟩, ?_⟩
  let φ_full : X → Fin (zaslavskySum m₂ d) := fun x => Fin.castLE hXZ₂ (Fintype.equivFin X x)
  let T_full : X → X → ℝ := fun x y => if y = x then 1 else 0
  have hinj : Function.Injective φ_full := fun _ _ h =>
    (Fintype.equivFin X).injective (Fin.castLE_injective hXZ₂ h)
  have hcp_f : causalPrimitives T_full = 1 :=
    (causalPrimitives_eq_one_of_perm (Equiv.refl X) (by omega)).2.2
  have hzero_ec : emergentComplexity 1 ![causalPrimitives T_full,
      causalPrimitives T_macro - causalPrimitives T_full] = 0 := by
    rw [show (![causalPrimitives T_full, causalPrimitives T_macro - causalPrimitives T_full] : Fin 2 → ℝ) =
      fun i => if i = (0 : Fin 2) then (1 : ℝ) else 0 from funext fun i => by fin_cases i <;> simp [hcp_f, hM_cp]]
    exact emergentComplexity_single_scale_zero (k := 1) (0 : Fin 2)
  exact ⟨φ_full, T_full, hinj,
    fun _ => ⟨fun _ => by dsimp [T_full]; split_ifs <;> norm_num, by simp [T_full]⟩,
    fun _ _ h => by rw [hinj h], hcp_f, by linarith, hzero_ec⟩

/-! ### Smooth-Loss to Sharp-Emergence Compositional Slope & Critical Scale Thresholds -/

def trajSuccess (ε : ℝ) (T : ℕ) : ℝ := (1 - ε) ^ T

def halfSuccessErr (T : ℕ) : ℝ := 1 - (1 / 2 : ℝ) ^ ((1 : ℝ) / (T : ℝ))

theorem trajSuccess_halfSuccessErr {T : ℕ} (hT : 1 ≤ T) :
    trajSuccess (halfSuccessErr T) T = (1 : ℝ) / 2 := by
  unfold trajSuccess halfSuccessErr
  have hT_ne : (T : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  rw [show 1 - (1 - (1 / 2 : ℝ) ^ ((1 : ℝ) / (T : ℝ))) = (1 / 2 : ℝ) ^ ((1 : ℝ) / (T : ℝ)) by ring,
    ← Real.rpow_natCast, ← Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 1 / 2),
    one_div_mul_cancel hT_ne, Real.rpow_one]

/-- **Compositional Trajectory Slope Amplification (Schaeffer–Miranda–Koyejo Mechanism):**
At `ε(s) = halfSuccessErr T` with `ε'(s) = -v` (`v > 0`), `trajSuccess` has slope `≥ (T / 2) * v`. -/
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
    have h : HasDerivAt (fun t => trajSuccess (ε t) T) (-(T : ℝ) * (1 - ε s) ^ (T - 1) * (-v)) s :=
      (((hasDerivAt_const s (1 : ℝ)).sub hd).pow T).congr_deriv (by dsimp; ring)
    rw [h1sub] at h; exact h.congr_deriv (by ring)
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

theorem bernoulli_one_sub_pow_ge {ε : ℝ} (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1) :
    ∀ T : ℕ, 1 - (T : ℝ) * ε ≤ (1 - ε) ^ T
  | 0 => by simp
  | T + 1 => by
    have hm := mul_le_mul_of_nonneg_right (bernoulli_one_sub_pow_ge hε0 hε1 T) (show 0 ≤ 1 - ε by linarith)
    have hsq : 0 ≤ (T : ℝ) * ε ^ 2 := by positivity
    rw [pow_succ]
    linarith [show (1 - (T : ℝ) * ε) * (1 - ε) = 1 - ((T + 1 : ℕ) : ℝ) * ε + (T : ℝ) * ε ^ 2 by push_cast; ring]

theorem one_sub_pow_le_exp {ε : ℝ} (hε1 : ε ≤ 1) (T : ℕ) :
    (1 - ε) ^ T ≤ Real.exp (-(T : ℝ) * ε) :=
  calc (1 - ε) ^ T ≤ (Real.exp (-ε)) ^ T :=
        pow_le_pow_left₀ (by linarith) (by linarith [Real.add_one_le_exp (-ε)]) T
    _ = Real.exp ((T : ℝ) * (-ε)) := (Real.exp_nat_mul (-ε) T).symm
    _ = Real.exp (-(T : ℝ) * ε) := by ring_nf

def powerLawErr (C α N : ℝ) : ℝ := C * N ^ (-α)

def emergenceScaleThreshold (C α δ : ℝ) (T : ℕ) : ℝ := (C * (T : ℝ) / δ) ^ (1 / α)

def exactEmergenceScale (C α δ : ℝ) (T : ℕ) : ℝ :=
  (C / (1 - (1 - δ) ^ ((1 : ℝ) / (T : ℝ)))) ^ (1 / α)

def failureWallScale (C α δ : ℝ) (T : ℕ) : ℝ :=
  (C * (T : ℝ) / (-Real.log (1 - δ))) ^ (1 / α)

theorem powerLawErr_le_iff_scale_ge {C α N r : ℝ}
    (hC : 0 < C) (hα : 0 < α) (hr : 0 < r) (hN : 0 < N) :
    powerLawErr C α N ≤ r ↔ (C / r) ^ (1 / α) ≤ N := by
  unfold powerLawErr
  have hCr : 0 < C / r := div_pos hC hr
  rw [Real.rpow_neg hN.le, ← div_eq_mul_inv, div_le_iff₀ (Real.rpow_pos_of_pos hN α), ← div_le_iff₀' hr]
  refine ⟨fun h => ?_, fun h => ?_⟩
  · have hpow := Real.rpow_le_rpow hCr.le h (by positivity : (0 : ℝ) ≤ 1 / α)
    rwa [← Real.rpow_mul hN.le, mul_one_div_cancel hα.ne', Real.rpow_one] at hpow
  · have hpow := Real.rpow_le_rpow (Real.rpow_pos_of_pos hCr _).le h hα.le
    rwa [← Real.rpow_mul hCr.le, one_div_mul_cancel hα.ne', Real.rpow_one] at hpow

/-- **Sharp Exact Emergence Scale Biconditional (`1 - δ ≤ (1 - ε(N))^T ↔ N ≥ N_exact*`):** -/
theorem exact_emergence_scale_iff {C α δ N : ℝ} {T : ℕ}
    (hC : 0 < C) (hα : 0 < α) (hδ0 : 0 < δ) (hδ1 : δ < 1) (hT : 1 ≤ T)
    (hN0 : 0 < N) (herr1 : powerLawErr C α N ≤ 1) :
    1 - δ ≤ trajSuccess (powerLawErr C α N) T ↔ exactEmergenceScale C α δ T ≤ N := by
  have hT_pos : (0 : ℝ) < (T : ℝ) := by exact_mod_cast hT
  have h1δ_pos : 0 < 1 - δ := by linarith
  have hcrit_pos : 0 < 1 - (1 - δ) ^ ((1 : ℝ) / (T : ℝ)) := by
    linarith [Real.rpow_lt_one h1δ_pos.le (show 1 - δ < 1 by linarith) (by positivity : (0 : ℝ) < 1 / (T : ℝ))]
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
      powerLawErr C α N ≤ 1 - (1 - δ) ^ ((1 : ℝ) / (T : ℝ))) from ⟨fun h => by linarith, fun h => by linarith⟩]
  exact powerLawErr_le_iff_scale_ge hC hα hcrit_pos hN0

/-- **Tight Two-Sided Emergence Scale Sandwich (`N_fail ≤ N_exact* ≤ N*`):** -/
theorem emergence_threshold_sandwich {C α δ : ℝ} {T : ℕ}
    (hC : 0 < C) (hα : 0 < α) (hδ0 : 0 < δ) (hδ1 : δ < 1) (hT : 1 ≤ T) :
    failureWallScale C α δ T ≤ exactEmergenceScale C α δ T ∧
      exactEmergenceScale C α δ T ≤ emergenceScaleThreshold C α δ T := by
  have hT_pos : (0 : ℝ) < (T : ℝ) := by exact_mod_cast hT
  have h1δ_pos : 0 < 1 - δ := by linarith
  have hneglog_pos : 0 < -Real.log (1 - δ) := by linarith [Real.log_neg h1δ_pos (by linarith : 1 - δ < 1)]
  set ε₀ : ℝ := 1 - (1 - δ) ^ ((1 : ℝ) / (T : ℝ))
  have hε₀_pos : 0 < ε₀ := by linarith [Real.rpow_lt_one h1δ_pos.le (by linarith : 1 - δ < 1) (by positivity : (0 : ℝ) < 1 / (T : ℝ))]
  have hε₀_le1 : ε₀ ≤ 1 := by linarith [Real.rpow_nonneg h1δ_pos.le ((1 : ℝ) / (T : ℝ))]
  have hpow_eq : (1 - ε₀) ^ T = 1 - δ := by
    rw [show 1 - ε₀ = (1 - δ) ^ ((1 : ℝ) / (T : ℝ)) by dsimp [ε₀]; ring,
      ← Real.rpow_natCast, ← Real.rpow_mul h1δ_pos.le, one_div_mul_cancel hT_pos.ne', Real.rpow_one]
  have hε₀_le_neglog : ε₀ ≤ (-Real.log (1 - δ)) / (T : ℝ) := by
    have hlog := Real.log_le_log h1δ_pos (hpow_eq ▸ one_sub_pow_le_exp hε₀_le1 T)
    rw [Real.log_exp] at hlog; exact (le_div_iff₀ hT_pos).mpr (by linarith)
  have hδT_le_ε₀ : δ / (T : ℝ) ≤ ε₀ := by
    have hδT_le1 : δ / (T : ℝ) ≤ 1 := (div_le_one hT_pos).mpr (le_trans hδ1.le (by exact_mod_cast hT))
    have hbern := bernoulli_one_sub_pow_ge (div_nonneg hδ0.le hT_pos.le) hδT_le1 T
    rw [mul_div_cancel₀ δ hT_pos.ne'] at hbern
    have hpow := Real.rpow_le_rpow h1δ_pos.le hbern (by positivity : (0 : ℝ) ≤ 1 / (T : ℝ))
    rw [← Real.rpow_natCast, ← Real.rpow_mul (by linarith), mul_one_div_cancel hT_pos.ne', Real.rpow_one] at hpow
    dsimp [ε₀]; linarith
  refine ⟨Real.rpow_le_rpow (by positivity) ?_ (by positivity),
    Real.rpow_le_rpow (by positivity) ?_ (by positivity)⟩
  · rw [show C * (T : ℝ) / (-Real.log (1 - δ)) = C / ((-Real.log (1 - δ)) / (T : ℝ)) by field_simp [hT_pos.ne', hneglog_pos.ne']]
    exact div_le_div_of_nonneg_left hC.le hε₀_pos hε₀_le_neglog
  · rw [show C * (T : ℝ) / δ = C / (δ / (T : ℝ)) by field_simp [hT_pos.ne', hδ0.ne']]
    exact div_le_div_of_nonneg_left hC.le (div_pos hδ0 hT_pos) hδT_le_ε₀

/-- Concrete non-vacuity witness instantiating `Z(1,2)=2`, `Z(2,2)=4`, `N*(1, 1/2, 1/2, 4) = 64`,
reliability `≥ 1/2` at `N = 64`, and `< 1/2` at `N = 16`. -/
theorem scale_capacity_emergence_nonvacuous_witness :
    zaslavskySum 1 2 = 2 ∧
    zaslavskySum 2 2 = 4 ∧
    emergenceScaleThreshold 1 (1 / 2) (1 / 2) 4 = 64 ∧
    (1 : ℝ) / 2 ≤ trajSuccess (powerLawErr 1 (1 / 2) 64) 4 ∧
    trajSuccess (powerLawErr 1 (1 / 2) 16) 4 < (1 : ℝ) / 2 := by
  have hz1 : zaslavskySum 1 2 = 2 := by decide
  have hz2 : zaslavskySum 2 2 = 4 := by decide
  have hthresh : emergenceScaleThreshold 1 (1 / 2) (1 / 2) 4 = 64 := by
    unfold emergenceScaleThreshold
    rw [show (1 : ℝ) * ((4 : ℕ) : ℝ) / (1 / 2 : ℝ) = 8 by norm_num,
      show (1 : ℝ) / (1 / 2 : ℝ) = (2 : ℕ) by norm_num, Real.rpow_natCast]; norm_num
  have herr64 : powerLawErr 1 (1 / 2) 64 = (1 : ℝ) / 8 := by
    unfold powerLawErr
    rw [Real.rpow_neg (by norm_num : (0 : ℝ) ≤ 64), one_mul,
      show (64 : ℝ) = (8 : ℝ) ^ (2 : ℕ) by norm_num, ← Real.rpow_natCast,
      ← Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 8)]; norm_num
  have herr16 : powerLawErr 1 (1 / 2) 16 = (1 : ℝ) / 4 := by
    unfold powerLawErr
    rw [Real.rpow_neg (by norm_num : (0 : ℝ) ≤ 16), one_mul,
      show (16 : ℝ) = (4 : ℝ) ^ (2 : ℕ) by norm_num, ← Real.rpow_natCast,
      ← Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 4)]; norm_num
  exact ⟨hz1, hz2, hthresh, by rw [herr64]; unfold trajSuccess; norm_num,
    by rw [herr16]; unfold trajSuccess; norm_num⟩

end ScaleCapacityEmergence

end

end StandaloneProofs.MechanisticInterpretability.MultiscaleCausalEmergenceAndCoTEpiphenomenality
