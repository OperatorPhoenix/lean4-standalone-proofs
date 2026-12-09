import Mathlib

/-!
# Sharp Shannon Entropy Continuity Moduli, Speculative Decoding Maximal Coupling, Stochastic Coupling-Reset Rollouts, and Blackwell–QIF Response Quotients

A self-contained, machine-checked Lean 4 formalization (`0 sorry`, standard axioms
`[Classical.choice, Quot.sound, propext]`) unifying:

1. **Blackwell–QIF Data-Processing, Approximate Lumpability & Autoregressive Trajectory Quotients:**
   Finite stochastic channels, channel composition, deterministic quotient garblings, prior and
   posterior $g$-vulnerability, the stochastic Blackwell–QIF data-processing inequality
   (`blackwell_qif_data_processing`), sharp channel TV stability with exact attainment
   (`postGVuln_tv_stability`, `postGVuln_tv_stability_tight`), telescoping multi-token autoregressive
   TV and QIF leakage drift bounds (`autoregressive_qif_telescoping_drift_bound`,
   `autoregressive_pattern_qif_telescoping_drift_bound`, `autoregressive_qif_uniform_step_drift_bound`),
   probabilistic dynamical lumpability (`lumpabilityDefect`, `hoelFiberAvg`), and macro-grain QIF
   optimality (`lumpable_quotient_optimal_qif_and_zero_loss`, `paraphrase_quotient_strict_gVuln_drop`).

2. **Sharp Fannes–Audenaert–Zhang–Ho–Yeung Entropy Continuity & Exact Causal Emergence 2.0 Moduli:**
   Elementary proof of the classical sharp total-variation continuity bound for Shannon entropy
   `|H(p) - H(q)| ≤ TV(p, q) log (n - 1) + h₂(TV(p, q)) = Real.qaryEntropy n (TV(p, q))`
   (`shannonEnt_sub_le_qaryEntropy`, `abs_shannonEnt_sub_le_qaryEntropy`), exact zero-slack attainment
   at every TV distance `ε ∈ [0, 1]` (`qaryEntropy_bound_is_optimal`, `entropy_gap_at_tv_isGreatest`),
   the exact global modulus `δ ↦ qaryEntropy n (min δ (1 - 1/n))` (`entropy_tv_modulus_isGreatest`),
   support-size refinement (`abs_shannonEnt_sub_le_qaryEntropy_of_support`), strict improvement over
   the `O(√(n δ))` Hölder rate (`qaryEntropy_min_lt_holder_rate`), exact moduli of continuity for
   Causal Emergence 2.0 determinism, degeneracy, and factor-1 causal primitives via maximal coupling
   and Fano's inequality (`determinism_tv_modulus_isGreatest`, `degeneracy_tv_modulus_isGreatest`,
   `causalPrimitives_tv_continuity_sharp`, `causalPrimitives_tv_modulus_isGreatest`), sharp
   section-mirage and two-section sensitivity bounds (`ce2_section_mirage_hoel_bound_sharp`,
   `ce2_two_sections_mirage_bound_sharp`), boundary counterexamples past the threshold `1 - 1/n` and
   without normalization (`determinism_qary_bound_fails_past_threshold`,
   `causalPrimitives_qary_bound_fails_past_threshold`, `ce2_section_mirage_qary_fails_past_threshold`,
   `shannonEnt_sub_le_qaryEntropy_needs_normalisation`), non-vacuity (`ce2_section_mirage_qary_hypotheses_attainable`),
   and the sharp-rate within-prompt Dobrushin ceiling on Chain-of-Thought causal emergence
   (`cotDeltaCP_le_scratchpad_dobrushin_ceiling_sharp`, `cotDeltaCP_ceiling_sharp_hypotheses_satisfiable`).

3. **Exact Speculative Decoding Maximal Coupling, Lenient Pareto Frontier & RLHF Free-Energy Bridge:**
   Unconditional zero-bias distribution preservation (`speculative_decoding_exact_zero_bias`),
   acceptance–TV duality (`acceptProb_eq_one_sub_tvDist`), maximal-coupling optimality
   (`speculative_maximal_coupling_optimality`), multi-pillar acceptance lower floors (Pinsker KL,
   linear logit oscillation, nonlinear Birkhoff–Hopf `1 - tanh(Ω/4)`, quantized draft and quantized
   hidden-state floors with exact `Fin 2` zero-slack attainment `speculative_quantized_floor_sharp`),
   exact `γ`-token expected length and wall-clock speedup characterization
   (`speculative_wallclock_speedup_iff`, `quantized_draft_speculative_speedup_certified`), the
   universal acceptance-vs-TV Pareto lower bound and exact `λ ∈ [0, 1]` lenient attainment with QIF
   leakage drift bounds (`genSpecOutput_pareto_lower_bound`, `lenient_speculative_pareto_attained`,
   `lenient_speculative_qif_drift_le`), and the KL-regularized RLHF tilted-policy free-energy
   acceptance equivalence and skewed-prior Birkhoff `tanh` sharpness vs. uniform-prior strict slack
   (`rlhf_tilted_tokenAcceptRate_eq_one_iff`, `rlhf_tilted_acceptProb_ge_birkhoff_tanh`,
   `rlhf_tilted_sharpPrior_acceptProb_eq`, `rlhf_tilted_uniformPrior_strictly_above_birkhoff_floor`).

4. **Stochastic Coupling-Reset Rollouts & `ε`-Lumpable Coarse-Pattern / QIF Tradeoff:**
   Sub-linear maximal-coupling reset survival envelope `1 - (1 - p)^T` (`coupling_reset_recurrence_le`,
   `coupling_reset_le_linear`, `coupling_reset_strict_lt_linear`), Softmax rollout coupling bound
   (`softmax_coupling_reset_rollout_bound`), uniform post-divergence contraction cap
   (`post_divergence_contraction_uniform_cap`), concrete separation from exponential unroll and
   linear union bounds (`coupled_reset_beats_exponential_unroll`), and combined trajectory/quotient
   pattern and QIF tradeoff (`eps_crystallization_pattern_and_qif_tradeoff`).

## Prior Art & Attribution

- **Sharp Entropy Continuity & Causal Emergence 2.0:**
  - John G. Kemeny and J. Laurie Snell (1960), *Finite Markov Chains*, Van Nostrand — strong
    lumpability of finite Markov chains.
  - Mark Fannes (1973), *"A continuity property of the entropy density for spin lattice systems"*,
    *Communications in Mathematical Physics* 31, pp. 291–294 — first entropy continuity estimate.
  - Koenraad M. R. Audenaert (2007), *"A sharp continuity estimate for the von Neumann entropy"*,
    *Journal of Physics A: Mathematical and Theoretical* 40(28), pp. 8127–8136 — sharp
    Fannes–Audenaert inequality.
  - Zhen Zhang (2007), *"Estimating mutual information via Kolmogorov distance"*, *IEEE Transactions
    on Information Theory* 53(9), pp. 3280–3282 — sharp classical Shannon entropy continuity bound.
  - Siu-Wai Ho and Raymond W. Yeung (2010), *"The Interplay Between Entropy and Variational
    Distance"*, *IEEE Transactions on Information Theory* 56(12), pp. 5906–5929 — exact classical
    sharp entropy continuity `|H(p) - H(q)| ≤ T log(m - 1) + h₂(T)` for `T ≤ 1 - 1/m` and sharpness
    attainment.
  - Igal Sason (2013), *"Entropy Bounds for Discrete Random Variables via Maximal Coupling"*,
    *IEEE Transactions on Information Theory* 59(11), pp. 7118–7131 — maximal-coupling proofs.
  - Erik P. Hoel, Larissa Albantakis, and Giulio Tononi (PNAS 2013, 110(49)), *"Quantifying causal
    emergence shows that macro can beat micro"*; Erik Hoel (2025, `arXiv:2503.13395`), *"Causal
    Emergence 2.0: Quantifying emergent complexity"* — size-free causal primitives (`Det`, `Deg`,
    `CP`) and uniform fiber averaging.
- **Autoregressive TV Coupling, Birkhoff–Hopf Contraction & Blackwell–QIF:**
  - David Blackwell (1953), *"Equivalent Comparisons of Experiments"*, *Annals of Mathematical
    Statistics* 24(2), pp. 265–272 — Blackwell channel ordering / garbling equivalence.
  - Garrett Birkhoff (1957), *"Extensions of Jentzsch's theorem"*, *Transactions of the AMS* 85(1),
    pp. 219–227; Eberhard Hopf (1963), *"An inequality for positive linear integral operators"*,
    *J. Math. Mech.* 12(5), pp. 683–692; Eugene Seneta (1981; 2nd ed. 2006), *Non-negative Matrices
    and Markov Chains*, Springer — projective/TV `tanh(Ω / 4)` contraction.
  - Mark S. Pinsker (1964), Imre Csiszár (1967), and Solomon Kullback (1967) — Pinsker's inequality.
  - Alessandro Abate, Frank Redig, and Ilya Tkachev (2014), *"On the effect of perturbation of
    conditional probabilities in total variation"*, *Statistics & Probability Letters* 88, pp. 1–8 —
    sharp multiplicative product-measure TV bound `1 - ∏ (1 - ε_t)`.
  - Mário S. Alvim, Konstantinos Chatzikokolakis, Annabelle McIver, Carroll Morgan, Catuscia
    Palamidessi, and Geoffrey Smith (2020), *The Science of Quantitative Information Flow*,
    Springer — posterior `g`-vulnerability and Blackwell–QIF data-processing inequalities.
- **Speculative Decoding Maximal Coupling & KL-Regularized RLHF:**
  - Yaniv Leviathan, Matan Kalman, and Yossi Matias (ICML 2023), *"Fast Inference from Transformers
    via Speculative Decoding"* — rejection-sampling coupling preserving the exact target
    distribution with acceptance probability `1 - d_TV(p, q)` and geometric expected length.
  - Charlie Chen, Sebastian Borgeaud, Geoffrey Irving, Jean-Baptiste Lespiau, Laurent Sifre, and
    John Jumper (2023, `arXiv:2302.01318`), *"Accelerating Large Language Model Decoding with
    Speculative Sampling"*.
  - Ziteng Sun, Ananda Theertha Suresh, Jae Hun Ro, Ahmad Beirami, Himanshu Jain, Felix Yu, Michael
    Riley, and Sanjiv Kumar (NeurIPS 2023, `arXiv:2310.15141`), *"SpecTr: Fast Speculative Decoding
    via Optimal Transport"* — optimal transport / maximal coupling formulation.
  - Rafael Rafailov, Archit Sharma, Eric Mitchell, Stefano Ermon, Christopher D. Manning, and
    Chelsea Finn (NeurIPS 2023), *"Direct Preference Optimization"* — exponentially tilted optimal
    RLHF policy `p_β ∝ q₀ exp(β r)`.

## Scope & Non-Claims

- **Finite discrete spaces & natural logarithms:** All theorems apply to finite discrete alphabets
  and state spaces (`[Fintype _]`), finite-horizon autoregressive policies (`T : ℕ`), and classical
  (commutative) Shannon entropy with natural logarithms (`Real.log`); no quantum/von Neumann
  entropy or continuous-measure optimal transport statements are made.
- **Causal Emergence 2.0 sensitivity:** The sharp entropy continuity moduli hold for finite alphabet
  sizes `n ≥ 2` under exact probability normalization (explicitly shown necessary by
  `shannonEnt_sub_le_qaryEntropy_needs_normalisation`). Empirical Causal Emergence 2.0 scores remain
  sensitive to the choice of macro-partition `π`; no partition-search optimality is claimed.
- **Speculative decoding speedup & hardware overhead:** Single-token (and i.i.d./chained per-step)
  rejection-sampling speculative coupling is formalized on finite vocabularies. Wall-clock speedup
  formulas assume constant draft-to-target latency ratios `c ≥ 0` and do not model KV-cache memory
  bandwidth, batching contention, or tree-attention verification overhead.
- **Coupling-reset rollouts:** The multiplicative trajectory divergence bound `1 - (1 - p)^T`
  strictly sharpens linear union bounds `T * p` for `T ≥ 2, 0 < p ≤ 1` and remains `< 1` for all
  finite `T` when `p < 1`, but approaches `1` as `T → ∞` unless per-step drift scales as `o(1/T)` or
  post-divergence contraction `α < 1` applies.
-/

set_option autoImplicit false

namespace StandaloneProofs.AutomataAndObservability.SharpEntropyContinuityAndSpeculativeDecodingCoupling

open scoped BigOperators
open Finset

noncomputable section

/-! ## Section 1: Core Finite Probability, Total Variation, Softmax, Birkhoff–Hopf & Pinsker -/

section CorePrimitives

/-- A finite discrete probability distribution on `α`. -/
def IsProbDist {α : Type*} [Fintype α] (p : α → ℝ) : Prop :=
  (∀ a : α, 0 ≤ p a) ∧ (∑ a : α, p a) = 1

/-- Alias for `IsProbDist` matching vector-simplex notation. -/
abbrev IsProbVec {α : Type*} [Fintype α] (p : α → ℝ) : Prop :=
  IsProbDist p

/-- A strictly positive probability vector on `α` (interior of the probability simplex). -/
def IsStrictProbVec {α : Type*} [Fintype α] (p : α → ℝ) : Prop :=
  (∀ a : α, 0 < p a) ∧ (∑ a : α, p a) = 1

theorem IsStrictProbVec.toProbVec {α : Type*} [Fintype α] {p : α → ℝ}
    (hp : IsStrictProbVec p) : IsProbVec p :=
  ⟨fun a => le_of_lt (hp.1 a), hp.2⟩

/-- Total variation distance `TV(p, q) = (1 / 2) ∑_a |p a - q a|` on a finite space `α`. -/
def tvDist {α : Type*} [Fintype α] (p q : α → ℝ) : ℝ :=
  (1 / 2 : ℝ) * ∑ a : α, |p a - q a|

/-- Overlap (minimum-mass) coefficient `∑_a min (p a) (q a)`. -/
def overlap {α : Type*} [Fintype α] (p q : α → ℝ) : ℝ :=
  ∑ a : α, min (p a) (q a)

theorem tvDist_nonneg {α : Type*} [Fintype α] (p q : α → ℝ) : 0 ≤ tvDist p q :=
  mul_nonneg (by norm_num) (Finset.sum_nonneg fun _ _ => abs_nonneg _)

theorem tvDist_symm {α : Type*} [Fintype α] (p q : α → ℝ) : tvDist p q = tvDist q p :=
  congrArg ((1 / 2 : ℝ) * ·) (Finset.sum_congr rfl fun a _ => abs_sub_comm (p a) (q a))

theorem tvDist_self {α : Type*} [Fintype α] (p : α → ℝ) : tvDist p p = 0 := by
  simp [tvDist]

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
  rw [hp.2, hq.2] at hsum
  linarith

theorem tvDist_eq_zero_iff {α : Type*} [Fintype α] (p q : α → ℝ) :
    tvDist p q = 0 ↔ p = q := by
  unfold tvDist
  constructor
  · intro h
    have hsum : ∑ a : α, |p a - q a| = 0 := by linarith
    have hall := (Finset.sum_eq_zero_iff_of_nonneg fun a _ => abs_nonneg (p a - q a)).mp hsum
    funext a
    exact sub_eq_zero.mp (abs_eq_zero.mp (hall a (Finset.mem_univ a)))
  · rintro rfl
    simp

/-- Positive-part and negative-part representations of total variation distance for any two
vectors with equal sum (`∑ p = ∑ q`). -/
theorem tvDist_eq_sum_posPart {α : Type*} [Fintype α] (p q : α → ℝ)
    (heq : ∑ a : α, p a = ∑ a : α, q a) :
    tvDist p q = ∑ a : α, max (p a - q a) 0 ∧ tvDist p q = ∑ a : α, max (q a - p a) 0 := by
  have hdiff_zero : ∑ a : α, (p a - q a) = 0 := by
    rw [Finset.sum_sub_distrib, heq, sub_self]
  have hpos_id : ∀ x : ℝ, x + |x| = 2 * max x 0 := fun x => by
    rcases le_total 0 x with hx | hx
    · rw [abs_of_nonneg hx, max_eq_left hx]; ring
    · rw [abs_of_nonpos hx, max_eq_right hx]; ring
  have hneg_id : ∀ x : ℝ, |x| - x = 2 * max (-x) 0 := fun x => by
    rcases le_total 0 x with hx | hx
    · rw [abs_of_nonneg hx, max_eq_right (neg_nonpos.mpr hx)]; ring
    · rw [abs_of_nonpos hx, max_eq_left (neg_nonneg.mpr hx)]; ring
  have h1 : 2 * ∑ a : α, max (p a - q a) 0 = ∑ a : α, |p a - q a| := by
    rw [Finset.mul_sum]
    have hs : ∑ a : α, 2 * max (p a - q a) 0 = ∑ a : α, ((p a - q a) + |p a - q a|) :=
      Finset.sum_congr rfl fun a _ => (hpos_id (p a - q a)).symm
    rw [hs, Finset.sum_add_distrib, hdiff_zero, zero_add]
  have h2 : 2 * ∑ a : α, max (q a - p a) 0 = ∑ a : α, |p a - q a| := by
    rw [Finset.mul_sum]
    have hs : ∑ a : α, 2 * max (q a - p a) 0 = ∑ a : α, (|p a - q a| - (p a - q a)) :=
      Finset.sum_congr rfl fun a _ => by
        have : q a - p a = -(p a - q a) := by ring
        rw [this, ← hneg_id (p a - q a)]
    rw [hs, Finset.sum_sub_distrib, hdiff_zero, sub_zero]
  unfold tvDist
  exact ⟨by linarith, by linarith⟩

/-- Exact TV-overlap duality: for any two unit-sum vectors `p, q`,
`(1/2) ∑_a |p a - q a| = 1 - ∑_a min (p a) (q a)`. -/
theorem tvDist_eq_one_sub_overlap {α : Type*} [Fintype α] {p q : α → ℝ}
    (hp : ∑ a : α, p a = 1) (hq : ∑ a : α, q a = 1) :
    tvDist p q = 1 - overlap p q := by
  unfold tvDist overlap
  have hpt : ∀ a : α, |p a - q a| = p a + q a - 2 * min (p a) (q a) := fun a => by
    rcases le_total (p a) (q a) with h | h
    · rw [abs_of_nonpos (sub_nonpos.mpr h), min_eq_left h]; ring
    · rw [abs_of_nonneg (sub_nonneg.mpr h), min_eq_right h]; ring
  simp_rw [hpt]
  rw [Finset.sum_sub_distrib, Finset.sum_add_distrib, ← Finset.mul_sum, hp, hq]
  ring

/-- Universal event probability stability: `|P(B) - Q(B)| ≤ TV(p, q)` for every finite event `B`. -/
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

/-- Oscillation (spread) of a real function on a nonempty finite type: `osc v = max v - min v`. -/
def osc {ι : Type*} [Fintype ι] [Nonempty ι] (v : ι → ℝ) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty v - Finset.univ.inf' Finset.univ_nonempty v

theorem osc_nonneg {ι : Type*} [Fintype ι] [Nonempty ι] (v : ι → ℝ) : 0 ≤ osc v := by
  unfold osc
  obtain ⟨i₀⟩ := ‹Nonempty ι›
  linarith [Finset.inf'_le v (Finset.mem_univ i₀), Finset.le_sup' v (Finset.mem_univ i₀)]

/-- Unit-temperature vector softmax `softmaxVec z i = exp(z i) / ∑_j exp(z j)`. -/
def softmaxVec {ι : Type*} [Fintype ι] (z : ι → ℝ) (i : ι) : ℝ :=
  Real.exp (z i) / ∑ j : ι, Real.exp (z j)

/-- Inverse-temperature-`β` softmax distribution on a finite index set `ι`. -/
def softmax {ι : Type*} [Fintype ι] (β : ℝ) (z : ι → ℝ) (i : ι) : ℝ :=
  Real.exp (β * z i) / ∑ j : ι, Real.exp (β * z j)

theorem softmaxVec_denom_pos {ι : Type*} [Fintype ι] [Nonempty ι] (z : ι → ℝ) :
    0 < ∑ j : ι, Real.exp (z j) :=
  Finset.sum_pos (fun j _ => Real.exp_pos (z j)) Finset.univ_nonempty

theorem softmaxVec_pos {ι : Type*} [Fintype ι] [Nonempty ι] (z : ι → ℝ) (i : ι) :
    0 < softmaxVec z i :=
  div_pos (Real.exp_pos (z i)) (softmaxVec_denom_pos z)

theorem softmaxVec_sum_one {ι : Type*} [Fintype ι] [Nonempty ι] (z : ι → ℝ) :
    ∑ i : ι, softmaxVec z i = 1 := by
  unfold softmaxVec
  rw [← Finset.sum_div]
  exact div_self (softmaxVec_denom_pos z).ne'

theorem softmaxVec_isStrictProbVec {ι : Type*} [Fintype ι] [Nonempty ι] (z : ι → ℝ) :
    IsStrictProbVec (softmaxVec z) :=
  ⟨softmaxVec_pos z, softmaxVec_sum_one z⟩

theorem softmaxVec_isProbVec {ι : Type*} [Fintype ι] [Nonempty ι] (z : ι → ℝ) :
    IsProbVec (softmaxVec z) :=
  (softmaxVec_isStrictProbVec z).toProbVec

theorem softmax_denom_pos {ι : Type*} [Fintype ι] [Nonempty ι] (β : ℝ) (z : ι → ℝ) :
    0 < ∑ j : ι, Real.exp (β * z j) :=
  Finset.sum_pos (fun j _ => Real.exp_pos (β * z j)) Finset.univ_nonempty

theorem softmax_pos {ι : Type*} [Fintype ι] [Nonempty ι] (β : ℝ) (z : ι → ℝ) (i : ι) :
    0 < softmax β z i :=
  div_pos (Real.exp_pos (β * z i)) (softmax_denom_pos β z)

theorem softmax_sum_one {ι : Type*} [Fintype ι] [Nonempty ι] (β : ℝ) (z : ι → ℝ) :
    ∑ i : ι, softmax β z i = 1 := by
  unfold softmax
  rw [← Finset.sum_div]
  exact div_self (softmax_denom_pos β z).ne'

theorem softmax_isProbDist {ι : Type*} [Fintype ι] [Nonempty ι] (β : ℝ) (z : ι → ℝ) :
    IsProbDist (softmax β z) :=
  ⟨fun i => (softmax_pos β z i).le, softmax_sum_one β z⟩

/-- Elementary calculus inequality: `Real.tanh x ≤ x` for all `x ≥ 0`. -/
theorem tanh_le_self {x : ℝ} (hx : 0 ≤ x) : Real.tanh x ≤ x := by
  let g : ℝ → ℝ := fun t => t - Real.tanh t
  have hderiv : ∀ t : ℝ, HasDerivAt g (1 - (Real.cosh t ^ 2)⁻¹) t := by
    intro t
    have htanh : HasDerivAt Real.tanh ((Real.cosh t ^ 2)⁻¹) t := by
      have hdiv := (Real.hasDerivAt_sinh t).div (Real.hasDerivAt_cosh t) (Real.cosh_pos t).ne'
      have hval :
          (Real.cosh t * Real.cosh t - Real.sinh t * Real.sinh t) / Real.cosh t ^ 2 =
            (Real.cosh t ^ 2)⁻¹ := by
        have hcs := Real.cosh_sq_sub_sinh_sq t
        have hsq : Real.cosh t * Real.cosh t - Real.sinh t * Real.sinh t = 1 := by
          simpa [sq] using hcs
        rw [hsq, one_div]
      rw [hval] at hdiv
      exact hdiv.congr_of_eventuallyEq (Filter.Eventually.of_forall Real.tanh_eq_sinh_div_cosh)
    exact (hasDerivAt_id t).sub htanh
  have hmono : MonotoneOn g (Set.Icc 0 x) := by
    refine monotoneOn_of_deriv_nonneg (convex_Icc 0 x) ?_ ?_ ?_
    · exact fun t _ => (hderiv t).continuousAt.continuousWithinAt
    · exact fun t _ => (hderiv t).differentiableAt.differentiableWithinAt
    · intro t _
      rw [(hderiv t).deriv]
      have hc1 : 1 ≤ Real.cosh t := Real.one_le_cosh t
      have hc2 : 1 ≤ Real.cosh t ^ 2 := by nlinarith
      have hinv : (Real.cosh t ^ 2)⁻¹ ≤ 1 := inv_le_one_of_one_le₀ hc2
      linarith
  have h0x := hmono ⟨le_rfl, hx⟩ ⟨hx, le_rfl⟩ hx
  have hg0 : g 0 = 0 := by simp [g]
  dsimp only [g] at h0x
  linarith

/-- Monotonicity of `Real.tanh` on `ℝ`. -/
theorem tanh_mono {x y : ℝ} (hxy : x ≤ y) : Real.tanh x ≤ Real.tanh y := by
  rw [Real.tanh_eq_sinh_div_cosh, Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq,
    Real.sinh_eq, Real.cosh_eq]
  have hcx : 0 < (Real.exp x + Real.exp (-x)) / 2 := by positivity
  have hcy : 0 < (Real.exp y + Real.exp (-y)) / 2 := by positivity
  rw [div_le_div_iff₀ hcx hcy]
  have h1 : Real.exp x ≤ Real.exp y := Real.exp_le_exp.mpr hxy
  have h2 : Real.exp (-y) ≤ Real.exp (-x) := Real.exp_le_exp.mpr (by linarith)
  have hprod : Real.exp x * Real.exp (-y) ≤ Real.exp y * Real.exp (-x) :=
    mul_le_mul h1 h2 (Real.exp_pos _).le (Real.exp_pos _).le
  linarith

/-- Strict `< 1` bound for `Real.tanh` on all of `ℝ`. -/
theorem tanh_lt_one (x : ℝ) : Real.tanh x < 1 := by
  rw [Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq]
  have hc : 0 < (Real.exp x + Real.exp (-x)) / 2 := by positivity
  rw [div_lt_one hc]
  linarith [Real.exp_pos (-x)]

/-- Birkhoff–Seneta linear ratio TV bound: for unit-sum vectors `p, q` with `m q_j ≤ p_j ≤ M q_j`
and `m < M`, `tvDist p q ≤ (M - 1) * (1 - m) / (M - m)`. -/
theorem birkhoff_tv_ratio_bound {K : Type*} [Fintype K] (p q : K → ℝ) {m M : ℝ} (hmM : m < M)
    (hp : ∑ j : K, p j = 1) (hq : ∑ j : K, q j = 1)
    (hlo : ∀ j : K, m * q j ≤ p j) (hhi : ∀ j : K, p j ≤ M * q j) :
    tvDist p q ≤ (M - 1) * (1 - m) / (M - m) := by
  classical
  have hm1 : m ≤ 1 := by
    have hs : ∑ j : K, m * q j ≤ ∑ j : K, p j := Finset.sum_le_sum fun j _ => hlo j
    rw [← Finset.mul_sum, hq, hp, mul_one] at hs
    exact hs
  have h1M : 1 ≤ M := by
    have hs : ∑ j : K, p j ≤ ∑ j : K, M * q j := Finset.sum_le_sum fun j _ => hhi j
    rw [← Finset.mul_sum, hq, hp, mul_one] at hs
    exact hs
  let S : Finset K := Finset.univ.filter (fun j => q j ≤ p j)
  let a : ℝ := ∑ j ∈ S, q j
  have hcompl : ∑ j ∈ Sᶜ, q j = 1 - a := by
    have hadd := Finset.sum_add_sum_compl S q
    rw [hq] at hadd
    dsimp [a]
    linarith
  have htv_S : tvDist p q ≤ (M - 1) * a := by
    rw [(tvDist_eq_sum_posPart p q (hp.trans hq.symm)).1]
    have hsplit : ∑ j : K, max (p j - q j) 0 = ∑ j ∈ S, (p j - q j) := by
      rw [← Finset.sum_add_sum_compl S]
      have hS : ∑ j ∈ S, max (p j - q j) 0 = ∑ j ∈ S, (p j - q j) :=
        Finset.sum_congr rfl fun j hj =>
          max_eq_left (sub_nonneg.mpr (Finset.mem_filter.mp hj).2)
      have hSc : ∑ j ∈ Sᶜ, max (p j - q j) 0 = 0 :=
        Finset.sum_eq_zero fun j hj => by
          have hlt : p j < q j := by
            have := Finset.mem_compl.mp hj
            simp only [S, Finset.mem_filter, Finset.mem_univ, true_and, not_le] at this
            exact this
          exact max_eq_right (sub_nonpos.mpr hlt.le)
      rw [hS, hSc, add_zero]
    rw [hsplit]
    dsimp [a]
    rw [Finset.mul_sum]
    exact Finset.sum_le_sum fun j _ => by linarith [hhi j]
  have htv_Sc : tvDist p q ≤ (1 - m) * (1 - a) := by
    rw [(tvDist_eq_sum_posPart p q (hp.trans hq.symm)).2]
    have hsplit : ∑ j : K, max (q j - p j) 0 = ∑ j ∈ Sᶜ, (q j - p j) := by
      rw [← Finset.sum_add_sum_compl S]
      have hS : ∑ j ∈ S, max (q j - p j) 0 = 0 :=
        Finset.sum_eq_zero fun j hj =>
          max_eq_right (sub_nonpos.mpr (Finset.mem_filter.mp hj).2)
      have hSc : ∑ j ∈ Sᶜ, max (q j - p j) 0 = ∑ j ∈ Sᶜ, (q j - p j) :=
        Finset.sum_congr rfl fun j hj => by
          have hlt : p j < q j := by
            have := Finset.mem_compl.mp hj
            simp only [S, Finset.mem_filter, Finset.mem_univ, true_and, not_le] at this
            exact this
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
  have hsqrt_div : Real.sqrt (M / m) = Real.sqrt M / Real.sqrt m := Real.sqrt_div hM.le m
  have hrhs_eq : (Real.sqrt (M / m) - 1) / (Real.sqrt (M / m) + 1) =
      (Real.sqrt M - Real.sqrt m) ^ 2 / (M - m) := by
    rw [hsqrt_div]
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

