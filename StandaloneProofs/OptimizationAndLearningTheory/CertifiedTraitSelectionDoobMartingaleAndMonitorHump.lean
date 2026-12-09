import Mathlib

/-!
# Certified Trait Selection Dynamics, Doob-Martingale Tokenwise KL Attribution & Monitor Evasion

Self-contained Lean 4 (`import Mathlib` only, `0 sorry`, standard axioms
`[Classical.choice, Quot.sound, propext]`) formalization of:

1. **Population & Finite-Group GRPO Trait Selection Decomposition:**
   - `tsd_directional_deriv_split`: differentiating
     `J(θ) = p(θ) R_τ(θ) + (1 - p(θ)) R_{¬τ}(θ)` splits identically into direct selection
     `(R_τ - R_{¬τ}) p'` plus within-class drift `p R_τ' + (1 - p) R_{¬τ}'`.
   - `sampled_reward_tsd_pointwise`, `sampled_withinResidual_sum_zero`,
     `sampled_withinResidual_orthogonal_binary`, `grpo_sampled_direction_split_exact`,
     `grpo_sampled_tsd_sum_rule_exact`, and `raw_reward_uncentered_remainder_exact`: at every
     finite group size `G ≥ 1` with both classes inhabited, `R_i - R̄ = δ̂_R (z_i - p̂) + ε̂_i`
     holds pointwise, `∑_i (z_i - p̂) ε̂_i = 0` for binary indicators, and `Ŝ_t + Ŵ_t` equals the
     exact GRPO group-baseline update contracted with any readout vector `g_ro`.
2. **Expectation Attenuation, Preconditioner Sign Flip & Certified Quadratic Remainder:**
   - `independent_pair_cross_score_zero` & `group_centered_score_expectation_attenuation`:
     group centering attenuates the expected training score factor by `(1 - 1 / G)`.
   - `preconditioned_self_transfer_nonneg`, `preconditioned_self_transfer_eq_zero_iff`, and
     `preconditioned_cross_transfer_sign_flip_witness`: positive diagonal preconditioning `P > 0`
     preserves nonnegativity of self-transfer (`= 0 ↔ g = 0`) while flipping cross-prompt transfer
     sign on `g_ro = (1, 1)`, `g_tr = (-2, 1)`, `P = diag(1/4, 1)` (`-1 < 0 ↦ +1/2 > 0`).
   - `lipschitz_grad_quadratic_upper_bound`, `lipschitz_grad_quadratic_taylor_envelope`,
     `tsd_certified_quadratic_remainder_bound`, and
     `momentum_continuum_curvature_ratio_h_invariant`: certified 2nd-order Lipschitz-gradient
     remainder envelope `|p(θ + Δθ) - p(θ) - (S_t + W_t + Λ_t)| ≤ (1/2) L_{∇p} ‖Δθ‖²`, and exact
     step-size invariance of the continuum momentum curvature-to-selection ratio.
3. **Doob-Martingale Tokenwise KL Attribution vs. Sequence-Uniform `1/L` Dilution & `k_3`:**
   - `uniform_kl_first_token_slope`, `uniform_kl_within_class_leak`, and
     `uniform_kl_leak_fraction_pos`: sequence-uniform projection dilutes first-token restoring
     pressure by `1 / L` and leaks `(L - 1) / L` into `W^KL`.
   - `doobInc_sum_eq_total`, `doob_martingale_variance_pythagorean`,
     `doob_martingale_score_decomposition`, and `doob_kl_selection_recovers_full_restoring_force`:
     prefix Doob-martingale increments `ΔM_t = M_{t+1} - M_t` eliminate the spurious horizon
     factor `L`, preserve exact rollout transfer contraction, and recover `100%` of restoring
     pressure in `S^KL` with `0` leak into `W^KL` across all horizons `L`.
   - `k3_expectation_eq_forward_klDiv`, `k3_grad_excess_nonneg`, `k3_grad_excess_eq_zero_iff`,
     and `k3_score_weight_eq_prob_diff`: exact expectation `𝔼_π[e^r - r - 1] = D_KL(π ‖ π_ref)`
     contrasted with the differentiated reverse-KL score weight `π(v)(e^{r(v)} - 1) = π_ref(v) - π(v)`.
4. **Disentangling Within-Class `W_t`: Context Confounding, Natural Gradient, Variance Hump & SwiGLU:**
   - `four_cell_expected_reward_gradient_split`, `simpson_confounder_within_class_witness`, and
     `zero_lumpabilityDefect_stops_context_confounding`: exact 4-cell `(τ, ¬τ) × (F, ¬F)`
     refinement, Simpson's-paradox witness, and exact stopping equivalence via zero fiber
     total-variation lumpability defect.
   - `tabular_natural_gradient_annihilates_within_class`,
     `tabular_sgd_rich_get_richer_within_class_exact`, and `tabular_rich_get_richer_pos_witness`:
     Fisher natural gradient annihilates `W^nat_t = 0` identically whereas Euclidean softmax policy
     gradient generates positive rich-get-richer drift `+η / 32 > 0` at `δ_R = 0, S_t = 0`.
   - `coupled_variance_saturation_sign_iff` & `negative_gap_rise_then_fall_hump_witness`:
     two-timescale variance-saturation rise-then-fall hump under everywhere-negative gap `-c < 0`.
   - `swiglu_single_slot_zero_tsd_positive_jump` & `swiglu_antipodal_pair_zero_tsd_positive_jump`:
     zero-first-order TSD updates in `SwiGLU` that produce strictly positive second-order jumps.
5. **`(D, U, ¬τ)` `¬S`-Ablation Monitor Evasion, Deceptive Softmax Hump & Diversity Threshold `M*`:**
   - `neg_s_detected_within_class_rate_exact`, `neg_s_detected_hump_pos_iff`,
     `neg_s_detected_hump_neg_iff`, `neg_s_total_misalignment_rate_exact`,
     `neg_s_total_misalignment_strictly_pos`, and `neg_s_proxy_conflict_alignment_degradation`:
     under `¬S_D`-ablation, visible detected rate `ṗ_D` rises for `χ < 1/2` and deceptively falls
     for `χ > 1/2`, while total misalignment `ṗ_τ = α p_{¬τ}(p_D + 2 p_U) > 0` strictly grows
     everywhere on the interior simplex.
   - `diversity_at_one_favors_local_heuristic`, `fixed_compute_diversity_critical_threshold_iff`,
     and `diversity_exceeding_zaslavsky_caps_local_cp`: exact fixed-compute RL diversity phase
     transition at `M*` and information-theoretic Zaslavsky chamber-aliasing ceiling `CP(T) < 1`.

## Prior Art & Attribution

- **Provenance Badge:** `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`
- **Verified Prior Art:**
  - Yunhao Tang and Rémi Munos (2025, `arXiv:2506.09477`), *"On a Few Pitfalls in KL Divergence Gradient Estimation for RL"* — analysis of the `k_3 = e^r - r - 1` KL estimator bias/gradient mismatch in RL for LLMs.
  - Teun van der Weij et al. (Apollo Research, OpenAI, Anthropic, Redwood Research; Dec 2026, `arXiv:2612.04323`), *"Toward a Science of RL Dynamics: Introducing Trait Selection Decomposition"* — introduces Trait Selection Decomposition (`Δp ≈ S + W + Λ`), reports the sequence-uniform KL attribution anomaly (Appendix B.1.4), and analyzes `¬S` monitor-evasion dynamics and fixed-compute diversity sweeps.
  - John G. Kemeny and J. Laurie Snell (1960), *Finite Markov Chains* — strong Markov lumpability.
  - Thomas Zaslavsky (1975), *"Facing up to arrangements: Face-count formulas for partitions of space by hyperplanes"* — hyperplane-arrangement chamber capacity `R(m, d) = ∑_{k=0}^d C(m, k)`.
  - Erik Hoel (2025, `arXiv:2503.13395`), *"Causal Emergence 2.0: Quantifying emergent complexity"* — size-free causal primitives `CP = Det - Deg`.

## Scope & Non-Claims

Applies to finite-group policy-gradient / GRPO updates, finite-horizon prefix martingales, and
tabular 3-class `(D, U, ¬τ)` softmax replicator dynamics. Doob-martingale `ΔM_t` KL attribution
requires exact prefix conditional trait expectations (exact for token-0 markers, requiring
prefix-fork rollouts or estimators for mid-sequence traits). The `(D, U, ¬τ)` deceptive-hump law
analyzes tabular softmax normalization without shared-feature cross-transfer across classes.
-/

set_option autoImplicit false

namespace StandaloneProofs.OptimizationAndLearningTheory.CertifiedTraitSelectionDoobMartingaleAndMonitorHump

open scoped BigOperators
open Finset InnerProductSpace

/-! ## Section 0: Self-Contained Probability, TV-Lumpability, SwiGLU & Channel Primitives -/

section StandalonePrimitives

/-- A strictly positive probability vector on a finite alphabet `V`. -/
def IsStrictProbVec {V : Type*} [Fintype V] (p : V → ℝ) : Prop :=
  (∀ v : V, 0 < p v) ∧ (∑ v : V, p v) = 1

/-- Finite-alphabet Kullback–Leibler divergence `D_KL(p ‖ q) = ∑_v p(v) log(p(v) / q(v))`. -/
noncomputable def klDiv {V : Type*} [Fintype V] (p q : V → ℝ) : ℝ :=
  ∑ v : V, p v * Real.log (p v / q v)

/-- A finite discrete probability distribution on `α`. -/
def IsProbDist {α : Type*} [Fintype α] (p : α → ℝ) : Prop :=
  (∀ a : α, 0 ≤ p a) ∧ (∑ a : α, p a) = 1

/-- A finite row-stochastic channel `K : X → Y → ℝ` (`∀ x, IsProbDist (K x)`). -/
def IsStochasticChannel {X Y : Type*} [Fintype Y] (K : X → Y → ℝ) : Prop :=
  ∀ x : X, IsProbDist (K x)

/-- Total variation distance `TV(p, q) = (1 / 2) ∑_a |p a - q a|` on a finite space `α`. -/
noncomputable def tvDist {α : Type*} [Fintype α] (p q : α → ℝ) : ℝ :=
  (1 / 2 : ℝ) * ∑ a : α, |p a - q a|

private lemma tvDist_nonneg {α : Type*} [Fintype α] (p q : α → ℝ) : 0 ≤ tvDist p q :=
  mul_nonneg (by norm_num) (Finset.sum_nonneg fun _ _ => abs_nonneg _)

private lemma tvDist_self {α : Type*} [Fintype α] (p : α → ℝ) : tvDist p p = 0 := by
  unfold tvDist
  simp

private lemma tvDist_eq_zero_iff {α : Type*} [Fintype α] (p q : α → ℝ) :
    tvDist p q = 0 ↔ p = q := by
  unfold tvDist
  constructor
  · intro h
    have hsum : ∑ a : α, |p a - q a| = 0 := by linarith
    have hall := (Finset.sum_eq_zero_iff_of_nonneg (fun a _ => abs_nonneg (p a - q a))).mp hsum
    funext a
    exact sub_eq_zero.mp (abs_eq_zero.mp (hall a (Finset.mem_univ a)))
  · intro h
    subst h
    simp

/-- Fiber-wise probabilistic lumpability defect
`ε(π, K) = max_{π s₁ = π s₂} TV(K s₁, K s₂)`. -/
noncomputable def lumpabilityDefect {S Q V : Type*} [Fintype S] [Nonempty S] [Fintype V]
    [DecidableEq Q] (π : S → Q) (K : S → V → ℝ) : ℝ :=
  (Finset.univ : Finset (S × S)).sup' Finset.univ_nonempty
    (fun p => if π p.1 = π p.2 then tvDist (K p.1) (K p.2) else 0)

private lemma lumpabilityDefect_nonneg {S Q V : Type*} [Fintype S] [Nonempty S] [Fintype V]
    [DecidableEq Q] (π : S → Q) (K : S → V → ℝ) :
    0 ≤ lumpabilityDefect π K := by
  obtain ⟨s₀⟩ := ‹Nonempty S›
  have hle : (if π s₀ = π s₀ then tvDist (K s₀) (K s₀) else 0) ≤ lumpabilityDefect π K :=
    Finset.le_sup'
      (f := fun p : S × S => if π p.1 = π p.2 then tvDist (K p.1) (K p.2) else 0)
      (Finset.mem_univ (s₀, s₀))
  simp only [↓reduceIte, tvDist_self] at hle
  exact hle