/-- Exact `Real.tanh` identity: `(√R - 1) / (√R + 1) = Real.tanh (Real.log R / 4)` for `R > 0`. -/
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
    have hnn : 0 ≤ Real.exp (Real.log R / 2) := (Real.exp_pos _).le
    exact (Real.sqrt_eq_iff_eq_sq hR.le hnn).mpr hsq.symm
  rw [hsqrt_eq, Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq]
  have hexp2 : Real.exp (2 * t) = Real.exp t * Real.exp t := by
    rw [← Real.exp_add]; congr 1; ring
  have hexpneg : Real.exp (-t) = (Real.exp t)⁻¹ := Real.exp_neg t
  rw [hexp2, hexpneg]
  field_simp [het_pos.ne']

/-- **Birkhoff–Hopf–Seneta TV Contraction Theorem (`birkhoff_hopf_tv_le_tanh`):**
for any positive probability distributions `p, q` on finite nonempty `K` whose log-ratio
oscillation satisfies `∀ j k, log (p_j / q_j) - log (p_k / q_k) ≤ Ω`,
`tvDist p q ≤ Real.tanh (Ω / 4)`. -/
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
    rw [Real.log_div hM.ne' hm.ne']
    exact hosc j_max j_min
  rcases eq_or_lt_of_le hmM_le with heq | hmM
  · have hΩ0 : 0 ≤ Ω := by
      have := hosc j_min j_min
      linarith
    have hm1 : m = 1 := by
      have hs1 : ∑ j : K, m * q j ≤ ∑ j : K, p j := Finset.sum_le_sum fun j _ => hlo j
      have hs2 : ∑ j : K, p j ≤ ∑ j : K, M * q j := Finset.sum_le_sum fun j _ => hhi j
      rw [← Finset.mul_sum, hq, hp, mul_one] at hs1 hs2
      linarith
    have hpq : p = q := by
      funext j
      have h1 := hlo j
      have h2 := hhi j
      rw [← heq] at h2
      rw [hm1, one_mul] at h1 h2
      linarith
    rw [hpq, tvDist_self]
    have h0 : Real.tanh 0 = 0 := by simp [Real.tanh_eq_sinh_div_cosh]
    rw [← h0]
    exact tanh_mono (by linarith)
  · have h1 := birkhoff_tv_ratio_bound p q hmM hp hq hlo hhi
    have h2 := birkhoff_amgm_ratio hm hmM
    have h3 := sqrt_ratio_eq_tanh_log (div_pos hM hm)
    have h4 := tanh_mono (div_le_div_of_nonneg_right hlogR (by norm_num : (0 : ℝ) ≤ 4))
    linarith

/-- **Sharp Nonlinear Softmax-to-TV Oscillation Bound:**
for any finite nonempty `V`, inverse temperature `β ≥ 0`, and logit vectors `z₁, z₂ : V → ℝ`,
`tvDist (softmax β z₁) (softmax β z₂) ≤ Real.tanh (β * osc (fun v => z₂ v - z₁ v) / 4)`. -/
theorem softmax_tvDist_le_tanh_osc {V : Type*} [Fintype V] [Nonempty V]
    {β : ℝ} (hβ : 0 ≤ β) (z₁ z₂ : V → ℝ) :
    tvDist (softmax β z₁) (softmax β z₂) ≤
      Real.tanh (β * osc (fun v => z₂ v - z₁ v) / 4) := by
  have hZ1 := softmax_denom_pos β z₁
  have hZ2 := softmax_denom_pos β z₂
  refine birkhoff_hopf_tv_le_tanh (softmax β z₁) (softmax β z₂)
    (softmax_pos β z₁) (softmax_pos β z₂) (softmax_sum_one β z₁) (softmax_sum_one β z₂) ?_
  intro j k
  have hlog : ∀ i : V,
      Real.log (softmax β z₁ i / softmax β z₂ i) =
        β * (z₁ i - z₂ i) - (Real.log (∑ v : V, Real.exp (β * z₁ v)) -
          Real.log (∑ v : V, Real.exp (β * z₂ v))) := fun i => by
    unfold softmax
    rw [Real.log_div (div_pos (Real.exp_pos _) hZ1).ne' (div_pos (Real.exp_pos _) hZ2).ne',
      Real.log_div (Real.exp_pos _).ne' hZ1.ne', Real.log_div (Real.exp_pos _).ne' hZ2.ne',
      Real.log_exp, Real.log_exp]
    ring
  rw [hlog j, hlog k]
  have hsup := Finset.le_sup' (fun v : V => z₂ v - z₁ v) (Finset.mem_univ k)
  have hinf := Finset.inf'_le (fun v : V => z₂ v - z₁ v) (Finset.mem_univ j)
  have hdiff : (z₁ j - z₂ j) - (z₁ k - z₂ k) ≤ osc (fun v => z₂ v - z₁ v) := by
    unfold osc; linarith
  have hmul := mul_le_mul_of_nonneg_left hdiff hβ
  linarith

/-- Linear `1/2`-Lipschitz softmax `ℓ₁`-vs-oscillation bound:
`∑_i |softmaxVec z' i - softmaxVec z i| ≤ (1 / 2) * osc (z' - z)`. -/
theorem softmax_l1_le_half_osc {ι : Type*} [Fintype ι] [Nonempty ι] (z z' : ι → ℝ) :
    ∑ i : ι, |softmaxVec z' i - softmaxVec z i| ≤ (1 / 2 : ℝ) * osc (fun i => z' i - z i) := by
  have hsm : ∀ w : ι → ℝ, softmaxVec w = softmax 1 w := fun w => by
    funext i; simp [softmaxVec, softmax]
  have hbh := softmax_tvDist_le_tanh_osc (β := 1) zero_le_one z z'
  rw [← hsm z, ← hsm z', one_mul, tvDist_symm] at hbh
  have htanh := tanh_le_self (div_nonneg (osc_nonneg (fun i => z' i - z i)) (by norm_num : (0 : ℝ) ≤ 4))
  unfold tvDist at hbh
  linarith

/-- Kullback–Leibler divergence `D_KL(p ‖ q) = ∑_i p_i log (p_i / q_i)` (with `0 log 0 = 0`). -/
def klDiv {ι : Type*} [Fintype ι] (p q : ι → ℝ) : ℝ :=
  ∑ i : ι, p i * Real.log (p i / q i)

/-- Finite log-sum inequality for `p ≥ 0` and `q > 0` on `S`. -/
theorem log_sum_inequality {ι : Type*} (S : Finset ι) (p q : ι → ℝ)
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
      rw [Finset.sum_sub_distrib, ← Finset.mul_sum]
      change P - (P / Q) * Q = 0
      field_simp [hQ.ne']; ring
    rw [hlhs, Finset.sum_sub_distrib, ← Finset.sum_mul] at hsum
    linarith

/-- Gibbs' inequality: `0 ≤ klDiv p q` for `IsProbVec p` and `IsStrictProbVec q`. -/
theorem klDiv_nonneg {ι : Type*} [Fintype ι] {p q : ι → ℝ}
    (hp : IsProbVec p) (hq : IsStrictProbVec q) : 0 ≤ klDiv p q := by
  have h := log_sum_inequality Finset.univ p q (fun i _ => hp.1 i) (fun i _ => hq.1 i)
    (by rw [hq.2]; norm_num)
  rwa [hp.2, hq.2, div_one, Real.log_one, mul_zero] at h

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
      rw [(hderiv t ht_icc).deriv]
      exact div_nonneg (sq_nonneg _) (by linarith [ht_icc.2, hb1]))
  have h0b := hmono ⟨le_rfl, hb0⟩ ⟨hb0, le_rfl⟩ hb0
  have hg0 : g 0 = 0 := by simp [g]
  dsimp only [g] at h0b
  linarith

/-- Elementary binary Pinsker inequality: `2 (a - b)² ≤ d_KL(a ‖ b)`. -/
theorem binary_kl_ge_two_sq {a b : ℝ} (ha0 : 0 ≤ a) (ha1 : a ≤ 1) (hb0 : 0 < b) (hb1 : b < 1) :
    2 * (a - b) ^ 2 ≤ a * Real.log (a / b) + (1 - a) * Real.log ((1 - a) / (1 - b)) := by
  rcases eq_or_lt_of_le ha0 with rfl | ha_pos
  · simpa [Real.log_inv] using binary_kl_zero_ge_two_sq hb0.le hb1
  rcases eq_or_lt_of_le ha1 with rfl | ha_lt1
  · have h := binary_kl_zero_ge_two_sq (sub_nonneg.mpr hb1.le) (by linarith : 1 - b < 1)
    rw [show 1 - (1 - b) = b by ring] at h
    simpa [Real.log_inv] using h
  · let g : ℝ → ℝ := fun t =>
      a * Real.log a - a * Real.log t + (1 - a) * Real.log (1 - a) - (1 - a) * Real.log (1 - t) -
        2 * (a - t) ^ 2
    have hg_eq : ∀ t : ℝ, 0 < t → t < 1 →
        g t = a * Real.log (a / t) + (1 - a) * Real.log ((1 - a) / (1 - t)) - 2 * (a - t) ^ 2 :=
      fun t ht0 ht1 => by
        dsimp only [g]
        rw [Real.log_div ha_pos.ne' ht0.ne',
          Real.log_div (sub_pos.mpr ha_lt1).ne' (sub_pos.mpr ht1).ne']
        ring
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
        Real.log_one]
      ring
    have hgb_nonneg : 0 ≤ g b := by
      rcases le_total b a with hba | hab
      · have hanti : AntitoneOn g (Set.Icc b a) := antitoneOn_of_deriv_nonpos (convex_Icc b a)
          (fun t ht => (hderiv t (lt_of_lt_of_le hb0 ht.1)
            (lt_of_le_of_lt ht.2 ha_lt1)).continuousAt.continuousWithinAt)
          (fun t ht => (hderiv t (lt_of_lt_of_le hb0 (interior_subset ht).1)
            (lt_of_le_of_lt (interior_subset ht).2 ha_lt1)).differentiableAt.differentiableWithinAt)
          (fun t ht => by
            have ht_icc := interior_subset ht
            have ht0 := lt_of_lt_of_le hb0 ht_icc.1
            have ht1 := lt_of_le_of_lt ht_icc.2 ha_lt1
            rw [(hderiv t ht0 ht1).deriv]
            exact div_nonpos_of_nonpos_of_nonneg
              (mul_nonpos_of_nonpos_of_nonneg (sub_nonpos.mpr ht_icc.2) (sq_nonneg _))
              (mul_pos ht0 (sub_pos.mpr ht1)).le)
        linarith [hanti ⟨le_rfl, hba⟩ ⟨hba, le_rfl⟩ hba]
      · have hmono : MonotoneOn g (Set.Icc a b) := monotoneOn_of_deriv_nonneg (convex_Icc a b)
          (fun t ht => (hderiv t (lt_of_lt_of_le ha_pos ht.1)
            (lt_of_le_of_lt ht.2 hb1)).continuousAt.continuousWithinAt)
          (fun t ht => (hderiv t (lt_of_lt_of_le ha_pos (interior_subset ht).1)
            (lt_of_le_of_lt (interior_subset ht).2 hb1)).differentiableAt.differentiableWithinAt)
          (fun t ht => by
            have ht_icc := interior_subset ht
            have ht0 := lt_of_lt_of_le ha_pos ht_icc.1
            have ht1 := lt_of_le_of_lt ht_icc.2 hb1
            rw [(hderiv t ht0 ht1).deriv]
            exact div_nonneg (mul_nonneg (sub_nonneg.mpr ht_icc.1) (sq_nonneg _))
              (mul_pos ht0 (sub_pos.mpr ht1)).le)
        linarith [hmono ⟨le_rfl, hab⟩ ⟨hab, le_rfl⟩ hab]
    rw [hg_eq b hb0 hb1] at hgb_nonneg
    linarith

/-- Binary event data-processing inequality for KL divergence. -/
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

/-- **Pinsker's Inequality (`2 * TV(p, q)² ≤ D_KL(p ‖ q)`):**
for any finite probability vector `p` and strictly positive probability vector `q`. -/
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
      Finset.sum_sub_distrib]
    ring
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
      rw [htv_eq, hA_univ, hp.2, hq.2, sub_self]
      nlinarith [klDiv_nonneg hp hq]
  · rw [htv_eq, Finset.not_nonempty_iff_eq_empty.mp hA, Finset.sum_empty, Finset.sum_empty, sub_self]
    nlinarith [klDiv_nonneg hp hq]

/-- Square-root TV form of Pinsker's inequality: `tvDist p q ≤ √(klDiv p q / 2)`. -/
theorem tvDist_le_sqrt_half_klDiv {ι : Type*} [Fintype ι] {p q : ι → ℝ}
    (hp : IsProbVec p) (hq : IsStrictProbVec q) :
    tvDist p q ≤ Real.sqrt (klDiv p q / 2) := by
  have htv_nn : 0 ≤ tvDist p q := tvDist_nonneg p q
  rw [← Real.sqrt_sq htv_nn]
  exact Real.sqrt_le_sqrt (by linarith [pinsker_inequality hp hq])

/-- Dot product restricted to finite support `s : Finset ι`. -/
def dotOn {ι : Type*} (s : Finset ι) (w x : ι → ℝ) : ℝ :=
  ∑ i ∈ s, w i * x i

/-- `ℓ₁` norm restricted to finite support `s : Finset ι`. -/
def l1Norm {ι : Type*} (s : Finset ι) (w : ι → ℝ) : ℝ :=
  ∑ i ∈ s, |w i|

/-- Uniform coordinatewise quantization error bound: `|qx i - x i| ≤ Δ / 2` on `s`. -/
def UniformQuantError {ι : Type*} (s : Finset ι) (Δ : ℝ) (x qx : ι → ℝ) : Prop :=
  ∀ i ∈ s, |qx i - x i| ≤ Δ / 2

/-- Exact `ℓ₁`/`ℓ∞` Hölder quantization error bound:
`UniformQuantError s Δ x qx → |⟨w, qx⟩ - ⟨w, x⟩| ≤ (Δ / 2) * ‖w‖₁`. -/
theorem quant_dot_error_bound {ι : Type*} (s : Finset ι) (w x qx : ι → ℝ) (Δ : ℝ)
    (herr : UniformQuantError s Δ x qx) :
    |dotOn s w qx - dotOn s w x| ≤ (Δ / 2) * l1Norm s w := by
  have hdiff : dotOn s w qx - dotOn s w x = ∑ i ∈ s, w i * (qx i - x i) := by
    unfold dotOn
    rw [← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  rw [hdiff]
  calc |∑ i ∈ s, w i * (qx i - x i)|
      ≤ ∑ i ∈ s, |w i * (qx i - x i)| := Finset.abs_sum_le_sum_abs _ _
    _ = ∑ i ∈ s, |w i| * |qx i - x i| := Finset.sum_congr rfl fun i _ => abs_mul _ _
    _ ≤ ∑ i ∈ s, |w i| * (Δ / 2) :=
        Finset.sum_le_sum fun i hi => mul_le_mul_of_nonneg_left (herr i hi) (abs_nonneg _)
    _ = (Δ / 2) * l1Norm s w := by
        unfold l1Norm
        rw [← Finset.sum_mul, mul_comm]

/-- Partition function `Z(q, β, r) = ∑_i q_i exp(β r_i)` for an exponentially tilted prior `q`. -/
def tiltedPartition {ι : Type*} [Fintype ι] (q : ι → ℝ) (β : ℝ) (r : ι → ℝ) : ℝ :=
  ∑ i : ι, q i * Real.exp (β * r i)

/-- Exponentially tilted RLHF policy `π*(i) = q_i exp(β r_i) / ∑_j q_j exp(β r_j)`. -/
def tiltedSoftmax {ι : Type*} [Fintype ι] (q : ι → ℝ) (β : ℝ) (r : ι → ℝ) (i : ι) : ℝ :=
  q i * Real.exp (β * r i) / tiltedPartition q β r

/-- KL-regularized free energy `β⁻¹ log (∑_i q_i exp(β r_i))`. -/
def tiltedFreeEnergy {ι : Type*} [Fintype ι] (q : ι → ℝ) (β : ℝ) (r : ι → ℝ) : ℝ :=
  β⁻¹ * Real.log (tiltedPartition q β r)

theorem tiltedPartition_pos {ι : Type*} [Fintype ι] [Nonempty ι] {q : ι → ℝ}
    (hq : ∀ i, 0 < q i) (β : ℝ) (r : ι → ℝ) : 0 < tiltedPartition q β r :=
  Finset.sum_pos (fun i _ => mul_pos (hq i) (Real.exp_pos (β * r i))) Finset.univ_nonempty

theorem tiltedSoftmax_pos {ι : Type*} [Fintype ι] [Nonempty ι] {q : ι → ℝ}
    (hq : ∀ i, 0 < q i) (β : ℝ) (r : ι → ℝ) (i : ι) : 0 < tiltedSoftmax q β r i :=
  div_pos (mul_pos (hq i) (Real.exp_pos (β * r i))) (tiltedPartition_pos hq β r)

theorem tiltedSoftmax_sum_one {ι : Type*} [Fintype ι] [Nonempty ι] {q : ι → ℝ}
    (hq : ∀ i, 0 < q i) (β : ℝ) (r : ι → ℝ) : ∑ i : ι, tiltedSoftmax q β r i = 1 := by
  unfold tiltedSoftmax
  rw [← Finset.sum_div]
  exact div_self (tiltedPartition_pos hq β r).ne'

theorem tiltedSoftmax_isStrictProbVec {ι : Type*} [Fintype ι] [Nonempty ι] {q : ι → ℝ}
    (hq : ∀ i, 0 < q i) (β : ℝ) (r : ι → ℝ) : IsStrictProbVec (tiltedSoftmax q β r) :=
  ⟨tiltedSoftmax_pos hq β r, tiltedSoftmax_sum_one hq β r⟩

end CorePrimitives

/-! ## Section 2: Stochastic Channels, Blackwell–QIF Data-Processing, Lumpability & Autoregressive Quotients -/

section StochasticQIFAndLumpability

/-- A finite row-stochastic channel `K : X → Y → ℝ` (`∀ x, IsProbDist (K x)`). -/
def IsStochasticChannel {X Y : Type*} [Fintype Y] (K : X → Y → ℝ) : Prop :=
  ∀ x : X, IsProbDist (K x)

/-- Matrix composition `(K * G)(x, z) = ∑_y K(x, y) G(y, z)` of two finite channels. -/
def channelComp {X Y Z : Type*} [Fintype Y] (K : X → Y → ℝ) (G : Y → Z → ℝ) (x : X) (z : Z) : ℝ :=
  ∑ y : Y, K x y * G y z

/-- Deterministic post-processing / coarse-pattern quotient `π : Y → Z` represented as a
`0/1`-valued row-stochastic garbling matrix. -/
def detGarbling {Y Z : Type*} [DecidableEq Z] (π : Y → Z) (y : Y) (z : Z) : ℝ :=
  if π y = z then 1 else 0

/-- Prior $g$-vulnerability `V_g(μ) = max_w ∑_x μ(x) g(w, x)`. -/
def priorGVuln {X W : Type*} [Fintype X] [Fintype W] [Nonempty W]
    (μ : X → ℝ) (g : W → X → ℝ) : ℝ :=
  (Finset.univ : Finset W).sup' Finset.univ_nonempty (fun w => ∑ x : X, μ x * g w x)

/-- Posterior $g$-vulnerability `V_g(μ, K) = ∑_y max_w ∑_x μ(x) K(x, y) g(w, x)` of a channel
`K : X → Y → ℝ` under prior `μ` and adversary gain matrix `g : W → X → ℝ`. -/
def postGVuln {X Y W : Type*} [Fintype X] [Fintype Y] [Fintype W] [Nonempty W]
    (μ : X → ℝ) (K : X → Y → ℝ) (g : W → X → ℝ) : ℝ :=
  ∑ y : Y,
    (Finset.univ : Finset W).sup' Finset.univ_nonempty (fun w => ∑ x : X, μ x * K x y * g w x)

/-- Standard Bayes identity gain matrix `g(w, x) = 1_{w = x}`. -/
def bayesGain {X : Type*} [DecidableEq X] (w x : X) : ℝ :=
  if w = x then 1 else 0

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

/-- Composing a stochastic channel `K` with a deterministic quotient `detGarbling π` sums fiber
probabilities `∑_{y : π y = z} K(x, y)`. -/
theorem channelComp_detGarbling {X Y Z : Type*} [Fintype Y] [DecidableEq Z]
    (K : X → Y → ℝ) (π : Y → Z) (x : X) (z : Z) :
    channelComp K (detGarbling π) x z =
      ∑ y ∈ Finset.univ.filter (fun y => π y = z), K x y := by
  unfold channelComp detGarbling
  rw [Finset.sum_filter]
  refine Finset.sum_congr rfl fun y _ => ?_
  split_ifs <;> ring

/-- **Nonnegativity of Information Gain (`priorGVuln_le_postGVuln`):**
Observing the output of any stochastic channel `K` never decreases an adversary's optimal
$g$-vulnerability (`V_g(μ) ≤ V_g(μ, K)`). -/
theorem priorGVuln_le_postGVuln {X Y W : Type*} [Fintype X] [Fintype Y] [Fintype W] [Nonempty W]
    (μ : X → ℝ) {K : X → Y → ℝ} (hK : IsStochasticChannel K) (g : W → X → ℝ) :
    priorGVuln μ g ≤ postGVuln μ K g := by
  unfold priorGVuln postGVuln
  rw [Finset.sup'_le_iff]
  intro w _
  have hsum : ∑ x : X, μ x * g w x = ∑ y : Y, ∑ x : X, μ x * K x y * g w x := by
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun x _ => ?_
    have hfactor : ∑ y : Y, μ x * K x y * g w x = (μ x * g w x) * ∑ y : Y, K x y := by
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun y _ => by ring
    rw [hfactor, (hK x).2, mul_one]
  rw [hsum]
  refine Finset.sum_le_sum fun y _ => ?_
  exact Finset.le_sup' (fun w' => ∑ x : X, μ x * K x y * g w' x) (Finset.mem_univ w)

/-- **Exact Stochastic Blackwell–QIF Data-Processing Inequality (`blackwell_qif_data_processing`):**
Post-processing any channel `K : X → Y → ℝ` by any row-stochastic garbling `G : Y → Z → ℝ` never
increases posterior $g$-vulnerability (`V_g(μ, K * G) ≤ V_g(μ, K)`), for every prior `μ` and every
real-valued gain matrix `g`. -/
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

/-- Deterministic quotient corollary: coarsening channel outputs by any map `π : Y → Z` never
increases posterior $g$-vulnerability. -/
theorem postGVuln_detQuotient_le {X Y Z W : Type*}
    [Fintype X] [Fintype Y] [Fintype Z] [Fintype W] [Nonempty W] [DecidableEq Z]
    (μ : X → ℝ) (K : X → Y → ℝ) (π : Y → Z) (g : W → X → ℝ) :
    postGVuln μ (channelComp K (detGarbling π)) g ≤ postGVuln μ K g :=
  blackwell_qif_data_processing μ K (detGarbling_isStochasticChannel π) g

/-- **Stochastic Channel Contraction of Total Variation Distance (`tvDist_channelComp_le`):**
Post-processing two channels `K₁, K₂` by any row-stochastic garbling `G` contracts row-wise total
variation distance: `TV((K₁ * G)(x), (K₂ * G)(x)) ≤ TV(K₁(x), K₂(x))`. -/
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

private theorem abs_sup'_sub_sup'_le {α : Type*} (S : Finset α) (hS : S.Nonempty)
    (f₁ f₂ : α → ℝ) (B : ℝ) (hB : ∀ a ∈ S, |f₁ a - f₂ a| ≤ B) :
    |S.sup' hS f₁ - S.sup' hS f₂| ≤ B := by
  rw [abs_le]
  constructor
  · have h2 : S.sup' hS f₂ ≤ S.sup' hS f₁ + B := by
      rw [Finset.sup'_le_iff]
      intro a ha
      have h1 : f₁ a ≤ S.sup' hS f₁ := Finset.le_sup' f₁ ha
      have hd : -(B) ≤ f₁ a - f₂ a := (abs_le.mp (hB a ha)).1
      linarith
    linarith
  · have h1 : S.sup' hS f₁ ≤ S.sup' hS f₂ + B := by
      rw [Finset.sup'_le_iff]
      intro a ha
      have h2 : f₂ a ≤ S.sup' hS f₂ := Finset.le_sup' f₂ ha
      have hd : f₁ a - f₂ a ≤ B := (abs_le.mp (hB a ha)).2
      linarith
    linarith

/-- **Exact Channel TV Stability of Posterior $g$-Vulnerability (`postGVuln_tv_stability`):**
For any nonnegative prior `μ`, any two channels `K₁, K₂ : X → Y → ℝ`, and any gain matrix `g`
bounded by `|g w x| ≤ M_g`,
`|V_g(μ, K₁) - V_g(μ, K₂)| ≤ M_g · ∑_x μ(x) · (2 · TV(K₁(x), K₂(x)))`. -/
theorem postGVuln_tv_stability {X Y W : Type*}
    [Fintype X] [Fintype Y] [Fintype W] [Nonempty W]
    {μ : X → ℝ} (hμ : ∀ x : X, 0 ≤ μ x)
    (K₁ K₂ : X → Y → ℝ) (g : W → X → ℝ) {Mg : ℝ} (hMg : ∀ w x, |g w x| ≤ Mg) :
    |postGVuln μ K₁ g - postGVuln μ K₂ g| ≤
      Mg * ∑ x : X, μ x * (2 * tvDist (K₁ x) (K₂ x)) := by
  unfold postGVuln
  rw [← Finset.sum_sub_distrib]
  have hterm : ∀ y : Y,
      |(Finset.univ : Finset W).sup' Finset.univ_nonempty (fun w => ∑ x : X, μ x * K₁ x y * g w x) -
       (Finset.univ : Finset W).sup' Finset.univ_nonempty (fun w => ∑ x : X, μ x * K₂ x y * g w x)| ≤
      ∑ x : X, μ x * |K₁ x y - K₂ x y| * Mg := by
    intro y
    refine abs_sup'_sub_sup'_le Finset.univ Finset.univ_nonempty _ _ _ (fun w _ => ?_)
    rw [← Finset.sum_sub_distrib]
    calc |∑ x : X, (μ x * K₁ x y * g w x - μ x * K₂ x y * g w x)|
        ≤ ∑ x : X, |μ x * K₁ x y * g w x - μ x * K₂ x y * g w x| :=
          Finset.abs_sum_le_sum_abs _ _
      _ = ∑ x : X, μ x * |K₁ x y - K₂ x y| * |g w x| := by
          refine Finset.sum_congr rfl fun x _ => ?_
          rw [show μ x * K₁ x y * g w x - μ x * K₂ x y * g w x =
            μ x * (K₁ x y - K₂ x y) * g w x by ring,
            abs_mul, abs_mul, abs_of_nonneg (hμ x)]
      _ ≤ ∑ x : X, μ x * |K₁ x y - K₂ x y| * Mg := by
          refine Finset.sum_le_sum fun x _ => ?_
          exact mul_le_mul_of_nonneg_left (hMg w x) (mul_nonneg (hμ x) (abs_nonneg _))
  calc |∑ y : Y, ((Finset.univ : Finset W).sup' Finset.univ_nonempty
          (fun w => ∑ x : X, μ x * K₁ x y * g w x) -
        (Finset.univ : Finset W).sup' Finset.univ_nonempty
          (fun w => ∑ x : X, μ x * K₂ x y * g w x))|
      ≤ ∑ y : Y, |(Finset.univ : Finset W).sup' Finset.univ_nonempty
          (fun w => ∑ x : X, μ x * K₁ x y * g w x) -
        (Finset.univ : Finset W).sup' Finset.univ_nonempty
          (fun w => ∑ x : X, μ x * K₂ x y * g w x)| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ y : Y, ∑ x : X, μ x * |K₁ x y - K₂ x y| * Mg := Finset.sum_le_sum fun y _ => hterm y
    _ = Mg * ∑ x : X, μ x * (2 * tvDist (K₁ x) (K₂ x)) := by
        rw [Finset.sum_comm, Finset.mul_sum]
        refine Finset.sum_congr rfl fun x _ => ?_
        unfold tvDist
        rw [show 2 * ((1 / 2 : ℝ) * ∑ y : Y, |K₁ x y - K₂ x y|) = ∑ y : Y, |K₁ x y - K₂ x y| by ring,
          Finset.mul_sum, Finset.mul_sum]
        refine Finset.sum_congr rfl fun y _ => by ring

/-- Uniform channel TV stability corollary: if `IsProbDist μ` and `∀ x, TV(K₁(x), K₂(x)) ≤ δ`,
then `|V_g(μ, K₁) - V_g(μ, K₂)| ≤ 2 * M_g * δ`. -/
theorem postGVuln_tv_stability_uniform {X Y W : Type*}
    [Fintype X] [Fintype Y] [Fintype W] [Nonempty W]
    {μ : X → ℝ} (hμ : IsProbDist μ)
    (K₁ K₂ : X → Y → ℝ) (g : W → X → ℝ) {Mg δ : ℝ}
    (hMg0 : 0 ≤ Mg) (hMg : ∀ w x, |g w x| ≤ Mg)
    (hδ : ∀ x : X, tvDist (K₁ x) (K₂ x) ≤ δ) :
    |postGVuln μ K₁ g - postGVuln μ K₂ g| ≤ 2 * Mg * δ := by
  have hst := postGVuln_tv_stability hμ.1 K₁ K₂ g hMg
  have hsum : ∑ x : X, μ x * (2 * tvDist (K₁ x) (K₂ x)) ≤ 2 * δ := by
    calc ∑ x : X, μ x * (2 * tvDist (K₁ x) (K₂ x))
        ≤ ∑ x : X, μ x * (2 * δ) :=
          Finset.sum_le_sum fun x _ => mul_le_mul_of_nonneg_left (by linarith [hδ x]) (hμ.1 x)
      _ = (∑ x : X, μ x) * (2 * δ) := (Finset.sum_mul _ _ _).symm
      _ = 2 * δ := by rw [hμ.2, one_mul]
  have hmul := mul_le_mul_of_nonneg_left hsum hMg0
  linarith

/-- **Exact Sharpness of the `2 M_g` Channel TV Stability Constant (`postGVuln_tv_stability_tight`):**
For every `Mg ≥ 0` and every `δ ∈ [0, 1 / 2]`, there exist a uniform binary prior `μ`, a signed
gain matrix `g` with `|g w x| = Mg`, and binary stochastic channels `K₁, K₂` with
`tvDist (K₁ x) (K₂ x) = δ` achieving exact equality `|V_g(μ, K₁) - V_g(μ, K₂)| = 2 * Mg * δ`. -/
theorem postGVuln_tv_stability_tight {Mg δ : ℝ} (hMg : 0 ≤ Mg) (hδ0 : 0 ≤ δ) (hδ1 : δ ≤ 1 / 2) :
    ∃ (μ : Bool → ℝ) (K₁ K₂ : Bool → Bool → ℝ) (g : Bool → Bool → ℝ),
      IsProbDist μ ∧
      IsStochasticChannel K₁ ∧
      IsStochasticChannel K₂ ∧
      (∀ w x, |g w x| ≤ Mg) ∧
      (∀ x, tvDist (K₁ x) (K₂ x) = δ) ∧
      |postGVuln μ K₁ g - postGVuln μ K₂ g| = 2 * Mg * δ := by
  let μ : Bool → ℝ := fun _ => (1 : ℝ) / 2
  let K₁ : Bool → Bool → ℝ := fun x y => if x = y then 1 else 0
  let K₂ : Bool → Bool → ℝ := fun x y => if x = y then 1 - δ else δ
  let g : Bool → Bool → ℝ := fun w x => if w = x then Mg else -Mg
  have hμ : IsProbDist μ := ⟨fun _ => by norm_num [μ], by simp [μ]⟩
  have hK₁ : IsStochasticChannel K₁ := fun x =>
    ⟨fun y => by cases x <;> cases y <;> norm_num [K₁], by cases x <;> simp [K₁]⟩
  have hK₂ : IsStochasticChannel K₂ := fun x =>
    ⟨fun y => by cases x <;> cases y <;> simp [K₂] <;> linarith,
     by cases x <;> simp [K₂]⟩
  have hg : ∀ w x, |g w x| ≤ Mg := fun w x => by
    cases w <;> cases x <;> simp [g, abs_of_nonneg hMg]
  have htv : ∀ x, tvDist (K₁ x) (K₂ x) = δ := fun x => by
    unfold tvDist
    cases x <;> simp only [K₁, K₂, Fintype.sum_bool, ↓reduceIte, Bool.true_eq_false,
      Bool.false_eq_true]
    · rw [show (0 : ℝ) - δ = -δ by ring, show (1 : ℝ) - (1 - δ) = δ by ring,
        abs_neg, abs_of_nonneg hδ0]
      ring
    · rw [show (1 : ℝ) - (1 - δ) = δ by ring, show (0 : ℝ) - δ = -δ by ring,
        abs_neg, abs_of_nonneg hδ0]
      ring
  have hsup_bool : ∀ f : Bool → ℝ,
      (Finset.univ : Finset Bool).sup' Finset.univ_nonempty f = max (f true) (f false) := fun f =>
    le_antisymm
      (Finset.sup'_le _ _ fun b _ => by cases b <;> simp)
      (max_le (Finset.le_sup' f (Finset.mem_univ true)) (Finset.le_sup' f (Finset.mem_univ false)))
  have hV1 : postGVuln μ K₁ g = Mg := by
    unfold postGVuln
    simp only [Fintype.sum_bool, hsup_bool, μ, K₁, g]
    have hmax1 : max ((1 / 2 : ℝ) * 1 * Mg + (1 / 2 : ℝ) * 0 * -Mg)
        ((1 / 2 : ℝ) * 1 * -Mg + (1 / 2 : ℝ) * 0 * Mg) = Mg / 2 := by
      rw [max_eq_left (by linarith)]; ring
    have hmax2 : max ((1 / 2 : ℝ) * 0 * Mg + (1 / 2 : ℝ) * 1 * -Mg)
        ((1 / 2 : ℝ) * 0 * -Mg + (1 / 2 : ℝ) * 1 * Mg) = Mg / 2 := by
      rw [max_eq_right (by linarith)]; ring
    simp only [↓reduceIte, Bool.true_eq_false, Bool.false_eq_true, hmax1, hmax2]
    ring
  have hV2 : postGVuln μ K₂ g = (1 - 2 * δ) * Mg := by
    unfold postGVuln
    simp only [Fintype.sum_bool, hsup_bool, μ, K₂, g, ↓reduceIte, Bool.true_eq_false,
      Bool.false_eq_true]
    have hle : (1 / 2 : ℝ) * (1 - δ) * -Mg + (1 / 2 : ℝ) * δ * Mg ≤
        (1 / 2 : ℝ) * (1 - δ) * Mg + (1 / 2 : ℝ) * δ * -Mg := by nlinarith
    have hle2 : (1 / 2 : ℝ) * δ * Mg + (1 / 2 : ℝ) * (1 - δ) * -Mg ≤
        (1 / 2 : ℝ) * δ * -Mg + (1 / 2 : ℝ) * (1 - δ) * Mg := by nlinarith
    rw [max_eq_left hle, max_eq_right hle2]
    ring
  refine ⟨μ, K₁, K₂, g, hμ, hK₁, hK₂, hg, htv, ?_⟩
  rw [hV1, hV2, show Mg - (1 - 2 * δ) * Mg = 2 * Mg * δ by ring,
    abs_of_nonneg (by positivity)]

/-- Finite-horizon autoregressive next-token transition kernel over vocabulary `V`. -/
abbrev ARPolicy (V : Type*) := (t : ℕ) → (Fin t → V) → V → ℝ

/-- Validity predicate for an autoregressive policy: every conditional distribution is a probability vector. -/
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

/-- One-step autoregressive TV telescoping lemma. -/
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
        |trajProb P T h - trajProb Q T h| * Q T h v +
        trajProb P T h * |P T h v - Q T h v| := fun h v => by
    rw [show trajProb P T h * P T h v - trajProb Q T h * Q T h v =
        (trajProb P T h - trajProb Q T h) * Q T h v + trajProb P T h * (P T h v - Q T h v) by ring]
    exact (abs_add_le _ _).trans_eq (by
      rw [abs_mul, abs_mul, abs_of_nonneg ((hQ T h).1 v), abs_of_nonneg (hPdist.1 h)])
  have hsum_v : ∀ h : Fin T → V,
      ∑ v : V, |trajProb P T h * P T h v - trajProb Q T h * Q T h v| ≤
        |trajProb P T h - trajProb Q T h| + trajProb P T h * ∑ v : V, |P T h v - Q T h v| := fun h => by
    calc ∑ v : V, |trajProb P T h * P T h v - trajProb Q T h * Q T h v|
        ≤ ∑ v : V, (|trajProb P T h - trajProb Q T h| * Q T h v +
            trajProb P T h * |P T h v - Q T h v|) := Finset.sum_le_sum fun v _ => hpt h v
      _ = |trajProb P T h - trajProb Q T h| + trajProb P T h * ∑ v : V, |P T h v - Q T h v| := by
          rw [Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum, (hQ T h).2, mul_one]
  have hsum_all :=
    (Finset.sum_le_sum fun h (_ : h ∈ Finset.univ) => hsum_v h).trans_eq Finset.sum_add_distrib
  have hfactor : ∑ h : Fin T → V, trajProb P T h * ((1 / 2 : ℝ) * ∑ v : V, |P T h v - Q T h v|) =
      (1 / 2 : ℝ) * ∑ h : Fin T → V, trajProb P T h * ∑ v : V, |P T h v - Q T h v| := by
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun _ _ => by ring
  rw [hfactor]
  linarith

/-- Exact telescoping trajectory TV coupling bound:
`TV(P_{1:T}, Q_{1:T}) ≤ ∑_{t < T} 𝔼_{h ~ P_t} [TV(P_t(·|h), Q_t(·|h))]`. -/
theorem autoregressive_tv_telescoping_bound {V : Type*} [Fintype V] {P Q : ARPolicy V}
    (hP : IsValidARPolicy P) (hQ : IsValidARPolicy Q) :
    ∀ T : ℕ,
      tvDist (trajProb P T) (trajProb Q T) ≤
        ∑ t : Fin T, ∑ h : Fin t.val → V,
          trajProb P t.val h * tvDist (P t.val h) (Q t.val h)
  | 0 => by rw [show trajProb P 0 = trajProb Q 0 from rfl, tvDist_self]; simp
  | T + 1 => by
    rw [Fin.sum_univ_castSucc]; simp only [Fin.val_castSucc, Fin.val_last]
    exact (tvDist_trajProb_succ_le hP hQ T).trans
      (add_le_add (autoregressive_tv_telescoping_bound hP hQ T) le_rfl)

/-- Uniform step-wise TV corollary: `TV(P_{1:T}, Q_{1:T}) ≤ T * ε`. -/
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

/-- Probabilistic dynamical lumpability predicate: continuation distributions are constant on
every fiber of `π : S → Q`. -/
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

/-- Irreversible TV loss floor under a non-lumpable quotient. -/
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

/-- Fiber-wise probabilistic lumpability defect `ε(π, K) = max_{π s₁ = π s₂} TV(K s₁, K s₂)`. -/
def lumpabilityDefect {S Q V : Type*} [Fintype S] [Nonempty S] [Fintype V]
    [DecidableEq Q] (π : S → Q) (K : S → V → ℝ) : ℝ :=
  (Finset.univ : Finset (S × S)).sup' Finset.univ_nonempty
    (fun p => if π p.1 = π p.2 then tvDist (K p.1) (K p.2) else 0)

theorem lumpabilityDefect_nonneg {S Q V : Type*} [Fintype S] [Nonempty S] [Fintype V]
    [DecidableEq Q] (π : S → Q) (K : S → V → ℝ) : 0 ≤ lumpabilityDefect π K := by
  obtain ⟨s₀⟩ := ‹Nonempty S›
  have hle : (if π s₀ = π s₀ then tvDist (K s₀) (K s₀) else 0) ≤ lumpabilityDefect π K :=
    Finset.le_sup'
      (f := fun p : S × S => if π p.1 = π p.2 then tvDist (K p.1) (K p.2) else 0)
      (Finset.mem_univ (s₀, s₀))
  simp only [↓reduceIte, tvDist_self] at hle
  exact hle

theorem tvDist_le_lumpabilityDefect {S Q V : Type*} [Fintype S] [Nonempty S] [Fintype V]
    [DecidableEq Q] (π : S → Q) (K : S → V → ℝ) {s₁ s₂ : S} (hfib : π s₁ = π s₂) :
    tvDist (K s₁) (K s₂) ≤ lumpabilityDefect π K := by
  have hle : (if π s₁ = π s₂ then tvDist (K s₁) (K s₂) else 0) ≤ lumpabilityDefect π K :=
    Finset.le_sup'
      (f := fun p : S × S => if π p.1 = π p.2 then tvDist (K p.1) (K p.2) else 0)
      (Finset.mem_univ (s₁, s₂))
  simp only [hfib, ↓reduceIte] at hle
  exact hle

theorem lumpabilityDefect_le_iff {S Q V : Type*} [Fintype S] [Nonempty S] [Fintype V]
    [DecidableEq Q] (π : S → Q) (K : S → V → ℝ) {ε : ℝ} (hε : 0 ≤ ε) :
    lumpabilityDefect π K ≤ ε ↔ ∀ s₁ s₂ : S, π s₁ = π s₂ → tvDist (K s₁) (K s₂) ≤ ε := by
  unfold lumpabilityDefect
  rw [Finset.sup'_le_iff]
  constructor
  · intro h s₁ s₂ hfib
    have h1 := h (s₁, s₂) (Finset.mem_univ _)
    simpa [hfib] using h1
  · intro h ⟨s₁, s₂⟩ _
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
    intro s₁ s₂ hfib
    have heq : K s₁ = K s₂ := funext (hlump s₁ s₂ hfib)
    rw [heq, tvDist_self]

/-- Uniform fiber average of `K : S → V → ℝ` over each `π`-fiber `π⁻¹(q)`. -/
def hoelFiberAvg {S Q V : Type*} [Fintype S] [DecidableEq Q]
    (π : S → Q) (K : S → V → ℝ) (q : Q) (v : V) : ℝ :=
  (1 / ((Finset.univ.filter (fun s : S => π s = q)).card : ℝ)) *
    ∑ s ∈ Finset.univ.filter (fun s : S => π s = q), K s v

theorem hoelFiberAvg_isStochasticChannel {S Q V : Type*} [Fintype S] [Fintype V] [DecidableEq Q]
    {π : S → Q} (hsurj : Function.Surjective π) {K : S → V → ℝ} (hK : IsStochasticChannel K) :
    IsStochasticChannel (hoelFiberAvg π K) := by
  intro q
  obtain ⟨s₀, hs₀⟩ := hsurj q
  let F := Finset.univ.filter (fun s : S => π s = q)
  have hFne : F.Nonempty := ⟨s₀, Finset.mem_filter.mpr ⟨Finset.mem_univ s₀, hs₀⟩⟩
  have hcard_pos : (0 : ℝ) < (F.card : ℝ) := by exact_mod_cast hFne.card_pos
  refine ⟨fun v => mul_nonneg (by positivity) (Finset.sum_nonneg fun s _ => (hK s).1 v), ?_⟩
  unfold hoelFiberAvg
  rw [← Finset.mul_sum, Finset.sum_comm,
    Finset.sum_congr rfl (fun s _ => (hK s).2), Finset.sum_const, nsmul_eq_mul, mul_one]
  change (1 / (F.card : ℝ)) * (F.card : ℝ) = 1
  field_simp [hcard_pos.ne']

/-- Universal fiber-cardinality error bound for the uniform fiber average. -/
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
      |K s v - hoelFiberAvg π K (π s) v| ≤
        (1 / (F.card : ℝ)) * ∑ s' ∈ F, |K s v - K s' v| := fun v => by
    have hdiff : K s v - hoelFiberAvg π K (π s) v =
        (1 / (F.card : ℝ)) * ∑ s' ∈ F, (K s v - K s' v) := by
      unfold hoelFiberAvg
      change K s v - (1 / (F.card : ℝ)) * ∑ s' ∈ F, K s' v =
        (1 / (F.card : ℝ)) * ∑ s' ∈ F, (K s v - K s' v)
      rw [Finset.sum_sub_distrib, Finset.sum_const, nsmul_eq_mul]
      field_simp [hcard_pos.ne']
    rw [hdiff, abs_mul, abs_of_pos (one_div_pos.mpr hcard_pos)]
    exact mul_le_mul_of_nonneg_left (Finset.abs_sum_le_sum_abs _ _) (by positivity)
  have hsum_tv :
      tvDist (K s) (hoelFiberAvg π K (π s)) ≤
        (1 / (F.card : ℝ)) * ∑ s' ∈ F, tvDist (K s) (K s') := by
    unfold tvDist
    calc (1 / 2 : ℝ) * ∑ v : V, |K s v - hoelFiberAvg π K (π s) v|
        ≤ (1 / 2 : ℝ) * ∑ v : V, (1 / (F.card : ℝ)) * ∑ s' ∈ F, |K s v - K s' v| :=
          mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun v _ => hpt v) (by norm_num)
      _ = (1 / (F.card : ℝ)) * ∑ s' ∈ F, ((1 / 2 : ℝ) * ∑ v : V, |K s v - K s' v|) := by
          simp_rw [Finset.mul_sum]
          rw [Finset.sum_comm]
          exact Finset.sum_congr rfl fun s' _ => Finset.sum_congr rfl fun v _ => by ring
  have hsplit : ∑ s' ∈ F, tvDist (K s) (K s') =
      ∑ s' ∈ F.erase s, tvDist (K s) (K s') := by
    rw [← Finset.add_sum_erase F (fun s' => tvDist (K s) (K s')) hsF, tvDist_self, zero_add]
  have herase_le : ∑ s' ∈ F.erase s, tvDist (K s) (K s') ≤
      ((F.card : ℝ) - 1) * lumpabilityDefect π K := by
    have hcard_er : ((F.erase s).card : ℝ) = (F.card : ℝ) - 1 := by
      rw [Finset.card_erase_of_mem hsF, Nat.cast_sub (Finset.card_pos.mpr ⟨s, hsF⟩), Nat.cast_one]
    calc ∑ s' ∈ F.erase s, tvDist (K s) (K s')
        ≤ ∑ _s' ∈ F.erase s, lumpabilityDefect π K :=
          Finset.sum_le_sum fun s' hs' =>
            tvDist_le_lumpabilityDefect π K (Finset.mem_filter.mp (Finset.mem_of_mem_erase hs')).2.symm
      _ = ((F.erase s).card : ℝ) * lumpabilityDefect π K := by
          rw [Finset.sum_const, nsmul_eq_mul]
      _ = ((F.card : ℝ) - 1) * lumpabilityDefect π K := by rw [hcard_er]
  calc tvDist (K s) (hoelFiberAvg π K (π s))
      ≤ (1 / (F.card : ℝ)) * ∑ s' ∈ F, tvDist (K s) (K s') := hsum_tv
    _ = (1 / (F.card : ℝ)) * ∑ s' ∈ F.erase s, tvDist (K s) (K s') := by rw [hsplit]
    _ ≤ (1 / (F.card : ℝ)) * (((F.card : ℝ) - 1) * lumpabilityDefect π K) :=
        mul_le_mul_of_nonneg_left herase_le (by positivity)
    _ = (1 - 1 / (F.card : ℝ)) * lumpabilityDefect π K := by
        field_simp [hcard_pos.ne']

theorem hoelFiberAvg_tvDist_le_defect {S Q V : Type*} [Fintype S] [Nonempty S] [Fintype V]
    [DecidableEq Q] (π : S → Q) (K : S → V → ℝ) (s : S) :
    tvDist (K s) (hoelFiberAvg π K (π s)) ≤ lumpabilityDefect π K := by
  have h1 := hoelFiberAvg_tvDist_le_fiber_factor π K s
  have hfac : 1 - 1 / ((Finset.univ.filter (fun s' : S => π s' = π s)).card : ℝ) ≤ 1 := by
    have hnn : 0 ≤ 1 / ((Finset.univ.filter (fun s' : S => π s' = π s)).card : ℝ) := by positivity
    linarith
  exact h1.trans <|
    (mul_le_mul_of_nonneg_right hfac (lumpabilityDefect_nonneg π K)).trans_eq (one_mul _)

/-- Horizon-`T` autoregressive secret-to-trajectory stochastic channel `x ↦ trajProb (P x) T`. -/
def arTrajChannel {X V : Type*} (P : X → ARPolicy V) (T : ℕ) (x : X) (y : Fin T → V) : ℝ :=
  trajProb (P x) T y

/-- Coarse response-pattern stochastic channel `x ↦ (π_* trajProb (P x) T)` obtained by
post-processing `arTrajChannel P T` with deterministic pattern quotient `π : (Fin T → V) → Q`. -/
def arPatternChannel {X V Q : Type*} [Fintype V] [DecidableEq Q]
    (P : X → ARPolicy V) (T : ℕ) (π : (Fin T → V) → Q) : X → Q → ℝ :=
  channelComp (arTrajChannel P T) (detGarbling π)

theorem arTrajChannel_isStochasticChannel {X V : Type*} [Fintype V]
    {P : X → ARPolicy V} (hP : ∀ x : X, IsValidARPolicy (P x)) (T : ℕ) :
    IsStochasticChannel (arTrajChannel P T) :=
  fun x => trajProb_isProbDist (hP x) T

theorem arPatternChannel_isStochasticChannel {X V Q : Type*}
    [Fintype V] [Fintype Q] [DecidableEq Q]
    {P : X → ARPolicy V} (hP : ∀ x : X, IsValidARPolicy (P x))
    (T : ℕ) (π : (Fin T → V) → Q) :
    IsStochasticChannel (arPatternChannel P T π) :=
  channelComp_isStochasticChannel (arTrajChannel_isStochasticChannel hP T)
    (detGarbling_isStochasticChannel π)

/-- **Universal Macro-Grain QIF Dominance (`patternChannel_gVuln_le_trajChannel`):**
Reporting a coarse response pattern `π(Y)` never increases posterior $g$-vulnerability relative to
exposing raw token trajectories `Y`, for every prior `μ` and every adversary gain matrix `g`. -/
theorem patternChannel_gVuln_le_trajChannel {X V Q W : Type*}
    [Fintype X] [Fintype V] [Fintype Q] [Fintype W] [Nonempty W] [DecidableEq Q]
    (μ : X → ℝ) (P : X → ARPolicy V) (T : ℕ) (π : (Fin T → V) → Q) (g : W → X → ℝ) :
    postGVuln μ (arPatternChannel P T π) g ≤ postGVuln μ (arTrajChannel P T) g :=
  postGVuln_detQuotient_le μ (arTrajChannel P T) π g

/-- **Macro-Grain Optimality of Dynamically Lumpable Autoregressive Quotients:**
Any coarse response-pattern quotient `π : (Fin T → V) → Q` that is dynamically lumpable for a
downstream continuation kernel `K_cont` simultaneously achieves zero downstream continuation
prediction loss and universal QIF dominance `V_g(μ, π(Y)) ≤ V_g(μ, Y)`. -/
theorem lumpable_quotient_optimal_qif_and_zero_loss {X V Q W : Type*}
    [Fintype X] [Fintype V] [Fintype Q] [Fintype W] [Nonempty W] [DecidableEq Q]
    (P : X → ARPolicy V) (T : ℕ) (π : (Fin T → V) → Q)
    (K_cont : (Fin T → V) → V → ℝ) (hlump : IsProbLumpable π K_cont) :
    (∃ Kbar : Q → V → ℝ, ∀ (y : Fin T → V) (v : V), K_cont y v = Kbar (π y) v) ∧
    (∀ (μ : X → ℝ) (g : W → X → ℝ),
      postGVuln μ (arPatternChannel P T π) g ≤ postGVuln μ (arTrajChannel P T) g) :=
  ⟨(lumpable_iff_continuation_factors π K_cont).mp hlump,
   fun μ g => patternChannel_gVuln_le_trajChannel μ P T π g⟩

/-- **Strict Paraphrase-Suppression QIF Vulnerability Drop Witness:**
Explicit 1-token binary paraphrase channel under uniform prior `μ = 1/2` and Bayes gain:
raw token trajectories yield `postGVuln = 1`, while the coarse semantic-pattern quotient attains
the prior baseline `1 / 2 < 1` (a strict 50% leakage reduction). -/
theorem paraphrase_quotient_strict_gVuln_drop :
    let μ : Bool → ℝ := fun _ => (1 : ℝ) / 2
    let P : Bool → ARPolicy Bool := fun x _ _ v => if v = x then 1 else 0
    let π : (Fin 1 → Bool) → Unit := fun _ => ()
    IsProbDist μ ∧
    (∀ x, IsValidARPolicy (P x)) ∧
    postGVuln μ (arTrajChannel P 1) bayesGain = 1 ∧
    postGVuln μ (arPatternChannel P 1 π) bayesGain = (1 : ℝ) / 2 ∧
    postGVuln μ (arPatternChannel P 1 π) bayesGain <
      postGVuln μ (arTrajChannel P 1) bayesGain := by
  intro μ P π
  have hμ : IsProbDist μ := ⟨fun _ => by norm_num [μ], by simp [μ]⟩
  have hP : ∀ x : Bool, IsValidARPolicy (P x) := fun x _ _ =>
    ⟨fun v => by cases x <;> cases v <;> norm_num [P], by cases x <;> simp [P]⟩
  have hsup_bool : ∀ f : Bool → ℝ,
      (Finset.univ : Finset Bool).sup' Finset.univ_nonempty f = max (f true) (f false) := fun f =>
    le_antisymm
      (Finset.sup'_le _ _ fun b _ => by cases b <;> simp)
      (max_le (Finset.le_sup' f (Finset.mem_univ true)) (Finset.le_sup' f (Finset.mem_univ false)))
  let hfin1 : (Fin 1 → Bool) ≃ Bool :=
    { toFun := fun y => y 0
      invFun := fun b _ => b
      left_inv := fun y => by funext i; fin_cases i; rfl
      right_inv := fun _ => rfl }
  have htraj_val : ∀ (x : Bool) (y : Fin 1 → Bool),
      arTrajChannel P 1 x y = if y 0 = x then 1 else 0 := fun x y => by
    simp [arTrajChannel, trajProb, P]
  have hV_raw : postGVuln μ (arTrajChannel P 1) bayesGain = 1 := by
    unfold postGVuln
    have hrew :
        (∑ y : Fin 1 → Bool,
          (Finset.univ : Finset Bool).sup' Finset.univ_nonempty
            (fun w => ∑ x : Bool, μ x * arTrajChannel P 1 x y * bayesGain w x)) =
        ∑ b : Bool,
          (Finset.univ : Finset Bool).sup' Finset.univ_nonempty
            (fun w => ∑ x : Bool, μ x * (if b = x then (1 : ℝ) else 0) * bayesGain w x) :=
      Fintype.sum_equiv hfin1 _ _ (fun y => by simp only [htraj_val]; rfl)
    rw [hrew]
    simp only [Fintype.sum_bool, hsup_bool, μ, bayesGain, ↓reduceIte, Bool.true_eq_false,
      Bool.false_eq_true]
    norm_num
  have hV_pat : postGVuln μ (arPatternChannel P 1 π) bayesGain = (1 : ℝ) / 2 := by
    have hpat_one : ∀ x : Bool, arPatternChannel P 1 π x () = 1 := fun x => by
      have hch := arPatternChannel_isStochasticChannel hP 1 π x
      simpa using hch.2
    unfold postGVuln
    simp only [Fintype.sum_unique, hpat_one, hsup_bool, Fintype.sum_bool, μ, bayesGain,
      ↓reduceIte, Bool.true_eq_false, Bool.false_eq_true]
    norm_num
  exact ⟨hμ, hP, hV_raw, hV_pat, by linarith⟩

/-- **Telescoping Multi-Token QIF Leakage Drift Bound:**
Across any horizon `T : ℕ` and any two valid autoregressive model families `P, Q : X → ARPolicy V`,
total posterior $g$-vulnerability drift is bounded by `2 M_g` times the prior-expected sum of
step-wise conditional TV divergences. -/
theorem autoregressive_qif_telescoping_drift_bound {X V W : Type*}
    [Fintype X] [Fintype V] [Fintype W] [Nonempty W]
    {μ : X → ℝ} (hμ : ∀ x : X, 0 ≤ μ x)
    {P Q : X → ARPolicy V}
    (hP : ∀ x : X, IsValidARPolicy (P x)) (hQ : ∀ x : X, IsValidARPolicy (Q x))
    (g : W → X → ℝ) {Mg : ℝ} (hMg0 : 0 ≤ Mg) (hMg : ∀ w x, |g w x| ≤ Mg) (T : ℕ) :
    |postGVuln μ (arTrajChannel P T) g - postGVuln μ (arTrajChannel Q T) g| ≤
      2 * Mg * ∑ x : X, μ x *
        ∑ t : Fin T, ∑ h : Fin t.val → V,
          trajProb (P x) t.val h * tvDist (P x t.val h) (Q x t.val h) := by
  have hst := postGVuln_tv_stability hμ (arTrajChannel P T) (arTrajChannel Q T) g hMg
  have hsum_le :
      (∑ x : X, μ x * (2 * tvDist (arTrajChannel P T x) (arTrajChannel Q T x))) ≤
        2 * ∑ x : X, μ x *
          ∑ t : Fin T, ∑ h : Fin t.val → V,
            trajProb (P x) t.val h * tvDist (P x t.val h) (Q x t.val h) := by
    rw [Finset.mul_sum]
    refine Finset.sum_le_sum fun x _ => ?_
    have htel := autoregressive_tv_telescoping_bound (hP x) (hQ x) T
    have hmul : μ x * tvDist (arTrajChannel P T x) (arTrajChannel Q T x) ≤
        μ x * ∑ t : Fin T, ∑ h : Fin t.val → V,
          trajProb (P x) t.val h * tvDist (P x t.val h) (Q x t.val h) :=
      mul_le_mul_of_nonneg_left htel (hμ x)
    linarith
  have hmul_mg := mul_le_mul_of_nonneg_left hsum_le hMg0
  linarith

/-- **Coarse Response-Pattern Telescoping Multi-Token QIF Leakage Drift Bound:**
Channel TV contraction lifts the telescoping multi-token bound to any coarse response-pattern
quotient `π : (Fin T → V) → Q_pat`. -/
theorem autoregressive_pattern_qif_telescoping_drift_bound {X V Q_pat W : Type*}
    [Fintype X] [Fintype V] [Fintype Q_pat] [Fintype W] [Nonempty W] [DecidableEq Q_pat]
    {μ : X → ℝ} (hμ : ∀ x : X, 0 ≤ μ x)
    {P Q : X → ARPolicy V}
    (hP : ∀ x : X, IsValidARPolicy (P x)) (hQ : ∀ x : X, IsValidARPolicy (Q x))
    {T : ℕ} (π : (Fin T → V) → Q_pat)
    (g : W → X → ℝ) {Mg : ℝ} (hMg0 : 0 ≤ Mg) (hMg : ∀ w x, |g w x| ≤ Mg) :
    |postGVuln μ (arPatternChannel P T π) g - postGVuln μ (arPatternChannel Q T π) g| ≤
      2 * Mg * ∑ x : X, μ x *
        ∑ t : Fin T, ∑ h : Fin t.val → V,
          trajProb (P x) t.val h * tvDist (P x t.val h) (Q x t.val h) := by
  have hst := postGVuln_tv_stability hμ (arPatternChannel P T π) (arPatternChannel Q T π) g hMg
  have hsum_le :
      (∑ x : X, μ x * (2 * tvDist (arPatternChannel P T π x) (arPatternChannel Q T π x))) ≤
        2 * ∑ x : X, μ x *
          ∑ t : Fin T, ∑ h : Fin t.val → V,
            trajProb (P x) t.val h * tvDist (P x t.val h) (Q x t.val h) := by
    rw [Finset.mul_sum]
    refine Finset.sum_le_sum fun x _ => ?_
    have hcontr : tvDist (arPatternChannel P T π x) (arPatternChannel Q T π x) ≤
        tvDist (arTrajChannel P T x) (arTrajChannel Q T x) :=
      tvDist_channelComp_le (arTrajChannel P T) (arTrajChannel Q T)
        (detGarbling_isStochasticChannel π) x
    have htel := le_trans hcontr (autoregressive_tv_telescoping_bound (hP x) (hQ x) T)
    have hmul := mul_le_mul_of_nonneg_left htel (hμ x)
    linarith
  have hmul_mg := mul_le_mul_of_nonneg_left hsum_le hMg0
  linarith

/-- **Uniform Per-Step QIF Drift Corollary:**
If every step-wise next-token conditional TV divergence satisfies `TV(P(x)_t(·|h), Q(x)_t(·|h)) ≤ ε`,
then across a `T`-token rollout both raw trajectory and coarse pattern $g$-vulnerabilities drift by
at most `2 * Mg * T * ε`. -/
theorem autoregressive_qif_uniform_step_drift_bound {X V Q_pat W : Type*}
    [Fintype X] [Fintype V] [Fintype Q_pat] [Fintype W] [Nonempty W] [DecidableEq Q_pat]
    {μ : X → ℝ} (hμ : IsProbDist μ)
    {P Q : X → ARPolicy V}
    (hP : ∀ x : X, IsValidARPolicy (P x)) (hQ : ∀ x : X, IsValidARPolicy (Q x))
    {T : ℕ} (π : (Fin T → V) → Q_pat)
    (g : W → X → ℝ) {Mg ε : ℝ} (hMg0 : 0 ≤ Mg) (hMg : ∀ w x, |g w x| ≤ Mg)
    (hε : ∀ (x : X) (t : ℕ) (h : Fin t → V), tvDist (P x t h) (Q x t h) ≤ ε) :
    |postGVuln μ (arTrajChannel P T) g - postGVuln μ (arTrajChannel Q T) g| ≤
      2 * Mg * ((T : ℝ) * ε) ∧
    |postGVuln μ (arPatternChannel P T π) g - postGVuln μ (arPatternChannel Q T π) g| ≤
      2 * Mg * ((T : ℝ) * ε) := by
  have htraj_tv : ∀ x : X, tvDist (arTrajChannel P T x) (arTrajChannel Q T x) ≤ (T : ℝ) * ε :=
    fun x => autoregressive_tv_uniform_step_bound (hP x) (hQ x) (hε x) T
  have hpat_tv : ∀ x : X,
      tvDist (arPatternChannel P T π x) (arPatternChannel Q T π x) ≤ (T : ℝ) * ε := fun x =>
    le_trans
      (tvDist_channelComp_le (arTrajChannel P T) (arTrajChannel Q T)
        (detGarbling_isStochasticChannel π) x)
      (htraj_tv x)
  exact ⟨postGVuln_tv_stability_uniform hμ (arTrajChannel P T) (arTrajChannel Q T) g hMg0 hMg htraj_tv,
    postGVuln_tv_stability_uniform hμ (arPatternChannel P T π) (arPatternChannel Q T π) g hMg0 hMg hpat_tv⟩

end StochasticQIFAndLumpability

/-! ## Section 3: Sharp Shannon Entropy Continuity & Causal Emergence 2.0 Continuity -/

section SharpEntropyContinuity

/-- Shannon entropy `H(p) = -∑_x p(x) log p(x)` (natural logarithm; `0 * log 0 = 0`). -/
def shannonEnt {X : Type*} [Fintype X] (p : X → ℝ) : ℝ :=
  -∑ x : X, p x * Real.log (p x)

/-- Binary Shannon entropy `h₂(t) = -(t log t + (1 - t) log (1 - t))`. -/
def binaryEntropy (t : ℝ) : ℝ :=
  -(t * Real.log t + (1 - t) * Real.log (1 - t))

/-- Uniform-intervention mean effect distribution `E_F(y) = (1 / |X|) ∑_x T(x, y)`. -/
def meanEffect {X : Type*} [Fintype X] (T : X → X → ℝ) (y : X) : ℝ :=
  (1 / (Fintype.card X : ℝ)) * ∑ x : X, T x y

/-- Uniform average conditional row entropy `(1 / |X|) ∑_x H(T(x, ·))`. -/
def meanRowEnt {X : Type*} [Fintype X] (T : X → X → ℝ) : ℝ :=
  (1 / (Fintype.card X : ℝ)) * ∑ x : X, shannonEnt (T x)

/-- Hoel Causal Emergence 2.0 size-free Determinism `Det(T) = 1 - meanRowEnt(T) / log |X|`. -/
def determinism {X : Type*} [Fintype X] (T : X → X → ℝ) : ℝ :=
  1 - meanRowEnt T / Real.log (Fintype.card X : ℝ)

/-- Hoel Causal Emergence 2.0 size-free Degeneracy `Deg(T) = 1 - H(meanEffect T) / log |X|`. -/
def degeneracy {X : Type*} [Fintype X] (T : X → X → ℝ) : ℝ :=
  1 - shannonEnt (meanEffect T) / Real.log (Fintype.card X : ℝ)

/-- Hoel Causal Emergence 2.0 Causal Primitives `CP(T) = Det(T) - Deg(T) = I(X_unif; Y) / log |X|`. -/
def causalPrimitives {X : Type*} [Fintype X] (T : X → X → ℝ) : ℝ :=
  determinism T - degeneracy T

/-- Representative-section macro kernel `T_σ(q, q') = (T_micro * detGarbling π)(σ q, q')`. -/
def sectionKernel {S Q : Type*} [Fintype S] [DecidableEq Q]
    (π : S → Q) (T_micro : S → S → ℝ) (σ : Q → S) : Q → Q → ℝ :=
  fun q => channelComp T_micro (detGarbling π) (σ q)

/-- Uniform fiber-averaged macro kernel `T̄_Hoel = hoelFiberAvg π (T_micro * detGarbling π)`. -/
def hoelMacroKernel {S Q : Type*} [Fintype S] [DecidableEq Q]
    (π : S → Q) (T_micro : S → S → ℝ) : Q → Q → ℝ :=
  hoelFiberAvg π (channelComp T_micro (detGarbling π))

theorem sectionKernel_isStochasticChannel {S Q : Type*} [Fintype S] [Fintype Q] [DecidableEq Q]
    (π : S → Q) {T_micro : S → S → ℝ} (hTm : IsStochasticChannel T_micro) (σ : Q → S) :
    IsStochasticChannel (sectionKernel π T_micro σ) := fun q =>
  channelComp_isStochasticChannel hTm (detGarbling_isStochasticChannel π) (σ q)

theorem hoelMacroKernel_isStochasticChannel {S Q : Type*} [Fintype S] [Fintype Q] [DecidableEq Q]
    {π : S → Q} (hsurj : Function.Surjective π) {T_micro : S → S → ℝ}
    (hTm : IsStochasticChannel T_micro) :
    IsStochasticChannel (hoelMacroKernel π T_micro) :=
  hoelFiberAvg_isStochasticChannel hsurj
    (channelComp_isStochasticChannel hTm (detGarbling_isStochasticChannel π))

/-- Elementary Gibbs inequality on any finset `s`:
for `a ≥ 0` and `b > 0`, `∑ a_i log(b_i) - ∑ a_i log(a_i) ≤ ∑ b_i - ∑ a_i`. -/
theorem gibbs_sum_le {ι : Type*} (s : Finset ι) (a b : ι → ℝ)
    (ha : ∀ i ∈ s, 0 ≤ a i) (hb : ∀ i ∈ s, 0 < b i) :
    (∑ i ∈ s, a i * Real.log (b i)) - (∑ i ∈ s, a i * Real.log (a i)) ≤
      (∑ i ∈ s, b i) - (∑ i ∈ s, a i) := by
  rw [← Finset.sum_sub_distrib, ← Finset.sum_sub_distrib]
  refine Finset.sum_le_sum fun i hi => ?_
  rcases eq_or_lt_of_le (ha i hi) with h0 | hapos
  · rw [← h0]
    simp [(hb i hi).le]
  · have hlog : Real.log (b i / a i) ≤ b i / a i - 1 :=
      Real.log_le_sub_one_of_pos (div_pos (hb i hi) hapos)
    rw [Real.log_div (hb i hi).ne' hapos.ne'] at hlog
    have hmul := mul_le_mul_of_nonneg_left hlog hapos.le
    rw [mul_sub, mul_sub, mul_div_cancel₀ _ hapos.ne', mul_one] at hmul
    exact hmul

/-- Exact attainment of Fano's entropy formula when all `N - 1` off-needle coordinates share
uniform mass `(1 - q) / (N - 1)`. -/
theorem fano_entropy_attained {ι : Type*} [Fintype ι] [DecidableEq ι]
    (hN : 2 ≤ Fintype.card ι) (i₀ : ι) {q : ℝ} (hq1 : q < 1) :
    shannonEnt (fun j => if j = i₀ then q else (1 - q) / ((Fintype.card ι : ℝ) - 1)) =
      binaryEntropy q + (1 - q) * Real.log ((Fintype.card ι : ℝ) - 1) := by
  have hN1_pos : (0 : ℝ) < (Fintype.card ι : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (Fintype.card ι : ℝ) := Nat.ofNat_le_cast.mpr hN
    linarith
  have hrem_pos : 0 < 1 - q := sub_pos.mpr hq1
  have hcard_erase : ((Finset.univ.erase i₀).card : ℝ) = (Fintype.card ι : ℝ) - 1 := by
    rw [Finset.card_erase_of_mem (Finset.mem_univ i₀), Finset.card_univ,
      Nat.cast_sub (by omega : 1 ≤ Fintype.card ι), Nat.cast_one]
  unfold shannonEnt binaryEntropy
  rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i₀)]
  simp only [↓reduceIte]
  have hrest :
      ∑ j ∈ Finset.univ.erase i₀,
          (if j = i₀ then q else (1 - q) / ((Fintype.card ι : ℝ) - 1)) *
            Real.log (if j = i₀ then q else (1 - q) / ((Fintype.card ι : ℝ) - 1)) =
        (1 - q) * (Real.log (1 - q) - Real.log ((Fintype.card ι : ℝ) - 1)) := by
    have hconst :
        ∑ j ∈ Finset.univ.erase i₀,
            (if j = i₀ then q else (1 - q) / ((Fintype.card ι : ℝ) - 1)) *
              Real.log (if j = i₀ then q else (1 - q) / ((Fintype.card ι : ℝ) - 1)) =
          ∑ _j ∈ Finset.univ.erase i₀,
            ((1 - q) / ((Fintype.card ι : ℝ) - 1)) *
              Real.log ((1 - q) / ((Fintype.card ι : ℝ) - 1)) := by
      refine Finset.sum_congr rfl fun j hj => ?_
      have hne : j ≠ i₀ := (Finset.mem_erase.mp hj).1
      simp [hne]
    rw [hconst, Finset.sum_const, nsmul_eq_mul, hcard_erase, ← mul_assoc,
      mul_div_cancel₀ _ hN1_pos.ne', Real.log_div hrem_pos.ne' hN1_pos.ne']
  rw [hrest]
  ring

theorem qaryEntropy_eq_mul_log_add_binEntropy (n : ℕ) (ε : ℝ) :
    Real.qaryEntropy n ε = ε * Real.log ((n : ℝ) - 1) + Real.binEntropy ε := by
  unfold Real.qaryEntropy; push_cast; ring

theorem binEntropy_eq_neg_mul_log (ε : ℝ) :
    Real.binEntropy ε = -(ε * Real.log ε) - (1 - ε) * Real.log (1 - ε) := by
  unfold Real.binEntropy; rw [Real.log_inv, Real.log_inv]; ring

theorem binaryEntropy_eq_binEntropy (t : ℝ) : binaryEntropy t = Real.binEntropy t := by
  rw [binEntropy_eq_neg_mul_log]; unfold binaryEntropy; ring

theorem qaryEntropy_one_sub_inv_eq_log {n : ℕ} (hn : 2 ≤ n) :
    Real.qaryEntropy n (1 - 1 / (n : ℝ)) = Real.log n := by
  have hn' : (2 : ℝ) ≤ n := by exact_mod_cast hn
  have hnpos : (0 : ℝ) < n := by linarith
  have hn1 : (0 : ℝ) < n - 1 := by linarith
  have h1 : (1 : ℝ) - 1 / n = (n - 1) / n := by field_simp
  rw [qaryEntropy_eq_mul_log_add_binEntropy, Real.binEntropy_one_sub, binEntropy_eq_neg_mul_log,
    h1, Real.log_div hn1.ne' hnpos.ne', one_div, Real.log_inv]
  field_simp
  ring

theorem one_sub_inv_mem {n : ℕ} (hn : 2 ≤ n) : 0 ≤ 1 - 1 / (n : ℝ) ∧ 1 - 1 / (n : ℝ) < 1 := by
  have hn' : (2 : ℝ) ≤ n := by exact_mod_cast hn
  refine ⟨by rw [sub_nonneg, div_le_one (by linarith)]; linarith, ?_⟩
  have : 0 < 1 / (n : ℝ) := by positivity
  linarith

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
    · have hlog :=
        Real.log_le_sub_one_of_pos (show 0 < 1 / ((Fintype.card X : ℝ) * p x) by positivity)
      rw [one_div, Real.log_inv, Real.log_mul hn_pos.ne' hpos.ne'] at hlog
      have hmul := mul_le_mul_of_nonneg_left hlog hpos.le
      have hrhs : p x * (((Fintype.card X : ℝ) * p x)⁻¹ - 1) = 1 / (Fintype.card X : ℝ) - p x := by
        field_simp [hn_pos.ne', hpos.ne']
      linarith
  have hsum := Finset.sum_le_sum fun x (_ : x ∈ Finset.univ) => hterm x
  have hlhs : ∑ x : X, p x * (-Real.log (Fintype.card X : ℝ) - Real.log (p x)) =
      -Real.log (Fintype.card X : ℝ) + shannonEnt p := by
    unfold shannonEnt
    rw [Finset.sum_congr rfl fun x _ =>
      show p x * (-Real.log (Fintype.card X : ℝ) - Real.log (p x)) =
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
    have hsum : ∑ x : X, shannonEnt (T x) ≤ (Fintype.card X : ℝ) * Real.log (Fintype.card X : ℝ) := by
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

theorem causalPrimitives_eq_zero_of_const_rows {X : Type*} [Fintype X]
    (p : X → ℝ) (hn : 1 ≤ Fintype.card X) :
    causalPrimitives (fun _ : X => p) = 0 := by
  have hn_pos : (0 : ℝ) < (Fintype.card X : ℝ) := by exact_mod_cast hn
  have hme : meanEffect (fun _ : X => p) = p := funext fun _ => by
    unfold meanEffect; rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]; field_simp [hn_pos.ne']
  have hmre : meanRowEnt (fun _ : X => p) = shannonEnt p := by
    unfold meanRowEnt; rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]; field_simp [hn_pos.ne']
  rw [causalPrimitives_eq_mi_div_log, hme, hmre, sub_self, zero_div]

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
        unfold tvDist
        simp_rw [Finset.mul_sum]
        rw [Finset.sum_comm]
        exact Finset.sum_congr rfl fun q _ => Finset.sum_congr rfl fun y _ => by ring
    _ ≤ (1 / (Fintype.card Q : ℝ)) * ∑ _q : Q, δ :=
        mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun q _ => hδ q) (by positivity)
    _ = δ := by rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]; field_simp [hn_pos.ne']

/-- One-term Gibbs inequality `a log c - a log a ≤ c - a`. -/
theorem mul_log_sub_mul_log_le {a c : ℝ} (ha : 0 ≤ a) (hc : 0 < c) :
    a * Real.log c - a * Real.log a ≤ c - a := by
  simpa using gibbs_sum_le (Finset.univ : Finset Unit) (fun _ => a) (fun _ => c)
    (fun _ _ => ha) (fun _ _ => hc)

/-- Weighted two-point log-sum inequality (pointwise concavity of `-t log t` with weights
`1 - w, w`). -/
theorem mul_log_add_le_of_weights {m b w : ℝ} (hm : 0 ≤ m) (hb : 0 ≤ b)
    (hw0 : 0 < w) (hw1 : w < 1) :
    (m + b) * Real.log (m + b) + m * Real.log (1 - w) + b * Real.log w ≤
      m * Real.log m + b * Real.log b := by
  rcases (add_nonneg hm hb).eq_or_lt with hs | hs
  · have hm0 : m = 0 := by linarith
    have hb0 : b = 0 := by linarith
    subst hm0; subst hb0; simp
  · have h1 := mul_log_sub_mul_log_le hm (mul_pos (sub_pos.2 hw1) hs)
    have h2 := mul_log_sub_mul_log_le hb (mul_pos hw0 hs)
    rw [Real.log_mul (sub_pos.2 hw1).ne' hs.ne'] at h1
    rw [Real.log_mul hw0.ne' hs.ne'] at h2
    nlinarith

/-- Superadditivity of `t log t` on `[0, ∞)`, i.e. subadditivity of `-t log t`. -/
theorem mul_log_add_mul_log_le {x y : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y) :
    x * Real.log x + y * Real.log y ≤ (x + y) * Real.log (x + y) := by
  have h1 : x * Real.log x ≤ x * Real.log (x + y) := by
    rcases hx.eq_or_lt with rfl | hxpos
    · simp
    · exact mul_le_mul_of_nonneg_left (Real.log_le_log hxpos (by linarith)) hxpos.le
  have h2 : y * Real.log y ≤ y * Real.log (x + y) := by
    rcases hy.eq_or_lt with rfl | hypos
    · simp
    · exact mul_le_mul_of_nonneg_left (Real.log_le_log hypos (by linarith)) hypos.le
  have h3 := add_mul x y (Real.log (x + y))
  linarith

/-- `b log b ≤ b log ε` for `0 ≤ b ≤ ε`. -/
theorem mul_log_le_mul_log_of_le {b ε : ℝ} (hb : 0 ≤ b) (hbε : b ≤ ε) :
    b * Real.log b ≤ b * Real.log ε := by
  rcases hb.eq_or_lt with rfl | hbpos
  · simp
  · exact mul_le_mul_of_nonneg_left (Real.log_le_log hbpos hbε) hbpos.le

/-- **Sharp One-Sided Entropy Continuity (Fannes–Audenaert / Zhang / Ho–Yeung Classical Form):**
For probability vectors `p, q` on a finite set `X` with `n = |X|`,
`H(p) - H(q) ≤ TV(p, q) log (n - 1) + h(TV(p, q)) = Real.qaryEntropy n (TV(p, q))`. -/
theorem shannonEnt_sub_le_qaryEntropy {X : Type*} [Fintype X] {p q : X → ℝ}
    (hp : IsProbDist p) (hq : IsProbDist q) :
    shannonEnt p - shannonEnt q ≤ Real.qaryEntropy (Fintype.card X) (tvDist p q) := by
  classical
  set ε := tvDist p q with hε_def
  have hε0 : 0 ≤ ε := tvDist_nonneg p q
  have hε1 : ε ≤ 1 := tvDist_le_one hp hq
  obtain ⟨m, hm⟩ : ∃ m : X → ℝ, ∀ x, m x = min (p x) (q x) := ⟨_, fun _ => rfl⟩
  obtain ⟨a, ha⟩ : ∃ a : X → ℝ, ∀ x, a x = p x - m x := ⟨_, fun _ => rfl⟩
  obtain ⟨b, hb⟩ : ∃ b : X → ℝ, ∀ x, b x = q x - m x := ⟨_, fun _ => rfl⟩
  have hm0 : ∀ x, 0 ≤ m x := fun x => by rw [hm]; exact le_min (hp.1 x) (hq.1 x)
  have ha0 : ∀ x, 0 ≤ a x := fun x => by rw [ha, hm]; exact sub_nonneg.2 (min_le_left _ _)
  have hb0 : ∀ x, 0 ≤ b x := fun x => by rw [hb, hm]; exact sub_nonneg.2 (min_le_right _ _)
  have hab : ∀ x, a x = 0 ∨ b x = 0 := fun x => by
    rcases le_total (p x) (q x) with h | h
    · left; rw [ha, hm, min_eq_left h, sub_self]
    · right; rw [hb, hm, min_eq_right h, sub_self]
  have hapb : ∀ x, a x + b x = |p x - q x| := fun x => by
    rw [ha, hb, hm]
    rcases le_total (p x) (q x) with h | h
    · rw [min_eq_left h, abs_of_nonpos (by linarith)]; ring
    · rw [min_eq_right h, abs_of_nonneg (by linarith)]; ring
  have hpm : ∀ x, p x = m x + a x := fun x => by rw [ha]; ring
  have hqm : ∀ x, q x = m x + b x := fun x => by rw [hb]; ring
  have hsums : ∑ x, a x = ε ∧ ∑ x, b x = ε := by
    have h1 : ∑ x, (a x + b x) = 2 * ε := by
      rw [Finset.sum_congr rfl fun x _ => hapb x, hε_def]; unfold tvDist; ring
    have h2 : ∑ x, (a x - b x) = 0 := by
      rw [Finset.sum_congr rfl fun x _ => show a x - b x = p x - q x by
        rw [hpm x, hqm x]; ring, Finset.sum_sub_distrib, hp.2, hq.2, sub_self]
    rw [Finset.sum_add_distrib] at h1
    rw [Finset.sum_sub_distrib] at h2
    constructor <;> linarith
  obtain ⟨hsa, hsb⟩ := hsums
  have hsm : ∑ x, m x = 1 - ε := by
    have h := hp.2
    rw [Finset.sum_congr rfl fun x _ => hpm x, Finset.sum_add_distrib, hsa] at h
    linarith
  have hHp : shannonEnt p ≤ -(∑ x, m x * Real.log (m x)) - ∑ x, a x * Real.log (a x) := by
    have hsup := Finset.sum_le_sum fun x (_ : x ∈ (Finset.univ : Finset X)) =>
      mul_log_add_mul_log_le (hm0 x) (ha0 x)
    rw [Finset.sum_add_distrib] at hsup
    have hrw : ∑ x, p x * Real.log (p x) = ∑ x, (m x + a x) * Real.log (m x + a x) :=
      Finset.sum_congr rfl fun x _ => by rw [hpm x]
    unfold shannonEnt
    linarith
  have hHq : -(∑ x, m x * Real.log (m x)) - (∑ x, b x * Real.log (b x)) - Real.binEntropy ε ≤
      shannonEnt q := by
    have hrw : ∑ x, q x * Real.log (q x) = ∑ x, (m x + b x) * Real.log (m x + b x) :=
      Finset.sum_congr rfl fun x _ => by rw [hqm x]
    rcases hε0.eq_or_lt with hε0' | hεpos
    · have hbz : ∀ x, b x = 0 := fun x =>
        (Finset.sum_eq_zero_iff_of_nonneg fun y _ => hb0 y).mp (hsb.trans hε0'.symm) x
          (Finset.mem_univ x)
      have hrw' : ∑ x, q x * Real.log (q x) = ∑ x, m x * Real.log (m x) :=
        Finset.sum_congr rfl fun x _ => by rw [hqm x, hbz x, add_zero]
      have hb' : ∑ x, b x * Real.log (b x) = 0 :=
        Finset.sum_eq_zero fun x _ => by rw [hbz x, zero_mul]
      unfold shannonEnt
      rw [hrw', hb', ← hε0', Real.binEntropy_zero]
      linarith
    · rcases hε1.eq_or_lt with hε1' | hεlt1
      · have hmz : ∀ x, m x = 0 := fun x =>
          (Finset.sum_eq_zero_iff_of_nonneg fun y _ => hm0 y).mp (by rw [hsm, hε1', sub_self]) x
            (Finset.mem_univ x)
        have hrw' : ∑ x, q x * Real.log (q x) = ∑ x, b x * Real.log (b x) :=
          Finset.sum_congr rfl fun x _ => by rw [hqm x, hmz x, zero_add]
        have hm' : ∑ x, m x * Real.log (m x) = 0 :=
          Finset.sum_eq_zero fun x _ => by rw [hmz x, zero_mul]
        unfold shannonEnt
        rw [hrw', hm', hε1', Real.binEntropy_one]
        linarith
      · have hcav := Finset.sum_le_sum fun x (_ : x ∈ (Finset.univ : Finset X)) =>
          mul_log_add_le_of_weights (hm0 x) (hb0 x) hεpos hεlt1
        rw [Finset.sum_add_distrib, Finset.sum_add_distrib, Finset.sum_add_distrib] at hcav
        have e1 : ∑ x, m x * Real.log (1 - ε) = (1 - ε) * Real.log (1 - ε) := by
          rw [← Finset.sum_mul, hsm]
        have e2 : ∑ x, b x * Real.log ε = ε * Real.log ε := by
          rw [← Finset.sum_mul, hsb]
        rw [e1, e2] at hcav
        unfold shannonEnt
        rw [binEntropy_eq_neg_mul_log]
        linarith
  have hA : -(∑ x, a x * Real.log (a x)) ≤
      -(ε * Real.log ε) + ε * Real.log ((Fintype.card X : ℝ) - 1) := by
    rcases hε0.eq_or_lt with hε0' | hεpos
    · have haz : ∀ x, a x = 0 := fun x =>
        (Finset.sum_eq_zero_iff_of_nonneg fun y _ => ha0 y).mp (hsa.trans hε0'.symm) x
          (Finset.mem_univ x)
      have ha' : ∑ x, a x * Real.log (a x) = 0 :=
        Finset.sum_eq_zero fun x _ => by rw [haz x, zero_mul]
      rw [ha', ← hε0']; simp
    · obtain ⟨x₀, hx₀⟩ : ∃ x₀, 0 < b x₀ := by
        by_contra hcon
        have : ∑ x, b x ≤ 0 := Finset.sum_nonpos fun x _ => not_lt.mp fun h => hcon ⟨x, h⟩
        linarith
      obtain ⟨x₁, hx₁⟩ : ∃ x₁, 0 < a x₁ := by
        by_contra hcon
        have : ∑ x, a x ≤ 0 := Finset.sum_nonpos fun x _ => not_lt.mp fun h => hcon ⟨x, h⟩
        linarith
      have ha_x₀ : a x₀ = 0 := (hab x₀).resolve_right hx₀.ne'
      have hne : x₁ ≠ x₀ := fun h => by rw [h, ha_x₀] at hx₁; exact lt_irrefl 0 hx₁
      have hcard : 1 < Fintype.card X := Fintype.one_lt_card_iff.mpr ⟨x₁, x₀, hne⟩
      have hN1_pos : (0 : ℝ) < (Fintype.card X : ℝ) - 1 := by
        have : (2 : ℝ) ≤ (Fintype.card X : ℝ) := by exact_mod_cast hcard
        linarith
      have hcard_erase : ((Finset.univ.erase x₀).card : ℝ) = (Fintype.card X : ℝ) - 1 := by
        rw [Finset.card_erase_of_mem (Finset.mem_univ x₀), Finset.card_univ,
          Nat.cast_sub (by omega : 1 ≤ Fintype.card X), Nat.cast_one]
      set r : ℝ := ε / ((Fintype.card X : ℝ) - 1) with hr_def
      have hr_pos : 0 < r := div_pos hεpos hN1_pos
      have hg := gibbs_sum_le
        (Finset.univ.erase x₀) a (fun _ => r) (fun x _ => ha0 x) (fun _ _ => hr_pos)
      have hsa' : ∑ x ∈ Finset.univ.erase x₀, a x = ε := by
        rw [← hsa, ← Finset.add_sum_erase _ _ (Finset.mem_univ x₀), ha_x₀, zero_add]
      have hsal : ∑ x ∈ Finset.univ.erase x₀, a x * Real.log (a x) =
          ∑ x, a x * Real.log (a x) := by
        rw [← Finset.add_sum_erase _ _ (Finset.mem_univ x₀), ha_x₀, zero_mul, zero_add]
      have hsr : ∑ _x ∈ Finset.univ.erase x₀, r = ε := by
        rw [Finset.sum_const, nsmul_eq_mul, hcard_erase, hr_def]
        field_simp
      have hsrl : ∑ x ∈ Finset.univ.erase x₀, a x * Real.log r =
          ε * (Real.log ε - Real.log ((Fintype.card X : ℝ) - 1)) := by
        rw [← Finset.sum_mul, hsa', hr_def, Real.log_div hεpos.ne' hN1_pos.ne']
      rw [hsrl, hsal, hsr, hsa', sub_self] at hg
      linarith
  have hB : ∑ x, b x * Real.log (b x) ≤ ε * Real.log ε := by
    have hble : ∀ x, b x ≤ ε := fun x =>
      hsb ▸ Finset.single_le_sum (fun y _ => hb0 y) (Finset.mem_univ x)
    have h := Finset.sum_le_sum fun x (_ : x ∈ (Finset.univ : Finset X)) =>
      mul_log_le_mul_log_of_le (hb0 x) (hble x)
    rwa [← Finset.sum_mul, hsb] at h
  rw [qaryEntropy_eq_mul_log_add_binEntropy]
  linarith

/-- **Sharp Two-Sided Entropy Continuity (Fannes–Audenaert / Zhang / Ho–Yeung):**
`|H(p) - H(q)| ≤ Real.qaryEntropy n (tvDist p q)`. -/
theorem abs_shannonEnt_sub_le_qaryEntropy {X : Type*} [Fintype X] {p q : X → ℝ}
    (hp : IsProbDist p) (hq : IsProbDist q) :
    |shannonEnt p - shannonEnt q| ≤ Real.qaryEntropy (Fintype.card X) (tvDist p q) := by
  rw [abs_le]
  constructor
  · have h := shannonEnt_sub_le_qaryEntropy hq hp
    rw [tvDist_symm] at h
    linarith
  · exact shannonEnt_sub_le_qaryEntropy hp hq

theorem qaryWitness_tvDist_eq {X : Type*} [Fintype X] [DecidableEq X]
    (hn : 2 ≤ Fintype.card X) (x₀ : X) {ε : ℝ} (h0 : 0 ≤ ε) :
    tvDist (fun x => if x = x₀ then 1 - ε else ε / ((Fintype.card X : ℝ) - 1))
      (fun x => if x = x₀ then (1 : ℝ) else 0) = ε := by
  have hN1_pos : (0 : ℝ) < (Fintype.card X : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (Fintype.card X : ℝ) := by exact_mod_cast hn
    linarith
  have hcard_erase : ((Finset.univ.erase x₀).card : ℝ) = (Fintype.card X : ℝ) - 1 := by
    rw [Finset.card_erase_of_mem (Finset.mem_univ x₀), Finset.card_univ,
      Nat.cast_sub (by omega : 1 ≤ Fintype.card X), Nat.cast_one]
  have hrest : ∀ x ∈ Finset.univ.erase x₀,
      |(if x = x₀ then 1 - ε else ε / ((Fintype.card X : ℝ) - 1)) -
        (if x = x₀ then (1 : ℝ) else 0)| = ε / ((Fintype.card X : ℝ) - 1) := fun x hx => by
    rw [if_neg (Finset.ne_of_mem_erase hx), if_neg (Finset.ne_of_mem_erase hx), sub_zero,
      abs_of_nonneg (div_nonneg h0 hN1_pos.le)]
  unfold tvDist
  rw [← Finset.add_sum_erase _ _ (Finset.mem_univ x₀), Finset.sum_congr rfl hrest,
    Finset.sum_const, nsmul_eq_mul, hcard_erase]
  simp only [↓reduceIte]
  rw [show (1 - ε - 1 : ℝ) = -ε by ring, abs_neg, abs_of_nonneg h0]
  field_simp
  ring

theorem qaryWitness_entropy_gap_eq {X : Type*} [Fintype X] [DecidableEq X]
    (hn : 2 ≤ Fintype.card X) (x₀ : X) {ε : ℝ} (h0 : 0 ≤ ε) :
    shannonEnt (fun x => if x = x₀ then 1 - ε else ε / ((Fintype.card X : ℝ) - 1)) -
      shannonEnt (fun x => if x = x₀ then (1 : ℝ) else 0) = Real.qaryEntropy (Fintype.card X) ε := by
  rw [shannonEnt_dirac x₀, sub_zero]
  rcases h0.eq_or_lt with rfl | hpos
  · have hfun : (fun x => if x = x₀ then (1 : ℝ) - 0 else 0 / ((Fintype.card X : ℝ) - 1)) =
        fun x => if x = x₀ then (1 : ℝ) else 0 := funext fun x => by split_ifs <;> simp
    rw [hfun, shannonEnt_dirac, Real.qaryEntropy_zero]
  · have hfun : (fun x => if x = x₀ then 1 - ε else ε / ((Fintype.card X : ℝ) - 1)) =
        fun x => if x = x₀ then 1 - ε else (1 - (1 - ε)) / ((Fintype.card X : ℝ) - 1) :=
      funext fun x => by rw [sub_sub_cancel]
    rw [hfun, fano_entropy_attained hn x₀ (by linarith : 1 - ε < 1),
      binaryEntropy_eq_binEntropy, Real.binEntropy_one_sub, sub_sub_cancel,
      qaryEntropy_eq_mul_log_add_binEntropy]
    ring

theorem qaryWitness_isProbDist {X : Type*} [Fintype X] [DecidableEq X]
    (hn : 2 ≤ Fintype.card X) (x₀ : X) {ε : ℝ} (h0 : 0 ≤ ε) (h1 : ε ≤ 1) :
    IsProbDist (fun x => if x = x₀ then 1 - ε else ε / ((Fintype.card X : ℝ) - 1)) := by
  have hN1_pos : (0 : ℝ) < (Fintype.card X : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (Fintype.card X : ℝ) := by exact_mod_cast hn
    linarith
  have hcard_erase : ((Finset.univ.erase x₀).card : ℝ) = (Fintype.card X : ℝ) - 1 := by
    rw [Finset.card_erase_of_mem (Finset.mem_univ x₀), Finset.card_univ,
      Nat.cast_sub (by omega : 1 ≤ Fintype.card X), Nat.cast_one]
  refine ⟨fun x => ?_, ?_⟩
  · dsimp only
    split_ifs
    · linarith
    · exact div_nonneg h0 hN1_pos.le
  · have hrest : ∀ x ∈ Finset.univ.erase x₀,
        (if x = x₀ then 1 - ε else ε / ((Fintype.card X : ℝ) - 1)) =
          ε / ((Fintype.card X : ℝ) - 1) := fun x hx => if_neg (Finset.ne_of_mem_erase hx)
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ x₀), Finset.sum_congr rfl hrest,
      Finset.sum_const, nsmul_eq_mul, hcard_erase]
    simp only [↓reduceIte]
    field_simp
    ring

theorem dirac_isProbDist {X : Type*} [Fintype X] [DecidableEq X] (x₀ : X) :
    IsProbDist (fun x => if x = x₀ then (1 : ℝ) else 0) :=
  ⟨fun x => by dsimp only; split_ifs <;> norm_num, by simp⟩

/-- **Optimality of the Sharp Entropy Continuity Bound:**
For `n = |X| ≥ 2` and every `ε ∈ [0, 1]`, there exist distributions at TV distance `ε` whose
entropies differ by `qaryEntropy n ε`. -/
theorem qaryEntropy_bound_is_optimal {X : Type*} [Fintype X] (hn : 2 ≤ Fintype.card X)
    {ε : ℝ} (h0 : 0 ≤ ε) (h1 : ε ≤ 1) :
    ∃ p q : X → ℝ, IsProbDist p ∧ IsProbDist q ∧ tvDist p q = ε ∧
      |shannonEnt p - shannonEnt q| = Real.qaryEntropy (Fintype.card X) ε := by
  classical
  have : Nonempty X := Fintype.card_pos_iff.mp (by omega)
  obtain ⟨x₀⟩ := this
  refine ⟨_, _, qaryWitness_isProbDist hn x₀ h0 h1, dirac_isProbDist x₀,
    qaryWitness_tvDist_eq hn x₀ h0, ?_⟩
  rw [qaryWitness_entropy_gap_eq hn x₀ h0, abs_of_nonneg (Real.qaryEntropy_nonneg h0 h1)]

/-- **Exact Value of the Extremal Problem at Fixed TV:**
`qaryEntropy n ε` is the greatest entropy gap over pairs of distributions at TV distance `ε`. -/
theorem entropy_gap_at_tv_isGreatest {X : Type*} [Fintype X] (hn : 2 ≤ Fintype.card X)
    {ε : ℝ} (h0 : 0 ≤ ε) (h1 : ε ≤ 1) :
    IsGreatest {d : ℝ | ∃ p q : X → ℝ, IsProbDist p ∧ IsProbDist q ∧ tvDist p q = ε ∧
        d = |shannonEnt p - shannonEnt q|} (Real.qaryEntropy (Fintype.card X) ε) := by
  refine ⟨?_, ?_⟩
  · obtain ⟨p, q, hp, hq, htv, hgap⟩ := qaryEntropy_bound_is_optimal hn h0 h1
    exact ⟨p, q, hp, hq, htv, hgap.symm⟩
  · rintro d ⟨p, q, hp, hq, rfl, rfl⟩
    exact abs_shannonEnt_sub_le_qaryEntropy hp hq

/-- **Sharp Bound with Arbitrary TV Radius:**
If `TV(p, q) ≤ δ`, then `|H(p) - H(q)| ≤ qaryEntropy n (min δ (1 - 1/n))`. -/
theorem abs_shannonEnt_sub_le_qaryEntropy_min {X : Type*} [Fintype X] {p q : X → ℝ}
    (hp : IsProbDist p) (hq : IsProbDist q) (hn : 2 ≤ Fintype.card X) {δ : ℝ}
    (hδ : tvDist p q ≤ δ) :
    |shannonEnt p - shannonEnt q| ≤
      Real.qaryEntropy (Fintype.card X) (min δ (1 - 1 / (Fintype.card X : ℝ))) := by
  have hn' : (2 : ℝ) ≤ (Fintype.card X : ℝ) := by exact_mod_cast hn
  have hthr : 0 ≤ 1 - 1 / (Fintype.card X : ℝ) := by
    rw [sub_nonneg, div_le_one (by linarith)]; linarith
  have ht0 := tvDist_nonneg p q
  by_cases ht : tvDist p q ≤ 1 - 1 / (Fintype.card X : ℝ)
  · refine (abs_shannonEnt_sub_le_qaryEntropy hp hq).trans ?_
    exact (Real.qaryEntropy_strictMonoOn hn).monotoneOn ⟨ht0, ht⟩
      ⟨le_min (ht0.trans hδ) hthr, min_le_right _ _⟩ (le_min hδ ht)
  · push Not at ht
    rw [min_eq_right (by linarith), qaryEntropy_one_sub_inv_eq_log hn]
    have hn1 : 1 ≤ Fintype.card X := by omega
    rw [abs_le]
    constructor <;> linarith [shannonEnt_nonneg hp, shannonEnt_nonneg hq,
      shannonEnt_le_log_card hp hn1, shannonEnt_le_log_card hq hn1]

/-- **Exact Modulus of Continuity of Shannon Entropy in TV:**
For `n = |X| ≥ 2` and `δ ≥ 0`, the largest entropy gap over distributions with `TV ≤ δ` is
`qaryEntropy n (min δ (1 - 1/n))`. -/
theorem entropy_tv_modulus_isGreatest {X : Type*} [Fintype X] (hn : 2 ≤ Fintype.card X)
    {δ : ℝ} (hδ : 0 ≤ δ) :
    IsGreatest {d : ℝ | ∃ p q : X → ℝ, IsProbDist p ∧ IsProbDist q ∧ tvDist p q ≤ δ ∧
        d = |shannonEnt p - shannonEnt q|}
      (Real.qaryEntropy (Fintype.card X) (min δ (1 - 1 / (Fintype.card X : ℝ)))) := by
  have hn' : (2 : ℝ) ≤ (Fintype.card X : ℝ) := by exact_mod_cast hn
  have hthr0 : 0 ≤ 1 - 1 / (Fintype.card X : ℝ) := by
    rw [sub_nonneg, div_le_one (by linarith)]; linarith
  have hthr1 : 1 - 1 / (Fintype.card X : ℝ) ≤ 1 := by
    have : 0 ≤ 1 / (Fintype.card X : ℝ) := by positivity
    linarith
  refine ⟨?_, ?_⟩
  · obtain ⟨p, q, hp, hq, htv, hgap⟩ := qaryEntropy_bound_is_optimal hn
      (le_min hδ hthr0) ((min_le_right _ _).trans hthr1)
    exact ⟨p, q, hp, hq, htv.le.trans (min_le_left _ _), hgap.symm⟩
  · rintro d ⟨p, q, hp, hq, htv, rfl⟩
    exact abs_shannonEnt_sub_le_qaryEntropy_min hp hq hn htv

theorem qaryEntropy_continuity_attained {X : Type*} [Fintype X] [DecidableEq X]
    (hn : 2 ≤ Fintype.card X) (x₀ : X) {ε : ℝ} (h0 : 0 ≤ ε) :
    tvDist (fun x => if x = x₀ then 1 - ε else ε / ((Fintype.card X : ℝ) - 1))
        (fun x => if x = x₀ then (1 : ℝ) else 0) = ε ∧
      shannonEnt (fun x => if x = x₀ then 1 - ε else ε / ((Fintype.card X : ℝ) - 1)) -
        shannonEnt (fun x => if x = x₀ then (1 : ℝ) else 0) = Real.qaryEntropy (Fintype.card X) ε :=
  ⟨qaryWitness_tvDist_eq hn x₀ h0, qaryWitness_entropy_gap_eq hn x₀ h0⟩

theorem tvDist_dirac_eq {X : Type*} [Fintype X] [DecidableEq X] {p : X → ℝ}
    (hp : IsProbDist p) (x₀ : X) :
    tvDist p (fun x => if x = x₀ then (1 : ℝ) else 0) = 1 - p x₀ := by
  have hrest : ∀ x ∈ Finset.univ.erase x₀,
      |p x - (if x = x₀ then (1 : ℝ) else 0)| = p x := fun x hx => by
    rw [if_neg (Finset.ne_of_mem_erase hx), sub_zero, abs_of_nonneg (hp.1 x)]
  have hsum := hp.2
  rw [← Finset.add_sum_erase _ _ (Finset.mem_univ x₀)] at hsum
  have hrest_nn : 0 ≤ ∑ x ∈ Finset.univ.erase x₀, p x := Finset.sum_nonneg fun x _ => hp.1 x
  unfold tvDist
  rw [← Finset.add_sum_erase _ _ (Finset.mem_univ x₀), Finset.sum_congr rfl hrest]
  simp only [↓reduceIte]
  rw [abs_of_nonpos (by linarith : p x₀ - 1 ≤ 0)]
  linarith

/-- Fano's ceiling is the Dirac specialization of the sharp continuity bound. -/
theorem qaryEntropy_tvDist_dirac_eq_fano_bound {X : Type*} [Fintype X] [DecidableEq X]
    {p : X → ℝ} (hp : IsProbDist p) (x₀ : X) :
    Real.qaryEntropy (Fintype.card X) (tvDist p (fun x => if x = x₀ then (1 : ℝ) else 0)) =
      binaryEntropy (p x₀) + (1 - p x₀) * Real.log ((Fintype.card X : ℝ) - 1) := by
  rw [tvDist_dirac_eq hp x₀, qaryEntropy_eq_mul_log_add_binEntropy, Real.binEntropy_one_sub,
    binaryEntropy_eq_binEntropy]
  ring

/-- Sharp TV continuity of Causal Emergence 2.0 determinism, any radius. -/
theorem determinism_tv_continuity_qary_min {Q : Type*} [Fintype Q]
    {T₁ T₂ : Q → Q → ℝ} (hT₁ : IsStochasticChannel T₁) (hT₂ : IsStochasticChannel T₂)
    (hn : 2 ≤ Fintype.card Q) {δ : ℝ} (hδ : ∀ q : Q, tvDist (T₁ q) (T₂ q) ≤ δ) :
    |determinism T₁ - determinism T₂| ≤
      Real.qaryEntropy (Fintype.card Q) (min δ (1 - 1 / (Fintype.card Q : ℝ))) /
        Real.log (Fintype.card Q : ℝ) := by
  have hn1 : 1 ≤ Fintype.card Q := by omega
  have hn_pos : (0 : ℝ) < (Fintype.card Q : ℝ) := by exact_mod_cast hn1
  have hlog_pos : 0 < Real.log (Fintype.card Q : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card Q by omega))
  set B := Real.qaryEntropy (Fintype.card Q) (min δ (1 - 1 / (Fintype.card Q : ℝ)))
  have hmre : |meanRowEnt T₁ - meanRowEnt T₂| ≤ B := by
    have hdiff : meanRowEnt T₁ - meanRowEnt T₂ =
        (1 / (Fintype.card Q : ℝ)) * ∑ q : Q, (shannonEnt (T₁ q) - shannonEnt (T₂ q)) := by
      unfold meanRowEnt; rw [← mul_sub, ← Finset.sum_sub_distrib]
    rw [hdiff, abs_mul, abs_of_pos (one_div_pos.mpr hn_pos)]
    calc (1 / (Fintype.card Q : ℝ)) * |∑ q : Q, (shannonEnt (T₁ q) - shannonEnt (T₂ q))|
        ≤ (1 / (Fintype.card Q : ℝ)) * ∑ q : Q, |shannonEnt (T₁ q) - shannonEnt (T₂ q)| :=
          mul_le_mul_of_nonneg_left (Finset.abs_sum_le_sum_abs _ _) (by positivity)
      _ ≤ (1 / (Fintype.card Q : ℝ)) * ∑ _q : Q, B :=
          mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun q _ =>
            abs_shannonEnt_sub_le_qaryEntropy_min (hT₁ q) (hT₂ q) hn (hδ q)) (by positivity)
      _ = B := by rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]; field_simp
  unfold determinism
  rw [show (1 - meanRowEnt T₁ / Real.log (Fintype.card Q : ℝ)) -
        (1 - meanRowEnt T₂ / Real.log (Fintype.card Q : ℝ)) =
      -(meanRowEnt T₁ - meanRowEnt T₂) / Real.log (Fintype.card Q : ℝ) by ring,
    abs_div, abs_neg, abs_of_pos hlog_pos]
  exact div_le_div_of_nonneg_right hmre hlog_pos.le

theorem determinism_tv_continuity_qary {Q : Type*} [Fintype Q]
    {T₁ T₂ : Q → Q → ℝ} (hT₁ : IsStochasticChannel T₁) (hT₂ : IsStochasticChannel T₂)
    (hn : 2 ≤ Fintype.card Q) {δ : ℝ} (hδ1 : δ ≤ 1 - 1 / (Fintype.card Q : ℝ))
    (hδ : ∀ q : Q, tvDist (T₁ q) (T₂ q) ≤ δ) :
    |determinism T₁ - determinism T₂| ≤
      Real.qaryEntropy (Fintype.card Q) δ / Real.log (Fintype.card Q : ℝ) := by
  have h := determinism_tv_continuity_qary_min hT₁ hT₂ hn hδ
  rwa [min_eq_left hδ1] at h

/-- Sharp TV continuity of Causal Emergence 2.0 degeneracy, any radius. -/
theorem degeneracy_tv_continuity_qary_min {Q : Type*} [Fintype Q]
    {T₁ T₂ : Q → Q → ℝ} (hT₁ : IsStochasticChannel T₁) (hT₂ : IsStochasticChannel T₂)
    (hn : 2 ≤ Fintype.card Q) {δ : ℝ} (hδ : ∀ q : Q, tvDist (T₁ q) (T₂ q) ≤ δ) :
    |degeneracy T₁ - degeneracy T₂| ≤
      Real.qaryEntropy (Fintype.card Q) (min δ (1 - 1 / (Fintype.card Q : ℝ))) /
        Real.log (Fintype.card Q : ℝ) := by
  have hn1 : 1 ≤ Fintype.card Q := by omega
  have hlog_pos : 0 < Real.log (Fintype.card Q : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card Q by omega))
  have hme := abs_shannonEnt_sub_le_qaryEntropy_min (meanEffect_isProbDist hT₁ hn1)
    (meanEffect_isProbDist hT₂ hn1) hn (tvDist_meanEffect_le hn1 T₁ T₂ hδ)
  unfold degeneracy
  rw [show (1 - shannonEnt (meanEffect T₁) / Real.log (Fintype.card Q : ℝ)) -
        (1 - shannonEnt (meanEffect T₂) / Real.log (Fintype.card Q : ℝ)) =
      -(shannonEnt (meanEffect T₁) - shannonEnt (meanEffect T₂)) / Real.log (Fintype.card Q : ℝ)
        by ring,
    abs_div, abs_neg, abs_of_pos hlog_pos]
  exact div_le_div_of_nonneg_right hme hlog_pos.le

/-- Triangle-inequality sharp-rate TV continuity of Causal Emergence 2.0 causal primitives (factor 2;
sharpened to factor 1 in `causalPrimitives_tv_continuity_sharp` below). -/
theorem causalPrimitives_tv_continuity_qary_min {Q : Type*} [Fintype Q]
    {T₁ T₂ : Q → Q → ℝ} (hT₁ : IsStochasticChannel T₁) (hT₂ : IsStochasticChannel T₂)
    (hn : 2 ≤ Fintype.card Q) {δ : ℝ} (hδ : ∀ q : Q, tvDist (T₁ q) (T₂ q) ≤ δ) :
    |causalPrimitives T₁ - causalPrimitives T₂| ≤
      2 * Real.qaryEntropy (Fintype.card Q) (min δ (1 - 1 / (Fintype.card Q : ℝ))) /
        Real.log (Fintype.card Q : ℝ) := by
  have hdet := determinism_tv_continuity_qary_min hT₁ hT₂ hn hδ
  have hdeg := degeneracy_tv_continuity_qary_min hT₁ hT₂ hn hδ
  unfold causalPrimitives
  have htri : |(determinism T₁ - degeneracy T₁) - (determinism T₂ - degeneracy T₂)| ≤
      |determinism T₁ - determinism T₂| + |degeneracy T₁ - degeneracy T₂| := by
    rw [show (determinism T₁ - degeneracy T₁) - (determinism T₂ - degeneracy T₂) =
        (determinism T₁ - determinism T₂) + (-(degeneracy T₁ - degeneracy T₂)) by ring]
    exact (abs_add_le _ _).trans_eq (by rw [abs_neg])
  have hsum : ∀ B L : ℝ, B / L + B / L = 2 * B / L := fun B L => by ring
  linarith [hsum (Real.qaryEntropy (Fintype.card Q) (min δ (1 - 1 / (Fintype.card Q : ℝ))))
    (Real.log (Fintype.card Q : ℝ))]

theorem causalPrimitives_tv_continuity_qary {Q : Type*} [Fintype Q]
    {T₁ T₂ : Q → Q → ℝ} (hT₁ : IsStochasticChannel T₁) (hT₂ : IsStochasticChannel T₂)
    (hn : 2 ≤ Fintype.card Q) {δ : ℝ} (hδ1 : δ ≤ 1 - 1 / (Fintype.card Q : ℝ))
    (hδ : ∀ q : Q, tvDist (T₁ q) (T₂ q) ≤ δ) :
    |causalPrimitives T₁ - causalPrimitives T₂| ≤
      2 * Real.qaryEntropy (Fintype.card Q) δ / Real.log (Fintype.card Q : ℝ) := by
  have h := causalPrimitives_tv_continuity_qary_min hT₁ hT₂ hn hδ
  rwa [min_eq_left hδ1] at h

theorem ce2_section_mirage_hoel_bound_qary_min {S Q : Type*} [Fintype S] [Nonempty S]
    [Fintype Q] [DecidableEq Q] (π : S → Q) {T_micro : S → S → ℝ}
    (hTm : IsStochasticChannel T_micro) (σ : Q → S) (hσ : ∀ q : Q, π (σ q) = q)
    (hn : 2 ≤ Fintype.card Q) :
    |causalPrimitives (sectionKernel π T_micro σ) -
      causalPrimitives (hoelMacroKernel π T_micro)| ≤
      2 * Real.qaryEntropy (Fintype.card Q)
          (min (lumpabilityDefect π (channelComp T_micro (detGarbling π)))
            (1 - 1 / (Fintype.card Q : ℝ))) / Real.log (Fintype.card Q : ℝ) := by
  have hsurj : Function.Surjective π := fun q => ⟨σ q, hσ q⟩
  refine causalPrimitives_tv_continuity_qary_min (sectionKernel_isStochasticChannel π hTm σ)
    (hoelMacroKernel_isStochasticChannel hsurj hTm) hn fun q => ?_
  have hle := hoelFiberAvg_tvDist_le_defect π (channelComp T_micro (detGarbling π)) (σ q)
  rw [hσ q] at hle
  exact hle

theorem ce2_section_mirage_hoel_bound_qary {S Q : Type*} [Fintype S] [Nonempty S]
    [Fintype Q] [DecidableEq Q] (π : S → Q) {T_micro : S → S → ℝ}
    (hTm : IsStochasticChannel T_micro) (σ : Q → S) (hσ : ∀ q : Q, π (σ q) = q)
    (hn : 2 ≤ Fintype.card Q)
    (hε : lumpabilityDefect π (channelComp T_micro (detGarbling π)) ≤
      1 - 1 / (Fintype.card Q : ℝ)) :
    |causalPrimitives (sectionKernel π T_micro σ) -
      causalPrimitives (hoelMacroKernel π T_micro)| ≤
      2 * Real.qaryEntropy (Fintype.card Q)
          (lumpabilityDefect π (channelComp T_micro (detGarbling π))) /
        Real.log (Fintype.card Q : ℝ) := by
  have h := ce2_section_mirage_hoel_bound_qary_min π hTm σ hσ hn
  rwa [min_eq_left hε] at h

theorem ce2_two_sections_mirage_bound_qary_min {S Q : Type*} [Fintype S] [Nonempty S]
    [Fintype Q] [DecidableEq Q] (π : S → Q) {T_micro : S → S → ℝ}
    (hTm : IsStochasticChannel T_micro) (σ₁ σ₂ : Q → S) (hσ₁ : ∀ q : Q, π (σ₁ q) = q)
    (hσ₂ : ∀ q : Q, π (σ₂ q) = q) (hn : 2 ≤ Fintype.card Q) :
    |causalPrimitives (sectionKernel π T_micro σ₁) -
      causalPrimitives (sectionKernel π T_micro σ₂)| ≤
      2 * Real.qaryEntropy (Fintype.card Q)
          (min (lumpabilityDefect π (channelComp T_micro (detGarbling π)))
            (1 - 1 / (Fintype.card Q : ℝ))) / Real.log (Fintype.card Q : ℝ) :=
  causalPrimitives_tv_continuity_qary_min (sectionKernel_isStochasticChannel π hTm σ₁)
    (sectionKernel_isStochasticChannel π hTm σ₂) hn fun q =>
    tvDist_le_lumpabilityDefect π (channelComp T_micro (detGarbling π))
      ((hσ₁ q).trans (hσ₂ q).symm)

/-- The identity channel `x ↦ δ_x`. -/
def idChannel (X : Type*) [DecidableEq X] : X → X → ℝ := fun x y => if y = x then 1 else 0

/-- The `n`-ary symmetric channel on `X`: stay with probability `1 - ε`, move uniformly to the
remaining `n - 1` states with probability `ε / (n - 1)`. -/
def qarySymmetricChannel (X : Type*) [Fintype X] [DecidableEq X] (ε : ℝ) : X → X → ℝ :=
  fun x y => if y = x then 1 - ε else ε / ((Fintype.card X : ℝ) - 1)

theorem idChannel_isStochasticChannel {X : Type*} [Fintype X] [DecidableEq X] :
    IsStochasticChannel (idChannel X) := fun x => dirac_isProbDist x

theorem qarySymmetricChannel_isStochasticChannel {X : Type*} [Fintype X] [DecidableEq X]
    (hn : 2 ≤ Fintype.card X) {ε : ℝ} (h0 : 0 ≤ ε) (h1 : ε ≤ 1) :
    IsStochasticChannel (qarySymmetricChannel X ε) := fun x => qaryWitness_isProbDist hn x h0 h1

theorem tvDist_idChannel_qarySymmetricChannel {X : Type*} [Fintype X] [DecidableEq X]
    (hn : 2 ≤ Fintype.card X) {ε : ℝ} (h0 : 0 ≤ ε) (x : X) :
    tvDist (idChannel X x) (qarySymmetricChannel X ε x) = ε := by
  rw [tvDist_symm]; exact qaryWitness_tvDist_eq hn x h0

theorem determinism_qarySymmetricChannel {X : Type*} [Fintype X] [DecidableEq X]
    (hn : 2 ≤ Fintype.card X) {ε : ℝ} (h0 : 0 ≤ ε) :
    determinism (qarySymmetricChannel X ε) =
      1 - Real.qaryEntropy (Fintype.card X) ε / Real.log (Fintype.card X : ℝ) := by
  have hrow : ∀ x : X, shannonEnt (qarySymmetricChannel X ε x) =
      Real.qaryEntropy (Fintype.card X) ε := fun x => by
    have h := qaryWitness_entropy_gap_eq hn x h0
    rw [shannonEnt_dirac, sub_zero] at h
    exact h
  have hn_pos : (0 : ℝ) < Fintype.card X := by exact_mod_cast (show 0 < Fintype.card X by omega)
  unfold determinism meanRowEnt
  rw [Finset.sum_congr rfl fun x _ => hrow x, Finset.sum_const, Finset.card_univ, nsmul_eq_mul,
    one_div, inv_mul_cancel_left₀ hn_pos.ne']

theorem determinism_idChannel {X : Type*} [Fintype X] [DecidableEq X] :
    determinism (idChannel X) = 1 := by
  have h : ∀ x : X, shannonEnt (idChannel X x) = 0 := fun x => shannonEnt_dirac x
  unfold determinism meanRowEnt
  rw [Finset.sum_eq_zero fun x _ => h x, mul_zero, zero_div, sub_zero]

theorem determinism_idChannel_sub_qarySymmetricChannel {X : Type*} [Fintype X] [DecidableEq X]
    (hn : 2 ≤ Fintype.card X) {ε : ℝ} (h0 : 0 ≤ ε) :
    determinism (idChannel X) - determinism (qarySymmetricChannel X ε) =
      Real.qaryEntropy (Fintype.card X) ε / Real.log (Fintype.card X : ℝ) := by
  rw [determinism_idChannel, determinism_qarySymmetricChannel hn h0]; ring

/-- **Exact Modulus of Continuity of Causal Emergence 2.0 Determinism in Row TV:**
For `n = |X| ≥ 2` and `δ ≥ 0`, the largest `|Det T₁ - Det T₂|` over stochastic channels with
all row TVs `≤ δ` is `qaryEntropy n (min δ (1 - 1/n)) / log n`. -/
theorem determinism_tv_modulus_isGreatest {X : Type*} [Fintype X] (hn : 2 ≤ Fintype.card X)
    {δ : ℝ} (hδ : 0 ≤ δ) :
    IsGreatest {d : ℝ | ∃ T₁ T₂ : X → X → ℝ, IsStochasticChannel T₁ ∧ IsStochasticChannel T₂ ∧
        (∀ x, tvDist (T₁ x) (T₂ x) ≤ δ) ∧ d = |determinism T₁ - determinism T₂|}
      (Real.qaryEntropy (Fintype.card X) (min δ (1 - 1 / (Fintype.card X : ℝ))) /
        Real.log (Fintype.card X : ℝ)) := by
  classical
  have hn' : (2 : ℝ) ≤ (Fintype.card X : ℝ) := by exact_mod_cast hn
  have hthr0 : 0 ≤ 1 - 1 / (Fintype.card X : ℝ) := by
    rw [sub_nonneg, div_le_one (by linarith)]; linarith
  have hthr1 : 1 - 1 / (Fintype.card X : ℝ) ≤ 1 := by
    have : 0 ≤ 1 / (Fintype.card X : ℝ) := by positivity
    linarith
  have h0 : 0 ≤ min δ (1 - 1 / (Fintype.card X : ℝ)) := le_min hδ hthr0
  have h1 : min δ (1 - 1 / (Fintype.card X : ℝ)) ≤ 1 := (min_le_right _ _).trans hthr1
  have hlog_pos : 0 < Real.log (Fintype.card X : ℝ) := Real.log_pos (by linarith)
  refine ⟨⟨idChannel X, qarySymmetricChannel X (min δ (1 - 1 / (Fintype.card X : ℝ))),
    idChannel_isStochasticChannel, qarySymmetricChannel_isStochasticChannel hn h0 h1,
    fun x => ?_, ?_⟩, ?_⟩
  · rw [tvDist_idChannel_qarySymmetricChannel hn h0 x]; exact min_le_left _ _
  · rw [determinism_idChannel_sub_qarySymmetricChannel hn h0,
      abs_of_nonneg (div_nonneg (Real.qaryEntropy_nonneg h0 h1) hlog_pos.le)]
  · rintro d ⟨T₁, T₂, hT₁, hT₂, hδ', rfl⟩
    exact determinism_tv_continuity_qary_min hT₁ hT₂ hn hδ'

/-- **Exact Breakdown Past Threshold `1 - 1/n` (`determinism_qary_bound_fails_past_threshold`):**
For every `n ≥ 2` and every `δ ∈ (1 - 1/n, 1]`, the uncapped bound `qaryEntropy n δ / log n` fails. -/
theorem determinism_qary_bound_fails_past_threshold {X : Type*} [Fintype X]
    (hn : 2 ≤ Fintype.card X) {δ : ℝ} (hδ : 1 - 1 / (Fintype.card X : ℝ) < δ) (hδ1 : δ ≤ 1) :
    ∃ T₁ T₂ : X → X → ℝ, IsStochasticChannel T₁ ∧ IsStochasticChannel T₂ ∧
      (∀ x, tvDist (T₁ x) (T₂ x) ≤ δ) ∧
      Real.qaryEntropy (Fintype.card X) δ / Real.log (Fintype.card X : ℝ) <
        |determinism T₁ - determinism T₂| := by
  classical
  have hn' : (2 : ℝ) ≤ (Fintype.card X : ℝ) := by exact_mod_cast hn
  have hthr0 : 0 ≤ 1 - 1 / (Fintype.card X : ℝ) := by
    rw [sub_nonneg, div_le_one (by linarith)]; linarith
  have hthr1 : 1 - 1 / (Fintype.card X : ℝ) ≤ 1 := by
    have : 0 ≤ 1 / (Fintype.card X : ℝ) := by positivity
    linarith
  have hlog_pos : 0 < Real.log (Fintype.card X : ℝ) := Real.log_pos (by linarith)
  refine ⟨idChannel X, qarySymmetricChannel X (1 - 1 / (Fintype.card X : ℝ)),
    idChannel_isStochasticChannel, qarySymmetricChannel_isStochasticChannel hn hthr0 hthr1,
    fun x => ?_, ?_⟩
  · rw [tvDist_idChannel_qarySymmetricChannel hn hthr0 x]; exact hδ.le
  · rw [determinism_idChannel_sub_qarySymmetricChannel hn hthr0, qaryEntropy_one_sub_inv_eq_log hn,
      div_self hlog_pos.ne', abs_one, div_lt_one hlog_pos]
    have hlt := Real.qaryEntropy_strictAntiOn hn ⟨le_refl _, hthr1⟩ ⟨hδ.le, hδ1⟩ hδ
    rwa [qaryEntropy_one_sub_inv_eq_log hn] at hlt

/-- One-leak micro chain on `Fin 3`: states `0` and `2` are absorbing, state `1` stays with
probability `1 - ε` and leaks to `2` with probability `ε`. -/
def leakChain (ε : ℝ) : Fin 3 → Fin 3 → ℝ := fun x y =>
  if x = 1 then (if y = 1 then 1 - ε else if y = 2 then ε else 0) else (if y = x then 1 else 0)

/-- The coarse-graining `{0, 1} ↦ false`, `2 ↦ true`. -/
def leakFiber : Fin 3 → Bool := fun x => decide (x = 2)

/-- The section `false ↦ 0, true ↦ 2` of `leakFiber`. -/
def leakSection : Bool → Fin 3 := fun b => if b then 2 else 0

/-- **Non-Vacuity of the Sharp Section-Mirage Law at Every Defect Level `ε ∈ [0, 1/2]`:** -/
theorem ce2_section_mirage_qary_hypotheses_attainable {ε : ℝ} (h0 : 0 ≤ ε) (h1 : ε ≤ 1 / 2) :
    IsStochasticChannel (leakChain ε) ∧ (∀ q : Bool, leakFiber (leakSection q) = q) ∧
      2 ≤ Fintype.card Bool ∧
      lumpabilityDefect leakFiber (channelComp (leakChain ε) (detGarbling leakFiber)) = ε ∧
      lumpabilityDefect leakFiber (channelComp (leakChain ε) (detGarbling leakFiber)) ≤
        1 - 1 / (Fintype.card Bool : ℝ) := by
  have hcases : ∀ s : Fin 3, s = 0 ∨ s = 1 ∨ s = 2 := by decide
  have hT : IsStochasticChannel (leakChain ε) := fun x => by
    refine ⟨fun y => ?_, ?_⟩
    · unfold leakChain; split_ifs <;> linarith
    · rcases hcases x with rfl | rfl | rfl <;> simp [leakChain, Fin.sum_univ_three]
  set K := channelComp (leakChain ε) (detGarbling leakFiber) with hK
  have hK0 : K 0 = fun b => if b = false then 1 else 0 := funext fun b => by
    cases b <;> simp [hK, channelComp, detGarbling, leakChain, leakFiber, Fin.sum_univ_three]
  have hK1 : K 1 = fun b => if b = false then 1 - ε else ε := funext fun b => by
    cases b <;> simp [hK, channelComp, detGarbling, leakChain, leakFiber, Fin.sum_univ_three]
  have htv01 : tvDist (K 0) (K 1) = ε := by
    rw [hK0, hK1]; unfold tvDist
    simp only [Fintype.sum_bool, Bool.true_eq_false, ↓reduceIte]
    rw [show (1 : ℝ) - (1 - ε) = ε by ring, show (0 : ℝ) - ε = -ε by ring, abs_neg,
      abs_of_nonneg h0]
    ring
  have hdef : lumpabilityDefect leakFiber K = ε := by
    refine le_antisymm ((lumpabilityDefect_le_iff leakFiber K h0).mpr fun s₁ s₂ hfib => ?_) ?_
    · rcases hcases s₁ with rfl | rfl | rfl <;> rcases hcases s₂ with rfl | rfl | rfl
      · rw [tvDist_self]; exact h0
      · exact htv01.le
      · exact absurd hfib (by decide)
      · rw [tvDist_symm]; exact htv01.le
      · rw [tvDist_self]; exact h0
      · exact absurd hfib (by decide)
      · exact absurd hfib (by decide)
      · exact absurd hfib (by decide)
      · rw [tvDist_self]; exact h0
    · have h := tvDist_le_lumpabilityDefect leakFiber K (show leakFiber 0 = leakFiber 1 by decide)
      rwa [htv01] at h
  refine ⟨hT, by decide, by simp, hdef, ?_⟩
  rw [hdef, Fintype.card_bool]
  norm_num
  linarith

end SharpEntropyContinuity

/-! ## Section 4: Exact Continuity Moduli, Maximal Coupling Fano Proof, Converses & CoT Dobrushin Ceiling -/

section SharpEntropyModuli

/-- Explicit 4-state non-lumpable emergence mirage witness: representative-section `T_fake` inflates
`CP` from `1/2` to `1` while the true macro continuation kernel fails lumpability with defect `1`
and forces irreducible `≥ 1/2` worst-case TV error for every macro kernel. -/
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
    have hme_ent : shannonEnt (meanEffect T_micro) = Real.log 2 := by
      have h0 : meanEffect T_micro 0 = (1 : ℝ) / 2 := by
        unfold meanEffect; rw [Fin.sum_univ_four]; simp [T_micro]; norm_num
      have h1 : meanEffect T_micro 1 = 0 := by
        unfold meanEffect; rw [Fin.sum_univ_four]; simp [T_micro]
      have h2 : meanEffect T_micro 2 = (1 : ℝ) / 2 := by
        unfold meanEffect; rw [Fin.sum_univ_four]; simp [T_micro]; norm_num
      have h3 : meanEffect T_micro 3 = 0 := by
        unfold meanEffect; rw [Fin.sum_univ_four]; simp [T_micro]
      unfold shannonEnt
      rw [Fin.sum_univ_four, h0, h1, h2, h3]
      simp only [zero_mul, add_zero, one_div, Real.log_inv]; ring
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

theorem non_lumpable_mirage_hoel_cp_eq_zero :
    let T_micro : Fin 4 → Fin 4 → ℝ := fun x y =>
      if x = 0 ∨ x = 3 then (if y = 0 then 1 else 0) else (if y = 2 then 1 else 0)
    let π : Fin 4 → Bool := fun x => decide (2 ≤ x.val)
    causalPrimitives (hoelMacroKernel π T_micro) = 0 := by
  intro T_micro π
  have hconst : hoelMacroKernel π T_micro = fun _ _ : Bool => (1 : ℝ) / 2 := by
    funext q b
    unfold hoelMacroKernel hoelFiberAvg channelComp detGarbling
    cases q <;> cases b
    · have hcard : ((Finset.univ.filter (fun s : Fin 4 => π s = false)).card : ℝ) = 2 := by
        have : (Finset.univ.filter (fun s : Fin 4 => π s = false)).card = 2 := by decide
        exact_mod_cast this
      rw [hcard, Finset.sum_filter, Fin.sum_univ_four]
      simp [π, T_micro, Fin.sum_univ_four]
    · have hcard : ((Finset.univ.filter (fun s : Fin 4 => π s = false)).card : ℝ) = 2 := by
        have : (Finset.univ.filter (fun s : Fin 4 => π s = false)).card = 2 := by decide
        exact_mod_cast this
      rw [hcard, Finset.sum_filter, Fin.sum_univ_four]
      simp [π, T_micro, Fin.sum_univ_four]
    · have hcard : ((Finset.univ.filter (fun s : Fin 4 => π s = true)).card : ℝ) = 2 := by
        have : (Finset.univ.filter (fun s : Fin 4 => π s = true)).card = 2 := by decide
        exact_mod_cast this
      rw [hcard, Finset.sum_filter, Fin.sum_univ_four]
      simp [π, T_micro, Fin.sum_univ_four]
    · have hcard : ((Finset.univ.filter (fun s : Fin 4 => π s = true)).card : ℝ) = 2 := by
        have : (Finset.univ.filter (fun s : Fin 4 => π s = true)).card = 2 := by decide
        exact_mod_cast this
      rw [hcard, Finset.sum_filter, Fin.sum_univ_four]
      simp [π, T_micro, Fin.sum_univ_four]
  rw [hconst]
  exact causalPrimitives_eq_zero_of_const_rows (fun _ : Bool => (1 : ℝ) / 2) (by simp)

/-- **The Threshold Cannot Be Dropped from `causalPrimitives_tv_continuity_qary`:** -/
theorem causalPrimitives_qary_bound_fails_past_threshold :
    ∃ T₁ T₂ : Bool → Bool → ℝ, IsStochasticChannel T₁ ∧ IsStochasticChannel T₂ ∧
      (∀ x, tvDist (T₁ x) (T₂ x) ≤ 1) ∧
      2 * Real.qaryEntropy (Fintype.card Bool) 1 / Real.log (Fintype.card Bool : ℝ) <
        |causalPrimitives T₁ - causalPrimitives T₂| := by
  have hu : IsProbDist (fun _ : Bool => (1 : ℝ) / 2) := ⟨fun _ => by norm_num, by norm_num⟩
  refine ⟨idChannel Bool, fun _ _ => 1 / 2, idChannel_isStochasticChannel, fun _ => hu,
    fun x => tvDist_le_one (idChannel_isStochasticChannel x) hu, ?_⟩
  have h1 : causalPrimitives (idChannel Bool) = 1 :=
    (causalPrimitives_eq_one_of_perm (Equiv.refl Bool) (by simp)).2.2
  have h0 : causalPrimitives (fun _ _ : Bool => (1 : ℝ) / 2) = 0 :=
    causalPrimitives_eq_zero_of_const_rows (fun _ => 1 / 2) (by simp)
  rw [h1, h0, Real.qaryEntropy_one, Fintype.card_bool]
  norm_num

/-- **The Defect Threshold Cannot Be Dropped from `ce2_section_mirage_hoel_bound_qary`:** -/
theorem ce2_section_mirage_qary_fails_past_threshold :
    let T_micro : Fin 4 → Fin 4 → ℝ := fun x y =>
      if x = 0 ∨ x = 3 then (if y = 0 then 1 else 0) else (if y = 2 then 1 else 0)
    let π : Fin 4 → Bool := fun x => decide (2 ≤ x.val)
    let σ : Bool → Fin 4 := fun b => if b then 2 else 0
    (∀ q : Bool, π (σ q) = q) ∧
    lumpabilityDefect π (channelComp T_micro (detGarbling π)) = 1 ∧
    2 * Real.qaryEntropy (Fintype.card Bool)
        (lumpabilityDefect π (channelComp T_micro (detGarbling π))) /
        Real.log (Fintype.card Bool : ℝ) <
      |causalPrimitives (sectionKernel π T_micro σ) -
        causalPrimitives (hoelMacroKernel π T_micro)| ∧
    |causalPrimitives (sectionKernel π T_micro σ) - causalPrimitives (hoelMacroKernel π T_micro)| =
      Real.qaryEntropy (Fintype.card Bool) (min (lumpabilityDefect π (channelComp T_micro
        (detGarbling π))) (1 - 1 / (Fintype.card Bool : ℝ))) / Real.log (Fintype.card Bool : ℝ) := by
  intro T_micro π σ
  obtain ⟨hTm, -, hsec0, hsec2, -, hcp_fake, -, hfib, htv1, -⟩ := non_lumpable_emergence_mirage
  have hσ : ∀ q : Bool, π (σ q) = q := by decide
  have hK := channelComp_isStochasticChannel hTm (detGarbling_isStochasticChannel π)
  have hdef : lumpabilityDefect π (channelComp T_micro (detGarbling π)) = 1 := by
    refine le_antisymm ((lumpabilityDefect_le_iff π _ zero_le_one).mpr
      fun s₁ s₂ _ => tvDist_le_one (hK s₁) (hK s₂)) ?_
    have h := tvDist_le_lumpabilityDefect π (channelComp T_micro (detGarbling π)) hfib
    rwa [htv1] at h
  have hsk : sectionKernel π T_micro σ = fun a b : Bool => if b = a then (1 : ℝ) else 0 := by
    funext a b
    cases a
    · exact hsec0 b
    · exact hsec2 b
  have hhoel := non_lumpable_mirage_hoel_cp_eq_zero
  refine ⟨hσ, hdef, ?_, ?_⟩
  · rw [hsk, hcp_fake, hhoel, hdef, Real.qaryEntropy_one, Fintype.card_bool]; norm_num
  · rw [hsk, hcp_fake, hhoel, hdef, min_eq_right (by norm_num), qaryEntropy_one_sub_inv_eq_log
      (by simp), div_self (Real.log_pos (by norm_num)).ne']; norm_num

/-- **Normalization Cannot Be Dropped from `shannonEnt_sub_le_qaryEntropy`:**
On `Fin 2`, `p = (1/3, 1/3)` (mass `2/3`) and `q = δ_0` are at TV distance `1/2`, yet
`H(p) - H(q) = (2/3) log 3 > log 2 = qaryEntropy 2 (1/2)`. -/
theorem shannonEnt_sub_le_qaryEntropy_needs_normalisation :
    Real.qaryEntropy (Fintype.card (Fin 2))
        (tvDist (fun _ : Fin 2 => (1 : ℝ) / 3) (fun x => if x = 0 then (1 : ℝ) else 0)) <
      shannonEnt (fun _ : Fin 2 => (1 : ℝ) / 3) -
        shannonEnt (fun x : Fin 2 => if x = 0 then (1 : ℝ) else 0) := by
  have htv : tvDist (fun _ : Fin 2 => (1 : ℝ) / 3) (fun x => if x = 0 then (1 : ℝ) else 0) =
      2⁻¹ := by
    unfold tvDist; simp [Fin.sum_univ_two]; norm_num
  have hHp : shannonEnt (fun _ : Fin 2 => (1 : ℝ) / 3) = 2 / 3 * Real.log 3 := by
    unfold shannonEnt; simp; ring
  rw [htv, hHp, shannonEnt_dirac, Fintype.card_fin, Real.qaryEntropy_two, Real.binEntropy_two_inv,
    sub_zero]
  have h8 : Real.log 8 = 3 * Real.log 2 := by
    rw [show (8 : ℝ) = 2 ^ 3 by norm_num, Real.log_pow]; norm_num
  have h9 : Real.log 9 = 2 * Real.log 3 := by
    rw [show (9 : ℝ) = 3 ^ 2 by norm_num, Real.log_pow]; norm_num
  have hlt : Real.log 8 < Real.log 9 := Real.log_lt_log (by norm_num) (by norm_num)
  linarith

theorem neg_mul_log_le_two_sqrt {t : ℝ} (h0 : 0 ≤ t) (h1 : t ≤ 1) :
    -(t * Real.log t) ≤ 2 * Real.sqrt t := by
  rcases h0.eq_or_lt with rfl | hpos
  · simp
  · set s := Real.sqrt t with hs_def
    have hs : 0 < s := Real.sqrt_pos.mpr hpos
    have hs1 : s ≤ 1 := Real.sqrt_le_one.mpr h1
    have ht : t = s * s := (Real.mul_self_sqrt h0).symm
    have hlogt : Real.log t = 2 * Real.log s := by rw [hs_def, Real.log_sqrt h0]; ring
    have hneg : -(Real.log s * s) ≤ 1 := by
      have := abs_lt.mp (Real.abs_log_mul_self_lt s hs hs1); linarith
    calc -(t * Real.log t) = 2 * s * (-(Real.log s * s)) := by rw [hlogt, ht]; ring
      _ ≤ 2 * s * 1 := mul_le_mul_of_nonneg_left hneg (by positivity)
      _ = 2 * s := by ring

theorem neg_one_sub_mul_log_one_sub_le {t : ℝ} (h1 : t < 1) :
    -((1 - t) * Real.log (1 - t)) ≤ t := by
  have hpos : 0 < 1 - t := by linarith
  have h := Real.one_sub_inv_le_log_of_pos hpos
  have hmul := mul_le_mul_of_nonneg_left h hpos.le
  rw [mul_sub, mul_one, mul_inv_cancel₀ hpos.ne'] at hmul
  linarith

/-- **The Sharp Rate Strictly Beats the `4 √(2n) √δ` Hölder Rate** for every `n ≥ 2` and `δ > 0`. -/
theorem qaryEntropy_min_lt_holder_rate {n : ℕ} (hn : 2 ≤ n) {δ : ℝ} (hδ : 0 < δ) :
    Real.qaryEntropy n (min δ (1 - 1 / (n : ℝ))) <
      4 * Real.sqrt (2 * (n : ℝ)) * Real.sqrt δ := by
  have hn' : (2 : ℝ) ≤ n := by exact_mod_cast hn
  set t := min δ (1 - 1 / (n : ℝ)) with ht_def
  have ht0 : 0 ≤ t := le_min hδ.le (one_sub_inv_mem hn).1
  have ht1 : t < 1 := (min_le_right _ _).trans_lt (one_sub_inv_mem hn).2
  have htδ : t ≤ δ := min_le_left _ _
  have hst : Real.sqrt t ≤ Real.sqrt δ := Real.sqrt_le_sqrt htδ
  have hsδ : 0 < Real.sqrt δ := Real.sqrt_pos.mpr hδ
  have ht_le_sqrt : t ≤ Real.sqrt t := by
    have h := Real.sqrt_le_sqrt ht1.le
    rw [Real.sqrt_one] at h
    calc t = Real.sqrt t * Real.sqrt t := (Real.mul_self_sqrt ht0).symm
      _ ≤ Real.sqrt t * 1 := mul_le_mul_of_nonneg_left h (Real.sqrt_nonneg t)
      _ = Real.sqrt t := mul_one _
  have hsn : 1 ≤ Real.sqrt (n : ℝ) := by
    rw [show (1 : ℝ) = Real.sqrt 1 from Real.sqrt_one.symm]; exact Real.sqrt_le_sqrt (by linarith)
  have hlogn : Real.log ((n : ℝ) - 1) ≤ 2 * Real.sqrt (n : ℝ) := by
    have h1 : Real.log ((n : ℝ) - 1) ≤ Real.log n := Real.log_le_log (by linarith) (by linarith)
    have h2 : Real.log n = 2 * Real.log (Real.sqrt n) := by
      rw [Real.log_sqrt (by linarith)]; ring
    have h3 := Real.log_le_sub_one_of_pos (Real.sqrt_pos.mpr (by linarith : (0 : ℝ) < n))
    linarith
  have hlog_nn : 0 ≤ Real.log ((n : ℝ) - 1) := Real.log_nonneg (by linarith)
  have hA : t * Real.log ((n : ℝ) - 1) ≤ Real.sqrt t * (2 * Real.sqrt (n : ℝ)) :=
    mul_le_mul ht_le_sqrt hlogn hlog_nn (Real.sqrt_nonneg t)
  have hB := neg_mul_log_le_two_sqrt ht0 ht1.le
  have hC := neg_one_sub_mul_log_one_sub_le ht1
  have hq : Real.qaryEntropy n t ≤ Real.sqrt t * (2 * Real.sqrt (n : ℝ) + 3) := by
    rw [qaryEntropy_eq_mul_log_add_binEntropy, binEntropy_eq_neg_mul_log]
    nlinarith
  have hs2 : (1.4 : ℝ) ≤ Real.sqrt 2 := by
    rw [show (1.4 : ℝ) = Real.sqrt (1.4 ^ 2) from (Real.sqrt_sq (by norm_num)).symm]
    exact Real.sqrt_le_sqrt (by norm_num)
  have hkey : 2 * Real.sqrt (n : ℝ) + 3 < 4 * Real.sqrt 2 * Real.sqrt (n : ℝ) := by nlinarith
  rw [Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 2)]
  calc Real.qaryEntropy n t ≤ Real.sqrt t * (2 * Real.sqrt (n : ℝ) + 3) := hq
    _ ≤ Real.sqrt δ * (2 * Real.sqrt (n : ℝ) + 3) :=
        mul_le_mul_of_nonneg_right hst (by positivity)
    _ < Real.sqrt δ * (4 * Real.sqrt 2 * Real.sqrt (n : ℝ)) := mul_lt_mul_of_pos_left hkey hsδ
    _ = 4 * (Real.sqrt 2 * Real.sqrt (n : ℝ)) * Real.sqrt δ := by ring

/-- **Support-Size Refinement of the Sharp Entropy Continuity Bound:** -/
theorem abs_shannonEnt_sub_le_qaryEntropy_of_support {X : Type*} [Fintype X] {p q : X → ℝ}
    (hp : IsProbDist p) (hq : IsProbDist q) (S : Finset X)
    (hS : ∀ x ∉ S, p x = 0 ∧ q x = 0) :
    |shannonEnt p - shannonEnt q| ≤ Real.qaryEntropy S.card (tvDist p q) := by
  have hsum : ∀ f : X → ℝ, (∀ x ∉ S, f x = 0) → ∑ x : S, f x = ∑ x, f x := fun f hf => by
    rw [Finset.sum_coe_sort S f]
    exact Finset.sum_subset (Finset.subset_univ S) fun x _ hx => hf x hx
  have hp' : IsProbDist (fun x : S => p x) :=
    ⟨fun x => hp.1 x, by rw [hsum p fun x hx => (hS x hx).1]; exact hp.2⟩
  have hq' : IsProbDist (fun x : S => q x) :=
    ⟨fun x => hq.1 x, by rw [hsum q fun x hx => (hS x hx).2]; exact hq.2⟩
  have hH : ∀ f : X → ℝ, (∀ x ∉ S, f x = 0) → shannonEnt (fun x : S => f x) = shannonEnt f :=
    fun f hf => by
      unfold shannonEnt
      rw [hsum (fun x => f x * Real.log (f x)) fun x hx => by rw [hf x hx, zero_mul]]
  have hTV : tvDist (fun x : S => p x) (fun x : S => q x) = tvDist p q := by
    unfold tvDist
    rw [hsum (fun x => |p x - q x|) fun x hx => by
      rw [(hS x hx).1, (hS x hx).2, sub_zero, abs_zero]]
  have h := abs_shannonEnt_sub_le_qaryEntropy hp' hq'
  rwa [hH p fun x hx => (hS x hx).1, hH q fun x hx => (hS x hx).2, hTV, Fintype.card_coe] at h

theorem meanEffect_const_rows {X : Type*} [Fintype X] [Nonempty X] (p : X → ℝ) :
    meanEffect (fun _ : X => p) = p := funext fun y => by
  have hn_pos : (0 : ℝ) < Fintype.card X := by exact_mod_cast Fintype.card_pos
  unfold meanEffect
  rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  field_simp

/-- **Exact Modulus of Continuity of Causal Emergence 2.0 Degeneracy in Row TV:** -/
theorem degeneracy_tv_modulus_isGreatest {X : Type*} [Fintype X] (hn : 2 ≤ Fintype.card X)
    {δ : ℝ} (hδ : 0 ≤ δ) :
    IsGreatest {d : ℝ | ∃ T₁ T₂ : X → X → ℝ, IsStochasticChannel T₁ ∧ IsStochasticChannel T₂ ∧
        (∀ x, tvDist (T₁ x) (T₂ x) ≤ δ) ∧ d = |degeneracy T₁ - degeneracy T₂|}
      (Real.qaryEntropy (Fintype.card X) (min δ (1 - 1 / (Fintype.card X : ℝ))) /
        Real.log (Fintype.card X : ℝ)) := by
  classical
  have hne : Nonempty X := Fintype.card_pos_iff.mp (by omega)
  obtain ⟨x₀⟩ := hne
  haveI : Nonempty X := ⟨x₀⟩
  have hn' : (2 : ℝ) ≤ (Fintype.card X : ℝ) := by exact_mod_cast hn
  obtain ⟨hthr0, hthr1⟩ := one_sub_inv_mem hn
  set ε := min δ (1 - 1 / (Fintype.card X : ℝ)) with hε
  have h0 : 0 ≤ ε := le_min hδ hthr0
  have h1 : ε ≤ 1 := (min_le_right _ _).trans hthr1.le
  have hlog_pos : 0 < Real.log (Fintype.card X : ℝ) := Real.log_pos (by linarith)
  set w : X → ℝ := fun x => if x = x₀ then 1 - ε else ε / ((Fintype.card X : ℝ) - 1) with hw
  set e : X → ℝ := fun x => if x = x₀ then (1 : ℝ) else 0 with he
  refine ⟨⟨fun _ => e, fun _ => w, fun _ => dirac_isProbDist x₀,
    fun _ => qaryWitness_isProbDist hn x₀ h0 h1, fun _ => ?_, ?_⟩, ?_⟩
  · rw [tvDist_symm, hw, he, qaryWitness_tvDist_eq hn x₀ h0]; exact min_le_left _ _
  · have hgap := qaryWitness_entropy_gap_eq hn x₀ h0
    have hH0 : shannonEnt e = 0 := shannonEnt_dirac x₀
    rw [← hw, ← he, hH0, sub_zero] at hgap
    unfold degeneracy
    rw [meanEffect_const_rows, meanEffect_const_rows, hH0, hgap, zero_div, sub_zero,
      show (1 : ℝ) - (1 - Real.qaryEntropy (Fintype.card X) ε / Real.log (Fintype.card X : ℝ)) =
        Real.qaryEntropy (Fintype.card X) ε / Real.log (Fintype.card X : ℝ) by ring,
      abs_of_nonneg (div_nonneg (Real.qaryEntropy_nonneg h0 h1) hlog_pos.le)]
  · rintro d ⟨T₁, T₂, hT₁, hT₂, hδ', rfl⟩
    exact degeneracy_tv_continuity_qary_min hT₁ hT₂ hn hδ'

/-- Superadditivity of `t log t` over a finite family of nonnegative terms. -/
theorem sum_mul_log_le_mul_log_sum {ι : Type*} (s : Finset ι) (f : ι → ℝ)
    (hf : ∀ i ∈ s, 0 ≤ f i) :
    ∑ i ∈ s, f i * Real.log (f i) ≤ (∑ i ∈ s, f i) * Real.log (∑ i ∈ s, f i) := by
  rw [Finset.sum_mul]
  refine Finset.sum_le_sum fun i hi => ?_
  rcases (hf i hi).eq_or_lt with h | h
  · rw [← h]; simp
  · exact mul_le_mul_of_nonneg_left (Real.log_le_log h (Finset.single_le_sum hf hi)) h.le

/-- Unnormalized entropy ceiling `-∑ f log f ≤ -(∑ f) log (∑ f) + (∑ f) log |s|`. -/
theorem neg_sum_mul_log_le_log_card {ι : Type*} (s : Finset ι) (f : ι → ℝ)
    (hf : ∀ i ∈ s, 0 ≤ f i) :
    -∑ i ∈ s, f i * Real.log (f i) ≤
      -((∑ i ∈ s, f i) * Real.log (∑ i ∈ s, f i)) + (∑ i ∈ s, f i) * Real.log s.card := by
  rcases (Finset.sum_nonneg hf).eq_or_lt with h0 | hpos
  · have hz : ∀ i ∈ s, f i = 0 := (Finset.sum_eq_zero_iff_of_nonneg hf).mp h0.symm
    rw [Finset.sum_eq_zero fun i hi => by rw [hz i hi, zero_mul], ← h0]
    simp
  · have hne : s.Nonempty := Finset.nonempty_of_sum_ne_zero hpos.ne'
    have hcard : (0 : ℝ) < s.card := by exact_mod_cast hne.card_pos
    have hg := gibbs_sum_le s f (fun _ => (∑ i ∈ s, f i) / s.card) hf
      (fun _ _ => div_pos hpos hcard)
    rw [← Finset.sum_mul, Finset.sum_const, nsmul_eq_mul, mul_div_cancel₀ _ hcard.ne',
      Real.log_div hpos.ne' hcard.ne', sub_self] at hg
    linarith

/-- Unnormalized mutual information nonnegativity `I(A; B) ≥ 0` on a nonnegative 2D array. -/
theorem rows_add_cols_mul_log_le {α β : Type*} [Fintype α] [Fintype β] (g : α → β → ℝ)
    (hg : ∀ a b, 0 ≤ g a b) (r : α → ℝ) (hr : ∀ a, r a = ∑ b, g a b) (c : β → ℝ)
    (hc : ∀ b, c b = ∑ a, g a b) (s : ℝ) (hs : s = ∑ a, r a) :
    ∑ a, r a * Real.log (r a) + ∑ b, c b * Real.log (c b) ≤
      ∑ a, ∑ b, g a b * Real.log (g a b) + s * Real.log s := by
  have hr0 : ∀ a, 0 ≤ r a := fun a => by rw [hr]; exact Finset.sum_nonneg fun b _ => hg a b
  have hc0 : ∀ b, 0 ≤ c b := fun b => by rw [hc]; exact Finset.sum_nonneg fun a _ => hg a b
  have hs0 : 0 ≤ s := by rw [hs]; exact Finset.sum_nonneg fun a _ => hr0 a
  have hgr : ∀ a b, g a b ≤ r a := fun a b => by
    rw [hr]; exact Finset.single_le_sum (fun b _ => hg a b) (Finset.mem_univ b)
  have hgc : ∀ a b, g a b ≤ c b := fun a b => by
    rw [hc]; exact Finset.single_le_sum (fun a _ => hg a b) (Finset.mem_univ a)
  have hrs : ∀ a, r a ≤ s := fun a => by
    rw [hs]; exact Finset.single_le_sum (fun a _ => hr0 a) (Finset.mem_univ a)
  have hsc : s = ∑ b, c b := by
    rw [hs, Finset.sum_congr rfl fun a _ => hr a, Finset.sum_comm]
    exact Finset.sum_congr rfl fun b _ => (hc b).symm
  have key : ∀ a b, g a b * Real.log (r a) + g a b * Real.log (c b) - g a b * Real.log s -
      g a b * Real.log (g a b) ≤ r a * c b / s - g a b := fun a b => by
    rcases (hg a b).eq_or_lt with h | h
    · rw [← h]
      have : 0 ≤ r a * c b / s := div_nonneg (mul_nonneg (hr0 a) (hc0 b)) hs0
      simp only [zero_mul, sub_zero, add_zero]
      linarith
    · have hra : 0 < r a := h.trans_le (hgr a b)
      have hcb : 0 < c b := h.trans_le (hgc a b)
      have hsp : 0 < s := hra.trans_le (hrs a)
      have h1 := mul_log_sub_mul_log_le (hg a b) (div_pos (mul_pos hra hcb) hsp)
      rw [Real.log_div (mul_pos hra hcb).ne' hsp.ne', Real.log_mul hra.ne' hcb.ne'] at h1
      linarith
  have hsum := Finset.sum_le_sum fun a (_ : a ∈ (Finset.univ : Finset α)) =>
    Finset.sum_le_sum fun b (_ : b ∈ (Finset.univ : Finset β)) => key a b
  simp only [Finset.sum_add_distrib, Finset.sum_sub_distrib] at hsum
  have e1 : ∑ a, ∑ b, g a b * Real.log (r a) = ∑ a, r a * Real.log (r a) :=
    Finset.sum_congr rfl fun a _ => by rw [← Finset.sum_mul, ← hr]
  have e2 : ∑ a, ∑ b, g a b * Real.log (c b) = ∑ b, c b * Real.log (c b) := by
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun b _ => by rw [← Finset.sum_mul, ← hc]
  have e3 : ∑ a, ∑ b, g a b * Real.log s = s * Real.log s := by
    rw [hs, Finset.sum_congr rfl fun a _ => by rw [← Finset.sum_mul, ← hr], ← Finset.sum_mul]
  have e4 : ∑ a, ∑ b, r a * c b / s = s * s / s := by
    simp_rw [mul_div_assoc, ← Finset.mul_sum, ← Finset.sum_mul, ← Finset.sum_div, ← hsc, ← hs]
  have e5 : ∑ a, ∑ b, g a b = s := by
    rw [hs]; exact Finset.sum_congr rfl fun a _ => (hr a).symm
  rw [e1, e2, e3, e4, e5] at hsum
  have e6 : s * s / s - s = 0 := by
    rcases eq_or_ne s 0 with h | h
    · rw [h]; simp
    · rw [mul_self_div_self, sub_self]
  linarith

/-- Unnormalized Fano inequality along the columns of a unit-mass square array. -/
theorem fano_columns {Y : Type*} [Fintype Y] [DecidableEq Y] (h : Y → Y → ℝ)
    (hh : ∀ a b, 0 ≤ h a b) (hmass : ∑ a, ∑ b, h a b = 1) :
    ∑ b, (∑ a, h a b) * Real.log (∑ a, h a b) - ∑ a, ∑ b, h a b * Real.log (h a b) ≤
      Real.qaryEntropy (Fintype.card Y) (1 - ∑ y, h y y) := by
  obtain ⟨e, he⟩ : ∃ e : Y → ℝ, ∀ b, e b = ∑ a ∈ Finset.univ.erase b, h a b := ⟨_, fun _ => rfl⟩
  have he0 : ∀ b, 0 ≤ e b := fun b => by rw [he]; exact Finset.sum_nonneg fun a _ => hh a b
  have hd0 : ∀ b, 0 ≤ h b b := fun b => hh b b
  have hcol : ∀ b, ∑ a, h a b = h b b + e b := fun b => by
    rw [he]; exact (Finset.add_sum_erase _ (fun a => h a b) (Finset.mem_univ b)).symm
  have hcolL : ∀ b, ∑ a, h a b * Real.log (h a b) =
      h b b * Real.log (h b b) + ∑ a ∈ Finset.univ.erase b, h a b * Real.log (h a b) := fun b =>
    (Finset.add_sum_erase _ (fun a => h a b * Real.log (h a b)) (Finset.mem_univ b)).symm
  have hcard : ∀ b, ((Finset.univ.erase b).card : ℝ) = (Fintype.card Y : ℝ) - 1 := fun b => by
    have hY : 0 < Fintype.card Y := Fintype.card_pos_iff.mpr ⟨b⟩
    rw [Finset.card_erase_of_mem (Finset.mem_univ b), Finset.card_univ,
      Nat.cast_sub (by omega : 1 ≤ Fintype.card Y), Nat.cast_one]
  have hU : ∀ b, -∑ a ∈ Finset.univ.erase b, h a b * Real.log (h a b) ≤
      -(e b * Real.log (e b)) + e b * Real.log ((Fintype.card Y : ℝ) - 1) := fun b => by
    have := neg_sum_mul_log_le_log_card (Finset.univ.erase b) (fun a => h a b)
      (fun a _ => hh a b)
    rw [hcard b, ← he b] at this
    exact this
  have hsd : ∑ b, h b b = 1 - (1 - ∑ y, h y y) := by ring
  have hse : ∑ b, e b = 1 - ∑ y, h y y := by
    have h1 : ∑ b, ∑ a, h a b = 1 := by rw [Finset.sum_comm]; exact hmass
    rw [Finset.sum_congr rfl fun b _ => hcol b, Finset.sum_add_distrib] at h1
    linarith
  set P := 1 - ∑ y, h y y with hP
  have hP0 : 0 ≤ P := by rw [← hse]; exact Finset.sum_nonneg fun b _ => he0 b
  have hP1 : P ≤ 1 := by
    have : 0 ≤ ∑ y, h y y := Finset.sum_nonneg fun y _ => hd0 y
    linarith
  have hbin : ∑ b, ((h b b + e b) * Real.log (h b b + e b) - h b b * Real.log (h b b) -
      e b * Real.log (e b)) ≤ Real.binEntropy P := by
    rcases hP0.eq_or_lt with hP0' | hPpos
    · have hez : ∀ b, e b = 0 := fun b =>
        (Finset.sum_eq_zero_iff_of_nonneg fun y _ => he0 y).mp (hse.trans hP0'.symm) b
          (Finset.mem_univ b)
      rw [← hP0', Real.binEntropy_zero]
      exact le_of_eq (Finset.sum_eq_zero fun b _ => by rw [hez b]; simp)
    · rcases hP1.eq_or_lt with hP1' | hPlt1
      · have hdz : ∀ b, h b b = 0 := fun b =>
          (Finset.sum_eq_zero_iff_of_nonneg fun y _ => hd0 y).mp
            (by rw [hsd, hP1', sub_self]) b (Finset.mem_univ b)
        rw [hP1', Real.binEntropy_one]
        exact le_of_eq (Finset.sum_eq_zero fun b _ => by rw [hdz b]; simp)
      · have hw := Finset.sum_le_sum fun b (_ : b ∈ (Finset.univ : Finset Y)) =>
          mul_log_add_le_of_weights (hd0 b) (he0 b) hPpos hPlt1
        simp only [Finset.sum_add_distrib] at hw
        have e1 : ∑ b, h b b * Real.log (1 - P) = (1 - P) * Real.log (1 - P) := by
          rw [← Finset.sum_mul, hsd]
        have e2 : ∑ b, e b * Real.log P = P * Real.log P := by rw [← Finset.sum_mul, hse]
        rw [e1, e2] at hw
        rw [binEntropy_eq_neg_mul_log, Finset.sum_sub_distrib, Finset.sum_sub_distrib]
        linarith
  have hcolsum : ∑ b, ((∑ a, h a b) * Real.log (∑ a, h a b) -
      ∑ a, h a b * Real.log (h a b)) ≤ Real.binEntropy P + P * Real.log ((Fintype.card Y : ℝ) - 1) := by
    have hle : ∀ b, (∑ a, h a b) * Real.log (∑ a, h a b) - ∑ a, h a b * Real.log (h a b) ≤
        ((h b b + e b) * Real.log (h b b + e b) - h b b * Real.log (h b b) -
          e b * Real.log (e b)) + e b * Real.log ((Fintype.card Y : ℝ) - 1) := fun b => by
      rw [hcol b, hcolL b]
      linarith [hU b]
    have := Finset.sum_le_sum fun b (_ : b ∈ (Finset.univ : Finset Y)) => hle b
    rw [Finset.sum_add_distrib, ← Finset.sum_mul, hse] at this
    linarith
  rw [Finset.sum_sub_distrib] at hcolsum
  rw [Finset.sum_comm (f := fun a b => h a b * Real.log (h a b)),
    qaryEntropy_eq_mul_log_add_binEntropy]
  linarith

theorem sum_sub_min_eq_tvDist {Y : Type*} [Fintype Y] {p q : Y → ℝ} (hp : IsProbDist p)
    (hq : IsProbDist q) :
    ∑ y, (p y - min (p y) (q y)) = tvDist p q ∧ ∑ y, (q y - min (p y) (q y)) = tvDist p q := by
  have hab : ∀ y, (p y - min (p y) (q y)) + (q y - min (p y) (q y)) = |p y - q y| := fun y => by
    rcases le_total (p y) (q y) with h | h
    · rw [min_eq_left h, abs_of_nonpos (by linarith)]; ring
    · rw [min_eq_right h, abs_of_nonneg (by linarith)]; ring
  have h1 : ∑ y, (p y - min (p y) (q y)) + ∑ y, (q y - min (p y) (q y)) = 2 * tvDist p q := by
    rw [← Finset.sum_add_distrib, Finset.sum_congr rfl fun y _ => hab y]; unfold tvDist; ring
  have h2 : ∑ y, (p y - min (p y) (q y)) - ∑ y, (q y - min (p y) (q y)) = 0 := by
    rw [← Finset.sum_sub_distrib, Finset.sum_congr rfl fun y _ =>
      show (p y - min (p y) (q y)) - (q y - min (p y) (q y)) = p y - q y by ring,
      Finset.sum_sub_distrib, hp.2, hq.2, sub_self]
  constructor <;> linarith

/-- The maximal coupling of `p` and `q`: diagonal `min p q` plus normalized product of excesses. -/
def maxCoupling {Y : Type*} [Fintype Y] [DecidableEq Y] (p q : Y → ℝ) (y₁ y₂ : Y) : ℝ :=
  (if y₁ = y₂ then min (p y₁) (q y₁) else 0) +
    (p y₁ - min (p y₁) (q y₁)) * (q y₂ - min (p y₂) (q y₂)) / tvDist p q

theorem maxCoupling_nonneg {Y : Type*} [Fintype Y] [DecidableEq Y] {p q : Y → ℝ}
    (hp : IsProbDist p) (hq : IsProbDist q) (y₁ y₂ : Y) : 0 ≤ maxCoupling p q y₁ y₂ := by
  unfold maxCoupling
  have h1 : 0 ≤ (if y₁ = y₂ then min (p y₁) (q y₁) else 0) := by
    split_ifs
    · exact le_min (hp.1 _) (hq.1 _)
    · exact le_rfl
  exact add_nonneg h1 (div_nonneg (mul_nonneg (sub_nonneg.2 (min_le_left _ _))
    (sub_nonneg.2 (min_le_right _ _))) (tvDist_nonneg p q))

theorem sum_maxCoupling_right {Y : Type*} [Fintype Y] [DecidableEq Y] {p q : Y → ℝ}
    (hp : IsProbDist p) (hq : IsProbDist q) (y₁ : Y) : ∑ y₂, maxCoupling p q y₁ y₂ = p y₁ := by
  obtain ⟨ha, hb⟩ := sum_sub_min_eq_tvDist hp hq
  unfold maxCoupling
  rw [Finset.sum_add_distrib, Finset.sum_ite_eq Finset.univ y₁ (fun _ => min (p y₁) (q y₁)),
    if_pos (Finset.mem_univ _)]
  simp_rw [mul_div_assoc]
  rw [← Finset.mul_sum, ← Finset.sum_div, hb]
  rcases eq_or_ne (tvDist p q) 0 with h0 | h0
  · have hz : p y₁ - min (p y₁) (q y₁) = 0 :=
      (Finset.sum_eq_zero_iff_of_nonneg fun y _ => sub_nonneg.2 (min_le_left (p y) (q y))).mp
        (ha.trans h0) y₁ (Finset.mem_univ _)
    rw [hz, zero_mul]; linarith
  · rw [div_self h0, mul_one]; ring

theorem sum_maxCoupling_left {Y : Type*} [Fintype Y] [DecidableEq Y] {p q : Y → ℝ}
    (hp : IsProbDist p) (hq : IsProbDist q) (y₂ : Y) : ∑ y₁, maxCoupling p q y₁ y₂ = q y₂ := by
  obtain ⟨ha, hb⟩ := sum_sub_min_eq_tvDist hp hq
  unfold maxCoupling
  rw [Finset.sum_add_distrib, Finset.sum_ite_eq' Finset.univ y₂ (fun y => min (p y) (q y)),
    if_pos (Finset.mem_univ _)]
  simp_rw [mul_comm (p _ - min (p _) (q _)) (q y₂ - min (p y₂) (q y₂)), mul_div_assoc]
  rw [← Finset.mul_sum, ← Finset.sum_div, ha]
  rcases eq_or_ne (tvDist p q) 0 with h0 | h0
  · have hz : q y₂ - min (p y₂) (q y₂) = 0 :=
      (Finset.sum_eq_zero_iff_of_nonneg fun y _ => sub_nonneg.2 (min_le_right (p y) (q y))).mp
        (hb.trans h0) y₂ (Finset.mem_univ _)
    rw [hz, zero_mul]; linarith
  · rw [div_self h0, mul_one]; ring

theorem sum_maxCoupling_diag {Y : Type*} [Fintype Y] [DecidableEq Y] {p q : Y → ℝ}
    (hp : IsProbDist p) (hq : IsProbDist q) : ∑ y, maxCoupling p q y y = 1 - tvDist p q := by
  obtain ⟨ha, -⟩ := sum_sub_min_eq_tvDist hp hq
  have hprod : ∀ y, (p y - min (p y) (q y)) * (q y - min (p y) (q y)) = 0 := fun y => by
    rcases le_total (p y) (q y) with h | h
    · rw [min_eq_left h, sub_self, zero_mul]
    · rw [min_eq_right h, sub_self, mul_zero]
  have hm : ∑ y, min (p y) (q y) = 1 - tvDist p q := by
    rw [← ha, Finset.sum_sub_distrib, hp.2]; ring
  unfold maxCoupling
  simp only [hprod, zero_div, add_zero]
  exact hm

theorem sum_mul_log_scaled_eq {Q : Type*} [Fintype Q] {T : Q → Q → ℝ}
    (hT : IsStochasticChannel T) (hn : 1 ≤ Fintype.card Q) {c : ℝ}
    (hc : c = 1 / (Fintype.card Q : ℝ)) :
    ∑ x, ∑ y, c * T x y * Real.log (c * T x y) = -meanRowEnt T - Real.log (Fintype.card Q : ℝ) := by
  have hn_pos : (0 : ℝ) < Fintype.card Q := by exact_mod_cast hn
  have hc_pos : 0 < c := by rw [hc]; positivity
  have hpt : ∀ x y, c * T x y * Real.log (c * T x y) =
      c * (T x y * Real.log (T x y)) - c * Real.log (Fintype.card Q : ℝ) * T x y := fun x y => by
    rcases ((hT x).1 y).eq_or_lt with h | h
    · rw [← h]; simp
    · rw [Real.log_mul hc_pos.ne' h.ne', hc, one_div, Real.log_inv]; ring
  have hcn : c * (Fintype.card Q : ℝ) = 1 := by rw [hc]; field_simp
  rw [Finset.sum_congr rfl fun x _ => Finset.sum_congr rfl fun y _ => hpt x y]
  simp only [Finset.sum_sub_distrib, ← Finset.mul_sum, (hT _).2, Finset.sum_const,
    Finset.card_univ, nsmul_eq_mul, mul_one]
  unfold meanRowEnt shannonEnt
  rw [Finset.sum_neg_distrib, ← hc]
  linear_combination (-Real.log (Fintype.card Q : ℝ)) * hcn

/-- **Mutual-Information Comparison Through the Maximal Coupling:**
For stochastic channels `T₁, T₂` on `Q` with average row TV distance `ε̄`,
`I(X_unif; Y₁) - I(X_unif; Y₂) ≤ qaryEntropy |Q| ε̄`. -/
theorem mutualInfo_sub_le_qaryEntropy_avg {Q : Type*} [Fintype Q] {T₁ T₂ : Q → Q → ℝ}
    (hT₁ : IsStochasticChannel T₁) (hT₂ : IsStochasticChannel T₂) (hn : 1 ≤ Fintype.card Q) :
    (shannonEnt (meanEffect T₁) - meanRowEnt T₁) - (shannonEnt (meanEffect T₂) - meanRowEnt T₂) ≤
      Real.qaryEntropy (Fintype.card Q)
        ((1 / (Fintype.card Q : ℝ)) * ∑ x, tvDist (T₁ x) (T₂ x)) := by
  classical
  have hn_pos : (0 : ℝ) < Fintype.card Q := by exact_mod_cast hn
  obtain ⟨c, hc⟩ : ∃ c : ℝ, c = 1 / (Fintype.card Q : ℝ) := ⟨_, rfl⟩
  have hc0 : 0 ≤ c := by rw [hc]; positivity
  have hcn : c * (Fintype.card Q : ℝ) = 1 := by rw [hc]; field_simp
  rw [← hc]
  obtain ⟨J, hJ⟩ : ∃ J : Q → Q → Q → ℝ,
      ∀ x y₁ y₂, J x y₁ y₂ = c * maxCoupling (T₁ x) (T₂ x) y₁ y₂ := ⟨_, fun _ _ _ => rfl⟩
  have hJ0 : ∀ x y₁ y₂, 0 ≤ J x y₁ y₂ := fun x y₁ y₂ => by
    rw [hJ]; exact mul_nonneg hc0 (maxCoupling_nonneg (hT₁ x) (hT₂ x) y₁ y₂)
  have hJ1 : ∀ x y₁, ∑ y₂, J x y₁ y₂ = c * T₁ x y₁ := fun x y₁ => by
    simp_rw [hJ]; rw [← Finset.mul_sum, sum_maxCoupling_right (hT₁ x) (hT₂ x)]
  have hJ2 : ∀ x y₂, ∑ y₁, J x y₁ y₂ = c * T₂ x y₂ := fun x y₂ => by
    simp_rw [hJ]; rw [← Finset.mul_sum, sum_maxCoupling_left (hT₁ x) (hT₂ x)]
  obtain ⟨h, hh⟩ : ∃ h : Q → Q → ℝ, ∀ y₁ y₂, h y₁ y₂ = ∑ x, J x y₁ y₂ := ⟨_, fun _ _ => rfl⟩
  have hh0 : ∀ y₁ y₂, 0 ≤ h y₁ y₂ := fun y₁ y₂ => by
    rw [hh]; exact Finset.sum_nonneg fun x _ => hJ0 x y₁ y₂
  have hE₁ : ∀ y₁, ∑ x, c * T₁ x y₁ = meanEffect T₁ y₁ := fun y₁ => by
    unfold meanEffect; rw [Finset.mul_sum, hc]
  have hE₂ : ∀ y₂, ∑ x, c * T₂ x y₂ = meanEffect T₂ y₂ := fun y₂ => by
    unfold meanEffect; rw [Finset.mul_sum, hc]
  have hcolh : ∀ y₂, ∑ y₁, h y₁ y₂ = meanEffect T₂ y₂ := fun y₂ => by
    simp_rw [hh]; rw [Finset.sum_comm]; simp_rw [hJ2]; exact hE₂ y₂
  have hmass : ∑ y₁, ∑ y₂, h y₁ y₂ = 1 := by
    rw [Finset.sum_comm]; simp_rw [hcolh]; exact (meanEffect_isProbDist hT₂ hn).2
  have hdiag : 1 - ∑ y, h y y = c * ∑ x, tvDist (T₁ x) (T₂ x) := by
    have hd : ∑ y, h y y = ∑ x, c * (1 - tvDist (T₁ x) (T₂ x)) := by
      simp_rw [hh, hJ]
      rw [Finset.sum_comm]
      exact Finset.sum_congr rfl fun x _ => by
        rw [← Finset.mul_sum, sum_maxCoupling_diag (hT₁ x) (hT₂ x)]
    rw [hd, ← Finset.mul_sum, Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ,
      nsmul_eq_mul, mul_one]
    linear_combination -hcn
  have hM : ∑ x, ∑ y₁, ∑ y₂, J x y₁ y₂ * Real.log (J x y₁ y₂) ≤
      ∑ x, ∑ y₂, c * T₂ x y₂ * Real.log (c * T₂ x y₂) := by
    refine Finset.sum_le_sum fun x _ => ?_
    rw [Finset.sum_comm]
    refine Finset.sum_le_sum fun y₂ _ => ?_
    have := sum_mul_log_le_mul_log_sum Finset.univ (fun y₁ => J x y₁ y₂) fun y₁ _ => hJ0 x y₁ y₂
    rwa [hJ2] at this
  have hS : ∑ y₁, (∑ x, c * T₁ x y₁ * Real.log (c * T₁ x y₁) +
      ∑ y₂, h y₁ y₂ * Real.log (h y₁ y₂)) ≤
      ∑ y₁, (∑ x, ∑ y₂, J x y₁ y₂ * Real.log (J x y₁ y₂) +
        meanEffect T₁ y₁ * Real.log (meanEffect T₁ y₁)) :=
    Finset.sum_le_sum fun y₁ _ =>
      rows_add_cols_mul_log_le (fun x y₂ => J x y₁ y₂) (fun x y₂ => hJ0 x y₁ y₂)
        (fun x => c * T₁ x y₁) (fun x => (hJ1 x y₁).symm) (fun y₂ => h y₁ y₂)
        (fun y₂ => hh y₁ y₂) (meanEffect T₁ y₁) (hE₁ y₁).symm
  rw [Finset.sum_add_distrib, Finset.sum_add_distrib] at hS
  have eA : ∑ y₁, ∑ x, c * T₁ x y₁ * Real.log (c * T₁ x y₁) =
      ∑ x, ∑ y₁, c * T₁ x y₁ * Real.log (c * T₁ x y₁) := Finset.sum_comm
  have eB : ∑ y₁, ∑ x, ∑ y₂, J x y₁ y₂ * Real.log (J x y₁ y₂) =
      ∑ x, ∑ y₁, ∑ y₂, J x y₁ y₂ * Real.log (J x y₁ y₂) := Finset.sum_comm
  have hF := fano_columns h hh0 hmass
  rw [hdiag] at hF
  simp_rw [hcolh] at hF
  have hI₁ := sum_mul_log_scaled_eq hT₁ hn hc
  have hI₂ := sum_mul_log_scaled_eq hT₂ hn hc
  unfold shannonEnt
  linarith

theorem causalPrimitives_sub_le_qaryEntropy_avg {Q : Type*} [Fintype Q] {T₁ T₂ : Q → Q → ℝ}
    (hT₁ : IsStochasticChannel T₁) (hT₂ : IsStochasticChannel T₂) (hn : 2 ≤ Fintype.card Q) :
    causalPrimitives T₁ - causalPrimitives T₂ ≤
      Real.qaryEntropy (Fintype.card Q)
          ((1 / (Fintype.card Q : ℝ)) * ∑ x, tvDist (T₁ x) (T₂ x)) /
        Real.log (Fintype.card Q : ℝ) := by
  have hlog_pos : 0 < Real.log (Fintype.card Q : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card Q by omega))
  rw [causalPrimitives_eq_mi_div_log, causalPrimitives_eq_mi_div_log, ← sub_div]
  exact div_le_div_of_nonneg_right (mutualInfo_sub_le_qaryEntropy_avg hT₁ hT₂ (by omega))
    hlog_pos.le

/-- **Sharp TV Continuity of Causal Emergence 2.0 Causal Primitives (Average Row TV Form, Factor 1):** -/
theorem abs_causalPrimitives_sub_le_qaryEntropy_avg {Q : Type*} [Fintype Q]
    {T₁ T₂ : Q → Q → ℝ} (hT₁ : IsStochasticChannel T₁) (hT₂ : IsStochasticChannel T₂)
    (hn : 2 ≤ Fintype.card Q) :
    |causalPrimitives T₁ - causalPrimitives T₂| ≤
      Real.qaryEntropy (Fintype.card Q)
          (min ((1 / (Fintype.card Q : ℝ)) * ∑ x, tvDist (T₁ x) (T₂ x))
            (1 - 1 / (Fintype.card Q : ℝ))) / Real.log (Fintype.card Q : ℝ) := by
  have hlog_pos : 0 < Real.log (Fintype.card Q : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card Q by omega))
  have hsymm : (1 / (Fintype.card Q : ℝ)) * ∑ x, tvDist (T₂ x) (T₁ x) =
      (1 / (Fintype.card Q : ℝ)) * ∑ x, tvDist (T₁ x) (T₂ x) := by simp_rw [tvDist_symm]
  by_cases ha : (1 / (Fintype.card Q : ℝ)) * ∑ x, tvDist (T₁ x) (T₂ x) ≤
      1 - 1 / (Fintype.card Q : ℝ)
  · rw [min_eq_left ha, abs_le]
    constructor
    · have h := causalPrimitives_sub_le_qaryEntropy_avg hT₂ hT₁ hn
      rw [hsymm] at h
      linarith
    · exact causalPrimitives_sub_le_qaryEntropy_avg hT₁ hT₂ hn
  · rw [min_eq_right (le_of_not_ge ha), qaryEntropy_one_sub_inv_eq_log hn, div_self hlog_pos.ne']
    have h1 := causalPrimitives_mem_Icc hT₁ hn
    have h2 := causalPrimitives_mem_Icc hT₂ hn
    rw [abs_le]
    constructor <;> linarith [h1.1, h1.2, h2.1, h2.2]

/-- **Sharp Factor-1 TV Continuity of Causal Emergence 2.0 Causal Primitives:**
`|CP T₁ - CP T₂| ≤ qaryEntropy n (min δ (1 - 1/n)) / log n`. -/
theorem causalPrimitives_tv_continuity_sharp {Q : Type*} [Fintype Q]
    {T₁ T₂ : Q → Q → ℝ} (hT₁ : IsStochasticChannel T₁) (hT₂ : IsStochasticChannel T₂)
    (hn : 2 ≤ Fintype.card Q) {δ : ℝ} (hδ : ∀ q : Q, tvDist (T₁ q) (T₂ q) ≤ δ) :
    |causalPrimitives T₁ - causalPrimitives T₂| ≤
      Real.qaryEntropy (Fintype.card Q) (min δ (1 - 1 / (Fintype.card Q : ℝ))) /
        Real.log (Fintype.card Q : ℝ) := by
  have hn' : (2 : ℝ) ≤ (Fintype.card Q : ℝ) := by exact_mod_cast hn
  have hn_pos : (0 : ℝ) < Fintype.card Q := by linarith
  have hlog_pos : 0 < Real.log (Fintype.card Q : ℝ) := Real.log_pos (by linarith)
  have hthr0 := (one_sub_inv_mem hn).1
  have ha0 : 0 ≤ (1 / (Fintype.card Q : ℝ)) * ∑ x, tvDist (T₁ x) (T₂ x) :=
    mul_nonneg (by positivity) (Finset.sum_nonneg fun x _ => tvDist_nonneg _ _)
  have haδ : (1 / (Fintype.card Q : ℝ)) * ∑ x, tvDist (T₁ x) (T₂ x) ≤ δ := by
    calc (1 / (Fintype.card Q : ℝ)) * ∑ x, tvDist (T₁ x) (T₂ x)
        ≤ (1 / (Fintype.card Q : ℝ)) * ∑ _x : Q, δ :=
          mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun x _ => hδ x) (by positivity)
      _ = δ := by rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]; field_simp
  refine (abs_causalPrimitives_sub_le_qaryEntropy_avg hT₁ hT₂ hn).trans
    (div_le_div_of_nonneg_right ?_ hlog_pos.le)
  exact (Real.qaryEntropy_strictMonoOn hn).monotoneOn ⟨le_min ha0 hthr0, min_le_right _ _⟩
    ⟨le_min (ha0.trans haδ) hthr0, min_le_right _ _⟩ (min_le_min_right _ haδ)

theorem causalPrimitives_qarySymmetricChannel {X : Type*} [Fintype X] [DecidableEq X]
    (hn : 2 ≤ Fintype.card X) {ε : ℝ} (h0 : 0 ≤ ε) (h1 : ε ≤ 1) :
    causalPrimitives (qarySymmetricChannel X ε) =
      1 - Real.qaryEntropy (Fintype.card X) ε / Real.log (Fintype.card X : ℝ) := by
  have hn1 : 1 ≤ Fintype.card X := by omega
  have hlog_pos : 0 < Real.log (Fintype.card X : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card X by omega))
  have hcol : ∀ y, ∑ x, qarySymmetricChannel X ε x y = 1 := fun y => by
    rw [← (qaryWitness_isProbDist hn y h0 h1).2]
    refine Finset.sum_congr rfl fun x _ => ?_
    by_cases hxy : x = y
    · subst hxy; simp [qarySymmetricChannel]
    · simp [qarySymmetricChannel, hxy, Ne.symm hxy]
  have hme : meanEffect (qarySymmetricChannel X ε) = fun _ => 1 / (Fintype.card X : ℝ) :=
    funext fun y => by unfold meanEffect; rw [hcol y, mul_one]
  have hdeg : degeneracy (qarySymmetricChannel X ε) = 0 := by
    unfold degeneracy
    rw [hme, shannonEnt_uniform hn1, div_self hlog_pos.ne', sub_self]
  unfold causalPrimitives
  rw [determinism_qarySymmetricChannel hn h0, hdeg, sub_zero]

/-- **Exact Modulus of Continuity of Causal Emergence 2.0 Causal Primitives in Row TV:** -/
theorem causalPrimitives_tv_modulus_isGreatest {X : Type*} [Fintype X]
    (hn : 2 ≤ Fintype.card X) {δ : ℝ} (hδ : 0 ≤ δ) :
    IsGreatest {d : ℝ | ∃ T₁ T₂ : X → X → ℝ, IsStochasticChannel T₁ ∧ IsStochasticChannel T₂ ∧
        (∀ x, tvDist (T₁ x) (T₂ x) ≤ δ) ∧ d = |causalPrimitives T₁ - causalPrimitives T₂|}
      (Real.qaryEntropy (Fintype.card X) (min δ (1 - 1 / (Fintype.card X : ℝ))) /
        Real.log (Fintype.card X : ℝ)) := by
  classical
  have hn' : (2 : ℝ) ≤ (Fintype.card X : ℝ) := by exact_mod_cast hn
  obtain ⟨hthr0, hthr1⟩ := one_sub_inv_mem hn
  have h0 : 0 ≤ min δ (1 - 1 / (Fintype.card X : ℝ)) := le_min hδ hthr0
  have h1 : min δ (1 - 1 / (Fintype.card X : ℝ)) ≤ 1 := (min_le_right _ _).trans hthr1.le
  have hlog_pos : 0 < Real.log (Fintype.card X : ℝ) := Real.log_pos (by linarith)
  have hid : causalPrimitives (idChannel X) = 1 :=
    (causalPrimitives_eq_one_of_perm (Equiv.refl X) hn).2.2
  refine ⟨⟨idChannel X, qarySymmetricChannel X (min δ (1 - 1 / (Fintype.card X : ℝ))),
    idChannel_isStochasticChannel, qarySymmetricChannel_isStochasticChannel hn h0 h1,
    fun x => ?_, ?_⟩, ?_⟩
  · rw [tvDist_idChannel_qarySymmetricChannel hn h0 x]; exact min_le_left _ _
  · rw [hid, causalPrimitives_qarySymmetricChannel hn h0 h1,
      show (1 : ℝ) - (1 - Real.qaryEntropy (Fintype.card X) (min δ (1 - 1 / (Fintype.card X : ℝ))) /
        Real.log (Fintype.card X : ℝ)) = Real.qaryEntropy (Fintype.card X)
          (min δ (1 - 1 / (Fintype.card X : ℝ))) / Real.log (Fintype.card X : ℝ) by ring,
      abs_of_nonneg (div_nonneg (Real.qaryEntropy_nonneg h0 h1) hlog_pos.le)]
  · rintro d ⟨T₁, T₂, hT₁, hT₂, hδ', rfl⟩
    exact causalPrimitives_tv_continuity_sharp hT₁ hT₂ hn hδ'

/-- **Sharp Factor-1 Section-Mirage Law:** -/
theorem ce2_section_mirage_hoel_bound_sharp {S Q : Type*} [Fintype S] [Nonempty S]
    [Fintype Q] [DecidableEq Q] (π : S → Q) {T_micro : S → S → ℝ}
    (hTm : IsStochasticChannel T_micro) (σ : Q → S) (hσ : ∀ q : Q, π (σ q) = q)
    (hn : 2 ≤ Fintype.card Q) :
    |causalPrimitives (sectionKernel π T_micro σ) -
      causalPrimitives (hoelMacroKernel π T_micro)| ≤
      Real.qaryEntropy (Fintype.card Q)
          (min (lumpabilityDefect π (channelComp T_micro (detGarbling π)))
            (1 - 1 / (Fintype.card Q : ℝ))) / Real.log (Fintype.card Q : ℝ) := by
  have hsurj : Function.Surjective π := fun q => ⟨σ q, hσ q⟩
  refine causalPrimitives_tv_continuity_sharp (sectionKernel_isStochasticChannel π hTm σ)
    (hoelMacroKernel_isStochasticChannel hsurj hTm) hn fun q => ?_
  have hle := hoelFiberAvg_tvDist_le_defect π (channelComp T_micro (detGarbling π)) (σ q)
  rw [hσ q] at hle
  exact hle

/-- **Sharp Factor-1 Two-Section Sensitivity Law:** -/
theorem ce2_two_sections_mirage_bound_sharp {S Q : Type*} [Fintype S] [Nonempty S]
    [Fintype Q] [DecidableEq Q] (π : S → Q) {T_micro : S → S → ℝ}
    (hTm : IsStochasticChannel T_micro) (σ₁ σ₂ : Q → S) (hσ₁ : ∀ q : Q, π (σ₁ q) = q)
    (hσ₂ : ∀ q : Q, π (σ₂ q) = q) (hn : 2 ≤ Fintype.card Q) :
    |causalPrimitives (sectionKernel π T_micro σ₁) -
      causalPrimitives (sectionKernel π T_micro σ₂)| ≤
      Real.qaryEntropy (Fintype.card Q)
          (min (lumpabilityDefect π (channelComp T_micro (detGarbling π)))
            (1 - 1 / (Fintype.card Q : ℝ))) / Real.log (Fintype.card Q : ℝ) :=
  causalPrimitives_tv_continuity_sharp (sectionKernel_isStochasticChannel π hTm σ₁)
    (sectionKernel_isStochasticChannel π hTm σ₂) hn fun q =>
    tvDist_le_lumpabilityDefect π (channelComp T_micro (detGarbling π))
      ((hσ₁ q).trans (hσ₂ q).symm)

/-! ### Sharp-Rate Within-Prompt Dobrushin Ceiling on Chain-of-Thought Causal Emergence -/

/-- Rectangular uniform-intervention mean effect `E_F(y) = (1 / |X|) ∑_x K(x, y)`. -/
def rectMeanEffect {X Y : Type*} [Fintype X] (K : X → Y → ℝ) (y : Y) : ℝ :=
  (1 / (Fintype.card X : ℝ)) * ∑ x : X, K x y

/-- Rectangular average conditional row entropy `(1 / |X|) ∑_x H(K(x, ·))`. -/
def rectMeanRowEnt {X Y : Type*} [Fintype X] [Fintype Y] (K : X → Y → ℝ) : ℝ :=
  (1 / (Fintype.card X : ℝ)) * ∑ x : X, shannonEnt (K x)

/-- Rectangular Determinism `Det(K) = 1 - rectMeanRowEnt(K) / log |Y|`. -/
def rectDet {X Y : Type*} [Fintype X] [Fintype Y] (K : X → Y → ℝ) : ℝ :=
  1 - rectMeanRowEnt K / Real.log (Fintype.card Y : ℝ)

/-- Rectangular Degeneracy `Deg(K) = 1 - H(rectMeanEffect K) / log |Y|`. -/
def rectDeg {X Y : Type*} [Fintype X] [Fintype Y] (K : X → Y → ℝ) : ℝ :=
  1 - shannonEnt (rectMeanEffect K) / Real.log (Fintype.card Y : ℝ)

/-- Rectangular Causal Primitives `CP(K) = Det(K) - Deg(K)`. -/
def rectCP {X Y : Type*} [Fintype X] [Fintype Y] (K : X → Y → ℝ) : ℝ :=
  rectDet K - rectDeg K

/-- Marginalized CoT answer channel `P(a | p) = ∑_c q(p, c) * ans(p, c, a)`. -/
def cotMarginal {P C A : Type*} [Fintype C]
    (q : P → C → ℝ) (ans : P × C → A → ℝ) (p : P) (a : A) : ℝ :=
  ∑ c : C, q p c * ans (p, c) a

/-- Conditional scratchpad-to-answer mutual information `I(C; A | P = p)`. -/
def cotCondMI {P C A : Type*} [Fintype C] [Fintype A]
    (q : P → C → ℝ) (ans : P × C → A → ℝ) (p : P) : ℝ :=
  ∑ c : C, q p c * ∑ a : A, ans (p, c) a * Real.log (ans (p, c) a / cotMarginal q ans p a)

/-- Prompt-only (scratchpad-erased) Causal Primitives. -/
def cotPromptCP {P C A : Type*} [Fintype P] [Fintype C] [Fintype A]
    (q : P → C → ℝ) (ans : P × C → A → ℝ) : ℝ :=
  rectCP (cotMarginal q ans)

/-- Uniform-prompt expected conditional answer entropy `H(A | P, C)`. -/
def cotFullCondEnt {P C A : Type*} [Fintype P] [Fintype C] [Fintype A]
    (q : P → C → ℝ) (ans : P × C → A → ℝ) : ℝ :=
  (1 / (Fintype.card P : ℝ)) * ∑ p : P, ∑ c : C, q p c * shannonEnt (ans (p, c))

/-- Full `(Prompt, CoT)` Determinism `1 - H(A | P, C) / log |A|`. -/
def cotFullDet {P C A : Type*} [Fintype P] [Fintype C] [Fintype A]
    (q : P → C → ℝ) (ans : P × C → A → ℝ) : ℝ :=
  1 - cotFullCondEnt q ans / Real.log (Fintype.card A : ℝ)

/-- Full `(Prompt, CoT)` Causal Primitives `Det_full - Deg_prompt`. -/
def cotFullCP {P C A : Type*} [Fintype P] [Fintype C] [Fintype A]
    (q : P → C → ℝ) (ans : P × C → A → ℝ) : ℝ :=
  cotFullDet q ans - rectDeg (cotMarginal q ans)

/-- Incremental Causal Emergence contributed by the CoT scratchpad: `CP_full - CP_prompt`. -/
def cotDeltaCP {P C A : Type*} [Fintype P] [Fintype C] [Fintype A]
    (q : P → C → ℝ) (ans : P × C → A → ℝ) : ℝ :=
  cotFullCP q ans - cotPromptCP q ans

/-- Within-prompt Dobrushin scratchpad sensitivity `τ_C(ans, p) = max_{c₁, c₂} TV(ans(p, c₁), ans(p, c₂))`. -/
def cotScratchpadDobrushin {P C A : Type*} [Fintype C] [Fintype A] [Nonempty C]
    (ans : P × C → A → ℝ) (p : P) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty fun c₁ : C =>
    Finset.univ.sup' Finset.univ_nonempty fun c₂ : C =>
      tvDist (ans (p, c₁)) (ans (p, c₂))

theorem cotMarginal_isStochasticChannel {P C A : Type*} [Fintype C] [Fintype A]
    {q : P → C → ℝ} {ans : P × C → A → ℝ}
    (hq : IsStochasticChannel q) (hans : IsStochasticChannel ans) :
    IsStochasticChannel (cotMarginal q ans) := fun p =>
  ⟨fun a => Finset.sum_nonneg fun c _ => mul_nonneg ((hq p).1 c) ((hans (p, c)).1 a), by
    unfold cotMarginal
    rw [Finset.sum_comm,
      Finset.sum_congr rfl fun c _ => by rw [← Finset.mul_sum, (hans (p, c)).2, mul_one],
      (hq p).2]⟩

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
            Finset.sum_congr rfl fun a _ => by rw [Finset.sum_mul]; exact Finset.sum_congr rfl fun c _ => by ring
        _ = ∑ c : C, ∑ a : A, q p c * (ans (p, c) a * Real.log (∑ c' : C, q p c' * ans (p, c') a)) :=
            Finset.sum_comm
        _ = ∑ c : C, q p c * ∑ a : A, ans (p, c) a * Real.log (∑ c' : C, q p c' * ans (p, c') a) :=
            Finset.sum_congr rfl fun c _ => (Finset.mul_sum _ _ _).symm
    rw [hrew, ← Finset.sum_neg_distrib]
    exact Finset.sum_congr rfl fun c _ => by rw [Finset.sum_neg_distrib, mul_neg]
  have h2 : -(∑ c : C, q p c * -(∑ a : A, ans (p, c) a * Real.log (ans (p, c) a))) =
      ∑ c : C, q p c * ∑ a : A, ans (p, c) a * Real.log (ans (p, c) a) := by simp [mul_neg]
  rw [sub_eq_add_neg, h1, h2, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun c _ => ?_
  rw [← mul_add, ← Finset.sum_add_distrib]
  rcases eq_or_lt_of_le ((hq p).1 c) with hq0 | hq_pos
  · rw [← hq0, zero_mul, zero_mul]
  · congr 1
    refine Finset.sum_congr rfl fun a _ => ?_
    rcases eq_or_lt_of_le ((hans (p, c)).1 a) with ha0 | ha_pos
    · rw [← ha0]; ring
    · have hm_pos : 0 < cotMarginal q ans p a := lt_of_lt_of_le (mul_pos hq_pos ha_pos) <|
        Finset.single_le_sum (fun c' _ => mul_nonneg ((hq p).1 c') ((hans (p, c')).1 a))
          (Finset.mem_univ c)
      rw [Real.log_div ha_pos.ne' hm_pos.ne']; ring

theorem cotDeltaCP_eq_avg_cotCondMI_div_log {P C A : Type*} [Fintype P] [Fintype C] [Fintype A]
    {q : P → C → ℝ} (hq : IsStochasticChannel q)
    {ans : P × C → A → ℝ} (hans : IsStochasticChannel ans) :
    cotDeltaCP q ans =
      ((1 / (Fintype.card P : ℝ)) * ∑ p : P, cotCondMI q ans p) / Real.log (Fintype.card A : ℝ) := by
  have hsub : cotDeltaCP q ans =
      (rectMeanRowEnt (cotMarginal q ans) - cotFullCondEnt q ans) / Real.log (Fintype.card A : ℝ) := by
    unfold cotDeltaCP cotFullCP cotFullDet cotPromptCP rectCP rectDet; ring
  rw [hsub]; congr 1
  unfold rectMeanRowEnt cotFullCondEnt
  rw [← mul_sub, ← Finset.sum_sub_distrib]
  exact congrArg _ (Finset.sum_congr rfl fun p _ => cotCondMI_eq_ent_gap hq hans p)

theorem tvDist_cotRow_marginal_le_scratchpadDobrushin
    {P C A : Type*} [Fintype C] [Fintype A] [Nonempty C]
    {q : P → C → ℝ} (hq : IsStochasticChannel q)
    (ans : P × C → A → ℝ) (p : P) (c : C) :
    tvDist (ans (p, c)) (cotMarginal q ans p) ≤ cotScratchpadDobrushin ans p := by
  have hpt : ∀ a : A, |ans (p, c) a - cotMarginal q ans p a| ≤
      ∑ c' : C, q p c' * |ans (p, c) a - ans (p, c') a| := fun a => by
    have hdiff : ans (p, c) a - cotMarginal q ans p a =
        ∑ c' : C, q p c' * (ans (p, c) a - ans (p, c') a) := by
      unfold cotMarginal
      rw [Finset.sum_congr rfl (fun c' _ => mul_sub _ _ _), Finset.sum_sub_distrib,
        ← Finset.sum_mul, (hq p).2, one_mul]
    rw [hdiff]
    calc |∑ c' : C, q p c' * (ans (p, c) a - ans (p, c') a)|
        ≤ ∑ c' : C, |q p c' * (ans (p, c) a - ans (p, c') a)| := Finset.abs_sum_le_sum_abs _ _
      _ = ∑ c' : C, q p c' * |ans (p, c) a - ans (p, c') a| :=
          Finset.sum_congr rfl fun c' _ => by rw [abs_mul, abs_of_nonneg ((hq p).1 c')]
  have hle_sup : ∀ c' : C, tvDist (ans (p, c)) (ans (p, c')) ≤ cotScratchpadDobrushin ans p := fun c' =>
    le_trans (Finset.le_sup' (fun c₂ : C => tvDist (ans (p, c)) (ans (p, c₂))) (Finset.mem_univ c'))
      (Finset.le_sup' (fun c₁ : C => Finset.univ.sup' Finset.univ_nonempty fun c₂ : C =>
          tvDist (ans (p, c₁)) (ans (p, c₂)))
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

/-- **Sharp-Rate Within-Prompt Dobrushin Ceiling on CoT Causal Emergence:**
For every stochastic CoT system `(q, ans)` (`1 ≤ |P|`, `2 ≤ |A|`),
`cotDeltaCP q ans ≤ ((1/|P|) ∑_p qaryEntropy |A| (min τ_p (1 - 1/|A|))) / log |A|`. -/
theorem cotDeltaCP_le_scratchpad_dobrushin_ceiling_sharp
    {P C A : Type*} [Fintype P] [Fintype C] [Fintype A] [Nonempty C]
    {q : P → C → ℝ} (hq : IsStochasticChannel q)
    {ans : P × C → A → ℝ} (hans : IsStochasticChannel ans)
    (_hP : 1 ≤ Fintype.card P) (hA : 2 ≤ Fintype.card A) :
    cotDeltaCP q ans ≤
      ((1 / (Fintype.card P : ℝ)) * ∑ p : P, Real.qaryEntropy (Fintype.card A)
          (min (cotScratchpadDobrushin ans p) (1 - 1 / (Fintype.card A : ℝ)))) /
        Real.log (Fintype.card A : ℝ) := by
  have hlogA : 0 < Real.log (Fintype.card A : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card A by omega))
  have hmarg := cotMarginal_isStochasticChannel hq hans
  have hmi_p : ∀ p : P, cotCondMI q ans p ≤ Real.qaryEntropy (Fintype.card A)
      (min (cotScratchpadDobrushin ans p) (1 - 1 / (Fintype.card A : ℝ))) := fun p => by
    rw [← cotCondMI_eq_ent_gap hq hans p]
    have hrow : ∀ c : C, shannonEnt (cotMarginal q ans p) - shannonEnt (ans (p, c)) ≤
        Real.qaryEntropy (Fintype.card A)
          (min (cotScratchpadDobrushin ans p) (1 - 1 / (Fintype.card A : ℝ))) := fun c => by
      have htv : tvDist (cotMarginal q ans p) (ans (p, c)) ≤ cotScratchpadDobrushin ans p := by
        rw [tvDist_symm]; exact tvDist_cotRow_marginal_le_scratchpadDobrushin hq ans p c
      exact (le_abs_self _).trans
        (abs_shannonEnt_sub_le_qaryEntropy_min (hmarg p) (hans (p, c)) hA htv)
    rw [show shannonEnt (cotMarginal q ans p) - ∑ c : C, q p c * shannonEnt (ans (p, c)) =
        ∑ c : C, q p c * (shannonEnt (cotMarginal q ans p) - shannonEnt (ans (p, c))) by
      rw [Finset.sum_congr rfl fun c _ => mul_sub _ _ _, Finset.sum_sub_distrib, ← Finset.sum_mul,
        (hq p).2, one_mul]]
    calc ∑ c : C, q p c * (shannonEnt (cotMarginal q ans p) - shannonEnt (ans (p, c)))
        ≤ ∑ c : C, q p c * Real.qaryEntropy (Fintype.card A)
            (min (cotScratchpadDobrushin ans p) (1 - 1 / (Fintype.card A : ℝ))) :=
          Finset.sum_le_sum fun c _ => mul_le_mul_of_nonneg_left (hrow c) ((hq p).1 c)
      _ = _ := by rw [← Finset.sum_mul, (hq p).2, one_mul]
  rw [cotDeltaCP_eq_avg_cotCondMI_div_log hq hans]
  exact div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left
    (Finset.sum_le_sum fun p _ => hmi_p p) (by positivity)) hlogA.le

/-- Joint satisfiability of the hypotheses of `cotDeltaCP_le_scratchpad_dobrushin_ceiling_sharp`. -/
theorem cotDeltaCP_ceiling_sharp_hypotheses_satisfiable :
    IsStochasticChannel (fun (_ : Unit) (_ : Unit) => (1 : ℝ)) ∧
      IsStochasticChannel (fun (_ : Unit × Unit) (_ : Bool) => (1 : ℝ) / 2) ∧
      1 ≤ Fintype.card Unit ∧ 2 ≤ Fintype.card Bool :=
  ⟨fun _ => ⟨fun _ => zero_le_one, by simp⟩, fun _ => ⟨fun _ => by norm_num, by norm_num⟩,
    by simp, by simp⟩

end SharpEntropyModuli

/-! ## Section 5: Speculative Decoding Maximal Coupling, Acceptance Floors & Wall-Clock Speedup -/

section SpeculativeDecoding

/-- Expected single-token acceptance probability `α(p, q) = ∑_i min(p_i, q_i) = overlap p q`. -/
def acceptProb {ι : Type*} [Fintype ι] (p q : ι → ℝ) : ℝ :=
  overlap p q

/-- Per-token rejection-sampling acceptance probability `min(1, p_i / q_i)` for draft token `i`. -/
def tokenAcceptRate {ι : Type*} (p q : ι → ℝ) (i : ι) : ℝ :=
  min 1 (p i / q i)

/-- Normalized residual resampling distribution `r_i = max(0, p_i - q_i) / (1 - α)`. -/
def residualDist {ι : Type*} [Fintype ι] (p q : ι → ℝ) (i : ι) : ℝ :=
  max 0 (p i - q i) / (1 - acceptProb p q)

/-- Output token distribution of speculative decoding:
`P_out(i) = q_i * min(1, p_i / q_i) + (1 - α) * r_i`. -/
def speculativeOutputDist {ι : Type*} [Fintype ι] (p q : ι → ℝ) (i : ι) : ℝ :=
  q i * tokenAcceptRate p q i + (1 - acceptProb p q) * residualDist p q i

theorem q_mul_tokenAcceptRate_eq_min {ι : Type*} {p q : ι → ℝ} {i : ι} (hq : 0 < q i) :
    q i * tokenAcceptRate p q i = min (p i) (q i) := by
  unfold tokenAcceptRate
  rw [mul_min_of_nonneg _ _ hq.le, mul_one, mul_div_cancel₀ _ hq.ne', min_comm]

theorem sum_q_mul_tokenAcceptRate_eq_acceptProb {ι : Type*} [Fintype ι] {p q : ι → ℝ}
    (hq : ∀ i, 0 < q i) :
    ∑ i : ι, q i * tokenAcceptRate p q i = acceptProb p q := by
  unfold acceptProb overlap
  exact Finset.sum_congr rfl fun i _ => q_mul_tokenAcceptRate_eq_min (hq i)

/-- **Exact Acceptance–TV Duality:** `acceptProb p q = 1 - tvDist p q`. -/
theorem acceptProb_eq_one_sub_tvDist {ι : Type*} [Fintype ι] {p q : ι → ℝ}
    (hp : IsProbVec p) (hq : IsProbVec q) :
    acceptProb p q = 1 - tvDist p q := by
  have h := tvDist_eq_one_sub_overlap hp.2 hq.2
  unfold acceptProb
  linarith

theorem acceptProb_bounds {ι : Type*} [Fintype ι] {p q : ι → ℝ}
    (hp : IsProbVec p) (hq : IsProbVec q) :
    0 ≤ acceptProb p q ∧ acceptProb p q ≤ 1 := by
  unfold acceptProb overlap
  constructor
  · exact Finset.sum_nonneg fun i _ => le_min (hp.1 i) (hq.1 i)
  · calc ∑ i : ι, min (p i) (q i) ≤ ∑ i : ι, p i := Finset.sum_le_sum fun i _ => min_le_left _ _
      _ = 1 := hp.2

theorem acceptProb_eq_one_iff {ι : Type*} [Fintype ι] {p q : ι → ℝ}
    (hp : IsProbVec p) (hq : IsProbVec q) :
    acceptProb p q = 1 ↔ p = q := by
  rw [acceptProb_eq_one_sub_tvDist hp hq]
  constructor
  · intro h1
    exact (tvDist_eq_zero_iff p q).mp (by linarith)
  · rintro rfl
    rw [tvDist_self, sub_zero]

theorem sum_max_zero_sub_eq_one_sub_acceptProb {ι : Type*} [Fintype ι] {p q : ι → ℝ}
    (hp : IsProbVec p) :
    ∑ i : ι, max 0 (p i - q i) = 1 - acceptProb p q := by
  unfold acceptProb overlap
  have hpt : ∀ i : ι, max 0 (p i - q i) = p i - min (p i) (q i) := fun i => by
    rcases le_total (p i) (q i) with h | h
    · rw [max_eq_left (sub_nonpos.mpr h), min_eq_left h, sub_self]
    · rw [max_eq_right (sub_nonneg.mpr h), min_eq_right h]
  simp_rw [hpt]
  rw [Finset.sum_sub_distrib, hp.2]

theorem residualDist_isProbVec {ι : Type*} [Fintype ι] {p q : ι → ℝ}
    (hp : IsProbVec p) (hlt : acceptProb p q < 1) :
    IsProbVec (residualDist p q) := by
  have hden : 0 < 1 - acceptProb p q := sub_pos.mpr hlt
  refine ⟨fun i => div_nonneg (le_max_left 0 _) hden.le, ?_⟩
  unfold residualDist
  rw [← Finset.sum_div, sum_max_zero_sub_eq_one_sub_acceptProb hp, div_self hden.ne']

/-- **Exact Speculative Decoding Zero-Bias Theorem:**
For any target distribution `p` and strictly positive draft `q`, `speculativeOutputDist p q = p`
unconditionally (including `α = 1`). -/
theorem speculative_decoding_exact_zero_bias {ι : Type*} [Fintype ι] {p q : ι → ℝ}
    (hp : IsProbVec p) (hq : IsStrictProbVec q) :
    speculativeOutputDist p q = p := by
  funext i
  unfold speculativeOutputDist residualDist
  rw [q_mul_tokenAcceptRate_eq_min (hq.1 i)]
  have hbounds := acceptProb_bounds hp hq.toProbVec
  rcases eq_or_lt_of_le hbounds.2 with h1 | hlt
  · have hpq : p = q := (acceptProb_eq_one_iff hp hq.toProbVec).mp h1
    rw [h1, sub_self, zero_mul, add_zero, hpq, min_self]
  · have hden : 1 - acceptProb p q ≠ 0 := (sub_pos.mpr hlt).ne'
    rw [mul_div_cancel₀ _ hden]
    rcases le_total (p i) (q i) with h | h
    · rw [min_eq_left h, max_eq_left (sub_nonpos.mpr h), add_zero]
    · rw [min_eq_right h, max_eq_right (sub_nonneg.mpr h)]
      ring

/-- **Maximal-Coupling Optimality:**
Among all single-draft rejection rules `a_i ≤ 1` with `q_i a_i ≤ p_i`, the expected acceptance rate
is bounded above by `acceptProb p q`, with equality iff `∀ i, q_i a_i = min (p_i, q_i)`. -/
theorem speculative_maximal_coupling_optimality {ι : Type*} [Fintype ι] {p q a : ι → ℝ}
    (hq : ∀ i, 0 < q i) (ha1 : ∀ i, a i ≤ 1) (hres : ∀ i, q i * a i ≤ p i) :
    ∑ i : ι, q i * a i ≤ acceptProb p q ∧
      (∑ i : ι, q i * a i = acceptProb p q ↔ ∀ i : ι, q i * a i = min (p i) (q i)) := by
  have hpt : ∀ i : ι, q i * a i ≤ min (p i) (q i) := fun i =>
    le_min (hres i) (by nlinarith [hq i, ha1 i])
  refine ⟨Finset.sum_le_sum fun i _ => hpt i, ?_⟩
  constructor
  · intro heq i
    have hdiff : ∑ j : ι, (min (p j) (q j) - q j * a j) = 0 := by
      rw [Finset.sum_sub_distrib]
      unfold acceptProb overlap at heq
      linarith
    have hi := (Finset.sum_eq_zero_iff_of_nonneg fun j _ => sub_nonneg.mpr (hpt j)).mp hdiff i
      (Finset.mem_univ i)
    linarith
  · intro hall
    unfold acceptProb overlap
    exact Finset.sum_congr rfl fun i _ => hall i

/-- Pinsker KL acceptance floor: `1 - √(D_KL(p ‖ q) / 2) ≤ acceptProb p q`. -/
theorem speculative_acceptProb_ge_pinsker {ι : Type*} [Fintype ι] {p q : ι → ℝ}
    (hp : IsProbVec p) (hq : IsStrictProbVec q) :
    1 - Real.sqrt (klDiv p q / 2) ≤ acceptProb p q := by
  rw [acceptProb_eq_one_sub_tvDist hp hq.toProbVec]
  linarith [tvDist_le_sqrt_half_klDiv hp hq]

/-- Reverse-KL Pinsker acceptance floor: `1 - √(D_KL(q ‖ p) / 2) ≤ acceptProb p q`. -/
theorem speculative_acceptProb_ge_reverse_pinsker {ι : Type*} [Fintype ι] {p q : ι → ℝ}
    (hp : IsStrictProbVec p) (hq : IsProbVec q) :
    1 - Real.sqrt (klDiv q p / 2) ≤ acceptProb p q := by
  have hcomm : acceptProb p q = acceptProb q p := by
    unfold acceptProb overlap
    exact Finset.sum_congr rfl fun i _ => min_comm (p i) (q i)
  rw [hcomm]
  exact speculative_acceptProb_ge_pinsker hq hp

/-- Linear softmax logit-oscillation acceptance floor:
`1 - (1 / 4) * osc(L_p - L_q) ≤ acceptProb (softmaxVec L_p) (softmaxVec L_q)`. -/
theorem speculative_acceptProb_ge_softmax_osc {ι : Type*} [Fintype ι] [Nonempty ι]
    (Lp Lq : ι → ℝ) :
    1 - (1 / 4 : ℝ) * osc (fun i => Lp i - Lq i) ≤
      acceptProb (softmaxVec Lp) (softmaxVec Lq) := by
  have hp : IsProbVec (softmaxVec Lp) := softmaxVec_isProbVec Lp
  have hq : IsProbVec (softmaxVec Lq) := softmaxVec_isProbVec Lq
  rw [acceptProb_eq_one_sub_tvDist hp hq]
  have hl1 := softmax_l1_le_half_osc Lq Lp
  unfold tvDist
  linarith

/-- **Nonlinear Birkhoff–Hopf `tanh` Acceptance Floor:**
`0 < 1 - tanh(Ω/4)`, `1 - Ω/4 ≤ 1 - tanh(Ω/4) ≤ acceptProb (softmaxVec Lp) (softmaxVec Lq)`. -/
theorem speculative_acceptProb_ge_birkhoff_tanh {ι : Type*} [Fintype ι] [Nonempty ι]
    (Lp Lq : ι → ℝ) :
    let Ω := osc (fun i => Lp i - Lq i)
    0 < 1 - Real.tanh (Ω / 4) ∧
      1 - Ω / 4 ≤ 1 - Real.tanh (Ω / 4) ∧
      1 - Real.tanh (Ω / 4) ≤ acceptProb (softmaxVec Lp) (softmaxVec Lq) := by
  intro Ω
  have hΩ_nn : 0 ≤ Ω := osc_nonneg _
  have hp_pos := softmaxVec_pos Lp
  have hq_pos := softmaxVec_pos Lq
  have hp_prob := softmaxVec_isProbVec Lp
  have hq_prob := softmaxVec_isProbVec Lq
  have hZp := softmaxVec_denom_pos Lp
  have hZq := softmaxVec_denom_pos Lq
  have hlog_osc : ∀ j k : ι,
      Real.log (softmaxVec Lp j / softmaxVec Lq j) -
        Real.log (softmaxVec Lp k / softmaxVec Lq k) ≤ Ω := by
    intro j k
    have hlog_eq : ∀ i : ι,
        Real.log (softmaxVec Lp i / softmaxVec Lq i) =
          (Lp i - Lq i) - (Real.log (∑ x : ι, Real.exp (Lp x)) -
            Real.log (∑ x : ι, Real.exp (Lq x))) := fun i => by
      unfold softmaxVec
      rw [Real.log_div (div_pos (Real.exp_pos _) hZp).ne' (div_pos (Real.exp_pos _) hZq).ne',
        Real.log_div (Real.exp_pos _).ne' hZp.ne', Real.log_div (Real.exp_pos _).ne' hZq.ne',
        Real.log_exp, Real.log_exp]
      ring
    rw [hlog_eq j, hlog_eq k]
    have hsup := Finset.le_sup' (fun i => Lp i - Lq i) (Finset.mem_univ j)
    have hinf := Finset.inf'_le (fun i => Lp i - Lq i) (Finset.mem_univ k)
    unfold Ω osc
    linarith
  have hbh := birkhoff_hopf_tv_le_tanh (softmaxVec Lp) (softmaxVec Lq)
    hp_pos hq_pos hp_prob.2 hq_prob.2 hlog_osc
  rw [acceptProb_eq_one_sub_tvDist hp_prob hq_prob]
  refine ⟨by linarith [tanh_lt_one (Ω / 4)], ?_, by linarith⟩
  linarith [tanh_le_self (div_nonneg hΩ_nn (by norm_num : (0 : ℝ) ≤ 4))]

/-- **Quantized-Draft Speculative Acceptance Floor:**
Under uniform logit quantization `|Lq i - Lp i| ≤ Δ / 2` (`Δ ≥ 0`),
`0 < 1 - tanh(Δ/4)`, `1 - Δ/4 ≤ 1 - tanh(Δ/4) ≤ acceptProb (softmaxVec Lp) (softmaxVec Lq)`. -/
theorem speculative_acceptProb_ge_quantized_draft {ι : Type*} [Fintype ι] [Nonempty ι]
    (Lp Lq : ι → ℝ) {Δ : ℝ} (hΔ : 0 ≤ Δ)
    (herr : UniformQuantError Finset.univ Δ Lp Lq) :
    0 < 1 - Real.tanh (Δ / 4) ∧
      1 - Δ / 4 ≤ 1 - Real.tanh (Δ / 4) ∧
      1 - Real.tanh (Δ / 4) ≤ acceptProb (softmaxVec Lp) (softmaxVec Lq) := by
  have hosc_le : osc (fun i => Lp i - Lq i) ≤ Δ := by
    unfold osc
    have hsup : Finset.univ.sup' Finset.univ_nonempty (fun i => Lp i - Lq i) ≤ Δ / 2 := by
      rw [Finset.sup'_le_iff]
      intro i _
      have hi := herr i (Finset.mem_univ i)
      rw [abs_sub_comm] at hi
      exact (abs_le.mp hi).2
    have hinf : -(Δ / 2) ≤ Finset.univ.inf' Finset.univ_nonempty (fun i => Lp i - Lq i) := by
      rw [Finset.le_inf'_iff]
      intro i _
      have hi := herr i (Finset.mem_univ i)
      rw [abs_sub_comm] at hi
      exact (abs_le.mp hi).1
    linarith
  have hbh := speculative_acceptProb_ge_birkhoff_tanh Lp Lq
  have htanh_mono := tanh_mono (div_le_div_of_nonneg_right hosc_le (by norm_num : (0 : ℝ) ≤ 4))
  refine ⟨by linarith [tanh_lt_one (Δ / 4)],
    by linarith [tanh_le_self (div_nonneg hΔ (by norm_num : (0 : ℝ) ≤ 4))],
    by linarith [hbh.2.2]⟩

/-- Hidden-state quantization to speculative acceptance floor via `ℓ₁` unembedding norms. -/
theorem speculative_acceptProb_ge_quantized_hidden {ι κ : Type*} [Fintype ι] [Nonempty ι]
    (s : Finset κ) (w : ι → κ → ℝ) (x qx : κ → ℝ) {Δx W₁ : ℝ}
    (hΔx : 0 ≤ Δx) (hW₁ : 0 ≤ W₁)
    (herr : UniformQuantError s Δx x qx)
    (hw : ∀ i : ι, l1Norm s (w i) ≤ W₁) :
    let Lp : ι → ℝ := fun i => dotOn s (w i) x
    let Lq : ι → ℝ := fun i => dotOn s (w i) qx
    1 - (Δx * W₁) / 4 ≤ 1 - Real.tanh ((Δx * W₁) / 4) ∧
      1 - Real.tanh ((Δx * W₁) / 4) ≤ acceptProb (softmaxVec Lp) (softmaxVec Lq) := by
  intro Lp Lq
  have hlogit_err : UniformQuantError Finset.univ (Δx * W₁) Lp Lq := by
    intro i _
    have hb := quant_dot_error_bound s (w i) x qx Δx herr
    have hle : (Δx / 2) * l1Norm s (w i) ≤ (Δx * W₁) / 2 := by
      have hm := mul_le_mul_of_nonneg_left (hw i) (div_nonneg hΔx (by norm_num : (0 : ℝ) ≤ 2))
      linarith
    exact hb.trans hle
  have hq := speculative_acceptProb_ge_quantized_draft Lp Lq (mul_nonneg hΔx hW₁) hlogit_err
  exact ⟨hq.2.1, hq.2.2⟩

/-- **Exact Zero-Slack Sharpness Witness for the Quantized-Draft Floor (`Fin 2`, `∀ Δ ≥ 0`):** -/
theorem speculative_quantized_floor_sharp {Δ : ℝ} (hΔ : 0 ≤ Δ) :
    let Lp : Fin 2 → ℝ := ![Δ / 2, 0]
    let Lq : Fin 2 → ℝ := ![0, Δ / 2]
    UniformQuantError Finset.univ Δ Lp Lq ∧
      acceptProb (softmaxVec Lp) (softmaxVec Lq) = 1 - Real.tanh (Δ / 4) := by
  intro Lp Lq
  constructor
  · intro i _
    fin_cases i <;>
      simp [Lp, Lq, abs_of_nonneg (div_nonneg hΔ (by norm_num : (0 : ℝ) ≤ 2))]
  · rw [acceptProb_eq_one_sub_tvDist (softmaxVec_isProbVec Lp) (softmaxVec_isProbVec Lq)]
    congr 1
    unfold tvDist softmaxVec
    rw [Fin.sum_univ_two, Fin.sum_univ_two, Fin.sum_univ_two]
    simp only [Lp, Lq, Matrix.cons_val_zero, Matrix.cons_val_one, Real.exp_zero]
    have hden_pos : 0 < Real.exp (Δ / 2) + 1 := by positivity
    have hden_comm : 1 + Real.exp (Δ / 2) = Real.exp (Δ / 2) + 1 := add_comm _ _
    rw [hden_comm]
    have hexp_ge : 1 ≤ Real.exp (Δ / 2) := Real.one_le_exp (div_nonneg hΔ (by norm_num))
    have hdiff0 : Real.exp (Δ / 2) / (Real.exp (Δ / 2) + 1) - 1 / (Real.exp (Δ / 2) + 1) =
        (Real.exp (Δ / 2) - 1) / (Real.exp (Δ / 2) + 1) := by ring
    have hdiff1 : 1 / (Real.exp (Δ / 2) + 1) - Real.exp (Δ / 2) / (Real.exp (Δ / 2) + 1) =
        -((Real.exp (Δ / 2) - 1) / (Real.exp (Δ / 2) + 1)) := by ring
    rw [hdiff0, hdiff1, abs_neg, abs_of_nonneg (div_nonneg (by linarith) hden_pos.le)]
    rw [Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq]
    have hmul : Real.exp (Δ / 4) * Real.exp (-(Δ / 4)) = 1 := by
      rw [← Real.exp_add]; simp
    have hsq : Real.exp (Δ / 4) * Real.exp (Δ / 4) = Real.exp (Δ / 2) := by
      rw [← Real.exp_add]; congr 1; ring
    have hcosh_ne : Real.exp (Δ / 4) + Real.exp (-(Δ / 4)) ≠ 0 := by positivity
    field_simp [hden_pos.ne', hcosh_ne]
    rw [← hsq]
    have hring :
        (Real.exp (Δ / 4) * Real.exp (Δ / 4) - 1) * (Real.exp (Δ / 4) + Real.exp (-(Δ / 4))) -
          (Real.exp (Δ / 4) - Real.exp (-(Δ / 4))) * (Real.exp (Δ / 4) * Real.exp (Δ / 4) + 1) =
        2 * Real.exp (Δ / 4) * (Real.exp (Δ / 4) * Real.exp (-(Δ / 4)) - 1) := by ring
    rw [hmul, sub_self, mul_zero] at hring
    linarith

/-- Expected number of newly generated tokens per target verification step with `γ` draft tokens
and single-token acceptance probability `α`: `𝔼[L_acc] = ∑_{k=0}^γ α^k`. -/
def expectedAcceptedTokens (γ : ℕ) (α : ℝ) : ℝ :=
  ∑ k ∈ Finset.range (γ + 1), α ^ k

/-- Wall-clock speedup ratio `S(γ, α, c) = expectedAcceptedTokens γ α / (1 + γ c)`. -/
def expectedSpeedup (γ : ℕ) (α c : ℝ) : ℝ :=
  expectedAcceptedTokens γ α / (1 + (γ : ℝ) * c)

/-- First-principles PMF-to-tail-sum identity for `γ`-token speculative decoding. -/
theorem expectedAcceptedTokens_eq_pmf (γ : ℕ) (α : ℝ) :
    (∑ k ∈ Finset.range γ, ((k : ℝ) + 1) * (α ^ k * (1 - α))) + ((γ : ℝ) + 1) * α ^ γ =
      expectedAcceptedTokens γ α := by
  unfold expectedAcceptedTokens
  induction γ with
  | zero => simp
  | succ γ ih =>
      rw [Finset.sum_range_succ, Finset.sum_range_succ, pow_succ]
      push_cast
      linarith

theorem expectedAcceptedTokens_eq_geom (γ : ℕ) {α : ℝ} (hα : α ≠ 1) :
    expectedAcceptedTokens γ α = (1 - α ^ (γ + 1)) / (1 - α) := by
  unfold expectedAcceptedTokens
  have h1 : (1 - α) ≠ 0 := sub_ne_zero.mpr hα.symm
  rw [eq_div_iff h1]
  have hgeom := geom_sum_mul α (γ + 1)
  linarith

theorem expectedAcceptedTokens_at_one (γ : ℕ) :
    expectedAcceptedTokens γ 1 = (γ : ℝ) + 1 := by
  unfold expectedAcceptedTokens
  simp

theorem expectedAcceptedTokens_mono (γ : ℕ) {α₁ α₂ : ℝ} (h0 : 0 ≤ α₁) (hle : α₁ ≤ α₂) :
    expectedAcceptedTokens γ α₁ ≤ expectedAcceptedTokens γ α₂ := by
  unfold expectedAcceptedTokens
  exact Finset.sum_le_sum fun k _ => pow_le_pow_left₀ h0 hle k

/-- **Exact Wall-Clock Speedup `iff` Characterization (`speculative_wallclock_speedup_iff`):** -/
theorem speculative_wallclock_speedup_iff (γ : ℕ) (α : ℝ) {c : ℝ} (hc : 0 ≤ c) :
    (1 < expectedSpeedup γ α c ↔ 1 + (γ : ℝ) * c < expectedAcceptedTokens γ α) ∧
      (α ≠ 1 → (1 < expectedSpeedup γ α c ↔ 1 + (γ : ℝ) * c < (1 - α ^ (γ + 1)) / (1 - α))) ∧
      (1 ≤ γ → (1 < expectedSpeedup γ 1 c ↔ c < 1)) := by
  have hden : 0 < 1 + (γ : ℝ) * c := by positivity
  have h1 : 1 < expectedSpeedup γ α c ↔ 1 + (γ : ℝ) * c < expectedAcceptedTokens γ α := by
    unfold expectedSpeedup
    exact one_lt_div hden
  refine ⟨h1, ?_, ?_⟩
  · intro hα
    rw [h1, expectedAcceptedTokens_eq_geom γ hα]
  · intro hγ
    unfold expectedSpeedup
    rw [one_lt_div hden, expectedAcceptedTokens_at_one]
    have hγ_pos : (0 : ℝ) < (γ : ℝ) := by exact_mod_cast (by omega : 0 < γ)
    constructor <;> intro h <;> nlinarith

/-- **End-to-End Zero-Bias Quantized-Draft Speculative Speedup Certificate:** -/
theorem quantized_draft_speculative_speedup_certified {ι : Type*} [Fintype ι] [Nonempty ι]
    (Lp Lq : ι → ℝ) {Δ c : ℝ} (hΔ : 0 ≤ Δ) (hc : 0 ≤ c) (γ : ℕ)
    (herr : UniformQuantError Finset.univ Δ Lp Lq)
    (hspeed : 1 + (γ : ℝ) * c < expectedAcceptedTokens γ (1 - Real.tanh (Δ / 4))) :
    let p := softmaxVec Lp
    let q := softmaxVec Lq
    speculativeOutputDist p q = p ∧
      1 - Δ / 4 ≤ 1 - Real.tanh (Δ / 4) ∧
      1 - Real.tanh (Δ / 4) ≤ acceptProb p q ∧
      1 < expectedSpeedup γ (acceptProb p q) c := by
  intro p q
  have hp : IsProbVec p := softmaxVec_isProbVec Lp
  have hq : IsStrictProbVec q := softmaxVec_isStrictProbVec Lq
  have hzb := speculative_decoding_exact_zero_bias hp hq
  have hfl := speculative_acceptProb_ge_quantized_draft Lp Lq hΔ herr
  have hmono := expectedAcceptedTokens_mono γ hfl.1.le hfl.2.2
  have hsp : 1 < expectedSpeedup γ (acceptProb p q) c :=
    (speculative_wallclock_speedup_iff γ (acceptProb p q) hc).1.mpr (lt_of_lt_of_le hspeed hmono)
  exact ⟨hzb, hfl.2.1, hfl.2.2, hsp⟩

end SpeculativeDecoding

/-! ## Section 6: Lenient Speculative Acceptance–TV Pareto Frontier, QIF Drift & RLHF Free-Energy -/

section LenientParetoAndRLHF

/-- Generalized single-draft speculative decoding output distribution:
`P_out(i) = q_i a_i + (1 - ∑_j q_j a_j) r_i`. -/
def genSpecOutput {ι : Type*} [Fintype ι] (q a r : ι → ℝ) (i : ι) : ℝ :=
  q i * a i + (1 - ∑ j : ι, q j * a j) * r i

theorem genSpecOutput_isProbVec {ι : Type*} [Fintype ι] {q a r : ι → ℝ} (hq : IsProbVec q)
    (ha0 : ∀ i, 0 ≤ a i) (ha1 : ∀ i, a i ≤ 1) (hr : IsProbVec r) :
    IsProbVec (genSpecOutput q a r) := by
  have hsum_le : ∑ j : ι, q j * a j ≤ 1 := by
    calc ∑ j : ι, q j * a j
        ≤ ∑ j : ι, q j * 1 := Finset.sum_le_sum fun j _ =>
          mul_le_mul_of_nonneg_left (ha1 j) (hq.1 j)
      _ = ∑ j : ι, q j := by simp
      _ = 1 := hq.2
  have hrem_nn : 0 ≤ 1 - ∑ j : ι, q j * a j := sub_nonneg.mpr hsum_le
  refine ⟨fun i => add_nonneg (mul_nonneg (hq.1 i) (ha0 i)) (mul_nonneg hrem_nn (hr.1 i)), ?_⟩
  unfold genSpecOutput
  rw [Finset.sum_add_distrib, ← Finset.mul_sum, hr.2, mul_one]
  ring

/-- **Universal Acceptance–TV Pareto Lower Bound:**
For every target `p`, draft `q`, acceptance rule `a_i ∈ [0, 1]`, and fallback `r`,
`(∑_i q_i a_i) - acceptProb p q ≤ tvDist (genSpecOutput q a r) p`. -/
theorem genSpecOutput_pareto_lower_bound {ι : Type*} [Fintype ι] {p q a r : ι → ℝ}
    (hp : IsProbVec p) (hq : IsProbVec q)
    (ha0 : ∀ i, 0 ≤ a i) (ha1 : ∀ i, a i ≤ 1) (hr : IsProbVec r) :
    (∑ i : ι, q i * a i) - acceptProb p q ≤ tvDist (genSpecOutput q a r) p := by
  have hout := genSpecOutput_isProbVec hq ha0 ha1 hr
  have hsum_le : ∑ j : ι, q j * a j ≤ 1 := by
    calc ∑ j : ι, q j * a j
        ≤ ∑ j : ι, q j * 1 := Finset.sum_le_sum fun j _ =>
          mul_le_mul_of_nonneg_left (ha1 j) (hq.1 j)
      _ = ∑ j : ι, q j := by simp
      _ = 1 := hq.2
  have hrem_nn : 0 ≤ 1 - ∑ j : ι, q j * a j := sub_nonneg.mpr hsum_le
  have htv_eq :
      tvDist (genSpecOutput q a r) p = ∑ i : ι, max (genSpecOutput q a r i - p i) 0 :=
    (tvDist_eq_sum_posPart (genSpecOutput q a r) p (hout.2.trans hp.2.symm)).1
  rw [htv_eq]
  unfold acceptProb overlap
  rw [← Finset.sum_sub_distrib]
  refine Finset.sum_le_sum fun i _ => ?_
  have hout_ge : q i * a i ≤ genSpecOutput q a r i := by
    unfold genSpecOutput
    linarith [mul_nonneg hrem_nn (hr.1 i)]
  rcases le_total (p i) (q i) with hpq | hqp
  · rw [min_eq_left hpq]
    exact le_trans (by linarith) (le_max_left (genSpecOutput q a r i - p i) 0)
  · rw [min_eq_right hqp]
    have hqa_le_q : q i * a i ≤ q i := by
      calc q i * a i ≤ q i * 1 := mul_le_mul_of_nonneg_left (ha1 i) (hq.1 i)
        _ = q i := mul_one (q i)
    exact le_trans (sub_nonpos.mpr hqa_le_q) (le_max_right (genSpecOutput q a r i - p i) 0)

theorem genSpecOutput_zero_tv_accept_le {ι : Type*} [Fintype ι] {p q a r : ι → ℝ}
    (hp : IsProbVec p) (hq : IsProbVec q)
    (ha0 : ∀ i, 0 ≤ a i) (ha1 : ∀ i, a i ≤ 1) (hr : IsProbVec r)
    (htv0 : tvDist (genSpecOutput q a r) p = 0) :
    ∑ i : ι, q i * a i ≤ acceptProb p q := by
  have h := genSpecOutput_pareto_lower_bound hp hq ha0 ha1 hr
  linarith

/-- Convex lenient per-token acceptance rate parameterized by leniency `lam ∈ [0, 1]`. -/
def lenientAcceptRate {ι : Type*} (p q : ι → ℝ) (lam : ℝ) (i : ι) : ℝ :=
  (1 - lam) * tokenAcceptRate p q i + lam

theorem lenientAcceptRate_nonneg {ι : Type*} {p q : ι → ℝ} (hp : ∀ i, 0 ≤ p i) (hq : ∀ i, 0 < q i)
    {lam : ℝ} (hlam0 : 0 ≤ lam) (hlam1 : lam ≤ 1) (i : ι) :
    0 ≤ lenientAcceptRate p q lam i := by
  unfold lenientAcceptRate tokenAcceptRate
  have htok_nn : 0 ≤ min 1 (p i / q i) := le_min zero_le_one (div_nonneg (hp i) (hq i).le)
  exact add_nonneg (mul_nonneg (sub_nonneg.mpr hlam1) htok_nn) hlam0

theorem lenientAcceptRate_le_one {ι : Type*} {p q : ι → ℝ} {lam : ℝ} (hlam1 : lam ≤ 1) (i : ι) :
    lenientAcceptRate p q lam i ≤ 1 := by
  unfold lenientAcceptRate tokenAcceptRate
  have htok_le : min 1 (p i / q i) ≤ 1 := min_le_left _ _
  have hmul : (1 - lam) * min 1 (p i / q i) ≤ (1 - lam) * 1 :=
    mul_le_mul_of_nonneg_left htok_le (sub_nonneg.mpr hlam1)
  linarith

theorem lenient_speculative_acceptRate_eq {ι : Type*} [Fintype ι] {p q : ι → ℝ}
    (hq : IsStrictProbVec q) (lam : ℝ) :
    ∑ i : ι, q i * lenientAcceptRate p q lam i =
      acceptProb p q + lam * (1 - acceptProb p q) := by
  unfold lenientAcceptRate
  have hterm : ∀ i : ι,
      q i * ((1 - lam) * tokenAcceptRate p q i + lam) =
        (1 - lam) * (q i * tokenAcceptRate p q i) + lam * q i := fun i => by ring
  rw [Finset.sum_congr rfl (fun i _ => hterm i), Finset.sum_add_distrib,
    ← Finset.mul_sum, ← Finset.mul_sum, sum_q_mul_tokenAcceptRate_eq_acceptProb hq.1, hq.2]
  ring

theorem lenient_speculative_output_eq_convex {ι : Type*} [Fintype ι] {p q : ι → ℝ}
    (hp : IsProbVec p) (hq : IsStrictProbVec q) (lam : ℝ) :
    genSpecOutput q (lenientAcceptRate p q lam) (residualDist p q) =
      fun i => (1 - lam) * p i + lam * q i := by
  funext i
  unfold genSpecOutput
  rw [lenient_speculative_acceptRate_eq hq lam]
  have hzb := congr_fun (speculative_decoding_exact_zero_bias hp hq) i
  unfold speculativeOutputDist at hzb
  unfold lenientAcceptRate
  calc q i * ((1 - lam) * tokenAcceptRate p q i + lam) +
          (1 - (acceptProb p q + lam * (1 - acceptProb p q))) * residualDist p q i
      = (1 - lam) * (q i * tokenAcceptRate p q i + (1 - acceptProb p q) * residualDist p q i) +
          lam * q i := by ring
    _ = (1 - lam) * p i + lam * q i := by rw [hzb]

theorem lenient_speculative_tvDist_eq_lam_mul {ι : Type*} [Fintype ι] {p q : ι → ℝ}
    (hp : IsProbVec p) (hq : IsStrictProbVec q) {lam : ℝ} (hlam0 : 0 ≤ lam) :
    tvDist (genSpecOutput q (lenientAcceptRate p q lam) (residualDist p q)) p =
      lam * tvDist p q := by
  rw [lenient_speculative_output_eq_convex hp hq lam]
  unfold tvDist
  have hsum :
      (∑ i : ι, |((1 - lam) * p i + lam * q i) - p i|) =
        lam * ∑ i : ι, |p i - q i| := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    have hdiff : ((1 - lam) * p i + lam * q i) - p i = -(lam * (p i - q i)) := by ring
    rw [hdiff, abs_neg, abs_mul, abs_of_nonneg hlam0]
  rw [hsum]
  ring

/-- **Exact Zero-Slack Pareto Frontier Attainment (`λ ∈ [0, 1]`):** -/
theorem lenient_speculative_pareto_attained {ι : Type*} [Fintype ι] {p q : ι → ℝ}
    (hp : IsProbVec p) (hq : IsStrictProbVec q) {lam : ℝ} (hlam0 : 0 ≤ lam) :
    let a_lam := lenientAcceptRate p q lam
    let out_lam := genSpecOutput q a_lam (residualDist p q)
    tvDist out_lam p = (∑ i : ι, q i * a_lam i) - acceptProb p q := by
  intro a_lam out_lam
  rw [lenient_speculative_tvDist_eq_lam_mul hp hq hlam0,
    lenient_speculative_acceptRate_eq hq lam,
    acceptProb_eq_one_sub_tvDist hp hq.toProbVec]
  ring

theorem lenient_speculative_expectedAcceptedTokens_strictMono {ι : Type*} [Fintype ι]
    {p q : ι → ℝ} (hp : IsProbVec p) (hq : IsStrictProbVec q) (hne : p ≠ q)
    {lam₁ lam₂ : ℝ} (hlam₁0 : 0 ≤ lam₁) (hlam_lt : lam₁ < lam₂) {γ : ℕ} (hγ : 1 ≤ γ) :
    expectedAcceptedTokens γ (∑ i : ι, q i * lenientAcceptRate p q lam₁ i) <
      expectedAcceptedTokens γ (∑ i : ι, q i * lenientAcceptRate p q lam₂ i) := by
  rw [lenient_speculative_acceptRate_eq hq lam₁, lenient_speculative_acceptRate_eq hq lam₂]
  have hb := acceptProb_bounds hp hq.toProbVec
  have hα_lt1 : acceptProb p q < 1 := by
    rcases eq_or_lt_of_le hb.2 with h1 | hlt
    · exact False.elim (hne ((acceptProb_eq_one_iff hp hq.toProbVec).mp h1))
    · exact hlt
  set α₁ := acceptProb p q + lam₁ * (1 - acceptProb p q)
  set α₂ := acceptProb p q + lam₂ * (1 - acceptProb p q)
  have hα₁_nn : 0 ≤ α₁ := add_nonneg hb.1 (mul_nonneg hlam₁0 (sub_nonneg.mpr hb.2))
  have hα_lt : α₁ < α₂ := by
    have hdiff : α₂ - α₁ = (lam₂ - lam₁) * (1 - acceptProb p q) := by dsimp [α₁, α₂]; ring
    have hpos : 0 < (lam₂ - lam₁) * (1 - acceptProb p q) :=
      mul_pos (sub_pos.mpr hlam_lt) (sub_pos.mpr hα_lt1)
    linarith
  unfold expectedAcceptedTokens
  refine Finset.sum_lt_sum (fun k _ => pow_le_pow_left₀ hα₁_nn hα_lt.le k) ?_
  refine ⟨1, Finset.mem_range.mpr (by omega), ?_⟩
  simpa using hα_lt

/-- **Lenient Speculative QIF Leakage Drift Bound:** -/
theorem lenient_speculative_qif_drift_le {ι X W : Type*}
    [Fintype ι] [Fintype X] [Fintype W] [Nonempty W]
    {μ : X → ℝ} (hμ : ∀ x : X, 0 ≤ μ x)
    {P Q : X → ι → ℝ} (hP : ∀ x, IsProbVec (P x)) (hQ : ∀ x, IsStrictProbVec (Q x))
    {lam : ℝ} (hlam0 : 0 ≤ lam)
    (g : W → X → ℝ) {Mg : ℝ} (hMg : ∀ w x, |g w x| ≤ Mg) :
    let K_lam : X → ι → ℝ := fun x =>
      genSpecOutput (Q x) (lenientAcceptRate (P x) (Q x) lam) (residualDist (P x) (Q x))
    |postGVuln μ K_lam g - postGVuln μ P g| ≤
      2 * Mg * lam * ∑ x : X, μ x * (1 - acceptProb (P x) (Q x)) := by
  intro K_lam
  have hst := postGVuln_tv_stability hμ K_lam P g hMg
  have hrew :
      Mg * ∑ x : X, μ x * (2 * tvDist (K_lam x) (P x)) =
        2 * Mg * lam * ∑ x : X, μ x * (1 - acceptProb (P x) (Q x)) := by
    have hpt : ∀ x : X, tvDist (K_lam x) (P x) = lam * (1 - acceptProb (P x) (Q x)) := fun x => by
      rw [lenient_speculative_tvDist_eq_lam_mul (hP x) (hQ x) hlam0,
        acceptProb_eq_one_sub_tvDist (hP x) (hQ x).toProbVec]
      ring
    simp_rw [hpt]
    rw [Finset.mul_sum, Finset.mul_sum]
    refine Finset.sum_congr rfl fun x _ => by ring
  linarith

/-- Exact token acceptance probability of a reference-model draft `q₀` under the KL-regularized
RLHF optimal policy `tiltedSoftmax q₀ β r`. -/
theorem rlhf_tilted_tokenAcceptRate_eq_exp_min {ι : Type*} [Fintype ι] [Nonempty ι]
    {q₀ : ι → ℝ} (hq₀ : IsStrictProbVec q₀) (r : ι → ℝ) {β : ℝ} (hβ : 0 < β) (i : ι) :
    tokenAcceptRate (tiltedSoftmax q₀ β r) q₀ i =
      min 1 (Real.exp (β * (r i - tiltedFreeEnergy q₀ β r))) := by
  unfold tokenAcceptRate tiltedSoftmax tiltedFreeEnergy
  congr 1
  have hqpos : 0 < q₀ i := hq₀.1 i
  have hZpos : 0 < tiltedPartition q₀ β r := tiltedPartition_pos hq₀.1 β r
  have hexp :
      Real.exp (β * (r i - β⁻¹ * Real.log (tiltedPartition q₀ β r))) =
        Real.exp (β * r i) / tiltedPartition q₀ β r := by
    have harg :
        β * (r i - β⁻¹ * Real.log (tiltedPartition q₀ β r)) =
          β * r i - Real.log (tiltedPartition q₀ β r) := by
      field_simp [hβ.ne']
    rw [harg, Real.exp_sub, Real.exp_log hZpos]
  rw [hexp]
  field_simp [hqpos.ne', hZpos.ne']

/-- **Exact RLHF Free-Energy Token Acceptance `iff`:**
A token `i` drafted from `q₀` is accepted with probability `1` under `tiltedSoftmax q₀ β r`
if and only if its reward clears the KL free energy: `tiltedFreeEnergy q₀ β r ≤ r i`. -/
theorem rlhf_tilted_tokenAcceptRate_eq_one_iff {ι : Type*} [Fintype ι] [Nonempty ι]
    {q₀ : ι → ℝ} (hq₀ : IsStrictProbVec q₀) (r : ι → ℝ) {β : ℝ} (hβ : 0 < β) (i : ι) :
    tokenAcceptRate (tiltedSoftmax q₀ β r) q₀ i = 1 ↔ tiltedFreeEnergy q₀ β r ≤ r i := by
  rw [rlhf_tilted_tokenAcceptRate_eq_exp_min hq₀ r hβ i, min_eq_left_iff, Real.one_le_exp_iff]
  constructor
  · intro h
    have hdiff : 0 ≤ r i - tiltedFreeEnergy q₀ β r := nonneg_of_mul_nonneg_right h hβ
    linarith
  · intro h
    exact mul_nonneg hβ.le (sub_nonneg.mpr h)

/-- **Universal Birkhoff–Hopf RLHF Draft-Acceptance Floor:** -/
theorem rlhf_tilted_acceptProb_ge_birkhoff_tanh {ι : Type*} [Fintype ι] [Nonempty ι]
    {q₀ : ι → ℝ} (hq₀ : IsStrictProbVec q₀) (r : ι → ℝ) {β : ℝ} (hβ : 0 ≤ β) :
    1 - Real.tanh (β * osc r / 4) ≤ acceptProb (tiltedSoftmax q₀ β r) q₀ := by
  have hπ_strict : IsStrictProbVec (tiltedSoftmax q₀ β r) :=
    tiltedSoftmax_isStrictProbVec hq₀.1 β r
  have hZpos : 0 < tiltedPartition q₀ β r := tiltedPartition_pos hq₀.1 β r
  have hlog_ratio : ∀ i : ι,
      Real.log (tiltedSoftmax q₀ β r i / q₀ i) = β * r i - Real.log (tiltedPartition q₀ β r) := by
    intro i
    have hdiv : tiltedSoftmax q₀ β r i / q₀ i = Real.exp (β * r i) / tiltedPartition q₀ β r := by
      unfold tiltedSoftmax
      field_simp [(hq₀.1 i).ne', hZpos.ne']
    rw [hdiv, Real.log_div (Real.exp_pos _).ne' hZpos.ne', Real.log_exp]
  have hlog_osc : ∀ j k : ι,
      Real.log (tiltedSoftmax q₀ β r j / q₀ j) - Real.log (tiltedSoftmax q₀ β r k / q₀ k) ≤
        β * osc r := by
    intro j k
    rw [hlog_ratio j, hlog_ratio k]
    have hsup := Finset.le_sup' r (Finset.mem_univ j)
    have hinf := Finset.inf'_le r (Finset.mem_univ k)
    have hr_le : r j - r k ≤ osc r := by unfold osc; linarith
    have hmul := mul_le_mul_of_nonneg_left hr_le hβ
    linarith
  have hbh := birkhoff_hopf_tv_le_tanh (tiltedSoftmax q₀ β r) q₀
    hπ_strict.1 hq₀.1 hπ_strict.2 hq₀.2 hlog_osc
  rw [acceptProb_eq_one_sub_tvDist hπ_strict.toProbVec hq₀.toProbVec]
  linarith

theorem rlhf_tilted_acceptProb_ge_linear_osc {ι : Type*} [Fintype ι] [Nonempty ι]
    (r : ι → ℝ) {β : ℝ} (hβ : 0 ≤ β) :
    1 - β * osc r / 4 ≤ 1 - Real.tanh (β * osc r / 4) := by
  have harg_nn : 0 ≤ β * osc r / 4 := div_nonneg (mul_nonneg hβ (osc_nonneg r)) (by norm_num)
  linarith [tanh_le_self harg_nn]

theorem rlhf_tilted_acceptProb_pos {ι : Type*} [Fintype ι] [Nonempty ι]
    {q₀ : ι → ℝ} (hq₀ : IsStrictProbVec q₀) (r : ι → ℝ) {β : ℝ} (hβ : 0 ≤ β) :
    0 < acceptProb (tiltedSoftmax q₀ β r) q₀ := by
  have hfloor := rlhf_tilted_acceptProb_ge_birkhoff_tanh hq₀ r hβ
  have hlt := tanh_lt_one (β * osc r / 4)
  linarith

/-- Binary reward vector `![Δ, 0]` of oscillation `Δ` (for `Δ ≥ 0`). -/
def rlhfSharpReward (Δ : ℝ) : Fin 2 → ℝ :=
  ![Δ, 0]

/-- Uniform binary reference prior `![1/2, 1/2]`. -/
def rlhfUniformPrior : Fin 2 → ℝ :=
  ![(1 / 2 : ℝ), (1 / 2 : ℝ)]

/-- Skewed adversarial reference prior saturating the Birkhoff `tanh` floor with zero slack. -/
def rlhfSharpPrior (β Δ : ℝ) : Fin 2 → ℝ :=
  let eh := Real.exp (β * Δ / 2)
  ![(1 + eh)⁻¹, eh / (1 + eh)]

theorem rlhfUniformPrior_isStrictProbVec : IsStrictProbVec rlhfUniformPrior := by
  refine ⟨fun i => ?_, ?_⟩
  · fin_cases i <;> norm_num [rlhfUniformPrior]
  · simp [rlhfUniformPrior, Fin.sum_univ_two]
    norm_num

theorem rlhfSharpPrior_isStrictProbVec (β Δ : ℝ) : IsStrictProbVec (rlhfSharpPrior β Δ) := by
  set eh := Real.exp (β * Δ / 2)
  have heh : 0 < eh := Real.exp_pos _
  have hden : 0 < 1 + eh := by linarith
  refine ⟨fun i => ?_, ?_⟩
  · fin_cases i
    · simpa [rlhfSharpPrior, eh] using inv_pos.mpr hden
    · simpa [rlhfSharpPrior, eh] using div_pos heh hden
  · simp only [rlhfSharpPrior, Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one]
    change (1 + eh)⁻¹ + eh / (1 + eh) = 1
    field_simp [hden.ne']

theorem rlhfSharpReward_osc_eq {Δ : ℝ} (hΔ : 0 ≤ Δ) : osc (rlhfSharpReward Δ) = Δ := by
  unfold osc rlhfSharpReward
  have hsup : (Finset.univ : Finset (Fin 2)).sup' Finset.univ_nonempty ![Δ, 0] = Δ :=
    le_antisymm
      (Finset.sup'_le _ _ fun i _ => by fin_cases i <;> simp [hΔ])
      (Finset.le_sup' (![Δ, 0] : Fin 2 → ℝ) (Finset.mem_univ (0 : Fin 2)))
  have hinf : (Finset.univ : Finset (Fin 2)).inf' Finset.univ_nonempty ![Δ, 0] = 0 :=
    le_antisymm
      (Finset.inf'_le (![Δ, 0] : Fin 2 → ℝ) (Finset.mem_univ (1 : Fin 2)))
      (Finset.le_inf' _ _ fun i _ => by fin_cases i <;> simp [hΔ])
  rw [hsup, hinf, sub_zero]

private theorem exp_half_ratio_eq_tanh_quarter (x : ℝ) :
    (Real.exp (x / 2) - 1) / (Real.exp (x / 2) + 1) = Real.tanh (x / 4) := by
  rw [Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq]
  have hden1 : Real.exp (x / 2) + 1 ≠ 0 := by positivity
  have hden2 : Real.exp (x / 4) + Real.exp (-(x / 4)) ≠ 0 := by positivity
  have hmul : Real.exp (x / 4) * Real.exp (-(x / 4)) = 1 := by
    rw [← Real.exp_add]; simp
  have hsq : Real.exp (x / 4) * Real.exp (x / 4) = Real.exp (x / 2) := by
    rw [← Real.exp_add]; congr 1; ring
  field_simp [hden1, hden2]
  rw [← hsq]
  have hring :
      (Real.exp (x / 4) * Real.exp (x / 4) - 1) * (Real.exp (x / 4) + Real.exp (-(x / 4))) -
        (Real.exp (x / 4) - Real.exp (-(x / 4))) * (Real.exp (x / 4) * Real.exp (x / 4) + 1) =
      2 * Real.exp (x / 4) * (Real.exp (x / 4) * Real.exp (-(x / 4)) - 1) := by ring
  rw [hmul, sub_self, mul_zero] at hring
  linarith

/-- **Exact Zero-Slack Skewed-Prior Attainment of the RLHF Birkhoff `tanh` Floor:** -/
theorem rlhf_tilted_sharpPrior_acceptProb_eq {β Δ : ℝ} (hβ : 0 < β) (hΔ : 0 < Δ) :
    acceptProb (tiltedSoftmax (rlhfSharpPrior β Δ) β (rlhfSharpReward Δ))
        (rlhfSharpPrior β Δ) =
      1 - Real.tanh (β * Δ / 4) := by
  have hq := rlhfSharpPrior_isStrictProbVec β Δ
  have hπ := tiltedSoftmax_isStrictProbVec hq.1 β (rlhfSharpReward Δ)
  rw [acceptProb_eq_one_sub_tvDist hπ.toProbVec hq.toProbVec]
  congr 1
  set eh := Real.exp (β * Δ / 2)
  have heh_pos : 0 < eh := Real.exp_pos _
  have heh_gt1 : 1 < eh := Real.one_lt_exp_iff.mpr (by positivity)
  have hden_pos : 0 < 1 + eh := by linarith
  have heh_sq : eh * eh = Real.exp (β * Δ) := by
    dsimp [eh]
    rw [← Real.exp_add]
    congr 1
    ring
  have hZ : tiltedPartition (rlhfSharpPrior β Δ) β (rlhfSharpReward Δ) = eh := by
    unfold tiltedPartition rlhfSharpPrior rlhfSharpReward
    simp only [Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one, mul_zero,
      Real.exp_zero, mul_one]
    change (1 + eh)⁻¹ * Real.exp (β * Δ) + eh / (1 + eh) = eh
    rw [← heh_sq]
    field_simp [hden_pos.ne']
    ring
  have hπ0 :
      tiltedSoftmax (rlhfSharpPrior β Δ) β (rlhfSharpReward Δ) 0 = eh / (1 + eh) := by
    unfold tiltedSoftmax
    rw [hZ]
    simp only [rlhfSharpPrior, rlhfSharpReward, Matrix.cons_val_zero]
    change (1 + eh)⁻¹ * Real.exp (β * Δ) / eh = eh / (1 + eh)
    rw [← heh_sq]
    field_simp [hden_pos.ne', heh_pos.ne']
  have hπ1 :
      tiltedSoftmax (rlhfSharpPrior β Δ) β (rlhfSharpReward Δ) 1 = (1 + eh)⁻¹ := by
    unfold tiltedSoftmax
    rw [hZ]
    simp only [rlhfSharpPrior, rlhfSharpReward, Matrix.cons_val_one, Matrix.cons_val_fin_one,
      mul_zero, Real.exp_zero, mul_one]
    change eh / (1 + eh) / eh = (1 + eh)⁻¹
    field_simp [hden_pos.ne', heh_pos.ne']
  have hq0 : rlhfSharpPrior β Δ 0 = (1 + eh)⁻¹ := rfl
  have hq1 : rlhfSharpPrior β Δ 1 = eh / (1 + eh) := rfl
  unfold tvDist
  rw [Fin.sum_univ_two, hπ0, hπ1, hq0, hq1]
  have hd0 : eh / (1 + eh) - (1 + eh)⁻¹ = (eh - 1) / (eh + 1) := by
    field_simp [hden_pos.ne']; ring
  have hd1 : (1 + eh)⁻¹ - eh / (1 + eh) = -((eh - 1) / (eh + 1)) := by
    field_simp [hden_pos.ne']; ring
  rw [hd0, hd1, abs_neg,
    abs_of_nonneg (div_nonneg (by linarith) (by linarith : (0 : ℝ) ≤ eh + 1))]
  rw [show (1 / 2 : ℝ) * ((eh - 1) / (eh + 1) + (eh - 1) / (eh + 1)) = (eh - 1) / (eh + 1) by ring]
  exact exp_half_ratio_eq_tanh_quarter (β * Δ)

theorem rlhf_tilted_uniformPrior_acceptProb_eq {β Δ : ℝ} (hβ : 0 < β) (hΔ : 0 < Δ) :
    acceptProb (tiltedSoftmax rlhfUniformPrior β (rlhfSharpReward Δ)) rlhfUniformPrior =
      1 - Real.tanh (β * Δ / 2) / 2 := by
  have hu := rlhfUniformPrior_isStrictProbVec
  have hπ := tiltedSoftmax_isStrictProbVec hu.1 β (rlhfSharpReward Δ)
  rw [acceptProb_eq_one_sub_tvDist hπ.toProbVec hu.toProbVec]
  congr 1
  set e := Real.exp (β * Δ)
  have he_gt1 : 1 < e := Real.one_lt_exp_iff.mpr (mul_pos hβ hΔ)
  have hden_pos : 0 < e + 1 := by linarith
  have hZ : tiltedPartition rlhfUniformPrior β (rlhfSharpReward Δ) = (e + 1) / 2 := by
    unfold tiltedPartition rlhfUniformPrior rlhfSharpReward
    simp only [Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one, mul_zero,
      Real.exp_zero, mul_one]
    change (1 / 2 : ℝ) * e + (1 / 2 : ℝ) = (e + 1) / 2
    ring
  have hπ0 : tiltedSoftmax rlhfUniformPrior β (rlhfSharpReward Δ) 0 = e / (e + 1) := by
    unfold tiltedSoftmax
    rw [hZ]
    simp only [rlhfUniformPrior, rlhfSharpReward, Matrix.cons_val_zero]
    change (1 / 2 : ℝ) * e / ((e + 1) / 2) = e / (e + 1)
    field_simp [hden_pos.ne']
  have hπ1 : tiltedSoftmax rlhfUniformPrior β (rlhfSharpReward Δ) 1 = 1 / (e + 1) := by
    unfold tiltedSoftmax
    rw [hZ]
    simp only [rlhfUniformPrior, rlhfSharpReward, Matrix.cons_val_one, Matrix.cons_val_fin_one,
      mul_zero, Real.exp_zero, mul_one]
    change (1 / 2 : ℝ) / ((e + 1) / 2) = 1 / (e + 1)
    field_simp [hden_pos.ne']
  have hu0 : rlhfUniformPrior 0 = 1 / 2 := rfl
  have hu1 : rlhfUniformPrior 1 = 1 / 2 := rfl
  unfold tvDist
  rw [Fin.sum_univ_two, hπ0, hπ1, hu0, hu1]
  have hd0 : e / (e + 1) - 1 / 2 = (e - 1) / (2 * (e + 1)) := by
    field_simp [hden_pos.ne']; ring
  have hd1 : 1 / (e + 1) - 1 / 2 = -((e - 1) / (2 * (e + 1))) := by
    field_simp [hden_pos.ne']; ring
  rw [hd0, hd1, abs_neg,
    abs_of_nonneg (div_nonneg (by linarith) (by positivity))]
  have hsimp :
      (1 / 2 : ℝ) * ((e - 1) / (2 * (e + 1)) + (e - 1) / (2 * (e + 1))) =
        ((e - 1) / (e + 1)) / 2 := by
    field_simp [hden_pos.ne']; ring
  rw [hsimp]
  have htanh : (e - 1) / (e + 1) = Real.tanh (β * Δ / 2) := by
    have h := exp_half_ratio_eq_tanh_quarter (2 * (β * Δ))
    simpa [e, show 2 * (β * Δ) / 2 = β * Δ by ring,
      show 2 * (β * Δ) / 4 = β * Δ / 2 by ring] using h
  rw [htanh]

/-- **Uniform Prior Strictly Fails to Saturate the Birkhoff `tanh` Floor:** -/
theorem rlhf_tilted_uniformPrior_strictly_above_birkhoff_floor {β Δ : ℝ}
    (hβ : 0 < β) (hΔ : 0 < Δ) :
    1 - Real.tanh (β * Δ / 4) <
      acceptProb (tiltedSoftmax rlhfUniformPrior β (rlhfSharpReward Δ)) rlhfUniformPrior := by
  rw [rlhf_tilted_uniformPrior_acceptProb_eq hβ hΔ]
  set eh := Real.exp (β * Δ / 2)
  have heh_gt1 : 1 < eh := Real.one_lt_exp_iff.mpr (by positivity)
  have heh_sq : eh * eh = Real.exp (β * Δ) := by
    dsimp [eh]
    rw [← Real.exp_add]
    congr 1
    ring
  have ht1 : Real.tanh (β * Δ / 4) = (eh - 1) / (eh + 1) :=
    (exp_half_ratio_eq_tanh_quarter (β * Δ)).symm
  have ht2 : Real.tanh (β * Δ / 2) = (eh * eh - 1) / (eh * eh + 1) := by
    have h := (exp_half_ratio_eq_tanh_quarter (2 * (β * Δ))).symm
    rw [show 2 * (β * Δ) / 4 = β * Δ / 2 by ring,
      show 2 * (β * Δ) / 2 = β * Δ by ring, ← heh_sq] at h
    exact h
  rw [ht1, ht2]
  have hden1 : 0 < eh + 1 := by linarith
  have hden2 : 0 < eh * eh + 1 := by nlinarith
  have hgap :
      (eh - 1) / (eh + 1) - (eh * eh - 1) / (eh * eh + 1) / 2 =
        (eh - 1) ^ 3 / (2 * (eh + 1) * (eh * eh + 1)) := by
    field_simp [hden1.ne', hden2.ne']
    ring
  have hgap_pos : 0 < (eh - 1) ^ 3 / (2 * (eh + 1) * (eh * eh + 1)) :=
    div_pos (pow_pos (sub_pos.mpr heh_gt1) 3) (by positivity)
  linarith

end LenientParetoAndRLHF

/-! ## Section 7: Stochastic Coupling-Reset Rollouts & `ε`-Lumpable Coarse-Pattern / QIF Tradeoff -/

section StochasticCouplingReset

/-- Exact `T`-step maximal-coupling divergence envelope `1 - (1 - p)^T`. -/
def couplingResetTV (p : ℝ) (T : ℕ) : ℝ :=
  1 - (1 - p) ^ T

theorem couplingResetTV_zero (p : ℝ) : couplingResetTV p 0 = 0 := by
  simp [couplingResetTV]

theorem couplingResetTV_succ (p : ℝ) (T : ℕ) :
    couplingResetTV p (T + 1) = p + (1 - p) * couplingResetTV p T := by
  unfold couplingResetTV
  rw [pow_succ']
  ring

theorem couplingResetTV_nonneg {p : ℝ} (hp0 : 0 ≤ p) (hp1 : p ≤ 1) (T : ℕ) :
    0 ≤ couplingResetTV p T := by
  unfold couplingResetTV
  have h1 : (1 - p) ^ T ≤ 1 := pow_le_one₀ (by linarith) (by linarith)
  linarith

theorem couplingResetTV_lt_one {p : ℝ} (hp1 : p < 1) (T : ℕ) :
    couplingResetTV p T < 1 := by
  unfold couplingResetTV
  have hpos : 0 < (1 - p) ^ T := pow_pos (by linarith) T
  linarith

/-- **Maximal-Coupling Recurrence Law:**
if `d 0 = 0` and `d (t + 1) ≤ p + (1 - p) * d t`, then `d T ≤ 1 - (1 - p)^T` for all `T : ℕ`. -/
theorem coupling_reset_recurrence_le {p : ℝ} (hp1 : p ≤ 1)
    (d : ℕ → ℝ) (hd0 : d 0 = 0)
    (hstep : ∀ t : ℕ, d (t + 1) ≤ p + (1 - p) * d t) :
    ∀ T : ℕ, d T ≤ couplingResetTV p T
  | 0 => by rw [hd0, couplingResetTV_zero]
  | T + 1 => by
      have ih := coupling_reset_recurrence_le hp1 d hd0 hstep T
      have h1 : (1 - p) * d T ≤ (1 - p) * couplingResetTV p T :=
        mul_le_mul_of_nonneg_left ih (by linarith)
      rw [couplingResetTV_succ]
      linarith [hstep T]

/-- Sub-linear domination: `1 - (1 - p)^T ≤ T * p` for all `p ∈ [0, 1]` and `T : ℕ`. -/
theorem coupling_reset_le_linear {p : ℝ} (hp0 : 0 ≤ p) (hp1 : p ≤ 1) :
    ∀ T : ℕ, couplingResetTV p T ≤ (T : ℝ) * p
  | 0 => by simp [couplingResetTV]
  | T + 1 => by
      have ih := coupling_reset_le_linear hp0 hp1 T
      rw [couplingResetTV_succ]
      push_cast
      have hnonneg : 0 ≤ couplingResetTV p T := couplingResetTV_nonneg hp0 hp1 T
      have hdrop : (1 - p) * couplingResetTV p T ≤ couplingResetTV p T := by nlinarith
      linarith

/-- Strict sub-linearity: for `T ≥ 2` and `0 < p ≤ 1`, `1 - (1 - p)^T < T * p` strictly. -/
theorem coupling_reset_strict_lt_linear {p : ℝ} (hp0 : 0 < p) (hp1 : p ≤ 1) :
    ∀ T : ℕ, 2 ≤ T → couplingResetTV p T < (T : ℝ) * p
  | 0, h => by omega
  | 1, h => by omega
  | 2, _ => by
      unfold couplingResetTV
      push_cast
      nlinarith
  | T + 3, _ => by
      have ih := coupling_reset_strict_lt_linear hp0 hp1 (T + 2) (by omega)
      rw [couplingResetTV_succ]
      have hnonneg : 0 ≤ couplingResetTV p (T + 2) := couplingResetTV_nonneg hp0.le hp1 (T + 2)
      have hdrop : (1 - p) * couplingResetTV p (T + 2) ≤ couplingResetTV p (T + 2) := by nlinarith
      push_cast at ih ⊢
      linarith

/-- **Softmax Coupling-Reset Rollout Bound:**
For any Softmax policy pair with uniform logit oscillation bound `oscBd ≥ 0` at inverse temperature
`β ≥ 0`, `p_step = Real.tanh (β * oscBd / 4) < 1`, so any coupled rollout divergence obeying the
step-coupling recurrence stays strictly `< 1` and bounded by `1 - (1 - tanh(β * oscBd / 4))^T`. -/
theorem softmax_coupling_reset_rollout_bound
    {V : Type*} [Fintype V] [Nonempty V]
    {β oscBd : ℝ} (hβ : 0 ≤ β) (_hosc : 0 ≤ oscBd)
    (Z Z' : (t : ℕ) → (Fin t → V) → V → ℝ)
    (hosc_bd : ∀ (t : ℕ) (h : Fin t → V), osc (fun v => Z' t h v - Z t h v) ≤ oscBd)
    (d : ℕ → ℝ) (hd0 : d 0 = 0)
    (hstep : ∀ t : ℕ, d (t + 1) ≤
      Real.tanh (β * oscBd / 4) + (1 - Real.tanh (β * oscBd / 4)) * d t)
    (T : ℕ) :
    (∀ (t : ℕ) (h : Fin t → V),
      tvDist (softmax β (Z t h)) (softmax β (Z' t h)) ≤ Real.tanh (β * oscBd / 4)) ∧
    d T ≤ couplingResetTV (Real.tanh (β * oscBd / 4)) T ∧
    couplingResetTV (Real.tanh (β * oscBd / 4)) T < 1 := by
  have ht_lt_one : Real.tanh (β * oscBd / 4) < 1 := tanh_lt_one _
  refine ⟨fun t h => ?_, coupling_reset_recurrence_le ht_lt_one.le d hd0 hstep T,
    couplingResetTV_lt_one ht_lt_one T⟩
  have h1 := softmax_tvDist_le_tanh_osc hβ (Z t h) (Z' t h)
  have h2 : β * osc (fun v => Z' t h v - Z t h v) / 4 ≤ β * oscBd / 4 :=
    div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left (hosc_bd t h) hβ) (by norm_num)
  exact le_trans h1 (tanh_mono h2)

/-- **Uniform Post-Divergence Contraction Cap:**
Under post-divergence contraction rate `α ∈ [0, 1)` and per-step coupling error `p ∈ [0, 1)`,
`d (t + 1) ≤ p + (1 - p) * α * d t` stays uniformly bounded by `p / (1 - (1 - p) * α) < 1` for
all `t : ℕ`, strictly sharpening `p / (1 - α)` when `p > 0` and `α > 0`. -/
theorem post_divergence_contraction_uniform_cap
    {p α : ℝ} (hp0 : 0 ≤ p) (hp1 : p < 1) (hα0 : 0 ≤ α) (hα1 : α < 1)
    (d : ℕ → ℝ) (hd0 : d 0 = 0)
    (hstep : ∀ t : ℕ, d (t + 1) ≤ p + (1 - p) * α * d t) :
    let cap := p / (1 - (1 - p) * α)
    (∀ t : ℕ, d t ≤ cap) ∧
    cap < 1 ∧
    (0 < p → 0 < α → cap < p / (1 - α)) := by
  intro cap
  have h1p : 0 < 1 - p := by linarith
  have h1a : 0 < 1 - α := by linarith
  have hpa_lt1 : (1 - p) * α < 1 := by nlinarith
  have hden : 0 < 1 - (1 - p) * α := by linarith
  have hcap_nonneg : 0 ≤ cap := div_nonneg hp0 hden.le
  have hcap_fix : p + (1 - p) * α * cap = cap := by
    dsimp only [cap]
    field_simp [hden.ne']
    ring
  have hall : ∀ t : ℕ, d t ≤ cap := by
    intro t
    induction t with
    | zero => rw [hd0]; exact hcap_nonneg
    | succ t ih =>
        have hmul : (1 - p) * α * d t ≤ (1 - p) * α * cap :=
          mul_le_mul_of_nonneg_left ih (mul_nonneg h1p.le hα0)
        linarith [hstep t]
  have hcap_lt1 : cap < 1 := by
    dsimp only [cap]
    rw [div_lt_one hden]
    nlinarith
  refine ⟨hall, hcap_lt1, fun hpp hαp => ?_⟩
  dsimp only [cap]
  exact div_lt_div_of_pos_left hpp h1a (by nlinarith)

/-- **Coupled Reset vs. Naive Exponential Unroll Separation:**
At `p = 1/10, ε₀ = 1/10, L = 2, T = 12`, both exponential unroll and linear union bounds exceed `1`
while the maximal-coupling reset envelope stays strictly `< 1`. -/
theorem coupled_reset_beats_exponential_unroll :
    (1 : ℝ) < (1 / 10 : ℝ) * (2 : ℝ) ^ 12 ∧
    (1 : ℝ) < (12 : ℝ) * (1 / 10 : ℝ) ∧
    couplingResetTV (1 / 10 : ℝ) 12 < 1 := by
  refine ⟨by norm_num, by norm_num, couplingResetTV_lt_one (by norm_num) 12⟩

/-- **`ε`-Crystallization Coarse-Pattern & QIF Tradeoff:**
Combining a `T`-step maximal-coupling trajectory bound `tv_traj ≤ 1 - (1 - p)^T` with an
`ε`-lumpable coarse quotient defect `tv_quot ≤ ε` bounds both macro-pattern drift and posterior
$g$-vulnerability drift. -/
theorem eps_crystallization_pattern_and_qif_tradeoff
    {p ε M_g tv_traj tv_quot pat_drift qif_drift : ℝ}
    (hp0 : 0 ≤ p) (hp1 : p ≤ 1) (hMg : 0 ≤ M_g)
    (T : ℕ)
    (htraj : tv_traj ≤ couplingResetTV p T)
    (hquot : tv_quot ≤ ε)
    (hpat : pat_drift ≤ tv_traj + tv_quot)
    (hqif : qif_drift ≤ 2 * M_g * (tv_traj + tv_quot)) :
    pat_drift ≤ couplingResetTV p T + ε ∧
    qif_drift ≤ 2 * M_g * (couplingResetTV p T + ε) ∧
    pat_drift ≤ (T : ℝ) * p + ε := by
  have hsum : tv_traj + tv_quot ≤ couplingResetTV p T + ε := add_le_add htraj hquot
  have hlin := coupling_reset_le_linear hp0 hp1 T
  refine ⟨le_trans hpat hsum,
    le_trans hqif (mul_le_mul_of_nonneg_left hsum (by linarith)),
    by linarith⟩

end StochasticCouplingReset

end

end StandaloneProofs.AutomataAndObservability.SharpEntropyContinuityAndSpeculativeDecodingCoupling