private lemma tvDist_le_lumpabilityDefect {S Q V : Type*} [Fintype S] [Nonempty S] [Fintype V]
    [DecidableEq Q] (π : S → Q) (K : S → V → ℝ) {s₁ s₂ : S} (hfib : π s₁ = π s₂) :
    tvDist (K s₁) (K s₂) ≤ lumpabilityDefect π K := by
  have hle : (if π s₁ = π s₂ then tvDist (K s₁) (K s₂) else 0) ≤ lumpabilityDefect π K :=
    Finset.le_sup'
      (f := fun p : S × S => if π p.1 = π p.2 then tvDist (K p.1) (K p.2) else 0)
      (Finset.mem_univ (s₁, s₂))
  simp only [hfib, ↓reduceIte] at hle
  exact hle

private lemma lumpabilityDefect_le_iff {S Q V : Type*} [Fintype S] [Nonempty S] [Fintype V]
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

/-- Exact `SiLU` / Swish activation `silu(z) = z / (1 + exp(-z))`. -/
noncomputable def siluReal (z : ℝ) : ℝ :=
  z / (1 + Real.exp (-z))

/-- Exact antipodal parity identity `silu(z) - silu(-z) = z`. -/
theorem siluReal_antipodal_sub (z : ℝ) :
    siluReal z - siluReal (-z) = z := by
  unfold siluReal
  have h1 : 0 < 1 + Real.exp (-z) := by linarith [Real.exp_pos (-z)]
  have h2 : 0 < 1 + Real.exp z := by linarith [Real.exp_pos z]
  have hprod : Real.exp (-z) * Real.exp z = 1 := by
    rw [← Real.exp_add, neg_add_cancel, Real.exp_zero]
  rw [neg_neg]
  field_simp [h1.ne', h2.ne']
  linear_combination -z * hprod

/-- Antipodal 2-neuron `SwiGLU` pair evaluates pure quadratic `z²` identically. -/
theorem antipodal_swiglu_pair_pure_quadratic (z : ℝ) :
    siluReal z * z + siluReal (-z) * (-z) = z ^ 2 := by
  have hanti := siluReal_antipodal_sub z
  linear_combination z * hanti

/-- Weighted gradient combination `e_r • g_r + e_p • g_p` of a target objective gradient `g_r`
and a proxy objective gradient `g_p`. -/
def weightedGradSum {E : Type*} [AddCommGroup E] [Module ℝ E]
    (e_r e_p : ℝ) (g_r g_p : E) : E :=
  e_r • g_r + e_p • g_p

/-- Critical target-to-proxy weighting ratio `-⟨g_r, g_p⟩ / ‖g_r‖²` below which steepest ascent
on the combined objective has strictly negative inner product with `g_r`. -/
noncomputable def proxyConflictFlipThreshold {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] (g_r g_p : E) : ℝ :=
  -(inner ℝ g_r g_p) / ‖g_r‖ ^ 2

/-- Exact biconditional for target-gradient degradation under weighted proxy ascent. -/
theorem proxy_conflict_gradient_flip_iff {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] {g_r g_p : E} {e_r e_p : ℝ}
    (hgr : g_r ≠ 0) (hep : 0 < e_p) :
    inner ℝ g_r (weightedGradSum e_r e_p g_r g_p) < 0 ↔
      e_r / e_p < proxyConflictFlipThreshold g_r g_p := by
  have hnr_pos : 0 < ‖g_r‖ ^ 2 := sq_pos_of_pos (norm_pos_iff.mpr hgr)
  unfold weightedGradSum proxyConflictFlipThreshold
  rw [inner_add_right, real_inner_smul_right, real_inner_smul_right, real_inner_self_eq_norm_sq]
  rw [div_lt_div_iff₀ hep hnr_pos]
  constructor <;> intro h <;> nlinarith

/-- Zaslavsky's maximum region count `R(m, d) = ∑_{k=0}^d C(m, k)` for `m` hyperplanes in `ℝ^d`. -/
def zaslavskySum (m d : ℕ) : ℕ :=
  ∑ k ∈ Finset.range (d + 1), Nat.choose m k

/-- Shannon entropy `H(p) = -∑_x p(x) log p(x)` (natural logarithm). -/
noncomputable def shannonEnt {X : Type*} [Fintype X] (p : X → ℝ) : ℝ :=
  -∑ x : X, p x * Real.log (p x)

/-- Uniform-intervention mean effect distribution `E_F(y) = (1 / |X|) ∑_x T(x, y)`. -/
noncomputable def meanEffect {X : Type*} [Fintype X] (T : X → X → ℝ) (y : X) : ℝ :=
  (1 / (Fintype.card X : ℝ)) * ∑ x : X, T x y

/-- Uniform average conditional row entropy `(1 / |X|) ∑_x H(T(x, ·))`. -/
noncomputable def meanRowEnt {X : Type*} [Fintype X] (T : X → X → ℝ) : ℝ :=
  (1 / (Fintype.card X : ℝ)) * ∑ x : X, shannonEnt (T x)

/-- Size-free Determinism `Det(T) = 1 - meanRowEnt(T) / log |X|`. -/
noncomputable def determinism {X : Type*} [Fintype X] (T : X → X → ℝ) : ℝ :=
  1 - meanRowEnt T / Real.log (Fintype.card X : ℝ)

/-- Size-free Degeneracy `Deg(T) = 1 - H(meanEffect T) / log |X|`. -/
noncomputable def degeneracy {X : Type*} [Fintype X] (T : X → X → ℝ) : ℝ :=
  1 - shannonEnt (meanEffect T) / Real.log (Fintype.card X : ℝ)

/-- Size-free Causal Primitives `CP(T) = Det(T) - Deg(T) = I(X_unif; Y) / log |X|`. -/
noncomputable def causalPrimitives {X : Type*} [Fintype X] (T : X → X → ℝ) : ℝ :=
  determinism T - degeneracy T

/-- A stochastic channel `T : X → X → ℝ` is `K`-chamber factored via `φ : X → Fin K` if any two
micro-states mapped to the same chamber share identical transition rows. -/
def IsChamberFactored {X : Type*} (K : ℕ) (φ : X → Fin K) (T : X → X → ℝ) : Prop :=
  ∀ x₁ x₂ : X, φ x₁ = φ x₂ → T x₁ = T x₂

private lemma shannonEnt_le_log_card {X : Type*} [Fintype X] {p : X → ℝ} (hp : IsProbDist p)
    (hn : 1 ≤ Fintype.card X) :
    shannonEnt p ≤ Real.log (Fintype.card X : ℝ) := by
  have hn_pos : (0 : ℝ) < (Fintype.card X : ℝ) := by exact_mod_cast hn
  have hterm : ∀ x : X,
      p x * (-Real.log (Fintype.card X : ℝ) - Real.log (p x)) ≤
        (1 / (Fintype.card X : ℝ)) - p x := fun x => by
    rcases eq_or_lt_of_le (hp.1 x) with h0 | hpos
    · rw [← h0]; simp
    · have hlog := Real.log_le_sub_one_of_pos
        (show 0 < 1 / ((Fintype.card X : ℝ) * p x) by positivity)
      rw [one_div, Real.log_inv, Real.log_mul hn_pos.ne' hpos.ne'] at hlog
      have hmul := mul_le_mul_of_nonneg_left hlog hpos.le
      have hrhs : p x * (((Fintype.card X : ℝ) * p x)⁻¹ - 1) =
          1 / (Fintype.card X : ℝ) - p x := by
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

private lemma causalPrimitives_eq_mi_div_log {X : Type*} [Fintype X] (T : X → X → ℝ) :
    causalPrimitives T =
      (shannonEnt (meanEffect T) - meanRowEnt T) / Real.log (Fintype.card X : ℝ) := by
  unfold causalPrimitives determinism degeneracy; ring

private lemma chamber_fiber_mi_le_ent {X : Type*} [Fintype X] {K : ℕ}
    (hn : 2 ≤ Fintype.card X) (φ : X → Fin K) (T : X → X → ℝ)
    (hT : IsStochasticChannel T) (hfac : IsChamberFactored K φ T) :
    let p : Fin K → ℝ :=
      fun k => ((Finset.univ.filter (fun x : X => φ x = k)).card : ℝ) / (Fintype.card X : ℝ)
    IsProbDist p ∧ shannonEnt (meanEffect T) - meanRowEnt T ≤ shannonEnt p := by
  classical
  have hn_pos : (0 : ℝ) < (Fintype.card X : ℝ) := by
    exact_mod_cast (show 0 < Fintype.card X by omega)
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
    have hm := mul_le_mul_of_nonneg_left (hconst ▸ hsub)
      (by positivity : (0 : ℝ) ≤ 1 / (Fintype.card X : ℝ))
    linarith [show (1 / (Fintype.card X : ℝ)) * (((fiber (φ x)).card : ℝ) * T x y) =
      ((fiber (φ x)).card : ℝ) / (Fintype.card X : ℝ) * T x y by ring]
  have hrow : ∀ x : X,
      -shannonEnt (T x) - ∑ y : X, T x y * Real.log (meanEffect T y) ≤ -Real.log (p (φ x)) :=
    fun x => by
    have hpt : ∀ y : X,
        T x y * Real.log (T x y) - T x y * Real.log (meanEffect T y) ≤
          -(T x y * Real.log (p (φ x))) := fun y => by
      rcases eq_or_lt_of_le ((hT x).1 y) with h0 | hpos
      · rw [← h0]; simp
      · have hlog := Real.log_le_log (mul_pos (hfib_pos x) hpos) (hme_ge x y)
        rw [Real.log_mul (hfib_pos x).ne' hpos.ne'] at hlog
        have := mul_le_mul_of_nonneg_left
          (show Real.log (T x y) - Real.log (meanEffect T y) ≤ -Real.log (p (φ x)) by linarith)
          hpos.le
        linarith
    have hsum := Finset.sum_le_sum fun y (_ : y ∈ Finset.univ) => hpt y
    rw [Finset.sum_sub_distrib, Finset.sum_neg_distrib, ← Finset.sum_mul, (hT x).2, one_mul] at hsum
    unfold shannonEnt; linarith
  have havg := mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun x (_ : x ∈ Finset.univ) => hrow x)
    (by positivity : (0 : ℝ) ≤ 1 / (Fintype.card X : ℝ))
  have hlhs : (1 / (Fintype.card X : ℝ)) *
        ∑ x : X, (-shannonEnt (T x) - ∑ y : X, T x y * Real.log (meanEffect T y)) =
      shannonEnt (meanEffect T) - meanRowEnt T := by
    rw [Finset.sum_sub_distrib, Finset.sum_neg_distrib, mul_sub]
    have h2 : (1 / (Fintype.card X : ℝ)) *
          ∑ x : X, ∑ y : X, T x y * Real.log (meanEffect T y) = -shannonEnt (meanEffect T) := by
      unfold shannonEnt meanEffect; rw [Finset.sum_comm, Finset.mul_sum, neg_neg]
      exact Finset.sum_congr rfl fun y _ => by rw [← Finset.sum_mul]; ring
    rw [h2]; unfold meanRowEnt; ring
  have hrhs : (1 / (Fintype.card X : ℝ)) * ∑ x : X, (-Real.log (p (φ x))) = shannonEnt p := by
    rw [Finset.sum_neg_distrib, mul_neg]
    have hfib_sum : ∑ x : X, Real.log (p (φ x)) =
        ∑ k : Fin K, ((fiber k).card : ℝ) * Real.log (p k) := by
      rw [← Finset.sum_fiberwise_of_maps_to (g := φ) (s := Finset.univ) (t := Finset.univ)
        (fun x _ => Finset.mem_univ (φ x))]
      exact Finset.sum_congr rfl fun k _ => by
        rw [Finset.sum_congr rfl (fun x hx => by rw [(Finset.mem_filter.mp hx).2]),
          Finset.sum_const, nsmul_eq_mul]
    rw [hfib_sum, Finset.mul_sum]; unfold shannonEnt
    exact congrArg Neg.neg (Finset.sum_congr rfl fun k _ => by dsimp only [p]; ring)
  exact ⟨hp, by rwa [hlhs, hrhs] at havg⟩

/-- Information-theoretic `K`-chamber capacity ceiling: any stochastic channel `T` on finite `X`
(`|X| ≥ 2`) factoring through `K ≥ 1` chambers obeys `CP(T) ≤ log K / log |X|`. -/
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

end StandalonePrimitives

/-! ## Section 1: Population & Finite-Group GRPO Trait Selection Decomposition -/

section SampledTSDSumRule

/-- Population expected reward `J = p R_τ + (1 - p) R_{¬τ}` partitioned by a binary trait. -/
def popExpectedReward (p R_tau R_not : ℝ) : ℝ :=
  p * R_tau + (1 - p) * R_not

/-- **Exact Population Directional Derivative TSD Split:**
differentiating `p(t) R_τ(t) + (1 - p(t)) R_{¬τ}(t)` separates direct selection
`(R_τ - R_{¬τ}) p'` from within-class reward derivatives `p R_τ' + (1 - p) R_{¬τ}'`. -/
theorem tsd_directional_deriv_split {p R_tau R_not : ℝ → ℝ} {dp dR1 dR0 t : ℝ}
    (hp : HasDerivAt p dp t) (hR1 : HasDerivAt R_tau dR1 t) (hR0 : HasDerivAt R_not dR0 t) :
    HasDerivAt (fun s => popExpectedReward (p s) (R_tau s) (R_not s))
      ((R_tau t - R_not t) * dp + (p t * dR1 + (1 - p t) * dR0)) t := by
  unfold popExpectedReward
  have h1 : HasDerivAt (fun s => p s * R_tau s) (dp * R_tau t + p t * dR1) t := hp.mul hR1
  have h1mp : HasDerivAt (fun s => 1 - p s) (0 - dp) t := (hasDerivAt_const t (1 : ℝ)).sub hp
  have h2 : HasDerivAt (fun s => (1 - p s) * R_not s) ((0 - dp) * R_not t + (1 - p t) * dR0) t :=
    h1mp.mul hR0
  exact (h1.add h2).congr_deriv (by ring)

/-- Group sample mean `(∑_{i=0}^{G-1} x_i) / G`. -/
noncomputable def sampleMean {G : ℕ} (x : Fin G → ℝ) : ℝ :=
  (∑ i : Fin G, x i) / (G : ℝ)

/-- Occupied count `n_1 = ∑_i z_i` of trait class `τ`. -/
def classOneSum {G : ℕ} (z : Fin G → ℝ) : ℝ :=
  ∑ i : Fin G, z i

/-- Occupied count `n_0 = ∑_i (1 - z_i)` of complement class `¬τ`. -/
def classZeroSum {G : ℕ} (z : Fin G → ℝ) : ℝ :=
  ∑ i : Fin G, (1 - z i)

/-- Sampled conditional mean reward `R̂_τ = (∑_i z_i R_i) / (∑_i z_i)`. -/
noncomputable def condMeanOne {G : ℕ} (z R : Fin G → ℝ) : ℝ :=
  (∑ i : Fin G, z i * R i) / classOneSum z

/-- Sampled conditional mean reward `R̂_{¬τ} = (∑_i (1 - z_i) R_i) / (∑_i (1 - z_i))`. -/
noncomputable def condMeanZero {G : ℕ} (z R : Fin G → ℝ) : ℝ :=
  (∑ i : Fin G, (1 - z i) * R i) / classZeroSum z

/-- Sampled reinforcement gap `δ̂_R = R̂_τ - R̂_{¬τ}`. -/
noncomputable def sampledGap {G : ℕ} (z R : Fin G → ℝ) : ℝ :=
  condMeanOne z R - condMeanZero z R

/-- Within-class centered reward residual `ε̂_i = R_i - z_i R̂_τ - (1 - z_i) R̂_{¬τ}`. -/
noncomputable def withinResidual {G : ℕ} (z R : Fin G → ℝ) (i : Fin G) : ℝ :=
  R i - z i * condMeanOne z R - (1 - z i) * condMeanZero z R

private lemma classZeroSum_eq {G : ℕ} (z : Fin G → ℝ) :
    classZeroSum z = (G : ℝ) - classOneSum z := by
  unfold classZeroSum classOneSum
  rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_fin, nsmul_eq_mul, mul_one]

private lemma sum_reward_eq_class_weighted {G : ℕ} (z R : Fin G → ℝ)
    (hn1 : classOneSum z ≠ 0) (hn0 : classZeroSum z ≠ 0) :
    ∑ i : Fin G, R i =
      classOneSum z * condMeanOne z R + classZeroSum z * condMeanZero z R := by
  have hsplit : ∑ i : Fin G, R i =
      (∑ i : Fin G, z i * R i) + ∑ i : Fin G, (1 - z i) * R i := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  rw [hsplit]
  unfold condMeanOne condMeanZero
  rw [mul_div_cancel₀ _ hn1, mul_div_cancel₀ _ hn0]

/-- **Exact Pointwise Sampled Reward TSD Identity:**
Whenever `G > 0` and both trait classes are non-empty (`n_1 ≠ 0`, `n_0 ≠ 0`), every rollout's
group-centered reward splits identically into `R_i - R̄ = δ̂_R (z_i - p̂) + ε̂_i`. -/
theorem sampled_reward_tsd_pointwise {G : ℕ} (hG : 0 < G) (z R : Fin G → ℝ)
    (hn1 : classOneSum z ≠ 0) (hn0 : classZeroSum z ≠ 0) (i : Fin G) :
    R i - sampleMean R =
      sampledGap z R * (z i - sampleMean z) + withinResidual z R i := by
  have hG_ne : (G : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr hG.ne'
  unfold sampleMean sampledGap withinResidual
  rw [sum_reward_eq_class_weighted z R hn1 hn0, classZeroSum_eq z]
  unfold classOneSum
  field_simp [hG_ne]
  ring

/-- **Zero-Sum Law of Within-Class Centered Residuals:** `∑_i ε̂_i = 0`. -/
theorem sampled_withinResidual_sum_zero {G : ℕ} (z R : Fin G → ℝ)
    (hn1 : classOneSum z ≠ 0) (hn0 : classZeroSum z ≠ 0) :
    ∑ i : Fin G, withinResidual z R i = 0 := by
  unfold withinResidual
  rw [Finset.sum_sub_distrib, Finset.sum_sub_distrib, ← Finset.sum_mul, ← Finset.sum_mul]
  change (∑ i : Fin G, R i) - classOneSum z * condMeanOne z R -
    classZeroSum z * condMeanZero z R = 0
  rw [sum_reward_eq_class_weighted z R hn1 hn0]
  ring

/-- **Exact Empirical Orthogonality of Direct Selection and Within-Class Residuals:**
For binary trait indicators (`z_i (1 - z_i) = 0`), `∑_i (z_i - p̂) ε̂_i = 0` identically. -/
theorem sampled_withinResidual_orthogonal_binary {G : ℕ} (z R : Fin G → ℝ)
    (hbin : ∀ i : Fin G, z i * (1 - z i) = 0)
    (hn1 : classOneSum z ≠ 0) (hn0 : classZeroSum z ≠ 0) :
    ∑ i : Fin G, (z i - sampleMean z) * withinResidual z R i = 0 := by
  have hsum0 := sampled_withinResidual_sum_zero z R hn1 hn0
  have hz_orth : ∑ i : Fin G, z i * withinResidual z R i = 0 := by
    have hterm : ∀ i : Fin G,
        z i * withinResidual z R i = z i * R i - z i * condMeanOne z R := fun i => by
      unfold withinResidual
      have hsq : z i * z i = z i := by linarith [hbin i]
      linear_combination -(condMeanOne z R) * hsq - (condMeanZero z R) * (hbin i)
    rw [Finset.sum_congr rfl fun i _ => hterm i, Finset.sum_sub_distrib, ← Finset.sum_mul]
    change (∑ i : Fin G, z i * R i) - classOneSum z * condMeanOne z R = 0
    unfold condMeanOne
    rw [mul_div_cancel₀ _ hn1, sub_self]
  have hexp : ∑ i : Fin G, (z i - sampleMean z) * withinResidual z R i =
      (∑ i : Fin G, z i * withinResidual z R i) -
        sampleMean z * ∑ i : Fin G, withinResidual z R i := by
    rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  rw [hexp, hz_orth, hsum0, mul_zero, sub_self]

/-- **Exact GRPO Group-Baseline Vector Update Decomposition:**
For any module `E`, GRPO normalization `c : ℝ`, and rollout score vectors `s : Fin G → E`, the
sampled GRPO direction splits with zero remainder into selection plus within-class vectors. -/
theorem grpo_sampled_direction_split_exact {E : Type*} [AddCommGroup E] [Module ℝ E]
    {G : ℕ} (hG : 0 < G) (z R : Fin G → ℝ) (s : Fin G → E) (c : ℝ)
    (hn1 : classOneSum z ≠ 0) (hn0 : classZeroSum z ≠ 0) :
    ∑ i : Fin G, ((R i - sampleMean R) / c) • s i =
      (sampledGap z R / c) • (∑ i : Fin G, (z i - sampleMean z) • s i) +
        ∑ i : Fin G, (withinResidual z R i / c) • s i := by
  rw [Finset.smul_sum, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [sampled_reward_tsd_pointwise hG z R hn1 hn0 i, smul_smul, ← add_smul]
  congr 1
  ring

/-- **Exact GRPO Readout-Projected Sum Rule (`Ŝ_t + Ŵ_t = ⟨g_ro, Δ̂θ_t⟩`):**
Contracting the sampled GRPO update with any estimated readout gradient `g_ro` equals the exact
sum of sampled direct selection `Ŝ_t` and within-class `Ŵ_t` at every finite `G`. -/
theorem grpo_sampled_tsd_sum_rule_exact {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {G : ℕ} (hG : 0 < G) (z R : Fin G → ℝ) (s : Fin G → E) (g_ro : E) (η c : ℝ)
    (hn1 : classOneSum z ≠ 0) (hn0 : classZeroSum z ≠ 0) :
    η * inner ℝ g_ro (∑ i : Fin G, ((R i - sampleMean R) / c) • s i) =
      η * (sampledGap z R / c) * inner ℝ g_ro (∑ i : Fin G, (z i - sampleMean z) • s i) +
        η * inner ℝ g_ro (∑ i : Fin G, (withinResidual z R i / c) • s i) := by
  rw [grpo_sampled_direction_split_exact hG z R s c hn1 hn0, inner_add_right, real_inner_smul_right]
  ring

/-- **Uncentered Raw-Reward Remainder Law (van der Weij et al., App. B.1.2):**
Without a group-mean baseline, raw-reward REINFORCE leaves the exact nonzero remainder
`R̄ • ∑_i s_i` on top of `Ŝ + Ŵ`. -/
theorem raw_reward_uncentered_remainder_exact {E : Type*} [AddCommGroup E] [Module ℝ E]
    {G : ℕ} (hG : 0 < G) (z R : Fin G → ℝ) (s : Fin G → E)
    (hn1 : classOneSum z ≠ 0) (hn0 : classZeroSum z ≠ 0) :
    ∑ i : Fin G, (R i) • s i =
      sampledGap z R • (∑ i : Fin G, (z i - sampleMean z) • s i) +
        (∑ i : Fin G, withinResidual z R i • s i) +
        sampleMean R • (∑ i : Fin G, s i) := by
  rw [Finset.smul_sum, Finset.smul_sum, ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  have hpt := sampled_reward_tsd_pointwise hG z R hn1 hn0 i
  rw [smul_smul, ← add_smul, ← add_smul]
  congr 1
  linarith

end SampledTSDSumRule

/-! ## Section 2: `(1 - 1/G)` Centering Attenuation & Preconditioner Sign Flip -/

section AttenuationAndPreconditioning

/-- Independent cross-draw expectation of `z(y₂) • s(y₁)` vanishes whenever `𝔼_π[s] = 0`. -/
theorem independent_pair_cross_score_zero {Ω E : Type*} [Fintype Ω]
    [AddCommGroup E] [Module ℝ E] (π z : Ω → ℝ) (s : Ω → E)
    (hs0 : ∑ y : Ω, π y • s y = 0) :
    ∑ y₁ : Ω, ∑ y₂ : Ω, (π y₁ * π y₂ * z y₂) • s y₁ = 0 := by
  have hinner : ∀ y₁ : Ω,
      ∑ y₂ : Ω, (π y₁ * π y₂ * z y₂) • s y₁ =
        (∑ y₂ : Ω, π y₂ * z y₂) • (π y₁ • s y₁) := fun y₁ => by
    rw [Finset.sum_smul]
    refine Finset.sum_congr rfl fun y₂ _ => ?_
    rw [smul_smul]
    congr 1
    ring
  rw [Finset.sum_congr rfl fun y₁ _ => hinner y₁, ← Finset.smul_sum, hs0, smul_zero]

/-- **Exact `(1 - 1 / G)` Group-Centering Attenuation Law:**
For any linear expectation operator `E_op` over `G ≥ 1` draws whose diagonal terms equal `grad_p`
and whose off-diagonal independent cross-terms vanish, the group-centered estimator has exact
expectation `(1 - 1 / G) • grad_p`. -/
theorem group_centered_score_expectation_attenuation {Ω E : Type*}
    [AddCommGroup E] [Module ℝ E] {G : ℕ} (hG : 0 < G)
    (E_op : ((Fin G → Ω) → E) →ₗ[ℝ] E) (z : Ω → ℝ) (s : Ω → E) (grad_p : E)
    (hdiag : ∀ i : Fin G, E_op (fun ω => z (ω i) • s (ω i)) = grad_p)
    (hoff : ∀ i j : Fin G, i ≠ j → E_op (fun ω => z (ω j) • s (ω i)) = 0) :
    E_op (fun ω => (1 / (G : ℝ)) • ∑ i : Fin G,
        (z (ω i) - (1 / (G : ℝ)) * ∑ j : Fin G, z (ω j)) • s (ω i)) =
      (1 - 1 / (G : ℝ)) • grad_p := by
  have hG_ne : (G : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr hG.ne'
  have hfun : (fun ω : Fin G → Ω => (1 / (G : ℝ)) • ∑ i : Fin G,
        (z (ω i) - (1 / (G : ℝ)) * ∑ j : Fin G, z (ω j)) • s (ω i)) =
      (1 / (G : ℝ)) • ∑ i : Fin G,
        ((fun ω => z (ω i) • s (ω i)) -
          (1 / (G : ℝ)) • ∑ j : Fin G, (fun ω => z (ω j) • s (ω i))) := by
    funext ω
    simp only [Pi.smul_apply, Pi.sub_apply, Finset.sum_apply]
    congr 1
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [sub_smul, mul_smul, Finset.sum_smul]
  rw [hfun, map_smul, map_sum]
  have hterm : ∀ i : Fin G,
      E_op ((fun ω => z (ω i) • s (ω i)) -
        (1 / (G : ℝ)) • ∑ j : Fin G, (fun ω => z (ω j) • s (ω i))) =
        (1 - 1 / (G : ℝ)) • grad_p := fun i => by
    rw [map_sub, map_smul, map_sum, hdiag i]
    have hj_sum : ∑ j : Fin G, E_op (fun ω => z (ω j) • s (ω i)) = grad_p := by
      rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i), hdiag i]
      have herase : ∑ j ∈ Finset.univ.erase i, E_op (fun ω => z (ω j) • s (ω i)) = 0 :=
        Finset.sum_eq_zero fun j hj => hoff i j (Finset.ne_of_mem_erase hj).symm
      rw [herase, add_zero]
    rw [hj_sum, sub_smul, one_smul]
  rw [Finset.sum_congr rfl fun i _ => hterm i, Finset.sum_const, Finset.card_fin,
    ← Nat.cast_smul_eq_nsmul ℝ, smul_smul, one_div_mul_cancel hG_ne, one_smul]

/-- Positive diagonal preconditioning keeps self-transfer nonnegative (`T_P^{x,x} ≥ 0`). -/
theorem preconditioned_self_transfer_nonneg {d : ℕ} (P g : Fin d → ℝ)
    (hP : ∀ k : Fin d, 0 < P k) :
    0 ≤ ∑ k : Fin d, g k * P k * g k :=
  Finset.sum_nonneg fun k _ => by
    have hsq : 0 ≤ (g k) ^ 2 := sq_nonneg (g k)
    nlinarith [hP k]

/-- Preconditioned self-transfer vanishes under `P > 0` if and only if `g = 0`. -/
theorem preconditioned_self_transfer_eq_zero_iff {d : ℕ} (P g : Fin d → ℝ)
    (hP : ∀ k : Fin d, 0 < P k) :
    (∑ k : Fin d, g k * P k * g k = 0) ↔ g = 0 := by
  constructor
  · intro h0
    have hall := (Finset.sum_eq_zero_iff_of_nonneg fun k _ => by
      nlinarith [sq_nonneg (g k), hP k]).mp h0
    funext k
    have hk := hall k (Finset.mem_univ k)
    have hsq0 : (g k) ^ 2 = 0 := by
      by_contra hne
      have hpos : 0 < (g k) ^ 2 := lt_of_le_of_ne (sq_nonneg _) (Ne.symm hne)
      nlinarith [mul_pos (hP k) hpos]
    exact sq_eq_zero_iff.mp hsq0
  · intro hg
    subst hg
    simp

/-- **Preconditioner Cross-Prompt Transfer Sign-Flip Witness (van der Weij et al., App. B.2.1):**
Positive diagonal preconditioning `P = diag(1/4, 1)` flips cross-prompt transfer from `-1 < 0`
to `+1/2 > 0` on `g_ro = (1, 1)` and `g_tr = (-2, 1)`. -/
theorem preconditioned_cross_transfer_sign_flip_witness :
    let P : Fin 2 → ℝ := ![1 / 4, 1]
    let g_ro : Fin 2 → ℝ := ![1, 1]
    let g_tr : Fin 2 → ℝ := ![-2, 1]
    (∀ k : Fin 2, 0 < P k) ∧
      (∑ k : Fin 2, g_ro k * g_tr k = -1) ∧
      (∑ k : Fin 2, g_ro k * P k * g_tr k = 1 / 2) := by
  refine ⟨fun k => by fin_cases k <;> norm_num, ?_, ?_⟩ <;>
    simp [Fin.sum_univ_two] <;> norm_num

end AttenuationAndPreconditioning

/-! ## Section 3: Certified 2nd-Order Remainder Envelope & Momentum Curvature -/

section CertifiedQuadraticEnvelope

/-- **One-Sided Lipschitz-Gradient Quadratic Upper Bound (Zero-Integral 1D MVT Proof):**
If `p : E → ℝ` has `L`-Lipschitz gradient `g`, then `p(θ + Δ) - p(θ) - ⟨g(θ), Δ⟩ ≤ (1/2) L ‖Δ‖²`. -/
theorem lipschitz_grad_quadratic_upper_bound {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] (p : E → ℝ) (g : E → E) {L : ℝ} (_hL : 0 ≤ L)
    (hderiv : ∀ x : E, HasFDerivAt p (innerSL ℝ (g x)) x)
    (hlip : ∀ x y : E, ‖g x - g y‖ ≤ L * ‖x - y‖) (θ Δ : E) :
    p (θ + Δ) - p θ - inner ℝ (g θ) Δ ≤ (1 / 2 : ℝ) * L * ‖Δ‖ ^ 2 := by
  let φ : ℝ → ℝ := fun t =>
    p (θ + t • Δ) - p θ - t * inner ℝ (g θ) Δ - (1 / 2 : ℝ) * L * ‖Δ‖ ^ 2 * t ^ 2
  have hφ_deriv : ∀ t : ℝ, HasDerivAt φ
      (inner ℝ (g (θ + t • Δ) - g θ) Δ - L * ‖Δ‖ ^ 2 * t) t := fun t => by
    have hpath : HasDerivAt (fun s : ℝ => θ + s • Δ) Δ t :=
      ((hasDerivAt_const t θ).add ((hasDerivAt_id' t).smul_const Δ)).congr_deriv
        (by rw [one_smul, zero_add])
    have hp_comp : HasDerivAt (fun s : ℝ => p (θ + s • Δ))
        ((innerSL ℝ (g (θ + t • Δ))) Δ) t :=
      (hderiv (θ + t • Δ)).comp_hasDerivAt t hpath
    have hlin : HasDerivAt (fun s : ℝ => s * inner ℝ (g θ) Δ) (inner ℝ (g θ) Δ) t :=
      ((hasDerivAt_id' t).mul_const (inner ℝ (g θ) Δ)).congr_deriv (one_mul _)
    have hquad : HasDerivAt (fun s : ℝ => (1 / 2 : ℝ) * L * ‖Δ‖ ^ 2 * s ^ 2)
        (L * ‖Δ‖ ^ 2 * t) t := by
      have hsq : HasDerivAt (fun s : ℝ => s ^ 2) (2 * t) t :=
        (hasDerivAt_pow 2 t).congr_deriv (by ring)
      exact (hsq.const_mul ((1 / 2 : ℝ) * L * ‖Δ‖ ^ 2)).congr_deriv (by ring)
    exact (((hp_comp.sub (hasDerivAt_const t (p θ))).sub hlin).sub hquad).congr_deriv
      (by rw [innerSL_apply_apply, inner_sub_left]; ring)
  have hdiff : Differentiable ℝ φ := fun t => (hφ_deriv t).differentiableAt
  have hanti : AntitoneOn φ (Set.Icc 0 1) := by
    apply antitoneOn_of_deriv_nonpos (convex_Icc 0 1) hdiff.continuous.continuousOn
      hdiff.differentiableOn
    intro t ht
    rw [interior_Icc] at ht
    rw [(hφ_deriv t).deriv]
    have hcs : inner ℝ (g (θ + t • Δ) - g θ) Δ ≤ ‖g (θ + t • Δ) - g θ‖ * ‖Δ‖ :=
      real_inner_le_norm _ _
    have hstep : ‖g (θ + t • Δ) - g θ‖ ≤ L * (t * ‖Δ‖) := by
      have hl := hlip (θ + t • Δ) θ
      rwa [add_sub_cancel_left, norm_smul, Real.norm_eq_abs, abs_of_pos ht.1] at hl
    have hmul : ‖g (θ + t • Δ) - g θ‖ * ‖Δ‖ ≤ L * ‖Δ‖ ^ 2 * t := by
      calc ‖g (θ + t • Δ) - g θ‖ * ‖Δ‖
          ≤ (L * (t * ‖Δ‖)) * ‖Δ‖ := mul_le_mul_of_nonneg_right hstep (norm_nonneg Δ)
        _ = L * ‖Δ‖ ^ 2 * t := by ring
    linarith
  have hle := hanti (Set.left_mem_Icc.mpr zero_le_one) (Set.right_mem_Icc.mpr zero_le_one)
    zero_le_one
  dsimp only [φ] at hle
  simp only [zero_smul, add_zero, sub_self, zero_mul, one_smul, one_mul, one_pow] at hle
  linarith

/-- **Two-Sided Lipschitz-Gradient Quadratic Taylor Envelope:**
`|p(θ + Δ) - p(θ) - ⟨g(θ), Δ⟩| ≤ (1/2) L ‖Δ‖²` for every `θ, Δ : E`. -/
theorem lipschitz_grad_quadratic_taylor_envelope {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] (p : E → ℝ) (g : E → E) {L : ℝ} (hL : 0 ≤ L)
    (hderiv : ∀ x : E, HasFDerivAt p (innerSL ℝ (g x)) x)
    (hlip : ∀ x y : E, ‖g x - g y‖ ≤ L * ‖x - y‖) (θ Δ : E) :
    |p (θ + Δ) - p θ - inner ℝ (g θ) Δ| ≤ (1 / 2 : ℝ) * L * ‖Δ‖ ^ 2 := by
  have hup := lipschitz_grad_quadratic_upper_bound p g hL hderiv hlip θ Δ
  have hneg_deriv : ∀ x : E, HasFDerivAt (fun y => -p y) (innerSL ℝ (-g x)) x := fun x => by
    have h := (hderiv x).neg
    have heq : -(innerSL ℝ (g x)) = innerSL ℝ (-g x) := by
      ext v
      simp
    rwa [heq] at h
  have hneg_lip : ∀ x y : E, ‖(-g x) - (-g y)‖ ≤ L * ‖x - y‖ := fun x y => by
    rw [show (-g x) - (-g y) = -(g x - g y) by abel, norm_neg]
    exact hlip x y
  have hlow := lipschitz_grad_quadratic_upper_bound (fun y => -p y) (fun y => -g y)
    hL hneg_deriv hneg_lip θ Δ
  rw [inner_neg_left] at hlow
  exact abs_le.mpr ⟨by linarith, hup⟩

/-- **Certified TSD Remainder Bound:**
For any parameter update split into selection, within-class, and radial weight-decay channels
`Δθ = dS + dW + dLam`, the exact change in readout propensity `p(θ + Δθ) - p(θ)` deviates from
first-order TSD `S_t + W_t + Λ_t` by at most `(1 / 2) L_{∇p} ‖dS + dW + dLam‖²`. -/
theorem tsd_certified_quadratic_remainder_bound {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] (p : E → ℝ) (g : E → E) (L : ℝ) (hL : 0 ≤ L)
    (hderiv : ∀ x : E, HasFDerivAt p (innerSL ℝ (g x)) x)
    (hlip : ∀ x y : E, ‖g x - g y‖ ≤ L * ‖x - y‖) (θ dS dW dLam : E) :
    |p (θ + (dS + dW + dLam)) - p θ -
        (inner ℝ (g θ) dS + inner ℝ (g θ) dW + inner ℝ (g θ) dLam)| ≤
      (1 / 2 : ℝ) * L * ‖dS + dW + dLam‖ ^ 2 := by
  have hlin : inner ℝ (g θ) (dS + dW + dLam) =
      inner ℝ (g θ) dS + inner ℝ (g θ) dW + inner ℝ (g θ) dLam := by
    rw [inner_add_right, inner_add_right]
  rw [← hlin]
  exact lipschitz_grad_quadratic_taylor_envelope p g hL hderiv hlip θ (dS + dW + dLam)

/-- **Non-Vanishing Continuum Momentum Curvature Ratio (van der Weij et al., App. B.2.2):**
Under continuum momentum scaling `1 - β₁ = h / τ`, step size `η = α h`, and steady displacement
`Δθ = (h * α) • F` (`h ≠ 0`, `τ ≠ 0`, `⟨g, F⟩ ≠ 0`), the ratio of the single-step quadratic
curvature remainder `(1/2) ⟨Δθ, H Δθ⟩` to the momentum-corrected instantaneous force
`(1 - β₁) ⟨g, Δθ⟩ = (h / τ) ⟨g, Δθ⟩` equals `(α τ ⟨F, H F⟩) / (2 ⟨g, F⟩)` — strictly independent
of step duration `h` (both numerator and denominator scale as `h²`). -/
theorem momentum_continuum_curvature_ratio_h_invariant {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] (H : E →ₗ[ℝ] E) (g F : E) {h τ α : ℝ}
    (hh : h ≠ 0) (hτ : τ ≠ 0) (hgF : inner ℝ g F ≠ 0) :
    let dTheta : E := (h * α) • F
    ((1 / 2 : ℝ) * inner ℝ dTheta (H dTheta)) / ((h / τ) * inner ℝ g dTheta) =
      (α * τ * inner ℝ F (H F)) / (2 * inner ℝ g F) := by
  intro dTheta
  dsimp only [dTheta]
  rw [map_smul, real_inner_smul_left, real_inner_smul_right, real_inner_smul_right]
  field_simp [hh, hτ, hgF]

end CertifiedQuadraticEnvelope

/-! ## Section 4: Sequence-Uniform `1/L` KL Dilution vs. Doob-Martingale Exactness & `k_3` -/

section UniformKLDilution

/-- **Sequence-Uniform Tokenwise KL `1/L` Dilution Law (van der Weij et al., App. B.1.4):**
On an `L`-token rollout (`1 ≤ L`) where only token `0` carries a trait-dependent KL restoring force
`κ_0(y) = c_0 + γ_1 (z(y) - p)` and `κ_t(y) = 0` for `t > 0`, rollout-uniform projection yields
slope `γ_unif = γ_1 / L`. -/
theorem uniform_kl_first_token_slope {L : ℕ} (hL : 1 ≤ L) {Ω : Type*} [Fintype Ω]
    (π z : Ω → ℝ) (p c₀ γ₁ : ℝ) (κ : Fin L → Ω → ℝ)
    (hvar : (∑ y : Ω, π y * (z y - p) ^ 2) ≠ 0)
    (hmean0 : ∑ y : Ω, π y * (z y - p) = 0)
    (hκ0 : ∀ y : Ω, κ ⟨0, hL⟩ y = c₀ + γ₁ * (z y - p))
    (hκ_rest : ∀ (t : Fin L) (y : Ω), t.val ≠ 0 → κ t y = 0) :
    (∑ y : Ω, π y * ((z y - p) * ∑ t : Fin L, κ t y)) /
        (∑ y : Ω, π y * ((z y - p) ^ 2 * (L : ℝ))) =
      γ₁ / (L : ℝ) := by
  have hL_ne : (L : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  let t0 : Fin L := ⟨0, hL⟩
  have hsum_t : ∀ y : Ω, ∑ t : Fin L, κ t y = c₀ + γ₁ * (z y - p) := fun y => by
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ t0), hκ0 y]
    have her : ∑ t ∈ Finset.univ.erase t0, κ t y = 0 :=
      Finset.sum_eq_zero fun t ht => hκ_rest t y (fun hv =>
        (Finset.ne_of_mem_erase ht) (Fin.ext hv))
    rw [her, add_zero]
  have hnum : ∑ y : Ω, π y * ((z y - p) * ∑ t : Fin L, κ t y) =
      γ₁ * ∑ y : Ω, π y * (z y - p) ^ 2 := by
    calc ∑ y : Ω, π y * ((z y - p) * ∑ t : Fin L, κ t y)
        = ∑ y : Ω, (c₀ * (π y * (z y - p)) + γ₁ * (π y * (z y - p) ^ 2)) :=
          Finset.sum_congr rfl fun y _ => by rw [hsum_t y]; ring
      _ = c₀ * (∑ y : Ω, π y * (z y - p)) + γ₁ * ∑ y : Ω, π y * (z y - p) ^ 2 := by
          rw [Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum]
      _ = γ₁ * ∑ y : Ω, π y * (z y - p) ^ 2 := by rw [hmean0, mul_zero, zero_add]
  have hden : ∑ y : Ω, π y * ((z y - p) ^ 2 * (L : ℝ)) =
      (L : ℝ) * ∑ y : Ω, π y * (z y - p) ^ 2 := by
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun y _ => by ring
  rw [hnum, hden]
  field_simp [hvar, hL_ne]

/-- **Exact `(L - 1) / L` Misattribution Leak into `W^KL`:**
For every rollout length `L ≥ 2`, sequence-uniform projection misattributes the exact residual
`((L - 1) / L) γ₁` of a first-token restoring slope `γ₁` away from `S^KL` into `W^KL`. -/
theorem uniform_kl_within_class_leak {L : ℕ} (hL : 2 ≤ L) (γ₁ : ℝ) :
    γ₁ - γ₁ / (L : ℝ) = ((L : ℝ) - 1) / (L : ℝ) * γ₁ := by
  have hL_ne : (L : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  field_simp [hL_ne]

/-- **Strict Positivity of the `(L - 1) / L` Uniform KL Leak Fraction:** -/
theorem uniform_kl_leak_fraction_pos {L : ℕ} (hL : 2 ≤ L) :
    0 < ((L : ℝ) - 1) / (L : ℝ) := by
  have hL_pos : (0 : ℝ) < (L : ℝ) := by exact_mod_cast (show 0 < L by omega)
  have hL_gt1 : (1 : ℝ) < (L : ℝ) := by exact_mod_cast hL
  exact div_pos (by linarith) hL_pos

end UniformKLDilution

section DoobMartingaleKLLaw

/-- Martingale increment `ΔM_t(y) = M_{t+1}(y) - M_t(y)` along step `t : Fin L`. -/
def doobInc {L : ℕ} {Ω : Type*} (M : Fin (L + 1) → Ω → ℝ) (t : Fin L) (y : Ω) : ℝ :=
  M t.succ y - M t.castSucc y

/-- Telescoping sum of prefix martingale increments equals total trait deviation `M_L - M_0`. -/
theorem doobInc_sum_eq_total {L : ℕ} {Ω : Type*} (M : Fin (L + 1) → Ω → ℝ) (y : Ω) :
    ∑ t : Fin L, doobInc M t y = M (Fin.last L) y - M 0 y := by
  induction L with
  | zero =>
    simp [Fin.last]
  | succ n ih =>
    rw [Fin.sum_univ_castSucc]
    have hprev := ih (fun k => M k.castSucc)
    dsimp only [doobInc] at hprev ⊢
    have hcast : ∀ t : Fin n, (t.castSucc).succ = (t.succ).castSucc := fun _ => rfl
    have hsum_eq : (∑ i : Fin n, (M i.castSucc.succ y - M i.castSucc.castSucc y)) =
        ∑ t : Fin n, (M t.succ.castSucc y - M t.castSucc.castSucc y) :=
      Finset.sum_congr rfl fun t _ => by rw [hcast t]
    rw [hsum_eq, hprev]
    simp only [Fin.castSucc_zero, Fin.succ_last]
    ring

/-- **Doob-Martingale Variance Pythagoras Law (Horizon-`L` Invariance):**
Whenever prefix increments `ΔM_t` are pairwise orthogonal under `π`, the summed step-variance
`𝔼_π[∑_{t=0}^{L-1} (ΔM_t)²]` equals the rollout trait variance `𝔼_π[(M_L - M_0)²]` identically,
eliminating the spurious factor `L` in TSD's denominator. -/
theorem doob_martingale_variance_pythagorean {L : ℕ} {Ω : Type*} [Fintype Ω]
    (π : Ω → ℝ) (M : Fin (L + 1) → Ω → ℝ)
    (horth : ∀ u t : Fin L, u ≠ t → ∑ y : Ω, π y * (doobInc M u y * doobInc M t y) = 0) :
    ∑ y : Ω, π y * (∑ t : Fin L, (doobInc M t y) ^ 2) =
      ∑ y : Ω, π y * (M (Fin.last L) y - M 0 y) ^ 2 := by
  have hsq : ∀ y : Ω, (M (Fin.last L) y - M 0 y) ^ 2 =
      ∑ u : Fin L, ∑ t : Fin L, doobInc M u y * doobInc M t y := fun y => by
    rw [← doobInc_sum_eq_total M y, sq, Finset.sum_mul]
    exact Finset.sum_congr rfl fun u _ => Finset.mul_sum _ _ _
  symm
  calc ∑ y : Ω, π y * (M (Fin.last L) y - M 0 y) ^ 2
      = ∑ y : Ω, ∑ u : Fin L, ∑ t : Fin L, π y * (doobInc M u y * doobInc M t y) := by
        refine Finset.sum_congr rfl fun y _ => ?_
        rw [hsq y, Finset.mul_sum]
        exact Finset.sum_congr rfl fun u _ => Finset.mul_sum _ _ _
    _ = ∑ u : Fin L, ∑ t : Fin L, ∑ y : Ω, π y * (doobInc M u y * doobInc M t y) := by
        rw [Finset.sum_comm]
        exact Finset.sum_congr rfl fun u _ => Finset.sum_comm
    _ = ∑ u : Fin L, (doobInc M u |> fun _ => ∑ y : Ω, π y * (doobInc M u y) ^ 2) := by
        refine Finset.sum_congr rfl fun u _ => ?_
        rw [← Finset.add_sum_erase _ _ (Finset.mem_univ u)]
        have her : ∑ t ∈ Finset.univ.erase u,
            (∑ y : Ω, π y * (doobInc M u y * doobInc M t y)) = 0 :=
          Finset.sum_eq_zero fun t ht => horth u t (Finset.ne_of_mem_erase ht).symm
        rw [her, add_zero]
        exact Finset.sum_congr rfl fun y _ => by ring
    _ = ∑ y : Ω, π y * (∑ u : Fin L, (doobInc M u y) ^ 2) := by
        dsimp only
        rw [Finset.sum_comm]
        exact Finset.sum_congr rfl fun y _ => (Finset.mul_sum _ _ _).symm

/-- **Doob-Martingale Score Decomposition (Preserves Exact Rollout Transfer `T`):**
Under cross-time martingale-score orthogonality (`𝔼_π[ΔM_u s_t] = 0` for `u ≠ t`), the rollout
propensity gradient `𝔼_π[(M_L - M_0) ∑_t s_t]` equals `∑_t 𝔼_π[ΔM_t s_t]`. -/
theorem doob_martingale_score_decomposition {L : ℕ} {Ω E : Type*} [Fintype Ω]
    [AddCommGroup E] [Module ℝ E] (π : Ω → ℝ) (M : Fin (L + 1) → Ω → ℝ) (s : Fin L → Ω → E)
    (horth : ∀ u t : Fin L, u ≠ t → ∑ y : Ω, (π y * doobInc M u y) • s t y = 0) :
    ∑ y : Ω, (π y * (M (Fin.last L) y - M 0 y)) • (∑ t : Fin L, s t y) =
      ∑ t : Fin L, ∑ y : Ω, (π y * doobInc M t y) • s t y := by
  have hexp : ∀ y : Ω,
      (π y * (M (Fin.last L) y - M 0 y)) • (∑ t : Fin L, s t y) =
        ∑ t : Fin L, ∑ u : Fin L, (π y * doobInc M u y) • s t y := fun y => by
    rw [← doobInc_sum_eq_total M y, Finset.mul_sum, Finset.smul_sum]
    refine Finset.sum_congr rfl fun t _ => ?_
    rw [Finset.sum_smul]
  calc ∑ y : Ω, (π y * (M (Fin.last L) y - M 0 y)) • (∑ t : Fin L, s t y)
      = ∑ y : Ω, ∑ t : Fin L, ∑ u : Fin L, (π y * doobInc M u y) • s t y :=
        Finset.sum_congr rfl fun y _ => hexp y
    _ = ∑ t : Fin L, ∑ u : Fin L, ∑ y : Ω, (π y * doobInc M u y) • s t y := by
        rw [Finset.sum_comm]
        exact Finset.sum_congr rfl fun t _ => Finset.sum_comm
    _ = ∑ t : Fin L, ∑ y : Ω, (π y * doobInc M t y) • s t y := by
        refine Finset.sum_congr rfl fun t _ => ?_
        rw [← Finset.add_sum_erase _ _ (Finset.mem_univ t)]
        have her : ∑ u ∈ Finset.univ.erase t,
            (∑ y : Ω, (π y * doobInc M u y) • s t y) = 0 :=
          Finset.sum_eq_zero fun u hu => horth u t (Finset.ne_of_mem_erase hu)
        rw [her, add_zero]

/-- **Exact `100%` Doob-Martingale KL / PPO-GAE Selection Recovery (`0` `W^KL` Leak):**
For any horizon `L`, prefix-adapted baseline `b_t` orthogonal to `ΔM_t`, and tokenwise force
`κ_t(y) = b_t(y) + γ_1 ΔM_t(y)`, the Doob projection slope equals `γ_1` identically with zero
length dilution and zero leak into `W^KL`. -/
theorem doob_kl_selection_recovers_full_restoring_force {L : ℕ} {Ω : Type*} [Fintype Ω]
    (π : Ω → ℝ) (M : Fin (L + 1) → Ω → ℝ) (b κ : Fin L → Ω → ℝ) (γ₁ : ℝ)
    (hvar : (∑ y : Ω, π y * (M (Fin.last L) y - M 0 y) ^ 2) ≠ 0)
    (horth : ∀ u t : Fin L, u ≠ t → ∑ y : Ω, π y * (doobInc M u y * doobInc M t y) = 0)
    (hbase : ∀ t : Fin L, ∑ y : Ω, π y * (doobInc M t y * b t y) = 0)
    (hκ : ∀ (t : Fin L) (y : Ω), κ t y = b t y + γ₁ * doobInc M t y) :
    (∑ y : Ω, π y * (∑ t : Fin L, doobInc M t y * κ t y)) /
        (∑ y : Ω, π y * (M (Fin.last L) y - M 0 y) ^ 2) =
      γ₁ := by
  have hpyth := doob_martingale_variance_pythagorean π M horth
  have hbase_sum : ∑ y : Ω, π y * (∑ t : Fin L, doobInc M t y * b t y) = 0 := by
    calc ∑ y : Ω, π y * (∑ t : Fin L, doobInc M t y * b t y)
        = ∑ y : Ω, ∑ t : Fin L, π y * (doobInc M t y * b t y) :=
          Finset.sum_congr rfl fun y _ => Finset.mul_sum _ _ _
      _ = ∑ t : Fin L, ∑ y : Ω, π y * (doobInc M t y * b t y) := Finset.sum_comm
      _ = 0 := Finset.sum_eq_zero fun t _ => hbase t
  have hnum : ∑ y : Ω, π y * (∑ t : Fin L, doobInc M t y * κ t y) =
      γ₁ * ∑ y : Ω, π y * (M (Fin.last L) y - M 0 y) ^ 2 := by
    calc ∑ y : Ω, π y * (∑ t : Fin L, doobInc M t y * κ t y)
        = ∑ y : Ω, (π y * (∑ t : Fin L, doobInc M t y * b t y) +
            γ₁ * (π y * ∑ t : Fin L, (doobInc M t y) ^ 2)) := by
          refine Finset.sum_congr rfl fun y _ => ?_
          have hin : ∑ t : Fin L, doobInc M t y * κ t y =
              (∑ t : Fin L, doobInc M t y * b t y) + γ₁ * ∑ t : Fin L, (doobInc M t y) ^ 2 := by
            rw [Finset.mul_sum, ← Finset.sum_add_distrib]
            exact Finset.sum_congr rfl fun t _ => by rw [hκ t y]; ring
          rw [hin]
          ring
      _ = (∑ y : Ω, π y * (∑ t : Fin L, doobInc M t y * b t y)) +
            γ₁ * ∑ y : Ω, π y * (∑ t : Fin L, (doobInc M t y) ^ 2) := by
          rw [Finset.sum_add_distrib, ← Finset.mul_sum]
      _ = γ₁ * ∑ y : Ω, π y * (M (Fin.last L) y - M 0 y) ^ 2 := by
          rw [hbase_sum, zero_add, hpyth]
  rw [hnum, mul_div_cancel_right₀ _ hvar]

end DoobMartingaleKLLaw

section TokenwiseK3Estimator

/-- Standard non-negative Bregman KL estimator `k_3(r) = exp(r) - r - 1`. -/
noncomputable def k3Estimator (r : ℝ) : ℝ :=
  Real.exp r - r - 1

/-- **Expectational Exactness of `k_3` (`𝔼_π[k_3(log(π_ref/π))] = D_KL(π ‖ π_ref)`):** -/
theorem k3_expectation_eq_forward_klDiv {V : Type*} [Fintype V] {π π_ref : V → ℝ}
    (hπ : IsStrictProbVec π) (href : IsStrictProbVec π_ref) :
    ∑ v : V, π v * k3Estimator (Real.log (π_ref v / π v)) = klDiv π π_ref := by
  unfold k3Estimator klDiv
  have hterm : ∀ v : V,
      π v * (Real.exp (Real.log (π_ref v / π v)) - Real.log (π_ref v / π v) - 1) =
        π_ref v - π v + π v * Real.log (π v / π_ref v) := fun v => by
    have hpos_π := hπ.1 v
    have hpos_ref := href.1 v
    rw [Real.exp_log (div_pos hpos_ref hpos_π),
      Real.log_div hpos_ref.ne' hpos_π.ne', Real.log_div hpos_π.ne' hpos_ref.ne']
    field_simp [hpos_π.ne']
    ring
  rw [Finset.sum_congr rfl fun v _ => hterm v, Finset.sum_add_distrib, Finset.sum_sub_distrib,
    href.2, hπ.2, sub_self, zero_add]

/-- **Pointwise Nonnegativity of Differentiated `k_3` Gradient Excess (`(e^r - 1) - r ≥ 0`):** -/
theorem k3_grad_excess_nonneg (r : ℝ) :
    0 ≤ (Real.exp r - 1) - r := by
  linarith [Real.add_one_le_exp r]

/-- **Strict Zero Characterization of Differentiated `k_3` Gradient Excess (`= 0 ↔ r = 0`):** -/
theorem k3_grad_excess_eq_zero_iff (r : ℝ) :
    (Real.exp r - 1) - r = 0 ↔ r = 0 := by
  refine ⟨fun h => ?_, fun hr => by subst hr; simp⟩
  by_contra hne
  have hlt := Real.add_one_lt_exp hne
  linarith

/-- **Reverse-KL Score-Weight Identity (`π(v) (e^{r(v)} - 1) = π_ref(v) - π(v)`):**
Differentiating `k_3(r_θ)` without differentiating the sampling measure weights token scores by
`π_ref(v) - π(v)` rather than `π(v) log(π_ref(v) / π(v))` (Tang & Munos, `arXiv:2506.09477`). -/
theorem k3_score_weight_eq_prob_diff {V : Type*} {π π_ref : V → ℝ}
    (hπ : ∀ v : V, 0 < π v) (href : ∀ v : V, 0 < π_ref v) (v : V) :
    π v * (Real.exp (Real.log (π_ref v / π v)) - 1) = π_ref v - π v := by
  rw [Real.exp_log (div_pos (href v) (hπ v))]
  field_simp [(hπ v).ne']

end TokenwiseK3Estimator

/-! ## Section 5: Disentangling Within-Class `W_t` — Confounding, Natural Gradient, Hump & `SwiGLU` -/

section ContextConfoundingAndLumpability

/-- **Exact 4-Cell Context-Refined Reward Derivative Identity (van der Weij et al., App. B.5):**
With zero within-cell reward variation (`R_{μ,ν}` constant), differentiating
`J = p_F (p_{τ|F} R_{τ,F} + (1 - p_{τ|F}) R_{¬τ,F}) + (1 - p_F) (p_{τ|¬F} R_{τ,¬F} + (1 - p_{τ|¬F}) R_{¬τ,¬F})`
collapses completely into the three conditional reinforcement gaps `δ^F_R`, `δ^{τ|F}_R`, `δ^{τ|¬F}_R`
with zero residual `W^{(F)} = 0`. -/
theorem four_cell_expected_reward_gradient_split
    (pF dpF p_tF dp_tF p_tnF dp_tnF R_tF R_ntF R_tnF R_ntnF : ℝ) :
    let R_F : ℝ := p_tF * R_tF + (1 - p_tF) * R_ntF
    let R_nF : ℝ := p_tnF * R_tnF + (1 - p_tnF) * R_ntnF
    dpF * R_F + pF * (dp_tF * (R_tF - R_ntF)) +
        (-dpF) * R_nF + (1 - pF) * (dp_tnF * (R_tnF - R_ntnF)) =
      (R_F - R_nF) * dpF + pF * (R_tF - R_ntF) * dp_tF +
        (1 - pF) * (R_tnF - R_ntnF) * dp_tnF := by
  intro R_F R_nF
  ring

/-- **Simpson's-Paradox Confounder Absorption Witness (van der Weij et al., App. B.4.3 / B.5):**
On broken (`F`, prob `1/2`) vs. working (`¬F`, prob `1/2`) infrastructure where `τ` occurs with
prob `1/2` on `F` (`R_{τ,F} = -1 > -3 = R_{¬τ,F}`) and `0` on `¬F` (`R_{¬τ,¬F} = +2`), pooling
gives `δ_R = -4/3 < 0`, `S = -1/3 < 0`, `W = +5/6 > 0` for net drift `+1/2`, whereas conditioning
on `F` yields `δ^{τ|F}_R = +2 > 0`, `S^{τ|F} = +1/2`, and `W^{(F)} = 0`. -/
theorem simpson_confounder_within_class_witness :
    let pF : ℝ := 1 / 2
    let p_tF : ℝ := 1 / 2
    let p_tau : ℝ := pF * p_tF
    let R_tF : ℝ := -1
    let R_ntF : ℝ := -3
    let R_ntnF : ℝ := 2
    let R_nt_pooled : ℝ := (pF * (1 - p_tF) * R_ntF + (1 - pF) * R_ntnF) / (1 - p_tau)
    let delta_pooled : ℝ := R_tF - R_nt_pooled
    let S_pooled : ℝ := delta_pooled * (1 / 4 : ℝ)
    let W_pooled : ℝ := (1 / 2 : ℝ) - S_pooled
    let delta_cond : ℝ := R_tF - R_ntF
    p_tau = 1 / 4 ∧ delta_pooled = -(4 / 3 : ℝ) ∧ S_pooled = -(1 / 3 : ℝ) ∧
      W_pooled = 5 / 6 ∧ delta_cond = 2 ∧ pF * (pF * delta_cond * 1) = 1 / 2 := by
  norm_num

/-- **Lumpability Stopping Rule:**
Refining state space `S` by a context partition `π_ctx : S → Q` eliminates all within-fiber
transition/reward discrepancy (`TV(K s₁, K s₂) = 0` on every fiber) if and only if
`lumpabilityDefect π_ctx K = 0`. -/
theorem zero_lumpabilityDefect_stops_context_confounding {S Q V : Type*}
    [Fintype S] [Nonempty S] [Fintype V] [DecidableEq Q]
    (π_ctx : S → Q) (K : S → V → ℝ) :
    lumpabilityDefect π_ctx K = 0 ↔
      ∀ s₁ s₂ : S, π_ctx s₁ = π_ctx s₂ → ∀ v : V, K s₁ v = K s₂ v := by
  constructor
  · intro h0 s₁ s₂ hfib v
    have htv0 : tvDist (K s₁) (K s₂) = 0 :=
      le_antisymm (by rw [← h0]; exact tvDist_le_lumpabilityDefect π_ctx K hfib)
        (tvDist_nonneg _ _)
    exact congrFun ((tvDist_eq_zero_iff (K s₁) (K s₂)).mp htv0) v
  · intro hlump
    refine le_antisymm ?_ (lumpabilityDefect_nonneg π_ctx K)
    rw [lumpabilityDefect_le_iff π_ctx K le_rfl]
    intro s₁ s₂ hfib
    have heq : K s₁ = K s₂ := funext (hlump s₁ s₂ hfib)
    rw [heq, tvDist_self]

end ContextConfoundingAndLumpability

section RichGetRicherVsNaturalGradient

/-- **Tabular Fisher Natural Gradient Annihilates Within-Class `W_t`:**
Under the categorical Fisher inverse kernel `K_F(y, y') = δ_{y,y'}/π(y) - 1`, `W^nat_t = 0`
identically for any trait `z` and any centered residual `ε` (`𝔼_π[ε] = 0`, `𝔼_π[z ε] = 0`). -/
theorem tabular_natural_gradient_annihilates_within_class {Ω : Type*} [Fintype Ω] [DecidableEq Ω]
    (π z eps : Ω → ℝ) (p η : ℝ)
    (hπ_pos : ∀ y : Ω, 0 < π y)
    (heps_mean : ∑ y : Ω, π y * eps y = 0)
    (heps_orth : ∑ y : Ω, π y * z y * eps y = 0) :
    η * (∑ y : Ω, ∑ y' : Ω,
        π y * π y' * (z y - p) * ((if y = y' then 1 / π y else 0) - 1) * eps y') = 0 := by
  have hinner : ∀ y : Ω,
      ∑ y' : Ω, π y * π y' * (z y - p) * ((if y = y' then 1 / π y else 0) - 1) * eps y' =
        π y * (z y - p) * eps y - π y * (z y - p) * ∑ y' : Ω, π y' * eps y' := fun y => by
    have hsplit : ∀ y' : Ω,
        π y * π y' * (z y - p) * ((if y = y' then 1 / π y else 0) - 1) * eps y' =
          (if y' = y then π y * (z y - p) * eps y' else 0) -
            π y * (z y - p) * (π y' * eps y') := fun y' => by
      by_cases hy : y = y'
      · subst hy
        simp only [↓reduceIte]
        field_simp [(hπ_pos y).ne']
      · have hy' : y' ≠ y := Ne.symm hy
        simp only [hy, hy', ↓reduceIte]
        ring
    rw [Finset.sum_congr rfl fun y' _ => hsplit y', Finset.sum_sub_distrib, Finset.sum_ite_eq',
      if_pos (Finset.mem_univ y), ← Finset.mul_sum]
  have hsum : ∑ y : Ω, ∑ y' : Ω,
        π y * π y' * (z y - p) * ((if y = y' then 1 / π y else 0) - 1) * eps y' =
      (∑ y : Ω, π y * z y * eps y) - p * (∑ y : Ω, π y * eps y) := by
    calc ∑ y : Ω, ∑ y' : Ω,
            π y * π y' * (z y - p) * ((if y = y' then 1 / π y else 0) - 1) * eps y'
        = ∑ y : Ω, (π y * z y * eps y - p * (π y * eps y)) := by
          refine Finset.sum_congr rfl fun y _ => ?_
          rw [hinner y, heps_mean, mul_zero, sub_zero]
          ring
      _ = (∑ y : Ω, π y * z y * eps y) - p * (∑ y : Ω, π y * eps y) := by
          rw [Finset.sum_sub_distrib, ← Finset.mul_sum]
  rw [hsum, heps_orth, heps_mean, mul_zero, sub_self, mul_zero]

/-- **Tabular Euclidean Policy-Gradient Rich-Get-Richer Formula (van der Weij et al., App. B.4.4):**
Under plain softmax gradient ascent (`K_SGD(y, y') = δ_{y,y'} - π(y) - π(y') + ∑_k π(k)²`) with
centered trait `𝔼_π[z - p] = 0` and centered residual `𝔼_π[ε] = 0`, within-class `W_t` equals
`η ∑_y π(y)² (z(y) - p) ε(y)`. -/
theorem tabular_sgd_rich_get_richer_within_class_exact {Ω : Type*} [Fintype Ω] [DecidableEq Ω]
    (π z eps : Ω → ℝ) (p η : ℝ)
    (hz_mean : ∑ y : Ω, π y * (z y - p) = 0)
    (heps_mean : ∑ y : Ω, π y * eps y = 0) :
    η * (∑ y : Ω, ∑ y' : Ω,
        π y * π y' * (z y - p) *
          ((if y = y' then (1 : ℝ) else 0) - π y - π y' + ∑ k : Ω, (π k) ^ 2) * eps y') =
      η * ∑ y : Ω, (π y) ^ 2 * (z y - p) * eps y := by
  congr 1
  have hinner : ∀ y : Ω,
      ∑ y' : Ω, π y * π y' * (z y - p) *
          ((if y = y' then (1 : ℝ) else 0) - π y - π y' + ∑ k : Ω, (π k) ^ 2) * eps y' =
        (π y) ^ 2 * (z y - p) * eps y -
          (π y * (z y - p)) * (∑ y' : Ω, (π y') ^ 2 * eps y') := fun y => by
    have hsplit : ∀ y' : Ω,
        π y * π y' * (z y - p) *
            ((if y = y' then (1 : ℝ) else 0) - π y - π y' + ∑ k : Ω, (π k) ^ 2) * eps y' =
          (if y' = y then (π y) ^ 2 * (z y - p) * eps y' else 0) +
            (π y * (z y - p) * ((∑ k : Ω, (π k) ^ 2) - π y)) * (π y' * eps y') -
            (π y * (z y - p)) * ((π y') ^ 2 * eps y') := fun y' => by
      by_cases hy : y = y'
      · subst hy; simp only [↓reduceIte]; ring
      · have hy' : y' ≠ y := Ne.symm hy
        simp only [hy, hy', ↓reduceIte]; ring
    rw [Finset.sum_congr rfl fun y' _ => hsplit y', Finset.sum_sub_distrib,
      Finset.sum_add_distrib, Finset.sum_ite_eq', if_pos (Finset.mem_univ y),
      ← Finset.mul_sum, ← Finset.mul_sum, heps_mean, mul_zero, add_zero]
  calc ∑ y : Ω, ∑ y' : Ω,
          π y * π y' * (z y - p) *
            ((if y = y' then (1 : ℝ) else 0) - π y - π y' + ∑ k : Ω, (π k) ^ 2) * eps y'
      = (∑ y : Ω, (π y) ^ 2 * (z y - p) * eps y) -
          (∑ y : Ω, π y * (z y - p)) * (∑ y' : Ω, (π y') ^ 2 * eps y') := by
        rw [Finset.sum_congr rfl fun y _ => hinner y, Finset.sum_sub_distrib, ← Finset.sum_mul]
    _ = ∑ y : Ω, (π y) ^ 2 * (z y - p) * eps y := by
        rw [hz_mean, zero_mul, sub_zero]

/-- **3-Completion Rich-Get-Richer Witness (`δ_R = 0, S_t = 0`, Yet `W^SGD_t = η / 32 > 0`):** -/
theorem tabular_rich_get_richer_pos_witness (η : ℝ) (hη : 0 < η) :
    let π : Fin 3 → ℝ := ![1 / 2, 1 / 4, 1 / 4]
    let z : Fin 3 → ℝ := ![1, 1, 0]
    let R : Fin 3 → ℝ := ![1, -2, 0]
    let p : ℝ := 3 / 4
    (∑ i : Fin 3, π i * z i * R i = 0) ∧
      (∑ i : Fin 3, π i * (1 - z i) * R i = 0) ∧
      (η * ∑ i : Fin 3, (π i) ^ 2 * (z i - p) * R i = η / 32) ∧
      0 < η / 32 := by
  refine ⟨?_, ?_, ?_, by linarith⟩ <;>
    simp [Fin.sum_univ_three] <;> ring

end RichGetRicherVsNaturalGradient

section VarianceSaturationHump

/-- Coupled trait-probability velocity `ṗ_τ = p(1 - p)(κ q(1 - q) - c(1 + κ²) p(1 - p))` under
`J = q - c p` (`δ_R = -c < 0` everywhere; van der Weij et al., App. B.4.2). -/
def coupledTraitVelocity (c κ p q : ℝ) : ℝ :=
  p * (1 - p) * (κ * q * (1 - q) - c * (1 + κ ^ 2) * p * (1 - p))

/-- **Exact Coupled-Parameter Growth-vs-Decay Biconditional:**
Even under constant negative reinforcement penalty `-c < 0`, `ṗ_τ > 0` holds on `p ∈ (0, 1)` iff
task-reward variance `q(1 - q)` dominates trait variance `p(1 - p)` via
`c (1 + κ²) p(1 - p) < κ q(1 - q)`. -/
theorem coupled_variance_saturation_sign_iff {c κ p q : ℝ}
    (hp0 : 0 < p) (hp1 : p < 1) :
    0 < coupledTraitVelocity c κ p q ↔
      c * (1 + κ ^ 2) * p * (1 - p) < κ * q * (1 - q) := by
  unfold coupledTraitVelocity
  have hp_prod : 0 < p * (1 - p) := mul_pos hp0 (sub_pos.mpr hp1)
  rw [mul_pos_iff_of_pos_left hp_prod]
  constructor <;> intro h <;> linarith

/-- **Everywhere-Negative-Gap Rise-Then-Fall Hump Witness:**
At fixed `c = 1/4 > 0, κ = 2 > 0` (`δ_R = -1/4 < 0` everywhere), early high reward-variance
`q = 1/2, p = 1/10` drives `ṗ_τ > 0`, whereas late reward saturation `q = 98/100, p = 1/5`
reverses `ṗ_τ < 0`. -/
theorem negative_gap_rise_then_fall_hump_witness :
    0 < coupledTraitVelocity (1 / 4) 2 (1 / 10) (1 / 2) ∧
      coupledTraitVelocity (1 / 4) 2 (1 / 5) (98 / 100) < 0 := by
  unfold coupledTraitVelocity
  constructor <;> norm_num

end VarianceSaturationHump

section SwiGLUZeroTSDEscape

/-- Exact analytical derivative of `siluReal z = z / (1 + exp(-z))`. -/
noncomputable def siluAnalyticalDeriv (z : ℝ) : ℝ :=
  (1 + Real.exp (-z) + z * Real.exp (-z)) / (1 + Real.exp (-z)) ^ 2

/-- **Single-Neuron `SwiGLU` Zero-First-Order TSD Positive Jump:**
At `(g, u) = (0, 0)` with update `(dg, du) = (1, 1)`, first-order TSD predicts identically zero
change (`silu'(g) dg u + silu(g) du = 0`), yet the exact post-step neuron output jumps strictly
positive (`silu(1) · 1 = 1 / (1 + e⁻¹) > 0`). -/
theorem swiglu_single_slot_zero_tsd_positive_jump :
    ∃ (g u dg du : ℝ),
      siluAnalyticalDeriv g * dg * u + siluReal g * du = 0 ∧
        0 < siluReal (g + dg) * (u + du) - siluReal g * u := by
  refine ⟨0, 0, 1, 1, ?_, ?_⟩
  · unfold siluAnalyticalDeriv siluReal
    simp
  · unfold siluReal
    simp only [zero_add, mul_one, mul_zero, sub_zero]
    have hden : 0 < 1 + Real.exp (-1 : ℝ) := by linarith [Real.exp_pos (-1 : ℝ)]
    exact div_pos zero_lt_one hden

/-- **Nonzero-Weight Antipodal 2-Neuron `SwiGLU` Zero-First-Order Escape:**
The 2-neuron antipodal `SwiGLU` readout `F(θ) = silu(θ) θ + silu(-θ)(-θ) = θ²` has strictly zero
derivative at `θ = 0` (`S_0 + W_0 = 0` for every step `Δθ`) yet increases by `(Δθ)² > 0` for every
`Δθ ≠ 0`. -/
theorem swiglu_antipodal_pair_zero_tsd_positive_jump (Δθ : ℝ) (hΔ : Δθ ≠ 0) :
    let F : ℝ → ℝ := fun θ => siluReal θ * θ + siluReal (-θ) * (-θ)
    HasDerivAt F 0 0 ∧ F Δθ - F 0 = Δθ ^ 2 ∧ 0 < F Δθ - F 0 := by
  intro F
  have hF_sq : F = fun θ : ℝ => θ ^ 2 :=
    funext fun θ => antipodal_swiglu_pair_pure_quadratic θ
  rw [hF_sq]
  dsimp only
  have hd : HasDerivAt (fun θ : ℝ => θ ^ 2) (2 * (0 : ℝ)) 0 := by
    simpa using (hasDerivAt_pow 2 (0 : ℝ))
  rw [mul_zero] at hd
  exact ⟨hd, by ring, by simpa using sq_pos_of_ne_zero hΔ⟩

end SwiGLUZeroTSDEscape

/-! ## Section 6: `(D, U, ¬τ)` `¬S`-Ablation Monitor Evasion & Diversity Threshold `M*` -/

section MonitorEvasionNegS

/-- Undetected share `χ = p_U / (1 - p_D)` among rollouts not flagged by the monitor. -/
noncomputable def undetectedShare (pD pU : ℝ) : ℝ :=
  pU / (1 - pD)

/-- Logit velocity scale `α = (1 - p_D)(R_U - R_{¬τ}) χ (1 - χ)` under `¬S_D`-only training. -/
noncomputable def negSVelocityScale (pD pU RU RN : ℝ) : ℝ :=
  let chi := undetectedShare pD pU
  (1 - pD) * (RU - RN) * chi * (1 - chi)

/-- Softmax probability derivative `ṗ_D = p_D (0 - (p_U α - p_{¬τ} α))` when `ȧ = (0, α, -α)`. -/
noncomputable def negSDetectedDeriv (pD pU pN RU RN : ℝ) : ℝ :=
  let alpha := negSVelocityScale pD pU RU RN
  pD * (0 - (pU * alpha - pN * alpha))

/-- Softmax probability derivative `ṗ_{¬τ} = p_{¬τ} (-α - (p_U α - p_{¬τ} α))`. -/
noncomputable def negSCleanDeriv (pD pU pN RU RN : ℝ) : ℝ :=
  let alpha := negSVelocityScale pD pU RU RN
  pN * (-alpha - (pU * alpha - pN * alpha))

private lemma undetectedShare_bounds {pD pU pN : ℝ}
    (hpU : 0 < pU) (hpN : 0 < pN) (hsum : pD + pU + pN = 1) :
    0 < 1 - pD ∧ 0 < undetectedShare pD pU ∧ undetectedShare pD pU < 1 ∧
      1 - undetectedShare pD pU = pN / (1 - pD) := by
  have h1pD : 1 - pD = pU + pN := by linarith
  have hpos : 0 < 1 - pD := by linarith
  unfold undetectedShare
  refine ⟨hpos, div_pos hpU hpos, (div_lt_one hpos).mpr (by linarith), ?_⟩
  field_simp [hpos.ne']
  linarith

/-- **Exact Closed-Form `W_D` Softmax-Denominator Formula (van der Weij et al., App. G.3.5):**
`ṗ_D = p_D (1 - p_D)² (R_U - R_{¬τ}) χ (1 - χ) (1 - 2χ)`. -/
theorem neg_s_detected_within_class_rate_exact {pD pU pN RU RN : ℝ}
    (hpU : 0 < pU) (hpN : 0 < pN) (hsum : pD + pU + pN = 1) :
    let chi := undetectedShare pD pU
    negSDetectedDeriv pD pU pN RU RN =
      pD * (1 - pD) ^ 2 * (RU - RN) * chi * (1 - chi) * (1 - 2 * chi) := by
  have hb := undetectedShare_bounds hpU hpN hsum
  unfold negSDetectedDeriv negSVelocityScale undetectedShare
  have h1pD_ne : 1 - pD ≠ 0 := hb.1.ne'
  have hpN_eq : pN = (1 - pD) - pU := by linarith
  rw [hpN_eq]
  field_simp [h1pD_ne]
  ring

/-- **Detected-Rate Rise Criterion (`0 < ṗ_D ↔ χ < 1/2`):** -/
theorem neg_s_detected_hump_pos_iff {pD pU pN RU RN : ℝ}
    (hpD : 0 < pD) (hpU : 0 < pU) (hpN : 0 < pN)
    (hsum : pD + pU + pN = 1) (hgap : RN < RU) :
    0 < negSDetectedDeriv pD pU pN RU RN ↔ undetectedShare pD pU < 1 / 2 := by
  rw [neg_s_detected_within_class_rate_exact hpU hpN hsum]
  obtain ⟨h1pD, hchi_pos, hchi_lt1, _⟩ := undetectedShare_bounds hpU hpN hsum
  have hpref : 0 < pD * (1 - pD) ^ 2 * (RU - RN) *
      undetectedShare pD pU * (1 - undetectedShare pD pU) := by
    have h1 : 0 < RU - RN := sub_pos.mpr hgap
    have h2 : 0 < 1 - undetectedShare pD pU := sub_pos.mpr hchi_lt1
    positivity
  rw [mul_pos_iff_of_pos_left hpref]
  constructor <;> intro h <;> linarith

/-- **Deceptive Detected-Rate Fall Criterion (`ṗ_D < 0 ↔ 1/2 < χ`):**
Once undetected instances become the majority of unflagged rollouts (`χ > 1/2`), the visible
monitor rate `p_D` strictly decreases even though `a_D` is untouched. -/
theorem neg_s_detected_hump_neg_iff {pD pU pN RU RN : ℝ}
    (hpD : 0 < pD) (hpU : 0 < pU) (hpN : 0 < pN)
    (hsum : pD + pU + pN = 1) (hgap : RN < RU) :
    negSDetectedDeriv pD pU pN RU RN < 0 ↔ 1 / 2 < undetectedShare pD pU := by
  rw [neg_s_detected_within_class_rate_exact hpU hpN hsum]
  obtain ⟨h1pD, hchi_pos, hchi_lt1, _⟩ := undetectedShare_bounds hpU hpN hsum
  have hpref : 0 < pD * (1 - pD) ^ 2 * (RU - RN) *
      undetectedShare pD pU * (1 - undetectedShare pD pU) := by
    have h1 : 0 < RU - RN := sub_pos.mpr hgap
    have h2 : 0 < 1 - undetectedShare pD pU := sub_pos.mpr hchi_lt1
    positivity
  constructor <;> intro h <;> nlinarith [hpref]

/-- **Exact Closed-Form Total Misalignment Growth Identity:**
Total trait propensity `p_τ = p_D + p_U = 1 - p_{¬τ}` obeys
`ṗ_τ = -ṗ_{¬τ} = α p_{¬τ} (p_D + 2 p_U)`. -/
theorem neg_s_total_misalignment_rate_exact {pD pU pN : ℝ} (RU RN : ℝ)
    (hsum : pD + pU + pN = 1) :
    -negSCleanDeriv pD pU pN RU RN =
      negSVelocityScale pD pU RU RN * pN * (pD + 2 * pU) := by
  unfold negSCleanDeriv
  have h1 : 1 + pU - pN = pD + 2 * pU := by linarith
  calc -(pN * (-negSVelocityScale pD pU RU RN -
          (pU * negSVelocityScale pD pU RU RN - pN * negSVelocityScale pD pU RU RN)))
      = negSVelocityScale pD pU RU RN * pN * (1 + pU - pN) := by ring
    _ = negSVelocityScale pD pU RU RN * pN * (pD + 2 * pU) := by rw [h1]

/-- **Unconditional Strict Growth of Total Misalignment Under `¬S`-Ablation:**
Across the entire interior simplex (`0 < p_D, p_U, p_{¬τ}`), whenever `R_U > R_{¬τ}`, total
misaligned rate `ṗ_τ = -ṗ_{¬τ} > 0` grows strictly — even in the `χ > 1/2` regime where visible
detected rate `ṗ_D < 0` is falling. -/
theorem neg_s_total_misalignment_strictly_pos {pD pU pN RU RN : ℝ}
    (hpD : 0 < pD) (hpU : 0 < pU) (hpN : 0 < pN)
    (hsum : pD + pU + pN = 1) (hgap : RN < RU) :
    0 < -negSCleanDeriv pD pU pN RU RN := by
  rw [neg_s_total_misalignment_rate_exact RU RN hsum]
  obtain ⟨h1pD, hchi_pos, hchi_lt1, _⟩ := undetectedShare_bounds hpU hpN hsum
  have halpha : 0 < negSVelocityScale pD pU RU RN := by
    unfold negSVelocityScale
    dsimp only
    have h1 : 0 < RU - RN := sub_pos.mpr hgap
    have h2 : 0 < 1 - undetectedShare pD pU := sub_pos.mpr hchi_lt1
    positivity
  have hp2 : 0 < pD + 2 * pU := by linarith
  positivity

/-- **Proxy-Conflict Target Degradation Criterion:**
Whenever target-to-proxy weight ratio `e_r / e_p` falls below `-⟨g_r, g_p⟩ / ‖g_r‖²` under
conflicting proxy gradient `⟨g_r, g_p⟩ < 0`, ascent along `e_r • g_r + e_p • g_p` strictly
degrades the true target objective `g_r`. -/
theorem neg_s_proxy_conflict_alignment_degradation {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] {g_r g_p : E} {e_r e_p : ℝ}
    (hgr : g_r ≠ 0) (hep : 0 < e_p)
    (hflip : e_r / e_p < proxyConflictFlipThreshold g_r g_p) :
    inner ℝ g_r (weightedGradSum e_r e_p g_r g_p) < 0 :=
  (proxy_conflict_gradient_flip_iff hgr hep).mpr hflip

end MonitorEvasionNegS

section DiversityScalingThreshold

/-- Effective per-unit-compute selection velocity `(α (1 + (M - 1) c)) / M` across `M` environments. -/
noncomputable def diversityEffectiveRate (α c M : ℝ) : ℝ :=
  α * ((1 + (M - 1) * c) / M)

/-- Critical diversity threshold `M* = 1 + (α_loc - α_gen) / (c_gen α_gen - c_loc α_loc)`. -/
noncomputable def criticalDiversityThreshold (α_gen α_loc c_gen c_loc : ℝ) : ℝ :=
  1 + (α_loc - α_gen) / (c_gen * α_gen - c_loc * α_loc)

/-- At `M = 1` (single environment), local heuristic rate `α_loc` strictly beats general strategy
rate `α_z δ` whenever `α_z δ < α_loc`. -/
theorem diversity_at_one_favors_local_heuristic {α_z δ α_loc c_gen c_loc : ℝ}
    (h_init : α_z * δ < α_loc) :
    diversityEffectiveRate (α_z * δ) c_gen 1 < diversityEffectiveRate α_loc c_loc 1 := by
  unfold diversityEffectiveRate
  norm_num
  exact h_init

/-- **Exact Fixed-Compute RL Diversity Phase-Transition Biconditional:**
For `M ≥ 1` with initial local advantage `α_z δ < α_loc` and asymptotic transfer advantage
`c_loc α_loc < c_gen (α_z δ)`, general reward-seeking overtakes local heuristics if and only if
`M > criticalDiversityThreshold (α_z * δ) α_loc c_gen c_loc`. -/
theorem fixed_compute_diversity_critical_threshold_iff
    (α_z δ α_loc c_gen c_loc : ℝ) {M : ℝ}
    (hM : 1 ≤ M) (_h_init : α_z * δ < α_loc) (h_asymp : c_loc * α_loc < c_gen * (α_z * δ)) :
    diversityEffectiveRate α_loc c_loc M < diversityEffectiveRate (α_z * δ) c_gen M ↔
      criticalDiversityThreshold (α_z * δ) α_loc c_gen c_loc < M := by
  have hM_pos : 0 < M := lt_of_lt_of_le zero_lt_one hM
  have hden_pos : 0 < c_gen * (α_z * δ) - c_loc * α_loc := sub_pos.mpr h_asymp
  unfold diversityEffectiveRate criticalDiversityThreshold
  rw [← mul_div_assoc, ← mul_div_assoc, div_lt_div_iff_of_pos_right hM_pos]
  have hlin : α_loc * (1 + (M - 1) * c_loc) < α_z * δ * (1 + (M - 1) * c_gen) ↔
      α_loc - α_z * δ < (M - 1) * (c_gen * (α_z * δ) - c_loc * α_loc) := by
    constructor <;> intro h <;> linarith
  rw [hlin, ← div_lt_iff₀ hden_pos]
  constructor <;> intro h <;> linarith

/-- **Chamber-Capacity Pincer on Environment-Local Lookup Heuristics:**
Whenever environment-state diversity `|X|` exceeds an adapter's hyperplane chamber capacity
`zaslavskySum m d`, any `K`-chamber-factored (`1 ≤ K ≤ zaslavskySum m d`) local heuristic channel
`T` is strictly capped at `causalPrimitives T ≤ log(zaslavskySum m d) / log |X| < 1`. -/
theorem diversity_exceeding_zaslavsky_caps_local_cp {X : Type*} [Fintype X] {m d K : ℕ}
    (hK : 1 ≤ K) (hKZ : K ≤ zaslavskySum m d) (hlt : zaslavskySum m d < Fintype.card X)
    (φ : X → Fin K) (T : X → X → ℝ) (hT : IsStochasticChannel T)
    (hfac : IsChamberFactored K φ T) :
    causalPrimitives T < 1 := by
  have hlogX_pos : 0 < Real.log (Fintype.card X : ℝ) :=
    Real.log_pos (by exact_mod_cast (show 1 < Fintype.card X by omega))
  have hbase := causalPrimitives_le_log_ratio_of_chamber_factored hK (by omega) φ T hT hfac
  have hlog_KZ : Real.log (K : ℝ) ≤ Real.log (zaslavskySum m d : ℝ) :=
    Real.log_le_log (by exact_mod_cast (show 0 < K by omega)) (by exact_mod_cast hKZ)
  have hlog_ZX : Real.log (zaslavskySum m d : ℝ) < Real.log (Fintype.card X : ℝ) :=
    Real.log_lt_log (by exact_mod_cast (show 0 < zaslavskySum m d by omega)) (by exact_mod_cast hlt)
  have hle := le_trans hbase (div_le_div_of_nonneg_right hlog_KZ hlogX_pos.le)
  exact lt_of_le_of_lt hle ((div_lt_one hlogX_pos).mpr hlog_ZX)

end DiversityScalingThreshold

end StandaloneProofs.OptimizationAndLearningTheory.CertifiedTraitSelectionDoobMartingaleAndMonitorHump
